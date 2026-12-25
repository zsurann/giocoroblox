--!strict
-- Il contratto delle rivelazioni (Stage) e gli attrezzi comuni per montarle: li usano Reveals e Wonders.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Effects = require(script.Parent.Effects)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local ModelBuilder = require(ReplicatedStorage.Shared.ModelBuilder)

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
export type Step = (number) -> ()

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
export type Prop = {
	parts: { BasePart },
	sizes: { Vector3 },
	rests: { CFrame },
	stage: Stage,
	scale: Vector3?,
	shown: boolean,
}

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

return {
	WHITE = WHITE,
	TURN = TURN,
	FAR = FAR,
	DENSITY = DENSITY,
	hex = hex,
	many = many,
	hash = hash,
	span = span,
	smooth = smooth,
	pulse = pulse,
	back = back,
	elastic = elastic,
	prop = prop,
	lump = lump,
	hide = hide,
	put = put,
	fade = fade,
	swarm = swarm,
	shell = shell,
	burst = burst,
	wave = wave,
	shades = shades,
}
