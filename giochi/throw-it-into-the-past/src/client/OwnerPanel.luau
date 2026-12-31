--!strict
-- Il pannello di chi comanda: 14 schede per il creatore, tre per gli aiutanti. Qui si chiede soltanto: ogni cosa la decide e la
-- controlla il server. Misure in pixel dallo schermo vero: i tasti non scendono mai sotto i 44.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Buffs = require(script.Parent.Buffs)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local player = Players.LocalPlayer
local function hex(code: string): Color3
	return Color3.fromHex(code)
end
local GO, STOP, ALL, HERE = hex("5BC41C"), hex("E2364B"), hex("F58A1F"), hex("22B8A6")
local BODY, CARD, FIELD, GOLD = hex("3A3F58"), hex("474C68"), hex("17182B"), hex("FFC83D")
local BLUE, PURPLE, PINK = hex("2D9BE8"), hex("8B4FE0"), hex("DE4FB8")
-- Nome, icona, colore, e se vale anche per gli altri server.
local TABS: { { name: string, icon: string, color: Color3, wide: boolean?, helper: boolean? } } = {
	{ name = "CHAOS", icon = "icon_star", color = PURPLE, wide = true }, -- TIME CHAOS e la regia a mano
	{ name = "PLAYERS", icon = "icon_friends", color = BLUE, helper = true },
	{ name = "BUFFS", icon = "icon_bolt", color = hex("F2A516"), wide = true },
	{ name = "VFX", icon = "icon_fire", color = PINK, wide = true, helper = true },
	{ name = "MESSAGES", icon = "icon_alert", color = hex("4FA83A"), wide = true, helper = true },
	{ name = "WORLD", icon = "icon_world_luck", color = hex("EE8420") },
	{ name = "LOGS", icon = "icon_book", color = hex("9A55E8") },
	{ name = "ADMINS", icon = "icon_owner", color = hex("D53FA6") },
	{ name = "ECONOMY", icon = "icon_cash", color = hex("EFA01C") },
	{ name = "LOOKUP", icon = "icon_target", color = hex("DD3A44") },
	{ name = "CODES", icon = "icon_codes", color = hex("23AD9C") },
	{ name = "FEEDBACK", icon = "icon_heart", color = hex("38A35A") },
	{ name = "REVENUE", icon = "icon_cash_3", color = hex("2F9A4C") },
	{ name = "PERF", icon = "icon_clock", color = hex("1FA7A0") },
}
local STYLES = { { "banner", "BANNER" }, { "chat", "CHAT" }, { "both", "BANNER + CHAT" } }
local EFFECTS = {
	{ "confetti", "CONFETTI", "icon_gift" },
	{ "fireworks", "FIREWORKS", "icon_rocket" },
	{ "eclipse", "ECLIPSE", "icon_golden" },
	{ "stars", "STAR RAIN", "icon_star" },
	{ "bubbles", "BUBBLES", "icon_gem" },
	{ "petals", "PETALS", "icon_sprout" },
	{ "coins", "COIN RAIN", "icon_cash" },
	{ "nova", "NOVA", "icon_comet" },
}
local GRAVE = { kick = true, ban = true, reset = true, wipe = true }
local number = EconomyMath.formatNumber

local OwnerPanel = {}

-- La levetta (o i tasti) dà la direzione, la camera quanto salire o scendere.
RunService.PreSimulation:Connect(function()
	if not player:GetAttribute("Fly") then
		return
	end
	local character, camera = player.Character, workspace.CurrentCamera
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local flight = root and root:FindFirstChild("Flight")
	local body = character and character:FindFirstChildOfClass("Humanoid")
	if flight and flight:IsA("LinearVelocity") and body and camera then
		local look, move = camera.CFrame.LookVector, body.MoveDirection
		local forward = Vector3.new(look.X, 0, look.Z)
		if forward.Magnitude > 0.001 then
			move += (look - forward.Unit) * move:Dot(forward.Unit)
		end
		flight.VectorVelocity = if Ui.window or camera.CameraType == Enum.CameraType.Scriptable
			then Vector3.zero
			else move * (tonumber(flight:GetAttribute("Speed")) or 0)
	end
end)

local bans: { [string]: string } = {}
local data: { [string]: any } = {}
local problems: { [string]: string } = {}
local reply: ((boolean, string, string?, any) -> ())?
Net.Owner.OnClientEvent:Connect(
	function(ok: boolean, list: { [string]: string }, action: string, phrase: string?, info: any)
		bans = list
		if type(info) == "table" then
			data[info.what] = info.data
			problems[info.what] = if ok then nil else phrase or "NOT AVAILABLE NOW"
		end
		if reply then
			reply(ok, action, phrase, info)
		end
	end
)

-- Restano da un'apertura all'altra.
local current, target, all = 1, player.UserId, false
local length, wait = 30, 0 -- di TIME CHAOS, in minuti
local object, era, mark, good, style, color = 1, 1, 1, 1, 3, 1
local typed: { [string]: string } = { seconds = "8", count = "10", minutes = "15" }
local friends: { string }, friendsAt = {}, -math.huge -- amici che giocano in un altro server, e quando li si è chiesti
local goods: { Config.Product } = {}
for _, product in Config.products do
	if not product.everyone then
		table.insert(goods, product)
	end
end

local function ago(at: unknown): string
	return Rules.ago(math.max(0, workspace:GetServerTimeNow() - (tonumber(at) or 0)))
end

local function called(id: number): string
	local other = Players:GetPlayerByUserId(id)
	return if id == 0 then "EVERYONE HERE" elseif other then "@" .. other.Name else "NOBODY"
end

