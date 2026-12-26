--!strict
local rs = game.ReplicatedStorage
local player = game.Players:GetPlayers()[1]
local Config, Hall = require(rs.Shared.Config), require(rs.Shared.Hall)
local CollectionService = game:GetService("CollectionService")
headless.viewport = Vector2.new(844, 390)
require(rs.Shared.Rules).thirteenth = function() end
require("./ready")
task.wait(5)
local plot
for index = 1, Config.maxPlayers do
	local each = workspace.Map[`Plot{index}`]
	if each:GetAttribute("Owner") == player.UserId then
		plot = each
	end
end
assert(plot)
headless.client(player, [[game.ReplicatedStorage.Throw:FireServer(workspace:GetServerTimeNow())]])
task.wait(0.5)
assert(not plot:GetAttribute("Star"), "creatura ancora in volo")
for _ = 1, 60 do
	if plot:GetAttribute("Star") then
		break
	end
	task.wait(0.5)
end
local key = plot:GetAttribute("Star")
assert(key and plot.Finds:GetAttribute(key))
task.wait(Config.show.new.land + 2)
assert(#Config.updates > 0 or not CollectionService:GetTagged("Updates")[1], "tabellone vuoto in piazza")
-- Un tabellone di prova: quello vero c'è solo quando un aggiornamento è in elenco.
local screen = Instance.new("Part")
screen.Anchored, screen.Size, screen.Position = true, Vector3.new(12, 8, 0.4), Vector3.new(0, 12, 60)
screen.Color = Color3.fromHex("3A2A6B")
screen:SetAttribute("Kind", "updates")
screen.Parent = workspace
CollectionService:AddTag(screen, "Updates")
task.wait(0.5)
headless.client(
	player,
	[[
	local plot, key, screen = ...
	require(game.ReplicatedStorage.Shared.Config).updates[1] = { at = 1000, name = "MIDNIGHT PARTY" }
	local stand = plot.Pedestal
	_G.firstStar = stand:FindFirstChild(key)
	assert(_G.firstStar)
	for _, piece in stand:GetDescendants() do
		assert(not piece:IsA("BasePart") or not piece.CanCollide)
	end
	_G.board = screen
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(_G.board.Position + Vector3.new(0, 0, 35), _G.board.Position)
	local config = require(game.ReplicatedStorage.Shared.Config)
	local rules = require(game.ReplicatedStorage.Shared.Rules)
	local update = rules.update
	rules.update = function() return update(config.updates[1].at - 60) end
]],
	plot,
	key,
	screen
)
task.wait(1.2)
assert(headless.client(
	player,
	[[
	for _, label in _G.board.Updates:GetDescendants() do
		if label:IsA("TextLabel") and label.Text == "00:01:00" then return true end
	end
	return false
]]
))
plot.Finds:SetAttribute("crown_ice", Hall.write({ size = 2, mark = 6, copies = 1 }))
plot:SetAttribute("Star", "crown_ice")
headless.client(
	player,
	[[
	local rules = require(game.ReplicatedStorage.Shared.Rules)
	local updates = require(game.ReplicatedStorage.Shared.Config).updates
	rules.update = function() return updates[#updates], nil end
]]
)
task.wait(1.2)
-- Le due insegne in primo piano, leggibili anche nella foto del simulatore.
headless.client(
	player,
	[[
	local plot = ...
	local stand = plot.Pedestal
	assert(stand:FindFirstChild("crown_ice") and not _G.firstStar.Parent)
	local gui = Instance.new("ScreenGui")
	gui.DisplayOrder, gui.IgnoreGuiInset = 999, true
	gui.Parent = game.Players.LocalPlayer.PlayerGui
	local function copy(source, x, y, w, h)
		local frame = Instance.new("Frame")
		frame.BackgroundColor3 = _G.board.Color
		frame.Size, frame.Position = UDim2.fromScale(w,h), UDim2.fromScale(x,y)
		frame.Parent = gui
		for _, item in source:GetChildren() do item:Clone().Parent = frame end
	end
	local updates = require(game.ReplicatedStorage.Shared.Config).updates
	local title, name = false, false
	for _, item in _G.board.Updates:GetDescendants() do
		if item:IsA("TextLabel") then
			title = title or item.Text == "WHAT'S NEW"
			name = name or item.Text == updates[#updates].name
		end
	end
	assert(title and name)
	copy(_G.board.Updates, 0.5, 0.15, 0.49, 0.7)
	copy(stand:FindFirstChild("StarLabel",true), 0.01, 0.04, 0.48, 0.32)
	local view = Instance.new("ViewportFrame")
	view.Size, view.Position = UDim2.fromScale(0.48,0.63), UDim2.fromScale(0.01,0.36)
	view.BackgroundColor3 = _G.board.Color
	view.Parent = gui
	local camera = Instance.new("Camera")
	camera.Parent, view.CurrentCamera = view, camera
	local at = stand.crown_ice:GetPivot() * CFrame.new(0,4,0)
	camera.CFrame = CFrame.lookAt((at * CFrame.new(5,4,17)).Position,at.Position)
	stand:Clone().Parent = view
]],
	plot
)
task.wait(0.1)
headless.screenshot(player, { Path = "star-board" })
print("creatura e aggiornamenti ok")
