--!strict
-- Le schiuse: come il reperto tornato dal passato diventa creatura. Una per rarità, sempre più grande.
--   1 polvere: si sgretola in un mucchio che respira, e la creatura ne esce
--   2 clessidra: si macina nell'ampolla alta e la sabbia che scende modella la creatura
--   3 riavvolgimento: scoppia, il tempo si ferma con le schegge in aria, poi torna indietro e si ricompone in lei
--   4 una vita in tre secondi: nasce cucciolo, corre in tondo fra i suoi echi e a ogni giro cresce
--   5 l'incontro: da due portali arrivano quella del passato e quella del futuro, e si fondono a mezz'aria
--   6 clessidra eterna: si capovolge due volte, poi buio, due occhi aperti, e il vetro esplode
-- Ogni funzione prepara la scena e restituisce il passo da eseguire a ogni fotogramma, con i secondi da quando è comparso il reperto.
-- A `length` secondi la creatura è nata: da lì il suo corpo lo muove Cinematic; il passo continua solo per far uscire gli attrezzi.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Kit = require(script.Parent.StageKit)
local Lens = require(script.Parent.Lens)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Overlay = require(script.Parent.Overlay)
local Sound = require(script.Parent.Sound)

type Prop = Kit.Prop
type Step = Kit.Step

local WHITE, TURN, DENSITY = Kit.WHITE, Kit.TURN, Kit.DENSITY
local hex, many, hash, span, smooth = Kit.hex, Kit.many, Kit.hash, Kit.span, Kit.smooth
local back, elastic, shades = Kit.back, Kit.elastic, Kit.shades
local prop, lump, put, hide = Kit.prop, Kit.lump, Kit.put, Kit.hide
local swarm, shell, wave = Kit.swarm, Kit.shell, Kit.wave
local BLACK = Color3.new()
local FACE = "20183C" -- in tutti gli animali occhi e bocca hanno questo colore
local SAND = hex("E8B96A")

-- Un personaggio della scena: un modello a cui si cambia materia a piacere e che poi ritrova la sua.
type Coat = { color: Color3, material: Enum.Material, reflectance: number, transparency: number }
export type Actor = { prop: Prop, own: { Coat }, eyes: { boolean }, wearing: string }

local Births = {}

-- `model` è già sul palco, a grandezza 1; `name` il nome dei suoi pezzi in Meshes.
function Births.actor(stage: Kit.Stage, model: Model, name: string): Actor
	local new: Prop = { parts = {}, sizes = {}, rests = {}, stage = stage, shown = true }
	local own: { Coat }, eyes: { boolean } = {}, {}
	for index, data in Meshes.models[name] do
		local part = model:FindFirstChild(`{name}_{index}`) :: BasePart
		new.parts[index], new.sizes[index] = part, part.Size
		new.rests[index] = stage.origin:ToObjectSpace(part.CFrame)
		own[index] = {
			color = part.Color,
			material = part.Material,
			reflectance = part.Reflectance,
			transparency = part.Transparency,
		}
		eyes[index] = string.find(data[1], FACE, 1, true) ~= nil
	end
	return { prop = new, own = own, eyes = eyes, wearing = "own" }
end

-- Tutto di una materia sola, occhi compresi. Tiene un'ombra dei colori veri, così la forma si legge.
local function coat(actor: Actor, color: Color3, kind: string, transparency: number?)
	local wanted = `{color:ToHex()}{kind}{transparency or 0}`
	if actor.wearing == wanted then
		return
	end
	actor.wearing = wanted
	for index, part in actor.prop.parts do
		local real = actor.own[index].color
		local light = real.R * 0.3 + real.G * 0.59 + real.B * 0.11
		Builder.finish(part, kind, color:Lerp(BLACK, 0.42 * (1 - light)):Lerp(WHITE, 0.18 * light))
		part.Transparency = transparency or 0
	end
end

-- Un pezzo ritrova il suo aspetto.
function Births.bare(actor: Actor, index: number)
	local part, own = actor.prop.parts[index], actor.own[index]
	part.Color, part.Material = own.color, own.material
	part.Reflectance, part.Transparency = own.reflectance, own.transparency
end
function Births.restore(actor: Actor)
	if actor.wearing ~= "own" then
		actor.wearing = "own"
		for index in actor.own do
			Births.bare(actor, index)
		end
	end
end
-- Solo gli occhi: il primo segno di vita.
local function wake(actor: Actor)
	if actor.wearing ~= "awake" then
		actor.wearing = "awake"
		for index in actor.own do
			if actor.eyes[index] then
				Births.bare(actor, index)
			end
		end
	end
end

export type Cast = {
	relic: Actor, -- il reperto, appena comparso
	body: Actor, -- la creatura, senza ciò che porta
	plain: Actor, -- lei stessa coi colori di una qualunque, per il falso finale
	twin: () -> Actor, -- un'altra uguale
	scale: number,
	tall: number, -- la creatura a grandezza `scale`
	wide: number,
	relicTall: number,
	giant: boolean, -- il reperto è già al suo posto: niente saltello
	length: number, -- quando nasce
	color: Color3, -- della rarità
	cue: (number, () -> ()) -> (),
	say: (Phase) -> (), -- il falso finale parla sullo schermo
}
export type Phase = "card" | "stop" | "back"
export type Birth = (Kit.Stage, Cast) -> Step

-- Il reperto appena comparso: rimbalza e si gira verso chi guarda.
local function hello(cast: Cast, time: number): (CFrame, number)
	if cast.giant then
		return CFrame.Angles(0, time * 0.2, 0), cast.scale
	end
	local frame = CFrame.new(0, 0.35 + math.sin(time * 3) * 0.2, 0) * CFrame.Angles(0, -2.4 * math.exp(-time * 2.6), 0)
	return frame, cast.scale * (0.4 + 0.6 * elastic(time / 0.9))
end

local function boom(stage: Kit.Stage, y: number, color: Color3, size: number)
	wave(stage, y, false, color, 14 + size * 8, 0.45)
	Effects.shake = math.max(Effects.shake, size * 0.7)
	Sound.buzz(if size > 1 then "boom" else "hit")
