--!strict
-- Il tutorial. Da HOW TO PLAY una storia di sette secondi, in basso: la rete vola nel Portale, torna con una
-- creatura dentro, si apre, e la creatura fa soldi. Poi una mano mostra dove toccare, un passo alla volta (Rules.lesson), fino alla prima
-- clessidra. I passi li conta il server; qui si disegna e basta.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Flair = require(script.Parent.Flair)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Hud = require(script.Parent.Hud)
local Profile = require(script.Parent.Profile)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Training = require(script.Parent.Training)
local Ui = require(script.Parent.Ui)
local Workshop = require(script.Parent.Workshop)

local make, round, text, title = Ui.make, Ui.round, Ui.text, Ui.title
local format = EconomyMath.formatNumber
local WHITE, DARK, GOLD, NIGHT = Ui.WHITE, Ui.DARK, Ui.GOLD, Ui.NIGHT
local CENTER = Vector2.new(0.5, 0.5)
local PRESS = 1.2 -- secondi tra un tocco della mano e il successivo
local STEPS = 4
local player = Players.LocalPlayer

local Tutorial = {
	telling = false, -- la storia iniziale è sullo schermo
	onBusy = nil :: ((boolean) -> ())?, -- mentre si racconta l'interfaccia si fa da parte
}

local function smooth(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
-- Arriva un po' oltre e torna: il rimbalzo di tutto ciò che compare.
local function spring(x: number): number
	x = math.clamp(x, 0, 1) - 1
	return 1 + 2.7 * x ^ 3 + 1.7 * x ^ 2
end

local layer: Frame = make("Frame", {
	Name = "Tutorial",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	ZIndex = 40, -- sopra anche alle finestre: la mano indica dentro la bancarella
}, Ui.gui)
Ui.screen(layer)

local function disc(parent: Instance, x: number, y: number, size: number, color: Color3, z: number): Frame
	local frame: Frame = make("Frame", {
		AnchorPoint = CENTER,
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(size, size),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = color,
		ZIndex = z,
	}, parent)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame)
	return frame
end

-- La storia: quattro medaglioni, e la rete che passa dall'uno all'altro.
local STOPS = { 0.125, 0.375, 0.625, 0.875 }
local COLORS = { Ui.BLUE, Ui.PURPLE, Ui.PINK, Ui.GREEN }
local WORDS = { "THROW THE NET!", "BACK IN TIME!", "CATCH A PET!", "EARN CASH!" }
local MIDDLE = 0.31 -- altezza dei medaglioni nel riquadro
local LOOP = 8.6 -- dopo quanto ricomincia
-- Quando: salta, parte, entra nel Portale, ne esce, atterra, si apre, partono i soldi, tutto acceso.
local HOP, GO, INTO, OUT, LAND, HATCH, PAY, DONE = 0.9, 1.7, 2.3, 3.2, 3.8, 4.5, 5.4, 6.7

