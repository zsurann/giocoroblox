-- Console: tutto con il controller, su un televisore. Ogni tasto si raggiunge con le frecce, B chiude, A lancia.
-- Divisa in due parti che girano in parallelo (pad-1, pad-2): insieme provano tutte le finestre.
return function(part: number)
	for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
		require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
	end
	local rs = game:GetService("ReplicatedStorage")
	local Players = game:GetService("Players")
	local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
	local Net = require(rs.Shared.Net)
	local a = Players:GetPlayers()[1]
	local Key = Enum.KeyCode
	headless.viewport = Vector2.new(1920, 1080)
	headless.guiSettings(a, { ViewportDisplaySize = Enum.DisplaySize.Large })
	require("./quick")
	task.wait(1)

	local function client(source, ...)
		return headless.client(
			a,
			"local gs, hud = game:GetService('GuiService'), game.Players.LocalPlayer.PlayerGui.Hud " .. source,
			...
		)
	end
	local function hit(key)
		headless.key(a, key, true, Enum.UserInputType.Gamepad1)
		headless.key(a, key, false, Enum.UserInputType.Gamepad1)
		task.wait(0.1)
	end
	local function chosen(): string
		return client("return gs.SelectedObject and gs.SelectedObject.Name or ''")
	end
	local function window(): string
		return client(
			"local w = hud.Parent.Parent.PlayerScripts.Client.Ui w = require(w).window return w and w.Parent.Name or ''"
		)
	end
	local function expect(got, wanted, what)
		assert(got == wanted, `{what}: "{got}" invece di "{wanted}"`)
	end
	local function shot(name)
		headless.screenshot(a, { Path = `30-console-{name}` })
	end

	-- Da ogni tasto scelto si provano le quattro frecce, finché non ne spuntano altri: nessuno deve restare isolato.
	local function reachAll(where)
		client("_G.met, _G.queue = { [gs.SelectedObject] = true }, { gs.SelectedObject }")
		while client("_G.from = table.remove(_G.queue) return _G.from ~= nil") do
			for _, key in { Key.DPadUp, Key.DPadDown, Key.DPadLeft, Key.DPadRight } do
				client("gs.SelectedObject = _G.from")
				headless.key(a, key, true, Enum.UserInputType.Gamepad1)
				headless.key(a, key, false, Enum.UserInputType.Gamepad1)
				client([[
				local to = gs.SelectedObject
				if to and not _G.met[to] then
					_G.met[to] = true
					table.insert(_G.queue, to)
				end
			]])
			end
		end
		local lost = client([[
		local Ui, lost = require(game.Players.LocalPlayer.PlayerScripts.Client.Ui), {}
		for _, item in (Ui.window or hud):GetDescendants() do
			if item:IsA("GuiObject") and item.Selectable and Ui.seen(item) and not _G.met[item] then
				table.insert(lost, item.Name)
			end
		end
		return table.concat(lost, ", ")
	]])
		assert(lost == "" or lost == nil, `{where}: con le frecce non si arriva a {lost}`)
	end

	headless.gamepad(a, Enum.UserInputType.Gamepad1, true)
	hit(Key.DPadDown)
	hit(Key.ButtonB)
	expect(chosen(), "", "B deve ridare la camminata")

	-- Il primo lancio: solo A e B, come con un telecomando.
	hit(Key.ButtonB)
	expect(chosen(), "Throw", "B da fermi porta su THROW")
	shot("inizio")
	hit(Key.ButtonA)
	task.wait(0.6)
	expect(chosen(), "", "nella mira non c'è niente da scegliere")
	shot("mira")
	hit(Key.ButtonA)
	require("./landed")(a)
	assert(a.leaderstats.Finds.Value == 1, "A non lancia")

	-- Un salvataggio avanzato: tutti i tasti in vista, anche quando torna quello vero (chi è all'inizio non ha ancora il menu).
	a:SetAttribute("AllButtons", true)
	local save = Rules.newSave()
	save.force = Config.eras[9].force
	for _, object in Config.objects do
		save.finds[Rules.key(object.id, "ice")] = { size = 2, mark = 2, copies = 9 }
	end
	save.cash, save.rebirths, save.golden = 1e9, 2, 3
	Rules.repair(save)
	-- Il server ogni tanto manda il salvataggio vero, che è quasi vuoto (ritorno del viaggio, premi, visitatori): si riprova.
	local function rich(): boolean
		return client("return require(hud.Parent.Parent.PlayerScripts.Client.Hud).cash()") > 1e8
	end
	local function enrich()
		for _ = 1, 6 do
			save.lifetime.throws = 900
			Net.State:FireClient(a, save, 1)
			save.lifetime.throws += 4 -- quattro lanci con la stessa forza: compare TRAIN
			Net.State:FireClient(a, save, 1)
			task.wait(6.5) -- due rinascite in più: prima passa la loro scena
			if rich() and client("return require(hud.Parent.Parent.PlayerScripts.Client.Hud).atHome()") then
				break
			end
		end
		assert(rich(), "il salvataggio finto non resta")
	end
	enrich()

	if part == 1 then
		for key, first in { [Key.DPadLeft] = "Book", [Key.DPadDown] = "Train", [Key.DPadUp] = "Menu" } do
			hit(key)
			expect(chosen(), first, "la freccia porta dalla sua parte")
			hit(Key.ButtonB)
		end
		hit(Key.DPadRight)
		expect(chosen(), "Brake", "a destra il traguardo")
		shot("casa")
		reachAll("casa")
		client("gs.SelectedObject = hud:FindFirstChild('Book', true)")
		headless.thumbstick(a, Key.Thumbstick1, Vector2.new(0, 1), Enum.UserInputType.Gamepad1)
		task.wait(0.1)
		expect(chosen(), "", "la levetta deve camminare")
		headless.thumbstick(a, Key.Thumbstick1, Vector2.zero, Enum.UserInputType.Gamepad1)

		hit(Key.ButtonL1)
		expect(window(), "BagPanel", "L1 non apre l'elenco dei tesori")
		hit(Key.ButtonB)
		enrich()
		hit(Key.ButtonY)
		assert(
			client("return require(hud.Parent.Parent.PlayerScripts.Client.Hud).golden"),
			"Y non accende il lancio d'oro"
		)
		hit(Key.ButtonY)
		hit(Key.ButtonL2)
		assert(client("return require(hud.Parent.Parent.PlayerScripts.Client.Hud).auto"), "L2 non accende AUTO")
		hit(Key.ButtonL2)
		-- AUTO può essere già in mira: lì lo ferma B, come dice il suo tasto.
		if not client("return require(hud.Parent.Parent.PlayerScripts.Client.Hud).atHome()") then
			hit(Key.ButtonB)
			task.wait(1)
		end
		assert(
			client("local h = require(hud.Parent.Parent.PlayerScripts.Client.Hud) return h.atHome() and not h.auto"),
			"AUTO non si ferma"
		)
	end

	local PARTS = {
		{
			Gifts = "GiftsPanel",
			PenButton = "PenPanel",
			Rebirth = "RebirthPanel",
			TradeButton = "PlayersPanel",
			Floors = "LiftPanel",
		},
		{
			Book = "BookPanel",
			BagOpen = "BagPanel",
			Settings = "SettingsPanel",
			Missions = "MissionsPanel",
			Workshop = "WorkshopPanel",
		},
	}
	for name, panel in PARTS[part] do
		local from = if table.find({ "Book", "Gifts", "PenButton" }, name) then name else "Menu"
		if from == "Menu" then
			client("gs.SelectedObject = hud:FindFirstChild('Menu', true)")
			hit(Key.ButtonA)
			task.wait(0.4)
			if name == "Settings" then
				shot("menu")
				reachAll("menu")
			end
		end
		client("gs.SelectedObject = hud:FindFirstChild(..., true)", name)
		hit(Key.ButtonA)
		task.wait(0.5)
		expect(window(), panel, "A non apre la finestra")
		assert(
			client("return gs.SelectedObject ~= nil and gs.SelectedObject:FindFirstAncestor(...) ~= nil", panel),
			`{name}: niente di scelto all'apertura`
		)
		assert(chosen() ~= "Close" or name == "TradeButton", `{name}: si parte dalla X`)
		shot(name)
		reachAll(name)
		if name == "Book" then
			client("gs.SelectedObject = hud:FindFirstChild('world_ice', true) or hud:FindFirstChild('Tab1', true)")
			hit(Key.ButtonR1)
			assert(chosen() ~= "", "girando pagina la scelta si perde")
			shot("Book-R1")
		end
		hit(Key.ButtonB)
		task.wait(0.3)
		expect(window(), "", "B non chiude la finestra")
		expect(chosen(), from, "chiudendo si torna sul tasto di prima")
	end
	hit(Key.ButtonB)

	if part == 1 then
		return
	end
	-- Una richiesta di scambio: la prima freccia ci va sopra.
	Net.TradeAsk:FireClient(a, Players:GetPlayers()[2].UserId)
	task.wait(0.3)
	hit(Key.DPadLeft)
	expect(chosen(), "ask", "la richiesta di scambio viene prima")
	shot("richiesta")
	hit(Key.ButtonB)

	-- Con il mouse la cornice sparisce.
	hit(Key.DPadLeft)
	headless.key(a, Key.W, true)
	headless.key(a, Key.W, false)
	task.wait(0.2)
	expect(chosen(), "", "con la tastiera non resta niente di scelto")
	print("controller ok")
end
