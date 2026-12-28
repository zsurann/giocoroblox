--!strict
-- La trattativa tra due giocatori. Ogni modifica annulla i "pronto" di entrambi, e lo scambio
-- parte solo dopo qualche secondo in cui nessuno ha toccato nulla.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Update = require(script.Parent.Update)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)

type Host = {
	save: (Player) -> Rules.Save?,
	commit: (Player, { string }, Player, { string }) -> boolean, -- può attendere i salvataggi
}
type Deal = {
	players: { Player },
	offers: { { string } },
	ready: { boolean },
	revision: number,
	endsAt: number?,
	saving: boolean, -- da qui in poi nessuno può più cambiare o fermare lo scambio
}

local Trade = {}

local host: Host
local deals: { [Player]: Deal } = {}
local lastAction: { [Player]: number } = {}
-- "chi chiede_a chi" -> scadenza. Restano poche stringhe anche dopo l'uscita: così un blocco vale al rientro.
local asked: { [string]: number } = {}
local blocked: { [string]: number } = {}

local function pair(from: Player, to: Player): string
	return `{from.UserId}_{to.UserId}`
end

local function isLive(stamps: { [string]: number }, key: string): boolean
	return (stamps[key] or 0) > os.clock()
end

local function saveOf(player: Player): Rules.Save
	local save = host.save(player)
	assert(save, "scambio senza salvataggio")
	return save
end

local function push(deal: Deal)
	for index, player in deal.players do
		local other = deal.players[3 - index]
		local mine, theirs = saveOf(player), saveOf(other)
		local function items(save: Rules.Save, keys: { string }): { Net.TradeItem }
			local list: { Net.TradeItem } = {}
			for _, key in keys do
				local find = save.finds[key]
				table.insert(list, { key = key, size = find.size, mark = find.mark, copies = find.copies })
			end
			return list
		end
		local sendable = {}
		for _, object in Config.objects do
			for _, era in Config.eras do
				local key = Rules.key(object.id, era.id)
				if mine.finds[key] and Rules.canReceive(theirs, key) then
					table.insert(sendable, key)
				end
			end
		end
		Net.Trade:FireClient(
			player,
			{
				partner = other.DisplayName,
				mine = items(mine, deal.offers[index]),
				theirs = items(theirs, deal.offers[3 - index]),
				sendable = items(mine, sendable),
				meReady = deal.ready[index],
				theyReady = deal.ready[3 - index],
				endsAt = deal.endsAt,
				saving = deal.saving,
			} :: Net.TradeView
		)
	end
end

local function close(deal: Deal, message: string)
	for _, player in deal.players do
		if deals[player] == deal then -- può essere uscito mentre si salvava
			deals[player] = nil
			Net.Trade:FireClient(player, nil)
			Net.Notice:FireClient(player, message)
		end
	end
end

local function changed(deal: Deal)
	deal.revision += 1
	deal.endsAt = nil
end

local function canTrade(player: Player): boolean
	return player:GetAttribute("CanTrade") == true and host.save(player) ~= nil and not deals[player]
end

local function ask(player: Player, userId: unknown)
	local target = if type(userId) == "number" then Players:GetPlayerByUserId(userId) else nil
	if not target or target == player or not canTrade(player) then
		return
	end
	blocked[pair(target, player)] = nil -- chi chiede ha cambiato idea su un suo rifiuto
	local accepting = isLive(asked, pair(target, player))
	if
		not canTrade(target)
		or (not accepting and not saveOf(target).settings.trades)
		or isLive(blocked, pair(player, target))
	then
		Net.Notice:FireClient(player, `{target.DisplayName} can't trade right now`)
		return
	end
	if accepting then -- lo aveva chiesto l'altro: si comincia
		asked[pair(target, player)] = nil
		local deal: Deal = {
			players = { player, target },
			offers = { {}, {} },
			ready = { false, false },
			revision = 0,
			saving = false,
		}
		deals[player], deals[target] = deal, deal
		push(deal)
		return
	end
	if not isLive(asked, pair(player, target)) then
		asked[pair(player, target)] = os.clock() + Config.trade.askSeconds
		Net.TradeAsk:FireClient(target, player.UserId)
	end
	Net.Notice:FireClient(player, `You asked {target.DisplayName} to trade`)
end

local function decline(player: Player, userId: unknown)
	local asker = if type(userId) == "number" then Players:GetPlayerByUserId(userId) else nil
	if asker and isLive(asked, pair(asker, player)) then
		asked[pair(asker, player)] = nil
		blocked[pair(asker, player)] = os.clock() + Config.trade.blockSeconds
		Net.Notice:FireClient(asker, `{player.DisplayName} can't trade right now`)
	end
end

local function toggleOffer(deal: Deal, index: number, key: unknown)
	if type(key) ~= "string" then
		return
	end
	local offer = deal.offers[index]
	local position = table.find(offer, key)
	if position then
		table.remove(offer, position)
	elseif
		#offer < Config.trade.maxItems
		and saveOf(deal.players[index]).finds[key]
		and Rules.canReceive(saveOf(deal.players[3 - index]), key)
	then
		table.insert(offer, key)
	else
		return
	end
	deal.ready = { false, false }
	changed(deal)
	push(deal)
end

local function setReady(deal: Deal, index: number, ready: unknown)
	if type(ready) ~= "boolean" or #deal.offers[1] == 0 or #deal.offers[2] == 0 then
		return
	end
	deal.ready[index] = ready
	changed(deal)
	if deal.ready[1] and deal.ready[2] then
		deal.endsAt = workspace:GetServerTimeNow() + Config.trade.countdown
		local revision = deal.revision
		local a, b = deal.players[1], deal.players[2]
		task.delay(Config.trade.countdown, function()
			if deals[a] == deal and deal.revision == revision then
				deal.saving, deal.endsAt = true, nil
				push(deal)
				local done = host.commit(a, deal.offers[1], b, deal.offers[2])
				close(deal, if done then Net.TRADED else "The trade didn't work. Nothing was moved.")
			end
		end)
	end
	push(deal)
end

function Trade.isTrading(player: Player): boolean
	return deals[player] ~= nil
end

-- Da chiamare prima di togliere il salvataggio di chi esce.
function Trade.leave(player: Player)
	lastAction[player] = nil
	local deal = deals[player]
	if deal and deal.saving then
		deals[player] = nil -- lo scambio si chiude da solo; chi è uscito lo ritrova al rientro
	elseif deal then
		close(deal, `{player.DisplayName} left the trade`)
	end
end

function Trade.start(newHost: Host)
	host = newHost
	Net.Trade.OnServerEvent:Connect(function(player: Player, action: unknown, argument: unknown)
		if not host.save(player) or os.clock() - (lastAction[player] or -1) < 0.08 then
			return
		end
		if Update.closing(20) and action ~= "cancel" and action ~= "decline" then
			return
		end
		lastAction[player] = os.clock()
		if action == "ask" then
			ask(player, argument)
			return
		elseif action == "decline" then
			decline(player, argument)
			return
		end
		local deal = deals[player]
		if not deal or deal.saving then
			return
		end
		local index = if deal.players[1] == player then 1 else 2
		if action == "offer" then
			toggleOffer(deal, index, argument)
		elseif action == "ready" then
			setReady(deal, index, argument)
		elseif action == "cancel" then
			close(deal, `{player.DisplayName} closed the trade`)
		end
	end)
end

return Trade
