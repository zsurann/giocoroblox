--!strict
-- Regole pure del gioco: mira, sorteggio, guadagni, acquisti. Nessun servizio Roblox.

local Config = require("./Config")
local EconomyMath = require("./EconomyMath")

export type Find = { size: number, mark: number, copies: number }
-- Uno scambio accettato ma non ancora chiuso: decide il registro del server.
-- `rise`: a scambio chiuso riemerge la creatura sepolta (vedi bringBack).
export type Pending =
	{ id: string, at: number, with: number, give: { string }, get: { [string]: Find }, rise: boolean? }
export type PastTrade = { at: number, with: number, gave: { [string]: Find }, got: { [string]: Find } }
-- Un reperto nella capsula del tempo, sepolto all'istante `at`.
export type Buried = { key: string, at: number, size: number, mark: number, copies: number }
-- Una spedizione. La creatura resta fra i reperti, solo non può stare nel recinto: qui c'è la sua copia di quando è partita, che
-- decide la fortuna. `trip` è il viaggio in Config.voyages.trips, `life` la rinascita in cui è partita.
export type Voyage = { key: string, size: number, mark: number, era: number, trip: number, at: number, life: number }
export type Chest = { cash: number, golden: number, finds: { Roll } }
-- Il desiderio di un visitatore: un lancio che cade nell'epoca `value`, dell'oggetto `value`, di segno o taglia almeno `value`, o PERFECT.
export type Wish = { kind: string, value: number }
export type Settings = { music: number, effects: number, light: boolean, trades: boolean }
-- Un oggetto uscito da un lancio: `units` sono i numeri del sorteggio.
export type Roll = {
	object: string,
	key: string,
	size: number,
	mark: number,
	rarity: number,
	isNew: boolean,
	units: { number },
}
-- I premi per chi gioca (Config.gifts). I giorni sono numeri UTC; `day`, `seconds` e `taken` (un bit per regalo) valgono solo oggi.
export type Presents = {
	day: number,
	seconds: number, -- giocati oggi
	taken: number,
	streak: number, -- l'ultimo premio del giorno ritirato, da 1 a 7; 0 nessuno
	claimedDay: number,
	spins: number, -- giri di ruota vinti o comprati, oltre a quello gratis
	wheelAt: number, -- quando si è usato l'ultimo gratis, in secondi unix
	chests: number, -- scrigni aperti
}
export type Save = {
	settings: Settings,
	title: string,
	style: { [string]: string }, -- lo stile scelto per ogni tipo di Config.styleKinds
	claimed: { [string]: boolean },
	seen: { [string]: boolean },
	versions: { [string]: number }, -- le finiture avute di ogni reperto, per sempre: un bit ciascuna
	pageCash: number, -- quanto rendono in più le pagine di versioni complete
	week: { week: number, base: { [string]: number }, paid: { [string]: boolean } }, -- `base`: i numeri di sempre al lunedì
	contest: { week: number, score: number }?, -- la gara di una settimana finita, da premiare
	bestKey: string,
	lifetime: { [string]: number },
	cash: number,
	lastSeen: number,
	nextVisit: number, -- da quando può arrivare il prossimo visitatore: uscire e rientrare non lo affretta
	force: number, -- la sabbia versata finora: Forza del Tempo
	course: number, -- 1: soglie della beta 58; 0 i salvataggi di prima, da riportare alla stessa tappa (repairForce)
	hourglass: number, -- la clessidra più grande comprata, per numero
	trails: { [string]: boolean }, -- le scie comprate
	allAges: boolean,
	allTrails: boolean,
	format: number, -- 1: epoche dalla più antica; 0 i salvataggi di prima della Rete (turnTimeline)
	crossed: boolean, -- ha già attraversato il presente: da allora il futuro non è più "???"
	timeline: string, -- le epoche che c'erano al momento del salvataggio, nell'ordine
	hands: number, -- i posti del lancio comprati con i soldi, compreso il primo
	mastery: { [string]: number }, -- lanci fatti con ogni oggetto
	finds: { [string]: Find }, -- le creature, una per coppia oggetto ed epoca
	pen: { string }, -- quelle nel recinto: solo loro rendono
	slots: number, -- i posti del recinto; 0 finché il salvataggio non è passato da repair
	rebirths: number,
	paradoxes: number,
	pals: { [string]: number }, -- passi fatti da ogni compagno
	shards: { [string]: number }, -- schegge trovate in ogni epoca: un bit ciascuna
	tree: { [string]: number }, -- livelli dei rami dell'Albero del Tempo
	golden: number, -- lanci d'oro da usare
	streak: number, -- PERFECT di fila
	dry: number, -- viaggi NORMAL di fila
	best: number, -- la cosa più rara mai trovata: 1 su `best`
	daily: { day: number, counts: { [string]: number } },
	codes: { [string]: boolean }, -- codici regalo già usati
	pending: Pending?,
	capsule: Buried?,
	voyages: { Voyage }, -- le spedizioni in viaggio o tornate, in ordine di partenza
	chaos: { start: number, seconds: number, golden: number, paid: boolean }, -- presenza e pacchi dell'ultimo TIME CHAOS
	history: { PastTrade }, -- gli ultimi scambi, dal più recente
	owned: { [string]: boolean }, -- i pass (Config.passes) come li ha detti Roblox l'ultima volta
	powers: { [string]: boolean }, -- le epoche completate almeno una volta: il loro potere non se ne va più
	given: { [string]: boolean }, -- i pass ricevuti in regalo: per sempre
	boosts: { [string]: number }, -- secondi di gioco che restano ai potenziamenti
	season: { id: number, base: { [string]: number }, free: number, premium: boolean, paid: number }, -- premi già dati delle due file
	souvenirs: { [string]: boolean }, -- creature e scie delle stagioni: per sempre
	receipts: { string }, -- gli ultimi acquisti già consegnati: Roblox può ripetere la stessa ricevuta
	intents: { [string]: number }, -- per chi si sta comprando un prodotto: l'id di un altro giocatore
	gifts: { [string]: boolean }, -- i regali dei pass già consegnati: una volta per sempre
	presents: Presents,
	taught: boolean, -- il tutorial è finito
	step: number, -- l'ultimo dei primi passi già contato (Config.steps)
	inviter: number, -- chi ha invitato questo giocatore; 0 nessuno, o già premiato
	guests: { [string]: boolean }, -- gli amici arrivati con il proprio invito
}
export type Side = { userId: number, save: Save, offer: { string } }
-- `open`: nella rivelazione, quando compare il reperto; `born`: quando la creatura che ne esce prende colore
export type Show = {
	flight: number,
	omen: number, -- la scena del JACKPOT davanti al Portale; 0 per gli altri livelli
	tunnel: number, -- tutto il viaggio, compreso `present`
	cross: number, -- quando si arriva al presente, dall'inizio del viaggio; senza attraversarlo è la fine
	present: number, -- quanto si resta nel cielo della piazza; 0 se non si attraversa
	breach: number,
	back: number, -- il ritorno, dopo l'anello
	open: number,
	twist: number, -- quanto dura il falso finale; 0 se non c'è
	featured: number?, -- se la schiusa spetta a uno degli altri oggetti
	grade: number,
	rollAt: number,
	hatch: number,
	born: number,
	reveal: number,
	landAt: number,
	total: number,
}
-- `stage` è la tappa dentro l'epoca, `frame` il FROZEN SECOND (che è anche un PERFECT).
export type Aim = { era: number, stage: number, years: number, perfect: boolean, frame: boolean }
export type Orb = { at: number, gold: boolean } -- quando compare, in secondi dall'inizio del viaggio; d'oro quelle del ritorno

local Rules = {}

function Rules.newSave(): Save
	return {
		settings = { music = 100, effects = 100, light = false, trades = true },
		title = "auto",
		style = { portal = "classic", trail = "auto", party = "confetti" },
		claimed = {},
		seen = {},
		versions = {},
		pageCash = 0,
		week = { week = 0, base = {}, paid = {} },
		bestKey = "",
		lifetime = {
			throws = 0,
			flips = 0,
			perfect = 0,
			run = 0,
			streak = 0,
			orbs = 0,
			discoveries = 0,
			ages = 0,
			versions = 0,
			pages = 0,
			missions = 0,
			reach = 0, -- la tappa più lontana di sempre (Rules.reach)
			podiums = 0,
			fused = 0,
			capsules = 0,
			voyages = 0,
			visitors = 0,
			cracks = 0,
			guardians = 0,
			touched = 0,
			rebirths = 0,
			shards = 0,
			trades = 0,
			cash = 0,
			income = 0,
		},
		cash = 0,
		lastSeen = 0,
		nextVisit = 0,
		force = 0,
		course = 1,
		hourglass = 1,
		trails = {},
		allAges = false,
		allTrails = false,
		format = 1,
		crossed = false,
		timeline = "",
		hands = 1,
		mastery = {},
		finds = {},
		pen = {},
		slots = 0,
		rebirths = 0,
		paradoxes = 0,
		pals = {},
		shards = {},
		tree = {},
		golden = 0,
		streak = 0,
		dry = 0,
		best = 0,
		daily = { day = 0, counts = {} },
		codes = {},
		history = {},
		owned = {},
		gifts = {},
		presents = {
			day = 0,
			seconds = 0,
			taken = 0,
			streak = 0,
			claimedDay = 0,
			spins = 0,
			wheelAt = 0,
			chests = 0,
		},
		taught = false,
		step = 0,
		inviter = 0,
		guests = {},
		given = {},
		boosts = {},
		season = { id = 0, base = {}, free = 0, premium = false, paid = 0 },
		souvenirs = {},
		receipts = {},
		intents = {},
		powers = {},
		voyages = {},
		chaos = { start = 0, seconds = 0, golden = 0, paid = false },
	}
end

function Rules.key(objectId: string, eraId: string): string
	return `{objectId}_{eraId}`
end

local places: { [any]: { object: number, era: number } } = {}
local eraKeys: { { string } } = {} -- le chiavi di ogni epoca, già scritte: il recinto le conta di continuo
for era, info in Config.eras do
	eraKeys[era] = {}
	for object, item in Config.objects do
		local key = Rules.key(item.id, info.id)
		places[key], eraKeys[era][object] = { object = object, era = era }, key
	end
end

-- Il contrario di key: indice dell'oggetto e dell'epoca, o nil se la chiave non esiste.
function Rules.parse(key: unknown): (number?, number?)
	local place = if type(key) == "string" then places[key] else nil
	if place then
		return place.object, place.era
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

local ALL_VERSIONS = 2 ^ #Config.marks - 1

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
	if stat == "rebirths" then -- contano anche quelle perse in un Paradosso
		return math.max(save.rebirths, save.lifetime.rebirths)
	elseif stat == "paradoxes" then
		return save.paradoxes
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

-- Ritira tutti i traguardi pronti e dice quanti.
function Rules.claimAll(save: Save): number
	local count = 0
	for _, item in Config.achievements do
		count += if Rules.claim(save, item.id) then 1 else 0
	end
	return count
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
	for _, list in
		{
			Config.styles[kind] or {},
			if kind == "trail" then Config.passTrails else {},
			if kind == "trail" then Config.seasonTrails else {},
		}
	do
		for _, item in list do
			if item.id == id then
				return item
			end
		end
	end
	return nil
end

function Rules.owns(save: Save, pass: string): boolean
	return save.owned[pass] == true or save.given[pass] == true
end

-- Le scie si comprano; gli altri stili si aprono appena raggiunto il traguardo, anche prima di ritirarne il premio.
function Rules.styleOpen(save: Save, item: Config.Style): boolean
	if save.allTrails and Rules.style("trail", item.id) == item then
		return true
	elseif item.season then
		return save.souvenirs[Rules.souvenir(item)] == true
	elseif item.pass then
		return Rules.owns(save, item.pass)
	elseif item.price then
		return item.price == 0 or save.trails[item.id] == true
	end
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

