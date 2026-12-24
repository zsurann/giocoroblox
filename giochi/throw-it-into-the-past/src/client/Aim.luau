--!strict
-- La mira: solo dopo THROW. Il personaggio va sulla sua pedana con l'oggetto sopra la testa,
-- la camera gli si mette alle spalle e resta in scena soltanto il lancio.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Cinematic = require(script.Parent.Cinematic)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Effects = require(script.Parent.Effects)
local Overlay = require(script.Parent.Overlay)
local Sound = require(script.Parent.Sound)

local DOTS = 14
local FOV = 62

local Aim = {}

local player = Players.LocalPlayer
local dots: { Part } = {}
for index = 1, DOTS do -- la traiettoria: palline luminose che corrono verso lo squarcio
	local dot = Instance.new("Part")
	dot.Shape = Enum.PartType.Ball
	dot.Material = Enum.Material.Neon
	dot.Anchored = true
	dot.CanCollide, dot.CanTouch, dot.CanQuery, dot.CastShadow = false, false, false, false
	dots[index] = dot
end

local root: BasePart?
local back: CFrame? -- dove torna la camera alla fine
local held: Model?
local connections: { RBXScriptConnection } = {}
local shoulders: { any } = {}
local thrownAt: number?
local shownEra, shownPerfect = 0, false

function Aim.enter(objectId: string)
	local camera = workspace.CurrentCamera
	local character = player.Character
	local body = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not camera or not character or not body then
		return -- senza personaggio si mira lo stesso, con la camera dov'è
	end
	local target = Effects.core.Position
	local position = body.Position
	local plot = Effects.plotOf(player.UserId)
	local pad = plot and plot:FindFirstChild("LaunchDisc") :: BasePart?
	if pad then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local height = body.Size.Y / 2 + (if humanoid then humanoid.HipHeight else 2)
		position = pad.Position + Vector3.new(0, 0.5 + height, 0)
	end
	local facing = CFrame.lookAt(position, Vector3.new(target.X, position.Y, target.Z))
	body.Anchored = true
	body.CFrame = facing
	root = body
	back = CFrame.lookAt((facing * CFrame.new(0, 5, 14)).Position, position + Vector3.new(0, 1.5, 0))
	thrownAt, shownEra, shownPerfect = nil, 0, false
	GuiService.TouchControlsEnabled = false

	local object = Effects.object(objectId, 1, 2)
	object.Parent = workspace
	held = object
	for _, dot in dots do
		dot.Parent = workspace
	end
	Sound.play("swing")
	Overlay.bars(true)
	Overlay.focus(true)

	local first = camera.CFrame
	local eye = (facing * CFrame.new(8, 0, 20)).Position
	local shot = CFrame.lookAt(eye, target - Vector3.new(0, 40, 0))
	local hands = position + Vector3.new(0, 5.6, 0)
	local start = os.clock()
	table.insert(
		connections,
		RunService.RenderStepped:Connect(function()
			local time = os.clock() - start
			local sway = CFrame.Angles(math.sin(time * 1.3) * 0.004, math.sin(time * 0.9) * 0.006, 0)
			local arrived = Cinematic.smooth(time / 0.45)
			Cinematic.shoot(first:Lerp(shot * sway, arrived), 70 + (FOV - 70) * arrived)
			object:PivotTo(
				CFrame.new(hands + Vector3.new(0, math.sin(time * 4) * 0.3, 0)) * CFrame.Angles(0, time * 2, 0)
			)
			for index, dot in dots do
				local at = (((index + time * 2.5) / DOTS) % 1) ^ 2.5 -- fitte vicino: la prospettiva le schiaccia lontano
				dot.Position = Effects.path(hands, target, 0.02 + at * 0.98)
				dot.Size = Vector3.one * (0.5 + at * 4) * (if shownPerfect then 1.5 else 1)
			end
		end)
	)
	-- Le braccia tengono l'oggetto in alto; al lancio scattano in avanti.
	shoulders = { character:FindFirstChild("RightShoulder", true), character:FindFirstChild("LeftShoulder", true) }
	table.insert(
		connections,
		RunService.PreSimulation:Connect(function()
			local angle = if thrownAt then 170 - 150 * math.min((os.clock() - thrownAt) / 0.15, 1) else 170
			for _, shoulder in shoulders do
				shoulder.Transform = CFrame.Angles(math.rad(angle), 0, 0)
			end
		end)
	)
end

-- L'epoca sotto il cursore colora traiettoria e squarcio.
function Aim.show(era: number, perfect: boolean)
	if era ~= shownEra then
		shownEra = era
		local color = Color3.fromHex(Config.eras[era].color)
		for _, dot in dots do
			dot.Color = color
		end
		Effects.tintRift(color)
	end
	if perfect ~= shownPerfect then
		shownPerfect = perfect
		if perfect then
			Sound.play("click", 1.6)
		end
	end
end

-- Subito al tocco: copre l'attesa della risposta del server.
function Aim.throw()
	thrownAt = os.clock()
	Sound.play("swing")
end

-- L'oggetto è partito: spariscono mira e traiettoria. Restituisce dove riportare la camera alla fine.
function Aim.release(): CFrame?
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	for _, shoulder in shoulders do
		shoulder.Transform = CFrame.identity
	end
	table.clear(shoulders)
	if held then
		held:Destroy()
		held = nil
	end
	for _, dot in dots do
		dot.Parent = nil
	end
	Effects.tintRift(nil)
	Overlay.focus(false)
	return back
end

-- Fine: il personaggio torna libero. Se si è rinunciato al lancio, la camera scivola indietro.
function Aim.leave(cancelled: boolean)
	local camera = workspace.CurrentCamera
	local home = Aim.release()
	if cancelled and camera and home then
		Overlay.bars(false)
		local from = camera.CFrame
		Effects.animate(0.25, function(progress)
			Cinematic.shoot(from:Lerp(home, Cinematic.smooth(progress)), FOV + (70 - FOV) * progress)
		end)
		Cinematic.restore(home)
	end
	if root then
		root.Anchored = false
		root = nil
	end
	back = nil
	GuiService.TouchControlsEnabled = true
end

return Aim
