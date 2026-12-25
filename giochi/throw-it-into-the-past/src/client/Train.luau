--!strict
-- Il Treno del Tempo: gira attorno alla mappa su una ferrovia sospesa, tra i musei e le scene d'epoca, uguale per tutti
-- perché segue l'orologio del server. Si sale dalla stazione o da FLOORS, e ci si siede accanto agli amici.
-- Ogni client disegna il suo e muove solo il proprio personaggio: il server non c'entra.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Cinematic = require(script.Parent.Cinematic)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Parent.Effects)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Overlay = require(script.Parent.Overlay)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

local TURN = 2 * math.pi
local RADIUS = 312 -- tra i cortili dei musei e le scene d'epoca
local LENGTH = TURN * RADIUS
local STATION = TURN / 12 -- tra il primo museo e il secondo
local LOW, HIGH = 9, 34 -- la ferrovia alla stazione e dalla parte opposta
local STOP, LAP = 9, 64 -- secondi: fermata, e giro intero
local EASE = 0.12 -- parte del viaggio per partire, e per fermarsi
local CARS =
	{ { name = "train_engine", back = 0 }, { name = "train_car", back = 20.6 }, { name = "train_car", back = 39.2 } }
local BENCHES, PLACES = { 6, 2, -2, -6 }, { -2.2, 2.2, 0 }
local BENCH = 4.42 -- altezza della panca
local SEEN = 900
local WHITE, GOLD = Color3.new(1, 1, 1), Color3.fromHex("FFD23F")

local Train = {}
Train.onBusy = nil :: ((boolean) -> ())?
Train.riding = false

local player = Players.LocalPlayer

-- Il punto della ferrovia a `along` stud dalla stazione, rivolto nel senso di marcia (-Z).
local function spot(along: number): Vector3
	local angle = STATION + along / RADIUS
	local wave = (1 - math.cos(angle - STATION)) / 2
	local y = LOW + (HIGH - LOW) * wave + math.sin((angle - STATION) * 6) * 3 * wave
	return Vector3.new(math.sin(angle) * RADIUS, y, math.cos(angle) * RADIUS)
end
local function rail(along: number): CFrame
	return CFrame.lookAt(spot(along - 1), spot(along + 1))
end

-- Quanta strada ha fatto il treno a quest'ora: parte piano, corre, si ferma davanti alla stazione.
local function travelled(now: number): (number, boolean)
	local time = now % LAP - STOP
	if time < 0 then
		return 0, true
	end
	local share, top = time / (LAP - STOP), 1 / (1 - EASE)
	local done: number
	if share < EASE then
		done = top * share * share / (2 * EASE)
	elseif share > 1 - EASE then
		done = 1 - top * (1 - share) ^ 2 / (2 * EASE)
	else
		done = top * (share - EASE / 2)
	end
	return done * LENGTH, false
end

local cars: { { model: Model, entry: any, back: number } } = {}
local function seat(car: number, bench: number, place: number, along: number): CFrame
	local at = rail(along - CARS[car].back) * CFrame.Angles(0, math.pi, 0)
	return at * CFrame.new(place, BENCH, bench + 0.1) * CFrame.Angles(0, math.pi, 0)
end

local platform = CFrame.Angles(0, STATION, 0) * CFrame.new(0, 0, RADIUS - 12)
local folder = Instance.new("Folder")
folder.Name = "Railway"

