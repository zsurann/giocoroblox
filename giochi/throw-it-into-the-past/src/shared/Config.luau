--!strict
-- Tutti i numeri del gioco. Niente tipi Roblox, così Lune lo può caricare.

export type Object = { id: string, name: string, price: number, income: number }
export type Era = { id: string, name: string, from: number, to: number, income: number, color: string, ahead: boolean? }
export type Event = {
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

Config.objects = {
	{ id = "lotus", name = "Lotus", price = 0, income = 1 },
	{ id = "hourglass", name = "Hourglass", price = 100, income = 3 },
	{ id = "musicbox", name = "Music Box", price = 1500, income = 5 },
	{ id = "crown", name = "Crown", price = 15000, income = 9 },
	{ id = "lighthouse", name = "Lighthouse", price = 200000, income = 15 },
	{ id = "butterfly", name = "Butterfly", price = 1500000, income = 24 },
	{ id = "balloon", name = "Balloon", price = 15000000, income = 38 },
	{ id = "sword", name = "Sword", price = 100000000, income = 60 },
	{ id = "mask", name = "Mask", price = 1500000000, income = 95 },
	{ id = "world", name = "Snow Globe", price = 15000000000, income = 150 },
	{ id = "train", name = "Steam Train", price = 200000000000, income = 240 },
	{ id = "carousel", name = "Carousel", price = 2000000000000, income = 380 },
	{ id = "ship", name = "Ship", price = 20000000000000, income = 600 },
	{ id = "orrery", name = "Orrery", price = 150000000000000, income = 950 },
	{ id = "genie", name = "Magic Lamp", price = 3000000000000000, income = 1500 },
	{ id = "dragon", name = "Baby Dragon", price = 60000000000000000, income = 2400 },
} :: { Object }

-- In ordine: dalla più recente alla più antica. from/to in anni fa. Se ne può aggiungere una in ogni punto: la gittata dei
-- salvataggi vecchi si adatta da sola (Rules.repair). Da rifare: `reach.maxLevel` e il conto dei tempi (tests/pacing.luau).
Config.eras = {
	{ id = "grandpa", name = "Grandpa Days", from = 10, to = 200, income = 1, color = "F4A259" },
	{ id = "pirate", name = "Pirate Age", from = 200, to = 400, income = 5, color = "2EC4B6" },
	{ id = "samurai", name = "Samurai Age", from = 400, to = 700, income = 22, color = "FF6F91" },
	{ id = "castle", name = "Castle Age", from = 700, to = 1000, income = 100, color = "7B6CF6" },
	{ id = "viking", name = "Viking Age", from = 1000, to = 1500, income = 450, color = "D6455A" },
	{ id = "pharaoh", name = "Pharaoh Age", from = 1500, to = 10000, income = 2000, color = "F2C14E" },
	{ id = "atlantis", name = "Lost Atlantis", from = 10000, to = 20000, income = 10000, color = "2F9BFF" },
	{ id = "ice", name = "Ice Age", from = 20000, to = 1e6, income = 50000, color = "8FD8FF" },
	{ id = "dino", name = "Dino Age", from = 1e6, to = 230e6, income = 250000, color = "6BBF59" },
	{ id = "lava", name = "Lava Age", from = 230e6, to = 4.5e9, income = 1.25e6, color = "FF5A36" },
	{ id = "space", name = "Big Bang", from = 4.5e9, to = 13.8e9, income = 6.25e6, color = "E85DFF" },
	-- il Futuro: si lancia dal Portale di sopra, dopo la prima rinascita. Gli anni sono quelli che mancano.
	{ id = "neon", name = "Neon City", from = 50, to = 200, income = 4000, color = "FF2FB3", ahead = true },
	{ id = "robot", name = "Robot Age", from = 200, to = 2000, income = 80000, color = "FF9A3D", ahead = true },
	{ id = "mars", name = "Mars Colony", from = 2000, to = 1e6, income = 1.6e6, color = "D9573F", ahead = true },
	{ id = "end", name = "End of Time", from = 1e6, to = 1e12, income = 3.2e7, color = "FFE9B8", ahead = true },
} :: { Era }
Config.past = 11 -- le prime sono il passato, le altre il futuro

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

-- Gittata in "epoche": 1.3 = tutta la prima e il 30% della seconda.
-- Da `lateFrom` in poi il prezzo cresce meno: ogni epoca in fondo rende solo 5 volte la precedente.
Config.reach =
	{ start = 1.3, step = 0.1, maxLevel = 97, baseCost = 15, costGrowth = 2.1, lateFrom = 32, lateGrowth = 1.25 }

-- Il Portale del Futuro: un'altra gittata, a livelli. Al livello 0 è chiuso; il primo lo apre.
Config.leap = { rebirths = 1, start = 0.2, step = 0.1, maxLevel = 38, baseCost = 8e9, costGrowth = 2.4 }

Config.perfectZone = 0.3 -- parte centrale dell'epoca che vale PERFECT
-- La fortuna aumenta i pesi delle cose rare, tanto più quanto sono rare (Rules.sizeOutcomes). Queste si moltiplicano tra loro.
Config.maxStreak = 5 -- PERFECT di fila: il primo vale x2, il quinto x6
Config.hotEraLuck = 3
Config.goldenLuck = 10
Config.copyBonus = 0.1
Config.discoveryBonus = 0.1
Config.set = { every = 4, bonus = 2 } -- ogni 4 reperti diversi della stessa epoca, i suoi soldi raddoppiano
Config.friendBonus = 0.1

-- Rinascita: azzera soldi, gittata, oggetti e museo; aggiunge +100% soldi per sempre.
Config.rebirth = { firstFinds = 36, moreFinds = 12, cashBonus = 1 }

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
		text = "Start every rebirth with +%d reach",
		each = { 2 },
		step = 2,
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
Config.museum = { eras = 4, columns = 8 }

-- Officina: quante copie si fondono per salire dal segno 1 al 2, dal 2 al 3, dal 3 al 4. Più su ci vogliono la capsula o la fortuna.
-- Ogni copia vale +10%: il costo resta sotto ciò che il segno nuovo rende in più, così fondere conviene sempre.
Config.fuse = { 5, 9, 14 }

-- Capsula del tempo: un reperto sepolto per `seconds` riemerge con un segno in più, fino a `top`.
Config.capsule = { seconds = 20 * 3600, top = 5 }

-- Visitatori: ne arriva uno ogni `every` secondi e resta `stay`. Andando via lascia `tip` secondi di guadagno;
-- se un lancio esaudisce il suo desiderio ne dà `gift`, più i lanci d'oro. `leave` è il tempo per salutare.
Config.visitor = { first = 45, every = 150, stay = 80, leave = 7, tip = 20, gift = 60, golden = 1 }

-- Ogni giorno (UTC): lanci d'oro in regalo e 3 missioni, le stesse per tutti.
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

ladder("throws", "Throws", "🚀", { 1, 100, 1000 }, "PORTAL PRO")
ladder("perfect", "PERFECT throws", "🎯", { 100, 500 }, "SHARPSHOOTER")
ladder("streak", "PERFECT in a row", "🔥", { 12, 25 }, "UNSTOPPABLE")
ladder("orbs", "Time orbs caught", "🔮", { 200, 1000 }, "ORB CHASER")
ladder("discoveries", "Different finds", "📖", { 48, 80, 128 }, "MASTER CURATOR")
ladder("ages", "Complete ages", "🏛️", { 1, 8 }, "AGE ARCHITECT")
ladder("best", "Rarity (1 in N)", "💎", { 10000, 100000 }, "LUCKY STAR")
for _, mark in Config.marks do
	ladder(mark.id, `Find a {mark.id} relic`, "✨", { 1 }, `{string.upper(mark.id)} SCOUT`)
end
ladder("fused", "Copies fused", "⚒️", { 10, 100 }, "RELIC SMITH")
ladder("capsules", "Capsules opened", "🎁", { 1, 10 }, "TIME DIGGER")
ladder("visitors", "Happy visitors", "💚", { 10, 50 }, "STAR HOST")
ladder("shards", "Time shards found", "🔷", { 5, 25, 45 }, "TIME EXPLORER")
ladder("cracks", "Time cracks closed", "⚡", { 1, 10 }, "TIME MENDER")
ladder("trades", "Trades completed", "🤝", { 1, 25 }, "DEAL MAKER")
ladder("rebirths", "Rebirths", "🌀", { 1, 5 }, "TIME LORD")
ladder("cash", "Lifetime cash", "💵", { 1e11, 1e15 }, "MUSEUM TYCOON")

-- Gli stili: solo bellezza, si sbloccano giocando. `need` è il traguardo da raggiungere; il primo di ogni tipo è di tutti.
-- Il portale colora lo squarcio per chi lo sceglie, la scia si vede dietro di lui da tutti, la festa scoppia sui suoi reperti nuovi.
export type Style = { id: string, name: string, need: string?, colors: { string } }
Config.styleKinds = { "portal", "trail", "party" }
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
	trail = {
		{ id = "auto", name = "REBIRTH COLORS", colors = { "5FF2FF", "FFD04A", "FF4D8D" } },
		{ id = "berry", name = "BERRY", need = "perfect_100", colors = { "FF8AD0", "FF2E74" } },
		{ id = "ocean", name = "OCEAN", need = "orbs_200", colors = { "B8FFF4", "19C3E6", "1B4BFF" } },
		{ id = "magma", name = "MAGMA", need = "fused_10", colors = { "FFF1A8", "FF8A1F", "D31C2B" } },
		{ id = "frost", name = "FROST", need = "capsules_1", colors = { "FFFFFF", "A8E6FF", "7FA6FF" } },
		{ id = "galaxy", name = "GALAXY", need = "discoveries_80", colors = { "FFE9FF", "B45CFF", "3A1FA8" } },
		{ id = "bullion", name = "BULLION", need = "cash_100000000000", colors = { "FFFBE0", "FFD23F", "FF9F1C" } },
		{
			id = "rainbow",
			name = "RAINBOW",
			need = "streak_25",
			colors = { "FF4D8D", "FFD23F", "7CFF6B", "39E6FF", "B45CFF" },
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

-- Codici regalo: la lista sta sul server (Codes.luau).
Config.codes = { maxLength = 30, every = 1 }

-- Classifica globale: posti letti, righe mostrate, secondi tra un aggiornamento e l'altro
-- `rows` sono le righe sullo schermo, `world` quelle sui tabelloni in piazza.
Config.board = { size = 100, rows = 5, world = 8, every = 60 }

-- Eventi a orario fisso (UTC), uguali in tutti i server: gli ultimi `seconds` di ogni periodo.
Config.eventTiming = { every = 900, seconds = 180 }
-- La notte cade in ogni periodo, lontana dagli eventi: comincia dopo `from` secondi, dura `seconds`, e il sole ci mette `dusk` a calare.
Config.night = { from = 330, seconds = 180, dusk = 12 }
Config.events = {
	{ id = "storm", name = "TIME STORM", text = "Luck x4", color = "FF5DA2", luck = 4, copies = 1, sweep = 1 },
	{
		id = "echo",
		name = "ECHO",
		text = "Every throw counts twice",
		color = "4FE3C1",
		luck = 1,
		copies = 2,
		sweep = 1,
	},
	{
		id = "slow",
		name = "SLOW TIME",
		text = "The marker is 2x slower",
		color = "7FB2FF",
		luck = 1,
		copies = 1,
		sweep = 2,
	},
	{
		id = "crack",
		name = "TIME CRACK",
		text = "Everyone throws to close it",
		color = "B45CFF",
		luck = 1,
		copies = 1,
		sweep = 1,
	},
} :: { Event }
-- La Crepa nel tempo: ogni lancio la ricuce di 1, un PERFECT di `perfect`. Ne servono `perPlayer` per giocatore.
-- Se si chiude in tempo, chi ha aiutato riceve `seconds` di guadagno e i lanci d'oro.
Config.crack = { perPlayer = 12, perfect = 2, seconds = 120, golden = 2 }

-- Le epoche a piedi (Lands): ogni scheggia vale `seconds` di guadagno, la quinta anche `golden` lanci d'oro.
Config.shard = { seconds = 60, golden = 3 }

export type Pal = {
	id: string, -- il modello è `pal_<id>`
	name: string,
	era: string, -- arriva con le cinque schegge di questa epoca
	kind: "cash" | "luck" | "gift",
	base: number, -- bonus al livello 1
	step: number, -- in più a ogni livello
}
-- I Compagni del tempo: uno alla volta segue il giocatore. Crescono a ogni lancio fatto insieme.
Config.pals = {
	{ id = "ticktock", name = "TICK-TOCK", era = "grandpa", kind = "cash", base = 0.05, step = 0.01 },
	{ id = "parrot", name = "CAPTAIN BEAK", era = "pirate", kind = "gift", base = 0.25, step = 0.05 },
	{ id = "kitsune", name = "SAKURA", era = "samurai", kind = "luck", base = 0.04, step = 0.01 },
	{ id = "dragonet", name = "PEBBLE", era = "castle", kind = "cash", base = 0.08, step = 0.015 },
	{ id = "raven", name = "RUNE", era = "viking", kind = "luck", base = 0.05, step = 0.01 },
	{ id = "scarab", name = "GOLDIE", era = "pharaoh", kind = "cash", base = 0.12, step = 0.02 },
	{ id = "seahorse", name = "BUBBLES", era = "atlantis", kind = "cash", base = 0.15, step = 0.02 },
	{ id = "mammoth", name = "SNOWBALL", era = "ice", kind = "gift", base = 0.5, step = 0.1 },
	{ id = "raptor", name = "CHOMP", era = "dino", kind = "luck", base = 0.1, step = 0.015 },
	{ id = "salamander", name = "EMBER", era = "lava", kind = "cash", base = 0.2, step = 0.025 },
	{ id = "nebula", name = "NEBULA", era = "space", kind = "luck", base = 0.15, step = 0.02 },
	{ id = "hologato", name = "PIXEL", era = "neon", kind = "cash", base = 0.18, step = 0.025 },
	{ id = "boltpup", name = "BOLT", era = "robot", kind = "gift", base = 0.75, step = 0.15 },
	{ id = "martian", name = "ZIP", era = "mars", kind = "luck", base = 0.18, step = 0.02 },
	{ id = "eternal", name = "ETERNITY", era = "end", kind = "luck", base = 0.25, step = 0.03 },
} :: { Pal }
Config.palLevels = 10
Config.palGrowth = 15 -- passi per il livello 2; il 3 ne chiede il doppio, il 4 il triplo... Un lancio è un passo, un PERFECT due

Config.trade = { maxItems = 4, countdown = 4, askSeconds = 30, blockSeconds = 60, saveTries = 4, historySize = 20 }

Config.offline = { maxHours = 8, efficiency = 0.5, rootHours = 2, rootEfficiency = 0.1 } -- `root`: per livello di DEEP ROOTS

Config.sweepSeconds = 1.8 -- tempo del cursore da un capo all'altro
Config.sweepEras = 6 -- oltre queste epoche il cursore rallenta in proporzione: il PERFECT non diventa impossibile
Config.maxThrowLag = 0.5 -- quanto indietro il server crede all'istante del tocco
-- Lo spettacolo di un lancio, in secondi: caricamento, volo, viaggio (più lungo per le epoche lontane), caduta nel museo.
-- In mezzo c'è la rivelazione, che cambia con la rarità (Config.reveals).
-- Per le copie è breve: si lancia spesso e non deve stancare. Una copia rara (1 su `rare`) ha lo spettacolo intero.
Config.show = {
	windup = 0.4,
	rare = 100,
	longest = 8, -- da questa epoca in poi il viaggio non si allunga: si corre di più
	-- `breach`: il rallentatore in più davanti all'anello, dopo l'ultima sfera
	new = { flight = 1.4, tunnel = 1.4, perEra = 1.1, breach = 0.6, land = 1.3 },
	copy = { flight = 0.65, tunnel = 0.2, perEra = 0.05, breach = 0, land = 0.1 },
}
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
-- Le sfere del tempo: una per epoca attraversata, si prendono al volo. Ognuna aggiunge `luck` alla fortuna del lancio (x1.25, x1.5...).
-- Compaiono finché il viaggio non rallenta (`before`, in frazione) e restano `seconds`; `early` e `lag` sono gli scarti di rete accettati.
Config.orb = { luck = 0.25, seconds = 1.3, before = 0.86, early = 0.4, lag = 1 }
Config.newsRarity = 1000 -- da 1 su 1.000 lo sa tutto il server
Config.cooldownSlack = 0.4 -- il server accetta il lancio dopo un po' prima della fine: la rete non è puntuale
Config.maxPlayers = 6

return Config
