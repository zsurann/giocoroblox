--!strict
-- L'interfaccia. Mostra lo stato e avvisa quando si preme qualcosa; non decide nulla.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Aim = require(script.Parent.Aim)
local Boards = require(script.Parent.Boards)
local Book = require(script.Parent.Book)
local Brake = require(script.Parent.Brake)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Parent.Effects)
local Flair = require(script.Parent.Flair)
local Goal = require(script.Parent.Goal)
local Lift = require(script.Parent.Lift)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Net = require(ReplicatedStorage.Shared.Net)
local News = require(script.Parent.News)
local Overlay = require(script.Parent.Overlay)
local PowerBar = require(script.Parent.PowerBar)
local Profile = require(script.Parent.Profile)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Tree = require(script.Parent.Tree)
local Ui = require(script.Parent.Ui)
local Visitors = require(script.Parent.Visitors)
local Workshop = require(script.Parent.Workshop)

local make, round, text, title, button, icon = Ui.make, Ui.round, Ui.text, Ui.title, Ui.button, Ui.icon
local DARK, GREEN, GREY, GOLD, PURPLE, WHITE = Ui.DARK, Ui.GREEN, Ui.GREY, Ui.GOLD, Ui.PURPLE, Ui.WHITE
local gui = Ui.gui
local format = EconomyMath.formatNumber
local player = Players.LocalPlayer

local Hud = {}

Hud.onThrow = nil :: (() -> ())?
Hud.onBack = nil :: (() -> ())?
Hud.onTrain = nil :: (() -> ())? -- alla Clessidra
Hud.onMoment = nil :: ((name: string, text: string) -> ())? -- una scena da film: "rebirth" o "future"
Hud.aiming = false
Hud.golden = false -- il prossimo lancio è d'oro
Hud.forward = false -- si lancia dal Portale del Futuro
Hud.brake = nil :: number? -- l'epoca da non superare
Hud.auto = false -- si lancia da solo: il ritmo lo dà init.client

local mode = "home"

-- La schermata normale: sparisce quando si mira e durante lo spettacolo. Ogni gruppo entra ed esce dal suo bordo.
local main: Frame = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
Ui.screen(main)
type Group = { frame: Frame, home: UDim2, away: UDim2 }
local groups: { Group } = {}
local function group(name: string, anchor: Vector2, home: UDim2, size: UDim2, away: UDim2, aspect: number?): Frame
	local frame: Frame = make("Frame", {
		Name = name,
		BackgroundTransparency = 1,
		AnchorPoint = anchor,
		Position = home,
		Size = size,
	}, main)
	if aspect then
		make("UIAspectRatioConstraint", { AspectRatio = aspect }, frame)
	end
	table.insert(groups, { frame = frame, home = home, away = home + away })
	return frame
end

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

-- In alto al centro l'evento: come si chiama e quanto manca
local top = group(
	"Event",
	Vector2.new(0.5, 0),
	UDim2.fromScale(0.5, 0.01),
	UDim2.fromScale(0.42, 0.155),
	UDim2.fromScale(0, -0.4)
)
local eventGlow = make("Frame", {
	Position = UDim2.fromScale(-0.1, -0.05),
	Size = UDim2.fromScale(1.2, 1.1),
	BackgroundColor3 = Ui.DARK,
	ZIndex = 0,
}, top)
make("UIGradient", { -- pieno al centro, sfuma ai lati
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, eventGlow)
local eventLabel = title(top, 0, 0, 1, 0.56)
local eventPill = pill(top, 0.36, 0.56, 0.28, 0.42)
local eventClock = text(eventPill, 0.08, 0.08, 0.84, 0.84)
local toastPill = pill(gui, 0.25, 0.46, 0.5, 0.09)
toastPill.Name = "Toast"
toastPill.Visible = false
toastPill.ZIndex = 9
local toastLabel = text(toastPill, 0.04, 0.12, 0.92, 0.76)
toastLabel.TextColor3 = GOLD
local toastSweep = Ui.sweep(toastPill, 0.4)

-- La mira, solo dopo THROW: la colonna della potenza a destra, le scritte a sinistra, e un tocco ovunque per lanciare
local aimPanel: Frame =
	make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, gui)
Ui.screen(aimPanel)
local launchArea: TextButton = make("TextButton", {
	Name = "Launch",
	Text = "",
	AutoButtonColor = false,
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(-0.5, -0.5), -- anche i bordi fuori dall'area sicura
	Size = UDim2.fromScale(2, 2),
	Selectable = false, -- con il controller si lancia con R2 o A, senza sceglierla
	ZIndex = 0,
}, aimPanel)
local powerLabel = title(aimPanel, 0.11, 0.01, 0.39, 0.13)
powerLabel.Name = "Power"
local luckLabel = title(aimPanel, 0.11, 0.14, 0.39, 0.09)
luckLabel.Name = "Luck"
local tipLabel = text(aimPanel, 0.11, 0.235, 0.39, 0.065)
tipLabel.Text = "Stop near the top for bigger finds!"
local strikeLabel = title(aimPanel, 0.06, 0.4, 0.6, 0.2)
strikeLabel.ZIndex = 3
local launchLabel = title(aimPanel, 0.12, 0.875, 0.56, 0.12)
launchLabel.TextColor3 = GOLD
local backButton = button(aimPanel, "Back", UDim2.fromScale(0.008, 0.02), UDim2.fromScale(0.09, 0.16), Ui.RED)
make("UIAspectRatioConstraint", {}, backButton)
title(backButton, 0.2, 0.15, 0.6, 0.68).Text = "X"
PowerBar.mount(aimPanel)

-- In basso al centro il lancio: la Clessidra, THROW con l'oggetto scelto che sporge, AUTO, lancio d'oro.
-- Tutte le misure sono in proporzione al gruppo: uguale su telefono, tablet e PC.
local dock = group(
	"Dock",
	Vector2.new(0.5, 1),
	UDim2.fromScale(0.5, 0.985),
	UDim2.fromScale(0.64, 0.21),
	UDim2.fromScale(0, 0.5),
	7.3
)
local throwButton = button(dock, "Throw", UDim2.fromScale(0.215, 0), UDim2.fromScale(0.485, 1), GOLD)
local throwSweep = Ui.sweep(throwButton, 0.2)
local throwText = title(throwButton, 0.32, 0.12, 0.64, 0.7)
throwText.Text = "THROW!"
throwText.ZIndex = 3
local throwIcon: Frame = make("Frame", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.13, 0.4),
	Size = UDim2.fromScale(1.7, 1.7),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	ZIndex = 4,
}, throwButton)
Ui.keycap(throwButton, 0.95, 0.9, 0.4, Enum.KeyCode.ButtonR2, "E")

