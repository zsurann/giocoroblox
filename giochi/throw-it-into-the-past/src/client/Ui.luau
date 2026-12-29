--!strict
-- I mattoni dell'interfaccia. Tutto è in proporzione allo schermo: telefono, tablet e PC.

local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Icons = require(script.Parent.Icons)
local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local build, creature = Builder.build, Builder.creature

local Ui = {
	WHITE = Color3.new(1, 1, 1),
	DARK = Color3.fromHex("1B1433"),
	GREEN = Color3.fromHex("51EE22"),
	GREY = Color3.fromHex("7F86E6"),
	GOLD = Color3.fromHex("FFCF08"),
	PURPLE = Color3.fromHex("A945FF"),
	BLUE = Color3.fromHex("0BBEFF"),
	PINK = Color3.fromHex("FF3487"),
	RED = Color3.fromHex("FF3B3B"),
	ORANGE = Color3.fromHex("FF8A1F"),
	LIME = Color3.fromHex("7CFF6B"),
	TEAL = Color3.fromHex("00DEBC"),
	NIGHT = Color3.fromHex("221C55"), -- il fondo delle finestre
	SLATE = Color3.fromHex("5543C9"), -- le righe sopra il fondo
}

-- Chi ha chiesto meno movimento non vede dondolii, raggi e piogge.
function Ui.phone(): boolean
	return UserInputService.TouchEnabled and GuiService.ViewportDisplaySize == Enum.DisplaySize.Small
end

function Ui.calm(): boolean
	return GuiService.ReducedMotionEnabled
end

-- Si sta usando un controller o un telecomando (console, TV, oppure PC e telefono con il controller attaccato).
function Ui.pad(): boolean
	local input = UserInputService.PreferredInput
	return input ~= Enum.PreferredInput.KeyboardAndMouse and input ~= Enum.PreferredInput.Touch
end

-- Si vede davvero: lui e tutto ciò che lo contiene.
function Ui.seen(item: GuiObject): boolean
	local up: Instance? = item
	while up and up:IsA("GuiObject") do
		if not up.Visible then
			return false
		end
		up = up.Parent
	end
	return up ~= nil and up:IsA("LayerCollector") and up:IsDescendantOf(game)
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

function Ui.trailResetNotice(panel: Instance, x: number, y: number, w: number, h: number)
	local notice = Ui.text(panel, x, y, w, h)
	notice.Name = "TrailReset"
	notice.TextColor3 = Ui.GOLD
	notice.Text = "❌ Cash trails   ✅ Pass and season trails"
end

-- Le parole grosse: un carattere da fumetto con bordo spesso e sfumatura.
function Ui.title(parent: Instance, x: number, y: number, w: number, h: number): TextLabel
	local label = Ui.text(parent, x, y, w, h)
	label.Font = Enum.Font.LuckiestGuy
	Ui.thickness(label:FindFirstChildOfClass("UIStroke") :: UIStroke, 2.8)
	Ui.make("UIShadow", { -- l'ombra piena sotto le lettere le stacca dal fondo
		Mode = Enum.ApplyShadowMode.Text,
		Color = Ui.DARK,
		Offset = UDim2.fromScale(0, 0.07),
	}, label)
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

-- L'onda di un tocco: il bordo si stacca dal tasto e svanisce.
function Ui.wave(target: GuiObject, color: Color3)
	if Ui.calm() then
		return
	end
	local ring = Ui.make("Frame", {
		Name = "Wave",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
	}, target)
	local corner = target:FindFirstChildOfClass("UICorner")
	if corner then
		corner:Clone().Parent = ring
	end
	local line = Ui.make("UIStroke", { Color = color, Transparency = 0.15 }, ring)
	Ui.thickness(line, 4)
	Ui.tween(ring, 0.4, Enum.EasingStyle.Quart, { Size = UDim2.new(1.12, 14, 1.12, 14) })
	Ui.tween(line, 0.4, Enum.EasingStyle.Quad, { Transparency = 1 })
	task.delay(0.42, ring.Destroy, ring)
end

