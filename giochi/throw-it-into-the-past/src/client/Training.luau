--!strict
-- L'allenamento: si solleva la Clessidra gigante e la si capovolge al volo; ogni giro versa sabbia, e la sabbia è forza.
-- Il server conta i giri (attributo "Flip" del giocatore: clessidra, giro, frenesia): qui li si mette in scena, per tutti.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Aim = require(script.Parent.Aim)
local Alive = require(script.Parent.Alive)
local Cinematic = require(script.Parent.Cinematic)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Parent.Effects)
local Flair = require(script.Parent.Flair)
local Goal = require(script.Parent.Goal)
local Hourglass = require(script.Parent.Hourglass)
local Hud = require(script.Parent.Hud)
local Lens = require(script.Parent.Lens)
local Net = require(ReplicatedStorage.Shared.Net)
local Overlay = require(script.Parent.Overlay)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local make, title, text, button = Ui.make, Ui.title, Ui.text, Ui.button
local GOLD, PURPLE, WHITE = Ui.GOLD, Ui.PURPLE, Ui.WHITE
local VIOLET = Color3.fromHex("C77DFF")
local format = EconomyMath.formatNumber
local player = Players.LocalPlayer
local SEEN = 130 -- oltre, gli allenamenti degli altri non si disegnano
local HANDS = 2.7 -- dalle anche alle mani alzate
local DROP = 0.5 -- la Clessidra arriva dal cielo in tanti secondi
local LEG = 1.15 -- lunghezza di coscia e stinco, per piegare le ginocchia
local JOINTS = {
	"RightShoulder",
	"LeftShoulder",
	"Waist",
	"RightHip",
	"LeftHip",
	"RightKnee",
	"LeftKnee",
	"RightAnkle",
	"LeftAnkle",
}

local Training = {
	on = false,
	onBusy = nil :: ((boolean) -> ())?,
	onThrow = nil :: (() -> ())?, -- dalla Clessidra dritti al lancio
}

local save: Rules.Save?

-- Chi si sta allenando, me compreso
type Trainee = {
	index: number,
	flips: number,
	rush: boolean,
	glass: Hourglass.Glass,
	flippedAt: number,
	cameAt: number,
	caught: boolean, -- il giro in corso è già tornato in mano
	character: Model?,
	joints: { [string]: any },
	pose: Hourglass.Pose,
}
local trainees: { [Player]: Trainee } = {}

local function relax(trainee: Trainee)
	for _, joint in trainee.joints do
		joint.Transform = CFrame.identity
	end
	table.clear(trainee.joints)
end

local function rootOf(who: Player): BasePart?
	local character = who.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function drop(who: Player)
	local trainee = trainees[who]
	if not trainee then
		return
	end
	trainees[who] = nil
	relax(trainee)
	local center = trainee.glass.model:GetPivot().Position
	if trainee.glass.model.Parent and center == center then
		Effects.puff(trainee.glass.model:GetBoundingBox().Position)
	end
	trainee.glass.destroy()
end

local function read(who: Player)
	local words = who:GetAttribute("Flip")
	if type(words) ~= "string" then
		drop(who)
		return
	end
	local index, flips, rush = string.match(words, "^(%d+),(%d+),(%d)$")
	local number = tonumber(index)
	if not number or not Config.hourglasses[number] then
		return
	end
	local trainee: Trainee? = trainees[who]
	if not trainee then
		local new: Trainee = {
			index = number,
			flips = 0,
			rush = false,
			glass = Hourglass.new(number, who == player),
			flippedAt = -math.huge,
			cameAt = os.clock(),
			caught = true,
			joints = {},
			pose = Hourglass.motion(math.huge),
		}
		trainees[who], trainee = new, new
	elseif trainee.index ~= number then -- comprata una più grande: la vecchia svanisce, la nuova piove dal cielo
		trainee.glass.destroy()
		trainee.index, trainee.glass, trainee.cameAt = number, Hourglass.new(number, who == player), os.clock()
	end
	assert(trainee)
	trainee.rush = rush == "1"
	local count = tonumber(flips) or 0
	if count > trainee.flips then
		trainee.flippedAt, trainee.caught = os.clock(), false
	end
	trainee.flips = count
end
local function watch(who: Player)
	who:GetAttributeChangedSignal("Flip"):Connect(function()
		read(who)
	end)
	read(who)
