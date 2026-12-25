--!strict
-- I reperti nei musei. Il server scrive soltanto che cosa c'è (attributi della cartella "Finds"); qui diventano piedistalli e modelli,
-- e solo dove servono: il piano su cui si è, e i musei vicini. Così 240 reperti pesano come 64.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Alive = require(script.Parent.Alive)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Parent.Effects)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Strata = require(script.Parent.Strata)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

local TOUCH = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local SIGHT = if TOUCH then 330 else 640 -- fino a qui si vedono i musei degli altri
local BUDGET = if TOUCH then 0.002 else 0.004 -- secondi per fotogramma spesi a costruire
local CROWD = 4 -- da tanti cambiamenti insieme in su è un caricamento, non un lancio
local PEDESTALS = { 1.7, 2.1, 2.4, 2.8, 3.29, 3.7 } -- altezza dei piedistalli, uno per segno del tempo

type Spot = {
	key: string,
	object: number,
	era: number,
	find: Rules.Find,
	artifact: Model?,
	pedestal: Model?,
	home: CFrame,
	fresh: boolean, -- è appena cambiato: cade dal cielo
}
type Gallery = {
	plot: Instance,
	finds: Instance,
	origin: CFrame,
	spots: { [string]: Spot },
	artifacts: Folder,
	pedestals: Folder,
	wanted: { [number]: boolean }, -- i piani da mostrare
}

local Museum = {}

local player = Players.LocalPlayer
local galleries: { Gallery } = {}
local expected: { plot: Instance, floor: number, till: number }? -- dove si sta per arrivare: si costruisce prima

local function isMine(gallery: Gallery): boolean
	return gallery.plot:GetAttribute("Owner") == player.UserId
end

-- Da dove si guarda. Durante lo spettacolo la camera è altrove: vale il personaggio.
function Museum.eye(): Vector3
	local camera = workspace.CurrentCamera
	local at = if camera then camera.CFrame.Position else Vector3.zero
	local character = player.Character
	if math.abs(at.Y) > 1000 and character then
		return character:GetPivot().Position
	end
	return at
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
	sparkles.LightEmission = 0.35
	sparkles.LightInfluence = 0
	sparkles.Size = NumberSequence.new(1.8, 0)
	sparkles.Lifetime = NumberRange.new(1, 1.6)
	sparkles.Speed = NumberRange.new(4, 8)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Rate = if level >= 4 then 14 else 7
	sparkles.Parent = glow
	if level >= 4 then -- una colonna di luce, sotto terra fino al soffitto
		local sky = Instance.new("Attachment")
		sky.Parent = root
		sky.WorldCFrame = home * CFrame.new(0, if home.Position.Y > 0 then 110 else 22, 0)
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = glow, sky
		beam.Width0, beam.Width1 = 9, 13
		beam.Color = ColorSequence.new(color)
		beam.Transparency = NumberSequence.new(0.7, 1)
		beam.LightEmission = 0.25
		beam.LightInfluence = 0
		beam.FaceCamera = true
		beam.Parent = root
	end
end

local function write(spot: Spot, model: Model)
	local income = Rules.findIncome(spot.object, spot.era, spot.find)
	model:SetAttribute("Income", income)
	local label = model:FindFirstChild("Cash", true) :: TextLabel?
	if label then
		label.Text = `${EconomyMath.formatNumber(income)}/s`
	end
end

local function sign(spot: Spot, model: Model, color: Color3)
	local root = model:FindFirstChildWhichIsA("BasePart") :: BasePart
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.fromScale(12, 6)
	gui.StudsOffsetWorldSpace = spot.home.Position + Vector3.new(0, model:GetExtentsSize().Y + 3.6, 0) - root.Position
	gui.MaxDistance = 60
	gui.LightInfluence = 0
	Hall.label(gui, Meshes.names[spot.key], 0.46, 0.29)
	local cash = Hall.label(gui, "", 0.75, 0.25)
	cash.Name, cash.TextColor3 = "Cash", Color3.fromHex("7CFF6B")
	local size, mark = spot.find.size, spot.find.mark
	local rare = Rules.title(size, mark)
	if rare ~= "" then
		Hall.label(gui, rare, 0.23, 0.23).TextColor3 = color
		Hall.label(gui, `1 in {EconomyMath.formatNumber(math.round(Rules.rarity(size, mark)))}`, 0, 0.23).TextColor3 =
			color
	end
	gui.Parent = root
	decorate(root, math.max(size, mark), color, spot.home)
