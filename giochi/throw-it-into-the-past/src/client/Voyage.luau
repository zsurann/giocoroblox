--!strict
-- Le Spedizioni: la finestra con i tre moli, la scelta di chi parte, dove e per quanto, e le due scene: la mongolfiera che sparisce
-- nel tempo e il forziere che torna. Decide tutto il server (Net.Voyage), anche se il giocatore è via.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Cinematic = require(script.Parent.Cinematic)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Parent.Effects)
local Flair = require(script.Parent.Flair)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Lens = require(script.Parent.Lens)
local Net = require(ReplicatedStorage.Shared.Net)
local Overlay = require(script.Parent.Overlay)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local Workshop = require(script.Parent.Workshop)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

local make, round, text, title = Ui.make, Ui.round, Ui.text, Ui.title
local actor, act, orbit, smooth = Workshop.actor, Workshop.act, Workshop.orbit, Cinematic.smooth
local format = EconomyMath.formatNumber
local WHITE, GOLD, TEAL = Color3.new(1, 1, 1), Color3.fromHex("FFD23F"), Color3.fromHex("12B5A6")
local TRIPS, POSTS = Config.voyages.trips, Config.voyages.posts

local Voyage = {}
Voyage.onBack = nil :: ((string) -> ())? -- una spedizione è tornata: l'avviso lo mostra l'HUD
local close: (() -> ())?
local lastEra, lastTrip = 0, 1 -- la scelta di prima, già pronta per quella dopo

local function now(): number
	return workspace:GetServerTimeNow()
end

function Voyage.ready(save: Rules.Save): number
	local count = 0
	for _, voyage in save.voyages do
		count += if Rules.voyageReady(save, voyage, now()) then 1 else 0
	end
	return count
end

local function plural(count: number, one: string, more: string): string
	return `{count} {if count == 1 then one else more}`
end

local function eraName(era: number): string
	return string.upper(Config.eras[era].name)
end
local function eraColor(era: number): Color3
	return Color3.fromHex(Config.eras[era].color)
end

-- Chi può partire: prima quelle fuori dal recinto, e tra loro le più fortunate.
local function travellers(save: Rules.Save): { Workshop.Item }
	local list: { Workshop.Item } = {}
	for key, find in save.finds do
		if not Rules.exploring(save, key) then
			local free = table.find(save.pen, key) == nil
			table.insert(
				list,
				{ key = key, find = find, ready = free, share = Rules.voyageLuck(1, find.size, find.mark) }
			)
		end
	end
	table.sort(list, function(a: Workshop.Item, b: Workshop.Item)
		if a.ready ~= b.ready then
			return a.ready
		end
		return if a.share == b.share then a.key < b.key else a.share > b.share
	end)
	return list
end