local resized: RBXScriptConnection?
function OwnerPanel.open()
	local owner = player:GetAttribute("Owner") == true
	if not owner and not player:GetAttribute("Admin") then
		return
	end
	if not owner then
		all = false
		if not TABS[current].helper then
			current = 5
		end
	end
	local touch = UserInputService.TouchEnabled
	local panel = Ui.panel("OwnerPanel", "OWNER", STOP, "icon_owner", "👑")
	panel.AutoLocalize = false
	for _, item in panel:GetChildren() do -- la finestra del gioco, con un'altra faccia
		if item.Name ~= "Close" and not item:IsA("UIScale") then
			item:Destroy()
		end
	end
	local screen = Ui.gui.AbsoluteSize * (if GuiService.ViewportDisplaySize == Enum.DisplaySize.Large then 0.95 else 1)
	local phone = screen.Y < 520
	local H = screen.Y * (if phone then 0.97 else 0.9)
	local W = math.min(screen.X * 0.97, H * (if phone then 2.5 else 1.75))
	H = math.min(H, W / 1.25)
	panel.Size = UDim2.fromOffset(W, H)
	local ROW, GAP = math.max(44, H * 0.064), math.max(6, H * 0.011)
	local HEAD, FOOT = math.max(48, H * 0.105), math.max(24, H * 0.05)
	local SIDE = math.max(148, W * 0.2)
	local WIDE = W - SIDE - GAP * 2.5
	local TALL = H - HEAD - FOOT - GAP * 2
	local offset = UDim2.fromOffset

	local function edge(item: Instance): UIStroke
		for _, child in item:GetChildren() do
			if child:IsA("UIStroke") and child.Name ~= "Rim" then
				return child
			end
		end
		error("senza bordo")
	end
	local function box(parent: Instance, name: string, x: number, y: number, w: number, h: number, tint: Color3): Frame
		local frame: Frame = Ui.make("Frame", {
			Name = name,
			Position = offset(x, y),
			Size = offset(w, h),
			BackgroundColor3 = tint,
		}, parent)
		Ui.round(frame, 0.1, 2)
		return frame
	end

	local under = box(panel, "Body", 0, HEAD * 0.5, W, H - HEAD * 0.5, BODY)
	Ui.make("UIGradient", { Rotation = 90, Color = ColorSequence.new(hex("FFFFFF"), hex("C9D2F2")) }, under)
	local head = box(panel, "Head", 0, 0, W, HEAD, Ui.WHITE)
	local red, lit = hex("D8262F"), hex("F0525A")
	Ui.make("UIGradient", { -- le bande oblique lucide
		Rotation = 24,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, red),
			ColorSequenceKeypoint.new(0.56, red),
			ColorSequenceKeypoint.new(0.565, lit),
			ColorSequenceKeypoint.new(0.66, lit),
			ColorSequenceKeypoint.new(0.665, red),
			ColorSequenceKeypoint.new(0.68, red),
			ColorSequenceKeypoint.new(0.685, lit),
			ColorSequenceKeypoint.new(0.715, lit),
			ColorSequenceKeypoint.new(0.72, red),
			ColorSequenceKeypoint.new(1, red),
		}),
	}, head)
	Ui.sticker(head, "icon_owner", "👑", HEAD * 0.62 / W, 0.46, 1.05).Rotation = -5
	local name = Ui.title(head, HEAD * 1.2 / W, 0.14, 0.33, 0.7)
	name.Text = if owner then "OWNER PANEL" else "ADMIN PANEL"
	name.TextXAlignment = Enum.TextXAlignment.Left
	local tag = box(head, "Role", W * 0.45, HEAD * 0.2, W * 0.13, HEAD * 0.56, BLUE)
	Ui.gloss(tag :: any, 0.1)
	Ui.title(tag, 0.08, 0.16, 0.84, 0.64).Text = if owner then "OWNER" else "ADMIN"
	local cross = panel:FindFirstChild("Close") :: TextButton
	local big = math.max(44, HEAD * 0.82)
	cross.Size, cross.Position = offset(big, big), offset(W - big / 2 - HEAD * 0.09, HEAD * 0.48)
	local where = Ui.button(panel, "Scope", offset(W * 0.66, HEAD * 0.48 - big / 2), offset(W * 0.32 - big, big), HERE)
	local whereWords = Ui.title(where, 0.2, 0.2, 0.72, 0.58)
	local whereGem = Ui.sticker(where, "icon_gem", "💎", 0.11, 0.48, 0.6)

	local column: ScrollingFrame = Ui.make("ScrollingFrame", {
		Name = "Tabs",
		Position = offset(0, HEAD + GAP * 0.6),
		Size = offset(SIDE, H - HEAD - GAP * 1.2),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = if phone then 4 else 0,
		ScrollBarImageColor3 = hex("AEB9E8"),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Selectable = false,
	}, panel)
	local pageFrame: ScrollingFrame = Ui.make("ScrollingFrame", {
		Name = "Page",
		Position = offset(SIDE + GAP, HEAD + GAP),
		Size = offset(WIDE + GAP, TALL),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = math.max(5, GAP * 0.7),
		ScrollBarImageColor3 = hex("AEB9E8"),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Selectable = false,
	}, panel)
	WIDE -= GAP * 0.6
	local foot = box(panel, "Reach", SIDE + GAP, H - FOOT - GAP * 0.3, W * 0.13, FOOT * 0.86, HERE)
	local footWords = Ui.text(foot, 0.07, 0.14, 0.86, 0.72)
	local status = Ui.text(panel, 0, 0, 1, 1)
	status.Name = "Status"
	status.Position = offset(SIDE + GAP * 2 + W * 0.13, H - FOOT - GAP * 0.3)
	status.Size = offset(W - SIDE - W * 0.13 - GAP * 3, FOOT * 0.86)
	status.TextXAlignment, status.TextColor3 = Enum.TextXAlignment.Left, GOLD
	local live: { () -> () } = {} -- ciò che cambia da solo mentre si guarda
	local draw: () -> ()

	local function tell(words: string, ok: boolean?, wide: boolean?)
		status.Text = words
		status.TextColor3 = if ok == false then hex("FF9C9C") else GOLD
		foot.BackgroundColor3 = if wide then ALL else HERE
		footWords.Text = if wide then "ALL SERVERS" else "THIS SERVER"
	end
	local function scope()
		local wide = TABS[current].wide == true
		where.BackgroundColor3 = if all then ALL else HERE
		whereWords.Text = if all then "ALL SERVERS" else "THIS SERVER"
		whereGem.Visible = all
		tell(
			if not wide
				then "THIS PAGE ALWAYS STAYS ON THIS SERVER"
				elseif all then "CHAOS KEYS, BUFFS, VFX AND MESSAGES NOW GO TO EVERY SERVER"
				else "ACTIONS STAY ON THIS SERVER",
			true,
			all and wide
		)
	end

	-- Una scheda è fatta di riquadri, un riquadro di righe, una riga di caselle larghe in proporzione.
	local y = 0
	type Card = { frame: Frame, y: number, w: number }
	local function fit(card: Card, top: number)
		card.frame.Size = offset(card.w, card.y + GAP * 0.4)
		pageFrame.CanvasSize = offset(0, top + card.y + GAP + (if touch then TALL * 0.5 else 0)) -- sopra la tastiera
	end
	local function card(heading: string?, tint: Color3?, x: number?, top: number?, w: number?): Card
		local frame = box(pageFrame, "Card", x or 2, top or y, w or WIDE - 4, 10, tint or CARD)
		local made: Card = { frame = frame, y = GAP, w = w or WIDE - 4 }
		if heading then
			local words = Ui.title(frame, 0, 0, 1, 1)
			words.Position, words.Size = offset(GAP * 1.4, GAP * 0.8), offset(made.w * 0.6, ROW * 0.55)
			words.Text, words.TextColor3 = heading, GOLD
			words.TextXAlignment = Enum.TextXAlignment.Left
			made.y = ROW * 0.55 + GAP * 1.6
		end
		return made
	end
	local function line(into: Card, shares: { number }, height: number?): { Frame }
		local total, x = 0, GAP * 1.2
		for _, share in shares do
			total += share
		end
		local room, tall = into.w - GAP * 1.4, ROW * (height or 1)
		local slots = {}
		for index, share in shares do
			local w = room * share / total
			slots[index] = Ui.make("Frame", {
				Position = offset(x, into.y),
				Size = offset(w - GAP, tall),
				BackgroundTransparency = 1,
			}, into.frame)
			x += w
		end
		into.y += tall + GAP
		return slots
	end
	local function done(into: Card)
		fit(into, y)
		y += into.y + GAP * 1.4
	end
	local function say(slot: Instance, words: string, tint: Color3?, left: boolean?, h: number?): TextLabel
		local tall = h or 0.56
		local label = Ui.text(slot, 0, 0.5 - tall / 2, 1, tall)
		label.Text, label.TextColor3 = words, tint or Ui.WHITE
		label.TextXAlignment = if left then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
		return label
	end
	local function key(
		slot: Instance,
		id: string,
		words: string,
		tint: Color3,
		press: () -> (),
		art: string?
	): TextButton
		local button = Ui.button(slot, id, UDim2.new(), UDim2.fromScale(1, 1), tint)
		if art then
			Ui.sticker(button, art, "⭐", 0.17, 0.48, 0.72)
		end
		local label = Ui.title(button, if art then 0.31 else 0.07, 0.24, if art then 0.64 else 0.86, 0.5)
		label.Name = "Words"
		Ui.symbol(label, words)
		button.Activated:Connect(function()
			press()
		end)
		return button
	end
	local function write(slot: Instance, id: string, hint: string, digits: number?, lines: boolean?): TextBox
		local field: TextBox = Ui.make("TextBox", {
			Name = id,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = FIELD,
			TextColor3 = Ui.WHITE,
			Font = Enum.Font.FredokaOne,
			TextSize = ROW * 0.42,
			TextWrapped = lines == true,
			TextTruncate = if lines then Enum.TextTruncate.None else Enum.TextTruncate.AtEnd,
			TextXAlignment = if digits then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left,
			TextYAlignment = if lines then Enum.TextYAlignment.Top else Enum.TextYAlignment.Center,
			PlaceholderText = hint,
			PlaceholderColor3 = hex("8C92B5"),
			Text = typed[id] or "",
			ClearTextOnFocus = false,
		}, slot)
		Ui.round(field, 0.1, 2)
		Ui.field(field)
		local pad = UDim.new(0, if digits then 2 else GAP * 1.2)
		Ui.make("UIPadding", {
			PaddingLeft = pad,
			PaddingRight = pad,
			PaddingTop = UDim.new(0, if lines then GAP else 0),
		}, field)
		field:GetPropertyChangedSignal("Text"):Connect(function()
			if digits then
				local clean = string.sub(string.gsub(field.Text, "%D", ""), 1, digits)
				if clean ~= field.Text then
					field.Text = clean
					return
				end
			end
			typed[id] = field.Text
		end)
		if touch then
			field.Focused:Connect(function() -- la tastiera copre la metà di sotto
				local above = field.AbsolutePosition.Y - pageFrame.AbsolutePosition.Y
				pageFrame.CanvasPosition += Vector2.new(0, above - GAP)
			end)
		end
		return field
	end
	local function badge(into: Card)
		local w = math.max(ROW * 2.3, into.w * 0.17)
		local mark_ = box(into.frame, "Where", into.w - w - GAP, GAP * 0.8, w, ROW * 0.55, if all then ALL else HERE)
		Ui.text(mark_, 0.08, 0.16, 0.84, 0.68).Text = if all then "ALL SERVERS" else "THIS SERVER"
	end
	local function pick(into: Card, id: string, words: string, change: (number) -> (), art: string?)
		local slots = line(into, if art then { 1, 5, 1, 1.4 } else { 1, 5, 1 })
		for place, step in { [1] = -1, [3] = 1 } do
			key(
				slots[place],
				id .. (if step < 0 then "Prev" else "Next"),
				if step < 0 then "◀" else "▶",
				BLUE,
				function()
					change(step)
					draw()
				end
			)
		end
		box(slots[2], "Value", 0, 0, slots[2].Size.X.Offset, ROW, FIELD)
		say(slots[2], words).ZIndex = 2
		if art then
			Ui.sticker(slots[4], art, "⭐", 0.5, 0.5, 1)
		end
	end
	local function turn(value: number, step: number, count: number): number
		return (value - 1 + step) % count + 1
	end

	-- Le cose gravi chiedono: a chi e quanto.
	local ask: Frame?
	local function unask()
		if ask then
			ask:Destroy()
			ask = nil
		end
		pageFrame.Visible = true
	end
	local function confirm(question: string, send: () -> (), tint: Color3?)
		unask()
		pageFrame.Visible = false
		local made = box(panel, "Ask", SIDE + GAP, HEAD + GAP, WIDE, TALL, CARD)
		ask = made
		local words = Ui.title(made, 0.06, 0.1, 0.88, 0.3)
		words.Name, words.Text, words.TextColor3 = "Question", question, GOLD
		words.TextWrapped = true
		Ui.text(made, 0.2, 0.43, 0.6, 0.09).Text = "Are you sure?"
		local tall = math.max(ROW, TALL * 0.14)
		for index, choice in { { "Cancel", "CANCEL" }, { "Confirm", "CONFIRM" } } do
			local slot = Ui.make("Frame", {
				Position = offset(WIDE * (0.08 + (index - 1) * 0.44), TALL * 0.62),
				Size = offset(WIDE * 0.4, tall),
				BackgroundTransparency = 1,
			}, made)
			key(slot, choice[1], choice[2], if index == 1 then BLUE else tint or STOP, function()
				unask()
				if index == 2 then
					tell("SENDING...", true, all and TABS[current].wide)
					send()
				end
			end)
		end
	end
	local function toAll(...: unknown) -- a chi arriva lo decide il tasto in alto
		local a, b, c, d, e = ...
		tell("SENDING...", true, all)
		Net.Owner:FireServer(a, nil, b, c, d, e, if all then true else nil)
	end
	local function act(slot: Instance, action: string, words: string, tint: Color3, a: number?, b: number?, c: number?)
		key(slot, action .. tostring(a or ""), words, tint, function()
			local id = target
			local function send()
				tell("SENDING...")
				Net.Owner:FireServer(action, id, a, b, c)
			end
			if id == 0 or GRAVE[action] then
				confirm(`{words} for {called(id)}?`, send)
			else
				send()
			end
		end)
	end

	local function people(heading: string)
		local into = card(heading)
		local ids = if owner then { 0 } else {}
		for _, guest in Players:GetPlayers() do
			table.insert(ids, guest.UserId)
		end
		if not table.find(ids, target) then
			target = player.UserId
		end
		local per = if WIDE >= 800 then 4 else 3
		for from = 1, #ids, per do
			local slots = line(into, table.create(per, 1))
			for index = from, math.min(from + per - 1, #ids) do
				local id = ids[index]
				local chip = key(
					slots[index - from + 1],
					`Player{id}`,
					if id == 0 then "EVERYONE" else called(id),
					if id == target then GO else hex("5F668C"),
					function()
						target = id
						draw()
					end
				)
				if id == target then
					edge(chip).Color = Ui.WHITE
				end
				local words = chip:FindFirstChild("Words") :: TextLabel
				words.Position, words.Size = UDim2.new(0, ROW, 0.24, 0), UDim2.new(1, -ROW - GAP, 0.5, 0)
				words.TextXAlignment = Enum.TextXAlignment.Left
				if id == 0 then
					Ui.sticker(chip, "icon_friends", "👥", 0, 0.48, 0.72).Position = UDim2.new(0, ROW * 0.52, 0.48, 0)
				else
					Buffs.face(chip, id, {
						Name = "Face",
						ZIndex = 3,
						Position = offset(ROW * 0.16, ROW * 0.13),
						Size = offset(ROW * 0.7, ROW * 0.7),
					})
				end
			end
		end
		done(into)
	end

	local ASK = { "logs", "admins", "codes", "feedback", "revenue", "perf" }
	local waiting = 0
	local function fetch(what: string)
		waiting = os.clock()
		Net.Owner:FireServer("info", nil, what, if what == "lookup" then typed.lookup else nil)
	end
	-- Ciò che chiede al server: intanto lo dice, e se non arriva dice anche quello.
	local function loaded(what: string, into: Card): any
		local value = data[what]
		if value == nil then
			say(line(into, { 1 })[1], problems[what] or "LOADING...", hex("C6CCEA"))
			done(into)
		end
		return value
	end
	local function rows(into: Card, words: string, tint: Color3?, right: string?)
		local slots = line(into, if right then { 7, 3 } else { 1 }, 0.62)
		into.y -= GAP * 0.6
		say(slots[1], words, tint, true, 0.72)
		if right then
			say(slots[2], right, GOLD, false, 0.72).TextXAlignment = Enum.TextXAlignment.Right
		end
	end

	local pages: { [string]: () -> () } = {}
	local go: (string) -> () -- apre un'altra scheda
	function pages.PLAYERS()
		people("PLAYERS")
		local into = card(called(target))
		local slots = line(into, { 1, 1, 1, 1, 1 })
		act(slots[1], "go", "GO TO", BLUE)
		act(slots[2], "bring", "BRING HERE", BLUE)
		act(slots[3], "freeze", "FREEZE", HERE)
		act(slots[4], "unfreeze", "UNFREEZE", HERE)
		act(slots[5], "kick", "KICK", STOP)
		if owner then
			slots = line(into, { 1, 1, 1, 1, 1 })
			act(slots[1], "ban", "BAN 1 DAY", STOP, 1)
			act(slots[2], "ban", "BAN 7 DAYS", STOP, 7)
			act(slots[3], "ban", "BAN FOREVER", STOP, -1)
			act(slots[4], "reset", "RESET PROGRESS", STOP)
			key(slots[5], "wipe", "DATA RESET", STOP, function()
				if target == 0 then
					tell("PICK ONE PLAYER, NEVER EVERYONE", false)
					return
				end
				local id = target
				confirm(`DELETE EVERYTHING {called(id)} HAS, passes and boosts too? It can't be undone.`, function()
					Net.Owner:FireServer("wipe", id)
				end)
			end)
		end
		done(into)
		if not owner then
			return
		end
		into = card("TP SERVER: JOIN A PLAYER IN ANOTHER SERVER")
		slots = line(into, { 5, 2 })
		write(slots[1], "join", "Username")
		local function join(who: string)
			tell("SEARCHING...")
			Net.Owner:FireServer("tpserver", nil, who)
		end
		key(slots[2], "TpServer", "TP SERVER", GO, function()
			join(typed.join or "")
		end)
		for from = 1, #friends, 3 do
			slots = line(into, { 1, 1, 1 })
			for index = from, math.min(from + 2, #friends) do
				key(slots[index - from + 1], `Join{friends[index]}`, `@{friends[index]}`, BLUE, function()
					join(friends[index])
				end)
			end
		end
		done(into)
		if os.clock() - friendsAt > 30 then -- Roblox tiene la risposta per 30 secondi
			friendsAt = os.clock()
			task.spawn(function()
				local ok, online = pcall(player.GetFriendsOnlineAsync, player, 200)
				local found = {}
				for _, friend in if ok then online :: { any } else {} do
					if friend.PlaceId == game.PlaceId and not Players:GetPlayerByUserId(friend.VisitorId) then
						table.insert(found, friend.UserName)
					end
				end
				local same = table.concat(found, " ") == table.concat(friends, " ")
				friends = found
				if not same and panel.Parent and TABS[current].name == "PLAYERS" and not ask then
					draw()
				end
			end)
		end
		into = card("GIFTS")
		slots = line(into, { 1, 1, 1, 1, 1 })
		act(slots[1], "ages", "ALL AGES", PURPLE)
		act(slots[2], "glasses", "ALL HOURGLASSES", PURPLE)
		act(slots[3], "trails", "ALL TRAILS", PURPLE)
		act(slots[4], "pen", "BEST PEN", PURPLE)
		act(slots[5], "throw", "BEST THROW", PURPLE)
		slots = line(into, { 1, 1, 1 })
		act(slots[1], "luck", "LUCK x2 · 15 MIN", GO, 900)
		act(slots[2], "luck", "LUCK x2 · 1 HOUR", GO, 3600)
		act(slots[3], "luck", "LUCK x2 · 4 HOURS", GO, 14400)
		done(into)
		into = card("GIVE PASS")
		local product = goods[good]
		pick(into, "Good", product.name, function(step)
			good = turn(good, step, #goods)
		end, product.icon)
		slots = line(into, { 5, 3 })
		write(slots[1], "username", "Or type a username (offline too)")
		key(slots[2], "Give", "GIVE", GO, function()
			local typing = string.match(typed.username or "", "[%w_]+")
			local who: string | number = typing or target
			if who == 0 then
				tell("PICK ONE PLAYER", false)
				Sound.play("nope")
				return
			end
			confirm(`GIVE {product.name} to {if typing then "@" .. typing else called(target)}?`, function()
				Net.Owner:FireServer("give", who, product.id)
			end, GO)
		end)
		done(into)
		into = card("GIVE FIND")
		pick(into, "Object", Config.objects[object].name, function(step)
			object = turn(object, step, #Config.objects)
		end, `{Config.objects[object].id}_{Config.eras[era].id}`)
		pick(into, "Age", Config.eras[era].name, function(step)
			era = turn(era, step, #Config.eras)
		end)
		pick(into, "Mark", Config.marks[mark].id, function(step)
			mark = turn(mark, step, #Config.marks)
		end)
		key(line(into, { 1 })[1], "find", "GIVE FIND", GO, function()
			local id, a, b, c = target, object, era, mark
			local function send()
				Net.Owner:FireServer("find", id, a, b, c)
			end
			if id == 0 then
				confirm(`GIVE {Config.objects[a].name} to {called(id)}?`, send, GO)
			else
				send()
			end
		end)
		done(into)
		into = card("BANS")
		slots = line(into, { 5, 3 })
		write(slots[1], "banned", "Username or id (old bans too)")
		key(slots[2], "UnbanName", "UNBAN", GO, function()
			Net.Owner:FireServer("unban", nil, typed.banned or "")
		end)
		if next(bans) == nil then
			say(line(into, { 1 })[1], "No bans from this server", hex("C6CCEA"))
		end
		for id, banned in bans do
			slots = line(into, { 5, 2 })
			say(slots[1], "@" .. banned, nil, true)
			key(slots[2], "Unban", "UNBAN", GO, function()
				Net.Owner:FireServer("unban", tonumber(id))
			end)
		end
		done(into)
	end

	function pages.BUFFS()
		local bar = card(nil, BODY)
		bar.frame.BackgroundTransparency = 1
		edge(bar.frame).Enabled = false
		bar.y = 0
		local slots = line(bar, { 3, 2.4, 2.2, 1.9, 1.2 })
		Ui.title(slots[1], 0, 0.2, 1, 0.6).Text = "SERVER BUFFS"
		(slots[1]:FindFirstChildOfClass("TextLabel") :: TextLabel).TextColor3 = GOLD
		local reach = box(slots[2], "Where", 0, ROW * 0.2, slots[2].Size.X.Offset, ROW * 0.6, if all then ALL else HERE)
		Ui.text(reach, 0.08, 0.16, 0.84, 0.68).Text = if all then "ALL SERVERS" else "THIS SERVER"
		key(slots[3], "StopAll", "STOP ALL", STOP, function()
			toAll("stopbuffs")
		end)
		say(slots[4], "MINUTES").TextXAlignment = Enum.TextXAlignment.Right
		write(slots[5], "minutes", "15", 3)
		done(bar)
		y -= GAP
		local per = if WIDE >= 800 then 3 else 2
		local w = (WIDE - 4 - (per - 1) * GAP) / per
		local tallest = 0
		for index, kind in Config.buffs do
			local place = (index - 1) % per
			if place == 0 and index > 1 then
				y += tallest + GAP * 1.4
			end
			local into = card(nil, hex("F3BC3E"), 2 + place * (w + GAP), y, w)
			into.frame.Name = `Buff_{kind.id}`
			edge(into.frame).Color = hex("E8622A")
			local art = ROW * 0.95
			Ui.sticker(into.frame, kind.icon, "⭐", 0, 0, 1).Size = offset(art, art)
			local sticker = into.frame:GetChildren()[#into.frame:GetChildren()] :: Frame
			sticker.SizeConstraint = Enum.SizeConstraint.RelativeXY
			sticker.Position = offset(GAP + art / 2, GAP + art / 2)
			local function words(top: number, tall: number, text: string, bold: boolean?): TextLabel
				local label = if bold then Ui.title(into.frame, 0, 0, 1, 1) else Ui.text(into.frame, 0, 0, 1, 1)
				label.Position, label.Size = offset(art + GAP * 2, top), offset(w - art - GAP * 3, tall)
				label.Text, label.TextXAlignment = text, Enum.TextXAlignment.Left
				return label
			end
			words(GAP * 0.7, ROW * 0.5, kind.name, true)
			words(GAP + ROW * 0.52, ROW * 0.36, `{kind.text} (max x{kind.most})`)
			local state = words(GAP * 1.2 + ROW * 0.92, ROW * 0.42, "OFF")
			state.Name = "State"
			state.Position, state.Size = offset(GAP, GAP * 1.2 + ROW * 0.92), offset(w - GAP * 2, ROW * 0.42)
			state.TextXAlignment = Enum.TextXAlignment.Center
			local function look()
				local buff = Buffs.read(kind.id)
				state.TextColor3 = if buff then hex("7CFF4A") else Ui.WHITE
				state.Text = if buff
					then `RUNNING x{buff.factor} {Buffs.clock(buff.ends - workspace:GetServerTimeNow())} · {buff.name}{if buff.all
						then " (ALL)"
						else ""}`
					else "OFF"
			end
			look()
			table.insert(live, look)
			into.y = GAP * 1.6 + ROW * 1.34
			local id = `x_{kind.id}`
			typed[id] = typed[id] or "2"
			slots = line(into, { 1, 1, 1, 1, 1 })
			local quick: { [string]: UIStroke } = {}
			local field: TextBox
			for spot, factor in kind.quick do
				local button = key(slots[spot], `{kind.id}{factor}`, `x{factor}`, GO, function()
					typed[id] = tostring(factor)
					field.Text = tostring(factor) -- `slots` intanto è la riga di START e STOP
				end)
				quick[tostring(factor)] = edge(button)
			end
			field = write(slots[5], id, "2", 3)
			local function chosen()
				for factor, stroke in quick do
					stroke.Color = if factor == field.Text then Ui.WHITE else Ui.DARK
				end
			end
			field:GetPropertyChangedSignal("Text"):Connect(chosen)
			chosen()
			slots = line(into, { 1, 1 })
			key(slots[1], `Start_{kind.id}`, "START", GO, function()
				local factor, minutes = tonumber(typed[id]) or 0, tonumber(typed.minutes) or 0
				local function send()
					toAll("buff", kind.id, factor, minutes)
				end
				if all and factor > 10 then
					confirm(`{kind.name} x{factor} for {minutes} minutes on ALL SERVERS?`, send)
				else
					send()
				end
			end)
			key(slots[2], `Stop_{kind.id}`, "STOP", STOP, function()
				toAll("stopbuff", kind.id)
			end)
			tallest = into.y
			fit(into, y)
		end
	end

	function pages.VFX()
		local into = card("EFFECTS")
		badge(into)
		for from = 1, #EFFECTS, 4 do
			local slots = line(into, { 1, 1, 1, 1 }, 1.25)
			for index = from, from + 3 do
				local effect = EFFECTS[index]
				key(slots[index - from + 1], effect[1], effect[2], PINK, function()
					toAll("vfx", effect[1])
				end, effect[3])
			end
		end
		say(line(into, { 1 }, 0.6)[1], "Everyone sees it around their own character", hex("C6CCEA"), true)
		done(into)
	end

	function pages.CHAOS()
		local into = card("TIME CHAOS")
		local state = say(line(into, { 1 }, 0.7)[1], "OFF", nil, false, 0.8)
		state.Name = "ChaosState"
		local function look()
			local text = workspace:GetAttribute("Chaos")
			local start, duration = string.match(if type(text) == "string" then text else "", "^([%d.]+),(%d+)$")
			local phase: number?, left = nil, 0
			if start and duration then
				phase, left =
					Rules.chaos(tonumber(start) :: number, tonumber(duration) :: number, workspace:GetServerTimeNow())
			end
			state.TextColor3 = if phase then hex("7CFF4A") else Ui.WHITE
			state.Text = if not phase
				then "OFF"
				elseif phase == 0 then `STARTS IN {Buffs.clock(left)}`
				else `{Config.chaos.phases[phase].name} · LUCK x{Config.chaos.phases[phase].luck} · NEXT IN {Buffs.clock(
					left
				)}`
		end
		look()
		table.insert(live, look)
		local function choose(heading: string, id: string, list: { number }, value: number, pickIt: (number) -> ())
			local slots = line(into, { 1.6, 1, 1, 1, 1 })
			say(slots[1], heading, nil, true)
			for index, minutes in list do
				key(
					slots[index + 1],
					`{id}{minutes}`,
					if minutes == 0 then "NOW" else `{minutes} MIN`,
					if minutes == value then GO else BLUE,
					function()
						pickIt(minutes)
						draw()
					end
				)
			end
		end
		choose("LASTS", "Length", Config.chaos.lengths, length, function(minutes)
			length = minutes
		end)
		choose("STARTS", "Wait", Config.chaos.waits, wait, function(minutes)
			wait = minutes
		end)
		key(line(into, { 1 }, 1.7)[1], "ChaosStart", "START TIME CHAOS", GO, function()
			local when = if wait == 0 then "now" else `in {wait} minutes`
			confirm(
				`TIME CHAOS on {if all then "ALL SERVERS" else "THIS SERVER"}, {when}, for {length} minutes?`,
				function()
					toAll("chaos", length, wait)
				end,
				GO
			)
		end, "icon_star")
		key(line(into, { 1 })[1], "ChaosStop", "STOP TIME CHAOS", STOP, function()
			local where = if all then "ALL SERVERS" else "THIS SERVER"
			confirm(`Stop TIME CHAOS on {where}? Nobody gets the presence reward.`, function()
				toAll("chaosstop")
			end)
		end)
		done(into)
		into = card("DIRECTOR")
		badge(into)
		local now = say(line(into, { 1 }, 0.6)[1], "", hex("C6CCEA"), true)
		now.Name = "Now"
		local function running()
			local event, active, left = Rules.happening(workspace:GetServerTimeNow())
			now.Text = if active
				then `ON NOW: {event.name} {Buffs.clock(left)}`
				else `NEXT EVENT: {event.name} {Buffs.clock(left)}`
		end
		running()
		table.insert(live, running)
		local events: { any } = table.clone(Config.events) :: any
		table.insert(events, Config.guardianEvent)
		for from = 1, #events, 3 do
			local slots = line(into, { 1, 1, 1 }, 1.2)
			for index = from, math.min(from + 2, #events) do
				local event = events[index]
				key(slots[index - from + 1], event.id, event.name, hex(event.color), function()
					toAll("event", event.id)
				end)
			end
		end
		local slots = line(into, { 1, 1 }, 1.2)
		key(slots[1], "Rain", "PARCEL RAIN", ALL, function()
			toAll("rain")
		end, "icon_gift")
		key(slots[2], "StopEvent", "STOP THE EVENT", STOP, function()
			toAll("stopevent")
		end)
		slots = line(into, { 1, 1 })
		for index, name in { "VFX", "MESSAGES" } do
			key(slots[index], `Go{name}`, `{if index == 1 then "EFFECTS" else name} ▶`, BLUE, function()
				go(name)
			end)
		end
		done(into)
	end

	function pages.MESSAGES()
		local into = card("GLOBAL MESSAGE")
		badge(into)
		write(line(into, { 1 }, if phone then 1.3 else 2.6)[1], "message", "Write to everyone", nil, true)
		local slots = line(into, { 2.2, 1, 4, 1, 2.2, 1.3 })
		say(slots[1], "SHOW AS", nil, true)
		for place, step in { [2] = -1, [4] = 1 } do
			key(
				slots[place],
				if step < 0 then "StylePrev" else "StyleNext",
				if step < 0 then "◀" else "▶",
				hex("8C92B5"),
				function()
					style = turn(style, step, #STYLES)
					draw()
				end
			)
		end
		box(slots[3], "Style", 0, 0, slots[3].Size.X.Offset, ROW, FIELD)
		say(slots[3], STYLES[style][2]).ZIndex = 2
		say(slots[5], "SECONDS").TextXAlignment = Enum.TextXAlignment.Right
		write(slots[6], "seconds", "8", 2)
		slots = line(into, { 2.2, 1, 1, 1, 1, 1, 1, 3.5 })
		say(slots[1], "COLOUR", nil, true)
		for index, code in Buffs.COLORS do
			local swatch = Ui.button(slots[index + 1], `Colour{index}`, UDim2.new(), UDim2.fromScale(1, 1), hex(code))
			if index == color then
				edge(swatch).Color = Ui.WHITE
				Ui.sticker(swatch, "icon_check", "✅", 0.5, 0.48, 0.6)
			end
			swatch.Activated:Connect(function()
				color = index
				draw()
			end)
		end
		slots = line(into, { 5, 4 })
		key(slots[2], "Send", if all then "SEND TO ALL SERVERS" else "SEND TO THIS SERVER", GO, function()
			toAll("message", typed.message or "", STYLES[style][1], color, tonumber(typed.seconds) or 8)
		end)
		done(into)
		into = card("COUNTDOWN")
		slots = line(into, { 5, 1.6, 1.1, 3.4 })
		write(slots[1], "after", "Text after the countdown (e.g. ADMIN ABUSE!)")
		say(slots[2], "SECONDS").TextXAlignment = Enum.TextXAlignment.Right
		write(slots[3], "count", "10", 3)
		key(slots[4], "Count", if all then "START ON ALL SERVERS" else "START ON THIS SERVER", ALL, function()
			toAll("countdown", typed.after or "", tonumber(typed.count) or 10)
		end)
		done(into)
		into = card(nil, BODY)
		into.frame.BackgroundTransparency = 1
		edge(into.frame).Enabled = false
		into.y = 0
		say(
			line(into, { 1 }, 0.5)[1],
			"Text is filtered by Roblox. The switch at the top decides: this server or all servers.",
			nil,
			true,
			0.8
		)
		done(into)
	end

	function pages.WORLD()
		local into = card("GRAVITY")
		local slots = line(into, { 1, 1, 1, 1 })
		for index, choice in { { 196.2, "NORMAL" }, { 100, "LOW" }, { 50, "MOON" }, { 25, "SPACE" } } do
			local on = math.abs(workspace.Gravity - (choice[1] :: number)) < 0.1
			key(slots[index], `Gravity{choice[1]}`, choice[2] :: string, if on then GO else BLUE, function()
				Net.Owner:FireServer("gravity", nil, choice[1])
			end)
		end
		done(into)
		into = card("WALK SPEED")
		slots = line(into, { 1, 1, 1, 1 })
		for index, speed in { 16, 24, 32, 48 } do
			local on = (workspace:GetAttribute("Walk") or 16) == speed
			key(
				slots[index],
				`Walk{speed}`,
				if speed == 16 then "NORMAL" else `{speed}`,
				if on then GO else BLUE,
				function()
					Net.Owner:FireServer("walk", nil, speed)
				end
			)
		end
		done(into)
		into = card("RESTART WARNING (DOES NOT RESTART)")
		slots = line(into, { 5, 3 })
		write(slots[1], "restart", "Warning shown to this server")
		key(slots[2], "Notice", "SEND WARNING", GO, function()
			Net.Owner:FireServer("restart", nil, typed.restart or "")
		end)
		slots = line(into, { 1, 1 })
		key(slots[1], "UpdateServers", "UPDATE OLD SERVERS", ALL, function()
			confirm("Move every outdated server to the latest version in 60 seconds?", function()
				Net.Owner:FireServer("update")
			end)
		end)
		key(slots[2], "RestartAll", "RESTART ALL SERVERS", STOP, function()
			confirm("Restart ALL SERVERS in 60 seconds? Everyone comes back to a new one.", function()
				Net.Owner:FireServer("restartall")
			end)
		end)
		done(into)
		into = card("ONLY ME")
		slots = line(into, { 1, 1, 1, 1 })
		for index, id in { "Fly", "Invisible", "NoAura", "NoHalo" } do
			local on = (player:GetAttribute(id) == true) == (index <= 2)
			local words = ({ "FLY", "INVISIBLE", "AURA", "HALO" })[index]
			key(slots[index], id, words .. (if on then " ON" else " OFF"), if on then GO else hex("5F668C"), function()
				Net.Owner:FireServer(id)
			end)
		end
		slots = line(into, { 1, 1, 1, 1, 1, 1 })
		for index, choice in
			{ { "Speed", 16 }, { "Speed", 32 }, { "Speed", 64 }, { "Jump", 7 }, { "Jump", 16 }, { "Jump", 32 } }
		do
			local id, value = choice[1] :: string, choice[2] :: number
			local on = (player:GetAttribute(id) or (if index <= 3 then 16 else 7)) == value
			key(slots[index], id .. value, `{string.upper(id)} {value}`, if on then GO else BLUE, function()
				Net.Owner:FireServer(string.lower(id), nil, value)
			end)
		end
		done(into)
	end

	function pages.LOGS()
		local into = card("LAST 100 ACTIONS")
		local logs = loaded("logs", into)
		if not logs then
			return
		end
		if #logs == 0 then
			say(line(into, { 1 })[1], "NOTHING YET", hex("C6CCEA"))
		end
		for _, log in logs do
			rows(
				into,
				`[{log.role}] {log.name}: {log.what}`,
				nil,
				`{if log.all then "ALL" else log.server} · {ago(log.at)}`
			)
		end
		done(into)
	end

	function pages.ADMINS()
		local into = card("ADD AN ADMIN")
		local slots = line(into, { 5, 2 })
		write(slots[1], "admin", "Username")
		key(slots[2], "AddAdmin", "ADD", GO, function()
			local who = typed.admin or ""
			confirm(`MAKE @{who} AN ADMIN? They can send messages and effects, and kick or freeze players.`, function()
				Net.Owner:FireServer("addadmin", nil, who)
			end, GO)
		end)
		done(into)
		into = card("ADMINS")
		local admins = loaded("admins", into)
		if not admins then
			return
		end
		if next(admins) == nil then
			say(line(into, { 1 })[1], "NO ADMINS", hex("C6CCEA"))
		end
		for id, who in admins do
			slots = line(into, { 5, 2 })
			say(slots[1], "@" .. who, nil, true)
			key(slots[2], `Remove{id}`, "REMOVE", STOP, function()
				confirm(`REMOVE @{who} FROM THE ADMINS?`, function()
					Net.Owner:FireServer("removeadmin", nil, tonumber(id))
				end)
			end)
		end
		done(into)
	end

	function pages.ECONOMY()
		people("GIVE TO")
		local into = card(`GIVE TO {called(target)}`)
		local slots = line(into, { 1, 1, 1 }, 1.2)
		act(slots[1], "cash", "CASH x10", GO, 10)
		act(slots[2], "cash", "CASH x1K", GO, 1000)
		act(slots[3], "cash", "CASH x1M", GO, 1e6)
		slots = line(into, { 1, 1 }, 1.2)
		act(slots[1], "force", "+100 FLIPS OF FORCE", ALL)
		act(slots[2], "golden", "+10 GOLDEN THROWS", hex("EFA01C"))
		done(into)
	end

	function pages.LOOKUP()
		local into = card("FIND A PLAYER")
		local slots = line(into, { 5, 2 })
		write(slots[1], "lookup", "Username")
		key(slots[2], "Search", "SEARCH", GO, function()
			data.lookup, problems.lookup = nil, nil
			fetch("lookup")
			problems.lookup = "SEARCHING..."
			draw()
		end)
		done(into)
		local found = data.lookup
		if not found then
			if problems.lookup then
				into = card()
				say(line(into, { 1 })[1], problems.lookup, hex("C6CCEA"))
				done(into)
			end
			return
		end
		into = card(`@{found.name}`)
		Buffs.face(into.frame, found.id, {
			Name = "Face",
			Position = offset(into.w - ROW * 1.9, GAP),
			Size = offset(ROW * 1.7, ROW * 1.7),
		})
		rows(into, if found.here then "PLAYING HERE NOW" else `Last seen {ago(found.seen)}`, hex("7CFF4A"))
		for _, pair in
			{
				{ "Cash", number(found.cash) },
				{ "Force", number(found.force) },
				{ "Golden throws", number(found.golden) },
				{ "Throws", number(found.throws) },
				{ "Creatures found", number(found.finds) },
				{ "Best find", if found.best > 0 then `1 in {number(math.round(found.best))}` else "NONE" },
				{ "Rebirths · Paradoxes", `{found.rebirths} · {found.paradoxes}` },
			}
		do
			rows(into, pair[1], nil, pair[2])
		end
		done(into)
		into = card("PASSES")
		rows(into, if #found.passes > 0 then table.concat(found.passes, ", ") else "NONE")
		done(into)
		into = card("LAST PURCHASES")
		if not found.buys or #found.buys == 0 then
			rows(into, if found.buys then "NONE SINCE THE PANEL COUNTS THEM" else "NOT AVAILABLE NOW")
		end
		for _, buy in found.buys or {} do
			rows(into, `{buy.product} · {ago(buy.at)}`, nil, `R$ {buy.robux}`)
		end
		done(into)
	end

	function pages.CODES()
		local into = card("CODES")
		local codes = loaded("codes", into)
		if not codes then
			return
		end
		for _, code in codes do
			local slots = line(into, { 3, 3, 3, 2 })
			say(slots[1], code.code, GOLD, true)
			say(slots[2], `{code.reward} GOLDEN THROWS`, nil, true)
			say(slots[3], if code.uses then `USED {code.uses} TIMES` else "USES NOT AVAILABLE", nil, true)
			key(slots[4], `Code{code.code}`, if code.on then "ON" else "OFF", if code.on then GO else STOP, function()
				Net.Owner:FireServer("code", nil, code.code, not code.on)
			end)
		end
		done(into)
	end

	function pages.FEEDBACK()
		local into = card("FROM THE PLAYERS")
		local notes = loaded("feedback", into)
		if not notes then
			return
		end
		if #notes == 0 then
			say(line(into, { 1 })[1], "NOTHING YET", hex("C6CCEA"))
		end
		for _, note in notes do
			local slots = line(into, { 1, 9, 2 }, 1.1)
			Buffs.face(slots[1], note.id, { Name = "Face", Size = offset(ROW * 0.9, ROW * 0.9) })
			local who = say(slots[2], note.name, GOLD, true, 0.36)
			who.Position = UDim2.fromScale(0, 0)
			local words = say(slots[2], note.text, nil, true, 0.6)
			words.Position, words.TextWrapped = UDim2.fromScale(0, 0.38), true
			say(slots[3], ago(note.at), hex("C6CCEA"), false, 0.4)
		end
		done(into)
	end

	function pages.REVENUE()
		local into = card("ROBUX EARNED")
		local money = loaded("revenue", into)
		if not money then
			return
		end
		local slots = line(into, { 1, 1, 1 }, 1.7)
		for index, pair in { { "TODAY", money.today }, { "7 DAYS", money.week }, { "TOTAL", money.total } } do
			local cell = box(slots[index], "Sum", 0, 0, slots[index].Size.X.Offset, ROW * 1.7, FIELD)
			Ui.text(cell, 0.05, 0.1, 0.9, 0.3).Text = pair[1]
			local sum = Ui.title(cell, 0.05, 0.42, 0.9, 0.48)
			sum.Text, sum.TextColor3 = `R$ {number(pair[2])}`, hex("7CFF4A")
		end
		rows(into, "Before Roblox's share. Passes bought outside the game are not counted.", hex("C6CCEA"))
		done(into)
		into = card("BY ITEM")
		if #money.items == 0 then
			rows(into, "NOTHING YET")
		end
		for _, item in money.items do
			rows(into, item.name, nil, `R$ {number(item.robux)}`)
		end
		done(into)
	end

	function pages.PERF()
		local into = card("THIS SERVER")
		local perf = loaded("perf", into)
		if not perf then
			return
		end
		local up = perf.uptime
		for _, pair in
			{
				{ "Players", `{perf.players}/{Config.maxPlayers}` },
				{ "Uptime", string.format("%02d:%02d:%02d", up // 3600, up // 60 % 60, up % 60) },
				{ "Memory", `{math.round(perf.memory)} MB` },
				{ "Server heartbeat", `{math.round(perf.rate)} per second (60 is perfect)` },
				{ "Version", tostring(perf.version) },
				{ "Server", tostring(perf.server) },
			}
		do
			rows(into, pair[1], nil, pair[2])
		end
		done(into)
	end

	local tabs: { [number]: TextButton } = {}
	local shown: { TextButton } = {}
	draw = function()
		unask()
		table.clear(live)
		pageFrame:ClearAllChildren()
		y = 2
		for index, button in tabs do
			local open = index == current
			button.BackgroundColor3 = if open then hex("7AD81E") else TABS[index].color
			edge(button).Color = if open then Ui.WHITE else Ui.DARK
		end
		pages[TABS[current].name]()
	end
	local function tab(index: number)
		if index ~= current then
			pageFrame.CanvasPosition = Vector2.zero
		end
		current = index
		local what = string.lower(TABS[index].name)
		if owner and table.find(ASK, what) then
			data[what], problems[what] = nil, nil
			fetch(what)
		end
		scope()
		draw()
		local button = tabs[index]
		local top = button.AbsolutePosition.Y - column.AbsolutePosition.Y
		if top < 0 or top + ROW > column.AbsoluteSize.Y then
			column.CanvasPosition += Vector2.new(0, top - ROW)
		end
	end
	go = function(name)
		for index, sheet in TABS do
			if sheet.name == name then
				tab(index)
			end
		end
	end
	local tabH = if owner and not touch then math.max(30, (H - HEAD - GAP * 2.2) / #TABS - 4) else ROW
	local tabY = 3
	for index, sheet in TABS do
		if owner or sheet.helper then
			local button = Ui.button(
				column,
				sheet.name,
				offset(tabH * 0.55 + 2, tabY),
				offset(SIDE - tabH * 0.55 - 8, tabH),
				sheet.color
			)
			Ui.title(button, 0.2, 0.22, 0.74, 0.52).Text = sheet.name
			Ui.sticker(button, sheet.icon, "⭐", 0.02, 0.48, 0.82)
			button.Activated:Connect(function()
				tab(index)
			end)
			tabs[index] = button
			table.insert(shown, button)
			tabY += tabH + 4
		end
	end
	column.CanvasSize = offset(0, tabY + 2)
	Ui.pager(shown, function(step)
		local at = table.find(shown, tabs[current]) or 1
		local open = shown[turn(at, step, #shown)]
		tab(table.find(tabs :: any, open) :: number)
	end)
	where.Activated:Connect(function()
		if not owner then
			tell("ADMINS ACT ON THEIR OWN SERVER ONLY", false)
			return
		end
		all = not all
		scope()
		draw()
	end)
	local AGAIN = { ban = true, unban = true, gravity = true, walk = true }
	reply = function(ok, action, phrase, info)
		if action == "info" then
			if info and info.what == string.lower(TABS[current].name) and not (info.what == "perf" and ask) then
				draw()
			end
			return
		end
		tell(phrase or (if ok then "DONE" else "NOT APPLIED"), ok, all and TABS[current].wide)
		Sound.play(if ok then "buy" else "nope")
		if not ok then
			return
		end
		if action == "give" then
			typed.username = ""
		elseif action == "message" then
			typed.message = ""
		elseif action == "addadmin" then
			typed.admin = ""
		elseif action == "unban" then
			typed.banned = ""
		end
		if action == "addadmin" or action == "removeadmin" then
			fetch("admins")
		elseif action == "code" then
			fetch("codes")
		elseif AGAIN[action] or action == "give" or action == "message" then
			draw()
		end
	end
	local links = {
		player.AttributeChanged:Connect(function(changed)
			if TABS[current].name == "WORLD" and changed ~= "Admin" then
				draw()
			end
		end),
		Players.PlayerAdded:Connect(function()
			if TABS[current].name == "PLAYERS" or TABS[current].name == "ECONOMY" then
				draw()
			end
		end),
		Players.PlayerRemoving:Connect(function()
			task.defer(function()
				if panel.Parent and (TABS[current].name == "PLAYERS" or TABS[current].name == "ECONOMY") then
					draw()
				end
			end)
		end),
	}
	if resized then
		resized:Disconnect()
	end
	resized = Ui.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if Ui.window == panel then
			OwnerPanel.open()
		end
	end)
	panel.Destroying:Once(function()
		for _, link in links do
			link:Disconnect()
		end
		if Ui.window == nil or Ui.window == panel then
			reply = nil
		end
	end)
	task.spawn(function()
		while panel.Parent do
			for _, look in live do
				look()
			end
			local what = string.lower(TABS[current].name)
			local missing = owner and table.find(ASK, what) and data[what] == nil
			if (missing or what == "perf" and owner) and os.clock() - waiting > 2 then
				fetch(what)
			end
			task.wait(0.5)
		end
	end)
	tab(current)
end

return OwnerPanel