end

local function drop(spot: Spot)
	for _, model in { spot.artifact, spot.pedestal } :: { Model } do
		Effects.unperch(model)
		model:Destroy()
	end
	spot.artifact, spot.pedestal = nil, nil
end

local function raise(gallery: Gallery, spot: Spot)
	local find = spot.find
	local size = Config.sizes[find.size]
	local pad = Hall.pad(gallery.origin, spot.object, spot.era)
	local wide = (1 + size.scale) / 2
	local height = PEDESTALS[find.mark] * wide
	local pedestal = build(`pedestal_{string.lower(Config.marks[find.mark].id)}`, pad, wide)
	pedestal.Name = spot.key
	Hall.solid(Hall.disc(pedestal, "Solid", 3.4 * wide, height, pad * CFrame.new(0, height / 2, 0), Hall.MARBLE))
	pedestal.Parent = gallery.pedestals
	spot.home = pad * CFrame.new(0, height, 0)
	local model = build(spot.key, spot.home, size.scale, find.mark)
	model.Name = spot.key
	sign(spot, model, Color3.fromHex(Rules.color(find.size, find.mark)))
	write(spot, model)
	model.Parent = gallery.artifacts
	spot.artifact, spot.pedestal = model, pedestal
	Alive.add(pedestal)
	Alive.add(model)
	local mine = isMine(gallery)
	if spot.fresh then
		if mine then
			task.spawn(Effects.rise, pedestal)
		end
		task.spawn(Effects.slam, model, spot.home, mine)
	else
		Effects.perch(model, spot.home, mine)
	end
	spot.fresh = false
end

-- Un attributo è cambiato: reperto nuovo, più raro, una copia in più, o sparito.
local function read(gallery: Gallery, key: string, fresh: boolean)
	local find = Hall.read(gallery.finds:GetAttribute(key))
	local spot = gallery.spots[key]
	if not find then
		if spot then
			drop(spot)
			gallery.spots[key] = nil
		end
		return
	end
	local object, era = Rules.parse(key)
	if not object or not era then
		return
	end
	if not spot then
		gallery.spots[key] =
			{ key = key, object = object, era = era, find = find, home = CFrame.identity, fresh = fresh }
		return
	end
	local model = spot.artifact
	local same = spot.find.size == find.size and spot.find.mark == find.mark
	spot.find = find
	if model and same then -- solo una copia in più: salta sul posto
		write(spot, model)
		if fresh and model.Parent then
			task.spawn(Effects.slam, model, spot.home, isMine(gallery))
		end
	else
		drop(spot)
		spot.fresh = fresh
	end
end

local function watch(index: number)
	local plot = workspace:WaitForChild("Map"):WaitForChild(`Plot{index}`)
	local finds = plot:WaitForChild("Finds")
	local function folder(name: string): Folder
		local new = Instance.new("Folder")
		new.Name = name
		new.Parent = plot
		return new
	end
	local gallery: Gallery = {
		plot = plot,
		finds = finds,
		origin = Hall.origin(index),
		spots = {},
		artifacts = folder("Artifacts"),
		pedestals = folder("Pedestals"),
		wanted = {},
	}
	galleries[index] = gallery
	local changed: { [string]: boolean } = {}
	finds.AttributeChanged:Connect(function(key)
		if next(changed) == nil then
			task.defer(function()
				local count = 0
				for _ in changed do
					count += 1
				end
				for each in changed do
					read(gallery, each, count < CROWD)
				end
				table.clear(changed)
			end)
		end
		changed[key] = true
	end)
	for key in finds:GetAttributes() do
		read(gallery, key, false)
	end
end
for index = 1, Config.maxPlayers do
	task.spawn(watch, index)
end

-- La sala sotto terra più utile adesso: i musei vicini si sovrappongono, ma se ne costruisce una sola.
local hall: { gallery: Gallery, floor: number, need: number }?

