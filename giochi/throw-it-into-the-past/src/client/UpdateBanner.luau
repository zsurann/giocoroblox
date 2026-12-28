--!strict
local player = game:GetService("Players").LocalPlayer
local running = false
local function display()
	if running or not workspace:GetAttribute("UpdateAt") then
		return
	end
	running = true
	local gui = Instance.new("ScreenGui")
	gui.Name = "UpdateCountdown"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 500
	local box = Instance.new("Frame")
	box.AnchorPoint = Vector2.new(0.5, 0)
	box.Position = UDim2.fromScale(0.5, 0.015)
	box.Size = UDim2.fromScale(0.91, 0.12)
	box.BackgroundColor3 = Color3.fromRGB(21, 27, 64)
	box.Parent = gui
	local bounds = Instance.new("UISizeConstraint")
	bounds.MaxSize = Vector2.new(460, 72)
	bounds.MinSize = Vector2.new(0, 44)
	bounds.Parent = box
	Instance.new("UICorner", box)
	local function line(y: number, color: Color3)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0.025, y)
		label.Size = UDim2.fromScale(0.95, 0.4)
		label.Font = Enum.Font.GothamBold
		label.TextScaled = true
		label.TextColor3 = color
		label.Parent = box
		return label
	end
	local clock = line(0.06, Color3.fromRGB(255, 215, 84))
	line(0.54, Color3.new(1, 1, 1)).Text = "Saving progress • Automatic transfer"
	gui.Parent = player:WaitForChild("PlayerGui")
	while true do
		local left = (tonumber(workspace:GetAttribute("UpdateAt")) or 0) - workspace:GetServerTimeNow()
		if left <= -15 then
			break
		end
		local seconds = math.max(0, math.ceil(left))
		clock.Text = string.format("SERVER RESTART · %02d:%02d", seconds // 60, seconds % 60)
		task.wait(0.25)
	end
	gui:Destroy()
	running = false
end
workspace:GetAttributeChangedSignal("UpdateAt"):Connect(display)
task.spawn(display)
return true
