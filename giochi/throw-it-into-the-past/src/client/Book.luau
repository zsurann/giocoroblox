--!strict
-- Il libro delle scoperte: una linguetta per epoca con i suoi reperti, che scorrono, il dettaglio a destra e le probabilità.
-- Si costruisce quando si apre e disegna un'epoca sola alla volta: tutti i modelli insieme bloccherebbero il telefono.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Ui = require(script.Parent.Ui)

local make, round, text, title = Ui.make, Ui.round, Ui.text, Ui.title
local format = EconomyMath.formatNumber
local STRIP = 0.76 -- larghezza della striscia delle epoche
local TABS = 6.6 -- epoche in vista: la mezza che spunta dice che si scorre
local COLUMNS, ROWS = 4, 2 -- caselle in vista

local Book = {}

-- I reperti arrivati da quando il libro è stato aperto l'ultima volta: il numero sul tasto e un punto sulla casella.
local unseen: { [string]: boolean } = {}
-- Tutti quelli già incontrati: ciò che torna da una rinascita o da uno scambio non è una novità.
local known: { [string]: boolean }? = nil
-- Quante versioni nuove da allora: il numero sta sul tasto VERSIONS.
Book.fresh = 0

function Book.countUnseen(): number
	local count = 0
	for _ in unseen do
		count += 1
	end
	return count
end

-- Guarda il salvataggio appena arrivato. Il primo non ha novità: sono cose di ieri.
function Book.learn(save: Rules.Save)
	local first = known == nil
	local met = known or {}
	known = met
	for key in save.finds do
		if not met[key] then
			met[key] = true
			unseen[key] = not first or nil
		end
	end
	for key in unseen do
		if not save.finds[key] then -- dato via prima di guardarlo
			unseen[key] = nil
		end
	end
end