-- Un tasto quadrato: sfumatura, icona che sporge in alto, nome sul bordo in basso.
type Square = { button: TextButton, icon: Frame, caption: TextLabel }
local function square(
	parent: Instance,
	name: string,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3,
	picture: string,
	emoji: string,
	caption: string
): Square
	local instance = button(parent, name, UDim2.fromScale(x, y), UDim2.fromScale(w, h), color)
	local holder = Ui.sticker(instance, picture, emoji, 0.5, 0.34, 1.02)
	local label = title(instance, -0.03, 0.63, 1.06, 0.33)
	label.Text = caption
	label.ZIndex = 4
	return { button = instance, icon = holder, caption = label }
end
local train = square(dock, "Train", 0, 0, 0.133, 0.97, GREEN, "hourglass", "⏳", "TRAIN")
local auto = square(dock, "Auto", 0.722, 0, 0.133, 0.97, Ui.RED, "icon_auto", "🔄", "AUTO")
local golden = square(dock, "Golden", 0.867, 0, 0.133, 0.97, PURPLE, "icon_golden", "⭐", "GOLDEN")
-- Da che parte si lancia: compare quando il Portale del Futuro si può aprire, e THROW gli fa posto
local way = square(dock, "Way", 0.147, 0, 0.133, 0.97, Ui.TEAL, "icon_way", "⏪", "PAST")
way.button.Visible = false
golden.button.Visible = false
auto.button.Visible = false
local setGoldenCount, setTrainBadge = Ui.badge(golden.button), Ui.badge(train.button)
-- Durante la mira e lo spettacolo AUTO resta a destra, sotto la fortuna del viaggio, per spegnerlo quando si vuole
local autoStop: TextButton = button(gui, "AutoStop", UDim2.fromScale(0.902, 0.23), UDim2.fromScale(0.09, 0.16), Ui.RED)
make("UIAspectRatioConstraint", {}, autoStop)
autoStop.Visible = false
autoStop.ZIndex = 12
local autoStopIcon = Ui.sticker(autoStop, "icon_auto", "🔄", 0.5, 0.36, 0.95)
local autoStopText = title(autoStop, -0.03, 0.63, 1.06, 0.33)
autoStopText.Text, autoStopText.ZIndex = "STOP", 4

-- La guida: cosa fare adesso, grande, con una freccia che rimbalza verso il tasto giusto
local hintLabel = title(dock, -0.12, -0.92, 1.24, 0.42)
local arrow = title(main, 0, 0, 0.08, 0.11)
arrow.Text = "▼"
arrow.AnchorPoint = Vector2.new(0.5, 0.5)
arrow.ZIndex = 8

local function showKeys()
	local input = UserInputService.PreferredInput
	launchLabel.Text = if input == Enum.PreferredInput.KeyboardAndMouse
		then "CLICK OR PRESS E!"
		elseif Ui.pad() then "PRESS TO THROW!"
		else "TAP TO THROW!"
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(showKeys)
showKeys()
Ui.keycap(launchLabel, 0.04, 0.5, 1, Enum.KeyCode.ButtonR2)
Ui.keycap(backButton, 1, 0.98, 0.5, Enum.KeyCode.ButtonB)
Ui.keycap(autoStop, 0.02, 0.98, 0.5, Enum.KeyCode.ButtonB)
Ui.keycap(auto.button, 0.04, 0.04, 0.42, Enum.KeyCode.ButtonL2)
Ui.keycap(golden.button, 0.04, 0.04, 0.42, Enum.KeyCode.ButtonY, "G")
Ui.keycap(train.button, 0.04, 0.04, 0.42, Enum.KeyCode.DPadDown, "R")
Ui.keycap(way.button, 0.04, 0.04, 0.42, Enum.KeyCode.ButtonL3, "T")

-- Oggetti da lanciare: a destra, sopra il tasto di salto dei telefoni. Due colonne che scorrono, otto oggetti in vista
-- e un pezzetto della fila dopo: si capisce che sotto ce n'è ancora.
local belt = group(
	"Belt",
	Vector2.new(1, 0),
	UDim2.fromScale(0.99, 0.02),
	UDim2.fromScale(0.2, 0.62),
	UDim2.fromScale(0.3, 0),
	0.54
)
local BELT_ROWS, SEEN_ROWS = math.ceil(#Config.objects / 2), 4.25
local shelf = Ui.shelf(belt, UDim2.fromScale(-0.04, 0), UDim2.fromScale(1.08, 1), BELT_ROWS / SEEN_ROWS)
local function showRow(row: number) -- porta in vista una fila
	local height = shelf.AbsoluteWindowSize.Y / SEEN_ROWS
	local top = shelf.CanvasPosition.Y / math.max(height, 1)
	if row < top or row + 1 > top + SEEN_ROWS then
		local goal = math.clamp(row - 1.5, 0, BELT_ROWS - SEEN_ROWS) * height
		Ui.tween(shelf, 0.35, Enum.EasingStyle.Quad, { CanvasPosition = Vector2.new(0, goal) })
	end
end

-- A sinistra le finestre
local column = group(
	"Column",
	Vector2.zero,
	UDim2.fromScale(0.01, 0.025),
	UDim2.fromScale(0.19, 0.57),
	UDim2.fromScale(-0.3, 0),
	0.53
)
local function side(place: number, name: string, color: Color3, picture: string, emoji: string, caption: string): Square
	local x, y = (place - 1) % 2 * 0.525, (place - 1) // 2 * 0.257
	local made = square(column, name, x, y, 0.475, 0.234, color, picture, emoji, caption)
	made.button.ZIndex = 10 - place -- bollini e barra sporgono sul tasto dopo
	return made
end
local book = side(1, "Book", Ui.BLUE, "icon_book", "📖", "BOOK")
local trade = side(2, "TradeButton", PURPLE, "icon_trade", "🤝", "TRADE")
local settings = side(3, "Settings", Ui.TEAL, "icon_settings", "⚙️", "SETTINGS")
local rebirth = side(4, "Rebirth", Ui.PINK, "icon_rebirth", "🌀", "REBIRTH")
-- Missioni e classifica compaiono dopo il primo lancio: stanno in fondo, così non resta un buco
local missions = side(5, "Missions", Ui.ORANGE, "icon_missions", "🎯", "QUESTS")
-- Classifica globale: il tasto la mostra o la nasconde e dice sempre a che posto sono.
-- Il riquadro non prende i tocchi: sotto ci si muove e si gira la camera come sempre.
local ranking = side(6, "Top", Ui.TEAL, "icon_top", "🏆", "TOP")
local floors = side(7, "Floors", Color3.fromHex("5B6CFF"), "icon_lift", "🛗", "FLOORS")
local workshop = side(8, "Workshop", Color3.fromHex("C2621A"), "icon_forge", "⚒️", "FORGE")
for _, later in { missions, ranking, floors, workshop } do
	later.button.Visible = false
end
Hud.tradeButton = trade.button
local setBookBadge, setMissionBadge, setRebirthBadge, setForgeBadge =
	Ui.badge(book.button), Ui.badge(missions.button), Ui.badge(rebirth.button), Ui.badge(workshop.button)
local setRebirthBar = Ui.bar(rebirth.button, 0.08, 0.95, 0.84, 0.12, GREEN)

-- Sotto l'evento il traguardo: fin dove arriva un PERFECT, e accanto il freno
local goalSpot = group(
	"Goal",
	Vector2.new(0.5, 0),
	UDim2.fromScale(0.48, 0.18),
	UDim2.fromScale(0.4, 0.13),
	UDim2.fromScale(0, -0.5),
	5.6
)
local goal = Goal.card(goalSpot, 0.77)
local brakeButton = button(goalSpot, "Brake", UDim2.fromScale(1.02, -0.05), UDim2.fromScale(0.2, 1.1), Ui.SLATE, 0.3)
local brakeTitle = title(brakeButton, 0.06, 0.1, 0.88, 0.36)
brakeTitle.Text = "BRAKE"
local brakeName = text(brakeButton, 0.05, 0.5, 0.9, 0.36)
goalSpot.Visible, brakeButton.Visible = false, false

-- Più sotto il visitatore del proprio museo: chi è, cosa vorrebbe, quanto resta
local guest = group(
	"Guest",
	Vector2.new(0.5, 0),
	UDim2.fromScale(0.5, 0.33),
	UDim2.fromScale(0.4, 0.115),
	UDim2.fromScale(0, -0.5),
	5.6
)
local guestCard: Frame = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.NIGHT }, guest)
round(guestCard, 0.35, 3)
Ui.ramp(guestCard)
local guestFace: Frame = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.09, 0.5),
	Size = UDim2.fromScale(1.15, 1.15),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundColor3 = Ui.ORANGE,
}, guestCard)
round(guestFace, 0.5, 3)
local guestWish = left(text(guestCard, 0.2, 0.08, 0.77, 0.44))
local guestPrize = left(text(guestCard, 0.2, 0.54, 0.52, 0.36))
guestPrize.TextColor3 = GOLD
local guestClock = text(guestCard, 0.74, 0.54, 0.23, 0.36)
guest.Visible = false

