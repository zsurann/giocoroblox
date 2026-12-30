--!strict
-- L'elenco dei tesori: ognuno con la sua probabilità vera (la stessa lista del sorteggio), le stelle di Maestria e quanto manca
-- alla prossima. Quelli mai trovati si vedono in ombra.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local make, round, text, title = Ui.make, Ui.round, Ui.text, Ui.title
local COLUMNS, SEEN_ROWS = 6, 1.6

local BagPanel = {}
BagPanel.onShop = nil :: ((Rules.Save) -> ())? -- porta al negozio
local redraw: ((Rules.Save) -> ())?

-- Le cinque stelle, piene d'oro quelle guadagnate.
function BagPanel.stars(save: Rules.Save, objectId: string): string
	local most = #Config.mastery.throws
	local got = Rules.stars(save, objectId)
	return `<font color="#FFC629">{string.rep("★", got)}</font><font color="#66708F">{string.rep("★", most - got)}</font>`
end

-- La probabilità che un tesoro esca, scritta corta.
function BagPanel.percent(value: number): string
	return string.format(if value < 1 then "%.2f%%" elseif value < 10 then "%.1f%%" else "%.0f%%", value)
end

-- Le percentuali di adesso, con la fortuna comprata se è accesa.
local function odds(save: Rules.Save, luck: number?): { [string]: number }
	return EconomyMath.oddsPercent(Rules.treasureOutcomes(Rules.boost(save, "luck") * Rules.live.luck * (luck or 1)))
end

function BagPanel.update(save: Rules.Save)
	if redraw then
		redraw(save)
	end
end

