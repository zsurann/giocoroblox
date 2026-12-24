--!strict
-- Costruisce la mappa: lo squarcio al centro e un museo per giocatore tutto intorno.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Rules = require(ReplicatedStorage.Shared.Rules)
local build = require(ReplicatedStorage.Shared.ModelBuilder)

export type Plot = {
	model: Model,
	origin: CFrame, -- centro del museo a terra, -Z verso lo squarcio
	spawn: SpawnLocation,
	names: { TextLabel }, -- l'insegna ha due facce
	incomes: { TextLabel },
	artifacts: Model,
	owner: Player?,
}

local PITCH = 14 -- distanza tra due posti del museo
local WIDTH = PITCH * #Config.objects
local DEPTH = PITCH * #Config.eras
local DECK = 26 -- la pedana di lancio
local INNER_RADIUS = 86 -- dal centro della mappa al bordo del museo
local RIFT_HEIGHT = 72
local ISLANDS = INNER_RADIUS + DEPTH + DECK + 116 -- dietro le pedane, qualunque sia il numero di epoche
local GOLD, NIGHT, CREAM = "FFC629", "3B2A78", "FFF3D6"

-- All'orizzonte ogni epoca ha il suo monumento: i reperti stessi, giganteschi. { reperto, scala, x, z }
local MONUMENTS: { [string]: { { any } } } = {
	grandpa = { { "phone_grandpa", 13, 6, 0 }, { "seed_grandpa", 9, -46, 14 }, { "pizza_grandpa", 7, 48, 16 } },
	pirate = { { "bone_pirate", 13, 0, 0 }, { "seed_pirate", 10, -44, 10 }, { "coin_pirate", 8, 44, 16 } },
	castle = { { "seed_castle", 13, -20, -6 }, { "duck_castle", 11, 36, 10 }, { "coin_castle", 6, -54, 26 } },
	pharaoh = { { "coin_pharaoh", 15, 10, -10 }, { "seed_pharaoh", 9, -46, 16 }, { "duck_pharaoh", 7, 50, 30 } },
	ice = { { "seed_ice", 14, -28, -8 }, { "bone_ice", 11, 26, 8 }, { "seed_ice", 8, 60, -10 } },
	dino = { { "coin_dino", 14, -18, -12 }, { "bone_dino", 12, 34, 10 }, { "seed_dino", 7, -56, 24 } },
	lava = { { "duck_lava", 13, 4, -4 }, { "seed_lava", 9, -52, 14 }, { "bone_lava", 9, 52, 18 } },
	space = { { "coin_space", 13, -18, -12 }, { "duck_space", 11, 36, 10 }, { "seed_space", 8, -56, 26 } },
}

local World = {}

local function part(parent: Instance, name: string, size: Vector3, frame: CFrame, color: string | Color3): Part
	local block = Instance.new("Part")
	block.Name = name
	block.Size = size
	block.CFrame = frame
	block.Color = if type(color) == "string" then Color3.fromHex(color) else color
	block.Material = Enum.Material.SmoothPlastic
	block.TopSurface = Enum.SurfaceType.Smooth
	block.Anchored = true
	block.Parent = parent
	return block
end

-- Un disco appoggiato: `frame` è il centro della sua altezza.
local function disc(
	parent: Instance,
	name: string,
	radius: number,
	height: number,
	frame: CFrame,
	color: string | Color3
): Part
	local size = Vector3.new(height, radius * 2, radius * 2)
	local block = part(parent, name, size, frame * CFrame.Angles(0, 0, math.pi / 2), color)
	block.Shape = Enum.PartType.Cylinder
	return block
end

local function ball(parent: Instance, name: string, size: number, frame: CFrame, color: string): Part
	local block = part(parent, name, Vector3.one * size, frame, color)
	block.Shape = Enum.PartType.Ball
	return block
end

