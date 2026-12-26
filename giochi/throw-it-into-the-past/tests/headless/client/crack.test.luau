-- La Crepa nel tempo: il cielo si apre, i lanci di tutti la chiudono, chi ha aiutato è premiato una volta sola.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config = require(rs.Shared.Config)
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.viewport = Vector2.new(844, 390)
Config.eventTiming.seconds = 0 -- nessun evento, a qualunque ora parta la prova
require("./ready") -- prima di ascoltare State: il primo messaggio spetta al gioco
for _, player in { a, b } do
	headless.client(player, "game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)")
end
task.wait(2)
assert(workspace:GetAttribute("Crack") == nil, "la crepa c'è anche senza evento")
-- da adesso è sempre l'ora della crepa, per il server e per i due client
local ONLY = [[
	local Config = require(game.ReplicatedStorage.Shared.Config)
	while Config.events[1].id ~= "crack" do table.remove(Config.events, 1) end
	while Config.events[2] do table.remove(Config.events) end
	Config.eventTiming.seconds = Config.eventTiming.every
]]
while Config.events[1].id ~= "crack" do
	table.remove(Config.events, 1)
end
while Config.events[2] do
	table.remove(Config.events)
end
Config.eventTiming.seconds = Config.eventTiming.every
Config.crack.perPlayer = 1 -- due giocatori, due lanci: qui il tempo costa
headless.client(a, ONLY)
headless.client(b, ONLY)
task.wait(1.5)
assert(workspace:GetAttribute("Crack") == 0, "la crepa non si apre")
task.wait(2.5)
local function crack(player)
	return headless.client(player, "return workspace:FindFirstChild('TimeCrack') ~= nil")
end
assert(crack(a) and crack(b), "la crepa non si vede")
headless.screenshot(a, { Path = "40-crepa", Scale = 2 })
local need = Config.crack.perPlayer * 2
local throws, half = 0, false
while workspace:GetAttribute("Crack") < 1 do
	headless.client(a, "game.ReplicatedStorage.Throw:FireServer(workspace:GetServerTimeNow())")
	task.wait(0.5)
	throws += 1
	assert(throws < 120, `la crepa non si chiude: {workspace:GetAttribute("Crack")} su {need} punti`)
	if not half and workspace:GetAttribute("Crack") >= 0.5 then
		half = true
		task.wait(1.5)
		headless.screenshot(a, { Path = "41-crepa-a-meta", Scale = 2 })
	end
end
local helper = headless.client(a, "return _G.save")
assert(helper.lifetime.cracks == 1 and helper.golden >= Config.crack.golden, "niente premio a chi ha aiutato")
local other = headless.client(b, "return _G.save")
assert(not other or other.lifetime.cracks == 0, "premio a chi non ha lanciato")
task.wait(4)
assert(not crack(a), "la crepa chiusa resta in cielo")
headless.client(a, "game.ReplicatedStorage.Throw:FireServer(workspace:GetServerTimeNow())")
task.wait(1)
assert(headless.client(a, "return _G.save").lifetime.cracks == 1, "premio dato due volte")
-- finisce l'evento
Config.eventTiming.seconds = 0
task.wait(2)
assert(workspace:GetAttribute("Crack") == nil, "l'evento non finisce")
print("crepa ok")