function BagPanel.open(first: Rules.Save)
	local save = first
	local panel = Ui.panel("BagPanel", "MY TREASURES", Ui.BLUE, "net", "")

	-- righe colorate: icona in un quadrato, nome, effetto, tacche del livello
	local function row(color: Color3, x: number, y: number, w: number, h: number): Frame
		local frame: Frame = make("Frame", {
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromScale(w, h),
			BackgroundColor3 = color,
		}, panel)
		round(frame, 0.2, 3)
		Ui.ramp(frame)
		return frame
	end
	local function square(frame: Frame, color: Color3): Frame
		local box: Frame = make("Frame", {
			Position = UDim2.fromScale(0, 0.06),
			Size = UDim2.fromScale(0.88, 0.88),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundColor3 = color,
		}, frame)
		round(box, 0.2, 2)
		return box
	end
	local net = row(Ui.BLUE, 0.018, 0.175, 0.36, 0.15)
	Ui.sticker(square(net, Ui.BLUE:Lerp(Ui.NIGHT, 0.45)), "net", "", 0.5, 0.5, 0.95)
	local level = title(net, 0.24, 0.02, 0.73, 0.4)
	level.TextXAlignment = Enum.TextXAlignment.Left
	local cash = text(net, 0.24, 0.42, 0.73, 0.3)
	cash.TextXAlignment, cash.TextColor3 = Enum.TextXAlignment.Left, Ui.LIME
	local found = Ui.pips(net, 0.245, 0.75, 0.72, 0.18, #Config.objects, Ui.GOLD)
	-- la Maestria dell'oggetto toccato
	local mastery = row(Ui.PURPLE:Lerp(Ui.NIGHT, 0.2), 0.39, 0.175, 0.592, 0.15)
	local model = square(mastery, Ui.PURPLE:Lerp(Ui.NIGHT, 0.55))
	local line, more = text(mastery, 0.15, 0.06, 0.62, 0.46), text(mastery, 0.15, 0.53, 0.62, 0.4)
	line.TextColor3 = Ui.GOLD
	local earned = Ui.pips(mastery, 0.79, 0.36, 0.195, 0.28, #Config.mastery.throws, Ui.GOLD)

	-- quanti oggetti escono insieme: i primi posti con i soldi, gli ultimi due con un pass
	local catch = row(Ui.ORANGE, 0.018, 0.34, 0.964, 0.158)
	Ui.sticker(square(catch, Ui.ORANGE:Lerp(Ui.NIGHT, 0.4)), "icon_rocket", "", 0.5, 0.5, 0.9)
	local lead = title(catch, 0.075, 0.03, 0.17, 0.68)
	lead.Text, lead.TextXAlignment = "CATCH\nAT ONCE", Enum.TextXAlignment.Left
	local slots = Ui.pips(catch, 0.077, 0.74, 0.165, 0.18, Config.hands.most, Ui.LIME)
	local places: { { button: TextButton, name: TextLabel, price: TextLabel, crown: Frame? } } = {}
	for index = 1, Config.hands.most do
		local sold = index <= #Config.hands.prices + 1 -- con i soldi
		local button = Ui.button(
			panel,
			`Hand{index}`,
			UDim2.fromScale(0.27 + (index - 1) * 0.142, 0.346),
			UDim2.fromScale(0.134, 0.146),
			Ui.GREY,
			0.2
		)
		local label, price = title(button, 0.05, 0.06, 0.9, 0.48), text(button, 0.05, 0.56, 0.9, 0.34)
		label.Text = if sold then `x{index}` else "+1"
		local crown = if sold then nil else Ui.sticker(button, "icon_crown", "", 0.16, 0.73, 0.42)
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
	local HIGH = 0.46 -- la vetrina sulla finestra: CanvasSize si misura sulla finestra
	local shelf = Ui.shelf(
		panel,
		UDim2.fromScale(0.018, 0.515),
		UDim2.fromScale(0.964, HIGH),
		math.max(rows / SEEN_ROWS, 1) * HIGH
	)
	type Cell = { button: TextButton, odds: TextLabel, tag: Frame, stars: TextLabel, bar: Frame, model: string }
	local cells: { Cell } = {}
	local chosen = 1
	for index, object in Config.objects do
		local column, line_ = (index - 1) % COLUMNS, (index - 1) // COLUMNS
		local button = Ui.card(
			shelf,
			object.id,
			UDim2.fromScale(0.004 + column * 0.163, (line_ + 0.03) / rows),
			UDim2.fromScale(0.153, 0.92 / rows),
			Ui.GREY
		)
		title(button, 0.03, 0.66, 0.94, 0.18).Text = object.name
		local stars = text(button, 0.03, 0.82, 0.94, 0.13)
		stars.RichText = true
		local tag = Ui.tag(button, "", Ui.ORANGE, true)
		tag.Position, tag.Size = UDim2.fromScale(0.76, 0.13), UDim2.fromScale(0.46, 0.23)
		local track: Frame = make("Frame", {
			Position = UDim2.fromScale(0.1, 0.945),
			Size = UDim2.fromScale(0.8, 0.035),
			BackgroundColor3 = Ui.DARK,
		}, button)
		round(track, 0.5)
		local bar: Frame = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Ui.GOLD }, track)
		round(bar, 0.5)
		local odds = tag:FindFirstChildOfClass("TextLabel") :: TextLabel
		cells[index] = { button = button, odds = odds, tag = tag, stars = stars, bar = bar, model = "" }
	end

	local function describe()
		local object = Config.objects[chosen]
		local seen = Rules.hasTreasure(save, chosen)
		cash.Text = `Golden throw: {BagPanel.percent(odds(save, Config.goldenLuck)[object.id])}`
		for index, cell in cells do
			local stroke = cell.button:FindFirstChildOfClass("UIStroke") :: UIStroke
			stroke.Color = if index == chosen then Ui.WHITE else Ui.DARK
		end
		local old = model:FindFirstChildOfClass("ViewportFrame")
		if old then
			old:Destroy()
		end
		Ui.icon(model, object.id, nil, nil, not seen)
		earned((Rules.stars(save, object.id)))
		local got, missing = Rules.stars(save, object.id)
		line.Text = `{object.name}: its pets earn +{math.round((Rules.starCash(save, object.id) - 1) * 100)}% cash`
		more.Text = if missing
			then `{missing} more throws for star {got + 1}. Stars stay forever!`
			else "All stars earned: MASTER!"
	end
	local held = save.hands
	local function drawPlaces()
		local open = 0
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
				open += if owned then 1 else 0
				place.price.Position = UDim2.fromScale(if owned then 0.05 else 0.28, 0.56)
				place.price.Size = UDim2.fromScale(if owned then 0.9 else 0.67, 0.34)
				Ui.symbol(place.price, if owned then "✔" else "SHOP")
				continue
			end
			open += if owned then 1 else 0
			local ready = not owned and index == save.hands + 1 and save.cash >= price
			place.button.BackgroundColor3 = if owned then Ui.GREEN elseif ready then Ui.GOLD else Ui.GREY
			Ui.symbol(place.price, if owned then "✔" else `${EconomyMath.formatNumber(price)}`)
		end
		slots(open)
		if save.hands > held then
			held = save.hands
			Ui.sparks(places[held].button, Ui.GOLD)
			Ui.pop(places[held].button, 1.4, 0.5)
			Sound.play("jackpot")
		end
	end
	local function draw()
		drawPlaces()
		local percents = odds(save)
		local count = 0
		for index, object in Config.objects do
			local cell, owned = cells[index], Rules.hasTreasure(save, index)
			count += if owned then 1 else 0
			local model = `{object.id}{owned}`
			if cell.model ~= model then
				cell.model = model
				local old = cell.button:FindFirstChildOfClass("ViewportFrame")
				if old then
					old:Destroy()
				end
				Ui.icon(cell.button, object.id, nil, 0.66, not owned)
				cell.button.BackgroundColor3 = if owned then Ui.BLUE else Ui.GREY
				cell.tag.BackgroundColor3 = if owned then Ui.ORANGE else Ui.SLATE
			end
			cell.odds.Text = BagPanel.percent(percents[object.id])
			cell.stars.Text = BagPanel.stars(save, object.id)
			local got, missing = Rules.stars(save, object.id)
			local from, to = Config.mastery.throws[got] or 0, Config.mastery.throws[got + 1]
			cell.bar.Size = UDim2.fromScale(if missing and to then 1 - missing / (to - from) else 1, 1)
		end
		level.Text = `{count}/{#Config.objects} FOUND`
		found(count)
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
