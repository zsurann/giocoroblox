--!strict
-- La mappa viva (lavoro/VIVO.md): un vento solo, erba che si scosta, passi, farfalle, uccelli, pesci, portale che aspira, suoni.
-- Tutto su questo schermo e solo vicino: gira dentro Alive (stessa scelta, stesso spostamento). Con la grafica leggera restano i suoni.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Alive = require(script.Parent.Alive)
local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local Config = require(ReplicatedStorage.Shared.Config)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Hud = require(script.Parent.Hud)
local Lands = require(ReplicatedStorage.Shared.Lands)
local Net = require(ReplicatedStorage.Shared.Net)
local Pen = require(script.Parent.Pen)
local Sound = require(script.Parent.Sound)
local Train = require(script.Parent.Train)
local Training = require(script.Parent.Training)
local Ui = require(script.Parent.Ui)
local Visit = require(script.Parent.Visit)

type Limits = {
	parts: number, -- pezzi mossi insieme
	motes: number, -- particelle vive: il Portale ne tiene già accese una sessantina sue
	voices: number, -- suoni insieme, letti compresi
	tufts: number,
	breeze: number, -- ciuffi mossi dal solo vento
	butterflies: number,
	birds: number,
	fish: number,
	leaves: number, -- foglie al secondo verso il Portale
}
local FULL: Limits = {
	parts = 60,
	motes = 60,
	voices = 6,
	tufts = 40,
	breeze = 14,
	butterflies = 4,
	birds = 4,
	fish = 4,
	leaves = 8,
}
local HAND: Limits = {
	parts = 24,
	motes = 24,
	voices = 3,
	tufts = 16,
	breeze = 5,
	butterflies = 2,
	birds = 2,
	fish = 2,
	leaves = 3,
}

local TURN = math.pi * 2
local FLAT = Vector3.new(1, 0, 1)
local WIND = Vector3.new(0.8, 0, 0.6) -- da che parte soffia, sempre la stessa
local TICK = 0.1 -- ogni quanto si guarda dove sono i giocatori
local SIGHT = 75 -- oltre, un giocatore non sposta e non solleva niente
local TUFT_FAR, BREEZE_FAR = 60, 34
local BRUSH, BEND = 4.6, 0.95 -- da quanto vicino un ciuffo si scosta, e di quanto
local SPRING, DAMP = 130, 9 -- torna su con un rimbalzo
local GUST, GUST_SPEED = 1.9, 110 -- secondi di una folata, e quanto corre (stud al secondo)
local LEAF_LIFE = 2.6
local RIFT_FAR = 150
-- Un gradino sotto il protagonista: niente rosso, niente oro, niente Neon (lavoro/COLORE.md).
local GREENS = { Color3.fromHex("35B63E"), Color3.fromHex("28A35A"), Color3.fromHex("4CC23A") }
local BLOOMS = { Color3.fromHex("7D5BE6"), Color3.fromHex("4B7FEA"), Color3.fromHex("A45FE0") }
local WINGS = { Color3.fromHex("6B62F0"), Color3.fromHex("3E9BEA") }
local WILDLIFE: { [string]: boolean } =
	{ dino = true, viking = true, castle = true, samurai = true, pirate = true, grandpa = true }

-- Come risponde al vento ogni arredo che c'è già. `lean`: piantato, si piega; `hang`: appeso, dondola; `rest`: si muove solo se toccato.
type Habit = { style: "lean" | "hang" | "rest", sway: number, from: number, reach: number?, sound: string? }
local TREE: Habit = { style = "lean", sway = 0.024, from = 0.1, reach = 2.6, sound = "rustle" }
local HABITS: { [string]: Habit } = {
	tree = TREE,
	pine = { style = "lean", sway = 0.035, from = 0.1 },
	lamp = { style = "lean", sway = 0.007, from = 0, reach = 3.4, sound = "creak" },
	festoon = { style = "hang", sway = 0.17, from = 0 },
	banner = { style = "hang", sway = 0.13, from = 0 },
	tent_flags = { style = "hang", sway = 0.3, from = 0 },
	stall = { style = "rest", sway = 0, from = 0, reach = 7.5, sound = "knock" },
	clocktower = { style = "rest", sway = 0, from = 0.6, reach = 7.3, sound = "bell" },
}

type Thing = {
	count: number, -- pezzi che muove
	spot: Vector3,
	on: boolean,
	score: number, -- più è basso, prima si muove
	weight: number, -- entra piano: niente scatti quando comincia
	step: (Thing, number, number) -> (),
	rest: (Thing) -> (),
}
type Swayer = Thing & { model: Model, habit: Habit, hit: number, inside: boolean, reach: number }
type Spot = { at: Vector3, hue: number, size: number, taken: boolean }
type Tuft = Thing & { part: BasePart, bloom: boolean, place: Spot?, lean: Vector3, speed: Vector3, turn: number }
type Person = {
	at: Vector3, -- i piedi
	pace: number,
	rise: number, -- velocità verticale
	air: boolean,
	stride: number,
	seen: number,
}
type Critter = Thing & {
	bird: boolean,
	parts: { BasePart },
	seats: { CFrame },
	from: Vector3,
	to: Vector3,
	face: Vector3,
	flown: number, -- da 0 a 1; a 1 è posato
	long: number, -- secondi di volo
	wait: number,
	gone: boolean, -- volato via: torna più tardi
}
type Fish = Thing & { part: BasePart, angle: number, radius: number, index: number }

local Ambient = { parts = 0, gusts = 0 }
local player = Players.LocalPlayer
local random = Random.new()
local map = workspace:WaitForChild("Map")
local rift = map:WaitForChild("Rift")

local function device(): Limits
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then HAND else FULL
end
local limits = device()
local alive = false -- grafica piena: ci sono erba, animali e particelle
local folder: Folder?
local active: { Thing } = {}
local swayers: { [Model]: Swayer } = {}
local close: { Swayer } = {}
local counted = false -- `close` è di una scelta già finita: la prossima ricomincia
local tufts: { Tuft } = {}
local critters: { Critter } = {}
local shoal: { Fish } = {}
local people: { [Player]: Person } = {}
local basin: CFrame?
local look = CFrame.identity
local clock = 0 -- l'ora di Alive, la stessa per tutto
local gustAt, gustTo = -math.huge, Vector3.zero

