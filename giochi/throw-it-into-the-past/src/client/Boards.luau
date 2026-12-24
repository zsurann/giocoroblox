--!strict
-- I tabelloni nel mondo: la classifica globale e i reperti più rari di chi è nel server. Li disegna ogni client per sé.
-- La classifica arriva da Hud, che la riceve già dal server: Boards.show(ranks, place, me).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Crowd = require(script.Parent.Crowd)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Rules = require(ReplicatedStorage.Shared.Rules)

local ROWS = Config.board.rows
local MEDALS = { "🥇", "🥈", "🥉" }
local WHITE = Color3.new(1, 1, 1)
local HEADS = {
	global = { title = "🏆 WORLD TOP", color = Color3.fromHex("FFC629") },
	rarest = { title = "💎 RAREST FINDS", color = Color3.fromHex("FF6AD0") },
}

type Line = { place: string, name: string, value: string, color: Color3, mine: boolean }
type Row = { frame: Frame, place: TextLabel, name: TextLabel, value: TextLabel }

local Boards = {}

local lines: { [string]: { Line } } = { global = {}, rarest = {} }
local boards: { [Instance]: { kind: string, rows: { Row } } } = {}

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

local function draw(kind: string)
	for _, board in boards do
		if board.kind == kind then
			for index, row in board.rows do
				local line = lines[kind][index]
				row.frame.Visible = line ~= nil
				if line then
					row.frame.BackgroundColor3 = Color3.fromHex(if line.mine then "6A3DF0" else "2B2358")
					row.place.Text, row.name.Text, row.value.Text = line.place, line.name, line.value
					row.value.TextColor3 = line.color
				end
			end
		end
	end
end

local function open(screen: Instance)
	local kind = screen:GetAttribute("Kind") :: string
	local head = HEADS[kind]
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Ranking"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.MaxDistance = 170 -- si vedono i due del proprio museo e poco più
	gui.LightInfluence = 0
	local top = fill(gui, 0.025, 0.16, head.color)
	local title = text(top, 0.03, 0.94, 0.1, 0.8)
	title.Text, title.TextColor3 = head.title, Color3.fromHex("231C52")
	local rows: { Row } = {}
	for index = 1, ROWS + 1 do -- l'ultima è per chi guarda, se non è tra i primi
		local frame = fill(gui, 0.205 + (index - 1) * 0.131, 0.119, WHITE)
		local name = text(frame, 0.15, 0.46, 0.12, 0.76)
		name.TextXAlignment = Enum.TextXAlignment.Left
		rows[index] = {
			frame = frame,
			place = text(frame, 0.01, 0.13, 0.08, 0.84),
			name = name,
			value = text(frame, 0.63, 0.35, 0.12, 0.76),
		}
	end
	gui.Parent = screen
	boards[screen] = { kind = kind, rows = rows }
	screen.Destroying:Once(function()
		boards[screen] = nil
	end)
	draw(kind)
end

local function worldLine(place: string, rank: Rules.Rank, mine: boolean): Line
	local rebirths, found = Rules.parseScore(rank.score)
	return {
		place = place,
		name = if mine then "YOU" else rank.name,
		value = `🌀{rebirths} 🏺{found}`,
		color = WHITE,
		mine = mine,
	}
end

function Boards.show(ranks: { Rules.Rank }, place: number?, me: Rules.Rank)
	local new: { Line } = {}
	for index = 1, math.min(ROWS, #ranks) do
		new[index] = worldLine(MEDALS[index] or tostring(index), ranks[index], index == place)
	end
	if not place or place > ROWS then
		table.insert(new, worldLine(if place then `#{place}` else `{Config.board.size}+`, me, true))
	end
	lines.global = new
	draw("global")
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
				place = MEDALS[index] or tostring(index),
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

CollectionService:GetInstanceAddedSignal("Ranking"):Connect(open)
for _, screen in CollectionService:GetTagged("Ranking") do
	open(screen)
end

return Boards
