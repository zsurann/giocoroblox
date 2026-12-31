--!strict
-- I mattoni dell'interfaccia. Tutto è in proporzione allo schermo: telefono, tablet e PC.

local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Skin = require(script.Parent.Skin)
local Sound = require(script.Parent.Sound)
local Icons = require(script.Parent.Icons)
local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local build, creature = Builder.build, Builder.creature

-- Le immagini disegnate apposta (lavoro in art/ui). I fregi sono grigi: il colore lo dà ImageColor3.
local art: { [string]: string } = {
	drip = "rbxassetid://99097975081598",
	rays = "rbxassetid://90753586277320",
	sand = "rbxassetid://121541049254409",
	hero_shop = "rbxassetid://110730482737598",
	hero_vip = "rbxassetid://78937174625491",
	hero_season = "rbxassetid://105795286223727",
	hero_season_dec = "rbxassetid://131149533242100",
	hero_season_jan = "rbxassetid://125337453939130",
}
local SAND_GRAIN = Color3.fromHex("FFE08A") -- la sabbia del tempo che gocciola
local ROBUX = utf8.char(0xE002) -- il segno dei Robux nei caratteri di Roblox

-- Il più caldo e acceso è l'arancio di THROW (con l'oro dei premi pronti): gli altri stanno un gradino sotto (lavoro/COLORE.md).
local Ui = {
	WHITE = Color3.new(1, 1, 1),
	DARK = Color3.fromHex("1B1433"),
	GREEN = Color3.fromHex("35C92B"),
	GREY = Color3.fromHex("5C62B5"),
	GOLD = Color3.fromHex("FFCF08"),
	PURPLE = Color3.fromHex("8B3FE0"),
	BLUE = Color3.fromHex("1C8FE3"),
	PINK = Color3.fromHex("DB3A86"),
	RED = Color3.fromHex("E5383B"),
	ORANGE = Color3.fromHex("FF9A1A"),
	LIME = Color3.fromHex("7CFF6B"),
	TEAL = Color3.fromHex("0FA899"),
	NIGHT = Color3.fromHex("241D4F"), -- il fondo delle finestre
	SLATE = Color3.fromHex("453A94"), -- le righe sopra il fondo
}

-- Uno schermo basso, da telefono: tasti più grandi in proporzione.
function Ui.phone(): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and camera.ViewportSize.Y < 520
end

-- Anche la camera può essere sostituita durante il caricamento o al rientro in gioco.
local function watchViewport(refresh: () -> ())
	local connection: RBXScriptConnection?
	local function bind()
		if connection then
			connection:Disconnect()
			connection = nil
		end
		local camera = workspace.CurrentCamera
		if camera then
			connection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
			refresh()
		end
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bind)
	bind()
	if not workspace.CurrentCamera then
		refresh()
	end
end

function Ui.fit(place: (phone: boolean) -> ())
	watchViewport(function()
		place(Ui.phone())
	end)
end

-- Chi ha chiesto meno movimento non vede dondolii, raggi e piogge.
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
-- Bordi e angoli sono uguali ovunque: 3 e 12 pixel su uno schermo alto 720.
local EDGE, CORNER = 1.75, 7
local strokes: { [UIStroke]: number } = setmetatable({}, { __mode = "k" }) :: any
local corners: { [UICorner]: boolean } = setmetatable({}, { __mode = "k" }) :: any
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
watchViewport(function()
	local scale = unit()
	for stroke, thickness in strokes do
		stroke.Thickness = thickness * scale
	end
	for corner in corners do
		corner.CornerRadius = UDim.new(0, CORNER * scale)
	end
end)

function Ui.thickness(stroke: UIStroke, thickness: number)
	strokes[stroke] = thickness
	stroke.Thickness = thickness * unit()
end

-- Da 0.45 in su è un tondo o una pillola; sotto, l'angolo di tutti.
local function bend(target: GuiObject, radius: number)
	local corner = Ui.make("UICorner", { CornerRadius = UDim.new(radius, 0) }, target)
	if radius < 0.45 then
		corner.CornerRadius = UDim.new(0, CORNER * unit())
		corners[corner] = true
	end
end

