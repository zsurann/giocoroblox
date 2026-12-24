--!strict
-- I mattoni dell'interfaccia. Tutto è in proporzione allo schermo: telefono, tablet e PC.

local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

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
	ORANGE = Color3.fromHex("FF8A1F"),
	LIME = Color3.fromHex("7CFF6B"),
	NIGHT = Color3.fromHex("241D42"), -- il fondo delle finestre
	SLATE = Color3.fromHex("41376E"), -- le righe sopra il fondo
}

-- Chi ha chiesto meno movimento non vede dondolii, raggi e piogge.
function Ui.calm(): boolean
	return GuiService.ReducedMotionEnabled
end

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

-- Sfumatura dall'alto in basso: moltiplica BackgroundColor3, che resta libero di cambiare.
function Ui.ramp(target: GuiObject): UIGradient
	return Ui.make("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Ui.WHITE, Color3.fromHex("D3C6E6")),
	}, target)
end

-- Un riflesso che attraversa l'elemento a ogni chiamata. Restituisce la funzione che lo fa passare.
function Ui.sweep(target: GuiObject, radius: number): () -> ()
	local band = Ui.make("Frame", {
		BackgroundColor3 = Ui.WHITE,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	}, target)
	Ui.make("UICorner", { CornerRadius = UDim.new(radius, 0) }, band)
	local gradient = Ui.make("UIGradient", {
		Rotation = 20,
		Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.5, 0.35),
			NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, band)
	return function()
		gradient.Offset = Vector2.new(-1, 0)
		Ui.tween(gradient, 0.8, Enum.EasingStyle.Quad, { Offset = Vector2.new(1, 0) })
	end
end

-- Barra di avanzamento: la funzione restituita la riempie (da 0 a 1) e ci scrive sopra.
function Ui.bar(parent: Instance, x: number, y: number, w: number, h: number, color: Color3): (number, string?) -> ()
	local track = Ui.make("Frame", {
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		BackgroundColor3 = Color3.fromHex("0C0918"),
	}, parent)
	Ui.round(track, 0.5, 2)
	local fill = Ui.make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = color }, track)
	Ui.round(fill, 0.5)
	Ui.ramp(fill)
	local label = Ui.text(track, 0.04, 0.08, 0.92, 0.84)
	return function(share, words)
		fill.Visible = share > 0
		fill.Size = UDim2.fromScale(math.clamp(share, 0.06, 1), 1) -- sotto il 6% gli angoli tondi si rompono
		label.Text = words or ""
	end
end

