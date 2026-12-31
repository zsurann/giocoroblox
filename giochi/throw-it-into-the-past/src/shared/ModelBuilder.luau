--!strict
-- Monta un modello di Meshes, o una creatura fatta di due modelli: pezzi ancorati, tinti, con il perno a terra. I pezzi mobili li muove Alive, sul client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")

local Config = require("./Config")
local Meshes = require("./Meshes")
local Pets = require("./Pets")
local Palette = require("./Palette")
local Rules = require("./Rules")
local ScenePieces = require("./ScenePieces")
local glow = require("./Glow")
local vivid = require("./Vivid")

local SHADOW = 3.5 -- sotto questa misura un pezzo non fa ombra: su telefono conta

type Finish = { material: Enum.Material, reflectance: number, transparency: number }
local FINISHES: { [string]: Finish } = {
	Paint = { material = Enum.Material.SmoothPlastic, reflectance = 0, transparency = 0 },
	Metal = { material = Enum.Material.Metal, reflectance = 0.25, transparency = 0 },
	Gem = { material = Enum.Material.Glass, reflectance = 0.25, transparency = 0 },
	Glass = { material = Enum.Material.Glass, reflectance = 0.1, transparency = 0.6 },
	Neon = { material = Enum.Material.Neon, reflectance = 0, transparency = 0 },
}
FINISHES.Era = FINISHES.Paint

-- Ricolora tenendo i chiari e gli scuri dell'originale: il disegno resta leggibile.
local function brightness(color: Color3): number
	return color.R * 0.3 + color.G * 0.59 + color.B * 0.11
end
local function regrade(color: Color3, dark: string, middle: string, light: string): Color3
	local bright = brightness(color)
	if bright < 0.5 then
		return Color3.fromHex(dark):Lerp(Color3.fromHex(middle), bright * 2)
	end
	return Color3.fromHex(middle):Lerp(Color3.fromHex(light), bright * 2 - 1)
end

-- I segni del tempo rifanno il reperto in un'altra materia. L'indice è quello di Config.marks.
local LOOKS: { [number]: (Color3, number, string) -> (Color3, string) } = {
	[2] = function(color, _, kind)
		return regrade(color, "8A2B00", "FF9A1F", "FFE59A"):Lerp(color, 0.12), if kind == "Neon" then "Neon" else "Gem"
	end,
	[3] = function(color, _, kind)
		return regrade(color, "1B3FD0", "45CFFF", "F0FDFF"):Lerp(color, 0.15), if kind == "Neon" then "Neon" else "Gem"
	end,
	[4] = function(color, index, kind) -- notte viola con le parti di luce accese
		if kind == "Neon" or index % 4 == 0 then
			return Color3.fromHex(if index % 2 == 0 then "FF6AD5" else "7DF0FF"), "Neon"
		end
		return regrade(color, "1D0F66", "8A45FF", "F3CBFF"), "Metal"
	end,
	[5] = function(_, index)
		if index % 2 == 1 then
			return Color3.fromHex("0A0A14"), "Metal"
		end
		return Color3.fromHSV(index * 0.19 % 1, 0.75, 1), "Neon"
	end,
	[6] = function(color, index, kind) -- un sole nero: corpo d'ombra lucida, bordi di corona bianca e oro
		if kind == "Neon" or index % 3 == 0 then
			return Color3.fromHex(if index % 2 == 0 then "FFF6DC" else "FFB52E"), "Neon"
		end
		return regrade(color, "050409", "1E1730", "6B4A2A"), "Metal"
	end,
	[7] = function(color, _, kind) -- d'oro: solo per il museo, non è un segno dei reperti
		return regrade(color, "A8480A", "FFB21F", "FFE98F"), if kind == "Neon" then "Neon" else "Metal"
	end,
}

local folder: Instance?
if RunService:IsClient() then
	-- StarterPlayerScripts parte dopo la replica iniziale. Un pezzo opzionale
	-- assente non deve bloccare ogni modulo UI che importa il costruttore.
	folder = ReplicatedStorage:WaitForChild("Meshes")
end

local Builder = {}

-- Il pezzo `index` del modello, a grandezza 1 e nello spazio del modello. Se la mesh non c'è, un blocco della stessa misura.
function Builder.piece(name: string, index: number): BasePart
	folder = folder or ReplicatedStorage:FindFirstChild("Meshes")
	local source = folder and folder:FindFirstChild(`{name}_{index}`)
	if source then
		return source:Clone() :: BasePart
	end
	local data = Meshes.models[name][index]
	local block = Instance.new("Part")
	block.Name = `{name}_{index}`
	block.Size = Vector3.new(data[5], data[6], data[7])
	block.CFrame = CFrame.new(data[2], data[3], data[4])
	block.TopSurface = Enum.SurfaceType.Smooth
	block.Anchored = true
	block.CanCollide, block.CanTouch, block.CanQuery = false, false, false
	return block
