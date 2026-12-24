--!strict
-- L'interfaccia. Mostra lo stato e avvisa quando si preme qualcosa; non decide nulla.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Aim = require(script.Parent.Aim)
local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Parent.Effects)
local Net = require(ReplicatedStorage.Shared.Net)
local Overlay = require(script.Parent.Overlay)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local make, round, text, title, button, icon = Ui.make, Ui.round, Ui.text, Ui.title, Ui.button, Ui.icon
local DARK, GREEN, GREY, GOLD, PURPLE, WHITE = Ui.DARK, Ui.GREEN, Ui.GREY, Ui.GOLD, Ui.PURPLE, Ui.WHITE
local gui = Ui.gui
local format = EconomyMath.formatNumber

local Hud = {}

-- La schermata normale: sparisce quando si mira e durante lo spettacolo
local main: Frame = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)

local function left(label: TextLabel): TextLabel
	label.TextXAlignment = Enum.TextXAlignment.Left
	return label
end

local function pill(parent: Instance, x: number, y: number, w: number, h: number): Frame
	local frame = make("Frame", {
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0.35,
	}, parent)
	round(frame, 0.5)
	return frame
end

-- In alto a sinistra i soldi, in alto al centro l'evento e gli avvisi
text(main, 0.005, 0.01, 0.055, 0.11).Text = "💵"
local cashLabel = left(title(main, 0.065, 0.005, 0.24, 0.12))
cashLabel.TextColor3 = GOLD
local incomeLabel = left(text(main, 0.065, 0.125, 0.26, 0.06))
incomeLabel.TextColor3 = Color3.fromHex("7CFF6B")
local eventPill = pill(main, 0.345, 0.01, 0.31, 0.08)
local eventLabel = text(eventPill, 0.05, 0.12, 0.9, 0.76)
local toastPill = pill(main, 0.2, 0.2, 0.6, 0.09)
toastPill.Visible = false
toastPill.ZIndex = 9
local toastLabel = text(toastPill, 0.04, 0.12, 0.92, 0.76)
toastLabel.TextColor3 = GOLD

-- La mira, solo dopo THROW: anni, barra del tempo e un tocco ovunque per lanciare
local aimPanel: Frame =
	make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, gui)
local launchArea: TextButton = make("TextButton", {
	Name = "Launch",
	Text = "",
	AutoButtonColor = false,
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(-0.5, -0.5), -- anche i bordi fuori dall'area sicura
	Size = UDim2.fromScale(2, 2),
	ZIndex = 0,
}, aimPanel)
local yearsLabel = title(aimPanel, 0.15, -0.05, 0.7, 0.16) -- appena sopra l'area sicura: al centro è libero
local zoneLabel = text(aimPanel, 0.25, 0.595, 0.5, 0.075)
local launchLabel = title(aimPanel, 0.2, 0.855, 0.6, 0.13)
launchLabel.TextColor3 = GOLD
local backButton = button(aimPanel, "Back", UDim2.fromScale(0.008, 0.02), UDim2.fromScale(0.09, 0.16), Ui.RED)
make("UIAspectRatioConstraint", {}, backButton)
title(backButton, 0.2, 0.15, 0.6, 0.68).Text = "X"
local bar: Frame = make("Frame", {
	Name = "Timeline",
	Position = UDim2.fromScale(0.1, 0.7),
	Size = UDim2.fromScale(0.8, 0.13),
	BackgroundColor3 = DARK,
}, aimPanel)
round(bar, 0.3, 4)
local bandsFrame = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, bar)
local marker: Frame = make("Frame", {
	Name = "Marker",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0, 0.5),
	Size = UDim2.fromScale(0.012, 1.4),
	BackgroundColor3 = WHITE,
	ZIndex = 5,
}, bar)
round(marker, 0.5, 2.5)
local knob: Frame = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0),
	Size = UDim2.fromScale(2.6, 2.6),
	SizeConstraint = Enum.SizeConstraint.RelativeXX,
	BackgroundColor3 = Ui.PINK,
}, marker)
round(knob, 0.5, 2.5)

