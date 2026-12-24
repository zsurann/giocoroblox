--!strict
-- L'interfaccia. Mostra lo stato e avvisa quando si preme qualcosa; non decide nulla.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local build = require(ReplicatedStorage.Shared.ModelBuilder)

local WHITE = Color3.new(1, 1, 1)
local DARK = Color3.fromHex("23253A")
local GREEN = Color3.fromHex("3DDC63")
local GREY = Color3.fromHex("6B6F8A")
local GOLD = Color3.fromHex("FFD23F")
local PURPLE = Color3.fromHex("8B5CF6")

local format = EconomyMath.formatNumber

local Hud = {}

local function make(className: string, properties: { [string]: any }, parent: Instance?): any
	local instance = Instance.new(className :: any) :: any
	for name, value in properties do
		instance[name] = value
	end
	instance.Parent = parent
	return instance
end

local function round(target: GuiObject, radius: number, stroke: number?)
	make("UICorner", { CornerRadius = UDim.new(radius, 0) }, target)
	if stroke then
		make("UIStroke", {
			Thickness = stroke,
			Color = DARK,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, target)
	end
end

local function text(parent: Instance, x: number, y: number, w: number, h: number, maxSize: number): TextLabel
	local label = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		Font = Enum.Font.FredokaOne,
		TextColor3 = WHITE,
		TextScaled = true,
		Text = "",
	}, parent)
	make("UITextSizeConstraint", { MaxTextSize = maxSize, MinTextSize = 8 }, label)
	make("UIStroke", { Thickness = 2, Color = DARK }, label)
	return label
end

local function button(parent: Instance, name: string, position: UDim2, size: UDim2, color: Color3): TextButton
	local instance = make("TextButton", {
		Name = name,
		Text = "",
		Position = position,
		Size = size,
		BackgroundColor3 = color,
	}, parent)
	round(instance, 0.25, 3)
	return instance
end

-- Un modello 3D dentro l'interfaccia. Restituisce la camera e la distanza, per farlo girare.
local function icon(parent: Instance, pieces: { Artifacts.Piece }): (ViewportFrame, () -> ())
	local viewport = make("ViewportFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Ambient = Color3.fromHex("C8C8D8"),
		LightColor = WHITE,
		LightDirection = Vector3.new(-1, -2, -1.5),
	}, parent)
	local model = build(pieces, CFrame.identity, 1)
	model.Parent = viewport
	local camera = make("Camera", { FieldOfView = 30 }, viewport)
	viewport.CurrentCamera = camera
	local frame, size = model:GetBoundingBox()
	local distance = size.Magnitude * 1.75
	local angle = 0.5
	local function turn()
		angle += 0.02
		local from = frame.Position + CFrame.Angles(0, angle, 0):VectorToWorldSpace(Vector3.new(0, 0.35, 1)) * distance
		camera.CFrame = CFrame.lookAt(from, frame.Position)
	end
	turn()
	return viewport, turn
end

local gui = make("ScreenGui", {
	Name = "Hud",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
})

local cashLabel = text(gui, 0.3, 0, 0.4, 0.11, 48)
cashLabel.TextColor3 = GOLD
local incomeLabel = text(gui, 0.3, 0.105, 0.4, 0.055, 24)
local toastLabel = text(gui, 0.2, 0.17, 0.6, 0.075, 30)
local counterLabel = text(gui, 0.1, 0.3, 0.8, 0.17, 80)
local counterEra = text(gui, 0.2, 0.47, 0.6, 0.08, 36)

-- Barra del tempo e pulsante di lancio
local aimPanel: Frame = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
local hintLabel = text(aimPanel, 0.22, 0.565, 0.56, 0.06, 24)
local yearsLabel = text(aimPanel, 0.25, 0.63, 0.5, 0.055, 24)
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
text(throwButton, 0.08, 0.1, 0.84, 0.8, 48).Text = "THROW!"

