-- Rete ferma a metà caricamento: dopo mezzo minuto compare PLAY NOW, e basta toccarlo per entrare.
local a = game:GetService("Players"):GetPlayers()[1]
game:GetService("ReplicatedStorage"):WaitForChild("Meshes"):SetAttribute("Count", 1e6) -- pezzi che non arriveranno mai
local function look(source)
	return headless.client(
		a,
		`local gui = game.Players.LocalPlayer.PlayerGui:FindFirstChild("Loading") local skip = gui and gui:FindFirstChild("Skip", true) {source}`
	)
end
task.wait(20)
assert(look("return gui ~= nil and skip == nil"), "la schermata se ne va prima di aver finito, o si arrende subito")
task.wait(14)
assert(look("return skip ~= nil"), "dopo 30 secondi fermi non si può entrare")
assert(
	look("return game:GetService('GuiService').SelectedObject == skip"),
	"con il controller non si arriva a PLAY NOW"
)
headless.screenshot(a, { Path = "01-bloccato" })
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
headless.tap(a, look("return skip.AbsolutePosition + skip.AbsoluteSize / 2"))
task.wait(2)
assert(look("return gui == nil"), "PLAY NOW non fa entrare")
assert(
	headless.client(
		a,
		[[
		local belt = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild("Throw", true)
		return belt.Visible and game.Players.LocalPlayer:GetAttribute("Loaded")
	]]
	),
	"si entra ma il gioco non parte"
)
