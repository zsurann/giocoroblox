-- Gira dentro il simulatore (scoperta.sh mette CASE in testa): Cinematic.preview, un fotogramma ogni CASE[4] passi.
local N, WIDTH, HEIGHT, STEP, DEVICE = table.unpack(CASE)
local a = game:GetService("Players"):GetPlayers()[1]
headless.viewport = Vector2.new(WIDTH, HEIGHT)
if DEVICE ~= "pc" then
	headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
	pcall(headless.client, a, "game:GetService('UserInputService').PreferredInput = Enum.PreferredInput.Touch")
end
require("./ready")
task.wait(4) -- l inquadratura d ingresso deve finire prima del film
local function client(source, ...)
	return headless.client(
		a,
		"local client = game.Players.LocalPlayer.PlayerScripts.Client\nlocal shared = game.ReplicatedStorage.Shared\n"
			.. source,
		...
	)
end
print(client(
	[[
	local N = ...
	local Config, Rules = require(shared.Config), require(shared.Rules)
	local rank = math.min(Rules.grade(N), #Config.marks)
	local reveal = Rules.reveal(Rules.key("crown", Config.eras[7].id), 1, rank, true)
	local show = Rules.show(7, true, reveal, rank, 0, N)
	local Hud, Cinematic = require(client.Hud), require(client.Cinematic)
	Hud.setMode("show")
	_G.ids, _G.last, _G.next, _G.emits = {}, {}, 0, setmetatable({}, { __mode = "k" })
	task.spawn(function()
		_G.stage = os.clock()
		local ok, problem = pcall(Cinematic.preview, N)
		_G.problem = not ok and tostring(problem) or nil
		_G.over = true
	end)
	return string.format("INFO 1 su %d: grado %d, rarità di scena %d, rivelazione %s, apre %.1fs, nasce %.1fs, finisce %.1fs", N, show.grade, rank, reveal, show.open, show.born, show.reveal)
]],
	N
))
local GRAB = [[
	local HttpService = game:GetService("HttpService")
	local origin = Vector3.new(0, 4000, 2000)
	local lines, buffer, seen, lights, fx = {}, {}, {}, {}, {}
	local map = workspace:FindFirstChild("Map")
	local function id(thing)
		local n = _G.ids[thing]
		if not n then _G.next += 1 n = _G.next _G.ids[thing] = n end
		return n
	end
	local function xyz(v) v -= origin return { v.X, v.Y, v.Z } end
	local function colors(s) local out = {} for _, k in s.Keypoints do table.insert(out, { k.Time, k.Value.R, k.Value.G, k.Value.B }) end return out end
	local function numbers(s) local out = {} for _, k in s.Keypoints do table.insert(out, { k.Time, k.Value }) end return out end
	local function frame(at) return if at:IsA("Attachment") then at.WorldCFrame else at.CFrame end
	local function near(position) return (position - origin).Magnitude <= 260 end
	local all = {} -- la mappa è grande e non si disegna: non si scorre
	for _, child in workspace:GetChildren() do
		if child ~= map then
			table.insert(all, child)
			for _, d in child:GetDescendants() do table.insert(all, d) end
		end
	end
	for _, e in all do
		if e:IsA("Highlight") and e.Enabled then table.insert(lights, e) end
	end
	for _, p in all do
		if p:IsA("BasePart") then
			local model = p:FindFirstAncestorOfClass("Model")
			if p:IsA("Terrain") or p.Transparency >= 0.98 or not near(p.Position) or (model and model:FindFirstChildOfClass("Humanoid")) then continue end
			local n = id(p)
			seen[n] = true
			local c = { p.CFrame:GetComponents() }
			c[1] -= origin.X c[2] -= origin.Y c[3] -= origin.Z
			for i, v in c do c[i] = string.format(if i < 4 then "%.2f" else "%.3f", v) end
			local shape = if p:IsA("WedgePart") then "Wedge" elseif p:IsA("Part") then p.Shape.Name else "Mesh"
			local color = p.Color
			for _, h in lights do
				if p:IsDescendantOf(h.Adornee or h.Parent) then color = color:Lerp(h.FillColor, 1 - h.FillTransparency) end
			end
			local scene = require(game.ReplicatedStorage.Shared.ScenePieces).pieces[p.Name]
			if scene then shape = "Mesh" end
			local line = table.concat({ if scene then p.Name .. "_1" else p.Name, table.concat(c, ","), string.format("%.2f,%.2f,%.2f", p.Size.X, p.Size.Y, p.Size.Z), color:ToHex(), string.format("%.2f", p.Transparency), p.Material.Name, shape, if p:IsA("MeshPart") then p.TextureID else "" }, ";")
			if _G.last[n] ~= line then
				_G.last[n] = line
				table.insert(buffer, n .. "#" .. line)
			end
		elseif p:IsA("ParticleEmitter") then
			local at = p.Parent
			local total = p:GetAttribute("Emits") or 0
			local burst = total - (_G.emits[p] or 0)
			_G.emits[p] = total
			if (burst > 0 or p.Enabled) and near(frame(at).Position) then
				local up = frame(at):VectorToWorldSpace(Vector3.FromNormalId(p.EmissionDirection))
				table.insert(fx, HttpService:JSONEncode({ k = "p", id = id(p), n = burst, rate = if p.Enabled then p.Rate else 0, at = xyz(frame(at).Position), up = { up.X, up.Y, up.Z }, color = colors(p.Color), size = numbers(p.Size), tr = numbers(p.Transparency), speed = { p.Speed.Min, p.Speed.Max }, life = { p.Lifetime.Min, p.Lifetime.Max }, drag = p.Drag, acc = { p.Acceleration.X, p.Acceleration.Y, p.Acceleration.Z }, spread = math.max(p.SpreadAngle.X, p.SpreadAngle.Y), add = p.LightEmission, tex = p.Texture }))
			end
		elseif p:IsA("Beam") or p:IsA("Trail") then
			local from, to = p.Attachment0, p.Attachment1
			if p.Enabled and from and to and near(from.WorldPosition) then
				local beam = p:IsA("Beam")
				table.insert(fx, HttpService:JSONEncode({ k = if beam then "b" else "t", id = id(p), a = xyz(from.WorldPosition), b = xyz(to.WorldPosition), w = if beam then { p.Width0, p.Width1 } else nil, life = if beam then nil else p.Lifetime, color = colors(p.Color), tr = numbers(p.Transparency), add = p.LightEmission }))
			end
		elseif p:IsA("PointLight") and p.Enabled and p.Parent then
			local at = p.Parent
			if (at:IsA("Attachment") or at:IsA("BasePart")) and near(frame(at).Position) then
				table.insert(fx, HttpService:JSONEncode({ k = "l", at = xyz(frame(at).Position), c = p.Color:ToHex(), range = p.Range, power = p.Brightness }))
			end
		end
	end
	for n in _G.last do if not seen[n] then _G.last[n] = nil table.insert(buffer, n .. "#") end end
	local sat, con, bri, tr, tg, tb = 0, 0, 0, 1, 1, 1
	for _, e in game.Lighting:GetChildren() do
		if e:IsA("ColorCorrectionEffect") and e.Enabled then
			sat += e.Saturation con += e.Contrast bri += e.Brightness
			tr *= e.TintColor.R tg *= e.TintColor.G tb *= e.TintColor.B
		end
	end
	local cam = workspace.CurrentCamera
	local e = cam.CFrame.Position - origin
	local t, u = e + cam.CFrame.LookVector * 20, cam.CFrame.UpVector
	table.insert(lines, 1, string.format("FRAME%.3f;%.3f,%.3f,%.3f;%.3f,%.3f,%.3f;%.2f;%.3f,%.3f,%.3f;%.3f,%.3f,%.3f,%.3f,%.3f,%.3f", os.clock() - _G.stage, e.X, e.Y, e.Z, t.X, t.Y, t.Z, cam.FieldOfView, u.X, u.Y, u.Z, sat, con, bri, tr, tg, tb))
	for i = 1, #buffer, 60 do table.insert(lines, "PARTS" .. table.concat(buffer, "|", i, math.min(i + 59, #buffer))) end
	for i = 1, #fx, 12 do table.insert(lines, "FX[" .. table.concat(fx, ",", i, math.min(i + 11, #fx)) .. "]") end
	_G.lines = lines
	return #lines
]]
local index, last = 0, ""
repeat
	local count = client(GRAB)
	for i = 1, count do
		print(client("return _G.lines[...]", i))
	end
	local json = client("local P = game.Players.LocalPlayer\n" .. DUMP)
	if json ~= last then
		last = json
		local at = 1
		while at <= #json do
			local stop = math.min(at + 2999, #json)
			while (string.byte(json, stop + 1) or 0) // 64 == 2 do -- non si spezza un carattere
				stop += 1
			end
			print("UI" .. (if at == 1 then "+" else " ") .. string.sub(json, at, stop))
			at = stop + 1
		end
	end
	index += 1
	for _ = 1, STEP do
		task.wait()
	end
until client("return _G.over == true") or client("return os.clock() - _G.stage") > 45
local problem = client("return _G.problem")
if problem then
	print("ERRORE preview:", problem)
end
print("FILM FINE", index)
