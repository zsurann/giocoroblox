--!strict
-- La pianta delle epoche da visitare a piedi, uguale per server e client: dove stanno isola, scalata, isolotto, terrazza,
-- molla e le cinque schegge del tempo. Le isole le costruisce ogni client per sé (Visit); il server guarda solo le schegge.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local TURN = 2 * math.pi

local Lands = {
	RADIUS = 130, -- l'isola
	PLATEAU = 66, -- il basamento della scena, al centro
	RISE = 5, -- quanto è alto
	CORE = 46, -- dentro sta la scena: non ci si entra
	SCENE = 1.6, -- quanto è ingrandita
	WALK = 78, -- il sentiero degli abitanti
	STATUES = 104,
	ARRIVE = CFrame.new(0, 0, 98), -- guarda il centro (-Z)
	GATE = CFrame.new(0, 0, 118) * CFrame.Angles(0, math.pi, 0),
	COUNT = 5, -- schegge per epoca
}

-- Il punto a `radius` dal centro: l'angolo 0 è dove si arriva.
local function around(angle: number, radius: number, y: number): CFrame
	return CFrame.Angles(0, angle, 0) * CFrame.new(0, y, radius)
end
Lands.around = around

function Lands.center(era: number): CFrame
	return CFrame.new(3000 + era * 900, 2000, 3000) -- lontano da tutto, e mai sotto la quota in cui Roblox distrugge i pezzi
end

local function side(era: number): number
	return if era % 2 == 0 then 1 else -1
end

-- Le pietre che salgono a spirale attorno alla scena: ogni salto è alla portata di tutti.
function Lands.climb(era: number): { CFrame }
	local steps: { CFrame } = {}
	for index = 1, 15 do
		steps[index] = around(math.pi * 0.55 * side(era) + side(era) * index * 0.23, 56.5, Lands.RISE + index * 4.5)
	end
	return steps
end

-- La fila di pietre che lascia l'isola, e l'isolotto in fondo.
function Lands.stones(era: number): ({ CFrame }, CFrame)
	local angle = math.pi + (era * 5 % 7 - 3) * 0.2
	local steps: { CFrame } = {}
	for index = 1, 5 do
		local sway = math.sin(index * 1.3) * 0.02
		steps[index] = around(angle + sway, Lands.RADIUS + index * 12.5 - 4, 1 + index * 1.6)
	end
	return steps, around(angle, Lands.RADIUS + 80, 9.5)
end

-- La terrazza nascosta sotto il bordo, e la molla che riporta su.
function Lands.ledge(era: number): CFrame
	return around(-side(era) * 1.15, Lands.RADIUS + 5, -16)
end

-- La molla grande: lancia fin dove galleggia una scheggia.
function Lands.spring(era: number): CFrame
	return around(-side(era) * 0.62, 86, 0)
end

-- Le otto statue: posto, che guarda verso il sentiero, e quale oggetto.
function Lands.statue(era: number, index: number): (CFrame, number)
	return around((index - 0.5) * TURN / 8, Lands.STATUES, 0) * CFrame.Angles(0, math.pi, 0),
		(index * 2 + era % 2 - 1) % #Config.objects + 1
end

-- Le schegge, rispetto al centro dell'isola: in cima alla scalata, sull'isolotto, sulla terrazza, dietro una statua, sopra la molla.
function Lands.shards(era: number): { Vector3 }
	local climb = Lands.climb(era)
	local _, islet = Lands.stones(era)
	return {
		climb[#climb].Position + Vector3.new(0, 4, 0),
		(islet * CFrame.new(0, 4, 6)).Position,
		(Lands.ledge(era) * CFrame.new(0, 4, 5)).Position,
		around((era * 3 % 4 + 2.5) * TURN / 8, 121, 4).Position,
		(Lands.spring(era) * CFrame.new(0, 27, 0)).Position,
	}
end

-- Dove sta davvero una scheggia, o nil se non esiste. Accetta qualunque cosa arrivi dal client.
function Lands.shard(era: unknown, index: unknown): Vector3?
	if type(era) ~= "number" or type(index) ~= "number" or not Config.eras[era] then
		return nil
	end
	local spot = Lands.shards(era)[index]
	return if spot then Lands.center(era) * spot else nil
end

return Lands
