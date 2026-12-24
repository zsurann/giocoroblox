--!strict
-- Il server decide tutto: dove cade un lancio, che taglia esce, quanto costa e quanto rende.

local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Net = require(ReplicatedStorage.Shared.Net)
local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Trade = require(script.Trade)
local World = require(script.World)

type Session = {
	save: Rules.Save,
	plot: World.Plot,
	friends: number,
	finds: IntValue,
	income: StringValue,
	rebirths: IntValue,
	lastThrow: number,
	lastBuy: number,
}

local store = ProfileStore.New("PlayerData", Rules.newSave() :: any)
local profiles: { [Player]: any } = {}
local sessions: { [Player]: Session } = {}
local plots = World.build()
local random = Random.new()

local function sync(player: Player, session: Session, offline: number?)
	session.finds.Value = Rules.discoveries(session.save)
	session.rebirths.Value = session.save.rebirths
	session.income.Value = `${EconomyMath.formatNumber(Rules.income(session.save, session.friends))}`
	Net.State:FireClient(player, session.save, session.friends, offline)
end

-- Il posto nel museo mostra sempre ciò che c'è nel salvataggio in questo momento.
local function refresh(session: Session, key: string)
	local objectIndex, era = Rules.parse(key)
	if objectIndex and era then
		World.place(session.plot, objectIndex, era, session.save.finds[key])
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
	if player.Parent ~= Players then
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

	local save = profile.Data :: Rules.Save
	Rules.repair(save)
	local offline = Rules.settleOffline(save, os.time())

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
		lastThrow = -math.huge,
		lastBuy = -math.huge,
	}
	leaderstats.Parent = player
	sessions[player] = session
	for key in save.finds do
		refresh(session, key)
	end
	sync(player, session, offline)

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
		Rules.settle(session.save, os.time(), session.friends)
		sessions[player] = nil
	end
	for _, plot in plots do
		if plot.owner == player then
			World.setOwner(plot, nil)
		end
	end
	local profile = profiles[player]
	if profile then
		profiles[player] = nil
		profile:EndSession()
	end
	updateFriends()
end

Net.Throw.OnServerEvent:Connect(function(player: Player, objectId: unknown, pressedAt: unknown)
	local session = sessions[player]
	local object = Rules.objectById(objectId)
	if not session or not object or not session.save.objects[object.id] or Trade.isTrading(player) then
		return
	end
	if type(pressedAt) ~= "number" or pressedAt ~= pressedAt then
		return
	end
	if os.clock() - session.lastThrow < Config.throwCooldown then
		return
	end
	session.lastThrow = os.clock()

	-- Il client dice solo quando ha toccato; dov'era il cursore lo calcola il server.
	-- shortcut: un bot con riflessi perfetti può comunque aspettare il PERFECT; serve l'analisi dei ritmi se succede.
	local serverTime = workspace:GetServerTimeNow()
	local at = math.clamp(pressedAt, serverTime - Config.maxThrowLag, serverTime)
	local event, active = Rules.eventAt(at)

	local save, now = session.save, os.time()
	Rules.settle(save, now, session.friends)
	local aim = Rules.aim(save.reach, Rules.cursor(at))
	local luck = Rules.luck(aim.perfect, Rules.hotEra(at) == aim.era, if active then event.luck else 1)
	local size = Rules.rollSize(luck, random:NextNumber())
	local key = Rules.key(object.id, Config.eras[aim.era].id)
	local isNew = Rules.record(save, key, size, if active then event.copies else 1)
	Net.Threw:FireAllClients({
		userId = player.UserId,
		object = object.id,
		era = aim.era,
		years = aim.years,
		perfect = aim.perfect,
		size = size,
		isNew = isNew,
		copies = save.finds[key].copies,
	} :: Net.Throw)
	sync(player, session)

	task.delay(Config.revealDelay, function()
		if sessions[player] == session then
			refresh(session, key)
		end
	end)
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
		sync(player, session)
	end)
end
onBuy(Net.BuyReach, function(save)
	return Rules.buyReach(save)
end)
onBuy(Net.BuyObject, Rules.buyObject)

Net.Rebirth.OnServerEvent:Connect(function(player: Player)
	local session = sessions[player]
	if not session or Trade.isTrading(player) or not Rules.rebirth(session.save) then
		return
	end
	session.save.lastSeen = os.time()
	session.plot.artifacts:ClearAllChildren()
	World.setOwner(session.plot, player, session.save.rebirths)
	sync(player, session)
	Net.Notice:FireAllClients(
		`{player.DisplayName} was reborn! x{1 + Config.rebirth.cashBonus * session.save.rebirths} cash forever`
	)
end)

Trade.start({
	save = function(player)
		local session = sessions[player]
		return if session then session.save else nil
	end,
	-- Tutto in un colpo, senza attese: o cambiano entrambi i musei o nessuno. Poi si salvano subito tutti e due.
	-- shortcut: se il server cade tra i due salvataggi un reperto può sdoppiarsi; serve un registro se accade davvero.
	commit = function(a, offerA, b, offerB)
		local sessionA, sessionB = sessions[a], sessions[b]
		if not sessionA or not sessionB or not profiles[a]:IsActive() or not profiles[b]:IsActive() then
			return false
		end
		local now = os.time()
		Rules.settle(sessionA.save, now, sessionA.friends)
		Rules.settle(sessionB.save, now, sessionB.friends)
		if not Rules.trade(sessionA.save, offerA, sessionB.save, offerB) then
			return false
		end
		for player, session in { [a] = sessionA, [b] = sessionB } do
			profiles[player]:Save()
			for _, offer in { offerA, offerB } do
				for _, key in offer do
					refresh(session, key)
				end
			end
			sync(player, session)
		end
		return true
	end,
})

-- Il personaggio nasce solo quando il museo è pronto.
Players.CharacterAutoLoads = false
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end
