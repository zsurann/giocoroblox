--!strict
-- L'interfaccia. Mostra lo stato e avvisa quando si preme qualcosa; non decide nulla.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local Aim = require(script.Parent.Aim)
local Boards = require(script.Parent.Boards)
local BagPanel = require(script.Parent.BagPanel)
local OwnerPanel = require(script.Parent.OwnerPanel)
local Offers = require(script.Parent.Offers)
local SeasonPanel = require(script.Parent.SeasonPanel)
local ShopPanel = require(script.Parent.ShopPanel)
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
local PenPanel = require(script.Parent.PenPanel)
local Profile = require(script.Parent.Profile)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Paradox = require(script.Parent.Paradox)
local Tree = require(script.Parent.Tree)
local Ui = require(script.Parent.Ui)
local Visitors = require(script.Parent.Visitors)
local Workshop = require(script.Parent.Workshop)
local Voyage = require(script.Parent.Voyage)

local make, round, text, title, button, icon = Ui.make, Ui.round, Ui.text, Ui.title, Ui.button, Ui.icon
local DARK, GREEN, GREY, GOLD, PURPLE, WHITE = Ui.DARK, Ui.GREEN, Ui.GREY, Ui.GOLD, Ui.PURPLE, Ui.WHITE
local gui = Ui.gui
local format = EconomyMath.formatNumber
local player = Players.LocalPlayer

local Hud = {}

Hud.onThrow = nil :: (() -> ())?
Hud.onBack = nil :: (() -> ())?
Hud.onTrain = nil :: (() -> ())? -- alla Clessidra
Hud.onMoment = nil :: ((name: string, text: string, era: string?) -> ())? -- una scena da film: "rebirth", "future" o "power"
Hud.aiming = false
Hud.coached = false -- c'è il tutorial: la guida normale tace
Hud.golden = false -- il prossimo lancio è d'oro
Hud.forward = false -- si lancia dal Portale del Futuro
Hud.brake = nil :: number? -- l'epoca da non superare
Hud.auto = false -- si lancia da solo: il ritmo lo dà init.client

local mode = "home"
Hud.victory = false
Net.Victory.OnClientEvent:Connect(function(name: string, words: string, cash: number, golden: number)
	Hud.victory = true
	task.wait(1)
	while mode ~= "home" or Ui.window do
		task.wait(0.15)
	end
	task.wait(if name == "Crack" then 1 else 1.5)
	while mode ~= "home" or Ui.window do
		task.wait(0.15)
	end
	local ok, err = pcall(function()
		require(script.Parent.Victory)(words, cash, golden)
	end)
	Hud.victory = false
	if not ok then
		warn(err)
	end
end)

-- La schermata normale: sparisce quando si mira e durante lo spettacolo. Ogni gruppo entra ed esce dal suo bordo.
local phone = Ui.phone()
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

-- Il centro dello schermo resta sempre libero: in alto una riga per l'evento, sotto gli avvisi piccoli.
local top = group(
	"Event",
	Vector2.new(0.5, 0),
	UDim2.fromScale(0.5, 0.012),
	if phone then UDim2.fromScale(0.43, 0.084) else UDim2.fromScale(0.36, 0.075),
	UDim2.fromScale(0, -0.4)
)
local eventPill = pill(top, 0, 0, 1, 1)
eventPill.BackgroundTransparency = 0.2
local eventFill = pill(eventPill, 0, 0, 0, 1) -- quanto manca a finire l'impresa di tutti
local stars = title(eventPill, 0.015, 0.14, 0.15, 0.72)
stars.TextColor3 = GOLD
stars.AutoLocalize = false
local eventLabel = title(eventPill, 0.175, 0.1, 0.59, 0.8)
local eventClock = text(eventPill, 0.78, 0.12, 0.19, 0.76)
local toastPill = pill(gui, 0.29, 0.11, 0.42, 0.07)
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
-- Cosa è uscito dalla sacca, le sue stelle e quanto era facile
local pullLabel = title(aimPanel, 0.11, 0.315, 0.39, 0.09)
pullLabel.Name = "Pulled"
local pullText = text(aimPanel, 0.11, 0.405, 0.39, 0.065)
pullText.RichText = true
local launchLabel = title(aimPanel, 0.12, 0.875, 0.56, 0.12)
launchLabel.TextColor3 = GOLD
local backButton = button(aimPanel, "Back", UDim2.fromScale(0.008, 0.02), UDim2.fromScale(0.09, 0.16), Ui.RED)
make("UIAspectRatioConstraint", {}, backButton)
Ui.symbol(title(backButton, 0.2, 0.15, 0.6, 0.68), "X")
PowerBar.mount(aimPanel)

-- In basso al centro il lancio: la Clessidra, THROW con l'oggetto scelto che sporge, AUTO, lancio d'oro.
-- Tutte le misure sono in proporzione al gruppo: uguale su telefono, tablet e PC.
local dock = group(
	"Dock",
	Vector2.new(0.5, 1),
	if phone then UDim2.fromScale(0.527, 0.979) else UDim2.fromScale(0.5, 0.985),
	if phone then UDim2.fromScale(0.68, 0.2) else UDim2.fromScale(0.61, 0.175),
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
	Size = UDim2.fromScale(0.88, 0.88),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	ZIndex = 4,
}, throwButton)
Ui.keycap(throwButton, 0.95, 0.9, 0.4, Enum.KeyCode.ButtonR2, "E")

-- Il disegno resta sopra la didascalia anche nella griglia a cinque colonne.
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
	local holder = Ui.sticker(instance, picture, emoji, 0.5, 0.35, 0.58)
	local label = title(instance, 0.035, 0.665, 0.93, 0.27)
	label.Text = caption
	label.ZIndex = 4
	return { button = instance, icon = holder, caption = label }
end
local train = square(dock, "Train", 0, 0, 0.133, 0.97, GREEN, "icon_train", "⏳", "TRAIN")
local auto = square(dock, "Auto", 0.722, 0, 0.133, 0.97, Ui.RED, "icon_auto", "🔄", "AUTO")
local golden = square(dock, "Golden", 0.867, 0, 0.133, 0.97, PURPLE, "icon_golden", "⭐", "GOLDEN")
-- Da che parte si lancia: compare quando il Portale del Futuro si può aprire, e THROW gli fa posto
local way = square(dock, "Way", 0.147, 0, 0.133, 0.97, Ui.TEAL, "icon_way", "⏪", "PAST")
way.button.Visible = false
golden.button.Visible = false
auto.button.Visible = false
local setGoldenCount = Ui.badge(golden.button)
-- Durante la mira e lo spettacolo AUTO resta a destra, sotto la fortuna del viaggio, per spegnerlo quando si vuole
local autoStop: TextButton = button(gui, "AutoStop", UDim2.fromScale(0.902, 0.23), UDim2.fromScale(0.09, 0.16), Ui.RED)
make("UIAspectRatioConstraint", {}, autoStop)
autoStop.Visible = false
autoStop.ZIndex = 12
local autoStopIcon = Ui.sticker(autoStop, "icon_auto", "🔄", 0.5, 0.35, 0.58)
local autoStopText = title(autoStop, -0.03, 0.63, 1.06, 0.33)
autoStopText.Text, autoStopText.ZIndex = "STOP", 4

