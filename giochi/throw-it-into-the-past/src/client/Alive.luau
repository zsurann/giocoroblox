--!strict
-- Fa vivere i modelli: ali che battono, pianeti che girano, giostre. Solo sul client, e solo ciò che è vicino.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Meshes = require(ReplicatedStorage.Shared.Meshes)
local ModelBuilder = require(ReplicatedStorage.Shared.ModelBuilder)

local NEAR = 95 -- oltre, i modelli stanno fermi; le cose giganti si muovono fino a REACH volte la loro grandezza
local REACH = 3
local TOUCH = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local MOST = if TOUCH then 170 else 320 -- pezzi in movimento insieme
local SPECK = if TOUCH then 0.02 else 0.011 -- un pezzo che da qui si vede più piccolo (misura / distanza) non si disegna
local MANY = if TOUCH then 430 else 3200 -- pezzi disegnati per quanto un modello occupa la vista, (misura / distanza)²: da lontano basta la sagoma
local GLITTER = 150 -- oltre, i reperti rari tengono il fascio di luce ma non le scintille
local TURN = math.pi * 2

type Mover = { part: BasePart, rest: CFrame, motions: { { any } } }
type Sized = { part: BasePart, size: number }
type Entry = { model: Model, movers: { Mover }, sized: { Sized }, shown: number, glitter: ParticleEmitter? }

local Alive = {}

-- Dove sta un pezzo dopo `time` secondi, rispetto a dove è stato disegnato.
local function offset(motions: { { any } }, time: number): CFrame
	local total = CFrame.identity
	for _, motion in motions do
		local kind, amount, speed, phase = motion[1], motion[8], motion[9], motion[10]
		local axis = Vector3.new(motion[2], motion[3], motion[4])
		local pivot = CFrame.new(motion[5], motion[6], motion[7])
		if kind == "bob" then
			total *= CFrame.new(axis * amount * math.sin(TURN * speed * time + phase))
		elseif kind ~= "still" then
			local angle = if kind == "spin"
				then TURN * amount * time
				else amount * math.sin(TURN * speed * time + phase)
			total *= pivot * CFrame.fromAxisAngle(axis, angle) * pivot:Inverse()
		end
	end
	return total
end
Alive.offset = offset

local rests: { [string]: CFrame } = {}
local function restOf(name: string, index: number): CFrame
	local key = `{name}_{index}`
	if not rests[key] then
		local source = ModelBuilder.piece(name, index)
		rests[key] = source.CFrame
		source:Destroy()
	end
	return rests[key]
end

function Alive.entry(model: Model): Entry
	local entry: Entry = { model = model, movers = {}, sized = {}, shown = 0 }
	local name = model:GetAttribute("Look") :: string?
	if not name then
		return entry
	end
	for index, data in Meshes.models[name] do
		local part = model:FindFirstChild(`{name}_{index}`) :: BasePart?
		if part then
			if data[8] then
				table.insert(entry.movers, { part = part, rest = restOf(name, index), motions = data[8] })
			end
			table.insert(entry.sized, { part = part, size = math.max(part.Size.X, part.Size.Y, part.Size.Z) })
		end
	end
	table.sort(entry.sized, function(a: Sized, b: Sized)
		return a.size > b.size
	end)
	entry.shown = #entry.sized
	return entry
end

-- Disegna solo i pezzi abbastanza grandi da vedersi da lì: con sei musei pieni sono la maggior parte.
local function trim(entry: Entry, distance: number)
	local sized, limit, shown = entry.sized, distance * SPECK, entry.shown
	local most = if sized[1] then math.max(3, MANY * (sized[1].size / distance) ^ 2) else 0
	while shown > 0 and (shown > most or sized[shown].size < limit) do
		sized[shown].part.LocalTransparencyModifier = 1
		shown -= 1
	end
	while shown < math.min(#sized, most // 1) and sized[shown + 1].size > limit * 1.1 do -- un po' di margine: niente sfarfallio sul confine
		shown += 1
		sized[shown].part.LocalTransparencyModifier = 0
	end
	entry.shown = shown
	if entry.glitter then
		entry.glitter.Enabled = distance < GLITTER
	end
end

-- Mette i pezzi mobili dove devono stare al tempo `time`, seguendo la posizione e la scala del modello.
function Alive.pose(entry: Entry, time: number)
	local pivot = entry.model:GetPivot()
	local scale = (entry.model:GetAttribute("Scale") :: number? or 1) * entry.model:GetScale()
	for _, mover in entry.movers do
		local frame = offset(mover.motions, time) * mover.rest
		mover.part.CFrame = pivot * (CFrame.new(frame.Position * scale) * frame.Rotation)
	end
end

local entries: { [Model]: Entry } = {}
local active: { Entry } = {}

-- Un modello può arrivare dal server prima dei suoi pezzi: spostarlo o muoverlo ora li lascerebbe indietro.
function Alive.ready(model: Model)
	local deadline = os.clock() + 5
	while #model:GetChildren() < ((model:GetAttribute("Pieces") or 1) :: number) and os.clock() < deadline do
		task.wait()
	end
end

function Alive.add(model: Model)
	Alive.ready(model)
	if not model.Parent then
		return
	end
	local entry = Alive.entry(model)
	entry.glitter = model:FindFirstChildWhichIsA("ParticleEmitter", true)
	entries[model] = entry
	model.Destroying:Once(function()
		entries[model] = nil
	end)
end

type Near = { entry: Entry, distance: number }

-- Due volte al secondo sceglie i modelli più vicini da muovere e i pezzi che vale la pena disegnare.
local function choose(eye: Vector3)
	local close: { Near } = {}
	for _, entry in entries do
		-- il Portale si vede da tutta la mappa: conta sempre come vicino
		local always = entry.model:GetAttribute("Always") == true
		local distance: number = if always then 0 else (entry.model:GetPivot().Position - eye).Magnitude
		if #entry.movers > 0 and distance < math.max(NEAR, entry.sized[1].size * REACH) then
			table.insert(close, { entry = entry, distance = distance })
		end
		trim(entry, distance)
	end
	table.sort(close, function(a: Near, b: Near)
		return a.distance < b.distance
	end)
	table.clear(active)
	local count = 0
	for _, item in close do
		count += #item.entry.movers
		if count > MOST then
			break
		end
		table.insert(active, item.entry)
	end
end

local nextChoice = 0
RunService.RenderStepped:Connect(function()
	local now = os.clock()
	local camera = workspace.CurrentCamera
	if camera and now > nextChoice then
		nextChoice = now + 0.5
		choose(camera.CFrame.Position)
	end
	for _, entry in active do
		if entry.model.Parent then
			Alive.pose(entry, now)
		end
	end
end)

return Alive
