--!strict
-- La schermata di caricamento: un orologio che va all'indietro in un tunnel del tempo, con i tesori che ci cadono dentro.
-- Se ne va quando è arrivato tutto ciò che serve per cominciare: mondo, piazza, primi lanci, suoni e partita. Le altre epoche
-- arrivano mentre si gioca. La percentuale conta i pezzi davvero caricati.
-- Parte per prima, da sola: non può contare sugli altri moduli finché non arrivano.

local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local WORLD, MODELS, SOUNDS = 0.12, 0.93, 0.97 -- a che punto della barra finisce ogni fase
local CHUNK, WORKERS = 12, 16 -- pezzi chiesti insieme, e quante richieste in parallelo
local QUIET = 3 -- le richieste in parallelo dopo l'ingresso: la rete serve anche al gioco
-- Ciò che nei primi minuti non serve: tutto quel che viene dalle epoche dopo la prima ("lotus_ice_3"), e gli eventi rari.
local LATER: { [string]: boolean } = {}
for name in
	string.gmatch(
		"pirate castle pharaoh ice dino lava space viking samurai atlantis neon robot mars end guardian sky voyage",
		"%a+"
	)
do
	LATER[name] = true
end
local STUCK = 30 -- secondi senza un solo pezzo nuovo: la rete non ce la fa, si lascia entrare lo stesso chi vuole
local MARKS, STARS, RINGS, TREASURES = 60, 34, 7, 10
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

-- I tesori: un piccolo mondo 3D davanti al tunnel e dietro l'orologio
local view: ViewportFrame = make("ViewportFrame", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Ambient = Color3.fromHex("B9B4D8"),
	LightColor = Color3.fromHex("FFF3DC"),
	LightDirection = Vector3.new(-0.4, -1, -0.8),
	ZIndex = 3,
}, screen)
local lens: Camera = make("Camera", { FieldOfView = 50, CFrame = CFrame.new(0, 0, 60) }, view)
view.CurrentCamera = lens
local treasures: { Model } = {}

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

-- Le epoche che si attraversano mentre la barra sale; arrivano con il resto del gioco
type Era = { name: string, color: Color3 }
local eras: { Era } = {}
local real, shown = 0, 0 -- a che punto è davvero, e cosa si legge: rincorre senza mai superarlo
local movedAt = os.clock()
local tint = Color3.fromHex("5B2BC4")
local hurry = 1

local function step(value: number, message: string)
	if value > real then
		real, movedAt = value, os.clock()
	end
	status.Text = message
end

