--!strict
-- Il libro delle scoperte: una linguetta per epoca con i suoi 8 reperti, il dettaglio a destra e le probabilità.
-- Si costruisce quando si apre e disegna un'epoca sola alla volta: 64 modelli insieme bloccherebbero il telefono.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Ui = require(script.Parent.Ui)

local make, round, text, title = Ui.make, Ui.round, Ui.text, Ui.title
local format = EconomyMath.formatNumber
local TOTAL = #Config.objects * #Config.eras
local COLUMNS = 4

local Book = {}

-- I reperti arrivati da quando il libro è stato aperto l'ultima volta: bollino sul tasto e NEW sulla casella.
Book.unseen = {} :: { [string]: boolean }

function Book.countUnseen(): number
	local count = 0
	for _ in Book.unseen do
		count += 1
	end
	return count
end

local function odds(outcomes: { EconomyMath.WeightedOutcome }): string
	local percents = EconomyMath.oddsPercent(outcomes)
	local list = {}
	for _, outcome in outcomes do
		local percent = percents[outcome.id]
		table.insert(list, string.format(if percent < 1 then "%s %.3f%%" else "%s %.1f%%", outcome.id, percent))
	end
	return table.concat(list, ", ")
end

local function drawOdds(page: Frame)
	local list: ScrollingFrame = make("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 8,
	}, page)
	make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	local count = 0
	local function line(words: string, color: Color3?, height: number?)
		count += 1
		local label = text(list, 0, 0, 0.97, height or 0.12)
		label.LayoutOrder = count
		label.Text = words
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextColor3 = color or Ui.WHITE
	end
	line("The rarer a find is, the more LUCK helps. LUCK multiplies these together:")
	line(`PERFECT x2, then x3, x4... up to x{1 + Config.maxStreak} when you hit it in a row`)
	line(
		`🍀 lucky age of the day x{Config.hotEraLuck}, golden throw x{Config.goldenLuck}, TIME STORM x{Config.events[1].luck}`
	)
	line(`Each time orb you catch on a trip adds +{Config.orb.luck * 100}% luck to that throw`)
	line(`"1 in N" on a find is how rare it is at LUCK x1`)
	local best = (1 + Config.maxStreak)
		* Config.hotEraLuck
		* Config.goldenLuck
		* Config.events[1].luck
		* Rules.orbLuck(#Config.eras)
	for _, luck in { 1, 2, 6, 60, best } do
		line(`LUCK x{luck}`, Ui.GOLD, 0.15)
		line(odds(Rules.sizeOutcomes(luck)))
		line(odds(Rules.markOutcomes(luck)))
	end
end

function Book.open(save: Rules.Save, multiplier: number)
	local found = Rules.discoveries(save)
	local reach = Rules.reach(save.reach)
	local panel = Ui.panel("BookPanel", "TIME BOOK", Ui.BLUE, "icon_book", "📖")
	local setTotal = Ui.bar(panel, 0.655, 0.03, 0.26, 0.085, Ui.GREEN)
	setTotal(found / TOTAL, `{found}/{TOTAL}`)

	local page: Frame = make("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.018, 0.345),
		Size = UDim2.fromScale(0.964, 0.625),
	}, panel)
	local tabs: { TextButton } = {}
	local turn: (() -> ())?

	local function show(tab: number)
		page:ClearAllChildren()
		turn = nil
		for index, button in tabs do
			local on = index == tab
			local stroke = button:FindFirstChildOfClass("UIStroke") :: UIStroke
			stroke.Color = if on then Ui.WHITE else Ui.DARK
			button.ZIndex = if on then 2 else 1
		end
		local info = Config.eras[tab]
		if not info then
			drawOdds(page)
			return
		end
		local plain = Color3.fromHex(info.color)
		local count = Rules.eraFinds(save, tab)
		local setBar = Ui.bar(page, 0, 0.885, 0.675, 0.115, plain)
		local nextSet = (count // Config.set.every + 1) * Config.set.every
		local bonus = `{info.name}: cash x{Rules.setBonus(count)}`
		setBar(
			count / #Config.objects,
			if nextSet <= #Config.objects
				then `{bonus}   ({nextSet - count} more: x{Rules.setBonus(nextSet)})`
				else `{bonus}   {count}/{#Config.objects}`
		)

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
				earns.Text = `+${format(income)}/s`
				earns.TextColor3 = Ui.LIME
				note.Text =
					`{find.copies} {if find.copies == 1 then "copy" else "copies"}: each one +{Config.copyBonus * 100}%`
			else
				name.Text = "???"
				rare.Text = `{object.name} + {if tab - 1 < reach then info.name else "???"}`
				rare.TextColor3 = Ui.GOLD
				earns.Text = `+{Config.discoveryBonus * 100}% cash forever`
				earns.TextColor3 = Ui.LIME
				note.Text = if tab - 1 >= reach
					then "Get more REACH to go there"
					elseif not save.objects[object.id] then `Get the {object.name} first`
					else `Throw the {object.name} there!`
			end
		end

		local first = 1
		for index, object in Config.objects do
			local key = Rules.key(object.id, info.id)
			local find = save.finds[key]
			local cell = Ui.button(
				page,
				key,
				UDim2.fromScale((index - 1) % COLUMNS * 0.1705, (index - 1) // COLUMNS * 0.44),
				UDim2.fromScale(0.1635, 0.415),
				plain:Lerp(Ui.DARK, 0.62)
			)
			marks[index] = cell:FindFirstChildOfClass("UIStroke") :: UIStroke
			if find then
				Ui.find(cell, key, find.size, find.mark, 0.66, 0.32)
				if Book.unseen[key] then
					first = index
					local new = title(cell, -0.02, -0.02, 0.42, 0.26)
					new.Text, new.TextColor3, new.Rotation, new.ZIndex = "NEW", Ui.GOLD, -12, 5
				end
			else
				Ui.icon(cell, key, nil, 0.72, true)
				title(cell, 0.1, 0.14, 0.8, 0.42).Text = "???"
				text(cell, 0.05, 0.72, 0.9, 0.24).Text = object.name
			end
			cell.Activated:Connect(function()
				pick(index)
			end)
		end
		pick(first)
	end

	local start = math.min(math.ceil(reach - 1e-9), #Config.eras)
	for tab = 1, #Config.eras + 1 do
		local info = Config.eras[tab]
		local known = info ~= nil and tab - 1 < reach
		local button = Ui.button(
			panel,
			`Tab{tab}`,
			UDim2.fromScale(0.018 + (tab - 1) * 0.1075, 0.17),
			UDim2.fromScale(0.104, 0.155),
			if not info then Ui.PURPLE elseif known then Color3.fromHex(info.color) else Ui.GREY
		)
		tabs[tab] = button
		if info then
			text(button, 0.04, 0.1, 0.92, 0.46).Text = if known
				then string.gsub(string.gsub(info.name, " Days", ""), " Age", "")
				else "???"
			text(button, 0.04, 0.54, 0.92, 0.34).Text = `{Rules.eraFinds(save, tab)}/{#Config.objects}`
			for _, object in Config.objects do
				if Book.unseen[Rules.key(object.id, info.id)] then
					start = tab
					Ui.badge(button)("!")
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
	show(start)
	table.clear(Book.unseen)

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
