--!strict
-- Le sale sotto terra: più si scende, più il tempo è antico. Pareti di roccia a strati, lampade di cristallo, pozzo dell'ascensore.
-- Ogni client costruisce solo la sala in cui sta per entrare, e ne tiene una sola: il server non ne sa nulla.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Alive = require(script.Parent.Alive)
local Config = require(ReplicatedStorage.Shared.Config)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

local PANEL = 28 -- larghezza di un pannello di parete
local WHITE = Color3.new(1, 1, 1)
local ROCK, DEEP = Color3.fromHex("5B4A78"), Color3.fromHex("2A1F4D")

local Strata = {}

local hall: Model?
local shown: { plot: Instance, floor: number }?
local raising: thread? -- la sala si costruisce un pezzo alla volta

local function tint(era: number): Color3
	local info = Config.eras[era]
	return if info then Color3.fromHex(info.color) else ROCK
end

local function put(parent: Instance, name: string, frame: CFrame, scale: number, color: Color3?)
	if not Meshes.models[name] then
		return
	end
	local model = build(name, frame, scale, nil, color)
	for _, piece in model:GetChildren() do
		(piece :: BasePart).CastShadow = false
	end
	model.Parent = parent
	Alive.add(model)
end

local function raise(model: Model, origin: CFrame, floor: number)
	local ground = Hall.floor(origin, floor)
	local middle, long = (Hall.FRONT + Hall.BACK) / 2, Hall.BACK - Hall.FRONT
	local wide = Hall.SIDE * 2
	local function rest()
		task.wait()
	end
	local function slab(size: Vector3, at: Vector3, color: Color3): Part
		local block = Hall.part(model, "Slab", size, ground * CFrame.new(at), color)
		block.CastShadow = false
		return block
	end
	-- la scatola: pavimento, soffitto e quattro muri pieni. Prima di tutto il resto, perché ci si cammina.
	slab(Vector3.new(wide, 2, long), Vector3.new(0, -0.9, middle), Color3.fromHex("4A3B6B"))
	slab(Vector3.new(wide, 1, long), Vector3.new(0, Hall.HEIGHT + 0.5, middle), DEEP)
	for _, side in { -1, 1 } do
		slab(Vector3.new(2, Hall.HEIGHT, long), Vector3.new(side * (Hall.SIDE + 1), Hall.HEIGHT / 2, middle), ROCK)
	end
	slab(Vector3.new(wide, Hall.HEIGHT, 2), Vector3.new(0, Hall.HEIGHT / 2, Hall.FRONT - 1), ROCK)
	slab(Vector3.new(wide, Hall.HEIGHT, 2), Vector3.new(0, Hall.HEIGHT / 2, Hall.BACK + 1), ROCK)
	-- l'atrio davanti all'ascensore
	slab(Vector3.new(Hall.WIDTH, 1, 42), Vector3.new(0, 0.35, Hall.DEPTH / 2 + 25), Color3.fromHex("CFC3E6"))
	slab(Vector3.new(10, 1.1, 42), Vector3.new(0, 0.36, Hall.DEPTH / 2 + 25), Color3.fromHex("C2255C")) -- la passatoia
	local lift = ground * Hall.LIFT
	Hall.disc(model, "Shaft", 6.6, 1, lift * CFrame.new(0, 0.42, 0), Hall.GOLD)
	Hall.disc(model, "ShaftHole", 5.9, 1, lift * CFrame.new(0, 0.46, 0), "17102E")
	Hall.lay(model, origin, floor, rest)
	for step = 0, 2 do -- il pozzo sale fino al soffitto
		put(model, "lift_rail", lift * CFrame.new(0, step * 12, 0), 1)
	end
	rest()
	-- le pareti: ogni pannello ha il colore dell'epoca che gli sta davanti
	local along = math.round(long / PANEL)
	for index = 1, along do
		local z = Hall.BACK - (index - 0.5) * long / along
		local row = math.clamp(math.ceil((Hall.DEPTH / 2 - z) / Hall.PITCH), 1, Hall.ROWS)
		local color = tint(Hall.eraOfRow(floor, row))
		for _, side in { -1, 1 } do
			local frame = CFrame.new(side * Hall.SIDE, 0, z) * CFrame.Angles(0, -side * math.pi / 2, 0)
			put(model, "stratum", ground * frame, long / along / PANEL, color)
		end
		for _, x in { -28, 28 } do -- le lampade pendono sui corridoi
			put(model, "cave_lamp", ground * CFrame.new(x, Hall.HEIGHT, z), 1.3, color)
		end
		if index % 2 == 0 then -- poche luci vere: su telefono contano
			local holder = Instance.new("Attachment")
			holder.Position = (ground * CFrame.new(0, 20, z)).Position
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness = color:Lerp(WHITE, 0.5), 60, 0.8
			Alive.detail(model, function(full)
				light.Enabled = full
			end)
			light.Parent = holder
			holder.Parent = workspace.Terrain
			model.Destroying:Once(function()
				holder:Destroy()
			end)
		end
		rest()
	end
	for index = 1, 5 do
		local x = (index - 3) * PANEL
		local first = tint(Hall.eraOfRow(floor, Hall.ROWS))
		put(model, "stratum", ground * CFrame.new(x, 0, Hall.FRONT), 1, first)
		put(
			model,
			"stratum",
			ground * CFrame.new(x, 0, Hall.BACK) * CFrame.Angles(0, math.pi, 0),
			1,
			tint(Hall.eraOfRow(floor, 1))
		)
	end
	put(
		model,
		"gift_shop",
		ground * CFrame.new(44, 0.85, Hall.DEPTH / 2 + 36) * CFrame.Angles(0, math.pi, 0),
		1,
		tint(Hall.eraOfRow(floor, 1))
	)
	for index = -1, 1, 2 do
		put(model, "rope_stand", ground * CFrame.new(index * 9, 0.85, Hall.DEPTH / 2 + 12), 1)
	end
end

function Strata.shows(plot: Instance, floor: number): boolean
	return shown ~= nil and shown.plot == plot and shown.floor == floor
end

function Strata.want(plot: Instance, origin: CFrame, floor: number)
	if Strata.shows(plot, floor) then
		return
	end
	shown = { plot = plot, floor = floor }
	if raising and coroutine.status(raising) == "suspended" then
		task.cancel(raising)
	end
	if hall then
		hall:Destroy()
	end
	local model = Instance.new("Model")
	model.Name = "Strata"
	model.Parent = workspace
	hall = model
	raising = task.spawn(raise, model, origin, floor)
end

-- Sotto terra la luce è quella delle lampade: calda e piena, senza foschia.
local atmosphere = Lighting:WaitForChild("Atmosphere") :: Atmosphere
local above = { ambient = Lighting.Ambient, outdoor = Lighting.OutdoorAmbient, density = atmosphere.Density }
local under = false
function Strata.mood(eye: Vector3)
	local now = eye.Y < -4 and eye.Y > -500
	if now == under then
		return
	end
	under = now
	local info = TweenInfo.new(0.8)
	local light = Color3.fromHex("8F86AB")
	TweenService:Create(Lighting, info, {
		Ambient = if under then light else above.ambient,
		OutdoorAmbient = if under then light else above.outdoor,
	}):Play()
	TweenService:Create(atmosphere, info, { Density = if under then 0 else above.density }):Play()
end

return Strata
