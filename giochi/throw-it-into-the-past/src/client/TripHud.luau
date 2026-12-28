--!strict
-- Le scritte dello spettacolo: epoca, anni e fortuna durante il viaggio, le sfere da prendere al volo,
-- il conto "1 in N" che sale prima del colpo di scena e il nome del reperto.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Parent.Effects)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Net = require(ReplicatedStorage.Shared.Net)
local Odds = require(script.Parent.Odds)
local Overlay = require(script.Parent.Overlay)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local make, round, text, title = Ui.make, Ui.round, Ui.text, Ui.title
local DARK, GOLD, PINK, WHITE = Ui.DARK, Ui.GOLD, Ui.PINK, Ui.WHITE
local RULER_TICKS = 25
local PRAISE = {
	"GOT IT!",
	"TICK-TOCK!",
	"RIGHT ON TIME!",
	"TIMELESS!",
	"CLOCKBREAKER!",
	"TIME MASTER!",
	"ETERNAL!",
	"PERFECT TRIP!",
}
-- Le parole della fortuna, da "1 su `from`" in su
type Tier = { from: number, word: string, color: Color3 }
local TIERS: { Tier } = {
	{ from = 1, word = "", color = WHITE },
	{ from = 10, word = "GOOD TIMES!", color = Color3.fromHex("7CFF6B") },
	{ from = 100, word = "TIME OF YOUR LIFE!", color = Color3.fromHex("FF6FB5") },
	{ from = 1000, word = "ONCE IN A CENTURY!", color = Color3.fromHex("C77DFF") },
	{ from = 10000, word = "ONCE IN A MILLENNIUM!", color = Color3.fromHex("FFC629") },
	{ from = 100000, word = "ONCE IN ALL OF TIME!", color = Color3.fromHex("5CF4FF") },
}

local TripHud = {}
local decoy: Frame?

local function layer(name: string): Frame
	local frame: Frame = make("Frame", { Name = name, BackgroundTransparency = 1, Visible = false }, Ui.gui)
	Ui.screen(frame)
	return frame
end

-- Il viaggio
local trip = layer("Trip")
local eraLabel = title(trip, 0.2, 0.01, 0.6, 0.11)
local track: Frame = make("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.3, 0.135),
	Size = UDim2.fromScale(0.4, 0.034),
}, trip)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0.012, 0),
	HorizontalFlex = Enum.UIFlexAlignment.Fill,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, track)
local fills: { Frame } = {}
for era, info in Config.eras do
	local segment: Frame = make("Frame", {
		LayoutOrder = era,
		Size = UDim2.fromScale(0.1, 1),
		BackgroundColor3 = DARK,
	}, track)
	round(segment, 0.5, 2)
	fills[era] = make("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.fromHex(info.color):Lerp(WHITE, 0.15),
	}, segment)
	round(fills[era], 0.5)
end

-- In basso il righello degli anni: le tacche scorrono, il numero corre
local yearsLabel = title(trip, 0.2, 0.79, 0.6, 0.13)
local ruler: Frame = make("Frame", {
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	Position = UDim2.fromScale(0.14, 0.92),
	Size = UDim2.fromScale(0.72, 0.075),
}, trip)
make("Frame", { BackgroundColor3 = WHITE, Size = UDim2.new(1, 0, 0.08, 0), ZIndex = 2 }, ruler)
local ticks: { Frame } = {}
for index = 1, RULER_TICKS do
	local tall = index % 5 == 1
	ticks[index] = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromScale(if tall then 0.006 else 0.0035, if tall then 1 else 0.55),
		BackgroundColor3 = WHITE,
	}, ruler)
end
local needle: Frame = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0),
	Size = UDim2.fromScale(0.012, 1),
	BackgroundColor3 = GOLD,
	ZIndex = 3,
}, ruler)
round(needle, 0.5, 1.5)

