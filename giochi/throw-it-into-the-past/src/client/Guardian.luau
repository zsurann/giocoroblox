--!strict
-- Il Guardiano del Tempo: ogni due ore afferra l'anello del Portale e ne esce col volto. I lanci di tutti lo ricacciano dentro.
-- Il server scrive in workspace.Guardian quanto è stato respinto, da 0 a 1; qui lo si vede soltanto.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Effects = require(script.Parent.Effects)
local Flair = require(script.Parent.Flair)
local Overlay = require(script.Parent.Overlay)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local Shared = game:GetService("ReplicatedStorage").Shared
local build = require(Shared.ModelBuilder).build

local SIZE = 4.1
local GRIP, LOW = 39.5, -7 -- le mani sull'anello: quanto ai lati, quanto sotto il centro
local LAG = 0.95 -- il lancio ci mette tanto ad arrivare
local VIOLET, GOLD, HOT = Color3.fromHex("8B5CFF"), Color3.fromHex("FFC629"), Color3.fromHex("E9DCFF")
-- L'arrivo, secondo per secondo
local HANDS, FACE, ROAR = { 0.9, 1.5 }, 2.1, 3.2
-- La caduta: le mani si staccano, il vortice se lo riprende, il colpo
local SLIPS, PULL, GONE = { 0.55, 1.0 }, 1.15, 2.5
local LEAVE = 2.8

type Scene = {
	face: Model,
	eyes: Model,
	brow: Model,
	jaw: Model,
	hands: { Model },
	held: { boolean },
	mode: "come" | "stay" | "fall" | "leave",
	since: number, -- quando è cominciato il modo
	roared: boolean,
	nextRoar: number,
	slip: number?, -- a metà perde la presa di una mano, poi si riaggrappa
	scale: number,
}
local scene: Scene?
local wanted, shown = 0, 0 -- quanto è respinto: per il server, e quanto si vede
local jolt = 0 -- il colpo appena preso, si spegne da solo