local function story(key: string, onEnd: () -> ())
	local sheet: Frame = make("Frame", {
		Name = "Story",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.98),
		Size = UDim2.fromScale(0.94, 0.56),
		BackgroundColor3 = NIGHT,
		BackgroundTransparency = 0.12,
		SelectionGroup = true,
	}, layer)
	make("UIAspectRatioConstraint", { AspectRatio = 2.9 }, sheet)
	round(sheet, 0.09, 4)
	local size: UIScale = make("UIScale", { Scale = 1 }, sheet)

	local rings: { Frame } = {}
	local lamps: { UIStroke } = {}
	local labels: { TextLabel } = {}
	local sizes: { UIScale } = {}
	for index, x in STOPS do
		local ring = disc(sheet, x, MIDDLE, 0.47, COLORS[index]:Lerp(DARK, 0.45), 2)
		lamps[index] = make("UIStroke", { Color = COLORS[index], Thickness = 3 }, ring)
		Ui.thickness(lamps[index], 3)
		sizes[index] = make("UIScale", {}, ring)
		rings[index] = ring
		labels[index] = title(sheet, x - 0.12, 0.57, 0.24, 0.115)
		labels[index].Text = WORDS[index]
		labels[index].ZIndex = 3
		if index < #STOPS then
			for dot = 1, 3 do
				disc(sheet, x + 0.095 + dot * 0.0153, MIDDLE, 0.022, WHITE, 1).BackgroundTransparency = 0.5
			end
		end
	end
	-- il Portale: tre anelli di sabbia che girano in versi opposti attorno al buio
	local whirls: { UIGradient } = {}
	for index = 1, 3 do
		local whirl = disc(rings[2], 0.5, 0.5, 1.02 - index * 0.22, if index == 3 then DARK else WHITE, 2 + index)
		whirls[index] = make("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("9A5BFF")),
				ColorSequenceKeypoint.new(0.5, Color3.fromHex("35E0FF")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("FF5FD2")),
			}),
			Transparency = NumberSequence.new(0, if index == 3 then 0 else 0.75),
		}, whirl)
	end
	local cash: Frame = make("Frame", {
		AnchorPoint = CENTER,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.92, 0.92),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, rings[4])
	local _, turnCash = Ui.icon(cash, "icon_cash")
	local cashSize: UIScale = make("UIScale", {}, cash)
	local sum = title(rings[4], -0.1, 0.68, 1.2, 0.3)
	sum.TextColor3, sum.ZIndex = Ui.LIME, 6

	local function traveller(): (Frame, UIScale)
		local holder: Frame = make("Frame", {
			AnchorPoint = CENTER,
			Size = UDim2.fromScale(0.46, 0.46),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundTransparency = 1,
			ZIndex = 8,
		}, sheet)
		return holder, make("UIScale", {}, holder)
	end
	local pet, petSize = traveller()
	local _, turnPet = Ui.icon(pet, `beast:{key}`)
	local thrown, thrownSize = traveller()
	local full, fullSize = traveller() -- la stessa rete, di ritorno
	Ui.net(thrown, GOLD)
	Ui.net(full, GOLD)
	local coins: { Frame } = {}
	for index = 1, 6 do
		coins[index] = disc(sheet, 0, 0, 0.085, GOLD, 9)
		round(coins[index], 0.5, 2)
		Ui.symbol(title(coins[index], 0.15, 0.1, 0.7, 0.8), "$")
	end

	local go: TextButton =
		Ui.button(sheet, "LetsGo", UDim2.fromScale(0.33, 0.71), UDim2.fromScale(0.34, 0.25), Ui.GREEN)
	title(go, 0.06, 0.14, 0.88, 0.68).Text = "LET'S GO!"
	local goSize = make("UIScale", {}, go)

	local calm = Ui.calm()
	local cues: { { at: number, act: () -> () } } = {}
	local function cue(at: number, act: () -> ())
		table.insert(cues, { at = at, act = act })
	end
	local function light(index: number)
		lamps[index].Color = GOLD
		Ui.wave(rings[index], COLORS[index])
	end
	cue(HOP, function()
		light(1)
		Sound.play("swing", 1.2, 0.6)
	end)
	cue(GO, function()
		Sound.play("zoom", 1.3, 0.6)
	end)
	cue(INTO, function()
		light(2)
		Ui.sparks(rings[2], COLORS[2])
		Sound.play("era", 1, 0.9)
	end)
	cue(OUT, function()
		Sound.play("zoom", 1.6, 0.5)
	end)
	cue(LAND, function()
		Sound.play("slam", 1.4, 0.5)
	end)
	cue(HATCH, function()
		light(3)
		Ui.sparks(rings[3], COLORS[3])
		Sound.play("pop", 1)
		Sound.play("sparkle", 1.1, 0.8)
	end)
	for index = 1, #coins do
		cue(PAY + index * 0.13 + 0.42, function()
			if index == 1 then
				light(4)
			end
			Sound.play("coin", 0.9 + index * 0.06, 0.8)
		end)
	end
	cue(DONE, function()
		Ui.sparks(rings[4], Ui.LIME)
		Sound.play("found", 1, 0.7)
	end)

	local began, last = os.clock(), -1
	local connection: RBXScriptConnection
	local function draw()
		local now = os.clock() - began
		local time = if calm
			then DONE + 0.6
			else if now < LOOP then now else HOP - 0.4 + (now - LOOP) % (LOOP - HOP + 0.4)
		if time < last then -- si ricomincia da capo, coi medaglioni già accesi
			last = HOP - 0.4
		end
		for _, each in cues do
			if not calm and each.at > last and each.at <= time then
				each.act()
			end
		end
		last = time

		for index, label in labels do -- i medaglioni saltano su uno dopo l'altro; quello del momento respira
			local up = if calm then 1 else spring((now - 0.15 - index * 0.12) / 0.4)
			local from = ({ HOP, INTO, HATCH, PAY + 0.5 })[index]
			local till = ({ INTO, LAND, PAY + 0.5, math.huge })[index]
			local lit = time >= from and time < till
			local beat = if lit then math.exp(-(time - from) * 3) * 0.16 * math.cos((time - from) * 14) else 0
			sizes[index].Scale = math.max(up, 0.01) * (1 + beat)
			label.TextColor3 = if lit or calm then GOLD else WHITE
			label.TextTransparency = 1 - math.clamp(up, 0, 1)
			label.Rotation = if lit and not calm then math.sin((time - from) * 9) * 3 * math.exp(-(time - from)) else 0
		end
		for index, whirl in whirls do
			whirl.Rotation = now * (if index % 2 == 0 then -210 else 160) * (if calm then 0 else 1)
		end

		-- la rete: salta sul posto, vola ad arco e si rimpicciolisce nel Portale
		local fly = smooth((time - GO) / (INTO - GO))
		local hop = if time > HOP and time < GO then math.abs(math.sin((time - HOP) / (GO - HOP) * math.pi * 2)) else 0
		thrown.Position = UDim2.fromScale(
			STOPS[1] + (STOPS[2] - STOPS[1]) * fly,
			MIDDLE - 0.09 * hop - 0.42 * math.sin(fly * math.pi)
		)
		thrown.Rotation = fly * 380 + hop * 8
		thrownSize.Scale = if calm then 1 else math.max(spring((now - 0.4) / 0.4) * (1 - fly ^ 3), 0.001)
		thrown.Visible = calm or fly < 1
		-- ne esce con la creatura dentro, cade, trema e si apre
		local back = smooth((time - OUT) / (LAND - OUT))
		full.Visible = not calm and time > OUT and time < HATCH
		local shake = if time > LAND then ((time - LAND) / (HATCH - LAND)) ^ 2 else 0
		full.Position = UDim2.fromScale(
			STOPS[2] + (STOPS[3] - STOPS[2]) * back + math.sin(time * 70) * 0.004 * shake,
			MIDDLE - 0.42 * math.sin(back * math.pi)
		)
		full.Rotation = (1 - back) * -380 + math.sin(time * 55) * 9 * shake
		fullSize.Scale = math.max(back ^ 0.5 * (1 + 0.22 * shake), 0.001)
		-- la creatura salta fuori e resta a saltellare
		local free = calm or time > HATCH
		pet.Visible = calm or time > OUT
		pet.Position = if free
			then UDim2.fromScale(STOPS[3], MIDDLE - (if calm then 0 else 0.05 * math.abs(math.sin((time - HATCH) * 5))))
			else full.Position
		petSize.Scale = if calm
			then 1.12
			elseif free then 0.6 + 0.52 * spring((time - HATCH) / 0.45)
			else math.max(back ^ 0.5 * 0.6, 0.001)
		-- le monete corrono fino al mucchio, che cresce
		local paid = 0
		for index, coin in coins do
			local at = (time - PAY - index * 0.13) / 0.42
			coin.Visible = not calm and at > 0 and at < 1
			if coin.Visible then
				local run = smooth(at)
				coin.Position = UDim2.fromScale(
					STOPS[3] + (STOPS[4] - STOPS[3]) * run,
					MIDDLE - (0.16 + 0.04 * (index % 3)) * math.sin(run * math.pi)
				)
				coin.Rotation = run * 360
			end
			if calm or at >= 1 then
				paid += 1
			end
		end
		sum.Text = if paid > 0 then `+${paid * 50}` else ""
		local fresh = (time - PAY - 0.42) % 0.13 / 0.13
		cashSize.Scale = if not calm and paid > 0 and paid < #coins then 1.16 - 0.16 * fresh else 1
		if not calm then
			turnPet()
			turnCash()
		end
		-- il tasto c'è da subito; finita la storia chiama
		goSize.Scale = if calm or now < DONE then 1 else 1 + 0.06 * math.sin((now - DONE) * 7) ^ 2
	end
	draw()
	connection = RunService.RenderStepped:Connect(draw)

	if not calm then -- il riquadro sale dal basso e rimbalza
		size.Scale = 0.6
		sheet.Position = UDim2.fromScale(0.5, 1.7)
		Ui.tween(sheet, 0.5, Enum.EasingStyle.Back, { Position = UDim2.fromScale(0.5, 0.98) })
		Ui.tween(size, 0.5, Enum.EasingStyle.Back, { Scale = 1 })
		for index = 1, #STOPS do
			task.delay(0.15 + index * 0.12, Sound.play, "pop", 0.8 + index * 0.14, 0.6)
		end
	end

	local closed = false
	local function close()
		if closed then
			return
		end
		closed = true
		if Ui.window == sheet then
			Ui.window, Ui.back = nil, nil
		end
		Ui.sparks(go, GOLD)
		Sound.play("buy", 1.1)
		Sound.buzz("tap")
		Ui.tween(sheet, 0.32, Enum.EasingStyle.Quad, { Position = UDim2.fromScale(0.5, 1.8) })
		task.delay(0.32, function()
			connection:Disconnect()
			sheet:Destroy()
		end)
		onEnd()
	end
	go.Activated:Connect(close)
	Ui.window, Ui.back = sheet, close -- con il controller è una finestra: A sul tasto, o B
