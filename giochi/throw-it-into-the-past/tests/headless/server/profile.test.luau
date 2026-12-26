--!strict
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local players = game:GetService("Players"):GetPlayers()
local a, b = players[1], players[2]
local Config = require(game.ReplicatedStorage.Shared.Config)
-- La Tredicesima Ora, se capita durante la prova, regala un lancio d'oro a chi ha il recinto vuoto.
require(game.ReplicatedStorage.Shared.Rules).thirteenth = function() end
task.wait(3)
for _, player in { a, b } do
	player:SetAttribute("CanTrade", true)
	headless.client(
		player,
		[[
local rs=game.ReplicatedStorage
rs.State.OnClientEvent:Connect(function(save) _G.save=save end)
rs.Notice.OnClientEvent:Connect(function(text) _G.notice=text end)
rs.TradeAsk.OnClientEvent:Connect(function() _G.asked=true end)
]]
	)
end
local function send(remote, ...)
	headless.client(a, `game.ReplicatedStorage.{remote}:FireServer(...)`, ...)
	task.wait(0.16)
end
local function state()
	return headless.client(a, "return _G.save")
end
headless.client(
	a,
	[[
local settings=game.ReplicatedStorage.Settings
settings:FireServer(40,0,true,false)
settings:FireServer(100,100,false,true)
]]
)
task.wait(0.2)
assert(state().settings.music == 40 and state().settings.light and not state().settings.trades)
headless.client(b, "game.ReplicatedStorage.Trade:FireServer('ask',...)", a.UserId)
task.wait(0.2)
assert(
	not headless.client(a, "return _G.asked")
		and headless.client(b, [[return string.find(_G.notice,"can't trade",1,true)~=nil]])
)
for _, bad in { 0 / 0, 110, -10, 25, {}, "50", true } do
	send("Settings", bad, 100, false, true)
	send("Settings", 90, bad, false, true)
	send("Title", bad)
	send("Claim", bad)
end
send("Settings", 90, 50, 1, true)
send("Settings", 90, 50, false, "true")
send("Title", "throws_1000")
send("Claim", "throws_1")
send("BuyTrail", "nope")
assert(state().settings.music == 40 and state().settings.effects == 0 and not state().settings.trades)
assert(a:GetAttribute("Title") == "auto" and state().golden == Config.daily.gift)
send("Throw", workspace:GetServerTimeNow())
task.wait(17)
assert(state().lifetime.throws == 1 and state().lifetime.discoveries == 1)
local before = state().golden
send("Claim", "throws_1")
send("Claim", "throws_1")
send("Claim", "throws_1000")
local id = Config.marks[state().finds[state().bestKey].mark].id .. "_1"
send("Title", id)
assert(a:GetAttribute("Title") == "auto")
send("Claim", id)
send("Title", id)
assert(state().golden == before + 2 * Config.achievementReward and state().claimed.throws_1)
assert(state().title == id and a:GetAttribute("Title") == id)
local userId, name = a.UserId, a.Name
-- Se il server cade adesso, su disco c'è già tutto quello fatto finora: nessuno è uscito.
task.wait(Config.autosave * 1.5)
local options = Instance.new("DataStoreGetOptions")
options.UseCache = false
local disk =
	game:GetService("DataStoreService"):GetDataStore(`PlayerData{Config.saves}`):GetAsync(`User_{userId}`, options)
assert(
	disk.Data.title == id and disk.Data.claimed.throws_1 and disk.Data.golden == state().golden,
	"progressi non ancora salvati"
)
headless.leave(a)
task.wait(2)
a = headless.join(userId, name)
task.wait(5)
headless.client(a, [[game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save=save end)]])
send("BuyTrail", "nope")
assert(state().title == id and a:GetAttribute("Title") == id and state().claimed[id])
assert(state().lifetime.throws == 1 and state().settings.light and not state().settings.trades)
send("Title", "auto")
assert(a:GetAttribute("Title") == "auto")
print("preferenze e traguardi ok")
