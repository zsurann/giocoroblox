--!strict
-- Il negozio dei pass: a sinistra il VIP con tutto ciò che dà, a destra gli altri. Si vede sempre il prezzo prima di toccare;
-- la finestra d'acquisto è quella di Roblox e a consegnare è il server. Niente conti alla rovescia né sconti finti.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BagPanel = require(script.Parent.BagPanel)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local text, title = Ui.text, Ui.title
local player = Players.LocalPlayer
local ROBUX = utf8.char(0xE002) -- il segno dei Robux nei caratteri di Roblox
local ROYAL = Color3.fromHex("7A35E8")
local COLORS = { cash2 = Ui.GREEN, starter = Ui.PINK, hand4 = Ui.BLUE, hand5 = Ui.BLUE, hands = Ui.TEAL }

local ShopPanel = {}
local redraw: ((Rules.Save) -> ())?
local prices: { [number]: number } = {} -- quelli veri di Roblox, che cambiano da giocatore a giocatore

function ShopPanel.update(save: Rules.Save)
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

-- Il tasto del prezzo di un pass. Restituisce la funzione che lo aggiorna.
local function buyButton(parent: GuiObject, pass: Config.Pass, x: number, y: number, w: number, h: number)
	local button = Ui.button(parent, `Buy_{pass.id}`, UDim2.fromScale(x, y), UDim2.fromScale(w, h), Ui.GREEN)
	local label = title(button, 0.05, 0.12, 0.9, 0.74)
	local owned = false
	button.Activated:Connect(function()
		if owned or pass.asset == 0 then
			Sound.play("nope")
		else
			MarketplaceService:PromptGamePassPurchase(player, pass.asset)
		end
	end)
	return function(has: boolean)
		if has and not owned then
			Ui.sparks(button, Ui.GOLD)
		end
		owned = has
		button.BackgroundColor3 = if has then Ui.SLATE elseif pass.asset == 0 then Ui.GREY else Ui.GREEN
		label.Text = if has
			then "✔ YOURS"
			elseif pass.asset == 0 then `SOON  {ROBUX}{pass.price}`
			else `{ROBUX}{prices[pass.asset] or pass.price}`
	end
end

-- I lanci in più: prima uno, poi l'altro; insieme finché non se ne ha nessuno.
local function offered(save: Rules.Save): { string }
	local list = { "cash2", "starter" }
	if player:GetAttribute("CanBuyThrows") then
		local four = Rules.owns(save, "hand4")
		table.insert(list, if four or Rules.owns(save, "hands") then "hand5" else "hand4")
		if not four and not Rules.owns(save, "hand5") then
			table.insert(list, "hands")
		end
	end
	return list
end

function ShopPanel.open(first: Rules.Save)
	local save = first
	local panel = Ui.panel("ShopPanel", "SHOP", ROYAL, "crown", "👑")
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
	local picture = Ui.sticker(vip, "bag_6", "👑", 0.2, 0.15, 0.42)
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
	local drawVip = buyButton(vip, byId.vip, 0.1, 0.765, 0.8, 0.2)

	local grid = Ui.make("Frame", {
		Name = "Passes",
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.455, 0.185),
		Size = UDim2.fromScale(0.525, 0.785),
	}, panel) :: Frame
	local shown, draws = "", {} :: { [string]: (boolean) -> () }
	local function drawGrid()
		local list = offered(save)
		local names = table.concat(list, ",")
		if names == shown then
			return
		end
		shown = names
		table.clear(draws)
		grid:ClearAllChildren()
		for index, id in list do
			local pass = byId[id]
			local card = Ui.make("Frame", {
				Name = id,
				Position = UDim2.fromScale((index - 1) % 2 * 0.51, (index - 1) // 2 * 0.51),
				Size = UDim2.fromScale(0.49, 0.49),
				BackgroundColor3 = COLORS[id],
			}, grid) :: Frame
			Ui.round(card, 0.09, 3)
			Ui.rim(card)
			Ui.gloss(card, 0.09)
			Ui.sticker(card, pass.icon, pass.emoji, 0.2, 0.26, 0.58)
			title(card, 0.37, 0.05, 0.6, 0.23).Text = pass.name
			text(card, 0.37, 0.28, 0.6, 0.26).Text = pass.text
			local random = string.sub(id, 1, 4) == "hand"
			draws[id] = buyButton(card, pass, 0.05, 0.57, if random then 0.6 else 0.9, 0.4)
			if random then -- oggetti a sorte: le probabilità si leggono prima di comprare
				local info = Ui.button(card, "Odds", UDim2.fromScale(0.68, 0.57), UDim2.fromScale(0.27, 0.4), Ui.ORANGE)
				title(info, 0.06, 0.2, 0.88, 0.6).Text = "ODDS"
				info.Activated:Connect(function()
					BagPanel.open(save)
				end)
			end
		end
	end
	local function draw()
		for index, perk in perks(save) do
			lines[index].Text = `✔ {perk}`
		end
		drawVip(Rules.owns(save, "vip"))
		drawGrid()
		for id, paint in draws do
			paint(Rules.owns(save, id) or id == "hand5" and Rules.owns(save, "hands"))
		end
	end
	draw()
	redraw = function(new)
		save = new
		draw()
	end
	panel.Destroying:Once(function()
		redraw = nil
	end)
	for _, pass in Config.passes do
		if pass.asset ~= 0 and not prices[pass.asset] then
			task.spawn(function()
				local ok, info = pcall(function(): any
					return (MarketplaceService :: any):GetProductInfoAsync(pass.asset, Enum.InfoType.GamePass)
				end)
				if ok and info.PriceInRobux then
					prices[pass.asset] = info.PriceInRobux
					if redraw then
						draw()
					end
				end
			end)
		end
	end
end

return ShopPanel
