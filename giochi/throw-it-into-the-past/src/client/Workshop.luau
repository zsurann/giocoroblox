--!strict
-- L'officina e la capsula del tempo: la finestra con le due linguette, i posti nel cortile e le scene di quando si usano.
-- Decide tutto il server (Net.Workshop); qui si sceglie e si guarda.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Cinematic = require(script.Parent.Cinematic)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Flair = require(script.Parent.Flair)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Net = require(ReplicatedStorage.Shared.Net)
local Lens = require(script.Parent.Lens)
local Overlay = require(script.Parent.Overlay)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local build, creature = Builder.build, Builder.creature

local make, round, text, title = Ui.make, Ui.round, Ui.text, Ui.title
local COLUMNS, ROWS = 4, 2 -- caselle in vista
local ANVIL = 4 -- altezza dell'incudine
local WHITE, GOLD = Color3.new(1, 1, 1), Color3.fromHex("FFD23F")
local WORDS = { [1] = "Normal" }

export type Item = { key: string, find: Rules.Find, ready: boolean, share: number }

local Workshop = {}
Workshop.busy = false
Workshop.onBusy = nil :: ((boolean) -> ())? -- una scena comincia o finisce
Workshop.save = nil :: Rules.Save?
Workshop.onScene = nil :: (() -> ())? -- prima di una scena: chi ha una finestra aperta la chiude

local player = Players.LocalPlayer
local close: (() -> ())?

local function markName(mark: number): string
	return WORDS[mark] or string.upper(Config.marks[mark].id)
end

-- I reperti che si possono fondere, quelli pronti per primi; poi quelli a cui manca meno.
local function fusable(save: Rules.Save): { Item }
	local list: { Item } = {}
	for key, find in save.finds do
		local cost = Config.fuse[find.mark]
		if cost then
			local spare = find.copies - 1
			table.insert(list, { key = key, find = find, ready = spare >= cost, share = math.min(spare / cost, 1) })
		end
	end
	table.sort(list, function(a: Item, b: Item)
		if a.share ~= b.share then
			return a.share > b.share
		end
		return a.key < b.key
	end)
	return list
end

-- I reperti da seppellire: i più preziosi prima, perché è lì che la capsula rende.
local function buriable(save: Rules.Save): { Item }
	local list: { Item } = {}
	for key, find in save.finds do
		if find.mark < Config.capsule.top then
			table.insert(list, { key = key, find = find, ready = true, share = 1 })
		end
	end
	local function worth(item: Item): number
		local object, era = Rules.parse(item.key)
		return if object and era then Rules.findIncome(object, era, item.find) else 0
	end
	table.sort(list, function(a: Item, b: Item)
		return worth(a) > worth(b)
	end)
	return list
end

-- Quante cose si possono fare adesso: il bollino sul tasto.
function Workshop.ready(save: Rules.Save): number
	local count = 0
	for _, item in fusable(save) do
		count += if item.ready then 1 else 0
	end
	return count + (if Workshop.canDig(save) then 1 else 0)
end

function Workshop.canDig(save: Rules.Save): boolean
	local buried = save.capsule
	return buried ~= nil
		and Rules.capsuleLeft(buried, workspace:GetServerTimeNow()) <= 0
		and Rules.canReceive(save, buried.key)
end

