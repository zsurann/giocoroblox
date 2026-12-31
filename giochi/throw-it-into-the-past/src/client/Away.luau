--!strict
-- Al rientro: quanto ha reso il museo da spento, in una finestra con un tasto solo. I soldi li ha già dati il server
-- (Rules.settleOffline): chiuderla con la X, o uscire, non fa perdere niente.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Effects = require(script.Parent.Effects)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local at = UDim2.fromScale
local COUNT = 1.1 -- secondi: la cifra sale fino in fondo

return function(earned: number, claimed: () -> ())
	local panel, close = Ui.panel("AwayPanel", "WELCOME BACK!", Ui.GREEN, "icon_cash", "💵", nil, 1.9)
	local card: Frame = Ui.make("Frame", {
		Position = at(0.05, 0.2),
		Size = at(0.9, 0.46),
		BackgroundColor3 = Ui.NIGHT,
	}, panel)
	Ui.round(card, 0.14, 3)
	local coin = Ui.sticker(card, "icon_cash", "💵", 0.15, 0.5, 0.95)
	local amount = Ui.title(card, 0.29, 0.12, 0.67, 0.5)
	amount.TextColor3 = Ui.GOLD
	local note = Ui.text(card, 0.29, 0.64, 0.67, 0.24)
	note.Text = `Your museum earned ${EconomyMath.formatNumber(earned)} while you were away!`
	local function show(value: number)
		amount.Text = `+${EconomyMath.formatNumber(value)}`
	end
	local claim = Ui.button(panel, "Claim", at(0.22, 0.71), at(0.56, 0.23), Ui.GREEN, 0.3)
	Ui.title(claim, 0.06, 0.14, 0.88, 0.72).Text = "CLAIM!"
	claim.Activated:Once(function()
		Sound.play("buy")
		close()
		claimed()
	end)
	if Ui.calm() then
		show(earned)
		return
	end
	show(0)
	task.spawn(function()
		Effects.animate(COUNT, function(progress)
			show(math.floor(earned * (1 - (1 - progress) ^ 3)))
		end)
		if panel.Parent then
			show(earned)
			Ui.pop(amount, 1.25, 0.35)
			Ui.sparks(coin, Ui.GOLD)
			Sound.play("sparkle", 1.2)
		end
	end)
end
