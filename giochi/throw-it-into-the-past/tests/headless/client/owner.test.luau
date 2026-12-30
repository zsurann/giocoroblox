--!strict
local server = game.ServerScriptService.Server
local Owner = require(server.Owner)
local a, b = game.Players:GetPlayers()[1], game.Players:GetPlayers()[2]
Owner.is = function(player)
	return player.UserId == a.UserId
end
require(server.World).avatar = function()
	error("offline")
end
Owner.ban, Owner.kick, Owner.filter =
	function()
		error("ban")
	end, function()
		error("kick")
	end, function()
		return "filtered"
	end
headless.viewport = Vector2.new(844, 390)
-- Su un client manca il modello, sull'altro si prova anche prima dell'arrivo dell'arte.
headless.client(
	a,
	[[
	game:GetService("UserInputService").TouchEnabled = true
	local models = require(game.ReplicatedStorage.Shared.Meshes).models
	models.owner_halo = models.owner_halo or models.crown
]]
)
headless.client(b, [[require(game.ReplicatedStorage.Shared.Meshes).models.owner_halo = nil]])
require("./ready")
local function client(source, ...)
	return headless.client(
		a,
		"local gs, hud = game:GetService('GuiService'), game.Players.LocalPlayer.PlayerGui.Hud " .. source,
		...
	)
end
local faults = {}
local function check(where)
	local lost = client([[
		local Ui = require(game.Players.LocalPlayer.PlayerScripts.Client.Ui)
		local screen = workspace.CurrentCamera.ViewportSize
		for _, item in Ui.window:GetDescendants() do
			if item:IsA("GuiObject") and item.Selectable and Ui.seen(item) then
				local at, size = item.AbsolutePosition, item.AbsoluteSize
				if size.X < 44 or size.Y < 44 or at.X < -1 or at.Y < -1 or at.X+size.X>screen.X+1 or at.Y+size.Y>screen.Y+1 then
					return item.Name.." "..tostring(size).." "..tostring(at)
				end
			end
		end
		return ""
	]])
	if lost and lost ~= "" then
		table.insert(faults, `{where}: {lost}`)
	end
end

local function press(name)
	local center = client(
		[[
		local Ui = require(game.Players.LocalPlayer.PlayerScripts.Client.Ui)
		local name = ...
		local button = (Ui.window or hud):FindFirstChild(name,true)
		assert(button, tostring((...)))
		return button.AbsolutePosition + button.AbsoluteSize/2
	]],
		name
	)
	headless.tap(a, center)
	task.wait(0.42)
end
local Key = Enum.KeyCode
local function hit(key)
	headless.key(a, key, true, Enum.UserInputType.Gamepad1)
	headless.key(a, key, false, Enum.UserInputType.Gamepad1)
	task.wait(0.2)
end
local function reachAll(where)
	client("_G.met, _G.queue = { [gs.SelectedObject] = true }, { gs.SelectedObject }")
	while client("_G.from = table.remove(_G.queue) return _G.from ~= nil") do
		for _, key in { Key.DPadUp, Key.DPadDown, Key.DPadLeft, Key.DPadRight } do
			client("gs.SelectedObject = _G.from")
			headless.key(a, key, true, Enum.UserInputType.Gamepad1)
			headless.key(a, key, false, Enum.UserInputType.Gamepad1)
			client([[
				local to = gs.SelectedObject
				if to and not _G.met[to] then
					_G.met[to] = true
					table.insert(_G.queue, to)
				end
			]])
		end
	end
	local lost = client([[
		local Ui, lost = require(game.Players.LocalPlayer.PlayerScripts.Client.Ui), {}
		for _, item in (Ui.window or hud):GetDescendants() do
			if item:IsA("GuiObject") and item.Selectable and Ui.seen(item) and not _G.met[item] then
				table.insert(lost, item.Name)
			end
		end
		return table.concat(lost, ", ")
	]])
	assert(lost == "" or lost == nil, `{where}: con le frecce non si arriva a {lost}`)
end

