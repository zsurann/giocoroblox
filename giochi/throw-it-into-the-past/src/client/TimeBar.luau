--!strict
-- Il quadrante del tempo: la barra su cui si ferma il lancio. Cornice d'oro con lampadine, una vetrina per epoca,
-- il bersaglio PERFECT con il reperto da scoprire, una lancetta con la scia. Solo aspetto: le regole stanno in Rules.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local make, round, text, title = Ui.make, Ui.round, Ui.text, Ui.title
local WHITE, DARK, GOLD, GREEN = Ui.WHITE, Ui.DARK, Ui.GOLD, Ui.GREEN
local CENTER = Vector2.new(0.5, 0.5)
local NIGHT = Color3.fromHex("160B33")
local BULBS = 15 -- per lato
local GHOSTS = 6 -- copie sbiadite dietro la lancetta
local SPARKS = 14
local METAL = ColorSequence.new({ -- oro lucidato: chiaro, pieno, riflesso, ombra
	ColorSequenceKeypoint.new(0, Color3.fromHex("FFF6C9")),
	ColorSequenceKeypoint.new(0.18, Color3.fromHex("FFD54A")),
	ColorSequenceKeypoint.new(0.5, Color3.fromHex("F2A900")),
	ColorSequenceKeypoint.new(0.62, Color3.fromHex("FFE27A")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("A85B00")),
})

local TimeBar = {}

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

type Band = {
	frame: Frame,
	lit: Frame, -- velo chiaro: si accende quando la lancetta è qui
	target: Frame, -- la zona PERFECT
	medal: Frame,
	pulse: UIStroke,
	light: number,
}

local root: Frame, bed: Frame, marker: Frame, gem: Frame, gemCore: Frame
local cap: Frame, capText: TextLabel
local bulbs: { Frame } = {}
local ghosts: { Frame } = {}
local sparks: { { frame: Frame, angle: number, speed: number } } = {}
local ring: Frame, ringStroke: UIStroke
local bands: { Band } = {}
local lastFraction, lastEra = 0, 0
local ahead = false -- si mira al futuro
local bulbStep = -1
local struckAt: number?
local struckPerfect = false
local openedAt = 0
local HOME = UDim2.fromScale(0.5, 0.72)

