--!strict
-- I regali per chi gioca, in una finestra sola: minuti di oggi, premio del giorno, ruota e stagione. Decide tutto il server (Net.Gift);
-- qui si vede che cosa è pronto, quanto manca e, per la ruota e lo scrigno, le probabilità. Non si apre mai da sola.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Profile = require(script.Parent.Profile)
local SeasonPanel = require(script.Parent.SeasonPanel)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local make, text, title = Ui.make, Ui.text, Ui.title
local at = UDim2.fromScale
local DAY = 86400
local SPIN, TURNS = 4, 5 -- secondi di suspense e giri interi
local SLICE = 360 / #Config.gifts.wheel
local COLORS = { Ui.ORANGE, Ui.BLUE, Ui.PURPLE, Ui.TEAL }
local CARDS = { Ui.BLUE, Ui.PURPLE, Ui.PINK, Ui.TEAL, Ui.PURPLE, Ui.BLUE, Ui.PINK, Ui.ORANGE } -- una carta, un colore

local Gifts = {
	onShop = function() end, -- la Premium si compra nel negozio
}
local receivedAt = 0
local redraw: ((Rules.Save) -> ())?
local won: ((string, { Config.Prize }) -> ())?
local land: ((number, Config.Prize) -> ())?

-- Il salvataggio con i secondi giocati dopo che è arrivato. Uno di margine: il server conta una volta al secondo.
local function live(save: Rules.Save): Rules.Save
	local copy = table.clone(save)
	copy.presents = table.clone(save.presents)
	copy.presents.seconds += math.max(0, math.floor(os.clock() - receivedAt) - 1)
	return copy
end

local function today(): number
	return workspace:GetServerTimeNow() // DAY
end

local function playReady(save: Rules.Save): number
	local count = 0
	for index in Config.gifts.play do
		count += if Rules.playGift(save, index) == "ready" then 1 else 0
	end
	return count
end

local function seasonReady(save: Rules.Save): number
	local tier = Rules.seasonTier(save)
	return tier - save.season.free + (if save.season.premium then tier - save.season.paid else 0)
end

-- Quante cose si possono ritirare adesso.
function Gifts.ready(save: Rules.Save): number
	local _, daily = Rules.streakDay(save, today())
	return playReady(live(save)) + (if daily then 1 else 0) + Rules.spins(save, today()) + seasonReady(save)
end

-- Quanti secondi mancano al prossimo regalo dei minuti giocati; nil se oggi sono finiti.
function Gifts.wait(save: Rules.Save): number?
	local now = live(save)
	for index in Config.gifts.play do
		local left = Rules.playGift(now, index)
		if type(left) == "number" then
			return left
		end
	end
	return nil
end

function Gifts.update(save: Rules.Save)
	receivedAt = os.clock()
	if redraw then
		redraw(save)
	end
end

local function clock(seconds: number): string
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- Un premio: l'icona della cosa più bella che c'è dentro, e tutto il resto a parole.
local function show(save: Rules.Save, prize: Config.Prize, look: string?): (string, string, string)
	local icon, emoji, words = "icon_golden", "⭐", {}
	local function add(there: any, name: string, sign: string, what: string)
		if there then
			icon, emoji = name, sign
			table.insert(words, what)
		end
	end
	add(prize.golden, "icon_golden", "⭐", `+{prize.golden} GOLDEN`)
	add(prize.cash, "icon_cash", "💵", `+${EconomyMath.formatNumber(Rules.packCash(save, prize.cash or 0))}`)
	add(prize.boost, "icon_potion_cash", "🚀", `x{Config.boost.factor} CASH {Config.boost.seconds // 60}m`)
	add(prize.spin, "icon_auto", "🔄", `+{prize.spin} SPIN`)
	add(prize.trail, "icon_trail", "🌈", "TRAIL")
	add(prize.pal, `pal_{look}`, "🐾", "PET")
	return icon, emoji, table.concat(words, "\n")
end

type Card = { button: TextButton, note: TextLabel, tick: Frame, color: Color3 }

-- Una carta che si ritira con un tocco: icona, premio e, in fondo, CLAIM o quanto manca.
local function card(
	parent: Instance,
	name: string,
	color: Color3,
	x: number,
	y: number,
	w: number,
	h: number,
	look: { string }
): Card
	local button = Ui.card(parent, name, at(x, y), at(w, h), color)
	Ui.sticker(button, look[1], look[2], 0.5, 0.24, 0.46)
	local words = Ui.lines(look[3])
	if w > 0.2 then -- larga: tutto su una riga
		words = string.gsub(words, "\n", "  ")
	end
	text(button, 0.04, 0.45, 0.92, 0.27).Text = words
	local note = title(button, 0.05, 0.72, 0.9, 0.22)
	note.Name = "Note"
	local tick = Ui.sticker(button, "icon_check", "✔", 0.84, 0.16, 0.26)
	tick.ZIndex = 4
	return { button = button, note = note, tick = tick, color = color }
