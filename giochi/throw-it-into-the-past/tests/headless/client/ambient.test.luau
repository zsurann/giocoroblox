-- La mappa viva (Ambient): si muove, risponde a chi passa, sta nei limiti di lavoro/VIVO.md su PC, col tocco e con la grafica leggera,
-- non fa niente quando si è lontani e non cresce col tempo. L'orologio qui è simulato: i millisecondi veri non si misurano in questa prova.
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
require("./quick")
task.wait(2)

local function client(code, ...)
	return headless.client(a, [[
		local Client = game.Players.LocalPlayer.PlayerScripts.Client
		local Ambient, Alive, Sound = require(Client.Ambient), require(Client.Alive), require(Client.Sound)
		local Hud, Visit = require(Client.Hud), require(Client.Visit)
		local camera, character = workspace.CurrentCamera, game.Players.LocalPlayer.Character
		]] .. code, ...)
end

-- Conta i pezzi mossi davvero a ogni fotogramma, le particelle e i suoni accesi.
client([[
	_G.most, _G.frames, _G.motes, _G.voices, _G.last, _G.kinds = 0, 0, 0, 0, 0, {}
	local count = 0
	local move, step = Alive.move, Alive.step
	Alive.move = function(part, place)
		assert(place == place, "posizione non valida")
		count += 1
		_G.kinds[part.Name] = true
		move(part, place)
	end
	Alive.step = function(now, delta)
		count = 0
		step(now, delta)
		_G.last = count
		_G.most, _G.frames = math.max(_G.most, count), _G.frames + 1
		_G.motes = math.max(_G.motes, Ambient.motes())
		local on = 0
		for _, root in { workspace.Terrain, game.SoundService, workspace.Map.Rift } do
			for _, sound in root:GetDescendants() do
				if sound:IsA("Sound") and string.sub(sound.Name, 1, 7) == "Ambient" and sound.Playing then
					on += 1
				end
			end
		end
		_G.voices = math.max(_G.voices, on, Ambient.voices())
	end
	Sound.wild.id = 1
	for _, info in Sound.beds do info[1] = 1 end
]])
local function reset()
	client("_G.most, _G.frames, _G.motes, _G.voices, _G.kinds = 0, 0, 0, 0, {}")
end
local function read()
	return client("return { most = _G.most, last = _G.last, motes = _G.motes, voices = _G.voices, kinds = _G.kinds }")
end
-- La camera guarda `at` da dietro, da una quindicina di stud.
local function watch(at, from)
	client(
		[[local at, from = ... camera.CameraType = Enum.CameraType.Scriptable camera.CFrame = CFrame.lookAt(at + from, at)]],
		at,
		from or Vector3.new(0, 9, 15)
	)
end
local function put(player, at)
	player.Character:PivotTo(CFrame.new(at + Vector3.new(0, 3, 0)))
end
-- Di corsa in tondo, con i salti: `who` sono i personaggi, tutti insieme.
local function run(who, center, seconds)
	for tick = 1, seconds * 10 do
		for index, player in who do
			local angle = tick * 0.16 + index * 1.1
			local up = if tick % 20 < 4 then math.sin(tick % 20 / 4 * math.pi) * 7 else 0
			put(player, center + Vector3.new(math.sin(angle) * (9 + index), up, math.cos(angle) * (9 + index)))
		end
		task.wait(0.1)
	end
end
local between = CFrame.Angles(0, 5.5 * math.pi / 3, 0) -- lo spiazzo della fontana
local spot = between * Vector3.new(-27, 0, 96)
local crowd = { a, b }

-- PC
watch(spot)
put(a, spot)
put(b, spot + Vector3.new(4, 0, 0))
task.wait(3)
reset()
run(crowd, spot, 20)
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
put(a, spot + Vector3.new(0, 0, 40))
task.wait(2)
local tuft = client(
	[[
	local near, best = nil, 1e9
	for _, part in workspace.Ambient:GetChildren() do
		local far = (part.Position - ...).Magnitude
		if part.Name == "Tuft" and far < best then near, best = part, far end
	end
	_G.tuft = near
	return near.Position
]],
	spot
)
watch(tuft)
put(b, tuft * Vector3.new(1, 0, 1) + Vector3.new(1.4, 0, 0))
task.wait(1.6)
local lean = client("return _G.tuft.CFrame.UpVector")
assert(lean.X < -0.3, `l'erba non si scosta: {lean}`)
put(b, tuft + Vector3.new(60, 0, 0))
task.wait(2.5)
assert(client("return _G.tuft.CFrame.UpVector.Y") > 0.95, "l'erba resta giù")

-- un lampione sfiorato oscilla e poi torna fermo dov'era
local lamp = client(
	[[
	local best, near = 1e9, nil
	for _, model in workspace.Map:GetChildren() do
		if model.Name == "lamp" then
			local far = (model:GetPivot().Position - ...).Magnitude
			if far < best then near, best = model, far end
		end
	end
	_G.lamp, _G.home = near, {}
	return near:GetPivot().Position
]],
	spot
)
watch(lamp, Vector3.new(0, 14, 24))
task.wait(1.2)
put(b, lamp + Vector3.new(1.8, 0, 0))
local tilt = 0
for _ = 1, 10 do
	task.wait(0.1)
	tilt = math.max(
		tilt,
		client([[
		local part = _G.lamp:FindFirstChild("lamp_4")
		return math.acos(math.clamp(part.CFrame.UpVector:Dot(Vector3.yAxis), -1, 1))
	]])
	)