end

-- 1. Polvere: il reperto si affloscia in sabbia, il mucchio respira due volte, la creatura si tira su impastandosi.
local function dust(stage: Kit.Stage, cast: Cast): Step
	local relic, body = cast.relic, cast.body
	local heap = lump(stage, Enum.PartType.Ball, Vector3.one, SAND:Lerp(BLACK, 0.1), "Paint")
	local grains = swarm(stage, many(40), "chunk", shades(SAND), "Paint")
	local FALL, RISE, EYES = 0.35, cast.length * 0.53, cast.length - 0.2
	cast.cue(FALL, function()
		Sound.play("rubble", 1.3, 0.8)
		Effects.puff(stage.origin.Position)
	end)
	cast.cue(FALL + 0.36, function()
		Sound.play("heart", 1.2, 0.8)
	end)
	cast.cue(RISE, function()
		Sound.play("heart", 1.4)
		Sound.play("riser", 2.6 / (cast.length - RISE), 0.5)
		boom(stage, 0.3, SAND, 0.6)
	end)
	cast.cue(EYES, function()
		Sound.play("bell", 1.7, 0.5)
	end)
	return function(time)
		local up = span(time, RISE, EYES)
		if time < FALL + 0.32 then
			local frame, scale = hello(cast, time)
			local melt = smooth(span(time, FALL, FALL + 0.32))
			if melt > 0 then
				coat(relic, SAND, "Paint")
			end
			local shiver = CFrame.new(math.sin(time * 60) * 0.12 * span(time, 0.1, FALL), 0, 0)
			put(relic.prop, frame * shiver, scale * Vector3.new(1 + 0.6 * melt, 1 - 0.95 * melt, 1 + 0.6 * melt))
		else
			hide(relic.prop)
		end
		local pile = smooth(span(time, FALL + 0.05, FALL + 0.35)) * (1 - smooth(up))
		if pile > 0.02 then
			local breath = 1 + 0.22 * math.abs(math.sin((time - FALL - 0.3) * 11)) * span(time, FALL + 0.3, FALL + 0.4)
			local wide = cast.wide * 1.25 * pile / math.sqrt(breath)
			put(heap, CFrame.new(0, 0.05, 0), Vector3.new(wide, cast.tall * 0.62 * pile * breath, wide))
		else
			hide(heap)
		end
		if up > 0 and time < cast.length then
			coat(body, SAND, "Paint")
			if time > EYES then
				wake(body)
			end
			local grow = back(up)
			local wobble = math.sin(up * 22) * 0.1 * (1 - up)
			put(
				body.prop,
				CFrame.Angles(0, (1 - up) * 1.6, wobble),
				cast.scale * Vector3.new(1.35 - 0.35 * grow, math.max(grow, 0.04), 1.35 - 0.35 * grow)
			)
		elseif time < cast.length then
			hide(body.prop)
		end
		for index, grain in grains do -- granelli che le salgono attorno mentre prende forma
			local at = (hash(index) + up * 1.6) % 1
			local shown = math.sin(math.clamp(up, 0, 1) * math.pi)
			local angle = index * 2.4 + up * 9
			local radius = cast.wide * (0.75 - 0.3 * at) + 0.4
			put(
				grain,
				CFrame.new(math.cos(angle) * radius, at * cast.tall * up, math.sin(angle) * radius)
					* CFrame.Angles(angle, index, 0),
				(0.12 + 0.2 * hash(index + 3)) * shown
			)
		end
		local near = smooth(span(time, FALL, RISE))
		stage.view = {
			angle = 0.4 * near - 0.6 * smooth(up),
			distance = 11 + cast.tall * (1.35 - 0.35 * near + 0.2 * up),
			height = 5.5 - 2.6 * near + 1.4 * up,
			look = cast.tall * (0.5 - 0.3 * near + 0.24 * up),
			fov = 42,
		}
	end
end

