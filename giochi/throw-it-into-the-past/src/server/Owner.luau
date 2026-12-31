--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local TextService = game:GetService("TextService")
local UserService = game:GetService("UserService")

local Buffs = require(script.Parent.Buffs)
local Chaos = require(script.Parent.Chaos)
local Codes = require(script.Parent.Codes)
local Staff = require(script.Parent.Staff)
local Update = require(script.Parent.Update)
local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)

local Owner = {}

function Owner.is(player: { read UserId: number }): boolean
	return game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId
end

-- L'unico posto che dice chi comanda: "OWNER", "ADMIN" (un aiutante, Rules.staffMay) o nessuno.
function Owner.role(player: { read UserId: number }): string?
	return if Owner.is(player) then "OWNER" elseif Staff.admins[tostring(player.UserId)] then "ADMIN" else nil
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

-- Posto e server dove sta giocando adesso, anche se non è questo. Errore se è offline.
function Owner.where(id: number): (number?, string?)
	local _, _, place, server = TeleportService:GetPlayerPlaceInstanceAsync(id)
	return place, server
end

function Owner.travel(player: Player, server: string)
	local options = Instance.new("TeleportOptions")
	options.ServerInstanceId = server
	TeleportService:TeleportAsync(game.PlaceId, { player }, options)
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
	if not body then
		return
	end
	body.WalkSpeed = tonumber(workspace:GetAttribute("Walk")) or body.WalkSpeed
	if not Owner.is(player) then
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
		-- 16 è "quella di tutti": si segue di nuovo la velocità del server
		body.WalkSpeed = if value == 16 then tonumber(workspace:GetAttribute("Walk")) or 16 else value :: number
		player:SetAttribute("Speed", if value == 16 then nil else value)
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
	change: Chaos.Change, -- il salvataggio di chi è qui: soldi accreditati prima, stato mandato dopo
	event: () -> (),
	settle: () -> (), -- accredita a tutti i soldi fatti fin qui
	sync: () -> (),
	look: (id: number) -> Rules.Save?, -- solo da leggere
	give: (owner: Player, id: number, name: string, product: Config.Product) -> (boolean, string),
}
local bans: { [string]: string } = {}
function Owner.arrive(player: Player)
	if Owner.is(player) then
		Net.Owner:FireClient(player, true, bans, "info")
		Net.Notice:FireAllClients("THE OWNER JOINED THE GAME!", "arrival")
	end
end

local lastMessage = -math.huge
local GRAVITY, WALK = { 196.2, 100, 50, 25 }, { 16, 24, 32, 48 }
local STYLES = { banner = true, chat = true, both = true }
local EFFECTS = {
	confetti = true,
	fireworks = true,
	eclipse = true,
	stars = true,
	bubbles = true,
	petals = true,
	coins = true,
	nova = true,
}
-- Le sole azioni che possono andare a tutti i server.
local WIDE = {
	message = true,
	countdown = true,
	vfx = true,
	event = true,
	stopevent = true,
	chaos = true,
	chaosstop = true,
	buff = true,
	stopbuff = true,
	stopbuffs = true,
	rain = true,
}
-- Ciò che è scritto a mano va nel registro come l'ha lasciato il filtro di Roblox.
local heard: { [Player]: string } = {}

local function whole(value: unknown, least: number, most: number): boolean
	return type(value) == "number" and value % 1 == 0 and value >= least and value <= most
end

-- Un testo scritto a mano, filtrato da Roblox per tutti; oppure perché no.
local function words(player: Player, text: unknown, least: number, most: number): (string?, string)
	local problem = `Write {least} to {most} characters`
	if type(text) ~= "string" or #text > most * 3 or string.find(text, "%c") then
		return nil, problem
	end
	local length = utf8.len(text)
	if not length or length < least or length > most or not string.find(text, "%S") then
		return nil, problem
	end
	local ok, filtered = pcall(Owner.filter, player, text)
	if not ok then
		return nil, "Try again in a moment"
	end
	local clean = if type(filtered) == "string" and string.find(filtered, "%S") then filtered else nil
	heard[player] = clean or ""
	return clean, problem
end

