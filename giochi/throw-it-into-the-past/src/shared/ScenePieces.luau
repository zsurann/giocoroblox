--!strict
-- Generato da art/scoperta-build.py: non modificarlo a mano. I pezzi della scoperta del pet (art/scoperta/REGIA.md).
-- `center` e `size` in stud rispetto all'origine del contratto; `groups`: il modello caricato, 0 finche' non c'e'.
-- stylua: ignore start

local Meshes = require("./Meshes")

export type Piece = { group: string, center: { number }, size: { number } }

local pieces: { [string]: Piece } = {
	cap1_top = { group = "capsule_1", center = { 0, 1.634, 0 }, size = { 5.35, 3.342, 5.35 } },
	cap1_bottom = { group = "capsule_1", center = { 0, -1.434, 0 }, size = { 5.35, 2.942, 5.35 } },
	cap1_core = { group = "capsule_1", center = { 0, 0, 2.542 }, size = { 2.107, 2.107, 0.634 } },
	cap1_ring = { group = "capsule_1", center = { 0, 0, 0 }, size = { 5.809, 0.389, 5.809 } },
	cap2_top = { group = "capsule_2", center = { 0, 1.569, 0 }, size = { 5.35, 3.212, 5.35 } },
	cap2_bottom = { group = "capsule_2", center = { 0, -1.246, 0 }, size = { 5.35, 2.566, 5.35 } },
	cap2_core = { group = "capsule_2", center = { 0, 0, 2.555 }, size = { 1.748, 1.748, 0.619 } },
	cap2_ring = { group = "capsule_2", center = { 0, 0, 0 }, size = { 6.04, 0.6, 5.83 } },
	cap3_top = { group = "capsule_3", center = { 0, 1.709, 0 }, size = { 5.35, 3.492, 5.35 } },
	cap3_bottom = { group = "capsule_3", center = { 0, -1.509, 0 }, size = { 5.35, 3.092, 5.35 } },
	cap3_core = { group = "capsule_3", center = { 0, 0, 2.643 }, size = { 1.906, 1.906, 0.885 } },
	cap3_ring = { group = "capsule_3", center = { 0, 0, 0 }, size = { 6.38, 0.487, 5.65 } },
	cap4_top = { group = "capsule_4", center = { 0, 1.738, 0 }, size = { 5.29, 3.512, 5.29 } },
	cap4_bottom = { group = "capsule_4", center = { 0, -1.243, 0 }, size = { 5.29, 2.523, 5.29 } },
	cap4_core = { group = "capsule_4", center = { 0, 0, 2.614 }, size = { 1.707, 1.707, 0.659 } },
	cap4_ring = { group = "capsule_4", center = { 0, 0, 0 }, size = { 5.883, 2.32, 5.938 } },
	cap4_wing = { group = "capsule_4", center = { 0.079, 0.135, 0 }, size = { 6.14, 4.08, 5.775 } },
	cap5_top = { group = "capsule_5", center = { 0.28, 1.74, 0 }, size = { 5.09, 3.509, 5.09 } },
	cap5_bottom = { group = "capsule_5", center = { -0.28, -1.389, 0 }, size = { 5.09, 3.32, 5.09 } },
	cap5_core = { group = "capsule_5", center = { 0, 0.003, 2.473 }, size = { 2.264, 2.408, 0.673 } },
	cap5_ring = { group = "capsule_5", center = { 0, 0, 0 }, size = { 5.89, 0.81, 5.763 } },
	cap5_wing = { group = "capsule_5", center = { 0, 0, -0.21 }, size = { 6.279, 6.386, 0.947 } },
	cap6_top = { group = "capsule_6", center = { 0, 1.608, 0 }, size = { 5.41, 3.355, 5.41 } },
	cap6_bottom = { group = "capsule_6", center = { 0, -1.468, 0 }, size = { 5.525, 3.075, 5.41 } },
	cap6_core = { group = "capsule_6", center = { 0, 0, 2.564 }, size = { 2.689, 2.689, 0.657 } },
	cap6_ring = { group = "capsule_6", center = { 0, 0.14, 0 }, size = { 5.788, 0.52, 5.788 } },
	cap6_wing = { group = "capsule_6", center = { -0.006, 0.1, -1.175 }, size = { 9.656, 6.984, 1.92 } },
	d0 = { group = "glyph", center = { -0.001, 0.502, 0 }, size = { 0.851, 1.096, 0.35 } },
	d1 = { group = "glyph", center = { 0.001, 0.501, 0 }, size = { 0.785, 1.104, 0.35 } },
	d2 = { group = "glyph", center = { 0.003, 0.502, 0 }, size = { 0.838, 1.105, 0.35 } },
	d3 = { group = "glyph", center = { 0, 0.501, 0 }, size = { 0.796, 1.1, 0.35 } },
	d4 = { group = "glyph", center = { 0, 0.503, 0 }, size = { 0.879, 1.102, 0.35 } },
	d5 = { group = "glyph", center = { 0, 0.498, 0 }, size = { 0.802, 1.106, 0.35 } },
	d6 = { group = "glyph", center = { -0.002, 0.5, 0 }, size = { 0.812, 1.094, 0.35 } },
	d7 = { group = "glyph", center = { 0.004, 0.498, 0 }, size = { 0.81, 1.106, 0.35 } },
	d8 = { group = "glyph", center = { 0, 0.503, 0 }, size = { 0.817, 1.1, 0.35 } },
	d9 = { group = "glyph", center = { 0.003, 0.5, 0 }, size = { 0.813, 1.095, 0.35 } },
	dcomma = { group = "glyph", center = { -0.001, 0.051, 0 }, size = { 0.49, 0.59, 0.35 } },
	dtext = { group = "glyph", center = { -0.001, 0.5, 0 }, size = { 2.027, 1.108, 0.35 } },
	hand_a = { group = "glyph", center = { 0, 0.724, 0.02 }, size = { 0.742, 1.959, 0.24 } },
	hand_b = { group = "glyph", center = { 0, 0.727, 0.02 }, size = { 0.711, 1.965, 0.24 } },
	shard_1 = { group = "glyph", center = { -0.005, 0.017, 0 }, size = { 1.17, 0.958, 0.24 } },
	shard_2 = { group = "glyph", center = { -0.001, 0.019, 0 }, size = { 1.176, 0.86, 0.24 } },
	shard_3 = { group = "glyph", center = { 0.011, 0.033, 0 }, size = { 1.193, 0.905, 0.24 } },
	w1_a = { group = "world_1", center = { 0.154, 3.766, 0 }, size = { 5.829, 7.615, 3.959 } },
	w1_b = { group = "world_1", center = { 0, 5.166, 0.119 }, size = { 3.928, 10.711, 2.986 } },
	w1_c = { group = "world_1", center = { -0.047, 1.71, 0.3 }, size = { 5.654, 3.921, 2.667 } },
	w1_d = { group = "world_1", center = { 0, 4.594, 0 }, size = { 2.545, 9.273, 2.676 } },
	w1_hero = { group = "world_1", center = { -0.007, 10.734, -0.481 }, size = { 34, 22.767, 4.851 } },
	w2_a = { group = "world_2", center = { -0.463, 3.411, 0 }, size = { 6.408, 7.503, 2.84 } },
	w2_b = { group = "world_2", center = { -0.053, 4.68, 0.3 }, size = { 6.834, 9.532, 2.199 } },
	w2_c = { group = "world_2", center = { 0.05, 1.824, 0.299 }, size = { 7.452, 4.284, 3.677 } },
	w2_d = { group = "world_2", center = { 0, 5.133, 0.031 }, size = { 4.23, 10.267, 4.292 } },
	w2_hero = { group = "world_2", center = { 0, 10.704, 0.712 }, size = { 34, 23.108, 6.875 } },
	w3_a = { group = "world_3", center = { 0.218, 3.021, 0.205 }, size = { 6.962, 6.922, 3.791 } },
	w3_b = { group = "world_3", center = { 0.12, 4.832, 0.211 }, size = { 7.552, 10.643, 4.165 } },
	w3_c = { group = "world_3", center = { -0.142, 2.03, 0.194 }, size = { 6.813, 4.84, 4.49 } },
	w3_d = { group = "world_3", center = { -0.056, 4, -0.101 }, size = { 6.758, 8.98, 3.933 } },
	w3_hero = { group = "world_3", center = { 0, 10.85, -0.434 }, size = { 34, 24, 9.084 } },
	w4_a = { group = "world_4", center = { 0, 3.844, 0 }, size = { 7.589, 8.093, 7.743 } },
	w4_b = { group = "world_4", center = { -0.364, 4.497, 0 }, size = { 6.235, 9.704, 2.478 } },
	w4_c = { group = "world_4", center = { -0.26, 1.915, 0.129 }, size = { 7.131, 4.542, 3.112 } },
	w4_d = { group = "world_4", center = { 0.02, 5.136, 0 }, size = { 4.303, 10.675, 1.973 } },
	w4_hero = { group = "world_4", center = { -0.849, 10.141, 0 }, size = { 34, 24.232, 15.428 } },
	w5_a = { group = "world_5", center = { -0.011, 3.447, -0.186 }, size = { 4.873, 7.073, 3.463 } },
	w5_b = { group = "world_5", center = { 0.025, 5.275, 0 }, size = { 6.779, 10.675, 2.296 } },
	w5_c = { group = "world_5", center = { 0.07, 1.867, 0.09 }, size = { 5.843, 4.616, 3.55 } },
	w5_d = { group = "world_5", center = { 0, 5.915, 0 }, size = { 4.768, 11.917, 3.103 } },
	w5_hero = { group = "world_5", center = { -0.096, 10.632, -0.239 }, size = { 34, 24.541, 6.39 } },
	w6_a = { group = "world_6", center = { 0, 5.627, 0 }, size = { 3.448, 11.535, 3.448 } },
	w6_b = { group = "world_6", center = { 0, 4.916, 0 }, size = { 4.088, 10.212, 4.088 } },
	w6_c = { group = "world_6", center = { 0, 2.814, 0.016 }, size = { 4.129, 5.711, 4.161 } },
	w6_d = { group = "world_6", center = { 0, 5.191, 0 }, size = { 4.284, 10.763, 4.284 } },
	w6_hero = { group = "world_6", center = { 0, 12.526, -0.776 }, size = { 34, 25.551, 7.292 } },
	pod = { group = "pod", center = { 0, -1.138, 0 }, size = { 22.369, 2.476, 22.369 } },
}

local groups: { [string]: number } = {
	capsule_1 = 89971115952198,
	capsule_2 = 133388721334959,
	capsule_3 = 100324244241826,
	capsule_4 = 129407296434564,
	capsule_5 = 130333514178676,
	capsule_6 = 110336951813171,
	glyph = 100118159478661,
	world_1 = 103859174407285,
	world_2 = 83733961032016,
	world_3 = 125665279670472,
	world_4 = 123846483257589,
	world_5 = 140075492883307,
	world_6 = 113018163516771,
	pod = 116521637749986,
}

-- Come i pet: chi ha il numero entra fra i modelli, Assets lo carica.
for group, id in groups do
	if id > 0 then
		local models = {}
		for name, piece in pieces do
			if piece.group == group then
				local c, s = piece.center, piece.size
				Meshes.models[name] = { { "Tex:FFFFFF", c[1], c[2], c[3], s[1], s[2], s[3] } }
				table.insert(models, name)
			end
		end
		table.insert(Meshes.assets, { id = id, models = models })
	end
end

return { pieces = pieces, groups = groups }