-- Una conquista: coriandoli di luce schizzano dall'elemento, girano e cadono.
function Ui.sparks(target: GuiObject, color: Color3)
	Ui.wave(target, color:Lerp(Ui.WHITE, 0.4))
	if Ui.calm() or not Ui.seen(target) then
		return
	end
	for index = 1, 12 do
		local bit = Ui.make("Frame", {
			Name = "Spark",
			BackgroundColor3 = if index % 3 == 0 then Ui.WHITE else color,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.13, 0.13),
			Rotation = index * 40,
			ZIndex = 6,
		}, target)
		Ui.make("UIAspectRatioConstraint", {}, bit)
		Ui.make("UICorner", { CornerRadius = UDim.new(0.25, 0) }, bit)
		local angle, far = index / 12 * math.pi * 2, 0.75 + index % 3 * 0.22
		local x, y = 0.5 + math.cos(angle) * far, 0.5 + math.sin(angle) * far
		Ui.tween(bit, 0.35, Enum.EasingStyle.Quart, { Position = UDim2.fromScale(x, y), Rotation = index * 40 + 200 })
		task.delay(0.3, function()
			if bit.Parent then
				TweenService:Create(bit, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Position = UDim2.fromScale(x, y + 0.7),
					Rotation = index * 40 + 420,
					BackgroundTransparency = 1,
				}):Play()
			end
		end)
		task.delay(0.8, bit.Destroy, bit)
	end
end

-- Il contenuto entra a cascata, dall'alto in basso e da sinistra a destra.
function Ui.cascade(parent: GuiObject)
	if Ui.calm() then
		return
	end
	for _, item in parent:GetChildren() do
		if item:IsA("GuiObject") and item.Visible and not item:GetAttribute("Still") then
			local scale = item:FindFirstChildOfClass("UIScale") or Ui.make("UIScale", {}, item)
			scale.Scale = 0.8
			local wait = math.clamp(item.Position.Y.Scale, 0, 1) * 0.16 + math.clamp(item.Position.X.Scale, 0, 1) * 0.08
			TweenService:Create(
				scale,
				TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, wait),
				{ Scale = 1 }
			):Play()
		end
	end
end

-- I titoli dei film: le lettere entrano una alla volta. Da dove parte ognuna: grandezza, distanza dalle altre, altezza, giri in gradi.
type Entrance = { scale: number, spread: number, rise: number, turn: number, gap: number }
local ENTRANCES: { [string]: Entrance } = {
	drop = { scale = 0.3, spread = 1, rise = -0.9, turn = 26, gap = 0.035 }, -- piovono dall'alto
	slam = { scale = 2.3, spread = 1.3, rise = 0, turn = 9, gap = 0.02 }, -- si schiantano sullo schermo
	unfold = { scale = 0.5, spread = 0.2, rise = 0, turn = 0, gap = 0.015 }, -- si aprono dal centro
}
-- La frase nella lingua di chi gioca. Roblox traduce da solo ogni scritta intera (src/lingue): serve solo a chi la spezza.
local texts = LocalizationService:FindFirstChildOfClass("LocalizationTable")
local translator: Translator? = nil
if texts then
	pcall(function()
		translator = texts:GetTranslator(LocalizationService.RobloxLocaleId)
	end)
end
function Ui.translate(words: string): string
	if not translator then
		return words
	end
	local ok, done = pcall(translator.Translate, translator, game, words)
	return if ok and done ~= "" then done else words
end

