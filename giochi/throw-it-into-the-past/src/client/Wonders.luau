--!strict
-- Le rivelazioni più ricche: eclissi, origami, fenice, cucù e marea. Stesse regole di Reveals, che le unisce alle sue.
-- I pezzi di scena sono in art/wonders.mjs.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Kit = require(script.Parent.StageKit)
local Overlay = require(script.Parent.Overlay)
local Sound = require(script.Parent.Sound)

type Prop = Kit.Prop
type Stage = Kit.Stage

local WHITE, TURN, DENSITY = Kit.WHITE, Kit.TURN, Kit.DENSITY
local hex, many, hash, span, smooth = Kit.hex, Kit.many, Kit.hash, Kit.span, Kit.smooth
local pulse, back, elastic = Kit.pulse, Kit.back, Kit.elastic
local prop, lump, put, hide, fade = Kit.prop, Kit.lump, Kit.put, Kit.hide, Kit.fade
local swarm, shell, burst, wave = Kit.swarm, Kit.shell, Kit.burst, Kit.wave

local Wonders: { [string]: (Stage) -> Kit.Step } = {}

local function mix(from: number, to: number, at: number): number
	return from + (to - from) * at
end
local function dye(item: Prop, color: Color3)
	for _, part in item.parts do
		part.Color = color
	end
end
local function shake(strength: number)
	Effects.shake = math.max(Effects.shake, strength)
end
-- Più onde d'urto una dopo l'altra, attorno a un punto del palco.
local function rings(stage: Stage, at: Vector3, colors: { Color3 }, radius: number, seconds: number)
	for index, color in colors do
		task.delay((index - 1) * 0.12, function()
			local tilt = CFrame.Angles(math.pi / 2 + (index - 1) * 0.35, 0, (index - 1) * 0.3)
			Effects.shockwave(stage.origin * CFrame.new(at) * tilt, color, radius, seconds)
		end)
	end
end

