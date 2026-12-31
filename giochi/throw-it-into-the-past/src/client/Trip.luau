--!strict
-- Il viaggio nel tempo: la rete corre sul fiume degli anni, dalla notte dei tempi verso oggi, e ogni epoca sorge da terra al suo
-- passaggio. Oltre l'ultima epoca del passato attraversa il presente (Present) e prosegue nel futuro. All'arrivo si chiude su un'ombra.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Alive = require(script.Parent.Alive)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Lens = require(script.Parent.Lens)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Net = require(ReplicatedStorage.Shared.Net)
local Overlay = require(script.Parent.Overlay)
local Present = require(script.Parent.Present)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Web = require(script.Parent.Web)
local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local Pets = require(ReplicatedStorage.Shared.Pets)
local build = Builder.build
local vivid = require(ReplicatedStorage.Shared.Vivid)
local Palette = require(ReplicatedStorage.Shared.Palette)
local glow = require(ReplicatedStorage.Shared.Glow)

local TRACK = CFrame.new(0, 4000, 0) -- si percorre verso -Z
local SECTION = 240 -- lunghezza di un'epoca
local EDGE = Config.past * SECTION -- dove finisce il passato
local GAP = 1400 -- tra la fine del passato e l'inizio del futuro: da uno non si vede l'altro
local GATE = 19
local SLOW = Config.orb.before -- da questa frazione della corsa rallenta davanti all'ombra
local GRAB = 1.4 -- secondi: quanto dura al massimo la presa
local PREY = 5 -- raggio dell'ombra e del sacco
local RAMP = 0.45 -- quanto accelera alle porte e rallenta in mezzo alle epoche
local FAR = 460 -- distanza del cielo
local BANDS, PANELS, BAND_HEIGHT = 9, 7, 86
local WHITE = Color3.new(1, 1, 1)

type Look = { top: string, low: string, land: string }
local LOOKS: { [string]: Look } = {
	grandpa = { top = "5A3BB0", low = "FFB061", land = "F2953A" },
	pirate = { top = "0B63B5", low = "86F5E2", land = "0FB5D6" },
	samurai = { top = "5B1F6B", low = "FFC2D4", land = "F584B0" },
	castle = { top = "3A2AA8", low = "D3AEFF", land = "45CC64" },
	viking = { top = "2438C8", low = "96FFE4", land = "27C79A" },
	pharaoh = { top = "D9602B", low = "FFE58F", land = "FFC243" },
	atlantis = { top = "06266B", low = "5FF0E0", land = "0FB8BC" },
	ice = { top = "2456D6", low = "D8F6FF", land = "D4EFFF" },
	dino = { top = "0F7F6B", low = "DCFF86", land = "3DC438" },
	lava = { top = "2E0620", low = "FF6B2A", land = "8A1F4E" },
	space = { top = "080426", low = "A834FF", land = "3A1C96" },
	neon = { top = "0A0638", low = "FF3FA8", land = "3B22B0" },
	robot = { top = "1E88D6", low = "FFE3A8", land = "93CBFF" },
	mars = { top = "5A1B3A", low = "FFB27A", land = "E0542A" },
	["end"] = { top = "3A2E7A", low = "FFF3D9", land = "EBDCFF" },
}

-- Le riprese, una per epoca a rotazione: di lato, rasoterra, dall'alto, di profilo. A ogni porta la camera torna
-- dritta alle spalle (LEVEL), così ci passa in mezzo.
type Shot = { turn: number, up: number, back: number, fov: number }
local LEVEL: Shot = { turn = 0, up = 8, back = 25, fov = 86 }
local SHOTS: { Shot } = {
	{ turn = 0.42, up = 9, back = 24, fov = 82 },
	{ turn = -0.3, up = -4, back = 17, fov = 98 },
	{ turn = 0.2, up = 22, back = 31, fov = 74 },
	{ turn = -0.62, up = 5, back = 20, fov = 80 },
}

local atmosphere = Lighting:WaitForChild("Atmosphere") :: Atmosphere
local HAZE = atmosphere.Density

local world = Instance.new("Folder")
world.Name = "Trip"

local function block(size: Vector3, frame: CFrame, color: Color3, neon: boolean?): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
	part.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	part.Color = if neon then glow(color) else color
	part.Size = size
	part.CFrame = frame
	part.Parent = world
	return part
end

-- La strada è una sola: `course` sono gli studs percorsi dalla prima epoca. Nel mondo il futuro sta più in là, oltre GAP.
local function depthOf(course: number): number
	return if course >= EDGE then course + GAP else course
