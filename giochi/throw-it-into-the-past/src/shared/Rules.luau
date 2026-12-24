--!strict
-- Regole pure del gioco: mira, sorteggio, guadagni, acquisti. Nessun servizio Roblox.

local Config = require("./Config")
local EconomyMath = require("./EconomyMath")

export type Find = { size: number, copies: number }
export type Save = {
	cash: number,
	lastSeen: number,
	reach: number,
	objects: { [string]: boolean },
	finds: { [string]: Find },
}
export type Aim = { era: number, years: number, perfect: boolean }

local Rules = {}

function Rules.newSave(): Save
	return { cash = 0, lastSeen = 0, reach = 0, objects = { seed = true }, finds = {} }
end

function Rules.key(objectId: string, eraId: string): string
	return `{objectId}_{eraId}`
end

function Rules.objectById(objectId: unknown): Config.Object?
	for _, object in Config.objects do
		if object.id == objectId then
			return object
		end
	end
	return nil
end

-- Ripara un salvataggio caricato, senza mai dare errore. Toglie ciò che non esiste più.
function Rules.repair(save: Save)
	save.cash = EconomyMath.sanitizeAmount(save.cash)
	save.lastSeen = EconomyMath.sanitizeAmount(save.lastSeen)
	save.reach = EconomyMath.sanitizeLevel(save.reach, Config.reach.maxLevel)
	local objects: { [string]: boolean } = { seed = true }
	local finds: { [string]: Find } = {}
	for _, object in Config.objects do
		if save.objects[object.id] == true then
			objects[object.id] = true
		end
		for _, era in Config.eras do
			local key = Rules.key(object.id, era.id)
			local find = save.finds[key]
			if type(find) == "table" then
				finds[key] = {
					size = math.max(1, EconomyMath.sanitizeLevel(find.size, #Config.sizes)),
					copies = math.max(1, EconomyMath.sanitizeAmount(find.copies)),
				}
			end
		end
	end
	save.objects = objects
	save.finds = finds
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

-- L'epoca fortunata cambia ogni giorno (UTC) ed è uguale per tutti.
function Rules.hotEra(unixTime: number): number
	return math.floor(unixTime / 86400) % #Config.eras + 1
end

-- La stessa lista serve al sorteggio e alle probabilità mostrate.
function Rules.sizeOutcomes(perfect: boolean, hot: boolean): { EconomyMath.WeightedOutcome }
	local luck = (if perfect then Config.perfectLuck else 1) * (if hot then Config.hotEraLuck else 1)
	local outcomes = {}
	for index, size in Config.sizes do
		table.insert(outcomes, { id = size.id, weight = if index == 1 then size.weight else size.weight * luck })
	end
	return outcomes
end

function Rules.rollSize(perfect: boolean, hot: boolean, unit: number): number
	local id = EconomyMath.pickWeighted(Rules.sizeOutcomes(perfect, hot), unit)
	for index, size in Config.sizes do
		if size.id == id then
			return index
		end
	end
	error("taglia sconosciuta")
end

-- Aggiunge un reperto al museo. Vero se è una scoperta nuova.
function Rules.record(save: Save, objectId: string, era: number, size: number): boolean
	local key = Rules.key(objectId, Config.eras[era].id)
	local find = save.finds[key]
	if not find then
		save.finds[key] = { size = size, copies = 1 }
		return true
	end
	find.size = math.max(find.size, size)
	find.copies += 1
	return false
end

function Rules.discoveries(save: Save): number
	local count = 0
	for _ in save.finds do
		count += 1
	end
	return count
end

-- Moltiplicatore di tutto il museo: scoperte e amici nel server.
function Rules.multiplier(save: Save, friends: number): number
	return (1 + Config.discoveryBonus * Rules.discoveries(save)) * (1 + Config.friendBonus * friends)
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

return Rules