local function edge(target: GuiObject, radius: number, stroke: number?)
	bend(target, radius)
	if stroke then
		outline(target, math.min(stroke, EDGE), nil, true)
	end
end

-- Un riquadro pieno col bordo è una piastra 3D; tondi, pillole e fondi trasparenti restano lisci.
function Ui.round(target: GuiObject, radius: number, stroke: number?)
	edge(target, radius, stroke)
	if stroke and radius < 0.45 and target:IsA("Frame") then
		Skin.back(target, "piastra", 0.8, true)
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
	outline(label, EDGE)
	return label
end

function Ui.trailResetNotice(panel: Instance, x: number, y: number, w: number, h: number)
	local notice = Ui.text(panel, x, y, w, h)
	notice.Name = "TrailReset"
	notice.TextColor3 = Ui.GOLD
	notice.Text = "❌ Cash trails   ✅ Pass and season trails"
end

-- Le parole grosse: lo stesso carattere, con il bordo un po' più spesso.
function Ui.title(parent: Instance, x: number, y: number, w: number, h: number): TextLabel
	local label = Ui.text(parent, x, y, w, h)
	Ui.thickness(label:FindFirstChildOfClass("UIStroke") :: UIStroke, 2.2)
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
-- Anche una scritta di più righe: si traduce una riga alla volta.
function Ui.lines(words: string): string
	return (string.gsub(words, "[^\n]+", Ui.translate))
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

-- Un'ombra leggera verso il basso: moltiplica BackgroundColor3, che resta libero di cambiare.
function Ui.ramp(target: GuiObject): UIGradient
	local ramp = Ui.make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Ui.WHITE, Color3.fromHex("E4E1F2")) })
	Skin.flat(ramp)
	ramp.Parent = target
	return ramp
end

-- Un riflesso che attraversa l'elemento a ogni chiamata. Restituisce la funzione che lo fa passare.
function Ui.sweep(target: GuiObject, radius: number): () -> ()
	local band = Ui.make("Frame", {
		BackgroundColor3 = Ui.WHITE,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	}, target)
	bend(band, radius)
	local gradient = Ui.make("UIGradient", {
		Rotation = 20,
		Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.5, 0.6),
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
	edge(track, 0.5, 2)
	Skin.back(track, "tubo", 0.8)
	local fill = Ui.make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = color }, track)
	Ui.round(fill, 0.5)
	Skin.back(fill, "liquido", 0.8, true)
	Skin.whenReady(function()
		Skin.put(track, "riflesso", 1, 0.8)
	end)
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

-- Il bollino rosso, piccolo e nell'angolo: qui c'è qualcosa di nuovo. La funzione ci scrive un numero, lascia un punto solo con "!", o lo toglie con "".
function Ui.badge(parent: Instance): (string) -> ()
	local dot = Ui.make("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.92, 0.09),
		Size = UDim2.fromScale(0.3, 0.3),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = Ui.RED,
		Visible = false,
		ZIndex = 4,
	}, parent)
	edge(dot, 0.5, 2)
	Skin.back(dot, "palla")
	local label = Ui.text(dot, 0.12, 0.1, 0.76, 0.8)
	return function(words)
		if words ~= "" and (not dot.Visible or label:GetAttribute("Badge") ~= words) then
			dot.Visible = true
			local tall = if words == "!" then 0.17 else 0.3
			dot.Size = UDim2.fromScale(if #words > 1 then 0.45 else tall, tall)
			Ui.pop(dot, 0.2)
		end
		dot.Visible = words ~= ""
		label:SetAttribute("Badge", words)
		label.Text = if words == "!" then "" else words
	end
end

-- Il filo dentro il bordo scuro: si accende d'oro sul tasto scelto.
function Ui.rim(target: GuiObject)
	local stroke = outline(target, EDGE, Ui.GOLD, true)
	stroke.Name = "Rim"
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	stroke.Transparency = 1
end

-- La striscia scura in fondo: dice che si preme. Il colore resta BackgroundColor3.
function Ui.gloss(target: GuiObject, radius: number)
	local lip = Ui.make("Frame", {
		Name = "Lip",
		BackgroundColor3 = Color3.new(),
		Size = UDim2.fromScale(1, 1),
	}, target)
	Skin.flat(lip)
	bend(lip, radius)
	Ui.make("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.9, 1),
			NumberSequenceKeypoint.new(0.91, 0.76),
			NumberSequenceKeypoint.new(1, 0.76),
		}),
	}, lip)
