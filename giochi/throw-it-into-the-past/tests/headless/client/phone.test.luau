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
press(phone, "Throw")
task.wait(0.6)
headless.screenshot(phone, { Path = "2-volo", Scale = 2 })
task.wait(0.8)
headless.screenshot(phone, { Path = "2-viaggio", Scale = 2 })
task.wait(2)
headless.screenshot(phone, { Path = "3-scoperta", Scale = 2 })
assert(phone.leaderstats.Finds.Value == 1, "il pulsante THROW non lancia")
task.wait(3)
assert(gui(phone, [[return hud:FindFirstChild("Throw", true).Parent.Visible]]), "THROW non torna dopo la rivelazione")
assert(headless.client(phone, "return workspace.CurrentCamera.CameraType == Enum.CameraType.Custom"), "camera bloccata")
press(phone, "Book")
task.wait(0.3)
headless.screenshot(phone, { Path = "4-libro", Scale = 2 })
press(phone, "Close")
task.wait(0.2)
assert(gui(phone, [[return hud:FindFirstChild("BookPanel") == nil]]), "il libro non si chiude")
print("interfaccia ok")
