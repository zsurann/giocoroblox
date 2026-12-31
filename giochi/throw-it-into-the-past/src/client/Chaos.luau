--!strict
-- TIME CHAOS come lo vede chi gioca. Il server scrive in workspace quando comincia e quanto dura; la fase la dice Rules.chaos
-- sull'ora del server, la stessa per tutti. Il banner e i titoli stanno in alto e sui bordi: il centro dello schermo resta libero.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Hud = require(script.Parent.Hud)
local Net = require(ReplicatedStorage.Shared.Net)
local News = require(script.Parent.News)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Skin = require(script.Parent.Skin)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local player = Players.LocalPlayer
local PHASES = Config.chaos.phases
local HIGH = 40 -- da quanto in alto cade un pacco
local BOOSTS = { { "luck", "LUCK" }, { "cash", "CASH" }, { "mark", "MARKS" }, { "size", "SIZE" } }

local TOP = 0.01

local Chaos = {}

local banner: Frame = Ui.make("Frame", {
	Name = "ChaosBanner",
	AnchorPoint = Vector2.new(0.5, 0),
	-- la riga più in alto è sua, sopra a tutto (la guida è a 42): gli altri avvisi scendono sotto (Hud.makeRoom)
	Position = UDim2.fromScale(0.5, TOP),
	BackgroundColor3 = Ui.PURPLE,
	Visible = false,
	ZIndex = 46,
}, Ui.gui)
Ui.round(banner, 0.5, 3)
Skin.dress(banner, "pillola") -- la stessa pelle 3D dei tasti
local room = 0
Ui.fit(function(phone)
	banner.Size = if phone then UDim2.fromScale(0.52, 0.125) else UDim2.fromScale(0.46, 0.078)
	room = TOP + banner.Size.Y.Scale
end)
Ui.sticker(banner, "icon_bolt", "⚡", 0.045, 0.46, 1.15).ZIndex = 3
local function words(parent: Frame, name: string, x: number, y: number, w: number, h: number, tint: Color3): TextLabel
	local label = Ui.title(parent, x, y, w, h)
	label.Name, label.ZIndex, label.TextColor3 = name, 3, tint
	return label
end
local title = words(banner, "Phase", 0.1, 0.2, 0.32, 0.54, Ui.WHITE)
-- I potenziamenti stanno ognuno nella sua targhetta scura: si leggono su qualunque colore di fase.
local function chip(name: string, x: number, tint: Color3): (Frame, TextLabel)
	local plate: Frame = Ui.make("Frame", {
		Position = UDim2.fromScale(x, 0.17),
		Size = UDim2.fromScale(0.195, 0.6),
		BackgroundColor3 = Ui.NIGHT,
		ZIndex = 2,
	}, banner)
	Ui.round(plate, 0.4, 2)
	return plate, words(plate, name, 0.05, 0.1, 0.9, 0.8, tint)
end
local firstPlate, first = chip("Boost", 0.44, Ui.GOLD)
local secondPlate, second = chip("More", 0.645, Ui.LIME)
local clock = words(banner, "Clock", 0.85, 0.22, 0.12, 0.5, Ui.WHITE)

local function time(seconds: number): string
	local left = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", left // 60, left % 60)
end

