--!strict
-- I mattoni dell'interfaccia. Tutto è in proporzione allo schermo: telefono, tablet e PC.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local build = require(ReplicatedStorage.Shared.ModelBuilder)

local Ui = {
	WHITE = Color3.new(1, 1, 1),
	DARK = Color3.fromHex("1B1433"),
	GREEN = Color3.fromHex("43E03B"),
	GREY = Color3.fromHex("8C8FB0"),
	GOLD = Color3.fromHex("FFC61A"),
	PURPLE = Color3.fromHex("9B5CFF"),
	BLUE = Color3.fromHex("28B4FF"),
	PINK = Color3.fromHex("FF4D8D"),
	RED = Color3.fromHex("FF3B3B"),
}

function Ui.make(className: string, properties: { [string]: any }, parent: Instance?): any
	local instance = Instance.new(className :: any) :: any
	for name, value in properties do
		instance[name] = value
	end
	instance.Parent = parent
	return instance
end

-- I bordi seguono lo schermo: gli stessi 3 pixel sono enormi su un telefono e invisibili su un monitor.
local strokes: { [UIStroke]: number } = setmetatable({}, { __mode = "k" }) :: any
local function unit(): number
	local camera = workspace.CurrentCamera
	return if camera then math.clamp(camera.ViewportSize.Y / 420, 0.7, 2.6) else 1
end
local function outline(target: Instance, thickness: number, color: Color3?, border: boolean?): UIStroke
	local stroke = Ui.make("UIStroke", {
		Thickness = thickness * unit(),
		Color = color or Ui.DARK,
		LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = if border then Enum.ApplyStrokeMode.Border else Enum.ApplyStrokeMode.Contextual,
	}, target)
	strokes[stroke] = thickness
	return stroke
end
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		for stroke, thickness in strokes do
			stroke.Thickness = thickness * unit()
		end
	end)
end

function Ui.thickness(stroke: UIStroke, thickness: number)
	strokes[stroke] = thickness
	stroke.Thickness = thickness * unit()
end

function Ui.round(target: GuiObject, radius: number, stroke: number?)
	Ui.make("UICorner", { CornerRadius = UDim.new(radius, 0) }, target)
	if stroke then
		outline(target, stroke, nil, true)
	end
end

function Ui.text(parent: Instance, x: number, y: number, w: number, h: number): TextLabel
	local label = Ui.make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		Font = Enum.Font.FredokaOne,
		TextColor3 = Ui.WHITE,
		TextScaled = true,
		Text = "",
	}, parent)
	outline(label, 2)
	return label
end

-- Le parole grosse: un carattere da fumetto con bordo spesso e sfumatura.
function Ui.title(parent: Instance, x: number, y: number, w: number, h: number): TextLabel
	local label = Ui.text(parent, x, y, w, h)
	label.Font = Enum.Font.LuckiestGuy
	Ui.thickness(label:FindFirstChildOfClass("UIStroke") :: UIStroke, 3.5)
	Ui.make("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Ui.WHITE, Color3.fromHex("D9D4F5")),
	}, label)
	return label
end

function Ui.tween(target: Instance, seconds: number, style: Enum.EasingStyle, goal: { [string]: any })
	TweenService:Create(target, TweenInfo.new(seconds, style, Enum.EasingDirection.Out), goal):Play()
end

-- Fa saltare un elemento: parte da `from` e rimbalza alla sua misura.
function Ui.pop(target: GuiObject, from: number, seconds: number?)
	local shift = Vector2.new(0.5, 0.5) - target.AnchorPoint -- dal centro, non da un angolo
	local size = target.Size
	target.AnchorPoint = Vector2.new(0.5, 0.5)
	target.Position += UDim2.new(
		size.X.Scale * shift.X,
		size.X.Offset * shift.X,
		size.Y.Scale * shift.Y,
		size.Y.Offset * shift.Y
	)
	local scale = target:FindFirstChildOfClass("UIScale") or Ui.make("UIScale", {}, target)
	scale.Scale = from
	Ui.tween(scale, seconds or 0.45, Enum.EasingStyle.Back, { Scale = 1 })
end

-- Lucido sopra e bordo scuro sotto: sembra un tasto di plastica. Il colore resta BackgroundColor3.
function Ui.gloss(target: GuiObject, radius: number)
	local lip = Ui.make("Frame", {
		Name = "Lip",
		BackgroundColor3 = Color3.new(),
		Size = UDim2.fromScale(1, 1),
	}, target)
	Ui.make("UICorner", { CornerRadius = UDim.new(radius, 0) }, lip)
	Ui.make("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.86, 1),
			NumberSequenceKeypoint.new(0.87, 0.68),
			NumberSequenceKeypoint.new(1, 0.68),
		}),
	}, lip)
	local shine = Ui.make("Frame", {
		Name = "Shine",
		BackgroundColor3 = Ui.WHITE,
		Position = UDim2.fromScale(0.04, 0.06),
		Size = UDim2.fromScale(0.92, 0.4),
	}, target)
	Ui.make("UICorner", { CornerRadius = UDim.new(radius * 1.6, 0) }, shine)
	Ui.make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.45, 0.88) }, shine)
