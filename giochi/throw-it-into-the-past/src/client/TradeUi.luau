--!strict
-- Le finestre degli scambi. Mostra ciò che dice il server e manda solo le scelte.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cinematic = require(script.Parent.Cinematic)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Parent.Effects)
local Hud = require(script.Parent.Hud)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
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
		Selectable = false,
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
local function fill(cell: GuiObject, item: Net.TradeItem)
	Ui.find(cell, `beast:{item.key}`, item.size, item.mark, 0.44, 0.27)
	local objectIndex, era = Rules.parse(item.key)
	if objectIndex and era then
		local income = Rules.findIncome(objectIndex, era, { size = item.size, mark = item.mark, copies = item.copies })
		local rare = Rules.title(item.size, item.mark)
		Ui.text(cell, 0.02, 0.71, 0.96, 0.27).Text =
			`{if rare == "" then "NORMAL" else rare}\n${EconomyMath.formatNumber(income)}/s  x{item.copies}`
	end
end

-- I due lati di uno scambio: a sinistra ciò che do, a destra ciò che ricevo.
local function makeSides(panel: Frame, y: number, h: number): { Frame }
	local sides: { Frame } = {}
	for side = 1, 2 do
		sides[side] = Ui.make("Frame", {
			Name = `Side{side}`,
			Position = UDim2.fromScale(0.02 + (side - 1) * 0.49, y),
			Size = UDim2.fromScale(0.47, h),
			BackgroundColor3 = Ui.GREY,
		}, panel)
	end
	return sides
end

-- Affare fatto: le due carte si incrociano in volo, si scambiano di posto e quella ricevuta si fa avanti.
local function swap(mine: Net.TradeItem, theirs: Net.TradeItem)
	local scene: Frame = Ui.make("Frame", {
		Name = "Swap",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromScale(0.5, 0.36),
		ZIndex = 25,
	}, Ui.gui)
	Ui.make("UIAspectRatioConstraint", { AspectRatio = 2.4 }, scene)
	local cards: { Frame } = {}
	for index, item in { mine, theirs } do
		local card: Frame = Ui.make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.26, 0.7),
			BackgroundColor3 = if index == 1 then Ui.GREY else Ui.PURPLE,
		}, scene)
		Ui.round(card, 0.1, 3)
		fill(card, item)
		Ui.make("UIScale", {}, card)
		cards[index] = card
	end
	local title = Ui.title(scene, 0, -0.2, 1, 0.22)
	title.Text, title.TextColor3, title.Visible = "TRADE COMPLETE!", Ui.GOLD, false
	Sound.play("swing", 1.2)
	local met = false
	Effects.animate(2.1, function(progress, time)
		local cross = if Ui.calm() then 1 else Cinematic.smooth((time - 0.25) / 0.55)
		local front = Cinematic.smooth((time - 0.85) / 0.3)
		local leave = Cinematic.smooth((progress - 0.88) / 0.12)
		for index, card in cards do
			local side = if index == 1 then -1 else 1
			local x = side * math.cos(cross * math.pi) * 0.33 * (1 - (if index == 2 then front else 0))
			local y = side * math.sin(cross * math.pi) * 0.22
			card.Position = UDim2.fromScale(0.5 + x, 0.5 + y)
			card.Rotation = side * math.sin(cross * math.pi) * 16
			local scale = card:FindFirstChildOfClass("UIScale") :: UIScale
			local own = if index == 2 then 1 + 0.35 * front else 1 - front
			scale.Scale = math.max(math.min(time * 5, 1) * own * (1 - leave), 0.01)
		end
		if front > 0.5 and not met then
			met = true
			title.Visible = true
			Ui.letters(title, "slam")
			Ui.sparks(cards[2], Ui.GOLD)
			Sound.play("jackpot")
			Sound.buzz("hit")
		end
		title.TextTransparency = leave
	end)
	scene:Destroy()
end

