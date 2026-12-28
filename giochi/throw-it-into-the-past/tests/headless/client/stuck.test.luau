-- Una mesh opzionale che non arriva non deve trattenere il giocatore.
local a = game:GetService("Players"):GetPlayers()[1]
game:GetService("ReplicatedStorage"):WaitForChild("Meshes"):SetAttribute("Count", 1e6)
local deadline = os.clock() + 10
while not headless.client(a, [[return game.Players.LocalPlayer:GetAttribute("Loaded") == true]]) do
	assert(os.clock() < deadline, "una mesh mancante blocca il primo lancio")
	task.wait(0.1)
end
task.wait(0.6)
assert(
	headless.client(
		a,
		[[
 local p = game.Players.LocalPlayer
 local button = p.PlayerGui.Hud:FindFirstChild("Throw", true)
 return p:GetAttribute("Ready") and p.Character:FindFirstChild("HumanoidRootPart") ~= nil
  and p.PlayerGui:FindFirstChild("Loading") == nil and button.Visible
]]
	),
	"mancano personaggio, dati o tasto di lancio"
)
