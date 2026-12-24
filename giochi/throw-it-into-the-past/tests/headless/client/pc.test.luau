-- PC: il lancio con il tasto E, visto anche dall'altro giocatore.
local Players = game:GetService("Players")
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.viewport = Vector2.new(1280, 720)
task.wait(2)
for _ = 1, 2 do -- la prima volta si mira, la seconda si lancia
	headless.key(a, Enum.KeyCode.E, true)
	headless.key(a, Enum.KeyCode.E, false)
	task.wait(0.5)
end
headless.screenshot(b, { Path = "5-pc-altro-giocatore" })
task.wait(6.2)
assert(a.leaderstats.Finds.Value == 1 and b.leaderstats.Finds.Value == 0, "il tasto E non lancia")
headless.screenshot(a, { Path = "6-pc" })
print("tastiera ok")
