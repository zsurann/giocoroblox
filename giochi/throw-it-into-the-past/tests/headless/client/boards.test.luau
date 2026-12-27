--!strict
-- I tabelloni della classifica in piazza: grandi, a due facce, e le righe si scambiano di posto appena cambia qualcosa.
local Players = game:GetService("Players")
headless.viewport = Vector2.new(844, 390)
require("./ready")
task.wait(2)
local a = Players:GetPlayers()[1]
local Board = game.ReplicatedStorage:FindFirstChild("Board", true)

local big = 0
for _, screen in game:GetService("CollectionService"):GetTagged("Ranking") do
	big += if screen.Size.X > 30 then 1 else 0
end
assert(big == 6, `le facce grandi sono {big}, non 6`)

-- Copia il tabellone grande su uno schermo, per poterlo leggere e fotografare.
headless.client(
	a,
	[[
	local screen = Instance.new("ScreenGui")
	screen.Name, screen.DisplayOrder, screen.IgnoreGuiInset = "Copia", 999, true
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = game.Players.LocalPlayer.PlayerGui
	_G.copy = function()
		screen:ClearAllChildren()
		for _, part in game:GetService("CollectionService"):GetTagged("Ranking") do
			if part.Size.X > 30 and part:GetAttribute("Kind") == "global" then
				local back = Instance.new("Frame")
				back.Size, back.BackgroundColor3, back.ClipsDescendants = UDim2.fromScale(0.69, 1), part.Color, true
				back.Position = UDim2.fromScale(0.155, 0)
 back.Parent = screen
				for _, row in part:WaitForChild("Ranking", 5):GetChildren() do row:Clone().Parent = back end
				return
			end
		end
	end
	_G.names = function()
		local rows = {}
		for _, part in game:GetService("CollectionService"):GetTagged("Ranking") do
			if part.Size.X > 30 and part:GetAttribute("Kind") == "global" then
				for _, frame in part.Ranking:GetChildren() do
					local label = frame:IsA("Frame") and frame.Visible and frame:FindFirstChildWhichIsA("ImageLabel") and frame:GetChildren()
					for _, item in label or {} do
						if item:IsA("TextLabel") and item.TextXAlignment == Enum.TextXAlignment.Left then table.insert(rows, { frame.Position.Y.Scale, item.Text }) end
					end
				end
				break
			end
		end
		table.sort(rows, function(x, y) return x[1] < y[1] end)
		for i, row in rows do rows[i] = row[2] end
		return table.concat(rows, " ")
	end
]]
)
local function shot(name)
	headless.client(a, "_G.copy()")
	task.wait(0.05)
	headless.screenshot(a, { Path = `tabellone-{name}` })
end
local function send(scores)
	local ranks = {}
	for index, name in { "Mia", "Leo", "Zoe", "Tommy", "Aria", "Max", "Luna", "Kai", "Nina" } do
		ranks[index] = { userId = 1000 + index, name = name, score = scores[index] or (10000 - index * 1000 + 60) }
	end
	table.sort(ranks, function(x, y)
		return x.score > y.score
	end)
	Board:FireClient(a, "global", ranks)
end
send({ 2012118, 1004097 })
task.wait(2)
shot("prima")
local names = headless.client(a, "return _G.names()")
assert(names == "Mia Leo Zoe Tommy Aria Max Luna Kai YOU", names)
send({ 2012118, 1004097, nil, nil, nil, nil, 3000001 }) -- Luna fa il terzo Paradosso: va in testa
task.wait(0.25)
shot("durante")
task.wait(1.5)
shot("dopo")
names = headless.client(a, "return _G.names()")
assert(names == "Luna Mia Leo Zoe Tommy Aria Max Kai YOU", names)
print("tabellone ok")
