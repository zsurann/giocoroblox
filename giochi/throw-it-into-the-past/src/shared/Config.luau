--!strict
-- Tutti i numeri del gioco. Niente tipi Roblox, così Lune lo può caricare.

export type Object = { id: string, name: string, income: number }
export type Era = {
	id: string,
	name: string,
	from: number,
	to: number,
	income: number,
	color: string,
	force: number,
}
export type Event = {
	stars: number,
	id: string,
	name: string,
	text: string,
	color: string,
	luck: number,
	copies: number, -- reperti per lancio
	sweep: number, -- quanto rallenta il cursore
}
export type Size = { id: string, weight: number, income: number, scale: number, color: string }
export type Mark = { id: string, weight: number, income: number, color: string }
export type Mission = { id: string, text: string, goal: number }

local Config = {}

-- I tesori: si trovano tutti in ogni epoca. Il posto in fila dice quanto è raro (Rules.treasureOutcomes), `income` quanto rende:
-- poco di più l'uno dell'altro, perché a pagare davvero è l'epoca.
Config.objects = {
	{ id = "lotus", name = "Lotus", income = 1 },
	{ id = "hourglass", name = "Hourglass", income = 1.3 },
	{ id = "musicbox", name = "Music Box", income = 1.7 },
	{ id = "crown", name = "Crown", income = 2.1 },
	{ id = "lighthouse", name = "Lighthouse", income = 2.7 },
	{ id = "butterfly", name = "Butterfly", income = 3.5 },
	{ id = "balloon", name = "Balloon", income = 4.4 },
	{ id = "sword", name = "Sword", income = 5.6 },
	{ id = "mask", name = "Mask", income = 7 },
	{ id = "world", name = "Snow Globe", income = 9 },
	{ id = "train", name = "Steam Train", income = 12 },
	{ id = "carousel", name = "Carousel", income = 15 },
	{ id = "ship", name = "Ship", income = 19 },
	{ id = "orrery", name = "Orrery", income = 24 },
	{ id = "genie", name = "Magic Lamp", income = 31 },
	{ id = "dragon", name = "Baby Dragon", income = 40 },
} :: { Object }
Config.treasureRarity = 1.6 -- ogni tesoro esce tante volte meno di quello prima

-- In ordine di viaggio: dalla più antica a oggi, poi il futuro. from/to in anni da oggi, `from` è il lato più vicino: la rete entra
-- nel passato da `to` e nel futuro da `from` (Rules.yearsAt). `income` e `force` (quella che serve per entrarci) seguono il posto in
-- fila, non l'epoca. Nel futuro la forza sale piano: finite le clessidre, ogni minuto ne dà la stessa. Da rifare quando cambiano: il conto dei tempi (tests/pacing.luau).
Config.eras = {
	{ id = "space", name = "Big Bang", from = 4.5e9, to = 13.8e9, income = 1, color = "E547FF", force = 5 },
	{ id = "lava", name = "Lava Age", from = 230e6, to = 4.5e9, income = 6, color = "FF4F28", force = 75 },
	{ id = "dino", name = "Dino Age", from = 1e6, to = 230e6, income = 36, color = "63D04C", force = 750 },
	{ id = "ice", name = "Ice Age", from = 20000, to = 1e6, income = 250, color = "72CEFF", force = 8000 },
	{
		id = "atlantis",
		name = "Lost Atlantis",
		from = 10000,
		to = 20000,
		income = 1800,
		color = "2395FF",
		force = 85000,
	},
	{ id = "pharaoh", name = "Pharaoh Age", from = 1500, to = 10000, income = 15000, color = "F6BE3C", force = 1e6 },
	{ id = "viking", name = "Viking Age", from = 1000, to = 1500, income = 150000, color = "E23750", force = 8e6 },
	{ id = "castle", name = "Castle Age", from = 700, to = 1000, income = 2e6, color = "6655F9", force = 1.2e8 },
	{ id = "samurai", name = "Samurai Age", from = 400, to = 700, income = 3e7, color = "FF567E", force = 1.6e9 },
	{ id = "pirate", name = "Pirate Age", from = 200, to = 400, income = 5e8, color = "25D4C4", force = 2.2e10 },
	{ id = "grandpa", name = "Grandpa Days", from = 10, to = 200, income = 7e9, color = "F79945", force = 2.5e11 },
	{ id = "neon", name = "Neon City", from = 50, to = 200, income = 5e10, color = "FF23AF", force = 9e11 },
	{ id = "robot", name = "Robot Age", from = 200, to = 2000, income = 3.5e11, color = "FF922E", force = 1.9e12 },
	{ id = "mars", name = "Mars Colony", from = 2000, to = 1e6, income = 2.5e12, color = "E44E32", force = 3e12 },
	{ id = "end", name = "End of Time", from = 1e6, to = 1e12, income = 1.75e13, color = "FFE099", force = 4.3e12 },
} :: { Era }
Config.past = 11 -- le prime sono il passato; dopo si attraversa il presente e comincia il futuro

Config.sizes = {
	{ id = "Normal", weight = 74, income = 1, scale = 1, color = "FFFFFF" },
	{ id = "Big", weight = 20, income = 2, scale = 1.2, color = "7CFF6B" },
	{ id = "Huge", weight = 5, income = 5, scale = 1.45, color = "6BC8FF" },
	{ id = "Colossal", weight = 1, income = 15, scale = 1.8, color = "FFB800" },
} :: { Size }

-- I segni del tempo: di cosa è fatto il reperto quando riemerge. Sorteggio a parte dalla taglia.
Config.marks = {
	{ id = "Plain", weight = 900, income = 1, color = "FFFFFF" },
	{ id = "Amber", weight = 80, income = 2, color = "FFA62B" },
	{ id = "Crystal", weight = 17, income = 4, color = "7DF0FF" },
	{ id = "Cosmic", weight = 2.7, income = 10, color = "C77DFF" },
	{ id = "Paradox", weight = 0.3, income = 30, color = "FF3D81" },
	{ id = "Eclipse", weight = 0.03, income = 100, color = "FFD98A" },
} :: { Mark }

-- Quanta Forza del Tempo serve per finire l'ultima epoca. `start` è quella di chi non si è mai allenato.
Config.force = { start = 15, last = 5.7e12 }
-- Le soglie fino alla beta 57, con in fondo la fine dell'ultima epoca: chi giocava resta alla stessa tappa (Rules.repair).
Config.forceBefore = { 5, 60, 450, 3500, 30000, 300000, 3e6, 4e7, 5e8, 6e9, 7e10, 3e11, 8e11, 1.45e12, 2.1e12, 2.8e12 }
Config.stages = 3 -- ogni epoca ha tre tappe: più si va a fondo, più il lancio è fortunato
Config.stageLuck = 0.04 -- in più per ogni tappa superata

-- La barra del lancio, dal basso in alto: si vede solo quanto è forte, mai dove cadrà. `weak` è la parte di strada di un lancio nullo,
-- `perfect` e `frame` da dove cominciano le due zone in cima. Il FROZEN SECOND dà forza e fortuna in più.
Config.bar = { sweep = 1, weak = 0.55, perfect = 0.87, frame = 0.965, power = 1.2, luck = 2 }

-- La Clessidra: ogni giro versa sabbia, e la sabbia è Forza del Tempo. Ogni tanto un granello d'oro: chi lo prende ha la frenesia.
export type Hourglass = {
	id: string,
	name: string,
	price: number,
	sand: number,
	shape: number,
	frame: string,
	trim: string,
	grains: string,
}
Config.hourglasses = {
	{
		id = "wood",
		name = "WOODEN",
		price = 0,
		sand = 1,
		shape = 1,
		frame = "9A5B2C",
		trim = "D9A45B",
		grains = "F2C879",
	},
	{
		id = "copper",
		name = "COPPER",
		price = 50,
		sand = 3,
		shape = 1,
		frame = "C8693A",
		trim = "FFC08A",
		grains = "FFD9A0",
	},
	{
		id = "bronze",
		name = "BRONZE",
		price = 1000,
		sand = 8,
		shape = 1,
		frame = "A9782F",
		trim = "FFDB82",
		grains = "FFE9A8",
	},
	{
		id = "silver",
		name = "SILVER",
		price = 25000,
		sand = 24,
		shape = 2,
		frame = "AEBBD0",
		trim = "F4F8FF",
		grains = "8FE3FF",
	},
	{
		id = "gold",
		name = "GOLDEN",
		price = 700000,
		sand = 80,
		shape = 2,
		frame = "F0AE1C",
		trim = "FFF1A8",
		grains = "FF7AB8",
	},
	{
		id = "jade",
		name = "JADE",
		price = 2.5e7,
		sand = 300,
		shape = 2,
		frame = "1FA37A",
		trim = "B9FFD9",
		grains = "D8FF6B",
	},
	{
		id = "crystal",
		name = "CRYSTAL",
		price = 1e9,
		sand = 1200,
		shape = 3,
		frame = "4FB8FF",
		trim = "E6FAFF",
		grains = "FFFFFF",
	},
	{
		id = "lava",
		name = "LAVA",
		price = 5e10,
		sand = 5000,
		shape = 3,
		frame = "3B1A24",
		trim = "FF6A2B",
		grains = "FFB52E",
	},
	{
		id = "storm",
		name = "STORM",
		price = 2.5e12,
		sand = 22000,
		shape = 3,
		frame = "3C3F8F",
		trim = "8FF3FF",
		grains = "FFF27A",
	},
	{
		id = "galaxy",
		name = "GALAXY",
		price = 1.2e14,
		sand = 100000,
		shape = 4,
		frame = "2A1766",
		trim = "C77DFF",
		grains = "FF9BF0",
	},
	{
		id = "sun",
		name = "SOLAR",
		price = 6e15,
		sand = 500000,
		shape = 4,
		frame = "FF9F1C",
		trim = "FFF6C9",
		grains = "FFE45A",
	},
	{
		id = "infinity",
		name = "INFINITY",
		price = 4e17,
		sand = 2.5e6,
		shape = 4,
		frame = "17122E",
		trim = "FFD98A",
		grains = "7DF0FF",
	},
} :: { Hourglass }
Config.training = {
	flip = 2, -- secondi tra un giro e l'altro
	grain = { first = 7, every = { 9, 17 }, stay = 4 }, -- quando compare il granello d'oro e quanto resta
	rush = { seconds = 6, flip = 1, sand = 2 }, -- la frenesia: giri più veloci e più sabbia
}

