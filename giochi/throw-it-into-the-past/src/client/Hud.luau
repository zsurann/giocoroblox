--!strict
-- L'interfaccia. Mostra lo stato e avvisa quando si preme qualcosa; non decide nulla.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Ui = require(script.Parent.Ui)

local make, round, text, button, icon = Ui.make, Ui.round, Ui.text, Ui.button, Ui.icon
local DARK, GREEN, GREY, GOLD, PURPLE, WHITE = Ui.DARK, Ui.GREEN, Ui.GREY, Ui.GOLD, Ui.PURPLE, Ui.WHITE
local gui = Ui.gui
local format = EconomyMath.formatNumber

local Hud = {}

local cashLabel = text(gui, 0.3, 0, 0.4, 0.1)
cashLabel.TextColor3 = GOLD
local incomeLabel = text(gui, 0.3, 0.1, 0.4, 0.05)
local eventLabel = text(gui, 0.3, 0.155, 0.4, 0.05)
local toastLabel = text(gui, 0.3, 0.215, 0.4, 0.065)
local counterLabel = text(gui, 0.1, 0.3, 0.8, 0.17)
local counterEra = text(gui, 0.2, 0.47, 0.6, 0.08)

-- Barra del tempo e pulsante di lancio
local aimPanel: Frame = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
local hintLabel = text(aimPanel, 0.22, 0.565, 0.56, 0.06)
local yearsLabel = text(aimPanel, 0.25, 0.63, 0.5, 0.055)
local bar: Frame = make("Frame", {
	Name = "Timeline",
	Position = UDim2.fromScale(0.22, 0.695),
	Size = UDim2.fromScale(0.56, 0.1),
	BackgroundColor3 = DARK,
}, aimPanel)
round(bar, 0.2, 4)
local bandsFrame = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, bar)
local marker: Frame = make("Frame", {
	Name = "Marker",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0, 0.5),
	Size = UDim2.new(0, 8, 1.4, 0),
	BackgroundColor3 = WHITE,
	ZIndex = 5,
}, bar)
round(marker, 0.5, 2)
local throwButton = button(aimPanel, "Throw", UDim2.fromScale(0.39, 0.82), UDim2.fromScale(0.22, 0.17), GREEN)
local throwText = text(throwButton, 0.08, 0.12, 0.84, 0.76)
local function showKeys()
	throwText.Text = if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
		then "THROW! [E]"
		else "THROW!"
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(showKeys)
showKeys()

-- Oggetti da lanciare
local belt: Frame = make("Frame", {
	Name = "Belt",
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.01, 0.02),
	Size = UDim2.fromScale(0.17, 0.6),
}, gui)
make("UIAspectRatioConstraint", { AspectRatio = 2 / 3 }, belt)
make("UIGridLayout", {
	CellSize = UDim2.fromScale(0.46, 0.31),
	CellPadding = UDim2.fromScale(0.06, 0.03),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, belt)

-- Miglioramento e libro delle scoperte
local reachButton = button(gui, "Reach", UDim2.fromScale(0.82, 0.36), UDim2.fromScale(0.17, 0.18), GREEN)
local reachTitle = text(reachButton, 0.06, 0.08, 0.88, 0.45)
reachTitle.Text = "+ REACH"
local reachPrice = text(reachButton, 0.06, 0.54, 0.88, 0.38)
local bookButton = button(gui, "Book", UDim2.fromScale(0.82, 0.57), UDim2.fromScale(0.17, 0.12), PURPLE)
local bookTitle = text(bookButton, 0.06, 0.15, 0.88, 0.7)

-- Rinascita e scambi, accanto agli oggetti
local rebirthButton = button(gui, "Rebirth", UDim2.fromScale(0.19, 0.02), UDim2.fromScale(0.1, 0.16), GREY)
text(rebirthButton, 0.06, 0.1, 0.88, 0.42).Text = "REBIRTH"
local rebirthCount = text(rebirthButton, 0.06, 0.54, 0.88, 0.36)
Hud.tradeButton = button(gui, "TradeButton", UDim2.fromScale(0.19, 0.21), UDim2.fromScale(0.1, 0.16), PURPLE)
text(Hud.tradeButton, 0.06, 0.25, 0.88, 0.5).Text = "TRADE"

-- Cartellino del reperto
local card: Frame = make("Frame", {
	Name = "Card",
	Visible = false,
	Position = UDim2.fromScale(0.27, 0.62),
	Size = UDim2.fromScale(0.46, 0.36),
	BackgroundColor3 = DARK,
}, gui)
round(card, 0.1)
local cardStroke = make("UIStroke", { Thickness = 5 }, card)
local cardScale = make("UIScale", {}, card)
local cardIcon: Frame = make("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.02, 0.05),
	Size = UDim2.fromScale(0.34, 0.9),
}, card)
local cardTag = text(card, 0.38, 0.06, 0.58, 0.24)
local cardName = text(card, 0.38, 0.31, 0.58, 0.34)
local cardIncome = text(card, 0.38, 0.68, 0.58, 0.24)

local save: Rules.Save?
local friends = 0
local receivedAt = 0
local selected = "seed"
local turnCard: (() -> ())?

Hud.onThrow = nil :: (() -> ())?
Hud.aiming = true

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
	task.delay(4, function()
		if toastLabel.Text == message then
			toastLabel.Text = ""
		end
	end)
end

function Hud.yearsText(years: number): string
	return `{format(years)} YEARS AGO`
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
	return "Hit the center of an age for bigger finds!"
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
		make("Frame", { -- zona PERFECT
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(Config.perfectZone, 1),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
		}, band)
		text(band, 0.03, 0.15, 0.94, 0.7).Text = if era == hot then `LUCKY! {info.name}` else info.name
	end
