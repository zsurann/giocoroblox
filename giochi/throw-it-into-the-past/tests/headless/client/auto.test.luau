-- AUTO lancia da solo, si spegne toccandolo o aprendo una finestra; la propria scoperta fa comparire lo striscione.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local rs = game:GetService("ReplicatedStorage")
local Config = require(rs.Shared.Config)
local a = game:GetService("Players"):GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
require("./quick")
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
task.wait(1)
local function gui(source, ...)
	return headless.client(a, "local hud = game.Players.LocalPlayer.PlayerGui.Hud " .. source, ...)
end
local function press(name)
	headless.tap(a, gui("local b = hud:FindFirstChild(..., true) return b.AbsolutePosition + b.AbsoluteSize / 2", name))
	task.wait(0.3)
end
local function auto()
	return headless.client(a, "return require(game.Players.LocalPlayer.PlayerScripts.Client.Hud).auto")
end
local function until_(limit, done)
	local waited = 0
	while not done() do
		waited += task.wait(0.1)
		assert(waited < limit, `niente dopo {limit} secondi`)
	end
end

assert(not gui("return hud:FindFirstChild('Auto', true).Visible"), "AUTO prima della prima scoperta confonde")
headless.client(a, "game.ReplicatedStorage.Throw:FireServer(workspace:GetServerTimeNow())")
until_(20, function()
	return gui("return hud:FindFirstChild('News') ~= nil")
end)
local throws = 0
rs.Throw.OnServerEvent:Connect(function()
	throws += 1
end)
press("Auto")
assert(auto(), "AUTO non si accende")
until_(8, function()
	return throws == 1
end)
until_(30, function()
	return throws == 2
end)
press("AutoStop")
assert(not auto(), "AUTO non si spegne durante il lancio")
until_(25, function()
	return gui("return hud:FindFirstChild('Dock', true).Parent.Visible")
end)
task.wait(0.5)
press("Auto")
assert(auto())
press("Book")
assert(not auto(), "con una finestra aperta AUTO deve spegnersi")
press("Close")
task.wait(4)
assert(throws == 2, "AUTO lancia ancora")
print("auto ok")
