--!strict
-- Costruisce la mappa: lo squarcio al centro e un museo per giocatore tutto intorno.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Rules = require(ReplicatedStorage.Shared.Rules)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

export type Plot = {
	model: Model,
	origin: CFrame, -- centro del museo a terra, -Z verso lo squarcio
	spawn: SpawnLocation,
	names: { TextLabel }, -- l'insegna ha due facce
	incomes: { TextLabel },
	artifacts: Folder,
	pedestals: Folder,
	growth: Folder, -- ciò che il museo guadagna con le rinascite
	owner: Player?,
}

local PITCH = 14 -- distanza tra due posti del museo
local WIDTH = PITCH * #Config.objects
local DEPTH = PITCH * #Config.eras
local DECK = 26 -- la pedana di lancio
local INNER_RADIUS = 116 -- dal centro della mappa al bordo del museo
local RIFT_HEIGHT = 72
local ISLANDS = INNER_RADIUS + DEPTH + DECK + 116 -- dietro le pedane, qualunque sia il numero di epoche
local GOLD, NIGHT, CREAM, MARBLE = "FFC629", "3B2A78", "FFF3D6", "FBF7FF"
local SCENES = ISLANDS + 62 -- il cerchio delle scene d'epoca giganti
local SCENE_SCALE = 3
local SCREEN = { size = Vector3.new(17.6, 11.8, 0.2), at = Vector3.new(0, 8.6, 0.05) } -- lo schermo di `board`, a grandezza 1
local PEDESTALS = { 1.7, 2.1, 2.4, 2.8, 3.29 } -- altezza dei piedistalli, uno per segno del tempo

-- Ai lati di ogni scena d'epoca: i reperti stessi, giganteschi. { reperto, scala, x, z }
local MONUMENTS: { [string]: { { any } } } = {
	grandpa = { { "carousel_grandpa", 13, 6, 0 }, { "hourglass_grandpa", 8, -57, 14 }, { "lotus_grandpa", 6, 60, 20 } },
	pirate = { { "world_pirate", 13, 0, 0 }, { "sword_pirate", 8, -58, 12 }, { "crown_pirate", 6, 58, 14 } },
	castle = { { "sword_castle", 13, -16, -14 }, { "carousel_castle", 9, 50, 14 }, { "crown_castle", 6, -56, 30 } },
	pharaoh = {
		{ "crown_pharaoh", 13, 4, -14 },
		{ "hourglass_pharaoh", 9, -54, 18 },
		{ "butterfly_pharaoh", 8, 56, 26 },
	},
	ice = { { "world_ice", 13, -24, -8 }, { "butterfly_ice", 10, 32, 8 }, { "lotus_ice", 7, 62, -10 } },
	dino = { { "butterfly_dino", 14, -14, -12 }, { "lotus_dino", 11, 40, 10 }, { "orrery_dino", 7, -58, 24 } },
	lava = { { "lotus_lava", 13, 0, -10 }, { "sword_lava", 8, -60, 10 }, { "hourglass_lava", 8, 62, 10 } },
	space = { { "orrery_space", 10, 0, -18 }, { "hourglass_space", 10, 52, 18 }, { "world_space", 7, -50, 26 } },
}

local World = {}

-- Quanto è solido un arredo (a grandezza 1): le mesh non hanno collisioni.
local SOLIDS: { [string]: Vector3 } = {
	tree = Vector3.new(2.4, 10, 2.4),
	lamp = Vector3.new(1.6, 14, 1.6),
	bench = Vector3.new(7, 2, 3),
	stall = Vector3.new(14, 11, 8),
	fountain = Vector3.new(13, 3, 13),
	clocktower = Vector3.new(11, 34, 11),
	board = Vector3.new(20, 15, 2),
}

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

-- Le mesh non hanno collisioni: dove si cammina, una sagoma invisibile e semplice le rende solide.
local function solid(block: Part)
	block.Transparency, block.CastShadow = 1, false
end

