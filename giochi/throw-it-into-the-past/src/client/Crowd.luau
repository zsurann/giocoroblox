--!strict
-- Chi gioca: sopra la testa il titolo guadagnato con il reperto più raro, dietro una scia a nastro, del colore delle rinascite o dello stile scelto.
-- Il record è l'attributo "Best" del giocatore (1 su quanto), le rinascite stanno in leaderstats: li scrive il server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Ui = require(script.Parent.Ui)
local Rules = require(ReplicatedStorage.Shared.Rules)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

local RIBBONS = { -- 0, 1, 2... rinascite
	{ "5FF2FF", "2F6BFF" },
	{ "B6FF5C", "12B886" },
	{ "FFE45A", "FF8A1F" },
	{ "FF8AD0", "8A45FF" },
	{ "FFD04A", "FF3D3D" },
	{ "FF4D8D", "FFD23F", "7CFF6B", "39E6FF", "B45CFF" },
}

local Crowd = {}

TextChatService.OnIncomingMessage = function(message: TextChatMessage): TextChatMessageProperties?
	local source = message.TextSource
	local player = source and Players:GetPlayerByUserId(source.UserId)
	if player and player:GetAttribute("Owner") then
		local properties = Instance.new("TextChatMessageProperties")
		local prefix = message.PrefixText:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
		properties.PrefixText = `<font color="#FFC61A">[OWNER]</font> {prefix}`
		return properties
	end
	return nil
end

function Crowd.best(player: Player): number
	return (player:GetAttribute("Best") or 0) :: number
end

function Crowd.title(best: number, id: string?): (string, Color3)
	if id then
		local award = Config.byId[id]
		if award and award.title then
			return award.title, Color3.fromHex("FFD23F")
		end
		for _, title in Config.titles do
			if id == title.id then
				return title.name, Color3.fromHex(title.color)
			end
		end
	end
	for _, title in Config.titles do
		if best >= title.from then
			return title.name, Color3.fromHex(title.color)
		end
	end
	return "", Color3.new(1, 1, 1)
end

local function line(gui: BillboardGui, y: number, height: number): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position, label.Size = UDim2.fromScale(0, y), UDim2.fromScale(1, height)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness, stroke.Color = 2.5, Color3.fromHex("1B1433")
	stroke.Parent = label
	return label
end

local function addTitle(player: Player, head: BasePart)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Title"
	gui.Size = UDim2.fromScale(9, 3.4)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 4, 0) -- sopra il nome che mette Roblox
	gui.MaxDistance = 80
	gui.LightInfluence = 0
	local title, odds, name = line(gui, 0, 0.36), line(gui, 0.36, 0.28), line(gui, 0.64, 0.36)
	name.TextColor3 = Color3.fromHex("FFD23F")
	local humanoid = (head.Parent :: Instance):FindFirstChildOfClass("Humanoid")
	local function royal() -- il nome d'oro dei VIP prende il posto di quello che mette Roblox
		local vip = player:GetAttribute("Vip") == true
		local hidden = player:GetAttribute("Invisible") == true
		gui.Enabled = not hidden and player ~= Players.LocalPlayer
		name.Text = if vip then `👑 {player.DisplayName}` else ""
		if humanoid then
			humanoid.DisplayDistanceType = if vip or hidden
				then Enum.HumanoidDisplayDistanceType.None
				else Enum.HumanoidDisplayDistanceType.Viewer
		end
	end
	royal()
	local hidden = player:GetAttributeChangedSignal("Invisible"):Connect(royal)
	local crowned = player:GetAttributeChangedSignal("Vip"):Connect(royal)
	local function draw()
		local best = Crowd.best(player)
		local words, color = Crowd.title(best, player:GetAttribute("Title") :: string?)
		title.Text, title.TextColor3 = words, color
		odds.Text = if best >= 2 then `1 in {EconomyMath.formatNumber(math.round(best))}` else ""
		odds.TextColor3 = color:Lerp(Color3.new(1, 1, 1), 0.45)
	end
	draw()
	local changed = player:GetAttributeChangedSignal("Best"):Connect(draw)
	local selected = player:GetAttributeChangedSignal("Title"):Connect(draw)
	gui.Destroying:Once(function()
		selected:Disconnect()
		hidden:Disconnect()
		crowned:Disconnect()
		changed:Disconnect()
	end)
	gui.Parent = head
end

