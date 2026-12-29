--!nocheck
-- Il pannello del creatore, per le prove dei tre formati (panel-*) e per staff: come si tocca, si scrive e si controlla.
return function(size)
	local server = game.ServerScriptService.Server
	local Owner, Staff = require(server.Owner), require(server.Staff)
	local a, b = game.Players:GetPlayers()[1], game.Players:GetPlayers()[2]
	Owner.is = function(player)
		return player.UserId == a.UserId
	end
	Owner.filter = function(_, words)
		return words
	end
	headless.users = { [b.UserId] = { Name = b.Name } }
	headless.viewport = size
	headless.client(a, [[game:GetService("UserInputService").TouchEnabled = true]])
	require("./ready")
	local function client(source, ...)
		return headless.client(
			a,
			"local gs, hud = game:GetService('GuiService'), game.Players.LocalPlayer.PlayerGui.Hud local Ui = require(game.Players.LocalPlayer.PlayerScripts.Client.Ui) "
				.. source,
			...
		)
	end
	local function photo(name)
		headless.screenshot(a, { Path = `panel-{name}` })
	end
	-- Porta il tasto in vista come farebbe un dito, poi lo tocca.
	local function press(name)
		client(
			[[
		local name = ...
		local button = (Ui.window or hud):FindFirstChild(name, true)
		assert(button, name)
		local shelf = button:FindFirstAncestorOfClass("ScrollingFrame")
		if shelf then
			local top = button.AbsolutePosition.Y - shelf.AbsolutePosition.Y
			if top < 0 or top + button.AbsoluteSize.Y > shelf.AbsoluteSize.Y then
				shelf.CanvasPosition += Vector2.new(0, top - 30)
			end
		end
	]],
			name
		)
		task.wait(0.1)
		headless.tap(
			a,
			client(
				"local item = (Ui.window or hud):FindFirstChild(..., true) return item.AbsolutePosition + item.AbsoluteSize / 2",
				name
			)
		)
		task.wait(0.45)
	end
	local function write(name, words)
		client("local name, words = ... Ui.window:FindFirstChild(name, true).Text = words", name, words)
	end
	local function status()
		return client("return Ui.window.Status.Text")
	end
	-- Tasti da 44 pixel almeno, dentro lo schermo in orizzontale; in verticale si scorre.
	local faults = {}
	local function check(where)
		local lost = client([[
		local screen = workspace.CurrentCamera.ViewportSize
		for _, item in Ui.window:GetDescendants() do
			if item:IsA("GuiObject") and Ui.seen(item) and item.Selectable then
				local at, size = item.AbsolutePosition, item.AbsoluteSize
				local shelf = item:FindFirstAncestorOfClass("ScrollingFrame")
				if size.X < 43.9 or size.Y < 43.9 or at.X < -1 or at.X + size.X > screen.X + 1
					or not shelf and (at.Y < -1 or at.Y + size.Y > screen.Y + 1)
					or shelf and at.Y - shelf.AbsolutePosition.Y + shelf.CanvasPosition.Y + size.Y > shelf.AbsoluteCanvasSize.Y + 1 then
					return item.Name .. " " .. tostring(size) .. " " .. tostring(at)
				end
			end
		end
		return ""
	]])
		if lost and lost ~= "" then
			table.insert(faults, `{where}: {lost}`)
		end
	end
	return {
		a = a,
		b = b,
		Staff = Staff,
		client = client,
		photo = photo,
		press = press,
		write = write,
		status = status,
		check = check,
		faults = faults,
		tour = function()
			Staff.counting = true
			Staff.sold(b.UserId, "golden5", 49)
			Staff.note(b.UserId, "More dinosaurs please!")
			task.wait(6)
			press("Menu")
			press("Owner")
			for _, name in
				{
					"PLAYERS",
					"BUFFS",
					"VFX",
					"EVENTS",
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
				}
			do
				press(name)
				task.wait(0.6)
				check(name)
				if name == "BUFFS" then
					press("Start_luck")
					task.wait(0.5)
					assert(string.find(status(), "LUCKY CATCHES x2 STARTED"), status())
					client("Ui.window.Page.CanvasPosition = Vector2.zero")
					task.wait(0.6)
				elseif name == "MESSAGES" then
					write("message", "Anybody here?")
				end
				photo(`{size.X}-{name}`)
			end
			press("PLAYERS")
			press("ban7")
			check("conferma")
			assert(string.find(client("return Ui.window.Ask.Question.Text"), "BAN 7 DAYS"))
			press("Cancel")
			press("Close")
			assert(#faults == 0, table.concat(faults, "\n"))
			if size.X == 1280 then -- col mouse le 14 linguette si vedono tutte insieme
				client([[
				game:GetService("UserInputService").TouchEnabled = false
				require(game.Players.LocalPlayer.PlayerScripts.Client.OwnerPanel).open()
				task.wait(0.4)
				local tabs = Ui.window.Tabs
				assert(tabs.CanvasSize.Y.Offset <= tabs.AbsoluteSize.Y + 1, "la colonna scorre anche col mouse")
			]])
				photo("mouse")
			end
			print("schede del pannello ok", size)
		end,
	}
end