end

-- La mano: disegnata a pezzi, prima l'ombra scura più grande, poi il bianco sopra, così il bordo resta uno solo.
-- `spot` ha la punta del dito al centro: girandolo la mano gira attorno alla punta.
local spot: Frame = make("Frame", {
	Name = "Hand",
	AnchorPoint = CENTER,
	Size = UDim2.fromScale(0.5, 0.5),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 45,
}, layer)
local hand: Frame = make("Frame", {
	AnchorPoint = Vector2.new(0.32, 0),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.36, 0.46),
	BackgroundTransparency = 1,
}, spot)
do
	local GLOVE, CUFF, EDGE = Color3.fromHex("FFF7EA"), Ui.PINK, 0.045
	-- x, y, larghezza, altezza, rotazione, colore
	local shapes: { { any } } = {
		{ 0.27, 0.74, 0.5, 0.26, 0, CUFF },
		{ 0.03, 0.5, 0.34, 0.17, 42, GLOVE },
		{ 0.18, 0.42, 0.7, 0.4, 0, GLOVE },
		{ 0.21, 0, 0.22, 0.62, 0, GLOVE },
		{ 0.41, 0.3, 0.2, 0.3, 0, GLOVE },
		{ 0.57, 0.33, 0.19, 0.3, 0, GLOVE },
		{ 0.71, 0.38, 0.18, 0.28, 0, GLOVE },
	}
	for pass = 1, 2 do
		for _, shape in shapes do
			local grow = if pass == 1 then EDGE else 0
			local piece: Frame = make("Frame", {
				Position = UDim2.fromScale(shape[1] - grow, shape[2] - grow * 0.78),
				Size = UDim2.fromScale(shape[3] + grow * 2, shape[4] + grow * 1.56),
				Rotation = shape[5],
				BackgroundColor3 = if pass == 1 then DARK else shape[6],
				BorderSizePixel = 0,
				ZIndex = pass,
			}, hand)
			make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, piece)
		end
	end
	for _, x in { 0.43, 0.585, 0.725 } do -- le pieghe tra le dita
		make("Frame", {
			Position = UDim2.fromScale(x - 0.012, 0.42),
			Size = UDim2.fromScale(0.024, 0.16),
			BackgroundColor3 = Color3.fromHex("C9B8D8"),
			BorderSizePixel = 0,
			ZIndex = 3,
		}, hand)
	end
