--!strict
-- Il fiato sospeso: la rete gonfia sul palco, prima dello scoppio. Uguale per tutte le rarità: stessi strattoni, stessi suoni,
-- stessa luce. Cambia solo quanto dura l'attesa (Config.reveals), e nell'ultimo istante la luce prende il colore vero.
-- Lo scoppio è all'istante `open`: da lì la creatura la muovono Births e Cinematic.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Alive = require(script.Parent.Alive)
local Births = require(script.Parent.Births)
local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Kit = require(script.Parent.StageKit)
local Lens = require(script.Parent.Lens)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

export type Stage = Kit.Stage
type Step = Kit.Step

local hex, many, hash, span, smooth = Kit.hex, Kit.many, Kit.hash, Kit.span, Kit.smooth
local lump, put, hide, fade, wave = Kit.lump, Kit.put, Kit.hide, Kit.fade, Kit.wave
local RADIUS, CENTER = Births.RADIUS, Births.CENTER
-- Fondo freddo e scuro, l'unica cosa calda è la luce nella rete.
local GOLD, COLD, NIGHT, DAWN = hex("FFB321"), hex("2F6BFF"), hex("0C2470"), hex("1B4BB8")
-- In secondi dall'inizio, mai dalla fine: contati dalla fine direbbero subito quanto è raro.
local TUGS = { 0.15, 0.5, 0.9 }
local BREATH = 1.15
local TELL = 0.5 -- quanto prima dello scoppio la luce prende il colore

local Reveals: { [string]: (Stage) -> Step } = {}

-- Doppione: uno strattone e scoppia.
function Reveals.copy(stage)
	local open = Config.reveals.copy.open
	local dark = stage.color:Lerp(hex("12082E"), 0.7)
	stage.paint(dark, dark:Lerp(stage.color, 0.3))
	stage.cue(open, function()
		wave(stage, 0.3, false, stage.color, 24, 0.5)
	end)
	return function(time)
		if time < open then
			Births.struggle(stage, 1, time)
		else
			Births.tear(stage, span(time, open, open + 0.45), true)
		end
		stage.view = { angle = 0, distance = 21, height = 6, look = 4.2, fov = 46 }
	end
end

local function sack(stage: Stage, open: number): Step
	local quiet = Ui.calm() or Alive.light
	local core = lump(stage, Enum.PartType.Ball, Vector3.one * RADIUS * 2, GOLD, "Neon")
	fade(core, 0.55)
	local beams: { Kit.Prop } = {}
	for index = 1, if quiet then 0 else many(14) do
		beams[index] = lump(stage, Enum.PartType.Block, Vector3.new(0.2, 0.2, 1), GOLD, "Neon")
		fade(beams[index], 0.35)
	end
	-- L'indizio: due occhi sbirciano fra le maglie e battono le palpebre. Gli stessi per tutti, o si capirebbe chi c'è.
	local eyes: { Kit.Prop } = {}
	for index = 1, 4 do
		local white = index <= 2
		eyes[index] =
			lump(stage, Enum.PartType.Ball, Vector3.one, if white then GOLD else COLD:Lerp(Color3.new(), 0.85), "Neon")
	end
	local function peek(time: number)
		local shown = time >= 0.9 and time < open -- da un istante fisso: il quando non deve dire la rarità
		local lid = if math.abs(time - 1.2) < 0.06 then 0.12 else 1
		for index, eye in eyes do
			if shown then
				local side, big = if index % 2 == 0 then 1 else -1, if index <= 2 then 1.1 else 0.55
				local at = CENTER * CFrame.new(side * 0.85, 0.3, RADIUS + (if index <= 2 then 0.2 else 0.65))
				put(eye, at, Vector3.new(big, big * lid, big * 0.6))
			else
				hide(eye)
			end
		end
	end
	stage.cue(0, function() -- il buio del recupero, freddo e uguale per tutte
		Lens.look("haul", COLD, 0.2)
	end)
	for index, at in TUGS do
		stage.cue(at, function()
			Sound.play("heart", 0.8 + index * 0.1, 0.8 + index * 0.15)
			Sound.play("swing", 0.6 + index * 0.08, 0.6)
			Sound.buzz(if index == #TUGS then "hit" else "tap")
			Effects.shake = math.max(Effects.shake, 0.15 * index)
		end)
	end
	stage.cue(BREATH, function()
		Sound.hush(open - BREATH)
	end)
	for at = BREATH + 0.5, open - TELL, 0.55 do -- chi tarda a uscire: solo un cuore, nel silenzio
		stage.cue(at, function()
			Sound.play("heart", 0.75, 1.1)
			Sound.buzz("tap")
		end)
	end
	stage.cue(open - TELL, function()
		for _, item in { core, table.unpack(beams) } do
			local part = item.parts[1]
			local clear = part.Transparency
			Builder.finish(part, "Neon", stage.color)
			part.Transparency = clear
		end
		Sound.play("riser", 4)
	end)
	return function(time)
		peek(time)
		stage.view = {
			angle = 0.3 - 0.12 * math.min(time, 4),
			distance = 24 - 5 * smooth(span(time, 0, 4)),
			height = 5.5,
			look = CENTER.Y,
			fov = 42,
		}
		if time >= open then
			hide(core)
			for _, beam in beams do
				hide(beam)
			end
			return
		end
		local dim = 0.8 * smooth(span(time, 0.6, 3.6)) -- chi tarda di più resta più al buio
		stage.paint(NIGHT:Lerp(Color3.new(), dim), DAWN:Lerp(Color3.new(), dim))
		local tug = 0
		for index, at in TUGS do
			tug = math.max(tug, Kit.pulse(time, at, 0.5) * (0.4 + 0.2 * index))
		end
		local waiting = smooth(span(time, BREATH, BREATH + 0.2))
		Births.struggle(stage, math.max(tug, 0.15) * (1 - waiting) + 0.12 * span(time, BREATH + 0.4, 4), time)
		-- la luce filtra dalle maglie: appena appena, poi di colpo
		local tell = span(time, open - TELL, open)
		local light = 0.25 * smooth(span(time, 0.5, BREATH)) + 0.2 * span(time, BREATH, 4)
		light += (1 - light) * tell * tell
		put(core, CENTER, 0.6 + 0.5 * light)
		for index, beam in beams do
			local flicker = 0.75 + 0.25 * math.sin(time * 9 + index * 2)
			local long = RADIUS * (0.55 + 1.6 * light * flicker * (0.6 + 0.4 * hash(index)))
			local way = Kit.shell(index, 1, 1) - Vector3.yAxis
			put(beam, CENTER * CFrame.lookAt(way * long * 0.5, way * long), Vector3.new(0.5 + light, 0.5 + light, long))
		end
	end
end

for name, timing in Config.reveals :: { [string]: { open: number, hold: number } } do
	Reveals[name] = Reveals[name] or function(stage)
		return sack(stage, timing.open)
	end
end

return Reveals
