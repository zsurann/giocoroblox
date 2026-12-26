--!strict
-- Gli effetti nel mondo, visti da tutti: volo, squarcio, reperti che cadono e saltellano, eventi.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Alive = require(script.Parent.Alive)
require(script.Parent.Boards) -- i tabelloni e, con loro, titoli e scie dei giocatori (Crowd)
local Config = require(ReplicatedStorage.Shared.Config)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build
local glow = require(ReplicatedStorage.Shared.Glow)

local STAR = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SQUARE = "rbxasset://textures/particles/SquareParticle.png"
local HOP_EVERY, HOP_SECONDS = 3, 0.5
local STROLL = 6.4 -- mezzo lato del giro notturno: passa a metà tra un piedistallo e l'altro
local LAP = 18 -- secondi per un giro
local HOP_DISTANCE = 120 -- oltre, i reperti stanno fermi: su telefono sono troppi da muovere

local Effects = {
	multiplier = 1, -- del proprio museo: serve alle scritte dei soldi
	penBoost = 1, -- quanto le creature del recinto si aiutano a vicenda
	setBonus = {} :: { number }, -- lo stesso, per ogni epoca
	awaiting = nil :: string?, -- il reperto del lancio in corso: la sua caduta è speciale
	shake = 0, -- quanto trema la camera durante lo spettacolo; si spegne da solo
}

local player = Players.LocalPlayer
local TOUCH = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local map = workspace:WaitForChild("Map")
local rift = map:WaitForChild("Rift") :: Model
type Portal = {
	core: BasePart,
	size: number, -- il diametro del nucleo
	center: CFrame,
	frame: Model, -- l'anello di marmo, fermo
	rings: { Model },
	swirl: Model,
	disc: Model,
	scale: number,
	water: { { part: BasePart, calm: Color3, deep: number } }, -- cerchi sempre più chiari verso il centro
	calm: Color3,
	punchedAt: number,
	boost: number,
	yaw: number,
	turned: { number }, -- giri dei due anelli e del vortice
}
local function portal(model: Model): Portal
	local function piece(name: string): Model
		local found = model:WaitForChild(name) :: Model
		Alive.ready(found)
		return found
	end
	local core = model:WaitForChild("Core") :: BasePart
	local disc = piece("portal_disc")
	local water = {}
	local count = #disc:GetChildren()
	for index = 1, count do
		local part = disc:FindFirstChild(`{disc:GetAttribute("Look")}_{index}`) :: BasePart
		water[index] = { part = part, calm = part.Color, deep = 0.62 - 0.39 * (index - 1) / (count - 1) }
	end
	return {
		core = core,
		size = core.Size.X,
		center = core.CFrame,
		frame = piece("portal_a"),
		rings = { piece("portal_b"), piece("portal_c") },
		swirl = piece("portal_swirl"),
		disc = disc,
		scale = (disc:GetAttribute("Scale") or 1) :: number,
		water = water,
		calm = core.Color,
		punchedAt = -math.huge,
		boost = 1,
		yaw = 0,
		turned = { 0, 0, 0 },
	}
end
local past, future = portal(rift), portal(map:WaitForChild("Future") :: Model)
local core, center, water, swirl = past.core, past.center, past.water, past.swirl
local hands = { rift:WaitForChild("Hand1") :: BasePart, rift:WaitForChild("Hand2") :: BasePart }
Effects.core = core
-- Il cuore del Portale da cui si raggiunge un'epoca.
function Effects.target(era: number): BasePart
	return (if Rules.isAhead(era) then future else past).core
end

function Effects.animate(seconds: number, step: (number, number) -> ())
	local start = os.clock()
	while true do
		local progress = math.min((os.clock() - start) / seconds, 1)
		step(progress, os.clock() - start)
		if progress == 1 then
			return
		end
		RunService.RenderStepped:Wait()
	end
end
local animate = Effects.animate

type Burst = {
	texture: string,
	count: number,
	colors: { string | Color3 },
	size: number,
	speed: number,
	life: number,
	fall: number?,
	spread: number?,
}

-- Uno sbuffo di particelle in un punto. Un emettitore per colore: ognuno resta pieno e vivace.
local function burst(position: Vector3, options: Burst)
	local point = Instance.new("Attachment")
	point.Position = position
	point.Parent = workspace.Terrain
	for _, color in options.colors do
		local emitter = Instance.new("ParticleEmitter")
		emitter.Enabled = false
		emitter.Texture = options.texture
		emitter.Color = ColorSequence.new(if type(color) == "string" then Color3.fromHex(color) else color)
		emitter.LightInfluence = if options.texture == SMOKE then 1 else 0
		emitter.LightEmission = if options.texture == STAR then 0.35 else 0
		emitter.Size = if options.texture == SMOKE
			then NumberSequence.new(options.size, options.size * 2)
			else NumberSequence.new(options.size, 0)
		emitter.Transparency = NumberSequence.new(0, if options.texture == SMOKE then 1 else 0)
		emitter.Speed = NumberRange.new(options.speed * 0.4, options.speed)
		emitter.Drag = 2
		emitter.Acceleration = Vector3.new(0, -(options.fall or 0), 0)
		emitter.SpreadAngle = Vector2.new(options.spread or 180, options.spread or 180)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.RotSpeed = NumberRange.new(-260, 260)
		emitter.Lifetime = NumberRange.new(options.life * 0.6, options.life)
		emitter.Parent = point
		emitter:Emit(if Alive.light then math.ceil(options.count / 4) else options.count)
	end
	task.delay(options.life + 0.2, point.Destroy, point)
end

local CONFETTI: { string | Color3 } = { "FF4D8D", "FFD23F", "39E6FF", "7CFF6B", "B388FF" }
function Effects.confetti(position: Vector3, size: number)
	burst(position, {
		texture = SQUARE,
		count = 12,
		colors = CONFETTI,
		size = size,
		speed = size * 90,
		life = 1.8,
		fall = size * 50,
	})