-- Solo per bellezza: niente ombre né collisioni, così pesa poco sul telefono.
local function decorative(block: Part): Part
	block.CanCollide, block.CanTouch, block.CanQuery, block.CastShadow = false, false, false, false
	return block
end

local function label(parent: Instance, text: string, y: number?, h: number?): TextLabel
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Position = UDim2.fromScale(0.02, y or 0)
	textLabel.Size = UDim2.fromScale(0.96, h or 1)
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.TextScaled = true
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.Text = text
	textLabel.Parent = parent
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 4
	stroke.Color = Color3.fromHex("1B1433")
	stroke.Parent = textLabel
	return textLabel
end

local function surface(block: BasePart, face: Enum.NormalId, distance: number): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.MaxDistance = distance -- sono centinaia: su telefono non vanno disegnati tutti
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 20
	gui.LightInfluence = 0
	gui.Parent = block
	return gui
end

local function padFrame(plot: Plot, objectIndex: number, era: number): CFrame
	local x = (objectIndex - 0.5) * PITCH - WIDTH / 2
	local z = DEPTH / 2 - (era - 0.5) * PITCH -- le epoche antiche stanno in fondo
	return plot.origin * CFrame.new(x, 1.9, z)
end

local function buildFence(model: Instance, origin: CFrame, x: number)
	for step = 1, #Config.eras + 1 do
		local post = origin * CFrame.new(x, 3, DEPTH / 2 - (step - 1) * PITCH)
		part(model, "Post", Vector3.new(1.8, 5, 1.8), post, "A9683A")
		decorative(ball(model, "PostCap", 2.6, post * CFrame.new(0, 3.2, 0), GOLD))
	end
	for _, y in { 2.4, 4.4 } do
		part(model, "Rail", Vector3.new(0.7, 0.9, DEPTH), origin * CFrame.new(x, y, 0), "C98249")
	end
end

-- L'insegna grande: chi lancia la vede sotto lo squarcio, chi arriva dalla piazza la vede entrando.
local function buildGate(model: Instance, origin: CFrame): ({ TextLabel }, { TextLabel })
	local gate = origin * CFrame.new(0, 18, -DEPTH / 2 - 3)
	for _, x in { -21, 21 } do
		disc(model, "GateBase", 2.8, 2, origin * CFrame.new(x, 1, -DEPTH / 2 - 3), GOLD)
		disc(model, "GatePost", 1.6, 12, origin * CFrame.new(x, 6, -DEPTH / 2 - 3), "F4EFFF")
	end
	decorative(part(model, "GateFrame", Vector3.new(50, 14, 1.6), gate, GOLD))
	local board = part(model, "Sign", Vector3.new(47.6, 11.6, 2.4), gate, "6A3DF0")
	for _, x in { -25, 25 } do
		decorative(ball(model, "GateCap", 5, gate * CFrame.new(x, 7, 0), GOLD))
	end
	local names, incomes = {}, {}
	for index, face in { Enum.NormalId.Back, Enum.NormalId.Front } do
		local gui = surface(board, face, 260)
		names[index] = label(gui, "FREE MUSEUM", 0.06, 0.5)
		incomes[index] = label(gui, "", 0.56, 0.38)
		incomes[index].TextColor3 = Color3.fromHex("7CFF6B")
	end
	return names, incomes
end

