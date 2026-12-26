-- Uno scambio intero toccando i pulsanti veri, tra tablet e telefono.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.viewport = Vector2.new(1024, 768)
require("./quick")
for _, player in { a, b } do
	headless.client(player, "game:GetService('UserInputService').TouchEnabled = true")
end
task.wait(1.5)
a:SetAttribute("CanTrade", true)
b:SetAttribute("CanTrade", true)

local function press(player, name)
	local center = headless.client(
		player,
		[[
		for _, b in game.Players.LocalPlayer.PlayerGui.Hud:GetDescendants() do
			if b.Name == ... and b:IsA("GuiButton") then -- anche i modelli nelle vetrine si chiamano come i reperti
				return b.AbsolutePosition + b.AbsoluteSize / 2
			end
		end
		error("manca il pulsante " .. ...)
	]],
		name
	)
	headless.tap(player, center)
	task.wait(0.25)
end
local function first(player)
	return headless.client(
		player,
		[[for _, b in game.Players.LocalPlayer.PlayerGui.Hud.DealPanel:GetDescendants() do
			if b:IsA("TextButton") and string.find(b.Name, "_") then return b.Name end
		end]]
	)
end
local function has(player, name)
	return headless.client(
		player,
		"return game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild(..., true) ~= nil",
		name
	)
end

for _, player in { a, b } do
	headless.client(player, "game.ReplicatedStorage.Throw:FireServer(workspace:GetServerTimeNow())")
end
task.wait(Rules.show(2, true).total + 0.5)
press(a, "Menu")
press(a, "TradeButton")
press(a, "Ask")
press(a, "Close")
assert(has(b, "TradeRequest"), "la richiesta non compare")
headless.screenshot(b, { Path = "9-tablet-richiesta" })
press(b, "ask")
assert(has(a, "DealPanel") and has(b, "DealPanel"), "la trattativa non si apre")
local before = a.leaderstats.Finds.Value + b.leaderstats.Finds.Value
press(a, first(a))
press(b, first(b))
press(a, "Ready")
headless.viewport = Vector2.new(844, 390)
task.wait(0.2)
headless.screenshot(a, { Path = "10-telefono-scambio", Scale = 2 })
press(b, "Ready")
headless.datastore.configure({ latencyMs = 1000 })
task.wait(4.5)
headless.screenshot(a, { Path = "11-telefono-salvataggio", Scale = 2 })
task.wait(4)
headless.datastore.configure({ latencyMs = 0 })
assert(not has(a, "DealPanel") and not has(b, "DealPanel"), "la trattativa non si chiude")
assert(a.leaderstats.Finds.Value + b.leaderstats.Finds.Value == before, "lo scambio ha creato o perso reperti")
press(a, "Menu")
press(a, "TradeButton")
press(a, "Close")
assert(not has(a, "PlayersPanel"))
press(a, "Menu")
press(a, "TradeButton")
press(a, "History")
headless.screenshot(a, { Path = "12-telefono-storico", Scale = 2 })
assert(has(a, "HistoryPanel") and has(a, "Older"), "lo scambio appena fatto non è nello storico")
press(a, "Close")
print("scambio dall'interfaccia ok")