-- Da un nome utente al suo numero, o perché no.
local function find(who: unknown): (number?, string)
	if type(who) ~= "string" or #who < 3 or #who > 20 or string.find(who, "[^%w_]") then
		return nil, "WRITE A VALID USERNAME"
	end
	local ok, id = pcall(Players.GetUserIdFromNameAsync, Players, who)
	return if ok and type(id) == "number" then id else nil, `CAN'T FIND {who}`
end

-- TP SERVER: il creatore entra nel server dove sta giocando qualcuno.
local function join(player: Player, who: unknown): (boolean, string?)
	local id, problem = find(who)
	if not id then
		return false, problem
	elseif Players:GetPlayerByUserId(id) then
		return false, `{who} IS ALREADY IN THIS SERVER: USE GO TO`
	end
	local known, place, server = pcall(Owner.where, id)
	if not known or place ~= game.PlaceId or not server or server == "" then
		return false, `{who} IS NOT PLAYING RIGHT NOW`
	end
	local ok = pcall(Owner.travel, player, server)
	return ok, if ok then `JOINING {who}...` else "ROBLOX DID NOT ANSWER, TRY AGAIN"
end

-- Anche un ban di prima, o di un altro server. Chi è qui non è bandito, se non l'ha appena bandito il pannello.
local function unban(id: number): (boolean, string?)
	if id == 0 or not Rules.friendId(0, id) or Players:GetPlayerByUserId(id) and not bans[tostring(id)] then
		return false, nil
	end
	Owner.unban(id)
	bans[tostring(id)] = nil
	return true, "UNBANNED"
end

-- Un evento del mondo: qui, e per tutti anche nei server che si aprono mentre dura.
local function announce(id: string, all: boolean): boolean
	local value = { id = id, at = workspace:GetServerTimeNow() }
	local kept = not all or Buffs.keep("event", value, Config.eventTiming.every)
	return Buffs.tell("event", value, all) and kept
end

local function apply(
	host: Host,
	player: Player,
	role: string,
	target: Player,
	action: string,
	a: unknown,
	b: unknown,
	c: unknown
): boolean
	if (action == "kick" or action == "ban") and Owner.is(target) then -- i reset invece valgono anche su di sé, per provare da zero
		return false
	end
	if role ~= "OWNER" and action ~= "go" and Owner.role(target) then -- fra aiutanti, e verso il creatore, niente dispetti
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

local function place(all: boolean): string
	return if all then "ALL SERVERS" else "THIS SERVER"
end

-- Detto qui, e forse non altrove: chi comanda lo deve sapere.
local function told(sent: boolean, phrase: string, all: boolean): (boolean, string)
	return sent,
		if sent
			then `{phrase} {if all then "TO" else "ON"} {place(all)}`
			else `{phrase} HERE. OTHER SERVERS DID NOT ANSWER`
end