local function buildPlot(parent: Instance, index: number): Plot
	local angle = (index - 1) * math.pi * 2 / Config.maxPlayers
	local origin = CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, INNER_RADIUS + DEPTH / 2)
	local model = Instance.new("Model")
	model.Name = `Plot{index}`

	-- Pedana di lancio, con le frecce verso lo squarcio
	local deck = CFrame.new(0, 0.5, DEPTH / 2 + DECK / 2)
	part(model, "DeckEdge", Vector3.new(WIDTH + 10, 1, DECK + 2), origin * deck * CFrame.new(0, -0.3, 0), GOLD)
	part(model, "Deck", Vector3.new(WIDTH + 6, 1.2, DECK - 1), origin * deck, "7B4DFF")
	for column = -3, 3 do -- pedana a scacchi
		for row = 0, 1 do
			if (column + row) % 2 == 0 then
				local tile = CFrame.new(column * 12.6, 0.62, (row - 0.5) * 12.5)
				decorative(part(model, "DeckTile", Vector3.new(12.6, 0.1, 12.5), origin * deck * tile, "9B78FF"))
			end
		end
	end
	disc(model, "LaunchRim", 7.4, 1, origin * deck * CFrame.new(0, 0.35, 2), GOLD)
	disc(model, "LaunchDisc", 6.4, 1, origin * deck * CFrame.new(0, 0.45, 2), "39E6FF").Material = Enum.Material.Neon
	for step = 0, 2 do
		for _, side in { -1, 1 } do
			local chevron = CFrame.new(side * 2, 0.62, -6.4 - step * 1.9) * CFrame.Angles(0, side * -0.6, 0)
			decorative(part(model, "Chevron", Vector3.new(5, 0.2, 1), origin * deck * chevron, "FFFFFF")).Material =
				Enum.Material.Neon
		end
	end
	local spawn = Instance.new("SpawnLocation")
	spawn.Size = Vector3.new(6, 0.2, 6)
	spawn.CFrame = origin * deck * CFrame.new(0, 0.95, 2)
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Anchored = true
	spawn.Duration = 0
	spawn.Parent = model

	part(model, "Base", Vector3.new(WIDTH + 10, 1, DEPTH + 4), origin * CFrame.new(0, 0.2, 0), GOLD)
	for era, info in Config.eras do
		local z = DEPTH / 2 - (era - 0.5) * PITCH
		local color = Color3.fromHex(info.color)
		local light, dark = color:Lerp(Color3.new(1, 1, 1), 0.25), color:Lerp(Color3.new(), 0.35)
		part(model, "Row", Vector3.new(WIDTH + 6, 1, PITCH), origin * CFrame.new(0, 0.5, z), color)
		local post = origin * CFrame.new(-WIDTH / 2 - 4.2, 7.6, z)
		decorative(part(model, "EraFrame", Vector3.new(0.8, 5.8, 12.6), post, GOLD))
		label(
			surface(part(model, "EraSign", Vector3.new(1.4, 4.8, 11.6), post, color), Enum.NormalId.Right, 170),
			info.name
		)
		for objectIndex in Config.objects do
			local x = (objectIndex - 0.5) * PITCH - WIDTH / 2
			local spot = origin * CFrame.new(x, 1, z)
			if (objectIndex + era) % 2 == 0 then
				decorative(part(model, "Tile", Vector3.new(PITCH, 0.12, PITCH), spot, light))
			end
			disc(model, "PadRim", 5.6, 0.7, spot * CFrame.new(0, 0.35, 0), GOLD)
			local pad = disc(model, "Pad", 4.8, 0.9, spot * CFrame.new(0, 0.45, 0), dark)
			local mark = label(surface(pad, Enum.NormalId.Right, 70), "?", 0.2, 0.6)
			mark.TextTransparency = 0.35
			mark.Rotation = 90 -- la faccia del cilindro è girata di lato
		end
	end
	buildFence(model, origin, -WIDTH / 2 - 3.6)
	buildFence(model, origin, WIDTH / 2 + 3.6)
	local names, incomes = buildGate(model, origin)

	local artifacts = Instance.new("Model") -- non una cartella: il contorno disegnato dal client vuole un modello
	artifacts.Name = "Artifacts"
	artifacts.Parent = model
	model.Parent = parent
	return { model = model, origin = origin, spawn = spawn, names = names, incomes = incomes, artifacts = artifacts }
end

