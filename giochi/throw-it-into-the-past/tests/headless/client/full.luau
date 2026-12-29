--!strict
-- Il caso più pieno: tutti gli oggetti, tutte le epoche, tutti i reperti, soldi enormi.
-- Una prova per formato (full-phone, full-tablet, full-pc), così girano in parallelo.
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
local Config, Rules, Meshes = require(rs.Shared.Config), require(rs.Shared.Rules), require(rs.Shared.Meshes)
local save = Rules.newSave()
save.bag = Rules.bagLevel(#Config.objects) - 1 -- l'ultimo oggetto si vede ancora in ombra, con il prezzo
save.force, save.hourglass = 1e13, #Config.hourglasses - 1
for _, trail in Config.styles.trail do
	save.trails[trail.id] = trail.price ~= nil or nil
end
save.tree = { luck = 5, roots = 3, fruit = 1, shade = 2 }
for index, object in Config.objects do
	save.mastery[object.id] = index * 14
	for era, info in Config.eras do
		save.finds[Rules.key(object.id, info.id)] = { size = index % 4 + 1, mark = era % 6 + 1, copies = 7 }
	end
end
save.cash, save.rebirths, save.golden, save.best = 1.234e14, 12, 3, 5000000
save.streak = Config.maxStreak
for index, info in Config.eras do
	save.shards[info.id] = if index % 3 == 0 then 21 else 31
end
save.pals = { ticktock = 700, parrot = 20 }
save.capsule = { key = "crown_ice", at = os.time() - 40000, size = 3, mark = 4, copies = 3 }

local longest = "lotus_grandpa"
for key, name in Meshes.names do
	if #name > #Meshes.names[longest] then
		longest = key
	end
end
local objectIndex, era = Rules.parse(longest)
save.bestKey = longest
Rules.repair(save)
save.lifetime.throws = 750
save.lifetime.orbs = 41
save.claimed.throws_1 = true
save.claimed.Plain_1 = true
save.title = "Plain_1"
local throw = {
	userId = a.UserId,
	object = Config.objects[objectIndex].id,
	era = era,
	years = 1e9,
	stage = 3,
	perfect = true,
	frame = true,
	size = 4,
	mark = 5,
	isNew = true,
	full = true,
	golden = false,
	copies = 1,
	rarity = 5000000,
	luck = 60,
	clicks = 5, -- JACKPOT: tutte e cinque le sfere
}
local function hud(source, ...)
	return headless.client(a, "local Hud = require(game.Players.LocalPlayer.PlayerScripts.Client.Hud) " .. source, ...)
end
local function press(name)
	local center = hud(
		"local b = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild(..., true) return b.AbsolutePosition + b.AbsoluteSize / 2",
		name
	)
	headless.tap(a, center)
	task.wait(0.35)
end
-- Quattro reperti per lato con i nomi veri più lunghi, e altri da scegliere.
local items = {}
for _, key in { longest, "sword_castle", "world_ice", "carousel_space", "orrery_lava", "crown_pirate", "lotus_grandpa" } do
	table.insert(items, { key = key, size = 4, mark = 4, copies = 12 })
end
local offered = { items[1], items[2], items[3], items[4] }
local view = {
	partner = "TwentyCharacterNames",
	mine = offered,
	theirs = offered,
	sendable = items,
	meReady = true,
	theyReady = false,
	saving = false,
}
local traded = {}
for _, item in offered do
	traded[item.key] = item
end
local past = { at = os.time() - 5000, with = b.UserId, gave = traded, got = traded }
local function news(who)
	return {
		userId = who.UserId,
		name = "TwentyCharacterNames",
		key = longest,
		size = 4,
		mark = 5,
		rarity = 5000000,
		isNew = true,
	}
end
-- Ogni tasto in vista sta nello schermo ed è grande abbastanza per un dito (44 px sul telefono).
local faults = {} -- tutti insieme, così una prova sola li dice tutti
local function check(where)
	local wrong = hud([[
		local gui, wrong = game.Players.LocalPlayer.PlayerGui.Hud, {}
		local screen = workspace.CurrentCamera.ViewportSize
		for _, item in gui:GetDescendants() do
			local seen, scrolls = true, false
			local up = item
			while up ~= gui do
				if up:IsA("GuiObject") and not up.Visible then seen = false end
				if up:IsA("ScrollingFrame") then scrolls = true end
				up = up.Parent
			end
			if seen and item:IsA("GuiButton") and item.AbsoluteSize.X < screen.X then
				local at, size = item.AbsolutePosition, item.AbsoluteSize
				if size.X < 44 or size.Y < 44 then
					table.insert(wrong, item.Name .. " è piccolo: " .. tostring(size))
				end
				if not scrolls and (at.X < -1 or at.X + size.X > screen.X + 1 or at.Y + size.Y > screen.Y + 1) then
					table.insert(wrong, item.Name .. " esce dallo schermo")
				end
			end
		end
		return table.concat(wrong, "; ")
	]])
	if wrong and wrong ~= "" then
		table.insert(faults, `{where}: {wrong}`)
	end
end

return function(size: Vector2)
	local scale = if size.X < 1000 then 2 else 1
	local function shot(name)
		headless.screenshot(a, { Path = `20-pieno-{size.X}-{name}`, Scale = scale })
	end
	headless.viewport = size
	headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
	require("./ready")
	task.wait(0.3)
	local function rich()
		rs.State:FireClient(a, save, 2)
		task.wait(6.5) -- le rinascite in più fanno partire la loro scena
		hud("Hud.setMode('home')")
		task.wait(0.5)
	end
	rich()
	rs.History:FireClient(a, { past, past, past })
	task.wait(0.1)
	shot("casa")
	check(`casa {size.X}`)
	hud("Hud.onTrain()") -- TRAIN si vede solo quando conviene
	task.wait(1.6)
	shot("clessidra")
	check(`clessidra {size.X}`)
	press("Stop")
	task.wait(0.4)
	rich() -- allenarsi ha fatto arrivare il salvataggio vero, che è vuoto
	press("Brake")
	shot("freno")
	check(`freno {size.X}`)
	press("Era14")
	assert(hud("return Hud.brake") == 14, "il freno non si mette")
	press("Brake")
	press("NoBrake")
	assert(hud("return Hud.brake") == nil, "il freno non si toglie")
	hud("Hud.setMode('aim')")
	task.wait(0.9)
	shot("mira")
	check(`mira {size.X}`)
	hud(
		[[
		local TripHud = require(game.Players.LocalPlayer.PlayerScripts.Client.TripHud)
		Hud.setMode("show")
		game.Players.LocalPlayer.PlayerGui.Hud.AutoStop.Visible = true
		local throw = ...
		TripHud.start(throw)
		_G.trip = game:GetService("RunService").RenderStepped:Connect(function()
			_G.time = (_G.time or 0.5) + 0.02
			TripHud.travel(throw.era, 123456789, false, _G.time, 0.6)
		end)
	]],
		throw
	)
	task.wait(1)
	shot("viaggio")
	check(`viaggio {size.X}`)
	hud(
		[[
		_G.trip:Disconnect()
		_G.time = nil
		local TripHud = require(game.Players.LocalPlayer.PlayerScripts.Client.TripHud)
		TripHud.arrive(..., 0.5)
		TripHud.reveal(..., Hud.find(...))
	]],
		throw
	)
	task.wait(1)
	shot("cartellino")
	hud("require(game.Players.LocalPlayer.PlayerScripts.Client.TripHud).hide()")
	hud("Hud.setMode('home')")
	press("Book")
	shot("libro")
	local cells = hud([[
		local count = 0
		for _, item in game.Players.LocalPlayer.PlayerGui.Hud.BookPanel:GetDescendants() do
			if item:IsA("ViewportFrame") and string.find(item:GetAttribute("Model"), "_") then count += 1 end
		end
		return count
	]])
	assert(cells >= #Config.objects + 1, `in una pagina del libro ci sono {cells} modelli`)
	check(`libro {size.X}`)
	press("Tab3")
	shot("libro3")
	press(`Tab{#Config.eras + 1}`)
	shot("probabilita")
	check(`probabilità {size.X}`)
	press("Close")
	press("Menu")
	shot("menu")
	check(`menu {size.X}`)
	press("CloseMenu")
	for _, name in
		{ "PenButton", "Gifts", "BagOpen", "Rebirth", "Missions", "Settings", "Floors", "Workshop", "TradeButton" }
	do
		if name ~= "PenButton" and name ~= "Gifts" then
			press("Menu")
		end
		press(name)
		shot(name)
		check(`{name} {size.X}`)
		if name == "Rebirth" then
			press("TimeTree")
			press("Branch3")
			shot("albero")
			check(`albero {size.X}`)
		end
		if name == "Floors" then
			press("Travel")
			shot("viaggi")
			check(`viaggi {size.X}`)
		end
		local tabs = ({
			Settings = { "Styles", "Titles", "Records" },
			Missions = { "Achievements" },
			Gifts = { "Daily", "Wheel", "Season pass" },
		})[name]
		if tabs then
			for _, tab in tabs do
				press("Tab_" .. tab)
				shot(tab)
				check(`{tab} {size.X}`)
			end
		end
		if name == "Workshop" then
			press("Tab_capsule")
			shot("capsula")
			check(`capsula {size.X}`)
			press("Tab_fuse")
			shot("fusione")
			check(`fusione {size.X}`)
		end
		if name == "TradeButton" then
			press("History")
			press("Older")
			shot("storico")
			check(`storico {size.X}`)
		end
		press("Close")
	end
	for _, name in { "ShopPanel", "Voyage", "Paradox" } do
		hud(`require(game.Players.LocalPlayer.PlayerScripts.Client.{name}).open(...)`, save)
		task.wait(0.8)
		shot(name)
		check(`{name} {size.X}`)
		press("Close")
	end
	rs.News:FireClient(a, news(b))
	task.wait(1)
	shot("notizia")
	hud("Hud.setMode('show') Hud.setMode('home')")
	rs.News:FireClient(a, news(a))
	rs.TradeAsk:FireClient(a, b.UserId)
	task.wait(1)
	shot("notizia-mia")
	check(`richiesta {size.X}`)
	press("decline")
	rs.Trade:FireClient(a, view)
	task.wait(0.4)
	shot("scambio")
	check(`scambio {size.X}`)
	assert(#faults == 0, table.concat(faults, "\n"))
	print("interfaccia piena ok")
end