local entering: { [TextLabel]: () -> () } = setmetatable({}, { __mode = "k" }) :: any
local LONGEST = 28 -- oltre, le lettere sono troppo piccole per vederle entrare
function Ui.letters(label: TextLabel, style: string)
	local stop = entering[label]
	if stop then
		stop()
	end
	local message, way = Ui.translate(label.Text), ENTRANCES[style]
	local old = label:FindFirstChildOfClass("UIScale")
	if old then
		old.Scale = 1
	end
	local signs: { { text: string, center: number, wide: number } } = {}
	local free = Vector2.new(1e5, 1e5)
	for first, last in utf8.graphemes(message) do
		local wide = TextService:GetTextSize(string.sub(message, first, last), 100, label.Font, free).X
		local before = TextService:GetTextSize(string.sub(message, 1, last), 100, label.Font, free).X
		table.insert(signs, { text = string.sub(message, first, last), center = before - wide / 2, wide = wide })
	end
	local box, total = label.AbsoluteSize, TextService:GetTextSize(message, 100, label.Font, free).X
	local size = math.min(100, box.Y, box.X / math.max(total, 1) * 100) -- la stessa che sceglie TextScaled
	-- Arabo, hindi, thai e simili legano le lettere fra loro: staccate non si leggono.
	if
		Ui.calm()
		or string.find(message, "[\216-\219\224\225]")
		or #signs > LONGEST
		or total == 0
		or size < math.max(box.Y * 0.55, 1)
	then -- va a capo o non c'è posto
		Ui.pop(label, 1.7, 0.35)
		return
	end
	local host: Frame = Ui.make("Frame", {
		Name = "Letters",
		BackgroundTransparency = 1,
		AnchorPoint = label.AnchorPoint,
		Position = label.Position,
		Size = label.Size,
		Rotation = label.Rotation,
		ZIndex = label.ZIndex,
	}, label.Parent)
	local connections: { RBXScriptConnection } = {}
	local function finish()
		if entering[label] == finish then
			entering[label] = nil
		end
		for _, connection in connections do
			connection:Disconnect()
		end
		host:Destroy()
		label.MaxVisibleGraphemes = -1
	end
	entering[label] = finish
	for _, change in { "Text", "Visible" } do -- la scritta è già un'altra
		table.insert(connections, label:GetPropertyChangedSignal(change):Connect(finish))
	end
	table.insert(connections, label.Destroying:Connect(finish))
	local gap = math.min(way.gap, 0.4 / #signs)
	local seconds = 0.38
	for index, sign in signs do
		if sign.text == " " then
			continue
		end
		local letter = label:Clone()
		local scale = letter:FindFirstChildOfClass("UIScale") or Ui.make("UIScale", {}, letter)
		scale.Scale = 0
		local x = (sign.center - total / 2) * size / 100 / box.X
		letter.AnchorPoint = Vector2.new(0.5, 0.5)
		letter.AutoLocalize = false
		letter.TextScaled, letter.TextSize, letter.Text = false, size, sign.text
		letter.TextXAlignment = Enum.TextXAlignment.Center
		letter.Size = UDim2.fromScale(sign.wide * size / 100 / box.X * 2, 1)
		letter.Position = UDim2.fromScale(0.5 + x * way.spread, 0.5 + way.rise)
		letter.Rotation = if index % 2 == 0 then way.turn else -way.turn
		letter.Visible = true
		letter.Parent = host
		local from = if style == "unfold" then math.abs(index - (#signs + 1) / 2) else index - 1
		task.delay(from * gap, function()
			if host.Parent then
				scale.Scale = way.scale
				Ui.tween(scale, seconds, Enum.EasingStyle.Back, { Scale = 1 })
				Ui.tween(letter, seconds, Enum.EasingStyle.Back, {
					Position = UDim2.fromScale(0.5 + x, 0.5),
					Rotation = 0,
				})
			end
		end)
	end
	label.MaxVisibleGraphemes = 0 -- quella vera aspetta nascosta e prende il posto alla fine
	task.delay(#signs * gap + seconds + 0.05, function()
		if entering[label] == finish then
			finish()
		end
	end)
end

-- Sfumatura dall'alto in basso: moltiplica BackgroundColor3, che resta libero di cambiare.
function Ui.ramp(target: GuiObject): UIGradient
	return Ui.make("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Ui.WHITE),
			ColorSequenceKeypoint.new(0.47, Color3.fromHex("FFFAFF")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("C5B5F8")),
		}),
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
	Ui.rim(fill)
	local label = Ui.text(track, 0.04, 0.08, 0.92, 0.84)
	return function(share, words)
		fill.Visible = share > 0
		fill.Size = UDim2.fromScale(math.clamp(share, 0, 1), 1)
		label.Text = words or ""
	end
end

-- Sostituisce un simbolo isolato mantenendo dimensioni e interazioni della sua etichetta.
-- Quando lo stato cambia (prezzo, spunta, volume) riutilizza la stessa immagine.
local symbols = {
	["X"] = "icon_close",
	["✔"] = "icon_check",
	["!"] = "icon_alert",
	["+"] = "icon_plus",
	["−"] = "icon_minus",
	["▶"] = "icon_next",
	["◀"] = "icon_next",
	["▲"] = "icon_up",
	["▼"] = "icon_up",
	["★"] = "icon_star",
	["◆"] = "icon_shard",
	["$"] = "icon_golden",
}
function Ui.symbol(label: TextLabel, words: string, icon: string?): ImageLabel?
	local name = icon or symbols[words]
	local picture = label:FindFirstChild("Symbol") :: ImageLabel?
	if not name then
		if picture then
			picture.Visible = false
		end
		label.Text = words
		return nil
	end
	label.Text = ""
	local image: ImageLabel = picture
		or Ui.make("ImageLabel", {
			Name = "Symbol",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = label.ZIndex,
		}, label)
	if not Icons.draw(image, name) then
		image.Visible = false
		label.Text = words
		return nil
	end
	image.Rotation = if words == "◀" or words == "▼" then 180 else 0
	image.Visible = true
	return image
end

-- Il bollino rosso: qui c'è qualcosa di nuovo. La funzione lo scrive, o lo toglie con "".
function Ui.badge(parent: Instance): (string) -> ()
	local dot = Ui.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.91, 0.085),
		Size = UDim2.fromScale(0.4, 0.4),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = Ui.RED,
		Visible = false,
		ZIndex = 4,
	}, parent)
	Ui.round(dot, 0.35, 2)
	local label = Ui.text(dot, 0.08, 0.1, 0.84, 0.8)
	return function(words)
		if words ~= "" and (not dot.Visible or label:GetAttribute("Badge") ~= words) then
			dot.Visible = true
			dot.Size = UDim2.fromScale(if #words > 1 then 0.47 else 0.31, 0.31)
			Ui.pop(dot, 0.2)
		end
		dot.Visible = words ~= ""
		label:SetAttribute("Badge", words)
		Ui.symbol(label, words)
	end
end

-- Il filo chiaro appena dentro il bordo scuro: dà spessore al tasto.
function Ui.rim(target: GuiObject)
	local stroke = outline(target, 1.5, Ui.WHITE, true)
	stroke.Name = "Rim"
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	stroke.Transparency = 0.36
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
			NumberSequenceKeypoint.new(0.87, 0.74),
			NumberSequenceKeypoint.new(1, 0.74),
		}),
	}, lip)
	local shine = Ui.make("Frame", {
		Name = "Shine",
		BackgroundColor3 = Ui.WHITE,
		Position = UDim2.fromScale(0.04, 0.06),
		Size = UDim2.fromScale(0.92, 0.4),
	}, target)
	Ui.make("UICorner", { CornerRadius = UDim.new(radius * 1.6, 0) }, shine)
	Ui.make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.49, 0.96) }, shine)