local function smooth(at: number): number
	local x = math.clamp(at, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Arriva, passa un po' oltre e torna.
local function settle(at: number): number
	local x = math.clamp(at, 0, 1) - 1
	return 1 + 2.7 * x ^ 3 + 1.7 * x ^ 2
end

-- Durante il viaggio e le schiuse la camera è altrove.
local function home(): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and math.abs(camera.CFrame.Position.Y) < 1000
end

local function piece(name: string): Model
	local model = build(`guardian_{name}`, CFrame.new(0, -500, 0), SIZE)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
		end
	end
	return model
end

local function shake(size: number)
	if not Ui.calm() then
		Effects.shake = math.max(Effects.shake, size)
	end
end

local function show(model: Model, visible: boolean)
	local parent = if visible then workspace else nil
	if model.Parent ~= parent then
		model.Parent = parent
	end
end

-- La mano si chiude sull'anello: polvere, un anello di luce, il Portale trema.
local function slam(hand: Model, base: CFrame)
	Sound.play("slam", 0.7)
	Sound.play("rubble", 0.8, 0.7)
	Sound.buzz("boom")
	shake(0.8)
	Effects.shockwave(hand:GetPivot() * CFrame.Angles(math.pi / 2, 0, 0), GOLD, 24, 0.6)
	Flair.sparks(hand:GetPivot().Position + base.LookVector * -10, GOLD, 1.4)
end

local function roar(base: CFrame)
	Sound.play("boom", 0.55)
	Sound.play("rubble", 0.6)
	Sound.buzz("boom")
	shake(1.1)
	local mouth = base * CFrame.new(0, -10, 24) * CFrame.Angles(math.pi / 2, 0, 0)
	for wave = 0, 2 do
		task.delay(
			wave * 0.16,
			Effects.shockwave,
			mouth,
			if wave == 1 then GOLD else VIOLET,
			60 + wave * 45,
			1.1,
			false
		)
	end
end

-- Dove sta una mano: dentro il vortice, l'arco fuori, la presa sull'anello.
local function reach(side: number, at: number): CFrame
	local x = GRIP * (0.32 + 0.68 * at)
	local z = -24 * (1 - at) ^ 2 + 17 * math.sin(math.clamp(at, 0, 1) * math.pi)
	return CFrame.new(side * x, LOW - 12 * (1 - at), z) * CFrame.Angles(0.5 * (1 - at), 0, side * 0.9 * (1 - at))
end

local function draw(now: Scene, time: number, step: number)
	local base = Effects.front()
	local spent = time - now.since
	local calm = Ui.calm()
	local breath = if calm then 0 else math.sin(time * 1.7)
	local out, scale, roll, jaw, brow, tremble = 1, 1, 0, 0.1 + 0.04 * breath, 0, 0
	local grips = { 1, 1 }

	if now.mode == "come" then
		for index, start in HANDS do
			grips[index] = smooth((spent - start + 0.55) / 0.55)
			if spent >= start and not now.held[index] then
				now.held[index] = true
				slam(now.hands[index], base)
			end
		end
		out = settle((spent - FACE) / 0.9)
		scale = 0.35 + 0.65 * smooth((spent - FACE) / 0.6)
		if spent >= ROAR then
			now.mode, now.since, now.nextRoar = "stay", time, time
		end
	elseif now.mode == "stay" then
		if time >= now.nextRoar then
			now.nextRoar, now.roared = time + 13, false
		end
		local growl = 1 - (now.nextRoar - time) / 13 -- da 0 a 1 fra un ruggito e l'altro
		local open = math.clamp(growl * 13 / 0.35, 0, 1) * (1 - smooth((growl * 13 - 1.1) / 0.5))
		jaw += 0.55 * open
		tremble = open * 0.5
		if open == 1 and not now.roared then
			now.roared = true
			roar(base)
		end
		if shown > 0.5 and not now.slip then
			now.slip = time
			Sound.play("rubble", 1.2)
		end
		if now.slip then -- la mano scivola via, cerca l'anello e lo riprende
			local lost = time - now.slip
			grips[1] = math.max(1 - smooth(lost / 0.5) * 0.75, smooth((lost - 1.7) / 0.6))
			if lost < 0.4 then
				now.held[1] = false
			elseif lost > 2.3 and not now.held[1] then
				now.held[1] = true
				slam(now.hands[1], base)
			end
		end
		brow = 0.7 * smooth((shown - 0.65) / 0.25) -- quando sta per cedere si preoccupa
		tremble += 0.35 * brow
	elseif now.mode == "fall" then
		jaw, brow, tremble = 0.75, 0.9, 1 - smooth((spent - PULL) / 0.3)
		for index, start in SLIPS do
			grips[index] = 1 - smooth((spent - start) / 0.4)
			if spent >= start and now.held[index] then
				now.held[index] = false
				Sound.play("rubble", 1.3)
				Flair.sparks(now.hands[index]:GetPivot().Position, GOLD, 1)
			end
		end
		local pull = math.clamp((spent - PULL) / (GONE - PULL), 0, 1) ^ 2
		out, scale, roll = 1 - pull, 1 - 0.88 * pull, pull * math.pi * 5
	else -- la risata, poi si ritira da solo
		jaw = 0.16 + (if calm then 0 else 0.16 * math.sin(spent * 17)) * (1 - smooth((spent - 1.3) / 0.2))
		out = 1 - smooth((spent - 1.5) / 1.1)
		scale = 0.35 + 0.65 * out
		grips[1], grips[2] = 1 - smooth((spent - 1.4) / 0.5), 1 - smooth((spent - 1.6) / 0.5)
	end

	jaw += 0.4 * jolt
	local character = Players.LocalPlayer.Character
	local eye = if character then base:PointToObjectSpace(character:GetPivot().Position) else Vector3.new(0, -60, 200)
	local turn = math.clamp(eye.X / 160, -1, 1) -- guarda chi gioca
	local shiver = if calm then 0 else (tremble + jolt * 0.6) * math.sin(time * 61) * 0.7
	local face = base
		* CFrame.new(shiver + turn * 3, -4 + 0.7 * breath, -27 + 35 * out - 9 * shown * out - 7 * jolt)
		* CFrame.Angles(0.16 - 0.34 * jolt - 0.12 * math.min(tremble, 1), turn * 0.3, roll + 0.05 * breath)
	if math.abs(scale - now.scale) > 0.03 or (scale == 1 and now.scale ~= 1) then -- ingrandire costa: solo quando si vede
		now.scale = scale
		for _, model in { now.face, now.eyes, now.brow, now.jaw } do
			model:ScaleTo(scale)
		end
	end
	local unit = SIZE * now.scale
	local gaze = Vector3.new(turn * 0.22, -0.12 + 0.05 * breath, 0) * unit
	local frown = (brow * 0.75 - 0.35 * jolt) * unit
	now.face:PivotTo(face)
	now.eyes:PivotTo(face * CFrame.new(gaze))
	now.brow:PivotTo(face * CFrame.new(0, frown, 0.1 * unit))
	now.jaw:PivotTo(face * CFrame.new(0, -1.9 * unit, 0) * CFrame.Angles(jaw, 0, 0))
	local seen = out > 0.02
	for _, model in { now.face, now.eyes, now.brow, now.jaw } do
		show(model, seen)
	end
	for index, hand in now.hands do
		local side = if index == 1 then -1 else 1
		hand:PivotTo(base * reach(side, grips[index]) * CFrame.new(0, 0, if now.held[index] then shiver * 0.3 else 0))
		show(hand, grips[index] > 0.02)
	end
	jolt = math.max(0, jolt - step * 2.6)
	shown += (wanted - shown) * math.min(1, step * 4)
end

local function clear(now: Scene)
	if scene == now then
		scene = nil
	end
	for _, model in { now.face, now.eyes, now.brow, now.jaw, now.hands[1], now.hands[2] } do
		model:Destroy()
	end
end

-- Il vortice se l'è ripreso: colpo, anelli, e una pioggia di festa su tutta la piazza.
local function beaten(now: Scene)
	clear(now)
	if not home() then
		return
	end
	local core = Effects.core.Position
	Effects.swallow(VIOLET)
	Overlay.flash(HOT, 0.8, 0.5)
	Sound.play("boom", 0.8)
	Sound.play("jackpot")
	Sound.buzz("boom")
	shake(1.6)
	Effects.shockwave(CFrame.new(core), GOLD, 230, 1.7)
	Effects.shockwave(CFrame.new(core), VIOLET, 300, 2.2)
	for index = 1, if Alive.light then 3 else 8 do
		local angle = index * math.pi / 4
		task.delay(
			index * 0.09,
			Effects.confetti,
			core + Vector3.new(math.cos(angle) * 50, 25, math.sin(angle) * 50),
			1.5
		)
	end
	task.delay(0.35, Flair.coins)
end

RunService.RenderStepped:Connect(function(step)
	local now = scene
	if not now then
		return
	end
	local time = os.clock()
	if home() then
		draw(now, time, step)
	end
	local spent = time - now.since
	if now.mode == "fall" and spent >= GONE then
		beaten(now)
	elseif now.mode == "leave" and spent >= LEAVE then
		clear(now)
	end
end)

local function start(now: Scene, mode: "fall" | "leave")
	now.mode, now.since = mode, os.clock()
	now.held[1], now.held[2] = true, true
end

-- Chi è in viaggio vede il colpo appena torna a casa: più lanci arrivati intanto diventano uno solo.
local hitting = false
local target = 0
local function hits(now: Scene)
	while scene == now and wanted < target do
		task.wait(LAG)
		while scene == now and (not home() or now.mode == "come") do
			task.wait(0.2)
		end
		if scene ~= now then
			break
		end
		wanted, jolt = target, 1
		Sound.play("crack", 0.8 + wanted * 0.4, 0.8)
		Sound.play("sparkle", 0.8 + wanted * 0.5, 0.6)
		shake(0.5)
		local nose = Effects.front() * CFrame.new(0, -4, 26)
		Effects.stars(nose.Position, GOLD, 8)
		Effects.shockwave(nose * CFrame.Angles(math.pi / 2, 0, 0), HOT, 34, 0.5)
		if wanted >= 1 then
			task.wait(0.3)
			if scene == now then
				start(now, "fall")
			end
		end
	end
	hitting = false
end

local function changed()
	local share = workspace:GetAttribute("Guardian") :: number?
	local now = scene
	if not share then
		if now and target < 1 and now.mode ~= "fall" then
			start(now, "leave")
			Sound.play("rubble", 1.5)
		end
	elseif not now then
		if share < 1 then
			wanted, target, shown, jolt = share, share, share, 0
			scene = {
				face = piece("face"),
				eyes = piece("eyes"),
				brow = piece("brow"),
				jaw = piece("jaw"),
				hands = { piece("left"), piece("right") },
				held = { false, false },
				mode = "come",
				since = os.clock(),
				roared = true,
				nextRoar = 0,
				scale = 1,
			}
			Sound.play("riser", 0.6)
			Sound.play("rubble", 0.6)
			shake(0.6)
			Effects.shockwave(Effects.front() * CFrame.Angles(math.pi / 2, 0, 0), VIOLET, 70, 1.4)
		end
	elseif share > target then
		target = share
		if not hitting then
			hitting = true
			task.spawn(hits, now)
		end
	end
end
workspace:GetAttributeChangedSignal("Guardian"):Connect(changed)
task.spawn(changed)

return {}
