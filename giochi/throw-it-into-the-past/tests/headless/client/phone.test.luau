-- Telefono: tocco su THROW, rivelazione, libro. Con le foto.
local Players = game:GetService("Players")
local phone = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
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
assert(shown("Belt") and not shown("Timeline"), "la mira si vede prima di THROW")
press(phone, "Throw")
press(phone, "Launch") -- un doppio tocco non deve lanciare
task.wait(0.7)
assert(shown("Timeline") and not shown("Belt") and not free(), "la schermata non si concentra sul lancio")
assert(phone.leaderstats.Finds.Value == 0, "il doppio tocco lancia per sbaglio")
headless.screenshot(phone, { Path = "2-mira", Scale = 2 })
press(phone, "Back")
task.wait(0.4)
assert(shown("Belt") and not shown("Timeline") and free(), "la X non riporta indietro")
press(phone, "Throw")
task.wait(0.5)
press(phone, "Launch")
task.wait(1)
headless.screenshot(phone, { Path = "2-volo", Scale = 2 })
task.wait(1)
headless.screenshot(phone, { Path = "2-viaggio", Scale = 2 })
task.wait(2.6)
headless.screenshot(phone, { Path = "3-scoperta", Scale = 2 })
assert(phone.leaderstats.Finds.Value == 1, "il pulsante THROW non lancia")
task.wait(require(game.ReplicatedStorage.Shared.Rules).show(2, true).total - 4.6 + 0.5)
assert(shown("Throw") and free(), "dopo la rivelazione non si torna a giocare")
press(phone, "Missions")
task.wait(0.4)
headless.screenshot(phone, { Path = "4-missioni", Scale = 2 })
press(phone, "Close")
press(phone, "Golden")
task.wait(0.5)
headless.screenshot(phone, { Path = "4-oro", Scale = 2 })
press(phone, "Throw")
task.wait(0.7)
assert(
	gui(
		phone,
		[[return string.find(hud:FindFirstChild("Launch", true).Parent:FindFirstChild("Luck").Text, "⭐ LUCK x", 1, true) ~= nil]]
	),
	"mirando non si vede la fortuna del lancio d'oro"
)
headless.screenshot(phone, { Path = "4-mira-oro", Scale = 2 })
press(phone, "Back")
task.wait(0.4)
press(phone, "Book")
task.wait(0.3)
headless.screenshot(phone, { Path = "4-libro", Scale = 2 })
press(phone, "Close")
task.wait(0.2)
assert(gui(phone, [[return hud:FindFirstChild("BookPanel") == nil]]), "il libro non si chiude")
print("interfaccia ok")
