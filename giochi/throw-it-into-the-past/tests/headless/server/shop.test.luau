--!nocheck
-- Il negozio sul server: all'Owner tutto arriva gratis e senza finestre, i suoi regali arrivano una volta sola anche a chi è
-- uscito, gli altri non hanno nessuna scorciatoia; con numeri veri si paga, si consegna e la stessa ricevuta non vale due volte.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local server = game.ServerScriptService.Server
local Owner, Analytics = require(server.Owner), require(server.Analytics)
local rs = game.ReplicatedStorage
local Rules, Config = require(rs.Shared.Rules), require(rs.Shared.Config)
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
local id, other, name = a.UserId, b.UserId, b.Name
Owner.is = function(player)
	return player.UserId == id
end
local sold = 0
local purchase = Analytics.purchase
Analytics.purchase = function(...)
	sold += 1
	purchase(...)
end
headless.users = { [other] = { Name = name }, [998877] = { Name = "NeverPlayed" } }
headless.purchase = true

local function listen(player)
	headless.client(
		player,
		[[
		local rs = game.ReplicatedStorage
		_G.notices = {}
		rs.State.OnClientEvent:Connect(function(s) _G.last = s end)
		rs.Notice.OnClientEvent:Connect(function(text) table.insert(_G.notices, text) end)
		rs.Owner.OnClientEvent:Connect(function(ok, _, action, message)
			if action == "give" then _G.ok, _G.message = ok, message end
		end)
		rs.Settings:FireServer(50, 50, false, true)
	]]
	)
	task.wait(0.3)
end
local function state(player)
	return headless.client(player, "return _G.last")
end
local function heard(player, words) -- quanti avvisi con quelle parole
	return headless.client(
		player,
		[[
		local count = 0
		for _, text in _G.notices do count += if string.find(text, ..., 1, true) then 1 else 0 end
		return count
	]],
		words
	)
end
local function buy(player, ...)
	headless.client(player, "game.ReplicatedStorage.Buy:FireServer(...)", ...)
	task.wait(1.4)
end
local function give(player, ...)
	headless.client(player, "_G.ok, _G.message = nil, nil game.ReplicatedStorage.Owner:FireServer('give', ...)", ...)
	local deadline = os.clock() + 10
	repeat
		task.wait(0.2)
	until headless.client(player, "return _G.ok ~= nil") or os.clock() > deadline or player ~= a
	return headless.client(player, "return _G.ok, _G.message")
end
local function wait(what, test)
	local deadline = os.clock() + 40
	while not test() do
		assert(os.clock() < deadline, what)
		task.wait(0.5)
	end
end
local function rejoin()
	headless.leave(b)
	task.wait(4)
	b = headless.join(other, name)
	b:WaitForChild("leaderstats", 20)
	listen(b)
end
task.wait(3)
listen(a)
listen(b)
a:SetAttribute("CanBuyThrows", false) -- il limite di legge è sui pagamenti: l'Owner non paga
b:SetAttribute("CanBuyThrows", true)

-- Prima senza numeri, come un prodotto appena scritto: nessuno può comprarlo. Con i numeri si prova più sotto.
for _, list in { Config.passes, Config.products } do
	for _, thing in list do
		thing.asset = 0
	end
end

-- Chi non è l'Owner: niente azioni sue, niente scorciatoia, anche con richieste storte
for _, product in Config.products do
	headless.client(
		b,
		"local rs, id, me = game.ReplicatedStorage, ... rs.Buy:FireServer(id) rs.Owner:FireServer('give', me, id)",
		product.id,
		other
	)
	task.wait(0.3)