end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(drop)
for _, who in Players:GetPlayers() do
	watch(who)
end

-- La sabbia esce dalla strozzatura, gira attorno a chi si allena e gli entra nel petto.
local function absorb(from: Vector3, root: BasePart, colors: { string }, count: number)
	Effects.flock({
		shape = Enum.PartType.Ball,
		size = Vector3.one * 0.42,
		colors = colors,
		count = count,
		seconds = 0.75,
	}, function(index, progress)
		local delay = index / count * 0.35
		local at = math.clamp((progress - delay) / (1 - 0.35), 0, 1)
		local angle = index * 2.4 + at * 7
		local radius = 3.1 * math.sin(at * math.pi) ^ 0.7
		local spot = from:Lerp(root.Position + Vector3.new(0, 0.4, 0), at ^ 1.4)
		return CFrame.new(spot + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)),
			math.sin(math.clamp(at * 1.05, 0, 1) * math.pi) ^ 0.5
	end)
end

local onCatch: ((Trainee, BasePart, Vector3) -> ())? -- il proprio giro che torna in mano: numeri e colpo

RunService.PreSimulation:Connect(function() -- dopo l'animazione del personaggio, prima di disegnarlo
	for who, trainee in trainees do
		local character = who.Character
		if not character or not trainee.glass.model.Parent then
			continue
		end
		if trainee.character ~= character or not next(trainee.joints) then
			trainee.character = character
			local found: { [string]: any } = {}
			for _, name in JOINTS do
				found[name] = character:FindFirstChild(name, true)
			end
			trainee.joints = found
		end
		local pose, joints = trainee.pose, trainee.joints
		local knees = math.acos(math.clamp(1 - pose.crouch / (2 * LEG), -1, 1))
		for name, joint in joints do
			local angle = if string.find(name, "Shoulder")
				then math.rad(pose.arms)
				elseif name == "Waist" then math.rad(pose.spine)
				elseif who ~= player then 0 -- degli altri non si sposta il corpo: le gambe restano dritte
				elseif string.find(name, "Knee") then -2 * knees
				else knees
			joint.Transform = CFrame.Angles(angle, 0, 0)
		end
	end
end)

RunService.RenderStepped:Connect(function()
	if not next(trainees) then
		return
	end
	local camera = workspace.CurrentCamera
	local eye, now = if camera then camera.CFrame.Position else Vector3.zero, os.clock()
	for who, trainee in trainees do
		local root, glass, own = rootOf(who), trainee.glass, who == player
		if not root or (root.Position - eye).Magnitude > SEEN then
			glass.model.Parent = nil
			continue
		end
		local since = now - trainee.flippedAt
		local pose = Hourglass.motion(since)
		trainee.pose = pose
		local come = math.clamp((now - trainee.cameAt) / DROP, 0, 1)
		local bounce = if come < 1 then 0 else math.exp(-6 * (now - trainee.cameAt - DROP))
		local fall = 34 * (1 - come ^ 2) - bounce * math.cos((now - trainee.cameAt) * 15)
		local center = root.CFrame
			* CFrame.new(0, HANDS + glass.height / 2 + pose.lift + fall, 0)
			* CFrame.Angles(0, (1 - come) * 6, 0)
		local flips = if trainee.flips > 0 then pose.turn else 0
		glass.put(center, flips, if own then pose.squash + bounce * 0.12 else 0, now)
		glass.model.Parent = workspace
		if not trainee.caught and since >= Hourglass.CATCH then
			trainee.caught = true
			if own and onCatch then
				onCatch(trainee, root, center.Position)
			elseif not own and not Alive.light and (root.Position - eye).Magnitude < 60 then
				absorb(center.Position, root, { Config.hourglasses[trainee.index].grains }, 9)
			end
		end
	end
end)

-- Le scritte: a sinistra la forza, in alto il traguardo, in basso STOP e THROW.
local layer: Frame = make("Frame", {
	Name = "Training",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
}, Ui.gui)
Ui.screen(layer)
layer.SelectionGroup = true

local function group(name: string, anchor: Vector2, home: UDim2, size: UDim2, aspect: number): Frame
	local frame: Frame = make("Frame", {
		Name = name,
		BackgroundTransparency = 1,
		AnchorPoint = anchor,
		Position = home,
		Size = size,
	}, layer)
	make("UIAspectRatioConstraint", { AspectRatio = aspect }, frame)
	return frame
