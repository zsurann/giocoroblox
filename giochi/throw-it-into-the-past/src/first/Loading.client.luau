--!strict
-- La schermata di caricamento: un orologio che va all'indietro in un tunnel del tempo.
-- Priorità a profilo, personaggio, pedana e comandi. I contenuti grafici hanno un budget separato.
local started = os.clock()
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local VISUAL_BUDGET = 4 -- al massimo: con le texture già in memoria finisce subito
local MARKS, STARS, RINGS = 60, 16, 5
local NIGHT, GOLD, WHITE = Color3.fromHex("0D0628"), Color3.fromHex("FFC61A"), Color3.new(1, 1, 1)
local INK = Color3.fromHex("1B1433")
local CENTER = Vector2.new(0.5, 0.5)
local TURN = math.pi * 2

local player = Players.LocalPlayer
local calm = GuiService.ReducedMotionEnabled

local function make(className: string, properties: { [string]: any }, parent: Instance?): any
	local instance = Instance.new(className :: any) :: any
	for name, value in properties do
		instance[name] = value
	end
	instance.Parent = parent
	return instance
end

local gui: ScreenGui = make("ScreenGui", {
	Name = "Loading",
	ResetOnSpawn = false,
	DisplayOrder = 1000,
	ScreenInsets = Enum.ScreenInsets.None, -- copre anche dietro la tacca
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local function unit(): number -- bordi in proporzione allo schermo
	return math.clamp(gui.AbsoluteSize.Y / 420, 0.7, 3)
end
local screen: TextButton = make("TextButton", { -- un tasto: ferma tocchi e clic diretti al gioco dietro
	Text = "",
	AutoButtonColor = false,
	Selectable = false,
	Active = true,
	BorderSizePixel = 0,
	BackgroundColor3 = WHITE,
	Size = UDim2.fromScale(1, 1),
}, gui)
local sky: UIGradient = make("UIGradient", { Rotation = 90, Color = ColorSequence.new(NIGHT) }, screen)

local function circle(parent: Instance, size: number, z: number, properties: { [string]: any }): Frame
	local frame: Frame = make("Frame", {
		AnchorPoint = CENTER,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(size, size),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		ZIndex = z,
	}, parent)
	for name, value in properties do
		(frame :: any)[name] = value
	end
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, frame)
	return frame
end
local function words(parent: Instance, y: number, height: number, font: Enum.Font, thickness: number): TextLabel
	local label: TextLabel = make("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, y),
		Size = UDim2.fromScale(0.8, height),
		BackgroundTransparency = 1,
		Font = font,
		TextColor3 = WHITE,
		TextScaled = true,
		Text = "",
		ZIndex = 6,
	}, parent)
	make("UIStroke", { Thickness = thickness * unit(), Color = INK, LineJoinMode = Enum.LineJoinMode.Round }, label)
	return label
end

-- Il tunnel: anelli e scintille che vengono incontro
local rings: { { frame: Frame, stroke: UIStroke } } = {}
for index = 1, RINGS do
	local frame = circle(screen, 0.1, 1, { BackgroundTransparency = 1 })
	rings[index] = { frame = frame, stroke = make("UIStroke", { Color = WHITE }, frame) }
end
local stars: { { frame: Frame, angle: number, phase: number } } = {}
for index = 1, STARS do
	local frame = circle(screen, 0.01, 2, { BackgroundColor3 = if index % 3 == 0 then GOLD else WHITE })
	stars[index] = { frame = frame, angle = math.random() * TURN, phase = index / STARS }
end

-- L'orologio: sessanta tacche che si accendono con la percentuale, e le lancette che corrono all'indietro
local clock = circle(screen, 0.5, 4, { BackgroundColor3 = INK })
make("UIStroke", { Color = GOLD, Thickness = 5 * unit() }, clock)
local face = circle(clock, 0.7, 1, { BackgroundColor3 = NIGHT })
local rim: UIStroke = make("UIStroke", { Color = GOLD, Thickness = 2 * unit() }, face)
local marks: { Frame } = {}
for index = 1, MARKS do
	local long = index % 5 == 0
	local angle = index / MARKS * TURN
	marks[index] = make("Frame", {
		AnchorPoint = CENTER,
		Position = UDim2.fromScale(0.5 + math.sin(angle) * 0.425, 0.5 - math.cos(angle) * 0.425),
		Size = UDim2.fromScale(if long then 0.026 else 0.014, if long then 0.085 else 0.055),
		Rotation = index * 360 / MARKS,
		BackgroundColor3 = Color3.fromHex("4A3C7E"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, clock)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, marks[index])
end
local hands: { Frame } = {}
for index, shape in { Vector2.new(0.035, 0.62), Vector2.new(0.05, 0.42) } do
	local pivot: Frame = make("Frame", { -- gira attorno al centro: la lancetta è la sua metà alta
		AnchorPoint = CENTER,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(shape.X, shape.Y * 1.4),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, face)
	local hand: Frame = make("Frame", {
		Size = UDim2.fromScale(1, 0.5),
		BackgroundColor3 = Color3.fromHex("6A54B8"),
		BorderSizePixel = 0,
	}, pivot)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, hand)
	hands[index] = pivot
end
local percent = words(face, 0.3, 0.4, Enum.Font.LuckiestGuy, 3.5)
percent.Size = UDim2.fromScale(0.9, 0.4)
percent.Text = "0%"
percent.TextColor3 = GOLD

local title = words(screen, 0.055, 0.13, Enum.Font.LuckiestGuy, 4)
title.Text = "THROW IT INTO THE PAST"
local shine: UIGradient = make("UIGradient", {
	Rotation = 20,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, GOLD),
		ColorSequenceKeypoint.new(0.42, GOLD),
		ColorSequenceKeypoint.new(0.5, WHITE),
		ColorSequenceKeypoint.new(0.58, GOLD),
		ColorSequenceKeypoint.new(1, GOLD),
	}),
}, title)
local era = words(screen, 0.785, 0.075, Enum.Font.LuckiestGuy, 3)
era.Text = "OPENING THE TIME PORTAL"
local track: Frame = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.875),
	Size = UDim2.fromScale(0.5, 0.035),
	BackgroundColor3 = INK,
	ZIndex = 6,
}, screen)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, track)
make("UIStroke", { Color = INK, Thickness = 3 * unit() }, track)
local fill: Frame = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = GOLD }, track)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, fill)
local status = words(screen, 0.92, 0.04, Enum.Font.FredokaOne, 2)

