--!strict
-- Il server decide tutto: dove cade un lancio, che taglia esce, quanto costa e quanto rende.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Assets = require(script.Assets)
local Board = require(script.Board)
local Codes = require(script.Codes)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Lands = require(ReplicatedStorage.Shared.Lands)
local Ledger = require(script.Ledger)
local Net = require(ReplicatedStorage.Shared.Net)
local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Trade = require(script.Trade)
local World = require(script.World)

-- Un lancio in viaggio: il reperto è già salvato, ma può ancora migliorare con le sfere del tempo.
type Trip = {
	startedAt: number,
	show: Rules.Show,
	key: string,
	era: number,
	size: number,
	mark: number,
	streak: number,
	perfect: boolean,
	isNew: boolean,
	full: boolean,
	luck: number,
	units: { number }, -- i numeri del sorteggio
	orbs: { [number]: Rules.Orb }, -- le sfere ancora da prendere
	caught: number,
}
-- Alla Clessidra: quando cade il prossimo giro, quando compare o svanisce il granello d'oro, quando finisce la frenesia.
type Training = { flipAt: number, grainAt: number, grainTill: number?, rushTill: number, flips: number }
type Session = {
	trip: Trip?,
	training: Training?,
	save: Rules.Save,
	plot: World.Plot,
	friends: number,
	finds: IntValue,
	income: StringValue,
	rebirths: IntValue,
	rarest: StringValue,
	nextThrow: number, -- quando finisce lo spettacolo del lancio di prima
	lastBuy: number,
	lastCode: number,
	lastAction: { [RemoteEvent]: number },
	nextAward: number?,
	visit: Rules.Visit?, -- chi sta girando per il museo
}

local store = ProfileStore.New("PlayerData", Rules.newSave() :: any)
local profiles: { [Player]: any } = {}
local sessions: { [Player]: Session } = {}
Assets.load()
local plots = World.build()
local random = Random.new()

-- Il recinto mostra le creature che rendono. Quella ancora in viaggio non si vede: il server la conosce già, chi guarda no.
local function showPen(session: Session)
	local trip, keys = session.trip, {}
	for _, key in session.save.pen do
		if not trip or key ~= trip.key or not trip.isNew then
			table.insert(keys, key)
		end
	end
	World.setPen(session.plot, keys)
end

local function sync(player: Player, session: Session, offline: number?)
	showPen(session)
	session.finds.Value = Rules.discoveries(session.save)
	session.rebirths.Value = session.save.rebirths
	local income = Rules.income(session.save, session.friends)
	session.nextAward = Rules.trackIncome(session.save, income)
	player:SetAttribute("Title", session.save.title)
	player:SetAttribute("Trail", session.save.style.trail)
	local pal = session.save.pal
	player:SetAttribute("Pal", if pal ~= "" then `{pal},{Rules.palLevel(session.save.pals[pal] or 0)}` else nil)
	session.income.Value = `${EconomyMath.formatNumber(income)}`
	World.setIncome(session.plot, `{session.income.Value}/s`)
	local state = table.clone(session.save)
	state.seen = {}
	state.history, state.pending = {}, nil :: any -- lo storico pesa e cambia di rado: viaggia da solo
	Net.State:FireClient(player, state, session.friends, offline)
end

local function showBest(player: Player, session: Session)
	local best = session.save.best
	session.rarest.Value = if best > 0 then `1 in {EconomyMath.formatNumber(math.round(best))}` else "-"
	player:SetAttribute("Best", best) -- lo leggono titoli e tabelloni
end

-- Il posto nel museo mostra sempre ciò che c'è nel salvataggio in questo momento.
local function refresh(session: Session, key: string)
	World.place(session.plot, key, session.save.finds[key])
end

-- La Crepa nel tempo: una per evento. `helpers` sono quelli che hanno lanciato almeno una volta.
type Crack = { points: number, started: number, helpers: { [Player]: boolean }, closed: boolean }
local crack: Crack?