-- In alto a destra la fortuna, che cresce a ogni sfera
local luckCard: Frame = make("Frame", {
	Position = UDim2.fromScale(0.785, 0),
	Size = UDim2.fromScale(0.21, 0.19),
	BackgroundColor3 = WHITE,
}, trip)
round(luckCard, 0.18, 3)
make("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new(Color3.fromHex("3B2A80"), Color3.fromHex("170E38")),
}, luckCard)
local luckIcon: Frame = make("Frame", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.1, 0.5),
	Size = UDim2.fromScale(1.15, 1.15),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
}, luckCard)
Ui.sticker(luckIcon, "icon_luck", "🍀", 0.5, 0.5, 1)
local levelLabel = title(luckCard, 0.3, 0.05, 0.66, 0.34) -- il livello di questo lancio e quante sfere restano
local luckLabel = title(luckCard, 0.30, 0.34, 0.65, 0.51)

local praise = title(trip, 0.3, 0.175, 0.4, 0.13)
praise.Rotation = -4

-- LUCKY, SUPER, JACKPOT: grande, mentre il Portale cambia colore
local omen = layer("Omen")
local omenLabel = title(omen, 0.15, 0.13, 0.7, 0.22)
omenLabel.Rotation = -3

-- Le sfere in vista. Un anello bianco si stringe: quando entra nell'alone verde è il momento di toccare.
local WIDE, TIGHT = 2.3, 0.95 -- l'anello all'inizio e alla fine, in volte la sfera
local GREEN_AT = WIDE + (TIGHT - WIDE) * Config.orb.green[1] -- quanto è largo l'alone
local WAIT = Color3.fromHex("8E86B8") -- l'alone finché non è il momento
type Orb = {
	index: number,
	color: Color3,
	button: TextButton,
	halo: Frame,
	closing: UIScale,
	edge: UIStroke,
	turn: () -> (),
	at: number,
	ripe: boolean,
}
local orbs: { Orb } = {}
local times: { Rules.Orb } = {} -- quelle del viaggio: quando compaiono
local flown: Net.Throw? -- il lancio in viaggio
local nextOrb = 1
local caught, taken = 0, 0 -- quanto valgono e quante sono quelle prese
local clock = 0 -- secondi dall'inizio del viaggio
local level = 1
local baseLuck = 1
local shownEra, shownStage = 0, 0

local function levelColor(index: number): Color3
	return Color3.fromHex(Config.orb.levels[index].color)
end

