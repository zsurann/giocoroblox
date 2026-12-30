--!strict
-- Il negozio: linguette a lato; in cima ai pass il manifesto VIP, sotto carte a due a due. Si vede sempre il prezzo prima di toccare;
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
local TABS = {
	{ id = "passes", words = "FOREVER", icon = "icon_crown", emoji = "", color = ROYAL },
	{ id = "boosts", words = "BOOSTS", icon = "icon_bolt", emoji = "", color = Color3.fromHex("0FAFA0") },
	{ id = "cash", words = "CASH", icon = "icon_cash", emoji = "", color = Color3.fromHex("27A53C") },
	{ id = "season", words = "SEASON", icon = "icon_season", emoji = "", color = Color3.fromHex("E8711F") },
}
-- il colore di ogni carta
local COLORS: { [string]: string } = {
	welcome = "E8418C",
	cash2 = "139E8E",
	force2 = "E8711F",
	starter = "8A4DFF",
	hand4 = "2F7BF0",
	hand5 = "2F7BF0",
	hands = "3B55D9",
	boost_cash = "139E8E",
	boost_luck = "2E9E3F",
	server_luck = "E8418C",
	cash_30 = "2F7BF0",
	cash_120 = "8A4DFF",
	cash_480 = "E8711F",
	season = "8A4DFF",
}

local ShopPanel = { receivedAt = 0, onWheel = function(_: Rules.Save) end }
local redraw: ((Rules.Save) -> ())?
local prices: { [number]: number } = {} -- quelli veri di Roblox, che cambiano da giocatore a giocatore

function ShopPanel.update(save: Rules.Save)
	ShopPanel.receivedAt = os.clock()
	if redraw then
		redraw(save)
	end
end

-- BEST VALUE solo se i conti lo dicono: un posto doppio che costa meno dei due presi a uno a uno, e il pacco di soldi che
-- dà più secondi di guadagno per Robux.
local function bestValue(id: string): boolean
	local function cost(thing: any): number
		return prices[thing.asset] or thing.price
	end
	if id == "hands" then
		local single = 0
		local double = 0
		for _, pass in Config.passes do
			single += if pass.id == "hand4" or pass.id == "hand5" then cost(pass) else 0
			double = if pass.id == id then cost(pass) else double
		end
		return double < single
	end
	local best, rate = "", 0
	for _, product in Config.products do
		if product.income and product.income / cost(product) > rate then
			best, rate = product.id, product.income / cost(product)
		end
	end
	return id == best
end

-- L'Owner ha tutto gratis, anche ciò che non è ancora in vendita: lo decide il server, qui si scrive FREE.
local function free(): boolean
	return player:GetAttribute("Owner") == true
