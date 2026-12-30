-- La Clessidra sul telefono, tutto vero anche sul server: si comincia, i giri danno forza, il granello accende la frenesia,
-- gli altri la vedono, STOP restituisce il personaggio.
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config = require(rs.Shared.Config)
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.viewport = Vector2.new(844, 390)
Config.hourglasses[1].sand = 40
for _, player in { a, b } do
	headless.client(
		player,
		"local Config = require(game.ReplicatedStorage.Shared.Config) Config.hourglasses[1].sand = 40"
	)
end
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
require("./ready")
task.wait(2)
local function client(player, code, ...)
	return headless.client(
		player,
		"local gui, Client = game.Players.LocalPlayer.PlayerGui.Hud, game.Players.LocalPlayer.PlayerScripts.Client "
			.. code,
		...
	)
end
local function press(name)
	headless.tap(
		a,
		client(a, "local b = gui:FindFirstChild(..., true) return b.AbsolutePosition + b.AbsoluteSize / 2", name)
	)
end
local function shot(name)
	headless.screenshot(a, { Path = "70-clessidra-" .. name, Scale = 2 })
end
local function free()
	return client(
		a,
		"return workspace.CurrentCamera.CameraType == Enum.CameraType.Custom and not game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored"
	)
end
local function glasses(player)
	return client(
		player,
		"local n = 0 for _, m in workspace:GetChildren() do if m.Name == 'hourglass' then n += 1 end end return n"
	)
end
b.Character:PivotTo(a.Character:GetPivot() * CFrame.new(12, 0, 0)) -- l'altro giocatore viene a guardare
-- TRAIN compare dopo la prima creatura
headless.client(a, "game.ReplicatedStorage.Throw:FireServer(workspace:GetServerTimeNow())")
require("./landed")(a)
press("Train")
task.wait(1.4)
assert(client(a, "return require(Client.Training).on and gui.Training.Visible") and not free(), "non ci si allena")
shot("inizio")
task.wait(1.5)
shot("giro")
assert(glasses(a) == 1 and glasses(b) == 1, `clessidre in vista: {glasses(a)} e {glasses(b)}`)
task.wait(1.5)
assert(client(a, "return tonumber(gui.Training.Force.Power.Text) or 0") >= 55, "la forza non sale")
local deadline = os.clock() + 8
while not client(a, "return gui:FindFirstChild('Grain', true) ~= nil") do
	assert(os.clock() < deadline, "il granello d'oro non compare")
	task.wait(0.1)
end
task.wait(0.4)
shot("granello")
press("Grain")
task.wait(1)
shot("frenesia")
assert(string.sub(a:GetAttribute("Flip"), -2) == ",1", "toccando il granello la frenesia non parte")
assert(not client(a, "return gui:FindFirstChild('Grain', true) ~= nil"), "il granello resta")
press("Stop")
task.wait(1)
assert(free() and a:GetAttribute("Flip") == nil, "STOP non ferma")
assert(glasses(a) == 0 and glasses(b) == 0, "la clessidra resta nel mondo")
shot("casa")
-- dalla Clessidra dritti al lancio (TRAIN, appena allenati, si nasconde: si torna con R)
headless.key(a, Enum.KeyCode.R, true)
headless.key(a, Enum.KeyCode.R, false)
task.wait(1)
assert(client(a, "return require(Client.Training).on"), "R non riporta alla Clessidra")
press("ThrowNow")
task.wait(0.7)
assert(client(a, "return require(Client.Hud).aiming"), "THROW dalla Clessidra non apre la mira")
shot("mira")
print("clessidra ok")
