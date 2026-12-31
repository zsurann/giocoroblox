--!strict
-- L'interfaccia. Mostra lo stato e avvisa quando si preme qualcosa; non decide nulla.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local Aim = require(script.Parent.Aim)
local Away = require(script.Parent.Away)
local Boards = require(script.Parent.Boards)
local BagPanel = require(script.Parent.BagPanel)
local OwnerPanel = require(script.Parent.OwnerPanel)
local Offers = require(script.Parent.Offers)
local Gifts = require(script.Parent.Gifts)
local Wheel = require(script.Parent.Wheel)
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
local TILE = Color3.fromHex("5B6CFF") -- le caselle del MENU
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

-- Il centro dello schermo resta sempre libero. In alto una riga sola: l'avviso del momento, il consiglio, oppure l'evento (drawTop).
local ROW = UDim2.fromScale(0.36, 0.07)
local top = group("Event", Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.012), ROW, UDim2.fromScale(0, -0.4))
local eventPill = pill(top, 0, 0, 1, 1)
local eventFill = pill(eventPill, 0, 0, 0, 1) -- quanto manca a finire l'impresa di tutti
local eventLabel = title(eventPill, 0.04, 0.14, 0.73, 0.72)
local eventClock = text(eventPill, 0.8, 0.18, 0.16, 0.64)
local hintLabel = title(top, 0, 0.05, 1, 0.9)
local toastPill = pill(gui, 0.5 - ROW.X.Scale / 2, 0.012, ROW.X.Scale, ROW.Y.Scale)
toastPill.Name = "Toast"
toastPill.Visible = false
toastPill.ZIndex = 9
local toastLabel = text(toastPill, 0.04, 0.12, 0.92, 0.76)
toastLabel.TextColor3 = GOLD

-- La mira: la barra, TAP! sotto, CANCEL piccolo nell'angolo, e un tocco ovunque per lanciare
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
local strikeLabel = title(aimPanel, 0.06, 0.4, 0.6, 0.2)
strikeLabel.ZIndex = 3
local launchLabel = title(aimPanel, 0.68, 0.885, 0.24, 0.11)
local backButton = button(aimPanel, "Back", UDim2.fromScale(0.01, 0.91), UDim2.fromScale(0.11, 0.075), Ui.RED)
title(backButton, 0.08, 0.2, 0.84, 0.56).Text = "CANCEL"
PowerBar.mount(aimPanel)

-- In basso al centro il lancio: THROW con la rete che sporge, AUTO, e quando servono la Clessidra e il lancio d'oro.
-- Tutte le misure sono in proporzione al gruppo: uguale su telefono, tablet e PC.
local dock = group(
	"Dock",
	Vector2.new(0.5, 1),
	UDim2.fromScale(0.5, 0.985),
	UDim2.fromScale(0.61, 0.15),
	UDim2.fromScale(0, 0.5),
	7
)
local launch =
	require(script.Parent.ThrowButton)(dock, "Throw", UDim2.fromScale(0.255, -0.06), UDim2.fromScale(0.49, 1.06))
local throwButton = launch.button
local throwSweep = Ui.sweep(throwButton, 0.2)
launch.draw(1, false, false)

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
	caption: string,
	card: boolean?
): Square
	local instance = (if card then Ui.card else button)(
		parent,
		name,
		UDim2.fromScale(x, y),
		UDim2.fromScale(w, h),
		color
	)
	local holder = Ui.sticker(instance, picture, emoji, 0.5, 0.33, 0.78)
	local label = title(instance, 0.05, 0.64, 0.9, 0.26)
	label.Text = caption
	label.ZIndex = 4
	return { button = instance, icon = holder, caption = label }
end
local train = square(dock, "Train", 0.095, 0.03, 0.135, 0.945, Ui.TEAL, "icon_train", "⏳", "TRAIN")
local auto = square(dock, "Auto", 0.77, 0.03, 0.109, 0.763, Ui.BLUE, "icon_auto", "🔄", "AUTO")
local golden = square(dock, "Golden", 0.892, 0.03, 0.109, 0.763, PURPLE, "icon_golden", "⭐", "GOLDEN")
train.button.Visible = false
golden.button.Visible = false
auto.button.Visible = false
local setGoldenCount = Ui.badge(golden.button)
-- Durante la mira e lo spettacolo AUTO resta a destra, sotto la fortuna del viaggio, per spegnerlo quando si vuole
local autoStop: TextButton = button(gui, "AutoStop", UDim2.fromScale(0.902, 0.23), UDim2.fromScale(0.09, 0.16), Ui.RED)
make("UIAspectRatioConstraint", {}, autoStop)
autoStop.Visible = false
autoStop.ZIndex = 12
local autoStopIcon = Ui.sticker(autoStop, "icon_auto", "🔄", 0.5, 0.33, 0.78)
local autoStopText = title(autoStop, 0.05, 0.64, 0.9, 0.26)
autoStopText.Text, autoStopText.ZIndex = "STOP", 4

-- La guida: una freccia che rimbalza verso il tasto giusto
local arrow = title(main, 0, 0, 0.08, 0.11)
Ui.symbol(arrow, "▼")
arrow.AnchorPoint = Vector2.new(0.5, 0.5)
arrow.ZIndex = 8

