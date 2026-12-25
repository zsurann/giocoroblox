--!strict
-- Un giocatore medio simulato: mira all'epoca più utile, sbaglia un po', compra appena può.
local Config = require("../src/shared/Config")
local Rules = require("../src/shared/Rules")

local SECONDS_TO_AIM = 3.5 -- tra uno spettacolo e il lancio dopo
local ORBS_CAUGHT = 0.6
local AIM_ERROR = 0.05 -- deviazione della mira, in frazione di barra

local REBIRTHS = 6
local PAST = #Config.objects * Config.past
local EVERYTHING = #Config.objects * #Config.eras

-- Con `beyond` rinasce una volta sola, apre il Portale del Futuro e finisce tutto il museo.
-- Senza rinascite si ferma al museo completo; con le rinascite segna quanto dura ognuna.
local function simulate(seed: number, rebirths: boolean, rewards: boolean?, beyond: boolean?): { [string]: number }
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
		and (
			if rebirths then save.rebirths < REBIRTHS else Rules.discoveries(save) < if beyond then EVERYTHING else PAST
		)
	do
		now += SECONDS_TO_AIM
		Rules.settle(save, now, 0)
		-- obiettivo: la ricetta mancante che rende di più, altrimenti la migliore
		local bestObject, bestEra, bestScore = 1, 1, -1
		for objectIndex, object in Config.objects do
			for era in Config.eras do
				if save.objects[object.id] and Rules.reached(save, era) then
					local score = object.income * Config.eras[era].income
					if not save.finds[Rules.key(object.id, Config.eras[era].id)] then
						score += 1e15 -- prima le ricette mancanti
					end
					if score > bestScore then
						bestObject, bestEra, bestScore = objectIndex, era, score
					end
				end
			end
		end
		local ahead = Rules.isAhead(bestEra)
		local level = if ahead then save.leap else save.reach
		local reach, place = Rules.reach(level, ahead), bestEra - Rules.before(ahead)
		local center = (place - 1 + math.min(1, reach - place + 1) / 2) / reach
		local error = (math.random() + math.random() + math.random() - 1.5) * 2 * AIM_ERROR
		local aim = Rules.aim(level, center + error, ahead)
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
			for _ = 1, Rules.far(aim.era) do
				caught += if math.random() < ORBS_CAUGHT then 1 else 0
			end
			save.lifetime.orbs += caught
			local more = luck * Rules.orbLuck(caught)
			size, matter = Rules.rollSize(more, first), Rules.rollMark(more, second)
			Rules.record(save, key, size, matter, 0)
		end
		now += Rules.show(aim.era, full, Rules.reveal(key, size, matter, full)).total
		Rules.advance(save, streak, size, matter)
		Rules.recordBest(save, key, Rules.rarity(size, matter))
		Rules.fuse(save, key) -- l'officina, appena ci sono le copie
		if (now - start) % Config.visitor.every < 20 and math.random() < 0.15 then -- metà dei visitatori se ne va felice
			save.lifetime.visitors += 1
			Rules.earn(save, Config.visitor.gift * Rules.income(save, 0))
			save.golden += Config.visitor.golden
		end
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
		while Rules.buyReach(save, true) do
			mark(`futuro {save.leap}`)
		end
		mark(`{Rules.discoveries(save)} scoperte`)
		if (rebirths or beyond and save.rebirths == 0) and Rules.rebirth(save) then
			Rules.grow(save, Config.tree[(save.rebirths - 1) % #Config.tree + 1].id)
			times[`rinascita {save.rebirths}`] = now - lastRebirth
			lastRebirth = now
		end
		if rewards then
			for _, item in Config.achievements do
				Rules.claim(save, item.id)
			end
		end
	end
	return times
end

local RUNS = 101
local all: { [string]: { number } } = {}
local base, paid = {}, {}
for seed = 1, RUNS do
	local times = simulate(seed, false, true)
	local whole = simulate(seed, false, true, true)
	for name in whole do
		if string.find(name, "futuro") then
			times[name] = whole[name]
		end
	end
	times.tutto = whole[`{EVERYTHING} scoperte`]
	local without = simulate(seed, true)
	for name, seconds in simulate(seed, true, true) do
		if string.find(name, "rinascita") then
			times[name] = seconds
			base[name] = (base[name] or 0) + without[name]
			paid[name] = (paid[name] or 0) + seconds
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

local FULL = PAST
local names = { "prima gittata" }
for index = 2, #Config.objects do
	table.insert(names, `oggetto {Config.objects[index].id}`)
end
for index = 2, Config.past do
	table.insert(names, `era {index}`)
end
for share = 1, 8 do
	table.insert(names, `{FULL * share // 8} scoperte`)
end
for index = 1, REBIRTHS do
	table.insert(names, `rinascita {index}`)
end
for _, level in { 1, 9, 19, 29, 38 } do
	table.insert(names, `futuro {level}`)
end
table.insert(names, "tutto")
for _, name in names do
	print(string.format("%-20s %7.1f min", name, median(name)))
end

assert(median("prima gittata") <= 1, "il primo acquisto deve arrivare entro un minuto")
assert(median("oggetto hourglass") <= 2, "il secondo oggetto deve arrivare entro 2 minuti")
assert(median("era 3") <= 8, "la terza epoca deve arrivare nella prima sessione")
local full = median(`{FULL} scoperte`)
assert(full >= 120 and full <= 600, "museo completo tra 2 e 10 ore")
assert(median("futuro 1") <= 120, "il Portale del Futuro deve aprirsi in una serata")
assert(median("tutto") <= 720, "tutto il museo in meno di 12 ore")
assert(median("rinascita 1") >= 8 and median("rinascita 1") <= 30, "prima rinascita nella prima sessione")
for index = 2, REBIRTHS do
	assert(median(`rinascita {index}`) <= 90, "ogni rinascita deve stare in una sessione lunga")
end

-- Stessi semi, premi riscossi appena pronti.
local fastest = 1
for index = 1, REBIRTHS do
	local name = `rinascita {index}`
	local ratio = paid[name] / base[name]
	fastest = math.min(fastest, ratio)
	print(string.format("%s con premi: %+.2f%%", name, (ratio - 1) * 100))
end
assert(fastest >= 0.97, "rinascita troppo veloce con i premi")