local function run(
	host: Host,
	player: Player,
	role: string,
	action: string,
	id: unknown,
	a: unknown,
	b: unknown,
	c: unknown,
	d: unknown,
	everywhere: unknown
): (boolean, string?)
	local all = everywhere == true
	if (d ~= nil or everywhere ~= nil) and (not WIDE[action] or id ~= nil or everywhere ~= nil and not all) then
		return false, nil
	end
	if id == nil then
		if action == "message" or action == "countdown" then
			local count = action == "countdown"
			local right = if count
				then whole(b, 3, 600) and c == nil and d == nil
				else type(b) == "string" and STYLES[b] and whole(c, 1, 6) and whole(d, 3, 30)
			if not right or os.clock() - lastMessage < 1 then
				return false, nil
			end
			lastMessage = os.clock()
			local text, problem = words(player, a, 1, 80)
			if not text or not host.ready(player) then
				return false, problem
			end
			local value: any = { text = text, by = player.UserId, name = player.DisplayName, role = role }
			if count then
				value.ends = workspace:GetServerTimeNow() + (b :: number)
			else
				value.style, value.color, value.seconds = b, c, d
			end
			local sent = Buffs.tell(if count then "count" else "say", value, all)
			return told(sent, if count then "COUNTDOWN SENT" else "MESSAGE SENT", all)
		elseif action == "buff" or action == "stopbuff" or action == "stopbuffs" then
			if action == "buff" then
				local kind = Rules.buffKind(a)
				if not kind or not Rules.buffAllowed(a, b, c) or d ~= nil then
					return false, if kind then `x2 TO x{kind.most}, 1 TO {Config.buffMinutes} MINUTES` else nil
				end
				local sent = Buffs.set(kind.id, b :: number, c :: number, player, role, all)
				return told(sent, `{kind.name} x{b} STARTED ({c} MIN)`, all)
			end
			if b ~= nil or c ~= nil or d ~= nil or (action == "stopbuffs") ~= (a == nil) then
				return false, nil
			end
			local kinds = if action == "stopbuffs" then Config.buffs else { Rules.buffKind(a) }
			local sent = #kinds > 0
			for _, kind in kinds :: { any } do
				sent = Buffs.set(kind.id, 1, 0, player, role, all) and sent
			end
			return told(sent, `{if #kinds == 1 then (kinds[1] :: any).name else "ALL BUFFS"} STOPPED`, all)
		elseif action == "vfx" and type(a) == "string" and EFFECTS[a] and b == nil and c == nil and d == nil then
			return told(Buffs.tell("vfx", { name = a }, all), `{string.upper(a)} STARTED`, all)
		elseif action == "chaos" and c == nil and d == nil and Rules.chaosAllowed(a, b) then
			return Chaos.set(a :: number, b :: number, player.UserId, all)
		elseif b ~= nil or c ~= nil or d ~= nil then
			return false, nil
		end
		if action == "chaosstop" and a == nil then
			return Chaos.stop(player.UserId, all)
		elseif action == "rain" and a == nil then
			return told(Buffs.tell("rain", { at = workspace:GetServerTimeNow() }, all), "PARCEL RAIN STARTED", all)
		elseif action == "unban" and type(a) == "string" then
			local who = tonumber(a)
			if not who then
				local found, why = find(a)
				if not found then
					return false, why
				end
				who = found
			end
			return unban(who :: number)
		elseif action == "event" then
			local known = a == Config.guardianEvent.id
			for _, event in Config.events do
				known = known or event.id == a
			end
			if not known then
				return false, nil
			end
			return told(announce(a :: string, all), "EVENT STARTED", all)
		elseif action == "stopevent" and a == nil then
			local _, active = Rules.happening(workspace:GetServerTimeNow())
			if not active and not all then
				return false, "NO EVENT IS RUNNING"
			end
			return told(announce("stop", all), "EVENT STOPPED", all)
		elseif action == "restart" then
			if os.clock() - lastMessage < 1 then
				return false, nil
			end
			lastMessage = os.clock()
			local text, problem = words(player, a, 1, 80)
			if not text or not host.ready(player) then
				return false, problem
			end
			Net.Notice:FireAllClients(`SERVER RESTART · {text}`, "restart")
		elseif action == "gravity" and table.find(GRAVITY, a :: any) then
			workspace.Gravity = a :: number
		elseif action == "walk" and table.find(WALK, a :: any) then
			workspace:SetAttribute("Walk", a)
			for _, target in Players:GetPlayers() do
				local body = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
				if body and not target:GetAttribute("Speed") then -- chi ne ha scelta una sua la tiene
					body.WalkSpeed = a :: number
				end
			end
		elseif not personal(player, action, a) then
			return false, nil
		end
		return true, nil
	end
	if type(id) ~= "number" or id ~= 0 and not Rules.friendId(0, id) then
		return false, nil
	end
	if id == 0 and (action == "wipe" or role ~= "OWNER") then -- DATA RESET mai a tutti; un aiutante sceglie sempre una persona
		return false, nil
	end
	if action == "unban" and a == nil and b == nil and c == nil then
		return unban(id)
	end
	local done = false
	for _, target in Players:GetPlayers() do
		if
			(id == 0 or id == target.UserId)
			and host.ready(target)
			and apply(host, player, role, target, action, a, b, c)
		then
			done = true
		end
	end
	return done, nil
end

