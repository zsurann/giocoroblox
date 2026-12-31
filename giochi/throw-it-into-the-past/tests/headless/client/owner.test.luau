--!strict
local server = game.ServerScriptService.Server
local Owner = require(server.Owner)
local a, b = game.Players:GetPlayers()[1], game.Players:GetPlayers()[2]
Owner.is = function(player)
	return player.UserId == a.UserId
end
require(server.World).avatar = function()
	error("offline")
end
Owner.ban, Owner.kick, Owner.filter =
	function()
		error("ban")
	end, function()
		error("kick")
	end, function()
		return "filtered"
	end
headless.viewport = Vector2.new(844, 390)
headless.client(a, [[game:GetService("UserInputService").TouchEnabled = true]])
require("./ready")
local function client(source, ...)
	return headless.client(
		a,
		"local gs, hud = game:GetService('GuiService'), game.Players.LocalPlayer.PlayerGui.Hud " .. source,
		...
	)
end
local faults = {}
local function check(where)
	local lost = client([[
		local Ui = require(game.Players.LocalPlayer.PlayerScripts.Client.Ui)
		local screen = workspace.CurrentCamera.ViewportSize
		for _, item in Ui.window:GetDescendants() do
			if item:IsA("GuiObject") and item.Selectable and Ui.seen(item) then
				local at, size = item.AbsolutePosition, item.AbsoluteSize
				if size.X < 44 or size.Y < 44 or at.X < -1 or at.Y < -1 or at.X+size.X>screen.X+1 or at.Y+size.Y>screen.Y+1 then
					return item.Name.." "..tostring(size).." "..tostring(at)
				end
			end
		end
		return ""
	]])
	if lost and lost ~= "" then
		table.insert(faults, `{where}: {lost}`)
	end
end

local function press(name)
	local center = client(
		[[
		local Ui = require(game.Players.LocalPlayer.PlayerScripts.Client.Ui)
		local name = ...
		local button = (Ui.window or hud):FindFirstChild(name,true)
		assert(button, tostring((...)))
		return button.AbsolutePosition + button.AbsoluteSize/2
	]],
		name
	)
	headless.tap(a, center)
	task.wait(0.42)
end
local Key = Enum.KeyCode
local function hit(key)
	headless.key(a, key, true, Enum.UserInputType.Gamepad1)
	headless.key(a, key, false, Enum.UserInputType.Gamepad1)
	task.wait(0.2)
end
local function reachAll(where)
	client("_G.met, _G.queue = { [gs.SelectedObject] = true }, { gs.SelectedObject }")
	while client("_G.from = table.remove(_G.queue) return _G.from ~= nil") do
		for _, key in { Key.DPadUp, Key.DPadDown, Key.DPadLeft, Key.DPadRight } do
			client("gs.SelectedObject = _G.from")
			headless.key(a, key, true, Enum.UserInputType.Gamepad1)
			headless.key(a, key, false, Enum.UserInputType.Gamepad1)
			client([[
				local to = gs.SelectedObject
				if to and not _G.met[to] then
					_G.met[to] = true
					table.insert(_G.queue, to)
				end
			]])
		end
	end
	local lost = client([[
		local Ui, lost = require(game.Players.LocalPlayer.PlayerScripts.Client.Ui), {}
		for _, item in (Ui.window or hud):GetDescendants() do
			if item:IsA("GuiObject") and item.Selectable and Ui.seen(item) and not _G.met[item] then
				table.insert(lost, item.Name)
			end
		end
		return table.concat(lost, ", ")
	]])
	assert(lost == "" or lost == nil, `{where}: con le frecce non si arriva a {lost}`)
end

local function banner(viewer)
	return headless.client(
		viewer,
		[[
		local hud = game.Players.LocalPlayer.PlayerGui.Hud
		local sign = hud.OwnerBanner
		return sign.Visible and not hud.Toast.Visible and sign.AbsolutePosition.Y - hud.AbsolutePosition.Y < hud.AbsoluteSize.Y * 0.16
			and sign:FindFirstChildOfClass("TextLabel").Text == "THE OWNER JOINED THE GAME!"
	]]
	)
end
local deadline = os.clock() + 15
while not (banner(a) and banner(b)) and os.clock() < deadline do
	task.wait(0.1)