end
type Slide = { frame: Frame, home: UDim2, away: UDim2 }
local slides: { Slide } = {}
local function slide(frame: Frame, away: UDim2): Frame
	table.insert(slides, { frame = frame, home = frame.Position, away = frame.Position + away })
	return frame
end

local goalSpot = slide(
	group("Goal", Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.015), UDim2.fromScale(0.42, 0.16), 5.6),
	UDim2.fromScale(0, -0.4)
)
local goal = Goal.card(goalSpot, 0.77)

local force = slide(
	group("Force", Vector2.zero, UDim2.fromScale(0.012, 0.02), UDim2.fromScale(0.25, 0.4), 1.7),
	UDim2.fromScale(-0.4, 0)
)
local forceTitle = text(force, 0, 0, 1, 0.17)
forceTitle.Text, forceTitle.TextXAlignment, forceTitle.TextColor3 =
	"TIME FORCE", Enum.TextXAlignment.Left, Color3.fromHex("FFD9A0")
local forceLabel = title(force, 0, 0.16, 1, 0.36)
forceLabel.Name, forceLabel.TextXAlignment, forceLabel.TextColor3 = "Power", Enum.TextXAlignment.Left, GOLD
local flipLabel = text(force, 0, 0.53, 1, 0.16)
flipLabel.TextXAlignment, flipLabel.TextColor3 = Enum.TextXAlignment.Left, Ui.LIME
local bonuses = {}
for index, icon in { "icon_train", "icon_comet", "icon_rebirth", "icon_tree" } do
	local row = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.25, 0.14) }, force)
	Ui.sticker(row, icon, "", 0.15, 0.5, 1)
	local value = text(row, 0.32, 0, 0.68, 1)
	value.TextXAlignment = Enum.TextXAlignment.Left
	bonuses[index] = { row = row, value = value }
end
Ui.sticker(force, "icon_cash", "💵", 0.05, 0.94, 0.18)
local cashLabel = text(force, 0.11, 0.86, 0.89, 0.16)
cashLabel.TextXAlignment, cashLabel.TextColor3 = Enum.TextXAlignment.Left, GOLD

local dock = slide(
	group("Dock", Vector2.new(0.5, 1), UDim2.fromScale(0.5, 0.985), UDim2.fromScale(0.46, 0.17), 5.6),
	UDim2.fromScale(0, 0.4)
)
local stopButton = button(dock, "Stop", UDim2.fromScale(0, 0), UDim2.fromScale(0.36, 1), Ui.RED)
title(stopButton, 0.08, 0.16, 0.84, 0.64).Text = "STOP"
stopButton.SelectionOrder = -1
Ui.keycap(stopButton, 0.95, 0.9, 0.4, Enum.KeyCode.ButtonB, "Q")
local launch =
	require(script.Parent.ThrowButton)(dock, "ThrowNow", UDim2.fromScale(0.405, 0), UDim2.fromScale(0.585, 1))
local throwButton = launch.button

local shout = title(layer, 0.27, 0.2, 0.46, 0.12) -- tappe raggiunte e frenesia
shout.ZIndex, shout.Visible = 8, false
local rushSpot: Frame = make("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.33, 0.7),
	Size = UDim2.fromScale(0.34, 0.07),
	Visible = false,
}, layer)
local rushBar = Ui.bar(rushSpot, 0, 0, 1, 1, PURPLE)

local shownForce = 0

local function drawForce(current: Rules.Save)
	flipLabel.Text = `+{format(Rules.sand(current))} every flip`
	local factors = {
		Config.hourglasses[current.hourglass].sand,
		Config.styles.trail[Rules.bestTrail(current)].sand or 1,
		1 + Config.rebirth.sandBonus * current.rebirths,
		1 + Rules.branch(current, "sprout"),
	}
	local x = 0
	for index, factor in factors do
		local bonus = bonuses[index]
		bonus.row.Visible = index == 1 or factor > 1
		if bonus.row.Visible then
			bonus.row.Position = UDim2.fromScale(x, 0.7)
			bonus.value.Text = if index == 1 then `x{format(factor)}` else `x{factor}`
			x += 0.25
		end
	end
end

local function announce(words: string, color: Color3)
	shout.Text, shout.TextColor3, shout.Visible = words, color, true
	Ui.letters(shout, "slam")
	task.delay(1.6, function()
		if shout.Text == words then
			shout.Visible = false
		end
	end)