end

-- Cifre, lettere e materie dei pet hanno texture trasparenti dove passa la tinta. TextureID ignora l'alfa e lì mostra nero:
-- serve una SurfaceAppearance Overlay, che in gioco non si può creare. Stanno già pronte in SceneSkins, una per texture.
local function overlay(part: BasePart, name: string)
	local skins = ReplicatedStorage.Shared:FindFirstChild("SceneSkins")
	local skin = skins and skins:FindFirstChild(name)
	if skin and part:IsA("MeshPart") then
		skin:Clone().Parent = part
	end
end

-- Un pezzo della scoperta (ScenePieces) a grandezza 1, con il pivot nell'origine del contratto.
function Builder.scenePiece(name: string): BasePart
	local data = assert(ScenePieces.pieces[name], name)
	folder = folder or ReplicatedStorage:FindFirstChild("Meshes")
	local source = folder and folder:FindFirstChild(`{name}_1`)
	local part: BasePart
	if source then
		part = source:Clone() :: BasePart
		overlay(part, data.group)
	else
		part = Instance.new("Part")
		part.Size = Vector3.new(data.size[1], data.size[2], data.size[3])
		part.CFrame = CFrame.new(data.center[1], data.center[2], data.center[3])
	end
	part.Name = name
	part.Material = Enum.Material.SmoothPlastic
	part.PivotOffset = part.CFrame:Inverse()
	part.Anchored, part.CastShadow = true, false
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	return part
end

-- Scarica mesh e texture dei gruppi e aspetta che ci siano. Un pezzo per gruppo resta parcheggiato lontano nel mondo:
-- scaricare non basta, la texture arriva alla scheda video solo quando un pezzo in scena la usa (se no per 1-2 s è nera).
local parked: { [string]: boolean } = {}
function Builder.fetchScenes(groups: { string })
	folder = folder or ReplicatedStorage:FindFirstChild("Meshes")
	local list = {}
	for name, data in ScenePieces.pieces do
		local source = table.find(groups, data.group) and folder and folder:FindFirstChild(`{name}_1`)
		if source then
			table.insert(list, source)
			if not parked[data.group] then
				parked[data.group] = true
				local sample = Builder.scenePiece(name)
				sample.Name = "Warm"
				sample.CFrame = CFrame.new(0, 3000, 0)
				sample.Parent = workspace
			end
		end
	end
	if #list > 0 then
		ContentProvider:PreloadAsync(list)
	end
end
function Builder.warmScene(group: string)
	task.spawn(Builder.fetchScenes, { group })
end

-- In sottofondo, un gruppo alla volta: tutto ciò che resta delle scoperte, poi un pezzo per ogni pet.
function Builder.warmRest()
	for rank = 2, 6 do
		Builder.fetchScenes({ `capsule_{rank}`, `world_{rank}` })
	end
	for _, pal in Config.pals do
		local name = `pet_{pal.id}`
		if Meshes.models[name] and not parked[name] then
			parked[name] = true
			local sample = Builder.piece(name, 1)
			sample.Name, sample.CFrame, sample.Parent = "Warm", CFrame.new(0, 3000, 0), workspace
			ContentProvider:PreloadAsync({ sample })
		end
	end
end

function Builder.finish(part: BasePart, kind: string, color: Color3)
	local finish = FINISHES[kind]
	part.Color = if kind == "Neon" then glow(color) else color
	part.Material, part.Reflectance, part.Transparency = finish.material, finish.reflectance, finish.transparency
end

-- Un muso resta leggibile in ogni materia: occhi, bocca e riflessi non si ricolorano. Sui corpi neri si scambiano.
local function face(color: Color3, mark: number, size: Vector3): Color3?
	local bright = brightness(color)
	if bright < 0.16 then
		return if mark >= 5 then Color3.new(1, 1, 1) else color
	elseif bright > 0.97 and math.max(size.X, size.Y) < 1.6 then
		return if mark >= 5 then Color3.fromHex("17132B") else color
	end
	return nil
end

