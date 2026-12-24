--!strict
-- Regole pure del gioco: mira, sorteggio, guadagni, acquisti. Nessun servizio Roblox.

local Config = require("./Config")
local EconomyMath = require("./EconomyMath")

export type Find = { size: number, mark: number, copies: number }
-- Uno scambio accettato ma non ancora chiuso: decide il registro del server.
export type Pending = { id: string, at: number, with: number, give: { string }, get: { [string]: Find } }
export type PastTrade = { at: number, with: number, gave: { [string]: Find }, got: { [string]: Find } }
export type Save = {
	cash: number,
	lastSeen: number,
	reach: number,
	objects: { [string]: boolean },
	finds: { [string]: Find },
	rebirths: number,
	golden: number, -- lanci d'oro da usare
	streak: number, -- PERFECT di fila
	best: number, -- la cosa più rara mai trovata: 1 su `best`
	daily: { day: number, counts: { [string]: number } },
	codes: { [string]: boolean }, -- codici regalo già usati
	board: boolean, -- la classifica globale è in vista
	pending: Pending?,
	history: { PastTrade }, -- gli ultimi scambi, dal più recente
}
export type Side = { userId: number, save: Save, offer: { string } }
-- `open`: nella rivelazione, quando compare il reperto
export type Show = { flight: number, tunnel: number, open: number, reveal: number, landAt: number, total: number }
export type Aim = { era: number, years: number, perfect: boolean }

local Rules = {}

function Rules.newSave(): Save
	return {
		cash = 0,
		lastSeen = 0,
		reach = 0,
		objects = { lotus = true },
		finds = {},
		rebirths = 0,
		golden = 0,
		streak = 0,
		best = 0,
		daily = { day = 0, counts = {} },
		codes = {},
		board = false,
		history = {},
	}
end

function Rules.key(objectId: string, eraId: string): string
	return `{objectId}_{eraId}`
end

-- Il contrario di key: indice dell'oggetto e dell'epoca, o nil se la chiave non esiste.
function Rules.parse(key: unknown): (number?, number?)
	for objectIndex, object in Config.objects do
		for era, info in Config.eras do
			if Rules.key(object.id, info.id) == key then
				return objectIndex, era
			end
		end
	end
	return nil, nil
end

function Rules.objectById(objectId: unknown): Config.Object?
	for _, object in Config.objects do
		if object.id == objectId then
			return object
		end
	end
	return nil
end

-- I sei oggetti della prima versione: i loro reperti diventano quelli nuovi.
local RENAMED = {
	lotus = "seed",
	hourglass = "coin",
	crown = "bone",
	butterfly = "duck",
	sword = "phone",
	world = "pizza",
} :: { [string]: string }

