--!strict
-- La carta del traguardo, durante l'allenamento: fin dove arriva un PERFECT con la forza di adesso, e quanto manca alla tappa dopo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Ui = require(script.Parent.Ui)

local make, title = Ui.make, Ui.title
local format = EconomyMath.formatNumber

local Goal = {}

-- Epoca e tappa come si possono dire a questo giocatore: il futuro mai raggiunto è "???", senza tappa.
function Goal.name(save: Rules.Save, era: number, stage: number): string
	local name = Rules.eraName(save, era)
	return if name == Config.eras[era].name then string.upper(Rules.stageName(era, stage)) else name
end

-- Il colore dell'epoca: quello del futuro mai raggiunto non si svela.
function Goal.color(save: Rules.Save, era: number): Color3
	local info = Config.eras[era]
	return if Rules.eraName(save, era) == info.name then Color3.fromHex(info.color) else Ui.PURPLE
end

-- `wide` è lo spazio che resta alle scritte: chi ha un tasto accanto ne lascia un po'. La funzione restituita dice epoca e tappa mostrate.
function Goal.card(parent: Instance, wide: number): (Rules.Save) -> (number, number)
	local frame: Frame = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.NIGHT }, parent)
	Ui.round(frame, 0.3, 3)
	Ui.sticker(frame, "icon_power", "💪", 0.09, 0.5, 0.8)
	local place = title(frame, 0.19, 0.1, wide, 0.42)
	place.TextXAlignment = Enum.TextXAlignment.Left
	local fill = Ui.bar(frame, 0.19, 0.6, wide, 0.27, Ui.GREEN)
	return function(save)
		local power = Rules.power(save)
		local aim = Rules.aim(power, Config.bar.perfect)
		place.Text = Goal.name(save, aim.era, aim.stage)
		place.TextColor3 = Goal.color(save, aim.era):Lerp(Ui.WHITE, 0.35)
		local goal, _, _, share = Rules.nextStage(power)
		local after = Config.eras[aim.era + 1] -- quanto rendono di più i pet dell'epoca dopo
		local better = if after then math.floor(after.income / Config.eras[aim.era].income) else 0
		fill(
			share,
			if not goal
				then `{format(power)}  THE END OF TIME`
				elseif after then `{format(power)} / {format(goal)} · NEXT x{better}`
				else `{format(power)} / {format(goal)}`
		)
		return aim.era, aim.stage
	end
end

return Goal