end

-- Il fondo di pannelli, menu e selettori: scuro e liscio.
function Ui.surface(target: Frame)
	target.BackgroundColor3 = Ui.NIGHT
end

function Ui.field(field: TextBox)
	local rim = outline(field, 2, Ui.BLUE, true)
	rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	rim.Transparency = 0.45
	field.Focused:Connect(function()
		Sound.play("focus")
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
	radius: number?,
	skin: string?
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
	edge(instance, radius or 0.17, 2.6)
	Ui.rim(instance)
	Ui.gloss(instance, radius or 0.17)
	local press = Skin.dress(instance, skin or if radius and radius >= 0.45 then "pillola" else "tasto")
	local scale = Ui.make("UIScale", {}, instance)
	local rim = instance:FindFirstChild("Rim") :: UIStroke
	local function focus(active: boolean)
		rim.Transparency = if active then 0 else 1
	end
	local cue = Sound.cue(name)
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
		press(false)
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
		Sound.play(cue)
		if Ui.pad() then
			Sound.buzz("tap")
			press(true)
			task.delay(0.09, press, false)
			if not Ui.calm() then
				scale.Scale = 0.88
			end
			resize(if GuiService.SelectedObject == instance then 1.08 else 1, 0.35, Enum.EasingStyle.Elastic)
		end
	end)
	instance.Activated:Connect(function()
		Ui.wave(instance, Ui.WHITE)
	end)
	instance.MouseButton1Down:Connect(function()
		focus(true)
		press(true)
		resize(0.95, 0.06, Enum.EasingStyle.Quad)
	end)
	instance.MouseButton1Up:Connect(function()
		focus(GuiService.SelectedObject == instance)
		press(false)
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
	local model = if beast
		then creature(beast, CFrame.identity, 1, mark)
		elseif string.sub(name, 1, 4) == "pet_" then Builder.pet(string.sub(name, 5)) -- ha la sua pelle
		else build(name, CFrame.identity, 1, mark)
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
	if name == "net" then
		Ui.net(holder, Ui.GOLD)
		return holder
	end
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
Ui.topRoom = 0 -- quanto spazio in alto occupa TIME CHAOS (Hud.makeRoom)
Ui.staged = false -- una scoperta è in scena: gli avvisi aspettano
Ui.back = nil :: (() -> ())? -- come si chiude
Ui.turnPage = nil :: ((step: number) -> ())? -- pagina prima (-1) o dopo (1), se ne ha
Ui.urgent = nil :: GuiObject? -- il tasto di una richiesta che aspetta risposta

function Ui.isPanelOpen(): boolean
	return openPanel ~= nil
end

local blur = Ui.make("BlurEffect", { Name = "PanelBlur", Size = 0, Enabled = false }, Lighting)

-- Un Frame senza bordo, con l'angolo in proporzione (0.5 è tondo): per fregi e ornamenti.
local function patch(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, clear: number): Frame
	local frame: Frame = Ui.make("Frame", {
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		BackgroundColor3 = color,
		BackgroundTransparency = clear,
		BorderSizePixel = 0,
	}, parent)
	return frame
end

-- Righe diagonali nette, disegnate con un solo Frame: quattro fasce nella trasparenza della sfumatura.
local function stripes(parent: Instance, clear: number, turn: number): Frame
	local frame = patch(parent, 0, 0, 1, 1, Ui.WHITE, 0)
	bend(frame, 0.09)
	local keys = { NumberSequenceKeypoint.new(0, 1) }
	for index = 0, 3 do
		local from = 0.08 + index * 0.24
		table.insert(keys, NumberSequenceKeypoint.new(from, 1))
		table.insert(keys, NumberSequenceKeypoint.new(from + 0.001, clear))
		table.insert(keys, NumberSequenceKeypoint.new(from + 0.1, clear))
		table.insert(keys, NumberSequenceKeypoint.new(from + 0.101, 1))
	end
	table.insert(keys, NumberSequenceKeypoint.new(1, 1))
	Ui.make("UIGradient", { Rotation = turn, Transparency = NumberSequence.new(keys) }, frame)
	return frame
end

-- Il disegno di riserva di un fregio, fatto di Frame: sta nell'etichetta finché l'immagine non arriva.
local function sketch(name: string, holder: Frame)
	if name == "sand" then
		stripes(holder, 0.96, 60)
	elseif name == "rays" then
		local centre = patch(holder, 0.5, 0.5, 1, 1, Ui.WHITE, 1)
		centre.AnchorPoint, centre.SizeConstraint = Vector2.new(0.5, 0.5), Enum.SizeConstraint.RelativeYY
		for index = 0, 3 do
			local ray = patch(centre, 0.5, 0.5, 1, 0.14, Ui.WHITE, 0)
			ray.AnchorPoint, ray.Rotation = Vector2.new(0.5, 0.5), index * 45
			Ui.make("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.72),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, ray)
		end
	elseif name == "drip" then -- un labbro di sabbia e le gocce che ne colano, di lunghezze diverse
		bend(patch(holder, 0, 0, 1, 0.34, SAND_GRAIN, 0), 0.5)
		for index, long in { 0.62, 1, 0.5, 0.82, 0.58, 0.9 } do
			bend(patch(holder, (index - 1) * 0.175 + 0.03, 0.1, 0.045, long - 0.1, SAND_GRAIN, 0), 0.5)
		end
	else -- un quadro: solo fasce di luce, finché non arriva
		stripes(holder, 0.85, 60)
	end
end

-- Fregi (drip, rays, sand) e quadri (hero_*). nil se il nome non ha un'immagine; hero_season_<mese> ripiega su hero_season.
function Ui.art(parent: Instance, name: string, position: UDim2, size: UDim2): ImageLabel?
	local id = art[name] or if string.match(name, "^hero_season_") then art.hero_season else nil
	if not id then
		return nil
	end
	local image: ImageLabel = Ui.make("ImageLabel", {
		Name = name,
		BackgroundTransparency = 1,
		Position = position,
		Size = size,
		Image = id,
		ScaleType = if name == "rays" or name == "hero_vip" then Enum.ScaleType.Fit else Enum.ScaleType.Crop,
	}, parent)
	image:SetAttribute("Still", true)
	if name == "drip" then
		image.ImageColor3 = SAND_GRAIN
	elseif name == "sand" then
		image.ImageTransparency = 0.94
		bend(image, 0.14)
	elseif name == "rays" then
		image.ImageTransparency = 0.7
	else
		bend(image, 0.1)
	end
	-- a ripetizione senza deformare: la piastrella segue l'altezza (drip 8:1, sand quadrata)
	if name == "drip" or name == "sand" then
		image.ScaleType = Enum.ScaleType.Tile
		local function tile()
			local high = math.max(image.AbsoluteSize.Y * if name == "sand" then 0.8 else 1, 1)
			-- la colata è un filo più alta del riquadro: se no in fondo riaffiora il bordo della ripetizione
			image.TileSize = if name == "sand"
				then UDim2.fromOffset(high, high)
				else UDim2.fromOffset(high * 8, high * 1.08)
		end
		image:GetPropertyChangedSignal("AbsoluteSize"):Connect(tile)
		tile()
	end
	local draft = patch(image, 0, 0, 1, 1, Ui.WHITE, 1)
	sketch(name, draft)
	task.spawn(function() -- in revisione o lenta: resta il disegno
		local pause = 0.2
		while image.Parent and not image.IsLoaded do
			task.wait(pause)
			pause = math.min(pause * 2, 4)
		end
		draft:Destroy()
	end)
	return image
end

-- Il medaglione dietro all'icona della finestra: un quadrante con le ali d'oro, che batte i secondi.
function Ui.medal(parent: GuiObject, badge: GuiObject)
	Skin.whenReady(function()
		if not badge.Parent then
			return
		end
		local medal: Frame = Ui.make("Frame", {
			Name = "Medal",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = badge.Position,
			Size = UDim2.fromScale(1.75, 1.75),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			ZIndex = 2,
		}, parent)
		local wings: { ImageLabel } = {}
		for index, name in { "ala_sx", "ala_dx" } do
			local wing = Skin.put(medal, name, 0)
			local side = if index == 1 then -1 else 1
			wing.AnchorPoint = Vector2.new(0.5, 0.5)
			wing.Size = UDim2.fromScale(0.7, 0.7)
			wing.Position = UDim2.fromScale(0.5 + side * 0.48, 0.36)
			wings[index] = wing
		end
		Skin.put(medal, "quadrante", 1)
		local hand = patch(medal, 0, 0, 1, 1, Ui.WHITE, 1)
		hand.ZIndex = 2
		local needle = Skin.put(hand, "lancetta", 1)
		needle.AnchorPoint, needle.Position, needle.Size =
			Vector2.new(0.5, 0.833), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.15, 0.45)
		local tick = 0
		while medal.Parent and medal:IsDescendantOf(game) do
			if Ui.calm() or not Ui.seen(medal) then
				task.wait(0.5)
				continue
			end
			tick += 1
			TweenService:Create(
				hand,
				TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Rotation = tick * 30 }
			):Play()
			for index, wing in wings do -- un battito d'ali ogni due secondi
				local side = if index == 1 then 1 else -1
				Ui.tween(
					wing,
					0.5,
					Enum.EasingStyle.Sine,
					{ Rotation = if tick % 2 == 0 then side * 10 else side * -4 }
				)
			end
			task.wait(1)
		end
	end)
