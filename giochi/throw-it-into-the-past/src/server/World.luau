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
	sign: TextLabel,
	artifacts: Folder,
	owner: Player?,
}

local PITCH = 14 -- distanza tra due posti del museo
local WIDTH = PITCH * #Config.objects
local DEPTH = PITCH * #Config.eras
local DECK = 26 -- la pedana di lancio
local INNER_RADIUS = 86 -- dal centro della mappa al bordo del museo
local RIFT_HEIGHT = 62

local World = {}

local function part(parent: Instance, name: string, size: Vector3, frame: CFrame, color: string): Part
	local block = Instance.new("Part")
	block.Name = name
	block.Size = size
	block.CFrame = frame
	block.Color = Color3.fromHex(color)
	block.Material = Enum.Material.SmoothPlastic
	block.TopSurface = Enum.SurfaceType.Smooth
	block.Anchored = true
	block.Parent = parent
	return block
end

local function label(parent: Instance, text: string): TextLabel
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.TextScaled = true
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.Text = text
	textLabel.Parent = parent
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Parent = textLabel
	return textLabel
end

local function sign(block: BasePart, face: Enum.NormalId, text: string): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.MaxDistance = 150 -- sono centinaia: su telefono non vanno disegnati tutti
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 20
	gui.Parent = block
	return label(gui, text)
end

local function padFrame(plot: Plot, objectIndex: number, era: number): CFrame
	local x = (objectIndex - 0.5) * PITCH - WIDTH / 2
	local z = DEPTH / 2 - (era - 0.5) * PITCH -- le epoche antiche stanno in fondo
	return plot.origin * CFrame.new(x, 1.4, z)
end

local function buildPlot(parent: Instance, index: number): Plot
	local angle = (index - 1) * math.pi * 2 / Config.maxPlayers
	local origin = CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, INNER_RADIUS + DEPTH / 2)
	local model = Instance.new("Model")
	model.Name = `Plot{index}`

	local deck = CFrame.new(0, 0.5, DEPTH / 2 + DECK / 2)
	part(model, "Deck", Vector3.new(WIDTH + 6, 1, DECK), origin * deck, "6C63A8")
	local spawn = Instance.new("SpawnLocation")
	spawn.Size = Vector3.new(7, 0.3, 7)
	spawn.CFrame = origin * deck * CFrame.new(0, 0.7, 2)
	spawn.Color = Color3.fromHex("B388FF")
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Anchored = true
	spawn.Duration = 0
	spawn.Parent = model

	local board = origin * deck * CFrame.new(0, 7, DECK / 2 - 1)
	local boardPart = part(model, "Sign", Vector3.new(30, 7, 1), board, "2A2D45")
	part(model, "SignLeg", Vector3.new(1, 4, 1), board * CFrame.new(-12, -5, 0), "2A2D45")
	part(model, "SignLeg", Vector3.new(1, 4, 1), board * CFrame.new(12, -5, 0), "2A2D45")

	for era, info in Config.eras do
		local z = DEPTH / 2 - (era - 0.5) * PITCH
		part(model, "Row", Vector3.new(WIDTH + 6, 1, PITCH), origin * CFrame.new(0, 0.5, z), info.color)
		local post = origin * CFrame.new(-WIDTH / 2 - 4, 3.5, z)
		sign(part(model, "EraSign", Vector3.new(1, 5, 11), post, info.color), Enum.NormalId.Right, info.name)
		sign(
			part(model, "EraFloor", Vector3.new(12, 0.2, 3), origin * CFrame.new(0, 1.05, z + 5.4), info.color),
			Enum.NormalId.Top,
			info.name
		)
		for objectIndex in Config.objects do
			local x = (objectIndex - 0.5) * PITCH - WIDTH / 2
			local pad = part(model, "Pad", Vector3.new(9.5, 0.4, 9.5), origin * CFrame.new(x, 1.2, z - 0.6), "F4F1E8")
			sign(pad, Enum.NormalId.Top, "?").TextTransparency = 0.5
		end
	end

	local artifacts = Instance.new("Folder")
	artifacts.Name = "Artifacts"
	artifacts.Parent = model
	model.Parent = parent
	return {
		model = model,
		origin = origin,
		spawn = spawn,
		sign = sign(boardPart, Enum.NormalId.Front, "FREE MUSEUM"),
		artifacts = artifacts,
	}
