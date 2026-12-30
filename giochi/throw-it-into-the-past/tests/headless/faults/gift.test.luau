--!nocheck
-- Un regalo arrivato su un server vecchio, che non conosce il prodotto: resta in attesa e arriva col primo server aggiornato.
local Players = game:GetService("Players")
local Owner = require(game.ServerScriptService.Server.Owner)
local rs = game.ReplicatedStorage
local Config = require(rs.Shared.Config)
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
local id, other, name = a.UserId, b.UserId, b.Name
Owner.is = function(player)
	return player.UserId == id
end
headless.users = { [other] = { Name = name } }
local function rejoin()
	b = headless.join(other, name)
	headless.client(b, "game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)")
	b:WaitForChild("leaderstats", 20)
	task.wait(3)
	headless.client(b, "game.ReplicatedStorage.Title:FireServer('auto')")
	task.wait(1)
	return headless.client(b, "return _G.save.given.force2 == true")
end
local function leave()
	headless.leave(b)
	task.wait(4)
end
task.wait(3)
leave()
headless.client(a, "game.ReplicatedStorage.Owner:FireServer('give', ...)", name, "gift_force2")
task.wait(4)
local product = Config.productById.gift_force2
Config.productById.gift_force2 = nil
assert(not rejoin(), "un prodotto sconosciuto è stato consegnato")
leave()
Config.productById.gift_force2 = product
assert(rejoin(), "il regalo è andato perso su un server vecchio")
print("regalo in attesa ok")