local function banner(viewer)
	return headless.client(
		viewer,
		[[
		local hud = game.Players.LocalPlayer.PlayerGui.Hud
		local sign = hud.OwnerBanner
		return sign.Visible and not hud.Toast.Visible and sign.AbsolutePosition.Y - hud.AbsolutePosition.Y < hud.AbsoluteSize.Y * 0.16
			and sign:FindFirstChildOfClass("TextLabel").Text == "THE OWNER JOINED THE GAME!"
	]]
	)
end
local deadline = os.clock() + 15
while not (banner(a) and banner(b)) and os.clock() < deadline do
	task.wait(0.1)
end
assert(banner(a) and banner(b), "arrivo")
task.wait(1)
headless.screenshot(a, { Path = "owner-arrival" })
task.wait(3.4)
for _, size in { Vector2.new(844, 390), Vector2.new(1024, 768), Vector2.new(1280, 720) } do
	headless.viewport = size
	task.wait(0.3)
	press("Menu")
	headless.screenshot(a, { Path = `owner-{size.X}-menu` })
	check("menu")
	press("Owner")
	press("Close")
end
for _, viewer in { a, b } do
	assert(not banner(viewer))
	assert(
		headless.client(
			viewer,
			[[
		local me = game.Players.LocalPlayer
		local owner = game.Players:GetPlayerByUserId(...)
		local head = owner.Character.Head
		local camera = workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Custom
		camera.CFrame = CFrame.lookAt(head.Position+Vector3.new(0,3,18),head.Position)
		return head:FindFirstChild("OwnerTag") ~= nil and (me.PlayerGui.Hud:FindFirstChild("Owner",true)~=nil)==(me==owner)
	]],
			a.UserId
		),
		"targa o menu"
	)
end
task.wait(0.3)
assert(
	client([[
	local model = workspace:FindFirstChild("owner_halo")
	local head = game.Players.LocalPlayer.Character.Head
	return model ~= nil and head.OwnerTag.Enabled and (model:GetPivot().Position-head.Position).Magnitude < 2
]]),
	"manca l'aureola o la targa"
)
assert(headless.client(b, "return workspace:FindFirstChild('owner_halo')==nil"))
headless.client(a, "game.ReplicatedStorage.Owner:FireServer('NoHalo')")
task.wait(0.4)
assert(client("return workspace:FindFirstChild('owner_halo')==nil"))
headless.client(a, "game.ReplicatedStorage.Owner:FireServer('NoHalo')")
task.wait(0.4)
assert(client("return workspace:FindFirstChild('owner_halo')~=nil"))
headless.client(a, [[game:GetService("UserInputService").TouchEnabled = false]])
headless.gamepad(a, Enum.UserInputType.Gamepad1, true)
hit(Key.DPadUp)
hit(Key.ButtonA)
task.wait(0.5)
reachAll("menu")
client("gs.SelectedObject = hud:FindFirstChild('Owner',true)")
hit(Key.ButtonA)
task.wait(0.6)
for _, name in
	{
		"MESSAGES",
		"WORLD",
		"LOGS",
		"ADMINS",
		"ECONOMY",
		"LOOKUP",
		"CODES",
		"FEEDBACK",
		"REVENUE",
		"PERF",
		"PLAYERS",
		"BUFFS",
		"VFX",
		"EVENTS",
	}
do
	if client("return hud.OwnerPanel:FindFirstChild(...,true).BackgroundColor3 ~= Color3.fromHex('7AD81E')", name) then
		client("gs.SelectedObject = hud.OwnerPanel:FindFirstChild(...,true)", name)
		hit(Key.ButtonA)
		task.wait(0.4)
	end
	reachAll(name)
	hit(Key.ButtonR1)
	task.wait(0.4)
end
client("gs.SelectedObject = hud.OwnerPanel:FindFirstChild('PLAYERS',true)")
hit(Key.ButtonA)
client("gs.SelectedObject = hud.OwnerPanel:FindFirstChild('kick',true)")
hit(Key.ButtonA)
reachAll("kick")
hit(Key.ButtonB)
task.wait(0.4)
assert(client("return require(game.Players.LocalPlayer.PlayerScripts.Client.Ui).window == nil"))
assert(#faults == 0, table.concat(faults, ", "))
print("creatore sul client ok")
