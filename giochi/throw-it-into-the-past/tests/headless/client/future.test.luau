-- Il Portale del Futuro sul telefono: si gira il tasto PAST, si apre il Portale, si lancia in avanti. Tutto vero, anche il server.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local a = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
-- qui basta un giro di Clessidra per svegliarlo, senza rinascere
local free = "Config.leap.rebirths, Config.hourglasses[1].sand = 0, 2e6"
Config.leap.rebirths, Config.hourglasses[1].sand = 0, 2e6
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
require("./ready")
task.wait(2)
local HEAD = [[
	local Client = game.Players.LocalPlayer.PlayerScripts.Client
	local Config, Rules = require(game.ReplicatedStorage.Shared.Config), require(game.ReplicatedStorage.Shared.Rules)
	local Hud, Effects, Net = require(Client.Hud), require(Client.Effects), require(game.ReplicatedStorage.Shared.Net)
	local gui = game.Players.LocalPlayer.PlayerGui.Hud
]]
local function client(code, ...)
	return headless.client(a, HEAD .. code, ...)
end
local function press(name)
	headless.tap(
		a,
		client("local b = gui:FindFirstChild(..., true) return b.AbsolutePosition + b.AbsoluteSize / 2", name)
	)
	task.wait(0.6)
end
local function shot(name)
	headless.screenshot(a, { Path = name, Scale = 2 })
end
client(free .. "\nNet.State.OnClientEvent:Connect(function(save) _G.save = save end)")
assert(not client("return gui:FindFirstChild('Way', true).Visible"), "il tasto PAST si vede prima della rinascita")

-- chiuso: chi prova a lanciare lo stesso non ottiene niente
client([[Net.Throw:FireServer(workspace:GetServerTimeNow(), false, true)]])
task.wait(0.4)
assert(a.leaderstats.Finds.Value == 0, "un lancio dal Portale chiuso è passato")
client([[Net.Title:FireServer("auto")]]) -- fa arrivare uno stato nuovo
task.wait(0.5)
assert(client("return gui:FindFirstChild('Way', true).Visible"), "il tasto PAST non compare")
local core = client("local c = Effects.target(#Config.eras).Color return c.R + c.G * 2")
press("Way")
assert(not client("return Hud.forward"), "si gira verso un Portale che dorme")
shot("60-futuro-chiuso")
press("Train")
task.wait(Config.training.flip + 1)
press("Stop")
task.wait(1.2)
assert(client("local c = Effects.target(#Config.eras).Color return c.R + c.G * 2") ~= core, "il Portale resta spento")
shot("60-futuro-aperto")
task.wait(5.5) -- la scena del Portale che si costruisce
press("Way")
assert(client("return Hud.forward"), "PAST non gira")
press("Throw")
task.wait(0.8)
assert(client("return Hud.aiming"), "non si mira al futuro")
shot("61-futuro-mira")
client([[
	require(Client.TripHud).travel = (function(old)
		return function(era, years, ...)
			_G.era, _G.years = era, years
			return old(era, years, ...)
		end
	end)(require(Client.TripHud).travel)
]])
headless.tap(a, Vector2.new(420, 170))
task.wait(0.5)
assert(a.leaderstats.Finds.Value == 1, "il lancio verso il futuro non arriva")
local seen
for _ = 1, 40 do
	task.wait(0.5)
	if client("return _G.era ~= nil") then
		if not seen then
			seen = true
			shot("62-futuro-viaggio")
		end
	end
	if seen and client("return Hud.atHome()") then
		break
	end
end
local era, years = client("return _G.era"), client("return _G.years")
assert(era == Config.past + 1 and years >= Config.eras[era].from, `il viaggio passa da {era}, {years}`)
assert(client("return next(_G.save.finds)") == Rules.key("lotus", Config.eras[era].id), "reperto sbagliato")
assert(client("return _G.save.forward"), "il salvataggio non ricorda il Portale scelto")
press("Way")
client([[Net.Throw:FireServer(workspace:GetServerTimeNow(), false, "sì")]])
task.wait(0.6)
assert(a.leaderstats.Finds.Value == 2, "tornati al passato non si lancia")
print("futuro ok")
