--!strict
-- Tutto ciò che si vede e si sente nel mondo: volo, squarcio, reperti che sorgono.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local build = require(ReplicatedStorage.Shared.ModelBuilder)

local FLIGHT = 0.7
local RISE = 0.6

local Effects = { FLIGHT = FLIGHT }

local map = workspace:WaitForChild("Map")
local rift = map:WaitForChild("Rift") :: Model
local core = rift:WaitForChild("Core") :: BasePart
local rings = { rift:WaitForChild("Ring1") :: Model, rift:WaitForChild("Ring2") :: Model }
local tint: ColorCorrectionEffect = Instance.new("ColorCorrectionEffect")
tint.Parent = Lighting

-- Suoni inclusi in Roblox, così non serve caricare nulla.
local function play(file: string, speed: number, volume: number)
	local sound = Instance.new("Sound")
	sound.SoundId = `rbxasset://sounds/{file}`
	sound.PlaybackSpeed = speed
	sound.Volume = volume
	SoundService:PlayLocalSound(sound)
	task.delay(3, sound.Destroy, sound)
end

local function animate(seconds: number, step: (number) -> ())
	local start = os.clock()
	while true do
		local progress = math.min((os.clock() - start) / seconds, 1)
		step(progress)
		if progress == 1 then
			return
		end
		RunService.Heartbeat:Wait()
	end
end

-- Durante un evento lo squarcio e il cielo prendono il suo colore e gli anelli accelerano.
local atmosphere = Lighting:WaitForChild("Atmosphere") :: Atmosphere
local calmCore, calmSky = core.Color, atmosphere.Color
local ringSpeed = 1
function Effects.setEvent(event: Config.Event?)
	local info = TweenInfo.new(2)
	local color = if event then Color3.fromHex(event.color) else calmCore
	TweenService:Create(core, info, { Color = color }):Play()
	TweenService:Create(atmosphere, info, { Color = if event then color else calmSky }):Play()
	ringSpeed = if event then 4 else 1
	if event then
		play("electronicpingshort.wav", 0.4, 0.7)
	end
end

-- Il braccio del proprio personaggio, subito al tocco: copre l'attesa della risposta del server.
function Effects.swing()
	play("swordslash.wav", 0.8, 0.6)
	local character = Players.LocalPlayer.Character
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

-- L'oggetto vola dal giocatore allo squarcio. Lo vedono tutti.
function Effects.fly(throw: Net.Throw)
	local thrower = Players:GetPlayerByUserId(throw.userId)
	local character = thrower and thrower.Character
	if not character then
		return
	end
	local from = character:GetPivot().Position + Vector3.new(0, 3, 0)
	local to = core.Position
	local peak = (from + to) / 2 + Vector3.new(0, 45, 0)
	local model = build(Artifacts.objects[throw.object], CFrame.new(from), 2)
	local body = model:FindFirstChildWhichIsA("BasePart") :: BasePart
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, bottom.Position = Vector3.new(0, 1, 0), Vector3.new(0, -1, 0)
	top.Parent, bottom.Parent = body, body
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = top, bottom
	trail.Color = ColorSequence.new(Color3.fromHex(Config.eras[throw.era].color))
	trail.Transparency = NumberSequence.new(0.1, 1)
	trail.LightEmission = 0.8
	trail.Lifetime = 0.5
	trail.FaceCamera = true
	trail.Parent = body
	model.Parent = workspace
	animate(FLIGHT, function(progress)
		local position = from:Lerp(peak, progress):Lerp(peak:Lerp(to, progress), progress)
		model:PivotTo(CFrame.new(position) * CFrame.Angles(progress * 14, progress * 9, 0))
	end)
	model:Destroy()
	local emitter = core:FindFirstChildOfClass("ParticleEmitter")
	if emitter then
		emitter:Emit(60)
	end
	core.Size = Vector3.one * 30
	TweenService:Create(core, TweenInfo.new(0.5, Enum.EasingStyle.Elastic), { Size = Vector3.one * 22 }):Play()
end

-- Lo schermo prende il colore dell'epoca mentre gli anni scorrono.
function Effects.travel(era: number, seconds: number)
	play("electronicpingshort.wav", 0.5, 0.5)
	tint.TintColor = Color3.fromHex(Config.eras[era].color)
	tint.Brightness = 0.15
	TweenService:Create(tint, TweenInfo.new(seconds + 0.5), { TintColor = Color3.new(1, 1, 1), Brightness = 0 }):Play()
end

-- Più è grande il reperto, più è lunga la scala di note.
function Effects.fanfare(throw: Net.Throw)
	for note = 1, throw.size + (if throw.isNew then 3 else 1) do
		play("electronicpingshort.wav", 0.8 + note * 0.2, 0.6)
		task.wait(0.09)
	end
end

local function plotOf(userId: number): Instance?
	for _, plot in map:GetChildren() do
		if plot:GetAttribute("Owner") == userId then
			return plot
		end
	end
	return nil
end

-- Per una scoperta la camera va a guardare il reperto che sorge, poi torna.
function Effects.lookAtFind(throw: Net.Throw, seconds: number)
	local plot = plotOf(throw.userId)
	local folder = plot and plot:FindFirstChild("Artifacts")
	local artifact = folder and folder:WaitForChild(Rules.key(throw.object, Config.eras[throw.era].id), 1)
	local camera = workspace.CurrentCamera
	if not artifact or not camera then
		return
	end
	local pivot = (artifact:GetAttribute("Home") or (artifact :: Model):GetPivot()) :: CFrame
	local goal = CFrame.lookAt((pivot * CFrame.new(7, 13, 24)).Position, pivot.Position + Vector3.new(0, 4, 0))
	camera.CameraType = Enum.CameraType.Scriptable
	TweenService:Create(camera, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { CFrame = goal }):Play()
	task.wait(seconds)
	camera.CameraType = Enum.CameraType.Custom
end

local function rise(model: Model)
	local home = model:GetPivot()
	model:SetAttribute("Home", home)
	local height = model:GetExtentsSize().Y
	local dust = Instance.new("Attachment")
	dust.WorldPosition = home.Position
	dust.Parent = workspace.Terrain
	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Color = ColorSequence.new(Color3.fromHex("E8D5B0"))
	emitter.Size = NumberSequence.new(3, 6)
	emitter.Transparency = NumberSequence.new(0.3, 1)
	emitter.Speed = NumberRange.new(10, 18)
	emitter.SpreadAngle = Vector2.new(70, 70)
	emitter.Lifetime = NumberRange.new(0.5, 0.9)
	emitter.Parent = dust
	emitter:Emit(20)
	animate(RISE, function(progress)
		local eased = TweenService:GetValue(progress, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		model:PivotTo(home * CFrame.new(0, (eased - 1) * height, 0))
	end)
	task.delay(1, dust.Destroy, dust)
end

local function watchPlot(plot: Instance)
	local folder = plot:WaitForChild("Artifacts")
	local function added(artifact: Instance)
		task.spawn(rise, artifact :: Model)
		local owner = plot:GetAttribute("Owner")
		if owner == Players.LocalPlayer.UserId then
			play("collide.wav", 0.5, 0.4)
		end
	end
	folder.ChildAdded:Connect(added)
end
for index = 1, Config.maxPlayers do
	task.spawn(watchPlot, map:WaitForChild(`Plot{index}`))
end

RunService.RenderStepped:Connect(function(delta)
	for index, ring in rings do
		ring:PivotTo(ring:GetPivot() * CFrame.Angles(0, delta * ringSpeed * (if index == 1 then 0.8 else -0.6), 0))
	end
end)

return Effects