-- Oggetti da lanciare
local belt: Frame = make("Frame", {
	Name = "Belt",
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.01, 0.02),
	Size = UDim2.fromScale(0.3, 0.6),
}, gui)
make("UIAspectRatioConstraint", { AspectRatio = 2 / 3 }, belt)
make("UIGridLayout", {
	CellSize = UDim2.fromScale(0.46, 0.31),
	CellPadding = UDim2.fromScale(0.06, 0.03),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, belt)

-- Miglioramento e libro delle scoperte
local reachButton = button(gui, "Reach", UDim2.fromScale(0.82, 0.36), UDim2.fromScale(0.17, 0.18), GREEN)
local reachTitle = text(reachButton, 0.06, 0.08, 0.88, 0.45, 26)
reachTitle.Text = "+ REACH"
local reachPrice = text(reachButton, 0.06, 0.54, 0.88, 0.38, 22)
local bookButton = button(gui, "Book", UDim2.fromScale(0.82, 0.57), UDim2.fromScale(0.17, 0.12), PURPLE)
local bookTitle = text(bookButton, 0.06, 0.15, 0.88, 0.7, 24)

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
local cardTag = text(card, 0.38, 0.06, 0.58, 0.24, 28)
local cardName = text(card, 0.38, 0.31, 0.58, 0.34, 34)
local cardIncome = text(card, 0.38, 0.68, 0.58, 0.24, 26)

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

-- Va avanti e indietro lungo la barra, da 0 a 1.
function Hud.fraction(): number
	return 1 - math.abs(1 - (os.clock() / Config.sweepSeconds) % 2)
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
	local hot = Rules.hotEra(os.time())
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
		text(band, 0.03, 0.15, 0.94, 0.7, 20).Text = if era == hot then `LUCKY! {info.name}` else info.name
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
	drawBands(newSave)
	drawSlots(newSave)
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
		price = text(slotButton, 0.05, 0.68, 0.9, 0.3, 18),
		button = slotButton,
	}
	slotButton.Activated:Connect(function()
		if save and save.objects[object.id] then
			selected = object.id
			drawSlots(save)
		elseif Hud.cash() >= object.price then
			selected = object.id
			Net.BuyObject:FireServer(object.id)
		else
			Hud.toast(`You need ${format(object.price)}`)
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

-- Libro delle scoperte: si costruisce quando si apre
local book: Frame?

local function odds(perfect: boolean, hot: boolean): string
	local percents = EconomyMath.oddsPercent(Rules.sizeOutcomes(perfect, hot))
	local list = {}
	for _, size in Config.sizes do
		table.insert(list, string.format("%s %.1f%%", size.id, percents[size.id]))
	end
	return table.concat(list, ", ")
end

local function openBook(current: Rules.Save)
	local panel: Frame = make("Frame", {
		Name = "BookPanel",
		Position = UDim2.fromScale(0.08, 0.03),
		Size = UDim2.fromScale(0.84, 0.94),
		BackgroundColor3 = DARK,
		Active = true,
		ZIndex = 20,
	}, gui)
	round(panel, 0.04, 4)
	text(panel, 0.1, 0.01, 0.8, 0.1, 34).Text =
		`TIME BOOK  {Rules.discoveries(current)}/{#Config.objects * #Config.eras}`
	local close =
		button(panel, "Close", UDim2.fromScale(0.91, 0.015), UDim2.fromScale(0.08, 0.11), Color3.fromHex("E53935"))
	text(close, 0.1, 0.1, 0.8, 0.8, 30).Text = "X"
	close.Activated:Connect(function()
		panel:Destroy()
		book = nil
	end)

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
		text(row, 0.01, 0.1, 0.13, 0.8, 22).Text = if era - 1 < reach then info.name else "???"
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
				icon(cell, Artifacts.finds[key].parts).Size = UDim2.fromScale(1, 0.68)
				local name = text(cell, 0.02, 0.64, 0.96, 0.35, 16)
				name.Text = Artifacts.finds[key].name
				name.TextColor3 = Color3.fromHex(Config.sizes[find.size].color)
			else
				text(cell, 0.05, 0.05, 0.9, 0.6, 40).Text = "?"
				text(cell, 0.05, 0.68, 0.9, 0.28, 16).Text = object.name
			end
		end
	end
	local footer = text(panel, 0.02, 0.77, 0.96, 0.22, 18)
	footer.Text = `Every new find: +{Config.discoveryBonus * 100}% cash. Copies: +{Config.copyBonus * 100}% each.\n`
		.. `Size odds: {odds(false, false)}\nPERFECT: {odds(true, false)}\nLUCKY age of the day: {odds(false, true)}\nLUCKY + PERFECT: {odds(
			true,
			true
		)}`
	book = panel
end

bookButton.Activated:Connect(function()
	if save and not book then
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
	if Hud.aiming then
		local fraction = Hud.fraction()
		marker.Position = UDim2.fromScale(fraction, 0.5)
		yearsLabel.Text = Hud.yearsText(Rules.aim(save.reach, fraction).years)
		hintLabel.Text = hint(save, cash)
	end
end)

gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

return Hud
