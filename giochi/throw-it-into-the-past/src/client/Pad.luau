--!strict
-- Controller e telecomando della TV. A casa: levetta per camminare, frecce per andare sui tasti dello schermo, B per tornare
-- a camminare. Nelle finestre: frecce o levetta per scegliere, A per premere, B per chiudere, L1 e R1 per cambiare pagina.
-- Un telecomando ha solo frecce, tasto centrale (A) e indietro (B): con quelli si arriva a tutto.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Hud = require(script.Parent.Hud)
local Sound = require(script.Parent.Sound)
local Train = require(script.Parent.Train)
local Ui = require(script.Parent.Ui)
local Visit = require(script.Parent.Visit)

local FIRST = Enum.ContextActionPriority.High.Value + 100 -- prima del salto, che sta su A
local WALK = 0.5 -- oltre questa spinta la levetta vuole camminare, non scegliere
local SCROLL = 1.6 -- schermate al secondo con la levetta destra a fondo

local Pad = {}

-- Il primo tasto in vista dentro `root`: in alto a sinistra, oppure il più vicino a `near`.
local function pick(root: Instance, near: Vector2?): GuiObject?
	local best: GuiObject?
	local low = math.huge
	for _, item in root:GetDescendants() do
		if item:IsA("GuiObject") and item.Selectable and Ui.seen(item) then
			local at = item.AbsolutePosition + item.AbsoluteSize / 2
			local cost = if near then (at - near).Magnitude else item.SelectionOrder * 1e6 + at.Y * 4 + at.X
			if cost < low then
				best, low = item, cost
			end
		end
	end
	return best
end

-- La cornice del tasto scelto: oro che gira. Quella di Roblox, un rettangolo blu, si toglie.
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui
playerGui.SelectionImageObject = Ui.make("Frame", { BackgroundTransparency = 1 })
local ring: Frame?
GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
	if ring then
		ring:Destroy()
		ring = nil
	end
	local target = GuiService.SelectedObject
	if not target or not target:IsDescendantOf(Ui.gui) then
		return
	end
	local frame: Frame = Ui.make("Frame", {
		Name = "Ring",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 6, 1, 6),
		BackgroundTransparency = 1,
		ZIndex = 30,
	}, target)
	ring = frame
	local corner = target:FindFirstChildOfClass("UICorner")
	Ui.round(frame, if corner then corner.CornerRadius.Scale else 0, 5)
	Ui.thickness(frame:FindFirstChildOfClass("UIStroke") :: UIStroke, 3.5) -- si vede dal divano
	local stroke = frame:FindFirstChildOfClass("UIStroke") :: UIStroke
	stroke.Color = Ui.WHITE
	local shine: UIGradient = Ui.make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Ui.GOLD),
			ColorSequenceKeypoint.new(0.5, Ui.WHITE),
			ColorSequenceKeypoint.new(1, Ui.ORANGE),
		}),
	}, stroke)
	if not Ui.calm() then
		local round = TweenInfo.new(1.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1)
		TweenService:Create(shine, round, { Rotation = 360 }):Play()
	end
end)

-- Dove sta la scelta, tenuta in ordine a ogni fotogramma: le pagine si ridisegnano e i tasti spariscono sotto le dita.
local window: Frame?
local spot: Vector2? -- dov'era l'ultima scelta in questa finestra
local before: GuiObject? -- il tasto da cui si è aperta
local push = 0
RunService.RenderStepped:Connect(function(delta)
	local chosen = GuiService.SelectedObject
	if not Ui.pad() then
		if chosen and chosen:IsDescendantOf(Ui.gui) then
			GuiService.SelectedObject = nil
		end
		window = Ui.window
		return
	end
	if window ~= Ui.window then
		if not window then
			before = chosen
		end
		window, spot = Ui.window, nil
		if not window then -- chiusa: si torna sul tasto di prima, o a camminare
			local back = before
			before = nil
			GuiService.SelectedObject = if back and Hud.atHome() and Ui.seen(back) then back else nil
			return
		end
	end
	if window then
		if not chosen or not chosen:IsDescendantOf(window) or not Ui.seen(chosen) then
			chosen = pick(window, spot)
			GuiService.SelectedObject = chosen
		end
		if chosen then
			spot = chosen.AbsolutePosition + chosen.AbsoluteSize / 2
		end
		if math.abs(push) > 0.2 then
			for _, item in window:GetDescendants() do
				if item:IsA("ScrollingFrame") and Ui.seen(item) then
					local most = item.AbsoluteCanvasSize - item.AbsoluteWindowSize
					local goal = item.CanvasPosition - Vector2.new(0, push * SCROLL * delta * item.AbsoluteWindowSize.Y)
					item.CanvasPosition = goal:Max(Vector2.zero):Min(most:Max(Vector2.zero))
				end
			end
		end
	elseif chosen and chosen:IsDescendantOf(Ui.gui) and not (Hud.atHome() and Ui.seen(chosen)) then
		GuiService.SelectedObject = nil
	end
end)

