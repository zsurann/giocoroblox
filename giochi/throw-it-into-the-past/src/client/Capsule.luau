--!strict
-- La Capsula del tempo (art/scoperta/REGIA.md): arriva nella rete, a ogni rintocco sale di grado col mondo intorno, poi si apre e
-- lascia uscire il pet. Un'unica linea del tempo, funzione pura del tempo del palco: salto, prove e film funzionano.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Alive = require(script.Parent.Alive)
local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Kit = require(script.Parent.StageKit)
local Lens = require(script.Parent.Lens)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local Web = require(script.Parent.Web)
local World = require(script.Parent.World)

local hex, span, smooth, hash, back = Kit.hex, Kit.span, Kit.smooth, Kit.hash, Kit.back
local piece, lump, put, hide, fade = Kit.piece, Kit.lump, Kit.put, Kit.hide, Kit.fade
local WHITE, TURN = Kit.WHITE, Kit.TURN

local Capsule = {}

local HEART = CFrame.new(0, 3, 0) -- il centro della capsula chiusa: raggio 3, appoggiata sul palco
Capsule.HEART = HEART
local ARRIVE, OPEN = 0.9, 0.6 -- quanto dura al più l'arrivo, e l'apertura prima che il pet salti fuori
local TREMOR = 0.3 -- il tremito prima di ogni rintocco, anche di quello a vuoto
-- Il colore di ogni grado: crepe, luce e schegge.
local TINTS = { hex("FFC257"), hex("FF9A2E"), hex("63E6FF"), hex("9C6BFF"), hex("FF4FC8"), hex("FFD24A") }
local VIOLET = hex("6A2CE8") -- dietro il pet d'oro dell'eclisse un alone scuro: oro su oro brucia

export type Phase = "stop" | "back"
export type Options = {
	rank: number, -- il grado vero, da 1 a 6
	full: boolean, -- i doppioni rapidi mostrano subito la loro capsula
	net: Web.Net?, -- la rete tornata dal viaggio
	birth: number, -- l'istante, nel tempo del palco, in cui il pet salta fuori
	open: number, -- Rules.show: da qui conta il falso finale
	twist: number, -- quanto dura il falso finale, o 0
	say: (Phase) -> (),
}

-- Quanto pesa l'attesa di ogni evoluzione: le ultime due sono le più lunghe.
local function weight(index: number, count: number): number
	return if count - index == 0 then 1.5 elseif count - index == 1 then 1.3 else 1
end

-- I tempi della scena, ricavati da quelli di Rules.show: non allungano niente.
function Capsule.times(options: Options): (number, number, number, { number }, number)
	local openAt = options.birth - math.min(OPEN, options.birth * 0.4)
	local arrive = math.min(ARRIVE, openAt * 0.5)
	local twistAt = math.min(options.open, arrive + 0.1) -- il falso finale non aspetta: subito dopo l'arrivo
	local from = if options.twist > 0 then twistAt + options.twist else arrive
	local chimes: { number } = {}
	local count = if options.full then options.rank - 1 else 0
	local total, sum = 0, 0
	for index = 1, count do
		total += weight(index, count)
	end
	for index = 1, count do
		sum += weight(index, count)
		chimes[index] = from + math.max(openAt - 0.75 - from, 0) * sum / total
	end
	return openAt, arrive, from, chimes, twistAt
end