local real, ceiling, shown = 0, 0, 0
local tint = Color3.fromHex("5B2BC4")
sky.Color = ColorSequence.new(NIGHT, NIGHT:Lerp(tint, 0.45))
rim.Color = GOLD:Lerp(tint, 0.35)

-- `following` è la tappa dopo: mentre si aspetta la barra le si avvicina piano, senza mai toccarla.
local function step(value: number, following: number, message: string)
	real, ceiling = math.max(real, value), following
	status.Text = message
end

local turned, lit = 0, 0
local drawing = RunService.RenderStepped:Connect(function(delta)
	shown = if real == 1
		then 1
		elseif shown < real then math.min(real, shown + delta * 1.8)
		else shown + (ceiling - shown) * math.min(delta * 0.1, 1)
	percent.Text = `{math.floor(shown * 100)}%`
	fill.Size = UDim2.fromScale(shown, 1)
	while lit < math.floor(shown * MARKS) do
		lit += 1
		marks[lit].BackgroundColor3 = GOLD
	end
	turned += delta * (if calm then 0.15 else 1)
	hands[1].Rotation, hands[2].Rotation = -turned * 260, -turned * 60
	shine.Offset = Vector2.new(turned * 0.7 % 2 - 1, 0)
	title.Rotation = math.sin(turned * 1.6) * 0.8
	for index, ring in rings do
		local near = (index / RINGS + turned * 0.16) % 1
		local size = 0.3 + 2.6 * near ^ 2.2
		ring.frame.Size = UDim2.fromScale(size, size)
		ring.stroke.Thickness = (1 + 13 * near ^ 2) * unit()
		ring.stroke.Color = tint:Lerp(WHITE, 0.25 * (index % 2))
		ring.stroke.Transparency = 0.45 + 0.55 * math.abs(near * 2 - 1) ^ 2
	end
	for _, star in stars do
		local near = (star.phase + turned * 0.3) % 1
		local reach = 0.24 + 0.9 * near ^ 2
		local size = 0.003 + 0.016 * near
		local wide = gui.AbsoluteSize.Y / math.max(gui.AbsoluteSize.X, 1)
		local angle = star.angle - turned * 0.25
		star.frame.Position = UDim2.fromScale(0.5 + math.cos(angle) * reach * wide, 0.5 + math.sin(angle) * reach)
		star.frame.Size = UDim2.fromScale(size, size)
		star.frame.BackgroundTransparency = 1 - math.min(near * 3, 1) * 0.85
	end
end)

gui.Parent = player:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()

-- Il client conferma Ready solo dopo il primo stato e la costruzione della HUD.
step(0.1, 0.45, "BUILDING THE WORLD")
if not game:IsLoaded() then
	game.Loaded:Wait()
end
step(0.45, 0.8, "OPENING YOUR MUSEUM")
while not player:GetAttribute("Ready") do
	player:GetAttributeChangedSignal("Ready"):Wait()
end

step(0.8, 0.99, "GETTING READY")
local map = workspace:WaitForChild("Map")
local function canPlay(): boolean
	local character = player.Character
	if
		not character
		or not character:FindFirstChild("HumanoidRootPart")
		or not character:FindFirstChildOfClass("Humanoid")
	then
		return false
	end
	for _, plot in map:GetChildren() do
		if
			plot:GetAttribute("Owner") == player.UserId
			and plot:FindFirstChild("Deck")
			and plot:FindFirstChild("LaunchDisc")
		then
			return true
		end
	end
	return false
end

local deadline = os.clock() + VISUAL_BUDGET
while not canPlay() or (not player:GetAttribute("LaunchVisuals") and os.clock() < deadline) do
	task.wait()
end
step(1, 1, "READY!")
local away = TweenService:Create(
	screen,
	TweenInfo.new(if calm then 0 else 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
	{ Position = UDim2.fromScale(0, -1) }
)
away:Play()
away.Completed:Wait()
drawing:Disconnect()
gui:Destroy()
player:SetAttribute("JoinSeconds", os.clock() - started)
player:SetAttribute("Loaded", true)
