-- Gira dentro il simulatore (owner-run.sh mette DUMP in testa): l'Owner montato, visto da un altro giocatore e da se'.
local server = game.ServerScriptService.Server
local Owner = require(server.Owner)
local a, b = game.Players:GetPlayers()[1], game.Players:GetPlayers()[2]
Owner.is = function(player)
	return player.UserId == a.UserId
end
require(server.World).avatar = function()
	error("offline")
end
headless.viewport = Vector2.new(1280, 720)
require("./ready")
task.wait(4)

local GRAB = [==[
	local who, offset, height, fov, name = ...
	local HttpService = game:GetService("HttpService")
	local owner = game.Players:GetPlayerByUserId(who)
	local character = owner.Character
	local root = character.HumanoidRootPart
	_G.ref = _G.ref or root.Position -- un riferimento fisso, o le scie resterebbero lunghe zero
	local origin = _G.ref
	local here = root.Position - origin
	local target = here + Vector3.new(0, height, 0)
	local eye = target + root.CFrame:VectorToWorldSpace(offset)
	local lines, parts, fx = {}, {}, {}
	local feet = math.huge
	local function add(n, part)
		local c = { part.CFrame:GetComponents() }
		c[1] -= origin.X c[2] -= origin.Y c[3] -= origin.Z
		for i, v in c do c[i] = string.format(if i < 4 then "%.2f" else "%.4f", v) end
		local shape = if part:IsA("WedgePart") then "Wedge" elseif part:IsA("Part") then part.Shape.Name else "Mesh"
		table.insert(parts, n .. "#" .. table.concat({ part.Name, table.concat(c, ","), string.format("%.3f,%.3f,%.3f", part.Size.X, part.Size.Y, part.Size.Z), part.Color:ToHex(), string.format("%.2f", part.Transparency), part.Material.Name, shape, if part:IsA("MeshPart") then part.TextureID else "" }, ";"))
	end
	local n = 0
	for _, list in { character:GetDescendants(), workspace:FindFirstChild("OwnerLook") and workspace.OwnerLook:GetChildren() or {} } do
		for _, part in list do
			if part:IsA("BasePart") and part.Transparency < 0.98 then
				n += 1
				add(n, part)
				if part:IsDescendantOf(character) then
					feet = math.min(feet, part.Position.Y - part.Size.Y / 2)
				end
			end
		end
	end
	-- il terreno sotto i piedi (la mappa non si disegna); in salto resta dov'era
	_G.floor = math.min(_G.floor or math.huge, feet, root.Position.Y - 3)
	table.insert(parts, string.format("999#ground;0,%.2f,0,1,0,0,0,1,0,0,0,1;60,0.2,60;7a6ad8;0;SmoothPlastic;Block;", _G.floor - origin.Y - 0.12))
	local function xyz(v) v -= origin return { v.X, v.Y, v.Z } end
	local function colors(s) local out = {} for _, k in s.Keypoints do table.insert(out, { k.Time, k.Value.R, k.Value.G, k.Value.B }) end return out end
	local function numbers(s) local out = {} for _, k in s.Keypoints do table.insert(out, { k.Time, k.Value }) end return out end
	for _, p in root:GetDescendants() do
		if p:IsA("Trail") and p.Enabled and p.Name == "OwnerRibbon" then
			n += 1
			p:SetAttribute("Film", p:GetAttribute("Film") or n)
			table.insert(fx, HttpService:JSONEncode({ k = "t", id = game.Players.LocalPlayer.UserId .. "-" .. p:GetAttribute("Film"), a = xyz(p.Attachment0.WorldPosition), b = xyz(p.Attachment1.WorldPosition), life = p.Lifetime, ws = numbers(p.WidthScale), color = colors(p.Color), tr = numbers(p.Transparency), add = p.LightEmission }))
		end
	end
	table.insert(lines, string.format("FRAME%.3f;%.3f,%.3f,%.3f;%.3f,%.3f,%.3f;%.2f;0,1,0;0,0,0,1,1,1", os.clock(), eye.X, eye.Y, eye.Z, target.X, target.Y, target.Z, fov))
	for i = 1, #parts, 20 do table.insert(lines, "PARTS" .. table.concat(parts, "|", i, math.min(i + 19, #parts))) end
	for i = 1, #fx, 6 do table.insert(lines, "FX[" .. table.concat(fx, ",", i, math.min(i + 5, #fx)) .. "]") end
	if name then
		table.insert(lines, "SHOT " .. name)
		-- la targa e il titolo sopra la testa, al loro posto per questa camera
		local P = game.Players.LocalPlayer
		local head = character.Head
		local camera = CFrame.lookAt(eye + origin, target + origin)
		local inset = math.max(workspace.CurrentCamera.ViewportSize.Y - P.PlayerGui.Hud.AbsoluteSize.Y, 0)
		local screen = workspace.CurrentCamera.ViewportSize
		local focal = screen.Y / 2 / math.tan(math.rad(fov) / 2)
		local close = Instance.new("ScreenGui")
		close.Name = "Film"
		for _, sign in { head:FindFirstChild("Title"), head:FindFirstChild("OwnerTag") } do
			if sign.Enabled then
				local v = camera:PointToObjectSpace(head.Position + sign.StudsOffsetWorldSpace)
				local ppu = focal / -v.Z
				local board = Instance.new("Frame")
				board.BackgroundTransparency = 1
				board.AnchorPoint = Vector2.new(0.5, 0.5)
				board.Position = UDim2.fromOffset(screen.X / 2 + v.X * ppu, screen.Y / 2 - v.Y * ppu - inset) -- DUMP rimette la barra di Roblox
				board.Size = UDim2.fromOffset(sign.Size.X.Scale * ppu, sign.Size.Y.Scale * ppu)
				for _, item in sign:GetChildren() do
					item:Clone().Parent = board
				end
				board.Parent = close
			end
		end
		local hidden = {}
		for _, gui in P.PlayerGui:GetChildren() do
			if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= "Hud" then table.insert(hidden, gui) gui.Enabled = false end
		end
		local shown = {}
		for _, item in P.PlayerGui.Hud:GetChildren() do
			if item:IsA("GuiObject") and item.Visible then table.insert(shown, item) item.Visible = false end
		end
		close.Parent = P.PlayerGui
		task.wait()
		task.wait()
		local json = (function()
--DUMP
		end)()
		close:Destroy()
		for _, item in shown do item.Visible = true end
		for _, gui in hidden do gui.Enabled = true end
		local at = 1
		while at <= #json do
			table.insert(lines, "UI " .. string.sub(json, at, at + 2999))
			at += 3000
		end
	end
	_G.lines = lines
	return #lines
]==]
local from, to = string.find(GRAB, "--DUMP", 1, true)
GRAB = string.sub(GRAB, 1, from :: number - 1) .. DUMP .. string.sub(GRAB, to :: number + 1)

