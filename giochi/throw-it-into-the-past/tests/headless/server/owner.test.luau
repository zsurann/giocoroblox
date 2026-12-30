--!strict
local server = game.ServerScriptService.Server
local Owner, World = require(server.Owner), require(server.World)
local Board, Trade = require(server.Board), require(server.Trade)
local rs = game.ReplicatedStorage
local Rules, Config = require(rs.Shared.Rules), require(rs.Shared.Config)
local a, b = game.Players:GetPlayers()[1], game.Players:GetPlayers()[2]
local id, other = a.UserId, b.UserId
Owner.is = function(player)
	return player.UserId == id
end
local calls, bans, kicks, filters = 0, {}, {}, 0
World.avatar = function()
	calls += 1
	if calls == 1 then
		error("retry")
	end
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name, root.Size, root.Parent = "HumanoidRootPart", Vector3.new(2, 5, 2), model
	model.PrimaryPart = root
	for _, class in { "LocalScript", "Sound", "BodyVelocity" } do
		Instance.new(class, root)
	end
	return model
end
Owner.filter = function(_, words)
	filters += 1
	if words == "offline" then
		error("offline")
	end
	return "filtered"
end
Owner.kick = function(player)
	kicks[player.UserId] = true
end
Owner.ban = function(userId, seconds)
	bans[userId] = seconds
end
Owner.unban = function(userId)
	bans[userId] = nil
end
local writes, prizes = 0, 0
Board.final = function(_, userId)
	if userId == id then
		prizes += 1
	end
	return 1
end
local week = Rules.startWeek
Rules.startWeek = function(save, now)
	local changed = week(save, now)
	if save.finds.lotus_space then
		save.lifetime.perfect = 1
		save.contest = { week = save.week.week - 1, score = 1 }
	end
	return changed
end
Config.week.wait = 0
local function check(userId)
	if userId == id then
		writes += 1
	end
end
Board.global.write, Board.week.write = check, check
local board = Rules.board
Rules.board = function(stored, fresh)
	if fresh[id] then
		writes += 1
	end
	return board(stored, fresh)
end
local function send(player, ...)
	headless.client(player, "game.ReplicatedStorage.Owner:FireServer(...)", ...)
	task.wait(0.15)
end
task.wait(3)
assert(a:GetAttribute("Owner") and not b:GetAttribute("Owner"), `identità {id} e {other}`)
local function state(player)
	return headless.client(player, "return _G.last")
end
for _, player in { a, b } do
	headless.client(
		player,
		[[
		local rs = game.ReplicatedStorage
		rs.State.OnClientEvent:Connect(function(s) _G.last = s end)
		rs.Notice.OnClientEvent:Connect(function(text, kind)
			if kind == "arrival" then _G.arrivals = (_G.arrivals or 0) + 1 end
			if kind == "restart" then _G.banner = text end
		end)
		rs.Staff.OnClientEvent:Connect(function(kind, value) if kind == "say" then _G.banner = value.text end end)
		rs.Owner.OnClientEvent:Connect(function(ok) _G.ok = ok end)
		rs.Settings:FireServer(50,50,false,true)
	]]
	)
end
task.wait(0.2)
local initial = state(b)
local function accepted()
	return headless.client(a, "return _G.ok")
end
local function act(...)
	send(a, ...)
	assert(accepted(), `rifiutato {tostring((...))} per {other}`)
end
local function bad(...)
	send(a, ...)
	assert(not accepted(), `accettato {tostring((...))}`)
end
local function tryAll(player)
	for _, action in
		{ "force", "glasses", "trails", "ages", "golden", "freeze", "unfreeze", "reset", "kick", "bring", "go" }
	do
		send(player, action, id)
	end
	for _, action in { "Fly", "Invisible", "NoAura", "NoHalo", "luck" } do
		send(player, action)
	end
	send(player, "find", other, 1, 1, 3)
	send(player, "cash", 0, 10)
	send(player, "ban", id, 7)
	send(player, "unban", id)
	send(player, "speed", nil, 64)
	send(player, "jump", nil, 16)
	send(player, "event", nil, "storm")
	send(player, "message", nil, "no", "both", 1, 8)
	send(player, "restart", nil, "no")
end
tryAll(b)
assert(not headless.client(b, "return _G.ok ~= nil"))
assert(not next(kicks) and not next(bans) and filters == 0 and not workspace:GetAttribute("OwnerEvent"))
assert(not b:GetAttribute("Fly") and not workspace:GetAttribute("ServerLuck"))
assert(state(b).cash == initial.cash and state(a).force == 0 and b.leaderstats.Finds.Value == 0)
headless.client(a, "game.ReplicatedStorage.Loaded:FireServer(1) game.ReplicatedStorage.Loaded:FireServer(2)")
task.wait(0.2)
for _, player in { a, b } do
	assert(headless.client(player, "return _G.arrivals") == 1)
