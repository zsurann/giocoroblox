--!strict
-- Fa vivere i modelli: ali che battono, pianeti che girano, giostre. Solo sul client, e solo ciò che è vicino.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Rules = require(ReplicatedStorage.Shared.Rules)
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

type Motion = { kind: string, axis: Vector3, pivot: CFrame, back: CFrame, amount: number, speed: number, phase: number }
type Mover = { held: boolean, part: BasePart, rest: CFrame, motions: { Motion }, seat: Vector3, ratio: number } -- dove sta il modello di cui è un pezzo
type Sized = { part: BasePart, size: number }
export type Entry = {
	object: number?,
	era: number?,
	model: Model,
	scale: number,
	movers: { Mover },
	sized: { Sized },
	shown: number,
	glitter: ParticleEmitter?,
	driven: boolean, -- la muove qualcun altro (Alive.drive): qui si scelgono solo i pezzi da disegnare
	still: { { part: BasePart, rest: CFrame } }?, -- i pezzi che non si muovono da soli, rispetto al modello
}

local Alive = { light = false }
-- Ambient (vento, erba, piccola vita) sta dentro la stessa scelta, lo stesso giro e lo stesso spostamento dei modelli.
Alive.near = nil :: ((Entry, number) -> ())? -- un modello vicino, a ogni scelta
Alive.chosen = nil :: ((CFrame, number) -> ())? -- la scelta è finita: da dove si guarda, e l'ora
Alive.step = nil :: ((number, number) -> ())? -- a ogni fotogramma, prima di spostare tutto
local changed = Instance.new("BindableEvent")
local shadows = Lighting.GlobalShadows
local forced = false -- il dispositivo non ce la fa: grafica leggera da sola, finché non si sceglie nelle impostazioni
function Alive.quality(light: boolean, chosen: boolean?)
	if chosen then
		forced = false
	end
	light = light or forced
	if Alive.light == light then
		return
	end
	Alive.light = light
	Lighting.GlobalShadows = shadows and not light
	changed:Fire()
end

function Alive.detail(owner: Instance, draw: (boolean) -> ())
	local function refresh()
		draw(not Alive.light)
	end
	refresh()
	local connection = changed.Event:Connect(refresh)
	owner.Destroying:Once(function()
		connection:Disconnect()
	end)
end

-- Dove sta un pezzo dopo `time` secondi, rispetto a dove è stato disegnato.
@native
local function offset(motions: { Motion }, time: number): CFrame
	local total = CFrame.identity
	for _, motion in motions do
		if motion.kind == "bob" then
			total *= CFrame.new(motion.axis * motion.amount * math.sin(TURN * motion.speed * time + motion.phase))
		else
			local angle = if motion.kind == "spin"
				then TURN * motion.amount * time
				else motion.amount * math.sin(TURN * motion.speed * time + motion.phase)
			total *= motion.pivot * CFrame.fromAxisAngle(motion.axis, angle) * motion.back
		end
	end
	return total
end

-- I movimenti come li scrive art/build.mjs, preparati una volta sola per ogni pezzo.
local prepared: { [any]: { Motion } } = {}
local function prepare(list: { { any } }): { Motion }
	local motions = prepared[list]
	if not motions then
		motions = {}
		for _, motion in list do
			if motion[1] ~= "still" then
				local pivot = CFrame.new(motion[5], motion[6], motion[7])
				table.insert(motions, {
					kind = motion[1],
					axis = Vector3.new(motion[2], motion[3], motion[4]),
					pivot = pivot,
					back = pivot:Inverse(),
					amount = motion[8],
					speed = motion[9],
					phase = motion[10],
				})
			end
		end
		prepared[list] = motions
	end
	return motions
end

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
	local entry: Entry = { model = model, scale = 1, movers = {}, sized = {}, shown = 0, driven = false }
	entry.scale = (model:GetAttribute("Scale") :: number?) or 1
	local heldKey = model:GetAttribute("Held")
	entry.object, entry.era = Rules.parse(heldKey)
	local function gatherPieces(name: string?, seat: Vector3, ratio: number)
		if not name then
			return
		end
		for index, data in Meshes.models[name] do
			local part = model:FindFirstChild(`{name}_{index}`) :: BasePart?
			if part then
				local held = entry.object ~= nil and name == heldKey
				if data[8] or held then
					table.insert(entry.movers, {
						part = part,
						rest = restOf(name, index),
						held = held,
						motions = if data[8] then prepare(data[8]) else {} :: { Motion },
						seat = seat,
						ratio = ratio,
					})
				end
				table.insert(entry.sized, { part = part, size = math.max(part.Size.X, part.Size.Y, part.Size.Z) })
			end
		end
	end
	gatherPieces(model:GetAttribute("Look") :: string?, Vector3.zero, 1)
	gatherPieces(
		model:GetAttribute("Held") :: string?, -- ciò che porta una creatura (ModelBuilder)
		(model:GetAttribute("HeldAt") or Vector3.zero) :: Vector3,
		(model:GetAttribute("HeldScale") or 1) :: number
	)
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
		entry.glitter.Enabled = not Alive.light and distance < GLITTER
	end
end

