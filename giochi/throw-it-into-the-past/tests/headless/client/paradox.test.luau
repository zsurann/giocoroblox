-- Il Paradosso: la finestra su telefono, tablet e televisore; poi quello vero, chiesto al server: si perde ciò che si deve,
-- la scena finisce pulita e dietro al museo resta il cielo nuovo, visibile a tutti.
local Players = game:GetService("Players")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local a = Players:GetPlayers()[1]
require("./moment")("paradox", Vector2.new(844, 390), nil, 2.9)
local function client(source, ...)
	return headless.client(a, "local client = game.Players.LocalPlayer.PlayerScripts.Client\n" .. source, ...)
end
assert(client("return workspace:FindFirstChild('OtherSelf', true) == nil"), "l'altro sé resta nel mondo")

headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
for name, view in { telefono = Vector2.new(844, 390), tablet = Vector2.new(1024, 768), tv = Vector2.new(1920, 1080) } do
	headless.viewport = view
	task.wait(0.3)
	local ready = name ~= "telefono"
	client(
		[[
		local save = require(game.ReplicatedStorage.Shared.Rules).newSave()
		save.rebirths = if ... then 12 else 4
		require(client.Paradox).open(save)
	]],
		ready
	)
	task.wait(0.8)
	headless.screenshot(a, { Path = `paradosso-{name}`, Scale = 2 })
	local words = client([[
		local panel = game.Players.LocalPlayer.PlayerGui:FindFirstChild("ParadoxPanel", true)
		local list = {}
		for _, item in panel:GetDescendants() do
			if item:IsA("TextLabel") then table.insert(list, item.Text) end
		end
		return table.concat(list, "|")
	]])
	assert(string.find(words, if ready then "BREAK TIME!" else "NOT YET"), words)
	assert(string.find(words, "x10", 1, true) and string.find(words, "ENDLESS SUNSET"), words)
	headless.tap(
		a,
		client([[
			local cross = game.Players.LocalPlayer.PlayerGui:FindFirstChild("ParadoxPanel", true):FindFirstChild("Close", true)
			return cross.AbsolutePosition + cross.AbsoluteSize / 2
		]])
	)
	task.wait(0.6)
	assert(
		client("return game.Players.LocalPlayer.PlayerGui:FindFirstChild('ParadoxPanel', true) == nil"),
		"la X non chiude"
	)
end

local plot
for index = 1, Config.maxPlayers do
	local model = workspace.Map[`Plot{index}`]
	plot = if model:GetAttribute("Owner") == a.UserId then model else plot
end
client("game.ReplicatedStorage.Paradox:FireServer()")
task.wait(0.5)
assert(not plot.Growth:FindFirstChild("sky_1"), "un Paradosso senza rinascite")
Config.paradox.first = 0
headless.client(a, "require(game.ReplicatedStorage.Shared.Config).paradox.first = 0")
client("game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)")
client("game.ReplicatedStorage.Paradox:FireServer()")
task.wait(0.5)
Config.paradox.first = 10
local home = plot.Growth.sky_1:GetPivot().Position
task.wait(1.5)
assert(client("return _G.save.paradoxes == 1 and _G.save.rebirths == 0 and _G.save.cash < 1000"), "il salvataggio")
local down = client(`return workspace.Map.{plot.Name}.Growth.sky_1:GetPivot().Position.Y`)
assert(down < home.Y - 60, `il cielo non parte da sotto: {down}`)
task.wait(8.5)
assert((client(`return workspace.Map.{plot.Name}.Growth.sky_1:GetPivot().Position`) - home).Magnitude < 0.1, "il cielo")
assert(client("return workspace.CurrentCamera.CameraType.Name") == "Custom", "la camera non torna")
assert(client("return game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored") == false, "resta fermo")
print("paradosso ok")
