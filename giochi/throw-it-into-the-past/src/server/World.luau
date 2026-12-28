--!strict
-- Costruisce la mappa: lo squarcio al centro e un museo per giocatore tutto intorno.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local UserService = game:GetService("UserService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Owner = require(script.Parent.Owner)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Rules = require(ReplicatedStorage.Shared.Rules)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

export type Plot = {
	model: Model,
	origin: CFrame, -- centro del museo a terra, -Z verso lo squarcio
	spawn: SpawnLocation,
	names: { TextLabel }, -- l'insegna ha due facce
	incomes: { TextLabel },
	pen: Folder, -- attributo "Keys": le creature nel recinto
	finds: Folder, -- un attributo per reperto: li disegnano i client (Museum)
	growth: Folder, -- ciò che il museo guadagna con le rinascite
	owner: Player?,
}

local PITCH, WIDTH, DEPTH, DECK, ROWS = Hall.PITCH, Hall.WIDTH, Hall.DEPTH, Hall.DECK, Hall.ROWS
local RIFT_HEIGHT = 72
local FUTURE_HEIGHT, FUTURE_SCALE = 146, 0.62
local SKY = 190 -- le scene del futuro galleggiano in cielo
local ISLANDS = Hall.RADIUS + DEPTH + DECK + 116 -- dietro le pedane
local GOLD, NIGHT, CREAM, MARBLE = "FFC629", "3B2A78", "E8D8B2", "FBF7FF"
local SCENES = ISLANDS + 62 -- il cerchio delle scene d'epoca giganti
local SCENE_SCALE = 3
local SCREEN = { size = Vector3.new(17.6, 11.8, 0.2), at = Vector3.new(0, 8.6, 0.05) } -- lo schermo di `board`, a grandezza 1

-- Ai lati di ogni scena d'epoca: i reperti stessi, giganteschi. { reperto, scala, x, z }
local MONUMENTS: { [string]: { { any } } } = {
	grandpa = { { "carousel_grandpa", 13, 6, 0 }, { "hourglass_grandpa", 8, -57, 14 }, { "lotus_grandpa", 6, 60, 20 } },
	pirate = { { "world_pirate", 13, 0, 0 }, { "sword_pirate", 8, -58, 12 }, { "crown_pirate", 6, 58, 14 } },
	samurai = { { "sword_samurai", 13, -14, -12 }, { "lotus_samurai", 9, 52, 14 }, { "mask_samurai", 7, -58, 24 } },
	castle = { { "sword_castle", 13, -16, -14 }, { "carousel_castle", 9, 50, 14 }, { "crown_castle", 6, -56, 30 } },
	viking = { { "carousel_viking", 13, -16, -12 }, { "world_viking", 9, 54, 14 }, { "sword_viking", 7, -58, 24 } },
	pharaoh = {
		{ "crown_pharaoh", 13, 4, -14 },
		{ "hourglass_pharaoh", 9, -54, 18 },
		{ "butterfly_pharaoh", 8, 56, 26 },
	},
	atlantis = {
		{ "crown_atlantis", 13, 4, -14 },
		{ "ship_atlantis", 9, -54, 18 },
		{ "carousel_atlantis", 8, 56, 24 },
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

local part, disc, decorative, solid = Hall.part, Hall.disc, Hall.decorative, Hall.solid
local label, surface = Hall.label, Hall.surface

local function ball(
	parent: Instance,
	name: string,
	size: number,
	frame: CFrame,
	color: string,
	material: Enum.Material?
): Part
	local block = part(parent, name, Vector3.one * size, frame, color, material)
	block.Shape = Enum.PartType.Ball
	return block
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

-- Un tabellone: la cornice la mette il server, le righe le scrive ogni client (Boards).
local function ranking(parent: Instance, frame: CFrame, scale: number, kind: string, behind: string?)
	local board = prop(parent, "board", frame, scale)
	if board then
		local faces = { frame * CFrame.new(SCREEN.at * scale) }
		if behind then -- la lastra è spessa 0.8 verso il retro
			faces[2] = frame * CFrame.new(0, SCREEN.at.Y * scale, -0.85 * scale) * CFrame.Angles(0, math.pi, 0)
		end
		for index, at in faces do
			local screen = part(board, "Screen", SCREEN.size * scale, at, NIGHT)
			decorative(screen)
			screen:SetAttribute("Kind", if index == 1 then kind else behind)
			CollectionService:AddTag(screen, if kind == "updates" then "Updates" else "Ranking")
		end
		board:SetAttribute("Pieces", #board:GetChildren())
	end
end

-- Il muretto invisibile ai due lati: quello che si vede (la fiera, il colonnato) lo mette `grow`.
local function buildSides(model: Instance, origin: CFrame)
	for _, side in { -1, 1 } do
		solid(part(model, "Rail", Vector3.new(1, 10, DEPTH), origin * CFrame.new(side * (WIDTH / 2 + 5), 5, 0), MARBLE))
	end
end

-- L'insegna grande: chi lancia la vede sotto lo squarcio, chi arriva dalla piazza la vede entrando.
local function buildGate(model: Instance, origin: CFrame): ({ TextLabel }, { TextLabel })
	local gate = origin * CFrame.new(0, 18, -DEPTH / 2 - 3)
	for _, x in { -21, 21 } do
		solid(part(model, "Post", Vector3.new(3, 12, 3), origin * CFrame.new(x, 6, -DEPTH / 2 - 3), MARBLE))
	end
	decorative(part(model, "GateFrame", Vector3.new(50, 14, 1.6), gate, GOLD))
	local board = part(model, "Sign", Vector3.new(47.6, 11.6, 2.4), gate, "6A3DF0")
	for _, x in { -25, 25 } do
		decorative(ball(model, "GateCap", 5, gate * CFrame.new(x, 7, 0), GOLD, Enum.Material.Metal))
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

-- Il recinto delle creature: un prato chiuso dai cordoni del museo, con il nido, lo stagno e le tane. Attorno, la passeggiata.
local GRASS, MOWN, SAND = "4FC93A", "68E04A", "FFDF8E"
local function buildPen(model: Instance, origin: CFrame)
	local wide, deep, top = Hall.PEN.X, Hall.PEN.Z, Hall.GRASS
	local paving = part(
		model,
		"Row",
		Vector3.new(WIDTH + 13, 1, DEPTH),
		origin * CFrame.new(0, 0.5, 0),
		"FFE9B0",
		Enum.Material.Cobblestone
	)
	paving.CastShadow = false
	for column = -4, 4 do
		for row = 1, ROWS do
			local x, z = column * 13.6, Hall.row(row)
			local hidden = math.abs(x) + 6.8 < wide and math.abs(z) + PITCH / 2 < deep
			if (column + row) % 2 == 0 and not hidden then
				local info = Config.eras[row]
				local pale = Color3.fromHex("FFE9B0"):Lerp(Color3.fromHex(info.color), 0.75)
				decorative(
					part(
						model,
						"Tile",
						Vector3.new(13.6, 0.12, PITCH),
						origin * CFrame.new(x, 1, z),
						"FFFFFF",
						if row % 2 == 0 then Enum.Material.Cobblestone else Enum.Material.Slate
					)
				).Color =
					pale
			end
		end
	end
	part(
		model,
		"PenEdge",
		Vector3.new(wide * 2 + 3, 1, deep * 2 + 3),
		origin * CFrame.new(0, top - 0.7, 0),
		GOLD,
		Enum.Material.Metal
	)
	part(
		model,
		"Grass",
		Vector3.new(wide * 2 + 1.4, 1, deep * 2 + 1.4),
		origin * CFrame.new(0, top - 0.5, 0),
		GRASS,
		Enum.Material.Grass
	)
	for stripe = 0, 5 do -- appena tosato, a strisce
		local z = -deep + (stripe * 2 + 0.5) * deep / 6
		decorative(
			part(
				model,
				"Mown",
				Vector3.new(wide * 2, 0.06, deep / 6),
				origin * CFrame.new(0, top + 0.01, z),
				MOWN,
				Enum.Material.Grass
			)
		)
	end
	local function flat(
		name: string,
		x: number,
		z: number,
		radius: number,
		up: number,
		color: string,
		material: Enum.Material?
	)
		decorative(disc(model, name, radius, 0.3, origin * CFrame.new(x, top - 0.15 + up, z), color, material))
	end
	for step = 0, 5 do -- il sentiero dal nido alla clessidra
		flat("Trail", math.sin(step * 1.3) * 3.4, 15 - step * 6.6, 3.6 - step % 2 * 0.7, 0.05, SAND)
	end
	local nest = Hall.NEST.Position
	flat("NestRim", nest.X, nest.Z, 8.4, 0.28, GOLD, Enum.Material.Metal)
	flat("Nest", nest.X, nest.Z, 7.6, 0.4, SAND, Enum.Material.Sand)
	local pond = Hall.NOOKS[2]
	flat("PondRim", pond.X, pond.Y, 10.4, 0.22, "FFF3D6", Enum.Material.Marble)
	flat("Pond", pond.X, pond.Y, 9.2, 0.3, "35C6FF", Enum.Material.Glass)
	flat("PondDeep", pond.X + 1.4, pond.Y - 0.8, 6, 0.33, "1E9BF0", Enum.Material.Glass)
	local ground = origin * CFrame.new(0, top, 0)
	local statue = Hall.NOOKS[1]
	disc(model, "Plinth", 6.4, 1, ground * CFrame.new(statue.X, 0.5, statue.Y), MARBLE)
	disc(model, "PlinthRim", 5.2, 1.3, ground * CFrame.new(statue.X, 0.65, statue.Y), GOLD, Enum.Material.Metal)
	build("hourglass", ground * CFrame.new(statue.X, 8.8, statue.Y), 5).Parent = model
	local function plant(name: string, x: number, z: number, scale: number, turn: number, tint: string?)
		local info = if tint then Color3.fromHex(tint) else nil
		build(name, ground * CFrame.new(x, 0, z) * CFrame.Angles(0, turn, 0), scale, nil, info).Parent = model
	end
	for index, x in { -24, 24 } do -- le tane: ci vanno a dormire
		plant("house", x, -28, 4.2, -x * 0.012, Config.eras[index * 3].color)
		solid(part(model, "Den", Vector3.new(8, 10, 8), ground * CFrame.new(x, 5, -28), MARBLE))
	end
	plant("tree", 38, -8, 0.8, 0.6)
	plant("pine", 37, 31, 3.4, 0)
	plant("pine", 41, 23, 2.6, 1.2)
	plant("pine", -40, 31, 3, 2)
	plant("pine", -41, -31, 3.8, 0.5)
	plant("pine", 41, -31, 3.4, 2.6)
	plant("coral", -33, -3, 0.9, 0.8)
	plant("crystal", -20, 9, 0.7, 0.3)
	plant("fish", -27, 2, 1.3, 0.9)
	for side = -1, 1, 2 do -- i cordoni: tredici per lungo, undici per largo
		for index = -6, 6 do
			plant("rope_stand", index * 7, side * deep, 1, 0)
		end
		for index = -5, 5 do
			plant("rope_stand", side * wide, index * 7, 1, math.pi / 2)
		end
		solid(part(model, "Fence", Vector3.new(wide * 2, 4, 0.6), ground * CFrame.new(0, 2, side * deep), MARBLE))
		solid(part(model, "Fence", Vector3.new(0.6, 4, deep * 2), ground * CFrame.new(side * wide, 2, 0), MARBLE))
		for _, z in { -48, 48 } do
			prop(model, "lamp", origin * CFrame.new(side * 53, 1, z), 0.8)
		end
	end
end

local function buildPlot(parent: Instance, index: number): Plot
	local origin = Hall.origin(index)
	local model = Instance.new("Model")
	model.Name = `Plot{index}`

	-- Pedana di lancio, con le frecce verso lo squarcio
	local deck = CFrame.new(0, 0.5, DEPTH / 2 + DECK / 2)
	part(
		model,
		"DeckEdge",
		Vector3.new(WIDTH + 10, 1, DECK + 2),
		origin * deck * CFrame.new(0, -0.3, 0),
		GOLD,
		Enum.Material.Metal
	)
	part(model, "Deck", Vector3.new(WIDTH + 6, 1.2, DECK - 1), origin * deck, "7B4DFF", Enum.Material.Slate)
	for column = -4, 4 do -- pedana a scacchi
		for row = 0, 1 do
			if (column + row) % 2 == 0 then
				local tile = CFrame.new(column * 13, 0.62, (row - 0.5) * 12.5)
				decorative(
					part(
						model,
						"DeckTile",
						Vector3.new(13, 0.1, 12.5),
						origin * deck * tile,
						"9B78FF",
						Enum.Material.DiamondPlate
					)
				)
			end
		end
	end
	disc(model, "LaunchRim", 7.4, 1, origin * deck * CFrame.new(0, 0.35, 2), GOLD, Enum.Material.Metal)
	disc(model, "LaunchDisc", 6.4, 1, origin * deck * CFrame.new(0, 0.45, 2), "1FB6E0") -- non Neon: sotto i piedi abbaglia
	for step = 0, 2 do
		for _, side in { -1, 1 } do
			local chevron = CFrame.new(side * 2, 0.62, -6.4 - step * 1.9) * CFrame.Angles(0, side * -0.6, 0)
			decorative(part(model, "Chevron", Vector3.new(5, 0.2, 1), origin * deck * chevron, "FFD84A"))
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

	part(
		model,
		"Base",
		Vector3.new(WIDTH + 16, 1, DEPTH + 6),
		origin * CFrame.new(0, 0.2, 0),
		GOLD,
		Enum.Material.Metal
	)
	buildPen(model, origin)
	-- Il cortile dietro la pedana: ascensore, officina, capsula del tempo. Ciò che si muove lo aggiunge ogni client.
	part(
		model,
		"YardEdge",
		Vector3.new(WIDTH + 2, 1, 32),
		origin * CFrame.new(0, 0, DEPTH / 2 + DECK + 17),
		GOLD,
		Enum.Material.Metal
	)
	part(
		model,
		"Yard",
		Vector3.new(WIDTH, 1, 30),
		origin * CFrame.new(0, 0.12, DEPTH / 2 + DECK + 17),
		"FFD98A",
		Enum.Material.Sand
	)
	disc(model, "Shaft", 6.6, 1, origin * Hall.LIFT * CFrame.new(0, 0.2, 0), GOLD, Enum.Material.Metal)
	disc(model, "ShaftHole", 5.9, 1, origin * Hall.LIFT * CFrame.new(0, 0.24, 0), "17102E")
	local yard: { [string]: CFrame } = {
		lift_gate = Hall.LIFT,
		forge = Hall.FORGE,
		capsule_pit = Hall.CAPSULE,
		voyage_dock = Hall.DOCK,
		voyage_ship = Hall.DOCK * CFrame.new(0, 0.85, 0),
	}
	for name, spot in yard do
		if Meshes.models[name] then
			build(name, origin * spot * CFrame.new(0, 0.62, 0), 1).Parent = model
		end
	end
	solid(part(model, "DockSolid", Vector3.new(4.4, 3, 4.4), origin * Hall.DOCK * CFrame.new(0, 2.2, 0), MARBLE))
	solid(part(model, "ForgeSolid", Vector3.new(11, 9, 6), origin * Hall.FORGE * CFrame.new(0, 4.5, -1), MARBLE))
	-- Le due bancarelle: il negozio, la merce in mostra e il prezzo li aggiunge ogni client (Stalls).
	local wares: { [string]: { string } } = { hourglass = { "FF9F1C", "HOURGLASSES" }, trail = { "FF4D8D", "TRAILS" } }
	for kind, look in wares do
		local spot = origin * (Hall.STALLS :: any)[kind]
		prop(model, "stall", spot, 1, look[1])
		local mat = spot * CFrame.new(Hall.STALL_PAD)
		decorative(disc(model, "StallRim", 5, 0.5, mat * CFrame.new(0, 0.05, 0), GOLD))
		decorative(disc(model, "StallPad", 4.3, 0.5, mat * CFrame.new(0, 0.12, 0), look[1]))
		local board =
			decorative(part(model, "StallSign", Vector3.new(11.4, 2.1, 0.4), spot * CFrame.new(0, 9.4, 4.9), look[1]))
		label(surface(board, Enum.NormalId.Back, 140), look[2], 0.1, 0.8)
	end
	-- I due tabelloni si guardano dalla pedana. I nomi li scrive ogni client (Boards).
	for side, kind in { [-1] = "global", [1] = "rarest" } do
		local spot = CFrame.new(side * 78, 0, DEPTH / 2 + DECK / 2 + 35)
		local toDisc = CFrame.lookAt(spot.Position, deck.Position * Vector3.new(1, 0, 1)) * CFrame.Angles(0, math.pi, 0)
		ranking(model, origin * toDisc, 1.6, kind)
	end
	buildSides(model, origin)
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
		finds = folder("Finds"),
		pen = folder("Pen"),
		growth = folder("Growth"),
	}
	model.Parent = parent
	return plot
end

-- Il museo si evolve con le rinascite (Config.museumLooks): una fiera di tela, poi marmo, oro, cristallo e cosmo.
-- Dentro ogni aspetto cresce ancora: stelle sulle colonne, il sole sull'insegna, due rotonde, pianeti che girano.
local function grow(plot: Plot, rebirths: number, paradoxes: number)
	local index = Rules.museum(rebirths)
	local look = Config.museumLooks[index]
	for _, piece in plot.model:GetChildren() do
		local name = piece.Name
		local color = if name == "DeckEdge"
				or name == "Base"
				or name == "PenEdge"
				or name == "YardEdge"
			then look.edge
			elseif name == "Row" then look.paving
			elseif name == "Deck" then look.deck
			elseif name == "DeckTile" then look.tile
			else nil
		if color then
			(piece :: BasePart).Color = Color3.fromHex(color)
		end
	end
	plot.growth:ClearAllChildren()
	local function add(name: string, frame: CFrame, scale: number, mark: number?, tint: Color3?): Model
		local model = build(name, plot.origin * frame, scale, mark, tint)
		model.Parent = plot.growth
		return model
	end
	local side, across = WIDTH / 2 + 5, CFrame.Angles(0, math.pi / 2, 0)
	local fair, mark = index == 1, look.mark
	for _, x in { -side, side } do
		for step = 1, ROWS + 1 do
			local z = DEPTH / 2 - (step - 1) * PITCH
			add(if fair then "tent_pole" else "column", CFrame.new(x, 0.7, z), 1, mark)
			if rebirths >= 2 then
				add("finial", CFrame.new(x, 19, z) * across, 1, mark)
			end
		end
		for row = 1, ROWS do
			local z, color = Hall.row(row), Color3.fromHex(Config.eras[row].color)
			if fair then
				add("tent_awning", CFrame.new(x, 13.4, z) * across, 1, nil, color)
				add("tent_flags", CFrame.new(x - math.sign(x) * 5.6, 12.6, z) * across, 1)
				continue
			end
			local hook = CFrame.new(x, 15.4, z) * CFrame.Angles(0, -math.sign(x) * math.pi / 2, 0)
			add("banner", hook, if x > 0 then 1.3 else 1, nil, color)
			add("beam", CFrame.new(x, 16.4, z) * across, PITCH / 13, mark)
		end
	end
	for _, x in { -21, 21 } do -- l'ingresso
		add(if fair then "tent_pole" else "column", CFrame.new(x, 0, -DEPTH / 2 - 3), 0.72, mark)
		if fair then
			add("tent_top", CFrame.new(math.sign(x) * 34, 12, -DEPTH / 2 - 3), 0.8)
			add("tent_pole", CFrame.new(math.sign(x) * 34, 0, -DEPTH / 2 - 3), 0.78)
		end
	end
	if rebirths >= 3 then
		add("arch", CFrame.new(0, 24.6, -DEPTH / 2 - 3) * CFrame.Angles(0, math.pi, 0), 1)
	end
	for place, x in { -side - 1, side + 1 } do -- ai lati della pedana di lancio
		if rebirths >= 3 + place then
			local spot = CFrame.new(x + (if x < 0 then -8 else 8), 0, DEPTH / 2 + DECK / 2)
			local rotunda = add("rotunda", spot, 1, mark)
			solid(disc(rotunda, "Floor", 9, 2.1, plot.origin * spot * CFrame.new(0, 1.05, 0), MARBLE))
			rotunda:SetAttribute("Pieces", #rotunda:GetChildren())
		end
	end
	if mark == 3 or mark == 4 then -- cristalli, e poi mondi, sospesi sopra le colonne d'angolo
		for corner = 0, 3 do
			local x = if corner % 2 == 0 then -side else side
			local at = CFrame.new(x, 27, if corner < 2 then DEPTH / 2 else -DEPTH / 2)
			add(if mark == 3 then "pedestal_crystal" else "orrery", at, if mark == 3 then 0.9 else 2.6, mark)
		end
	end
	local sky = Rules.sky(paradoxes)
	if sky > 0 then -- dietro al cortile, più alto di tutto: si vede dalla piazza
		add(`sky_{sky}`, CFrame.new(0, 2, DEPTH / 2 - 14), 1)
	end
	plot.growth:SetAttribute("Count", #plot.growth:GetChildren())
end

-- Una piazza a forma di orologio; al centro il Portale del Tempo. Il client lo gira verso chi guarda e fa scorrere gli anelli.
local function buildRift(parent: Instance)
	local ground = CFrame.identity
	disc(parent, "ClockRim", 70, 1, ground * CFrame.new(0, 0.1, 0), GOLD, Enum.Material.Metal)
	disc(parent, "ClockFace", 65, 1, ground * CFrame.new(0, 0.3, 0), CREAM, Enum.Material.Marble)
	disc(parent, "ClockInner", 42, 1, ground * CFrame.new(0, 0.5, 0), "8E6BFF", Enum.Material.Slate)
	disc(parent, "ClockCenter", 38, 1, ground * CFrame.new(0, 0.7, 0), "6A3DF0", Enum.Material.Slate)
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
		solid(
			disc(
				parent,
				"Step",
				30 - step * 3.6,
				2,
				ground * CFrame.new(0, 1.6 + step * 2, 0),
				MARBLE,
				Enum.Material.Granite
			)
		)
	end
	solid(disc(parent, "Stem", 12, 19, ground * CFrame.new(0, 20, 0), MARBLE, Enum.Material.Concrete))
	for corner = 1, 6 do
		local spot = CFrame.Angles(0, corner * math.pi / 3, 0)
			* CFrame.new(36, 12, 0)
			* CFrame.Angles(0, math.pi / 4, 0)
		solid(part(parent, "Obelisk", Vector3.new(6, 24, 6), ground * spot, MARBLE, Enum.Material.Granite))
	end
	local center = CFrame.new(0, RIFT_HEIGHT, 0)
	for _, name in { "portal_a", "portal_b", "portal_c", "portal_disc", "portal_swirl" } do
		build(name, center, 1).Parent = rift
	end
	local core = decorative(ball(rift, "Core", 9, center, "BDB08F"))
	core.Material = Enum.Material.Neon
	local light = Instance.new("PointLight")
	light.Color = Color3.fromHex("B388FF")
	light.Range = 60
	light.Brightness = 1
	light.Parent = core
	local vortex = Instance.new("ParticleEmitter")
	vortex.Name = "Vortex"
	vortex.Texture = "rbxasset://textures/particles/forcefield_vortex_main.dds"
	vortex.Color = ColorSequence.new(Color3.fromHex("E6CCFF"), Color3.fromHex("39E6FF"))
	vortex.LightEmission = 0.25
	vortex.LightInfluence = 0
	vortex.Size = NumberSequence.new(52, 12)
	vortex.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.6),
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
	sparks.LightEmission = 0.35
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

	-- Sopra, più piccolo, il Portale del Futuro: stessi pezzi, altri colori.
	local future = Instance.new("Model")
	future.Name = "Future"
	local own = Meshes.models.ahead_a ~= nil
	local high = CFrame.new(0, FUTURE_HEIGHT, 0)
	for _, name in { "a", "b", "c", "disc", "swirl" } do
		local piece = build(`{if own then "ahead" else "portal"}_{name}`, high, FUTURE_SCALE)
		piece.Name = `portal_{name}`
		for _, block in if own then {} else piece:GetChildren() do
			local stone = block :: BasePart
			local hue, depth, value = stone.Color:ToHSV()
			stone.Color = if name == "disc"
				then Color3.fromHSV(0.5, 0.9, value)
				else Color3.fromHSV(if hue < 0.2 then 0.5 else 0.88, depth, value)
		end
		piece.Parent = future
	end
	local heart = core:Clone()
	heart.Color = Color3.fromHex("7DF9FF")
	heart.Size *= FUTURE_SCALE
	heart.CFrame = high
	for _, item in heart:GetDescendants() do
		if item:IsA("ParticleEmitter") then
			item.Color = ColorSequence.new(Color3.fromHex("8CFBFF"), Color3.fromHex("FF7AE0"))
			item.Size = NumberSequence.new(52 * FUTURE_SCALE, 12 * FUTURE_SCALE)
			item.RotSpeed = NumberRange.new(90, 160)
		elseif item:IsA("PointLight") then
			item.Color = Color3.fromHex("5FF3FF")
		end
	end
	heart.Parent = future
	future.PrimaryPart = heart
	future.Parent = parent
end

-- Le epoche del futuro stanno in alto: un'isola di pietra che galleggia, con la sua scena sopra.
local function buildSkyland(map: Instance, info: Config.Era, around: CFrame, scene: boolean)
	local ground = around * CFrame.new(0, SKY, SCENES + 60) * CFrame.Angles(0, math.pi, 0)
	local color = Color3.fromHex(info.color)
	for step = 0, 4 do -- si restringe verso il basso
		local shade = color:Lerp(Color3.new(), 0.15 + step * 0.12)
		local slab = disc(
			map,
			"Skyland",
			112 - step * 22,
			12,
			ground * CFrame.new(0, -6 - step * 11, 0),
			shade,
			if step % 2 == 0 then Enum.Material.Granite else Enum.Material.Marble
		)
		decorative(slab)
	end
	decorative(
		disc(
			map,
			"Skyland",
			104,
			2,
			ground * CFrame.new(0, 1, 0),
			color:Lerp(Color3.new(1, 1, 1), 0.3),
			Enum.Material.Marble
		)
	)
	if scene then
		local view = build(`era_{info.id}`, ground * CFrame.new(0, 2, 0), SCENE_SCALE)
		for _, piece in view:GetChildren() do
			(piece :: BasePart).CastShadow = false
		end
		view.Parent = map
	end
end

function World.avatar(id: number): Model
	return Players:CreateHumanoidModelFromUserIdAsync(id)
end

function World.monument(map: Instance, frame: CFrame, id: number)
	local avatar: Model?
	for attempt = 1, 3 do
		local ok, model = pcall(World.avatar, id)
		if ok and model then
			avatar = model
			break
		end
		if attempt < 3 then
			task.wait(attempt * 2)
		end
	end
	if not avatar then
		return
	end
	local statue = avatar
	statue.Name = "Creator"
	for _, item in statue:GetDescendants() do
		if item:IsA("LuaSourceContainer") or item:IsA("Sound") or item:IsA("BodyMover") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.CanCollide, item.CanTouch, item.CanQuery = false, false, false
			item.Anchored = item.Name == "HumanoidRootPart"
		elseif item:IsA("Humanoid") then
			item.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			item.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			item.EvaluateStateMachine = false
		elseif item:IsA("Motor6D") and (item.Name == "Right Shoulder" or item.Name == "RightShoulder") then
			item.C0 = CFrame.new(item.C0.Position) * CFrame.Angles(0.4, 0, 2.45) * item.C0.Rotation
		end
	end
	-- Solo in Workspace si assestano le saldature degli accessori.
	statue:PivotTo(frame * CFrame.new(0, -100, 0))
	statue.Parent = map
	task.wait(0.3)
	for _, item in statue:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored = true
			item.CanCollide, item.CanTouch, item.CanQuery = false, false, false
		end
	end
	statue:ScaleTo(statue:GetScale() * 11 / statue:GetExtentsSize().Y)
	local center, size = statue:GetBoundingBox()
	local feet = statue:GetPivot().Y - center.Y + size.Y / 2
	statue:PivotTo(frame * CFrame.new(0, 2.6 + feet, 0))
	if not prop(map, "owner_plinth", frame * CFrame.Angles(0, math.pi, 0), 1) then
		disc(map, "Base", 6.5, 2.4, frame * CFrame.new(0, 1.2, 0), NIGHT)
		disc(map, "Rim", 6.5, 0.2, frame * CFrame.new(0, 2.5, 0), GOLD)
	end
	local plate =
		decorative(part(map, "CreatorPlate", Vector3.new(8, 2, 0.25), frame * CFrame.new(0, 1.3, -6.55), NIGHT))
	local gui = surface(plate, Enum.NormalId.Front, 160)
	gui.PixelsPerStud = 60
	label(gui, "THE CREATOR", 0.06, 0.36).TextColor3 = Color3.fromHex(GOLD)
	local name = label(gui, "", 0.42, 0.52)
	name.AutoLocalize = false
	local ok, infos = pcall(function()
		return UserService:GetUserInfosByUserIdsAsync({ id })
	end)
	if ok and infos[1] then
		name.Text = infos[1].DisplayName
	end
end

-- La piazza viva: tra un sentiero e l'altro torri, bancarelle e fontane; lampioni e lucine sui sentieri, alberi tra i musei.
local LEAVES = { "2FB344", "FF7EC3", "46C93A", "FFB02E", "9B6BFF", "1FBF8F" }
local SQUARE = { -- uno spiazzo sì e uno no la classifica globale, grande e a due facce: ogni museo ne ha una accanto
	{ name = "board", scale = 2 },
	{ name = "clocktower", scale = 1.25 },
	{ name = "board", scale = 2 },
	{ name = "stall", scale = 1.7 },
	{ name = "board", scale = 2 },
	{ name = "fountain", scale = 1.6 },
}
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
		if star.name == "stall" and game.CreatorId > 0 and Owner.is({ UserId = game.CreatorId }) then
			task.spawn(World.monument, map, between * CFrame.new(10, 0.1, 77), game.CreatorId)
		end
		if star.name == "clocktower" and #Config.updates > 0 then -- senza aggiornamenti in elenco, niente tabellone
			ranking(map, between * CFrame.new(0, 0, 77) * inward, 1.5, "updates")
		end
		if star.name == "board" then
			ranking(map, between * CFrame.new(0, 0, 96) * inward, star.scale, "global", "week")
		else
			prop(map, star.name, between * CFrame.new(0, 0, 96) * inward, star.scale, color)
		end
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
	part(map, "Ground", Vector3.new(1400, 4, 1400), CFrame.new(0, -2, 0), "3FBF1F", Enum.Material.Grass)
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
		local ahead = Rules.isAhead(index)
		local count = if ahead then #Config.eras - Config.past else Config.past
		local around = CFrame.Angles(0, (index - Rules.before(ahead) - 0.5) * 2 * math.pi / count, 0)
		local base = around * CFrame.new(0, 0, ISLANDS) * CFrame.Angles(0, math.pi, 0)
		local color = Color3.fromHex(info.color)
		local scene = Meshes.models[`era_{info.id}`] ~= nil
		if ahead then
			buildSkyland(map, info, around, scene)
			continue
		end
		local radius, center =
			if scene then math.min(138, math.pi * SCENES / count - 1) else 82,
			base * CFrame.new(0, 0, if scene then ISLANDS - SCENES else 0)
		disc(
			map,
			"Island",
			radius,
			5,
			center * CFrame.new(0, 2.5, 0),
			color:Lerp(Color3.new(), 0.2),
			Enum.Material.Sand
		).CastShadow =
			false
		disc(
			map,
			"Island",
			radius - 8,
			7,
			center * CFrame.new(0, 3.5, 0),
			color:Lerp(Color3.new(1, 1, 1), 0.25),
			Enum.Material.Grass
		).CastShadow =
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
		part(map, "Path", Vector3.new(24, 0.6, 56), path * CFrame.new(0, 0.1, 92), GOLD, Enum.Material.Cobblestone)
		part(map, "Path", Vector3.new(20, 0.8, 56), path * CFrame.new(0, 0.1, 92), CREAM, Enum.Material.Sand)
	end
	buildSquare(map)
	for step = 1, 24 do -- colline oltre i monumenti
		local size = 130 + step % 4 * 40
		local hill = CFrame.Angles(0, step * math.pi / 12, 0) * CFrame.new(0, -size * 0.22, ISLANDS + 230)
		decorative(ball(map, "Hill", size, hill, if step % 2 == 0 then "4FBF3A" else "63D047", Enum.Material.Grass))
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

-- Il posto di un reperto mostra ciò che c'è nel salvataggio. Senza `find` resta vuoto.
function World.place(plot: Plot, key: string, find: Rules.Find?)
	plot.finds:SetAttribute(key, if find then Hall.write(find) else nil)
end

-- Chi sta nel recinto: chiavi dei reperti, separate da virgole. Taglia e segno si leggono in "Finds".
function World.setPen(plot: Plot, keys: { string })
	plot.pen:SetAttribute("Keys", table.concat(keys, ","))
end

function World.setIncome(plot: Plot, text: string)
	for _, income in plot.incomes do
		income.Text = text
	end
end

-- La pedana di lancio di un VIP è d'oro.
function World.setRoyal(plot: Plot, on: boolean)
	(plot.model:FindFirstChild("LaunchDisc") :: BasePart).Color = Color3.fromHex(if on then "FFC21A" else "1FB6E0");
	(plot.model:FindFirstChild("LaunchRim") :: BasePart).Color = if on
		then Color3.fromHex("9B4DFF")
		else Color3.fromHex(GOLD)
end

function World.clear(plot: Plot)
	plot.model:SetAttribute("Star", nil)
	World.setPen(plot, {})
	for key in plot.finds:GetAttributes() do
		plot.finds:SetAttribute(key, nil)
	end
end

-- Chi sta visitando il museo (Rules.writeVisit), o nil. Lo fanno camminare i client.
function World.setVisit(plot: Plot, line: string?)
	plot.model:SetAttribute("Visit", line)
end

function World.setOwner(plot: Plot, owner: Player?, rebirths: number?, paradoxes: number?)
	plot.owner = owner
	plot.model:SetAttribute("Owner", if owner then owner.UserId else nil)
	local stars = (if paradoxes and paradoxes > 0 then ` ♾️{paradoxes}` else "")
		.. if rebirths and rebirths > 0 then ` ⭐{rebirths}` else ""
	for _, name in plot.names do
		name.Text = if owner then `{owner.DisplayName}'s Museum{stars}` else "FREE MUSEUM"
	end
	if not owner then
		World.setIncome(plot, "")
		World.setVisit(plot, nil)
		World.setRoyal(plot, false)
		World.clear(plot)
	end
	grow(plot, rebirths or 0, paradoxes or 0)
end

return World
