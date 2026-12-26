-- I reperti vicini passeggiano sempre, senza scontrarsi, e chi è lontano sta al suo posto. Ed è sempre giorno.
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
task.wait(7) -- fermi 4 secondi, poi saltano giù dal piedistallo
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
	return { spots = spots, clock = game.Lighting.ClockTime }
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
for turn = 1, 4 do
	local now = headless.client(a, MEASURE)
	assert(#now.spots == 8 and now.clock > 8 and now.clock < 18, `non è giorno: {now.clock}`)
	assert(closest(now.spots) > 13, `due reperti si scontrano: {closest(now.spots)}`)
	for _, spot in now.spots do
		assert(spot.away > 6 and spot.away < 9.2, `passo fuori dal corridoio: {spot.away}`)
		assert(spot.y - under > 0.9 and spot.y - under < 2.6, `non cammina per terra: {spot.y - under}`)
	end
	if turn == 1 then
		headless.screenshot(a, { Path = "42-risveglio", Scale = 1 })
	end
	task.wait(2.3)
end
headless.client(
	a,
	[[
	game:GetService("RunService"):UnbindFromRenderStep("spia")
	game:GetService("RunService"):BindToRenderStep("lontano", 9999, function()
		workspace.CurrentCamera.CFrame = CFrame.new(0, 400, 0)
	end)
]]
)
task.wait(3)
for _, spot in headless.client(a, MEASURE).spots do
	assert(spot.away < 0.1, "chi è lontano non torna al suo posto")
end
print("risveglio ok")
