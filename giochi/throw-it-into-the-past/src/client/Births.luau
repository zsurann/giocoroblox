--!strict
-- Le catture: come la creatura esce dalla rete. Fino allo scoppio sono tutte uguali (Reveals); poi una per rarità, sempre più grande.
--   1 polvere: la rete cade in sabbia, il mucchio respira, e la creatura ne salta fuori
--   2 clessidra: la luce della rete finisce nell'ampolla alta e la sabbia che scende modella la creatura
--   3 riavvolgimento: la rete scoppia, si ferma a mezz'aria, si richiude su di lei e si strappa per davvero
--   4 una vita in tre secondi: salta fuori un cucciolo, corre in tondo fra i suoi echi e a ogni giro cresce
--   5 l'incontro: la rete si divide fra due portali; ne tornano quella del passato e quella del futuro, e si fondono a mezz'aria
--   6 clessidra eterna: si capovolge due volte, poi buio, due occhi aperti, e il vetro esplode
-- Ogni funzione prepara la scena e restituisce il passo da eseguire a ogni fotogramma, con i secondi dallo scoppio.
-- A `length` secondi la creatura è nata: da lì il suo corpo lo muove Cinematic; il passo continua solo per far uscire gli attrezzi.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Kit = require(script.Parent.StageKit)
local Lens = require(script.Parent.Lens)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Overlay = require(script.Parent.Overlay)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local Web = require(script.Parent.Web)

type Prop = Kit.Prop
type Step = Kit.Step

local WHITE, TURN, DENSITY = Kit.WHITE, Kit.TURN, Kit.DENSITY
local hex, many, hash, span, smooth = Kit.hex, Kit.many, Kit.hash, Kit.span, Kit.smooth
local back, shades = Kit.back, Kit.shades
local prop, lump, put, hide = Kit.prop, Kit.lump, Kit.put, Kit.hide
local swarm, shell, wave = Kit.swarm, Kit.shell, Kit.wave
local BLACK = Color3.new()
local FACE = "20183C" -- in tutti gli animali occhi e bocca hanno questo colore
local SAND = hex("E8B96A")

-- Un personaggio della scena: un modello a cui si cambia materia a piacere e che poi ritrova la sua.
type Coat = {
	color: Color3,
	material: Enum.Material,
	reflectance: number,
	transparency: number,
	texture: string?, -- solo i pet di Blender
	surface: Instance?,
}
export type Actor = { prop: Prop, own: { Coat }, eyes: { boolean }, wearing: string }

local Births = {}

-- La rete gonfia sul palco: stesso posto e stessa grandezza per tutte, o si capirebbe chi c'è dentro.
local RADIUS = 3.6
local CENTER = CFrame.new(0, RADIUS + 0.7, 0)
local ROPE = CFrame.new(0, 40, 0) -- la corda sale fuori campo
local TEAR = 0.6 -- secondi dello scoppio
Births.RADIUS, Births.CENTER = RADIUS, CENTER
type Sack = { stage: Kit.Stage, net: Web.Net, at: number, gone: boolean }
local held: Sack?

-- La rete di questo palco: quella tornata dal viaggio, o una nuova. Appartiene al palco: comunque finisca, sparisce con lui.
function Births.take(stage: Kit.Stage, net: Web.Net?): Sack
	local sack = held
	if sack and sack.stage == stage then
		return sack
	end
	local web = net or Web.new(stage.root, 1)
	web.model.Parent = stage.root
	web:rope((stage.origin * ROPE).Position)
	local new: Sack = { stage = stage, net = web, at = 0, gone = false }
	held = new
	return new
end

-- La rete che si dibatte.
function Births.struggle(stage: Kit.Stage, strength: number, time: number)
	local sack = Births.take(stage)
	local sway = if Ui.calm() then 0 else math.sin(time * 2.1) * 0.05
	sack.net:sack(stage.origin * CENTER * CFrame.Angles(0, 0, sway), RADIUS, strength, time)
	sack.net:step(math.max(time - sack.at, 0))
	sack.at = time
