--!strict
-- I visitatori del museo: entrano dallo squarcio, girano attorno al recinto, dicono cosa vorrebbero vedere e se ne vanno.
-- Il server decide chi viene, cosa vuole e quanto paga (attributo "Visit"); qui camminano, uguali per tutti, sull'ora del server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Alive = require(script.Parent.Alive)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Parent.Effects)
local Flair = require(script.Parent.Flair)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

local STOPS, PAUSE = 5, 5 -- quante volte si ferma a guardare, e per quanti secondi
local LANE = Vector3.new(50, 0, 44) -- la passeggiata, tra i cordoni e le colonne
local FRONT = 52.5 -- dal lato della pedana si passa davanti alle bancarelle
local BUBBLE = UDim2.fromScale(13, 3.4)
local ENTRY = 1.2 -- secondi per comparire
local SEEN = 260 -- oltre, non si disegna
local GOLD = Color3.fromHex("FFD23F")

type Leg = { from: Vector3, to: Vector3, start: number, stop: number } -- da `stop` alla gamba dopo sta fermo
type Walker = {
	visit: Rules.Visit,
	model: Model,
	entry: any,
	legs: { Leg },
	origin: CFrame,
	bubble: BillboardGui,
	words: TextLabel,
	turn: number, -- dove guarda, radianti
	left: boolean, -- i saluti sono già cominciati
	gone: boolean, -- la sabbia lo sta già riportando via
	at: Vector3,
}

local Visitors = {}
Visitors.onChange = nil :: ((Rules.Visit?) -> ())? -- la visita nel proprio museo

local player = Players.LocalPlayer
local walkers: { [number]: Walker } = {}

-- Il giro attorno al recinto, una sosta per lato, sempre lo stesso per lo stesso visitatore.
local function route(visit: Rules.Visit): { Leg }
	local random = Random.new(visit.from)
	local way = if random:NextNumber() < 0.5 then -1 else 1
	local x, z = LANE.X * way, LANE.Z
	local function some(most: number): number
		return random:NextNumber(-most, most)
	end
	local points = { -- a coppie: dove svolta, dove si ferma
		Vector3.new(0, 0, Hall.GATE + 2),
		Vector3.new(0, 0, -z),
		Vector3.new(way * random:NextNumber(10, 34), 0, -z),
		Vector3.new(x, 0, -z),
		Vector3.new(x, 0, some(26)),
		Vector3.new(x, 0, FRONT),
		Vector3.new(some(30), 0, FRONT),
		Vector3.new(-x, 0, FRONT),
		Vector3.new(-x, 0, some(26)),
		Vector3.new(-x, 0, -z),
		Vector3.new(-way * random:NextNumber(10, 34), 0, -z),
	}
	local long = 0
	for index = 2, #points do
		long += (points[index] - points[index - 1]).Magnitude
	end
	local speed = long / (Config.visitor.stay - ENTRY - STOPS * PAUSE)
	local legs: { Leg } = {}
	local time = ENTRY
	for index = 2, #points do
		local stop = time + (points[index] - points[index - 1]).Magnitude / speed
		table.insert(legs, { from = points[index - 1], to = points[index], start = time, stop = stop })
		time = stop + (if index % 2 == 1 then PAUSE else 0)
	end
	return legs
end

-- Dove sta dopo `time` secondi, verso dove va, e se cammina.
local function whereAt(legs: { Leg }, time: number): (Vector3, Vector3, boolean)
	for index = #legs, 1, -1 do
		local leg = legs[index]
		if time >= leg.start then
			local walking = time < leg.stop and (leg.to - leg.from).Magnitude > 0.1
			local progress = math.clamp((time - leg.start) / math.max(leg.stop - leg.start, 1e-3), 0, 1)
			return leg.from:Lerp(leg.to, progress), leg.to - leg.from, walking
		end
	end
	return legs[1].from, legs[1].to - legs[1].from, false
end

local function drop(index: number)
	local walker = walkers[index]
	if walker then
		walkers[index] = nil
		walker.model:Destroy()
	end
end

local function speech(visit: Rules.Visit): string
	if visit.state == "walk" then
		return Rules.wishText(visit.wish)
	end
	local paid = EconomyMath.formatNumber(visit.paid)
	return if visit.state == "happy" then `WOW! Thank you! +${paid}` else `Nice museum! +${paid}`
end

