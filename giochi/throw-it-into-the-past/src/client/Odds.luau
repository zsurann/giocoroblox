--!strict
-- Il quadrante sopra la schiusa. Due facce per rullo, riusate anche quando cambiano le migliaia.

local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Alive = require(script.Parent.Alive)
local Config = require(ReplicatedStorage.Shared.Config)
local Forge = require(script.Parent.OddsWorld)
local Kit = require(script.Parent.StageKit)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local make, scale = Ui.make, UDim2.fromScale
local span, smooth, hex = Kit.span, Kit.smooth, Kit.hex
local CENTER = Vector2.new(0.5, 0.5)
local INK, LIGHT = hex("100929"), hex("FFF1BC")
local Odds = {}

local language = string.lower(string.sub(LocalizationService.RobloxLocaleId, 1, 2))
local separator = if string.find(" it de es pt nl tr id vi da el ro ", " " .. language .. " ", 1, true)
	then "."
	elseif string.find(" fr ru pl sv fi no cs hu uk ", " " .. language .. " ", 1, true) then " "
	elseif language == "ar" then "٬"
	else ","

local function panel(parent: Instance, name: string, z: number): Frame
	return make("Frame", {
		Name = name,
		AnchorPoint = CENTER,
		Position = scale(0.5, 0.5),
		Size = scale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = z,
	}, parent)
end

local function face(cell: Frame): TextLabel
	local label = Ui.text(cell, 0, 0, 1, 1)
	label.AutoLocalize = false
	label.Font = Enum.Font.LuckiestGuy
	return label
end

local function reel(parent: Frame, index: number, bare: boolean)
	local cell = panel(parent, `Reel{index}`, 3)
	cell.BackgroundColor3 = hex("34245F")
	cell.BackgroundTransparency = if bare then 1 else 0.54
	Ui.round(cell, 0.16)
	cell.ClipsDescendants = true
	local front, back = face(cell), face(cell)
	if bare then
		for _, label in { front, back } do
			Ui.thickness(label:FindFirstChildOfClass("UIStroke") :: UIStroke, 3.2)
		end
	end
	front.Name, back.Name = "Front", "Back"
	local glass = Ui.ramp(front)
	return { cell = cell, front = front, back = back, glass = glass, comma = nil :: TextLabel? }
end

-- La corona riusa le stesse stelle per il bordo, la costellazione e lo sbuffo all'urto.
local function crown(root: Frame, grade: number, matter: Color3, quiet: boolean)
	local halo = panel(root, "Ring", 1)
	Ui.round(halo, 0.5)
	local edge: UIStroke = make("UIStroke", { Transparency = 1 }, halo)
	Ui.thickness(edge, 2)
	local blade = panel(root, "Cut", 5)
	blade.Size = scale(0.007, 1.06)
	blade.BackgroundColor3 = LIGHT
	local sparks: { Frame }, links: { Frame } = {}, {}
	for index = 1, if quiet then 4 elseif grade < 3 then 6 else Kit.many(26) do
		local point = panel(root, "Grain", 4)
		point.SizeConstraint = Enum.SizeConstraint.RelativeYY
		point.Rotation = 45
		sparks[index] = point
		if grade >= 5 and index % 2 == 0 then
			links[index] = panel(root, "Link", 3)
		end
	end
	return function(time: number, reached: number, color: Color3, since: number, shine: number)
		local wave = span(since, 0, 0.46)
		halo.Visible = reached >= 2 and wave < 1
		halo.Size = scale(1 + wave * 0.25, 1 + wave * 0.65)
		edge.Color, edge.Transparency = color, wave
		blade.Visible = grade >= 5 and shine > 0 and shine < 1
		blade.Position = scale(shine, 0.5)
		blade.BackgroundTransparency = 0.32
		local aspect = root.AbsoluteSize.X / math.max(root.AbsoluteSize.Y, 1)
		local burst = span(time, 0, if grade == 1 then 0.28 else 0.7)
		local last = Vector2.zero
		for index, point in sparks do
			local angle = index / #sparks * Kit.TURN + (if quiet then 0 else time * 0.6)
			local dust = index % 2 == 1
			local out = if dust then 1 - (1 - burst) ^ 3 else 0
			local x = 0.5 + math.cos(angle) * (0.51 + out * 0.18)
			local y = 0.5 + math.sin(angle) * (0.56 + out * 0.33)
			if dust and grade >= 4 then
				y = 0.96 - 0.45 * math.sin(math.pi * burst) * Kit.hash(index) + burst * 0.35
			end
			local size = if dust then 0.12 * (1 - burst) else 0.05 + 0.025 * math.sin(angle * 4)
			point.Visible = if dust then time >= 0 and burst < 1 else reached >= 3
			point.Size, point.Position = scale(size, size), scale(x, y)
			point.BackgroundColor3 = if dust then matter else LIGHT
			point.BackgroundTransparency = if dust then burst else 0.1
			local link = links[index]
			if link then
				local here = Vector2.new(x, y)
				link.Visible = reached >= 5 and index > 2
				local delta = (here - last) * Vector2.new(aspect, 1)
				link.Size = scale(delta.Magnitude / math.max(aspect, 0.1), 0.018)
				link.Position = scale((last.X + x) / 2, (last.Y + y) / 2)
				link.Rotation = math.deg(math.atan2(delta.Y, delta.X))
				link.BackgroundColor3, link.BackgroundTransparency = color, 0.25
				last = here
			end
		end
	end
