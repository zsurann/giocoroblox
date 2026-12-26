-- Spedizioni e Paradosso sul server vero: partenza, richieste truccate, ritorno anche dopo essere usciti, forziere una volta sola.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local a = Players:GetPlayers()[1]
task.wait(3)
local function listen()
	headless.client(
		a,
		[[
		game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)
		game.ReplicatedStorage.Voyage.OnClientEvent:Connect(function(what, voyage, chest) _G.last, _G.chest = what, chest end)
	]]
	)
end
listen()
local function send(remote, ...)
	headless.client(a, `game.ReplicatedStorage.{remote}:FireServer(...)`, ...)
	task.wait(0.4)
end
local function save()
	return headless.client(a, "return _G.save")
end

while math.abs(Rules.cursor(workspace:GetServerTimeNow()) - 0.3) > 0.03 do
	task.wait()
end
send("Throw", workspace:GetServerTimeNow())
task.wait(Rules.show(1, true, "midnight").total + 2)
local key = next(save().finds)
assert(key, "nessuna creatura")

for _, bad in
	{
		{ "go" },
		{ "go", key },
		{ "go", key, 99, 1 },
		{ "go", key, 1, 0 / 0 },
		{ "go", "x", 1, 1 },
		{ {}, 1 },
		{ "open", 1, 1 },
	}
do
	send("Voyage", table.unpack(bad))
end
assert(#save().voyages == 0, "una richiesta truccata fa partire una spedizione")
send("Voyage", "go", key, 1, 3)
assert(#save().voyages == 1 and headless.client(a, "return _G.last") == "go", "la spedizione non parte")
assert(not table.find(save().pen, key), "chi è in viaggio sta ancora nel recinto")
send("Voyage", "go", key, 1, 1)
assert(#save().voyages == 1, "la stessa creatura parte due volte")
local at = save().voyages[1].at
send("Voyage", "open", 1, at)
assert(#save().voyages == 1, "il forziere si apre prima del ritorno")

Config.voyages.trips[3].hours = 0 -- è tornata
local golden = save().golden
send("Voyage", "open", 1, at + 1)
assert(#save().voyages == 1, "si apre il forziere di un'altra partenza")
send("Voyage", "open", 1, at)
send("Voyage", "open", 1, at)
local now = save()
local chest = headless.client(a, "return _G.chest")
assert(#now.voyages == 0 and #chest.finds == Config.voyages.trips[3].finds, "il forziere non si apre")
assert(now.golden == golden + Config.voyages.trips[3].golden and now.lifetime.voyages == 1, "premio doppio")
for _, find in chest.finds do
	assert(now.finds[find.key], `manca {find.key}`)
end
print("spedizioni ok")

send("Paradox")
send("Paradox", { 1 })
assert(save().paradoxes == 0, "un Paradosso senza rinascite")
Config.paradox.first = 0
send("Paradox")
local after = save()
assert(after.paradoxes == 1 and next(after.finds) == nil and after.lifetime.voyages == 1)
assert(a.leaderstats.Finds.Value == 0 and a.leaderstats.Rebirths.Value == 0)
send("Paradox")
assert(save().paradoxes == 1, "due Paradossi di fila")
print("paradosso sul server ok")