-- La corona dei VIP: galleggia sopra la testa e gira piano. Si vede da vicino, come i compagni.
local CROWN_SEEN = 160
local function addCrown(player: Player, head: BasePart)
	local crown = build("crown", CFrame.identity, 0.42)
	for _, piece in crown:GetChildren() :: { any } do
		piece.CastShadow = false
	end
	local step = RunService.RenderStepped:Connect(function()
		local camera = workspace.CurrentCamera
		local near = camera and (camera.CFrame.Position - head.Position).Magnitude < CROWN_SEEN
		if
			player:GetAttribute("Vip")
			and not player:GetAttribute("Owner")
			and near
			and head:IsDescendantOf(workspace)
		then
			local now = os.clock()
			crown:PivotTo(
				CFrame.new(head.Position + Vector3.new(0, 1.35 + math.sin(now * 2.2) * 0.12, 0))
					* CFrame.Angles(0, now * 1.4, 0.12)
			)
			crown.Parent = workspace
		else
			crown.Parent = nil
		end
	end)
	head.Destroying:Once(function()
		step:Disconnect()
		crown:Destroy()
	end)
end

local function point(root: BasePart, x: number, y: number): Attachment
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(x, y, 0.6)
	attachment.Parent = root
	return attachment
end

local function regalia(player: Player, head: BasePart, root: BasePart)
	local mine = player == Players.LocalPlayer
	local plate: BillboardGui = Ui.make("BillboardGui", {
		Name = "OwnerTag",
		Size = if mine then UDim2.fromScale(3.4, 0.76) else UDim2.fromScale(6, 1.28),
		StudsOffsetWorldSpace = Vector3.new(0, if mine then 2.65 else 6.55, 0),
		MaxDistance = 80,
		LightInfluence = 0,
	}, head)
	local badge = Ui.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.WHITE }, plate)
	Ui.round(badge, 0.42, 2.5)
	badge.UIStroke.Color = Ui.GOLD
	local letters = Ui.title(badge, 0.04, 0.09, 0.92, 0.82)
	letters.Text, letters.TextColor3 = "[OWNER]", Ui.GOLD
	local shine = Ui.make("UIGradient", {
		Rotation = 18,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("6732BD")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("BF56FF")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("6732BD")),
		}),
	}, badge)

	local pieces: { [string]: Alive.Entry } = {}
	for _, name in { "owner_halo", "owner_dial", "owner_shard_1", "owner_shard_2", "owner_shard_3" } do
		if Meshes.models[name] then
			local scale = if string.match(name, "^owner_shard") then 0.68 else 1
			local model = build(name, CFrame.identity, scale)
			for _, part in model:GetChildren() do
				(part :: BasePart).CastShadow = false
			end
			pieces[name] = Alive.entry(model)
		end
	end
	local origin = point(root, 0, -1.8)
	local motes: ParticleEmitter = Ui.make("ParticleEmitter", {
		Name = "OwnerDust",
		Color = ColorSequence.new(Ui.GOLD, Ui.PURPLE),
		LightInfluence = 0,
		LightEmission = 0.15,
		Rate = 7,
		Lifetime = NumberRange.new(1.1, 1.7),
		Speed = NumberRange.new(2, 3),
		SpreadAngle = Vector2.new(48, 48),
		Size = NumberSequence.new(0.27, 0.04),
		Transparency = NumberSequence.new(0.12, 1),
		Enabled = false,
	}, origin)
	local ribbon: Trail = Ui.make("Trail", {
		Name = "OwnerRibbon",
		Attachment0 = point(root, -0.75, -1.2),
		Attachment1 = point(root, 0.75, -0.5),
		Lifetime = 0.65,
		MinLength = 0.2,
		LightInfluence = 0,
		Color = ColorSequence.new(Ui.GOLD, Ui.PURPLE),
		WidthScale = NumberSequence.new(0.6, 0),
		Transparency = NumberSequence.new(0.18, 1),
		Enabled = false,
	}, root)
	local body = (root.Parent :: Instance):FindFirstChildOfClass("Humanoid")
	local high = if body and body.RigType == Enum.HumanoidRigType.R15 then body.HipHeight + root.Size.Y / 2 else 3
	local step = RunService.RenderStepped:Connect(function()
		local camera = workspace.CurrentCamera
		local distance = if camera then (camera.CFrame.Position - head.Position).Magnitude else math.huge
		local visible = distance < CROWN_SEEN
			and head:IsDescendantOf(workspace)
			and not player:GetAttribute("Invisible")
			and camera ~= nil
			and camera.CameraType ~= Enum.CameraType.Scriptable
			and (not mine or distance > 1.5)
		local quiet = Ui.calm() or Alive.light
		local now = if quiet then 0 else os.clock()
		plate.Enabled = visible and (not mine or distance > 8)
		shine.Offset = Vector2.new(if quiet then 0 else math.sin(now * 0.85), 0)
		local aura = visible and not player:GetAttribute("NoAura")
		local full = aura and not quiet
		if motes.Enabled and not full then
			motes:Clear()
			ribbon:Clear()
		end
		motes.Enabled, ribbon.Enabled = full, full
		for name, entry in pieces do
			local halo = name == "owner_halo"
			local show = if halo then visible and not player:GetAttribute("NoHalo") else aura
			if not show then
				entry.model.Parent = nil
				continue
			end
			local frame: CFrame
			if halo then
				frame = CFrame.new(head.Position + Vector3.new(0, 1.24 + math.sin(now * 1.55) * 0.09, 0))
			elseif name == "owner_dial" then
				frame = CFrame.new(root.Position - Vector3.new(0, high - 0.04, 0))
			else
				local index = tonumber(string.sub(name, -1)) :: number
				local phase = index * math.pi * 2 / 3
				frame = CFrame.new(root.Position)
					* CFrame.Angles(0, phase, 0)
					* CFrame.Angles(0, 0, 0.33 + index * 0.09)
					* CFrame.Angles(0, now * 0.93, 0)
					* CFrame.new(2.85, 0, 0)
					* CFrame.Angles(0, now * 1.4, 0.28)
			end
			entry.model.Parent = workspace
			Alive.drive(entry, frame, now)
		end
		Alive.flush()
	end)
	head.Destroying:Once(function()
		step:Disconnect()
		for _, entry in pieces do
			entry.model:Destroy()
		end
		origin:Destroy()
		if ribbon.Attachment0 then
			ribbon.Attachment0:Destroy()
		end
		if ribbon.Attachment1 then
			ribbon.Attachment1:Destroy()
		end
		ribbon:Destroy()
	end)