-- Il pulsante che porta alla mira
local hintLabel = text(main, 0.2, 0.68, 0.6, 0.065)
local throwButton = button(main, "Throw", UDim2.fromScale(0.34, 0.765), UDim2.fromScale(0.3, 0.22), GOLD)
title(throwButton, 0.34, 0.14, 0.61, 0.7).Text = "THROW!"
local throwIcon: Frame = make("Frame", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.13, 0.36),
	Size = UDim2.fromScale(0.5, 1.55),
}, throwButton)
make("UIAspectRatioConstraint", {}, throwIcon)
local keyChip: Frame = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.98, 0.1),
	Size = UDim2.fromScale(0.42, 0.42),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundColor3 = WHITE,
}, throwButton)
round(keyChip, 0.25, 2.5)
text(keyChip, 0.1, 0.08, 0.8, 0.84).Text = "E"
local function showKeys()
	local input = UserInputService.PreferredInput
	keyChip.Visible = input == Enum.PreferredInput.KeyboardAndMouse
	launchLabel.Text = if input == Enum.PreferredInput.KeyboardAndMouse
		then "CLICK OR PRESS E!"
		elseif input == Enum.PreferredInput.Gamepad then "PRESS R2!"
		else "TAP TO THROW!"
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(showKeys)
showKeys()

-- Oggetti da lanciare: a destra, sopra il tasto di salto dei telefoni
local belt: Frame = make("Frame", {
	Name = "Belt",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(0.99, 0.02),
	Size = UDim2.fromScale(0.2, 0.6),
}, main)
make("UIAspectRatioConstraint", { AspectRatio = 2 / 3 }, belt)
make("UIGridLayout", {
	CellSize = UDim2.fromScale(0.46, 0.31),
	CellPadding = UDim2.fromScale(0.06, 0.025),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, belt)

-- Gittata, accanto al lancio
local reachButton = button(main, "Reach", UDim2.fromScale(0.655, 0.795), UDim2.fromScale(0.125, 0.19), GREEN)
title(reachButton, 0.06, 0.12, 0.88, 0.4).Text = "+REACH"
local reachPrice = text(reachButton, 0.06, 0.52, 0.88, 0.34)

-- Colonna di sinistra: tasti quadrati con icona, nome e conto
local function side(name: string, y: number, color: Color3, emoji: string, caption: string): (TextButton, TextLabel)
	local square = button(main, name, UDim2.fromScale(0.008, y), UDim2.fromScale(0.105, 0.185), color)
	make("UIAspectRatioConstraint", { AspectRatio = 1 }, square)
	text(square, 0.16, 0.04, 0.68, 0.52).Text = emoji
	text(square, 0.05, 0.53, 0.9, 0.22).Text = caption
	return square, text(square, 0.05, 0.73, 0.9, 0.2)
end
local bookButton, bookCount = side("Book", 0.21, Ui.BLUE, "📖", "BOOK")
local rebirthButton, rebirthCount = side("Rebirth", 0.41, Ui.PINK, "🌀", "REBIRTH")
local tradeButton, tradeCount = side("TradeButton", 0.61, PURPLE, "🤝", "TRADE")
tradeCount.Text = "friends"
Hud.tradeButton = tradeButton
-- Il pallino rosso: qui c'è qualcosa da fare
local badge: Frame = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.94, 0.06),
	Size = UDim2.fromScale(0.36, 0.36),
	BackgroundColor3 = Ui.RED,
	Visible = false,
}, rebirthButton)
round(badge, 0.5, 2.5)
text(badge, 0.1, 0.1, 0.8, 0.8).Text = "!"

-- Le scritte dello spettacolo: il viaggio e il cartellino della scoperta
local travel: Frame = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, gui)
local travelEra = title(travel, 0.15, 0.06, 0.7, 0.19)
local travelYears = title(travel, 0.15, 0.72, 0.7, 0.16)
travelYears.TextColor3 = GOLD
local dots: { Frame } = {}
for era in Config.eras do
	local dot: Frame = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5 + (era - 3.5) * 0.05, 0.3),
		Size = UDim2.fromScale(0.05, 0.05),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
	}, travel)
	round(dot, 0.5, 2.5)
	dots[era] = dot
end
local perfectLabel = title(gui, 0.2, 0.32, 0.6, 0.24)
perfectLabel.Text = "PERFECT!"
perfectLabel.TextColor3 = GOLD
perfectLabel.Rotation = -6
perfectLabel.Visible = false