end

-- La rete che scoppia: `share` può anche tornare indietro, finché non è `final`.
function Births.tear(stage: Kit.Stage, share: number, final: boolean)
	local sack = Births.take(stage)
	if sack.gone then
		return
	end
	sack.net:burst(share)
	sack.net:step(0)
	if final and share >= 1 then
		sack.gone = true
		sack.net:destroy()
	end
end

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
			texture = if part:IsA("MeshPart") then part.TextureID else nil,
			surface = part:FindFirstChildOfClass("SurfaceAppearance"),
		}
		-- nei pet di Blender gli occhi stanno nella texture della testa
		local pet = model:GetAttribute("Pet") :: string?
		eyes[index] = string.find(data[1], FACE, 1, true) ~= nil or pet ~= nil and Pets[pet].names[index] == "testa"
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
		if actor.own[index].texture and part:IsA("MeshPart") then -- la texture dei pet coprirebbe la materia
			part.TextureID = ""
		end
		if actor.own[index].surface then
			(actor.own[index].surface :: Instance).Parent = nil
		end
	end
end

-- Un pezzo ritrova il suo aspetto.
function Births.bare(actor: Actor, index: number)
	local part, own = actor.prop.parts[index], actor.own[index]
	part.Color, part.Material = own.color, own.material
	part.Reflectance, part.Transparency = own.reflectance, own.transparency
	if own.texture and part:IsA("MeshPart") then
		part.TextureID = own.texture :: string
	end
	local surface = own.surface
	if surface then
		surface.Parent = part
	end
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
	relic: Actor, -- il tesoro: resta nascosto finché non glielo mette addosso Cinematic
	body: Actor, -- la creatura, senza ciò che porta
	plain: Actor, -- lei stessa coi colori di una qualunque, per il falso finale
	twin: () -> Actor, -- un'altra uguale
	scale: number,
	tall: number, -- la creatura a grandezza `scale`
	wide: number,
	net: Web.Net?, -- la rete tornata dal viaggio
	others: { Model }?, -- le altre creature dello stesso lancio, a grandezza 1
	length: number, -- quando nasce
	color: Color3, -- della rarità
	cue: (number, () -> ()) -> (),
	say: (Phase) -> (), -- il falso finale parla sullo schermo
}
export type Phase = "card" | "stop" | "back"
export type Birth = (Kit.Stage, Cast) -> Step

-- La creatura che prende forma sta nel colore opposto a quello della scena, così si stacca.
local function opposite(color: Color3): Color3
	local hue, saturation = color:ToHSV()
	return Color3.fromHSV((hue + 0.5) % 1, math.max(saturation, 0.65), 1)
end

local function boom(stage: Kit.Stage, y: number, color: Color3, size: number)
	wave(stage, y, false, color, 14 + size * 8, 0.45)
	Effects.shake = math.max(Effects.shake, size * 0.7)
	Sound.buzz(if size > 1 then "boom" else "hit")
end

