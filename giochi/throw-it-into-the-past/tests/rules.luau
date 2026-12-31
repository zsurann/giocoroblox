--!strict
local Config = require("../src/shared/Config")
local EconomyMath = require("../src/shared/EconomyMath")
local Meshes = require("../src/shared/Meshes")
local Rules = require("../src/shared/Rules")

-- Ogni ricetta ha nome e modello, e nessun nome è ripetuto.
local names: { [string]: boolean } = {}
for _, object in Config.objects do
	assert(#Meshes.models[object.id] > 0, `manca il modello di {object.id}`)
	for _, era in Config.eras do
		local key = Rules.key(object.id, era.id)
		local name = Meshes.names[key]
		assert(name and #Meshes.models[key] > 0 and #Meshes.stars[key] > 90, `manca {key}`)
		assert(not names[name], `nome doppio: {name}`)
		names[name] = true
	end
end

-- L'ordine è quello del viaggio, dalla notte dei tempi in avanti; guadagno e forza stanno nel posto in fila: i primi 11 non cambiano.
-- Sono quelli ricalibrati quando la rete ha smesso di potenziarsi (tests/pacing): a pagare di più è l'epoca.
do
	local order = "space lava dino ice atlantis pharaoh viking castle samurai pirate grandpa neon robot mars end"
	local income = { 1, 6, 36, 250, 1800, 15000, 150000, 2e6, 3e7, 5e8, 7e9 }
	local force = { 5, 75, 750, 8000, 85000, 1e6, 8e6, 1.2e8, 1.6e9, 2.2e10, 2.5e11 }
	assert(Config.past == 11 and #string.split(order, " ") == #Config.eras)
	for place, id in string.split(order, " ") do
		local era, before = Config.eras[place], Config.eras[place - 1]
		assert(era.id == id and era.from < era.to, `{id} fuori posto`)
		assert(era.income == (income[place] or era.income) and era.force == (force[place] or era.force), id)
		assert(not before or era.income > before.income and era.force > before.force, `{id} costa meno di prima`)
		assert(
			not before
				or place == Config.past + 1
				or (if place > Config.past then era.from == before.to else era.to == before.from)
		)
	end
end

-- Le soglie nuove non riportano indietro nessuno: stessa epoca e stessa tappa di prima, una volta sola.
for era = 1, #Config.eras do
	for _, share in { 0, 0.4, 0.9 } do
		local from, to = Config.forceBefore[era], Config.forceBefore[era + 1]
		local save = Rules.newSave()
		save.course, save.force = 0, math.ceil(from * (to / from) ^ share)
		local power = Rules.power(save)
		if power >= to then
			continue
		end
		local depth = era - 1 + math.log(power / from) / math.log(to / from)
		Rules.repair(save)
		assert(Rules.depth(Rules.power(save)) >= depth - 1e-6, `{era} {share}: riportato indietro`)
		assert(Rules.depth(Rules.power(save)) <= depth + 0.35, `{era} {share}: portato troppo avanti`)
		local after = save.force
		Rules.repair(save)
		assert(save.force == after, "convertito due volte")
	end
end

-- Il viaggio svelto: dopo i primi lanci, senza rarità né sfere a mazzi; più corto dell'intero e mai per ciò che è raro.
do
	local save = Rules.newSave()
	local common =
		{ object = "lotus", key = "lotus_lava", size = 1, mark = 1, rarity = 2, isNew = true, units = { 0, 0 } }
	local rare = table.clone(common)
	rare.rarity = Config.show.quick.below
	assert(not Rules.quick(save, 1, { common }), "i primi lanci si guardano interi")
	save.lifetime.throws = Config.show.quick.after
	assert(Rules.quick(save, 2, { common }) and not Rules.quick(save, 3, { common }))
	assert(not Rules.quick(save, 1, { common, rare }))
	for era = 1, #Config.eras do
		for clicks = 0, 3 do
			local whole, swift =
				Rules.show(era, true, "sand", 1, clicks, 2), Rules.show(era, true, "sand", 1, clicks, 2, true)
			assert(swift.total < whole.total - 2 and swift.landAt < swift.total and swift.reveal > swift.born)
			assert(swift.total < 13, `viaggio svelto lungo {era} {clicks}: {swift.total}`)
			assert(#Rules.orbs(swift, clicks) == clicks)
			for _, orb in Rules.orbs(swift, clicks) do
				assert(orb.at > 0 and orb.at + Config.orb.seconds < swift.tunnel + swift.breach + swift.back + 1e-6)
			end
		end
	end
	local whole = Rules.show(3, true, "sand", 3, 1, 5000)
	assert(Rules.show(3, true, "sand", 3, 1, 5000, true).born == whole.born, "una rarità ha la sua schiusa intera")

	-- Il record: si batte una tappa alla volta, e resta dopo la rinascita.
	assert(Rules.reach(save, { era = 1, stage = 2, years = 1, perfect = false, frame = false }) == 0)
	assert(Rules.reach(save, { era = 1, stage = 2, years = 1, perfect = false, frame = false }) == nil)
	assert(Rules.reach(save, { era = 2, stage = 1, years = 1, perfect = false, frame = false }) == 2)
	assert(save.lifetime.reach == Rules.leg(2, 1))
	-- Quanto mancava: vero se bastava un PERFECT, altrimenti la forza in più, e niente se è lontana.
	save.force = Config.eras[3].force - Config.force.start
	assert(Rules.near(save, 2, false) == true and Rules.near(save, 2, true) == nil)
	save.force = Config.eras[3].force / 1.1 - Config.force.start
	assert(math.abs(Rules.near(save, 2, true) - 0.1) < 1e-9)
	save.force = Config.eras[3].force / 2 - Config.force.start
	assert(Rules.near(save, 2, true) == nil and Rules.near(save, #Config.eras, true) == nil)
end

-- La forza porta lontano su una linea sola: sempre di più, un'epoca alla volta, e forceAt è il contrario di depth.
for place, era in Config.eras do
	assert(math.abs(Rules.depth(era.force) - (place - 1)) < 1e-9, `{era.id}: soglia sbagliata`)
end
for step = 0, #Config.eras * 20 do
	local depth = step / 20
	assert(math.abs(Rules.depth(Rules.forceAt(depth)) - depth) < 1e-6, `andata e ritorno {depth}`)
	local power = Rules.forceAt(depth)
	local goal, era, stage, share = Rules.nextStage(power)
	if goal then
		assert(goal > power and share >= 0 and share < 1 + 1e-9)
		local aim = Rules.aim(goal, 0.9)
		assert(aim.era == era and aim.stage == stage, `la prossima tappa di {depth} non è {era} {stage}`)
	else
		assert(depth >= #Config.eras - 1 / Config.stages - 1e-6 and era == #Config.eras)
	end
end
assert(Rules.depth(1e300) == #Config.eras and Rules.depth(0) == 0)
-- Mira: più forte più avanti nel tempo; gli anni scendono fino al presente e poi risalgono. Il FROZEN SECOND va ancora più in là.
for exponent = 1.2, 18, 0.1 do
	local power, last = 10 ^ exponent, -math.huge
	for step = 0, 1000 do
		local aim = Rules.aim(power, step / 1000)
		local era, date = Config.eras[aim.era], if Rules.isAhead(aim.era) then aim.years else -aim.years
		assert(aim.years >= era.from and aim.years <= era.to and aim.stage >= 1 and aim.stage <= Config.stages)
		assert(date >= last, "più forte ma meno lontano")
		assert(aim.perfect == (step / 1000 >= Config.bar.perfect) and (aim.perfect or not aim.frame))
		last = date
	end
	assert(Rules.aim(power, 1, 1).era == 1 and Rules.aim(power, 1, 99).era == Rules.aim(power, 1).era, "freno")
end
assert(Rules.aim(Config.force.start, 1).era == 1, "il primo lancio resta al Big Bang")
assert(Rules.aim(1e300, 1).era == #Config.eras and Rules.aim(1e300, 1, Config.past).era == Config.past)
assert(Rules.aim(Config.eras[2].force / 1.1, 0.9).era == 1 and Rules.aim(Config.eras[2].force / 1.1, 1).era == 2)
assert(Rules.aim(100, 5).era == Rules.aim(100, 1).era and Rules.aim(100, -5).years == Rules.aim(100, 0).years)

-- Il futuro è "???" finché un lancio non attraversa il presente: basta la forza, senza rinascite, e poi resta scoperto.
do
	local save, new = Rules.newSave(), Config.past + 1
	save.force = 1e300
	local gift = Rules.key("crown", Config.eras[new].id)
	Rules.record(save, "lotus_grandpa", 1, 1, 1)
	assert(not Rules.crossed(save) and Rules.eraName(save, new) == "???" and Rules.eraName(save, 1) == "Big Bang")
	assert(not Rules.reached(save, new) and Rules.farthest(save) == Config.past and not Rules.canReceive(save, gift))
	assert(not Rules.explore(save, "lotus_grandpa", new, 1, 0), "una spedizione svela il futuro")
	assert(Rules.aim(Rules.power(save), 0.9).era > Config.past, "la forza non attraversa il presente")
	Rules.release(save, new, 1, 1, math.random)
	assert(Rules.crossed(save) and Rules.eraName(save, new) == Config.eras[new].name)
	assert(Rules.farthest(save) == #Config.eras and Rules.canReceive(save, gift))
	Rules.repair(save)
	for index = 1, 60 do
		save.finds[Rules.key(Config.objects[index % 16 + 1].id, Config.eras[index // 16 + 1].id)] =
			{ size = 1, mark = 1, copies = 1 }
	end
	assert(Rules.rebirth(save) and Rules.crossed(save) and Rules.farthest(save) == 1, "la rinascita nasconde il futuro")
	local early = Rules.newSave() -- chi aveva già creature del futuro prima della Rete
	early.finds.lotus_neon, early.crossed = { size = 1, mark = 1, copies = 1 }, nil :: any
	Rules.repair(early)
	assert(early.crossed)
end

-- La migrazione: le epoche si rinominano per posizione, una volta sola, ovunque stiano; il guadagno resta identico.
do
	local function find(copies: number): Rules.Find
		return { size = 2, mark = 3, copies = copies }
	end
	-- Lo stesso salvataggio scritto con gli id di ieri e con quelli di oggi: riparati devono essere uguali in tutto.
	local function write(eras: { string }, pals: { string }, format: number): Rules.Save
		local first, second, third, last = eras[1], eras[4], eras[6], eras[11]
		local save = Rules.newSave()
		save.format, save.slots, save.rebirths, save.force = format, 10, 3, 1e6
		save.best, save.bestKey = 5000, `crown_{second}`
		for index, era in { first, second, third, last } do
			save.finds[`lotus_{era}`], save.seen[`lotus_{era}`] = find(index), true
			save.finds[`crown_{era}`] = find(index)
			save.versions[`lotus_{era}`], save.shards[era], save.powers[era] = 7, 31, true
		end
		save.pen = { `lotus_{last}`, `crown_{second}`, `lotus_{first}` }
		for index, pal in pals do
			save.pals[pal] = 100 * index
		end
		save.souvenirs = { pal_jan = true, pal_dec = true }
		save.capsule = { key = `world_{third}`, at = 5, size = 1, mark = 2, copies = 3 }
		save.voyages = { { key = `lotus_{second}`, size = 1, mark = 1, era = 4, trip = 2, at = 9, life = 3 } }
		save.pending = { id = "x", at = 7, with = 2, give = { `lotus_{first}` }, get = { [`crown_{third}`] = find(9) } }
		save.history =
			{ { at = 1, with = 2, gave = { [`sword_{second}`] = find(1) }, got = { [`mask_{last}`] = find(2) } } }
		return save
	end
	local function same(a: any, b: any, path: string)
		assert(type(a) == type(b), path)
		if type(a) ~= "table" then
			assert(a == b, `{path}: {a} invece di {b}`)
			return
		end
		for key in a do
			same(a[key], b[key], `{path}.{key}`)
		end
		for key in b do
			assert(a[key] ~= nil, `perso {path}.{key}`)
		end
	end
	local old, today, oldPals, pals = {}, {}, {}, {}
	for place = 1, Config.past do
		today[place], old[Config.past + 1 - place] = Config.eras[place].id, Config.eras[place].id
		pals[place], oldPals[Config.past + 1 - place] = Config.pals[place].id, Config.pals[place].id
	end
	assert(old[1] == "grandpa" and old[4] == "castle" and old[11] == "space")
	local moved, native = write(old, oldPals, 0), write(today, pals, 1)
	Rules.repair(moved)
	Rules.repair(native)
	same(moved, native, "save")
	assert(
		moved.finds.lotus_space and moved.finds.lotus_ice and moved.finds.lotus_grandpa and moved.voyages[1].era == 4
	)
	assert(table.concat(moved.pen, " ") == "lotus_grandpa crown_ice lotus_space", "il recinto è cambiato")
	assert(Rules.income(moved, 0) > 0 and Rules.income(moved, 0) == Rules.income(native, 0))
	local income = Rules.income(moved, 0)
	Rules.repair(moved)
	same(moved, native, "seconda volta")
	assert(Rules.income(moved, 0) == income)
	-- Lo scambio a metà: chi rientra dopo l'aggiornamento chiude il proprio lato, e il totale delle copie non cambia.
	local a, b = Rules.newSave(), Rules.newSave()
	for _, save in { a, b } do
		save.format, save.force = 0, 1e12
	end
	a.finds.lotus_grandpa, b.finds.lotus_pirate = find(3), find(5)
	assert(Rules.prepareTrade("y", 1, { userId = 1, save = a, offer = { "lotus_grandpa" } }, {
		userId = 2,
		save = b,
		offer = { "lotus_pirate" },
	}))
	Rules.repair(a) -- i due rientrano in momenti diversi
	Rules.finishTrade(a, true)
	Rules.repair(b)
	Rules.finishTrade(b, true)
	assert(a.finds.lotus_lava.copies == 5 and not a.finds.lotus_space, "scambio perso o doppio")
	assert(b.finds.lotus_space.copies == 3 and not b.finds.lotus_lava, "scambio perso o doppio")
	-- Chi era già nel futuro, con la forza di allora: niente resta bloccato.
	local early = Rules.newSave()
	early.format, early.force, early.rebirths, early.finds.lotus_neon = 0, 2e6, 1, find(4)
	early.voyages = { { key = "lotus_neon", size = 1, mark = 1, era = 12, trip = 1, at = 0, life = 1 } }
	early.capsule = { key = "crown_neon", at = 0, size = 2, mark = 2, copies = 3 }
	Rules.repair(early)
	assert(
		early.crossed and not early.capsule and early.finds.crown_neon.copies == 3 and early.finds.crown_neon.mark == 3
	)
	assert(
		early.finds.lotus_neon.copies == 4 and Rules.voyageReady(early, early.voyages[1], 1e9),
		"spedizione bloccata"
	)
	assert(Rules.unpack(early, 1, 0, 1e9, math.random) and Rules.equip(early, "lotus_neon"))
	for _, done in { true, false } do -- con uno scambio in sospeso le copie sepolte non se ne vanno con quelle promesse
		local busy = Rules.newSave()
		busy.format, busy.force, busy.finds.crown_neon = 0, 2e6, find(2)
		busy.capsule = { key = "crown_neon", at = 0, size = 1, mark = 1, copies = 5 }
		busy.pending = { id = "x", at = 1, with = 2, give = { "crown_neon" }, get = {} }
		Rules.repair(busy)
		Rules.repair(busy)
		Rules.finishTrade(busy, done)
		assert(not busy.capsule and busy.finds.crown_neon.copies == (if done then 5 else 7), "creatura sepolta persa")
	end
	local broken = Rules.newSave() :: any
	for _, name in { "seen", "versions", "pen", "shards", "powers", "pals", "voyages", "capsule", "timeline" } do
		broken[name] = 5
	end
	broken.format = "x"
	Rules.repair(broken)
	assert(broken.format == 1)
	print("migrazione ok")
end

-- La Clessidra: ogni giro dà forza; clessidre, scie, rinascite, ramo e frenesia si moltiplicano.
do
	local save = Rules.newSave()
	assert(
		Rules.sand(save) == 1 and Rules.flip(save, false) == 1 and Rules.flip(save, true) == Config.training.rush.sand
	)
	assert(save.force == 3 and save.lifetime.flips == 2 and Rules.power(save) == Config.force.start + 3)
	assert(not Rules.buyHourglass(save) and not Rules.buyTrail(save, "berry") and save.hourglass == 1)
	save.cash = math.huge
	for _, id in { "auto", "nope", 3, {} } :: { any } do
		assert(not Rules.buyTrail(save, id), "scia inventata")
	end
	for index = 2, #Config.hourglasses do
		local old, new = Config.hourglasses[index - 1], Config.hourglasses[index]
		assert(new.price > old.price and new.sand > old.sand and new.shape >= old.shape)
		assert(Rules.buyHourglass(save) and save.hourglass == index and Rules.sand(save) == new.sand)
	end
	assert(not Rules.buyHourglass(save), "una clessidra che non c'è")
	save.hourglass = 1
	for index = 2, #Config.styles.trail do
		local old, new = Config.styles.trail[index - 1], Config.styles.trail[index]
		assert((new.price :: number) > (old.price :: number) and (new.sand :: number) > (old.sand :: number))
		assert(Rules.buyTrail(save, new.id) and save.style.trail == new.id and not Rules.buyTrail(save, new.id))
		assert(Rules.sand(save) == new.sand)
	end
	assert(Rules.wear(save, "trail", "auto") and Rules.bestTrail(save) == #Config.styles.trail, "conta la più forte")
	save.style.trail = "comet"
	Rules.repair(save)
	assert(save.style.trail == "comet" and Rules.bestTrail(save) == #Config.styles.trail, "le scie si perdono")
	local before = Rules.sand(save)
	save.rebirths, save.tree = 2, { sprout = 1 }
	assert(math.abs(Rules.sand(save) / before - 2 * 1.2) < 1e-9)
	save.hourglass, save.force, save.trails = 99, 0 / 0, { berry = true, hack = true }
	Rules.repair(save)
	assert(save.hourglass == #Config.hourglasses and save.force == 0 and save.trails.berry and not save.trails.hack)
end

-- Probabilità: sommano a 100 e la fortuna aumenta i reperti grandi.
for _, luck in { 1, 2, 60, 720 } do
	for _, outcomes in { Rules.sizeOutcomes(luck), Rules.markOutcomes(luck) } do
		local sum = 0
		for _, outcome in outcomes do
			sum += EconomyMath.oddsPercent(outcomes)[outcome.id]
		end
		assert(math.abs(sum - 100) < 1e-9)
	end
end
-- Più fortuna: il più raro esce sempre più spesso, il più comune sempre meno, e un lancio d'oro si sente.
local function share(outcomes, index)
	return EconomyMath.oddsPercent(outcomes)[outcomes[index].id]
end
for _, outcomesAt in { Rules.sizeOutcomes, Rules.markOutcomes } do
	local rarest = #outcomesAt(1)
	for _, step in { { 1, 2 }, { 2, 6 }, { 6, 60 }, { 60, 720 } } do
		local before, after = outcomesAt(step[1]), outcomesAt(step[2])
		assert(share(after, rarest) > share(before, rarest) and share(after, 1) < share(before, 1))
	end
end
assert(share(Rules.markOutcomes(60), 5) > 5 * share(Rules.markOutcomes(6), 5), "il lancio d'oro conta poco")
assert(Rules.rollSize(1, 0) == 1 and Rules.rollSize(24, 1) == #Config.sizes)
assert(Rules.rollMark(1, 0) == 1 and Rules.rollMark(720, 1) == #Config.marks)
assert(math.abs(Rules.rarity(4, 5) - 100 * 1000.03 / 0.3) < 1e-3 and Rules.rarity(1, 1) < 2)

-- Più raro, più grande: da 1 (il comune) a 3 (Colossal Eclipse), senza mai tornare indietro; il tetto si sceglie.
do
	local all = {}
	for size = 1, #Config.sizes do
		for mark = 1, #Config.marks do
			table.insert(
				all,
				{ rarity = Rules.rarity(size, mark), big = Rules.grandeur(size, mark), size = size, mark = mark }
			)
		end
	end
	table.sort(all, function(a, b)
		return a.rarity < b.rarity
	end)
	for index = 2, #all do
		assert(all[index].big > all[index - 1].big, "il più raro non è più grande")
	end
	assert(Rules.grandeur(1, 1) == 1 and math.abs(Rules.grandeur(#Config.sizes, #Config.marks) - 3) < 1e-9)
	assert(math.abs(Rules.grandeur(#Config.sizes, #Config.marks, 1.8) - 1.8) < 1e-9)
	assert(Rules.grandeur(2, 1) > 1.3 and Rules.grandeur(1, 2) > 1.3, "i primi gradini si devono vedere")
end
assert(Rules.title(1, 1) == "" and Rules.title(4, 5) == "COLOSSAL PARADOX" and Rules.title(1, 2) == "AMBER")
local plain = EconomyMath.oddsPercent(Rules.sizeOutcomes(1))
local lucky = EconomyMath.oddsPercent(Rules.sizeOutcomes(Rules.luck(1, true, 1, false)))
assert(lucky.Colossal > plain.Colossal * 2.5)

-- Museo: una copia non peggiora mai il reperto.
local save = Rules.newSave()
assert(Rules.record(save, "lotus_grandpa", 3, 1, 1) == true)
local before = Rules.income(save, 0)
assert(Rules.record(save, "lotus_grandpa", 1, 1, 1) == false)
assert(save.finds.lotus_grandpa.size == 3 and save.finds.lotus_grandpa.copies == 2)
assert(Rules.income(save, 0) > before)
-- taglia e segno migliori si sommano anche da lanci diversi
Rules.record(save, "lotus_grandpa", 1, 4, 1)
Rules.record(save, "lotus_grandpa", 2, 2, 1)
assert(save.finds.lotus_grandpa.size == 3 and save.finds.lotus_grandpa.mark == 4)
assert(math.abs(Rules.income(save, 2) / Rules.income(save, 0) - 1.2) < 1e-9)

-- Guadagni: orologio tornato indietro non toglie soldi.
save.cash, save.lastSeen = 100, 1000
Rules.settle(save, 900, 0)
assert(save.cash == 100)
Rules.settle(save, 910, 0)
assert(math.abs(save.cash - (100 + 10 * Rules.income(save, 0))) < 1e-9)

-- Offline: primo accesso zero, poi metà resa e tetto di 8 ore.
local fresh = Rules.newSave()
Rules.record(fresh, "lotus_grandpa", 1, 1, 1)
assert(Rules.settleOffline(fresh, 5000) == 0)
assert(Rules.settleOffline(fresh, 5000 + 100) == math.floor(100 * Rules.income(fresh, 0) * 0.5))
assert(Rules.settleOffline(fresh, 5100 + 30 * 86400) == math.floor(8 * 3600 * Rules.income(fresh, 0) * 0.5))

-- L'epoca dopo è sempre meglio: stesso tesoro, stessa taglia e stesso segno valgono almeno 6 volte di più, ovunque.
for era = 2, #Config.eras do
	for index in Config.objects do
		for size in Config.sizes do
			for mark in Config.marks do
				local find = { size = size, mark = mark, copies = 1 }
				assert(
					Rules.findIncome(index, era, find) >= 6 * Rules.findIncome(index, era - 1, find) - 1e-6,
					`{Config.eras[era].id} rende troppo poco`
				)
			end
		end
	end
end
-- E così un lancio in media: cresce a ogni epoca, con o senza fortuna.
for _, luck in { 1, 16, 4000 } do
	local before = 0
	for era, info in Config.eras do
		local mean = 0
		local treasures = EconomyMath.oddsPercent(Rules.treasureOutcomes(luck))
		local sizes = EconomyMath.oddsPercent(Rules.sizeOutcomes(luck))
		local marks = EconomyMath.oddsPercent(Rules.markOutcomes(luck))
		for index, object in Config.objects do
			for size, big in Config.sizes do
				for mark, sign in Config.marks do
					mean += treasures[object.id] * sizes[big.id] * marks[sign.id] / 1e6 * Rules.findIncome(
						index,
						era,
						{ size = size, mark = mark, copies = 1 }
					)
				end
			end
		end
		assert(mean > before * 6 - 1e-6, `{info.id}: in media non rende di più`)
		before = mean
	end
end

-- I tesori: tutti, in ogni epoca, dal primo lancio; ognuno più raro del precedente, somma 100. La fortuna alza i non comuni.
do
	local plain = EconomyMath.oddsPercent(Rules.treasureOutcomes(1))
	local lucky = EconomyMath.oddsPercent(Rules.treasureOutcomes(16))
	local total = 0
	for index, object in Config.objects do
		total += plain[object.id]
		local before = Config.objects[index - 1]
		assert(not before or plain[object.id] < plain[before.id] and object.income > before.income)
		assert(if index == 1 then lucky[object.id] < plain[object.id] else lucky[object.id] > plain[object.id])
	end
	assert(math.abs(total - 100) < 1e-6 and plain.lotus > 35 and plain.lotus < 40)
	assert(Config.objects[#Config.objects].income <= 40, "a pagare è l'epoca, non il tesoro")
	-- "1 su N" comprende il tesoro ed è la probabilità vera del ritrovamento senza fortuna
	local sizes = EconomyMath.oddsPercent(Rules.sizeOutcomes(1))
	local marks = EconomyMath.oddsPercent(Rules.markOutcomes(1))
	for _, object in Config.objects do
		local key = Rules.key(object.id, "lava")
		local odds = plain[object.id] * sizes.Big * marks.Amber / 1e6
		assert(math.abs(Rules.rarity(2, 2, key) * odds - 1) < 1e-9, key)
	end
	assert(Rules.rarity(1, 1, "dragon_space") > 3000)
	-- il sorteggio pesca dalla stessa lista mostrata: agli estremi escono il primo e l'ultimo
	for unit, id in { [0] = "lotus", [0.999999] = "dragon" } do
		local save = Rules.newSave()
		save.lifetime.throws = 1
		local roll = Rules.release(save, 3, 1, 1, function()
			return unit
		end)[1]
		assert(
			roll.object == id
				and roll.key == `{id}_dino`
				and roll.rarity == Rules.rarity(roll.size, roll.mark, roll.key)
		)
	end
	-- la primissima schiusa resta il Lotus
	local first = Rules.release(Rules.newSave(), 1, 1, 1, function()
		return 0.999999
	end)
	assert(first[1].object == "lotus")
end

-- La rete cambia veste da sola con l'epoca più lontana, e non dà nessun bonus.
do
	local save = Rules.newSave()
	local last = 1
	assert(Rules.netLook(save) == 1)
	for _, era in Config.eras do
		save.force, save.crossed = era.force, true
		assert(Rules.netLook(save) >= last)
		last = Rules.netLook(save)
	end
	assert(last == #Config.nets - 1, "la reale è solo dei VIP")
end

-- Maestria: le stelle arrivano ai lanci giusti e alzano solo le creature di quell'oggetto.
do
	local save = Rules.newSave()
	Rules.record(save, "lotus_grandpa", 1, 1, 1)
	local plain = Rules.worth(save, "lotus_grandpa")
	for star, need in Config.mastery.throws do
		save.mastery.lotus = need - 1
		local stars, missing = Rules.stars(save, "lotus")
		assert(stars == star - 1 and missing == 1)
		save.mastery.lotus = need
		assert(Rules.stars(save, "lotus") == star and Rules.stars(save, "crown") == 0)
		assert(math.abs(Rules.worth(save, "lotus_grandpa") / plain - 1 - Config.mastery.cash * star) < 1e-9)
	end
	save.mastery = { lotus = 0 / 0, hack = 5, crown = 7.9 }
	Rules.repair(save)
	assert(save.mastery.crown == 7 and not save.mastery.hack and not save.mastery.lotus)
end
-- Salvataggi rovinati si riparano.
local broken = Rules.newSave()
broken.cash = 0 / 0
(broken :: any).reach = 9999
broken.rebirths = -2
broken.finds = { lotus_dino = { size = 99, copies = -3 }, fake = { size = 1, copies = 1 } }
Rules.repair(broken)
broken.golden, broken.streak, broken.best = -5, 99, 0 / 0
broken.daily = { day = 0 / 0, counts = { throws = 1e9, hack = 3 } }
Rules.repair(broken)
assert(broken.golden == 0 and broken.streak == Config.maxStreak and broken.best == 0 and broken.daily.day == 0)
assert(broken.daily.counts.throws == 40 and not broken.daily.counts.hack)
local old = Rules.newSave()
old.format = 0
old.finds = { coin_ice = { size = 2, mark = 3, copies = 4 } } :: any
Rules.repair(old)
-- Prima della Clessidra c'era la gittata: chi arrivava a un'epoca ci arriva ancora, e una volta sola.
local FIRST = { "space", "lava", "ice", "pharaoh", "castle", "samurai", "pirate", "grandpa" } -- rinominate per posizione
local NAMES = {}
for index, era in Config.eras do
	NAMES[index] = era.id
end
for level = 0, 67 do
	local before = Rules.newSave()
	local past = before :: any
	past.reach = level
	local last = math.min(math.ceil(1.3 + 0.1 * level - 1e-9), #FIRST)
	Rules.repair(before)
	local after = before.force
	local era = Config.eras[Rules.farthest(before)].id
	-- chi era arrivato proprio in fondo a un'epoca può trovarsi già sulla soglia di quella dopo
	assert(era == FIRST[last] or level % 10 == 7 and Rules.reached(before, table.find(NAMES, FIRST[last]) :: number))
	assert(past.reach == nil, `gittata {level}`)
	Rules.repair(before)
	assert(before.force == after, "la forza cresce a ogni rientro")
end
do
	local modern = Rules.newSave()
	local past = modern :: any
	past.reach, past.leap, modern.rebirths, modern.lifetime.perfect = 5, 38, 1, 100
	modern.timeline = table.concat(NAMES, ",")
	Rules.repair(modern)
	assert(Rules.depth(Rules.power(modern)) > #Config.eras - 1 and modern.trails.berry and not modern.trails.ocean)
	local odd = Rules.newSave()
	local weird = odd :: any
	weird.reach, odd.timeline = 5, 12 :: any
	Rules.repair(odd)
	assert(Rules.farthest(odd) == 2, "un elenco di epoche rovinato cambia la distanza")
	local new = Rules.newSave()
	new.lifetime.perfect = 100
	Rules.repair(new)
	assert(new.force == 0 and not new.trails.berry, "chi è nuovo riceve scie in regalo")
end
assert(old.finds.hourglass_castle.copies == 4, "i salvataggi della prima versione si perdono")
assert(broken.finds.lotus_dino.mark == 1, "un reperto di prima dei segni non si ripara")
assert(broken.rebirths == 0 and broken.cash == 0 and Rules.farthest(broken) == #FIRST + 3)
assert(broken.finds.lotus_dino.size == 4 and broken.finds.lotus_dino.copies == 1 and not broken.finds.fake)

-- L'epoca fortunata cambia ogni giorno e le tocca tutte.
local seen: { [number]: boolean } = {}
for day = 0, Config.past - 1 do
	seen[Rules.hotEra(day * 86400 + 5)] = true
end
assert(#seen == Config.past)

-- Eventi: tutti si alternano, durano quanto detto, e il conto alla rovescia torna.
local timing = Config.eventTiming
local eventSeconds: { [string]: number } = {}
for second = 0, timing.every * 9 - 1 do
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
	assert(eventSeconds[event.id] == timing.seconds * (4 - event.stars), `durata sbagliata: {event.id}`)
end

do
	local last, previousCrack = nil, nil
	for slot = 0, 899 do
		local when = slot * timing.every + timing.every - timing.seconds
		local event = Rules.eventAt(when)
		assert(event ~= last and Rules.happening(when) == event)
		if event.id == "crack" then
			if previousCrack then
				assert(slot - previousCrack >= 7 and slot - previousCrack <= 11)
			end
			previousCrack = slot
		end
		last = event
		Rules.eventAt(when + 9 * timing.every)
		assert(Rules.eventAt(when) == event)
	end
	assert(Rules.crackShare(24, 6, 6) == 1)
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
local calmTime = slowStart + timing.every - timing.seconds - 60
assert(math.abs(math.abs(Rules.cursor(calmTime + 0.01) - Rules.cursor(calmTime)) - 0.01 / Config.bar.sweep) < 1e-4)
assert(math.abs(speed(slowStart) / speed(slowStart + timing.every - timing.seconds + 1) - 2) < 0.05)

-- Rinascita: solo con abbastanza scoperte; azzera tutto tranne il bonus.
local reborn = Rules.newSave()
assert(not Rules.rebirth(reborn))
for _, object in Config.objects do
	for _, era in Config.eras do
		if Rules.discoveries(reborn) < Config.rebirth.firstFinds then
			Rules.record(reborn, Rules.key(object.id, era.id), 1, 1, 1)
		end
	end
end
reborn.cash, reborn.force, reborn.lastSeen, reborn.mastery.lotus = 5e9, 20, 77, 40
Rules.repair(reborn)
reborn.hourglass = 5
assert(Rules.buyTrail(reborn, "magma") and Rules.buyTrail(reborn, "berry"))
assert(Rules.bestTrail(reborn) == 4 and reborn.style.trail == "berry")
assert(Rules.rebirth(reborn) and not Rules.rebirth(reborn))
assert(reborn.rebirths == 1 and reborn.cash == 0 and reborn.force == 0 and reborn.lastSeen == 77)
assert(reborn.hourglass == 1 and not next(reborn.trails) and reborn.style.trail == "auto")
assert(Rules.bestTrail(reborn) == 1 and not Rules.wear(reborn, "trail", "magma"))
assert(Rules.seeds(reborn) == 1 and not next(reborn.pen))
Rules.repair(reborn)
assert(not next(reborn.trails) and Rules.bestTrail(reborn) == 1, "il rientro restituisce le scie")
assert(not Rules.buyTrail(reborn, "berry"), "scia gratis dopo il reset")
assert(reborn.mastery.lotus == 40, "la rinascita porta via le stelle")
assert(next(reborn.finds) == nil)
assert(Rules.multiplier(reborn, 0) == 2)
assert(Rules.rebirthFinds(1) == Config.rebirth.firstFinds + Config.rebirth.moreFinds)
assert(Rules.rebirthFinds(99) == #Config.objects * #Config.eras)

-- Paradosso: si perdono anche le rinascite e l'albero; ciò che era aperto resta aperto e la classifica sale lo stesso.
do
	local save = Rules.newSave()
	local first = Config.paradox.first
	save.rebirths, save.tree, save.trails.berry, save.mastery.lotus, save.cash = first - 1, { luck = 2 }, true, 40, 5e9
	assert(not Rules.paradox(save) and save.rebirths == first - 1)
	save.rebirths = first
	table.insert(save.voyages, { key = "lotus_space", size = 1, mark = 1, era = 1, trip = 1, at = 0, life = 0 })
	Rules.repair(save)
	local before, cash, sand = Rules.score(save), Rules.multiplier(Rules.newSave(), 0), Rules.sand(Rules.newSave())
	assert(Rules.paradox(save) and not Rules.paradox(save))
	assert(save.paradoxes == 1 and save.rebirths == 0 and next(save.tree) == nil and save.cash == 0)
	assert(not next(save.trails) and save.mastery.lotus == 40 and #save.voyages == 1)
	assert(not Rules.exploring(save, "lotus_space"), "la creatura nuova è bloccata da un viaggio vecchio")
	assert(Rules.multiplier(save, 0) == cash * 10 and Rules.sand(save) >= sand * 3)
	assert(Rules.posts(save) == #Config.voyages.posts)
	assert(Rules.score(save) > before)
	local rebirths, found, paradoxes = Rules.parseScore(Rules.score(save))
	assert(rebirths == 0 and found == 0 and paradoxes == 1)
	assert(Rules.progress(save, Config.byId.rebirths_5) == first, "un traguardo raggiunto torna indietro")
	Rules.repair(save)
	assert(save.paradoxes == 1 and Rules.paradoxNeed(1) == first + Config.paradox.more)
	assert(Rules.sky(0) == 0 and Rules.sky(1) == 1 and Rules.sky(99) == #Config.paradox.skies)
	save.rebirths, save.paradoxes = 1e9, 0 / 0
	Rules.repair(save)
	assert(save.rebirths == 999 and save.paradoxes == 0)
	print("paradosso ok")
end

-- Scambi: tutto o niente, nessuna copia creata o persa.
local function trader(keys: { [string]: { number } }): Rules.Save
	local new = Rules.newSave()
	new.force = Config.eras[4].force -- fino alla quarta epoca
	for key, find in keys do
		Rules.record(new, key, find[1], find[3] or 1, find[2])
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
local a = trader({ lotus_space = { 4, 3, 5 }, hourglass_ice = { 1, 1 }, lotus_samurai = { 1, 1 } })
local b = trader({ lotus_space = { 1, 2 }, hourglass_lava = { 2, 5 } })
local function untouched(): boolean
	return a.finds.lotus_space.copies == 3 and b.finds.lotus_space.copies == 2 and b.finds.hourglass_lava.copies == 5
end
for _, offers in
	{
		{ {}, { "hourglass_lava" } }, -- regalo
		{ { "lotus_space" }, {} },
		{ { "lotus_samurai" }, { "hourglass_lava" } }, -- epoca che b non raggiunge
		{ { "lotus_space", "lotus_space" }, { "hourglass_lava" } }, -- doppio
		{ { "hourglass_castle" }, { "hourglass_lava" } }, -- non posseduto
		{ { "nope" }, { "hourglass_lava" } },
	} :: { { { string } } }
do
	assert(not swap(a, offers[1], b, offers[2], true) and untouched(), "scambio non valido accettato")
end
assert(not swap(a, { "lotus_space" }, a, { "hourglass_ice" }, true))
assert(
	swap(a, { "lotus_space" }, b, { "hourglass_lava" }, false) and untouched(),
	"uno scambio annullato ha spostato reperti"
)
-- finché uno scambio è in sospeso non se ne apre un altro; chiuderlo due volte non cambia nulla
assert(prepare("1", a, { "lotus_space" }, b, { "hourglass_lava" }) and untouched())
assert(not prepare("2", a, { "hourglass_ice" }, b, { "lotus_space" }))
for _, save in { a, b, a, b } do
	Rules.repair(save) -- come dopo un rientro
	Rules.finishTrade(save, true)
end
assert(not a.finds.lotus_space and a.finds.hourglass_lava.size == 2 and a.finds.hourglass_lava.copies == 5)
assert(b.finds.lotus_space.mark == 5 and a.finds.hourglass_lava.mark == 1)
assert(not b.finds.hourglass_lava and b.finds.lotus_space.size == 4 and b.finds.lotus_space.copies == 5)
-- nello storico c'è solo lo scambio riuscito, una volta, e non cambia se il reperto cresce dopo
assert(#a.history == 1 and #b.history == 1 and a.history[1].with == 2 and b.history[1].with == 1)
Rules.record(a, "hourglass_lava", 4, 1, 10)
Rules.rebirth(a)
Rules.repair(a)
assert(a.history[1].gave.lotus_space.copies == 3 and a.history[1].got.hourglass_lava.copies == 5)
assert(Rules.ago(5) == "just now" and Rules.ago(7300.5) == "2h ago" and Rules.ago(90000) == "1d ago")
-- lo stesso reperto da entrambi i lati si scambia davvero
local c, d = trader({ lotus_space = { 3, 1 } }), trader({ lotus_space = { 1, 7 } })
assert(swap(c, { "lotus_space" }, d, { "lotus_space" }, true))
assert(c.finds.lotus_space.copies == 7 and d.finds.lotus_space.size == 3 and c.finds.lotus_space ~= d.finds.lotus_space)
for _ = 1, Config.trade.historySize + 5 do
	assert(swap(c, { "lotus_space" }, d, { "lotus_space" }, true))
end
assert(#c.history == Config.trade.historySize, "lo storico cresce senza limite")
-- lo spettacolo: più lontano è più lungo, i doppioni sono rapidi, il reperto cade prima della fine
for era = 1, #Config.eras do
	local new, copy = Rules.show(era, true), Rules.show(era, false)
	assert(
		copy.total < 2.6 and copy.total < new.total and new.landAt < new.total and new.total < 22 + new.present,
		"durata dello spettacolo sbagliata"
	)
	assert((new.present > 0) == Rules.isAhead(era) and copy.present == 0 and new.cross + new.present <= new.tunnel)
	assert(
		era == 1
			or era > Config.show.longest and era ~= Config.past + 1 -- il presente allunga una volta sola
			or new.total > Rules.show(era - 1, true).total
	)
end
do
	for _, bad in { false, "100", {}, 0 / 0, math.huge, -math.huge, -5000, 0 } do
		assert(Rules.grade(bad) == 1)
	end
	assert(Rules.grade(nil) == 1)
	local length, previous = 0, 0
	for grade, n in { 1, 100, 1000, 1e4, 1e5, 1e6, 1e7, 1e8, 1e9 } do
		assert(Rules.grade(n - 1) == math.max(1, grade - 1))
		assert(Rules.grade(n) == grade and Rules.grade(n + 1) == grade)
		local odds = Config.odds[grade]
		assert(odds.roll + odds.glow > length)
		length = odds.roll + odds.glow
		local reference = Rules.show(1, true, "sand", 1, 0, n)
		assert(reference.reveal - reference.rollAt > previous)
		previous = reference.reveal - reference.rollAt
		if grade == 1 then
			assert(length < 0.5)
		elseif grade == 9 then
			assert(length == 9)
		end
		for _, value in { n, n + 1, n * 3 + 1 } do
			local last = 1
			for frame = 0, 999 do
				local count = Rules.counter(value, grade, frame / 1000)
				assert(count >= last and (count < value or value == 1))
				assert(frame > 0 or count == 1)
				last = count
			end
			assert(Rules.counter(value, grade, 1) == value)
			for beat = 1, grade - 1 do
				local threshold = if value == n or value == n + 1
					then (if beat == 1 then 10 else Config.odds[beat].from)
					else Config.odds[beat + 1].from
				assert(Rules.counter(value, grade, beat / grade) == threshold)
			end
			if grade >= 5 then
				local before = Rules.counter(value, grade, 1 - 1.4 / grade)
				assert(before == Rules.counter(value, grade, 1 - 1.1 / grade))
			end
		end
		for rank in Config.marks do
			local scene = Rules.reveal("lotus_lava", 1, rank, true)
			local show = Rules.show(2, true, scene, rank, 3, n)
			local start = Config.show.windup + show.flight + show.omen + show.tunnel + show.breach + show.back
			assert(math.abs(show.landAt - start - show.reveal) < 1e-6)
			assert(show.grade == grade and math.abs(show.born - show.rollAt - odds.roll) < 1e-6)
			assert(show.rollAt >= show.open + show.twist - 1e-6 and show.reveal >= show.born + odds.glow)
			if grade >= 8 then
				local beat = odds.roll / grade
				local still = Rules.stageTime(show, show.born - 1.4 * beat)
				assert(math.abs(Rules.stageTime(show, show.born - 1.1 * beat) - still) < 1e-6)
			end
			local birth = show.open + show.twist + Config.show.hatch[rank]
			assert(Rules.stageTime(show, show.born - 0.001) < birth and Rules.stageTime(show, show.born) == birth)
			assert(math.abs(Rules.stageTime(show, show.reveal) - birth - (show.reveal - show.born)) < 1e-6)
		end
	end
	assert(Rules.show(2, false, "copy", 1, 0, 99).total == Rules.show(2, false).total)
	assert(Rules.show(2, false, "copy", 1, 0, 1e9).reveal >= 9)
end

-- Ogni rarità ha la sua rivelazione, più lunga di quella comune; i colossi cadono dal cielo.
assert(Rules.reveal("lotus_lava", 4, 5, false) == "copy" and Rules.reveal("lotus_lava", 4, 3, true) == "giant")
assert(Rules.reveal("lotus_lava", 4, 4, true) ~= "giant")
local seen: { [string]: boolean } = {}
for mark in Config.marks do
	for _, info in Config.eras do
		local key = `lotus_{info.id}`
		local reveal = Rules.reveal(key, 1, mark, true)
		seen[reveal] = true
		local show = Rules.show(#Config.eras, true, reveal)
		assert(show.open < show.reveal and show.total < 26 + show.present, `durata di {reveal}`)
		assert(mark == 1 or show.total > Rules.show(#Config.eras, true).total)
		-- la schiusa: più è rara più dura, e la creatura nasce prima che la rivelazione finisca
		local rare = Rules.show(#Config.eras, true, reveal, mark)
		assert(math.abs(rare.born - rare.open - rare.twist - Config.show.hatch[mark]) < 1e-6)
		assert(
			(rare.twist > 0) == (mark >= Config.show.twist.from)
				and rare.born < rare.reveal
				and rare.total < 35 + rare.present
		)
		assert(mark == 1 or Config.show.hatch[mark] > Config.show.hatch[mark - 1])
	end
end
-- I livelli di fortuna: probabilità scritte nel piano, più fortuna li alza, oro e pazienza garantiscono LUCKY.
local function shares(luck, sure)
	return EconomyMath.oddsPercent(Rules.levelOutcomes(luck, sure))
end
local base = shares(1)
assert(base.normal == 80 and base.lucky == 15 and base.super == 4 and base.jackpot == 1)
assert(math.abs(shares(16).normal - 44.4) < 0.1 and math.abs(shares(16).jackpot - 2.8) < 0.1)
assert(shares(0.5).normal == 80, "sotto x1 la fortuna non toglie niente")
assert(shares(1, true).normal == nil)
local tally = { 0, 0, 0, 0 }
for _ = 1, 20000 do
	local level, clicks = Rules.rollLevel(1, false, math.random)
	tally[level] += 1
	assert(Rules.levelOf(clicks) == level, "le sfere non dicono il livello")
	assert(Rules.rollLevel(1, true, math.random) > 1)
end
assert(math.abs(tally[1] / 20000 - 0.8) < 0.02 and tally[4] > 100 and Rules.levelOf(0) == 1)
local patient = Rules.newSave()
assert(Rules.luckyIn(patient) == Config.orb.pity)
patient.dry = 99
Rules.repair(patient)
assert(patient.dry == Config.orb.pity and Rules.luckyIn(patient) == 0)
-- Le sfere stanno tutte dentro il viaggio, una alla volta; più fortuna con gli stessi numeri non peggiora mai.
for era = 1, #Config.eras do
	for clicks = 0, 5 do
		local show = Rules.show(era, true, nil, nil, clicks)
		local orbs = Rules.orbs(show, clicks)
		assert(#orbs == clicks and show.omen == (if clicks == 5 then Config.orb.levels[4].omen else 0))
		for index, orb in orbs do
			local previous = orbs[index - 1]
			assert(not previous or orb.at - previous.at > Config.orb.gap - 1e-6, `sfere troppo vicine {era} {clicks}`)
			local last = if orb.gold
				then show.tunnel + show.breach + show.back
				else math.min(show.cross, show.tunnel * Config.orb.before)
			assert(orb.at > 0 and orb.at + Config.orb.seconds < last + 1e-6, `fuori dal viaggio {era} {clicks}`)
			assert(orb.gold == (orb.at >= show.tunnel + show.breach), "una sfera d'oro prima dell'anello")
		end
	end
end
assert(Rules.orbLuck(1, 1, 1) == 1.5 and Rules.orbLuck(1, 0, 0) == 1)
assert(Rules.orbLuck(2, 2.5, 3) == 2.875 and Rules.orbLuck(2, 3, 3) == 6.5)
assert(Rules.orbLuck(4, 5, 5) == 22)
assert(Rules.orbLuck(1, 0) == 1 and Rules.orbLuck(1, 2) == 2 and Rules.orbLuck(4, 5) == 11)
assert(Rules.orbHit(0.9) == 1 and Rules.orbHit(0.2) == 0.5 and Rules.orbHit(1.45) == 0.5)
for _ = 1, 3000 do
	local luck, first, second = 1 + math.random() * 60, math.random(), math.random()
	local more = luck * Rules.orbLuck(math.random(1, 4), math.random(1, 5))
	assert(
		Rules.rollSize(more, first) >= Rules.rollSize(luck, first)
			and Rules.rollMark(more, second) >= Rules.rollMark(luck, second),
		"una sfera ha peggiorato il reperto"
	)
end
for name in Config.reveals do
	assert(seen[name] or name == "copy" or name == "giant", `rivelazione mai usata: {name}`)
end
-- Serie d'epoca: ogni quattro reperti diversi i soldi di quell'epoca raddoppiano.
local set = Rules.newSave()
set.slots = Config.pen.most -- qui conta la serie, non il recinto
for index, object in Config.objects do
	Rules.record(set, Rules.key(object.id, "lava"), 1, 1, 1)
	assert(Rules.eraFinds(set, 2) == index and Rules.eraFinds(set, 1) == 0)
	local plainIncome = 0
	for before = 1, index do
		plainIncome += Config.objects[before].income * Config.eras[2].income
	end
	local bonus = 2 ^ (index // 4)
	assert(math.abs(Rules.income(set, 0) - plainIncome * bonus * Rules.penBoost(set) * Rules.multiplier(set, 0)) < 1e-6)
end

-- PERFECT di fila: sale fino al tetto, un errore azzera; il lancio d'oro moltiplica.
local streaker = Rules.newSave()
local calm = 1.8e9 - 1.8e9 % 900 + 10 -- fuori dagli eventi
local cold = Rules.hotEra(calm) % #Config.eras + 1 -- un'epoca non fortunata
local hit = { era = cold, stage = 1, years = 1, perfect = true, frame = false }
local miss = { era = cold, stage = 1, years = 1, perfect = false, frame = false }
local deep = Rules.stageLuck(hit)
assert(Rules.stageLuck({ era = 1, stage = 1, years = 1, perfect = false, frame = false }) == 1)
assert(Rules.stageLuck(Rules.aim(1e300, 1)) > Rules.stageLuck(Rules.aim(1e5, 1)))
for turn = 1, Config.maxStreak + 2 do
	local luck, streak = Rules.throwLuck(streaker, hit, calm, false)
	assert(streak == math.min(turn, Config.maxStreak) and math.abs(luck - (1 + streak) * deep) < 1e-9)
	streaker.streak = streak
end
local luckyGold, afterMiss = Rules.throwLuck(streaker, miss, calm, true)
assert(math.abs(luckyGold - Config.goldenLuck * deep) < 1e-9 and afterMiss == 0)
hit.frame = true
assert(math.abs(Rules.throwLuck(streaker, hit, calm, false) / ((1 + Config.maxStreak) * deep) - Config.bar.luck) < 1e-9)
miss.era = Rules.hotEra(calm)
assert(math.abs(Rules.throwLuck(streaker, miss, calm, false) - Config.hotEraLuck * Rules.stageLuck(miss)) < 1e-9)

-- Giornata: missioni pagate una volta sola, tutte raggiungibili.
local daily = Rules.newSave()
assert(Rules.startDay(daily, 86400 * 20000 + 5) and not Rules.startDay(daily, 86400 * 20000 + 86399))
assert(daily.golden == 0, "il premio del giorno si ritira, non arriva da solo")
local paid = 0
for turn = 1, 100 do
	paid += #Rules.advance(daily, math.min(turn, Config.maxStreak), 2, 2)
end
assert(paid == Config.daily.missions and daily.golden == paid * Config.daily.reward and daily.lifetime.missions == paid)
assert(Rules.startDay(daily, 86400 * 20001) and next(daily.daily.counts) == nil)
local everyMission: { [string]: boolean } = {}
for day = 1, #Config.missions do
	local today = Rules.missions(day)
	assert(#today == 3 and today[1] ~= today[2] and today[2] ~= today[3] and today[1] ~= today[3])
	everyMission[today[1].id] = true
end
for _, mission in Config.missions do
	assert(everyMission[mission.id], "una missione non esce mai")
end

-- Codici: maiuscole e spazi non contano, una volta sola, e la rinascita non li ridà.
local Codes = require("../src/server/Codes")
for code, reward in Codes do
	assert(code == string.upper(code) and not string.find(code, "%s") and #code <= Config.codes.maxLength, code)
	assert(reward >= 1 and reward <= 20 and reward % 1 == 0, `premio strano per {code}`)
end
local coder = Rules.newSave()
assert(Rules.redeem(coder, " big Bang ", { BIGBANG = 5 }) == 5 and coder.golden == 5)
for _, text in { "BIGBANG", "bigbang", "NOPE", "", "\0" } do
	assert(Rules.redeem(coder, text, { BIGBANG = 5 }) == nil and coder.golden == 5, `codice accettato: {text}`)
end
coder.codes = { BIGBANG = true, OLD = true, FAKE = 5 } :: any
Rules.repair(coder)
assert(coder.codes.BIGBANG and coder.codes.OLD and not coder.codes.FAKE)
for _, object in Config.objects do
	for era = 1, 3 do
		Rules.record(coder, Rules.key(object.id, Config.eras[era].id), 1, 1, 1)
	end
end
assert(Rules.rebirth(coder) and not Rules.redeem(coder, "BIGBANG", { BIGBANG = 5 }))

-- Classifica: prima le rinascite, poi le scoperte; il mio punteggio vale subito; a pari merito resta davanti chi c'era.
local champion = Rules.newSave()
champion.rebirths = 3
Rules.record(champion, "lotus_space", 1, 1, 1)
assert(#Config.objects * #Config.eras < 1000, "le scoperte sconfinano nelle rinascite")
local rebirths, found = Rules.parseScore(Rules.score(champion))
assert(rebirths == 3 and found == 1 and Rules.score(champion) % 1 == 0)
local others = {
	{ userId = 1, score = 5000, name = "a" },
	{ userId = 2, score = 3001, name = "b" },
	{ userId = 9, score = 40, name = "io, vecchio" },
	{ userId = 3, score = 12, name = "c" },
}
local list, place = Rules.ranking(others, { userId = 9, score = 3001, name = "io" })
assert(place == 3 and #list == 4 and list[3].name == "io" and list[4].userId == 3)
list, place = Rules.ranking(others, { userId = 9, score = 9000, name = "io" })
assert(place == 1 and #list == 4)
list, place = Rules.ranking({}, { userId = 9, score = 0, name = "io" })
assert(place == nil and #list == 0)
local crowd = {}
for index = 1, Config.board.size do
	crowd[index] = { userId = index, score = 5000 - index, name = "x" }
end
list, place = Rules.ranking(crowd, { userId = 999, score = 5, name = "io" })
assert(place == nil and #list == Config.board.size)
-- La classifica di adesso: chi cambia sale o scende subito, chi è nuovo entra, chi è a zero no, e resta lunga uguale.
local live = Rules.board(others, {
	[3] = { userId = 3, score = 9000, name = "c" },
	[7] = { userId = 7, score = 3001, name = "g" },
	[8] = { userId = 8, score = 0, name = "h" },
})
local names = {}
for index, rank in live do
	names[index] = rank.name
end
assert(
	names[1] == "c" and names[2] == "a" and names[3] == "b" and names[4] == "g" and #names == 5,
	table.concat(names, " ")
)
assert(#Rules.board(crowd, { [999] = { userId = 999, score = 1, name = "io" } }) == Config.board.size)
assert(Rules.board(crowd, { [1] = { userId = 1, score = 1, name = "x" } })[Config.board.size].userId == 1)

-- Officina: consuma le copie, sale di un segno, si ferma prima di Paradox e rende sempre più di prima.
local smith = Rules.newSave()
Rules.record(smith, "lotus_space", 2, 1, 1)
for mark, cost in Config.fuse do
	local find = smith.finds.lotus_space
	find.copies = cost
	assert(not Rules.fuse(smith, "lotus_space"), "fonde anche l'ultima copia")
	find.copies = cost + 1
	local before = Rules.income(smith, 0)
	assert(not Rules.fuse(smith, "lotus_space", mark + 1), "fonde un segno che il giocatore non ha visto")
	assert(Rules.fuse(smith, "lotus_space", mark) and find.mark == mark + 1 and find.copies == 1 and find.size == 2)
	assert(Rules.income(smith, 0) > before, `fondere dal segno {mark} fa perdere soldi`)
end
smith.finds.lotus_space.copies = 1e6
assert(not Rules.fuse(smith, "lotus_space") and smith.finds.lotus_space.mark == 4, "l'officina arriva troppo in alto")
for _, key in { "lotus_samurai", "nope", 5, {} } :: { any } do
	assert(not Rules.fuse(smith, key) and not Rules.bury(smith, key, 0))
end
assert(not Rules.fuse(smith, nil) and not Rules.bury(smith, nil, 0))

-- Capsula: il reperto esce dal museo, torna una volta sola dopo il tempo giusto, con un segno in più.
local digger, day = Rules.newSave(), Config.capsule.seconds
Rules.record(digger, "lotus_space", 3, 2, 9)
Rules.record(digger, "lotus_lava", 1, 5, 1)
assert(not Rules.bury(digger, "lotus_lava", 1000), "si seppellisce un reperto già al massimo")
assert(Rules.bury(digger, "lotus_space", 1000) and not digger.finds.lotus_space)
assert(not Rules.bury(digger, "lotus_space", 1000) and not Rules.digUp(digger, 1000 + day - 1))
Rules.repair(digger)
assert(Rules.capsuleLeft(digger.capsule :: any, 1000 + day - 60) == 60)
assert(Rules.capsuleLeft(digger.capsule :: any, 0) == day, "un orologio indietro allunga l'attesa")
Rules.record(digger, "lotus_space", 1, 1, 1) -- nel frattempo ne ha lanciato un altro
assert(Rules.digUp(digger, 1000 + day) == "lotus_space" and not Rules.digUp(digger, 1000 + day))
local dug = digger.finds.lotus_space
assert(dug.size == 3 and dug.mark == 3 and dug.copies == 10)
-- resta dopo la rinascita, ma si scava solo quando si potrebbe lanciare
local far = Rules.newSave()
far.capsule = { key = "crown_grandpa", at = 0, size = 4, mark = 4, copies = 3 }
assert(not Rules.digUp(far, 1e9) and far.capsule)
far.force = 1e300
assert(Rules.digUp(far, 1e9) == "crown_grandpa" and far.finds.crown_grandpa.mark == 5)
far.capsule = { key = "hack", at = 0 / 0 } :: any
Rules.repair(far)
assert(far.capsule == nil)
-- durante uno scambio in sospeso non si tocca nulla
local busy = trader({ lotus_space = { 1, 50 } })
busy.pending = {} :: any
assert(not Rules.fuse(busy, "lotus_space") and not Rules.bury(busy, "lotus_space", 0))

-- Visitatori: chiedono solo cose possibili, si capiscono, e il messaggio arriva intero.
local host = Rules.newSave()
host.force = 1000
for which = 0, 1, 0.05 do
	for what = 0, 1, 0.05 do
		local wish = Rules.wish(host, which, what)
		if wish.kind == "era" then
			assert(wish.value >= 1 and wish.value <= Rules.farthest(host))
		elseif wish.kind == "object" then
			assert(wish.value <= Config.wishCommon or Rules.hasTreasure(host, wish.value), "desiderio impossibile")
		end
		assert(#Rules.wishText(wish) > 5)
		local visit: Rules.Visit =
			{ era = 3, from = 1.8e9, till = 1.8e9 + 80, wish = wish, state = "walk", paid = 1.5e20 }
		local back = Rules.readVisit(Rules.writeVisit(visit)) :: Rules.Visit
		assert(
			back.wish.kind == wish.kind
				and back.wish.value == wish.value
				and back.paid == 1.5e20
				and back.till == visit.till
		)
	end
end
-- chi ha il Drago se lo sente chiedere, chi non l'ha mai visto no
do
	local asked: { [number]: boolean } = {}
	local rich = Rules.newSave()
	Rules.record(rich, "dragon_space", 1, 1, 1)
	for what = 0, 0.999, 0.01 do
		asked[Rules.wish(rich, 1 / 6, what).value] = true
	end
	assert(asked[1] and asked[Config.wishCommon] and asked[#Config.objects] and not asked[Config.wishCommon + 1])
end
assert(Rules.readVisit(nil) == nil)
assert(Rules.granted({ kind = "mark", value = 2 }, "lotus_castle", 1, 4, false))
assert(not Rules.granted({ kind = "size", value = 2 }, "lotus_castle", 1, 4, false))
assert(Rules.granted({ kind = "object", value = 1 }, "lotus_castle", 1, 1, false))
assert(not Rules.granted({ kind = "era", value = 5 }, "lotus_castle", 1, 1, false))
assert(Rules.granted({ kind = "perfect", value = 1 }, "lotus_castle", 1, 1, true))
assert(a.lifetime.trades == 1 and c.lifetime.trades == Config.trade.historySize + 6)
assert(smith.lifetime.fused == 28 and smith.lifetime.Cosmic == 1)
assert(digger.lifetime.capsules == 1 and digger.lifetime.discoveries == 2)
assert(set.lifetime.ages == 1 and reborn.lifetime.discoveries == Config.rebirth.firstFinds)
assert(daily.lifetime.throws == 100 and daily.lifetime.streak == 100 and daily.lifetime.perfect == 100)
assert(fresh.lifetime.cash == fresh.cash)
local rich = Rules.newSave()
rich.lastSeen = 55
assert(Rules.trackIncome(rich, 1e10) == 65)
Rules.earn(rich, 1e11)
assert(Rules.trackIncome(rich, 0) == nil and rich.lifetime.income == 1e10)
assert(Rules.buyHourglass(rich) and rich.lifetime.cash == 1e11)
local collection = Rules.newSave()
for _, object in Config.objects do
	Rules.record(collection, Rules.key(object.id, "castle"), 1, 1, 1)
end
collection.finds = {}
Rules.repair(collection)
Rules.record(collection, "lotus_castle", 1, 2, 1)
assert(collection.lifetime.discoveries == #Config.objects and collection.lifetime.ages == 1)

local legacy = Rules.newSave()
legacy.lifetime, legacy.settings, legacy.claimed, legacy.seen = nil, nil, nil, nil
legacy.cash, legacy.best, legacy.streak, legacy.rebirths = 1200, 1000, 3, 2
legacy.finds = { lotus_space = { size = 1, mark = 2, copies = 5 } }
Rules.repair(legacy)
assert(legacy.title == "auto" and legacy.settings.music == 100 and legacy.settings.trades)
assert(
	legacy.lifetime.discoveries == 1
		and legacy.lifetime.Amber == 1
		and legacy.lifetime.streak == 3
		and legacy.lifetime.cash == 1200
)
assert(Rules.ownsTitle(legacy, "rare1000") and not Rules.ownsTitle(legacy, "rare10000"))
assert(not Rules.ownsTitle(legacy, "Amber_1") and not Rules.claim(legacy, "throws_1000"))
assert(Rules.claim(legacy, "Amber_1") and not Rules.claim(legacy, "Amber_1"))
legacy.title = "Amber_1"
legacy.settings = Rules.settings(0, 70, true, false)
Rules.repair(legacy)
assert(legacy.title == "Amber_1" and legacy.settings.effects == 70 and not legacy.settings.trades)
assert(Rules.claim(legacy, "rebirths_1") and not Rules.ownsTitle(legacy, "rebirths_1"))
Rules.recordBest(legacy, "lotus_space", 5000)
Rules.recordBest(legacy, "lotus_lava", 2000)
assert(legacy.bestKey == "lotus_space" and legacy.best == 5000)
legacy.title = "nope"
legacy.lifetime.orbs = 0 / 0
legacy.settings.music = -20
Rules.repair(legacy)
assert(
	legacy.title == "auto" and legacy.lifetime.orbs == 0 and legacy.settings.music == 100 and not legacy.settings.trades
)
for _, bad in { -10, 55, 110, math.huge, 0 / 0, "10", {} } do
	assert(not Rules.settings(bad, 0, true, true) and not Rules.settings(100, bad, true, true))
	assert(not Rules.claim(legacy, bad) and not Rules.ownsTitle(legacy, bad))
end
for _, item in Config.achievements do
	assert(Config.byId[item.id] == item)
	local winner = Rules.newSave()
	winner.lifetime[item.stat] = item.goal
	winner.rebirths, winner.paradoxes, winner.best = item.goal, item.goal, item.goal
	assert(Rules.claim(winner, item.id) and winner.golden == 1 and not Rules.claim(winner, item.id))
	assert(Rules.ownsTitle(winner, item.id) == (item.title ~= nil))
end
print("regole ok", #Config.achievements)

-- L'Albero del Tempo: un seme per rinascita, nessuno in più, e gli effetti restano.
local gardener = Rules.newSave()
assert(Rules.seeds(gardener) == 0 and not Rules.grow(gardener, "luck"))
gardener.rebirths = 3
assert(Rules.grow(gardener, "luck") and Rules.grow(gardener, "sprout") and not Rules.grow(gardener, "nope"))
assert(not Rules.grow(gardener, 0 / 0) and Rules.seeds(gardener) == 1)
assert(Rules.grow(gardener, "fruit") and not Rules.grow(gardener, "fruit"), "si pianta più di quanto si ha")
local calm = Rules.aim(15, 0.05)
assert(
	math.abs(Rules.throwLuck(gardener, calm, 300, false) / Rules.throwLuck(Rules.newSave(), calm, 300, false) - 1.1)
		< 1e-9
)
gardener.golden = 0
assert(Rules.claimStreak(gardener, 5, math.random)[1].golden == Config.daily.gift + 1 and gardener.golden == 4)
for _, object in Config.objects do
	for _, era in Config.eras do
		gardener.finds[Rules.key(object.id, era.id)] = { size = 1, mark = 1, copies = 1 }
	end
end
assert(Rules.rebirth(gardener) and gardener.force == 0 and Rules.seeds(gardener) == 1)
gardener.tree = { luck = 99, roots = 0 / 0, hack = 3 }
Rules.repair(gardener)
assert(
	gardener.tree.luck == 4 and gardener.tree.roots == 0 and gardener.tree.hack == nil,
	"albero rovinato non riparato"
)
local sleeper = Rules.newSave()
sleeper.finds.lotus_space = { size = 1, mark = 1, copies = 1 }
sleeper.lastSeen, sleeper.rebirths, sleeper.tree = 1, 5, { roots = 5 }
local rate = Rules.income(sleeper, 0)
assert(Rules.settleOffline(sleeper, 1e6) == math.floor(18 * 3600 * rate), "le radici non allungano il riposo")
print("albero ok")

-- La Tredicesima Ora: tre passaggi per museo dentro l'evento, una creatura alla volta, mai oltre il cosmico.
do
	local hour = Config.thirteen
	for plot = 1, Config.maxPlayers do
		local last = 0
		for since = 0, Config.eventTiming.seconds - 1 do
			local passes = Rules.handPasses(since, plot)
			assert(passes == 0 and Rules.handTurns(since) == nil or passes - last <= 1)
			last = math.max(last, passes)
		end
		assert(last == 3, `la lancetta passa {last} volte sul museo {plot}`)
	end
	local start = timing.every * 1000 + timing.every - timing.seconds
	while Rules.eventAt(start).id ~= "thirteen" do
		start += timing.every
	end
	assert(Rules.thirteenth(start) == 0 and Rules.thirteenth(start + 100) == 100 and Rules.thirteenth(start - 1) == nil)
	local save = Rules.newSave()
	Rules.record(save, "lotus_space", 1, 1, 1)
	Rules.record(save, "crown_space", 1, 5, 1)
	local key, mark = Rules.touch(save, function()
		return 0
	end, {})
	assert(key == "lotus_space" and mark == 2 and save.finds.lotus_space.mark == 2)
	assert(save.finds.lotus_space.copies == 1 and save.lifetime.touched == 1)
	key, mark = Rules.touch(save, function()
		return 0.999
	end, {})
	assert(mark == hour.top)
	assert(Rules.touch(save, math.random, {}) == nil and save.golden == 1, "oltre il cosmico non si va")
	assert(save.finds.crown_space.mark == 5)
	print("tredicesima ora ok")
end

-- Il Guardiano del Tempo: ogni due ore, annunciato cinque minuti prima, mai insieme a eventi, premio una volta.
do
	local config = Config.guardian
	local at = 7200 * 1000 + config.from
	assert(Rules.guardianAt(at) == "here" and select(2, Rules.guardianAt(at)) == config.stay)
	assert(Rules.guardianAt(at + config.stay) == nil and Rules.guardianAt(at + 7200) == "here")
	assert(Rules.guardianAt(at - 1) == "soon" and select(2, Rules.guardianAt(at - 300)) == 300)
	assert(Rules.guardianAt(at - 301) == nil)
	for time = at - config.warn, at + config.stay - 1 do
		assert(not select(2, Rules.eventAt(time)), "il Guardiano si scontra con un evento")
		assert(Rules.happening(time) == Config.guardianEvent)
	end
	assert(Rules.guardianShare(config.perPlayer, 1, 6) == 1 and Rules.guardianShare(config.perPlayer, 2, 2) == 0.5)
	local save = Rules.newSave()
	save.finds.lotus_space = { size = 1, mark = 1, copies = 1 }
	Rules.tidyPen(save)
	local cash = Rules.guardianReward(save, 0)
	assert(cash == math.floor(Rules.income(save, 0) * config.seconds) and save.cash == cash)
	assert(save.golden == config.golden and save.lifetime.guardians == 1)
	print("guardiano ok")
end

-- La Crepa nel tempo: conta chi c'è, si chiude una volta e paga il giusto.
local per = Config.crack.perPlayer
assert(Rules.crackShare(0, 3, 3) == 0 and Rules.crackShare(per, 1, 1) == 1 and Rules.crackShare(per, 2, 2) == 0.5)
assert(Rules.crackShare(per, 1, 6) == 1, "chi entra dopo allarga la crepa")
assert(Rules.crackShare(per * 2, 4, 2) == 1 and Rules.crackShare(5, 0, 0) < 1)
local mender = Rules.newSave()
mender.finds.lotus_space = { size = 1, mark = 1, copies = 1 }
local pay = Rules.crackReward(mender, 0)
assert(pay == math.floor(Rules.income(mender, 0) * Config.crack.seconds) and mender.cash == pay)
assert(mender.golden == Config.crack.golden and mender.lifetime.cracks == 1)
print("crepa ok")

-- Gli stili: ogni traguardo richiesto esiste, quelli chiusi non si indossano, un salvataggio rovinato torna ai primi.
local plain = Rules.newSave()
for _, kind in Config.styleKinds do
	assert(
		Config.styles[kind][1].id == plain.style[kind] and not Config.styles[kind][1].need,
		"il primo stile è di tutti"
	)
	for index, item in Config.styles[kind] do
		assert(index == 1 or item.price or Config.byId[item.need :: string], `traguardo sbagliato: {item.need}`)
		assert(Rules.wear(plain, kind, item.id) == (index == 1), item.id)
	end
end
assert(
	not Rules.wear(plain, "portal", 3)
		and not Rules.wear(plain, {}, "classic")
		and not Rules.wear(plain, "hat", "classic")
)
plain.lifetime.throws = 100
assert(Rules.wear(plain, "portal", "sunset") and plain.style.portal == "sunset")
Rules.repair(plain)
assert(plain.style.portal == "sunset" and plain.style.trail == "auto")
plain.style = { portal = "void", trail = 7 } :: any
Rules.repair(plain)
assert(plain.style.portal == "classic" and plain.style.trail == "auto" and plain.style.party == "confetti")
plain.style = nil :: any
Rules.repair(plain)
assert(plain.style.party == "confetti")
print("stili ok")

-- Epoche a piedi e compagni
do
	local save = Rules.newSave()
	assert(not Rules.landOpen(save, 1) and Rules.takeShard(save, 1, 1, 0) == nil, "epoca chiusa")
	save.finds[Rules.key("lotus", Config.eras[1].id)] = { size = 1, mark = 1, copies = 1 }
	assert(Rules.landOpen(save, 1) and not Rules.landOpen(save, 2))
	local income, before = Rules.income(save, 0), save.golden
	for index = 1, 5 do
		assert(Rules.takeShard(save, 1, index, 0) == math.floor(income * Config.shard.seconds), "premio della scheggia")
		assert(Rules.takeShard(save, 1, index, 0) == nil, "scheggia presa due volte")
		income = Rules.income(save, 0)
	end
	assert(save.golden == before + Config.shard.golden and Rules.shards(save, 1) == 5 and save.lifetime.shards == 5)
	local key = Rules.key("lotus", Config.eras[1].id)
	local legacy: any = save
	legacy.pal = "nebula"
	Rules.repair(save)
	save.pen = {}
	assert(legacy.pal == nil and Rules.petBonus(save, "cash") == 0)
	save.pen = { key }
	assert(Rules.petBonus(save, "cash") == 0.05 and Rules.petBonus(save, "luck") == 0)
	Rules.trainPen(save, true)
	assert(save.pals.nebula == 2)
	save.pen = {}
	Rules.trainPen(save, false)
	assert(save.pals.nebula == 2 and Rules.petBonus(save, "cash") == 0)
	Rules.repair(save)
	assert(save.pals.nebula == 2 and save.lifetime.shards == 5)
	save.shards = { space = 3, lava = 99, ice = 0 / 0, boh = 31 } :: any
	save.pals.salamander = 10
	Rules.repair(save)
	assert(not save.pals.nebula, "compagni senza schegge")
	assert(save.shards.space == 3 and save.shards.ice == nil and (save.shards :: any).boh == nil)
	for _, pal in Config.pals do
		local found = false
		for _, era in Config.eras do
			found = found or era.id == pal.era
		end
		assert(found, `{pal.id}: epoca sconosciuta`)
	end
	print("schegge e compagni ok")
end

-- Il recinto: rende solo chi c'è dentro; EQUIP BEST trova la squadra migliore; le copie si vendono, una resta sempre.
do
	for index, pal in Config.pals do
		assert(pal.era == Config.eras[index].id, "ogni epoca ha la sua creatura, nello stesso ordine")
	end
	local keeper = Rules.newSave()
	Rules.repair(keeper)
	assert(keeper.slots == Config.pen.free and Rules.income(keeper, 0) == 0)
	for index = 1, 6 do
		Rules.record(keeper, Rules.key(Config.objects[index].id, "space"), 1, 1, 1)
	end
	assert(#keeper.pen == Config.pen.free, "i primi posti si riempiono da soli")
	local few = Rules.income(keeper, 0)
	assert(Rules.equipBest(keeper) and Rules.income(keeper, 0) > few and not Rules.equipBest(keeper))
	assert(table.find(keeper.pen, "butterfly_space") and not table.find(keeper.pen, "lotus_space"))
	assert(
		not Rules.equip(keeper, "lotus_space")
			and not Rules.equip(keeper, "dragon_castle")
			and not Rules.equip(keeper, 5)
	)
	assert(Rules.equip(keeper, "butterfly_space") and #keeper.pen == Config.pen.free - 1)
	assert(Rules.equip(keeper, "lotus_space") and #keeper.pen == Config.pen.free)
	-- la squadra trovata è davvero la migliore: si confronta con tutte
	keeper.finds.lotus_space.mark = 6
	keeper.finds.hourglass_space.mark = 5
	Rules.equipBest(keeper)
	local best, keys = Rules.income(keeper, 0), {}
	for key in keeper.finds do
		table.insert(keys, key)
	end
	for bits = 1, 2 ^ #keys - 1 do
		local team = {}
		for index, key in keys do
			if bit32.btest(bits, bit32.lshift(1, index - 1)) then
				table.insert(team, key)
			end
		end
		if #team <= Config.pen.free then
			keeper.pen = team
			assert(Rules.income(keeper, 0) <= best * (1 + 1e-9), "c'è una squadra migliore")
		end
	end
	Rules.equipBest(keeper)
	-- posti: si pagano, si riempiono, finiscono
	assert(not Rules.buySlot(keeper))
	keeper.cash = Rules.slotPrice(keeper) :: number
	assert(Rules.buySlot(keeper) and keeper.cash == 0 and #keeper.pen == Config.pen.free + 1)
	keeper.cash = math.huge
	while Rules.buySlot(keeper) do
	end
	assert(keeper.slots == Config.pen.most and Rules.slotPrice(keeper) == nil)
	-- chi è in viaggio non occupa il posto nuovo
	keeper.slots, keeper.pen, keeper.cash = Config.pen.free, {}, math.huge
	for key in keeper.finds do
		table.insert(
			keeper.voyages,
			{ key = key, size = 1, mark = 1, era = 1, trip = 1, at = 0, life = keeper.rebirths }
		)
	end
	assert(Rules.buySlot(keeper) and #keeper.pen == 0)
	keeper.voyages, keeper.slots = {}, Config.pen.most
	Rules.equipBest(keeper)
	-- copie
	keeper.cash = 0
	Rules.equip(keeper, "crown_space")
	keeper.finds.crown_space.copies, keeper.finds.musicbox_space.copies = 4, 3
	local count, cash = Rules.extras(keeper)
	assert(count == 3 and cash > 0 and Rules.sell(keeper) == cash and keeper.cash == cash)
	assert(keeper.finds.crown_space.copies == 1 and keeper.finds.musicbox_space.copies == 3 and Rules.sell(keeper) == 0)
	assert(Rules.sell(keeper, "musicbox_space") > 0 and keeper.finds.musicbox_space.copies == 1)
	assert(Rules.sell(keeper, "nope") == 0 and Rules.sell(keeper, 0 / 0) == 0)
	-- chi esce dal museo esce dal recinto; i salvataggi storti si riparano
	assert(Rules.bury(keeper, "butterfly_space", 0) and not table.find(keeper.pen, "butterfly_space"))
	keeper.pen = { "nope", "musicbox_space", "musicbox_space", 5 :: any }
	Rules.repair(keeper)
	assert(#keeper.pen == 1 and keeper.pen[1] == "musicbox_space")
	-- il museo di prima non perde posti
	local old = Rules.newSave()
	for index, object in Config.objects do
		old.finds[Rules.key(object.id, "space")] = { size = 1, mark = 1, copies = 1 }
	end
	Rules.repair(old)
	assert(old.slots == #Config.objects and #old.pen == #Config.objects)
	assert(Rules.creatureName("crown_dino") == "Crown Raptor")
end
print("recinto ok")

-- Lancio multiplo: i posti si comprano in ordine, ogni posto porta il suo tesoro e il primo è il migliore.
do
	local save = Rules.newSave()
	save.cash = 1e300
	Rules.repair(save)
	for hands = 2, #Config.hands.prices + 1 do
		assert(Rules.buyHand(save) and Rules.hands(save) == hands)
	end
	assert(not Rules.buyHand(save) and not Rules.handPrice(save), "gli altri posti non si comprano con i soldi")
	local poor = Rules.newSave()
	poor.cash = Config.hands.prices[1] - 1
	assert(not Rules.buyHand(poor) and Rules.hands(poor) == 1)
	Rules.setPass(save, "hand4", true, true)
	assert(Rules.hands(save) == 4)
	Rules.setPass(save, "hands", true, true)
	assert(Rules.hands(save) == Config.hands.most, "il pacchetto non si somma ai pass singoli")
	for _ = 1, 200 do
		local before = table.clone(save.finds)
		local era = math.random(1, Config.past)
		local rolls = Rules.release(save, era, 3, 1, math.random)
		assert(#rolls == Config.hands.most)
		local hero = rolls[1]
		local rest = table.clone(rolls)
		table.remove(rest, 1)
		local show = Rules.throwShow(era, true, hero.key, hero.size, hero.mark, 2, rest)
		local featured = if show.featured then rest[show.featured] else hero
		local reveal = Rules.reveal(featured.key, featured.size, featured.mark, true)
		local client = Rules.show(era, true, reveal, Rules.rank(featured.size, featured.mark), 2, featured.rarity)
		assert(client.total == show.total and client.born == show.born and client.grade == show.grade)
		for _, roll in rolls do
			assert(not roll.isNew or not before[roll.key], "una copia non è una scoperta")
			assert(hero.isNew or not roll.isNew)
			assert(hero.isNew ~= roll.isNew or hero.rarity >= roll.rarity)
			assert(featured.rarity >= roll.rarity, "la schiusa spetta al più raro")
			assert(featured.rarity > roll.rarity or featured.isNew or not roll.isNew)
		end
	end
	Rules.setPass(save, "hands", false, false)
	Rules.setPass(save, "hand4", false, false)
	assert(
		#Rules.release(save, 1, 1, 1, math.random) == #Config.hands.prices + 1,
		"un pass restituito porta via i suoi posti e non quelli comprati"
	)
end
print("lancio multiplo ok")

-- I pass: soldi, sabbia e posti; il regalo del pacchetto arriva una volta sola e mai in una prova gratuita.
do
	local save = Rules.newSave()
	Rules.repair(save)
	Rules.record(save, "lotus_space", 1, 1, 1)
	local cash, sand, slots, price = Rules.income(save, 0), Rules.sand(save), Rules.slots(save), Rules.slotPrice(save)
	assert(Rules.vipGift(save) == 0)
	local luck = Rules.throwLuck(save, Rules.aim(10, 0.5), 0, false)
	assert(Rules.setPass(save, "vip", true, true) and not Rules.setPass(save, "vip", true, true))
	assert(math.abs(Rules.income(save, 0) / cash - Config.vip.cash) < 1e-9)
	assert(math.abs(Rules.sand(save) / sand - Config.vip.sand) < 1e-9)
	assert(
		Rules.slots(save) == slots + Config.vip.slots and Rules.slotPrice(save) == price,
		"gli altri posti rincarano"
	)
	assert(Rules.throwLuck(save, Rules.aim(10, 0.5), 0, false) == luck, "i Robux non comprano fortuna")
	assert(save.style.trail == "royal" and Rules.netLook(save) == #Config.nets)
	assert(Rules.vipGift(save) == math.floor(Rules.income(save, 0) * Config.vip.gift))
	Rules.setPass(save, "cash2", true, true)
	assert(math.abs(Rules.income(save, 0) / cash - Config.vip.cash * 2) < 1e-9)
	save.cash = 0
	assert(Rules.setPass(save, "starter", true, false) and save.cash == 0, "una prova gratuita non regala soldi")
	Rules.setPass(save, "starter", false, false)
	Rules.setPass(save, "starter", true, true)
	local gift = save.cash
	assert(gift >= Config.starter.cash and Rules.slots(save) == slots + Config.vip.slots + Config.starter.slots)
	Rules.setPass(save, "starter", false, false)
	Rules.setPass(save, "starter", true, true)
	assert(save.cash == gift, "il regalo è arrivato due volte")
	save.cash = Rules.slotPrice(save) :: number
	assert(Rules.buySlot(save) and save.slots == slots + 1)
	Rules.repair(save)
	assert(Rules.owns(save, "vip") and save.gifts.starter and Rules.netLook(save) == #Config.nets)
	Rules.setPass(save, "vip", false, false)
	assert(save.style.trail ~= "royal" and not Rules.wear(save, "trail", "royal"))
	for _, pass in Config.passes do
		assert(pass.asset == 0 or pass.asset > 1e6)
		assert(pass.id ~= "vip" or pass.price == 299)
	end
end
print("pass ok")

-- I poteri del Libro: uno per epoca, arrivano con l'ottavo tesoro e restano dopo la rinascita.
do
	local kinds: { [string]: number } = {}
	for _, era in Config.eras do
		local power = Config.powers[era.id]
		assert(power and power.amount > 0 and Config.powerTexts[power.kind], era.id)
		assert(#Rules.powerText(era.id) < 34 and not string.find(Rules.powerText(era.id), "%.", 1), era.id)
		kinds[power.kind] = (kinds[power.kind] or 0) + power.amount
	end
	local save = Rules.newSave()
	Rules.repair(save)
	local before = { Rules.sand(save), Rules.slots(save), Rules.dailyGift(save), Rules.giftBonus(save) }
	local luck = Rules.throwLuck(save, Rules.aim(10, 0.5), 0, false)
	for eraIndex, era in Config.eras do
		for index, object in Config.objects do
			assert(
				(save.powers[era.id] == true) == (index > Config.powerFinds),
				"il potere arriva con l'ottavo tesoro, né prima né dopo"
			)
			assert(index > 1 or Rules.eraFinds(save, eraIndex) == 0)
			Rules.record(save, Rules.key(object.id, era.id), 1, 1, 1)
		end
		assert(save.powers[era.id], "il potere non è arrivato")
	end
	for kind, total in kinds do
		assert(math.abs(Rules.bookPower(save, kind) - total) < 1e-9, kind)
	end
	assert(math.abs(Rules.sand(save) / before[1] - 1 - kinds.sand) < 1e-9)
	assert(Rules.slots(save) == before[2] + kinds.slot and Rules.dailyGift(save) == before[3] + kinds.golden)
	assert(Rules.giftBonus(save) == before[4] + kinds.gift)
	local now = Rules.throwLuck(save, Rules.aim(10, 0.5), 0, false)
	assert(math.abs(now / luck - 1 - kinds.luck) < 1e-9)
	assert(Rules.rebirth(save) and Rules.discoveries(save) == 0 and Rules.bookPower(save, "cash") == kinds.cash)
	save.powers = { lava = true, nope = true, castle = 3 } :: any
	Rules.repair(save)
	assert(save.powers.lava and not save.powers.nope and not save.powers.castle)
	-- chi aveva già completato un'epoca prima dei poteri li trova al rientro
	for _, object in Config.objects do
		save.finds[Rules.key(object.id, "castle")] = { size = 1, mark = 1, copies = 1 }
	end
	Rules.repair(save)
	assert(save.powers.castle)
end
print("poteri del Libro ok")

-- Il museo si evolve: ogni aspetto arriva a suo tempo e l'ultimo resta.
do
	local seen = 0
	for rebirths = 0, 30 do
		local now, coming = Rules.museum(rebirths)
		assert(now >= seen and now - seen <= 1 and Config.museumLooks[now].from <= rebirths)
		assert(if coming then coming.from > rebirths else now == #Config.museumLooks)
		seen = now
	end
	assert(seen == #Config.museumLooks and Rules.museum(0) == 1)
end
print("museo che si evolve ok")

-- Le spedizioni: chi parte lascia il recinto, il forziere arriva a tempo, non si apre due volte e non si inventa niente.
do
	local save = Rules.newSave()
	Rules.repair(save)
	local tick, HOUR = 0, 3600
	local function roll(): number
		tick = (tick + 0.37) % 1
		return tick
	end
	Rules.record(save, "lotus_space", 3, 2, 1)
	Rules.record(save, "lotus_lava", 1, 1, 1)
	assert(#save.pen == 2 and Rules.posts(save) == 1)
	assert(not Rules.explore(save, "crown_space", 1, 1, 1000), "partita una creatura che non c'è")
	assert(not Rules.explore(save, "lotus_space", 5, 1, 1000), "partita per un'epoca mai raggiunta")
	assert(
		not Rules.explore(save, "lotus_space", 1, 4, 1000) and not Rules.explore(save, "lotus_space", 0 / 0, 1, 1000)
	)
	assert(Rules.explore(save, "lotus_space", 1, 2, 1000))
	assert(#save.pen == 1 and save.finds.lotus_space, "l'esploratrice esce dal recinto, non dal museo")
	assert(not Rules.equip(save, "lotus_space") and not Rules.explore(save, "lotus_lava", 1, 1, 1000))
	Rules.equipBest(save)
	assert(#save.pen == 1 and save.pen[1] == "lotus_lava")
	Rules.repair(save)
	assert(#save.voyages == 1 and #save.pen == 1)
	assert(Rules.voyageLeft(save.voyages[1], 1000 + 3 * HOUR) == HOUR)
	assert(not Rules.unpack(save, 1, 1000, 1000 + 4 * HOUR - 1, roll), "aperto prima del ritorno")
	assert(not Rules.unpack(save, 1, 999, 1e6, roll) and not Rules.unpack(save, 2, 1000, 1e6, roll))
	local cash, golden = save.cash, save.golden
	local worth = Rules.voyageCash(save, 2)
	local chest = Rules.unpack(save, 1, 1000, 1000 + 4 * HOUR, roll) :: Rules.Chest
	assert(#chest.finds == 3 and chest.golden == 1 and worth > 0)
	assert(save.cash == cash + worth and save.golden == golden + 1 and save.lifetime.voyages == 1)
	for _, find in chest.finds do
		assert(select(2, Rules.parse(find.key)) == 1, "il forziere porta tesori dell'epoca del viaggio")
		assert(save.finds[find.key], "un ritrovamento del forziere non è nel museo")
	end
	assert(#save.voyages == 0 and not Rules.unpack(save, 1, 1000, 1e6, roll) and Rules.equip(save, "lotus_space"))
	assert(math.abs(Rules.voyageLuck(3, 3, 2) - 2 * 1.35) < 1e-9)
	-- una rinascita: il viaggio resta, ma la creatura nuova con lo stesso nome è libera; il forziere aspetta l'epoca
	assert(Rules.explore(save, "lotus_lava", 1, 1, 5000))
	save.voyages[1].era = 5
	save.rebirths, save.finds, save.pen = 1, {}, {}
	Rules.record(save, "lotus_lava", 1, 1, 1)
	assert(#save.pen == 1 and not Rules.unpack(save, 1, 5000, 1e6, roll) and Rules.posts(save) == 2)
	save.voyages = { { key = "x" }, 3, { key = "lotus_pirate", era = 99, trip = -1, at = 0 / 0, size = 1e9 } } :: any
	Rules.repair(save)
	assert(#save.voyages == 1 and save.voyages[1].era == #Config.eras and save.voyages[1].at == 0)
end
print("spedizioni ok")

-- Le versioni: una casella per finitura, la pagina completa paga una volta, e restano dopo la rinascita e la riparazione.
do
	assert(#Config.pages == #Config.marks and #Config.objects * #Config.eras * #Config.marks == 1440)
	local save = Rules.newSave()
	local before = Rules.multiplier(save, 0)
	for index, object in Config.objects do
		local key = Rules.key(object.id, "castle")
		Rules.record(save, key, 1, 3, 1)
		Rules.record(save, key, 1, 3, 1) -- la stessa versione non conta due volte
		assert(
			save.lifetime.versions == index and Rules.hasVersion(save, key, 3) and not Rules.hasVersion(save, key, 2)
		)
	end
	assert(save.lifetime.pages == 1 and save.pageCash == Config.pages[3].cash and save.golden == Config.pages[3].golden)
	assert(Rules.multiplier(save, 0) > before)
	Rules.repair(save)
	assert(
		save.lifetime.versions == #Config.objects and save.lifetime.pages == 1 and save.golden == Config.pages[3].golden,
		"riparare ripaga"
	)
	save.versions = nil :: any -- un salvataggio di prima: la finitura di adesso, e per ciò che non c'è più la più semplice
	save.finds["lotus_castle"] = nil
	save.golden = 0
	Rules.repair(save)
	assert(
		save.lifetime.versions == #Config.objects
			and Rules.hasVersion(save, "lotus_castle", 1)
			and not Rules.hasVersion(save, "lotus_castle", 3)
	)
	save.finds["crown_castle"].copies = 1e6
	assert(
		Rules.fuse(save, "crown_castle") and Rules.hasVersion(save, "crown_castle", 4),
		"la Fucina non segna la versione"
	)
	save.versions = { lotus_castle = 1e9, nope = 3, crown_castle = 0 / 0 } :: any
	Rules.repair(save)
	assert(save.versions.lotus_castle == 63 and save.versions.nope == nil)
end

-- La settimana: comincia di lunedì, le sfide contano solo ciò che si fa da allora, la gara si premia una volta.
do
	local monday = os.time({ year = 2026, month = 12, day = 28, hour = 12 }) // 86400 * 86400
	assert(
		Rules.week(monday) == Rules.week(monday - 1) + 1 and Rules.week(monday + 7 * 86400 - 1) == Rules.week(monday)
	)
	assert(Rules.weekLeft(monday) == 7 * 86400 and Rules.weekLeft(monday - 1) == 1)
	for week = 0, 30 do
		local list, known = Rules.challenges(week), {}
		for _, challenge in list do
			assert(not known[challenge.id] and Rules.newSave().lifetime[challenge.id] == 0, challenge.id)
			known[challenge.id] = true
		end
		assert(#list == Config.week.count)
	end
	local save = Rules.newSave()
	for stat in save.lifetime do
		save.lifetime[stat] = 5000
	end
	assert(Rules.startWeek(save, monday) and not Rules.startWeek(save, monday + 60) and not save.contest)
	assert(
		#Rules.payWeek(save) == 0 and Rules.weekCount(save, "perfect") == 0,
		"conta anche ciò che si era fatto prima"
	)
	for stat in save.lifetime do
		save.lifetime[stat] += 400
	end
	assert(#Rules.payWeek(save) == 3 and #Rules.payWeek(save) == 0 and save.golden == 3 * Config.week.golden)
	assert(Rules.startWeek(save, monday + 7 * 86400) and save.contest and save.contest.score == 400)
	assert(not Rules.startWeek(save, monday + 7 * 86400 - 5), "un orologio indietro riapre la settimana e la ripaga")
	Rules.repair(save)
	assert(save.contest and save.contest.week == Rules.week(monday) and save.week.base.throws == 5400)
	local golden = save.golden
	assert(
		Rules.payContest(save, 2) == 30
			and save.golden == golden + 30
			and not save.contest
			and save.lifetime.podiums == 5401
	)
	save.contest = { week = 1, score = 1 }
	assert(Rules.payContest(save, nil) == 0 and not save.contest and save.lifetime.podiums == 5401)
	save.week, save.contest = 5, "x" :: any
	Rules.repair(save)
	assert(save.week.week == 0 and not save.contest)
end
print("versioni e settimana ok")

do -- potenziamenti, pacchi e regali
	local save = Rules.newSave()
	Rules.record(save, Rules.key(Config.objects[1].id, "castle"), 1, 1, 1)
	local income = Rules.income(save, 0)
	assert(Rules.deliver(save, Config.productById.boost_cash, "a"), "il potenziamento non arriva")
	assert(not Rules.deliver(save, Config.productById.boost_cash, "a"), "la stessa ricevuta vale due volte")
	assert(math.abs(Rules.income(save, 0) - income * 2) < 1e-6, "i soldi non raddoppiano")
	assert(
		Rules.packCash(save, 3600) == math.max(Config.boost.least, math.floor(income * 3600)),
		"il pacco conta il potenziamento"
	)
	local settled = 0
	assert(not Rules.tickBoosts(save, 899, function()
		settled += 1
	end))
	assert(Rules.tickBoosts(save, 2, function()
		settled += 1
	end) and settled == 1 and Rules.boost(save, "cash") == 1, "il potenziamento non finisce")
	Rules.deliver(save, Config.productById.boost_luck, "b")
	assert(Rules.boost(save, "luck") == 2, "la fortuna non raddoppia")
	Rules.deliver(save, Config.productById.gift_starter, "c")
	assert(Rules.owns(save, "starter") and save.gifts.starter, "il pass regalato non vale")
	Rules.setPass(save, "starter", false, false)
	assert(Rules.owns(save, "starter"), "il regalo si perde se il pass non è comprato")
	save.receipts, save.boosts = { 5, "x" } :: any, { cash = 0 / 0, altro = 9 } :: any
	Rules.repair(save)
	assert(#save.receipts == 1 and save.boosts.cash == 0 and save.boosts.altro == nil, "acquisti rotti non riparati")
end
print("potenziamenti ok")

do -- la stagione
	local jan = os.time({ year = 2027, month = 1, day = 15, hour = 12 })
	local save = Rules.newSave()
	save.lifetime.throws = 5000
	Rules.startSeason(save, jan)
	assert(Rules.seasonPoints(save) == 0 and #Rules.claimSeason(save) == 0, "i lanci di prima contano")
	local _, month, left = Rules.month(jan)
	assert(month.id == "jan" and left == 16 * 86400 + 12 * 3600, `gennaio finisce tra {left}`)
	local _, december, year = Rules.month(os.time({ year = 2026, month = 12, day = 31, hour = 23 }))
	assert(december.id == "dec" and year == 3600, "dicembre non finisce a Capodanno")
	save.lifetime.throws += 200
	for _, bad in { 0, 11, 1.5, 0 / 0, "1", {} } :: { any } do
		assert(#Rules.claimSeason(save, bad) == 0, "tappa che non esiste")
	end
	assert(#Rules.claimSeason(save, 1, true) == 0, "la fila Premium si ritira senza Premium")
	assert(#Rules.claimSeason(save, 1) == 1 and save.season.free == 1 and #Rules.claimSeason(save, 1) == 0)
	assert(#Rules.claimSeason(save) == 1 and save.golden == 5, "le prime due tappe non pagano")
	assert(#Rules.claimSeason(save) == 0 and #Rules.claimSeason(save, 10) == 0, "le tappe pagano due volte")
	Rules.deliver(save, Config.productById.season, "s")
	assert(
		#Rules.claimSeason(save, 2) == 0 and #Rules.claimSeason(save, 2, true) == 2,
		"la Premium non dà le tappe già passate"
	)
	assert(save.golden == 15)
	assert(save.style.trail == "jan", "la scia della stagione non si indossa")
	save.lifetime.throws += 1e4
	assert(Rules.startSeason(save, jan + 30 * 86400) == 16) -- a febbraio, senza aver ritirato gli ultimi premi
	assert(save.souvenirs.pal_jan and save.souvenirs.pal_janroyal, "gli ultimi premi si perdono a fine mese")
	assert(save.season.free == 0 and not save.season.premium and Rules.seasonPoints(save) == 0, "febbraio non riparte")
	save.season.premium = true
	assert(
		Rules.startSeason(save, jan) == 0 and save.season.premium,
		"un orologio indietro riapre gennaio e toglie la Premium comprata"
	)
	save.season.premium = false
	assert(Rules.petBonus(save, "cash") == 0, "bonus senza recinto")
	Rules.repair(save)
	assert(
		save.souvenirs.pal_janroyal and save.style.trail == "jan" and save.season.id > 0,
		"la riparazione toglie i ricordi"
	)
	save.souvenirs, save.season = { pal_jan = 5 } :: any, 7 :: any
	Rules.repair(save)
	assert(next(save.souvenirs) == nil and save.season.id == 0, "stagione rotta non riparata")
	assert(
		Rules.serverLuck(10, 9) == 2 and Rules.serverLuck(10, 10) == 1 and Rules.serverLuck(nil, 1) == 1,
		"fortuna per tutti"
	)
end
for id, paid in
	{
		season = true,
		server_luck = true,
		boost_luck = true,
		gift_hand4 = true,
		boost_cash = false,
		cash_30 = false,
		gift_vip = false,
	}
do
	assert(Rules.paidLuck(Config.productById[id]) == paid, `{id}: fortuna a pagamento?`)
end
print("stagione ok")

-- I primi minuti: un tasto alla volta, il tutorial, la prima schiusa almeno Crystal
do
	local save = Rules.newSave()
	Rules.repair(save)
	assert(not Rules.open(save, "pen") and Rules.lesson(save) == 1 and Rules.step(save) == 2, "un giocatore nuovo")
	for try = 0, 40 do
		local fresh = Rules.newSave()
		Rules.repair(fresh)
		local first = Rules.release(fresh, 1, 1 + try, 1, function()
			return try / 40.001
		end)[1]
		assert(first.size >= Config.firstSize and Rules.rollSize(5 + try * 2, first.units[1]) >= first.size)
		assert(first.mark >= Config.firstMark, `prima schiusa {first.mark}`)
		assert(Rules.rollMark(5 + try * 2, first.units[2]) >= first.mark, "una sfera la peggiora")
	end
	Rules.advance(save, 0, 1, 3)
	assert(Rules.open(save, "pen") and not Rules.open(save, "bag") and Rules.lesson(save) == 2, "dopo un lancio")
	save.lifetime.flips = Config.lessons.flips
	assert(Rules.lesson(save) == 3 and Rules.step(save) == 4, "dopo la clessidra")
	Rules.advance(save, 0, 1, 1)
	assert(Rules.lesson(save) == 4 and not Rules.graduate(save), "manca l'acquisto")
	save.hourglass = 2
	local golden = save.golden
	assert(Rules.graduate(save) and save.golden == golden + Config.lessons.golden, "premio del tutorial")
	assert(not Rules.graduate(save) and Rules.lesson(save) == nil, "il premio si prende due volte")
	Rules.repair(save)
	assert(save.taught and Rules.lesson(save) == nil, "il tutorial torna")
	local old = Rules.newSave()
	old.lifetime.throws, old.guests, old.inviter = 50, 3 :: any, "x" :: any
	Rules.repair(old)
	assert(old.taught and next(old.guests) == nil and old.inviter == 0, "chi giocava già vede il tutorial")
	old.rebirths = 1
	assert(Rules.open(old, "auto") and Rules.step(old) == #Config.steps and #Config.steps == 10, "dopo una rinascita")
end
-- Inviti, creatura in vetrina, aggiornamenti, numeri a distanza
do
	local save = Rules.newSave()
	Rules.repair(save)
	for _, id in { -1, 0, 1.5, math.huge, 0 / 0, 2 ^ 53, "5" } do
		assert(not Rules.welcomeGuest(save, id), "invito con id falso")
		save.inviter = id :: any
		Rules.repair(save)
		assert(save.inviter == 0)
	end
	assert(not Rules.friendId(5, 5) and Rules.friendId(5, 6))
	assert(Rules.welcomeGuest(save, 5) and not Rules.welcomeGuest(save, 5) and not Rules.welcomeGuest(save, "5"))
	for id = 6, 100 do
		Rules.welcomeGuest(save, id)
	end
	assert(save.golden == Config.invite.golden * Config.invite.most, "troppi premi per gli inviti")
	assert(Rules.star(save, {}) == nil)
	Rules.record(save, "lotus_space", 1, 4, 1)
	Rules.record(save, "lotus_castle", 1, 2, 1)
	Rules.record(save, "lotus_samurai", 1, 2, 1)
	assert(Rules.star(save, {}) == "lotus_space" and Rules.star(save, { lotus_space = true }) == "lotus_samurai")
	local real, first = Config.updates, { at = 1000, name = "FIRST" }
	assert(Rules.update(0) == nil or #real > 0, "aggiornamento inventato")
	Config.updates = { first }
	local soon, left = Rules.update(first.at - 60)
	assert(soon == first and left == 60, "conto alla rovescia")
	for index = 2, #real do
		assert(real[index].at > real[index - 1].at, "aggiornamenti non in ordine di data")
	end
	assert(select(2, Rules.update(math.huge)) == nil)
	Config.updates = real
	local flip, price = Config.training.flip, Config.hourglasses[2].price
	Rules.tune({ ["training.flip"] = flip / 2, ["hourglasses.2.price"] = price * 11, ["no.such"] = 3, maxPlayers = "6" })
	assert(Config.training.flip == flip / 2 and Config.hourglasses[2].price == price, "numero a distanza")
	Rules.tune({})
	assert(Config.training.flip == flip, "il numero non torna com'era")
end
print("inizio ok")

do
	local save = Rules.newSave()
	Rules.repair(save)
	assert(not save.allAges and not save.allTrails)
	for _, value in { 0, -1, 2.5, 1e60, 0 / 0, math.huge, "1", false, {} } do
		assert(not Rules.grant(save, 100, 0, "cash", value))
		assert(not Rules.grant(save, 100, 0, "find", value, 1, 1))
		assert(not Rules.grant(save, 100, 0, "find", 1, value, 1))
		assert(not Rules.grant(save, 100, 0, "find", 1, 1, value))
	end
	assert(not Rules.grant(save, 100, 0, "golden", 100))
	assert(not Rules.grant(save, 100, 0, "force", nil, 1))
	assert(save.lastSeen == 0 and save.cash == 0 and save.golden == 0)
	for _, times in { 10, 1000, 1e6 } do
		local wanted = save.cash + times * Rules.packCash(save, 1)
		assert(Rules.grant(save, 100, 0, "cash", times) and save.cash == wanted)
	end
	assert(Rules.grant(save, 100, 0, "force") and save.force == 100 * Rules.sand(save))
	local ok, key = Rules.grant(save, 100, 0, "find", 1, 1, #Config.marks)
	assert(ok and key == "lotus_space" and save.pen[1] == key)
	for _, action in { "golden", "ages", "glasses", "trails" } do
		assert(Rules.grant(save, 100, 0, action))
	end
	do
		-- Recinto: tutti i pet al massimo, i migliori in recinto e rifiuti.
		local pets = Rules.newSave()
		assert(not Rules.grant(pets, 100, 0, "pen", 1))
		assert(not Rules.grant(pets, 100, 0, "pet", 1))
		assert(not Rules.grant(pets, 100, 0, "pets"))
		assert(Rules.grant(pets, 100, 0, "pen"))
		for _, object in Config.objects do
			for _, era in Config.eras do
				local find = pets.finds[Rules.key(object.id, era.id)]
				assert(find and find.size == #Config.sizes and find.mark == #Config.marks, "pet non al massimo")
			end
		end
		assert(pets.slots == Config.pen.most and #pets.pen == Rules.slots(pets))
		assert(pets.pen[1] == "dragon_end", "il migliore nel recinto è dragon_end")
		local throws = Rules.newSave()
		local rolls = Rules.release(throws, 1, 1, 1, function()
			return 0
		end, true)
		assert(rolls[1].object == "dragon" and rolls[1].size == #Config.sizes and rolls[1].mark == #Config.marks)
		assert(rolls[1].units[1] == 1 and rolls[1].units[2] == 1)
		throws.hands = 2
		local multi = Rules.release(throws, 1, 1, 1, function()
			return 0
		end, true)
		assert(#multi == 2 and multi[1].object == "dragon", "THROW perso con due oggetti")
		-- Fortuna personale: solo durate ammesse, si accumula e ha un tetto.
		assert(not Rules.grant(pets, 100, 0, "luck", 60))
		assert(not Rules.grant(pets, 100, 0, "luck"))
		assert(not Rules.grant(pets, 100, 0, "luck", 900, 1))
		assert(Rules.grant(pets, 100, 0, "luck", 900) and pets.boosts["luck"] == 900)
		assert(Rules.grant(pets, 100, 0, "luck", 14400) and pets.boosts["luck"] == 900 + 14400)
		pets.boosts["luck"] = 604800
		assert(Rules.grant(pets, 100, 0, "luck", 900) and pets.boosts["luck"] == 604800)
	end
	Rules.repair(save)
	assert(save.golden == 10 and save.hourglass == #Config.hourglasses and save.finds.lotus_space.mark == #Config.marks)
	for index in Config.eras do
		assert(Rules.landOpen(save, index) and Rules.reached(save, index))
	end
	for _, list in { Config.styles.trail, Config.passTrails, Config.seasonTrails } do
		for _, trail in list do
			assert(Rules.styleOpen(save, trail))
		end
	end
	save.owned.vip, save.receipts[1] = true, "receipt"
	save.pending = { id = "id", at = 100, with = 2, give = {}, get = {} }
	assert(not Rules.grant(save, 100, 0, "reset") and not Rules.grant(save, 100, 0, "golden"))
	save.pending = nil
	assert(Rules.grant(save, 100, 0, "reset"))
	Rules.repair(save)
	assert(save.force == 0 and save.cash == 0 and not save.allTrails and not save.allAges and not next(save.finds))
	assert(save.owned.vip and save.receipts[1] == "receipt" and save.lastSeen == 100)
	-- DATA RESET: resta solo il registro anti-duplicazione.
	assert(Rules.grant(save, 200, 0, "wipe"))
	Rules.repair(save)
	assert(save.force == 0 and save.cash == 0 and save.lastSeen == 200 and not next(save.finds) and #save.pen == 0)
	assert(
		not save.owned.vip and save.receipts[1] == "receipt" and not save.allTrails and save.slots == Config.pen.free
	)
	assert(not Rules.grant(save, 300, 0, "wipe", 1))
	local now = 100000
	for _, event in Config.events do
		assert(Rules.startEvent(event.id, now))
		local seen, active, left = Rules.happening(now + 2)
		assert(active and event == seen and left == Config.eventTiming.seconds - 2)
		assert((Rules.thirteenth(now + 2) == 2) == (event.id == "thirteen"))
	end
	assert(Rules.startEvent("guardian", now) and not Rules.startEvent("unknown", now))
	assert(Rules.guardianAt(now) == "here" and Rules.happening(now) == Config.guardianEvent)
	assert(Rules.happening(now + Config.guardian.stay) ~= Config.guardianEvent)
end
print("creatore ok")

-- I premi per chi gioca: tempo, giorni, scrigno, ruota.
do
	local gifts = Config.gifts
	local function always(value: number): () -> number
		return function()
			return value
		end
	end
	-- minuti giocati: ognuno una volta sola, a mezzanotte da capo; quelli dimenticati arrivano da soli
	local save = Rules.newSave()
	Rules.tickGifts(save, 0, 100)
	assert(Rules.playGift(save, 1) == 120 and #Rules.claimPlayGifts(save) == 0 and #Rules.claimPlayGifts(save, 1) == 0)
	assert(not Rules.tickGifts(save, 130.5, 100) and Rules.playGift(save, 1) == "ready")
	assert(#Rules.claimPlayGifts(save, 2) == 0 and #Rules.claimPlayGifts(save, 1) == 1 and save.golden == 1)
	assert(
		#Rules.claimPlayGifts(save, 1) == 0 and #Rules.claimPlayGifts(save) == 0 and Rules.playGift(save, 1) == "taken"
	)
	for _, bad in { 0, 9, -1, 1.5, 0 / 0, math.huge } do
		assert(#Rules.claimPlayGifts(save, bad) == 0 and Rules.playGift(save, bad) == "taken")
	end
	Rules.repair(save) -- esce e rientra: niente si ripete, il tempo resta
	assert(not Rules.tickGifts(save, 0, 99) and Rules.playGift(save, 1) == "taken" and save.presents.seconds == 130)
	Rules.tickGifts(save, 600, 100)
	assert(
		Rules.tickGifts(save, 1, 101) and save.golden == 2 and save.cash > 0,
		"un regalo pronto si perde a mezzanotte"
	)
	assert(save.presents.seconds == 1 and save.presents.taken == 0 and Rules.playGift(save, 1) == 119)
	Rules.tickGifts(save, 3600, 101)
	assert(#Rules.claimPlayGifts(save) == #gifts.play and save.presents.spins == 1 and #Rules.claimPlayGifts(save) == 0)

	-- sette giorni: uno al giorno, mai meno lanci d'oro del regalo di una volta; un giorno saltato si perdona, due no
	local loyal = Rules.newSave()
	for day = 1, 7 do
		local at, ready = Rules.streakDay(loyal, 100 + day)
		assert(at == day and ready)
		local before = loyal.golden
		local prizes = Rules.claimStreak(loyal, 100 + day, always(0.99))
		assert(
			#prizes == 1 and loyal.golden - before == prizes[1].golden and loyal.golden - before >= Config.daily.gift
		)
		assert(
			#Rules.claimStreak(loyal, 100 + day, always(0)) == 0 and #Rules.claimStreak(loyal, 99 + day, always(0)) == 0
		)
	end
	assert(loyal.presents.spins == 1 and Rules.streakDay(loyal, 108) == 1, "dopo lo scrigno si ricomincia")
	loyal.presents.streak, loyal.presents.claimedDay = 4, 200
	assert(Rules.streakDay(loyal, 202) == 5 and Rules.streakDay(loyal, 203) == 1)
	assert(select(2, Rules.streakDay(loyal, 200)) == false and select(2, Rules.streakDay(loyal, 203)))
	-- lo scrigno: senza fortuna la scia arriva al quarto, poi lanci d'oro
	for chest = 2, 5 do
		loyal.presents.streak, loyal.presents.claimedDay = 6, 299 + chest
		local prizes = Rules.claimStreak(loyal, 300 + chest, always(0.99))
		assert(#prizes == (if chest < 4 then 1 else 2) and (loyal.souvenirs.trail_seven == true) == (chest >= 4))
		assert(chest < 4 or prizes[2] == gifts.chest.again or prizes[2].trail)
	end
	Rules.repair(loyal)
	assert(loyal.style.trail == "seven" and Rules.styleOpen(loyal, Rules.style("trail", "seven") :: any))
	local lucky = Rules.newSave()
	lucky.presents.streak, lucky.presents.claimedDay = 6, 300
	assert(#Rules.claimStreak(lucky, 301, always(gifts.chest.chance - 0.01)) == 2 and lucky.souvenirs.trail_seven)

	-- la ruota: un giro ogni 24 ore più quelli vinti o comprati; esce quanto è scritto
	local sum, seen = 0, {}
	for _, slice in gifts.wheel do
		sum += slice.weight
	end
	assert(sum == 100 and #gifts.wheel == 8, "le probabilità della ruota non fanno 100")
	local spinner, at = Rules.newSave(), 1.8e9 + 80000 -- di sera: il gratis non torna a mezzanotte
	Rules.repair(spinner)
	assert(Rules.spins(spinner, at) == 1 and Rules.spinWait(spinner, at) == 0 and Rules.spin(spinner, at, always(0.5)))
	assert(Rules.spins(spinner, at) == 0 and Rules.spin(spinner, at, math.random) == nil)
	assert(Rules.spinWait(spinner, at + 100) == 86300 and Rules.spins(spinner, at + 86399) == 0)
	assert(Rules.spins(spinner, at + 86400) == 1, "il giro del giorno dopo")
	assert(Rules.spins(spinner, at - 100000) == 1, "un istante nel futuro non blocca per sempre")
	spinner.presents.spins = 40000
	for _ = 1, 40000 do
		local index = Rules.spin(spinner, at, math.random) :: number
		seen[index] = (seen[index] or 0) + 1
	end
	assert(Rules.spins(spinner, at) == 0)
	for index, slice in gifts.wheel do
		assert(math.abs(seen[index] / 400 - slice.weight) < 1.5, `spicchio {index}: {seen[index] / 400}%`)
		assert(slice.weight > 5 or gifts.wheel[index % 8 + 1].weight > 5, `spicchio {index}: due rari vicini`)
	end

	-- il pavone: il raro della ruota, il migliore fra gli esclusivi; chi lo ha già riceve lanci d'oro
	local lucky = Rules.newSave()
	Rules.repair(lucky)
	local index, prize = Rules.spin(lucky, at, always(0))
	assert(index == 1 and (prize :: any).pal and lucky.souvenirs.pal_peacock and lucky.golden == 0)
	lucky.presents.spins = 1
	local again, golden = Rules.spin(lucky, at, always(0))
	assert(again == 1 and golden == gifts.wheelAgain and lucky.golden == 40, "il pavone si vince due volte")
	lucky.pals.peacock = 3
	Rules.repair(lucky)
	assert(lucky.souvenirs.pal_peacock and lucky.pals.peacock == 3, "il pavone si perde al caricamento")
	local peacock: any
	for _, pal in Config.seasonPals do
		peacock = if pal.id == "peacock" then pal else peacock
	end
	for _, list in { Config.pals, Config.seasonPals } do
		for _, pal in list do
			assert(pal == peacock or Rules.palWorth(pal, 1) < peacock.base or pal.kind ~= "cash", pal.id)
		end
	end

	-- i salvataggi di prima segnavano il giorno del giro
	local before = Rules.newSave() :: any
	before.presents.wheelAt, before.presents.wheelDay = nil, 20000
	Rules.repair(before)
	assert(before.presents.wheelAt == 20000 * 86400 and Rules.spins(before, 20000 * 86400 + 500) == 0)
	assert(Rules.spins(before, 20001 * 86400) == 1)

	-- una giornata intera, coi giri più ricchi: al massimo 90 minuti di guadagno (un potenziamento ne vale 15)
	local function minutes(prize: Config.Prize): number
		return (prize.cash or 0) / 60 + (if prize.boost then Config.boost.seconds / 60 else 0)
	end
	local played, best = 0, 0
	for _, gift in gifts.play do
		played += minutes(gift.prize)
	end
	for _, slice in gifts.wheel do
		best = math.max(best, minutes(slice.prize))
	end
	for day, prize in gifts.streak do
		local total = played + minutes(prize) + best * (2 + (prize.spin or 0))
		assert(total <= 90, `giorno {day}: {total} minuti`)
	end

	-- salvataggi di prima e rovinati; i regali dei pass già consegnati restano tali
	local old = Rules.newSave() :: any
	old.presents, old.gifts, old.owned = nil, { starter = true, vip = true }, { starter = true }
	Rules.repair(old)
	assert(
		old.gifts.starter
			and old.gifts.vip
			and not Rules.starterGift(old, "starter")
			and old.cash == 0
			and old.golden == 0
	)
	assert(Rules.streakDay(old, 100) == 1 and Rules.spins(old, 1.8e9) == 1)
	old.presents = {
		day = 0 / 0,
		seconds = -5,
		taken = 1e9,
		streak = 99,
		claimedDay = 1e15,
		spins = "x",
		wheelDay = 1e15,
		chests = {},
	}
	Rules.repair(old)
	assert(Rules.tickGifts(old, 0, 100) and old.presents.taken == 0 and Rules.spins(old, 1.8e9) == 1)
	assert(Rules.streakDay(old, 100) == 1 and #Rules.claimStreak(old, 100, always(0.99)) == 1)
	old.presents = 5
	Rules.repair(old)
	assert(old.presents.streak == 0)

	local hero = Rules.newSave()
	hero.lifetime.throws, hero.lifetime.flips = 100, 100
	assert(Rules.claimAll(hero) == 3 and hero.golden == 3 * Config.achievementReward and Rules.claimAll(hero) == 0)
end
print("premi ok")
