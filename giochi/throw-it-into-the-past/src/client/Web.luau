--!strict
-- La Rete del Tempo: una rete da pesca di corda luminosa. Ogni gesto dice dove vorrebbe stare ogni nodo; la stoffa lo insegue
-- con il suo peso, e le corde non si allungano. Chi la usa chiama un gesto e poi net:step(delta), a ogni fotogramma.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Ui = require(script.Parent.Ui)
local Gestures = require(ReplicatedStorage.Shared.Gestures)
local glow = require(ReplicatedStorage.Shared.Glow)

local TAU = math.pi * 2
local STEP = 1 / 60
local MOST = 0.1 -- secondi recuperati al massimo in un fotogramma
local KEEP = 0.72 -- velocità che resta a ogni passo
local PULL = 0.11 -- quanto ogni passo riporta i nodi alla forma voluta
local LAG = 0.14 -- quanto il bordo resta indietro quando la rete corre
local JUMP = 60 -- oltre questi studs è un cambio di scena, non un movimento
local SIZE = 6 -- lunghezza della rete dalla cima al bordo
local CLOSED = math.pi * 0.96 -- il sacco chiuso: il bordo quasi si tocca, sotto
local WIDTH = 0.15
local GOLD = Color3.fromHex("FFC629")
local SHADOW = Color3.fromHex("1C0B4A")

-- Un aspetto per livello: corda, bordo, pesi
local LOOKS = {
	{ "FFB03A", "FF7A2E", "FFE04A" },
	{ "FF9430", "FF4A3A", "FFD23F" },
	{ "FF7A3C", "FFC629", "5FE36A" },
	{ "FF5A4A", "FFB03A", "44EAFF" },
	{ "FF4F8B", "FFD23F", "8CFF5A" },
	{ "4FE36A", "FFE04A", "FF5AA8" },
	{ "FFC629", "FF8A1E", "FF4FA0" },
	{ "FFC21A", "3FE0C0", "B46BFF" },
	{ "FFCF2E", "FF4FA0", "44EAFF" },
	{ "2FD8FF", "2F8BFF", "FFE04A" },
	{ "3FA8FF", "44FFD8", "FF5AA8" },
	{ "3FF0C8", "8A6BFF", "FFC629" },
	{ "B46BFF", "FF5AC8", "44EAFF" },
	{ "FF5AC8", "6F6BFF", "FFE04A" },
	{ "8A5BFF", "2FE8FF", "FF7AC0" },
	{ "FF4FD0", "FFC629", "2FE8FF" },
}

type Quality = { light: boolean, calm: boolean }
type Edge = { a: number, b: number, rest: number, beam: Beam, wide: number, color: ColorSequence, cut: number }
type Kick = { at: number, way: Vector3, force: number }
type Turn = { time: number?, phase: number }

local Web = {}
local Net = {}
Net.__index = Net

local function smooth(value: number): number
	local x = math.clamp(value, 0, 1)
	return x * x * (3 - 2 * x)
end

local function mix(from: number, to: number, at: number): number
	return from + (to - from) * at
end

-- Il giro del lazo accelera con la potenza senza saltare. Rete e braccio usano lo stesso, così vanno insieme.
local function turn(state: Turn, time: number, power: number, calm: boolean): number
	local delta = math.clamp(time - (state.time or time), 0, MOST)
	state.time = time
	state.phase += delta * (if calm then 3 else 6 + 8 * power)
	return state.phase
end

local function part(name: string, size: number, color: Color3, material: Enum.Material, parent: Instance): Part
	local item = Instance.new("Part")
	item.Name = name
	item.Shape = Enum.PartType.Ball
	item.Size = Vector3.one * size
	item.Color = color
	item.Material = material
	item.Anchored, item.CastShadow = true, false
	item.CanCollide, item.CanTouch, item.CanQuery = false, false, false
	item.Parent = parent
	return item
end

-- Due toni che si alternano: da vicino la corda sembra intrecciata.
local function braid(from: Color3, to: Color3, plain: boolean): ColorSequence
	if plain then
		return ColorSequence.new(from, to)
	end
	local points = {}
	for index = 0, 8 do
		local color = from:Lerp(to, index / 8)
		points[index + 1] =
			ColorSequenceKeypoint.new(index / 8, color:Lerp(Color3.new(), if index % 2 == 0 then 0 else 0.4))
	end
	return ColorSequence.new(points)
end

