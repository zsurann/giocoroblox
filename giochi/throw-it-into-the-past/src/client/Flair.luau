--!strict
-- I gesti del gioco: ogni cosa che si conquista, arriva o se ne va ha il suo, fatto della sua materia.
-- Tutti hanno un'attesa, un colpo e una coda, e durano poco: accompagnano, non fermano chi gioca.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Effects = require(script.Parent.Effects)
local Sound = require(script.Parent.Sound)
local Config = require(ReplicatedStorage.Shared.Config)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

local TURN = math.pi * 2
local WHITE = Color3.new(1, 1, 1)
local SAND = { "E8A93C", "F2BE5C", "FFC629" }
local flock = Effects.flock

local Flair = {}

local function hash(seed: number): number
	return math.sin(seed * 127.1 + 311.7) * 43758.5453 % 1
end
local function smooth(value: number): number
	local x = math.clamp(value, 0, 1)
	return x * x * (3 - 2 * x)
end
local function tones(color: Color3): { string }
	return { color:ToHex(), color:Lerp(WHITE, 0.3):ToHex() }
end

-- Dove poggia i piedi chi gioca, seguito mentre si muove.
local function feet(): (() -> Vector3)?
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return nil
	end
	return function()
		return root.Position - Vector3.new(0, 2.6, 0)
	end
end

