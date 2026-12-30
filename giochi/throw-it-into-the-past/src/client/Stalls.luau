--!strict
-- Le due bancarelle davanti al recinto: clessidre e scie. Ci si passa accanto e il negozio si apre da solo; allontanandosi si
-- chiude. A sinistra la vetrina con la merce scelta che si muove, quanto potenzia e quanto costa; a destra tutti i tipi.
-- Qui si mostra soltanto: a togliere i soldi e a consegnare è il server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Flair = require(script.Parent.Flair)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Hourglass = require(script.Parent.Hourglass)
local Hud = require(script.Parent.Hud)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local Workshop = require(script.Parent.Workshop)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

local make, text, title = Ui.make, Ui.text, Ui.title
local format = EconomyMath.formatNumber
local player = Players.LocalPlayer
local IN, OUT = 7.5, 12 -- a quanti stud dal tappeto si apre e si chiude
local SEEN = 150 -- più lontano la merce in mostra sta ferma
local COLUMNS, ROWS = 4, 3
local GLASSES, TRAILS = Config.hourglasses, Config.styles.trail

type Kind = "hourglass" | "trail"
type Ware = { name: string, price: number, power: number }

local Stalls = {
	free = function(): boolean -- dice `init` quando si può aprire una finestra
		return true
	end,
}

local function ware(kind: Kind, index: number): Ware
	if kind == "hourglass" then
		local glass = GLASSES[index]
		return { name = glass.name, price = glass.price, power = glass.sand }
	end
	local trail = TRAILS[index]
	return { name = trail.name, price = trail.price or 0, power = trail.sand or 1 }
end
local function count(kind: Kind): number
	return if kind == "hourglass" then #GLASSES else #TRAILS
end
-- La migliore che si ha: è quella che conta.
local function best(save: Rules.Save, kind: Kind): number
	return if kind == "hourglass" then save.hourglass else Rules.bestTrail(save)
end
-- Quanto moltiplica: sotto dieci con la virgola, se no x1.5 si leggerebbe x1.
local function times(power: number): string
	return if power < 10 then `x{power}` else `x{format(power)}`
end

local function owned(save: Rules.Save, kind: Kind, index: number): boolean
	return if kind == "hourglass" then index <= save.hourglass else Rules.styleOpen(save, TRAILS[index])
end

local function rainbow(colors: { string }): ColorSequence
	local keys = {}
	for index, hex in colors do
		keys[index] = ColorSequenceKeypoint.new((index - 1) / (#colors - 1), Color3.fromHex(hex))
	end
	return ColorSequence.new(keys)
end

-- Tre nastri che si rincorrono, come la scia dietro chi corre. La funzione li fa sventolare.
local function ribbons(parent: GuiObject, height: number, colors: { string }): (number) -> ()
	local bands: { { frame: Frame, gradient: UIGradient, y: number } } = {}
	for band = 1, 3 do
		local y = height * (0.24 + band * 0.15)
		local frame: Frame = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, y),
			Size = UDim2.fromScale(0.86 - band * 0.08, height * 0.2),
			Rotation = -12,
			BackgroundColor3 = Ui.WHITE,
			ZIndex = 6 - band,
		}, parent)
		Ui.round(frame, 0.5, 2)
		local gradient: UIGradient = make("UIGradient", {
			Color = rainbow(colors),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.65, 0.1),
				NumberSequenceKeypoint.new(1, 0.85),
			}),
		}, frame)
		bands[band] = { frame = frame, gradient = gradient, y = y }
	end
	return function(time)
		for index, band in bands do
			local wave = math.sin(time * 5 - index * 0.9)
			band.frame.Position = UDim2.fromScale(0.5 + 0.02 * wave, band.y + 0.035 * height * wave)
			band.frame.Rotation = -12 + 4 * math.sin(time * 5 - index * 0.9 - 0.8)
			band.gradient.Offset = Vector2.new(0.12 * math.sin(time * 3 - index), 0)
		end
	end
end

-- La figura di una merce nella parte alta di `parent`, e la funzione che la anima.
local function picture(parent: GuiObject, kind: Kind, index: number, height: number): (number) -> ()
	if kind == "trail" then
		return ribbons(parent, height, TRAILS[index].colors)
	end
	local view, turn = Ui.icon(parent, "hourglass", nil, height)
	Hourglass.paint(view:FindFirstChildOfClass("Model") :: Model, index)
	view.ZIndex = 4
	return function(time)
		turn()
		local flip = math.clamp(time % 3 / 0.7, 0, 1) -- ogni tanto si capovolge, come nell'allenamento
		view.Rotation = 180 * flip * flip * (3 - 2 * flip)
	end
end