-- La ferrovia: un letto scuro con due rotaie accese, e un arco ogni tanto. La stazione ha una rampa verso la piazza.
local function lay()
	local STEP = LENGTH / 72
	for index = 1, 72 do
		local from, to = spot((index - 1) * STEP), spot(index * STEP)
		local long = (to - from).Magnitude + 0.6
		local frame = CFrame.lookAt((from + to) / 2, to)
		Hall.decorative(Hall.part(folder, "Bed", Vector3.new(7, 0.7, long), frame * CFrame.new(0, -0.75, 0), "3B2A78"))
		for _, side in { -1, 1 } do
			local line = Hall.part(
				folder,
				"Rail",
				Vector3.new(0.5, 0.4, long),
				frame * CFrame.new(side * 2.3, -0.2, 0),
				"C99A1E"
			)
			Hall.decorative(line).Material = Enum.Material.Neon
		end
		if index % 4 == 0 then
			local tall = to.Y - 1
			Hall.decorative(
				Hall.part(folder, "Pillar", Vector3.new(2.6, tall, 2.6), CFrame.new(to.X, tall / 2, to.Z), "8E6BFF")
			)
			Hall.decorative(
				Hall.disc(
					folder,
					"Pillar",
					3,
					1.2,
					CFrame.new(to.X, tall - 0.6, to.Z),
					Config.eras[index // 4 % #Config.eras + 1].color
				)
			)
		end
	end
	local floor = LOW + 1.5 -- quasi alla pari con le carrozze
	Hall.part(folder, "Platform", Vector3.new(32, floor, 13), platform * CFrame.new(0, floor / 2, 0), "FBF7FF")
	Hall.part(folder, "PlatformEdge", Vector3.new(33, 0.6, 14), platform * CFrame.new(0, floor - 0.6, 0), "FFC629")
	local ramp = Instance.new("WedgePart")
	ramp.Name = "Ramp"
	ramp.Anchored = true
	ramp.Size = Vector3.new(12, floor, 20)
	ramp.CFrame = platform * CFrame.new(0, floor / 2, -16.5)
	ramp.Color, ramp.Material = Color3.fromHex("B388FF"), Enum.Material.SmoothPlastic
	ramp.Parent = folder
	if Meshes.models.train_station then
		local house = build("train_station", platform * CFrame.new(0, floor, 0), 1)
		house.Parent = folder
		Alive.add(house)
	end
	for _, car in CARS do
		if Meshes.models[car.name] then
			local model = build(car.name, rail(-car.back) * CFrame.Angles(0, math.pi, 0), 1)
			model.Parent = folder
			table.insert(cars, { model = model, entry = Alive.entry(model), back = car.back })
		end
	end
	if cars[1] then
		local smoke = Instance.new("ParticleEmitter")
		smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
		smoke.Color = ColorSequence.new(WHITE, Color3.fromHex("CDB8FF"))
		smoke.Size = NumberSequence.new(1.6, 7)
		smoke.Transparency = NumberSequence.new(0.25, 1)
		smoke.Lifetime = NumberRange.new(1.6, 2.4)
		smoke.Speed = NumberRange.new(7, 10)
		smoke.SpreadAngle = Vector2.new(12, 12)
		local funnel = Instance.new("Attachment")
		funnel.Position = Vector3.new(0, 7, 6)
		local body =
			Hall.part(cars[1].model, "Funnel", Vector3.one, cars[1].model:GetPivot() * CFrame.new(0, 6, 0), WHITE)
		Hall.decorative(body)
		body.Transparency = 1
		funnel.Parent = body
		smoke.Parent = funnel
		Alive.detail(folder, function(full)
			smoke.Rate = if full then 14 else 4
		end)
	end
end
lay()
folder.Parent = workspace

-- A bordo: in alto l'epoca che si sta costeggiando, a sinistra il tasto per scendere.
local hud: Frame = Ui.make("Frame", {
	Name = "Ride",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
}, Ui.gui)
Ui.screen(hud)
local banner, line = Ui.title(hud, 0.2, 0.01, 0.6, 0.11), Ui.text(hud, 0.25, 0.125, 0.5, 0.055)
line.TextColor3 = GOLD
local exit = Ui.button(hud, "HopOff", UDim2.fromScale(0.008, 0.02), UDim2.fromScale(0.115, 0.2), Ui.ORANGE)
Ui.make("UIAspectRatioConstraint", {}, exit)
Ui.sticker(exit, "icon_museum", "🏛️", 0.5, 0.42, 0.85)
Ui.title(exit, 0.04, 0.66, 0.92, 0.3).Text = "HOP OFF"
Ui.keycap(exit, 1, 0.02, 0.42, Enum.KeyCode.ButtonB)

type Ticket = { car: number, bench: number, place: number }
local ticket: Ticket?

local function body(): (BasePart?, Humanoid?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return nil, nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?, humanoid
end

-- Il primo posto libero: davanti, e accanto a chi è già seduto.
local function free(along: number): Ticket
	for car = 2, #CARS do
		for _, bench in BENCHES do
			for _, place in PLACES do
				local at, taken = seat(car, bench, place, along).Position, false
				for _, other in Players:GetPlayers() do
					local character = other ~= player and other.Character
					if character and (character:GetPivot().Position - at).Magnitude < 3 then
						taken = true
					end
				end
				if not taken then
					return { car = car, bench = bench, place = place }
				end
			end
		end
	end
	return { car = 2, bench = BENCHES[1], place = 0 }
end

function Train.leave()
	if not Train.riding then
		return
	end
	ticket, Train.riding, hud.Visible = nil, false, false
	local root, humanoid = body()
	Overlay.flash(WHITE, 0.4)
	if root and humanoid then
		humanoid.Sit = false
		local deck = platform * CFrame.new(0, LOW + 2.6 + root.Size.Y / 2 + humanoid.HipHeight, 0)
		root.CFrame = deck
		root.AssemblyLinearVelocity = Vector3.zero
		Cinematic.restore(CFrame.lookAt((deck * CFrame.new(0, 5, 14)).Position, deck.Position))
		Effects.puff(deck.Position)
	end
	if Train.onBusy then
		Train.onBusy(false)
	end
end
exit.Activated:Connect(Train.leave)

local near = 0 -- l'epoca annunciata
function Train.ride()
	local root, humanoid = body()
	if Train.riding or not root or not humanoid or #cars < #CARS then
		return
	end
	Train.riding, near = true, 0
	if Train.onBusy then
		Train.onBusy(true)
	end
	Overlay.flash(WHITE, 0.6)
	Sound.play("bell", 1.2)
	local along = travelled(workspace:GetServerTimeNow())
	local mine = free(along)
	ticket = mine
	local at = seat(mine.car, mine.bench, mine.place, along)
	root.CFrame = at * CFrame.new(0, 1.4, 0)
	Cinematic.restore(CFrame.lookAt((at * CFrame.new(5, 9, 17)).Position, at.Position + Vector3.new(0, 3, 0)))
	hud.Visible = true
	Ui.pop(exit, 0.3)
end

-- Mentre si gira, il nome e gli anni dell'epoca più vicina; alla stazione, chi c'è a bordo.
local function announce(along: number, waiting: boolean)
	local angle = STATION + along / RADIUS
	local index = math.floor(angle / TURN * Config.past) % Config.past + 1
	if waiting then
		index = -1
	end
	if index == near then
		return
	end
	near = index
	if index == -1 then
		banner.Text, banner.TextColor3 = "MUSEUM STATION", GOLD
		line.Text = "All aboard! Your friends can hop on here"
	else
		local info = Config.eras[index]
		banner.Text, banner.TextColor3 = string.upper(info.name), Color3.fromHex(info.color):Lerp(WHITE, 0.4)
		line.Text = `{EconomyMath.formatNumber(info.from)} - {EconomyMath.formatNumber(info.to)} years ago`
	end
	Ui.letters(banner, "unfold")
	Sound.play("tick", 0.8)
end

local stopped, odd = true, false
RunService:BindToRenderStep("Train", Enum.RenderPriority.Camera.Value - 2, function()
	local now = workspace:GetServerTimeNow()
	local along, waiting = travelled(now)
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	local close = Train.riding or eye.Y > -10 and (spot(along) - eye).Magnitude < SEEN -- nei viaggi e sotto terra non si vede
	odd = not odd
	for _, car in cars do
		if close and (Train.riding or odd or not Alive.light) then -- grafica leggera: un fotogramma sì e uno no
			car.model:PivotTo(rail(along - car.back) * CFrame.Angles(0, math.pi, 0))
			Alive.pose(car.entry, if waiting then 0 else now)
		end
	end
	if waiting ~= stopped then
		stopped = waiting
		if (platform.Position - eye).Magnitude < 160 or Train.riding then
			Sound.play("bell", if waiting then 0.9 else 1.2, 0.7)
		end
	end
	local mine = ticket
	if not mine then
		return
	end
	local root, humanoid = body()
	if not root or not humanoid then -- rinato altrove: si scende
		Train.leave()
		return
	end
	humanoid.Sit = true
	local at = seat(mine.car, mine.bench, mine.place, along) * CFrame.new(0, 1.4, 0)
	root.AssemblyLinearVelocity = Vector3.zero -- la corsa la dà il treno, non la gravità
	root.CFrame = at
	announce(along, waiting)
end)

local mark = Instance.new("Attachment")
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText, prompt.ObjectText = "All aboard!", "Time Train"
prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.F, Enum.KeyCode.ButtonX
prompt.MaxActivationDistance = 26
prompt.RequiresLineOfSight = false
prompt.Parent = mark
mark.Parent = workspace.Terrain
mark.WorldPosition = (platform * CFrame.new(0, LOW + 4, 0)).Position
prompt.Triggered:Connect(function()
	if not Ui.isPanelOpen() then
		Train.ride()
	end
end)

return Train