local function enter(index: number, visit: Rules.Visit)
	local name = `visitor_{Config.eras[visit.era].id}`
	if not Meshes.models[name] then
		return
	end
	local origin = Hall.origin(index)
	local model = build(name, origin * CFrame.new(0, 1.1, Hall.GATE + 2), 1)
	local head = model:FindFirstChildWhichIsA("BasePart") :: BasePart
	local bubble = Instance.new("BillboardGui")
	bubble.Name = "Wish"
	bubble.Size = BUBBLE
	bubble.StudsOffsetWorldSpace = Vector3.new(0, 7.4, 0)
	bubble.Adornee = head
	bubble.MaxDistance = 90
	bubble.LightInfluence = 0
	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.new(1, 1, 1)
	back.Parent = bubble
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.35, 0)
	corner.Parent = back
	local words = Instance.new("TextLabel")
	words.BackgroundTransparency = 1
	words.Position, words.Size = UDim2.fromScale(0.05, 0.12), UDim2.fromScale(0.9, 0.76)
	words.Font, words.TextScaled, words.TextWrapped = Enum.Font.FredokaOne, true, true
	words.TextColor3 = Color3.fromHex("1B1433")
	words.Text = speech(visit)
	words.Parent = back
	bubble.Parent = model
	model.Parent = workspace
	if workspace:GetServerTimeNow() - visit.from < ENTRY then -- arriva adesso, non c'era già
		Flair.sands(model:GetPivot().Position, true, 1)
		bubble.Size = UDim2.new()
		TweenService:Create(
			bubble,
			TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.5),
			{ Size = BUBBLE }
		):Play()
	end
	walkers[index] = {
		visit = visit,
		model = model,
		entry = Alive.entry(model),
		legs = route(visit),
		origin = origin,
		bubble = bubble,
		words = words,
		turn = 0,
		left = false,
		gone = false,
		at = Vector3.zero,
	}
end

local function read(index: number, plot: Instance)
	local visit = Rules.readVisit(plot:GetAttribute("Visit"))
	local walker = walkers[index]
	if not visit or Alive.light and plot:GetAttribute("Owner") ~= player.UserId then
		drop(index)
	elseif not walker or walker.visit.from ~= visit.from then
		drop(index)
		enter(index, visit)
	else
		walker.visit = visit
		walker.words.Text = speech(visit)
		walker.bubble.Size = UDim2.fromScale(7, 1.8) -- cambia idea: il fumetto sobbalza
		TweenService:Create(walker.bubble, TweenInfo.new(0.5, Enum.EasingStyle.Elastic), { Size = BUBBLE }):Play()
	end
	if plot:GetAttribute("Owner") == player.UserId and Visitors.onChange then
		Visitors.onChange(visit)
	end
end

for index = 1, Config.maxPlayers do
	task.spawn(function()
		local plot = workspace:WaitForChild("Map"):WaitForChild(`Plot{index}`)
		plot:GetAttributeChangedSignal("Visit"):Connect(function()
			read(index, plot)
		end)
		Alive.detail(plot, function()
			read(index, plot)
		end)
	end)
end

local function farewell(walker: Walker)
	walker.left = true
	local position = walker.model:GetPivot().Position + Vector3.new(0, 4, 0)
	if walker.visit.state == "happy" then
		Effects.confetti(position, 0.6)
		Effects.stars(position, GOLD, 2)
	end
	Effects.popup(position + Vector3.new(0, 3, 0), `+${EconomyMath.formatNumber(walker.visit.paid)}`)
	local camera = workspace.CurrentCamera
	if camera and (camera.CFrame.Position - position).Magnitude < 90 then
		Sound.play(if walker.visit.state == "happy" then "found" else "buy", 1.2)
	end
end

RunService.RenderStepped:Connect(function(delta)
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	local now = workspace:GetServerTimeNow()
	for _, walker in walkers do
		local visit, time = walker.visit, now - walker.visit.from
		if (walker.origin.Position - eye).Magnitude > SEEN then
			if walker.model.Parent then
				walker.model.Parent = nil
			end
			continue
		elseif not walker.model.Parent then
			walker.model.Parent = workspace
		end
		local at, ahead, walking = walker.at, Vector3.zero, false
		if visit.state == "walk" then
			at, ahead, walking = whereAt(walker.legs, time)
			walker.at = at
		elseif not walker.left then
			farewell(walker)
		end
		local spot = walker.origin * CFrame.new(at.X, 1.1, at.Z)
		local goal = walker.turn
		if walking then
			goal = math.atan2(ahead.X, ahead.Z)
		else -- fermo: guarda le creature, e chi gioca se gli sta accanto
			local to = walker.origin:PointToObjectSpace(eye) - Vector3.new(at.X, 0, at.Z)
			goal = if to.Magnitude < 24
				then math.atan2(to.X, to.Z)
				else math.atan2(-at.X, -at.Z) + math.sin(time * 0.6) * 0.5
		end
		local gap = (goal - walker.turn + math.pi) % (2 * math.pi) - math.pi
		walker.turn += gap * math.min(delta * 7, 1)
		local grown, up = 1, 0
		if visit.state == "walk" then
			grown = math.clamp(time / ENTRY, 0.05, 1)
		else -- saluta: salti di gioia, poi un vortice lo riporta nel suo tempo
			local left = visit.till - now
			up = if visit.state == "happy" then math.abs(math.sin(now * 7)) * 2.2 else 0
			if left < 1.2 then
				if not walker.gone then -- la sabbia lo riporta nel suo tempo
					walker.gone = true
					Flair.sands(spot.Position, false, 1)
				end
				grown = math.clamp(left / 1.2, 0.05, 1)
				up += (1 - grown) * 9
				walker.turn += delta * 22 * (1 - grown)
			end
		end
		if walker.model:GetScale() ~= grown then -- riscalare rifà ogni pezzo: solo quando cresce o se ne va
			walker.model:ScaleTo(grown)
		end
		walker.model:PivotTo(spot * CFrame.new(0, up, 0) * CFrame.Angles(0, walker.turn, 0))
		Alive.pose(walker.entry, if walking then now else 0)
	end
end)

return Visitors