local pips: { Frame } = {}
for i = 1, Config.orb.levels[#Config.orb.levels].clicks[2] do
	local pip: Frame = make("Frame", { BackgroundColor3 = Ui.GREY, BorderSizePixel = 0, Visible = false }, luckCard)
	round(pip, 0.5)
	pips[i] = pip
end
local function showLuck()
	local value = baseLuck * Rules.orbLuck(level, caught, #times)
	luckLabel.Text = "x" .. (if value >= 1000 then TripHud.commas(value) else tostring(math.round(value * 100) / 100))
	for i, pip in pips do
		pip.Visible = i <= #times and #times >= 2
		if pip.Visible then
			pip.Position = UDim2.fromScale(0.3 + (i - 1) * 0.64 / #times, 0.89)
			pip.Size = UDim2.fromScale(0.59 / #times, 0.068)
		end
	end
	luckLabel.TextColor3 = if taken > 0 then GOLD else WHITE
	levelLabel.Text = if #times == 0 then "LUCK" else `{Config.orb.levels[level].name} {taken}/{#times}`
	levelLabel.TextColor3 = levelColor(level):Lerp(WHITE, 0.25)
end

-- Schegge di luce che schizzano da un punto dello schermo
local function sparks(center: UDim2, color: Color3)
	for index = 1, 12 do
		local angle = index / 12 * math.pi * 2 + math.random()
		local spark: Frame = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = center,
			Size = UDim2.fromScale(0.035, 0.035),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			Rotation = 45,
			BackgroundColor3 = if index % 2 == 0 then WHITE else color,
			ZIndex = 6,
		}, trip)
		local reach = 0.09 + math.random() * 0.08
		Ui.tween(spark, 0.55, Enum.EasingStyle.Quint, {
			Position = center + UDim2.fromScale(math.cos(angle) * reach, math.sin(angle) * reach * 1.9),
			Size = UDim2.fromScale(0, 0),
			Rotation = 225,
		})
		task.delay(0.6, spark.Destroy, spark)
	end
end

local function remove(orb: Orb)
	local at = table.find(orbs, orb)
	if at then
		table.remove(orbs, at)
		orb.button:Destroy()
	end
end

local function catch(orb: Orb)
	if not table.find(orbs, orb) then
		return
	end
	local since = clock - orb.at
	local worth = Rules.orbHit(since)
	local sharp = worth == 1
	Net.Orb:FireServer(orb.index, since)
	sparks(orb.button.Position, if sharp then Ui.GREEN else orb.color)
	remove(orb)
	caught += worth
	taken += 1
	pips[orb.index].BackgroundColor3 = if sharp then Ui.GREEN else GOLD
	showLuck()
	Ui.pop(luckCard, if sharp then 1.4 else 1.15, 0.5)
	local gain = `+{Config.orb.levels[level].luck * 100 * worth}%`
	praise.Text = if #times >= 2 and caught == #times
		then `ALL GREEN! x{Config.orb.perfectSet} LUCK`
		elseif sharp then `{PRAISE[math.min(taken, #PRAISE)]} {gain}`
		else `ALMOST! {gain}`
	praise.TextColor3 = if sharp then Color3.fromHSV((0.13 + taken * 0.13) % 1, 0.75, 1) else WHITE
	praise.Visible = true
	Ui.pop(praise, if sharp then 1.9 else 1.3, 0.35)
	Sound.play(if sharp then "buy" else "tick", 0.9 + taken * 0.09)
	Sound.buzz(if sharp then "hit" else "tap")
	if sharp then
		Sound.play("sparkle", 1 + taken * 0.06, 0.7)
		Overlay.flash(praise.TextColor3, 0.25, 0.25)
		Effects.shake = math.max(Effects.shake, 0.7)
	end
end

local function circle(parent: Instance, size: number, z: number): Frame
	local frame: Frame = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(size, size),
		ZIndex = z,
	}, parent)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame)
	return frame
end

local function spawn(index: number, time: number)
	local gold = times[index].gold
	local color = if gold then GOLD else levelColor(level)
	local side = if index % 2 == 0 then 0.25 else 0.75
	local ball = if gold then 0.3 else 0.27
	local button: TextButton = make("TextButton", {
		Name = `Orb{index}`,
		Text = "",
		AutoButtonColor = false,
		Selectable = false, -- con il controller si prende con A o R2
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(side + math.random(-3, 3) / 100, 0.5 + math.random(-6, 6) / 100),
		Size = UDim2.fromScale(ball * GREEN_AT, ball * GREEN_AT), -- si tocca tutto l'alone
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		ZIndex = 5,
	}, trip)
	local halo = circle(button, 1, 1)
	halo.BackgroundColor3, halo.BackgroundTransparency = WAIT, 0.65
	local face = circle(button, 1 / GREEN_AT, 2)
	face.BackgroundColor3, face.BackgroundTransparency = color, 0.3
	round(face, 0.5, 4)
	local turn = function() end
	if Meshes.models.orb then
		turn = select(2, Ui.icon(face, "orb"))
	end
	local closing = circle(button, 1 / GREEN_AT, 3)
	closing.BackgroundTransparency = 1
	local edge: UIStroke = make("UIStroke", { Thickness = 5, Color = WHITE }, closing)
	local scale: UIScale = make("UIScale", { Scale = WIDE }, closing)
	local tag = title(button, 0, 0.72, 1, 0.24)
	tag.ZIndex = 4
	tag.Text = `+{Config.orb.levels[level].luck * 100}%`
	tag.TextColor3 = GOLD
	Ui.keycap(button, 0.82, 0.18, 0.24, Enum.KeyCode.ButtonA, "E")
	Ui.pop(button, 0.1, 0.3)
	local orb: Orb = {
		index = index,
		color = color,
		button = button,
		halo = halo,
		closing = scale,
		edge = edge,
		turn = turn,
		at = time,
		ripe = false,
	}
	table.insert(orbs, orb)
	button.MouseButton1Down:Connect(function() -- al tocco, non al rilascio: conta il riflesso
		catch(orb)
	end)
	Sound.play("tick", if gold then 2 else 1.5, 1.4)
