-- Per le prove dove lo spettacolo non conta: solo reperti comuni e, tra il lancio e casa, mezzo secondo di attesa.
-- Lo spettacolo vero lo provano phone.test, pc.test e reveals.test.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
for _, list in { Config.sizes, Config.marks } do
	for index = 2, #list do
		list[index].weight = 1e-9
	end
end
local short = [[
	local Config = require(game.ReplicatedStorage.Shared.Config)
	Config.show.new = { flight = 0.2, tunnel = 0.1, perEra = 0, breach = 0, back = 0, backPerEra = 0, land = 0.1 }
	Config.reveals.sand = { open = 0.1, hold = 0.1 }
]]
Config.show.new = { flight = 0.2, tunnel = 0.1, perEra = 0, breach = 0, back = 0, backPerEra = 0, land = 0.1 }
Config.reveals.sand = { open = 0.1, hold = 0.1 }
require("./ready")
for _, player in game:GetService("Players"):GetPlayers() do
	headless.client(player, short .. [[
		require(game.Players.LocalPlayer.PlayerScripts:WaitForChild("Client"):WaitForChild("Cinematic")).play = function()
			task.wait(1)
		end
	]])
end
return true