local closePanel: (() -> ())?
local redraw: ((Rules.Save) -> ())?

function Stalls.update(save: Rules.Save)
	if redraw then
		redraw(save)
	end
end

function Stalls.open(kind: Kind, first: Rules.Save)
	local save = first
	local glass = kind == "hourglass"
	local panel, close = Ui.panel(
		"StallPanel",
		if glass then "HOURGLASSES" else "TRAILS",
		if glass then Ui.TEAL else Ui.PINK,
		if glass then "icon_train" else "icon_trail",
		if glass then "⏳" else "☄️"
	)
	closePanel = close

	-- La vetrina
	local stage: Frame = make("Frame", {
		Name = "Stage",
		Position = UDim2.fromScale(0.018, 0.18),
		Size = UDim2.fromScale(0.375, 0.79),
		BackgroundColor3 = Ui.SLATE,
	}, panel)
	Ui.round(stage, 0.06, 3)
	Ui.rim(stage)
	Ui.gloss(stage, 0.06)
	Ui.ramp(stage)
	local show: Frame = make("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.05, 0.03),
		Size = UDim2.fromScale(0.9, 0.39),
		ZIndex = 3,
	}, stage)
	local name = title(stage, 0.04, 0.42, 0.92, 0.115)
	local change = title(stage, 0.04, 0.535, 0.92, 0.095)
	change.Name, change.TextColor3 = "Change", Ui.LIME
	local each = text(stage, 0.04, 0.633, 0.92, 0.065)
	local buy = Ui.button(stage, "Buy", UDim2.fromScale(0.06, 0.785), UDim2.fromScale(0.88, 0.175), Ui.GREEN)
	buy.SelectionOrder = -1 -- il controller parte da qui
	local fill: Frame = make("Frame", { -- quanto manca al prezzo
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Ui.GOLD,
		BackgroundTransparency = 0.55,
		ZIndex = 1,
	}, buy)
	Ui.round(fill, 0.17)
	local price = title(buy, 0.05, 0.14, 0.9, 0.7)
	price.ZIndex = 3
	local sweep = Ui.sweep(buy, 0.17)

	-- Tutti i tipi, in ordine di potenza
	local grid: Frame = make("Frame", {
		Name = "Wares",
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.405, 0.18),
		Size = UDim2.fromScale(0.58, 0.79),
	}, panel)
	local cells: { { button: TextButton, price: TextLabel, rim: UIStroke } } = {}
	local chosen = math.min(best(save, kind) + 1, count(kind))
	local moveStage: ((number) -> ())?
	local shown = 0

	local function draw()
		local cash = Hud.cash()
		for index, cell in cells do
			local has, info = owned(save, kind, index), ware(kind, index)
			cell.button.BackgroundColor3 = if has then Ui.GREEN elseif cash >= info.price then Ui.BLUE else Ui.SLATE
			Ui.symbol(cell.price, if has then "✔" else `${format(info.price)}`)
			cell.price.TextColor3 = if has then Ui.WHITE else Ui.GOLD
			cell.rim.Color = if index == chosen then Ui.GOLD else Ui.DARK
		end
		if shown ~= chosen then
			shown = chosen
			show:ClearAllChildren()
			moveStage = picture(show, kind, chosen, 1)
			Ui.pop(show, 0.5, 0.4)
		end
		local info, now = ware(kind, chosen), ware(kind, best(save, kind))
		local has = owned(save, kind, chosen)
		name.Text = info.name
		change.Text = if has or info.power <= now.power
			then `{times(info.power)} FORCE`
			else `{times(now.power)} ▶ {times(info.power)} FORCE`
		each.Text = `+{format(Rules.sand(save) / now.power * info.power)} force every flip`
		local locked = glass and chosen > save.hourglass + 1
		local can = not has and not locked and cash >= info.price
		local worn = not glass and save.style.trail == TRAILS[chosen].id
		buy.BackgroundColor3 = if can then Ui.GREEN elseif has and not glass and not worn then Ui.PURPLE else Ui.GREY
		fill.Visible = not has and not locked and not can and cash > 0
		fill.Size = UDim2.fromScale(math.clamp(cash / math.max(info.price, 1), 0.04, 1), 1)
		price.Text = if glass and has
			then "✔ YOURS"
			elseif has then if worn then "✔ WEARING" else "WEAR IT"
			elseif locked then `GET {ware(kind, chosen - 1).name} FIRST`
			else `BUY ${format(info.price)}`
	end

	for index = 1, count(kind) do
		local info = ware(kind, index)
		local cell = Ui.button(
			grid,
			`Ware{index}`,
			UDim2.fromScale((index - 1) % COLUMNS / COLUMNS + 0.006, (index - 1) // COLUMNS / ROWS + 0.008),
			UDim2.fromScale(1 / COLUMNS - 0.014, 1 / ROWS - 0.02),
			Ui.SLATE,
			0.12
		)
		picture(cell, kind, index, 0.5)
		local view = cell:FindFirstChildOfClass("ViewportFrame")
		if view then -- un po' a destra: a sinistra c'è quanto moltiplica
			view.Position += UDim2.fromScale(0.2, 0)
		end
		title(cell, 0.03, 0.02, 0.4, 0.22).Text = `{times(info.power)}`
		text(cell, 0.04, 0.5, 0.92, 0.22).Text = info.name
		local cost = title(cell, 0.04, 0.71, 0.92, 0.24)
		cells[index] = { button = cell, price = cost, rim = cell:FindFirstChildOfClass("UIStroke") :: UIStroke }
		cell.Activated:Connect(function()
			chosen = index
			draw()
		end)
	end

	buy.Activated:Connect(function()
		local info = ware(kind, chosen)
		if owned(save, kind, chosen) then
			if not glass then
				Net.Style:FireServer("trail", TRAILS[chosen].id)
			end
		elseif Hud.cash() < info.price or glass and chosen > save.hourglass + 1 then
			Sound.play("nope")
			buy.Rotation = 4
			Ui.tween(buy, 0.5, Enum.EasingStyle.Elastic, { Rotation = 0 })
		elseif glass then
			Net.BuyHourglass:FireServer()
		else
			Net.BuyTrail:FireServer(TRAILS[chosen].id)
		end
	end)
	if glass then
		local go = Ui.button(panel, "GoTrain", UDim2.fromScale(0.66, 0.012), UDim2.fromScale(0.27, 0.13), Ui.GREEN)
		go.ZIndex = 3
		title(go, 0.08, 0.14, 0.84, 0.68).Text = "TRAIN!"
		go.Activated:Connect(function()
			close()
			Hud.train()
		end)
	end

	draw()
	redraw = function(new)
		local old = save
		save = new
		local bought: number?
		for index = 1, count(kind) do
			if owned(new, kind, index) and not owned(old, kind, index) then
				bought = index
			end
		end
		draw()
		if not bought then
			return
		end
		local color = Color3.fromHex(if glass then GLASSES[bought].trim else TRAILS[bought].colors[1])
		Ui.sparks(stage, color)
		Ui.sparks(cells[bought].button, color)
		Ui.pop(show, 1.7, 0.6)
		Ui.pop(cells[bought].button, 1.3, 0.5)
		Sound.play("found", if glass then 1 else 1.2)
		Sound.buzz("hit")
		Flair.stronger(color)
		local after = math.min(best(new, kind) + 1, count(kind))
		task.delay(1.1, function() -- il tempo di godersela, poi la prossima
			if panel.Parent and chosen == bought then
				chosen = after
				draw()
			end
		end)
	end

	local start, nextSlow, nextSweep = os.clock(), 0, 0
	local connection = RunService.RenderStepped:Connect(function()
		local time = os.clock() - start
		if moveStage and not Ui.calm() then
			moveStage(time)
		end
		if time > nextSlow then
			nextSlow = time + 0.25
			draw() -- i soldi salgono anche stando fermi
		end
		if time > nextSweep then
			nextSweep = time + 3
			sweep()
		end
	end)
	panel.Destroying:Once(function()
		connection:Disconnect()
		redraw, closePanel = nil, nil
	end)
end

-- Sopra la propria bancarella gira la prossima merce da comprare, con nome e prezzo.
type Stand = {
	kind: Kind,
	at: CFrame,
	inside: boolean,
	sign: BillboardGui,
	name: TextLabel,
	price: TextLabel,
	call: TextLabel,
	spot: Attachment,
	shown: number,
	model: Model?,
	runner: Part?,
	ribbon: Trail?,
}
local stands: { Stand } = {}
for kind, at in Hall.STALLS :: { [any]: CFrame } do
	local spot = Instance.new("Attachment")
	spot.Parent = workspace.Terrain
	local sign: BillboardGui = make("BillboardGui", {
		Name = `Stall_{kind}`,
		Size = UDim2.fromScale(13, 5.4),
		StudsOffsetWorldSpace = Vector3.new(0, 4.6, 0),
		MaxDistance = SEEN,
		LightInfluence = 0,
		Adornee = spot,
		Enabled = false,
	}, workspace.Terrain)
	local call = Hall.label(sign, "!", 0, 0.42)
	call.TextColor3 = Ui.RED
	table.insert(stands, {
		kind = kind,
		at = at,
		inside = false,
		sign = sign,
		name = Hall.label(sign, "", 0.42, 0.26),
		price = Hall.label(sign, "", 0.68, 0.32),
		call = call,
		spot = spot,
		shown = 0,
	})
end

local function clear(stand: Stand)
	if stand.model then
		stand.model:Destroy()
	end
	if stand.runner then
		stand.runner:Destroy()
	end
	stand.model, stand.runner, stand.ribbon = nil, nil, nil
end

-- La merce in mostra cambia solo quando se ne compra una.
local function dress(stand: Stand, index: number)
	stand.shown = index
	clear(stand)
	if stand.kind == "hourglass" then
		local model = build("hourglass", CFrame.identity, 1.3)
		Hourglass.paint(model, index)
		model.Name = "StallGlass"
		model.Parent = workspace
		stand.model = model
		return
	end
	local colors = TRAILS[index].colors
	local runner: Part = make("Part", {
		Name = "StallRunner",
		Shape = Enum.PartType.Ball,
		Size = Vector3.one * 1.1,
		Color = Color3.fromHex(colors[1]),
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)
	local top: Attachment = make("Attachment", { Position = Vector3.new(0, 0.7, 0) }, runner)
	local bottom: Attachment = make("Attachment", { Position = Vector3.new(0, -0.7, 0) }, runner)
	stand.ribbon = make("Trail", {
		Attachment0 = top,
		Attachment1 = bottom,
		Color = rainbow(colors),
		Transparency = NumberSequence.new(0.1, 1),
		WidthScale = NumberSequence.new(1, 0.35),
		LightEmission = 0.2,
		LightInfluence = 0,
		Lifetime = 0.9,
		MinLength = 0.2,
		Enabled = false, -- finché non è al suo posto lascerebbe una striscia attraverso la mappa
	}, runner)
	stand.runner = runner
end

local function near(stand: Stand, home: CFrame, root: BasePart): number
	local gap = (home * stand.at):PointToObjectSpace(root.Position) - Hall.STALL_PAD
	return Vector3.new(gap.X, gap.Y * 2, gap.Z).Magnitude
end

local nextLook = 0
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	local camera = workspace.CurrentCamera
	if now >= nextLook then
		nextLook = now + 0.12
		local home, save = Workshop.ground(), Workshop.save
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		for _, stand in stands do
			stand.sign.Enabled = home ~= nil and save ~= nil and not Workshop.busy
			if not home or not save then
				continue
			end
			local place = home * stand.at
			stand.spot.WorldPosition = (place * Hall.STALL_SHOW).Position
			local index = best(save, stand.kind) + 1
			local last = index > count(stand.kind)
			if stand.shown ~= math.min(index, count(stand.kind)) then
				dress(stand, math.min(index, count(stand.kind)))
			end
			local info = ware(stand.kind, math.min(index, count(stand.kind)))
			local can = not last and Hud.cash() >= info.price
			stand.name.Text = if last then "ALL YOURS!" else info.name
			stand.price.Text = if last then "" else `${format(info.price)}`
			stand.price.TextColor3 = if can then Ui.LIME else Ui.GOLD
			stand.call.Visible = can
			if root then
				local far = near(stand, home, root)
				if stand.inside and far > OUT then
					stand.inside = false
					local shut = closePanel
					if shut then
						shut()
					end
				elseif not stand.inside and far < IN and not Ui.isPanelOpen() and Stalls.free() then
					stand.inside = true
					Stalls.open(stand.kind, save)
				end
			end
		end
	end
	for _, stand in stands do
		local at = stand.spot.WorldPosition
		if not camera or not stand.sign.Enabled or (camera.CFrame.Position - at).Magnitude > SEEN then
			if stand.ribbon then
				stand.ribbon.Enabled = false
			end
			continue
		end
		local time = if Ui.calm() then 0 else now
		stand.call.Rotation = 8 * math.sin(time * 6)
		if stand.model then
			local flip = math.clamp(time % 4 / 0.8, 0, 1)
			stand.model:PivotTo(
				CFrame.new(at + Vector3.new(0, 0.35 * math.sin(time * 1.8), 0))
					* CFrame.Angles(0, time * 0.9, math.pi * flip * flip * (3 - 2 * flip))
			)
		elseif stand.runner and stand.ribbon then
			local turn = time * 3.4 -- un otto sdraiato sopra il tetto
			stand.runner.CFrame =
				CFrame.new(at + Vector3.new(4.4 * math.sin(turn), 0.9 * math.sin(turn * 2), 1.8 * math.sin(turn * 2)))
			if not stand.ribbon.Enabled and not Ui.calm() then
				stand.ribbon:Clear()
				stand.ribbon.Enabled = true
			end
		end
	end
end)

return Stalls
