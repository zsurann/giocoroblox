-- Le scene dell'officina e della capsula, poi l'Eclisse. Senza riempire il museo: pieno, ogni secondo costa molto.
local rs = game:GetService("ReplicatedStorage")
local a = game:GetService("Players"):GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
require("./ready")
task.wait(5)
local function client(source)
	return headless.client(a, "local client = game.Players.LocalPlayer.PlayerScripts.Client " .. source)
end
local function shot(name)
	headless.screenshot(a, { Path = `30-{name}`, Scale = 2 })
end

-- Le scene dell'officina, con le risposte del server.
for _, scene in { { "fuse", 3 }, { "bury", 2 }, { "dig", 5 } } do
	rs.Workshop:FireClient(a, scene[1], "crown_ice", 2, scene[2])
	task.wait(1)
	assert(client([[return require(client.Workshop).busy]]), scene[1] .. " non parte")
	task.wait(2.6)
	shot(`officina-{scene[1]}`)
	task.wait(3.5)
	assert(
		client([[return not require(client.Workshop).busy and workspace:FindFirstChild("Scene") == nil]]),
		scene[1] .. " non finisce"
	)
end

client([[require(client.Effects).eclipse()]])
task.wait(12)
assert(client([[return game.Lighting.Brightness]]) > 1, "dopo l'eclissi non torna la luce")
print("scene ok")
