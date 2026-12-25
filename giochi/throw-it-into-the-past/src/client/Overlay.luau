--!strict
-- Effetti a tutto schermo, sopra la scena e sotto le scritte: lampi, bande da cinema, linee di velocità.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LINES = 18
local VEIL = 0.38

local Overlay = {}

local gui = Instance.new("ScreenGui")
gui.Name = "Fx"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.None -- anche dietro la tacca dei telefoni
gui.DisplayOrder = -1

local function frame(color: Color3): Frame
	local block = Instance.new("Frame")
	block.BorderSizePixel = 0
	block.BackgroundColor3 = color
	block.Parent = gui
	return block
end

local lines: { Frame } = {}
for index = 1, LINES do
	local line = frame(Color3.new(1, 1, 1))
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Visible = false
	local fade = Instance.new("UIGradient")
	fade.Transparency = NumberSequence.new(1, 0)
	fade.Parent = line
	lines[index] = line
end

local bars = { frame(Color3.new()), frame(Color3.new()) }
for index, bar in bars do
	bar.AnchorPoint = Vector2.new(0, index - 1)
	bar.Position = UDim2.fromScale(0, index - 1)
	bar.Size = UDim2.fromScale(1, 0)
end

-- Ombra sopra e sotto: durante la mira l'occhio va al centro.
local shade = frame(Color3.fromHex("12082E"))
shade.Size = UDim2.fromScale(1, 1)
shade.BackgroundTransparency = 1
shade.ZIndex = 0
local fall = Instance.new("UIGradient")
fall.Rotation = 90
fall.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.35),
	NumberSequenceKeypoint.new(0.28, 1),
	NumberSequenceKeypoint.new(0.55, 1),
	NumberSequenceKeypoint.new(1, 0.1),
})
fall.Parent = shade

local flash = frame(Color3.new(1, 1, 1))
flash.Size = UDim2.fromScale(1, 1)
flash.BackgroundTransparency = 1
flash.ZIndex = 5

-- `strength` da 0 a 1: quanto copre all'inizio. Mai più di VEIL: la scena sotto si deve sempre vedere, e i lampi pieni stancano gli occhi.
function Overlay.flash(color: Color3, seconds: number, strength: number?)
	flash.BackgroundColor3 = color
	flash.BackgroundTransparency = 1 - (strength or 1) * VEIL
	TweenService:Create(flash, TweenInfo.new(seconds), { BackgroundTransparency = 1 }):Play()
end

function Overlay.bars(shown: boolean)
	local size = UDim2.fromScale(1, if shown then 0.075 else 0)
	for _, bar in bars do
		TweenService:Create(bar, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = size }):Play()
	end
end

function Overlay.focus(shown: boolean)
	TweenService:Create(shade, TweenInfo.new(0.35), { BackgroundTransparency = if shown then 0 else 1 }):Play()
end

-- Linee che partono dal centro verso i bordi. `strength` da 0 (spente) a 1.
local strength = 0
local nextLines = 0
function Overlay.lines(new: number)
	strength = new
	if new == 0 then
		for _, line in lines do
			line.Visible = false
		end
	end
end

RunService.RenderStepped:Connect(function()
	if strength == 0 or os.clock() < nextLines then
		return
	end
	nextLines = os.clock() + 0.03
	for index, line in lines do
		local angle = (index + math.random()) / LINES * math.pi * 2
		local distance = 0.46 + math.random() * 0.16
		local length = 0.12 + math.random() * 0.2
		line.Position = UDim2.fromScale(0.5 + math.cos(angle) * distance, 0.5 + math.sin(angle) * distance)
		line.Size = UDim2.new(length, 0, 0, 2 + math.random(3))
		line.Rotation = math.deg(math.atan2(math.sin(angle) * gui.AbsoluteSize.Y, math.cos(angle) * gui.AbsoluteSize.X))
		line.BackgroundTransparency = 1 - strength * (0.2 + math.random() * 0.3)
		line.Visible = true
	end
end)

gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

return Overlay