local card: Frame = make("Frame", {
	Name = "Card",
	Visible = false,
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
}, gui)
local cardTag: Frame = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.045),
	Size = UDim2.fromScale(0.4, 0.12),
	BackgroundColor3 = Ui.PINK,
	Rotation = -2,
}, card)
round(cardTag, 0.35, 4)
Ui.gloss(cardTag, 0.35)
local cardTagText = title(cardTag, 0.05, 0.14, 0.9, 0.72)
local cardName = title(card, 0.1, 0.665, 0.8, 0.16)
local cardSize = text(card, 0.2, 0.825, 0.6, 0.085)
local cardIncome = text(card, 0.25, 0.915, 0.5, 0.07)
cardIncome.TextColor3 = Color3.fromHex("7CFF6B")

local save: Rules.Save?
local friends = 0
local receivedAt = 0
local selected = "seed"
local turnThrow: (() -> ())?

Hud.onThrow = nil :: (() -> ())?
Hud.onBack = nil :: (() -> ())?
Hud.aiming = false

type Slot = { stroke: UIStroke, price: TextLabel, button: TextButton }
local slots: { [string]: Slot } = {}

function Hud.cash(): number
	return if save then save.cash + Rules.income(save, friends) * (os.clock() - receivedAt) else 0
end

function Hud.selected(): string
	return selected
end

function Hud.toast(message: string)
	toastLabel.Text = message
	toastPill.Visible = true
	Ui.pop(toastLabel, 0.6)
	task.delay(4, function()
		if toastLabel.Text == message then
			toastLabel.Text = ""
			toastPill.Visible = false
		end
	end)
end

-- Soldi che non bastano: suono sordo e tasto che dice di no.
local function refuse(target: GuiObject, price: number)
	Sound.play("nope")
	Hud.toast(`You need ${format(price)}`)
	target.Rotation = 5
	Ui.tween(target, 0.5, Enum.EasingStyle.Elastic, { Rotation = 0 })
end

function Hud.yearsText(years: number): string
	return if years == 1 then "1 YEAR AGO" else `{format(years)} YEARS AGO`
end

local function hint(current: Rules.Save, cash: number): string
	if Rules.discoveries(current) == 0 then
		return "Tap THROW! and see what your seed becomes"
	end
	if Rules.discoveries(current) >= Rules.rebirthFinds(current.rebirths) then
		return "You can REBIRTH: start over with more cash forever!"
	end
	local cost = Rules.reachCost(current.reach)
	if cost and cash >= cost then
		return "Tap + REACH to throw further back in time!"
	end
	for _, object in Config.objects do
		if not current.objects[object.id] then
			if cash >= object.price then
				return `New object ready: tap {string.upper(object.name)}!`
			end
			break
		end
	end
	local reach = Rules.reach(current.reach)
	for era = math.ceil(reach - 1e-9), 1, -1 do
		for _, object in Config.objects do
			if current.objects[object.id] and not current.finds[Rules.key(object.id, Config.eras[era].id)] then
				return `Not found yet: {object.name} + {Config.eras[era].name}`
			end
		end
	end
	return "Stop on the white zone of an age for bigger finds!"
end

local function drawBands(current: Rules.Save)
	bandsFrame:ClearAllChildren()
	local reach = Rules.reach(current.reach)
	local hot = Rules.hotEra(workspace:GetServerTimeNow())
	for era = 1, math.ceil(reach - 1e-9) do
		local info = Config.eras[era]
		local width = math.min(1, reach - (era - 1)) / reach
		local band = make("Frame", {
			Position = UDim2.fromScale((era - 1) / reach, 0),
			Size = UDim2.fromScale(width, 1),
			BackgroundColor3 = Color3.fromHex(info.color),
			BorderSizePixel = 0,
		}, bandsFrame)
		round(band, 0.3)
		make("UIGradient", { Rotation = 90, Color = ColorSequence.new(WHITE, Color3.fromHex("B9B3D9")) }, band)
		make("Frame", { -- zona PERFECT
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(Config.perfectZone, 1),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
		}, band)
		text(band, 0.03, 0.17, 0.94, 0.66).Text = if era == hot then `🍀 {info.name}` else info.name
	end
end