function TimeBar.mount(parent: Instance)
	root = box(parent, 0.5, 0.72, 0.86, 0.25, DARK)
	root.Name = "Timeline"
	make("UIAspectRatioConstraint", { AspectRatio = 7.6 }, root) -- stesse proporzioni su telefono, tablet e PC
	round(root, 0.32, 4)
	-- cornice d'oro con doppio bordo
	local frame = box(root, 0.5, 0.5, 1, 1, WHITE)
	make("UICorner", { CornerRadius = UDim.new(0.32, 0) }, frame)
	shade(frame, METAL)
	local groove = box(root, 0.5, 0.5, 0.982, 0.86, Color3.fromHex("7A3E00"), 2)
	make("UICorner", { CornerRadius = UDim.new(0.3, 0) }, groove)
	shade(groove, ColorSequence.new(Color3.fromHex("8A4A00"), Color3.fromHex("FFD866")))
	bed = box(root, 0.5, 0.5, 0.95, 0.68, NIGHT, 3)
	round(bed, 0.2, 3)

	-- lampadine da luna park che si rincorrono
	for index = 1, BULBS * 2 do
		local top = index <= BULBS
		local place = if top then index else BULBS * 2 + 1 - index -- in senso orario
		local bulb = box(root, 0.05 + (place - 1) / (BULBS - 1) * 0.9, if top then 0.09 else 0.91, 0.1, 0.1, WHITE, 4)
		bulb.SizeConstraint = Enum.SizeConstraint.RelativeYY
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, bulb)
		bulbs[index] = bulb
	end

	-- a sinistra il presente, a destra l'epoca ancora chiusa
	local now = box(root, -0.02, 0.5, 0.72, 0.72, GREEN, 6)
	now.SizeConstraint = Enum.SizeConstraint.RelativeYY
	round(now, 0.5, 3)
	Ui.gloss(now, 0.5)
	title(now, 0.08, 0.27, 0.84, 0.46).Text = "NOW"
	cap = box(root, 1.02, 0.5, 0.72, 0.72, Ui.GREY, 6)
	cap.SizeConstraint = Enum.SizeConstraint.RelativeYY
	round(cap, 0.5, 3)
	Ui.gloss(cap, 0.5)
	capText = text(cap, 0.18, 0.16, 0.64, 0.64)

	for index = 1, GHOSTS do
		local ghost = box(bed, 0, 0.5, 0.006, 1.02, WHITE, 6)
		ghost.BackgroundTransparency = 0.35 + index / GHOSTS * 0.6
		ghosts[index] = ghost
	end
	-- la lancetta: alone, ago d'oro, gemma sopra e punta sotto
	marker = box(bed, 0, 0.5, 0.012, 1.3, DARK, 8)
	marker.Name = "Marker"
	round(marker, 0.5, 2)
	local halo = box(marker, 0.5, 0.5, 7, 0.86, WHITE, 0)
	fade(halo, { 1, 0.55, 1 }, 0)
	local needle = box(marker, 0.5, 0.5, 1, 1, WHITE, 2)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, needle)
	shade(needle, METAL)
	local tip = box(marker, 0.5, 1, 1.9, 1.9, GOLD, 3)
	tip.SizeConstraint = Enum.SizeConstraint.RelativeXX
	tip.Rotation = 45
	round(tip, 0.15, 2)
	gem = box(marker, 0.5, 0, 3.9, 3.9, WHITE, 3)
	gem.SizeConstraint = Enum.SizeConstraint.RelativeXX
	gem.Rotation = 45
	round(gem, 0.2, 3)
	shade(gem, METAL, 45)
	gemCore = box(gem, 0.5, 0.5, 0.64, 0.64, Ui.PINK, 2)
	make("UICorner", { CornerRadius = UDim.new(0.15, 0) }, gemCore)
	local facet = box(gemCore, 0.3, 0.3, 0.42, 0.42, WHITE, 2)
	facet.BackgroundTransparency = 0.35
	make("UICorner", { CornerRadius = UDim.new(0.2, 0) }, facet)

	-- il colpo: un anello che si allarga e scintille
	ring = box(bed, 0, 0.5, 1, 1, WHITE, 9)
	ring.SizeConstraint = Enum.SizeConstraint.RelativeYY
	ring.BackgroundTransparency = 1
	ring.Visible = false
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
	ringStroke = make("UIStroke", { Color = WHITE }, ring)
	for index = 1, SPARKS do
		local spark = box(bed, 0, 0.5, 0.17, 0.17, if index % 2 == 0 then GOLD else WHITE, 9)
		spark.SizeConstraint = Enum.SizeConstraint.RelativeYY
		spark.Rotation = 45
		spark.Visible = false
		sparks[index] =
			{ frame = spark, angle = index / SPARKS * math.pi * 2, speed = if index % 2 == 0 then 1 else 0.6 }
	end
end

