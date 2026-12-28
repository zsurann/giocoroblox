--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Update = require(script.Parent.Update)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)

local Owner = {}

function Owner.is(player: { read UserId: number }): boolean
	return game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId
end

function Owner.filter(player: Player, message: string): string
	local result = TextService:FilterStringAsync(message, player.UserId)
	return result:GetNonChatStringForBroadcastAsync()
end

function Owner.kick(target: Player)
	target:Kick("Removed by the owner.")
end

function Owner.ban(id: number, seconds: number)
	Players:BanAsync({
		UserIds = { id },
		Duration = seconds,
		DisplayReason = "Banned by the owner.",
		PrivateReason = "Owner",
		ExcludeAltAccounts = true,
		ApplyToUniverse = true,
	})
end

function Owner.unban(id: number)
	Players:UnbanAsync({ UserIds = { id }, ApplyToUniverse = true })
end

local function fly(character: Model, on: boolean)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local old = root:FindFirstChild("Flight")
	if old then
		old:Destroy()
	end
	local point = root:FindFirstChild("FlightPoint")
	if point then
		point:Destroy()
	end
	if on then
		local attachment = Instance.new("Attachment")
		attachment.Name, attachment.Parent = "FlightPoint", root
		local flight = Instance.new("LinearVelocity")
		flight.Name, flight.Attachment0 = "Flight", attachment
		flight.MaxForce = 1e6
		flight:SetAttribute("Speed", 54)
		flight.VectorVelocity, flight.Parent = Vector3.zero, root
	end
end

-- Le stesse impostazioni valgono anche per il personaggio appena rinato.
local function hide(item: Instance, invisible: boolean)
	if item:IsA("BasePart") or item:IsA("Decal") then
		local before = item:GetAttribute("BeforeHide")
		if invisible and before == nil then
			item:SetAttribute("BeforeHide", item.Transparency)
			item.Transparency = 1
		elseif not invisible and type(before) == "number" then
			item.Transparency = before
			item:SetAttribute("BeforeHide", nil)
		end
	end
end

function Owner.dress(player: Player, character: Model)
	local body = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") and player:GetAttribute("Frozen") then
		root.Anchored = true
	end
	if not Owner.is(player) or not body then
		return
	end
	if player:GetAttribute("Fly") then
		fly(character, true)
	end
	body.WalkSpeed = tonumber(player:GetAttribute("Speed")) or body.WalkSpeed
	if player:GetAttribute("Jump") then
		body.UseJumpPower = false
		body.JumpHeight = player:GetAttribute("Jump") :: number
	end
	character.DescendantAdded:Connect(function(item)
		if player:GetAttribute("Invisible") then
			hide(item, true)
		end
	end)
	if player:GetAttribute("Invisible") then
		for _, item in character:GetDescendants() do
			hide(item, true)
		end
	end
end

local function personal(player: Player, action: string, value: unknown): boolean
	local character = player.Character
	local body = character and character:FindFirstChildOfClass("Humanoid")
	if not body or not character then
		return false
	end
	if action == "speed" and (value == 16 or value == 32 or value == 64) then
		body.WalkSpeed = value :: number
		player:SetAttribute("Speed", value)
	elseif action == "jump" and (value == 7 or value == 16 or value == 32) then
		body.UseJumpPower = false
		body.JumpHeight = value :: number
		player:SetAttribute("Jump", value)
	elseif value == nil and (action == "Fly" or action == "Invisible" or action == "NoAura" or action == "NoHalo") then
		local on = not player:GetAttribute(action)
		player:SetAttribute(action, on)
		if action == "Fly" then
			fly(character, on)
		elseif action == "Invisible" then
			for _, item in character:GetDescendants() do
				hide(item, on)
			end
		end
	else
		return false
	end
	return true
end

type Host = {
	ready: (Player) -> boolean,
	grant: (Player, string, unknown, unknown, unknown) -> boolean,
	luck: (Player) -> (),
	event: () -> (),
}
local bans: { [string]: string } = {}
function Owner.arrive(player: Player)
	if Owner.is(player) then
		Net.Owner:FireClient(player, true, bans, "info")
		Net.Notice:FireAllClients("THE OWNER JOINED THE GAME!", "arrival")
	end