end
local function luckAllowed(): boolean
	return player:GetAttribute("CanBuyThrows") == true or free()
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
	label.Name = "Price" -- è la scritta che Ui.price riscrive
	local pass: Config.Pass?
	for _, item in Config.passes do
		pass = if item.id == id then item else pass
	end
	local product = Config.productById[id]
	local owned = false
	local function target(): (number, number)
		local thing: any = if pass and (friend or pass.unlisted)
			then Config.productById[`gift_{id}`]
			else pass or product
		return thing.asset, prices[thing.asset] or thing.price
	end
	button.Activated:Connect(function()
		local asset = target()
		if owned or asset == 0 and not free() then
			Sound.play("nope")
		elseif friend then
			Net.Buy:FireServer(if pass then `gift_{id}` else id, friend.UserId)
		elseif pass and (free() or pass.unlisted) then
			Net.Buy:FireServer(`gift_{id}`)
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
			elseif asset == 0 and not free() then Ui.GREY
			elseif friend then Ui.PINK
			else Ui.GREEN
		if not (has or free() or asset == 0 or friend) then
			Ui.price(button, price)
			return
		end
		label.Text = if has
			then "✓ YOURS"
			elseif free() then if friend then "GIFT  FREE" else "FREE"
			elseif asset == 0 then `SOON  {ROBUX}{price}`
			else `GIFT  {ROBUX}{price}`
	end
end

ShopPanel.buyButton = buyButton

-- I lanci in più: prima uno, poi l'altro; insieme finché non se ne ha nessuno.
local function offered(save: Rules.Save): { string }
	local list = { "cash2", "force2", "starter" }
	if friend or not Rules.owns(save, "welcome") then
		table.insert(list, 1, "welcome")
	end
	if luckAllowed() and friend then
		table.insert(list, "hand4")
		table.insert(list, "hands")
	elseif luckAllowed() then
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
	local panel = Ui.panel("ShopPanel", "SHOP", ROYAL, "icon_shop", "")
	local allowed = luckAllowed()
	local pages = table.move(TABS, 1, if allowed then #TABS else #TABS - 1, 1, {}) -- SEASON, l'ultima, contiene lanci d'oro
	local byId: { [string]: Config.Pass } = {}
	for _, pass in Config.passes do
		byId[pass.id] = pass
	end

	-- per chi si compra: un tocco passa al giocatore dopo, poi si torna a sé
	local gift = Ui.button(panel, "Gift", UDim2.fromScale(0.57, 0), UDim2.fromScale(0.36, 0.15), Ui.PINK)
	Ui.sticker(gift, "icon_gift", "", 0.12, 0.5, 0.92)
	local giftLabel = title(gift, 0.22, 0.14, 0.74, 0.7)

	local items = {}
	for index, item in pages do
		items[index] =
			{ name = `Tab_{item.id}`, icon = item.icon, emoji = item.emoji, words = item.words, color = item.color }
	end
	local choose: (index: number) -> ()
	local tabs = Ui.sideTabs(panel, items, function(index: number)
		choose(index)
	end)
	local column = tabs[1].Parent :: Frame
	local SHELF = 0.795 -- altezza della vetrina sulla finestra: CanvasSize si misura sulla finestra
	local grid = Ui.shelf(panel, UDim2.fromScale(0.02, 0.18), UDim2.fromScale(0.965, SHELF), 1)
	grid.Name = "Passes"
	local shown, draws = "", {} :: { [string]: (boolean) -> () }
	local notes: { [string]: () -> string } = {} -- le scritte che cambiano: soldi del pacco, secondi che restano

	-- le misure qui sotto sono in altezze della vetrina: 1 è ciò che si vede
	local CARD, STEP, BANNER = 0.45, 0.47, 0.52
	local total = 1
	local function place(frame: GuiObject, x: number, y: number, w: number, h: number)
		frame.Position, frame.Size = UDim2.fromScale(x, y / total), UDim2.fromScale(w, h / total)
	end
	local function resize(height: number)
		total = math.max(height, 1)
		grid.CanvasSize = UDim2.fromScale(0, total * SHELF)
	end
	local function box(name: string, color: Color3, radius: number): Frame
		local frame = Ui.make("Frame", { Name = name, BackgroundColor3 = color }, grid) :: Frame
		Ui.round(frame, radius, 3)
		Ui.ramp(frame)
		return frame
	end
	-- oggetti a sorte e fortuna: le probabilità si leggono prima di comprare
	local function odds(frame: Frame, show: (...any) -> ())
		local info = Ui.button(frame, "Odds", UDim2.fromScale(0.77, 0.54), UDim2.fromScale(0.205, 0.42), Ui.BLUE)
		title(info, 0.06, 0.2, 0.88, 0.6).Text = "ODDS"
		info.Activated:Connect(show)
	end
	-- la carta larga: disegno a sinistra, nome, una riga, tasto col prezzo
	local function card(thing: any, index: number, top: number, show: ((...any) -> ())?): (TextLabel, (boolean) -> ())
		local frame = box(thing.id, Color3.fromHex(COLORS[thing.id] or "4A5CD0"), 0.09)
		place(frame, (index - 1) % 2 * 0.493, top + (index - 1) // 2 * STEP, 0.48, CARD)
		Ui.art(frame, "rays", UDim2.fromScale(0, 0), UDim2.fromScale(0.3, 1))
		Ui.sticker(frame, thing.icon, "", 0.15, 0.53, 0.76)
		title(frame, 0.3, 0.03, 0.68, 0.27).Text = thing.name
		local note = text(frame, 0.3, 0.3, 0.68, 0.22)
		note.Name = "Note"
		note.Text = thing.text
		if bestValue(thing.id) then
			local ribbon = Ui.tag(frame, "BEST VALUE", Ui.ORANGE)
			ribbon.Position, ribbon.Size = UDim2.fromScale(0.16, 0.09), UDim2.fromScale(0.3, 0.19)
		end
		if show then
			odds(frame, show)
		end
		return note, buyButton(frame, thing.id, 0.3, 0.54, if show then 0.45 else 0.675, 0.42)
	end
	-- il manifesto VIP: i tre vantaggi più forti in grande, gli altri due sotto, il prezzo in un tasto grande
	local function banner()
		local vip = box("Vip", ROYAL, 0.08)
		place(vip, 0, 0.005, 0.973, BANNER - 0.02)
		local shade = vip:FindFirstChildOfClass("UIGradient") :: UIGradient
		shade.Color = ColorSequence.new(Ui.WHITE, Color3.fromHex("8A7CC8")) -- più sfumato delle carte
		Ui.art(vip, "rays", UDim2.fromScale(0, 0), UDim2.fromScale(0.19, 1))
		-- il quadro quadrato: hero_shop (8:3) in un manifesto così basso si ridurrebbe a una striscia
		if not Ui.art(vip, "hero_vip", UDim2.fromScale(0.005, 0.28), UDim2.fromScale(0.175, 0.7)) then
			Ui.sticker(vip, "icon_vip", "", 0.092, 0.63, 0.66).Rotation = -8
		end
		local name = title(vip, 0.01, 0.02, 0.165, 0.27)
		name.Text = "VIP"
		Ui.make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("FFF6A8"), Ui.ORANGE) }, name)
		local function tile(index: number, icon: string): Frame
			local frame = Ui.make("Frame", {
				Position = UDim2.fromScale(0.188 + (index - 1) * 0.178, 0.04),
				Size = UDim2.fromScale(0.17, 0.72),
				BackgroundColor3 = ROYAL:Lerp(Ui.NIGHT, 0.55),
			}, vip) :: Frame
			Ui.round(frame, 0.15, 2)
			Ui.sticker(frame, icon, "", 0.5, 0.29, 0.52)
			return frame
		end
		local perks = Config.vip
		title(tile(1, "icon_cash"), 0.03, 0.57, 0.94, 0.4).Text = `x{perks.cash} CASH, always`
		title(tile(2, "icon_pets"), 0.03, 0.57, 0.94, 0.4).Text = `+{perks.slots} pen slots`
		local daily = tile(3, "icon_gift")
		title(daily, 0.03, 0.54, 0.94, 0.25).Text = "DAILY"
		local amount = text(daily, 0.03, 0.78, 0.94, 0.2)
		amount.TextColor3 = Ui.LIME
		text(vip, 0.19, 0.78, 0.23, 0.2).Text = `+{math.round((perks.sand - 1) * 100)}% hourglass sand`
		text(vip, 0.43, 0.78, 0.55, 0.2).Text = "Golden name, crown, net, trail and pad"
		notes.vip = function(): string
			local cash = math.floor(Rules.income(save, 0) * perks.gift)
			amount.Text = if cash > 0 then `+${EconomyMath.formatNumber(cash)}` else "30 minutes of cash"
			return amount.Text
		end
		draws.vip = buyButton(vip, "vip", 0.735, 0.07, 0.245, 0.66)
	end
	local function drawPasses(list: { string })
		resize(BANNER + math.ceil(#list / 2) * STEP)
		banner()
		for index, id in list do
			local random = string.sub(id, 1, 4) == "hand"
			local _, paint = card(
				byId[id],
				index,
				BANNER,
				if random
					then function()
						BagPanel.open(save)
					end
					else nil
			)
			draws[id] = paint
		end
	end
	local function drawProducts(list: { Config.Product })
		resize(math.ceil(#list / 2) * STEP)
		for index, product in list do
			local note, paint = card(
				product,
				index,
				0,
				if Rules.paidLuck(product)
					then function()
						if product.spins then -- le sue probabilità stanno sulla ruota
							ShopPanel.onWheel(save)
						else
							Book.open(save, Rules.multiplier(save, 0), true)
						end
					end
					else nil
			)
			draws[product.id] = paint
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
		grid.CanvasPosition = Vector2.zero
		if open == "passes" then
			drawPasses(list)
			return
		end
		local products: { Config.Product } = {}
		for _, product in Config.products do
			local fits = if open == "cash"
				then product.income
				elseif open == "season" then product.season
				else product.boost or product.spins or product.everyone and not friend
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
			local about = text(grid, 0, 0, 1, 1)
			place(about, 0.02, STEP + 0.03, 0.94, 0.48)
			about.TextWrapped = true
			about.Text =
				`The {month.name} trail now, then {golden} golden throws, {hours}h of cash, {boosts} boosts and {month.royal} at the end. Prizes you already passed come right away!`
		end
	end
	local function draw()
		for index, item in pages do
			if item.id == open then
				column:SetAttribute("Chosen", index)
			end
		end
		if friend and friend.Parent ~= Players then
			friend = nil -- è uscito
		end
		giftLabel.Text = if friend then `FOR {friend.DisplayName}` else "FOR ME"
		gift.Visible = #Players:GetPlayers() > 1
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
	choose = function(index: number)
		open = pages[index].id
		draw()
	end
	Ui.pager(tabs, function(step: number) -- L1 e R1
		for index, item in pages do
			if item.id == open then
				open = pages[(index - 1 + step) % #pages + 1].id
				break
			end
		end
		draw()
	end)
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
