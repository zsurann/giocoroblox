--!strict
-- I remote del gioco: li crea il server, il client li aspetta.
-- Dal client:
--   Throw(istante del tocco, lancio d'oro?, verso il futuro?, freno: l'epoca da non superare?)
--   BuyBag(), BuyHourglass(), BuyTrail(id), Rebirth(), Tree(ramo), Code(testo)
--   Train(azione): "start", "stop", "grain" quando si tocca il granello d'oro
--   Settings(musica, effetti, grafica leggera, richieste), Claim(id), Title(id), Style(tipo, id)
--   Shard(epoca, numero): presa una scheggia del tempo visitando un'epoca
--   Pal(id): il compagno che segue, "" per nessuno
--   Board(vero/falso): mostrare o no la classifica, per ritrovarla così al rientro
--   Orb(numero): presa una sfera del tempo durante il viaggio
--   Pen(azione, chiave?): "equip" mette o toglie una creatura dal recinto, "best" sceglie le migliori, "slot" compra un posto,
--     "sell" vende le copie in più (di una, o di tutte quelle fuori dal recinto)
--   Trade(azione, argomento): "ask" e "decline" con userId, "offer" con la chiave, "ready" con vero/falso, "cancel"
--   Workshop(azione, chiave?): "fuse" fonde le copie, "bury" seppellisce nella capsula del tempo, "dig" la scava
-- Dal server:
--   State(Rules.Save, amici, soldi da spento?): al proprietario, dopo ogni cambiamento
--   Train(Sand): a chi si allena, a ogni giro della Clessidra; con `grain` è comparso un granello d'oro
--   Threw(Throw): a tutti, a ogni lancio valido
--   Orb({ size, mark, rarity }): il reperto dopo una sfera: uguale o migliore
--   News(News): a tutti all'atterraggio di una rarità, solo al proprietario per una scoperta
--   Code(riuscito, messaggio): la risposta a un codice
--   Workshop(azione, chiave, taglia, segno): fatto; il reperto com'è adesso
--   Board({ Rules.Rank }): i primi della classifica globale, all'ingresso e ogni minuto
--   Notice(testo): un avviso da mostrare
--   History({ Rules.PastTrade }): gli ultimi scambi, all'ingresso e dopo ogni scambio
--   TradeAsk(userId): qualcuno vuole scambiare
--   Trade(TradeView?): lo scambio in corso visto da un lato, nil quando finisce

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

export type Throw = {
	userId: number,
	object: string,
	era: number,
	stage: number,
	years: number,
	perfect: boolean,
	frame: boolean, -- FROZEN SECOND
	size: number,
	mark: number,
	isNew: boolean,
	full: boolean, -- scoperta o rarità: spettacolo intero
	golden: boolean,
	copies: number,
	rarity: number, -- 1 su `rarity`
	luck: number, -- prima delle sfere
}

-- `rush` è l'ora del server in cui finisce la frenesia, `grain` quella in cui il granello d'oro svanisce.
export type Sand = { gained: number, force: number, rush: number, grain: number? }

export type News = {
	userId: number,
	name: string,
	key: string,
	size: number,
	mark: number,
	rarity: number,
	isNew: boolean,
}

export type TradeItem = { key: string, size: number, mark: number, copies: number }
export type TradeView = {
	partner: string,
	mine: { TradeItem },
	theirs: { TradeItem },
	sendable: { TradeItem }, -- i miei reperti che l'altro può ricevere
	meReady: boolean,
	theyReady: boolean,
	endsAt: number?, -- ora del server in cui lo scambio si chiude
	saving: boolean, -- accettato: si sta salvando e non si può più fermare
}

local function remote(name: string): RemoteEvent
	if RunService:IsServer() then
		local event = Instance.new("RemoteEvent")
		event.Name = name
		event.Parent = ReplicatedStorage
		return event
	end
	return ReplicatedStorage:WaitForChild(name) :: RemoteEvent
end

return {
	TRADED = "Trade complete!", -- la Notice di uno scambio riuscito
	Throw = remote("Throw"),
	BuyHourglass = remote("BuyHourglass"),
	BuyTrail = remote("BuyTrail"),
	Train = remote("Train"),
	BuyBag = remote("BuyBag"),
	Rebirth = remote("Rebirth"),
	Tree = remote("Tree"),
	Settings = remote("Settings"),
	Claim = remote("Claim"),
	Title = remote("Title"),
	Style = remote("Style"),
	Shard = remote("Shard"),
	Pal = remote("Pal"),
	Code = remote("Code"),
	Board = remote("Board"),
	Pen = remote("Pen"),
	Workshop = remote("Workshop"),
	State = remote("State"),
	Threw = remote("Threw"),
	Orb = remote("Orb"),
	News = remote("News"),
	Notice = remote("Notice"),
	History = remote("History"),
	TradeAsk = remote("TradeAsk"),
	Trade = remote("Trade"),
}