end

function Effects.stars(position: Vector3, color: Color3, size: number)
	burst(position, { texture = STAR, count = 22, colors = { color }, size = size, speed = size * 14, life = 1 })
end

-- Un anello luminoso che si allarga e si assottiglia. `frame` guarda in su: l'anello sta sul suo piano XZ.
-- È fatto di segmenti, vuoto al centro: un disco pieno coprirebbe la scena quando la camera gli sta davanti.
local SEGMENTS = 16
function Effects.shockwave(frame: CFrame, color: Color3, radius: number, seconds: number)
	local ring: { Part } = {}
	for index = 1, SEGMENTS do
		local piece = Instance.new("Part")
		piece.Material = Enum.Material.Neon
		piece.Color = glow(color)
		piece.Anchored = true
		piece.CanCollide, piece.CanTouch, piece.CanQuery, piece.CastShadow = false, false, false, false
		piece.Parent = workspace
		ring[index] = piece
	end
	task.spawn(function()
		animate(seconds, function(progress)
			local reach = radius * (0.2 + 0.8 * (1 - (1 - progress) ^ 3))
			local width = (0.4 + radius * 0.022) * (1 - progress) + 0.05
			for index, piece in ring do
				piece.Size = Vector3.new(reach * 2 * math.tan(math.pi / SEGMENTS) + width * 0.4, width * 0.5, width)
				piece.CFrame = frame * CFrame.Angles(0, index / SEGMENTS * math.pi * 2, 0) * CFrame.new(0, 0, reach)
				piece.Transparency = 0.3 + 0.7 * progress ^ 2
			end
		end)
		for _, piece in ring do
			piece:Destroy()
		end
	end)
end