end
assert(banner(a) and banner(b), "arrivo")
task.wait(1)
headless.screenshot(a, { Path = "owner-arrival" })
task.wait(3.4)
for _, size in { Vector2.new(844, 390), Vector2.new(1024, 768), Vector2.new(1280, 720) } do
	headless.viewport = size
	task.wait(0.3)
	press("Menu")
	headless.screenshot(a, { Path = `owner-{size.X}-menu` })
	check("menu")
	press("Owner")
	press("Close")
end
for _, viewer in { a, b } do
	assert(not banner(viewer))
	assert(
		headless.client(
			viewer,
			[[
		local me = game.Players.LocalPlayer
		local owner = game.Players:GetPlayerByUserId(...)
		local head = owner.Character.Head
		local camera = workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Custom
		camera.CFrame = CFrame.lookAt(head.Position+Vector3.new(0,3,18),head.Position)
		return head:FindFirstChild("OwnerTag") ~= nil and (me.PlayerGui.Hud:FindFirstChild("Owner",true)~=nil)==(me==owner)
	]],
			a.UserId
		),
		"targa o menu"
	)
end
-- L'aspetto dell'Owner, visto da lui (a) e da un altro (b): pezzi 3D di art/owner al posto dei vecchi.
local function look(viewer, source)
	return headless.client(viewer, [[
		local owner = game.Players:GetPlayerByUserId((...))
		local head, root = owner.Character.Head, owner.Character.HumanoidRootPart
		local model = workspace:FindFirstChild("OwnerLook")
		local function has(name) return model ~= nil and model:FindFirstChild(`ownerfx_{name}_1`) ~= nil end
		local function trails()
			local on = 0
			for _, item in root:GetChildren() do
				if item.Name == "OwnerRibbon" and item.Enabled then
					on += 1
				end
			end
			return on
		end
		]] .. source, a.UserId)
end
-- la camera segue l'Owner, dalla direzione e alla distanza volute
local function aim(viewer, offset, height)
	headless.client(
		viewer,
		[[
		local who, offset, height = ...
		local me = game.Players.LocalPlayer
		local character = game.Players:GetPlayerByUserId(who).Character
		local root = character.HumanoidRootPart
		local camera = workspace.CurrentCamera
		local from = root.CFrame:VectorToWorldSpace(offset)
		local at = root.Position + Vector3.new(0, height, 0)
		me.CameraMaxZoomDistance = from.Magnitude
		me.CameraMinZoomDistance = from.Magnitude
		camera.CameraType = Enum.CameraType.Custom
		camera.CameraSubject = character.Humanoid
		camera.CFrame = CFrame.lookAt(at + from, at)
	]],
		a.UserId,
		offset,
		height or 2.5
	)
	task.wait(0.5)
end
local function photo(viewer, offset, name, height)
	aim(viewer, offset, height)
	headless.screenshot(viewer, { Path = name })
end
aim(a, Vector3.new(0, 5, 18))
aim(b, Vector3.new(0, 5, -18))
task.wait(2) -- l'arrivo dura meno di due secondi
for _, viewer in { a, b } do
	assert(
		look(
			viewer,
			[[
			local halo = model and model:FindFirstChild("ownerfx_halo_1")
			return halo ~= nil and head.OwnerTag.Enabled and halo.Position.Y - halo.Size.Y / 2 > head.Position.Y
				and has("bone") and has("dial_out") and has("coin") and workspace:FindFirstChild("owner_halo") == nil
		]]
		),
		"manca l'aureola, le ali, il quadrante o la targa"
	)
end
-- la targa sta appena sopra la corona e il titolo sopra la targa, senza toccarsi
assert(
	look(
		b,
		[[
	local halo = model.ownerfx_halo_1
	local title, tag = head.Title, head.OwnerTag
	local low = head.Position.Y + tag.StudsOffsetWorldSpace.Y - tag.Size.Y.Scale / 2
	return low > halo.Position.Y + halo.Size.Y / 2
		and title.StudsOffsetWorldSpace.Y - title.Size.Y.Scale / 2 >= tag.StudsOffsetWorldSpace.Y + tag.Size.Y.Scale / 2
]]
	),
	"targa o titolo addosso all'aureola"
)
local function sign(source)
	return look(b, [[
		local tag = head.OwnerTag
		local letters = tag:FindFirstChildWhichIsA("TextLabel", true)
		local cogs = 0
		for _, item in tag:GetChildren() do
			if item:IsA("Frame") and item:FindFirstChildOfClass("UIGradient") == nil and item.Visible then
				cogs += 1
			end
		end
	]] .. source)
