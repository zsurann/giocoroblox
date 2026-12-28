--!strict
-- L'ascensore di vetro. Dal pannello si sceglie un piano; la corsa è una piccola scena: la cabina si chiude nella luce,
-- scende nel pozzo e si apre nella sala nuova. Le cabine sono solo dei client: ognuno vede la propria.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Cinematic = require(script.Parent.Cinematic)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Museum = require(script.Parent.Museum)
local Overlay = require(script.Parent.Overlay)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Train = require(script.Parent.Train)
local Ui = require(script.Parent.Ui)
local Visit = require(script.Parent.Visit)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

local LEAVE, ARRIVE = 1.1, 1.7 -- secondi della corsa: partenza e arrivo
local BASE = 0.62 -- il pavimento del cortile
local WHITE = Color3.new(1, 1, 1)
local CHIP = 0.672 / Config.museum.eras -- larghezza di un'epoca nel pannello
local CREAM = Color3.fromHex("FFE9B0")

type Cabin = { index: number, plot: Instance, origin: CFrame, model: Model?, floor: number, prompt: ProximityPrompt }

local Lift = {}
Lift.busy = false
Lift.onBusy = nil :: ((boolean) -> ())? -- la corsa comincia o finisce

local player = Players.LocalPlayer
local cabins: { Cabin } = {}

-- La cabina ferma a un piano, alzata di `up`.
local function place(cabin: Cabin, floor: number, up: number?): CFrame
	local frame = Hall.floor(cabin.origin, floor) * Hall.LIFT * CFrame.new(0, BASE + (up or 0), 0)
	if cabin.model then
		cabin.model:PivotTo(frame)
	end
	return frame
end

local function ride(cabin: Cabin, floor: number)
	local character = player.Character
	local body = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if Lift.busy or not character or not body or not humanoid or humanoid.Health <= 0 then
		return
	end
	Lift.busy = true
	if Lift.onBusy then
		Lift.onBusy(true)
	end
	Museum.expect(cabin.plot, floor)
	local from = cabin.floor
	local way = if floor > from then -1 else 1
	local stand = 1.1 + body.Size.Y / 2 + humanoid.HipHeight
	local function carry(frame: CFrame)
		if body.Parent then
			body.CFrame = frame * CFrame.new(0, stand, 0) * CFrame.Angles(0, math.pi, 0) -- guarda la porta
		end
	end
	body.Anchored = true
	Overlay.bars(true)
	Sound.play("tick")
	Overlay.flash(CREAM, 0.35, 0.6)
	local ok, problem = pcall(function()
		-- partenza: la camera gira attorno alla cabina che si mette in moto
		local home = place(cabin, from)
		Effects.shockwave(home * CFrame.new(0, 0.5, 0), CREAM, 14, 0.7)
		Sound.play("riser", 1.4, 0.6)
		Effects.animate(LEAVE, function(progress)
			local pull = progress ^ 3
			carry(place(cabin, from, way * pull * 11))
			Effects.shake = math.max(Effects.shake, progress * 0.25)
			local eye = (home * CFrame.Angles(0, 0.55 - progress * 0.5, 0) * CFrame.new(0, 7, 23 - progress * 5)).Position
			Cinematic.shoot(CFrame.lookAt(eye, home.Position + Vector3.new(0, 6 + way * pull * 5, 0)), 66)
		end)
		Overlay.flash(WHITE, 0.45)
		Sound.play("swing", 0.8)
		-- arrivo: la cabina entra dal soffitto (o dal pozzo) e si posa
		cabin.floor = floor
		local base = place(cabin, floor, -way * 18)
		local rest = Hall.floor(cabin.origin, floor) * Hall.LIFT * CFrame.new(0, BASE, 0)
		carry(base)
		local landed = false
		Effects.animate(ARRIVE, function(progress)
			local fall = 1 - Cinematic.smooth(math.min(progress / 0.62, 1))
			carry(place(cabin, floor, -way * 18 * fall))
			if fall == 0 and not landed then
				landed = true
				Sound.play("slam", 1.3)
				Sound.play("bell", 1.2)
				Sound.buzz("hit")
				Effects.shake = 0.7
				Effects.shockwave(rest * CFrame.new(0, 0.6, 0), CREAM, 18, 0.7)
				Effects.puff((rest * CFrame.new(0, 0.6, 3)).Position)
			end
			local near = Cinematic.smooth((progress - 0.62) / 0.38)
			local eye = rest * CFrame.new(9 - near * 9, 4 + near * 6, 30 - near * 14)
			local look = rest.Position + Vector3.new(0, 7 - near * 3 - way * 9 * fall, 0)
			Cinematic.shoot(CFrame.lookAt(eye.Position, look), 72)
		end)
	end)
	place(cabin, floor)
	cabin.floor = floor
	-- si esce davanti alla porta, verso il museo
	local out = Hall.floor(cabin.origin, floor)
		* Hall.LIFT
		* CFrame.new(0, BASE + stand, 9)
		* CFrame.Angles(0, math.pi, 0)
	if body.Parent then
		body.CFrame = out
		body.Anchored = false
	end
	Overlay.bars(false)
	Cinematic.restore(CFrame.lookAt((out * CFrame.new(0, 5, -13)).Position, out.Position))
	Lift.busy = false
	if Lift.onBusy then
		Lift.onBusy(false)
	end
	if not ok then
		warn(problem)
	end
