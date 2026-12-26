--!strict
-- Gli acquisti ripetibili e i regali. Il client dice solo quale prodotto e per chi: prezzo, finestra e consegna sono qui.
-- Una ricevuta si conferma a Roblox solo quando è scritta nel salvataggio di chi ha pagato; se qualcosa va storto Roblox la ripete,
-- e il numero della ricevuta impedisce di consegnare due volte, anche a chi riceve il regalo.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Analytics = require(script.Parent.Analytics)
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

-- Il motivo per cui il regalo non si può fare, o nil.
function Shop.refusal(from: Player, to: Player, product: Config.Product, theirs: Rules.Save?): string?
	if not theirs then
		return "Try again in a moment"
	end
	if product.pass and Rules.owns(theirs, product.pass) then
		return `{to.DisplayName} already has it!`
	end
	if product.season and theirs.season.premium then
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
		if product.everyone and target ~= nil or product.season and not target and profile.Data.season.premium then
			return
		end
		if (target ~= nil or product.pass) and (not friend or friend == player) then
			return -- un pass per sé si compra come pass; un regalo vuole qualcuno
		end
		if product.asset == 0 or Rules.paidLuck(product) and player:GetAttribute("CanBuyThrows") ~= true then
			return
		end
		busy[player] = true
		local ok, err = pcall(function()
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
			local friend = save.intents[product.id]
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
					save.intents[product.id] = nil
					Net.Notice:FireClient(player, `GIFT SENT: {product.name}! You are awesome!`)
				end
			elseif shop.deliver(player, product, receipt) then
				Analytics.purchase(player, info.ProductId)
				Net.Notice:FireClient(player, `{product.name} IS YOURS! Thank you!`)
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
		if product and type(message.receipt) == "string" and shop.deliver(player, product, message.receipt) then
			Net.Notice:FireClient(player, `🎁 {message.from} gave you {product.name}!`)
		end
		processed()
	end)
end

return Shop