-- Eclissi: la luna copre il sole sopra un cerchio di pietre. Buio, la corona esplode, dal cielo scende una goccia d'ombra
-- e l'anello di diamante la colpisce: il reperto nasce da lì.
function Wonders.eclipse(stage)
	local open = Config.reveals.eclipse.open
	local dark, blaze, dive, spark = 2.75, 2.95, 3.05, 3.6 -- buio, corona, discesa dell'ombra, diamante
	local sky = Vector3.new(0, 8.5, -36)
	local day, dusk, night =
		{ hex("E0561C"), hex("F58A2E") }, { hex("4A1650"), hex("6B2460") }, { hex("04020C"), hex("0B0520") }
	local sun, flames, rays = prop(stage, "sun_core"), prop(stage, "sun_flames"), prop(stage, "sun_rays")
	local moon = prop(stage, "moon", nil, "Neon") -- senza ombre: al buio dev'essere un buco nero nel cielo
	local corona = { prop(stage, "corona_a"), prop(stage, "corona_b"), prop(stage, "corona_c") }
	local flare, beam = prop(stage, "flare"), lump(stage, Enum.PartType.Block, Vector3.one, hex("FFF3D0"), "Neon")
	local stars = swarm(stage, many(56), "spark", { WHITE, hex("FFE2B0"), hex("C9B4FF") }, "Neon")
	local stones: { { stone: Prop, glyph: Prop, frame: CFrame, at: number } } = {}
	for index, angle in { -1.02, 1.02, -1.78, 1.78 } do
		stones[index] = {
			stone = prop(stage, "trilith"),
			glyph = prop(stage, "glyphs", hex("FFC45A"), "Neon"),
			frame = CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -8.3),
			at = 0.05 + index * 0.13,
		}
	end
	local orb = lump(stage, Enum.PartType.Ball, Vector3.one * 7, hex("050210"), "Paint")
	local rim = lump(stage, Enum.PartType.Ball, Vector3.one * 7.5, hex("FFF0CC"), "Neon")
	local mist = lump(stage, Enum.PartType.Ball, Vector3.one * 8.6, hex("B07CFF"), "Neon")
	fade(mist, 0.72)
	local cracks, circle = prop(stage, "egg_cracks"), prop(stage, "halo_ring", hex("FFD98A"), "Neon")
	Effects.dust(rim.parts[1], hex("FFC96B"), 90)
	Effects.dust(flare.parts[1], WHITE, 60)
	local shards = burst(swarm(stage, many(40), "shard", { hex("0B0520"), hex("2A1158") }, "Paint"), function(index)
		return shell(index, 3.2, 4.2)
	end, 17, 0.9)
	local gold = burst(swarm(stage, many(50), "spark", { hex("FFD98A"), WHITE, hex("C79BFF") }, "Neon"), function(index)
		return shell(index, 2, 4.2)
	end, 24, 0.5)

	Sound.play("tunnel", 0.45, 0.9)
	Sound.play("riser", 2.2 / dark, 0.8)
	for index, stone in stones do
		stage.cue(stone.at + 0.32, function()
			Sound.play("slam", 0.6 + index * 0.06, 0.6)
			Sound.buzz("tap")
			shake(0.45)
		end)
		stage.cue(0.75 + index * 0.45, function()
			Sound.play("era", 0.6 + index * 0.15, 1)
		end)
	end
	stage.cue(dark, function() -- un attimo di silenzio e di buio
		Sound.play("heart", 0.7)
		Sound.buzz("hit")
	end)
	stage.cue(blaze, function()
		Sound.play("boom", 0.55, 1.3)
		Sound.play("bell", 0.55, 0.9)
		Sound.buzz("boom")
		Overlay.flash(hex("FFE9C8"), 0.6, 0.35)
		shake(1.6)
		rings(stage, sky + Vector3.new(0, 0, 2), { hex("FFF3D8"), hex("C79BFF") }, 52, 1.1)
	end)
	stage.cue(dive, function()
		Sound.play("zoom", 0.5)
		Sound.play("riser", 2.2 / (open - dive), 1)
	end)
	stage.cue(dive + 0.5, function()
		Sound.play("heart", 0.85, 1.2)
		wave(stage, 0.3, false, hex("FFD98A"), 20, 0.6)
		shake(0.7)
	end)
	stage.cue(spark, function()
		Sound.play("sparkle", 0.7, 1.2)
		Sound.buzz("hit")
	end)
	stage.cue(open, function()
		Sound.play("shatter", 0.7, 1.1)
		Sound.play("bell", 0.9)
		shake(3.4)
		wave(stage, 0.3, false, hex("FFD98A"), 40, 0.9)
		rings(stage, Vector3.new(0, 4.6, 0), { WHITE, hex("FFC96B"), hex("B07CFF"), hex("FF9AD0") }, 54, 1.1)
		Effects.stars(stage.origin.Position + Vector3.new(0, 5, 4), hex("FFD98A"), 4)
	end)
	return function(time)
		local after = time - open
		local come = span(time, 0.45, dark)
		local slide = 1 - (0.35 * come + 0.65 * smooth(come)) -- quanto manca alla luna
		local dim = (1 - math.min(slide * 1.55, 1)) ^ 1.4
		if after < 0 then
			local from, to, at = day, dusk, dim * 1.7
			if at > 1 then
				from, to, at = dusk, night, (at - 1) / 0.7
			end
			stage.paint(from[1]:Lerp(to[1], at), from[2]:Lerp(to[2], at))
		end

		-- Il sole vive: due corone di fiamme che girano in versi opposti.
		local huge = 1.55 - 0.45 * smooth(span(time, blaze, open)) -- riempie il cielo, poi si allontana e lascia spazio alla corona
		local rise = (0.8 + 0.2 * back(span(time, 0, 0.7))) * huge
		local lit = time < dark or after > 0
		local center = CFrame.new(sky)
		put(sun, center * CFrame.new(0, 0, -2.4) * CFrame.Angles(0, 0, time * 0.2), if lit then rise else 0)
		local breath = 1 + 0.03 * math.sin(time * 5)
		put(
			flames,
			center * CFrame.new(0, 0, -2.8) * CFrame.Angles(0, 0, time * 0.35),
			if time < dark then rise * breath else 0
		)
		put(
			rays,
			center * CFrame.new(0, 0, -3.2) * CFrame.Angles(0, 0, -time * 0.25),
			if time < dark then rise * (2 - breath) else 0
		)
		local glide = Vector3.new(37, 21, 0) * slide
		if after > 0 then -- la luce torna da un bordo
			glide = Vector3.new(-2.3, -1.7, 0) * smooth(span(after, 0.1, 2.6))
		end
		put(moon, CFrame.new(sky + glide), 1.05 * huge)

		for index, layer in corona do
			local late = (index - 1) * 0.07
			local grown = back(span(time, blaze + late, blaze + late + 0.5))
			local sway = 1 + 0.035 * math.sin(time * (3.4 - index * 0.6) + index * 2)
			local swell = 1 + 0.16 * math.exp(-5 * math.max(after, 0)) * (if after > 0 then 1 else 0)
			local turn = (time - blaze) * (if index == 2 then -0.05 else 0.06) * index
			put(
				layer,
				center * CFrame.new(0, 0, -0.5 - index * 0.35) * CFrame.Angles(0, 0, turn),
				if time > blaze + late then (0.55 + 0.45 * grown) * sway * swell * huge else 0
			)
			fade(layer, (index - 1) * 0.16)
		end

		for index, star in stars do
			local born = 1.75 + hash(index + 4) * 1.1
			local angle, radius = index * 2.4, 17 + hash(index) ^ 0.7 * 30
			local shine = 0.75 + 0.35 * math.sin(time * 3 + index)
			put(
				star,
				CFrame.new(sky + Vector3.new(math.cos(angle) * radius * 1.35, math.sin(angle) * radius * 0.75, -1)),
				(0.12 + 0.22 * hash(index + 1)) * shine * back(span(time, born, born + 0.3))
			)
		end

		for index, item in stones do
			local up = span(time, item.at, item.at + 0.34)
			local sink = (1 - up) ^ 2 * -9
				+ 0.35 * math.max(0, math.sin((time - item.at - 0.34) * 26)) * pulse(time, item.at + 0.34, 0.3)
			local frame = item.frame * CFrame.new(0, sink, 0)
			dye(
				item.stone,
				hex("D08A62")
					:Lerp(hex("3A2C5E"), math.min(dim * 1.3, 1))
					:Lerp(hex("C9A6E8"), 0.6 * math.min(math.max(after, 0) * 3, 1))
			)
			put(item.stone, frame, if up > 0 then 0.54 else 0)
			local on = 0.75 + index * 0.45
			if time > on then
				local glow = pulse(time, on, 0.5) + pulse(time, blaze, 0.6) + pulse(time, open, 0.8)
				local base = if time < blaze then hex("FF9A2E") else hex("C79BFF")
				dye(item.glyph, base:Lerp(WHITE, math.min(glow, 1) * 0.8))
				put(item.glyph, frame * CFrame.new(0, 0, 0.05 * back(span(time, on, on + 0.3))), 0.54)
			else
				hide(item.glyph)
			end
		end

		-- La goccia d'ombra: una seconda eclissi, che scende dalla prima fino al palco.
		local drop = smooth(span(time, dive, dive + 0.5))
		if time > dive and after < 0 then
			local tense = span(time, spark, open)
			local place = sky:Lerp(Vector3.new(0, 4.6 + 0.25 * math.sin(time * 4), 0), drop)
				+ Vector3.new(0, 5 * math.sin(drop * math.pi), 0)
			local tremble = tense * 0.12
			place += Vector3.new(math.sin(time * 61) * tremble, math.sin(time * 53) * tremble, 0)
			local size = (0.3 + 0.7 * drop) * (1 + 0.1 * tense * math.sin(time * 16)) * (1 - 0.14 * tense)
			local away = CFrame.Angles(0, stage.view.angle, 0).LookVector -- dietro alla palla: ne spunta solo il bordo
			put(orb, CFrame.new(place), size)
			put(rim, CFrame.new(place + away * 0.9), size * (1 + 0.1 * tense))
			put(mist, CFrame.new(place + away * 1.6), size * (1 + 0.05 * math.sin(time * 9) + 0.25 * tense))
			local split = span(time, spark + 0.12, open - 0.04)
			put(
				cracks,
				CFrame.new(place - Vector3.new(0, 5 * 0.735 * size, 0)),
				if split > 0 then Vector3.new(0.862, 0.735, 0.862) * size * (0.9 + 0.1 * split) else 0
			)
		else
			hide(orb)
			hide(rim)
			hide(mist)
			hide(cracks)
		end
		local spread = back(span(time, dive + 0.35, dive + 0.8))
		put(
			circle,
			CFrame.new(0, 0.2, 0) * CFrame.Angles(0, time * 0.9, 0),
			if time > dive + 0.35 then spread * (1 + 0.06 * math.sin(time * 6)) else 0
		)

		-- L'anello di diamante: un punto di sole sul bordo, e il suo raggio.
		if time > spark then
			local grown = back(span(time, spark, spark + 0.3)) * (1 + 0.14 * math.sin(time * 11))
				+ 0.7 * pulse(time, open, 0.6)
			local limb = sky + Vector3.new(0.83, 0.56, 0) * 13.1 * huge + Vector3.new(0, 0, 2)
			put(flare, CFrame.new(limb) * CFrame.Angles(0, 0, 0.35 * math.sin(time * 1.4)), grown * 0.95)
			local reach = span(time, spark + 0.14, spark + 0.34)
			local target = Vector3.new(0, 4.6, 0)
			if reach > 0 and after < 0.3 then
				local tip = limb:Lerp(target, reach)
				local thick = (0.18 + 0.5 * span(time, spark + 0.3, open)) * (1 - span(after, 0, 0.3))
				put(
					beam,
					CFrame.lookAt((limb + tip) / 2, tip),
					Vector3.new(math.max(thick, 0.03), thick, (tip - limb).Magnitude)
				)
			else
				hide(beam)
			end
		else
			hide(flare)
			hide(beam)
		end
		shards(after)
		gold(after)
		if time < dark then
			shake(0.32 * dim)
		elseif time > spark and after < 0 then
			shake(0.5 * span(time, spark, open))
		end

		-- Dal basso, un po' di lato; sole, reperto e camera si allineano proprio al buio.
		local near = smooth(span(time, 0, dark))
		local vertigo = smooth(span(time, blaze, open))
		stage.view = {
			angle = 0.3 * (1 - near),
			distance = 31 - 6 * near + 2 * vertigo,
			height = 1.4 + 2.2 * near + 0.8 * vertigo,
			look = 9.4 - 2.2 * near - 0.9 * vertigo,
			fov = 52 - 6 * near - 5 * vertigo,
		}
	end
end

