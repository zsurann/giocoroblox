--!strict
-- La finestra del SEASON PASS: la creatura del mese e la Premium a sinistra, due file di premi che scorrono con il livello
-- in mezzo, il premio grande fisso a destra e le missioni di oggi sotto. Si apre da GIFTS; decide tutto il server.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Ui = require(script.Parent.Ui)

local at = UDim2.fromScale
local DAY = 86400
local ROBUX = utf8.char(0xE002)
local TIERS, SHOWN = #Config.season.tiers, 6 -- livelli in tutto e in vista

local SeasonPanel = {}

-- Un premio in parole: l'icona, il suo ripiego e la scritta (Gifts.show).
type Show = (Rules.Save, Config.Prize, string?) -> (string, string, string)
type Cell = { button: TextButton, note: TextLabel, tick: Frame, lock: Frame, tier: number, premium: boolean }

local function block(parent: Instance, name: string, position: UDim2, size: UDim2, color: Color3): Frame
	local frame: Frame =
		Ui.make("Frame", { Name = name, Position = position, Size = size, BackgroundColor3 = color }, parent)
	Ui.round(frame, 0.1, 2.5)
	Ui.ramp(frame)
	return frame
end

-- Apre la finestra e restituisce ciò che serve a chi la tiene aggiornata: il pannello, il disegno e da dove far scintille.
function SeasonPanel.open(save: Rules.Save, show: Show, premium: () -> ()): (Frame, (Rules.Save) -> (), GuiObject)
	local _, month = Rules.month(os.time())
	local tint = Color3.fromHex(month.color)
	local panel = Ui.panel("GiftsPanel", month.name, tint, "icon_season", "🏆", nil, 2.15)
	local function creature(parent: Instance, x: number, y: number, w: number, h: number) -- il modello vero del mese
		local stand = Ui.make("Frame", { Position = at(x, y), Size = at(w, h), BackgroundTransparency = 1 }, parent)
		Ui.icon(stand, `pal_{month.look}`)
	end

	local ends = Ui.title(panel, 0.63, 0.035, 0.26, 0.09)
	ends.Name, ends.ZIndex = "Ends", 2

	-- il quadro della creatura reale, con la Premium
	local hero = block(panel, "Hero", at(0.018, 0.18), at(0.166, 0.79), Ui.PURPLE)
	-- il quadro del mese, verticale: creatura in alto, sabbia in basso per il nome e la Premium
	local picture = Ui.art(hero, `hero_season_{month.id}`, at(0, 0), at(1, 1))
	if picture then
		picture.ScaleType = Enum.ScaleType.Crop
		Ui.round(picture, 0.1)
	else
		creature(hero, 0.06, 0.08, 0.88, 0.5)
	end
	local royal = Ui.title(hero, 0.04, 0.645, 0.92, 0.1)
	royal.Text, royal.TextColor3 = month.royal, Ui.GOLD
	local yours = Ui.title(hero, 0.06, 0.79, 0.88, 0.16)
	yours.Text = "✔ YOURS"
	local buy = Ui.button(panel, "Premium", at(0.028, 0.772), at(0.146, 0.185), Ui.GREEN)
	buy.ZIndex = 3
	Ui.title(buy, 0.05, 0.08, 0.9, 0.42).Text = "GET PREMIUM"
	local cost = Ui.title(buy, 0.05, 0.52, 0.9, 0.4)
	cost.Name = "Price"
	local product = Config.productById.season
	local price = product.price
	local function priced()
		cost.Text = if Players.LocalPlayer:GetAttribute("Owner")
			then "FREE"
			elseif product.asset == 0 then `SOON  {ROBUX}{price}`
			else `{ROBUX}{price}`
	end
	priced()
	if product.asset ~= 0 then
		task.spawn(function() -- quello vero cambia da giocatore a giocatore
			local ok, info = pcall(function(): any
				return (MarketplaceService :: any):GetProductInfoAsync(product.asset, Enum.InfoType.Product)
			end)
			if ok and info.PriceInRobux then
				price = info.PriceInRobux
				priced()
			end
		end)
	end
	buy.Activated:Connect(function()
		premium()
	end)

	-- livello, punti, come si fanno, CLAIM ALL
	local star =
		Ui.make("Frame", { Position = at(0.197, 0.18), Size = at(0.062, 0.128), BackgroundTransparency = 1 }, panel)
	Ui.sticker(star, "icon_star", "⭐", 0.5, 0.5, 1.15)
	local level = Ui.title(star, 0.2, 0.2, 0.6, 0.65)
	level.Name, level.ZIndex = "Level", 4
	local bar = Ui.bar(panel, 0.268, 0.2, 0.23, 0.088, Ui.GOLD)
	local ways = {}
	for _, source in Config.season.points do
		table.insert(ways, `{source.text} +{source.points}`)
	end
	local how = Ui.text(panel, 0.51, 0.18, 0.295, 0.128)
	how.TextWrapped, how.Text = true, table.concat(ways, "   ")
	local all = Ui.button(panel, "ClaimSeason", at(0.815, 0.178), at(0.163, 0.14), Ui.GREEN)
	Ui.title(all, 0.07, 0.17, 0.86, 0.66).Text = "CLAIM ALL"
	local count = Ui.badge(all)
	all.Activated:Connect(function()
		Net.Gift:FireServer("season")
	end)

	-- le due file, che scorrono insieme con il binario dei livelli
	for row, caption in { "PREMIUM", "FREE" } do
		local plate = block(
			panel,
			caption,
			at(0.197, if row == 1 then 0.325 else 0.615),
			at(0.082, 0.21),
			if row == 1 then Ui.ORANGE else Ui.BLUE
		)
		Ui.title(plate, 0.05, 0.3, 0.9, 0.4).Text = caption
	end
	local shelf: ScrollingFrame = Ui.make("ScrollingFrame", {
		Name = "Tiers",
		Position = at(0.285, 0.322),
		Size = at(0.572, 0.515),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = at(0.572 * TIERS / SHOWN, 0), -- in Scale si misura sul pannello, non sulla vetrina
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = Ui.GOLD,
		ScrollingDirection = Enum.ScrollingDirection.X,
		Selectable = false,
	}, panel)
	local function rail(name: string, color: Color3): Frame
		local line = Ui.make("Frame", {
			Name = name,
			Position = at(0.5 / TIERS, 0.466),
			Size = at((TIERS - 1) / TIERS, 0.05),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
		}, shelf)
		return line
	end
	rail("Rail", Color3.fromHex("0C0918"))
	local reached = rail("Reached", Ui.GOLD)
	local marks: { Frame } = {}
	local cells: { Cell } = {}
	for tier, info in Config.season.tiers do
		local mark = block(shelf, `Level{tier}`, at((tier - 0.68) / TIERS, 0.425), at(0.36 / TIERS, 0.13), Ui.SLATE)
		Ui.title(mark, 0.08, 0.04, 0.84, 0.92).Text = tostring(tier)
		marks[tier] = mark
		for row, caption in { "PREMIUM", "FREE" } do
			local royally = row == 1
			local icon, emoji, words = show(save, if royally then info.premium else info.free, month.look)
			local card = Ui.card(
				shelf,
				`{caption}_{tier}`,
				at((tier - 0.95) / TIERS, if royally then 0.012 else 0.578),
				at(0.9 / TIERS, 0.395),
				Ui.SLATE
			)
			Ui.sticker(card, icon, emoji, 0.5, 0.26, 0.45)
			Ui.text(card, 0.04, 0.47, 0.92, 0.21).Text = Ui.lines((string.gsub(words, " GOLDEN", "")))
			local note = Ui.title(card, 0.05, 0.72, 0.9, 0.23)
			note.Name = "Note"
			local tick = Ui.sticker(card, "icon_check", "✔", 0.83, 0.16, 0.3)
			local lock = Ui.sticker(card, "icon_lock", "🔒", 0.17, 0.16, 0.3)
			tick.ZIndex, lock.ZIndex = 4, 4
			card.Activated:Connect(function()
				Net.Gift:FireServer("season", tier, royally)
			end)
			table.insert(
				cells,
				{ button = card, note = note, tick = tick, lock = lock, tier = tier, premium = royally }
			)
		end
	end

	-- il premio grande, sempre in vista
	local big = block(panel, "Grand", at(0.864, 0.325), at(0.117, 0.5), Ui.ORANGE)
	creature(big, 0.04, 0.05, 0.92, 0.48)
	Ui.title(big, 0.05, 0.56, 0.9, 0.18).Text = month.pal
	Ui.title(big, 0.08, 0.77, 0.84, 0.14).Text = `LEVEL {TIERS}`

	-- le missioni di oggi: danno punti
	local worth = 0
	for _, source in Config.season.points do
		worth = if source.id == "missions" then source.points else worth
	end
	local quests: { { words: TextLabel, fill: (number, string?) -> () } } = {}
	for index, color in { Ui.BLUE, Ui.PURPLE, Ui.PINK } do
		local box = block(panel, `Quest{index}`, at(0.197 + (index - 1) * 0.263, 0.848), at(0.255, 0.125), color)
		local words = Ui.text(box, 0.04, 0.03, 0.75, 0.6)
		words.TextXAlignment = Enum.TextXAlignment.Left
		local points = Ui.title(box, 0.78, 0.18, 0.2, 0.64)
		points.Text, points.TextColor3 = `+{worth}`, Ui.GOLD
		quests[index] = { words = words, fill = Ui.bar(box, 0.04, 0.66, 0.72, 0.28, Ui.LIME) }
	end

	-- il controller cambia pagina anche da qui: si vede con quali tasti
	Ui.keycap(hero, 0, 0.01, 0.07, Enum.KeyCode.ButtonL1)
	Ui.keycap(big, 1, 0.02, 0.12, Enum.KeyCode.ButtonR1)

	local current, aimed, settled = save, 0, false
	local function aim()
		if settled and panel.Parent then -- il livello su cui si è, secondo in vista
			shelf.CanvasPosition =
				Vector2.new(math.clamp(aimed - 2, 0, TIERS - SHOWN) * shelf.AbsoluteWindowSize.X / SHOWN, 0)
		end
	end
	task.delay(0.3, function() -- prima la finestra sta ancora crescendo: le misure non sono quelle
		settled = true
		aim()
	end)

	local function draw(new: Rules.Save)
		current = new
		local points, tier = Rules.seasonPoints(current), Rules.seasonTier(current)
		local coming = Config.season.tiers[tier + 1]
		local before = if tier > 0 then Config.season.tiers[tier].need else 0
		bar(
			if coming then (points - before) / (coming.need - before) else 1,
			if coming then `{points}/{coming.need}` else "ALL DONE!"
		)
		level.Text = tostring(tier)
		local _, _, seconds = Rules.month(os.time())
		ends.Text = `Ends in {seconds // DAY}d {seconds % DAY // 3600}h`
		reached.Size = at(math.max(tier - 1, 0) / TIERS, 0.05)
		for index, mark in marks do
			mark.BackgroundColor3 = if index <= tier then Ui.ORANGE else Ui.SLATE
		end
		local free, paid = current.season.free, current.season.paid
		local ready = tier - free + (if current.season.premium then tier - paid else 0)
		for _, cell in cells do
			local taken = cell.tier <= (if cell.premium then paid else free)
			local locked = cell.premium and not current.season.premium
			local open = not taken and not locked and cell.tier <= tier
			local color = if cell.premium then Ui.ORANGE else Ui.PURPLE
			cell.button.BackgroundColor3 = if open then Ui.GREEN elseif taken then color:Lerp(Ui.NIGHT, 0.6) else color
			cell.tick.Visible, cell.lock.Visible = taken, locked
			cell.note.Text = if open then "CLAIM" elseif taken then "" else `LEVEL {cell.tier}`
			cell.button.SelectionOrder = if open then -1 else 0
		end
		count(if ready > 0 then tostring(ready) else "")
		all.Visible = ready >= 2
		how.Size = at(if all.Visible then 0.295 else 0.468, 0.128) -- senza CLAIM ALL c'è posto per scritte più grandi
		buy.Visible = not current.season.premium
		yours.Visible = current.season.premium
		for index, mission in Rules.missions(current.daily.day) do
			local quest = quests[index]
			if quest then
				local done = math.min(current.daily.counts[mission.id] or 0, mission.goal)
				quest.words.Text = mission.text
				quest.fill(done / mission.goal, `{done}/{mission.goal}`)
			end
		end
		-- si scorre solo quando cambia il livello da guardare: il dito non viene strappato ogni secondo
		local target = math.min(if tier > free then free + 1 else tier + 1, TIERS)
		if target ~= aimed then
			aimed = target
			aim()
		end
	end
	return panel, draw, star
end

return SeasonPanel
