--!strict
-- Fa vivere i modelli: ali che battono, pianeti che girano, giostre. Solo sul client, e solo ciò che è vicino.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Meshes = require(ReplicatedStorage.Shared.Meshes)
local ModelBuilder = require(ReplicatedStorage.Shared.ModelBuilder)
local Pets = require(ReplicatedStorage.Shared.Pets)

local NEAR = 95 -- oltre, i modelli stanno fermi; le cose giganti si muovono fino a REACH volte la loro grandezza
local REACH = 3
local TOUCH = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local MOST = if TOUCH then 170 else 320 -- pezzi in movimento insieme
local SPECK = if TOUCH then 0.02 else 0.011 -- un pezzo che da qui si vede più piccolo (misura / distanza) non si disegna
local MANY = if TOUCH then 430 else 3200 -- pezzi disegnati per quanto un modello occupa la vista, (misura / distanza)²: da lontano basta la sagoma
local GLITTER = 150 -- oltre, i reperti rari tengono il fascio di luce ma non le scintille
local DETAILED = if TOUCH then 10 else 32 -- pet a pezzi insieme, i più vicini: gli altri sono un pezzo solo
local DETAIL = if TOUCH then 70 else 130 -- oltre (per ogni unità di grandezza del pet) basta il pezzo solo
local FADE = 0.25 -- secondi di dissolvenza fra un'animazione e l'altra
local TURN = math.pi * 2

