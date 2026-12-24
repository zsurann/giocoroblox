--!strict
-- I mattoni dell'interfaccia. Tutto è in proporzione allo schermo: telefono, tablet e PC.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Config = require(ReplicatedStorage.Shared.Config)
local build = require(ReplicatedStorage.Shared.ModelBuilder)

local Ui = {
	WHITE = Color3.new(1, 1, 1),
	DARK = Color3.fromHex("23253A"),
	GREEN = Color3.fromHex("3DDC63"),
	GREY = Color3.fromHex("6B6F8A"),
	GOLD = Color3.fromHex("FFD23F"),
	PURPLE = Color3.fromHex("8B5CF6"),
	RED = Color3.fromHex("E53935"),
}

function Ui.make(className: string, properties: { [string]: any }, parent: Instance?): any
	local instance = Instance.new(className :: any) :: any
	for name, value in properties do
		instance[name] = value
	end
	instance.Parent = parent
	return instance
end

function Ui.round(target: GuiObject, radius: number, stroke: number?)
	Ui.make("UICorner", { CornerRadius = UDim.new(radius, 0) }, target)
	if stroke then
		Ui.make("UIStroke", {
			Thickness = stroke,
			Color = Ui.DARK,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, target)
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
	Ui.make("UIStroke", { Thickness = 2, Color = Ui.DARK }, label)
	return label
end

function Ui.button(parent: Instance, name: string, position: UDim2, size: UDim2, color: Color3): TextButton
	local instance = Ui.make("TextButton", {
		Name = name,
		Text = "",
		Position = position,
		Size = size,
		BackgroundColor3 = color,
	}, parent)
	Ui.round(instance, 0.25, 3)
	return instance
end

-- Un modello 3D dentro l'interfaccia, e la funzione che lo fa girare di un passo.
function Ui.icon(parent: Instance, pieces: { Artifacts.Piece }): (ViewportFrame, () -> ())
	local viewport = Ui.make("ViewportFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Ambient = Color3.fromHex("C8C8D8"),
		LightColor = Ui.WHITE,
		LightDirection = Vector3.new(-1, -2, -1.5),
	}, parent)
	local model = build(pieces, CFrame.identity, 1)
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

-- Un reperto in una casella: modello in alto, nome sotto con il colore della taglia.
function Ui.find(cell: Instance, key: string, size: number, nameY: number)
	Ui.icon(cell, Artifacts.finds[key].parts).Size = UDim2.fromScale(1, nameY)
	local name = Ui.text(cell, 0.03, nameY, 0.94, 0.3)
	name.Text = Artifacts.finds[key].name
	name.TextColor3 = Color3.fromHex(Config.sizes[size].color)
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
		BackgroundTransparency = 0.5,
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
		Position = UDim2.fromScale(0.29, 0.265),
		Size = UDim2.fromScale(0.42, 0.47),
		BackgroundColor3 = Ui.DARK,
	}, shade)
	Ui.round(panel, 0.04, 4)
	Ui.text(panel, 0.1, 0.02, 0.8, 0.09).Text = title
	local cross = Ui.button(panel, "Close", UDim2.fromScale(0.91, 0.015), UDim2.fromScale(0.08, 0.11), Ui.RED)
	Ui.text(cross, 0.1, 0.1, 0.8, 0.8).Text = "X"
	cross.Activated:Connect(function()
		(onClose or close)()
	end)
	return panel, close
end

Ui.gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

return Ui