local function drawSide(frame: Frame, title: string, items: { Net.TradeItem }, color: Color3)
	frame:ClearAllChildren()
	Ui.round(frame, 0.06)
	frame.BackgroundColor3 = color
	Ui.text(frame, 0.03, 0.02, 0.94, 0.17).Text = title
	for index, item in items do
		local cell: Frame = Ui.make("Frame", {
			Position = UDim2.fromScale(0.02 + (index - 1) * 0.245, 0.21),
			Size = UDim2.fromScale(0.225, 0.75),
			BackgroundColor3 = Ui.DARK,
		}, frame)
		Ui.round(cell, 0.1)
		fill(cell, item)
		if index == #items and index > ((frame:GetAttribute("Items") or 0) :: number) then -- appena messo sul tavolo
			Ui.pop(cell, 1.6, 0.35)
			Ui.wave(cell, Ui.WHITE)
		end
	end
	frame:SetAttribute("Items", #items)
end

local history: { Rules.PastTrade } = {}
Net.History.OnClientEvent:Connect(function(new: { Rules.PastTrade })
	history = new
end)

local names: { [number]: string } = {}
local function nameOf(userId: number): string
	local known = names[userId]
	if known then
		return known
	end
	local ok, name = pcall(Players.GetNameFromUserIdAsync, Players, userId)
	if ok then
		names[userId] = name
	end
	return if ok then name else "a player"
end

-- Uno scambio per pagina: si legge bene anche sul telefono e i modelli 3D restano pochi.
local function openHistory()
	local panel = Ui.panel("HistoryPanel", "YOUR TRADES", Ui.PURPLE, "icon_trade", "🤝")
	local trades = history
	if #trades == 0 then
		Ui.text(panel, 0.1, 0.4, 0.8, 0.14).Text = "No trades yet. Your finds will show up here!"
		return
	end
	local header = Ui.text(panel, 0.04, 0.165, 0.92, 0.09)
	local sides = makeSides(panel, 0.27, 0.55)
	local counter = Ui.text(panel, 0.35, 0.87, 0.3, 0.09)
	local page = 1
	local arrows: { TextButton } = {}

	local function items(finds: { [string]: Rules.Find }): { Net.TradeItem }
		local list: { Net.TradeItem } = {}
		for key, find in finds do
			table.insert(list, { key = key, size = find.size, mark = find.mark, copies = find.copies })
		end
		return list
	end
	local function show()
		local past, shown = trades[page], page
		local ago = Rules.ago(workspace:GetServerTimeNow() - past.at)
		header.Text = ago
		drawSide(sides[1], "YOU GAVE", items(past.gave), Ui.GREY)
		drawSide(sides[2], "YOU GOT", items(past.got), Ui.GREEN)
		counter.Text = `{page} / {#trades}`
		arrows[1].Visible, arrows[2].Visible = page > 1, page < #trades
		task.spawn(function()
			local name = nameOf(past.with)
			if page == shown then -- può aver già girato pagina
				header.Text = `With {name}, {ago}`
			end
		end)
	end
	for index, name in { "Newer", "Older" } do
		local x = if index == 1 then 0.02 else 0.7
		arrows[index] = Ui.button(panel, name, UDim2.fromScale(x, 0.825), UDim2.fromScale(0.28, 0.155), Ui.PURPLE)
		Ui.text(arrows[index], 0.06, 0.15, 0.88, 0.7).Text = if index == 1 then "< NEWER" else "OLDER >"
		arrows[index].Activated:Connect(function()
			page = math.clamp(page + (if index == 1 then -1 else 1), 1, #trades)
			show()
		end)
	end
	show()
	Ui.turnPage = function(step: number)
		page = math.clamp(page + step, 1, #trades)
		show()
	end
end

local guests = 0
local counter: TextLabel?
-- La chiama init: un secondo ascoltatore di State si prenderebbe il primo salvataggio, e il gioco non partirebbe.
local function setSave(save: Rules.Save)
	guests = 0
	for _ in save.guests do
		guests += 1
	end
	if counter then
		counter.Text = `{guests}/{Config.invite.most}`
	end
end

local function invite(panel: Frame)
	local ok, allowed = pcall(function()
		return game:GetService("SocialService"):CanSendGameInviteAsync(player)
	end)
	if not ok or not allowed or not panel.Parent then
		return
	end
	local button = Ui.button(panel, "Invite", UDim2.fromScale(0.03, 0.77), UDim2.fromScale(0.94, 0.2), Ui.GREEN)
	Ui.text(button, 0.03, 0.07, 0.76, 0.46).Text = "INVITE A FRIEND"
	Ui.text(button, 0.03, 0.55, 0.76, 0.35).Text = "You both get golden throws!"
	local count = Ui.text(button, 0.8, 0.2, 0.17, 0.6)
	counter = count
	count.Text = `{guests}/{Config.invite.most}`
	button.Destroying:Once(function()
		if counter == count then
			counter = nil
		end
	end)
	button.Activated:Connect(function()
		if not pcall(function()
			game:GetService("SocialService"):PromptGameInvite(player)
		end) then
			button.Visible = false
		end
	end)
end

local function openPlayers()
	local panel = Ui.panel("PlayersPanel", "TRADING", Ui.PURPLE, "icon_trade", "🤝")
	local past = Ui.button(panel, "History", UDim2.fromScale(0.72, -0.012), UDim2.fromScale(0.2, 0.165), Ui.BLUE)
	past.ZIndex = 3
	past.SelectionOrder = 1
	Ui.text(past, 0.06, 0.15, 0.88, 0.7).Text = "HISTORY"
	past.Activated:Connect(openHistory)
	task.spawn(invite, panel)
	if player:GetAttribute("CanTrade") ~= true then
		Ui.text(panel, 0.1, 0.4, 0.8, 0.14).Text = "Trading isn't available on this account"
		return
	end
	local list = scroller(panel, 0.17, 0.56, Enum.FillDirection.Vertical)
	local count = 0
	for _, other in Players:GetPlayers() do
		if other ~= player and other:GetAttribute("CanTrade") == true then
			count += 1
			local row: Frame = Ui.make("Frame", {
				Size = UDim2.fromScale(0.98, 0.36),
				BackgroundColor3 = Ui.SLATE,
			}, list)
			Ui.round(row, 0.2, 2.5)
			Ui.ramp(row)
			local face = Ui.make("ImageLabel", {
				BackgroundColor3 = Ui.BLUE,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.06, 0.5),
				Size = UDim2.fromScale(0.8, 0.8),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				Image = `rbxthumb://type=AvatarHeadShot&id={other.UserId}&w=150&h=150`,
			}, row)
			Ui.round(face, 0.5, 2)
			local name = Ui.text(row, 0.13, 0.2, 0.52, 0.6)
			name.AutoLocalize, name.Text = false, other.DisplayName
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

-- Richiesta in arrivo: un riquadro piccolo a destra, sopra ai tasti del lancio. Il centro resta libero, e il salto del telefono anche.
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
		Position = UDim2.fromScale(0.63, 0.455),
		Size = UDim2.fromScale(0.25, 0.28),
		BackgroundColor3 = Ui.NIGHT,
		ZIndex = 10,
	}, Ui.gui)
	request = box
	Ui.round(box, 0.1, 4)
	Ui.text(box, 0.05, 0.08, 0.9, 0.32).Text = `{other.DisplayName} wants to trade`
	for index, answer in { "ask", "decline" } do
		local x = 0.05 + (index - 1) * 0.47
		local color = if index == 1 then Ui.GREEN else Ui.RED
		local choice = Ui.button(box, answer, UDim2.fromScale(x, 0.44), UDim2.fromScale(0.43, 0.5), color)
		Ui.text(choice, 0.08, 0.15, 0.84, 0.7).Text = if index == 1 then "TRADE" else "NO"
		if index == 1 then
			Ui.urgent = choice
			Ui.keycap(choice, 0.04, 0.04, 0.5, Enum.KeyCode.DPadUp)
		end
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
	local panel, close = Ui.panel(
		"DealPanel",
		`TRADE WITH {string.upper(first.partner)}`,
		Ui.PURPLE,
		"icon_trade",
		"🤝",
		function()
			Net.Trade:FireServer("cancel")
		end
	)
	closeDeal = close

	local sides = makeSides(panel, 0.165, 0.36)

	Ui.text(panel, 0.02, 0.535, 0.96, 0.06).Text = "Pick your finds to add or remove them"
	local strip = scroller(panel, 0.6, 0.23, Enum.FillDirection.Horizontal)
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
	local ready = Ui.button(panel, "Ready", UDim2.fromScale(0.7, 0.825), UDim2.fromScale(0.28, 0.155), Ui.GREY)
	local readyText = Ui.text(ready, 0.06, 0.15, 0.88, 0.7)
	local view = first
	ready.Activated:Connect(function()
		Net.Trade:FireServer("ready", not view.meReady)
	end)

	draw = function(new: Net.TradeView)
		view = new
		local function drawReady(side: Frame, title: string, items: { Net.TradeItem }, isReady: boolean)
			drawSide(side, if isReady then `{title} - READY` else title, items, if isReady then Ui.GREEN else Ui.GREY)
		end
		drawReady(sides[1], "YOU GIVE", new.mine, new.meReady)
		drawReady(sides[2], "YOU GET", new.theirs, new.theyReady)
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
			then `Trading in {math.max(0, math.ceil(view.endsAt - workspace:GetServerTimeNow()))}... Press WAIT! to stop`
			elseif #view.mine == 0 or #view.theirs == 0 then "Both of you must add at least one find"
			elseif view.meReady then `Waiting for {view.partner}`
			else "Check what you give and get, then press READY"
		task.wait(0.2)
	end
end

local last: Net.TradeView?
Net.Notice.OnClientEvent:Connect(function(message: string)
	local done = last
	if message == Net.TRADED and done and done.mine[1] and done.theirs[1] then
		last = nil
		swap(done.mine[1], done.theirs[1])
	end
end)

Net.Trade.OnClientEvent:Connect(function(view: Net.TradeView?)
	last = view or last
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

return { setSave = setSave }
