local V=require("@lune/process").args[1]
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
local REPEATS = 3 -- lanci di ripetizione quando non manca più nulla

local REBIRTHS = 6
local CROSSING = `era {Config.past + 1}`
local PAST = #Config.objects * Config.past
local EVERYTHING = #Config.objects * #Config.eras

-- Con `beyond` rinasce una volta sola, attraversa il presente e finisce tutto il museo.
-- Senza rinascite si ferma al museo completo; con le rinascite segna quanto dura ognuna.
local function simulate(seed: number, rebirths: boolean, rewards: boolean?, beyond: boolean?): { [string]: number }
	math.randomseed(seed)
	local save = Rules.newSave()
	local times: { [string]: number } = {}
	local start = 1.8e9 + math.random(0, 2700) -- gli eventi arrivano a orario fisso
	local now, lastRebirth = start, start
	save.lastSeen = now
	Rules.startSeason(save, now)
	local repeats, trained, thrown, counted = 0, 0, 0, now
	local function mark(name: string)
		times[name] = times[name] or now - start
	end
	-- Le epoche note, più quella dopo il presente appena la forza basta: il primo lancio senza freno la scopre.
	local function open(era: number): boolean
		return Rules.reached(save, era) or era == Config.past + 1 and Rules.power(save) >= Config.eras[era].force
	end
	while
		now - start < 24 * 3600
		and (
			if rebirths then save.rebirths < REBIRTHS else Rules.discoveries(save) < if beyond then EVERYTHING else PAST
		)
	do
		-- la sacca ha già deciso l'oggetto; col freno si va nell'epoca più ricca in cui gli manca qualcosa. Se manca solo
		-- ad altri oggetti si lancia lo stesso nella più ricca, per arrivare a loro.
		local bestObject, bestEra = 1, 1
		for objectIndex, object in Config.objects do
			bestObject = if object.id == save.next then objectIndex else bestObject
		end
		local missing, wanted = 0, 0
		for era, info in Config.eras do
			if open(era) then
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
				if open(era) then
					mark(`raggiunta {era}`)
				end
			end
			continue
		end
		repeats -= if missing == 0 then 1 else 0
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
		Rules.claimStreak(save, now // 86400, math.random)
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
		local level, clicks = Rules.rollLevel(luck, golden or Rules.luckyIn(save) == 0, math.random)
		save.dry = if level == 1 then save.dry + 1 else 0
		local full = hero.isNew or math.round(hero.rarity) >= Config.show.rare or level > 1
		clicks = if full then clicks else 0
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
		now += Rules.throwShow(aim.era, full, key, size, matter, clicks, rolls).total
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
			if string.find(V,'p') then Rules.claimPlayGifts(save) end
						while string.find(V,'w') and Rules.spin(save, today, math.random) do
			end
			if string.find(V,'S') then Rules.claimSeason(save) end
		end
	end
	times.allenato, times.lanci = trained, thrown * 60
	return times
end


local P=Config.gifts.play
local W=Config.gifts.wheel
if string.find(V,"A") or string.find(V,"B") then
P[3].prize={golden=1} P[5].prize={golden=2} P[6].prize={cash=240} P[8].prize={golden=3,spin=1}
W[1].prize={golden=1} W[2].prize={cash=120} W[3].prize={golden=2} W[4].prize={cash=300} W[5].weight=6 W[1].weight=29 W[6].prize={golden=6} W[7].prize={cash=600} W[8].prize={golden=20}
end
if string.find(V,"C") then
P[2].prize={cash=30} P[3].prize={golden=1} P[4].prize={cash=45} P[5].prize={golden=2} P[6].prize={cash=120} P[8].prize={golden=3,spin=1}
local w={{{golden=1},34},{{cash=60},22},{{golden=2},18},{{cash=180},14},{{golden=4},6},{{boost=true},3},{{cash=600},2},{{golden=15},1}}
for k,v in w do W[k].prize=v[1] W[k].weight=v[2] end
end
if string.find(V,"B") then P[2].prize={golden=1} P[4].prize={cash=60} P[6].prize={cash=120} W[2].weight=14 W[1].weight=37 end
local a,b={},{}
for seed=1,tonumber(require('@lune/process').args[2]) or 101 do local x,y=simulate(seed,true),simulate(seed,true,true)
for i=1,REBIRTHS do local n=`rinascita {i}` a[i]=(a[i] or 0)+x[n] b[i]=(b[i] or 0)+y[n] end end
local t=V for i=1,REBIRTHS do t..=string.format(" %+.2f",(b[i]/a[i]-1)*100) end print(t)