-- Un pass o un prodotto in regalo: a un giocatore di questo server (numero) o a chiunque abbia già giocato (nome utente).
local function give(host: Host, player: Player, who: unknown, item: unknown): (boolean, string)
	local product = if type(item) == "string" then Config.productById[item] else nil
	if not product or product.everyone then
		return false, "Choose what to give"
	end
	local id: number, name: string
	if type(who) == "string" then
		if #who < 3 or #who > 20 or string.find(who, "[^%w_]") then
			return false, "Write a valid username"
		end
		local ok, found = pcall(Players.GetUserIdFromNameAsync, Players, who)
		if not ok or type(found) ~= "number" then
			return false, `Can't find {who}`
		end
		id, name = found, who
	else
		local target = if Rules.friendId(0, who) then Players:GetPlayerByUserId(who :: number) else nil
		if not target then
			return false, "Choose a player"
		end
		id, name = target.UserId, target.DisplayName
	end
	local done, message = host.give(player, id, name, product)
	return done, message
end

local function names(ids: { number }): { [number]: string }
	local found = {}
	local ok, infos = pcall(function()
		return UserService:GetUserInfosByUserIdsAsync(ids)
	end)
	for _, info in if ok then infos else {} do
		found[info.Id] = info.DisplayName
	end
	return found
end

local rate = 60
RunService.Heartbeat:Connect(function(passed)
	rate += (1 / math.max(passed, 0.001) - rate) * 0.05
end)

-- Ciò che le schede mostrano. nil: Roblox non risponde, e il pannello lo dice.
local READ: { [string]: (Host, unknown) -> (any, string?) } = {
	logs = function()
		Staff.flush()
		local ok, entries = Staff.read("log")
		return if ok then entries or {} else nil
	end,
	admins = function()
		return Staff.admins
	end,
	codes = function()
		Staff.flush()
		local ok, book = Staff.read("codes")
		local uses = if type(book) == "table" and type(book.uses) == "table" then book.uses else {}
		local rows = {}
		for code, reward in Codes do
			table.insert(
				rows,
				{ code = code, reward = reward, uses = if ok then uses[code] or 0 else nil, on = not Staff.off[code] }
			)
		end
		table.sort(rows, function(x: any, y: any)
			return x.code < y.code
		end)
		return rows
	end,
	feedback = function()
		local ok, notes = Staff.read("feedback")
		if not ok then
			return nil
		end
		local ids, known = {}, {}
		for _, note in notes or {} do
			if not known[note.id] then
				known[note.id] = true
				table.insert(ids, note.id)
			end
		end
		local found = if #ids > 0 then names(ids) else {}
		for _, note in notes or {} do
			note.name = found[note.id] or `User {note.id}`
		end
		return notes or {}
	end,
	revenue = function()
		Staff.flush()
		local ok, saved = Staff.read("revenue")
		if not ok then
			return nil
		end
		local money: Staff.Money = saved or { total = 0, days = {}, items = {} }
		local today, week = os.time() // 86400, 0
		for day = today - 6, today do
			week += money.days[tostring(day)] or 0
		end
		local items = {}
		for id, robux in money.items do
			local product = Config.productById[id]
			table.insert(items, { name = if product then product.name else id, robux = robux })
		end
		table.sort(items, function(x: any, y: any)
			return x.robux > y.robux
		end)
		return { today = money.days[tostring(today)] or 0, week = week, total = money.total, items = items }
	end,
	perf = function()
		return {
			players = #Players:GetPlayers(),
			uptime = workspace:GetServerTimeNow() - (tonumber(workspace:GetAttribute("StartedAt")) or 0),
			memory = game:GetService("Stats"):GetTotalMemoryUsageMb(),
			rate = math.min(rate, 240),
			server = Staff.server(),
			version = game.PlaceVersion,
		}
	end,
	lookup = function(host, who)
		local id, problem = find(who)
		if not id then
			return nil, problem
		end
		local save = host.look(id)
		if not save then
			return nil, `{who} NEVER PLAYED THIS GAME`
		end
		Staff.flush()
		local ok, buys = Staff.read(`buyer_{id}`)
		local passes = {}
		for _, pass in Config.passes do
			if Rules.owns(save, pass.id) then
				table.insert(passes, pass.name)
			end
		end
		for _, buy in buys or {} do
			local product = Config.productById[buy.product]
			buy.product = if product then product.name else buy.product
		end
		return {
			id = id,
			name = who,
			here = Players:GetPlayerByUserId(id) ~= nil,
			cash = save.cash,
			force = save.force,
			golden = save.golden,
			throws = save.lifetime.throws,
			finds = Rules.discoveries(save),
			best = save.best,
			rebirths = save.rebirths,
			paradoxes = save.paradoxes,
			seen = save.lastSeen,
			passes = passes,
			buys = if ok then buys or {} else nil,
		}
	end,
}