-- Il bollino rosso: qui c'è qualcosa di nuovo. La funzione lo scrive, o lo toglie con "".
function Ui.badge(parent: Instance): (string) -> ()
	local dot = Ui.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.95, 0.06),
		Size = UDim2.fromScale(0.4, 0.4),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = Ui.RED,
		Visible = false,
		ZIndex = 4,
	}, parent)
	Ui.round(dot, 0.35, 2)
	local label = Ui.text(dot, 0.08, 0.1, 0.84, 0.8)
	return function(words)
		if words ~= "" and label.Text ~= words then
			dot.Visible = true
			dot.Size = UDim2.fromScale(if #words > 1 then 0.56 else 0.4, 0.4)
			Ui.pop(dot, 0.2)
		end
		dot.Visible = words ~= ""
		label.Text = words
	end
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
	Ui.round(instance, 0.2, 3)
	Ui.gloss(instance, 0.2)
	Ui.ramp(instance)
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

-- Un modello 3D nella parte alta di un elemento (`height`), e la funzione che lo fa girare di un passo.
-- Sempre quadrato: in una casella stretta la camera taglierebbe i fianchi.
-- Con `dark` si vede solo la sagoma nera: un reperto ancora da scoprire.
function Ui.icon(
	parent: Instance,
	name: string,
	mark: number?,
	height: number?,
	dark: boolean?
): (ViewportFrame, () -> ())
	local share = height or 1
	local viewport = Ui.make("ViewportFrame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, share / 2),
		Size = UDim2.fromScale(1, share),
		Ambient = Color3.fromHex("C8C8D8"),
		LightColor = Ui.WHITE,
		LightDirection = Vector3.new(-1, -2, -1.5),
	}, parent)
	Ui.make("UIAspectRatioConstraint", {}, viewport)
	local model = build(name, CFrame.identity, 1, mark)
	if dark then
		viewport.Ambient, viewport.LightColor = Color3.new(), Color3.new()
		for _, part in model:GetChildren() :: { any } do
			part.Color, part.Material, part.Reflectance = Color3.new(), Enum.Material.SmoothPlastic, 0
			part.Transparency = if part.Transparency > 0 then 0.7 else 0
		end
	end
	model.Parent = viewport
	viewport:SetAttribute("Model", name)
	viewport:SetAttribute("Mark", if dark then 0 else mark or 1)
	local camera = Ui.make("Camera", { FieldOfView = 30 }, viewport)
	viewport.CurrentCamera = camera
	local frame, size = model:GetBoundingBox()
	-- la camera guarda un po' dall'alto: il modello riempie la casella da ogni lato, largo o alto che sia
	local wide = math.max(size.X, size.Z)
	local distance = math.max(wide, size.Y * 0.95 + wide * 0.33) * 1.72 + wide * 0.4
	local flat = string.sub(name, 1, 5) == "icon_" -- le icone hanno un davanti: dondolano, non girano
	if flat then
		distance = math.max(size.X, size.Y) * 2.1 + size.Z * 0.5
	end
	local angle = if flat then 0.3 else 0.5
	local function look()
		local from = CFrame.Angles(0, angle, 0):VectorToWorldSpace(Vector3.new(0, if flat then 0.16 else 0.35, 1))
		camera.CFrame = CFrame.lookAt(frame.Position + from * distance, frame.Position)
	end
	look()
	local function turn()
		angle = if flat then 0.35 * math.sin(os.clock() * 2) else angle + 0.02
		look()
	end
	return viewport, turn
end

-- Un'icona 3D quadrata, alta `h` volte chi la contiene e libera di sporgere. Finché il modello non c'è, un'emoji.
function Ui.sticker(parent: Instance, name: string, emoji: string, x: number, y: number, h: number): Frame
	local holder: Frame = Ui.make("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(h, h),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		ZIndex = 3,
	}, parent)
	if Meshes.models[name] then
		Ui.icon(holder, name)
	else
		Ui.text(holder, 0.08, 0.08, 0.84, 0.84).Text = emoji
	end
	return holder
end

-- Il colore di un reperto: quello della rarità, o `plain` se è comune.
function Ui.rare(size: number, mark: number, plain: Color3): Color3
	return if size > 1 or mark > 1 then Color3.fromHex(Rules.color(size, mark)):Lerp(Ui.DARK, 0.12) else plain
end

-- Un reperto in una casella del colore della sua rarità: modello in alto, nome sotto.
function Ui.find(cell: GuiObject, key: string, size: number, mark: number, nameY: number, nameH: number)
	local _, era = Rules.parse(key)
	cell.BackgroundColor3 = Ui.rare(size, mark, Color3.fromHex(Config.eras[era or 1].color):Lerp(Ui.DARK, 0.25))
	Ui.icon(cell, key, mark, nameY + 0.1) -- il modello ha un margine: il nome gli sta sopra senza coprirlo
	Ui.text(cell, 0.03, nameY, 0.94, nameH).Text = Meshes.names[key]
end

Ui.gui = Ui.make("ScreenGui", {
	Name = "Hud",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
}) :: ScreenGui

local openPanel: GuiObject?
Ui.onOpen = nil :: (() -> ())? -- si sta aprendo una finestra

function Ui.isPanelOpen(): boolean
	return openPanel ~= nil
end

local blur = Ui.make("BlurEffect", { Name = "PanelBlur", Size = 0, Enabled = false }, Lighting)