-- 1. Polvere: la rete cade in sabbia, il mucchio respira, la creatura ne salta fuori impastandosi.
local function dust(stage: Kit.Stage, cast: Cast): Step
	local body, calm = cast.body, Ui.calm()
	local heap = lump(stage, Enum.PartType.Ball, Vector3.one, SAND:Lerp(BLACK, 0.1), "Paint")
	local grains = swarm(stage, many(40), "chunk", shades(SAND), "Paint")
	local FALL, RISE, EYES = 0.35, cast.length * 0.5, cast.length - 0.2
	cast.cue(0.1, function()
		Sound.play("rubble", 1.3, 0.8)
		Effects.puff(stage.origin.Position)
	end)
	cast.cue(FALL + 0.1, function()
		Sound.play("heart", 1.2, 0.8)
	end)
	cast.cue(RISE, function()
		Sound.play("heart", 1.4)
		Sound.play("riser", 2.6 / (cast.length - RISE), 0.5)
		boom(stage, 0.3, SAND, 0.6)
	end)
	cast.cue(EYES, function() -- atterra
		Sound.play("slam", 1.4, 0.7)
		Sound.play("bell", 1.7, 0.5)
		Effects.puff(stage.origin.Position)
	end)
	return function(time)
		local up = span(time, RISE, EYES)
		local pile = smooth(span(time, 0.05, FALL)) * (1 - smooth(up))
		if pile > 0.02 then
			local breath = 1 + 0.22 * math.abs(math.sin((time - FALL) * 11)) * span(time, FALL, FALL + 0.1)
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
				CFrame.new(0, math.sin(up * math.pi) * cast.tall * 0.55, 0)
					* CFrame.Angles(0, if calm then 0 else (1 - up) * 1.6, wobble),
				cast.scale * Vector3.new(1.35 - 0.35 * grow, math.max(grow, 0.04), 1.35 - 0.35 * grow)
			)
		elseif time < cast.length then
			hide(body.prop)
		end
		for index, grain in grains do -- la rete che cade in polvere, poi granelli che salgono attorno a lei
			if up == 0 then
				local drop = span(time, 0, FALL + 0.1 * hash(index))
				local spot = shell(index, RADIUS, RADIUS) + Vector3.new(0, 0.7, 0)
				put(
					grain,
					CFrame.new(spot:Lerp(Vector3.new(spot.X * 0.4, 0.2, spot.Z * 0.4), drop * drop)),
					if drop < 1 then 0.2 + 0.25 * hash(index + 3) else 0
				)
				continue
			end
			local at = (hash(index) + up * 1.6) % 1
			local shown = math.sin(math.clamp(up, 0, 1) * math.pi)
			local angle = index * 2.4 + (if calm then 0 else up * 9)
			local radius = cast.wide * (0.75 - 0.3 * at) + 0.4
			put(
				grain,
				CFrame.new(math.cos(angle) * radius, at * cast.tall * up, math.sin(angle) * radius)
					* CFrame.Angles(angle, index, 0),
				(0.12 + 0.2 * hash(index + 3)) * shown
			)
		end
		local near = smooth(span(time, 0, RISE))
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
	local bodies = { cast.body, if #pours > 1 then cast.twin() else cast.body }
	local size = math.max(cast.tall / 0.95, cast.wide / 1.2) -- il modello è alto 3, un'ampolla 1,2
	local floor, neck, top = 0.27 * size, 1.5 * size, 3 * size
	local center = CFrame.new(0, neck, 0)
	local glass = prop(stage, "hourglass", cast.color)
	-- la sagoma si legge intera anche attraverso il vetro e al buio: contorno del colore della rarità
	local rim = Instance.new("Highlight")
	rim.FillColor, rim.OutlineColor = cast.color, cast.color
	rim.FillTransparency, rim.Enabled = 0.8, false
	rim.Parent = stage.root
	for index, part in glass.parts do
		if index == 2 or index == 3 or index == 5 then -- la sua sabbia: qui è quella della rete
			part.Transparency = 1
		elseif index == 1 then
			part.Transparency = 0.85
		else -- la gabbia resta di vetro colorato: mai un muro davanti alla creatura
			part.Transparency = 0.55
			if index == 7 then
				part.Color = cast.color:Lerp(BLACK, 0.25)
				part.Material = Enum.Material.SmoothPlastic
			end
		end
	end
	local stream = lump(stage, Enum.PartType.Cylinder, Vector3.one, SAND, "Paint")
	local grains = swarm(stage, many(44), "chunk", shades(SAND), "Paint")
	local bits = if dark then swarm(stage, many(46), "shard", { hex("D8F2FF"), cast.color }, "Glass") else {}
	local FLIP, FILL = 0.34, 0.3
	local EYES = if dark then dark + 0.25 else cast.length - 0.3
	cast.cue(0.08, function()
		Sound.play("swing", 0.8)
	end)
	cast.cue(0.42, function()
		Sound.play("slam", 1.2)
		boom(stage, 0.3, cast.color, 0.8)
	end)
	cast.cue(FILL + 0.2, function()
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
			stage.paint(cast.color:Lerp(BLACK, 0.7), cast.color:Lerp(BLACK, 0.35)) -- controluce, non buio
			rim.FillColor, rim.FillTransparency = BLACK, 0.15
			Lens.look("hush", cast.color, 0.15)
			Sound.play("heart", 0.8)
			coat(cast.body, hex("07050E"), "Paint")
			for index, part in glass.parts do
				if index ~= 1 and part.Transparency < 1 then
					part.Color = part.Color:Lerp(BLACK, 0.6)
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
		-- i granelli girano nell'imbuto e uno alla volta scendono
		local falling = time > pour.from - 0.05 and time < pour.till
		local foot = floor + cast.tall * level
		for index, grain in grains do
			local leave = pour.from + (pour.till - pour.from) * (index / #grains) * 0.92
			local shown = if current == 1
				then span(time, FILL, FILL + 0.3)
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
			rim.Adornee, rim.Enabled = new.prop.parts[1].Parent :: Instance, time >= pour.from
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
		else
			rim.Enabled = false
			if #pours > 1 then
				hide(bodies[2].prop)
			end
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
		-- la camera: la clessidra e chi ci cresce dentro, sempre interi; si avvicina appena, senza tagliare
		local spin = 0
		for index = 2, #pours do
			spin =
				math.max(spin, math.sin(span(time, pours[index].from - FLIP - 0.12, pours[index].from + 0.3) * math.pi))
		end
		local close = smooth(span(time, pour.from, pour.from + 0.35)) * (1 - spin)
		local stare = if dark then smooth(span(time, dark, cast.length)) else span(time, EYES, cast.length)
		stage.view = {
			angle = -0.35 + time * 0.16 + 0.25 * spin,
			distance = (top * 1.42 + 3) * (1.12 - 0.06 * close - 0.04 * stare),
			height = neck + 1.5,
			look = neck,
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

-- 3. Riavvolgimento: lo scoppio resta sospeso mentre gli si gira attorno; poi tutto torna indietro, e la rete si richiude su di lei.
-- È solo un istante: si strappa per davvero e la creatura salta fuori.
local STOP, BACK, WHOLE = 0.32, 1.35, 2.2
-- Quanto è lontano ogni frammento: schizza, si ferma, torna con lo scatto di un nastro.
local function flight(time: number): (number, number)
	return 1 - (1 - span(time, 0, STOP)) ^ 4 + 0.04 * span(time, STOP, BACK), span(time, BACK, WHOLE) ^ 2.4
end
-- Quanto è scoppiata la rete, avanti e indietro.
local function rewound(time: number): number
	local out, home = flight(time)
	return if time < WHOLE then 0.42 * out * (1 - home) else span(time, WHOLE, WHOLE + TEAR)
end
local function rewind(stage: Kit.Stage, cast: Cast): Step
	local body = cast.body
	local LAND = cast.length - 0.3
	local bits = swarm(stage, many(64), "shard", shades(cast.color), "Gem")
	local middle = Vector3.new(0, cast.tall * 0.5, 0)
	local reach = cast.tall * 1.05 + 3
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
		Sound.play("shatter", 1.2)
		Overlay.flash(cast.color, 0.2, 0.25)
	end)
	cast.cue(LAND, function()
		Sound.play("slam", 1.1)
		boom(stage, 0.3, cast.color, 0.8)
		Effects.puff(stage.origin.Position)
	end)
	cast.cue(cast.length - 0.18, function()
		Sound.play("bell", 1.6, 0.6)
	end)
	coat(body, opposite(cast.color), "Gem")
	return function(time)
		local out, home = flight(time)
		local orbit = 2.6 * smooth(span(time, STOP - 0.1, BACK + 0.2)) - 9 * home
		local round = CFrame.Angles(0, orbit, 0)
		for index, bit in bits do
			if time > WHOLE then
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
		if time < WHOLE then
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
			local leap = span(time, WHOLE, LAND)
			local after = math.max(time - LAND, 0)
			local squash = if after > 0
				then 0.24 * math.exp(-7 * after) * math.cos(after * 24)
				else -0.12 * math.sin(leap * math.pi)
			put(
				body.prop,
				CFrame.new(0, math.sin(leap * math.pi) * cast.tall * 0.6, 0) * round,
				cast.scale * Vector3.new(1 + squash, 1 - squash, 1 + squash)
			)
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
	local body = cast.body
	local POP, RUN, LEAP, LAND = 0.42, 1.05, 2.95, 3.32
	local LAPS = 3
	local coats = { SAND, hex("FFA62B"), hex("6FD8F2"), opposite(cast.color) }
	local echoes: { Actor } = {}
	for index = 1, if DENSITY < 1 then 1 else 3 do
		echoes[index] = cast.twin()
		hide(echoes[index].prop)
	end
	local sparks = swarm(stage, many(60), "spark", shades(cast.color), "Neon")
	local reach = cast.wide * 0.75 + 3
	cast.cue(POP, function()
		Sound.play("copy", 1.6) -- il cucciolo tocca terra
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
			local color = if lap < LAPS then coats[lap + 1] else cast.color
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
		if time < POP then -- salta fuori dalla rete
			local fall = span(time, 0, POP)
			coat(body, coats[1], "Paint")
			wake(body)
			put(
				body.prop,
				CFrame.new(0, CENTER.Y * (1 - fall * fall) + math.sin(fall * math.pi) * 1.5, 0),
				cast.scale * 0.3
			)
		elseif time < RUN then -- il cucciolo si scuote, guarda di qua e di là, saltella sul posto
			coat(body, coats[1], "Paint")
			wake(body)
			local age = time - POP
			local squash = 0.35 * math.exp(-8 * age) * math.cos(age * 26)
			local hop = math.abs(math.sin(age * 10)) * 0.9 * span(time, 0.8, 0.9)
			put(
				body.prop,
				CFrame.new(0, hop, 0) * CFrame.Angles(0, math.sin(age * 9) * 0.7, math.sin(age * 20) * 0.08),
				cast.scale * 0.3 * Vector3.new(1 + squash, 1 - squash, 1 + squash)
			)
		elseif time < LEAP then
			local frame, size, laps = runner(time)
			coat(body, coats[math.min(laps // 1, LAPS) + 1], if laps >= 1 then "Metal" else "Paint")
			wake(body)
			put(body.prop, frame, cast.scale * size)
		elseif time < cast.length then
			local leap = span(time, LEAP, LAND)
			coat(body, coats[LAPS + 1], "Metal")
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

-- 5. L'incontro: la luce della rete si divide, metà cade nel passato e metà nel futuro; ne tornano due creature, che sono la stessa.
local function meeting(stage: Kit.Stage, cast: Cast): Step
	local old, final = cast.body, opposite(cast.color)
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
					if flick == 0 then PAST elseif flick == 1 then AHEAD else final,
					if flick == 0 then "Paint" else "Metal"
				)
			elseif time < LAND + 0.1 then
				coat(old, final, "Metal")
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
			if time < WALK then -- la rete in due: metà di qua, metà di là
				local away = smooth(span(time, 0.1, WALK - 0.08))
				local spot = shell(index, RADIUS, RADIUS) + Vector3.new(0, 0.7, 0)
				put(
					spark,
					CFrame.new(spot):Lerp(doors[index % 2 + 1].at, away) * CFrame.Angles(index, away * 9, index),
					(0.3 + 0.4 * hash(index + 5)) * (1 - away)
				)
			elseif time < HIT or home >= 1 then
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

-- Il colpo dello scoppio: esplode il colore della rarità, più pieno quanto più è rara.
local function pop(stage: Kit.Stage, cast: Cast)
	cast.cue(0, function()
		Sound.moment("burst", "shatter", 1.1)
		wave(stage, CENTER.Y, true, cast.color, 26, 0.5)
	end)
	cast.cue(0.05, function() -- un attimo dopo quello di Cinematic; resta profondo, o coprirebbe creatura e numero
		local rich = 0.05 * cast.length
		stage.paint(cast.color:Lerp(BLACK, 0.75 - rich), cast.color:Lerp(BLACK, 0.55 - rich))
	end)
end

-- Le altre creature dello stesso lancio: saltano fuori tutte insieme, si mettono ai lati e lasciano il palco alla più rara.
local function crowd(stage: Kit.Stage, cast: Cast): Step
	local others = cast.others or {}
	for _, model in others do
		model:ScaleTo(0.6)
	end
	return function(time)
		for index, model in others do
			local start = 0.04 * index
			if time < start or time >= cast.length then
				model.Parent = nil
				continue
			end
			local side, row = if index % 2 == 0 then -1 else 1, (index + 1) // 2
			local home = Vector3.new(side * (cast.wide * 0.5 + 2 + 3 * row), 0, -3 - 2 * row)
			local leap = span(time, start, start + 0.6)
			local arc = math.sin(leap * math.pi) * 5
			local hop = if leap < 1 then 0 else math.abs(math.sin((time - start) * 7)) * 0.7
			local leave = 40 * span(time, cast.length - 0.35, cast.length) ^ 2
			model.Parent = stage.root
			model:PivotTo(
				stage.origin
					* CFrame.new(CENTER.Position:Lerp(home, leap) + Vector3.new(0, arc + hop + leave, 0))
					* CFrame.Angles(0, -side * 0.35, 0)
			)
		end
	end
end

-- La cattura intera: la rete scoppia e la scena della sua rarità comincia. Senza movimento forte basta la polvere, che non gira.
local function capture(scene: Birth, tape: ((number) -> number)?): Birth
	return function(stage, cast)
		Births.take(stage, cast.net)
		pop(stage, cast)
		local calm = Ui.calm()
		local act = (if calm then dust else scene)(stage, cast)
		local rest = crowd(stage, cast)
		return function(time)
			hide(cast.relic.prop)
			Births.tear(stage, if tape and not calm then tape(time) else span(time, 0, TEAR), true)
			act(time)
			rest(time)
		end
	end
end

-- Il falso finale: dalla rete esce una creatura qualunque, piccola, col suo cartellino. Sembra finita. A metà di un salto il tempo
-- si ferma e resta tutto appeso nel buio; poi il nastro torna indietro fino alla rete chiusa, che scoppia di nuovo: la cattura vera.
function Births.twist(stage: Kit.Stage, cast: Cast, birth: Birth): Step
	local T = Config.show.twist
	local decoy = table.clone(cast)
	local small = 0.6
	decoy.length, decoy.scale, decoy.body = T.born, cast.scale * small, cast.plain
	decoy.tall, decoy.wide = cast.tall * small, cast.wide * small
	Births.take(stage, cast.net)
	pop(stage, cast)
	local shut = T.length - 0.2 -- la rete è di nuovo intera: un ultimo strattone
	local first = dust(stage, decoy)
	local after: Step?
	cast.cue(T.born, function()
		Sound.play("pop")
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
		local rewinding = span(time, T.back, shut)
		if time >= T.length then
			local step = after
			if not step then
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
		local tape = if rewinding > 0 then T.stop * (1 - rewinding ^ 1.6) else math.min(time, T.stop)
		hide(cast.relic.prop)
		if rewinding < 1 then
			Births.tear(stage, span(tape, 0, TEAR), false)
		else
			Births.struggle(stage, 1, time)
		end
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

Births.scenes = {
	capture(dust),
	capture(hourglass),
	capture(rewind, rewound),
	capture(life),
	capture(meeting),
	capture(eternal),
}

return Births