end

-- Il tasto di tastiera e controller: prende la sfera che sta per sparire.
function TripHud.grab()
	if orbs[1] then
		catch(orbs[1])
	end
end

function TripHud.start(throw: Net.Throw)
	for _, orb in table.clone(orbs) do
		remove(orb)
	end
	flown = throw
	times = Rules.orbs(Rules.show(throw.era, throw.full, nil, nil, throw.clicks), throw.clicks)
	level = Rules.levelOf(throw.clicks)
	nextOrb, caught, taken, baseLuck, shownEra, shownStage = 1, 0, 0, throw.luck, 0, 0
	for _, pip in pips do
		pip.BackgroundColor3 = Ui.GREY
	end
	showLuck()
	luckCard.Visible = true
	praise.Visible = false
	for _, fill in fills do
		fill.Size = UDim2.fromScale(0, 1)
	end
end

-- Il livello del lancio si scopre davanti al Portale, prima delle sfere.
function TripHud.omen(index: number)
	omenLabel.Text = `{Config.orb.levels[index].name}{if index < #Config.orb.levels then " THROW" else ""}!`
	omenLabel.TextColor3 = levelColor(index):Lerp(WHITE, 0.15)
	omen.Visible = true
	Ui.letters(omenLabel, "slam")
	task.delay(1.5, function()
		omen.Visible = false
	end)
end

-- Un passo del viaggio (Trip.Move).
function TripHud.travel(era: number, years: number, changed: boolean, time: number, fraction: number)
	trip.Visible = true
	clock = time
	yearsLabel.Text = TripHud.yearsText(math.floor(years), era)
	-- la tappa: sale con il viaggio, ma nell'ultima epoca non va oltre quella del lancio
	local stage = math.clamp(math.floor(fraction * Config.stages) + 1, 1, Config.stages)
	if flown and flown.era == era then
		stage = math.min(stage, flown.stage)
	end
	local info = Config.eras[era]
	if stage ~= shownStage and era == shownEra and not changed then
		eraLabel.Text = string.upper(Rules.stageName(era, stage))
		Ui.pop(eraLabel, 1.2, 0.25)
		Sound.play("tick", 1 + stage * 0.2, 0.8)
	end
	shownStage = stage
	if changed or era ~= shownEra then
		shownEra = era
		eraLabel.Text = string.upper(Rules.stageName(era, stage))
		eraLabel.TextColor3 = Color3.fromHex(info.color):Lerp(WHITE, 0.3)
		Ui.letters(eraLabel, "unfold")
		for index, fill in fills do
			(fill.Parent :: Frame).Visible = Rules.isAhead(index) == Rules.isAhead(era)
			fill.Size = UDim2.fromScale(if index < era then 1 else 0, 1)
		end
	end
	fills[era].Size = UDim2.fromScale(fraction, 1)
	local run = math.log(math.max(years, 1)) * 3
	for index, tick in ticks do
		tick.Position = UDim2.fromScale(((index - 1 - run) / RULER_TICKS) % 1, 0)
	end
	if times[nextOrb] and time >= times[nextOrb].at then
		spawn(nextOrb, time)
		nextOrb += 1
	end
	for _, orb in table.clone(orbs) do
		local left = 1 - (time - orb.at) / Config.orb.seconds
		if left <= 0 then
			remove(orb)
		else
			orb.closing.Scale = TIGHT + (WIDE - TIGHT) * left
			local ripe = Rules.orbHit(time - orb.at) == 1
			if ripe ~= orb.ripe then
				orb.ripe = ripe
				orb.halo.BackgroundColor3 = if ripe then Ui.GREEN else WAIT
				orb.halo.BackgroundTransparency = if ripe then 0.35 else 0.65
				orb.edge.Color = if ripe then Ui.GREEN else WHITE
				if ripe then
					Ui.pop(orb.button, 1.12, 0.2)
					Sound.play("tick", 2.2, 0.8)
				end
			end
			orb.button.Rotation = math.sin(time * 9 + orb.index) * 6
			orb.turn()
		end
	end
	luckIcon.Rotation = math.sin(time * 5) * 10