-- Una cornice sottile sui quattro bordi che lampeggia del colore della fase.
local function frame(color: Color3)
	for _, edge in { { 0, 0, 1, 0.018 }, { 0, 0.982, 1, 0.018 }, { 0, 0, 0.01, 1 }, { 0.99, 0, 0.01, 1 } } do
		local bar: Frame = Ui.make("Frame", {
			Name = "ChaosEdge",
			Position = UDim2.fromScale(edge[1], edge[2]),
			Size = UDim2.fromScale(edge[3], edge[4]),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, Ui.gui)
		Ui.tween(bar, 2.4, Enum.EasingStyle.Sine, { BackgroundTransparency = 1 })
		task.delay(2.5, bar.Destroy, bar)
	end
end

-- Il titolo che scende dall'alto: resta poco e lascia il banner.
local function card(over: string, name: string, color: Color3)
	local old = Ui.gui:FindFirstChild("ChaosTitle")
	if old then
		old:Destroy()
	end
	local box: Frame = Ui.make("Frame", {
		Name = "ChaosTitle",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, TOP), -- copre il banner per un attimo, e non scende verso il centro
		Size = banner.Size + UDim2.fromScale(0, 0.035),
		Visible = banner.Visible,
		BackgroundColor3 = Ui.NIGHT,
		ZIndex = 47,
	}, Ui.gui)
	Ui.round(box, 0.3, 4)
	local small = Ui.title(box, 0, 0.04, 1, 0.28)
	small.Text, small.ZIndex = over, 3
	local big = Ui.title(box, 0.02, 0.32, 0.96, 0.64)
	big.Name, big.Text, big.TextColor3, big.ZIndex = "Big", name, color, 3
	if not Ui.calm() then
		Ui.pop(box, 1.35, 0.5)
		frame(color)
	end
	task.delay(3.2, box.Destroy, box)
end

local function around(): Vector3?
	local character = player.Character
	return if character then character:GetPivot().Position else nil
end

-- L'inizio, il cambio di fase e il gran finale: silenzio, rincorsa, botto, e l'onda dal Portale.
local function show(phase: number)
	local info = PHASES[phase]
	local color = Color3.fromHex(info.color)
	Sound.hush(0.8)
	Sound.play("riser")
	task.delay(0.8, function()
		Sound.play("chaos", 0.95 + phase * 0.04)
		card("TIME CHAOS", info.name, color)
		local at = around()
		if not at or Ui.calm() then
			return
		end
		Effects.shockwave(Effects.front(), color, 70 + phase * 30, 1.4)
		Effects.confetti(at + Vector3.yAxis * 14, 1.2 + phase * 0.3)
		if phase == 2 then
			Effects.eclipse()
		elseif phase == #PHASES then
			News.rain()
		end
	end)
end

local function finale()
	Sound.play("jackpot")
	card("TIME CHAOS", "COMPLETE!", Ui.GOLD)
	if Ui.calm() then
		return
	end
	News.rain()
	task.spawn(function()
		for volley = 1, 6 do
			local at = around()
			if at then
				local side = Vector3.new(math.cos(volley * 2.1) * 26, 18 + volley * 2, math.sin(volley * 2.1) * 26)
				Effects.parties.fireworks(at + side, 2, { "FF4D8D", "FFD23F", "39E6FF", "7CFF6B" })
				Sound.play("boom", 1.4, 0.5)
			end
			task.wait(0.45)
		end
	end)
end

local shown: number? -- la fase già mostrata: 0 il conto alla rovescia
local ends = 0
local lastTick = 0

