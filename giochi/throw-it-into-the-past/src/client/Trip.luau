--!strict
-- Il viaggio nel tempo: l'oggetto corre sul fiume degli anni, ogni epoca sorge da terra al suo passaggio
-- e a ogni porta lui invecchia. Alla fine sfonda l'anello che chiude il passato.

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
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build
local vivid = require(ReplicatedStorage.Shared.Vivid)
local glow = require(ReplicatedStorage.Shared.Glow)

local TRACK = CFrame.new(0, 4000, 0) -- si percorre verso -Z
local SECTION = 240 -- lunghezza di un'epoca
local GAP = 1400 -- tra la fine del passato e l'inizio del futuro: da uno non si vede l'altro
local GATE = 19
local SLOW = Config.orb.before -- da questa frazione della corsa rallenta davanti all'anello
local PLUNGE, BREAK = 0.58, 0.35 -- frazioni di ciò che resta: quando si tuffa, e quando del tuffo sfonda l'anello
local RAMP = 0.45 -- quanto accelera alle porte e rallenta in mezzo alle epoche
local FAR = 460 -- distanza del cielo
local BANDS, PANELS, BAND_HEIGHT = 9, 7, 86
local WHITE = Color3.new(1, 1, 1)

type Look = { top: string, low: string, land: string }
local LOOKS: { [string]: Look } = {
	grandpa = { top = "5A3BB0", low = "FFB061", land = "D9833B" },
	pirate = { top = "0B63B5", low = "86F5E2", land = "17A2B8" },
	samurai = { top = "5B1F6B", low = "FFC2D4", land = "E58BA6" },
	castle = { top = "3A2AA8", low = "D3AEFF", land = "54BF63" },
	viking = { top = "0E3A5C", low = "9BF0D2", land = "4E7F73" },
	pharaoh = { top = "D9602B", low = "FFE58F", land = "F2BE55" },
	atlantis = { top = "06266B", low = "5FF0E0", land = "1F9EA8" },
	ice = { top = "2456D6", low = "D8F6FF", land = "DDF3FF" },
	dino = { top = "0F7F6B", low = "DCFF86", land = "46AE43" },
	lava = { top = "2E0620", low = "FF6B2A", land = "451A1C" },
	space = { top = "080426", low = "A834FF", land = "24104F" },
	neon = { top = "0A0638", low = "FF3FA8", land = "2A1B6E" },
	robot = { top = "1E88D6", low = "FFE3A8", land = "D9E3EE" },
	mars = { top = "5A1B3A", low = "FFB27A", land = "C4532F" },
	["end"] = { top = "3A2E7A", low = "FFF3D9", land = "F1E9FF" },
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

-- Dove comincia il viaggio verso il passato o verso il futuro, e dove comincia un'epoca.
local function origin(ahead: boolean): number
	return if ahead then Config.past * SECTION + GAP else 0
end
local function depthOf(era: number): number
	local ahead = Rules.isAhead(era)
	return origin(ahead) + (era - 1 - Rules.before(ahead)) * SECTION
end

-- Le cose che sorgono da terra quando l'oggetto si avvicina
type Riser = { model: Model, home: CFrame, depth: number, height: number, shown: number, entry: any? }
local risers: { Riser } = {}
local function riser(name: string, x: number, depth: number, scale: number, land: Color3, dark: Color3?)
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
local ring: { { part: BasePart, home: CFrame, spin: Vector3 } } = {}
local weather: ParticleEmitter
local built = false

local Trip = { LOOKS = LOOKS }

function Trip.build()
	for era, info in Config.eras do
		local look = LOOKS[info.id]
		local color = Color3.fromHex(info.color)
		local depth = depthOf(era)
		local start = TRACK * CFrame.new(0, 0, -depth)
		local middle = start * CFrame.new(0, 0, -SECTION / 2)
		local land = vivid(Color3.fromHex(look.land))
		for strip = 1, 6 do -- strisce chiare e scure: fanno sentire la velocità
			local at = start * CFrame.new(0, -17, -(strip - 0.5) * SECTION / 6)
			local shade = if strip % 2 == 0 then land else land:Lerp(Color3.new(), 0.13)
			block(Vector3.new(FAR * 2, 4, SECTION / 6), at, shade)
		end
		block(Vector3.new(24, 1, SECTION), middle * CFrame.new(0, -14.8, 0), color:Lerp(WHITE, 0.45), true)
		block(Vector3.new(22, 1, SECTION), middle * CFrame.new(0, -14.6, 0), color:Lerp(Color3.new(), 0.25))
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
		riser(`era_{info.id}`, left * 92, depth + 0.58 * SECTION, 2.1, land)
		local dark = vivid(Color3.fromHex(look.top)):Lerp(Color3.new(), 0.45)
		for index = 1, 3 do
			local object = Config.objects[(era * 3 + index * 2) % #Config.objects + 1]
			local far = index == 2
			local x, scale = -left * (if far then 120 else 66), if far then 12 else 6.5
			riser(Rules.key(object.id, info.id), x, depth + (index * 0.3 - 0.05) * SECTION, scale, land, dark)
		end
		task.wait() -- un'epoca per fotogramma: l'ingresso nel gioco resta fluido
	end
	for _, last in { Config.past, #Config.eras } do -- oltre l'ultima epoca la terra continua
		block(
			Vector3.new(FAR * 2, 4, FAR * 2),
			TRACK * CFrame.new(0, -17, -depthOf(last) - SECTION - FAR),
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
	if Meshes.models.gate_ring then
		for index, part in build("gate_ring", CFrame.identity, 1):GetChildren() :: { any } do
			part.CastShadow = false
			ring[index] = {
				part = part,
				home = part.CFrame,
				spin = Vector3.new(math.sin(index * 2.1), math.cos(index * 1.3), math.sin(index)) * 5,
			}
		end
	end
	built = true
end

local HANG = 0.42 -- il respiro prima del ritorno
local GOLD = Color3.fromHex("FFC629")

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

-- Gli anni e l'epoca a questa profondità, mai oltre il lancio.
local function when(throw: Net.Throw, depth: number): (number, number)
	local ahead = Rules.isAhead(throw.era)
	local before = Rules.before(ahead)
	local at = math.clamp((depth - origin(ahead)) / SECTION, 0, throw.era - before - 0.001)
	local era = before + math.floor(at) + 1
	local info = Config.eras[era]
	return era, math.min(info.from * (info.to / info.from) ^ (at % 1), throw.years)
end

-- `onMove`: epoca, anni, epoca appena cambiata, secondi dall'inizio, frazione dell'epoca.
export type Move = (number, number, boolean, number, number) -> ()

-- `seconds` è la corsa con le sfere, `breach` il rallentatore in più davanti all'anello.
-- `rider`: chi viaggia al posto dell'oggetto, attraverso tutte le epoche fino a quella d'arrivo.
-- `home`: dopo l'anello il tempo si riavvolge e il reperto, ancora in ombra, torna al presente attraverso le stesse epoche.
export type Home = { seconds: number, key: string, begin: () -> () }
function Trip.run(
	throw: Net.Throw,
	seconds: number,
	breach: number,
	shoot: (CFrame, number, Vector3?) -> (),
	onMove: Move,
	rider: Model?,
	home: Home?
)
	while not built do
		task.wait()
	end
	world.Parent = workspace
	atmosphere.Density = 0 -- la foschia della mappa coprirebbe il cielo del viaggio
	local color = Color3.fromHex(Config.eras[throw.era].color)
	Overlay.flash(WHITE, 0.35)
	Overlay.lines(1)
	Sound.play("tunnel", if throw.full then 0.85 else 1.2)

	-- Il corpo invisibile che porta scia, nastri e luce; sopra, le forme che l'oggetto prende invecchiando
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
		trail.Parent = body
		ribbons[index] = { top = top, low = low, trail = trail }
	end
	local dust = Effects.dust(body, WHITE, 90)
	local forms: { { model: Model, entry: any } } = {}
	local function form(index: number)
		local current = forms[index]
		for other, item in forms do
			item.model.Parent = if other == index then world else nil
		end
		return current
	end
	if rider then
		forms[1] = { model = rider, entry = Alive.entry(rider) }
	end
	local ahead = Rules.isAhead(throw.era)
	local before = Rules.before(ahead)
	for index = 1, if rider then 0 elseif throw.full then throw.era - before else 1 do
		local name = if index == 1 then throw.object else Rules.key(throw.object, Config.eras[before + index - 1].id)
		local model = build(name, TRACK, 2)
		forms[index] = { model = model, entry = Alive.entry(model) }
	end
	local shape = form(1)
	local escort: { Model } = {} -- gli altri oggetti dello stesso lancio: gli girano attorno fino all'anello
	for index, extra in throw.rest or {} do
		escort[index] = build(extra.object, TRACK, 1.1)
		escort[index].Parent = world
	end

	local finish = depthOf(throw.era) + SECTION
	local from = if throw.full or rider then origin(ahead) - 70 else finish - SECTION - 60
	local start = origin(ahead)
	local slowAt, stop = finish - 58, finish - 60 -- `stop` è dei doppioni: niente anello
	for _, item in risers do
		item.shown = -1 -- ogni viaggio li rimette a posto
	end
	for _, piece in ring do
		piece.part.Parent = if throw.full then world else nil
		piece.part.CFrame = TRACK * CFrame.new(0, 0, -finish) * piece.home
	end
	local passed, brokenAt = before, nil :: number?
	local kick, kickAt = 0, -1
	local top, low = WHITE, WHITE
	Effects.shake = 1
	weather.Rate = if throw.full then 45 else 0

	local total = seconds + breach
	local slowFrom = seconds * SLOW
	local plungeFrom = slowFrom + (total - slowFrom) * PLUNGE
	local pace = if throw.full or rider then math.min(slowFrom / math.max(throw.era - before, 1), 1) else 0

	-- corpo invisibile, scia e nastri attorno a lui
	local function braid(place: CFrame, time: number)
		body.CFrame = place
		for index, ribbon in ribbons do
			local angle = time * 11 + index * math.pi
			local radius = if index == 3 then 0 else 3.4
			local center = Vector3.new(math.cos(angle) * radius, math.sin(angle) * radius, 1)
			local half = if index == 3 then Vector3.new(0, 2.4, 0) else Vector3.new(0, 1, 0)
			ribbon.top.Position, ribbon.low.Position = center + half, center - half
		end
	end
	local function dye(eraColor: Color3)
		for index, ribbon in ribbons do
			ribbon.trail.Color = ColorSequence.new(
				if index == 1 then WHITE else eraColor,
				eraColor:Lerp(WHITE, if index == 2 then 0.5 else 0)
			)
		end
		dust.Color = ColorSequence.new(WHITE, eraColor)
		weather.Color = ColorSequence.new(eraColor:Lerp(WHITE, 0.5), eraColor)
	end
	-- il cielo segue la camera e sfuma nei colori dell'epoca; `hands` è l'ora sul sole
	local function surround(depth: number, time: number, era: number, blend: number, hands: number)
		local look = LOOKS[Config.eras[era].id]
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
		air.CFrame = around * CFrame.new(0, 14, -120)
		raise(depth, time)
	end
	-- l'anello in pezzi: `gone` sono i secondi dall'esplosione, 0 è intero
	local center = TRACK * CFrame.new(0, 0, -finish)
	local function scatter(gone: number)
		local flown = 0.13 * (1 - math.exp(-16 * gone)) + 0.4 * gone -- esplode, poi le schegge galleggiano al rallentatore
		for _, piece in ring do
			local away = Vector3.new(piece.home.X, piece.home.Y, 0)
			local push = (if away.Magnitude > 0.1 then away.Unit else Vector3.yAxis) * 70 + Vector3.new(0, 0, 45)
			local tumble = piece.spin * flown
			piece.part.CFrame = center
				* CFrame.new(piece.home.Position + push * flown)
				* CFrame.Angles(tumble.X, tumble.Y, tumble.Z)
				* piece.home.Rotation
		end
	end
	local reached = finish -- dove si è arrivati, per ripartire da lì

	local ok, problem = pcall(Effects.animate, total, function(progress: number, time: number)
		local depth
		if not throw.full then
			depth = from + (stop - from) * progress
		elseif time < slowFrom then
			local at = time / slowFrom
			depth = from + (slowAt - from) * (at * 0.92 + 0.08 * at * at * (3 - 2 * at))
			local hold = smooth((slowAt - depth) / 140) -- l'ultimo tratto è già del rallentatore
			depth += RAMP * hold * SECTION / (2 * math.pi) * math.sin((depth - start) / SECTION * 2 * math.pi)
		elseif time < plungeFrom then
			depth = slowAt + 14 * (time - slowFrom) / (plungeFrom - slowFrom)
		else
			local at = (time - plungeFrom) / (total - plungeFrom)
			depth = if at < BREAK
				then slowAt + 14 + (finish - 3 - slowAt - 14) * (at / BREAK) ^ 2.2
				else finish - 3 + 26 * (1 - (1 - (at - BREAK) / (1 - BREAK)) ^ 2) -- fra le schegge il tempo si allunga
		end
		local slow = if throw.full
			then smooth((time - slowFrom + 0.12) / 0.4) * (1 - smooth((time - plungeFrom) / 0.16))
			else 0
		local era, years = when(throw, depth)
		local since = math.exp(-5 * (time - kickAt))

		-- l'oggetto: serpeggia sul fiume, rotola e si gonfia a ogni porta
		local place = TRACK
			* CFrame.new(math.sin(time * 2.3) * 5 * (1 - slow), math.sin(time * 3.1) * 2.2 * (1 - slow), -depth)
		braid(place, time)
		shape.model:ScaleTo((if rider then 1.7 else 1) + 0.6 * since)
		local spin =
			CFrame.Angles(math.sin(time * 5) * 0.5 - 0.35, time * 7 * (1 - 0.8 * slow), math.cos(time * 4) * 0.4)
		shape.model:PivotTo(place * spin * CFrame.new(0, -3.6, 0))
		Alive.pose(shape.entry, time)
		for index, other in escort do
			local turn = index / #escort * math.pi * 2 - time * 1.7
			local radius = 8 + math.sin(time * 2 + index) * 0.8
			other:PivotTo(
				place
					* CFrame.new(math.cos(turn) * radius, math.sin(turn) * radius * 0.7, 1.5)
					* CFrame.Angles(time * 3, time * 2 + index, 0)
			)
		end

		-- la camera: una ripresa diversa per epoca. Davanti all'anello, effetto vertigine: lui resta grande uguale, l'anello incombe
		local along = (depth - start) / SECTION
		local now = SHOTS[math.floor(along) % #SHOTS + 1]
		local swoop = math.sin(math.clamp((along % 1 - 0.1) / 0.9, 0, 1) * math.pi) ^ 2 * pace * (1 - slow)
		local turn = LEVEL.turn + (now.turn - LEVEL.turn) * swoop + 0.16 * slow
		local fov = LEVEL.fov + (now.fov - LEVEL.fov) * swoop + 14 * since + 6 * progress
		fov += (46 - fov) * slow
		local back = LEVEL.back + (now.back - LEVEL.back) * swoop + 9 * since
		back += (22 * Lens.dolly(LEVEL.fov, 46) - back) * slow
		local up = LEVEL.up + (now.up - LEVEL.up) * swoop - 4 * slow
		local eye = CFrame.new(0, 0, -depth) * CFrame.Angles(0, turn, 0) * CFrame.new(0, up, back)
		local target = Vector3.new(0, 3 * slow - 2, -depth - 34 + 14 * slow) -- un po' in giù: lui resta sopra alla scritta degli anni
		local roll = CFrame.Angles(0, 0, -turn * 0.35 + kick * since * 0.4)
		shoot(TRACK * CFrame.lookAt(eye.Position, target) * roll, fov, if slow > 0.2 then place.Position else nil)

		surround(depth, time, era, if passed == before then 1 else 0.12, time)
		reached = depth

		if era > passed then
			passed = era
			local eraColor = Color3.fromHex(Config.eras[era].color)
			kick, kickAt = if era % 2 == 0 then 1 else -1, time
			Lens.look("travel", Color3.fromHex(LOOKS[Config.eras[era].id].low), 0.5)
			Lens.pulse(5)
			if throw.full and era > before + 1 then
				shape = form(era - before)
				Overlay.flash(eraColor:Lerp(WHITE, 0.5), 0.3, 0.55)
				Effects.stars(place.Position, eraColor, 2)
				Effects.shockwave(place * CFrame.Angles(math.pi / 2, 0, 0), eraColor, 30, 0.5)
			end
			dye(eraColor)
			Sound.play("era", 0.8 + (era - before) * 0.12)
			Sound.buzz("tap")
			Effects.shake = math.max(Effects.shake, 0.6)
			onMove(era, years, true, time, 0)
		else
			onMove(era, years, false, time, math.clamp((depth - depthOf(era)) / SECTION, 0, 1))
		end

		if throw.full and time >= slowFrom and kick ~= 0 then -- il fiato sospeso prima del colpo
			kick = 0
			Sound.play("riser", 1.6, 0.8)
			Overlay.lines(0)
			Overlay.bars(true, true)
			Lens.look("hush", color, 0.3)
		end
		if throw.full and not brokenAt and depth >= finish - 3 then
			brokenAt = time
			Overlay.lines(1)
			Overlay.bars(true)
			Overlay.flash(WHITE, 0.3, 0.8)
			Overlay.streak(color)
			Lens.look("burst", color, 0.1)
			Lens.pulse(8)
			Effects.shake = 2.2
			Effects.stars(place.Position, color, 4)
			Effects.shockwave(place * CFrame.Angles(math.pi / 2, 0, 0), WHITE, 60, 0.5)
			Sound.play("shatter", 0.8, 1.2)
			Sound.play("boom")
			Sound.buzz("boom")
		end
		if throw.full and brokenAt then
			scatter(time - brokenAt)
		elseif throw.full then
			for _, piece in ring do
				piece.part.CFrame = center * CFrame.Angles(0, 0, time * 0.7) * piece.home
			end
		end
	end)

	for _, other in escort do -- oltre l'anello ognuno segue la sua strada: si ritrovano a casa
		other:Destroy()
	end
	if ok and home then
		ok, problem = pcall(function()
			-- il reperto c'è già, ma è solo un'ombra con le crepe di luce: lo si scopre a casa
			local shadow = build(home.key, TRACK, 2)
			for _, part in shadow:GetChildren() :: { any } do
				if part.Material ~= Enum.Material.Neon then
					part.Material, part.Reflectance = Enum.Material.SmoothPlastic, 0.12
					part.Color = Color3.fromHex("140C2A"):Lerp(color, 0.1)
				else
					part.Color = glow(color)
				end
			end
			table.insert(forms, { model = shadow, entry = Alive.entry(shadow) })
			shape = form(#forms)
			local broken = if brokenAt then total - brokenAt else 0.4
			local finishAt = start - 40 -- appena prima della prima porta: il presente
			local here, pulled = throw.era, false
			local clock, before = total, 0 -- l'ora del mondo: quasi ferma, poi corre
			home.begin()
			Overlay.lines(0)
			Lens.look("hush", color, 0.15)
			Sound.play("riser", 2.2, 0.9)
			Effects.animate(home.seconds, function(progress, time)
				-- un respiro sospeso nel punto più lontano, poi lo strappo: sempre più veloce, e un filo più piano all'arrivo
				local at = math.clamp((time - HANG) / (home.seconds - HANG), 0, 1)
				local gone = if time < HANG then 0 else at ^ 2 * (2.1 - 1.1 * at)
				local depth = reached + 6 * math.min(time / HANG, 1) * (1 - at) + (finishAt - reached) * gone
				local era, years = when(throw, depth)
				local rush = smooth(at * 5) * (1 - smooth((at - 0.85) / 0.15))
				clock += (time - before) * (if pulled then 3 else 0.2)
				before = time
				local place = TRACK
					* CFrame.new(math.sin(clock * 2.3) * 4 * rush, math.sin(clock * 3.1) * 2 * rush, -depth)
				braid(place, -clock)
				shape.model:ScaleTo(1 + 0.12 * math.sin(time * 14) * (1 - rush)) -- batte come un cuore
				shape.model:PivotTo(
					place * CFrame.Angles(0.35, -clock * 5, math.cos(clock * 3) * 0.3) * CFrame.new(0, -3.6, 0)
				)
				Alive.pose(shape.entry, clock)

				-- la camera indietreggia davanti a lui: il mondo si allontana, come un film riavvolto
				local settle = smooth(time / HANG)
				local spin = math.sin(at * math.pi) * 0.5 * (if throw.era % 2 == 0 then 1 else -1)
				local eye = CFrame.new(0, 0, -depth)
					* CFrame.Angles(0, spin, 0)
					* CFrame.new(0, 6 - 3 * rush, 20 + 8 * rush)
				local frame = CFrame.lookAt(eye.Position, Vector3.new(0, 0.5, -depth))
					* CFrame.Angles(0, 0, math.sin(at * math.pi) * -0.22)
				shoot(TRACK * frame, 52 - 8 * settle + 40 * rush, place.Position)

				surround(depth, clock, era, 0.2, total - time * 5)
				scatter(math.max(broken * (1 - smooth((time - HANG * 0.55) / 0.34)), 0)) -- le schegge tornano al loro posto
				if not pulled and time >= HANG then
					pulled = true
					Overlay.lines(1)
					Overlay.streak(GOLD)
					Overlay.flash(GOLD, 0.25, 0.4)
					Lens.look("burst", color, 0.1)
					Lens.pulse(7)
					Effects.shake = 1.4
					Effects.shockwave(center * CFrame.Angles(math.pi / 2, 0, 0), GOLD, 46, 0.5)
					Sound.play("tunnel", 1.7)
					Sound.play("zoom", 1.5)
					Sound.buzz("hit")
				end
				if era < here then
					here = era
					local eraColor = Color3.fromHex(Config.eras[era].color)
					dye(eraColor)
					Lens.pulse(4)
					Lens.look("travel", Color3.fromHex(LOOKS[Config.eras[era].id].low), 0.2)
					Sound.play("era", 1.9 - (throw.era - era) * 0.09, 0.8)
					onMove(era, years, true, total + time, 1)
				else
					onMove(era, years, false, total + time, math.clamp((depth - depthOf(era)) / SECTION, 0, 1))
				end
			end)
		end)
	end

	weather.Rate = 0
	body:Destroy()
	for _, item in forms do
		item.model:Destroy()
	end
	world.Parent = nil
	atmosphere.Density = HAZE
	Overlay.lines(0)
	Overlay.flash(color:Lerp(WHITE, 0.6), 0.4)
	if not ok then
		error(problem, 0)
	end
end

return Trip
