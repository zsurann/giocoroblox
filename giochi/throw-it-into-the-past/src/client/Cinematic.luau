--!strict
-- Lo spettacolo di un lancio, visto solo da chi lancia: volo, viaggio nel tempo (Trip), rivelazione (Reveals), caduta nel museo.
-- Il palco si costruisce una volta sola, lontano dalla mappa.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Alive = require(script.Parent.Alive)
local Births = require(script.Parent.Births)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Forge = require(script.Parent.OddsWorld)
local Kit = require(script.Parent.StageKit)
local Lens = require(script.Parent.Lens)
local Pen = require(script.Parent.Pen)
local Net = require(ReplicatedStorage.Shared.Net)
local Overlay = require(script.Parent.Overlay)
local Reveals = require(script.Parent.Reveals)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Trip = require(script.Parent.Trip)
local Present = require(script.Parent.Present)
local TripHud = require(script.Parent.TripHud)
local Ui = require(script.Parent.Ui)
local Web = require(script.Parent.Web)
local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local glow = require(ReplicatedStorage.Shared.Glow)

local build = Builder.build
local WHITE = Color3.new(1, 1, 1)
local STAGE = CFrame.new(0, 4000, 2000)
local RAYS = 12
local FOV = 70
local BLACK = 0.32 -- secondi di buio prima del colpo di scena, per i reperti rari
local EXIT = 0.34 -- secondi: il reperto lascia il palco alla fine della rivelazione
local FALL = 0.42 -- quanto dura la sua caduta nel museo (Effects.slam)

local FLOOD = 0.3 -- in quanto la creatura appena nata ritrova tutti i suoi colori
local CROWN = 0.7 -- in quanto il reperto le si ricompone addosso

local TURN = math.pi * 2

-- Più è raro il reperto, più pezzi gli danzano attorno, fatti della materia da cui è appena uscito: ogni rivelazione ha la sua danza.
-- `move` riceve il pezzo (da 0 a 1 lungo il giro), i secondi dal colpo, il raggio e l'altezza del reperto.
type Dance = {
	mesh: string,
	size: number,
	colors: { string }?, -- senza, i colori della rarità
	move: (at: number, time: number, radius: number, height: number) -> CFrame,
}
local function ring(angle: number, radius: number, y: number): CFrame
	return CFrame.new(math.cos(angle) * radius, y, math.sin(angle) * radius)
end
local DANCES: { [string]: Dance } = {
	sand = {
		mesh = "chunk",
		size = 0.5,
		colors = { "F2C879", "FFE3A8" },
		move = function(at, time, radius, height)
			local up = (at + time * 0.3) % 1 -- un mulinello che sale
			return ring(at * TURN * 3 + time * 3.2, radius * (0.75 + 0.5 * up), up * height * 1.15)
				* CFrame.Angles(time * 4, at * 9, 0)
		end,
	},
	honey = {
		mesh = "drop",
		size = 0.09,
		colors = { "FFB83D", "FF9A1E" },
		move = function(at, time, radius, height)
			local fall = (at * 3.7 + time * 0.22) % 1 -- gocce lente, sospese
			return ring(at * TURN + time * 0.5, radius, height * (1.05 - 0.9 * fall ^ 2))
		end,
	},
	geode = {
		mesh = "shard",
		size = 0.75,
		move = function(at, time, radius, height)
			local angle = at * TURN + time * 0.7 -- una corona di cristalli puntata in fuori
			return ring(angle, radius * (1 + 0.08 * math.sin(time * 5 + at * 20)), height * 0.5)
				* CFrame.Angles(0, -angle, -math.pi / 2)
		end,
	},
	kaleido = {
		mesh = "kite",
		size = 0.5,
		colors = { "36DCFF", "FF5AB4", "FFD24A" },
		move = function(at, time, radius, height)
			local open = 1 + 0.22 * math.sin(time * 2.4) -- un fiore che si apre e si chiude dietro
			return CFrame.new(0, height * 0.5, -2)
				* CFrame.Angles(0, 0, at * TURN + time * 0.8)
				* CFrame.new(0, (radius + 1) * open, 0)
				* CFrame.Angles(0, time * 2, 0)
		end,
	},
	hole = {
		mesh = "spark",
		size = 0.5,
		colors = { "C79BFF", "7FD8FF", "FFF0C8" },
		move = function(at, time, radius, height)
			local angle = at * TURN + time * (2.2 + at) -- il disco di una galassia, inclinato
			return CFrame.new(0, height * 0.5, 0)
				* CFrame.Angles(0.45, 0, 0.3)
				* ring(angle, radius * (0.9 + at * 0.7), 0)
		end,
	},
	constellation = {
		mesh = "star",
		size = 0.34,
		colors = { "FFFFFF", "BFD9FF" },
		move = function(at, time, radius, height)
			local angle = at * TURN + time * 0.35 -- stelle quasi ferme, a gradini
			return ring(
				angle,
				radius * 1.15,
				height * (0.2 + 0.75 * (at * 5 % 1)) + 0.25 * math.sin(time * 2 + at * 30)
			) * CFrame.Angles(0, -angle, time)
		end,
	},
	shatter = {
		mesh = "shard",
		size = 0.6,
		colors = { "FFFFFF", "FF8AC8", "8FF5FF" },
		move = function(at, time, radius, height)
			local angle = at * TURN * 2 + time * 0.25 -- schegge sospese, il tempo per loro è fermo
			return ring(angle, radius * (1 + at * 0.6), height * (at * 7 % 1))
				* CFrame.Angles(at * 20 + time * 0.6, at * 13, time * 0.4)
		end,
	},
	midnight = {
		mesh = "spark",
		size = 0.55,
		colors = { "FFD86B", "C38BFF" },
		move = function(at, time, radius, height)
			local step = math.floor(time * 2) + math.min(time * 2 % 1 * 4, 1) -- scattano come i secondi
			local angle = at * TURN + step * TURN / 12
			return CFrame.new(0, height * 0.5, -1.5)
				* CFrame.new(math.sin(angle) * (radius + 0.8), math.cos(angle) * (radius + 0.8), 0)
		end,
	},
	phoenix = {
		mesh = "feather",
		size = 0.35,
		colors = { "FF7A2E", "FFC64A" },
		move = function(at, time, radius, height)
			local fall = (at + time * 0.2) % 1 -- piume che scendono dondolando
			local angle = at * TURN * 2 + math.sin(time * 1.6 + at * 9) * 0.7
			return ring(angle, radius * 1.1, height * (1.25 - 1.2 * fall))
				* CFrame.Angles(math.sin(time * 2 + at * 8) * 0.7, angle, 0.5)
		end,
	},
	origami = {
		mesh = "kite",
		size = 0.4,
		colors = { "FFF6E3", "F2563C", "FFC64A" },
		move = function(at, time, radius, height)
			local angle = at * TURN + time * 1.1 -- foglietti che planano in tondo
			return ring(angle, radius * 1.15, height * (0.55 + 0.35 * math.sin(time * 1.5 + at * 12)))
				* CFrame.Angles(math.pi / 2 + 0.4 * math.sin(time * 4 + at * 7), -angle, 0)
		end,
	},
	tide = {
		mesh = "drop",
		size = 0.07,
		colors = { "8FE9FF", "E8FCFF" },
		move = function(at, time, radius, height)
			local up = (at * 2.6 + time * 0.35) % 1 -- bolle che salgono
			return ring(at * TURN * 2 + math.sin(time * 2 + at * 9) * 0.3, radius, height * 1.2 * up)
		end,
	},
	cuckoo = {
		mesh = "star",
		size = 0.36,
		colors = { "FFD86B", "FFF6E3" },
		move = function(at, time, radius, height)
			local beat = math.abs(math.sin(time * 4 + (if at * 100 % 2 < 1 then 0 else math.pi / 2))) -- saltellano a tempo
			return ring(at * TURN + time * 1.2, radius, 0.4 + beat * height * 0.35)
		end,
	},
}
local ORBIT: Dance = {
	mesh = "star",
	size = 0.36,
	move = function(at, time, radius, height)
		local angle = at * TURN + time * 2.4
		return ring(angle, radius, height * (0.5 + 0.22 * math.sin(angle * 2 + at * 9)))
			* CFrame.Angles(0, time * 4 + at * 9, 0)
	end,
}

