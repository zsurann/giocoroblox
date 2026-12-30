--!strict
-- La colonna della potenza: la barra su cui si ferma il lancio. Un tubo scuro e liscio;
-- la sabbia sale e scende con la gemma. In cima la fascia PERFECT, e sul bordo la striscia sottile del FROZEN SECOND.
-- Non dice dove si arriva: lo si scopre in volo. Solo aspetto: le regole stanno in Rules.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local make, round, title = Ui.make, Ui.round, Ui.title
local WHITE, DARK, GOLD = Ui.WHITE, Ui.DARK, Ui.GOLD
local CENTER = Vector2.new(0.5, 0.5)
local NIGHT = Color3.fromHex("160B33")
local PERFECT, FRAME = Config.bar.perfect, Config.bar.frame
local SPARKS = 18
local HOME, AWAY = UDim2.fromScale(0.8, 0.5), UDim2.fromScale(1.25, 0.5)
local ICE = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("4FB8F5")),
	ColorSequenceKeypoint.new(0.35, Color3.fromHex("E6FAFF")),
	ColorSequenceKeypoint.new(0.7, Color3.fromHex("8F9BFF")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("4FB8F5")),
})
local FREEZE, FROZEN = 0.09, 0.2 -- FROZEN SECOND: dopo quanto le schegge si fermano a mezz'aria, e per quanto
-- La forza in colore: rosso, arancio, giallo, verde; oro nel PERFECT, ghiaccio nel FROZEN SECOND.
local LADDER = { { 0, "F0453A" }, { 0.3, "FF8A1F" }, { 0.58, "FFD23F" }, { PERFECT, "57D94A" } }

local PowerBar = {}

function PowerBar.color(fraction: number): Color3
	if fraction >= FRAME then
		return Color3.fromHex("5FCBFF")
	elseif fraction >= PERFECT then
		return GOLD
	end
	for index = 2, #LADDER do
		local low, high = LADDER[index - 1] :: { any }, LADDER[index] :: { any }
		if fraction <= high[1] then
			return Color3.fromHex(low[2]):Lerp(Color3.fromHex(high[2]), (fraction - low[1]) / (high[1] - low[1]))
		end
	end
	return GOLD
end

local function box(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, z: number?): Frame
	return make("Frame", {
		AnchorPoint = CENTER,
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = z or 1,
	}, parent)
end
local function square(parent: Instance, x: number, y: number, size: number, color: Color3, z: number): Frame
	local frame = box(parent, x, y, size, size, color, z)
	frame.SizeConstraint = Enum.SizeConstraint.RelativeXX
	return frame
end
local function corner(target: GuiObject, radius: number)
	make("UICorner", { CornerRadius = UDim.new(radius, 0) }, target)
end
local function shade(target: GuiObject, colors: ColorSequence, rotation: number?): UIGradient
	return make("UIGradient", { Rotation = rotation or 90, Color = colors }, target)