local function showKeys()
	local input = UserInputService.PreferredInput
	launchLabel.Text = if input == Enum.PreferredInput.KeyboardAndMouse
		then "CLICK!"
		elseif Ui.pad() then "PRESS!"
		else "TAP!"
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(showKeys)
showKeys()
Ui.keycap(launchLabel, 0.04, 0.5, 0.9, Enum.KeyCode.ButtonR2)
Ui.keycap(backButton, 1, 0.1, 0.7, Enum.KeyCode.ButtonB)
Ui.keycap(autoStop, 0.02, 0.98, 0.5, Enum.KeyCode.ButtonB)
Ui.keycap(auto.button, 0.12, 0.13, 0.32, Enum.KeyCode.ButtonL2)
Ui.keycap(golden.button, 0.12, 0.13, 0.32, Enum.KeyCode.ButtonY, "G")
Ui.keycap(train.button, 0.12, 0.13, 0.32, Enum.KeyCode.DPadDown, "R")

-- A sinistra due colonne: negozio, libro, creature, regali e MENU, che tiene in un cassetto tutto il resto
local column = group(
	"Column",
	Vector2.zero,
	UDim2.fromScale(0.01, 0.17),
	UDim2.fromScale(0.15, 0.46),
	UDim2.fromScale(-0.3, 0),
	0.66
)
-- Un quadrato della colonna: fondo sfumato con la trama, icona che sporge in alto, parola col bordo grosso.
local function side(name: string, color: Color3, picture: string, emoji: string, caption: string): Square
	local made = square(column, name, 0, 0, 0.48, 0.317, color, picture, emoji, caption)
	Ui.ramp(made.button)
	Ui.art(made.button, "sand", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
	made.icon.Position, made.icon.Size = UDim2.fromScale(0.5, 0.29), UDim2.fromScale(0.86, 0.86)
	made.caption.Position, made.caption.Size = UDim2.fromScale(0.01, 0.66), UDim2.fromScale(0.98, 0.32)
	Ui.thickness(made.caption:FindFirstChildOfClass("UIStroke") :: UIStroke, 2.4)
	return made
end
-- La ruota della fortuna è la prima in alto a sinistra: sempre in vista, con il giro pronto o quanto manca.
local wheel = side("WheelIcon", PURPLE, "icon_star", "", "")
wheel.icon.Visible = false
local wheelButton, wheelClock = wheel.button, wheel.caption
Wheel.icon(wheelButton)
local wheelArt = wheelButton:GetChildren()[#wheelButton:GetChildren()] :: Frame
wheelArt.Position, wheelArt.Size = UDim2.fromScale(0.5, 0.33), UDim2.fromScale(0.74, 0.74)
wheelClock.Name = "WheelClock"
local setWheelBadge = Ui.badge(wheelButton)
local shop = side("PassShop", Ui.PINK, "icon_shop", "👑", "SHOP")
local book = side("Book", Ui.BLUE, "icon_book", "📖", "BOOK")
local penButton = side("PenButton", Ui.TEAL, "icon_pets", "🐾", "PETS")
local gift = side("Gifts", PURPLE, "icon_gift", "🎁", "GIFTS")
gift.caption.Name = "GiftClock"
local menu = side("Menu", TILE, "icon_menu", "☰", "MENU")
-- Due per riga, senza buchi per quelli non ancora arrivati
local function lay()
	local place = 0
	for _, item in { wheel, shop, book, penButton, gift, menu } do
		if item.button.Visible then
			item.button.Position = UDim2.fromScale(0.24 + place % 2 * 0.52, 0.1585 + place // 2 * 0.341)
			place += 1
		end
	end
end
lay()
-- Le promozioni accese stanno a destra della colonna: partono da una guida invisibile nella sua metà.
Offers.start(make("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.56, 0.345), -- dalla seconda riga: accanto alla prima passano gli avvisi
	Size = UDim2.fromScale(0.45, 1),
}, column))
-- A destra, sopra il tasto di salto dei telefoni: il visitatore.
local belt = group(
	"Belt",
	Vector2.new(1, 0),
	UDim2.fromScale(0.99, 0.11),
	UDim2.fromScale(0.16, 0.54),
	UDim2.fromScale(0.3, 0),
	0.44
)
local over: Frame = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 25 }, gui) -- sopra anche alla carta del reperto
Ui.screen(over)
local shade: TextButton = make("TextButton", {
	Text = "",
	Selectable = false,
	AutoButtonColor = false,
	Position = UDim2.fromScale(-0.5, -0.5), -- anche i bordi fuori dall'area sicura
	Size = UDim2.fromScale(2, 2),
	BackgroundColor3 = Ui.DARK,
	BackgroundTransparency = 0.32,
	Visible = false,
	ZIndex = 19,
}, over)
local drawer: Frame = make("Frame", {
	Name = "Drawer",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.83, 0.8),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 20,
	Active = true,
}, over)
local SHAPE, MOST = 1.75, 8 -- quanto è largo il cassetto, quante caselle per pagina
local cross = Ui.shell(drawer, "MENU", PURPLE, "icon_menu", "☰", SHAPE)
cross.Name = "CloseMenu"
make("TextButton", { -- un tocco nel vuoto del cassetto si ferma qui: se no arriva allo sfondo e lo chiude
	Text = "",
	Selectable = false,
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 0,
}, drawer)
local pages: { Frame } = {}
for index = 1, 2 do
	pages[index] = make("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.04, 0.21),
		Size = UDim2.fromScale(0.92, 0.74),
		Visible = index == 1,
	}, drawer)
	make("UIGridLayout", {
		FillDirectionMaxCells = 4,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		CellSize = UDim2.fromScale(0.47 * 0.74 / 0.92 / SHAPE, 0.47),
		CellPadding = UDim2.fromScale(0.025, 0.06),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, pages[index])
end
local shelf, second = pages[1], pages[2]
local more = square(shelf, "More", 0, 0, 0.23, 0.46, Ui.GREY, "icon_plus", "+", "MORE", true)
more.button.LayoutOrder = 100
local function turnDrawer(on: boolean)
	shelf.Visible, second.Visible = not on, on
	more.button.Parent = if on then second else shelf
	more.caption.Text = if on then "BACK" else "MORE"
end
more.button.Activated:Connect(function()
	turnDrawer(shelf.Visible)
end)
-- In ordine d'uso: se sono più di MOST gli ultimi passano dietro MORE.
local function arrange()
	local items: { GuiButton } = {}
	for _, page in pages do
		for _, item in page:GetChildren() do
			if item:IsA("GuiButton") and item.Visible and item ~= more.button then
				table.insert(items, item)
			end
		end
	end
	table.sort(items, function(a: GuiButton, b: GuiButton)
		return a.LayoutOrder < b.LayoutOrder
	end)
	more.button.Visible = #items > MOST
	for index, item in items do
		item.Parent = if #items > MOST and index >= MOST then second else shelf
	end
end
local function setDrawer(open: boolean)
	if open == drawer.Visible then
		return
	end
	drawer.Visible, shade.Visible = open, open
	if open then
		GuiService.TouchControlsEnabled = false -- come Ui.panel
		Hud.setAuto(false)
		turnDrawer(false)
		arrange()
		if not Ui.calm() then
			-- arriva dal fondo come le altre finestre
			Ui.pop(drawer, 0.55, 0.34)
			drawer.Rotation = -5
			Ui.tween(drawer, 0.34, Enum.EasingStyle.Back, { Rotation = 0 })
		end
		Ui.window, Ui.back =
			drawer, function() -- con il controller è una finestra: ci si resta dentro e B la chiude
				setDrawer(false)
			end
	elseif Ui.window == drawer then
		Ui.window, Ui.back = nil, nil
		GuiService.TouchControlsEnabled = true
	end
end
shade.Activated:Connect(function()
	Sound.play("close")
end)
for _, control in { cross, shade } do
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
	local made = square(shelf, name, 0, 0, 0.23, 0.46, color, picture, emoji, caption, true)
	made.button.LayoutOrder = drawn
	made.button.Activated:Connect(function() -- scelto: il cassetto lascia il posto
		setDrawer(false)
	end)
	return made
end
local missions = inside("Missions", Ui.RED, "icon_missions", "🎯", "QUESTS")
local net = inside("BagOpen", Ui.BLUE, "net", "", "TREASURES")
local rebirth = inside("Rebirth", Ui.PINK, "icon_rebirth", "🌀", "REBIRTH")
local trade = inside("TradeButton", Color3.fromHex("D98E04"), "icon_trade", "🤝", "TRADE")
local workshop = inside("Workshop", PURPLE, "icon_forge", "⚒️", "FORGE")
local voyage = inside("Voyage", Ui.TEAL, "icon_voyage", "🎈", "EXPLORE")
local settings = inside("Settings", TILE, "icon_train", "⏳", "SETTINGS") -- niente ingranaggi
local floors = inside("Floors", Color3.fromHex("2F9E44"), "icon_lift", "🛗", "FLOORS")
for _, later in { penButton, gift, missions, floors, workshop, voyage } do
	later.button.Visible = false
end
local function showOwner()
	if (player:GetAttribute("Owner") or player:GetAttribute("Admin")) and not drawer:FindFirstChild("Owner", true) then
		menu.button.Visible = true
		local entry = inside("Owner", Ui.GREY, "icon_owner", "👑", "OWNER")
		entry.button.AutoLocalize = false
		entry.button.Activated:Connect(OwnerPanel.open)
	end
end
player:GetAttributeChangedSignal("Owner"):Connect(showOwner)
player:GetAttributeChangedSignal("Admin"):Connect(showOwner)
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
local setGiftBadge = Ui.badge(gift.button)
local setMissionBadge, setRebirthBadge = alert(missions), alert(rebirth)
local setForgeBadge, setVoyageBadge = alert(workshop), alert(voyage)
local setRebirthBar = Ui.bar(rebirth.button, 0.08, 0.92, 0.84, 0.1, GREEN)

-- Nell'angolo in alto a destra il traguardo: fin dove arriva un PERFECT. Si tocca per scegliere l'epoca da non superare (il freno).
local goalSpot = group(
	"Goal",
	Vector2.new(1, 0),
	UDim2.fromScale(0.99, 0.012),
	UDim2.fromScale(0.17, 0.082),
	UDim2.fromScale(0.3, 0)
)
local brakeButton = button(goalSpot, "Brake", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), DARK)
local brakeText = title(brakeButton, 0.23, 0.2, 0.72, 0.56)
local brakeMark = {
	free = Ui.sticker(brakeButton, "icon_target", "🎯", 0.12, 0.46, 0.76),
	stop = Ui.sticker(brakeButton, "icon_stop", "🛑", 0.12, 0.46, 0.76),
}