-- La fortuna aumenta i pesi delle cose rare, tanto più quanto sono rare (Rules.sizeOutcomes). Queste si moltiplicano tra loro.
Config.maxStreak = 5 -- PERFECT di fila: il primo vale x2, il quinto x6
Config.hotEraLuck = 3
Config.goldenLuck = 10
Config.copyBonus = 0.1
Config.discoveryBonus = 0.1
Config.set = { every = 4, bonus = 2 } -- ogni 4 reperti diversi della stessa epoca, i suoi soldi raddoppiano
Config.friendBonus = 0.1

-- I poteri del Libro: abbastanza tesori diversi di un'epoca, e l'epoca lascia un potere che resta anche dopo le rinascite.
-- Otto e non tutti: i più rari escono una volta ogni migliaia di lanci.
Config.powerFinds = 8
-- Tipo e quantità seguono il posto in fila, come `income`. `amount` si somma: parti di soldi, sabbia, fortuna e regali; ore da
-- spento; posti nel recinto; lanci d'oro al giorno.
export type Power = { kind: string, amount: number, name: string }
Config.powers = {
	space = { kind = "hours", amount = 2, name = "STARRY NAP" },
	lava = { kind = "cash", amount = 0.1, name = "LAVA TREASURE" },
	dino = { kind = "luck", amount = 0.05, name = "DINO LUCK" },
	ice = { kind = "slot", amount = 1, name = "FROZEN STABLE" },
	atlantis = { kind = "sand", amount = 0.1, name = "DEEP SAND" },
	pharaoh = { kind = "cash", amount = 0.15, name = "PHARAOH'S GOLD" },
	viking = { kind = "luck", amount = 0.05, name = "VIKING LUCK" },
	castle = { kind = "sand", amount = 0.15, name = "ROYAL SAND" },
	samurai = { kind = "slot", amount = 1, name = "SAMURAI DOJO" },
	pirate = { kind = "sand", amount = 0.2, name = "PIRATE SAND" },
	grandpa = { kind = "cash", amount = 0.25, name = "GRANDPA'S SAVINGS" },
	neon = { kind = "golden", amount = 1, name = "NEON PRIZE" },
	robot = { kind = "gift", amount = 0.5, name = "ROBOT GUIDES" },
	mars = { kind = "luck", amount = 0.1, name = "MARTIAN LUCK" },
	["end"] = { kind = "cash", amount = 0.5, name = "LAST SUNSET" },
} :: { [string]: Power }
Config.powerTexts = { -- %d è `amount`, in percento dove è una parte
	cash = "+%d%% cash",
	sand = "+%d%% force",
	luck = "+%d%% luck",
	gift = "+%d%% visitor gifts",
	hours = "+%d hours of cash while away",
	slot = "+%d pen slot",
	golden = "+%d golden throw a day",
} :: { [string]: string }

-- Rinascita: azzera soldi, forza, clessidre, oggetti e museo; aggiunge +100% soldi e +50% sabbia per sempre.
Config.rebirth = { firstFinds = 34, moreFinds = 9, cashBonus = 1, sandBonus = 0.5 }

