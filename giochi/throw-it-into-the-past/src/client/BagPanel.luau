--!strict
-- La finestra della Sacca del Tempo: ogni oggetto con la probabilità che esca adesso, le sue stelle di Maestria e quanto manca
-- alla prossima. Quelli che non ci sono ancora si vedono in ombra, con il livello che li porta.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local make, round, text, title = Ui.make, Ui.round, Ui.text, Ui.title
local COLUMNS, SEEN_ROWS = 6, 1.72

local BagPanel = {}
BagPanel.onShop = nil :: ((Rules.Save) -> ())? -- porta al negozio
local redraw: ((Rules.Save) -> ())?

-- Le cinque stelle, piene d'oro quelle guadagnate.
function BagPanel.stars(save: Rules.Save, objectId: string): string
	local most = #Config.mastery.throws
	local got = Rules.stars(save, objectId)
	return `<font color="#FFC629">{string.rep("★", got)}</font><font color="#66708F">{string.rep("★", most - got)}</font>`
end

-- La probabilità che un oggetto esca, scritta corta.
function BagPanel.percent(value: number): string
	return string.format(if value < 10 then "%.1f%%" else "%.0f%%", value)
end

function BagPanel.update(save: Rules.Save)
	if redraw then
		redraw(save)
	end
end

