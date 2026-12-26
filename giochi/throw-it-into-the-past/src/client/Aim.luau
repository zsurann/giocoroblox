--!strict
-- La mira: solo dopo THROW. Il personaggio va sulla sua pedana con l'oggetto sopra la testa,
-- la camera gli si mette alle spalle e resta in scena soltanto il lancio.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Cinematic = require(script.Parent.Cinematic)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Effects = require(script.Parent.Effects)
local Flair = require(script.Parent.Flair)
local Lens = require(script.Parent.Lens)
local Overlay = require(script.Parent.Overlay)
local Sound = require(script.Parent.Sound)
local build = require(game:GetService("ReplicatedStorage").Shared.ModelBuilder).build
local glow = require(game:GetService("ReplicatedStorage").Shared.Glow)

local WHITE, GOLD = Color3.new(1, 1, 1), Color3.fromHex("FFC629")
local DOTS = 14
local FOV = 62

local Aim = {
	OPEN = 0.32, -- quando la sacca si apre
	PULL = 0.62, -- quando l'oggetto è tra le mani e si può lanciare
}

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
local others: { Model } = {} -- quelli che partono insieme a lui
local sack: Model? -- la Sacca del Tempo da cui esce
local connections: { RBXScriptConnection } = {}
local hands = Vector3.zero -- dove sta l'oggetto, sopra la testa
local aimedAt = Vector3.zero -- il Portale scelto
local chargedAt: number? -- quando è iniziato il caricamento
local struckPerfect = false
local tint = WHITE -- il colore della forza sotto il cursore
local shownPerfect = false

-- Muove braccia e busto sopra l'animazione del personaggio. `angles` dà braccia e schiena, in gradi, o nil per finire.
local posing: RBXScriptConnection?
local joints: { [string]: any } = {}
local function relax()
	if posing then
		posing:Disconnect()
		posing = nil
	end
	for _, joint in joints do
		joint.Transform = CFrame.identity
	end
	table.clear(joints)
end
local function pose(character: Model, angles: () -> (number?, number?))
	relax()
	for _, name in { "RightShoulder", "LeftShoulder", "Waist" } do
		joints[name] = character:FindFirstChild(name, true)
	end
	posing = RunService.PreSimulation:Connect(function()
		local arms, spine = angles()
		if not arms then
			relax()
			return
		end
		for name, joint in joints do
			joint.Transform = CFrame.Angles(math.rad(if name == "Waist" then spine or 0 else arms), 0, 0)
		end
	end)
end

-- Il posto di chi lancia: in piedi sulla propria pedana, rivolto verso `target`.
function Aim.stand(character: Model, body: BasePart, target: Vector3): CFrame
	local position = body.Position
	local plot = Effects.plotOf(player.UserId)
	local pad = plot and plot:FindFirstChild("LaunchDisc") :: BasePart?
	if pad then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local height = body.Size.Y / 2 + (if humanoid then humanoid.HipHeight else 2)
		position = pad.Position + Vector3.new(0, 0.5 + height, 0)
	end
	return CFrame.lookAt(position, Vector3.new(target.X, position.Y, target.Z))
end

Aim.pose = pose

-- Una statua di chi gioca, senza script, nella posa che ha adesso: vola nei viaggi, e nel Paradosso è l'altro sé.
function Aim.double(character: Model): Model?
	character.Archivable = true
	local copy = character:Clone() :: Model?
	if copy then
		for _, item in copy:GetDescendants() do
			if item:IsA("BasePart") then
				item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery = true, false, false, false
			elseif item:IsA("LuaSourceContainer") then
				item:Destroy()
			elseif item:IsA("Humanoid") then
				item.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				item.EvaluateStateMachine = false
			end
		end
	end
	return copy
end