local function clock(seconds: number): string
	return string.format("%02d:%02d:%02d", seconds // 3600, seconds % 3600 // 60, seconds % 60)
end

-- Prima e dopo, uno accanto all'altro, con la freccia: com'è adesso e cosa diventa.
local function compare(parent: Frame, key: string, size: number, mark: number, turns: { () -> () })
	for step = 0, 1 do
		local cell: Frame = make("Frame", {
			Position = UDim2.fromScale(0.03 + step * 0.52, 0.04),
			Size = UDim2.fromScale(0.42, 0.36),
			BackgroundColor3 = Ui.rare(size, mark + step, Ui.BLUE),
		}, parent)
		round(cell, 0.12, 2.5)
		Ui.ramp(cell)
		local _, turn = Ui.icon(cell, `beast:{key}`, mark + step)
		table.insert(turns, turn)
		local words = text(parent, 0.01 + step * 0.52, 0.405, 0.46, 0.08)
		words.Text = markName(mark + step)
		words.TextColor3 = Color3.fromHex(Config.marks[mark + step].color)
	end
	Ui.symbol(title(parent, 0.42, 0.12, 0.16, 0.2), "▶")
end

local function clear(page: Frame, turns: { () -> () })
	page:ClearAllChildren()
	table.clear(turns)
end

-- La griglia dei reperti a sinistra; quello toccato lo disegna `pick` a destra.
local function grid(page: Frame, list: { Item }, note: (Item) -> string, pick: (Item, Frame) -> ())
	local rows = math.ceil(#list / COLUMNS)
	local pages = math.max(rows / ROWS, 1)
	local shelf = Ui.shelf(page, UDim2.fromScale(0, 0), UDim2.fromScale(0.66, 1), pages)
	local detail: Frame = make("Frame", {
		Name = "Detail",
		Position = UDim2.fromScale(0.68, 0),
		Size = UDim2.fromScale(0.32, 1),
		BackgroundColor3 = Ui.SLATE,
	}, page)
	round(detail, 0.06, 2.5)
	local strokes: { UIStroke } = {}
	local built = 0
	local function add(index: number, item: Item)
		local row = (index - 1) // COLUMNS
		local cell = Ui.button(
			shelf,
			item.key,
			UDim2.fromScale(0.01 + (index - 1) % COLUMNS * 0.243, (row + 0.02) / (ROWS * pages)),
			UDim2.fromScale(0.228, 0.93 / (ROWS * pages)),
			Ui.BLUE
		)
		Ui.find(cell, `beast:{item.key}`, item.find.size, item.find.mark, 0.6, 0.2)
		local label = text(cell, 0.03, 0.79, 0.94, 0.19)
		label.Text = note(item)
		label.TextColor3 = if item.ready then Ui.LIME else WHITE
		strokes[index] = cell:FindFirstChildOfClass("UIStroke") :: UIStroke
		local function choose()
			for each, stroke in strokes do
				stroke.Color = if each == index then WHITE else Ui.DARK
			end
			detail:ClearAllChildren()
			round(detail, 0.06, 2.5)
			pick(item, detail)
		end
		cell.Activated:Connect(choose)
		if index == 1 then
			task.defer(choose)
		end
	end
	local function fill() -- ogni casella è un modello: si costruiscono solo quelle che si stanno per vedere
		local line = shelf.AbsoluteWindowSize.Y / ROWS
		local last = if line > 0 then math.ceil(shelf.CanvasPosition.Y / line) + ROWS + 1 else ROWS + 1
		while built < math.min(#list, last * COLUMNS) do
			built += 1
			add(built, list[built])
		end
	end
	shelf:GetPropertyChangedSignal("CanvasPosition"):Connect(fill)
	fill()
end

local function drawFuse(page: Frame, save: Rules.Save, turns: { () -> () })
	local list = fusable(save)
	if #list == 0 then
		title(page, 0.05, 0.3, 0.9, 0.16).Text = "Nothing to fuse yet"
		text(page, 0.05, 0.5, 0.9, 0.09).Text = "Catch the same creature again to get copies"
		return
	end
	grid(page, list, function(item)
		return `{item.find.copies - 1}/{Config.fuse[item.find.mark]} copies`
	end, function(item, detail)
		table.clear(turns)
		local cost = Config.fuse[item.find.mark]
		compare(detail, item.key, item.find.size, item.find.mark, turns)
		local find, object, era = item.find, Rules.parse(item.key)
		local copies = math.max(find.copies, cost + 1) -- se ne mancano, conta com'è quando ci saranno
		local function worth(mark: number, left: number): number
			return Rules.findIncome(object :: number, era :: number, { copies = left, size = find.size, mark = mark })
		end
		local gain = worth(find.mark + 1, copies - cost) / worth(find.mark, copies)
		local more = text(detail, 0.04, 0.495, 0.92, 0.09)
		more.Text, more.TextColor3 = `x{math.floor(gain * 100 + 0.5) / 100} cash for this find`, Ui.LIME
		Ui.bar(detail, 0.06, 0.595, 0.88, 0.09, if item.ready then Ui.GREEN else Ui.PINK)(
			item.share,
			`{math.min(item.find.copies - 1, cost)}/{cost} spare copies`
		)
		local go = Ui.button(
			detail,
			"Fuse",
			UDim2.fromScale(0.06, 0.715),
			UDim2.fromScale(0.88, 0.255),
			if item.ready then Ui.GREEN else Ui.GREY
		)
		title(go, 0.06, 0.15, 0.88, 0.68).Text = if item.ready then "FUSE!" else `{cost - item.find.copies + 1} MORE`
		go.Activated:Connect(function()
			if item.ready then
				Net.Workshop:FireServer("fuse", item.key, item.find.mark)
			else
				Sound.play("nope")
			end
		end)
	end)
end

local function drawCapsule(page: Frame, save: Rules.Save, turns: { () -> () }): (() -> ())?
	local buried = save.capsule
	if not buried then
		local list = buriable(save)
		if #list == 0 then
			title(page, 0.05, 0.3, 0.9, 0.16).Text = "Nothing to bury yet"
			return nil
		end
		grid(page, list, function(item)
			return markName(item.find.mark)
		end, function(item, detail)
			table.clear(turns)
			compare(detail, item.key, item.find.size, item.find.mark, turns)
			text(detail, 0.04, 0.495, 0.92, 0.1).Text = `Really ages for {Config.capsule.seconds // 3600} hours`
			text(detail, 0.04, 0.6, 0.92, 0.09).Text = "It leaves the museum until then"
			local go = Ui.button(detail, "Bury", UDim2.fromScale(0.06, 0.715), UDim2.fromScale(0.88, 0.255), Ui.GREEN)
			title(go, 0.06, 0.15, 0.88, 0.68).Text = "BURY IT!"
			go.Activated:Connect(function()
				Net.Workshop:FireServer("bury", item.key)
			end)
		end)
		return nil
	end
	local card: Frame = make("Frame", {
		Name = "Detail",
		Size = UDim2.fromScale(0.4, 1),
		BackgroundColor3 = Ui.SLATE,
	}, page)
	round(card, 0.06, 2.5)
	compare(card, buried.key, buried.size, buried.mark, turns)
	local name = title(card, 0.04, 0.58, 0.92, 0.18)
	name.Text = string.upper(Rules.creatureName(buried.key))
	text(card, 0.04, 0.8, 0.92, 0.12).Text = `{buried.copies} {if buried.copies == 1 then "copy" else "copies"} inside`
	local count = title(page, 0.43, 0.06, 0.55, 0.26)
	local setBar = Ui.bar(page, 0.45, 0.38, 0.51, 0.12, Ui.BLUE)
	local hintLabel = text(page, 0.43, 0.54, 0.55, 0.09)
	local go = Ui.button(page, "Dig", UDim2.fromScale(0.5, 0.68), UDim2.fromScale(0.41, 0.26), Ui.GREY)
	local goText = title(go, 0.06, 0.15, 0.88, 0.68)
	go.Activated:Connect(function()
		if Workshop.canDig(save) then
			Net.Workshop:FireServer("dig")
		else
			Sound.play("nope")
		end
	end)
	return function()
		local left = Rules.capsuleLeft(buried, workspace:GetServerTimeNow())
		local ready, able = left <= 0, Workshop.canDig(save)
		count.Text = if ready then "READY!" else clock(left)
		count.TextColor3 = if ready then GOLD else WHITE
		setBar(1 - left / Config.capsule.seconds)
		hintLabel.Text = if not ready
			then "It keeps aging while you are away"
			elseif able then "Time has done its magic"
			else "Reach its age first"
		go.BackgroundColor3 = if able then Ui.GREEN else Ui.GREY
		goText.Text = if ready then "DIG IT UP!" else "AGING..."
	end
end

function Workshop.open(tab: "fuse" | "capsule"?)
	local save = Workshop.save
	if not save or Workshop.busy then
		return
	end
	local panel, shut = Ui.panel("WorkshopPanel", "TIME WORKSHOP", Ui.BLUE, "icon_forge", "⚒️")
	close = shut
	local page: Frame = make("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.02, 0.345),
		Size = UDim2.fromScale(0.96, 0.625),
	}, panel)
	local turns: { () -> () } = {}
	local tick: (() -> ())?
	local tabs: { [string]: TextButton } = {}
	local shown = ""
	local function show(which: string)
		shown = which
		clear(page, turns)
		tick = nil
		for name, button in tabs do
			(button:FindFirstChildOfClass("UIStroke") :: UIStroke).Color = if name == which then WHITE else Ui.DARK
			button.BackgroundColor3 = if name == which then Ui.BLUE else Ui.GREY
			button.SelectionOrder = if name == which then -1 else 0
		end
		if which == "fuse" then
			drawFuse(page, save, turns)
		else
			tick = drawCapsule(page, save, turns)
		end
	end
	for index, name in { "fuse", "capsule" } do
		local button = Ui.button(
			panel,
			`Tab_{name}`,
			UDim2.fromScale(0.02 + (index - 1) * 0.49, 0.17),
			UDim2.fromScale(0.47, 0.15),
			Ui.GREY
		)
		text(button, 0.04, 0.16, 0.92, 0.66).Text = if index == 1
			then "FUSE: copies into a rarer find"
			else "TIME CAPSULE: bury and wait"
		tabs[name] = button
		button.Activated:Connect(function()
			show(name)
		end)
	end
	Ui.pager({ tabs.fuse, tabs.capsule }, function()
		show(if shown == "fuse" then "capsule" else "fuse")
	end)
	show(tab or (if Workshop.canDig(save) then "capsule" else "fuse"))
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

-- Il proprio museo: dove si svolgono le scene.
local function ground(): CFrame?
	for index = 1, Config.maxPlayers do
		local plot = workspace:WaitForChild("Map"):FindFirstChild(`Plot{index}`)
		if plot and plot:GetAttribute("Owner") == player.UserId then
			return Hall.origin(index)
		end
	end
	return nil
end

-- Una creatura che si può muovere e ingrandire a piacere; vive finché dura la scena.
export type Actor = { model: Model, entry: any }
local function actor(folder: Folder, key: string, scale: number, mark: number?): Actor
	local model = creature(key, CFrame.identity, scale, mark)
	model.Parent = folder
	return { model = model, entry = Alive.entry(model) }
end
local function act(who: Actor, frame: CFrame, scale: number)
	who.model:ScaleTo(math.max(scale, 0.02))
	who.model:PivotTo(frame)
	Alive.pose(who.entry, os.clock())
end

-- La camera gira attorno a un punto davanti a `spot`.
local function orbit(spot: CFrame, angle: number, distance: number, height: number, look: number, fov: number)
	local eye = (spot * CFrame.Angles(0, angle, 0) * CFrame.new(0, height, distance)).Position
	local center = spot.Position + Vector3.new(0, look, 0)
	Cinematic.shoot(CFrame.lookAt(eye, center), fov, center)
end

-- Il reperto finito, fermo in trionfo: raggi, coriandoli e il suo nuovo nome.
local function triumph(spot: CFrame, who: Actor, height: number, key: string, size: number, mark: number, angle: number)
	local color = Color3.fromHex(Rules.color(size, mark))
	local at = spot * CFrame.new(0, height, 0)
	Overlay.dawn()
	Overlay.flash(WHITE, 0.6)
	Lens.look("burst", color, 0.1)
	Lens.pulse(9)
	Sound.play("jackpot")
	Sound.play("boom", 1.2, 0.7)
	Sound.buzz("hit")
	Effects.shake = 1.2
	Effects.shockwave(at, color, 26, 0.8)
	Effects.confetti(at.Position + Vector3.new(0, 4, 0), 0.7)
	Effects.stars(at.Position + Vector3.new(0, 3, 0), color, 3)
	local banner = title(Ui.gui, 0.1, 0.03, 0.8, 0.17)
	banner.Text, banner.TextColor3 = string.upper(Rules.creatureName(key)), WHITE
	local rare = title(Ui.gui, 0.15, 0.19, 0.7, 0.12)
	rare.Text, rare.TextColor3 = `{markName(mark)}!`, color
	Ui.letters(banner, "drop")
	Ui.letters(rare, "slam")
	Overlay.streak(color, 0.55)
	-- più è raro più è grande; la camera arretra un po' meno, e resta intero
	local rarer = (Rules.grandeur(size, mark) - 1) / 2
	Effects.animate(1.9, function(progress, time)
		local grow = (0.55 + 0.45 * (1 - math.exp(-7 * time) * math.cos(time * 14))) * (1 + rarer)
		act(who, at * CFrame.new(0, math.sin(time * 3) * 0.3, 0) * CFrame.Angles(0, time * 1.6, 0), grow)
		local kick = math.exp(-4 * time) -- si spalanca sul colpo e si posa
		orbit(
			spot,
			angle + progress * 0.35,
			(21 - progress * 2) * Lens.dolly(60, 60 + 16 * kick) * (1 + 0.8 * rarer),
			height + 6,
			height + 3,
			60 + 16 * kick
		)
	end)
	banner:Destroy()
	rare:Destroy()
end

-- Le copie spiraleggiano nell'incudine, il martello batte tre volte, il reperto rinasce più raro.
local function fuseScene(folder: Folder, spot: CFrame, key: string, size: number, mark: number)
	local color = Color3.fromHex(Rules.color(size, mark))
	local anvil = spot * CFrame.new(0, ANVIL, 0)
	local first = actor(folder, key, 0.42, mark - 1) -- sotto i martelli ci stanno quattro stud
	local copies: { Actor } = {}
	local count = math.min(Config.fuse[mark - 1], 6)
	for index = 1, count do
		copies[index] = actor(folder, key, 0.3, mark - 1)
	end
	Sound.play("riser", 1.5)
	Lens.look("hush", color, 0.5)
	Effects.animate(1.25, function(progress, time)
		act(first, anvil * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, time * 2, 0), 1)
		for index, copy in copies do
			local pull = Cinematic.smooth(progress ^ 1.6)
			local angle = index / count * math.pi * 2 + time * (2 + progress * 7)
			local far = 11 * (1 - pull)
			act(
				copy,
				anvil
					* CFrame.Angles(0, angle, 0)
					* CFrame.new(0, 2.4 + math.sin(time * 5 + index) * 0.7, far)
					* CFrame.Angles(0, time * 6, 0),
				1 - pull * 0.85
			)
		end
		Effects.shake = math.max(Effects.shake, progress * 0.35)
		orbit(spot, -0.5 + progress * 0.4, 25 - progress * 6, 9, 6, 64)
	end)
	for _, copy in copies do
		copy.model:Destroy()
	end
	-- tre colpi, tre inquadrature: di lato rasoterra, dall'altra parte, e l'ultimo dall'alto, al rallentatore
	local shots = { { -0.9, 15, 3 }, { 0.95, 14, 4 }, { 0.1, 12, 12 } }
	for blow, shot in shots do
		Sound.play("slam", 1.1 + blow * 0.15)
		Sound.play("crack", 1 + blow * 0.2, 0.5)
		Sound.buzz("tap")
		Effects.shake = 0.4 + blow * 0.25
		Effects.shockwave(anvil, color:Lerp(WHITE, 0.4), 8 + blow * 4, 0.4)
		Effects.stars(anvil.Position + Vector3.new(0, 2, 0), GOLD, 1.2 + blow * 0.5)
		Flair.sparks(anvil.Position + Vector3.new(0, 1, 0), color, 0.6 + blow * 0.25)
		Lens.pulse(4 + blow * 2)
		if blow == 3 then
			Overlay.black(color, 0.42)
		end
		Effects.animate(if blow == 3 then 0.42 else 0.3, function(progress, time)
			local squash = 1 - 0.22 * math.exp(-9 * time) * math.cos(time * 30)
			act(first, anvil * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, blow * 1.3 + progress * 0.3, 0), squash)
			orbit(
				spot,
				shot[1] + progress * 0.12,
				shot[2] - progress,
				shot[3],
				ANVIL + 1,
				58 + 10 * math.exp(-7 * time)
			)
		end)
	end
	first.model:Destroy()
	triumph(spot, actor(folder, key, 0.95, mark), 12.5, key, size, mark, 0.2)
