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
		for _, percent in EconomyMath.oddsPercent(Rules.sizeOutcomes(perfect, hot)) do
			sum += percent
		end
		assert(math.abs(sum - 100) < 1e-9)
	end
end
assert(Rules.rollSize(false, false, 0) == 1 and Rules.rollSize(true, true, 1) == #Config.sizes)
local plain = EconomyMath.oddsPercent(Rules.sizeOutcomes(false, false))
local lucky = EconomyMath.oddsPercent(Rules.sizeOutcomes(true, true))
assert(lucky.Colossal > plain.Colossal * 2.5)

-- Museo: una copia non peggiora mai il reperto.
local save = Rules.newSave()
assert(Rules.record(save, "seed", 1, 3) == true)
local before = Rules.income(save, 0)
assert(Rules.record(save, "seed", 1, 1) == false)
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
Rules.record(fresh, "seed", 1, 1)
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
broken.objects = { coin = true, hack = true }
broken.finds = { seed_dino = { size = 99, copies = -3 }, fake = { size = 1, copies = 1 } }
Rules.repair(broken)
assert(broken.cash == 0 and broken.reach == Config.reach.maxLevel)
assert(broken.objects.seed and broken.objects.coin and not broken.objects.hack)
assert(broken.finds.seed_dino.size == 4 and broken.finds.seed_dino.copies == 1 and not broken.finds.fake)

-- L'epoca fortunata cambia ogni giorno e le tocca tutte.
local seen: { [number]: boolean } = {}
for day = 0, #Config.eras - 1 do
	seen[Rules.hotEra(day * 86400 + 5)] = true
end
assert(#seen == #Config.eras)
print("regole ok")
