--!strict
-- Un giocatore medio simulato: mira all'epoca più utile, sbaglia un po', compra appena può.
local Config = require("../src/shared/Config")
local Rules = require("../src/shared/Rules")

local SECONDS_PER_THROW = 6
local AIM_ERROR = 0.05 -- deviazione della mira, in frazione di barra

local function simulate(seed: number): { [string]: number }
	math.randomseed(seed)
	local save = Rules.newSave()
	local times: { [string]: number } = {}
	local now = 1
	save.lastSeen = now
	local function mark(name: string)
		times[name] = times[name] or now
	end
	while now < 12 * 3600 and Rules.discoveries(save) < #Config.objects * #Config.eras do
		now += SECONDS_PER_THROW
		Rules.settle(save, now, 0)
		-- obiettivo: la ricetta mancante che rende di più, altrimenti la migliore
		local reach = Rules.reach(save.reach)
		local bestObject, bestEra, bestScore = 1, 1, -1
		for objectIndex, object in Config.objects do
			for era = 1, math.ceil(reach - 1e-9) do
				if save.objects[object.id] then
					local score = object.income * Config.eras[era].income
					if not save.finds[Rules.key(object.id, Config.eras[era].id)] then
						score += 1e9 -- prima le ricette mancanti
					end
					if score > bestScore then
						bestObject, bestEra, bestScore = objectIndex, era, score
					end
				end
			end
		end
		local center = (bestEra - 1 + math.min(1, reach - bestEra + 1) / 2) / reach
		local error = (math.random() + math.random() + math.random() - 1.5) * 2 * AIM_ERROR
		local aim = Rules.aim(save.reach, center + error)
		local size = Rules.rollSize(aim.perfect, false, math.random())
		Rules.record(save, Config.objects[bestObject].id, aim.era, size)
		mark(`era {aim.era}`)
		for _, object in Config.objects do
			if Rules.buyObject(save, object.id) then
				mark(`oggetto {object.id}`)
			end
		end
		while Rules.buyReach(save) do
			mark("prima gittata")
			mark(`gittata {save.reach}`)
		end
		mark(`{Rules.discoveries(save)} scoperte`)
	end
	return times
end

local RUNS = 21
local all: { [string]: { number } } = {}
for seed = 1, RUNS do
	for name, seconds in simulate(seed) do
		all[name] = all[name] or {}
		table.insert(all[name], seconds)
	end
end
local function median(name: string): number
	local list = all[name] or {}
	while #list < RUNS do
		table.insert(list, math.huge)
	end
	table.sort(list)
	return list[RUNS // 2 + 1] / 60
end

local names = { "prima gittata" }
for index = 2, 6 do
	table.insert(names, `oggetto {Config.objects[index].id}`)
	table.insert(names, `era {index}`)
end
for _, name in { "10 scoperte", "20 scoperte", "30 scoperte", "36 scoperte" } do
	table.insert(names, name)
end
for _, name in names do
	print(string.format("%-16s %7.1f min", name, median(name)))
end

assert(median("prima gittata") <= 1, "il primo acquisto deve arrivare entro un minuto")
assert(median("oggetto coin") <= 2, "il secondo oggetto deve arrivare entro 2 minuti")
assert(median("era 3") <= 8, "la terza epoca deve arrivare nella prima sessione")
assert(median("36 scoperte") >= 60 and median("36 scoperte") <= 360, "museo completo tra 1 e 6 ore")
