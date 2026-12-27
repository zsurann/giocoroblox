--!strict
-- Solo il server sa quando il numero è arrivato. Una raffica non deve dare due premi.
local rs = game:GetService("ReplicatedStorage")
local Rules, Config = require(rs.Shared.Rules), require(rs.Shared.Config)
local player = game:GetService("Players"):GetPlayers()[1]
task.wait(3)
headless.client(
	player,
	[[
	_G.landed = 0
	game.ReplicatedStorage.News.OnClientEvent:Connect(function()
		_G.landed += 1
	end)
	game.ReplicatedStorage.Threw.OnClientEvent:Connect(function(throw)
		_G.throw = throw
	end)
	game.ReplicatedStorage.Throw:FireServer(workspace:GetServerTimeNow())
]]
)
local function landed()
	return headless.client(player, "return _G.landed")
end
local started = os.clock()
task.wait(0.25)
local throw = headless.client(player, "return _G.throw")
local key = Rules.key(throw.object, Config.eras[throw.era].id)
local scene = Rules.reveal(key, throw.size, throw.mark, true)
local show = Rules.show(throw.era, true, scene, Rules.rank(throw.size, throw.mark), throw.clicks, throw.rarity)
headless.client(player, "game.ReplicatedStorage.Skip:FireServer()")
task.wait(started + show.landAt - show.reveal + show.born + Config.show.skip + 0.1 - os.clock())
assert(landed() == 0, "salto prima della nascita")
headless.client(player, "game.ReplicatedStorage.Skip:FireServer(0/0)")
task.wait(0.15)
assert(landed() == 0, "accettati argomenti estranei")
headless.client(player, "for _ = 1, 4 do game.ReplicatedStorage.Skip:FireServer() end")
task.wait(0.2)
assert(landed() == 1 and os.clock() - started < show.landAt, "coda non saltata")
task.wait(show.reveal - show.born)
assert(landed() == 1, "atterraggio doppio")
print("salto ok")
