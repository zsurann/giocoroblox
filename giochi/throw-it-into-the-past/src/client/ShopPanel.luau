--!strict
-- Il negozio dei pass: a sinistra il VIP con tutto ciò che dà, a destra gli altri. Si vede sempre il prezzo prima di toccare;
-- la finestra d'acquisto è quella di Roblox e a consegnare è il server. Niente conti alla rovescia né sconti finti.
-- Le schede: i pass, i potenziamenti a tempo, i pacchi di soldi. Con il tasto GIFT tutto ciò che si tocca va a un altro giocatore.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BagPanel = require(script.Parent.BagPanel)
local Book = require(script.Parent.Book)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local text, title = Ui.text, Ui.title
local player = Players.LocalPlayer
local ROBUX = utf8.char(0xE002) -- il segno dei Robux nei caratteri di Roblox
local ROYAL = Color3.fromHex("7A35E8")
local COLORS: { [string]: Color3 } = {
	cash2 = Ui.GREEN,
	starter = Ui.PINK,
	hand4 = Ui.BLUE,
	hand5 = Ui.BLUE,
	hands = Ui.TEAL,
	boost_cash = Ui.GREEN,
	boost_luck = Ui.PURPLE,
	cash_30 = Ui.TEAL,
	cash_120 = Ui.BLUE,
	cash_480 = Ui.ORANGE,
	server_luck = Ui.TEAL,
	season = Ui.ORANGE,
}
local TABS = {
	{ id = "passes", name = "FOREVER", color = Ui.PURPLE },
	{ id = "boosts", name = "BOOSTS", color = Ui.PINK },
	{ id = "cash", name = "CASH", color = Ui.GREEN },
	{ id = "season", name = "SEASON", color = Ui.ORANGE },
}

local ShopPanel = { receivedAt = 0 }
local redraw: ((Rules.Save) -> ())?
local prices: { [number]: number } = {} -- quelli veri di Roblox, che cambiano da giocatore a giocatore

function ShopPanel.update(save: Rules.Save)
	ShopPanel.receivedAt = os.clock()
	if redraw then
		redraw(save)
	end
end

local function perks(save: Rules.Save): { string }
	local vip = Config.vip
	local cash = math.floor(Rules.income(save, 0) * vip.gift)
	local list = {
		`x{vip.cash} CASH, always`,
		`+{vip.slots} pen slots`,
		`+{math.round((vip.sand - 1) * 100)}% hourglass sand`,
		`Daily cash: 30 minutes{if cash > 0 then ` (${EconomyMath.formatNumber(cash)})` else ""}`,
		"Golden name, crown, bag, trail and pad",
	}
	if player:GetAttribute("CanBuyThrows") then -- fortuna a pagamento: solo dove è permessa, come i lanci in più
		table.insert(list, `LUCKY and up weigh x{vip.lucky}, 2 clicks at least`)
	end
	return list
end

local friend: Player? -- a chi si regala; nessuno: si compra per sé
local receivedAt = 0 -- quando è arrivato l'ultimo salvataggio: i secondi dei potenziamenti si contano da lì

-- Quanti secondi restano a un potenziamento.
function ShopPanel.left(save: Rules.Save, kind: string, at: number): number
	return math.max(0, (save.boosts[kind] or 0) - (os.clock() - at))
end

local function clock(seconds: number): string
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end
ShopPanel.clock = clock

