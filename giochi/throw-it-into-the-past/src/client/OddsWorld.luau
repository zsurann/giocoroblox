--!strict
-- I numeri dell'orologio si forgiano dietro la creatura. Tutti i pezzi appartengono al palco.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.StageKit)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local glow = require(ReplicatedStorage.Shared.Glow)

local hex, span, smooth, hash = Kit.hex, Kit.span, Kit.smooth, Kit.hash
local put, prop, lump = Kit.put, Kit.prop, Kit.lump
local TURN = Kit.TURN
local SKY, ROSE, GOLD = hex("44EAFF"), hex("FF4897"), hex("FFC039")
local SEGMENTS = { "abcdef", "bc", "abged", "abgcd", "fgbc", "afgcd", "afgecd", "abc", "abcdefg", "abfgcd" }
local BARS: { [string]: Vector2 } = {
	a = Vector2.new(0, 1),
	b = Vector2.new(1, 0.5),
	c = Vector2.new(1, -0.5),
	d = Vector2.new(0, -1),
	e = Vector2.new(-1, -0.5),
	f = Vector2.new(-1, 0.5),
	g = Vector2.zero,
	[","] = Vector2.new(1.41, -1.12),
}
local COMMA = 0.4 -- lo spazio di una virgola, in cifre

local Forge = { take = 0.38, tail = 1.1, center = 0.224 }

type Bar = { piece: Kit.Prop, x: number, at: Vector2, edge: Kit.Prop, dust: ParticleEmitter? }
local function digits(scene: Kit.Stage, n: number, grade: number, color: Color3)
	local list: { Bar } = {}
	local text = string.format("%.0f", n)
	local wideAll = #text + COMMA * ((#text - 1) // 3)
	local cursor = -wideAll / 2
	for index = 1, #text do
		local digit = tonumber(string.sub(text, index, index)) :: number
		local x = cursor + 0.5
		cursor += 1
		local marks = SEGMENTS[digit + 1]
		if index < #text and (#text - index) % 3 == 0 then -- la virgola delle migliaia sta dopo la cifra
			marks ..= ","
			cursor += COMMA
		end
		for id in string.gmatch(marks, ".") do
			local at = BARS[id]
			local wide = at.X == 0
			local size = if id == ","
				then Vector3.new(0.24, 0.34, 0.32)
				elseif wide then Vector3.new(0.92, 0.21, 0.32)
				else Vector3.new(0.22, 0.85, 0.32)
			local piece = lump(scene, Enum.PartType.Block, size, color, "Neon")
			piece.parts[1].Name = `Digit{index}{id}`
			piece.parts[1].Transparency = 1
			local dust: ParticleEmitter?
			if grade >= 8 then
				local bits = Instance.new("ParticleEmitter")
				bits.Enabled, bits.LockedToPart = false, true
				bits.Texture = "rbxasset://textures/particles/SquareParticle.png"
				bits.Color = ColorSequence.new(if wide then SKY else ROSE, GOLD)
				bits.Size, bits.Speed = NumberSequence.new(0.13, 0.04), NumberRange.new(0, 0.32)
				bits.SpreadAngle = Vector2.new(180, 180)
				bits.LightInfluence, bits.Lifetime = 0, NumberRange.new(1.5)
				bits.Parent = piece.parts[1]
				dust = bits
			end
			table.insert(list, {
				piece = piece,
				x = x,
				at = at,
				edge = lump(scene, Enum.PartType.Block, size + Vector3.new(0.12, 0.12, 0), hex("140929"), "Neon"),
				dust = dust,
			})
		end
	end
	return list, wideAll
end

-- Un diorama per epoca, che passa tra i battenti.
local function ages(scene: Kit.Stage)
	local lands: { { item: Kit.Prop, width: number } } = {}
	for _, index in { 4, 6, 9, 12 } do
		local era = Config.eras[index]
		local item = prop(scene, `era_{era.id}`, hex(era.color))
		local width = 1
		for i, rest in item.rests do
			width = math.max(width, rest.Position.Magnitude + item.sizes[i].Magnitude * 0.5)
		end
		table.insert(lands, { item = item, width = width })
	end
	return lands
