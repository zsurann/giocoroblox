--!strict
-- Il freno: l'epoca da non superare, per tornare a cercare i reperti che mancano. Una carta per ogni epoca raggiunta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local COLUMNS, ROWS = 5, 2
local ALL = #Config.objects

local Brake = {}

-- `chosen` è il freno di adesso, `pick` riceve quello nuovo (nil: nessuno).
function Brake.open(save: Rules.Save, ahead: boolean, chosen: number?, pick: (number?) -> ())
	local panel, close = Ui.panel("BrakePanel", "TIME BRAKE", Ui.ORANGE, "hourglass", "⏳")
	Ui.text(panel, 0.04, 0.17, 0.92, 0.09).Text = "Pick an age: your throws never go past it. Great for missing finds!"
	local before = Rules.before(ahead)
	for era = before + 1, Rules.farthest(save, ahead) do
		local info, place = Config.eras[era], era - before - 1
		local card = Ui.button(
			panel,
			`Era{era}`,
			UDim2.fromScale(0.035 + place % COLUMNS * 0.188, 0.285 + place // COLUMNS * 0.26),
			UDim2.fromScale(0.176, 0.235),
			Color3.fromHex(info.color):Lerp(Ui.DARK, if era == chosen then 0 else 0.22),
			0.14
		)
		if era == chosen then
			local stroke = card:FindFirstChildOfClass("UIStroke") :: UIStroke
			stroke.Color = Ui.WHITE
			Ui.thickness(stroke, 4)
			card.SelectionOrder = -1
		end
		local name = Ui.title(card, 0.06, 0.08, 0.88, 0.42)
		name.Text = string.upper((string.gsub(info.name, " %a+$", "")))
		local missing = ALL - Rules.eraFinds(save, era)
		local count = Ui.text(card, 0.06, 0.54, 0.88, 0.32)
		count.Text = if missing == 0 then "✔ ALL FOUND" else `{missing} missing`
		count.TextColor3 = if missing == 0 then Ui.LIME else Ui.GOLD
		card.Activated:Connect(function()
			Sound.play("slam", 1.8, 0.5)
			pick(era)
			close()
		end)
	end
	local free = Ui.button(
		panel,
		"NoBrake",
		UDim2.fromScale(0.25, 0.285 + ROWS * 0.26 + 0.01),
		UDim2.fromScale(0.5, 0.15),
		if chosen then Ui.GREEN else Ui.GREY
	)
	Ui.title(free, 0.06, 0.14, 0.88, 0.68).Text = "NO BRAKE: AS FAR AS I CAN"
	free.Activated:Connect(function()
		pick(nil)
		close()
	end)
end

return Brake