-- Il tasto del prezzo: un pass, o un prodotto che si può ricomprare. Restituisce la funzione che lo aggiorna.
local function buyButton(parent: GuiObject, id: string, x: number, y: number, w: number, h: number)
	local button = Ui.button(parent, `Buy_{id}`, UDim2.fromScale(x, y), UDim2.fromScale(w, h), Ui.GREEN)
	local label = title(button, 0.05, 0.12, 0.9, 0.74)
	local pass: Config.Pass?
	for _, item in Config.passes do
		pass = if item.id == id then item else pass
	end
	local product = Config.productById[id]
	local owned = false
	local function target(): (number, number)
		local thing: any = if pass and friend then Config.productById[`gift_{id}`] else pass or product
		return thing.asset, prices[thing.asset] or thing.price
	end
	button.Activated:Connect(function()
		local asset = target()
		if owned or asset == 0 then
			Sound.play("nope")
		elseif friend then
			Net.Buy:FireServer(if pass then `gift_{id}` else id, friend.UserId)
		elseif pass then
			MarketplaceService:PromptGamePassPurchase(player, asset)
		else
			Net.Buy:FireServer(id)
		end
	end)
	return function(has: boolean)
		has = has and not friend -- a un altro si può regalare anche ciò che si ha già
		if has and not owned then
			Ui.sparks(button, Ui.GOLD)
		end
		owned = has
		local asset, price = target()
		button.BackgroundColor3 = if has
			then Ui.SLATE
			elseif asset == 0 then Ui.GREY
			elseif friend then Ui.PINK
			else Ui.GREEN
		label.Text = if has
			then "✔ YOURS"
			elseif asset == 0 then `SOON  {ROBUX}{price}`
			elseif friend then `GIFT  {ROBUX}{price}`
			else `{ROBUX}{price}`
	end
end

ShopPanel.buyButton = buyButton

-- I lanci in più: prima uno, poi l'altro; insieme finché non se ne ha nessuno.
local function offered(save: Rules.Save): { string }
	local list = { "cash2", "starter" }
	if player:GetAttribute("CanBuyThrows") and friend then
		table.insert(list, "hand4")
		table.insert(list, "hands")
	elseif player:GetAttribute("CanBuyThrows") then
		local four = Rules.owns(save, "hand4")
		table.insert(list, if four or Rules.owns(save, "hands") then "hand5" else "hand4")
		if not four and not Rules.owns(save, "hand5") then
			table.insert(list, "hands")
		end
	end
	return list
end