end
assert(sign([[return letters.Text == "OWNER" and letters.MaxVisibleGraphemes == -1 and cogs == 2]]), "targa")
-- leggero: al massimo 25 parti e 120 particelle, niente fisica ne' ombre
local parts, motes = look(
	b,
	[[
	local parts, motes = 0, 0
	for _, part in model:GetChildren() do
		parts += 1
		assert(part.Anchored and part.Massless and not (part.CanCollide or part.CanQuery or part.CanTouch or part.CastShadow), part.Name)
		assert(part.TextureID ~= "", `{part.Name} senza texture`)
	end
	for _, item in root:GetDescendants() do
		if item.Name == "OwnerDust" then
			motes += item.Rate * item.Lifetime.Max
		end
	end
	return parts, motes
]]
)
assert(parts > 0 and parts <= 25 and motes <= 120, `{parts} parti, {motes} particelle`)
headless.viewport = Vector2.new(1280, 720)
local lit = [[
	local halo = model.ownerfx_halo_1
	return halo.CFrame.ZVector:Dot(workspace.CurrentCamera.CFrame.Position - halo.Position) > 0
]]
photo(b, Vector3.new(0, 5, -20), "owner-look-front")
assert(look(b, lit), "aureola in ombra davanti")
assert(
	look(b, "local l = model.ownerfx_halo_1:FindFirstChildOfClass('PointLight'); return l ~= nil and not l.Shadows"),
	"manca la luce calda dell'aureola"
)
photo(b, Vector3.new(0, 5, 20), "owner-look-back")
assert(look(b, lit), "aureola in ombra dietro")
photo(b, Vector3.new(14, 7, -14), "owner-look-side")
-- il simulatore non disegna i cartelli sopra la testa: la targa si fotografa da vicino, copiata sullo schermo
look(
	b,
	[[
	local close = Instance.new("ScreenGui")
	close.Name, close.DisplayOrder = "TagPhoto", 100
	local back = Instance.new("Frame")
	back.Size, back.BackgroundColor3 = UDim2.fromScale(1, 1), Color3.fromHex("5C8FE0")
	back.Parent = close
	local board = Instance.new("Frame")
	board.AnchorPoint, board.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	board.Size, board.BackgroundTransparency = UDim2.fromOffset(1064, 210), 1
	board.Parent = back
	for _, item in head.OwnerTag:GetChildren() do
		item:Clone().Parent = board
	end
	close.Parent = game.Players.LocalPlayer.PlayerGui
]]
)
task.wait(0.2)
headless.screenshot(b, { Path = "owner-look-tag" })
look(b, "game.Players.LocalPlayer.PlayerGui.TagPhoto:Destroy()")
photo(a, Vector3.new(0, 7, 17), "owner-look-mine")
assert(look(a, "return model.ownerfx_bone_1.Position.Y < head.Position.Y"), "le ali coprono la visuale all'Owner")
local function sizes(viewer)
	return look(
		viewer,
		"return model.ownerfx_halo_1.Size.Y, model.ownerfx_bone_1.Size.Magnitude, head.OwnerTag.AlwaysOnTop"
	)