end

-- Il punto più lontano: il tempo si riavvolge e si torna a casa, con le sfere d'oro.
function TripHud.rewind()
	praise.Text, praise.TextColor3, praise.Visible = "⏪ REWIND!", GOLD, true
	Ui.pop(praise, 1.9, 0.35)
	task.delay(1.1, function()
		praise.Visible = praise.Visible and praise.Text ~= "⏪ REWIND!"
	end)
end

function TripHud.yearsText(years: number, era: number): string
	return `{if years >= 1e6 then EconomyMath.formatNumber(years) else TripHud.commas(years)} YEARS {Rules.side(era)}`
end

function TripHud.commas(value: number): string
	local digits = string.format("%.0f", value)
	return (string.gsub(string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1,"))), "^,", ""))
end

-- Il palco: prima il conto delle probabilità, poi il reperto
local stage = layer("Stage")
local counter: Odds.Counter?
local tierLabel = title(stage, 0.16, 0.73, 0.68, 0.1)
local nameLabel = title(stage, 0.19, 0.708, 0.62, 0.095)
nameLabel.Name, nameLabel.ZIndex = "Creature", 4
local oddsBelow = title(stage, 0.19, 0.811, 0.35, 0.074)
oddsBelow.Name = "Matter"
local tag: Frame = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.68, 0.848),
	Size = UDim2.fromScale(0.24, 0.063),
	Rotation = -1,
	ZIndex = 5,
}, stage)
round(tag, 0.35, 3)
Ui.gloss(tag, 0.35)
local tagText = text(tag, 0.06, 0.12, 0.88, 0.76)
local gainLabel = title(stage, 0.19, 0.9, 0.62, 0.076)
gainLabel.TextColor3 = Color3.fromHex("7CFF6B")
for _, item in { tierLabel, nameLabel, oddsBelow, tag, gainLabel } do
	make("UIScale", {}, item)
end

