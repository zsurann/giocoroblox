--!strict
-- Gli effetti nel mondo, visti da tutti: volo, squarcio, reperti che cadono e saltellano, eventi.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Net = require(ReplicatedStorage.Shared.Net)
local Sound = require(script.Parent.Sound)
local build = require(ReplicatedStorage.Shared.ModelBuilder)

local STAR = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SQUARE = "rbxasset://textures/particles/SquareParticle.png"
local HOP_EVERY, HOP_SECONDS = 3, 0.5
local HOP_DISTANCE = 120 -- oltre, i reperti stanno fermi: su telefono sono troppi da muovere

local Effects = {
	multiplier = 1, -- del proprio museo: serve alle scritte dei soldi
	shake = 0, -- quanto trema la camera durante lo spettacolo; si spegne da solo
}

local player = Players.LocalPlayer
local map = workspace:WaitForChild("Map")
local rift = map:WaitForChild("Rift") :: Model
local core = rift:WaitForChild("Core") :: BasePart
local rings: { Model } = {}
for index = 1, 3 do
	rings[index] = rift:WaitForChild(`Ring{index}`) :: Model
end
local hands = { rift:WaitForChild("Hand1") :: BasePart, rift:WaitForChild("Hand2") :: BasePart }
Effects.core = core

function Effects.animate(seconds: number, step: (number, number) -> ())
	local start = os.clock()
	while true do
		local progress = math.min((os.clock() - start) / seconds, 1)
		step(progress, os.clock() - start)
		if progress == 1 then
			return
		end
		RunService.RenderStepped:Wait()
	end
end
local animate = Effects.animate

type Burst = {
	texture: string,
	count: number,
	colors: { string | Color3 },
	size: number,
	speed: number,
	life: number,
	fall: number?,
	spread: number?,
}

-- Uno sbuffo di particelle in un punto. Un emettitore per colore: ognuno resta pieno e vivace.
local function burst(position: Vector3, options: Burst)
	local point = Instance.new("Attachment")
	point.Position = position
	point.Parent = workspace.Terrain
	for _, color in options.colors do
		local emitter = Instance.new("ParticleEmitter")
		emitter.Enabled = false
		emitter.Texture = options.texture
		emitter.Color = ColorSequence.new(if type(color) == "string" then Color3.fromHex(color) else color)
		emitter.LightInfluence = if options.texture == SMOKE then 1 else 0
		emitter.LightEmission = if options.texture == STAR then 1 else 0
		emitter.Size = if options.texture == SMOKE
			then NumberSequence.new(options.size, options.size * 2)
			else NumberSequence.new(options.size, 0)
		emitter.Transparency = NumberSequence.new(0, if options.texture == SMOKE then 1 else 0)
		emitter.Speed = NumberRange.new(options.speed * 0.4, options.speed)
		emitter.Drag = 2
		emitter.Acceleration = Vector3.new(0, -(options.fall or 0), 0)
		emitter.SpreadAngle = Vector2.new(options.spread or 180, options.spread or 180)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.RotSpeed = NumberRange.new(-260, 260)
		emitter.Lifetime = NumberRange.new(options.life * 0.6, options.life)
		emitter.Parent = point
		emitter:Emit(options.count)
	end
	task.delay(options.life + 0.2, point.Destroy, point)
end

local CONFETTI: { string | Color3 } = { "FF4D8D", "FFD23F", "39E6FF", "7CFF6B", "B388FF" }
function Effects.confetti(position: Vector3, size: number)
	burst(position, {
		texture = SQUARE,
		count = 12,
		colors = CONFETTI,
		size = size,
		speed = size * 90,
		life = 1.8,
		fall = size * 50,
	})
end

function Effects.stars(position: Vector3, color: Color3, size: number)
	burst(position, { texture = STAR, count = 22, colors = { color }, size = size, speed = size * 14, life = 1 })
end

