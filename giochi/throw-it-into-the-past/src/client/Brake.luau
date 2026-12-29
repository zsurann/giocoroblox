--!strict
-- Il freno: l'epoca da non superare, per tornare a cercare i reperti che mancano. Una fila di lato, che lascia libero il centro.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local ALL = #Config.objects
local ROW = 0.19 -- quanto è alta una riga, in altezze della finestra

local Brake = {}
local open: (() -> ())? -- chiude quella aperta

-- `chosen` è il freno di adesso, `pick` riceve quello nuovo (nil: nessuno).
function Brake.open(save: Rules.Save, chosen: number?, pick: (number?) -> ())
	if open then
		open()
		return
	end
	local layer: Frame = Ui.make("Frame", { Name = "BrakePanel", BackgroundTransparency = 1, ZIndex = 19 }, Ui.gui)
	Ui.screen(layer)
	local outside: TextButton = Ui.make("TextButton", { -- toccare fuori chiude
		Name = "Outside",
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(-0.5, -0.5),
		Size = UDim2.fromScale(2, 2),
	}, layer)
	local panel: Frame = Ui.make("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1.5, 0.02),
		Size = UDim2.fromScale(0.32, 0.72),
		BackgroundColor3 = Ui.NIGHT,
		ZIndex = 2,
	}, layer)
	Ui.round(panel, 0.06, 3)
	Ui.surface(panel)
	Ui.make("UISizeConstraint", { MaxSize = Vector2.new(520, 1200) }, panel)
	local head = Ui.title(panel, 0.05, 0.02, 0.9, 0.1)
	head.Text = "STOP AT..."
	local list: ScrollingFrame = Ui.make("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.04, 0.14),
		Size = UDim2.fromScale(0.92, 0.84),
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = Ui.GOLD,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, panel)
	panel.SelectionGroup = true
	for _, way in { "Up", "Down", "Left", "Right" } do
		(panel :: any)[`SelectionBehavior{way}`] = Enum.SelectionBehavior.Stop
	end

	local function close()
		if open ~= close then
			return
		end
		open = nil
		Ui.window, Ui.back = nil, nil
		outside.Visible = false
		Ui.tween(panel, 0.16, Enum.EasingStyle.Quad, { Position = UDim2.fromScale(1.5, 0.02) })
		task.delay(0.16, layer.Destroy, layer)
	end
	open = close
	outside.Activated:Connect(function()
		Sound.play("close")
		close()
	end)

	local farthest = Rules.farthest(save)
	local secret = farthest == Config.past and not Rules.crossed(save) -- dopo oggi c'è qualcosa, ma non si dice che cosa
	local rows = farthest + 1 + (if secret then 1 else 0)
	local step = ROW / 0.84 -- la fila è alta 0.84 della finestra
	list.CanvasSize = UDim2.fromScale(0, rows * step)
	local function row(
		place: number,
		name: string,
		color: Color3,
		words: string,
		note: string,
		noteColor: Color3,
		era: number?
	): TextButton
		local button = Ui.button(
			list,
			name,
			UDim2.fromScale(0.02, (place - 1) / rows + 0.01 / rows),
			UDim2.fromScale(0.92, 0.88 / rows),
			color,
			0.2
		)
		if era == chosen then
			local stroke = button:FindFirstChildOfClass("UIStroke") :: UIStroke
			stroke.Color = Ui.WHITE
			Ui.thickness(stroke, 4)
			button.SelectionOrder = -1
		end
		local label = Ui.title(button, 0.05, 0.08, 0.9, 0.46)
		label.Text, label.TextXAlignment = words, Enum.TextXAlignment.Left
		local small = Ui.text(button, 0.05, 0.56, 0.9, 0.32)
		small.Text, small.TextColor3, small.TextXAlignment = note, noteColor, Enum.TextXAlignment.Left
		button.Activated:Connect(function()
			Sound.play("slam", 1.8, 0.5)
			pick(era)
			close()
		end)
		return button
	end
	row(1, "NoBrake", Ui.GREEN, "AS FAR AS I CAN", "No stop", Ui.WHITE, nil)
	if secret then
		local future = row(2, "Unknown", Ui.PURPLE, "???", "Throw past today!", Ui.WHITE, nil)
		future.Active, future.Interactable, future.Selectable = false, false, false
	end
	for era = farthest, 1, -1 do -- le più lontane in cima: sono quelle che si scelgono di più
		local info, missing = Config.eras[era], ALL - Rules.eraFinds(save, era)
		row(
			rows - era + 1,
			`Era{era}`,
			Color3.fromHex(info.color):Lerp(Ui.DARK, 0.12),
			string.upper(info.name),
			if missing == 0 then "✔ ALL FOUND" else `{missing} missing`,
			if missing == 0 then Ui.LIME else Ui.GOLD,
			era
		)
	end
	Ui.window, Ui.back = panel, close
	if Ui.calm() then
		panel.Position = UDim2.fromScale(0.99, 0.02)
	else
		Ui.tween(panel, 0.3, Enum.EasingStyle.Back, { Position = UDim2.fromScale(0.99, 0.02) })
	end
	Sound.play("swing", 1.5, 0.5)
end

return Brake
