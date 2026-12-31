--!strict
-- Nome, rarità ed etichetta del pet in 3D: arrivano con la nascita, una lettera alla volta, e se ne vanno con l'uscita.
-- Tutti i pezzi appartengono al palco, creati una volta e riusati.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Kit = require(script.Parent.StageKit)
local Letters = require(ReplicatedStorage.Shared.Letters)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Net = require(ReplicatedStorage.Shared.Net)
local Pieces = require(ReplicatedStorage.Shared.ScenePieces)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local hex, span, smooth, back = Kit.hex, Kit.span, Kit.smooth, Kit.back
local put, piece = Kit.put, Kit.piece
local TURN = Kit.TURN
local CREAM, GOLD, ROSE, INK = hex("FFF1B8"), hex("FFC21E"), hex("FF3D81"), hex("22103A")

local ORANGE, COBALT, MINT = hex("FF7A1E"), hex("5F7CFF"), hex("4DFFEA")
local SPACE, KERN = 0.32, 0.06 -- in altezze di maiuscola
local ROW = 0.56 -- rarità ed etichetta, rispetto al nome
local FLOOR = 0.892 -- sopra la fascia nera in basso (Overlay.bars)
local FONT = Enum.Font.SourceSansBold

-- Una variante per fascia, sempre più grande e ricca. `tall`: maiuscola in frazione dello schermo.
type Style = { tall: number, gap: number, rise: number, wave: number, shine: number, stars: number, color: Color3? }
local STYLES: { Style } = {
	{ tall = 0.052, gap = 0.028, rise = 0.9, wave = 0.025, shine = 0, stars = 0, color = hex("FFD84A") }, -- comune
	{ tall = 0.056, gap = 0.034, rise = 1.4, wave = 0.04, shine = 0.5, stars = 0 }, -- ambra, cristallo, taglie
	{ tall = 0.06, gap = 0.04, rise = 1.8, wave = 0.055, shine = 0.6, stars = 4 }, -- cosmico
	{ tall = 0.064, gap = 0.044, rise = 2.2, wave = 0.065, shine = 0.7, stars = 8 }, -- paradosso
	{ tall = 0.066, gap = 0.05, rise = 0, wave = 0.075, shine = 0.85, stars = 12, color = GOLD }, -- eclissi e miliardo
}

local Sign = {}

function Sign.tier(throw: Net.Throw, grade: number): number
	if throw.mark >= 6 or grade >= 9 then
		return 5
	elseif throw.mark >= 4 then
		return throw.mark - 1
	end
	return if throw.mark > 1 or throw.size > 1 or grade >= 4 then 2 else 1
end

-- Le tre scritte, nella lingua di chi gioca.
function Sign.words(throw: Net.Throw): (string, string, string)
	local key = Rules.key(throw.object, Config.eras[throw.era].id)
	local rare = Rules.title(throw.size, throw.mark)
	local tag = if throw.starter
		then "STARTER GIFT"
		elseif throw.isNew then "NEW DISCOVERY!"
		elseif math.round(throw.rarity) >= Config.show.rare then "RARE!"
		else `COPY x{throw.copies}`
	local name: string
	if throw.full then
		local object = assert((Rules.parse(key)))
		-- La tabella traduce separatamente il parametro di "{1} RAVEN".
		name = Ui.translate(string.upper(Config.objects[object].name))
			.. " "
			.. string.upper(Config.pals[throw.era].species)
	else
		name = string.upper(Meshes.names[key])
	end
	return Ui.translate(name),
		Ui.translate(if rare == "" then Rules.stageName(throw.era, throw.stage) else rare),
		Ui.translate(tag)
end

-- Una lettera (o una parola intera in font): `x` è il centro dall'inizio della riga, in altezze di maiuscola.
type Glyph = { x: number, place: (CFrame, Vector3, Color3) -> (), hide: () -> () }
type Line = { list: { Glyph }, width: number }

