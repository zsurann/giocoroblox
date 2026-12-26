-- Telefono: tocco su THROW, rivelazione. Con le foto.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local phone = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
-- Qui lo spettacolo non conta: solo reperti comuni, con la rivelazione più breve.
for _, list in { Config.sizes, Config.marks } do
	for index = 2, #list do
		list[index].weight = 1e-9
	end
end
require("./ready")
task.wait(2)

local function gui(player, source)
	return headless.client(player, "local hud = game.Players.LocalPlayer.PlayerGui.Hud " .. source)
end
local function press(player, name)
	local center =
		gui(player, `local b = hud:FindFirstChild("{name}", true) return b.AbsolutePosition + b.AbsoluteSize / 2`)
	headless.client(player, "game:GetService('UserInputService').TouchEnabled = true")
	headless.tap(player, center)
end

headless.screenshot(phone, { Path = "1-telefono", Scale = 2 })
-- Il lancio si mira solo dopo THROW: prima niente barra, dopo niente altro.
local function shown(name)
	return gui(
		phone,
		`local o = hud:FindFirstChild("{name}", true) while o ~= hud do if not o.Visible then return false end o = o.Parent end return true`
	)
end
local function free()
	return headless.client(
		phone,
		"return workspace.CurrentCamera.CameraType == Enum.CameraType.Custom and not game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored"
	)
end
assert(shown("Belt") and not shown("PowerBar"), "la mira si vede prima di THROW")
press(phone, "Throw")
press(phone, "Launch") -- un doppio tocco non deve lanciare
task.wait(0.7)
assert(shown("PowerBar") and not shown("Belt") and not free(), "la schermata non si concentra sul lancio")
assert(phone.leaderstats.Finds.Value == 0, "il doppio tocco lancia per sbaglio")
headless.screenshot(phone, { Path = "2-mira", Scale = 2 })
press(phone, "Back")
task.wait(0.4)
assert(shown("Belt") and not shown("PowerBar") and free(), "la X non riporta indietro")
press(phone, "Throw")
task.wait(0.8) -- prima l'oggetto esce dalla Sacca
press(phone, "Launch")
task.wait(1)
headless.screenshot(phone, { Path = "2-volo", Scale = 2 })
task.wait(1.6)
headless.screenshot(phone, { Path = "2-viaggio", Scale = 2 })
local trip = Rules.show(2, true)
task.wait(trip.landAt - 0.6 - 2.6)
headless.screenshot(phone, { Path = "3-scoperta", Scale = 2 })
task.wait(trip.total - trip.landAt + 0.6 + 0.8)
assert(phone.leaderstats.Finds.Value == 1, "il pulsante THROW non lancia")
assert(shown("Throw") and free(), "dopo la rivelazione non si torna a giocare")
print("interfaccia ok")
