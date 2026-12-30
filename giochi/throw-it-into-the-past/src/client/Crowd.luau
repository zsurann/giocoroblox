--!strict
-- Chi gioca: sopra la testa il titolo guadagnato con il reperto più raro, dietro una scia a nastro, del colore delle rinascite o dello stile scelto.
-- Il record è l'attributo "Best" del giocatore (1 su quanto), le rinascite stanno in leaderstats: li scrive il server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local OwnerLook = require(script.Parent.OwnerLook)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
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
				OwnerLook.wear(player, head, body)
				return
			end
			local arrived = player:GetAttributeChangedSignal("Owner"):Once(function()
				if player:GetAttribute("Owner") then
					OwnerLook.wear(player, head, body)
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
