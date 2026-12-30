--!nocheck
-- Anteprima dell'interfaccia (lavoro/strumenti/anteprima): apre le schermate e stampa l'albero della PlayerGui in JSON.
local cfg = require("./foto_cfg") -- scritto da vista.sh: device, screens
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local http = game:GetService("HttpService")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local a = Players:GetPlayers()[1]
local server = game.ServerScriptService.Server
require(server.Owner).is = function(player)
	return player.UserId == a.UserId
end
local SIZES = { pc = { 1280, 720 }, telefono = { 844, 390 }, tablet = { 1024, 768 }, tv = { 1920, 1080 } }
local size = Vector2.new(table.unpack(SIZES[cfg.device]))
local tv = cfg.device == "tv"
headless.viewport = size
if tv then
	headless.guiSettings(a, { ViewportDisplaySize = Enum.DisplaySize.Large })
elseif cfg.device ~= "pc" then
	headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
end
local function client(source, ...)
	return headless.client(
		a,
		[[local P = game.Players.LocalPlayer local C = P.PlayerScripts:WaitForChild("Client")
		local hud = P.PlayerGui:WaitForChild("Hud") local Ui = require(C.Ui) local Hud = require(C.Hud) ]] .. source,
		...
	)
end
-- la prima lezione resta da parte per la foto del tutorial, che ./ready spegne
client("local R = require(game.ReplicatedStorage.Shared.Rules) _G.lesson, _G.firstMark = R.lesson, true")
print("@@T avvio")
require("./ready")
if cfg.device ~= "pc" then -- i tasti E, G... o quelli del controller come sul dispositivo vero
	print("@@T ingresso", pcall(client, `game:GetService('UserInputService').PreferredInput = Enum.PreferredInput.{tv and "Gamepad" or "Touch"}`))
end
print("@@T pronto")
a:SetAttribute("Owner", true)
if cfg.device == "pc" then
	client("game:GetService('UserInputService').TouchEnabled = true") -- il simulatore preme solo col dito
end

local save = Rules.newSave()
Rules.repair(save)
save.bag, save.force = 6, 900
for index, object in Config.objects do
	for era = 1, 3 do
		if index <= 3 then
			save.finds[Rules.key(object.id, Config.eras[era].id)] = { size = index, mark = era, copies = 2 }
		end
	end
end
for key in save.finds do
	save.seen[key] = true
	if #save.pen < 3 then
		table.insert(save.pen, key)
	end
end
save.golden, save.rebirths, save.lifetime.throws = 2, 1, 40
Rules.repair(save)
save.cash = 48200
task.wait(1)
rs.State:FireClient(a, save, 2)
task.wait(6)
print("@@T salvataggio")

local function home()
	client("if Ui.back then Ui.back() end Hud.setMode('show') Hud.setMode('home')")
	task.wait(0.4)
	if client("local d = hud:FindFirstChild('Drawer', true) return d ~= nil and d.Visible") then
		client("local d = hud:FindFirstChild('CloseMenu', true) _G.close = d")
		client("game:GetService('GuiService').SelectedObject = _G.close")
		headless.key(a, Enum.KeyCode.ButtonB, true, Enum.UserInputType.Gamepad1)
		headless.key(a, Enum.KeyCode.ButtonB, false, Enum.UserInputType.Gamepad1)
	end
	task.wait(0.6)
end
local function press(name)
	local at = client(
		[[
		local name, tv = ...
		local b
		for _, root in { Ui.window or false, hud } do
			if root then
				for _, item in root:GetDescendants() do
					if item.Name == name and item:IsA("GuiButton") and Ui.seen(item) then b = item break end
				end
			end
			if b then break end
		end
		assert(b, "manca il tasto " .. name)
		local shelf = b:FindFirstAncestorOfClass("ScrollingFrame")
		if shelf then
			local top = b.AbsolutePosition.Y - shelf.AbsolutePosition.Y
			if top < 0 or top + b.AbsoluteSize.Y > shelf.AbsoluteSize.Y then
				shelf.CanvasPosition += Vector2.new(0, top - 30)
			end
		end
		if tv then game:GetService("GuiService").SelectedObject = b end
		task.wait(0.1)
		return b.AbsolutePosition + b.AbsoluteSize / 2
	]],
		name,
		tv
	)
	if tv then
		headless.key(a, Enum.KeyCode.ButtonA, true, Enum.UserInputType.Gamepad1)
		headless.key(a, Enum.KeyCode.ButtonA, false, Enum.UserInputType.Gamepad1)
	else
		headless.tap(a, at)
	end
	task.wait(0.8)