-- La guida: cosa fare adesso, grande, con una freccia che rimbalza verso il tasto giusto
local hintLabel = title(top, -0.1, 1.2, 1.2, 0.9)
local arrow = title(main, 0, 0, 0.08, 0.11)
Ui.symbol(arrow, "▼")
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
Ui.keycap(auto.button, 0.12, 0.13, 0.32, Enum.KeyCode.ButtonL2)
Ui.keycap(golden.button, 0.12, 0.13, 0.32, Enum.KeyCode.ButtonY, "G")
Ui.keycap(train.button, 0.12, 0.13, 0.32, Enum.KeyCode.DPadDown, "R")
Ui.keycap(way.button, 0.12, 0.13, 0.32, Enum.KeyCode.ButtonL3, "T")

-- La Sacca del Tempo: a destra, sopra il tasto di salto dei telefoni. Il tasto grande la potenzia, quello sotto la apre.
local belt = group(
	"Belt",
	Vector2.new(1, 0),
	UDim2.fromScale(0.99, 0.02),
	if phone then UDim2.fromScale(0.18, 0.55) else UDim2.fromScale(0.16, 0.48),
	UDim2.fromScale(0.3, 0),
	0.54
)
local bagButton = button(belt, "BagUpgrade", UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.72), GREY)
local bagIcon: Frame = make(
	"Frame",
	{ BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0.02), Size = UDim2.fromScale(1, 0.5) },
	bagButton
)
local bagLevel = title(bagButton, 0.04, 0.01, 0.42, 0.13)
bagLevel.TextXAlignment = Enum.TextXAlignment.Left
title(bagButton, 0.04, 0.5, 0.92, 0.14).Text = "UPGRADE BAG"
local bagPips: { Frame } = {} -- i livelli che mancano all'oggetto nuovo, che aspetta in ombra in fondo alla fila
for index = 1, Config.bag.steps do
	bagPips[index] = make("Frame", {
		Position = UDim2.fromScale(0.06 + (index - 1) * 0.165, 0.685),
		Size = UDim2.fromScale(0.145, 0.055),
		BackgroundColor3 = DARK,
	}, bagButton)
	round(bagPips[index], 0.5, 2)
end
local bagNext: Frame = make(
	"Frame",
	{ BackgroundTransparency = 1, Position = UDim2.fromScale(0.72, 0.62), Size = UDim2.fromScale(0.25, 0.18) },
	bagButton
)
local bagPrice = title(bagButton, 0.04, 0.79, 0.92, 0.17)
local bagOpen = button(belt, "BagOpen", UDim2.fromScale(0, 0.75), UDim2.fromScale(1, 0.25), Ui.ORANGE)
title(bagOpen, 0.04, 0.08, 0.92, 0.46).Text = "MY OBJECTS"
local bagCount = text(bagOpen, 0.04, 0.55, 0.92, 0.36)

-- A sinistra tre tasti: il libro, le creature e MENU, che tiene in un cassetto tutto il resto
local column = group(
	"Column",
	Vector2.zero,
	UDim2.fromScale(0.01, 0.018),
	if phone then UDim2.fromScale(0.16, 0.74) else UDim2.fromScale(0.15, 0.64),
	UDim2.fromScale(-0.3, 0),
	0.29
)
local function side(place: number, name: string, color: Color3, picture: string, emoji: string, caption: string): Square
	return square(column, name, 0, (place - 1) * 0.255, 1, 0.235, color, picture, emoji, caption)
end
local book = side(1, "Book", Ui.BLUE, "icon_book", "📖", "BOOK")
local penButton = side(2, "PenButton", GREEN, "icon_pets", "🐾", "PETS")

local menu = side(3, "Menu", Ui.ORANGE, "icon_menu", "☰", "MENU")
Offers.start(column)
local over: Frame = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 25 }, gui) -- sopra anche alla carta del reperto
Ui.screen(over)
local shade: TextButton = make("TextButton", {
	Text = "",
	Selectable = false,
	AutoButtonColor = false,
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Ui.DARK,
	BackgroundTransparency = 0.32,
	Visible = false,
	ZIndex = 19,
}, over)
local drawer: Frame = make("Frame", {
	Name = "Drawer",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = if phone then UDim2.fromScale(0.91, 0.93) else UDim2.fromScale(0.86, 0.88),
	BackgroundColor3 = Ui.NIGHT,
	Visible = false,
	ZIndex = 20,
	Active = true,
	SelectionGroup = true,
}, over)
round(drawer, 0.06, 3)
Ui.surface(drawer, Ui.BLUE)
local drawerShape = make("UIAspectRatioConstraint", { AspectRatio = 1.24 }, drawer)
make("UISizeConstraint", { MaxSize = Vector2.new(760, 640) }, drawer)
local header = make("Frame", { Size = UDim2.fromScale(1, 0.17), BackgroundColor3 = Ui.BLUE }, drawer)
round(header, 0.22, 2)
Ui.rim(header)
Ui.gloss(header, 0.22)
Ui.ramp(header)
Ui.sticker(header, "icon_menu", "☰", 0.09, 0.5, 0.77)
title(header, 0.17, 0.16, 0.29, 0.68).Text = "MENU"
local shop = square(header, "PassShop", 0.53, 0.08, 0.29, 0.84, PURPLE, "icon_shop", "👑", "SHOP")
shop.icon.Position = UDim2.fromScale(0.23, 0.5)
shop.caption.Position = UDim2.fromScale(0.42, 0.23)
shop.caption.Size = UDim2.fromScale(0.54, 0.54)
local cross = button(header, "CloseMenu", UDim2.fromScale(0.855, 0.08), UDim2.fromScale(0.124, 0.84), Ui.RED)
Ui.symbol(title(cross, 0.15, 0.15, 0.7, 0.7), "X")
local shelf: Frame = make(
	"Frame",
	{ BackgroundTransparency = 1, Position = UDim2.fromScale(0.045, 0.215), Size = UDim2.fromScale(0.91, 0.74) },
	drawer
)
local grid: UIGridLayout = make("UIGridLayout", {
	FillDirectionMaxCells = 3,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	CellPadding = UDim2.fromScale(0.044, 0.06),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, shelf)
local function arrange()
	local count = 0
	for _, item in shelf:GetChildren() do
		if item:IsA("GuiButton") and item.Visible then
			count += 1
		end
	end
	local rows = math.max(1, math.ceil(count / 3))
	drawerShape.AspectRatio = if rows == 3 then 1.24 elseif rows == 2 then 1.62 else 2
	grid.CellSize = UDim2.fromScale(0.3, if rows == 3 then 0.286 elseif rows == 2 then 0.46 else 0.74)
end
local function setDrawer(open: boolean)
	if open == drawer.Visible then
		return
	end
	drawer.Visible, shade.Visible = open, open
	if open then
		Hud.setAuto(false)
		arrange()
		if not Ui.calm() then
			Ui.pop(drawer, 0.9, 0.2)
		end
		Ui.window, Ui.back =
			drawer, function() -- con il controller è una finestra: ci si resta dentro e B la chiude
				setDrawer(false)
			end
	elseif Ui.window == drawer then
		Ui.window, Ui.back = nil, nil
	end
end
shade.Activated:Connect(function()
	Sound.play("close")
end)
for _, control in { cross, shade, shop.button } do
	control.Activated:Connect(function()
		setDrawer(false)
	end)
end
menu.button.Activated:Connect(function()
	setDrawer(not drawer.Visible)
end)
local drawn = 0
local function inside(name: string, color: Color3, picture: string, emoji: string, caption: string): Square
	drawn += 1
	local made = square(shelf, name, 0, 0, 0.23, 0.46, color, picture, emoji, caption)
	made.button.LayoutOrder = drawn
	made.button.Activated:Connect(function() -- scelto: il cassetto lascia il posto
		setDrawer(false)
	end)
	return made
end
local trade = inside("TradeButton", PURPLE, "icon_trade", "🤝", "TRADE")
local rebirth = inside("Rebirth", Ui.PINK, "icon_rebirth", "🌀", "REBIRTH")
local settings = inside("Settings", Ui.TEAL, "icon_settings", "⚙️", "SETTINGS")
local missions = inside("Missions", Ui.ORANGE, "icon_missions", "🎯", "QUESTS")
local floors = inside("Floors", Color3.fromHex("5B6CFF"), "icon_lift", "🛗", "FLOORS")
local workshop = inside("Workshop", Color3.fromHex("E07A1F"), "icon_forge", "⚒️", "FORGE")
local voyage = inside("Voyage", Color3.fromHex("12B5A6"), "icon_voyage", "🎈", "EXPLORE")
local season = inside("Season", Ui.RED, "icon_season", "🏆", "SEASON")
for _, later in { penButton, missions, floors, workshop, voyage, season } do
	later.button.Visible = false
end
local function showOwner()
	if player:GetAttribute("Owner") and not shelf:FindFirstChild("Owner") then
		menu.button.Visible = true
		local entry = inside("Owner", GOLD, "icon_owner", "👑", "OWNER")
		entry.button.AutoLocalize = false
		entry.button.Activated:Connect(OwnerPanel.open)
	end
end
player:GetAttributeChangedSignal("Owner"):Connect(showOwner)
showOwner()
Hud.tradeButton = trade.button
local setBookBadge, setPenBadge, setMenuBadge = Ui.badge(book.button), Ui.badge(penButton.button), Ui.badge(menu.button)
local calls: { [string]: boolean } = {} -- chi aspetta nel cassetto si annuncia anche fuori
local function alert(item: Square): (string) -> ()
	local set = Ui.badge(item.button)
	return function(words)
		set(words)
		calls[item.button.Name] = words ~= "" or nil
		setMenuBadge(if next(calls) then "!" else "")
	end
end
local setMissionBadge, setRebirthBadge = alert(missions), alert(rebirth)
local setSeasonBadge = alert(season)
local setForgeBadge, setVoyageBadge = alert(workshop), alert(voyage)
local setRebirthBar = Ui.bar(rebirth.button, 0.08, 0.95, 0.84, 0.12, GREEN)

-- Attaccato sopra THROW il traguardo: fin dove arriva un PERFECT. Si tocca per scegliere l'epoca da non superare (il freno).
local goalSpot: Frame = make("Frame", {
	Name = "Goal",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, -0.05),
	Size = UDim2.fromScale(1, 0.46),
	Visible = false,
}, throwButton)
local drawGoal = Goal.strip(goalSpot)
local brakeButton: TextButton = make("TextButton", {
	Name = "Brake",
	Text = "",
	AutoButtonColor = false,
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1.05),
	Size = UDim2.fromScale(1, 1.45), -- la striscia è sottile: il tasto sborda in alto per arrivare ai 44 px del dito
	ZIndex = 5,
}, goalSpot)
round(brakeButton, 0.3, 0)
local brakeMark = {
	arrow = title(goalSpot, 0.87, 0.18, 0.1, 0.64),
	stop = Ui.sticker(goalSpot, "icon_stop", "🛑", 0.92, 0.5, 0.92),
}
Ui.symbol(brakeMark.arrow, "▲")

