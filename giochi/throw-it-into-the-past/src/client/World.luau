--!strict
-- Il mondo attorno al palco, uno per grado della capsula (art/scoperta/REGIA.md). A ogni rintocco il vecchio sprofonda e il nuovo
-- sale a onda dal centro. Tutto è funzione del tempo: niente tween.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Alive = require(script.Parent.Alive)
local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local Kit = require(script.Parent.StageKit)
local Ui = require(script.Parent.Ui)

local hex, span, smooth, back = Kit.hex, Kit.span, Kit.smooth, Kit.back
local piece, lump, put = Kit.piece, Kit.lump, Kit.put

local World = {}

-- Cielo (in alto, all'orizzonte) e pavimento, gli stessi di art/scoperta/mondo.py: colori vivi, mai neri.
-- cielo in alto, orizzonte, terra intorno, piano del palco: colori pieni, uno per mondo
local SKIES = {
	{ hex("7A2E3C"), hex("FFB24A"), hex("B8560A"), hex("FFB000") }, -- la bottega dell'orologiaio: oro caldo
	{ hex("0A5A6A"), hex("FF9A3A"), hex("128A3A"), hex("69BE1A") }, -- ambra e turchese: verde lime
	{ hex("1A0C55"), hex("3A7AD0"), hex("1466D0"), hex("46D2FF") }, -- la grotta di cristalli: ghiaccio
	{ hex("07042A"), hex("4A1C9A"), hex("4A18B0"), hex("9440FF") }, -- il cosmo: viola
	{ hex("2A0855"), hex("0FA0B0"), hex("C01890"), hex("0EB8A7") }, -- il paradosso: magenta e turchese
	{ hex("0C0636"), hex("3A1C8A"), hex("4A14A8"), hex("E8A810") }, -- il tempio sotto l'eclissi: oro su viola
}
local RISE, SINK = 0.5, 0.3

-- Ventaglio dietro e ai lati del palco (angolo da +Z), specchiato: la disposizione dei modelli (art/scoperta/mondo.py).
type Spot = { kind: string, angle: number, radius: number, scale: number }
local SPOTS: { Spot } = {
	{ kind = "c", angle = 74, radius = 13, scale = 1 },
	-- grandi e ai bordi: nel finale la camera arretra e non deve restare blu vuoto
	{ kind = "c", angle = 82, radius = 24, scale = 1.8 },
	{ kind = "b", angle = 107, radius = 27, scale = 2.1 },
	{ kind = "a", angle = 96, radius = 15.5, scale = 1 },
	{ kind = "d", angle = 114, radius = 17.5, scale = 1 },
	{ kind = "b", angle = 135, radius = 18.5, scale = 1 },
	{ kind = "c", angle = 148, radius = 13.5, scale = 0.75 },
	{ kind = "a", angle = 84, radius = 21, scale = 1.1 },
}
local FLOOR = -2 -- la base dei pezzi

-- `changes`: da quando vale ogni grado, in ordine di tempo.
function World.new(stage: Kit.Stage, changes: { { at: number, rank: number } })
	local quiet = Ui.calm() or Alive.light
	local worlds: { [number]: { { item: Kit.Prop, frame: CFrame, scale: number, wave: number } } } = {}
	for _, change in changes do
		local rank = change.rank
		if worlds[rank] then
			continue
		end
		Builder.warmScene(`world_{rank}`)
		local list = {
			{ item = piece(stage, `w{rank}_hero`), frame = CFrame.new(0, FLOOR, -22), scale = 1, wave = 0.16 },
		}
		for index, spot in SPOTS do
			if quiet and index % 2 == 0 then
				continue
			end
			for _, side in { -1, 1 } do
				local angle = math.rad(spot.angle)
				local x, z = math.sin(angle) * spot.radius * side, math.cos(angle) * spot.radius
				table.insert(list, {
					item = piece(stage, `w{rank}_{spot.kind}`),
					frame = CFrame.new(x, FLOOR, z) * CFrame.Angles(0, math.atan2(-x, 23 - z), 0), -- rivolto alla camera
					scale = spot.scale,
					wave = spot.radius / 90,
				})
			end
		end
		worlds[rank] = list
	end
	local ground = lump(stage, Enum.PartType.Cylinder, Vector3.new(1, 150, 150), SKIES[1][3], "Paint")
	-- il quadrante sul piano del palco: cerchi sovrapposti (bordo e anello scuri), poi stella e tacche
	local faces: { Kit.Prop }, marks: { Kit.Prop } = {}, {}
	local function mark(list: { Kit.Prop }, shape: Enum.PartType, size: Vector3, y: number, at: CFrame)
		local item = lump(stage, shape, size, SKIES[1][4], "Paint")
		put(item, CFrame.new(0, y, 0) * at, 1)
		table.insert(list, item)
	end
	local flat = CFrame.Angles(0, 0, math.pi / 2)
	for index, width in { 16, 14.6, 8.6, 7.8 } do
		local list = if index % 2 == 1 then marks else faces
		mark(list, Enum.PartType.Cylinder, Vector3.new(0.02, width, width), 0.1 + index * 0.02, flat)
	end
	for index = 0, 3 do -- la stella a otto punte: quattro raggi incrociati, i diagonali piu' corti
		local long = if index % 2 == 0 then 7 else 5
		mark(marks, Enum.PartType.Block, Vector3.new(0.45, 0.02, long), 0.2, CFrame.Angles(0, index * math.pi / 4, 0))
	end
	for index = 1, 12 do
		local long = if index % 3 == 0 then 1.8 else 1.1
		local at = CFrame.Angles(0, index * math.pi / 6, 0) * CFrame.new(0, 0, 5.8)
		mark(marks, Enum.PartType.Block, Vector3.new(0.4, 0.02, long), 0.2, at)
	end

	return function(time: number)
		local now = 1
		for index, change in changes do
			if time >= change.at then
				now = index
			end
		end
		local rank = changes[now].rank
		local blend = if now == 1 then 1 else smooth(span(time, changes[now].at, changes[now].at + 0.4))
		local old = SKIES[changes[math.max(now - 1, 1)].rank]
		local new = SKIES[rank]
		stage.paint(old[1]:Lerp(new[1], blend), old[2]:Lerp(new[2], blend))
		local floor = old[3]:Lerp(new[3], blend)
		ground.parts[1].Color = floor
		local face = old[4]:Lerp(new[4], blend)
		for _, item in faces do
			item.parts[1].Color = face
		end
		local ink = face:Lerp(Color3.new(), 0.45)
		for _, item in marks do
			item.parts[1].Color = ink
		end
		put(ground, CFrame.new(0, FLOOR - 0.9, -30) * CFrame.Angles(0, 0, math.pi / 2), 1)
		for index, change in changes do
			local list = worlds[change.rank]
			local after = changes[index + 1]
			-- un grado ripetuto (lo stesso mondo) lo disegna solo il suo ultimo cambio già avvenuto
			if after and after.rank == change.rank then
				continue
			end
			for _, spot in list do
				local up = if index == 1 then 1 else back(span(time - change.at - spot.wave, 0, RISE))
				local down = if after then smooth(span(time - after.at - spot.wave * 0.5, 0, SINK)) else 0
				if time < change.at or down >= 1 or up <= 0 then
					Kit.hide(spot.item)
				else
					put(spot.item, spot.frame * CFrame.new(0, -26 * (1 - up) - 30 * down, 0), spot.scale)
				end
			end
		end
	end
end

return World
