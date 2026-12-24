--!strict
-- L'interfaccia. Mostra lo stato e avvisa quando si preme qualcosa; non decide nulla.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Aim = require(script.Parent.Aim)
local Boards = require(script.Parent.Boards)
local Book = require(script.Parent.Book)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Parent.Effects)
local Net = require(ReplicatedStorage.Shared.Net)
local News = require(script.Parent.News)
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

Hud.onThrow = nil :: (() -> ())?
Hud.onBack = nil :: (() -> ())?
Hud.aiming = false
Hud.golden = false -- il prossimo lancio è d'oro
Hud.auto = false -- si lancia da solo: il ritmo lo dà init.client

local mode = "home"

-- La schermata normale: sparisce quando si mira e durante lo spettacolo. Ogni gruppo entra ed esce dal suo bordo.
local main: Frame = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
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
local eventLabel = title(top, 0, 0, 1, 0.56)
local eventPill = pill(top, 0.36, 0.56, 0.28, 0.42)
local eventClock = text(eventPill, 0.08, 0.08, 0.84, 0.84)
local toastPill = pill(gui, 0.25, 0.46, 0.5, 0.09)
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
local launchLabel = title(aimPanel, 0.2, 0.875, 0.6, 0.12)
launchLabel.TextColor3 = GOLD
local backButton = button(aimPanel, "Back", UDim2.fromScale(0.008, 0.02), UDim2.fromScale(0.09, 0.16), Ui.RED)
make("UIAspectRatioConstraint", {}, backButton)
title(backButton, 0.2, 0.15, 0.6, 0.68).Text = "X"
TimeBar.mount(aimPanel)

-- In basso al centro il lancio: gittata, THROW con l'oggetto scelto che sporge, AUTO, lancio d'oro.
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
local keyChip: Frame = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.98, 0.08),
	Size = UDim2.fromScale(0.4, 0.4),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundColor3 = WHITE,
	ZIndex = 4,
}, throwButton)
round(keyChip, 0.25, 2.5)
text(keyChip, 0.1, 0.08, 0.8, 0.84).Text = "E"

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
local reach = square(dock, "Reach", 0, 0, 0.133, 0.97, GREEN, "icon_reach", "💪", "+REACH")
local auto = square(dock, "Auto", 0.722, 0, 0.133, 0.97, Ui.RED, "icon_auto", "🔄", "AUTO")
local golden = square(dock, "Golden", 0.867, 0, 0.133, 0.97, PURPLE, "icon_golden", "⭐", "GOLDEN")
local reachPrice = text(reach.button, 0.02, -0.17, 0.96, 0.27)
reachPrice.ZIndex = 4
golden.button.Visible = false
auto.button.Visible = false
local setGoldenCount = Ui.badge(golden.button)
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
	keyChip.Visible = input == Enum.PreferredInput.KeyboardAndMouse
	launchLabel.Text = if input == Enum.PreferredInput.KeyboardAndMouse
		then "CLICK OR PRESS E!"
		elseif input == Enum.PreferredInput.Gamepad then "PRESS R2!"
		else "TAP TO THROW!"
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(showKeys)
showKeys()

