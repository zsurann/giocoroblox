--!strict
-- La tavolozza del gioco, parente di quella dei pet: viola, azzurro, rosa, oro, panna, ombre viola-blu e mai grigie.
-- Mondo, portale e finestre prendono i colori da qui; le materie dipinte (art/texture) passano da `skin`.

local MaterialService = game:GetService("MaterialService")

local Palette = {
	INK = "1B1433", -- i contorni
	DARK = "241D4F", -- il fondo delle finestre
	NIGHT = "3B2A9E",
	VIOLET = "8B3FE0",
	LILAC = "8E6BFF",
	BLUE = "1C8FE3",
	TEAL = "0FA899",
	PINK = "FF4D8D",
	RED = "E5383B",
	ORANGE = "FF9A1A",
	GOLD = "FFC72E",
	CREAM = "FFEBB0",
	SNOW = "F6F0FF",
	GRASS = "4FD63C",
	MOWN = "74EE48",
	SAND = "FFD56E",
	PAVING = "FFE29A",
	WATER = "2FD0FF",
	DEEP = "1C8CF5",
	MEADOW = "1FAE78", -- il prato lontano, un gradino sotto
}

-- Le tinte dei modelli (art/kit.mjs) che hanno una materia dipinta.
Palette.KIT = {
	["7A3E1C"] = Enum.Material.WoodPlanks,
	["B0713A"] = Enum.Material.WoodPlanks,
	["914427"] = Enum.Material.WoodPlanks,
	["8D8798"] = Enum.Material.Slate,
	["33283A"] = Enum.Material.Slate,
	["F6EFE6"] = Enum.Material.Marble,
	["F2CB82"] = Enum.Material.Sand,
	["F4FAFF"] = Enum.Material.Snow,
} :: { [string]: Enum.Material }

-- Di che cosa è fatto il suolo di ogni epoca; dove manca, erba.
Palette.GROUND = {
	space = Enum.Material.Slate,
	lava = Enum.Material.Slate,
	ice = Enum.Material.Snow,
	atlantis = Enum.Material.Sand,
	pharaoh = Enum.Material.Sand,
	neon = Enum.Material.Marble,
	robot = Enum.Material.Marble,
	mars = Enum.Material.Sand,
	["end"] = Enum.Material.Marble,
} :: { [string]: Enum.Material }

-- La materia dipinta al posto di quella di serie. Senza le texture caricate non cambia nulla.
function Palette.skin(part: BasePart, material: Enum.Material?, variant: string?)
	local kind = material or part.Material
	local name = `TIITP_{variant or kind.Name}`
	local found = MaterialService:FindFirstChild(name) :: MaterialVariant?
	if found then -- la materia è quella su cui è dipinta la variante: con un'altra Roblox la scarta
		part.Material, part.MaterialVariant = found.BaseMaterial, name
	end
end

return Palette
