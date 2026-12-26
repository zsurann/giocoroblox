-- Tablet: un evento, la mira e la finestra della rinascita.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local a = Players:GetPlayers()[1]
headless.viewport = Vector2.new(1024, 768)
require("./quick")
local always = "require(game.ReplicatedStorage.Shared.Config).eventTiming.seconds = 900"
Config.eventTiming.seconds = 900
headless.client(a, always)
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
task.wait(1.5)

local function press(player, name)
	local center = headless.client(
		player,
		[[
		local b = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild(..., true)
		assert(b, "manca il pulsante " .. ...)
		return b.AbsolutePosition + b.AbsoluteSize / 2
	]],
		name
	)
	headless.tap(player, center)
	task.wait(0.25)
end
headless.screenshot(a, { Path = "7-tablet-evento" })
press(a, "Throw")
task.wait(0.6)
headless.screenshot(a, { Path = "7-tablet-mira" })
press(a, "Launch")
task.wait(Rules.show(2, true).total + 0.75)
press(a, "Menu")
press(a, "Rebirth")
headless.screenshot(a, { Path = "8-tablet-rinascita" })
press(a, "Close")
assert(a.leaderstats.Finds.Value == 1, "il lancio dal tablet non parte")
print("tablet ok")