local shownIcon = ""
local function drawSlots(current: Rules.Save)
	for _, object in Config.objects do
		local slot = slots[object.id]
		local owned = current.objects[object.id] == true
		slot.price.Text = if owned then object.name else `${format(object.price)}`
		slot.button.BackgroundColor3 = if object.id == selected then GOLD elseif owned then PURPLE else GREY
		slot.stroke.Color = if object.id == selected then WHITE else DARK
		Ui.thickness(slot.stroke, if object.id == selected then 4 else 3)
	end
	if shownIcon ~= selected then -- l'oggetto scelto salta fuori dal tasto THROW
		shownIcon = selected
		local old = throwIcon:FindFirstChildOfClass("ViewportFrame")
		if old then
			old:Destroy()
		end
		local _, turn = icon(throwIcon, Artifacts.objects[selected])
		turnThrow = turn
		Ui.pop(throwIcon, 0.3)
	end
end

function Hud.setState(newSave: Rules.Save, newFriends: number)
	local old = save
	save, friends, receivedAt = newSave, newFriends, os.clock()
	Effects.multiplier = Rules.multiplier(newSave, newFriends)
	if not newSave.objects[selected] then -- dopo una rinascita
		selected = "seed"
	end
	drawBands(newSave)
	drawSlots(newSave)
	local found, needed = Rules.discoveries(newSave), Rules.rebirthFinds(newSave.rebirths)
	rebirthCount.Text = `{math.min(found, needed)}/{needed}`
	rebirthButton.BackgroundColor3 = if found >= needed then GREEN else Ui.PINK
	badge.Visible = found >= needed
	bookCount.Text = `{found}/{#Config.objects * #Config.eras}`
	local income = `+${format(Rules.income(newSave, friends))}/s`
	incomeLabel.Text = if friends > 0
		then `{income}  (friends +{math.round(friends * Config.friendBonus * 100)}%)`
		else income
	if not old then
		return
	end
	if newSave.rebirths > old.rebirths then
		Overlay.flash(WHITE, 1.2)
		Sound.play("jackpot")
		Effects.celebrate(GOLD)
		Effects.swallow(GOLD)
	elseif newSave.reach > old.reach then
		Sound.play("buy")
		Effects.celebrate(GREEN)
		Ui.pop(bandsFrame, 0.9)
	elseif newSave.objects[selected] and not old.objects[selected] then
		Sound.play("found")
		Effects.celebrate(GOLD)
	end
end

for index, object in Config.objects do
	local slotButton = button(belt, object.id, UDim2.new(), UDim2.new(), GREY)
	slotButton.LayoutOrder = index
	local viewport = icon(slotButton, Artifacts.objects[object.id])
	viewport.Size = UDim2.fromScale(1, 0.75)
	slots[object.id] = {
		stroke = slotButton:FindFirstChildOfClass("UIStroke") :: UIStroke,
		price = text(slotButton, 0.05, 0.68, 0.9, 0.3),
		button = slotButton,
	}
	local function choose()
		if save and save.objects[object.id] then
			selected = object.id
			drawSlots(save)
		elseif Hud.cash() >= object.price then
			selected = object.id
			Net.BuyObject:FireServer(object.id)
		else
			refuse(slotButton, object.price)
		end
	end
	slotButton.Activated:Connect(choose)
	UserInputService.InputBegan:Connect(function(input, processed) -- su PC: tasti da 1 a 6
		if
			not processed
			and main.Visible
			and not Ui.isPanelOpen()
			and input.KeyCode.Value == Enum.KeyCode.Zero.Value + index
		then
			choose()
		end
	end)
end

reachButton.Activated:Connect(function()
	local cost = save and Rules.reachCost(save.reach)
	if cost and Hud.cash() < cost then
		refuse(reachButton, cost)
	else
		Net.BuyReach:FireServer()
	end
end)

local function pressThrow()
	if Hud.onThrow then
		Hud.onThrow()
	end
end
throwButton.Activated:Connect(pressThrow)
launchArea.MouseButton1Down:Connect(pressThrow) -- quando il dito scende, non quando si alza: conta l'istante
backButton.Activated:Connect(function()
	if Hud.onBack then
		Hud.onBack()
	end
end)

