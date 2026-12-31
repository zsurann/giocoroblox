--!strict
-- Lo striscione in alto: chi ha trovato che cosa. Per il proprio reperto anche una pioggia di stelle.
-- Compare solo sulla schermata normale: durante la mira e lo spettacolo aspetta.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local STAY = 3.5
local MOST = 3 -- in coda: oltre, le più vecchie si saltano
local STARS = 22
local AWAY = -0.4 -- dove aspetta, sopra lo schermo

local make, round, text, title = Ui.make, Ui.round, Ui.text, Ui.title

local News = {}
News.onShow = function(_shown: boolean) end
News.save = nil :: Rules.Save?
News.held = false -- la riga in alto è di un messaggio del creatore (Buffs)

-- Una creatura del futuro si nasconde a chi non l'ha ancora raggiunto.
function News.hidden(key: string, mine: boolean): boolean
	local _, era = Rules.parse(key)
	local save = News.save
	return era ~= nil and Rules.isAhead(era) and not mine and not (save ~= nil and Rules.crossed(save))
end

local queue: { Net.News } = {}
local home = false
local shown: Frame?

function News.rain()
	local sky = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8 }, Ui.gui)
	local random = Random.new()
	for _ = 1, STARS do
		local star = Ui.sticker(
			sky,
			"icon_star",
			"⭐",
			random:NextNumber(),
			random:NextNumber(-0.7, -0.15),
			random:NextNumber(0.05, 0.11)
		)
		star.Rotation = random:NextNumber(-60, 60)
		Ui.tween(star, random:NextNumber(1.8, 3.4), Enum.EasingStyle.Sine, {
			Position = star.Position + UDim2.fromScale(random:NextNumber(-0.08, 0.08), 2),
			Rotation = star.Rotation + random:NextNumber(-260, 260),
		})
	end
	task.delay(3.5, sky.Destroy, sky)
end

local function draw(news: Net.News, mine: boolean): Frame
	local color = Color3.fromHex(Rules.color(news.size, news.mark))
	local banner: Frame = make("Frame", {
		Name = "News",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.52, AWAY),
		Size = UDim2.fromScale(0.5, if mine then 0.2 else 0.16),
		BackgroundColor3 = Ui.NIGHT,
		ZIndex = 9,
	}, Ui.gui)
	make("UIAspectRatioConstraint", { AspectRatio = 4.6 }, banner)
	round(banner, 0.2, 3)

	local stand: Frame = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.05, 0.45),
		Size = UDim2.fromScale(1.55, 1.55),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		ZIndex = 3,
	}, banner)
	local _, turn = Ui.icon(stand, `beast:{news.key}`, news.mark, nil, News.hidden(news.key, mine))
	local spinning = RunService.RenderStepped:Connect(function()
		if not Ui.calm() then
			turn()
		end
	end)
	banner.Destroying:Once(function()
		spinning:Disconnect()
	end)

	local x, w = 0.21, 0.76
	text(banner, x, 0.07, w, 0.23).Text = if mine then "YOU FOUND" else `{news.name} found`
	local name = title(banner, x, 0.28, w, 0.4)
	local _, era = Rules.parse(news.key)
	local secret = News.hidden(news.key, mine)
	name.Name, name.Text = "Find", if secret then "???" else string.upper(Rules.creatureName(news.key))
	name.TextColor3 = if mine then Ui.WHITE else color:Lerp(Ui.WHITE, 0.2)
	local words = Rules.title(news.size, news.mark)
	local rare = text(banner, x + 0.35, 0.69, w, 0.25)
	rare.Text = if words == "" and era -- "1 in 1" non direbbe niente
		then if secret then "???" else Config.eras[era].name
		else `{words}  1 in {EconomyMath.formatNumber(math.round(news.rarity))}`
	rare.TextColor3 = if mine then Ui.WHITE else color:Lerp(Ui.WHITE, 0.35)
	rare.Visible = false
	task.delay(0.35, function()
		rare.Visible = true
		Ui.tween(rare, 0.4, Enum.EasingStyle.Back, { Position = UDim2.fromScale(x, 0.69) })
	end)
	if mine and news.isNew then
		local tag = title(banner, 0.86, -0.14, 0.2, 0.42)
		tag.Text, tag.TextColor3, tag.Rotation, tag.ZIndex = "NEW!", Ui.PINK:Lerp(Ui.WHITE, 0.15), 8, 4
	end
	return banner
end

local function step()
	local news = queue[1]
	if shown or News.held or not home or not news then
		return
	end
	table.remove(queue, 1)
	local mine = news.userId == Players.LocalPlayer.UserId
	local banner = draw(news, mine)
	shown = banner
	News.onShow(true)
	Ui.tween(banner, 0.5, Enum.EasingStyle.Back, { Position = UDim2.fromScale(0.52, 0.02 + Ui.topRoom) })
	Ui.letters(banner:FindFirstChild("Find") :: TextLabel, "drop")
	Sound.play("sparkle", if mine then 1.1 else 1.4, if mine then 1 else 0.5)
	if mine and not Ui.calm() then
		News.rain()
	end
	task.delay(STAY, function()
		if shown == banner then
			Ui.tween(banner, 0.35, Enum.EasingStyle.Quad, { Position = UDim2.fromScale(0.52, AWAY) })
			task.wait(0.35)
			if shown == banner then
				shown = nil
				banner:Destroy()
				News.onShow(false)
				step()
			end
		end
	end)
end

function News.show(news: Net.News)
	if news.userId == Players.LocalPlayer.UserId then
		table.insert(queue, 1, news)
	else
		table.insert(queue, news)
	end
	if #queue > MOST then
		table.remove(queue, 2)
	end
	step()
end

function News.setHome(value: boolean)
	home = value
	if not value and shown then
		shown:Destroy()
		shown = nil
		News.onShow(false)
	end
	step()
end

-- Occupa o libera la riga in alto.
function News.hold(on: boolean)
	News.held = on
	News.onShow(on)
	step()
end

function News.busy(): boolean
	return shown ~= nil or News.held
end

return News