end

local function paint(item: Card, state: "taken" | "ready" | "wait", words: string)
	item.button.BackgroundColor3 = if state == "ready"
		then Ui.GREEN
		elseif state == "taken" then item.color:Lerp(Ui.NIGHT, 0.65)
		else item.color
	item.tick.Visible = state == "taken"
	item.note.Text = if state == "ready" then "CLAIM" elseif state == "taken" then "" else words
end

local function claimButton(page: Instance, name: string, words: string, press: (InputObject, number) -> ()): TextButton
	local button = Ui.button(page, name, at(0.67, 0.77), at(0.31, 0.23), Ui.GREEN)
	title(button, 0.06, 0.16, 0.88, 0.62).Text = words
	button.Activated:Connect(press)
	return button
end

local function line(page: Instance, w: number): TextLabel
	local label = text(page, 0.02, 0.81, w, 0.15)
	label.TextXAlignment = Enum.TextXAlignment.Left
	return label
end

local function minutes(page: Frame, save: Rules.Save): (Rules.Save) -> ()
	local cards: { Card } = {}
	for index, gift in Config.gifts.play do
		local x, y = 0.02 + (index - 1) % 4 * 0.2425, (index - 1) // 4 * 0.39
		cards[index] = card(page, `Play{index}`, CARDS[index], x, y, 0.2325, 0.37, { show(save, gift.prize) })
		cards[index].button.Activated:Connect(function()
			Net.Gift:FireServer("play", index)
		end)
	end
	local note = line(page, 0.62)
	local all = claimButton(page, "ClaimPlay", "CLAIM ALL", function()
		Net.Gift:FireServer("play")
	end)
	return function(current)
		local now = live(current)
		for index, item in cards do
			local state = Rules.playGift(now, index)
			if type(state) == "number" then
				paint(item, "wait", clock(state))
			else
				paint(item, state, "")
			end
		end
		all.Visible = playReady(now) >= 2
		note.Text = `Played today: {now.presents.seconds // 60} min`
	end
end

local function daily(page: Frame, save: Rules.Save): (Rules.Save) -> ()
	local cards: { Card } = {}
	local last = #Config.gifts.streak
	for index, prize in Config.gifts.streak do
		local chest = index == last
		local look = { show(save, prize) }
		look[1], look[2] = if chest then "icon_gift" else look[1], if chest then "🎁" else look[2]
		local item = card(
			page,
			`Day{index}`,
			if chest then Ui.GOLD else CARDS[index],
			0.02 + (index - 1) * 0.128,
			if chest then 0 else 0.05,
			if chest then 0.192 else 0.12,
			if chest then 0.62 else 0.57,
			look
		)
		item.button.Activated:Connect(function()
			Net.Gift:FireServer("streak")
		end)
		cards[index] = item
	end
	local chest = Config.gifts.chest
	local inside = text(page, 0.02, 0.64, 0.96, 0.12)
	local note = line(page, 0.62)
	local claim = claimButton(page, "ClaimDay", "CLAIM", function()
		Net.Gift:FireServer("streak")
	end)
	return function(current)
		local day, ready = Rules.streakDay(current, today())
		for index, item in cards do
			local state = if index < day or index == day and not ready
				then "taken"
				elseif index == day then "ready"
				else "wait"
			paint(item, state :: any, `DAY {index}`)
		end
		claim.Visible = ready
		inside.Text = if current.souvenirs[`trail_{chest.trail}`]
			then `DAY {last}: everything on the card, and +{chest.again.golden} golden throws`
			else `DAY {last}: everything on the card, and a {chest.chance * 100}% chance of a special TRAIL. Sure by chest {chest.sure}: you opened {math.min(
				current.presents.chests,
				chest.sure
			)}`
		local left = DAY - workspace:GetServerTimeNow() % DAY
		note.Text = if ready
			then "You can miss one day: you go on from here"
			else `Next prize in {left // 3600}h {left % 3600 // 60}m`
	end
end