end
local ripple = disc(layer, 0.5, 0.5, 0.1, GOLD, 44)
ripple.BackgroundTransparency, ripple.Visible = 1, false
local rippleLine: UIStroke = make("UIStroke", { Color = GOLD }, ripple)
Ui.thickness(rippleLine, 5)
-- L'anello che respira attorno al tasto giusto
local halo: Frame = make("Frame", {
	Name = "Halo",
	AnchorPoint = CENTER,
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 43,
}, layer)
make("UICorner", { CornerRadius = UDim.new(0.2, 0) }, halo)
local haloLine: UIStroke = make("UIStroke", { Color = GOLD }, halo)
Ui.thickness(haloLine, 4)

-- Il cartellino del passo: numero, cosa fare, e una barra se c'è da aspettare.
local card: Frame = make("Frame", {
	Name = "Step",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.015),
	Size = UDim2.fromScale(0.48, 0.13),
	BackgroundColor3 = NIGHT,
	Visible = false,
	ZIndex = 42,
}, layer)
make("UIAspectRatioConstraint", { AspectRatio = 7 }, card)
round(card, 0.3, 3)
local medal = disc(card, 0.075, 0.5, 1.02, GOLD, 2)
round(medal, 0.5, 3)
local number = title(medal, 0.12, 0.14, 0.76, 0.72)
number.ZIndex = 3
local doing = title(card, 0.165, 0.1, 0.81, 0.56)
doing.Name = "Task"
doing.ZIndex = 2
local dots: { Frame } = {}
for index = 1, STEPS do
	dots[index] = disc(card, 0.5 + (index - (STEPS + 1) / 2) * 0.05, 0.82, 0.16, DARK, 2)