end

-- Il pannello dei piani del museo `plot`: che epoche ci sono e quanti reperti si vedrebbero.
function Lift.open(plot: Instance)
	local cabin: Cabin?
	for _, each in cabins do
		if each.plot == plot then
			cabin = each
		end
	end
	local character = player.Character
	if not cabin or not character or Lift.busy then
		return
	end
	local chosen: Cabin = cabin
	local found: { number } = {}
	for key in plot:WaitForChild("Finds"):GetAttributes() do
		local _, era = Rules.parse(key)
		if era then
			found[era] = (found[era] or 0) + 1
		end
	end
	local here = Hall.level(character:GetPivot().Position.Y)
	local panel, close = Ui.panel("LiftPanel", "MUSEUM FLOORS", Ui.TEAL, "icon_lift", "🛗")
	local height, top = 0.815 / (Hall.FLOORS + 1), 0.166 -- con quattro piani ogni tasto resta alto 44 px sul telefono
	for floor = 1, Hall.FLOORS do
		local y = top + (floor - 1) * height
		local go = Ui.button(
			panel,
			`Floor{floor}`,
			UDim2.fromScale(0.025, y),
			UDim2.fromScale(0.95, height - 0.014),
			if floor == here then Ui.GREEN else Ui.SLATE
		)
		local number = Ui.title(go, 0.01, 0.1, 0.12, 0.8)
		Ui.symbol(number, if floor == 1 then "★" else `-{floor - 1}`)
		number.TextColor3 = Ui.GOLD
		if floor == 1 then -- a terra non ci sono epoche: c'è il recinto
			local inside = plot:FindFirstChild("Pen")
			local keys = if inside then inside:GetAttribute("Keys") :: string? else nil
			local many = if keys and keys ~= "" then #string.split(keys, ",") else 0
			local pen: Frame = Ui.make("Frame", {
				Position = UDim2.fromScale(0.14, 0.14),
				Size = UDim2.fromScale(0.664, 0.72),
				BackgroundColor3 = Color3.fromHex("5FA04F"),
			}, go)
			Ui.round(pen, 0.2, 2.5)
			Ui.text(pen, 0.03, 0.18, 0.94, 0.64).Text =
				`CREATURE PEN: {many} {if many == 1 then "creature" else "creatures"}`
		end
		for place = 1, Config.museum.eras do
			local era = (floor - 2) * Config.museum.eras + place
			local info = Config.eras[era]
			if info then
				local chip: Frame = Ui.make("Frame", {
					Position = UDim2.fromScale(0.14 + (place - 1) * CHIP, 0.14),
					Size = UDim2.fromScale(CHIP - 0.008, 0.72),
					BackgroundColor3 = Color3.fromHex(info.color),
				}, go)
				Ui.round(chip, 0.2, 2.5)
				Ui.text(chip, 0.05, 0.1, 0.9, 0.42).Text = string.gsub(string.gsub(info.name, " Days", ""), " Age", "")
				Ui.text(chip, 0.05, 0.54, 0.9, 0.36).Text = `{found[era] or 0}/{#Config.objects}`
			end
		end
		Ui.title(go, 0.82, 0.2, 0.17, 0.6).Text = if floor == here then "HERE" else "GO!"
		go.Activated:Connect(function()
			close()
			if floor ~= here then
				chosen.floor = here
				task.spawn(ride, chosen, floor)
			end
		end)
	end
	local travel = Ui.button(
		panel,
		"Travel",
		UDim2.fromScale(0.025, top + Hall.FLOORS * height),
		UDim2.fromScale(0.56, height - 0.014),
		Ui.PURPLE
	)
	Ui.sticker(travel, "icon_rebirth", "🌀", 0.08, 0.5, 0.9)
	Ui.title(travel, 0.16, 0.14, 0.8, 0.72).Text = "WALK THROUGH TIME"
	travel.Activated:Connect(Visit.open)
	local train = Ui.button(
		panel,
		"Train",
		UDim2.fromScale(0.6, top + Hall.FLOORS * height),
		UDim2.fromScale(0.375, height - 0.014),
		Ui.TEAL
	)
	Ui.sticker(train, "icon_train_car", "🚂", 0.12, 0.5, 0.9)
	Ui.title(train, 0.23, 0.14, 0.73, 0.72).Text = "TIME TRAIN"
	train.Activated:Connect(function()
		close()
		Train.ride()
	end)