end

function Forge.prepare(
	scene: Kit.Stage,
	grade: number,
	n: number,
	quiet: boolean,
	mesh: string,
	size: number,
	body: Vector3
): (number, number, number) -> ()
	local color = hex(Config.odds[grade].color)
	local fragments =
		Kit.swarm(scene, if quiet then 2 else Kit.many(5 + grade * 2), mesh, Kit.shades(scene.color), "Gem")
	local function strike(after: number, frame: CFrame, unit: number)
		local out = span(after, 0, 0.82)
		for index, piece in fragments do
			local side = if index % 2 == 0 then 1 else -1
			local x = side * (1 + hash(index) * 6 + out * 3)
			local y = 2.2 + hash(index + 3) + out * 2 - 6 * out ^ 2
			put(
				piece,
				frame * CFrame.new(x * unit, y * unit, 0) * CFrame.Angles(out * 6, index, out * 4),
				size * unit * (1 - out)
			)
		end
	end
	if grade < 6 or quiet then
		return function(after)
			if after >= 0 then
				strike(after, CFrame.new(0, 5, 0), 1)
			end
		end
	end

	local bars, count = digits(scene, n, grade, color)
	-- oltre le 12 cifre si stringono: la fila resta larga uguale
	local spanX = math.clamp(2 * math.max(body.X, body.Z) / (3.8 * body.Y), math.min(0.1 * count, 1.2), 1.2)
	local long, short = prop(scene, "hand_long"), prop(scene, "hand_short")
	-- Anche davanti al sole dell'eclissi il quadrante deve restare in ombra.
	local shade = lump(scene, Enum.PartType.Cylinder, Vector3.new(0.035, 1, 1), hex("160D3C"), "Neon")

	local carpet = lump(scene, Enum.PartType.Cylinder, Vector3.new(0.06, 1, 1), color, "Neon")
	local rim = prop(scene, "halo_ring", SKY, "Neon")
	Kit.fade(rim, 0.55)
	local eras = if grade >= 7 then ages(scene) else {}
	local ribbon: { Kit.Prop } = {}
	if grade >= 7 then
		for index = 1, Kit.many(44) do
			ribbon[index] = lump(scene, Enum.PartType.Block, Vector3.one, if index % 2 == 0 then ROSE else SKY, "Neon")
		end
	end
	local hours = if grade == 9 then Kit.swarm(scene, 12, "star", { ROSE, SKY, GOLD }, "Neon") else {}
	local emitted, note = false, 0
	return function(after, remaining, tape)
		local camera = workspace.CurrentCamera
		if not camera or after < -1.6 then
			return
		end
		local come = smooth(span(tape, -1.3, -0.15))
		local leave = smooth(span(remaining, 0, 0.4))
		local light = come * leave
		put(carpet, CFrame.new(0, 0.12, 0) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(1, 36, 36) * light)
		Kit.fade(carpet, 1 - 0.28 * light)
		put(rim, CFrame.new(0, 0.23, 0) * CFrame.Angles(0, tape, 0), light * 1.5)
		-- La fascia dietro il palco resta nello stesso punto anche durante la vertigine.
		local lens = scene.origin:ToObjectSpace(camera.CFrame)
		local distance = lens.Position.Magnitude + 10
		local height = 2 * distance * math.tan(math.rad(camera.FieldOfView) / 2)
		local safe = Ui.gui.AbsoluteSize.Y / camera.ViewportSize.Y
		local frame = lens * CFrame.new(0, height * ((1 - Forge.center) * safe - 0.5), -distance)
		local unit = height
			* math.min(spanX / (count * 1.52), 0.50 * camera.ViewportSize.X / camera.ViewportSize.Y / count)
		local tall = height * safe * 0.062
		local turn = tape
		local hands = lens * CFrame.new(0, 0, -distance - 2)
		put(
			shade,
			hands * CFrame.new(0, 0, -1) * CFrame.Angles(0, math.pi / 2, 0),
			Vector3.new(1, height * 1.5, height * 1.5) * light
		)
		Kit.fade(shade, 1 - light * 0.78)
		put(long, hands * CFrame.Angles(0, 0, -turn * 1.65), height * 0.062 * light)
		put(short, hands * CFrame.Angles(0, 0, 2 - turn * 0.62), height * 0.062 * light)
		if grade >= 8 then
			local sky = smooth(span(after, -0.2, 1.5))
			scene.paint(
				hex("140629"):Lerp(hex("102084"), sky),
				hex("451066"):Lerp(if grade == 9 then hex("B92E61") else hex("12698C"), sky)
			)
		end
		if after >= 0 then
			strike(after, frame, unit)
		end
		local open = if grade >= 7 then smooth(span(after, 0.55, 1.12)) * (1 - smooth(span(after, 2.18, 2.72))) else 0
		local width = count * 0.76
		local visible = after >= Forge.take and remaining > Forge.tail
		local scatter = if grade >= 8 then 1 - smooth(span(tape, -0.48, Forge.take)) else 0
		for index, bar in bars do
			local x = bar.x * 1.52
			-- I frammenti si raccolgono prima del cambio, il bordo resta dietro al neon.
			local angle = index * 2.4
			local home = Vector3.new((x + bar.at.X * 0.52) * unit, bar.at.Y * tall, 0)
			local lost = Vector3.new(math.cos(angle) * 7, 6 * hash(index) - 3, math.sin(angle) * 3) * unit
			local pose = frame * CFrame.new(home:Lerp(lost, scatter))
			local size = Vector3.new(unit, tall, unit)
			put(bar.piece, pose, size)
			put(bar.edge, pose * CFrame.new(0, 0, -0.19 * unit), if visible then size else 0)
			local part = bar.piece.parts[1]
			part.Transparency = if visible then 0 else 1
			local lit = math.max(0, 1 - math.abs(x / width - (after - 0.5) * 2))
			part.Color = glow(color:Lerp(SKY, lit))
			local dust = bar.dust
			if dust then
				if not emitted then
					dust:Emit(1000 // #bars + (if index <= 1000 % #bars then 1 else 0))
				end
				dust.TimeScale = if after < 0 then 0 else 1
			end
		end
		emitted = true
		if after < 0 then
			return
		end
		for index, land in eras do
			local x = ((index - 1) / #eras + turn * 0.34) % 1
			local edge = math.min(1, x * 9, (1 - x) * 9)
			put(
				land.item,
				frame * CFrame.new((2 * x - 1) * width * unit, -2.4 * unit, -2 * unit),
				2.15 * unit * open * edge / land.width
			)
		end
		local function point(t: number): Vector3
			local angle = t * TURN + turn
			return Vector3.new(
				math.cos(angle) * (width + 0.6),
				math.sin(angle * 2 + turn) * 1.17,
				math.sin(angle) * 0.6 - 1.6
			) * unit
		end
		for index, piece in ribbon do
			local a, b = point((index - 1) / #ribbon), point(index / #ribbon)
			put(
				piece,
				frame * CFrame.lookAt((a + b) / 2, b),
				Vector3.new(0.09 * unit, 0.14 * unit, (b - a).Magnitude * 1.05) * leave
			)
			Kit.fade(piece, 0.32)
		end
		for index, star in hours do
			local rise = smooth(span(after, index * 0.08, 1.45 + index * 0.11))
			local angle = index / #hours * TURN + (1 - rise) * TURN
			local finale = smooth(span(after, 2.7, 3.5))
			local radius = height * (0.05 + rise * 0.31 + finale * 0.09)
			put(
				star,
				hands * CFrame.Angles(0, 0, angle) * CFrame.new(0, radius, 0),
				unit * rise * leave * (0.75 + finale * 0.55)
			)
		end
		if grade == 9 and remaining > 0.4 and after > 0.5 + note * 0.56 and note < 5 then
			note += 1
			Sound.play(if note == 5 then "sparkle" else "era", 0.9 + note * 0.19, 0.85)
			Sound.buzz(if note == 5 then "boom" else "tap")
		end
	end
end

return Forge