local function wheel(page: Frame, save: Rules.Save): (Rules.Save) -> ()
	local plate: TextButton = make("TextButton", { -- un tocco sulla ruota la fa girare, o salta l'attesa
		Name = "Wheel",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = at(0.3, 0.53),
		Size = at(0.98, 0.98),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundTransparency = 1,
		Selectable = false,
	}, page)
	local disc: Frame = make("Frame", { Size = at(1, 1), BackgroundColor3 = Ui.SLATE }, plate)
	Ui.round(disc, 0.5, 3)
	local pads: { Frame } = {}
	for index, slice in Config.gifts.wheel do
		local angle = math.rad((index - 1) * SLICE)
		make("Frame", { -- il confine fra due spicchi
			AnchorPoint = Vector2.new(0.5, 1),
			Position = at(
				0.5 + math.sin(angle + math.rad(SLICE / 2)) * 0.25,
				0.5 - math.cos(angle + math.rad(SLICE / 2)) * 0.25
			),
			Size = at(0.012, 0.5),
			Rotation = (index - 0.5) * SLICE,
			BackgroundColor3 = Ui.DARK,
			BorderSizePixel = 0,
		}, disc).AnchorPoint =
			Vector2.new(0.5, 0.5)
		local pad: Frame = make("Frame", {
			Name = `Slice{index}`,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = at(0.5 + math.sin(angle) * 0.36, 0.5 - math.cos(angle) * 0.36),
			Size = at(0.275, 0.275),
			BackgroundColor3 = COLORS[(index - 1) % #COLORS + 1],
			ZIndex = 2,
		}, disc)
		Ui.round(pad, 0.5, 2)
		local icon, emoji, words = show(save, slice.prize)
		Ui.sticker(pad, icon, emoji, 0.5, 0.1, 0.5)
		text(pad, 0.02, 0.32, 0.96, 0.3).Text = Ui.lines((string.gsub(words, " GOLDEN", "")))
		local odds = title(pad, 0.08, 0.6, 0.84, 0.36)
		odds.Name, odds.Text, odds.TextColor3 = "Odds", `{slice.weight}%`, Ui.GOLD
		pads[index] = pad
	end
	local hub = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = at(0.5, 0.5),
		Size = at(0.16, 0.16),
		BackgroundColor3 = Ui.DARK,
		ZIndex = 3,
	}, disc)
	Ui.round(hub, 0.5, 3)
	local pointer = title(plate, 0.42, -0.06, 0.16, 0.16)
	pointer.ZIndex = 5
	Ui.symbol(pointer, "▼")

	local function turnTo(rotation: number) -- gli spicchi girano, i premi restano dritti da leggere
		disc.Rotation = rotation
		for _, pad in pads do
			pad.Rotation = -rotation
		end
	end

	local board =
		make("Frame", { Position = at(0.61, 0.01), Size = at(0.38, 0.57), BackgroundColor3 = Ui.PURPLE }, page)
	Ui.round(board, 0.1, 2.5)
	Ui.ramp(board)
	local prize = title(page, 0.62, 0.04, 0.36, 0.38)
	prize.Name = "Prize"
	local note = text(page, 0.62, 0.44, 0.36, 0.13)
	local waiting = Ui.sticker(page, "icon_gift", "🎁", 0.8, 0.22, 0.34) -- finche non si gira
	prize:GetPropertyChangedSignal("Text"):Connect(function()
		waiting.Visible = prize.Text == ""
	end)
	local spin = Ui.button(page, "Spin", at(0.62, 0.61), at(0.36, 0.38), Ui.GREEN)
	spin.SelectionOrder = -1
	local words = title(spin, 0.06, 0.2, 0.88, 0.54)
	local current, turning = save, false
	local skip = false

	local function draw()
		local spins = Rules.spins(current, today())
		spin.BackgroundColor3 = if turning then Ui.BLUE elseif spins > 0 then Ui.GREEN else Ui.GREY
		words.Text = if turning
			then "SKIP"
			elseif spins > 1 then `SPIN! x{spins}`
			elseif spins == 1 then "SPIN!"
			else "TOMORROW"
		note.Text = "1 free spin every day, more from gifts"
	end
	local function press()
		if turning then
			skip = true
		elseif Rules.spins(current, today()) > 0 then
			turning, skip = true, false
			draw()
			Net.Gift:FireServer("spin")
			task.delay(3, function() -- nessuna risposta: si può riprovare
				if turning and not land then
					turning = false
				end
			end)
		else
			Sound.play("nope")
		end
	end
	spin.Activated:Connect(press)
	plate.Activated:Connect(press)

	local function stop(index: number, gift: Config.Prize)
		turnTo(-(index - 1) * SLICE)
		turning = false
		local _, _, got = show(current, gift)
		prize.Text, prize.TextColor3 = Ui.lines(got), Ui.GOLD
		pads[index].BackgroundColor3 = Ui.GREEN
		Ui.pop(pads[index], 1.4, 0.4)
		Ui.pop(prize, 0.3, 0.5)
		Ui.sparks(pads[index], Ui.GOLD)
		Sound.play("jackpot", 1.1)
		Sound.buzz("hit")
		draw()
	end
	land = function(index, gift)
		turning = true
		prize.Text = ""
		for number, pad in pads do
			pad.BackgroundColor3 = COLORS[(number - 1) % #COLORS + 1]
		end
		draw()
		if Ui.calm() then
			stop(index, gift)
			return
		end
		local from, began, passed = disc.Rotation % 360, os.clock(), 0
		local goal = -(index - 1) * SLICE - 360 * TURNS
		local running: RBXScriptConnection
		running = RunService.RenderStepped:Connect(function()
			if not page:IsDescendantOf(game) then
				running:Disconnect()
				return
			end
			local progress = if skip then 1 else math.min((os.clock() - began) / SPIN, 1)
			turnTo(from + (goal - from) * (1 - (1 - progress) ^ 3))
			local slice = disc.Rotation // SLICE
			if slice ~= passed then
				passed = slice
				Sound.play("tick", 1, 0.5)
			end
			if progress == 1 then
				running:Disconnect()
				stop(index, gift)
			end
		end)
	end
	page.Destroying:Once(function()
		land = nil
	end)
	return function(new)
		current = new
		draw()
	end
end

-- `tab`: la pagina da cui partire (1..4). La quarta, SEASON PASS, è una finestra sua.
function Gifts.open(first: Rules.Save, tab: number?)
	local save = first
	local panel: Frame
	local draw: () -> ()
	local sparkle: () -> ()
	if tab == 4 then
		local window, season, star = SeasonPanel.open(save, show, function()
			Gifts.onShop()
		end)
		panel = window
		Ui.turnPage = function(step: number) -- L1 e R1
			Gifts.open(save, if step > 0 then 1 else 3)
		end
		draw = function()
			season(save)
		end
		sparkle = function()
			Ui.sparks(star, Ui.GOLD)
		end
	else
		panel = Ui.panel("GiftsPanel", "GIFTS", Ui.PURPLE, "icon_gift", "🎁")
		local names = { "Free gifts", "Daily", "Wheel", "Season pass" }
		local pages = Profile.tabs(panel, names, Ui.BLUE)
		local badges, draws = {}, {}
		for index, name in names do
			badges[index] = Ui.badge(panel:FindFirstChild(`Tab_{name}`) :: GuiObject)
		end
		for index, build in { minutes, daily, wheel } do
			draws[index] = build(pages[index], save)
		end
		draw = function()
			local _, day = Rules.streakDay(save, today())
			for index, count in
				{ playReady(live(save)), if day then 1 else 0, Rules.spins(save, today()), seasonReady(save) }
			do
				badges[index](if count > 0 then tostring(count) else "")
				if draws[index] then
					draws[index](save)
				end
			end
		end
		sparkle = function()
			for index, page in pages do
				if page.Visible then
					Ui.sparks(panel:FindFirstChild(`Tab_{names[index]}`) :: GuiObject, Ui.GOLD)
				end
			end
		end
		if tab and tab > 1 then
			(Ui.turnPage :: (number) -> ())(tab - 1)
		end
		pages[4]:GetPropertyChangedSignal("Visible"):Connect(function()
			task.defer(function() -- dopo che le linguette hanno finito
				if panel.Parent and pages[4].Visible then
					Gifts.open(save, 4)
				end
			end)
		end)
	end
	draw()
	local mine = function(new: Rules.Save)
		save = new
		draw()
	end
	redraw = mine
	won = function(_, _)
		Sound.play("jackpot", 1.2, 0.8)
		Sound.buzz("hit")
		sparkle()
	end
	local open = true
	task.spawn(function() -- il conto alla rovescia
		while open do
			task.wait(1)
			if open then
				draw()
			end
		end
	end)
	panel.Destroying:Once(function()
		open = false
		if redraw == mine then -- un'altra finestra dei regali può aver già preso il posto
			redraw, won = nil, nil
		end
	end)
end

Net.Gift.OnClientEvent:Connect(function(what: string, a: any, b: any)
	if what == "spin" then
		if land then
			land(a, b)
		end
	elseif won then
		won(what, a)
	end
end)

return Gifts