-- Accanto ai regali il visitatore del proprio museo: solo la faccia e il tempo che resta. Cosa vorrebbe si legge toccandolo.
local GUEST_DOTS = 12
local guest: TextButton = make("TextButton", {
	Name = "Guest",
	Text = "",
	AutoButtonColor = false,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(-0.14, 0.04),
	Size = UDim2.fromScale(0.22, 0.22),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundColor3 = Ui.BLUE,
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

-- I conti: in basso a sinistra; sui telefoni lì c'è il joystick, e stanno accanto all'ultima riga della colonna
local stats = group(
	"Stats",
	Vector2.new(0, 1),
	UDim2.fromScale(0.01, 0.985),
	UDim2.fromScale(0.2, 0.185),
	UDim2.fromScale(-0.4, 0),
	2.1
)
-- Su uno schermo basso gli stessi gruppi, più grandi: ogni tasto resta comodo per un dito.
Ui.fit(function(phone)
	local function put(frame: GuiObject, small: UDim2, large: UDim2)
		frame.Size = if phone then small else large
	end
	local size = UDim2.fromScale
	put(dock, size(0.68, 0.27), size(0.61, 0.15))
	put(belt, size(0.18, 0.56), size(0.16, 0.54))
	put(column, size(0.18, 0.66), size(0.15, 0.46))
	put(goalSpot, size(0.21, 0.135), size(0.17, 0.082))
	put(stats, size(0.2, 0.19), size(0.2, 0.185))
	put(drawer, size(0.92, 0.96), size(0.83, 0.8))
	put(backButton, size(0.13, 0.14), size(0.11, 0.075))
	backButton.Position = size(0.01 + backButton.Size.X.Scale / 2, 0.98 - backButton.Size.Y.Scale / 2)
	for _, bar in { top, toastPill } :: { GuiObject } do
		put(bar, size(0.43, 0.1), ROW)
	end
	toastPill.AnchorPoint = Vector2.zero -- Ui.pop lo sposta al centro: senza, ruotando lo schermo la targhetta scivola
	toastPill.Position = size(0.5 - toastPill.Size.X.Scale / 2, 0.012 + Ui.topRoom)
	for frame, spot in
		{
			[belt] = size(0.99, if phone then 0.165 else 0.11),
			[column] = size(0.01, if phone then 0.04 else 0.17),
			[stats] = if phone
				then size(0.2, 0.7) -- a destra della terza riga di tasti: sotto c'è il joystick
				elseif UserInputService.TouchEnabled then size(0.108, 0.69) -- anche il tablet ha lì il joystick
				else size(0.01, 0.985),
		}
	do
		for _, each in groups do
			if each.frame == frame then
				each.home, each.away = spot, spot + each.away - each.home
				frame.Position = if mode == "home" then each.home else each.away
			end
		end
	end
end)
local function stat(y: number, h: number, picture: string, emoji: string, color: Color3): TextLabel
	Ui.sticker(stats, picture, emoji, 0.09, y + h / 2, h)
	local label = left(title(stats, 0.2, y + h * 0.08, 0.8, h * 0.84))
	label.TextColor3 = color
	return label
end
local forceLabel = stat(0, 0.34, "icon_power", "💪", Color3.fromHex("FFB25C"))
local cashLabel = stat(0.35, 0.4, "icon_cash", "💵", Ui.LIME)
local incomeLabel = left(text(stats, 0.2, 0.77, 0.8, 0.22))
incomeLabel.TextColor3 = GOLD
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
local shownCash = 0 -- la cifra a schermo rincorre quella vera
local seenMissions = 0 -- missioni finite già viste nella finestra
local missionDay = 0
local shownBadges = 0

function Hud.cash(): number
	return if save then save.cash + Rules.income(save, friends) * Rules.live.cash * (os.clock() - receivedAt) else 0
end

-- La riga in alto dice una cosa sola: prima l'avviso, poi il consiglio, poi l'evento.
local eventOpen, hinting = false, false
local drawTop: () -> ()

-- Gli avvisi compaiono uno alla volta e solo a casa: la mira e lo spettacolo restano puliti.
type Toast = { message: string, kind: string? }
local toasts: { Toast } = {}
local toasting, waitingToast = false, false
local banner: Frame =
	make("Frame", { Position = UDim2.fromScale(0.24, 0.012), Size = UDim2.fromScale(0.52, 0.096) }, gui)
banner.Name, banner.Visible, banner.ZIndex = "OwnerBanner", false, 10
banner.BackgroundColor3, banner.BackgroundTransparency = Ui.NIGHT, 0
Ui.round(banner, 0.5, 3)
Ui.sticker(banner, "icon_owner", "👑", 0.054, 0.44, 1.16).Rotation = -12
local bannerText = title(banner, 0.12, 0.13, 0.82, 0.74)
bannerText.TextColor3, bannerText.ZIndex = GOLD, 3
local bannerScale: UIScale = make("UIScale", {}, banner)
-- TIME CHAOS prende la riga più in alto: avvisi, consigli ed eventi scendono di `room`, e poi risalgono.
function Hud.makeRoom(room: number)
	if room == Ui.topRoom then
		return
	end
	local move = UDim2.fromScale(0, room - Ui.topRoom)
	Ui.topRoom = room
	toastPill.Position += move
	banner.Position += move
	for _, each in groups do
		if each.frame == top then
			each.home += move
			top.Position = if mode == "home" then each.home else each.away
		end
	end
end
local function nextToast()
	if toasting or mode ~= "home" or #toasts == 0 or News.busy() then
		return
	end
	local item = toasts[1]
	if
		Ui.staged
		or item.kind
			and (not player:GetAttribute("Loaded") or player.PlayerGui:FindFirstChild("Loading") or Ui.window)
	then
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
	end
	drawTop()
	task.delay(if item.kind then 4 else 2.2, function()
		toasting, toastPill.Visible, banner.Visible = false, false, false
		bannerScale.Scale = 1
		nextToast()
		drawTop()
	end)
end

function drawTop()
	local busy = toasting or News.busy()
	hintLabel.Visible = hinting and not busy
	eventPill.Visible = eventOpen and not busy and not hinting and not Hud.coached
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
-- La prossima clessidra o la prossima scia, se bastano i soldi: le frecce per terra portano alla sua bancarella.
Hud.route = nil :: ("hourglass" | "trail")?
local told: { [string]: boolean } = {} -- l'avviso si dà una volta sola per ogni merce
local function upgrade(current: Rules.Save, cash: number)
	Hud.route = nil
	local glass = Config.hourglasses[current.hourglass + 1]
	local trail = Config.styles.trail[Rules.bestTrail(current) + 1]
	local id: string?, words = nil, ""
	if glass and cash >= glass.price then
		Hud.route, id, words = "hourglass", glass.id, "NEW HOURGLASS: FOLLOW THE ARROWS!"
	elseif trail and cash >= (trail.price or math.huge) then
		Hud.route, id, words = "trail", trail.id, "NEW TRAIL: FOLLOW THE ARROWS!"
	end
	if id and not told[id] and not Hud.coached then
		told[id] = true
		Hud.toast(words)
	end
end
local trainedForce, trainedThrows = 0, 0 -- la forza e i lanci all'ultimo allenamento

-- Appena tornati da un lancio: quanto mancava all'epoca dopo. La stessa frase non si ripete di fila.
local nearTold = ""
function Hud.near(era: number, perfect: boolean)
	local near = save and not Hud.brake and not Hud.coached and Rules.near(save, era, perfect)
	if not save or not near then
		return
	end
	local name = Rules.eraName(save, era + 1)
	local words = if near == true
		then `A PERFECT reaches {name}!`
		else `{math.max(1, math.ceil(near :: number * 100))}% more FORCE to reach {name}!`
	if words ~= nearTold then
		nearTold = words
		Hud.toast(words)
	end
end

-- Quanto ha reso il museo da spento: poco è un avviso, il resto una finestra (Hud.greetWheel).
Hud.earnedAway = nil :: number?
function Hud.welcome(earned: number)
	if save and earned >= Rules.income(save, 0) * Config.offline.window then
		Hud.earnedAway = earned
	else
		Hud.toast(`Your museum earned ${format(earned)} while you were away!`)
	end
end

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
		return "TRAIN to throw further!", train.button
	end
	if Hud.route then
		return "", nil -- ci pensano le frecce per terra
	end
	if Rules.discoveries(current) > #current.pen and PenPanel.better(current) then
		return "PEN: tap EQUIP BEST for more cash!", penButton.button
	end
	local room = Rules.slotPrice(current)
	if room and cash >= room and #current.pen >= Rules.slots(current) then
		return "You can buy a new PEN SLOT!", penButton.button
	end
	local hand = Rules.handPrice(current)
	if hand and cash >= hand then
		return `TREASURES: catch {current.hands + 1} at once!`, net.button
	end
	if current.lifetime.throws - trainedThrows >= 4 then
		local goalForce, era, stage = Rules.nextStage(Rules.power(current))
		if goalForce then
			return `TRAIN to reach {Goal.name(current, era, stage)}!`, train.button
		end
	end
	for era = Hud.brake or Rules.farthest(current), 1, -1 do
		for _, object in Config.objects do
			if not current.finds[Rules.key(object.id, Config.eras[era].id)] then
				local last = Rules.eraFinds(current, era) % Config.set.every == Config.set.every - 1
				local prize = if last then ` = x{Config.set.bonus} cash!` else ""
				return `Not found yet: {object.name} + {Config.eras[era].name}{prize}`, nil
			end
		end
	end
	return "Stop at the very top for bigger pets!", nil
end

-- Quante creature si pescano insieme: un bollo sul tasto THROW, solo se sono più di una.
local setHands: (number) -> ()
do
	local stamp: Frame = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.052, 0.12),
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

local shownForm = 0
local function drawNet(current: Rules.Save)
	local form = Rules.netLook(current)
	if form ~= shownForm then -- la rete sporge anche dal tasto THROW: è lei che si lancia
		local was = shownForm
		shownForm = form
		Ui.net(net.icon, Color3.fromHex(Config.nets[form].color))
		Ui.pop(net.icon, 0.3)
		if not Ui.calm() then
			Ui.pop(launch.icon, 0.3)
		end
		if was > 0 and form > was then -- cresciuta da sola: si festeggia con il proprio tesoro più raro
			Sound.play("found")
			Flair.packed(Config.objects[Rules.parse(current.bestKey) or 1].id, was, form)
			Hud.toast("YOUR NET HAS A NEW LOOK!")
		end
	end
	setHands(Rules.hands(current))
	BagPanel.update(current)
end

-- I tasti compaiono uno alla volta (Config.unlocks), e chi arriva si fa notare. "AllButtons": la versione di confronto, tutti subito.
function Hud.shows(current: Rules.Save, name: string): boolean
	return name == "menu"
			and (current.allAges or player:GetAttribute("Owner") == true or player:GetAttribute("Admin") == true)
		or player:GetAttribute("AllButtons") == true
		or Rules.open(current, name)
end
local drawOpen: (Rules.Save) -> ()
do
	local met: { [string]: boolean }?
	drawOpen = function(current)
		local spots: { [string]: GuiObject } = {
			event = eventPill,
			book = book.button,
			shop = shop.button,
			menu = menu.button,
		}
		local before, open: { [string]: boolean } = met, {}
		for name, spot in spots do
			open[name] = Hud.shows(current, name)
			if name ~= "event" then
				spot.Visible = open[name]
			end
			if before and open[name] and not before[name] then
				Sound.play("era", 1, 0.8)
				task.delay(0.7, function() -- dopo che i gruppi sono rientrati dai bordi
					Ui.pop(spot, 0.3, 0.6)
					Ui.sparks(spot, GOLD)
				end)
			end
		end
		eventOpen = open.event
		met = open
	end
end

local function drawGolden(current: Rules.Save)
	Hud.golden = Hud.golden and current.golden >= 1
	golden.button.Visible = current.golden >= 1 and Hud.shows(current, "golden")
	golden.button.BackgroundColor3 = if Hud.golden then GREEN else PURPLE
	golden.caption.Text = if Hud.golden then "ON!" else "GOLDEN"
	setGoldenCount(tostring(current.golden))
	launch.draw(shownForm, Hud.golden, mode == "home")
end

function Hud.toggleGolden()
	if save and save.golden >= 1 and golden.button.Visible and mode == "home" and not Ui.isPanelOpen() then
		Hud.golden = not Hud.golden
		drawGolden(save)
		if Hud.golden then
			Sound.play("sparkle", 1.2)
			Overlay.flash(GOLD, 0.3, 0.35)
			if not Ui.calm() then
				Ui.pop(throwButton, 0.8)
			end
		end
	end
end
golden.button.Activated:Connect(Hud.toggleGolden)

-- AUTO: si accende sul tasto; si spegne toccandolo, aprendo una finestra o cominciando uno scambio.
function Hud.setAuto(on: boolean)
	Hud.auto = on
	auto.button.BackgroundColor3 = if on then GREEN else Ui.BLUE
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
News.onShow = function(shown) -- lo striscione sta dove ci sono gli avvisi: uno alla volta
	top.Visible = not shown
	nextToast()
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

-- GIFTS dice sempre la verità: CLAIM! se c'è qualcosa di pronto, altrimenti quanto manca al prossimo regalo.
local function drawGift(current: Rules.Save)
	local ready, seconds = Gifts.ready(current), Gifts.wait(current)
	setGiftBadge(if ready > 0 then tostring(ready) else "")
	gift.button.BackgroundColor3 = if ready > 0 then GOLD else PURPLE
	gift.caption.Text = if ready > 0
		then "CLAIM!"
		elseif seconds then string.format("%d:%02d", seconds // 60, seconds % 60)
		else "GIFTS"
end

local function drawWheel()
	if not save then
		return
	end
	local now = math.floor(workspace:GetServerTimeNow())
	local spins = Rules.spins(save, now)
	wheelClock.Text = if spins > 0 then "SPIN!" else Wheel.clock(Rules.spinWait(save, now))
	wheelClock.TextColor3 = if spins > 0 then GOLD else WHITE
	setWheelBadge(if spins > 0 then tostring(spins) else "")
end
task.spawn(function()
	while true do
		task.wait(1)
		drawWheel()
	end
end)

local function drawMissions(current: Rules.Save)
	local ready = 0
	for _, item in Config.achievements do
		if not current.claimed[item.id] and Rules.progress(current, item) >= item.goal then
			ready += 1
		end
	end
	missions.button.Visible = current.lifetime.discoveries >= 1 or ready > 0 or current.rebirths > 0
	gift.button.Visible = current.lifetime.throws >= Config.unlocks.shop or current.rebirths > 0
	drawGift(current)
	lay()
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
	lay()
	setPenBadge(if PenPanel.better(current) then "!" else "")
	local settled = current.rebirths >= 1 or Rules.discoveries(current) >= 4
	net.button.Visible = Hud.shows(current, "bag")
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
	rebirth.button.BackgroundColor3 = if share >= 1 then GREEN else TILE
end

-- Dove portano le frecce del controller partendo da "si cammina": ogni freccia va dalla sua parte dello schermo.
Hud.places = {
	left = book.button,
	up = menu.button,
	right = throwButton, -- o il traguardo, quando c'è (drawGoal)
	down = throwButton, -- o TRAIN, quando c'è (drawTrain)
	center = throwButton,
} :: { [string]: GuiObject }

-- TRAIN si vede solo quando conviene: la prima volta, nel tutorial, e dopo un po' di lanci con la stessa forza.
local function drawTrain(current: Rules.Save)
	local stale = current.lifetime.throws - trainedThrows >= 4 and Rules.nextStage(Rules.power(current)) ~= nil
	train.button.Visible = Rules.discoveries(current) >= 1
		and (current.force == 0 or Rules.lesson(current) == 2 or stale)
	Hud.places.down = if train.button.Visible then train.button else throwButton
end

-- Il traguardo e il freno: compaiono quando le prime creature hanno spiegato a cosa servono.
local function drawGoal(current: Rules.Save)
	local power, farthest = Rules.power(current), Rules.farthest(current)
	if Hud.brake and Hud.brake >= farthest then
		Hud.brake = nil
	end
	local aim = Rules.aim(power, Config.bar.perfect, Hud.brake)
	brakeText.Text = Goal.name(current, aim.era, aim.stage)
	brakeText.TextColor3 = Goal.color(current, aim.era):Lerp(WHITE, 0.35)
	brakeMark.free.Visible, brakeMark.stop.Visible = not Hud.brake, Hud.brake ~= nil
	brakeButton.Visible = farthest > 1 and Hud.shows(current, "goal")
	Hud.places.right = if brakeButton.Visible then brakeButton else throwButton
	change(forceLabel, format(power))
end

brakeButton.Activated:Connect(function()
	Sound.play("gear")
	if save then
		Brake.open(save, Hud.brake, function(era)
			Hud.brake = era
			if save then
				drawGoal(save)
			end
			Ui.pop(brakeButton, 1.15, 0.35)
			Ui.sparks(brakeButton, if era then Color3.fromHex(Config.eras[era].color) else GREEN)
		end)
	end
end)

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
	drawNet(newSave)
	drawGolden(newSave)
	drawMissions(newSave)
	Profile.update(newSave, drawRank(newSave))
	for era in Config.eras do
		Effects.setBonus[era] = Rules.setBonus(Rules.eraFinds(newSave, era))
	end
	Book.learn(newSave)
	News.save = newSave
	if old then
		for key in newSave.finds do
			if not old.finds[key] then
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
	Gifts.update(newSave)
	Wheel.update(newSave)
	drawWheel()
	Tree.update(newSave)
	auto.button.Visible = Rules.discoveries(newSave) >= 1 and Hud.shows(newSave, "auto")
	change(incomeLabel, `+${format(Rules.income(newSave, friends) * Rules.live.cash)}/s`)
	drawGoal(newSave)
	drawTrain(newSave)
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
	elseif Rules.crossed(newSave) and not Rules.crossed(old) then
		moment("future", "YOU REACHED THE FUTURE")
	elseif power then
		moment("power", `{string.upper(Rules.powerText(power))} FOREVER`, power)
		Hud.toast(`{Config.powers[power].name}: {Rules.powerText(power)}, forever!`)
	elseif newSave.force > old.force and mode == "home" then
		Sound.play("sparkle", 1.2)
		Ui.sparks(brakeButton, GOLD)
	elseif newSave.hands > old.hands then
		Flair.collected(GOLD)
		Hud.toast(`You now catch {Rules.hands(newSave)} at once!`)
	end
	local fresh = newSave.lifetime.versions - old.lifetime.versions
	if fresh > 0 then
		Book.fresh += fresh
		local all = #Config.objects * (if Rules.crossed(newSave) then #Config.eras else Config.past) * #Config.marks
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
			Hud.toast(`{object.name} MASTERY {string.rep("★", stars)} Its pets earn +{bonus}% forever`)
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
function Hud.openBag()
	if save and mode == "home" and not Ui.isPanelOpen() then
		BagPanel.open(save)
	end
end
net.button.Activated:Connect(Hud.openBag)
Ui.keycap(net.button, 0.12, 0.13, 0.32, Enum.KeyCode.ButtonL1)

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

-- Una riga colorata delle finestre, con l'icona in un quadrato più chiaro a sinistra
local function band(panel: Instance, x: number, y: number, w: number, h: number, color: Color3): Frame
	local row: Frame = make("Frame", {
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		BackgroundColor3 = color,
	}, panel)
	round(row, 0.18, 2.5)
	Ui.ramp(row)
	return row
end
local function boxed(row: Frame, picture: string, emoji: string, x: number)
	local box: Frame = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(x, 0.5),
		Size = UDim2.fromScale(0.84, 0.84),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = row.BackgroundColor3:Lerp(WHITE, 0.3),
	}, row)
	round(box, 0.2, 2)
	Ui.sticker(box, picture, emoji, 0.5, 0.5, 0.9)