end
local waitSpot: Frame = make("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.19, 0.7),
	Size = UDim2.fromScale(0.76, 0.24),
	Visible = false,
	ZIndex = 3,
}, card)
local waitBar = Ui.bar(waitSpot, 0, 0, 1, 1, Ui.GREEN)

-- Le frecce per terra, dal giocatore al tappeto della bancarella
local ARROWS, GAP = 9, 4.2
local path = Instance.new("Folder")
path.Name = "TutorialPath"
local chevrons: { { left: Part, right: Part } } = {}
local function slab(): Part
	return make("Part", {
		Size = Vector3.new(0.7, 0.2, 2.3),
		Color = GOLD,
		Material = Enum.Material.SmoothPlastic,
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
	}, path)
end
for index = 1, ARROWS do
	chevrons[index] = { left = slab(), right = slab() }
end
local function drawPath(from: Vector3, to: Vector3, time: number)
	local flat = (to - from) * Vector3.new(1, 0, 1)
	local far = flat.Magnitude
	if far < 1 then
		path.Parent = nil
		return
	end
	path.Parent = workspace
	local ahead = CFrame.lookAt(from, from + flat)
	for index, each in chevrons do
		local along = (index - 1 + time * 1.4 % 1) * GAP + 2.5
		local seen = if along > far - 1.5
			then 1
			else math.clamp(1 - math.sin(along / (ARROWS * GAP) * math.pi) * 1.3, 0, 1)
		local tip = ahead * CFrame.new(0, 0.12 * math.sin(time * 6 - index), -along)
		each.left.CFrame = tip * CFrame.Angles(0, math.rad(42), 0) * CFrame.new(0, 0, 1.1)
		each.right.CFrame = tip * CFrame.Angles(0, math.rad(-42), 0) * CFrame.new(0, 0, 1.1)
		each.left.Transparency, each.right.Transparency = seen, seen
	end
