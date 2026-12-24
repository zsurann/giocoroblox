--!strict
-- Le rivelazioni: come riemerge un reperto, diversa per ogni rarità (Config.reveals).
-- Ogni funzione prepara la sua scena e restituisce il passo da eseguire a ogni fotogramma, con i secondi passati.
-- Il colpo di scena è all'istante `open`: da lì il reperto, la camera e la festa li muove Cinematic, uguali per tutte.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local ModelBuilder = require(ReplicatedStorage.Shared.ModelBuilder)
local Overlay = require(script.Parent.Overlay)
local Sound = require(script.Parent.Sound)

export type View = { angle: number, distance: number, height: number, look: number, fov: number }
export type Stage = {
	origin: CFrame, -- il centro del palco; +Z guarda la camera
	root: Folder, -- tutto ciò che la rivelazione crea: sparisce alla fine
	key: string,
	color: Color3, -- quello della rarità, o dell'epoca se è comune
	view: View, -- da dove si guarda, prima del colpo di scena
	paint: (Color3, Color3) -> (), -- fondale e raggi
	plinth: (boolean) -> (),
	place: (CFrame, number) -> (), -- il reperto vero, se si vede prima del tempo
	twin: (number?) -> { put: (CFrame, number, number) -> (), hide: () -> () }, -- la sua copia comune
	cue: (number, () -> ()) -> (), -- fa qualcosa a un istante preciso
}
type Step = (number) -> ()

local WHITE = Color3.new(1, 1, 1)
local TURN = math.pi * 2
local FAR = CFrame.new(0, 900, 0) -- dietro le quinte
-- Sui telefoni meno pezzi: la scena resta piena ma più leggera.
local DENSITY = if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then 0.6 else 1

local function hex(code: string): Color3
	return Color3.fromHex(code)
end
local function many(count: number): number
	return math.floor(count * DENSITY)
end
local function hash(seed: number): number
	return math.sin(seed * 127.1 + 311.7) * 43758.5453 % 1
end
local function span(value: number, from: number, to: number): number
	return math.clamp((value - from) / (to - from), 0, 1)
end
local function smooth(value: number): number
	return value * value * (3 - 2 * value)
end
local function pulse(time: number, at: number, length: number): number
	return if time < at then 0 else math.exp(-3 * (time - at) / length)
