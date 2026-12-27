--!strict
-- L'Albero del Tempo: un seme per rinascita, cinque rami che crescono per sempre. Più semi si piantano, più fronde ha.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local make, round, text, title = Ui.make, Ui.round, Ui.text, Ui.title

local WIDE = 0.95 * 2.35 / 0.56 -- quante volte il quadro è più largo che alto: serve a inclinare i rami
local BARK, BARK_LIGHT = Color3.fromHex("7A3F2B"), Color3.fromHex("C97B45")
local FORK = Vector2.new(0.5, 0.62) -- dove il tronco si divide
local TIPS = { -- la punta di ogni ramo, in frazione del quadro
	Vector2.new(0.11, 0.58),
	Vector2.new(0.29, 0.34),
	Vector2.new(0.5, 0.24),
	Vector2.new(0.71, 0.34),
	Vector2.new(0.89, 0.58),
}
local LEAVES = { "FF7AB8", "FFC23D", "6BE675", "4FD8FF", "B78BFF" } -- ogni ramo ha la sua stagione
local TUFT = { -- le fronde di un ramo: dove stanno attorno alla punta e quanto sono grandi, in altezze del quadro
	{ -0.2, -0.05, 0.3 },
	{ 0.2, -0.06, 0.3 },
	{ 0, -0.17, 0.32 },
	{ -0.31, 0.06, 0.22 },
	{ 0.31, 0.05, 0.22 },
	{ -0.13, 0.13, 0.24 },
	{ 0.15, 0.13, 0.24 },
}

local Tree = {}

type Node = { button: TextButton, tufts: { Frame }, pips: { Frame }, level: number, at: Vector2 }
local view: { panel: Frame, draw: (Rules.Save) -> () }?

local function disc(parent: Instance, x: number, y: number, size: number, color: Color3, layer: number): Frame
	local dot = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(size, size),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = color,
		ZIndex = layer,
	}, parent)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, dot)
	return dot
end

local function limb(scene: Frame, from: Vector2, to: Vector2, thick: number)
	local across, down = (to.X - from.X) * WIDE, to.Y - from.Y
	local middle = (from + to) / 2
	local wood = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(middle.X, middle.Y),
		Size = UDim2.fromScale(math.sqrt(across * across + down * down) + thick, thick),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Rotation = math.deg(math.atan2(down, across)),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 3,
	}, scene)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, wood)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(BARK_LIGHT, BARK) }, wood)
end

-- Il ramo cresce davanti agli occhi: anello di luce, foglie che volano e la fronda nuova che spunta.
local function bloom(scene: Frame, node: Node, color: Color3)
	Sound.play("jackpot", 1.25)
	Sound.play("found", 1.4, 0.6)
	Sound.buzz("hit")
	Ui.pop(node.button, 1.5, 0.5)
	local ring = disc(scene, node.at.X, node.at.Y, 0.3, Ui.WHITE, 9)
	ring.BackgroundTransparency = 1
	local line = make("UIStroke", { Color = color:Lerp(Ui.WHITE, 0.5) }, ring)
	Ui.thickness(line, 5)
	Ui.tween(ring, 0.6, Enum.EasingStyle.Quint, { Size = UDim2.fromScale(1.5, 1.5) })
	Ui.tween(line, 0.6, Enum.EasingStyle.Quad, { Transparency = 1 })
	task.delay(0.65, ring.Destroy, ring)
	if Ui.calm() then
		return
	end
	for index = 1, 18 do
		local angle = index / 18 * math.pi * 2
		local far = 0.35 + index % 3 * 0.16
		local leaf = disc(scene, node.at.X, node.at.Y, 0.05 + index % 3 * 0.015, color, 9);
		(leaf:FindFirstChildOfClass("UICorner") :: UICorner).CornerRadius = UDim.new(0.25, 0)
		leaf.Rotation = index * 40
		Ui.tween(leaf, 0.9, Enum.EasingStyle.Quint, {
			Position = UDim2.fromScale(
				node.at.X + math.cos(angle) * far / WIDE,
				node.at.Y + math.sin(angle) * far + 0.12
			),
			Rotation = index * 40 + 220,
			BackgroundTransparency = 1,
		})
		task.delay(0.95, leaf.Destroy, leaf)
	end