end

-- Il numero che sale dalla Clessidra a ogni giro
local function number(gained: number, rush: boolean)
	local size = if rush then 0.17 else 0.105
	local label = title(layer, 0, 0, 0.3, size)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	local x = 0.5 + (math.random() - 0.5) * 0.24
	local y = 0.5 + (math.random() - 0.5) * 0.1
	label.Position = UDim2.fromScale(x, y)
	label.Text, label.TextColor3 = `+{format(gained)}`, if rush then VIOLET else GOLD
	label.Rotation = math.random(-9, 9)
	label.ZIndex = 6
	Ui.pop(label, if rush then 2.1 else 0.3, 0.35)
	Ui.tween(label, 1, Enum.EasingStyle.Quad, { Position = UDim2.fromScale(x + (x - 0.5) * 0.3, y - 0.2) })
	task.delay(0.55, function()
		Ui.tween(label, 0.4, Enum.EasingStyle.Quad, { TextTransparency = 1 })
		local stroke = label:FindFirstChildOfClass("UIStroke")
		if stroke then
			Ui.tween(stroke, 0.4, Enum.EasingStyle.Quad, { Transparency = 1 })
		end
	end)
	task.delay(1, label.Destroy, label)
end

-- Il granello d'oro: compare a caso, si restringe un anello, e chi lo tocca ha la frenesia.
local grain: { button: TextButton, ring: UIScale, turn: () -> (), till: number }?
local function dropGrain()
	if grain then
		grain.button:Destroy()
		grain = nil
	end
end
Training.turns = 0 -- giri fatti in questo allenamento
Training.next = throwButton
function Training.grab()
	if not grain then
		return
	end
	local spot = grain.button
	Ui.sparks(shout, GOLD)
	Net.Train:FireServer("grain")
	local at = spot.Position
	dropGrain()
	announce(`SAND RUSH! x{Config.training.rush.sand}`, VIOLET)
	for index = 1, 14 do -- il granello si frantuma e corre verso la Clessidra
		local bit: Frame = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = at,
			Size = UDim2.fromScale(0.04, 0.04),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundColor3 = if index % 2 == 0 then GOLD else WHITE,
			Rotation = 45,
			ZIndex = 7,
		}, layer)
		local angle = index / 14 * math.pi * 2
		Ui.tween(bit, 0.22, Enum.EasingStyle.Quart, {
			Position = at + UDim2.fromScale(math.cos(angle) * 0.07, math.sin(angle) * 0.13),
		})
		task.delay(0.2 + index * 0.012, function()
			Ui.tween(bit, 0.3, Enum.EasingStyle.Quint, {
				Position = UDim2.fromScale(0.5, 0.36),
				Size = UDim2.fromScale(0.01, 0.01),
			})
		end)
		task.delay(0.62, bit.Destroy, bit)
	end
	Sound.play("jackpot", 1.5, 0.7)
	Sound.play("riser", 2.2, 0.6)
	Sound.buzz("boom")
	Overlay.flash(VIOLET, 0.35, 0.4)
	Effects.shake = math.max(Effects.shake, 0.8)
	local root = rootOf(player)
	if root then
		Flair.helix(function()
			return root.Position - Vector3.new(0, 2.6, 0)
		end, VIOLET, 1.2, 0.9)
	end
end
local function showGrain(till: number)
	dropGrain()
	local left = math.random() < 0.5
	local instance: TextButton = make("TextButton", {
		Name = "Grain",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(
			if left then 0.3 + math.random() * 0.06 else 0.61 + math.random() * 0.04, -- mai sopra le schede da comprare
			0.38 + math.random() * 0.24
		),
		Size = UDim2.fromScale(0.25, 0.25),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = GOLD,
		SelectionOrder = -9, -- con il controller lo si prende con A
		ZIndex = 7,
	}, layer)
	Ui.round(instance, 0.5, 4)
	Ui.gloss(instance, 0.5)
	Ui.ramp(instance)
	local _, turn = Ui.icon(instance, "orb", nil, 0.9)
	local ring: Frame = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, instance)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, ring)
	make("UIStroke", { Thickness = 3, Color = WHITE }, ring)
	local tag = title(instance, -0.25, 0.7, 1.5, 0.36)
	tag.Text, tag.TextColor3 = `x{Config.training.rush.sand} FORCE`, GOLD
	Ui.keycap(instance, 0.92, 0.1, 0.34, Enum.KeyCode.ButtonA, "E")
	Ui.pop(instance, 0.1, 0.4)
	grain = { button = instance, ring = make("UIScale", { Scale = 1.8 }, ring), turn = turn, till = till }
	instance.MouseButton1Down:Connect(Training.grab)
	instance.Activated:Connect(Training.grab) -- con il controller arriva solo questo
	if Ui.pad() then
		GuiService.SelectedObject = instance
	end
	Sound.play("bell", 1.6, 0.6)
	Sound.buzz("tap")
