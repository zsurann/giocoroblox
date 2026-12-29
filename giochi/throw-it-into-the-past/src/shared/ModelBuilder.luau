--!strict
-- Monta un modello di Meshes, o una creatura fatta di due modelli: pezzi ancorati, tinti, con il perno a terra. I pezzi mobili li muove Alive, sul client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require("./Config")
local Meshes = require("./Meshes")
local Rules = require("./Rules")
local glow = require("./Glow")
local vivid = require("./Vivid")

local SHADOW = 3.5 -- sotto questa misura un pezzo non fa ombra: su telefono conta

type Finish = { material: Enum.Material, reflectance: number, transparency: number }
local FINISHES: { [string]: Finish } = {
	Paint = { material = Enum.Material.SmoothPlastic, reflectance = 0, transparency = 0 },
	Metal = { material = Enum.Material.SmoothPlastic, reflectance = 0.18, transparency = 0 },
	Gem = { material = Enum.Material.Glass, reflectance = 0.12, transparency = 0 },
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
	local new = ReplicatedStorage:WaitForChild("Meshes")
	local deadline = os.clock() + 20
	while #new:GetChildren() < ((new:GetAttribute("Count") or 0) :: number) and os.clock() < deadline do
		task.wait()
	end
	folder = new
end

local Builder = {}
local Hatchlings = require("./Hatchlings")

function Builder.parts(name: string): { Meshes.Piece }
	return Hatchlings[name] or Meshes.models[name]
end

-- Il pezzo `index` del modello, a grandezza 1 e nello spazio del modello. Se la mesh non c'è, un blocco della stessa misura.
function Builder.piece(name: string, index: number): BasePart
	folder = folder or ReplicatedStorage:FindFirstChild("Meshes")
	local source = folder and folder:FindFirstChild(`{name}_{index}`)
	if source then
		return source:Clone() :: BasePart
	end
	local data = Builder.parts(name)[index]
	local block = Instance.new("Part")
	block.Name = `{name}_{index}`
	block.Size = Vector3.new(data[5], data[6], data[7])
	block.CFrame = CFrame.new(data[2], data[3], data[4])
	if data[11] then
		if data[11] == "disc" then
			block.Shape = Enum.PartType.Cylinder
			block.Size = Vector3.new(data[6], data[5], data[7])
			block.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
		else
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = block
			block.CFrame *= CFrame.Angles(math.rad(data[10]), 0, math.rad(data[9]))
		end
	end
	block.TopSurface = Enum.SurfaceType.Smooth
	block.Anchored = true
	block.CanCollide, block.CanTouch, block.CanQuery = false, false, false
	return block
end

function Builder.finish(part: BasePart, kind: string, color: Color3)
	local finish = FINISHES[kind]
	part.Color = if kind == "Neon" then glow(color) else color
	part.Material, part.Reflectance, part.Transparency = finish.material, finish.reflectance, finish.transparency
end

-- Una stessa tinta ha lo stesso trattamento su entrambi i lati del corpo,
-- anche per Paradox e Cosmic che di solito alternano i colori per indice.
local function petTint(kind: string, hex: string): number
	if kind == "Neon" then
		return 2
	end
	if kind == "Metal" then
		return 4
	end
	if hex == "FFF1D6" then
		return 6
	end
	return 1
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
	for index, data in Builder.parts(name) do
		local part = Builder.piece(name, index)
		local kind, hex = string.match(data[1], "(%a+):(%x+)")
		assert(kind and hex)
		local color = if kind == "Era" and tint then tint else vivid(Color3.fromHex(hex))
		if look and kind ~= "Glass" then
			if alive and (hex == "20183C" or hex == "FFFFFF") then
				-- Inverti pupille e riflessi sui corpi scuri.
				if mark >= 5 then
					color = Color3.fromHex(if hex == "20183C" then "FFFFFF" else "17132B")
				end
			else
				color, kind = look(color, if alive then petTint(kind, hex) else index, kind)
			end
		end
		Builder.finish(part, kind, color)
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
	for _, data in Builder.parts(name) do
		local center, half = Vector3.new(data[2], data[3], data[4]), Vector3.new(data[5], data[6], data[7]) / 2
		low, high = low:Min(center - half) :: Vector3, high:Max(center + half) :: Vector3
	end
	local size: Vector3 = high - low
	local bounds = { wide = math.max(size.X, size.Z), tall = size.Y, low = low.Y }
	measured[name] = bounds
	return bounds
end

-- Una creatura del tempo: l'animale della sua epoca che porta il reperto da cui è nato, fatti della stessa materia.
-- A grandezza 1 è alta quanto un reperto. Alive legge gli attributi e muove tutti e due.
local BODY, LOAD = 1.6, 1.9 -- grandezza dell'animale, altezza massima di ciò che porta
function Builder.creature(key: string, origin: CFrame, scale: number, mark: number?): Model
	local _, era = Rules.parse(key)
	local pal = Config.pals[era or 1]
	local body = `hatch_{pal.id}`
	local relic = measure(key)
	local small = math.min(2.1 / relic.wide, LOAD / relic.tall)
	local seat = Vector3.new(0, 3.145 - relic.low * small, 0)
	local model = Instance.new("Model")
	model.Name = key
	assemble(model, body, origin, scale * BODY, mark or 1, nil, true)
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
