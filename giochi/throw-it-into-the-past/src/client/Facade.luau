--!strict
-- Il museo che si ricostruisce dopo una rinascita: ogni parte nuova (World.grow) esce da terra una dopo l'altra, dal cancello alla
-- pedana, supera di poco la sua altezza e si assesta con uno sbuffo e una nota. È solo uno spettacolo: le collisioni non si toccano.

local TweenService = game:GetService("TweenService")

local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Alive = require(script.Parent.Alive)
local Effects = require(script.Parent.Effects)
local Lens = require(script.Parent.Lens)
local Sound = require(script.Parent.Sound)

local WAIT = 3.1 -- il colpo della scena di rinascita (Moments): prima, al loro posto, c'è solo la sabbia
local SPREAD, RISE, DEEP = 1.3, 0.6, 34
local SKY_RISE, SKY_DEEP = 2.2, 118 -- il cielo del Paradosso sorge per ultimo e più piano, da sotto l'orizzonte

local function rebuild(plot: Model)
	local growth = plot:WaitForChild("Growth")
	local start = os.clock()
	while #growth:GetChildren() < ((growth:GetAttribute("Count") or 1) :: number) and os.clock() - start < 2 do
		task.wait()
	end
	if Lens.calm then
		return -- chi preferisce poco movimento trova il museo nuovo già in piedi
	end
	local gate = (plot:FindFirstChild("Sign") :: BasePart).Position
	local rising: { { model: Model, home: CFrame, far: number, sky: boolean, done: boolean } } = {}
	local most = 1
	for _, model in growth:GetChildren() :: { any } do
		Alive.ready(model)
		local home = model:GetPivot()
		local far, sky = (home.Position - gate).Magnitude, string.sub(model.Name, 1, 4) == "sky_"
		most = if sky then most else math.max(most, far)
		table.insert(rising, { model = model, home = home, far = far, sky = sky, done = false })
		model:PivotTo(home - Vector3.new(0, if sky then SKY_DEEP else DEEP, 0))
	end
	task.wait(math.max(0, WAIT - (os.clock() - start)))
	local camera = workspace.CurrentCamera
	local near = camera ~= nil and (camera.CFrame.Position - gate).Magnitude < 260
	local notes = 0
	Effects.animate(SPREAD + SKY_RISE, function(_, time)
		for _, item in rising do
			local share = if item.sky then (time - 0.35) / SKY_RISE else (time - item.far / most * SPREAD) / RISE
			if item.done or share <= 0 or not item.model.Parent then
				continue
			end
			local up = TweenService:GetValue(math.min(share, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			item.model:PivotTo(item.home - Vector3.new(0, (if item.sky then SKY_DEEP else DEEP) * (1 - up), 0))
			if share >= 1 then
				item.done = true
				notes += 1
				if near and not item.sky and notes % 6 == 1 then
					Sound.play("tick", 0.7 + notes * 0.012, 0.8)
					if not Alive.light then
						Effects.puff(Vector3.new(item.home.X, 1.5, item.home.Z))
					end
				end
			end
		end
	end)
	for _, item in rising do -- qualunque cosa sia successa, tutto al suo posto
		if item.model.Parent then
			item.model:PivotTo(item.home)
		end
	end
end

for index = 1, Config.maxPlayers do
	task.spawn(function()
		local plot = workspace:WaitForChild("Map"):WaitForChild(`Plot{index}`) :: Model
		plot:GetAttributeChangedSignal("Grown"):Connect(function()
			rebuild(plot)
		end)
	end)
end

return {}