local function grab(viewer, offset, height, fov, name)
	-- il gioco gira il lato illuminato verso la camera di chi guarda: la si mette dalla stessa parte di quella del film
	headless.client(
		viewer,
		[[
		local who, offset = ...
		local root = game.Players:GetPlayerByUserId(who).Character.HumanoidRootPart
		local camera = workspace.CurrentCamera
		camera.CFrame = CFrame.lookAt(root.Position + root.CFrame:VectorToWorldSpace(offset), root.Position)
		task.wait(0.1)
	]],
		a.UserId,
		offset
	)
	local count =
		headless.client(viewer, "local P = game.Players.LocalPlayer\n" .. GRAB, a.UserId, offset, height, fov, name)
	for i = 1, count do
		print(headless.client(viewer, "return _G.lines[...]", i))
	end
end

-- la camera di chi guarda resta vicina all'Owner, altrimenti l'aspetto si spegne
headless.client(
	b,
	[[
	local me, character = game.Players.LocalPlayer, game.Players:GetPlayerByUserId((...)).Character
	me.CameraMaxZoomDistance, me.CameraMinZoomDistance = 14, 14
	workspace.CurrentCamera.CameraSubject = character.Humanoid
]],
	a.UserId
)
task.wait(1)
grab(b, Vector3.new(0, 1, -28), 3.8, 40, "davanti")
grab(b, Vector3.new(0, 1, 28), 3.8, 40, "dietro")
grab(b, Vector3.new(20, 5, -20), 3.8, 40, "tre-quarti")
grab(b, Vector3.new(30, 1, 0), 3.8, 40, "fianco")
grab(a, Vector3.new(0, 5, 17), 3, 70, "vista-owner")
-- il rintocco: si aspetta che l'onda sia partita
for _ = 1, 260 do
	if headless.client(b, "return workspace.OwnerLook:FindFirstChild('ownerfx_wave_1') ~= nil") then
		break
	end
	task.wait(0.05)
end
task.wait(0.35)
grab(b, Vector3.new(0, 16, 30), 2, 40, "rintocco")
-- in corsa: piu' fotogrammi di seguito, cosi' le scie si disegnano
local moving: Vector3? = Vector3.new(0, 0, -16)
task.spawn(function()
	while moving do
		a.Character:PivotTo(a.Character:GetPivot() + moving * task.wait())
	end
end)
task.wait(1)
for _ = 1, 8 do
	grab(b, Vector3.new(28, 6, 12), 3.8, 40)
end
grab(b, Vector3.new(28, 6, 12), 3.8, 40, "corsa")
moving = Vector3.new(0, 14, 0)
task.wait(0.8)
grab(b, Vector3.new(0, 0, -30), 3.8, 40, "salto")
moving = nil
print("FILM FINE")
