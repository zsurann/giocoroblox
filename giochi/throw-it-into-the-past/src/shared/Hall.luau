--!strict
-- La pianta del museo, uguale per server e client: dove stanno piani, posti, ascensore, fucina e capsula.
-- Il primo piano è all'aperto e lo costruisce il server: è il recinto delle creature. Sotto terra c'è la collezione, un reperto per
-- piedistallo, e la costruisce ogni client per sé (Strata).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Palette = require(ReplicatedStorage.Shared.Palette)

local FLOOR = "D9CFE4" -- marmo in penombra: un pavimento bianco abbaglia
local PITCH = 14 -- distanza tra due posti
local ERAS, COLUMNS = Config.museum.eras, Config.museum.columns
local BANKS = math.ceil(#Config.objects / COLUMNS) -- file di posti per epoca

local Hall = {
	PITCH = PITCH,
	ROWS = 8, -- campate del colonnato, a terra
	DEEP = ERAS * BANKS, -- file di posti, sotto terra
	WIDTH = PITCH * COLUMNS,
	DEPTH = PITCH * 8,
	DECK = 26, -- la pedana di lancio
	RADIUS = 116, -- dal centro della mappa al bordo del museo
	FLOORS = 1 + math.ceil(#Config.eras / ERAS),
	DROP = 36, -- da un piano a quello sotto
	HEIGHT = 30, -- dal pavimento al soffitto, sotto terra
	SIDE = 70, -- mezza larghezza delle sale sotto terra
	PAD = 1.9, -- altezza dei posti dal pavimento
	GOLD = "FFC629",
	MARBLE = "FBF7FF",
}
Hall.GATE = -Hall.DEPTH / 2 - 6 -- l'ingresso dalla piazza
-- le sale sotto terra: più lunghe del recinto, fin sotto l'ascensore
Hall.FRONT, Hall.BACK = Hall.DEPTH / 2 - Hall.DEEP * PITCH - 6, Hall.DEPTH / 2 + 50
-- Il recinto, visto dal centro del museo: mezza larghezza e mezza profondità (sette e undici cordoni da museo), l'erba, il nido
-- dove si schiudono le creature nuove, e ciò a cui girano attorno (x, z, raggio).
Hall.PEN = Vector3.new(45.5, 0, 38.5)
Hall.GRASS = 1.35
Hall.NEST = CFrame.new(0, 1.75, 23)
Hall.NOOKS = {
	Vector3.new(0, -25, 7.5), -- la clessidra di marmo
	Vector3.new(-27, 2, 11), -- lo stagno
	Vector3.new(-24, -28, 6),
	Vector3.new(24, -28, 6), -- le tane
	Vector3.new(38, -8, 5.5),
	Vector3.new(37, 31, 4),
	Vector3.new(41, 23, 3.5),
	Vector3.new(-40, 31, 4),
	Vector3.new(-41, -31, 5),
	Vector3.new(41, -31, 5),
}
-- Nel cortile dietro la pedana, lontano dalla camera di chi mira. L'ascensore si apre verso il museo.
Hall.LIFT = CFrame.new(-40, 0, Hall.DEPTH / 2 + 42) * CFrame.Angles(0, math.pi, 0)
Hall.FORGE = CFrame.new(40, 0, Hall.DEPTH / 2 + 42) * CFrame.Angles(0, math.pi, 0)
Hall.CAPSULE = CFrame.new(0, 0, Hall.DEPTH / 2 + 54) * CFrame.Angles(0, math.pi, 0)
Hall.DOCK = CFrame.new(-20, 0, Hall.DEPTH / 2 + 50) * CFrame.Angles(0, math.pi, 0) -- il molo delle Spedizioni
-- Le bancarelle tra il recinto e la pedana: guardano chi lancia. Davanti hanno il tappeto (dove si apre il negozio), sopra la merce.
Hall.STALLS = {
	hourglass = CFrame.new(-31, 1, Hall.DEPTH / 2 - 11),
	trail = CFrame.new(31, 1, Hall.DEPTH / 2 - 11),
}
Hall.STALL_PAD = Vector3.new(0, 0, 8.4)
Hall.STALL_SHOW = CFrame.new(0, 14.2, 0)

-- Il centro del museo numero `index`, a terra: -Z guarda lo squarcio.
function Hall.origin(index: number): CFrame
	return CFrame.Angles(0, (index - 1) * math.pi * 2 / Config.maxPlayers, 0)
		* CFrame.new(0, 0, Hall.RADIUS + Hall.DEPTH / 2)
end

function Hall.floorOf(era: number): number
	return (era - 1) // ERAS + 2
end

-- Il centro di un piano, a terra.
function Hall.floor(origin: CFrame, floor: number): CFrame
	return origin * CFrame.new(0, -Hall.DROP * (floor - 1), 0)
end

-- A che piano si è, dall'altezza.
function Hall.level(y: number): number
	return if y > -4 then 1 else math.clamp(math.ceil(-y / Hall.DROP) + 1, 1, Hall.FLOORS)
end

-- La profondità di una fila: le epoche recenti stanno in fondo, verso la pedana.
function Hall.row(row: number): number
	return Hall.DEPTH / 2 - (row - 0.5) * PITCH
end

function Hall.eraOfRow(floor: number, row: number): number
	return (floor - 2) * ERAS + (row - 1) // BANKS + 1
end

-- Dove si appoggia il piedistallo di un reperto.
function Hall.pad(origin: CFrame, objectIndex: number, era: number): CFrame
	local row = (era - 1) % ERAS * BANKS + (objectIndex - 1) // COLUMNS + 1
	local x = ((objectIndex - 1) % COLUMNS + 0.5) * PITCH - Hall.WIDTH / 2
	return Hall.floor(origin, Hall.floorOf(era)) * CFrame.new(x, Hall.PAD, Hall.row(row))
end

function Hall.part(
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	color: string | Color3,
	material: Enum.Material?
): Part
	local block = Instance.new("Part")
	block.Name = name
	block.Size = size
	block.CFrame = frame
	block.Color = if type(color) == "string" then Color3.fromHex(color) else color
	block.Material = material or Enum.Material.SmoothPlastic
	block.TopSurface = Enum.SurfaceType.Smooth
	block.Anchored = true
	Palette.skin(block)
	block.Parent = parent
	return block
end
local part = Hall.part

-- Un disco appoggiato: `frame` è il centro della sua altezza.
function Hall.disc(
	parent: Instance,
	name: string,
	radius: number,
	height: number,
	frame: CFrame,
	color: string | Color3,
	material: Enum.Material?
): Part
	local size = Vector3.new(height, radius * 2, radius * 2)
	local block = part(parent, name, size, frame * CFrame.Angles(0, 0, math.pi / 2), color, material)
	block.Shape = Enum.PartType.Cylinder
	return block
end

-- Solo per bellezza: niente ombre né collisioni, così pesa poco sul telefono.
function Hall.decorative(block: Part): Part
	block.CanCollide, block.CanTouch, block.CanQuery, block.CastShadow = false, false, false, false
	return block
end

-- Le mesh non hanno collisioni: dove si cammina, una sagoma invisibile e semplice le rende solide.
function Hall.solid(block: Part)
	block.Transparency, block.CastShadow = 1, false
end

function Hall.label(parent: Instance, text: string, y: number?, h: number?): TextLabel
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

function Hall.surface(block: BasePart, face: Enum.NormalId, distance: number): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.MaxDistance = distance -- sono centinaia: su telefono non vanno disegnati tutti
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 20
	gui.LightInfluence = 0
	gui.Parent = block
	return gui
end

-- Il pavimento di un piano: una fila per volta, con i posti e l'insegna di ogni epoca. `rest` prende fiato tra una fila e l'altra.
function Hall.lay(parent: Instance, origin: CFrame, floor: number, rest: (() -> ())?)
	local ground = Hall.floor(origin, floor)
	for row = 1, Hall.DEEP do
		local era = Hall.eraOfRow(floor, row)
		local info = Config.eras[era]
		local z = Hall.row(row)
		local color = if info then Color3.fromHex(info.color) else Color3.fromHex(Palette.LILAC)
		local shade = 0.88 + (row % 13) * 0.02
		local pale, dark =
			Color3.fromHex(FLOOR):Lerp(color, 0.42):Lerp(Color3.new(), 1 - shade), color:Lerp(Color3.new(), 0.35)
		part(
			parent,
			"Row",
			Vector3.new(Hall.WIDTH + 13, 1, PITCH),
			ground * CFrame.new(0, 0.5, z),
			Color3.fromHex(FLOOR):Lerp(Color3.new(), 1 - shade),
			if row % 2 == 0 then Enum.Material.Slate else Enum.Material.Marble
		)
		if info and (row - 1) % BANKS == 0 then
			local post = ground * CFrame.new(-Hall.WIDTH / 2 - 4.2, 3.9, z - PITCH * (BANKS - 1) / 2)
			Hall.decorative(part(parent, "EraFrame", Vector3.new(0.8, 4.6, 13), post, Hall.GOLD, Enum.Material.Metal))
			local sign = part(parent, "EraSign", Vector3.new(1.4, 3.8, 12.2), post, color, Enum.Material.Slate)
			Hall.label(Hall.surface(sign, Enum.NormalId.Right, 170), info.name)
		end
		for column = 1, COLUMNS do
			local spot = ground * CFrame.new((column - 0.5) * PITCH - Hall.WIDTH / 2, 1, z)
			if (column + row) % 2 == 0 then
				Hall.decorative(
					part(
						parent,
						"Tile",
						Vector3.new(PITCH, 0.12, PITCH),
						spot,
						pale,
						if row % 2 == 0 then Enum.Material.Cobblestone else Enum.Material.Slate
					)
				)
			end
			if info and Config.objects[(row - 1) % BANKS * COLUMNS + column] then
				Hall.disc(parent, "PadRim", 5.6, 0.7, spot * CFrame.new(0, 0.35, 0), Hall.GOLD, Enum.Material.Metal)
				local pad = Hall.disc(parent, "Pad", 4.8, 0.9, spot * CFrame.new(0, 0.45, 0), dark, Enum.Material.Slate)
				local mark = Hall.label(Hall.surface(pad, Enum.NormalId.Right, 70), "?", 0.2, 0.6)
				mark.TextTransparency = 0.35
				mark.Rotation = 90 -- la faccia del cilindro è girata di lato
			end
		end
		if rest then
			rest()
		end
	end
end

-- I reperti di un museo viaggiano come attributi della cartella "Finds": il server scrive, ogni client li disegna.
function Hall.write(find: { size: number, mark: number, copies: number }): string
	return `{find.size},{find.mark},{find.copies}`
end

function Hall.read(line: unknown): { size: number, mark: number, copies: number }?
	if type(line) ~= "string" then
		return nil
	end
	local part = string.split(line, ",")
	return { size = tonumber(part[1]) or 1, mark = tonumber(part[2]) or 1, copies = tonumber(part[3]) or 1 }
end

return Hall