end

local lastMessage = -math.huge
local busy, last = false, -math.huge

local function apply(
	host: Host,
	player: Player,
	target: Player,
	action: string,
	a: unknown,
	b: unknown,
	c: unknown
): boolean
	if (action == "kick" or action == "ban" or action == "reset" or action == "wipe") and Owner.is(target) then
		return false
	end
	if b == nil and c == nil then
		if action == "ban" and (a == 1 or a == 7 or a == -1) then
			local id, name = target.UserId, target.Name
			Owner.ban(id, if a == -1 then -1 else (a :: number) * 86400)
			bans[tostring(id)] = name
			return true
		elseif action == "kick" and a == nil then
			Owner.kick(target)
			return true
		elseif a == nil then
			local character, mine = target.Character, player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and (action == "freeze" or action == "unfreeze") then
				root.Anchored = action == "freeze"
				target:SetAttribute("Frozen", root.Anchored)
				return true
			elseif character and mine and target ~= player and (action == "go" or action == "bring") then
				local who, where =
					if action == "go" then mine else character, if action == "go" then character else mine
				who:PivotTo(where:GetPivot() * CFrame.new(4, 0, 0))
				return true
			end
		end
	end
	return host.grant(target, action, a, b, c)
end

local function run(host: Host, player: Player, action: string, id: unknown, a: unknown, b: unknown, c: unknown): boolean
	if id == nil then
		if b ~= nil or c ~= nil then
			return false
		end
		if action == "event" then
			local now = workspace:GetServerTimeNow()
			if type(a) ~= "string" or #a > 24 or not Rules.startEvent(a, now) then
				return false
			end
			workspace:SetAttribute("OwnerEvent", `{a},{now}`)
			host.event()
		elseif action == "luck" and a == nil then
			host.luck(player)
		elseif action == "announce" or action == "restart" then
			if
				type(a) ~= "string"
				or #a > 240
				or not string.find(a, "%S")
				or string.find(a, "%c")
				or (utf8.len(a) or 100) > 80
				or os.clock() - lastMessage < 1
			then
				return false
			end
			lastMessage = os.clock()
			local filtered = Owner.filter(player, a)
			if type(filtered) ~= "string" or not string.find(filtered, "%S") or not host.ready(player) then
				return false
			end
			Net.Notice:FireAllClients(
				if action == "restart" then `SERVER RESTART · {filtered}` else filtered,
				if action == "restart" then "restart" else "banner"
			)
		elseif not personal(player, action, a) then
			return false
		end
		print("Owner", action, player.UserId)
		return true
	end
	if type(id) ~= "number" or id ~= 0 and not Rules.friendId(0, id) then
		return false
	end
	if action == "wipe" and id == 0 then -- DATA RESET: solo un giocatore scelto, mai tutti
		return false
	end
	if action == "unban" and bans[tostring(id)] and a == nil and b == nil and c == nil then
		Owner.unban(id)
		bans[tostring(id)] = nil
		print("Owner", action, id)
		return true
	end
	local done = false
	for _, target in Players:GetPlayers() do
		if (id == 0 or id == target.UserId) and host.ready(target) and apply(host, player, target, action, a, b, c) then
			print("Owner", action, target.UserId)
			done = true
		end
	end
	return done
end

function Owner.start(host: Host)
	workspace:SetAttribute("StartedAt", workspace:GetServerTimeNow() - time())
	Net.Owner.OnServerEvent:Connect(
		function(player: Player, action: unknown, id: unknown, a: unknown, b: unknown, c: unknown, ...: unknown)
			if not Owner.is(player) then
				return
			end
			if not host.ready(player) or busy or os.clock() - last < 0.1 then
				return
			end
			last = os.clock()
			if type(action) ~= "string" or #action > 16 or select("#", ...) > 0 then
				return
			end
			busy = true
			local ok, done, message
			if action == "update" and id == nil and a == nil and b == nil and c == nil then
				ok, done, message = pcall(Update.request)
			else
				ok, done = pcall(run, host, player, action, id, a, b, c)
			end
			busy = false
			if player.Parent == Players then
				Net.Owner:FireClient(player, ok and done == true, bans, action, message)
			end
		end
	)
end

return Owner