local Cinematic = {}

local scenery = Instance.new("Folder")
scenery.Name = "Cinematic"

local function block(size: Vector3, frame: CFrame, color: Color3, neon: boolean?, className: string?): BasePart
	local part = Instance.new((className or "Part") :: any) :: BasePart
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
	part.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	part.Color = color
	part.Size = size
	part.CFrame = frame
	part.Parent = scenery
	return part
end

local wheel = Instance.new("Model")
local pedestal = Instance.new("Model")
local rays: { BasePart } = {}
local backdrop: BasePart
local confettiSpot = STAGE * CFrame.new(0, 14, 2)
local function buildStage()
	backdrop = block(Vector3.new(420, 260, 1), STAGE * CFrame.new(0, 0, -44), WHITE, true)
	local center = STAGE * CFrame.new(0, 5, -42)
	local length = 190
	local height = length * math.tan(math.pi / RAYS)
	-- il cuneo ha la punta in (-Y, -Z): lo giro perché punti al centro e sia rivolto alla camera
	local flat = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, 0, -1), Vector3.yAxis, Vector3.xAxis)
	for index = 1, RAYS do
		local turn = CFrame.Angles(0, 0, index * 2 * math.pi / RAYS)
		local frame = center * turn * flat * CFrame.new(0, height / 2, length / 2)
		local ray = block(Vector3.new(1, height, length), frame, WHITE, true, "WedgePart")
		ray.Parent = wheel
		rays[index] = ray
	end
	wheel.WorldPivot = center
	wheel.Parent = scenery
	local base = build("plinth", STAGE, 1)
	for _, part in base:GetChildren() do
		part.Parent = pedestal
	end
	pedestal.WorldPivot = STAGE
	pedestal.Parent = scenery
	local lamp = Instance.new("PointLight")
	lamp.Range, lamp.Brightness = 60, 0.5
	local holder = Instance.new("Attachment")
	lamp.Parent = holder
	holder.Parent = backdrop
	holder.WorldPosition = (STAGE * CFrame.new(8, 16, 24)).Position
end

task.spawn(function()
	buildStage()
	scenery.Parent = workspace
	Trip.build()
end)

local lastShot = os.clock()
-- L'unico modo di muovere la camera in una scena. `focus` è il soggetto: ciò che sta lontano da lui sfuma.
function Cinematic.shoot(frame: CFrame, fov: number, focus: Vector3?)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local now = os.clock()
	Effects.shake *= math.exp(-6 * math.min(now - lastShot, 0.1))
	lastShot = now
	local shake = if Lens.calm then 0 else Effects.shake
	local wobble = CFrame.new(math.noise(now * 22, 0) * shake * 2, math.noise(0, now * 22) * shake * 2, 0)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = Lens.shot(frame, focus) * wobble * CFrame.Angles(0, 0, math.noise(now * 18, 9) * shake * 0.06)
	camera.FieldOfView = if Lens.calm then FOV else fov
end

function Cinematic.smooth(value: number): number
	local x = math.clamp(value, 0, 1)
	return x * x * (3 - 2 * x)
end
local shoot, smooth = Cinematic.shoot, Cinematic.smooth

-- La camera torna al giocatore, da `frame`.
function Cinematic.restore(frame: CFrame)
	local camera = workspace.CurrentCamera
	if camera then
		camera.CFrame = frame
		camera.CameraType = Enum.CameraType.Custom
		camera.FieldOfView = FOV
	end
	Lens.rest()
end

