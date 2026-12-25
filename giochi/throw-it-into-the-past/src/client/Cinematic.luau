--!strict
-- Lo spettacolo di un lancio, visto solo da chi lancia: volo, viaggio nel tempo (Trip), rivelazione (Reveals), caduta nel museo.
-- Il palco si costruisce una volta sola, lontano dalla mappa.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Alive = require(script.Parent.Alive)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Museum = require(script.Parent.Museum)
local Net = require(ReplicatedStorage.Shared.Net)
local Overlay = require(script.Parent.Overlay)
local Reveals = require(script.Parent.Reveals)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Trip = require(script.Parent.Trip)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build
local glow = require(ReplicatedStorage.Shared.Glow)

local WHITE = Color3.new(1, 1, 1)
local STAGE = CFrame.new(0, 4000, 2000)
local RAYS = 12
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
	Effects.tintRift(color, 7, Rules.isAhead(throw.era))
	local slowed, dived = false, false
	Effects.fly(throw, function(position, direction, progress)
		local slow = smooth((progress - 0.38) / 0.22) * (1 - smooth((progress - 0.74) / 0.12))
		local dive = smooth((progress - 0.76) / 0.24)
		local heading = CFrame.lookAt(position, position + direction)
		local orbit = CFrame.Angles(0, 0.55 * (1 - smooth(progress / 0.35)) - 0.85 * slow, 0)
		local eye = (heading * orbit * CFrame.new(0, 3.5 - 1.5 * slow, 15 - 3 * slow + 6 * dive)).Position
		local look = position:Lerp(Effects.target(throw.era).Position, 0.25 - 0.15 * slow + 0.4 * dive)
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

-- Il palco: la rivelazione della sua rarità (Reveals), il colpo di scena, poi il reperto che gira nella festa.
local function stage(throw: Net.Throw, reveal: string, show: Rules.Show, onReveal: () -> ())
	local era = Config.eras[throw.era]
	local key = Rules.key(throw.object, era.id)
	local rank = math.max(throw.size, throw.mark)
	local eraColor, rareColor = Color3.fromHex(era.color), Color3.fromHex(Rules.color(throw.size, throw.mark))
	local bright = if rank > 1 then rareColor else eraColor
	local function paint(back: Color3, front: Color3)
		backdrop.Color = glow(back)
		for _, ray in rays do
			ray.Color = glow(front)
		end
	end

	local root = Instance.new("Folder")
	root.Name = "Reveal"
	local model = build(key, STAGE, 1, throw.mark)
	local extents = model:GetExtentsSize()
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
	local step = Reveals[reveal](scene)

	-- Dopo il colpo di scena la taglia sale un gradino alla volta, e a ogni gradino il reperto cresce.
	local grown, grownAt = 1, -math.huge
	if reveal == "giant" then
		grown = 1.45
	elseif throw.size > 1 then
		for size = 2, throw.size do
			table.insert(cues, {
				at = show.open + (if throw.full then 0.45 + (size - 2) * 0.35 else 0.1),
				run = function()
					local info = Config.sizes[size]
					local color = Color3.fromHex(info.color)
					grown, grownAt = 1 + (info.scale - 1) * 0.65, os.clock()
					Effects.shockwave(STAGE * CFrame.new(0, 0.4, 0), color, 20 + size * 5, 0.5)
					Overlay.flash(color, 0.25, 0.3)
					Effects.shake = math.max(Effects.shake, 0.4 + size * 0.2)
					Sound.play("era", 1 + size * 0.3, 1.2)
				end,
			})
		end
	end

	local moons: { BasePart } = {} -- più è raro, più stelline gli girano attorno
	local revealed, again = false, 0
	local last = scene.view
	local shownSize = grown
	local portrait = 1
	local function open()
		revealed = true
		last = scene.view
		paint(bright:Lerp(Color3.fromHex("110735"), 0.86), bright:Lerp(Color3.fromHex("1C0B4A"), 0.64))
		Overlay.flash(WHITE, if throw.full then 0.45 else 0.25)
		Effects.shake = math.max(Effects.shake, 0.8 + rank * 0.4)
		Effects.party(confettiSpot.Position, 0.7)
		Effects.stars(confettiSpot.Position, bright, 1.6 + rank * 0.4)
		Sound.play("boom", 1.2)
		Sound.buzz("boom")
		Sound.play(if rank >= 3 then "jackpot" elseif throw.isNew then "found" else "copy")
		if throw.full then
			Sound.play("sparkle")
		end
		for index = 1, (rank - 1) * 4 do
			local star = build("star", STAGE, 0.36, nil, if index % 2 == 0 then WHITE else rareColor)
			local moon = star:GetChildren()[1] :: BasePart
			moon.Material, moon.Color = Enum.Material.Neon, glow(moon.Color)
			moon.Parent = root
			moons[index] = moon
		end
		onReveal()
	end

	Effects.animate(show.reveal, function(_, time)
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
		if time >= show.open then
			if not revealed then
				open()
			end
			local after = time - show.open
			local pop =
				TweenService:GetValue(math.min(after / 0.9, 1), Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
			shownSize += (grown - shownSize) * 0.18
			local squash = if reveal == "giant" then 1 else 0.4 + 0.6 * pop
			local bounce = 1 + 0.12 * math.exp(-6 * (os.clock() - grownAt))
			local lift = if reveal == "giant" then 0 else math.sin(after * 3) * 0.2 + 0.35
			local turn = if reveal == "giant"
				then after * 0.2
				else -2.4 * math.exp(-after * 2.6) + math.sin(after * 1.1) * 0.5
			place(CFrame.new(0, lift, 0) * CFrame.Angles(0, turn, 0), math.max(shownSize * squash * bounce, 0.05))
			if throw.rarity >= Config.newsRarity then -- arcobaleno e coriandoli a raffica
				if reveal ~= "eclipse" then -- l'eclissi ha già il suo cielo
					paint(
						Color3.fromHSV((after * 0.5 + 0.5) % 1, 0.8, 0.35),
						Color3.fromHSV(after * 0.5 % 1, 0.8, 0.75)
					)
				end
				if after > again + 0.4 then
					again = after
					Effects.confetti(confettiSpot.Position + Vector3.new(math.sin(after * 9) * 14, 0, 0), 0.8)
				end
			end
			for index, moon in moons do
				local angle = after * 2.4 + index / #moons * math.pi * 2
				local radius = (math.max(extents.X, extents.Z) * 0.5 * shownSize + 3) * math.min(after * 3, 1)
				local height = extents.Y * shownSize * 0.5 + math.sin(angle * 2 + index) * extents.Y * 0.22
				moon.CFrame = STAGE
					* CFrame.new(math.cos(angle) * radius, height, math.sin(angle) * radius)
					* CFrame.Angles(0, after * 4 + index, 0)
			end
			local settle = smooth(after / 0.9)
			local size = shownSize * extents.Y
			local wide = if reveal == "giant" then 11 else 0
			local final = {
				angle = math.sin(after * 0.7) * 0.12,
				distance = 10.5 + size * 1.2 + wide,
				height = 5.5 + after * 0.4 + wide * 0.45,
				look = size * 0.46,
				fov = 42,
			}
			view = {
				angle = last.angle + (final.angle - last.angle) * settle,
				distance = last.distance + (final.distance - last.distance) * settle,
				height = last.height + (final.height - last.height) * settle,
				look = last.look + (final.look - last.look) * settle,
				fov = last.fov + (final.fov - last.fov) * settle,
			}
		end
		Alive.pose(entry, time)
		local far = view.distance * portrait
		local eye = Vector3.new(math.sin(view.angle) * far, view.height, math.cos(view.angle) * far)
		shoot(
			CFrame.lookAt((STAGE * CFrame.new(eye)).Position, (STAGE * CFrame.new(0, view.look, 0)).Position),
			view.fov
		)
	end)
	root:Destroy()
	scene.plinth(true)
	Overlay.flash(bright:Lerp(WHITE, 0.5), 0.35)
end

-- La camera aspetta davanti al piedistallo; la caduta la fa Effects quando il server mette il reperto.
local function landing(throw: Net.Throw, seconds: number, back: CFrame)
	local home = Museum.await(Rules.key(throw.object, Config.eras[throw.era].id), 1)
	if not home then
		return
	end
	local target = home.Position + Vector3.new(0, 5, 0)
	local deep = home.Position.Y < 0
	Effects.animate(seconds, function(progress)
		local around = CFrame.Angles(0, 0.35 - progress * 0.3, 0)
		local eye = (home * around * CFrame.new(0, 10 + progress * 3, 27)).Position
		-- da un piano sotto terra si torna con uno stacco: la camera passerebbe nella roccia
		local leave = if deep then 0 else smooth((progress - 0.75) / 0.25)
		shoot(CFrame.lookAt(eye, target):Lerp(back, leave), 62)
	end)
	if deep then
		Overlay.flash(WHITE, 0.4, 0.8)
	end
end

export type Script = {
	onTravel: Trip.Move,
	onStage: (number) -> (), -- i secondi che mancano al colpo di scena
	onReveal: () -> (),
	onLand: () -> (),
}

-- `back` è dove torna la camera alla fine.
function Cinematic.play(throw: Net.Throw, back: CFrame?, on: Script)
	local key = Rules.key(throw.object, Config.eras[throw.era].id)
	local seconds = Rules.show(throw.era, throw.full).tunnel
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local start = camera.CFrame
	Effects.awaiting = if throw.full then key else nil
	local home = back or start
	local ok, problem = pcall(function()
		flight(throw, start)
		Trip.run(throw, seconds, shoot, on.onTravel)
		-- solo adesso il reperto è deciso: le sfere prese in viaggio possono averlo migliorato
		local reveal = Rules.reveal(key, throw.size, throw.mark, throw.full)
		local show = Rules.show(throw.era, throw.full, reveal)
		on.onStage(show.open)
		stage(throw, reveal, show, on.onReveal)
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