-- Accanto alla sacca il visitatore del proprio museo: solo la faccia e il tempo che resta. Cosa vorrebbe si legge toccandolo.
local GUEST_DOTS = 12
local guest: TextButton = make("TextButton", {
	Name = "Guest",
	Text = "",
	AutoButtonColor = false,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(-0.14, 0.02),
	Size = UDim2.fromScale(0.2, 0.2),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundColor3 = Ui.ORANGE,
	Visible = false,
}, belt)
round(guest, 0.5, 3)
local guestFace: Frame = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, guest)
local guestDots: { Frame } = {} -- il giro del tempo: un punto alla volta si spegne
for index = 1, GUEST_DOTS do
	local angle = (index - 1) / GUEST_DOTS * math.pi * 2
	guestDots[index] = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5 + math.sin(angle) * 0.56, 0.5 - math.cos(angle) * 0.56),
		Size = UDim2.fromScale(0.13, 0.13),
		BackgroundColor3 = GOLD,
		ZIndex = 3,
	}, guest)
	round(guestDots[index], 0.5, 1.5)
end
local guestClock = title(guest, -0.3, 1.1, 1.6, 0.36)
local guestCard: Frame = make("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(-0.2, 0),
	Size = UDim2.fromScale(4.4, 1),
	BackgroundColor3 = Ui.NIGHT,
	Visible = false,
}, guest)
round(guestCard, 0.3, 3)
local guestWish = text(guestCard, 0.04, 0.1, 0.92, 0.44)
local guestPrize = text(guestCard, 0.04, 0.56, 0.92, 0.36)
guestPrize.TextColor3 = GOLD
guest.Activated:Connect(function()
	Sound.play("pet")
	guestCard.Visible = not guestCard.Visible
	if guestCard.Visible then
		Ui.pop(guestCard, 0.5, 0.35)
		task.delay(4, function()
			guestCard.Visible = false
		end)
	end
end)

-- In basso a sinistra i conti: solo scritte, il pollice ci passa sopra per muoversi
local stats = group(
	"Stats",
	Vector2.new(0, 1),
	UDim2.fromScale(0.01, 0.985),
	if phone then UDim2.fromScale(0.167, 0.225) else UDim2.fromScale(0.165, 0.21),
	UDim2.fromScale(-0.4, 0),
	1.75
)
stats.BackgroundColor3 = Ui.NIGHT
stats.BackgroundTransparency = 0.16
round(stats, 0.19, 2)
local function stat(y: number, h: number, picture: string, emoji: string, color: Color3): TextLabel
	local row = make("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0, y),
		Size = UDim2.fromScale(1, h),
	}, stats)
	local holder = Ui.sticker(row, picture, emoji, 0, 0.5, 0.87)
	holder.AnchorPoint = Vector2.new(0, 0.5)
	local label = left(text(row, 0.26, 0.04, 0.69, 0.92))
	label.TextColor3 = color
	return label
end
local cashLabel = stat(0, 0.4, "icon_cash", "💵", GOLD)
local incomeLabel = left(text(stats, 0.26, 0.41, 0.69, 0.24))
incomeLabel.TextColor3 = Ui.LIME
local forceLabel = stat(0.7, 0.28, "icon_power", "💪", Color3.fromHex("FFB25C"))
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

local save: Rules.Save?
local friends = 0
local receivedAt = 0
local turnThrow: (() -> ())?
local shownCash = 0 -- la cifra a schermo rincorre quella vera
local seenMissions = 0 -- missioni finite già viste nella finestra
local missionDay = 0
local shownBadges = 0

function Hud.cash(): number
	return if save then save.cash + Rules.income(save, friends) * (os.clock() - receivedAt) else 0
end

-- L'oggetto che sta per uscire dalla sacca: lo ha già deciso il server, qui si tiene il segreto fino a THROW.
function Hud.pulled(): (string, number, boolean, { string })
	local objectId = if save then save.next else "lotus"
	local odds = if save then EconomyMath.oddsPercent(Rules.bagOutcomes(save))[objectId] or 100 else 100
	return objectId,
		if save then Rules.bagLook(save) else 1,
		odds < Config.bag.rare * 100,
		if save then save.more else {}
