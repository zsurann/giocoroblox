--!strict
-- TIME CHAOS: le fasi dall'ora, i limiti, il conto dei moltiplicatori, i pacchi e il premio di presenza.
local Config = require("../src/shared/Config")
local Rules = require("../src/shared/Rules")

local start = 1798800000
for _, minutes in Config.chaos.lengths do
	local length = minutes * 60
	local quarter = length / 4
	local phase, left = Rules.chaos(start, length, start - 90)
	assert(phase == 0 and left == 90, "conto alla rovescia")
	for index = 1, 4 do
		local first, whole = Rules.chaos(start, length, start + (index - 1) * quarter)
		local last, rest = Rules.chaos(start, length, start + index * quarter - 1)
		assert(first == index and whole == quarter and last == index and rest == 1, `fase {index} di {minutes} minuti`)
	end
	assert(Rules.chaos(start, length, start + length) == nil, "non finisce")
	for _, wait in Config.chaos.waits do
		assert(Rules.chaosAllowed(minutes, wait))
	end
end
assert(#Config.chaos.phases == 4 and Config.chaos.phases[1].luck == 3 and Config.chaos.phases[4].luck == 10)
assert(Config.chaos.phases[4].cash == 2 and Config.buffs[1].id == "cash")
for _, wrong in { { 11, 0 }, { 10, 1 }, { "10", 0 }, { 0 / 0, 0 }, {} } :: { { any } } do
	assert(not Rules.chaosAllowed(wrong[1], wrong[2]))
end
local row = { at = start, start = start + 300, duration = 600, by = 1 }
assert(Rules.chaosValid(row, start))
for _, wrong in
	{
		{ at = start + 3600, start = start + 3600, duration = 600, by = 1 },
		{ at = start, start = start + 9e6, duration = 600, by = 1 },
		{ at = start, start = start, duration = 6e6, by = 1 },
		{ at = start, start = start, duration = 600 },
		5,
	} :: { any }
do
	assert(not Rules.chaosValid(wrong, start), "riga sbagliata accettata")
end

-- Potenziamento e fase si moltiplicano, e togliere l'uno lascia l'altro.
Rules.setLive("luck", 2)
Rules.setLive("luck", 10, true)
assert(Rules.live.luck == 20)
Rules.setLive("luck", 1)
assert(Rules.live.luck == 10)
Rules.setLive("luck", 1, true)
assert(Rules.live.luck == 1)

-- Un pacco: soldi in secondi di guadagno (mai meno del minimo), un lancio d'oro raro e con un tetto.
local save = Rules.newSave()
local parcel = Config.chaos.parcel
local cash, golden = Rules.chaosParcel(save, start, 0, 0.99)
assert(cash == math.floor(math.max(parcel.least, Rules.income(save, 0) * parcel.cash)) and golden == 0)
assert(save.cash == cash)
local before, got = save.golden, 0
for _ = 1, 50 do
	local _, one = Rules.chaosParcel(save, start, 0, 0)
	got += one
end
assert(got == parcel.most and save.golden == before + got, "tetto dei lanci d'oro")

-- Presenza: il 60% della durata, una volta sola, e un nuovo spettacolo ricomincia da zero.
for _ = 1, 359 do
	Rules.chaosSecond(save, start)
end
assert(not Rules.chaosReward(save, start, 600), "premio con meno del 60%")
Rules.chaosSecond(save, start)
before = save.golden
assert(Rules.chaosReward(save, start, 600) and save.golden == before + Config.chaos.golden)
assert(save.souvenirs.trail_chaos and Rules.styleOpen(save, Rules.style("trail", "chaos") :: Config.Style))
assert(not Rules.chaosReward(save, start, 600), "premio due volte")
Rules.repair(save)
assert(save.chaos.paid and save.souvenirs.trail_chaos, "il salvataggio perde TIME CHAOS")
Rules.chaosSecond(save, start + 5000)
assert(save.chaos.seconds == 1 and not save.chaos.paid)

-- La fortuna mostrata è quella del sorteggio: lo spettacolo pesa sulle stesse liste.
local plain = Rules.markOutcomes(1)
Rules.setLive("mark", 3, true)
local raised = Rules.markOutcomes(1)
assert(raised[2].weight == plain[2].weight * 3 and raised[1].weight == plain[1].weight)
Rules.setLive("mark", 1, true)
print("TIME CHAOS ok")
