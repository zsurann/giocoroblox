--!strict
-- Tutti i numeri del gioco. Niente tipi Roblox, così Lune lo può caricare.

export type Object = { id: string, name: string, price: number, income: number }
export type Era = { id: string, name: string, from: number, to: number, income: number, color: string }
export type Event = {
	id: string,
	name: string,
	text: string,
	color: string,
	luck: number, -- moltiplica i pesi delle taglie grandi
	copies: number, -- reperti per lancio
	sweep: number, -- quanto rallenta il cursore
}
export type Size = { id: string, weight: number, income: number, scale: number, color: string }

local Config = {}

Config.objects = {
	{ id = "seed", name = "Seed", price = 0, income = 1 },
	{ id = "coin", name = "Coin", price = 80, income = 3 },
	{ id = "bone", name = "Bone", price = 8000, income = 9 },
	{ id = "duck", name = "Duck", price = 1000000, income = 25 },
	{ id = "phone", name = "Phone", price = 100000000, income = 70 },
	{ id = "pizza", name = "Pizza", price = 5000000000, income = 200 },
} :: { Object }

-- In ordine: dalla più recente alla più antica. from/to in anni fa.
Config.eras = {
	{ id = "grandpa", name = "Grandpa Days", from = 10, to = 200, income = 1, color = "F4A259" },
	{ id = "pirate", name = "Pirate Age", from = 200, to = 500, income = 5, color = "2EC4B6" },
	{ id = "castle", name = "Castle Age", from = 500, to = 1500, income = 22, color = "7B6CF6" },
	{ id = "pharaoh", name = "Pharaoh Age", from = 1500, to = 10000, income = 100, color = "F2C14E" },
	{ id = "ice", name = "Ice Age", from = 10000, to = 1e6, income = 450, color = "8FD8FF" },
	{ id = "dino", name = "Dino Age", from = 1e6, to = 230e6, income = 2000, color = "6BBF59" },
} :: { Era }

Config.sizes = {
	{ id = "Normal", weight = 74, income = 1, scale = 1, color = "FFFFFF" },
	{ id = "Big", weight = 20, income = 2, scale = 1.2, color = "7CFF6B" },
	{ id = "Huge", weight = 5, income = 5, scale = 1.45, color = "6BC8FF" },
	{ id = "Colossal", weight = 1, income = 15, scale = 1.8, color = "FFB800" },
} :: { Size }

-- Gittata in "epoche": 1.3 = tutta la prima e il 30% della seconda.
Config.reach = { start = 1.3, step = 0.1, maxLevel = 47, baseCost = 15, costGrowth = 1.9 }

Config.perfectZone = 0.3 -- parte centrale dell'epoca che vale PERFECT
Config.perfectLuck = 2
Config.hotEraLuck = 3
Config.copyBonus = 0.1
Config.discoveryBonus = 0.1
Config.friendBonus = 0.1

-- Rinascita: azzera soldi, gittata, oggetti e museo; aggiunge +100% soldi per sempre.
Config.rebirth = { firstFinds = 18, moreFinds = 6, cashBonus = 1 }

-- Eventi a orario fisso (UTC), uguali in tutti i server: gli ultimi `seconds` di ogni periodo.
Config.eventTiming = { every = 900, seconds = 180 }
Config.events = {
	{ id = "storm", name = "TIME STORM", text = "Bigger finds x4", color = "FF5DA2", luck = 4, copies = 1, sweep = 1 },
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
Config.maxThrowLag = 0.5 -- quanto indietro il server crede all'istante del tocco
-- Lo spettacolo di un lancio, in secondi: caricamento, volo, viaggio (più lungo per le epoche lontane), rivelazione, caduta nel museo.
-- Per le copie è breve: si lancia spesso e non deve stancare.
Config.show = {
	windup = 0.4,
	new = { flight = 1.1, tunnel = 0.9, perEra = 0.22, reveal = 2.7, land = 1.3 },
	copy = { flight = 0.65, tunnel = 0.2, perEra = 0.05, reveal = 0.8, land = 0.1 },
}
Config.cooldownSlack = 0.4 -- il server accetta il lancio dopo un po' prima della fine: la rete non è puntuale
Config.maxPlayers = 6

return Config