function BagPanel.open(first: Rules.Save)
	local save = first
	local form = Rules.bagLook(save)
	local panel = Ui.panel("BagPanel", "TIME BAG", Ui.ORANGE, `bag_{form}`, "🎒")

	local level = title(panel, 0.02, 0.17, 0.3, 0.085)
	level.TextXAlignment = Enum.TextXAlignment.Left
	local cash = text(panel, 0.02, 0.255, 0.3, 0.06)
	cash.TextXAlignment, cash.TextColor3 = Enum.TextXAlignment.Left, Ui.LIME
	local detail: Frame = make("Frame", {
		Position = UDim2.fromScale(0.33, 0.175),
		Size = UDim2.fromScale(0.65, 0.14),
		BackgroundColor3 = Ui.SLATE,
	}, panel)
	round(detail, 0.25, 2)
	local line, more = text(detail, 0.03, 0.08, 0.94, 0.42), text(detail, 0.03, 0.51, 0.94, 0.4)
	line.TextColor3 = Ui.GOLD

	-- quanti oggetti escono insieme: i primi posti con i soldi, gli ultimi due con un pass
	local lead = title(panel, 0.022, 0.35, 0.2, 0.12)
	lead.Text, lead.TextXAlignment = "THROW\nAT ONCE", Enum.TextXAlignment.Left
	local places: { { button: TextButton, name: TextLabel, price: TextLabel, crown: Frame? } } = {}
	for index = 1, Config.hands.most do
		local sold = index <= #Config.hands.prices + 1 -- con i soldi
		local button = Ui.button(
			panel,
			`Hand{index}`,
			UDim2.fromScale(0.205 + (index - 1) * 0.156, 0.335),
			UDim2.fromScale(0.147, 0.15),
			Ui.GREY,
			0.2
		)
		local label, price = title(button, 0.05, 0.06, 0.9, 0.48), text(button, 0.05, 0.56, 0.9, 0.34)
		label.Text = if sold then `x{index}` else "+1"
		local crown = if sold then nil else Ui.sticker(button, "icon_crown", "👑", 0.16, 0.73, 0.42)
		places[index] = { button = button, name = label, price = price, crown = crown }
		button.Activated:Connect(function()
			if not sold then
				if BagPanel.onShop then
					BagPanel.onShop(save)
				end
			elseif index == save.hands + 1 then
				Net.BuyHand:FireServer() -- se i soldi non bastano il server non fa nulla
			end
		end)
	end

	local rows = math.ceil(#Config.objects / COLUMNS)
	local shelf =
		Ui.shelf(panel, UDim2.fromScale(0.018, 0.5), UDim2.fromScale(0.964, 0.47), math.max(rows / SEEN_ROWS, 1))
	type Cell = { button: TextButton, odds: TextLabel, stars: TextLabel, bar: Frame, model: string }
	local cells: { Cell } = {}
	local chosen = 1
	for index, object in Config.objects do
		local column, row = (index - 1) % COLUMNS, (index - 1) // COLUMNS
		local button = Ui.button(
			shelf,
			object.id,
			UDim2.fromScale(0.006 + column * 0.163, (row + 0.03) / rows),
			UDim2.fromScale(0.153, 0.92 / rows),
			Ui.GREY,
			0.1
		)
		text(button, 0.03, 0.5, 0.94, 0.15).Text = object.name
		local odds = title(button, 0.03, 0.645, 0.94, 0.17)
		local stars = text(button, 0.03, 0.81, 0.94, 0.12)
		stars.RichText = true
		local track: Frame = make("Frame", {
			Position = UDim2.fromScale(0.1, 0.935),
			Size = UDim2.fromScale(0.8, 0.035),
			BackgroundColor3 = Ui.DARK,
		}, button)
		round(track, 0.5)
		local bar: Frame = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Ui.GOLD }, track)
		round(bar, 0.5)
		cells[index] = { button = button, odds = odds, stars = stars, bar = bar, model = "" }
	end

	local function describe()
		local object = Config.objects[chosen]
		if not save.objects[object.id] then
			line.Text = `{object.name} joins at bag level {Rules.bagLevel(chosen)}`
			more.Text = "A new object always comes out first!"
			return
		end
		local got, missing = Rules.stars(save, object.id)
		line.Text = `{object.name}: its creatures earn +{math.round((Rules.starCash(save, object.id) - 1) * 100)}% cash`
		more.Text = if missing
			then `{missing} more throws for star {got + 1}. Stars stay forever!`
			else "All stars earned: MASTER!"
	end
	local held = save.hands
	local function drawPlaces()
		for index, place in places do
			local price = Config.hands.prices[index - 1]
			local owned = index <= save.hands
			if index > #Config.hands.prices + 1 then
				local four = Rules.owns(save, "hands") or Rules.owns(save, "hand4")
				local five = Rules.owns(save, "hands") or Rules.owns(save, "hand5")
				local count = (if four then 1 else 0) + (if five then 1 else 0)
				owned = index - #Config.hands.prices - 1 <= count
				place.button.Visible = owned or Players.LocalPlayer:GetAttribute("CanBuyThrows") == true
				place.button.BackgroundColor3 = if owned then Ui.GREEN else Ui.PURPLE
				if place.crown then
					place.crown.Visible = not owned
				end
				place.price.Position = UDim2.fromScale(if owned then 0.05 else 0.28, 0.56)
				place.price.Size = UDim2.fromScale(if owned then 0.9 else 0.67, 0.34)
				Ui.symbol(place.price, if owned then "✔" else "SHOP")
				continue
			end
			local ready = not owned and index == save.hands + 1 and save.cash >= price
			place.button.BackgroundColor3 = if owned then Ui.GREEN elseif ready then Ui.GOLD else Ui.GREY
			Ui.symbol(place.price, if owned then "✔" else `${EconomyMath.formatNumber(price)}`)
		end
		if save.hands > held then
			held = save.hands
			Ui.sparks(places[held].button, Ui.GOLD)
			Ui.pop(places[held].button, 1.4, 0.5)
			Sound.play("jackpot")
		end
	end
	local function draw()
		drawPlaces()
		level.Text = `{Config.bag.forms[Rules.bagLook(save)].name}  LV {save.bag}`
		cash.Text = `+{math.round((save.bag - 1) * Config.bag.cash * 100)}% cash from the bag`
		local percents = EconomyMath.oddsPercent(Rules.bagOutcomes(save))
		for index, object in Config.objects do
			local cell, owned = cells[index], save.objects[object.id] == true
			local model = `{object.id}{owned}`
			if cell.model ~= model then
				cell.model = model
				local old = cell.button:FindFirstChildOfClass("ViewportFrame")
				if old then
					old:Destroy()
				end
				Ui.icon(cell.button, object.id, nil, 0.52, not owned)
				cell.button.BackgroundColor3 = if owned then Ui.BLUE else Ui.GREY
			end
			cell.odds.Text = if owned then BagPanel.percent(percents[object.id]) else `LV {Rules.bagLevel(index)}`
			cell.odds.TextColor3 = if owned then Ui.GOLD else Ui.WHITE
			cell.stars.Text = BagPanel.stars(save, object.id)
			local got, missing = Rules.stars(save, object.id)
			local from, to = Config.mastery.throws[got] or 0, Config.mastery.throws[got + 1]
			cell.bar.Size = UDim2.fromScale(if missing and to then 1 - missing / (to - from) else 1, 1)
		end
		describe()
	end
	for index, cell in cells do
		local function choose()
			chosen = index
			describe()
		end
		cell.button.Activated:Connect(function()
			choose()
			Sound.play("tick", 1.4)
		end)
		cell.button.SelectionGained:Connect(choose)
	end
	draw()
	redraw = function(new)
		save = new
		draw()
	end
	panel.Destroying:Once(function()
		redraw = nil
	end)
end

return BagPanel