-- Origami: il cielo è un foglio che si piega a triangoli, le montagne si alzano come in un libro animato,
-- i petali chiudono un fagotto e lo riaprono in fiore.
function Wonders.origami(stage)
	local open = Config.reveals.origami.open
	stage.paint(hex("D98A2E"), hex("EBA548")) -- la luce dietro ai fogli, come in una lanterna
	local size = if DENSITY < 1 then 1.32 else 1
	local across, rows = if DENSITY < 1 then 8 else 10, if DENSITY < 1 then 5 else 6
	local paper = {
		{ hex("E3C79A"), hex("D6B684"), hex("EBC27E") },
		{ hex("27368F"), hex("31449F"), hex("4A62C8") },
		{ hex("123B5E"), hex("1A4E78"), hex("D99A34") },
	}
	local tiles: { { item: Prop, spot: Vector3, up: boolean, far: number, tone: number } } = {}
	for row = 0, rows - 1 do
		for column = -across, across do
			local up = (row + column) % 2 == 0
			local y = (row - rows / 2) * 8.66 * size + (if up then 2.887 else 5.774) * size + 6
			local spot = Vector3.new(column * 5 * size, y, -31)
			table.insert(tiles, {
				item = prop(stage, "tile"),
				spot = spot,
				up = up,
				far = Vector2.new(spot.X, spot.Y - 5).Magnitude,
				tone = if hash(row * 31 + column) > 0.86 then 3 elseif up then 1 else 2,
			})
		end
	end
	local peaks: { { rock: Prop, snow: Prop, spot: Vector3, size: number, at: number } } = {}
	local tints = { hex("5B7BEA"), hex("8A6BE0"), hex("4AA3E8"), hex("6E5AD0"), hex("5B7BEA") }
	for index, spot in
		{
			Vector3.new(0, -7, -21),
			Vector3.new(-13, -7, -17),
			Vector3.new(13.5, -7, -17.5),
			Vector3.new(-24, -7, -21),
			Vector3.new(25, -7, -20),
		}
	do
		peaks[index] = {
			rock = prop(stage, "fold_peak", tints[index]),
			snow = prop(stage, "fold_snow"),
			spot = spot,
			size = if index == 1 then 2 else 1.25,
			at = 0.5 + index * 0.09,
		}
	end
	local fans: { Prop } = {}
	for index = 1, 8 do
		fans[index] = prop(stage, "fan", if index % 2 == 0 then hex("E93B52") else hex("FF6A5A"))
	end
	local petals: { { item: Prop, layer: number, angle: number, late: number } } = {}
	local skins = { hex("FF5C8A"), hex("FF87A8"), hex("FFB4C4") }
	for layer = 1, 3 do
		for index = 1, 8 do
			table.insert(petals, {
				item = prop(stage, "leaf_fold", skins[layer]),
				layer = layer,
				angle = (index + layer % 2 / 2) / 8 * TURN,
				late = index * 0.022,
			})
		end
	end
	local cranes: { { body: Prop, wings: { Prop } } } = {}
	local feathers = { WHITE, hex("FFD24A"), hex("FF6B7A"), hex("6FE0E8"), hex("FFF3DC") }
	for index = 1, many(12) do
		local color = feathers[index % #feathers + 1]
		cranes[index] = {
			body = prop(stage, "crane", color),
			wings = { prop(stage, "crane_wing", color), prop(stage, "crane_wing", color) },
		}
	end
	local bits = burst(swarm(stage, many(46), "bill", feathers, "Paint"), function(index)
		return shell(index, 3, 4)
	end, 15, 1.1)

	Sound.play("riser", 2.2 / open, 0.6)
	for fold, at in { 0.2, 0.6, 1.3, 1.48, 1.66 } do
		stage.cue(at, function()
			Sound.play("swing", 1.2 + fold * 0.12, 0.6)
			Sound.buzz("tap")
		end)
	end
	for note = 1, 5 do
		stage.cue(0.5 + note * 0.09, function()
			Sound.play("era", 1 + note * 0.15, 0.6)
			shake(0.12)
		end)
	end
	stage.cue(1.95, function()
		Sound.play("heart", 1.1, 0.8)
	end)
	stage.cue(open, function()
		Sound.play("swing", 0.8, 1.3)
		Sound.play("sparkle", 1.2)
		shake(1.4)
		wave(stage, 0.4, false, hex("FFD98A"), 32, 0.8)
		rings(stage, Vector3.new(0, 5, 0), { hex("FFF7E8"), hex("FF87A8") }, 44, 0.9)
	end)
	return function(time)
		local after = time - open
		for _, tile in tiles do -- la piega corre dal centro ai bordi, due volte
			local first = smooth(span(time, 0.2 + tile.far * 0.017, 0.62 + tile.far * 0.017))
			local second = smooth(span(after, tile.far * 0.014, 0.42 + tile.far * 0.014))
			local face = paper[(if first < 0.5 then 1 elseif second < 0.5 then 2 else 3)]
			local flip = (first + second) * math.pi
			dye(tile.item, face[tile.tone])
			local lean = (if tile.up then 0.05 else -0.05) + 0.03 * math.sin(time * 2 + tile.far)
			local lift = math.sin(flip) ^ 2 * 5
			local turn = if tile.up then 0 else math.pi
			put(
				tile.item,
				CFrame.new(tile.spot + Vector3.new(0, 0, lift)) * CFrame.Angles(flip + lean, 0, turn),
				size * (1 - 0.12 * math.sin(flip) ^ 2)
			)
		end
		for index, peak in peaks do -- si alzano come in un libro animato
			local up = back(span(time, peak.at, peak.at + 0.42))
			local sway = 0.03 * math.sin(time * 2.4 + index)
			local frame = CFrame.new(peak.spot) * CFrame.Angles((up - 1) * 1.5 + sway, index, 0)
			local grown = if time > peak.at then peak.size * (0.5 + 0.5 * up) else 0
			put(peak.rock, frame, grown)
			put(peak.snow, frame, grown)
		end
		local unfold = span(after, 0.02, 0.62)
		for index, fan in fans do -- il ventaglio si apre a ruota dietro al fiore
			local angle = math.pi / 2 + (index - 1) * math.pi / 4 * back(unfold) - math.max(after, 0) * 0.16
			put(
				fan,
				CFrame.new(0, 5, -8.4 - index * 0.04) * CFrame.Angles(0, 0, angle),
				if after > 0 then 0.35 + 0.72 * back(unfold) else 0
			)
		end
		local squeeze = span(time, 1.95, open)
		for _, petal in petals do
			local layer = petal.layer
			local fly = span(time, 0.62 + petal.late * 3 + layer * 0.05, 1.12 + petal.late * 3 + layer * 0.05)
			local closing =
				back(span(time, 1.05 + (4 - layer) * 0.16 + petal.late, 1.36 + (4 - layer) * 0.16 + petal.late))
			local opened =
				back(span(after, (layer - 1) * 0.07 + petal.late * 0.5, 0.5 + (layer - 1) * 0.07 + petal.late * 0.5))
			local shut = -0.33 - 0.03 * layer + 0.05 * squeeze * math.sin(time * 42 + layer)
			local tilt = mix(1.5, shut, closing)
			if after > 0 then
				tilt = mix(shut, 1.5 - (layer - 1) * 0.24, opened) + 0.03 * math.sin(time * 2.2 + petal.angle * 3)
			end
			local away = (1 - smooth(fly)) * 12
			local rock = if after < 0 then 0.07 * squeeze * math.sin(time * 19) else 0 -- il fagotto freme prima di aprirsi
			local frame = CFrame.Angles(rock, 0, rock)
				* CFrame.Angles(0, petal.angle + (1 - fly) * 2.4, 0)
				* CFrame.new(
					0,
					0.35 + layer * 0.1 + (1 - smooth(fly)) * 9 + math.sin(fly * math.pi) * 2,
					3.7 - layer * 0.5 + away
				)
				* CFrame.Angles(tilt, (1 - fly) * 9, 0)
			put(
				petal.item,
				frame,
				if fly > 0 then (1.24 - layer * 0.14) * (1 + 0.05 * squeeze * (if after < 0 then 1 else 0)) else 0
			)
		end
		for index, crane in cranes do
			local enter = smooth(span(time, 0.75 + hash(index) * 0.5, 1.7 + hash(index) * 0.5))
			local out = if after > 0 then 1 - math.exp(-after * 2) else 0
			local pace = time * (1.5 + 0.4 * hash(index + 5)) + index / #cranes * TURN + out * 1.2
			local wide = mix(34, 9 + 3 * hash(index + 1), enter) + out * 3.5
			local function spot(angle: number): Vector3
				return Vector3.new(
					math.cos(angle) * wide,
					mix(3.5 + 7 * hash(index + 2), 9.5 + 3 * hash(index + 2), out) + math.sin(angle * 2 + index) * 0.9,
					-4 + math.sin(angle) * wide * (if math.sin(angle) > 0 then 0.3 else 0.62) -- mai addosso alla camera
				)
			end
			local here = spot(pace)
			local course = CFrame.lookAt(here, spot(pace + 0.05))
				* CFrame.Angles(0, math.pi, 0)
				* CFrame.Angles(0, 0, 0.35)
			local flap = 0.25 + 0.65 * math.sin(time * 13 + index * 1.7)
			local grown = if enter > 0 then 0.62 + 0.22 * hash(index + 3) else 0
			put(crane.body, course * CFrame.new(0, -0.12 * flap, 0), grown)
			for side, wing in crane.wings do
				local sign = if side == 1 then 1 else -1
				put(wing, course * CFrame.Angles(0, 0, if sign == 1 then flap else math.pi - flap), grown)
			end
		end
		bits(after)
		local near = smooth(span(time, 0.2, open))
		stage.view = {
			angle = -0.14 * (1 - near),
			distance = 27 - 5 * near + 0.8 * squeeze,
			height = 8 - 1.8 * near,
			look = 6.2 - 1.4 * near,
			fov = 45 - 2 * near,
		}
	end
end

-- Un'ala della fenice: tre tratti, ognuno sul cardine del precedente. `raise` alza, `sweep` porta avanti.
type Bird = { body: Prop, tail: { Prop }, wings: { { Prop } } }
local function soar(bird: Bird, frame: CFrame, size: number, raise: { number }, sweep: { number }, time: number)
	put(bird.body, frame, size)
	for side, parts in bird.wings do
		local sign = if side == 1 then 1 else -1
		local joint = frame * CFrame.new(sign * 0.75 * size, 1.7 * size, -0.25 * size)
		for index, part in parts do
			joint *= CFrame.Angles(0, -sign * sweep[index], sign * raise[index])
			put(part, joint, size)
			joint *= CFrame.new(sign * 4.25 * size, 0, 0)
		end
	end
	for index, plume in bird.tail do
		local spread = (index - (#bird.tail + 1) / 2) * 0.27
		put(
			plume,
			frame
				* CFrame.new(spread * size, -1.7 * size, -0.5 * size - math.abs(spread) * 0.3)
				* CFrame.Angles(0.14 + 0.12 * math.sin(time * 5 - index), 0, spread + 0.1 * math.sin(time * 4 + index)),
			size * (1 - math.abs(spread) * 0.35)
		)
	end
end

-- Fenice: il reperto brucia, resta la cenere, e dalla cenere un uccello di fuoco che la chiude tra le ali e la fa rinascere.
function Wonders.phoenix(stage)
	local open = Config.reveals.phoenix.open
	local burnt, birth, proud, clasp = 0.95, 1.5, 2.25, 2.7
	local gloom, warm = { hex("1A0610"), hex("34101A") }, { hex("6A1608"), hex("9E3210") }
	local twin = stage.twin()
	local bird: Bird = {
		body = prop(stage, "phoenix"),
		tail = {},
		wings = {
			{ prop(stage, "wing_in_r"), prop(stage, "wing_mid_r"), prop(stage, "wing_out_r") },
			{ prop(stage, "wing_in_l"), prop(stage, "wing_mid_l"), prop(stage, "wing_out_l") },
		},
	}
	for index = 1, 5 do
		bird.tail[index] = prop(stage, "phoenix_tail")
	end
	Effects.dust(bird.body.parts[1], hex("FF9A2E"), 100)
	for _, wing in bird.wings do
		Effects.dust(wing[3].parts[1], hex("FF6A1E"), 80)
	end
	local fires =
		swarm(stage, many(40), "blaze", { hex("FF5A14"), hex("FF9A1E"), hex("FFD04A"), hex("FF7A1A") }, "Neon")
	local ash, embers = prop(stage, "ash"), prop(stage, "embers", hex("FF7A1E"), "Neon")
	local sparks = swarm(stage, many(34), "spark", { hex("FFB03A"), hex("FF6A1E"), hex("FFE59A") }, "Neon")
	local plumes = swarm(stage, many(22), "feather", { hex("FF5A14"), hex("FF8A1E"), hex("E8360C") }, "Neon")
	Sound.play("zoom", 0.6, 0.7)
	stage.cue(0.1, function()
		Sound.play("tunnel", 0.8, 0.9)
	end)
	stage.cue(burnt, function()
		Sound.play("rubble", 1.3, 0.5)
		Effects.puff(stage.origin.Position + Vector3.new(0, 1, 3))
	end)
	for index, at in { 1.12, 1.4 } do
		stage.cue(at, function()
			Sound.play("heart", 0.85 + index * 0.1)
			Sound.buzz("hit")
			shake(0.25 * index)
		end)
	end
	stage.cue(birth, function()
		Sound.play("boom", 1.1, 0.9)
		Sound.play("riser", 2.2 / (open - birth), 0.9)
		Sound.buzz("boom")
		shake(1.3)
		wave(stage, 0.4, false, hex("FFB03A"), 24, 0.6)
	end)
	stage.cue(proud, function() -- il grido, ad ali spiegate
		Sound.play("zoom", 1.7)
		Sound.play("swing", 0.6, 1.2)
		shake(0.9)
		rings(stage, Vector3.new(0, 10, -6), { hex("FFD98A") }, 34, 0.7)
	end)
	stage.cue(clasp, function()
		Sound.play("swing", 0.8)
	end)
	stage.cue(open, function()
		Sound.play("swing", 0.5, 1.4)
		Sound.play("boom", 0.8)
		shake(2.6)
		wave(stage, 0.4, false, hex("FFD04A"), 38, 0.9)
		rings(stage, Vector3.new(0, 5, 0), { hex("FFF0B8"), hex("FF9A1E"), hex("FF4A1E") }, 48, 1)
		Effects.stars(stage.origin.Position + Vector3.new(0, 6, 4), hex("FFA02E"), 4)
	end)
	return function(time)
		local after = time - open
		local lit = smooth(span(time, birth - 0.1, proud))
		if after < 0 then
			local glow = if time < birth then 0.75 * (1 - span(time, 0.6, 1.15)) else lit
			stage.paint(gloom[1]:Lerp(warm[1], glow), gloom[2]:Lerp(warm[2], glow))
		end
		if time < burnt then
			local melt = span(time, 0.3, burnt) ^ 1.6
			twin.put(CFrame.new(0, 0.3 - 8.6 * melt, 0) * CFrame.Angles(0, time * 0.5, 0), 1, time * (1 - melt))
		else
			twin.hide()
		end
		local heap = smooth(span(time, 0.5, 1)) * (1 - smooth(span(after, -0.15, 0.1)))
		put(
			ash,
			CFrame.identity,
			Vector3.new(0.7 + 0.3 * heap, heap, 0.7 + 0.3 * heap) * (if heap > 0.05 then 1 else 0)
		)
		local beat = pulse(time, 1.12, 0.3) + pulse(time, 1.4, 0.4) + lit
		put(embers, CFrame.new(0, 0.02, 0), if time > 1 and heap > 0.05 then heap * (1 + 0.04 * beat) else 0)
		dye(embers, hex("5A1608"):Lerp(hex("FFC04A"), math.min(beat, 1)))

		-- Le stesse fiamme: prima divorano il reperto, poi, dal colpo di scena, fanno corona al palco.
		for index, flame in fires do
			local flicker = 0.8 + 0.3 * math.sin(time * (11 + 6 * hash(index)) + index * 2)
			local angle = index * 2.4
			if after > 0 then
				angle = index / #fires * TURN
				local burst = 1 + 1.9 * math.exp(-after * 3.2)
				local tall = (0.55 + 0.45 * hash(index))
					* flicker
					* burst
					* math.min(after * 9, 1)
					* (if math.sin(angle) > 0.3 then 0.6 else 1)
				put(flame, CFrame.new(math.cos(angle) * 8.7, 0, math.sin(angle) * 8.7), Vector3.new(0.7, tall, 0.7))
			elseif time < 1.25 then
				local radius = 0.6 + 3.5 * hash(index + 3)
				local heat = back(span(time, hash(index) * 0.35, 0.3 + hash(index) * 0.35))
					* (1 - smooth(span(time, 0.8, 1.25)))
				local tall = heat * flicker * (2.6 - 0.45 * radius) * (0.8 + 0.5 * hash(index + 8))
				put(
					flame,
					CFrame.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
						* CFrame.Angles(0.1 * math.sin(time * 9 + index), 0, 0.1 * math.sin(time * 8 + index * 3)),
					if tall > 0.05 then Vector3.new(0.9 + 0.5 * hash(index), tall, 0.9 + 0.5 * hash(index)) else 0
				)
			elseif time > birth then -- la colonna da cui nasce la fenice
				local radius = 0.8 + 2.2 * hash(index + 3)
				local heat = math.sin(span(time, birth, birth + 0.75) * math.pi)
				local tall = heat * flicker * (3.2 - 0.7 * radius)
				put(
					flame,
					CFrame.new(math.cos(angle) * radius, 0.4, math.sin(angle) * radius),
					if tall > 0.05 then Vector3.new(0.9, tall, 0.9) else 0
				)
			else
				hide(flame)
			end
		end
		for index, spark in sparks do -- faville che salgono sempre
			local rise = (time * (0.35 + 0.3 * hash(index)) + hash(index + 2)) % 1
			local angle = index * 2.4 + time * 0.8
			local radius = 1.5 + 6 * hash(index + 4) * rise ^ 0.5
			put(
				spark,
				CFrame.new(math.cos(angle) * radius, 0.6 + rise * 13, math.sin(angle) * radius - 1),
				(0.12 + 0.16 * hash(index + 1))
					* math.sin(rise * math.pi)
					* (if time < 1.5 and time > 1 then 0.6 else 1)
			)
		end

		-- La fenice: esce dalla cenere, gira attorno al palco, si mostra, chiude le ali, le riapre.
		if time > birth then
			local grow = back(span(time, birth, birth + 0.4))
			local orbit = span(time, birth + 0.08, proud)
			local reach = 8 * math.sin(math.min(orbit * 1.25, 1) * math.pi / 2)
			local function route(at: number): Vector3
				local turn = -math.pi / 2 + at * TURN
				return Vector3.new(math.cos(turn) * reach, 1.5 + 8 * at, math.sin(turn) * reach * 0.8 + 0.4)
			end
			local here = route(orbit)
			local flying = CFrame.lookAt(here, route(orbit + 0.03))
				* CFrame.Angles(0, math.pi, 0)
				* CFrame.Angles(1.05, 0, 0)
				* CFrame.Angles(0, 0.35, 0)
			local face = smooth(span(time, proud - 0.18, proud + 0.05))
			local wrap = smooth(span(time, clasp, open - 0.08))
			local free = if after > 0 then back(span(after, 0, 0.5)) else 0
			local hover = math.sin(time * 6.5)
			local hero = CFrame.new(0, mix(9, 4.3, wrap) + 1 * free + 0.35 * hover, mix(-5, -4.4, wrap) - 3.4 * free)
				* CFrame.Angles(0.12 * wrap, 0, 0)
			local frame = flying:Lerp(hero, face)
			local beat1 = math.sin(time * (if face > 0.5 then 6.5 else 17))
			local lag = math.sin(time * (if face > 0.5 then 6.5 else 17) - 0.9)
			local closed = wrap * (1 - free)
			local raise = {
				mix(0.42 + 0.34 * beat1, 0.06, closed),
				mix(0.12 + 0.28 * lag, 0, closed),
				mix(0.02 + 0.3 * lag, -0.06, closed),
			}
			local sweep = { mix(0.05, 0.55, closed), mix(0.1, 0.95, closed), mix(0.12, 1.05, closed) }
			soar(bird, frame, math.max(grow, 0.05) * mix(1.12, 1.02, wrap), raise, sweep, time)
		end
		for index, plume in plumes do
			if after > 0 then
				local fall = after + hash(index) * 0.4
				local angle = index * 2.4 + fall * 0.7
				local radius = 3 + 9 * (1 - math.exp(-after * 3)) * (0.4 + 0.6 * hash(index + 1))
				put(
					plume,
					CFrame.new(
						math.cos(angle) * radius + math.sin(fall * 4 + index) * 0.7,
						5 + 9 * hash(index + 2) * (1 - math.exp(-after * 3)) - after * 2.1,
						math.sin(angle) * radius * 0.8 - 2
					) * CFrame.Angles(math.sin(fall * 3 + index), angle, math.sin(fall * 4 + index) * 1.2),
					0.7 * math.min(after * 6, 1)
				)
			end
		end
		local rise = smooth(span(time, birth, proud))
		local press = smooth(span(time, clasp, open))
		stage.view = {
			angle = -0.3 + 0.3 * smooth(span(time, 0, proud)),
			distance = 21 + 8 * rise - 4 * press,
			height = 4.2 + 2.4 * rise,
			look = 3.6 + 4.4 * rise - 2.8 * press,
			fov = 42 + 6 * rise - 4 * press,
		}
	end
end

-- Cucù: le lancette corrono a mezzanotte, il cuculo canta, dalle porte esce un carrello con una campana d'oro
-- e l'ultimo colpo di becco la fa saltare.
function Wonders.cuckoo(stage)
	local open = Config.reveals.cuckoo.open
	stage.paint(hex("0C3D66"), hex("14608C"))
	local noon, gates, roll, peck = 1.2, 1.6, 1.72, 2.42
	local calls = { noon + 0.06, noon + 0.52 }
	local house = CFrame.new(0, -0.3, -12)
	local chalet = prop(stage, "chalet")
	local long, short = prop(stage, "hand_long"), prop(stage, "hand_short")
	local doors = { prop(stage, "door_l"), prop(stage, "door_r") }
	local hatches = { prop(stage, "door_l"), prop(stage, "door_r") }
	local body, jaw, spring = prop(stage, "bird"), prop(stage, "bird_jaw"), prop(stage, "spring")
	local wings = { prop(stage, "bird_wing"), prop(stage, "bird_wing") }
	local rails, cart, cloche = prop(stage, "rails"), prop(stage, "cart"), prop(stage, "cloche")
	local wheels: { Prop }, bells: { Prop }, weights: { Prop } = {}, {}, {}
	for index = 1, 4 do
		wheels[index] = prop(stage, "cart_wheel")
	end
	for index = 1, 2 do
		bells[index], weights[index] = prop(stage, "bell"), prop(stage, "pinecone")
	end
	local cogs: { { item: Prop, spot: Vector3, size: number, spin: number } } = {}
	for index, info in
		{
			{ Vector3.new(11.2, 3.2, -13.4), 1, 1 },
			{ Vector3.new(15.6, 8.9, -13.9), 0.8, -1.25 },
			{ Vector3.new(11.4, 13.6, -14.2), 0.62, 1.6 },
		}
	do
		local spot, size, spin = info[1] :: Vector3, info[2] :: number, info[3] :: number
		for _, sign in { 1, -1 } do
			table.insert(cogs, {
				item = prop(stage, "cog", if index % 2 == 0 then hex("E07A5A") else hex("4F78C4"), "Metal"),
				spot = Vector3.new(spot.X * sign, spot.Y, spot.Z),
				size = size,
				spin = spin * sign,
			})
		end
	end
	local nova = burst(
		swarm(stage, many(44), "star", { hex("FFD24A"), WHITE, hex("FF5C7A"), hex("5FE0FF") }, "Neon"),
		function(index)
			return shell(index, 3, 4)
		end,
		16,
		0.45
	)
	for step = 1, 9 do
		stage.cue(0.1 + (step / 9) ^ 0.7 * (noon - 0.16), function()
			Sound.play("tick", 0.8 + step * 0.06, 0.7)
		end)
	end
	Sound.play("riser", 2.2 / open, 0.6)
	stage.cue(noon, function()
		Sound.play("bell", 1.1, 0.9)
		Sound.buzz("hit")
		shake(0.7)
	end)
	for _, at in calls do -- cu-cù: una terza che scende
		stage.cue(at, function()
			Sound.play("era", 2, 1.6)
			Sound.buzz("tap")
		end)
		stage.cue(at + 0.17, function()
			Sound.play("era", 1.6, 1.6)
		end)
	end
	stage.cue(gates, function()
		Sound.play("slam", 1.1)
		Sound.buzz("hit")
		shake(0.9)
		Effects.puff(stage.origin.Position + Vector3.new(0, 1, -8))
	end)
	stage.cue(roll + 0.5, function()
		Sound.play("slam", 1.5, 0.7)
		wave(stage, 0.3, false, hex("FFD24A"), 18, 0.5)
		shake(0.4)
	end)
	for knock = 1, 2 do
		stage.cue(1.98 + knock * 0.285, function()
			Sound.play("copy", 0.7, 0.6)
			shake(0.25)
		end)
	end
	stage.cue(peck, function()
		Sound.play("swing", 1.3)
	end)
	stage.cue(open, function()
		Sound.play("bell", 1.7, 1.2)
		Sound.play("jackpot", 1, 0.5)
		shake(1.8)
		wave(stage, 0.3, false, hex("FFD24A"), 34, 0.8)
		rings(stage, Vector3.new(0, 5, 0), { WHITE, hex("FFD24A"), hex("FF7A8E") }, 44, 0.9)
	end)
	for ring = 1, 4 do -- le campane suonano a festa
		stage.cue(open + ring * 0.38, function()
			Sound.play("bell", if ring % 2 == 0 then 1.35 else 1.7, 0.4)
		end)
	end
	return function(time)
		local after = time - open
		local grown = back(span(time, 0, 0.35))
		local full = 0.7 + 0.3 * grown
		-- la casa molleggia a ogni colpo
		local jolt = pulse(time, noon, 0.25) + pulse(time, gates, 0.25) + pulse(time, open, 0.3)
		local squash = 0.03 * math.sin((time % 1) * 50) * math.min(jolt, 1)
		put(chalet, house, Vector3.new(1 - squash, 1 + squash, 1) * full)
		local turn = (span(time, 0.05, noon) ^ 1.7 - 1) * TURN
		local late = 0.12 * math.exp(-math.max(time - noon, 0) * 7) * math.sin(math.max(time - noon, 0) * 45)
		if after > 0 then -- impazzite, all'indietro
			turn = -after * 0.6
		end
		local dial = house * CFrame.new(Vector3.new(0, 11.4, 1.2) * full)
		put(short, dial * CFrame.Angles(0, 0, -turn - late), 0.4 * grown)
		put(long, dial * CFrame.new(0, 0, 0.15) * CFrame.Angles(0, 0, -turn * 12 - late), 0.36 * grown)

		local wide = elastic(span(time, gates, gates + 0.8)) * 1.9
		for side, door in doors do
			local sign = if side == 1 then 1 else -1
			put(
				door,
				house * CFrame.new(Vector3.new(-3.85 * sign, 0.3, 0.75) * full) * CFrame.Angles(0, -wide * sign, 0),
				full
			)
		end
		local peek = elastic(span(time, noon, noon + 0.5)) * 2.1
		for side, hatch in hatches do
			local sign = if side == 1 then 1 else -1
			put(
				hatch,
				house * CFrame.new(Vector3.new(-1.2 * sign, 14.5, 0.75) * full) * CFrame.Angles(0, -peek * sign, 0),
				Vector3.new(0.312, 0.314, 0.4) * full
			)
		end

		for index, bell in bells do
			local sign = if index == 1 then 1 else -1
			local ring = math.min(pulse(time, noon, 1.6) + (if after > 0 then 1 else 0), 1)
			put(
				bell,
				house * CFrame.new(7.9 * sign, 12, 2.4) * CFrame.Angles(0, 0, 0.75 * ring * math.sin(time * 8.3) * sign),
				0.8 * grown
			)
			local pull = 1.6 * math.sin(time * 1.7 + index * 1.5)
			put(weights[index], house * CFrame.new(8.1 * sign, 4 + pull, 0.6), 0.9 * grown)
		end
		for _, cog in cogs do
			local speed = time * 1.1 + 0.9 * math.max(time - gates, 0) + 1.6 * math.max(after, 0)
			put(cog.item, CFrame.new(cog.spot) * CFrame.Angles(0, 0, speed * cog.spin), cog.size * grown)
		end

		-- Il carrello corre sui binari e frena al centro.
		local run = back(span(time, roll, roll + 0.55))
		local z = mix(-14.5, 0, run)
		local out = time > gates
		put(rails, CFrame.new(0, 0.17, mix(-17, -6.4, back(span(time, gates, gates + 0.35)))), if out then 1 else 0)
		put(cart, CFrame.new(0, 0.12, z), if out then 0.98 else 0)
		for index, wheel in wheels do
			local x, fore = if index % 2 == 0 then 4.9 else -4.9, if index > 2 then 2.2 else -2.2
			put(
				wheel,
				CFrame.new(x, 0.72, z + fore) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, -z / 0.7),
				if out then 0.7 else 0
			)
		end
		local tilt = 0.09
			* math.exp(-math.max(time - roll - 0.4, 0) * 5)
			* math.sin(math.max(time - roll - 0.4, 0) * 22)
		if after < 0 then
			local dent = 0.03 * span(time, open - 0.1, open)
			local knock = math.abs(math.sin((time - 2.2) * 11))
				* span(time, 2.2, 2.3)
				* (1 - span(time, open - 0.25, open - 0.15)) -- qualcosa vuole uscire
			tilt += 0.07 * knock * math.sin(time * 24)
			put(
				cloche,
				CFrame.new(0, 0.38 + 0.55 * knock, z) * CFrame.Angles(tilt, 0, tilt),
				if out then Vector3.new(0.92 + dent, 0.95 - dent, 0.92 + dent) else 0
			)
		else -- salta via roteando
			put(
				cloche,
				CFrame.new(-7 * after, 0.38 + 30 * after - 12 * after * after, -5 * after)
					* CFrame.Angles(-3 * after, 0, 5 * after),
				0.92 * (1 - span(after, 0.7, 1.1))
			)
		end

		-- Il cuculo: due canti, poi il tuffo sulla campana; alla fine dondola accanto al reperto.
		local home = Vector3.new(0, 14.9, -12.6)
		local spot, pitch, sing = home, 0, 0
		if time > noon and time < peck then
			local stretch = 0
			for _, at in calls do
				stretch = math.max(stretch, math.sin(math.clamp((time - at) / 0.42, 0, 1) * math.pi) ^ 0.6)
				sing = math.max(sing, pulse(time, at, 0.14), pulse(time, at + 0.17, 0.2))
			end
			spot = home:Lerp(Vector3.new(0, 14.6, -4.6), stretch)
		elseif time >= peck and after < 0 then
			local rear, stab = smooth(span(time, peck, peck + 0.2)), span(time, peck + 0.18, open) ^ 2
			spot = home:Lerp(Vector3.new(0, 15.5, -6.5), rear):Lerp(Vector3.new(0, 10.6, -1.9), stab)
			pitch = -0.4 * rear + 1.15 * stab
			sing = 0.2
		elseif after >= 0 then
			local swing = 1 - math.exp(-after * 5)
			local boing = math.exp(-after * 2.4) * math.sin(after * 17)
			spot = Vector3.new(0, 10.6, -1.9):Lerp(Vector3.new(6.2 + math.sin(after * 3) * 0.5, 9.6, -3.2), swing)
				+ Vector3.new(0.7 * boing, 1.6 * boing, 0)
			pitch = 1.15 * math.exp(-after * 6) + 0.1 * boing
			sing = math.max(math.sin(after * 9), 0)
		end
		if time > noon then
			local mouth = Vector3.new(0, 15, -12.4)
			local frame = CFrame.new(spot)
				* CFrame.Angles(0, if after > 0 then -0.35 * math.min(after * 4, 1) else 0, 0)
				* CFrame.Angles(pitch, 0, 0.12 * math.sin(time * 9))
			put(body, frame, 1)
			put(jaw, frame * CFrame.new(0, 1.16, 1.5) * CFrame.Angles(0.1 + 0.55 * math.min(sing, 1), 0, 0), 1)
			for side, wing in wings do
				local sign = if side == 1 then 1 else -1
				local flap = 0.35 + (if time > peck then 0.75 else 0.4 * sing) * math.sin(time * 26)
				put(
					wing,
					frame
						* CFrame.new(1 * sign, 0.35, 0)
						* CFrame.Angles(0, if sign == 1 then 0.3 else math.pi - 0.3, 0)
						* CFrame.Angles(0, 0, flap - 0.5),
					1
				)
			end
			local tail = (frame * CFrame.new(0, 0, -1.1)).Position
			local reach = (tail - mouth).Magnitude
			if reach > 0.6 then
				put(spring, CFrame.lookAt(mouth, tail) * CFrame.Angles(0, math.pi, 0), Vector3.new(0.8, 0.8, reach / 8))
			else
				hide(spring)
			end
		end
		nova(after)
		local pull = smooth(span(time, noon - 0.25, gates + 0.1))
		local close = smooth(span(time, roll, open))
		stage.view = {
			angle = 0.28 * (1 - pull) - 0.12 * pull * (1 - close),
			distance = 7 + 19 * pull - 2 * close,
			height = 11.5 - 4 * pull,
			look = 11 - 2.4 * pull - 2.2 * close,
			fov = 42 + 6 * pull - 3 * close,
		}
	end
end

-- Marea: l'onda di Atlantide sommerge il palco, passa una balena, poi l'acqua si avvita dentro una conchiglia che si apre.
function Wonders.tide(stage)
	local open = Config.reveals.tide.open
	local crash, drain = 0.95, 2.1
	stage.paint(hex("0F6C94"), hex("1B8FB4"))
	local great, surface = prop(stage, "great_wave"), prop(stage, "waterline")
	fade(surface, 0.55)
	local lower, upper = prop(stage, "shell_half", hex("FF8FB0")), prop(stage, "shell_half", hex("FF8FB0"))
	local pearl = lump(stage, Enum.PartType.Ball, Vector3.one * 5, hex("FFF6E0"), "Neon")
	local swirl, foam, whale, fluke =
		prop(stage, "swirl"), prop(stage, "foam_ring"), prop(stage, "whale"), prop(stage, "whale_tail")
	local ruins: { { item: Prop, frame: CFrame, size: number } } = {}
	for index, info in
		{
			{ Vector3.new(-8.1, 0, -3.2), 0.72, 0 },
			{ Vector3.new(8.1, 0, -3.2), 0.72, 0 },
			{ Vector3.new(-14, -5, -13), 1.25, 0.1 },
			{ Vector3.new(14.5, -6, -14), 1.3, -0.14 },
		}
	do
		local spot, size, lean = info[1] :: Vector3, info[2] :: number, info[3] :: number
		ruins[index] =
			{ item = prop(stage, "ruin"), frame = CFrame.new(spot) * CFrame.Angles(0, index, lean), size = size }
	end
	local corals: { { item: Prop, frame: CFrame } } = {}
	local reef = { hex("FF5C7A"), hex("FFB03A"), hex("B46BFF"), hex("FF7AC0") }
	for index = 1, 8 do
		local angle = -0.35 - (index - 1) / 7 * (math.pi - 0.7) -- dietro e ai lati, mai davanti al reperto
		corals[index] = {
			item = prop(stage, "coral", reef[index % #reef + 1]),
			frame = CFrame.new(math.cos(angle) * 8.6, 0, math.sin(angle) * 8.6) * CFrame.Angles(0, index * 1.3, 0),
		}
	end
	local shafts = swarm(stage, 6, "shaft", { hex("BFF3FF") }, "Neon")
	local fishes: { { body: Prop, tail: Prop } } = {}
	local scales = { hex("FF7A2E"), hex("FFD23A"), hex("FF4F8A"), hex("7A5CFF"), hex("39E0C8") }
	for index = 1, many(18) do
		fishes[index] = { body = prop(stage, "fish", scales[index % #scales + 1]), tail = prop(stage, "fish_tail") }
	end
	local bubbles: { Prop } = {}
	for index = 1, many(46) do
		bubbles[index] = lump(stage, Enum.PartType.Ball, Vector3.one, hex("D8F8FF"), "Glass")
		fade(bubbles[index], 0.35)
	end
	local drops = burst(
		swarm(stage, many(56), "spark", { hex("7FE8FF"), WHITE, hex("3FA8FF") }, "Neon"),
		function(index)
			return shell(index, 4, 3)
		end,
		18,
		0.5
	)
	Sound.play("tunnel", 0.5, 1)
	Sound.play("riser", 2.2 / crash, 0.7)
	stage.cue(crash, function()
		Sound.play("boom", 0.7, 1.2)
		Sound.play("rubble", 0.7, 0.7)
		Sound.buzz("boom")
		Overlay.flash(hex("D6F6FF"), 0.55, 0.85)
		shake(2)
	end)
	for index = 1, 4 do
		stage.cue(crash + index * 0.25, function()
			Sound.play("era", 0.7 + index * 0.12, 0.5)
		end)
	end
	stage.cue(drain, function()
		Sound.play("zoom", 0.55)
		Sound.play("riser", 2.2 / (open - drain), 0.9)
		Sound.buzz("hit")
	end)
	stage.cue(open, function()
		Sound.play("sparkle", 0.8, 1.2)
		Sound.play("boom", 1, 0.8)
		shake(1.8)
		wave(stage, 0.4, false, hex("9FF0FF"), 38, 0.9)
		rings(stage, Vector3.new(0, 5, 0), { WHITE, hex("5FD8FF"), hex("FF9AC0") }, 46, 1)
		Effects.stars(stage.origin.Position + Vector3.new(0, 6, 4), hex("9FF0FF"), 4)
	end)
	return function(time)
		local after = time - open
		local under = time > crash
		local suck = smooth(span(time, drain, open - 0.05))
		if under and after < 0 then
			local deep, back2 = hex("06407E"), hex("0B5CA6")
			stage.paint(deep:Lerp(hex("0B1E54"), suck), back2:Lerp(hex("154A8C"), suck))
		end
		if time < crash + 0.12 then
			local rush = span(time, 0, crash + 0.05)
			put(great, CFrame.new(0, -17 + 15 * smooth(span(time, 0, 0.6)), -27 + 36 * rush ^ 2.2), 1 + 0.3 * rush)
		else
			hide(great)
		end
		-- Il pelo dell'acqua: sale oltre la camera con l'onda e riscende quando il vortice la beve.
		local level = if under then mix(17, -9, suck) else -6 + 2 * span(time, 0, crash)
		put(surface, CFrame.new(0, level, 0), if after < 0 then 1 else 0)

		for _, ruin in ruins do
			local tremble = if time < crash then 0.02 * math.sin(time * 60) * span(time, 0.3, crash) else 0
			put(ruin.item, ruin.frame * CFrame.Angles(tremble, 0, tremble), ruin.size)
		end
		for index, coral in corals do
			local sway = 0.12 * math.sin(time * 2.6 + index)
			put(
				coral.item,
				coral.frame * CFrame.Angles(sway, 0, sway),
				(0.55 + 0.25 * hash(index)) * back(span(time, crash + index * 0.05, crash + 0.4 + index * 0.05))
			)
		end
		for index, shaft in shafts do
			local x = (index - 3.5) * 8.5 + math.sin(time * 0.7 + index) * 1.5
			fade(shaft, 0.8 + 0.08 * math.sin(time * 2 + index * 2))
			put(
				shaft,
				CFrame.new(x, -9, -26 - index % 3 * 2) * CFrame.Angles(0, 0, 0.3),
				if under and suck < 0.6 then 1.15 else 0
			)
		end
		if under and time < drain + 0.45 then
			local cross = span(time, crash - 0.1, drain + 0.45)
			local x, y = mix(-34, 38, cross), 10.5 + 2.4 * math.sin(cross * math.pi) - 1
			local course = CFrame.new(x, y, -19)
				* CFrame.Angles(0, math.pi / 2, 0)
				* CFrame.Angles(-0.16 * math.cos(cross * math.pi), 0, 0.22)
			put(whale, course, 1.5)
			put(fluke, course * CFrame.new(0, 0.3, -8.6) * CFrame.Angles(0.5 * math.sin(time * 5), 0, 0), 1.5)
		else
			hide(whale)
			hide(fluke)
		end
		for index, fish in fishes do
			local frame, grown = CFrame.identity, 0
			local wide = 7.5 + 6 * hash(index)
			local seat = index / #fishes * TURN
			if under and after < 0 then -- in banco attorno al palco, poi risucchiati
				local angle = seat + (time - crash) * (1.3 + 0.4 * hash(index + 1)) + suck ^ 2 * 9
				local radius = wide * (1 - suck ^ 1.5)
				local y = mix(2 + 8.5 * hash(index + 2) + 0.5 * math.sin(time * 3 + index), 2.4, suck ^ 1.5)
				frame = CFrame.new(math.cos(angle) * radius * 1.15, y, math.sin(angle) * radius * 0.85 - 1)
					* CFrame.Angles(0, -angle, 0)
				grown = (0.75 + 0.45 * hash(index + 3))
					* math.min((time - crash) * 5, 1)
					* (1 - span(time, open - 0.25, open - 0.05))
			elseif after > 0 and index <= 8 then -- e alla fine saltano fuori dall'acqua, a turno
				local hop = (after * 0.85 - hash(index) * 0.7)
				if hop > 0 and hop < 1 then
					local angle = -math.pi * (0.02 + (index - 1) / 7 * 0.96) - hop * 0.5 -- ai lati e dietro, mai davanti
					frame = CFrame.new(
						math.cos(angle) * 11.5,
						-3 + 12 * math.sin(hop * math.pi),
						math.sin(angle) * 11.5
					) * CFrame.Angles(0, math.pi - angle, 0) * CFrame.Angles(-1.1 * math.cos(hop * math.pi), 0, 0)
					grown = 0.95
				end
			end
			local wag = math.sin(time * 15 + index)
			put(fish.body, frame * CFrame.Angles(0, 0.18 * wag, 0), grown)
			put(fish.tail, frame * CFrame.new(0, 0, -1.15 * grown) * CFrame.Angles(0, -0.55 * wag, 0), grown)
		end
		for index, bubble in bubbles do
			if under and after < 0 then
				local rise = ((time - crash) * (0.45 + 0.35 * hash(index)) + hash(index + 3)) % 1
				local angle = index * 2.4 + suck * 8
				local radius = (2.5 + 11 * hash(index + 1)) * (1 - 0.8 * suck)
				put(
					bubble,
					CFrame.new(
						math.cos(angle) * radius + 0.4 * math.sin(time * 5 + index),
						-1 + rise * 15,
						math.sin(angle) * radius * 0.8
					),
					(0.25 + 0.75 * hash(index + 2) ^ 2) * (1 - 0.6 * suck)
				)
			else
				hide(bubble)
			end
		end
		-- Il vortice si stringe e si infila nella conchiglia.
		local spin = CFrame.Angles(0, -time * 7 - suck * 6, 0)
		if time > drain and after < 0 then
			local thin = mix(1.9, 0.25, suck)
			put(
				swirl,
				CFrame.new(0, 1.4, 0) * spin,
				Vector3.new(thin, mix(1.15, 0.2, suck ^ 2.4), thin) * math.min((time - drain) * 6, 1)
			)
		else
			hide(swirl)
		end
		local recede = smooth(span(time, drain + 0.2, open))
		put(
			foam,
			CFrame.new(0, 0.2, 0) * CFrame.Angles(0, time * 0.4, 0),
			if time > drain + 0.2 then mix(1.5, 0.8, recede) + 0.12 * math.max(after, 0) else 0
		)
		if after > 1 then
			fade(foam, span(after, 1, 2))
		end

		local swell = 1 + 0.025 * span(time, open - 0.5, open) * math.sin(time * 48)
		local gap = 0.05 + 0.07 * suck + (if after > 0 then 1.7 * elastic(span(after, 0, 1.1)) else 0)
		local hinge = CFrame.new(0, 1.35, -5)
		local seen = if time > crash - 0.05 then 0.86 * swell * back(span(time, crash - 0.05, crash + 0.3)) else 0
		put(lower, hinge * CFrame.Angles(0, 0, math.pi), Vector3.new(1, 0.62, 1) * seen)
		put(upper, hinge * CFrame.Angles(-gap, 0, 0), seen)
		put(
			pearl,
			CFrame.new(0, 1.9, -0.2),
			if under and after < 0
				then Vector3.new(1.9, 0.18 + 0.12 * suck, 1.75) * (0.9 + 0.06 * math.sin(time * 7))
				else 0
		)
		drops(after)
		if time < crash then
			shake(0.7 * span(time, 0.1, crash))
		else
			shake(0.45 * suck * (if after < 0 then 1 else 0))
		end
		local calm = smooth(span(time, crash, drain))
		stage.view = {
			angle = if under then 0.32 - 0.32 * smooth(span(time, crash, open)) else 0,
			distance = if under then 27 - 4 * calm else 27,
			height = if under then 5.4 + 0.5 * math.sin(time * 2.2) else 3,
			look = if under then 5.6 - 0.8 * suck else 6.5,
			fov = if under then 46 - 3 * suck else 52,
		}
	end
end

return Wonders