-- Un anello luminoso che si allarga. `frame` guarda in su: l'anello sta sul suo piano XZ.
function Effects.shockwave(frame: CFrame, color: Color3, radius: number, seconds: number)
	local ring = Instance.new("Part")
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = color
	ring.Anchored = true
	ring.CanCollide, ring.CanTouch, ring.CanQuery, ring.CastShadow = false, false, false, false
	ring.Size = Vector3.new(0.4, 1, 1)
	ring.CFrame = frame * CFrame.Angles(0, 0, math.pi / 2)
	ring.Transparency = 0.2
	ring.Parent = workspace
	local goal = { Size = Vector3.new(0.4, radius * 2, radius * 2), Transparency = 1 }
	TweenService:Create(ring, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
	task.delay(seconds, ring.Destroy, ring)
end

-- Il braccio del proprio personaggio, subito al tocco: copre l'attesa della risposta del server.
function Effects.swing()
	Sound.play("swing")
	local character = player.Character
	local shoulder = character and character:FindFirstChild("RightShoulder", true) :: any
	if not shoulder then
		return
	end
	local start = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.PreSimulation:Connect(function()
		local progress = (os.clock() - start) / 0.4
		if progress >= 1 or not shoulder.Parent then
			connection:Disconnect()
			return
		end
		shoulder.Transform = CFrame.Angles(math.rad(200) * math.sin(progress * math.pi), 0, 0)
	end)
end

-- L'oggetto lanciato, con la scia del colore dell'epoca.
function Effects.object(objectId: string, era: number, scale: number): Model
	local model = build(Artifacts.objects[objectId], CFrame.identity, scale)
	local body = model:FindFirstChildWhichIsA("BasePart") :: BasePart
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, bottom.Position = Vector3.new(0, scale * 0.6, 0), Vector3.new(0, -scale * 0.6, 0)
	top.Parent, bottom.Parent = body, body
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = top, bottom
	trail.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHex(Config.eras[era].color))
	trail.Transparency = NumberSequence.new(0, 1)
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.LightEmission = 0.8
	trail.LightInfluence = 0
	trail.Lifetime = 0.5
	trail.FaceCamera = true
	trail.Parent = body
	return model
end

-- Lo squarcio inghiotte l'oggetto.
function Effects.swallow(color: Color3)
	local vortex = core:FindFirstChild("Vortex") :: ParticleEmitter?
	if vortex then
		vortex:Emit(3)
	end
	Effects.stars(core.Position, color, 8)
	Effects.shockwave(core.CFrame * CFrame.Angles(math.pi / 2, 0, 0), color, 70, 0.7)
	local size = Vector3.one * 30
	core.Size = size * 1.5
	TweenService:Create(core, TweenInfo.new(0.7, Enum.EasingStyle.Elastic), { Size = size }):Play()
end

-- L'oggetto vola dal giocatore allo squarcio. `follow` riceve posizione, direzione e avanzamento.
function Effects.fly(throw: Net.Throw, follow: ((Vector3, Vector3, number) -> ())?)
	local thrower = Players:GetPlayerByUserId(throw.userId)
	local character = thrower and thrower.Character
	local to = core.Position
	local from = if character
		then character:GetPivot().Position + Vector3.new(0, 4, 0)
		else to + Vector3.new(0, -60, 100)
	local peak = (from + to) / 2 + Vector3.new(0, 42, 0)
	local model = Effects.object(throw.object, throw.era, 3)
	model:PivotTo(CFrame.new(from))
	model.Parent = workspace
	Effects.stars(from, Color3.new(1, 1, 1), 2)
	animate(Config.show.flight, function(progress)
		local at = progress ^ 1.25
		local first, second = from:Lerp(peak, at), peak:Lerp(to, at)
		local position = first:Lerp(second, at)
		model:PivotTo(CFrame.new(position) * CFrame.Angles(progress * 16, progress * 11, 0))
		if follow then
			follow(position, (second - first).Unit, progress)
		end
	end)
	model:Destroy()
	Effects.swallow(Color3.fromHex(Config.eras[throw.era].color))
end