-- Tre nastri di luce si avvitano dal basso e si chiudono in cima.
function Flair.helix(at: () -> Vector3, color: Color3, size: number, seconds: number)
	flock({
		shape = Enum.PartType.Ball,
		size = Vector3.one * 0.55 * size,
		colors = tones(color),
		count = 30,
		seconds = seconds,
	}, function(index, progress)
		local up = math.clamp(progress * 1.5 - index // 3 * 0.05, 0, 1)
		local angle = index % 3 / 3 * TURN + up * 8
		local radius = 3 * size * (1 - 0.8 * up ^ 2)
		return CFrame.new(at() + Vector3.new(math.cos(angle) * radius, up * 7 * size, math.sin(angle) * radius)),
			math.sin(up * math.pi) ^ 0.6 * (1 - index // 3 * 0.06)
	end)
end

-- Il lancio che si carica: schegge del colore dell'epoca si staccano da terra e precipitano a spirale nelle mani.
function Flair.gather(floor: Vector3, hands: Vector3, color: Color3, seconds: number)
	flock({
		shape = Enum.PartType.Block,
		size = Vector3.new(0.35, 0.35, 1.5),
		colors = tones(color),
		count = 36,
		seconds = seconds,
	}, function(index, progress)
		local pull = math.clamp(progress * 1.5 - hash(index) * 0.5, 0, 1) ^ 2.2
		local angle = index * 2.4 + pull * 5
		local radius = (7 + hash(index + 4) * 6) * (1 - pull)
		local spot = floor:Lerp(hands, pull) + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
		local lift = math.sin(pull * math.pi) * 1.5
		spot += Vector3.new(0, lift, 0)
		return if (hands - spot).Magnitude > 0.05 then CFrame.lookAt(spot, hands) else CFrame.new(spot),
			math.min(progress * 8, 1) * (1 - pull * 0.6)
	end)
end

-- Qualcuno arriva o torna nel suo tempo: un cerchio di sabbia si alza (o scende) attorno a lui e lo scopre.
function Flair.sands(floor: Vector3, arriving: boolean, size: number)
	Effects.shockwave(CFrame.new(floor + Vector3.new(0, 0.2, 0)), Color3.fromHex("FFE3A8"), 6 * size, 0.6)
	flock({
		shape = Enum.PartType.Block,
		size = Vector3.one * 0.5 * size,
		colors = SAND,
		count = 36,
		seconds = 1,
	}, function(index, progress)
		local along = if arriving then progress else 1 - progress
		local up = math.clamp(along * 1.4 - hash(index) * 0.4, 0, 1)
		local angle = index * 2.4 + progress * 9
		local radius = size * (2.2 + 1.6 * up)
		return CFrame.new(floor + Vector3.new(math.cos(angle) * radius, up * 8 * size, math.sin(angle) * radius))
			* CFrame.Angles(angle, index, 0),
			math.sin(progress * math.pi)
	end)
end

-- Scintille roventi: schizzano dall'incudine, cadono e rimbalzano a terra.
function Flair.sparks(position: Vector3, color: Color3, power: number)
	flock({
		shape = Enum.PartType.Block,
		size = Vector3.new(0.2, 0.2, 1.1),
		colors = { "FFF1B8", "FFB347", color:ToHex() },
		count = 21,
		seconds = 0.8,
	}, function(index, progress, time)
		local angle = index * 2.4
		local away = Vector3.new(math.cos(angle), 0, math.sin(angle)) * (8 + hash(index) * 16) * power
		local rise = (14 + hash(index + 2) * 18) * power
		local height = rise * time - 45 * time * time
		local fallen = height < -3
		local speed = away + Vector3.new(0, if fallen then 6 else rise - 90 * time, 0)
		local spot = position + away * time + Vector3.new(0, if fallen then -3 else height, 0)
		return CFrame.lookAt(spot, spot + speed), (1 - progress) ^ 0.5
	end)
end

-- La sabbia che riempie la capsula, o la luce che filtra mentre risale.
function Flair.pour(position: Vector3, down: boolean, color: Color3, seconds: number)
	flock({
		shape = Enum.PartType.Block,
		size = if down then Vector3.one * 0.45 else Vector3.new(0.18, 2.6, 0.18),
		colors = if down then SAND else tones(color),
		count = 42,
		seconds = seconds,
	}, function(index, progress, time)
		local along = (time * (if down then 1.6 else 0.9) + hash(index)) % 1
		local angle = index * 2.4 + (if down then time * 3 else 0)
		local radius = if down then 0.4 + 2.2 * (1 - along) ^ 3 else 1.6 + hash(index + 3) * 2.6
		local y = if down then 13 * (1 - along ^ 1.6) else along * 9
		return CFrame.new(position + Vector3.new(math.cos(angle) * radius, y, math.sin(angle) * radius)),
			math.min(progress * 6, (1 - progress) * 6, 1) * math.sin(along * math.pi) ^ 0.5
	end)
end

-- Braccio più forte: i nastri salgono fino al pugno e scoppiano sopra la testa.
function Flair.stronger(color: Color3)
	local at = feet()
	if at then
		Flair.helix(at, color, 1, 0.75)
		task.delay(0.5, function()
			local top = at() + Vector3.new(0, 7, 0)
			Effects.stars(top, color, 2)
			Effects.shockwave(CFrame.new(top), color, 9, 0.45)
			Sound.play("sparkle", 1.4, 0.6)
		end)
	end
end

-- La sacca cresce: si posa davanti a chi l'ha migliorata, l'oggetto nuovo piove dal cielo e ci cade dentro, lei fa un salto.
-- Se cambia veste (`form` diverso da `was`) sale girando sempre più forte e nel lampo diventa quella nuova. Poi torna in tasca.
local packing = false
function Flair.packed(objectId: string, was: number, form: number)
	local at = feet()
	local character = Players.LocalPlayer.Character
	if not at or not character or packing then
		return
	end
	packing = true
	local color = Color3.fromHex(Config.bag.forms[form].color)
	local model, bag = build(objectId, CFrame.identity, 0.75), build(`bag_{was}`, CFrame.identity, 1)
	model:ScaleTo(0.02)
	bag:ScaleTo(0.02)
	model.Parent, bag.Parent = workspace, workspace
	local inside, changed = false, was == form
	local swap = if changed then 0.75 else 1.55 -- il lampo del cambio di veste
	local total = swap + 0.95
	task.spawn(function()
		Effects.animate(total, function(_, time)
			local look = character:GetPivot().LookVector * Vector3.new(1, 0, 1)
			local leave = smooth((time - total + 0.35) / 0.35)
			local spot = at() + look * 5 * (1 - leave) + Vector3.new(0, 0.2, 0)
			local fall = math.clamp((time - 0.25) / 0.45, 0, 1)
			if model.Parent then
				model:ScaleTo(math.max(math.min(fall * 8, 1) * (1 - math.max(fall - 0.8, 0) * 4), 0.02))
				model:PivotTo(
					CFrame.new(spot + Vector3.new(0, 3 + 20 * (1 - fall ^ 2), 0)) * CFrame.Angles(fall * 5, time * 9, 0)
				)
			end
			if fall == 1 and not inside then
				inside = true
				model:Destroy()
				Effects.puff(spot)
				Effects.stars(spot + Vector3.new(0, 4.5, 0), color, 1.6)
				Effects.shake = math.max(Effects.shake, 0.4)
				Sound.play("slam", 1.5, 0.7)
				Sound.buzz("hit")
			end
			local spin = if was == form then 0 else math.clamp((time - 0.8) / (swap - 0.8), 0, 1)
			if time >= swap and not changed then
				changed = true
				bag:Destroy()
				bag = build(`bag_{form}`, CFrame.identity, 1)
				bag.Parent = workspace
				Effects.shockwave(CFrame.new(spot + Vector3.new(0, 4, 0)), color, 16, 0.6)
				Effects.shockwave(CFrame.new(spot), color, 11, 0.5)
				Effects.stars(spot + Vector3.new(0, 5, 0), color, 3)
				Effects.shake = math.max(Effects.shake, 0.8)
				Sound.play("jackpot", 1)
				Sound.buzz("hit")
			end
			-- quando l'oggetto entra si schiaccia e rimbalza; dopo il lampo ricade e rimbalza ancora
			local since = if was ~= form and time >= swap then time - swap else math.max(time - 0.7, 0)
			local hop = if since > 0 and (spin == 0 or time >= swap)
				then 1.6 * math.abs(math.sin(since * 8)) * math.exp(-4 * since)
				else 0
			local lift = 3 * smooth(spin) * (if time >= swap then math.max(1 - since * 4, 0) else 1)
			local size = math.min(time / 0.2, 1) * (1 + 0.15 * math.sin(math.min(since * 6, math.pi))) * (1 - leave)
			bag:ScaleTo(math.max(size, 0.02))
			bag:PivotTo(
				CFrame.lookAt(Vector3.zero, look) -- lo stemma guarda la camera, alle spalle del personaggio
						* CFrame.Angles(0, (if time < swap then spin ^ 3 * 30 else 0) + leave * 8, 0)
					+ spot
					+ Vector3.new(0, hop + lift + 3 * math.sin(leave * math.pi) + 2 * leave, 0)
			)
		end)
		model:Destroy()
		bag:Destroy()
		packing = false
		Effects.stars(at() + Vector3.new(0, 3, 0), color, 1)
		Sound.play("click", 1.8, 0.6)
	end)
end

-- Un'epoca premiata: una scala di anelli del suo colore sale, le tessere si alzano a colonna e parte la festa.
function Flair.collected(color: Color3)
	local at = feet()
	if not at then
		return
	end
	for step = 0, 3 do
		task.delay(step * 0.13, function()
			Effects.shockwave(
				CFrame.new(at() + Vector3.new(0, 0.2 + step * 2.4, 0)),
				color:Lerp(WHITE, step * 0.15),
				15 - step * 2.5,
				0.6
			)
			Sound.play("era", 1 + step * 0.22, 0.7)
		end)
	end
	flock({
		shape = Enum.PartType.Block,
		size = Vector3.new(1.3, 0.18, 1.3),
		colors = tones(color),
		count = 32,
		seconds = 1.5,
	}, function(index, progress)
		local up = math.clamp(progress * 1.4 - index / 32 * 0.4, 0, 1)
		local angle = index / 32 * TURN * 2 + up * 5
		local rise = 1 - (1 - up) ^ 2
		return CFrame.new(at() + Vector3.new(math.cos(angle) * 5.5, rise * 13, math.sin(angle) * 5.5)) * CFrame.Angles(
			0,
			-angle,
			up * TURN
		),
			math.sin(up * math.pi) ^ 0.5
	end)
	task.delay(0.55, function()
		Effects.party(at() + Vector3.new(0, 7, 0), 0.6)
	end)
end

-- Un regalo riscattato: piovono monete, rimbalzano attorno e corrono da chi gioca.
function Flair.coins()
	local at = feet()
	if not at then
		return
	end
	flock({
		shape = Enum.PartType.Cylinder,
		size = Vector3.new(0.3, 1.5, 1.5),
		colors = { "FFC629", "FFE27A", "F2A81D" },
		count = 33,
		seconds = 1.9,
		clear = 0,
	}, function(index, progress, time)
		local falling = 0.45 + hash(index) * 0.45 -- quando tocca terra
		local fall = math.min(time / falling, 1)
		local hop = if fall < 1
			then 0
			else 2.4 * math.abs(math.sin((time - falling) * 7)) * math.exp(-3.4 * (time - falling))
		local home = smooth((progress - 0.68 - hash(index + 5) * 0.12) / 0.2)
		local angle, radius = index * 2.4, (3 + hash(index + 1) * 7) * (1 - home)
		local y = 0.8 + 24 * (1 - fall ^ 2) + hop + home * 2.4
		return CFrame.new(at() + Vector3.new(math.cos(angle) * radius, y, math.sin(angle) * radius)) * CFrame.Angles(
			index,
			time * 8 + index,
			time * (1 - fall) * 9
		),
			1 - home
	end)
	for ring = 1, 4 do
		task.delay(0.4 + ring * 0.12, Sound.play, "coin", 0.9 + ring * 0.1, 0.8)
	end
end

-- La clessidra del tempo attorno a chi rinasce: i granelli risalgono invece di scendere. `turn` accelera.
-- Negli ultimi istanti si chiudono tutti in un punto sopra la testa, e da lì piovono piano su tutto.
function Flair.hourglass(floor: Vector3, hit: number, seconds: number)
	local tall = 15
	local top = floor + Vector3.new(0, tall, 0)
	flock({
		shape = Enum.PartType.Block,
		size = Vector3.one * 0.62,
		colors = { "E8A93C", "FFC629", "FF7AB8" },
		count = 105,
		seconds = seconds,
	}, function(index, progress, time)
		local angle = index * 2.4
		if time < hit then
			local run = time * 0.35 + (time / hit) ^ 3 * 1.6
			local up = (hash(index) + run) % 1
			local radius = 1.1 + 6.4 * math.abs(up * 2 - 1) ^ 0.8 -- due ampolle e la strozzatura
			local close = smooth((time - hit + 0.6) / 0.5)
			local around = angle + time * (1 + 2.6 * time / hit)
			local spot = floor + Vector3.new(math.cos(around) * radius, up * tall, math.sin(around) * radius)
			return CFrame.new(spot:Lerp(top, close)) * CFrame.Angles(around, index, 0),
				math.min(time * 2.5, 1) * (1 - 0.35 * close)
		end
		local after = time - hit
		local reach = (10 + hash(index + 1) * 34) * (1 - math.exp(-3.2 * after))
		local drop = 5 * (1 - math.exp(-4 * after)) * hash(index + 2) - (0.9 + hash(index + 3)) * 4 * after
		return CFrame.new(top + Vector3.new(math.cos(angle) * reach, drop, math.sin(angle) * reach)) * CFrame.Angles(
			after * 3 + index,
			index,
			after * 2
		),
			(1.25 + 0.4 * math.sin(after * 9 + index)) * math.clamp((1 - progress) * 5, 0, 1)
	end)
end

-- Il futuro si costruisce da solo: tessere di luce salgono da terra, scattano una a una sul cerchio, e al colpo si aprono.
function Flair.assemble(face: CFrame, radius: number, color: Color3, hit: number, seconds: number)
	flock({
		shape = Enum.PartType.Block,
		size = Vector3.new(3.2, 3.2, 0.7),
		colors = { color:ToHex(), "59C8FF", color:Lerp(Color3.new(), 0.45):ToHex() },
		count = 72,
		seconds = seconds,
	}, function(index, progress, time)
		local ring = index % 3
		local angle = index / 72 * TURN
		local at = (index * 29 % 72) / 72 -- in ordine sparso
		local come = math.clamp((time - at * (hit - 1.1)) / 0.7, 0, 1)
		local snap = 1 - (1 - come) ^ 4
		local place = face
			* CFrame.Angles(0, 0, angle + (if ring == 1 then -0.12 else 0.12) * time)
			* CFrame.new(0, radius + ring * 4, 0)
		local from = CFrame.new(face.Position)
			* CFrame.new(math.cos(index * 2.4) * radius * 1.5, -radius * 1.1, math.sin(index * 2.4) * radius * 0.8)
			* CFrame.Angles(index, index * 2, 0)
		local after = math.max(time - hit, 0)
		local out = 1 - math.exp(-2.2 * after)
		local wave = math.exp(-6 * math.abs(after - ring * 0.12)) * (if after > 0 then 0.5 else 0)
		return from:Lerp(place * CFrame.new(0, out * (8 + ring * 7), 0) * CFrame.Angles(0, out * math.pi, 0), snap),
			math.min(come * 4, 1) * (1 + wave) * math.clamp((1 - progress) * 4, 0, 1)
	end)
end

-- Il compagno cresce: si accuccia, scatta alla nuova taglia e i nastri lo festeggiano.
function Flair.grow(model: Model, from: number, to: number, at: () -> Vector3, color: Color3)
	Flair.helix(at, color, 0.6, 0.8)
	task.spawn(function()
		Effects.animate(0.75, function(progress)
			if model.Parent then
				local share = if progress < 0.3
					then -0.22 * smooth(progress / 0.3)
					else -0.22 + 1.22 * TweenService:GetValue(
						(progress - 0.3) / 0.7,
						Enum.EasingStyle.Back,
						Enum.EasingDirection.Out
					)
				model:ScaleTo(math.max(from + (to - from) * math.max(share, 0) + math.min(share, 0) * from, 0.05))
			end
		end)
		if model.Parent then
			model:ScaleTo(to)
		end
	end)
end

return Flair