end

-- La capsula: sale dal pozzo o ci sprofonda, con il coperchio che si apre o si chiude.
local function pod(folder: Folder, spot: CFrame): (number, number) -> ()
	local parts: { [string]: Model } = {}
	for _, name in { "capsule_pod", "capsule_lid" } do
		if Meshes.models[name] then
			parts[name] = build(name, spot, 1)
			parts[name].Parent = folder
		end
	end
	return function(up, open)
		local base = spot * CFrame.new(0, up, 0)
		if parts.capsule_pod then
			parts.capsule_pod:PivotTo(base)
		end
		if parts.capsule_lid then
			parts.capsule_lid:PivotTo(
				base * CFrame.new(-open * 3, open * 5, 0) * CFrame.Angles(0, open * 5, open * 1.2)
			)
		end
	end
end

local SUNK = -7
local function buryScene(folder: Folder, spot: CFrame, key: string, mark: number)
	local move = pod(folder, spot)
	local find = actor(folder, key, 0.6, mark)
	Sound.play("swing", 0.8)
	Lens.look("hush", GOLD, 0.5)
	Flair.pour(spot.Position + Vector3.new(0, 1.5, 0), true, GOLD, 1.3)
	Effects.animate(1.1, function(progress)
		local down = Cinematic.smooth((progress - 0.35) / 0.65)
		move(0, 1)
		act(
			find,
			spot * CFrame.new(0, 13 - down * 11.5, 0) * CFrame.Angles(0, progress * 7, 0),
			(0.4 + 0.6 * Cinematic.smooth(progress * 3)) * (1 - down * 0.6)
		)
		orbit(spot, 0.9 - progress * 0.7, 25 - progress * 8, 13 - progress * 6, 8 - down * 4, 62) -- scende con lui
	end)
	find.model:Destroy()
	Effects.animate(0.35, function(progress)
		move(0, 1 - Cinematic.smooth(progress))
		orbit(spot, 0.2, 21, 9, 5, 62)
	end)
	Sound.play("slam", 1.4)
	Sound.play("bell", 0.9)
	Effects.shake = 0.7
	Effects.shockwave(spot * CFrame.new(0, 1, 0), GOLD, 14, 0.5)
	Lens.pulse(6)
	Effects.animate(1, function(progress)
		move(SUNK * Cinematic.smooth(progress), 0)
		Effects.shake = math.max(Effects.shake, 0.25)
		orbit(spot, 0.2 + progress * 0.35, 17 + progress * 9, 7 + progress * 9, 4, 62 + 8 * progress) -- si alza e lo lascia al tempo
	end)
	Sound.play("rubble", 1.2, 0.6)
	Effects.puff(spot.Position + Vector3.new(0, 1, 0))
