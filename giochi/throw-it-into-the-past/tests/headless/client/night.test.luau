-- Notte al museo: il sole cala, i reperti vicini scendono a passeggiare senza scontrarsi, e all'alba tornano al loro posto.
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local a = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
require("./ready")
task.wait(1)
local Config = require(rs.Shared.Config)
local plot
for _, each in workspace.Map:GetChildren() do
	if each:GetAttribute("Owner") == a.UserId then
		plot = each
	end
end
for index = 1, 8 do
	plot.Finds:SetAttribute(`{Config.objects[index].id}_{Config.eras[4].id}`, `2,{index % 3 + 1},1`)
end
-- lo stesso istante per tutta la prova: prima giorno, poi notte piena, poi di nuovo giorno
local function set(night)
	headless.client(
		a,
		[[
		local Config = require(game.ReplicatedStorage.Shared.Config)
		require(game.ReplicatedStorage.Shared.Rules).guardianAt = function() end -- quando c'è lui la notte non cala
		Config.night.dusk = 3
		Config.night.from = workspace:GetServerTimeNow() % Config.eventTiming.every + ]]
			.. (if night then "0" else "-600")
	)
end
set(false)
-- i reperti stanno sotto terra: ci si va
local Hall = require(rs.Shared.Hall)
local floor = Hall.floorOf(4)
local under = -Hall.DROP * (floor - 1)
a.Character:PivotTo(Hall.floor(Hall.origin(tonumber(string.match(plot.Name, "%d+"))), floor) * CFrame.new(0, 5, 0))
headless.client(
	a,
	"local plot, floor = ... require(game.Players.LocalPlayer.PlayerScripts.Client.Museum).expect(plot, floor)",
	plot,
	floor
)
task.wait(5)
local MEASURE = [[
	local root = game.Players.LocalPlayer
	local plot
	for _, each in workspace.Map:GetChildren() do
		if each:GetAttribute("Owner") == root.UserId then plot = each end
	end
	local spots, count = {}, 0
	for _, model in plot.Artifacts:GetChildren() do
		local pad = plot.Pedestals:FindFirstChild(model.Name)
		local at, home = model:GetPivot().Position, pad:GetPivot().Position
		local away = ((at - home) * Vector3.new(1, 0, 1)).Magnitude
		count += 1
		table.insert(spots, { x = at.X, y = at.Y, z = at.Z, away = away })
	end
	return { spots = spots, clock = game.Lighting.ClockTime, walking = require(root.PlayerScripts.Client.Effects).walking }
]]
local function closest(spots)
	local best = math.huge
	for i = 1, #spots do
		for j = i + 1, #spots do
			best = math.min(best, math.sqrt((spots[i].x - spots[j].x) ^ 2 + (spots[i].z - spots[j].z) ^ 2))
		end
	end
	return best
end
headless.client(
	a,
	[[
	local plot
	for _, each in workspace.Map:GetChildren() do
		if each:GetAttribute("Owner") == game.Players.LocalPlayer.UserId then plot = each end
	end
	local at = Vector3.zero
	for _, model in plot.Artifacts:GetChildren() do at += model:GetPivot().Position / 8 end
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	game:GetService("RunService"):BindToRenderStep("spia", 9999, function()
		workspace.CurrentCamera.CFrame = CFrame.lookAt(at + Vector3.new(4, 24, 40), at)
	end)
]]
)
local day = headless.client(a, MEASURE)
assert(#day.spots == 8 and not day.walking and day.clock > 12, `non è giorno: {day.clock}`)
for _, spot in day.spots do
	assert(spot.away < 0.1, "di giorno un reperto è a spasso")
end
set(true)
task.wait(6)
for turn = 1, 4 do
	local night = headless.client(a, MEASURE)
	assert(night.walking and math.min(night.clock, 24 - night.clock) < 0.01, `non è notte: {night.clock}`)
	assert(closest(night.spots) > 13, `due reperti si scontrano: {closest(night.spots)}`)
	for _, spot in night.spots do
		assert(spot.away > 6 and spot.away < 9.2, `passo fuori dal corridoio: {spot.away}`)
		assert(spot.y - under > 0.9 and spot.y - under < 2.6, `non cammina per terra: {spot.y - under}`)
	end
	if turn == 1 then
		headless.screenshot(a, { Path = "42-notte", Scale = 1 })
	end
	task.wait(2.3)
end
set(false)
task.wait(3)
local dawn = headless.client(a, MEASURE)
assert(not dawn.walking and math.abs(dawn.clock - day.clock) < 0.01, "il giorno non torna")
for _, spot in dawn.spots do
	assert(spot.away < 0.1, "all'alba un reperto non è al suo posto")
end
print("notte ok")