end

-- Gli avvisi compaiono uno alla volta e solo a casa: la mira e lo spettacolo restano puliti.
type Toast = { message: string, kind: string? }
local toasts: { Toast } = {}
local toasting, waitingToast = false, false
local banner: Frame =
	make("Frame", { Position = UDim2.fromScale(0.24, 0.099), Size = UDim2.fromScale(0.52, 0.096) }, gui)
banner.Name, banner.Visible, banner.ZIndex = "OwnerBanner", false, 10
banner.BackgroundColor3, banner.BackgroundTransparency = Ui.NIGHT, 0
Ui.round(banner, 0.42, 3)
local border = banner:FindFirstChildOfClass("UIStroke") :: UIStroke
border.Color = GOLD
Ui.ramp(banner)
Ui.sticker(banner, "icon_owner", "👑", 0.054, 0.44, 1.16).Rotation = -12
local bannerText = title(banner, 0.12, 0.13, 0.82, 0.74)
bannerText.TextColor3, bannerText.ZIndex = GOLD, 3
local sweep = Ui.sweep(banner, 0.42)
local bannerScale: UIScale = make("UIScale", {}, banner)
local function nextToast()
	if toasting or mode ~= "home" or #toasts == 0 then
		return
	end
	local item = toasts[1]
	if item.kind and (not player:GetAttribute("Loaded") or player.PlayerGui:FindFirstChild("Loading") or Ui.window) then
		if not waitingToast then
			waitingToast = true
			task.delay(0.3, function()
				waitingToast = false
				nextToast()
			end)
		end
		return
	end
	table.remove(toasts, 1)
	toasting = true
	if item.kind then
		bannerText.AutoLocalize = item.kind ~= "banner"
		bannerText.Text = item.message
		banner.Visible = true
		if not Ui.calm() then
			Ui.pop(banner, 0.65, 0.38)
			task.delay(0.45, sweep)
			task.delay(3.8, function()
				Ui.tween(bannerScale, 0.18, Enum.EasingStyle.Quad, { Scale = 0 })
			end)
		end
		Sound.play("event")
		if item.kind == "arrival" then
			task.delay(0.45, Sound.play, "jackpot", 1.12, 0.75)
			local channels = TextChatService:FindFirstChild("TextChannels")
			local channel = channels and channels:FindFirstChild("RBXGeneral")
			if channel and channel:IsA("TextChannel") then
				channel:DisplaySystemMessage(`<font color="#FFC61A">{Ui.translate(item.message)}</font>`)
			end
		end
	else
		toastLabel.Text = item.message
		toastPill.Visible = true
		Ui.pop(toastPill, 0.2, 0.4)
		Ui.letters(toastLabel, "unfold")
		toastSweep()
	end
	task.delay(if item.kind then 4 else 2.2, function()
		toasting, toastPill.Visible, banner.Visible = false, false, false
		bannerScale.Scale = 1
		nextToast()
	end)
end

function Hud.toast(message: string, kind: string?)
	if not kind then
		if toastLabel.Text == message and toasting then
			return
		end
		for index, item in toasts do
			if item.message == message then
				return
			elseif #toasts >= 4 and not item.kind then
				table.remove(toasts, index)
				break
			end
		end
	end
	table.insert(toasts, { message = message, kind = kind })
	nextToast()
end

-- Soldi che non bastano: suono sordo e tasto che dice di no.
local function refuse(target: GuiObject, price: number)
	Sound.play("nope")
	Hud.toast(`You need ${format(price)}`)
	if save then
		Offers.shortOf(save, price - shownCash)
	end
	target.Rotation = 5
	Ui.tween(target, 0.5, Enum.EasingStyle.Elastic, { Rotation = 0 })
end

-- La prossima clessidra o la prossima scia, se bastano i soldi.
Hud.route = nil :: ("hourglass" | "trail")?
local function upgrade(current: Rules.Save, cash: number): string?
	local glass = Config.hourglasses[current.hourglass + 1]
	if glass and cash >= glass.price then
		Hud.route = "hourglass"
		return `Stall next to your pen: buy the {glass.name} HOURGLASS!`
	end
	local trail = Config.styles.trail[Rules.bestTrail(current) + 1]
	if trail and cash >= (trail.price or math.huge) then
		Hud.route = "trail"
		return `Stall next to your pen: buy the {trail.name} TRAIL!`
	end
	return nil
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
	if voyage.button.Visible and Voyage.ready(current) > 0 then
		return "Your explorers are back: open the chest!", voyage.button
	end
	if found == 1 and current.force == 0 then
		return "TRAIN with the hourglass to throw further!", train.button
	end
	local better = upgrade(current, cash)
	if better then
		return better, nil
	end
	if Rules.discoveries(current) > #current.pen and PenPanel.better(current) then
		return "PEN: tap EQUIP BEST for more cash!", penButton.button
	end
	local room = Rules.slotPrice(current)
	if room and cash >= room and #current.pen >= Rules.slots(current) then
		return "You can buy a new PEN SLOT!", penButton.button
	end
	local bagCost, owned = Rules.bagPrice(current), Rules.bagObjects(current.bag)
	if bagCost and cash >= bagCost and (current.bag == 1 or Rules.bagObjects(current.bag + 1) > owned) then
		return `UPGRADE your bag: {Config.objects[owned + 1].name} is coming!`, bagButton
	end
	local hand = Rules.handPrice(current)
	if hand and cash >= hand then
		return `Throw {current.hands + 1} objects at once: look in your bag!`, bagOpen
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
				return `Not found yet: {object.name} + {Config.eras[era].name}{prize}`, nil
			end
		end
	end
	return "Stop at the very top for bigger finds!", nil
end

-- Quanti oggetti partono insieme: un bollo d'oro sul tasto THROW, solo se sono più di uno.
local setHands: (number) -> ()
do
	local stamp: Frame = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.055, 0.2),
		Size = UDim2.fromScale(0.52, 0.52),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = Ui.PINK,
		Rotation = -8,
		ZIndex = 6,
		Visible = false,
	}, throwButton)
	round(stamp, 0.5, 3)
	local count = title(stamp, 0.08, 0.14, 0.84, 0.72)
	count.ZIndex = 7
	local shown = 1
	setHands = function(hands)
		if hands == shown then
			return
		end
		shown = hands
		stamp.Visible, count.Text = hands > 1, `x{hands}`
		Ui.pop(stamp, 0.2, 0.6)
	end
end

local shownForm, shownNext, turnBag = 0, "", nil :: (() -> ())?
local function redrawIcon(holder: Frame, name: string, dark: boolean?): () -> ()
	local old = holder:FindFirstChildOfClass("ViewportFrame")
	if old then
		old:Destroy()
	end
	local _, turn = icon(holder, name, nil, nil, dark)
	Ui.pop(holder, 0.3)
	return turn
