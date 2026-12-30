-- Aspetta che la prima creatura lanciata sia atterrata: Finds sale solo lì, per non rovinare la sorpresa.
local HOME = "return require(game.Players.LocalPlayer.PlayerScripts.Client.Hud).atHome()"
return function(...)
	local till = os.clock() + 45
	for _, player in { ... } do
		while player.leaderstats.Finds.Value < 1 and os.clock() < till do
			task.wait(0.1)
		end
		while not headless.client(player, HOME) and os.clock() < till do
			task.wait(0.1)
		end
	end
	task.wait(1)
end
