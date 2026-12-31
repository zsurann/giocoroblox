--!strict
-- Il server decide tutto: dove cade un lancio, che taglia esce, quanto costa e quanto rende.

local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Per primo: crea i remote che i client aspettano; sotto ci sono chiamate ai servizi che possono durare.
local Net = require(ReplicatedStorage.Shared.Net)

-- Sovrapponi i download dei modelli alla lettura della configurazione.
local Update = require(script.Update)
if not pcall(Update.listen) then
	warn("Restart notifications unavailable")
end
local finishAssets = require(script.Assets).begin()
local Tuning = require(script.Tuning)
Tuning.start()

local Analytics = require(script.Analytics)
local Badges = require(script.Badges)
local Board = require(script.Board)
local Codes = require(script.Codes)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Invites = require(script.Invites)
local Lands = require(ReplicatedStorage.Shared.Lands)
local Ledger = require(script.Ledger)
local Owner = require(script.Owner)
local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Shop = require(script.Shop)
local Staff = require(script.Staff)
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
	quick: boolean, -- lo spettacolo svelto, deciso al lancio (Rules.quick)
	luck: number,
	units: { number }, -- i numeri del sorteggio
	rest: { Rules.Roll }, -- gli altri oggetti dello stesso lancio
	clicks: number, -- quante sfere porta questo lancio
	orbs: { [number]: Rules.Orb }, -- quelle ancora da prendere
	caught: number,
}
-- Alla Clessidra: quando cade il prossimo giro, quando compare o svanisce il granello d'oro, quando finisce la frenesia.
type Training = { flipAt: number, grainAt: number, grainTill: number?, rushTill: number, flips: number }
type Session = {
	analytics: Analytics.Session,
	invites: Invites.Session,
	badges: () -> (),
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
	passes: number, -- quante volte la lancetta della Tredicesima Ora è già passata di qui
	bestNext: boolean, -- il prossimo lancio è quello dell'Owner (sezione THROW)
}

ProfileStore.SetConstant("AUTO_SAVE_PERIOD", Config.autosave) -- 6 scritture al minuto a testa: Roblox ne concede 20
-- Reconcile riempie i campi che mancano: un salvataggio vecchio deve restare a formato e soglie 0, se no Rules.repair non lo converte.
local template = Rules.newSave()
template.format, template.course = 0, 0
local store = ProfileStore.New(`PlayerData{Config.saves}`, template :: any)
local profiles: { [Player]: any } = {}
local sessions: { [Player]: Session } = {}
finishAssets()
local plots = World.build()
local random = Random.new()
local function roll(): number
	return random:NextNumber()
end

-- Il recinto mostra le creature che rendono. Quella ancora in viaggio non si vede: il server la conosce già, chi guarda no.
local function showPen(session: Session)
	local trip, keys, flying = session.trip, {}, {} :: { [string]: boolean }
	if trip then
		flying[trip.key] = trip.isNew
		for _, roll in trip.rest do
			flying[roll.key] = flying[roll.key] or roll.isNew
		end
	end
	for _, key in session.save.pen do
		if not flying[key] then
			table.insert(keys, key)
		end
	end
	World.setPen(session.plot, keys)
	session.plot.model:SetAttribute("Star", Rules.star(session.save, flying))
end

local function sync(player: Player, session: Session, offline: number?)
	Rules.startWeek(session.save, os.time())
	for _, challenge in Rules.payWeek(session.save) do
		Net.Notice:FireClient(player, `WEEKLY QUEST DONE: {challenge.text}! +{Config.week.golden} GOLDEN THROWS`)
	end
	local left = Rules.startSeason(session.save, os.time())
	if left > 0 then
		Net.Notice:FireClient(player, `SEASON: {left} new prize{if left > 1 then "s" else ""}!`)
	end
	Rules.graduate(session.save) -- il premio lo annuncia la festa del tutorial
	showPen(session)
	session.analytics.progress()
	session.invites.check()
	session.rebirths.Value = session.save.rebirths
	local income = Rules.income(session.save, session.friends)
	session.nextAward = Rules.trackIncome(session.save, income)
	player:SetAttribute("Title", session.save.title)
	player:SetAttribute("Trail", session.save.style.trail)
	local vip = Rules.owns(session.save, "vip")
	player:SetAttribute("Vip", vip or nil)
	World.setRoyal(session.plot, vip)
	if not session.trip then -- con la rete in volo distintivi, scoperte e guadagno direbbero già cosa c'è dentro
		session.badges()
		session.finds.Value = Rules.discoveries(session.save)
		session.income.Value = `${EconomyMath.formatNumber(income * Rules.live.cash)}`
		World.setIncome(session.plot, `{session.income.Value}/s`)
	end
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