-- La sacca gonfia si accuccia, scatta e si apre: l'oggetto salta fuori, fa una capriola e si ferma sopra la testa.
-- Se si lancia più di un oggetto, gli altri di `more` saltano fuori subito dopo e gli girano attorno.
function Aim.enter(objectId: string, form: number, rare: boolean, future: boolean, more: { string })
	local camera = workspace.CurrentCamera
	local character = player.Character
	local body = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not camera or not character or not body then
		return -- senza personaggio si mira lo stesso, con la camera dov'è
	end
	local target = Effects.target(if future then #Config.eras else 1).Position
	aimedAt = target
	local facing = Aim.stand(character, body, target)
	local position = facing.Position
	body.Anchored = true
	body.CFrame = facing
	root = body
	back = CFrame.lookAt((facing * CFrame.new(0, 5, 14)).Position, position + Vector3.new(0, 1.5, 0))
	chargedAt, tint, shownPerfect = nil, WHITE, false
	GuiService.TouchControlsEnabled = false

	local object = Effects.object(objectId, 1, 0.95)
	object.Parent = workspace
	held = object
	object:ScaleTo(0.02)
	for index, id in more do
		others[index] = Effects.object(id, 1, 0.62)
		others[index]:ScaleTo(0.02)
	end
	local popped = 0
	local bag = build(`bag_{form}`, CFrame.identity, 1)
	bag.Parent = workspace
	sack = bag
	local bagColor = Color3.fromHex(Config.bag.forms[form].color)
	local opened = false
	for _, dot in dots do
		dot.Parent = workspace
	end
	Sound.play("swing")
	Overlay.bars(true)
	Overlay.focus(true)

	-- Polvere di luce risucchiata dall'oggetto mentre si carica
	local well = Instance.new("Part")
	well.Shape = Enum.PartType.Ball
	well.Size = Vector3.one * 11
	well.Transparency = 1
	well.Anchored = true
	well.CanCollide, well.CanTouch, well.CanQuery, well.CastShadow = false, false, false, false
	well.Parent = object
	local gather = Effects.dust(well, Color3.new(1, 1, 1), 95)
	gather.Shape = Enum.ParticleEmitterShape.Sphere
	gather.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	gather.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	gather.Speed = NumberRange.new(16)
	gather.Lifetime = NumberRange.new(0.3)
	gather.Drag = 0
	gather.Enabled = false

	local first = camera.CFrame
	if first.Position.Y < -4 then -- si parte da un piano sotto terra: niente volo attraverso la roccia
		first = CFrame.lookAt((facing * CFrame.new(0, 5, 14)).Position, position)
	end
	local ahead = facing.LookVector
	local shot =
		CFrame.lookAt((facing * CFrame.new(8, 0, 20)).Position, target - Vector3.new(0, if future then 78 else 40, 0))
	hands = position + Vector3.new(0, 5.6, 0)
	local close = CFrame.lookAt((facing * CFrame.new(6, 0, 18)).Position, hands + ahead - Vector3.new(0, 2.5, 0))
	local start = os.clock()
	table.insert(
		connections,
		RunService.RenderStepped:Connect(function()
			local now = os.clock()
			local time = now - start
			local charge = if chargedAt then math.min((now - chargedAt) / Config.show.windup, 1) else 0
			local pull = Cinematic.smooth(charge)
			gather.Enabled = charge > 0
			-- camera: arriva alle spalle, respira, e quando si carica stringe sull'oggetto
			local sway = CFrame.Angles(math.sin(time * 1.3) * 0.004, math.sin(time * 0.9) * 0.006, 0)
			local arrived = Cinematic.smooth(time / 0.45)
			Effects.shake = math.max(Effects.shake, charge * 0.45)
			Cinematic.shoot(
				first:Lerp(shot * sway, arrived):Lerp(close, pull),
				70 + (FOV - 70) * arrived - 14 * pull,
				if chargedAt then hands else nil -- mirando si vede tutto nitido; caricando il fuoco va sull'oggetto
			)
			-- oggetto: galleggia; caricandosi arretra, trema e gira sempre più forte
			local out = math.clamp((time - Aim.OPEN) / (Aim.PULL - Aim.OPEN), 0, 1)
			if bag.Parent then
				local crouch = math.sin(math.clamp((time - 0.14) / (Aim.OPEN - 0.14), 0, 1) * math.pi)
				local fall = math.clamp((time - Aim.OPEN - 0.08) / 0.34, 0, 1) -- vuota, scivola via alle sue spalle
				local swell = math.min(time / 0.14, 1) * (1 - 0.22 * crouch) + 0.25 * math.sin(out * math.pi)
				bag:ScaleTo(math.max(swell * (1 - fall ^ 2), 0.02))
				bag:PivotTo(
					facing.Rotation * CFrame.Angles(0.9 * fall, 0, math.sin(time * 38) * 0.12 * crouch)
						+ hands
						- Vector3.new(0, 2.4 + 0.5 * crouch + 7 * fall ^ 2, 0)
						- ahead * 3 * fall
				)
				if fall == 1 then
					bag:Destroy()
				end
			end
			if time >= Aim.OPEN and not opened then
				opened = true
				Effects.stars(hands + Vector3.new(0, 2.5, 0), if rare then GOLD else bagColor, if rare then 3 else 1.4)
				Effects.shockwave(CFrame.new(hands + Vector3.new(0, 2, 0)), bagColor, if rare then 13 else 7, 0.4)
				Sound.play(if rare then "jackpot" else "sparkle", if rare then 1.3 else 1.1)
				Sound.buzz("tap")
				if rare then
					Flair.helix(function()
						return position - Vector3.new(0, 2.4, 0)
					end, GOLD, 1, 0.8)
				end
			end
			if object:GetScale() < 1 then
				object:ScaleTo(math.max(math.min(out * 1.6, 1), 0.02))
			end
			local float = Vector3.new(0, 3 * math.sin(out * math.pi), 0)
			float += Vector3.new(0, math.sin(time * 4) * 0.3 * (1 - pull) - pull * 0.8, 0) - ahead * pull * 2.4
			local tremble = Vector3.new(math.noise(now * 30, 0), math.noise(0, now * 30), 0) * charge * 0.7
			object:PivotTo(
				CFrame.new(hands + float + tremble)
					* CFrame.Angles(pull * 0.5 + (1 - Cinematic.smooth(out)) * 5, time * 2 + charge ^ 2 * 16, 0)
			)
			for index, other in others do
				local after = math.clamp((time - Aim.OPEN - 0.12 * index) / 0.32, 0, 1)
				if after > 0 and index > popped then
					popped = index
					other.Parent = workspace
					Effects.stars(hands + Vector3.new(0, 2, 0), bagColor, 0.8)
					Sound.play("sparkle", 1.2 + index * 0.15, 0.7)
				end
				if after > 0 then
					local turn = index / #others * math.pi * 2 + time * 1.5 + charge ^ 2 * 9
					local reach = (3.9 - 1.6 * pull) * Cinematic.smooth(after)
					local rise = math.sin(after * math.pi) * 2.4 + math.sin(time * 3 + index * 2) * 0.35
					if other:GetScale() < 1 then
						other:ScaleTo(math.clamp(after * 1.5, 0.02, 1))
					end
					other:PivotTo(
						facing.Rotation * CFrame.Angles(0, time * 2.5 + index, 0)
							+ hands
							+ facing.RightVector * math.cos(turn) * reach
							+ Vector3.new(0, math.sin(turn) * reach * 0.75 + rise, 0)
							- ahead * pull * 2.4
							+ tremble
					)
				end
			end
			for index, dot in dots do
				-- fitte vicino: la prospettiva le schiaccia lontano. Caricando, rientrano tutte nell'oggetto.
				local at = (((index + time * 2.5) / DOTS) % 1) ^ 2.5 * (1 - pull)
				dot.Position = Effects.path(hands, target, 0.02 + at * 0.98)
				dot.Size = Vector3.one * (0.5 + at * 4) * (if shownPerfect then 1.5 else 1) * math.max(out, 0.01)
			end
		end)
	)
	pose(character, function(): (number, number)
		local charge = if chargedAt then math.min((os.clock() - chargedAt) / Config.show.windup, 1) else 0
		return 170 + 28 * charge, 16 * charge
	end)
end

-- La forza sotto il cursore colora la traiettoria. Dove si arriva non lo dice nulla.
function Aim.show(color: Color3, perfect: boolean)
	if color ~= tint then
		tint = color
		for _, dot in dots do
			dot.Color = glow(color)
		end
	end
	shownPerfect = perfect
end

-- Subito al tocco: tutto si raccoglie nell'oggetto. Copre anche l'attesa della risposta del server.
function Aim.charge(perfect: boolean)
	chargedAt, struckPerfect = os.clock(), perfect
	Sound.play("click", if perfect then 1.9 else 1.2)
	Sound.play("riser", 2.6 / Config.show.windup / 2, 0.7)
	Sound.buzz("tap")
	local color = tint
	Lens.look("dusk", color, 0.25) -- il mondo si spegne attorno a lui
	Overlay.bars(true, true)
	if root then
		Flair.gather(root.Position - Vector3.new(0, 2.4, 0), hands, color, Config.show.windup)
	end
	if perfect then
		Sound.play("sparkle", 1.2)
	end
	Overlay.flash(if perfect then Color3.fromHex("FFE58A") else Color3.new(1, 1, 1), 0.18, 0.45)
end

function Aim.charged()
	if chargedAt then
		task.wait(math.max(0, chargedAt + Config.show.windup - os.clock()))
	end
end

-- Spariscono mira e traiettoria. Se l'oggetto è `thrown`, il braccio scatta e l'aria esplode.
-- Restituisce dove riportare la camera alla fine.
function Aim.release(thrown: boolean): CFrame?
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	relax()
	if held then
		held:Destroy()
		held = nil
	end
	for _, other in others do
		other:Destroy()
	end
	table.clear(others)
	if sack then
		sack:Destroy()
		sack = nil
	end
	for _, dot in dots do
		dot.Parent = nil
	end
	Overlay.focus(false)
	local character = player.Character
	if not thrown then
		Effects.tintRift(nil)
	elseif root and character then
		local snapAt = os.clock()
		pose(character, function(): (number?, number?)
			local time = os.clock() - snapAt
			if time > 0.6 then
				return nil, nil
			end
			local snap = math.min(time / 0.11, 1)
			local rest = Cinematic.smooth((time - 0.3) / 0.3)
			return (198 - 168 * snap) * (1 - rest), (16 - 40 * snap) * (1 - rest)
		end)
		local color = if struckPerfect then GOLD else WHITE
		local aimed = CFrame.lookAt(hands, aimedAt)
		local flat = aimed * CFrame.Angles(math.pi / 2, 0, 0)
		Effects.shockwave(flat, color, 6, 0.35)
		Effects.shockwave(flat * CFrame.new(0, -3, 0), tint, 10, 0.55)
		Effects.shockwave(CFrame.new(root.Position - Vector3.new(0, 2.6, 0)), Color3.new(1, 1, 1), 11, 0.5)
		Effects.puff(root.Position - Vector3.new(0, 2.4, 0))
		Effects.stars(hands, color, if struckPerfect then 3 else 2)
		Effects.shake = if struckPerfect then 1.6 else 1.1
		Sound.play("swing", 0.9)
		Sound.play("boom", 1.7, 0.6)
		Sound.buzz("hit")
	end
	return back
end

-- Fine: il personaggio torna libero. Se si è rinunciato al lancio, la camera scivola indietro.
function Aim.leave(cancelled: boolean)
	local camera = workspace.CurrentCamera
	local home = Aim.release(false)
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