-- Aggiunge a `model` i pezzi di `name`. `tint` è il colore dei pezzi senza colore proprio (tetti, stendardi, schegge).
local function assemble(
	model: Model,
	name: string,
	origin: CFrame,
	scale: number,
	mark: number,
	tint: Color3?,
	alive: boolean?
)
	local look = LOOKS[mark]
	for index, data in Meshes.models[name] do
		local part = Builder.piece(name, index)
		local kind, hex = string.match(data[1], "(%a+):(%x+)")
		assert(kind and hex)
		local color = if kind == "Era" and tint then tint else vivid(Color3.fromHex(hex))
		if look and kind ~= "Glass" then
			local kept = if alive and kind ~= "Neon" then face(color, mark, part.Size) else nil
			if kept then
				color = kept
			else
				color, kind = look(color, index, kind)
			end
		end
		local hash = index * 2654435761 % 2147483647
		for position = 1, #hex do
			hash = (hash * 31 + string.byte(hex, position)) % 2147483647
		end
		if kind == "Paint" or kind == "Metal" or kind == "Era" then
			-- Variazione tonale deterministica per pezzo (±12%): senza texture
			-- caricate, le superfici piatte non si leggono come una lastra unica.
			local factor = 0.88 + (hash % 13) * 0.02
			color =
				Color3.new(math.min(1, color.R * factor), math.min(1, color.G * factor), math.min(1, color.B * factor))
		end
		Builder.finish(part, kind, color)
		if kind == "Metal" then
			part.Reflectance = 0.04 + (hash % 3) * 0.03 -- lucido dipinto, non a specchio
			Palette.skin(part)
		elseif kind == "Paint" and Palette.KIT[hex] then
			Palette.skin(part, Palette.KIT[hex])
		end
		local rest = part.CFrame
		part.Size *= scale
		part.CFrame = origin * (CFrame.new(rest.Position * scale) * rest.Rotation)
		part.CastShadow = kind ~= "Glass" and math.max(part.Size.X, part.Size.Y, part.Size.Z) > SHADOW
		part.Parent = model
	end
end