end
act("speed", nil, 16)
for _, value in { 0 / 0, -2, math.huge, 2 ^ 54, 1.5, {}, "1", false, 798521451 } do
	bad("cash", value, 10)
	bad("find", other, 1, 1, value)
end
bad("unknown", other)
bad("event", nil, "unknown")
bad("cash", other, 11)
bad("freeze", other, nil, true)
bad("ban", other, 2)
bad("unban", other)
bad("kick", id)
bad("ban", id, 1)
bad("message", nil, string.rep("a", 81), "both", 1, 8)
bad("speed", nil, 0 / 0)
assert(not next(kicks) and not next(bans) and filters == 0)
local trading = Trade.isTrading
Trade.isTrading = function()
	return true
end
bad("cash", other, 10)
Trade.isTrading = trading
act("cash", 0, 10)
assert(state(a).cash > 0 and state(b).cash > 0)
headless.client(
	a,
	[[
	local remote, id = game.ReplicatedStorage.Owner, ...
	remote:FireServer("golden", id)
	remote:FireServer("golden", id)
]],
	other
)
task.wait(0.2)
assert(state(b).golden == initial.golden + 10)
for _, action in { "force", "glasses", "trails", "ages" } do
	act(action, other)
end
assert(state(b).allAges and state(b).allTrails and state(b).hourglass == #Config.hourglasses)
act("find", 0, 1, 1, 6)
assert(state(b).finds.lotus_space.mark == 6 and a.leaderstats.Finds.Value == 1)
act("go", other)
act("bring", other)
act("freeze", other)
assert(b.Character.HumanoidRootPart.Anchored)
act("unfreeze", other)
assert(not b.Character.HumanoidRootPart.Anchored)
act("speed", nil, 32)
act("jump", nil, 16)
assert(a.Character.Humanoid.WalkSpeed == 32 and a.Character.Humanoid.JumpHeight == 16)
for _, action in { "Fly", "NoAura", "NoHalo", "Invisible" } do
	act(action)
	assert(a:GetAttribute(action))
end
assert(a.Character.Head.Transparency == 1)
act("Invisible")
assert(a.Character.Head.Transparency == 0)
for _, event in Config.events do
	act("event", nil, event.id)
	assert(Rules.happening(workspace:GetServerTimeNow()) == event)
end
act("event", nil, "guardian")
assert(workspace:GetAttribute("Guardian") == 0)
bad("luck") -- LUCK x2 del server: era un doppione di BUFFS > LUCKY CATCHES, tolto
assert(not workspace:GetAttribute("ServerLuck"))
bad("message", nil, "offline", "both", 1, 8)
task.wait(0.2)
assert(filters == 1 and not headless.client(b, "return _G.banner"))
task.wait(1)
act("message", nil, "test", "both", 1, 8)
assert(filters == 2 and headless.client(b, "return _G.banner") == "filtered")
act("kick", 0)
assert(kicks[other] and not kicks[id])
for _, days in { 1, 7, -1 } do
	act("ban", 0, days)
	assert(bans[other] == (if days == -1 then -1 else 86400 * days) and not bans[id])
	act("unban", other)
	assert(not bans[other])
end
task.wait(1)
act("restart", nil, "test")
assert(headless.client(b, "return _G.banner") == "SERVER RESTART · filtered")
act("reset", 0)
assert(b.leaderstats.Finds.Value == 0 and state(b).cash == 0)
assert(a.leaderstats.Finds.Value == 0 and state(a).cash == 0, "RESET PROGRESS vale anche per il creatore")
act("force", id)
assert(state(a).force > Rules.newSave().force)
act("wipe", id)
assert(state(a).force == Rules.newSave().force, "DATA RESET vale anche per il creatore")
World.monument(workspace.Map, CFrame.identity, id)
local root = workspace.Map.Creator.HumanoidRootPart
assert(
	calls == 2
		and root.Anchored
		and not root.CanCollide
		and not root.CanQuery
		and not root.CanTouch
		and #root:GetChildren() == 0
)
task.wait(Config.board.every + 1)
assert(prizes == 0, "premio settimanale al creatore")
headless.leave(a)
task.wait(1)
assert(writes == 0, "creatore in classifica")
print("creatore sul server ok")