end

local rushTill, combo = 0, 0
local last: { gained: number, force: number } = { gained = 0, force = 0 }
local reachedEra, reachedStage = 0, 0

local function rushing(): boolean
	return workspace:GetServerTimeNow() < rushTill
end

function onCatch(trainee: Trainee, root: BasePart, center: Vector3)
	local current = save
	if not Training.on or not current then
		return
	end
	local rush, info = trainee.rush, Config.hourglasses[trainee.index]
	combo += 1
	current.force = math.max(current.force, last.force)
	number(last.gained, rush)
	Ui.pop(forceLabel, if rush then 1.3 else 1.15, 0.3)
	local best = Config.styles.trail[Rules.bestTrail(current)]
	local colors = table.clone(best.colors)
	table.insert(colors, info.grains)
	absorb(center, root, colors, if rush then 30 else 18)
	Effects.shockwave(
		CFrame.new(root.Position - Vector3.new(0, 2.7, 0)),
		Color3.fromHex(if rush then "C77DFF" else info.trim),
		if rush then 13 else 8,
		0.45
	)
	Effects.shake = math.max(Effects.shake, if rush then 0.55 else 0.28)
	Sound.play("slam", if rush then 1.9 else 1.6, 0.35)
	Sound.play("tick", 0.9 + combo % 8 * 0.11, 0.8) -- otto note che salgono, e da capo
	Sound.buzz("tap")
	if rush then
		Lens.pulse(4)
	end
	local era, stage = goal(current)
	if era ~= reachedEra or stage ~= reachedStage then
		local color = Goal.color(current, era)
		if era ~= reachedEra then
			announce(`NEW AGE! {string.upper(Rules.eraName(current, era))}`, color:Lerp(WHITE, 0.3))
			Flair.collected(color)
			Sound.play("found")
			Sound.buzz("boom")
		else
			announce(`{Goal.name(current, era, stage)}!`, color:Lerp(WHITE, 0.3))
			Flair.stronger(color)
			Sound.play("era", 1.4)
		end
		Ui.sparks(goalSpot, color)
		reachedEra, reachedStage = era, stage
	end
end

Net.Train.OnClientEvent:Connect(function(news: Net.Sand)
	if not Training.on then
		return
	end
	rushTill = news.rush
	if news.gained > 0 then
		Training.turns += 1
		last = { gained = news.gained, force = news.force }
	end
	if news.grain then
		showGrain(news.grain)
	end
end)

function Training.setSave(new: Rules.Save)
	save = table.clone(new) -- la forza qui sale a ogni giro: quella vera la porta il server
	last.force = new.force
	if not Training.on then
		return
	end
	launch.draw(Rules.netLook(new), Hud.golden, true)
	drawForce(new)
end

local connection: RBXScriptConnection?
local home: CFrame?
local stood: BasePart?

function Training.stop()
	if not Training.on then
		return
	end
	Training.on = false
	launch.draw(Rules.netLook(save :: Rules.Save), Hud.golden, false)
	Net.Train:FireServer("stop")
	dropGrain()
	drop(player) -- senza aspettare il server
	if connection then
		connection:Disconnect()
		connection = nil
	end
	if Ui.window == layer then
		Ui.window, Ui.back = nil, nil
	end
	for _, each in slides do
		Ui.tween(each.frame, 0.2, Enum.EasingStyle.Quad, { Position = each.away })
	end
	shout.Visible, rushSpot.Visible = false, false
	task.delay(0.2, function()
		layer.Visible = Training.on
	end)
	Overlay.focus(false)
	Overlay.lines(0)
	Lens.look(nil)
	if stood then
		stood.Anchored = false
		stood = nil
	end
	GuiService.TouchControlsEnabled = true
	if home then
		Cinematic.restore(home)
		home = nil
	end
	if Training.onBusy then
		Training.onBusy(false)
	end