function Builder.build(name: string, origin: CFrame, scale: number, mark: number?, tint: Color3?): Model
	local model = Instance.new("Model")
	model.Name = name
	assemble(model, name, origin, scale, mark or 1, tint)
	model.WorldPivot = origin
	model:SetAttribute("Look", name)
	model:SetAttribute("Scale", scale)
	model:SetAttribute("Pieces", #model:GetChildren()) -- il client aspetta che siano arrivati tutti
	return model
end

-- Quanto è largo, alto e da dove parte un modello, a grandezza 1.
type Bounds = { wide: number, tall: number, low: number }
local measured: { [string]: Bounds } = {}
local function measure(name: string): Bounds
	local known = measured[name]
	if known then
		return known
	end
	local low: Vector3, high: Vector3 = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, data in Meshes.models[name] do
		local center, half = Vector3.new(data[2], data[3], data[4]), Vector3.new(data[5], data[6], data[7]) / 2
		low, high = low:Min(center - half) :: Vector3, high:Max(center + half) :: Vector3
	end
	local size: Vector3 = high - low
	local bounds = { wide = math.max(size.X, size.Z), tall = size.Y, low = low.Y }
	measured[name] = bounds
	return bounds
end

-- Il pet fatto in Blender, se ha il numero ed è arrivato tutto; altrimenti resta quello vecchio.
local function pet(id: string): Pets.Pet?
	local info = Pets[id]
	if not info or info.id <= 0 or not Meshes.models[`pet_{id}`] then
		return nil
	end
	folder = folder or ReplicatedStorage:FindFirstChild("Meshes")
	for index in info.pieces do
		if not (folder and folder:FindFirstChild(`pet_{id}_{index}`)) then
			return nil
		end
	end
	return info
end

-- Le materie dei pet: la tinta passa dove la seconda texture è trasparente (Pets.tints: 1 chiara, 2 Paradox, 3 Eclipse).
type Skin = {
	tint: number,
	color: string,
	reflectance: number?,
	neon: { string }?,
	light: string?,
}
local SKINS: { [number]: Skin } = {
	[2] = { tint = 1, color = "FF9A1F", reflectance = 0.15 }, -- mai trasparenti: la tinta (Overlay) si spegne e restano neri
	[3] = { tint = 1, color = "55D6FF", reflectance = 0.3 },
	[4] = { tint = 1, color = "8A45FF", light = "B060FF" },
	[5] = { tint = 2, color = "1B1730", neon = { "FF3D9A", "3DF0FF" } }, -- nero, con ali e coda al neon
	[6] = { tint = 3, color = "17121F", reflectance = 0.1, neon = { "FFC43D" }, light = "FFB52E" }, -- sole nero, corona d'oro
	[7] = { tint = 1, color = "FFB21F", reflectance = 0.25 },
}
local APPENDAGES = { "ala", "pinna", "coda", "extra" } -- nelle materie nere si accendono

local function dress(part: BasePart, id: string, index: number, data: { any }, skin: Skin?)
	local kind, hex = string.match(data[1], "(%a+):(%x+)")
	assert(kind and hex)
	part.Color, part.Material = Color3.new(1, 1, 1), Enum.Material.SmoothPlastic
	local name = Pets[id].names[index] or ""
	local glows: string? = if kind == "Neon" then hex else nil
	local accent: string? = nil -- ali e coda: colore acceso, ma con la texture (il Neon le farebbe piatte)
	if skin and skin.neon then
		for order, prefix in APPENDAGES do
			if string.find(name, prefix, 1, true) == 1 then
				local lit = skin.neon[order % #skin.neon + 1]
				if glows then
					glows = lit
				else
					accent = lit
				end
			end
		end
	end
	local mesh = if part:IsA("MeshPart") then part else nil
	if glows then
		if mesh then
			mesh.TextureID = ""
			local surface = mesh:FindFirstChildOfClass("SurfaceAppearance")
			if surface then
				surface:Destroy()
			end
		end
		Builder.finish(part, "Neon", Color3.fromHex(glows))
		return
	end
	if not skin then
		return
	end
	part.Color = Color3.fromHex(accent or skin.color)
	part.Reflectance = skin.reflectance or 0
	local source = folder and folder:FindFirstChild(`pet_{id}_tint_{skin.tint}`)
	if mesh and source and source:IsA("MeshPart") then
		mesh.TextureID = source.TextureID
		overlay(mesh, `{id}_{skin.tint}`)
	end
end

-- Un pet di Blender da solo, senza reperto: il premio della ruota, che non è di nessuna epoca.
function Builder.pet(id: string): Model
	local model = Instance.new("Model")
	for index, data in Meshes.models[`pet_{id}`] do
		local part = Builder.piece(`pet_{id}`, index)
		dress(part, id, index, data, nil)
		part.Parent = model
	end
	return model
end

-- Una creatura del tempo: l'animale della sua epoca che porta il reperto da cui è nato, fatti della stessa materia.
-- A grandezza 1 è alta quanto un reperto. Alive legge gli attributi e muove tutti e due.
local BODY, LOAD = 1.6, 1.9 -- grandezza dell'animale, altezza massima di ciò che porta
-- `far`: aggiunge la versione in un pezzo solo, che Alive mostra da lontano al posto dei pezzi.
function Builder.creature(key: string, origin: CFrame, scale: number, mark: number?, far: boolean?): Model
	local _, era = Rules.parse(key)
	local pal = Config.pals[era or 1]
	local new = pet(pal.id)
	local body = if new then `pet_{pal.id}` else `pal_{pal.id}`
	local animal, relic = measure(body), measure(key)
	local small = math.min(pal.seat[3] * animal.wide / relic.wide, LOAD / relic.tall)
	local height, ahead = pal.seat[1], pal.seat[2]
	if new then
		height, ahead = new.seat[1], new.seat[2]
	end
	local seat = Vector3.new(0, height - relic.low * small, ahead)
	local model = Instance.new("Model")
	model.Name = key
	if new then
		local skin = SKINS[mark or 1]
		local function add(name: string, index: number, data: { any })
			local part = Builder.piece(name, index)
			dress(part, pal.id, index, data, skin)
			local rest = part.CFrame
			part.Size *= scale * BODY
			part.CFrame = origin * (CFrame.new(rest.Position * scale * BODY) * rest.Rotation)
			part.CastShadow = math.max(part.Size.X, part.Size.Y, part.Size.Z) > SHADOW
			part.Parent = model
		end
		for index, data in Meshes.models[body] do
			add(body, index, data)
		end
		if far and new.far and folder and folder:FindFirstChild(`{body}_far_1`) then
			add(`{body}_far`, 1, new.far)
		end
		if skin and skin.light then
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness = Color3.fromHex(skin.light), 10 + 4 * scale, 2
			light.Parent = model:FindFirstChild(`{body}_1`)
		end
		model:SetAttribute("Pet", pal.id)
	else
		assemble(model, body, origin, scale * BODY, mark or 1, nil, true)
	end
	assemble(model, key, origin * CFrame.new(seat * scale * BODY), scale * BODY * small, mark or 1)
	model.WorldPivot = origin
	model:SetAttribute("Look", body)
	model:SetAttribute("Scale", scale * BODY)
	model:SetAttribute("Held", key)
	model:SetAttribute("HeldAt", seat)
	model:SetAttribute("HeldScale", small)
	model:SetAttribute("Pieces", #model:GetChildren())
	return model
end

return Builder
