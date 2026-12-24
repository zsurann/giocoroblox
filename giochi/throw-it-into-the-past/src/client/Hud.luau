--!strict
-- L'interfaccia. Mostra lo stato e avvisa quando si preme qualcosa; non decide nulla.

local Players = game:GetService("Players")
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
local TimeBar = require(script.Parent.TimeBar)
local Ui = require(script.Parent.Ui)

local make, round, text, title, button, icon = Ui.make, Ui.round, Ui.text, Ui.title, Ui.button, Ui.icon
local DARK, GREEN, GREY, GOLD, PURPLE, WHITE = Ui.DARK, Ui.GREEN, Ui.GREY, Ui.GOLD, Ui.PURPLE, Ui.WHITE
local gui = Ui.gui
local format = EconomyMath.formatNumber
local player = Players.LocalPlayer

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
-- La missione di oggi più vicina alla fine; toccarla le mostra tutte
local missionButton: TextButton = make("TextButton", {
	Name = "Missions",
	Text = "",
	Position = UDim2.fromScale(0.355, 0.1),
	Size = UDim2.fromScale(0.29, 0.075),
	BackgroundColor3 = Ui.PINK,
	Visible = false,
}, main)
round(missionButton, 0.5, 2)
local missionFill: Frame = make("Frame", {
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = GOLD,
	BackgroundTransparency = 0.35,
}, missionButton)
round(missionFill, 0.5)
local missionLabel = text(missionButton, 0.05, 0.13, 0.9, 0.74)
local toastPill = pill(main, 0.25, 0.2, 0.5, 0.09)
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
local luckLabel = title(aimPanel, 0.2, 0.11, 0.6, 0.09)
luckLabel.Name = "Luck"
local tipLabel = text(aimPanel, 0.25, 0.205, 0.5, 0.06)
tipLabel.Text = "Hit the bright center for bigger finds!"
local strikeLabel = title(aimPanel, 0.15, 0.41, 0.7, 0.18)
strikeLabel.ZIndex = 3
local launchLabel = title(aimPanel, 0.2, 0.855, 0.6, 0.13)
launchLabel.TextColor3 = GOLD
local backButton = button(aimPanel, "Back", UDim2.fromScale(0.008, 0.02), UDim2.fromScale(0.09, 0.16), Ui.RED)
make("UIAspectRatioConstraint", {}, backButton)
title(backButton, 0.2, 0.15, 0.6, 0.68).Text = "X"
TimeBar.mount(aimPanel)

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
title(reachButton, 0.06, 0.08, 0.88, 0.34).Text = "+REACH"
local reachPrice = text(reachButton, 0.06, 0.41, 0.88, 0.27)
local reachNext = text(reachButton, 0.06, 0.67, 0.88, 0.2) -- il traguardo vicino: quanto manca all'epoca nuova

-- Lancio d'oro: si accende prima di lanciare
local goldenButton = button(main, "Golden", UDim2.fromScale(0.205, 0.795), UDim2.fromScale(0.125, 0.19), PURPLE)
goldenButton.Visible = false
title(goldenButton, 0.06, 0.08, 0.88, 0.34).Text = "GOLDEN"
local goldenCount = text(goldenButton, 0.06, 0.41, 0.88, 0.27)
local goldenState = text(goldenButton, 0.06, 0.67, 0.88, 0.2)

-- Colonna di sinistra: tasti quadrati con icona, nome e conto
local function side(
	name: string,
	x: number,
	y: number,
	color: Color3,
	emoji: string,
	caption: string
): (TextButton, TextLabel)
	local square = button(main, name, UDim2.fromScale(x, y), UDim2.fromScale(0.105, 0.185), color)
	make("UIAspectRatioConstraint", { AspectRatio = 1 }, square)
	text(square, 0.16, 0.04, 0.68, 0.52).Text = emoji
	text(square, 0.05, 0.53, 0.9, 0.22).Text = caption
	return square, text(square, 0.05, 0.73, 0.9, 0.2)
