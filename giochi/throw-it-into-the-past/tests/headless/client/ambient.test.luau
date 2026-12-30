-- La mappa viva (Ambient): si muove, risponde a chi passa, sta nei limiti di lavoro/VIVO.md su PC, col tocco e con la grafica leggera,
-- non fa niente quando si è lontani e non cresce col tempo. Il simulatore è lentissimo a far passare il tempo: qui i fotogrammi si
-- danno a mano, con un orologio finto. I millisecondi veri non si misurano in questa prova: os.clock qui non scorre durante i calcoli.
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
require("./quick")
task.wait(1)

local function client(code, ...)
	return headless.client(a, [[
		local Client = game.Players.LocalPlayer.PlayerScripts.Client
		local Ambient, Alive, Sound = require(Client.Ambient), require(Client.Alive), require(Client.Sound)
		local Hud, Visit = require(Client.Hud), require(Client.Visit)
		local camera, T = workspace.CurrentCamera, _G.T
		]] .. code, ...)
end

client([[
	local T = { now = os.clock(), move = Alive.move, near = Alive.near, chosen = Alive.chosen, step = Alive.step, entries = {}, eye = CFrame.identity }
	_G.T = T
	Alive.near, Alive.chosen, Alive.step = nil, nil, nil -- da qui il tempo lo dà la prova
	camera.CameraType = Enum.CameraType.Scriptable
	local count = 0
	Alive.move = function(part, place)
		assert(place == place, "posizione non valida")
		count += 1
		T.kinds[part.Name] = true
		T.move(part, place)
	end
	local names = { tree = true, pine = true, lamp = true, festoon = true, banner = true, tent_flags = true, stall = true, clocktower = true, fountain = true }
	for _, model in workspace.Map:GetDescendants() do
		if model:IsA("Model") and names[model.Name] then
			table.insert(T.entries, Alive.entry(model))
		end
	end
	function T.reset()
		T.most, T.motes, T.voices, T.kinds = 0, 0, 0, {}
	end
	T.reset()
	function T.watch(at, from)
		T.eye = CFrame.lookAt(at + (from or Vector3.new(0, 9, 15)), at)
	end
	-- I letti accesi davvero. I suoni brevi li conta Ambient: con l'orologio finto qui non finirebbero mai.
	function T.playing()
		local on = 0
		for _, root in { workspace.Terrain, game.SoundService, workspace.Map.Rift } do
			for _, sound in root:GetDescendants() do
				if sound:IsA("Sound") and sound.Looped and string.sub(sound.Name, 1, 7) == "Ambient" and sound.Playing then on += 1 end
			end
		end
		return on
	end
	-- Mezzo secondo di gioco alla volta: la scelta di Alive, poi i fotogrammi.
	function T.play(seconds, rate, each)
		for _ = 1, math.round(seconds * 2) do
			if not Alive.light then
				for _, entry in T.entries do
					local far = (entry.model:GetPivot().Position - T.eye.Position).Magnitude
					if far < 95 then T.near(entry, far) end
				end
			end
			T.chosen(T.eye, T.now)
			Alive.flush()
			for _ = 1, rate / 2 do
				T.now += 1 / rate
				if each then each(T.now) end
				count = 0
				T.step(T.now, 1 / rate)
				Alive.flush()
				T.most, T.motes = math.max(T.most, count), math.max(T.motes, Ambient.motes())
			end
			T.voices = math.max(T.voices, Ambient.voices(), T.playing())
		end
	end
	function T.put(who, at)
		who.Character:PivotTo(CFrame.new(at + Vector3.new(0, 3, 0)))
	end
	-- Tutti di corsa in tondo, con i salti.
	function T.run(center, seconds, rate)
		T.play(seconds, rate or 30, function(now)
			for index, who in game.Players:GetPlayers() do
				local angle = now * 1.6 + index * 1.1
				local up = if now % 2 < 0.5 then math.sin(now % 2 * 2 * math.pi) * 7 else 0
				T.put(who, center + Vector3.new(math.sin(angle) * (9 + index), up, math.cos(angle) * (9 + index)))
			end
		end)
	end
	Sound.wild.id = 1
	for _, info in Sound.beds do info[1] = 1 end
]])
local between = CFrame.Angles(0, 5.5 * math.pi / 3, 0) -- lo spiazzo della fontana
local spot = between * Vector3.new(-27, 0, 96)
local function read()
	return client("return { most = T.most, motes = T.motes, voices = T.voices, kinds = T.kinds }")
