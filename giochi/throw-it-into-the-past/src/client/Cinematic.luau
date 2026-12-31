--!strict
-- Lo spettacolo di un lancio, visto solo da chi lancia: volo, viaggio nel tempo (Trip), la capsula (Capsule), caduta nel museo.
-- Il palco si costruisce una volta sola, lontano dalla mappa.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Alive = require(script.Parent.Alive)
local Capsule = require(script.Parent.Capsule)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Forge = require(script.Parent.OddsWorld)
local Kit = require(script.Parent.StageKit)
local Lens = require(script.Parent.Lens)
local NameWorld = require(script.Parent.NameWorld)
local Pen = require(script.Parent.Pen)
local Net = require(ReplicatedStorage.Shared.Net)
local Overlay = require(script.Parent.Overlay)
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
local BANDS = 10 -- le fasce del cielo, dall'orizzonte in su
local FOV = 70
local FILLS = { 0.45, 0.5, 0.54, 0.58, 0.62, 0.62 } -- quanta altezza prende il pet nel ritratto, per rarità
local EXIT = 0.34 -- secondi: il reperto lascia il palco alla fine della rivelazione
local FALL = 0.42 -- quanto dura la sua caduta nel museo (Effects.slam)

local CROWN = 0.7 -- in quanto il reperto le si ricompone addosso

local TURN = math.pi * 2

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

local pedestal = Instance.new("Model")
local sky: { BasePart } = {}
local lamp = Instance.new("PointLight")
local confettiSpot = STAGE * CFrame.new(0, 14, 2)
local function buildStage()
	for index = 1, BANDS do -- in basso l'orizzonte, in alto il cielo: la prima e l'ultima fascia arrivano fino ai bordi
		local low = if index == 1 then -90 else -10 + (index - 1) * 6
		local high = if index == BANDS then 170 else -10 + index * 6
		sky[index] = block(Vector3.new(420, high - low, 1), STAGE * CFrame.new(0, (low + high) / 2, -46), WHITE, true)
	end
	local pod = Builder.scenePiece("pod")
	pod:PivotTo(STAGE)
	pod.Parent = pedestal
	pedestal.WorldPivot = STAGE
	pedestal.Parent = scenery
	Builder.warmScene("pod")
	lamp.Range, lamp.Brightness = 46, 0.8 -- la luce frontale: il pet non è mai al buio
	local holder = Instance.new("Attachment")
	lamp.Parent = holder
	holder.Parent = sky[1]
	holder.WorldPosition = (STAGE * CFrame.new(6, 11, 14)).Position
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
local function jackpot(seconds: number, onOmen: (number) -> ())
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