-- Un arredo della piazza. Se il modello non c'è ancora, il posto resta vuoto.
local function prop(parent: Instance, name: string, frame: CFrame, scale: number, tint: string?): Model?
	if not Meshes.models[name] then
		return nil
	end
	local model = build(name, frame, scale, nil, if tint then Color3.fromHex(tint) else nil)
	local size = SOLIDS[name]
	if not size then -- le lucine: sottili, senza ombra
		for _, piece in model:GetChildren() do
			(piece :: BasePart).CastShadow = false
		end
	else
		solid(part(model, "Solid", size * scale, frame * CFrame.new(0, size.Y * scale / 2, 0), MARBLE))
		model:SetAttribute("Pieces", #model:GetChildren())
	end
	model.Parent = parent
	return model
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

-- Un colonnato di marmo ai due lati, con uno stendardo del colore dell'epoca tra una colonna e l'altra.
local function buildColonnade(model: Instance, origin: CFrame)
	for _, side in { -1, 1 } do
		local x = side * (WIDTH / 2 + 5)
		for step = 1, #Config.eras + 1 do
			build("column", origin * CFrame.new(x, 0.7, DEPTH / 2 - (step - 1) * PITCH), 1).Parent = model
		end
		for era, info in Config.eras do
			local hook = CFrame.new(x, 15.4, DEPTH / 2 - (era - 0.5) * PITCH) * CFrame.Angles(0, -side * math.pi / 2, 0)
			build("banner", origin * hook, if side == 1 then 1.3 else 1, nil, Color3.fromHex(info.color)).Parent = model
		end
		-- il muretto invisibile tra le colonne
		solid(part(model, "Rail", Vector3.new(1, 10, DEPTH), origin * CFrame.new(x, 5, 0), MARBLE))
	end
end

-- L'insegna grande: chi lancia la vede sotto lo squarcio, chi arriva dalla piazza la vede entrando.
local function buildGate(model: Instance, origin: CFrame): ({ TextLabel }, { TextLabel })
	local gate = origin * CFrame.new(0, 18, -DEPTH / 2 - 3)
	for _, x in { -21, 21 } do
		build("column", origin * CFrame.new(x, 0, -DEPTH / 2 - 3), 0.72).Parent = model
		solid(part(model, "Post", Vector3.new(3, 12, 3), origin * CFrame.new(x, 6, -DEPTH / 2 - 3), MARBLE))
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
	for column = -4, 4 do -- pedana a scacchi
		for row = 0, 1 do
			if (column + row) % 2 == 0 then
				local tile = CFrame.new(column * 13, 0.62, (row - 0.5) * 12.5)
				decorative(part(model, "DeckTile", Vector3.new(13, 0.1, 12.5), origin * deck * tile, "9B78FF"))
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

	part(model, "Base", Vector3.new(WIDTH + 16, 1, DEPTH + 6), origin * CFrame.new(0, 0.2, 0), GOLD)
	for era, info in Config.eras do
		local z = DEPTH / 2 - (era - 0.5) * PITCH
		local color = Color3.fromHex(info.color)
		local pale, dark = Color3.fromHex(MARBLE):Lerp(color, 0.42), color:Lerp(Color3.new(), 0.35)
		part(model, "Row", Vector3.new(WIDTH + 13, 1, PITCH), origin * CFrame.new(0, 0.5, z), MARBLE)
		local post = origin * CFrame.new(-WIDTH / 2 - 4.2, 3.9, z)
		decorative(part(model, "EraFrame", Vector3.new(0.8, 4.6, 10), post, GOLD))
		label(
			surface(part(model, "EraSign", Vector3.new(1.4, 3.8, 9.2), post, color), Enum.NormalId.Right, 170),
			info.name
		)
		for objectIndex in Config.objects do
			local x = (objectIndex - 0.5) * PITCH - WIDTH / 2
			local spot = origin * CFrame.new(x, 1, z)
			if (objectIndex + era) % 2 == 0 then
				decorative(part(model, "Tile", Vector3.new(PITCH, 0.12, PITCH), spot, pale))
			end
			disc(model, "PadRim", 5.6, 0.7, spot * CFrame.new(0, 0.35, 0), GOLD)
			local pad = disc(model, "Pad", 4.8, 0.9, spot * CFrame.new(0, 0.45, 0), dark)
			local mark = label(surface(pad, Enum.NormalId.Right, 70), "?", 0.2, 0.6)
			mark.TextTransparency = 0.35
			mark.Rotation = 90 -- la faccia del cilindro è girata di lato
		end
	end
	-- I due tabelloni si guardano dalla pedana. I nomi li scrive ogni client (Boards).
	for side, kind in { [-1] = "global", [1] = "rarest" } do
		local spot = CFrame.new(side * 78, 0, DEPTH / 2 + DECK / 2 + 35)
		local board = prop(
			model,
			"board",
			origin * CFrame.lookAt(spot.Position, deck.Position * Vector3.new(1, 0, 1)) * CFrame.Angles(0, math.pi, 0),
			1.6
		)
		if board then
			local screen =
				part(board, "Screen", SCREEN.size * 1.6, board.WorldPivot * CFrame.new(SCREEN.at * 1.6), NIGHT)
			decorative(screen)
			screen:SetAttribute("Kind", kind)
			CollectionService:AddTag(screen, "Ranking")
			board:SetAttribute("Pieces", #board:GetChildren())
		end
	end
	buildColonnade(model, origin)
	local names, incomes = buildGate(model, origin)

	local function folder(name: string): Folder
		local new = Instance.new("Folder")
		new.Name = name
		new.Parent = model
		return new
	end
	local plot: Plot = {
		model = model,
		origin = origin,
		spawn = spawn,
		names = names,
		incomes = incomes,
		artifacts = folder("Artifacts"),
		pedestals = folder("Pedestals"),
		growth = folder("Growth"),
	}
	model.Parent = parent
	return plot
end

-- Il museo cresce a ogni rinascita: architravi, stelle sulle colonne, il sole sull'insegna, due rotonde di vetro.
local function grow(plot: Plot, rebirths: number)
	plot.growth:ClearAllChildren()
	local function add(name: string, frame: CFrame, scale: number): Model
		local model = build(name, plot.origin * frame, scale)
		model.Parent = plot.growth
		return model
	end
	local side = WIDTH / 2 + 5
	for _, x in { -side, side } do
		for era in Config.eras do
			if rebirths >= 1 then
				local z = DEPTH / 2 - (era - 0.5) * PITCH
				add("beam", CFrame.new(x, 16.4, z) * CFrame.Angles(0, math.pi / 2, 0), PITCH / 13)
			end
		end
		if rebirths >= 2 then
			for step = 1, #Config.eras + 1 do
				add("finial", CFrame.new(x, 19, DEPTH / 2 - (step - 1) * PITCH) * CFrame.Angles(0, math.pi / 2, 0), 1)
			end
		end
	end
	if rebirths >= 3 then
		add("arch", CFrame.new(0, 24.6, -DEPTH / 2 - 3) * CFrame.Angles(0, math.pi, 0), 1)
	end
	for index, x in { -side - 1, side + 1 } do -- ai lati della pedana di lancio
		if rebirths >= 3 + index then
			local spot = CFrame.new(x + (if x < 0 then -8 else 8), 0, DEPTH / 2 + DECK / 2)
			solid(disc(add("rotunda", spot, 1), "Floor", 9, 2.1, plot.origin * spot * CFrame.new(0, 1.05, 0), MARBLE))
		end
	end
end

-- Una piazza a forma di orologio; al centro il Portale del Tempo. Il client lo gira verso chi guarda e fa scorrere gli anelli.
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
	for index, hand in { { 20, 3 }, { 13, 5 } } do -- le lancette corrono fuori dagli obelischi, all'indietro
		local size, reach = Vector3.new(hand[2], 0.8, hand[1]), 43 + hand[1] / 2
		local block = part(rift, `Hand{index}`, size, ground * CFrame.new(0, 1.2 + index * 0.4, -reach), NIGHT)
		block.PivotOffset = CFrame.new(0, 0, reach)
		decorative(block)
	end
	local base = build("portal_base", ground * CFrame.new(0, 0.6, 0), 1)
	base:SetAttribute("Always", true)
	base.Parent = parent
	for step = 0, 4 do
		solid(disc(parent, "Step", 30 - step * 3.6, 2, ground * CFrame.new(0, 1.6 + step * 2, 0), MARBLE))
	end
	solid(disc(parent, "Stem", 12, 19, ground * CFrame.new(0, 20, 0), MARBLE))
	for corner = 1, 6 do
		local spot = CFrame.Angles(0, corner * math.pi / 3, 0)
			* CFrame.new(36, 12, 0)
			* CFrame.Angles(0, math.pi / 4, 0)
		solid(part(parent, "Obelisk", Vector3.new(6, 24, 6), ground * spot, MARBLE))
	end
	local center = CFrame.new(0, RIFT_HEIGHT, 0)
	for _, name in { "portal_a", "portal_b", "portal_c", "portal_disc", "portal_swirl" } do
		build(name, center, 1).Parent = rift
	end
	local core = decorative(ball(rift, "Core", 9, center, "FFF4DC"))
	core.Material = Enum.Material.Neon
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
	vortex.Size = NumberSequence.new(52, 12)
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
	vortex.ZOffset = 6
	vortex.Parent = core
	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "Sparks"
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(Color3.fromHex("FFE58A"), Color3.fromHex("39E6FF"))
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Size = NumberSequence.new(0.6, 3.4)
	sparks.Lifetime = NumberRange.new(1.8, 2.4)
	sparks.Speed = NumberRange.new(20, 26)
	sparks.Shape = Enum.ParticleEmitterShape.Sphere -- la polvere del tempo viene risucchiata dentro
	sparks.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	sparks.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	sparks.Rate = 26
	local air = decorative(part(rift, "Air", Vector3.one * 104, center, GOLD))
	air.Transparency = 1
	sparks.Parent = air
	rift.PrimaryPart = core
	rift.Parent = parent
end

-- La piazza viva: tra un sentiero e l'altro torri, bancarelle e fontane; lampioni e lucine sui sentieri, alberi tra i musei.
local LEAVES = { "2FB344", "FF7EC3", "46C93A", "FFB02E", "9B6BFF", "1FBF8F" }
local SQUARE =
	{ { name = "clocktower", scale = 1.25 }, { name = "stall", scale = 1.7 }, { name = "fountain", scale = 1.6 } }
local function buildSquare(map: Instance)
	local spots = Config.maxPlayers
	local inward = CFrame.Angles(0, math.pi, 0)
	-- Lucine tese tra due lampioni a 30 stud: una catena è lunga 20.
	local strings, trees = 0, 0
	local function optional(model: Model?) -- i telefoni ne fanno a meno (Effects)
		if model then
			model:SetAttribute("Optional", true)
		end
	end
	local function lights(frame: CFrame): Model?
		strings += 1
		return prop(map, "festoon", frame * CFrame.new(0, 14.5, 0), 1.5, Config.eras[strings % #Config.eras + 1].color)
	end
	local function plant(frame: CFrame, scale: number)
		trees += 1
		prop(map, "tree", frame * CFrame.Angles(0, trees * 2.4, 0), scale, LEAVES[trees % #LEAVES + 1])
	end
	for index = 1, spots do
		local color = Config.eras[index].color
		local path = CFrame.Angles(0, (index - 1) * 2 * math.pi / spots, 0)
		local between = CFrame.Angles(0, (index - 0.5) * 2 * math.pi / spots, 0)
		local star = SQUARE[(index - 1) % #SQUARE + 1]
		prop(map, star.name, between * CFrame.new(0, 0, 96) * inward, star.scale, color)
		for _, side in { -1, 1 } do
			prop(map, "lamp", path * CFrame.new(side * 15, 0, 77), 1)
			optional(prop(map, "lamp", path * CFrame.new(side * 15, 0, 107), 1))
			optional(lights(path * CFrame.new(side * 15, 0, 92) * CFrame.Angles(0, math.pi / 2, 0)))
			prop(map, "bench", between * CFrame.new(side * 25, 0, 86) * CFrame.Angles(0, math.pi + side * 0.4, 0), 1.2)
			plant(between * CFrame.new(side * 27, 0, 104), 1.3)
			plant(between * CFrame.new(side * 24, 0, 276), 2)
			prop(map, "lamp", between * CFrame.new(side * 15, 0, 214), 1)
		end
		lights(path * CFrame.new(0, 0, 77))
		optional(lights(path * CFrame.new(0, 0, 107)))
		lights(between * CFrame.new(0, 0, 214))
		plant(between * CFrame.new(0, 0, 165), 1.5)
		plant(between * CFrame.new(0, 0, 246), 2.3)
	end
end

local function buildScenery(map: Instance)
	part(map, "Ground", Vector3.new(1400, 4, 1400), CFrame.new(0, -2, 0), "3FBF1F")
	for row = -1.5, 1.5 do -- prato a scacchi: una mesh ogni 392 caselle
		for column = -1.5, 1.5 do
			local lawn = build("lawn", CFrame.new(column * 280, 0.06, row * 280), 1)
			for _, piece in lawn:GetChildren() do
				(piece :: BasePart).CastShadow = false
			end
			lawn.Parent = map
		end
	end
	for index, info in Config.eras do
		local around = CFrame.Angles(0, (index - 0.5) * 2 * math.pi / #Config.eras, 0)
		local base = around * CFrame.new(0, 0, ISLANDS) * CFrame.Angles(0, math.pi, 0)
		local color = Color3.fromHex(info.color)
		local scene = Meshes.models[`era_{info.id}`] ~= nil
		local radius, center = if scene then 138 else 82, base * CFrame.new(0, 0, if scene then ISLANDS - SCENES else 0)
		disc(map, "Island", radius, 5, center * CFrame.new(0, 2.5, 0), color:Lerp(Color3.new(), 0.2)).CastShadow = false
		disc(map, "Island", radius - 8, 7, center * CFrame.new(0, 3.5, 0), color:Lerp(Color3.new(1, 1, 1), 0.25)).CastShadow =
			false
		if scene then
			local view = build(`era_{info.id}`, center * CFrame.new(0, 7, 0), SCENE_SCALE)
			for _, piece in view:GetChildren() do
				(piece :: BasePart).CastShadow = false
			end
			view.Parent = map
		end
		for place, statue in MONUMENTS[info.id] do
			if scene and place == 1 then -- al suo posto c'è la scena
				continue
			end
			local frame = if scene
				then center * CFrame.new(if place == 2 then -106 else 106, 7, 34)
				else base * CFrame.new(statue[3], 7, statue[4])
			local monument = build(statue[1], frame, statue[2])
			for _, piece in monument:GetChildren() do
				(piece :: BasePart).CastShadow = false
			end
			monument.Parent = map
		end
	end
	for index = 1, Config.maxPlayers do -- un sentiero dalla piazza a ogni museo
		local path = CFrame.Angles(0, (index - 1) * 2 * math.pi / Config.maxPlayers, 0)
		part(map, "Path", Vector3.new(24, 0.6, 56), path * CFrame.new(0, 0.1, 92), GOLD)
		part(map, "Path", Vector3.new(20, 0.8, 56), path * CFrame.new(0, 0.1, 92), CREAM)
	end
	buildSquare(map)
	for step = 1, 24 do -- colline oltre i monumenti
		local size = 130 + step % 4 * 40
		local hill = CFrame.Angles(0, step * math.pi / 12, 0) * CFrame.new(0, -size * 0.22, ISLANDS + 230)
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
	for _, folder in { plot.artifacts, plot.pedestals } do
		local old = folder:FindFirstChild(key)
		if old then
			old:Destroy()
		end
	end
	if not find then
		return
	end
	local size = Config.sizes[find.size]
	local pad = padFrame(plot, objectIndex, era)
	local wide = (1 + size.scale) / 2
	local pedestal = build(`pedestal_{string.lower(Config.marks[find.mark].id)}`, pad, wide)
	pedestal.Name = key
	local height = PEDESTALS[find.mark] * wide
	solid(disc(pedestal, "Solid", 3.4 * wide, height, pad * CFrame.new(0, height / 2, 0), MARBLE))
	pedestal:SetAttribute("Pieces", #pedestal:GetChildren())
	pedestal.Parent = plot.pedestals
	local model = build(key, pad * CFrame.new(0, height, 0), size.scale, find.mark)
	model.Name = key
	local root = model:FindFirstChildWhichIsA("BasePart") :: BasePart
	local home = model.WorldPivot
	local color = Color3.fromHex(Rules.color(find.size, find.mark))

	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.fromScale(12, 6)
	gui.StudsOffsetWorldSpace = home.Position + Vector3.new(0, model:GetExtentsSize().Y + 3.6, 0) - root.Position
	gui.MaxDistance = 60
	gui.LightInfluence = 0
	local income = Rules.findIncome(objectIndex, era, find)
	label(gui, Meshes.names[key], 0.46, 0.29)
	label(gui, `${EconomyMath.formatNumber(income)}/s`, 0.75, 0.25).TextColor3 = Color3.fromHex("7CFF6B")
	local rare = Rules.title(find.size, find.mark)
	if rare ~= "" then
		label(gui, rare, 0.23, 0.23).TextColor3 = color
		label(gui, `1 in {EconomyMath.formatNumber(math.round(Rules.rarity(find.size, find.mark)))}`, 0, 0.23).TextColor3 =
			color
	end
	gui.Parent = root
	decorate(root, math.max(find.size, math.min(find.mark, 4)), color, home)
	model:SetAttribute("Income", income)
	model.Parent = plot.artifacts
end

function World.setIncome(plot: Plot, text: string)
	for _, income in plot.incomes do
		income.Text = text
	end
end

function World.clear(plot: Plot)
	plot.artifacts:ClearAllChildren()
	plot.pedestals:ClearAllChildren()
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
		World.clear(plot)
	end
	grow(plot, rebirths or 0)
end

return World