end

function Tree.open(save: Rules.Save)
	local panel = Ui.panel("TreePanel", "TIME TREE", Ui.GREEN, "icon_tree", "🌳")
	local scene: Frame = make("Frame", {
		Name = "Scene",
		Position = UDim2.fromScale(0.025, 0.175),
		Size = UDim2.fromScale(0.95, 0.56),
		BackgroundColor3 = Ui.WHITE,
		ClipsDescendants = true,
	}, panel)
	round(scene, 0.07, 3)
	make("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("3B2A8C")),
			ColorSequenceKeypoint.new(0.6, Color3.fromHex("9A5BD6")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("FFB27A")),
		}),
	}, scene)
	for index = 1, 26 do -- le stelle
		local star = disc(scene, index * 0.618 % 1, index * 0.283 % 0.7, 0.012 + index % 3 * 0.006, Ui.WHITE, 1)
		star.BackgroundTransparency = 0.25
	end
	disc(scene, 0.5, 0.42, 1.05, Color3.fromHex("FFE9A8"), 1).BackgroundTransparency = 0.72 -- il sole dietro la chioma
	disc(scene, 0.5, 0.42, 0.78, Color3.fromHex("FFF3CC"), 1).BackgroundTransparency = 0.6
	local hill = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.86),
		Size = UDim2.fromScale(0.9, 0.8),
		BackgroundColor3 = Color3.fromHex("3F9E4D"),
		ZIndex = 2,
	}, scene)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, hill)
	limb(scene, Vector2.new(0.5, 1), FORK, 0.17)
	for side = -1, 1, 2 do -- le radici
		limb(scene, Vector2.new(0.5 + side * 0.012, 0.86), Vector2.new(0.5 + side * 0.055, 0.97), 0.09)
	end

	-- in basso il ramo scelto, con il tasto per piantare
	local card: Frame = make("Frame", {
		Position = UDim2.fromScale(0.025, 0.765),
		Size = UDim2.fromScale(0.95, 0.205),
		BackgroundColor3 = Ui.SLATE,
	}, panel)
	round(card, 0.18, 2.5)
	Ui.ramp(card)
	local name, effect = title(card, 0.025, 0.08, 0.58, 0.46), text(card, 0.025, 0.55, 0.62, 0.36)
	name.TextXAlignment, effect.TextXAlignment = Enum.TextXAlignment.Left, Enum.TextXAlignment.Left
	name.TextColor3 = Ui.GOLD
	local grow = Ui.button(card, "Grow", UDim2.fromScale(0.68, 0.1), UDim2.fromScale(0.305, 0.8), Ui.GREEN)
	Ui.sticker(grow, "icon_sprout", "🌱", 0.14, 0.5, 0.9)
	local growText = title(grow, 0.27, 0.14, 0.69, 0.7)

	local seeds: Frame = make("Frame", {
		Position = UDim2.fromScale(0.73, 0.025),
		Size = UDim2.fromScale(0.19, 0.1),
		BackgroundColor3 = Color3.fromHex("0C0918"),
		ZIndex = 3,
	}, panel)
	round(seeds, 0.5, 2)
	Ui.sticker(seeds, "icon_sprout", "🌱", 0.14, 0.5, 0.91)
	local seedsText = text(seeds, 0.27, 0.1, 0.69, 0.8)

	local nodes: { Node } = {}
	local chosen, latest = 1, save
	local function describe()
		local branch, level = Config.tree[chosen], nodes[chosen].level
		local free = Rules.seeds(latest)
		name.Text = `{branch.name}  {level}/{Config.treeLevels}`
		local numbers = {}
		for place, value in branch.each do
			numbers[place] = value * math.max(level, 1)
		end
		effect.Text = (if level == 0 then "" else "Now: ") .. string.format(branch.text, table.unpack(numbers))
		local full = level >= Config.treeLevels
		growText.Text = if full then "MAX!" elseif free > 0 then "GROW!" else "NO SEEDS"
		grow.BackgroundColor3 = if full then Ui.GOLD elseif free > 0 then Ui.GREEN else Ui.GREY
		seedsText.Text = `{free} seed{if free == 1 then "" else "s"}`
		for index, node in nodes do
			local rim = node.button:FindFirstChild("Rim") :: UIStroke
			rim.Color = if index == chosen then Ui.GOLD else Ui.WHITE
			rim.Transparency = if index == chosen then 0 else 0.55
		end
	end
	local function draw(new: Rules.Save)
		latest = new
		for index, node in nodes do
			local before = node.level
			node.level = new.tree[Config.tree[index].id] or 0
			for place, pip in node.pips do
				pip.BackgroundColor3 = if place <= node.level then Ui.GOLD else Ui.DARK
			end
			for place, tuft in node.tufts do
				local shown = place <= 2 + node.level
				if shown and not tuft.Visible and before < node.level then
					Ui.pop(tuft, 0.1, 0.6)
				end
				tuft.Visible = shown
			end
			if before >= 0 and node.level > before then
				bloom(scene, node, Color3.fromHex(LEAVES[index]))
			end
		end
		describe()
	end
	for index, branch in Config.tree do
		local tip, color = TIPS[index], Color3.fromHex(LEAVES[index])
		limb(scene, FORK, tip, 0.075)
		local tufts, pips = {}, {}
		for place, spot in TUFT do
			local x = tip.X + spot[1] / WIDE
			local tuft =
				disc(scene, x, tip.Y + spot[2], spot[3], color:Lerp(Ui.DARK, 0.1 + place % 3 * 0.1), 4 + place % 2)
			tuft.Visible = false
			disc(tuft, 0.38, 0.34, 0.5, color:Lerp(Ui.WHITE, 0.45), 5).BackgroundTransparency = 0.5
			tufts[place] = tuft
			if not Ui.calm() then -- il vento
				TweenService:Create(
					tuft,
					TweenInfo.new(1.6 + place * 0.23, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
					{ Position = tuft.Position + UDim2.fromScale(0.006, if place % 2 == 0 then 0.015 else -0.012) }
				):Play()
			end
		end
		local button = Ui.button(
			scene,
			`Branch{index}`,
			UDim2.fromScale(tip.X - 0.19 / WIDE, tip.Y - 0.19),
			UDim2.fromScale(0.38 / WIDE, 0.38),
			color:Lerp(Ui.DARK, 0.35),
			0.5
		)
		button.ZIndex = 7
		button.SelectionOrder = index
		Ui.sticker(button, branch.icon, branch.emoji, 0.5, 0.45, 0.86)
		for place = 1, Config.treeLevels do
			local pip = disc(scene, tip.X + (place - 3) * 0.075 / WIDE, tip.Y + 0.235, 0.06, Ui.DARK, 8)
			make("UIStroke", { Color = Ui.WHITE, Transparency = 0.35 }, pip)
			pips[place] = pip
		end
		button.Activated:Connect(function()
			chosen = index
			describe()
		end)
		nodes[index] = { button = button, tufts = tufts, pips = pips, level = -1, at = tip }
	end
	grow.Activated:Connect(function()
		local branch = Config.tree[chosen]
		if Rules.seeds(latest) >= 1 and nodes[chosen].level < Config.treeLevels then
			Net.Tree:FireServer(branch.id)
		else
			Sound.play("nope")
		end
	end)
	view = { panel = panel, draw = draw }
	draw(save)
end

-- Lo stato nuovo dal server: se la finestra è aperta, il ramo cresce adesso.
function Tree.update(save: Rules.Save)
	if view and Ui.seen(view.panel) then
		view.draw(save)
	else
		view = nil
	end
end

return Tree