-- Aiutanti e codici: cambiano l'archivio, e gli altri server lo rileggono.
local function manage(action: string, a: unknown, b: unknown): (boolean, string?)
	local ok, problem = false, nil :: string?
	if action == "code" and type(a) == "string" and Codes[a] and type(b) == "boolean" then
		ok, problem = Staff.switch(a, b), `{a} {if b then "ON" else "OFF"}`
	elseif action == "addadmin" and b == nil then
		local id, why = find(a)
		if not id or Owner.is({ UserId = id }) then
			return false, if id then "YOU ARE THE OWNER" else why
		end
		ok, problem = Staff.appoint(id, a :: string)
		problem = if ok then `{a} IS NOW AN ADMIN` else problem
	elseif action == "removeadmin" and b == nil and Rules.friendId(0, a) then
		ok = Staff.appoint(a :: number, nil)
		problem = if ok then "ADMIN REMOVED" else nil
	else
		return false, nil
	end
	if ok then
		Buffs.tell("staff", true, true)
	end
	return ok, if ok then problem else problem or "ROBLOX DID NOT ANSWER, TRY AGAIN"
end

local function mark()
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Admin", if Owner.role(player) == "ADMIN" then true else nil)
	end
end

local since = -math.huge
local function hear(host: Host)
	Buffs.start(host.settle, host.sync, {
		say = function(value)
			Net.Staff:FireAllClients("say", value)
		end,
		count = function(value)
			Net.Staff:FireAllClients("count", value)
		end,
		vfx = function(value)
			Net.Staff:FireAllClients("vfx", value)
		end,
		chaos = Chaos.hear,
		rain = function()
			Chaos.rain()
		end,
		event = function(value)
			-- l'ultimo vince; riletto da MemoryStore non ricomincia l'impresa
			if
				type(value) ~= "table"
				or type(value.at) ~= "number"
				or type(value.id) ~= "string"
				or value.at <= since
			then
				return
			end
			since = value.at
			if value.id == "stop" then
				Rules.stopEvent(value.at)
			elseif not Rules.startEvent(value.id, value.at) then
				return
			end
			workspace:SetAttribute("OwnerEvent", `{value.id},{value.at}`)
			host.event()
		end,
		staff = function()
			task.delay(1, function() -- il DataStore può rispondere ancora con la copia di prima
				Staff.refresh()
				mark()
			end)
		end,
	})
	Chaos.start(host.change)
	Staff.start(mark)
	Players.PlayerAdded:Connect(mark)
end

local noted: { [Player]: number } = {}
local function feedback(player: Player, text: unknown, ...: unknown)
	if select("#", ...) > 0 or os.clock() - (noted[player] or -math.huge) < 5 then
		return
	end
	noted[player] = os.clock()
	local clean, problem = words(player, text, 3, 200)
	if not clean then
		Net.Feedback:FireClient(player, false, problem)
		return
	end
	Net.Feedback:FireClient(player, Staff.note(player.UserId, clean))
end

local TYPED = { message = true, countdown = true, restart = true }
local QUICK = { OWNER = 0.1, ADMIN = 0.5 } -- secondi fra due azioni
-- Le prove su di sé non riempiono il registro.
local MINOR = { info = true, Fly = true, Invisible = true, NoAura = true, NoHalo = true, speed = true, jump = true }
local busy: { [Player]: boolean } = {}
local last: { [Player]: number } = {}
local asked: { [Player]: number } = {}

local READS, WINDOW = 30, 60 -- letture del DataStore al minuto: oltre, Roblox le metterebbe in coda
local STORED = { logs = true, codes = true, feedback = true, revenue = true, lookup = true }
local reads: { number } = {}

