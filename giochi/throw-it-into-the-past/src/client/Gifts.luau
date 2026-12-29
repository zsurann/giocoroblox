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
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local make, text, title = Ui.make, Ui.text, Ui.title
local at = UDim2.fromScale
local DAY = 86400
local SPIN, TURNS = 4, 5 -- secondi di suspense e giri interi
local SLICE = 360 / #Config.gifts.wheel
local COLORS = { Ui.ORANGE, Ui.BLUE, Ui.PURPLE, Ui.TEAL }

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

type Card = { button: TextButton, note: TextLabel, tick: Frame }

-- Una carta che si ritira con un tocco: icona, premio e, in fondo, CLAIM o quanto manca.
local function card(parent: Instance, name: string, x: number, y: number, w: number, h: number, look: { string }): Card
	local button = Ui.button(parent, name, at(x, y), at(w, h), Ui.SLATE)
	Ui.sticker(button, look[1], look[2], 0.5, 0.25, 0.46)
	local words = if w < 0.1 then string.gsub(look[3], " GOLDEN", "") else look[3] -- nella stagione le carte sono strette
	if w > 0.2 then -- larga: tutto su una riga
		words = string.gsub(words, "\n", "  ")
	end
	text(button, 0.04, 0.45, 0.92, 0.27).Text = words
	local note = title(button, 0.05, 0.72, 0.9, 0.18)
	note.Name = "Note"
	local tick = Ui.sticker(button, "icon_check", "✔", 0.84, 0.16, 0.26)
	tick.ZIndex = 4
	return { button = button, note = note, tick = tick }
end

local function paint(item: Card, state: "taken" | "ready" | "wait", words: string)
	item.button.BackgroundColor3 = if state == "ready" then Ui.GREEN else Ui.SLATE
	item.button.BackgroundTransparency = if state == "taken" then 0.5 else 0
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
		cards[index] = card(page, `Play{index}`, x, y, 0.2325, 0.37, { show(save, gift.prize) })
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
		local item = card(page, `Day{index}`, 0.02 + (index - 1) * 0.128, 0, if chest then 0.192 else 0.12, 0.62, look)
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
			Position = at(0.5 + math.sin(angle) * 0.345, 0.5 - math.cos(angle) * 0.345),
			Size = at(0.25, 0.25),
			BackgroundColor3 = COLORS[(index - 1) % #COLORS + 1],
			ZIndex = 2,
		}, disc)
		Ui.round(pad, 0.5, 2)
		local icon, emoji, words = show(save, slice.prize)
		Ui.sticker(pad, icon, emoji, 0.5, 0.2, 0.52)
		text(pad, 0.04, 0.42, 0.92, 0.27).Text = string.gsub(words, " GOLDEN", "")
		local odds = title(pad, 0.14, 0.68, 0.72, 0.25)
		odds.Name, odds.Text, odds.TextColor3 = "Odds", `{slice.weight}%`, Ui.GOLD
		pads[index] = pad
	end
	local hub = make(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = at(0.5, 0.5),
			Size = at(0.16, 0.16),
			BackgroundColor3 = Ui.DARK,
			ZIndex = 3,
		},
		disc
	)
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

	local prize = title(page, 0.62, 0.04, 0.36, 0.38)
	prize.Name = "Prize"
	local note = text(page, 0.62, 0.44, 0.36, 0.13)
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
		prize.Text, prize.TextColor3 = got, Ui.GOLD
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

local function season(page: Frame, save: Rules.Save): (Rules.Save) -> ()
	local LEFT, STEP = 0.13, 0.0855 -- dove comincia la fila, quanto è larga una tappa
	local _, month, seconds = Rules.month(os.time())
	local bar = Ui.bar(page, LEFT, 0, 0.6, 0.13, Color3.fromHex(month.color))
	local name = text(page, 0.01, 0, LEFT - 0.02, 0.13)
	name.Text = month.name
	text(page, 0.75, 0, 0.235, 0.13).Text = `{seconds // DAY}d {seconds % DAY // 3600}h left`
	local cells: { { card: Card, tier: number, premium: boolean } } = {}
	for row, caption in { "FREE", "PREMIUM" } do
		local premium = row == 2
		local y = 0.16 + (row - 1) * 0.31
		title(page, 0.01, y + 0.08, LEFT - 0.02, 0.13).Text = caption
		for tier, info in Config.season.tiers do
			local look = { show(save, if premium then info.premium else info.free, month.look) }
			local item = card(page, `{caption}_{tier}`, LEFT + (tier - 1) * STEP, y, STEP - 0.007, 0.295, look)
			item.button.Activated:Connect(function()
				Net.Gift:FireServer("season", tier, premium)
			end)
			table.insert(cells, { card = item, tier = tier, premium = premium })
		end
	end
	local ways = {}
	for _, source in Config.season.points do
		table.insert(ways, `{source.text} +{source.points}`)
	end
	line(page, 0.36).Text = table.concat(ways, "   ")
	local premium = Ui.button(page, "Premium", at(0.4, 0.77), at(0.25, 0.23), Ui.PURPLE)
	title(premium, 0.06, 0.18, 0.88, 0.58).Text = "PREMIUM"
	premium.Activated:Connect(function()
		Gifts.onShop()
	end)
	local all = claimButton(page, "ClaimSeason", "CLAIM ALL", function()
		Net.Gift:FireServer("season")
	end)
	return function(current)
		local points, tier = Rules.seasonPoints(current), Rules.seasonTier(current)
		local coming = Config.season.tiers[tier + 1]
		local before = if tier > 0 then Config.season.tiers[tier].need else 0
		bar(
			if coming then (points - before) / (coming.need - before) else 1,
			if coming then `{points}/{coming.need}` else "ALL DONE!"
		)
		for _, cell in cells do
			local taken = cell.tier <= (if cell.premium then current.season.paid else current.season.free)
			local open = cell.tier <= tier and (not cell.premium or current.season.premium)
			paint(cell.card, if taken then "taken" elseif open then "ready" else "wait", tostring(cell.tier))
		end
		all.Visible = seasonReady(current) >= 2
		premium.Visible = not current.season.premium
	end
end

function Gifts.open(first: Rules.Save)
	local save = first
	local panel = Ui.panel("GiftsPanel", "GIFTS", Ui.PURPLE, "icon_gift", "🎁")
	local names = { "Free gifts", "Daily", "Wheel", "Season pass" }
	local pages = Profile.tabs(panel, names, Ui.BLUE)
	local badges, draws = {}, {}
	for index, build in { minutes, daily, wheel, season } do
		badges[index] = Ui.badge(panel:FindFirstChild(`Tab_{names[index]}`) :: GuiObject)
		draws[index] = build(pages[index], save)
	end
	local function draw()
		local _, day = Rules.streakDay(save, today())
		for index, count in
			{ playReady(live(save)), if day then 1 else 0, Rules.spins(save, today()), seasonReady(save) }
		do
			badges[index](if count > 0 then tostring(count) else "")
			draws[index](save)
		end
	end
	draw()
	redraw = function(new)
		save = new
		draw()
	end
	won = function(_, _)
		Sound.play("jackpot", 1.2, 0.8)
		Sound.buzz("hit")
		for index, page in pages do
			if page.Visible then
				Ui.sparks(panel:FindFirstChild(`Tab_{names[index]}`) :: GuiObject, Ui.GOLD)
			end
		end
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
		open, redraw, won = false, nil, nil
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
