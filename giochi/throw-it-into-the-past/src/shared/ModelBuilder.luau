--!strict
-- Monta un modello di Meshes: pezzi ancorati, tinti, con il perno a terra. I pezzi mobili li muove Alive, sul client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Meshes = require("./Meshes")
local glow = require("./Glow")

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
local function regrade(color: Color3, dark: string, middle: string, light: string): Color3
	local bright = color.R * 0.3 + color.G * 0.59 + color.B * 0.11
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

function Builder.finish(part: BasePart, kind: string, color: Color3)
	local finish = FINISHES[kind]
	part.Color = if kind == "Neon" then glow(color) else color
	part.Material, part.Reflectance, part.Transparency = finish.material, finish.reflectance, finish.transparency
end

-- `tint` è il colore dei pezzi senza colore proprio (tetti, stendardi, schegge).
function Builder.build(name: string, origin: CFrame, scale: number, mark: number?, tint: Color3?): Model
	local model = Instance.new("Model")
	model.Name = name
	local look = LOOKS[mark or 1]
	for index, data in Meshes.models[name] do
		local part = Builder.piece(name, index)
		local kind, hex = string.match(data[1], "(%a+):(%x+)")
		assert(kind and hex)
		local color = if kind == "Era" and tint then tint else Color3.fromHex(hex)
		if look and kind ~= "Glass" then
			color, kind = look(color, index, kind)
		end
		Builder.finish(part, kind, color)
		local rest = part.CFrame
		part.Size *= scale
		part.CFrame = origin * (CFrame.new(rest.Position * scale) * rest.Rotation)
		part.CastShadow = kind ~= "Glass" and math.max(part.Size.X, part.Size.Y, part.Size.Z) > SHADOW
		part.Parent = model
	end
	model.WorldPivot = origin
	model:SetAttribute("Look", name)
	model:SetAttribute("Scale", scale)
	model:SetAttribute("Pieces", #model:GetChildren()) -- il client aspetta che siano arrivati tutti
	return model
end

return Builder