end

-- La forma di ogni finestra: testata sfumata a righe col fregio che cola, icona, titolo, X rossa, corpo con la trama.
-- `aspect` è quanto è larga rispetto all'altezza. Restituisce la X.
function Ui.shell(panel: Frame, title: string, color: Color3, icon: string, emoji: string, aspect: number): TextButton
	Ui.make("UIAspectRatioConstraint", { AspectRatio = aspect }, panel)
	local body = Ui.make("Frame", { Size = UDim2.fromScale(1, 1) }, panel)
	edge(body, 0.045, 3)
	Ui.surface(body)
	Ui.art(body, "sand", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
	local head = Ui.make(
		"Frame",
		{ Name = "Head", Size = UDim2.fromScale(1, 0.16), BackgroundColor3 = color:Lerp(Ui.WHITE, 0.2) },
		panel
	)
	edge(head, 0.09, 3)
	local ramp = Ui.make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Ui.WHITE, Color3.fromHex("A9A4C4")) })
	Skin.flat(ramp)
	ramp.Parent = head
	Skin.flat(stripes(head, 0.86, 25))
	local drip = Ui.art(head, "drip", UDim2.fromScale(0.012, 0.96), UDim2.fromScale(0.976, 0.3)) -- da bordo a bordo: non si vede tagliata
	if drip then
		Skin.flat(drip)
	end
	Skin.whenReady(function()
		if not panel.Parent then
			return
		end
		-- la cornice d'oro sta fuori: il contenuto resta dov'era
		body.BackgroundTransparency = 1
		(body:FindFirstChildOfClass("UIStroke") :: UIStroke).Enabled = false
		local frame = Skin.put(body, "finestra", -2, if Ui.phone() then 0.52 else 0.72)
		frame.Position, frame.Size = UDim2.fromScale(-0.045 / aspect, -0.02), UDim2.fromScale(1 + 0.09 / aspect, 1.07)
		Skin.dress(head, "testata")
	end)
	local badge = Ui.sticker(head, icon, emoji, 0.085 / aspect, 0.4, 1.4)
	badge.Rotation = -8
	Ui.medal(head, badge)
	local words = Ui.title(head, 0.3 / aspect, 0.17, 0.62 - 0.3 / aspect, 0.66)
	Ui.thickness(words:FindFirstChildOfClass("UIStroke") :: UIStroke, 2.8)
	words.Text = title
	words.TextXAlignment = Enum.TextXAlignment.Left
	local cross = Ui.button(
		panel,
		"Close",
		UDim2.fromScale(1 - 0.153 / aspect, 0.01),
		UDim2.fromScale(0.143 / aspect, 0.143),
		Ui.RED
	)
	cross.ZIndex = 5
	Ui.symbol(Ui.title(cross, 0.16, 0.14, 0.68, 0.66), "X")
	cross.SelectionOrder = 1 -- il controller non parte da qui
	Ui.keycap(cross, 1, 0.02, 0.55, Enum.KeyCode.ButtonB)
	panel.SelectionGroup = true -- le frecce non escono dalla finestra
	for _, way in { "Up", "Down", "Left", "Right" } do
		(panel :: any)[`SelectionBehavior{way}`] = Enum.SelectionBehavior.Stop
	end
	for _, still in { body, head, cross } do
		still:SetAttribute("Still", true)
	end
	return cross
