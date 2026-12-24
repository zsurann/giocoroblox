--!strict
-- Tutti i numeri del gioco. Niente tipi Roblox, così Lune lo può caricare.

export type Object = { id: string, name: string, price: number, income: number }
export type Era = { id: string, name: string, from: number, to: number, income: number, color: string }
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
	{ id = "crown", name = "Crown", price = 15000, income = 9 },
	{ id = "butterfly", name = "Butterfly", price = 1500000, income = 24 },
	{ id = "sword", name = "Sword", price = 100000000, income = 60 },
	{ id = "world", name = "Snow Globe", price = 15000000000, income = 150 },
	{ id = "carousel", name = "Carousel", price = 2000000000000, income = 380 },
	{ id = "orrery", name = "Orrery", price = 150000000000000, income = 950 },
} :: { Object }

-- In ordine: dalla più recente alla più antica. from/to in anni fa.
Config.eras = {
	{ id = "grandpa", name = "Grandpa Days", from = 10, to = 200, income = 1, color = "F4A259" },
	{ id = "pirate", name = "Pirate Age", from = 200, to = 500, income = 5, color = "2EC4B6" },
	{ id = "castle", name = "Castle Age", from = 500, to = 1500, income = 22, color = "7B6CF6" },
	{ id = "pharaoh", name = "Pharaoh Age", from = 1500, to = 10000, income = 100, color = "F2C14E" },
	{ id = "ice", name = "Ice Age", from = 10000, to = 1e6, income = 450, color = "8FD8FF" },
	{ id = "dino", name = "Dino Age", from = 1e6, to = 230e6, income = 2000, color = "6BBF59" },
	{ id = "lava", name = "Lava Age", from = 230e6, to = 4.5e9, income = 10000, color = "FF5A36" },
	{ id = "space", name = "Big Bang", from = 4.5e9, to = 13.8e9, income = 50000, color = "E85DFF" },
} :: { Era }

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
} :: { Mark }

-- Gittata in "epoche": 1.3 = tutta la prima e il 30% della seconda.
-- Da `lateFrom` in poi il prezzo cresce meno: ogni epoca in fondo rende solo 5 volte la precedente.
Config.reach =
	{ start = 1.3, step = 0.1, maxLevel = 67, baseCost = 15, costGrowth = 2.1, lateFrom = 32, lateGrowth = 1.25 }

Config.perfectZone = 0.3 -- parte centrale dell'epoca che vale PERFECT
-- La fortuna aumenta i pesi delle cose rare, tanto più quanto sono rare (Rules.sizeOutcomes). Queste si moltiplicano tra loro.
Config.maxStreak = 5 -- PERFECT di fila: il primo vale x2, il quinto x6
Config.hotEraLuck = 3
Config.goldenLuck = 10
Config.copyBonus = 0.1
Config.discoveryBonus = 0.1
Config.set = { every = 3, bonus = 2 } -- ogni 3 reperti diversi della stessa epoca, i suoi soldi raddoppiano
Config.friendBonus = 0.1

-- Rinascita: azzera soldi, gittata, oggetti e museo; aggiunge +100% soldi per sempre.
Config.rebirth = { firstFinds = 18, moreFinds = 6, cashBonus = 1 }

-- Ogni giorno (UTC): lanci d'oro in regalo e 3 missioni, le stesse per tutti.
Config.daily = { gift = 3, missions = 3, reward = 2 }
Config.missions = {
	{ id = "throws", text = "Throw 40 times", goal = 40 },
	{ id = "perfect", text = "Hit PERFECT 12 times", goal = 12 },
	{ id = "big", text = "Get 10 finds BIG or larger", goal = 10 },
	{ id = "streak", text = "Hit PERFECT 4 times in a row", goal = 4 },
	{ id = "marks", text = "Get 5 finds AMBER or rarer", goal = 5 },
} :: { Mission }

-- Codici regalo: la lista sta sul server (Codes.luau).
Config.codes = { maxLength = 30, every = 1 }

-- Classifica globale: posti letti, righe mostrate, secondi tra un aggiornamento e l'altro
Config.board = { size = 100, rows = 5, every = 60 }

-- Eventi a orario fisso (UTC), uguali in tutti i server: gli ultimi `seconds` di ogni periodo.
Config.eventTiming = { every = 900, seconds = 180 }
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
} :: { Event }

Config.trade = { maxItems = 4, countdown = 4, askSeconds = 30, blockSeconds = 60, saveTries = 4, historySize = 20 }

Config.offline = { maxHours = 8, efficiency = 0.5 }

Config.sweepSeconds = 1.8 -- tempo del cursore da un capo all'altro
Config.sweepEras = 6 -- oltre queste epoche il cursore rallenta in proporzione: il PERFECT non diventa impossibile
Config.maxThrowLag = 0.5 -- quanto indietro il server crede all'istante del tocco
-- Lo spettacolo di un lancio, in secondi: caricamento, volo, viaggio (più lungo per le epoche lontane), caduta nel museo.
-- In mezzo c'è la rivelazione, che cambia con la rarità (Config.reveals).
-- Per le copie è breve: si lancia spesso e non deve stancare. Una copia rara (1 su `rare`) ha lo spettacolo intero.
Config.show = {
	windup = 0.4,
	rare = 100,
	new = { flight = 1.1, tunnel = 1.4, perEra = 1.1, land = 1.3 },
	copy = { flight = 0.65, tunnel = 0.2, perEra = 0.05, land = 0.1 },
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
	copy = { open = 0.25, hold = 0.55 },
}
Config.revealsByMark = {
	{ "sand", "sand" },
	{ "honey", "honey" },
	{ "geode", "kaleido" },
	{ "hole", "constellation" },
	{ "shatter", "midnight" },
}
-- Le sfere del tempo: una per epoca attraversata, si prendono al volo. Ognuna aggiunge `luck` alla fortuna del lancio (x1.25, x1.5...).
-- Compaiono finché il viaggio non rallenta (`before`, in frazione) e restano `seconds`; `early` e `lag` sono gli scarti di rete accettati.
Config.orb = { luck = 0.25, seconds = 1.3, before = 0.86, early = 0.4, lag = 1 }
Config.newsRarity = 1000 -- da 1 su 1.000 lo sa tutto il server
Config.cooldownSlack = 0.4 -- il server accetta il lancio dopo un po' prima della fine: la rete non è puntuale
Config.maxPlayers = 6

return Config