local function spare(): boolean
	while reads[1] and os.clock() - reads[1] > WINDOW do
		table.remove(reads, 1)
	end
	if #reads >= READS then
		return false
	end
	table.insert(reads, os.clock())
	return true
end

-- La riga del registro: cosa, con che numeri, a chi.
local function describe(action: string, id: unknown, ...: unknown): string
	local parts = { string.upper(action) }
	for _, value in { ... } do
		if type(value) == "string" or type(value) == "number" then
			table.insert(parts, string.sub(tostring(value), 1, 40))
		end
	end
	if id ~= nil then
		local target = if type(id) == "number" then Players:GetPlayerByUserId(id) else nil
		table.insert(parts, `> {if id == 0 then "EVERYONE" elseif target then "@" .. target.Name else id}`)
	end
	return table.concat(parts, " ")
end

function Owner.start(host: Host)
	workspace:SetAttribute("StartedAt", workspace:GetServerTimeNow() - time())
	hear(host)
	Net.Feedback.OnServerEvent:Connect(feedback)
	TeleportService.TeleportInitFailed:Connect(function(player, result)
		if Owner.role(player) == "OWNER" then
			local full = result == Enum.TeleportResult.GameFull
			local message = if full then "THAT SERVER IS FULL" else "COULD NOT JOIN, TRY AGAIN"
			Net.Owner:FireClient(player, false, bans, "tpserver", message)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		busy[player], last[player], asked[player], noted[player], heard[player] = nil, nil, nil, nil, nil
	end)
	Net.Owner.OnServerEvent:Connect(
		function(
			player: Player,
			action: unknown,
			id: unknown,
			a: unknown,
			b: unknown,
			c: unknown,
			d: unknown,
			all: unknown,
			...: unknown
		)
			local role = Owner.role(player)
			if not role or type(action) ~= "string" or #action > 16 or select("#", ...) > 0 then
				return
			end
			if not Rules.staffMay(role, action, all) then -- di norma no
				return
			end
			if action == "info" then -- legge soltanto: non blocca le azioni e non finisce nel registro
				local read = if type(a) == "string" then READ[a] else nil
				if not read or id ~= nil or c ~= nil or d ~= nil or os.clock() - (asked[player] or -1) < 0.1 then
					return
				end
				asked[player] = os.clock()
				local ok, data, message = true, nil, "TOO MANY REQUESTS, WAIT A MINUTE"
				if not STORED[a :: string] or spare() then
					ok, data, message = pcall(read, host, b)
				end
				if player.Parent == Players and Owner.role(player) == "OWNER" then
					local known = ok and data ~= nil
					Net.Owner:FireClient(
						player,
						known,
						bans,
						"info",
						message,
						{ what = a, data = if known then data else nil }
					)
				end
				return
			end
			if not host.ready(player) or busy[player] or os.clock() - (last[player] or -1) < QUICK[role] then
				return
			end
			last[player] = os.clock()
			busy[player] = true
			local ok, done, message
			local alone = id == nil and c == nil and d == nil and all == nil
			if (action == "update" or action == "restartall") and alone and a == nil and b == nil then
				ok, done, message = pcall(Update.request, action == "restartall")
			elseif action == "give" and b == nil and c == nil and d == nil and all == nil then
				ok, done, message = pcall(give, host, player, id, a)
				message = if ok then message else "Try again in a moment"
			elseif action == "tpserver" and alone and b == nil then
				ok, done, message = pcall(join, player, a)
			elseif (action == "code" or action == "addadmin" or action == "removeadmin") and alone then
				ok, done, message = pcall(manage, action, a, b)
			else
				ok, done, message = pcall(run, host, player, role, action, id, a, b, c, d, all)
			end
			busy[player] = nil
			if not ok then
				warn("Pannello del creatore:", action, done)
				message = if type(message) == "string" then message else nil
			elseif done and not MINOR[action] then
				local text = if TYPED[action] then heard[player] else a
				Staff.log(player, role, describe(action, id, text, b, c, d), all == true)
			end
			if player.Parent == Players then
				Net.Owner:FireClient(player, ok and done == true, if role == "OWNER" then bans else {}, action, message)
			end
		end
	)
end

return Owner