-- La scelta: a sinistra le creature, a destra epoca e durata.
local function drawPick(page: Frame, save: Rules.Save, turns: { () -> () })
	local eras: { number } = {}
	for era in Config.eras do
		if Rules.reached(save, era) then
			table.insert(eras, era)
		end
	end
	local place = table.find(eras, lastEra) or #eras
	Workshop.grid(page, travellers(save), function(item)
		return if item.ready then `LUCK x{math.floor(item.share * 100 + 0.5) / 100}` else "IN THE PEN"
	end, function(item, detail)
		table.clear(turns)
		local stand: Frame = make("Frame", {
			Position = UDim2.fromScale(0.04, 0.02),
			Size = UDim2.fromScale(0.34, 0.215),
			BackgroundColor3 = Ui.rare(item.find.size, item.find.mark, Ui.BLUE),
		}, detail)
		round(stand, 0.14, 2.5)
		Ui.ramp(stand)
		local _, turn = Ui.icon(stand, `beast:{item.key}`, item.find.mark)
		table.insert(turns, turn)
		title(detail, 0.41, 0.02, 0.56, 0.115).Text = string.upper(Rules.creatureName(item.key))
		local luck = text(detail, 0.41, 0.14, 0.56, 0.085)
		luck.TextColor3 = Ui.LIME

		local function arrow(name: string, x: number, sign: string, step: number)
			local button = Ui.button(
				detail,
				name,
				UDim2.fromScale(x, 0.26),
				UDim2.fromScale(0.19, 0.18),
				if #eras > 1 then TEAL else Ui.GREY
			)
			Ui.symbol(title(button, 0.1, 0.15, 0.8, 0.7), sign)
			return button, step
		end
		local sky: Frame = make("Frame", {
			Name = "Era",
			Position = UDim2.fromScale(0.25, 0.26),
			Size = UDim2.fromScale(0.5, 0.18),
		}, detail)
		round(sky, 0.17, 2.5)
		Ui.ramp(sky)
		local where, book = title(sky, 0.04, 0.08, 0.92, 0.5), text(sky, 0.04, 0.58, 0.92, 0.34)

		local buttons: { TextButton } = {}
		local gains = text(detail, 0.03, 0.675, 0.94, 0.09)
		gains.TextColor3 = GOLD
		local function draw()
			local era, trip = eras[place], TRIPS[lastTrip]
			lastEra = era
			sky.BackgroundColor3 = eraColor(era):Lerp(Ui.DARK, 0.15)
			where.Text = eraName(era)
			book.Text = `BOOK {Rules.eraFinds(save, era)}/{#Config.objects}`
			for index, button in buttons do
				button.BackgroundColor3 = if index == lastTrip then Ui.ORANGE else Ui.GREY
				local stroke = button:FindFirstChildOfClass("UIStroke") :: UIStroke
				stroke.Color = if index == lastTrip then WHITE else Ui.DARK
			end
			luck.Text =
				`LUCK x{math.floor(Rules.voyageLuck(lastTrip, item.find.size, item.find.mark) * 100 + 0.5) / 100}`
			gains.Text = `+{format(Rules.voyageCash(save, lastTrip))} cash`
				.. (if trip.golden > 0 then `  +{plural(trip.golden, "GOLDEN THROW", "GOLDEN THROWS")}` else "")
		end
		for index, trip in TRIPS do
			local button = Ui.button(
				detail,
				`Trip{index}`,
				UDim2.fromScale(0.04 + (index - 1) * 0.313, 0.465),
				UDim2.fromScale(0.294, 0.195),
				Ui.GREY
			)
			buttons[index] = button
			title(button, 0.05, 0.08, 0.9, 0.5).Text = plural(trip.hours, "HOUR", "HOURS")
			text(button, 0.04, 0.58, 0.92, 0.32).Text = plural(trip.finds, "creature", "creatures")
			button.Activated:Connect(function()
				lastTrip = index
				draw()
				Ui.pop(gains, 0.85, 0.25)
			end)
		end
		for _, info in { { "Before", 0.04, "◀", -1 }, { "After", 0.77, "▶", 1 } } :: { any } do
			arrow(info[1], info[2], info[3], info[4]).Activated:Connect(function()
				place = (place - 1 + info[4]) % #eras + 1
				draw()
				Ui.pop(sky, 0.9, 0.25)
			end)
		end
		local go = Ui.button(detail, "Go", UDim2.fromScale(0.04, 0.78), UDim2.fromScale(0.92, 0.2), Ui.GREEN)
		title(go, 0.06, 0.15, 0.88, 0.68).Text = "SEND!"
		go.Activated:Connect(function()
			Net.Voyage:FireServer("go", item.key, eras[place], lastTrip)
		end)
		draw()
	end)
end