end
local bookButton, bookCount = side("Book", 0.008, 0.21, Ui.BLUE, "📖", "BOOK")
local rebirthButton, rebirthCount = side("Rebirth", 0.008, 0.41, Ui.PINK, "🌀", "REBIRTH")
local tradeButton, tradeCount = side("TradeButton", 0.008, 0.61, PURPLE, "🤝", "TRADE")
tradeCount.Text = "friends"
local codesButton, codesCount = side("Codes", 0.122, 0.21, GREEN, "🎁", "CODES")
codesCount.Text = "free"
-- Classifica globale: il tasto la mostra o la nasconde e dice sempre a che posto sono.
-- Il riquadro non prende i tocchi: sotto ci si muove e si gira la camera come sempre.
local topButton, topPlace = side("Top", 0.122, 0.41, GOLD, "🏆", "TOP")
topButton.Visible = false
local board: Frame = make("Frame", {
	Name = "Board",
	Position = UDim2.fromScale(0.236, 0.3),
	Size = UDim2.fromScale(0.23, 0.37),
	BackgroundColor3 = DARK,
	BackgroundTransparency = 0.25,
	Visible = false,
}, main)
round(board, 0.08, 3)
local boardTitle = title(board, 0.04, 0.02, 0.92, 0.17)
boardTitle.Text, boardTitle.TextColor3 = "WORLD TOP", GOLD
type BoardRow = { frame: Frame, place: TextLabel, name: TextLabel, score: TextLabel }
local boardRows: { BoardRow } = {}
for index = 1, Config.board.rows + 1 do -- l'ultima riga sono io
	local mine = index > Config.board.rows
	local frame: Frame = make("Frame", {
		Position = UDim2.fromScale(0.03, if mine then 0.84 else 0.2 + (index - 1) * 0.125),
		Size = UDim2.fromScale(0.94, if mine then 0.14 else 0.12),
		BackgroundColor3 = if mine then PURPLE else GOLD,
		BackgroundTransparency = if mine then 0 else 1,
	}, board)
	round(frame, 0.3)
	boardRows[index] = {
		frame = frame,
		place = text(frame, 0.01, 0.06, 0.17, 0.88),
		name = left(text(frame, 0.19, 0.06, 0.47, 0.88)),
		score = text(frame, 0.67, 0.06, 0.32, 0.88),
	}
