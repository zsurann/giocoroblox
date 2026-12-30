--!strict
-- La ruota della fortuna, in una finestra sua: un giro gratis ogni 24 ore, gli altri si comprano. Spicchio e premio li decide il
-- server (Net.Gift "spin"); qui si vedono le probabilità vere e lo spettacolo del giro, che si ferma dove ha detto lui.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Gifts = require(script.Parent.Gifts)
local Skin = require(script.Parent.Skin)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

-- La grafica (0: disegno di riserva fatto di Frame).
local DISC = 79327722964695 -- ruota_disco, 1024x1024: 8 spicchi, il primo centrato in alto, in senso orario
local CROWN = 134002999016173 -- ruota_corona, 1024x1024: cornice ferma, il disco riempie il buco (0.86)
local PARTS = 110284441301403 -- ruota_pezzi, 512x512: freccia, mozzo, lampadine, icona

local make, text, title = Ui.make, Ui.text, Ui.title
local at = UDim2.fromScale
local WEDGE = 360 / #Config.gifts.wheel
local LAMPS, LAMP_RING = 24, 0.455
local HOURGLASS = 13 -- in basso (ore 6) al posto della lampadina c'è la clessidra
local WIND, SPIN, TURNS = 0.35, 4.6, 5 -- carica all'indietro, secondi di giro, giri interi
local COLORS = { Ui.ORANGE, Ui.BLUE, Ui.PURPLE, Ui.TEAL }
local LAMP_ON, LAMP_OFF = Color3.fromHex("FFF3A0"), Color3.fromHex("7A5A20")

local player = Players.LocalPlayer
local product = Config.productById.spins_3
local pet: any -- il compagno che si vince solo qui
for _, each in Config.seasonPals do
	pet = if each.id == "peacock" then each else pet
end
local petOdds = 0
for _, slice in Config.gifts.wheel do
	petOdds += if slice.prize.pal then slice.weight else 0
end

local Wheel = {}
local redraw: ((Rules.Save) -> ())?
local land: ((number, Config.Prize) -> ())?
local price = product.price -- quello vero di Roblox, appena lo dice

local function now(): number
	return math.floor(workspace:GetServerTimeNow())
end

-- "5h 12m", e nell'ultima ora "12:34".
function Wheel.clock(seconds: number): string
	return if seconds >= 3600
		then `{seconds // 3600}h {seconds % 3600 // 60}m`
		else string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- Dove la legge limita gli oggetti a sorte il tasto d'acquisto non esiste. L'Owner prende tutto gratis.
local function allowed(): boolean
	return player:GetAttribute("Owner") == true or player:GetAttribute("CanBuyThrows") == true
end

-- Si può comprare davvero, adesso: serve alla comparsa da sola.
function Wheel.sells(): boolean
	return player:GetAttribute("Owner") == true or allowed() and product.asset ~= 0
end

local function part(parent: Instance, x: number, y: number, w: number, h: number): ImageLabel
	return make("ImageLabel", {
		BackgroundTransparency = 1,
		Size = at(1, 1),
		Image = `rbxassetid://{PARTS}`,
		ImageRectOffset = Vector2.new(x, y),
		ImageRectSize = Vector2.new(w, h),
	}, parent)
end

local function circle(
	parent: Instance,
	x: number,
	y: number,
	size: number,
	color: Color3,
	layer: number,
	stroke: number?
): Frame
	local frame: Frame = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = at(x, y),
		Size = at(size, size),
		BackgroundColor3 = color,
		ZIndex = layer,
	}, parent)
	Ui.round(frame, 0.5, stroke)
	return frame
end

local function image(parent: Instance, id: number, size: number, layer: number)
	make("ImageLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = at(0.5, 0.5),
		Size = at(size, size),
		Image = `rbxassetid://{id}`,
		ZIndex = layer,
	}, parent)
end