type Motion = { kind: string, axis: Vector3, pivot: CFrame, back: CFrame, amount: number, speed: number, phase: number }
type Mover = { part: BasePart, rest: CFrame, motions: { Motion }, seat: Vector3, ratio: number } -- dove sta il modello di cui è un pezzo
type Sized = { part: BasePart, size: number }
type Track = { secs: number, loop: boolean, frames: { { CFrame } } } -- per campione, per pezzo
type Puppet = {
	tracks: { [string]: Track },
	bones: { Mover }, -- i pezzi del pet, nell'ordine delle tracce
	head: number, -- quale pezzo porta il carico
	far: Mover?, -- il pezzo solo per quando è lontano
	lod: boolean,
	name: string,
	since: number,
	from: string?, -- da quale si sta dissolvendo
	fromSince: number,
	phase: number, -- due pet uguali non si muovono all'unisono
}
export type Entry = {
	model: Model,
	scale: number,
	movers: { Mover },
	sized: { Sized },
	root: BasePart, -- a lui si attaccano cartello e scintille: si muove sempre
	pet: Puppet?,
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

-- Le tracce di un pet, lette una volta sola per specie.
local decoded: { [string]: { [string]: Track } } = {}
local function tracksOf(id: string): { [string]: Track }
	local tracks = decoded[id]
	if not tracks then
		tracks = {}
		local pet = Pets[id]
		for name, anim in pet.anims do
			local values: { number } = {}
			for word in string.gmatch(anim.data, "%S+") do
				table.insert(values, tonumber(word) :: number)
			end
			local frames: { { CFrame } } = {}
			local at = 0
			for sample = 1, anim.samples do
				local frame: { CFrame } = table.create(#pet.pieces, CFrame.identity)
				for piece = 1, #pet.pieces do
					frame[piece] = CFrame.new(values[at + 1], values[at + 2], values[at + 3])
						* CFrame.fromEulerAnglesXYZ(
							math.rad(values[at + 4]),
							math.rad(values[at + 5]),
							math.rad(values[at + 6])
						)
					at += 6
				end
				frames[sample] = frame
			end
			tracks[name] = { secs = anim.secs, loop = anim.loop, frames = frames }
		end
		decoded[id] = tracks
	end
	return tracks
end

-- Dove sta un pezzo in quel momento della traccia.
local function sample(track: Track, time: number, piece: number): CFrame
	local frames = track.frames
	local at = if track.loop
		then time % track.secs / track.secs * #frames
		else math.clamp(time / track.secs, 0, 1) * (#frames - 1)
	local low = math.floor(at)
	local first = frames[low % #frames + 1][piece]
	local second = frames[if track.loop then (low + 1) % #frames + 1 else math.min(low + 2, #frames)][piece]
	return first:Lerp(second, at - low)
end

-- Cambia animazione con una dissolvenza. `felice` si fa una volta intera; chi non vola cammina.
function Alive.play(entry: Entry, name: string, now: number)
	local pet = entry.pet
	if not pet then
		return
	end
	if name == "volo" and not pet.tracks.volo then
		name = "passo"
	end
	local current = pet.tracks[pet.name]
	if name == pet.name or not pet.tracks[name] or current and not current.loop and now - pet.since < current.secs then
		return
	end
	pet.from, pet.fromSince = pet.name, pet.since
	pet.name, pet.since = name, now
end

function Alive.entry(model: Model): Entry
	local entry: Entry = {
		model = model,
		scale = 1,
		movers = {},
		sized = {},
		root = model.PrimaryPart :: any,
		shown = 0,
		driven = false,
	}
	entry.scale = (model:GetAttribute("Scale") :: number?) or 1
	local id = model:GetAttribute("Pet") :: string?
	if id then
		local function bone(name: string, index: number): Mover?
			local part = model:FindFirstChild(`{name}_{index}`) :: BasePart?
			if not part then
				return nil
			end
			return { part = part, rest = restOf(name, index), motions = {}, seat = Vector3.zero, ratio = 1 }
		end
		local pet: Puppet = {
			tracks = tracksOf(id),
			bones = {},
			head = table.find(Pets[id].names, "testa") or 1,
			far = bone(`pet_{id}_far`, 1),
			lod = false,
			name = "idle",
			since = 0,
			fromSince = 0,
			phase = math.random() * 10,
		}
		for index in Pets[id].pieces do
			pet.bones[index] = bone(`pet_{id}`, index) :: Mover
		end
		entry.pet = pet
		if pet.far then
			pet.far.part.LocalTransparencyModifier = 1
		end
		entry.root = (pet.far or pet.bones[1]).part
	end
	local function gatherPieces(name: string?, seat: Vector3, ratio: number)
		if not name then
			return
		end
		for index, data in Meshes.models[name] do
			local part = model:FindFirstChild(`{name}_{index}`) :: BasePart?
			if part then
				if data[8] or id then -- ciò che porta un pet segue la sua testa
					table.insert(entry.movers, {
						part = part,
						rest = restOf(name, index),
						motions = prepare(data[8] or {}),
						seat = seat,
						ratio = ratio,
					})
				end
				table.insert(entry.sized, { part = part, size = math.max(part.Size.X, part.Size.Y, part.Size.Z) })
			end
		end
	end
	if not id then
		gatherPieces(model:GetAttribute("Look") :: string?, Vector3.zero, 1)
	end
	gatherPieces(
		model:GetAttribute("Held") :: string?, -- ciò che porta una creatura (ModelBuilder)
		(model:GetAttribute("HeldAt") or Vector3.zero) :: Vector3,
		(model:GetAttribute("HeldScale") or 1) :: number
	)
	table.sort(entry.sized, function(a: Sized, b: Sized)
		return a.size > b.size
	end)
	entry.shown = #entry.sized
	if not id and entry.sized[1] then
		entry.root = entry.sized[1].part
	end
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
	local function put(part: BasePart, frame: CFrame)
		table.insert(parts, part)
		table.insert(places, pivot * (frame.Rotation + frame.Position * scale))
	end
	local pet = entry.pet
	local ride = CFrame.identity
	if pet and pet.far then
		put(pet.far.part, pet.far.rest)
	end
	if pet and not pet.lod then
		local track = pet.tracks[pet.name]
		if track and not track.loop and time - pet.since >= track.secs then -- finita la festa si torna calmi
			pet.from, pet.fromSince, pet.name, pet.since = pet.name, pet.since, "idle", time
			track = pet.tracks.idle
		end
		local old = if pet.from and time - pet.since < FADE then pet.tracks[pet.from] else nil
		local share = math.clamp((time - pet.since) / FADE, 0, 1)
		local function delta(piece: number): CFrame
			if not track then
				return CFrame.identity
			end
			local at = sample(track, if track.loop then time + pet.phase else time - pet.since, piece)
			if old then
				local before = if old.loop then time + pet.phase else time - pet.fromSince
				return sample(old, before, piece):Lerp(at, share)
			end
			return at
		end
		for index, bone in pet.bones do
			local moved = delta(index)
			if index == pet.head then
				ride = moved
			end
			put(bone.part, moved * bone.rest)
		end
	end
	for _, mover in entry.movers do
		local frame = offset(mover.motions, time) * mover.rest
		put(mover.part, ride * (frame.Rotation + mover.seat + frame.Position * mover.ratio))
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
	if entry.pet then -- di un pet gather sposta già tutto
		gather(entry, time, pivot)
		entry.model.WorldPivot = pivot
		return
	end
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
	local pets: { Near } = {}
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
		if entry.pet then
			table.insert(pets, { entry = entry, distance = distance / math.max(entry.scale / 1.6, 1) })
		end
		local biggest = if entry.sized[1] then entry.sized[1].size else 0
		if (entry.pet or #entry.movers > 0) and not entry.driven and distance < math.max(NEAR, biggest * REACH) then
			table.insert(close, { entry = entry, distance = distance })
		end
		trim(entry, if Alive.light then distance * 1.8 else distance)
		local near = Alive.near
		if near and distance < NEAR and not Alive.light then
			near(entry, distance)
		end
	end
	table.sort(pets, function(a: Near, b: Near)
		return a.distance < b.distance
	end)
	for rank, item in pets do
		local pet = item.entry.pet :: Puppet
		local lod = pet.far ~= nil
			and (
				rank > (if Alive.light then 5 else DETAILED)
				or item.distance > (if Alive.light then 0.6 else 1) * DETAIL
			)
		if lod ~= pet.lod then
			pet.lod = lod
			for _, bone in pet.bones do
				bone.part.LocalTransparencyModifier = if lod then 1 else 0
			end
			local far = pet.far :: Mover
			far.part.LocalTransparencyModifier = if lod then 0 else 1
		end
	end
	table.sort(close, function(a: Near, b: Near)
		return a.distance < b.distance
	end)
	table.clear(active)
	local count = 0
	for _, item in close do
		local pet = item.entry.pet
		count += #item.entry.movers + (if pet and not pet.lod then #pet.bones else 0)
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
