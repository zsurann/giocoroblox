--!strict
local Ui = require(script.Parent.Ui)
local Sound = require(script.Parent.Sound)
local format = require(game:GetService("ReplicatedStorage").Shared.EconomyMath).formatNumber
return function(words: string, cash: number, golden: number)
	local card: Frame = Ui.make("Frame", {
		Name = "Victory",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.34),
		Size = UDim2.fromScale(0.58, 0.23),
		BackgroundColor3 = Ui.NIGHT,
		ZIndex = 15,
	}, Ui.gui)
	task.delay(4, card.Destroy, card)
	Ui.make("UIAspectRatioConstraint", { AspectRatio = 3.35 }, card)
	Ui.round(card, 0.18, 3)
	local edge = card:FindFirstChildOfClass("UIStroke")
	if edge then
		edge.Color = Ui.GOLD
	end
	local calm = Ui.calm()
	local scale = Ui.make("UIScale", { Scale = if calm then 1 else 0.1 }, card)
	local crown = Ui.sticker(card, "icon_crown", "👑", 0.5, -0.13, 0.55)
	local head = Ui.title(card, 0.045, 0.12, 0.91, 0.31)
	head.TextColor3 = Ui.GOLD
	head.Text = words
	local sweep = Ui.sweep(card, 0.18)
	if not calm then
		Ui.tween(scale, 0.38, Enum.EasingStyle.Back, { Scale = 1 })
		Ui.sparks(crown, Ui.GOLD)
		task.wait(0.36)
		sweep()
	end
	for i, icon in { "icon_cash", "icon_golden" } do
		local reward = Ui.make("Frame", {
			Size = UDim2.fromScale(0.44, 0.38),
			Position = UDim2.fromScale(0.045 + (i - 1) * 0.47, 0.51),
			BackgroundColor3 = if i == 1 then Ui.TEAL else Ui.PURPLE,
		}, card)
		Ui.round(reward, 0.32, 2)
		Ui.sticker(reward, icon, "⭐", 0.16, 0.5, 0.86)
		local label = Ui.title(reward, 0.29, 0.16, 0.67, 0.68)
		label.Text = if i == 1 then "+$" .. format(cash) else "+" .. tostring(golden)
		Sound.play("sparkle", 1 + i * 0.17, 0.65)
		if not calm then
			Ui.pop(reward, 0.25, 0.3)
			Ui.sparks(reward, if i == 1 then Ui.LIME else Ui.GOLD)
			task.wait(0.25)
		end
	end
	task.wait(2.2)
	if not calm then
		Ui.tween(scale, 0.22, Enum.EasingStyle.Quad, { Scale = 0 })
		task.wait(0.23)
	end
	card:Destroy()
end