-- L'icona della ruota, piccola.
function Wheel.icon(parent: Instance)
	local holder: Frame = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = at(0.5, 0.5),
		Size = at(0.84, 0.84),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, parent)
	if PARTS > 0 then
		part(holder, 256, 256, 256, 256).ZIndex = 3
		return
	end
	circle(holder, 0.5, 0.5, 1, Ui.GOLD, 3, 2)
	circle(holder, 0.5, 0.5, 0.8, Ui.NIGHT, 3)
	for index = 1, 8 do
		local angle = math.rad((index - 1) * 45)
		local color = if index % 2 == 0 then Ui.PINK else COLORS[(index // 2) % #COLORS + 1]
		circle(holder, 0.5 + math.sin(angle) * 0.27, 0.5 - math.cos(angle) * 0.27, 0.23, color, 3)
	end
	circle(holder, 0.5, 0.5, 0.2, Ui.GOLD, 3, 1.5)
end

function Wheel.update(save: Rules.Save)
	if redraw then
		redraw(save)
	end
end

function Wheel.open(first: Rules.Save)
	local save, turning, skip = first, false, false
	local panel = Ui.panel("WheelPanel", "LUCKY WHEEL", Ui.PURPLE, "icon_star", "⭐", nil, 1.9)

	-- La ruota: un tocco la fa girare, o salta l'attesa.
	local plate: TextButton = make("TextButton", {
		Name = "Wheel",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = at(0.275, 0.575),
		Size = at(0.81, 0.81),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundTransparency = 1,
		Selectable = false,
	}, panel)
	local rays = Ui.art(plate, "rays", at(-0.12, -0.12), at(1.24, 1.24))
	if rays then
		rays.Visible = false
	end
	if CROWN == 0 then
		circle(plate, 0.5, 0.5, 1, Ui.GOLD, 1, 3)
		circle(plate, 0.5, 0.5, 0.88, Ui.DARK, 1)
	end
	local disc: Frame = circle(plate, 0.5, 0.5, 0.86, Ui.SLATE, 2)
	if DISC > 0 then
		disc.BackgroundTransparency = 1
		image(disc, DISC, 1, 2)
	else
		for index in Config.gifts.wheel do -- il confine fra due spicchi
			local angle = math.rad((index - 0.5) * WEDGE)
			make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = at(0.5 + math.sin(angle) * 0.25, 0.5 - math.cos(angle) * 0.25),
				Size = at(0.012, 0.5),
				Rotation = (index - 0.5) * WEDGE,
				BackgroundColor3 = Ui.DARK,
				BorderSizePixel = 0,
				ZIndex = 2,
			}, disc)
		end
	end

	local pads: { Frame } = {}
	local function fill()
		for _, pad in pads do
			pad:Destroy()
		end
		for index, slice in Config.gifts.wheel do
			local angle = math.rad((index - 1) * WEDGE)
			local color = if slice.prize.pal then Ui.GOLD else COLORS[(index - 1) % #COLORS + 1]
			local pad = circle(
				disc,
				0.5 + math.sin(angle) * 0.33,
				0.5 - math.cos(angle) * 0.33,
				0.25,
				color,
				3,
				if DISC > 0 then nil else 2
			)
			pad.Name = `Slice{index}`
			pad.Rotation = -disc.Rotation
			pad.BackgroundTransparency = if DISC > 0 then 1 else 0
			local prize = if slice.prize.pal and save.souvenirs.pal_peacock
				then Config.gifts.wheelAgain
				else slice.prize
			local icon, emoji, words = Gifts.show(save, prize, pet.look)
			if prize.pal then -- il pavone vero, non l'icona dei pet
				local beast = make(
					"Frame",
					{ Position = at(0.18, -0.16), Size = at(0.64, 0.56), BackgroundTransparency = 1 },
					pad
				)
				Ui.icon(beast, `pet_{pet.look}`)
			else
				Ui.sticker(pad, icon, emoji, 0.5, 0.14, 0.52)
			end
			local label = text(pad, -0.02, 0.36, 1.04, 0.27)
			label.Text, label.ZIndex = Ui.lines((string.gsub(words, " GOLDEN", ""))), 4
			local odds = title(pad, 0.02, 0.6, 0.96, 0.4)
			odds.Name, odds.Text, odds.ZIndex = "Odds", `{slice.weight}%`, 4
			odds.TextColor3 = if slice.prize.pal then Ui.WHITE else Ui.GOLD
			pads[index] = pad
		end
	end
	fill()

	if CROWN > 0 then
		image(plate, CROWN, 1, 4)
	end
	local lamps: { GuiObject } = {}
	for index = 1, LAMPS do
		if index == HOURGLASS then
			continue
		end
		local angle = math.rad((index - 1) * 360 / LAMPS)
		local x, y = 0.5 + math.sin(angle) * LAMP_RING, 0.5 - math.cos(angle) * LAMP_RING
		if PARTS > 0 then
			local lamp = part(plate, 64, 208, 64, 64)
			lamp.AnchorPoint, lamp.Position, lamp.Size, lamp.ZIndex =
				Vector2.new(0.5, 0.5), at(x, y), at(0.065, 0.065), 5
			lamps[index] = lamp
		else
			lamps[index] = circle(plate, x, y, 0.045, LAMP_OFF, 5, 1)
		end
	end
	local function light(index: number, on: boolean)
		local lamp = lamps[index]
		if not lamp then
			return
		elseif lamp:IsA("ImageLabel") then
			lamp.ImageRectOffset = Vector2.new(if on then 0 else 64, 208)
		else
			lamp.BackgroundColor3 = if on then LAMP_ON else LAMP_OFF
		end
	end

	local hub: GuiObject
	if PARTS > 0 then
		hub = part(plate, 160, 0, 192, 192)
		hub.AnchorPoint, hub.Position, hub.Size = Vector2.new(0.5, 0.5), at(0.5, 0.5), at(0.21, 0.21)
	else
		hub = circle(plate, 0.5, 0.5, 0.14, Ui.GOLD, 6, 3)
	end
	hub.ZIndex = 6
	-- La freccia gira sul suo perno: il centro del contenitore.
	local pointer: Frame = make("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = at(0.5, 0.045),
		Size = at(0.16, 0.16),
		ZIndex = 7,
	}, plate)
	if PARTS > 0 then
		local arrow = part(pointer, 0, 0, 160, 200)
		arrow.Position, arrow.Size, arrow.ZIndex = at(0, 0.5 - 60 / 160), at(1, 200 / 160), 7
	else
		local arrow = title(pointer, 0, 0.1, 1, 1)
		arrow.ZIndex, arrow.TextColor3 = 7, Ui.RED
		Ui.symbol(arrow, "▼")
	end

	-- A destra il premio raro in mostra, che gira piano.
	local stand: Frame = make(
		"Frame",
		{ Name = "Stand", Position = at(0.56, 0.17), Size = at(0.4, 0.34), BackgroundTransparency = 1 },
		panel
	)
	local pedestal = Skin.put(stand, "pedana", 1)
	pedestal.Position, pedestal.Size = at(0, 0.3), at(1, 0.7)
	local show: Frame =
		make("Frame", { Position = at(0.15, -0.04), Size = at(0.7, 0.94), BackgroundTransparency = 1 }, stand)
	local _, spinModel = Ui.icon(show, `pet_{pet.look}`)
	local rare = title(panel, 0.54, 0.505, 0.44, 0.075)
	rare.Name, rare.TextColor3 = "Rare", Ui.GOLD
	rare.Text = `{Ui.translate(pet.name)}  {petOdds}%`
	local prize = title(panel, 0.54, 0.575, 0.44, 0.065)
	prize.Name = "Prize"

	local spin = Ui.button(panel, "Spin", at(0.56, 0.64), at(0.4, 0.17), Ui.GREEN)
	spin.SelectionOrder = -1
	local words = title(spin, 0.04, 0.18, 0.92, 0.62)
	local buy = Ui.button(panel, "Buy_spins_3", at(0.56, 0.825), at(0.4, 0.12), Ui.GREEN)
	local pack = title(buy, 0.04, 0.16, 0.56, 0.66)
	pack.Text = `+{product.spins} SPINS`
	local cost = title(buy, 0.63, 0.16, 0.34, 0.66)
	cost.Name = "Price"

	local won = false
	local function draw()
		local spins = Rules.spins(save, now())
		spin.BackgroundColor3 = if turning then Ui.BLUE elseif spins > 0 then Ui.GREEN else Ui.GREY
		words.Text = if turning
			then "SKIP"
			elseif spins > 1 then `SPIN! x{spins}`
			elseif spins == 1 then "SPIN!"
			else `FREE IN {Wheel.clock(Rules.spinWait(save, now()))}`
		buy.Visible = allowed()
		-- senza giri il tasto d'acquisto diventa quello grande (i tasti di Ui stanno ancorati al centro)
		local big = spins == 0 and not turning and buy.Visible
		spin.Position, spin.Size = at(0.76, if big then 0.7 else 0.725), at(0.4, if big then 0.12 else 0.17)
		buy.Position, buy.Size = at(0.76, if big then 0.865 else 0.885), at(0.4, if big then 0.17 else 0.12)
		if player:GetAttribute("Owner") then
			cost.Text = "FREE"
		elseif product.asset == 0 then
			cost.Text = `SOON  {utf8.char(0xE002)}{price}`
		else
			Ui.price(buy, price)
		end
		buy.BackgroundColor3 = if product.asset == 0 and not player:GetAttribute("Owner") then Ui.GREY else Ui.GREEN
		if not turning and not won then
			prize.Text = if save.souvenirs.pal_peacock
				then `YOU HAVE IT: +{Config.gifts.wheelAgain.golden} GOLDEN`
				else ""
		end
	end

	buy.Activated:Connect(function()
		if product.asset == 0 and not player:GetAttribute("Owner") then
			Sound.play("nope")
		else
			Net.Buy:FireServer(product.id)
		end
	end)

	local function press()
		if turning then
			skip = true
		elseif Rules.spins(save, now()) > 0 then
			turning, skip, won = true, false, false
			prize.Text = ""
			draw()
			Net.Gift:FireServer("spin")
			task.delay(3, function() -- nessuna risposta: si può riprovare
				if turning and not land then
					turning = false
				end
			end)
		else
			Sound.play("nope")
		end
	end
	spin.Activated:Connect(press)
	plate.Activated:Connect(press)

	-- Il momento grande: buio, il pavone arriva gigante e il suo nome lettera per lettera.
	local function jackpot()
		local dark: TextButton = make("TextButton", {
			Name = "Jackpot",
			Text = "",
			AutoButtonColor = false,
			Size = at(1, 1),
			BackgroundColor3 = Ui.DARK,
			BackgroundTransparency = 1,
			ZIndex = 40,
		}, panel)
		Ui.round(dark, 0.06)
		local burst = Ui.art(dark, "rays", at(0.15, -0.1), at(0.7, 1.2))
		local giant: Frame = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = at(0.5, 0.45),
			Size = at(0.8, 0.8),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundTransparency = 1,
			ZIndex = 41,
		}, dark)
		local _, turn = Ui.icon(giant, `pet_{pet.look}`)
		local name = title(dark, 0.08, 0.8, 0.84, 0.17)
		name.Name, name.Text, name.TextColor3, name.ZIndex = "Name", pet.name, Ui.GOLD, 42
		Ui.tween(dark, 0.3, Enum.EasingStyle.Quad, { BackgroundTransparency = 0.08 })
		Sound.play("slam")
		Sound.buzz("boom")
		if not Ui.calm() then
			Ui.pop(giant, 0.05, 0.7)
			task.delay(0.45, function()
				if dark.Parent then
					Ui.letters(name, "slam")
					Ui.sparks(giant, Ui.GOLD)
					Sound.play("jackpot")
				end
			end)
		end
		local running: RBXScriptConnection
		running = RunService.RenderStepped:Connect(function(dt: number)
			if not dark.Parent then
				running:Disconnect()
			elseif not Ui.calm() then
				turn()
				if burst then
					burst.Rotation += dt * 30
				end
			end
		end)
		dark.Activated:Connect(function()
			dark:Destroy()
		end)
	end

	local partyUntil = 0
	local function stop(index: number, gift: Config.Prize)
		disc.Rotation = -(index - 1) * WEDGE
		for _, pad in pads do
			pad.Rotation = -disc.Rotation
		end
		turning, won = false, true
		local slice = Config.gifts.wheel[index]
		fill()
		local _, _, got = Gifts.show(save, gift, pet.look)
		prize.Text = if gift.pal then pet.name else (string.gsub(got, "\n", "  "))
		Ui.pop(prize, 0.3, 0.5)
		pads[index].BackgroundColor3, pads[index].BackgroundTransparency = Ui.GREEN, 0
		Ui.pop(pads[index], 1.4, 0.4)
		Ui.sparks(pads[index], Ui.GOLD)
		Sound.buzz("hit")
		draw()
		if slice.weight > 5 then
			Sound.play("found")
			return
		end
		-- raro: raggi, lampadine a festa e monete
		Sound.play("jackpot", 1.1)
		partyUntil = os.clock() + 2.5
		if not Ui.calm() then
			if rays then
				rays.Visible = true
			end
			for coin = 1, 14 do
				local drop = Ui.sticker(plate, "icon_cash", "💵", 0.5, 0.5, 0.1)
				drop.ZIndex = 8
				local angle = coin / 14 * math.pi * 2
				Ui.tween(drop, 0.7, Enum.EasingStyle.Quad, {
					Position = at(0.5 + math.cos(angle) * 0.6, 0.5 + math.sin(angle) * 0.6),
					Rotation = 180,
				})
				task.delay(0.7, drop.Destroy, drop)
			end
		end
		if gift.pal then
			jackpot()
		end
	end

	land = function(index: number, gift: Config.Prize)
		turning = true
		prize.Text = ""
		fill()
		draw()
		if Ui.calm() then
			stop(index, gift)
			return
		end
		local from = disc.Rotation % 360
		local goal = -(index - 1) * WEDGE + 360 * (TURNS + 1)
		local began, passed, ticked, tense = os.clock(), 0, 0, false
		local running: RBXScriptConnection
		running = RunService.RenderStepped:Connect(function()
			if not panel:IsDescendantOf(game) then
				running:Disconnect()
				return
			end
			local elapsed = if skip then WIND + SPIN else os.clock() - began
			local progress = math.clamp((elapsed - WIND) / SPIN, 0, 1)
			local back = from - 14 * math.sin(math.min(elapsed / WIND, 1) * math.pi / 2)
			disc.Rotation = back + (goal - back) * (1 - (1 - progress) ^ 4)
			for _, pad in pads do
				pad.Rotation = -disc.Rotation
			end
			local edge = (disc.Rotation + WEDGE / 2) // WEDGE
			if edge ~= passed and progress > 0 then
				passed = edge
				pointer.Rotation = -30
				if os.clock() - ticked > 0.05 then
					ticked = os.clock()
					Sound.play("tick", 1 + 0.4 * progress, 0.5)
				end
			end
			if not tense and progress > 0.65 and progress < 1 then
				tense = true
				Sound.play("riser", 1.1, 0.6)
			end
			if progress == 1 then
				running:Disconnect()
				stop(index, gift)
			end
		end)
	end

	-- La vita della finestra: lampadine a rincorsa (tutte insieme alla vincita), il premio che gira, la freccia che torna a molla.
	local speed = 0
	local live = RunService.RenderStepped:Connect(function(dt: number)
		if Ui.calm() then
			for index = 1, LAMPS do
				light(index, index % 2 == 0)
			end
			pointer.Rotation = 0
			return
		end
		local clock = os.clock()
		local party = clock < partyUntil
		local step = math.floor(clock * (if turning then 14 else 5))
		for index = 1, LAMPS do
			light(index, if party then math.floor(clock * 7) % 2 == 0 else (index - step) % 3 == 0)
		end
		if rays then
			rays.Visible = party
			rays.Rotation += dt * 40
		end
		local wait = math.min(dt, 1 / 30)
		speed += (-520 * pointer.Rotation - 16 * speed) * wait
		pointer.Rotation += speed * wait
		spinModel()
	end)

	redraw = function(new)
		save = new
		draw()
	end
	local mine = redraw
	draw()
	if not turning and not save.souvenirs.pal_peacock then
		Ui.sparks(stand, Ui.GOLD)
	end
	task.spawn(function() -- il conto alla rovescia
		while panel.Parent do
			task.wait(1)
			if panel.Parent then
				draw()
			end
		end
	end)
	panel.Destroying:Once(function()
		live:Disconnect()
		if redraw == mine then
			redraw, land = nil, nil
		end
	end)
	if product.asset ~= 0 then
		task.spawn(function()
			local ok, info = pcall(function(): any
				return (MarketplaceService :: any):GetProductInfoAsync(product.asset, Enum.InfoType.Product)
			end)
			if ok and info.PriceInRobux then
				price = info.PriceInRobux
				if panel.Parent then
					draw()
				end
			end
		end)
	end
end

Net.Gift.OnClientEvent:Connect(function(what: string, a: any, b: any)
	if what == "spin" and land then
		land(a, b)
	end
end)

return Wheel
