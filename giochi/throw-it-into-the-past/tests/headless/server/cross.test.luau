--!strict
-- Il primo lancio che attraversa il presente, col server vero: arriva nel futuro, vale come primo una volta sola, e gli argomenti
-- sbagliati non fanno danni.
local rs = game:GetService("ReplicatedStorage")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local player = game:GetService("Players"):GetPlayers()[1]
local ahead = Config.past + 1
Config.force.start = Config.eras[ahead].force * 1.5
task.wait(3)
headless.client(
	player,
	[[
	game.ReplicatedStorage.Threw.OnClientEvent:Connect(function(throw) _G.throw = throw end)
	game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)
]]
)
local function throw(brake: string): any
	headless.client(player, "_G.throw = nil")
	while Rules.cursor(workspace:GetServerTimeNow()) < 0.97 do -- il cursore in cima, come chi prende PERFECT
		task.wait()
	end
	headless.client(player, `game.ReplicatedStorage.Throw:FireServer(workspace:GetServerTimeNow(), false, {brake})`)
	task.wait(0.3)
	return headless.client(player, "return _G.throw")
end

local first = throw("nil")
local era = Config.eras[first.era]
assert(first.era == ahead and first.first and first.full, `primo passaggio: epoca {first.era}, {first.first}`)
assert(first.years >= era.from and first.years <= era.to, `anni {first.years}`)
local save = headless.client(player, "return _G.save")
assert(save.crossed and save.finds[Rules.key(first.object, era.id)], "il passaggio non è salvato")
local show = Rules.show(first.era, true)
assert(show.present > 0 and show.cross + show.present < show.tunnel, "nel viaggio non c'è posto per la piazza")

local trip = Rules.reveal(Rules.key(first.object, era.id), first.size, first.mark, true)
task.wait(Rules.show(first.era, true, trip, Rules.rank(first.size, first.mark), first.clicks, first.rarity).total + 0.5)
assert(player.leaderstats.Finds.Value >= 1, "il lancio non porta nessun reperto")
local second = throw([["sì"]])
assert(second and second.era >= ahead and not second.first, "il secondo passaggio vale ancora come primo, o non parte")
print("passaggio ok")
