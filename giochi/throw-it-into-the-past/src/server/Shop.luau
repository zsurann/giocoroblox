--!strict
-- Gli acquisti ripetibili e i regali. Il client dice solo quale prodotto e per chi: prezzo, finestra e consegna sono qui.
-- Una ricevuta si conferma a Roblox solo quando è scritta nel salvataggio di chi ha pagato; se qualcosa va storto Roblox la ripete,
-- e il numero della ricevuta impedisce di consegnare due volte, anche a chi riceve il regalo.

local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Analytics = require(script.Parent.Analytics)
local Owner = require(script.Parent.Owner)
local Staff = require(script.Parent.Staff)
local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)

type Profile = {
	Data: any,
	LastSavedData: any,
	IsActive: (self: any) -> boolean,
	Save: (self: any) -> (),
	MessageHandler: (self: any, fn: (message: any, processed: () -> ()) -> ()) -> (),
}
type Deps = {
	guest: (Player, any) -> (),
	profileOf: (Player) -> Profile?,
	look: (userId: number) -> Rules.Save?, -- il salvataggio di chi non è qui, solo da leggere; nil se non ha mai giocato
	send: (userId: number, message: any) -> boolean, -- arriva anche se l'altro è uscito
	deliver: (Player, Config.Product, string) -> boolean, -- accredita, aggiorna il giocatore; falso se già fatto
}

local NOT_YET, DONE = Enum.ProductPurchaseDecision.NotProcessedYet, Enum.ProductPurchaseDecision.PurchaseGranted
local PRICE_GAP = 10 -- punti di prezzo regionale: chi paga meno non può comprare per chi pagherebbe di più

local Shop = {}

local function saved(profile: Profile, receipt: string): boolean
	local list = profile.LastSavedData and profile.LastSavedData.receipts
	return type(list) == "table" and table.find(list, receipt) ~= nil
end

local function waitSaved(player: Player, profile: Profile, receipt: string): boolean
	local deadline = os.clock() + 25
	profile:Save()
	while not saved(profile, receipt) do
		if os.clock() > deadline or not profile:IsActive() or player.Parent ~= Players then
			return saved(profile, receipt)
		end
		task.wait(0.5)
	end
	return true
end

-- A pagamento non si offre ciò che c'è già, né i due lanci insieme a chi ne ha uno: pagherebbe due volte lo stesso.
local function owned(save: Rules.Save, product: Config.Product): boolean
	return Rules.has(save, product)
		or product.pass == "hands" and (Rules.owns(save, "hand4") or Rules.owns(save, "hand5"))
end

-- L'Owner non paga: nessuna finestra di Roblox, ma la stessa consegna di un acquisto vero, con un numero di ricevuta nostro.
-- Dice anche com'è andata, con parole da mostrargli.
function Shop.give(shop: Deps, owner: Player, id: number, name: string, product: Config.Product): (boolean, string)
	local target = Players:GetPlayerByUserId(id)
	local profile = if target then shop.profileOf(target) else nil
	local save = if profile then profile.Data elseif target then nil else shop.look(id)
	if not save then
		return false, if target then "Try again in a moment" else `{name} never played this game`
	end
	if Rules.has(save, product) then
		return false, if target == owner then "You already have it!" else `{name} already has it!`
	end
	local receipt = `owner_{HttpService:GenerateGUID(false)}`
	if target == owner then
		local new = shop.deliver(owner, product, receipt)
		return new, if new then `{product.name} IS YOURS!` else "Try again in a moment"
	end
	if not shop.send(id, { gift = product.id, receipt = receipt, from = owner.DisplayName }) then
		return false, "Try again in a moment"
	end
	return true, `GIFT SENT: {product.name} to {name}!`
end

-- Il motivo per cui il regalo non si può fare, o nil.
function Shop.refusal(from: Player, to: Player, product: Config.Product, theirs: Rules.Save?): string?
	if not theirs then
		return "Try again in a moment"
	end
	if owned(theirs, product) then
		return `{to.DisplayName} already has it!`
	end
	if Rules.paidLuck(product) and to:GetAttribute("CanBuyThrows") ~= true then
		return `{to.DisplayName} can't receive this gift`
	end
	local ok, levels = pcall(function(): any
		return (MarketplaceService :: any):GetUsersPriceLevelsAsync({ from.UserId, to.UserId })
	end)
	if not ok or type(levels) ~= "table" then
		return "Try again in a moment"
	end
	local level: { [number]: number } = {}
	for _, entry in levels do
		level[entry.UserId] = entry.PriceLevel
	end
	local mine, other = level[from.UserId], level[to.UserId]
	if not mine or not other then
		return "Try again in a moment"
	end
	return if mine + PRICE_GAP < other then `Gifts to {to.DisplayName} are not available` else nil
end