-- I moli: chi è in viaggio, chi è tornato, dove si può ancora partire.
local function drawPosts(page: Frame, save: Rules.Save, turns: { () -> () }, choose: () -> ()): () -> ()
	local clocks: { () -> () } = {}
	local open = Rules.posts(save)
	for index, rebirths in POSTS do
		local voyage = save.voyages[index]
		local card: Frame = make("Frame", {
			Name = `Post{index}`,
			Position = UDim2.fromScale((index - 1) * 0.338, 0),
			Size = UDim2.fromScale(0.324, 1),
			BackgroundColor3 = if voyage
				then eraColor(voyage.era):Lerp(Ui.DARK, 0.35)
				elseif index <= open then TEAL:Lerp(Ui.DARK, 0.3)
				else Ui.SLATE,
		}, page)
		round(card, 0.06, 2.5)
		Ui.ramp(card)
		local name = title(card, 0.04, 0.5, 0.92, 0.12)
		local note = text(card, 0.04, 0.625, 0.92, 0.09)
		local button = Ui.button(card, "Act", UDim2.fromScale(0.08, 0.76), UDim2.fromScale(0.84, 0.2), Ui.GREY)
		local label = title(button, 0.05, 0.15, 0.9, 0.68)
		if voyage then
			local _, turn = Ui.icon(card, `beast:{voyage.key}`, voyage.mark, 0.5)
			table.insert(turns, turn)
			name.Text = eraName(voyage.era)
			local long = TRIPS[voyage.trip].hours * 3600
			local setBar = Ui.bar(card, 0.08, 0.63, 0.84, 0.09, Ui.ORANGE)
			note.Visible = false
			table.insert(clocks, function()
				local left = Rules.voyageLeft(voyage, now())
				local ready = Rules.voyageReady(save, voyage, now())
				setBar(1 - left / long, if left > 0 then Workshop.clock(math.ceil(left)) else "BACK HOME!")
				label.Text = if ready then "OPEN!" elseif left > 0 then "TRAVELING" else "REACH THE AGE"
				button.BackgroundColor3 = if ready then Ui.GREEN else Ui.GREY
			end)
			button.Activated:Connect(function()
				if Rules.voyageReady(save, voyage, now()) then
					Net.Voyage:FireServer("open", index, voyage.at)
				else
					Sound.play("nope")
				end
			end)
		elseif index <= open then
			local _, turn = Ui.icon(card, "voyage_ship", nil, 0.5)
			table.insert(turns, turn)
			name.Text, note.Text = "FREE BALLOON", "It works while you are away!"
			button.BackgroundColor3, label.Text = Ui.GREEN, "EXPLORE!"
			button.Activated:Connect(function()
				if next(save.finds) then
					choose()
				else
					Sound.play("nope")
				end
			end)
		else
			Ui.icon(card, "voyage_ship", nil, 0.5, true)
			name.Text, note.Text = "ONE MORE BALLOON", ""
			label.Text = `REBIRTH {rebirths}`
			button.Activated:Connect(function()
				Sound.play("nope")
			end)
		end
	end
	return function()
		for _, tick in clocks do
			tick()
		end
	end
end

function Voyage.open()
	local save = Workshop.save
	if not save or Workshop.busy then
		return
	end
	local panel, shut = Ui.panel("VoyagePanel", "EXPEDITIONS", TEAL, "icon_voyage", "🎈")
	close = shut
	local page: Frame = make("Frame", {
		Name = "Page",
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.02, 0.18),
		Size = UDim2.fromScale(0.96, 0.79),
	}, panel)
	local turns: { () -> () } = {}
	local tick: (() -> ())?
	tick = drawPosts(page, save, turns, function()
		tick = nil
		table.clear(turns)
		page:ClearAllChildren()
		drawPick(page, save, turns)
	end)
	local drawn = RunService.RenderStepped:Connect(function()
		if tick then
			tick()
		end
		if not Ui.calm() then
			for _, turn in turns do
				turn()
			end
		end
	end)
	panel.Destroying:Once(function()
		drawn:Disconnect()
		if close == shut then
			close = nil
		end
	end)
end

local function shutPanel()
	if close then
		close()
	end
end

-- La mongolfiera di scena: quella ormeggiata si mette da parte finché dura.
local SEAT = CFrame.new(0, 1.05, 0) -- dove sta l'esploratore nella cesta
type Ship = { rider: Workshop.Actor?, move: (CFrame, number) -> (), finish: () -> () }
local function launch(folder: Folder): Ship
	local plot = Effects.plotOf(game:GetService("Players").LocalPlayer.UserId)
	local moored = plot and plot:FindFirstChild("voyage_ship")
	if moored then
		moored.Parent = nil
	end
	local ship = build("voyage_ship", CFrame.identity, 1)
	ship.Parent = folder
	local entry = Alive.entry(ship)
	local made: Ship
	made = {
		rider = nil :: Workshop.Actor?,
		move = function(frame, scale)
			ship:ScaleTo(math.max(scale, 0.02))
			ship:PivotTo(frame)
			Alive.pose(entry, os.clock() * 2.4) -- le ali battono in fretta: è in volo
			if made.rider then
				act(made.rider, frame * CFrame.new(SEAT.Position * scale), scale)
			end
		end,
		finish = function()
			if moored and plot then
				moored.Parent = plot
			end
		end,
	}
	return made
end