end
buy(b, "gift_vip", id)
buy(b, "gift_vip", other)
buy(b, { "gift_vip" }, true)
give(b, name, "gift_vip")
assert(#headless.purchasePrompts == 0 and headless.client(b, "return _G.ok == nil"), "una scorciatoia per tutti")
for _, player in { a, b } do
	local save = state(player)
	assert(next(save.given) == nil and #save.receipts == 0 and not save.season.premium, "arrivato senza pagare")
end
assert(not workspace:GetAttribute("ServerLuck"))

-- L'Owner prende tutto il catalogo, anche con due tocchi di fila. I due lanci insieme non servono più a chi li ha già
for _, product in Config.products do
	local before = #state(a).receipts
	headless.client(a, "local r, id = game.ReplicatedStorage.Buy, ... r:FireServer(id) r:FireServer(id)", product.id)
	task.wait(1.4)
	local save, new = state(a), if product.id == "gift_hands" then 0 else 1
	assert(#save.receipts == before + new, `{product.id}: {#save.receipts - before} consegne`)
	assert(not product.pass or new == 0 or save.given[product.pass], product.id)
end
local save = state(a)
assert(save.season.premium and save.boosts.cash > 800 and save.boosts.luck > 800 and Rules.hands(save) == 3)
assert(workspace:GetAttribute("ServerLuckBy") == a.DisplayName, "la fortuna per tutti non parte")
buy(a, "gift_vip")
buy(a, "season")
assert(#state(a).receipts == #save.receipts, "ciò che si ha già arriva di nuovo")

-- Dal negozio a un amico, e dal pannello a chi è qui
buy(a, "gift_cash2", other)
wait("il regalo dal negozio non arriva", function()
	return state(b).given.cash2
end)
assert(heard(b, "gave you") == 1)
local ok, message = give(a, other, "gift_cash2")
assert(ok == false and string.find(message, "already has it"), "regalato due volte")
assert(give(a, other, "boost_cash"))
wait("il potenziamento regalato non arriva", function()
	return (state(b).boosts.cash or 0) > 0
end)
for _, case in
	{
		{ 0, "gift_vip" },
		{ 0 / 0, "gift_vip" },
		{ 1.5, "gift_vip" },
		{ 998877, "gift_vip" },
		{ "NeverPlayed", "gift_vip" },
		{ "Nobody_Here", "gift_vip" },
		{ "x' OR 1", "gift_vip" },
		{ other, "vip" },
		{ other, "server_luck" },
		{ other, 5 },
		{ other, "gift_vip", 1 },
	}
do
	assert(give(a, table.unpack(case)) == false, `accettato {case[1]} {case[2]}`)
end
assert(#headless.purchasePrompts == 0 and #headless.receipts == 0 and sold == 0, "l'Owner ha pagato qualcosa")
assert(not state(b).given.vip)

-- A chi è uscito: arriva al rientro, una volta sola, e resta
headless.leave(b)
task.wait(4)
ok, message = give(a, name, "gift_vip")
assert(ok, message)
b = headless.join(other, name)
b:WaitForChild("leaderstats", 20)
listen(b)
wait("il regalo a chi era uscito non arriva", function()
	return state(b).given.vip and b:GetAttribute("Vip")
end)
local receipts = #state(b).receipts
headless.leave(b)
task.wait(4)
assert(select(2, give(a, name, "gift_vip")) == `{name} already has it!`, "il salvataggio di chi è fuori non si legge")
b = headless.join(other, name)
b:WaitForChild("leaderstats", 20)
listen(b)
task.wait(3)
assert(state(b).given.vip and #state(b).receipts == receipts and heard(b, "gave you") == 0, "regalo arrivato due volte")

-- Con numeri veri: la strada di tutti gli altri
for index, pass in Config.passes do
	pass.asset = if pass.unlisted then 0 else 5000 + index
end
for index, product in Config.products do
	product.asset = 9000 + index
end
give(b, name, "boost_luck")
task.wait(1) -- `give` non aspetta la risposta di chi non è Owner
assert(headless.client(b, "return _G.ok == nil") and #state(b).receipts == receipts, "il pannello regala a tutti")
local function pass(what)
	for _, each in Config.passes do
		if each.id == what then
			return each.asset
		end
	end
end
MarketplaceService:PromptGamePassPurchase(b, pass("force2"))
wait("il pass comprato non arriva", function()
	return state(b).owned.force2
end)
headless.ownedGamePasses[other][pass("welcome")] = true -- comprati fuori dal gioco: valgono al prossimo ingresso
headless.ownedGamePasses[other][pass("vip")] = true -- anche dopo averlo avuto in regalo
rejoin()
wait("un pass comprato fuori dal gioco non arriva", function()
	local new = state(b)
	return new.owned.welcome and new.owned.vip and new.given.vip and new.owned.force2
end)

-- I lanci in più per sé: dal prodotto, solo dove è permesso, e mai due volte
b:SetAttribute("CanBuyThrows", false)
local prompts = #headless.purchasePrompts
for _, what in { "gift_hand4", "boost_luck", "server_luck", "season", "gift_cash2", "spins_3" } do
	buy(b, what)
end
assert(#headless.purchasePrompts == prompts, "la fortuna si vende dove è vietata")
b:SetAttribute("CanBuyThrows", true)
buy(b, "gift_hand4")
wait("il lancio in più non arriva", function()
	return state(b).given.hand4
end)
assert(#headless.purchasePrompts == prompts + 1 and Rules.hands(state(b)) == 2 and heard(b, "+1 THROW IS YOURS!") == 1)
buy(b, "gift_hand4")
buy(b, "gift_hands")
assert(#headless.purchasePrompts == prompts + 1, "si vende ciò che c'è già")
b:SetAttribute("CanBuyThrows", false)
rejoin()
b:SetAttribute("CanBuyThrows", false)
task.wait(1)
assert(Rules.hands(state(b)) == 2, "un lancio comprato non vale dove non si vende")

-- Comprati fuori dal gioco: ciò che c'è già si paga in soldi, e lo si dice
local function receive(product)
	local before, count = state(b).lifetime.cash, #headless.receipts
	MarketplaceService:PromptProductPurchase(b, Config.productById[product].asset)
	wait(`{product}: la ricevuta non si conferma`, function()
		local record = headless.receipts[count + 1]
		return record and record.decision == Enum.ProductPurchaseDecision.PurchaseGranted
	end)
	task.wait(0.3)
	return state(b).lifetime.cash - before
end
b:SetAttribute("CanBuyThrows", true)
local before = sold
assert(receive("cash_30") >= Config.boost.least and sold == before + 1)
assert(receive("gift_hand4") >= Config.boost.least and heard(b, "value in cash") == 1, "Robux persi in silenzio")
assert(receive("gift_hands") < Config.boost.least and Rules.hands(state(b)) == 3, "insieme dopo il primo")

-- Il server è caduto dopo la consegna e prima della conferma: Roblox ripete la ricevuta, che è già nel salvataggio
headless.leave(b)
task.wait(4)
local data = game:GetService("DataStoreService"):GetDataStore(`PlayerData{Config.saves}`)
data:UpdateAsync(`User_{other}`, function(old)
	table.insert(old.Data.receipts, `headless-1-{#headless.receipts + 1}`)
	return old
end)
b = headless.join(other, name)
b:WaitForChild("leaderstats", 20)
listen(b)
task.wait(1)
before = sold
assert(receive("cash_480") < Config.boost.least and sold == before, "la stessa ricevuta vale due volte")
b:SetAttribute("CanBuyThrows", true)

-- Regali a pagamento: chi paga un prezzo regionale più basso non compra per chi pagherebbe di più
headless.priceLevels = { [other] = 40 }
prompts = #headless.purchasePrompts
buy(b, "cash_30", id)
assert(#headless.purchasePrompts == prompts, "regalo a prezzo regionale")
headless.priceLevels = nil
local cash = state(a).lifetime.cash
buy(b, "cash_120", id)
wait("il regalo pagato non arriva", function()
	return state(a).lifetime.cash >= cash + Config.boost.least
end)
prompts, before = #headless.purchasePrompts, sold
buy(a, "boost_cash")
buy(a, "gift_starter", other)
assert(#headless.purchasePrompts == prompts and sold == before, "con i numeri veri l'Owner paga")
wait("il regalo dell'Owner non arriva", function()
	return state(b).given.starter
end)
print("negozio sul server ok")