local function focus(target: GuiObject)
	GuiService.SelectedObject = if not Ui.seen(target)
		then pick(Ui.gui)
		elseif target:IsA("GuiButton") then target
		else pick(target)
end

type Act = () -> boolean -- vero se il tasto è servito a qualcosa: allora non fa altro
local acts: { [Enum.KeyCode]: Act } = {
	[Enum.KeyCode.ButtonA] = function()
		if Ui.window or Hud.atHome() or Visit.at or Train.riding then
			return false -- preme il tasto scelto, oppure salta
		end
		Pad.press()
		return true
	end,
	[Enum.KeyCode.ButtonB] = function()
		if Ui.window then
			if Ui.back then
				Sound.play("close")
				Ui.back()
			end
		elseif not Hud.atHome() then
			Pad.cancel()
		elseif GuiService.SelectedObject then
			GuiService.SelectedObject = nil
		else
			focus(Hud.places.center)
		end
		return true
	end,
	[Enum.KeyCode.ButtonL2] = function()
		if Ui.window or not Hud.atHome() then
			return false
		end
		Hud.pressAuto()
		return true
	end,
}
for key, step in { [Enum.KeyCode.ButtonL1] = -1, [Enum.KeyCode.ButtonR1] = 1 } do
	acts[key] = function()
		if Ui.window then
			if Ui.turnPage then
				Sound.play("page")
				Ui.turnPage(step)
			end
		elseif Hud.atHome() then
			if step == 1 then
				Hud.buyBag()
			else
				Hud.openBag()
			end
		end
		return true
	end
end
for key, place in
	{
		[Enum.KeyCode.DPadLeft] = "left",
		[Enum.KeyCode.DPadRight] = "right",
		[Enum.KeyCode.DPadUp] = "up",
		[Enum.KeyCode.DPadDown] = "down",
	}
do
	acts[key] = function()
		if Ui.window or not Hud.atHome() or GuiService.SelectedObject then
			return false
		end
		local urgent = Ui.urgent -- una richiesta che aspetta risposta viene prima di tutto
		focus(if urgent and Ui.seen(urgent) then urgent else Hud.places[place])
		return true
	end
end
local keys: { Enum.KeyCode } = {}
for key in acts do
	table.insert(keys, key)
end

function Pad.press() end -- A durante la mira e il viaggio
function Pad.cancel() end -- B durante la mira e il viaggio

ContextActionService:BindActionAtPriority("Pad", function(_, state: Enum.UserInputState, input: InputObject)
	if state ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	return if acts[input.KeyCode]() then Enum.ContextActionResult.Sink else Enum.ContextActionResult.Pass
end, false, FIRST, table.unpack(keys))

UserInputService.InputChanged:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Thumbstick2 then
		push = input.Position.Y
	elseif input.KeyCode == Enum.KeyCode.Thumbstick1 and not Ui.window then
		if Vector2.new(input.Position.X, input.Position.Y).Magnitude > WALK and GuiService.SelectedObject then
			GuiService.SelectedObject = nil -- la levetta cammina: niente tasti da lasciare prima
		end
	end
end)

return Pad
