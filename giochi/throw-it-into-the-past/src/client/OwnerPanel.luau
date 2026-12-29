--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local player = Players.LocalPlayer
local TABS = { "PLAYERS", "WORLD", "ME", "SERVER" }
local BANS = { "1 DAY", "7 DAYS", "FOREVER" }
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
local reply: ((boolean, string, string?) -> ())?
Net.Owner.OnClientEvent:Connect(function(ok: boolean, list: { [string]: string }, action: string, result: string?)
	bans = list
	if reply and action ~= "info" then
		reply(ok, action, result)
	end
end)

function OwnerPanel.open()
	if not player:GetAttribute("Owner") then
		return
	end
	local panel, close = Ui.panel("OwnerPanel", "OWNER", Ui.PURPLE, "icon_owner", "👑")
	panel.AutoLocalize = false
	local status = Ui.text(panel, 0.53, 0.02, 0.4, 0.106)
	status.TextColor3 = Ui.GOLD
	status.TextXAlignment = Enum.TextXAlignment.Right
	local page: Frame = Ui.make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, panel)
	local current, section, target = 1, "", player.UserId
	local object, era, mark, banned = 1, 1, 1, 1
	local username, chosen = "", 1 -- a chi, se non è qui, e quale cosa del negozio
	local goods: { Config.Product } = {}
	for _, product in Config.products do
		if not product.everyone then
			table.insert(goods, product)
		end
	end
	local pending: (() -> ())?
	local question = ""
	local tabs: { TextButton } = {}
	local draw: () -> ()

	local function key(
		name: string,
		words: string,
		row: number,
		x: number,
		w: number,
		color: Color3,
		press: () -> ()
	): TextButton
		local button = Ui.button(
			if row == 1 then panel else page,
			name,
			UDim2.fromScale(x, 0.17 + (row - 1) * 0.165),
			UDim2.fromScale(w, 0.151),
			color
		)
		local art = ({
			PLAYERS = "icon_friends",
			WORLD = "icon_world_luck",
			ME = "icon_owner",
			SERVER = "icon_settings",
			UpdateServers = "icon_clock",
			Confirm = "icon_check",
			Cancel = "icon_close",
		})[name]
		if art then
			Ui.sticker(button, art, "", 0.16, 0.5, 0.65)
			Ui.title(button, 0.31, 0.2, 0.65, 0.6).Text = words
		else
			Ui.symbol(Ui.title(button, 0.063, 0.21, 0.874, 0.59), words)
		end
		button.Activated:Connect(function()
			press()
		end)
		return button
	end

	local function cell(
		name: string,
		words: string,
		row: number,
		column: number,
		count: number,
		color: Color3,
		press: () -> ()
	): TextButton
		local step = 0.97 / count
		return key(name, words, row, 0.022 + (column - 1) * step, step - 0.014, color, press)
	end

	local function label(words: string, row: number, x: number, w: number): TextLabel
		local text = Ui.text(page, x, 0.19 + (row - 1) * 0.165, w, 0.108)
		text.Text = words
		return text
	end

	local function picker(name: string, words: string, row: number, width: number, change: (number) -> ())
		for _, step in { -1, 1 } do
			key(
				name .. (if step < 0 then "Prev" else "Next"),
				if step < 0 then "◀" else "▶",
				row,
				if step < 0 then 0.022 else width - 0.082,
				0.082,
				Ui.BLUE,
				function()
					change(step)
					draw()
				end
			)
		end
		label(words, row, 0.12, width - 0.218).TextColor3 = Ui.GOLD
	end

	local function choose(nextSection: string)
		section, pending = nextSection, nil
		draw()
	end

	local function targetName(id: number): string
		if id == 0 then
			return "EVERYONE"
		end
		local other = Players:GetPlayerByUserId(id)
		return if other then "@" .. other.Name else "LEFT"
	end

	local function action(
		name: string,
		words: string,
		row: number,
		column: number,
		count: number,
		color: Color3,
		a: number?,
		b: number?,
		c: number?
	)
		local id = target
		local function send()
			Net.Owner:FireServer(name, id, a, b, c)
		end
		cell(name .. tostring(a or ""), words, row, column, count, color, function()
			if id == 0 or name == "kick" or name == "ban" or name == "reset" or name == "wipe" then
				pending = send
				question = `{words}  ·  {targetName(id)}?`
				draw()
			else
				send()
			end
		end)
	end

	local function box(name: string, hint: string, row: number, w: number): TextBox
		local field: TextBox = Ui.make("TextBox", {
			Name = name,
			Position = UDim2.fromScale(0.022, 0.17 + (row - 1) * 0.165),
			Size = UDim2.fromScale(w, 0.151),
			BackgroundColor3 = Ui.DARK,
			TextColor3 = Ui.WHITE,
			Font = Enum.Font.FredokaOne,
			TextScaled = true,
			PlaceholderText = hint,
			PlaceholderColor3 = Ui.GREY,
			Text = "",
			ClearTextOnFocus = false,
			Selectable = true,
		}, page)
		Ui.round(field, 0.17, 2)
		Ui.field(field)
		Ui.make("UIPadding", {
			PaddingTop = UDim.new(0.16, 0),
			PaddingBottom = UDim.new(0.16, 0),
			PaddingLeft = UDim.new(0.03, 0),
			PaddingRight = UDim.new(0.03, 0),
		}, field)
		return field
	end

	local function people()
		local ids = { 0 }
		for _, guest in Players:GetPlayers() do
			table.insert(ids, guest.UserId)
		end
		picker("Target", targetName(target), 2, 0.5, function(step)
			target = ids[((table.find(ids, target) or 1) - 1 + step) % #ids + 1]
		end)
		if section == "moderate" then
			key("Back", "BACK", 2, 0.518, 0.46, Ui.SLATE, function()
				choose("")
			end)
			action("kick", "KICK", 3, 1, 2, Ui.ORANGE)
			action("reset", "RESET PROGRESS", 3, 2, 2, Ui.RED)
			for i, days in { 1, 7, -1 } do
				action("ban", "BAN " .. BANS[i], 4, i, 3, Ui.PINK, days)
			end
			local blocked = {}
			for id in bans do
				table.insert(blocked, id)
			end
			table.sort(blocked)
			local id = blocked[banned] or blocked[1]
			if id then
				picker("Ban", "@" .. bans[id], 5, 0.65, function(step)
					banned = (banned - 1 + step) % #blocked + 1
				end)
				key("Unban", "UNBAN", 5, 0.67, 0.308, Ui.GREEN, function()
					Net.Owner:FireServer("unban", tonumber(id))
				end)
			else
				label("No bans in this server", 5, 0.1, 0.8)
			end
		elseif section == "pen" then
			key("Back", "BACK", 2, 0.518, 0.46, Ui.SLATE, function()
				choose("")
			end)
			label("All finds at max size and mark, best 24 in the pen", 3, 0.1, 0.8)
			Ui.sticker(page, "dragon_end", "🧺", 0.84, 0.575, 0.27)
			action("pen", "BEST PEN", 4, 1, 1, Ui.GREEN)
			action("luck", "LUCK x2 · 15 MIN", 5, 1, 3, Ui.GOLD, 900)
			action("luck", "LUCK x2 · 1 HOUR", 5, 2, 3, Ui.GOLD, 3600)
			action("luck", "LUCK x2 · 4 HOURS", 5, 3, 3, Ui.GOLD, 14400)
		elseif section == "give" then
			key("Back", "BACK", 2, 0.518, 0.46, Ui.SLATE, function()
				choose("")
			end)
			local field = box("Username", "Or type a username", 3, 0.65)
			field.Text = username
			field:GetPropertyChangedSignal("Text"):Connect(function()
				username = string.match(field.Text, "[%w_]+") or ""
			end)
			local product = goods[chosen]
			picker("Good", product.name, 4, 0.65, function(step)
				chosen = (chosen - 1 + step) % #goods + 1
			end)
			Ui.sticker(page, product.icon, product.emoji, 0.82, 0.565, 0.29)
			cell("Give", "GIVE", 5, 1, 1, Ui.GREEN, function()
				if username == "" and target == 0 then
					status.Text = "Pick one player"
					Sound.play("nope")
					return
				end
				local who: string | number = if username ~= "" then username else target
				question = `GIVE {product.name} to {if username ~= "" then "@" .. username else targetName(target)}?`
				pending = function()
					status.Text = "SENDING..."
					Net.Owner:FireServer("give", who, product.id)
				end
				draw()
			end)
		elseif section == "throw" then
			key("Back", "BACK", 2, 0.518, 0.46, Ui.SLATE, function()
				choose("")
			end)
			label("Next throw: max luck, JACKPOT, strongest pet", 3, 0.1, 0.8)
			action("throw", "BEST THROW", 4, 1, 1, Ui.GOLD)
		elseif section == "wipe" then
			key("Back", "BACK", 2, 0.518, 0.46, Ui.SLATE, function()
				choose("")
			end)
			label(
				"DATA RESET: the chosen player returns as if entering for the first time. Everything is wiped. Pick one player, never EVERYONE.",
				3,
				0.1,
				0.8
			)
			action("wipe", "WIPE SAVE", 4, 1, 1, Ui.RED)
			label("Irreversible. Passes, boosts and season progress go too.", 5, 0.1, 0.8)
		elseif section == "find" then
			key("Back", "BACK", 2, 0.518, 0.46, Ui.SLATE, function()
				choose("")
			end)
			picker("Object", Config.objects[object].name, 3, 0.65, function(step)
				object = (object - 1 + step) % #Config.objects + 1
			end)
			picker("Age", Config.eras[era].name, 4, 0.65, function(step)
				era = (era - 1 + step) % #Config.eras + 1
			end)
			picker("Mark", Config.marks[mark].id, 5, 0.65, function(step)
				mark = (mark - 1 + step) % #Config.marks + 1
			end)
			Ui.sticker(page, Config.objects[object].id .. "_" .. Config.eras[era].id, "🎁", 0.82, 0.565, 0.29)
			action("find", "GIVE FIND", 5, 3, 3, Ui.GREEN, object, era, mark)
		else
			key("ChooseFind", "GIVE FIND", 2, 0.518, 0.112, Ui.PURPLE, function()
				choose("find")
			end)
			key("ChooseThrow", "THROW", 2, 0.634, 0.112, Ui.GOLD, function()
				choose("throw")
			end)
			key("Moderate", "MODERATE", 2, 0.75, 0.112, Ui.PINK, function()
				choose("moderate")
			end)
			key("ChooseWipe", "DATA RESET", 2, 0.866, 0.112, Ui.RED, function()
				choose("wipe")
			end)
			key("ChooseGive", "GIVE PASS", 5, 0.79, 0.188, Ui.GREEN, function()
				choose("give")
			end)
			action("cash", "CASH x10", 3, 1, 5, Ui.GREEN, 10)
			action("cash", "CASH x1K", 3, 2, 5, Ui.GREEN, 1000)
			action("cash", "CASH x1M", 3, 3, 5, Ui.GREEN, 1e6)
			action("golden", "+10 GOLDEN", 3, 4, 5, Ui.GOLD)
			action("force", "+100 FLIPS", 3, 5, 5, Ui.ORANGE)
			action("ages", "ALL AGES", 4, 1, 4, Ui.PURPLE)
			action("glasses", "ALL HOURGLASSES", 4, 2, 4, Ui.PURPLE)
			action("trails", "ALL TRAILS", 4, 3, 4, Ui.PURPLE)
			key("ChoosePen", "PEN", 4, 0.75, 0.228, Ui.PURPLE, function()
				choose("pen")
			end)
			action("go", "GO TO", 5, 1, 5, Ui.BLUE)
			action("bring", "BRING HERE", 5, 2, 5, Ui.BLUE)
			action("freeze", "FREEZE", 5, 3, 5, Ui.TEAL)
			action("unfreeze", "UNFREEZE", 5, 4, 5, Ui.TEAL)
		end
	end

	local function message(restart: boolean)
		local field = box("Message", if restart then "Local notice only" else "Announcement", 5, 0.65)
		key("Send", "SEND NOTICE", 5, 0.69, 0.288, Ui.GREEN, function()
			if not string.find(field.Text, "%S") or (utf8.len(field.Text) or 100) > 80 or #field.Text > 240 then
				status.Text = "1–80 characters"
				return
			end
			Net.Owner:FireServer(if restart then "restart" else "announce", nil, field.Text)
		end)
	end

	local function world()
		local events = table.clone(Config.events)
		table.insert(events, Config.guardianEvent)
		for index, event in events do
			cell(
				event.id,
				event.name,
				2 + (index - 1) // 3,
				(index - 1) % 3 + 1,
				3,
				Color3.fromHex(event.color),
				function()
					Net.Owner:FireServer("event", nil, event.id)
				end
			)
		end
		cell("Luck", "LUCK x2  ·  15 MIN", 4, 1, 2, Ui.GOLD, function()
			Net.Owner:FireServer("luck")
		end)
		label("This server only", 4, 0.53, 0.42)
		message(false)
	end

	local function me()
		for index, name in { "Fly", "Invisible", "NoAura", "NoHalo" } do
			local on = (player:GetAttribute(name) == true) == (index <= 2)
			local words = ({ "FLY", "INVISIBLE", "AURA", "HALO" })[index]
			cell(
				name,
				words .. (if on then " ON" else " OFF"),
				2,
				index,
				4,
				if on then Ui.GREEN else Ui.SLATE,
				function()
					Net.Owner:FireServer(name)
				end
			)
		end
		for i, speed in { 16, 32, 64 } do
			cell(
				`Speed{speed}`,
				`SPEED {speed}`,
				3,
				i,
				3,
				if (player:GetAttribute("Speed") or 16) == speed then Ui.GOLD else Ui.BLUE,
				function()
					Net.Owner:FireServer("speed", nil, speed)
				end
			)
		end
		for i, height in { 7, 16, 32 } do
			cell(
				`Jump{height}`,
				`JUMP {height}`,
				4,
				i,
				3,
				if (player:GetAttribute("Jump") or 7) == height then Ui.GOLD else Ui.PURPLE,
				function()
					Net.Owner:FireServer("jump", nil, height)
				end
			)
		end
		label("Fly forward and look up or down to change height", 5, 0.05, 0.9)
	end

	local function server()
		local count = label("", 2, 0.025, 0.3)
		local uptime = label("", 2, 0.34, 0.32)
		label(`VERSION {game.PlaceVersion}`, 2, 0.68, 0.29)
		local names = label("", 3, 0.04, 0.92)
		names.TextWrapped = true
		task.spawn(function()
			while count.Parent do
				local list = {}
				for _, guest in Players:GetPlayers() do
					table.insert(list, "@" .. guest.Name)
				end
				count.Text = `PLAYERS {#list}/{Config.maxPlayers}`
				names.Text = table.concat(list, "   ")
				local seconds = workspace:GetServerTimeNow() - (tonumber(workspace:GetAttribute("StartedAt")) or 0)
				uptime.Text = string.format("UP %02d:%02d:%02d", seconds // 3600, seconds // 60 % 60, seconds % 60)
				task.wait(1)
			end
		end)
		key("UpdateServers", "UPDATE OLD SERVERS  •  60s", 4, 0.022, 0.956, Ui.ORANGE, function()
			question = "Move all outdated servers to the latest version in 60s?"
			pending = function()
				status.Text = "REQUESTING..."
				Net.Owner:FireServer("update")
			end
			draw()
		end)
		message(true)
	end

	draw = function()
		page:ClearAllChildren()
		for i, tab in tabs do
			tab.BackgroundColor3 = if i == current then Ui.BLUE else Ui.SLATE
		end
		local send = pending
		if send then
			label(question, 2, 0.04, 0.92).TextColor3 = Ui.GOLD
			label("Are you sure?", 3, 0.15, 0.7)
			cell("Cancel", "CANCEL", 4, 1, 2, Ui.BLUE, function()
				pending = nil
				draw()
			end)
			cell("Confirm", "CONFIRM", 4, 2, 2, if section == "give" then Ui.GREEN else Ui.RED, function()
				pending = nil
				send()
				draw()
			end)
		elseif current == 1 then
			people()
		elseif current == 2 then
			world()
		elseif current == 3 then
			me()
		else
			server()
		end
	end
	local function tab(index: number)
		current = index
		choose("")
	end
	for index, name in TABS do
		tabs[index] = cell(name, name, 1, index, #TABS, Ui.SLATE, function()
			tab(index)
		end)
	end
	Ui.pager(tabs, function(step)
		tab((current - 1 + step) % #TABS + 1)
	end)
	reply = function(ok: boolean, action: string, result: string?)
		status.TextColor3 = if ok then Ui.LIME else Color3.fromHex("FFB7B7")
		status.Text = result or (if ok then "DONE" else "NOT APPLIED")
		Sound.play(if ok then "buy" else "nope")
		if ok and action == "give" then
			username = ""
			draw()
		elseif ok and section == "moderate" then
			draw()
		elseif ok and (action == "announce" or action == "restart" or action == "event" or action == "luck") then
			close()
		end
	end
	local changed = player.AttributeChanged:Connect(function(name)
		if
			current == 3
			and (
				name == "Speed"
				or name == "Jump"
				or name == "Fly"
				or name == "Invisible"
				or name == "NoAura"
				or name == "NoHalo"
			)
		then
			draw()
		end
	end)
	panel.Destroying:Once(function()
		changed:Disconnect()
		reply = nil
	end)
	draw()
end

return OwnerPanel