end

-- PC
client([[T.watch(...) T.run(..., 20)]], spot)
local pc = read()
assert(pc.most > 20 and pc.most <= 60, `pezzi su PC: {pc.most}`)
assert(pc.motes > 0 and pc.motes <= 60, `particelle su PC: {pc.motes}`)
assert(pc.voices > 1 and pc.voices <= 6, `suoni su PC: {pc.voices}`)
assert(pc.kinds.Tuft and pc.kinds.Butterfly and pc.kinds.Bird, "manca qualcuno")
print("PC", pc.most, pc.motes, pc.voices)

-- i dettagli non toccano la fisica
assert(
	client([[
	for _, part in workspace.Ambient:GetDescendants() do
		if part:IsA("BasePart") and (part.CanCollide or part.CanTouch or part.CanQuery or part.CastShadow or not part.Anchored) then
			return false
		end
	end
	return workspace.GlobalWind.Magnitude > 0
]]),
	"un dettaglio ha collisioni o ombra, o non c'è vento"
)

-- l'erba si scosta dalla parte opposta a chi passa, anche se è un altro giocatore, e poi torna su
local lean, back = unpack(client(
	[[
	local spot = ...
	local other = game.Players:GetPlayers()[2]
	T.put(game.Players.LocalPlayer, spot + Vector3.new(0, 0, 60))
	T.put(other, spot + Vector3.new(60, 0, 0))
	T.play(2, 30)
	local tuft, best = nil, 1e9
	for _, part in workspace.Ambient:GetChildren() do
		local far = (part.Position - spot).Magnitude
		if part.Name == "Tuft" and far < best then tuft, best = part, far end
	end
	local at = tuft.Position * Vector3.new(1, 0, 1)
	T.watch(at)
	T.put(other, at + Vector3.new(1.4, 0, 0))
	T.play(2, 30)
	local lean = (tuft.CFrame.Position - at).X
	T.put(other, at + Vector3.new(60, 0, 0))
	T.play(3, 30)
	return { lean, (tuft.CFrame.Position - at).X }
]],
	spot
))
assert(lean < -0.12, `l'erba non si scosta: {lean}`)
assert(math.abs(back) < 0.12, `l'erba resta giù: {back}`)

-- un lampione sfiorato oscilla
local tilt = client(
	[[
	local lamp, best = nil, 1e9
	for _, entry in T.entries do
		local far = (entry.model:GetPivot().Position - ...).Magnitude
		if entry.model.Name == "lamp" and far < best then lamp, best = entry.model, far end
	end
	T.lamp, T.home = lamp:FindFirstChild("lamp_4"), {}
	local at = lamp:GetPivot().Position
	T.watch(at, Vector3.new(0, 14, 24))
	T.play(2, 30)
	local other, tilt = game.Players:GetPlayers()[2], 0
	T.put(other, at + Vector3.new(1.8, 0, 0))
	T.play(1, 30, function()
		tilt = math.max(tilt, math.acos(math.clamp(T.lamp.CFrame.UpVector.Y, -1, 1)))
	end)
	T.put(other, at + Vector3.new(60, 0, 0))
	T.play(4, 30)
	return tilt
]],
	spot
)
assert(tilt > 0.015, `il lampione non oscilla: {tilt}`)

-- la torre toccata dondola, gli uccelli scappano da chi corre: con meno movimento restano dove sono e non ci sono folate
local rock = client([[
	local tower
	for _, entry in T.entries do
		if entry.model.Name == "clocktower" then tower = entry.model end
	end
	local at, roof, rock = tower:GetPivot().Position, tower:FindFirstChild("clocktower_8"), 0
	local rest = roof.CFrame
	T.watch(at, at.Unit * -40 + Vector3.new(0, 20, 0))
	T.play(1, 30)
	T.put(game.Players:GetPlayers()[2], at - at.Unit * 8.5)
	T.play(1, 30, function() rock = math.max(rock, (roof.CFrame.Position - rest.Position).Magnitude) end)
	return rock
]])
assert(rock > 0.3, `la torre non risponde: {rock}`)
local function scare()
	return client(
		[[
		T.watch(...)
		local other = game.Players:GetPlayers()[2]
		T.put(other, ... + Vector3.new(80, 0, 0))
		T.play(8, 30)
		local birds, high = {}, 0
		for _, part in workspace.Ambient:GetChildren() do
			if part.Name == "Bird" and part.Position.Y > -5 then table.insert(birds, part) end
		end
		if #birds == 0 then return -1 end
		table.sort(birds, function(x, y) return (x.Position - T.eye.Position).Magnitude < (y.Position - T.eye.Position).Magnitude end)
		local at = birds[1].Position * Vector3.new(1, 0, 1)
		T.play(3, 30, function(now)
			T.put(other, at + Vector3.new(math.sin(now * 3) * 3, 0, 3))
			high = math.max(high, birds[1].Position.Y)
		end)
		return high
	]],
		spot
	)
