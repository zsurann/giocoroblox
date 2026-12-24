--!strict
-- Trasforma un elenco di pezzi (Artifacts) in un Model ancorato, con il perno a terra.

local Artifacts = require("./Artifacts")

local MATERIALS: { [string]: Enum.Material } = {
	Fabric = Enum.Material.Fabric,
	Glass = Enum.Material.Glass,
	Ice = Enum.Material.Ice,
	Metal = Enum.Material.Metal,
	Neon = Enum.Material.Neon,
	Sand = Enum.Material.Sand,
	Slate = Enum.Material.Slate,
	Wood = Enum.Material.Wood,
}

-- I segni del tempo rifanno il reperto in un'altra materia. L'indice è quello di Config.marks.
local LOOKS: { [number]: (Color3, number) -> (Color3, Enum.Material, number) } = {
	[2] = function(color)
		return color:Lerp(Color3.fromHex("FF9A1F"), 0.72), Enum.Material.Glass, 0
	end,
	[3] = function(color)
		return color:Lerp(Color3.fromHex("8FF0FF"), 0.8), Enum.Material.Glass, 0.25
	end,
	[4] = function(_, index)
		local hue = Color3.fromHex(({ "2B1470", "A94DFF", "FF5DCB" })[index % 3 + 1])
		return hue, if index % 3 == 0 then Enum.Material.SmoothPlastic else Enum.Material.Neon, 0
	end,
	[5] = function(_, index)
		if index % 2 == 1 then
			return Color3.fromHex("0A0A14"), Enum.Material.SmoothPlastic, 0
		end
		return Color3.fromHSV(index * 0.19 % 1, 0.75, 1), Enum.Material.Neon, 0
	end,
}

local function build(pieces: { Artifacts.Piece }, origin: CFrame, scale: number, mark: number?): Model
	local model = Instance.new("Model")
	local look = LOOKS[mark or 1]
	for index, piece in pieces do
		local shape, sx, sy, sz, x, y, z, color, material, rx, ry, rz = unpack(piece, 1, 12)
		local part = if shape == "W" then Instance.new("WedgePart") else Instance.new("Part")
		local size = Vector3.new(sx, sy, sz) * scale
		local frame = CFrame.new(x * scale, y * scale, z * scale)
			* CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
		if shape == "S" then
			-- una Part a palla è solo rotonda: la mesh segue la taglia e permette gli ovali
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		elseif shape == "C" then
			(part :: Part).Shape = Enum.PartType.Cylinder
			size = Vector3.new(size.Y, size.X, size.Z) -- l'asse del cilindro Roblox è X
			frame *= CFrame.Angles(0, 0, math.rad(90))
		end
		part.Size = size
		part.CFrame = origin * frame
		part.Color = Color3.fromHex(color)
		part.Material = if material then MATERIALS[material] else Enum.Material.SmoothPlastic
		part.Transparency = if material == "Glass" then 0.45 else 0
		if look then
			part.Color, part.Material, part.Transparency = look(part.Color, index)
		end
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Parent = model
	end
	model.WorldPivot = origin
	return model
end

return build
