local a = game:GetService("Players"):GetPlayers()[1]
headless.viewport = Vector2.new(1280, 720)
require("./ready")
task.wait(1)
local MARK, SIZE, OBJECT, ERA = table.unpack(CASE)
local function client(source, ...)
	return headless.client(
		a,
		"local client = game.Players.LocalPlayer.PlayerScripts.Client\nlocal shared = game.ReplicatedStorage.Shared\n"
			.. source,
		...
	)
end
local info = client(
	[[
	local S, M, OBJECT, E = ...
	local Config, Rules = require(shared.Config), require(shared.Rules)
	local key = Rules.key(OBJECT, Config.eras[E].id)
	local show = Rules.show(E, true, Rules.reveal(key, S, M, true), Rules.rank(S, M))
	require(client.Trip).run = function() end
	local TripHud, Hud, Cinematic = require(client.TripHud), require(client.Hud), require(client.Cinematic)
	Hud.setMode("show")
	local back = Instance.new("ScreenGui") -- lo sfondo per ricavare la trasparenza delle scritte
	back.DisplayOrder, back.IgnoreGuiInset = -10000, true
	local fill = Instance.new("Frame")
	fill.Size, fill.BorderSizePixel, fill.BackgroundColor3 = UDim2.fromScale(1, 1), 0, Color3.new()
	fill.Parent, back.Parent = back, game.Players.LocalPlayer.PlayerGui
	_G.fill = fill
	local throw = { userId = game.Players.LocalPlayer.UserId, object = OBJECT, era = E, stage = 2, years = Config.eras[E].from * 1.2, perfect = true, frame = false, size = S, mark = M,
		isNew = true, full = true, golden = false, copies = 1, rarity = Rules.rarity(S, M), luck = 5 }
	task.spawn(function()
		TripHud.start(throw)
		Cinematic.play(throw, nil, {
			onTravel = function() end, onRewind = function() end,
			onStage = function(seconds, twist) _G.stage = os.clock() TripHud.arrive(throw, seconds, twist) end,
			onTwist = function(phase) TripHud.twist(throw, phase) end,
			onReveal = function() TripHud.reveal(throw, nil) end,
			onLand = function() TripHud.hide() _G.over = true end,
		})
	end)
	_G.ids, _G.last, _G.next = {}, {}, 0
	return { open = show.open, born = show.born, reveal = show.reveal }
]],
	SIZE,
	MARK,
	OBJECT,
	ERA
)
print("INFO", info.open, info.born, info.reveal)
repeat
	task.wait()
until client("return _G.stage ~= nil")
local GRAB = [[
	local origin = Vector3.new(0, 4000, 2000)
	local lines, buffer, seen = {}, {}, {}
	local function add(p)
		if not p:IsA("BasePart") or p.Transparency >= 0.98 or (p.Position - origin).Magnitude > 260 then return end
		local id = _G.ids[p]
		if not id then _G.next += 1 id = _G.next _G.ids[p] = id end
		seen[id] = true
		local c = { p.CFrame:GetComponents() }
		c[1] -= origin.X c[2] -= origin.Y c[3] -= origin.Z
		for i, v in c do c[i] = string.format(if i < 4 then "%.2f" else "%.3f", v) end
		local shape = if p:IsA("WedgePart") then "Wedge" elseif p:IsA("Part") then p.Shape.Name else "Mesh"
		local line = table.concat({ p.Name, table.concat(c, ","), string.format("%.2f,%.2f,%.2f", p.Size.X, p.Size.Y, p.Size.Z), p.Color:ToHex(), string.format("%.2f", p.Transparency), p.Material.Name, shape }, ";")
		if _G.last[id] ~= line then
			_G.last[id] = line
			table.insert(buffer, id .. "#" .. line)
		end
	end
	for _, thing in workspace:GetChildren() do
		if thing.Name ~= "Map" and not thing:FindFirstChildOfClass("Humanoid") and thing.ClassName ~= "Terrain" then
			add(thing)
			for _, p in thing:GetDescendants() do add(p) end
		end
	end
	for id in _G.last do if not seen[id] then _G.last[id] = nil table.insert(buffer, id .. "#") end end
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
	table.insert(lines, string.format("FRAME%.3f;%.3f,%.3f,%.3f;%.3f,%.3f,%.3f;%.2f;%.3f,%.3f,%.3f;%.3f,%.3f,%.3f,%.3f,%.3f,%.3f", os.clock() - _G.stage, e.X, e.Y, e.Z, t.X, t.Y, t.Z, cam.FieldOfView, u.X, u.Y, u.Z, sat, con, bri, tr, tg, tb))
	for i = 1, #buffer, 60 do table.insert(lines, "PARTS" .. table.concat(buffer, "|", i, math.min(i + 59, #buffer))) end
	_G.lines = lines
	return #lines
]]
local SIGN = [[
	local out = {}
	local function walk(item)
		for _, child in item:GetChildren() do
			if child:IsA("GuiObject") then
				if child.Visible then
					local at, size = child.AbsolutePosition, child.AbsoluteSize
					if child ~= _G.fill then
						table.insert(out, string.format("%d,%d,%d,%d,%.2f,%s", at.X, at.Y, size.X, size.Y, child.BackgroundTransparency, child.BackgroundColor3:ToHex()))
						if child:IsA("TextLabel") or child:IsA("TextButton") then
							table.insert(out, child.Text .. child.TextColor3:ToHex() .. string.format("%.2f,%d", child.TextTransparency, child.MaxVisibleGraphemes))
						end
					end
					walk(child)
				end
			elseif child:IsA("ScreenGui") and child.Enabled then walk(child) end
		end
	end
	walk(game.Players.LocalPlayer.PlayerGui)
	local sign = table.concat(out, "|")
	local new = sign ~= _G.sign
	_G.sign = sign
	return new
]]
local index = 0
repeat
	local count = client(GRAB)
	for i = 1, count do
		print(client("return _G.lines[...]", i))
	end
	if index % 2 == 0 and client(SIGN) then -- le scritte solo quando cambiano, 15 volte al secondo
		client(
			"_G.eye = workspace.CurrentCamera.CFrame workspace.CurrentCamera.CFrame = CFrame.new(0, 9e5, 0) _G.fill.BackgroundColor3 = Color3.new()"
		) -- il mondo non si vede: non si disegna
		headless.screenshot(a, { Path = string.format("b%04d", index) })
		client("_G.fill.BackgroundColor3 = Color3.new(1, 1, 1)")
		headless.screenshot(a, { Path = string.format("w%04d", index) })
		client("workspace.CurrentCamera.CFrame = _G.eye")
	end
	index += 1
	task.wait()
	task.wait()
until client("return _G.over == true") or index > 600
print("FILM FINE", index)
