--!strict
-- Il server decide tutto: dove cade un lancio, che taglia esce, quanto costa e quanto rende.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Net = require(ReplicatedStorage.Shared.Net)
local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local Rules = require(ReplicatedStorage.Shared.Rules)
local World = require(script.World)

type Session = {
	save: Rules.Save,
	plot: World.Plot,
	friends: number,
	finds: IntValue,
	income: StringValue,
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
	session.income.Value = `${EconomyMath.formatNumber(Rules.income(session.save, session.friends))}`
	Net.State:FireClient(player, session.save, session.friends, offline)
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

	World.setOwner(plot, player)
	for objectIndex, object in Config.objects do
		for era, info in Config.eras do
			local find = save.finds[Rules.key(object.id, info.id)]
			if find then
				World.place(plot, objectIndex, era, find)
			end
		end
	end

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	local session: Session = {
		save = save,
		plot = plot,
		friends = 0,
		finds = leaderstat("IntValue", "Finds", leaderstats),
		income = leaderstat("StringValue", "Cash/s", leaderstats),
		lastThrow = -math.huge,
		lastBuy = -math.huge,
	}
	leaderstats.Parent = player
	sessions[player] = session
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
end

local function onPlayerRemoving(player: Player)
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

Net.Throw.OnServerEvent:Connect(function(player: Player, objectId: unknown, fraction: unknown)
	local session = sessions[player]
	local object = Rules.objectById(objectId)
	if not session or not object or not session.save.objects[object.id] then
		return
	end
	-- shortcut: il client dice dove ha fermato il cursore, quindi un exploiter può fare sempre PERFECT;
	-- vale al massimo un po' di fortuna nel suo museo. Da rivedere se arrivano scambi o classifiche.
	if type(fraction) ~= "number" or fraction ~= fraction then
		return
	end
	if os.clock() - session.lastThrow < Config.throwCooldown then
		return
	end
	session.lastThrow = os.clock()

	local save, now = session.save, os.time()
	Rules.settle(save, now, session.friends)
	local aim = Rules.aim(save.reach, fraction)
	local size = Rules.rollSize(aim.perfect, Rules.hotEra(now) == aim.era, random:NextNumber())
	local isNew = Rules.record(save, object.id, aim.era, size)
	local find = save.finds[Rules.key(object.id, Config.eras[aim.era].id)]
	Net.Threw:FireAllClients({
		userId = player.UserId,
		object = object.id,
		era = aim.era,
		years = aim.years,
		perfect = aim.perfect,
		size = size,
		isNew = isNew,
		copies = find.copies,
	} :: Net.Throw)
	sync(player, session)

	task.delay(Config.revealDelay, function()
		if sessions[player] == session then
			World.place(session.plot, table.find(Config.objects, object) :: number, aim.era, find)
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

-- Il personaggio nasce solo quando il museo è pronto.
Players.CharacterAutoLoads = false
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end
