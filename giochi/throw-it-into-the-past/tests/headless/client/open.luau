-- Le prove di sempre cominciano con tutti i tasti, senza tutorial né prima schiusa garantita: quelli li prova start.test.
local function open()
	local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared") :: any
	local Config, Rules = require(Shared:WaitForChild("Config")), require(Shared:WaitForChild("Rules"))
	for name in Config.unlocks do
		Config.unlocks[name] = 0
	end
	Config.firstMark = 1
	Rules.lesson = function()
		return nil
	end
end
open()
for _, player in game:GetService("Players"):GetPlayers() do
	headless.client(
		player,
		[[
		local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
		local Config, Rules = require(Shared:WaitForChild("Config")), require(Shared:WaitForChild("Rules"))
		for name in Config.unlocks do
			Config.unlocks[name] = 0
		end
		Config.firstMark = 1
		Rules.lesson = function()
			return nil
		end
	]]
	)
end
return true