function Capsule.new(stage: Kit.Stage, options: Options): (Kit.Step, number)
	local quiet = Ui.calm() or Alive.light
	local openAt, arrive, _, chimes, twistAt = Capsule.times(options)
	local openFor = options.birth - openAt
	local first = if options.full then 1 else options.rank
	local changes = { { at = -10, rank = first } }
	for index, at in chimes do
		table.insert(changes, { at = at, rank = index + 1 })
	end
	local world = World.new(stage, changes)

	type Shell = { top: Kit.Prop, bottom: Kit.Prop, core: Kit.Prop, ring: Kit.Prop, wing: Kit.Prop? }
	local shells: { [number]: Shell } = {}
	for _, change in changes do
		local rank = change.rank
		Builder.warmScene(`capsule_{rank}`)
		shells[rank] = {
			top = piece(stage, `cap{rank}_top`),
			bottom = piece(stage, `cap{rank}_bottom`),
			core = piece(stage, `cap{rank}_core`),
			ring = piece(stage, `cap{rank}_ring`),
			wing = if rank >= 4 then piece(stage, `cap{rank}_wing`) else nil,
		}
	end
	local hands = { piece(stage, "hand_a"), piece(stage, "hand_b") }
	for _, hand in hands do
		hand.parts[1].Color = hex("FFE08A")
	end
	local shards: { Kit.Prop } = {}
	for index = 1, if quiet then 6 else Kit.many(15) do
		shards[index] = piece(stage, `shard_{index % 3 + 1}`)
	end
	local seam = lump(stage, Enum.PartType.Cylinder, Vector3.new(0.12, 6.3, 6.3), TINTS[1], "Neon")
	local column = lump(stage, Enum.PartType.Cylinder, Vector3.new(24, 4, 4), TINTS[1], "Neon")
	local halo = {
		lump(
			stage,
			Enum.PartType.Cylinder,
			Vector3.new(0.1, 9, 9),
			if options.rank == 6 then VIOLET else TINTS[options.rank]:Lerp(WHITE, 0.55),
			"Neon"
		),
		lump(
			stage,
			Enum.PartType.Cylinder,
			Vector3.new(0.1, 14, 14),
			if options.rank == 6 then VIOLET else TINTS[options.rank],
			"Neon"
		),
	}
	-- La sagoma del falso finale è la stessa per tutti: una cupola e due occhi, non dice chi c'è dentro.
	local dome = lump(stage, Enum.PartType.Ball, Vector3.one * 2.4, hex("241452"), "Paint")
	local eyes = {
		lump(stage, Enum.PartType.Ball, Vector3.one * 0.42, WHITE, "Neon"),
		lump(stage, Enum.PartType.Ball, Vector3.one * 0.42, WHITE, "Neon"),
	}

	local web = options.net or Web.new(stage.root, 1)
	web.model.Parent = stage.root
	web:rope((stage.origin * CFrame.new(0, 40, 0)).Position) -- la corda sale fuori campo
	local netAt, netGone = 0, false

	-- I suoni, ognuno più forte e più alto del precedente.
	stage.cue(arrive * 0.6, function()
		Sound.play("slam", 1, 0.9)
		Sound.buzz("hit")
		Effects.shake = math.max(Effects.shake, 0.5)
		Effects.puff(stage.origin.Position)
	end)
	for index, at in chimes do
		local tint = TINTS[index + 1]
		stage.cue(at - TREMOR, function()
			Sound.play("tick", 0.8 + index * 0.12, 1.2)
		end)
		stage.cue(at, function()
			Sound.play("bell", 0.75 + index * 0.17, 1)
			Sound.play("slam", 0.8 + index * 0.1, 0.55 + index * 0.08)
			Sound.buzz(if index >= 3 then "boom" else "hit")
			Effects.shake = math.max(Effects.shake, if quiet then 0 else 0.3 + index * 0.14)
			Effects.shockwave(stage.origin * CFrame.new(0, 0.3, 0), tint, 16 + index * 5, 0.45)
			Effects.stars((stage.origin * HEART).Position, tint, 0.7 + index * 0.2)
		end)
	end
	local dud = openAt - 0.35
	if options.full then
		stage.cue(dud - TREMOR, function()
			Sound.play("tick", 0.8 + #chimes * 0.12 + 0.12, 1.2)
		end)
		stage.cue(openAt, function()
			Sound.hush(openFor * 0.4) -- il silenzio prima dell'apertura
		end)
	end
	stage.cue(openAt + openFor * 0.4, function()
		local tint = TINTS[options.rank]
		Sound.play("crack", 1.1)
		Sound.play("sparkle", 1 + options.rank * 0.05)
		Effects.shockwave(stage.origin * CFrame.new(0, 0.3, 0), tint, 30 + options.rank * 6, 0.6)
		Effects.stars((stage.origin * HEART).Position, tint, 1 + options.rank * 0.25)
		Effects.shake = math.max(Effects.shake, if quiet then 0 else 0.7)
	end)

	-- Il falso finale: la capsula di ottone si schiude, il tempo si ferma e torna indietro.
	local T = Config.show.twist
	if options.twist > 0 then
		stage.cue(twistAt + T.stop, function()
			Lens.look("hush", hex("8FA3C7"), 0.1)
			Sound.hush(T.length - T.stop)
			Sound.play("tick", 0.5, 1.4)
			options.say("stop")
		end)
		for beat = 1, 3 do -- solo un cuore, nel silenzio
			stage.cue(twistAt + T.stop + beat * 0.38, function()
				Sound.play("heart", 0.75 + beat * 0.1, 1.2)
				Sound.buzz("tap")
			end)
		end
		stage.cue(twistAt + T.back, function()
			Lens.look("burst", TINTS[options.rank], 0.25)
			Sound.play("riser", 2.6 / (T.length - T.back), 1)
			Sound.play("swing", 0.5)
			options.say("back")
		end)
	end

	-- Quanto è aperta la capsula del falso finale: si schiude, resta ferma, si richiude.
	local function peek(time: number): number
		if options.twist == 0 then
			return 0
		end
		local since = time - twistAt
		return smooth(span(math.min(since, T.stop), T.born, T.born + 0.7))
			* (1 - smooth(span(since, T.back, T.length - 0.3)))
	end

	return function(time: number)
		local fall = smooth(span(time, 0, arrive * 0.6)) ^ 1.6
		local landed = span(time, arrive * 0.6, arrive * 1.3)
		local squash = if time < arrive * 0.6 then 0 else 0.22 * math.exp(-6 * landed) * math.cos(landed * 14)
		local drop = (1 - fall) * 22

		-- la rete la avvolge mentre cade, poi scivola giù e svanisce
		if not netGone then
			if time < arrive * 0.75 then
				web:sack(stage.origin * HEART * CFrame.new(0, drop, 0), 3.5, 0.2, time)
			else
				web:burst(span(time, arrive * 0.75, arrive * 1.25))
			end
			web:step(math.max(time - netAt, 0))
			netAt = time
			if time >= arrive * 1.25 then
				netGone = true
				web:destroy()
			end
		end

		-- il rintocco di adesso: quello passato dà il grado, quello che viene dà il tremito
		local now, since, coming = 1, math.huge, math.huge
		for index, change in changes do
			if time >= change.at then
				now, since = index, time - change.at
			end
		end
		local rank = changes[now].rank
		local next = changes[now + 1]
		if next then
			coming = next.at - time
		elseif options.full and time < dud then
			coming = dud - time
		end
		local tense = if coming < TREMOR then 1 - coming / TREMOR else 0
		local snap = if now == 1 then 1 else 0.55 + 0.45 * back(span(since, 0, 0.3))
		local open = span(time, openAt + openFor * 0.4, openAt + openFor) -- le due metà si spalancano
		local gone = span(time, options.birth, options.birth + 0.45) -- e lasciano il palco
		local shake = if quiet then 0 else math.sin(time * 58) * 0.09 * tense
		local centre = HEART * CFrame.new(shake, drop - 3 * squash + math.sin(time * 2.2) * 0.08, 0)
		local scale = Vector3.new(1 + 0.12 * tense + squash, 1 - 0.16 * tense - squash, 1 + 0.12 * tense + squash)
			* snap
		local gap = peek(time)
		for level, shell in shells do
			if level ~= rank or gone >= 1 then
				for _, item in { shell.top, shell.bottom, shell.core, shell.ring, shell.wing } do
					hide(item :: Kit.Prop)
				end
				continue
			end
			local petal = smooth(open)
			local leave = 1 - smooth(gone)
			put(
				shell.top,
				centre
					* CFrame.new(0, gap * 2.2 + petal * 3.2 + gone * 14, -gap * 0.8 - petal * 3)
					* CFrame.Angles(-gap * 0.45 - petal * 1.35 - gone * 2, 0, shake),
				scale * leave
			)
			put(
				shell.bottom,
				centre * CFrame.new(0, -petal * 1.1 - gone * 3, petal * 0.4) * CFrame.Angles(petal * 0.42, 0, -shake),
				scale * leave
			)
			local off = 1 - math.max(petal, gap) -- quadrante, ghiera e ali volano via con l'apertura
			put(shell.core, centre * CFrame.new(0, -petal * 2, petal * 2), scale * off)
			put(
				shell.ring,
				centre
					* CFrame.new(0, -petal * 2.4, 0)
					* CFrame.Angles(0.18 * math.sin(time * 1.3), time * (1.1 + 5 * tense), 0),
				scale * (1 - petal) * leave
			)
			if shell.wing then
				local wide = back(span(since, 0.08, 0.5))
				local flap = CFrame.Angles(0, 0, math.sin(time * 1.8) * 0.1)
				local frame = if level == 4
					then centre * CFrame.Angles(0.35, time * 0.8, 0.3)
					elseif level == 5 then centre * CFrame.new(math.sin(time * 5) * 0.35, 0, 0) * flap
					else centre * CFrame.new(0, 0.6, -2.2) * flap
				put(shell.wing, frame, (if level == 6 then 1.5 else 1.12) * wide * (1 - petal))
			end
		end

		-- le lancette sul quadrante corrono prima del colpo
		local spin = time * 1.4 + (if coming < 0.5 then (0.5 - coming) ^ 2 * 40 else 0)
		for index, hand in hands do
			put(
				hand,
				centre
					* CFrame.new(0, 0, 3 * scale.Z)
					* CFrame.Angles(0, 0, -spin * (if index == 1 then 1 else 0.45) - index),
				if gap > 0 or open > 0 then 0 else (if index == 1 then 0.95 else 0.7) * snap
			)
		end

		-- la luce dalle fessure, la colonna e le schegge
		local tint = TINTS[rank]
		local leak = math.max(span(time, openAt, openAt + openFor * 0.4), gap, tense * 0.35)
		if leak <= 0 or gone >= 1 then
			hide(seam)
		else
			seam.parts[1].Color = tint:Lerp(WHITE, 0.35)
			put(
				seam,
				centre * CFrame.Angles(0, 0, math.pi / 2),
				Vector3.new(1 + 6 * gap, 0.6 + 0.42 * leak, 0.6 + 0.42 * leak)
			)
			fade(seam, 0.45 + 0.5 * open)
		end
		local beam = math.max(open * (1 - smooth(span(time, options.birth, options.birth + 0.7))), gap * 0.6)
		if beam <= 0 then
			hide(column)
		else
			column.parts[1].Color = tint:Lerp(WHITE, 0.3)
			-- 14 stud oltre il pet, visto dalla camera: dietro al numero 3D, che sta a 10
			local camera = workspace.CurrentCamera
			local eye = if camera then stage.origin:PointToObjectSpace(camera.CFrame.Position) else Vector3.zAxis
			local away = -Vector3.new(eye.X, 0, eye.Z).Unit * 14
			local wide = beam * 1.6 -- più lontana: la allargo perché sembri la stessa
			put(column, CFrame.new(away.X, 12, away.Z) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(1, wide, wide))
			fade(column, 0.72)
		end
		local burst, from = math.huge, tint
		if open > 0 then
			burst, from = time - openAt - openFor * 0.4, TINTS[options.rank]
		elseif now > 1 and since < 0.7 then
			burst = since
		end
		for index, shard in shards do
			if burst >= 0.8 or burst < 0 then
				hide(shard)
				continue
			end
			local angle = index / #shards * TURN + hash(index)
			local reach = 3 + (9 + 7 * hash(index + 7)) * (1 - math.exp(-3.5 * burst))
			local lift = (hash(index + 3) - 0.3) * 8 * burst - 9 * burst * burst
			shard.parts[1].Color = if index % 3 == 0 then WHITE else from
			put(
				shard,
				HEART
					* CFrame.new(math.cos(angle) * reach, lift + math.sin(angle) * reach * 0.6, math.sin(angle * 2) * 2)
					* CFrame.Angles(burst * 9 * hash(index), burst * 7, angle),
				(0.55 + hash(index + 2) * 0.7) * (1 - smooth(span(burst, 0.4, 0.8)))
			)
		end

		-- la sagoma che si intravede nel falso finale
		if gap > 0.05 then
			local spot = HEART * CFrame.new(0, -0.6 + gap * 0.7, 0)
			put(dome, spot, gap)
			for index, eye in eyes do
				put(eye, spot * CFrame.new((index - 1.5) * 0.9, 0.25, 1.15), gap)
			end
		else
			hide(dome)
			for _, eye in eyes do
				hide(eye)
			end
		end

		-- un alone del suo colore dietro il ritratto: il pet si stacca dal mondo anche quando è scuro
		local glowing = back(span(time, options.birth, options.birth + 0.5))
		for index, disc in halo do
			put(
				disc,
				CFrame.new(0, 3.2, -5 - index) * CFrame.Angles(0, math.pi / 2, 0),
				glowing * (0.8 + 0.18 * options.rank)
			)
			fade(disc, 0.4 * index - 0.2)
		end

		-- la regia: la capsula riempie il 55% dell'altezza, e a ogni rintocco la camera arretra di un passo
		local step = now - 2 + smooth(span(since, 0, 0.35))
		local far = 14.2 + 1.5 * math.max(step, 0) + 1.5 * smooth(span(time, openAt, options.birth)) - 0.6 * tense
		stage.view = {
			angle = if quiet then 0 else 0.16 * math.sin(time * 0.7),
			distance = far,
			height = 5.2,
			look = 3.1,
			fov = 42,
		}
		world(time)
	end,
		openAt
end

-- La sagoma: il pet di una tinta sola, intero. Restituisce come ridargli i suoi colori.
function Capsule.silhouette(model: Model, tint: Color3): () -> ()
	local undo: { () -> () } = {}
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			local color, material = part.Color, part.Material
			local texture = if part:IsA("MeshPart") then part.TextureID else nil
			local surface = part:FindFirstChildOfClass("SurfaceAppearance")
			part.Color, part.Material = tint, Enum.Material.SmoothPlastic
			if part:IsA("MeshPart") then
				part.TextureID = ""
			end
			if surface then
				surface.Parent = nil
			end
			table.insert(undo, function()
				part.Color, part.Material = color, material
				if texture and part:IsA("MeshPart") then
					part.TextureID = texture
				end
				if surface then
					surface.Parent = part
				end
			end)
		end
	end
	return function()
		for _, one in undo do
			one()
		end
		table.clear(undo)
	end
end

return Capsule