end

-- La profondità: seguendo il mouse la testata si sposta più del corpo, e il medaglione più di tutti.
function Ui.depth(panel: Frame)
	local head = panel:FindFirstChild("Head") :: GuiObject?
	local medal = head and head:FindFirstChild("Medal", true) :: GuiObject?
	local camera = workspace.CurrentCamera
	if not head or not camera or UserInputService.PreferredInput ~= Enum.PreferredInput.KeyboardAndMouse then
		return
	end
	local layers = { { item = panel, far = -5 }, { item = head, far = 4 } }
	if medal then
		table.insert(layers, { item = medal, far = 7 })
	end
	local homes = {}
	for index, layer in layers do
		homes[index] = layer.item.Position
	end
	local now = Vector2.zero
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function(step)
		if not panel:IsDescendantOf(game) then
			connection:Disconnect()
			return
		end
		local half = camera.ViewportSize / 2
		local mouse = UserInputService:GetMouseLocation()
		local goal = if Ui.calm()
			then Vector2.zero
			else Vector2.new(math.clamp(mouse.X / half.X - 1, -1, 1), math.clamp(mouse.Y / half.Y - 1, -1, 1))
		local after = now:Lerp(goal, math.min(step * 8, 1))
		if (after - now).Magnitude < 0.0005 then
			return
		end
		now = after
		for index, layer in layers do
			local move = now * layer.far * unit()
			layer.item.Position = homes[index] + UDim2.fromOffset(move.X, move.Y)
		end
	end)
