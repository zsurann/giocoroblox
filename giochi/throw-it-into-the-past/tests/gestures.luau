--!strict
-- I gesti di chi lancia (generati da art/anim/lancio.py): giunti, cicli chiusi, angoli umani, versi e piedi per terra.
local CFrame = require("@lune/roblox").CFrame
local Gestures = require("../src/shared/Gestures")

-- R15: genitore e posizione a riposo del giunto rispetto all'HumanoidRootPart
local RIG: { [string]: { any } } = {
	Root = { false, 0, -1, 0 },
	Waist = { "Root", 0, -0.6, 0 },
	Neck = { "Waist", 0, 1, 0 },
}
for side, s in { Right = 1, Left = -1 } do
	RIG[side .. "Shoulder"] = { "Waist", s, 0.763, 0 }
	RIG[side .. "Elbow"] = { side .. "Shoulder", 1.5 * s, 0.035, 0 }
	RIG[side .. "Wrist"] = { side .. "Elbow", 1.5 * s, -0.725, 0 }
	RIG[side .. "Hip"] = { "Root", 0.5 * s, -1, 0 }
	RIG[side .. "Knee"] = { side .. "Hip", 0.5 * s, -1.822, 0 }
	RIG[side .. "Ankle"] = { side .. "Knee", 0.5 * s, -2.748, 0 }
end

local count = 0
for _ in RIG do
	count += 1
end
assert(#Gestures.joints == count, "giunti mancanti o in più")
for _, name in Gestures.joints do
	assert(RIG[name], "giunto sconosciuto: " .. name)
end

local function turned(values: { number }, index: number): any
	return CFrame.fromEulerAnglesYXZ(
		math.rad(values[index * 3 - 2]),
		math.rad(values[index * 3 - 1]),
		math.rad(values[index * 3])
	)
end

-- La posa al fotogramma `at` (anche a metà tra due, come nel gioco): dove sta ogni giunto
local function chain(frames: { { number } }, at: number): ({ [string]: any }, { [string]: any })
	local from, to = frames[math.floor(at) + 1], frames[math.min(math.floor(at) + 2, #frames)]
	local locals: { [string]: any } = {}
	for index, name in Gestures.joints do
		locals[name] = turned(from, index):Lerp(turned(to, index), at % 1)
	end
	local base = #Gestures.joints * 3
	local offset = {}
	for axis = 1, 3 do
		offset[axis] = from[base + axis] + (to[base + axis] - from[base + axis]) * (at % 1)
	end
	local world: { [string]: any } = {}
	local function solve(name: string): any
		if not world[name] then
			local joint = RIG[name]
			local parent = joint[1]
			world[name] = if parent
				then solve(parent) * CFrame.new(
					joint[2] - RIG[parent][2],
					joint[3] - RIG[parent][3],
					joint[4] - RIG[parent][4]
				) * locals[name]
				else CFrame.new(offset[1], offset[2] - 1, offset[3]) * locals[name]
		end
		return world[name]
	end
	for name in RIG do
		solve(name)
	end
	return world, locals
end

local function angle(cf: any): number
	local _, _, _, a, _, _, _, b, _, _, _, c = cf:GetComponents()
	return math.deg(math.acos(math.clamp((a + b + c - 1) / 2, -1, 1)))
end

local MOST: { [string]: number } = { Root = 50, Waist = 60, Neck = 70, Hip = 100, Ankle = 70, Wrist = 60 }
local worst = 0
for _, kind in { "twirl", "whip", "pull" } do
	local frames: { { number } } = (Gestures :: any)[kind]
	for _, values in frames do
		assert(#values == #Gestures.joints * 3 + 3, kind .. ": fotogramma incompleto")
	end
	local before: { [string]: any } = {}
	local start: { [string]: any } = {}
	for half = 0, (#frames - 1) * 2 do
		local at = half / 2
		local world, locals = chain(frames, at)
		for name, rotation in locals do
			if string.find(name, "Knee") or string.find(name, "Elbow") then -- cerniere: solo nel loro verso
				assert(rotation.RightVector.X > 0.9999, `{kind} {at}: {name} si torce`)
				local up = rotation.UpVector
				local x = math.deg(math.atan2(up.Z, up.Y))
				local bent = if string.find(name, "Knee") then -x else x
				assert(bent > -6 and bent < 150, `{kind} {at}: {name} a {x} gradi`)
			else
				local most = MOST[name] or MOST[string.gsub(string.gsub(name, "Right", ""), "Left", "")]
				assert(not most or angle(rotation) <= most, `{kind} {at}: {name} a {angle(rotation)} gradi`)
			end
		end
		for _, side in { "Right", "Left" } do
			local toe = (world[side .. "Ankle"] * CFrame.new(0, -0.252, -0.5)).Position
			assert(toe.Y > -3.15, `{kind} {at}: il piede {side} entra nel terreno ({toe.Y})`)
			start[side] = start[side] or toe
			if kind ~= "whip" then -- nei cicli i piedi non si muovono mai
				local moved = (toe - start[side]).Magnitude
				worst = math.max(worst, moved)
				assert(moved < 0.15, `{kind} {at}: il piede {side} scivola di {moved}`)
			elseif before[side] and toe.Y < -2.95 and before[side].Y < -2.95 then
				local moved = math.sqrt((toe.X - before[side].X) ^ 2 + (toe.Z - before[side].Z) ^ 2)
				worst = math.max(worst, moved)
				assert(moved < 0.15, `whip {at}: il piede {side} striscia di {moved}`)
			end
			if kind == "whip" and at >= (if side == "Right" then 0 else 4) and at <= 11 then
				assert(toe.Y < -2.85, `whip {at}: il piede {side} si stacca`)
			end
			before[side] = toe
		end
	end
	if kind ~= "whip" then
		for channel, value in frames[1] do
			assert(value == frames[#frames][channel], kind .. ": il ciclo non si chiude")
		end
	end
end
for _, value in Gestures.whip[#Gestures.whip] do
	assert(value == 0, "il lancio non torna in piedi")
end
assert(#Gestures.whip - 1 >= 0.65 * 30, "il lancio è più corto della scena")

-- I versi: gli stessi delle vecchie pose di spalla e vita
local function hand(world: { [string]: any }): any
	return world.RightWrist.Position - world.RightShoulder.Position
end
for index = 0, #Gestures.twirl - 1 do
	assert(hand((chain(Gestures.twirl, index))).Y > 0.3, "nel giro la mano destra sta in alto")
end
local wound, thrown = chain(Gestures.whip, 0), chain(Gestures.whip, 4)
assert(hand(wound).Y > 0 and hand(wound).Z > 0, "caricato: mano in alto e dietro")
assert(hand(thrown).Z < -0.8, "scattato: mano avanti")
assert(wound.Waist.UpVector.Z > 0 and thrown.Waist.UpVector.Z < 0, "la vita si inarca e poi si piega avanti")
assert(wound.Waist.RightVector.Z > 0 and thrown.Waist.RightVector.Z < 0, "la spalla destra va indietro e poi avanti")
assert(thrown.Root.Position.Z < wound.Root.Position.Z - 0.5, "il peso passa sul piede davanti")

print(string.format("gesti OK, piedi fermi entro %.3f stud", worst))