-- Il posto in cui si è: la piazza, un'epoca, o nessuno (sotto terra, in viaggio).
type Place = { spots: { Spot }, birds: boolean, land: CFrame?, green: Color3? }
local place: Place?

----------------------------------------------------------------------------------------------------------------------- vento

-- Raffiche lente che attraversano la piazza: da 0 a 1, più tardi per chi sta più sottovento.
@native
local function breath(now: number, at: Vector3): number
	local time = now - at:Dot(WIND) * 0.02
	return 0.5 + 0.3 * math.sin(time * 0.45) + 0.2 * math.sin(time * 1.07 + 1.3)
end

-- La folata di un lancio, dal lanciatore verso fuori: quanto tira adesso, e verso dove.
@native
local function pull(now: number, at: Vector3): Vector3
	local since = now - gustAt
	if since > GUST + 2 then
		return Vector3.zero
	end
	local gap = (gustTo - at) * FLAT
	local far = gap.Magnitude
	local share = (since - far / GUST_SPEED) / GUST
	if share <= 0 or share >= 1 or far < 1 then
		return Vector3.zero
	end
	return gap / far * math.sin(share ^ 0.6 * math.pi)
end

local function offRest(thing: Thing)
	thing.on, thing.weight = false, 0
	thing:rest()
end

local function swayer(model: Model, habit: Habit, entry: Alive.Entry): Swayer
	local home = model:GetPivot()
	local moving: { [BasePart]: boolean } = {}
	for _, mover in entry.movers do
		moving[mover.part] = true -- li muove già Alive
	end
	local tall = 0
	for _, item in entry.sized do
		tall = math.max(tall, home:PointToObjectSpace(item.part.Position).Y + item.part.Size.Y / 2)
	end
	local list = {}
	for _, item in entry.sized do
		local low = home:PointToObjectSpace(item.part.Position).Y - item.part.Size.Y / 2
		if not moving[item.part] and (habit.from == 0 or low > tall * habit.from) then
			table.insert(list, { part = item.part, rest = home:ToObjectSpace(item.part.CFrame) })
		end
	end
	local phase = home.X * 0.7 + home.Z * 1.3
	local new: Swayer = {
		count = #list,
		spot = home.Position,
		on = false,
		score = 0,
		weight = 0,
		model = model,
		habit = habit,
		hit = -math.huge,
		inside = false,
		reach = (habit.reach or 0) * entry.scale,
		step = function(self: any, now: number)
			local pivot = model:GetPivot()
			local since = now - self.hit
			local shake = if since < 3 then math.exp(-2.4 * since) * math.sin(since * 10) else 0
			local turned: CFrame
			if habit.style == "rest" then
				turned = if habit.sound == "bell"
					then CFrame.Angles(0, 0, 0.05 * shake)
					else CFrame.new(0, 0.55 * math.abs(shake), 0) * CFrame.Angles(0, 0, 0.02 * shake)
			else
				local blow = if Ui.calm() then 0.25 else breath(now, pivot.Position)
				local tide = habit.sway * self.weight * (blow + 0.35 * blow * math.sin(now * 1.9 + phase))
				local lean = WIND * tide + pull(now, pivot.Position) * habit.sway * 1.6
				if habit.style == "hang" then
					local along = pivot.LookVector
					local swing = habit.sway * self.weight * blow * math.sin(now * 1.5 + phase)
					turned = CFrame.Angles(lean:Dot(along) + 0.5 * swing, 0, 0)
				else
					local way = pivot:VectorToObjectSpace(lean)
					turned = CFrame.Angles(way.Z + 0.045 * shake, 0, -way.X)
				end
			end
			local frame = pivot * turned
			for _, item in list do
				Alive.move(item.part, frame * item.rest)
			end
		end,
		rest = function()
			if model.Parent then
				local pivot = model:GetPivot()
				for _, item in list do
					Alive.move(item.part, pivot * item.rest)
				end
			end
		end,
	}
	return new
end

local function near(entry: Alive.Entry, distance: number)
	if counted then
		table.clear(close)
		counted = false
	end
	local model = entry.model
	local habit = HABITS[model.Name] or (if string.sub(model.Name, 1, 5) == "grow_" then TREE else nil)
	if model.Name == "fountain" then
		basin = model:GetPivot()
	end
	if not habit or not alive or entry.driven then
		return
	end
	local thing = swayers[model]
	if not thing then
		thing = swayer(model, habit, entry)
		swayers[model] = thing
		model.Destroying:Once(function()
			swayers[model] = nil
		end)
	end
	thing.spot = model:GetPivot().Position
	thing.score = distance * 0.8
	table.insert(close, thing)
end

------------------------------------------------------------------------------------------------------------- dove cresce l'erba

-- Rispetto al museo più vicino: x di lato, z dal centro della mappa.
local function lane(at: Vector3): Vector3
	local step = TURN / Config.maxPlayers
	return CFrame.Angles(0, -math.round(math.atan2(at.X, at.Z) / step) * step, 0) * at
end

-- Gli arredi degli spiazzi (World.buildSquare), visti dall'asse tra due musei: x, z, raggio.
local TAKEN = {
	{ 0, 96, 23 },
	{ 0, 77, 16 },
	{ 25, 86, 5 },
	{ -25, 86, 5 },
	{ 27, 104, 3 },
	{ -27, 104, 3 },
	{ 24, 276, 4 },
	{ -24, 276, 4 },
	{ 15, 214, 3 },
	{ -15, 214, 3 },
	{ 0, 165, 4 },
	{ 0, 246, 5 },
}
local plaza: Place?
local function sow(): { Spot }
	local dice = Random.new(29) -- sempre gli stessi posti
	local spots: { Spot } = {}
	local function add(at: Vector3)
		table.insert(spots, {
			at = at,
			hue = dice:NextInteger(1, 3),
			size = dice:NextNumber(0.85, 1.25),
			taken = false,
		})
	end
	for index = 1, Config.maxPlayers do
		local between = CFrame.Angles(0, (index - 0.5) * TURN / Config.maxPlayers, 0)
		for try = 1, 90 do
			local x, z =
				dice:NextNumber(-44, 44), if try <= 45 then dice:NextNumber(74, 114) else dice:NextNumber(118, 270)
			local spot = between * Vector3.new(x, 0, z)
			local side = lane(spot)
			local free = spot.Magnitude > 73 and math.abs(side.X) > (if side.Z > 112 then Hall.WIDTH / 2 + 12 else 18)
			for _, taken in TAKEN do
				free = free and (Vector2.new(x - taken[1], z - taken[2])).Magnitude > taken[3]
			end
			if free then
				add(spot)
			end
		end
		local origin = Hall.origin(index) -- dentro i cordoni del recinto, dove le creature non passano
		local wide, deep = Hall.PEN.X - 1.6, Hall.PEN.Z - 1.6
		for step = -4, 4 do
			for _, side in { -1, 1 } do
				add(origin * Vector3.new(side * wide, Hall.GRASS, step * 8.4 + dice:NextNumber(-2, 2)))
				if math.abs(step) > 1 or side < 0 then
					add(origin * Vector3.new(step * 9.6 + dice:NextNumber(-2, 2), Hall.GRASS, side * deep))
				end
			end
		end
	end
	return spots