local function create(parent: Instance, level: number, quality: Quality)
	local light = quality.light
	local rings, spokes = if light then 3 else 4, if light then 6 else 10
	local look = LOOKS[math.clamp(math.floor(level), 1, #LOOKS)]
	local rope, rim, bright = Color3.fromHex(look[1]), Color3.fromHex(look[2]), glow(Color3.fromHex(look[3]))
	local rich = math.clamp(level / #LOOKS, 0, 1)

	local model = Instance.new("Model")
	model.Name = "TimeNet"
	local host = part("Top", 0.1, rope, Enum.Material.Neon, model) -- segue la cima: gli attacchi sono relativi a lui
	host.Transparency = 1
	local lamp: PointLight?
	if not light then
		local new = Instance.new("PointLight")
		new.Color, new.Range, new.Brightness = rope, 14, 0.6 + 0.6 * rich
		new.Parent = host
		lamp = new
	end

	local function attach(): Attachment
		local item = Instance.new("Attachment")
		item.Parent = host
		return item
	end
	local function beam(from: Attachment, to: Attachment, wide: number, color: ColorSequence, segments: number): Beam
		local item = Instance.new("Beam")
		item.Attachment0, item.Attachment1 = from, to
		item.Width0, item.Width1 = wide, wide
		item.Color = color
		item.FaceCamera = true
		item.Segments = segments
		item.LightInfluence = 0
		item.LightEmission = 0.1 + 0.3 * rich
		item.Parent = host
		return item
	end

	-- I nodi: la cima, poi gli anelli. Ogni anello è girato di mezzo passo, così le maglie sono rombi come nelle reti vere.
	local angle, ring, knots = { 0 }, { 0 }, { attach() }
	for level1 = 1, rings do
		for spoke = 0, spokes - 1 do
			table.insert(angle, (spoke + level1 / 2) * TAU / spokes)
			table.insert(ring, level1)
			table.insert(knots, attach())
		end
	end
	local edges: { Edge } = {}
	local random = Random.new()
	local ropeColor, rimColor = braid(rope, rope, light), braid(rim, rim, light)
	local lastColor = braid(rope, rim, light)
	local function tie(a: number, b: number)
		local one, two = ring[a] / rings, ring[b] / rings
		local onRim = ring[a] == rings
		local color = if onRim then rimColor elseif ring[b] == rings then lastColor else ropeColor
		local wide = WIDTH * (if onRim then 1.7 else 1)
		table.insert(edges, {
			a = a,
			b = b,
			rest = math.sqrt(one * one + two * two - 2 * one * two * math.cos(angle[a] - angle[b])),
			beam = beam(knots[a], knots[b], wide, color, if light then 1 else 8),
			wide = wide,
			color = color,
			cut = random:NextNumber(0.2, 0.9), -- quando si spezza, nello scoppio
		})
	end
	local function node(level1: number, spoke: number): number
		return 2 + (level1 - 1) * spokes + spoke % spokes
	end
	for spoke = 0, spokes - 1 do
		tie(1, node(1, spoke))
		for level1 = 1, rings - 1 do
			tie(node(level1, spoke), node(level1 + 1, spoke))
			tie(node(level1, spoke), node(level1 + 1, spoke - 1))
		end
		tie(node(rings, spoke), node(rings, spoke + 1))
	end

	-- I pesi sul bordo: uno per nodo, e a grafica piena uno anche a metà corda
	local parts: { BasePart } = {}
	local beads: { { a: number, b: number } } = {}
	local trails: { Trail } = {}
	local sparks: { ParticleEmitter } = {}
	for spoke = 0, spokes - 1 do
		for half = 0, if light then 0 else 1 do
			local bead = part("Bead", if half == 0 then 0.5 else 0.32, bright, Enum.Material.Neon, model)
			if rich > 0.6 then
				bead.Shape = Enum.PartType.Block -- dalla rete di cristallo in su i pesi sono gemme
			end
			table.insert(parts, bead)
			table.insert(beads, { a = node(rings, spoke), b = node(rings, spoke + half) })
			if half == 0 and not light and spoke % 2 == 0 then
				local up, down = Instance.new("Attachment"), Instance.new("Attachment")
				up.Position, down.Position = Vector3.new(0, 0.16, 0), Vector3.new(0, -0.16, 0)
				up.Parent, down.Parent = bead, bead
				local trail = Instance.new("Trail")
				trail.Attachment0, trail.Attachment1 = up, down
				trail.Color = ColorSequence.new(rim, rope)
				trail.Transparency = NumberSequence.new(0.35, 1)
				trail.WidthScale = NumberSequence.new(1, 0)
				trail.Lifetime = 0.28
				trail.FaceCamera = true
				trail.LightInfluence = 0
				trail.Enabled = false
				trail.Parent = bead
				table.insert(trails, trail)
			end
			if half == 0 and (spoke == 0 or (spoke == 5 and not light)) then
				local spark = Instance.new("ParticleEmitter")
				spark.Texture = "rbxasset://textures/particles/sparkles_main.dds"
				spark.Color = ColorSequence.new(GOLD, rim)
				spark.Size = NumberSequence.new(0.7, 0)
				spark.Lifetime = NumberRange.new(0.3, 0.7)
				spark.Speed = NumberRange.new(1, 5)
				spark.SpreadAngle = Vector2.new(180, 180)
				spark.Rate = 28
				spark.LightInfluence = 0
				spark.Enabled = false
				spark.Parent = bead
				table.insert(sparks, spark)
			end
		end
	end
	-- Ciò che si dibatte nel sacco: tre bolle d'ombra, sempre le stesse. Di che creatura si tratta non lo dicono mai.
	local lumps: { Part } = {}
	for index = 1, 3 do
		lumps[index] = part("Shadow", 1, SHADOW, Enum.Material.SmoothPlastic, model)
		lumps[index].Transparency = 1
		table.insert(parts, lumps[index])
	end

	local hold, top = attach(), attach()
	top.CFrame, hold.CFrame = CFrame.Angles(0, 0, -math.pi / 2), CFrame.Angles(0, 0, math.pi / 2) -- la corda pende in giù
	local line = beam(top, hold, WIDTH * 1.5, braid(rim, rope, light), if light then 8 else 20)
	line.Enabled = false

	local count = #angle
	local self = {
		model = model,
		host = host,
		lamp = lamp,
		glare = if lamp then lamp.Brightness else 0,
		knots = knots,
		edges = edges,
		parts = parts,
		places = table.create(#parts, CFrame.identity) :: { CFrame },
		beads = beads,
		trails = trails,
		sparks = sparks,
		lumps = lumps,
		hold = hold,
		line = line,
		hand = nil :: Vector3?,
		gold = braid(GOLD, Color3.fromHex("FFF0B0"), light),
		rings = rings,
		angle = angle,
		ring = ring,
		radius = table.create(rings + 1, 0), -- la forma voluta, anello per anello: larghezza, altezza, giro, spostamento
		height = table.create(rings + 1, 0),
		twist = table.create(rings + 1, 0),
		drift = table.create(rings + 1, Vector3.zero) :: { Vector3 },
		goal = table.create(count, Vector3.zero) :: { Vector3 }, -- dove il nodo vorrebbe stare
		lag = table.create(count, Vector3.zero) :: { Vector3 }, -- quanto si è spostata la forma dall'ultimo passo
		off = table.create(count, Vector3.zero) :: { Vector3 }, -- distanza dalla forma: adesso, per la velocità, al passo prima
		old = table.create(count, Vector3.zero) :: { Vector3 },
		last = table.create(count, Vector3.zero) :: { Vector3 },
		shown = table.create(count, Vector3.zero) :: { Vector3 }, -- dove si vede
		flight = table.create(count, Vector3.zero) :: { Vector3 },
		random = random,
		calm = quality.calm,
		mode = "",
		clock = 0,
		rest = 0, -- secondi non ancora simulati
		size = SIZE,
		sag = 0,
		wind = 0,
		girth = 0, -- raggio delle bolle d'ombra
		turned = { phase = 0 } :: Turn,
		kicks = {
			{ at = -9, way = Vector3.xAxis, force = 0 },
			{ at = -9, way = Vector3.zAxis, force = 0 },
		} :: { Kick },
		nextKick = 0,
		shining = false,
		fade = 0,
		thick = 0, -- spessore già scritto sulle corde
	}
	model.Parent = parent
	return setmetatable(self, Net)
end

export type Net = typeof(create(workspace, 1, { light = false, calm = false }))

function Web.new(parent: Instance, level: number, quality: Quality?): Net
	return create(parent, level, quality or { light = Alive.light, calm = Ui.calm() })
end

-- Cambia gesto. La rete parte da dove si trova e raggiunge la forma nuova da sola.
local function begin(self: Net, mode: string): boolean
	if self.mode == mode then
		return false
	end
	if self.mode == "burst" then
		self.fade, self.thick = 0, 0
		for _, edge in self.edges do
			edge.beam.Enabled = true
		end
		for index = 1, #self.beads do
			self.parts[index].Transparency = 0
		end
	end
	local running = mode == "spin" or mode == "cast" or mode == "fly"
	for _, trail in self.trails do
		trail.Enabled = running
	end
	for _, lump in self.lumps do
		lump.Transparency = if mode == "sack" then 0.08 else 1
	end
	return true
end

-- Dopo aver scritto `goal`: ricorda quanto si è mossa la forma, oppure riparte da ciò che si vede.
local function place(self: Net, index: number, at: Vector3, fresh: boolean, jump: boolean)
	if jump then
		self.off[index], self.old[index], self.last[index], self.lag[index] =
			Vector3.zero, Vector3.zero, Vector3.zero, Vector3.zero
		self.shown[index] = at
	elseif fresh then
		local gap = self.shown[index] - at
		self.off[index], self.old[index], self.last[index], self.lag[index] = gap, gap, gap, Vector3.zero
	else
		self.lag[index] += at - self.goal[index]
	end
	self.goal[index] = at
end

-- Stende la forma degli anelli attorno a `top`. `up` va dal bordo verso la cima; `ripple` è l'onda che corre sul bordo.
local function lay(self: Net, mode: string, top: Vector3, up: Vector3, side: Vector3, ripple: number, wave: number)
	local fresh = begin(self, mode)
	local jump = self.mode == "" or (top - self.goal[1]).Magnitude > JUMP
	local other = side:Cross(up)
	for index, angle in self.angle do
		local ring = self.ring[index] + 1
		local turned = angle + self.twist[ring]
		local radius = self.radius[ring]
		local height = self.height[ring] + ripple * math.sin(2 * angle + wave) * self.ring[index] / self.rings
		place(
			self,
			index,
			top
				+ self.drift[ring]
				+ side * (math.cos(turned) * radius)
				+ other * (math.sin(turned) * radius)
				+ up * height,
			fresh,
			jump
		)
	end
	if jump then
		for _, trail in self.trails do
			trail:Clear()
		end
	end
	self.mode = mode
end

-- Una fetta di sfera lunga `size` dalla cima al bordo: con `bend` 0 è un disco piatto, con CLOSED è un sacco.
local function dome(self: Net, size: number, bend: number)
	local ball = size / math.max(bend, 0.01)
	for ring = 1, self.rings + 1 do
		local turned = (ring - 1) / self.rings * bend
		self.radius[ring] = ball * math.sin(turned)
		self.height[ring] = ball * (math.cos(turned) - 1)
		self.twist[ring] = 0
		self.drift[ring] = Vector3.zero
	end
end

-- Il lazo da cowboy: la rete gira larga sopra la testa, inclinata, e la corda scende alla mano.
function Net.spin(self: Net, hand: CFrame, time: number, power: number)
	power = math.clamp(power, 0, 1)
	local phase = turn(self.turned, time, power, self.calm)
	local size = SIZE * (0.62 + 0.3 * power)
	dome(self, size, 0.9 - 0.5 * power) -- più gira, più si appiattisce
	for ring = 1, self.rings + 1 do
		self.twist[ring] = phase - 0.3 * (ring - 1) / self.rings -- il bordo resta indietro
	end
	local tilt = 0.24 + 0.12 * power
	local up = Vector3.new(math.cos(phase * 0.5) * tilt, 1, math.sin(phase * 0.5) * tilt).Unit
	local orbit = Vector3.new(math.cos(phase), 0, math.sin(phase)) * (0.6 + 0.6 * power)
	self.size, self.sag, self.wind = size, 0.12, 5
	lay(self, "spin", hand.Position + Vector3.new(0, 2.4, 0) + orbit, up, up:Cross(Vector3.zAxis).Unit, 0.4, phase * 2)
	self.hand = hand.Position
end

-- Il colpo che è riuscito: la rete si tinge d'oro e una luce la percorre.
function Net.perfect(self: Net, on: boolean)
	if on == self.shining then
		return
	end
	self.shining = on
	for _, edge in self.edges do
		edge.beam.Color = if on then self.gold else edge.color
		edge.beam.Brightness = 1
	end
	for _, spark in self.sparks do
		spark.Enabled = on
	end
end

-- Tinge tutte le corde: nel viaggio la rete ha il colore opposto a quello dell'epoca, così si stacca dal fondo.
function Net.dye(self: Net, color: Color3)
	self:perfect(false)
	local rope, rim = ColorSequence.new(color), ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.35))
	for _, edge in self.edges do
		edge.beam.Color = if self.ring[edge.a] == self.rings then rim else rope
	end
	self.line.Color = rope
	for _, trail in self.trails do
		trail.Color = rope
	end
end

-- La campana che corre con la bocca avanti: `open` 0 è chiusa come una fune, 1 è spalancata.
local function bell(
	self: Net,
	open: number,
	time: number,
	roll: number,
	snake: number,
	look: Vector3
): (Vector3, Vector3)
	local up = -look
	local side = up:Cross(if math.abs(up.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis).Unit
	local other = side:Cross(up)
	local calm = if self.calm then 0.3 else 1
	dome(self, SIZE, 1.75)
	for ring = 1, self.rings + 1 do
		local far = (ring - 1) / self.rings
		local breath = 1 + 0.1 * calm * math.sin(time * 7 - far * 4)
		self.radius[ring] = mix(0.28 * far, self.radius[ring] * breath, open)
		self.height[ring] = mix(-SIZE * far, self.height[ring], open)
		self.twist[ring] = roll - 0.25 * far
		local sway = snake * calm * (1 - far)
		self.drift[ring] = side * (math.sin(time * 5 + far * 4) * sway)
			+ other * (math.cos(time * 3.7 + far * 3) * sway)
	end
	self.size = SIZE
	return up, side
end

-- L'arco del lancio: un punto della curva, da 0 a 1, e la direzione in quel punto.
function Web.path(from: Vector3, to: Vector3, at: number): (Vector3, Vector3)
	local peak = (from + to) / 2 + Vector3.new(0, 12, 0)
	local first, second = from:Lerp(peak, at), peak:Lerp(to, at)
	return first:Lerp(second, at), (second - first).Unit
end

-- Il lancio, lungo la stessa curva dei puntini della mira: parte a fune, frusta e si apre girando.
function Net.cast(self: Net, from: CFrame, to: CFrame, share: number)
	share = math.clamp(share, 0, 1)
	local at, look = Web.path(from.Position, to.Position, share)
	local open = smooth((share - 0.1) / 0.6)
	local up, side = bell(self, open, share * 1.5, share * (if self.calm then 3 else 11), 1.3 * (1 - share), look)
	self.sag, self.wind = 0.1 * (1 - share), 8
	lay(self, "cast", at + up * 2, up, side, 0.5 * open, share * 20)
end

-- Il viaggio nel tunnel: gonfia di vento, ondeggia e gira piano. `at` guarda dove si va.
function Net.fly(self: Net, at: CFrame, open: number, time: number)
	open = math.clamp(open, 0, 1)
	local up, side = bell(self, open, time, time * (if self.calm then 0.3 else 1.1), 0.7, at.LookVector)
	self.sag, self.wind = 0.03, if self.calm then 4 else 14
	lay(self, "fly", at.Position + up * SIZE * 0.4, up, side, 0.45 * open, time * 6)
end

-- La forma del sacco attorno a `radius`, un po' a goccia verso la corda.
local function bag(self: Net, radius: number, bend: number, neck: number)
	dome(self, radius * CLOSED, bend)
	for ring = 1, self.rings + 1 do
		self.height[ring] += radius * 0.35 * neck * math.max(1 - (ring - 1) / self.rings * 2.5, 0) ^ 2
	end
	self.size = radius * CLOSED * 1.4 -- corda in più: i calci devono poterla gonfiare
end

-- La presa: si spalanca sopra il bersaglio, cade e gli si chiude attorno. Il lato alto di `center` è quello della corda.
function Net.grab(self: Net, center: CFrame, radius: number, share: number)
	local open, wrap = smooth(share / 0.35), smooth((share - 0.35) / 0.65)
	bag(self, radius, mix(mix(1.4, 0.35, open), CLOSED, wrap), wrap)
	local cinch = 1 - 0.1 * math.sin(math.clamp((share - 0.8) / 0.2, 0, 1) * math.pi)
	for ring = 1, self.rings + 1 do
		self.radius[ring] *= cinch
		self.twist[ring] = (1 - wrap) * -1.5
	end
	self.sag, self.wind = 0.06 * (1 - wrap), 8 * (1 - wrap)
	local up = center.UpVector
	local top = center.Position + up * radius * mix(mix(2.4, 1.7, open), 1, wrap)
	lay(self, "grab", top, up, center.RightVector, radius * 0.12 * (1 - wrap), share * 14)
end

-- Il sacco pieno: calci a caso, da dentro. `struggle` 0..1. Il lato alto di `at` è quello della corda.
function Net.sack(self: Net, at: CFrame, radius: number, struggle: number, time: number)
	struggle = math.clamp(struggle, 0, 1) * (if self.calm then 0.3 else 1)
	bag(self, radius, CLOSED, 1)
	local up, side = at.UpVector, at.RightVector
	if self.mode ~= "sack" then
		self.nextKick = time
		for _, kick in self.kicks do
			kick.at = -9
		end
		for _, lump in self.lumps do
			lump.Size = Vector3.one * radius * 1.4
		end
	end
	if time >= self.nextKick then
		local first = self.kicks[1]
		self.kicks[1] = self.kicks[2]
		self.kicks[2] = first
		first.at, first.way = time, self.random:NextUnitVector()
		first.force = radius * 0.6 * struggle * self.random:NextNumber(0.6, 1.2)
		self.nextKick = time + self.random:NextNumber(0.12, 0.75) / (0.5 + struggle)
	end
	local center = at.Position
	local shove, taut = Vector3.zero, 0
	for _, kick in self.kicks do
		local since = math.max(time - kick.at, 0)
		local hit = kick.force * (if since < 0.06 then since / 0.06 else math.exp((0.06 - since) * 4.5))
		kick.force = if since > 1.5 then 0 else kick.force
		shove += kick.way * hit
		taut += hit
	end
	center += shove * 0.3
	self.sag, self.wind = 0.012 * math.sin(time * 45) * math.min(taut / radius * 3, 1), 0
	lay(self, "sack", center + up * radius, up, side, 0, 0)
	for index = 2, #self.goal do -- la corda si gonfia dove arriva il calcio
		local out = (self.goal[index] - center).Unit
		local push = out:Dot(shove)
		-- dall'altra parte rientra: il peso si sposta
		local bulge = out * (if push > 0 then push * push / (radius * 0.6) + push * 0.4 else push * 0.35)
		self.goal[index] += bulge
		self.lag[index] += bulge
	end
	for index in self.lumps do
		local spot = index * 2.1 + time * (0.6 + struggle)
		local wander = Vector3.new(math.sin(spot * 1.3), math.sin(spot * 1.9), math.cos(spot * 1.1)) * radius * 0.16
		self.places[#self.beads + index] = CFrame.new(center + wander + shove * (0.3 + index * 0.15))
	end
end

-- Lo scoppio: le corde si staccano una dopo l'altra e volano via in luce. Si può chiamare anche in ordine sparso.
function Net.burst(self: Net, share: number)
	share = math.clamp(share, 0, 1)
	if begin(self, "burst") then
		local middle = Vector3.zero
		for _, at in self.shown do
			middle += at / #self.shown
		end
		for index, at in self.shown do
			local way = at - middle
			way = if way.Magnitude > 0.01 then way.Unit else Vector3.yAxis
			self.flight[index] = (way + self.random:NextUnitVector()) * self.random:NextNumber(7, 13)
			place(self, index, at, true, true)
			self.last[index] = at -- da qui in poi `last` è il punto di partenza
		end
		for _, spark in self.sparks do
			spark:Emit(if self.calm then 8 else 26)
		end
	end
	self.mode, self.fade = "burst", share
	local gone = 1 - (1 - share) ^ 3
	for index, flight in self.flight do
		self.goal[index] = self.last[index] + flight * gone - Vector3.new(0, 4 * share * share, 0)
	end
	for _, edge in self.edges do
		edge.beam.Enabled = share < edge.cut
	end
	for index = 1, #self.beads do
		self.parts[index].Transparency = share
	end
end

-- Il capo della corda, o nil per toglierla.
function Net.rope(self: Net, hand: Vector3?)
	self.hand = hand
end

-- Un passo di stoffa: slancio, richiamo verso la forma, vento, poi le corde che non si allungano.
local function simulate(self: Net, share: number)
	self.clock += STEP
	local goal, off, old, shown = self.goal, self.off, self.old, self.shown
	local limit = self.size * 0.06
	local blow = self.wind * STEP * STEP
	for index, now in off do
		local far = self.ring[index] / self.rings
		local shift = self.lag[index] * -(LAG * far * share)
		if shift.Magnitude > limit then
			shift = shift.Unit * limit
		end
		local new = (now + (now - old[index]) * KEEP + shift) * (1 - PULL * (1.6 - far))
		if blow > 0 then
			local seed = index * 7.3
			new += Vector3.new(
				math.noise(self.clock * 2.5, seed),
				math.noise(seed, self.clock * 2.5),
				math.noise(self.clock * 2.5, 5, seed)
			) * (blow * 20 * far)
		end
		self.last[index] = now
		old[index] = now + shift * 0.5
		shown[index] = goal[index] + new
	end
	for _ = 1, 4 do
		for _, edge in self.edges do
			local a, b = edge.a, edge.b
			local gap = shown[b] - shown[a]
			local long, rest = gap.Magnitude, edge.rest * self.size
			if long > rest then
				local fix = gap * ((long - rest) / long)
				if a == 1 then -- la cima la tiene la corda
					shown[b] -= fix
				else
					shown[a] += fix * 0.5
					shown[b] -= fix * 0.5
				end
			end
		end
	end
	for index, at in shown do
		off[index] = at - goal[index]
	end
end

function Net.step(self: Net, delta: number)
	if self.mode == "" then
		return
	end
	local shown = self.shown
	local bursting = self.mode == "burst"
	if bursting then
		for index, at in self.goal do
			shown[index] = at
		end
	else
		self.rest += math.clamp(delta, 0, MOST)
		local steps = math.floor(self.rest / STEP + 1e-4)
		for _ = 1, steps do
			simulate(self, 1 / steps)
		end
		if steps > 0 then
			for index = 1, #self.lag do
				self.lag[index] = Vector3.zero
			end
		end
		self.rest = math.max(self.rest - steps * STEP, 0)
		local alpha = self.rest / STEP
		for index, at in self.goal do -- tra un passo e l'altro: fluida anche a 120 fotogrammi
			shown[index] = at + self.last[index]:Lerp(self.off[index], alpha)
		end
	end

	local top = shown[1]
	self.host.CFrame = CFrame.new(top)
	for index, knot in self.knots do
		knot.Position = shown[index] - top
	end
	for index, bead in self.beads do
		self.places[index] = CFrame.new((shown[bead.a] + shown[bead.b]) / 2)
	end
	workspace:BulkMoveTo(self.parts, self.places, Enum.BulkMoveMode.FireCFrameChanged)

	-- Da lontano, e quando la rete è grande, le corde si ingrossano o sparirebbero. Si riscrivono solo quando cambia davvero.
	local camera = workspace.CurrentCamera
	local distance = if camera then (camera.CFrame.Position - top).Magnitude else 0
	local thick = math.round(math.clamp(distance / 35, math.sqrt(math.max(self.size / SIZE, 1)), 7) * 5)
		/ 5
		* (1 - self.fade)
	if thick ~= self.thick then
		self.thick = thick
		for _, edge in self.edges do
			edge.beam.Width0, edge.beam.Width1 = edge.wide * thick, edge.wide * thick
		end
		self.line.Width0, self.line.Width1 = WIDTH * 1.5 * thick, WIDTH * 1.5 * thick
	end
	if self.shining and not self.calm then
		for _, edge in self.edges do
			edge.beam.Brightness = 1 + 0.7 * math.max(math.sin(self.clock * 9 - self.ring[edge.b] * 1.6), 0) ^ 3
		end
	end
	if self.lamp then
		self.lamp.Brightness = self.glare * (1 - self.fade)
	end

	local hand = if bursting then nil else self.hand
	self.line.Enabled = hand ~= nil
	if hand then
		self.hold.Position = hand - top
		local slack = (hand - top).Magnitude * self.sag
		self.line.CurveSize0, self.line.CurveSize1 = slack, slack
	end
end

function Net.destroy(self: Net)
	self.model:Destroy()
end

-- Il corpo di chi lancia, R15 o R6. Sostituisce l'animazione che c'è già; un pezzo che manca si salta.
local function bend(character: Model, name: string, turned: CFrame)
	-- "Root" si cerca solo nel bacino: altrove un accessorio può avere lo stesso nome
	local where: Instance? = if name == "Root" then character:FindFirstChild("LowerTorso") else character
	local joint = where and where:FindFirstChild(name, true) :: any
	if joint and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
		if joint:IsA("Motor6D") then -- le spalle dell'R6 sono montate girate: la rotazione vale per il busto
			local rest = joint.C0.Rotation
			turned = rest:Inverse() * turned * rest
		end
		joint.Transform = turned
	end
end

-- I gesti animati in Blender (art/anim/lancio.py), pronti una volta sola: un CFrame per giunto, in coda lo spostamento di Root.
local BONES = Gestures.joints
local OFFSET = #BONES + 1
local R6: { [string]: string } = { RightShoulder = "Right Shoulder", LeftShoulder = "Left Shoulder" }

local function posed(values: { number }): { CFrame }
	local out = {}
	for index = 1, #BONES do
		local x, y, z = values[index * 3 - 2], values[index * 3 - 1], values[index * 3]
		out[index] = CFrame.fromEulerAnglesYXZ(math.rad(x), math.rad(y), math.rad(z))
	end
	out[OFFSET] = CFrame.new(values[#BONES * 3 + 1], values[#BONES * 3 + 2], values[#BONES * 3 + 3])
	return out
end

-- `base`: la posa attorno a cui l'ampiezza cresce o cala. Per i cicli è la media del giro, per il lancio lo stare in piedi.
local function gesture(frames: { { number } }, loop: boolean)
	local base = table.create(#BONES * 3 + 3, 0)
	if loop then
		for index = 1, #frames - 1 do
			for channel, value in frames[index] do
				base[channel] += value / (#frames - 1)
			end
		end
	end
	local list = {}
	for index, values in frames do
		list[index] = posed(values)
	end
	return { base = posed(base), frames = list }
end

local GESTURES = {
	twirl = gesture(Gestures.twirl, true),
	whip = gesture(Gestures.whip, false),
	pull = gesture(Gestures.pull, true),
}

local turns: { [Model]: Turn } = setmetatable({}, { __mode = "k" }) :: any

-- Da chiamare a ogni PreSimulation. `time`: secondi dall'inizio del gesto. Finito, Web.relax.
function Web.pose(character: Model, kind: "twirl" | "whip" | "pull", time: number, power: number)
	power = math.clamp(power, 0, 1)
	local calm = if Ui.calm() then 0.4 else 1
	local data = GESTURES[kind]
	local last = #data.frames - 1
	local at: number, amount: number
	if kind == "twirl" then -- la fase è quella della rete: il lazo resta in mano
		local state: Turn = turns[character] or { phase = 0 }
		turns[character] = state
		at = turn(state, time, power, calm < 1) / TAU % 1 * last
		amount = mix(0.6, 1, power) * calm
	elseif kind == "whip" then
		turns[character] = nil
		at = math.clamp(time * 30, 0, last)
		amount = mix(0.75, 1, power) * calm
	else
		turns[character] = nil
		at = time / 0.75 % 1 * last
		amount = mix(0.5, 1, power) * calm
	end
	local from = data.frames[math.floor(at) + 1]
	local to = data.frames[math.min(math.floor(at) + 2, last + 1)]
	local function blend(index: number, much: number): CFrame
		return data.base[index]:Lerp(from[index]:Lerp(to[index], at % 1), much)
	end
	for index, name in BONES do
		-- nel lancio il braccio va fino in fondo anche con l'interfaccia calma: si smorza il resto del corpo
		local arm = kind == "whip"
			and (string.find(name, "Shoulder") or string.find(name, "Elbow") or string.find(name, "Wrist"))
		local turned = blend(index, if arm then 1 else amount)
		if name == "Root" then -- le gambe di altre misure spostano il bacino in proporzione
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local scale = if humanoid and humanoid.HipHeight > 0 then humanoid.HipHeight / 2 else 1
			turned = CFrame.new(blend(OFFSET, amount).Position * scale) * turned
		end
		bend(character, name, turned)
		if R6[name] then
			bend(character, R6[name], turned)
		end
	end
end

-- Le giunture tornano all'animazione normale.
function Web.relax(character: Model)
	turns[character] = nil
	for _, name in BONES do
		bend(character, name, CFrame.identity)
	end
	for _, name in R6 do
		bend(character, name, CFrame.identity)
	end
end

-- Muove il corpo a ogni fotogramma, dopo la sua animazione. Smette da solo dopo `seconds` o se il corpo sparisce;
-- ciò che restituisce lo ferma prima.
local function drive(character: Model, seconds: number, step: (number) -> ()): () -> ()
	local started = os.clock()
	local connection: RBXScriptConnection
	local function stop()
		if connection.Connected then
			connection:Disconnect()
			Web.relax(character)
		end
	end
	connection = RunService.PreSimulation:Connect(function()
		local time = os.clock() - started
		if time > seconds or not character.Parent then
			stop()
		else
			step(time)
		end
	end)
	step(0)
	return stop
end

function Web.act(character: Model, kind: "twirl" | "whip" | "pull", power: () -> number, seconds: number?): () -> ()
	return drive(character, seconds or math.huge, function(time)
		Web.pose(character, kind, time, power())
	end)
end

-- Testa e busto seguono un punto nel cielo.
function Web.watch(character: Model, at: () -> Vector3): () -> ()
	return drive(character, math.huge, function(time)
		local head = character:FindFirstChild("Head") :: BasePart?
		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if head and root then
			local way = root.CFrame:VectorToObjectSpace(at() - head.Position)
			local flat = math.max(math.sqrt(way.X * way.X + way.Z * way.Z), 0.1)
			local near = smooth(time / 0.35)
			local up = math.clamp(math.deg(math.atan2(way.Y, flat)), -20, 75) * near
			local side = math.clamp(math.deg(math.atan2(-way.X, -way.Z)), -80, 80) * near
			bend(character, "Neck", CFrame.fromEulerAnglesYXZ(math.rad(up * 0.6), math.rad(side * 0.6), 0))
			bend(character, "Waist", CFrame.fromEulerAnglesYXZ(math.rad(up * 0.3), math.rad(side * 0.4), 0))
		end
	end)
end

-- La mano che tiene la corda. Senza mano (corpo ancora da caricare), il punto sopra la spalla.
function Web.hand(character: Model): CFrame
	local hand = character:FindFirstChild("RightHand")
	if hand and hand:IsA("BasePart") then
		return hand.CFrame
	end
	local arm = character:FindFirstChild("Right Arm")
	if arm and arm:IsA("BasePart") then
		return arm.CFrame * CFrame.new(0, -arm.Size.Y / 2, 0)
	end
	return character:GetPivot() * CFrame.new(1, 2.5, 0)
end

return Web