function ShopPanel.open(first: Rules.Save, tab: string?)
	local save, open = first, tab or "passes"
	receivedAt, friend = ShopPanel.receivedAt, nil
	local panel = Ui.panel("ShopPanel", "SHOP", ROYAL, "icon_shop", "👑")
	local allowed = player:GetAttribute("CanBuyThrows") == true
	local pages = table.move(TABS, 1, if allowed then #TABS else #TABS - 1, 1, {}) -- SEASON, l'ultima, contiene lanci d'oro
	local byId: { [string]: Config.Pass } = {}
	for _, pass in Config.passes do
		byId[pass.id] = pass
	end

	local vip = Ui.make("Frame", {
		Name = "Vip",
		Position = UDim2.fromScale(0.02, 0.185),
		Size = UDim2.fromScale(0.42, 0.785),
		BackgroundColor3 = ROYAL,
	}, panel) :: Frame
	Ui.round(vip, 0.06, 4)
	Ui.rim(vip)
	Ui.gloss(vip, 0.06)
	Ui.ramp(vip)
	local picture = Ui.sticker(vip, "icon_vip", "👑", 0.2, 0.15, 0.42)
	picture.Rotation = -8
	local name = title(vip, 0.38, 0.03, 0.58, 0.2)
	name.Text, name.TextColor3 = "VIP", Ui.GOLD
	local lines: { TextLabel } = {}
	for index, perk in perks(save) do
		local line = text(vip, 0.07, 0.25 + (index - 1) * 0.083, 0.88, 0.076)
		line.TextXAlignment = Enum.TextXAlignment.Left
		line.Text = `✔ {perk}`
		lines[index] = line
	end
	local drawVip = buyButton(vip, "vip", 0.1, 0.765, 0.8, 0.2)

	-- per chi si compra: un tocco passa al giocatore dopo, poi si torna a sé
	local gift = Ui.button(panel, "Gift", UDim2.fromScale(0.57, 0), UDim2.fromScale(0.36, 0.15), Ui.PINK)
	Ui.sticker(gift, "icon_gift", "🎁", 0.12, 0.5, 0.92)
	local giftLabel = title(gift, 0.22, 0.14, 0.74, 0.7)

	local tabs: { TextButton } = {}
	for index, item in pages do
		local button = Ui.button(
			panel,
			`Tab_{item.id}`,
			UDim2.fromScale(0.455 + (index - 1) * 0.1325, 0.175),
			UDim2.fromScale(0.1275, 0.155),
			item.color
		)
		title(button, 0.06, 0.16, 0.88, 0.66).Text = item.name
		tabs[index] = button
	end
	local grid = Ui.make("Frame", {
		Name = "Passes",
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.455, 0.35),
		Size = UDim2.fromScale(0.525, 0.62),
	}, panel) :: Frame
	local shown, draws = "", {} :: { [string]: (boolean) -> () }
	local notes: { [string]: () -> string } = {} -- le scritte che cambiano: soldi del pacco, secondi che restano

	local function card(id: string, x: number, y: number, w: number, h: number): Frame
		local frame = Ui.make("Frame", {
			Name = id,
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromScale(w, h),
			BackgroundColor3 = COLORS[id],
		}, grid) :: Frame
		Ui.round(frame, 0.09, 3)
		Ui.rim(frame)
		Ui.gloss(frame, 0.09)
		return frame
	end
	-- oggetti a sorte e fortuna: le probabilità si leggono prima di comprare
	local function odds(frame: Frame, x: number, y: number, w: number, h: number, show: (...any) -> ())
		local info = Ui.button(frame, "Odds", UDim2.fromScale(x, y), UDim2.fromScale(w, h), Ui.ORANGE)
		title(info, 0.06, 0.2, 0.88, 0.6).Text = "ODDS"
		info.Activated:Connect(show)
	end
	local function drawPasses(list: { string })
		for index, id in list do
			local pass = byId[id]
			local frame = card(id, (index - 1) % 2 * 0.51, (index - 1) // 2 * 0.51, 0.49, 0.49)
			Ui.sticker(frame, pass.icon, pass.emoji, 0.2, 0.25, 0.54)
			title(frame, 0.37, 0.04, 0.6, 0.22).Text = pass.name
			text(frame, 0.37, 0.24, 0.6, 0.22).Text = pass.text
			local random = string.sub(id, 1, 4) == "hand"
			draws[id] = buyButton(frame, id, 0.05, 0.47, if random then 0.6 else 0.9, 0.5)
			if random then
				odds(frame, 0.68, 0.47, 0.27, 0.5, function()
					BagPanel.open(save)
				end)
			end
		end
	end
	local function drawProducts(list: { Config.Product })
		local rows = math.max(#list, 2)
		for index, product in list do
			local frame = card(product.id, 0, (index - 1) / rows, 1, 0.96 / rows)
			Ui.sticker(frame, product.icon, product.emoji, 0.1, 0.46, 0.8)
			local random = Rules.paidLuck(product)
			local wide = if random then 0.33 else 0.48
			title(frame, 0.19, 0.12, wide, 0.4).Text = product.name
			local note = text(frame, 0.19, 0.54, wide, 0.34)
			note.Name = "Note"
			draws[product.id] = buyButton(frame, product.id, 0.7, 0.1, 0.27, 0.8)
			if random then
				odds(frame, 0.54, 0.1, 0.14, 0.8, function()
					Book.open(save, Rules.multiplier(save, 0), true)
				end)
			end
			notes[product.id] = function(): string
				local left = if product.boost then ShopPanel.left(save, product.boost, receivedAt) else 0
				local _, _, ends = Rules.month(os.time())
				local words = if friend
					then product.text
					elseif left > 0 then `{clock(left)} left`
					elseif product.season then `Ends in {ends // 86400}d {ends % 86400 // 3600}h`
					elseif
						product.income
					then `+${EconomyMath.formatNumber(Rules.packCash(save, product.income))}  •  {product.text}`
					else product.text
				note.Text = words
				return words
			end
		end
	end
	local function drawGrid()
		local list = offered(save)
		local names = `{open},{if friend then friend.UserId else 0},{table.concat(list, ",")}`
		if names == shown then
			return
		end
		shown = names
		table.clear(draws)
		table.clear(notes)
		grid:ClearAllChildren()
		if open == "passes" then
			drawPasses(list)
			return
		end
		local products: { Config.Product } = {}
		for _, product in Config.products do
			local fits = if open == "cash"
				then product.income
				elseif open == "season" then product.season
				else product.boost or product.everyone and not friend
			if fits and (allowed or not Rules.paidLuck(product)) then
				table.insert(products, product)
			end
		end
		drawProducts(products)
		if open == "season" then -- che cosa c'è dentro, prima di comprare
			local golden, hours, boosts = 0, 0, 0
			for _, tier in Config.season.tiers do
				golden += tier.premium.golden or 0
				hours += (tier.premium.cash or 0) / 3600
				boosts += if tier.premium.boost then 1 else 0
			end
			local _, month = Rules.month(os.time())
			text(grid, 0.02, 0.54, 0.96, 0.42).Text =
				`The {month.name} trail now, then {golden} golden throws, {hours}h of cash, {boosts} boosts and {month.royal} at the end. Prizes you already passed come right away!`
		end
	end
	local function draw()
		for index, perk in perks(save) do
			lines[index].Text = `✔ {perk}`
		end
		for index, item in pages do
			local stroke = tabs[index]:FindFirstChildOfClass("UIStroke") :: UIStroke
			stroke.Color = if item.id == open then Ui.WHITE else Ui.DARK
		end
		if friend and friend.Parent ~= Players then
			friend = nil -- è uscito
		end
		giftLabel.Text = if friend then `FOR {friend.DisplayName}` else "FOR ME"
		gift.Visible = #Players:GetPlayers() > 1
		drawVip(Rules.owns(save, "vip"))
		drawGrid()
		for id, paint in draws do
			paint(
				id == "season" and save.season.premium
					or byId[id] ~= nil and (Rules.owns(save, id) or id == "hand5" and Rules.owns(save, "hands"))
			)
		end
		for _, note in notes do
			note()
		end
	end
	for index, item in pages do
		tabs[index].Activated:Connect(function()
			open = item.id
			Sound.play("click")
			draw()
		end)
	end
	Ui.turnPage = function(step: number) -- L1 e R1
		for index, item in pages do
			if item.id == open then
				open = pages[(index - 1 + step) % #pages + 1].id
				break
			end
		end
		draw()
	end
	gift.Activated:Connect(function()
		local others: { Player } = {}
		for _, other in Players:GetPlayers() do
			if other ~= player then
				table.insert(others, other)
			end
		end
		table.sort(others, function(a: Player, b: Player)
			return a.UserId < b.UserId
		end)
		friend = others[(if friend then table.find(others, friend) or 0 else 0) + 1]
		Sound.play("click", if friend then 1.4 else 1)
		Ui.pop(gift, 1.15, 0.3)
		draw()
	end)
	task.spawn(function() -- i secondi dei potenziamenti scorrono
		while panel.Parent do
			for _, note in notes do
				note()
			end
			task.wait(1)
		end
	end)
	draw()
	redraw = function(new)
		save, receivedAt = new, ShopPanel.receivedAt
		draw()
	end
	panel.Destroying:Once(function()
		redraw, friend = nil, nil
	end)
	-- i prezzi veri: una volta sola ciascuno
	local function ask(asset: number, kind: Enum.InfoType)
		if asset == 0 or prices[asset] then
			return
		end
		task.spawn(function()
			local ok, info = pcall(function(): any
				return (MarketplaceService :: any):GetProductInfoAsync(asset, kind)
			end)
			if ok and info.PriceInRobux then
				prices[asset] = info.PriceInRobux
				if redraw then
					draw()
				end
			end
		end)
	end
	for _, pass in Config.passes do
		ask(pass.asset, Enum.InfoType.GamePass)
	end
	for _, product in Config.products do
		ask(product.asset, Enum.InfoType.Product)
	end
end

return ShopPanel