-- Un anello dell'astrolabio, come modello che il client fa girare.
local function buildRing(rift: Instance, index: number, frame: CFrame, radius: number, thick: number, color: string)
	local SEGMENTS = 20
	local model = Instance.new("Model")
	model.Name = `Ring{index}`
	for step = 1, SEGMENTS do
		local segment = frame * CFrame.Angles(0, step * 2 * math.pi / SEGMENTS, 0) * CFrame.new(0, 0, radius)
		local length = 2 * radius * math.tan(math.pi / SEGMENTS) * 1.03
		local block = decorative(part(model, "Segment", Vector3.new(length, thick * 1.5, thick), segment, color))
		if index == 3 then
			block.Material = Enum.Material.Neon
		elseif step % 5 == 0 then
			decorative(ball(model, "Gem", thick * 2.6, segment, "39E6FF")).Material = Enum.Material.Neon
		end
	end
	model.WorldPivot = frame
	model.Parent = rift
end

-- Una piazza a forma di orologio; al centro l'astrolabio d'oro che tiene aperto lo squarcio.
local function buildRift(parent: Instance)
	local ground = CFrame.identity
	disc(parent, "ClockRim", 70, 1, ground * CFrame.new(0, 0.1, 0), GOLD)
	disc(parent, "ClockFace", 65, 1, ground * CFrame.new(0, 0.3, 0), CREAM)
	disc(parent, "ClockInner", 42, 1, ground * CFrame.new(0, 0.5, 0), "8E6BFF")
	disc(parent, "ClockCenter", 38, 1, ground * CFrame.new(0, 0.7, 0), "6A3DF0")
	for hour = 1, 12 do
		local long = hour % 3 == 0
		local mark = CFrame.Angles(0, hour * math.pi / 6, 0) * CFrame.new(0, 0.9, 53)
		local size = Vector3.new(if long then 6 else 3, 0.5, if long then 16 else 10)
		decorative(part(parent, "Hour", size, mark, if long then "FF4D8D" else NIGHT))
	end
	local rift = Instance.new("Model")
	rift.Name = "Rift"
	for index, hand in { { 58, 5 }, { 40, 7 } } do -- le lancette: il client le fa girare all'indietro
		local size = Vector3.new(hand[2], 0.8, hand[1])
		local block = part(rift, `Hand{index}`, size, ground * CFrame.new(0, 1.2 + index * 0.4, -hand[1] / 2), NIGHT)
		block.PivotOffset = CFrame.new(0, 0, hand[1] / 2)
		decorative(block)
	end
	for _, step in
		{
			{ 17, 3, NIGHT },
			{ 14, 6, GOLD },
			{ 10, 12, "8E6BFF" },
			{ 12, 14, GOLD },
			{ 7, 25, "F4EFFF" },
			{ 10, 28, GOLD },
		}
	do
		local radius, height, color = step[1] :: number, step[2] :: number, step[3] :: string
		disc(parent, "Pillar", radius, height, CFrame.new(0, height / 2, 0), color)
	end

	local center = CFrame.new(0, RIFT_HEIGHT, 0)
	local core = decorative(ball(rift, "Core", 30, center, "4A16C8"))
	core.Material = Enum.Material.Neon
	local shell = decorative(ball(rift, "Shell", 38, center, "39C8FF"))
	shell.Material = Enum.Material.Glass
	shell.Transparency = 0.7
	local light = Instance.new("PointLight")
	light.Color = Color3.fromHex("B388FF")
	light.Range = 60
	light.Brightness = 3
	light.Parent = core
	local vortex = Instance.new("ParticleEmitter")
	vortex.Name = "Vortex"
	vortex.Texture = "rbxasset://textures/particles/forcefield_vortex_main.dds"
	vortex.Color = ColorSequence.new(Color3.fromHex("E6CCFF"), Color3.fromHex("39E6FF"))
	vortex.LightEmission = 1
	vortex.LightInfluence = 0
	vortex.Size = NumberSequence.new(64, 20)
	vortex.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	vortex.Speed = NumberRange.new(0)
	vortex.Rotation = NumberRange.new(0, 360)
	vortex.RotSpeed = NumberRange.new(-160, -90)
	vortex.Lifetime = NumberRange.new(2)
	vortex.Rate = 2.5
	vortex.ZOffset = 24
	vortex.Parent = core
	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "Sparks"
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(Color3.fromHex("FFE58A"), Color3.fromHex("39E6FF"))
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Size = NumberSequence.new(4, 0)
	sparks.Lifetime = NumberRange.new(1.5, 2.5)
	sparks.Speed = NumberRange.new(18, 34)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Rate = 24
	sparks.Parent = core
	buildRing(rift, 1, center * CFrame.Angles(math.rad(62), 0, math.rad(18)), 42, 3.4, GOLD)
	buildRing(rift, 2, center * CFrame.Angles(math.rad(-50), 0, math.rad(-30)), 35, 2.8, "FFE27A")
	buildRing(rift, 3, center * CFrame.Angles(math.rad(15), 0, math.rad(-12)), 27, 1.2, "39E6FF")
	rift.PrimaryPart = core
	rift.Parent = parent
