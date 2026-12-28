-- Il registro degli scambi: DataStore che fallisce, uscite durante il salvataggio, server caduto in ogni punto.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config = require(rs.Shared.Config)
Config.eventTiming.seconds = 0
local data, trades = DataStoreService:GetDataStore(`PlayerData{Config.saves}`), DataStoreService:GetDataStore("Trades")
local faults = headless.datastore

local ids, names = {}, {}
local current = {}
for index, player in Players:GetPlayers() do
	ids[index], names[index], current[index] = player.UserId, player.Name, player
end

local function fresh(store, key)
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	return (store:GetAsync(key, options))
end
local function send(index, remote, ...)
	headless.client(current[index], `game.ReplicatedStorage.{remote}:FireServer(...)`, ...)
	task.wait(0.15)
end
local function leave()
	for index = 1, 2 do
		if current[index] then
			headless.leave(current[index])
			current[index] = nil
		end
	end
	task.wait(4)
end
local function join(index)
	local player = headless.join(ids[index], names[index])
	current[index] = player
	headless.client(player, "game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)")
	player:WaitForChild("leaderstats", 20)
	task.wait(1)
	player:SetAttribute("CanTrade", true)
	send(index, "Title", "auto") -- fa arrivare lo stato aggiornato
end
-- Mette sul disco i dati di un giocatore, come li avrebbe lasciati un server ormai spento.
local function write(index, save)
	data:UpdateAsync(`User_{ids[index]}`, function(old)
		old.Data = save
		old.MetaData.ActiveSession = nil
		return old
	end)
end
local function newSave(key)
	local finds = { [key] = { size = 2, copies = 3 } }
	local save = require(rs.Shared.Rules).newSave()
	save.bag, save.finds = 5, finds
	return save
end
local function finds(index)
	return headless.client(current[index], "return _G.save").finds
end
-- L'unica regola che conta: ogni reperto sta in un museo solo, e lo scambio è avvenuto per entrambi o per nessuno.
local function check(swapped, what)
	local mine, theirs = finds(1), finds(2)
	local seedOwner, coinOwner = if swapped then theirs else mine, if swapped then mine else theirs
	assert(seedOwner.lotus_grandpa and seedOwner.lotus_grandpa.copies == 3 and not seedOwner.hourglass_grandpa, what)
	assert(
		coinOwner.hourglass_grandpa and coinOwner.hourglass_grandpa.copies == 3 and not coinOwner.lotus_grandpa,
		what
	)
end
local function reset()
	leave()
	write(1, newSave("lotus_grandpa"))
	write(2, newSave("hourglass_grandpa"))
	join(1)
	join(2)
	check(false, "preparazione")
end
local function shake() -- fino all'istante in cui parte il salvataggio
	send(1, "Trade", "ask", ids[2])
	send(2, "Trade", "ask", ids[1])
	send(1, "Trade", "offer", "lotus_grandpa")
	send(2, "Trade", "offer", "hourglass_grandpa")
	send(1, "Trade", "ready", true)
	headless.client(current[2], "game.ReplicatedStorage.Trade:FireServer('ready', true)")
	task.wait(Config.trade.countdown)
end
local function disk(index)
	return fresh(data, `User_{ids[index]}`).Data
end

-- 1) DataStore che fallisce: si riprova e lo scambio si chiude una volta sola. Durante il salvataggio non si ferma più.
task.wait(3)
reset()
faults.configure({ latencyMs = 400 })
faults.failNext("UpdateAsync", 1)
shake()
task.wait(0.2)
send(1, "Trade", "cancel")
send(1, "Trade", "offer", "lotus_grandpa")
send(1, "Rebirth")
local id, before
for _ = 1, 100 do -- fotografa il disco quando entrambe le intenzioni sono scritte
	local x, y = disk(1), disk(2)
	if x.pending and y.pending then
		id, before = x.pending.id, { x, y }
		assert(y.pending.id == id)
		break
	end
	task.wait(0.1)
end
assert(before, "le intenzioni non arrivano sul disco")
task.wait(12)
faults.configure({ latencyMs = 0 })
send(1, "Title", "auto")
send(2, "Title", "auto")
check(true, "scambio non completato dopo un errore del DataStore")
local row = fresh(trades, id)
assert(row.done and row.gave[tostring(ids[1])].lotus_grandpa.copies == 3, "riga del registro sbagliata")

-- 2) Server caduto dopo la decisione: ognuno completa la sua parte, anche se rientra da solo.
leave()
write(1, before[1])
write(2, before[2])
join(1)
assert(finds(1).hourglass_grandpa and not finds(1).lotus_grandpa, "lo scambio deciso non si completa")
join(2)
check(true, "caduta dopo la decisione")

-- 3) Server caduto prima della decisione, con una sola intenzione salvata: non è successo nulla.
leave()
for index = 1, 2 do
	local history = disk(index).history
	assert(#history == 1 and history[1].with == ids[3 - index], "lo storico non segue lo scambio ritrovato al rientro")
end
trades:RemoveAsync(id)
write(1, before[1])
write(2, newSave("hourglass_grandpa"))
join(1)
join(2)
check(false, "caduta prima della decisione")
assert(fresh(trades, id).done == false)
-- e il vecchio server, se si risveglia, non può più decidere il contrario
local Ledger = require(game.ServerScriptService.Server.Ledger)
local late = Ledger.decide(id, { done = true, at = os.time() }, ids, function()
	return true
end)
assert(late == false, "una decisione è stata cambiata")
faults.failNext("UpdateAsync", 2)
local retried = Ledger.decide("prova", { done = true, at = os.time() }, ids, function()
	return true
end)
assert(retried and fresh(trades, "prova").done, "il registro non riprova")

-- 4) Uno esce mentre si salva: qualunque sia l'esito, i due musei restano d'accordo.
for _, delay in { 0.1, 0.7, 1.1 } do
	reset()
	faults.configure({ latencyMs = 500 })
	shake()
	task.wait(delay)
	headless.leave(current[1])
	current[1] = nil
	task.wait(8)
	faults.configure({ latencyMs = 0 })
	join(1)
	send(2, "Title", "auto")
	local swapped = finds(1).hourglass_grandpa ~= nil
	check(swapped, `uscita dopo {delay} s`)
	print(`uscita dopo {delay} s: {if swapped then "scambiato" else "annullato"}`)
end

-- 5) DataStore spento a lungo prima della decisione: si annulla e si torna a giocare.
reset()
faults.configure({ outage = 60 })
shake()
task.wait(Config.trade.saveTries * 5 + 2)
send(1, "Title", "auto")
send(2, "Title", "auto")
check(false, "disco spento")
send(1, "Throw", workspace:GetServerTimeNow())
assert(finds(1).lotus_grandpa.copies > 3 or finds(1).lotus_pirate, "dopo l'annullo non si può lanciare")
print("registro ok")