local function repairFinds(saved: { [string]: Find }): { [string]: Find }
	local finds: { [string]: Find } = {}
	for _, object in Config.objects do
		for _, era in Config.eras do
			local key = Rules.key(object.id, era.id)
			local find = saved[key] or saved[Rules.key(RENAMED[object.id] or "", era.id)]
			if type(find) == "table" then
				finds[key] = {
					size = math.max(1, EconomyMath.sanitizeLevel(find.size, #Config.sizes)),
					mark = math.max(1, EconomyMath.sanitizeLevel(find.mark, #Config.marks)), -- i reperti vecchi non ce l'hanno
					copies = math.max(1, EconomyMath.sanitizeAmount(find.copies)),
				}
			end
		end
	end
	return finds
end

-- Ripara un salvataggio caricato, senza mai dare errore. Toglie ciò che non esiste più.
function Rules.repair(save: Save)
	save.cash = EconomyMath.sanitizeAmount(save.cash)
	save.lastSeen = EconomyMath.sanitizeAmount(save.lastSeen)
	save.reach = EconomyMath.sanitizeLevel(save.reach, Config.reach.maxLevel)
	save.rebirths = EconomyMath.sanitizeAmount(save.rebirths)
	save.golden = EconomyMath.sanitizeAmount(save.golden)
	save.streak = EconomyMath.sanitizeLevel(save.streak, Config.maxStreak)
	save.best = EconomyMath.sanitizeAmount(save.best)
	local counts: { [string]: number } = {}
	for _, mission in Config.missions do
		counts[mission.id] = EconomyMath.sanitizeLevel(save.daily.counts[mission.id], mission.goal)
	end
	save.daily = { day = EconomyMath.sanitizeAmount(save.daily.day), counts = counts }
	local codes: { [string]: boolean } = {}
	for code, used in save.codes do
		if used == true then
			codes[code] = true
		end
	end
	save.codes = codes
	save.board = save.board == true
	local objects: { [string]: boolean } = { lotus = true }
	for _, object in Config.objects do
		if save.objects[object.id] == true or save.objects[RENAMED[object.id] or ""] == true then
			objects[object.id] = true
		end
	end
	save.objects = objects
	save.finds = repairFinds(save.finds)
	if save.pending then
		save.pending.get = repairFinds(save.pending.get)
	end
	for _, past in save.history do
		past.gave, past.got = repairFinds(past.gave), repairFinds(past.got)
	end
end

-- Quante epoche copre la barra a questo livello di gittata.
function Rules.reach(level: number): number
	return math.min(Config.reach.start + Config.reach.step * level, #Config.eras)
end

function Rules.reachCost(level: number): number?
	if level >= Config.reach.maxLevel then
		return nil
	end
	local early = math.min(level, Config.reach.lateFrom)
	return math.floor(
		Config.reach.baseCost * Config.reach.costGrowth ^ early * Config.reach.lateGrowth ^ (level - early)
	)
end

-- Quanti livelli di gittata mancano per vedere un'epoca nuova.
function Rules.toNextAge(level: number): number?
	local shown = math.ceil(Rules.reach(level) - 1e-9)
	for more = 1, Config.reach.maxLevel - level do
		if math.ceil(Rules.reach(level + more) - 1e-9) > shown then
			return more
		end
	end
	return nil
end

-- Dove cade un lancio fermato alla frazione `fraction` (0-1) della barra.
function Rules.aim(level: number, fraction: number): Aim
	local reach = Rules.reach(level)
	local units = math.clamp(fraction, 0, 1) * reach
	local era = math.min(math.floor(units) + 1, math.ceil(reach - 1e-9))
	local within = units - (era - 1)
	local visible = math.min(1, reach - (era - 1)) -- l'ultima epoca può essere raggiunta solo in parte
	local info = Config.eras[era]
	return {
		era = era,
		years = math.floor(info.from * (info.to / info.from) ^ within + 0.5),
		perfect = math.abs(within - visible / 2) <= visible * Config.perfectZone / 2,
	}
end

-- Quale rivelazione spetta a un reperto. I segni rari ne hanno due, che si alternano; i colossi cadono dal cielo.
function Rules.reveal(key: string, size: number, mark: number, full: boolean): string
	if not full then
		return "copy"
	elseif size == #Config.sizes and mark < 4 then -- un segno Cosmic o Paradox è più raro di un colosso
		return "giant"
	end
	local objectIndex, era = Rules.parse(key)
	return Config.revealsByMark[mark][((objectIndex or 0) + (era or 0)) % 2 + 1]
end

-- I tempi dello spettacolo di un lancio, uguali per server e client. `full` per scoperte e rarità.
function Rules.show(era: number, full: boolean, reveal: string?): Show
	local reveals: { [string]: { open: number, hold: number } } = Config.reveals :: any
	local scene = reveals[reveal or if full then "sand" else "copy"]
	local timing = if full then Config.show.new else Config.show.copy
	local tunnel = timing.tunnel + timing.perEra * era
	local landAt = Config.show.windup + timing.flight + tunnel + scene.open + scene.hold
	return {
		flight = timing.flight,
		tunnel = tunnel,
		open = scene.open,
		reveal = scene.open + scene.hold,
		landAt = landAt,
		total = landAt + timing.land,
	}
end

-- Quando compare ogni sfera del tempo, in secondi dall'inizio del viaggio: una per epoca attraversata.
function Rules.orbs(era: number, tunnel: number): { number }
	local times = {}
	for index = 1, era do
		times[index] = tunnel * Config.orb.before * (index - 0.75) / era
	end
	return times
end

-- Quanto le sfere prese moltiplicano la fortuna del lancio.
function Rules.orbLuck(caught: number): number
	return 1 + Config.orb.luck * caught
end

-- L'epoca fortunata cambia ogni giorno (UTC) ed è uguale per tutti.
function Rules.hotEra(unixTime: number): number
	return math.floor(unixTime / 86400) % #Config.eras + 1
end

-- L'evento in corso o il prossimo, se è attivo, e i secondi che mancano alla fine o all'inizio.
function Rules.eventAt(unixTime: number): (Config.Event, boolean, number)
	local timing = Config.eventTiming
	local event = Config.events[math.floor(unixTime / timing.every) % #Config.events + 1]
	local untilEnd = timing.every - unixTime % timing.every
	local active = untilEnd <= timing.seconds
	return event, active, if active then untilEnd else untilEnd - timing.seconds
end

-- Dove si trova il cursore, da 0 a 1. Dipende solo da ora e gittata, così server e client vedono lo stesso.
function Rules.cursor(unixTime: number, level: number): number
	local event, active = Rules.eventAt(unixTime)
	local sweep = Config.sweepSeconds
		* (if active then event.sweep else 1)
		* math.max(1, Rules.reach(level) / Config.sweepEras)
	return 1 - math.abs(1 - (unixTime / sweep) % 2)
end

function Rules.luck(streak: number, hot: boolean, event: number, golden: boolean): number
	return (1 + streak) * (if hot then Config.hotEraLuck else 1) * event * (if golden then Config.goldenLuck else 1)
end

-- La fortuna di un lancio e i PERFECT di fila dopo averlo fatto. La stessa per il server e per la scritta di chi mira.
function Rules.throwLuck(save: Save, aim: Aim, unixTime: number, golden: boolean): (number, number)
	local event, active = Rules.eventAt(unixTime)
	local streak = if aim.perfect then math.min(save.streak + 1, Config.maxStreak) else 0
	local hot = Rules.hotEra(unixTime) == aim.era
	return Rules.luck(streak, hot, if active then event.luck else 1, golden), streak
end

type Outcome = { id: string, weight: number }

-- Le stesse liste servono al sorteggio e alle probabilità mostrate.
local function lucky(list: { Outcome }, luck: number): { EconomyMath.WeightedOutcome }
	local outcomes = {}
	for index, entry in list do -- più è raro, più la fortuna conta: il primo resta fermo, l'ultimo la prende tutta
		table.insert(outcomes, { id = entry.id, weight = entry.weight * luck ^ ((index - 1) / (#list - 1)) })
	end
	return outcomes
end

function Rules.sizeOutcomes(luck: number): { EconomyMath.WeightedOutcome }
	return lucky(Config.sizes :: { any }, luck)
end

function Rules.markOutcomes(luck: number): { EconomyMath.WeightedOutcome }
	return lucky(Config.marks :: { any }, luck)
end

local function roll(outcomes: { EconomyMath.WeightedOutcome }, unit: number): number
	local id = EconomyMath.pickWeighted(outcomes, unit)
	for index, outcome in outcomes do
		if outcome.id == id then
			return index
		end
	end
	error("esito sconosciuto")
end

function Rules.rollSize(luck: number, unit: number): number
	return roll(Rules.sizeOutcomes(luck), unit)
end

function Rules.rollMark(luck: number, unit: number): number
	return roll(Rules.markOutcomes(luck), unit)
end

-- "1 su quanti" escono questa taglia e questo segno insieme, senza fortuna: la rarità della cosa, uguale per tutti.
function Rules.rarity(size: number, mark: number): number
	local sizes = EconomyMath.oddsPercent(Rules.sizeOutcomes(1))
	local marks = EconomyMath.oddsPercent(Rules.markOutcomes(1))
	return 1e4 / (sizes[Config.sizes[size].id] * marks[Config.marks[mark].id])
end

-- "COLOSSAL PARADOX", "AMBER", oppure vuoto.
function Rules.title(size: number, mark: number): string
	local words = {}
	if size > 1 then
		table.insert(words, string.upper(Config.sizes[size].id))
	end
	if mark > 1 then
		table.insert(words, string.upper(Config.marks[mark].id))
	end
	return table.concat(words, " ")
end

-- Il colore di un reperto: il segno conta più della taglia.
function Rules.color(size: number, mark: number): string
	return if mark > 1 then Config.marks[mark].color else Config.sizes[size].color
end

-- Aggiunge copie di un reperto al museo. Vero se è una scoperta nuova.
-- Il reperto tiene la taglia migliore e il segno migliore, anche se arrivano da lanci diversi.
function Rules.record(save: Save, key: string, size: number, mark: number, copies: number): boolean
	local find = save.finds[key]
	if not find then
		save.finds[key] = { size = size, mark = mark, copies = copies }
		return true
	end
	find.size = math.max(find.size, size)
	find.mark = math.max(find.mark, mark)
	find.copies += copies
	return false
end

function Rules.discoveries(save: Save): number
	local count = 0
	for _ in save.finds do
		count += 1
	end
	return count
end

-- Classifica globale: contano prima le rinascite, poi le scoperte. Un solo intero, come vuole OrderedDataStore.
export type Rank = { userId: number, score: number, name: string }
local REBIRTH_SCORE = 1000

function Rules.score(save: Save): number
	return save.rebirths * REBIRTH_SCORE + Rules.discoveries(save)
end

-- Il contrario di score: rinascite e scoperte
function Rules.parseScore(score: number): (number, number)
	return score // REBIRTH_SCORE, score % REBIRTH_SCORE
end

-- La classifica con il mio punteggio di adesso, senza aspettare la prossima lettura. A pari merito passa chi c'era già.
-- Il posto è nil se sono fuori da quelli letti (o non ho ancora scoperto nulla).
function Rules.ranking(ranks: { Rank }, me: Rank): ({ Rank }, number?)
	local list: { Rank } = {}
	local place: number?
	for _, rank in ranks do
		if rank.userId ~= me.userId then
			if not place and me.score > rank.score then
				table.insert(list, me)
				place = #list
			end
			table.insert(list, rank)
		end
	end
	if not place and me.score > 0 and #list < Config.board.size then
		table.insert(list, me)
		place = #list
	end
	return list, place
end

-- Moltiplicatore di tutto il museo: scoperte, amici nel server e rinascite.
function Rules.multiplier(save: Save, friends: number): number
	return (1 + Config.discoveryBonus * Rules.discoveries(save))
		* (1 + Config.friendBonus * friends)
		* (1 + Config.rebirth.cashBonus * save.rebirths)
end

-- Soldi al secondo di un reperto, prima del moltiplicatore del museo.
function Rules.findIncome(objectIndex: number, era: number, find: Find): number
	return Config.objects[objectIndex].income
		* Config.eras[era].income
		* Config.sizes[find.size].income
		* Config.marks[find.mark].income
		* (1 + Config.copyBonus * (find.copies - 1))
end

function Rules.eraFinds(save: Save, era: number): number
	local count = 0
	for _, object in Config.objects do
		count += if save.finds[Rules.key(object.id, Config.eras[era].id)] then 1 else 0
	end
	return count
end

-- Quanto si moltiplicano i soldi di un'epoca con `count` reperti diversi.
function Rules.setBonus(count: number): number
	return Config.set.bonus ^ (count // Config.set.every)
end

function Rules.income(save: Save, friends: number): number
	local total = 0
	for era, info in Config.eras do
		local bonus = Rules.setBonus(Rules.eraFinds(save, era))
		for objectIndex, object in Config.objects do
			local find = save.finds[Rules.key(object.id, info.id)]
			if find then
				total += Rules.findIncome(objectIndex, era, find) * bonus
			end
		end
	end
	return total * Rules.multiplier(save, friends)
end

-- Accredita il tempo passato dall'ultima chiamata. Chiamala prima di ogni modifica al salvataggio.
function Rules.settle(save: Save, now: number, friends: number)
	save.cash += math.max(0, now - save.lastSeen) * Rules.income(save, friends)
	save.lastSeen = now
end

-- Al rientro: paga il tempo da spento e restituisce quanto.
function Rules.settleOffline(save: Save, now: number): number
	local earned = 0
	if save.lastSeen > 0 then
		local offline = Config.offline
		earned =
			EconomyMath.offlineIncome(now - save.lastSeen, Rules.income(save, 0), offline.maxHours, offline.efficiency)
	end
	save.cash += earned
	save.lastSeen = now
	return earned
end

local function spend(save: Save, price: number): boolean
	if save.cash < price then
		return false
	end
	save.cash -= price
	return true
end

function Rules.buyReach(save: Save): boolean
	local cost = Rules.reachCost(save.reach)
	if not cost or not spend(save, cost) then
		return false
	end
	save.reach += 1
	return true
end

function Rules.buyObject(save: Save, objectId: unknown): boolean
	local object = Rules.objectById(objectId)
	if not object or save.objects[object.id] or not spend(save, object.price) then
		return false
	end
	save.objects[object.id] = true
	return true
end

-- Se è un giorno nuovo: missioni da capo e lanci d'oro in regalo.
function Rules.startDay(save: Save, now: number): boolean
	local today = now // 86400
	if save.daily.day == today then
		return false
	end
	save.daily = { day = today, counts = {} }
	save.golden += Config.daily.gift
	return true
end

-- Un codice regalo scritto a mano: maiuscole e spazi non contano. Vale una volta sola per giocatore, per sempre.
-- Restituisce i lanci d'oro, o perché no.
function Rules.redeem(save: Save, text: string, codes: { [string]: number }): (number?, string)
	local code = string.upper((string.gsub(text, "%s", "")))
	local reward = codes[code]
	if not reward then
		return nil, "This code doesn't work"
	elseif save.codes[code] then
		return nil, "You already used this code"
	end
	save.codes[code] = true
	save.golden += reward
	return reward, `+{reward} GOLDEN THROWS!`
end

-- Le missioni di un giorno: a rotazione.
function Rules.missions(day: number): { Config.Mission }
	local list = {}
	for index = 0, Config.daily.missions - 1 do
		table.insert(list, Config.missions[(day + index) % #Config.missions + 1])
	end
	return list
end

-- Conta un lancio nelle missioni di oggi, paga e restituisce quelle appena finite.
function Rules.advance(save: Save, streak: number, size: number, mark: number): { Config.Mission }
	local hits: { [string]: number } = {
		throws = 1,
		perfect = if streak > 0 then 1 else 0,
		big = if size > 1 then 1 else 0,
		marks = if mark > 1 then 1 else 0,
	}
	local finished = {}
	for _, mission in Rules.missions(save.daily.day) do
		local before = save.daily.counts[mission.id] or 0
		local after = if mission.id == "streak" then math.max(before, streak) else before + hits[mission.id]
		save.daily.counts[mission.id] = math.min(after, mission.goal)
		if before < mission.goal and after >= mission.goal then
			save.golden += Config.daily.reward
			table.insert(finished, mission)
		end
	end
	return finished
end

-- Quante scoperte servono per la prossima rinascita.
function Rules.rebirthFinds(rebirths: number): number
	local rebirth = Config.rebirth
	return math.min(rebirth.firstFinds + rebirth.moreFinds * rebirths, #Config.objects * #Config.eras)
end

function Rules.rebirth(save: Save): boolean
	if Rules.discoveries(save) < Rules.rebirthFinds(save.rebirths) then
		return false
	end
	save.rebirths += 1
	save.cash, save.reach = 0, 0
	save.objects, save.finds = { lotus = true }, {}
	return true
end

-- Si riceve solo ciò che si potrebbe già lanciare: niente regali che saltano il gioco.
function Rules.canReceive(save: Save, key: string): boolean
	local objectIndex, era = Rules.parse(key)
	if not objectIndex or not era then
		return false
	end
	return save.objects[Config.objects[objectIndex].id] == true and era - 1 < Rules.reach(save.reach)
end

local function canGive(giver: Save, receiver: Save, offer: { string }): boolean
	local seen: { [string]: boolean } = {}
	for _, key in offer do
		if seen[key] or not giver.finds[key] or not Rules.canReceive(receiver, key) then
			return false
		end
		seen[key] = true
	end
	return #offer >= 1 and #offer <= Config.trade.maxItems
end

-- Lo scambio ha due tempi. Qui si controllano entrambi i lati e si scrive l'intenzione nei due salvataggi,
-- senza spostare nulla: finché `pending` c'è, i reperti non vanno toccati.
function Rules.prepareTrade(id: string, at: number, a: Side, b: Side): boolean
	if a.save == b.save or a.save.pending or b.save.pending then
		return false
	end
	if not canGive(a.save, b.save, a.offer) or not canGive(b.save, a.save, b.offer) then
		return false
	end
	local function intent(me: Side, other: Side): Pending
		local get: { [string]: Find } = {}
		for _, key in other.offer do
			get[key] = table.clone(other.save.finds[key])
		end
		return { id = id, at = at, with = other.userId, give = table.clone(me.offer), get = get }
	end
	a.save.pending, b.save.pending = intent(a, b), intent(b, a)
	return true
end

-- Chiude lo scambio in un solo salvataggio, senza bisogno dell'altro. Ripeterlo non fa nulla.
-- Il reperto passa intero, con taglia, segno e copie; se chi riceve lo ha già, si uniscono.
function Rules.finishTrade(save: Save, done: boolean)
	local pending = save.pending
	save.pending = nil
	if not pending or not done then
		return
	end
	local gave: { [string]: Find } = {}
	for _, key in pending.give do
		gave[key] = save.finds[key]
		save.finds[key] = nil
	end
	for key, find in pending.get do
		Rules.record(save, key, find.size, find.mark, find.copies)
	end
	table.insert(save.history, 1, { at = pending.at, with = pending.with, gave = gave, got = pending.get })
	save.history[Config.trade.historySize + 1] = nil
end

-- Quanto tempo fa, in breve.
function Rules.ago(seconds: number): string
	for _, unit in { { 86400, "d" }, { 3600, "h" }, { 60, "m" } } :: { { any } } do
		if seconds >= unit[1] then
			return `{seconds // unit[1]}{unit[2]} ago`
		end
	end
	return "just now"
end

return Rules