end

local powerBar = Ui.gui:FindFirstChild("PowerBar", true) :: GuiObject
local toastPill = Ui.gui:FindFirstChild("Toast", true) :: GuiObject
local ownerBanner = Ui.gui:FindFirstChild("OwnerBanner", true) :: GuiObject
local save: Rules.Save?
local lesson: number? -- il passo di adesso, nil se non c'è tutorial
local words, stage = "", 0
local lastPress = 0
local shownTime = 0

local function say(line: string, step: number)
	if line == words and step == stage then
		return
	end
	local advanced = step > stage and stage > 0
	words, stage = line, step
	doing.Text, number.Text = line, tostring(step)
	Ui.pop(doing, 0.7, 0.35)
	for index, dot in dots do
		dot.BackgroundColor3 = if index < step then Ui.GREEN elseif index == step then GOLD else DARK
	end
	if advanced then -- un passo fatto: il numero scatta e il cartellino festeggia
		Ui.pop(medal, 1.7, 0.5)
		Ui.sparks(medal, Ui.LIME)
		Sound.play("copy", 1.1, 0.9)
	end
end

type Aim = { x: number, y: number, turn: number, press: number? }
-- La mano su un punto dello schermo. `press`: quanto è premuta, da 0 a 1; se manca batte il tempo da sola.
local function point(at: Aim?, target: GuiObject?, time: number)
	spot.Visible = at ~= nil
	halo.Visible = target ~= nil
	local calm = Ui.calm()
	if target then
		local grow = if calm then 8 else 8 + 5 * math.sin(time * 5)
		local origin = layer.AbsolutePosition
		local middle = target.AbsolutePosition + target.AbsoluteSize / 2 - origin
		halo.Position = UDim2.fromOffset(middle.X, middle.Y)
		halo.Size = UDim2.fromOffset(target.AbsoluteSize.X + grow * 2, target.AbsoluteSize.Y + grow * 2)
		haloLine.Transparency = if calm then 0 else 0.15 + 0.35 * (0.5 - 0.5 * math.sin(time * 5))
	end
	if not at then
		ripple.Visible = false
		return
	end
	local beat = time % PRESS / PRESS
	local down = at.press
		or if calm then 1 elseif beat < 0.45 then smooth(beat / 0.45) ^ 2 else 1 - smooth((beat - 0.55) / 0.4)
	local away = (1 - down) * spot.AbsoluteSize.Y * 0.13
	local angle = math.rad(at.turn)
	spot.Position = UDim2.fromOffset(at.x - math.sin(angle) * away, at.y + math.cos(angle) * away)
	spot.Rotation = at.turn + (1 - down) * 7
	hand.Size = UDim2.fromScale(0.36 * (1 + 0.05 * down), 0.46 * (1 - 0.05 * down)) -- premendo si schiaccia
	if down > 0.97 and time - lastPress > PRESS * 0.6 then
		lastPress = time
		Sound.play("tick", 1.5, 0.35)
	end
	local since = (time - lastPress) / 0.5
	ripple.Visible = since < 1 and not calm
	if ripple.Visible then
		local wide = 0.04 + 0.16 * since ^ 0.5
		ripple.Position = UDim2.fromOffset(at.x, at.y)
		ripple.Size = UDim2.fromScale(wide, wide)
		rippleLine.Transparency = since
	end
end

-- Dove mettere la mano su un tasto: dal lato dove non copre parole.
local function onButton(target: GuiObject): Aim
	local at, size = target.AbsolutePosition - layer.AbsolutePosition, target.AbsoluteSize
	if target.Name == "Buy" then -- da sinistra
		return { x = at.X + size.X * 0.1, y = at.Y + size.Y * 0.55, turn = 90 }
	elseif target.Name == "ThrowNow" then -- da destra
		return { x = at.X + size.X * 0.92, y = at.Y + size.Y * 0.55, turn = -90 }
	end
	return { x = at.X + size.X * 0.68, y = at.Y + size.Y * 0.3, turn = 162 }