local function headline(main: string, color: Color3, second: string): () -> ()
	local top, below = title(Ui.gui, 0.08, 0.04, 0.84, 0.16), title(Ui.gui, 0.15, 0.2, 0.7, 0.09)
	top.Text, top.TextColor3, below.Text, below.TextColor3 = main, color, second, WHITE
	Ui.letters(top, "drop")
	Ui.pop(below, 0.6, 0.35)
	return function()
		top:Destroy()
		below:Destroy()
	end
end

local HIGH = 46 -- a che altezza si apre il passaggio
local function door(spot: CFrame): CFrame
	return spot * CFrame.new(0, HIGH, 0) * CFrame.Angles(math.pi / 2, 0, 0)
end

local function goScene(folder: Folder, spot: CFrame, voyage: Rules.Voyage)
	local color = eraColor(voyage.era)
	local rider = actor(folder, voyage.key, 0.34, voyage.mark)
	local ship = launch(folder)
	local deck = spot * CFrame.new(0, 0.85, 0)
	local seat = deck * SEAT
	-- due saltelli e dentro la cesta: il secondo è quello grande
	local steps = { spot * CFrame.new(5, -0.6, 12), spot * CFrame.new(2.5, -0.6, 8.2), seat }
	Sound.play("riser", 1.5, 0.7)
	for hop = 1, 2 do
		local from, to, high = steps[hop], steps[hop + 1], if hop == 1 then 2.4 else 5.5
		Sound.play("swing", 1.5 + hop * 0.2, 0.6)
		Effects.animate(if hop == 1 then 0.34 else 0.56, function(progress)
			local up = math.sin(progress * math.pi) * high
			local squash = 1 + 0.16 * math.sin(progress * math.pi * 2)
			act(
				rider,
				CFrame.new(from.Position:Lerp(to.Position, progress) + Vector3.new(0, up, 0)) * spot.Rotation,
				squash
			)
			ship.move(deck, 1)
			orbit(spot, 0.75 - (hop - 1 + progress) * 0.12, 25 - (hop - 1 + progress) * 2.5, 6, 6, 62)
		end)
		Effects.puff(to.Position)
	end
	Sound.play("slam", 1.7, 0.6)
	Sound.buzz("tap")
	local clear = headline(
		`OFF TO THE {eraName(voyage.era)}!`,
		color:Lerp(WHITE, 0.35),
		`Back in {plural(TRIPS[voyage.trip].hours, "hour", "hours")}, even while you are away`
	)
	ship.rider = rider
	Lens.look("hush", color, 0.6)
	task.delay(0.5, Flair.assemble, door(spot), 6.5, color, 1.7, 3.2)
	-- la cesta si accuccia, molla gli ormeggi e sale in una spirale sempre più svelta
	Effects.animate(2.5, function(progress, time)
		local dip = -0.55 * math.exp(-5 * time) * math.sin(time * 9)
		local up = math.max(0, (time - 0.35) / 2.15) ^ 2.1 * (HIGH - 9)
		local turn = up / HIGH * math.pi * 2.2
		local far = 5 * math.sin(math.min(up / HIGH, 1) * math.pi)
		local frame = deck * CFrame.new(math.sin(turn) * far, up + dip, math.cos(turn) * far - far * 0.4)
		ship.move(frame * CFrame.Angles(0, turn, math.sin(time * 4) * 0.07), 1)
		if time % 0.14 < 0.02 then
			Effects.stars(frame.Position - Vector3.new(0, 1, 0), GOLD, 0.9)
		end
		local eye = (spot * CFrame.Angles(0, 0.5 - progress * 0.85, 0) * CFrame.new(0, 5 + up * 0.32, 22 + up * 0.36)).Position
		local center = frame.Position + Vector3.new(0, 6, 0)
		Cinematic.shoot(CFrame.lookAt(eye, center), 62 + 8 * progress, center)
	end)
	Sound.play("zoom", 1.3)
	Sound.play("sparkle")
	local top = door(spot).Position
	Effects.animate(0.55, function(progress)
		local gone = smooth(progress)
		local height = HIGH - 9 + gone * 9
		ship.move(
			deck * CFrame.new(0, height, 0) * CFrame.Angles(0, math.pi * 2.2 * 0.8 + gone * 9, 0),
			1 - gone * 0.96
		)
		local eye = (spot * CFrame.Angles(0, -0.35, 0) * CFrame.new(0, 17, 35)).Position
		Cinematic.shoot(CFrame.lookAt(eye, top), 70 - 12 * gone, top)
	end)
	Overlay.flash(color, 0.35, 0.5)
	Effects.shockwave(door(spot) * CFrame.Angles(math.pi / 2, 0, 0), color, 22, 0.7)
	Effects.stars(top, color, 3)
	Sound.play("bell", 1.2)
	Lens.pulse(8)
	folder:ClearAllChildren()
	Effects.animate(1.1, function(progress)
		local eye = (spot * CFrame.Angles(0, -0.35 - progress * 0.06, 0) * CFrame.new(0, 17, 35 + progress * 2)).Position
		Cinematic.shoot(CFrame.lookAt(eye, top), 58, top)
	end)
	clear()
	ship.finish()