end

local function sowLand(era: number): Place
	local center = Lands.center(era)
	local dice = Random.new(era)
	local spots: { Spot } = {}
	local spring, step = Lands.spring(era).Position, Lands.ledge(era).Position
	for index = 1, 90 do
		local angle = index * TURN / 90 + dice:NextNumber(-0.02, 0.02)
		local at = Lands.around(
			angle,
			if index % 3 == 0 then dice:NextNumber(117, 121) else dice:NextNumber(86.5, 92),
			0.05
		).Position
		if
			(at - Lands.ARRIVE.Position).Magnitude > 13
			and (at - Lands.GATE.Position).Magnitude > 12
			and (at - spring).Magnitude > 8
			and ((at - step) * FLAT).Magnitude > 14
		then
			table.insert(spots, {
				at = center * at,
				hue = index % 3 + 1,
				size = dice:NextNumber(1, 1.4),
				taken = false,
			})
		end
	end
	local land = workspace:FindFirstChild("Land")
	local ground = land and land:FindFirstChild("Ground") :: BasePart? -- il prato di quell'epoca
	return {
		spots = spots,
		birds = WILDLIFE[Config.eras[era].id] == true,
		land = center,
		green = if ground then ground.Color:Lerp(Color3.new(), 0.18) else nil,
	}
end

local function floorOf(at: Vector3): string
	local here = place
	if here and here.land then
		local from = here.land:PointToObjectSpace(at)
		local far = (from * FLAT).Magnitude
		return if from.Y < 2 and math.abs(far - Lands.WALK) > 7 and far > Lands.PLATEAU then "grass" else "dust"
	end
	if basin and ((at - basin.Position) * FLAT).Magnitude < 12.5 then
		return "splash"
	end
	local side = lane(at)
	local pen = side - Vector3.new(0, 0, Hall.RADIUS + Hall.DEPTH / 2)
	if math.abs(pen.X) < Hall.PEN.X and math.abs(pen.Z) < Hall.PEN.Z then
		local pond = Hall.NOOKS[2]
		return if Vector2.new(pen.X - pond.X, pen.Z - pond.Y).Magnitude < 9.4 then "splash" else "grass"
	elseif at.Y > 2.5 or (at * FLAT).Magnitude < 71 or math.abs(side.X) < 12 and side.Z < 122 then
		return "dust"
	end
	return if math.abs(side.X) < Hall.WIDTH / 2 + 8 and side.Z > Hall.RADIUS - 3 then "dust" else "grass"
end

------------------------------------------------------------------------------------------------------------------- particelle

local emitters: { [string]: { ParticleEmitter } } = {}
local turnOf: { [string]: number } = {}
local leaves: ParticleEmitter?
local ledger: { { count: number, till: number } } = {}

function Ambient.motes(): number
	local now = clock
	local total = if leaves and leaves.Enabled then math.ceil(limits.leaves * LEAF_LIFE) else 0
	for index = #ledger, 1, -1 do
		if ledger[index].till < now then
			ledger[index] = ledger[#ledger]
			table.remove(ledger)
		else
			total += ledger[index].count
		end
	end
	return total
end

local function puff(kind: string, at: Vector3, count: number, color: Color3?)
	local pool = emitters[kind]
	-- le foglie si contano sempre: se il Portale si avvicina a metà di uno sbuffo il tetto tiene lo stesso
	local room = limits.motes - math.ceil(limits.leaves * LEAF_LIFE)
	local used = Ambient.motes() - (if leaves and leaves.Enabled then math.ceil(limits.leaves * LEAF_LIFE) else 0)
	count = math.min(count, room - used)
	if not pool or count < 1 then
		return
	end
	turnOf[kind] = (turnOf[kind] or 0) % #pool + 1
	local emitter = pool[turnOf[kind]]
	local spot = emitter.Parent :: Attachment
	spot.WorldPosition = at
	if color then
		emitter.Color = ColorSequence.new(color)
	end
	emitter:Emit(count)
	table.insert(ledger, { count = count, till = clock + emitter.Lifetime.Max })
end

local SHEET, SMOKE = "rbxasset://textures/particles/SquareParticle.png", "rbxasset://textures/particles/smoke_main.dds"
local function newEmitter(texture: string, life: number, size: number, speed: number, fall: number): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Rate = 0
	emitter.Texture = texture
	emitter.LightEmission, emitter.LightInfluence = 0, 0.6
	emitter.Lifetime = NumberRange.new(life * 0.6, life)
	emitter.Size = NumberSequence.new(size, if texture == SMOKE then size * 2 else size * 0.5)
	emitter.Speed = NumberRange.new(speed * 0.5, speed)
	emitter.SpreadAngle = Vector2.new(65, 65)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-180, 180)
	emitter.Acceleration = Vector3.new(0, -fall, 0)
	emitter.Transparency = NumberSequence.new(if texture == SMOKE then 0.55 else 0.05, 1)
	if texture == SHEET then
		emitter.Squash = NumberSequence.new(0.8) -- un petalo, non un quadretto
		emitter.Drag, emitter.WindAffectsDrag = 1.5, true
	end
	return emitter
end

----------------------------------------------------------------------------------------------------------------------- suoni

type Voice = { sound: Sound, spot: Attachment, till: number }
local voices: { Voice } = {}
local beds: { [string]: Sound } = {}
local levels: { [string]: number } = {}
local lastWild, nextWild = "", 0
local rung = 0 -- fino a quando suona la campana (un effetto già esistente)
local quiet = false

