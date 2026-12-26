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
local function orb(player, index, seen)
	headless.client(player, "game.ReplicatedStorage.Orb:FireServer(...)", index, seen)
end
local function count()
	return headless.client(a, "return #_G.orbs")
end

orb(a, 1, 0.8) -- nessun viaggio in corso
while math.abs(Rules.cursor(workspace:GetServerTimeNow()) - 0.3) > 0.03 do
	task.wait()
end
headless.client(a, "game.ReplicatedStorage.Throw:FireServer(...)", workspace:GetServerTimeNow())
local started = os.clock()
orb(a, 1, 0.8) -- troppo presto
task.wait(0.2)
assert(count() == 0, "una sfera presa fuori tempo")

local throw = headless.client(a, "return _G.throw")
assert(throw.clicks >= 1 and throw.clicks <= 5, "una scoperta senza sfere")
local show = Rules.show(throw.era, true, nil, nil, throw.clicks)
local first = Config.show.windup + show.flight + show.omen + Rules.orbs(show, throw.clicks)[1].at
task.wait(started + first + 0.3 - os.clock())
for _, junk in { 0, -1, 1.5, 0 / 0, 1 / 0, "1", { 1 } } do
	orb(a, junk, 0.8)
end
for _, junk in { 0 / 0, "0.8", { 1 } } do -- da quanto la vedeva: solo un numero
	orb(a, 1, junk)
end
orb(a, 1)
orb(b, 1, 0.8) -- il viaggio è di un altro
task.wait(0.2)
assert(count() == 0, "una sfera finta è stata accettata")
orb(a, 1, 1e9) -- quanto l'ha vista lo dice il client, ma entro gli scarti di rete
orb(a, 1, 0.8)
task.wait(0.2)
assert(count() == 1, `la sfera vale {count()} volte`)
local better = headless.client(a, "return _G.orbs[1]")
assert(better.size >= throw.size and better.mark >= throw.mark, "la sfera ha peggiorato il reperto")

task.wait(Rules.show(throw.era, true, "midnight", nil, throw.clicks).total)
local save = headless.client(a, "return _G.save")
local find = save.finds[Rules.key("lotus", Config.eras[throw.era].id)]
assert(
	find.size == better.size and find.mark == better.mark and find.copies >= 1,
	"il reperto salvato non è quello mostrato"
)
assert(#headless.client(a, "return _G.news") == 1, "la scoperta non viene annunciata al suo proprietario")
print("sfere ok")