end

local DUMP = [==[
local out, order = {}, 0
local function rgb(c) return { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) } end
local function gradient(item)
	local g = item:FindFirstChildOfClass("UIGradient")
	if not g or not g.Enabled then return nil end
	local colors, clear = {}, {}
	for _, k in g.Color.Keypoints do table.insert(colors, { k.Time, rgb(k.Value) }) end
	for _, k in g.Transparency.Keypoints do table.insert(clear, { k.Time, k.Value }) end
	return { c = colors, t = clear, r = g.Rotation, o = { g.Offset.X, g.Offset.Y }, type = tostring(g:FindFirstChild("Type") and "" or "") }
end
local function prop(item, name)
	local ok, v = pcall(function() return item[name] end)
	if ok then return v end
	return nil
end
local function node(item, scale, clips, fade)
	local at, sz = item.AbsolutePosition, item.AbsoluteSize
	local n = { n = item.Name, k = item.ClassName, x = at.X, y = at.Y, w = sz.X, h = sz.Y, r = item.AbsoluteRotation,
		bg = rgb(item.BackgroundColor3), bt = item.BackgroundTransparency, g = gradient(item), clip = clips, fade = fade, s = scale,
		border = item.BorderSizePixel > 0 and { item.BorderSizePixel, rgb(item.BorderColor3) } or nil }
	local corner = item:FindFirstChildOfClass("UICorner")
	if corner then n.cr = { corner.CornerRadius.Scale, corner.CornerRadius.Offset * scale } end
	for _, s in item:GetChildren() do
		if s:IsA("UIStroke") and s.Enabled then
			n.st = n.st or {}
			local where = prop(s, "BorderStrokePosition")
			local sizing = prop(s, "StrokeSizingMode")
			local th = s.Thickness
			if sizing and sizing.Name == "ScaledSize" then th *= math.min(sz.X, sz.Y) else th *= scale end
			table.insert(n.st, { th = th, c = rgb(s.Color), t = s.Transparency, g = gradient(s),
				text = s.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual and (item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox")),
				pos = where and where.Name or "Outer" })
		end
	end
	if item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then
		local text = item.Text
		local color = item.TextColor3
		if item:IsA("TextBox") and text == "" then text, color = item.PlaceholderText, item.PlaceholderColor3 end
		if text ~= "" then
			local pad = item:FindFirstChildOfClass("UIPadding")
			local limit = item:FindFirstChildOfClass("UITextSizeConstraint")
			n.tx = { s = text, c = rgb(color), t = item.TextTransparency, size = item.TextSize * scale, scaled = item.TextScaled,
				wrap = item.TextWrapped, ax = item.TextXAlignment.Name, ay = item.TextYAlignment.Name, rich = item.RichText,
				font = item.FontFace.Family, sc = rgb(item.TextStrokeColor3), st = item.TextStrokeTransparency,
				line = item.LineHeight, max = limit and limit.MaxTextSize * scale or 100 * scale, min = limit and limit.MinTextSize or 1,
				pad = pad and { pad.PaddingLeft.Scale * sz.X + pad.PaddingLeft.Offset, pad.PaddingTop.Scale * sz.Y + pad.PaddingTop.Offset,
					pad.PaddingRight.Scale * sz.X + pad.PaddingRight.Offset, pad.PaddingBottom.Scale * sz.Y + pad.PaddingBottom.Offset } or nil }
		end
	end
	if item:IsA("ImageLabel") or item:IsA("ImageButton") then
		local tile, rect, off, slice = item.TileSize, item.ImageRectSize, item.ImageRectOffset, item.SliceCenter
		if item.Image ~= "" then
			n.im = { id = item.Image, c = rgb(item.ImageColor3), t = item.ImageTransparency, ro = { off.X, off.Y }, rs = { rect.X, rect.Y },
				type = item.ScaleType.Name, slice = { slice.Min.X, slice.Min.Y, slice.Max.X, slice.Max.Y }, ss = item.SliceScale * scale,
				tile = { tile.X.Scale * sz.X + tile.X.Offset, tile.Y.Scale * sz.Y + tile.Y.Offset } }
		end
	end
	if item:IsA("ViewportFrame") then n.vp = item:GetAttribute("Model") or item.Name end
	if item:IsA("ScrollingFrame") and item.ScrollBarThickness > 0 and item.AbsoluteCanvasSize.Y > sz.Y + 1 then
		n.bar = { item.ScrollBarThickness, item.CanvasPosition.Y / item.AbsoluteCanvasSize.Y, sz.Y / item.AbsoluteCanvasSize.Y, rgb(item.ScrollBarImageColor3) }
	end
	return n
end
local screen = workspace.CurrentCamera.ViewportSize
local function walk(item, sink, scale, clips, fade, dx, dy)
	local u = item:FindFirstChildOfClass("UIScale")
	if u then scale *= u.Scale end
	if item:IsA("GuiObject") then
		if not item.Visible then return end
		local group = 1
		if item:IsA("CanvasGroup") then group = 1 - item.GroupTransparency end
		local n = node(item, scale, clips, fade * group)
		n.x += dx n.y += dy
		sink(item, n)
		if item.ClipsDescendants or item:IsA("ScrollingFrame") or item:IsA("CanvasGroup") then
			clips = table.clone(clips)
			table.insert(clips, { n.x, n.y, n.w, n.h, n.r, item:IsA("CanvasGroup") and n.cr and (n.cr[1] * math.min(n.w, n.h) + n.cr[2]) or 0 })
		end
		fade *= group
	end
	local kids = {}
	for index, child in item:GetChildren() do
		if child:IsA("GuiObject") or child:IsA("Folder") then
			table.insert(kids, { child, child:IsA("GuiObject") and child.ZIndex or 1, index })
		end
	end
	table.sort(kids, function(p, q) if p[2] ~= q[2] then return p[2] < q[2] end return p[3] < q[3] end)
	for _, kid in kids do walk(kid[1], sink, scale, clips, fade, dx, dy) end
end
local guis = {}
for index, gui in P.PlayerGui:GetChildren() do
	if gui:IsA("ScreenGui") and gui.Enabled then table.insert(guis, { gui, gui.DisplayOrder, index }) end
end
table.sort(guis, function(p, q) if p[2] ~= q[2] then return p[2] < q[2] end return p[3] < q[3] end)
local nodes = {}
-- AbsolutePosition parte da sotto la barra di Roblox: qui torna in coordinate di schermo
local inset = math.max(screen.Y - P.PlayerGui.Hud.AbsoluteSize.Y, 0)
for _, entry in guis do
	local gui = entry[1]
	local flat = {}
	walk(gui, function(item, n) table.insert(flat, { n, item.ZIndex, #flat }) end, 1, {}, 1, 0, inset)
	if gui.ZIndexBehavior == Enum.ZIndexBehavior.Global then
		table.sort(flat, function(p, q) if p[2] ~= q[2] then return p[2] < q[2] end return p[3] < q[3] end)
	end
	for _, f in flat do table.insert(nodes, f[1]) end
end
return game:GetService("HttpService"):JSONEncode({ w = screen.X, h = screen.Y, nodes = nodes })
]==]

local function shot(name)
	print("@@T prima " .. name)
	task.wait(1)
	local json = client(DUMP)
	local parts, at = {}, 1
	while at <= #json do
		local stop = math.min(at + 2999, #json)
		while (string.byte(json, stop + 1) or 0) // 64 == 2 do -- non si spezza un carattere
			stop += 1
		end
		table.insert(parts, string.sub(json, at, stop))
		at = stop + 1
	end
	for i, part in parts do
		print(`@@J {name} {i} {#parts} {part}@@`)
	end
end

-- ogni schermata: i tasti da premere, poi le linguette (ognuna una foto)
local OPEN = {
	menu = { { "Menu" } },
	negozio = { { "PassShop" }, { "Tab_passes", "Tab_boosts", "Tab_cash", "Tab_season" } },
	regali = { { "Gifts" }, { "Tab_Free gifts" } },
	ruota = { { "Gifts", "Tab_Wheel" } },
	stagione = { { "Gifts", "Tab_Season pass" } },
	missioni = { { "Menu", "Missions" } },
	libro = { { "Book" } },
	creature = { { "PenButton" } },
	zaino = { { "Menu", "BagOpen" } },
	impostazioni = { { "Menu", "Settings" } },
	stili = { { "Menu", "Settings", "Tab_Styles" } },
	titoli = { { "Menu", "Settings", "Tab_Titles" } },
	rinascita = { { "Menu", "Rebirth" } },
	albero = { { "Menu", "Rebirth", "TimeTree" } },
	probabilita = { { "PassShop", "Tab_boosts", "Odds" } },
	scambio = { { "Menu", "TradeButton" } },
	potenziamenti = { { "Menu", "Workshop" } },
	owner = { { "Menu", "More", "Owner" } }, -- nona casella: sta nella seconda pagina
}
local SPECIAL = {
	casa = function() end,
	mira = function()
		client("Hud.setMode('aim')")
	end,
	volo = function()
		client([[
			local TripHud = require(C.TripHud)
			Hud.setMode("show")
			local throw = ...
			TripHud.start(throw)
			local time = 0.5
			_G.trip = game:GetService("RunService").RenderStepped:Connect(function()
				time += 0.02
				TripHud.travel(throw.era, 1234, false, time, 0.6)
			end)
		]], { userId = a.UserId, object = "lotus", era = 3, years = 1234, stage = 2, perfect = true, frame = false, size = 2, mark = 2, isNew = true, full = true, golden = false, copies = 1, rarity = 500, luck = 12, clicks = 3 })
	end,
	bancarella = function()
		client("require(C.Stalls).open('hourglass', ...)", save)
	end,
	allenamento = function() -- TRAIN si vede quando la forza è ancora zero
		local force = save.force
		save.force = 0
		rs.State:FireClient(a, save, 2)
		save.force = force
		task.wait(1)
		press("Train")
	end,
	tutorial = function()
		client("require(game.ReplicatedStorage.Shared.Rules).lesson = _G.lesson")
		local fresh = Rules.newSave()
		Rules.repair(fresh)
		rs.State:FireClient(a, fresh, 0)
		task.wait(3)
	end,
}
local screens = #cfg.screens > 0 and cfg.screens
	or { "casa", "mira", "menu", "negozio", "stagione", "regali", "ruota", "missioni", "libro", "creature", "zaino", "impostazioni", "stili", "titoli", "rinascita", "albero", "probabilita", "scambio", "bancarella", "potenziamenti", "owner", "volo", "allenamento", "tutorial" }
for _, screen in screens do
	local ok, err = pcall(function()
		if SPECIAL[screen] then
			SPECIAL[screen]()
			shot(screen)
			return
		end
		local open = assert(OPEN[screen], "schermata sconosciuta: " .. screen)
		for _, name in open[1] do
			press(name)
		end
		if open[2] then
			for _, tab in open[2] do
				press(tab)
				shot(if #open[2] > 1 then `{screen}-{string.sub(tab, 5)}` else screen)
			end
		else
			shot(screen)
		end
	end)
	if not ok then
		print("@@FAIL", screen, err)
	end
	if screen == "volo" then
		client("if _G.trip then _G.trip:Disconnect() end require(C.TripHud).hide()")
	elseif screen == "allenamento" then
		client("require(C.Training).stop()")
	end
	pcall(home)
end