end

local function hide()
	card.Visible = false
	point(nil, nil, 0)
	path.Parent = nil
end

local function put(anchorY: number, y: number, x: number)
	card.AnchorPoint = Vector2.new(0.5, anchorY)
	card.Position = UDim2.fromScale(x, y)
end

local guideOrigin: CFrame?
local refreshAt = 0
local party = false -- durante la festa finale la guida alla prossima bancarella aspetta
local function draw(step: number)
	shownTime += step
	local now, current = lesson, save
	if not now then
		local route = Hud.route
		if
			route
			and not party
			and Hud.atHome()
			and not Tutorial.telling
			and not Training.on
			and not Workshop.busy
			and not Ui.isPanelOpen()
			and not Ui.window -- anche il cassetto del MENU
		then
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if shownTime >= refreshAt then
				guideOrigin = Workshop.ground()
				refreshAt = shownTime + 0.5
			end
			local home = guideOrigin
			if root and home then
				local goal = home
						* (if route == "hourglass" then Hall.STALLS.hourglass else Hall.STALLS.trail)
						* Hall.STALL_PAD
					+ Vector3.new(0, 0.35, 0)
				local pos = root.Position
				if math.abs(pos.Y - goal.Y) < 8 then -- da ovunque nella piazza, mai da un altro piano
					drawPath(Vector3.new(pos.X, goal.Y, pos.Z), goal, if Ui.calm() then 0 else shownTime)
					return
				end
			end
		end
		path.Parent = nil
		return
	end
	if not current or now > STEPS or Tutorial.telling then
		return
	end
	local time = shownTime
	local bar: number?
	local note = ""
	local target: GuiObject?
	local aim: Aim?
	local walk: Vector3?
	local shown, silent = true, false
	if Hud.aiming then -- la mano preme proprio quando la gemma è in cima: si impara il tempo guardandola
		local fraction = Rules.cursor(workspace:GetServerTimeNow())
		say(if now == 1 then "TAP AT THE VERY TOP!" else "TOP = BIGGER PETS!", now)
		doing.TextColor3 = if fraction > 0.86 then GOLD else WHITE
		put(1, 0.835, 0.4)
		local tube = powerBar.AbsolutePosition - layer.AbsolutePosition
		local wide, tall = powerBar.AbsoluteSize.X, powerBar.AbsoluteSize.Y
		aim = {
			x = tube.X + wide * 1.12,
			y = tube.Y + tall * 0.08,
			turn = -90,
			press = smooth((fraction - 0.8) / 0.18) :: number?,
		}
	elseif Training.on then
		put(1, 0.79, 0.5)
		doing.TextColor3 = WHITE
		local left = Config.lessons.flips - (current.lifetime.flips + Training.turns)
		if left > 0 then
			say("EVERY FLIP MAKES YOU STRONGER!", 2)
			bar = 1 - left / Config.lessons.flips
			note = `{Config.lessons.flips - left}/{Config.lessons.flips}`
		else
			say("NOW THROW AGAIN!", 3)
			target = Training.next
		end
	elseif Hud.atHome() then
		put(0, (if toastPill.Visible or ownerBanner.Visible then 0.16 else 0.015) + Ui.topRoom, 0.5) -- sotto agli avvisi, se ce ne sono
		doing.TextColor3 = WHITE
		if now == 1 then
			say("THROW THE NET!", 1)
			target = Hud.places.center
		elseif now == 2 then
			say("TRAIN TO THROW FURTHER!", 2)
			target = Hud.places.down
		elseif now == 3 then
			say("YOU ARE STRONGER: THROW AGAIN!", 3)
			target = Hud.places.center
		else
			local price, cash = Config.hourglasses[2].price, Hud.cash()
			if cash < price then
				say("YOUR PETS EARN CASH!", 4)
				bar, note = cash / price, `${format(cash)} / ${format(price)}`
				target = Hud.places.center -- intanto si lancia
			else
				local buy = Ui.window and Ui.window:FindFirstChild("Buy", true)
				if buy and buy:IsA("GuiObject") and Ui.isPanelOpen() then
					target, silent = buy, true -- il negozio spiega già tutto: basta la mano
				elseif Ui.isPanelOpen() then
					shown = false -- sta guardando altro
				else
					say("FOLLOW THE ARROWS!", 4)
					local home = Workshop.ground()
					walk = home and (home * Hall.STALLS.hourglass * Hall.STALL_PAD)
				end
			end
		end
		shown = silent or not Ui.window -- mai sopra a una finestra o al cassetto del MENU
	else
		shown = false -- c'è uno spettacolo: si guarda e basta
	end
	silent = silent or Ui.gui:FindFirstChild("News") ~= nil -- prima si legge chi è nato: mano e frecce restano
	if target and not aim and not Ui.isPanelOpen() or target and target.Name == "Buy" then
		aim = onButton(target)
	end
	card.Visible = shown and not silent
	waitSpot.Visible = bar ~= nil
	for _, dot in dots do
		dot.Visible = bar == nil
	end
	if bar then
		waitBar(math.clamp(bar, 0, 1), note)
	end
	if shown then
		point(aim, target, time)
	else
		point(nil, nil, time)
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if walk and root then
		drawPath(Vector3.new(root.Position.X, walk.Y + 0.35, root.Position.Z), walk + Vector3.new(0, 0.35, 0), time)
	else
		path.Parent = nil
	end