-- Il numero della settimana: cominciano di lunedì a mezzanotte UTC (il giorno 0 era un giovedì).
function Rules.week(unixTime: number): number
	return (unixTime // 86400 + 3) // 7
end

function Rules.weekLeft(unixTime: number): number
	return 7 * 86400 - (unixTime + 3 * 86400) % (7 * 86400)
end

function Rules.challenges(week: number): { Config.Mission }
	local pool, list = Config.week.challenges, {}
	for index = 0, Config.week.count - 1 do
		table.insert(list, pool[(week * Config.week.count + index) % #pool + 1])
	end
	return list
end

-- Quanto si è fatto da lunedì.
function Rules.weekCount(save: Save, stat: string): number
	return math.max(0, (save.lifetime[stat] or 0) - (save.week.base[stat] or 0))
end

-- Lunedì: si riparte da zero, e la gara appena finita aspetta il suo premio.
function Rules.startWeek(save: Save, now: number): boolean
	local week = Rules.week(now)
	if save.week.week == week or save.week.week == week + 1 then -- come `over`: un orologio indietro di poco non riapre la settimana prima
		return false
	end
	local score = Rules.weekCount(save, "perfect")
	if save.week.week > 0 and score > 0 then
		save.contest = { week = save.week.week, score = score }
	end
	local base = {}
	for _, challenge in Config.week.challenges do
		base[challenge.id] = save.lifetime[challenge.id]
	end
	save.week = { week = week, base = base, paid = {} }
	return true
end

-- Paga e restituisce le sfide appena finite.
function Rules.payWeek(save: Save): { Config.Mission }
	local finished = {}
	for _, challenge in Rules.challenges(save.week.week) do
		if not save.week.paid[challenge.id] and Rules.weekCount(save, challenge.id) >= challenge.goal then
			save.week.paid[challenge.id] = true
			save.golden += Config.week.golden
			table.insert(finished, challenge)
		end
	end
	return finished
end

-- Il premio della gara finita: `place` è nil fuori dalla classifica. Si chiude in ogni caso, così si paga una volta sola.
function Rules.payContest(save: Save, place: number?): number
	save.contest = nil
	if not place then
		return 0
	end
	if place <= Config.week.podium then
		save.lifetime.podiums += 1
	end
	for _, prize in Config.week.prizes do
		if place <= prize.place then
			save.golden += prize.golden
			return prize.golden
		end
	end
	return 0
end

function Rules.hasVersion(save: Save, key: string, mark: number): boolean
	return bit32.btest(save.versions[key] or 0, bit32.lshift(1, mark - 1))
end

-- Quante delle versioni di un'epoca in una finitura: con tutte la pagina è completa.
function Rules.pageCount(save: Save, era: number, mark: number): number
	local count = 0
	for _, object in Config.objects do
		count += if Rules.hasVersion(save, Rules.key(object.id, Config.eras[era].id), mark) then 1 else 0
	end
	return count
end

-- Segna una versione avuta. La pagina che si completa paga subito.
local function stamp(save: Save, key: string, mark: number)
	local _, era = Rules.parse(key)
	if not era or Rules.hasVersion(save, key, mark) then
		return
	end
	save.versions[key] = (save.versions[key] or 0) + bit32.lshift(1, mark - 1)
	save.lifetime.versions += 1
	if Rules.pageCount(save, era, mark) == #Config.objects then
		save.lifetime.pages += 1
		save.pageCash += Config.pages[mark].cash
		save.golden += Config.pages[mark].golden
	end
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
	save.crossed = save.crossed or era > Config.past
	save.lifetime.discoveries += 1
	for _, object in Config.objects do
		if not save.seen[Rules.key(object.id, Config.eras[era].id)] then
			return
		end
	end
	save.lifetime.ages += 1
end

-- Le scie che prima si sbloccavano con un traguardo: chi l'aveva raggiunto le tiene.
local EARNED = {
	berry = "perfect_100",
	ocean = "orbs_200",
	magma = "fused_10",
	frost = "capsules_1",
	galaxy = "discoveries_80",
	bullion = "cash_100000000000",
	rainbow = "streak_25",
}
local function repairRecords(save: Save, first: boolean)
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
	stats.rebirths = math.max(stats.rebirths, save.rebirths)
	stats.income = math.max(stats.income, Rules.income(save, 0))
	stats.trades = math.max(stats.trades, #save.history)
	-- chi giocava prima del record parte da dove arriva già: niente feste per tappe viste cento volte
	stats.reach = math.min(
		math.max(stats.reach, if stats.throws > 0 then Rules.leg(Rules.farthest(save), 1) else 0),
		#Config.eras * Config.stages
	)
	stats.ages, stats.discoveries, stats.shards, stats.versions, stats.pages = 0, 0, 0, 0, 0
	for era in Config.eras do
		stats.shards += Rules.shards(save, era)
	end
	save.lifetime = stats
	local golden = save.golden -- le pagine già complete hanno già pagato
	local seen, versions = save.seen, save.versions
	save.seen, save.versions, save.pageCash = {}, {}, 0
	for _, object in Config.objects do
		for _, era in Config.eras do
			local key = Rules.key(object.id, era.id)
			if type(seen) == "table" and seen[key] == true then
				discover(save, key)
			end
			local bits = if type(versions) == "table" then EconomyMath.sanitizeLevel(versions[key], ALL_VERSIONS) else 0
			for mark = 1, #Config.marks do
				if bit32.btest(bits, bit32.lshift(1, mark - 1)) then
					stamp(save, key, mark)
				end
			end
		end
	end
	save.golden = golden
	local function remember(key: string, mark: number)
		discover(save, key)
		stamp(save, key, mark) -- prima delle versioni si sapeva solo questa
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
	for key in save.seen do -- di chi non c'è più non si sa la finitura: almeno la più semplice
		if not save.versions[key] then
			stamp(save, key, 1)
		end
	end
	local week, contest = save.week, save.contest
	save.week, save.contest = { week = 0, base = {}, paid = {} }, nil
	if type(week) == "table" and type(week.base) == "table" and type(week.paid) == "table" then
		save.week.week = EconomyMath.sanitizeAmount(week.week)
		for _, challenge in Config.week.challenges do
			save.week.base[challenge.id] = EconomyMath.sanitizeAmount(week.base[challenge.id])
			save.week.paid[challenge.id] = if week.paid[challenge.id] == true then true else nil
		end
	end
	if type(contest) == "table" then
		save.contest =
			{ week = EconomyMath.sanitizeAmount(contest.week), score = EconomyMath.sanitizeAmount(contest.score) }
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
	local trails = save.trails
	save.trails = {}
	for _, item in Config.styles.trail do
		local need = if first and EARNED[item.id] then Config.byId[EARNED[item.id]] else nil
		if type(trails) == "table" and trails[item.id] == true or need and Rules.progress(save, need) >= need.goal then
			save.trails[item.id] = true
		end
	end
	local style = save.style
	save.style = defaults.style
	if type(style) == "table" then
		for _, kind in Config.styleKinds do
			Rules.wear(save, kind, style[kind])
		end
	end
end

-- Prima della Clessidra la distanza si comprava a livelli di gittata: diventa la forza che porta altrettanto lontano.
-- Le epoche nate in mezzo alle altre non accorciano nessuno: conta l'epoca più lontana a cui si arrivava.
local REBIRTH_SCORE, PARADOX_SCORE = 1000, 1e6 -- quanto pesano in classifica
local FIRST_TIMELINE = "space,lava,ice,pharaoh,castle,samurai,pirate,grandpa" -- prima che il salvataggio lo scrivesse, già rinominate
-- Le soglie sono salite: la stessa forza porterebbe più vicino. Qui diventa quella che arriva dove si arrivava prima.
local function keepPlace(save: Save)
	local before, power = Config.forceBefore, Rules.power(save)
	for era = #Config.eras, 1, -1 do
		if power >= before[era] then
			local share = math.log(power / before[era]) / math.log(before[era + 1] / before[era])
			local same = math.ceil(Rules.forceAt(era - 1 + share)) - Config.force.start
			save.force = math.max(save.force, same)
			return
		end
	end
end
local function repairForce(save: Save): boolean
	local legacy = save :: any
	local reach, leap = legacy.reach, legacy.leap
	legacy.reach, legacy.leap = nil, nil
	save.force = EconomyMath.sanitizeAmount(save.force)
	save.hourglass = math.max(1, EconomyMath.sanitizeLevel(save.hourglass, #Config.hourglasses))
	local names: { string } = {}
	for index, era in Config.eras do
		names[index] = era.id
	end
	if reach ~= nil then
		local units = 1.3 + 0.1 * EconomyMath.sanitizeLevel(reach, 97)
		local old = string.split(if save.timeline == "" then FIRST_TIMELINE else tostring(save.timeline), ",")
		local farthest = math.min(math.ceil(units - 1e-9), #old)
		local now = table.find(names, old[farthest])
		units += if now then now - farthest else 0
		local ahead = EconomyMath.sanitizeLevel(leap, 38)
		save.force = math.ceil(
			math.max(
				save.force,
				Rules.forceAt(units) - Config.force.start,
				if ahead > 0 then Rules.forceAt(Config.past + 0.2 + 0.1 * ahead) - Config.force.start else 0
			)
		)
	elseif save.course ~= 1 and save.force > 0 then
		keepPlace(save)
	end
	save.course = 1
	save.timeline = table.concat(names, ",")
	return reach ~= nil
end

-- La veste che si vede (il numero in Config.nets): quella dell'epoca più lontana, o la reale dei VIP.
function Rules.netLook(save: Save): number
	if Rules.owns(save, "vip") then
		return #Config.nets
	end
	local era, form = Rules.farthest(save), 1
	for index, info in Config.nets do
		form = if era >= info.from then index else form
	end
	return form
end

-- Quanti oggetti escono insieme.
function Rules.hands(save: Save): number
	local extra = 0
	if Rules.owns(save, "hands") then
		extra = 2
	else
		extra = (if Rules.owns(save, "hand4") then 1 else 0) + (if Rules.owns(save, "hand5") then 1 else 0)
	end
	return math.min(save.hands + extra, Config.hands.most)
end

-- Un'epoca con abbastanza tesori lascia il suo potere.
local function empower(save: Save, era: number)
	if Rules.eraFinds(save, era) >= Config.powerFinds then
		save.powers[Config.eras[era].id] = true
	end
end

local function repairVoyages(save: Save)
	local config, saved = Config.voyages, save.voyages
	save.voyages = {}
	for _, item in if type(saved) == "table" then saved else {} do
		local key = type(item) == "table" and item.key
		if #save.voyages < #config.posts and key and Rules.parse(key) then
			local find = repairFinds({ [key] = { size = item.size, mark = item.mark, copies = 1 } })[key]
			table.insert(save.voyages, {
				key = key,
				size = find.size,
				mark = find.mark,
				era = math.max(1, EconomyMath.sanitizeLevel(item.era, #Config.eras)),
				trip = math.max(1, EconomyMath.sanitizeLevel(item.trip, #config.trips)),
				at = EconomyMath.sanitizeAmount(item.at),
				life = EconomyMath.sanitizeAmount(item.life),
			})
		end
	end
end

function Rules.friendId(userId: number, id: unknown): boolean
	return type(id) == "number" and id > 0 and id < 2 ^ 53 and id % 1 == 0 and id ~= userId
end

-- Prima della Rete le epoche del passato andavano da oggi alla più antica. Una volta sola ogni nome lascia il posto a quello che ora
-- sta nella stessa posizione: chi aveva la quarta epoca ha la quarta epoca nuova, e guadagna uguale. I numeri d'epoca (voyages.era)
-- sono già posizioni. Uno scambio a metà si rinomina da tutti e due i lati, ognuno al proprio rientro: il registro decide per id.
local OLD_PAST =
	{ "grandpa", "pirate", "samurai", "castle", "viking", "pharaoh", "atlantis", "ice", "dino", "lava", "space" }
local TURNED: { [string]: string } = {} -- epoche e creature del recinto
for index, id in OLD_PAST do
	TURNED[id] = OLD_PAST[#OLD_PAST + 1 - index]
end
for _, pal in Config.pals do
	for _, other in Config.pals do
		if TURNED[pal.era] == other.era then
			TURNED[pal.id] = other.id
		end
	end
end
local function turned(value: any): any -- una scritta, una lista di scritte o una tabella con le chiavi da rinominare
	if type(value) == "string" then
		return (string.gsub(value, "%a+", TURNED))
	elseif type(value) ~= "table" then
		return value
	end
	local new = {}
	for key, item in value do
		if type(key) == "number" then
			new[key] = turned(item)
		else
			new[turned(key)] = item
		end
	end
	return new
end
local function turnTimeline(save: Save): boolean
	local old = save :: any
	if old.format == 1 then
		return false
	end
	old.format, old.forward = 1, nil
	for _, name in { "timeline", "bestKey", "seen", "versions", "finds", "pen", "shards", "powers", "pals" } do
		old[name] = turned(old[name])
	end
	local pending, capsule = old.pending, old.capsule
	if type(pending) == "table" then
		pending.give, pending.get = turned(pending.give), turned(pending.get)
	end
	if type(capsule) == "table" then
		capsule.key = turned(capsule.key)
	end
	for _, voyage in if type(old.voyages) == "table" then old.voyages else {} do
		if type(voyage) == "table" then
			voyage.key = turned(voyage.key)
		end
	end
	for _, trade in old.history do
		trade.gave, trade.got = turned(trade.gave), turned(trade.got)
	end
	return true
end

-- Il futuro ora è molto più lontano: chi ci arrivava già non deve restare con il molo e la capsula bloccati. Il forziere si apre
-- nell'epoca più lontana che si raggiunge, la creatura sepolta riemerge subito, o a scambio chiuso: prima se ne andrebbe con
-- quelle promesse. Solo con la migrazione.
local function rise(save: Save)
	local buried = save.capsule
	if buried then
		save.capsule = nil
		Rules.record(save, buried.key, buried.size, math.min(buried.mark + 1, Config.capsule.top), buried.copies)
	end
end
local function bringBack(save: Save)
	for _, voyage in save.voyages do
		if Rules.isAhead(voyage.era) and not Rules.reached(save, voyage.era) then
			voyage.era = Rules.farthest(save)
		end
	end
	local buried = save.capsule
	local _, era = Rules.parse(buried and buried.key)
	if buried and era and Rules.isAhead(era) and not Rules.reached(save, era) then
		if save.pending then
			save.pending.rise = true
		else
			rise(save)
		end
	end
end

-- Ripara un salvataggio caricato, senza mai dare errore. Toglie ciò che non esiste più.
function Rules.repair(save: Save)
	local moved = turnTimeline(save)
	save.crossed = save.crossed == true -- chi ha già creature del futuro lo diventa in repairRecords
	save.allAges = save.allAges == true
	save.allTrails = save.allTrails == true
	local presents = if type(save.presents) == "table" then save.presents else {} :: any
	save.presents = {
		day = EconomyMath.sanitizeAmount(presents.day),
		seconds = EconomyMath.sanitizeLevel(presents.seconds, 86400),
		taken = EconomyMath.sanitizeLevel(presents.taken, 2 ^ #Config.gifts.play - 1),
		streak = EconomyMath.sanitizeLevel(presents.streak, #Config.gifts.streak),
		claimedDay = EconomyMath.sanitizeAmount(presents.claimedDay),
		spins = EconomyMath.sanitizeAmount(presents.spins),
		-- i salvataggi di prima segnavano il giorno
		wheelAt = EconomyMath.sanitizeAmount(presents.wheelAt or EconomyMath.sanitizeAmount(presents.wheelDay) * 86400),
		chests = EconomyMath.sanitizeAmount(presents.chests),
	}
	local chaos = if type(save.chaos) == "table" then save.chaos else {} :: any
	save.chaos = {
		start = EconomyMath.sanitizeAmount(chaos.start),
		seconds = EconomyMath.sanitizeAmount(chaos.seconds),
		golden = EconomyMath.sanitizeLevel(chaos.golden, Config.chaos.parcel.most),
		paid = chaos.paid == true,
	}
	local owned, gifts, powers = save.owned, save.gifts, save.powers
	save.owned, save.gifts, save.powers = {}, {}, {}
	for id in Config.powers do
		save.powers[id] = if type(powers) == "table" and powers[id] == true then true else nil
	end
	for _, pass in Config.passes do
		save.owned[pass.id] = if type(owned) == "table" and owned[pass.id] == true then true else nil
		save.gifts[pass.id] = if type(gifts) == "table" and gifts[pass.id] == true then true else nil
	end
	local thrown = if type(save.lifetime) == "table" then EconomyMath.sanitizeAmount(save.lifetime.throws) else 0
	save.step = EconomyMath.sanitizeLevel(save.step, #Config.steps)
	save.taught = save.taught == true or save.step == 0 and thrown >= Config.lessons.last -- chi giocava già non lo vede
	save.inviter = if Rules.friendId(0, save.inviter) then save.inviter else 0
	local guests = save.guests
	save.guests = {}
	for id, came in if type(guests) == "table" then guests else {} do
		save.guests[tostring(id)] = if came == true then true else nil
	end
	local given, boosts, receipts, intents = save.given, save.boosts, save.receipts, save.intents
	save.given, save.boosts, save.receipts, save.intents = {}, {}, {}, {}
	for _, pass in Config.passes do
		save.given[pass.id] = if type(given) == "table" and given[pass.id] == true then true else nil
	end
	for _, product in Config.products do
		if product.boost and type(boosts) == "table" then
			save.boosts[product.boost] = EconomyMath.sanitizeAmount(boosts[product.boost])
		end
		if type(intents) == "table" and type(intents[product.id]) == "number" then
			save.intents[product.id] = intents[product.id]
		end
	end
	local season, souvenirs = save.season :: any, save.souvenirs
	save.season = { id = 0, base = {}, free = 0, premium = false, paid = 0 }
	if type(season) == "table" and type(season.base) == "table" then
		save.season.id = EconomyMath.sanitizeAmount(season.id)
		save.season.free = EconomyMath.sanitizeLevel(season.free, #Config.season.tiers)
		save.season.paid = EconomyMath.sanitizeLevel(season.paid, #Config.season.tiers)
		save.season.premium = season.premium == true
		for _, source in Config.season.points do
			save.season.base[source.id] = EconomyMath.sanitizeAmount(season.base[source.id])
		end
	end
	save.souvenirs = {}
	for _, list in { Config.seasonPals :: any, Config.seasonTrails :: any } do
		for _, item in list do
			local id = Rules.souvenir(item)
			save.souvenirs[id] = if type(souvenirs) == "table" and souvenirs[id] == true then true else nil
		end
	end
	for _, id in if type(receipts) == "table" then receipts else {} do
		if type(id) == "string" then
			table.insert(save.receipts, id)
		end
	end
	save.cash = EconomyMath.sanitizeAmount(save.cash)
	save.lastSeen = EconomyMath.sanitizeAmount(save.lastSeen)
	save.nextVisit = EconomyMath.sanitizeAmount(save.nextVisit)
	save.rebirths = math.min(EconomyMath.sanitizeAmount(save.rebirths), PARADOX_SCORE / REBIRTH_SCORE - 1)
	save.paradoxes = math.min(EconomyMath.sanitizeAmount(save.paradoxes), 1000)
	local first = repairForce(save)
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
	for _, pal in table.move(Config.seasonPals, 1, #Config.seasonPals, #Config.pals + 1, table.clone(Config.pals)) do
		local steps = if type(pals) == "table" then EconomyMath.sanitizeAmount(pals[pal.id]) else 0
		save.pals[pal.id] = if steps > 0 and Rules.hasPal(save, pal) then steps else nil
	end
	(save :: any).pal = nil -- migrazione: nessun compagno equipaggiato
	save.golden = EconomyMath.sanitizeAmount(save.golden)
	save.streak = EconomyMath.sanitizeLevel(save.streak, Config.maxStreak)
	save.dry = EconomyMath.sanitizeLevel(save.dry, Config.orb.pity)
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
	save.hands = math.max(1, EconomyMath.sanitizeLevel(save.hands, #Config.hands.prices + 1))
	local mastery = save.mastery
	save.mastery = {}
	for _, object in Config.objects do
		local throws = if type(mastery) == "table" then EconomyMath.sanitizeAmount(mastery[object.id]) else 0
		save.mastery[object.id] = if throws > 0 then throws else nil
	end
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
	repairVoyages(save)
	for _, past in save.history do
		past.gave, past.got = repairFinds(past.gave), repairFinds(past.got)
	end
	for era in Config.eras do -- chi le aveva già completate
		empower(save, era)
	end
	-- il museo di prima rendeva tutto intero: chi lo aveva riceve un posto per ogni reperto
	local pen = Config.pen
	local slots = EconomyMath.sanitizeLevel(save.slots, pen.most)
	local old = slots == 0
	save.slots = if old then math.clamp(Rules.discoveries(save), pen.free, pen.most) else math.max(slots, pen.free)
	Rules.tidyPen(save)
	if old then
		Rules.equipBest(save)
	end
	repairRecords(save, first)
	if moved then
		bringBack(save)
	end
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

-- Le epoche dopo il presente.
function Rules.isAhead(era: number): boolean
	return era > Config.past
end

-- Da che parte del presente sta un'epoca, a parole.
function Rules.side(era: number): string
	return if Rules.isAhead(era) then "AHEAD" else "AGO"
end

-- Ha già attraversato il presente almeno una volta?
function Rules.crossed(save: Save): boolean
	return save.crossed
end

-- Il nome da mostrare: il futuro resta un segreto fino al primo lancio che ci arriva.
function Rules.eraName(save: Save, era: number): string
	return if Rules.isAhead(era) and not Rules.crossed(save) then "???" else Config.eras[era].name
end

-- Quanti anni mancano al presente dopo una parte `share` (0-1) dell'epoca: nel passato scendono, nel futuro salgono.
function Rules.yearsAt(era: number, share: number): number
	local info = Config.eras[era]
	return if Rules.isAhead(era)
		then info.from * (info.to / info.from) ^ share
		else info.to * (info.from / info.to) ^ share
end

-- La forza con cui si lancia.
function Rules.power(save: Save): number
	return Config.force.start + save.force
end

-- Ciò che si apre dopo `rebirths` rinascite resta aperto anche quando un Paradosso le azzera.
function Rules.opened(save: Save, rebirths: number): boolean
	return save.paradoxes > 0 or save.rebirths >= rebirths
end

-- Un PERFECT arriva già in quest'epoca? Il futuro conta solo dopo averlo scoperto con un lancio.
function Rules.reached(save: Save, era: number): boolean
	return (not Rules.isAhead(era) or Rules.crossed(save)) and Rules.power(save) >= Config.eras[era].force
end

-- L'epoca più lontana in cui si sa di arrivare.
function Rules.farthest(save: Save): number
	local era = 1
	while Config.eras[era + 1] and Rules.reached(save, era + 1) do
		era += 1
	end
	return era
end

-- La forza che serve per finire un'epoca.
local function limit(era: number): number
	return if era == #Config.eras then Config.force.last else Config.eras[era + 1].force
end

-- Quante epoche attraversa un lancio di questa forza: 2.5 è a metà della terza. Ogni passo costa tante volte il precedente.
function Rules.depth(power: number): number
	for era = #Config.eras, 1, -1 do
		local from = Config.eras[era].force
		if power >= from then
			return era - 1 + math.min(math.log(power / from) / math.log(limit(era) / from), 1)
		end
	end
	return 0
end

-- Il contrario di depth.
function Rules.forceAt(depth: number): number
	local at = math.clamp(depth, 0, #Config.eras)
	local place = math.min(math.floor(at + 1e-9), #Config.eras - 1)
	local from = Config.eras[place + 1].force
	return from * (limit(place + 1) / from) ^ (at - place)
end

-- La prossima tappa: la forza che serve, l'epoca, il suo numero e quanto manca (da 0 a 1). nil in fondo al tempo.
function Rules.nextStage(power: number): (number?, number, number, number)
	local passed = math.floor(Rules.depth(power) * Config.stages + 1e-6)
	if passed + 1 >= #Config.eras * Config.stages then
		return nil, #Config.eras, Config.stages, 1
	end
	local from, goal = Rules.forceAt(passed / Config.stages), Rules.forceAt((passed + 1) / Config.stages)
	return goal,
		(passed + 1) // Config.stages + 1,
		(passed + 1) % Config.stages + 1,
		math.clamp((power - from) / (goal - from), 0, 1)
end

-- Dove cade un lancio fermato alla frazione `fraction` (0-1) della barra. `brake` è l'epoca oltre cui non andare.
function Rules.aim(power: number, fraction: number, brake: number?): Aim
	local bar = Config.bar
	local frame, perfect = fraction >= bar.frame, fraction >= bar.perfect
	local units = Rules.depth(power * (if frame then bar.power else 1))
	units *= bar.weak + (1 - bar.weak) * math.clamp(fraction / bar.perfect, 0, 1)
	units = math.clamp(units, 0, (if brake and Config.eras[brake] then brake else #Config.eras) - 1e-6)
	local era = math.floor(units) + 1
	return {
		era = era,
		stage = math.min(math.floor(units % 1 * Config.stages + 1e-6) + 1, Config.stages),
		years = math.floor(Rules.yearsAt(era, units % 1) + 0.5),
		perfect = perfect,
		frame = frame,
	}
end

-- "Pirate Age II"
local ROMAN = { "I", "II", "III", "IV", "V" }
function Rules.stageName(era: number, stage: number): string
	return `{Config.eras[era].name} {ROMAN[stage]}`
end

-- La fortuna di essere andati a fondo.
function Rules.stageLuck(aim: Aim): number
	return Rules.legLuck(Rules.leg(aim.era, aim.stage))
end

function Rules.legLuck(leg: number): number
	return 1 + Config.stageLuck * (leg - 1)
end

-- Le tappe in fila, dalla prima del Big Bang. Restituisce il record di prima se questo lancio lo batte, e lo aggiorna.
function Rules.leg(era: number, stage: number): number
	return (era - 1) * Config.stages + stage
end

function Rules.reach(save: Save, aim: Aim): number?
	local before, now = save.lifetime.reach, Rules.leg(aim.era, aim.stage)
	if now <= before then
		return nil
	end
	save.lifetime.reach = now
	return before
end

-- Quanto mancava alla prossima epoca: vero se bastava un PERFECT, o la forza in più che serve (0.06 è il 6%). nil se è lontana.
function Rules.near(save: Save, era: number, perfect: boolean): (boolean | number)?
	local nextEra, power = Config.eras[era + 1], Rules.power(save)
	if not nextEra then
		return nil
	elseif power >= nextEra.force then
		return if perfect then nil else true
	end
	local more = nextEra.force / power - 1
	return if more <= Config.near then more else nil
end

-- La scia più forte che si ha: conta quella, qualunque sia indossata.
function Rules.bestTrail(save: Save): number
	for index = #Config.styles.trail, 1, -1 do
		if Rules.styleOpen(save, Config.styles.trail[index]) then
			return index
		end
	end
	return 1
end

-- Quanto moltiplicano adesso i potenziamenti accesi dall'Owner: li tengono aggiornati Buffs del server e quello del client.
Rules.live = { cash = 1, force = 1, luck = 1, mark = 1, size = 1 } :: { [string]: number }

-- Le due fonti di `Rules.live` si moltiplicano: il potenziamento acceso a mano e la fase di TIME CHAOS.
local owned: { [string]: number }, chaotic: { [string]: number } = {}, {}
function Rules.setLive(kind: string, factor: number, fromChaos: boolean?)
	local source = if fromChaos then chaotic else owned
	source[kind] = factor
	Rules.live[kind] = (owned[kind] or 1) * (chaotic[kind] or 1)
end

-- TIME CHAOS: a che fase è uno spettacolo cominciato a `start` e lungo `duration` secondi. 0 il conto alla rovescia, nil finito;
-- poi i secondi che mancano alla prossima. Dipende solo dall'ora, così ogni server, anche aperto a metà, è alla stessa fase.
function Rules.chaos(start: number, duration: number, now: number): (number?, number)
	if now < start then
		return 0, start - now
	elseif now >= start + duration then
		return nil, 0
	end
	local length = duration / #Config.chaos.phases
	local phase = math.min(math.floor((now - start) / length) + 1, #Config.chaos.phases)
	return phase, start + phase * length - now
end

export type Chaos = { at: number, start: number, duration: number, by: number, stopped: boolean? }

function Rules.chaosAllowed(minutes: unknown, wait: unknown): boolean
	return table.find(Config.chaos.lengths, minutes :: any) ~= nil
		and table.find(Config.chaos.waits, wait :: any) ~= nil
end

-- La riga di stato che arriva da un altro server si controlla come ciò che arriva da un giocatore.
function Rules.chaosValid(row: any, now: number): boolean
	return type(row) == "table"
		and type(row.at) == "number"
		and row.at <= now + 60
		and type(row.start) == "number"
		and row.start >= row.at - 60
		and row.start - row.at <= Config.chaos.waits[#Config.chaos.waits] * 60 + 3600
		and type(row.duration) == "number"
		and table.find(Config.chaos.lengths, row.duration / 60) ~= nil
		and type(row.by) == "number"
end

-- Un secondo di presenza, contato nel salvataggio: cambiare server non lo azzera.
function Rules.chaosSecond(save: Save, start: number)
	if save.chaos.start ~= start then
		save.chaos = { start = start, seconds = 0, golden = 0, paid = false }
	end
	save.chaos.seconds += 1
end

-- Un pacco preso: soldi in secondi di guadagno, a volte un lancio d'oro.
function Rules.chaosParcel(save: Save, start: number, friends: number, unit: number): (number, number)
	local parcel = Config.chaos.parcel
	if save.chaos.start ~= start then
		save.chaos = { start = start, seconds = 0, golden = 0, paid = false }
	end
	local cash = math.floor(math.max(parcel.least, Rules.income(save, friends) * parcel.cash))
	local golden = if unit < parcel.golden and save.chaos.golden < parcel.most then 1 else 0
	Rules.earn(save, cash)
	save.golden += golden
	save.chaos.golden += golden
	return cash, golden
end

-- Il premio di presenza, una volta per spettacolo. Falso se non tocca.
function Rules.chaosReward(save: Save, start: number, duration: number): boolean
	local mine = save.chaos
	if mine.start ~= start or mine.paid or mine.seconds < duration * Config.chaos.presence then
		return false
	end
	mine.paid = true
	save.golden += Config.chaos.golden
	save.souvenirs[`trail_{Config.chaos.trail}`] = true
	return true
end

-- Quanta sabbia versa un giro di clessidra.
function Rules.sand(save: Save): number
	return Config.hourglasses[save.hourglass].sand
		* (Config.styles.trail[Rules.bestTrail(save)].sand or 1)
		* (1 + Config.rebirth.sandBonus * save.rebirths)
		* (1 + Config.paradox.sandBonus * save.paradoxes)
		* (1 + Rules.branch(save, "sprout"))
		* (1 + Rules.bookPower(save, "sand"))
		* (if Rules.owns(save, "vip") then Config.vip.sand else 1)
		* (if Rules.owns(save, "force2") then 2 else 1)
		* Rules.live.force
end

-- Un giro di clessidra. Restituisce la forza guadagnata.
function Rules.flip(save: Save, rush: boolean): number
	local gained = Rules.sand(save) * (if rush then Config.training.rush.sand else 1)
	save.force += gained
	save.lifetime.flips += 1
	return gained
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

-- Quanto è raro un reperto, da 1 a 6: conta il più alto fra taglia e segno. Decide la schiusa.
function Rules.rank(size: number, mark: number): number
	return math.max(size, mark)
end

function Rules.grade(n: unknown): number
	if type(n) == "number" and n < math.huge then
		for index = #Config.odds, 2, -1 do
			if n >= Config.odds[index].from then
				return index
			end
		end
	end
	return 1
end

-- Il cricchetto si incastra appena prima dell'ultima soglia. Anche il palco segue questa pausa.
local STOP, GO = 0.48, 0.94

function Rules.counter(n: number, grade: number, progress: number): (number, number)
	if progress >= 1 then
		return n, 0
	end
	local step = math.max(progress, 0) * grade
	local index = math.min(math.floor(step) + 1, grade)
	local part = step - index + 1
	-- Se il premio è sulla soglia, ci si arriva al colpo. Prima c'è spazio per il dieci.
	local close = grade > 1 and n < Config.odds[grade].from * 1.12
	local level = if close then index - 1 else index
	local from = if level == 0 then 1 elseif close and level == 1 then 10 else Config.odds[level].from
	local to = if index == grade then n elseif level == 0 then 10 else Config.odds[level + 1].from
	if grade >= 5 and index == grade - 1 then
		part = 0.97 * math.min(part / STOP, 1) + 0.03 * math.max((part - GO) / (1 - GO), 0)
	end
	local turn = part * part * (3 - 2 * part)
	local climb = from * (to / from) ^ (if index == grade then turn * 0.93 else turn)
	return math.max(1, math.min(math.floor(climb), n - 1)), turn
end

-- Il montaggio cambia velocità senza spostare i segnali interni delle schiuse.
function Rules.stageTime(show: Show, real: number): number
	local start = show.open + show.twist
	local birth = start + show.hatch
	if real >= show.born then
		return birth + (real - show.born)
	end
	if show.hatch == 0 then
		return real * show.open / show.born
	end
	local time = real
	if real >= start then
		local run = show.born - start
		if show.grade >= 8 then
			local beat = Config.odds[show.grade].roll / show.grade
			local stop = show.born - (2 - STOP) * beat
			local pause = (GO - STOP) * beat
			time -= math.clamp(real - stop, 0, pause)
			run -= pause
		end
		time = start + (time - start) * show.hatch / run
	end
	local at = time / show.open
	if at < 0.7 then
		return time * 1.14
	elseif at < 0.92 then
		return show.open * (0.798 + (at - 0.7) * 0.5)
	elseif at < 1 then
		return show.open * (0.908 + (at - 0.92) * 1.15)
	end
	local after = time - show.open
	return time - 0.14 * math.clamp((after - 0.12) / 0.16, 0, 1) * math.clamp((1.6 - after) / 1.32, 0, 1)
end

-- Il viaggio svelto: niente di raro, passati i primi lanci. Mai SUPER o JACKPOT, che hanno tante sfere.
function Rules.quick(save: Save, level: number, rolls: { Roll }): boolean
	for _, roll in rolls do
		if math.round(roll.rarity) >= Config.show.quick.below then
			return false
		end
	end
	return level <= 2 and save.lifetime.throws >= Config.show.quick.after
end

-- I tempi dello spettacolo di un lancio, uguali per server e client. `full` per scoperte, rarità e viaggi fortunati; con tante sfere
-- (`clicks`) un viaggio corto si allunga quanto basta a toccarle una per una.
-- `quick`: una cattura comune, più svelta; se le sfere la rendono rara, la schiusa torna intera.
function Rules.show(
	era: number,
	full: boolean,
	reveal: string?,
	rank: number?,
	clicks: number?,
	rarity: number?,
	quick: boolean?
): Show
	local reveals: { [string]: { open: number, hold: number } } = Config.reveals :: any
	local scene = reveals[reveal or if full then "sand" else "copy"]
	local timing = if not full then Config.show.copy elseif quick then Config.show.quick else Config.show.new
	local travel = timing.tunnel + timing.perEra * math.min(era, Config.show.longest)
	local back = timing.back + timing.backPerEra * math.min(era, Config.show.longest)
	if clicks and clicks > 0 then
		local homeward = Rules.backOrbs(clicks)
		local orb = Config.orb
		travel = math.max(travel, ((clicks - homeward - 1) * orb.gap / 0.9 + orb.seconds) / orb.before)
		back = math.max(back, (homeward - 1) * orb.gap + orb.seconds)
	end
	local present = if Rules.isAhead(era) then timing.present else 0
	local tunnel = travel + present
	local twist = if full and (rank or 1) >= Config.show.twist.from then Config.show.twist.length else 0
	local grade = Rules.grade(math.round(rarity or 1))
	local odds = Config.odds[grade]
	local hatch = if full then Config.show.hatch[rank or 1] else 0
	local swift = quick and math.round(rarity or 1) < Config.show.quick.below
	local birth = hatch * (if swift then Config.show.quick.hatch else 1)
	local born = math.max(scene.open + twist + birth, (if full then scene.open + twist else 0) + odds.roll)
	local done = born + math.max(scene.hold * (if swift then Config.show.quick.hold else 1), odds.glow)
	local omen = Config.orb.levels[Rules.levelOf(clicks or 0)].omen
	local landAt = Config.show.windup + timing.flight + omen + tunnel + timing.breach + back + done
	return {
		flight = timing.flight,
		omen = omen,
		tunnel = tunnel,
		cross = travel * math.min(Config.past / era, 1),
		present = present,
		breach = timing.breach,
		back = back,
		open = scene.open,
		twist = twist,
		grade = grade,
		rollAt = born - odds.roll,
		hatch = hatch,
		born = born,
		reveal = done,
		landAt = landAt,
		total = landAt + timing.land,
	}
end

-- Solo la regia segue il più raro. Le sfere e le missioni restano al primo oggetto.
function Rules.throwShow(
	era: number,
	full: boolean,
	key: string,
	size: number,
	mark: number,
	clicks: number,
	rest: { Roll },
	quick: boolean?
): Show
	local rarity = Rules.rarity(size, mark, key)
	local featured: number?
	for index, extra in rest do
		if extra.rarity > rarity then
			featured = index
			key, size, mark, rarity = extra.key, extra.size, extra.mark, extra.rarity
		end
	end
	local show =
		Rules.show(era, full, Rules.reveal(key, size, mark, full), Rules.rank(size, mark), clicks, rarity, quick)
	show.featured = featured
	return show
end

-- I livelli di fortuna di un lancio con i loro pesi: la stessa lista serve al sorteggio e alle probabilità mostrate.
-- `sure`: almeno LUCKY.
function Rules.levelOutcomes(luck: number, sure: boolean?): { EconomyMath.WeightedOutcome }
	local boost = 1 + math.max(math.log(luck, 2), 0)
	local outcomes = {}
	for index, level in Config.orb.levels do
		if index > 1 or not sure then
			table.insert(outcomes, { id = level.id, weight = level.weight * (if index > 1 then boost else 1) })
		end
	end
	return outcomes
end

-- Il livello che porta tante sfere: 1 (NORMAL) anche senza sfere.
function Rules.levelOf(clicks: number): number
	for index, level in Config.orb.levels do
		if clicks <= level.clicks[2] then
			return index
		end
	end
	return #Config.orb.levels
end

-- Il livello di un lancio e quante sfere porta.
function Rules.rollLevel(luck: number, sure: boolean, roll: () -> number): (number, number)
	local id = EconomyMath.pickWeighted(Rules.levelOutcomes(luck, sure), roll())
	for index, level in Config.orb.levels do
		if level.id == id then
			local few, many = level.clicks[1], level.clicks[2]
			return index, few + math.floor(roll() * (many - few + 1))
		end
	end
	error("livello sconosciuto")
end

-- Dopo tanti NORMAL di fila il prossimo è almeno LUCKY: quanti ne mancano, 0 se tocca adesso.
function Rules.luckyIn(save: Save): number
	return math.max(Config.orb.pity - save.dry, 0)
end

-- Quando escono le sfere di un viaggio: mai nel cielo del presente, né dopo. L'ultima (le ultime due, da quattro in su) è d'oro: esce sulla via del ritorno.
function Rules.orbs(show: Show, clicks: number): { Orb }
	local orbs: { Orb }, back = {}, Rules.backOrbs(clicks)
	local ahead = clicks - back
	local room = math.min(show.cross, (show.tunnel - show.present) * Config.orb.before) - Config.orb.seconds
	for index = 1, ahead do
		orbs[index] = { at = room * (if ahead == 1 then 0.5 else 0.1 + 0.9 * (index - 1) / (ahead - 1)), gold = false }
	end
	for index = 1, back do
		local wait = (show.back - Config.orb.seconds) * (if back == 1 then 0.5 else index - 1)
		table.insert(orbs, { at = show.tunnel + show.breach + wait, gold = true })
	end
	return orbs
end

function Rules.backOrbs(clicks: number): number
	return if clicks >= 4 then 2 elseif clicks >= 2 then 1 else 0
end

-- Quanto vale un tocco dato `since` secondi dopo che la sfera è comparsa: intero se l'anello è nel verde.
function Rules.orbHit(since: number): number
	local share, green = since / Config.orb.seconds, Config.orb.green
	return if share >= green[1] and share <= green[2] then 1 else Config.orb.late
end

-- Quanto le sfere prese moltiplicano la fortuna del lancio. `caught` conta mezza quella presa fuori tempo.
function Rules.orbLuck(level: number, caught: number, clicks: number?): number
	local clean = clicks ~= nil and clicks >= 2 and caught == clicks
	return (1 + Config.orb.levels[level].luck * caught) * (if clean then Config.orb.perfectSet else 1)
end

-- L'epoca fortunata cambia ogni giorno (UTC) ed è uguale per tutti.
function Rules.hotEra(unixTime: number): number
	return math.floor(unixTime / 86400) % Config.past + 1
end

-- L'evento in corso o il prossimo, se è attivo, e i secondi che mancano alla fine o all'inizio.
-- La stessa coppia id e ora di partenza arriva anche a chi entra a evento iniziato.
local special: Config.Event?
local from, untilTime = 0, 0
local hushed = 0 -- fino a quando l'evento a orario è stato fermato dall'Owner
function Rules.startEvent(id: unknown, now: number): boolean
	local event: Config.Event? = if id == Config.guardianEvent.id then Config.guardianEvent else nil
	for _, item in Config.events do
		if item.id == id then
			event = item
		end
	end
	if not event then
		return false
	end
	special, from = event, now
	untilTime = now + (if event == Config.guardianEvent then Config.guardian.stay else Config.eventTiming.seconds)
	return true
end

-- Ferma ciò che è in corso, a orario o avviato a mano. Falso se non c'era niente.
function Rules.stopEvent(now: number): boolean
	local _, active = Rules.happening(now)
	special = nil
	local _, planned, left = Rules.happening(now) -- sotto quello avviato a mano può essercene uno a orario
	if planned then
		hushed = now + left
	end
	return active
end

-- Un mazzo per ciclo UTC. Le due sfide speciali restano distanziate anche
-- fra cicli. La cache evita di rimescolare durante il disegno della mira.
local deck: { Config.Event } = {}
local cycleAt: number? = nil
local function scheduled(slot: number): Config.Event
	if #Config.events == 1 then
		return Config.events[1]
	end
	local cycle = slot // 9
	if cycleAt ~= cycle then
		local seed = (cycle * 7919 + 173) % 2147483646 + 1
		local function pick(n: number): number
			seed = seed * 48271 % 2147483647
			return 1 + seed % n
		end
		local storm, echo, slow, crack, hour = table.unpack(Config.events)
		local a, b = storm, echo
		if pick(2) == 1 then
			a, b = b, a
		end
		-- Un evento raro in ciascuna finestra, 7-11 slot tra due Crepe.
		local first, second = pick(3) + 1, pick(3) + 5
		local ordinary = if pick(2) == 1 then { slow, a, b, slow, b, a, slow } else { slow, a, slow, b, a, slow, b }
		-- Evita doppioni anche fra l'ultima carta e la prima del ciclo seguente.
		if ordinary[7] == slow then
			ordinary[6], ordinary[7] = ordinary[7], ordinary[6]
		end
		table.insert(ordinary, first, crack)
		table.insert(ordinary, second, hour)
		deck, cycleAt = ordinary, cycle
	end
	return deck[slot % 9 + 1]
end

function Rules.eventAt(unixTime: number): (Config.Event, boolean, number)
	if special and unixTime >= from and unixTime < untilTime then
		return special, true, untilTime - unixTime
	end
	if unixTime < hushed then
		local event, _, left = Rules.eventAt(hushed)
		return event, false, left + hushed - unixTime
	end
	local timing = Config.eventTiming
	local event = scheduled(math.floor(unixTime / timing.every))
	local untilEnd = timing.every - unixTime % timing.every
	local active = untilEnd <= timing.seconds
	return event, active, if active then untilEnd else untilEnd - timing.seconds
end

-- La Tredicesima Ora: da quanti secondi è cominciata, o nil.
function Rules.thirteenth(unixTime: number): number?
	local event, active, left = Rules.eventAt(unixTime)
	return if active and event.id == "thirteen" then Config.eventTiming.seconds - left else nil
end

-- Quanti giri ha fatto la lancetta. Parte poco prima del museo 1 e gira nel verso dei musei; nil se non gira.
function Rules.handTurns(since: number): number?
	local hour = Config.thirteen
	local turns = (since - hour.from) / hour.turn
	return if turns >= 0 and turns <= hour.turns then turns - 0.06 else nil
end

-- Quante volte è già passata sul museo numero `plot`.
function Rules.handPasses(since: number, plot: number): number
	local turns = Rules.handTurns(since)
	return if turns then math.max(math.floor(turns - (plot - 1) / Config.maxPlayers) + 1, 0) else 0
end

-- La lancetta tocca una creatura del recinto a caso, fra quelle che possono migliorare: restituisce quale e il segno nuovo.
-- Se nessuna può, un lancio d'oro. `skip` sono quelle non ancora arrivate.
function Rules.touch(save: Save, roll: () -> number, skip: { [string]: any }): (string?, number)
	local list: { string } = {}
	for _, key in save.pen do
		if save.finds[key].mark < Config.thirteen.top and not skip[key] then
			table.insert(list, key)
		end
	end
	local key = list[math.floor(roll() * #list) + 1]
	if not key then
		save.golden += 1
		return nil, 0
	end
	local find, total = save.finds[key], 0
	for mark = find.mark + 1, Config.thirteen.top do
		total += Config.thirteen.odds[mark]
	end
	local pick, new = roll() * total, find.mark + 1
	while new < Config.thirteen.top and pick >= Config.thirteen.odds[new] do
		pick -= Config.thirteen.odds[new]
		new += 1
	end
	Rules.record(save, key, find.size, new, 0)
	save.lifetime.touched += 1
	return key, new
end

-- Il Guardiano del Tempo: "here" se è qui, "soon" se sta per arrivare, e i secondi che mancano alla fine o all'arrivo.
function Rules.guardianAt(unixTime: number): ("here" | "soon" | nil, number)
	if special and unixTime >= from and unixTime < untilTime then
		return if special == Config.guardianEvent then "here" else nil, untilTime - unixTime
	end
	local guardian = Config.guardian
	local since = (unixTime - guardian.from) % guardian.every
	if since < guardian.stay and unixTime >= hushed then
		return "here", guardian.stay - since
	end
	local left = guardian.every - since
	return if left <= guardian.warn then "soon" else nil, left
end

-- Quello che si annuncia in alto: il Guardiano quando c'è o sta per arrivare, se no l'evento.
function Rules.happening(unixTime: number): (Config.Event, boolean, number)
	local state, left = Rules.guardianAt(unixTime)
	if state then
		return Config.guardianEvent, state == "here", left
	end
	return Rules.eventAt(unixTime)
end

-- Quanto il Guardiano è stato ricacciato, da 0 a 1: come la crepa, si conta chi c'è.
function Rules.guardianShare(points: number, started: number, here: number): number
	return math.min(1, points / (Config.guardian.perPlayer * math.max(1, math.min(started, here))))
end

-- Il premio di chi era sul server quando il Guardiano è caduto. Restituisce i soldi. Da chiamare dopo `settle`.
function Rules.guardianReward(save: Save, friends: number): number
	local cash = math.floor(Rules.income(save, friends) * Config.guardian.seconds)
	Rules.earn(save, cash)
	save.golden += Config.guardian.golden
	save.lifetime.guardians += 1
	return cash
end

-- Quanto è chiusa la crepa, da 0 a 1. Chi entra a metà non la allarga, chi esce la restringe.
function Rules.crackShare(points: number, started: number, here: number): number
	return math.min(1, points / (Config.crack.perPlayer * math.clamp(math.min(started, here), 1, 2)))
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
	return save.allAges or Rules.eraFinds(save, era) > 0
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
	end
	return cash
end

-- Le schegge e i premi stagionali sbloccano bonus per le specie nel recinto.
function Rules.hasPal(save: Save, pal: Config.Pal): boolean
	if pal.look then
		return save.souvenirs[Rules.souvenir(pal)] == true
	end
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

-- Una specie conta una sola volta, anche con più reperti nel recinto.
local byEra: { [number]: { Config.Pal } } = {}
for i, species in Config.pals do
	byEra[i] = { species }
	for _, prize in Config.seasonPals do
		if prize.era == species.era then
			table.insert(byEra[i], prize)
		end
	end
end

local function activePets(save: Save): { Config.Pal }
	local active, seen = {}, {}
	for _, key in save.pen do
		local _, era = Rules.parse(key)
		if era and save.finds[key] and not seen[era] then
			seen[era] = true
			for _, pet in byEra[era] do
				if Rules.hasPal(save, pet) then
					table.insert(active, pet)
				end
			end
		end
	end
	return active
end

-- Solo il bonus migliore per categoria, per mantenere il limite originale.
function Rules.petBonus(save: Save, kind: "cash" | "luck" | "gift"): number
	local best = 0
	for _, pet in activePets(save) do
		if pet.kind == kind then
			best = math.max(best, Rules.palWorth(pet, (Rules.palLevel(save.pals[pet.id] or 0))))
		end
	end
	return best
end

function Rules.trainPen(save: Save, perfect: boolean)
	for _, pet in activePets(save) do
		save.pals[pet.id] = (save.pals[pet.id] or 0) + (if perfect then 2 else 1)
	end
end

-- Dove si trova il cursore, da 0 (in basso) a 1. Dipende solo dall'ora, così server e client vedono lo stesso.
function Rules.cursor(unixTime: number): number
	local event, active = Rules.eventAt(unixTime)
	local sweep = Config.bar.sweep * (if active then event.sweep else 1)
	return 1 - math.abs(1 - (unixTime / sweep) % 2)
end

function Rules.luck(streak: number, hot: boolean, event: number, golden: boolean): number
	return (1 + streak) * (if hot then Config.hotEraLuck else 1) * event * (if golden then Config.goldenLuck else 1)
end

-- La fortuna di un lancio e i PERFECT di fila dopo averlo fatto.
function Rules.throwLuck(save: Save, aim: Aim, unixTime: number, golden: boolean, everyone: unknown?): (number, number)
	local event, active = Rules.eventAt(unixTime)
	local streak = if aim.perfect then math.min(save.streak + 1, Config.maxStreak) else 0
	local hot = Rules.hotEra(unixTime) == aim.era
	return Rules.luck(streak, hot, if active then event.luck else 1, golden) * Rules.stageLuck(aim) * (if aim.frame
		then Config.bar.luck
		else 1) * Rules.boost(save, "luck") * Rules.live.luck * Rules.serverLuck(everyone, unixTime) * (1 + Rules.branch(
		save,
		"luck"
	)) * (1 + Rules.petBonus(save, "luck")) * (1 + Rules.bookPower(save, "luck")),
		streak
end

type Outcome = { id: string, weight: number }

-- Le stesse liste servono al sorteggio e alle probabilità mostrate.
-- `chance` moltiplica il peso di tutto tranne il primo, quello comune.
local function lucky(list: { Outcome }, luck: number, chance: number): { EconomyMath.WeightedOutcome }
	local outcomes = {}
	for index, entry in list do -- più è raro, più la fortuna conta: il primo resta fermo, l'ultimo la prende tutta
		local weight = entry.weight * luck ^ ((index - 1) / (#list - 1)) * (if index > 1 then chance else 1)
		table.insert(outcomes, { id = entry.id, weight = weight })
	end
	return outcomes
end

function Rules.sizeOutcomes(luck: number): { EconomyMath.WeightedOutcome }
	return lucky(Config.sizes :: { any }, luck, Rules.live.size)
end

function Rules.markOutcomes(luck: number): { EconomyMath.WeightedOutcome }
	return lucky(Config.marks :: { any }, luck, Rules.live.mark)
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

-- Sposta un numero del sorteggio dove il segno è almeno `least`: fra quelli rimasti le proporzioni non cambiano.
local function guaranteed(outcomes: { EconomyMath.WeightedOutcome }, unit: number, least: number): number
	local odds, below = EconomyMath.oddsPercent(outcomes), 0
	for index = 1, least - 1 do
		below += odds[outcomes[index].id] / 100
	end
	return below + (1 - below) * (unit * 0.999 + 0.0005) -- mai proprio sul confine
end

function Rules.sureUnit(luck: number, unit: number, least: number): number
	return guaranteed(Rules.markOutcomes(luck), unit, least)
end

function Rules.firstThrow(save: Save): boolean
	return save.lifetime.throws == 0 and save.rebirths + save.paradoxes == 0
end

-- Quale tesoro riemerge, in ogni epoca: il primo è il più comune. Come per le sfere, la fortuna moltiplica tutti gli altri.
function Rules.treasureOutcomes(luck: number): { EconomyMath.WeightedOutcome }
	local boost = 1 + math.max(math.log(luck, 2), 0)
	local outcomes = {}
	for index, object in Config.objects do
		local weight = Config.treasureRarity ^ (1 - index) * (if index > 1 then boost else 1)
		table.insert(outcomes, { id = object.id, weight = weight })
	end
	return outcomes
end

-- "1 su quanti" escono insieme questa taglia, questo segno e, con la sua chiave, questo tesoro: senza fortuna, uguale per tutti.
local rarities: { [number]: number } = {} -- le svuota Rules.tune, che può cambiare i pesi
function Rules.rarity(size: number, mark: number, key: string?): number
	local object = Rules.parse(key) or 0
	local index = object * 10000 + size * 100 + mark
	local known = rarities[index]
	if not known then
		local sizes = EconomyMath.oddsPercent(lucky(Config.sizes :: { any }, 1, 1))
		local marks = EconomyMath.oddsPercent(lucky(Config.marks :: { any }, 1, 1))
		known = 1e4 / (sizes[Config.sizes[size].id] * marks[Config.marks[mark].id])
		if object > 0 then
			known *= 100 / EconomyMath.oddsPercent(Rules.treasureOutcomes(1))[Config.objects[object].id]
		end
		rarities[index] = known
	end
	return known
end

-- Quanto è grande nel mondo: 1 per il più comune, `top` per il più raro (Colossal Eclipse), e cresce con ogni
-- reperto più raro. La radice alza i gradini bassi: un Big o un Amber si devono già vedere.
function Rules.grandeur(size: number, mark: number, top: number?): number
	local common = Rules.rarity(1, 1)
	local share = math.log(Rules.rarity(size, mark) / common)
		/ math.log(Rules.rarity(#Config.sizes, #Config.marks) / common)
	return 1 + ((top or 3) - 1) * math.sqrt(math.max(share, 0))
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
	stamp(save, key, mark)
	save.lifetime[Config.marks[mark].id] = 1
	local find = save.finds[key]
	if not find then
		save.finds[key] = { size = size, mark = mark, copies = copies }
		if #save.pen < Rules.slots(save) and not Rules.exploring(save, key) then -- c'è posto: ci va da sola
			table.insert(save.pen, key)
		end
		empower(save, select(2, Rules.parse(key)) :: number)
		return true
	end
	find.size = math.max(find.size, size)
	find.mark = math.max(find.mark, mark)
	find.copies += copies
	return false
end

-- Quanto danno in tutto i poteri del Libro di un tipo.
function Rules.bookPower(save: Save, kind: string): number
	local total = 0
	for id in save.powers do
		local power = Config.powers[id]
		total += if power.kind == kind then power.amount else 0
	end
	return total
end

function Rules.powerText(id: string): string
	local power = Config.powers[id]
	return string.format(
		Config.powerTexts[power.kind],
		if power.amount < 1 then math.round(power.amount * 100) else power.amount
	)
end

-- Un tasto è già comparso? Nei primi minuti ne arriva uno per volta (Config.unlocks).
function Rules.open(save: Save, name: string): boolean
	return save.rebirths + save.paradoxes > 0 or save.lifetime.throws >= Config.unlocks[name]
end

-- A che punto è il tutorial: 1 lancia, 2 allenati, 3 rilancia, 4 compra la clessidra, 5 finito; nil se non serve.
function Rules.lesson(save: Save): number?
	if save.taught or save.rebirths + save.paradoxes > 0 then
		return nil
	end
	local done, rules = save.lifetime, Config.lessons
	return if save.hourglass > 1 or done.throws >= rules.last
		then 5
		elseif done.throws == 0 then 1
		elseif done.flips < rules.flips then 2
		elseif done.throws == 1 then 3
		else 4
end

-- Il premio di chi finisce il tutorial, una volta sola.
function Rules.graduate(save: Save): boolean
	if Rules.lesson(save) ~= 5 then
		return false
	end
	save.taught = true
	save.golden += Config.lessons.golden
	return true
end

-- Quanti dei primi passi (Config.steps) sono fatti; i primi due li conta il server.
function Rules.step(save: Save): number
	local done = save.lifetime
	local passed = {
		done.throws >= 1,
		done.flips >= Config.lessons.flips,
		done.throws >= 2,
		save.hourglass > 1,
		done.throws >= 5,
		done.discoveries >= 5,
		done.discoveries >= 10,
	}
	if save.rebirths + save.paradoxes > 0 then
		return #Config.steps
	end
	for index = #passed, 1, -1 do -- chi salta un passo lo ha comunque superato
		if passed[index] then
			return index + 2
		end
	end
	return 2
end

-- Un amico arrivato con l'invito di questo giocatore: una volta per amico, fino a Config.invite.most.
function Rules.welcomeGuest(save: Save, guest: unknown): boolean
	if not Rules.friendId(0, guest) then
		return false
	end
	local id, count = tostring(guest), 0
	for _ in save.guests do
		count += 1
	end
	if save.guests[id] or count >= Config.invite.most then
		return false
	end
	save.guests[id] = true
	save.golden += Config.invite.golden
	return true
end

-- La creatura più rara che si ha: a parità, quella che rende di più. `skip`: quelle ancora in volo.
function Rules.star(save: Save, skip: { [string]: any }): string?
	local best: string?, top, worth = nil, 0, 0
	for key, find in save.finds do
		if not skip[key] then
			local rarity, value = Rules.rarity(find.size, find.mark, key), Rules.worth(save, key)
			if rarity > top or rarity == top and (value > worth or value == worth and key < (best or "")) then
				best, top, worth = key, rarity, value
			end
		end
	end
	return best
end

-- Il prossimo aggiornamento e fra quanti secondi arriva; senza uno in programma l'ultimo arrivato, e nil.
function Rules.update(now: number): (typeof(Config.updates[1])?, number?)
	local last
	for _, update in Config.updates do -- in ordine di data
		if update.at > now then
			return update, update.at - now
		end
		last = update
	end
	return last, nil
end

-- I numeri regolabili a distanza: { ["training.flip"] = 1.5 } cambia Config.training.flip. Valgono solo numeri che esistono già,
-- da un decimo a dieci volte quello di partenza; ciò che non c'è più nell'elenco torna com'era.
-- shortcut: i numeri copiati all'avvio in una variabile di modulo non cambiano, se servono si leggono da Config quando si usano.
local tuned: { [string]: { home: any, name: any, value: number } } = {}
function Rules.tune(values: { [string]: any })
	for _, old in tuned do
		old.home[old.name] = old.value
	end
	table.clear(tuned)
	table.clear(rarities)
	for path, value in values do
		local home: any, name: any = nil, nil
		local at: any = Config
		for word in string.gmatch(path, "[^%.]+") do
			home, name = at, tonumber(word) or word
			at = if type(at) == "table" then at[name] else nil
		end
		if type(at) == "number" and type(value) == "number" and at > 0 and value >= at / 10 and value <= at * 10 then
			tuned[path] = { home = home, name = name, value = at }
			home[name] = value
		end
	end
end

function Rules.discoveries(save: Save): number
	local count = 0
	for _ in save.finds do
		count += 1
	end
	return count
end

-- Classifica globale: contano prima i Paradossi, poi le rinascite, poi le scoperte. Un solo intero, come vuole OrderedDataStore.
export type Rank = { userId: number, score: number, name: string }

function Rules.score(save: Save): number
	return save.paradoxes * PARADOX_SCORE + save.rebirths * REBIRTH_SCORE + Rules.discoveries(save)
end

-- Il contrario di score: rinascite, scoperte e Paradossi
function Rules.parseScore(score: number): (number, number, number)
	return score % PARADOX_SCORE // REBIRTH_SCORE, score % REBIRTH_SCORE, score // PARADOX_SCORE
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

-- La classifica di adesso: quella letta, con sopra chi è appena cambiato. A pari merito resta davanti chi c'era.
function Rules.board(read: { Rank }, fresh: { [number]: Rank }): { Rank }
	local list: { Rank } = {}
	local left: { [number]: Rank } = table.clone(fresh)
	local order: { [number]: number } = {}
	for index, rank in read do
		table.insert(list, left[rank.userId] or rank)
		order[rank.userId], left[rank.userId] = index, nil
	end
	for userId, rank in left do
		if rank.score > 0 then
			table.insert(list, rank)
			order[userId] = #read + math.abs(userId)
		end
	end
	table.sort(list, function(a: Rank, b: Rank): boolean
		return if a.score == b.score then order[a.userId] < order[b.userId] else a.score > b.score
	end)
	for index = #list, Config.board.size + 1, -1 do
		list[index] = nil
	end
	return list
end

-- Come si chiama nel salvataggio un ricordo di stagione: "pal_jan" la creatura, "trail_jan" la scia.
function Rules.souvenir(item: any): string
	return `{if item.look then "pal" else "trail"}_{item.id}`
end

-- La fortuna offerta a tutto il server dura fino a `till`.
function Rules.serverLuck(till: unknown, now: number): number
	return if type(till) == "number" and now < till then Config.boost.factor else 1
end

-- Il mese in corso: numero progressivo, tema, secondi alla fine.
function Rules.month(unixTime: number): (number, typeof(Config.season.months[1]), number)
	local date = os.date("!*t", unixTime)
	local last = date.month == 12
	local after = os.time({
		year = date.year + (if last then 1 else 0),
		month = if last then 1 else date.month + 1,
		day = 1,
		hour = 0,
	})
	return date.year * 12 + date.month, Config.season.months[date.month], after - unixTime
end

-- I punti della stagione: ciò che si è fatto da quando è cominciata.
function Rules.seasonPoints(save: Save): number
	local sum = 0
	for _, source in Config.season.points do
		sum += source.points * math.max(0, (save.lifetime[source.id] or 0) - (save.season.base[source.id] or 0))
	end
	return sum
end

-- Quanti premi si sono raggiunti.
function Rules.seasonTier(save: Save): number
	local points, tier = Rules.seasonPoints(save), 0
	while tier < #Config.season.tiers and points >= Config.season.tiers[tier + 1].need do
		tier += 1
	end
	return tier
end

-- L'unica consegna dei premi, di stagione e di ogni giorno. `month`: di chi sono la creatura e la scia.
local function givePrize(save: Save, prize: Config.Prize, month: string, royal: boolean)
	save.golden += prize.golden or 0
	save.presents.spins += prize.spin or 0
	if prize.cash then
		Rules.earn(save, Rules.packCash(save, prize.cash))
	end
	if prize.boost then
		save.boosts.cash = (save.boosts.cash or 0) + Config.boost.seconds
	end
	if prize.pal then
		local id = if royal then `{month}royal` else month
		save.souvenirs[`pal_{id}`] = true
	end
	if prize.trail then
		save.souvenirs[`trail_{month}`] = true
		Rules.wear(save, "trail", month)
	end
end

-- Ritira i premi raggiunti e non ancora dati: tutti, o quelli di una fila fino alla tappa `tier`.
function Rules.claimSeason(save: Save, tier: unknown?, premium: unknown?): { Config.Prize }
	local season, given = save.season, {}
	if season.id == 0 or tier ~= nil and not Config.season.tiers[tier :: number] then
		return given
	end
	local month = Config.season.months[(season.id - 1) % 12 + 1].id
	local reached = math.min(Rules.seasonTier(save), (tier or #Config.season.tiers) :: number)
	local function give(prize: Config.Prize, royal: boolean)
		givePrize(save, prize, month, royal)
		table.insert(given, prize)
	end
	while (tier == nil or premium ~= true) and season.free < reached do
		season.free += 1
		give(Config.season.tiers[season.free].free, false)
	end
	while (tier == nil or premium == true) and season.premium and season.paid < reached do
		season.paid += 1
		give(Config.season.tiers[season.paid].premium, true)
	end
	return given
end

-- Comincia la stagione del mese, se è nuova; quella vecchia prima dà ciò che non è stato ritirato, e qui si dice quanti premi.
function Rules.startSeason(save: Save, now: number): number
	local id = Rules.month(now)
	if save.season.id == id or save.season.id == id + 1 then -- come `startWeek`
		return 0
	end
	local left = #Rules.claimSeason(save)
	local base = {}
	for _, source in Config.season.points do
		base[source.id] = save.lifetime[source.id]
	end
	save.season = { id = id, base = base, free = 0, premium = false, paid = 0 }
	return left
end

-- Un giorno già finito. Gli orologi dei server non sono identici: uno indietro di poco non riapre il giorno prima. Troppo nel futuro
-- è un salvataggio rovinato.
local function over(day: number, today: number): boolean
	return day < today or day > today + 1
end

-- Il tempo giocato oggi. A mezzanotte (UTC) si ricomincia, e i regali pronti ma dimenticati arrivano da soli. Vero se è cambiato giorno.
function Rules.tickGifts(save: Save, seconds: number, today: number): boolean
	local presents = save.presents
	local new = over(presents.day, today)
	if new then
		Rules.claimPlayGifts(save)
		presents.day, presents.seconds, presents.taken = today, 0, 0
	end
	presents.seconds += seconds
	return new
end

-- Un regalo per i minuti giocati: preso, pronto, o i secondi che mancano.
function Rules.playGift(save: Save, index: number): "taken" | "ready" | number
	local gift, presents = Config.gifts.play[index], save.presents
	if not gift or bit32.btest(presents.taken, bit32.lshift(1, index - 1)) then
		return "taken"
	end
	return if presents.seconds >= gift.seconds then "ready" else gift.seconds - presents.seconds
end

-- Ritira il regalo `index`, o tutti quelli pronti.
function Rules.claimPlayGifts(save: Save, index: number?): { Config.Prize }
	local given = {}
	for number, gift in Config.gifts.play do
		if (index == nil or index == number) and Rules.playGift(save, number) == "ready" then
			save.presents.taken += bit32.lshift(1, number - 1)
			givePrize(save, gift.prize, "", false)
			table.insert(given, gift.prize)
		end
	end
	return given
end

-- Il premio del giorno, da 1 a 7, e se si può ritirare. Un giorno saltato si perdona, due riportano al primo.
function Rules.streakDay(save: Save, today: number): (number, boolean)
	local presents = save.presents
	if presents.streak > 0 and not over(presents.claimedDay, today) then
		return presents.streak, false
	end
	local kept = presents.streak > 0 and presents.claimedDay < today and today - presents.claimedDay <= 2
	return if kept then presents.streak % #Config.gifts.streak + 1 else 1, true
end

-- Ritira il premio del giorno, con i lanci d'oro in più dell'Albero e del Libro. Il settimo è lo scrigno.
function Rules.claimStreak(save: Save, today: number, roll: () -> number): { Config.Prize }
	local day, ready = Rules.streakDay(save, today)
	if not ready then
		return {}
	end
	local presents, chest = save.presents, Config.gifts.chest
	presents.streak, presents.claimedDay = day, today
	local prize = table.clone(Config.gifts.streak[day])
	prize.golden = (prize.golden or 0) + Rules.dailyGift(save) - Config.daily.gift
	local given: { Config.Prize } = { prize }
	if day == #Config.gifts.streak then
		presents.chests += 1
		if save.souvenirs[`trail_{chest.trail}`] then
			table.insert(given, chest.again)
		elseif presents.chests >= chest.sure or roll() < chest.chance then
			table.insert(given, { trail = true })
		end
	end
	for _, each in given do
		givePrize(save, each, chest.trail, false)
	end
	return given
end

-- Quanti secondi mancano al giro gratis. Un istante più in là di un giorno intero (più un'ora d'orologio) è rovinato: non blocca.
function Rules.spinWait(save: Save, now: number): number
	local left = save.presents.wheelAt + Config.gifts.wheelEvery - now
	return if left <= 0 or left > Config.gifts.wheelEvery + 3600 then 0 else left
end

-- Quanti giri di ruota si hanno: quello gratis, se è tornato, e quelli vinti o comprati.
function Rules.spins(save: Save, now: number): number
	return save.presents.spins + (if Rules.spinWait(save, now) == 0 then 1 else 0)
end

-- Un giro di ruota: lo spicchio e il premio, o nil senza giri.
function Rules.spin(save: Save, now: number, roll: () -> number): (number?, Config.Prize?)
	local presents = save.presents
	if Rules.spins(save, now) < 1 then
		return nil, nil
	elseif Rules.spinWait(save, now) == 0 then
		presents.wheelAt = now
	else
		presents.spins -= 1
	end
	local outcomes = {}
	for index, slice in Config.gifts.wheel do
		outcomes[index] = { id = tostring(index), weight = slice.weight }
	end
	local index = tonumber(EconomyMath.pickWeighted(outcomes, roll())) :: number
	local prize = Config.gifts.wheel[index].prize
	if prize.pal and save.souvenirs.pal_peacock then
		prize = Config.gifts.wheelAgain
	end
	givePrize(save, prize, "peacock", false)
	return index, prize
end

-- Quanto moltiplica adesso un potenziamento comprato.
function Rules.boost(save: Save, kind: string): number
	return if (save.boosts[kind] or 0) > 0 then Config.boost.factor else 1
end

-- Il tempo passa solo giocando. Vero se un potenziamento è appena finito: prima si accreditano i soldi fatti fin lì.
function Rules.tickBoosts(save: Save, seconds: number, settle: () -> ()): boolean
	local ended = false
	for kind, left in table.clone(save.boosts) do
		if left > 0 and left <= seconds then
			settle()
			ended = true
		end
		save.boosts[kind] = math.max(0, left - seconds)
	end
	return ended
end

-- I soldi di un pacco, senza contare il potenziamento acceso: il prezzo vale lo stesso in ogni momento.
function Rules.packCash(save: Save, seconds: number): number
	return math.max(Config.boost.least, math.floor(Rules.income(save, 0) / Rules.boost(save, "cash") * seconds))
end

-- Prenderlo adesso non darebbe niente: c'è già, o i suoi lanci in più ci sono già tutti per un'altra via.
function Rules.has(save: Save, product: Config.Product): boolean
	local pass = product.pass
	if not pass then
		return product.season == true and save.season.premium
	end
	return Rules.owns(save, pass)
		or (pass == "hand4" or pass == "hand5") and Rules.owns(save, "hands")
		or pass == "hands" and Rules.owns(save, "hand4") and Rules.owns(save, "hand5")
end

-- Consegna un acquisto, suo o ricevuto in regalo. Chi ha già quella cosa riceve il suo prezzo in soldi del gioco. Falso se quella ricevuta è già stata consegnata.
function Rules.deliver(save: Save, product: Config.Product, receipt: string): boolean
	if table.find(save.receipts, receipt) then
		return false
	end
	Rules.noteReceipt(save, receipt)
	if Rules.has(save, product) then
		Rules.earn(save, Rules.packCash(save, product.price * Config.boost.worth))
	elseif product.boost then
		save.boosts[product.boost] = (save.boosts[product.boost] or 0) + Config.boost.seconds
	elseif product.income then
		Rules.earn(save, Rules.packCash(save, product.income))
	elseif product.spins then
		save.presents.spins += product.spins
	elseif product.season then
		save.season.premium = true
	elseif product.pass then
		save.given[product.pass] = true
		Rules.welcomePass(save, product.pass)
	end
	return true
end

-- Fortuna, lanci in più, lanci d'oro (nella Premium) e giri di ruota: probabilità a pagamento. Dove la legge le limita non si vendono né si regalano.
function Rules.paidLuck(product: Config.Product): boolean
	return product.boost == "luck"
		or product.everyone == true
		or product.season == true
		or product.spins ~= nil
		or product.pass ~= nil and string.sub(product.pass, 1, 4) == "hand"
end

function Rules.noteReceipt(save: Save, receipt: string)
	table.insert(save.receipts, receipt)
	while #save.receipts > 100 do
		table.remove(save.receipts, 1)
	end
end

-- Moltiplicatore di tutto il museo: scoperte, amici nel server e rinascite.
function Rules.multiplier(save: Save, friends: number): number
	return (1 + Config.discoveryBonus * Rules.discoveries(save))
		* (1 + Rules.petBonus(save, "cash"))
		* (1 + Rules.bookPower(save, "cash"))
		* (1 + save.pageCash)
		* (1 + Config.friendBonus * friends)
		* (1 + Config.rebirth.cashBonus * save.rebirths)
		* (1 + Config.paradox.cashBonus * save.paradoxes)
		* (if Rules.owns(save, "vip") then Config.vip.cash else 1)
		* (if Rules.owns(save, "cash2") then 2 else 1)
		* Rules.boost(save, "cash")
end

-- Le stelle di Maestria di un oggetto, e quanti lanci mancano alla prossima (nil con tutte).
function Rules.stars(save: Save, objectId: string): (number, number?)
	local throws = save.mastery[objectId] or 0
	for star, need in Config.mastery.throws do
		if throws < need then
			return star - 1, need - throws
		end
	end
	return #Config.mastery.throws, nil
end

function Rules.starCash(save: Save, objectId: string): number
	return 1 + Config.mastery.cash * Rules.stars(save, objectId)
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
	for _, key in eraKeys[era] do
		count += if save.finds[key] then 1 else 0
	end
	return count
end

-- Vero se quel tesoro è già nel museo, in qualunque epoca.
function Rules.hasTreasure(save: Save, object: number): boolean
	for _, keys in eraKeys do
		if save.finds[keys[object]] then
			return true
		end
	end
	return false
end

-- Quanto si moltiplicano i soldi di un'epoca con `count` reperti diversi.
function Rules.setBonus(count: number): number
	return Config.set.bonus ^ (count // Config.set.every)
end

-- Quanto rende una creatura nel recinto, prima dei moltiplicatori.
function Rules.worth(save: Save, key: string): number
	local objectIndex, era = Rules.parse(key)
	local find = save.finds[key]
	if not objectIndex or not era or not find then
		return 0
	end
	return Rules.findIncome(objectIndex, era, find)
		* Rules.setBonus(Rules.eraFinds(save, era))
		* Rules.starCash(save, Config.objects[objectIndex].id)
end

function Rules.slots(save: Save): number
	return math.max(save.slots, Config.pen.free)
		+ (if Rules.owns(save, "vip") then Config.vip.slots else 0)
		+ (if Rules.owns(save, "starter") then Config.starter.slots else 0)
		+ Rules.bookPower(save, "slot")
end

-- Quanto le creature nel recinto si aiutano a vicenda: 1 senza nessuna.
function Rules.penBoost(save: Save): number
	local boost = 1
	for _, key in save.pen do
		boost += Config.pen.boost[save.finds[key].mark]
	end
	return boost
end

function Rules.income(save: Save, friends: number): number
	local total = 0
	for _, key in save.pen do
		total += Rules.worth(save, key)
	end
	return total * Rules.penBoost(save) * Rules.multiplier(save, friends)
end

-- Toglie dal recinto chi non c'è più e chi non ci sta.
function Rules.tidyPen(save: Save)
	local kept: { string } = {}
	for _, key in if type(save.pen) == "table" then save.pen else {} do
		local here = save.finds[key] and not table.find(kept, key) and not Rules.exploring(save, key)
		if here and #kept < Rules.slots(save) then
			table.insert(kept, key)
		end
	end
	save.pen = kept
end

type Candidate = { key: string, worth: number, boost: number }
-- Le creature che insieme rendono di più. Vero se il recinto è cambiato.
function Rules.equipBest(save: Save): boolean
	local all: { Candidate } = {}
	for key, find in save.finds do
		if Rules.exploring(save, key) then
			continue
		end
		table.insert(all, { key = key, worth = Rules.worth(save, key), boost = Config.pen.boost[find.mark] })
	end
	table.sort(all, function(a: Candidate, b: Candidate)
		return if a.worth == b.worth then a.key < b.key else a.worth > b.worth
	end)
	local room = math.min(Rules.slots(save), #all)
	local sum, boost = 0, 1
	for index = 1, room do
		sum += all[index].worth
		boost += all[index].boost
	end
	for inside = room, 1, -1 do -- una che rende poco cede il posto a chi aiuta di più tutte le altre
		for outside = room + 1, #all do
			local old, new = all[inside], all[outside]
			local nextSum, nextBoost = sum - old.worth + new.worth, boost - old.boost + new.boost
			if nextSum * nextBoost > sum * boost then
				all[inside], all[outside] = new, old
				sum, boost = nextSum, nextBoost
			end
		end
	end
	local before = table.concat(save.pen, " ")
	save.pen = {}
	for index = 1, room do
		save.pen[index] = all[index].key
	end
	return table.concat(save.pen, " ") ~= before
end

-- Mette o toglie una creatura. Falso se non c'è posto.
function Rules.equip(save: Save, key: unknown): boolean
	if type(key) ~= "string" or not save.finds[key] or save.pending or Rules.exploring(save, key) then
		return false
	end
	local place = table.find(save.pen, key)
	if place then
		table.remove(save.pen, place)
	elseif #save.pen < Rules.slots(save) then
		table.insert(save.pen, key)
	else
		return false
	end
	return true
end

-- Il prezzo del prossimo posto; nil se ci sono tutti.
function Rules.slotPrice(save: Save): number?
	local slots, pen = math.max(save.slots, Config.pen.free), Config.pen -- quelli dei pass non rincarano gli altri
	return if slots < pen.most then pen.price * pen.growth ^ (slots - pen.free) else nil
end

-- Quanto valgono le copie in più: di tutte le creature fuori dal recinto, o solo di `key`.
function Rules.extras(save: Save, key: string?): (number, number)
	local count, cash = 0, 0
	for each, find in save.finds do
		if find.copies > 1 and (if key then each == key else not table.find(save.pen, each)) then
			local alone = Rules.worth(save, each) / (1 + Config.copyBonus * (find.copies - 1))
			count += find.copies - 1
			cash += (find.copies - 1) * alone * Rules.multiplier(save, 0) * Config.pen.sell
		end
	end
	return count, math.floor(cash)
end

-- Vende le copie in più: di ogni creatura ne resta sempre una. Restituisce quanto ha reso.
function Rules.sell(save: Save, key: unknown): number
	if save.pending or key ~= nil and (type(key) ~= "string" or not save.finds[key]) then
		return 0
	end
	local _, cash = Rules.extras(save, key :: string?)
	for each, find in save.finds do
		if if key ~= nil then each == key else not table.find(save.pen, each) then
			find.copies = 1
		end
	end
	Rules.earn(save, cash)
	return cash
end

-- Il nome della creatura: ciò che porta e chi è. "Crown Mouse"
function Rules.creatureName(key: string): string
	local objectIndex, era = Rules.parse(key)
	return if objectIndex and era then `{Config.objects[objectIndex].name} {Config.pals[era].species}` else ""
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

-- Il reset conserva acquisti, ricevute e registri: nessun premio si può incassare due volte.
local function resetProgress(save: Save, now: number)
	local fresh = Rules.newSave()
	fresh.owned, fresh.given, fresh.gifts = save.owned, save.given, save.gifts
	fresh.presents = save.presents
	fresh.receipts, fresh.intents, fresh.boosts = save.receipts, save.intents, save.boosts
	fresh.souvenirs, fresh.season = save.souvenirs, save.season
	fresh.season.base = {}
	fresh.settings, fresh.history, fresh.codes = save.settings, save.history, save.codes
	fresh.guests, fresh.inviter = save.guests, save.inviter
	fresh.daily.day = save.daily.day
	fresh.week.week, fresh.week.paid = save.week.week, save.week.paid
	fresh.lastSeen, fresh.nextVisit = now, now + Config.visitor.first
	Rules.repair(fresh)
	table.clear(save)
	for key, value in fresh :: any do
		(save :: any)[key] = value
	end
end

-- Reset completo dell'Owner (DATA RESET): il salvataggio diventa quello di chi entra per la prima volta.
local function wipeProgress(save: Save, now: number)
	local fresh = Rules.newSave()
	fresh.receipts = save.receipts -- Roblox può ripetere una ricevuta già consegnata
	fresh.lastSeen, fresh.nextVisit = now, now + Config.visitor.first
	Rules.repair(fresh)
	table.clear(save)
	for key, value in fresh :: any do
		(save :: any)[key] = value
	end
end

local function indexOf(value: unknown, count: number): number?
	return if type(value) == "number" and value >= 1 and value <= count and value % 1 == 0 then value else nil
end

-- Solo scelte di catalogo: importi e limiti dipendono dal museo di chi riceve.
function Rules.grant(
	save: Save,
	now: number,
	friends: number,
	action: string,
	a: unknown?,
	b: unknown?,
	c: unknown?
): (boolean, string?)
	if save.pending or action ~= "find" and (b ~= nil or c ~= nil) then
		return false, nil
	end
	local key: string?
	-- La fortuna personale dura secondi di gioco, come i potenziamenti comprati.
	if action == "luck" and a ~= 900 and a ~= 3600 and a ~= 14400 then
		return false, nil
	end
	if action == "find" then
		local object, era, mark = indexOf(a, #Config.objects), indexOf(b, #Config.eras), indexOf(c, #Config.marks)
		if not object or not era or not mark then
			return false, nil
		end
		key = Rules.key(Config.objects[object].id, Config.eras[era].id)
	elseif action == "cash" then
		if a ~= 10 and a ~= 1000 and a ~= 1e6 then
			return false, nil
		end
	elseif
		(a ~= nil and action ~= "luck")
		or not (
			action == "golden"
			or action == "force"
			or action == "ages"
			or action == "trails"
			or action == "glasses"
			or action == "reset"
			or action == "wipe"
			or action == "pen"
			or action == "luck"
		)
	then
		return false, nil
	end
	Rules.settle(save, now, friends)
	if key then
		Rules.record(save, key, 1, c :: number, 1)
		Rules.recordBest(save, key, Rules.rarity(1, c :: number, key))
	elseif action == "cash" then
		local cash = EconomyMath.sanitizeAmount(Rules.packCash(save, 1) * (a :: number))
		if save.cash + cash < math.huge and save.lifetime.cash + cash < math.huge then
			Rules.earn(save, cash)
		end
	elseif action == "golden" then
		save.golden += 10
	elseif action == "force" or action == "ages" then
		local most = Config.force.last - Config.force.start
		local gain = if action == "ages" then most else math.ceil(100 * Rules.sand(save))
		save.force = math.max(save.force, math.min(most, save.force + gain))
		save.allAges = save.allAges or action == "ages"
		save.crossed = save.crossed or action == "ages"
	elseif action == "glasses" then
		save.hourglass = #Config.hourglasses
	elseif action == "trails" then
		save.allTrails = true
		for _, item in Config.styles.trail do
			save.trails[item.id] = true
		end
	elseif action == "pen" then
		-- Tutti i pet del gioco, al massimo: ogni oggetto in ogni epoca, taglia e segno massimi.
		-- Poi si aprono tutti i posti del recinto e si scelgono le migliori.
		for _, object in Config.objects do
			for _, era in Config.eras do
				local findKey = Rules.key(object.id, era.id)
				Rules.record(save, findKey, #Config.sizes, #Config.marks, if save.finds[findKey] then 0 else 1)
				Rules.recordBest(save, findKey, Rules.rarity(#Config.sizes, #Config.marks, findKey))
			end
		end
		save.slots = math.max(save.slots, Config.pen.most)
		Rules.equipBest(save)
	elseif action == "luck" then
		save.boosts["luck"] = math.min(604800, (save.boosts["luck"] or 0) + (a :: number))
	elseif action == "wipe" then
		wipeProgress(save, now)
	else
		resetProgress(save, now)
	end
	return true, key
end

-- Accredita il tempo passato dall'ultima chiamata. Chiamala prima di ogni modifica al salvataggio.
function Rules.settle(save: Save, now: number, friends: number)
	Rules.earn(save, math.max(0, now - save.lastSeen) * Rules.income(save, friends) * Rules.live.cash)
	save.lastSeen = now
end

-- Al rientro: paga il tempo da spento e restituisce quanto.
function Rules.settleOffline(save: Save, now: number): number
	local earned = 0
	if save.lastSeen > 0 then
		local offline, roots = Config.offline, Rules.branch(save, "roots")
		earned = EconomyMath.offlineIncome(
			now - save.lastSeen,
			Rules.income(save, 0) / Rules.boost(save, "cash"),
			offline.maxHours + offline.rootHours * roots + Rules.bookPower(save, "hours"),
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

-- La prossima clessidra: si comprano in ordine.
function Rules.buyHourglass(save: Save): boolean
	local new = Config.hourglasses[save.hourglass + 1]
	if not new or not spend(save, new.price) then
		return false
	end
	save.hourglass += 1
	return true
end

function Rules.buySlot(save: Save): boolean
	local price = Rules.slotPrice(save)
	if not price or not spend(save, price) then
		return false
	end
	save.slots = math.max(save.slots, Config.pen.free) + 1
	local best: string?, worth: number = nil, 0 -- il posto nuovo non resta vuoto
	for key in save.finds do
		local each = Rules.worth(save, key)
		if each > worth and not table.find(save.pen, key) and not Rules.exploring(save, key) then
			best, worth = key, each
		end
	end
	if best then
		table.insert(save.pen, best)
	end
	return true
end

-- Una scia comprata si indossa subito.
function Rules.buyTrail(save: Save, id: unknown): boolean
	local item = Rules.style("trail", id)
	if not item or Rules.styleOpen(save, item) or not spend(save, item.price or math.huge) then
		return false
	end
	save.trails[item.id] = true
	return Rules.wear(save, "trail", item.id)
end

-- Il prezzo del prossimo posto del lancio; nil se con i soldi non se ne comprano più.
function Rules.handPrice(save: Save): number?
	return Config.hands.prices[save.hands]
end

function Rules.buyHand(save: Save): boolean
	local price = Rules.handPrice(save)
	if not price or not spend(save, price) then
		return false
	end
	save.hands += 1
	return true
end

-- Lancia tutto ciò che è uscito dalla sacca nell'epoca `era` e prepara il giro dopo. Il primo della lista è il
-- destinatario delle sfere: una scoperta, e fra le scoperte la più rara.
function Rules.release(
	save: Save,
	era: number,
	luck: number,
	copies: number,
	roll: () -> number,
	best: boolean?
): { Roll }
	local rolls: { Roll } = {}
	local hero = 1
	for index = 1, Rules.hands(save) do
		local object = EconomyMath.pickWeighted(Rules.treasureOutcomes(luck), roll())
		local units = { roll(), roll() }
		if index == 1 and Rules.firstThrow(save) then
			units[1] = guaranteed(Rules.sizeOutcomes(luck), units[1], Config.firstSize)
			units[2] = Rules.sureUnit(luck, units[2], Config.firstMark)
			object = Config.objects[1].id
		end
		-- Tiro dell'Owner (sezione THROW): il primo oggetto è il più forte del gioco, tutti al massimo.
		if best then
			units = { 1, 1 } -- le sfere ri-sorteggiano con gli stessi numeri: restano al massimo
		end
		local objectId = if best and index == 1 then Config.objects[#Config.objects].id else object
		local size, mark = Rules.rollSize(luck, units[1]), Rules.rollMark(luck, units[2])
		if best then
			size, mark = #Config.sizes, #Config.marks
		end
		local key = Rules.key(objectId, Config.eras[era].id)
		local rarity = Rules.rarity(size, mark, key)
		save.mastery[objectId] = (save.mastery[objectId] or 0) + 1
		Rules.recordBest(save, key, rarity)
		local isNew = Rules.record(save, key, size, mark, copies)
		rolls[index] =
			{ object = objectId, key = key, size = size, mark = mark, rarity = rarity, isNew = isNew, units = units }
		local current = rolls[hero]
		if not best and (isNew and not current.isNew or isNew == current.isNew and rarity > current.rarity) then
			hero = index
		end
	end
	rolls[1], rolls[hero] = rolls[hero], rolls[1]
	return rolls
end

-- I lanci d'oro che il premio del giorno dà almeno.
function Rules.dailyGift(save: Save): number
	return Config.daily.gift + Rules.branch(save, "fruit") + Rules.bookPower(save, "golden")
end

-- Quanto valgono in più i regali dei visitatori.
function Rules.giftBonus(save: Save): number
	return 1 + Rules.branch(save, "shade") + Rules.petBonus(save, "gift") + Rules.bookPower(save, "gift")
end

-- Se è un giorno nuovo: missioni da capo e i soldi del VIP. I lanci d'oro si ritirano con il premio del giorno (claimStreak).
function Rules.startDay(save: Save, now: number): boolean
	local today = now // 86400
	if save.daily.day == today then
		return false
	end
	save.daily = { day = today, counts = {} }
	Rules.earn(save, Rules.vipGift(save))
	return true
end

-- I soldi che un VIP trova ogni giorno.
function Rules.vipGift(save: Save): number
	return if Rules.owns(save, "vip") then math.floor(Rules.income(save, 0) * Config.vip.gift) else 0
end

-- Roblox ha detto se un pass è attivo adesso. Chi lo riceve indossa subito la sua scia; chi lo perde torna com'era.
-- `forever` è falso nelle prove gratuite: lì niente regali che restano. Vero se è cambiato qualcosa.
function Rules.setPass(save: Save, id: string, active: boolean, forever: boolean): boolean
	local had = Rules.owns(save, id)
	save.owned[id] = if active then true else nil
	local has = Rules.owns(save, id) -- chi l'ha avuto in regalo non lo perde
	local changed = had ~= has
	if changed and has then
		Rules.welcomePass(save, id)
	elseif changed then
		for _, trail in Config.passTrails do
			if trail.pass == id and save.style.trail == trail.id then
				save.style.trail = "auto"
			end
		end
		Rules.tidyPen(save)
	end
	return if active and forever then Rules.starterGift(save, id) or changed else changed
end

-- Un pass appena arrivato: si indossa subito la sua scia, e il recinto usa i posti nuovi.
function Rules.welcomePass(save: Save, id: string)
	for _, trail in Config.passTrails do
		if trail.pass == id then
			Rules.wear(save, "trail", trail.id)
		end
	end
	Rules.tidyPen(save)
	if save.given[id] then
		Rules.starterGift(save, id)
	end
end

-- I soldi dei pacchetti (STARTER e WELCOME): una volta sola, comprati o regalati.
function Rules.starterGift(save: Save, id: string): boolean
	local pack = if id == "starter" then Config.starter elseif id == "welcome" then Config.welcome else nil
	if not pack or save.gifts[id] then
		return false
	end
	save.gifts[id] = true
	Rules.earn(save, math.max(pack.cash, math.floor(Rules.income(save, 0) * pack.income)))
	return true
end

-- Un codice regalo scritto a mano: maiuscole e spazi non contano. Vale una volta sola per giocatore, per sempre.
-- Restituisce i lanci d'oro, o perché no.
function Rules.redeem(save: Save, text: string, codes: { [string]: number }): (number?, string)
	local code = string.upper((string.gsub(text, "%s", "")))
	local reward = codes[code]
	if not reward then
		return nil, "Hmm, that code doesn't work"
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
			stats.missions += 1
			table.insert(finished, mission)
		end
	end
	return finished
end

-- L'aspetto del museo dopo tante rinascite, e quello che verrà (nil se è l'ultimo).
function Rules.museum(rebirths: number): (number, Config.MuseumLook?)
	local now = 1
	for index, look in Config.museumLooks do
		now = if rebirths >= look.from then index else now
	end
	return now, Config.museumLooks[now + 1]
end

-- Quante scoperte servono per la prossima rinascita.
function Rules.rebirthFinds(rebirths: number): number
	local rebirth = Config.rebirth
	return math.min(rebirth.firstFinds + rebirth.moreFinds * rebirths, #Config.objects * #Config.eras)
end

-- Da capo: resta solo ciò che è per sempre.
local function startOver(save: Save)
	save.allAges = false
	-- Il bonus dipende dalla scia migliore posseduta, non solo da quella visibile.
	-- Rimuovi anche lo sblocco di prova dell'Owner. Pass e ricordi restano validi.
	save.trails, save.allTrails = {}, false
	if not Rules.wear(save, "trail", save.style.trail) then
		save.style.trail = "auto"
	end
	save.cash, save.force, save.hourglass = 0, 0, 1
	save.finds, save.pen = {}, {}
end

function Rules.rebirth(save: Save): boolean
	if Rules.discoveries(save) < Rules.rebirthFinds(save.rebirths) then
		return false
	end
	save.rebirths += 1
	save.lifetime.rebirths = math.max(save.lifetime.rebirths + 1, save.rebirths)
	startOver(save)
	return true
end

-- Le rinascite che servono per il prossimo Paradosso.
function Rules.paradoxNeed(paradoxes: number): number
	return Config.paradox.first + Config.paradox.more * paradoxes
end

-- Il Paradosso: come una rinascita, ma si perdono anche le rinascite e l'Albero del Tempo.
function Rules.paradox(save: Save): boolean
	if save.rebirths < Rules.paradoxNeed(save.paradoxes) then
		return false
	end
	save.paradoxes += 1
	save.rebirths, save.tree = 0, {}
	for _, voyage in save.voyages do -- chi è in viaggio viene da una vita che non torna più
		voyage.life += PARADOX_SCORE
	end
	startOver(save)
	return true
end

-- Quale cielo sta dietro al museo: 0 senza Paradossi.
function Rules.sky(paradoxes: number): number
	return math.min(paradoxes, #Config.paradox.skies)
end

-- Si riceve solo ciò che si potrebbe già lanciare: niente regali che saltano il gioco.
function Rules.canReceive(save: Save, key: string): boolean
	local objectIndex, era = Rules.parse(key)
	return objectIndex ~= nil and era ~= nil and Rules.reached(save, era)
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
	stamp(save, key :: string, find.mark)
	return true
end

-- Seppellisce un reperto: esce dal museo, con tutte le sue copie, finché non si scava.
function Rules.bury(save: Save, key: unknown, now: number): boolean
	local find = if type(key) == "string" then save.finds[key] else nil
	if not find or find.mark >= Config.capsule.top or save.capsule or save.pending then
		return false
	end
	save.finds[key :: string] = nil
	Rules.tidyPen(save)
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

-- Le Spedizioni. Quante ne possono essere fuori insieme.
function Rules.posts(save: Save): number
	local open = 0
	for _, rebirths in Config.voyages.posts do
		open += if Rules.opened(save, rebirths) then 1 else 0
	end
	return open
end

-- Vero se la creatura è in viaggio: fino al ritorno non sta nel recinto. Una rinascita ricomincia da creature nuove.
function Rules.exploring(save: Save, key: string): boolean
	for _, voyage in save.voyages do
		if voyage.key == key and voyage.life == save.rebirths then
			return true
		end
	end
	return false
end

-- Quante volte la fortuna, per i ritrovamenti di quel viaggio con quell'esploratore.
function Rules.voyageLuck(trip: number, size: number, mark: number): number
	local config = Config.voyages
	return config.trips[trip].luck * (1 + config.size * (size - 1) + config.mark * (mark - 1))
end

-- I soldi che un viaggio porterebbe adesso.
function Rules.voyageCash(save: Save, trip: number): number
	return math.floor(Rules.income(save, 0) * 60 * Config.voyages.trips[trip].minutes)
end

function Rules.explore(save: Save, key: unknown, era: unknown, trip: unknown, now: number): boolean
	local find = if type(key) == "string" then save.finds[key] else nil
	if
		not find
		or save.pending
		or type(era) ~= "number"
		or not Config.eras[era]
		or type(trip) ~= "number"
		or not Config.voyages.trips[trip]
		or #save.voyages >= Rules.posts(save)
		or Rules.exploring(save, key :: string)
		or not Rules.reached(save, era)
	then
		return false
	end
	table.insert(save.voyages, {
		key = key :: string,
		size = find.size,
		mark = find.mark,
		era = era,
		trip = trip,
		at = now,
		life = save.rebirths,
	})
	Rules.tidyPen(save)
	return true
end

-- I secondi che mancano al ritorno: 0 se è tornata.
function Rules.voyageLeft(voyage: Voyage, now: number): number
	local long = Config.voyages.trips[voyage.trip].hours * 3600
	return math.clamp(voyage.at + long - now, 0, long)
end

-- Vero se il forziere si può aprire: dopo una rinascita aspetta che si arrivi di nuovo a quell'epoca.
function Rules.voyageReady(save: Save, voyage: Voyage, now: number): boolean
	return Rules.voyageLeft(voyage, now) <= 0 and Rules.reached(save, voyage.era)
end

-- Apre il forziere della spedizione numero `index`, partita a `at`: un doppio tocco non ne apre due. `roll` dà numeri da 0 a 1.
function Rules.unpack(save: Save, index: unknown, at: unknown, now: number, roll: () -> number): (Chest?, Voyage?)
	local voyage = if type(index) == "number" then save.voyages[index] else nil
	if not voyage or voyage.at ~= at or save.pending or not Rules.voyageReady(save, voyage, now) then
		return nil, nil
	end
	local trip, luck = Config.voyages.trips[voyage.trip], Rules.voyageLuck(voyage.trip, voyage.size, voyage.mark)
	local chest: Chest = { cash = Rules.voyageCash(save, voyage.trip), golden = trip.golden, finds = {} }
	table.remove(save.voyages, index :: number)
	save.lifetime.voyages += 1
	save.golden += chest.golden
	Rules.earn(save, chest.cash)
	for number = 1, trip.finds do
		local object, units = EconomyMath.pickWeighted(Rules.treasureOutcomes(luck), roll()), { roll(), roll() }
		local size, mark = Rules.rollSize(luck, units[1]), Rules.rollMark(luck, units[2])
		local key = Rules.key(object, Config.eras[voyage.era].id)
		local rarity = Rules.rarity(size, mark, key)
		Rules.recordBest(save, key, rarity)
		local isNew = Rules.record(save, key, size, mark, 1)
		chest.finds[number] =
			{ object = object, key = key, size = size, mark = mark, rarity = rarity, isNew = isNew, units = units }
	end
	table.sort(chest.finds, function(a: Roll, b: Roll)
		return a.rarity < b.rarity -- la più rara esce per ultima
	end)
	return chest, voyage
end

-- Cosa vuole vedere un visitatore: sempre qualcosa che si può ottenere adesso. `which` e `what` vanno da 0 a 1.
function Rules.wish(save: Save, which: number, what: number): Wish
	local owned = {}
	for index in Config.objects do -- i tesori più comuni, e quelli che ha già trovato: mai uno impossibile
		if index <= Config.wishCommon or Rules.hasTreasure(save, index) then
			table.insert(owned, index)
		end
	end
	local eras = Rules.farthest(save)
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
		if pending and pending.rise then
			rise(save)
		end
		return
	end
	save.lifetime.trades += 1
	local gave: { [string]: Find } = {}
	for _, key in pending.give do
		gave[key] = save.finds[key]
		save.finds[key] = nil
	end
	Rules.tidyPen(save)
	if pending.rise then
		rise(save)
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

-- Un potenziamento dell'Owner. `at` è quando è stato deciso: fra due decisioni vale la più recente, così un messaggio doppio o in
-- ritardo non cambia nulla. `factor` 1: fermato.
export type Buff = {
	kind: string,
	factor: number,
	at: number,
	ends: number,
	by: number,
	name: string,
	role: string,
	all: boolean,
}

local buffKinds: { [string]: any } = {}
for _, kind in Config.buffs do
	buffKinds[kind.id] = kind
end

function Rules.buffKind(id: unknown): typeof(Config.buffs[1])?
	return if type(id) == "string" then buffKinds[id] else nil
end

-- Quanto e per quanti minuti: solo numeri interi, entro i limiti di quel potenziamento.
function Rules.buffAllowed(id: unknown, factor: unknown, minutes: unknown): boolean
	local kind = Rules.buffKind(id)
	return kind ~= nil
		and type(factor) == "number"
		and factor % 1 == 0
		and factor >= 2
		and factor <= kind.most
		and type(minutes) == "number"
		and minutes % 1 == 0
		and minutes >= 1
		and minutes <= Config.buffMinutes
end

-- Ciò che arriva da un altro server si controlla come ciò che arriva da un giocatore.
function Rules.buffValid(buff: any, now: number): boolean
	return type(buff) == "table"
		and type(buff.at) == "number"
		and buff.at <= now + 60 -- un orologio appena avanti
		and type(buff.ends) == "number"
		and buff.ends - buff.at <= Config.buffMinutes * 60
		and type(buff.by) == "number"
		and type(buff.name) == "string"
		and #buff.name <= 100
		and (buff.role == "OWNER" or buff.role == "ADMIN")
		and (buff.factor == 1 and Rules.buffKind(buff.kind) ~= nil or Rules.buffAllowed(buff.kind, buff.factor, 1))
end

function Rules.buffNewer(old: Buff?, new: Buff): boolean
	return not old or new.at > old.at
end

function Rules.buffFactor(buff: Buff?, now: number): number
	return if buff and now < buff.ends then buff.factor else 1
end

-- Come viaggia in un attributo di workspace; vuoto se è finito.
function Rules.writeBuff(buff: Buff, now: number): string
	return if Rules.buffFactor(buff, now) > 1
		then `{buff.kind},{buff.factor},{buff.at},{buff.ends},{buff.by},{buff.role},{if buff.all then 1 else 0},{buff.name}`
		else ""
end

function Rules.readBuff(text: unknown): Buff?
	if type(text) ~= "string" then
		return nil
	end
	local kind, factor, at, ends, by, role, all, name =
		string.match(text, "^(%a+),(%d+),([%d.]+),([%d.]+),(%-?%d+),(%a+),([01]),(.*)$")
	if not kind then
		return nil
	end
	return {
		kind = kind :: string,
		factor = tonumber(factor) :: number,
		at = tonumber(at) :: number,
		ends = tonumber(ends) :: number,
		by = tonumber(by) :: number,
		role = role :: string,
		all = all == "1",
		name = name :: string,
	}
end

-- Cosa può fare chi: un aiutante solo ciò che è scritto qui, e solo nel suo server. Tutto il resto è dell'Owner.
local HELPER = {
	message = true,
	countdown = true,
	vfx = true,
	kick = true,
	freeze = true,
	unfreeze = true,
	go = true,
	bring = true,
}
function Rules.staffMay(role: string?, action: unknown, all: unknown): boolean
	return role == "OWNER" or role == "ADMIN" and type(action) == "string" and HELPER[action] == true and all ~= true
end

return Rules
