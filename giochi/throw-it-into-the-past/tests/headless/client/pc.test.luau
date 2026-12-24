-- PC: il lancio con il tasto E, visto anche dall'altro giocatore.
local Players = game:GetService("Players")
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.viewport = Vector2.new(1280, 720)
task.wait(2)
headless.key(a, Enum.KeyCode.E, true)
headless.key(a, Enum.KeyCode.E, false)
task.wait(0.4)
headless.screenshot(b, { Path = "5-pc-altro-giocatore" })
task.wait(4.5)
assert(a.leaderstats.Finds.Value == 1 and b.leaderstats.Finds.Value == 0, "il tasto E non lancia")
headless.screenshot(a, { Path = "6-pc" })
print("tastiera ok")