-- Oggetti da lanciare: a destra, sopra il tasto di salto dei telefoni
local belt = group(
	"Belt",
	Vector2.new(1, 0),
	UDim2.fromScale(0.99, 0.02),
	UDim2.fromScale(0.2, 0.62),
	UDim2.fromScale(0.3, 0),
	0.54
)
make("UIGridLayout", {
	CellSize = UDim2.fromScale(0.47, 0.235),
	CellPadding = UDim2.fromScale(0.06, 0.02),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, belt)

-- A sinistra le finestre
local column = group(
	"Column",
	Vector2.zero,
	UDim2.fromScale(0.01, 0.025),
	UDim2.fromScale(0.19, 0.57),
	UDim2.fromScale(-0.3, 0),
	0.68
)
local TEAL = Color3.fromHex("1FB8A8")
local function side(place: number, name: string, color: Color3, picture: string, emoji: string, caption: string): Square
	local x, y = (place - 1) % 2 * 0.525, (place - 1) // 2 * 0.342
	local made = square(column, name, x, y, 0.475, 0.316, color, picture, emoji, caption)
	made.button.ZIndex = 10 - place -- bollini e barra sporgono sul tasto dopo
	return made
end
local book = side(1, "Book", Ui.BLUE, "icon_book", "📖", "BOOK")
local trade = side(2, "TradeButton", PURPLE, "icon_trade", "🤝", "TRADE")
local codes = side(3, "Codes", GREEN, "icon_codes", "🎁", "CODES")
local rebirth = side(4, "Rebirth", Ui.PINK, "icon_rebirth", "🌀", "REBIRTH")
-- Missioni e classifica compaiono dopo il primo lancio: stanno in fondo, così non resta un buco
local missions = side(5, "Missions", Ui.ORANGE, "icon_missions", "🎯", "QUESTS")
-- Classifica globale: il tasto la mostra o la nasconde e dice sempre a che posto sono.
-- Il riquadro non prende i tocchi: sotto ci si muove e si gira la camera come sempre.
local ranking = side(6, "Top", TEAL, "icon_top", "🏆", "TOP")
missions.button.Visible = false
ranking.button.Visible = false
Hud.tradeButton = trade.button
local setBookBadge, setMissionBadge, setRebirthBadge =
	Ui.badge(book.button), Ui.badge(missions.button), Ui.badge(rebirth.button)
local setRebirthBar = Ui.bar(rebirth.button, 0.08, 0.95, 0.84, 0.12, GREEN)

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
local reachLabel = stat(0.46, 0.17, "icon_reach", "💪", Color3.fromHex("FFB25C"))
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
	Ui.pop(toastLabel, 0.6)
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

function Hud.yearsText(years: number): string
	return if years == 1 then "1 YEAR AGO" else `{format(years)} YEARS AGO`
end

-- Il prossimo passo e il tasto che lo fa, se è in vista.
local function hint(current: Rules.Save, cash: number): (string, GuiObject?)
	local found = Rules.discoveries(current)
	if found == 0 then
		return "Tap THROW!", throwButton
	end
	if current.golden >= 1 and not Hud.golden and found == 2 then
		return `Tap GOLDEN: your next throw gets x{Config.goldenLuck} luck!`, golden.button
	end
	if found >= Rules.rebirthFinds(current.rebirths) then
		return "You can REBIRTH: more cash forever!", rebirth.button
	end
	local cost = Rules.reachCost(current.reach)
	if cost and cash >= cost then
		local more = Rules.toNextAge(current.reach)
		return if more == 1 then "One more +REACH opens a new age!" else "Tap +REACH to throw further back!",
			reach.button
	end
	for _, object in Config.objects do
		if not current.objects[object.id] then
			if cash >= object.price then
				return `New object ready: {object.name}!`, slots[object.id].button
			end
			break
		end
	end
	local far = Rules.reach(current.reach)
	for era = math.ceil(far - 1e-9), 1, -1 do
		for _, object in Config.objects do
			if current.objects[object.id] and not current.finds[Rules.key(object.id, Config.eras[era].id)] then
				local last = Rules.eraFinds(current, era) % Config.set.every == Config.set.every - 1
				local prize = if last then ` = x{Config.set.bonus} cash!` else ""
				return `Not found yet: {object.name} + {Config.eras[era].name}{prize}`,
					if object.id ~= selected then slots[object.id].button else nil
			end
		end
	end
	return "Stop on the white zone of an age for bigger finds!", nil
end

local shownIcon = ""
local function drawSlots(current: Rules.Save)
	for _, object in Config.objects do
		local slot = slots[object.id]
		local owned = current.objects[object.id] == true
		slot.price.Text = if owned then object.name else `${(string.gsub(format(object.price), "%.0", ""))}`
		slot.button.BackgroundColor3 = if object.id == selected then GOLD elseif owned then Ui.BLUE else GREY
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
auto.button.Activated:Connect(function()
	Hud.setAuto(not Hud.auto)
	Ui.pop(auto.button, 0.8)
end)
autoStop.Activated:Connect(function()
	Hud.setAuto(false)
end)
Ui.onOpen = function()
	Hud.setAuto(false)
end

Hud.news = News.show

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
	missions.button.Visible = Rules.discoveries(current) >= 1
	local done = missionsDone(current)
	if missionDay ~= current.daily.day then
		missionDay, seenMissions = current.daily.day, if missionDay == 0 then done else 0
	end
	setMissionBadge(if done > seenMissions then tostring(done - seenMissions) else "")
end

local function drawBadges(current: Rules.Save)
	local new = Book.countUnseen()
	setBookBadge(if new > 0 then tostring(new) else "")
	local share = Rules.discoveries(current) / Rules.rebirthFinds(current.rebirths)
	setRebirthBar(math.min(share, 1))
	setRebirthBadge(if share >= 1 then "!" else "")
	rebirth.button.BackgroundColor3 = if share >= 1 then GREEN else Ui.PINK
end

function Hud.setState(newSave: Rules.Save, newFriends: number)
	local old = save
	save, friends, receivedAt = newSave, newFriends, os.clock()
	Effects.multiplier = Rules.multiplier(newSave, newFriends)
	if not newSave.objects[selected] then -- dopo una rinascita
		selected = "lotus"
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
	drawBadges(newSave)
	auto.button.Visible = Rules.discoveries(newSave) >= 1
	change(incomeLabel, `+${format(Rules.income(newSave, friends))}/s`)
	change(reachLabel, `{format(Rules.aim(newSave.reach, 1).years)} years`)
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
		Overlay.flash(WHITE, 1.2)
		Sound.play("jackpot")
		Effects.celebrate(GOLD)
		Effects.swallow(GOLD)
	elseif newSave.reach > old.reach then
		Sound.play("buy")
		Effects.celebrate(GREEN)
		Ui.pop(reach.button, 1.3)
	elseif newSave.objects[selected] and not old.objects[selected] then
		Sound.play("found")
		Effects.celebrate(GOLD)
	end
	if newSave.golden > old.golden then
		Ui.pop(golden.button, 1.4)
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
	UserInputService.InputBegan:Connect(function(input, processed) -- su PC: tasti da 1 a 8
		if
			not processed
			and mode == "home"
			and not Ui.isPanelOpen()
			and input.KeyCode.Value == Enum.KeyCode.Zero.Value + index
		then
			choose()
		end
	end)
end

reach.button.Activated:Connect(function()
	local cost = save and Rules.reachCost(save.reach)
	if cost and Hud.cash() < cost then
		refuse(reach.button, cost)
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
	text(panel, 0.05, 0.57, 0.9, 0.08).Text = "You start over: cash, reach, objects and all your finds go away"
	Ui.bar(panel, 0.05, 0.7, 0.43, 0.12, Ui.PINK)(math.min(found / needed, 1), `{found}/{needed} finds`)
	text(panel, 0.05, 0.85, 0.43, 0.08).Text = `Rebirths so far: {current.rebirths}`
	local ready = found >= needed
	local confirm =
		button(panel, "Confirm", UDim2.fromScale(0.53, 0.7), UDim2.fromScale(0.42, 0.24), if ready then GREEN else GREY)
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
	local panel = Ui.panel("MissionsPanel", "TODAY'S QUESTS", Ui.ORANGE, "icon_missions", "🎯")
	seenMissions = missionsDone(current)
	drawMissions(current)
	local remaining = 86400 - workspace:GetServerTimeNow() % 86400
	left(text(panel, 0.03, 0.175, 0.94, 0.08)).Text =
		`New quests and {Config.daily.gift} golden throws in {remaining // 3600}h {remaining % 3600 // 60}m`
	for index, mission in Rules.missions(current.daily.day) do
		local count = current.daily.counts[mission.id] or 0
		local done = count >= mission.goal
		local row = make("Frame", {
			Position = UDim2.fromScale(0.025, 0.275 + (index - 1) * 0.195),
			Size = UDim2.fromScale(0.95, 0.18),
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
	text(panel, 0.03, 0.875, 0.94, 0.08).Text = `A GOLDEN THROW makes your luck x{Config.goldenLuck}`
end)

-- Codici regalo: si scrive, il server risponde
local answer: ((boolean, string) -> ())?
Net.Code.OnClientEvent:Connect(function(won: boolean, message: string)
	if answer then
		answer(won, message)
	end
end)
codes.button.Activated:Connect(function()
	local panel = Ui.panel("CodesPanel", "CODES", GREEN, "icon_codes", "🎁")
	local field: TextBox = make("TextBox", { -- in alto: sul telefono la tastiera copre la metà di sotto
		Name = "CodeBox",
		Position = UDim2.fromScale(0.08, 0.2),
		Size = UDim2.fromScale(0.84, 0.19),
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
	local redeem = button(panel, "Redeem", UDim2.fromScale(0.29, 0.44), UDim2.fromScale(0.42, 0.2), GREEN)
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

book.button.Activated:Connect(function()
	if save then
		Book.open(save, Rules.multiplier(save, friends))
		drawBadges(save)
	end
end)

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
		for _, each in groups do
			local goal = if new == "home" then each.home else each.away
			local seconds, style = 0.2, Enum.EasingStyle.Quad
			if new == "home" then
				each.frame.Position = each.away
				seconds, style = 0.4, Enum.EasingStyle.Back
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

-- Il reperto com'era prima del lancio in corso: lo stato nuovo arriva solo alla fine dello spettacolo.
function Hud.find(throw: Net.Throw): Rules.Find?
	return if save then save.finds[Rules.key(throw.object, Config.eras[throw.era].id)] else nil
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

-- Le scritte che cambiano piano: quattro volte al secondo bastano.
local nextSlow, nextSweep = 0, 0
local hintTarget: GuiObject?
local function slowDraw(current: Rules.Save, cash: number)
	local now = workspace:GetServerTimeNow()
	local event, active, seconds = Rules.eventAt(now)
	eventLabel.Text = if active then `{event.name}! {string.upper(event.text)}` else `{event.name} IN`
	eventLabel.TextColor3 = if active then Color3.fromHex(event.color):Lerp(WHITE, 0.25) else WHITE
	eventClock.Text = string.format("%d:%02d", seconds // 60, seconds % 60)
	eventPill.BackgroundColor3 = if active then Color3.fromHex(event.color):Lerp(DARK, 0.35) else DARK
	change(luckStat, `x{Rules.luck(current.streak, false, if active then event.luck else 1, Hud.golden)} luck`)
	local words, target = hint(current, cash)
	hintLabel.Text = string.upper(words)
	hintTarget = if target and target.Visible then target else nil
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
		TimeBar.settle()
	end
	if not save or mode ~= "home" then
		return
	end
	local cash, calm = Hud.cash(), Ui.calm()
	shownCash += (cash - shownCash) * math.min(1, step * 8)
	cashLabel.Text = `${format(if math.abs(cash - shownCash) < cash * 0.002 then cash else shownCash)}`
	local cost = Rules.reachCost(save.reach)
	local canReach = cost ~= nil and cash >= cost
	reachPrice.Text = if cost then `${format(cost)}` else "MAX"
	reach.button.BackgroundColor3 = if canReach then GREEN else GREY
	reach.button.Rotation = if canReach and not calm -- si agita: c'è da comprare
		then math.sin(time * 9) * 2.5 * math.max(0, math.sin(time * 1.5))
		else reach.button.Rotation * 0.9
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