-- La camera parte accanto alle mani, si lancia dietro la rete, le gira attorno mentre il tempo rallenta
-- davanti allo squarcio e ci si tuffa dentro con lei. Si parte sempre dalla notte dei tempi: dove si arriva non lo dice nulla.
local function flight(throw: Net.Throw, net: Web.Net, start: CFrame, onOmen: (number) -> ())
	local level = Rules.levelOf(throw.clicks)
	local color = Color3.fromHex(Config.eras[1].color)
	Sound.play("zoom", 1.1)
	Overlay.bars(true)
	Lens.look("travel", color, 0.3)
	Lens.pulse(8)
	Effects.tintRift(color, 7)
	local era = Color3.fromHex(Config.eras[throw.era].color)
	local slowed, hushed, ripped = false, false, false
	local around = if throw.full then 1.4 else 0.85 -- una scoperta merita il giro di profilo, con il Portale sullo sfondo
	Effects.fly(throw, net, function(position, direction, progress)
		local slow = smooth((progress - 0.34) / 0.24) * (1 - smooth((progress - 0.74) / 0.13))
		local dive = smooth((progress - 0.82) / 0.18)
		-- la soglia: la rete è quasi ferma sulla bocca del Portale, il presente tace e si piega; poi lo strappo
		local approach = if throw.full then smooth((progress - 0.52) / 0.22) else 0
		local hush = approach * (1 - dive)
		local heading = CFrame.lookAt(position, position + direction)
		local orbit = CFrame.Angles(0, 0.55 * (1 - smooth(progress / 0.35)) - around * slow, 0)
		local eye = (heading * orbit * CFrame.new(0, 3.5 - 2.5 * slow, 15 - 3 * slow + 6 * dive)).Position
		local look = position:Lerp(Effects.core.Position, 0.25 - 0.15 * slow + 0.4 * dive)
		local roll = CFrame.Angles(0, 0, if Lens.calm then 0 else 0.22 * slow - 0.75 * dive)
		local chase = CFrame.lookAt(eye, look) * roll
		local fov = 48 + 50 * smooth(progress / 0.25) * (1 - slow) + 6 * slow + 14 * dive
		if approach > 0 then -- di fronte al Portale, dalla parte di chi lancia: si vede da dove si parte e dove si va
			local core = Effects.core.Position
			local back = (start.Position - core) * Vector3.new(1, 0, 1)
			local narrow, far = 56, 62
			if not Lens.calm then -- vertigine: il Portale resta grande uguale, il mondo dietro gli si piega addosso
				narrow = 66 - 30 * smooth((progress - 0.6) / 0.22)
				far = 52 * Lens.dolly(66, narrow)
				far += (16 - far) * dive
				narrow += (112 - narrow) * dive
			end
			local door = core + back.Unit * far + Vector3.new(0, -4, 0)
			chase = chase:Lerp(CFrame.lookAt(door, core:Lerp(position, 0.3 * (1 - dive))) * roll, approach)
			fov += (narrow - fov) * approach
		end
		shoot(start:Lerp(chase, smooth((progress - 0.03) / 0.2)), fov, if slow > 0.3 then position else nil)
		Overlay.lines((1 - slow) * 0.8 * (1 - hush) + dive)
		if hush > 0 and not hushed then
			hushed = true
			Lens.look("hush", era, 0.2)
			Overlay.focus(true)
			Overlay.bars(true, true)
			Sound.buzz("tap")
			local face = Effects.core.CFrame * CFrame.Angles(math.pi / 2, 0, 0)
			Effects.shockwave(face, era, 60, 0.4, true) -- il presente viene risucchiato
		end
		if slow > 0.5 and not slowed then
			slowed = true
			Sound.play("riser", 3.2, 0.6)
			if level > 1 and level < #Config.orb.levels then -- il Portale cambia colore: questo lancio è fortunato
				local omen = Color3.fromHex(Config.orb.levels[level].color)
				local core = Effects.core
				Effects.tintRift(omen, 4 + 5 * level)
				Effects.shockwave(core.CFrame * CFrame.Angles(math.pi / 2, 0, 0), omen, 40 + 20 * level, 0.6)
				Effects.stars(core.Position, omen, 1 + level)
				Overlay.streak(omen, 0.4)
				Sound.play("bell", 0.8 + 0.3 * level)
				Sound.buzz("hit")
				onOmen(level)
			end
		elseif dive > 0 and not ripped then
			ripped = true
			Lens.look("travel", era, 0.12)
			Lens.pulse(9)
			Overlay.focus(false)
			Overlay.bars(true)
			Overlay.streak(era, 0.5)
			Effects.shockwave(Effects.core.CFrame * CFrame.Angles(math.pi / 2, 0, 0), era, 90, 0.5)
			Sound.play("zoom", 1.6)
			Effects.shake = if throw.full then 1.6 else 1
		end
	end)
	Effects.tintRift(nil)
	Sound.play("boom")
	Sound.buzz("hit")
end

-- Il JACKPOT: scende la notte, il Portale diventa d'oro e cinque stelle, una per sfera, si accendono una a una sul suo cerchio;
-- poi si stringono al centro, un attimo di buio, e tutto si apre. La camera ci si tuffa dentro.
local GLOW_AT, GATHER_AT, HIT_AT = 0.2, 1.6, 1.95 -- la prima stella, quando si stringono, il colpo
local function jackpot(throw: Net.Throw, seconds: number, onOmen: (number) -> ())
	local level = #Config.orb.levels
	local count = Config.orb.levels[level].clicks[2]
	local color = Color3.fromHex(Config.orb.levels[level].color)
	local core = Effects.core
	local camera = workspace.CurrentCamera
	local away = if camera then camera.CFrame.Position - core.Position else core.CFrame.LookVector
	local face = CFrame.lookAt(core.Position, core.Position - Vector3.new(away.X, 0, away.Z)) -- +Z verso chi guarda
	local clock = Lighting.ClockTime
	local night = if clock < 12 then -clock else 24 - clock
	local stars: { Model } = {}
	for index = 1, count do
		stars[index] = build("orb", face, 1, 1)
		stars[index].Parent = workspace
	end
	local lit, black, struck = 0, false, false
	Lens.look("dusk", color, 0.2)
	Effects.tintRift(color, 14)
	Sound.play("riser", 1.4)
	local ok, problem = pcall(Effects.animate, seconds, function(_, time)
		Lighting.ClockTime = (clock + night * smooth(time / 0.4)) % 24
		local gather = smooth((time - GATHER_AT) / (HIT_AT - GATHER_AT))
		for index, star in stars do
			local at = GLOW_AT + (index - 1) * (GATHER_AT - GLOW_AT - 0.2) / (count - 1)
			local grown = math.clamp((time - at) / 0.22, 0, 1)
			local bump = grown * (1 + 0.7 * math.sin(grown * math.pi))
			local angle = (index - 3) * 0.62 + gather * 3
			local place = face
				* CFrame.Angles(0, 0, -angle)
				* CFrame.new(0, 27 * (1 - gather), 9)
				* CFrame.Angles(0, time * 4 + index, 0)
			star:ScaleTo(math.max(5 * bump * (1 - 0.8 * gather), 0.01))
			star:PivotTo(if struck then face * CFrame.new(0, -900, 0) else place)
			if grown > 0 and lit < index then
				lit = index
				Effects.stars((face * CFrame.Angles(0, 0, -angle) * CFrame.new(0, 27, 9)).Position, color, 1.2)
				Sound.play("bell", 0.9 + index * 0.18)
				Sound.buzz("tap")
				Effects.shake = math.max(Effects.shake, 0.2 * index)
			end
		end
		if time > HIT_AT - 0.2 and not black then
			black = true
			Overlay.black(color, 0.2)
		elseif time > HIT_AT and not struck then
			struck = true
			Overlay.dawn()
			Overlay.streak(color, 0.5)
			Lens.look("burst", color, 0.1)
			Lens.pulse(9)
			Effects.shake = 1.6
			Effects.swallow(color)
			Effects.shockwave(face, color, 160, 1.2)
			Effects.party(core.Position + Vector3.new(0, 8, 0), 1)
			Sound.play("jackpot", 1.1)
			Sound.play("boom")
			Sound.buzz("boom")
			onOmen(level)
		end
		local after = math.max(time - HIT_AT, 0)
		local open = 1 - math.exp(-5 * after)
		local dive = smooth((time - seconds + 0.45) / 0.45)
		local come = smooth(time / HIT_AT)
		local eye = face
			* CFrame.Angles(0, 0.5 * (1 - come), 0)
			* CFrame.new(0, (31 + 3 * open) * (1 - dive), (90 - 14 * come + 12 * open) * (1 - 0.9 * dive)) -- dall'alto: davanti fluttuano i cristalli
		shoot(CFrame.lookAt(eye.Position, core.Position), 62 - 8 * come + 14 * open + 16 * dive, core.Position)
		Overlay.lines(dive)
	end)
	for _, star in stars do
		star:Destroy()
	end
	Lighting.ClockTime = clock
	Effects.tintRift(nil)
	if not ok then
		error(problem, 0)
	end