end

local function digScene(folder: Folder, spot: CFrame, key: string, size: number, mark: number)
	local move = pod(folder, spot)
	local color = Color3.fromHex(Rules.color(size, mark))
	move(SUNK, 0)
	Sound.play("rubble")
	Sound.play("riser", 1.2)
	Lens.look("hush", color, 0.5)
	Flair.pour(spot.Position + Vector3.new(0, 1, 0), false, color, 1.9)
	Effects.animate(1.4, function(progress, time)
		local up = Cinematic.smooth(progress)
		move(SUNK * (1 - up), 0)
		Effects.shake = math.max(Effects.shake, 0.3 + progress * 0.3)
		orbit(spot, 0.6 - progress * 0.4, 26 - progress * 7, 10 - progress * 2, 3 + progress * 2, 64)
		if time % 0.25 < 0.03 then
			Effects.stars(spot.Position + Vector3.new(0, 1.5, 0), color, 1.2)
		end
	end)
	Sound.play("heart", 1.3)
	if math.max(size, mark) >= 3 then
		task.delay(0.22, Overlay.black, color, 0.28)
	end
	Effects.animate(0.5, function(progress)
		local tremble = math.sin(progress * 60) * 0.12 * progress
		move(tremble, 0)
		orbit(spot, 0.2, 19 - progress * 4, 8, 5, 60 - progress * 8)
	end)
	local find = actor(folder, key, 0.95, mark)
	act(find, spot * CFrame.new(0, 3, 0), 0.05)
	task.spawn(Effects.animate, 0.5, function(progress: number)
		move(0, Cinematic.smooth(progress))
	end)
	triumph(spot, find, 5.5, key, size, mark, 0.2)