end

-- Cornice condivisa da pannelli, menu e selettori. Nessun livello cattura il tocco.
function Ui.surface(target: Frame, accent: Color3)
	target.BackgroundColor3 = Ui.WHITE
	Ui.make("UIGradient", {
		Rotation = 76,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Ui.SLATE:Lerp(accent, 0.28)),
			ColorSequenceKeypoint.new(0.43, Color3.fromHex("372682")),
			ColorSequenceKeypoint.new(1, Ui.NIGHT),
		}),
	}, target)
	local border = outline(target, 2, accent:Lerp(Ui.WHITE, 0.28), true)
	border.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	border.Transparency = 0.15
end

function Ui.field(field: TextBox)
	local rim = outline(field, 2, Ui.BLUE, true)
	rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	rim.Transparency = 0.45
	field.Focused:Connect(function()
		rim.Color = Ui.GOLD
		rim.Transparency = 0
	end)
	field.FocusLost:Connect(function()
		rim.Color = Ui.BLUE
		rim.Transparency = 0.45
	end)
end

function Ui.button(
	parent: Instance,
	name: string,
	position: UDim2,
	size: UDim2,
	color: Color3,
	radius: number?
): TextButton
	local instance = Ui.make("TextButton", {
		Name = name,
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0.5), -- si gonfia e si schiaccia dal centro
		Position = position + UDim2.new(size.X.Scale / 2, size.X.Offset / 2, size.Y.Scale / 2, size.Y.Offset / 2),
		Size = size,
		BackgroundColor3 = color,
	}, parent)
	Ui.round(instance, radius or 0.17, 2.6)
	Ui.rim(instance)
	Ui.gloss(instance, radius or 0.17)
	Ui.ramp(instance)
	local scale = Ui.make("UIScale", {}, instance)
	local rim = instance:FindFirstChild("Rim") :: UIStroke
	local function focus(active: boolean)
		rim.Color = if active then Ui.GOLD else Ui.WHITE
		rim.Transparency = if active then 0 else 0.36
	end
	local down = false -- dito o mouse hanno già dato suono e schiacciata
	local function resize(to: number, seconds: number, style: Enum.EasingStyle)
		if not Ui.calm() then
			Ui.tween(scale, seconds, style, { Scale = to })
		end
	end
	instance.MouseEnter:Connect(function()
		focus(true)
		resize(1.05, 0.12, Enum.EasingStyle.Quad)
	end)
	instance.MouseLeave:Connect(function()
		focus(GuiService.SelectedObject == instance)
		resize(1, 0.12, Enum.EasingStyle.Quad)
	end)
	instance.SelectionGained:Connect(function()
		focus(true)
		Sound.play("tick", 1.9, 0.5)
		resize(1.08, 0.16, Enum.EasingStyle.Back)
	end)
	instance.SelectionLost:Connect(function()
		focus(GuiService.SelectedObject == instance)
		resize(1, 0.12, Enum.EasingStyle.Quad)
	end)
	instance.Activated:Connect(function() -- con il controller arriva solo questo
		if not down and Ui.pad() then
			Sound.play("click")
			Sound.buzz("tap")
			if not Ui.calm() then
				scale.Scale = 0.88
			end
			resize(if GuiService.SelectedObject == instance then 1.08 else 1, 0.35, Enum.EasingStyle.Elastic)
		end
		down = false
	end)
	instance.Activated:Connect(function()
		Ui.wave(instance, Ui.WHITE)
	end)
	instance.MouseButton1Down:Connect(function()
		focus(true)
		down = true
		Sound.play("click")
		resize(0.9, 0.06, Enum.EasingStyle.Quad)
	end)
	instance.MouseButton1Up:Connect(function()
		focus(GuiService.SelectedObject == instance)
		resize(1, 0.35, Enum.EasingStyle.Elastic)
	end)
	return instance