end

function Ui.button(parent: Instance, name: string, position: UDim2, size: UDim2, color: Color3): TextButton
	local instance = Ui.make("TextButton", {
		Name = name,
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0.5), -- si gonfia e si schiaccia dal centro
		Position = position + UDim2.new(size.X.Scale / 2, size.X.Offset / 2, size.Y.Scale / 2, size.Y.Offset / 2),
		Size = size,
		BackgroundColor3 = color,
	}, parent)
	Ui.round(instance, 0.22, 3)
	Ui.gloss(instance, 0.22)
	local scale = Ui.make("UIScale", {}, instance)
	local function resize(to: number, seconds: number, style: Enum.EasingStyle)
		Ui.tween(scale, seconds, style, { Scale = to })
	end
	instance.MouseEnter:Connect(function()
		resize(1.05, 0.12, Enum.EasingStyle.Quad)
	end)
	instance.MouseLeave:Connect(function()
		resize(1, 0.12, Enum.EasingStyle.Quad)
	end)
	instance.MouseButton1Down:Connect(function()
		Sound.play("click")
		resize(0.9, 0.06, Enum.EasingStyle.Quad)
	end)
	instance.MouseButton1Up:Connect(function()
		resize(1, 0.35, Enum.EasingStyle.Elastic)
	end)
	return instance
end

-- Un modello 3D dentro l'interfaccia, e la funzione che lo fa girare di un passo.
function Ui.icon(parent: Instance, pieces: { Artifacts.Piece }, mark: number?): (ViewportFrame, () -> ())
	local viewport = Ui.make("ViewportFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Ambient = Color3.fromHex("C8C8D8"),
		LightColor = Ui.WHITE,
		LightDirection = Vector3.new(-1, -2, -1.5),
	}, parent)
	local model = build(pieces, CFrame.identity, 1, mark)
	model.Parent = viewport
	local camera = Ui.make("Camera", { FieldOfView = 30 }, viewport)
	viewport.CurrentCamera = camera
	local frame, size = model:GetBoundingBox()
	local distance = size.Magnitude * 1.75
	local angle = 0.5
	local function turn()
		angle += 0.02
		local from = frame.Position + CFrame.Angles(0, angle, 0):VectorToWorldSpace(Vector3.new(0, 0.35, 1)) * distance
		camera.CFrame = CFrame.lookAt(from, frame.Position)
	end
	turn()
	return viewport, turn
end

-- Un reperto in una casella: modello in alto, nome sotto con il colore della sua rarità.
function Ui.find(cell: Instance, key: string, size: number, mark: number, nameY: number)
	Ui.icon(cell, Artifacts.finds[key].parts, mark).Size = UDim2.fromScale(1, nameY)
	local name = Ui.text(cell, 0.03, nameY, 0.94, 0.3)
	name.Text = Artifacts.finds[key].name
	name.TextColor3 = Color3.fromHex(Rules.color(size, mark))
end

Ui.gui = Ui.make("ScreenGui", {
	Name = "Hud",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
}) :: ScreenGui

local openPanel: GuiObject?

function Ui.isPanelOpen(): boolean
	return openPanel ~= nil
end

-- Una finestra sola alla volta. Il fondo scuro ferma i tocchi verso ciò che sta dietro.
-- La X chiama `onClose` se c'è, altrimenti chiude.
function Ui.panel(name: string, title: string, onClose: (() -> ())?): (Frame, () -> ())
	if openPanel then
		openPanel:Destroy()
	end
	local shade: TextButton = Ui.make("TextButton", {
		Name = name,
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromScale(-0.5, -0.5), -- il doppio dello schermo: copre anche i bordi fuori dall'area sicura
		Size = UDim2.fromScale(2, 2),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		ZIndex = 20,
	}, Ui.gui)
	openPanel = shade
	local function close()
		shade:Destroy()
		if openPanel == shade then
			openPanel = nil
		end
	end
	local panel: Frame = Ui.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.42, 0.47),
		BackgroundColor3 = Ui.DARK,
	}, shade)
	Ui.round(panel, 0.04, 5)
	Ui.make("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromHex("8D6BFF"), Color3.fromHex("4B2FB8")),
	}, panel)
	panel.BackgroundColor3 = Ui.WHITE
	local head = Ui.make("Frame", {
		Position = UDim2.fromScale(0.012, 0.018),
		Size = UDim2.fromScale(0.976, 0.105),
		BackgroundColor3 = Ui.PINK,
	}, panel)
	Ui.round(head, 0.3, 2)
	Ui.gloss(head, 0.3)
	Ui.title(panel, 0.1, 0.03, 0.8, 0.085).Text = title
	local cross = Ui.button(panel, "Close", UDim2.fromScale(0.915, 0.01), UDim2.fromScale(0.08, 0.125), Ui.RED)
	Ui.title(cross, 0.1, 0.16, 0.8, 0.68).Text = "X"
	Ui.pop(panel, 0.6, 0.3)
	cross.Activated:Connect(function()
		(onClose or close)()
	end)
	return panel, close
end

Ui.gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

return Ui