-- 2 e 6. La clessidra. `pours`: quando comincia e finisce ogni colata; fra l'una e l'altra si capovolge.
type Pour = { from: number, till: number, color: Color3 }
local function glasswork(stage: Kit.Stage, cast: Cast, pours: { Pour }, dark: number?): Step
	local relic = cast.relic
	local bodies = { cast.body, if #pours > 1 then cast.twin() else cast.body }
	local size = math.max(cast.tall / 0.95, cast.wide / 1.2) -- il modello è alto 3, un'ampolla 1,2
	local floor, neck, top = 0.27 * size, 1.5 * size, 3 * size
	local center = CFrame.new(0, neck, 0)
	local glass = prop(stage, "hourglass", cast.color)
	for index, part in glass.parts do
		if index == 2 or index == 3 or index == 5 then -- la sua sabbia: qui è quella del reperto
			part.Transparency = 1
		elseif index == 1 then
			part.Transparency = 0.78
		elseif index == 7 then
			part.Color = cast.color:Lerp(WHITE, 0.2):Lerp(BLACK, 0.25)
		end
	end
	local stream = lump(stage, Enum.PartType.Cylinder, Vector3.one, SAND, "Paint")
	local grains = swarm(stage, many(44), "chunk", shades(SAND), "Paint")
	local bits = if dark then swarm(stage, many(46), "shard", { hex("D8F2FF"), cast.color }, "Glass") else {}
	local FLIP, GRIND = 0.34, 0.5
	local EYES = if dark then dark + 0.5 else cast.length - 0.3
	cast.cue(0.08, function()
		Sound.play("swing", 0.8)
	end)
	cast.cue(0.42, function()
		Sound.play("slam", 1.2)
		boom(stage, 0.3, cast.color, 0.8)
	end)
	cast.cue(GRIND, function()
		Sound.play("rubble", 1.7, 0.7)
	end)
	for index, pour in pours do
		for note = 0, 7 do -- una nota per ogni strato, sempre più su
			cast.cue(pour.from + (pour.till - pour.from) * note / 8, function()
				Sound.play("tick", 0.8 + note * 0.12 + index * 0.15, 0.8)
			end)
		end
		if index > 1 then
			cast.cue(pour.from - FLIP, function()
				Sound.play("swing", 0.65 + index * 0.1)
				Sound.play("zoom", 1.2)
			end)
			cast.cue(pour.from, function()
				Sound.play("era", 0.7 + index * 0.35, 1.3)
				boom(stage, 0.3, pour.color, 0.7 + index * 0.35)
				wave(stage, neck, true, pour.color, 18 + index * 8, 0.5)
				Overlay.flash(pour.color, 0.25, 0.3)
				for number, grain in grains do
					grain.parts[1].Color = shades(pour.color)[number % 3 + 1]
				end
				stream.parts[1].Color = pour.color
			end)
		end
	end
	if dark then
		cast.cue(dark, function() -- il tempo si ferma: buio, niente musica di sabbia, un battito
			stage.paint(hex("04020A"), hex("0A0616"))
			Lens.look("hush", cast.color, 0.15)
			Sound.play("heart", 0.8)
			coat(cast.body, hex("07050E"), "Paint")
			for index, part in glass.parts do
				if index ~= 1 and part.Transparency < 1 then
					part.Color = part.Color:Lerp(BLACK, 0.88)
					part.Material = Enum.Material.SmoothPlastic
				end
			end
		end)
		cast.cue(EYES, function()
			for index, part in cast.body.prop.parts do
				if cast.body.eyes[index] then
					Builder.finish(part, "Neon", cast.color:Lerp(WHITE, 0.35))
				end
			end
			Sound.play("bell", 0.8, 0.9)
			Sound.play("heart", 1)
			Sound.buzz("hit")
		end)
		for crack = 1, 3 do
			cast.cue(cast.length - 0.62 + crack * 0.15, function()
				Sound.play("crack", 0.8 + crack * 0.2, 0.9)
				Sound.buzz("tap")
				Effects.shake = math.max(Effects.shake, crack * 0.3)
			end)
		end
		cast.cue(cast.length, function()
			Sound.play("shatter", 0.9)
			wave(stage, neck, true, WHITE, 60, 0.9)
			wave(stage, 0.4, false, cast.color, 70, 1.1)
		end)
	else
		cast.cue(EYES, function()
			Sound.play("bell", 1.5, 0.6)
		end)
	end

	local function turned(time: number): (number, number) -- mezzi giri fatti, colata in corso
		local turn, current = 0, 1
		for index = 2, #pours do
			turn += back(span(time, pours[index].from - FLIP, pours[index].from))
			current = if time >= pours[index].from - 0.02 then index else current
		end
		return turn, current
	end
	local relicScale =
		math.min(cast.scale, 0.95 * size / cast.relicTall, 0.9 * size / math.max(cast.wide, 1) * cast.scale)

	return function(time)
		local gone = span(time, cast.length, cast.length + 0.45)
		local come = back(span(time, 0.05, 0.45))
		local turn, current = turned(time)
		local pour = pours[current]
		local level = smooth(span(time, pour.from, pour.till))
		local sway = CFrame.Angles(0, time * 0.35 + (1 - come) * 4, 0)
		local shake = if dark then span(time, cast.length - 0.5, cast.length) * 0.16 else 0
		local rattle = CFrame.new(math.sin(time * 71) * shake, 0, 0)
		if dark and gone > 0 then
			hide(glass)
		else -- arriva dall'alto avvitandosi; alla fine torna su, stringendosi
			put(
				glass,
				CFrame.new(0, 14 * (1 - come) + 34 * gone ^ 2, 0)
					* rattle
					* center
					* sway
					* CFrame.Angles(0, 0, turn * math.pi),
				size * math.max(come, 0.05) * (1 - gone)
			)
		end
		-- il reperto sale nell'ampolla alta e si macina
		if time < GRIND + 0.5 then
			local frame, scale = hello(cast, time)
			local lift = smooth(span(time, 0.05, 0.42))
			local mill = span(time, GRIND, GRIND + 0.5)
			local high = CFrame.new(0, lift * neck * 1.12 - mill * 0.1 * size, 0)
			if mill > 0 then
				coat(relic, SAND, "Paint")
			end
			put(
				relic.prop,
				frame:Lerp(CFrame.identity, lift) * high * CFrame.Angles(0, mill * mill * 26, 0),
				(scale + (relicScale - scale) * lift) * Vector3.new(1 - mill, math.max(1 - mill * 1.1, 0.01), 1 - mill)
			)
		else
			hide(relic.prop)
		end
		-- i granelli girano nell'imbuto e uno alla volta scendono
		local falling = time > pour.from - 0.05 and time < pour.till
		local foot = floor + cast.tall * level
		for index, grain in grains do
			local leave = pour.from + (pour.till - pour.from) * (index / #grains) * 0.92
			local shown = if current == 1
				then span(time, GRIND + 0.15, GRIND + 0.45)
				else span(time, pour.from - 0.1, pour.from + 0.1)
			local drop = span(time, leave, leave + 0.22)
			if shown == 0 or drop >= 1 then
				hide(grain)
				continue
			end
			local drain = 1 - span(time, pour.from, pour.till) * 0.7
			local angle = index * 2.4 + time * (7 + 5 * (1 - drain))
			local y = 0.16 + 0.75 * hash(index) * drain
			local radius = size
				* math.min(y * 0.85, 0.62)
				* (0.35 + 0.65 * hash(index + 9))
				* (1 - math.min(drop * 5, 1))
			put(
				grain,
				CFrame.new(
					math.cos(angle) * radius,
					if drop > 0 then neck + (foot - neck) * drop ^ 1.6 else neck + size * y,
					math.sin(angle) * radius
				) * CFrame.Angles(angle, index, 0),
				size * (0.035 + 0.035 * hash(index + 5)) * shown
			)
		end
		if falling and foot < neck - 0.2 then
			local thick = size * 0.05 * (1 + 0.25 * math.sin(time * 40))
			local tall = neck + 0.1 * size - foot
			put(
				stream,
				CFrame.new(0, foot + tall / 2, 0) * CFrame.Angles(0, 0, math.pi / 2),
				Vector3.new(tall, thick, thick)
			)
		else
			hide(stream)
		end
		-- la creatura: strato su strato in basso; quella di prima, capovolta, si svuota dall'alto
		if time < cast.length then
			local new, old = bodies[(current - 1) % 2 + 1], bodies[current % 2 + 1]
			local grown = cast.scale * (1 - 0.1 * (#pours - current))
			local wake_ = time >= EYES
			if time >= pour.from then
				if not (dark and time >= dark) then
					coat(new, pour.color, if current > 1 then "Metal" else "Paint")
					if wake_ then
						wake(new)
					end
				end
				local breath = if dark and time >= dark then 1 + 0.05 * math.sin((time - dark) * 6) else 1
				local wide = (1.3 - 0.3 * level) / math.sqrt(breath)
				local peek = if not dark then math.sin(span(time, EYES, cast.length) * TURN) * 0.45 else 0
				put(
					new.prop,
					rattle * CFrame.new(0, floor, 0) * CFrame.Angles(0, (1 - level) * 1.2 + peek, 0),
					grown * Vector3.new(wide, math.max(level * breath, 0.03), wide)
				)
			elseif current == 1 then
				hide(new.prop)
			end
			if #pours > 1 then
				local half = turn - (current - 1) -- quanto manca o avanza di questo mezzo giro
				if current > 1 and time >= pour.from - 0.02 then
					local left = 1 - level
					if left > 0.04 then
						put(
							old.prop,
							center * CFrame.Angles(0, 0, math.pi) * center:Inverse() * CFrame.new(0, floor, 0),
							cast.scale * (1 - 0.1 * (#pours - current + 1)) * Vector3.new(1, left, 1)
						)
					else
						hide(old.prop)
					end
				elseif current < #pours and time > pours[current + 1].from - FLIP then -- sta girando insieme al vetro
					put(
						new.prop,
						center * CFrame.Angles(0, 0, half * math.pi) * center:Inverse() * CFrame.new(0, floor, 0),
						grown
					)
				end
			end
		elseif #pours > 1 then
			hide(bodies[2].prop)
		end
		-- il vetro in frantumi, solo per quella eterna
		for index, bit in bits do
			local after = time - cast.length
			if after < 0 or after > 1.3 then
				hide(bit)
			else
				local start = shell(index, 0.75 * size, 1.4 * size)
				local out = 1 + 2.2 * (1 - math.exp(-3 * after))
				put(
					bit,
					CFrame.new(start.X * out, start.Y + 5 * after - 11 * after ^ 2, start.Z * out)
						* CFrame.Angles(after * 7 * hash(index), index, after * 9 * hash(index + 1)),
					(0.6 + 1.1 * hash(index + 2)) * math.clamp((1.3 - after) * 2, 0, 1)
				)
			end
		end
		-- la camera: tutta la clessidra, poi il collo, poi scende con la sabbia e risale con la creatura
		local whole = top * 1.42 + 3
		local spin = 0
		for index = 2, #pours do
			spin =
				math.max(spin, math.sin(span(time, pours[index].from - FLIP - 0.12, pours[index].from + 0.3) * math.pi))
		end
		local close = smooth(span(time, pour.from, pour.from + 0.35)) * (1 - spin)
		local mill = smooth(span(time, 0.35, 0.7)) * (1 - span(time, pours[1].from, pours[1].from + 0.3))
		local stare = if dark then smooth(span(time, dark, cast.length)) else span(time, EYES, cast.length)
		local distance = whole * (1 - 0.22 * mill - 0.38 * close) - stare * whole * 0.16
		stage.view = {
			angle = -0.35 + time * 0.16 + 0.25 * spin,
			distance = distance,
			height = neck + (0.6 * size) * mill + (foot * 0.75 - neck) * close + 1.5,
			look = neck * (1 - 0.06 * close) + 0.45 * size * mill + (foot * 0.85 + 0.6 - neck) * close * 0.9,
			fov = 42,
		}
	end
end

local function hourglass(stage: Kit.Stage, cast: Cast): Step
	return glasswork(stage, cast, { { from = 0.9, till = cast.length - 0.35, color = SAND } })
end

local function eternal(stage: Kit.Stage, cast: Cast): Step
	return glasswork(stage, cast, {
		{ from = 0.9, till = 1.75, color = SAND },
		{ from = 2.15, till = 2.85, color = hex("7DDCF5") },
		{ from = 3.25, till = 4.0, color = hex("FFC24A") },
	}, 4.15)
end

-- 3. Riavvolgimento: l'esplosione resta sospesa mentre le si gira attorno; poi tutto torna indietro, ma ne esce un'altra cosa.
local function rewind(stage: Kit.Stage, cast: Cast): Step
	local relic, body = cast.relic, cast.body
	local BLAST, STOP, BACK, WHOLE = 0.4, 0.72, 1.75, 2.62
	local bits = swarm(stage, many(64), "shard", shades(cast.color), "Gem")
	local middle = Vector3.new(0, cast.tall * 0.5, 0)
	local reach = cast.tall * 1.05 + 3
	cast.cue(BLAST, function()
		Sound.play("shatter", 1.1)
		boom(stage, cast.tall * 0.5, cast.color, 1.2)
		wave(stage, cast.tall * 0.5, true, WHITE, 26, 0.5)
	end)
	cast.cue(STOP, function()
		Lens.look("hush", cast.color, 0.12)
		Sound.play("bell", 0.6, 0.9)
		Effects.shake = 0
	end)
	for beat = 0, 3 do -- il ticchettio di un orologio fermo
		cast.cue(STOP + 0.15 + beat * 0.22, function()
			Sound.play("tick", 0.6, 0.6)
		end)
	end
	cast.cue(BACK, function()
		Lens.look("burst", cast.color, 0.3)
		Sound.play("riser", 2.6 / (WHOLE - BACK), 0.9)
		Sound.play("swing", 0.6)
	end)
	cast.cue(WHOLE, function()
		Sound.play("slam", 1.3)
		boom(stage, 0.3, cast.color, 1.1)
		Overlay.flash(cast.color, 0.2, 0.25)
	end)
	cast.cue(cast.length - 0.18, function()
		Sound.play("bell", 1.6, 0.6)
	end)
	coat(body, cast.color, "Gem")
	return function(time)
		if time < BLAST then
			local frame, scale = hello(cast, time)
			local swell = span(time, 0.1, BLAST) ^ 2
			put(relic.prop, frame * CFrame.new(math.sin(time * 70) * 0.15 * swell, 0, 0), scale * (1 + 0.22 * swell))
		else
			hide(relic.prop)
		end
		-- quanto è lontano ogni frammento: schizza, si ferma, torna con lo scatto di un nastro
		local out = 1 - (1 - span(time, BLAST, STOP)) ^ 4 + 0.04 * span(time, STOP, BACK)
		local home = span(time, BACK, WHOLE) ^ 2.4
		local orbit = 2.6 * smooth(span(time, STOP - 0.1, BACK + 0.2)) - 9 * home
		local round = CFrame.Angles(0, orbit, 0)
		for index, bit in bits do
			if time < BLAST or time > WHOLE then
				hide(bit)
			else
				local spot = shell(index, cast.wide * 0.5, cast.tall * 0.5)
				local away = (spot - middle).Unit * reach * (0.45 + 0.75 * hash(index + 7)) * out * (1 - home)
				local spin = math.min(time, STOP) * 7 - home * 11
				put(
					bit,
					round * CFrame.new(spot + away) * CFrame.Angles(spin * hash(index), index, spin * hash(index + 1)),
					(0.28 + 0.5 * hash(index + 2)) * (1 - 0.75 * home)
				)
			end
		end
		-- i pezzi della creatura sono già lì, sparsi fra le schegge: chi guarda bene la indovina
		if time < BLAST + 0.05 then
			hide(body.prop)
		elseif time < WHOLE then
			for index, part in body.prop.parts do
				local rest, count = body.prop.rests[index], #body.prop.parts
				local angle = index / count * TURN
				local lost = Vector3.new(
					math.cos(angle) * reach * 0.62,
					(index % 3 - 1) * cast.tall * 0.34,
					math.sin(angle) * reach * 0.62
				)
				local far = lost * out * (1 - home)
				local size = cast.scale * (0.42 + 0.58 * home)
				local tumble = CFrame.Angles(index * (1 - home), index * 2 * (1 - home) + time * 0.1, 0)
				part.Size = body.prop.sizes[index] * size
				part.CFrame = stage.origin
					* round
					* CFrame.new(rest.Position * cast.scale * (0.3 + 0.7 * home) + middle * (1 - home) + far)
					* tumble
					* rest.Rotation
			end
			body.prop.shown, body.prop.scale = true, nil
		elseif time < cast.length then
			if time > cast.length - 0.18 then
				wake(body)
			end
			local squash = 0.24 * math.exp(-7 * (time - WHOLE)) * math.cos((time - WHOLE) * 24)
			put(body.prop, round, cast.scale * Vector3.new(1 + squash, 1 - squash, 1 + squash))
		end
		local still = smooth(span(time, STOP - 0.15, STOP + 0.25)) * (1 - smooth(span(time, BACK, WHOLE)))
		stage.view = {
			angle = -0.55 * smooth(span(time, 0, STOP)) + 1.15 * smooth(span(time, STOP, BACK)) - 0.4 * home,
			distance = 12 + cast.tall * 1.25 + reach * 0.75 * still,
			height = 5.5 - 3 * still + 1 * home,
			look = cast.tall * 0.5,
			fov = 42,
		}
	end
end

-- 4. Una vita in tre secondi: cucciolo, corsa in tondo, e a ogni giro è più grande e di una materia più rara.
local function life(stage: Kit.Stage, cast: Cast): Step
	local relic, body = cast.relic, cast.body
	local POP, RUN, LEAP, LAND = 0.42, 1.05, 2.95, 3.32
	local LAPS = 3
	local coats = { SAND, hex("FFA62B"), hex("6FD8F2"), cast.color }
	local echoes: { Actor } = {}
	for index = 1, if DENSITY < 1 then 1 else 3 do
		echoes[index] = cast.twin()
		hide(echoes[index].prop)
	end
	local sparks = swarm(stage, many(60), "spark", shades(cast.color), "Neon")
	local reach = cast.wide * 0.75 + 3
	cast.cue(POP, function()
		Sound.play("copy", 1.6)
		boom(stage, 0.3, SAND, 0.4)
		Effects.stars((stage.origin * CFrame.new(0, 2, 0)).Position, SAND, 0.8)
	end)
	cast.cue(0.7, function()
		Sound.play("bell", 2.4, 0.4)
	end)
	cast.cue(RUN, function()
		Sound.play("swing", 1.5)
		Sound.play("riser", 2.6 / (LEAP - RUN), 0.8)
	end)
	cast.cue(LEAP, function()
		Sound.play("zoom", 1.4)
	end)
	cast.cue(LAND, function()
		Sound.play("slam")
		boom(stage, 0.3, cast.color, 1.6)
		wave(stage, 0.5, false, WHITE, 44, 0.8)
		Effects.puff(stage.origin.Position)
		Overlay.flash(cast.color, 0.25, 0.3)
	end)
	for lap = 1, LAPS do
		cast.cue(RUN + (LEAP - RUN) * (lap / LAPS) ^ (1 / 1.5) - 0.02, function()
			local color = coats[lap + 1]
			Sound.play("era", 0.6 + lap * 0.35, 1.1)
			boom(stage, 0.3, color, 0.4 + lap * 0.3)
			for index, spark in sparks do
				Builder.finish(spark.parts[1], "Neon", shades(color)[index % 3 + 1])
			end
		end)
	end
	-- dov'è chi corre al tempo `time`, quanto è grande e quanti giri ha fatto
	local function runner(time: number): (CFrame, number, number)
		local part = span(time, RUN, LEAP)
		local laps = LAPS * part ^ 1.5
		local done = math.min(laps // 1, LAPS)
		local grown = (done + smooth(math.clamp((laps % 1 - 0.75) * 4, 0, 1)) * (if done < LAPS then 1 else 0)) / LAPS
		local size = 0.3 + 0.62 * grown
		local radius = reach * smooth(span(time, RUN - 0.05, RUN + 0.25))
		local angle = -laps * TURN + math.pi / 2
		local step = math.abs(math.sin(time * (15 - 5 * grown))) * (1.1 - 0.3 * grown)
		local lean = CFrame.Angles(0, 0, 0.3 * part) -- si piega in curva
		return CFrame.new(math.cos(angle) * radius, step, math.sin(angle) * radius)
			* CFrame.Angles(0, -angle, 0)
			* CFrame.Angles(0, math.pi, 0)
			* lean
			* CFrame.Angles(0.12 * math.sin(time * 15), 0, 0),
			size,
			laps
	end
	return function(time)
		if time < POP + 0.02 then
			local frame, scale = hello(cast, time)
			local shrink = smooth(span(time, 0.2, POP))
			put(relic.prop, frame * CFrame.Angles(0, shrink * 9, 0), scale * (1 - shrink))
		else
			hide(relic.prop)
		end
		if time < POP then
			hide(body.prop)
		elseif time < RUN then -- il cucciolo si scuote, guarda di qua e di là, saltella sul posto
			coat(body, coats[1], "Paint")
			wake(body)
			local age = time - POP
			local hop = math.abs(math.sin(age * 10)) * 0.9 * span(time, 0.8, 0.9)
			put(
				body.prop,
				CFrame.new(0, hop, 0) * CFrame.Angles(0, math.sin(age * 9) * 0.7, math.sin(age * 20) * 0.08),
				cast.scale * 0.3 * (0.4 + 0.6 * elastic(age / 0.6))
			)
		elseif time < LEAP then
			local frame, size, laps = runner(time)
			coat(body, coats[math.min(laps // 1, LAPS) + 1], if laps >= 1 then "Metal" else "Paint")
			wake(body)
			put(body.prop, frame, cast.scale * size)
		elseif time < cast.length then
			local leap = span(time, LEAP, LAND)
			coat(body, cast.color, "Metal")
			wake(body)
			local start = runner(LEAP)
			local after = math.max(time - LAND, 0)
			local squash = if after > 0
				then 0.3 * math.exp(-8 * after) * math.cos(after * 26)
				else -0.12 * math.sin(leap * math.pi)
			put(
				body.prop,
				CFrame.new(
					start.Position * (1 - smooth(leap)) + Vector3.new(0, math.sin(leap * math.pi) * (cast.tall + 2), 0)
				) * CFrame.Angles(0, (1 - leap) * TURN * 1.5, 0),
				cast.scale * (0.92 + 0.08 * leap) * Vector3.new(1 + squash, 1 - squash, 1 + squash)
			)
		end
		for index, echo in echoes do -- com'era un attimo fa
			local past = time - index * 0.085
			if past > RUN + 0.1 and past < LEAP and time < LEAP + 0.05 then
				local frame, size, laps = runner(past)
				coat(echo, coats[math.min(laps // 1, LAPS) + 1], "Paint", 0.35 + index * 0.17)
				put(echo.prop, frame, cast.scale * size * 0.97)
			else
				hide(echo.prop)
			end
		end
		for index, spark in sparks do -- la scia diventa un anello di luce che si alza e si stringe quando atterra
			local past = time - 0.1 - index / #sparks * 0.75
			local shown = span(time, RUN + 0.1, RUN + 0.4) * (1 - span(time, LAND, LAND + 0.25))
			if past < RUN or shown == 0 then
				hide(spark)
			else
				local frame = runner(math.min(past, LEAP))
				local high = hash(index) * 1.6 * (0.4 + span(time, RUN, LEAP) * 1.4)
				local rise = span(time, LEAP, LAND)
				local spot = CFrame.Angles(0, -rise * 5, 0)
					* Vector3.new(
						frame.X * (1 - 0.8 * rise),
						high + rise * cast.tall * hash(index + 3),
						frame.Z * (1 - 0.8 * rise)
					)
				put(spark, CFrame.new(spot), (0.1 + 0.16 * hash(index + 5)) * shown * (1 - index / #sparks * 0.6))
			end
		end
		local baby = smooth(span(time, POP - 0.1, POP + 0.25)) * (1 - smooth(span(time, RUN - 0.1, RUN + 0.35)))
		local fast = span(time, RUN, LEAP)
		stage.view = {
			angle = 0.3 * math.sin(time * 1.3) - 0.25 * fast,
			distance = (10 + cast.tall + reach * 0.75) * (1 - baby) + (5.5 + cast.tall * 0.55) * baby,
			height = 6 - 4 * baby + 2.5 * fast * (1 - span(time, LEAP, cast.length)),
			look = cast.tall * (0.5 - 0.26 * baby),
			fov = 42,
		}
	end
end

-- 5. L'incontro: il reperto si divide, metà cade nel passato e metà nel futuro; ne tornano due creature, che sono la stessa.
local function meeting(stage: Kit.Stage, cast: Cast): Step
	local relic, old = cast.relic, cast.body
	local new = cast.twin()
	local PAST, AHEAD = hex("C99A5B"), hex("49C7E8")
	local SPLIT, WALK, STARE, DRAW, DASH, HIT, FALL, LAND = 0.45, 0.95, 1.7, 2.3, 2.62, 2.95, 3.72, 3.92
	local side = cast.wide * 0.5 + 6.5
	local wide = cast.tall * 1.45
	local doors: { { disc: Prop, rim: Prop, at: CFrame } } = {}
	for index, color in { PAST, AHEAD } do
		local toward = if index == 1 then 1 else -1
		doors[index] = {
			rim = lump(stage, Enum.PartType.Cylinder, Vector3.new(0.35, 1.12, 1.12), color, "Neon"),
			disc = lump(stage, Enum.PartType.Cylinder, Vector3.new(0.6, 1, 1), color:Lerp(BLACK, 0.72), "Paint"),
			at = CFrame.new(-toward * side, cast.tall * 0.56, -0.6) * CFrame.Angles(0, -toward * 0.75, 0),
		}
	end
	local sparks = swarm(stage, many(50), "shard", { PAST, AHEAD, cast.color }, "Neon")
	cast.cue(0.1, function()
		Sound.play("riser", 5, 0.5)
	end)
	cast.cue(SPLIT, function()
		Sound.play("crack", 0.8)
		Sound.play("zoom", 1.3)
		boom(stage, cast.tall * 0.5, WHITE, 0.6)
	end)
	for step = 0, 3 do
		cast.cue(WALK + 0.1 + step * 0.17, function()
			Sound.play("tick", if step % 2 == 0 then 0.7 else 1.5, 0.8)
		end)
	end
	cast.cue(STARE + 0.22, function() -- si riconoscono: lo stesso salto, nello stesso istante
		Sound.play("bell", 1.2, 0.6)
		Sound.play("bell", 1.8, 0.5)
	end)
	cast.cue(DASH, function()
		Sound.play("swing", 1.2)
		Overlay.lines(0.8)
	end)
	cast.cue(HIT, function()
		Overlay.lines(0)
		Lens.look("hush", cast.color, 0.05)
		Sound.play("boom", 0.9)
		boom(stage, cast.tall * 0.9, WHITE, 1.8)
		wave(stage, cast.tall * 0.9, true, PAST, 40, 0.8)
		wave(stage, cast.tall * 0.9, false, AHEAD, 46, 0.9)
	end)
	cast.cue(HIT + 0.2, function()
		Lens.look("burst", cast.color, 0.3)
		Sound.play("riser", 2.6 / (FALL - HIT - 0.2), 0.8)
	end)
	cast.cue(LAND, function()
		Sound.play("slam", 0.9)
		boom(stage, 0.3, cast.color, 1.8)
		Effects.puff(stage.origin.Position)
	end)
	cast.cue(LAND + 0.1, function()
		Sound.play("bell", 1.5, 0.7)
	end)
	coat(old, PAST, "Paint")
	coat(new, AHEAD, "Neon", 0.25)
	hide(new.prop)
	return function(time)
		if time < WALK then
			local frame, scale = hello(cast, time)
			local shiver = math.sin(time * 65) * 0.35 * span(time, 0.1, SPLIT)
			local away = smooth(span(time, SPLIT, WALK - 0.08))
			for index, part in relic.prop.parts do -- un pezzo di qua, uno di là, come a carte
				local toward = if index % 2 == 0 then -1 else 1
				local door = doors[if toward == 1 then 1 else 2].at
				local rest = relic.prop.rests[index]
				local from = frame
					* CFrame.new(
						rest.Position * scale
							+ Vector3.new(shiver * toward + -toward * 0.5 * span(time, SPLIT - 0.1, SPLIT), 0, 0)
					)
				part.Size = relic.prop.sizes[index] * scale * math.max(1 - away * 0.92, 0.02)
				part.CFrame = stage.origin
					* from:Lerp(door * CFrame.Angles(0, away * 8, away * 5), away)
					* rest.Rotation
			end
			relic.prop.shown, relic.prop.scale = true, nil
		else
			hide(relic.prop)
		end
		local open = back(span(time, SPLIT - 0.12, SPLIT + 0.2)) * (1 - smooth(span(time, HIT, HIT + 0.3)))
		for index, door in doors do
			local breath = open * (1 + 0.03 * math.sin(time * 9 + index))
			put(door.rim, door.at, Vector3.new(1, wide * breath, wide * breath))
			put(door.disc, door.at, Vector3.new(1, wide * breath, wide * breath))
		end
		if time < WALK then
			hide(old.prop)
			hide(new.prop)
		elseif time < HIT then -- specchiate, sempre in sincronia
			local out = span(time, WALK, STARE)
			local gap = side * (1 - 0.42 * out)
				+ 1.4 * smooth(span(time, DRAW, DASH))
				- (side * 0.58 + 1.4) * span(time, DASH, HIT) ^ 1.4
			local bob = math.abs(math.sin(out * math.pi * 4)) * 0.8
			local start = math.sin(span(time, STARE + 0.2, STARE + 0.5) * math.pi) * 2 -- il sussulto
			local arc = math.sin(span(time, DASH, HIT) * math.pi / 2) * cast.tall * 0.42
			local crouch = 0.2 * math.sin(span(time, DRAW, DASH) * math.pi)
			local look = 0.75
				* smooth(span(time, STARE - 0.05, STARE + 0.15))
				* (1 - smooth(span(time, STARE + 0.18, STARE + 0.24)))
			local size = cast.scale * 0.82 * (0.35 + 0.65 * smooth(math.min(out * 1.8, 1)))
			for index, actor in { old, new } do
				local toward = if index == 1 then 1 else -1
				put(
					actor.prop,
					CFrame.new(-toward * gap, bob + start + arc, 0)
						* CFrame.Angles(0, toward * (math.pi / 2 - look), 0)
						* CFrame.Angles(
							0.35 * span(time, DASH, HIT),
							0,
							toward * 0.14 * math.sin(span(time, STARE + 0.5, DRAW) * TURN)
						),
					size * Vector3.new(1 + crouch, 1 - crouch, 1 + crouch)
				)
			end
			if time > WALK + 0.2 then
				wake(old)
				wake(new)
			end
		elseif time < cast.length then -- una sola, che non sa ancora in che tempo si trova
			hide(new.prop)
			local spin = smooth(span(time, HIT + 0.2, FALL))
			if time < FALL then
				local flick = spin * 3 // 1 -- un tempo per ogni giro
				coat(
					old,
					if flick == 0 then PAST elseif flick == 1 then AHEAD else cast.color,
					if flick == 0 then "Paint" else "Metal"
				)
			elseif time < LAND + 0.1 then
				coat(old, cast.color, "Metal")
			else
				wake(old)
			end
			local high = cast.tall * 0.42 * (1 - span(time, FALL, LAND) ^ 2) + math.sin(spin * math.pi) * 1.2
			local after = math.max(time - LAND, 0)
			local squash = if after > 0 then 0.32 * math.exp(-8 * after) * math.cos(after * 26) else 0
			put(
				old.prop,
				CFrame.new(0, high, 0) * CFrame.Angles(0, spin * TURN * 3, 0),
				cast.scale * (0.86 + 0.14 * spin) * Vector3.new(1 + squash, 1 - squash, 1 + squash)
			)
		end
		for index, spark in sparks do -- le scintille dell'urto si fermano con il tempo, poi ricadono dentro di lei
			local out = 1 - math.exp(-9 * math.max(time - HIT, 0))
			local home = span(time, HIT + 0.25, FALL) ^ 2
			if time < HIT or home >= 1 then
				hide(spark)
			else
				local way = shell(index, 1, 1) - Vector3.new(0, 1, 0)
				local far = way * (5 + 9 * hash(index + 3)) * out * (1 - home)
				put(
					spark,
					CFrame.new(0, cast.tall * 0.9, 0)
						* CFrame.Angles(0, home * 5, 0)
						* CFrame.new(far)
						* CFrame.Angles(index, home * 9, index),
					(0.25 + 0.4 * hash(index + 5)) * (1 - 0.6 * home)
				)
			end
		end
		local duel = smooth(span(time, SPLIT - 0.1, WALK)) * (1 - smooth(span(time, DASH, HIT + 0.1)))
		local stop = span(time, HIT, HIT + 0.2) * (1 - smooth(span(time, FALL, LAND)))
		stage.view = {
			angle = 0.24 * math.sin(time * 0.9) * duel + 0.5 * stop,
			distance = 13 + cast.tall * 1.2 + side * 1.05 * duel + 2 * stop,
			height = 5.5 - 2.2 * duel - 2 * stop,
			look = cast.tall * (0.46 + 0.42 * stop),
			fov = 42,
		}
	end
end

-- Il falso finale: nasce dalla polvere una creatura qualunque, piccola, col suo cartellino. Sembra finita. A metà di un salto il tempo
-- si ferma e resta tutto appeso nel buio; poi il nastro torna indietro fino al reperto intero, e comincia la nascita vera.
function Births.twist(stage: Kit.Stage, cast: Cast, birth: Birth): Step
	local T = Config.show.twist
	local decoy = table.clone(cast)
	local small = if cast.giant then 1 else 0.6
	decoy.length, decoy.scale, decoy.body = T.born, cast.scale * small, cast.plain
	decoy.tall, decoy.wide = cast.tall * small, cast.wide * small
	local first = dust(stage, decoy)
	local after: Step?
	cast.cue(T.born, function()
		Sound.play("copy")
		Effects.stars((stage.origin * CFrame.new(0, decoy.tall, 0)).Position, SAND, 0.8)
		cast.say("card")
	end)
	cast.cue(T.stop, function()
		Lens.look("hush", hex("8FA3C7"), 0.1)
		Sound.hush(T.length - T.stop)
		Sound.play("tick", 0.5, 1.4)
		cast.say("stop")
	end)
	for beat = 1, 3 do -- solo un cuore, nel silenzio
		cast.cue(T.stop + beat * 0.38, function()
			Sound.play("heart", 0.75 + beat * 0.1, 1.2)
			Sound.buzz("tap")
		end)
	end
	cast.cue(T.back, function()
		Lens.look("burst", cast.color, 0.25)
		Sound.play("riser", 2.6 / (T.length - T.back), 1)
		Sound.play("swing", 0.5)
		cast.say("back")
	end)
	local function dance(time: number) -- la creatura qualunque saltella contenta: si ferma nel punto più alto
		local hop = math.abs(math.sin((time - T.stop) / 0.5 * math.pi + math.pi / 2)) * math.min((time - T.born) * 3, 1)
		put(
			cast.body.prop,
			CFrame.new(0, hop * decoy.tall * 0.4, 0)
				* CFrame.Angles(0, math.sin(time * 2.4) * 0.5, math.sin(time * 5) * 0.12),
			decoy.scale
		)
	end
	return function(time)
		local rewinding = span(time, T.back, T.length)
		if time >= T.length then
			local step = after
			if not step then
				Births.restore(cast.relic)
				cast.body.wearing = "plain" -- i pezzi sono gli stessi: ritrova i suoi colori alla prima mano
				local real = table.clone(cast)
				real.length = cast.length - T.length
				real.cue = function(at: number, run: () -> ())
					cast.cue(at + T.length, run)
				end
				step = birth(stage, real)
				after = step
			end
			(step :: Step)(time - T.length)
			return
		end
		-- avanti, fermo, e indietro sempre più in fretta
		local tape = if rewinding > 0 then T.stop + (0.3 - T.stop) * rewinding ^ 1.6 else math.min(time, T.stop)
		first(tape)
		if tape >= T.born then
			Births.restore(cast.plain)
			dance(tape)
		end
		local near = smooth(span(time, T.stop, T.back)) * (1 - smooth(rewinding))
		local far = 11 + decoy.tall * (1.5 - 0.35 * near)
		local card = smooth(span(time, T.born - 0.25, T.born + 0.35)) * (1 - smooth(rewinding)) -- sopra c'è il suo nome
		stage.view = {
			angle = 0.35 - 0.7 * smooth(span(time, 0, T.stop)) - 0.5 * rewinding,
			distance = far,
			height = 5 - 1.6 * near,
			look = decoy.tall * (0.5 + 0.25 * near) + far * 0.13 * card,
			fov = 42,
		}
	end
end

Births.scenes = { dust, hourglass, rewind, life, meeting, eternal } :: { Birth }

return Births