-- Gli altri oggetti dello stesso lancio: una colonna di cartoline a destra del protagonista, una dopo l'altra.
local pile: Frame = make("Frame", {
	Name = "Rest",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.fromScale(0.995, 0.685), -- sotto il titolo e il numero, che sul tablet arrivano fino al bordo
	Size = UDim2.fromScale(0.183, 0.57),
	ZIndex = 5,
}, stage)
make("UIAspectRatioConstraint", { AspectRatio = 0.42 }, pile)
make("UIListLayout", {
	Padding = UDim.new(0.02, 0),
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, pile)
local function clearRest()
	for _, card in pile:GetChildren() do
		if card:IsA("GuiObject") then
			card:Destroy()
		end
	end
end
local function quick(parent: Frame, n: number, color: Color3)
	local item = Odds.new(parent, n, color, true)
	local roll = Config.odds[1].roll
	task.spawn(Effects.animate, roll + Config.odds[1].glow, function(_, time: number)
		item.step(time - roll, 1)
	end)
end

local function showRest(throw: Net.Throw)
	clearRest()
	for index, extra in throw.rest or {} do
		task.delay((index - 1) * 0.03, function()
			if flown ~= throw or not stage.Visible then
				return
			end
			local card: Frame = make("Frame", {
				Name = `Rest{index}`,
				LayoutOrder = index,
				Size = UDim2.fromScale(1, 0.235),
			}, pile)
			round(card, 0.14, 3)
			local key = Rules.key(extra.object, Config.eras[throw.era].id)
			Ui.find(card, key, extra.size, extra.mark, 0.46, 0.21)
			local foot: Frame = make("Frame", {
				Position = UDim2.fromScale(0.02, 0.69),
				Size = UDim2.fromScale(0.96, 0.3),
				BackgroundTransparency = 1,
			}, card)
			quick(foot, extra.rarity, Color3.fromHex(Rules.color(extra.size, extra.mark)))
			if extra.isNew then
				local new = title(card, 0.48, 0, 0.5, 0.29)
				new.Text, new.TextColor3, new.Rotation, new.ZIndex = "NEW!", PINK, 8, 4
			end
			Ui.pop(card, 0.1, 0.45)
			Ui.sparks(card, Color3.fromHex(Rules.color(extra.size, extra.mark)))
			Sound.play(if extra.isNew then "found" else "copy", 1 + index * 0.12, 0.7)
			Sound.buzz("tap")
		end)
	end
end

-- Il falso finale: il buio cala sulla scena ferma e una frase si batte a macchina, una lettera a ticchettio.
local veil: Frame = make("Frame", {
	Name = "Veil",
	Size = UDim2.fromScale(3, 3),
	Position = UDim2.fromScale(-1, -1),
	BackgroundColor3 = Color3.fromHex("05030C"),
	BackgroundTransparency = 1,
	ZIndex = 6,
	Visible = false,
}, stage)
local whisper = title(stage, 0.1, 0.44, 0.8, 0.1)
whisper.Font, whisper.ZIndex, whisper.Visible = Enum.Font.SpecialElite, 7, false
local WHISPER = "TIME CHANGED ITS MIND."

local function tierOf(rarity: number): number
	local found = 1
	for index, tier in TIERS do
		if rarity >= tier.from then
			found = index
		end
	end
	return found
end

-- Anche le parole seguono il tempo del palco, così un riavvolgimento non lascia animazioni in corsa.
local reached = 1
local driven, standalone = false, false
function TripHud.count(throw: Net.Throw, progress: number, after: number, remaining: number): number
	driven = true
	if progress >= 0 and veil.Visible then
		veil.Visible, whisper.Visible = false, false
	end
	if throw.full and progress >= 0 and after < 0 then
		local tier = tierOf(throw.rarity ^ math.min(progress / 0.92, 1) ^ 0.85)
		if tier > reached then
			reached = tier
			tierLabel.Text = TIERS[tier].word
			tierLabel.TextColor3 = TIERS[tier].color
			tierLabel.Visible = true
			Ui.pop(tierLabel, 0.7, 0.35)
		end
	end
	return if counter then counter.step(after, remaining) else 0
end

-- `twist`: prima c'è un falso finale, la fortuna sale solo dopo.
function TripHud.arrive(throw: Net.Throw, seconds: number, twist: boolean)
	trip.Visible = false
	for _, orb in table.clone(orbs) do
		remove(orb)
	end
	nameLabel.Visible, tag.Visible, gainLabel.Visible, tierLabel.Visible = false, false, false, false
	if counter then
		counter.root:Destroy()
	end
	local current = Odds.new(stage, throw.rarity, Color3.fromHex(Rules.color(throw.size, throw.mark)))
	counter = current
	reached, oddsBelow.Visible = 1, false
	stage.Visible = true
	clearRest()
	veil.Visible, whisper.Visible = false, false
	driven, standalone = false, false
	if not twist then
		-- L'anteprima del solo cartellino non ha la cinepresa a darle il tempo.
		task.defer(function()
			if not driven and counter == current then
				standalone = true
				Effects.animate(seconds, function(progress, time)
					if counter == current and not tag.Visible then
						TripHud.count(throw, progress, time - seconds, 1)
					end
				end)
			end
		end)
	end
end

function TripHud.twist(throw: Net.Throw, phase: "card" | "stop" | "back")
	local T = Config.show.twist
	if phase == "card" then -- il cartellino di una creatura qualunque
		nameLabel.Text = string.upper(Rules.creatureName(Rules.key(throw.object, Config.eras[throw.era].id)))
		nameLabel.TextColor3 = WHITE
		oddsBelow.Text, oddsBelow.TextColor3 = "ORDINARY", WHITE
		decoy = make("Frame", {
			Position = UDim2.fromScale(0.56, 0.81),
			Size = UDim2.fromScale(0.17, 0.076),
			BackgroundTransparency = 1,
		}, stage)
		quick(decoy :: Frame, Rules.rarity(1, 1), WHITE)
		nameLabel.Visible = true
		oddsBelow.Visible = true
		Ui.letters(nameLabel, "drop")
	elseif phase == "stop" then
		veil.BackgroundTransparency, veil.Visible = 1, true
		TweenService:Create(veil, TweenInfo.new(0.3, Enum.EasingStyle.Quint), { BackgroundTransparency = 0.2 }):Play()
		whisper.Text, whisper.MaxVisibleGraphemes, whisper.Visible = WHISPER, 0, true
		task.spawn(function()
			local typed = 0
			Effects.animate(T.back - T.stop, function(progress)
				local want = math.floor(math.clamp((progress - 0.12) / 0.55, 0, 1) * #WHISPER)
				if want > typed then
					typed = want
					whisper.MaxVisibleGraphemes = typed
					Sound.play("tick", 1.6, 0.35)
				end
			end)
		end)
	else -- tutto torna indietro: la frase si cancella, il cartellino sparisce, il buio si apre
		nameLabel.Visible = false
		oddsBelow.Visible = false
		if decoy then
			decoy:Destroy()
			decoy = nil
		end
		TweenService
			:Create(veil, TweenInfo.new(T.length - T.back, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 })
			:Play()
		task.spawn(function()
			Effects.animate(T.length - T.back, function(progress)
				whisper.MaxVisibleGraphemes = math.floor(#WHISPER * (1 - math.min(progress * 1.6, 1)))
			end)
			veil.Visible, whisper.Visible = false, false
		end)
	end
end

-- Il colpo di scena: nome, "1 in N" e cosa ci si guadagna. `old` è il reperto com'era prima del lancio.
function TripHud.reveal(throw: Net.Throw, old: Rules.Find?)
	local key = Rules.key(throw.object, Config.eras[throw.era].id)
	local rare = Rules.title(throw.size, throw.mark)
	local color = Color3.fromHex(Rules.color(throw.size, throw.mark))
	if counter and (not driven or standalone) then
		local current = counter
		task.spawn(Effects.animate, Config.odds[Rules.grade(math.round(throw.rarity))].glow, function(_, time)
			current.step(time, 1)
		end)
	end
	tierLabel.Visible = false
	tagText.Text = if throw.starter
		then "STARTER GIFT"
		elseif throw.isNew then "NEW DISCOVERY!"
		elseif math.round(throw.rarity) >= Config.show.rare then "RARE!"
		else `COPY x{throw.copies}`
	tag.BackgroundColor3 = if throw.isNew then PINK elseif throw.full then color:Lerp(DARK, 0.25) else Ui.BLUE
	nameLabel.Text = string.upper(if throw.full then Rules.creatureName(key) else Meshes.names[key])
	nameLabel.TextColor3 = color:Lerp(WHITE, 0.25)
	oddsBelow.Text = if rare == "" then Rules.stageName(throw.era, throw.stage) else rare
	oddsBelow.TextColor3 = color
	local gain = if old
		then math.max(Config.sizes[throw.size].income / Config.sizes[old.size].income, 1) * math.max(
			Config.marks[throw.mark].income / Config.marks[old.mark].income,
			1
		)
		else 1
	gainLabel.Text = if throw.starter
		then `BIG CRYSTAL+  •  x{Config.sizes[throw.size].income * Config.marks[throw.mark].income} BASE CASH`
		elseif throw.isNew then `+{Config.discoveryBonus * 100}% cash forever`
		elseif gain > 1 then `UPGRADE! This find now earns x{EconomyMath.formatNumber(gain)}`
		else `+{Config.copyBonus * 100}% for this find`
	nameLabel.Visible, tag.Visible, gainLabel.Visible = true, true, true
	oddsBelow.Visible = true
	Ui.pop(nameLabel, 0.5, 0.36)
	Ui.pop(oddsBelow, 0.6, 0.4)
	Ui.pop(tag, 0.1, 0.7)
	Ui.pop(gainLabel, 0.2, 0.8)
	showRest(throw)
end

function TripHud.hide()
	trip.Visible, stage.Visible = false, false
	if counter then
		counter.root:Destroy()
		counter = nil
	end
	if decoy then
		decoy:Destroy()
		decoy = nil
	end
	clearRest()
	flown = nil
end

return TripHud