end
local function drawBag(current: Rules.Save)
	local form, owned, price = Rules.bagLook(current), Rules.bagObjects(current.bag), Rules.bagPrice(current)
	if form ~= shownForm then -- la sacca sporge anche dal tasto THROW: è da lì che esce l'oggetto
		shownForm = form
		turnThrow, turnBag = redrawIcon(throwIcon, `bag_{form}`), redrawIcon(bagIcon, `bag_{form}`)
	end
	local new = Config.objects[owned + 1]
	local waiting = if new then new.id else ""
	if waiting ~= shownNext then
		shownNext = waiting
		bagNext.Visible = new ~= nil
		if new then
			redrawIcon(bagNext, new.id, true)
		end
	end
	local steps = if new then (current.bag - 1) % Config.bag.steps else Config.bag.steps
	for index, pip in bagPips do
		pip.BackgroundColor3 = if index <= steps then GOLD else DARK
	end
	bagLevel.Text = `LV {current.bag}`
	bagPrice.Text = if price then `${format(price)}` else "MAX!"
	bagCount.Text = `{owned}/{#Config.objects}`
	setHands(Rules.hands(current))
	BagPanel.update(current)
end

-- La sacca è cresciuta: un livello qualunque dà una scossa al tasto, uno che porta un oggetto nuovo si festeggia nel mondo.
local function bagGrown(old: Rules.Save, new: Rules.Save)
	local before, after = Rules.bagObjects(old.bag), Rules.bagObjects(new.bag)
	Ui.sparks(bagButton, GOLD)
	Ui.pop(bagIcon, 1.3, 0.35)
	if after == before then
		Sound.play("sparkle", 1 + 0.12 * ((new.bag - 1) % Config.bag.steps))
		return
	end
	local was, form = Rules.bagLook(old), Rules.bagLook(new)
	Sound.play("found")
	Flair.packed(Config.objects[after].id, was, form)
	Hud.toast(`{Config.objects[after].name} is in your bag: it comes out on your next throw!`)
	if form > was then
		Hud.toast(`You have the {Config.bag.forms[form].name}!`)
	end
end

-- I tasti compaiono uno alla volta (Config.unlocks), e chi arriva si fa notare. "AllButtons": la versione di confronto, tutti subito.
function Hud.shows(current: Rules.Save, name: string): boolean
	return name == "menu" and (current.allAges or player:GetAttribute("Owner") == true)
		or player:GetAttribute("AllButtons") == true
		or Rules.open(current, name)
end
local drawOpen: (Rules.Save) -> ()
do
	local met: { [string]: boolean }?
	drawOpen = function(current)
		local spots: { [string]: GuiObject } = {
			event = eventPill,
			bag = belt,
			book = book.button,
			shop = shop.button,
			menu = menu.button,
		}
		local before, open: { [string]: boolean } = met, {}
		for name, spot in spots do
			open[name] = Hud.shows(current, name)
			spot.Visible = open[name]
			if before and open[name] and not before[name] then
				Sound.play("era", 1, 0.8)
				task.delay(0.7, function() -- dopo che i gruppi sono rientrati dai bordi
					Ui.pop(if name == "bag" then bagButton else spot, 0.3, 0.6)
					Ui.sparks(if name == "bag" then bagButton else spot, GOLD)
				end)
			end
		end
		met = open
	end
end

local function drawGolden(current: Rules.Save)
	Hud.golden = Hud.golden and current.golden >= 1
	golden.button.Visible = current.golden >= 1 and Hud.shows(current, "golden")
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
	setDrawer(false)
	Hud.setAuto(false)
end

Hud.news = News.show
News.onShow = function(shown) -- lo striscione sta dove c'è l'evento: uno alla volta
	top.Visible = not shown
end

-- La classifica globale vive sui tabelloni della mappa (Boards): qui si sa solo a che posto sono, per dirlo quando salgo.
local ranks: { Rules.Rank }?
local weekRanks: { Rules.Rank } = {}
local announced: number? -- l'ultimo posto annunciato

-- La gara della settimana: a che posto sono, nil fuori dalla classifica.
local function drawWeek(current: Rules.Save): number?
	local me = { userId = player.UserId, score = Rules.weekCount(current, "perfect"), name = player.DisplayName }
	if player:GetAttribute("Owner") then
		Boards.show("week", weekRanks, nil, nil)
		return nil
	end
	local list, place = Rules.ranking(weekRanks, me)
	Boards.show("week", list, place, me)
	return place
end

local function drawRank(current: Rules.Save): number?
	drawWeek(current)
	local me = { userId = player.UserId, score = Rules.score(current), name = player.DisplayName }
	if player:GetAttribute("Owner") then
		Boards.show("global", ranks or {}, nil, nil)
		return nil
	end
	local list, place = Rules.ranking(ranks or {}, me)
	Boards.show("global", list, place, me)
	if not ranks then
		return nil
	end
	if place and announced and place < announced then
		Hud.toast(`You are now #{place} in the world!`)
		Sound.play("jackpot", 1.3)
	end
	announced = place or announced
	return place
end