end

-- Una finestra sola alla volta, con il mondo sfocato dietro.
-- Il fondo scuro ferma i tocchi verso ciò che sta dietro. La X chiama `onClose` se c'è, altrimenti chiude.
-- Il contenuto sta tra 0.175 e 0.97 in altezza. `aspect`: quanto è larga (2.35 se manca).
function Ui.panel(
	name: string,
	title: string,
	color: Color3,
	icon: string,
	emoji: string,
	onClose: (() -> ())?,
	aspect: number?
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
	GuiService.TouchControlsEnabled = false -- joystick e salto starebbero sopra ai tasti della finestra
	-- la cornice d'oro sporge del 5% sotto: sul telefono la finestra sta un po' più su, senza rimpicciolire i tasti
	local home = UDim2.fromScale(0.5, if Ui.phone() then 0.47 else 0.5)
	local panel: Frame = Ui.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = home,
		Size = if Ui.phone() then UDim2.fromScale(0.46, 0.48) else UDim2.fromScale(0.415, 0.47),
		BackgroundTransparency = 1,
	}, shade)
	local scale = Ui.make("UIScale", {}, panel)
	local cross = Ui.shell(panel, title, color, icon, emoji, aspect or 2.35) -- su tablet non si allunga

	local function close()
		if openPanel ~= shade then
			return
		end
		openPanel = nil
		Ui.window, Ui.back, Ui.turnPage = nil, nil, nil
		GuiService.TouchControlsEnabled = true
		Ui.tween(shade, 0.14, Enum.EasingStyle.Quad, { BackgroundTransparency = 1 })
		Ui.tween(scale, 0.14, Enum.EasingStyle.Quad, { Scale = 0.05 })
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
		-- arriva dal fondo, un po' storta, e atterra con un rimbalzo
		scale.Scale, panel.Rotation, panel.Position = 0.55, -5, UDim2.fromScale(0.5, 0.56)
		Ui.tween(scale, 0.34, Enum.EasingStyle.Back, { Scale = 1 })
		Ui.tween(panel, 0.34, Enum.EasingStyle.Back, { Rotation = 0, Position = home })
		task.delay(0.35, Ui.depth, panel)
		task.defer(Ui.cascade, panel) -- quando chi l'ha aperta l'ha riempita
	end
	Ui.window, Ui.back, Ui.turnPage = panel, onClose or close, nil
	cross.Activated:Connect(function()
		(onClose or close)()
	end)
	return panel, close