end

local canSkip, skipped = false, false
function Cinematic.skip()
	if canSkip then
		Sound.play("close")
		skipped, canSkip = true, false
	end
end

-- La creatura e i suoi attrezzi: chi recita nella schiusa (Births) e cosa resta quando è nata.
type Newborn = {
	extents: Vector3,
	reach: () -> number, -- la cima di adesso sopra il palco: orecchie, ali, reperto, animazione
	relic: Births.Actor,
	step: ((number) -> ())?, -- la schiusa, solo negli spettacoli interi
	free: () -> (), -- è nata: da qui è un modello come gli altri
	place: (frame: CFrame, scale: number) -> (),
	dress: (after: number) -> (), -- ritrova i colori, occhi per primi, e i pezzi del reperto le si ricompongono addosso
	pose: (number, boolean) -> (),
}
local function newborn(
	scene: Reveals.Stage,
	throw: Net.Throw,
	show: Rules.Show,
	net: Web.Net,
	relicModel: Model,
	scale: number,
	giant: boolean,
	say: (Births.Phase) -> ()
): Newborn
	local function make(): (Model, Births.Actor)
		local new = Builder.creature(scene.key, STAGE, 1, throw.mark)
		return new, Births.actor(scene, new, new:GetAttribute("Look") :: string)
	end
	local beast, body = make()
	local entry, extents = Alive.entry(beast), beast:GetExtentsSize()
	local relic = Births.actor(scene, relicModel, scene.key)
	local low: number, high: number, wide: number = math.huge, -math.huge, 0
	for index, rest in body.prop.rests :: { CFrame } do
		local size: Vector3 = body.prop.sizes[index]
		low = math.min(low, rest.Position.Y - size.Y / 2) :: number
		high = math.max(high, rest.Position.Y + size.Y / 2) :: number
		wide = math.max(wide, size.X) :: number
	end
	local held: { { part: BasePart, clear: number, from: BasePart?, size: Vector3 } } = {}
	for index, part in relic.prop.parts do
		local home = beast:FindFirstChild(part.Name) :: BasePart
		held[index] = { part = home, clear = home.Transparency, from = part, size = relic.prop.sizes[index] }
	end
	local step: ((number) -> ())?
	local echoes: { Model } = {} -- le copie per la scena: entrano in scena con lei, mai prima dello scoppio
	if throw.full then
		for _, item in held do
			item.part.Transparency = 1
		end
		local birth = Births.scenes[Rules.rank(throw.size, throw.mark)]
		local others: { Model } = {}
		for index, extra in throw.rest or {} do
			others[index] = Builder.creature(Rules.key(extra.object, Config.eras[throw.era].id), STAGE, 1, extra.mark)
		end
		local cast: Births.Cast = {
			relic = relic,
			body = body,
			plain = {
				prop = body.prop,
				own = (function()
					local model = Builder.creature(scene.key, STAGE, 1, 1)
					return Births.actor(scene, model, model:GetAttribute("Look") :: string).own
				end)(),
				eyes = body.eyes,
				wearing = "own",
			},
			twin = function()
				local model, actor = make()
				for _, item in relic.prop.parts do
					(model:FindFirstChild(item.Name) :: Instance):Destroy()
				end
				Kit.hide(actor.prop) -- si mostra quando la schiusa la muove
				if beast.Parent then
					model.Parent = scene.root
				else
					table.insert(echoes, model)
				end
				return actor
			end,
			scale = scale,
			tall = (high - low) * scale,
			wide = wide * scale,
			net = net,
			others = others,
			giant = giant,
			length = show.twist + show.hatch,
			color = scene.color,
			cue = function(at, run)
				scene.cue(show.open + at, run)
			end,
			say = say,
		}
		local act = if show.twist > 0 then Births.twist(scene, cast, birth) else birth(scene, cast)
		step = function(time: number) -- entrano in scena adesso: prima non si deve sapere chi nascerà
			if not beast.Parent then
				relicModel.Parent, beast.Parent = scene.root, scene.root
				for _, model in echoes do
					model.Parent = scene.root
				end
			end
			act(time)
		end
	end
	local order: { number } = {}
	for index in body.own do
		table.insert(order, index)
	end
	table.sort(order, function(a, b)
		return if body.eyes[a] ~= body.eyes[b] then body.eyes[a] else a < b
	end)
	local dressed, worn, cheered = 0, false, false
	return {
		extents = extents,
		reach = function()
			local high = 0
			for _, part in beast:GetChildren() do
				if part:IsA("BasePart") and part.Transparency < 1 then
					local turned, size = part.CFrame, part.Size
					local half = math.abs(turned.RightVector.Y) * size.X
						+ math.abs(turned.UpVector.Y) * size.Y
						+ math.abs(turned.LookVector.Y) * size.Z
					high = math.max(high, turned.Position.Y + half / 2 - STAGE.Position.Y)
				end
			end
			return high
		end,
		relic = relic,
		step = step,
		free = function()
			Kit.put(body.prop, CFrame.identity, 1)
			Births.restore(relic)
		end,
		place = function(frame, size)
			beast.Parent = scene.root
			if math.abs(beast:GetScale() - size) > 0.002 then
				beast:ScaleTo(size)
			end
			beast:PivotTo(STAGE * frame)
		end,
		dress = function(after)
			while dressed < #order and after >= dressed * FLOOD / #order do
				dressed += 1
				Births.bare(body, order[dressed])
			end
			if worn then
				return
			end
			local progress = math.min(after / CROWN, 1)
			for index, item in held do -- un giro largo attorno a lei, sempre più stretto, e si posano al loro posto
				local part = item.from :: BasePart
				local angle = index / #held * TURN + progress * 7
				local far = 7.5 * math.sin(math.min(progress * 1.25, 1) * math.pi) ^ 0.7
				local start = STAGE
					* CFrame.new(math.cos(angle) * far, extents.Y * (0.25 + 0.75 * progress), math.sin(angle) * far)
				local home = smooth((progress - 0.35) / 0.65)
				part.Size = (item.size * 0.35):Lerp(item.part.Size, home) * math.min(progress * 6, 1)
				part.CFrame = (start * CFrame.Angles(angle, angle * 2, 0)):Lerp(item.part.CFrame, home)
			end
			if progress >= 1 then
				worn = true
				for _, item in held do
					item.part.Transparency = item.clear;
					(item.from :: BasePart).Transparency = 1
				end
				Sound.play("tick", 1.8)
				Sound.play("copy", 1.5, 0.5)
				Effects.stars((STAGE * CFrame.new(0, extents.Y, 0)).Position, scene.color, 1)
			end
		end,
		pose = function(time, cheer)
			if cheer and not cheered then -- la festa arriva dopo che si è accorta di te
				cheered = true
				Alive.play(entry, "felice", time)
			end
			Alive.pose(entry, time)
		end,
	}
