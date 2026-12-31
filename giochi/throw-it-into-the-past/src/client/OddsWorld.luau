--!strict
-- Il numero vero, in 3D: "1 IN" e le cifre cadono una alla volta davanti al mondo e dietro il pet. Tutti i pezzi appartengono al palco.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Kit = require(script.Parent.StageKit)
local Pieces = require(ReplicatedStorage.Shared.ScenePieces)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local hex, span, smooth, back = Kit.hex, Kit.span, Kit.smooth, Kit.back
local put, piece = Kit.put, Kit.piece
local TURN, WHITE = Kit.TURN, Kit.WHITE
local GOLD, ROSE = hex("FFD654"), hex("FF9C8A")

local Forge = {}

function Forge.prepare(scene: Kit.Stage, grade: number, n: number, quiet: boolean): (number, number, number) -> ()
	local roll = Config.odds[grade].roll
	Builder.warmScene("glyph")
	-- un pezzo per posto e per segno, creato la prima volta che serve e poi riusato
	local pool: { [string]: Kit.Prop } = {}
	local function glyph(slot: string, name: string): Kit.Prop
		local key = slot .. name
		local item = pool[key]
		if not item then
			item = piece(scene, name)
			item.parts[1]:SetAttribute("Slot", slot)
			pool[key] = item
		end
		return item
	end
	type Glyph = { item: Kit.Prop, x: number, order: number }
	-- "1 IN" e il numero, da sinistra: restituisce i pezzi e la larghezza della fila
	local function lay(count: number): ({ Glyph }, number)
		local list: { Glyph } = {}
		local width, order = 0, 0
		local function add(slot: string, name: string, gap: number, fresh: boolean)
			if fresh then
				order += 1
			end
			local wide = Pieces.pieces[name].size[1]
			table.insert(list, { item = glyph(slot, name), x = width + wide / 2, order = order })
			width += wide + gap
		end
		add("Prefix", "dtext", 0.4, true)
		local text = string.format("%.0f", count)
		for index = 1, #text do
			local digit = string.sub(text, index, index)
			add(`Digit{index}_{digit}`, `d{digit}`, 0.07, true)
			if index < #text and (#text - index) % 3 == 0 then
				add(`Comma{index}`, "dcomma", 0.07, false)
			end
		end
		return list, width - 0.07
	end
	local stars = if grade >= 9
		then Kit.swarm(scene, if quiet then 6 else 12, "star", { GOLD, ROSE, WHITE }, "Neon")
		else {}
	local shown: { Glyph } = {}
	local landed, level = 0, 1

	local function tint(base: Color3, at: number, time: number, final: boolean): Color3
		if not final then
			return base
		elseif grade == 9 then
			return Color3.fromHSV((time * 0.25 - at * 0.6) % 1, 0.7, 1)
		elseif grade == 8 then
			return base:Lerp(GOLD, smooth(math.abs((at * 2 - time * 0.7) % 2 - 1)))
		elseif grade == 7 then
			return base:Lerp(ROSE, at)
		end
		return base
	end

	return function(after: number, remaining: number, tape: number)
		local camera = workspace.CurrentCamera
		for _, one in shown do
			Kit.hide(one.item)
		end
		if not camera or after < -roll then
			for _, star in stars do
				Kit.hide(star)
			end
			return
		end
		-- il conto si fa qui, con le cifre vere (Rules.counter): la materia sale di grado con lui
		local count = if after >= 0 then n else Rules.counter(n, grade, math.min((after + roll) / roll, 1 - 1e-9))
		local reached = Rules.grade(count)
		if reached > level then
			level = reached
			Effects.shake = math.max(Effects.shake, if quiet then 0 else 0.1 * reached)
		end
		local glyphs, width = lay(count)
		shown = glyphs
		local lens = scene.origin:ToObjectSpace(camera.CFrame)
		local distance = lens.Position.Magnitude + 10 -- dietro il pet, davanti al mondo
		local height = 2 * distance * math.tan(math.rad(camera.FieldOfView) / 2)
		local aspect = camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1)
		local safe = Ui.gui.AbsoluteSize.Y / camera.ViewportSize.Y
		local milestone = grade == 6 or grade == 9
		local tall = height * safe * (0.095 + 0.0055 * (math.max(reached, 1) - 1)) -- più è raro più è grande
		local wide = math.min(tall, 0.72 * height * aspect / width)
		local centre = (
			0.5
			- (1 - safe)
			- safe * (if milestone and grade >= 9 then 0.205 elseif milestone then 0.19 else 0.125)
		) * height
		local frame = lens * CFrame.new(0, centre - tall / 2, -distance)
		local leave = smooth(span(remaining, 0, 0.3))
		local come = back(span(after + roll, 0, 0.3))
		local last = glyphs[#glyphs].order
		local gap = math.min(0.45, (after + remaining) * 0.35) / last -- all'uscita del pet le cifre battono una per una
		-- il grado più basso è crema: in 3D si perde sugli sfondi chiari, qui è blu acceso
		local base = hex(if reached == 1 then "2F7BFF" else Config.odds[reached].color)
		for index, one in glyphs do
			local final = one.order == last
			local since = after - (one.order - 1) * gap
			if after >= 0 and since >= 0 and one.order > landed then
				landed = one.order
				Sound.play(
					if final then "digitlast" else "digit",
					0.8 + 0.5 * one.order / last,
					if final then 1 else 0.6
				)
				Sound.buzz(if final and grade >= 5 then "boom" else "tap")
				if not quiet and (grade >= 6 or final) then
					Effects.shake = math.max(Effects.shake, if final then 0.3 + grade * 0.06 else 0.25)
				end
			end
			local squash = if quiet
					or after < 0
					or since < 0
				then 0
				else math.exp(-9 * since) * math.cos(since * 22) * 0.34
			local swell = if final and after >= 0 then 1 + 0.16 * math.exp(-5 * math.max(since, 0)) else 1
			local x = (one.x - width / 2) * wide
			local bob = if quiet then 0 else math.sin(tape * 2.6 + index * 0.6) * 0.035
			one.item.parts[1].Color = tint(base, one.x / width, tape, after >= 0)
			put(
				one.item,
				frame * CFrame.new(x, (math.max(squash, 0) + bob) * tall, 0),
				Vector3.new(wide * (1 + squash), tall * (1 - squash), wide) * swell * leave * come
			)
		end
		-- dal miliardo in su stelle e scintille orbitano attorno al numero
		local out = back(span(after, 0.3, 0.8)) * leave
		for index, star in stars do
			local angle = index / #stars * TURN + tape * 0.9
			put(
				star,
				frame
					* CFrame.new(
						math.cos(angle) * (width / 2 + 1.1) * wide,
						(0.5 + math.sin(angle) * 1.25) * tall,
						math.sin(angle) - 1
					)
					* CFrame.Angles(0, 0, tape * 2 + index),
				tall * 0.32 * out
			)
		end
	end
end

return Forge