-- La creatura e il suo reperto: cosa fa dentro la capsula e cosa resta quando è saltata fuori.
type Newborn = {
	extents: Vector3,
	reach: () -> number, -- la cima di adesso sopra il palco: orecchie, ali, reperto, animazione
	step: (number) -> (), -- dentro la luce, prima di saltare fuori (tempo del palco)
	free: () -> (),
	place: (frame: CFrame, scale: number) -> (),
	dress: (after: number) -> (), -- i pezzi del reperto le si ricompongono addosso
	echo: (after: number) -> (), -- rarità 5: tre echi di sé che si fondono
	pose: (number, boolean) -> (),
}
local function newborn(
	scene: Kit.Stage,
	throw: Net.Throw,
	relic: Model,
	openAt: number,
	birth: number,
	scale: number
): Newborn
	local rank = Rules.rank(throw.size, throw.mark)
	local beast = Builder.creature(scene.key, STAGE, 1, throw.mark)
	local entry, extents = Alive.entry(beast), beast:GetExtentsSize()
	-- il reperto: i suoi pezzi volano dal giro largo al loro posto sulla creatura
	local held: { { part: BasePart, clear: number, from: BasePart, size: Vector3 } } = {}
	for _, from in relic:GetChildren() do
		local home = beast:FindFirstChild(from.Name)
		if from:IsA("BasePart") and home and home:IsA("BasePart") then
			table.insert(held, { part = home, clear = home.Transparency, from = from, size = from.Size })
			home.Transparency, from.Transparency = 1, 1
		end
	end
	local rim = Instance.new("Highlight") -- il bordo di luce del suo colore
	rim.FillTransparency, rim.OutlineColor = 1, scene.color:Lerp(WHITE, 0.3)
	rim.DepthMode = Enum.HighlightDepthMode.Occluded
	local echoes: { Model } = {}
	local colors: (() -> ())?
	local worn, cheered = false, false

	local function place(frame: CFrame, size: number)
		beast.Parent = scene.root
		if math.abs(beast:GetScale() - size) > 0.002 then
			beast:ScaleTo(size)
		end
		beast:PivotTo(STAGE * frame)
	end
	local function reveal()
		if colors then
			colors()
			colors = nil
		end
	end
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
		step = function(time: number)
			-- quando la capsula si spalanca si vede la sagoma intera, poi in 0,2 secondi prende i suoi colori
			local shown = openAt + (birth - openAt) * 0.4
			if time < shown then
				return
			end
			if not beast.Parent then
				colors = Capsule.silhouette(beast, scene.color:Lerp(WHITE, 0.55))
			end
			if time >= shown + 0.2 then
				reveal()
			end
			local rise = smooth((time - shown) / math.max(birth - shown, 0.01))
			-- esce dal fondo della capsula; la rarità 6 invece scende dall'alto, dall'eclissi
			local y = (1 - rise) * (if rank == 6 then 5 else 1.5)
			place(CFrame.new(0, y, 0), scale * (0.7 + 0.3 * rise))
			Alive.pose(entry, time)
		end,
		free = function()
			reveal()
			rim.Parent = beast
		end,
		place = place,
		dress = function(after)
			if worn then
				return
			end
			relic.Parent = scene.root
			local progress = math.min(after / CROWN, 1)
			for index, item in held do -- un giro largo attorno a lei, sempre più stretto, e si posano al loro posto
				local part = item.from
				local angle = index / #held * TURN + progress * 7
				local far = 7.5 * math.sin(math.min(progress * 1.25, 1) * math.pi) ^ 0.7
				local start = STAGE
					* CFrame.new(math.cos(angle) * far, extents.Y * (0.25 + 0.75 * progress), math.sin(angle) * far)
				local home = smooth((progress - 0.35) / 0.65)
				part.Transparency = 0
				part.Size = (item.size * 0.35):Lerp(item.part.Size, home) * math.min(progress * 6, 1)
				part.CFrame = (start * CFrame.Angles(angle, angle * 2, 0)):Lerp(item.part.CFrame, home)
			end
			if progress >= 1 then
				worn = true
				for _, item in held do
					item.part.Transparency = item.clear
					item.from.Transparency = 1
				end
				Sound.play("tick", 1.8)
				Sound.play("copy", 1.5, 0.5)
				Effects.stars((STAGE * CFrame.new(0, extents.Y, 0)).Position, scene.color, 1)
			end
		end,
		echo = function(after)
			if rank ~= 5 or not throw.full then
				return
			end
			local share = smooth(after / 1.1)
			if share >= 1 then
				for _, copy in echoes do
					copy:Destroy()
				end
				table.clear(echoes)
				rank = 0
				return
			end
			if not echoes[1] then
				for index = 1, 3 do
					local copy = Builder.creature(scene.key, STAGE, 1, throw.mark)
					local tint = Color3.fromHex(({ "FF4FC8", "3DF0E0", "FFD24A" })[index])
					Capsule.silhouette(copy, tint)
					for _, part in copy:GetChildren() do
						if part:IsA("BasePart") then
							part.Transparency = math.max(part.Transparency, 0.55)
						end
					end
					copy:ScaleTo(scale)
					copy.Parent = scene.root
					echoes[index] = copy
				end
			end
			for index, copy in echoes do
				local side = (index - 2) * (extents.X * scale + 2.5) * (1 - share)
				-- la copia di mezzo arriva da dietro, mai dall'alto: coprirebbe il numero
				copy:PivotTo(beast:GetPivot() * CFrame.new(side, 0, -1.5 - (if index == 2 then 4 * (1 - share) else 0)))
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