end

-- Il palco: la rivelazione della sua rarità (Reveals), il colpo di scena, poi il reperto che gira nella festa.
local function stage(
	throw: Net.Throw,
	net: Web.Net,
	reveal: string,
	show: Rules.Show,
	onReveal: () -> (),
	onTwist: (Births.Phase) -> (),
	preview: boolean?,
	capture: ((string) -> ())?
)
	local era = Config.eras[throw.era]
	local birthAt = show.open + show.twist + show.hatch
	local quiet = Ui.calm() or Alive.light
	local hold = show.reveal - show.born
	skipped = false
	local key = Rules.key(throw.object, era.id)
	local rank = math.max(throw.size, throw.mark)
	local eraColor, rareColor = Color3.fromHex(era.color), Color3.fromHex(Rules.color(throw.size, throw.mark))
	local bright = if rank > 1 then rareColor else eraColor
	local gloom = if throw.full then 0.35 else 0 -- fino al colpo di scena il palco è in penombra
	local function paint(back: Color3, front: Color3)
		backdrop.Color = glow(back:Lerp(Color3.new(), gloom))
		for _, ray in rays do
			ray.Color = glow(front:Lerp(Color3.new(), gloom))
		end
	end

	local root = Instance.new("Folder")
	root.Name = "Reveal"
	local model = build(key, STAGE, 1, throw.mark)
	local entry = Alive.entry(model)
	local function place(frame: CFrame, scale: number)
		model.Parent = root
		if math.abs(model:GetScale() - scale) > 0.002 then
			model:ScaleTo(scale)
		end
		model:PivotTo(STAGE * frame)
	end
	local cues: { { at: number, run: () -> () } } = {}
	local scene: Reveals.Stage = {
		origin = STAGE,
		root = root,
		key = key,
		color = bright,
		view = { angle = 0, distance = 23, height = 6, look = 4.3, fov = 42 },
		paint = paint,
		plinth = function(shown)
			pedestal:PivotTo(if shown then STAGE else STAGE * CFrame.new(0, 900, 0))
		end,
		place = place,
		twin = function(look)
			local copy = build(key, STAGE, 1, look)
			local parts = Alive.entry(copy)
			return {
				put = function(frame, scale, time)
					copy.Parent = root
					copy:ScaleTo(scale)
					copy:PivotTo(STAGE * frame)
					Alive.pose(parts, time)
				end,
				hide = function()
					copy.Parent = nil
				end,
			}
		end,
		cue = function(at, run)
			table.insert(cues, { at = at, run = run })
		end,
	}
	root.Parent = scenery
	scene.plinth(true)
	Births.take(scene, net)
	local step = Reveals[reveal](scene)
	if throw.full then -- colori spenti e quadro stretto finché non si apre
		Overlay.bars(true)
		Overlay.focus(true)
		scene.cue(birthAt + hold - EXIT * 0.65, function()
			Sound.play("swing", 1.3)
			Sound.play("zoom", 1.7, 0.6)
			Effects.shockwave(STAGE * CFrame.new(0, 0.4, 0), bright, 16, 0.4)
		end)
	end

	if rank >= 3 and throw.full and reveal ~= "eclipse" and reveal ~= "hole" then -- loro hanno già il proprio buio
		scene.cue(show.open - BLACK, function()
			Overlay.black(bright, BLACK)
			Sound.play("swing", 0.6)
		end)
	end

	-- Dopo il colpo di scena la taglia sale un gradino alla volta, e a ogni gradino il reperto cresce.
	local grown, grownAt = 1, -math.huge
	if reveal == "giant" then
		grown = 1.45
	end
	if throw.size > 1 or throw.mark > 1 then -- più è raro più cresce (Rules.grandeur): i colossi un gradino alla volta
		for size = math.min(2, throw.size), throw.size do
			table.insert(cues, {
				at = birthAt + (if throw.full then 0.45 + math.max(size - 2, 0) * 0.35 else 0.1),
				run = function()
					local info = Config.sizes[size]
					local color = Color3.fromHex(info.color)
					grown, grownAt = Rules.grandeur(size, throw.mark), os.clock()
					Effects.shockwave(STAGE * CFrame.new(0, 0.4, 0), color, 20 + size * 5, 0.5)
					Overlay.flash(color, 0.25, 0.3)
					Effects.shake = math.max(Effects.shake, 0.4 + size * 0.2)
					Sound.play("era", 1 + size * 0.3, 1.2)
				end,
			})
		end
	end

	local child = newborn(scene, throw, show, net, model, grown, reveal == "giant", onTwist)

	local dance = DANCES[reveal] or ORBIT
	local forge =
		Forge.prepare(scene, show.grade, math.round(throw.rarity), quiet, dance.mesh, dance.size, child.extents)
	local moons: { BasePart } = {}
	local revealed, born, again = false, false, 0
	local last = scene.view
	local shownSize = grown
	-- La recita della neonata: chi è più raro ha più tempo per farla. `acted` conta i suoni già partiti.
	local slow, acted = math.clamp(hold / 1.4, 1, 1.8), 0
	local close = 0 -- quanto la camera le si avvicina quando si accorge di te
	local portrait = 1
	local lastTime = 0
	local function open()
		revealed = true
		gloom = if throw.full then 0.3 else 0 -- la luce piena arriva con la nascita
		Overlay.dawn()
		last = scene.view
		paint(bright:Lerp(Color3.fromHex("110735"), 0.86), bright:Lerp(Color3.fromHex("1C0B4A"), 0.64))
		Overlay.flash(bright:Lerp(eraColor, 0.5), 0.4, 0.22)
		Overlay.streak(bright, 0.55)
		Lens.look("burst", bright, 0.1)
		Lens.pulse(if throw.full then 7 else 4)
		Effects.shake = math.max(Effects.shake, 0.8)
		Effects.stars(confettiSpot.Position, bright, 1.4)
		Sound.play("boom", 1.4, 0.8)
		Sound.buzz("hit")
	end
	local function birth()
		born = true
		gloom = 0
		if throw.full then
			child.free()
		else
			model.Parent = nil
		end
		paint(bright:Lerp(Color3.fromHex("110735"), 0.86), bright:Lerp(Color3.fromHex("1C0B4A"), 0.64))
		if show.grade >= 5 then
			Lens.look("burst", bright, 0.5)
		end
		if throw.full then
			Overlay.streak(bright, 0.55)
			Lens.pulse(9)
		end
		Overlay.bars(true)
		Overlay.focus(false)
		Effects.shake = if quiet then 0 else 0.36 + rank * 0.06
		Effects.party(confettiSpot.Position, 0.7)
		Effects.stars(confettiSpot.Position, bright, 1.6 + rank * 0.4)
		Sound.play("boom", 1.2)
		Sound.buzz("boom")
		Sound.play(if rank >= 3 then "jackpot" elseif throw.isNew then "found" else "copy")
		if throw.full then
			Sound.play("sparkle")
		end
		for index = 1, (rank - 1) * 4 do
			local colors = dance.colors
			local tint = if colors
				then Color3.fromHex(colors[index % #colors + 1])
				elseif index % 2 == 0 then WHITE
				else rareColor
			local moon = build(dance.mesh, STAGE, dance.size, nil, tint):GetChildren()[1] :: BasePart
			moon.Material, moon.Color, moon.CastShadow = Enum.Material.Neon, glow(tint), false
			moon.Parent = root
			moons[index] = moon
		end
		onReveal()
	end

	local dark = false
	local function frame(real: number)
		local time = Rules.stageTime(show, real)
		if show.grade >= 8 and math.abs(time - lastTime) < 1e-6 and real > 0 and real < show.born then
			return
		end
		local first = if show.twist > 0 then show.open + show.twist else 0
		local push = TripHud.count(throw, (real - first) / (show.born - first), real - show.born, show.reveal - real)
		if not dark and real >= show.rollAt and show.grade >= 4 then
			dark = true
			Overlay.bars(true, true)
			if show.grade >= 5 then
				Lens.look("dusk", bright, 0.6)
			end
		end
		for index = #cues, 1, -1 do
			local cue = cues[index]
			if time >= cue.at then
				table.remove(cues, index)
				task.spawn(cue.run)
			end
		end
		step(time)
		wheel:PivotTo(STAGE * CFrame.new(0, 5, -42) * CFrame.Angles(0, 0, time * 0.45))
		local camera = workspace.CurrentCamera
		if camera then -- di traverso o in verticale, il reperto deve starci
			portrait = math.max(1, 1.15 / math.max(camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1), 0.3))
		end
		local view = scene.view
		-- l'uscita: si accuccia e schizza in alto. Nella scena dopo cade dal cielo sul suo piedistallo.
		local exit = if throw.full then math.clamp((real - show.reveal) / EXIT + 1, 0, 1) else 0
		local hop = if exit < 0.35 then -0.7 * smooth(exit / 0.35) else -0.7 + 46 * ((exit - 0.35) / 0.65) ^ 2
		local fitted, crest = shownSize, child.extents.Y -- `crest`: la cima più alta vista, a grandezza 1
		local kick, tense = 0, if throw.full then 1 - 0.09 * smooth(time / show.open) else 1
		if time >= show.open then
			if not revealed then
				open()
			end
			if child.step then
				child.step(time - show.open)
			end
			if not born and real >= show.born then
				birth()
			end
			local after = math.max(real - show.born, 0) -- da quando è nata
			shownSize += (grown - shownSize) * 0.18
			if born then
				local pop =
					TweenService:GetValue(math.min(after / 0.9, 1), Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
				local bounce = 1 + 0.12 * math.exp(-6 * (os.clock() - grownAt))
				local lift = math.sin(after * 3) * 0.2 + 0.35 * smooth(after / 0.4) + hop
				local frame, size
				local clock, cheer = time, true
				if throw.full and not quiet then
					-- salto con capriola, fermo-immagine all'atterraggio, si scrolla, ti nota e si sporge, salta di gioia
					local raw = after / slow
					local u = if raw < 0.36 then raw else math.max(0.36, raw - 0.09)
					if raw >= 0.36 and raw < 0.45 then
						clock = time - (raw - 0.36) * slow
					end
					local shake = math.sin(math.clamp((u - 0.37) / 0.2, 0, 1) * math.pi)
					local notice = smooth((u - 0.55) / 0.14)
					local joy = math.clamp((u - 0.7) / 0.5, 0, 1)
					local tall = child.extents.Y * shownSize -- i salti sono in proporzione, o coprirebbero il numero
					local leap = math.sin(math.min(u / 0.36, 1) * math.pi) * tall * (0.1 + rank * 0.01)
					local jump = math.abs(math.sin(joy * TURN)) * (1 - 0.5 * joy) * tall * 0.1
					local puff = 1 + (0.1 + rank * 0.02) * math.exp(-7 * u) * math.cos(u * 20)
					frame = CFrame.new(0, lift + leap + jump, 0)
						* CFrame.Angles(
							0,
							TURN * smooth(u / 0.36) + last.angle * notice + math.sin(u * 55) * 0.3 * shake,
							0
						)
						* CFrame.Angles(0.2 * notice * (1 - joy), 0, math.sin(u * 43) * 0.2 * shake)
					size = shownSize * bounce * puff
					close = smooth((u - 0.55) / 0.3)
					local beat = if u >= 0.7 then 3 elseif u >= 0.55 then 2 elseif u >= 0.37 then 1 else 0
					if beat > acted and not skipped then
						acted = beat
						local head = (STAGE * CFrame.new(0, tall, 0)).Position
						if beat == 1 then
							Sound.play("rubble", 2.4, 0.35)
							Effects.puff(STAGE.Position)
						elseif beat == 2 then
							Sound.play("pop", 1.3)
						else
							Sound.play("sparkle", 1.3, 0.8)
							Effects.stars(head, bright, 0.8 + rank * 0.2)
						end
					end
					cheer = u >= 0.7
				else
					frame = CFrame.new(0, lift, 0)
						* CFrame.Angles(0, -2.4 * math.exp(-after * 2.6) + math.sin(after * 1.1) * 0.5, 0)
					size = shownSize * bounce * (0.4 + 0.6 * pop)
				end
				fitted = math.max(shownSize, size)
				child.place(frame, math.max(size, 0.05))
				child.pose(clock, cheer)
				if throw.full then
					child.dress(after)
				end
				-- misurata dal vero, salti esclusi; solo in su, così la camera non trema
				crest = math.max(crest, (child.reach() - frame.Y) / math.max(size, 0.05))
			end
			local body = child.extents
			if born and throw.rarity >= Config.newsRarity then -- arcobaleno e coriandoli a raffica
				if reveal ~= "eclipse" then -- l'eclissi ha già il suo cielo
					paint(
						Color3.fromHSV((after * 0.12 + 0.62) % 1, 0.75, 0.2),
						Color3.fromHSV((after * 0.12 + 0.75) % 1, 0.7, 0.42)
					)
				end
				if not quiet and not skipped and after > again + 0.4 then
					again = after
					Effects.confetti(confettiSpot.Position + Vector3.new(math.sin(after * 9) * 14, 0, 0), 0.8)
				end
			end
			for index, moon in moons do
				local out = 1 - (1 - math.min(after * 2.5, 1)) ^ 3 -- schizzano fuori, poi danzano
				local radius = (math.max(body.X, body.Z) * 0.5 * shownSize + 3) * out
				moon.CFrame = STAGE
					* CFrame.new(0, hop, 0)
					* dance.move(index / #moons, after, radius, body.Y * shownSize)
			end
			local since = time - show.open
			kick = if throw.full then math.exp(-3 * since) * 0.6 + (if born then math.exp(-3 * after) else 0) else 0
			local size = shownSize * body.Y
			local wide = if reveal == "giant" then 11 else 0
			local away = (10.5 + size * 1.4 + wide) * (1 - 0.03 * math.min(after, 2))
			local goal = if born or not throw.full
				then {
					angle = math.sin(after * 0.7) * 0.12 + 0.32 * kick,
					distance = away,
					height = 5.5 + after * 0.4 + wide * 0.45,
					look = size * 0.46 + away * 0.14 + math.max(hop, 0) * 0.3, -- sta nella metà bassa: sopra c'è il suo nome
					fov = 42,
				}
				else scene.view -- la regia della schiusa
			local follow = 1 - math.exp(-(if born then 6 else 8) * math.clamp(time - lastTime, 0, 0.1))
			last = {
				angle = last.angle + (goal.angle - last.angle) * follow,
				distance = last.distance + (goal.distance - last.distance) * follow,
				height = last.height + (goal.height - last.height) * follow,
				look = last.look + (goal.look - last.look) * follow,
				fov = last.fov + (goal.fov - last.fov) * follow,
			}
			view = last
		else
			Alive.pose(entry, time)
		end
		lastTime = time
		-- effetto vertigine: al colpo di scena lo sfondo si spalanca dietro al reperto, che resta grande uguale
		local fov = view.fov + 15 * kick
		local far = view.distance * portrait * tense * Lens.dolly(view.fov, fov) * (1 - push * 0.012)
		local aim = view.look
		if born then
			-- Il pet sta nella sua fascia: la cima (orecchie e reperto compresi) sempre sotto il numero "1 in N", i piedi sopra
			-- il nome. Più è raro più la riempie.
			local fit = child.extents * fitted
			local fill = math.min(0.36 + 0.09 * (Rules.grandeur(throw.size, throw.mark) - 1), 0.52) -- fino a mezzo schermo
			local height = math.max(crest * fitted / fill, math.max(fit.X, fit.Z) * 1.1, 8)
			-- la distanza vale per il muso, che è più vicino del centro
			local tight = (height / (2 * math.tan(math.rad(fov) / 2)) + math.max(fit.X, fit.Z) * 0.5)
				* portrait
				* (1 - 0.04 * close)
			far = tight + math.max(far - tight, 0) * math.exp(-8 * math.max(real - show.born, 0)) -- dalla schiusa senza strappi
			local safe = if camera then Ui.gui.AbsoluteSize.Y / math.max(1, camera.ViewportSize.Y) else 1
			local roof = 1 - safe * (if show.grade >= 6 then 0.66 else 0.73) -- dove arriva il numero, da 0 (in alto) a 1
			-- la mira giusta anche guardando dal basso: conta il muso (più vicino) e un margine per la sua festa
			local peak = 0.55 + crest * fitted * 1.04 - view.height
			local near = far - math.max(fit.X, fit.Z) * 0.5
			local lift = math.atan(peak / near) - math.atan((1 - 2 * roof) * math.tan(math.rad(fov) / 2))
			aim = view.height + far * math.tan(lift) + math.max(hop, 0) * 0.3
		end
		local eye = Vector3.new(math.sin(view.angle) * far, view.height, math.cos(view.angle) * far)
		local subject = (STAGE * CFrame.new(0, aim, 0)).Position
		if quiet then -- ferma e diritta: nata, con la stessa fascia delle altre
			local height = math.max(22, child.extents.Y * 4.6 * Rules.grandeur(throw.size, throw.mark))
			local fixed = STAGE * (if born then CFrame.new(0, aim, far) else CFrame.new(0, height * 0.19, height / 1.4))
			shoot(fixed, FOV, subject)
			if camera then
				camera.CFrame = fixed
			end
		else
			shoot(CFrame.lookAt((STAGE * CFrame.new(eye)).Position, subject), fov, subject)
		end
		forge(real - show.born, show.reveal - real, time - birthAt)
	end

	local started, jump = os.clock(), 0
	local ok, problem = pcall(function()
		if capture then
			local pictures = {
				show.rollAt + (show.born - show.rollAt) * 0.64,
				show.born,
				show.born + hold * 0.55,
				show.reveal - 0.55,
			}
			local names = { "anticipation", "strike", "afterglow", "return" }
			local now = 0
			for index, at in pictures do
				while now < at do
					frame(now)
					now += 0.12
				end
				frame(at)
				capture(names[index])
			end
			frame(show.reveal)
			return
		end
		while true do
			local real = os.clock() - started + jump
			if skipped and jump == 0 and real < show.reveal - EXIT then
				jump = show.reveal - EXIT - real
				real += jump
				if not preview then
					Net.Skip:FireServer()
				end
			end
			canSkip = not skipped and throw.full and real >= show.born + Config.show.skip and real < show.reveal - EXIT
			frame(math.min(real, show.reveal))
			if real >= show.reveal then
				break
			end
			RunService.RenderStepped:Wait()
		end
	end)
	canSkip = false
	Overlay.focus(false)
	root:Destroy()
	scene.plinth(true)
	if not ok then
		error(problem, 0)
	end
	Overlay.flash(bright, 0.3, 0.25)
end

-- La camera aspetta davanti al piedistallo; la caduta la fa Effects quando il server mette il reperto.
local function landing(throw: Net.Throw, seconds: number, back: CFrame)
	local home = Pen.await(Rules.key(throw.object, Config.eras[throw.era].id), 1)
	if not home then
		return
	end
	local target = home.Position + Vector3.new(0, 5, 0)
	Lens.look(nil, nil, 0.25)
	local struck = false
	Effects.animate(seconds, function(progress, time)
		-- lo si aspetta con lo sguardo in alto, lo si segue giù, e all'impatto lo zoom si spalanca e torna
		local above = 48 * (1 - math.min(time / FALL, 1) ^ 2)
		local fov = 62 + (if time > FALL then 18 * math.exp(-5 * (time - FALL)) else 0)
		if time > FALL and not struck then
			struck = true
			Lens.pulse(6)
		end
		local around = CFrame.Angles(0, 0.55 - Cinematic.smooth(progress) * 0.5, 0)
		local eye = (home * around * CFrame.new(0, 8 + progress * 5, 27 * Lens.dolly(62, fov))).Position
		local leave = smooth((progress - 0.75) / 0.25)
		shoot(CFrame.lookAt(eye, target + Vector3.new(0, above, 0)):Lerp(back, leave), fov, target)
	end)
end

export type Script = {
	onOmen: (number) -> (), -- si scopre il livello di fortuna del lancio (solo da LUCKY in su)
	onTravel: Trip.Move,
	onRewind: () -> (), -- comincia il ritorno
	onStage: (number, boolean) -> (), -- i secondi che mancano al colpo di scena, e se prima c'è un falso finale
	onTwist: (Births.Phase) -> (),
	onReveal: () -> (),
	onLand: () -> (),
}

-- `back` è dove torna la camera alla fine; `thrown` la rete appena lanciata (Aim.release), da qui in poi di questa scena.
function Cinematic.play(throw: Net.Throw, back: CFrame?, on: Script, thrown: Web.Net?)
	local net = thrown or Web.new(workspace, 1)
	local key = Rules.key(throw.object, Config.eras[throw.era].id)
	local trip = Rules.show(throw.era, throw.full, nil, nil, throw.clicks)
	local camera = workspace.CurrentCamera
	if not camera then
		net:destroy()
		return
	end
	local start = camera.CFrame
	Effects.awaiting = if throw.full then key else nil
	local home = back or start
	local ok, problem = pcall(function()
		flight(throw, net, start, on.onOmen)
		if trip.omen > 0 then
			jackpot(throw, trip.omen, on.onOmen)
		end
		net.model.Parent = workspace
		Trip.run(throw, trip.tunnel, trip.breach, shoot, on.onTravel, nil, {
			net = net,
			cross = trip.cross,
			gap = Present.seconds(throw),
			back = trip.back,
			begin = on.onRewind,
		})
		-- solo adesso il reperto è deciso: le sfere prese in viaggio possono averlo migliorato
		local rest, featured = throw.rest, throw.featured
		if rest and featured then
			local first = rest[featured]
			rest[featured] = {
				object = throw.object,
				size = throw.size,
				mark = throw.mark,
				rarity = throw.rarity,
				isNew = throw.isNew,
				copies = throw.copies,
			}
			throw.object, throw.size, throw.mark = first.object, first.size, first.mark
			throw.rarity, throw.isNew, throw.copies = first.rarity, first.isNew, first.copies
			throw.featured = nil
			key = Rules.key(throw.object, Config.eras[throw.era].id)
			Effects.awaiting = if throw.full then key else nil
		end
		local reveal = Rules.reveal(key, throw.size, throw.mark, throw.full)
		local show =
			Rules.show(throw.era, throw.full, reveal, Rules.rank(throw.size, throw.mark), throw.clicks, throw.rarity)
		on.onStage(show.born, show.twist > 0)
		stage(throw, net, reveal, show, on.onReveal, on.onTwist)
		on.onLand()
		if throw.full then
			landing(throw, show.total - show.landAt, home)
		end
	end)
	net:destroy() -- già scoppiata, oppure lo spettacolo si è interrotto
	Effects.awaiting = nil
	Overlay.lines(0)
	Overlay.bars(false)
	Overlay.focus(false)
	Overlay.dawn()
	Cinematic.restore(home) -- qualunque cosa succeda
	if not ok then
		warn(problem)
	end
end

-- Prova locale per il creatore e le foto. Nessun lancio, nessun premio.
function Cinematic.preview(n: number, capture: ((string) -> ())?)
	assert(n >= 1 and n < math.huge and n == math.floor(n))
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local home = camera.CFrame
	local rank = math.min(Rules.grade(n), #Config.marks)
	local throw: Net.Throw = {
		userId = 0,
		object = "crown",
		era = 7,
		stage = 2,
		years = 12000,
		first = false,
		perfect = true,
		frame = false,
		size = 1,
		mark = rank,
		isNew = true,
		full = true,
		golden = false,
		copies = 1,
		rarity = n,
		luck = 1,
		clicks = 0,
	}
	local reveal = Rules.reveal(Rules.key(throw.object, Config.eras[throw.era].id), 1, rank, true)
	local show = Rules.show(throw.era, true, reveal, rank, 0, n)
	TripHud.start(throw)
	TripHud.arrive(throw, show.born, show.twist > 0)
	local ok, problem = pcall(stage, throw, Web.new(workspace, 1), reveal, show, function()
		TripHud.reveal(throw, nil)
	end, function(phase)
		TripHud.twist(throw, phase)
	end, true, capture)
	TripHud.hide()
	Overlay.lines(0)
	Overlay.bars(false)
	Overlay.dawn()
	Overlay.focus(false)
	Cinematic.restore(home)
	if not ok then
		error(problem, 0)
	end
end

return Cinematic