end

-- Le cose che sorgono da terra quando la rete si avvicina
type Riser = { model: Model, home: CFrame, depth: number, height: number, shown: number, entry: any? }
local risers: { Riser } = {}
local function riser(
	name: string,
	x: number,
	depth: number,
	scale: number,
	land: Color3,
	soil: Enum.Material,
	dark: Color3?
)
	if not Meshes.models[name] then
		return
	end
	local home = TRACK * CFrame.new(x, -15, -depth) * CFrame.Angles(0, if x < 0 then 0.95 else -0.95, 0)
	local model = build(name, home, scale)
	for _, part in model:GetChildren() :: { any } do
		part.CastShadow = false
		if dark then -- un monumento in ombra: si intuisce cosa c'è da scoprire
			part.Color, part.Material, part.Transparency = dark, Enum.Material.SmoothPlastic, 0
		end
	end
	local extents = model:GetExtentsSize()
	local width = math.max(extents.X, extents.Z)
	for step = 1, 2 do -- la collinetta su cui poggia
		local hill = block(
			Vector3.new(4, width * (1.55 - step * 0.2), width * (1.55 - step * 0.2)),
			home * CFrame.new(0, step * 1.6 - 3.4, 0) * CFrame.Angles(0, 0, math.pi / 2),
			if step == 1 then land:Lerp(Color3.new(), 0.3) else land:Lerp(WHITE, 0.22)
		)
		hill.Shape = Enum.PartType.Cylinder
		Palette.skin(hill, soil)
		hill.Parent = model
	end
	table.insert(risers, {
		model = model,
		home = home,
		depth = depth,
		height = extents.Y + 4,
		shown = 0,
		entry = if dark then nil else Alive.entry(model),
	})
end

local sky: { { part: Part, offset: CFrame, height: number } } = {}
local sun: { { part: Part, offset: CFrame, spin: number? } } = {}
-- L'ombra da prendere: una volpe di notte con gli occhi accesi, uguale per ogni creatura (cosa si prende resta un segreto)
local SHAPE = "kitsune"
type Prey = { model: Model, entry: Alive.Entry, head: BasePart, eyes: { { part: Part, offset: CFrame } } }
local prey: Prey
local function shadow(): Prey
	local model = Builder.pet(SHAPE)
	model.Name = "Prey"
	model:SetAttribute("Pet", SHAPE)
	local names = Pets[SHAPE].names
	local head = model:FindFirstChild(`pet_{SHAPE}_{table.find(names, "testa")}`) :: BasePart
	for index, name in names do
		local part = model:FindFirstChild(`pet_{SHAPE}_{index}`) :: BasePart
		if part:IsA("MeshPart") then
			part.TextureID = ""
		end
		part.Color, part.CastShadow = Color3.fromHex("24135E"), false
		part.Transparency = if name == "palpebre" then 1 else 0
	end
	local eyes = {}
	for side = -1, 1, 2 do
		local at = CFrame.new(side * 0.5, 2.3, 1.22) * CFrame.Angles(0, side * 0.35, side * -0.15)
		local part = block(Vector3.one, at, Color3.fromHex("FFD23F"), true)
		local oval = Instance.new("SpecialMesh")
		oval.MeshType, oval.Scale = Enum.MeshType.Sphere, Vector3.new(0.5, 0.72, 0.3)
		oval.Parent = part
		part.Parent = model
		table.insert(eyes, { part = part, offset = CFrame.identity })
	end
	model.WorldPivot = CFrame.identity
	model:ScaleTo(PREY * 0.42)
	for _, eye in eyes do -- da qui seguono la testa
		eye.offset = head.CFrame:ToObjectSpace(eye.part.CFrame)
	end
	local rim = Instance.new("Highlight") -- il bordo freddo la stacca da ogni epoca
	rim.FillTransparency, rim.OutlineColor = 1, Color3.fromHex("7DF0FF")
	rim.DepthMode = Enum.HighlightDepthMode.Occluded
	rim.Parent = model
	return { model = model, entry = Alive.entry(model), head = head, eyes = eyes }
end
local weather: ParticleEmitter
local built = false

local Trip = { LOOKS = LOOKS }