-- In basso a sinistra i conti: solo scritte, il pollice ci passa sopra per muoversi
local stats = group(
	"Stats",
	Vector2.new(0, 1),
	UDim2.fromScale(0.01, 0.985),
	UDim2.fromScale(0.19, 0.36),
	UDim2.fromScale(-0.4, 0),
	1.42
)
local function stat(y: number, h: number, picture: string, emoji: string, color: Color3): TextLabel
	local row = make("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0, y),
		Size = UDim2.fromScale(1, h),
	}, stats)
	local holder = Ui.sticker(row, picture, emoji, 0, 0.5, 1.15)
	holder.AnchorPoint = Vector2.new(0, 0.5)
	local label = left(text(row, 0.2, 0.04, 0.95, 0.92))
	label.TextColor3 = color
	return label
end
local cashLabel = stat(0, 0.27, "icon_cash", "💵", GOLD)
local incomeLabel = left(text(stats, 0.2, 0.27, 0.95, 0.17))
incomeLabel.TextColor3 = Ui.LIME
local forceLabel = stat(0.46, 0.17, "icon_reach", "💪", Color3.fromHex("FFB25C"))
local luckStat = stat(0.645, 0.17, "icon_luck", "🍀", Color3.fromHex("8DFF9E"))
local friendsLabel = stat(0.83, 0.17, "icon_friends", "👥", Color3.fromHex("7FD6FF"))
-- Una cifra che cambia salta
local function change(label: TextLabel, words: string)
	if label.Text ~= words then
		local new = label.Text == ""
		label.Text = words
		if not new then
			Ui.pop(label, 1.35, 0.35)
		end
	end
end

