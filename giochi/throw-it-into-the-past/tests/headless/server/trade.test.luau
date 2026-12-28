-- Scambi e rinascita sul server vero: richieste truccate, ripensamenti, uscite a metà, salvataggio.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config = require(rs.Shared.Config)
local Rules = require(rs.Shared.Rules)
Config.cooldownSlack = math.huge -- niente attese tra un lancio e l'altro
Config.objects[1].income = 1e17 -- soldi subito, per comprare tutto dal flusso vero
Config.eventTiming.seconds = 0

local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
local function listen(player)
	headless.client(
		player,
		[[
		local rs = game.ReplicatedStorage
		rs.State.OnClientEvent:Connect(function(save) _G.save = save end)
		rs.Trade.OnClientEvent:Connect(function(view) _G.view = view end)
		rs.TradeAsk.OnClientEvent:Connect(function(id) _G.asked = id end)
	]]
	)
	player:SetAttribute("CanTrade", true)
end
local function get(player, name)
	return headless.client(player, "return _G[...]", name)
end
local function send(player, remote, ...)
	headless.client(player, `game.ReplicatedStorage.{remote}:FireServer(...)`, ...)
	task.wait(0.15)
end
-- Dalla sacca esce l'oggetto che serve alla prova.
local wanted
local release = Rules.release
function Rules.release(save, ...)
	save.next = wanted or save.next
	return release(save, ...)
end
local function throwAt(player, object, era)
	assert(get(player, "save").objects[object], object .. " non è nella sacca")
	wanted = object
	local power = Rules.power(get(player, "save"))
	local function lands(at)
		return Rules.aim(power, Rules.cursor(at), false, era).era == era
	end
	local now
	repeat
		task.wait()
		now = workspace:GetServerTimeNow()
	until lands(now - 0.04) and lands(now) and lands(now + 0.06)
	send(player, "Throw", workspace:GetServerTimeNow(), false, false, era) -- il freno tiene il lancio in quell'epoca
	task.wait(0.3) -- con la rete lenta la richiesta arriva dopo: fino ad allora vale l'oggetto scelto
	wanted = nil
end
local function artifacts(player)
	for _, plot in workspace.Map:GetChildren() do
		if plot:GetAttribute("Owner") == player.UserId then
			return plot.Finds:GetAttributes()
		end
	end
	error("nessun museo")
end
local function agree(first, second)
	send(first, "Trade", "ask", second.UserId)
	send(second, "Trade", "ask", first.UserId)
	assert(get(first, "view") and get(second, "view"), "lo scambio non si apre")
end

task.wait(2)
for _, player in { a, b } do
	listen(player)
	send(player, "Throw", workspace:GetServerTimeNow())
	task.wait(1.5)
end
task.wait(14) -- il lancio di prima deve atterrare: in volo non ci si allena
Config.hourglasses[1].sand = 15000 -- con un giro di clessidra a arriva fino alla quarta epoca, b resta all'inizio
send(a, "Train", "start")
task.wait(Config.training.flip + 0.5)
send(a, "Train", "stop")
Config.hourglasses[1].sand = 1
assert(get(a, "save").force == 15000, "la Clessidra non dà forza")
local function bag(player, level)
	for _ = 1, level * 2 do -- due richieste arrivate insieme valgono una: si riprova
		if get(player, "save").bag < level then
			send(player, "BuyBag")
		end
	end
	task.wait(0.3)
