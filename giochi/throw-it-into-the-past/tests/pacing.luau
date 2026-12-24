--!strict
-- Un giocatore medio simulato: mira all'epoca più utile, sbaglia un po', compra appena può.
local Config = require("../src/shared/Config")
local Rules = require("../src/shared/Rules")

local SECONDS_TO_AIM = 3.5 -- tra uno spettacolo e il lancio dopo
local ORBS_CAUGHT = 0.6
local AIM_ERROR = 0.05 -- deviazione della mira, in frazione di barra

local REBIRTHS = 6

-- Senza rinascite si ferma al museo completo; con le rinascite segna quanto dura ognuna.
local function simulate(seed: number, rebirths: boolean): { [string]: number }
	math.randomseed(seed)
	local save = Rules.newSave()
	local times: { [string]: number } = {}
	local start = 1.8e9 + math.random(0, 2700) -- gli eventi arrivano a orario fisso
	local now, lastRebirth = start, start
	save.lastSeen = now
	local function mark(name: string)
		times[name] = times[name] or now - start
	end
	while
		now - start < 24 * 3600
		and (if rebirths then save.rebirths < REBIRTHS else Rules.discoveries(save) < #Config.objects * #Config.eras)
	do
		now += SECONDS_TO_AIM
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
		local event, active = Rules.eventAt(now)
		Rules.startDay(save, now // 1)
		local golden = save.golden > 0 and Rules.discoveries(save) >= 3
		save.golden -= if golden then 1 else 0
		local luck, streak = Rules.throwLuck(save, aim, now, golden)
		local first, second = math.random(), math.random()
		local size, matter = Rules.rollSize(luck, first), Rules.rollMark(luck, second)
		save.streak = streak
		local key = Rules.key(Config.objects[bestObject].id, Config.eras[aim.era].id)
		local full = Rules.record(save, key, size, matter, if active then event.copies else 1)
			or Rules.rarity(size, matter) >= Config.show.rare
		if full then -- le sfere prese in viaggio
			local caught = 0
			for _ = 1, aim.era do
				caught += if math.random() < ORBS_CAUGHT then 1 else 0
			end
			local more = luck * Rules.orbLuck(caught)
			size, matter = Rules.rollSize(more, first), Rules.rollMark(more, second)
			Rules.record(save, key, size, matter, 0)
		end
		now += Rules.show(aim.era, full, Rules.reveal(key, size, matter, full)).total
		Rules.advance(save, streak, size, matter)
		save.best = math.max(save.best, Rules.rarity(size, matter))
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
		if rebirths and Rules.rebirth(save) then
			times[`rinascita {save.rebirths}`] = now - lastRebirth
			lastRebirth = now
		end
	end
	return times
end

local RUNS = 21
local all: { [string]: { number } } = {}
for seed = 1, RUNS do
	local times = simulate(seed, false)
	for name, seconds in simulate(seed, true) do
		if string.find(name, "rinascita") then
			times[name] = seconds
		end
	end
	for name, seconds in times do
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
for index = 2, #Config.eras do
	if Config.objects[index] then
		table.insert(names, `oggetto {Config.objects[index].id}`)
	end
	table.insert(names, `era {index}`)
end
for _, name in
	{ "10 scoperte", "20 scoperte", "30 scoperte", "36 scoperte", "48 scoperte", "56 scoperte", "64 scoperte" }
do
	table.insert(names, name)
end
for index = 1, REBIRTHS do
	table.insert(names, `rinascita {index}`)
end
for _, name in names do
	print(string.format("%-16s %7.1f min", name, median(name)))
end

assert(median("prima gittata") <= 1, "il primo acquisto deve arrivare entro un minuto")
assert(median("oggetto hourglass") <= 2, "il secondo oggetto deve arrivare entro 2 minuti")
assert(median("era 3") <= 8, "la terza epoca deve arrivare nella prima sessione")
assert(median("64 scoperte") >= 60 and median("64 scoperte") <= 360, "museo completo tra 1 e 6 ore")
assert(median("rinascita 1") >= 8 and median("rinascita 1") <= 30, "prima rinascita nella prima sessione")
for index = 2, REBIRTHS do
	assert(median(`rinascita {index}`) <= 90, "ogni rinascita deve stare in una sessione lunga")
end