-- "+$" che sale da un reperto. Dieci scritte riusate a turno.
local popups: { { point: Attachment, gui: BillboardGui, label: TextLabel } } = {}
local nextPopup = 0
for index = 1, 10 do
	local point = Instance.new("Attachment")
	point.Parent = workspace.Terrain
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(9, 2.6)
	gui.LightInfluence = 0
	gui.MaxDistance = 110
	gui.Enabled = false
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.fromHex("7CFF6B")
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2.5
	stroke.Color = Color3.fromHex("12340F")
	stroke.Parent = label
	gui.Parent = point
	popups[index] = { point = point, gui = gui, label = label }
end

local function popup(position: Vector3, text: string)
	nextPopup = nextPopup % #popups + 1
	local item = popups[nextPopup]
	item.point.Position = position
	item.label.Text = text
	item.gui.StudsOffsetWorldSpace = Vector3.zero
	item.gui.Enabled = true
	local rise = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tween = TweenService:Create(item.gui, rise, { StudsOffsetWorldSpace = Vector3.new(0, 6, 0) })
	tween.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed then
			item.gui.Enabled = false
		end
	end)
	tween:Play()
end

type Hopper = { model: Model, home: CFrame, height: number, phase: number, mine: boolean, resting: boolean }
local hoppers: { [Instance]: Hopper } = {}
local lastSlam = 0

-- Un reperto cade dal cielo sul suo piedistallo.
local function slam(model: Model, mine: boolean)
	-- Il modello può arrivare prima dei suoi pezzi: spostarlo ora li lascerebbe indietro.
	local deadline = os.clock() + 5
	while #model:GetChildren() < ((model:GetAttribute("Pieces") or 1) :: number) and os.clock() < deadline do
		task.wait()
	end
	local home = model.WorldPivot
	model:SetAttribute("Home", home)
	local height = model:GetExtentsSize().Y
	animate(0.32, function(progress)
		if model.Parent then
			model:PivotTo(
				home * CFrame.new(0, 90 * (1 - progress ^ 2), 0) * CFrame.Angles(0, progress * math.pi * 2, 0)
			)
		end
	end)
	if not model.Parent then
		return
	end
	local color = Color3.fromHex("FFE58A")
	Effects.shockwave(home, color, 14, 0.5)
	burst(
		home.Position,
		{ texture = SMOKE, count = 14, colors = { "FFF3D6" }, size = 3, speed = 26, life = 0.8, spread = 80 }
	)
	Effects.stars(home.Position + Vector3.new(0, 3, 0), color, 2)
	if mine and os.clock() - lastSlam > 0.15 then -- all'ingresso ne cadono tanti insieme
		lastSlam = os.clock()
		Sound.play("slam")
		Effects.shake = 1.2
	end
	animate(0.35, function(progress) -- rimbalzo
		if model.Parent then
			model:PivotTo(home * CFrame.new(0, math.sin(progress * math.pi) * 2.5 * (1 - progress), 0))
		end
	end)
	hoppers[model] =
		{ model = model, home = home, height = height, phase = math.random() * HOP_EVERY, mine = mine, resting = true }
end

local function watchPlot(plot: Instance)
	local folder = plot:WaitForChild("Artifacts")
	local outline: Highlight?
	local function isMine(): boolean
		return plot:GetAttribute("Owner") == player.UserId
	end
	local function added(artifact: Instance)
		if isMine() and not outline then -- contorno da cartone animato, solo sul proprio museo: costa
			local new = Instance.new("Highlight")
			new.FillTransparency = 1
			new.OutlineColor = Color3.fromHex("1B1433")
			new.DepthMode = Enum.HighlightDepthMode.Occluded
			new.Adornee = folder
			new.Parent = folder.Parent
			outline = new
		end
		task.spawn(slam, artifact :: Model, isMine())
	end
	folder.ChildAdded:Connect(added)
	folder.ChildRemoved:Connect(function(artifact)
		hoppers[artifact] = nil
	end)
	for _, artifact in folder:GetChildren() do
		added(artifact)
	end
end
for index = 1, Config.maxPlayers do
	task.spawn(watchPlot, map:WaitForChild(`Plot{index}`))
end

