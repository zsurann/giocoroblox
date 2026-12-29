--!strict
-- La finestra del recinto: tutte le proprie creature a pagine, chi sta dentro per primo. Se ne tocca una e si mette o si toglie;
-- in alto le mosse da un tocco solo: le migliori, un posto in più, vendere i doppioni. Decide sempre il server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local make, round, text, title = Ui.make, Ui.round, Ui.text, Ui.title
local format = EconomyMath.formatNumber
local COLUMNS, ROWS = 4, 2
local PAGE = COLUMNS * ROWS

local PenPanel = {}
local redraw: ((Rules.Save, number) -> ())?

-- Vero se EQUIP BEST farebbe guadagnare di più.
function PenPanel.better(save: Rules.Save): boolean
	local copy = table.clone(save)
	copy.pen = table.clone(save.pen)
	Rules.equipBest(copy)
	return Rules.income(copy, 0) > Rules.income(save, 0) * 1.0001
end

function PenPanel.update(save: Rules.Save, friends: number)
	if redraw then
		redraw(save, friends)
	end
end

function PenPanel.open(first: Rules.Save, firstFriends: number)
	local save, friends = first, firstFriends
	local panel = Ui.panel("PenPanel", "TIME PETS", Ui.GREEN, "icon_pets", "")

	local count = title(panel, 0.02, 0.175, 0.2, 0.075)
	count.TextXAlignment = Enum.TextXAlignment.Left
	local income = text(panel, 0.02, 0.25, 0.2, 0.06)
	income.TextXAlignment, income.TextColor3 = Enum.TextXAlignment.Left, Ui.LIME
	local function top(name: string, x: number, w: number, color: Color3): (TextButton, TextLabel, TextLabel)
		local button = Ui.button(panel, name, UDim2.fromScale(x, 0.175), UDim2.fromScale(w, 0.15), color)
		return button, title(button, 0.04, 0.08, 0.92, 0.48), text(button, 0.04, 0.56, 0.92, 0.34)
	end
	local bestButton, bestTitle, bestText = top("Best", 0.235, 0.24, Ui.GREEN)
	bestTitle.Text = "EQUIP BEST"
	local slotButton, slotTitle, slotText = top("Slot", 0.487, 0.24, Ui.BLUE)
	slotTitle.Text = "+1 SLOT"
	local sellButton, sellTitle, sellText = top("Sell", 0.739, 0.24, Ui.BLUE)
	sellTitle.Text = "SELL EXTRAS"
	local setBestBadge = Ui.badge(bestButton)

	local grid: Frame = make("Frame", {
		Name = "Grid",
		Position = UDim2.fromScale(0.018, 0.335),
		Size = UDim2.fromScale(0.655, 0.635),
		BackgroundTransparency = 1,
	}, panel)
	local detail: Frame = make("Frame", {
		Name = "Detail",
		Position = UDim2.fromScale(0.69, 0.335),
		Size = UDim2.fromScale(0.292, 0.635),
		BackgroundColor3 = Ui.SLATE,
	}, panel)
	round(detail, 0.06, 2.5)

	local keys: { string } = {}
	local page, chosen = 1, ""
	local turn: (() -> ())?
	local cells: { [string]: UIStroke } = {}
	local drawnGrid, drawnDetail = "", ""

	local function sort()
		keys = {}
		local worth: { [string]: number } = {}
		for key in save.finds do
			table.insert(keys, key)
			worth[key] = Rules.worth(save, key) + (if table.find(save.pen, key) then 1e300 else 0)
		end
		table.sort(keys, function(a, b)
			return if worth[a] == worth[b] then a < b else worth[a] > worth[b]
		end)
	end
	local function pages(): number
		return math.max(1, math.ceil(#keys / PAGE))
	end

	local function drawDetail()
		local find = save.finds[chosen]
		local inside = table.find(save.pen, chosen) ~= nil
		local extras, cash = 0, 0
		if find then
			extras, cash = Rules.extras(save, chosen)
		end
		local full = #save.pen >= Rules.slots(save)
		local far = Rules.exploring(save, chosen)
		local sign = `{chosen}{inside}{full}{far}{extras}{find and find.size}{find and find.mark}`
		if sign == drawnDetail then
			return
		end
		drawnDetail = sign
		turn = nil
		for _, child in detail:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		if not find then
			text(detail, 0.06, 0.3, 0.88, 0.3).Text = "Throw something: what comes back hatches into a pet!"
			return
		end
		local _, era = Rules.parse(chosen)
		local stand: Frame = make("Frame", {
			Position = UDim2.fromScale(0.04, 0.03),
			Size = UDim2.fromScale(0.92, 0.42),
			BackgroundColor3 = Ui.rare(find.size, find.mark, Color3.fromHex(Config.eras[era or 1].color)),
		}, detail)
		round(stand, 0.1)
		Ui.ramp(stand)
		Ui.art(stand, "rays", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
		local _, spin = Ui.icon(stand, `beast:{chosen}`, find.mark)
		turn = spin
		Ui.pop(stand, 0.85, 0.25)
		title(detail, 0.03, 0.46, 0.94, 0.12).Text = string.upper(Rules.creatureName(chosen))
		local words = Rules.title(find.size, find.mark)
		local rare = text(detail, 0.04, 0.58, 0.92, 0.075)
		rare.Text = if words == ""
			then "Normal"
			else `{words}  1 in {format(math.round(Rules.rarity(find.size, find.mark)))}`
		rare.TextColor3 = if words == "" then Ui.WHITE else Color3.fromHex(Rules.color(find.size, find.mark))
		local boost = math.round(Config.pen.boost[find.mark] * 100)
		local earns = text(detail, 0.04, 0.655, 0.92, 0.08)
		earns.Text = `+{format(Rules.worth(save, chosen) * Rules.multiplier(save, friends))}/s   +{boost}% pen cash`
		earns.TextColor3 = Ui.LIME
		local equip = Ui.button(
			detail,
			"Equip",
			UDim2.fromScale(0.04, 0.74),
			UDim2.fromScale(if extras > 0 then 0.5 else 0.92, 0.24),
			if inside then Ui.RED elseif full or far then Ui.GREY else Ui.GREEN
		)
		title(equip, 0.05, 0.2, 0.9, 0.6).Text = if inside
			then "TAKE OUT"
			elseif far then "EXPLORING"
			elseif full then "PEN FULL"
			else "EQUIP"
		equip.Activated:Connect(function()
			if far then
				Sound.play("nope")
				return
			end
			if not inside and full then
				Sound.play("nope")
				Ui.pop(slotButton, 1.15, 0.3)
				return
			end
			Sound.play("tick")
			Net.Pen:FireServer("equip", chosen)
		end)
		if extras > 0 then
			local sell = Ui.button(detail, "SellOne", UDim2.fromScale(0.57, 0.74), UDim2.fromScale(0.39, 0.24), Ui.BLUE)
			title(sell, 0.05, 0.1, 0.9, 0.44).Text = `SELL x{extras}`
			text(sell, 0.05, 0.56, 0.9, 0.32).Text = `+${format(cash)}`
			sell.Activated:Connect(function()
				Sound.play("tick")
				Net.Pen:FireServer("sell", chosen)
			end)
		end
	end

	local function pick(key: string)
		chosen = key
		for each, stroke in cells do
			stroke.Color = if each == key then Ui.WHITE else Ui.DARK
			Ui.thickness(stroke, if each == key then 3.5 else 2)
		end
		drawDetail()
	end

	local function drawGrid()
		page = math.clamp(page, 1, pages())
		local sign = `{page}/{#keys}`
		for index = (page - 1) * PAGE + 1, math.min(page * PAGE, #keys) do
			local key = keys[index]
			local find = save.finds[key]
			sign ..= `|{key},{find.size},{find.mark},{find.copies},{table.find(save.pen, key) ~= nil}`
		end
		if sign == drawnGrid then
			return
		end
		drawnGrid = sign
		grid:ClearAllChildren()
		table.clear(cells)
		for place = 1, PAGE do
			local key = keys[(page - 1) * PAGE + place]
			if not key then
				break
			end
			local find = save.finds[key]
			local inside = table.find(save.pen, key) ~= nil
			local cell = Ui.card(
				grid,
				key,
				UDim2.fromScale((place - 1) % COLUMNS * 0.25, (place - 1) // COLUMNS * 0.38),
				UDim2.fromScale(0.24, 0.365),
				Ui.SLATE
			)
			cells[key] = cell:FindFirstChildOfClass("UIStroke") :: UIStroke
			Ui.find(cell, `beast:{key}`, find.size, find.mark, 0.62, 0.2)
			local cash = text(cell, 0.04, 0.81, 0.92, 0.17)
			cash.Text = `+{format(Rules.worth(save, key) * Rules.multiplier(save, friends))}/s`
			cash.TextColor3 = Ui.LIME
			if find.copies > 1 then
				local tag = Ui.tag(cell, `x{find.copies}`, Ui.ORANGE, true)
				tag.Position, tag.Size = UDim2.fromScale(0.82, 0.13), UDim2.fromScale(0.34, 0.24)
			end
			if inside then -- nel recinto: il bollino verde si legge senza parole
				local tick: Frame = make("Frame", {
					Name = "Inside",
					Position = UDim2.fromScale(0.03, 0.03),
					Size = UDim2.fromScale(0.26, 0.26),
					SizeConstraint = Enum.SizeConstraint.RelativeYY,
					BackgroundColor3 = Ui.GREEN,
					ZIndex = 5,
				}, cell)
				round(tick, 0.5, 2.5)
				Ui.symbol(title(tick, 0.12, 0.12, 0.76, 0.76), "✔")
			end
			cell.Activated:Connect(function()
				pick(key)
			end)
		end
		local function arrow(name: string, x: number, sign_: string, step: number)
			local button = Ui.button(grid, name, UDim2.fromScale(x, 0.765), UDim2.fromScale(0.24, 0.235), Ui.BLUE)
			Ui.symbol(title(button, 0.1, 0.08, 0.8, 0.84), sign_)
			button.Activated:Connect(function()
				PenPanel.turn(step)
			end)
		end
		if pages() > 1 then
			arrow("Before", 0, "◀", -1)
			arrow("After", 0.75, "▶", 1)
			text(grid, 0.26, 0.82, 0.48, 0.12).Text = `Page {page} of {pages()}`
		end
	end

	function PenPanel.turn(step: number)
		page = (page - 1 + step) % pages() + 1
		drawGrid()
		pick(keys[(page - 1) * PAGE + 1] or "")
	end

	local function draw(newSave: Rules.Save, newFriends: number)
		save, friends = newSave, newFriends
		sort()
		local slots, price = Rules.slots(save), Rules.slotPrice(save)
		count.Text = `PEN {#save.pen}/{slots}`
		income.Text = `+${format(Rules.income(save, friends) * Rules.live.cash)}/s`
		local better = PenPanel.better(save)
		setBestBadge(if better then "!" else "")
		bestButton.BackgroundColor3 = if better then Ui.GREEN else Ui.GREY
		bestText.Text = if better then "More cash in one tap" else "Already the best"
		slotText.Text = if price then `${format(price)}` else "ALL OPEN"
		slotButton.BackgroundColor3 = if price and save.cash >= price then Ui.BLUE else Ui.GREY
		local extras, cash = Rules.extras(save)
		sellText.Text = if extras > 0 then `{extras} copies: +${format(cash)}` else "No copies to sell"
		sellButton.BackgroundColor3 = if extras > 0 then Ui.BLUE else Ui.GREY
		drawGrid()
		if not save.finds[chosen] then
			chosen = keys[1] or ""
		end
		pick(chosen)
	end
	local function send(button: TextButton, what: string, able: () -> boolean)
		button.Activated:Connect(function()
			if able() then
				Sound.play("tick")
				Ui.sparks(button, Ui.GOLD)
				Net.Pen:FireServer(what)
			else
				Sound.play("nope")
			end
		end)
	end
	send(bestButton, "best", function()
		return PenPanel.better(save)
	end)
	send(slotButton, "slot", function()
		local price = Rules.slotPrice(save)
		return price ~= nil and save.cash >= price
	end)
	send(sellButton, "sell", function()
		return (Rules.extras(save)) > 0
	end)
	draw(save, friends)
	redraw = draw
	Ui.turnPage = PenPanel.turn

	local spinning = RunService.RenderStepped:Connect(function()
		if turn and not Ui.calm() then
			turn()
		end
	end)
	panel.Destroying:Once(function()
		spinning:Disconnect()
		if redraw == draw then
			redraw = nil
		end
	end)
end

return PenPanel