end

-- La Rete del Tempo disegnata: un cerchio di corda, le maglie a rombi e i pesi sul bordo.
function Ui.net(parent: GuiObject, color: Color3): Frame
	local old = parent:FindFirstChild("Net")
	if old then
		old:Destroy()
	end
	local net: Frame = Ui.make("Frame", {
		Name = "Net",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.86, 0.86),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = Ui.DARK,
		BackgroundTransparency = 0.45,
	}, parent)
	Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, net)
	local function piece(x: number, y: number, w: number, h: number, turn: number, tint: Color3, z: number)
		local frame = Ui.make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5 + x, 0.5 + y),
			Size = UDim2.fromScale(w, h),
			Rotation = turn,
			BackgroundColor3 = tint,
			BorderSizePixel = 0,
			ZIndex = z,
		}, net) :: Frame
		Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame)
	end
	for _, turn in { -45, 45 } do
		local side = math.rad(turn + 90)
		for _, away in { -0.5, 0, 0.5 } do -- corde del cerchio: più lontane dal centro, più corte
			local x, y = math.cos(side) * away / 2, math.sin(side) * away / 2
			piece(x, y, math.sqrt(1 - away * away), 0.055, turn, color:Lerp(Ui.WHITE, 0.45), 1)
		end
	end
	Ui.thickness(Ui.make("UIStroke", { Color = color }, net), 4)
	for index = 1, 8 do
		local angle = index / 8 * math.pi * 2
		piece(math.cos(angle) / 2, math.sin(angle) / 2, 0.17, 0.17, 0, Ui.DARK, 2)
		piece(math.cos(angle) / 2, math.sin(angle) / 2, 0.11, 0.11, 0, Ui.GOLD, 3)
	end
	return net
end

-- Le linguette di una finestra: L1 e R1 le girano, e i due tasti si vedono ai lati.
function Ui.pager(tabs: { TextButton }, turn: (step: number) -> ())
	Ui.turnPage = turn
	Ui.keycap(tabs[1], 0, 0.02, 0.5, Enum.KeyCode.ButtonL1)
	Ui.keycap(tabs[#tabs], 1, 0.02, 0.5, Enum.KeyCode.ButtonR1)
end

-- Una carta: il tasto di sempre con sfumatura, raggi, riflesso, bordo chiaro e fondo scuro sotto il nome (ultimo terzo).
function Ui.card(parent: Instance, name: string, position: UDim2, size: UDim2, color: Color3): TextButton
	local card = Ui.button(parent, name, position, size, color, 0.14, "carta")
	local ramp = Ui.make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Ui.WHITE, Color3.fromHex("B4AECF")) })
	Skin.flat(ramp)
	ramp.Parent = card
	Ui.art(card, "rays", UDim2.fromScale(0.05, 0.02), UDim2.fromScale(0.9, 0.68))
	local plate, shine =
		patch(card, 0, 0.68, 1, 0.32, Color3.new(), 0.68), patch(card, 0.05, 0.04, 0.9, 0.2, Ui.WHITE, 0.82)
	bend(plate, 0.14)
	bend(shine, 0.3)
	local edge = patch(card, 0.035, 0.035, 0.93, 0.93, Ui.WHITE, 1)
	for _, item in { plate, shine, edge } do
		Skin.flat(item)
	end
	bend(edge, 0.14)
	local line = outline(edge, 1.2, Ui.WHITE, true)
	line.Transparency = 0.55
	return card
end

-- Il nastro storto nell'angolo (POPULAR, NEW...): a sinistra, o a destra con `right`.
function Ui.tag(parent: GuiObject, words: string, color: Color3, right: boolean?): Frame
	local ribbon = patch(parent, if right then 0.8 else 0.2, 0.05, 0.5, 0.2, color, 0)
	ribbon.Name = "Tag"
	ribbon.AnchorPoint = Vector2.new(0.5, 0.5)
	ribbon.Rotation = if right then 8 else -8
	ribbon.ZIndex = 5
	edge(ribbon, 0.25, 2)
	Skin.back(ribbon, "nastro", 0.7, true)
	Ui.title(ribbon, 0.05, 0.08, 0.9, 0.84).Text = words
	return ribbon
