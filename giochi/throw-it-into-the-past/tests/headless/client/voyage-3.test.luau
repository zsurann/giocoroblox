-- Un passaggio successivo, breve, durante il quale chi lancia muore e rinasce.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Voyages = require("./voyages")
local a = game:GetService("Players"):GetPlayers()[1]
Voyages.voyage(Config.past + 1, false, false)
while not Voyages.client("return workspace:FindFirstChild('Present') ~= nil") do
	task.wait()
end
a.Character.Humanoid.Health = 0
task.wait(0.4)
a:LoadCharacterAsync()
local later = Voyages.finish("di nuovo, morendo")
local stay = later.crossed - later.times.cross
assert(stay > 1.2 and stay < 1.7 and not later.mystery, `il secondo passaggio dura {stay} s`)