end

local function buildRift(parent: Instance)
	local rift = Instance.new("Model")
	rift.Name = "Rift"
	local center = CFrame.new(0, RIFT_HEIGHT, 0)
	local core = part(rift, "Core", Vector3.one * 22, center, "1A0B33")
	core.Shape = Enum.PartType.Ball
	core.Material = Enum.Material.Neon
	core.CanCollide = false
	local light = Instance.new("PointLight")
	light.Color = Color3.fromHex("B388FF")
	light.Range = 60
	light.Brightness = 3
	light.Parent = core
	local sparks = Instance.new("ParticleEmitter")
	sparks.Color = ColorSequence.new(Color3.fromHex("B388FF"), Color3.fromHex("4FC3FF"))
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new(1.6, 0)
	sparks.Lifetime = NumberRange.new(1.5, 2.5)
	sparks.Speed = NumberRange.new(8, 14)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Rate = 40
	sparks.Parent = core
	-- due anelli inclinati: li fa girare il client
	for ring, tilt in { 20, -35 } do
		local model = Instance.new("Model")
		model.Name = `Ring{ring}`
		local frame = center * CFrame.Angles(math.rad(tilt), 0, math.rad(tilt / 2))
		local radius = 15 + ring * 4
		for step = 1, 12 do
			local segment = frame * CFrame.Angles(0, step * math.pi / 6, 0) * CFrame.new(0, 0, radius)
			local color = if ring == 1 then "B388FF" else "4FC3FF"
			local block = part(model, "Segment", Vector3.new(radius * 0.4, 1.2, 1.2), segment, color)
			block.Material = Enum.Material.Neon
			block.CanCollide = false
			block.CastShadow = false
		end
		model.WorldPivot = frame
		model.Parent = rift
	end
	rift.PrimaryPart = core
	rift.Parent = parent
end

function World.build(): { Plot }
	local map = Instance.new("Folder")
	map.Name = "Map"
	map.Parent = workspace
	part(map, "Ground", Vector3.new(720, 4, 720), CFrame.new(0, -2, 0), "7ED957").Material = Enum.Material.Grass
	local pool =
		part(map, "Pool", Vector3.new(1, 90, 90), CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.pi / 2), "5B3FA8")
	pool.Shape = Enum.PartType.Cylinder
	pool.Material = Enum.Material.Neon
	for step = 1, 26 do -- colline sull'orizzonte
		local size = 70 + step % 4 * 22
		local hill = CFrame.Angles(0, step * math.pi / 13, 0) * CFrame.new(0, -size * 0.2, 300)
		part(map, "Hill", Vector3.one * size, hill, if step % 2 == 0 then "5DBB4A" else "6CCB55").Shape =
			Enum.PartType.Ball
	end
	buildRift(map)
	local plots = {}
	for index = 1, Config.maxPlayers do
		plots[index] = buildPlot(map, index)
	end
	return plots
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
	local model = build(artifact.parts, padFrame(plot, objectIndex, era), size.scale)
	model.Name = key

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(11, 3.4)
	gui.StudsOffsetWorldSpace = Vector3.new(0, model:GetExtentsSize().Y / 2 + 2.5, 0)
	gui.MaxDistance = 55
	local income = EconomyMath.formatNumber(Rules.findIncome(objectIndex, era, find))
	local prefix = if find.size > 1 then `{string.upper(size.id)} ` else ""
	label(gui, `{prefix}{artifact.name}\n${income}/s`).TextColor3 = Color3.fromHex(size.color)
	gui.Parent = model
	model.Parent = plot.artifacts
end

function World.setOwner(plot: Plot, owner: Player?, rebirths: number?)
	plot.owner = owner
	plot.model:SetAttribute("Owner", if owner then owner.UserId else nil)
	local suffix = if rebirths and rebirths > 0 then `\nRebirth {rebirths}` else ""
	plot.sign.Text = if owner then `{owner.DisplayName}'s Museum{suffix}` else "FREE MUSEUM"
	if not owner then
		plot.artifacts:ClearAllChildren()
	end
end

return World
