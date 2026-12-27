
-- Un giocatore medio simulato: si allena alla Clessidra, lancia, sbaglia un po', compra appena può.
local Config = require("../src/shared/Config")
local Rules = require("../src/shared/Rules")

local SECONDS_TO_AIM = 3 -- tra uno spettacolo e il lancio dopo
local ORBS_SHARP, ORBS_CAUGHT = 0.6, 0.85 -- quante ne prende nel verde, e in tutto
local PERFECT, FRAME = 0.4, 0.08 -- quante volte ci riesce
local GRAINS_CAUGHT = 0.7
local BLOCK = 40 -- secondi alla Clessidra prima di tornare a lanciare
local HOURS = tonumber(require("@lune/process").args[1]) or 40
local REPEATS = 3 -- lanci di ripetizione quando non manca più nulla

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
	local repeats, trained, thrown = 0, 0, 0
	local hour, events = 0.5, 0
	local function mark(name: string)
		times[name] = times[name] or now - start
	end
	while
		now - start < HOURS * 3600
	do
		-- la sacca ha già deciso l'oggetto; col freno si va nell'epoca più ricca in cui gli manca qualcosa. Se manca solo
		-- ad altri oggetti si lancia lo stesso nella più ricca, per arrivare a loro.
		local bestObject, bestEra = 1, 1
		for objectIndex, object in Config.objects do
			bestObject = if object.id == save.next then objectIndex else bestObject
		end
		local missing, wanted = 0, 0
		for era, info in Config.eras do
			if Rules.reached(save, era) then
				bestEra = if wanted == 0 then era else bestEra
				for objectIndex, object in Config.objects do
					if save.objects[object.id] and not save.finds[Rules.key(object.id, info.id)] then
						missing += 1
						if objectIndex == bestObject then
							bestEra, wanted = era, era
						end
					end
				end
			end
		end
		if missing == 0 and repeats <= 0 then -- niente di nuovo: alla Clessidra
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
				if Rules.reached(save, era) then
					mark(`raggiunta {era}`)
				end
			end
			continue
		end
		repeats -= if missing == 0 then 1 else 0
		now += SECONDS_TO_AIM
		Rules.settle(save, now, 0)
		local ahead, luckyHit = Rules.isAhead(bestEra), math.random()
		local fraction = if luckyHit < FRAME
			then 0.98
			elseif luckyHit < FRAME + PERFECT then 0.9
			else 0.55 + math.random() * 0.31
		local aim = Rules.aim(Rules.power(save), fraction, ahead, bestEra)
		local event, active = Rules.eventAt(now)
		Rules.startDay(save, now // 1)
		local golden = save.golden > 0 and Rules.discoveries(save) >= 3
		save.golden -= if golden then 1 else 0
		local luck, streak = Rules.throwLuck(save, aim, now, golden)
		save.streak = streak
		thrown += 1
		local rolls = Rules.release(save, aim.era, luck, if active then event.copies else 1, math.random)
		for _, roll in rolls do
			mark(`stella {Rules.stars(save, roll.object)}`)
		end
		local hero = rolls[1]
		local key, size, matter = hero.key, hero.size, hero.mark
		local level, clicks = Rules.rollLevel(luck, golden or Rules.luckyIn(save) == 0, false, math.random)
		save.dry = if level == 1 then save.dry + 1 else 0
		local full = hero.isNew or hero.rarity >= Config.show.rare or level > 1
		clicks = if full then clicks else 0
		if clicks > 0 then -- le sfere prese in viaggio
			local caught = 0
			for _ = 1, clicks do
				local hit = math.random()
				caught += if hit < ORBS_SHARP then 1 elseif hit < ORBS_CAUGHT then Config.orb.late else 0
			end
			local more = luck * Rules.orbLuck(level, caught)
			size, matter = Rules.rollSize(more, hero.units[1]), Rules.rollMark(more, hero.units[2])
			Rules.record(save, key, size, matter, 0)
		end
		times.veloci = (times.veloci or 0) + (if full then 0 else 60)
		now += Rules.show(aim.era, full, Rules.reveal(key, size, matter, full), Rules.rank(size, matter), clicks).total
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
		while Rules.buyBag(save) do
			mark(`sacca {save.bag}`)
			mark(`oggetto {Config.objects[Rules.bagObjects(save.bag)].id}`)
		end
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
		if Rules.paradox(save) then
			print(string.format("   PARADOSSO %d a %.1f ore", save.paradoxes, (now - start) / 3600))
			events += 1
		end
		if Rules.rebirth(save) then
			Rules.grow(save, Config.tree[(save.rebirths - 1) % #Config.tree + 1].id)
			print(string.format("   rinascita %d a %.2f ore (%.1f min) scoperte chieste %d", save.rebirths, (now - start) / 3600, (now - lastRebirth) / 60, Rules.rebirthNeed and 0 or 0))
			lastRebirth = now
		end
		if now - start >= hour * 3600 then
			local versions, stars5, claimed = 0, 0, 0
			for _, mask in save.versions do versions += bit32.countrbits and 0 or 0 for i = 0, 5 do versions += bit32.extract(mask, i) end end
			for _, object in Config.objects do stars5 += Rules.stars(save, object.id) end
			for _, item in Config.achievements do if save.claimed and save.claimed[item.id] then claimed += 1 end end
			print(string.format("ORA %5.1f  scoperte %3d  versioni %4d  stelle %2d/80  clessidra %2d  posti %2d  lanci %d  rin %d par %d  soldi %.2e  reddito/s %.2e  forza %.2e  traguardi %d/%d", hour, Rules.discoveries(save), versions, stars5, save.hourglass, save.slots, save.hands, save.rebirths, save.paradoxes, save.cash, Rules.income(save, 0), save.force, claimed, #Config.achievements))
			hour = if hour < 4 then hour + 0.5 elseif hour < 12 then hour + 1 else hour + 4
		end
		if rewards then
			for _, item in Config.achievements do
				Rules.claim(save, item.id)
			end
		end
	end
	times.allenato, times.lanci = trained, thrown * 60
	return times
end


local t = simulate(7, true, true)
print("allenato", t.allenato/3600, "lanci", t.lanci/60)
for name, at in t do if string.find(name, "scia") or string.find(name, "clessidra") or string.find(name,"lancio") then print(name, string.format("%.1f min", at/60)) end end
