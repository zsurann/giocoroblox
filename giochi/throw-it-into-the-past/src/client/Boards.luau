--!strict
-- I tabelloni nel mondo: la classifica globale e i reperti più rari di chi è nel server. Li disegna ogni client per sé.
-- Le classifiche arrivano da Hud, che le riceve già dal server: Boards.show(kind, ranks, place, me).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Crowd = require(script.Parent.Crowd)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Ui = require(script.Parent.Ui)

local ROWS = Config.board.world
local WHITE = Color3.new(1, 1, 1)
local PODIUM = { Color3.fromHex("E8A317"), Color3.fromHex("8E9BB8"), Color3.fromHex("B8683A") } -- oro, argento, bronzo
local HEADS = {
	global = { icon = "icon_top", title = "WORLD TOP · LIVE", color = Color3.fromHex("FFC629") },
	week = { icon = "icon_target", title = "MOST PERFECTS THIS WEEK", color = Color3.fromHex("2FE0C0") },
	rarest = { icon = "icon_gem", title = "RAREST FINDS", color = Color3.fromHex("FF6AD0") },
}

type Line = { userId: number, place: string, name: string, value: string, color: Color3, mine: boolean }
type Row = {
	frame: Frame,
	rim: UIStroke,
	glow: Frame,
	face: ImageLabel,
	place: TextLabel,
	medal: Frame?,
	name: TextLabel,
	value: TextLabel,
}

local Boards = {}

local lines: { [string]: { Line } } = { global = {}, week = {}, rarest = {} }
local boards: { [Instance]: { kind: string, rows: { Row }, was: { [number]: number } } } = {} -- `was`: chi era a che riga

local function text(parent: Instance, x: number, width: number, y: number, height: number): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position, label.Size = UDim2.fromScale(x, y), UDim2.fromScale(width, height)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = WHITE
	label.Text = ""
	label.Parent = parent
	return label
end

local function fill(parent: Instance, y: number, height: number, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.Position, frame.Size = UDim2.fromScale(0.03, y), UDim2.fromScale(0.94, height)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.25, 0)
	corner.Parent = frame
	frame.Parent = parent
	return frame
end

local function rowAt(index: number): UDim2
	return UDim2.fromScale(0.03, 0.2 + (index - 1) * 0.0875)
end

-- Chi cambia posto ci scorre: chi sale passa davanti e brilla d'oro, chi entra arriva di lato.
local function move(row: Row, index: number, before: number?)
	if before == index then
		return
	end
	row.frame.Position = if before then rowAt(before) else rowAt(index) + UDim2.fromScale(1, 0)
	Ui.tween(row.frame, 0.7, Enum.EasingStyle.Back, { Position = rowAt(index) })
	local rising = not before or before > index
	row.frame.ZIndex = if rising then 2 else 1
	if rising then
		row.glow.BackgroundTransparency = 0.25
		Ui.tween(row.glow, 1.6, Enum.EasingStyle.Quad, { BackgroundTransparency = 1 })
	end
end

local function draw(kind: string)
	for _, board in boards do
		if board.kind == kind then
			local first, was, now = next(board.was) == nil, board.was, {}
			for index, row in board.rows do
				local line = lines[kind][index]
				row.frame.Visible = line ~= nil
				if line then
					now[line.userId] = index
					if not first and not Ui.calm() then
						move(row, index, was[line.userId])
					end
					row.frame.BackgroundColor3 = PODIUM[index]
						or Color3.fromHex(if line.mine then "6A3DF0" elseif index % 2 == 0 then "2B2358" else "352B69")
					row.rim.Enabled = line.mine -- la propria riga si trova subito, anche sul podio
					local face = `rbxthumb://type=AvatarHeadShot&id={line.userId}&w=150&h=150`
					if row.face.Image ~= face then
						row.face.Image = face
					end
					row.name.AutoLocalize = line.name == "YOU" -- i nomi delle persone non si traducono
					if row.medal then
						row.medal.Visible = line.place == tostring(index)
					end
					row.place.Text = if row.medal and row.medal.Visible then "" else line.place
					row.name.Text, row.value.Text = line.name, line.value
					row.value.TextColor3 = line.color
				end
			end
			board.was = now
		end
	end
end

