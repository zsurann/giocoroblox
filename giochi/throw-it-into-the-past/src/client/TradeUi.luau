--!strict
-- Le finestre degli scambi. Mostra ciò che dice il server e manda solo le scelte.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Hud = require(script.Parent.Hud)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Ui = require(script.Parent.Ui)

local player = Players.LocalPlayer

local function scroller(parent: Instance, y: number, h: number, direction: Enum.FillDirection): ScrollingFrame
	local horizontal = direction == Enum.FillDirection.Horizontal
	local list: ScrollingFrame = Ui.make("ScrollingFrame", {
		Position = UDim2.fromScale(0.02, y),
		Size = UDim2.fromScale(0.96, h),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = if horizontal then Enum.AutomaticSize.X else Enum.AutomaticSize.Y,
		ScrollBarThickness = 8,
	}, parent)
	local edge = UDim.new(0, 5) -- spazio per i bordi, che la lista altrimenti taglia
	Ui.make("UIPadding", { PaddingLeft = edge, PaddingTop = edge }, list)
	Ui.make("UIListLayout", {
		FillDirection = direction,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)
	return list
end

-- Quanto rende un reperto è scritto su ogni casella, così si capisce se lo scambio conviene.
local function fill(cell: Instance, item: Net.TradeItem)
	Ui.find(cell, item.key, item.size, 0.48)
	local objectIndex, era = Rules.parse(item.key)
	if objectIndex and era then
		local income = Rules.findIncome(objectIndex, era, { size = item.size, copies = item.copies })
		Ui.text(cell, 0.03, 0.78, 0.94, 0.2).Text =
			`{Config.sizes[item.size].id} x{item.copies}  ${EconomyMath.formatNumber(income)}/s`
	end
end

local function openPlayers()
	local panel = Ui.panel("PlayersPanel", "TRADE WITH...")
	if player:GetAttribute("CanTrade") ~= true then
		Ui.text(panel, 0.1, 0.4, 0.8, 0.14).Text = "Trading isn't available on this account"
		return
	end
	local list = scroller(panel, 0.15, 0.82, Enum.FillDirection.Vertical)
	local count = 0
	for _, other in Players:GetPlayers() do
		if other ~= player and other:GetAttribute("CanTrade") == true then
			count += 1
			local row: Frame = Ui.make("Frame", {
				Size = UDim2.fromScale(0.98, 0.22),
				BackgroundColor3 = Ui.PURPLE,
			}, list)
			Ui.round(row, 0.2)
			local name = Ui.text(row, 0.03, 0.2, 0.62, 0.6)
			name.Text = other.DisplayName
			name.TextXAlignment = Enum.TextXAlignment.Left
			local ask = Ui.button(row, "Ask", UDim2.fromScale(0.7, 0.1), UDim2.fromScale(0.28, 0.8), Ui.GREEN)
			Ui.text(ask, 0.08, 0.2, 0.84, 0.6).Text = "ASK"
			ask.Activated:Connect(function()
				Net.Trade:FireServer("ask", other.UserId)
				ask.Visible = false
			end)
		end
	end
	if count == 0 then
		Ui.text(panel, 0.1, 0.4, 0.8, 0.14).Text = "Nobody can trade right now. Invite a friend!"
	end
end
Hud.tradeButton.Activated:Connect(openPlayers)

-- Richiesta in arrivo: un riquadro piccolo che non blocca il gioco.
local request: Frame?
Net.TradeAsk.OnClientEvent:Connect(function(userId: number)
	local other = Players:GetPlayerByUserId(userId)
	if not other then
		return
	end
	if request then
		request:Destroy()
	end
	local box: Frame = Ui.make("Frame", {
		Name = "TradeRequest",
		Position = UDim2.fromScale(0.32, 0.29),
		Size = UDim2.fromScale(0.36, 0.26),
		BackgroundColor3 = Ui.DARK,
		ZIndex = 10,
	}, Ui.gui)
	request = box
	Ui.round(box, 0.1, 4)
	Ui.text(box, 0.05, 0.08, 0.9, 0.34).Text = `{other.DisplayName} wants to trade`
	for index, answer in { "ask", "decline" } do
		local x = 0.05 + (index - 1) * 0.47
		local color = if index == 1 then Ui.GREEN else Ui.RED
		local choice = Ui.button(box, answer, UDim2.fromScale(x, 0.5), UDim2.fromScale(0.43, 0.42), color)
		Ui.text(choice, 0.08, 0.15, 0.84, 0.7).Text = if index == 1 then "TRADE" else "NO"
		choice.Activated:Connect(function()
			Net.Trade:FireServer(answer, userId)
			box:Destroy()
		end)
	end
	task.delay(Config.trade.askSeconds, box.Destroy, box)
end)

-- La trattativa
local draw: ((Net.TradeView) -> ())?
local closeDeal: (() -> ())?

local function openDeal(first: Net.TradeView)
	local panel, close = Ui.panel("DealPanel", `TRADE WITH {first.partner}`, function()
		Net.Trade:FireServer("cancel")
	end)
	closeDeal = close

	local sides: { Frame } = {}
	for side = 1, 2 do
		sides[side] = Ui.make("Frame", {
			Name = `Side{side}`,
			Position = UDim2.fromScale(0.02 + (side - 1) * 0.49, 0.14),
			Size = UDim2.fromScale(0.47, 0.37),
			BackgroundColor3 = Ui.GREY,
		}, panel)
		Ui.round(sides[side], 0.06)
	end

	Ui.text(panel, 0.02, 0.52, 0.96, 0.06).Text = "Tap your finds to add or remove them"
	local strip = scroller(panel, 0.59, 0.25, Enum.FillDirection.Horizontal)
	local strokes: { [string]: UIStroke } = {}
	for index, item in first.sendable do
		local cell = Ui.button(strip, item.key, UDim2.new(), UDim2.fromScale(0.15, 0.9), Ui.PURPLE)
		cell.LayoutOrder = index
		fill(cell, item)
		strokes[item.key] = cell:FindFirstChildOfClass("UIStroke") :: UIStroke
		cell.Activated:Connect(function()
			Net.Trade:FireServer("offer", item.key)
		end)
	end
	if #first.sendable == 0 then
		Ui.text(panel, 0.1, 0.65, 0.8, 0.1).Text = `{first.partner} can't throw that far yet: nothing to give`
	end

	local status = Ui.text(panel, 0.02, 0.87, 0.66, 0.1)
	local ready = Ui.button(panel, "Ready", UDim2.fromScale(0.7, 0.855), UDim2.fromScale(0.28, 0.125), Ui.GREY)
	local readyText = Ui.text(ready, 0.06, 0.15, 0.88, 0.7)
	local view = first
	ready.Activated:Connect(function()
		Net.Trade:FireServer("ready", not view.meReady)
	end)

	local function drawSide(frame: Frame, title: string, items: { Net.TradeItem }, isReady: boolean)
		frame:ClearAllChildren()
		Ui.round(frame, 0.06)
		frame.BackgroundColor3 = if isReady then Ui.GREEN else Ui.GREY
		Ui.text(frame, 0.03, 0.02, 0.94, 0.17).Text = if isReady then `{title} - READY` else title
		for index, item in items do
			local cell: Frame = Ui.make("Frame", {
				Position = UDim2.fromScale(0.02 + (index - 1) * 0.245, 0.21),
				Size = UDim2.fromScale(0.225, 0.75),
				BackgroundColor3 = Ui.DARK,
			}, frame)
			Ui.round(cell, 0.1)
			fill(cell, item)
		end
	end

	draw = function(new: Net.TradeView)
		view = new
		drawSide(sides[1], "YOU GIVE", new.mine, new.meReady)
		drawSide(sides[2], "YOU GET", new.theirs, new.theyReady)
		for _, stroke in strokes do
			stroke.Color = Ui.DARK
		end
		for _, item in new.mine do
			strokes[item.key].Color = Ui.GOLD
		end
		local complete = #new.mine > 0 and #new.theirs > 0
		ready.BackgroundColor3 = if complete and not new.meReady then Ui.GREEN else Ui.GREY
		readyText.Text = if new.saving then "SAVING" elseif new.meReady then "WAIT!" else "READY"
	end

	while panel.Parent and panel:IsDescendantOf(game) do
		status.Text = if view.saving
			then "Saving the trade..."
			elseif
				view.endsAt
			then `Trading in {math.max(0, math.ceil(view.endsAt - workspace:GetServerTimeNow()))}... Tap WAIT! to stop`
			elseif #view.mine == 0 or #view.theirs == 0 then "Both of you must add at least one find"
			elseif view.meReady then `Waiting for {view.partner}`
			else "Check what you give and get, then tap READY"
		task.wait(0.2)
	end
end

Net.Trade.OnClientEvent:Connect(function(view: Net.TradeView?)
	if not view then
		if closeDeal then
			closeDeal()
		end
		draw, closeDeal = nil, nil
		return
	end
	if not draw then
		task.spawn(openDeal, view)
	end
	if draw then
		draw(view)
	end
end)

return {}