end
local function back(progress: number): number
	return TweenService:GetValue(math.clamp(progress, 0, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end
local function elastic(progress: number): number
	return TweenService:GetValue(math.clamp(progress, 0, 1), Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
end

-- Un oggetto di scena: i suoi pezzi, da rimettere in posa a ogni fotogramma.
type Prop =
	{ parts: { BasePart }, sizes: { Vector3 }, rests: { CFrame }, stage: Stage, scale: Vector3?, shown: boolean }

local function prop(stage: Stage, name: string, tint: Color3?, kind: string?): Prop
	local model = ModelBuilder.build(name, CFrame.identity, 1, nil, tint)
	local new: Prop = { parts = {}, sizes = {}, rests = {}, stage = stage, shown = false }
	for index in Meshes.models[name] do
		local part = model:FindFirstChild(`{name}_{index}`) :: BasePart
		if kind then
			ModelBuilder.finish(part, kind, part.Color)
		end
		new.parts[index], new.sizes[index], new.rests[index] = part, part.Size, part.CFrame
		part.CastShadow = false
		part.CFrame = stage.origin * FAR
		part.Parent = stage.root
	end
	model:Destroy()
	return new
end

local function lump(stage: Stage, shape: Enum.PartType, size: Vector3, color: Color3, kind: string): Prop
	local part = Instance.new("Part")
	part.Shape = shape
	part.Size = size
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
	ModelBuilder.finish(part, kind, color)
	part.CFrame = stage.origin * FAR
	part.Parent = stage.root
	return { parts = { part }, sizes = { size }, rests = { CFrame.identity }, stage = stage, shown = false }
end

local function hide(item: Prop)
	if item.shown then
		item.shown = false
		for _, part in item.parts do
			part.CFrame = item.stage.origin * FAR
		end
	end
end

-- `frame` è relativo al palco. Una scala quasi a zero nasconde.
local function put(item: Prop, frame: CFrame, scale: number | Vector3)
	local grown = if type(scale) == "number" then Vector3.one * scale else scale
	if grown.X < 0.02 then
		hide(item)
		return
	end
	local resize = not item.scale or (item.scale - grown).Magnitude > 0.01
	item.shown = true
	for index, part in item.parts do
		local rest = item.rests[index]
		if resize then
			part.Size = item.sizes[index] * grown
		end
		part.CFrame = item.stage.origin * frame * (CFrame.new(rest.Position * grown) * rest.Rotation)
	end
	if resize then
		item.scale = grown
	end
end

local function fade(item: Prop, transparency: number)
	for _, part in item.parts do
		part.Transparency = transparency
	end
end

local function swarm(stage: Stage, count: number, name: string, colors: { Color3 }, kind: string): { Prop }
	local list = {}
	for index = 1, count do
		list[index] = prop(stage, name, colors[index % #colors + 1], kind)
	end
	return list
end

-- Un punto su un uovo attorno al reperto.
local function shell(index: number, width: number, height: number): Vector3
	local y = 1 - 2 * hash(index * 3 + 1)
	local angle, radius = index * 2.4, math.sqrt(1 - y * y) * width
	return Vector3.new(math.cos(angle) * radius, height * (1 + y), math.sin(angle) * radius)
end

-- Pezzi che esplodono da dove sono. `time` parte dal colpo di scena.
local function burst(list: { Prop }, spot: (number) -> Vector3, speed: number, size: number): (number) -> ()
	local starts: { Vector3 } = {}
	for index in list do
		starts[index] = spot(index)
	end
	return function(time: number)
		for index, item in list do
			if time < 0 or time > 1.5 then
				hide(item)
			else
				local start = starts[index]
				local away = (start - Vector3.new(0, 4.2, 0)).Unit
				local reach = speed * (0.5 + hash(index + 40)) * (1 - math.exp(-2.4 * time)) * 1.5
				local position = start + away * reach + Vector3.new(0, 4 * time - 9 * time * time, 0)
				local spin = CFrame.Angles(time * 9 * hash(index), time * 9 * hash(index + 1), index)
				put(
					item,
					CFrame.new(position) * spin,
					size * (0.5 + hash(index + 2)) * math.clamp((1.5 - time) * 3, 0, 1)
				)
			end
		end
	end
end

local function wave(stage: Stage, y: number, upright: boolean, color: Color3, radius: number, seconds: number)
	local lay = if upright then CFrame.Angles(math.pi / 2, 0, 0) else CFrame.identity
	Effects.shockwave(stage.origin * CFrame.new(0, y, 0) * lay, color, radius, seconds)
end

local function shades(color: Color3): { Color3 }
	return { color, color:Lerp(WHITE, 0.45), color:Lerp(Color3.new(), 0.25) }
end

local Reveals: { [string]: (Stage) -> Step } = {}

-- Doppione: un lampo di schegge.
function Reveals.copy(stage)
	local open = Config.reveals.copy.open
	local dark = stage.color:Lerp(hex("12082E"), 0.7)
	stage.paint(dark, dark:Lerp(stage.color, 0.3))
	local list = swarm(stage, many(18), "shard", shades(stage.color), "Neon")
	local tick = burst(list, function(index)
		return shell(index, 3, 4)
	end, 7, 0.55)
	stage.cue(open, function()
		wave(stage, 0.3, false, stage.color, 24, 0.5)
	end)
	return function(time)
		if time < open then
			local gather = 1 - time / open
			for index, item in list do
				put(
					item,
					CFrame.new(shell(index, 3 + 9 * gather, 4 + 4 * gather)) * CFrame.Angles(index, time * 14, 0),
					0.6
				)
			end
		else
			tick(time - open)
		end
		stage.view = { angle = 0, distance = 21, height = 6, look = 4.2, fov = 46 }
	end
end

-- Bozzolo di sabbia: la tempesta si chiude in un uovo, che si crepa e scoppia.
function Reveals.sand(stage)
	local open = Config.reveals.sand.open
	stage.paint(hex("8A4A26"), hex("B8703A"))
	local colors = { hex("F2C879"), hex("D99A4A"), hex("FFE3A8"), hex("B87333") }
	local grains = swarm(stage, many(84), "chunk", colors, "Paint")
	local bits = burst(swarm(stage, many(56), "chunk", colors, "Paint"), function(index)
		return shell(index, 4, 5)
	end, 9, 0.8)
	local egg, cracks = prop(stage, "egg"), prop(stage, "egg_cracks")
	Sound.play("zoom", 0.55, 0.8)
	Sound.play("riser", 2.2 / open, 0.7)
	for crack = 1, 3 do
		stage.cue(open - 0.52 + crack * 0.13, function()
			Sound.play("crack", 0.9 + crack * 0.15, 0.7)
			Sound.buzz("tap")
			Effects.shake = math.max(Effects.shake, 0.3 + crack * 0.12)
		end)
	end
	stage.cue(open, function()
		wave(stage, 0.3, false, hex("FFE3A8"), 30, 0.7)
		wave(stage, 5, true, hex("FFE3A8"), 34, 0.7)
		Effects.puff(stage.origin.Position + Vector3.new(0, 1, 5))
	end)
	return function(time)
		for index, grain in grains do
			if time > open then
				hide(grain)
			else
				local goal = shell(index, 4.1, 5)
				local come = smooth(span(time, hash(index) * 0.45, 0.7 + hash(index) * 0.5))
				local angle = time * 6 * (1.4 - come) + index
				local radius = 13 * (1 - come)
				local position = Vector3.new(
					goal.X * come + math.cos(angle) * radius,
					goal.Y * come + (1 - come) * (hash(index + 4) * 12 - 1),
					goal.Z * come + math.sin(angle) * radius
				)
				put(grain, CFrame.new(position) * CFrame.Angles(angle, index, 0), 0.25 + 0.4 * hash(index + 2))
			end
		end
		bits(time - open)
		if time > open - 0.75 and time < open then
			local grow = 0.55 + 0.45 * smooth(span(time, open - 0.75, open - 0.45))
			grow += 0.018 * math.sin(time * 70) * span(time, open - 0.45, open)
			put(egg, CFrame.identity, grow)
			local swell = 0.9 + 0.12 * span(time, open - 0.42, open - 0.05) -- escono dal guscio un po' alla volta
			put(cracks, CFrame.new(0, 5 * (1 - swell), 0), swell)
		else
			hide(egg)
			hide(cracks)
		end
		stage.view = {
			angle = 0.5 - time * 0.2,
			distance = 27 - 7 * smooth(span(time, 0.3, open)),
			height = 6.5,
			look = 4.4,
			fov = 42,
		}
	end
end

-- Goccia d'ambra: il miele cola, intrappola il reperto e si indurisce fino a scoppiare in schegge.
function Reveals.honey(stage)
	local open = Config.reveals.honey.open
	stage.paint(hex("6A1F08"), hex("A8480F"))
	local twin = stage.twin()
	local drop, thread = prop(stage, "drop"), prop(stage, "thread")
	fade(drop, 0.42)
	fade(thread, 0.25)
	local bubbles: { Prop } = {}
	for index = 1, 12 do
		bubbles[index] = lump(stage, Enum.PartType.Ball, Vector3.one, hex("FFF0B8"), "Neon")
	end
	local colors = { hex("FF9A1E"), hex("FFB83D"), hex("FFD98A") }
	local bits = burst(swarm(stage, many(60), "shard", colors, "Gem"), function(index)
		return shell(index, 4.6, 5.2)
	end, 11, 1)
	Sound.play("riser", 2.2 / open, 0.6)
	stage.cue(0.85, function()
		Sound.play("slam", 0.55, 1.1)
		Sound.buzz("hit")
		Effects.shake = 0.7
		wave(stage, 0.3, false, hex("FFC45A"), 20, 0.6)
	end)
	stage.cue(open - 0.4, function()
		Sound.play("sparkle", 0.8)
	end)
	stage.cue(open, function()
		wave(stage, 0.3, false, hex("FFC45A"), 34, 0.8)
		wave(stage, 5, true, hex("FFF0B8"), 40, 0.8)
		Effects.stars(stage.origin.Position + Vector3.new(0, 5, 4), hex("FFB040"), 3)
	end)
	return function(time)
		bits(time - open)
		if time >= open then
			hide(drop)
			hide(thread)
			for _, bubble in bubbles do
				hide(bubble)
			end
			twin.hide()
		else
			local fall = span(time, 0.12, 0.85) ^ 2.4
			local land = time - 0.85
			local wobble = if land > 0 then 0.24 * math.sin(land * 14) * math.exp(-land * 3.2) else 0
			local thin = if land > 0 then 1 + wobble else 0.62 + 0.24 * fall
			local tall = if land > 0 then 1 - wobble else 1.35 - 0.2 * fall
			local swell = 0.05 * span(time, open - 0.5, open) * math.sin(time * 55)
			local y = 5.4 + (1 - fall) * 20
			put(drop, CFrame.new(0, y, 0), Vector3.new(thin + swell, tall + swell, thin + swell))
			fade(drop, 0.42 - 0.3 * span(time, open - 0.7, open))
			local cut = 1 - span(time, 0.9, 1.3)
			put(thread, CFrame.new(0, y + 4.8 + (1 - cut) * 8, 0), Vector3.new(cut, 1, cut))
			local turn = math.max(land, 0) * 0.7
			twin.put(
				CFrame.new(0, if land > 0 then 0.8 + math.sin(land * 2) * 0.2 else 0, 0) * CFrame.Angles(0, turn, 0),
				0.82,
				math.min(time, 0.85)
			)
			for index, bubble in bubbles do
				if land > 0.15 then
					local rise = (land * 0.45 + hash(index)) % 1
					local around = shell(index * 7, 3.4, 4.6)
					put(
						bubble,
						CFrame.new(around.X, 1.4 + rise * 7.4, around.Z),
						(0.2 + 0.35 * hash(index + 3)) * math.sin(rise * math.pi)
					)
				end
			end
		end
		stage.view = {
			angle = -0.35 + time * 0.16,
			distance = 27 - 6 * smooth(span(time, 0.85, open)),
			height = 5 + 3 * (1 - span(time, 0.12, 0.85)),
			look = 4.6 + 3 * (1 - span(time, 0.12, 0.85)),
			fov = 42,
		}
	end
end

-- Geode: i cristalli crescono fino a chiudersi, il cuore batte tre volte, poi il guscio va in pezzi al rallentatore.
function Reveals.geode(stage)
	local open = Config.reveals.geode.open
	stage.paint(hex("0C1F52"), hex("1B4F96"))
	local count = many(60)
	local list: { { item: Prop, base: Vector3, aim: CFrame, y: number, wide: number, tall: number } } = {}
	for index = 1, count do
		local y = 1 - (index - 0.5) / count
		local angle, radius = index * 2.39996, math.sqrt(1 - y * y)
		local base = Vector3.new(math.cos(angle) * radius * 4.3, 0.1 + y * 7.6, math.sin(angle) * radius * 4.3)
		local aim =
			CFrame.lookAt(Vector3.zero, Vector3.new(math.cos(angle) * radius, y * 0.9 + 0.5, math.sin(angle) * radius))
		list[index] = {
			item = prop(stage, if index % 3 == 0 then "crystal_deep" else "crystal"),
			base = base,
			aim = aim * CFrame.Angles(-math.pi / 2, 0, 0),
			y = y,
			wide = 0.62 + hash(index) * 0.36,
			tall = 0.7 + hash(index + 3) ^ 2 * 0.8,
		}
	end
	local heart = lump(stage, Enum.PartType.Ball, Vector3.one * 6, hex("BFF6FF"), "Neon")
	Sound.play("riser", 2.2 / open, 0.6)
	for step = 1, 5 do
		stage.cue(0.1 + step * 0.2, function()
			Sound.play("crack", 1.3 + step * 0.14, 0.4)
			Effects.shake = math.max(Effects.shake, 0.25)
		end)
	end
	local beats = { open - 1.05, open - 0.7, open - 0.38 }
	for index, at in beats do
		stage.cue(at, function()
			Sound.play("heart", 0.9 + index * 0.08)
			Sound.buzz("hit")
			Overlay.flash(hex("9DEFFF"), 0.25, 0.12 + index * 0.08)
			Effects.shake = 0.35 + index * 0.18
		end)
	end
	stage.cue(open, function()
		Sound.play("shatter")
		for index, tilt in { 0, 0.4, -0.5 } do
			task.delay(index * 0.09, function()
				Effects.shockwave(
					stage.origin * CFrame.new(0, 5, 0) * CFrame.Angles(math.pi / 2 + tilt, tilt, 0),
					hex("C8FBFF"),
					42,
					1
				)
			end)
		end
		wave(stage, 0.3, false, hex("7FDCFF"), 36, 0.8)
	end)
	return function(time)
		local throb = 0
		for _, at in beats do
			throb += pulse(time, at, 0.4)
		end
		local after = time - open
		local slow = if after < 0.7 then after * 0.35 else 0.245 + (after - 0.7) * 1.5 -- il tempo rallenta, poi riparte
		for index, crystal in list do
			local grown = back(span(time, 0.08 + (1 - crystal.y) * 0.75, 0.4 + (1 - crystal.y) * 0.75))
				* (1 + throb * 0.07)
			local position, spin = crystal.base, CFrame.identity
			if after > 0 then
				local away = (crystal.base - Vector3.new(0, 3.4, 0)).Unit
				position += away * slow * (13 + 13 * hash(index)) - Vector3.new(0, slow * slow * 7, 0)
				spin = CFrame.Angles(slow * 5 * (hash(index + 2) - 0.5), 0, slow * 5 * hash(index))
				grown *= math.clamp((1.7 - after) * 2, 0, 1)
			end
			put(
				crystal.item,
				CFrame.new(position) * crystal.aim * spin,
				Vector3.new(crystal.wide, crystal.tall, crystal.wide) * grown
			)
		end
		if time > open - 1.05 and after < 0 then
			put(heart, CFrame.new(0, 4.2, 0), 0.5 + throb * 0.35 + span(time, open - 0.3, open) * 0.9)
		else
			hide(heart)
		end
		stage.view = {
			angle = 0.55 - time * 0.2,
			distance = 25 - 4 * smooth(span(time, 0.9, open)) + throb * 0.5,
			height = 6.2,
			look = 4.2,
			fov = 42,
		}
	end
end

-- Caleidoscopio: cinque corone di losanghe colorate si specchiano e si aprono come un fiore.
function Reveals.kaleido(stage)
	local open = Config.reveals.kaleido.open
	stage.paint(hex("0B1444"), hex("2C2788"))
	stage.plinth(false)
	local palette = { hex("36DCFF"), hex("FF5AB4"), hex("FFD24A"), hex("6A6BFF"), hex("4AF0B0") }
	local sides = if DENSITY < 1 then 10 else 12
	local kites: { { item: Prop, ring: number, index: number } } = {}
	for ring = 0, 4 do
		for index = 1, sides do
			local color = palette[(ring + index % 2 * 2) % 5 + 1]
			table.insert(kites, { item = prop(stage, "kite", color, nil), ring = ring, index = index })
		end
	end
	Sound.play("riser", 2.2 / open, 0.6)
	for ring = 0, 4 do
		stage.cue(ring * 0.1, function()
			Sound.play("era", 1 + ring * 0.2, 0.7)
		end)
		stage.cue(0.75 + ring * 0.09, function()
			Sound.play("era", 1.4 + ring * 0.15, 0.5)
		end)
		stage.cue(1.5 + ring * 0.08, function()
			Sound.play("era", 2.2 - ring * 0.15, 0.5)
		end)
	end
	stage.cue(open, function()
		stage.plinth(true)
		Sound.play("sparkle", 1.1)
		for index, color in palette do
			task.delay((index - 1) * 0.07, wave, stage, 5, true, color, 28 + index * 5, 0.8)
		end
		Effects.confetti(stage.origin.Position + Vector3.new(0, 5, 4), 0.7)
	end)
	return function(time)
		local after = time - open
		local iris = CFrame.new(0, 4.4, 5)
			* CFrame.Angles(0, 0, smooth(span(time, 0, open)) * math.pi * 1.5 + math.max(after, 0) * 1.4)
		for _, kite in kites do
			local ring = kite.ring
			local shown = back(span(time, ring * 0.1, 0.45 + ring * 0.1))
			local breath = 1 - 0.16 * (math.sin(time * 5.5 - ring * 0.9) * 0.5 + 0.5) * span(time, 0.6, 1)
			local out = smooth(span(after, (4 - ring) * 0.04, 0.6 + (4 - ring) * 0.04))
			local flip = math.pi
				* (
					smooth(span(time, 0.75 + ring * 0.09, 1.25 + ring * 0.09))
					+ smooth(span(time, 1.5 + (4 - ring) * 0.08, 2 + (4 - ring) * 0.08))
				)
			local turn = kite.index / sides * TURN + ring % 2 * math.pi / sides
			local frame = iris
				* CFrame.Angles(0, 0, turn)
				* CFrame.new(0, 0.2 + ring * 1.75 + out * 16, ring * -0.12 + kite.index % 2 * 0.08)
				* CFrame.Angles(out * 1.6 * (if kite.index % 2 == 0 then 1 else -1), flip, 0)
			put(kite.item, frame, if out < 1 then Vector3.new(0.62 + ring * 0.52, 0.86, 1) * shown * breath else 0)
		end
		stage.view = {
			angle = math.sin(time * 0.8) * 0.1,
			distance = 25 - 2 * smooth(span(time, 0, open)),
			height = 4.8,
			look = 4.3,
			fov = 42,
		}
	end
end

-- Buco nero e supernova: divora le stelle, si piega in un punto, buio... e la luce.
function Reveals.hole(stage)
	local open = Config.reveals.hole.open
	stage.paint(hex("030208"), hex("0A0618"))
	stage.plinth(false)
	local at = Vector3.new(0, 4.4, 0)
	local ball = lump(stage, Enum.PartType.Ball, Vector3.one * 4.6, Color3.new(), "Paint")
	local halo = lump(stage, Enum.PartType.Ball, Vector3.one * 5, hex("FFF0D0"), "Neon")
	local disc = prop(stage, "accretion")
	local colors = { WHITE, hex("C79BFF"), hex("7FD8FF"), hex("FFB8E6") }
	local stars = swarm(stage, many(96), "spark", colors, "Neon")
	local nova = burst(
		swarm(stage, many(72), "spark", { hex("FF6AD5"), hex("9A6BFF"), hex("57D9FF"), hex("FFF0C8") }, "Neon"),
		function(index)
			return at + (shell(index, 1, 1) - Vector3.new(0, 1, 0)) * 0.8 + Vector3.new(0, 0, 0.01)
		end,
		20,
		0.6
	)
	local point = lump(stage, Enum.PartType.Ball, Vector3.one * 0.5, WHITE, "Neon")
	Sound.play("tunnel", 0.6)
	Sound.play("riser", 2.2 / (open - 0.7), 0.9)
	stage.cue(open - 0.7, function()
		Sound.play("zoom", 0.5)
		Sound.buzz("hit")
	end)
	stage.cue(open, function()
		stage.plinth(true)
		Sound.play("boom", 0.6, 1.4)
		Effects.shake = 3
		local tints = { WHITE, hex("FF8AE0"), hex("8FE3FF"), hex("C79BFF") }
		for index, tint in tints do
			task.delay((index - 1) * 0.1, function()
				local tilt = CFrame.Angles(math.pi / 2 + index * 0.6 - 1.2, index * 0.5, 0)
				Effects.shockwave(stage.origin * CFrame.new(at) * tilt, tint, 56, 1.1)
			end)
		end
	end)
	return function(time)
		nova(time - open)
		local grow = back(span(time, 0.25, 0.9)) * (1 - smooth(span(time, open - 0.7, open - 0.3)))
		if time < open - 0.28 and time > 0.25 then
			Effects.shake = math.max(Effects.shake, 0.45 * span(time, 0.9, open - 0.7))
			put(ball, CFrame.new(at), grow)
			local away = CFrame.Angles(0, stage.view.angle, 0).LookVector -- dietro alla palla: ne spunta solo il bordo
			put(halo, CFrame.new(at + away * 1.1), grow)
			put(
				disc,
				CFrame.new(at) * CFrame.Angles(0.34, 0, 0.16) * CFrame.Angles(0, time * (2 + time * 1.3), 0),
				grow
			)
		else
			hide(ball)
			hide(halo)
			hide(disc)
		end
		for index, star in stars do
			if time > open - 0.3 then
				hide(star)
			else
				local late = hash(index + 5) * 0.9
				local come = span(time, late, 1.3 + late * 1.35)
				local radius = (6 + hash(index) * 18) * (1 - come ^ 2.2)
				local angle = index * 2.4 + come * come * 7 * (1 + hash(index))
				local y = (hash(index + 9) - 0.5) * 18 * (1 - come ^ 1.6)
				local frame = CFrame.new(at + Vector3.new(math.cos(angle) * radius, y, math.sin(angle) * radius - 2))
				put(
					star,
					frame * CFrame.Angles(0, -angle, 0),
					if come < 1 then Vector3.new(0.16, 0.16, 0.16 + come * 1.3) else 0
				)
			end
		end
		if time > open - 0.3 and time < open then
			put(point, CFrame.new(at), 0.7 + 7 * span(time, open - 0.1, open) ^ 2)
		else
			hide(point)
		end
		stage.view = {
			angle = 0.3 + time * 0.08,
			distance = 29 - 8 * smooth(span(time, 0.6, open - 0.4)),
			height = 7.5,
			look = 4.4,
			fov = 44,
		}
	end
end

-- Costellazione: una cometa disegna il reperto nel cielo, stella per stella, e il disegno prende vita.
function Reveals.constellation(stage)
	local open = Config.reveals.constellation.open
	stage.paint(hex("05041A"), hex("120C3E"))
	stage.plinth(false)
	local data = Meshes.stars[stage.key]
	local points: { Vector3 } = {}
	for index = 1, #data, 3 do
		table.insert(points, Vector3.new(data[index], data[index + 1], data[index + 2]))
	end
	local first, last = 0.25, open - 0.45
	local colors = { WHITE, hex("FFD8F4"), hex("AEE8FF") }
	local stars = swarm(stage, #points, "spark", colors, "Neon")
	local lines: { { item: Prop, from: Vector3, to: Vector3, at: number } } = {}
	local function born(index: number): number
		return first + (index - 1) / #points * (last - first)
	end
	for index = 2, #points do -- ogni stella si lega alle due più vicine tra quelle già accese
		local near: { number } = {}
		for before = 1, index - 1 do
			table.insert(near, before)
		end
		table.sort(near, function(a, b)
			return (points[a] - points[index]).Magnitude < (points[b] - points[index]).Magnitude
		end)
		for link = 1, math.min(2, #near) do
			local item = lump(stage, Enum.PartType.Block, Vector3.new(0.07, 0.07, 1), hex("9FDCFF"), "Neon")
			table.insert(lines, { item = item, from = points[near[link]], to = points[index], at = born(index) })
		end
	end
	local sky = swarm(stage, many(44), "spark", { WHITE, hex("C7A6FF"), hex("8FDCFF") }, "Neon")
	for index, star in sky do
		local angle = index * 2.4
		put(
			star,
			CFrame.new(math.cos(angle) * (13 + hash(index) * 22), hash(index + 3) * 30 - 8, -14 - hash(index + 6) * 18),
			0.14 + 0.2 * hash(index + 1)
		)
	end
	local comet = lump(stage, Enum.PartType.Ball, Vector3.one * 0.7, WHITE, "Neon")
	Effects.dust(comet.parts[1], hex("9FDCFF"), 120)
	Sound.play("riser", 2.2 / open, 0.5)
	for note = 1, 10 do
		stage.cue(first + note / 10 * (last - first), function()
			Sound.play("era", 1 + note * 0.12, 0.6)
		end)
	end
	stage.cue(last, function()
		Sound.play("sparkle", 0.9)
	end)
	stage.cue(open, function()
		stage.plinth(true)
		for index, tint in { hex("9FDCFF"), WHITE, hex("FF9AE0") } do
			task.delay((index - 1) * 0.1, wave, stage, if index == 1 then 0.3 else 5, index > 1, tint, 40, 1)
		end
	end)
	return function(time)
		local after = time - open
		for index, star in stars do
			local at = born(index)
			local twinkle = (1 + 0.25 * math.sin(time * 7 + index)) * (1 + 3 * math.exp(-(time - at) * 7))
			put(
				star,
				CFrame.new(points[index]) * CFrame.Angles(0, time * 2 + index, 0),
				if time > at and after < 0.25 then 0.2 * twinkle else 0
			)
		end
		for _, line in lines do
			local drawn = span(time, line.at, line.at + 0.18)
			local tip = line.from:Lerp(line.to, drawn)
			if drawn > 0.05 and after < 0.5 and (tip - line.from).Magnitude > 0.05 then
				put(
					line.item,
					CFrame.lookAt((line.from + tip) / 2, tip),
					Vector3.new(1, 1, (tip - line.from).Magnitude)
				)
				fade(line.item, math.max(0.3 - 0.3 * pulse(time, last, 0.5), after * 2))
			else
				hide(line.item)
			end
		end
		if after < 0 then
			local climb = span(time, first, last)
			local angle = climb * math.pi * 7
			put(
				comet,
				CFrame.new(math.cos(angle) * (5 - climb * 1.4), climb * 9, math.sin(angle) * (5 - climb * 1.4)),
				1
			)
		else
			hide(comet)
		end
		stage.view = {
			angle = 0.62 - time * 0.2,
			distance = 23,
			height = 5.6,
			look = 4.4,
			fov = 42,
		}
	end
end

-- Lo schermo va in frantumi: sembra un reperto qualunque, ma il tempo si ferma e la realtà si rompe.
function Reveals.shatter(stage)
	local open = Config.reveals.shatter.open
	stage.paint(hex("565A6E"), hex("7C8094"))
	local twin = stage.twin()
	local pane = prop(stage, "pane", hex("B9BCCB"), "Paint")
	for index, part in pane.parts do
		part.Color = hex("8D91A6"):Lerp(hex("DDE0EC"), hash(index))
		part.Reflectance = 0.25
	end
	local cracks = { prop(stage, "cracks_1"), prop(stage, "cracks_2"), prop(stage, "cracks_3") }
	local breaks = { open - 0.95, open - 0.6, open - 0.28 }
	local void = swarm(stage, many(40), "spark", { WHITE, hex("FF7AC0"), hex("7AF0FF"), hex("FFE45A") }, "Neon")
	stage.cue(0.15, function()
		Sound.play("copy")
		wave(stage, 0.3, false, WHITE, 22, 0.5)
	end)
	stage.cue(open - 1.3, function() -- il tempo si ferma
		Sound.play("swing", 0.4)
		Overlay.flash(WHITE, 0.2, 0.25)
	end)
	for index, at in breaks do
		stage.cue(at, function()
			Sound.play("crack", 1.1 - index * 0.15, 0.7 + index * 0.2)
			Sound.buzz("hit")
			Overlay.flash(WHITE, 0.15, 0.15 + index * 0.08)
		end)
	end
	stage.cue(open, function()
		Sound.play("shatter", 0.8, 1.2)
		Effects.shake = 2.4
		for index, tint in { WHITE, hex("FF8AC8"), hex("8FF5FF") } do
			task.delay((index - 1) * 0.12, wave, stage, 5, true, tint, 46, 1)
		end
	end)
	return function(time)
		local after = time - open
		if after < 0 then
			local alive = math.min(time, open - 1.3)
			twin.put(CFrame.Angles(0, alive * 0.8 - 0.5, 0), math.max(elastic(span(time, 0.15, 0.95)), 0.01), alive)
		else
			twin.hide()
		end
		-- Le schegge stanno davanti alla camera, grandi quanto lo schermo.
		local camera = workspace.CurrentCamera
		if camera then
			local half = 3 * math.tan(math.rad(camera.FieldOfView) / 2)
			local screen = camera.ViewportSize
			local wide = half * math.max(screen.X / math.max(screen.Y, 1) / 1.55, 1)
			local lens = stage.origin:ToObjectSpace(camera.CFrame) * CFrame.new(0, 0, -3)
			for index, crack in cracks do
				if time > breaks[index] and after < 0 then
					put(crack, lens, Vector3.new(wide, half, half))
				else
					hide(crack)
				end
			end
			for index, part in pane.parts do
				if after < 0 or after > 1.1 then
					part.CFrame = stage.origin * FAR
				else
					local rest = pane.rests[index].Position
					local gone = math.max(after - rest.Magnitude * 0.05, 0)
					part.Size = pane.sizes[index] * Vector3.new(wide, half, 1)
					part.CFrame = stage.origin
						* lens
						* CFrame.new(
							rest.X * wide * (1 + gone * 3.4),
							rest.Y * half * (1 + gone * 3) - gone * gone * 5,
							gone * gone * 5 * (0.3 + hash(index)) - gone * 4 * hash(index + 9)
						)
						* CFrame.Angles(
							gone * 5 * (hash(index + 1) - 0.5),
							gone * 5 * (hash(index + 2) - 0.5),
							gone * 3 * (hash(index + 3) - 0.5)
						)
						* pane.rests[index].Rotation
				end
			end
		end
		for index, star in void do -- dietro, un vento di luci che corre verso chi guarda
			if after > 0 then
				local rush = (after * 0.7 + hash(index)) % 1
				local angle, radius = index * 2.4, 5 + hash(index + 2) * 16
				put(
					star,
					CFrame.new(math.cos(angle) * radius, 5 + math.sin(angle) * radius, -32 + rush * 46),
					Vector3.new(0.16, 0.16, 1.6)
				)
			end
		end
		stage.view = { angle = 0.18, distance = 22, height = 6, look = 4.3, fov = 42 }
	end
end

-- Mezzanotte: le lancette corrono, ogni ora accende una reliquia, e al dodicesimo rintocco si fondono tutte.
function Reveals.midnight(stage)
	local open = Config.reveals.midnight.open
	stage.paint(hex("120424"), hex("3A1058"))
	stage.plinth(false)
	local dial, long, short = prop(stage, "dial"), prop(stage, "hand_long"), prop(stage, "hand_short")
	local names = { "star", "spark", "crystal", "chunk" }
	local tints = { hex("FFC629"), hex("FF9A1E"), hex("5FE8FF"), hex("C77DFF"), hex("FF3D81"), hex("7CFF6B") }
	local relics: { Prop } = {}
	for hour = 1, 12 do
		relics[hour] = prop(stage, names[hour % 4 + 1], tints[hour % 6 + 1], if hour % 4 == 2 then nil else "Neon")
	end
	local start, stop = 0.45, open - 0.55
	local function strikes(hour: number): number
		return start + (stop - start) * (hour / 12) ^ (1 / 2.1)
	end
	for hour = 1, 12 do
		stage.cue(strikes(hour), function()
			Sound.play(
				if hour == 12 then "bell" else "tick",
				if hour == 12 then 0.8 else 0.9 + hour * 0.05,
				0.6 + hour * 0.04
			)
			Sound.buzz("tap")
			Effects.shake = math.max(Effects.shake, hour * 0.05)
		end)
	end
	local nova = burst(
		swarm(stage, many(64), "star", { hex("FF7AC0"), WHITE, hex("FFE45A"), hex("7AF0FF") }, "Neon"),
		function(index)
			return shell(index, 1.6, 4.2)
		end,
		17,
		0.42
	)
	Sound.play("riser", 2.2 / open, 0.6)
	stage.cue(open, function()
		stage.plinth(true)
		Sound.play("bell", 1.2)
		Effects.shake = 2.4
		for index, tint in { WHITE, hex("FF8AC8"), hex("FFE45A") } do
			task.delay((index - 1) * 0.12, wave, stage, 5, true, tint, 46, 1)
		end
	end)
	return function(time)
		local after = time - open
		nova(after)
		local turn = span(time, start, stop) ^ 2.1 * TURN
		local away = smooth(span(after, 0, 0.5))
		local face = CFrame.new(0, 5, -10.5 - away * 6) * CFrame.Angles(0, 0, -0.15 * math.max(after, 0))
		local beat = 0
		for hour = 1, 12 do
			beat += pulse(time, strikes(hour), 0.12)
		end
		put(dial, face, back(span(time, 0, 0.45)) * (1 + 0.012 * beat + 0.12 * away))
		if after < 0 then
			put(short, face * CFrame.new(0, 0, 0.5) * CFrame.Angles(0, 0, -turn), back(span(time, 0.15, 0.55)))
			put(long, face * CFrame.new(0, 0, 0.8) * CFrame.Angles(0, 0, -turn * 12), back(span(time, 0.2, 0.6)))
		else
			hide(short)
			hide(long)
		end
		local come = smooth(span(time, stop + 0.02, open)) ^ 1.6
		for hour, relic in relics do
			local at = strikes(hour)
			if time < at or after >= 0 then
				hide(relic)
			else
				local angle = math.pi / 2 - hour / 12 * TURN + come * 2.6
				local radius = 7.85 * (1 - come)
				local position = Vector3.new(math.cos(angle) * radius, 5 + math.sin(angle) * radius, -9.6 + come * 9.6)
				local size = (if hour % 4 == 2 then 0.26 else 0.62)
					* (1 + 1.2 * math.exp(-(time - at) * 8))
					* (1 - come * 0.4)
				put(relic, CFrame.new(position) * CFrame.Angles(0, time * 3 + hour, 0), size)
			end
		end
		stage.view = {
			angle = math.sin(time * 0.7) * 0.14,
			distance = 25 - 4 * smooth(span(time, 0.3, open)),
			height = 6,
			look = 4.8,
			fov = 46,
		}
	end
end

-- La caduta del gigante: un'ombra cresce sulla cittadina, poi il colosso si schianta e le case saltano.
function Reveals.giant(stage)
	local open = Config.reveals.giant.open
	stage.paint(hex("7A2348"), hex("C25A5A"))
	stage.plinth(false)
	local town = prop(stage, "town")
	put(town, CFrame.identity, 1)
	local roofs = { hex("2F9BD0"), hex("E2355A"), hex("F2A51E"), hex("5B48D6") }
	local homes: { { item: Prop, spot: CFrame, radius: number } } = {}
	for index = 1, many(38) do
		local angle, radius = index * 2.4, 11 + hash(index) * 15
		local name = if index % 3 == 0 then "pine" elseif index % 5 == 0 then "tower" else "house"
		table.insert(homes, {
			item = prop(stage, name, roofs[index % 4 + 1]),
			spot = CFrame.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
				* CFrame.Angles(0, hash(index + 7) * 3, 0),
			radius = radius,
		})
	end
	local shade = lump(stage, Enum.PartType.Cylinder, Vector3.new(0.06, 2, 2), hex("1A0410"), "Paint")
	local cracks = prop(stage, "fissures")
	Sound.play("riser", 2.2 / open, 0.8)
	Sound.play("zoom", 0.5)
	stage.cue(open, function()
		Sound.play("slam", 0.6, 1.8)
		Sound.play("rubble")
		Effects.shake = 4
		for index = 1, 3 do
			task.delay((index - 1) * 0.12, wave, stage, 0.4 + index * 0.1, false, hex("FFF0D0"), 34 + index * 6, 0.9)
		end
		for index = 1, 6 do
			Effects.puff((stage.origin * CFrame.Angles(0, index / 6 * TURN, 0) * CFrame.new(0, 1, 7)).Position)
		end
		Effects.stars(stage.origin.Position + Vector3.new(0, 7, 6), hex("FFC629"), 4)
	end)
	return function(time)
		local after = time - open
		if after < 0 then
			local fall = span(time, 0.85, open) ^ 2.2
			if time > 0.85 then
				stage.place(CFrame.new(0, 70 * (1 - fall), 0), 1.45)
			end
			local dark = span(time, 0.15, open)
			put(
				shade,
				CFrame.new(0, 0.12, 0) * CFrame.Angles(0, 0, math.pi / 2),
				Vector3.new(1, 1.5 + 6 * dark, 1.5 + 6 * dark)
			)
			fade(shade, 0.8 - 0.4 * dark)
			Effects.shake = math.max(Effects.shake, dark * 0.35)
		else
			hide(shade)
			put(cracks, CFrame.identity, Vector3.new(1, 1, 1) * math.max(1 - math.exp(-after * 12), 0.03))
		end
		for index, home in homes do
			local late = after - (home.radius - 7) * 0.016
			local up = if late > 0 then math.max(late * (19 - home.radius * 0.35) - 26 * late * late, 0) else 0
			local fear = if after < 0 then math.abs(math.sin(time * 34 + index)) * 0.14 * span(time, 0.3, open) else 0
			local tilt = CFrame.Angles(up * 0.12 * (hash(index + 2) - 0.5), 0, up * 0.12 * (hash(index) - 0.5))
			put(home.item, home.spot * CFrame.new(0, up + fear, 0) * tilt, 1)
		end
		local near = 1 - span(time, 0.85, open)
		stage.view = {
			angle = 0.42,
			distance = 27 - 3 * near,
			height = 2.6 + 2 * near,
			look = 3.4 + 4 * span(time, 0.6, 1),
			fov = 52,
		}
	end
end

return Reveals