end
local myHalo, myWing, onTop = sizes(a)
local theirHalo, theirWing = sizes(b)
assert(math.abs(myHalo / theirHalo - 0.6) < 0.02, `aureola propria {myHalo} su {theirHalo}`)
assert(myWing < theirWing * 0.45 and onTop, "ali grandi nella propria vista, o corona sopra le lettere")
-- in corsa: scie accese e impronte a terra
local walking = true
task.spawn(function()
	local character = a.Character
	while walking do
		character:PivotTo(character:GetPivot() + Vector3.new(0, 0, -16 * task.wait()))
	end
end)
task.wait(1.2)
aim(b, Vector3.new(20, 8, 4))
assert(look(b, "return trails() == 6 and has('step')"), "niente scie o impronte")
headless.screenshot(b, { Path = "owner-look-run" })
walking = false
headless.client(a, "game.ReplicatedStorage.Owner:FireServer('NoHalo')")
task.wait(0.4)
assert(look(b, "return not has('halo') and not has('core') and has('bone') and head.OwnerTag.Enabled"), "NoHalo")
assert(sign("return cogs == 0 and tag:FindFirstChildOfClass('Frame') ~= nil"), "con NoHalo la targa resta semplice")
headless.client(a, "game.ReplicatedStorage.Owner:FireServer('NoHalo')")
task.wait(0.4)
headless.client(a, "game.ReplicatedStorage.Owner:FireServer('NoAura')")
task.wait(0.4)
assert(
	look(b, "return has('halo') and not has('bone') and not has('dial_out') and not has('coin') and trails() == 0"),
	"NoAura"
)
assert(sign("return cogs == 0"), "con NoAura la targa resta semplice")
headless.client(a, "game.ReplicatedStorage.Owner:FireServer('NoAura')")
task.wait(0.4)
-- grafica leggera: fermo e senza il superfluo
headless.client(b, "require(game.Players.LocalPlayer.PlayerScripts.Client.Alive).quality(true, true)")
task.wait(0.4)
assert(
	look(
		b,
		"return has('halo') and has('bone') and has('dial_out') and not has('coin') and not has('wave') and trails() == 0"
	),
	"grafica leggera"
)
assert(
	sign(
		"return head.OwnerTag:FindFirstChildWhichIsA('UIScale', true).Scale == 1 and letters:FindFirstChildOfClass('UIGradient').Offset.X == 0"
	),
	"targa ferma"
)
headless.client(b, "require(game.Players.LocalPlayer.PlayerScripts.Client.Alive).quality(false, true)")
-- con la camera della scoperta del pet sparisce tutto
assert(
	look(
		b,
		[[
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	task.wait(0.3)
	local gone = model.Parent == nil and not head.OwnerTag.Enabled
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	return gone
]]
	),
	"resta durante la scoperta"
)
-- senza i pezzi nuovi (prima dell'arrivo dell'arte, anche senza il vecchio modello dell'aureola) restano i vecchi:
-- al rientro non rimane niente del personaggio di prima
headless.client(
	b,
	[[
	require(game.ReplicatedStorage.Shared.OwnerPieces).id = 0
	require(game.ReplicatedStorage.Shared.Meshes).models.owner_halo = nil
]]
)
a:LoadCharacter()
task.wait(2)
aim(b, Vector3.new(0, 5, 20))
photo(b, Vector3.new(0, 5, 20), "owner-look-old")
assert(
	headless.client(
		b,
		"return workspace:FindFirstChild('OwnerLook') == nil and workspace:FindFirstChild('owner_halo') == nil and workspace:FindFirstChild('owner_dial') ~= nil"
	),
	"pezzi vecchi"
)
headless.client(a, [[game:GetService("UserInputService").TouchEnabled = false]])
headless.gamepad(a, Enum.UserInputType.Gamepad1, true)
hit(Key.DPadUp)
hit(Key.ButtonA)
task.wait(0.5)
reachAll("menu")
client("gs.SelectedObject = hud:FindFirstChild('Owner',true)")
hit(Key.ButtonA)
task.wait(0.6)
for _, name in
	{
		"MESSAGES",
		"WORLD",
		"LOGS",
		"ADMINS",
		"ECONOMY",
		"LOOKUP",
		"CODES",
		"FEEDBACK",
		"REVENUE",
		"PERF",
		"PLAYERS",
		"BUFFS",
		"VFX",
		"CHAOS",
	}
do
	if client("return hud.OwnerPanel:FindFirstChild(...,true).BackgroundColor3 ~= Color3.fromHex('7AD81E')", name) then
		client("gs.SelectedObject = hud.OwnerPanel:FindFirstChild(...,true)", name)
		hit(Key.ButtonA)
		task.wait(0.4)
	end
	reachAll(name)
	hit(Key.ButtonR1)
	task.wait(0.4)
end
client("gs.SelectedObject = hud.OwnerPanel:FindFirstChild('PLAYERS',true)")
hit(Key.ButtonA)
client("gs.SelectedObject = hud.OwnerPanel:FindFirstChild('kick',true)")
hit(Key.ButtonA)
reachAll("kick")
hit(Key.ButtonB)
task.wait(0.4)
assert(client("return require(game.Players.LocalPlayer.PlayerScripts.Client.Ui).window == nil"))
assert(#faults == 0, table.concat(faults, ", "))
print("creatore sul client ok")
