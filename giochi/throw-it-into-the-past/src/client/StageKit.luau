--!strict
-- Il palco della scoperta (Stage) e gli attrezzi comuni per montarlo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Meshes = require(ReplicatedStorage.Shared.Meshes)
local ModelBuilder = require(ReplicatedStorage.Shared.ModelBuilder)

export type View = { angle: number, distance: number, height: number, look: number, fov: number }
export type Stage = {
	origin: CFrame, -- il centro del palco; +Z guarda la camera
	root: Folder, -- tutto ciò che la scena crea: sparisce alla fine
	key: string,
	color: Color3, -- quello della rarità, o dell'epoca se è comune
	view: View, -- da dove si guarda, prima che il pet sia uscito
	paint: (Color3, Color3) -> (), -- il cielo: in alto e all'orizzonte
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
local function back(progress: number): number
	return TweenService:GetValue(math.clamp(progress, 0, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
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

-- Un pezzo della scoperta (ScenePieces) a grandezza 1: `put` lo muove attorno alla sua origine.
local function piece(stage: Stage, name: string): Prop
	local part = ModelBuilder.scenePiece(name)
	local rest, size = part.CFrame, part.Size
	part.CFrame = stage.origin * FAR
	part.Parent = stage.root
	return { parts = { part }, sizes = { size }, rests = { rest }, stage = stage, shown = false }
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
	back = back,
	prop = prop,
	lump = lump,
	hide = hide,
	put = put,
	fade = fade,
	piece = piece,
	swarm = swarm,
}
