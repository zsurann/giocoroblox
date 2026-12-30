--!strict
-- La mira: solo dopo THROW. Il personaggio va sulla sua pedana e fa girare la rete sopra la testa,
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
local Rules = require(game:GetService("ReplicatedStorage").Shared.Rules)
local Web = require(script.Parent.Web)
local glow = require(game:GetService("ReplicatedStorage").Shared.Glow)

local WHITE, GOLD = Color3.new(1, 1, 1), Color3.fromHex("FFC629")
local DOTS = 14
local FOV = 62

local Aim = {
	PULL = 0.62, -- quando la rete è aperta e si può lanciare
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
local net: Web.Net?
local flying: RBXScriptConnection?
local stopArm: (() -> ())?
local hands = Vector3.zero -- dove gira la rete, sopra la testa
local aimedAt = Vector3.zero -- il Portale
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

-- Si srotola la rete e la si fa girare sopra la testa, come un cowboy: più è alta la potenza sotto il cursore, più corre.
-- `level`: il livello della Rete del Tempo.
function Aim.enter(level: number)
	local camera = workspace.CurrentCamera
	local character = player.Character
	local body = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not camera or not character or not body then
		return -- senza personaggio si mira lo stesso, con la camera dov'è
	end
	local target = Effects.core.Position
	aimedAt = target
	local facing = Aim.stand(character, body, target)
	local position = facing.Position
	body.Anchored = true
	body.CFrame = facing
	root = body
	back = CFrame.lookAt((facing * CFrame.new(0, 5, 14)).Position, position + Vector3.new(0, 1.5, 0))
	chargedAt, tint, shownPerfect = nil, WHITE, false
	GuiService.TouchControlsEnabled = false

	local rope = Web.new(workspace, level)
	net = rope
	local hand = Web.hand(character)
	rope:cast(hand, hand + Vector3.new(0, 6, 0), 0) -- parte arrotolata: girando si apre da sola
	rope:step(0)
	for _, dot in dots do
		dot.Parent = workspace
	end
	Sound.play("swing")
	Overlay.bars(true)
	Overlay.focus(true)
	Lens.look("aim", nil, 0.5)

	local first = camera.CFrame
	if first.Position.Y < -4 then -- si parte da un piano sotto terra: niente volo attraverso la roccia
		first = CFrame.lookAt((facing * CFrame.new(0, 5, 14)).Position, position)
	end
	local ahead = facing.LookVector
	local shot = CFrame.lookAt((facing * CFrame.new(8, 0, 20)).Position, target - Vector3.new(0, 40, 0))
	hands = position + Vector3.new(0, 5.6, 0)
	local close = CFrame.lookAt((facing * CFrame.new(6, 0, 18)).Position, hands + ahead - Vector3.new(0, 2.5, 0))
	local start = os.clock()
	local function power(): number
		return if chargedAt then 1 else Rules.cursor(workspace:GetServerTimeNow())
	end
	local swung = 0 -- quando la corda ha fischiato l'ultima volta
	stopArm = Web.act(character, "twirl", power)
	flying = RunService.RenderStepped:Connect(function(delta)
		local now = os.clock()
		local time = now - start
		local charge = if chargedAt then math.min((now - chargedAt) / Config.show.windup, 1) else 0
		local pull = Cinematic.smooth(charge)
		-- camera: arriva alle spalle, respira, e quando si carica stringe sulla rete
		local sway = CFrame.Angles(math.sin(time * 1.3) * 0.004, math.sin(time * 0.9) * 0.006, 0)
		local arrived = Cinematic.smooth(time / 0.45)
		Effects.shake = math.max(Effects.shake, charge * 0.45)
		Cinematic.shoot(
			first:Lerp(shot * sway, arrived):Lerp(close, pull),
			70 + (FOV - 70) * arrived - 14 * pull,
			if chargedAt then hands else nil -- mirando si vede tutto nitido; caricando il fuoco va sulla rete
		)
		local strength = power()
		rope:spin(Web.hand(character), time, strength)
		rope:perfect(if chargedAt then struckPerfect else shownPerfect)
		rope:step(delta)
		if time - swung > 0.9 - 0.45 * strength then
			swung = time
			Sound.play("swing", 1.1 + 0.6 * strength, 0.3)
		end
		local out = math.min(time / Aim.PULL, 1)
		for index, dot in dots do
			-- fitte vicino: la prospettiva le schiaccia lontano. Caricando, rientrano tutte nella rete.
			local at = (((index + time * 2.5) / DOTS) % 1) ^ 2.5 * (1 - pull)
			dot.Position = Web.path(hands, target, 0.02 + at * 0.98)
			dot.Size = Vector3.one * (0.5 + at * 4) * (if shownPerfect then 1.5 else 1) * math.max(out, 0.01)
		end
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

-- Subito al tocco: tutto si raccoglie nella rete. Copre anche l'attesa della risposta del server.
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
	if perfect then
		Overlay.flash(GOLD, 0.18, 0.45)
	end
end

function Aim.charged()
	if chargedAt then
		task.wait(math.max(0, chargedAt + Config.show.windup - os.clock()))
	end
end

-- Spariscono mira e traiettoria. Se la rete è `thrown`, il braccio scatta e l'aria esplode.
-- Restituisce dove riportare la camera alla fine, e la rete lanciata: da qui è di chi la riceve.
function Aim.release(thrown: boolean): (CFrame?, Web.Net?)
	if flying then
		flying:Disconnect()
		flying = nil
	end
	if stopArm then
		stopArm()
		stopArm = nil
	end
	local thrownNet = net
	net = nil
	if not thrown and thrownNet then
		thrownNet:destroy()
		thrownNet = nil
	end
	for _, dot in dots do
		dot.Parent = nil
	end
	Overlay.focus(false)
	local character = player.Character
	if not thrown then
		Effects.tintRift(nil)
	elseif root and character then
		Web.act(character, "whip", function()
			return 1
		end, 0.65)
		local color = if struckPerfect then GOLD else WHITE
		local aimed = CFrame.lookAt(hands, aimedAt)
		local flat = aimed * CFrame.Angles(math.pi / 2, 0, 0)
		Effects.shockwave(flat, color, 6, 0.35)
		Effects.shockwave(flat * CFrame.new(0, -3, 0), tint, 10, 0.55)
		Effects.shockwave(CFrame.new(root.Position - Vector3.new(0, 2.6, 0)), Color3.new(1, 1, 1), 11, 0.5)
		Effects.puff(root.Position - Vector3.new(0, 2.4, 0))
		Effects.stars(hands, color, if struckPerfect then 3 else 2)
		Effects.shake = if struckPerfect then 1.6 else 1.1
		Sound.moment("throw", "swing", 0.9)
		Sound.play("boom", 1.7, 0.6)
		Sound.buzz("hit")
	end
	return back, thrownNet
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