local function drawBand(
	era: number,
	x: number,
	width: number,
	current: Rules.Save,
	objectId: string,
	hot: boolean
): Band
	local info = Config.eras[era]
	local color = Color3.fromHex(info.color)
	local frame = box(bed, x + width / 2, 0.5, width, 1, WHITE, 2)
	frame.Name = info.id
	make("UICorner", { CornerRadius = UDim.new(0.18, 0) }, frame)
	shade(
		frame,
		ColorSequence.new({
			ColorSequenceKeypoint.new(0, color:Lerp(WHITE, 0.2)),
			ColorSequenceKeypoint.new(0.45, color),
			ColorSequenceKeypoint.new(1, color:Lerp(NIGHT, 0.5)),
		})
	)

	-- la zona PERFECT: un fascio di luce che sfuma ai lati, tra due sbarrette d'oro
	local target = box(frame, 0.5, 0.5, Config.perfectZone, 1, WHITE, 2)
	fade(target, { 0.6, 0.12, 0.6 }, 0)
	for _, side in { 0, 1 } do
		shade(box(target, side, 0.5, 0.03, 1, WHITE, 3), METAL)
	end

	-- il righello degli anni
	local marks = math.max(4, math.round(width * 40))
	for mark = 1, marks - 1 do
		local tall = mark % 5 == 0
		local tick =
			box(frame, mark / marks, if tall then 0.09 else 0.06, 0.004 / width, if tall then 0.18 else 0.12, NIGHT, 3)
		tick.BackgroundTransparency = 0.35
	end

	local lit = box(frame, 0.5, 0.5, 1, 1, WHITE, 4)
	lit.BackgroundTransparency = 1
	make("UICorner", { CornerRadius = UDim.new(0.18, 0) }, lit)

	-- al centro del bersaglio il reperto che l'oggetto scelto diventa qui: "?" se è ancora da scoprire
	local medal = box(frame, 0.5, 0.32, 0.56, 0.56, NIGHT, 6)
	medal.SizeConstraint = Enum.SizeConstraint.RelativeYY
	round(medal, 0.5, 2.5)
	medal.Visible = width > 0.055 -- un'epoca appena sfiorata è troppo stretta: resta solo il bersaglio
	local pulse = medal:FindFirstChildOfClass("UIStroke") :: UIStroke
	local key = Rules.key(objectId, info.id)
	if current.finds[key] then
		pulse.Color = GREEN
		Ui.icon(medal, key, current.finds[key].mark)
	else
		pulse.Color = GOLD
		medal.BackgroundColor3 = Ui.PINK
		title(medal, 0.1, 0.12, 0.8, 0.78).Text = "?"
	end
	local name = text(frame, 0.02, 0.6, 0.96, 0.39)
	name.ZIndex = 6
	name.Visible = width > 0.07
	-- quando le epoche sono tante resta la parola che conta: "Pirate", "Dino"
	local label = if width < 0.15 then (string.gsub(string.gsub(info.name, " Age$", ""), " Days$", "")) else info.name
	name.Text = if hot then `🍀 {label}` else label
	return { frame = frame, lit = lit, target = target, medal = medal, pulse = pulse, light = 0 }
end

-- Prepara la barra per un nuovo lancio: le epoche si aprono una dopo l'altra.
function TimeBar.open(current: Rules.Save, objectId: string, forward: boolean)
	for _, band in bands do
		band.frame:Destroy()
	end
	table.clear(bands)
	ahead = forward
	local before = Rules.before(ahead)
	local reach = Rules.reach(if ahead then current.leap else current.reach, ahead)
	local hot = Rules.hotEra(workspace:GetServerTimeNow())
	for place = 1, math.ceil(reach - 1e-9) do
		local width = math.min(1, reach - (place - 1)) / reach
		local era = before + place
		local band = drawBand(era, (place - 1) / reach, width, current, objectId, era == hot)
		bands[era] = band
		local scale: UIScale = make("UIScale", { Scale = 0 }, band.frame)
		task.delay(0.12 + 0.36 * place / math.ceil(reach), function()
			Ui.tween(scale, 0.35, Enum.EasingStyle.Back, { Scale = 1 })
		end)
	end
	-- l'epoca successiva si intravede: è il traguardo della gittata
	local place = math.floor(reach + 1e-9) + 1
	local nextEra = if ahead or place <= Config.past then Config.eras[before + place] else nil
	cap.BackgroundColor3 = if nextEra then Color3.fromHex(nextEra.color):Lerp(NIGHT, 0.25) else GOLD
	capText.Text = if nextEra then "🔒" else "🏆"
	struckAt, lastEra, openedAt = nil, 0, os.clock()
	ring.Visible = false
	for _, spark in sparks do
		spark.frame.Visible = false
	end
	gem.Size = UDim2.fromScale(3.9, 3.9)
	root.Rotation = 0
	root.Position = UDim2.fromScale(0.5, 1.2)
	Ui.tween(root, 0.45, Enum.EasingStyle.Back, { Position = HOME })
end

local function light(step: number, all: Color3?)
	if step == bulbStep and not all then
		return
	end
	bulbStep = step
	for index, bulb in bulbs do
		local on = all ~= nil or (index + step) % 3 == 0
		bulb.BackgroundColor3 = if all then all elseif on then Color3.fromHex("FFFDE8") else Color3.fromHex("B8660A")
	end
end