end

-- Un modello 3D nella parte alta di un elemento (`height`), e la funzione che lo fa girare di un passo.
-- Sempre quadrato: in una casella stretta la camera taglierebbe i fianchi.
-- Con `dark` si vede solo la sagoma nera: un reperto ancora da scoprire.
function Ui.icon(parent: Instance, name: string, mark: number?, height: number?, dark: boolean?): (GuiObject, () -> ())
	local share = height or 1
	if Icons.has(name) then
		-- Icona esatta del pack, come PNG: mai il modello 3D, mai l'emoji se la decodifica riesce.
		local label = Ui.make("ImageLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, share / 2),
			Size = UDim2.fromScale(1, share),
			ScaleType = Enum.ScaleType.Fit,
			ImageColor3 = if dark then Color3.new() else Color3.new(1, 1, 1),
		}, parent)
		Ui.make("UIAspectRatioConstraint", {}, label)
		if not Icons.draw(label, name) then
			Ui.text(label, 0, 0, 1, 1).Text = if name == "icon_cash" then "$" else "★"
		end
		return label, function() end
	end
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
	local beast = string.match(name, "^beast:(.+)$") -- non il reperto, ma la creatura che ne è nata
	local model = if beast then creature(beast, CFrame.identity, 1, mark) else build(name, CFrame.identity, 1, mark)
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
	local sky = string.sub(name, 1, 4) == "sky_" -- un fondale: si guarda da dentro
	local flat = sky or string.sub(name, 1, 5) == "icon_" -- le icone hanno un davanti: dondolano, non girano
	if flat then
		distance = (math.max(size.X, size.Y) * 2.1 + size.Z * 0.5) * if sky then 0.86 else 1
	end
	local angle = if flat then 0.3 else 0.5
	local function look()
		local from = CFrame.Angles(0, angle, 0)
			:VectorToWorldSpace(Vector3.new(0, if flat then 0.16 else 0.35, if sky then -1 else 1))
		camera.CFrame = CFrame.lookAt(frame.Position + from * distance, frame.Position)
	end
	look()
	local function turn()
		angle = if flat then 0.35 * math.sin(os.clock() * 2) else angle + 0.02
		look()
	end
	return viewport, turn
end