local function mendCrack()
	local now = crack
	if not now or now.closed then
		return
	end
	local share = Rules.crackShare(now.points, now.started, #Players:GetPlayers())
	workspace:SetAttribute("Crack", share)
	if share < 1 then
		return
	end
	now.closed = true
	for player in now.helpers do
		local session = sessions[player]
		if session then
			Rules.settle(session.save, os.time(), session.friends)
			local cash = Rules.crackReward(session.save, session.friends)
			sync(player, session)
			Net.Notice:FireClient(
				player,
				`TIME CRACK CLOSED! +${EconomyMath.formatNumber(cash)} and {Config.crack.golden} GOLDEN THROWS`
			)
		end
	end
end

local function watchCrack(unixTime: number)
	local event, active = Rules.eventAt(unixTime)
	local open = active and event.id == "crack"
	if open and not crack then
		crack = { points = 0, started = #Players:GetPlayers(), helpers = {}, closed = false }
		workspace:SetAttribute("Crack", 0)
	elseif not open and crack then
		crack = nil
		workspace:SetAttribute("Crack", nil)
	end
end

-- Il visitatore se ne va: contento (con il regalo) o no (con la mancia).
local function endVisit(session: Session, visit: Rules.Visit, happy: boolean)
	local save, reward = session.save, Config.visitor
	Rules.settle(save, os.time(), session.friends)
	visit.paid = math.floor(
		Rules.income(save, session.friends)
			* (if happy then reward.gift else reward.tip)
			* (1 + Rules.branch(save, "shade") + Rules.palBonus(save, "gift"))
	)
	Rules.earn(save, visit.paid)
	if happy then
		save.lifetime.visitors += 1
	end
	save.golden += if happy then reward.golden else 0
	visit.state = if happy then "happy" else "bye"
	visit.till = workspace:GetServerTimeNow() + reward.leave
	World.setVisit(session.plot, Rules.writeVisit(visit))
end

-- Il reperto arriva nel museo: missioni, posto e notizia. Una volta sola per lancio.
local function land(player: Player, session: Session)
	local trip = session.trip
	if not trip then
		return
	end
	session.trip = nil
	local save = session.save
	for _, mission in Rules.advance(save, trip.streak, trip.size, trip.mark) do
		Net.Notice:FireClient(player, `MISSION DONE: {mission.text}! +{Config.daily.reward} GOLDEN THROWS`)
	end
	refresh(session, trip.key)
	showBest(player, session)
	local visit = session.visit
	if
		visit
		and visit.state == "walk"
		and workspace:GetServerTimeNow() < visit.till
		and Rules.granted(visit.wish, trip.key, trip.size, trip.mark, trip.perfect)
	then
		endVisit(session, visit, true)
	end
	sync(player, session)
	local rarity = Rules.rarity(trip.size, trip.mark)
	local news: Net.News = {
		userId = player.UserId,
		name = player.DisplayName,
		key = trip.key,
		size = trip.size,
		mark = trip.mark,
		rarity = rarity,
		isNew = trip.isNew,
	}
	if rarity >= Config.newsRarity then
		Net.News:FireAllClients(news)
	elseif trip.full then
		Net.News:FireClient(player, news)
	end
end

-- Ricalcola gli amici di tutti quando qualcuno entra o esce.
local function updateFriends()
	for player in table.clone(sessions) do
		local friends = 0
		for other in table.clone(sessions) do
			if other ~= player then
				local ok, isFriend = pcall(player.IsFriendsWithAsync, player, other.UserId)
				friends += if ok and isFriend then 1 else 0
			end
		end
		local session = sessions[player] -- può essere uscito durante l'attesa
		if session and session.friends ~= friends then
			Rules.settle(session.save, os.time(), session.friends)
			session.friends = friends
			sync(player, session)
		end
	end
end

local function leaderstat(className: "IntValue" | "StringValue", name: string, parent: Instance): any
	local value = Instance.new(className :: any)
	value.Name = name
	value.Parent = parent
	return value
end

local function onPlayerAdded(player: Player)
	local profile = store:StartSessionAsync(`User_{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if not profile then
		player:Kick("Could not load your museum. Please rejoin.")
		return
	end
	profile:AddUserId(player.UserId)
	profile:Reconcile()
	profile.OnSessionEnd:Connect(function()
		Trade.leave(player)
		profiles[player] = nil
		sessions[player] = nil
		player:Kick("Your museum was opened on another server. Please rejoin.")
	end)
	local save = profile.Data :: Rules.Save
	Rules.repair(save)
	if save.pending then -- il server di prima si è fermato durante uno scambio
		local done = Ledger.decide(save.pending.id, { done = false, at = os.time() }, { player.UserId }, function()
			return player.Parent == Players and profile:IsActive()
		end)
		if done ~= nil then
			Rules.finishTrade(save, done)
		end
	end
	if player.Parent ~= Players or save.pending or not profile:IsActive() then
		profile:EndSession()
		return
	end
	profiles[player] = profile

	local plot: World.Plot?
	for _, candidate in plots do
		if not candidate.owner then
			plot = candidate
			break
		end
	end
	if not plot then
		-- Alla pubblicazione Max Players va impostato a Config.maxPlayers
		player:Kick("This server is full. Please join another one.")
		return
	end

	local offline = Rules.settleOffline(save, os.time())
	local gift = Rules.startDay(save, os.time())

	World.setOwner(plot, player, save.rebirths)

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	local session: Session = {
		save = save,
		plot = plot,
		friends = 0,
		finds = leaderstat("IntValue", "Finds", leaderstats),
		income = leaderstat("StringValue", "Cash/s", leaderstats),
		rebirths = leaderstat("IntValue", "Rebirths", leaderstats),
		rarest = leaderstat("StringValue", "Rarest", leaderstats),
		nextThrow = -math.huge,
		lastBuy = -math.huge,
		lastCode = -math.huge,
		lastAction = {},
	}
	local now = workspace:GetServerTimeNow()
	save.nextVisit = math.clamp(save.nextVisit, now + Config.visitor.first, now + Config.visitor.every)
	leaderstats.Parent = player
	sessions[player] = session
	for key in save.finds do
		refresh(session, key)
	end
	sync(player, session, offline)
	showBest(player, session)
	if gift then
		task.delay(5, function() -- dopo l'avviso dei soldi guadagnati da spenti
			Net.Notice:FireClient(player, `DAILY GIFT: {Rules.dailyGift(save)} GOLDEN THROWS!`)
		end)
	end
	Net.History:FireClient(player, save.history)
	Board.send(player)

	player.RespawnLocation = plot.spawn
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid") :: Humanoid
		humanoid.Died:Once(function()
			task.wait(Players.RespawnTime)
			if player.Parent == Players then
				player:LoadCharacterAsync()
			end
		end)
	end)
	player:LoadCharacterAsync()
	updateFriends()

	-- Nel dubbio niente scambi: le regole cambiano con età e paese.
	local ok, policy = pcall(PolicyService.GetPolicyInfoForPlayerAsync, PolicyService, player)
	player:SetAttribute("CanTrade", ok and policy.IsPaidItemTradingAllowed == true)
end

local function onPlayerRemoving(player: Player)
	Trade.leave(player)
	local session = sessions[player]
	if session then
		land(player, session)
		Rules.settle(session.save, os.time(), session.friends)
		sessions[player] = nil
		task.spawn(Board.write, player.UserId, Rules.score(session.save))
	end
	for _, plot in plots do
		if plot.owner == player then
			World.setOwner(plot, nil)
		end
	end
	if crack then
		crack.helpers[player] = nil
	end
	local profile = profiles[player]
	if profile then
		profiles[player] = nil
		profile:EndSession()
	end
	updateFriends()
end

-- La Clessidra: il server versa un giro alla volta. Chi guarda vede l'attributo "Flip": "clessidra,giro,frenesia".
local function stopTraining(player: Player, session: Session)
	if session.training then
		session.training = nil
		player:SetAttribute("Flip", nil)
	end
end

local function showFlip(player: Player, session: Session)
	local training = session.training
	if training then
		local rush = workspace:GetServerTimeNow() < training.rushTill
		player:SetAttribute("Flip", `{session.save.hourglass},{training.flips},{if rush then 1 else 0}`)
	end
end

local function nextGrain(): number
	local every = Config.training.grain.every
	return random:NextNumber(every[1], every[2])
end

local function train(player: Player, session: Session)
	local now = workspace:GetServerTimeNow()
	local rules = Config.training
	local training: Training = {
		flipAt = now + rules.flip,
		grainAt = now + rules.grain.first,
		rushTill = 0,
		flips = 0,
	}
	session.training = training
	local save = session.save
	showFlip(player, session)
	while sessions[player] == session and session.training == training do
		now = workspace:GetServerTimeNow()
		local rush = now < training.rushTill
		local news: Net.Sand?
		if training.grainTill then
			if now > training.grainTill + Config.maxThrowLag then
				training.grainTill, training.grainAt = nil, now + nextGrain()
			end
		elseif now >= training.grainAt and not rush then
			training.grainTill = now + rules.grain.stay
			news = { gained = 0, force = save.force, rush = training.rushTill, grain = training.grainTill }
		end
		if now >= training.flipAt then
			local gained = Rules.flip(save, rush)
			training.flips += 1
			training.flipAt = math.max(training.flipAt + (if rush then rules.rush.flip else rules.flip), now)
			showFlip(player, session)
			news = {
				gained = gained,
				force = save.force,
				rush = training.rushTill,
				grain = if news then news.grain else nil,
			}
		end
		if news then
			Net.Train:FireClient(player, news)
		end
		task.wait(0.1)
	end
end

Net.Throw.OnServerEvent:Connect(
	function(player: Player, pressedAt: unknown, wantsGolden: unknown, forward: unknown, brake: unknown)
		local session = sessions[player]
		local object = session and Rules.objectById(session.save.next) -- lo sceglie la sacca, mai il client
		if not session or not object or Trade.isTrading(player) then
			return
		end
		if type(pressedAt) ~= "number" or pressedAt ~= pressedAt then
			return
		end
		if os.clock() < session.nextThrow then
			return
		end

		if not Rules.face(session.save, forward == true) then
			return -- il Portale del Futuro è ancora chiuso
		end
		stopTraining(player, session)

		-- Il client dice solo quando ha toccato; dov'era il cursore lo calcola il server.
		-- shortcut: un bot con riflessi perfetti può comunque aspettare il PERFECT; serve l'analisi dei ritmi se succede.
		local serverTime = workspace:GetServerTimeNow()
		local at = math.clamp(pressedAt, serverTime - Config.maxThrowLag, serverTime)
		local event, active = Rules.eventAt(at)

		land(player, session) -- la rete può far arrivare questo lancio un attimo prima della caduta del precedente
		local save, now = session.save, os.time()
		Rules.startDay(save, now) -- mezzanotte può passare mentre si gioca
		local golden = wantsGolden == true and save.golden >= 1
		Rules.settle(save, now, session.friends)
		local limit = if type(brake) == "number" and Config.eras[brake] then brake else nil
		local aim = Rules.aim(Rules.power(save), Rules.cursor(at), save.forward, limit)
		local luck, streak = Rules.throwLuck(save, aim, at, golden)
		local units = { random:NextNumber(), random:NextNumber() }
		local size, mark = Rules.rollSize(luck, units[1]), Rules.rollMark(luck, units[2])
		local rarity = Rules.rarity(size, mark)
		save.streak = streak
		Rules.stepPal(save, aim.perfect)
		save.mastery[object.id] = (save.mastery[object.id] or 0) + 1
		save.golden -= if golden then 1 else 0
		local key = Rules.key(object.id, Config.eras[aim.era].id)
		Rules.recordBest(save, key, rarity)
		local isNew = Rules.record(save, key, size, mark, if active then event.copies else 1)
		Rules.draw(save, random:NextNumber())
		local full = isNew or rarity >= Config.show.rare
		local show = Rules.show(aim.era, full, Rules.reveal(key, size, mark, full), Rules.rank(size, mark))
		local trip: Trip = {
			startedAt = os.clock(),
			show = show,
			key = key,
			era = aim.era,
			size = size,
			mark = mark,
			streak = streak,
			perfect = aim.perfect,
			isNew = isNew,
			full = full,
			luck = luck,
			units = units,
			orbs = if full then Rules.orbs(aim.era, show) else {},
			caught = 0,
		}
		watchCrack(serverTime)
		if crack then
			crack.points += if aim.perfect then Config.crack.perfect else 1
			crack.helpers[player] = true
			mendCrack()
		end
		session.trip = trip
		session.nextThrow = trip.startedAt + show.total - Config.cooldownSlack
		Net.Threw:FireAllClients({
			userId = player.UserId,
			object = object.id,
			era = aim.era,
			stage = aim.stage,
			years = aim.years,
			perfect = aim.perfect,
			frame = aim.frame,
			size = size,
			mark = mark,
			isNew = isNew,
			full = full,
			golden = golden,
			copies = save.finds[key].copies,
			rarity = rarity,
			luck = luck,
		} :: Net.Throw)
		sync(player, session)

		task.spawn(function()
			while sessions[player] == session and session.trip == trip do
				local left = trip.startedAt + trip.show.landAt - os.clock() -- una sfera può cambiare la rivelazione
				if left <= 0 then
					land(player, session)
				else
					task.wait(left)
				end
			end
		end)
	end
)

-- Una sfera presa al volo rifà il sorteggio con gli stessi numeri e più fortuna: il reperto può solo migliorare.
-- shortcut: un bot le prende tutte; il guadagno ha un tetto (una per epoca, più quelle del ritorno), basta finché non si vendono i reperti.
Net.Orb.OnServerEvent:Connect(function(player: Player, index: unknown)
	local session = sessions[player]
	local trip = session and session.trip
	if not session or not trip or type(index) ~= "number" then
		return
	end
	local orb = trip.orbs[index]
	if not orb then
		return
	end
	local since = os.clock() - trip.startedAt - Config.show.windup - trip.show.flight - orb.at
	if since < -Config.orb.early or since > Config.orb.seconds + Config.orb.lag then
		return
	end
	trip.orbs[index] = nil
	trip.caught += orb.worth
	session.save.lifetime.orbs += 1
	local save = session.save
	if not save.finds[trip.key] then -- scambiato o perso con una rinascita durante il viaggio
		return
	end
	local luck = trip.luck * Rules.orbLuck(trip.caught)
	local size, mark = Rules.rollSize(luck, trip.units[1]), Rules.rollMark(luck, trip.units[2])
	if size ~= trip.size or mark ~= trip.mark then
		Rules.settle(save, os.time(), session.friends)
		trip.size, trip.mark = size, mark
		Rules.record(save, trip.key, size, mark, 0)
		Rules.recordBest(save, trip.key, Rules.rarity(size, mark))
		trip.show = Rules.show(trip.era, true, Rules.reveal(trip.key, size, mark, true), Rules.rank(size, mark))
		session.nextThrow = trip.startedAt + trip.show.total - Config.cooldownSlack
	end
	Net.Orb:FireClient(player, { size = size, mark = mark, rarity = Rules.rarity(size, mark) })
end)

local function onBuy(remote: RemoteEvent, buy: (Rules.Save, unknown) -> boolean)
	remote.OnServerEvent:Connect(function(player: Player, argument: unknown)
		local session = sessions[player]
		if not session or os.clock() - session.lastBuy < 0.1 then
			return
		end
		session.lastBuy = os.clock()
		Rules.settle(session.save, os.time(), session.friends)
		buy(session.save, argument)
		showFlip(player, session) -- la clessidra appena comprata arriva in mano subito, non al giro dopo
		sync(player, session)
	end)
end
onBuy(Net.BuyHourglass, Rules.buyHourglass)
onBuy(Net.BuyTrail, Rules.buyTrail)
onBuy(Net.BuyBag, Rules.buyBag)
onBuy(Net.Tree, Rules.grow)

-- Officina e capsula: le regole stanno in Rules, qui si controlla solo che il momento sia giusto.
Net.Workshop.OnServerEvent:Connect(function(player: Player, action: unknown, key: unknown, mark: unknown)
	local session = sessions[player]
	if not session or session.trip or Trade.isTrading(player) or os.clock() - session.lastBuy < 0.1 then
		return
	end
	session.lastBuy = os.clock()
	local save = session.save
	Rules.settle(save, os.time(), session.friends)
	local changed: string? -- la chiave del reperto toccato
	if action == "fuse" and Rules.fuse(save, key, mark) or action == "bury" and Rules.bury(save, key, os.time()) then
		changed = key :: string
	elseif action == "dig" then
		changed = Rules.digUp(save, os.time())
	end
	if changed then
		local find = save.finds[changed] or save.capsule :: any
		Net.Workshop:FireClient(player, action, changed, find.size, find.mark) -- prima dello stato: il client apre la scena
		refresh(session, changed)
	end
	sync(player, session)
end)

local function action(player: Player, remote: RemoteEvent): Session?
	local session = sessions[player]
	if not session or os.clock() - (session.lastAction[remote] or -1) < 0.08 then
		return nil
	end
	session.lastAction[remote] = os.clock()
	Rules.settle(session.save, os.time(), session.friends)
	return session
end

Net.Pen.OnServerEvent:Connect(function(player: Player, what: unknown, key: unknown)
	local session = action(player, Net.Pen)
	if not session or session.trip or Trade.isTrading(player) then
		return
	end
	local save = session.save
	if
		what == "equip" and Rules.equip(save, key)
		or what == "best" and Rules.equipBest(save)
		or what == "slot" and Rules.buySlot(save)
	then
		sync(player, session)
	elseif what == "sell" then
		local cash = Rules.sell(save, key)
		if cash > 0 then
			for each in save.finds do
				if key == nil or each == key then
					refresh(session, each)
				end
			end
			Net.Notice:FireClient(player, `EXTRAS SOLD! +${EconomyMath.formatNumber(cash)}`)
			sync(player, session)
		end
	end
end)

Net.Train.OnServerEvent:Connect(function(player: Player, what: unknown)
	local session = sessions[player]
	if not session then
		return
	end
	local training, now = session.training, workspace:GetServerTimeNow()
	if what == "start" and not training and not session.trip and not Trade.isTrading(player) then
		task.spawn(train, player, session)
	elseif what == "stop" and training then
		stopTraining(player, session)
		Rules.settle(session.save, os.time(), session.friends)
		sync(player, session)
	elseif what == "grain" and training and training.grainTill then -- il primo tocco vale, gli altri no
		training.grainTill = nil
		training.rushTill = now + Config.training.rush.seconds
		training.flipAt = math.min(training.flipAt, now + 0.25)
		training.grainAt = training.rushTill + nextGrain()
	end
end)

Net.Settings.OnServerEvent:Connect(
	function(player: Player, music: unknown, effects: unknown, light: unknown, trades: unknown)
		local session = action(player, Net.Settings)
		if not session then
			return
		end
		local settings = Rules.settings(music, effects, light, trades)
		if settings then
			session.save.settings = settings
			sync(player, session)
		end
	end
)

Net.Title.OnServerEvent:Connect(function(player: Player, id: unknown)
	local session = action(player, Net.Title)
	if session and Rules.ownsTitle(session.save, id) then
		session.save.title = id :: string
		sync(player, session)
	end
end)

Net.Style.OnServerEvent:Connect(function(player: Player, kind: unknown, id: unknown)
	local session = action(player, Net.Style)
	if session and Rules.wear(session.save, kind, id) then
		sync(player, session)
	end
end)

-- Una scheggia vale solo per chi le sta accanto (con un margine per la connessione).
Net.Shard.OnServerEvent:Connect(function(player: Player, era: unknown, index: unknown)
	local session, spot, character = action(player, Net.Shard), Lands.shard(era, index), player.Character
	if not session or not spot or not character or (character:GetPivot().Position - spot).Magnitude > 30 then
		return
	end
	if Rules.takeShard(session.save, era :: number, index :: number, session.friends) then
		sync(player, session)
	end
end)

Net.Pal.OnServerEvent:Connect(function(player: Player, id: unknown)
	local session = action(player, Net.Pal)
	if session and Rules.call(session.save, id) then
		sync(player, session)
	end
end)

Net.Claim.OnServerEvent:Connect(function(player: Player, id: unknown)
	local session = action(player, Net.Claim)
	if session and Rules.claim(session.save, id) then
		sync(player, session)
	end
end)

Net.Code.OnServerEvent:Connect(function(player: Player, text: unknown)
	local session = sessions[player]
	if not session or type(text) ~= "string" or #text > Config.codes.maxLength then
		return
	end
	if os.clock() - session.lastCode < Config.codes.every then -- indovinare a raffica non serve
		Net.Code:FireClient(player, false, "Wait a second and try again")
		return
	end
	session.lastCode = os.clock()
	local reward, message = Rules.redeem(session.save, text, Codes)
	if reward then
		sync(player, session)
	end
	Net.Code:FireClient(player, reward ~= nil, message)
end)

Net.Board.OnServerEvent:Connect(function(player: Player, shown: unknown)
	local session = sessions[player]
	if session and type(shown) == "boolean" then
		session.save.board = shown
	end
end)

Net.Rebirth.OnServerEvent:Connect(function(player: Player)
	local session = sessions[player]
	if not session or Trade.isTrading(player) or not Rules.rebirth(session.save) then
		return
	end
	stopTraining(player, session)
	session.save.lastSeen = os.time()
	World.clear(session.plot)
	World.setOwner(session.plot, player, session.save.rebirths)
	local visit = session.visit
	if visit and visit.state == "walk" then -- quello che chiedeva ora potrebbe essere irraggiungibile
		visit.wish = Rules.wish(session.save, random:NextNumber(), random:NextNumber())
		World.setVisit(session.plot, Rules.writeVisit(visit))
	end
	sync(player, session)
	Net.Notice:FireAllClients(
		`{player.DisplayName} was reborn! x{1 + Config.rebirth.cashBonus * session.save.rebirths} cash forever`
	)
end)

-- Vero quando entrambi i salvataggi su disco contengono l'intenzione `id`. Falso se qualcuno esce o il disco non risponde.
local function saveIntents(id: string, parties: { [Player]: Session }): boolean
	for _ = 1, Config.trade.saveTries do
		local deadline = os.clock() + 5
		for player, session in parties do
			if sessions[player] ~= session or not profiles[player]:IsActive() then
				return false
			end
			profiles[player]:Save()
		end
		while os.clock() < deadline do
			local saved = 0
			for player, session in parties do
				if sessions[player] ~= session then
					return false
				end
				local pending = profiles[player].LastSavedData.pending
				saved += if pending and pending.id == id then 1 else 0
			end
			if saved == 2 then
				return true
			end
			task.wait(0.1)
		end
	end
	return false
end

-- 1) l'intenzione nei due salvataggi, 2) una sola scrittura nel registro che decide, 3) i reperti si spostano.
-- Il server può cadere in qualunque punto: prima del 2 non è successo nulla, dopo ognuno completa la sua parte al rientro.
local function commitTrade(a: Player, offerA: { string }, b: Player, offerB: { string }): boolean
	local parties = { [a] = sessions[a], [b] = sessions[b] }
	local id = HttpService:GenerateGUID(false)
	if not parties[a] or not parties[b] then
		return false
	end
	local saveA, saveB = parties[a].save, parties[b].save
	local sideA: Rules.Side = { userId = a.UserId, save = saveA, offer = offerA }
	local sideB: Rules.Side = { userId = b.UserId, save = saveB, offer = offerB }
	if not Rules.prepareTrade(id, os.time(), sideA, sideB) then
		return false
	end
	local gave = {
		[tostring(a.UserId)] = (saveB.pending :: Rules.Pending).get,
		[tostring(b.UserId)] = (saveA.pending :: Rules.Pending).get,
	}
	local done: boolean? = false
	if saveIntents(id, parties) then
		done = Ledger.decide(id, { done = true, at = os.time(), gave = gave }, { a.UserId, b.UserId }, function()
			return sessions[a] == parties[a] or sessions[b] == parties[b]
		end)
	end
	if done == nil then
		return false -- usciti entrambi: decide il registro al rientro
	end
	for player, session in parties do
		if sessions[player] == session then
			Rules.settle(session.save, os.time(), session.friends)
			Rules.finishTrade(session.save, done)
			for _, offer in { offerA, offerB } do
				for _, key in offer do
					refresh(session, key)
				end
			end
			sync(player, session)
			Net.History:FireClient(player, session.save.history)
		end
	end
	return done
end

Trade.start({
	save = function(player)
		local session = sessions[player]
		return if session then session.save else nil
	end,
	commit = commitTrade,
})

Board.start(function()
	local scores = {}
	for player, session in sessions do
		scores[player.UserId] = Rules.score(session.save)
	end
	return scores
end)

-- I visitatori: uno alla volta per museo, dalla prima scoperta in poi.
task.spawn(function()
	while true do
		task.wait(1)
		local now = workspace:GetServerTimeNow()
		watchCrack(now)
		for player, session in table.clone(sessions) do
			if session.nextAward and os.time() >= session.nextAward then
				Rules.settle(session.save, os.time(), session.friends)
				sync(player, session)
			end
			local visit = session.visit
			if visit and now >= visit.till then
				if visit.state == "walk" then
					endVisit(session, visit, false)
					sync(player, session)
				else
					session.visit = nil
					World.setVisit(session.plot, nil)
				end
			elseif not visit and now >= session.save.nextVisit and Rules.discoveries(session.save) >= 1 then
				local new: Rules.Visit = {
					era = random:NextInteger(1, #Config.eras),
					from = math.floor(now),
					till = math.floor(now) + Config.visitor.stay,
					wish = Rules.wish(session.save, random:NextNumber(), random:NextNumber()),
					state = "walk",
					paid = 0,
				}
				session.visit, session.save.nextVisit = new, now + Config.visitor.every
				World.setVisit(session.plot, Rules.writeVisit(new))
			end
		end
	end
end)

-- Il personaggio nasce solo quando il museo è pronto.
Players.CharacterAutoLoads = false
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end
