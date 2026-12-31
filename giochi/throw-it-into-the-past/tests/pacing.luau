--!strict
-- Un giocatore medio simulato: si allena alla Clessidra, lancia, sbaglia un po', compra appena può.
local Config = require("../src/shared/Config")
local Rules = require("../src/shared/Rules")
local process = require("@lune/process")
local serde = require("@lune/serde")
local task = require("@lune/task")

local SECONDS_TO_AIM = 3 -- tra uno spettacolo e il lancio dopo
local ORBS_SHARP, ORBS_CAUGHT = 0.6, 0.85 -- quante ne prende nel verde, e in tutto
local PERFECT, FRAME = 0.4, 0.08 -- quante volte ci riesce
local GRAINS_CAUGHT = 0.7
local BLOCK = 40 -- secondi alla Clessidra prima di tornare a lanciare
local REPEATS = 6 -- lanci con la stessa forza prima di toccare TRAIN, che il gioco mostra dopo quattro

local REBIRTHS = 6
local CROSSING = `era {Config.past + 1}`
local PAST = #Config.objects * Config.past

-- Con `beyond` rinasce una volta sola e attraversa il presente.
-- Senza rinascite si ferma all'ultima epoca; con le rinascite segna quanto dura ognuna.
local function simulate(seed: number, rebirths: boolean, rewards: boolean?, beyond: boolean?): { [string]: number }
	math.randomseed(seed)
	local save = Rules.newSave()
	local times: { [string]: number } = {}
	local start = 1.8e9 + math.random(0, 2700) -- gli eventi arrivano a orario fisso
	local now, lastRebirth = start, start
	save.lastSeen = now
	Rules.startSeason(save, now)
	local repeats, trained, thrown, counted = 1, 0, 0, now -- il tutorial: un lancio, poi ci si allena
	local function mark(name: string)
		times[name] = times[name] or now - start
	end
	-- Le epoche note, più quella dopo il presente appena la forza basta: il primo lancio senza freno la scopre.
	local function open(era: number): boolean
		return Rules.reached(save, era) or era == Config.past + 1 and Rules.power(save) >= Config.eras[era].force
	end
	while
		now - start < 24 * 3600
		and (if rebirths then save.rebirths < REBIRTHS else times[`raggiunta {#Config.eras}`] == nil)
	do
		-- l'epoca dopo è sempre meglio: si lancia nella più lontana a cui si arriva
		local bestEra = 1
		for era in Config.eras do
			bestEra = if open(era) then era else bestEra
		end
		if repeats <= 0 then -- quando il gioco mostra TRAIN si va alla Clessidra
			local training = Config.training
			local start, grain, rush = now, now + training.grain.first, 0
			while now - start < BLOCK do
				if now >= grain then
					grain = now + (training.grain.every[1] + training.grain.every[2]) / 2
					rush = if math.random() < GRAINS_CAUGHT then now + training.rush.seconds else 0
				end
				now += if now < rush then training.rush.flip else training.flip
				Rules.settle(save, now, 0)
				Rules.flip(save, now < rush)
				while Rules.buyHourglass(save) do
					mark(`clessidra {save.hourglass}`)
				end
			end
			trained += now - start
			repeats = REPEATS
			for era in Config.eras do
				if open(era) then
					mark(`raggiunta {era}`)
				end
			end
			continue
		end
		now += SECONDS_TO_AIM
		Rules.settle(save, now, 0)
		local luckyHit = math.random()
		local fraction = if luckyHit < FRAME
			then 0.98
			elseif luckyHit < FRAME + PERFECT then 0.9
			else 0.55 + math.random() * 0.31
		local aim = Rules.aim(Rules.power(save), fraction, bestEra)
		local event, active = Rules.eventAt(now)
		Rules.startDay(save, now // 1)
		Rules.claimStreak(save, now // 86400, math.random) -- anche senza premi: il primo giorno dà i lanci d'oro che prima arrivavano da soli
		local golden = save.golden > 0 and Rules.discoveries(save) >= 3
		save.golden -= if golden then 1 else 0
		local luck, streak = Rules.throwLuck(save, aim, now, golden)
		save.streak = streak
		thrown += 1
		local rolls = Rules.release(save, aim.era, luck, if active then event.copies else 1, math.random)
		repeats -= 1
		for _, roll in rolls do
			mark(`stella {Rules.stars(save, roll.object)}`)
			mark(`oggetto {roll.object}`)
		end
		local hero = rolls[1]
		local key, size, matter = hero.key, hero.size, hero.mark
		local level, clicks = Rules.rollLevel(luck, golden or Rules.luckyIn(save) == 0, math.random)
		save.dry = if level == 1 then save.dry + 1 else 0
		local record = Rules.reach(save, aim)
		local full = hero.isNew or math.round(hero.rarity) >= Config.show.rare or level > 1
		clicks = if full then clicks else 0
		local quick = full and not record and Rules.quick(save, level, rolls)
		if clicks > 0 then -- le sfere prese in viaggio
			local caught = 0
			for _ = 1, clicks do
				local hit = math.random()
				caught += if hit < ORBS_SHARP then 1 elseif hit < ORBS_CAUGHT then Config.orb.late else 0
			end
			local more = luck * Rules.orbLuck(level, caught, clicks)
			size, matter = Rules.rollSize(more, hero.units[1]), Rules.rollMark(more, hero.units[2])
			Rules.record(save, key, size, matter, 0)
		end
		times.veloci = (times.veloci or 0) + (if full then 0 else 60)
		now += Rules.throwShow(aim.era, full, key, size, matter, clicks, rolls, quick).total
		Rules.advance(save, streak, size, matter)
		Rules.recordBest(save, key, Rules.rarity(size, matter))
		for _, roll in rolls do -- l'officina, appena ci sono le copie
			Rules.fuse(save, roll.key)
		end
		if (now - start) % Config.visitor.every < 20 and math.random() < 0.15 then -- metà dei visitatori se ne va felice
			save.lifetime.visitors += 1
			Rules.earn(save, Config.visitor.gift * Rules.income(save, 0))
			save.golden += Config.visitor.golden
		end
		if save.pen[1] ~= nil then
			Rules.equipBest(save)
		end
		while Rules.buySlot(save) do
			mark(`posto {save.slots}`)
		end
		mark(`era {aim.era}`)
		while Rules.buyHand(save) do
			mark(`lancio {save.hands}`)
		end
		while Rules.buyHourglass(save) do
			mark(`clessidra {save.hourglass}`)
		end
		for index, item in Config.styles.trail do
			if Rules.buyTrail(save, item.id) then
				mark(`scia {index}`)
			end
		end
		mark(`{Rules.discoveries(save)} scoperte`)
		if (rebirths or beyond and save.rebirths == 0) and Rules.rebirth(save) then
			Rules.grow(save, Config.tree[(save.rebirths - 1) % #Config.tree + 1].id)
			times[`rinascita {save.rebirths}`] = now - lastRebirth
			lastRebirth = now
		end
		if rewards then
			Rules.claimAll(save)
			local today = now // 86400 -- e tutti i premi per chi gioca
			Rules.tickGifts(save, now - counted, today)
			Rules.tickBoosts(save, now - counted, function() end)
			counted = now
			Rules.claimPlayGifts(save)
			while Rules.spin(save, now, math.random) do
			end
			Rules.claimSeason(save)
		end
	end
	times.allenato, times.lanci = trained, thrown * 60
	return times
end

-- I semi non dipendono l'uno dall'altro: li spartiscono più processi. `lune run tests/pacing [quanti semi]`
local WORKERS = 4
local RUNS = tonumber(process.args[1]) or 101
local part = tonumber(process.args[2])
if part then
	local found = {}
	for seed = part, RUNS, WORKERS do
		local times = simulate(seed, false, true)
		local whole = simulate(seed, false, true, true)
		for name in whole do
			if string.find(name, "raggiunta 1[2-5]") or name == CROSSING then
				times[name] = whole[name]
			end
		end
		local without, base = simulate(seed, true), {}
		for name, seconds in simulate(seed, true, true) do
			if string.find(name, "rinascita") then
				times[name], base[name] = seconds, without[name]
			end
		end
		table.insert(found, { times = times, base = base })
	end
	print(serde.encode("json", found))
	return
end

local all: { [string]: { number } } = {}
local base, paid, squares = {}, {}, {} -- somme; `squares`: dei quadrati di quanto fanno guadagnare i premi
local done = 0
for worker = 1, WORKERS do
	task.spawn(function()
		local result = process.exec("lune", { "run", "tests/pacing", tostring(RUNS), tostring(worker) })
		assert(result.ok, result.stderr)
		for _, run in serde.decode("json", result.stdout) do
			for name, seconds in run.times do
				all[name] = all[name] or {}
				table.insert(all[name], seconds)
			end
			for name, seconds in run.base do
				base[name] = (base[name] or 0) + seconds
				paid[name] = (paid[name] or 0) + run.times[name]
				squares[name] = (squares[name] or 0) + (run.times[name] - seconds) ^ 2
			end
		end
		done += 1
	end)
end
while done < WORKERS do
	task.wait(0.1)
end
local function median(name: string): number
	local list = all[name] or {}
	while #list < RUNS do
		table.insert(list, math.huge)
	end
	table.sort(list)
	return list[RUNS // 2 + 1] / 60
end

local names = { "allenato", "lanci", "veloci", "stella 1", "stella 2", "stella 3", "stella 4", "stella 5" }
for index = 2, #Config.hourglasses do
	table.insert(names, `clessidra {index}`)
end
for index = 2, #Config.hands.prices + 1 do
	table.insert(names, `lancio {index}`)
end
for index = 2, #Config.styles.trail do
	table.insert(names, `scia {index}`)
end
for index = Config.pen.free + 1, Config.pen.most do
	table.insert(names, `posto {index}`)
end
for index = 2, #Config.objects do
	table.insert(names, `oggetto {Config.objects[index].id}`)
end
for index = 2, Config.past do
	table.insert(names, `raggiunta {index}`)
end
for share = 1, 5 do -- il resto del museo è la coda lunga: i tesori rari di ogni epoca
	table.insert(names, `{PAST * share // 8} scoperte`)
end
for index = 1, REBIRTHS do
	table.insert(names, `rinascita {index}`)
end
for era = Config.past + 1, #Config.eras do
	table.insert(names, `raggiunta {era}`)
end
table.insert(names, CROSSING)
for _, name in names do
	print(string.format("%-20s %7.1f min", name, median(name)))
end

assert(median("clessidra 2") <= 2, "la prima clessidra deve arrivare entro 2 minuti")
assert(median("oggetto hourglass") <= 2, "il secondo oggetto deve arrivare entro 2 minuti")
-- è un incrementale: ogni epoca del passato costa più minuti di quella prima, senza muri (mai più di tre volte tanto)
for era = 5, Config.past do
	local last = median(`raggiunta {era}`) - median(`raggiunta {era - 1}`)
	local before = median(`raggiunta {era - 1}`) - median(`raggiunta {era - 2}`)
	assert(last > before * 0.8 and last < before * 3, `epoca {era}: {last} minuti dopo {before}`)
end
assert(median("raggiunta 3") <= 8, "la terza epoca deve arrivare nella prima sessione")
-- I tesori escono a sorte: il museo intero è la coda lunga, la sua metà è la meta di chi gioca.
local half = median(`{PAST // 2} scoperte`)
assert(half >= 120 and half <= 600, "mezzo museo del passato tra 2 e 10 ore")
-- Non è più un secondo Portale aperto dalla rinascita, ma la fine del passato: entro il primo terzo o poco più di un viaggio di 13 ore.
assert(median(CROSSING) >= median(`raggiunta {Config.past}`), "il presente si attraversa prima dei nonni")
assert(median(CROSSING) <= 300, "il presente si deve attraversare entro 5 ore")
assert(median(`raggiunta {#Config.eras}`) <= 900, "l'ultima epoca in meno di 15 ore")
assert(median(`raggiunta {#Config.eras}`) >= 600, "le quindici epoche non si finiscono in un giorno")
assert(median("rinascita 1") >= 8 and median("rinascita 1") <= 30, "prima rinascita nella prima sessione")
for index = 2, REBIRTHS do
	assert(median(`rinascita {index}`) <= 90, "ogni rinascita deve stare in una sessione lunga")
end

-- Stessi semi, premi riscossi appena pronti: insieme le rinascite non accelerano oltre il 3%, e nessuna da sola, tolto l'errore
-- della misura (due deviazioni standard: con 101 semi una rinascita sola balla di qualche punto; con 2424 la terza fa -3,9%).
local without, with = 0, 0
for index = 1, REBIRTHS do
	local name = `rinascita {index}`
	local mean = (paid[name] - base[name]) / RUNS
	local wrong = math.sqrt((squares[name] / RUNS - mean ^ 2) / RUNS) * RUNS / base[name]
	local ratio = paid[name] / base[name]
	without += base[name]
	with += paid[name]
	print(string.format("%s con premi: %+.2f%% (± %.2f%%)", name, (ratio - 1) * 100, wrong * 200))
	assert(ratio + 2 * wrong >= 0.97, `{name} troppo veloce con i premi`)
end
print(string.format("rinascite con premi: %+.2f%%", (with / without - 1) * 100))
assert(with / without >= 0.97, "rinascite troppo veloci con i premi")