end

-- Una scena nel proprio cortile: chiude le finestre, ferma il gioco, disegna e rimette tutto com'era. La usano anche le Spedizioni.
function Workshop.perform(draw: (Folder, CFrame) -> ())
	local home = ground()
	local camera = workspace.CurrentCamera
	if not home or not camera or Workshop.busy then
		return
	end
	if close then
		close()
	end
	if Workshop.onScene then
		Workshop.onScene()
	end
	Workshop.busy = true
	if Workshop.onBusy then
		Workshop.onBusy(true)
	end
	local back = camera.CFrame
	local folder = Instance.new("Folder")
	folder.Name = "Scene"
	folder.Parent = workspace
	Overlay.bars(true, true)
	Overlay.flash(WHITE, 0.3, 0.7)
	local ok, problem = pcall(draw, folder, home)
	folder:Destroy()
	Overlay.dawn()
	Overlay.bars(false)
	Overlay.flash(WHITE, 0.3, 0.6)
	Cinematic.restore(back)
	Workshop.busy = false
	if Workshop.onBusy then
		Workshop.onBusy(false)
	end
	if not ok then
		warn(problem)
	end
end
Net.Workshop.OnClientEvent:Connect(function(action: string, key: string, size: number, mark: number)
	Workshop.perform(function(folder, home)
		if action == "fuse" then
			fuseScene(folder, home * Hall.FORGE * CFrame.new(0, 0.62, 0), key, size, mark)
		elseif action == "bury" then
			buryScene(folder, home * Hall.CAPSULE * CFrame.new(0, 0.62, 0), key, mark)
		else
			digScene(folder, home * Hall.CAPSULE * CFrame.new(0, 0.62, 0), key, size, mark)
		end
	end)
end)

