--!strict
local Artifacts = require("../src/shared/Artifacts")
local Config = require("../src/shared/Config")
local EconomyMath = require("../src/shared/EconomyMath")
local Rules = require("../src/shared/Rules")

-- Ogni ricetta ha nome e modello, e nessun nome è ripetuto.
local names: { [string]: boolean } = {}
for _, object in Config.objects do
	assert(#Artifacts.objects[object.id] > 0, `manca il modello di {object.id}`)
	for _, era in Config.eras do
		local artifact = Artifacts.finds[Rules.key(object.id, era.id)]
		assert(artifact and #artifact.parts > 0, `manca {object.id} + {era.id}`)
		assert(not names[artifact.name], `nome doppio: {artifact.name}`)
		names[artifact.name] = true
	end
end

-- Mira: estremi, epoca giusta, anni dentro l'epoca, per ogni livello.
for level = 0, Config.reach.maxLevel do
	local reach = Rules.reach(level)
	for step = 0, 1000 do
		local aim = Rules.aim(level, step / 1000)
		local era = Config.eras[aim.era]
		assert(aim.years >= era.from and aim.years <= era.to, `anni fuori epoca al livello {level}`)
	end
	for era = 1, math.ceil(reach - 1e-9) do
		local visible = math.min(1, reach - (era - 1))
		local aim = Rules.aim(level, (era - 1 + visible / 2) / reach)
		assert(aim.era == era and aim.perfect, `il centro dell'epoca {era} deve essere PERFECT`)
	end
end
assert(Rules.aim(0, 0).years == 10)
assert(Rules.aim(Config.reach.maxLevel, 1).era == 6 and Rules.aim(Config.reach.maxLevel, 1).years == 230e6)
assert(Rules.aim(0, 5).era == Rules.aim(0, 1).era and Rules.aim(0, -5).years == 10)

-- Probabilità: sommano a 100 e la fortuna aumenta i reperti grandi.
for _, perfect in { false, true } do
	for _, hot in { false, true } do
		local sum = 0
		for _, percent in EconomyMath.oddsPercent(Rules.sizeOutcomes(Rules.luck(perfect, hot, 1))) do
			sum += percent
		end
		assert(math.abs(sum - 100) < 1e-9)
	end
end
assert(Rules.rollSize(1, 0) == 1 and Rules.rollSize(24, 1) == #Config.sizes)
local plain = EconomyMath.oddsPercent(Rules.sizeOutcomes(1))
local lucky = EconomyMath.oddsPercent(Rules.sizeOutcomes(Rules.luck(true, true, 1)))
assert(lucky.Colossal > plain.Colossal * 2.5)

-- Museo: una copia non peggiora mai il reperto.
local save = Rules.newSave()
assert(Rules.record(save, "seed_grandpa", 3, 1) == true)
local before = Rules.income(save, 0)
assert(Rules.record(save, "seed_grandpa", 1, 1) == false)
assert(save.finds.seed_grandpa.size == 3 and save.finds.seed_grandpa.copies == 2)
assert(Rules.income(save, 0) > before)
assert(math.abs(Rules.income(save, 2) / Rules.income(save, 0) - 1.2) < 1e-9)

-- Guadagni: orologio tornato indietro non toglie soldi.
save.cash, save.lastSeen = 100, 1000
Rules.settle(save, 900, 0)
assert(save.cash == 100)
Rules.settle(save, 910, 0)
assert(math.abs(save.cash - (100 + 10 * Rules.income(save, 0))) < 1e-9)

-- Offline: primo accesso zero, poi metà resa e tetto di 8 ore.
local fresh = Rules.newSave()
Rules.record(fresh, "seed_grandpa", 1, 1)
assert(Rules.settleOffline(fresh, 5000) == 0)
assert(Rules.settleOffline(fresh, 5000 + 100) == math.floor(100 * 1.1 * 0.5))
assert(Rules.settleOffline(fresh, 5100 + 30 * 86400) == math.floor(8 * 3600 * 1.1 * 0.5))

-- Acquisti: niente saldo negativo, niente doppioni, niente id inventati.
local buyer = Rules.newSave()
assert(not Rules.buyReach(buyer) and not Rules.buyObject(buyer, "coin"))
buyer.cash = Config.objects[2].price
assert(Rules.buyObject(buyer, "coin") and buyer.cash == 0)
buyer.cash = 1e15
assert(not Rules.buyObject(buyer, "coin") and not Rules.buyObject(buyer, "nope") and not Rules.buyObject(buyer, 5))
buyer.cash = math.huge
while Rules.buyReach(buyer) do
end
assert(buyer.reach == Config.reach.maxLevel and Rules.reach(buyer.reach) == #Config.eras)

-- Salvataggi rovinati si riparano.
local broken = Rules.newSave()
broken.cash = 0 / 0
broken.reach = 9999
broken.rebirths = -2
broken.objects = { coin = true, hack = true }
broken.finds = { seed_dino = { size = 99, copies = -3 }, fake = { size = 1, copies = 1 } }
Rules.repair(broken)
assert(broken.rebirths == 0 and broken.cash == 0 and broken.reach == Config.reach.maxLevel)
assert(broken.objects.seed and broken.objects.coin and not broken.objects.hack)
assert(broken.finds.seed_dino.size == 4 and broken.finds.seed_dino.copies == 1 and not broken.finds.fake)

-- L'epoca fortunata cambia ogni giorno e le tocca tutte.
local seen: { [number]: boolean } = {}
for day = 0, #Config.eras - 1 do
	seen[Rules.hotEra(day * 86400 + 5)] = true
end
assert(#seen == #Config.eras)

-- Eventi: tutti si alternano, durano quanto detto, e il conto alla rovescia torna.
local timing = Config.eventTiming
local eventSeconds: { [string]: number } = {}
for second = 0, timing.every * #Config.events - 1 do
	local event, active, left = Rules.eventAt(second)
	assert(left > 0 and left <= timing.every)
	if active then
		eventSeconds[event.id] = (eventSeconds[event.id] or 0) + 1
		local _, still = Rules.eventAt(second + left - 0.5)
		local _, over = Rules.eventAt(second + left)
		assert(still and not over)
	else
		local next, started = Rules.eventAt(second + left)
		assert(started and next.id == event.id)
	end
end
for _, event in Config.events do
	assert(eventSeconds[event.id] == timing.seconds, `durata sbagliata: {event.id}`)
end

-- Cursore: sempre tra 0 e 1, tocca gli estremi, e in SLOW TIME va alla metà della velocità.
local function speed(from: number): number
	local total = 0
	for step = 0, 999 do
		local a, b = Rules.cursor(from + step / 100), Rules.cursor(from + (step + 1) / 100)
		assert(a >= 0 and a <= 1)
		total += math.abs(b - a)
	end
	return total
end
local slowStart = 1.8e9 + timing.every * 3 -- ora realistica, multipla del giro di eventi
while Rules.eventAt(slowStart).id ~= "slow" do
	slowStart += timing.every
end
assert(math.abs(speed(slowStart) / speed(slowStart + timing.every - timing.seconds + 1) - 2) < 0.05)

-- Rinascita: solo con abbastanza scoperte; azzera tutto tranne il bonus.
local reborn = Rules.newSave()
assert(not Rules.rebirth(reborn))
for _, object in Config.objects do
	for _, era in Config.eras do
		if Rules.discoveries(reborn) < Config.rebirth.firstFinds then
			Rules.record(reborn, Rules.key(object.id, era.id), 1, 1)
		end
	end
end
reborn.cash, reborn.reach, reborn.objects.coin, reborn.lastSeen = 5e9, 20, true, 77
assert(Rules.rebirth(reborn) and not Rules.rebirth(reborn))
assert(reborn.rebirths == 1 and reborn.cash == 0 and reborn.reach == 0 and reborn.lastSeen == 77)
assert(reborn.objects.seed and not reborn.objects.coin and next(reborn.finds) == nil)
assert(Rules.multiplier(reborn, 0) == 2)
assert(Rules.rebirthFinds(1) == 24 and Rules.rebirthFinds(99) == 36)

-- Scambi: tutto o niente, nessuna copia creata o persa.
local function trader(keys: { [string]: { number } }): Rules.Save
	local new = Rules.newSave()
	new.reach = 20 -- fino alla quarta epoca
	new.objects.coin = true
	for key, find in keys do
		Rules.record(new, key, find[1], find[2])
	end
	return new
end
local function prepare(id: string, x: Rules.Save, offerX: { string }, y: Rules.Save, offerY: { string }): boolean
	return Rules.prepareTrade(
		id,
		100,
		{ userId = 1, save = x, offer = offerX },
		{ userId = 2, save = y, offer = offerY }
	)
end
local function swap(x: Rules.Save, offerX: { string }, y: Rules.Save, offerY: { string }, done: boolean): boolean
	if not prepare("id", x, offerX, y, offerY) then
		return false
	end
	Rules.finishTrade(x, done)
	Rules.finishTrade(y, done)
	return true
end
local a = trader({ seed_grandpa = { 4, 3 }, coin_castle = { 1, 1 }, seed_dino = { 1, 1 } })
local b = trader({ seed_grandpa = { 1, 2 }, coin_pirate = { 2, 5 } })
local function untouched(): boolean
	return a.finds.seed_grandpa.copies == 3 and b.finds.seed_grandpa.copies == 2 and b.finds.coin_pirate.copies == 5
end
for _, offers in
	{
		{ {}, { "coin_pirate" } }, -- regalo
		{ { "seed_grandpa" }, {} },
		{ { "seed_dino" }, { "coin_pirate" } }, -- epoca che b non raggiunge
		{ { "seed_grandpa", "seed_grandpa" }, { "coin_pirate" } }, -- doppio
		{ { "coin_ice" }, { "coin_pirate" } }, -- non posseduto
		{ { "nope" }, { "coin_pirate" } },
	} :: { { { string } } }
do
	assert(not swap(a, offers[1], b, offers[2], true) and untouched(), "scambio non valido accettato")
end
assert(not swap(a, { "seed_grandpa" }, a, { "coin_castle" }, true))
assert(
	swap(a, { "seed_grandpa" }, b, { "coin_pirate" }, false) and untouched(),
	"uno scambio annullato ha spostato reperti"
)
-- finché uno scambio è in sospeso non se ne apre un altro; chiuderlo due volte non cambia nulla
assert(prepare("1", a, { "seed_grandpa" }, b, { "coin_pirate" }) and untouched())
assert(not prepare("2", a, { "coin_castle" }, b, { "seed_grandpa" }))
for _, save in { a, b, a, b } do
	Rules.repair(save) -- come dopo un rientro
	Rules.finishTrade(save, true)
end
assert(not a.finds.seed_grandpa and a.finds.coin_pirate.size == 2 and a.finds.coin_pirate.copies == 5)
assert(not b.finds.coin_pirate and b.finds.seed_grandpa.size == 4 and b.finds.seed_grandpa.copies == 5)
-- nello storico c'è solo lo scambio riuscito, una volta, e non cambia se il reperto cresce dopo
assert(#a.history == 1 and #b.history == 1 and a.history[1].with == 2 and b.history[1].with == 1)
Rules.record(a, "coin_pirate", 4, 10)
Rules.rebirth(a)
Rules.repair(a)
assert(a.history[1].gave.seed_grandpa.copies == 3 and a.history[1].got.coin_pirate.copies == 5)
assert(Rules.ago(5) == "just now" and Rules.ago(7300.5) == "2h ago" and Rules.ago(90000) == "1d ago")
-- lo stesso reperto da entrambi i lati si scambia davvero
local c, d = trader({ seed_grandpa = { 3, 1 } }), trader({ seed_grandpa = { 1, 7 } })
assert(swap(c, { "seed_grandpa" }, d, { "seed_grandpa" }, true))
assert(
	c.finds.seed_grandpa.copies == 7 and d.finds.seed_grandpa.size == 3 and c.finds.seed_grandpa ~= d.finds.seed_grandpa
)
for _ = 1, Config.trade.historySize + 5 do
	assert(swap(c, { "seed_grandpa" }, d, { "seed_grandpa" }, true))
end
assert(#c.history == Config.trade.historySize, "lo storico cresce senza limite")
-- lo spettacolo: più lontano è più lungo, i doppioni sono rapidi, il reperto cade prima della fine
for era = 1, #Config.eras do
	local new, copy = Rules.show(era, true), Rules.show(era, false)
	assert(
		copy.total < 2.6 and copy.total < new.total and new.landAt < new.total and new.total < 8,
		"durata dello spettacolo sbagliata"
	)
	assert(era == 1 or new.total > Rules.show(era - 1, true).total)
end
print("regole ok")