-- Mette i pezzi mobili dove devono stare al tempo `time`, seguendo la posizione e la scala del modello.
-- Si raccolgono qui e si spostano tutti insieme (`flush`): il motore lo fa molto più in fretta che uno alla volta.
local parts: { BasePart }, places: { CFrame } = {}, {}
@native
local function gather(entry: Entry, time: number, at: CFrame?)
	local pivot = at or entry.model:GetPivot()
	local scale = entry.scale * entry.model:GetScale()
	local swing = CFrame.identity
	if entry.object and entry.era then
		local j = entry.object - 1
		local u = TURN * time / 4
		swing = CFrame.Angles(
			0,
			0.18 * math.sin((1 + j % 4) * u + (entry.era - 1) * 0.27) + 0.031 * j * math.sin(u),
			-0.09 * math.cos((1 + j // 4) * u + j)
		)
	end
	for _, mover in entry.movers do
		local frame = offset(mover.motions, time) * mover.rest
		if mover.held then
			frame = swing * frame
		end
		table.insert(parts, mover.part)
		table.insert(places, pivot * (frame - frame.Position + (mover.seat + frame.Position * mover.ratio) * scale))
	end
end
local function flush()
	if not parts[1] then
		return
	end
	workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	table.clear(parts)
	table.clear(places)
end
function Alive.pose(entry: Entry, time: number)
	gather(entry, time)
	flush()
end

-- Mette in coda un pezzo solo: si sposta con gli altri.
function Alive.move(part: BasePart, place: CFrame)
	table.insert(parts, part)
	table.insert(places, place)
end

-- Porta tutto il modello in `pivot`, pezzi mobili compresi. Si vede solo dopo `flush`: così un recinto intero è uno spostamento solo.
Alive.flush = flush
function Alive.drive(entry: Entry, pivot: CFrame, time: number)
	local still = entry.still
	if not still then
		local new: { { part: BasePart, rest: CFrame } } = {}
		local moving: { [BasePart]: boolean } = {}
		for _, mover in entry.movers do
			moving[mover.part] = true
		end
		local origin = entry.model:GetPivot()
		for _, item in entry.sized do
			if not moving[item.part] then
				table.insert(new, { part = item.part, rest = origin:ToObjectSpace(item.part.CFrame) })
			end
		end
		entry.still, still = new, new
	end
	for _, item in still :: { { part: BasePart, rest: CFrame } } do
		table.insert(parts, item.part)
		table.insert(places, pivot * item.rest)
	end
	gather(entry, time, pivot)
	entry.model.WorldPivot = pivot -- le distanze si misurano da qui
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

function Alive.add(model: Model, driven: boolean?): Entry?
	Alive.ready(model)
	if not model.Parent then
		return nil
	end
	local entry = Alive.entry(model)
	entry.driven = driven == true
	entry.glitter = model:FindFirstChildWhichIsA("ParticleEmitter", true)
	entries[model] = entry
	model.Destroying:Once(function()
		entries[model] = nil
	end)
	return entry
end

type Near = { entry: Entry, distance: number }

-- Due volte al secondo sceglie i modelli più vicini da muovere e i pezzi che vale la pena disegnare.
local function choose(eye: Vector3)
	local close: { Near } = {}
	for _, entry in entries do
		if not entry.model.Parent then -- un piano del museo messo da parte (Museum)
			continue
		end
		-- il Portale si vede da tutta la mappa: conta sempre come vicino
		local always = entry.model:GetAttribute("Always") == true
		local distance: number = if always then 0 else (entry.model:GetPivot().Position - eye).Magnitude
		if Alive.light and (distance > 145 or entry.model:GetAttribute("Optional")) then
			distance = math.huge
		end
		if #entry.movers > 0 and not entry.driven and distance < math.max(NEAR, entry.sized[1].size * REACH) then
			table.insert(close, { entry = entry, distance = distance })
		end
		trim(entry, if Alive.light then distance * 1.8 else distance)
		local near = Alive.near
		if near and distance < NEAR and not Alive.light then
			near(entry, distance)
		end
	end
	table.sort(close, function(a: Near, b: Near)
		return a.distance < b.distance
	end)
	table.clear(active)
	local count = 0
	for _, item in close do
		count += #item.entry.movers
		if count > (if Alive.light then 85 else MOST) then
			break
		end
		table.insert(active, item.entry)
	end
end

-- La fluidità vera, misurata mentre si gioca: vale per ogni telefono, PC e console senza doverli conoscere.
-- Sotto SLOW fotogrammi al secondo per due misure di fila si passa alla grafica leggera. Chi è fermo a 30 non c'entra.
local SLOW, SAMPLE, SETTLE = 26, 5, 10 -- secondi di una misura, e di attesa dopo la schermata di caricamento
Alive.onSlow = nil :: (() -> ())?
local frames, since, bad = 0, math.huge, 0
game:GetService("Players").LocalPlayer:GetAttributeChangedSignal("Loaded"):Once(function()
	since = os.clock() + SETTLE
end)
local function measure(now: number)
	frames += 1
	if now < since + SAMPLE then
		frames = if now < since then 0 else frames
		return
	end
	bad = if frames / (now - since) < SLOW and frames > SAMPLE * 4 then bad + 1 else 0 -- quasi ferma: finestra in secondo piano
	frames, since = 0, now
	if bad == 2 and not Alive.light then
		forced = true
		Alive.quality(true)
		if Alive.onSlow then
			Alive.onSlow()
		end
	end
end
UserInputService.WindowFocusReleased:Connect(function()
	since = math.huge
end)
UserInputService.WindowFocused:Connect(function()
	since = os.clock() + 3
end)

local nextChoice = 0
local even = false
RunService.RenderStepped:Connect(function(delta)
	local now = os.clock()
	measure(now)
	local camera = workspace.CurrentCamera
	if camera and now > nextChoice then
		nextChoice = now + 0.5
		choose(camera.CFrame.Position)
		if Alive.chosen then
			Alive.chosen(camera.CFrame, now)
		end
	end
	even = not even
	if Alive.light and even then
		return -- grafica leggera: un fotogramma sì e uno no
	end
	for _, entry in active do
		if entry.model.Parent then
			gather(entry, now)
		end
	end
	if Alive.step then
		Alive.step(now, delta)
	end
	flush()
end)

return Alive