-- Una finestra sola alla volta: testata spessa con l'icona che sporge, corpo scuro, mondo sfocato dietro.
-- Il fondo scuro ferma i tocchi verso ciò che sta dietro. La X chiama `onClose` se c'è, altrimenti chiude.
-- Il contenuto sta tra 0.17 e 0.97 in altezza.
function Ui.panel(
	name: string,
	title: string,
	color: Color3,
	icon: string,
	emoji: string,
	onClose: (() -> ())?
): (Frame, () -> ())
	local first = openPanel == nil
	if openPanel then
		openPanel:Destroy()
	end
	if Ui.onOpen then
		Ui.onOpen()
	end
	local shade: TextButton = Ui.make("TextButton", {
		Name = name,
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromScale(-0.5, -0.5), -- il doppio dello schermo: copre anche i bordi fuori dall'area sicura
		Size = UDim2.fromScale(2, 2),
		BackgroundColor3 = Color3.fromHex("07040F"),
		BackgroundTransparency = if first then 1 else 0.45,
		ZIndex = 20,
	}, Ui.gui)
	openPanel = shade
	local panel: Frame = Ui.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.415, 0.47),
		BackgroundTransparency = 1,
	}, shade)
	Ui.make("UIAspectRatioConstraint", { AspectRatio = 2.35 }, panel) -- su tablet non si allunga
	local scale = Ui.make("UIScale", {}, panel)
	local body = Ui.make("Frame", {
		Position = UDim2.fromScale(0, 0.08),
		Size = UDim2.fromScale(1, 0.92),
		BackgroundColor3 = Ui.NIGHT,
	}, panel)
	Ui.round(body, 0.04, 4)
	local head = Ui.make("Frame", {
		Position = UDim2.fromScale(-0.014, 0),
		Size = UDim2.fromScale(1.028, 0.145),
		BackgroundColor3 = color,
	}, panel)
	Ui.round(head, 0.22, 4)
	Ui.gloss(head, 0.22)
	Ui.ramp(head)
	local sweep = Ui.sweep(head, 0.22)
	Ui.sticker(head, icon, emoji, 0.035, 0.42, 1.75).Rotation = -12
	local words = Ui.title(head, 0.085, 0.13, 0.55, 0.72)
	words.Text = title
	words.TextXAlignment = Enum.TextXAlignment.Left
	local cross = Ui.button(panel, "Close", UDim2.fromScale(0.935, -0.012), UDim2.fromScale(0.07, 0.165), Ui.RED)
	cross.ZIndex = 3
	Ui.title(cross, 0.1, 0.16, 0.8, 0.66).Text = "X"

	local function close()
		if openPanel ~= shade then
			return
		end
		openPanel = nil
		Ui.tween(shade, 0.14, Enum.EasingStyle.Quad, { BackgroundTransparency = 1 })
		Ui.tween(scale, 0.14, Enum.EasingStyle.Quad, { Scale = 0.05 })
		Ui.tween(panel, 0.14, Enum.EasingStyle.Quad, { Position = UDim2.fromScale(0.5, 0.56) })
		task.delay(0.13, shade.Destroy, shade)
		Ui.tween(blur, 0.14, Enum.EasingStyle.Quad, { Size = 0 })
		task.delay(0.15, function()
			blur.Enabled = openPanel ~= nil
		end)
	end
	blur.Enabled = true
	Ui.tween(blur, 0.25, Enum.EasingStyle.Quad, { Size = 14 })
	Ui.tween(shade, 0.2, Enum.EasingStyle.Quad, { BackgroundTransparency = 0.45 })
	if not Ui.calm() then
		scale.Scale = 0.7
		panel.Position = UDim2.fromScale(0.5, 0.6)
		Ui.tween(scale, 0.32, Enum.EasingStyle.Back, { Scale = 1 })
		Ui.tween(panel, 0.32, Enum.EasingStyle.Back, { Position = UDim2.fromScale(0.5, 0.5) })
		task.delay(0.25, sweep)
	end
	cross.Activated:Connect(function()
		(onClose or close)()
	end)
	return panel, close
end

Ui.gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

return Ui