Net.Board.OnClientEvent:Connect(function(kind: string, newRanks: { Rules.Rank })
	if kind == "week" then
		weekRanks = newRanks
	else
		ranks = newRanks
	end
	if save then
		Profile.update(save, drawRank(save))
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
	season.button.Visible = missions.button.Visible
	local prizes = current.season.free + current.season.paid
	local seen = math.min(SeasonPanel.seen or prizes, prizes)
	SeasonPanel.seen = seen
	setSeasonBadge(if prizes > seen then tostring(prizes - seen) else "")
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
	drawOpen(current)
	penButton.button.Visible = Rules.discoveries(current) >= 1 and Hud.shows(current, "pen")
	local row = 0
	for _, item in { book, penButton, menu } do -- finché non ci sono creature il loro tasto non lascia un buco
		if item.button.Visible then
			item.button.Position = UDim2.fromScale(0.5, row * 0.255 + 0.1175)
			row += 1
		end
	end
	setPenBadge(if PenPanel.better(current) then "!" else "")
	local settled = current.rebirths >= 1 or Rules.discoveries(current) >= 4
	workshop.button.Visible = settled or current.capsule ~= nil
	floors.button.Visible = settled or current.allAges
	voyage.button.Visible = settled or #current.voyages > 0
	if drawer.Visible then
		arrange()
	end
	local back = Voyage.ready(current)
	setVoyageBadge(if back > 0 then tostring(back) else "")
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
	drawGoal(power, Hud.forward, Hud.brake)
	goalSpot.Visible = Rules.discoveries(current) >= 1 and Hud.shows(current, "goal")
	brakeButton.Visible = farthest > Rules.before(Hud.forward) + 1
	brakeMark.arrow.Visible = brakeButton.Visible and not Hud.brake
	brakeMark.stop.Visible = brakeButton.Visible and Hud.brake ~= nil
	change(forceLabel, format(power))
end

brakeButton.Activated:Connect(function()
	Sound.play("gear")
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

		Ui.pop(way.button, 1.25, 0.35)
		drawWay(save)
	end
end
way.button.Activated:Connect(Hud.turnWay)

local function moment(name: string, text: string, era: string?)
	if Hud.onMoment then
		Hud.onMoment(name, text, era)
	end
end

function Hud.setState(newSave: Rules.Save, newFriends: number)
	local old = save
	save, friends, receivedAt = newSave, newFriends, os.clock()
	Workshop.save = newSave
	Effects.multiplier = Rules.multiplier(newSave, newFriends)
	Effects.penBoost = Rules.penBoost(newSave)
	Effects.setStyle(newSave.style.portal, newSave.style.party)
	drawBag(newSave)
	drawGolden(newSave)
	drawMissions(newSave)
	Profile.update(newSave, drawRank(newSave))
	for era in Config.eras do
		Effects.setBonus[era] = Rules.setBonus(Rules.eraFinds(newSave, era))
	end
	if old then
		if newSave.rebirths ~= old.rebirths then
			table.clear(Book.unseen)
		end
		for key in newSave.finds do
			if not old.finds[key] then
				Book.unseen[key] = true
				if
					newSave.rebirths == old.rebirths
					and #newSave.pen >= Rules.slots(newSave)
					and not table.find(newSave.pen, key)
				then
					Hud.toast(`PEN FULL! {Rules.creatureName(key)} waits in the PEN window`)
					Offers.penFull(newSave)
				end
			end
		end
	end
	if newSave.force ~= trainedForce or not old then
		trainedForce, trainedThrows = newSave.force, newSave.lifetime.throws
	end
	drawBadges(newSave)
	PenPanel.update(newSave, newFriends)
	ShopPanel.update(newSave)
	Offers.update(newSave)
	SeasonPanel.update(newSave)
	Tree.update(newSave)
	auto.button.Visible = Rules.discoveries(newSave) >= 1 and Hud.shows(newSave, "auto")
	local company = math.round(friends * Config.friendBonus * 100)
	change(
		incomeLabel,
		`+${format(Rules.income(newSave, friends))}/s{if company > 0 then `  👥 +{company}%` else ""}`
	)
	drawWay(newSave)
	if not old then
		shownCash = newSave.cash
		return
	end
	if newSave.cash < old.cash then -- si è speso: la cifra salta subito
		shownCash = newSave.cash
		Ui.pop(cashLabel, 1.25, 0.3)
	end
	local power: string? -- l'epoca appena completata
	for id in newSave.powers do
		power = if old.powers[id] then power else id
	end
	if newSave.paradoxes > old.paradoxes then
		moment("paradox", `x{1 + Config.paradox.cashBonus * newSave.paradoxes} CASH FOREVER`)
		Hud.toast(`NEW SKY: {Config.paradox.skies[Rules.sky(newSave.paradoxes)].name}!`)
	elseif newSave.rebirths > old.rebirths then
		moment("rebirth", `x{1 + Config.rebirth.cashBonus * newSave.rebirths} CASH FOREVER`)
		local look = Rules.museum(newSave.rebirths)
		if look > Rules.museum(old.rebirths) then
			Hud.toast(`YOUR MUSEUM IS NOW A {Config.museumLooks[look].name}!`)
		end
		Hud.toast("You earned a TIME SEED! Plant it in REBIRTH > TIME TREE")
	elseif Rules.awake(newSave) and not Rules.awake(old) then
		moment("future", "THROW FORWARD IN TIME")
		Hud.toast("THE FUTURE PORTAL IS OPEN! Throw forward in time")
	elseif power then
		moment("power", `{string.upper(Rules.powerText(power))} FOREVER`, power)
		Hud.toast(`{Config.powers[power].name}: {Rules.powerText(power)}, forever!`)
	elseif newSave.force > old.force and mode == "home" then
		Sound.play("sparkle", 1.2)
		Ui.sparks(goalSpot, GOLD)
	elseif newSave.hands > old.hands then
		Flair.collected(GOLD)
		Hud.toast(`You now throw {Rules.hands(newSave)} objects at once!`)
	elseif newSave.bag > old.bag then
		bagGrown(old, newSave)
	end
	local fresh = newSave.lifetime.versions - old.lifetime.versions
	if fresh > 0 then
		Book.fresh += fresh
		local all = #Config.objects * #Config.eras * #Config.marks
		if newSave.lifetime.pages > old.lifetime.pages then
			Hud.toast(`VERSION PAGE COMPLETE! +{math.round((newSave.pageCash - old.pageCash) * 100)}% cash forever`)
			Sound.play("jackpot", 1.2)
			Flair.collected(GOLD)
		elseif newSave.lifetime.versions // 25 > old.lifetime.versions // 25 then -- ogni tanto: a ogni lancio stancherebbe
			Hud.toast(`{newSave.lifetime.versions}/{all} VERSIONS! See them in the BOOK`)
		end
	end
	for _, object in Config.objects do
		local stars = Rules.stars(newSave, object.id)
		if stars > Rules.stars(old, object.id) then
			local bonus = math.round((Rules.starCash(newSave, object.id) - 1) * 100)
			Hud.toast(`{object.name} MASTERY {string.rep("★", stars)} Its creatures earn +{bonus}% forever`)
			Sound.play("jackpot", 1.3)
			Flair.stronger(GOLD)
		end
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

-- Un tocco compra un livello; tenendo premuto ne compra uno dopo l'altro finché bastano i soldi.
local holding: {}?
local heldOn = false -- comprando col dito giù, alzarlo non deve valere un altro tocco
function Hud.buyBag()
	local price = if save and mode == "home" and not Ui.isPanelOpen() then Rules.bagPrice(save) else nil
	if not price then
		return
	elseif Hud.cash() >= price then
		Net.BuyBag:FireServer()
	else
		refuse(bagButton, price)
	end
end
bagButton.Activated:Connect(function()
	if not heldOn then
		Hud.buyBag()
	end
end)
local function presses(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
		or input.KeyCode == Enum.KeyCode.ButtonA
end
bagButton.InputBegan:Connect(function(input)
	if not presses(input) then
		return
	end
	local mine = {}
	holding, heldOn = mine, false
	task.delay(0.45, function()
		while holding == mine and bagButton.BackgroundColor3 == GREEN and mode == "home" do
			heldOn = true
			Hud.buyBag()
			task.wait(0.16)
		end
	end)
end)
bagButton.InputEnded:Connect(function(input)
	if presses(input) then
		holding = nil
	end
end)
function Hud.openBag()
	if save and mode == "home" and not Ui.isPanelOpen() then
		BagPanel.open(save)
	end
end
bagOpen.Activated:Connect(Hud.openBag)
Ui.keycap(bagButton, 0.93, 0.05, 0.16, Enum.KeyCode.ButtonR1, "B")
Ui.keycap(bagOpen, 0.02, 0.05, 0.45, Enum.KeyCode.ButtonL1)

-- Dove portano le frecce del controller partendo da "si cammina": ogni freccia va dalla sua parte dello schermo.
Hud.places = {
	left = book.button,
	up = menu.button,
	right = bagButton,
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
	local now = title(panel, 0.05, 0.18, 0.38, 0.21)
	now.Text = `x{bonus}`
	Ui.symbol(title(panel, 0.43, 0.2, 0.14, 0.16), "▶")
	local later = title(panel, 0.57, 0.16, 0.38, 0.25)
	later.Text, later.TextColor3 = `x{bonus + Config.rebirth.cashBonus}`, GOLD
	local forever = text(panel, 0.05, 0.405, 0.9, 0.07)
	local _, coming = Rules.museum(current.rebirths)
	local left = if coming then coming.from - current.rebirths else 0
	forever.Text = if coming == nil
		then "CASH FOREVER"
		elseif left == 1 then `CASH FOREVER, and your museum becomes a {coming.name}!`
		else `CASH FOREVER.  {left} more rebirths: {coming.name}!`
	forever.TextColor3 = Ui.LIME
	text(panel, 0.05, 0.48, 0.9, 0.096).Text =
		`You start over: cash, force, hourglass, bag and finds go away. Stars and Book powers stay! Sand x{1 + Config.rebirth.sandBonus * (current.rebirths + 1)} and 1 🌱`
	Ui.trailResetNotice(panel, 0.05, 0.58, 0.9, 0.07)
	Ui.bar(panel, 0.05, 0.665, 0.43, 0.115, Ui.PINK)(math.min(found / needed, 1), `{found}/{needed} finds`)
	local seeds = Rules.seeds(current)
	local grove = button(panel, "TimeTree", UDim2.fromScale(0.05, 0.8), UDim2.fromScale(0.205, 0.165), Ui.TEAL)
	Ui.sticker(grove, "icon_tree", "🌳", 0.17, 0.5, 0.79)
	title(grove, 0.32, 0.12, 0.64, 0.72).Text = `TREE{if seeds > 0 then ` ({seeds})` else ""}`
	local twist = button(panel, "Paradox", UDim2.fromScale(0.275, 0.8), UDim2.fromScale(0.205, 0.165), Ui.PURPLE)
	Ui.sticker(twist, "icon_infinity", "♾️", 0.17, 0.5, 0.79)
	title(twist, 0.32, 0.12, 0.64, 0.72).Text =
		`{math.min(current.rebirths, Rules.paradoxNeed(current.paradoxes))}/{Rules.paradoxNeed(current.paradoxes)}`
	twist.Activated:Connect(function()
		Paradox.open(save or current)
	end)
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
	orbs = "icon_luck",
	flips = "icon_reach",
	visitors = "icon_museum",
	fused = "icon_forge",
	voyages = "icon_voyage",
	guardians = "icon_golden",
}
local function questRow(panel: Instance, index: number, quest: Config.Mission, count: number, prize: number)
	local done = count >= quest.goal
	local row = make("Frame", {
		Position = UDim2.fromScale(0.025, 0.14 + (index - 1) * 0.25),
		Size = UDim2.fromScale(0.95, 0.225),
		BackgroundColor3 = Ui.SLATE,
	}, panel)
	round(row, 0.18, 2.5)
	Ui.ramp(row)
	Ui.sticker(row, MISSION_ICONS[quest.id] or "icon_missions", "🎯", 0.05, 0.5, 0.95)
	left(text(row, 0.11, 0.08, 0.56, 0.42)).Text = quest.text
	Ui.bar(row, 0.11, 0.56, 0.56, 0.32, if done then GREEN else Ui.PINK)(
		count / quest.goal,
		if done then "DONE!" else `{count}/{quest.goal}`
	)
	local reward = title(row, 0.7, 0.18, 0.27, 0.64)
	Ui.symbol(reward, if done then "✔" else `+{prize} GOLDEN`)
	reward.TextColor3 = if done then Ui.LIME else GOLD
end

missions.button.Activated:Connect(function()
	if not save then
		return
	end
	local current = save
	local window = Ui.panel("MissionsPanel", "QUESTS", Ui.ORANGE, "icon_missions", "🎯")
	local pages = Profile.tabs(window, { "Daily", "Weekly", "Achievements" }, Ui.ORANGE)
	local panel = pages[1]
	Profile.achievements(pages[3], current)
	seenMissions = missionsDone(current)
	drawMissions(current)
	local remaining = 86400 - workspace:GetServerTimeNow() % 86400
	left(text(panel, 0.03, 0.01, 0.94, 0.105)).Text =
		`New quests and {Rules.dailyGift(current)} golden throws in {remaining // 3600}h {remaining % 3600 // 60}m`
	for index, mission in Rules.missions(current.daily.day) do
		questRow(panel, index, mission, current.daily.counts[mission.id] or 0, Config.daily.reward)
	end
	text(panel, 0.03, 0.885, 0.94, 0.095).Text = `A GOLDEN THROW makes your luck x{Config.goldenLuck}`
	local weekly, time = pages[2], Rules.weekLeft(workspace:GetServerTimeNow())
	left(text(weekly, 0.03, 0.01, 0.94, 0.105)).Text = `New weekly quests in {time // 86400}d {time % 86400 // 3600}h`
	for index, quest in Rules.challenges(current.week.week) do
		questRow(weekly, index, quest, math.min(Rules.weekCount(current, quest.id), quest.goal), Config.week.golden)
	end
	local place, prizes = drawWeek(current), Config.week.prizes
	text(weekly, 0.03, 0.885, 0.94, 0.095).Text = `Most PERFECTs this week: you have {Rules.weekCount(
		current,
		"perfect"
	)}{if place then ` (#{place})` else ""}. #1 wins {prizes[1].golden} golden throws, top {prizes[#prizes].place} win too!`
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
		Position = UDim2.fromScale(0.03, 0.035),
		Size = UDim2.fromScale(0.3, 0.255),
		BackgroundColor3 = WHITE,
		Font = Enum.Font.FredokaOne,
		TextScaled = true,
		TextColor3 = DARK,
		PlaceholderText = "Type a code here",
		PlaceholderColor3 = GREY,
		Text = "",
		ClearTextOnFocus = false,
	}, panel)
	Ui.field(field)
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
	local redeem = button(panel, "Redeem", UDim2.fromScale(0.345, 0.02), UDim2.fromScale(0.16, 0.285), GREEN)
	title(redeem, 0.06, 0.16, 0.88, 0.66).Text = "REDEEM"
	local result = title(panel, 0.52, 0.03, 0.255, 0.265)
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

local function openShop()
	if save then
		ShopPanel.open(save)
	end
end
shop.button.Activated:Connect(openShop)
BagPanel.onShop = openShop

penButton.button.Activated:Connect(function()
	if save then
		PenPanel.open(save, friends)
	end
end)

season.button.Activated:Connect(function()
	if save then
		SeasonPanel.seen = save.season.free + save.season.paid
		SeasonPanel.open(save)
		drawBadges(save)
	end
end)
workshop.button.Activated:Connect(function()
	Workshop.open()
end)
voyage.button.Activated:Connect(Voyage.open)
Voyage.onBack = function(message)
	Hud.toast(message)
end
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
	guestCard.Visible = false
	guest.BackgroundColor3 = if happy then Ui.GREEN else Color3.fromHex(Config.eras[new.era].color)
	for _, dot in guestDots do
		dot.Visible = happy
	end
	guestWish.Text = if happy
		then "You made my day!"
		elseif new.state == "bye" then "Nice museum, bye!"
		else Rules.wishText(new.wish)
	guestPrize.Text = if new.state == "walk"
		then `Gift: ⭐ + {math.round(Config.visitor.gift * (if save then Rules.giftBonus(save) else 1))}s of cash`
		else `+${format(new.paid)}{if happy then ` and {Config.visitor.golden} golden throw!` else ""}`
	guestClock.Text = if happy then `+${format(new.paid)}` else ""
	guestClock.TextColor3 = if happy then Ui.LIME else WHITE
	if guestAt ~= new.from then
		guestAt = new.from
		local info = Config.eras[new.era]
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
	Ui.pop(guest, if happy then 1.35 else 0.4, 0.5)
	if happy and mode == "home" then
		Ui.sparks(guest, GOLD)
	end
end
Visitors.onChange = drawGuest
drawGuest(Rules.readVisit((Effects.plotOf(player.UserId) or workspace):GetAttribute("Visit")))

-- "home" la schermata normale, "aim" solo la mira, "show" solo lo spettacolo.
local aimOpened = 0
function Hud.setMode(new: "home" | "aim" | "show")
	local from = mode
	mode = new
	Hud.aiming = new == "aim"
	aimPanel.Visible = new == "aim"
	autoStop.Visible = Hud.auto and new ~= "home"
	News.setHome(new == "home")
	toastPill.Visible = toasting and not banner.Visible and new == "home"
	nextToast()
	if new == "home" then
		main.Visible = true
		throwSweep()
	end
	if new ~= "home" then
		setDrawer(false)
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
			arrow.Visible = false
			task.delay(0.2, function()
				main.Visible = mode == "home"
			end)
		end
	end
	if new == "home" and from ~= "home" then
		Ui.pop(throwButton, 0.7)
	elseif new == "aim" and save then
		PowerBar.open()
		strikeLabel.Visible = false
		launchLabel.Visible, backButton.Visible = true, true
		tipLabel.TextColor3 = WHITE
		if Rules.firstThrow(save) then
			tipLabel.Text = "FIRST THROW • BIG CRYSTAL OR BETTER!"
			tipLabel.TextColor3 = Ui.GREEN
		elseif Rules.discoveries(save) >= 4 then
			local left = Rules.luckyIn(save)
			tipLabel.Text = if left == 0 or Hud.golden
				then "This throw is LUCKY for sure!"
				else `LUCKY ≤ {left + 1} THROWS  •  ALL GREEN x{Config.orb.perfectSet}`
			tipLabel.TextColor3 = if left == 0 or Hud.golden then Ui.GREEN else WHITE
		else
			tipLabel.Text = "Stop near the top for bigger finds!"
		end
		tipLabel.Visible = true
		Ui.pop(powerLabel, 0.4)
		Ui.pop(launchLabel, 0.4, 0.6)
		pullLabel.Visible, pullText.Visible = false, false
		local opened = os.clock()
		aimOpened = opened
		task.delay(Aim.OPEN, function()
			local current = save
			if aimOpened ~= opened or not Hud.aiming or not current then
				return
			end
			local objectId, _, rare = Hud.pulled()
			local object = Rules.objectById(objectId) :: Config.Object
			local odds = EconomyMath.oddsPercent(Rules.bagOutcomes(current))[objectId] or 100
			local many = if #current.more > 0 then ` +{#current.more}` else ""
			pullLabel.Text = (if rare then `RARE! {object.name}` else object.name) .. many
			pullLabel.TextColor3 = if rare then Ui.PINK else GOLD
			pullText.Text = `{BagPanel.stars(current, objectId)}   {BagPanel.percent(odds)} chance`
			pullLabel.Visible, pullText.Visible = true, true
			Ui.pop(pullText, 0.4, 0.4)
			Ui.letters(pullLabel, "slam")
		end)
	end
end

-- La mira usa la stessa formula del server, inclusi epoca, tappa e bonus del recinto.
local function aimLuck(current: Rules.Save, fraction: number, now: number): (number, number)
	local aim = Rules.aim(Rules.power(current), fraction, Hud.forward, Hud.brake)
	local luck, streak =
		Rules.throwLuck(current, aim, now, Hud.golden and current.golden >= 1, workspace:GetAttribute("ServerLuck"))
	return math.round(luck * 100) / 100, streak
end

-- Il tocco del lancio: la mira si ferma dov'è e mostra il verdetto, finché non parte il volo.
function Hud.strike(pressedAt: number): boolean
	local fraction = Rules.cursor(pressedAt)
	local perfect, frame = fraction >= Config.bar.perfect, fraction >= Config.bar.frame
	Hud.aiming = false
	PowerBar.strike(fraction)
	launchLabel.Visible, backButton.Visible, tipLabel.Visible = false, false, false
	pullLabel.Visible, pullText.Visible = false, false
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
local HINT, hintTill = 6, 0 -- secondi che la guida resta scritta
local function slowDraw(current: Rules.Save, cash: number)
	local now = workspace:GetServerTimeNow()
	local event, active, seconds = Rules.happening(now)
	stars.Text = string.rep("★", event.stars)
	local mended = if active and event.id == "crack" then workspace:GetAttribute("Crack") :: number? else nil
	local beaten = if active and event.id == "guardian" then workspace:GetAttribute("Guardian") :: number? else nil
	eventFill.Size = UDim2.fromScale(beaten or mended or 0, 1)
	eventFill.BackgroundColor3 = if beaten then Ui.PINK else GREEN
	local tells = active and now // 3 % 2 == 1 -- il nome e cosa fare si danno il cambio sulla stessa riga
	eventLabel.Text = if beaten
			and beaten < 1
			and not tells
		then string.format("%d%%", math.floor(beaten * 100))
		elseif beaten and beaten >= 1 then "TIME GUARDIAN BEATEN!"
		elseif mended then if mended >= 1
			then "TIME CRACK CLOSED!"
			else `THROW TO CLOSE THE CRACK! {math.floor(mended * 100)}%`
		elseif tells then string.upper(event.text)
		elseif active then `{event.name}!`
		else `NEXT: {event.name}`
	eventLabel.TextColor3 = if active then Color3.fromHex(event.color):Lerp(WHITE, 0.25) else WHITE
	eventClock.Text = string.format("%d:%02d", seconds // 60, seconds % 60)
	if event == Config.guardianEvent and not active then -- il conto alla rovescia si fa notare
		eventLabel.TextColor3 = Color3.fromHex(event.color):Lerp(WHITE, 0.45)
		if seconds < 10 or seconds % 60 > 59.7 then
			Ui.pop(eventPill, 1.25, 0.25)
		end
	end
	eventPill.BackgroundColor3 = if active then Color3.fromHex(event.color):Lerp(DARK, 0.35) else DARK
	Hud.route = nil
	local words, target = hint(current, cash)
	words = string.upper(words)
	if hintLabel.Text ~= words then
		hintLabel.Text, hintTill = words, now + HINT
	end
	if target and target:IsDescendantOf(drawer) and not drawer.Visible then
		target = menu.button -- il tasto giusto è nel cassetto: prima si apre
	end
	hintTarget = if target and target.Visible and not Hud.coached and Ui.seen(target) then target else nil
	-- un messaggio alla volta, e solo per un po': dopo basta la freccia
	hintLabel.Visible = not drawer.Visible
		and not Hud.coached
		and not toasting
		and (now < hintTill or Rules.discoveries(current) == 0)
	if visit and visit.state == "walk" then
		local left = math.max(visit.till - now, 0)
		guestClock.Text = string.format("%d:%02d", left // 60, left % 60)
		local share = left / math.max(visit.till - visit.from, 1)
		for index, dot in guestDots do
			dot.Visible = index <= math.ceil(share * GUEST_DOTS)
		end
	end
	arrow.Visible = not drawer.Visible and hintTarget ~= nil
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
	local bagCost = Rules.bagPrice(save)
	local ready = bagCost ~= nil and cash >= bagCost
	bagButton.BackgroundColor3 = if ready then GREEN elseif bagCost then GREY else Ui.BLUE
	if time > nextSlow then
		nextSlow = time + 0.25
		slowDraw(save, cash)
	end
	if hintTarget then
		local at, size = hintTarget.AbsolutePosition - gui.AbsolutePosition, hintTarget.AbsoluteSize
		local bounce = if calm then 0 else math.abs(math.sin(time * 5)) * arrow.AbsoluteSize.Y * 0.3
		local gap = arrow.AbsoluteSize.Y * 0.42 + bounce
		local center = at + size / 2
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
	if turnBag then
		turnBag()
	end
	bagIcon.Rotation = if ready then math.sin(time * 9) * 6 * math.max(0, math.sin(time * 1.6)) else 0 -- chiama, non insiste
	train.icon.Rotation = math.sin(time * 10) * 10 * math.max(0, math.sin(time * 2))
	throwIcon.Rotation = math.sin(time * 2.6) * 9
	throwIcon.Position = UDim2.fromScale(0.16, 0.49 + math.sin(time * 5.2) * 0.04)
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