function Trip.build()
	for era, info in Config.eras do
		local look = LOOKS[info.id]
		local color = Color3.fromHex(info.color)
		local depth = depthOf((era - 1) * SECTION)
		local start = TRACK * CFrame.new(0, 0, -depth)
		local middle = start * CFrame.new(0, 0, -SECTION / 2)
		local land = vivid(Color3.fromHex(look.land))
		local soil = Palette.GROUND[info.id] or Enum.Material.Grass
		for strip = 1, 6 do -- strisce chiare e scure: fanno sentire la velocità
			local at = start * CFrame.new(0, -17, -(strip - 0.5) * SECTION / 6)
			local shade = if strip % 2 == 0 then land else land:Lerp(Color3.new(), 0.13)
			Palette.skin(block(Vector3.new(FAR * 2, 4, SECTION / 6), at, shade), soil)
		end
		block(Vector3.new(24, 1, SECTION), middle * CFrame.new(0, -14.8, 0), color:Lerp(WHITE, 0.45), true)
		local river =
			block(Vector3.new(22, 1, SECTION), middle * CFrame.new(0, -14.6, 0), color:Lerp(Color3.new(), 0.25))
		Palette.skin(river, Enum.Material.Glass, "Water")
		for tick = 0, 11 do -- il fiume è un righello: le tacche degli anni
			local long = tick % 4 == 0
			local at = start * CFrame.new(0, -14, -tick * SECTION / 12)
			block(Vector3.new(if long then 20 else 9, 0.4, if long then 2 else 1), at, color:Lerp(WHITE, 0.6), true)
			for side = -1, 1, 2 do
				if long then
					local post = at * CFrame.new(side * 17, 5, 0)
					block(Vector3.new(1.6, 11, 1.6), post, WHITE)
					block(Vector3.one * 3.4, post * CFrame.new(0, 7, 0) * CFrame.Angles(0.6, 0.8, 0), color, true)
				end
			end
		end
		local side = 2 * GATE * math.tan(math.pi / 12)
		for hour = 1, 12 do -- ogni porta è un quadrante d'orologio
			local turn = start * CFrame.Angles(0, 0, hour * math.pi / 6)
			local long = hour % 3 == 0
			block(Vector3.new(side + 0.6, 2.6, 3), turn * CFrame.new(0, GATE + 1, 0), color:Lerp(WHITE, 0.15))
			block(Vector3.new(side, 0.8, 3.4), turn * CFrame.new(0, GATE - 0.6, 0), WHITE, true)
			local mark = Vector3.new(if long then 1.6 else 0.9, if long then 5 else 2.6, 1)
			block(mark, turn * CFrame.new(0, GATE - 2 - mark.Y / 2, 0), color:Lerp(WHITE, 0.5), true)
		end
		local left = if era % 2 == 0 then 1 else -1
		riser(`era_{info.id}`, left * 92, depth + 0.58 * SECTION, 2.1, land, soil)
		local dark = vivid(Color3.fromHex(look.top)):Lerp(Color3.new(), 0.45)
		for index = 1, 3 do
			local object = Config.objects[(era * 3 + index * 2) % #Config.objects + 1]
			local far = index == 2
			local x, scale = -left * (if far then 120 else 66), if far then 12 else 6.5
			riser(Rules.key(object.id, info.id), x, depth + (index * 0.3 - 0.05) * SECTION, scale, land, soil, dark)
		end
		task.wait() -- un'epoca per fotogramma: l'ingresso nel gioco resta fluido
	end
	for _, last in { Config.past, #Config.eras } do -- oltre l'ultima epoca la terra continua
		block(
			Vector3.new(FAR * 2, 4, FAR * 2),
			TRACK * CFrame.new(0, -17, -depthOf((last - 1) * SECTION) - SECTION - FAR),
			Color3.fromHex(LOOKS[Config.eras[last].id].land)
		)
	end
	local width = 2 * FAR * math.tan(math.pi / 12) + 2
	for panel = 1, PANELS do
		local turn = CFrame.Angles(0, (panel - (PANELS + 1) / 2) * math.pi / 6, 0)
		for band = 1, BANDS do
			local offset = turn * CFrame.new(0, (band - 3.5) * BAND_HEIGHT, -FAR)
			local part = block(Vector3.new(width, BAND_HEIGHT + 1, 2), TRACK * offset, WHITE, true)
			table.insert(sky, { part = part, offset = offset, height = math.clamp((band - 3) / (BANDS - 4), 0, 1) })
		end
	end
	local roof = CFrame.new(0, (BANDS - 3) * BAND_HEIGHT, 0)
	table.insert(
		sky,
		{ part = block(Vector3.new(FAR * 2.2, 2, FAR * 2.2), TRACK, WHITE, true), offset = roof, height = 1 }
	)
	-- il sole è un orologio, e corre all'indietro
	local disc = block(Vector3.new(2, 190, 190), TRACK, WHITE, true)
	disc.Shape = Enum.PartType.Cylinder
	sun[1] = { part = disc, offset = CFrame.new(0, 0, -4) * CFrame.Angles(0, math.pi / 2, 0) }
	for hour = 1, 12 do
		local long = hour % 3 == 0
		local size = Vector3.new(if long then 9 else 5, if long then 22 else 13, 2)
		sun[hour + 1] = {
			part = block(size, TRACK, WHITE),
			offset = CFrame.Angles(0, 0, hour * math.pi / 6) * CFrame.new(0, 80 - size.Y / 2, 0),
		}
	end
	for index, length in { 70, 46 } do
		sun[index + 13] = {
			part = block(Vector3.new(4 + index * 2, length, 2), TRACK, WHITE),
			offset = CFrame.new(0, length / 2 - 8, 1 + index),
			spin = if index == 1 then 9 else 1.4,
		}
	end
	local air = block(Vector3.new(150, 80, 4), TRACK, WHITE)
	air.Name, air.Transparency = "Air", 1
	weather = Effects.dust(air, WHITE, 0)
	weather.EmissionDirection = Enum.NormalId.Back -- verso la camera
	weather.Speed = NumberRange.new(60, 120)
	weather.SpreadAngle = Vector2.new(12, 12)
	weather.Lifetime = NumberRange.new(1, 1.6)
	weather.Size = NumberSequence.new(0.6, 2.4)
	prey = shadow()
	built = true
end

local HANG = 0.65 -- il silenzio con l'ombra nella rete, prima dello strappo
local OUT = 0.6 -- quanto si vede il Portale che la sputa fuori
local COLD, AMBER = Color3.fromHex("4F8BFF"), Color3.fromHex("FFA033") -- la presa è fredda, la corda calda

-- Il colore opposto: la rete deve staccarsi dalla tinta dell'epoca.
local function opposite(color: Color3): Color3
	local hue = color:ToHSV()
	return Color3.fromHSV((hue + 0.5) % 1, 0.8, 1)
end

local function backOut(x: number): number
	return TweenService:GetValue(x, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

local function smooth(value: number): number
	local x = math.clamp(value, 0, 1)
	return x * x * (3 - 2 * x)
end

local function raise(depth: number, time: number)
	for _, item in risers do
		local shown = math.clamp((depth - item.depth + 400) / 170, 0, 1)
		if depth > item.depth + 90 then -- alle spalle della camera
			shown = 0
		end
		if shown ~= item.shown then
			item.shown = shown
			item.model:PivotTo(item.home * CFrame.new(0, -(1 - backOut(shown)) * item.height * 1.1, 0))
			item.model.Parent = if shown > 0 then world else nil
		end
		if shown > 0 and item.entry then
			Alive.pose(item.entry, time)
		end
	end
end

-- Gli anni e l'epoca a questo punto della strada, mai oltre il lancio.
local function when(throw: Net.Throw, course: number): (number, number)
	local at = math.clamp(course / SECTION, 0, throw.era - 0.001)
	local era = math.floor(at) + 1
	local years = Rules.yearsAt(era, at % 1)
	if era == throw.era then
		years = if Rules.isAhead(era) then math.min(years, throw.years) else math.max(years, throw.years)
	end
	return era, years
end

-- `onMove`: epoca, anni, epoca appena cambiata, secondi dall'inizio, frazione dell'epoca, se sta frenando davanti all'ombra.
export type Move = (number, number, boolean, number, number, boolean?) -> ()

-- Il lancio della rete: `cross` e `gap` dicono quando si attraversa il presente e per quanto (0 se non succede), `back` quanto dura il
-- ritorno, `begin` lo annuncia.
export type Cast = { net: Web.Net, cross: number, gap: number, back: number, begin: () -> () }

-- `seconds` è la corsa con le sfere, `breach` il tempo in più davanti all'ombra.
-- Viaggia la rete di `cast`, che alla fine resta gonfia come un sacco; oppure `rider`, chi visita un'epoca.
function Trip.run(
	throw: Net.Throw,
	seconds: number,
	breach: number,
	shoot: Present.Shoot,
	onMove: Move,
	rider: Model?,
	cast: Cast?
)
	while not built do
		task.wait()
	end
	local color = Color3.fromHex(Config.eras[throw.era].color)
	local net = if cast then cast.net else nil

	-- Il corpo invisibile che porta scia, nastri e luce attorno a chi viaggia
	local body = block(Vector3.one, TRACK, WHITE)
	body.Transparency = 1
	local lamp = Instance.new("PointLight")
	lamp.Range, lamp.Brightness = 50, 0.6
	lamp.Parent = body
	local ribbons: { { top: Attachment, low: Attachment, trail: Trail } } = {}
	for index = 1, 3 do -- due nastri che si intrecciano e uno largo in mezzo
		local top, low = Instance.new("Attachment"), Instance.new("Attachment")
		top.Parent, low.Parent = body, body
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = top, low
		trail.LightEmission, trail.LightInfluence = 0.25, 0
		trail.Transparency = NumberSequence.new(if index == 3 then 0.65 else 0.25, 1)
		trail.WidthScale = NumberSequence.new(1, 0.35)
		trail.Lifetime = 0.5
		trail.FaceCamera = index == 3
		trail.Enabled = index < 3 or rider ~= nil -- quello largo coprirebbe la rete
		trail.Parent = body
		ribbons[index] = { top = top, low = low, trail = trail }
	end
	local entry = if rider then Alive.entry(rider) else nil
	if rider then
		rider.Parent = world
	end

	-- Dentro al viaggio c'è il suo mondo; nel presente, quello vero con la sua aria.
	local function dive(into: boolean)
		world.Parent = if into then workspace else nil
		atmosphere.Density = if into then 0 else HAZE -- la foschia della mappa coprirebbe il cielo del viaggio
		weather.Rate = if into and throw.full then 30 + 45 * (throw.era - 1) / (#Config.eras - 1) else 0
		for _, ribbon in ribbons do
			ribbon.trail:Clear()
		end
	end
	dive(true)
	Overlay.lines(1)
	Sound.play("tunnel", if throw.full then 0.85 else 1.2)

	local ahead = Rules.isAhead(throw.era)
	local finish = throw.era * SECTION
	local from = if throw.full or rider then -70 else math.max(finish - SECTION - 60, if ahead then EDGE else -70)
	local slowAt, stop = finish - 58, finish - 60 -- `stop` è dei doppioni: niente presa
	local lair = slowAt + 30 -- dove aspetta l'ombra
	for _, item in risers do
		item.shown = -1 -- ogni viaggio li rimette a posto
	end
	prey.model.Parent = if throw.full then world else nil
	local passed = 0
	local far = 0 -- quanto è lontana l'epoca che si attraversa: più lontano, colpi più grandi
	local punch = if Lens.calm then 0 else 1 -- con meno movimento il campo visivo non scatta
	local braked, brakeAt, caughtAt = false, math.huge, math.huge
	local kick, kickAt = 0, -1
	local top, low = WHITE, WHITE
	local fresh = true -- il cielo prende il colore dell'epoca di colpo, invece di sfumare
	Effects.shake = 1

	local total = seconds + breach
	local cut, gap = seconds, 0
	if cast and ahead and cast.gap > 0 then
		cut, gap = cast.cross, cast.gap
	end
	local slowFrom = if gap > 0 then cut + gap + (seconds - cut - gap) * 0.65 else seconds * SLOW
	local grabFrom = total - math.min(GRAB, (total - slowFrom) * 0.9)
	local pace = if throw.full or rider then math.min(slowFrom / throw.era, 1) else 0
	local scene: Present.Scene? -- il pezzo che si gira nella piazza vera
	local before = 0

	-- corpo invisibile, scia e nastri attorno a lui
	local function braid(place: CFrame, time: number)
		body.CFrame = place
		for index, ribbon in ribbons do
			local angle = time * 11 + index * math.pi
			local radius = if index == 3 then 0 else 7.5
			local center = Vector3.new(math.cos(angle) * radius, math.sin(angle) * radius, 1)
			local half = if index == 3 then Vector3.new(0, 2.4, 0) else Vector3.new(0, 0.6, 0)
			ribbon.top.Position, ribbon.low.Position = center + half, center - half
		end
	end
	local function dye(era: number)
		local eraColor = Color3.fromHex(Config.eras[era].color)
		for index, ribbon in ribbons do
			ribbon.trail.Color = ColorSequence.new(eraColor:Lerp(WHITE, if index == 2 then 0.5 else 0.2), eraColor)
		end
		weather.Color = ColorSequence.new(eraColor:Lerp(WHITE, 0.3), eraColor)
		if net then
			net:dye(opposite(vivid(Color3.fromHex(LOOKS[Config.eras[era].id].low))))
		end
	end
	-- il cielo segue la camera e sfuma nei colori dell'epoca; `hands` è l'ora sul sole
	local function surround(depth: number, time: number, era: number, blend: number, hands: number)
		local look = LOOKS[Config.eras[era].id]
		blend = if fresh then 1 else blend
		fresh = false
		top, low = top:Lerp(vivid(Color3.fromHex(look.top)), blend), low:Lerp(vivid(Color3.fromHex(look.low)), blend)
		local around = TRACK * CFrame.new(0, 0, -depth)
		for _, item in sky do
			item.part.CFrame = around * item.offset
			item.part.Color = glow(low:Lerp(top, item.height))
		end
		for index, item in sun do
			local center = around * CFrame.new(0, 96, 14 - FAR)
			item.part.CFrame = center * CFrame.Angles(0, 0, hands * (item.spin or 0)) * item.offset
			item.part.Color = if index == 1 then glow(low:Lerp(WHITE, 0.55)) else top:Lerp(low, 0.25)
		end
		local air = weather.Parent :: BasePart
		air.CFrame = around * CFrame.new(0, 56, -120) -- in alto: le particelle non passano mai davanti alla rete
		raise(depth, time)
	end
	-- L'ombra: gironzola e saltella; quando la rete si apre si accorge, e si ferma. Restituisce dov'è, con l'alto verso la corda.
	local function lurk(time: number, share: number): CFrame
		local free = 1 - smooth(share / 0.4)
		local hop = math.abs(math.sin(time * 5.2)) * 1.6 * free
		local center = TRACK * CFrame.new(math.sin(time * 2.6) * 6 * free, hop - 8.5, -depthOf(lair))
		-- trotta di lato guardando chi arriva; sotto la rete si volta e resta di sasso
		Alive.play(prey.entry, if free > 0.3 then "passo" else "idle", time)
		local turn = math.cos(time * 2.6) * 0.6 * free
		Alive.drive(prey.entry, center * CFrame.new(0, -5.5, 0) * CFrame.Angles(0, turn, 0), time)
		Alive.flush()
		for _, eye in prey.eyes do
			eye.part.CFrame = prey.head.CFrame * eye.offset
		end
		return center * CFrame.Angles(0.35, 0, 0)
	end
	-- Un passo nella piazza vera. Vero quando è finito.
	local function outside(make: () -> Present.Scene, time: number, delta: number, length: number): boolean
		if time >= length then
			if scene then
				scene.finish()
				scene = nil
				return true
			end
			return false
		end
		if not scene then
			dive(false)
			scene = make()
		end
		(scene :: Present.Scene).step(time, delta)
		return false
	end

	-- `to` è dove si arriva, `at` va da 0 a 1: accelera alle porte e rallenta in mezzo alle epoche
	local function run(start: number, to: number, at: number): number
		local course = start + (to - start) * (at * 0.92 + 0.08 * at * at * (3 - 2 * at))
		return course
			+ RAMP
				* smooth((to - course) / 140)
				* SECTION
				/ (2 * math.pi)
				* math.sin(course / SECTION * 2 * math.pi)
	end

	local reached = lair -- da dove si riparte
	local closed = false
	local ok, problem = pcall(Effects.animate, total, function(progress: number, time: number)
		local delta = time - before
		before = time
		if gap > 0 and cast and time >= cut then -- il presente
			if
				outside(function()
					return Present.cross(throw, (cast :: Cast).net, shoot)
				end, time - cut, delta, gap)
			then
				dive(true)
				fresh = true
				Overlay.lines(1)
				Sound.play("tunnel", 1.2)
			end
			if scene then
				onMove(Config.past, 0, false, time, 1) -- oggi: zero anni
				return
			end
		end
		local course
		if not throw.full then
			course = from + (stop - from) * progress
		elseif gap > 0 and time < cut then
			course = run(from, EDGE - 1, time / cut)
		elseif time < slowFrom then
			local since = if gap > 0 then cut + gap else 0
			course = run(if gap > 0 then EDGE else from, slowAt, (time - since) / (slowFrom - since))
		else
			course = slowAt + 14 * (time - slowFrom) / (total - slowFrom)
		end
		local slow = if throw.full then smooth((time - slowFrom + 0.12) / 0.4) else 0
		local era, years = when(throw, course)
		local depth = depthOf(course)
		local since = math.exp(-5 * (time - kickAt))

		-- chi viaggia serpeggia sul fiume
		local place = TRACK
			* CFrame.new(math.sin(time * 2.3) * 5 * (1 - slow), math.sin(time * 3.1) * 2.2 * (1 - slow), -depth)
		braid(place, time)
		local share = if throw.full then math.clamp((time - grabFrom) / (total - grabFrom - 0.06), 0, 1) else 0
		local lairAt = if throw.full then lurk(time, share) else nil
		if net then
			if share > 0 and lairAt then
				net:grab(lairAt, PREY, share)
			else
				net:fly(place, math.min(0.35 + time * 2, 1), time)
			end
			net:rope((TRACK * CFrame.new(3, -9, 45 - depth)).Position)
			net:step(delta)
		elseif rider then
			local spin =
				CFrame.Angles(math.sin(time * 5) * 0.5 - 0.35, time * 7 * (1 - 0.8 * slow), math.cos(time * 4) * 0.4)
			rider:ScaleTo(1.7 + 0.6 * since)
			rider:PivotTo(place * spin * CFrame.new(0, -3.6, 0))
			Alive.pose(entry :: any, time)
		end

		-- la camera: una ripresa diversa per epoca. Davanti all'ombra, effetto vertigine: la rete resta grande uguale, l'ombra incombe
		local along = course / SECTION
		local now = SHOTS[math.floor(along) % #SHOTS + 1]
		local swoop = math.sin(math.clamp((along % 1 - 0.1) / 0.9, 0, 1) * math.pi) ^ 2 * pace * (1 - slow)
		local turn = LEVEL.turn + (now.turn - LEVEL.turn) * swoop + 0.16 * slow
		local burst = math.exp(-5 * time) -- appena dentro: il risucchio dello strappo
		local jolt = math.exp(-7 * math.max(time - brakeAt, 0)) * (if braked then 1 else 0)
		local snap = if closed then math.exp(-9 * (time - caughtAt)) else 0
		local fov = LEVEL.fov + (now.fov - LEVEL.fov) * swoop + 6 * progress
		fov += punch * ((10 + 12 * far) * since + 30 * burst)
		fov += (46 - fov) * slow - punch * (12 * jolt + 9 * snap)
		local back = LEVEL.back + (now.back - LEVEL.back) * swoop + punch * (9 * since - 14 * burst)
		back += (22 * Lens.dolly(LEVEL.fov, 46) - back) * slow
		local up = LEVEL.up + (now.up - LEVEL.up) * swoop - 2 * slow
		local eye = CFrame.new(0, 0, -depth) * CFrame.Angles(0, turn, 0) * CFrame.new(0, up, back)
		local target = Vector3.new(0, -2 - 2 * slow, -depth - 34 + 14 * slow) -- un po' in giù: la rete resta sopra alla scritta degli anni
		local roll = CFrame.Angles(0, 0, -turn * 0.35 + punch * (kick * since * (0.3 + 0.4 * far) - 0.5 * burst))
		shoot(
			TRACK * CFrame.lookAt(eye.Position, target) * roll,
			fov,
			if slow > 0.2 then (lairAt or place).Position else nil
		)

		surround(depth, time, era, 0.12, time)

		if era > passed then
			passed = era
			local eraColor = Color3.fromHex(Config.eras[era].color)
			kick, kickAt = if era % 2 == 0 then 1 else -1, time
			far = (era - 1) / (#Config.eras - 1)
			Lens.look("travel", Color3.fromHex(LOOKS[Config.eras[era].id].low), 0.5)
			Lens.pulse(5)
			if throw.full and era > 1 and not Lens.calm then
				Overlay.flash(eraColor, 0.3, 0.3 + 0.4 * far)
				Effects.shockwave(place * CFrame.Angles(math.pi / 2, 0, 0), eraColor, 30 + 45 * far, 0.5)
			end
			dye(era)
			Sound.play("era", 0.8 + era * 0.07)
			Sound.buzz("tap")
			Effects.shake = math.max(Effects.shake, 0.4 + 0.8 * far)
			onMove(era, years, true, time, 0)
		else
			onMove(era, years, false, time, math.clamp(course / SECTION - era + 1, 0, 1), braked)
		end

		if throw.full and time >= slowFrom and kick ~= 0 then -- qualcosa si muove, là in fondo
			kick = 0
			braked, brakeAt = true, time
			Sound.play("zoom", 0.55)
			Sound.play("riser", 1.6, 0.8)
			Sound.buzz("hit")
			Effects.shake = math.max(Effects.shake, 0.8)
			Overlay.streak(color)
			Overlay.lines(0)
			Overlay.bars(true, true)
			Overlay.focus(true)
			Lens.look("grab", COLD, 0.35)
			if net then
				net:dye(AMBER)
			end
		end
		if share > 0.85 and not closed then
			closed, caughtAt = true, time
			Effects.shake = 1.2 + 0.6 * far
			Lens.pulse(8)
			Overlay.streak(AMBER)
			if lairAt then
				Effects.shockwave(lairAt, AMBER, 26 + 20 * far, 0.45)
			end
			Sound.play("slam", 1.1)
			Sound.moment("catch", "swing", 0.7)
			Sound.buzz("hit")
		end
	end)

	if ok and cast and throw.full then
		ok, problem = pcall(function()
			local here, pulled, beats = throw.era, false, 0
			local clock = total -- l'ora del mondo: quasi ferma, poi corre
			local pullFor = cast.back - HANG - OUT
			prey.model.Parent = nil -- adesso è nella rete, dove tutte le ombre sono uguali
			cast.begin()
			Lens.look("haul", AMBER, 0.3)
			before = 0
			Effects.animate(cast.back, function(_, time)
				local delta = time - before
				before = time
				if time >= HANG + pullFor then -- il Portale la sputa fuori
					outside(function()
						return Present.out(cast.net, OUT, shoot)
					end, math.min(time - HANG - pullFor, OUT - 1e-3), delta, OUT)
					onMove(1, Config.eras[1].to, false, total + time, 0)
					return
				end
				-- silenzio, il cuore, la corda tesa; poi lo strappo: sempre più veloce, e un filo più piano all'arrivo
				local at = math.clamp((time - HANG) / pullFor, 0, 1)
				local gone = at ^ 2 * (2.1 - 1.1 * at)
				local course = reached + (-40 - reached) * gone
				local depth = depthOf(course)
				local era, years = when(throw, course)
				local rush = smooth(at * 5) * (1 - smooth((at - 0.85) / 0.15))
				clock += delta * (if pulled then 3 else 0.2)
				local place = TRACK * CFrame.new(math.sin(clock * 2.3) * 4 * rush, -8.5 * (1 - smooth(at * 6)), -depth)
				braid(place, -clock)

				-- la camera indietreggia davanti alla rete: il mondo si allontana, come un film riavvolto
				local settle = smooth(time / HANG)
				local spin = math.sin(at * math.pi) * 0.5 * (if throw.era % 2 == 0 then 1 else -1)
				local eye = CFrame.new(0, 0, -depth)
					* CFrame.Angles(0, spin, 0)
					* CFrame.new(0, 6 - 3 * rush, 28 + 6 * rush)
				local frame = CFrame.lookAt(eye.Position, Vector3.new(0, place.Y - TRACK.Y + 1, -depth))
					* CFrame.Angles(0, 0, math.sin(at * math.pi) * -0.22)
				shoot(TRACK * frame, 52 - 8 * settle + 40 * rush, place.Position)

				cast.net:sack(place * CFrame.Angles(0.35 + 0.6 * rush, 0, 0), PREY, if pulled then 1 else 0.12, time)
				cast.net:rope((TRACK * eye * CFrame.new(3, -9, 4)).Position)
				cast.net:step(delta)

				surround(depth, clock, era, 0.2, total - time * 5)
				if beats < 2 and time >= 0.12 + beats * 0.3 then
					beats += 1
					Sound.play("heart", 0.8 + beats * 0.1)
					Sound.buzz("tap")
				end
				if not pulled and time >= HANG then
					pulled = true
					Overlay.lines(1)
					Overlay.streak(AMBER)
					Lens.pulse(7)
					Effects.shake = 1.4
					Effects.shockwave(place * CFrame.Angles(math.pi / 2, 0, 0), AMBER, 46, 0.5)
					Sound.play("tunnel", 1.7)
					Sound.play("zoom", 1.5)
					Sound.buzz("hit")
				end
				if era < here then
					here = era
					Lens.pulse(4)
					Sound.play("era", 1.9 - (throw.era - era) * 0.09, 0.8)
					onMove(era, years, true, total + time, 1)
				else
					onMove(era, years, false, total + time, math.clamp(course / SECTION - era + 1, 0, 1))
				end
			end)
		end)
	end

	if scene then
		scene.finish()
	end
	body:Destroy()
	if rider then
		rider:Destroy()
	end
	world.Parent = nil
	weather.Rate = 0
	atmosphere.Density = HAZE
	Overlay.lines(0)
	if rider then
		Overlay.flash(color, 0.4, 0.5)
	end
	if not ok then
		error(problem, 0)
	end
end

return Trip