-- Ogni fotogramma mentre si mira.
function TimeBar.aim(fraction: number, aim: Rules.Aim, now: number, level: number)
	local time = os.clock()
	local moving = fraction - lastFraction
	lastFraction = fraction
	marker.Position = UDim2.fromScale(fraction, 0.5)
	gem.Rotation = 45 + math.clamp(moving * 900, -28, 28) -- la gemma si piega nel verso in cui corre
	local color = Color3.fromHex(Config.eras[aim.era].color)
	gemCore.BackgroundColor3 = if aim.perfect then GOLD else color
	for index, ghost in ghosts do
		ghost.Position = UDim2.fromScale(Rules.cursor(now - index * 0.022, level, ahead), 0.5)
		ghost.BackgroundColor3 = if aim.perfect then GOLD else WHITE
	end
	if aim.era ~= lastEra then
		if lastEra ~= 0 then
			Sound.play("click", 1.5 + (aim.era - Rules.before(ahead)) * 0.15, 0.35) -- ticchettio: più acuto, più lontano
		end
		lastEra = aim.era
		local medal = bands[aim.era] and bands[aim.era].medal
		if medal and time - openedAt > 0.8 then
			Ui.pop(medal, 1.3, 0.3)
		end
	end
	for era, band in bands do
		local here = era == aim.era
		band.light += ((if here then 1 else 0) - band.light) * 0.35
		band.lit.BackgroundTransparency = 1 - band.light * 0.1
		band.target.BackgroundTransparency = if here and aim.perfect then 0 else 0.25 + math.sin(time * 5 + era) * 0.15
		Ui.thickness(band.pulse, 2.5 + (if here and aim.perfect then 2.5 else 0))
	end
	light(math.floor(time * (if aim.perfect then 14 else 8)))
end

-- Il tocco: la lancetta si pianta e il punto colpito esplode.
function TimeBar.strike(perfect: boolean)
	struckAt, struckPerfect = os.clock(), perfect
	for _, ghost in ghosts do
		ghost.Position = UDim2.fromScale(lastFraction, 0.5)
	end
	ring.Position = UDim2.fromScale(lastFraction, 0.5)
	ring.Visible = true
	ringStroke.Color = if perfect then GOLD else WHITE
	gem.Rotation = 45
	Ui.tween(gem, 0.4, Enum.EasingStyle.Elastic, { Size = UDim2.fromScale(5.6, 5.6) })
	local band = bands[lastEra]
	if band then
		band.lit.BackgroundTransparency = 0.1
		Ui.tween(band.lit, 0.4, Enum.EasingStyle.Quad, { BackgroundTransparency = 0.7 })
		Ui.pop(band.medal, 1.7, 0.4)
	end
	for _, spark in sparks do
		spark.frame.Visible = true
	end
	task.delay(0.3, function()
		if struckAt then -- finito il suo lavoro, cade fuori scena
			Ui.tween(root, 0.35, Enum.EasingStyle.Quint, { Position = UDim2.fromScale(0.5, 1.3) })
		end
	end)
end

-- Ogni fotogramma dopo il tocco.
function TimeBar.settle()
	if not struckAt then
		return
	end
	local time = os.clock() - struckAt
	local progress = math.min(time / 0.38, 1)
	local out = 1 - (1 - progress) ^ 3
	ring.Size =
		UDim2.fromScale(0.3 + out * (if struckPerfect then 4 else 2.4), 0.3 + out * (if struckPerfect then 4 else 2.4))
	ringStroke.Transparency = progress
	Ui.thickness(ringStroke, 7 * (1 - progress) + 0.5)
	local aspect = bed.AbsoluteSize.Y / math.max(bed.AbsoluteSize.X, 1)
	for index, spark in sparks do
		local distance = out * spark.speed * (if struckPerfect then 2.2 else 1.2)
		spark.frame.Position = UDim2.fromScale(
			lastFraction + math.cos(spark.angle) * distance * aspect,
			0.5 + math.sin(spark.angle) * distance + progress ^ 2 * 0.5
		)
		spark.frame.Rotation = 45 + time * 500 * (if index % 2 == 0 then 1 else -1)
		local size = 0.2 * (1 - progress)
		spark.frame.Size = UDim2.fromScale(size, size)
	end
	root.Rotation = math.sin(time * 70) * 1.4 * (1 - progress)
	light(math.floor(time * 24), if time * 24 % 2 < 1 then (if struckPerfect then GOLD else WHITE) else nil)
end

return TimeBar