local board: Frame = make("Frame", {
	Name = "Board",
	Position = UDim2.fromScale(0.225, 0.22),
	Size = UDim2.fromScale(0.24, 0.37),
	BackgroundColor3 = Ui.NIGHT,
	BackgroundTransparency = 0.12,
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
local save: Rules.Save?
local friends = 0
local receivedAt = 0
local selected = "lotus"
local turnThrow: (() -> ())?
local shownCash = 0 -- la cifra a schermo rincorre quella vera
local seenMissions = 0 -- missioni finite già viste nella finestra
local missionDay = 0
local shownBadges = 0

local order: { string } = {}
local rowOf: { [string]: number } = {} -- la fila di ogni oggetto nella vetrina
for index, object in Config.objects do
	rowOf[object.id], order[index] = (index - 1) // 2, object.id
end

type Slot = { stroke: UIStroke, price: TextLabel, button: TextButton }
local slots: { [string]: Slot } = {}

function Hud.cash(): number
	return if save then save.cash + Rules.income(save, friends) * (os.clock() - receivedAt) else 0
end

function Hud.selected(): string
	return selected
end

-- Gli avvisi compaiono uno alla volta e solo a casa: la mira e lo spettacolo restano puliti.
local toasts: { string } = {}
local toasting = false
local function nextToast()
	if toasting or mode ~= "home" or #toasts == 0 then
		return
	end
	toasting = true
	toastLabel.Text = table.remove(toasts, 1) :: string
	toastPill.Visible = true
	Ui.pop(toastPill, 0.2, 0.4)
	Ui.letters(toastLabel, "unfold")
	toastSweep()
	task.delay(if #toasts > 0 then 2 else 3.5, function()
		toasting, toastPill.Visible = false, false
		nextToast()
	end)
end

function Hud.toast(message: string)
	if toastLabel.Text == message and toasting or table.find(toasts, message) then
		return
	end
	table.insert(toasts, message)
	if #toasts > 4 then
		table.remove(toasts, 1)
	end
	nextToast()
end

-- Soldi che non bastano: suono sordo e tasto che dice di no.
local function refuse(target: GuiObject, price: number)
	Sound.play("nope")
	Hud.toast(`You need ${format(price)}`)
	target.Rotation = 5
	Ui.tween(target, 0.5, Enum.EasingStyle.Elastic, { Rotation = 0 })
end

-- La prossima clessidra o la prossima scia, se bastano i soldi.
local function upgrade(current: Rules.Save, cash: number): string?
	local glass = Config.hourglasses[current.hourglass + 1]
	if glass and cash >= glass.price then
		return `You can buy the {glass.name} HOURGLASS!`
	end
	local trail = Config.styles.trail[Rules.bestTrail(current) + 1]
	return if trail and cash >= (trail.price or math.huge) then `You can buy the {trail.name} TRAIL!` else nil
end
local trainedForce, trainedThrows = 0, 0 -- la forza e i lanci all'ultimo allenamento

-- Il prossimo passo e il tasto che lo fa, se è in vista.
local function hint(current: Rules.Save, cash: number): (string, GuiObject?)
	local found = Rules.discoveries(current)
	if found == 0 then
		return "Press THROW!", throwButton
	end
	if current.golden >= 1 and not Hud.golden and found == 2 then
		return `Press GOLDEN: your next throw gets x{Config.goldenLuck} luck!`, golden.button
	end
	if found >= Rules.rebirthFinds(current.rebirths) then
		return "You can REBIRTH: more cash forever!", rebirth.button
	end
	if workshop.button.Visible and Workshop.canDig(current) then
		return "Your time capsule is ready: dig it up!", workshop.button
	end
	if found == 1 and current.force == 0 then
		return "TRAIN with the hourglass to throw further!", train.button
	end
	local better = upgrade(current, cash)
	if better then
		return better, train.button
	end
	for _, object in Config.objects do
		if not current.objects[object.id] then
			if cash >= object.price then
				return `New object ready: {object.name}!`, slots[object.id].button
			end
			break
		end
	end
	if current.lifetime.throws - trainedThrows >= 4 then
		local goalForce, era, stage = Rules.nextStage(Rules.power(current), Hud.forward)
		if goalForce then
			return `TRAIN to reach {Rules.stageName(era, stage)}!`, train.button
		end
	end
	for era = Hud.brake or Rules.farthest(current, Hud.forward), Rules.before(Hud.forward) + 1, -1 do
		for _, object in Config.objects do
			if current.objects[object.id] and not current.finds[Rules.key(object.id, Config.eras[era].id)] then
				local last = Rules.eraFinds(current, era) % Config.set.every == Config.set.every - 1
				local prize = if last then ` = x{Config.set.bonus} cash!` else ""
				return `Not found yet: {object.name} + {Config.eras[era].name}{prize}`,
					if object.id ~= selected then slots[object.id].button else nil
			end
		end
	end
	return "Stop at the very top for bigger finds!", nil
end

local shownIcon = ""
local function drawSlots(current: Rules.Save)
	for _, object in Config.objects do
		local slot = slots[object.id]
		local owned = current.objects[object.id] == true
		slot.price.Text = if owned then object.name else `${(string.gsub(format(object.price), "%.0", ""))}`
		slot.button.BackgroundColor3 = if object.id == selected then GOLD elseif owned then Ui.BLUE else GREY
		slot.button.SelectionOrder = if object.id == selected then -1 else 0
		slot.stroke.Color = if object.id == selected then WHITE else DARK
		Ui.thickness(slot.stroke, if object.id == selected then 4 else 3)
	end
	if shownIcon ~= selected then -- l'oggetto scelto salta fuori dal tasto THROW
		shownIcon = selected
		local old = throwIcon:FindFirstChildOfClass("ViewportFrame")
		if old then
			old:Destroy()
		end
		local _, turn = icon(throwIcon, selected)
		turnThrow = turn
		Ui.pop(throwIcon, 0.3)
	end
end

local function drawGolden(current: Rules.Save)
	Hud.golden = Hud.golden and current.golden >= 1
	golden.button.Visible = current.golden >= 1 and Rules.discoveries(current) >= 1
	golden.button.BackgroundColor3 = if Hud.golden then Ui.PINK else PURPLE
	golden.caption.Text = if Hud.golden then "ON!" else "GOLDEN"
	setGoldenCount(tostring(current.golden))
	throwButton.BackgroundColor3 = if Hud.golden then Ui.PINK else GOLD
end

function Hud.toggleGolden()
	if save and save.golden >= 1 and golden.button.Visible and mode == "home" and not Ui.isPanelOpen() then
		Hud.golden = not Hud.golden
		drawGolden(save)
		if Hud.golden then
			Sound.play("sparkle", 1.2)
			Overlay.flash(GOLD, 0.3, 0.35)
			Ui.pop(throwButton, 0.8)
		end
	end
end
golden.button.Activated:Connect(Hud.toggleGolden)

-- AUTO: si accende sul tasto; si spegne toccandolo, aprendo una finestra o cominciando uno scambio.
function Hud.setAuto(on: boolean)
	Hud.auto = on
	auto.button.BackgroundColor3 = if on then GREEN else Ui.RED
	auto.caption.Text = if on then "ON!" else "AUTO"
	auto.icon.Rotation = 0
	autoStop.Visible = on and mode ~= "home"
end
function Hud.pressAuto()
	if auto.button.Visible then
		Hud.setAuto(not Hud.auto)
		Ui.pop(auto.button, 0.8)
	end
end
auto.button.Activated:Connect(Hud.pressAuto)
autoStop.Activated:Connect(function()
	Hud.setAuto(false)
end)
Ui.onOpen = function()
	Hud.setAuto(false)
end

Hud.news = News.show
News.onShow = function(shown) -- lo striscione sta dove c'è l'evento: uno alla volta
	top.Visible = not shown
end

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
	Boards.show(list, place, me) -- i tabelloni nel mondo
	ranking.button.Visible = Rules.discoveries(current) >= 1 or current.rebirths >= 1
	board.Visible = ranking.button.Visible and boardShown == true
	goalSpot.Visible = Rules.discoveries(current) >= 1 and not board.Visible -- stanno nello stesso posto
	local rank = if place then `#{place}` else `{Config.board.size}+`
	ranking.caption.Text = `TOP {rank}`
	for index = 1, Config.board.rows do
		local other, row = list[index], boardRows[index]
		row.frame.Visible = other ~= nil
		if other then
			drawRow(row, ({ "🥇", "🥈", "🥉" })[index] or tostring(index), other.name, other.score)
			row.frame.BackgroundTransparency = if index == place then 0.55 else 1
		end
	end
	drawRow(boardRows[Config.board.rows + 1], rank, "YOU", me.score)
	return place
end

Net.Board.OnClientEvent:Connect(function(newRanks: { Rules.Rank })
	ranks = newRanks
	if not save then
		return
	end
	local place = drawBoard(save)
	Profile.update(save, place)
	if place and announced and place < announced then
		Hud.toast(`You are now #{place} in the world!`)
		Sound.play("jackpot", 1.3)
		Ui.pop(ranking.button, 1.4)
	end
	announced = place or announced
end)

ranking.button.Activated:Connect(function()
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

local function missionsDone(current: Rules.Save): number
	local done = 0
	for _, mission in Rules.missions(current.daily.day) do
		done += if (current.daily.counts[mission.id] or 0) >= mission.goal then 1 else 0
	end
	return done
end

local function drawMissions(current: Rules.Save)
	local ready = 0
	for _, item in Config.achievements do
		if not current.claimed[item.id] and Rules.progress(current, item) >= item.goal then
			ready += 1
		end
	end
	missions.button.Visible = current.lifetime.discoveries >= 1 or ready > 0 or current.rebirths > 0
	local done = missionsDone(current)
	if missionDay ~= current.daily.day then
		missionDay, seenMissions = current.daily.day, if missionDay == 0 then done else 0
	end
	local badges = ready + math.max(0, done - seenMissions)
	setMissionBadge(if badges > 0 then tostring(badges) else "")
	if badges > shownBadges and save then -- una missione appena finita
		Ui.pop(missions.button, 1.35)
		Ui.sparks(missions.button, GOLD)
	end
	shownBadges = badges
end

-- Officina e piani arrivano quando servono: nei primi minuti sarebbero solo confusione.
local function drawBadges(current: Rules.Save)
	local settled = current.rebirths >= 1 or Rules.discoveries(current) >= 4
	workshop.button.Visible = settled or current.capsule ~= nil
	floors.button.Visible = settled
	local ready = Workshop.ready(current)
	setForgeBadge(if ready > 0 then tostring(ready) else "")
	local new = Book.countUnseen()
	setBookBadge(if new > 0 then tostring(new) else "")
	local share = Rules.discoveries(current) / Rules.rebirthFinds(current.rebirths)
	setRebirthBar(math.min(share, 1))
	local seeds = Rules.seeds(current)
	setRebirthBadge(if share >= 1 then "!" elseif seeds > 0 then tostring(seeds) else "")
	rebirth.button.BackgroundColor3 = if share >= 1 then GREEN else Ui.PINK
end

-- Il tasto PAST / FUTURE, e ciò che cambia con lui
local function drawWay(current: Rules.Save)
	local open, awake = Rules.canLeap(current), Rules.awake(current)
	if not awake then
		Hud.forward = false
	end
	way.button.Visible = open
	local wide = if open then 0.413 else 0.485 -- il lato destro resta dov'è, accanto ad AUTO
	throwButton.Size = UDim2.fromScale(wide, 1)
	throwButton.Position = UDim2.fromScale(0.7 - wide / 2, 0.5)
	way.caption.Text = if Hud.forward then "FUTURE" else "PAST"
	way.button.BackgroundColor3 = if Hud.forward then Ui.PINK else Ui.TEAL
	way.icon.Rotation = if Hud.forward then 180 else 0
	Effects.wake(awake)
	-- il traguardo e il freno: compaiono quando i primi reperti hanno spiegato a cosa servono
	local power, farthest = Rules.power(current), Rules.farthest(current, Hud.forward)
	if Hud.brake and (Hud.brake >= farthest or Hud.brake <= Rules.before(Hud.forward)) then
		Hud.brake = nil
	end
	goal.draw(power, Hud.forward, Hud.brake)
	goalSpot.Visible = Rules.discoveries(current) >= 1 and not board.Visible
	brakeButton.Visible = farthest > Rules.before(Hud.forward) + 1
	brakeButton.BackgroundColor3 = if Hud.brake then Ui.ORANGE else Ui.SLATE
	brakeName.Text = if Hud.brake then (string.gsub(Config.eras[Hud.brake].name, " %a+$", "")) else "OFF"
	change(forceLabel, `{format(power)} force`)
end

brakeButton.Activated:Connect(function()
	if save then
		Brake.open(save, Hud.forward, Hud.brake, function(era)
			Hud.brake = era
			if save then
				drawWay(save)
			end
			Ui.pop(brakeButton, 1.3, 0.35)
			Ui.sparks(brakeButton, if era then Color3.fromHex(Config.eras[era].color) else GREEN)
		end)
	end
end)

function Hud.turnWay()
	if save and mode == "home" and not Ui.isPanelOpen() and Rules.canLeap(save) then
		if not Rules.awake(save) then
			Sound.play("nope")
			Ui.pop(way.button, 0.85, 0.35)
			Hud.toast(`The FUTURE PORTAL wakes up at {format(Config.eras[Config.past + 1].force)} force: TRAIN!`)
			return
		end
		Hud.forward = not Hud.forward
		Hud.brake = nil
		Sound.play("click", if Hud.forward then 1.5 else 0.9)
		Ui.pop(way.button, 1.25, 0.35)
		drawWay(save)
	end
end
way.button.Activated:Connect(Hud.turnWay)

local function moment(name: string, text: string)
	if Hud.onMoment then
		Hud.onMoment(name, text)
	end
end

function Hud.setState(newSave: Rules.Save, newFriends: number)
	local old = save
	save, friends, receivedAt = newSave, newFriends, os.clock()
	Workshop.save = newSave
	Effects.multiplier = Rules.multiplier(newSave, newFriends)
	Effects.setStyle(newSave.style.portal, newSave.style.party)
	if not newSave.objects[selected] then -- dopo una rinascita
		selected = "lotus"
	end
	drawSlots(newSave)
	drawGolden(newSave)
	drawMissions(newSave)
	if boardShown == nil then
		boardShown = newSave.board
	end
	Profile.update(newSave, drawBoard(newSave))
	for era in Config.eras do
		Effects.setBonus[era] = Rules.setBonus(Rules.eraFinds(newSave, era))
	end
	if old then
		if newSave.rebirths > old.rebirths then
			table.clear(Book.unseen)
		end
		for key in newSave.finds do
			if not old.finds[key] then
				Book.unseen[key] = true
			end
		end
	end
	if newSave.force ~= trainedForce or not old then
		trainedForce, trainedThrows = newSave.force, newSave.lifetime.throws
	end
	drawBadges(newSave)
	Tree.update(newSave)
	auto.button.Visible = Rules.discoveries(newSave) >= 1
	change(incomeLabel, `+${format(Rules.income(newSave, friends))}/s`)
	drawWay(newSave)
	change(friendsLabel, `+{math.round(friends * Config.friendBonus * 100)}% friends`)
	if not old then
		shownCash = newSave.cash
		return
	end
	if newSave.cash < old.cash then -- si è speso: la cifra salta subito
		shownCash = newSave.cash
		Ui.pop(cashLabel, 1.25, 0.3)
	end
	if newSave.rebirths > old.rebirths then
		moment("rebirth", `x{1 + Config.rebirth.cashBonus * newSave.rebirths} CASH FOREVER`)
		Hud.toast("You earned a TIME SEED! Plant it in REBIRTH > TIME TREE")
	elseif Rules.awake(newSave) and not Rules.awake(old) then
		moment("future", "THROW FORWARD IN TIME")
		Hud.toast("THE FUTURE PORTAL IS OPEN! Throw forward in time")
	elseif newSave.force > old.force and mode == "home" then
		Sound.play("sparkle", 1.2)
		Ui.sparks(goalSpot, GOLD)
	elseif newSave.objects[selected] and not old.objects[selected] then
		Sound.play("found")
		Flair.bought(selected, GOLD)
		Ui.sparks(slots[selected].button, GOLD)
	end
	if newSave.golden > old.golden then
		Ui.pop(golden.button, 1.4)
		Ui.sparks(golden.button, GOLD)
	end
	for _, kind in Config.styleKinds do
		for _, item in Config.styles[kind] do
			if not item.price and Rules.styleOpen(newSave, item) and not Rules.styleOpen(old, item) then
				Hud.toast(`NEW {string.upper(kind)}: {item.name}! Wear it in SETTINGS > STYLES`)
			end
		end
	end
	for era, info in Config.eras do
		local bonus = Rules.setBonus(Rules.eraFinds(newSave, era))
		if bonus > Rules.setBonus(Rules.eraFinds(old, era)) then
			Hud.toast(`{info.name}: {Rules.eraFinds(newSave, era)} finds! Its cash is now x{bonus}`)
			Sound.play("jackpot", 1.2)
			Flair.collected(Color3.fromHex(info.color))
		end
	end
end

for index, object in Config.objects do
	local row = (index - 1) // 2
	local slotButton = button(
		shelf,
		object.id,
		UDim2.fromScale(0.045 + (index - 1) % 2 * 0.475, (row + 0.03) / BELT_ROWS),
		UDim2.fromScale(0.435, 0.92 / BELT_ROWS),
		GREY
	)
	icon(slotButton, object.id, nil, 0.78)
	slots[object.id] = {
		stroke = slotButton:FindFirstChildOfClass("UIStroke") :: UIStroke,
		price = text(slotButton, 0.02, 0.69, 0.96, 0.28),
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
	UserInputService.InputBegan:Connect(function(input, processed) -- su PC: tasti da 1 a 8, sugli oggetti in vista
		local top = math.round(shelf.CanvasPosition.Y / math.max(shelf.AbsoluteWindowSize.Y / SEEN_ROWS, 1))
		if
			not processed
			and mode == "home"
			and not Ui.isPanelOpen()
			and input.KeyCode.Value == Enum.KeyCode.Zero.Value + index - top * 2
			and index - top * 2 >= 1
			and index - top * 2 <= 8
		then
			choose()
		end
	end)
end

-- L1 e R1: l'oggetto prima o dopo, tra quelli che si hanno.
function Hud.nextObject(step: number)
	if not save then
		return
	end
	local index = table.find(order, selected) or 1
	repeat
		index = (index - 1 + step) % #order + 1
	until save.objects[order[index]]
	selected = order[index]
	Sound.play("click", 1.2)
	drawSlots(save)
	showRow(rowOf[selected])
end
Ui.keycap(belt, 0, 0, 0.12, Enum.KeyCode.ButtonL1)
Ui.keycap(belt, 0.96, 0, 0.12, Enum.KeyCode.ButtonR1)

-- Dove portano le frecce del controller partendo da "si cammina": ogni freccia va dalla sua parte dello schermo.
Hud.places = {
	left = book.button,
	up = missions.button,
	right = belt,
	down = train.button,
	center = throwButton,
} :: { [string]: GuiObject }
function Hud.atHome(): boolean
	return mode == "home"
end

function Hud.train()
	if save and mode == "home" and not Ui.isPanelOpen() and Hud.onTrain then
		Hud.onTrain()
	end
end
train.button.Activated:Connect(Hud.train)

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

rebirth.button.Activated:Connect(function()
	if not save then
		return
	end
	local current = save
	local found, needed = Rules.discoveries(current), Rules.rebirthFinds(current.rebirths)
	local bonus = 1 + Config.rebirth.cashBonus * current.rebirths
	local panel, close = Ui.panel("RebirthPanel", "REBIRTH", Ui.PINK, "icon_rebirth", "🌀")
	local now = title(panel, 0.05, 0.2, 0.38, 0.25)
	now.Text = `x{bonus}`
	title(panel, 0.43, 0.23, 0.14, 0.18).Text = "▶"
	local later = title(panel, 0.57, 0.17, 0.38, 0.31)
	later.Text, later.TextColor3 = `x{bonus + Config.rebirth.cashBonus}`, GOLD
	local forever = text(panel, 0.2, 0.46, 0.6, 0.09)
	forever.Text, forever.TextColor3 = "CASH FOREVER", Ui.LIME
	text(panel, 0.05, 0.57, 0.9, 0.08).Text =
		`You start over: cash, force, hourglass, objects and finds go away. Your trails stay! Sand x{1 + Config.rebirth.sandBonus * (current.rebirths + 1)} and 1 🌱`
	Ui.bar(panel, 0.05, 0.665, 0.43, 0.115, Ui.PINK)(math.min(found / needed, 1), `{found}/{needed} finds`)
	local seeds = Rules.seeds(current)
	local grove = button(panel, "TimeTree", UDim2.fromScale(0.05, 0.8), UDim2.fromScale(0.43, 0.165), Ui.TEAL)
	title(grove, 0.06, 0.12, 0.88, 0.72).Text = `🌳 TIME TREE{if seeds > 0 then ` ({seeds} 🌱)` else ""}`
	grove.Activated:Connect(function()
		Tree.open(save or current)
	end)
	local ready = found >= needed
	local confirm = button(
		panel,
		"Confirm",
		UDim2.fromScale(0.53, 0.67),
		UDim2.fromScale(0.42, 0.29),
		if ready then GREEN else GREY
	)
	title(confirm, 0.06, 0.15, 0.88, 0.7).Text = if ready then "REBIRTH NOW" else "NOT YET"
	confirm.Activated:Connect(function()
		if ready then
			Net.Rebirth:FireServer()
		end
		close()
	end)
end)

local MISSION_ICONS: { [string]: string } = {
	throws = "icon_reach",
	perfect = "icon_missions",
	big = "icon_museum",
	streak = "icon_luck",
	marks = "icon_golden",
}
missions.button.Activated:Connect(function()
	if not save then
		return
	end
	local current = save
	local window = Ui.panel("MissionsPanel", "QUESTS", Ui.ORANGE, "icon_missions", "🎯")
	local pages = Profile.tabs(window, { "Daily", "Achievements" }, Ui.ORANGE)
	local panel = pages[1]
	Profile.achievements(pages[2], current)
	seenMissions = missionsDone(current)
	drawMissions(current)
	local remaining = 86400 - workspace:GetServerTimeNow() % 86400
	left(text(panel, 0.03, 0.01, 0.94, 0.105)).Text =
		`New quests and {Rules.dailyGift(current)} golden throws in {remaining // 3600}h {remaining % 3600 // 60}m`
	for index, mission in Rules.missions(current.daily.day) do
		local count = current.daily.counts[mission.id] or 0
		local done = count >= mission.goal
		local row = make("Frame", {
			Position = UDim2.fromScale(0.025, 0.14 + (index - 1) * 0.25),
			Size = UDim2.fromScale(0.95, 0.225),
			BackgroundColor3 = Ui.SLATE,
		}, panel)
		round(row, 0.18, 2.5)
		Ui.ramp(row)
		Ui.sticker(row, MISSION_ICONS[mission.id] or "icon_missions", "🎯", 0.05, 0.5, 0.95)
		left(text(row, 0.11, 0.08, 0.56, 0.42)).Text = mission.text
		Ui.bar(row, 0.11, 0.56, 0.56, 0.32, if done then GREEN else Ui.PINK)(
			count / mission.goal,
			if done then "DONE!" else `{count}/{mission.goal}`
		)
		local prize = title(row, 0.7, 0.18, 0.27, 0.64)
		prize.Text = if done then "✔" else `+{Config.daily.reward} GOLDEN`
		prize.TextColor3 = if done then Ui.LIME else GOLD
	end
	text(panel, 0.03, 0.885, 0.94, 0.095).Text = `A GOLDEN THROW makes your luck x{Config.goldenLuck}`
end)

-- Codici regalo: si scrive, il server risponde
local answer: ((boolean, string) -> ())?
Net.Code.OnClientEvent:Connect(function(won: boolean, message: string)
	if answer then
		answer(won, message)
	end
end)
settings.button.Activated:Connect(function()
	if not save then
		return
	end
	local panel = Profile.open(save)
	local field: TextBox = make("TextBox", { -- in alto: sul telefono la tastiera copre la metà di sotto
		Name = "CodeBox",
		Position = UDim2.fromScale(0.03, 0.05),
		Size = UDim2.fromScale(0.36, 0.25),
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
	local redeem = button(panel, "Redeem", UDim2.fromScale(0.41, 0.05), UDim2.fromScale(0.19, 0.25), GREEN)
	title(redeem, 0.06, 0.16, 0.88, 0.66).Text = "REDEEM"
	local result = title(panel, 0.62, 0.04, 0.35, 0.26)
	result.Name = "Result"
	result.Text = "Every code works once. New codes come with updates!"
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
			Flair.coins()
			Ui.sparks(redeem, GOLD)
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

book.button.Activated:Connect(function()
	if save then
		Book.open(save, Rules.multiplier(save, friends))
		drawBadges(save)
	end
end)

workshop.button.Activated:Connect(function()
	Workshop.open()
end)
floors.button.Activated:Connect(function()
	local plot = Effects.plotOf(player.UserId)
	if plot then
		Lift.open(plot)
	end
end)

-- Il visitatore: la carta entra con lui; se è contento diventa d'oro.
local visit: Rules.Visit?
local guestAt = 0 -- di chi è la faccia mostrata
local function drawGuest(new: Rules.Visit?)
	visit = new
	guest.Visible = new ~= nil
	if not new then
		return
	end
	local happy = new.state == "happy"
	guestCard.BackgroundColor3 = if happy then Ui.GREEN else Ui.NIGHT
	guestWish.Text = if happy
		then "You made my day!"
		elseif new.state == "bye" then "Nice museum, bye!"
		else Rules.wishText(new.wish)
	guestPrize.Text = if new.state == "walk"
		then `Gift: ⭐ + {math.round(
			Config.visitor.gift * (1 + (if save then Rules.branch(save, "shade") + Rules.palBonus(save, "gift") else 0))
		)}s of cash`
		else `+${format(new.paid)}{if happy then ` and {Config.visitor.golden} golden throw!` else ""}`
	guestClock.Text = ""
	if guestAt ~= new.from then
		guestAt = new.from
		local info = Config.eras[new.era]
		guestFace.BackgroundColor3 = Color3.fromHex(info.color)
		local old = guestFace:FindFirstChildOfClass("ViewportFrame")
		if old then
			old:Destroy()
		end
		if Meshes.models[`visitor_{info.id}`] then
			icon(guestFace, `visitor_{info.id}`)
		end
		if mode == "home" then
			Sound.play("bell", 1.5, 0.5)
		end
	end
	Ui.pop(guestCard, if happy then 1.25 else 0.5, 0.45)
end
Visitors.onChange = drawGuest
drawGuest(Rules.readVisit((Effects.plotOf(player.UserId) or workspace):GetAttribute("Visit")))

-- "home" la schermata normale, "aim" solo la mira, "show" solo lo spettacolo.
function Hud.setMode(new: "home" | "aim" | "show")
	local from = mode
	mode = new
	Hud.aiming = new == "aim"
	aimPanel.Visible = new == "aim"
	autoStop.Visible = Hud.auto and new ~= "home"
	News.setHome(new == "home")
	toastPill.Visible = toasting and new == "home"
	nextToast()
	if new == "home" then
		main.Visible = true
		throwSweep()
	end
	if (from == "home") ~= (new == "home") then
		for index, each in groups do
			local goal = if new == "home" then each.home else each.away
			local seconds, style = 0.2, Enum.EasingStyle.Quad
			if new == "home" then
				each.frame.Position = each.away
				seconds, style = 0.34 + index * 0.05, Enum.EasingStyle.Back -- entrano uno dopo l'altro
			end
			Ui.tween(each.frame, seconds, style, { Position = goal })
		end
		if new ~= "home" then
			board.Visible, arrow.Visible = false, false
			task.delay(0.2, function()
				main.Visible = mode == "home"
			end)
		elseif save then
			drawBoard(save)
		end
	end
	if new == "home" then
		Ui.pop(throwButton, 0.7)
	elseif new == "aim" and save then
		PowerBar.open()
		strikeLabel.Visible = false
		launchLabel.Visible, backButton.Visible = true, true
		tipLabel.Visible = Rules.discoveries(save) < 4 -- dopo i primi lanci si sa già
		Ui.pop(powerLabel, 0.4)
		Ui.pop(launchLabel, 0.4, 0.6)
	end
end

-- La fortuna che si vede mirando: quella della forza. Epoca e tappa la cambiano ancora, ma si scopre in volo.
local function aimLuck(current: Rules.Save, fraction: number, now: number): (number, number)
	local event, active = Rules.eventAt(now)
	local streak = if fraction >= Config.bar.perfect then math.min(current.streak + 1, Config.maxStreak) else 0
	return Rules.luck(streak, false, if active then event.luck else 1, Hud.golden) * (if fraction
			>= Config.bar.frame
		then Config.bar.luck
		else 1),
		streak
end

-- Il tocco del lancio: la mira si ferma dov'è e mostra il verdetto, finché non parte il volo.
function Hud.strike(pressedAt: number): boolean
	local fraction = Rules.cursor(pressedAt)
	local perfect, frame = fraction >= Config.bar.perfect, fraction >= Config.bar.frame
	Hud.aiming = false
	PowerBar.strike(fraction)
	launchLabel.Visible, backButton.Visible, tipLabel.Visible = false, false, false
	powerLabel.Text = `POWER {math.floor(fraction * 100 + 0.5)}%`
	Ui.pop(powerLabel, 1.5, 0.35)
	local streak = if save then select(2, aimLuck(save, fraction, pressedAt)) else 0
	strikeLabel.Text = if frame
		then "FROZEN SECOND!"
		elseif streak > 1 then `PERFECT x{streak}!`
		elseif perfect then "PERFECT!"
		elseif fraction >= 0.7 then "GREAT!"
		elseif fraction >= 0.4 then "GOOD!"
		else "WEAK!"
	strikeLabel.TextColor3 = PowerBar.color(fraction):Lerp(WHITE, if perfect then 0.1 else 0.3)
	strikeLabel.Rotation = -5
	strikeLabel.Visible = true
	Ui.letters(strikeLabel, "slam")
	return perfect
end

-- Il reperto com'era prima del lancio in corso: lo stato nuovo arriva solo alla fine dello spettacolo.
function Hud.find(throw: Net.Throw): Rules.Find?
	return if save then save.finds[Rules.key(throw.object, Config.eras[throw.era].id)] else nil
end

local function drawAim(current: Rules.Save, time: number)
	local now = workspace:GetServerTimeNow()
	local fraction = Rules.cursor(now)
	local color, perfect = PowerBar.color(fraction), fraction >= Config.bar.perfect
	Aim.show(color, perfect)
	PowerBar.aim(fraction, now)
	powerLabel.Text = `POWER {math.floor(fraction * 100 + 0.5)}%`
	powerLabel.TextColor3 = color:Lerp(WHITE, 0.25)
	local luck, streak = aimLuck(current, fraction, now)
	luckLabel.Text =
		`{if Hud.golden then "⭐ " else ""}LUCK x{luck}{if streak > 1 then `  🔥{streak} IN A ROW` else ""}`
	luckLabel.TextColor3 = if luck >= 20 then Ui.PINK elseif luck > 1 then GOLD else WHITE
	launchLabel.Rotation = math.sin(time * 5) * 1.5
end

-- Le scritte che cambiano piano: quattro volte al secondo bastano.
local nextSlow, nextSweep = 0, 0
local hintTarget: GuiObject?
local function slowDraw(current: Rules.Save, cash: number)
	local now = workspace:GetServerTimeNow()
	local event, active, seconds = Rules.eventAt(now)
	local mended = if active then workspace:GetAttribute("Crack") :: number? else nil
	eventLabel.Text = if mended
		then if mended >= 1 then "TIME CRACK CLOSED!" else `THROW TO CLOSE THE CRACK! {math.floor(mended * 100)}%`
		elseif active then `{event.name}! {string.upper(event.text)}`
		else `{event.name} IN`
	eventLabel.TextColor3 = if active then Color3.fromHex(event.color):Lerp(WHITE, 0.25) else WHITE
	eventClock.Text = string.format("%d:%02d", seconds // 60, seconds % 60)
	eventPill.BackgroundColor3 = if active then Color3.fromHex(event.color):Lerp(DARK, 0.35) else DARK
	setTrainBadge(if upgrade(current, cash) then "!" else "")
	change(luckStat, `x{Rules.luck(current.streak, false, if active then event.luck else 1, Hud.golden)} luck`)
	local words, target = hint(current, cash)
	hintLabel.Text = string.upper(words)
	if target and target.Parent == shelf and target ~= hintTarget then
		showRow(rowOf[target.Name])
	end
	hintTarget = if target and target.Visible then target else nil
	if visit and visit.state == "walk" then
		local left = math.max(visit.till - now, 0)
		guestClock.Text = string.format("%d:%02d", left // 60, left % 60)
	end
	arrow.Visible = hintTarget ~= nil
end

RunService.RenderStepped:Connect(function(step)
	local time = os.clock()
	if Hud.auto and autoStop.Visible and not Ui.calm() then
		autoStopIcon.Rotation = time * 200 % 360
	end
	if save and Hud.aiming then
		drawAim(save, time)
	elseif aimPanel.Visible then
		PowerBar.settle()
	end
	if not save or mode ~= "home" then
		return
	end
	local cash, calm = Hud.cash(), Ui.calm()
	shownCash += (cash - shownCash) * math.min(1, step * 8)
	cashLabel.Text = `${format(if math.abs(cash - shownCash) < cash * 0.002 then cash else shownCash)}`
	for _, object in Config.objects do
		if not save.objects[object.id] then
			slots[object.id].button.BackgroundColor3 = if cash >= object.price then GREEN else GREY
		end
	end
	if time > nextSlow then
		nextSlow = time + 0.25
		slowDraw(save, cash)
	end
	if hintTarget then
		local at, size = hintTarget.AbsolutePosition - gui.AbsolutePosition, hintTarget.AbsoluteSize
		local bounce = if calm then 0 else math.abs(math.sin(time * 5)) * arrow.AbsoluteSize.Y * 0.3
		local gap = arrow.AbsoluteSize.Y * 0.42 + bounce
		local center = at + size / 2
		if hintTarget.Parent == shelf then -- scorrendo può uscire dalla vetrina: la freccia resta sul bordo
			local top = shelf.AbsolutePosition.Y - gui.AbsolutePosition.Y
			center = Vector2.new(center.X, math.clamp(center.Y, top, top + shelf.AbsoluteWindowSize.Y))
		end
		if hintTarget:IsDescendantOf(column) then
			arrow.Rotation = 90
			arrow.Position = UDim2.fromOffset(at.X + size.X + gap, center.Y)
		elseif hintTarget:IsDescendantOf(belt) then
			arrow.Rotation = -90
			arrow.Position = UDim2.fromOffset(at.X - gap, center.Y)
		else
			arrow.Rotation = 0
			arrow.Position = UDim2.fromOffset(center.X, at.Y - gap)
		end
	end
	if calm then
		return
	end
	if turnThrow then
		turnThrow()
	end
	train.icon.Rotation = if time % 4 < 0.7 then 180 * (time % 4 / 0.7) ^ 2 * (3 - 2 * (time % 4 / 0.7)) else 0 -- si capovolge
	throwIcon.Rotation = math.sin(time * 2.6) * 9
	throwIcon.Position = UDim2.fromScale(0.13, 0.4 + math.sin(time * 5.2) * 0.04)
	throwText.Rotation = math.sin(time * 2.6 + 1) * 1.2
	if Hud.auto then
		auto.icon.Rotation = time * 200 % 360
	end
	if time > nextSweep then
		nextSweep = time + 4
		throwSweep()
	end
end)

return Hud