end

-- Il testo tradotto può mettere la probabilità anche prima di "1".
local prefix, suffix = string.match(Ui.translate("1 IN 987654"), "^(.-)987654(.-)$")
local left, right = "BASE · " .. (prefix or "1 IN "), suffix or ""

export type Counter = { root: Frame, step: (number, number) -> number }

function Odds.new(parent: GuiObject, rarity: number, matter: Color3, quick: boolean?): Counter
	local n = math.max(1, math.round(rarity))
	local grade = if quick then 1 else Rules.grade(n)
	local timing = Config.odds[grade]
	local quiet = Ui.calm() or Alive.light
	local root = panel(parent, "Odds", 4)
	root.Visible = false
	local bare = grade >= 4
	local forge = grade >= 6 and not quiet
	local milestone = grade == 6 or grade == 9
	local dial = panel(root, "Dial", 2)
	if not bare then
		dial.BackgroundTransparency, dial.BackgroundColor3 = 0.12, INK
		Ui.round(dial, 0.22)
		Ui.rim(dial)
	end
	local before, behind = Ui.title(dial, 0, 0.18, 1, 0.64), Ui.title(dial, 0, 0.18, 1, 0.64)
	before.Text, behind.Text = left, right
	before.AutoLocalize, behind.AutoLocalize = false, false
	before.Visible, behind.Visible = left ~= "", right ~= ""
	before.TextColor3, behind.TextColor3 = LIGHT, LIGHT
	local a, b = (utf8.len(left) or 0) * 0.58, (utf8.len(right) or 0) * 0.58
	local reels = {}
	for index = 1, #string.format("%.0f", n) do
		local item = reel(dial, index, bare)
		if index > 1 and (index - 1) % 3 == 0 then
			local comma = Ui.text(dial, 0, 0.43, 1, 0.46)
			comma.Name, comma.Text, comma.AutoLocalize = "Separator", separator, false
			item.comma = comma
		end
		reels[index] = item
	end
	local title = Ui.title(root, 0, 0, 1, 1)
	title.Name, title.AnchorPoint = "Milestone", CENTER
	title.Position = scale(0.5, 0.069)
	title.Visible = false
	title.Text = if grade == 9 then "ONE IN A BILLION" else "ONE IN A MILLION"
	title.TextColor3 = Ui.GOLD
	local decorate = if quick then nil else crown(dial, grade, matter, quiet)
	local reached, beat, struck = 1, -math.huge, false
	local pushAt = -math.huge
	local color = hex(Config.odds[1].color)
	local sand = ColorSequence.new(LIGHT, color)
	local function step(time: number, leftToGo: number): number
		if time < -timing.roll or not root.Parent then
			return 0
		end
		local elapsed = math.max(0, timing.roll + time)
		local progress = if time < 0 then math.min(elapsed / timing.roll, 1 - 1e-9) else 1
		local count, turn = Rules.counter(n, grade, progress)
		local level = if quick then 1 else Rules.grade(count)
		if level > reached or time >= 0 and not struck then
			if level > reached then
				pushAt = time
			end
			reached, beat = level, time
			color = hex(Config.odds[level].color)
			sand = ColorSequence.new({
				ColorSequenceKeypoint.new(0, color:Lerp(LIGHT, 0.35)),
				ColorSequenceKeypoint.new(0.46, color),
				ColorSequenceKeypoint.new(0.5, LIGHT),
				ColorSequenceKeypoint.new(0.54, color),
				ColorSequenceKeypoint.new(1, color:Lerp(Ui.PINK, 0.3)),
			})
			if not quick then
				Sound.play(if level == 1 then "tick" else "bell", 0.8 + level * 0.15, 0.65)
				Sound.buzz(if level >= 5 then "hit" else "tap")
				if time >= 0 and grade >= 4 then
					Sound.play("slam", 0.68 + grade * 0.055, 0.65)
				end
			end
			struck = time >= 0
		end
		local digits = string.format("%.0f", count)
		local width = a + b + #digits + math.floor((#digits - 1) / 3) * 0.43 + 0.56
		local leave = if quick then 0 else smooth(span(0.3 - leftToGo, 0, 0.3))
		local since = math.max(time, 0)
		local settle = math.max(0, since - 0.055)
		local hit = if quiet or time < 0 then 0 else math.exp(-7 * settle) * math.cos(settle * 15)
		-- Il quadrante cede il posto alle cifre sul palco e torna in piccolo prima del saluto.
		local flight = if forge then smooth(span(time, 0.12, Forge.take)) else 0
		local returning = forge and time >= Forge.take and leftToGo <= Forge.tail
		dial.Visible = not forge or time < Forge.take or returning
		local h = if quick then 1 elseif returning then 0.078 else 0.07 + 0.01125 * (level - 1)
		local aspect = parent.AbsoluteSize.X / math.max(parent.AbsoluteSize.Y, 1)
		local w = if quick then 1 else math.min(0.8, width * h * 0.76 / math.max(aspect, 1))
		local size = (1 - 0.96 * leave)
			* (if returning then 0.7 + 0.3 * smooth(span(Forge.tail - leftToGo, 0, 0.18)) else 1 - 0.38 * flight)
		local y = if milestone then 0.135 + 0.093 * (if quiet then 1 else smooth(span(time, -0.24, 0))) else 0.135
		dial.Size = scale(w * size, h * size * (1 - 0.02 * hit))
		dial.Position = if quick
			then scale(0.5, 0.5)
			else scale(0.5 - 0.44 * leave, y + (Forge.center - y) * flight - 0.035 * leave)
		root.Visible = quick or leftToGo > 0.16
		before.Position, before.Size = scale(0.22 / width, 0.18), scale(a / width, 0.64)
		behind.Position, behind.Size = scale(1 - (b + 0.22) / width, 0.18), scale(b / width, 0.64)
		title.Visible = time >= 0 and leftToGo > 0.35 and milestone
		local slam = if quiet then 1 else 1 + hit * 0.065
		title.Size = scale(0.86 * slam, 0.116 * slam)
		local shine = smooth(span(time, 0.04, math.min(timing.glow, 1.15)))
		local fill = smooth(span(time, 0, if forge then Forge.take else 0.65))
		local x = width - b - 0.28
		for index, item in reels do
			local cell, front, back = item.cell, item.front, item.back
			cell.Visible = index <= #digits
			local comma = item.comma
			if comma then
				comma.Visible = cell.Visible
				x -= 0.43
				comma.Size, comma.Position = scale(0.43 / width, 0.46), scale(x / width, 0.43)
			end
			if not cell.Visible then
				continue
			end
			x -= 1
			local at = (x + 0.5) / width
			local drop = if grade >= 4 and not quiet then span(time, -0.7 + at * 0.48, -0.48 + at * 0.48) else 0
			cell.Size = scale(0.94 / width, if bare then 1 else 0.94)
			cell.Position = scale(at, 0.5 - 0.31 * math.sin(math.pi * drop ^ 2))
			local digit = string.sub(digits, -index, -index)
			-- Al cambio di faccia la cifra in arrivo prende il posto di quella in uscita.
			local phase = smooth(span(turn, 0.1 + at * 0.15, 0.86 + at * 0.09))
			local roll = if quiet or elapsed < 0.04 then 0 elseif phase < 0.5 then phase else phase - 1
			front.Text, front.Position = digit, scale(0, -roll)
			back.Visible = roll ~= 0
			if roll ~= 0 then
				local direction = if roll > 0 then 1 else -1
				local other = ((tonumber(digit) or 0) + direction) % 10
				back.Text = if count == 1 and n <= 2 then "1" else tostring(other)
				back.Position = scale(0, direction - roll)
			end
			local gleam = math.max(0, 1 - math.abs(shine * 1.4 - 0.2 - at) * 5)
			item.glass.Enabled = reached >= 3 and time >= 0
			item.glass.Color = sand
			item.glass.Offset = Vector2.new(0, 0.5 - fill + gleam * 0.43)
			front.TextColor3 = if item.glass.Enabled
				then Ui.WHITE
				else color:Lerp(if grade == 1 then Ui.GOLD else LIGHT, gleam)
			back.TextColor3 = color
		end
		if decorate then
			decorate(
				if grade >= 8 and time < 0
					then (math.floor(progress * grade) + turn) / grade * timing.roll - timing.roll
					else time,
				reached,
				color,
				time - beat,
				shine
			)
		end
		return if quiet or reached < 2 then 0 else (reached - 1 - math.exp(-10 * (time - pushAt))) * (1 - shine)
	end
	return { root = root, step = step }
end

return Odds
