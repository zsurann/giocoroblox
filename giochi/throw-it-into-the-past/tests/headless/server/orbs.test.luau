-- Le sfere del tempo: solo durante il proprio viaggio, solo al loro momento, una volta sola, e non peggiorano mai.
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config = require(rs.Shared.Config)
local Rules = require(rs.Shared.Rules)

local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
task.wait(3)
for _, player in { a, b } do
	headless.client(
		player,
		[[
		_G.orbs, _G.news = {}, {}
		game.ReplicatedStorage.Orb.OnClientEvent:Connect(function(better) table.insert(_G.orbs, better) end)
		game.ReplicatedStorage.News.OnClientEvent:Connect(function(news) table.insert(_G.news, news) end)
		game.ReplicatedStorage.Threw.OnClientEvent:Connect(function(throw) _G.throw = throw end)
		game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)
	]]
	)
end
local function orb(player, index)
	headless.client(player, "game.ReplicatedStorage.Orb:FireServer(...)", index)
end
local function count()
	return headless.client(a, "return #_G.orbs")
end

orb(a, 1) -- nessun viaggio in corso
while math.abs(Rules.cursor(workspace:GetServerTimeNow(), 0) - 0.3) > 0.03 do
	task.wait()
end
headless.client(a, "game.ReplicatedStorage.Throw:FireServer(...)", "lotus", workspace:GetServerTimeNow())
local started = os.clock()
orb(a, 1) -- troppo presto
task.wait(0.2)
assert(count() == 0, "una sfera presa fuori tempo")

local throw = headless.client(a, "return _G.throw")
local show = Rules.show(throw.era, true)
local first = Config.show.windup + show.flight + Rules.orbs(throw.era, show.tunnel)[1]
task.wait(started + first + 0.3 - os.clock())
for _, junk in { 2, 0, -1, 1.5, 0 / 0, 1 / 0, "1", { 1 } } do
	orb(a, junk)
end
orb(b, 1) -- il viaggio è di un altro
task.wait(0.2)
assert(count() == 0, "una sfera finta è stata accettata")
orb(a, 1)
orb(a, 1)
task.wait(0.2)
assert(count() == 1, `la sfera vale {count()} volte`)
local better = headless.client(a, "return _G.orbs[1]")
assert(better.size >= throw.size and better.mark >= throw.mark, "la sfera ha peggiorato il reperto")

task.wait(Rules.show(throw.era, true, "midnight").total)
local save = headless.client(a, "return _G.save")
local find = save.finds[Rules.key("lotus", Config.eras[throw.era].id)]
assert(
	find.size == better.size and find.mark == better.mark and find.copies >= 1,
	"il reperto salvato non è quello mostrato"
)
assert(#headless.client(a, "return _G.news") == 1, "la scoperta non viene annunciata al suo proprietario")
print("sfere ok")
