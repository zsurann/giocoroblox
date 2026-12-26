-- PC: il lancio con il tasto E, visto anche dall'altro giocatore.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.viewport = Vector2.new(1280, 720)
-- Qui lo spettacolo non conta: solo reperti comuni, con la rivelazione più breve.
for _, list in { Config.sizes, Config.marks } do
	for index = 2, #list do
		list[index].weight = 1e-9
	end
end
require("./ready")
task.wait(2)
for _ = 1, 2 do -- la prima volta si mira, la seconda si lancia
	headless.key(a, Enum.KeyCode.E, true)
	headless.key(a, Enum.KeyCode.E, false)
	task.wait(0.8) -- prima l'oggetto esce dalla Sacca
end
headless.screenshot(b, { Path = "5-pc-altro-giocatore" })
task.wait(Rules.show(2, true).total + 0.5)
assert(a.leaderstats.Finds.Value == 1 and b.leaderstats.Finds.Value == 0, "il tasto E non lancia")
headless.screenshot(a, { Path = "6-pc" })
print("tastiera ok")