end
local function fade(target: GuiObject, keys: { number }, rotation: number)
	local points = {}
	for index, value in keys do
		table.insert(points, NumberSequenceKeypoint.new((index - 1) / (#keys - 1), value))
	end
	make("UIGradient", { Rotation = rotation, Transparency = NumberSequence.new(points) }, target)
end

local root: Frame, tube: Frame, sand: Frame, sandShade: UIGradient, surface: Frame
local pointer: Frame, gem: Frame, gemCore: Frame
local zone: Frame, zoneGlow: Frame, strip: Frame, stripShade: UIGradient
local ring: Frame, ringStroke: UIStroke
local sparks: { { frame: Frame, angle: number, speed: number } } = {}
type Tag = { frame: Frame, size: UDim2 }
local perfectTag: Tag, frameTag: Tag
local lastFraction, lastZone = 0, 0
local struckAt: number?
local struckZone = 0 -- 0 niente, 1 PERFECT, 2 FROZEN SECOND

local function zoneOf(fraction: number): number
	return if fraction >= FRAME then 2 elseif fraction >= PERFECT then 1 else 0
end

local function tag(y: number, words: string, color: Color3): Tag
	local frame = box(root, -1.2, y, 1.75, 0.085, color, 5)
	round(frame, 0.35, 3)
	Ui.rim(frame)
	Ui.ramp(frame)
	local label = title(frame, 0.07, 0.14, 0.86, 0.72)
	label.Text = words
	label.ZIndex = 2
	return { frame = frame, size = frame.Size }
end

function PowerBar.mount(parent: Instance)
	root = box(parent, 0.8, 0.5, 0.1, 0.74, DARK)
	root.Name = "PowerBar"
	make("UIAspectRatioConstraint", { AspectRatio = 0.235, DominantAxis = Enum.DominantAxis.Height }, root)
	round(root, 0.42, 4)
	tube = make("CanvasGroup", { -- ritaglia sabbia e fasce sulla forma del tubo
		AnchorPoint = CENTER,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.66, 0.92),
		BackgroundColor3 = NIGHT,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, root)
	corner(tube, 0.4)

	-- il fondo del tubo, spento: si legge già dove sono debole, forte e perfetto
	local keys = {}
	for index, step in LADDER :: { { any } } do
		keys[index] =
			ColorSequenceKeypoint.new((step[1] :: number) / PERFECT, Color3.fromHex(step[2]):Lerp(NIGHT, 0.62))
	end
	local scaleBed = box(tube, 0.5, 1 - PERFECT / 2, 1, PERFECT, WHITE, 1)
	shade(scaleBed, ColorSequence.new(keys), -90)
	-- la sabbia luminosa, dal fondo alla gemma
	sand = box(tube, 0.5, 1, 1, 0, WHITE, 2)
	sand.AnchorPoint = Vector2.new(0.5, 1)
	sandShade = shade(sand, ColorSequence.new(WHITE))
	surface = box(sand, 0.5, 0, 1, 0.02, WHITE, 3)
	surface.BackgroundTransparency = 0.35
	-- PERFECT: una vasca d'oro che respira, tra due sbarrette lucide
	zone = box(tube, 0.5, 1 - (PERFECT + FRAME) / 2, 1, FRAME - PERFECT, GOLD, 5)
	fade(zone, { 0.12, 0.4, 0.12 }, 0)
	zoneGlow = box(tube, 0.5, 1 - (PERFECT + FRAME) / 2, 1, FRAME - PERFECT, WHITE, 6)
	zoneGlow.BackgroundTransparency = 1
	box(tube, 0.5, 1 - PERFECT, 1, 0.008, WHITE, 7)
	-- FROZEN SECOND: la lama di ghiaccio sul bordo
	strip = box(tube, 0.5, (1 - FRAME) / 2, 1, 1 - FRAME, WHITE, 6)
	stripShade = shade(strip, ICE, 0)
	box(tube, 0.5, 1 - FRAME, 1, 0.006, WHITE, 7)

	frameTag = tag(0.5 - 0.92 * (0.5 - (1 - FRAME) / 2) - 0.022, `FROZEN x{Config.bar.power}`, Color3.fromHex("2F86D6"))
	perfectTag = tag(0.5 - 0.92 * (0.5 - (1 - (PERFECT + FRAME) / 2)) + 0.035, "PERFECT", Color3.fromHex("E08A00"))

	-- la lancetta: una sbarra bianca che attraversa il tubo, con la gemma del colore di adesso
	pointer = box(root, 0.5, 0.5, 1.14, 0.02, DARK, 8)
	pointer.Name = "Pointer"
	round(pointer, 0.5, 2)
	corner(box(pointer, 0.5, 0.5, 1, 1, WHITE, 2), 0.5)
	gem = square(pointer, 1.04, 0.5, 0.44, WHITE, 3)
	gem.Rotation = 45
	round(gem, 0.2, 3)
	gemCore = box(gem, 0.5, 0.5, 0.64, 0.64, Ui.PINK, 2)
	corner(gemCore, 0.15)
	ring = square(root, 0.5, 0.5, 1, WHITE, 9)
	ring.BackgroundTransparency = 1
	ring.Visible = false
	corner(ring, 1)
	ringStroke = make("UIStroke", { Color = WHITE }, ring)
	for index = 1, SPARKS do
		local spark = square(root, 0.5, 0.5, 0.17, WHITE, 9)
		spark.Rotation = 45
		spark.Visible = false
		sparks[index] =
			{ frame = spark, angle = index / SPARKS * math.pi * 2, speed = if index % 2 == 0 then 1 else 0.6 }
	end
end

-- Da frazione della barra ad altezza nella cornice: il tubo ne occupa il 92%.
local function height(fraction: number): number
	return 0.5 + 0.92 * (0.5 - fraction)
end

-- Prepara la colonna per un nuovo lancio: entra da destra, le due targhe scattano fuori.
function PowerBar.open()
	struckAt, lastZone = nil, 0
	ring.Visible = false
	for _, spark in sparks do
		spark.frame.Visible = false
	end
	gem.Size = UDim2.fromScale(0.44, 0.44)
	root.Rotation = 0
	root.Position = AWAY
	Ui.tween(root, 0.45, Enum.EasingStyle.Back, { Position = HOME })
	for index, each in { perfectTag, frameTag } do
		local scale: UIScale = each.frame:FindFirstChildOfClass("UIScale") or make("UIScale", {}, each.frame)
		scale.Scale = 0
		task.delay(0.26 + index * 0.1, Ui.tween, scale, 0.35, Enum.EasingStyle.Back, { Scale = 1 })
	end
end

local function pour(fraction: number, color: Color3)
	sand.Size = UDim2.fromScale(1, fraction)
	surface.Size = UDim2.fromScale(1, math.min(0.012 / math.max(fraction, 0.02), 0.5))
	sandShade.Color = ColorSequence.new(color:Lerp(WHITE, 0.18), color:Lerp(NIGHT, 0.3))
end

-- Ogni fotogramma mentre si mira.
function PowerBar.aim(fraction: number)
	local time = os.clock()
	local moving = fraction - lastFraction
	lastFraction = fraction
	local color, here = PowerBar.color(fraction), zoneOf(fraction)
	pointer.Position = UDim2.fromScale(0.5, height(fraction))
	gem.Rotation = 45 + math.clamp(moving * 900, -28, 28) -- la gemma si piega nel verso in cui corre
	gemCore.BackgroundColor3 = color
	pour(fraction, color)
	if here ~= lastZone then
		if here > lastZone then -- entrando nella fascia buona un rintocco: si può imparare il ritmo a orecchio
			Sound.play("tick", if here == 2 then 2.4 else 1.7, 0.9)
			Ui.pop((if here == 2 then frameTag else perfectTag).frame, 1.22, 0.3)
		end
		lastZone = here
	end
	zoneGlow.BackgroundTransparency = if here == 1 then 0.45 else 0.86 + math.sin(time * 5) * 0.08
	stripShade.Offset = Vector2.new((time * 0.9) % 1 - 0.5, 0)
	strip.BackgroundTransparency = if here == 2 then 0 else 0.12 + math.sin(time * 7) * 0.12
end

-- Il tocco: la gemma si pianta e il punto colpito esplode.
function PowerBar.strike(fraction: number)
	struckAt, struckZone, lastFraction = os.clock(), zoneOf(fraction), fraction
	local y, color = height(fraction), PowerBar.color(fraction)
	pointer.Position = UDim2.fromScale(0.5, y)
	pour(fraction, color)
	ring.Position = UDim2.fromScale(0.5, y)
	ring.Visible = true
	ringStroke.Color = color:Lerp(WHITE, 0.25)
	gem.Rotation = 45
	Ui.tween(gem, 0.4, Enum.EasingStyle.Elastic, { Size = UDim2.fromScale(0.64, 0.64) })
	if struckZone > 0 then
		Ui.pop((if struckZone == 2 then frameTag else perfectTag).frame, 1.6, 0.4)
	end
	for index, spark in sparks do
		spark.frame.BackgroundColor3 = if struckZone == 2
			then Color3.fromHSV(0.52 + 0.14 * index / SPARKS, 0.4, 1)
			elseif index % 2 == 0 then color
			else WHITE
		spark.frame.Visible = true
	end
	task.delay(if struckZone == 2 then 0.45 + FROZEN else 0.45, function()
		if struckAt then -- finito il suo lavoro, esce di lato
			Ui.tween(root, 0.35, Enum.EasingStyle.Quint, { Position = AWAY })
		end
	end)
end

-- Ogni fotogramma dopo il tocco.
function PowerBar.settle()
	if not struckAt then
		return
	end
	local time = os.clock() - struckAt
	if struckZone == 2 and time > FREEZE then
		time = math.max(FREEZE, time - FROZEN)
	end
	local progress = math.min(time / 0.5, 1)
	local out = 1 - (1 - progress) ^ 3
	local size = 0.4 + out * (1.6 + 1.5 * struckZone)
	ring.Size = UDim2.fromScale(size, size)
	ringStroke.Transparency = progress
	Ui.thickness(ringStroke, 7 * (1 - progress) + 0.5)
	local aspect = root.AbsoluteSize.X / math.max(root.AbsoluteSize.Y, 1)
	for index, spark in sparks do
		local distance = out * spark.speed * (1.1 + struckZone * 0.8)
		spark.frame.Position = UDim2.fromScale(
			0.5 + math.cos(spark.angle) * distance,
			height(lastFraction) + (math.sin(spark.angle) * distance + progress ^ 2 * 0.9) * aspect
		)
		spark.frame.Rotation = 45 + time * 500 * (if index % 2 == 0 then 1 else -1)
		local small = 0.2 * (1 - progress)
		spark.frame.Size = UDim2.fromScale(small, small)
	end
	if not Ui.calm() then
		root.Rotation = math.sin(time * 70) * 1.6 * (1 - progress) * (0.4 + struckZone * 0.4)
	end
end

return PowerBar