local STICKERS = {
	["🎒"] = "icon_bag",
	["🐾"] = "icon_pets",
	["👑"] = "icon_crown",
	["🏆"] = "icon_top",
	["⭐"] = "icon_star",
	["💵"] = "icon_cash",
	["🚀"] = "icon_rocket",
	["🎁"] = "icon_gift",
	["🍀"] = "icon_luck",
	["⏳"] = "icon_train",
	["🌈"] = "icon_trail",
	["💪"] = "icon_power",
	["🔒"] = "icon_lock",
	["✔"] = "icon_check",
}

-- Un'icona quadrata, alta `h` volte chi la contiene e libera di sporgere.
-- Prima il PNG esatto del pack (per nome e per emoji), poi il modello 3D
-- per i nomi che non sono icone, e solo alla fine l'emoji.
function Ui.sticker(parent: Instance, name: string, emoji: string, x: number, y: number, h: number): Frame
	local holder: Frame = Ui.make("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(h, h),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		ZIndex = 3,
	}, parent)
	local pack = if Icons.has(name) then name else STICKERS[emoji]
	if pack then
		local image = Ui.make("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 3,
		}, holder)
		if Icons.draw(image, pack) then
			return holder
		end
		image:Destroy()
	end
	if Meshes.models[name] then
		Ui.icon(holder, name)
	else
		Ui.text(holder, 0.08, 0.08, 0.84, 0.84).Text = emoji
	end
	return holder
end

-- Una vetrina che scorre: `pages` schermate di contenuto. I figli si mettono in Scale sull'altezza intera (1 = tutte le pagine).
function Ui.shelf(parent: Instance, position: UDim2, size: UDim2, pages: number): ScrollingFrame
	return Ui.make("ScrollingFrame", {
		Position = position,
		Size = size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, math.max(pages, 1)),
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = Ui.GOLD,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Selectable = false, -- con il controller si scelgono le caselle, e la vetrina le segue
	}, parent)
end

-- Il colore di un reperto: quello della rarità, o `plain` se è comune.
function Ui.rare(size: number, mark: number, plain: Color3): Color3
	return if size > 1 or mark > 1 then Color3.fromHex(Rules.color(size, mark)):Lerp(Ui.DARK, 0.12) else plain
end

-- Un reperto in una casella del colore della sua rarità: modello in alto, nome sotto.
function Ui.find(cell: GuiObject, key: string, size: number, mark: number, nameY: number, nameH: number)
	local relic = string.gsub(key, "^beast:", "")
	local _, era = Rules.parse(relic)
	cell.BackgroundColor3 = Ui.rare(size, mark, Color3.fromHex(Config.eras[era or 1].color):Lerp(Ui.DARK, 0.25))
	if size > 2 or mark > 2 then -- i rari brillano: un alone dietro il modello e il filo del loro colore
		local glow = Ui.make("Frame", {
			BackgroundColor3 = Ui.WHITE,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, nameY / 2 + 0.05),
			Size = UDim2.fromScale(1, 1),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
		}, cell)
		Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, glow)
		Ui.make("UIGradient", {
			Type = Enum.GradientType.Radial,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.25),
				NumberSequenceKeypoint.new(0.6, 0.8),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, glow)
		local rim = cell:FindFirstChild("Rim") :: UIStroke?
		if rim then
			rim.Color, rim.Transparency = Color3.fromHex(Rules.color(size, mark)):Lerp(Ui.WHITE, 0.45), 0
		end
	end
	Ui.icon(cell, key, mark, nameY + 0.1) -- il modello ha un margine: il nome gli sta sopra senza coprirlo
	Ui.text(cell, 0.03, nameY, 0.94, nameH).Text = if relic == key then Meshes.names[key] else Rules.creatureName(relic)
end

Ui.gui = Ui.make("ScreenGui", {
	Name = "Hud",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
}) :: ScreenGui