-- Quali piani di un museo si vedono da qui.
local function choose(gallery: Gallery, eye: Vector3)
	local mine, level = isMine(gallery), Hall.level(eye.Y)
	local flat = (gallery.origin.Position - eye) * Vector3.new(1, 0, 1)
	local at = gallery.origin:PointToObjectSpace(eye)
	local inside = math.abs(at.X) <= Hall.SIDE + 2 and at.Z >= Hall.FRONT - 2 and at.Z <= Hall.BACK + 2
	local coming = if expected
			and expected.plot == gallery.plot
			and os.clock() < expected.till
		then expected.floor
		else nil
	local landing: number?
	if mine and Effects.awaiting then
		landing = Hall.floorOf(select(2, Rules.parse(Effects.awaiting)) or 1)
	end
	for floor = 1, Hall.FLOORS do
		local near = if floor == 1 then flat.Magnitude < SIGHT else inside -- sotto terra c'è posto per una sala sola
		local wanted = floor == coming or floor == landing or floor == level and near
		if gallery.wanted[floor] == wanted then
			continue
		end
		gallery.wanted[floor] = wanted
		for _, spot in gallery.spots do
			if Hall.floorOf(spot.era) ~= floor then
				continue
			end
			if wanted and spot.artifact and spot.pedestal then
				spot.artifact.Parent, spot.pedestal.Parent = gallery.artifacts, gallery.pedestals
			elseif not wanted and spot.artifact and spot.pedestal then
				if mine then -- il proprio museo si tiene pronto: si va e si torna spesso
					spot.artifact.Parent, spot.pedestal.Parent = nil, nil
				else
					drop(spot)
				end
			end
		end
	end
	-- quanto serve ogni sala sotto terra: quella dove si sta andando, poi quella già costruita, poi le altre
	for floor = 2, Hall.FLOORS do
		if gallery.wanted[floor] then
			local need = if floor == coming or floor == landing
				then 3
				elseif Strata.shows(gallery.plot, floor) then 2
				else 1
			local best = hall
			if not best or need > best.need then
				hall = { gallery = gallery, floor = floor, need = need }
			end
		end
	end
end

-- Costruisce i reperti che mancano, i più importanti prima, senza mai fermare il gioco.
local function work()
	local started = os.clock()
	local awaited = Effects.awaiting
	for _, gallery in galleries do
		local first = if awaited and isMine(gallery) then gallery.spots[awaited] else nil
		if first and not first.artifact and gallery.wanted[Hall.floorOf(first.era)] then
			raise(gallery, first)
		end
	end
	for _, gallery in galleries do
		for _, spot in gallery.spots do
			if not spot.artifact and gallery.wanted[Hall.floorOf(spot.era)] then
				raise(gallery, spot)
				if os.clock() - started > BUDGET then
					return
				end
			end
		end
	end
end

-- Si sta per scendere (o salire) a quel piano: comincia a prepararlo.
function Museum.expect(plot: Instance, floor: number)
	expected = { plot = plot, floor = floor, till = os.clock() + 6 }
end

-- Dove sta un reperto del proprio museo, appena è al suo posto.
function Museum.await(key: string, seconds: number): CFrame?
	local deadline = os.clock() + seconds
	repeat
		for _, gallery in galleries do
			local spot = gallery.spots[key]
			if spot and spot.artifact and isMine(gallery) then
				return spot.home
			end
		end
		task.wait()
	until os.clock() > deadline
	return nil
end

-- Quale museo è quello di `userId`, e dove sta.
function Museum.of(userId: number): (Instance?, CFrame?)
	for _, gallery in galleries do
		if gallery.plot:GetAttribute("Owner") == userId then
			return gallery.plot, gallery.origin
		end
	end
	return nil, nil
end

local nextChoice = 0
RunService.RenderStepped:Connect(function()
	local now = os.clock()
	if now > nextChoice then
		nextChoice = now + 0.2
		local eye = Museum.eye()
		for _, gallery in galleries do
			choose(gallery, eye)
		end
		if hall then
			Strata.want(hall.gallery.plot, hall.gallery.origin, hall.floor)
			hall = nil
		end
		Strata.mood(eye)
	end
	work()
end)

return Museum
