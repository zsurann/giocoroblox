--!strict
-- I Compagni del tempo: la creatura che segue ogni giocatore (attributo "Pal": id,livello), sulla mappa e nelle epoche.
-- Sono solo disegni di ogni client: nessuna fisica, nessun traffico.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Effects = require(script.Parent.Effects)
local Flair = require(script.Parent.Flair)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

local SEEN = 220 -- oltre, non si disegna
local LOST = 60 -- più lontano di così ricompare accanto, invece di correre
local GOLD = Color3.fromHex("FFD23F")

local ENTRY = 0.8 -- secondi per arrivare accanto
type Follower = {
	id: string,
	level: number,
	model: Model,
	entry: any,
	at: Vector3,
	turn: number,
	joy: number,
	since: number?,
}

local followers: { [Player]: Follower } = {}

local function size(level: number): number
	return 0.8 + level * 0.05
end

local function drop(player: Player)
	local old = followers[player]
	if old then
		followers[player] = nil
		old.model:Destroy()
	end
end

local function read(player: Player)
	local line = player:GetAttribute("Pal")
	local id, digits = string.match(if type(line) == "string" then line else "", "^(%a+),(%d+)$")
	local level, old = tonumber(digits) or 1, followers[player]
	if old and old.id == id then
		if level > old.level then -- cresciuto: più grande, e fa festa
			old.level, old.joy = level, os.clock() + 2.5
			Flair.grow(old.model, old.model:GetScale(), size(level), function()
				return old.at - Vector3.new(0, 1, 0)
			end, GOLD)
			Effects.stars(old.at, GOLD, 2)
			if player == Players.LocalPlayer then
				Effects.popup(old.at + Vector3.new(0, 3, 0), `LEVEL {level}!`)
				Sound.play("sparkle", 1.3)
			end
		end
		return
	end
	drop(player)
	local pal = Rules.pal(id)
	if not pal or not Meshes.models[`pal_{pal.look or pal.id}`] then
		return
	end
	local model = build(`pal_{pal.look or pal.id}`, CFrame.identity, 1, pal.mark)
	for _, piece in model:GetChildren() :: { any } do
		piece.CastShadow = false
	end
	model:ScaleTo(size(level))
	followers[player] = {
		id = pal.id,
		level = level,
		model = model,
		entry = Alive.entry(model),
		at = Vector3.new(0, -1e4, 0), -- lontano: al primo fotogramma compare accanto
		turn = 0,
		joy = os.clock() + 1.5,
	}
end

local function welcome(player: Player)
	player:GetAttributeChangedSignal("Pal"):Connect(function()
		read(player)
	end)
	read(player)
end
Players.PlayerAdded:Connect(welcome)
Players.PlayerRemoving:Connect(drop)
for _, player in Players:GetPlayers() do
	welcome(player)
end

RunService.RenderStepped:Connect(function(delta)
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	local now = os.clock()
	for player, pal in followers do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root or (root.Position - eye).Magnitude > SEEN then
			pal.model.Parent = nil
			continue
		end
		local goal = (root.CFrame * CFrame.new(3.6, 0.4, 3.4)).Position
		local gap = goal - pal.at
		if gap.Magnitude > LOST then
			pal.at, gap, pal.since = goal, Vector3.zero, now
			Effects.puff(goal)
		end
		local since = pal.since
		local come = if since then math.min((now - since) / ENTRY, 1) else 1 -- arriva planando a spirale
		if come == 1 and since then
			pal.since = nil
			Effects.puff(goal)
			Effects.shockwave(CFrame.new(goal - Vector3.new(0, 2.2, 0)), GOLD, 5, 0.4)
		end
		local pull = 1 - math.exp(-delta * (if gap.Magnitude > 14 then 9 else 4.5)) -- resta indietro, poi recupera
		pal.at += gap * pull
		local running = gap.Magnitude > 1.5
		local look = if running then gap else root.Position - pal.at
		local face = math.atan2(look.X, look.Z)
		local swing = (face - pal.turn + math.pi) % (2 * math.pi) - math.pi
		pal.turn += swing * math.min(delta * 8, 1)
		local glad = now < pal.joy
		local up = if glad then math.abs(math.sin(now * 9)) * 2.4 else math.sin(now * 2.6) * 0.35
		local lean = if running then 0.22 else 0
		pal.model:PivotTo(
			CFrame.new(pal.at + Vector3.new(0, up - 1.2 + 11 * (1 - come) ^ 2, 0))
				* CFrame.Angles(0, come * 7, 0)
				* CFrame.new(0, 0, 5 * (1 - come))
				* CFrame.Angles(0, pal.turn - come * 7 + (if glad then now * 9 else 0), 0)
				* CFrame.Angles(lean, 0, math.sin(now * 5) * 0.06)
		)
		pal.model.Parent = workspace
		if not Alive.light or player == Players.LocalPlayer then
			Alive.pose(pal.entry, now)
		end
	end
end)

return {}
