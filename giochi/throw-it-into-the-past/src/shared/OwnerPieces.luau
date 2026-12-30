--!strict
-- Generato da art/owner-build.py: non modificarlo a mano. I pezzi 3D dell'Owner, "Il Signore del Tempo".
-- `center` e `size` in stud rispetto al perno del pezzo, per un avatar alto 5; `id`: il modello caricato, 0 finche' non c'e'.
-- stylua: ignore start

local Meshes = require("./Meshes")

export type Piece = { center: { number }, size: { number } }

local id: number = 122525740677483
local pieces: { [string]: Piece } = {
	ownerfx_halo = { center = { 0, 0.428, 0 }, size = { 3.197, 3.817, 0.569 } },
	ownerfx_ring = { center = { 0, 0, 0 }, size = { 3.96, 3.96, 0.19 } },
	ownerfx_hand_a = { center = { 0, 0.437, 0.066 }, size = { 0.381, 1.356, 0.21 } },
	ownerfx_hand_b = { center = { 0, 0.307, -0.05 }, size = { 0.476, 0.956, 0.139 } },
	ownerfx_core = { center = { 0, 0, 0 }, size = { 0.502, 0.86, 0.527 } },
	ownerfx_gear = { center = { 0, 0, 0 }, size = { 1.519, 1.519, 0.918 } },
	ownerfx_bone = { center = { 2.304, 1.647, 0 }, size = { 5.012, 4.292, 0.614 } },
	ownerfx_low = { center = { 1.013, -0.239, 0.017 }, size = { 2.371, 3.079, 0.264 } },
	ownerfx_high = { center = { 4.205, 1.057, 0.017 }, size = { 4.886, 4.443, 0.265 } },
	ownerfx_dial_out = { center = { 0, 0.04, 0 }, size = { 12.813, 0.219, 12.82 } },
	ownerfx_dial_in = { center = { -0.001, 0, 0 }, size = { 6.709, 0.17, 6.774 } },
	ownerfx_dial_gears = { center = { 0.003, 0, 0 }, size = { 7.016, 0.18, 7.069 } },
	ownerfx_dial_hands = { center = { 1.073, 0.1, -1.64 }, size = { 3.47, 0.199, 5.132 } },
	ownerfx_wave = { center = { 0, 0, 0 }, size = { 2.06, 0.05, 2.06 } },
	ownerfx_step = { center = { 0, 0.007, 0 }, size = { 1.914, 0.144, 1.914 } },
	ownerfx_crystal = { center = { 0.078, 0, 0 }, size = { 0.738, 1.35, 0.668 } },
	ownerfx_cog = { center = { 0, 0, 0.033 }, size = { 1.021, 1.075, 0.335 } },
	ownerfx_glass = { center = { 0, 0, 0 }, size = { 0.659, 1.13, 0.692 } },
	ownerfx_coin = { center = { 0, 0, 0 }, size = { 1.07, 1.07, 0.32 } },
}

-- Come i pet: con il numero i pezzi entrano fra i modelli, Assets li carica.
if id > 0 then
	local models = {}
	for name, piece in pieces do
		local c, s = piece.center, piece.size
		Meshes.models[name] = { { "Tex:FFFFFF", c[1], c[2], c[3], s[1], s[2], s[3] } }
		table.insert(models, name)
	end
	table.insert(Meshes.assets, { id = id, models = models })
end

return { id = id, pieces = pieces }