end
local high = scare()
assert(high > 8, `gli uccelli non scappano: {high}`)
headless.guiSettings(a, { ReducedMotionEnabled = true })
client("T.play(20, 5)")
high = scare()
assert(high < 5, `con meno movimento gli uccelli volano via: {high}`)
headless.guiSettings(a, { ReducedMotionEnabled = false })

-- i pesci si raccolgono dove si guarda
local fountain = between * Vector3.new(0, 0, 96)
local fish = client(
	[[
	T.watch(... + Vector3.new(0, 3, 7.5), Vector3.new(0, 9, 12))
	T.play(9, 30)
	local sum, count = Vector3.zero, 0
	for _, part in workspace.Ambient:GetChildren() do
		if part.Name == "Fish" then sum += part.Position - ... count += 1 end
	end
	return sum / count
]],
	fountain
)
assert(fish.Z > 3 and math.abs(fish.Y - 3.6) < 1, `i pesci non arrivano: {fish}`)

-- quando un altro lancia davvero, una folata piega l'erba verso di lui; chi vuole meno movimento non la vede
client([[T.watch(...) T.put(game.Players:GetPlayers()[2], ... + Vector3.new(0, 0, 20)) T.play(1, 30)]], spot)
headless.client(b, [[require(game.ReplicatedStorage.Shared.Net).Throw:FireServer(workspace:GetServerTimeNow(), false)]])
task.wait(1.5)
assert(client("return Ambient.gusts") == 1, "nessuna folata")
client("T.reset() T.play(2, 30)")
assert(read().most <= 60, "troppi pezzi nella folata")

-- le creature ferme del recinto si voltano verso chi passa
do
	local Config, Rules, Hall = require(rs.Shared.Config), require(rs.Shared.Rules), require(rs.Shared.Hall)
	local index = 1
	while workspace.Map[`Plot{index}`]:GetAttribute("Owner") ~= a.UserId do
		index += 1
	end
	local plot, origin = workspace.Map[`Plot{index}`], Hall.origin(index)
	local key = Rules.key(Config.objects[1].id, Config.eras[1].id)
	plot.Finds:SetAttribute(key, Hall.write({ size = 1, mark = 1, copies = 1 }))
	plot.Pen:SetAttribute("Keys", key)
	client("camera.CFrame = ...", origin * CFrame.new(0, 30, 60) * CFrame.Angles(-0.6, 0, 0))
	task.wait(1)
	local facing = -1
	for _ = 1, 20 do
		facing = math.max(
			facing,
			client(
				[[
			local _, model = next(workspace.Map[...].Creatures:GetChildren())
			if not model then return -1 end
			local pivot = model:GetPivot()
			T.ask = T.ask or pivot.Position - pivot.LookVector * -9 -- alle sue spalle (guarda +Z)
			require(Client.Pen).notice(T.ask)
			local to = (T.ask - pivot.Position) * Vector3.new(1, 0, 1)
			return -(pivot.LookVector * Vector3.new(1, 0, 1)).Unit:Dot(to.Unit)
		]],
				plot.Name
			)
		)
		if facing > 0.9 then
			break
		end
		task.wait(0.5)
	end
	assert(facing > 0.9, `nessuna creatura si volta: {facing}`)
end

-- lontano, in viaggio o sotto terra: zero
for name, at in
	{
		viaggio = Vector3.new(0, 2600, 0),
		["sotto terra"] = Vector3.new(0, -40, 200),
		lontano = Vector3.new(900, 20, 0),
	}
do
	client("T.watch(...) T.play(1, 30) T.reset() T.play(3, 30)", at)
	local far = read()
	assert(far.most == 0 and far.motes == 0, `{name}: si muovono {far.most} pezzi, {far.motes} particelle`)
end

-- durante il lancio si tace, poi si riprende
client([[T.watch(...) Hud.setMode("show") T.play(1, 30)]], spot)
task.wait(0.6)
assert(client("T.play(1, 30) return Ambient.voices()") == 0, "si sente l'ambiente durante il lancio")
assert(client([[Hud.setMode("home") T.play(1, 30) return Ambient.voices()]]) > 0, "l'ambiente non torna")