end
bag(a, Rules.bagLevel(#Config.objects))
bag(b, Rules.bagLevel(2))
assert(get(a, "save").bag >= Rules.bagLevel(#Config.objects) and get(b, "save").bag >= Rules.bagLevel(2), "la sacca")
throwAt(a, "lotus", 1)
throwAt(a, "hourglass", 1)
throwAt(a, "hourglass", 4)
throwAt(a, "crown", 1)
throwAt(b, "hourglass", 1)
throwAt(b, "lotus", 1)
local before = get(a, "save")
assert(
	before.finds.hourglass_castle and before.finds.crown_grandpa and before.finds.hourglass_grandpa,
	"lanci di preparazione"
)

-- Chi non può scambiare non apre nulla; un rifiuto blocca chi insiste.
a:SetAttribute("CanTrade", false)
send(b, "Trade", "ask", a.UserId)
assert(get(a, "asked") == nil)
a:SetAttribute("CanTrade", true)
send(a, "Trade", "ask", a.UserId)
send(a, "Trade", "ask", 0 / 0)
send(a, "Trade", "ask", "b")
send(a, "Trade", "offer", "lotus_grandpa")
assert(not get(a, "view"))
send(b, "Trade", "ask", a.UserId)
assert(get(a, "asked") == b.UserId)
send(a, "Trade", "decline", b.UserId)
headless.client(a, "_G.asked = nil")
send(b, "Trade", "ask", a.UserId)
assert(get(a, "asked") == nil, "il rifiuto non blocca nuove richieste")

-- Offerte: solo ciò che si ha e che l'altro può ricevere.
agree(a, b)
for _, bad in { "hourglass_castle", "crown_grandpa", "nope", 7, { 1 } } do -- troppo antico, oggetto non comprato, falsi
	send(a, "Trade", "offer", bad)
end
assert(#get(a, "view").mine == 0, "offerta non valida accettata")
send(a, "Trade", "offer", "lotus_grandpa")
send(a, "Trade", "ready", true)
assert(get(a, "view").meReady == false, "regalo accettato: servono due lati")
send(b, "Trade", "offer", "hourglass_grandpa")
send(a, "Trade", "ready", true)
send(b, "Trade", "ready", true)
assert(get(a, "view").endsAt, "il conto alla rovescia non parte")

-- Il trucco classico: cambiare l'offerta all'ultimo. Deve fermare tutto.
task.wait(2)
send(b, "Trade", "offer", "lotus_grandpa")
local view = get(a, "view")
assert(not view.endsAt and not view.meReady and not view.theyReady, "cambio all'ultimo non annulla il pronto")
task.wait(5)
assert(get(a, "view") and get(a, "save").finds.lotus_grandpa, "scambio partito dopo un cambio")
send(b, "Trade", "offer", "lotus_grandpa") -- torna com'era

-- Durante lo scambio niente lanci e niente rinascita.
local copies = get(a, "save").finds.lotus_grandpa.copies
send(a, "Throw", workspace:GetServerTimeNow())
send(a, "Rebirth")
assert(get(a, "save").finds.lotus_grandpa.copies == copies, "si può lanciare durante lo scambio")

-- Scambio vero: i conti tornano per copie totali, e i musei si aggiornano.
local function total(key)
	local x, y = get(a, "save").finds[key], get(b, "save").finds[key]
	return (if x then x.copies else 0) + (if y then y.copies else 0)
end
local seeds, coins = total("lotus_grandpa"), total("hourglass_grandpa")
send(a, "Trade", "ready", true)
send(b, "Trade", "ready", true)
task.wait(Config.trade.countdown + 0.5)
assert(not get(a, "view") and not get(b, "view"), "lo scambio non si chiude")
assert(
	not get(a, "save").finds.lotus_grandpa and not get(b, "save").finds.hourglass_grandpa,
	"il reperto dato è rimasto"
)
assert(total("lotus_grandpa") == seeds and total("hourglass_grandpa") == coins, "copie create o perse")
assert(not artifacts(a).lotus_grandpa and artifacts(b).lotus_grandpa)
assert(artifacts(a).hourglass_grandpa and not artifacts(b).hourglass_grandpa)

-- Uscire durante il conto alla rovescia: nessuno perde nulla, e al rientro il risultato resta.
throwAt(b, "hourglass", 1)
agree(a, b)
send(a, "Trade", "offer", "hourglass_grandpa")
send(b, "Trade", "offer", "lotus_grandpa")
send(a, "Trade", "ready", true)
send(b, "Trade", "ready", true)
local id, name = b.UserId, b.Name
local kept = get(b, "save").finds.lotus_grandpa.copies
headless.leave(b)
task.wait(6)
assert(not get(a, "view") and get(a, "save").finds.hourglass_grandpa, "l'uscita dell'altro ha tolto un reperto")
b = headless.join(id, name)
task.wait(3)
listen(b)
send(b, "Title", "auto") -- fa arrivare lo stato aggiornato
assert(get(b, "save").finds.lotus_grandpa.copies == kept, "scambio non salvato")

-- Rinascita: serve il museo richiesto, poi riparte da zero con il bonus.
send(a, "Rebirth")
assert(a.leaderstats.Rebirths.Value == 0, "rinascita senza abbastanza reperti")
for era = 1, 4 do
	for _, object in Config.objects do
		if not get(a, "save").finds[Rules.key(object.id, Config.eras[era].id)] then
			throwAt(a, object.id, era)
		end
	end
end
assert(a.leaderstats.Finds.Value >= Config.rebirth.firstFinds, `reperti: {a.leaderstats.Finds.Value}`)
send(a, "BuyTrail", "berry")
assert(a:GetAttribute("Trail") == "berry")
send(a, "Rebirth")
local reborn = get(a, "save")
assert(a:GetAttribute("Trail") == "auto" and not next(reborn.trails))
assert(a.leaderstats.Rebirths.Value == 1 and reborn.rebirths == 1 and a.leaderstats.Finds.Value == 0)
assert(
	reborn.cash == 0
		and reborn.force == 0
		and reborn.hourglass == 1
		and reborn.bag == 1
		and reborn.mastery.lotus > 0
		and not reborn.objects.hourglass
		and next(reborn.finds) == nil
)
task.wait(2) -- i lanci ancora in volo non devono riportare reperti
assert(next(artifacts(a)) == nil, "il museo non si è svuotato")
print("scambi e rinascita ok")
