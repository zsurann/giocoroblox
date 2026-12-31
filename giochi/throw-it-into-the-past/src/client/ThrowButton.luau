--!strict
-- Stessa rete nella barra principale e all'uscita dall'allenamento.
local Ui = require(script.Parent.Ui)

local SHEET = "rbxassetid://130793519899453"
local SUNSET = ColorSequence.new(Color3.fromHex("FFB52C"), Color3.fromHex("FF4124"))
local GOLD = ColorSequence.new(Color3.fromHex("FFF88B"), Ui.GOLD)
local WAIT = ColorSequence.new(Color3.fromHex("9597AD"), Color3.fromHex("535774"))

local function create(parent: Frame, name: string, position: UDim2, size: UDim2)
	-- Il kit "tasto" ha anche la faccia abbassata e sposta il contenuto alla pressione.
	local button = Ui.button(parent, name, position, size, Ui.WHITE)
	local gradient: UIGradient = Ui.make("UIGradient", { Rotation = 90, Color = SUNSET }, button)
	local rim = button:FindFirstChild("Rim") :: UIStroke
	rim.Color = Color3.fromHex("83FFFF")
	local icon: ImageLabel = Ui.make("ImageLabel", {
		Name = "Retino",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.154, 0.4),
		Size = UDim2.fromScale(1.19, 1.19),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Image = SHEET,
		ImageRectSize = Vector2.new(256, 256),
		ZIndex = 4,
	}, button)
	local label = Ui.title(button, 0.34, 0.11, 0.60, 0.69)
	label.Text, label.ZIndex = "THROW!", 3
	if name == "Throw" then
		-- In allenamento E/R2 aziona la clessidra.
		local cap = Ui.keycap(button, 0.915, 0.46, 0.35, Enum.KeyCode.ButtonR2, "E")
		local function fit()
			label.Size = UDim2.fromScale(if cap.Visible then 0.48 else 0.60, 0.69)
		end
		cap:GetPropertyChangedSignal("Visible"):Connect(fit)
		fit()
	end

	local function draw(form: number, golden: boolean, ready: boolean)
		local cell = if golden then 6 else math.max(0, form - 1)
		icon.ImageRectOffset = Vector2.new(cell % 4 * 256, cell // 4 * 256)
		icon.ImageColor3 = if ready then Ui.WHITE else Color3.fromHex("A4A6BA")
		gradient.Color = if not ready then WAIT elseif golden then GOLD else SUNSET
		button.Interactable = ready
	end

	-- Il respiro non modifica l'area toccabile né la scala gestita da Ui.button.
	local function breathe(time: number)
		local wave = if button.Interactable and not Ui.calm() then math.sin(time * 2.6) else 0
		local scale = 1.19 + 0.036 * wave
		icon.Size = UDim2.fromScale(scale, scale)
		icon.Rotation = 3 * wave
	end
	return { button = button, icon = icon, draw = draw, breathe = breathe }
end

return create
