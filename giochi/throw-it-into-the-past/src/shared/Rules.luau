--!strict
-- Regole pure del gioco: mira, sorteggio, guadagni, acquisti. Nessun servizio Roblox.

local Config = require("./Config")
local EconomyMath = require("./EconomyMath")

export type Find = { size: number, copies: number }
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
	pending: Pending?,
	history: { PastTrade }, -- gli ultimi scambi, dal più recente
}
export type Side = { userId: number, save: Save, offer: { string } }
export type Show = { flight: number, tunnel: number, reveal: number, landAt: number, total: number }
export type Aim = { era: number, years: number, perfect: boolean }

local Rules = {}

function Rules.newSave(): Save
	return { cash = 0, lastSeen = 0, reach = 0, objects = { seed = true }, finds = {}, rebirths = 0, history = {} }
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

local function repairFinds(saved: { [string]: Find }): { [string]: Find }
	local finds: { [string]: Find } = {}
	for _, object in Config.objects do
		for _, era in Config.eras do
			local key = Rules.key(object.id, era.id)
			local find = saved[key]
			if type(find) == "table" then
				finds[key] = {
					size = math.max(1, EconomyMath.sanitizeLevel(find.size, #Config.sizes)),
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
	local objects: { [string]: boolean } = { seed = true }
	for _, object in Config.objects do
		if save.objects[object.id] == true then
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
	return EconomyMath.levelCost(Config.reach.baseCost, Config.reach.costGrowth, level)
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

-- I tempi dello spettacolo di un lancio, uguali per server e client.
function Rules.show(era: number, isNew: boolean): Show
	local timing = if isNew then Config.show.new else Config.show.copy
	local tunnel = timing.tunnel + timing.perEra * era
	local landAt = Config.show.windup + timing.flight + tunnel + timing.reveal
	return {
		flight = timing.flight,
		tunnel = tunnel,
		reveal = timing.reveal,
		landAt = landAt,
		total = landAt + timing.land,
	}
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

-- Dove si trova il cursore, da 0 a 1. Dipende solo dall'ora, così server e client vedono lo stesso.
function Rules.cursor(unixTime: number): number
	local event, active = Rules.eventAt(unixTime)
	local sweep = Config.sweepSeconds * (if active then event.sweep else 1)
	return 1 - math.abs(1 - (unixTime / sweep) % 2)
end

function Rules.luck(perfect: boolean, hot: boolean, event: number): number
	return (if perfect then Config.perfectLuck else 1) * (if hot then Config.hotEraLuck else 1) * event
end

-- La stessa lista serve al sorteggio e alle probabilità mostrate.
function Rules.sizeOutcomes(luck: number): { EconomyMath.WeightedOutcome }
	local outcomes = {}
	for index, size in Config.sizes do
		table.insert(outcomes, { id = size.id, weight = if index == 1 then size.weight else size.weight * luck })
	end
	return outcomes
end

function Rules.rollSize(luck: number, unit: number): number
	local id = EconomyMath.pickWeighted(Rules.sizeOutcomes(luck), unit)
	for index, size in Config.sizes do
		if size.id == id then
			return index
		end
	end
	error("taglia sconosciuta")
end

-- Aggiunge copie di un reperto al museo. Vero se è una scoperta nuova.
function Rules.record(save: Save, key: string, size: number, copies: number): boolean
	local find = save.finds[key]
	if not find then
		save.finds[key] = { size = size, copies = copies }
		return true
	end
	find.size = math.max(find.size, size)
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
		* (1 + Config.copyBonus * (find.copies - 1))
end

function Rules.income(save: Save, friends: number): number
	local total = 0
	for objectIndex, object in Config.objects do
		for era, info in Config.eras do
			local find = save.finds[Rules.key(object.id, info.id)]
			if find then
				total += Rules.findIncome(objectIndex, era, find)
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
	save.objects, save.finds = { seed = true }, {}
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
-- Il reperto passa intero, con taglia e copie; se chi riceve lo ha già, si uniscono.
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
		Rules.record(save, key, find.size, find.copies)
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