end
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
		Position = UDim2.fromScale(0.5 + (era - (#Config.eras + 1) / 2) * 0.05, 0.3),
		Size = UDim2.fromScale(0.05, 0.05),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
	}, travel)
	round(dot, 0.5, 2.5)
	dots[era] = dot
end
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
Hud.golden = false -- il prossimo lancio è d'oro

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
	if current.golden >= 1 and not Hud.golden and Rules.discoveries(current) == 2 then
		return `Tap GOLDEN: your next throw gets x{Config.goldenLuck} luck!`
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
				local last = Rules.eraFinds(current, era) % Config.set.every == Config.set.every - 1
				local prize = if last then ` = x{Config.set.bonus} cash for that age!` else ""
				return `Not found yet: {object.name} + {Config.eras[era].name}{prize}`
			end
		end
	end
	return "Stop on the white zone of an age for bigger finds!"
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

local function drawGolden(current: Rules.Save)
	Hud.golden = Hud.golden and current.golden >= 1
	goldenButton.Visible = current.golden >= 1 and Rules.discoveries(current) >= 1
	goldenButton.BackgroundColor3 = if Hud.golden then GOLD else PURPLE
	goldenCount.Text = `⭐ x{current.golden}`
	goldenState.Text = if Hud.golden then "ON!" else `luck x{Config.goldenLuck}`
	throwButton.BackgroundColor3 = if Hud.golden then Ui.PINK else GOLD
end

function Hud.toggleGolden()
	if save and save.golden >= 1 and goldenButton.Visible and main.Visible and not Ui.isPanelOpen() then
		Hud.golden = not Hud.golden
		drawGolden(save)
		if Hud.golden then
			Sound.play("sparkle", 1.2)
			Overlay.flash(GOLD, 0.3, 0.35)
			Ui.pop(throwButton, 0.8)
		end
	end
end
goldenButton.Activated:Connect(Hud.toggleGolden)

local ranks: { Rules.Rank } = {}
local boardShown: boolean? -- la prima volta lo dice il salvataggio, poi decide il tasto
local announced: number? -- l'ultimo posto annunciato

local function drawRow(row: BoardRow, place: string, name: string, score: number)
	local rebirths, found = Rules.parseScore(score)
	local cut = utf8.offset(name, 13) -- i nomi lunghi si accorciano: rimpiccioliti non si leggono sul telefono
	if cut and cut <= #name then
		name = `{string.sub(name, 1, cut - 1)}…`
	end
	row.place.Text, row.name.Text, row.score.Text = place, name, `🌀{rebirths} 🏺{found}`
end

local function drawBoard(current: Rules.Save): number?
	local me = { userId = player.UserId, score = Rules.score(current), name = player.DisplayName }
	local list, place = Rules.ranking(ranks, me)
	topButton.Visible = Rules.discoveries(current) >= 1 or current.rebirths >= 1
	board.Visible = topButton.Visible and boardShown == true
	topPlace.Text = if place then `#{place}` else `{Config.board.size}+`
	for index = 1, Config.board.rows do
		local rank, row = list[index], boardRows[index]
		row.frame.Visible = rank ~= nil
		if rank then
			drawRow(row, ({ "🥇", "🥈", "🥉" })[index] or tostring(index), rank.name, rank.score)
			row.frame.BackgroundTransparency = if index == place then 0.55 else 1
		end
	end
	drawRow(boardRows[Config.board.rows + 1], topPlace.Text, "YOU", me.score)
	return place
end

Net.Board.OnClientEvent:Connect(function(newRanks: { Rules.Rank })
	ranks = newRanks
	if not save then
		return
	end
	local place = drawBoard(save)
	if place and announced and place < announced then
		Hud.toast(`You are now #{place} in the world!`)
		Sound.play("jackpot", 1.3)
		Ui.pop(topButton, 1.4)
	end
	announced = place or announced
end)

topButton.Activated:Connect(function()
	if save then
		boardShown = not boardShown
		Net.Board:FireServer(boardShown)
		drawBoard(save)
		Sound.play("click")
		if boardShown then
			Ui.pop(board, 0.6)
			for index, row in boardRows do
				row.frame.Rotation = if index % 2 == 0 then 4 else -4
				Ui.tween(row.frame, 0.3 + index * 0.06, Enum.EasingStyle.Back, { Rotation = 0 })
			end
		end
	end
end)

local function drawMissions(current: Rules.Save)
	missionButton.Visible = Rules.discoveries(current) >= 1
	local nearest: Config.Mission?
	local best = -1
	for _, mission in Rules.missions(current.daily.day) do
		local done = (current.daily.counts[mission.id] or 0) / mission.goal
		if done < 1 and done > best then
			nearest, best = mission, done
		end
	end
	missionFill.Size = UDim2.fromScale(if nearest then best else 1, 1)
	missionFill.Visible = best ~= 0
	missionLabel.Text = if nearest
		then `🎯 {nearest.text}  {current.daily.counts[nearest.id] or 0}/{nearest.goal}`
		else "🎯 All missions done today!"
end

function Hud.setState(newSave: Rules.Save, newFriends: number)
	local old = save
	save, friends, receivedAt = newSave, newFriends, os.clock()
	Effects.multiplier = Rules.multiplier(newSave, newFriends)
	if not newSave.objects[selected] then -- dopo una rinascita
		selected = "seed"
	end
	drawSlots(newSave)
	drawGolden(newSave)
	drawMissions(newSave)
	if boardShown == nil then
		boardShown = newSave.board
	end
	drawBoard(newSave)
	for era in Config.eras do
		Effects.setBonus[era] = Rules.setBonus(Rules.eraFinds(newSave, era))
	end
	local toNext = Rules.toNextAge(newSave.reach)
	reachNext.Text = if toNext then `{toNext} to a new age` else ""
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
		Ui.pop(reachButton, 1.3)
	elseif newSave.objects[selected] and not old.objects[selected] then
		Sound.play("found")
		Effects.celebrate(GOLD)
	end
	if newSave.golden > old.golden then
		Ui.pop(goldenButton, 1.4)
	end
	for era, info in Config.eras do
		local bonus = Rules.setBonus(Rules.eraFinds(newSave, era))
		if bonus > Rules.setBonus(Rules.eraFinds(old, era)) then
			Hud.toast(`{info.name}: {Rules.eraFinds(newSave, era)} finds! Its cash is now x{bonus}`)
			Sound.play("jackpot", 1.2)
			Effects.celebrate(Color3.fromHex(info.color))
		end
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

missionButton.Activated:Connect(function()
	if not save then
		return
	end
	local current = save
	local panel = Ui.panel("MissionsPanel", "TODAY")
	for index, mission in Rules.missions(current.daily.day) do
		local count = current.daily.counts[mission.id] or 0
		local row = make("Frame", {
			Position = UDim2.fromScale(0.04, 0.16 + (index - 1) * 0.185),
			Size = UDim2.fromScale(0.92, 0.165),
			BackgroundColor3 = DARK,
			BackgroundTransparency = 0.35,
		}, panel)
		round(row, 0.25, 2.5)
		local fill = make("Frame", {
			Size = UDim2.fromScale(count / mission.goal, 1),
			BackgroundColor3 = if count >= mission.goal then GREEN else Ui.PINK,
			BackgroundTransparency = 0.3,
			Visible = count > 0,
		}, row)
		round(fill, 0.25)
		left(text(row, 0.03, 0.2, 0.56, 0.6)).Text = `{mission.text}  {count}/{mission.goal}`
		local prize = text(row, 0.62, 0.2, 0.35, 0.6)
		prize.Text = if count >= mission.goal then "DONE!" else `+{Config.daily.reward} golden throws`
		prize.TextColor3 = GOLD
	end
	local remaining = 86400 - workspace:GetServerTimeNow() % 86400
	text(panel, 0.04, 0.72, 0.92, 0.1).Text =
		`GOLDEN THROW: luck x{Config.goldenLuck}. You get {Config.daily.gift} every day you play`
	text(panel, 0.04, 0.84, 0.92, 0.09).Text = `New missions and gift in {remaining // 3600}h {remaining % 3600 // 60}m`
end)

-- Codici regalo: si scrive, il server risponde
local answer: ((boolean, string) -> ())?
Net.Code.OnClientEvent:Connect(function(won: boolean, message: string)
	if answer then
		answer(won, message)
	end
end)
codesButton.Activated:Connect(function()
	local panel = Ui.panel("CodesPanel", "CODES")
	local field: TextBox = make("TextBox", { -- in alto: sul telefono la tastiera copre la metà di sotto
		Name = "CodeBox",
		Position = UDim2.fromScale(0.08, 0.18),
		Size = UDim2.fromScale(0.84, 0.2),
		BackgroundColor3 = WHITE,
		Font = Enum.Font.FredokaOne,
		TextScaled = true,
		TextColor3 = DARK,
		PlaceholderText = "Type a code here",
		PlaceholderColor3 = GREY,
		Text = "",
		ClearTextOnFocus = false,
	}, panel)
	round(field, 0.25, 4)
	make("UIPadding", {
		PaddingTop = UDim.new(0.18, 0),
		PaddingBottom = UDim.new(0.18, 0),
		PaddingLeft = UDim.new(0.04, 0),
		PaddingRight = UDim.new(0.04, 0),
	}, field)
	field:GetPropertyChangedSignal("Text"):Connect(function()
		field.Text = string.upper(string.sub(field.Text, 1, Config.codes.maxLength))
	end)
	local redeem = button(panel, "Redeem", UDim2.fromScale(0.29, 0.43), UDim2.fromScale(0.42, 0.2), GREEN)
	title(redeem, 0.06, 0.16, 0.88, 0.66).Text = "REDEEM"
	local result = title(panel, 0.05, 0.67, 0.9, 0.13)
	result.Name = "Result"
	text(panel, 0.05, 0.85, 0.9, 0.08).Text = "Every code works once. New codes come with updates!"
	local function send()
		if field.Text ~= "" then
			Net.Code:FireServer(field.Text)
		end
	end
	redeem.Activated:Connect(send)
	field.FocusLost:Connect(function(enter)
		if enter then
			send()
		end
	end)
	answer = function(won, message)
		result.Text = message
		result.TextColor3 = if won then GOLD else WHITE
		Ui.pop(result, if won then 0.2 else 0.7, 0.5)
		if won then
			field.Text = ""
			Sound.play("jackpot")
			Sound.buzz("hit")
			Overlay.flash(GOLD, 0.5, 0.35)
			Effects.celebrate(GOLD)
		else
			Sound.play("nope")
			redeem.Rotation = 5
			Ui.tween(redeem, 0.5, Enum.EasingStyle.Elastic, { Rotation = 0 })
		end
	end
	panel.Destroying:Once(function()
		answer = nil
	end)
end)

-- Libro delle scoperte: si costruisce quando si apre
local function odds(outcomes: { EconomyMath.WeightedOutcome }): string
	local percents = EconomyMath.oddsPercent(outcomes)
	local list = {}
	for _, outcome in outcomes do
		local percent = percents[outcome.id]
		table.insert(list, string.format(if percent < 1 then "%s %.3f%%" else "%s %.1f%%", outcome.id, percent))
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
		text(row, 0.01, 0.08, 0.13, 0.5).Text = if era - 1 < reach then info.name else "???"
		local count = Rules.eraFinds(current, era)
		text(row, 0.01, 0.6, 0.13, 0.3).Text = `{count}/{#Config.objects}  x{Rules.setBonus(count)}`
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
				Ui.find(cell, key, find.size, find.mark, 0.66)
			else
				text(cell, 0.05, 0.05, 0.9, 0.6).Text = "?"
				text(cell, 0.05, 0.68, 0.9, 0.28).Text = object.name
			end
		end
	end
	text(panel, 0.02, 0.915, 0.96, 0.065).Text =
		`{Config.set.every} finds of one age: its cash x{Config.set.bonus}. New find: +{Config.discoveryBonus * 100}% cash. Copy: +{Config.copyBonus * 100}%. Scroll for the odds`
	local footer = text(list, 0, 0, 0.98, 1.1) -- dentro la lista: anche sul telefono si legge
	footer.LayoutOrder = #Config.eras + 1
	local lines = {
		"The rarer a find is, the more LUCK helps. LUCK multiplies these together:",
		`PERFECT x2, then x3, x4... up to x{1 + Config.maxStreak} when you hit it in a row`,
		`🍀 lucky age of the day x{Config.hotEraLuck}, golden throw x{Config.goldenLuck}, TIME STORM x{Config.events[1].luck}`,
	}
	for _, luck in
		{ 1, 2, 6, 60, (1 + Config.maxStreak) * Config.hotEraLuck * Config.goldenLuck * Config.events[1].luck }
	do
		table.insert(lines, `LUCK x{luck}: {odds(Rules.sizeOutcomes(luck))}`)
		table.insert(lines, odds(Rules.markOutcomes(luck)))
	end
	table.insert(lines, `"1 in N" on a find is how rare it is at LUCK x1`)
	footer.Text = table.concat(lines, "\n")
end

bookButton.Activated:Connect(function()
	if save then
		openBook(save)
	end
end)

-- "home" la schermata normale, "aim" solo la mira, "show" solo lo spettacolo.
function Hud.setMode(mode: "home" | "aim" | "show")
	Hud.aiming = mode == "aim"
	main.Visible, aimPanel.Visible = mode == "home", mode == "aim"
	travel.Visible, card.Visible = false, false
	if mode == "home" then
		Ui.pop(throwButton, 0.7)
	elseif mode == "aim" and save then
		TimeBar.open(save, selected)
		strikeLabel.Visible = false
		launchLabel.Visible, backButton.Visible = true, true
		tipLabel.Visible = Rules.discoveries(save) < 4 -- dopo i primi lanci si sa già
		Ui.pop(yearsLabel, 0.4)
		Ui.pop(launchLabel, 0.4, 0.6)
	end
end

-- Il tocco del lancio: la mira si ferma dov'è e mostra il verdetto, finché non parte il volo.
function Hud.strike(pressedAt: number): boolean
	local level = if save then save.reach else 0
	local aim = Rules.aim(level, Rules.cursor(pressedAt, level))
	Hud.aiming = false
	TimeBar.strike(aim.perfect)
	launchLabel.Visible, backButton.Visible, tipLabel.Visible = false, false, false
	yearsLabel.Text = Hud.yearsText(aim.years)
	Ui.pop(yearsLabel, 1.5, 0.35)
	local streak = if save then select(2, Rules.throwLuck(save, aim, pressedAt, false)) else 0
	strikeLabel.Text = if streak > 1
		then `PERFECT x{streak}!`
		elseif aim.perfect then "PERFECT!"
		else `{Config.eras[aim.era].name}!`
	strikeLabel.TextColor3 = if aim.perfect then GOLD else Color3.fromHex(Config.eras[aim.era].color):Lerp(WHITE, 0.4)
	strikeLabel.Rotation = -5
	strikeLabel.Visible = true
	Ui.pop(strikeLabel, 2.6, 0.3)
	return aim.perfect
end

function Hud.travel(era: number, years: number, isNew: boolean)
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
	local rare = Rules.title(throw.size, throw.mark)
	local color = Color3.fromHex(Rules.color(throw.size, throw.mark))
	cardTagText.Text = if throw.isNew then "NEW DISCOVERY!" elseif throw.full then "RARE!" else `COPY x{throw.copies}`
	cardTag.BackgroundColor3 = if throw.isNew then Ui.PINK elseif throw.full then color:Lerp(DARK, 0.25) else Ui.BLUE
	cardName.Text = Artifacts.finds[Rules.key(throw.object, era.id)].name
	cardName.TextColor3 = color:Lerp(WHITE, 0.25)
	cardSize.Text = if rare == "" then era.name else `{rare}!  1 in {format(math.round(throw.rarity))}`
	cardSize.TextColor3 = color
	-- `save` è ancora quello di prima del lancio: se taglia o segno migliorano, il reperto rende di più
	local old = save and save.finds[Rules.key(throw.object, era.id)]
	local gain = if old
		then math.max(Config.sizes[throw.size].income / Config.sizes[old.size].income, 1) * math.max(
			Config.marks[throw.mark].income / Config.marks[old.mark].income,
			1
		)
		else 1
	cardIncome.Text = if throw.isNew
		then `+{Config.discoveryBonus * 100}% cash forever`
		elseif gain > 1 then `UPGRADE! This find now earns x{format(gain)}`
		else `+{Config.copyBonus * 100}% for this find`
	card.Visible = true
	Ui.pop(cardTag, 0.2)
	Ui.pop(cardName, 2, 0.35)
	Ui.pop(cardSize, 0.2, 0.6)
	Ui.pop(cardIncome, 0.2, 0.8)
end

local function drawAim(current: Rules.Save, time: number)
	local now = workspace:GetServerTimeNow()
	local fraction = Rules.cursor(now, current.reach)
	local aim = Rules.aim(current.reach, fraction)
	Aim.show(aim.era, aim.perfect)
	TimeBar.aim(fraction, aim, now, current.reach)
	yearsLabel.Text = Hud.yearsText(aim.years)
	local luck, streak = Rules.throwLuck(current, aim, now, Hud.golden)
	luckLabel.Text =
		`{if Hud.golden then "⭐ " else ""}LUCK x{luck}{if streak > 1 then `  🔥{streak} IN A ROW` else ""}`
	luckLabel.TextColor3 = if luck >= 20 then Ui.PINK elseif luck > 1 then GOLD else WHITE
	yearsLabel.TextColor3 = if aim.perfect then GOLD else Color3.fromHex(Config.eras[aim.era].color):Lerp(WHITE, 0.3)
	launchLabel.Rotation = math.sin(time * 5) * 1.5
end

RunService.RenderStepped:Connect(function()
	local time = os.clock()
	if save and Hud.aiming then
		drawAim(save, time)
	elseif aimPanel.Visible then
		TimeBar.settle()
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