function Ambient.voices(): number
	local total = if rung > clock then 1 else 0
	for _, bed in beds do
		total += if bed.Playing then 1 else 0
	end
	for _, voice in voices do
		total += if voice.till > clock then 1 else 0
	end
	return total
end

local FAMILIES: { [string]: number } = { chirp = 4, rustle = 3, creak = 2 }
local function call(name: string, at: Vector3, pitch: number?)
	if quiet or (at - look.Position).Magnitude > 90 or Ambient.voices() >= limits.voices then
		return
	end
	if name == "bell" then
		Sound.play("bell", 0.75, 0.5)
		rung = clock + 1.5
		return
	end
	local most = FAMILIES[name]
	if most then
		local pick = random:NextInteger(1, most)
		if `{name}{pick}` == lastWild then
			pick = pick % most + 1
		end
		name = `{name}{pick}`
		lastWild = name
	end
	local bank, clip = Sound.wild, Sound.wild.clips[name]
	if bank.id == 0 or not clip then
		return
	end
	local now = clock
	local voice: Voice?
	for _, each in voices do
		if each.till <= now then
			voice = each
			break
		end
	end
	if not voice then
		local spot = Instance.new("Attachment")
		spot.Name = "AmbientVoice"
		spot.Parent = workspace.Terrain
		local new: Voice = { sound = Sound.ambient(spot), spot = spot, till = 0 }
		new.sound.PlaybackRegionsEnabled = true
		table.insert(voices, new)
		voice = new
	end
	local free = voice :: Voice
	local sound, speed = free.sound, (pitch or 1) * random:NextNumber(0.93, 1.08)
	free.spot.WorldPosition = at
	free.till = now + (clip[2] - clip[1]) / speed + 0.05
	sound.SoundId = `rbxassetid://{bank.id}`
	sound.PlaybackRegion = NumberRange.new(clip[1], clip[2])
	sound.PlaybackSpeed, sound.Volume = speed, clip[3]
	sound.TimePosition = clip[1]
	sound:Play()
end
Ambient.call = call

-- Un letto entra ed esce piano; spento si ferma, e quello di un'epoca lasciata si toglie.
local function bed(name: string, on: boolean, parent: Instance)
	local info = Sound.beds[name]
	local sound = beds[name]
	if not info or info[1] == 0 then
		return
	end
	if on and not (sound and sound.Playing) then
		if Ambient.voices() >= limits.voices then
			return -- al prossimo giro, quando l'altro si è spento
		end
		if not sound then
			sound = Sound.ambient(parent)
			sound.Name, sound.Looped, sound.SoundId = `Ambient_{name}`, true, `rbxassetid://{info[1]}`
			beds[name] = sound
		end
		sound:Play()
	end
	if not sound then
		return
	end
	local level = if on then info[2] else 0
	if levels[name] ~= level then
		levels[name] = level
		TweenService:Create(sound, TweenInfo.new(0.4), { Volume = level }):Play()
	elseif not on and sound.Volume < 0.01 then
		sound:Destroy()
		beds[name], levels[name] = nil, nil
	end
end

local SoundService = game:GetService("SoundService")
local core = rift:WaitForChild("Core")
local waterAt: Attachment?
local function listen(now: number, eye: Vector3)
	local era = Visit.at
	-- il lancio e la cattura hanno i loro suoni: qui si tace
	quiet = not (Hud.atHome() or era or Train.riding or Training.on)
	local outside = place ~= nil and not quiet
	for _, info in Config.eras do
		if beds[info.id] or era and Config.eras[era].id == info.id then
			bed(info.id, outside and era ~= nil and Config.eras[era].id == info.id, SoundService)
		end
	end
	local home = outside and not era
	bed("plaza", home, SoundService)
	local gap = if basin then (basin.Position - eye).Magnitude else math.huge
	local hum = ((core :: BasePart).Position - eye).Magnitude
	-- col tocco uno solo dei due, il più vicino: resta posto per i suoni brevi
	local both = limits.voices > 3
	local wet = home and gap < 80 and (both or gap < hum)
	if basin and not waterAt then
		local new = Instance.new("Attachment")
		new.Name = "AmbientWater"
		new.Parent = workspace.Terrain
		new.WorldPosition = basin.Position + Vector3.new(0, 4, 0)
		waterAt = new
	end
	if waterAt then
		bed("water", wet, waterAt)
	end
	bed("portal", home and hum < RIFT_FAR and (both or not wet), core)
	if outside and now > nextWild then
		nextWild = now + random:NextNumber(3, 8)
		local spot = eye + random:NextUnitVector() * FLAT * 26 + Vector3.new(0, 6, 0)
		local lively = not (place and place.land) or place ~= nil and place.birds
		call(
			if lively and random:NextNumber() < 0.6
				then "chirp"
				elseif random:NextNumber() < 0.6 then "rustle"
				else "creak",
			spot
		)
	end
end

------------------------------------------------------------------------------------------------------------------------ erba

@native
local function pose(tuft: Tuft)
	local spot = tuft.place :: Spot
	local lean = tuft.lean
	local angle = math.min(lean.Magnitude, 1.25)
	local tilt = if angle > 0.001
		then CFrame.fromAxisAngle(Vector3.new(lean.Z, 0, -lean.X).Unit, angle)
		else CFrame.identity
	Alive.move(
		tuft.part,
		CFrame.new(spot.at) * tilt * CFrame.Angles(0, tuft.turn, 0) * CFrame.new(0, tuft.part.Size.Y * 0.42, 0)
	)
end

@native
local function bendTuft(self: Tuft, now: number, delta: number)
	local spot = self.place :: Spot
	local calm = Ui.calm()
	local goal = WIND
		* (0.13 * self.weight * (if calm then 0.3 else breath(now, spot.at)))
		* (1 + 0.5 * math.sin(now * 2.3 + self.turn))
	goal += pull(now, spot.at) * 0.7
	for _, person in people do
		local gap = (spot.at - person.at) * FLAT
		local far = gap.Magnitude
		if far < BRUSH and math.abs(person.at.Y - spot.at.Y) < 3 then
			goal += (if far > 0.05 then gap / far else WIND) * BEND * (1 - far / BRUSH)
		end
	end
	local speed = self.speed + ((goal - self.lean) * SPRING - self.speed * DAMP) * delta
	self.speed = speed
	self.lean += speed * delta
	pose(self)