end
assert(tilt > 0.012, `il lampione non oscilla: {tilt}`)

-- quando un altro lancia, una folata piega l'erba verso di lui
watch(spot)
put(b, spot + Vector3.new(0, 0, 20))
task.wait(1)
headless.client(b, [[require(game.ReplicatedStorage.Shared.Net).Throw:FireServer(workspace:GetServerTimeNow(), false)]])
task.wait(2)
assert(client("return Ambient.gusts") >= 1, "nessuna folata")

-- i pesci si raccolgono dove si guarda
local fountain = between * Vector3.new(0, 0, 96)
watch(fountain + Vector3.new(0, 3, 7.5), Vector3.new(0, 9, 12))
task.wait(9)
local fish = client(
	[[
	local sum, count = Vector3.zero, 0
	for _, part in workspace.Ambient:GetChildren() do
		if part.Name == "Fish" then sum += part.Position - ... count += 1 end
	end
	return sum / count
]],
	fountain
)
assert(fish.Z > 3 and math.abs(fish.Y - 3.6) < 1, `i pesci non arrivano: {fish}`)

-- lontano, in viaggio o sotto terra: zero
for name, at in
	{ viaggio = Vector3.new(0, 2600, 0), ["sotto terra"] = Vector3.new(0, -40, 200), lontano = Vector3.new(900, 20, 0) }
do
	watch(at)
	task.wait(1.2)
	reset()
	task.wait(2)
	local far = read()
	assert(far.most == 0, `{name}: si muovono {far.most} pezzi`)
end

-- durante il lancio si tace, poi si riprende
watch(spot)
client([[Hud.setMode("show")]])
task.wait(2)
assert(client("return Ambient.voices()") == 0, "si sente l'ambiente durante il lancio")
client([[Hud.setMode("home")]])
task.wait(3)
assert(client("return Ambient.voices()") > 0, "l'ambiente non torna")

-- tocco
client(
	[[game:GetService("UserInputService").TouchEnabled = true game:GetService("UserInputService").KeyboardEnabled = false Alive.quality(true) Alive.quality(false)]]
)
task.wait(3)
reset()
run(crowd, spot, 20)
local phone = read()
assert(phone.most > 8 and phone.most <= 24, `pezzi col tocco: {phone.most}`)
assert(
	phone.motes <= 24 and phone.voices <= 3 and phone.voices > 0,
	`tocco: {phone.motes} particelle, {phone.voices} suoni`
)
print("tocco", phone.most, phone.motes, phone.voices)

-- grafica leggera accesa mentre si gioca: tutto tolto e fermo dov'era, restano i suoni
client("Alive.quality(true)")
task.wait(1)
reset()
run(crowd, spot, 5)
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
assert(client([[return _G.lamp:FindFirstChild("lamp_4").CFrame.UpVector.Y]]) > 0.99999, "un arredo resta storto")
print("leggera", light.most, light.motes, light.voices)

-- entrare e uscire da un'epoca, accendere e spegnere, cinque minuti di gioco: gli oggetti non crescono
client([[
	game:GetService("UserInputService").TouchEnabled = false
	game:GetService("UserInputService").KeyboardEnabled = true
	Alive.quality(false)
	require(game.ReplicatedStorage.Shared.Rules).landOpen = function() return true end
]])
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
run(crowd, spot, 10)
local before = mine()
for era = 2, 3 do
	client(
		[[
		local Effects = require(Client.Effects)
		local animate = Effects.animate
		Effects.animate = function(seconds, frame) frame(0, 0) frame(1, seconds) end
		require(Client.Trip).run = function() end
		Visit.go(...)
		Effects.animate = animate
	]],
		era
	)
	assert(client("return Visit.at") == era, "mai arrivati")
	local center = require(rs.Shared.Lands).center(era)
	watch((center * CFrame.new(0, 0, 90)).Position)
	task.wait(3)
	reset()
	task.wait(3)
	local land = read()
	assert(land.most > 4 and land.most <= 60 and land.kinds.Tuft, `epoca: {land.most} pezzi`)
	assert(
		land.voices > 0 and client([[return game.SoundService:FindFirstChild("Ambient_plaza") == nil]]),
		"letto sbagliato"
	)
	client(
		[[local Effects = require(Client.Effects) local animate = Effects.animate Effects.animate = function(seconds, frame) frame(0, 0) frame(1, seconds) end Visit.leave() Effects.animate = animate]]
	)
	assert(client("return Visit.at") == nil, "non si torna")
	for _ = 1, 3 do
		client("Alive.quality(true) Alive.quality(false)")
	end
	watch(spot)
	task.wait(2)
end
reset()
for _ = 1, 10 do
	run(crowd, spot, 3)
	task.wait(27)
end
local after, long = mine(), read()
assert(after <= before + 8, `gli oggetti crescono: {before} -> {after}`) -- i suoni brevi arrivano fino a sei posti
assert(
	long.most <= 60 and long.motes <= 60 and long.voices <= 6,
	`limiti superati: {long.most}, {long.motes}, {long.voices}`
)
print("oggetti", before, after)

-- chi rinasce o se ne va non lascia niente in sospeso
a:LoadCharacter()
headless.leave(b)
task.wait(3)
reset()
task.wait(2)
assert(read().most > 0, "dopo la rinascita non si muove più niente")
print("mappa viva ok")