end

local FLOOR = 0.25 -- il cortile, visto dal molo
local function openScene(folder: Folder, spot: CFrame, voyage: Rules.Voyage, chest: Rules.Chest)
	local color = eraColor(voyage.era)
	local ship = launch(folder)
	ship.rider = actor(folder, voyage.key, 0.34, voyage.mark)
	local box, lid = build("voyage_chest", CFrame.identity, 1), build("voyage_lid", CFrame.identity, 1)
	box.Parent, lid.Parent = folder, folder
	local deck = spot * CFrame.new(0, 0.9, 0)
	local function put(frame: CFrame, open: number, scale: number)
		box:ScaleTo(scale)
		lid:ScaleTo(scale)
		box:PivotTo(frame)
		lid:PivotTo(frame * CFrame.new(0, 2.68 * scale, -1.72 * scale) * CFrame.Angles(-open * 1.95, 0, 0))
	end
	put(deck - Vector3.new(0, 60, 0), 0, 1)
	Sound.play("riser", 1.4)
	Lens.look("hush", color, 0.4)
	task.spawn(Flair.assemble, door(spot), 6.5, color, 1.15, 2.6)
	local top = door(spot).Position
	-- il passaggio si apre, la mongolfiera ne scende con il forziere appeso
	Effects.animate(1.7, function(progress, time)
		local out = smooth((time - 0.7) / 0.9)
		local height = HIGH - 1 - out * 19
		local frame = deck * CFrame.new(math.sin(time * 5) * 0.8 * out, height, 0) * CFrame.Angles(0, (1 - out) * 7, 0)
		ship.move(frame, 0.04 + 0.96 * out)
		put(frame * CFrame.new(0, -3.6 * out, 0), 0, 0.04 + 0.8 * out)
		local eye = (spot * CFrame.Angles(0, -0.55 + progress * 0.2, 0) * CFrame.new(0, 9, 33)).Position
		local center = top:Lerp(frame.Position, smooth(progress))
		Cinematic.shoot(CFrame.lookAt(eye, center), 66, center)
	end)
	-- lo molla: il forziere cade, la mongolfiera schizza su e poi aspetta dietro
	Sound.play("swing", 0.8)
	local from = HIGH - 20 - 3.6
	local function hover(time: number)
		local rest = 1 - math.exp(-2.4 * time)
		ship.move(
			deck
				* CFrame.new(-13 * rest, HIGH - 20 - 14 * rest + math.sin(time * 2.2) * 0.7, -5 * rest)
				* CFrame.Angles(0, 0.35 * rest, math.sin(time * 3) * 0.05),
			1
		)
	end
	local sky = 0
	Effects.animate(0.5, function(progress, time)
		sky = time
		hover(time)
		put(
			deck
				* CFrame.new(0, from * (1 - progress ^ 2), 0)
				* CFrame.Angles((1 - progress) * 0.5, 0, (1 - progress) * 0.3),
			0,
			0.84 + 0.16 * progress
		)
		orbit(spot, -0.35, 28 - progress * 4, 9, 2 + from * (1 - progress ^ 2) * 0.6, 66)
	end)
	Sound.play("slam", 0.9)
	Sound.play("boom", 1.4, 0.6)
	Sound.buzz("hit")
	Effects.shake = 1
	Effects.puff(deck.Position)
	Effects.shockwave(deck, GOLD, 18, 0.55)
	Lens.pulse(7)
	-- tre colpi da dentro, sempre più forti
	for knock = 1, 3 do
		Sound.play("heart", 1 + knock * 0.18, 0.8)
		Sound.buzz("tap")
		Effects.animate(0.34, function(progress, time)
			hover(sky + time)
			local jump = math.sin(math.min(progress * 1.7, 1) * math.pi)
			put(
				deck
					* CFrame.new(0, jump * 0.35 * knock, 0)
					* CFrame.Angles(0, 0, math.sin(progress * 22) * 0.035 * knock * (1 - progress)),
				jump * 0.05 * knock,
				1
			)
			orbit(spot, -0.3 + knock * 0.05, 22 - (knock - 1 + progress) * 2.2, 7, 4, 60 - knock * 2)
		end)
		sky += 0.34
	end
	-- si spalanca
	Overlay.dawn()
	Overlay.flash(GOLD, 0.5, 0.6)
	Sound.play("jackpot")
	Sound.play("crack", 1.3, 0.6)
	Sound.buzz("boom")
	Effects.shake = 0.8
	Lens.look("burst", GOLD, 0.1)
	Lens.pulse(10)
	Effects.confetti(deck.Position + Vector3.new(0, 7, 0), 0.6)
	task.spawn(Flair.pour, deck.Position + Vector3.new(0, 2.6, 0), false, GOLD, 1.6)
	Effects.popup(deck.Position + Vector3.new(0, 9, 0), `+${format(chest.cash)}`)
	local clear = headline(
		`{eraName(voyage.era)} TREASURE!`,
		GOLD,
		`+${format(chest.cash)}`
			.. (if chest.golden > 0 then `  +{plural(chest.golden, "GOLDEN THROW", "GOLDEN THROWS")}` else "")
	)
	local row: Frame = make("Frame", {
		Name = "Loot",
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.03, 0.76),
		Size = UDim2.fromScale(0.94, 0.21),
	}, Ui.gui)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0.012, 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, row)
	-- una alla volta saltano fuori e si mettono in posa davanti al molo; la più rara per ultima
	local count = #chest.finds
	local STEP, JUMP = if count > 3 then 0.55 else 0.7, 0.62
	local out: { { who: Workshop.Actor, at: CFrame, landed: boolean, find: Rules.Roll } } = {}
	local function land(index: number)
		local item = out[index]
		local find = item.find
		local shade = Color3.fromHex(Rules.color(find.size, find.mark))
		local rare = find.size > 2 or find.mark > 2
		Effects.puff(item.at.Position)
		Effects.shockwave(item.at * CFrame.new(0, 0.3, 0), shade, if rare then 14 else 7, 0.5)
		Effects.stars(item.at.Position + Vector3.new(0, 3, 0), shade, if rare then 2.6 else 1.1)
		Sound.play("tick", 0.9 + index * 0.14)
		Sound.play(if rare then "found" else "copy", 1 + index * 0.05, 0.7)
		Sound.buzz(if rare then "hit" else "tap")
		if rare then
			Lens.pulse(6)
			Effects.shake = 0.5
		end
		local cell: Frame =
			make("Frame", { Name = `Loot{index}`, Size = UDim2.fromScale(1, 1), LayoutOrder = index }, row)
		make("UIAspectRatioConstraint", { AspectRatio = 1.05 }, cell)
		round(cell, 0.12, 2.5)
		Ui.ramp(cell)
		Ui.find(cell, `beast:{find.key}`, find.size, find.mark, 0.6, 0.18)
		local words = text(cell, 0.03, 0.78, 0.94, 0.19)
		local called = Rules.title(find.size, find.mark)
		words.Text = if find.isNew then "NEW!" elseif called == "" then "Normal" else called
		words.TextColor3 = if find.isNew then Ui.LIME else WHITE
		Ui.pop(cell, 0.4, 0.4)
	end
	Effects.animate(0.35 + STEP * (count - 1) + JUMP + 1.7, function(progress, time)
		hover(sky + time)
		put(
			deck,
			1 + 0.12 * math.exp(-5 * time) * math.sin(time * 22),
			1 + 0.12 * math.exp(-6 * time) * math.cos(time * 20)
		)
		for index = 1, count do
			local since = time - 0.35 - (index - 1) * STEP
			if since < 0 then
				break
			end
			if not out[index] then
				local find = chest.finds[index]
				local x = (index - (count + 1) / 2) * (if count > 3 then 4 else 5.2)
				local at = spot * CFrame.new(x, FLOOR - 0.62, 9.5 - math.abs(x) * 0.22)
				out[index] = { who = actor(folder, find.key, 0.46, find.mark), at = at, landed = false, find = find }
				Sound.play("swing", 1.3 + index * 0.1, 0.6)
			end
			local item = out[index]
			local fly = math.min(since / JUMP, 1)
			local start = deck.Position + Vector3.new(0, 2.6, 0)
			local up = math.sin(fly * math.pi) * 6.5
			local after = math.max(since - JUMP, 0)
			local squash = if fly < 1 then smooth(fly * 2.5) else 1 - 0.28 * math.exp(-8 * after) * math.cos(after * 22)
			local spot2 = start:Lerp(item.at.Position, fly) + Vector3.new(0, up, 0)
			act(item.who, CFrame.new(spot2) * item.at.Rotation * CFrame.Angles(0, (1 - fly) * 7, 0), squash)
			if fly == 1 and not item.landed then
				item.landed = true
				land(index)
			end
		end
		orbit(spot, -0.15 + progress * 0.32, 20 + math.min(time, 1) * 3.5, 7.5, 2.4, 58 + 10 * math.exp(-5 * time))
	end)
	clear()
	row:Destroy()
	folder:ClearAllChildren()
	ship.finish()