-- Il tasto da premere, disegnato accanto a ciò che fa: lettera con la tastiera, disegno vero del proprio controller
-- (Xbox o PlayStation lo sceglie Roblox), niente con le dita. `x` e `y` sono il centro, `h` l'altezza rispetto a chi lo contiene.
local caps: { [Frame]: () -> () } = setmetatable({}, { __mode = "k" }) :: any
function Ui.keycap(parent: Instance, x: number, y: number, h: number, pad: Enum.KeyCode, keyboard: string?): Frame
	local cap: Frame = Ui.make("Frame", {
		Name = "Keycap",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(h, h),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = Ui.WHITE,
		ZIndex = 6,
	}, parent)
	Ui.round(cap, 0.25, 2.5)
	local edge = cap:FindFirstChildOfClass("UIStroke") :: UIStroke
	local letter = Ui.text(cap, 0.08, 0.1, 0.84, 0.8)
	local picture: ImageLabel = Ui.make("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.25, 1.25),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
	}, cap)
	local function draw()
		local held = Ui.pad()
		cap.Visible = held
			or keyboard ~= nil and UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
		local image = if held then UserInputService:GetImageForKeyCode(pad) :: any else ""
		picture.Image = image
		letter.Text = if held then string.gsub(string.gsub(pad.Name, "Button", ""), "DPad", "") else keyboard or ""
		letter.Visible = image == ""
		cap.BackgroundTransparency = if image == "" then 0 else 1
		edge.Enabled = image == ""
	end
	caps[cap] = draw
	draw()
	return cap
end
local function redraw()
	for _, draw in caps do
		draw()
	end
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(redraw)
UserInputService.GamepadConnected:Connect(redraw) -- un altro controller, altri disegni

-- Sui televisori i bordi possono restare fuori dall'immagine: ciò che sta agli angoli rientra un po'.
local SAFE = 0.95
function Ui.screen(frame: Frame)
	local function fit()
		local share = if GuiService.ViewportDisplaySize == Enum.DisplaySize.Large then SAFE else 1
		frame.Size, frame.Position = UDim2.fromScale(share, share), UDim2.fromScale((1 - share) / 2, (1 - share) / 2)
	end
	GuiService:GetPropertyChangedSignal("ViewportDisplaySize"):Connect(fit)
	fit()
end

local openPanel: GuiObject?
Ui.onOpen = nil :: (() -> ())? -- si sta aprendo una finestra
Ui.window = nil :: Frame? -- la finestra aperta
Ui.back = nil :: (() -> ())? -- come si chiude
Ui.turnPage = nil :: ((step: number) -> ())? -- pagina prima (-1) o dopo (1), se ne ha
Ui.urgent = nil :: GuiObject? -- il tasto di una richiesta che aspetta risposta

function Ui.isPanelOpen(): boolean
	return openPanel ~= nil
end

local blur = Ui.make("BlurEffect", { Name = "PanelBlur", Size = 0, Enabled = false }, Lighting)