rebirthButton.Activated:Connect(function()
	if not save then
		return
	end
	local current = save
	local found, needed = Rules.discoveries(current), Rules.rebirthFinds(current.rebirths)
	local bonus = 1 + Config.rebirth.cashBonus * current.rebirths
	local panel, close = Ui.panel("RebirthPanel", "REBIRTH")
	local get = text(panel, 0.06, 0.16, 0.88, 0.15)
	get.Text = `YOU GET: x{bonus + Config.rebirth.cashBonus} cash forever (now x{bonus})`
	get.TextColor3 = GOLD
	text(panel, 0.06, 0.34, 0.88, 0.15).Text = "YOU START OVER: cash, reach, objects and all your finds go away"
	text(panel, 0.06, 0.52, 0.88, 0.12).Text = `Finds needed: {found}/{needed}`
	local ready = found >= needed
	local confirm =
		button(panel, "Confirm", UDim2.fromScale(0.3, 0.72), UDim2.fromScale(0.4, 0.2), if ready then GREEN else GREY)
	text(confirm, 0.06, 0.15, 0.88, 0.7).Text = if ready then "REBIRTH NOW" else "NOT YET"
	confirm.Activated:Connect(function()
		if ready then
			Net.Rebirth:FireServer()
		end
		close()
	end)
end)

-- Libro delle scoperte: si costruisce quando si apre
local function odds(perfect: boolean, hot: boolean, event: number): string
	local percents = EconomyMath.oddsPercent(Rules.sizeOutcomes(Rules.luck(perfect, hot, event)))
	local list = {}
	for _, size in Config.sizes do
		table.insert(list, string.format("%s %.1f%%", size.id, percents[size.id]))
	end
	return table.concat(list, ", ")
end

local function openBook(current: Rules.Save)
	local panel = Ui.panel("BookPanel", `TIME BOOK  {Rules.discoveries(current)}/{#Config.objects * #Config.eras}`)
	local list: ScrollingFrame = make("ScrollingFrame", {
		Position = UDim2.fromScale(0.02, 0.14),
		Size = UDim2.fromScale(0.96, 0.76),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 8,
	}, panel)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	local reach = Rules.reach(current.reach)
	for era, info in Config.eras do
		local row = make("Frame", {
			LayoutOrder = era,
			Size = UDim2.fromScale(0.98, 0.4),
			BackgroundColor3 = Color3.fromHex(info.color),
		}, list)
		round(row, 0.1)
		text(row, 0.01, 0.1, 0.13, 0.8).Text = if era - 1 < reach then info.name else "???"
		for index, object in Config.objects do
			local cell = make("Frame", {
				Position = UDim2.fromScale(0.15 + (index - 1) * 0.141, 0.05),
				Size = UDim2.fromScale(0.135, 0.9),
				BackgroundColor3 = DARK,
				BackgroundTransparency = 0.35,
			}, row)
			round(cell, 0.1)
			local key = Rules.key(object.id, info.id)
			local find = current.finds[key]
			if find then
				Ui.find(cell, key, find.size, 0.66)
			else
				text(cell, 0.05, 0.05, 0.9, 0.6).Text = "?"
				text(cell, 0.05, 0.68, 0.9, 0.28).Text = object.name
			end
		end
	end
	local event, active = Rules.eventAt(workspace:GetServerTimeNow())
	local luck = if active then event.luck else 1
	text(panel, 0.02, 0.915, 0.96, 0.065).Text =
		`New find: +{Config.discoveryBonus * 100}% cash. Copy: +{Config.copyBonus * 100}%. Scroll down for the odds`
	local footer = text(list, 0, 0, 0.98, 0.6) -- dentro la lista: anche sul telefono si legge
	footer.LayoutOrder = #Config.eras + 1
	footer.Text = table.concat({
		if luck > 1
			then `{event.name} is on! These odds already include it.`
			else `Odds of each size (a TIME STORM makes bigger finds x{Config.events[1].luck} more likely):`,
		`Normal throw: {odds(false, false, luck)}`,
		`PERFECT: {odds(true, false, luck)}`,
		`LUCKY age of the day: {odds(false, true, luck)}`,
		`LUCKY + PERFECT: {odds(true, true, luck)}`,
	}, "\n")
end

bookButton.Activated:Connect(function()
	if save then
		openBook(save)
	end
end)

-- "home" la schermata normale, "aim" solo la mira, "show" solo lo spettacolo.
function Hud.setMode(mode: "home" | "aim" | "show", perfect: boolean?)
	Hud.aiming = mode == "aim"
	main.Visible, aimPanel.Visible = mode == "home", mode == "aim"
	travel.Visible, card.Visible = false, false
	perfectLabel.Visible = perfect == true
	if perfect then
		Ui.pop(perfectLabel, 2.5, 0.35)
	end
	if mode == "home" then
		Ui.pop(throwButton, 0.7)
	elseif mode == "aim" then
		Ui.pop(bar, 0.6)
		Ui.pop(yearsLabel, 0.4)
		Ui.pop(launchLabel, 0.4, 0.6)
	end