end

local prompted = false
Net.Voyage.OnClientEvent:Connect(function(what: string, voyage: Rules.Voyage, chest: Rules.Chest?)
	shutPanel()
	Workshop.perform(function(folder, home)
		local spot = home * Hall.DOCK * CFrame.new(0, 0.62, 0)
		if chest then
			openScene(folder, spot, voyage, chest)
		else
			goScene(folder, spot, voyage)
		end
	end)
	if what == "go" and Config.notify.voyage ~= "" and not prompted then
		prompted = true
		pcall(function()
			local service = game:GetService("ExperienceNotificationService")
			if service:CanPromptOptInAsync() then
				service:PromptOptIn()
			end
		end)
	end
end)

-- Nel cortile: ci si avvicina al molo. Sopra, quanto manca al primo ritorno.
local point = Instance.new("Attachment")
point.Parent = workspace.Terrain
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText, prompt.ObjectText = "Explore", "Expeditions"
prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.F, Enum.KeyCode.ButtonX
prompt.MaxActivationDistance = 13
prompt.RequiresLineOfSight = false
prompt.Enabled = false
prompt.Parent = point
prompt.Triggered:Connect(function()
	if not Ui.isPanelOpen() then
		Voyage.open()
	end
end)
local sign = Instance.new("BillboardGui")
sign.Name = "VoyageSign"
sign.Size = UDim2.fromScale(13, 4)
sign.StudsOffsetWorldSpace = Vector3.new(0, 15.5, 0)
sign.MaxDistance = 130
sign.LightInfluence = 0
sign.Adornee = point
sign.Enabled = false
sign.Parent = workspace.Terrain
local signText = Hall.label(sign, "", 0, 0.55)
local signNote = Hall.label(sign, "EXPEDITIONS", 0.58, 0.38)
signNote.TextColor3 = GOLD

local told: { [number]: boolean } = {} -- i ritorni già annunciati, per ora di partenza
task.spawn(function()
	while task.wait(0.5) do
		local home, save = Workshop.ground(), Workshop.save
		prompt.Enabled = home ~= nil and save ~= nil and not Workshop.busy
		sign.Enabled = prompt.Enabled and save ~= nil and #save.voyages > 0
		if home then
			point.WorldPosition = (home * Hall.DOCK * CFrame.new(0, 3, 5)).Position
		end
		if not save then
			continue
		end
		local tell, least = Voyage.onBack, math.huge
		for _, voyage in save.voyages do
			local left = Rules.voyageLeft(voyage, now())
			least = math.min(least, left)
			if left <= 0 and not told[voyage.at] and Rules.voyageReady(save, voyage, now()) and tell then
				told[voyage.at] = true
				tell(`Your explorer is back from the {eraName(voyage.era)}! Open the chest!`)
			end
		end
		if least < math.huge then
			signText.Text = if least > 0 then Workshop.clock(math.ceil(least)) else "READY!"
			signText.TextColor3 = if least > 0 then WHITE else Ui.LIME
		end
	end
end)

return Voyage