-- Il palco: la capsula del tempo (Capsule), il pet che salta fuori e recita, il numero 3D (OddsWorld).
local function stage(
	throw: Net.Throw,
	net: Web.Net,
	show: Rules.Show,
	onReveal: () -> (),
	onTwist: (Capsule.Phase) -> (),
	preview: boolean?,
	capture: ((string) -> ())?
)
	local era = Config.eras[throw.era]
	local birthAt = show.open + show.twist + show.hatch
	local quiet = Ui.calm() or Alive.light
	local hold = show.reveal - show.born
	skipped = false
	local key = Rules.key(throw.object, era.id)
	local rank = Rules.rank(throw.size, throw.mark)
	local eraColor, rareColor = Color3.fromHex(era.color), Color3.fromHex(Rules.color(throw.size, throw.mark))
	local bright = if rank > 1 then rareColor else eraColor
	local function paint(high: Color3, low: Color3)
		for index, band in sky do
			band.Color = glow(low:Lerp(high, smooth((index - 2) / (BANDS - 3))))
		end
	end

	local root = Instance.new("Folder")
	root.Name = "Reveal"
	local model = build(key, STAGE, 1, throw.mark)
	local cues: { { at: number, run: () -> () } } = {}
	local scene: Kit.Stage = {
		origin = STAGE,
		root = root,
		key = key,
		color = bright,
		view = { angle = 0, distance = 14.2, height = 5.2, look = 3.1, fov = 42 },
		paint = paint,
		cue = function(at, run)
			table.insert(cues, { at = at, run = run })
		end,
	}
	root.Parent = scenery

	local grown, grownAt = 1, -math.huge
	-- più è raro più cresce (Rules.grandeur): i colossi un gradino alla volta
	if throw.size > 1 or throw.mark > 1 then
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

	local step, openAt = Capsule.new(scene, {
		rank = rank,
		full = throw.full,
		net = net,
		birth = birthAt,
		open = show.open,
		twist = show.twist,
		say = onTwist,
	})
	local child = newborn(scene, throw, model, openAt, birthAt, grown)
	local forge = Forge.prepare(scene, show.grade, math.round(throw.rarity), quiet)
	local sign = NameWorld.prepare(scene, show.grade, throw, quiet)
	if throw.full then
		Overlay.bars(true)
		scene.cue(birthAt + hold - EXIT * 0.65, function()
			Sound.play("swing", 1.3)
			Sound.play("zoom", 1.7, 0.6)
			Effects.shockwave(STAGE * CFrame.new(0, 0.4, 0), bright, 16, 0.4)
		end)
	end

	local revealed, born, again = false, false, 0
	local last = scene.view
	local shownSize = grown
	-- La recita della neonata: chi è più raro ha più tempo per farla. `acted` conta i suoni già partiti.
	local slow, acted = math.clamp(hold / 1.4, 1, 1.8), 0
	local close = 0 -- quanto la camera le si avvicina quando si accorge di te
	local portrait = 1
	local lastTime = 0
	-- La capsula si spalanca.
	local function open()
		revealed = true
		last = scene.view
		Overlay.flash(bright:Lerp(eraColor, 0.5), 0.3, 0.2)
		Overlay.streak(bright, 0.55)
		Lens.look("burst", bright, 0.1)
		Lens.pulse(if throw.full then 7 else 4)
		Effects.stars(confettiSpot.Position, bright, 1.4)
		Sound.play("boom", 1.4, 0.8)
		Sound.buzz("hit")
	end
	local function birth()
		born = true
		child.free()
		Overlay.bars(true)
		Overlay.focus(false)
		Effects.shake = if quiet then 0 else 0.36 + rank * 0.06
		Effects.party(confettiSpot.Position, 0.7)
		Effects.stars(confettiSpot.Position, bright, 1.6 + rank * 0.4)
		Sound.buzz("boom")
		if rank >= 3 or throw.isNew then
			Sound.play(`birth{rank}`) -- più è raro, più è grande
		else
			Sound.play("boom", 1.2)
			Sound.play("copy")
		end
		onReveal()
	end

	local function frame(real: number)
		local time = Rules.stageTime(show, real)
		if show.grade >= 8 and math.abs(time - lastTime) < 1e-6 and real > 0 and real < show.born then
			return
		end
		local first = if show.twist > 0 then show.open + show.twist else 0
		local push = TripHud.count(throw, (real - first) / (show.born - first), real - show.born, show.reveal - real)
		for index = #cues, 1, -1 do
			local cue = cues[index]
			if time >= cue.at then
				table.remove(cues, index)
				task.spawn(cue.run)
			end
		end
		step(time)
		if not born then
			child.step(time)
		end
		local camera = workspace.CurrentCamera
		if camera then -- di traverso o in verticale, il reperto deve starci
			portrait = math.max(1, 1.15 / math.max(camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1), 0.3))
		end
		local view = scene.view
		-- l'uscita: si accuccia e schizza in alto. Nella scena dopo cade dal cielo sul suo piedistallo.
		local exit = if throw.full then math.clamp((real - show.reveal) / EXIT + 1, 0, 1) else 0
		local hop = if exit < 0.35 then -0.7 * smooth(exit / 0.35) else -0.7 + 46 * ((exit - 0.35) / 0.65) ^ 2
		local fitted, crest = shownSize, child.extents.Y -- `crest`: la cima più alta vista, a grandezza 1
		local kick = 0
		if time >= openAt then
			if not revealed then
				open()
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
					-- salto fuori dalla capsula verso la camera, fermo-immagine all'atterraggio, si scrolla, ti nota, salta di gioia
					local raw = after / slow
					local u = if raw < 0.36 then raw else math.max(0.36, raw - 0.09)
					if raw >= 0.36 and raw < 0.45 then
						clock = time - (raw - 0.36) * slow
					end
					local shake = math.sin(math.clamp((u - 0.37) / 0.2, 0, 1) * math.pi)
					local notice = smooth((u - 0.55) / 0.14)
					local joy = math.clamp((u - 0.7) / 0.5, 0, 1)
					local tall = child.extents.Y * shownSize -- i salti sono in proporzione, o coprirebbero il numero
					local air = math.min(u / 0.36, 1)
					local leap = math.sin(air * math.pi) * tall * (0.1 + rank * 0.01)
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
							if rank >= 4 then -- l'onda che accende il mondo
								Effects.shockwave(STAGE * CFrame.new(0, 0.4, 0), bright, 70, 0.7)
							end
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
				child.dress(after)
				if not quiet then
					child.echo(after)
				end
				-- misurata dal vero, salti esclusi; solo in su, così la camera non trema
				crest = math.max(crest, (child.reach() - frame.Y) / math.max(size, 0.05))
			end
			local body = child.extents
			if born and throw.rarity >= Config.newsRarity and not quiet and not skipped and after > again + 0.4 then
				again = after -- coriandoli a raffica
				Effects.confetti(confettiSpot.Position + Vector3.new(math.sin(after * 9) * 14, 0, 0), 0.8)
			end
			local since = time - openAt
			kick = if throw.full
				then math.exp(-3 * since) * 0.3 + (if born then math.exp(-3 * after) * 0.6 else 0)
				else 0
			if born then
				local size = shownSize * body.Y
				local away = (10.5 + size * 1.4) * (1 - 0.03 * math.min(after, 2))
				local goal = {
					angle = math.sin(after * 0.7) * 0.12 + 0.32 * kick,
					distance = away,
					height = 5.5 + after * 0.4,
					look = size * 0.46 + away * 0.14 + math.max(hop, 0) * 0.3,
					fov = 42,
				}
				local follow = 1 - math.exp(-6 * math.clamp(time - lastTime, 0, 0.1))
				last = {
					angle = last.angle + (goal.angle - last.angle) * follow,
					distance = last.distance + (goal.distance - last.distance) * follow,
					height = last.height + (goal.height - last.height) * follow,
					look = last.look + (goal.look - last.look) * follow,
					fov = last.fov + (goal.fov - last.fov) * follow,
				}
				view = last
			else
				last = view
			end
		end
		lastTime = time
		-- effetto vertigine: all'uscita lo sfondo si spalanca dietro al reperto, che resta grande uguale
		local fov = view.fov + 15 * kick
		local far = view.distance * portrait * Lens.dolly(view.fov, fov) * (1 - push * 0.012)
		local aim, tall = view.look, view.height
		if time >= openAt then
			-- Il ritratto: la cima (orecchie e reperto compresi) sempre sotto il numero, il nome ai piedi. Riserva spazio anche
			-- al rimbalzo e alla seconda riga dei nomi lunghi.
			local fit = child.extents * fitted
			local under = if show.grade == 9 then 0.352 elseif show.grade == 6 then 0.328 else 0.235 -- dove finisce il numero
			local safe = if camera then Ui.gui.AbsoluteSize.Y / math.max(1, camera.ViewportSize.Y) else 1
			local fill = math.min(FILLS[rank], 0.76 - under) * safe -- i piedi appena sopra il nome
			local height = math.max(crest * fitted / fill, math.max(fit.X, fit.Z) * 1.1, 6)
			-- la distanza vale per il muso, che è più vicino del centro
			local tight = (
				height / (2 * math.tan(math.rad(fov) / 2))
				+ math.max(fit.X, fit.Z) * (if rank >= 5 then 0.35 else 0.5)
			)
				* portrait
				* (1 - 0.04 * close)
			local share = smooth(math.clamp((real - show.born) / 0.45 + 1, 0, 1)) -- dalla capsula al ritratto senza strappi
			far += (tight - far) * share
			-- dall'alto: dietro il pet restano il pavimento e il mondo
			local high = view.height + (crest * fitted * 0.5 + far * 0.26 - view.height) * share
			local roof = 1 - safe * (1 - under) -- da 0 (in alto) a 1
			-- la mira giusta anche guardando dal basso: conta il muso (più vicino) e un margine per la sua festa
			local peak = 0.55 + crest * fitted * 1.04 - high
			local near = far - math.max(fit.X, fit.Z) * 0.5
			local lift = math.atan(peak / near) - math.atan((1 - 2 * roof) * math.tan(math.rad(fov) / 2))
			aim += (high + far * math.tan(lift) - aim) * share + math.max(hop, 0) * 0.3
			tall = high
		end
		local eye = Vector3.new(math.sin(view.angle) * far, tall, math.cos(view.angle) * far)
		local subject = (STAGE * CFrame.new(0, aim, 0)).Position
		if quiet then -- ferma e diritta, senza giri né scosse
			local fixed = STAGE * CFrame.lookAt(Vector3.new(0, tall, far), Vector3.new(0, aim, 0))
			shoot(fixed, FOV, subject)
			if camera then
				camera.CFrame = fixed
			end
		else
			shoot(CFrame.lookAt((STAGE * CFrame.new(eye)).Position, subject), fov, subject)
		end
		forge(real - show.born, show.reveal - real, time)
		sign(real - show.born, show.reveal - real, time)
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
	onTwist: (Capsule.Phase) -> (),
	onReveal: () -> (),
	onLand: () -> (),
}