end

-- Il livello a segmenti. La funzione restituita ne accende i primi `filled`.
function Ui.pips(
	parent: Instance,
	x: number,
	y: number,
	w: number,
	h: number,
	total: number,
	color: Color3
): (filled: number) -> ()
	local row = patch(parent, x, y, w, h, color, 1)
	row.Name = "Pips"
	local marks: { Frame } = {}
	for index = 1, total do
		marks[index] = patch(row, (index - 1) / total, 0, 1 / total * 0.86, 1, Ui.DARK, 0)
		edge(marks[index], 0.25, 1.5)
		Skin.back(marks[index], "tacca", 0.7, true)
	end
	return function(filled)
		for index, mark in marks do
			mark.BackgroundColor3 = if index <= filled then color else Ui.DARK
		end
	end
end

-- Il prezzo in Robux sul tasto (richiamarla lo riscrive).
function Ui.price(button: GuiObject, robux: number)
	local found = button:FindFirstChild("Price") :: TextLabel?
	local label = found or Ui.title(button, 0.06, 0.14, 0.88, 0.7)
	label.Name = "Price"
	label.Text = `{ROBUX} {robux}`
end

-- Le linguette a sinistra, fuori dalla finestra, che si stringe e si sposta per far posto.
-- `choose(index)` al tocco; per segnarne una senza tocco: tabs[1].Parent:SetAttribute("Chosen", index).
function Ui.sideTabs(
	panel: Frame,
	items: { { name: string, icon: string, emoji: string, words: string, color: Color3 } },
	choose: (index: number) -> ()
): { TextButton }
	local ratio = panel:FindFirstChildOfClass("UIAspectRatioConstraint")
	local aspect = if ratio then ratio.AspectRatio else 2.35
	local tall = math.min(0.98 / #items, 0.235) -- di ogni linguetta, sull'altezza della finestra
	local wide = (if Ui.phone() then 0.31 else 0.225) / aspect -- della colonna, sulla larghezza della finestra
	local room = wide + 0.012
	panel.AnchorPoint = Vector2.new(0.5 - room / 2, 0.5) -- finestra e colonna insieme stanno al centro
	panel.Size = UDim2.fromScale(math.min(panel.Size.X.Scale, 0.48 / (1 + room)), panel.Size.Y.Scale)
	local column = patch(panel, -room, 0.01, wide, 0.98, Ui.NIGHT, 1)
	column.Name = "SideTabs"
	column:SetAttribute("Still", true)
	local tabs: { TextButton } = {}
	for index, item in items do
		local tab = Ui.button(
			column,
			item.name,
			UDim2.fromScale(0, (index - 1) * tall / 0.98),
			UDim2.fromScale(1, tall / 0.98 * 0.93),
			item.color
		)
		tabs[index] = tab
		Ui.sticker(tab, item.icon, item.emoji, 0.5, 0.36, 0.72)
		local words = Ui.title(tab, 0.04, 0.66, 0.92, 0.3)
		words.Text, words.ZIndex = item.words, 4
		tab.Activated:Connect(function()
			column:SetAttribute("Chosen", index)
			choose(index)
		end)
	end
	local function mark()
		local chosen = column:GetAttribute("Chosen")
		for index, tab in tabs do
			local on = index == chosen
			-- quella scelta è più chiara e sporge: si riconosce anche senza colori
			tab.BackgroundColor3 = if on
				then items[index].color:Lerp(Ui.WHITE, 0.2)
				else items[index].color:Lerp(Ui.NIGHT, 0.45)
			tab.Size = UDim2.fromScale(if on then 1.14 else 1, tall / 0.98 * 0.93)
			tab.Position = UDim2.fromScale(if on then 0.43 else 0.5, (index - 1 + 0.465) * tall / 0.98)
		end
	end
	column:GetAttributeChangedSignal("Chosen"):Connect(mark)
	column:SetAttribute("Chosen", 1)
	mark()
	return tabs
end

Ui.gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

return Ui