end

function Hud.travel(era: number, years: number, isNew: boolean)
	perfectLabel.Visible = false
	travel.Visible = true
	travelYears.Text = Hud.yearsText(math.floor(years))
	if isNew then
		local info = Config.eras[era]
		travelEra.Text = info.name
		travelEra.TextColor3 = Color3.fromHex(info.color):Lerp(WHITE, 0.25)
		Ui.pop(travelEra, 1.4, 0.3)
		for index, dot in dots do
			dot.BackgroundColor3 = if index <= era then Color3.fromHex(Config.eras[index].color) else DARK
		end
		Ui.pop(dots[era], 2.2, 0.3)
	end
end

function Hud.hideTravel()
	travel.Visible = false
end

function Hud.showCard(throw: Net.Throw)
	local era = Config.eras[throw.era]
	local size = Config.sizes[throw.size]
	cardTagText.Text = if throw.isNew then "NEW DISCOVERY!" else `COPY x{throw.copies}`
	cardTag.BackgroundColor3 = if throw.isNew then Ui.PINK else Ui.BLUE
	cardName.Text = Artifacts.finds[Rules.key(throw.object, era.id)].name
	cardSize.Text = if throw.size > 1 then `{string.upper(size.id)}!  1 in {math.round(throw.odds)}` else era.name
	cardSize.TextColor3 = if throw.size > 1 then Color3.fromHex(size.color) else WHITE
	cardIncome.Text = if throw.isNew
		then `+{Config.discoveryBonus * 100}% cash forever`
		else `+{Config.copyBonus * 100}% for this find`
	card.Visible = true
	Ui.pop(cardTag, 0.2)
	Ui.pop(cardName, 2, 0.35)
	Ui.pop(cardSize, 0.2, 0.6)
	Ui.pop(cardIncome, 0.2, 0.8)
end

local function drawAim(current: Rules.Save, time: number)
	local fraction = Rules.cursor(workspace:GetServerTimeNow())
	local aim = Rules.aim(current.reach, fraction)
	Aim.show(aim.era, aim.perfect)
	marker.Position = UDim2.fromScale(fraction, 0.5)
	knob.BackgroundColor3 = if aim.perfect then GREEN else Ui.PINK
	yearsLabel.Text = Hud.yearsText(aim.years)
	yearsLabel.TextColor3 = Color3.fromHex(Config.eras[aim.era].color):Lerp(WHITE, 0.3)
	zoneLabel.Text = if aim.perfect then "PERFECT!" else "White zone = bigger finds"
	zoneLabel.TextColor3 = if aim.perfect then GOLD else WHITE
	launchLabel.Rotation = math.sin(time * 5) * 1.5
end

RunService.RenderStepped:Connect(function()
	local time = os.clock()
	if save and Hud.aiming then
		drawAim(save, time)
	end
	if not save or not main.Visible then
		return
	end
	local cash = Hud.cash()
	cashLabel.Text = `${format(cash)}`
	local cost = Rules.reachCost(save.reach)
	local canReach = cost ~= nil and cash >= cost
	reachPrice.Text = if cost then `${format(cost)}` else "MAX"
	reachButton.BackgroundColor3 = if canReach then GREEN else GREY
	if canReach then -- si agita: c'è da comprare
		reachButton.Rotation = math.sin(time * 9) * 2.5 * math.max(0, math.sin(time * 1.5))
	end
	for _, object in Config.objects do
		if not save.objects[object.id] then
			slots[object.id].button.BackgroundColor3 = if cash >= object.price then GREEN else GREY
		end
	end
	local now = workspace:GetServerTimeNow()
	local event, active, seconds = Rules.eventAt(now)
	local clock = string.format("%d:%02d", seconds // 60, seconds % 60)
	eventLabel.Text = if active then `⚡ {event.name}! {event.text}  {clock}` else `⏰ {event.name} in {clock}`
	eventLabel.TextColor3 = if active then Color3.fromHex(event.color):Lerp(WHITE, 0.4) else WHITE
	if turnThrow then
		turnThrow()
	end
	throwIcon.Rotation = math.sin(time * 4) * 7
	hintLabel.Text = hint(save, cash)
end)

return Hud
