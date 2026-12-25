--!strict
-- Regole pure del gioco: mira, sorteggio, guadagni, acquisti. Nessun servizio Roblox.

local Config = require("./Config")
local EconomyMath = require("./EconomyMath")

export type Find = { size: number, mark: number, copies: number }
-- Uno scambio accettato ma non ancora chiuso: decide il registro del server.
export type Pending = { id: string, at: number, with: number, give: { string }, get: { [string]: Find } }
export type PastTrade = { at: number, with: number, gave: { [string]: Find }, got: { [string]: Find } }
-- Un reperto nella capsula del tempo, sepolto all'istante `at`.
export type Buried = { key: string, at: number, size: number, mark: number, copies: number }
-- Il desiderio di un visitatore: un lancio che cade nell'epoca `value`, dell'oggetto `value`, di segno o taglia almeno `value`, o PERFECT.
export type Wish = { kind: string, value: number }
export type Settings = { music: number, effects: number, light: boolean, trades: boolean }
export type Save = {
	settings: Settings,
	title: string,
	style: { [string]: string }, -- lo stile scelto per ogni tipo di Config.styleKinds
	claimed: { [string]: boolean },
	seen: { [string]: boolean },
	bestKey: string,
	lifetime: { [string]: number },
	cash: number,
	lastSeen: number,
	nextVisit: number, -- da quando può arrivare il prossimo visitatore: uscire e rientrare non lo affretta
	reach: number,
	leap: number, -- la gittata verso il futuro
	forward: boolean, -- si lancia dal Portale del Futuro
	timeline: string, -- le epoche che c'erano al momento del salvataggio, nell'ordine
	objects: { [string]: boolean },
	finds: { [string]: Find },
	rebirths: number,
	pal: string, -- il compagno che segue, o ""
	pals: { [string]: number }, -- passi fatti da ogni compagno
	shards: { [string]: number }, -- schegge trovate in ogni epoca: un bit ciascuna
	tree: { [string]: number }, -- livelli dei rami dell'Albero del Tempo
	golden: number, -- lanci d'oro da usare
	streak: number, -- PERFECT di fila
	best: number, -- la cosa più rara mai trovata: 1 su `best`
	daily: { day: number, counts: { [string]: number } },
	codes: { [string]: boolean }, -- codici regalo già usati
	board: boolean, -- la classifica globale è in vista
	pending: Pending?,
	capsule: Buried?,
	history: { PastTrade }, -- gli ultimi scambi, dal più recente
}
export type Side = { userId: number, save: Save, offer: { string } }
-- `open`: nella rivelazione, quando compare il reperto
export type Show = {
	flight: number,
	tunnel: number,
	breach: number,
	open: number,
	reveal: number,
	landAt: number,
	total: number,
}
export type Aim = { era: number, years: number, perfect: boolean }

local Rules = {}

