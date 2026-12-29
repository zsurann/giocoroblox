--!strict
-- Solo le schiuse. Coordinate in stud, muso verso +Z. Gli ultimi campi
-- estendono il formato Meshes con inclinazione Z/X e forma della parte.
type Piece = { any }
type Motion = { { any } }
local models: { [string]: { Piece } } = {}
local gold, cream, ink, white = "Metal:FFBE42", "Paint:FFF1D6", "Paint:20183C", "Paint:FFFFFF"
local palettes: { [string]: { string } } = {
	ticktock = { "AE78ED", "FF93A8", "8CFEF5" },
	parrot = { "FF454E", "255BDA", "FFDE38" },
	kitsune = { "FF6C31", "A91F51", "51FFE3" },
	dragonet = { "5431A8", "FA4181", "71FFE1" },
	raven = { "30305D", "6350AF", "63EAFF" },
	scarab = { "038C98", "23358B", "9BFF55" },
	seahorse = { "FF8A42", "E13E76", "7CFFFF" },
	mammoth = { "975041", "532E50", "73F6FF" },
	raptor = { "71CC41", "106957", "FFF449" },
	salamander = { "41285F", "FB4239", "FFBD23" },
	nebula = { "474ACA", "942ADB", "55FFFF" },
	hologato = { "372559", "FF319A", "32FFFF" },
	boltpup = { "DAEEFF", "254783", "FFA91F" },
	martian = { "9CE84A", "4A2CA6", "FF62D1" },
	eternal = { "FFF7EB", "73BDE7", "FFF486" },
}
for id, palette in palettes do
	local parts: { Piece } = {}
	models["hatch_" .. id] = parts
	local main, deep, light = "Paint:" .. palette[1], "Paint:" .. palette[2], "Neon:" .. palette[3]
	local function piece(
		color: string,
		x: number,
		y: number,
		z: number,
		w: number,
		h: number,
		d: number,
		rz: number?,
		rx: number?,
		motion: Motion?,
		shape: string?
	)
		table.insert(parts, { color, x, y, z, w, h, d, motion, rz or 0, rx or 0, shape or "oval" })
	end
	local function swing(x: number, y: number, z: number, amount: number, speed: number): Motion
		return { { "swing", 0, 0, 1, x, y, z, amount, speed, 0 } }
	end
	local wag: Motion = { { "swing", 0, 1, 0, 0, 1, -0.7, 0.32, 0.82, 0 } }
	if id == "mammoth" then
		wag = swing(0, 1.69, 1.34, 0.28, 0.66)
	end
	local bird = id == "parrot" or id == "raven" or id == "eternal"
	local swimmer = id == "nebula" or id == "seahorse" or id == "martian"
	local long = id == "raptor" or id == "salamander"
	local headY = if id == "eternal" then 2.3 elseif long then 1.48 elseif id == "nebula" then 1.46 else 1.8
	local faceZ = if long then 1.05 elseif bird then 0.57 elseif id == "nebula" then 0.52 else 0.42
	local width = if id == "nebula" then 2.75 elseif id == "eternal" then 1.46 elseif id == "mammoth" then 2.48 else 2.08
	local function head(color: string, x: number, y: number, z: number, w: number, h: number, d: number, angle: number?)
		piece(color, x * width, headY + y, faceZ + z, w, h, d, angle)
	end
	if id == "eternal" then
		piece(main, 0, 1.52, 0.64, 0.65, 1.91, 0.73, 0, 16)
	elseif id == "seahorse" then
		piece(main, 0, 1.13, 0, 1.23, 1.84, 1.17, 0, 19)
	elseif id == "nebula" then
		piece(main, 0, 1.31, -0.42, 2.38, 1.62, 3.05, 0, -12)
	else
		piece(main, 0, 1, -0.29, if bird then 1.65 else 1.88, 1.57, if long then 2.74 else 2.12)
	end
	piece(cream, 0, 0.91, if long then 0.54 else 0.21, if id == "seahorse" then 0.87 else 1.32, 1.27, 1.14)
	head(main, 0, 0, 0, width, if id == "eternal" then 1.39 else 1.81, 1.84)
	for _, s in { -1, 1 } do
		local wing = swing(s * 0.69, 1.36, -0.21, s * 0.39, 1.35)
		if not swimmer then
			local paw = if bird then gold elseif id == "mammoth" then deep else main
			piece(paw, s * 0.54, 0.32, if long then 0.74 else 0.28, 0.68, 0.64, 0.91)
			if not bird then
				piece(deep, s * 0.61, 0.32, -0.87, 0.69, 0.64, 0.85)
			end
		end
		if id == "dragonet" then
			-- Membrana a tre lobi e nervature luminose.
			for i = 0, 2 do
				piece(deep, s * (1.13 + 0.39 * i), 1.48 - 0.12 * i, -0.6, 0.89, 1.44, 0.32, -s * (26 + i * 7), 0, wing)
				piece(main, s * (1.23 + 0.36 * i), 1.54 - 0.1 * i, -0.43, 0.14, 1.52, 0.17, -s * (23 + i * 5), 0, wing)
			end
			piece(light, s * 1.65, 2.06, -0.44, 2, 0.15, 0.19, s * 12, 0, wing)
			piece(gold, s * 2.56, 2.24, -0.44, 0.24, 0.31, 0.23, 0, 0, wing)
		elseif bird then
			-- Ali a ventaglio con due file di remiganti.
			for i = 0, 3 do
				piece(
					if i == 3 then light elseif i % 2 == 0 then main else deep,
					s * (1.16 + i * 0.18),
					if id == "raven"
						then 1.31 + i * 0.09
						elseif id == "eternal" then 1.28 + i * 0.32
						else 1.12 + i * 0.22,
					-0.41 - i * 0.15,
					0.48,
					if id == "raven" then 2.24 - i * 0.15 else 1.54 - i * 0.09,
					0.53,
					-s * (65 - i * 10),
					-20,
					wing
				)
			end
			piece(gold, s * 1.03, 1.37, -0.14, 0.42, 0.49, 0.33, 0, 0, wing)
		end
		if id == "raven" then
			head(gold, s * 0.192, 0.3, 0.808, 0.64, 0.105, 0.116, s * 19)
			head(deep, s * 0.327, 0.565, -0.26, 0.39, 1.43, 0.41, -s * 38)
		elseif id == "parrot" then
			head(cream, s * 0.197, 0, 0.701, 0.78, 0.85, 0.39)
			head(gold, s * 0.295, -0.24, 0.879, 0.23, 0.083, 0.05, s * 15)
		elseif id == "eternal" then
			head(gold, s * 0.195, 0.42, 0.71, 0.129, 0.73, 0.11, -s * 41)
		elseif id == "ticktock" then
			local ear = swing(s * 0.73, 2.24, 0.23, s * 0.12, 0.91)
			piece(deep, s * 1.01, 2.48, 0.21, 1.08, 1.08, 0.41, 0, 0, ear)
			piece(gold, s * 1.01, 2.48, 0.37, 0.87, 0.87, 0.16, 0, 0, ear)
			piece(ink, s * 1.01, 2.48, 0.44, 0.69, 0.69, 0.12, 0, 0, ear)
			piece(light, s * 1.01, 2.6, 0.52, 0.064, 0.33, 0.06, s * 25, 0, ear)
			piece(white, s * 1.09, 2.48, 0.52, 0.23, 0.06, 0.06, 0, 0, ear)
		elseif id == "kitsune" or id == "hologato" then
			head(deep, s * 0.37, 0.68, -0.08, 0.63, 1.19, 0.56, -s * 19)
			head(if id == "kitsune" then cream else light, s * 0.37, 0.71, 0.12, 0.33, 0.77, 0.24, -s * 19)
			for i = 0, 1 do
				head(light, s * 0.394, -0.31 + i * 0.14, 0.5, 0.34, 0.065, 0.09, s * 18)
			end
		elseif id == "dragonet" or id == "raptor" then
			head(gold, s * 0.33, 0.72, -0.16, 0.36, 1.13, 0.37, -s * 28)
			head(light, s * 0.435, 1.09, -0.16, 0.211, 0.39, 0.22, -s * 28)
			head(deep, s * 0.4, 0.26, -0.38, 0.54, 0.73, 0.69, -s * 44)
		elseif id == "scarab" then
			piece(deep, s * 0.85, 1.62, -0.51, 0.91, 2.5, 1.31, -s * 28, -31, wing)
			piece(light, s * 1.19, 1.93, -0.02, 0.16, 1.56, 0.19, -s * 28, -31, wing)
			for i = 0, 2 do
				piece(gold, s * 1.06, 0.57, 0.27 - i * 0.62, 0.32, 1.13, 0.31, s * 43)
			end
		elseif id == "seahorse" then
			for i = 0, 2 do
				piece(
					if i == 1 then light else deep,
					s * 0.81,
					1.03 + i * 0.29,
					-0.34,
					0.27,
					1.15,
					0.62,
					-s * (70 - i * 21),
					-26,
					wing
				)
			end
		elseif id == "mammoth" then
			head(deep, s * 0.49, -0.13, -0.41, 1.11, 1.68, 0.64, -s * 16)
			head(cream, s * 0.235, -0.74, 0.81, 0.33, 1.21, 0.38, -s * 28)
			head(cream, s * 0.36, -0.92, 0.81, 0.23, 0.71, 0.27, s * 18)
		elseif id == "salamander" then
			for i = 0, 2 do
				local gill = swing(s * 0.79, 1.58, 0.98, s * 0.14, 1.2)
				piece(deep, s * 1.14, 1.46 + i * 0.34, 0.93, 0.35, 1.03, 0.39, -s * (104 - i * 29), 0, gill)
				piece(light, s * 1.43, 1.38 + i * 0.48, 0.96, 0.26, 0.38, 0.28, -s * (104 - i * 29), 0, gill)
			end
		elseif id == "nebula" then
			piece(deep, s * 1.38, 0.98, -0.27, 0.53, 1.84, 0.76, s * 63, -19, wing)
			piece(light, s * 0.64, 2.03, -1.89, 1.83, 0.41, 0.83, s * 27, 0, wag)
			for i = 0, 2 do
				head(light, s * (0.28 + i * 0.056), 0.29 - i * 0.16, 0.66 - i * 0.09, 0.11, 0.11, 0.11)
			end
		elseif id == "boltpup" then
			piece(deep, s * 1.09, 1.62, 0.26, 0.52, 1.59, 0.77, s * 14, 0, wing)
			piece(gold, s * 1.04, 1.97, 0.64, 0.45, 0.45, 0.14, 0, 0, wing)
			head(deep, s * 0.17, 0.01, 0.67, 1, 1, 0.43)
		elseif id == "martian" then
			local antenna = swing(s * 0.49, 2.3, 0.27, s * 0.21, 0.83)
			piece(deep, s * 0.66, 2.55, 0.27, 0.12, 1.04, 0.12, -s * 24, 0, antenna)
			piece(light, s * 0.85, 2.96, 0.27, 0.39, 0.39, 0.39, 0, 0, antenna)
			piece(main, s * 1.14, 1.07, 0, 0.55, 0.44, 0.49, 0, 0, wing)
		end
		-- Occhi di smalto con iride e punto luce.
		head(ink, s * 0.196, 0.012, 0.825, 0.44, 0.57, 0.215, -s * 7)
		head(light, s * 0.196, -0.125, 0.908, 0.29, 0.19, 0.075)
		head(white, s * 0.196 - 0.043, 0.12, 0.929, 0.147, 0.162, 0.065)
	end
	if bird then
		head(if id == "raven" then deep else gold, 0, -0.245, 0.97, 0.61, 0.41, 0.79)
		head(if id == "raven" then ink else deep, 0, -0.38, 0.99, 0.43, 0.23, 0.55)
		for i = -1, 1 do
			head(if i == 0 then gold else deep, i * 0.093, 0.79, -0.08, 0.24, 0.71, 0.34, -i * 29)
		end
	elseif id == "mammoth" then
		for i = 0, 5 do
			piece(
				if i == 5 then deep else main,
				0,
				1.69 - i * 0.19,
				1.34 + 0.023 * i * i,
				0.52 - i * 0.022,
				0.46,
				0.49,
				0,
				0,
				wag
			)
		end
		for i = -2, 2 do
			head(deep, i * 0.12, 0.62, 0.47, 0.44, 0.72, 0.36, i * 14)
		end
	elseif id == "seahorse" then
		head(main, 0, -0.23, 1, 0.61, 0.5, 0.99)
		head(deep, 0, -0.23, 1.43, 0.46, 0.39, 0.16)
		for i = 0, 7 do
			local a = i * 0.68
			piece(
				if i % 2 == 0 then deep else main,
				0,
				0.59 - 0.39 * math.sin(a),
				-0.84 + 0.53 * math.cos(a),
				0.49 - i * 0.03,
				0.43,
				0.46,
				0,
				0,
				wag
			)
		end
	elseif long then
		head(if id == "raptor" then cream else deep, 0, -0.34, 0.8, 1.46, 0.63, 1.04)
		for _, s in { -1, 1 } do
			head(ink, s * 0.13, -0.24, 1.262, 0.12, 0.085, 0.068)
		end
	elseif id == "nebula" or id == "martian" then
		for i = -1, 1 do
			head(ink, i * 0.061, -0.29 + 0.045 * math.abs(i), 0.868, 0.23, 0.069, 0.075, i * 23)
		end
	else
		for _, s in { -1, 1 } do
			head(cream, s * 0.087, -0.29, 0.879, 0.49, 0.39, 0.27)
		end
		head(ink, 0, -0.188, 1.024, 0.29, 0.18, 0.14)
	end
	if id == "kitsune" then
		for i = -2, 2 do
			piece(deep, i * 0.48, 1.49, -1.23, 0.66, 2.39, 0.76, -i * 26, -16, wag)
			piece(
				cream,
				i * 0.48 + math.sin(math.rad(i * 26)) * 0.93,
				1.49 + math.cos(math.rad(i * 26)) * 0.93,
				-1.49,
				0.53,
				0.76,
				0.62,
				-i * 26,
				-16,
				wag
			)
		end
	elseif long or id == "dragonet" or id == "hologato" or id == "boltpup" or id == "ticktock" then
		for i = 0, 5 do
			local y = 1 + 0.046 * i * i
			piece(
				if i == 5 then light elseif i % 2 == 0 then main else deep,
				0,
				y,
				-1.11 - i * 0.234,
				0.74 - i * 0.078,
				0.77 - i * 0.067,
				0.76 - i * 0.041,
				0,
				0,
				wag
			)
			if long and i < 5 then
				piece(light, 0, y + 0.34, -1.11 - i * 0.234, 0.23, 0.59, 0.32, 0, -26, wag)
			end
		end
	elseif id == "martian" then
		piece(deep, 0, 0.61, -0.12, 2.93, 0.48, 2.31)
		piece(light, 0, 0.61, -0.12, 3, 0.14, 2.4)
	elseif id == "scarab" then
		head(gold, 0, 0.59, 0.76, 0.21, 1.19, 0.21)
		for _, s in { -1, 1 } do
			head(gold, s * 0.102, 0.97, 0.76, 0.18, 0.69, 0.21, -s * 49)
		end
	end
	-- Castone del reperto, con una gemma sulla fronte.
	if long or id == "nebula" or id == "seahorse" then
		for _, s in { -1, 1 } do
			piece(light, s * 0.43, 2.65, 0, 0.12, 0.43, 0.12, s * 22, 0, { { "bob", 0, 1, 0, 0, 0, 0, 0.09, 0.75, 0 } })
		end
	end
	head(gold, 0, 0.47, 0.773, 0.294, 0.294, 0.098, 45)
	head(light, 0, 0.47, 0.833, 0.164, 0.164, 0.063, 45)
	piece(gold, 0, 2.99, 0, 1.39, 0.18, 1.39, 0, 0, nil, "disc")
	piece(light, 0, 3.1, 0, 1.17, 0.085, 1.17, 0, 0, nil, "disc")
end
return models
