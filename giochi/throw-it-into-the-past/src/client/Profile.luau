--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Alive = require(script.Parent.Alive)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local scale = UDim2.fromScale
local format = EconomyMath.formatNumber
local Profile = {
	onGuide = nil :: (() -> ())?, -- rivedere la storia del tutorial
}
local settings: Rules.Settings?
local refresh: ((Rules.Save) -> ())?
local active: Frame?
local rank: number?

local function apply(options: Rules.Settings, chosen: boolean?)
	Sound.volume(options.music, options.effects)
	Alive.quality(options.light, chosen)
end

function Profile.update(save: Rules.Save, place: number?)
	rank = place
	if not settings then
		settings = table.clone(save.settings)
		apply(save.settings)
	end
	if refresh then
		refresh(save)
	end
end

-- Più tocchi ravvicinati mandano insieme l'ultima scelta.
local waiting = false
local function change(options: Rules.Settings, chosen: boolean?)
	apply(options, chosen)
	if waiting then
		return
	end
	waiting = true
	task.delay(0.12, function()
		waiting = false
		Net.Settings:FireServer(options.music, options.effects, options.light, options.trades)
	end)
end

function Profile.tabs(panel: Frame, names: { string }, color: Color3): { Frame }
	local pages: { Frame } = {}
	local buttons: { TextButton } = {}
	local width = 0.96 / #names
	local shown = 1
	local function show(index: number)
		shown = index
		for i, page in pages do
			page.Visible = i == index
			buttons[i].BackgroundColor3 = if i == index then color else Ui.SLATE
			buttons[i].SelectionOrder = if i == index then -1 else 0
		end
	end
	for index, name in names do
		local tab = Ui.button(
			panel,
			`Tab_{name}`,
			scale(0.03 + (index - 1) * width, 0.18),
			scale(width - 0.02, 0.16),
			if index == 1 then color else Ui.SLATE,
			0.5
		)
		Ui.title(tab, 0.07, 0.16, 0.86, 0.65).Text = string.upper(name)
		buttons[index] = tab
		pages[index] = Ui.make("Frame", {
			Name = name,
			BackgroundTransparency = 1,
			Position = scale(0, 0.36),
			Size = scale(1, 0.62),
			Visible = index == 1,
		}, panel)
		tab.Activated:Connect(function()
			show(index)
			Ui.cascade(pages[index])
		end)
	end
	Ui.pager(buttons, function(step)
		show((shown - 1 + step) % #names + 1)
	end)
	active = panel
	panel.Destroying:Once(function()
		if active == panel then
			active = nil
			refresh = nil
		end
	end)
	return pages
end

local function card(parent: Instance, x: number, y: number, w: number, h: number): Frame
	local row = Ui.make("Frame", { Position = scale(x, y), Size = scale(w, h), BackgroundColor3 = Ui.SLATE }, parent)
	Ui.round(row, 0.18, 2)
	Ui.ramp(row)
	return row
end

local function controls(page: Frame, options: Rules.Settings)
	local function volume(y: number, key: "music" | "effects")
		local row = card(page, 0.025, y, 0.49, 0.29)
		local value = if key == "music" then options.music else options.effects
		local bar = Ui.bar(row, 0.22, 0.58, 0.56, 0.3, Ui.BLUE)
		local label = Ui.title(row, 0.21, 0.08, 0.58, 0.43)
		local function draw()
			label.Text = `{string.upper(key)}  {value}%`
			bar(value / 100)
		end
		draw()
		for _, step in { -10, 10 } do
			local minus = step < 0
			local button = Ui.button(
				row,
				key .. (if minus then "Minus" else "Plus"),
				scale(if minus then 0.02 else 0.82, 0.055),
				scale(0.16, 0.89),
				Ui.BLUE
			)
			Ui.title(button, 0.1, 0.12, 0.8, 0.75).Text = if minus then "−" else "+"
			button.Activated:Connect(function()
				value = math.clamp(value + step, 0, 100)
				if key == "music" then
					options.music = value
				else
					options.effects = value
				end
				change(options)
				draw()
			end)
		end
	end
	local function toggle(y: number, key: "light" | "trades", name: string)
		local row = card(page, 0.535, y, 0.44, 0.29)
		Ui.title(row, 0.035, 0.23, 0.62, 0.54).Text = name
		local value = if key == "light" then Alive.light else options.trades
		local button = Ui.button(row, key, scale(0.69, 0.055), scale(0.29, 0.89), Ui.GREEN, 0.5)
		local label = Ui.title(button, 0.09, 0.19, 0.82, 0.62)
		local function draw()
			label.Text = if value then "ON" else "OFF"
			button.BackgroundColor3 = if value then Ui.GREEN else Ui.GREY
		end
		draw()
		button.Activated:Connect(function()
			value = not value
			if key == "light" then
				options.light = value
			else
				options.trades = value
			end
			change(options, key == "light")
			draw()
		end)
	end
	local guide = Ui.button(page, "HowToPlay", scale(0.79, 0.02), scale(0.185, 0.285), Ui.PURPLE, 0.3) -- alla sua sinistra i codici (Hud)
	local words = Ui.title(guide, 0.08, 0.12, 0.84, 0.72)
	words.Text, words.TextWrapped = "HOW TO PLAY", true
	guide.Activated:Connect(function()
		if Ui.back then
			Ui.back()
		end
		if Profile.onGuide then
			Profile.onGuide()
		end
	end)
	volume(0.345, "music")
	volume(0.675, "effects")
	toggle(0.345, "light", "LIGHT GRAPHICS")
	toggle(0.675, "trades", "TRADE REQUESTS")
end

local function titles(page: Frame, save: Rules.Save): (Rules.Save) -> ()
	local count = 1 + #Config.titles
	for _, item in Config.achievements do
		if item.title then
			count += 1
		end
	end
	local rows = math.ceil(count / 3)
	local shelf = Ui.shelf(page, scale(0.012, 0), scale(0.976, 1), rows / 3)
	local index = 0
	local draws: { (Rules.Save) -> () } = {}
	local function add(id: string, name: string, hint: string, color: Color3)
		local x, y = 0.014 + index % 3 * 0.325, (index // 3 + 0.08) / rows
		index += 1
		local owned = Rules.ownsTitle(save, id)
		local cell: GuiObject
		if owned then
			local button = Ui.button(shelf, `Title_{id}`, scale(x, y), scale(0.305, 0.84 / rows), color)
			button.Activated:Connect(function()
				Net.Title:FireServer(id)
			end)
			cell = button
		else
			cell = card(shelf, x, y, 0.305, 0.84 / rows)
			cell.Selectable = true
		end
		local words = Ui.title(cell, 0.04, 0.11, 0.92, 0.41)
		words.Text = name
		words.TextColor3 = if owned then Ui.WHITE else Ui.GREY
		local sub = Ui.text(cell, 0.04, 0.54, 0.92, 0.33)
		sub.Text = hint
		if owned then
			table.insert(draws, function(current)
				local selected = current.title == id
				cell.BackgroundColor3 = if selected then Ui.GREEN else color
				sub.Text = if selected then "✔ Equipped" elseif id == "auto" then "Use best rarity" else "Equip"
			end)
		end
	end
	add("auto", "AUTOMATIC", "", Ui.BLUE)
	for i = #Config.titles, 1, -1 do
		local title = Config.titles[i]
		add(title.id, title.name, `Find 1 in {format(title.from)}`, Color3.fromHex(title.color):Lerp(Ui.DARK, 0.25))
	end
	for _, item in Config.achievements do
		if item.title then
			local goal = if item.goal == 1 then item.name else `{item.name} • {format(item.goal)}`
			add(item.id, item.title, `Claim {goal}`, Ui.PURPLE)
		end
	end
	return function(current)
		for _, draw in draws do
			draw(current)
		end
	end
end

-- Gli stili, tipo per tipo: i colori veri fanno da anteprima, quelli chiusi dicono che cosa manca.
local KINDS = { portal = "PORTAL", trail = "TRAIL", party = "PARTY" }
local function styles(page: Frame, save: Rules.Save): (Rules.Save) -> ()
	local COLUMNS, CELL, HEAD = 4, 0.42, 0.17 -- altezze in pagine
	local tall = 0
	local lists: { [string]: { Config.Style } } = {}
	for _, kind in Config.styleKinds do
		lists[kind] = table.clone(Config.styles[kind])
		if kind == "trail" then
			table.move(Config.passTrails, 1, #Config.passTrails, #lists[kind] + 1, lists[kind])
			for _, item in Config.seasonTrails do -- quelle delle stagioni solo se si hanno
				if Rules.styleOpen(save, item) then
					table.insert(lists[kind], item)
				end
			end
		end
		tall += HEAD + math.ceil(#lists[kind] / COLUMNS) * CELL
	end
	local shelf = Ui.shelf(page, scale(0.012, 0), scale(0.976, 1), tall)
	local draws: { (Rules.Save) -> () } = {}
	local top = 0
	for _, kind in Config.styleKinds do
		local head = Ui.title(shelf, 0.02, (top + 0.02) / tall, 0.5, (HEAD - 0.04) / tall)
		head.Text, head.TextColor3 = KINDS[kind], Ui.GOLD
		head.TextXAlignment = Enum.TextXAlignment.Left
		top += HEAD
		for index, item in lists[kind] do
			local x = 0.014 + (index - 1) % COLUMNS * 0.2435
			local y = (top + (index - 1) // COLUMNS * CELL) / tall
			local cell =
				Ui.button(shelf, `Style_{kind}_{item.id}`, scale(x, y), scale(0.23, (CELL - 0.04) / tall), Ui.SLATE)
			local swatch = Ui.make("Frame", {
				Position = scale(0.06, 0.1),
				Size = scale(0.88, 0.3),
				BackgroundColor3 = Ui.WHITE,
			}, cell)
			Ui.round(swatch, 0.4, 2)
			local keys = {}
			for i, hex in item.colors do
				keys[i] = ColorSequenceKeypoint.new((i - 1) / (#item.colors - 1), Color3.fromHex(hex))
			end
			Ui.make("UIGradient", { Color = ColorSequence.new(keys) }, swatch)
			local name, sub = Ui.title(cell, 0.04, 0.44, 0.92, 0.27), Ui.text(cell, 0.04, 0.72, 0.92, 0.2)
			name.Text = item.name
			local need = if item.need then Config.byId[item.need] else nil
			local badge = if item.pass
				then Ui.sticker(cell, "icon_crown", "👑", 0.085, 0.82, 0.25)
				elseif need then Ui.sticker(cell, "icon_lock", "🔒", 0.085, 0.82, 0.25)
				else nil
			local owned: boolean?
			cell.Activated:Connect(function()
				if not owned and item.pass then
					Sound.play("nope")
				elseif owned or not item.price then
					Net.Style:FireServer(kind, item.id)
				else
					Net.BuyTrail:FireServer(item.id) -- se i soldi non bastano il server non fa nulla
				end
			end)
			table.insert(draws, function(current)
				local open, worn = Rules.styleOpen(current, item), current.style[kind] == item.id
				if open and owned == false then
					Sound.play("found")
					Ui.sparks(cell, Color3.fromHex(item.colors[1]))
				end
				owned = open
				cell.BackgroundColor3 = if worn then Ui.GREEN elseif open then Ui.PURPLE else Ui.SLATE
				swatch.BackgroundTransparency = if open then 0 else 0.55
				name.TextColor3 = if open then Ui.WHITE else Ui.GREY
				if badge then
					badge.Visible = not open
					sub.Position = scale(if open then 0.04 else 0.15, 0.72)
					sub.Size = scale(if open then 0.92 else 0.81, 0.2)
				end
				sub.Text = if worn
					then "✔ Equipped"
					elseif item.pass and not open then "In the SHOP"
					elseif item.price and not open then `${format(item.price)}: x{item.sand} sand`
					elseif item.sand and item.sand > 1 then `Equip (x{item.sand} sand)`
					elseif open or not need then "Equip"
					else `{need.name}: {format(math.min(Rules.progress(current, need), need.goal))}/{format(
						need.goal
					)}`
			end)
		end
		top += math.ceil(#lists[kind] / COLUMNS) * CELL
	end
	return function(current)
		for _, draw in draws do
			draw(current)
		end
	end
end

-- I compagni: chi è già arrivato si tocca per farsi seguire, gli altri dicono dove cercarli.
local GIFTS = { cash = "+%.0f%% cash", luck = "+%.0f%% luck", gift = "+%.0f%% visitor gifts" }
local function pals(page: Frame, save: Rules.Save): (Rules.Save) -> ()
	local list: { Config.Pal } = {} -- prima quelli delle stagioni che si hanno, poi quelli delle epoche
	for _, pal in Config.seasonPals do
		if Rules.hasPal(save, pal) then
			table.insert(list, pal)
		end
	end
	table.move(Config.pals, 1, #Config.pals, #list + 1, list)
	local rows = math.ceil(#list / 4)
	local shelf = Ui.shelf(page, scale(0.012, 0), scale(0.976, 1), rows / 2)
	local draws: { (Rules.Save) -> () } = {}
	for index, pal in list do
		local look = `pal_{pal.look or pal.id}`
		local owned = Rules.hasPal(save, pal)
		local x, y = 0.014 + (index - 1) % 4 * 0.2435, ((index - 1) // 4 + 0.02) / rows
		local cell = Ui.button(shelf, `Pal_{pal.id}`, scale(x, y), scale(0.23, 0.93 / rows), Ui.SLATE, 0.08)
		if Meshes.models[look] then
			Ui.icon(cell, look, pal.mark or 1, 0.52, not owned)
		end
		local name = Ui.title(cell, 0.04, 0.48, 0.92, 0.17)
		name.Text, name.TextColor3 = if owned then pal.name else "???", if owned then Ui.WHITE else Ui.GREY
		local gift = Ui.text(cell, 0.04, 0.655, 0.92, 0.13)
		if not owned then
			for _, info in Config.eras do
				if info.id == pal.era then
					gift.Text = `5 shards in {info.name}`
				end
			end
			cell.Activated:Connect(function()
				Sound.play("nope")
			end)
			continue
		end
		gift.TextColor3 = Ui.LIME
		local bar = Ui.bar(cell, 0.06, 0.81, 0.88, 0.13, Ui.GOLD)
		local worn = false
		cell.Activated:Connect(function()
			Net.Pal:FireServer(if worn then "" else pal.id)
		end)
		table.insert(draws, function(current)
			worn = current.pal == pal.id
			cell.BackgroundColor3 = if worn then Ui.GREEN else Ui.PURPLE
			local level, share = Rules.palLevel(current.pals[pal.id] or 0)
			gift.Text = string.format(GIFTS[pal.kind], Rules.palWorth(pal, level) * 100)
			bar(share, if level == Config.palLevels then "MAX LEVEL" else `LEVEL {level}`)
		end)
	end
	return function(current)
		for _, draw in draws do
			draw(current)
		end
	end
end

local function records(page: Frame): (Rules.Save) -> ()
	local tiles: { [string]: { row: Frame, number: TextLabel, label: TextLabel } } = {}
	local index = 0
	local function tile(icon: string, value: string?, label: string)
		local item = tiles[icon]
		if not item then
			local row = card(page, 0.024 + index % 4 * 0.241, 0.025 + index // 4 * 0.33, 0.228, 0.29)
			index += 1
			Ui.sticker(row, icon, "", 0.15, 0.33, 0.63)
			local number = Ui.title(row, 0.27, 0.08, 0.69, 0.5)
			number.TextColor3 = Ui.GOLD
			item = { row = row, number = number, label = Ui.text(row, 0.035, 0.61, 0.93, 0.29) }
			tiles[icon] = item
		end
		item.row.Visible = value ~= nil
		item.number.Text, item.label.Text = value or "", label
	end
	return function(save)
		local stats = save.lifetime
		tile("icon_rocket", format(stats.throws), "Throws")
		tile("icon_target", format(stats.perfect), "PERFECT throws")
		tile("icon_fire", format(stats.streak), "Best streak")
		tile("orb", format(stats.orbs), "Time orbs")
		tile(
			"icon_gem",
			if save.best > 0 then `1 in {format(math.round(save.best))}` else "—",
			if Rules.parse(save.bestKey) then Rules.creatureName(save.bestKey) else "Rarest find"
		)
		tile("icon_book", `{stats.discoveries}/{#Config.objects * #Config.eras}`, "Discoveries")
		tile("icon_bolt", `${format(stats.income)}`, "Best cash / sec")
		tile("icon_cash", `${format(stats.cash)}`, "Lifetime cash")
		tile("icon_trade", format(stats.trades), "Trades")
		tile("icon_rebirth", format(Rules.progress(save, Config.byId.rebirths_1)), "Rebirths")
		tile("icon_heart", format(stats.visitors), "Happy visitors")
		tile("icon_top", if rank then `#{rank}` else nil, "World rank")
	end
end

function Profile.open(save: Rules.Save): Frame
	local panel = Ui.panel("SettingsPanel", "SETTINGS", Ui.TEAL, "icon_settings", "⚙️")
	local pages = Profile.tabs(panel, { "Settings", "Pals", "Styles", "Titles", "Records" }, Ui.TEAL)
	controls(pages[1], settings :: Rules.Settings)
	local drawPals = pals(pages[2], save)
	local drawRecords = records(pages[5])
	local drawStyles, drawTitles = styles(pages[3], save), titles(pages[4], save)
	refresh = function(current)
		drawPals(current)
		drawStyles(current)
		drawTitles(current)
		drawRecords(current)
	end
	refresh(save)
	return pages[1]
end

function Profile.achievements(page: Frame, save: Rules.Save)
	local count = #Config.achievements
	local tab = page.Parent and page.Parent:FindFirstChild("Tab_Achievements")
	local badge = Ui.badge(tab :: TextButton)
	local shelf = Ui.shelf(page, scale(0.012, 0), scale(0.976, 1), count / 3)
	local draws: { (Rules.Save, number) -> () } = {}
	for index, item in Config.achievements do
		local row = card(shelf, 0.015, 0, 0.95, 0.88 / count)
		Ui.sticker(row, item.icon, "", 0.05, 0.5, 0.91)
		local name = Ui.text(row, 0.1, 0.06, 0.41, 0.45)
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.Text = item.name
		local bar = Ui.bar(row, 0.1, 0.55, 0.41, 0.34, Ui.GREEN)
		local prize = Ui.title(row, 0.53, if item.title then 0.1 else 0.25, 0.25, 0.45)
		prize.Text, prize.TextColor3 = `+{Config.achievementReward} GOLDEN`, Ui.GOLD
		if item.title then
			Ui.text(row, 0.53, 0.54, 0.25, 0.33).Text = `+ {item.title}`
		end
		local claim = Ui.button(row, `Claim_{item.id}`, scale(0.8, 0.055), scale(0.185, 0.89), Ui.GREEN)
		Ui.title(claim, 0.06, 0.18, 0.88, 0.64).Text = "CLAIM"
		claim.Visible = false
		claim.Activated:Connect(function()
			Net.Claim:FireServer(item.id)
		end)
		local check = Ui.title(row, 0.8, 0.18, 0.185, 0.64)
		check.Text, check.TextColor3 = "✔", Ui.LIME
		draws[index] = function(current: Rules.Save, position: number)
			local value = math.min(Rules.progress(current, item), item.goal)
			local countText = string.format("%.0f/%.0f", value, item.goal)
			if item.stat == "cash" and (value == item.goal or format(value) ~= format(item.goal)) then
				countText = `{format(value)}/{format(item.goal)}`
			end
			bar(value / item.goal, countText)
			row.Position = scale(0.015, (position + 0.06) / count)
			local done = current.claimed[item.id] == true
			if done and claim.Visible and page.Visible then
				Sound.play("buy")
			end
			check.Visible = done
			claim.Visible = not done and value >= item.goal
			row.Selectable = not claim.Visible
			row.BackgroundColor3 = if claim.Visible then Ui.TEAL else Ui.SLATE
		end
	end
	refresh = function(current)
		local position = 0
		for group = 1, 3 do
			for index, item in Config.achievements do
				local order = if current.claimed[item.id]
					then 3
					elseif Rules.progress(current, item) >= item.goal then 1
					else 2
				if order == group then
					draws[index](current, position)
					position += 1
				end
			end
			if group == 1 then
				badge(if position > 0 then tostring(position) else "")
			end
		end
	end
	refresh(save)
end

return Profile