-- Il Paradosso, la seconda rinascita: si rinuncia anche alle rinascite e all'Albero del Tempo. Ogni volta i soldi crescono di
-- altre nove volte, la sabbia di altre due, e il museo si apre sotto un cielo nuovo (i fondali di art/paradox.mjs, nell'ordine).
Config.paradox = {
	first = 10,
	more = 5,
	cashBonus = 9,
	sandBonus = 2,
	skies = {
		{ name = "ENDLESS SUNSET", color = "FF7D4D" },
		{ name = "AURORA NIGHT", color = "4DF0A8" },
		{ name = "CANDY GALAXY", color = "FF86BE" },
		{ name = "GOLDEN ETERNITY", color = "FFC629" },
	},
}

-- Il museo che si evolve: dopo tante rinascite cambia materia. `mark` è l'aspetto delle parti (ModelBuilder), nil quello di marmo.
export type MuseumLook = {
	from: number,
	name: string,
	mark: number?,
	edge: string,
	paving: string,
	deck: string,
	tile: string,
}
Config.museumLooks = {
	{ from = 0, name = "TRAVELING FAIR", edge = "FF5D73", paving = "FFE9B0", deck = "7B4DFF", tile = "9B78FF" },
	{ from = 1, name = "MARBLE MUSEUM", edge = "FFC629", paving = "E8DBF7", deck = "7B4DFF", tile = "9B78FF" },
	{
		from = 3,
		name = "GOLDEN PALACE",
		mark = 7,
		edge = "FF9A1F",
		paving = "FFE27A",
		deck = "D6264F",
		tile = "F04A6E",
	},
	{
		from = 5,
		name = "CRYSTAL CASTLE",
		mark = 3,
		edge = "2F8DFF",
		paving = "A9DDF8",
		deck = "157FD6",
		tile = "35A9FF",
	},
	{
		from = 8,
		name = "COSMIC PALACE",
		mark = 4,
		edge = "FF5FD0",
		paving = "7A55E0",
		deck = "2B1B7A",
		tile = "4B2FB8",
	},
} :: { MuseumLook }

-- Albero del Tempo: ogni rinascita dà un seme, ogni seme fa crescere un ramo per sempre. `step` è l'effetto di un livello.
Config.treeLevels = 5
Config.tree = {
	{
		id = "luck",
		name = "LUCKY SAP",
		text = "+%d%% luck on every throw",
		each = { 10 },
		step = 0.1,
		icon = "icon_luck",
		emoji = "🍀",
	},
	{
		id = "roots",
		name = "DEEP ROOTS",
		text = "+%d hours and +%d%% cash while you are away",
		each = { 2, 10 },
		step = 1,
		icon = "icon_cash",
		emoji = "💵",
	},
	{
		id = "fruit",
		name = "GOLDEN FRUIT",
		text = "+%d golden throws every day",
		each = { 1 },
		step = 1,
		icon = "icon_golden",
		emoji = "⭐",
	},
	{
		id = "sprout",
		name = "QUICK SPROUT",
		text = "+%d%% force from every flip",
		each = { 20 },
		step = 0.2,
		icon = "icon_reach",
		emoji = "🚀",
	},
	{
		id = "shade",
		name = "COOL SHADE",
		text = "Visitors pay +%d%% cash",
		each = { 20 },
		step = 0.2,
		icon = "icon_visitor",
		emoji = "💚",
	},
} :: { Branch }

-- Il museo: ogni piano ospita `eras` epoche, su due file da `columns` oggetti. Sotto il primo si scende con l'ascensore.
Config.museum = { eras = 5, columns = 8 }

-- Officina: quante copie si fondono per salire dal segno 1 al 2, dal 2 al 3, dal 3 al 4. Più su ci vogliono la capsula o la fortuna.
-- Ogni copia vale +10%: il costo resta sotto ciò che il segno nuovo rende in più, così fondere conviene sempre.
Config.fuse = { 5, 9, 14 }

-- Capsula del tempo: un reperto sepolto per `seconds` riemerge con un segno in più, fino a `top`.
Config.capsule = { seconds = 20 * 3600, top = 5 }
-- Le Spedizioni: una creatura parte per un'epoca e torna con un forziere, anche mentre si è via. `posts`: le rinascite che aprono
-- ogni molo. Un viaggio vale `minutes` di guadagni, `finds` creature di quell'epoca con `luck` volte la fortuna, e i lanci d'oro.
-- `size` e `mark`: quanta fortuna in più porta l'esploratore per ogni gradino di taglia e di segno.
Config.voyages = {
	posts = { 0, 1, 3 },
	trips = {
		{ hours = 1, minutes = 10, finds = 1, luck = 1, golden = 0 },
		{ hours = 4, minutes = 30, finds = 3, luck = 1.5, golden = 1 },
		{ hours = 8, minutes = 60, finds = 5, luck = 2, golden = 2 },
	},
	size = 0.1,
	mark = 0.15,
}

-- Visitatori: ne arriva uno ogni `every` secondi e resta `stay`. Andando via lascia `tip` secondi di guadagno;
-- se un lancio esaudisce il suo desiderio ne dà `gift`, più i lanci d'oro. `leave` è il tempo per salutare.
Config.wishCommon = 3 -- i tesori che un visitatore può chiedere anche a chi non li ha mai trovati
Config.visitor = { first = 45, every = 150, stay = 80, leave = 7, tip = 20, gift = 60, golden = 1 }

-- Ogni giorno (UTC): 3 missioni, le stesse per tutti. `gift`: i lanci d'oro che il premio del giorno (Config.gifts) dà almeno.
Config.daily = { gift = 3, missions = 3, reward = 2 }
Config.missions = {
	{ id = "throws", text = "Throw 40 times", goal = 40 },
	{ id = "perfect", text = "Hit PERFECT 12 times", goal = 12 },
	{ id = "big", text = "Get 10 finds BIG or larger", goal = 10 },
	{ id = "streak", text = "Hit PERFECT 4 times in a row", goal = 4 },
	{ id = "marks", text = "Get 5 finds AMBER or rarer", goal = 5 },
} :: { Mission }

Config.titles = { -- dal più raro
	{ id = "rare1000000", from = 1000000, name = "ECLIPSE KEEPER", color = "FFD98A" },
	{ id = "rare100000", from = 100000, name = "LORD OF PARADOX", color = "FF4D8D" },
	{ id = "rare10000", from = 10000, name = "MUSEUM LEGEND", color = "C77DFF" },
	{ id = "rare1000", from = 1000, name = "TIME BENDER", color = "FFB800" },
	{ id = "rare100", from = 100, name = "ERA HUNTER", color = "5FC8FF" },
	{ id = "rare10", from = 10, name = "RELIC SEEKER", color = "7CFF6B" },
	{ id = "rare0", from = 0, name = "TIME TOURIST", color = "FFFFFF" },
}

export type Branch = {
	id: string,
	name: string,
	text: string,
	each: { number }, -- i numeri del testo, per un livello
	step: number,
	icon: string,
	emoji: string,
}
export type Achievement = { id: string, stat: string, goal: number, name: string, icon: string, title: string? }
Config.achievements = {} :: { Achievement }
Config.byId = {} :: { [string]: Achievement }
Config.achievementReward = 1

local function ladder(stat: string, name: string, icon: string, goals: { number }, title: string)
	for index, goal in goals do
		local item: Achievement = {
			id = `{stat}_{goal}`,
			stat = stat,
			name = if #goals > 1 then `{name} {({ "I", "II", "III" })[index]}` else name,
			icon = icon,
			goal = goal,
			title = if index == #goals then title else nil,
		}
		table.insert(Config.achievements, item)
		Config.byId[item.id] = item
	end
end

ladder("throws", "Throws", "icon_rocket", { 1, 100, 1000 }, "PORTAL PRO")
ladder("flips", "Hourglass flips", "icon_train", { 100, 1000, 10000 }, "SAND MASTER")
ladder("perfect", "PERFECT throws", "icon_target", { 100, 500 }, "SHARPSHOOTER")
ladder("streak", "PERFECT in a row", "icon_fire", { 12, 25 }, "UNSTOPPABLE")
ladder("orbs", "Time orbs caught", "orb", { 200, 1000 }, "ORB CHASER")
ladder("discoveries", "Different finds", "icon_book", { 48, 80, 128 }, "MASTER CURATOR")
ladder("ages", "Complete ages", "icon_museum", { 1, 8 }, "AGE ARCHITECT")
ladder("best", "Catch a pet as rare as 1 in", "icon_gem", { 10000, 100000 }, "LUCKY STAR")
for _, mark in Config.marks do
	ladder(
		mark.id,
		`Find {if mark.id == "Amber" or mark.id == "Eclipse" then "an" else "a"} {mark.id} pet`,
		"icon_star",
		{ 1 },
		`{string.upper(mark.id)} SCOUT`
	)
end
ladder("versions", "Different versions", "icon_style", { 100, 500, 1440 }, "TIME COLLECTOR")
ladder("pages", "Version pages complete", "icon_book", { 1, 10, 60 }, "PAGE KEEPER")
ladder("podiums", "Weeks in the top 10", "icon_medal_1", { 1, 5 }, "WEEK HERO")
ladder("fused", "Copies fused", "icon_forge", { 10, 100 }, "RELIC SMITH")
ladder("capsules", "Capsules opened", "icon_capsule", { 1, 10 }, "TIME DIGGER")
ladder("voyages", "Expeditions back home", "icon_voyage", { 1, 20 }, "EXPLORER")
ladder("visitors", "Happy visitors", "icon_heart", { 10, 50 }, "STAR HOST")
ladder("shards", "Time shards found", "icon_gem", { 5, 25, 45 }, "TIME EXPLORER")
ladder("guardians", "Time Guardians beaten", "icon_statue", { 1, 10 }, "GUARDIAN SLAYER")
ladder("touched", "Pets touched by the 13th hour", "icon_clock", { 1, 30 }, "HOUR KEEPER")
ladder("cracks", "Time cracks closed", "icon_bolt", { 1, 10 }, "TIME MENDER")
ladder("trades", "Trades completed", "icon_trade", { 1, 25 }, "DEAL MAKER")
ladder("rebirths", "Rebirths", "icon_rebirth", { 1, 5 }, "TIME LORD")
ladder("paradoxes", "Paradoxes", "icon_infinity", { 1, 4 }, "PARADOX MASTER")
ladder("cash", "Lifetime cash", "icon_cash", { 1e11, 1e15 }, "MUSEUM TYCOON")

-- Gli stili: solo bellezza, si sbloccano giocando. `need` è il traguardo da raggiungere; il primo di ogni tipo è di tutti.
-- Il portale colora lo squarcio per chi lo sceglie, la scia si vede dietro di lui da tutti, la festa scoppia sui suoi reperti nuovi.
export type Style = {
	id: string,
	name: string,
	need: string?,
	price: number?,
	sand: number?,
	pass: string?,
	season: boolean?, -- dalla Season Premium di quel mese, o dallo scrigno del settimo giorno
	colors: { string },
}
Config.styleKinds = { "portal", "trail", "party" }
-- Le scie dei pass: solo bellezza, non versano più sabbia.
Config.passTrails = {
	{ id = "spark", name = "SPARK", pass = "starter", colors = { "FFF27A", "FF9F1C", "FF4D8D", "39E6FF" } },
	{ id = "thanks", name = "THANK YOU", pass = "welcome", colors = { "FF8FC7", "FFF3FA", "FF5DB1", "FFE45A" } },
	{ id = "royal", name = "ROYAL", pass = "vip", colors = { "FFFBE0", "FFD23F", "B45CFF", "FF4D8D" } },
} :: { Style }
Config.styles = {
	portal = {
		{ id = "classic", name = "TIME BLUE", colors = { "2FB4FF", "B45CFF" } },
		{ id = "sunset", name = "SUNSET", need = "throws_100", colors = { "FF7A3D", "FFE45A", "FF5DA2" } },
		{ id = "jungle", name = "JUNGLE", need = "ages_1", colors = { "23B26D", "D8FF6B", "2FE0C0" } },
		{ id = "candy", name = "CANDY", need = "visitors_10", colors = { "FF5DB1", "FFF3FA", "8FE8FF" } },
		{ id = "ember", name = "EMBER", need = "streak_12", colors = { "FF3D2E", "FFB52E", "FFF1A8" } },
		{ id = "aurora", name = "AURORA", need = "cracks_1", colors = { "2FE6B8", "7C8CFF", "D77BFF" } },
		{ id = "royal", name = "ROYAL GOLD", need = "rebirths_5", colors = { "FFC629", "FFF7D6", "FF8A1F" } },
		{ id = "void", name = "VOID", need = "best_100000", colors = { "6A2CFF", "FF4DE1", "FFFFFF" } },
	},
	-- la scia moltiplica anche la sabbia della Clessidra: si compra, e conta sempre la più forte che si ha
	trail = {
		{ id = "auto", name = "REBIRTH COLORS", price = 0, sand = 1, colors = { "5FF2FF", "FFD04A", "FF4D8D" } },
		{ id = "berry", name = "BERRY", price = 400, sand = 1.5, colors = { "FF8AD0", "FF2E74" } },
		{ id = "ocean", name = "OCEAN", price = 9000, sand = 2, colors = { "B8FFF4", "19C3E6", "1B4BFF" } },
		{ id = "magma", name = "MAGMA", price = 250000, sand = 3, colors = { "FFF1A8", "FF8A1F", "D31C2B" } },
		{ id = "frost", name = "FROST", price = 8e6, sand = 4.5, colors = { "FFFFFF", "A8E6FF", "7FA6FF" } },
		{ id = "galaxy", name = "GALAXY", price = 3e8, sand = 7, colors = { "FFE9FF", "B45CFF", "3A1FA8" } },
		{ id = "bullion", name = "BULLION", price = 1.2e10, sand = 11, colors = { "FFFBE0", "FFD23F", "FF9F1C" } },
		{
			id = "rainbow",
			name = "RAINBOW",
			price = 6e11,
			sand = 18,
			colors = { "FF4D8D", "FFD23F", "7CFF6B", "39E6FF", "B45CFF" },
		},
		{ id = "comet", name = "COMET", price = 4e13, sand = 30, colors = { "FFFFFF", "7DF0FF", "2F6BFF", "17123F" } },
		{
			id = "sunrise",
			name = "SUNRISE",
			price = 2e15,
			sand = 50,
			colors = { "FFF6C9", "FF9F5A", "FF4D8D", "6A2CFF" },
		},
		{
			id = "eternity",
			name = "ETERNITY",
			price = 1.5e17,
			sand = 90,
			colors = { "FFD98A", "FFFFFF", "C77DFF", "5CF4FF" },
		},
	},
	party = {
		{ id = "confetti", name = "CONFETTI", colors = { "FF4D8D", "FFD23F", "39E6FF" } },
		{
			id = "fireworks",
			name = "FIREWORKS",
			need = "throws_1000",
			colors = { "FF5D5D", "FFD23F", "39E6FF", "7CFF6B" },
		},
		{ id = "bubbles", name = "BUBBLES", need = "trades_1", colors = { "BFF6FF", "7FD8FF", "FFB8EC" } },
		{ id = "petals", name = "PETALS", need = "visitors_50", colors = { "FFD1E8", "FF8AC4", "FFFFFF" } },
		{ id = "coins", name = "COIN RAIN", need = "fused_100", colors = { "FFD23F", "FFB01F", "FFF3B0" } },
		{ id = "nova", name = "SUPERNOVA", need = "discoveries_128", colors = { "FFFFFF", "B45CFF", "39E6FF" } },
	},
} :: { [string]: { Style } }

-- I premi per chi gioca, mai in vendita. `play`: dopo tanti secondi giocati nel giorno (UTC). `streak`: uno al giorno, il settimo è lo
-- scrigno, che può dare anche la scia `trail` (`chance` ogni volta, sicura al numero `sure`); chi l'ha già riceve `again`.
-- `wheel`: i pesi sono le probabilità in percento. Una giornata intera vale al massimo 90 minuti di guadagno (tests/rules).
Config.gifts = {
	play = {
		{ seconds = 2 * 60, prize = { golden = 1 } },
		{ seconds = 5 * 60, prize = { cash = 30 } },
		{ seconds = 10 * 60, prize = { golden = 1 } },
		{ seconds = 15 * 60, prize = { golden = 1 } },
		{ seconds = 25 * 60, prize = { golden = 3 } },
		{ seconds = 35 * 60, prize = { cash = 3 * 60 } },
		{ seconds = 45 * 60, prize = { boost = true } },
		{ seconds = 60 * 60, prize = { golden = 5, spin = 1 } },
	} :: { { seconds: number, prize: Prize } },
	streak = {
		{ golden = 3 },
		{ golden = 3, cash = 5 * 60 },
		{ golden = 4, spin = 1 },
		{ golden = 5, boost = true },
		{ golden = 6, cash = 10 * 60 },
		{ golden = 8, cash = 15 * 60 },
		{ golden = 15, cash = 20 * 60 },
	} :: { Prize },
	chest = { trail = "seven", chance = 0.25, sure = 4, again = { golden = 10 } :: Prize },
	-- In ordine di spicchio, in senso orario: i rari stanno lontani fra loro. Il `pal` è del pavone, che si trova solo qui.
	wheel = {
		{ prize = { pal = true }, weight = 2 },
		{ prize = { golden = 3 }, weight = 32 },
		{ prize = { golden = 15 }, weight = 5 },
		{ prize = { cash = 4 * 60 }, weight = 22 },
		{ prize = { cash = 20 * 60 }, weight = 3 },
		{ prize = { golden = 5 }, weight = 16 },
		{ prize = { boost = true }, weight = 8 },
		{ prize = { cash = 10 * 60 }, weight = 12 },
	} :: { { prize: Prize, weight: number } },
	wheelAgain = { golden = 40 } :: Prize, -- a chi ha già il pavone, al suo posto
	wheelEvery = 24 * 3600, -- secondi fra un giro gratis e l'altro
}

-- Codici regalo: la lista sta sul server (Codes.luau).
Config.codes = { maxLength = 30, every = 1 }

-- Classifica globale: posti letti, righe sui tabelloni, secondi tra una lettura e l'altra. Chi sale si vede subito (Board).
Config.board = { size = 100, world = 8, every = 15 }

-- Le versioni: ogni reperto si colleziona in tutte le finiture. Le 16 di un'epoca nella stessa finitura sono una pagina:
-- completa dà `golden` lanci d'oro subito e `cash` di guadagno in più per sempre, tanto più quanto è rara la finitura.
Config.pages = {
	{ golden = 2, cash = 0.01 },
	{ golden = 4, cash = 0.02 },
	{ golden = 6, cash = 0.03 },
	{ golden = 10, cash = 0.05 },
	{ golden = 20, cash = 0.08 },
	{ golden = 40, cash = 0.12 },
}

-- La settimana, da lunedì a lunedì (UTC): `count` sfide a rotazione, contate sui numeri di sempre (`lifetime`), e la gara a chi fa
-- più PERFECT: conta la mano, non i soldi, così chi arriva oggi può vincere. `prizes`: lanci d'oro fino a quel posto.
Config.week = {
	count = 3,
	golden = 8,
	wait = 180, -- secondi dopo il lunedì: tutti i server hanno scritto l'ultimo punteggio
	podium = 10,
	prizes = {
		{ place = 1, golden = 50 },
		{ place = 3, golden = 30 },
		{ place = 10, golden = 20 },
		{ place = 100, golden = 8 },
	},
	challenges = {
		{ id = "throws", text = "Throw 300 times", goal = 300 },
		{ id = "perfect", text = "Hit PERFECT 100 times", goal = 100 },
		{ id = "orbs", text = "Catch 200 time orbs", goal = 200 },
		{ id = "flips", text = "Flip the hourglass 400 times", goal = 400 },
		{ id = "visitors", text = "Make 10 visitors happy", goal = 10 },
		{ id = "fused", text = "Fuse 60 copies", goal = 60 },
		{ id = "voyages", text = "Bring back 4 expeditions", goal = 4 },
		{ id = "guardians", text = "Beat the Time Guardian 2 times", goal = 2 },
	} :: { Mission },
}

-- La Stagione dura un mese (UTC): dieci premi per tutti, e altri dieci con la Season Premium. I punti si contano dai numeri di sempre
-- (`lifetime`), i premi si ritirano; a fine mese quelli rimasti arrivano da soli. Un tema per mese: la creatura e la scia finali si trovano solo allora, e tornano dopo un anno.
-- `cash` in secondi di guadagno, `spin` giri di ruota
export type Prize = { golden: number?, cash: number?, boost: boolean?, pal: boolean?, trail: boolean?, spin: number? }
Config.season = {
	points = {
		{ id = "throws", points = 1, text = "Throw" },
		{ id = "perfect", points = 2, text = "PERFECT" },
		{ id = "visitors", points = 10, text = "Visitor" },
		{ id = "voyages", points = 25, text = "Expedition" },
		{ id = "guardians", points = 40, text = "Guardian" },
		{ id = "missions", points = 10, text = "Daily quest" },
	},
	tiers = {
		{ need = 50, free = { golden = 3 }, premium = { trail = true } },
		{ need = 200, free = { golden = 2 }, premium = { golden = 10 } },
		{ need = 450, free = { golden = 5 }, premium = { cash = 60 * 60 } },
		{ need = 800, free = { cash = 10 * 60 }, premium = { boost = true } },
		{ need = 1300, free = { golden = 8 }, premium = { golden = 20 } },
		{ need = 1900, free = { boost = true }, premium = { cash = 2 * 3600 } },
		{ need = 2600, free = { golden = 12 }, premium = { boost = true } },
		{ need = 3400, free = { cash = 80 * 60 }, premium = { golden = 30 } },
		{ need = 4300, free = { golden = 20 }, premium = { cash = 4 * 3600 } },
		{ need = 5500, free = { pal = true }, premium = { pal = true } },
	} :: { { need: number, free: Prize, premium: Prize } },
	months = {
		{
			id = "jan",
			name = "FROZEN TIME",
			look = "mammoth",
			pal = "FROSTY",
			royal = "FROST KING",
			color = "2F9BFF",
			colors = { "FFFFFF", "7FE3FF", "2F6BFF" },
		},
		{
			id = "feb",
			name = "SWEET TIME",
			look = "kitsune",
			pal = "CUPID",
			royal = "QUEEN OF HEARTS",
			color = "FF4D8D",
			colors = { "FFE3F0", "FF6FB0", "FF1F5A" },
		},
		{
			id = "mar",
			name = "LUCKY CLOVER",
			look = "dragonet",
			pal = "CLOVER",
			royal = "LORD CLOVER",
			color = "23B14D",
			colors = { "E6FF8A", "3BE36B", "0F9B4A" },
		},
		{
			id = "apr",
			name = "SPRING BLOOM",
			look = "parrot",
			pal = "BLOSSOM",
			royal = "LADY BLOSSOM",
			color = "FF7ACB",
			colors = { "FFF27A", "FF8AD0", "5CE07A" },
		},
		{
			id = "may",
			name = "THUNDER MONTH",
			look = "raptor",
			pal = "THUNDER",
			royal = "KING THUNDER",
			color = "FFB400",
			colors = { "FFF27A", "FFC21F", "7A35E8" },
		},
		{
			id = "jun",
			name = "DEEP SEA",
			look = "seahorse",
			pal = "BUBBLES",
			royal = "OCEAN QUEEN",
			color = "12B5C9",
			colors = { "B8FFF4", "19C3E6", "1B4BFF" },
		},
		{
			id = "jul",
			name = "SUMMER SUN",
			look = "scarab",
			pal = "SUNNY",
			royal = "SUN KING",
			color = "FF8A1F",
			colors = { "FFF27A", "FF9F1C", "FF4D4D" },
		},
		{
			id = "aug",
			name = "LAVA BEACH",
			look = "salamander",
			pal = "COCO",
			royal = "LAVA KING",
			color = "F0432B",
			colors = { "FFE45A", "FF7A3D", "E0203A" },
		},
		{
			id = "sep",
			name = "STAR SCHOOL",
			look = "nebula",
			pal = "COMET",
			royal = "STAR QUEEN",
			color = "5B6CFF",
			colors = { "FFFFFF", "9C8CFF", "3A3FE0" },
		},
		{
			id = "oct",
			name = "SPOOKY TIME",
			look = "raven",
			pal = "PUMPKIN",
			royal = "PUMPKIN KING",
			color = "FF7A00",
			colors = { "FFB52E", "FF6A00", "7A35E8" },
		},
		{
			id = "nov",
			name = "ROBOT MONTH",
			look = "boltpup",
			pal = "SPROCKET",
			royal = "KING SPROCKET",
			color = "8A4DFF",
			colors = { "5FF2FF", "B45CFF", "FF4DE1" },
		},
		{
			id = "dec",
			name = "WINTER GIFTS",
			look = "ticktock",
			pal = "JINGLE",
			royal = "KING JINGLE",
			color = "E0203A",
			colors = { "FFFFFF", "FF3D4D", "1FBF5B" },
		},
	},
	bonus = { free = { base = 0.2, step = 0.025, mark = 5 }, premium = { base = 0.3, step = 0.03, mark = 6 } },
}

-- Eventi a orario fisso (UTC), uguali in tutti i server: gli ultimi `seconds` di ogni periodo.
Config.eventTiming = { every = 720, seconds = 180 }
Config.events = {
	{
		id = "storm",
		stars = 2,
		name = "TIME STORM",
		text = "Luck x4",
		color = "FF5DA2",
		luck = 4,
		copies = 1,
		sweep = 1,
	},
	{
		id = "echo",
		stars = 2,
		name = "ECHO",
		text = "Every throw counts twice",
		color = "4FE3C1",
		luck = 1,
		copies = 2,
		sweep = 1,
	},
	{
		id = "slow",
		stars = 1,
		name = "SLOW TIME",
		text = "The marker goes half as fast",
		color = "7FB2FF",
		luck = 1,
		copies = 1,
		sweep = 2,
	},
	{
		id = "crack",
		stars = 3,
		name = "TIME CRACK",
		text = "Everyone throws to close it",
		color = "B45CFF",
		luck = 1,
		copies = 1,
		sweep = 1,
	},
	{
		id = "thirteen",
		stars = 3,
		name = "THE 13TH HOUR",
		text = "The golden hand upgrades pets",
		color = "FFB02E",
		luck = 1,
		copies = 1,
		sweep = 1,
	},
} :: { Event }
-- La Crepa nel tempo: ogni lancio la ricuce di 1, un PERFECT di `perfect`. Ne servono `perPlayer` per giocatore.
-- Se si chiude in tempo, chi ha aiutato riceve `seconds` di guadagno e i lanci d'oro.
Config.crack = { perPlayer = 12, perfect = 2, seconds = 120, golden = 2 }

-- La Tredicesima Ora: `strokes` rintocchi, uno ogni `beat` secondi, poi dal secondo `from` la lancetta fa `turns` giri di `turn` secondi
-- sopra i recinti. A ogni passaggio tocca una creatura di ciascuno, che prende un segno migliore, fino a `top`: `odds` sono i pesi.
Config.thirteen = { strokes = 13, beat = 0.45, from = 7, turn = 56, turns = 3, top = 4, odds = { 0, 70, 25, 5 } }

-- Il Guardiano del Tempo: ogni due ore, uguale su tutti i server, esce dal Portale `from` secondi dopo l'ora pari (lì non ci sono altri eventi).
-- L'avviso comincia `warn` secondi prima. Con `perPlayer` colpi a testa lo si ricaccia dentro: premio a tutti, `cash` secondi di guadagno.
Config.guardian =
	{ every = 7200, from = 300, warn = 300, stay = 180, perPlayer = 10, perfect = 2, seconds = 300, golden = 3 }
Config.guardianEvent = {
	id = "guardian",
	stars = 4,
	name = "TIME GUARDIAN",
	text = "Throw to push him back!",
	color = "8B5CFF",
	luck = 1,
	copies = 1,
	sweep = 1,
} :: Event

-- Le epoche a piedi (Lands): ogni scheggia vale `seconds` di guadagno, la quinta anche `golden` lanci d'oro.
Config.shard = { seconds = 60, golden = 3 }

export type Pal = {
	id: string, -- il modello è `pal_<id>`
	name: string,
	era: string, -- arriva con le cinque schegge di questa epoca
	kind: "cash" | "luck" | "gift",
	base: number, -- bonus al livello 1
	step: number, -- in più a ogni livello
	species: string, -- la creatura che nasce dai lanci in questa epoca
	gait: string, -- come si muove nel recinto (Pen)
	seat: { number }, -- dove porta l'oggetto: altezza, avanti, larghezza rispetto a lei
	look: string?, -- compagno di stagione: il modello (`pal_<look>`) e la materia di cui è fatto
	mark: number?,
}
-- Specie del recinto, nell'ordine delle epoche; `kind`, `base` e `step` seguono il posto in fila. I bonus sbloccati crescono a
-- ogni lancio con la specie nel recinto.
Config.pals = {
	{
		id = "nebula",
		name = "NEBULA",
		era = "space",
		kind = "cash",
		base = 0.05,
		step = 0.01,
		species = "Star Whale",
		gait = "float",
		seat = { 2.5, 0.6, 0.42 },
	},
	{
		id = "salamander",
		name = "EMBER",
		era = "lava",
		kind = "gift",
		base = 0.25,
		step = 0.05,
		species = "Salamander",
		gait = "scurry",
		seat = { 1.75, 0.3, 0.5 },
	},
	{
		id = "raptor",
		name = "CHOMP",
		era = "dino",
		kind = "luck",
		base = 0.04,
		step = 0.01,
		species = "Raptor",
		gait = "bound",
		seat = { 3.1, 0, 0.72 },
	},
	{
		id = "mammoth",
		name = "SNOWBALL",
		era = "ice",
		kind = "cash",
		base = 0.08,
		step = 0.015,
		species = "Mammoth",
		gait = "stomp",
		seat = { 3.2, 0, 0.62 },
	},
	{
		id = "seahorse",
		name = "BUBBLES",
		era = "atlantis",
		kind = "luck",
		base = 0.05,
		step = 0.01,
		species = "Seahorse",
		gait = "float",
		seat = { 3.2, 0, 0.75 },
	},
	{
		id = "scarab",
		name = "GOLDIE",
		era = "pharaoh",
		kind = "cash",
		base = 0.12,
		step = 0.02,
		species = "Scarab",
		gait = "scurry",
		seat = { 2.65, 0, 0.42 },
	},
	{
		id = "raven",
		name = "RUNE",
		era = "viking",
		kind = "cash",
		base = 0.15,
		step = 0.02,
		species = "Raven",
		gait = "flap",
		seat = { 2.95, 0, 0.62 },
	},
	{
		id = "dragonet",
		name = "PEBBLE",
		era = "castle",
		kind = "gift",
		base = 0.5,
		step = 0.1,
		species = "Drake",
		gait = "flap",
		seat = { 2.8, 0, 0.42 },
	},
	{
		id = "kitsune",
		name = "SAKURA",
		era = "samurai",
		kind = "luck",
		base = 0.1,
		step = 0.015,
		species = "Fox",
		gait = "bound",
		seat = { 2.75, 0, 0.4 },
	},
	{
		id = "parrot",
		name = "CAPTAIN BEAK",
		era = "pirate",
		kind = "cash",
		base = 0.2,
		step = 0.025,
		species = "Parrot",
		gait = "flap",
		seat = { 3.05, 0, 0.62 },
	},
	{
		id = "ticktock",
		name = "TICK-TOCK",
		era = "grandpa",
		kind = "luck",
		base = 0.15,
		step = 0.02,
		species = "Mouse",
		gait = "scurry",
		seat = { 3.0, 0, 0.62 },
	},
	{
		id = "hologato",
		name = "PIXEL",
		era = "neon",
		kind = "cash",
		base = 0.18,
		step = 0.025,
		species = "Neon Cat",
		gait = "bound",
		seat = { 2.7, 0, 0.5 },
	},
	{
		id = "boltpup",
		name = "BOLT",
		era = "robot",
		kind = "gift",
		base = 0.75,
		step = 0.15,
		species = "Robo Pup",
		gait = "bound",
		seat = { 2.75, 0, 0.5 },
	},
	{
		id = "martian",
		name = "ZIP",
		era = "mars",
		kind = "luck",
		base = 0.18,
		step = 0.02,
		species = "Martian",
		gait = "float",
		seat = { 3.05, 0, 0.55 },
	},
	{
		id = "eternal",
		name = "ETERNITY",
		era = "end",
		kind = "luck",
		base = 0.25,
		step = 0.03,
		species = "Time Swan",
		gait = "stomp",
		seat = { 2.75, 0.75, 0.32 },
	},
} :: { Pal }
-- I compagni delle stagioni, due per mese: per tutti e della Premium. Il corpo è di un compagno, la materia no.
Config.seasonPals = {} :: { Pal }
Config.seasonTrails = {} :: { Style }
for _, month in Config.season.months do
	for index, pal in Config.pals do
		if pal.id == month.look then
			for _, row in { "free", "premium" } do
				local bonus = (Config.season.bonus :: any)[row]
				local own = table.clone(pal)
				own.id = if row == "free" then month.id else `{month.id}royal`
				own.name = if row == "free" then month.pal else month.royal
				own.kind, own.base, own.step = "cash", bonus.base, bonus.step
				own.look, own.mark = pal.id, bonus.mark
				if index <= Config.past then -- vale nell'epoca che ora sta al posto della sua: chi lo aveva guadagna come prima
					own.era = Config.pals[Config.past + 1 - index].era
				end
				table.insert(Config.seasonPals, own)
			end
		end
	end
	table.insert(Config.seasonTrails, { id = month.id, name = month.name, season = true, colors = month.colors })
end
-- Il premio più raro della ruota: un compagno esclusivo come quelli delle stagioni, il migliore, e solo di lì.
table.insert(
	Config.seasonPals,
	{
		id = "peacock",
		name = "FORTUNE PEACOCK",
		era = "pirate",
		kind = "cash",
		base = 0.4,
		step = 0.04,
		species = "Peacock",
		gait = "flap",
		seat = { 3.05, 0, 0.62 },
		look = "peacock", -- il suo modello di Blender, `pet_peacock`
		mark = 6,
	} :: Pal
)
-- La scia dello scrigno del settimo giorno: un ricordo come quelle delle stagioni.
table.insert(Config.seasonTrails, {
	id = Config.gifts.chest.trail,
	name = "LUCKY SEVEN",
	season = true,
	colors = { "FFF6C9", "FFC629", "FF4D8D", "7A35E8" },
})
-- La scia di chi è rimasto a TIME CHAOS.
table.insert(Config.seasonTrails, {
	id = "chaos",
	name = "TIME CHAOS",
	season = true,
	colors = { "39E6FF", "FF5DA2", "8B5CFF", "FFB81E" },
})

-- Il recinto: i posti per le creature che rendono. `free` si hanno subito, gli altri si comprano: ognuno costa `growth` volte
-- il precedente. `boost`: quanto ognuna alza i soldi di tutto il recinto, per segno del tempo. `sell`: secondi di guadagno per copia venduta.
-- La Sacca del Tempo decide quale oggetto si lancia. Tra un oggetto e il successivo ci sono `steps` livelli; `start` è il prezzo
-- da cui partono i primi. Un oggetto nuovo è raro (`fresh`), poi a ogni oggetto dopo di lui diventa comune (`grow`) e infine
-- sempre meno (`fade`). Quelli a cui manca una creatura che si può già trovare escono `missing` volte più spesso.
-- La veste della rete cresce da sola con l'epoca più lontana raggiunta (`from`): è solo bellezza.
Config.nets = {
	{ from = 1, color = "FFD48A" },
	{ from = 3, color = "FF9B54" },
	{ from = 5, color = "FFC629" },
	{ from = 7, color = "6FD6FF" },
	{ from = 10, color = "C48BFF" },
	{ from = math.huge, color = "FFD23F" }, -- solo VIP
}
-- Quanti oggetti escono a ogni lancio: si parte da uno, il secondo e il terzo posto si comprano con i soldi e restano per
-- sempre; gli altri due sono pass (Config.passes).
Config.hands = { prices = { 5e5, 1e13 }, most = 5 }
-- I pass: si comprano una volta con i Robux e valgono per sempre. `asset` è il numero del pass su Roblox: 0 finché non è in
-- vendita, e il negozio lo mostra come "SOON". `price` vale solo finché Roblox non dice quello vero. `gift` è il prodotto per regalarlo.
-- I numeri li scrive scripts/prodotti.py. `unlisted`: oggetti a sorte. Roblox vende i pass anche sulla pagina del gioco, senza le
-- probabilità e senza guardare il paese: questi si comprano, anche per sé, solo col prodotto `gift`, e `asset` resta 0.
export type Pass = {
	id: string,
	name: string,
	price: number,
	asset: number,
	gift: number,
	icon: string,
	emoji: string,
	text: string,
	unlisted: boolean?,
}
Config.passes = {
	{
		id = "vip",
		name = "VIP",
		price = 299,
		asset = 2135378619,
		gift = 3755902661,
		icon = "icon_vip",
		emoji = "👑",
		text = "",
	},
	{
		id = "cash2",
		name = "x2 CASH",
		price = 149,
		asset = 2135486571,
		gift = 3755902687,
		icon = "icon_potion_cash",
		emoji = "💰",
		text = "Double cash, forever",
	},
	{
		id = "force2",
		name = "x2 FORCE",
		price = 99,
		asset = 2135700356,
		gift = 3755902717,
		icon = "icon_power",
		emoji = "💪",
		text = "Double Force from every flip, forever",
	},
	{
		id = "welcome",
		name = "WELCOME PACK",
		price = 9,
		asset = 2135245015,
		gift = 3755902743,
		icon = "icon_heart",
		emoji = "💖",
		text = "10 minutes of cash, THANK YOU trail",
	},
	{
		id = "starter",
		name = "STARTER PACK",
		price = 79,
		asset = 2135406556,
		gift = 3755902763,
		icon = "icon_gift",
		emoji = "🎁",
		text = "Cash now, SPARK trail, +1 pen slot",
	},
	{
		id = "hand4",
		name = "+1 THROW",
		price = 149,
		asset = 0,
		gift = 3755902776,
		icon = "icon_rocket",
		emoji = "🚀",
		text = "One more pet per throw",
		unlisted = true,
	},
	{
		id = "hand5",
		name = "+1 MORE THROW",
		price = 249,
		asset = 0,
		gift = 3755902787,
		icon = "icon_rocket",
		emoji = "🚀",
		text = "Another pet per throw",
		unlisted = true,
	},
	{
		id = "hands",
		name = "+2 THROWS",
		price = 349,
		asset = 0,
		gift = 3755902809,
		icon = "icon_rocket",
		emoji = "🚀",
		text = "Two more pets per throw",
		unlisted = true,
	},
} :: { Pass }
-- `cash` moltiplica i soldi, sempre; `sand` la sabbia della Clessidra; `gift` i secondi di guadagno regalati ogni giorno.
-- Ciò che si può ricomprare. `asset` come nei pass. I soldi sono secondi del proprio guadagno: crescono con chi compra.
-- I potenziamenti durano `seconds` di gioco: a gioco spento si fermano. I `pass` sono i regali: gli stessi pass, per un altro.
export type Product = {
	id: string,
	name: string,
	price: number,
	asset: number,
	icon: string,
	emoji: string,
	text: string,
	boost: string?,
	income: number?,
	pass: string?,
	unlisted: boolean?, -- un pass che si compra così anche per sé
	season: boolean?,
	everyone: boolean?,
	spins: number?, -- giri di ruota: a sorte
}
-- `season`: la Season Premium del mese in corso. `everyone`: fortuna x2 per tutto il server, con il nome di chi la offre.
-- `least`: il pacco di soldi più piccolo, per chi è appena arrivato. `worth`: secondi di guadagno per ogni Robux a chi paga una cosa
-- che ha già (può succedere solo fuori dal gioco), come nel pacco più conveniente.
Config.boost = { seconds = 15 * 60, factor = 2, least = 2000, worth = 8 * 3600 / 399 }
Config.products = {
	{
		id = "boost_cash",
		name = "x2 CASH, 15 MIN",
		price = 39,
		asset = 3755902421,
		icon = "icon_potion_cash",
		emoji = "💵",
		text = "Stops while you are away",
		boost = "cash",
	},
	{
		id = "boost_luck",
		name = "x2 LUCK, 15 MIN",
		price = 59,
		asset = 3755902456,
		icon = "icon_potion_luck",
		emoji = "🍀",
		text = "Stops while you are away",
		boost = "luck",
	},
	{
		id = "cash_30",
		name = "BAG OF CASH",
		price = 49,
		asset = 3755902497,
		icon = "icon_cash_1",
		emoji = "💵",
		text = "30 minutes of cash",
		income = 30 * 60,
	},
	{
		id = "cash_120",
		name = "CHEST OF CASH",
		price = 129,
		asset = 3755902518,
		icon = "icon_cash_2",
		emoji = "💰",
		text = "2 hours of cash",
		income = 2 * 3600,
	},
	{
		id = "cash_480",
		name = "VAULT OF CASH",
		price = 399,
		asset = 3755902554,
		icon = "icon_cash_3",
		emoji = "🏦",
		text = "8 hours of cash",
		income = 8 * 3600,
	},
	{
		id = "server_luck",
		name = "x2 LUCK FOR ALL",
		price = 199,
		asset = 3755902587,
		icon = "icon_world_luck",
		emoji = "🍀",
		text = "15 minutes, everyone here",
		everyone = true,
	},
	{
		id = "season",
		name = "SEASON PREMIUM",
		price = 399,
		asset = 3755902620,
		icon = "icon_season",
		emoji = "👑",
		text = "10 more prizes this month",
		season = true,
	},
	{
		id = "spins_3",
		name = "3 SPINS",
		price = 49,
		asset = 3756242596,
		icon = "icon_auto",
		emoji = "🔄",
		text = "3 spins on the Lucky Wheel",
		spins = 3,
	},
} :: { Product }
for _, pass in Config.passes do
	table.insert(Config.products, {
		id = `gift_{pass.id}`,
		name = pass.name,
		price = pass.price,
		asset = pass.gift,
		icon = pass.icon,
		emoji = pass.emoji,
		text = pass.text,
		pass = pass.id,
		unlisted = pass.unlisted,
	})
end
Config.productById = {} :: { [string]: Product }
for _, product in Config.products do
	Config.productById[product.id] = product
end

Config.vip = { cash = 1.5, sand = 1.25, slots = 3, gift = 30 * 60 }
Config.welcome = { cash = 2000, income = 10 * 60 } -- una volta sola, come sotto
Config.starter = { slots = 1, cash = 5000, income = 20 * 60 } -- il regalo: `income` secondi di guadagno, almeno `cash`
-- La Maestria: lanci di un oggetto per ogni stella, e quanto rendono in più le sue creature. Resta per sempre.
Config.mastery = { throws = { 5, 15, 30, 80, 200 }, cash = 0.2 }

Config.pen = { free = 4, most = 24, price = 300, growth = 5, boost = { 0.02, 0.04, 0.07, 0.12, 0.2, 0.35 }, sell = 20 }
Config.palLevels = 10
Config.palGrowth = 15 -- passi per il livello 2; il 3 ne chiede il doppio, il 4 il triplo... Un lancio è un passo, un PERFECT due

Config.trade = { maxItems = 4, countdown = 4, askSeconds = 30, blockSeconds = 60, saveTries = 4, historySize = 20 }

-- `root`: per livello di DEEP ROOTS. `window`: da quanti secondi di guadagno in poi, al rientro, si apre la finestra
Config.offline = { maxHours = 8, efficiency = 0.5, rootHours = 2, rootEfficiency = 0.1, window = 300 }

Config.maxThrowLag = 0.5 -- quanto indietro il server crede all'istante del tocco
-- Il numero ha il suo ritmo, anche quando la stessa schiusa racconta due rarità diverse.
Config.odds = {
	{ from = 1, roll = 0.23, glow = 0.21, color = "FFEAC4" },
	{ from = 100, roll = 0.82, glow = 0.58, color = "70FF91" },
	{ from = 1e3, roll = 1.32, glow = 1, color = "47DDFF" },
	{ from = 1e4, roll = 1.85, glow = 1.55, color = "FFAC38" },
	{ from = 1e5, roll = 2.45, glow = 2.05, color = "CC81FF" },
	{ from = 1e6, roll = 3.1, glow = 2.8, color = "FFCF32" },
	{ from = 1e7, roll = 3.65, glow = 3.15, color = "FF599E" },
	{ from = 1e8, roll = 4.4, glow = 3.55, color = "57FFF2" },
	{ from = 1e9, roll = 5, glow = 4, color = "FFD654" },
}
-- Lo spettacolo di un lancio, in secondi: caricamento, volo, viaggio (più lungo per le epoche lontane), caduta nel museo.
-- In mezzo c'è la rivelazione, che cambia con la rarità (Config.reveals).
-- Per le copie è breve: si lancia spesso e non deve stancare. Una copia rara (1 su `rare`) ha lo spettacolo intero.
Config.show = {
	skip = 0.55,
	windup = 0.4,
	rare = Config.odds[2].from,
	hatch = { 1.8, 2.6, 3, 3.6, 4.2, 5.5 }, -- la schiusa, solo per scoperte e rarità: una scena per ogni rarità (Births)
	-- Il falso finale, dalla rarità `from` in su, prima della schiusa vera: nasce una creatura qualunque (`born`), sembra finita, il
	-- tempo si ferma (`stop`), si riavvolge (`back`) e ricomincia. È solo scena: la fortuna è già decisa.
	twist = { from = 5, born = 1.5, stop = 2.6, back = 4, length = 4.6 },
	longest = 8, -- da questa epoca in poi il viaggio non si allunga: si corre di più
	-- `breach`: il rallentatore in più davanti all'anello, dopo l'ultima sfera. `present`: l'uscita nel cielo della piazza, fra passato e futuro
	new = {
		flight = 1.4,
		tunnel = 1.4,
		perEra = 1.1,
		present = 4.5,
		breach = 0.6,
		back = 1.7,
		backPerEra = 0.15,
		land = 1.3,
	},
	copy = { flight = 0.65, tunnel = 0.2, perEra = 0.05, present = 0, breach = 0, back = 0, backPerEra = 0, land = 0.1 },
	-- Le catture sotto 1 su `below`, dopo i primi `after` lanci (Rules.quick): stessa scena, ma svelta. `hatch` e `hold`: quanta parte
	-- restano della schiusa e della posa finale.
	quick = {
		after = 10,
		below = 1000,
		hatch = 0.5,
		hold = 0.65,
		flight = 0.7,
		tunnel = 1.9, -- una sfera ci deve stare
		perEra = 0.1,
		present = 2.2,
		breach = 0.3,
		back = 0.9,
		backPerEra = 0.05,
		land = 0.7,
	},
}
Config.near = 0.25 -- fino a quanta forza in più manca alla prossima epoca, dopo un lancio si dice quanta
-- Le rivelazioni, una coppia per segno del tempo (Rules.reveal). `open` è l'istante del colpo di scena, `hold` quanto resta dopo.
Config.reveals = {
	sand = { open = 1.55, hold = 1.4 },
	honey = { open = 2.3, hold = 1.7 },
	geode = { open = 2.5, hold = 1.9 },
	kaleido = { open = 2.4, hold = 1.9 },
	hole = { open = 3.1, hold = 2.2 },
	constellation = { open = 3.2, hold = 2.2 },
	shatter = { open = 3.0, hold = 2.5 },
	midnight = { open = 3.4, hold = 2.5 },
	giant = { open = 1.9, hold = 2.6 },
	eclipse = { open = 4.2, hold = 2.8 },
	origami = { open = 2.6, hold = 1.9 },
	phoenix = { open = 3.2, hold = 2.2 },
	cuckoo = { open = 2.8, hold = 2.0 },
	tide = { open = 3.0, hold = 2.2 },
	copy = { open = 0.25, hold = 0.55 },
}
Config.revealsByMark = {
	{ "sand" },
	{ "honey", "origami" },
	{ "geode", "kaleido", "cuckoo" },
	{ "hole", "constellation", "tide" },
	{ "shatter", "midnight", "phoenix" },
	{ "eclipse" },
}
-- Le sfere del tempo. Ogni lancio ha il suo livello di fortuna, sorteggiato dal server: più è alto più sfere escono (`clicks`, da - a)
-- e più vale ognuna (`luck` in più sulla fortuna del lancio). La fortuna del lancio moltiplica i pesi dei livelli sopra il primo:
-- 1 + log2(fortuna). Lancio d'oro e `pity` NORMAL di fila: almeno LUCKY. Un doppione NORMAL resta svelto e senza sfere, gli altri livelli
-- hanno sempre il viaggio intero. `omen`: i secondi della scena davanti al Portale prima del viaggio.
-- Si toccano quando l'anello è nel verde (`green`, in frazioni di `seconds`): fuori tempo valgono `late`.
-- Escono finché il viaggio non rallenta (`before`, in frazione), una ogni `gap` secondi; `early` e `lag` sono gli scarti di rete accettati.
Config.orb = {
	levels = {
		{ id = "normal", name = "NORMAL", weight = 80, clicks = { 1, 2 }, luck = 0.5, color = "7FB2FF", omen = 0 },
		{ id = "lucky", name = "LUCKY", weight = 15, clicks = { 3, 3 }, luck = 0.75, color = "3DFF6E", omen = 0 },
		{ id = "super", name = "SUPER", weight = 4, clicks = { 4, 4 }, luck = 1, color = "D34DFF", omen = 0 },
		{ id = "jackpot", name = "JACKPOT", weight = 1, clicks = { 5, 5 }, luck = 2, color = "FFC21A", omen = 3 },
	},
	pity = 10,
	perfectSet = 2, -- tutte le sfere nel verde, da due in su
	seconds = 1.5,
	green = { 0.42, 0.9 },
	late = 0.5,
	gap = 0.75,
	before = 0.86,
	early = 0.4,
	lag = 1,
}
-- I primi minuti: dopo quanti lanci compare ogni tasto, uno alla volta. THROW e TRAIN ci sono da subito.
Config.unlocks = {
	pen = 1,
	event = 2,
	golden = 2,
	bag = 3,
	book = 3,
	menu = 4,
	goal = 5,
	shop = 5,
	auto = 6,
} :: { [string]: number }
Config.firstSize = 2 -- almeno Big al primo lancio
Config.firstMark = 3 -- la prima schiusa di tutte è almeno Crystal
-- Il tutorial: quanti giri di Clessidra chiede, i lanci d'oro alla fine, e dopo quanti lanci si chiude comunque.
Config.lessons = { flips = 3, golden = 3, last = 12 }
Config.notify = { voyage = "" }
-- Gli inviti: quante scoperte deve fare chi arriva, i lanci d'oro per chi ha invitato e per chi arriva, quanti amici contano.
Config.invite = { finds = 3, golden = 5, welcome = 3, most = 20 }
-- I primi dieci passi di un giocatore nuovo, per vedere nei grafici di Roblox dove si ferma la gente (Rules.step).
Config.steps = {
	"Joined",
	"Loaded",
	"First throw",
	"Trained",
	"Second throw",
	"First hourglass",
	"5 throws",
	"5 creatures",
	"10 creatures",
	"First rebirth",
}
-- I distintivi di Roblox. `asset` 0: non ancora creato.
Config.badges = {
	{ id = "first", asset = 1423551768528078, name = "FIRST CREATURE", stat = "discoveries", goal = 1 },
	{ id = "fifty", asset = 1496554952245638, name = "FULL OF LIFE", stat = "discoveries", goal = 50 },
	{ id = "rebirth", asset = 851148064306156, name = "TIME REBORN", stat = "rebirths", goal = 1 },
	{ id = "guardian", asset = 605962945724740, name = "GUARDIAN BEATEN", stat = "guardians", goal = 1 },
	{ id = "eclipse", asset = 4432990886161537, name = "TOTAL ECLIPSE", stat = "Eclipse", goal = 1 },
}
-- Gli aggiornamenti del sabato: quando arrivano (ora del server) e cosa portano. Il tabellone in piazza fa il conto alla rovescia
-- solo per quelli scritti qui: niente date inventate. Vuoto finché il gioco non esce: il tabellone non c'è.
-- Esempio: { at = 1798822800, name = "MIDNIGHT PARTY" }, con il nome anche in lingue/testi.luau.
Config.updates = {} :: { { at: number, name: string } }
Config.newsRarity = 1000 -- da 1 su 1.000 lo sa tutto il server
Config.cooldownSlack = 0.4 -- il server accetta il lancio dopo un po' prima della fine: la rete non è puntuale
Config.maxPlayers = 6
-- I potenziamenti che l'Owner accende dal pannello, per `minutes` minuti al massimo: `most` è il moltiplicatore più alto, `quick` i tasti pronti.
Config.buffs = {
	{
		id = "cash",
		name = "CASH RUSH",
		word = "CASH",
		text = "Cash per second",
		icon = "icon_cash",
		color = "35C92B",
		most = 100,
		quick = { 2, 5, 10, 50 },
	},
	{
		id = "force",
		name = "FORCE FRENZY",
		word = "FORCE",
		text = "Force per hourglass flip",
		icon = "icon_power",
		color = "FF9A1A",
		most = 100,
		quick = { 2, 5, 10, 25 },
	},
	{
		id = "luck",
		name = "LUCKY CATCHES",
		word = "LUCK",
		text = "Luck of every throw",
		icon = "icon_luck",
		color = "39E667",
		most = 100,
		quick = { 2, 3, 5, 10 },
	},
	{
		id = "mark",
		name = "MARK CHANCE",
		word = "MARK CHANCE",
		text = "Odds of every special mark",
		icon = "icon_gem",
		color = "39C6FF",
		most = 20,
		quick = { 2, 3, 5, 10 },
	},
	{
		id = "size",
		name = "SIZE CHANCE",
		word = "SIZE CHANCE",
		text = "Odds of every bigger size",
		icon = "icon_star",
		color = "FFCF08",
		most = 20,
		quick = { 2, 3, 5, 10 },
	},
}
Config.buffMinutes = 120
-- TIME CHAOS, lo spettacolo del creatore (lavoro/ADMIN_ABUSE.md): `lengths` e `waits` sono minuti, le fasi quarti uguali della
-- durata. I moltiplicatori si moltiplicano con i potenziamenti, come fra loro tutte le fortune. `rain`: un'ondata di pacchi ogni tanti
-- secondi; `event`: l'evento del mondo che parte con la fase. Un pacco vale `cash` secondi di guadagno (almeno `least`) e con
-- probabilità `golden` un lancio d'oro, al massimo `most` a spettacolo. Chi c'è per `presence` della durata e alla fine è lì
-- riceve `golden` lanci d'oro e la scia `trail`.
export type Phase = {
	name: string,
	color: string,
	luck: number,
	cash: number?,
	mark: number?,
	size: number?,
	rain: number?,
	event: string?,
}
Config.chaos = {
	lengths = { 10, 30, 60 },
	waits = { 0, 5, 15, 60 },
	phases = {
		{ name = "THE PORTAL GOES WILD", color = "39E6FF", luck = 3, rain = 30 },
		{ name = "TIME TEMPEST", color = "FF5DA2", luck = 5, mark = 3 },
		{ name = "TIME GIANTS", color = "8B5CFF", luck = 5, size = 3, event = "guardian" },
		{ name = "GRAND FINALE", color = "FFB81E", luck = 10, cash = 2, rain = 20, event = "crack" },
	} :: { Phase },
	parcel = { count = 3, cash = 8, least = 20, golden = 0.04, most = 5, reach = 7, fall = 2.5, stay = 20 },
	presence = 0.6,
	golden = 5,
	trail = "chaos",
}
-- In coda al nome dei salvataggi e delle classifiche: cambiarlo fa ripartire tutti da zero. I dati di prima restano su Roblox, non letti.
Config.saves = "_3"
Config.autosave = 10 -- secondi fra un salvataggio e l'altro; chi esce viene salvato subito

return Config
