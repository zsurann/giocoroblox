--!strict
-- La carta del traguardo: fin dove arriva un PERFECT con la forza di adesso, e quanto manca alla tappa dopo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Ui = require(script.Parent.Ui)

local make, title, text = Ui.make, Ui.title, Ui.text
local format = EconomyMath.formatNumber
local ROMAN = { "I", "II", "III" }

export type Card = {
	frame: Frame,
	draw: (power: number, ahead: boolean, brake: number?) -> (number, number), -- epoca e tappa mostrate
}

-- `wide` è lo spazio che resta alle scritte: chi ha un tasto accanto ne lascia un po'.
local function card(parent: Instance, wide: number): Card
	local frame: Frame = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.NIGHT }, parent)
	Ui.round(frame, 0.3, 3)
	Ui.rim(frame)
	Ui.ramp(frame)
	local medal: Frame = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.085, 0.5),
		Size = UDim2.fromScale(1.12, 1.12),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		ZIndex = 3,
	}, frame)
	Ui.round(medal, 0.5, 3)
	Ui.rim(medal)
	Ui.gloss(medal, 0.5)
	Ui.ramp(medal)
	local roman = title(medal, 0.12, 0.2, 0.76, 0.62)
	roman.ZIndex = 3
	local lead = text(frame, 0.19, 0.05, wide, 0.22)
	lead.TextXAlignment, lead.TextColor3 = Enum.TextXAlignment.Left, Color3.fromHex("C9C2EA")
	local place = title(frame, 0.19, 0.29, wide, 0.36)
	place.TextXAlignment = Enum.TextXAlignment.Left
	Ui.sticker(frame, "icon_power", "💪", 0.21, 0.815, 0.27)
	local fill = Ui.bar(frame, 0.24, 0.7, wide - 0.05, 0.23, Ui.GREEN)
	local shown = ""
	return {
		frame = frame,
		draw = function(power, ahead, brake)
			local aim = Rules.aim(power, Config.bar.perfect, ahead, brake)
			local color = Color3.fromHex(Config.eras[aim.era].color)
			local held = brake ~= nil and Rules.aim(power, Config.bar.perfect, ahead).era > brake
			lead.Text = if held then "BRAKE ON: YOU STOP AT" else "A PERFECT REACHES"
			local name = string.upper(Rules.stageName(aim.era, aim.stage))
			if name ~= shown then
				place.Text, place.TextColor3 = name, color:Lerp(Ui.WHITE, 0.35)
				roman.Text, medal.BackgroundColor3 = ROMAN[aim.stage], color
				if shown ~= "" then
					Ui.pop(medal, 1.5, 0.5)
				end
				shown = name
			end
			local goal, _, _, share = Rules.nextStage(power, ahead)
			fill(share, if goal then `{format(power)} / {format(goal)}` else `{format(power)}  THE END OF TIME`)
			return aim.era, aim.stage
		end,
	}
end

-- La striscia sopra THROW: solo il nome della tappa, la barra e la freccia che apre le epoche.
local function strip(parent: Instance): (number, boolean, number?) -> ()
	local frame: Frame = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.NIGHT }, parent)
	Ui.round(frame, 0.32, 3)
	local edge = frame:FindFirstChildOfClass("UIStroke") :: UIStroke
	edge.Color = Ui.GOLD
	local place = title(frame, 0.05, 0.06, 0.78, 0.52)
	place.TextXAlignment = Enum.TextXAlignment.Left
	local fill = Ui.bar(frame, 0.05, 0.62, 0.78, 0.24, Ui.GREEN)
	local shown = ""
	return function(power, ahead, brake)
		local aim = Rules.aim(power, Config.bar.perfect, ahead, brake)
		local name = string.upper(Rules.stageName(aim.era, aim.stage))
		if name ~= shown then
			place.Text, place.TextColor3 = name, Color3.fromHex(Config.eras[aim.era].color):Lerp(Ui.WHITE, 0.35)
			if shown ~= "" then
				Ui.pop(frame, 1.12, 0.4)
			end
			shown = name
		end
		edge.Color = if brake then Ui.RED else Ui.GOLD
		local _, _, _, share = Rules.nextStage(power, ahead)
		fill(share)
	end
end

return { card = card, strip = strip }