local turned, flown, lastEra, lit = 0, 0, 0, 0
local drawing = RunService.RenderStepped:Connect(function(delta)
	local time = os.clock()
	shown = math.min(real, shown + math.max((real - shown) * delta * 5, delta * 0.03))
	if shown > 0.995 and real == 1 then
		shown = 1
	end
	percent.Text = `{math.floor(shown * 100)}%`
	fill.Size = UDim2.fromScale(shown, 1)
	while lit < math.floor(shown * MARKS) do
		lit += 1
		marks[lit].BackgroundColor3 = GOLD
	end
	local place = math.clamp(math.ceil(shown * #eras), 1, math.max(#eras, 1))
	if eras[place] and place ~= lastEra then
		lastEra = place
		era.Text = string.upper(eras[place].name)
		era.TextColor3 = eras[place].color:Lerp(WHITE, 0.35)
	end
	if eras[place] then
		tint = tint:Lerp(eras[place].color, math.min(delta * 2, 1))
	end
	sky.Color = ColorSequence.new(NIGHT, NIGHT:Lerp(tint, 0.45))
	rim.Color = GOLD:Lerp(tint, 0.35)

	local speed = if calm then 0.15 else hurry
	turned += delta * speed
	flown += delta * speed
	hands[1].Rotation, hands[2].Rotation = -turned * 260, -turned * 60
	shine.Offset = Vector2.new(turned * 0.7 % 2 - 1, 0)
	title.Rotation = math.sin(turned * 1.6) * 0.8
	for index, ring in rings do
		local near = (index / RINGS + flown * 0.16) % 1
		local size = 0.3 + 2.6 * near ^ 2.2
		ring.frame.Size = UDim2.fromScale(size, size)
		ring.stroke.Thickness = (1 + 13 * near ^ 2) * unit()
		ring.stroke.Color = tint:Lerp(WHITE, 0.25 * (index % 2))
		ring.stroke.Transparency = 0.45 + 0.55 * math.abs(near * 2 - 1) ^ 2
	end
	for _, star in stars do
		local near = (star.phase + flown * 0.3) % 1
		local reach = 0.24 + 0.9 * near ^ 2
		local size = 0.003 + 0.016 * near
		local wide = gui.AbsoluteSize.Y / math.max(gui.AbsoluteSize.X, 1)
		local angle = star.angle - flown * 0.25
		star.frame.Position = UDim2.fromScale(0.5 + math.cos(angle) * reach * wide, 0.5 + math.sin(angle) * reach)
		star.frame.Size = UDim2.fromScale(size, size)
		star.frame.BackgroundTransparency = 1 - math.min(near * 3, 1) * 0.85
	end
	for index, model in treasures do -- cadono a spirale verso il centro dell'orologio
		local near = (index / #treasures + flown * 0.09) % 1
		local radius = 42 * (1 - near) ^ 0.7
		local angle = index * 2.4 - flown * 0.5 - near * 4
		model:PivotTo(
			CFrame.new(math.cos(angle) * radius, math.sin(angle) * radius * 0.6 - 3, -near * 30)
				* CFrame.Angles(math.sin(time + index) * 0.5, flown * 2.2 + index, 0.3)
		)
	end
end)

gui.Parent = player:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()

-- Se per STUCK secondi non arriva più niente si può entrare lo stesso: meglio un pezzo in ritardo che restare chiusi fuori.
local skipped = false
task.spawn(function()
	while gui.Parent and os.clock() - movedAt < STUCK do
		task.wait(1)
	end
	if not gui.Parent then
		return
	end
	local skip: TextButton = make("TextButton", {
		Name = "Skip",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(0.95, 0.94),
		Size = UDim2.fromScale(0.2, 0.12),
		BackgroundColor3 = Color3.fromHex("43E03B"),
		Font = Enum.Font.LuckiestGuy,
		TextColor3 = WHITE,
		TextScaled = true,
		TextWrapped = false,
		Text = "PLAY NOW",
		ZIndex = 8,
	}, screen)
	make("UICorner", { CornerRadius = UDim.new(0.2, 0) }, skip)
	make("UIPadding", {
		PaddingLeft = UDim.new(0.1, 0),
		PaddingRight = UDim.new(0.1, 0),
		PaddingTop = UDim.new(0.2, 0),
		PaddingBottom = UDim.new(0.2, 0),
	}, skip)
	make("UIStroke", {
		Color = INK,
		Thickness = 3 * unit(),
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, skip)
	GuiService.SelectedObject = skip -- con il controller basta A
	skip.Activated:Connect(function()
		skipped = true
	end)
end)
local function hold(done: () -> boolean)
	while not (done() or skipped) do
		task.wait()
	end
end

-- 1. Il mondo: quanti modelli sono arrivati dal server, su quanti sono
step(0.01, "BUILDING THE WORLD")
local meshes: Instance
local soon: { Instance }, rest: { Instance } = {}, {}
hold(function()
	local found = ReplicatedStorage:FindFirstChild("Meshes")
	if not found then
		return false
	end
	meshes = found
	local count = found:GetAttribute("Count") :: number?
	if not count then
		return false
	end
	local here = #found:GetChildren()
	step(WORLD * math.min(here / math.max(count, 1), 1), `BUILDING THE WORLD  {here} / {count}`)
	return here >= count and game:IsLoaded()
end)

-- Carica davvero ogni pezzo: chi fallisce si riprova una volta. `from` e `to` sono il tratto di barra.
local entered = false
local function load(items: { Instance }, from: number, to: number, message: string)
	local again: { Instance } = {}
	local workers = if entered then QUIET else WORKERS
	local function pass(list: { Instance }, count: (number) -> ())
		local nextOne, busy = 1, workers
		for _ = 1, workers do
			task.spawn(function()
				while nextOne <= #list and (entered or not skipped) do
					local chunk = table.move(list, nextOne, math.min(nextOne + CHUNK - 1, #list), 1, {})
					nextOne += CHUNK
					local failed = false
					local ok = pcall(function()
						ContentProvider:PreloadAsync(
							chunk :: { any },
							function(_: string, result: Enum.AssetFetchStatus)
								failed = failed
									or result == Enum.AssetFetchStatus.Failure
									or result == Enum.AssetFetchStatus.TimedOut
							end
						)
					end)
					if not ok or failed then
						table.move(chunk, 1, #chunk, #again + 1, again)
					end
					count(#chunk)
				end
				busy -= 1
			end)
		end
		hold(function()
			return busy == 0
		end)
	end
	local done = 0
	pass(items, function(amount)
		done += amount
		step(from + (to - from) * done / #items, `{message}  {done} / {#items}`)
	end)
	if #again > 0 then
		local retry = again
		again = {}
		pass(retry, function() end)
	end
end

if meshes then
	local shared = ReplicatedStorage:WaitForChild("Shared")
	task.spawn(function() -- i primi tesori a scendere nel tunnel, appena i loro pezzi ci sono
		while not player:GetAttribute("Ready") do -- il gioco sta ancora aprendo gli stessi moduli
			task.wait()
		end
		local Config = (require :: any)(shared:WaitForChild("Config"))
		for _, info in Config.eras do
			table.insert(eras, { name = info.name, color = Color3.fromHex(info.color) })
		end
		local build = (require :: any)(shared:WaitForChild("ModelBuilder")).build
		for index = 1, math.min(TREASURES, #Config.objects) do
			local model = build(Config.objects[index].id, CFrame.new(0, 0, 200), 1.15)
			model.Parent = view
			treasures[index] = model
			task.wait()
		end
	end)
	for _, piece in meshes:GetChildren() do
		local family, kind = string.match(piece.Name, "^(%a+)_(%w+)")
		table.insert(if LATER[family or ""] or LATER[kind or ""] then rest else soon, piece)
	end
	load(soon, WORLD, MODELS, "LOADING TREASURES")
end

-- 2. I suoni e la partita: il museo, i soldi e i comandi sono pronti
hold(function()
	status.Text = "OPENING YOUR MUSEUM"
	return player:GetAttribute("Ready") == true
end)
load(SoundService:GetChildren(), MODELS, SOUNDS, "TUNING THE CLOCKS")
step(1, "READY!")
if not skipped then
	hold(function()
		return shown == 1
	end)
end

-- 3. Dentro l'orologio: il tunnel accelera, il quadrante ci viene addosso e dietro c'è il gioco
player:SetAttribute("Loaded", true)
hurry = 7
local group: CanvasGroup = make("CanvasGroup", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
screen.Parent = group
local grow: UIScale = make("UIScale", {}, clock)
TweenService:Create(grow, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 7 }):Play()
local away = TweenService:Create(
	group,
	TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.25),
	{ GroupTransparency = 1 }
)
away:Play()
away.Completed:Wait()
drawing:Disconnect()
gui:Destroy()
entered = true
load(rest, 1, 1, "") -- il resto arriva mentre si gioca