-- Ogni finestra entra a modo suo: da dove, quanto inclinata, quanto grande, e con che passo. Se ne va da dove è venuta.
type Door = { x: number, y: number, turn: number, scale: number, style: Enum.EasingStyle? }
local DOOR: Door = { x = 0, y = 0.12, turn = 0, scale = 0.7 }
local DOORS: { [string]: Door } = {
	BookPanel = { x = -0.3, y = 0.05, turn = -10, scale = 0.75 }, -- un libro sfilato dallo scaffale
	WorkshopPanel = { x = 0, y = -0.5, turn = 0, scale = 1, style = Enum.EasingStyle.Bounce }, -- pesante, cade e rimbalza
	TreePanel = { x = 0, y = 0.24, turn = 0, scale = 0.1 }, -- germoglia da terra
	LiftPanel = { x = 0, y = 0.5, turn = 0, scale = 1, style = Enum.EasingStyle.Quint }, -- sale come la cabina
	VisitPanel = { x = 0, y = 0, turn = -140, scale = 0.05 }, -- esce da un vortice
	RebirthPanel = { x = 0, y = 0, turn = 140, scale = 0.05 },
	PenPanel = { x = -0.3, y = 0.2, turn = 8, scale = 0.6 }, -- salta fuori dal recinto
	MissionsPanel = { x = 0, y = -0.35, turn = 7, scale = 0.85 }, -- un manifesto srotolato
	PlayersPanel = { x = 0.35, y = 0, turn = 6, scale = 0.8 }, -- una mano tesa di lato
	HistoryPanel = { x = 0.35, y = 0, turn = 6, scale = 0.8 },
	DealPanel = { x = 0, y = 0, turn = 0, scale = 0.3 },
	StallPanel = { x = 0, y = 0.4, turn = -6, scale = 0.5 }, -- salta su da dietro il bancone
}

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
		Selectable = false,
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
		Size = if Ui.phone() then UDim2.fromScale(0.46, 0.48) else UDim2.fromScale(0.415, 0.47),
		BackgroundTransparency = 1,
	}, shade)
	Ui.make("UIAspectRatioConstraint", { AspectRatio = 2.35 }, panel) -- su tablet non si allunga
	local scale = Ui.make("UIScale", {}, panel)
	local body = Ui.make("Frame", {
		Position = UDim2.fromScale(0, 0.08),
		Size = UDim2.fromScale(1, 0.92),
		BackgroundColor3 = Ui.NIGHT,
	}, panel)
	Ui.round(body, 0.045, 3)
	Ui.surface(body, color)
	local head = Ui.make("Frame", {
		Position = UDim2.fromScale(-0.03, 0),
		Size = UDim2.fromScale(1.06, 0.15),
		BackgroundColor3 = color,
	}, panel)
	Ui.round(head, 0.09, 3)
	Ui.rim(head)
	Ui.gloss(head, 0.09)
	Ui.ramp(head)
	local sweep = Ui.sweep(head, 0.09)
	local badge = Ui.sticker(head, icon, emoji, 0.042, 0.5, 0.85)
	badge.Rotation = -5
	local words = Ui.title(head, 0.085, 0.13, 0.55, 0.72)
	words.Text = title
	words.TextXAlignment = Enum.TextXAlignment.Left
	local cross = Ui.button(panel, "Close", UDim2.fromScale(0.96, 0), UDim2.fromScale(0.064, 0.15), Ui.RED)
	cross.ZIndex = 3
	Ui.symbol(Ui.title(cross, 0.1, 0.16, 0.8, 0.66), "X")
	cross.SelectionOrder = 1 -- il controller non parte da qui
	Ui.keycap(cross, 1, 0.02, 0.55, Enum.KeyCode.ButtonB)
	panel.SelectionGroup = true -- le frecce non escono dalla finestra
	for _, way in { "Up", "Down", "Left", "Right" } do
		(panel :: any)[`SelectionBehavior{way}`] = Enum.SelectionBehavior.Stop
	end

	local door = DOORS[name] or DOOR
	local away = UDim2.fromScale(0.5 + door.x, 0.5 + door.y)
	local function close()
		if openPanel ~= shade then
			return
		end
		openPanel = nil
		Ui.window, Ui.back, Ui.turnPage = nil, nil, nil
		Ui.tween(shade, 0.14, Enum.EasingStyle.Quad, { BackgroundTransparency = 1 })
		Ui.tween(scale, 0.14, Enum.EasingStyle.Quad, { Scale = 0.05 })
		Ui.tween(panel, 0.14, Enum.EasingStyle.Quad, { Position = away, Rotation = door.turn })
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
		scale.Scale, panel.Position, panel.Rotation = door.scale, away, door.turn
		local style = door.style or Enum.EasingStyle.Back
		Ui.tween(scale, 0.32, style, { Scale = 1 })
		Ui.tween(panel, 0.32, style, { Position = UDim2.fromScale(0.5, 0.5), Rotation = 0 })
		badge.Rotation = -200 -- l'icona arriva per ultima, girando
		local stamp = badge:FindFirstChildOfClass("UIScale") or Ui.make("UIScale", {}, badge)
		stamp.Scale = 0
		task.delay(0.14, function()
			stamp.Scale = 0.2
			Ui.tween(stamp, 0.4, Enum.EasingStyle.Back, { Scale = 1 })
			Ui.tween(badge, 0.4, Enum.EasingStyle.Back, { Rotation = -12 })
		end)
		for _, still in { body, head, cross } do
			still:SetAttribute("Still", true)
		end
		task.defer(Ui.cascade, panel) -- quando chi l'ha aperta l'ha riempita
		task.delay(0.25, sweep)
	end
	Ui.window, Ui.back, Ui.turnPage = panel, onClose or close, nil
	cross.Activated:Connect(function()
		(onClose or close)()
	end)
	return panel, close
end

-- Le linguette di una finestra: L1 e R1 le girano, e i due tasti si vedono ai lati.
function Ui.pager(tabs: { TextButton }, turn: (step: number) -> ())
	Ui.turnPage = turn
	Ui.keycap(tabs[1], 0, 0.02, 0.5, Enum.KeyCode.ButtonL1)
	Ui.keycap(tabs[#tabs], 1, 0.02, 0.5, Enum.KeyCode.ButtonR1)
end

Ui.gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

return Ui