end

local function buildScenery(map: Instance)
	part(map, "Ground", Vector3.new(1400, 4, 1400), CFrame.new(0, -2, 0), "58C322")
	for row = -10, 10 do -- prato a scacchi
		for column = -10 + row % 2, 10, 2 do
			local tile = CFrame.new(column * 44, 0.02, row * 44)
			decorative(part(map, "Lawn", Vector3.new(44, 0.1, 44), tile, "8BEE3F"))
		end
	end
	for index, info in Config.eras do
		local around = CFrame.Angles(0, (index - 0.5) * 2 * math.pi / #Config.eras, 0)
		local base = around * CFrame.new(0, 0, ISLANDS) * CFrame.Angles(0, math.pi, 0)
		local color = Color3.fromHex(info.color)
		disc(map, "Island", 82, 5, base * CFrame.new(0, 2.5, 0), color:Lerp(Color3.new(), 0.2)).CastShadow = false
		disc(map, "Island", 74, 7, base * CFrame.new(0, 3.5, 0), color:Lerp(Color3.new(1, 1, 1), 0.25)).CastShadow =
			false
		for _, statue in MONUMENTS[info.id] do
			local frame = base * CFrame.new(statue[3], 7, statue[4])
			build(Artifacts.finds[statue[1]].parts, frame, statue[2]).Parent = map
		end
	end
	for index = 1, Config.maxPlayers do -- un sentiero dalla piazza a ogni museo
		local path = CFrame.Angles(0, (index - 1) * 2 * math.pi / Config.maxPlayers, 0)
		part(map, "Path", Vector3.new(24, 0.6, 26), path * CFrame.new(0, 0.1, 77), GOLD)
		part(map, "Path", Vector3.new(20, 0.8, 26), path * CFrame.new(0, 0.1, 77), CREAM)
	end
	for step = 1, 24 do -- colline oltre i monumenti
		local size = 130 + step % 4 * 40
		local hill = CFrame.Angles(0, step * math.pi / 12, 0) * CFrame.new(0, -size * 0.22, ISLANDS + 150)
		decorative(ball(map, "Hill", size, hill, if step % 2 == 0 then "4FBF3A" else "63D047"))
	end
	for step = 1, 14 do -- nuvole paffute
		local cloud = CFrame.Angles(0, step * 2.4, 0) * CFrame.new(0, 170 + step % 5 * 22, 190 + step % 4 * 70)
		for puff, size in { 38, 54, 34 } do
			local block = decorative(ball(map, "Cloud", size, cloud * CFrame.new((puff - 2) * 28, 0, 0), "F6FBFF"))
			block.Transparency = 0.05
		end
	end
end

function World.build(): { Plot }
	local map = Instance.new("Folder")
	map.Name = "Map"
	map.Parent = workspace
	buildScenery(map)
	buildRift(map)
	local plots = {}
	for index = 1, Config.maxPlayers do
		plots[index] = buildPlot(map, index)
	end
	return plots
end

-- I reperti rari brillano da lontano, per tutti.
local function decorate(root: BasePart, level: number, color: Color3, home: CFrame)
	if level < 3 then
		return
	end
	local glow = Instance.new("Attachment")
	glow.Parent = root
	glow.WorldCFrame = home * CFrame.new(0, 4, 0)
	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparkles.Color = ColorSequence.new(color, Color3.new(1, 1, 1))
	sparkles.LightEmission = 1
	sparkles.LightInfluence = 0
	sparkles.Size = NumberSequence.new(1.8, 0)
	sparkles.Lifetime = NumberRange.new(1, 1.6)
	sparkles.Speed = NumberRange.new(4, 8)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Rate = if level == 4 then 14 else 7
	sparkles.Parent = glow
	if level == 4 then -- una colonna di luce
		local sky = Instance.new("Attachment")
		sky.Parent = root
		sky.WorldCFrame = home * CFrame.new(0, 110, 0)
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = glow, sky
		beam.Width0, beam.Width1 = 9, 13
		beam.Color = ColorSequence.new(color)
		beam.Transparency = NumberSequence.new(0.45, 1)
		beam.LightEmission = 0.8
		beam.LightInfluence = 0
		beam.FaceCamera = true
		beam.Parent = root
	end
end

-- Mette o rimpiazza un reperto al suo posto. Senza `find` il posto resta vuoto.
function World.place(plot: Plot, objectIndex: number, era: number, find: Rules.Find?)
	local key = Rules.key(Config.objects[objectIndex].id, Config.eras[era].id)
	local old = plot.artifacts:FindFirstChild(key)
	if old then
		old:Destroy()
	end
	if not find then
		return
	end
	local size = Config.sizes[find.size]
	local artifact = Artifacts.finds[key]
	local model = build(artifact.parts, padFrame(plot, objectIndex, era), size.scale, find.mark)
	model.Name = key
	local root = model:FindFirstChildWhichIsA("BasePart") :: BasePart
	local home = model.WorldPivot
	local color = Color3.fromHex(Rules.color(find.size, find.mark))

	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.fromScale(12, 4.6)
	gui.StudsOffsetWorldSpace = home.Position + Vector3.new(0, model:GetExtentsSize().Y + 3, 0) - root.Position
	gui.MaxDistance = 60
	gui.LightInfluence = 0
	local income = Rules.findIncome(objectIndex, era, find)
	label(gui, artifact.name, 0.3, 0.38)
	label(gui, `${EconomyMath.formatNumber(income)}/s`, 0.68, 0.32).TextColor3 = Color3.fromHex("7CFF6B")
	local rare = Rules.title(find.size, find.mark)
	if rare ~= "" then
		label(gui, rare, 0, 0.3).TextColor3 = color
	end
	gui.Parent = root
	decorate(root, math.max(find.size, math.min(find.mark, 4)), color, home)
	model:SetAttribute("Income", income)
	model:SetAttribute("Pieces", #model:GetChildren())
	model.Parent = plot.artifacts
end

function World.setIncome(plot: Plot, text: string)
	for _, income in plot.incomes do
		income.Text = text
	end
end

function World.setOwner(plot: Plot, owner: Player?, rebirths: number?)
	plot.owner = owner
	plot.model:SetAttribute("Owner", if owner then owner.UserId else nil)
	local stars = if rebirths and rebirths > 0 then ` ⭐{rebirths}` else ""
	for _, name in plot.names do
		name.Text = if owner then `{owner.DisplayName}'s Museum{stars}` else "FREE MUSEUM"
	end
	if not owner then
		World.setIncome(plot, "")
		plot.artifacts:ClearAllChildren()
	end
end

return World