function Rules.newSave(): Save
	return {
		settings = { music = 100, effects = 100, light = false, trades = true },
		title = "auto",
		style = { portal = "classic", trail = "auto", party = "confetti" },
		claimed = {},
		seen = {},
		bestKey = "",
		lifetime = {
			throws = 0,
			perfect = 0,
			run = 0,
			streak = 0,
			orbs = 0,
			discoveries = 0,
			ages = 0,
			fused = 0,
			capsules = 0,
			visitors = 0,
			cracks = 0,
			shards = 0,
			trades = 0,
			cash = 0,
			income = 0,
		},
		cash = 0,
		lastSeen = 0,
		nextVisit = 0,
		reach = 0,
		leap = 0,
		forward = false,
		timeline = "",
		objects = { lotus = true },
		finds = {},
		rebirths = 0,
		pal = "",
		pals = {},
		shards = {},
		tree = {},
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

local function volume(value: unknown): number?
	if type(value) == "number" and value >= 0 and value <= 100 and value % 10 == 0 then
		return value
	end
	return nil
end

function Rules.settings(music: unknown, effects: unknown, light: unknown, trades: unknown): Settings?
	local song, clips = volume(music), volume(effects)
	if not song or not clips or type(light) ~= "boolean" or type(trades) ~= "boolean" then
		return nil
	end
	return { music = song, effects = clips, light = light, trades = trades }
end

function Rules.progress(save: Save, item: Config.Achievement): number
	local stat = item.stat
	if stat == "best" then
		return math.round(save.best)
	end
	if stat == "rebirths" then
		return save.rebirths
	end
	return math.floor(save.lifetime[stat] or 0)
end

function Rules.claim(save: Save, id: unknown): boolean
	if type(id) ~= "string" or #id > 40 or save.claimed[id] then
		return false
	end
	local item = Config.byId[id]
	if not item or Rules.progress(save, item) < item.goal then
		return false
	end
	save.claimed[id] = true
	save.golden += Config.achievementReward
	return true
end

function Rules.ownsTitle(save: Save, id: unknown): boolean
	if type(id) ~= "string" or #id > 40 then
		return false
	end
	if id == "auto" then
		return true
	end
	for _, title in Config.titles do
		if title.id == id then
			return save.best >= title.from
		end
	end
	local item = Config.byId[id]
	return item ~= nil and item.title ~= nil and save.claimed[id] == true
end

function Rules.style(kind: string, id: unknown): Config.Style?
	for _, item in Config.styles[kind] or {} do
		if item.id == id then
			return item
		end
	end
	return nil
end

-- Gli stili si aprono appena raggiunto il traguardo, anche prima di ritirarne il premio.
function Rules.styleOpen(save: Save, item: Config.Style): boolean
	local need = if item.need then Config.byId[item.need] else nil
	return need == nil or Rules.progress(save, need) >= need.goal
end

function Rules.wear(save: Save, kind: unknown, id: unknown): boolean
	local item = if type(kind) == "string" then Rules.style(kind, id) else nil
	if not item or not Rules.styleOpen(save, item) then
		return false
	end
	save.style[kind :: string] = item.id
	return true
end

local function discover(save: Save, key: string)
	if save.seen[key] then
		return
	end
	local _, era = Rules.parse(key)
	if not era then
		return
	end
	save.seen[key] = true
	save.lifetime.discoveries += 1
	for _, object in Config.objects do
		if not save.seen[Rules.key(object.id, Config.eras[era].id)] then
			return
		end
	end
	save.lifetime.ages += 1
end

local function repairRecords(save: Save)
	local defaults = Rules.newSave()
	local settings = save.settings
	save.settings = defaults.settings
	if type(settings) == "table" then
		save.settings.music = volume(settings.music) or defaults.settings.music
		save.settings.effects = volume(settings.effects) or defaults.settings.effects
		save.settings.light = settings.light == true
		save.settings.trades = settings.trades ~= false
	end
	local stats = defaults.lifetime
	if type(save.lifetime) == "table" then
		for key in stats do
			stats[key] = EconomyMath.sanitizeAmount(save.lifetime[key])
		end
		for _, mark in Config.marks do
			stats[mark.id] = EconomyMath.sanitizeLevel(save.lifetime[mark.id], 1)
		end
	end
	stats.run = math.max(stats.run, save.streak)
	stats.streak = math.max(stats.streak, stats.run, save.daily.counts.streak or 0)
	stats.perfect = math.max(stats.perfect, stats.streak, save.daily.counts.perfect or 0)
	stats.throws = math.max(stats.throws, stats.perfect, save.daily.counts.throws or 0, if save.best > 0 then 1 else 0)
	stats.cash = math.max(stats.cash, save.cash)
	stats.income = math.max(stats.income, Rules.income(save, 0))
	stats.trades = math.max(stats.trades, #save.history)
	stats.ages, stats.discoveries, stats.shards = 0, 0, 0
	for era in Config.eras do
		stats.shards += Rules.shards(save, era)
	end
	save.lifetime = stats
	local seen = save.seen
	save.seen = {}
	for _, object in Config.objects do
		for _, era in Config.eras do
			local key = Rules.key(object.id, era.id)
			if type(seen) == "table" and seen[key] == true then
				discover(save, key)
			end
		end
	end
	local function remember(key: string, mark: number)
		discover(save, key)
		stats[Config.marks[mark].id] = 1
	end
	for key, find in save.finds do
		remember(key, find.mark)
	end
	if save.capsule then
		remember(save.capsule.key, save.capsule.mark)
	end
	for _, trade in save.history do
		for key, find in trade.gave do
			remember(key, find.mark)
		end
		for key, find in trade.got do
			remember(key, find.mark)
		end
	end
	if not Rules.parse(save.bestKey) then
		save.bestKey = ""
	end
	local claimed = save.claimed
	save.claimed = {}
	for _, item in Config.achievements do
		if type(claimed) == "table" and claimed[item.id] == true then
			save.claimed[item.id] = true
		end
	end
	if not Rules.ownsTitle(save, save.title) then
		save.title = "auto"
	end
	local style = save.style
	save.style = defaults.style
	if type(style) == "table" then
		for _, kind in Config.styleKinds do
			Rules.wear(save, kind, style[kind])
		end
	end
end

-- Quando nasce un'epoca in mezzo alle altre, chi arrivava più in là deve arrivarci ancora: la gittata si allunga di altrettanto.
local FIRST_TIMELINE = "grandpa,pirate,castle,pharaoh,ice,dino,lava,space" -- prima che il salvataggio lo scrivesse
local function repairReach(save: Save)
	local names: { string } = {}
	for index, era in Config.eras do
		names[index] = era.id
	end
	local old = string.split(if save.timeline == "" then FIRST_TIMELINE else tostring(save.timeline), ",")
	local level = EconomyMath.sanitizeLevel(save.reach, Config.reach.maxLevel)
	local farthest = math.min(math.ceil(Config.reach.start + Config.reach.step * level - 1e-9), #old)
	local now = table.find(names, old[farthest])
	if now then
		level += math.round((now - farthest) / Config.reach.step)
	end
	save.reach = EconomyMath.sanitizeLevel(level, Config.reach.maxLevel)
	save.timeline = table.concat(names, ",")
end

-- Ripara un salvataggio caricato, senza mai dare errore. Toglie ciò che non esiste più.
function Rules.repair(save: Save)
	save.cash = EconomyMath.sanitizeAmount(save.cash)
	save.lastSeen = EconomyMath.sanitizeAmount(save.lastSeen)
	save.nextVisit = EconomyMath.sanitizeAmount(save.nextVisit)
	repairReach(save)
	save.rebirths = EconomyMath.sanitizeAmount(save.rebirths)
	save.leap = if Rules.canLeap(save) then EconomyMath.sanitizeLevel(save.leap, Config.leap.maxLevel) else 0
	save.forward = save.forward == true and save.leap >= 1
	local tree = save.tree
	save.tree = {}
	for _, branch in Config.tree do -- mai più semi di quante sono le rinascite
		local level = if type(tree) == "table" then EconomyMath.sanitizeLevel(tree[branch.id], Config.treeLevels) else 0
		save.tree[branch.id] = math.min(level, Rules.seeds(save))
	end
	local shards = save.shards
	save.shards = {}
	for _, era in Config.eras do
		local bits = if type(shards) == "table" then EconomyMath.sanitizeLevel(shards[era.id], 31) else 0
		save.shards[era.id] = if bits > 0 then bits else nil
	end
	local pals = save.pals
	save.pals = {}
	for _, pal in Config.pals do
		local steps = if type(pals) == "table" then EconomyMath.sanitizeAmount(pals[pal.id]) else 0
		save.pals[pal.id] = if steps > 0 and Rules.hasPal(save, pal) then steps else nil
	end
	local worn = Rules.pal(save.pal)
	save.pal = if worn and Rules.hasPal(save, worn) then worn.id else ""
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
	local buried = save.capsule
	save.capsule = nil
	if type(buried) == "table" and Rules.parse(buried.key) then
		local find = repairFinds({ [buried.key] = buried :: any })[buried.key]
		save.capsule = {
			key = buried.key,
			at = EconomyMath.sanitizeAmount(buried.at),
			size = find.size,
			mark = find.mark,
			copies = find.copies,
		}
	end
	for _, past in save.history do
		past.gave, past.got = repairFinds(past.gave), repairFinds(past.got)
	end
	repairRecords(save)
end

-- I semi ancora da piantare: uno per rinascita.
function Rules.seeds(save: Save): number
	local used = 0
	for _, level in save.tree do
		used += level
	end
	return math.max(0, save.rebirths - used)
end

-- Quanto dà un ramo in tutto, ai livelli che ha.
function Rules.branch(save: Save, id: string): number
	for _, branch in Config.tree do
		if branch.id == id then
			return branch.step * (save.tree[id] or 0)
		end
	end
	error(`ramo sconosciuto: {id}`)
end

function Rules.grow(save: Save, id: unknown): boolean
	for _, branch in Config.tree do
		local level = save.tree[branch.id] or 0
		if branch.id == id and level < Config.treeLevels and Rules.seeds(save) >= 1 then
			save.tree[branch.id] = level + 1
			return true
		end
	end
	return false
end

-- I due Portali hanno le stesse regole: `ahead` è vero per quello del futuro, che ha la sua gittata e le sue epoche.
-- Quante epoche vengono prima della prima di questo Portale.
function Rules.before(ahead: boolean?): number
	return if ahead then Config.past else 0
end

function Rules.isAhead(era: number): boolean
	return era > Config.past
end

-- Quanto è lungo il viaggio, in epoche: verso il futuro ognuna vale doppio.
function Rules.far(era: number): number
	return if Rules.isAhead(era) then (era - Config.past) * 2 else era
end

-- Da che parte del presente sta un'epoca, a parole.
function Rules.side(era: number): string
	return if Rules.isAhead(era) then "AHEAD" else "AGO"
end

function Rules.level(save: Save): number
	return if save.forward then save.leap else save.reach
end

function Rules.canLeap(save: Save): boolean
	return save.rebirths >= Config.leap.rebirths
end

-- Passa da un Portale all'altro. Quello del futuro si apre comprando il suo primo livello.
function Rules.face(save: Save, forward: unknown): boolean
	if type(forward) ~= "boolean" or forward and not (Rules.canLeap(save) and save.leap >= 1) then
		return false
	end
	save.forward = forward
	return true
end

-- Si può già lanciare in quest'epoca?
function Rules.reached(save: Save, era: number): boolean
	if Rules.isAhead(era) then
		return Rules.canLeap(save) and save.leap >= 1 and era - Config.past - 1 < Rules.reach(save.leap, true)
	end
	return era - 1 < Rules.reach(save.reach)
end

-- Quante epoche copre la barra a questo livello di gittata.
function Rules.reach(level: number, ahead: boolean?): number
	if ahead then
		return math.min(Config.leap.start + Config.leap.step * level, #Config.eras - Config.past)
	end
	return math.min(Config.reach.start + Config.reach.step * level, Config.past)
end

function Rules.reachCost(level: number, ahead: boolean?): number?
	if ahead then
		return if level >= Config.leap.maxLevel
			then nil
			else math.floor(Config.leap.baseCost * Config.leap.costGrowth ^ level)
	end
	if level >= Config.reach.maxLevel then
		return nil
	end
	local early = math.min(level, Config.reach.lateFrom)
	return math.floor(
		Config.reach.baseCost * Config.reach.costGrowth ^ early * Config.reach.lateGrowth ^ (level - early)
	)
end

-- Quanti livelli di gittata mancano per vedere un'epoca nuova.
function Rules.toNextAge(level: number, ahead: boolean?): number?
	local shown = math.ceil(Rules.reach(level, ahead) - 1e-9)
	for more = 1, (if ahead then Config.leap.maxLevel else Config.reach.maxLevel) - level do
		if math.ceil(Rules.reach(level + more, ahead) - 1e-9) > shown then
			return more
		end
	end
	return nil
end

-- Dove cade un lancio fermato alla frazione `fraction` (0-1) della barra.
function Rules.aim(level: number, fraction: number, ahead: boolean?): Aim
	local reach = Rules.reach(level, ahead)
	local units = math.clamp(fraction, 0, 1) * reach
	local era = math.min(math.floor(units) + 1, math.ceil(reach - 1e-9))
	local within = units - (era - 1)
	local visible = math.min(1, reach - (era - 1)) -- l'ultima epoca può essere raggiunta solo in parte
	era += Rules.before(ahead)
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
	local scenes = Config.revealsByMark[mark]
	return scenes[((objectIndex or 0) + (era or 0)) % #scenes + 1]
end

-- I tempi dello spettacolo di un lancio, uguali per server e client. `full` per scoperte e rarità.
function Rules.show(era: number, full: boolean, reveal: string?): Show
	local reveals: { [string]: { open: number, hold: number } } = Config.reveals :: any
	local scene = reveals[reveal or if full then "sand" else "copy"]
	local timing = if full then Config.show.new else Config.show.copy
	local tunnel = timing.tunnel + timing.perEra * math.min(Rules.far(era), Config.show.longest)
	local landAt = Config.show.windup + timing.flight + tunnel + timing.breach + scene.open + scene.hold
	return {
		flight = timing.flight,
		tunnel = tunnel,
		breach = timing.breach,
		open = scene.open,
		reveal = scene.open + scene.hold,
		landAt = landAt,
		total = landAt + timing.land,
	}
end

-- Quando compare ogni sfera del tempo, in secondi dall'inizio del viaggio: una per epoca attraversata, due verso il futuro.
function Rules.orbs(era: number, tunnel: number): { number }
	local times, count = {}, Rules.far(era)
	for index = 1, count do
		times[index] = tunnel * Config.orb.before * (index - 0.75) / count
	end
	return times
end

-- Quanto le sfere prese moltiplicano la fortuna del lancio.
function Rules.orbLuck(caught: number): number
	return 1 + Config.orb.luck * caught
end

-- L'epoca fortunata cambia ogni giorno (UTC) ed è uguale per tutti.
function Rules.hotEra(unixTime: number): number
	return math.floor(unixTime / 86400) % Config.past + 1
end

-- L'evento in corso o il prossimo, se è attivo, e i secondi che mancano alla fine o all'inizio.
function Rules.eventAt(unixTime: number): (Config.Event, boolean, number)
	local timing = Config.eventTiming
	local event = Config.events[math.floor(unixTime / timing.every) % #Config.events + 1]
	local untilEnd = timing.every - unixTime % timing.every
	local active = untilEnd <= timing.seconds
	return event, active, if active then untilEnd else untilEnd - timing.seconds
end

-- Quanto è notte, da 0 a 1, e se sta calando (non se sta tornando giorno).
function Rules.night(unixTime: number): (number, boolean)
	local night = Config.night
	local since = unixTime % Config.eventTiming.every - night.from
	local left = night.seconds - since
	return math.clamp(math.min(since, left) / night.dusk, 0, 1), since < left
end

-- Quanto è chiusa la crepa, da 0 a 1. Chi entra a metà non la allarga, chi esce la restringe.
function Rules.crackShare(points: number, started: number, here: number): number
	return math.min(1, points / (Config.crack.perPlayer * math.max(1, math.min(started, here))))
end

-- Il premio di chi ha aiutato a chiudere la crepa. Restituisce i soldi. Da chiamare dopo `settle`.
function Rules.crackReward(save: Save, friends: number): number
	local cash = math.floor(Rules.income(save, friends) * Config.crack.seconds)
	Rules.earn(save, cash)
	save.golden += Config.crack.golden
	save.lifetime.cracks += 1
	return cash
end

-- Un'epoca si può visitare quando nel museo c'è almeno un suo reperto.
function Rules.landOpen(save: Save, era: number): boolean
	return Rules.eraFinds(save, era) > 0
end

function Rules.hasShard(save: Save, era: number, index: number): boolean
	return bit32.btest(save.shards[Config.eras[era].id] or 0, bit32.lshift(1, index - 1))
end

function Rules.shards(save: Save, era: number): number
	local count = 0
	for index = 1, 5 do
		count += if Rules.hasShard(save, era, index) then 1 else 0
	end
	return count
end

-- Raccoglie la scheggia `index`, già controllata da Lands.shard. Restituisce i soldi, o nil. Da chiamare dopo `settle`.
function Rules.takeShard(save: Save, era: number, index: number, friends: number): number?
	if not Rules.landOpen(save, era) or Rules.hasShard(save, era, index) then
		return nil
	end
	local id = Config.eras[era].id
	save.shards[id] = bit32.bor(save.shards[id] or 0, bit32.lshift(1, index - 1))
	save.lifetime.shards += 1
	local cash = math.floor(Rules.income(save, friends) * Config.shard.seconds)
	Rules.earn(save, cash)
	if Rules.shards(save, era) == 5 then
		save.golden += Config.shard.golden
		for _, pal in Config.pals do
			if pal.era == id and save.pal == "" then
				save.pal = pal.id -- il primo compagno segue subito
			end
		end
	end
	return cash
end

function Rules.pal(id: unknown): Config.Pal?
	for _, pal in Config.pals do
		if pal.id == id then
			return pal
		end
	end
	return nil
end

-- Un compagno arriva con tutte le schegge della sua epoca, e resta per sempre.
function Rules.hasPal(save: Save, pal: Config.Pal): boolean
	return save.shards[pal.era] == 31
end

-- A che livello è chi ha fatto `steps` passi, e quanto manca al prossimo (da 0 a 1).
function Rules.palLevel(steps: number): (number, number)
	local level = 1
	while level < Config.palLevels and steps >= Config.palGrowth * level do
		steps -= Config.palGrowth * level
		level += 1
	end
	return level, if level == Config.palLevels then 1 else steps / (Config.palGrowth * level)
end

function Rules.palWorth(pal: Config.Pal, level: number): number
	return pal.base + pal.step * (level - 1)
end

-- Il bonus del compagno che segue, se è di questo tipo.
function Rules.palBonus(save: Save, kind: "cash" | "luck" | "gift"): number
	local pal = Rules.pal(save.pal)
	return if pal and pal.kind == kind then Rules.palWorth(pal, (Rules.palLevel(save.pals[pal.id] or 0))) else 0
end

-- Sceglie chi segue, o nessuno con "".
function Rules.call(save: Save, id: unknown): boolean
	local pal = Rules.pal(id)
	if id ~= "" and not (pal and Rules.hasPal(save, pal)) then
		return false
	end
	save.pal = if pal then pal.id else ""
	return true
end

-- Dopo un lancio il compagno fa un passo, due con un PERFECT. Vero se è salito di livello.
function Rules.stepPal(save: Save, perfect: boolean): boolean
	local pal = Rules.pal(save.pal)
	if not pal then
		return false
	end
	local before = save.pals[pal.id] or 0
	save.pals[pal.id] = before + (if perfect then 2 else 1)
	return Rules.palLevel(save.pals[pal.id]) > Rules.palLevel(before)
end

-- Dove si trova il cursore, da 0 a 1. Dipende solo da ora e gittata, così server e client vedono lo stesso.
function Rules.cursor(unixTime: number, level: number, ahead: boolean?): number
	local event, active = Rules.eventAt(unixTime)
	local sweep = Config.sweepSeconds
		* (if active then event.sweep else 1)
		* math.max(1, Rules.reach(level, ahead) / Config.sweepEras)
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
	return Rules.luck(streak, hot, if active then event.luck else 1, golden)
		* (1 + Rules.branch(save, "luck"))
		* (1 + Rules.palBonus(save, "luck")),
		streak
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
	discover(save, key)
	save.lifetime[Config.marks[mark].id] = 1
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
		* (1 + Rules.palBonus(save, "cash"))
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

-- Il bollino arriva anche se il museo guadagna senza altri comandi.
function Rules.trackIncome(save: Save, income: number): number?
	local stats = save.lifetime
	stats.income = math.max(stats.income, income)
	if income > 0 then
		for _, item in Config.achievements do
			if item.stat == "cash" and stats.cash < item.goal then
				return save.lastSeen + math.ceil((item.goal - stats.cash) / income)
			end
		end
	end
	return nil
end

function Rules.earn(save: Save, amount: number)
	save.cash += amount
	save.lifetime.cash += amount
end

function Rules.recordBest(save: Save, key: string, rarity: number)
	if rarity > save.best or rarity == save.best and save.bestKey == "" then
		save.best, save.bestKey = rarity, key
	end
end

-- Accredita il tempo passato dall'ultima chiamata. Chiamala prima di ogni modifica al salvataggio.
function Rules.settle(save: Save, now: number, friends: number)
	Rules.earn(save, math.max(0, now - save.lastSeen) * Rules.income(save, friends))
	save.lastSeen = now
end

-- Al rientro: paga il tempo da spento e restituisce quanto.
function Rules.settleOffline(save: Save, now: number): number
	local earned = 0
	if save.lastSeen > 0 then
		local offline, roots = Config.offline, Rules.branch(save, "roots")
		earned = EconomyMath.offlineIncome(
			now - save.lastSeen,
			Rules.income(save, 0),
			offline.maxHours + offline.rootHours * roots,
			offline.efficiency + offline.rootEfficiency * roots
		)
	end
	Rules.earn(save, earned)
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

function Rules.buyReach(save: Save, ahead: unknown): boolean
	if ahead == true then
		local cost = Rules.reachCost(save.leap, true)
		if not Rules.canLeap(save) or not cost or not spend(save, cost) then
			return false
		end
		save.leap += 1
		return true
	end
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

function Rules.dailyGift(save: Save): number
	return Config.daily.gift + Rules.branch(save, "fruit")
end

-- Se è un giorno nuovo: missioni da capo e lanci d'oro in regalo.
function Rules.startDay(save: Save, now: number): boolean
	local today = now // 86400
	if save.daily.day == today then
		return false
	end
	save.daily = { day = today, counts = {} }
	save.golden += Rules.dailyGift(save)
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
	local stats = save.lifetime
	stats.throws += 1
	stats.run = if streak > 0 then stats.run + 1 else 0
	stats.streak = math.max(stats.streak, stats.run)
	stats.perfect += if streak > 0 then 1 else 0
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
	save.cash, save.reach = 0, Rules.branch(save, "sprout")
	save.leap, save.forward = 0, false
	save.objects, save.finds = { lotus = true }, {}
	return true
end

-- Si riceve solo ciò che si potrebbe già lanciare: niente regali che saltano il gioco.
function Rules.canReceive(save: Save, key: string): boolean
	local objectIndex, era = Rules.parse(key)
	if not objectIndex or not era then
		return false
	end
	return save.objects[Config.objects[objectIndex].id] == true and Rules.reached(save, era)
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

-- Fonde le copie di un reperto: ne resta almeno una, di un segno più raro. Vero se è riuscito.
-- `seen` è il segno che il giocatore aveva davanti: un doppio tocco non fonde due volte.
function Rules.fuse(save: Save, key: unknown, seen: unknown?): boolean
	local find = if type(key) == "string" then save.finds[key] else nil
	local cost = find and Config.fuse[find.mark]
	if not find or not cost or find.copies <= cost or save.pending or seen ~= nil and seen ~= find.mark then
		return false
	end
	save.lifetime.fused += cost
	save.lifetime[Config.marks[find.mark + 1].id] = 1
	find.copies -= cost
	find.mark += 1
	return true
end

-- Seppellisce un reperto: esce dal museo, con tutte le sue copie, finché non si scava.
function Rules.bury(save: Save, key: unknown, now: number): boolean
	local find = if type(key) == "string" then save.finds[key] else nil
	if not find or find.mark >= Config.capsule.top or save.capsule or save.pending then
		return false
	end
	save.finds[key :: string] = nil
	save.capsule = { key = key :: string, at = now, size = find.size, mark = find.mark, copies = find.copies }
	return true
end

-- I secondi che mancano perché la capsula sia pronta: 0 se lo è.
function Rules.capsuleLeft(buried: Buried, now: number): number
	return math.clamp(buried.at + Config.capsule.seconds - now, 0, Config.capsule.seconds)
end

-- Scava: il reperto torna nel museo invecchiato davvero. Come per gli scambi, solo se lo si potrebbe già lanciare
-- (la capsula resta sepolta anche dopo una rinascita). Restituisce la sua chiave.
function Rules.digUp(save: Save, now: number): string?
	local buried = save.capsule
	if not buried or save.pending or Rules.capsuleLeft(buried, now) > 0 or not Rules.canReceive(save, buried.key) then
		return nil
	end
	save.capsule = nil
	save.lifetime.capsules += 1
	Rules.record(save, buried.key, buried.size, buried.mark + 1, buried.copies)
	return buried.key
end

-- Cosa vuole vedere un visitatore: sempre qualcosa che si può ottenere adesso. `which` e `what` vanno da 0 a 1.
function Rules.wish(save: Save, which: number, what: number): Wish
	local owned = {}
	for index, object in Config.objects do
		if save.objects[object.id] then
			table.insert(owned, index)
		end
	end
	local eras = math.ceil(Rules.reach(save.reach) - 1e-9)
	local wishes: { Wish } = {
		{ kind = "era", value = math.min(math.floor(what * eras) + 1, eras) },
		{ kind = "object", value = owned[math.min(math.floor(what * #owned) + 1, #owned)] },
		{ kind = "era", value = eras },
		{ kind = "mark", value = 2 },
		{ kind = "size", value = 2 },
		{ kind = "perfect", value = 1 },
	}
	return wishes[math.min(math.floor(which * #wishes) + 1, #wishes)]
end

function Rules.granted(wish: Wish, key: string, size: number, mark: number, perfect: boolean): boolean
	local objectIndex, era = Rules.parse(key)
	local got: { [string]: number? } =
		{ object = objectIndex, era = era, size = size, mark = mark, perfect = if perfect then 1 else 0 }
	local value = got[wish.kind]
	return value ~= nil and (value == wish.value or (wish.kind == "size" or wish.kind == "mark") and value > wish.value)
end

function Rules.wishText(wish: Wish): string
	if wish.kind == "era" then
		return `Something from the {Config.eras[wish.value].name}!`
	elseif wish.kind == "object" then
		return `I love a {Config.objects[wish.value].name}!`
	elseif wish.kind == "size" then
		return `Something {string.upper(Config.sizes[wish.value].id)} or larger!`
	elseif wish.kind == "mark" then
		return `Something {string.upper(Config.marks[wish.value].id)} or rarer!`
	end
	return "Show me a PERFECT throw!"
end

-- Un visitatore passa dal server ai client come attributo del museo, in una riga sola.
-- `state`: "walk" gira per il museo, "happy" ha avuto ciò che voleva, "bye" se ne va. `paid` è quanto ha lasciato.
export type Visit = { era: number, from: number, till: number, wish: Wish, state: string, paid: number }

function Rules.writeVisit(visit: Visit): string
	return table.concat(
		{ visit.era, visit.from, visit.till, visit.wish.kind, visit.wish.value, visit.state, visit.paid } :: { any },
		"|"
	)
end

function Rules.readVisit(line: unknown): Visit?
	if type(line) ~= "string" then
		return nil
	end
	local part = string.split(line, "|")
	return {
		era = tonumber(part[1]) or 1,
		from = tonumber(part[2]) or 0,
		till = tonumber(part[3]) or 0,
		wish = { kind = part[4], value = tonumber(part[5]) or 1 },
		state = part[6],
		paid = tonumber(part[7]) or 0,
	}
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
	save.lifetime.trades += 1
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