end

local function newTuft(parent: Instance, bloom: boolean): Tuft
	-- un pezzo solo ciascuno: la corona di foglie di un fungo gigante, piccola, è un ciuffo; i petali del loto sono un fiore
	local part = if bloom then Builder.piece("lotus", 3) else Builder.piece("grow_dino", 2)
	part.Name = "Tuft"
	part.Material, part.Reflectance, part.Transparency = Enum.Material.SmoothPlastic, 0, 0
	part.Anchored, part.CastShadow = true, false
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.CFrame = CFrame.new(0, -60, 0)
	part.Parent = parent
	return {
		count = 1,
		spot = Vector3.zero,
		on = false,
		score = 0,
		weight = 0,
		part = part,
		bloom = bloom,
		lean = Vector3.zero,
		speed = Vector3.zero,
		turn = 0,
		step = bendTuft :: any,
		rest = function(self: any)
			self.lean, self.speed = Vector3.zero, Vector3.zero
			if self.place then
				pose(self)
			end
		end,
	} :: any
end

local function plant(tuft: Tuft, spot: Spot, green: Color3?)
	if tuft.place then
		tuft.place.taken = false
	end
	spot.taken = true
	tuft.place, tuft.spot = spot, spot.at
	tuft.turn = (spot.at.X * 3.7 + spot.at.Z) % TURN
	tuft.part.Size = (if tuft.bloom then Vector3.new(1.8, 0.7, 1.6) else Vector3.new(2.7, 1.5, 2.7)) * spot.size
	tuft.part.Color = if tuft.bloom then BLOOMS[spot.hue] else green or GREENS[spot.hue]
	tuft:rest()
end

------------------------------------------------------------------------------------------------------------------- piccola vita

local function onStage(at: Vector3, far: number): boolean
	local gap = at - look.Position
	return gap.Magnitude < far and gap:Dot(look.LookVector) > -10
end

local function crowded(at: Vector3, radius: number): Person?
	for _, person in people do
		if (person.at - at).Magnitude < radius then
			return person
		end
	end
	return nil
end