function Shop.start(shop: Deps)
	local busy: { [Player]: boolean } = {}
	Players.PlayerRemoving:Connect(function(player)
		busy[player] = nil
	end)

	Net.Buy.OnServerEvent:Connect(function(player: Player, id: unknown, target: unknown)
		local product = if type(id) == "string" then Config.productById[id] else nil
		local profile = shop.profileOf(player)
		if not product or not profile or busy[player] then
			return
		end
		local friend = if type(target) == "number" then Players:GetPlayerByUserId(target) else nil
		if product.everyone and target ~= nil or target == nil and Rules.has(profile.Data, product) then
			return
		end
		local owner = Owner.is(player)
		if
			target ~= nil and (not friend or friend == player)
			or product.pass and not product.unlisted and not friend and not owner
		then
			return -- un regalo vuole qualcuno; un pass per sé si compra come pass, tranne quelli `unlisted` e per l'Owner
		end
		local banned = Rules.paidLuck(product) and player:GetAttribute("CanBuyThrows") ~= true
		if not owner and (product.asset == 0 or banned or not friend and owned(profile.Data, product)) then
			return
		end
		busy[player] = true
		local ok, err = pcall(function()
			if owner then
				local to = friend or player
				local _, message = Shop.give(shop, player, to.UserId, to.DisplayName, product)
				Net.Notice:FireClient(player, message)
				return
			end
			if friend then
				local other = shop.profileOf(friend)
				local why = Shop.refusal(player, friend, product, other and other.Data)
				if why then
					Net.Notice:FireClient(player, why)
					return
				end
			end
			if not profile:IsActive() or player.Parent ~= Players then
				return
			end
			profile.Data.intents[product.id] = if friend then friend.UserId else nil
			if friend then
				profile:Save() -- se il server cade prima della ricevuta, il regalo sa ancora per chi era
			end
			MarketplaceService:PromptProductPurchase(player, product.asset)
		end)
		task.wait(1)
		busy[player] = nil
		if not ok then
			warn("acquisto:", err)
		end
	end)

	-- un regalo annullato non deve deviare il prossimo acquisto dello stesso prodotto
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, asset: number, bought: boolean)
		local player = Players:GetPlayerByUserId(userId)
		local profile = player and shop.profileOf(player)
		for _, product in Config.products do
			if profile and not bought and product.asset == asset then
				profile.Data.intents[product.id] = nil
			end
		end
	end)

	local function handle(info: any): Enum.ProductPurchaseDecision
		local product: Config.Product?
		for _, candidate in Config.products do
			if candidate.asset ~= 0 and candidate.asset == info.ProductId then
				product = candidate
			end
		end
		local player = Players:GetPlayerByUserId(info.PlayerId)
		if not product or not player then
			return NOT_YET
		end
		local deadline = os.clock() + 20
		local profile = shop.profileOf(player)
		while not profile and player.Parent == Players and os.clock() < deadline do
			task.wait(0.5)
			profile = shop.profileOf(player)
		end
		if not profile then
			return NOT_YET
		end
		local receipt = tostring(info.PurchaseId)
		local save: Rules.Save = profile.Data
		if not table.find(save.receipts, receipt) then
			local friend, had = save.intents[product.id], Rules.has(save, product)
			if friend then
				-- prima il regalo parte, poi si segna: se il server cade in mezzo riparte con lo stesso numero, e arriva una volta sola
				if not shop.send(friend, { gift = product.id, receipt = receipt, from = player.DisplayName }) then
					return NOT_YET
				end
				if not profile:IsActive() then
					return NOT_YET
				end
				if not table.find(save.receipts, receipt) then
					Rules.noteReceipt(save, receipt)
					Analytics.purchase(player, info.ProductId)
					Staff.sold(player.UserId, product.id, info.CurrencySpent)
					save.intents[product.id] = nil
					Net.Notice:FireClient(player, `GIFT SENT: {product.name}! You are awesome!`)
				end
			elseif shop.deliver(player, product, receipt) then
				Analytics.purchase(player, info.ProductId)
				Staff.sold(player.UserId, product.id, info.CurrencySpent)
				Net.Notice:FireClient(
					player,
					if had
						then `You already have {product.name}: here is its value in cash!`
						else `{product.name} IS YOURS! Thank you!`
				)
			end
		end
		return if waitSaved(player, profile, receipt) then DONE else NOT_YET
	end
	MarketplaceService.ProcessReceipt = function(info: any): Enum.ProductPurchaseDecision
		local ok, decision = pcall(handle, info)
		if not ok then
			warn("ricevuta:", decision)
		end
		return if ok then decision else NOT_YET
	end :: any
end

-- I regali in attesa nel salvataggio, anche arrivati mentre non si giocava.
function Shop.listen(shop: Deps, player: Player, profile: Profile)
	profile:MessageHandler(function(message: any, processed: () -> ())
		if not shop.profileOf(player) then
			return -- sta uscendo: il regalo resta in attesa per la prossima visita
		end
		if type(message) == "table" and message.kind == "guest" then
			shop.guest(player, message)
			processed()
			return
		end
		local product = if type(message) == "table" then Config.productById[message.gift] else nil
		if not product and type(message) == "table" and type(message.gift) == "string" then
			warn("regalo sconosciuto, resta in attesa di un server aggiornato:", message.gift)
			return
		end
		if product and type(message.receipt) == "string" and shop.deliver(player, product, message.receipt) then
			Net.Notice:FireClient(player, `🎁 {message.from} gave you {product.name}!`)
		end
		processed()
	end)
end

return Shop
