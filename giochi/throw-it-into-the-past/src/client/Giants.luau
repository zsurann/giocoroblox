--!strict
-- I giganti all'orizzonte: dinosauri dal collo lungo e mammut camminano dietro le scene d'epoca, le balene di stelle
-- nuotano in cielo. Seguono l'orologio del server, così gli amici vedono la stessa cosa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

type Giant = {
	name: string,
	scale: number,
	radius: number,
	y: number,
	pace: number, -- stud al secondo; negativo gira al contrario
	start: number, -- in giri
	step: number, -- passi al secondo
	sway: number, -- quanto ondeggia, in radianti
	rise: number, -- quanto sale e scende
}
local HERD: { Giant } = {
	{
		name = "giant_longneck",
		scale = 1.7,
		radius = 600,
		y = 0,
		pace = 9,
		start = 0,
		step = 0.45,
		sway = 0.035,
		rise = 1.4,
	},
	{
		name = "giant_longneck",
		scale = 1,
		radius = 575,
		y = 0,
		pace = 9,
		start = -0.035,
		step = 0.8,
		sway = 0.05,
		rise = 1.2,
	},
	{
		name = "giant_mammoth",
		scale = 1.5,
		radius = 610,
		y = 0,
		pace = -8,
		start = 0.5,
		step = 0.5,
		sway = 0.04,
		rise = 1.2,
	},
	{
		name = "giant_mammoth",
		scale = 0.8,
		radius = 580,
		y = 0,
		pace = -8,
		start = 0.53,
		step = 0.9,
		sway = 0.05,
		rise = 1,
	},
	{
		name = "giant_starwhale",
		scale = 1.5,
		radius = 400,
		y = 215,
		pace = 16,
		start = 0.2,
		step = 0.08,
		sway = 0.12,
		rise = 16,
	},
	{
		name = "giant_starwhale",
		scale = 0.7,
		radius = 350,
		y = 190,
		pace = 16,
		start = 0.165,
		step = 0.13,
		sway = 0.16,
		rise = 12,
	},
}

local folder = Instance.new("Folder")
folder.Name = "Giants"
folder.Parent = workspace
local herd: { { giant: Giant, model: Model, entry: any } } = {}
for _, giant in HERD do
	if Meshes.models[giant.name] then
		local model = build(giant.name, CFrame.identity, giant.scale)
		for _, piece in model:GetChildren() :: { any } do
			piece.CastShadow = false
		end
		model.Parent = folder
		table.insert(herd, { giant = giant, model = model, entry = Alive.entry(model) })
	end
end

local frame = 0
RunService.RenderStepped:Connect(function()
	frame += 1
	local camera = workspace.CurrentCamera
	if not camera or math.abs(camera.CFrame.Position.Y) > 1000 or Alive.light and frame % 3 ~= 0 then
		return
	end
	local now = workspace:GetServerTimeNow()
	for _, each in herd do
		local giant = each.giant
		local angle = (giant.start + now * giant.pace / (2 * math.pi * giant.radius)) % 1 * 2 * math.pi
		local beat = now * giant.step * 2 * math.pi
		local ahead = if giant.pace > 0 then math.pi / 2 else -math.pi / 2 -- i modelli guardano +Z
		each.model:PivotTo(
			CFrame.Angles(0, angle, 0)
				* CFrame.new(0, giant.y + math.abs(math.sin(beat / 2)) * giant.rise, giant.radius)
				* CFrame.Angles(0, ahead, 0)
				* CFrame.Angles(math.sin(beat) * giant.sway / 2, 0, math.cos(beat / 2) * giant.sway)
		)
		Alive.pose(each.entry, now)
	end
end)

return {}