-- Un posto libero non troppo vicino e non troppo lontano, di preferenza dove si guarda.
local function perch(bird: boolean): Vector3?
	local here = place
	if not here then
		return nil
	end
	local best, score = nil, math.huge
	for _ = 1, 14 do
		local spot = here.spots[random:NextInteger(1, #here.spots)]
		local far = (spot.at - look.Position).Magnitude
		local worth = math.abs(far - 34) + (if onStage(spot.at, 200) then 0 else 25)
		if worth < score and not crowded(spot.at, if bird then 14 else 8) then
			best, score = spot.at, worth
		end
	end
	return if best then best + Vector3.new(0, if bird then 0.55 else 1, 0) else nil
end

local function fly(critter: Critter, from: Vector3, to: Vector3, pace: number)
	critter.from, critter.to = from, to
	critter.flown, critter.long = 0, math.max((to - from).Magnitude / pace, 0.7)
	local way = (to - from) * FLAT
	critter.face = if way.Magnitude > 0.1 then way.Unit else critter.face
end

@native
local function stepCritter(self: Critter, now: number, delta: number)
	local bird = self.bird
	if self.flown >= 1 then
		if self.gone then
			return
		end
		local scare = crowded(self.to, if bird then 11 else 6)
		local calm = Ui.calm()
		if scare and not calm and (scare.pace > 3 or not bird) then
			local away = (self.to - scare.at) * FLAT
			away = if away.Magnitude > 0.1 then away.Unit else WIND
			if bird then
				self.gone = true
				call("flap", self.to)
				fly(self, self.to, self.to + away * 42 + Vector3.new(random:NextNumber(-8, 8), 34, 0), 24)
			else
				fly(self, self.to, perch(false) or self.to + away * 9 + Vector3.new(0, 3, 0), 7)
			end
		elseif not bird and now > self.wait then
			self.wait = now + random:NextNumber(5, 10)
			local spot = perch(false)
			if spot then
				fly(self, self.to, spot, 5)
			end
		end
	end
	local at, wing = self.to, 0
	local flying = self.flown < 1
	if flying then
		self.flown = math.min(self.flown + delta / self.long, 1)
		local share = self.flown
		local ease = if self.gone then share ^ 1.3 else share * share * (3 - 2 * share)
		at = self.from:Lerp(self.to, ease)
		if bird then
			wing = math.sin(now * 21) * 0.75
		else
			at += Vector3.new(
				0,
				math.sin(share * math.pi) * 2.6 + math.sin(now * 5 + self.long) * 0.35 * math.sin(share * math.pi),
				0
			)
			wing = 0.5 + math.sin(now * 24) * 0.75
		end
		if self.flown == 1 then
			self.wait = now + (if self.gone then random:NextNumber(9, 16) else random:NextNumber(4, 9))
		end
	elseif not bird then
		wing = 0.75 + math.sin(now * 2.2 + self.long) * 0.45 -- posata, apre e chiude le ali piano
	end
	self.spot = at
	local base = CFrame.lookAlong(at, -self.face) -- i modelli guardano +Z
	if bird and not flying then
		local peck = math.max(0, math.sin(now * 0.9 + self.long * 7) - 0.72) * 3 -- ogni tanto becca
		base *= CFrame.Angles(peck * (0.5 + 0.4 * math.abs(math.sin(now * 9))), 0, 0)
	end
	local parts, seats = self.parts, self.seats
	for index = 1, #parts do
		local side = if index == #parts - 1 then 1 elseif index == #parts then -1 else 0 -- le ultime due sono le ali
		if side == 0 then
			Alive.move(parts[index], base * seats[index])
		elseif bird and not flying then
			Alive.move(
				parts[index],
				base * CFrame.new(side * 0.5, 0.25, 0.1) * CFrame.Angles(0, side * 1.45, 0) * seats[index]
			)
		else
			local out = if bird then CFrame.new(side * 0.35, 0.3, 0) else CFrame.identity
			Alive.move(
				parts[index],
				base * out * CFrame.Angles(0, 0, side * wing) * CFrame.Angles(math.pi / 2, 0, 0) * seats[index]
			)
		end
	end
end

local FAR_AWAY = CFrame.new(0, -60, 0)
local function newCritter(parent: Instance, bird: boolean, index: number): Critter
	local parts: { BasePart }, seats: { CFrame } = {}, {}
	local scale = if bird then 0.42 else 0.5
	local function add(name: string, piece: number, color: Color3?, mirror: boolean?)
		local part = Builder.piece(name, piece)
		local seat = CFrame.new(part.CFrame.Position * scale) * part.CFrame.Rotation
		part.Name = if bird then "Bird" else "Butterfly"
		part.Size *= scale
		part.Color = color or part.Color
		part.Material, part.Reflectance, part.Transparency = Enum.Material.SmoothPlastic, 0, 0
		part.Anchored, part.CastShadow = true, false
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.CFrame = FAR_AWAY
		part.Parent = parent
		table.insert(parts, part)
		table.insert(seats, if mirror then CFrame.Angles(0, math.pi, 0) * seat else seat)
	end
	if bird then
		add("bird", 1, WINGS[index % 2 + 1])
		add("bird", 4, Color3.fromHex("231C52"))
		add("bird_wing", 1, Color3.fromHex("2F62C9"))
		add("bird_wing", 1, Color3.fromHex("2F62C9"), true)
	else
		add("butterfly", 7, WINGS[index % 2 + 1])
		add("butterfly", 4, WINGS[index % 2 + 1])
	end
	return {
		count = #parts,
		spot = Vector3.new(0, -1e4, 0), -- lontano da tutto: alla prima scelta arriva in volo
		on = false,
		score = 0,
		weight = 0,
		bird = bird,
		parts = parts,
		seats = seats,
		from = Vector3.zero,
		to = Vector3.zero,
		face = WIND,
		flown = 1,
		long = index,
		wait = 0,
		gone = false,
		step = stepCritter :: any,
		rest = function(self: any)
			if self.spot.Y < -1000 or self.gone and self.flown >= 1 then
				for _, part in parts do
					Alive.move(part, FAR_AWAY)
				end
			end
		end,
	} :: any
end

local POOL = { low = 5.4, high = 8.6, water = 3.62 } -- la vasca: colonna, bordo e pelo dell'acqua (art/plaza.mjs, fontana a 1.6)
@native
local function stepFish(self: Fish, now: number, delta: number)
	local center = basin :: CFrame
	local seen = look.Position
	local way = look.LookVector
	local goal, radius, pace = self.angle + 1, POOL.low + 1.6 + math.sin(now * 0.6 + self.index * 2) * 1.2, 0.35
	local surface = center.Position.Y + POOL.water
	if way.Y < -0.05 and (seen - center.Position).Magnitude < 45 then -- si raccolgono dove cade lo sguardo
		local hit = center:PointToObjectSpace(seen + way * ((surface - seen.Y) / way.Y))
		local far = (hit * FLAT).Magnitude
		if far < 26 then
			goal = math.atan2(hit.X, hit.Z) + (self.index - 2.5) * 0.17
			radius = math.clamp(far, POOL.low, POOL.high) - (self.index % 2) * 0.7
			pace = 1.5
		end
	end
	local gap = (goal - self.angle + math.pi) % TURN - math.pi
	local turn = math.clamp(gap * 2, -pace, pace)
	self.angle += turn * delta
	self.radius += (math.clamp(radius, POOL.low, POOL.high) - self.radius) * math.min(delta * 1.5, 1)
	local spin = CFrame.Angles(0, self.angle, 0)
	local wiggle = math.sin(now * (6 + 5 * math.abs(turn)) + self.index) * 0.22
	Alive.move(
		self.part,
		center
			* spin
			* CFrame.new(0, POOL.water + math.sin(now * 1.3 + self.index) * 0.12, self.radius)
			* CFrame.Angles(0, (if turn < 0 then -math.pi / 2 else math.pi / 2) + wiggle, 0)
	)
end

local function newFish(parent: Instance, index: number): Fish
	local part = Builder.piece("fish", 1)
	part.Name = "Fish"
	part.Size *= 0.62
	part.Color = if index % 2 == 0 then Color3.fromHex("6A4BE0") else Color3.fromHex("1C9E7C")
	part.Material, part.Reflectance, part.Transparency = Enum.Material.SmoothPlastic, 0, 0
	part.Anchored, part.CastShadow = true, false
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.CFrame = FAR_AWAY
	part.Parent = parent
	return {
		count = 1,
		spot = Vector3.zero,
		on = false,
		score = 0,
		weight = 0,
		part = part,
		index = index,
		angle = index * 1.4,
		radius = 7,
		step = stepFish :: any,
		rest = function() end,
	} :: any
end

---------------------------------------------------------------------------------------------------------------------- scelta

local wanted: { Thing } = {}
-- Chi si muove adesso: i più importanti, finché ci stanno. Gli altri tornano fermi e non costano più niente.
local function pick()
	table.sort(wanted, function(a: Thing, b: Thing)
		return a.score < b.score
	end)
	local kept: { [Thing]: boolean } = {}
	local total = 0
	for _, thing in wanted do
		if not kept[thing] and total + thing.count <= limits.parts then
			total += thing.count
			kept[thing] = true
		end
	end
	for index = #active, 1, -1 do
		local thing = active[index]
		if not kept[thing] then
			offRest(thing)
			active[index] = active[#active]
			table.remove(active)
		end
	end
	for thing in kept do
		if not thing.on then
			thing.on = true
			table.insert(active, thing)
		end
	end
	Ambient.parts = total
end

local function clearActive()
	for _, thing in active do
		offRest(thing)
	end
	table.clear(active)
	Ambient.parts = 0
end

local function want(thing: Thing, score: number)
	thing.score = if thing.on then score * 0.75 else score -- chi si muove già ha la precedenza: niente scambi continui
	table.insert(wanted, thing)
end

local nearest: { { spot: Spot, far: number } } = {}
local function choose()
	table.clear(wanted)
	local here = place
	if not here or not alive then
		clearActive()
		return
	end
	local now, eye = clock, look.Position
	-- i ciuffi seguono chi gioca: quelli rimasti indietro si piantano più avanti
	table.clear(nearest)
	local focus = eye + look.LookVector * FLAT * 12
	for _, spot in here.spots do
		local far = (spot.at - focus).Magnitude
		if far < TUFT_FAR then
			table.insert(nearest, { spot = spot, far = if spot.taken then far - 6 else far })
		end
	end
	table.sort(nearest, function(a: { spot: Spot, far: number }, b: { spot: Spot, far: number })
		return a.far < b.far
	end)
	local keep: { [Spot]: boolean } = {}
	for index = 1, math.min(#tufts, #nearest) do
		keep[nearest[index].spot] = true
	end
	local idle: { Tuft } = {}
	for _, tuft in tufts do
		if tuft.place and keep[tuft.place] then
			keep[tuft.place] = nil
		else
			table.insert(idle, tuft)
		end
	end
	for spot in keep do
		local tuft = table.remove(idle)
		if tuft then
			plant(tuft, spot, here.green)
		end
	end
	local gusting = now - gustAt < GUST + 1
	local breezy: { Tuft } = {}
	for _, tuft in tufts do
		if not tuft.place or not onStage(tuft.spot, 90) then
			continue
		end
		local far = (tuft.spot - eye).Magnitude
		if crowded(tuft.spot, BRUSH + 4) or tuft.on and tuft.speed.Magnitude > 0.6 then
			want(tuft, far * 0.15)
		elseif gusting then
			want(tuft, far * 0.4)
		elseif far < BREEZE_FAR then
			table.insert(breezy, tuft)
		end
	end
	table.sort(breezy, function(a: Tuft, b: Tuft)
		return (a.spot - eye).Magnitude < (b.spot - eye).Magnitude
	end)
	for index = 1, math.min(#breezy, limits.breeze) do
		want(breezy[index], (breezy[index].spot - eye).Magnitude * 0.7)
	end
	for _, critter in critters do
		if critter.bird and not here.birds then
			critter.spot = Vector3.new(0, -1e4, 0)
			continue
		end
		if critter.gone and critter.flown >= 1 then
			if now < critter.wait then
				continue
			end
			critter.gone = false
			critter.spot = Vector3.new(0, -1e4, 0)
		end
		if (critter.spot - eye).Magnitude > 95 then -- rimasta indietro, o appena tornata: arriva in volo vicino a chi gioca
			local spot = perch(critter.bird)
			if not spot then
				continue
			end
			local side =
				Vector3.new(random:NextNumber(-20, 20), if critter.bird then 30 else 9, random:NextNumber(-20, 20))
			fly(critter, spot + side, spot, if critter.bird then 16 else 7)
			critter.spot = critter.from
		end
		if onStage(critter.spot, 85) then
			want(critter, (critter.spot - eye).Magnitude * (if critter.flown < 1 then 0.1 else 0.45)) -- mai ferma a mezz'aria
		end
	end
	if basin and not here.land and onStage(basin.Position, 48) then
		for _, fish in shoal do
			want(fish, (basin.Position - eye).Magnitude * 0.4)
		end
	end
	for _, thing in close do
		if now - thing.hit < 3 then
			want(thing, 0)
		elseif thing.habit.style ~= "rest" and onStage(thing.spot, 95) then
			want(thing, thing.score)
		end
	end
	pick()
end

-- Dove si è: cambiando posto i ciuffi vecchi si liberano da soli.
local function locate()
	local era = Visit.at
	local eye = look.Position
	local new: Place?
	if era then
		new = if place and place.land == Lands.center(era) then place else sowLand(era)
	elseif eye.Y > -4 and eye.Y < 160 and (eye * FLAT).Magnitude < 420 then
		if not plaza then
			plaza = { spots = sow(), birds = true }
		end
		new = plaza
	end
	if new ~= place then
		place = new
		clearActive()
		for _, tuft in tufts do
			if tuft.place then
				tuft.place.taken = false
				tuft.place = nil
			end
			Alive.move(tuft.part, FAR_AWAY)
		end
	end
end

local windy: number? = nil
local function chosen(frame: CFrame, now: number)
	look, clock = frame, now
	locate()
	if counted then
		table.clear(close) -- non c'era più niente vicino
	end
	choose()
	counted = true
	if leaves then
		leaves.Enabled = place ~= nil
			and not (place :: Place).land
			and (frame.Position * FLAT).Magnitude < RIFT_FAR
			and not Ui.calm()
	end
	local blow = if alive and place then (if Ui.calm() then 2 else 3 + 9 * breath(now, frame.Position)) else 0
	if blow ~= windy then
		windy = blow
		workspace.GlobalWind = WIND * blow
	end
	listen(now, frame.Position)
end

------------------------------------------------------------------------------------------------------------------- chi passa

local touchable: { Swayer } = {}
local function touch(person: Person, now: number)
	local hit = false
	for _, thing in touchable do
		local gap = (thing.spot - person.at) * FLAT
		local inside = gap.Magnitude < thing.reach and math.abs(person.at.Y - thing.spot.Y) < 12
		if inside and not thing.inside and now - thing.hit > 1.2 then
			thing.hit, hit = now, true
			local habit = thing.habit
			if habit.sound then
				call(habit.sound, thing.spot + Vector3.new(0, 6, 0))
			end
		end
		thing.inside = thing.inside or inside
	end
	return hit
end

local function petals(person: Person)
	for _, tuft in tufts do
		local spot = tuft.place
		if spot and tuft.bloom and (spot.at - person.at).Magnitude < 5 then
			puff("petals", spot.at + Vector3.new(0, 0.6, 0), 6, BLOOMS[spot.hue])
			call("rustle", spot.at)
			return
		end
	end
end

local nextTick, nextNotice = 0, 0
local function watchPeople(now: number, delta: number)
	local eye = look.Position
	local hit = false
	local noticing = now > nextNotice
	if noticing then
		nextNotice = now + 0.4
	end
	for _, thing in touchable do
		local still = false
		for _, person in people do
			still = still or ((thing.spot - person.at) * FLAT).Magnitude < thing.reach + 1
		end
		thing.inside = thing.inside and still
	end
	for _, each in Players:GetPlayers() do
		local character = each.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid or (root.Position - eye).Magnitude > SIGHT then
			people[each] = nil
			continue
		end
		local at = root.Position - Vector3.new(0, root.Size.Y / 2 + humanoid.HipHeight, 0)
		local person = people[each]
		if not person or (at - person.at).Magnitude > 14 then -- appena arrivato, rinato o spostato di colpo
			people[each] = { at = at, pace = 0, rise = 0, air = false, stride = 0, seen = now }
			continue
		end
		local moved = at - person.at
		local rise = moved.Y / delta
		local before = person.rise
		person.pace, person.rise = (moved * FLAT).Magnitude / delta, rise
		person.at, person.seen = at, now
		if rise > 12 and not person.air then
			person.air = true
			petals(person)
		elseif before < -12 and rise > -4 then
			person.air = false
			local kind = floorOf(at)
			puff(kind, at + Vector3.new(0, 0.3, 0), 6)
			if kind == "splash" then
				call("splash", at)
			end
		elseif math.abs(rise) < 2 then
			person.air = false
			person.stride += person.pace * delta
			if person.pace > 12 and person.stride > 9 then -- solo di corsa, un passo ogni tanto
				person.stride = 0
				puff(floorOf(at), at + Vector3.new(0, 0.2, 0), 2)
			end
		end
		hit = touch(person, now) or hit
		if noticing and person.pace > 2 then
			Pen.notice(at)
		end
	end
	for each in people do
		if each.Parent ~= Players then
			people[each] = nil
		end
	end
	return hit
end

local function step(now: number, delta: number)
	clock = now
	if not alive or not place then
		return
	end
	debug.profilebegin("Ambient") -- il costo vero si legge nel MicroProfiler
	delta = math.min(delta, 1 / 20)
	if now > nextTick then
		local since = math.clamp(now - nextTick + TICK, TICK, 0.5)
		nextTick = now + TICK
		if watchPeople(now, since) then
			for _, thing in touchable do -- una cosa toccata risponde subito, non alla prossima scelta
				if thing.hit == now and not thing.on then
					want(thing, 0)
				end
			end
			pick()
		end
	end
	for _, thing in active do
		thing.weight = math.min(thing.weight + delta * 1.4, 1)
		thing:step(now, delta)
	end
	debug.profileend()
end

---------------------------------------------------------------------------------------------------------- accendere e spegnere

local function release()
	alive = false
	clearActive()
	Alive.flush()
	if folder then
		folder:Destroy()
		folder = nil
	end
	for _, pool in emitters do
		for _, emitter in pool do
			(emitter.Parent :: Instance):Destroy()
		end
	end
	for _, tuft in tufts do
		if tuft.place then
			tuft.place.taken = false
		end
	end
	for _, list in
		{ emitters, turnOf, ledger, tufts, critters, shoal, people, swayers, close, touchable, wanted } :: { any }
	do
		table.clear(list)
	end
	leaves = nil
end

local function awaken()
	limits = device()
	alive = true
	local new = Instance.new("Folder")
	new.Name = "Ambient"
	folder = new
	for index = 1, limits.tufts do
		tufts[index] = newTuft(new, index % 3 == 0)
	end
	for index = 1, limits.butterflies do
		table.insert(critters, newCritter(new, false, index))
	end
	for index = 1, limits.birds do
		table.insert(critters, newCritter(new, true, index))
	end
	for index = 1, limits.fish do
		shoal[index] = newFish(new, index)
	end
	local kinds: { [string]: () -> ParticleEmitter } = {
		grass = function()
			local emitter = newEmitter(SHEET, 0.7, 0.28, 9, 26)
			emitter.Color = ColorSequence.new(GREENS[1])
			return emitter
		end,
		dust = function()
			local emitter = newEmitter(SMOKE, 0.7, 0.8, 4, -1)
			emitter.Color = ColorSequence.new(Color3.fromHex("C9BFE0"))
			return emitter
		end,
		splash = function()
			local emitter = newEmitter(SHEET, 0.6, 0.3, 14, 45)
			emitter.Color = ColorSequence.new(Color3.fromHex("3FB4F0"))
			return emitter
		end,
		petals = function()
			return newEmitter(SHEET, 1.6, 0.36, 11, 9)
		end,
	}
	for kind, make in kinds do
		emitters[kind] = {}
		for index = 1, if limits == FULL then 2 else 1 do -- due, così due giocatori insieme non se lo rubano
			local spot = Instance.new("Attachment")
			spot.Name = "AmbientPuff"
			spot.Parent = workspace.Terrain
			local emitter = make()
			emitter.Parent = spot
			emitters[kind][index] = emitter
		end
	end
	-- foglie e polvere attorno al Portale: girano verso il centro, e solo lì diventano dorate
	local ring = Hall.decorative(Hall.part(new, "Breeze", Vector3.new(118, 9, 118), CFrame.new(0, 5, 0), BLOOMS[1]))
	ring.Transparency = 1
	local drift = newEmitter(SHEET, LEAF_LIFE, 0.55, 20, -11)
	drift.Lifetime = NumberRange.new(LEAF_LIFE * 0.8, LEAF_LIFE)
	drift.Shape, drift.ShapeStyle = Enum.ParticleEmitterShape.Cylinder, Enum.ParticleEmitterShapeStyle.Surface
	drift.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	drift.Speed, drift.SpreadAngle, drift.Drag = NumberRange.new(16, 21), Vector2.new(12, 12), 0
	drift.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, GREENS[1]),
		ColorSequenceKeypoint.new(0.6, GREENS[3]),
		ColorSequenceKeypoint.new(1, Color3.fromHex("F2B93B")),
	})
	drift.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.1),
		NumberSequenceKeypoint.new(0.8, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	drift.Rate = limits.leaves
	drift.Parent = ring
	leaves = drift
	new.Parent = workspace
end

Alive.near = function(entry, distance)
	near(entry, distance)
	local thing = swayers[entry.model]
	if thing and thing.habit.reach and not table.find(touchable, thing) then
		table.insert(touchable, thing)
	end
end
Alive.chosen = function(frame, now)
	for index = #touchable, 1, -1 do
		if not table.find(close, touchable[index]) then
			table.remove(touchable, index)
		end
	end
	chosen(frame, now)
end
Alive.step = step

-- Qualcuno ha lanciato: una folata piega l'erba verso di lui.
Net.Threw.OnClientEvent:Connect(function(result: Net.Throw)
	local thrower = Players:GetPlayerByUserId(result.userId)
	local character = thrower and thrower.Character
	if not alive or not character or Ui.calm() or not place or (place :: Place).land then
		return
	end
	gustAt, gustTo = clock, character:GetPivot().Position
	Ambient.gusts += 1
	call("gust", gustTo)
	choose()
end)

Alive.detail(player, function(full)
	if full and not alive then
		awaken()
	elseif not full and alive then
		release()
	end
end)

return Ambient