-- tocco
client([[
	local input = game:GetService("UserInputService")
	input.TouchEnabled, input.KeyboardEnabled = true, false
	Alive.quality(true) Alive.quality(false)
]])
client("T.play(1, 30)")
task.wait(0.6) -- i letti di troppo si spengono
client("T.play(1, 30) T.reset() T.run(..., 20)", spot)
local phone = read()
assert(phone.most > 8 and phone.most <= 24, `pezzi col tocco: {phone.most}`)
assert(
	phone.motes <= 24 and phone.voices <= 3 and phone.voices > 0,
	`tocco: {phone.motes} particelle, {phone.voices} suoni`
)
print("tocco", phone.most, phone.motes, phone.voices)

-- grafica leggera accesa mentre si gioca: tutto tolto e fermo dov'era, restano i suoni
client("Alive.quality(true) T.play(1, 30) T.reset() T.run(..., 5)", spot)
local light = read()
assert(
	light.most == 0 and light.motes == 0 and light.voices > 0,
	`leggera: {light.most} pezzi, {light.motes} particelle`
)
assert(
	client([[
	for _, item in workspace.Terrain:GetChildren() do
		if item.Name == "AmbientPuff" then return false end
	end
	return workspace:FindFirstChild("Ambient") == nil and workspace.GlobalWind.Magnitude == 0
]]),
	"la grafica leggera lascia qualcosa"
)
assert(client("return T.lamp.CFrame.UpVector.Y") > 0.99999, "un arredo resta storto")
print("leggera", light.most, light.motes, light.voices)

-- entrare e uscire da un'epoca, accendere e spegnere, cinque minuti di gioco: gli oggetti non crescono
client([[
	local input = game:GetService("UserInputService")
	input.TouchEnabled, input.KeyboardEnabled = false, true
	Alive.quality(false)
	require(game.ReplicatedStorage.Shared.Rules).landOpen = function() return true end
	require(Client.Trip).run = function() end
	-- il viaggio qui si salta: conta solo ciò che resta
	require(Client.Effects).animate = function(seconds, frame) frame(0, 0) frame(1, seconds) end
]])
client("T.run(..., 30, 10)", spot)
local function mine()
	return client([[
		local count = #workspace.Ambient:GetDescendants()
		for _, root in { workspace.Terrain, game.SoundService, workspace.Map.Rift } do
			for _, item in root:GetDescendants() do
				count += if string.sub(item.Name, 1, 7) == "Ambient" or item.Parent.Name == "AmbientPuff" then 1 else 0
			end
		end
		return count
	]])
end
local before = mine()
for era = 2, 3 do
	client("Visit.go(...)", era)
	assert(client("return Visit.at") == era, "mai arrivati")
	local center = require(rs.Shared.Lands).center(era)
	client("T.watch(...) T.play(1, 30)", (center * CFrame.new(0, 0, 90)).Position)
	task.wait(0.6)
	client("T.play(1, 30) T.reset() T.run(..., 5)", (center * CFrame.new(0, 0, 90)).Position)
	local land = read()
	assert(land.most > 4 and land.most <= 60 and land.kinds.Tuft, `epoca: {land.most} pezzi`)
	assert(
		land.voices > 0 and client([[return game.SoundService:FindFirstChild("Ambient_plaza") == nil]]),
		"letto sbagliato"
	)
	client("Visit.leave()")
	assert(client("return Visit.at") == nil, "non si torna")
	client("for _ = 1, 3 do Alive.quality(true) Alive.quality(false) end T.watch(...) T.play(1, 30)", spot)
	task.wait(0.6)
end
client("T.play(1, 30) T.reset() T.run(..., 300, 10)", spot)
local after, long = mine(), read()
assert(after <= before + 8, `gli oggetti crescono: {before} -> {after}`) -- i suoni brevi occupano fino a sei posti
assert(
	long.most <= 60 and long.motes <= 60 and long.voices <= 6,
	`limiti superati: {long.most}, {long.motes}, {long.voices}`
)
print("oggetti dopo cinque minuti", before, after)

-- chi rinasce o se ne va non lascia niente in sospeso
a:LoadCharacter()
headless.leave(b)
task.wait(1)
client("T.reset() T.run(..., 3)", spot)
assert(read().most > 0, "dopo la rinascita non si muove più niente")
print("mappa viva ok")