end

local function drawSlots(current: Rules.Save)
	for _, object in Config.objects do
		local slot = slots[object.id]
		local owned = current.objects[object.id] == true
		slot.price.Text = if owned then object.name else `${format(object.price)}`
		slot.button.BackgroundColor3 = if owned then PURPLE else GREY
		slot.stroke.Color = if object.id == selected then GOLD else DARK
		slot.stroke.Thickness = if object.id == selected then 5 else 3
	end
end

function Hud.setState(newSave: Rules.Save, newFriends: number)
	save, friends, receivedAt = newSave, newFriends, os.clock()
	if not newSave.objects[selected] then -- dopo una rinascita
		selected = "seed"
	end
	drawBands(newSave)
	drawSlots(newSave)
	local found, needed = Rules.discoveries(newSave), Rules.rebirthFinds(newSave.rebirths)
	rebirthCount.Text = `{math.min(found, needed)}/{needed}`
	rebirthButton.BackgroundColor3 = if found >= needed then GREEN else GREY
	bookTitle.Text = `BOOK {Rules.discoveries(newSave)}/{#Config.objects * #Config.eras}`
	local income = `+${format(Rules.income(newSave, friends))}/s`
	incomeLabel.Text = if friends > 0
		then `{income}  (friends +{math.round(friends * Config.friendBonus * 100)}%)`
		else income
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
			Hud.toast(`You need ${format(object.price)}`)
		end
	end
	slotButton.Activated:Connect(choose)
	UserInputService.InputBegan:Connect(function(input, processed) -- su PC: tasti da 1 a 6
		if not processed and not Ui.isPanelOpen() and input.KeyCode.Value == Enum.KeyCode.Zero.Value + index then
			choose()
		end
	end)
end

reachButton.Activated:Connect(function()
	local cost = save and Rules.reachCost(save.reach)
	if cost and Hud.cash() < cost then
		Hud.toast(`You need ${format(cost)}`)
	else
		Net.BuyReach:FireServer()
	end
end)

throwButton.Activated:Connect(function()
	if Hud.onThrow then
		Hud.onThrow()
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
		Size = UDim2.fromScale(0.96, 0.62),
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
			Size = UDim2.fromScale(0.98, 0.45),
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
	local footer = text(panel, 0.02, 0.77, 0.96, 0.21)
	footer.Text = table.concat({
		`Every new find: +{Config.discoveryBonus * 100}% cash. Copies: +{Config.copyBonus * 100}% each.`,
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

-- Gli anni che scorrono all'indietro, poi il nome dell'epoca.
function Hud.countYears(throw: Net.Throw, seconds: number)
	local start = os.clock()
	while true do
		local progress = math.min((os.clock() - start) / seconds, 1)
		counterLabel.Text = Hud.yearsText(math.floor(throw.years ^ progress))
		if progress == 1 then
			break
		end
		RunService.Heartbeat:Wait()
	end
	local era = Config.eras[throw.era]
	counterEra.Text = if throw.perfect then `PERFECT!  {era.name}` else era.name
	counterEra.TextColor3 = Color3.fromHex(era.color)
end

function Hud.showCard(throw: Net.Throw)
	counterLabel.Text, counterEra.Text = "", ""
	local era = Config.eras[throw.era]
	local size = Config.sizes[throw.size]
	local artifact = Artifacts.finds[Rules.key(throw.object, era.id)]
	local color = Color3.fromHex(size.color)
	cardIcon:ClearAllChildren()
	local _, turn = icon(cardIcon, artifact.parts)
	turnCard = turn
	cardTag.Text = if throw.isNew then "NEW DISCOVERY!" else `COPY x{throw.copies}`
	cardTag.TextColor3 = if throw.isNew then GOLD else WHITE
	cardName.Text = if throw.size > 1 then `{string.upper(size.id)} {artifact.name}` else artifact.name
	cardName.TextColor3 = color
	cardStroke.Color = color
	cardIncome.Text = if throw.isNew
		then `+{Config.discoveryBonus * 100}% cash forever`
		else `+{Config.copyBonus * 100}% for this find`
	cardScale.Scale = 0.3
	card.Visible = true
	game:GetService("TweenService"):Create(cardScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

function Hud.setAiming(aiming: boolean)
	Hud.aiming = aiming
	aimPanel.Visible = aiming
	if aiming then
		card.Visible = false
		turnCard = nil
		counterLabel.Text, counterEra.Text = "", ""
	end
end

RunService.RenderStepped:Connect(function()
	if not save then
		return
	end
	local cash = Hud.cash()
	cashLabel.Text = `${format(cash)}`
	local cost = Rules.reachCost(save.reach)
	reachPrice.Text = if cost then `${format(cost)}` else "MAX"
	reachButton.BackgroundColor3 = if cost and cash >= cost then GREEN else GREY
	for _, object in Config.objects do
		if not save.objects[object.id] then
			slots[object.id].button.BackgroundColor3 = if cash >= object.price then GREEN else GREY
		end
	end
	if turnCard then
		turnCard()
	end
	local now = workspace:GetServerTimeNow()
	local event, active, left = Rules.eventAt(now)
	local clock = string.format("%d:%02d", left // 60, left % 60)
	eventLabel.Text = if active then `{event.name}! {event.text}  {clock}` else `{event.name} in {clock}`
	eventLabel.TextColor3 = if active then Color3.fromHex(event.color) else WHITE
	if Hud.aiming then
		local fraction = Rules.cursor(now)
		marker.Position = UDim2.fromScale(fraction, 0.5)
		yearsLabel.Text = Hud.yearsText(Rules.aim(save.reach, fraction).years)
		hintLabel.Text = hint(save, cash)
	end
end)

return Hud