local function look()
	local text = workspace:GetAttribute("Chaos")
	local start, duration
	if type(text) == "string" then
		local a, b = string.match(text, "^([%d.]+),(%d+)$")
		start, duration = tonumber(a), tonumber(b)
	end
	local now = workspace:GetServerTimeNow()
	local phase, left = nil :: number?, 0
	if start and duration then
		phase, left = Rules.chaos(start, duration, now)
		ends = start + duration
	end
	local info = if phase then PHASES[phase] else nil
	if phase ~= shown then
		for _, kind in Config.buffs do
			Rules.setLive(kind.id, info and (info :: any)[kind.id] or 1, true)
		end
		if phase and phase > 0 then
			show(phase)
		elseif not phase and shown and shown > 0 and now >= ends - 2 then
			finale() -- fermato prima: sparisce senza festa
		end
		shown = phase
	end
	-- in mira, in viaggio e sulla scoperta si toglie: lì sopra c'è l'avanzamento dell'epoca
	-- con una finestra aperta anche: coprirebbe il titolo e la X
	local home = Hud.atHome() and not Ui.window and not Ui.isPanelOpen()
	banner.Visible = phase ~= nil and home
	Hud.makeRoom(if phase then room else 0)
	local shownCard = Ui.gui:FindFirstChild("ChaosTitle") :: Frame?
	if shownCard then
		shownCard.Visible = home
	end
	if not phase then
		return
	end
	if phase == 0 then
		title.Text = `TIME CHAOS IN {time(left)}`
		title.Size, title.TextColor3 = UDim2.fromScale(0.84, 0.54), Ui.WHITE
		banner.BackgroundColor3 = Ui.PURPLE
		firstPlate.Visible, secondPlate.Visible, clock.Text = false, false, ""
		local seconds = math.ceil(left)
		if seconds <= 10 and seconds ~= lastTick then
			lastTick = seconds
			card("TIME CHAOS", tostring(seconds), Ui.GOLD)
			Sound.play("tick", 1.2)
		end
		return
	end
	local phaseInfo = PHASES[phase]
	title.Text = phaseInfo.name
	banner.BackgroundColor3 = Color3.fromHex(phaseInfo.color):Lerp(Ui.DARK, 0.2)
	local boosts = {}
	for _, boost in BOOSTS do
		local factor = (phaseInfo :: any)[boost[1]]
		if factor then
			table.insert(boosts, `{boost[2]} x{factor}`)
		end
	end
	first.Text, second.Text = boosts[1] or "", boosts[2] or ""
	firstPlate.Visible, secondPlate.Visible = boosts[1] ~= nil, boosts[2] ~= nil
	-- con un potenziamento solo il nome si allarga fino alla targhetta
	firstPlate.Position = UDim2.fromScale(if boosts[2] then 0.44 else 0.645, 0.17)
	title.Size = UDim2.fromScale(if boosts[2] then 0.32 else 0.52, 0.54)
	clock.Text = time(ends - now)
end

-- I pacchi li mette il server dove cadono; la caduta è solo di questo schermo.
local function fall(model: Instance)
	if not model:IsA("Model") or Ui.calm() then
		return
	end
	local land = model:GetAttribute("Land")
	local seconds = if type(land) == "number" then land - workspace:GetServerTimeNow() else 0
	if seconds <= 0.1 then
		return
	end
	local ground = model:GetPivot()
	Effects.animate(seconds, function(progress)
		if model.Parent then
			model:PivotTo(
				ground * CFrame.new(0, HIGH * (1 - progress * progress), 0) * CFrame.Angles(0, progress * 9, 0)
			)
		end
	end)
	if model.Parent then
		Effects.shockwave(ground * CFrame.new(0, 0.3, 0), Color3.fromHex("FFD23F"), 6, 0.5)
		Sound.play("pop")
	end
end

local function watch(child: Instance)
	if child.Name == "Parcels" then
		child.ChildAdded:Connect(function(model)
			model:GetAttributeChangedSignal("Gone"):Once(function()
				Effects.animate(0.5, function(progress)
					for _, part in model:GetDescendants() do
						if part:IsA("BasePart") then
							part.Transparency = progress
						end
					end
				end)
			end)
			task.defer(fall, model)
		end)
	end
end
workspace.ChildAdded:Connect(watch)
for _, child in workspace:GetChildren() do
	watch(child)
end

Net.Staff.OnClientEvent:Connect(function(kind: string, value: any)
	if kind == "parcel" then
		Effects.popup(
			value.at + Vector3.yAxis * 3,
			if value.golden > 0 then `+{value.golden} GOLDEN THROW!` else `+${value.cash}`
		)
		Sound.play(if value.golden > 0 then "jackpot" else "coin")
	end
end)

task.spawn(function()
	while true do
		look()
		task.wait(0.2)
	end
end)

return Chaos
