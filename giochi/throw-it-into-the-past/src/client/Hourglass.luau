--!strict
-- La Clessidra gigante: come è fatta in ogni materiale e come si muove quando la si capovolge al volo.
-- Un giro: ci si accuccia, la si scaglia in alto, fa mezzo giro, la si riprende e la sabbia ricomincia a scendere.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Alive = require(script.Parent.Alive)
local Config = require(ReplicatedStorage.Shared.Config)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build
local glow = require(ReplicatedStorage.Shared.Glow)

local WHITE = Color3.new(1, 1, 1)
local TALL = 3 -- il modello a grandezza 1
-- I pezzi del modello "hourglass", in ordine: vetro, sabbia, sabbia accesa, metallo, granelli in volo, telaio, gemme
local SAND, LIGHT, METAL, GRAINS, FRAME, GEMS = 2, 3, 4, 5, 6, 7

local Hourglass = {
	CATCH = 0.62, -- secondi dal comando a quando torna in mano
}

function Hourglass.size(index: number): number
	return 1.75 + 0.07 * index
end

-- Dipinge un modello "hourglass" appena costruito con il materiale della clessidra `index`.
function Hourglass.paint(model: Model, index: number)
	local info = Config.hourglasses[index]
	local frame, trim, grains = Color3.fromHex(info.frame), Color3.fromHex(info.trim), Color3.fromHex(info.grains)
	for place, part in model:GetChildren() :: { any } do
		if place == SAND then
			part.Color = grains:Lerp(frame, 0.22)
		elseif place == LIGHT or place == GRAINS then
			part.Color = glow(grains)
		elseif place == METAL then
			part.Color = trim
		elseif place == FRAME then
			part.Color = frame
		elseif place == GEMS then
			part.Color = glow(grains:Lerp(WHITE, 0.35))
		end
	end
end

local function smooth(value: number): number
	local x = math.clamp(value, 0, 1)
	return x * x * (3 - 2 * x)
end

export type Pose = { lift: number, turn: number, arms: number, spine: number, crouch: number, squash: number }

-- Il movimento a `time` secondi dal comando. `lift` in studs, `turn` in mezzi giri (0-1), braccia e schiena in gradi.
function Hourglass.motion(time: number): Pose
	local catch = Hourglass.CATCH
	local dip = math.sin(math.clamp(time / 0.2, 0, 1) * math.pi) -- si carica sulle gambe
	local fly = math.clamp((time - 0.14) / (catch - 0.14), 0, 1)
	local after = math.clamp(time - catch, 0, 9) -- ferma da un pezzo: `math.huge` darebbe cos(inf)
	local hit = if time >= catch then math.exp(-7 * after) else 0
	return {
		lift = -0.9 * dip * (1 - fly) + 3.6 * 4 * fly * (1 - fly) - hit * 0.9 * math.cos(after * 16),
		turn = smooth(fly),
		arms = 172 - 26 * dip * (1 - fly) + 12 * math.sin(fly * math.pi) - 14 * hit * math.cos(after * 16),
		spine = 10 * dip * (1 - fly) - 7 * math.sin(fly * math.pi) + 8 * hit,
		crouch = 0.55 * dip * (1 - fly) + 0.5 * hit * math.abs(math.cos(after * 12)),
		squash = hit * 0.16 * math.cos(after * 18),
	}
end

export type Glass = {
	model: Model,
	height: number,
	put: (center: CFrame, turn: number, squash: number, time: number) -> (),
	destroy: () -> (),
}

-- `own`: quella di chi gioca è sempre completa, le altre seguono la grafica leggera.
function Hourglass.new(index: number, own: boolean): Glass
	local info = Config.hourglasses[index]
	local scale = Hourglass.size(index)
	local model = build("hourglass", CFrame.identity, 1)
	Hourglass.paint(model, index)
	local parts = model:GetChildren() :: { any }
	local rests: { { frame: CFrame, size: Vector3 } } = {}
	for place, part in parts do
		part.Size *= scale
		part.CastShadow = place == FRAME
		rests[place] = { frame = CFrame.new(part.Position * scale) * part.CFrame.Rotation, size = part.Size }
	end
	-- dalla seconda forma in su, cristalli che girano attorno alla strozzatura: più la clessidra è grande, più sono
	local moons: { Part } = {}
	for number = 1, if own or not Alive.light then (info.shape - 1) * 5 else 0 do
		local moon = Instance.new("Part")
		moon.Material = Enum.Material.Neon
		moon.Color = glow(Color3.fromHex(if number % 2 == 0 then info.trim else info.grains))
		moon.Size = Vector3.new(0.3, 0.6, 0.3)
		moon.Anchored = true
		moon.CanCollide, moon.CanTouch, moon.CanQuery, moon.CastShadow = false, false, false, false
		moon.Parent = model
		moons[number] = moon
	end
	local stretched = 0
	return {
		model = model,
		height = TALL * scale,
		put = function(center, turn, squash, time)
			local tilt = CFrame.Angles(0, 0, turn * math.pi)
			-- la sabbia sta sempre dalla parte giusta: a metà giro passa dall'altra ampolla
			local level = if turn > 0.5 then CFrame.Angles(0, 0, (turn - 1) * math.pi) else tilt
			if math.abs(squash) < 0.004 then
				squash = 0
			end
			local resize, stretch = squash ~= stretched, Vector3.new(1 + squash, 1 - squash, 1 + squash)
			stretched = squash
			for place, part in parts do
				local rest = rests[place]
				local inside = place == SAND or place == LIGHT or place == GRAINS
				local swirl = if place == GRAINS then CFrame.Angles(0, time * 4, 0) else CFrame.identity
				if resize then
					part.Size = rest.size * stretch
				end
				part.CFrame = center * (if inside then level else tilt) * swirl * rest.frame
			end
			for number, moon in moons do
				local ring = (number - 1) // 5
				local angle = time * (1.6 + ring * 0.5) * (if ring % 2 == 0 then 1 else -1) + number * math.pi * 0.4
				moon.CFrame = center
					* CFrame.Angles(0.35 * (ring - 1), 0, 0.5 - ring * 0.5)
					* CFrame.Angles(0, angle, 0)
					* CFrame.new(scale * (1.35 + ring * 0.28), math.sin(time * 3 + number) * 0.25, 0)
			end
		end,
		destroy = function()
			model:Destroy()
		end,
	}
end

return Hourglass
