--!strict
-- Lo spettacolo di un lancio, visto solo da chi lancia: volo, galleria del tempo, rivelazione, caduta nel museo.
-- Galleria e palco si costruiscono una volta sola, lontano dalla mappa.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Net = require(ReplicatedStorage.Shared.Net)
local Overlay = require(script.Parent.Overlay)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local build = require(ReplicatedStorage.Shared.ModelBuilder)

local WHITE = Color3.new(1, 1, 1)
local TUNNEL = CFrame.new(0, 4000, 0) -- si percorre verso -Z
local STAGE = CFrame.new(0, 4000, 2000)
local SECTION = 150 -- lunghezza di un'epoca nella galleria
local RADIUS = 34
local RAYS = 12
local LEAKS = 16
local FOV = 70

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

-- Una sagoma nera: si intuisce cosa c'è, senza rovinare la sorpresa.
local function blacken(model: Model)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Material = Enum.Material.SmoothPlastic
			part.Color = Color3.fromHex("0B0620")
			part.Transparency = 0
			part.CastShadow = false
		end
	end
end

local function buildTunnel()
	local random = Random.new(7)
	local side = 2 * RADIUS * math.tan(math.pi / 8)
	for era, info in Config.eras do
		local color = Color3.fromHex(info.color)
		local start = TUNNEL * CFrame.new(0, 0, -(era - 1) * SECTION)
		for face = 1, 8 do
			local turn = CFrame.Angles(0, 0, face * math.pi / 4)
			local wall = start * turn * CFrame.new(0, RADIUS + 1, -SECTION / 2)
			local shade = color:Lerp(Color3.fromHex("3A1590"), if face % 2 == 0 then 0.5 else 0.68)
			block(Vector3.new(side + 1, 2, SECTION), wall, shade)
			for ring = 0, 4 do
				local arc = start * turn * CFrame.new(0, RADIUS - 0.5, -ring * SECTION / 5)
				block(
					Vector3.new(side, 1.4, if ring == 0 then 5 else 1.4),
					arc,
					if ring == 0 then WHITE else color,
					true
				)
			end
		end
		for hour = 1, 12 do -- ogni porta è un quadrante d'orologio
			local long = hour % 3 == 0
			local turn = CFrame.Angles(0, 0, hour * math.pi / 6)
			local size = Vector3.new(if long then 1.8 else 1, if long then 7 else 4, 1)
			block(size, start * turn * CFrame.new(0, RADIUS - size.Y / 2 - 3, 0), color:Lerp(WHITE, 0.7), true)
		end
		for _ = 1, 6 do
			local turn = CFrame.Angles(0, 0, random:NextNumber(0, math.pi * 2))
			local streak = start * turn * CFrame.new(0, RADIUS - 3, -random:NextNumber(20, SECTION - 40))
			block(Vector3.new(0.5, 0.5, random:NextNumber(30, 60)), streak, color:Lerp(WHITE, 0.6), true)
		end
		for index = 1, 4 do
			local object = Config.objects[(era + index) % #Config.objects + 1]
			local angle = CFrame.Angles(0, 0, index * 2.4 + era)
			local position = (start * angle * CFrame.new(0, 21, -index * SECTION / 5)).Position
			local frame = CFrame.new(position)
				* CFrame.Angles(random:NextNumber(-0.6, 0.6), 0, random:NextNumber(-0.6, 0.6))
			local model = build(Artifacts.finds[Rules.key(object.id, info.id)].parts, frame, 2.6)
			blacken(model)
			model.Parent = scenery
		end
		task.wait() -- un'epoca per fotogramma: l'ingresso nel gioco resta fluido
	end
	block(Vector3.new(RADIUS * 3, RADIUS * 3, 2), TUNNEL * CFrame.new(0, 0, -#Config.eras * SECTION), WHITE, true)
end

-- Le lancette che precedono l'oggetto e corrono all'indietro
local hands: { { part: BasePart, speed: number } } = {}
for index, length in { 20, 13 } do
	local hand = block(Vector3.new(1.5, length, 0.6), TUNNEL, WHITE, true)
	hand.Transparency = 0.25
	hands[index] = { part = hand, speed = if index == 1 then 13 else 2.6 }
end

local wheel = Instance.new("Model")
local pedestal = Instance.new("Model")
local rays: { BasePart } = {}
local leaks: { BasePart } = {}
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
	local lay = CFrame.Angles(0, 0, math.pi / 2)
	local rim = block(Vector3.new(3, 19, 19), STAGE * CFrame.new(0, -1.6, 0) * lay, Color3.fromHex("FFC629"))
	local top = block(Vector3.new(3, 16.6, 16.6), STAGE * CFrame.new(0, -1.5, 0) * lay, Color3.fromHex("6A3DF0"))
	for _, disc in { rim, top } do
		(disc :: Part).Shape = Enum.PartType.Cylinder
		disc.Parent = pedestal
	end
	pedestal.WorldPivot = STAGE
	pedestal.Parent = scenery
	for index = 1, LEAKS do -- la luce che filtra dalla sagoma prima della rivelazione
		leaks[index] = block(Vector3.one, STAGE, WHITE, true)
		leaks[index].Transparency = 1
	end
	local lamp = Instance.new("PointLight")
	lamp.Range, lamp.Brightness = 60, 2.5
	local holder = Instance.new("Attachment")
	lamp.Parent = holder
	holder.Parent = rim
	holder.WorldPosition = (STAGE * CFrame.new(8, 16, 24)).Position
end

task.spawn(function()
	buildStage()
	buildTunnel()
	scenery.Parent = workspace
end)

local calm = GuiService.ReducedMotionEnabled
GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
	calm = GuiService.ReducedMotionEnabled
end)

local lastShot = os.clock()
function Cinematic.shoot(frame: CFrame, fov: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local now = os.clock()
	Effects.shake *= math.exp(-6 * math.min(now - lastShot, 0.1))
	lastShot = now
	local shake = if calm then 0 else Effects.shake
	local wobble = CFrame.new(math.noise(now * 22, 0) * shake * 2, math.noise(0, now * 22) * shake * 2, 0)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = frame * wobble * CFrame.Angles(0, 0, math.noise(now * 18, 9) * shake * 0.06)
	camera.FieldOfView = if calm then FOV else fov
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
end

-- La camera parte accanto alle mani, si lancia dietro l'oggetto, gli gira attorno mentre il tempo rallenta
-- davanti allo squarcio e ci si tuffa dentro con lui.
local function flight(throw: Net.Throw, start: CFrame)
	local color = Color3.fromHex(Config.eras[throw.era].color)
	Sound.play("zoom", 1.1)
	Overlay.bars(true)
	Effects.tintRift(color, 7)
	local slowed, dived = false, false
	Effects.fly(throw, function(position, direction, progress)
		local slow = smooth((progress - 0.38) / 0.22) * (1 - smooth((progress - 0.74) / 0.12))
		local dive = smooth((progress - 0.76) / 0.24)
		local heading = CFrame.lookAt(position, position + direction)
		local orbit = CFrame.Angles(0, 0.55 * (1 - smooth(progress / 0.35)) - 0.85 * slow, 0)
		local eye = (heading * orbit * CFrame.new(0, 3.5 - 1.5 * slow, 15 - 3 * slow + 6 * dive)).Position
		local look = position:Lerp(Effects.core.Position, 0.25 - 0.15 * slow + 0.4 * dive)
		local roll = CFrame.Angles(0, 0, 0.22 * slow - 0.5 * dive)
		local chase = CFrame.lookAt(eye, look) * roll
		shoot(
			start:Lerp(chase, smooth(progress / 0.2)),
			48 + 50 * smooth(progress / 0.25) * (1 - slow) + 6 * slow + 14 * dive
		)
		Overlay.lines((1 - slow) * 0.8 + dive * 0.2)
		if slow > 0.5 and not slowed then
			slowed = true
			Sound.play("riser", 3.2, 0.6)
		elseif dive > 0.05 and not dived then
			dived = true
			Sound.play("zoom", 1.6, 0.7)
			Effects.shake = 1
		end
	end)
	Effects.tintRift(nil)
	Sound.play("boom")
	Sound.buzz("hit")
end

-- Si attraversano davvero tutte le epoche fino a quella raggiunta: più lontano è il lancio, più lungo il viaggio.
local function tunnel(throw: Net.Throw, seconds: number, onMove: (number, number, boolean) -> ())
	local color = Color3.fromHex(Config.eras[throw.era].color)
	Overlay.flash(WHITE, 0.35)
	Overlay.lines(1)
	Sound.play("tunnel")
	local object = Effects.object(throw.object, throw.era, 3)
	local lamp = Instance.new("PointLight")
	lamp.Range, lamp.Brightness = 60, 5
	lamp.Parent = object:FindFirstChildWhichIsA("BasePart")
	object.Parent = scenery
	local length = throw.era * SECTION - 60
	local passed = 0
	local kick, kickAt = 0, 0 -- a ogni porta: strattone della camera e balzo dell'oggetto
	Effects.shake = 1
	Effects.animate(seconds, function(progress, time)
		local depth = length * (0.35 * progress + 0.65 * smooth(progress))
		local sway = CFrame.new(math.sin(time * 5) * 4, math.cos(time * 4) * 3, 0)
		local since = math.exp(-5 * (time - kickAt))
		local roll = CFrame.Angles(0, 0, math.sin(time * 2.6) * 0.5 + kick * since * 0.6)
		shoot(TUNNEL * CFrame.new(0, 0, -depth) * sway * roll, 105 - 20 * smooth(progress) + 14 * since)
		local ahead = CFrame.new(math.sin(time * 6) * 2, math.cos(time * 7) * 1.5 - 2, -depth - 17)
		object:ScaleTo(1 + 0.55 * since)
		object:PivotTo(TUNNEL * ahead * CFrame.Angles(time * 9, time * 7, 0))
		for _, hand in hands do
			local turn = CFrame.Angles(0, 0, time * hand.speed)
			hand.part.CFrame = TUNNEL
				* CFrame.new(0, 0, -depth - 52)
				* turn
				* CFrame.new(0, hand.part.Size.Y / 2 - 1.5, 0)
		end
		local era = math.min(math.floor((depth + 45) / SECTION) + 1, throw.era)
		if era > passed then
			passed = era
			Sound.play("era", 0.8 + era * 0.12)
			Effects.shake = math.max(Effects.shake, 0.7)
			kick, kickAt = if era % 2 == 0 then 1 else -1, time
			local gate = object:GetPivot()
			local eraColor = Color3.fromHex(Config.eras[era].color)
			Effects.stars(gate.Position, eraColor, 2.5)
			Effects.shockwave(CFrame.new(gate.Position) * CFrame.Angles(math.pi / 2, 0, 0), eraColor, 26, 0.5)
			Sound.buzz("tap")
			onMove(era, throw.years ^ progress, true)
		else
			onMove(era, throw.years ^ progress, false)
		end
	end)
	object:Destroy()
	Overlay.lines(0)
	Overlay.flash(color:Lerp(WHITE, 0.6), 0.4)
end

type Look = { part: BasePart, color: Color3, material: Enum.Material, transparency: number }

-- Buio, raggi che girano, una sagoma nera che trema... e poi il reperto a colori.
local function stage(throw: Net.Throw, seconds: number, onReveal: () -> ())
	local era = Config.eras[throw.era]
	local eraColor, rareColor = Color3.fromHex(era.color), Color3.fromHex(Rules.color(throw.size, throw.mark))
	local night = eraColor:Lerp(Color3.fromHex("12082E"), 0.72)
	local function paint(back: Color3, front: Color3)
		backdrop.Color = back
		for _, ray in rays do
			ray.Color = front
		end
	end
	paint(night:Lerp(Color3.new(), 0.45), night)

	local model = build(Artifacts.finds[Rules.key(throw.object, era.id)].parts, STAGE, 1, throw.mark)
	local looks: { Look } = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			table.insert(
				looks,
				{ part = part, color = part.Color, material = part.Material, transparency = part.Transparency }
			)
		end
	end
	blacken(model)
	local extents = model:GetExtentsSize()
	local distance = math.max(extents.Y * 2.9, extents.X * 1.8) + 8
	model.Parent = scenery

	local middle = STAGE.Position + Vector3.new(0, extents.Y * 0.45, 0)
	local suspense = seconds * (if throw.full then 0.45 else 0.3)
	Sound.play("riser", math.min(2.4 / suspense, 5))
	local function film(zoom: number, height: number, fov: number, side: number?)
		shoot(CFrame.lookAt(middle + Vector3.new(side or 0, height, distance * zoom), middle), fov)
	end
	local sizeBeats = if throw.full then 3 else 1
	local beats = sizeBeats + (if throw.mark > 1 then 1 else 0)
	-- Tre battiti per la taglia (uno solo, col colore finale, per un doppione): a ogni battito il palco può salire di rarità.
	-- Se c'è un segno del tempo ne arriva uno in più, a sorpresa, e colora tutto.
	local beat, beatAt = 0, 0
	local glow = eraColor
	Effects.animate(suspense, function(progress, time)
		if beat < beats and progress > 0.16 + beat * 0.26 then
			beat += 1
			beatAt = time
			Effects.shake = 0.5 + beat * 0.15
			Sound.buzz("tap")
			local marked = beat > sizeBeats
			if marked or throw.size > beat then
				local rare = if marked
					then rareColor
					else Color3.fromHex(Config.sizes[if throw.full then beat + 1 else throw.size].color)
				glow = rare
				paint(rare:Lerp(Color3.fromHex("12082E"), 0.82), rare:Lerp(Color3.fromHex("12082E"), 0.68))
				Overlay.flash(rare, 0.25, if marked then 0.7 else 0.4)
				Effects.shockwave(STAGE * CFrame.new(0, 0.3, 0), rare, if marked then 36 else 22, 0.5)
				Sound.play("era", 1 + beat * 0.3, 1.3)
				if marked then
					Sound.play("sparkle", 0.8 + throw.mark * 0.1)
				end
			else
				Sound.play("boom", 1.5 + beat * 0.15, 0.35)
			end
		end
		local throb = if beat > 0 then math.exp(-7 * (time - beatAt)) else 0
		local rise =
			TweenService:GetValue(math.min(progress / 0.22, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		local lift = CFrame.new(0, (rise - 1) * 16, 0)
		pedestal:PivotTo(STAGE * lift)
		local jitter = math.noise(time * 26, 3) * progress * 0.5
		model:ScaleTo(1 + 0.16 * throb)
		model:PivotTo(
			STAGE * lift * CFrame.new(jitter, 0, 0) * CFrame.Angles(0, (1 - progress) ^ 2 * -math.pi * 5, jitter * 0.12)
		)
		wheel:PivotTo(STAGE * CFrame.new(0, 5, -42) * CFrame.Angles(0, 0, time * (0.4 + progress)))
		for index, leak in leaks do
			local shown = math.clamp(progress * 1.5 - index / LEAKS * 0.9, 0, 1)
			local length = extents.Magnitude * (0.55 + 0.35 * math.sin(index * 2.4 + time * 3)) * shown + 0.1
			local turn = CFrame.Angles(0, 0, index * 2.399 + time * 0.8)
			leak.Transparency = 1 - shown * 0.6
			leak.Color = glow:Lerp(WHITE, 0.55)
			leak.Size = Vector3.new(0.12 + shown * 0.22, length, 0.1)
			leak.CFrame = CFrame.new(middle - Vector3.new(0, 0, extents.Z / 2 + 0.5))
				* turn
				* CFrame.new(0, length / 2, 0)
		end
		film(1.6 - 0.62 * smooth(progress) - 0.05 * throb, 3, 50 - 8 * progress, 5 * (1 - smooth(progress * 1.4)))
	end)
	for _, leak in leaks do
		leak.Transparency = 1
	end
	model:ScaleTo(1)
	pedestal:PivotTo(STAGE)

	for _, look in looks do
		look.part.Color, look.part.Material, look.part.Transparency = look.color, look.material, look.transparency
	end
	local rank = math.max(throw.size, throw.mark)
	local bright = if rank > 1 then rareColor else eraColor
	paint(bright:Lerp(Color3.fromHex("2A1266"), 0.78), bright:Lerp(Color3.fromHex("2A1266"), 0.42))
	Overlay.flash(WHITE, 0.3)
	Effects.shake = 0.8 + rank * 0.5
	Effects.confetti(confettiSpot.Position, 0.7)
	Effects.stars(confettiSpot.Position, bright, 1.6 + rank * 0.4)
	Effects.shockwave(STAGE * CFrame.new(0, 5, -6) * CFrame.Angles(math.pi / 2, 0, 0), WHITE, 60, 0.7)
	Effects.shockwave(STAGE * CFrame.new(0, 0.3, 0), bright, 34, 0.8)
	Sound.play("boom", 1.2)
	Sound.buzz("boom")
	Sound.play(if rank >= 3 then "jackpot" elseif throw.isNew then "found" else "copy")
	if throw.full then
		Sound.play("sparkle")
	end
	onReveal()

	-- Più è raro, più stelline gli girano attorno.
	local moons: { BasePart } = {}
	for index = 1, (rank - 1) * 4 do
		moons[index] = block(Vector3.one * 0.7, STAGE, if index % 2 == 0 then WHITE else rareColor, true)
	end
	local width = math.max(extents.X, extents.Z) * 0.5 + 2.5
	local again = 0
	Effects.animate(seconds - suspense, function(progress, time)
		local pop = TweenService:GetValue(math.min(time / 0.5, 1), Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
		local bob = math.sin(time * 5) * 0.25
		model:PivotTo(
			STAGE * CFrame.new(0, (1 - pop) * 3 + bob + 0.25, 0) * CFrame.Angles(0, math.sin(time * 1.8) * 0.45, 0)
		)
		wheel:PivotTo(STAGE * CFrame.new(0, 5, -42) * CFrame.Angles(0, 0, time * 0.5))
		if throw.rarity >= Config.newsRarity or throw.size == #Config.sizes then -- arcobaleno e coriandoli a raffica
			paint(Color3.fromHSV((time * 0.5 + 0.5) % 1, 0.8, 0.35), Color3.fromHSV(time * 0.5 % 1, 0.8, 0.75))
			if time > again + 0.4 then
				again = time
				Effects.confetti(confettiSpot.Position + Vector3.new(math.sin(time * 9) * 14, 0, 0), 0.8)
			end
		end
		for index, moon in moons do
			local turn = time * 2.4 + index / #moons * math.pi * 2
			local radius = width * math.min(time * 4, 1)
			moon.Position = middle
				+ Vector3.new(
					math.cos(turn) * radius,
					math.sin(turn * 2 + index) * extents.Y * 0.2,
					math.sin(turn) * radius
				)
		end
		film(1.12 - 0.17 * pop - progress * 0.05, 3 + progress, 44, math.sin(time * 0.9) * 2)
	end)
	for _, moon in moons do
		moon:Destroy()
	end
	model:Destroy()
	Overlay.flash(bright:Lerp(WHITE, 0.5), 0.35)
end

-- La camera aspetta davanti al piedistallo; la caduta la fa Effects quando il server mette il reperto.
local function landing(throw: Net.Throw, seconds: number, back: CFrame)
	local plot = Effects.plotOf(throw.userId)
	local folder = plot and plot:FindFirstChild("Artifacts")
	local artifact = folder and folder:WaitForChild(Rules.key(throw.object, Config.eras[throw.era].id), 1)
	if not artifact then
		return
	end
	local home = (artifact:GetAttribute("Home") or (artifact :: Model).WorldPivot) :: CFrame
	local target = home.Position + Vector3.new(0, 5, 0)
	Effects.animate(seconds, function(progress)
		local around = CFrame.Angles(0, 0.35 - progress * 0.3, 0)
		local eye = (home * around * CFrame.new(0, 9 + progress * 3, 25)).Position
		shoot(CFrame.lookAt(eye, target):Lerp(back, smooth((progress - 0.75) / 0.25)), 62)
	end)
end

export type Script = {
	onTravel: (number, number, boolean) -> (), -- epoca, anni, epoca appena cambiata
	onStage: () -> (),
	onReveal: () -> (),
	onLand: () -> (),
}

-- `back` è dove torna la camera alla fine.
function Cinematic.play(throw: Net.Throw, back: CFrame?, on: Script)
	local show = Rules.show(throw.era, throw.full)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local start = camera.CFrame
	Effects.awaiting = if throw.full then Rules.key(throw.object, Config.eras[throw.era].id) else nil
	local home = back or start
	local ok, problem = pcall(function()
		flight(throw, start)
		tunnel(throw, show.tunnel, on.onTravel)
		on.onStage()
		stage(throw, show.reveal, on.onReveal)
		on.onLand()
		if throw.full then
			landing(throw, show.total - show.landAt, home)
		end
	end)
	Effects.awaiting = nil
	Overlay.lines(0)
	Overlay.bars(false)
	Cinematic.restore(home) -- qualunque cosa succeda
	if not ok then
		warn(problem)
	end
end

return Cinematic