local function hop(now: number)
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	for _, hopper in hoppers do
		local time = (now + hopper.phase) % HOP_EVERY
		if time < HOP_SECONDS and (hopper.home.Position - eye).Magnitude < HOP_DISTANCE then
			local progress = time / HOP_SECONDS
			local up = CFrame.new(0, math.sin(progress * math.pi) * 2.4, 0)
			hopper.model:PivotTo(hopper.home * up * CFrame.Angles(0, progress * math.pi * 2, 0))
			if hopper.resting and hopper.mine then
				local income = (hopper.model:GetAttribute("Income") or 0) :: number
				local text = `+${EconomyMath.formatNumber(income * Effects.multiplier * HOP_EVERY)}`
				popup(hopper.home.Position + Vector3.new(0, hopper.height + 1, 0), text)
			end
			hopper.resting = false
		elseif not hopper.resting then
			hopper.resting = true
			hopper.model:PivotTo(hopper.home)
		end
	end
end

function Effects.plotOf(userId: number): Instance?
	for _, plot in map:GetChildren() do
		if plot:GetAttribute("Owner") == userId then
			return plot
		end
	end
	return nil
end

-- Festa attorno al proprio personaggio, dopo un acquisto.
function Effects.celebrate(color: Color3)
	local character = player.Character
	if character then
		local position = character:GetPivot().Position
		Effects.confetti(position + Vector3.new(0, 3, 0), 0.5)
		Effects.shockwave(CFrame.new(position - Vector3.new(0, 2.6, 0)), color, 12, 0.6)
	end
end

-- Durante un evento cielo, squarcio e aria prendono il suo colore, e gli anelli accelerano.
local atmosphere = Lighting:WaitForChild("Atmosphere") :: Atmosphere
local tint = Instance.new("ColorCorrectionEffect")
tint.Parent = Lighting
local weather = Instance.new("Part")
weather.Name = "Weather"
weather.Size = Vector3.new(130, 1, 130)
weather.Transparency = 1
weather.Anchored = true
weather.CanCollide, weather.CanTouch, weather.CanQuery = false, false, false
weather.Parent = workspace
local rain = Instance.new("ParticleEmitter")
rain.Enabled = false
rain.Texture = STAR
rain.LightEmission = 1
rain.LightInfluence = 0
rain.Size = NumberSequence.new(2.4, 0.6)
rain.EmissionDirection = Enum.NormalId.Bottom
rain.Speed = NumberRange.new(18, 30)
rain.Lifetime = NumberRange.new(2.5)
rain.Rate = 45
rain.Parent = weather
local calmCore, calmSky = core.Color, atmosphere.Color
local ringSpeed = 1
function Effects.setEvent(event: Config.Event?)
	local info = TweenInfo.new(2)
	local color = if event then Color3.fromHex(event.color) else calmCore
	TweenService:Create(core, info, { Color = color }):Play()
	TweenService:Create(atmosphere, info, { Color = if event then color else calmSky }):Play()
	local wash = if event then Color3.new(1, 1, 1):Lerp(color, 0.22) else Color3.new(1, 1, 1)
	TweenService:Create(tint, info, { TintColor = wash }):Play()
	ringSpeed = if event then 4 else 1
	rain.Color = ColorSequence.new(color)
	rain.Enabled = event ~= nil
	if event then
		Sound.play("event")
		Effects.shockwave(core.CFrame, color, 220, 1.6)
	end
end

local SPIN = { 0.5, -0.7, 1.1 }
RunService.RenderStepped:Connect(function(delta)
	for index, ring in rings do
		ring:PivotTo(ring:GetPivot() * CFrame.Angles(0, delta * ringSpeed * SPIN[index], 0))
	end
	for index, hand in hands do -- all'indietro, naturalmente
		hand:PivotTo(hand:GetPivot() * CFrame.Angles(0, delta * ringSpeed * (if index == 1 then 0.6 else 0.1), 0))
	end
	hop(os.clock())
	if rain.Enabled and player.Character then
		weather.CFrame = CFrame.new(player.Character:GetPivot().Position + Vector3.new(0, 55, 0))
	end
end)

return Effects