end
local ROW_COLORS = { Color3.fromHex("2464C4"), Color3.fromHex("7A3BC4"), Color3.fromHex("0E7F75") }
rebirth.button.Activated:Connect(function()
	if not save then
		return
	end
	local current = save
	local found, needed = Rules.discoveries(current), Rules.rebirthFinds(current.rebirths)
	local bonus = 1 + Config.rebirth.cashBonus * current.rebirths
	local panel, close = Ui.panel("RebirthPanel", "REBIRTH", Ui.PINK, "icon_rebirth", "🌀")
	boxed(band(panel, 0.025, 0.18, 0.95, 0.3, Color3.fromHex("A8327A")), "icon_rebirth", "🌀", 0.012)
	boxed(band(panel, 0.025, 0.49, 0.95, 0.165, ROW_COLORS[1]), "icon_train", "⏳", 0.012)
	local now = title(panel, 0.17, 0.19, 0.26, 0.21)
	now.Text = `x{bonus}`
	Ui.symbol(title(panel, 0.43, 0.2, 0.14, 0.16), "▶")
	local later = title(panel, 0.57, 0.16, 0.38, 0.25)
	later.Text, later.TextColor3 = `x{bonus + Config.rebirth.cashBonus}`, GOLD
	local forever = text(panel, 0.17, 0.405, 0.79, 0.07)
	local _, coming = Rules.museum(current.rebirths)
	local left = if coming then coming.from - current.rebirths else 0
	forever.Text = if coming == nil
		then "CASH FOREVER"
		elseif left == 1 then `CASH FOREVER, and your museum becomes a {coming.name}!`
		else `CASH FOREVER.  {left} more rebirths: {coming.name}!`
	forever.TextColor3 = Ui.LIME
	text(panel, 0.13, 0.497, 0.83, 0.088).Text =
		`Cash, force, hourglass and finds start over. Stars and Book powers stay!`
	Ui.trailResetNotice(panel, 0.13, 0.585, 0.83, 0.065)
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
	local row = band(panel, 0.025, 0.14 + (index - 1) * 0.25, 0.95, 0.225, ROW_COLORS[(index - 1) % #ROW_COLORS + 1])
	boxed(row, MISSION_ICONS[quest.id] or "icon_missions", "🎯", 0.012)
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
	local window = Ui.panel("MissionsPanel", "QUESTS", Ui.BLUE, "icon_missions", "🎯")
	local pages = Profile.tabs(window, { "Daily", "Weekly", "Achievements" }, Ui.BLUE)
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
		Size = UDim2.fromScale(0.225, 0.255),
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
	local redeem = button(panel, "Redeem", UDim2.fromScale(0.267, 0.02), UDim2.fromScale(0.14, 0.285), GREEN)
	title(redeem, 0.06, 0.16, 0.88, 0.66).Text = "REDEEM"
	local result = title(panel, 0.42, 0.03, 0.175, 0.265)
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

gift.button.Activated:Connect(function()
	if save then
		Gifts.open(save)
	end
end)
Gifts.onShop = function()
	if save then
		ShopPanel.open(save, "season")
	end
end
wheelButton.Activated:Connect(function()
	if save then
		Wheel.open(save)
	end
end)
ShopPanel.onWheel = Wheel.open

-- La ruota si presenta da sola, una volta per ingresso, quando la casa è libera: con il giro gratis sempre, senza solo se si può
-- comprare. Vero quando ha deciso. `NoWheel`: la spengono le prove che non la riguardano.
-- Se intanto il museo ha reso, la finestra al rientro è quella dei guadagni: una sola, mai due di fila.
function Hud.greetWheel(): boolean
	if player:GetAttribute("NoWheel") then
		return true
	end
	if
		not save
		or not player:GetAttribute("Loaded")
		or player:WaitForChild("PlayerGui"):FindFirstChild("Loading")
		or mode ~= "home"
		or Ui.window
		or Hud.coached
		or Hud.victory
		or toasting
		or News.busy()
	then
		return false
	end
	if Hud.earnedAway then
		Away(Hud.earnedAway, function()
			Ui.pop(cashLabel, 1.35, 0.4)
			Ui.sparks(cashLabel, GOLD)
			Flair.collected(GOLD)
		end)
		Hud.earnedAway = nil
		return true
	end
	if Rules.spins(save, math.floor(workspace:GetServerTimeNow())) == 0 then
		if player:GetAttribute("CanBuyThrows") == nil then
			return false
		elseif not Wheel.sells() then
			return true
		end
	end
	Wheel.open(save)
	return true
end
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
function Hud.setMode(new: "home" | "aim" | "show")
	local from = mode
	mode = new
	launch.draw(shownForm, Hud.golden, new == "home" and save ~= nil)
	Hud.aiming = new == "aim"
	aimPanel.Visible = new == "aim"
	autoStop.Visible = Hud.auto and new ~= "home"
	News.setHome(new == "home")
	toastPill.Visible = toasting and not banner.Visible and new == "home"
	nextToast()
	if new == "home" then
		main.Visible = true
		if not Ui.calm() then
			throwSweep()
		end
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
	if new == "home" and from ~= "home" and not Ui.calm() then
		Ui.pop(throwButton, 0.7)
	elseif new == "aim" and save then
		PowerBar.open()
		strikeLabel.Visible = false
		launchLabel.Visible, backButton.Visible = not Hud.coached, true -- nel tutorial lo dice già il cartellino
		Ui.pop(launchLabel, 0.4, 0.6)
	end
end

-- Il tocco del lancio: la mira si ferma dov'è e mostra il verdetto, finché non parte il volo.
function Hud.strike(pressedAt: number): boolean
	local fraction = Rules.cursor(pressedAt)
	local perfect, frame = fraction >= Config.bar.perfect, fraction >= Config.bar.frame
	Hud.aiming = false
	PowerBar.strike(fraction)
	launchLabel.Visible, backButton.Visible = false, false
	local streak = if perfect and save then math.min(save.streak + 1, Config.maxStreak) else 0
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

local function drawAim(time: number)
	local fraction = Rules.cursor(workspace:GetServerTimeNow())
	Aim.show(PowerBar.color(fraction), fraction >= Config.bar.perfect)
	PowerBar.aim(fraction)
	launchLabel.Rotation = if Ui.calm() then 0 else math.sin(time * 5) * 2
end

-- Le scritte che cambiano piano: quattro volte al secondo bastano.
local nextSlow, nextSweep = 0, 0
local hintTarget: GuiObject?
local HINT, hintTill = 6, 0 -- secondi che la guida resta scritta
local function slowDraw(current: Rules.Save, cash: number)
	local now = workspace:GetServerTimeNow()
	local event, active, seconds = Rules.happening(now)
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
	upgrade(current, cash)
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
	hinting = words ~= ""
		and not drawer.Visible
		and not Hud.coached
		and (now < hintTill or Rules.discoveries(current) == 0)
	drawTop()
	if gift.button.Visible then
		drawGift(current)
	end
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
		drawAim(time)
	elseif aimPanel.Visible then
		PowerBar.settle()
	end
	if not save or mode ~= "home" then
		return
	end
	local cash, calm = Hud.cash(), Ui.calm()
	shownCash += (cash - shownCash) * math.min(1, step * 8)
	cashLabel.Text = `${format(if math.abs(cash - shownCash) < cash * 0.002 then cash else shownCash)}`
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
		else
			arrow.Rotation = 0
			arrow.Position = UDim2.fromOffset(center.X, at.Y - gap)
		end
	end
	launch.breathe(time)
	if calm then
		return
	end
	train.icon.Rotation = math.sin(time * 10) * 10 * math.max(0, math.sin(time * 2))
	if Hud.auto then
		auto.icon.Rotation = time * 200 % 360
	end
	if time > nextSweep then
		nextSweep = time + 4
		throwSweep()
	end
end)

return Hud
