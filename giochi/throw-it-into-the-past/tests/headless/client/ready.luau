-- Aspetta che la schermata di caricamento abbia finito per tutti.
require("./open")
for _, player in game:GetService("Players"):GetPlayers() do -- la ruota che si presenta da sola la prova wheel.test
	headless.client(player, "game.Players.LocalPlayer:SetAttribute('NoWheel', true)")
end
for _, player in game:GetService("Players"):GetPlayers() do
	while not headless.client(player, [[return game.Players.LocalPlayer:GetAttribute("Loaded") == true]]) do
		task.wait(0.1)
	end
end
return true