end

for index = 1, Config.maxPlayers do
	task.spawn(function()
		local plot = workspace:WaitForChild("Map"):WaitForChild(`Plot{index}`)
		local origin = Hall.origin(index)
		local spot = Instance.new("Attachment")
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText, prompt.ObjectText = "Choose a floor", "Museum lift"
		prompt.KeyboardKeyCode = Enum.KeyCode.F -- E lancia
		prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
		prompt.MaxActivationDistance = 11
		prompt.RequiresLineOfSight = false
		prompt.Parent = spot
		spot.Parent = workspace.Terrain
		local cabin: Cabin = { index = index, plot = plot, origin = origin, floor = 1, prompt = prompt }
		if Meshes.models.lift_cab then
			local model = build("lift_cab", origin * Hall.LIFT * CFrame.new(0, BASE, 0), 1)
			model.Parent = plot
			cabin.model = model
			Alive.add(model)
		end
		prompt.Triggered:Connect(function()
			if not Ui.isPanelOpen() then
				Lift.open(plot)
			end
		end)
		cabins[index] = cabin
	end)
end

-- La cabina aspetta sempre al piano di chi guarda.
local nextLook = 0
RunService.Heartbeat:Connect(function()
	if Lift.busy or os.clock() < nextLook then
		return
	end
	nextLook = os.clock() + 0.4
	local character = player.Character
	local floor = if character then Hall.level(character:GetPivot().Position.Y) else 1
	for _, cabin in cabins do
		if cabin.floor ~= floor or cabin.prompt.Parent and not cabin.prompt:GetAttribute("Placed") then
			cabin.floor = floor
			place(cabin, floor)
			cabin.prompt:SetAttribute("Placed", true)
		end
		local at = Hall.floor(cabin.origin, floor) * Hall.LIFT * CFrame.new(0, 5, 4);
		(cabin.prompt.Parent :: Attachment).WorldPosition = at.Position
		cabin.prompt.Enabled = cabin.plot:GetAttribute("Owner") ~= nil
	end
end)

return Lift