local function open(screen: Instance)
	local kind = screen:GetAttribute("Kind") :: string
	local head = HEADS[kind] or { icon = "", title = "", color = Ui.GOLD }
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Ranking"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	local width = (screen :: BasePart).Size.X
	gui.PixelsPerStud = 845 / width -- grande o piccolo, la stessa nitidezza
	gui.MaxDistance = width * 6 -- dal museo si vedono i propri due, dalla piazza quelli grandi
	gui.ClipsDescendants = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.LightInfluence = 0
	local top = fill(gui, 0.025, 0.16, head.color)
	local left = if head.icon == "" then 0.03 else 0.13
	if head.icon ~= "" then
		Ui.sticker(top, head.icon, "", 0.069, 0.5, 1.05)
	end
	local title = text(top, left, 0.97 - left, 0.1, 0.8)
	title.Text, title.TextColor3 = head.title, Color3.fromHex("231C52")
	if kind == "updates" then
		gui.Name = "Updates"
		gui.Enabled = false
		local card = fill(gui, 0.23, 0.45, Ui.PURPLE)
		local name = text(card, 0.04, 0.92, 0.06, 0.88)
		name.TextWrapped = true
		local timer = text(gui, 0.04, 0.92, 0.72, 0.22)
		timer.TextColor3 = Ui.GOLD
		gui.Parent = screen
		task.spawn(function()
			local current, counting
			while screen.Parent do
				local camera = workspace.CurrentCamera
				if camera and (camera.CFrame.Position - (screen :: BasePart).Position).Magnitude <= gui.MaxDistance then
					local update, left = Rules.update(math.floor(workspace:GetServerTimeNow()))
					if current ~= update or counting ~= (left ~= nil) then
						current, counting = update, left ~= nil
						gui.Enabled = update ~= nil
						title.Text = if left then "NEXT UPDATE" else "WHAT'S NEW"
						name.Text = if update then update.name else ""
						card.Size = UDim2.fromScale(0.94, if left then 0.45 else 0.72)
						timer.Visible = left ~= nil
					end
					if left then
						timer.Text = string.format("%02d:%02d:%02d", left // 3600, left // 60 % 60, left % 60)
					end
				end
				task.wait(1)
			end
		end)
		return
	end
	local rows: { Row } = {}
	for index = 1, ROWS + 1 do -- l'ultima è per chi guarda, se non è tra i primi
		local frame = fill(gui, 0.2 + (index - 1) * 0.0875, 0.078, WHITE)
		local glow = fill(frame, 0, 1, HEADS.global.color)
		glow.Position, glow.Size, glow.BackgroundTransparency = UDim2.new(), UDim2.fromScale(1, 1), 1
		local rim = Instance.new("UIStroke")
		rim.Thickness, rim.Color, rim.Enabled = 3, WHITE, false
		rim.Parent = frame
		local face = Instance.new("ImageLabel")
		face.AnchorPoint = Vector2.new(0.5, 0.5)
		face.Position, face.Size = UDim2.fromScale(0.13, 0.5), UDim2.fromScale(0.94, 0.94)
		face.SizeConstraint = Enum.SizeConstraint.RelativeYY
		face.BackgroundColor3, face.BackgroundTransparency = WHITE, 0.75
		local circle = Instance.new("UICorner")
		circle.CornerRadius = UDim.new(0.5, 0)
		circle.Parent = face
		face.Parent = frame
		local name = text(frame, 0.175, 0.44, 0.12, 0.76)
		name.TextXAlignment = Enum.TextXAlignment.Left
		rows[index] = {
			frame = frame,
			rim = rim,
			glow = glow,
			face = face,
			medal = if PODIUM[index] then Ui.sticker(frame, `icon_medal_{index}`, "", 0.05, 0.5, 1.12) else nil,
			place = text(frame, 0.005, 0.09, 0.08, 0.84),
			name = name,
			value = text(frame, 0.63, 0.35, 0.12, 0.76),
		}
	end
	gui.Parent = screen
	boards[screen] = { kind = kind, rows = rows, was = {} }
	screen.Destroying:Once(function()
		boards[screen] = nil
	end)
	draw(kind)
end

local function worldLine(kind: string, place: string, rank: Rules.Rank, mine: boolean): Line
	local rebirths, found, paradoxes = Rules.parseScore(rank.score)
	return {
		userId = rank.userId,
		place = place,
		name = if mine then "YOU" else rank.name,
		value = if kind == "week"
			then `🎯 {rank.score}`
			else `{if paradoxes > 0 then `♾️{paradoxes} ` else ""}🌀{rebirths} 🏺{found}`,
		color = WHITE,
		mine = mine,
	}
end

function Boards.show(kind: string, ranks: { Rules.Rank }, place: number?, me: Rules.Rank?)
	local new: { Line } = {}
	for index = 1, math.min(ROWS, #ranks) do
		new[index] = worldLine(kind, tostring(index), ranks[index], index == place)
	end
	if me and (not place or place > ROWS) then
		table.insert(new, worldLine(kind, if place then `#{place}` else `{Config.board.size}+`, me, true))
	end
	lines[kind] = new
	draw(kind)
end

local function rarest()
	local crowd = Players:GetPlayers()
	table.sort(crowd, function(a: Player, b: Player)
		return Crowd.best(a) > Crowd.best(b)
	end)
	local new: { Line } = {}
	for index, player in crowd do
		local best = Crowd.best(player)
		if best > 0 and index <= ROWS + 1 then
			local _, color = Crowd.title(best)
			new[index] = {
				userId = player.UserId,
				place = tostring(index),
				name = player.DisplayName,
				value = `1 in {EconomyMath.formatNumber(math.round(best))}`,
				color = color,
				mine = player == Players.LocalPlayer,
			}
		end
	end
	lines.rarest = new
	draw("rarest")
end

local function follow(player: Player)
	player:GetAttributeChangedSignal("Best"):Connect(rarest)
end
Players.PlayerAdded:Connect(follow)
Players.PlayerRemoving:Connect(function()
	task.defer(rarest)
end)
for _, player in Players:GetPlayers() do
	follow(player)
end
rarest()

CollectionService:GetInstanceAddedSignal("Updates"):Connect(open)
for _, screen in CollectionService:GetTagged("Updates") do
	open(screen)
end

CollectionService:GetInstanceAddedSignal("Ranking"):Connect(open)
for _, screen in CollectionService:GetTagged("Ranking") do
	open(screen)
end

return Boards