end
stopButton.Activated:Connect(Training.stop)
throwButton.Activated:Connect(function()
	Training.stop()
	if Training.onThrow then
		Training.onThrow()
	end
end)

function Training.start()
	local character = player.Character
	local body, camera, current = rootOf(player), workspace.CurrentCamera, save
	if Training.on or not character or not body or not camera or not current then
		return
	end
	Training.on, Training.turns = true, 0
	if Training.onBusy then
		Training.onBusy(true)
	end
	local facing = Aim.stand(character, body, Effects.front().Position)
	body.Anchored = true
	body.CFrame = facing
	stood = body
	home = CFrame.lookAt((facing * CFrame.new(0, 5, 14)).Position, facing.Position + Vector3.new(0, 1.5, 0))
	GuiService.TouchControlsEnabled = false
	local power = Rules.power(current)
	combo, rushTill, shownForce = 0, 0, power
	last = { gained = 0, force = current.force }
	reachedEra, reachedStage = goal(current)
	launch.draw(Rules.netLook(current), Hud.golden, true)
	drawForce(current)
	Net.Train:FireServer("start")

	layer.Visible = true
	for index, each in slides do
		each.frame.Position = each.away
		Ui.tween(each.frame, 0.4 + index * 0.06, Enum.EasingStyle.Back, { Position = each.home })
	end
	Ui.window, Ui.back = layer, Training.stop
	Overlay.focus(true)
	Sound.play("swing")
	Sound.play("riser", 2.4, 0.5)
	task.delay(DROP, function()
		if Training.on and body.Parent then
			Effects.puff(body.Position - Vector3.new(0, 2.5, 0))
			Effects.shockwave(CFrame.new(body.Position - Vector3.new(0, 2.7, 0)), GOLD, 11, 0.5)
			Effects.shake = math.max(Effects.shake, 0.8)
			Sound.play("slam", 1.1)
			Sound.buzz("hit")
		end
	end)

	local first, start = camera.CFrame, os.clock()
	local heat, nextSlow = 0, 0
	connection = RunService.RenderStepped:Connect(function(step)
		if not body.Parent then -- rinato mentre si allenava
			Training.stop()
			return
		end
		local now = os.clock()
		local time, rush = now - start, rushing()
		launch.breathe(time)
		heat += ((if rush then 1 else 0) - heat) * math.min(1, step * 5)
		local trainee = trainees[player]
		local pose = if trainee then trainee.pose else Hourglass.motion(math.huge)
		local tall = if trainee then trainee.glass.height else 6
		body.CFrame = facing * CFrame.new(0, -pose.crouch, 0)

		-- la camera: di tre quarti davanti a lui, con un'orbita lenta; nella frenesia scende e si avvicina
		local arrived = Cinematic.smooth(time / 0.7)
		local angle = 0.42 + math.sin(time * 0.23) * 0.3
		local far = 16.5 + tall * 0.6 - heat * 3
		local eye = facing
			* CFrame.Angles(0, angle, 0)
			* CFrame.new(0, 2.4 - heat * 2.4 + math.sin(time * 0.31) * 0.7, -far)
		local look = facing.Position + Vector3.new(0, 1.5 + tall * 0.42 + pose.lift * 0.18, 0)
		Cinematic.shoot(first:Lerp(CFrame.lookAt(eye.Position, look), arrived), 62 + heat * 8, look)

		shownForce += (Rules.power(save or current) - shownForce) * math.min(1, step * 9)
		forceLabel.Text = format(math.round(shownForce))
		forceLabel.TextColor3 = GOLD:Lerp(VIOLET, heat)
		rushSpot.Visible = rush
		if rush then
			local left = rushTill - workspace:GetServerTimeNow()
			rushBar(left / Config.training.rush.seconds, `SAND RUSH x{Config.training.rush.sand}`)
		end
		if grain then
			local left = (grain.till - workspace:GetServerTimeNow()) / Config.training.grain.stay
			if left <= 0 then
				dropGrain()
			else
				grain.ring.Scale = 1 + 0.8 * math.min(left, 1)
				if not Ui.calm() then
					grain.button.Rotation = math.sin(now * 7) * 7
					grain.turn()
				end
			end
		end
		if now > nextSlow then
			nextSlow = now + 0.25
			cashLabel.Text = `${format(Hud.cash())}`
		end
	end)
end

return Training