-- Le carte delle probabilità crescono con la rarità: quanto è difficile si vede prima di leggere.
local function drawCards(row: Frame, luck: number)
	row:ClearAllChildren()
	local x = 0
	for kind, outcomes in { Rules.sizeOutcomes(luck), Rules.markOutcomes(luck) } do
		local percents = EconomyMath.oddsPercent(outcomes)
		for index, outcome in outcomes do
			local height = 0.5 + 0.25 * index / #outcomes
			local card: Frame = make("Frame", {
				Position = UDim2.fromScale(x, 1 - height),
				Size = UDim2.fromScale(0.0925, height),
				BackgroundColor3 = (if index == 1
					then Ui.GREY
					else Color3.fromHex(if kind == 1 then Rules.color(index, 1) else Rules.color(1, index))):Lerp(
					Ui.DARK,
					0.15
				),
			}, row)
			round(card, 0.1, if index == #outcomes then 3.5 else 2.5)
			Ui.gloss(card, 0.1)
			text(card, 0.05, 0.5, 0.9, 0.34).Text = outcome.id
			local percent = percents[outcome.id]
			local share = text(row, x - 0.002, 1 - height - 0.24, 0.0965, 0.22)
			share.Text = string.format(if percent < 1 then "%.3f%%" else "%.1f%%", percent)
			share.TextColor3 = Ui.GOLD
			x += 0.0985
		end
		x += 0.018 -- uno stacco tra le taglie e i segni
	end
end

local function bestPal(): number
	local best = 0
	for _, pal in Config.pals do
		if pal.kind == "luck" then
			best = math.max(best, Rules.palWorth(pal, Config.palLevels))
		end
	end
	return best
end

local function bookLuck(): number
	local total = 0
	for _, power in Config.powers do
		total += if power.kind == "luck" then power.amount else 0
	end
	return total
end

local function drawOdds(page: Frame, save: Rules.Save)
	-- cosa moltiplica la fortuna, in fila: il prodotto è l'ultimo
	local levels = Config.orb.levels
	local jackpot = levels[#levels]
	local parts = {
		{ `{Config.maxStreak} PERFECTs in a row`, 1 + Config.maxStreak, Ui.GREEN },
		{ "Lucky age", Config.hotEraLuck, Ui.TEAL },
		{ "Frozen second", Config.bar.luck, Ui.BLUE },
		{ "Last past stage", 1 + Config.stageLuck * (Config.past * Config.stages - 1), Ui.GREEN },
		{ "Golden throw", Config.goldenLuck, Ui.ORANGE },
		{ "Time storm", Config.events[1].luck, Ui.PINK },
		{ "JACKPOT · ALL GREEN", Rules.orbLuck(#levels, jackpot.clicks[2], jackpot.clicks[2]), Ui.BLUE },
		{ "Time tree", 1 + Config.treeLevels * Config.tree[1].step, Ui.PURPLE },
		{ "Pet pen", 1 + bestPal(), Color3.fromHex("5B6CFF") },
		{ "Book powers", 1 + bookLuck(), Ui.RED },
	}
	if Players.LocalPlayer:GetAttribute("CanBuyThrows") == true then
		table.insert(parts, { "Luck boosts", Config.boost.factor ^ 2, Ui.LIME })
	end
	if Rules.live.luck > 1 then -- un potenziamento acceso dall'Owner
		table.insert(parts, { "Live event", Rules.live.luck, Ui.GOLD })
	end
	local best, step = 1, 0.84 / #parts
	for index, part in parts do
		local words, luck, color = part[1] :: string, part[2] :: number, part[3] :: Color3
		best *= luck
		local chip: Frame = make("Frame", {
			Position = UDim2.fromScale((index - 1) * step, 0),
			Size = UDim2.fromScale(step - 0.013, 0.2),
			BackgroundColor3 = color:Lerp(Ui.DARK, 0.15),
		}, page)
		round(chip, 0.16, 2.5)
		title(chip, 0.05, 0.06, 0.9, 0.52).Text = `x{luck}`
		text(chip, 0.04, 0.6, 0.92, 0.32).Text = words
		text(page, index * step - 0.0135, 0.06, 0.014, 0.12).Text = if index < #parts then "×" else "="
	end
	local total = title(page, 0.842, 0, 0.158, 0.125)
	total.Text, total.TextColor3 = `x{format(best)}`, Ui.GOLD
	text(page, 0.842, 0.125, 0.158, 0.07).Text = "LUCK, at most"

	local cards: Frame = make("Frame", {
		Position = UDim2.fromScale(0, 0.455),
		Size = UDim2.fromScale(1, 0.32),
		BackgroundTransparency = 1,
	}, page)
	local buttons: { [number]: TextButton } = {}
	local lucks = { 1, 2, 6, 60, best }
	-- quanto è facile ogni livello di fortuna di un lancio, e cosa porta
	local shares: { TextLabel } = {}
	for index, level in levels do
		local chip: Frame = make("Frame", {
			Position = UDim2.fromScale((index - 1) * 0.2525, 0.785),
			Size = UDim2.fromScale(0.2425, 0.135),
			BackgroundColor3 = Color3.fromHex(level.color):Lerp(Ui.DARK, 0.35),
		}, page)
		round(chip, 0.2, 2.5)
		shares[index] = title(chip, 0.04, 0.04, 0.92, 0.52)
		local few, many = level.clicks[1], level.clicks[2]
		text(chip, 0.04, 0.56, 0.92, 0.38).Text =
			`{if few < many then `{few} or {many}` else many} clicks, +{level.luck * 100}% each`
	end
	local function pick(chosen: number)
		for index, button in buttons do
			button.BackgroundColor3 = if index == chosen then Ui.BLUE else Ui.SLATE;
			(button:FindFirstChildOfClass("UIStroke") :: UIStroke).Color = if index == chosen then Ui.WHITE else Ui.DARK
		end
		drawCards(cards, lucks[chosen])
		local percents = EconomyMath.oddsPercent(Rules.levelOutcomes(lucks[chosen], false))
		for index, level in levels do
			shares[index].Text = string.format("%s %.1f%%", level.name, percents[level.id])
		end
	end
	for index, luck in lucks do
		local button = Ui.button(
			page,
			`Luck{index}`,
			UDim2.fromScale((index - 1) * 0.2025, 0.205),
			UDim2.fromScale(0.19, 0.24), -- sul telefono 44 px: di meno è piccolo per un dito
			Ui.SLATE
		)
		title(button, 0.06, 0.2, 0.88, 0.6).Text = `LUCK x{format(luck)}`
		buttons[index] = button
		button.Activated:Connect(function()
			pick(index)
		end)
	end
	pick(1)
	text(page, 0, 0.93, 1, 0.07).Text =
		`Each throw rolls a luck level, a size and a mark. Golden throw, or {Config.orb.pity} NORMAL in a row: LUCKY at least. A click off time is worth half; quick repeats have none.`
end

-- Le versioni di un'epoca, tutte in vista: un reperto per colonna, una finitura per riga. In fondo alla riga il premio.
local function drawVersions(page: Frame, save: Rules.Save, era: number)
	local id = Config.eras[era].id
	local left, step, top, high = 0.125, 0.0395, 0.17, 0.138
	for column, object in Config.objects do
		local key = Rules.key(object.id, id)
		local slot: Frame = make("Frame", {
			Position = UDim2.fromScale(left + (column - 1) * step, 0),
			Size = UDim2.fromScale(step, top),
			BackgroundTransparency = 1,
		}, page)
		Ui.icon(slot, key, nil, nil, save.versions[key] == nil)
	end
	for mark, info in Config.marks do
		local color, y = Color3.fromHex(info.color), top + (mark - 1) * high
		local count = Rules.pageCount(save, era, mark)
		local name = text(page, 0, y + high * 0.14, left - 0.01, high * 0.66)
		name.Text, name.TextColor3 = info.id, color
		for column, object in Config.objects do
			local owned = Rules.hasVersion(save, Rules.key(object.id, id), mark)
			local cell: Frame = make("Frame", {
				Position = UDim2.fromScale(left + (column - 0.96) * step, y + high * 0.06),
				Size = UDim2.fromScale(step * 0.92, high * 0.86),
				BackgroundColor3 = if owned then color:Lerp(Ui.DARK, 0.1) else color:Lerp(Ui.DARK, 0.82),
			}, page)
			round(cell, 0.22, 1.5)
			if owned then
				Ui.gloss(cell, 0.22)
				Ui.symbol(text(cell, 0.1, 0.14, 0.8, 0.72), "✔")
			end
		end
		local prize, done = Config.pages[mark], count == #Config.objects
		Ui.bar(page, 0.765, y + high * 0.06, 0.235, high * 0.86, if done then Ui.GREEN else color:Lerp(Ui.DARK, 0.35))(
			count / #Config.objects,
			if done
				then `✔ +{prize.cash * 100}% cash forever`
				else `{count}/{#Config.objects}: +{prize.cash * 100}% cash, ⭐ {prize.golden}`
		)
	end
	text(page, 0.765, 0.01, 0.235, 0.14).Text = "Fill a row: cash forever"
end

function Book.open(save: Rules.Save, multiplier: number, odds: boolean?)
	local found = Rules.discoveries(save)
	local panel = Ui.panel("BookPanel", "TIME BOOK", Ui.BLUE, "icon_book", "")
	local setTotal = Ui.bar(panel, 0.655, 0.03, 0.26, 0.085, Ui.GREEN)
	-- le linguette: del futuro mai raggiunto ce n'è una sola, "???", e in fondo le ODDS
	local crossed = Rules.crossed(save)
	local last = if crossed then #Config.eras else Config.past + 1
	local ODDS = #Config.eras + 1
	local TOTAL = #Config.objects * (if crossed then #Config.eras else Config.past)
	local versions = false -- si guardano i reperti o le loro versioni?
	local new = table.clone(unseen) -- ognuno si segna finché non si cambia pagina
	table.clear(unseen)

	local page: Frame = make("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.018, 0.345),
		Size = UDim2.fromScale(0.964, 0.625),
	}, panel)
	-- le epoche sono più di quante ne stiano in fila: la striscia scorre, le ODDS restano sempre in vista
	local strip = Ui.shelf(panel, UDim2.fromScale(0.014, 0.15), UDim2.fromScale(STRIP, 0.19), 1)
	strip.ScrollingDirection = Enum.ScrollingDirection.X
	strip.CanvasSize = UDim2.fromScale(STRIP * math.max(1, last / TABS), 0) -- in parti della finestra, non della striscia
	strip.ScrollBarThickness = 4
	local tabs: { [number]: TextButton } = {}
	local order: { number } = {}
	local badges: { (string) -> () } = {}
	local turn: (() -> ())?

	local shown = 1
	local swap: TextButton
	local function center(seconds: number) -- l'epoca scelta sta al centro della striscia
		local window = strip.AbsoluteWindowSize.X
		local canvas = window * math.max(1, last / TABS)
		if shown < ODDS then
			local at = math.clamp((shown - 0.5) / last * canvas - window / 2, 0, canvas - window)
			Ui.tween(strip, seconds, Enum.EasingStyle.Quad, { CanvasPosition = Vector2.new(at, 0) })
		end
	end
	task.delay(0.4, center, 0.1) -- finita l'animazione di apertura: prima le misure sono più piccole
	local function show(tab: number)
		shown = tab
		versions = versions and tab < ODDS
		local all = TOTAL * #Config.marks
		setTotal(
			if versions then save.lifetime.versions / all else found / TOTAL,
			if versions then `{save.lifetime.versions}/{all}` else `{found}/{TOTAL}`
		);
		(swap:FindFirstChildOfClass("UIStroke") :: UIStroke).Color = if versions then Ui.WHITE else Ui.DARK
		page:ClearAllChildren()
		turn = nil
		for index, button in tabs do
			local on = index == tab
			local stroke = button:FindFirstChildOfClass("UIStroke") :: UIStroke
			stroke.Color = if on then Ui.WHITE else Ui.DARK
			button.ZIndex = if on then 2 else 1
			button.SelectionOrder = if on then -1 else 0
		end
		center(0.25)
		local info = Config.eras[tab]
		if not info then
			drawOdds(page, save)
			return
		end
		if Rules.eraName(save, tab) ~= info.name then -- del futuro mai raggiunto non si svela niente
			title(page, 0.3, 0.2, 0.4, 0.4).Text = "???"
			text(page, 0.2, 0.64, 0.6, 0.12).Text = "Throw past today!"
			badges[tab]("")
			return
		end
		if versions then
			drawVersions(page, save, tab)
			return
		end
		local plain = Color3.fromHex(info.color)
		local count = Rules.eraFinds(save, tab)
		-- un gradino ogni quattro creature: si vede quanto manca al prossimo raddoppio dei soldi
		local sets = #Config.objects // Config.set.every
		local steps: Frame = make("Frame", {
			Name = "Sets",
			Position = UDim2.fromScale(0, 0.885),
			Size = UDim2.fromScale(0.385, 0.115),
			BackgroundTransparency = 1,
		}, page)
		Ui.sticker(steps, "icon_cash", "", 0.055, 0.5, 1.05)
		for step = 1, sets do
			local wide = 0.88 / sets
			local share = math.clamp(count / Config.set.every - step + 1, 0, 1)
			Ui.bar(steps, 0.12 + (step - 1) * wide, 0, wide * 0.94, 1, plain)(
				share,
				`x{Rules.setBonus(step * Config.set.every)}`
			)
		end
		-- il potere dell'epoca: spento finché ne manca uno, d'oro da allora in poi
		local owned = save.powers[info.id] == true
		local chip: Frame = make("Frame", {
			Name = "Power",
			Position = UDim2.fromScale(0.395, 0.885),
			Size = UDim2.fromScale(0.28, 0.115),
			BackgroundColor3 = if owned then Ui.GOLD else Ui.SLATE,
		}, page)
		round(chip, 0.3, 2)
		if owned then
			Ui.gloss(chip, 0.3)
			Ui.sweep(chip, 0.3)()
		end
		Ui.sticker(chip, if owned then "icon_bolt" else "icon_lock", if owned then "" else "", 0.09, 0.5, 0.93)
		text(chip, 0.17, 0.1, 0.8, 0.8).Text = if owned
			then Rules.powerText(info.id)
			else `Find all {#Config.objects}: {Rules.powerText(info.id)}`

		-- Il dettaglio di ciò che si tocca
		local detail: Frame = make("Frame", {
			Name = "Detail",
			Position = UDim2.fromScale(0.69, 0),
			Size = UDim2.fromScale(0.31, 1),
			BackgroundColor3 = Ui.SLATE,
		}, page)
		round(detail, 0.06, 2.5)
		local marks: { UIStroke } = {}
		local function pick(index: number)
			local object = Config.objects[index]
			local key = Rules.key(object.id, info.id)
			local find = save.finds[key]
			for each, stroke in marks do
				stroke.Color = if each == index then Ui.WHITE else Ui.DARK
				Ui.thickness(stroke, if each == index then 3.5 else 2)
			end
			for _, child in detail:GetChildren() do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
			local stand: Frame = make("Frame", {
				Position = UDim2.fromScale(0.04, 0.03),
				Size = UDim2.fromScale(0.92, 0.48),
				BackgroundColor3 = if find then Ui.rare(find.size, find.mark, plain) else plain:Lerp(Ui.DARK, 0.6),
			}, detail)
			round(stand, 0.1)
			Ui.ramp(stand)
			Ui.art(stand, "rays", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
			local _, spin = Ui.icon(stand, key, if find then find.mark else nil, nil, find == nil)
			turn = spin
			Ui.pop(stand, 0.85, 0.25)
			local name = title(detail, 0.03, 0.525, 0.94, 0.17)
			local rare = text(detail, 0.04, 0.7, 0.92, 0.1)
			local earns = text(detail, 0.04, 0.805, 0.92, 0.1)
			local note = text(detail, 0.04, 0.905, 0.92, 0.085)
			if find then
				local words = Rules.title(find.size, find.mark)
				name.Text = string.upper(Meshes.names[key])
				rare.Text = if words == ""
					then "Normal"
					else `{words}  1 in {format(math.round(Rules.rarity(find.size, find.mark)))}`
				rare.TextColor3 = if words == "" then Ui.WHITE else Color3.fromHex(Rules.color(find.size, find.mark))
				local income = Rules.findIncome(index, tab, find) * Rules.setBonus(count) * multiplier
				earns.Text =
					`+${format(income)}/s {if table.find(save.pen, key) then "in the pen" else "when in the pen"}`
				earns.TextColor3 = Ui.LIME
				note.Text =
					`{find.copies} {if find.copies == 1 then "copy" else "copies"}: each one +{Config.copyBonus * 100}%`
			else
				name.Text = "???"
				rare.Text = `{object.name} + {if Rules.reached(save, tab) then info.name else "???"}`
				rare.TextColor3 = Ui.GOLD
				earns.Text = `+{Config.discoveryBonus * 100}% cash forever`
				earns.TextColor3 = Ui.LIME
				note.Text = if not Rules.reached(save, tab)
					then `TRAIN: it takes {format(info.force)} force`
					elseif not save.objects[object.id] then `{object.name}: NET level {Rules.bagLevel(index)}`
					else `Throw the {object.name} there!`
			end
		end

		local lines = math.ceil(#Config.objects / COLUMNS)
		-- CanvasSize si misura sulla pagina, non sulla vetrina: senza il fattore la seconda fila resta tagliata
		local shelf = Ui.shelf(page, UDim2.fromScale(-0.006, 0), UDim2.fromScale(0.69, 0.865), lines / ROWS * 0.865)
		local first = 1
		for index, object in Config.objects do
			local key = Rules.key(object.id, info.id)
			local find = save.finds[key]
			local cell = Ui.card(
				shelf,
				key,
				UDim2.fromScale(0.008 + (index - 1) % COLUMNS * 0.245, ((index - 1) // COLUMNS + 0.02) / lines),
				UDim2.fromScale(0.232, 0.94 / lines),
				plain:Lerp(Ui.DARK, 0.62)
			)
			marks[index] = cell:FindFirstChildOfClass("UIStroke") :: UIStroke
			if find then
				Ui.find(cell, key, find.size, find.mark, 0.66, 0.32)
				if find.copies > 1 then
					local tag = Ui.tag(cell, `x{find.copies}`, Ui.ORANGE)
					tag.Position, tag.Size = UDim2.fromScale(0.18, 0.13), UDim2.fromScale(0.3, 0.22)
				end
				if new[key] then
					new[key] = nil
					first = index
					Ui.badge(cell)("!")
				end
			else
				Ui.icon(cell, key, nil, 0.72, true)
				local mark = title(cell, 0.76, 0.05, 0.2, 0.32) -- nell'angolo: la sagoma si deve vedere
				mark.Text, mark.TextColor3 = "?", Ui.GOLD
				text(cell, 0.05, 0.72, 0.9, 0.24).Text = object.name
			end
			cell.Activated:Connect(function()
				pick(index)
			end)
		end
		pick(first)
		badges[tab]("")
		task.defer(function() -- quello nuovo si vede subito
			shelf.CanvasPosition = Vector2.new(0, ((first - 1) // COLUMNS - 1) / ROWS * shelf.AbsoluteWindowSize.Y)
		end)
	end

	local start = Rules.farthest(save)
	swap = Ui.button(panel, "Versions", UDim2.fromScale(0.779, 0.17), UDim2.fromScale(0.1, 0.155), Ui.TEAL)
	swap.ZIndex = 2 -- il bollino passa sopra al tasto accanto
	Ui.sticker(swap, "icon_style", "", 0.5, 0.26, 0.56)
	text(swap, 0.05, 0.5, 0.9, 0.36).Text = "VERSIONS"
	Ui.badge(swap)(if Book.fresh > 0 then tostring(Book.fresh) else "")
	Book.fresh = 0
	swap.Activated:Connect(function()
		versions = not versions
		show(if shown < ODDS then shown else start)
	end)
	for tab = 1, last do
		order[tab] = tab
	end
	table.insert(order, ODDS)
	for _, tab in order do
		local info = Config.eras[tab]
		local known = info ~= nil and Rules.reached(save, tab)
		local button = Ui.button(
			if info then strip else panel,
			`Tab{tab}`,
			if info then UDim2.fromScale((tab - 1 + 0.04) / math.max(last, TABS), 0.1) else UDim2.fromScale(0.882, 0.17),
			if info then UDim2.fromScale(0.94 / math.max(last, TABS), 0.8) else UDim2.fromScale(0.1, 0.155),
			if not info then Ui.PURPLE elseif known then Color3.fromHex(info.color) else Ui.GREY
		)
		tabs[tab] = button
		if info then
			text(button, 0.04, 0.1, 0.92, 0.46).Text = if known
				then string.gsub(string.gsub(info.name, " Days", ""), " Age", "")
				else "???"
			text(button, 0.04, 0.54, 0.92, 0.34).Text = `{Rules.eraFinds(save, tab)}/{#Config.objects}`
			badges[tab] = Ui.badge(button)
			for _, object in Config.objects do
				if new[Rules.key(object.id, info.id)] then
					start = tab
					badges[tab]("!")
					break
				end
			end
		else
			text(button, 0.06, 0.24, 0.88, 0.5).Text = "ODDS"
		end
		button.Activated:Connect(function()
			show(tab)
		end)
	end
	Ui.pager({ tabs[1], tabs[ODDS] }, function(step)
		show(order[((table.find(order, shown) :: number) - 1 + step) % #order + 1])
	end)
	show(if odds then ODDS else start)

	local spinning = RunService.RenderStepped:Connect(function()
		if turn and not Ui.calm() then
			turn()
		end
	end)
	panel.Destroying:Once(function()
		spinning:Disconnect()
	end)
end

return Book