-- Le imprese di tutto il server: la Crepa da chiudere, il Guardiano da ricacciare. Quanto manca sta in un attributo di workspace, da 0 a 1.
type Feat = {
	config: { perfect: number, golden: number },
	open: (number) -> boolean,
	share: (points: number, started: number, here: number) -> number,
	reward: (Rules.Save, number) -> number,
	forAll: boolean, -- il premio va a chiunque sia sul server, o solo a chi ha lanciato
	text: string,
}
local FEATS: { [string]: Feat } = {
	Crack = {
		config = Config.crack,
		open = function(unixTime)
			local event, active = Rules.eventAt(unixTime)
			return active and event.id == "crack"
		end,
		share = Rules.crackShare,
		reward = Rules.crackReward,
		forAll = false,
		text = "TIME CRACK CLOSED!",
	},
	Guardian = {
		config = Config.guardian,
		open = function(unixTime)
			return Rules.guardianAt(unixTime) == "here"
		end,
		share = Rules.guardianShare,
		reward = Rules.guardianReward,
		forAll = true,
		text = "TIME GUARDIAN BEATEN!",
	},
}
type Try = { points: number, started: number, helpers: { [Player]: boolean }, closed: boolean }
local tries: { [string]: Try } = {}

local function watchFeats(unixTime: number)
	for name, feat in FEATS do
		local open = feat.open(unixTime)
		if open and not tries[name] then
			tries[name] = { points = 0, started = #Players:GetPlayers(), helpers = {}, closed = false }
			workspace:SetAttribute(name, 0)
		elseif not open and tries[name] then
			tries[name] = nil
			workspace:SetAttribute(name, nil)
		end
	end
end

-- Ogni lancio spinge l'impresa in corso. Finita, si paga una volta sola.
local function push(player: Player, perfect: boolean)
	for name, now in tries do
		local feat = FEATS[name]
		if now.closed then
			continue
		end
		now.started = math.min(now.started, #Players:GetPlayers())
		now.points += if perfect then feat.config.perfect else 1
		now.helpers[player] = true
		local share = feat.share(now.points, now.started, now.started)
		workspace:SetAttribute(name, share)
		if share < 1 then
			continue
		end
		now.closed = true
		for other, session in table.clone(sessions) do
			if feat.forAll or now.helpers[other] then
				Rules.settle(session.save, os.time(), session.friends)
				local cash = feat.reward(session.save, session.friends)
				sync(other, session)
				Net.Victory:FireClient(other, name, feat.text, cash, feat.config.golden)
				local profile = profiles[other]
				if profile and profile:IsActive() then
					profile:Save()
				end
			end
		end
	end
end

-- La Tredicesima Ora: la lancetta è appena passata sul museo?
local function watchHand(unixTime: number, player: Player, session: Session)
	local since = Rules.thirteenth(unixTime)
	local passes = if since then Rules.handPasses(since, table.find(plots, session.plot) :: number) else 0
	if passes <= session.passes or session.save.pending then
		session.passes = if since then session.passes else 0
		return
	end
	session.passes = passes
	Rules.settle(session.save, os.time(), session.friends)
	local flying, trip = {}, session.trip
	if trip then
		flying[trip.key] = true
		for _, extra in trip.rest do
			flying[extra.key] = true
		end
	end
	local key, mark = Rules.touch(session.save, roll, flying)
	if key then
		refresh(session, key)
	end
	sync(player, session)
	Net.Notice:FireClient(
		player,
		if key
			then `THE HAND TOUCHED YOUR {string.upper(Rules.creatureName(key))}: {string.upper(Config.marks[mark].id)}!`
			else "THE HAND LEFT YOU A GOLDEN THROW!"
	)
end

-- Il visitatore se ne va: contento (con il regalo) o no (con la mancia).
local function endVisit(session: Session, visit: Rules.Visit, happy: boolean)
	local save, reward = session.save, Config.visitor
	Rules.settle(save, os.time(), session.friends)
	visit.paid = math.floor(
		Rules.income(save, session.friends) * (if happy then reward.gift else reward.tip) * Rules.giftBonus(save)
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
	for _, extra in trip.rest do
		refresh(session, extra.key)
	end
	showBest(player, session)
	local visit = session.visit
	if visit and visit.state == "walk" and workspace:GetServerTimeNow() < visit.till then
		local happy = Rules.granted(visit.wish, trip.key, trip.size, trip.mark, trip.perfect)
		for _, extra in trip.rest do
			happy = happy or Rules.granted(visit.wish, extra.key, extra.size, extra.mark, trip.perfect)
		end
		if happy then
			endVisit(session, visit, true)
		end
	end
	sync(player, session)
	local function tell(key: string, size: number, mark: number, isNew: boolean, full: boolean)
		local rarity = Rules.rarity(size, mark, key)
		local news: Net.News = {
			userId = player.UserId,
			name = player.DisplayName,
			key = key,
			size = size,
			mark = mark,
			rarity = rarity,
			isNew = isNew,
		}
		if rarity >= Config.newsRarity then
			Net.News:FireAllClients(news)
		elseif full then
			Net.News:FireClient(player, news)
		end
	end
	local featured = trip.show.featured
	if featured then
		local first = trip.rest[featured]
		tell(first.key, first.size, first.mark, first.isNew, trip.full)
	end
	tell(trip.key, trip.size, trip.mark, trip.isNew, trip.full and not featured)
	for index, extra in trip.rest do
		if index ~= featured then
			tell(extra.key, extra.size, extra.mark, extra.isNew, false)
		end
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

-- Chiede a Roblox quali pass ha il giocatore: il client apre solo la finestra d'acquisto, qui si decide.
-- Se Roblox non risponde restano quelli dell'ultima volta. `bought` è il pass appena comprato.
local function checkPasses(player: Player, bought: number?)
	for _, pass in Config.passes do
		if pass.asset ~= 0 and (not bought or pass.asset == bought) then
			local ok, status = pcall(function(): { Active: boolean, Owned: boolean }
				return (MarketplaceService :: any):GetPassOwnershipAsync(player, pass.asset)
			end)
			local session = sessions[player] -- può essere uscito durante l'attesa
			if ok and session then
				Rules.settle(session.save, os.time(), session.friends)
				if Rules.setPass(session.save, pass.id, status.Active, status.Owned) then
					sync(player, session)
					if bought and status.Active then
						Net.Notice:FireClient(player, `{pass.name} IS YOURS! Thank you!`)
					end
				end
			end
		end
	end
end
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, asset: number, purchased: boolean)
	if purchased then
		checkPasses(player, asset)
	end
end)

-- Gli acquisti ripetibili e i regali (Shop.luau). Un regalo arriva anche a chi è uscito o in un altro server.
local function serverLuck(player: Player)
	local now = math.floor(workspace:GetServerTimeNow())
	local till = math.max(now, tonumber(workspace:GetAttribute("ServerLuck")) or 0) + Config.boost.seconds
	workspace:SetAttribute("ServerLuck", till)
	workspace:SetAttribute("ServerLuckBy", player.DisplayName)
	Net.Notice:FireAllClients(`🍀 {player.DisplayName} gave everyone x{Config.boost.factor} LUCK! Say thanks!`)
end

local shop = {
	guest = function(player: Player, message: any)
		local session = sessions[player]
		if session and session.invites.receive(message) then
			sync(player, session)
		end
	end,
	profileOf = function(player: Player): any
		return if sessions[player] then profiles[player] else nil
	end,
	look = function(userId: number): Rules.Save?
		local profile = store:GetAsync(`User_{userId}`)
		if not profile then
			return nil
		end
		profile:Reconcile()
		Rules.repair(profile.Data)
		Rules.startSeason(profile.Data, os.time()) -- la Premium del mese scorso non conta
		return profile.Data
	end,
	send = function(userId: number, message: any): boolean
		return store:MessageAsync(`User_{userId}`, message)
	end,
	deliver = function(player: Player, product: Config.Product, receipt: string): boolean
		local session = sessions[player]
		if not session then
			return false
		end
		Rules.settle(session.save, os.time(), session.friends)
		local new = Rules.deliver(session.save, product, receipt)
		if new and product.everyone then -- si somma a quella già accesa
			serverLuck(player)
		end
		sync(player, session)
		return new
	end,
}
Shop.start(shop)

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
		if not ProfileStore.IsClosing then
			player:Kick("Oops! Your museum got lost in time. Please rejoin.")
		end
		return
	end
	profile:AddUserId(player.UserId)
	profile:Reconcile()
	profile.OnLastSave:Connect(function(reason)
		if reason == "Shutdown" and profiles[player] == profile then
			local session = sessions[player]
			if session then
				land(player, session)
				Rules.settle(session.save, os.time(), session.friends)
			end
		end
	end)
	profile.OnSessionEnd:Connect(function()
		if profiles[player] ~= profile then
			return
		end
		Trade.leave(player)
		profiles[player] = nil
		sessions[player] = nil
		if player.Parent == Players and not ProfileStore.IsClosing then
			player:Kick("Your museum was opened on another server. Please rejoin.")
		end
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
		if player.Parent == Players and not ProfileStore.IsClosing then
			player:Kick("Oops! Your museum got lost in time. Please rejoin.")
		end
		profile:EndSession()
		return
	end
	profiles[player] = profile
	if Owner.is(player) then
		player:SetAttribute("Owner", true)
	end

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

	local fresh = profile.SessionLoadCount == 1 and save.lastSeen == 0 and save.step == 0 and save.lifetime.throws == 0
	local analytics = Analytics.new(player, save, fresh)
	task.spawn(Tuning.join, player)
	local offline = Rules.settleOffline(save, os.time())
	local gift = if Rules.startDay(save, os.time()) then Rules.vipGift(save) else 0
	Rules.tickGifts(save, 0, os.time() // 86400)

	World.setOwner(plot, player, save.rebirths, save.paradoxes)

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	local session: Session = {
		analytics = analytics,
		invites = Invites.new(player, save, fresh, shop.send),
		badges = Badges.watch(player, save),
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
		passes = 0,
		bestNext = false,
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
	if gift > 0 then
		task.delay(5, function() -- dopo l'avviso dei soldi guadagnati da spenti
			Net.Notice:FireClient(player, `DAILY VIP GIFT: ${EconomyMath.formatNumber(gift)}!`)
		end)
	end
	Shop.listen(shop, player, profile)
	Net.History:FireClient(player, save.history)
	Board.global.send(player)
	Board.week.send(player)

	player.RespawnLocation = plot.spawn
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid") :: Humanoid
		Owner.dress(player, character)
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
	-- lanci in più = oggetti casuali in più: dove non si possono vendere il negozio non li mostra
	player:SetAttribute("CanBuyThrows", ok and policy.ArePaidRandomItemsRestricted == false)
	checkPasses(player)
end

local function onPlayerRemoving(player: Player)
	Trade.leave(player)
	local session = sessions[player]
	if session then
		land(player, session)
		Rules.settle(session.save, os.time(), session.friends)
		session.analytics.flush(session.save.cash)
		sessions[player] = nil
		if not Owner.is(player) then
			task.spawn(Board.global.write, player.UserId, Rules.score(session.save))
			if session.save.week.week == Rules.week(os.time()) then
				task.spawn(Board.week.write, player.UserId, Rules.weekCount(session.save, "perfect"))
			end
		end
	end
	for _, plot in plots do
		if plot.owner == player then
			World.setOwner(plot, nil)
		end
	end
	for _, now in tries do
		now.helpers[player] = nil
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
			session.analytics.progress()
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

Net.Throw.OnServerEvent:Connect(function(player: Player, pressedAt: unknown, wantsGolden: unknown, brake: unknown)
	local session = sessions[player]
	if Update.closing(6) or not session or Trade.isTrading(player) then
		return
	end
	if type(pressedAt) ~= "number" or pressedAt ~= pressedAt then
		return
	end
	if os.clock() < session.nextThrow then
		return
	end

	local bestNext = session.bestNext
	session.bestNext = false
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
	local aim = Rules.aim(Rules.power(save), Rules.cursor(at), limit)
	local first = Rules.isAhead(aim.era) and not Rules.crossed(save)
	local luck, streak = Rules.throwLuck(save, aim, at, golden, workspace:GetAttribute("ServerLuck"))
	save.streak = streak
	Rules.trainPen(save, aim.perfect)
	save.golden -= if golden then 1 else 0
	-- THROW dell'Owner: fortuna infinita, oggetto più forte al massimo, JACKPOT e spettacolo completo.
	if bestNext then
		luck = 1e9
	end
	-- gli oggetti li ha scelti la sacca, mai il client
	local rolls = Rules.release(save, aim.era, luck, if active then event.copies else 1, roll, bestNext)
	local hero = table.remove(rolls, 1) :: Rules.Roll
	local key, size, mark, rarity, isNew = hero.key, hero.size, hero.mark, hero.rarity, hero.isNew
	local sure = golden or Rules.luckyIn(save) == 0
	local level, clicks
	if bestNext then
		level, clicks = #Config.orb.levels, Config.orb.levels[#Config.orb.levels].clicks[2]
	else
		level, clicks = Rules.rollLevel(luck, sure, roll)
	end
	save.dry = if level == 1 then math.min(save.dry + 1, Config.orb.pity) else 0
	local full = bestNext or isNew or math.round(rarity) >= Config.show.rare or level > 1
	clicks = if full then clicks else 0
	local record = Rules.reach(save, aim) -- una tappa mai vista si guarda per intero
	local quick = full and not bestNext and not record and Rules.quick(save, level, { hero, table.unpack(rolls) })
	local show = Rules.throwShow(aim.era, full, key, size, mark, clicks, rolls, quick)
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
		quick = quick,
		luck = luck,
		units = hero.units,
		rest = rolls,
		clicks = clicks,
		orbs = Rules.orbs(show, clicks),
		caught = 0,
	}
	watchFeats(serverTime)
	push(player, aim.perfect)
	session.trip = trip
	session.nextThrow = trip.startedAt + show.total - Config.cooldownSlack
	local rest: { Net.Extra } = {}
	for index, extra in rolls do
		rest[index] = {
			object = extra.object,
			size = extra.size,
			mark = extra.mark,
			rarity = extra.rarity,
			isNew = extra.isNew,
			copies = save.finds[extra.key].copies,
		}
	end
	Net.Threw:FireAllClients({
		userId = player.UserId,
		starter = Rules.firstThrow(save) and not bestNext,
		object = hero.object,
		era = aim.era,
		stage = aim.stage,
		years = aim.years,
		first = first,
		perfect = aim.perfect,
		frame = aim.frame,
		size = size,
		mark = mark,
		isNew = isNew,
		full = full,
		quick = quick or nil,
		record = record,
		golden = golden,
		copies = save.finds[key].copies,
		rarity = rarity,
		luck = luck,
		clicks = clicks,
		featured = show.featured,
		rest = if #rest > 0 then rest else nil,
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
end)

-- Una sfera presa al volo rifà il sorteggio con gli stessi numeri e più fortuna: il reperto può solo migliorare.
-- `seen` è da quanti secondi la vedeva chi l'ha toccata: vale solo entro gli scarti di rete, e decide se era nel verde.
-- shortcut: un bot le prende tutte nel verde; il guadagno ha un tetto (le sfere del livello), basta finché non si vendono i reperti.
Net.Orb.OnServerEvent:Connect(function(player: Player, index: unknown, seen: unknown)
	local session = sessions[player]
	local trip = session and session.trip
	if not session or not trip or type(index) ~= "number" or type(seen) ~= "number" or seen ~= seen then
		return
	end
	local orb = trip.orbs[index]
	if not orb then
		return
	end
	local since = os.clock() - trip.startedAt - Config.show.windup - trip.show.flight - trip.show.omen - orb.at
	if since < -Config.orb.early or since > Config.orb.seconds + Config.orb.lag then
		return
	end
	trip.orbs[index] = nil
	trip.caught += Rules.orbHit(math.clamp(seen, since - Config.orb.lag, since + Config.orb.early))
	session.save.lifetime.orbs += 1
	local save = session.save
	if not save.finds[trip.key] then -- scambiato o perso con una rinascita durante il viaggio
		return
	end
	local luck = trip.luck * Rules.orbLuck(Rules.levelOf(trip.clicks), trip.caught, trip.clicks)
	local size = math.max(Rules.rollSize(luck, trip.units[1]), trip.size) -- anche se intanto è finito un potenziamento
	local mark = math.max(Rules.rollMark(luck, trip.units[2]), trip.mark)
	if size ~= trip.size or mark ~= trip.mark then
		Rules.settle(save, os.time(), session.friends)
		trip.size, trip.mark = size, mark
		Rules.record(save, trip.key, size, mark, 0)
		Rules.recordBest(save, trip.key, Rules.rarity(size, mark, trip.key))
		trip.show = Rules.throwShow(trip.era, true, trip.key, size, mark, trip.clicks, trip.rest, trip.quick)
		session.nextThrow = trip.startedAt + trip.show.total - Config.cooldownSlack
	end
	Net.Orb:FireClient(
		player,
		{ size = size, mark = mark, rarity = Rules.rarity(size, mark, trip.key), featured = trip.show.featured }
	)
end)

local function onBuy(remote: RemoteEvent, sku: string, buy: (Rules.Save, unknown) -> boolean)
	remote.OnServerEvent:Connect(function(player: Player, argument: unknown)
		local session = sessions[player]
		if Update.closing(6) or not session or os.clock() - session.lastBuy < 0.1 then
			return
		end
		session.lastBuy = os.clock()
		Rules.settle(session.save, os.time(), session.friends)
		local before = session.save.cash
		if buy(session.save, argument) and session.save.cash < before then
			session.analytics.flush(before, sku)
		end
		showFlip(player, session) -- la clessidra appena comprata arriva in mano subito, non al giro dopo
		sync(player, session)
	end)
end
onBuy(Net.BuyHourglass, "hourglass", Rules.buyHourglass)
onBuy(Net.BuyTrail, "trail", Rules.buyTrail)
onBuy(Net.BuyHand, "hand", Rules.buyHand)
onBuy(Net.Tree, "tree", Rules.grow)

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

-- Il tocco può accorciare solo la coda, una volta nata la creatura.
Net.Skip.OnServerEvent:Connect(function(player: Player, ...: unknown)
	if select("#", ...) ~= 0 then
		return
	end
	local session = action(player, Net.Skip)
	local trip = session and session.trip
	if not session or not trip or not trip.full then
		return
	end
	local show, now = trip.show, os.clock()
	local born = trip.startedAt + show.landAt - show.reveal + show.born
	if now >= born + Config.show.skip then
		session.nextThrow = math.min(session.nextThrow, now + show.total - show.landAt - Config.cooldownSlack)
		land(player, session)
	end
end)

Owner.start({
	ready = function(player)
		return sessions[player] ~= nil
	end,
	change = function(player, work)
		local session = sessions[player]
		if not session then
			return
		end
		Rules.settle(session.save, os.time(), session.friends)
		local done = work(session.save, session.friends)
		if done then
			sync(player, session)
		end
		local profile = profiles[player]
		if done == "save" and profile and profile:IsActive() then
			profile:Save()
		end
	end,
	settle = function()
		for _, session in sessions do
			Rules.settle(session.save, os.time(), session.friends)
		end
	end,
	sync = function()
		for player, session in table.clone(sessions) do
			sync(player, session)
		end
	end,
	look = function(id)
		local player = Players:GetPlayerByUserId(id)
		local session = if player then sessions[player] else nil
		return if session then session.save else shop.look(id)
	end,
	give = function(...)
		return Shop.give(shop, ...)
	end,
	event = function()
		table.clear(tries)
		workspace:SetAttribute("Crack", nil)
		workspace:SetAttribute("Guardian", nil)
		for _, session in sessions do
			session.passes = 0
		end
		watchFeats(workspace:GetServerTimeNow())
	end,
	grant = function(player, what, a, b, c)
		local session = sessions[player]
		if not session or Trade.isTrading(player) or session.trip and (what == "reset" or what == "wipe") then
			return false
		end
		if what == "throw" then -- il prossimo lancio del giocatore: il migliore in assoluto, solo per questa sessione
			if a ~= nil or b ~= nil or c ~= nil then
				return false
			end
			session.bestNext = true
			return true
		end
		local changed, key = Rules.grant(session.save, os.time(), session.friends, what, a, b, c)
		if changed then
			if key then
				refresh(session, key)
			elseif what == "pen" then
				-- Il recinto e il museo leggono gli attributi Finds: senza refresh il
				-- grant riempirebbe il salvataggio ma le creature 3D resterebbero vecchie.
				for _, object in Config.objects do
					for _, era in Config.eras do
						refresh(session, Rules.key(object.id, era.id))
					end
				end
			elseif what == "reset" or what == "wipe" then
				stopTraining(player, session)
				session.visit = nil
				session.bestNext = false
				World.setVisit(session.plot, nil)
				World.clear(session.plot)
				World.setOwner(session.plot, player, 0, 0)
			end
			showBest(player, session)
			showFlip(player, session)
			sync(player, session)
		end
		return changed
	end,
})

Net.Loaded.OnServerEvent:Connect(function(player: Player, seconds: unknown)
	local session = sessions[player]
	if session and session.analytics.loaded(seconds) then
		Owner.arrive(player)
		session.invites.loaded()
	end
end)

Net.Pen.OnServerEvent:Connect(function(player: Player, what: unknown, key: unknown)
	local session = action(player, Net.Pen)
	if not session or session.trip or Trade.isTrading(player) then
		return
	end
	local save = session.save
	local before = save.cash
	if
		what == "equip" and Rules.equip(save, key)
		or what == "best" and Rules.equipBest(save)
		or what == "slot" and Rules.buySlot(save)
	then
		if what == "slot" then
			session.analytics.flush(before, "slot")
		end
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

-- Le spedizioni: partono e tornano anche mentre il giocatore è via, conta solo l'ora di partenza salvata.
Net.Voyage.OnServerEvent:Connect(function(player: Player, what: unknown, a: unknown, b: unknown, c: unknown)
	local session = action(player, Net.Voyage)
	if not session or session.trip or Trade.isTrading(player) then
		return
	end
	local save = session.save
	if what == "go" and Rules.explore(save, a, b, c, os.time()) then
		Net.Voyage:FireClient(player, "go", save.voyages[#save.voyages])
	elseif what == "open" then
		local chest, voyage = Rules.unpack(save, a, b, os.time(), roll)
		if chest then
			Net.Voyage:FireClient(player, "open", voyage, chest) -- prima dello stato: il client apre la scena
			for _, find in chest.finds do
				refresh(session, find.key)
			end
			showBest(player, session)
		end
	end
	sync(player, session)
end)

Net.Train.OnServerEvent:Connect(function(player: Player, what: unknown)
	local session = sessions[player]
	if not session then
		return
	end
	local training, now = session.training, workspace:GetServerTimeNow()
	if
		what == "start"
		and not Update.closing(6)
		and not training
		and not session.trip
		and not Trade.isTrading(player)
		and os.clock() - (session.lastAction[Net.Train] or -1) > 0.3 -- ogni stop costa uno stato intero
	then
		session.lastAction[Net.Train] = os.clock()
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

Net.Claim.OnServerEvent:Connect(function(player: Player, id: unknown)
	local session = action(player, Net.Claim)
	if session and Rules.claim(session.save, id) then
		sync(player, session)
	end
end)

-- I premi per chi gioca: il client dice solo quale, qui si contano tempo, giorno e sorte.
Net.Gift.OnServerEvent:Connect(function(player: Player, what: unknown, a: unknown, b: unknown)
	local session = action(player, Net.Gift)
	if not session then
		return
	end
	local save, today = session.save, os.time() // 86400
	local changed = Rules.tickGifts(save, 0, today)
	local prizes: { Config.Prize } = {}
	if what == "play" and (a == nil or type(a) == "number") then
		prizes = Rules.claimPlayGifts(save, a :: number?)
	elseif what == "streak" then
		prizes = Rules.claimStreak(save, today, roll)
	elseif what == "season" then
		prizes = Rules.claimSeason(save, a, b)
	elseif what == "quests" then
		local count = Rules.claimAll(save)
		prizes = if count > 0 then { { golden = count * Config.achievementReward } } else {}
	elseif what == "spin" then
		local slice, prize = Rules.spin(save, os.time(), roll)
		if slice then
			changed = true
			Net.Gift:FireClient(player, "spin", slice, prize) -- prima dello stato: il client fa girare la ruota
		end
	end
	if #prizes > 0 then
		changed = true
		Net.Gift:FireClient(player, what, prizes)
	end
	if changed then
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
	local reward, message = Rules.redeem(session.save, text, Staff.codes(Codes))
	if reward then
		Staff.used(string.upper((string.gsub(text, "%s", ""))))
		sync(player, session)
	end
	Net.Code:FireClient(player, reward ~= nil, message)
end)

-- Rinascita o Paradosso: `again` azzera il salvataggio se si può, `news` è l'annuncio per tutti.
local function startOver(player: Player, again: (Rules.Save) -> boolean, news: (Rules.Save) -> string)
	local session = sessions[player]
	if Update.closing(6) or not session or Trade.isTrading(player) or not again(session.save) then
		return
	end
	-- Un lancio ancora in volo non deve assegnare premi nella nuova vita.
	session.trip = nil
	stopTraining(player, session)
	session.save.lastSeen = os.time()
	World.clear(session.plot)
	World.setOwner(session.plot, player, session.save.rebirths, session.save.paradoxes)
	session.plot.model:SetAttribute("Grown", workspace:GetServerTimeNow()) -- i client lo fanno sorgere (Facade)
	local visit = session.visit
	if visit and visit.state == "walk" then -- quello che chiedeva ora potrebbe essere irraggiungibile
		visit.wish = Rules.wish(session.save, random:NextNumber(), random:NextNumber())
		World.setVisit(session.plot, Rules.writeVisit(visit))
	end
	sync(player, session)
	Net.Notice:FireAllClients(`{player.DisplayName} {news(session.save)}`)
end
Net.Rebirth.OnServerEvent:Connect(function(player: Player)
	startOver(player, Rules.rebirth, function(save)
		return `was reborn! x{1 + Config.rebirth.cashBonus * save.rebirths} cash forever`
	end)
end)
Net.Paradox.OnServerEvent:Connect(function(player: Player)
	startOver(player, Rules.paradox, function(save)
		return `broke time! PARADOX {save.paradoxes}: x{1 + Config.paradox.cashBonus * save.paradoxes} cash forever`
	end)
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

-- Chi è nel server adesso, con il punteggio di una classifica.
local function present(score: (Rules.Save) -> number): () -> { [number]: Rules.Rank }
	return function()
		local ranks: { [number]: Rules.Rank } = {}
		for player, session in sessions do
			local points = score(session.save)
			if points > 0 and not Owner.is(player) then
				ranks[player.UserId] = { userId = player.UserId, score = points, name = player.DisplayName }
			end
		end
		return ranks
	end
end
Board.global.start(present(Rules.score))
Board.week.start(present(function(save)
	return if save.week.week == Rules.week(os.time()) then Rules.weekCount(save, "perfect") else 0
end))

-- La gara della settimana passata: il premio arriva quando la classifica è ferma, a chi c'è o alla prossima visita.
task.spawn(function()
	while true do
		local settled = 7 * 86400 - Rules.weekLeft(os.time()) >= Config.week.wait
		for player, session in if settled then table.clone(sessions) else {} do
			local contest = session.save.contest
			local ok, place = false, nil :: number?
			if contest and not Owner.is(player) then
				ok, place = pcall(Board.final, contest.week, player.UserId)
			end
			if ok and sessions[player] == session and session.save.contest == contest then
				local prize = Rules.payContest(session.save, place)
				if prize > 0 then
					Net.Notice:FireClient(player, `LAST WEEK YOU FINISHED #{place}! +{prize} GOLDEN THROWS`)
				end
				sync(player, session)
			end
		end
		task.wait(Config.board.every)
	end
end)

-- I visitatori: uno alla volta per museo, dalla prima scoperta in poi.
task.spawn(function()
	while true do
		local passed = task.wait(1)
		local now = workspace:GetServerTimeNow()
		watchFeats(now)
		for player, session in table.clone(sessions) do
			if workspace:GetAttribute("UpdateAt") then
				Update.checkpoint(profiles[player], now, function(final)
					if final then
						stopTraining(player, session)
						land(player, session)
					end
					Rules.settle(session.save, os.time(), session.friends)
				end)
			end
			if
				Rules.tickBoosts(session.save, passed, function()
					Rules.settle(session.save, os.time(), session.friends)
				end)
			then
				sync(player, session)
			end
			if Rules.tickGifts(session.save, passed, os.time() // 86400) then
				Rules.settle(session.save, os.time(), session.friends)
				Rules.startDay(session.save, os.time())
				sync(player, session)
			end
			session.invites.check()
			watchHand(now, player, session)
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
					era = random:NextInteger(1, if Rules.crossed(session.save) then #Config.eras else Config.past),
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
