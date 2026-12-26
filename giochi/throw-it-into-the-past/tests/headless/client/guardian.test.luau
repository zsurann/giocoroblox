-- Il Guardiano del Tempo: l'annuncio, l'arrivo, i lanci che lo ricacciano, il premio a tutti una volta sola; e se nessuno lancia se ne va.
-- Poi la Tredicesima Ora: la lancetta passa sul recinto e una creatura cambia segno.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config = require(rs.Shared.Config)
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.viewport = Vector2.new(844, 390)
Config.eventTiming.seconds = 0 -- nessun evento, a qualunque ora parta la prova
Config.guardian.warn = 0
Config.guardian.stay = 0
require("./ready") -- prima di ascoltare State: il primo messaggio spetta al gioco
-- la stessa regola per il server e per i due client
local function all(source)
	source = "local Config = require(game.ReplicatedStorage.Shared.Config) " .. source
	for _, player in { a, b } do
		headless.client(player, source)
	end
end
for _, player in { a, b } do
	headless.client(player, "game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)")
end
local function guardian(from, warn, stay)
	local config = Config.guardian
	config.from, config.warn, config.stay = from, warn, stay
	all(`Config.eventTiming.seconds = 0 local g = Config.guardian g.from, g.warn, g.stay = {from}, {warn}, {stay}`)
end
local function label()
	return headless.client(
		a,
		[[
		local top = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild("Event", true)
		local words = {}
		for _, item in top:GetDescendants() do if item:IsA("TextLabel") then table.insert(words, item.Text) end end
		return table.concat(words, "|")
	]]
	)
end
local function face(player)
	return headless.client(player, "return workspace:FindFirstChild('guardian_face') ~= nil")
end
local function save(player)
	return headless.client(player, "return _G.save")
end

Config.guardian.perPlayer = 1 -- due giocatori, due punti: qui il tempo costa
local now = workspace:GetServerTimeNow() % Config.guardian.every
guardian(now + 9, 300, 180)
task.wait(1)
assert(string.find(label(), "NEXT: TIME GUARDIAN"), label())
assert(workspace:GetAttribute("Guardian") == nil and not face(a))
headless.screenshot(a, { Path = "guardiano-annuncio", Scale = 2 })
task.wait(9.5)
assert(workspace:GetAttribute("Guardian") == 0, "il Guardiano non arriva")
task.wait(4)
assert(face(a) and face(b), "il Guardiano non si vede")
local said = os.clock() + 7
while not string.find(label(), "THROW TO PUSH HIM BACK") do -- si dà il cambio con il nome
	assert(os.clock() < said, label())
	task.wait(0.3)
end
headless.screenshot(a, { Path = "guardiano", Scale = 2 })
local before = (save(b) or { golden = 0 }).golden
local throws = 0
while workspace:GetAttribute("Guardian") < 1 do
	headless.client(a, "game.ReplicatedStorage.Throw:FireServer(workspace:GetServerTimeNow())")
	task.wait(0.5)
	throws += 1
	assert(throws < 120, `il Guardiano non cade: {workspace:GetAttribute("Guardian")}`)
end
task.wait(0.5)
assert(save(a).lifetime.guardians == 1, "niente premio a chi ha lanciato")
assert(save(b).lifetime.guardians == 1 and save(b).golden >= before + Config.guardian.golden, "il premio è per tutti")
task.wait(8)
assert(not face(b), "il Guardiano sconfitto resta nel Portale")
assert(string.find(label(), "BEATEN"), label())
print("guardiano sconfitto ok")

-- Nessuno lancia: ride e se ne va
guardian(0, 0, 0)
task.wait(2)
assert(workspace:GetAttribute("Guardian") == nil)
now = workspace:GetServerTimeNow() % Config.guardian.every
guardian(now, 0, 7)
task.wait(5)
assert(face(b), "non torna")
task.wait(8)
assert(not face(b) and workspace:GetAttribute("Guardian") == nil, "non se ne va")
assert(save(b).lifetime.guardians == 1, "premio senza vittoria")
print("guardiano ok")

-- La Tredicesima Ora, più svelta: due rintocchi, un giro solo di dodici secondi
guardian(0, 0, 0)
local every = workspace:GetServerTimeNow() + 30.5
local quick = [[
	while Config.events[1].id ~= "thirteen" do table.remove(Config.events, 1) end
	local hour = Config.thirteen
	hour.strokes, hour.from, hour.turn, hour.turns = 2, 2, 12, 1
]] .. `Config.eventTiming.every, Config.eventTiming.seconds = {every}, 30`
all(quick)
while Config.events[1].id ~= "thirteen" do
	table.remove(Config.events, 1)
end
local hour = Config.thirteen
hour.strokes, hour.from, hour.turn, hour.turns = 2, 2, 12, 1
Config.eventTiming.every, Config.eventTiming.seconds = every, 30
task.wait(1.2)
headless.screenshot(a, { Path = "tredici-rintocco", Scale = 2 })
task.wait(4)
assert(headless.client(a, "return workspace:FindFirstChild('TimeHand') ~= nil"), "la lancetta non gira")
headless.screenshot(a, { Path = "tredici-lancetta", Scale = 2 })
local touched = save(a).lifetime.touched
task.wait(12)
assert(not headless.client(a, "return workspace:FindFirstChild('TimeHand') ~= nil"), "la lancetta resta")
local after = save(a)
assert(touched + after.lifetime.touched >= 1, "la lancetta non ha toccato nessuno")
assert(after.lifetime.touched == 1, `toccate {after.lifetime.touched} creature in un giro`)
print("tredicesima ora ok")