-- Gli stessi ferri servono alle Spedizioni (Voyage)
Workshop.ground, Workshop.actor, Workshop.act, Workshop.orbit = ground, actor, act, orbit
Workshop.grid, Workshop.clock, Workshop.markName = grid, clock, markName

-- Nel cortile: ci si avvicina alla fucina o alla capsula. Sopra il pozzo, quanto manca.
local spots: { { prompt: ProximityPrompt, at: CFrame } } = {}
for index, info in { { "Fuse copies", "Time forge" }, { "Bury or dig", "Time capsule" } } do
	local point = Instance.new("Attachment")
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText = info[1], info[2]
	prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.F, Enum.KeyCode.ButtonX
	prompt.MaxActivationDistance = 13
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Parent = point
	point.Parent = workspace.Terrain
	spots[index] = { prompt = prompt, at = (if index == 1 then Hall.FORGE else Hall.CAPSULE) * CFrame.new(0, 5, 5) }
	prompt.Triggered:Connect(function()
		if not Ui.isPanelOpen() then
			Workshop.open(if index == 1 then "fuse" else "capsule")
		end
	end)
end
local signSpot = Instance.new("Attachment")
signSpot.Parent = workspace.Terrain
local sign = Instance.new("BillboardGui")
sign.Name = "CapsuleSign"
sign.Size = UDim2.fromScale(13, 4)
sign.MaxDistance = 130
sign.LightInfluence = 0
sign.Adornee = signSpot
sign.Enabled = false
sign.Parent = workspace.Terrain
local signText = Hall.label(sign, "", 0, 0.55)
local signNote = Hall.label(sign, "TIME CAPSULE", 0.58, 0.38)
signNote.TextColor3 = GOLD

local nextLook = 0
RunService.Heartbeat:Connect(function()
	if os.clock() < nextLook then
		return
	end
	nextLook = os.clock() + 0.5
	local home, save = ground(), Workshop.save
	for _, spot in spots do
		spot.prompt.Enabled = home ~= nil and save ~= nil and not Workshop.busy
		if home then
			(spot.prompt.Parent :: Attachment).WorldPosition = (home * spot.at).Position
		end
	end
	local buried = save and save.capsule
	sign.Enabled = home ~= nil and buried ~= nil and not Workshop.busy
	if home and buried then
		signSpot.WorldPosition = (home * Hall.CAPSULE * CFrame.new(0, 7, 0)).Position
		local left = Rules.capsuleLeft(buried, workspace:GetServerTimeNow())
		signText.Text = if left > 0 then clock(left) else "READY!"
		signText.TextColor3 = if left > 0 then WHITE else Ui.LIME
	end
end)

return Workshop