-- La festa dello stile scelto (Config.styles.party), sui propri momenti belli. `size` come per i coriandoli.
local style = { portal = "classic", party = "confetti" }
type Shape = {
	shape: Enum.PartType,
	size: Vector3,
	colors: { string },
	count: number,
	seconds: number,
	clear: number?, -- lucide e trasparenti così; altrimenti fatte di luce
}
-- Tante forme lucide mosse insieme: `place` dice dove sta ognuna e quanto è grande.
local function flock(shape: Shape, place: (index: number, progress: number, time: number) -> (CFrame, number))
	local pieces: { Part } = {}
	for index = 1, if Alive.light then shape.count // 3 else shape.count do
		local piece = Instance.new("Part")
		piece.Shape = shape.shape
		piece.Material = if shape.clear then Enum.Material.SmoothPlastic else Enum.Material.Neon
		piece.Transparency, piece.Reflectance = shape.clear or 0, if shape.clear then 0.25 else 0
		local tone = Color3.fromHex(shape.colors[index % #shape.colors + 1])
		piece.Color = if shape.clear then tone else glow(tone)
		piece.Anchored = true
		piece.CanCollide, piece.CanTouch, piece.CanQuery, piece.CastShadow = false, false, false, false
		piece.Size = Vector3.one * 0.05
		piece.Parent = workspace
		pieces[index] = piece
	end
	task.spawn(animate, shape.seconds, function(progress: number, time: number)
		for index, piece in pieces do
			local frame, grown = place(index, progress, time)
			piece.CFrame, piece.Size = frame, (shape.size * grown):Max(Vector3.one * 0.05)
			if progress == 1 then
				piece:Destroy()
			end
		end
	end)
end

Effects.flock = flock

local PARTIES: { [string]: (Vector3, number, { string }) -> () } = {
	fireworks = function(position, size, colors)
		for index, color in colors do
			task.delay((index - 1) * 0.16, function()
				local spot = position
					+ Vector3.new(math.cos(index * 2.4) * 9, 3 + index % 3 * 5, math.sin(index * 2.4) * 5) * size
				Effects.stars(spot, Color3.fromHex(color), size * 3)
				Effects.stars(spot, Color3.new(1, 1, 1), size * 1.5)
				Effects.shockwave(
					CFrame.new(spot) * CFrame.Angles(math.pi / 2, 0, index),
					Color3.fromHex(color),
					size * 14,
					0.5
				)
				Sound.play("sparkle", 0.8 + index * 0.12, 0.5)
			end)
		end
	end,
	bubbles = function(position, size, colors)
		local shape: Shape = {
			shape = Enum.PartType.Ball,
			size = Vector3.one * size * 3,
			colors = colors,
			count = 24,
			seconds = 2.4,
			clear = 0.35,
		}
		flock(shape, function(index, progress, time)
			local angle, reach = index * 2.4, size * (3 + index % 5 * 2.4) * (1 - (1 - progress) ^ 3)
			local up = progress * size * (12 + index % 4 * 5)
			local sway = math.sin(time * 4 + index) * size
			local pop = if progress > 0.9 then (1 - progress) * 10 else 1 + math.sin(time * 9 + index) * 0.08
			return CFrame.new(position + Vector3.new(math.cos(angle) * reach + sway, up, math.sin(angle) * reach)),
				math.min(progress * 6, 1) * pop * (0.45 + index % 3 * 0.28)
		end)
	end,
	petals = function(position, size, colors)
		burst(position + Vector3.new(0, size * 8, 0), {
			texture = SQUARE,
			count = 18,
			colors = colors :: any,
			size = size * 1.7,
			speed = size * 34,
			life = 3,
			fall = size * 12,
		})
	end,
	coins = function(position, size, colors)
		local shape: Shape = {
			shape = Enum.PartType.Cylinder,
			size = Vector3.new(0.5, 2.4, 2.4) * size,
			colors = colors,
			count = 26,
			seconds = 1.7,
			clear = 0,
		}
		flock(shape, function(index, progress, time)
			local angle, speed = index * 2.4, size * (8 + index % 4 * 5)
			local up = size * ((34 + index % 5 * 6) * time - 38 * time * time)
			return CFrame.new(
				position + Vector3.new(math.cos(angle) * speed * time, up, math.sin(angle) * speed * time)
			) * CFrame.Angles(time * 9 + index, index, time * 7),
				math.min(1, (1 - progress) * 6)
		end)
	end,
	nova = function(position, size, colors)
		local shape: Shape = {
			shape = Enum.PartType.Block,
			size = Vector3.one * size * 1.4,
			colors = colors,
			count = 45,
			seconds = 1.6,
		}
		flock(shape, function(index, progress, time)
			local arm = index % 3 * math.pi * 2 / 3
			local along = (index // 3) / 15
			local reach = size * 26 * along * (1 - (1 - progress) ^ 2.5)
			local angle = arm + along * 3.4 + time * 3.2
			local lift = math.sin(progress * math.pi) * size * 6 * (1 - along)
			return CFrame.new(position + Vector3.new(math.cos(angle) * reach, lift, math.sin(angle) * reach))
				* CFrame.Angles(time * 6 + index, time * 5, 0),
				math.min(progress * 8, 1) * (1 - progress) ^ 0.7 * (1.3 - along * 0.7)
		end)
		Effects.shockwave(CFrame.new(position), Color3.fromHex(colors[2]), size * 28, 0.8)
	end,
}

function Effects.party(position: Vector3, size: number)
	local party, chosen = PARTIES[style.party], Rules.style("party", style.party)
	if party and chosen then
		party(position, size, chosen.colors)
	else
		Effects.confetti(position, size)
	end
end

-- L'oggetto lanciato, con la scia del colore dell'epoca.
function Effects.object(objectId: string, era: number, scale: number): Model
	local model = build(objectId, CFrame.identity, scale)
	local body = model:FindFirstChildWhichIsA("BasePart") :: BasePart
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, bottom.Position = Vector3.new(0, scale * 1.8, 0), Vector3.new(0, -scale * 1.8, 0)
	top.Parent, bottom.Parent = body, body
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = top, bottom
	trail.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHex(Config.eras[era].color))
	trail.Transparency = NumberSequence.new(0, 1)
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.LightEmission = 0.3
	trail.LightInfluence = 0
	trail.Lifetime = 0.5
	trail.FaceCamera = true
	trail.Parent = body
	return model
end

-- Una scia di polvere luminosa attaccata a un pezzo.
function Effects.dust(parent: Instance, color: Color3, rate: number): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = STAR
	emitter.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	emitter.LightEmission, emitter.LightInfluence = 0.35, 0
	emitter.Size = NumberSequence.new(1.6, 0)
	emitter.Lifetime = NumberRange.new(0.3, 0.6)
	emitter.Speed = NumberRange.new(2, 7)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Rate = if Alive.light then rate * 0.25 else rate
	emitter.Parent = parent
	return emitter
end

-- Polvere che si alza da terra.
function Effects.puff(position: Vector3)
	burst(
		position,
		{ texture = SMOKE, count = 14, colors = { "FFF3D6" }, size = 3, speed = 26, life = 0.8, spread = 80 }
	)
end

-- Il colpo di un reperto che atterra: il pavimento si crepa e brilla, schizzano detriti colorati, la polvere corre via.
local FLOOR = 1.14 -- il pavimento dei musei, piano per piano
local DEBRIS = if TOUCH then 7 else 14
function Effects.crater(position: Vector3, color: Color3)
	local floor = FLOOR - Hall.DROP * (Hall.level(position.Y) - 1)
	local ground = CFrame.new(position.X, floor, position.Z) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
	local cracks = build("crater", ground, 1)
	local pieces = cracks:GetChildren() :: { any }
	for _, piece: BasePart in pieces do
		piece.CastShadow = false
		if piece.Material == Enum.Material.Neon then -- la luce che esce dalle crepe
			piece.Color = glow(color)
		end
	end
	cracks:ScaleTo(0.3)
	cracks.Parent = workspace
	local bits: { { part: Part, from: Vector3, speed: Vector3, spin: Vector3 } } = {}
	local tints = { color, Color3.fromHex("FFC629"), Color3.fromHex("FBF7FF"), color:Lerp(Color3.new(), 0.35) }
	local debris = if Alive.light then 4 else DEBRIS
	for index = 1, debris do
		local angle = (index + math.random() * 0.7) / debris * math.pi * 2
		local away = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local bit = Instance.new("Part")
		bit.Size = Vector3.new(0.6 + math.random() * 0.8, 0.5 + math.random() * 0.6, 0.5 + math.random() * 0.8)
		bit.Color = tints[index % #tints + 1]
		bit.Material = Enum.Material.SmoothPlastic
		bit.Anchored = true
		bit.CanCollide, bit.CanTouch, bit.CanQuery, bit.CastShadow = false, false, false, false
		bit.Parent = workspace
		bits[index] = {
			part = bit,
			from = ground.Position + away * 4.5,
			speed = away * (7 + math.random() * 9) + Vector3.new(0, 26 + math.random() * 16, 0),
			spin = Vector3.new(math.random() * 14, math.random() * 14, math.random() * 14),
		}
	end
	burst(ground.Position + Vector3.new(0, 0.6, 0), {
		texture = SMOKE,
		count = if TOUCH then 14 else 26,
		colors = { "FFF3D6", color:Lerp(Color3.new(1, 1, 1), 0.55) },
		size = 4,
		speed = 34,
		life = 1.1,
		spread = 88,
	})
	task.spawn(function()
		animate(1.9, function(progress, time)
			local open = 0.3 + 0.7 * math.min(time / 0.16, 1)
			if cracks:GetScale() < open then
				cracks:ScaleTo(open)
			end
			for _, piece: BasePart in pieces do
				piece.Transparency = math.clamp((progress - 0.55) / 0.45, 0, 1)
			end
			for _, bit in bits do
				local fall = 2 * bit.speed.Y / 80 -- quando torna a terra
				local flight = math.min(time, fall)
				local hop = math.clamp((time - fall) / 0.3, 0, 1) -- un rimbalzo piccolo, poi si ferma
				local up = bit.speed.Y * flight - 40 * flight ^ 2 + 1.6 * math.sin(hop * math.pi)
				local reach = Vector3.new(bit.speed.X, 0, bit.speed.Z) * (flight + 0.12 * hop)
				local turn = bit.spin * (flight + 0.15 * hop)
				bit.part.CFrame = CFrame.new(bit.from + reach + Vector3.new(0, up + 0.3, 0))
					* CFrame.Angles(turn.X, turn.Y, turn.Z)
				bit.part.Transparency = math.clamp((progress - 0.8) / 0.2, 0, 1)
			end
		end)
		cracks:Destroy()
		for _, bit in bits do
			bit.part:Destroy()
		end
	end)
end

-- Lo squarcio inghiotte l'oggetto: si contrae di colpo, poi esplode e ondeggia; gli anelli rimbalzano e corrono.
function Effects.swallow(color: Color3, era: number?)
	local gate = if era and Rules.isAhead(era) then future else past
	local core = gate.core
	local vortex = core:FindFirstChild("Vortex") :: ParticleEmitter?
	if vortex then
		vortex:Emit(3)
	end
	local size = Vector3.one * gate.size
	gate.punchedAt = os.clock()
	core.Size = size
	TweenService:Create(core, TweenInfo.new(0.09, Enum.EasingStyle.Quad), { Size = size * 0.45 }):Play()
	task.delay(0.09, function()
		core.Size = size * 3
		TweenService:Create(core, TweenInfo.new(0.9, Enum.EasingStyle.Elastic), { Size = size }):Play()
		local flat = core.CFrame * CFrame.Angles(math.pi / 2, 0, 0)
		Effects.stars(core.Position, color, 5)
		Effects.shockwave(flat, Color3.new(1, 1, 1), 46, 0.45)
		Effects.shockwave(flat * CFrame.Angles(0.5, 0, 0.3), color, 80, 0.8)
	end)
end

-- L'arco del lancio: un punto della curva, da 0 a 1, e la direzione in quel punto.
-- Il Portale del Passato com'è girato adesso verso chi gioca: +Z è il davanti.
function Effects.front(): CFrame
	return past.center * CFrame.Angles(0, past.yaw, 0)
end

function Effects.path(from: Vector3, to: Vector3, at: number): (Vector3, Vector3)
	local peak = (from + to) / 2 + Vector3.new(0, 12, 0)
	local first, second = from:Lerp(peak, at), peak:Lerp(to, at)
	return first:Lerp(second, at), (second - first).Unit
end

-- Il tempo del volo: scatta via, rallenta davanti allo squarcio, poi viene risucchiato.
local function flightAt(progress: number): number
	if progress < 0.5 then
		return 0.76 * (1 - (1 - progress / 0.5) ^ 1.8)
	elseif progress < 0.78 then
		return 0.76 + 0.07 * (progress - 0.5) / 0.28
	end
	return 0.83 + 0.17 * ((progress - 0.78) / 0.22) ^ 2
end

-- L'oggetto vola dal giocatore allo squarcio, con due scintille che gli girano attorno e anelli d'aria sul percorso.
-- `follow` riceve posizione, direzione e avanzamento.
function Effects.fly(throw: Net.Throw, follow: ((Vector3, Vector3, number) -> ())?)
	local thrower = Players:GetPlayerByUserId(throw.userId)
	local character = thrower and thrower.Character
	local to = Effects.target(throw.era).Position
	local from = if character
		then character:GetPivot().Position + Vector3.new(0, 5, 0)
		else to + Vector3.new(0, -60, 100)
	local color = Color3.fromHex(Config.eras[throw.era].color)
	local spark = if throw.perfect or throw.golden then Color3.fromHex("FFC629") else color
	local model = Effects.object(throw.object, throw.era, 1.1)
	model:PivotTo(CFrame.new(from))
	Effects.dust(
		model:FindFirstChildWhichIsA("BasePart") :: BasePart,
		spark,
		if throw.golden then 180 elseif throw.perfect then 90 else 40
	)
	model.Parent = workspace
	local escort: { Model } = {} -- gli altri oggetti dello stesso lancio gli volano a fianco
	for index, extra in throw.rest or {} do
		escort[index] = Effects.object(extra.object, throw.era, 0.75)
		escort[index]:PivotTo(CFrame.new(from))
		escort[index].Parent = workspace
	end
	local orbiters: { Part } = {}
	for index = 1, 2 do -- la doppia elica
		local ball = Instance.new("Part")
		ball.Shape = Enum.PartType.Ball
		ball.Size = Vector3.one * 0.7
		ball.Material = Enum.Material.Neon
		ball.Color = glow(if index == 1 then spark else Color3.new(1, 1, 1))
		ball.Anchored = true
		ball.CanCollide, ball.CanTouch, ball.CanQuery, ball.CastShadow = false, false, false, false
		ball.Position = from
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = Vector3.new(0, 0.35, 0), Vector3.new(0, -0.35, 0)
		a.Parent, b.Parent = ball, ball
		local ribbon = Instance.new("Trail")
		ribbon.Attachment0, ribbon.Attachment1 = a, b
		ribbon.Color = ColorSequence.new(ball.Color)
		ribbon.Transparency = NumberSequence.new(0.1, 1)
		ribbon.WidthScale = NumberSequence.new(1, 0)
		ribbon.LightEmission, ribbon.LightInfluence = 0.35, 0
		ribbon.Lifetime = 0.55
		ribbon.FaceCamera = true
		ribbon.Parent = ball
		ball.Parent = workspace
		orbiters[index] = ball
	end
	local nextRing = 0.14
	animate(Rules.show(throw.era, throw.full).flight, function(progress, time)
		local at = flightAt(progress)
		local position, direction = Effects.path(from, to, at)
		local heading = CFrame.lookAt(position, position + direction)
		local sucked = math.clamp((progress - 0.8) / 0.2, 0, 1)
		model:ScaleTo(math.min(0.65 + progress * 3, 1) * (1 - 0.75 * sucked))
		local spun = at * 18 + time * 1.5 -- gira con la corsa: al rallentatore rallenta anche lui
		model:PivotTo(CFrame.new(position) * CFrame.Angles(spun, spun * 0.7, 0))
		for index, ball in orbiters do
			local turn = spun + index * math.pi
			local radius = 3.6 * (1 - 0.8 * sucked)
			ball.Position = (heading * CFrame.new(math.cos(turn) * radius, math.sin(turn) * radius, 1)).Position
		end
		for index, other in escort do -- si aprono a ventaglio, poi il Portale li risucchia tutti insieme
			local turn = index / #escort * math.pi * 2 + time * 2.2
			local radius = 6.5 * math.min(progress * 5, 1) * (1 - 0.85 * sucked)
			local lag = math.max(at - 0.012 * index, 0)
			local spot = CFrame.new(Effects.path(from, to, lag)) * heading.Rotation
			other:ScaleTo(math.min(0.4 + progress * 3, 1) * (1 - 0.75 * sucked))
			other:PivotTo(
				spot * CFrame.new(math.cos(turn) * radius, math.sin(turn) * radius, 2) * CFrame.Angles(spun, -spun, 0)
			)
		end
		if at >= nextRing and progress < 0.6 then
			Effects.shockwave(heading * CFrame.Angles(math.pi / 2, 0, 0), spark, 5 + nextRing * 13, 0.55)
			nextRing += 0.17
		end
		if follow then
			follow(position, direction, progress)
		end
	end)
	model:Destroy()
	for _, other in escort do
		other:Destroy()
	end
	for _, ball in orbiters do
		ball:Destroy()
	end
	Effects.swallow(spark, throw.era)
end

-- "+$" che sale da un reperto. Dieci scritte riusate a turno.
local popups: { { point: Attachment, gui: BillboardGui, label: TextLabel } } = {}
local nextPopup = 0
for index = 1, 10 do
	local point = Instance.new("Attachment")
	point.Parent = workspace.Terrain
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(9, 2.6)
	gui.LightInfluence = 0
	gui.MaxDistance = 110
	gui.Enabled = false
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.fromHex("7CFF6B")
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2.5
	stroke.Color = Color3.fromHex("12340F")
	stroke.Parent = label
	gui.Parent = point
	popups[index] = { point = point, gui = gui, label = label }
end

function Effects.popup(position: Vector3, text: string)
	nextPopup = nextPopup % #popups + 1
	local item = popups[nextPopup]
	item.point.Position = position
	item.label.Text = text
	item.gui.StudsOffsetWorldSpace = Vector3.zero
	item.gui.Enabled = true
	item.label.Size, item.label.Position = UDim2.fromScale(0.2, 0.2), UDim2.fromScale(0.4, 0.4) -- scoppia, poi sale
	TweenService:Create(item.label, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.new(),
	}):Play()
	local rise = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tween = TweenService:Create(item.gui, rise, { StudsOffsetWorldSpace = Vector3.new(0, 6, 0) })
	tween.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed then
			item.gui.Enabled = false
		end
	end)
	tween:Play()
end

type Hopper = {
	model: Model,
	home: CFrame,
	height: number,
	phase: number,
	mine: boolean,
	resting: boolean,
	since: number, -- da quando è al suo posto
	out: number, -- 0 sul piedistallo, 1 a passeggio
}
local hoppers: { [Instance]: Hopper } = {}
local lastSlam = 0
local lastFall = 0 -- di chiunque: quando un museo si riempie tutto insieme basta la polvere

-- Un reperto al suo posto: da qui in poi saltella con gli altri.
function Effects.perch(model: Model, home: CFrame, mine: boolean)
	hoppers[model] = {
		model = model,
		home = home,
		height = model:GetExtentsSize().Y,
		phase = math.random() * HOP_EVERY,
		mine = mine,
		resting = true,
		since = os.clock(),
		out = 0,
	}
end

function Effects.unperch(model: Model)
	hoppers[model] = nil
end

-- Qualcosa cade dal cielo (sotto terra dal soffitto) in `home`: un reperto sul piedistallo, una creatura sul nido.
function Effects.slam(model: Model, home: CFrame, mine: boolean)
	local drop = if home.Position.Y > 0 then 90 else 20
	local star = mine and model.Name == Effects.awaiting -- quello appena scoperto, non quelli caricati all'ingresso
	local beam: Part?
	if star then -- una colonna di luce segna il posto e si stringe
		local new = Instance.new("Part")
		new.Shape = Enum.PartType.Cylinder
		new.Material = Enum.Material.Neon
		new.Color = glow(Color3.fromHex("FFF1B8"))
		new.Transparency = 0.7
		new.Anchored = true
		new.CanCollide, new.CanTouch, new.CanQuery, new.CastShadow = false, false, false, false
		new.Size = Vector3.new(drop * 1.3, 11, 11)
		new.CFrame = home * CFrame.new(0, drop * 0.65, 0) * CFrame.Angles(0, 0, math.pi / 2)
		new.Parent = workspace
		TweenService:Create(new, TweenInfo.new(0.42), { Size = Vector3.new(drop * 1.3, 0.6, 0.6), Transparency = 0.4 })
			:Play()
		beam = new
	end
	animate(if star then 0.42 else 0.32, function(progress)
		if model.Parent then
			model:PivotTo(
				home * CFrame.new(0, drop * (1 - progress ^ 2), 0) * CFrame.Angles(0, progress * math.pi * 2, 0)
			)
		end
	end)
	if beam then
		beam:Destroy()
	end
	if not model.Parent then
		return
	end
	local color = Color3.fromHex("FFE58A")
	Effects.shockwave(home, color, 14, 0.5)
	if star or os.clock() - lastFall > 1 then
		local _, era = Rules.parse(model.Name)
		Effects.crater(home.Position, Color3.fromHex(Config.eras[era or 1].color))
	end
	lastFall = os.clock()
	Effects.puff(home.Position)
	Effects.stars(home.Position + Vector3.new(0, 3, 0), color, 2)
	if mine and os.clock() - lastSlam > 0.15 then -- all'ingresso ne cadono tanti insieme
		lastSlam = os.clock()
		Sound.play("slam")
		Effects.shake = 1.2
	end
	if star then
		Effects.shake = 2
		Sound.buzz("boom")
		Effects.shockwave(home * CFrame.new(0, 0.5, 0), Color3.new(1, 1, 1), 30, 0.7)
		Effects.party(home.Position + Vector3.new(0, 4, 0), 0.6)
		Effects.ripple(home.Position)
	end
	animate(0.55, function(progress) -- due rimbalzi, dondolando
		if model.Parent then
			local up = math.abs(math.sin(progress * math.pi * 2)) * 3 * (1 - progress) ^ 1.5
			local tilt = math.sin(progress * math.pi * 4) * 0.16 * (1 - progress)
			model:PivotTo(home * CFrame.new(0, up, 0) * CFrame.Angles(tilt, 0, tilt * 0.7))
		end
	end)
	if model.Parent then
		model:PivotTo(home)
	end
end

-- Un piedistallo si svita da terra fra la polvere e si assesta con un rimbalzo.
local lastRise = 0
function Effects.rise(pedestal: Model)
	local home, height = pedestal:GetPivot(), pedestal:GetExtentsSize().Y
	if os.clock() - lastRise > 0.3 then -- entrando ne spuntano tanti insieme
		lastRise = os.clock()
		Effects.puff(home.Position)
		Sound.play("rubble", 1.5, 0.35)
	end
	animate(0.4, function(progress)
		if pedestal.Parent then
			local up = TweenService:GetValue(progress, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			local turn = CFrame.Angles(0, (1 - progress) ^ 2 * 2.6, 0)
			pedestal:PivotTo(home * CFrame.new(0, (height + 0.5) * (up - 1), 0) * turn)
		end
	end)
	if pedestal.Parent then
		pedestal:PivotTo(home)
	end
end

-- Un colpo fa saltare i propri reperti, a onda.
function Effects.ripple(position: Vector3)
	local now = os.clock()
	for _, hopper in hoppers do
		if hopper.mine then
			hopper.phase = -(now + 0.05 + (hopper.home.Position - position).Magnitude / 60)
		end
	end
end

local function watch(folder: Instance, added: (Instance) -> ())
	folder.ChildAdded:Connect(function(child)
		task.spawn(added, child)
	end)
	for _, child in folder:GetChildren() do
		task.spawn(added, child)
	end
end

local function watchPlot(plot: Instance)
	watch(plot, function(thing) -- colonne, stendardi, tabelloni
		if thing:GetAttribute("Look") then
			Alive.add(thing :: Model)
		end
	end)
	watch(plot:WaitForChild("Growth"), function(piece)
		Alive.add(piece :: Model)
	end)
end
for index = 1, Config.maxPlayers do
	task.spawn(watchPlot, map:WaitForChild(`Plot{index}`))
end
-- Il Portale, le scene all'orizzonte e gli arredi della piazza.
watch(map, function(thing)
	if TOUCH and thing:GetAttribute("Optional") then
		Alive.ready(thing :: Model) -- prima devono arrivare tutti i pezzi
		thing:Destroy()
	elseif thing:GetAttribute("Look") then
		Alive.add(thing :: Model)
	end
end)

-- Di notte i reperti vicini saltano giù e fanno il giro del proprio piedistallo, tutti allo stesso passo: così non si scontrano mai.
Effects.walking = false
local function stroll(hopper: Hopper, now: number)
	local side = now / LAP * 4 % 4
	local along = (side % 1 * 2 - 1) * STROLL
	local corner = math.clamp((side % 1 - 0.88) / 0.12, 0, 1) -- prende la curva prima di arrivarci
	local turn = CFrame.Angles(0, -(side // 1) * math.pi / 2, 0)
	local ground = 1.1 - Hall.DROP * (Hall.level(hopper.home.Position.Y) - 1) - hopper.home.Position.Y
	local step = now * 5.5 + hopper.phase
	local out = TweenService:GetValue(hopper.out, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local spot = (turn * CFrame.new(along, 0, -STROLL)).Position * out
	local leap = math.sin(out * math.pi) * 5 -- il salto dal piedistallo e quello per tornarci
	local up = ground * out + leap + math.abs(math.sin(step)) * 1.1 * out
	local ahead = turn * CFrame.Angles(0, -math.pi / 2 * (1 + corner) + math.pi, 0)
	hopper.model:PivotTo(
		hopper.home
			* CFrame.new(spot.X, up, spot.Z)
			* CFrame.identity:Lerp(ahead * CFrame.Angles(0, 0, math.sin(step) * 0.16), out)
	)
end

local function hop(now: number, delta: number)
	local reach = if not Effects.walking then 0 elseif Alive.light then 32 elseif TOUCH then 46 else 80
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	for _, hopper in hoppers do
		if not hopper.model.Parent then
			continue
		end
		local distance = (hopper.home.Position - eye).Magnitude
		local goal = if distance < reach and now - hopper.since > 4 then 1 else 0
		if goal ~= hopper.out then
			hopper.out = if goal == 1
				then math.min(1, hopper.out + delta / 0.9)
				else math.max(0, hopper.out - delta / 0.9)
			hopper.resting = false
		end
		if hopper.out > 0 then
			stroll(hopper, now)
			continue
		end
		local time = (now + hopper.phase) % HOP_EVERY
		if time < HOP_SECONDS and distance < HOP_DISTANCE then
			local progress = time / HOP_SECONDS
			local up = CFrame.new(0, math.sin(progress * math.pi) * 2.4, 0)
			hopper.model:PivotTo(hopper.home * up * CFrame.Angles(0, progress * math.pi * 2, 0))
			hopper.resting = false
		elseif not hopper.resting then
			hopper.resting = true
			hopper.model:PivotTo(hopper.home)
		end
	end
end

function Effects.plotOf(userId: number): Instance?
	for _, plot in map:GetChildren() do
		if plot:GetAttribute("Owner") == userId then
			return plot
		end
	end
	return nil
end

-- Durante un evento cielo, squarcio e aria prendono il suo colore, e gli anelli accelerano.
local atmosphere = Lighting:WaitForChild("Atmosphere") :: Atmosphere
local tint = Instance.new("ColorCorrectionEffect")
tint.Parent = Lighting
local weather = Instance.new("Part")
weather.Name = "Weather"
weather.Size = Vector3.new(130, 1, 130)
weather.Transparency = 1
weather.Anchored = true
weather.CanCollide, weather.CanTouch, weather.CanQuery = false, false, false
weather.Parent = workspace
local rain = Instance.new("ParticleEmitter")
rain.Enabled = false
rain.Texture = STAR
rain.LightEmission = 0.35
rain.LightInfluence = 0
rain.Size = NumberSequence.new(2.4, 0.6)
rain.EmissionDirection = Enum.NormalId.Bottom
rain.Speed = NumberRange.new(18, 30)
rain.Lifetime = NumberRange.new(2.5)
Alive.detail(weather, function(full)
	rain.Rate = if full then 45 else 8
end)
rain.Parent = weather
local calmSky = atmosphere.Color
local ringSpeed = 1
local riftColor: Color3? -- il colore dell'evento in corso

local function paintRift(gate: Portal, color: Color3?, seconds: number)
	local info = TweenInfo.new(seconds)
	local light = if color then color:Lerp(Color3.new(1, 1, 1), 0.5) else gate.calm
	TweenService:Create(gate.core, info, { Color = glow(light) }):Play()
	for _, circle in gate.water do
		local tint = if color then color:Lerp(Color3.new(), circle.deep) else circle.calm
		TweenService:Create(circle.part, info, { Color = tint }):Play()
	end
end

-- Lo stile scelto da chi gioca: il suo portale cambia colore sotto i suoi occhi.
local original = { core = past.calm, water = {} :: { Color3 }, swirl = {} :: { [BasePart]: Color3 } }
for index, circle in water do
	original.water[index] = circle.calm
end
for _, part in swirl:GetChildren() do
	original.swirl[part :: BasePart] = (part :: BasePart).Color
end
function Effects.setStyle(portal: string, party: string)
	style.party = party
	local chosen = Rules.style("portal", portal)
	if style.portal == portal or not chosen then
		return
	end
	style.portal = portal
	local plain = chosen.need == nil
	local main = Color3.fromHex(chosen.colors[1])
	past.calm = if plain then original.core else main:Lerp(Color3.new(1, 1, 1), 0.5)
	for index, circle in water do
		circle.calm = if plain then original.water[index] else main:Lerp(Color3.new(), circle.deep)
	end
	local index = 0
	for part, color in original.swirl do
		index += 1
		local goal = if plain then color else Color3.fromHex(chosen.colors[index % #chosen.colors + 1])
		TweenService:Create(part, TweenInfo.new(0.6), { Color = goal }):Play()
	end
	paintRift(past, riftColor, 0.6)
end

-- Durante la mira lo squarcio prende il colore dell'epoca puntata e gira più forte (`speed`); nil per tornare normale.
function Effects.tintRift(color: Color3?, speed: number?, ahead: boolean?)
	for _, gate in { past, future } do
		local mine = if (gate == future) == (ahead == true) then color else nil
		paintRift(gate, mine or (if gate == past then riftColor else nil), 0.15)
		gate.boost = if mine then speed or 3 else 1
	end
end

-- Finché non lo si apre, il Portale del Futuro dorme: grigio e lento. Aprirlo è una festa.
local awake: boolean?
local bright = { core = future.calm, water = {} :: { Color3 } }
for index, circle in future.water do
	bright.water[index] = circle.calm
end
function Effects.wake(open: boolean)
	if open == awake then
		return
	end
	local born = awake == false and open
	awake = open
	local ash = Color3.fromHex("8F8BA8")
	future.calm = if open then bright.core else ash
	for index, circle in future.water do
		circle.calm = if open then bright.water[index] else ash:Lerp(Color3.new(), circle.deep)
	end
	paintRift(future, nil, 0.8)
	if born then
		local color = bright.core
		Effects.swallow(color, #Config.eras)
		Effects.shockwave(future.center, color, 200, 1.6)
		for step = 0, 5 do
			local angle = step * math.pi / 3
			Effects.confetti(future.center.Position + Vector3.new(math.cos(angle) * 38, 8, math.sin(angle) * 38), 1.3)
		end
	end
end

function Effects.setEvent(event: Config.Event?)
	local info = TweenInfo.new(2)
	local color = if event then Color3.fromHex(event.color) else past.calm
	riftColor = if event then color else nil
	paintRift(past, riftColor, 2)
	TweenService:Create(atmosphere, info, { Color = if event then color else calmSky }):Play()
	local wash = if event then Color3.new(1, 1, 1):Lerp(color, 0.22) else Color3.new(1, 1, 1)
	TweenService:Create(tint, info, { TintColor = wash }):Play()
	ringSpeed = if event then 4 else 1
	rain.Color = ColorSequence.new(color)
	rain.Enabled = event ~= nil
	if event then
		Sound.play("event")
		Effects.shockwave(core.CFrame, color, 220, 1.6)
	end
end

-- L'Eclisse: il sole si spegne su tutto il server. Un disco nero con la corona sale sopra lo squarcio, il mondo va in penombra.
local eclipsed = false
function Effects.eclipse()
	if eclipsed then
		return
	end
	eclipsed = true
	local before =
		{ Brightness = Lighting.Brightness, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient }
	local dark = Color3.fromHex("3A2A5E")
	local info = TweenInfo.new(1.4, Enum.EasingStyle.Sine)
	TweenService:Create(Lighting, info, { Brightness = 0.25, Ambient = dark, OutdoorAmbient = dark }):Play()
	local sky = Instance.new("Model")
	local function plate(
		name: string,
		radius: number,
		color: string,
		neon: boolean,
		back: number,
		transparency: number
	): Part
		local part = Instance.new("Part")
		part.Name = name
		part.Shape = Enum.PartType.Cylinder
		part.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
		part.Color = Color3.fromHex(color)
		part.Transparency = transparency
		part.Size = Vector3.new(1, radius * 2, radius * 2)
		part.CFrame = CFrame.new(0, 0, back) * CFrame.Angles(0, math.pi / 2, 0)
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
		part.Parent = sky
		return part
	end
	plate("Moon", 46, "07050D", false, 4, 0)
	plate("Corona", 50, "FFF3D0", true, 2, 0)
	plate("Halo", 60, "FFB52E", true, 0, 0.55)
	plate("Glow", 78, "FF7A3D", true, -2, 0.82)
	for index = 1, 12 do -- le fiamme della corona
		local flare = Instance.new("Part")
		flare.Material, flare.Color = Enum.Material.Neon, Color3.fromHex(if index % 2 == 0 then "FFF3D0" else "FFC24A")
		flare.Transparency = 0.25
		flare.Size = Vector3.new(3, if index % 2 == 0 then 46 else 28, 1)
		flare.CFrame = CFrame.Angles(0, 0, index / 12 * math.pi * 2) * CFrame.new(0, 62, 1)
		flare.Anchored = true
		flare.CanCollide, flare.CanTouch, flare.CanQuery, flare.CastShadow = false, false, false, false
		flare.Parent = sky
	end
	sky.WorldPivot = CFrame.identity
	sky.Parent = workspace
	Sound.play("boom", 0.6)
	Sound.play("riser", 0.7)
	task.spawn(function()
		animate(9, function(progress, time)
			local shown = math.min(time / 1.4, 1, (1 - progress) * 9 / 1.2)
			local grown = TweenService:GetValue(math.max(shown, 0), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			local spot = center.Position + Vector3.new(0, 210 + math.sin(time) * 3, 0)
			local camera = workspace.CurrentCamera
			local eye = if camera and math.abs(camera.CFrame.Position.Y) < 1000
				then camera.CFrame.Position
				else center.Position
			sky:ScaleTo(math.max(grown, 0.02))
			-- il davanti dei dischi è +Z
			sky:PivotTo(CFrame.lookAt(spot, spot * 2 - eye) * CFrame.Angles(0, 0, time * 0.25))
		end)
		sky:Destroy()
		TweenService:Create(Lighting, TweenInfo.new(1.2), before):Play()
		Effects.shockwave(center, Color3.fromHex("FFE9B0"), 240, 1.4)
		eclipsed = false
	end)
end

local BEHIND = 70 -- il Portale è tutto dietro la camera
local SPIN = { -0.25, 0.5, -1.3 }
-- Vero se non c'era niente da muovere: durante lo spettacolo la camera è altrove, e alle spalle non si vede.
local function turn(gate: Portal, delta: number, way: number): boolean
	local since = os.clock() - gate.punchedAt
	local camera = workspace.CurrentCamera
	if camera then
		local to = camera.CFrame.Position - gate.center.Position
		if since > 2.5 and (to.Magnitude > 1200 or camera.CFrame.LookVector:Dot(to) > BEHIND) then
			return true
		end
		local gap = (math.atan2(to.X, to.Z) - gate.yaw + math.pi) % (2 * math.pi) - math.pi
		gate.yaw += gap * math.min(delta * 5, 1)
	end
	local kick = math.exp(-2.2 * since)
	local base = gate.center * CFrame.Angles(0, gate.yaw, 0)
	local turned = gate.turned
	for index, spin in SPIN do
		turned[index] += delta * spin * way * (ringSpeed * gate.boost + 9 * kick)
	end
	gate.frame:PivotTo(base)
	gate.disc:PivotTo(base)
	for index, ring in gate.rings do
		ring:PivotTo(base * CFrame.Angles(0, 0, turned[index]))
	end
	gate.swirl:PivotTo(base * CFrame.new(0, 0, 1.6 * gate.scale) * CFrame.Angles(0, 0, turned[3]))
	if since < 2.5 then
		local punch = 1 + 0.16 * kick * math.sin(since * 16)
		gate.rings[2]:ScaleTo(punch)
		gate.swirl:ScaleTo(punch)
	end
	return false
end

RunService.RenderStepped:Connect(function(delta)
	-- Il Portale guarda sempre chi gioca, ognuno sul suo schermo: di taglio sarebbe una riga.
	hop(os.clock(), delta)
	if rain.Enabled and player.Character then
		weather.CFrame = CFrame.new(player.Character:GetPivot().Position + Vector3.new(0, 55, 0))
	end
	if turn(past, delta, 1) then
		return
	end
	turn(future, delta, if awake then -1 else -0.12) -- verso il futuro gira al contrario
	for index, hand in hands do -- all'indietro, naturalmente
		hand:PivotTo(hand:GetPivot() * CFrame.Angles(0, delta * ringSpeed * (if index == 1 then 0.6 else 0.1), 0))
	end
end)

return Effects
