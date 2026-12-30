--!strict
-- La finestra del Paradosso: il cielo che si vince, di quanto crescono i soldi, che cosa si perde e che cosa resta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local text, title = Ui.text, Ui.title

local Paradox = {}

function Paradox.open(save: Rules.Save)
	local config, need = Config.paradox, Rules.paradoxNeed(save.paradoxes)
	local ready = save.rebirths >= need
	local sky = Rules.sky(save.paradoxes + 1)
	local panel, close = Ui.panel("ParadoxPanel", "PARADOX", Ui.PURPLE, "icon_paradox", "♾️")
	local card: Frame = Ui.make("Frame", {
		Name = "Sky",
		Position = UDim2.fromScale(0.04, 0.19),
		Size = UDim2.fromScale(0.4, 0.41),
		BackgroundColor3 = Ui.SLATE,
	}, panel)
	Ui.round(card, 0.08, 3)
	Ui.icon(card, `sky_{sky}`, nil, 0.82)
	local name = title(card, 0.04, 0.77, 0.92, 0.19)
	name.Text = `NEW SKY: {config.skies[sky].name}`
	name.TextColor3 = Color3.fromHex(config.skies[sky].color)
	title(panel, 0.47, 0.19, 0.17, 0.2).Text = `x{1 + config.cashBonus * save.paradoxes}`
	Ui.symbol(title(panel, 0.64, 0.215, 0.09, 0.15), "▶")
	local later = title(panel, 0.73, 0.16, 0.24, 0.26)
	later.Text, later.TextColor3 = `x{1 + config.cashBonus * (save.paradoxes + 1)}`, Ui.GOLD
	local forever = text(panel, 0.47, 0.41, 0.49, 0.075)
	forever.Text = `CASH FOREVER, and sand x{1 + config.sandBonus * (save.paradoxes + 1)}!`
	forever.TextColor3 = Ui.LIME
	text(panel, 0.47, 0.49, 0.49, 0.055).Text = "❌ rebirths, Time Tree, cash, force, net, finds"
	text(panel, 0.47, 0.55, 0.49, 0.055).Text = "✅ stars, Book powers, pen slots, throws"
	Ui.trailResetNotice(panel, 0.04, 0.61, 0.92, 0.06)
	Ui.bar(panel, 0.04, 0.72, 0.4, 0.14, Ui.PURPLE)(
		math.min(save.rebirths / need, 1),
		`{math.min(save.rebirths, need)}/{need} rebirths`
	)
	local confirm = Ui.button(
		panel,
		"Confirm",
		UDim2.fromScale(0.47, 0.68),
		UDim2.fromScale(0.49, 0.27),
		if ready then Ui.GREEN else Ui.GREY
	)
	title(confirm, 0.06, 0.15, 0.88, 0.7).Text = if ready then "BREAK TIME!" else "NOT YET"
	confirm.Activated:Connect(function()
		if ready then
			Net.Paradox:FireServer()
			close()
		else
			Sound.play("nope")
		end
	end)
end

return Paradox