end

local function addRibbon(player: Player, root: BasePart)
	local trails: { Trail } = {}
	-- due nastri in croce: uno basso e largo, visto da dietro, e uno in piedi, visto di fianco
	for index, ends in
		{ { point(root, -1.9, -2.7), point(root, 1.9, -1.5) }, { point(root, 0, -2.7), point(root, 0, 0.7) } }
	do
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = ends[1], ends[2]
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15 + index * 0.1),
			NumberSequenceKeypoint.new(0.6, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		})
		trail.WidthScale = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(0.25, 1.15),
			NumberSequenceKeypoint.new(1, 0.3),
		})
		trail.LightEmission, trail.LightInfluence = 0.2, 0
		trail.Lifetime = 1.1
		trail.MinLength = 0.3
		trail.Parent = root
		trails[index] = trail
	end
	Alive.detail(root, function(full)
		for _, trail in trails do
			trail.Enabled = full and not player:GetAttribute("Owner")
		end
	end)
	local stats = player:WaitForChild("leaderstats", 60)
	local rebirths = stats and stats:WaitForChild("Rebirths", 60) :: IntValue?
	local function paint()
		local chosen = Rules.style("trail", player:GetAttribute("Trail"))
		local colors: { string } = if chosen and chosen.id ~= "auto"
			then chosen.colors
			else RIBBONS[math.min(if rebirths then rebirths.Value else 0, #RIBBONS - 1) + 1]
		local keys = {}
		for index, hex in colors do
			keys[index] = ColorSequenceKeypoint.new((index - 1) / (#colors - 1), Color3.fromHex(hex))
		end
		for _, trail in trails do
			trail.Color = ColorSequence.new(keys)
		end
	end
	paint()
	local connections = { player:GetAttributeChangedSignal("Trail"):Connect(paint) }
	if rebirths then
		table.insert(connections, rebirths.Changed:Connect(paint))
	end
	root.Destroying:Once(function()
		for _, connection in connections do
			connection:Disconnect()
		end
	end)
end

local function dress(player: Player, character: Model)
	local head = character:WaitForChild("Head", 20) :: BasePart?
	local root = character:WaitForChild("HumanoidRootPart", 20) :: BasePart?
	if head then
		addTitle(player, head)
		if root then
			local body = root
			if player:GetAttribute("Owner") then
				regalia(player, head, body)
				return
			end
			local arrived = player:GetAttributeChangedSignal("Owner"):Once(function()
				if player:GetAttribute("Owner") then
					regalia(player, head, body)
					for _, item in body:GetChildren() do
						if item:IsA("Trail") and item.Name == "Trail" then
							item.Enabled = false
						end
					end
				end
			end)
			head.Destroying:Once(function()
				arrived:Disconnect()
			end)
		end
		addCrown(player, head)
	end
	task.wait(0.5) -- appena nato il personaggio viene spostato al suo museo: niente striscia attraverso la mappa
	if root and root.Parent then
		addRibbon(player, root)
	end
end

local function welcome(player: Player)
	player.CharacterAdded:Connect(function(character)
		dress(player, character)
	end)
	if player.Character then
		task.spawn(dress, player, player.Character)
	end
end
Players.PlayerAdded:Connect(welcome)
for _, player in Players:GetPlayers() do
	task.spawn(welcome, player)
end

return Crowd