-- I pezzi che compongono il testo; nil se anche un solo carattere manca o l'alfabeto non è ancora caricato.
local function split(words: string): { { string } }?
	if Pieces.groups.letter == 0 then
		return nil
	end
	local folder = ReplicatedStorage:FindFirstChild("Meshes")
	if not folder then
		return nil
	end
	local out: { { string } } = {}
	for _, code in utf8.codes(words) do
		local ch = utf8.char(code)
		local parts = if ch == " " then "" else Letters[ch]
		if not parts then
			return nil
		end
		local names = string.split(parts, " ")
		for _, name in names do
			if name ~= "" and not folder:FindFirstChild(name .. "_1") then
				return nil
			end
		end
		table.insert(out, names)
	end
	return out
end

local function composed(scene: Kit.Stage, chars: { { string } }, kind: string): Line
	local list: { Glyph } = {}
	local width = 0
	for _, parts in chars do
		if parts[1] == "" then
			width += SPACE
			continue
		end
		local wide = Pieces.pieces[parts[1]].size[1]
		local items: { { prop: Kit.Prop, dx: number, dy: number } } = {}
		local high = 0
		for index, name in parts do
			local prop = piece(scene, name)
			prop.parts[1]:SetAttribute("Letter", kind)
			local data = Pieces.pieces[name]
			local dx, dy = 0, 0
			if index > 1 then
				if name == "m031B" then -- il corno sta a destra
					dx = wide * 0.3
				elseif name == "m0328" then
					dx = wide * 0.2
				end
				if data.center[2] > 0.5 then -- i segni sopra si impilano
					dy, high = high, high + 0.27
				end
			end
			table.insert(items, { prop = prop, dx = dx, dy = dy })
		end
		table.insert(list, {
			x = width + wide / 2,
			place = function(frame: CFrame, scale: Vector3, color: Color3)
				for _, item in items do
					item.prop.parts[1].Color = color
					put(item.prop, frame * CFrame.new(item.dx * scale.X, item.dy * scale.Y, 0), scale)
				end
			end,
			hide = function()
				for _, item in items do
					Kit.hide(item.prop)
				end
			end,
		})
		width += wide + KERN
	end
	return { list = list, width = math.max(width - KERN, 0.1) }
end

-- Le scritture che non si compongono a lettere: la parola intera col font di sistema, a strati di profondità.
local function layered(scene: Kit.Stage, words: string, kind: string): Line
	local measure = TextService:GetTextSize(words, 100, FONT, Vector2.new(1e5, 1e5))
	local width = math.max(measure.X / 100, 0.5) * 1.45 -- il corpo è 1,45 volte la maiuscola
	local layers: { { part: Part, label: TextLabel, depth: number, shade: number } } = {}
	for index, shade in { 0, 0.45, 0.65, 1 } do
		local part = Instance.new("Part")
		part.Name, part.Anchored, part.Transparency, part.CastShadow = `Word{index}`, true, 1, false
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part:SetAttribute("Letter", kind)
		part.CFrame = scene.origin * CFrame.new(0, 900, 0)
		local surface = Instance.new("SurfaceGui")
		surface.Face = Enum.NormalId.Back -- la faccia verso la camera
		surface.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		surface.CanvasSize = Vector2.new(measure.X + 24, 140)
		surface.LightInfluence = 0
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency, label.Size = 1, UDim2.fromScale(1, 1)
		label.AutoLocalize = false
		label.Font, label.TextSize, label.Text = FONT, 100, words
		local stroke = Instance.new("UIStroke")
		stroke.Color, stroke.Thickness = INK, if index == 1 then 10 else 2
		stroke.Parent = label
		label.Parent = surface
		surface.Parent = part
		part.Parent = scene.root
		table.insert(layers, { part = part, label = label, depth = (index - 4) * 0.06, shade = shade })
	end
	local glyph: Glyph = {
		x = width / 2,
		place = function(frame: CFrame, scale: Vector3, color: Color3)
			for _, layer in layers do
				layer.label.TextColor3 = INK:Lerp(color, layer.shade)
				layer.label.TextTransparency, layer.label.Visible = 0, true
				layer.part.Size =
					Vector3.new(math.max((width + 0.3) * scale.X, 0.01), math.max(2.03 * scale.Y, 0.01), 0.05)
				layer.part.CFrame = scene.origin * frame * CFrame.new(0, 0.5 * scale.Y, layer.depth * scale.Y)
			end
		end,
		hide = function()
			for _, layer in layers do
				layer.label.Visible = false
			end
		end,
	}
	glyph.hide()
	return { list = { glyph }, width = width }