end

-- L'ultimo passo: la festa e i lanci d'oro.
local function celebrate()
	party = true
	hide()
	if Ui.back then -- la clessidra è presa: il negozio si fa da parte
		Ui.back()
	end
	local banner = title(layer, 0.2, 0.17, 0.6, 0.15)
	banner.Text, banner.TextColor3 = "YOU'RE READY!", GOLD
	local prize = text(layer, 0.25, 0.325, 0.5, 0.075)
	prize.Text = `+{Config.lessons.golden} GOLDEN THROWS`
	prize.TextColor3 = Ui.LIME
	Ui.letters(banner, "slam")
	Ui.pop(prize, 0.3, 0.6)
	Ui.sparks(prize, GOLD)
	Flair.collected(GOLD)
	Sound.play("jackpot")
	Sound.buzz("boom")
	task.delay(3, function()
		for _, label in { banner, prize } do
			label:Destroy()
		end
		party = false
	end)
end

function Tutorial.update(new: Rules.Save)
	local old = save
	save = new
	lesson = Rules.lesson(new)
	Hud.coached = lesson ~= nil
	if not lesson then
		if old and not old.taught and new.taught then
			task.spawn(celebrate)
		else
			hide()
		end
	end
end

-- La storia, dalle impostazioni ("HOW TO PLAY"). Aspetta che sia finita.
function Tutorial.play()
	if Tutorial.telling then
		return
	end
	Tutorial.telling = true
	hide()
	if Tutorial.onBusy then
		Tutorial.onBusy(true)
	end
	local thread, over = coroutine.running(), false
	story(Rules.key("lotus", Config.eras[1].id), function()
		over = true
		Tutorial.telling = false
		if Tutorial.onBusy then
			Tutorial.onBusy(false)
		end
		if coroutine.status(thread) == "suspended" then
			task.spawn(thread)
		end
	end)
	if not over then
		coroutine.yield()
	end
end
Profile.onGuide = function()
	task.spawn(Tutorial.play)
end

-- La storia o la festa finale sono sullo schermo.
function Tutorial.busy(): boolean
	return Tutorial.telling or party
end

function Tutorial.wanted(): boolean
	return lesson == 1
end

RunService.RenderStepped:Connect(draw)

return Tutorial
