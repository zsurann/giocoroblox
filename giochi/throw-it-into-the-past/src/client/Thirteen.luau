--!strict
-- La Tredicesima Ora: tredici rintocchi, poi una lancetta d'oro grande come il mondo spazza i recinti con la sua tenda di luce.
-- Dove sta lo dice l'orologio del server (Rules.handTurns): ognuno la muove per conto suo e tutti la vedono nello stesso punto.
-- Quali creature cambiano lo decide il server; il recinto (Pen) le fa rinascere nella sabbia.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Effects = require(script.Parent.Effects)
local Flair = require(script.Parent.Flair)
local Overlay = require(script.Parent.Overlay)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local Config = require(ReplicatedStorage.Shared.Config)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Rules = require(ReplicatedStorage.Shared.Rules)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build
local glow = require(ReplicatedStorage.Shared.Glow)

local hour = Config.thirteen
local SIZE = 10 -- la lancetta è lunga 24: arriva oltre i recinti
local HUB, TILT = 27, math.rad(8) -- parte sotto il Portale e sale verso la punta, sopra i tetti
local NEAR, FAR = Hall.RADIUS + Hall.DEPTH / 2 - Hall.PEN.Z, Hall.RADIUS + Hall.DEPTH / 2 + Hall.PEN.Z -- la tenda copre il recinto
local GOLD, AMBER = Color3.fromHex("FFD23F"), Color3.fromHex("FFA62B")
local GROW = 1.4 -- secondi per aprirsi e per richiudersi

type Scene = { hand: Model, veil: Part, sand: ParticleEmitter, scale: number, turns: number }
local scene: Scene?
local stroke = 0 -- l'ultimo rintocco suonato

-- Il numero del rintocco, grande davanti al Portale.
local sign = Instance.new("BillboardGui")
sign.Name = "Stroke"
sign.Size = UDim2.fromScale(70, 46)
sign.LightInfluence = 0
sign.MaxDistance = 700
sign.StudsOffset = Vector3.new(0, 0, 30)
sign.Enabled = false
sign.Adornee = Effects.core
sign.Parent = workspace.Terrain
local number = Hall.label(sign, "", 0, 1)

local function home(): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and math.abs(camera.CFrame.Position.Y) < 1000
end

local function raise(): Scene
	local hand = build("time_hand", CFrame.new(0, -500, 0), SIZE)
	for _, part in hand:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, true
		end
	end
	hand.Name = "TimeHand"
	local veil = Instance.new("Part") -- la tenda di luce che scende dalla lancetta sul recinto
	veil.Name = "HandVeil"
	veil.Material = Enum.Material.Neon
	veil.Color, veil.Transparency = glow(AMBER), 0.84
	veil.Anchored = true
	veil.CanCollide, veil.CanTouch, veil.CanQuery, veil.CastShadow = false, false, false, false
	veil.Size = Vector3.new(0.5, 1, FAR - NEAR)
	local sand = Instance.new("ParticleEmitter") -- e la sabbia d'oro che ne cade
	sand.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sand.Color = ColorSequence.new(GOLD)
	sand.LightEmission, sand.LightInfluence = 0.3, 0
	sand.Size = NumberSequence.new(1.3, 0)
	sand.Lifetime = NumberRange.new(1.4, 2.4)
	sand.Speed = NumberRange.new(2, 5)
	sand.Acceleration = Vector3.new(0, -9, 0)
	sand.Rate = if Alive.light then 14 else 60
	sand.Parent = veil
	hand.Parent, veil.Parent = workspace, workspace
	Sound.play("riser", 0.8)
	Sound.play("rubble", 0.7)
	Effects.shockwave(CFrame.new(0, HUB, 0), GOLD, 200, 1.6)
	return { hand = hand, veil = veil, sand = sand, scale = 1, turns = 0 }
end

local function clear(now: Scene)
	scene = nil
	now.hand:Destroy()
	now.veil:Destroy()
end

-- Un rintocco: il numero cade davanti al Portale, l'aria trema; il tredicesimo, che non esiste, è d'oro e più forte.
local function strike(count: number)
	local last = count == hour.strokes
	Sound.play("bell", if last then 0.55 else 0.8 + count * 0.012, if last then 1 else 0.7)
	number.Text = tostring(count)
	number.TextColor3 = if last then GOLD else Color3.new(1, 1, 1)
	sign.Enabled = home()
	Effects.shockwave(
		Effects.front() * CFrame.Angles(math.pi / 2, 0, 0),
		if last then GOLD else AMBER,
		if last then 150 else 55,
		if last then 1.4 else 0.7
	)
	if not Ui.calm() then
		Ui.pop(number, if last then 1.8 else 1.35, if last then 0.5 else 0.25)
	end
	if last then
		Overlay.flash(AMBER, 0.6, 0.4)
		Sound.play("boom", 0.7)
		Sound.buzz("boom")
		Flair.sparks(Effects.core.Position, GOLD, 3)
	end
end

local function draw(now: Scene, turns: number, time: number, since: number)
	local left = hour.from + hour.turn * hour.turns - since
	local open = math.clamp((since - hour.from) / GROW, 0, 1)
	-- si apre con uno scatto oltre misura, si richiude in fretta
	local size = math.min(1 + 2.2 * (open - 1) ^ 3 + 1.2 * (open - 1) ^ 2, math.clamp(left / GROW, 0, 1))
	size = math.max(size, 0.03)
	if math.abs(size - now.scale) > 0.02 or size == 1 and now.scale ~= 1 then
		now.scale = size
		now.hand:ScaleTo(size)
	end
	-- scatta come una lancetta vera: un passo ogni mezzo secondo, con un piccolo rimbalzo
	local tick = 0.5 / hour.turn
	local at = turns
	if not Ui.calm() then
		local step = turns / tick
		local part = step % 1
		local jump = 1 - math.exp(-9 * part) * math.cos(part * 14)
		at = (math.floor(step) - 1 + jump) * tick
	end
	local spin = CFrame.Angles(0, at * math.pi * 2 + math.pi, 0) -- la punta è verso -Z, i musei verso +Z
	now.hand:PivotTo(CFrame.new(0, HUB, 0) * spin * CFrame.Angles(TILT, 0, math.sin(time * 0.8) * 0.05))
	local reach = (NEAR + FAR) / 2
	local top = HUB + math.sin(TILT) * reach
	now.veil.Size = Vector3.new(0.5, (top - Hall.GRASS) * size, FAR - NEAR)
	now.veil.CFrame = spin * CFrame.new(0, top - (top - Hall.GRASS) * size / 2, -reach)
	now.veil.Transparency = 1 - 0.16 * size
	now.sand.Enabled = size > 0.9
end

RunService.RenderStepped:Connect(function()
	local since = Rules.thirteenth(workspace:GetServerTimeNow())
	local now = scene
	if not since then
		stroke = 0
		sign.Enabled = false
		if now then
			clear(now)
		end
		return
	end
	local count = math.min(math.floor(since / hour.beat) + 1, hour.strokes)
	if count > stroke then
		local late = since > hour.from -- chi entra a metà non sente i rintocchi
		stroke = count
		if not late then
			strike(count)
		end
	end
	if since > hour.strokes * hour.beat + 0.8 then
		sign.Enabled = false
	end
	local turns = Rules.handTurns(since)
	if turns and not now then
		scene = raise()
		now = scene
	elseif not turns and now then
		clear(now)
		return
	end
	if now and turns and home() then
		draw(now, turns, os.clock(), since)
	end
end)

return {}