end

local function line(scene: Kit.Stage, words: string, kind: string): Line
	local chars = split(words)
	return if chars then composed(scene, chars, kind) else layered(scene, words, kind)
end

-- Due righe allo spazio più vicino a metà.
local function halves(words: string): (string, string?)
	local best: number? = nil
	local at = string.find(words, " ", 1, true)
	while at do
		if not best or math.abs(at - #words / 2) < math.abs(best - #words / 2) then
			best = at
		end
		at = string.find(words, " ", at + 1, true)
	end
	if not best then
		return words, nil
	end
	return string.sub(words, 1, best - 1), string.sub(words, best + 1)
end

function Sign.prepare(scene: Kit.Stage, grade: number, throw: Net.Throw, quiet: boolean): (number, number, number) -> ()
	Builder.warmScene("letter")
	local tier = Sign.tier(throw, grade)
	local style = STYLES[tier]
	local color = style.color
		or (if throw.size == 1 and throw.mark == 1 then hex("3FD3FF") else hex(Rules.color(throw.size, throw.mark)))
	-- Nel mondo del Paradosso il pavimento è fucsia. Il cartello riprende le due metà dell'orologio.
	local rareColor = if tier == 4
		then MINT
		elseif throw.size == 1 and throw.mark == 1 then hex("8CE8FF")
		else hex(Rules.color(throw.size, throw.mark))
	local tagColor = if tier == 4
		then hex("6123DF")
		elseif throw.isNew then ROSE
		elseif tier >= 3 then hex("8A3DFF")
		else hex("2F8CFF")
	local name, rare, tag = Sign.words(throw)
	scene.root:SetAttribute("NameText", name)
	scene.root:SetAttribute("RarityText", rare)
	scene.root:SetAttribute("TagText", tag)

	local camera = assert(workspace.CurrentCamera)
	local room = math.min(0.56 * Ui.gui.AbsoluteSize.X / math.max(Ui.gui.AbsoluteSize.Y, 1), 1.5)
	local rows: { Line } = {}
	local chars = split(name)
	local width = 0
	if chars then
		for _, parts in chars do
			width += if parts[1] == "" then SPACE else Pieces.pieces[parts[1]].size[1] + KERN
		end
	else
		width = TextService:GetTextSize(name, 100, FONT, Vector2.new(1e5, 1e5)).X * 0.0145
	end
	local firstRow, secondRow = halves(name)
	if secondRow and width * style.tall * 0.75 > room then
		local makeLine = if chars then line else layered
		rows = { makeLine(scene, firstRow, "name"), makeLine(scene, secondRow, "name") }
	else
		rows = { if chars then composed(scene, chars, "name") else layered(scene, name, "name") }
	end
	local words, label = line(scene, rare, "rarity"), line(scene, tag, "tag")
	local plate = piece(scene, "plate")
	plate.parts[1]:SetAttribute("Letter", "plate")
	local stars = Kit.swarm(scene, if quiet then 0 else style.stars, "star", { GOLD, color, CREAM }, "Neon")
	local speed = if throw.full then 1 else 3.8
	local longest = 0
	for _, row in rows do
		longest = math.max(longest, row.width)
	end
	local total = 0
	for _, row in rows do
		total += #row.list
	end
	local gap = if quiet then 0 else math.min(style.gap, 0.34 / math.max(total, #words.list * 0.6, 1))
	local landed, slammed = 0, false

	return function(after: number, remaining: number, tape: number)
		if after < 0 then
			return
		end
		after *= speed
		remaining *= speed
		local lens = scene.origin:ToObjectSpace(camera.CFrame)
		local distance = math.max(lens.Position.Magnitude * 0.45, 5) -- davanti a pet e piedistallo
		local height = 2 * distance * math.tan(math.rad(camera.FieldOfView) / 2)
		local safe = math.clamp(Ui.gui.AbsoluteSize.Y / camera.ViewportSize.Y, 0.5, 1)
		room = math.min(0.56 * Ui.gui.AbsoluteSize.X / (safe * camera.ViewportSize.Y), 1.5)
		-- frazioni dell'area sicura, dal basso in alto
		local tall = style.tall * (if rows[2] then 0.61 else 1)
		tall = math.min(tall, room / longest)
		local small = style.tall * ROW
		local plank = label.width + 1.2 -- la targa, in maiuscole piccole
		local foot = words.width + plank + 0.6
		small = math.min(small, room / foot)

		-- `x` in frazioni d'altezza dal centro, `y` la linea di base in frazioni dall'alto
		local function at(x: number, y: number, z: number): CFrame
			return lens * CFrame.new(x * safe * height, (0.5 - (1 - safe) - safe * y) * height, z - distance)
		end
		local leaveAll = span(remaining, 0, 0.45)
		local order = 0
		local lead = if quiet then 0 else 0.015

		-- ogni lettera: quanto è arrivata, quanto se n'è andata
		local function write(
			row: Line,
			size: number,
			left: number,
			base: number,
			tint: (number) -> Color3,
			start: number,
			step: number,
			main: boolean
		)
			for index, glyph in row.list do
				local since = after - start - (index - 1) * step
				if since < 0 then
					glyph.hide()
					continue
				end
				if main then
					order += 1
					if not quiet and since >= (if tier == 5 then 0.42 else 0.22) and order > landed then
						landed = order
						if (order - 1) % math.ceil(total / 4) == 0 then
							Sound.play("pop", 0.9 + 0.6 * order / total, 0.35)
						end
					end
				end
				local share = (glyph.x / row.width)
				local x = left + glyph.x * size
				-- se ne vanno a onda da sinistra: un saltino e giù
				local go = if quiet then leaveAll else span(leaveAll, (1 - share) * 0.45, (1 - share) * 0.45 + 0.55)
				local come = if quiet then smooth(span(since, 0, 0.25)) else back(span(since, 0, 0.28))
				local drop, squash, spin, y = 0, 0, 0, base
				if not quiet then
					local fall = span(since, 0, 0.22)
					-- La parte centrale atterra da più vicino, lasciando libero il muso.
					local lift = if main then math.min(1, 0.14 + math.abs(x) * 2.4) else 0.22
					drop = (1 - fall * fall) * style.rise * lift
					local hit = since - 0.22
					squash = if hit < 0 then -0.15 * (1 - fall) else math.exp(-9 * hit) * math.cos(hit * 22) * 0.34
					drop += math.sin(go * math.pi) * 0.3 - (1 - go) ^ 2 * 1.2
					drop += math.sin(tape * 3.2 - share * 5) * style.wave * smooth(span(since, 0.4, 0.9))
					if tier >= 4 then
						spin = (1 - smooth(span(since, 0, 0.3))) * TURN
					end
					if tier == 5 and main then -- schizzano fuori dalla capsula, al centro, e atterrano al loro posto
						local fly = smooth(span(since, 0, 0.42))
						x *= math.sqrt(fly)
						y = 0.56 + (base - 0.56) * fly
						drop = math.sin(fly * math.pi) * 0.62 + math.min(drop, 0)
						drop += math.sin(tape * 3.2 - share * 5) * style.wave * fly
						squash = if since < 0.42
							then 0
							else math.exp(-9 * (since - 0.42)) * math.cos((since - 0.42) * 22) * 0.34
					end
				end
				local shine = tint(share)
				if style.shine > 0 and not quiet then -- la luce che scorre
					local beam = math.max(1 - math.abs((tape * 0.7) % 1.8 - 0.4 - share) * 5, 0)
					shine = shine:Lerp(CREAM, beam * style.shine)
				end
				local unit = size * safe * height
				glyph.place(
					at(x, y - (drop + math.max(squash, 0) * 0.5) * size, 0) * CFrame.Angles(0, spin, 0),
					Vector3.new(unit * (1 + squash), unit * (1 - squash), unit * 1.3)
						* come
						* smooth(math.min(go * 1.6, 1)),
					shine
				)
			end
		end

		local function body(share: number): Color3
			if tier == 4 then
				return if share < 0.5 then GOLD:Lerp(color, share * 1.45) else color:Lerp(MINT, share)
			elseif tier == 5 and not quiet then
				return GOLD:Lerp(ORANGE, smooth(math.abs((share * 1.6 - tape * 0.35) % 2 - 1)))
			elseif tier == 3 then
				return color:Lerp(COBALT, share * 0.6)
			end
			return color
		end

		local under = math.min(FLOOR - 0.006, 1 - 0.085 / safe - small * 0.82)
		local nameBase = under - small * 1.95
		local first = 0
		for index, row in rows do
			local base = nameBase - (#rows - index) * tall * 1.3
			write(row, tall, -row.width / 2 * tall, base, body, lead + first * gap, gap, true)
			first += #row.list
		end
		local done = if quiet then 0 else lead + total * gap + (if tier == 5 then 0.42 else 0.22)
		-- rarità sotto il nome, la targa accanto
		local left = -foot * small / 2
		write(words, small, left, under, function()
			return rareColor
		end, done - 0.12, gap * 0.6, false)

		local since = after - done
		local x = left + (words.width + 0.6 + plank / 2) * small
		local go = smooth(span(remaining, 0.05, 0.35))
		local slam = if quiet then smooth(span(since, 0, 0.25)) else smooth(span(since, 0, 0.16))
		local hit = since - 0.16
		local shake = if quiet or hit < 0 then 0 else math.exp(-10 * hit) * math.cos(hit * 30)
		if hit >= 0 and not slammed then
			slammed = true
			Sound.play("slam", 1.3, 0.5)
			if not quiet and tier >= 3 then
				Effects.shake = math.max(Effects.shake, 0.08 * tier)
			end
		end
		local swoop = if quiet then 1 else 0.72 + slam * 0.28 + math.sin(slam * math.pi) * 0.26
		local tilt = CFrame.Angles(0, -0.09, math.rad(-1.8) + shake * 0.05 - (if quiet then 0 else (1 - go) * 0.12))
		local board = at(x, under - small * 0.46, 0) * tilt
		local size = if since < 0 then 0 else small * safe * height * go * (if quiet then slam else 1)
		if size <= 0 then
			Kit.hide(plate)
		else
			plate.parts[1].Color = tagColor
			-- la targa è 4 x 1: centrata sul testo, dietro
			put(
				plate,
				board * CFrame.new(0, -0.74 * size * swoop, -0.28 * size),
				Vector3.new(size * plank / 4 * swoop, size * 1.48 * swoop * (1 - shake * 0.2), size)
			)
		end
		for _, glyph in label.list do
			if size <= 0 then
				glyph.hide()
				continue
			end
			glyph.place(
				board * CFrame.new((glyph.x - label.width / 2) * size * swoop, -0.46 * size * swoop, 0.15 * size),
				Vector3.new(size, size, size) * 0.92 * swoop,
				CREAM
			)
		end

		-- stelle attorno al nome, nei segni alti
		local out = back(span(after, done, done + 0.4)) * smooth(span(remaining, 0, 0.3))
		for index, star in stars do
			if out <= 0 then
				Kit.hide(star)
				continue
			end
			local angle = index / #stars * TURN + tape * 0.8
			local reach = longest * tall / 2 + 0.05
			put(
				star,
				at(
					(if index % 2 == 0 then -1 else 1) * (reach + 0.04 * math.cos(angle)),
					nameBase - tall * 0.5 - math.sin(angle) * tall * 0.9,
					math.sin(angle) * 0.4 - 0.5
				) * CFrame.Angles(0, 0, tape * 2 + index),
				tall * safe * height * 0.2 * out
			)
		end
	end
end

return Sign
