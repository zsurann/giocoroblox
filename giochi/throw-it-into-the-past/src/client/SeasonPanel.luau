--!strict
-- La Stagione del mese: dieci tappe in fila, sopra i premi per tutti e sotto quelli della Premium. I premi arrivano da soli;
-- qui si vede a che punto si è, che cosa viene dopo e quando finisce davvero.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Book = require(script.Parent.Book)
local ShopPanel = require(script.Parent.ShopPanel)
local Ui = require(script.Parent.Ui)

local text, title = Ui.text, Ui.title
local LEFT, STEP = 0.13, 0.087 -- dove comincia la fila, quanto è larga una tappa

local SeasonPanel = { seen = nil :: number? } -- i premi già visti, per il bollino
local redraw: ((Rules.Save) -> ())?

function SeasonPanel.update(save: Rules.Save)
	if redraw then
		redraw(save)
	end
end

-- Un premio in due parole: icona, segno e quanto.
local function show(prize: Config.Prize, look: string): (string, string, string)
	if prize.golden then
		return "icon_golden", "⭐", `x{prize.golden}`
	elseif prize.cash then
		return "icon_cash", "💵", if prize.cash >= 3600 then `{prize.cash // 3600}h` else `{prize.cash // 60} min`
	elseif prize.boost then
		return "icon_potion_cash", "🚀", "x2 cash"
	elseif prize.trail then
		return "icon_trail", "🌈", "TRAIL"
	end
	return `pal_{look}`, "🐾", "PEN BOOST"
end

function SeasonPanel.open(first: Rules.Save)
	local save = first
	local _, month, left = Rules.month(os.time())
	local color = Color3.fromHex(month.color)
	local panel = Ui.panel("SeasonPanel", month.name, color, "icon_season", "🏆")
	local ends = title(panel, 0.6, 0.035, 0.33, 0.075)
	ends.Text = `Ends in {left // 86400}d {left % 86400 // 3600}h`
	local bar = Ui.bar(panel, 0.02, 0.185, 0.96, 0.1, color)
	local cells: { { frame: Frame, tick: Frame, lock: Frame?, tier: number, premium: boolean } } = {}
	for row, name in { "FREE", "PREMIUM" } do
		local premium = row == 2
		local y = 0.385 + (row - 1) * 0.22
		title(panel, 0.015, y + 0.06, LEFT - 0.02, 0.085).Text = name
		for tier, info in Config.season.tiers do
			local prize = if premium then info.premium else info.free
			local last = prize.pal == true
			local frame = Ui.make("Frame", {
				Name = `{name}_{tier}`,
				Position = UDim2.fromScale(LEFT + (tier - 1) * STEP, y),
				Size = UDim2.fromScale(STEP - 0.008, 0.205),
				BackgroundColor3 = if premium then Ui.PURPLE else Ui.BLUE,
			}, panel) :: Frame
			Ui.round(frame, 0.14, 2.5)
			Ui.gloss(frame, 0.14)
			local icon, emoji, words = show(prize, month.look)
			if last then
				Ui.icon(
					frame,
					icon,
					if premium then Config.season.bonus.premium.mark else Config.season.bonus.free.mark,
					0.66
				)
			else
				Ui.sticker(frame, icon, emoji, 0.5, 0.34, 0.56)
			end
			text(frame, 0.04, 0.66, 0.92, 0.28).Text = words
			local tick = Ui.sticker(frame, "icon_check", "✔", 0.82, 0.12, 0.43)
			local lock = if premium then Ui.sticker(frame, "icon_lock", "🔒", 0.82, 0.12, 0.43) else nil
			tick.ZIndex = 4
			table.insert(cells, { frame = frame, tick = tick, lock = lock, tier = tier, premium = premium })
		end
	end
	for tier = 1, #Config.season.tiers do
		title(panel, LEFT + (tier - 1) * STEP, 0.3, STEP - 0.008, 0.07).Text = tostring(tier)
	end
	local ways = {}
	for _, source in Config.season.points do
		table.insert(ways, `{source.text} +{source.points}`)
	end
	local how = text(panel, 0.02, 0.84, 0.5, 0.12)
	how.Text = table.concat(ways, "   ")
	local paint = ShopPanel.buyButton(panel, "season", 0.7, 0.825, 0.28, 0.155)
	-- la Premium ha lanci d'oro: si leggono le probabilità prima, e dove la legge lo vieta non si vende
	local odds = Ui.button(panel, "Odds", UDim2.fromScale(0.55, 0.825), UDim2.fromScale(0.14, 0.155), Ui.ORANGE)
	title(odds, 0.06, 0.2, 0.88, 0.6).Text = "ODDS"
	odds.Activated:Connect(function()
		Book.open(save, Rules.multiplier(save, 0), true)
	end)
	local buy = panel:FindFirstChild("Buy_season") :: GuiObject

	local function draw()
		local points, tier = Rules.seasonPoints(save), Rules.seasonTier(save)
		local nextTier = Config.season.tiers[tier + 1]
		local before = if tier > 0 then Config.season.tiers[tier].need else 0
		bar(
			if nextTier then (points - before) / (nextTier.need - before) else 1,
			if nextTier then `{points}/{nextTier.need}` else "ALL PRIZES WON!"
		)
		for _, cell in cells do
			local got = cell.tier <= (if cell.premium then save.season.paid else save.season.free)
			local locked = cell.premium and not save.season.premium
			cell.tick.Visible = got
			if cell.lock then
				cell.lock.Visible = locked and not got
			end
			cell.frame.BackgroundTransparency = if got or cell.tier == tier + 1 then 0 else 0.45
			local stroke = cell.frame:FindFirstChildOfClass("UIStroke") :: UIStroke
			stroke.Color = if cell.tier == tier + 1 then Ui.GOLD else Ui.DARK
		end
		paint(save.season.premium)
		buy.Visible = save.season.premium or Players.LocalPlayer:GetAttribute("CanBuyThrows") == true
		odds.Visible = buy.Visible
	end
	draw()
	redraw = function(new)
		save = new
		draw()
	end
	panel.Destroying:Once(function()
		redraw = nil
	end)
end

return SeasonPanel