-- `back` è dove torna la camera alla fine; `thrown` la rete appena lanciata (Aim.release), da qui in poi di questa scena.
function Cinematic.play(throw: Net.Throw, back: CFrame?, on: Script, thrown: Web.Net?)
	local net = thrown or Web.new(workspace, 1)
	local key = Rules.key(throw.object, Config.eras[throw.era].id)
	local trip = Rules.show(throw.era, throw.full, nil, nil, throw.clicks, nil, throw.quick)
	local camera = workspace.CurrentCamera
	if not camera then
		net:destroy()
		return
	end
	local start = camera.CFrame
	Effects.awaiting = if throw.full then key else nil
	local home = back or start
	-- le creature possibili di questo lancio aspettano lontano, fuori vista: così nascono con le texture già pronte
	local waiting: { Model } = {}
	local function ready(object: string, mark: number)
		local copy = Builder.creature(Rules.key(object, Config.eras[throw.era].id), CFrame.new(0, 3000, 0), 1, mark)
		copy.Parent = workspace
		table.insert(waiting, copy)
	end
	ready(throw.object, throw.mark)
	local better = throw.rest and throw.featured and throw.rest[throw.featured]
	if better then
		ready(better.object, better.mark)
	end
	local ok, problem = pcall(function()
		flight(throw, net, start, on.onOmen)
		if trip.omen > 0 then
			jackpot(trip.omen, on.onOmen)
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
		local rank = Rules.rank(throw.size, throw.mark)
		local show = Rules.show(throw.era, throw.full, reveal, rank, throw.clicks, throw.rarity, throw.quick)
		on.onStage(show.born, show.twist > 0)
		stage(throw, net, show, on.onReveal, on.onTwist)
		on.onLand()
		if throw.full then
			landing(throw, show.total - show.landAt, home)
		end
	end)
	for _, copy in waiting do
		copy:Destroy()
	end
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
	local ok, problem = pcall(stage, throw, Web.new(workspace, 1), show, function()
		TripHud.reveal(throw)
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
