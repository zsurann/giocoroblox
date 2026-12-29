--!strict
-- La Crepa nel tempo: durante il suo evento il cielo si spacca davanti al Portale. Ogni lancio di chiunque la ricuce un po'.
-- Il server scrive in workspace.Crack quanto è chiusa, da 0 a 1; qui la si vede soltanto.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Alive = require(script.Parent.Alive)
local Effects = require(script.Parent.Effects)
local Overlay = require(script.Parent.Overlay)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local glow = require(game:GetService("ReplicatedStorage").Shared.Glow)

local TALL = 250
local LEAN = math.rad(73) -- quasi coricata: attraversa il Portale da un lato all'altro
local AWAY, UP = -62, 14 -- davanti al Portale: si spacca anche lui, e si vede da ogni pedana
local LAG = 0.95 -- il lancio ci mette tanto ad arrivare
local VOID, GLOW, HOT = Color3.fromHex("12041F"), Color3.fromHex("B45CFF"), Color3.fromHex("FFE9FF")

-- La linea della crepa, dal basso in alto: quanto si sposta di lato (in frazioni dell'altezza) e quanto è larga a ogni nodo.
local SPINE = {
	{ 0.02, 0 },
	{ -0.05, 0.035 },
	{ 0.03, 0.06 },
	{ -0.03, 0.085 },
	{ 0.05, 0.1 },
	{ -0.02, 0.09 },
	{ 0.045, 0.065 },
	{ -0.035, 0.04 },
	{ 0.01, 0 },
}
-- I rami: nodo di partenza, lato, lunghezza, pendenza. Si ritirano uno alla volta mentre la crepa si chiude.
local BRANCHES = {
	{ 2, -1, 0.2, 0.3 },
	{ 3, 1, 0.3, -0.2 },
	{ 4, -1, 0.34, 0.35 },
	{ 5, 1, 0.42, 0.25 },
	{ 6, -1, 0.3, -0.25 },
	{ 7, 1, 0.24, 0.45 },
	{ 8, -1, 0.18, 0.5 },
}
local SHARDS = 14

type Scene = {
	model: Model,
	strips: { { part: Part, from: number, extra: number, depth: number } },
	branches: { { parts: { Part }, node: number, side: number, long: number, slope: number, last: number } },
	shards: { { part: Part, x: number, y: number, spin: number, size: number } },
}

local scene: Scene?
local target, shown = 0, 0 -- quanto è chiusa per il server, e quanto si vede
local grown = 0 -- 0 non c'è, 1 è aperta
local jolt = 0

-- Durante il viaggio e lo spettacolo la camera è altrove.
local function home(): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and math.abs(camera.CFrame.Position.Y) < 1000
end

local function block(parent: Instance, color: Color3, transparency: number, wedge: boolean?): Part
	local part: Part = Instance.new(if wedge then "WedgePart" else "Part") :: any
	part.Material = Enum.Material.Neon
	part.Color, part.Transparency = glow(color), transparency
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
	part.Parent = parent
	return part
end

local function node(index: number): (number, number, number)
	local spot = SPINE[index]
	return spot[1] * TALL, ((index - 1) / (#SPINE - 1) - 0.5) * TALL, spot[2] * TALL
end

local function raise(): Scene
	local model = Instance.new("Model")
	model.Name = "TimeCrack"
	local strips, branches, shards = {}, {}, {}
	for index = 1, #SPINE - 1 do
		-- dal fondo: alone, bordo rovente, vuoto. Lo spessore cresce verso l'esterno, così il vuoto resta sempre incorniciato
		table.insert(strips, { part = block(model, GLOW, 0.72), from = index, extra = 15, depth = -2 })
		table.insert(strips, { part = block(model, HOT, 0), from = index, extra = 3.4, depth = -1 })
		local hollow = block(model, VOID, 0)
		hollow.Material = Enum.Material.SmoothPlastic
		table.insert(strips, { part = hollow, from = index, extra = 0, depth = 0 })
	end
	for index, branch in BRANCHES do
		branches[index] = {
			parts = { block(model, GLOW, 0.6), block(model, HOT, 0) },
			node = branch[1],
			side = branch[2],
			long = branch[3] * TALL,
			slope = branch[4],
			last = (#BRANCHES - index + 1) / #BRANCHES, -- chiusa fin qui, il ramo è sparito
		}
	end
	for index = 1, SHARDS do -- le schegge di cielo che galleggiano attorno
		local shard = block(model, if index % 3 == 0 then HOT else Color3.fromHex("8FC8FF"), 0.15, true)
		local side = if index % 2 == 0 then 1 else -1
		shards[index] = {
			part = shard,
			x = side * (26 + index * 7 % 34),
			y = (index / SHARDS - 0.5) * TALL * 0.92,
			spin = side * (0.4 + index % 4 * 0.2),
			size = 4 + index % 4 * 2.2,
		}
	end
	model.Parent = workspace
	return { model = model, strips = strips, branches = branches, shards = shards }
end

local parts, frames = {}, {} -- riusate a ogni fotogramma

local function draw(now: Scene, time: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local center = Effects.core.Position
	local eye = camera.CFrame.Position
	local flat = Vector3.new(center.X - eye.X, 0, center.Z - eye.Z)
	local away = if flat.Magnitude > 1 then flat.Unit else Vector3.zAxis
	local spot = center + away * AWAY + Vector3.new(0, UP, 0)
	local tremble = if Ui.calm() then 0 else jolt * math.sin(time * 70) * 3
	local base = CFrame.lookAlong(spot, away) * CFrame.Angles(0, 0, LEAN) * CFrame.new(tremble, 0, 0)
	local open = grown * (1 - shown * 0.86)
	local breath = if Ui.calm() then 1 else 1 + math.sin(time * 2.3) * 0.06
	table.clear(parts)
	table.clear(frames)
	local function place(part: BasePart, frame: CFrame)
		table.insert(parts, part)
		table.insert(frames, base * frame)
	end
	for _, strip in now.strips do
		local x1, y1, w1 = node(strip.from)
		local x2, y2, w2 = node(strip.from + 1)
		local across, up = x2 - x1, (y2 - y1) * grown
		local width = ((w1 + w2) / 2 * breath + strip.extra) * open
		strip.part.Size = Vector3.new(math.max(width, 0.05), math.sqrt(across * across + up * up) + width * 0.35, 0.6)
		place(
			strip.part,
			CFrame.new((x1 + x2) / 2, (y1 + y2) / 2 * grown, strip.depth) * CFrame.Angles(0, 0, -math.atan2(across, up))
		)
	end
	for _, branch in now.branches do
		local left = math.clamp((branch.last - shown) * #BRANCHES, 0, 1) * grown
		local x, y, wide = node(branch.node)
		local long = branch.long * left
		for layer, part in branch.parts do
			part.Size =
				Vector3.new(math.max(long, 0.05), if layer == 1 then 7 * left + 0.05 else 1.8 * left + 0.05, 0.5)
			place(
				part,
				CFrame.new(x + branch.side * wide * 0.4 * open, y * grown, -2.5 + layer * 0.4)
					* CFrame.Angles(0, 0, branch.side * branch.slope)
					* CFrame.new(branch.side * long / 2, 0, 0)
			)
		end
	end
	for index, shard in now.shards do -- tornano al loro posto man mano che la crepa si chiude
		local out = (1 - shown) * grown
		local size = shard.size * (0.25 + 0.75 * out) * grown
		shard.part.Size = Vector3.new(1, math.max(size, 0.05), math.max(size * 0.7, 0.05))
		place(
			shard.part,
			CFrame.new(shard.x * (0.12 + 0.88 * out), shard.y + math.sin(time * 0.9 + index) * 4, 5)
				* CFrame.Angles(time * shard.spin, time * shard.spin * 0.7, index)
		)
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Un lancio è arrivato: un raggio sale dal Portale e ricuce un pezzo.
local function mend(share: number)
	target = math.max(target, share)
	jolt = 1
	Sound.play("sparkle", 0.8 + share * 0.6, 0.6)
	local now = scene
	local camera = workspace.CurrentCamera
	if not now or not camera then
		return
	end
	local from = Effects.core.Position
	local aim = now.shards[math.floor(share * (SHARDS - 1)) + 1].part.Position
	local beam = block(workspace, HOT, 0.1)
	beam.Name = "Mend"
	local middle, long = (from + aim) / 2, (aim - from).Magnitude
	beam.Size = Vector3.new(5, 5, long)
	beam.CFrame = CFrame.lookAt(middle, aim)
	TweenService:Create(beam, TweenInfo.new(0.5), { Size = Vector3.new(0.2, 0.2, long), Transparency = 1 }):Play()
	task.delay(0.55, beam.Destroy, beam)
	Effects.stars(aim, HOT, 7)
end

-- Chiusa: si stringe di colpo, un lampo, e un anello di luce attraversa il cielo.
local function seal(now: Scene)
	scene = nil
	Sound.play("riser", 1.2)
	Effects.animate(0.55, function(progress, time)
		shown = shown + (1 - shown) * progress
		jolt = 1
		draw(now, time)
	end)
	local spot = now.strips[1].part.Position:Lerp(now.strips[#now.strips].part.Position, 0.5)
	local face = CFrame.lookAt(spot, Effects.core.Position) * CFrame.Angles(math.pi / 2, 0, 0)
	now.model:Destroy()
	Overlay.flash(HOT, 0.9, 0.55)
	Sound.play("boom", 0.8)
	Sound.play("jackpot")
	Sound.buzz("boom")
	Effects.shockwave(face, HOT, 170, 1.1)
	Effects.shockwave(face, GLOW, 260, 1.7)
	Effects.shockwave(CFrame.new(Effects.core.Position), GLOW, 220, 1.8)
	for index = 1, if Alive.light then 3 else 7 do
		local angle = index * 0.9
		Effects.confetti(Effects.core.Position + Vector3.new(math.cos(angle) * 45, 40, math.sin(angle) * 45), 1.4)
		task.wait(0.12)
	end
end

-- L'evento finisce con la crepa ancora aperta: si spegne piano da sola.
local function fade(now: Scene)
	scene = nil
	Effects.animate(1.6, function(progress, time)
		grown = 1 - progress ^ 2
		draw(now, time)
	end)
	now.model:Destroy()
end

RunService.RenderStepped:Connect(function(delta)
	local now = scene
	if not now then
		return
	end
	grown = math.min(1, grown + delta / 1.3)
	shown += (target - shown) * math.min(1, delta * 4)
	jolt = math.max(0, jolt - delta * 2.2)
	if home() then
		draw(now, os.clock())
	end
end)

-- Chi è in viaggio vede il suo rammendo appena torna a casa: più lanci arrivati intanto diventano uno solo.
local wanted, mending = 0, false
local function catchUp(now: Scene)
	while scene == now and target < wanted do
		task.wait(LAG)
		while scene == now and not home() do
			task.wait(0.2)
		end
		if scene == now then
			mend(wanted)
			if wanted >= 1 then
				task.wait(0.35)
				if scene == now then
					seal(now)
				end
			end
		end
	end
	mending = false
end

local function changed()
	local share = workspace:GetAttribute("Crack") :: number?
	local now = scene
	if not share then
		if now and wanted < 1 then
			fade(now)
		end
	elseif not now then
		if share < 1 then -- chi entra a metà la trova già aperta
			wanted, target, shown, grown, jolt = share, share, share, 0, 1
			scene = raise()
			Sound.play("crack", 0.6)
			Sound.play("shatter", 0.7)
			Sound.play("boom", 0.5, 0.8)
		end
	elseif share > wanted then
		wanted = share
		if not mending then
			mending = true
			task.spawn(catchUp, now)
		end
	end
end
workspace:GetAttributeChangedSignal("Crack"):Connect(changed)
task.spawn(changed)

return {}
