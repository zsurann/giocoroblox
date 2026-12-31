--!strict
-- L'aspetto dell'Owner, "Il Signore del Tempo": targa [OWNER], aureola a orologio, ali, quadrante a terra con il
-- rintocco, schegge in orbita, scie, impronte e l'arrivo. Tutto sul client, senza remote.
-- Con i pezzi di art/owner (OwnerPieces) caricati; senza, restano i pezzi vecchi. Misure per un avatar alto 5.

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local OwnerPieces = require(ReplicatedStorage.Shared.OwnerPieces)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build

local SEEN = 160 -- oltre, si spegne tutto
local CHIME = 12 -- secondi fra un rintocco e l'altro
local ARRIVAL = 1.7
local HALO = 2.45 -- centro dell'aureola sopra il centro della testa
local STEPS = 3 -- con i 22 pezzi fissi fanno 25 parti
local GOLD, VIOLET, CYAN = Color3.fromHex("FFD21F"), Color3.fromHex("B455FF"), Color3.fromHex("3DF0FF")
local ORBIT = { "crystal", "cog", "glass", "coin" }

local OwnerLook = {}

local function spark(parent: Instance, color: ColorSequence, rate: number): ParticleEmitter
	return Ui.make("ParticleEmitter", {
		Name = "OwnerDust",
		Color = color,
		LightInfluence = 0,
		LightEmission = 0.5,
		Rate = rate,
		Lifetime = NumberRange.new(0.8, 1.4),
		Speed = NumberRange.new(1, 3),
		SpreadAngle = Vector2.new(180, 180),
		Size = NumberSequence.new(0.34, 0),
		Transparency = NumberSequence.new(0, 1),
		Enabled = false,
	}, parent)
end

local function attach(root: BasePart): Attachment
	return Ui.make("Attachment", {}, root)
end

-- Una scia a due strati: un'anima chiara e sottile dentro un alone colorato, tutti e due a punta.
type Ribbon = { ends: { Attachment }, trails: { Trail }, width: number }
local function ribbon(root: BasePart, color: Color3, width: number, faint: number): Ribbon
	local made: Ribbon = { ends = {}, trails = {}, width = width }
	for layer = 1, 2 do
		local a, b = attach(root), attach(root)
		local core = layer == 1
		table.insert(made.ends, a)
		table.insert(made.ends, b)
		table.insert(
			made.trails,
			Ui.make("Trail", {
				Name = "OwnerRibbon",
				Attachment0 = a,
				Attachment1 = b,
				Lifetime = if core then 0.55 else 0.85,
				MinLength = 0.1,
				LightInfluence = 0,
				LightEmission = if core then 0.6 else 0.15,
				FaceCamera = true,
				Color = ColorSequence.new(if core then color:Lerp(Color3.new(1, 1, 1), 0.6) else color),
				WidthScale = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.4, 0.6),
					NumberSequenceKeypoint.new(1, 0),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, faint + (if core then 0.05 else 0.2)),
					NumberSequenceKeypoint.new(0.6, faint + 0.55),
					NumberSequenceKeypoint.new(1, 1),
				}),
				Enabled = false,
			}, root)
		)
	end
	return made
end

local function place(made: Ribbon, at: Vector3)
	for layer = 1, 2 do
		local half = Vector3.new(0, made.width * (if layer == 1 then 0.18 else 0.6), 0)
		made.ends[layer * 2 - 1].Position, made.ends[layer * 2].Position = at + half, at - half
	end
end

-- La targa fa parte dell'insieme: oro e pietre come la corona, due ingranaggi ai lati che girano con l'anello.
type Plate = {
	sign: BillboardGui,
	shine: UIGradient,
	letters: TextLabel,
	pulse: UIScale,
	extras: { GuiObject },
	cogs: { GuiObject },
}

-- Un quadratino d'oro col bordo scuro; girato di 45 gradi e' una pietra.
local function chip(parent: Instance, x: number, y: number, side: number, color: Color3, turn: number): Frame
	local made: Frame = Ui.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(side, side),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Rotation = turn,
		BorderSizePixel = 0,
		BackgroundColor3 = color,
	}, parent)
	Ui.make("UICorner", { CornerRadius = UDim.new(0.18, 0) }, made)
	Ui.make("UIStroke", { Color = Color3.fromHex("3A1260"), Thickness = 1.5 }, made)
	return made
end

local function plate(player: Player, head: BasePart): Plate
	local mine = player == Players.LocalPlayer
	local sign: BillboardGui = Ui.make("BillboardGui", {
		Name = "OwnerTag",
		Size = if mine then UDim2.fromScale(4, 0.8) else UDim2.fromScale(7.6, 1.5),
		StudsOffsetWorldSpace = Vector3.new(0, if mine then 2.65 else 6.55, 0),
		MaxDistance = 80,
		LightInfluence = 0,
		AlwaysOnTop = mine, -- vista da dietro e in salto, la corona passerebbe davanti alle lettere
	}, head)
	local badge = Ui.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.6, 0.84),
		BackgroundColor3 = Ui.WHITE,
	}, sign)
	Ui.round(badge, 0.42, 5)
	badge.UIStroke.Color = Ui.GOLD
	Ui.make("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromHex("D43BE8"), Color3.fromHex("5A22C8")),
	}, badge)
	local pulse: UIScale = Ui.make("UIScale", {}, badge)
	local letters = Ui.title(badge, 0.02, -0.04, 0.96, 1.08)
	letters.Text, letters.TextColor3 = "OWNER", Ui.WHITE
	local rim = letters:FindFirstChildOfClass("UIStroke") :: UIStroke
	rim.Color = Color3.fromHex("2A0B45")
	local shine: UIGradient = Ui.make("UIGradient", {
		Rotation = 20,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("FFC000")),
			ColorSequenceKeypoint.new(0.38, Color3.fromHex("FFD83A")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("FFFFFF")),
			ColorSequenceKeypoint.new(0.62, Color3.fromHex("FFD83A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("FFC000")),
		}),
	}, letters)

	local extras, cogs = {}, {}
	for index, x in { 0.2, 0.5, 0.8 } do
		local color = if index == 2 then Color3.fromHex("FF3D9A") else CYAN
		table.insert(extras, chip(badge, x, 0, if index == 2 then 0.34 else 0.24, color, 45))
	end
	for _, x in { 0.115, 0.885 } do
		local cog: Frame = Ui.make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(x, 0.5),
			Size = UDim2.fromScale(0.78, 0.78),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundTransparency = 1,
		}, sign)
		for turn = 0, 150, 30 do -- sei barrette: dodici denti
			local tooth = chip(cog, 0.5, 0.5, 0.2, Ui.GOLD, turn)
			tooth.Size = UDim2.fromScale(1, 0.2)
		end
		local disc = chip(cog, 0.5, 0.5, 0.72, Ui.GOLD, 0)
		local round = disc:FindFirstChildOfClass("UICorner") :: UICorner
		round.CornerRadius = UDim.new(0.5, 0)
		local heart = chip(cog, 0.5, 0.5, 0.36, CYAN, 0)
		local centre = heart:FindFirstChildOfClass("UICorner") :: UICorner
		centre.CornerRadius = UDim.new(0.5, 0)
		table.insert(extras, cog)
		table.insert(cogs, cog)
	end
	return { sign = sign, shine = shine, letters = letters, pulse = pulse, extras = extras, cogs = cogs }
end

-- I pezzi veri, quando il server li ha caricati tutti: copie dei modelli, con il loro centro e il loro verso.
type Piece = { part: BasePart, center: Vector3, turn: CFrame, size: Vector3 }
local PATIENCE = 5 -- secondi: oltre, i pezzi si mostrano anche se una texture manca
local warming: number?, warmed = nil, false
-- Il secondo valore dice che i pezzi ci sono ma le texture stanno arrivando: meglio niente che grigio.
local function fetch(): ({ [string]: Piece }?, boolean?)
	if OwnerPieces.id <= 0 then
		return nil, nil
	end
	local folder = ReplicatedStorage:FindFirstChild("Meshes")
	if not folder then
		return nil, nil
	end
	for name in OwnerPieces.pieces do
		if not folder:FindFirstChild(`{name}_1`) then
			return nil, nil
		end
	end
	if not warming then
		warming = os.clock()
		local list: { Instance } = {}
		for name in OwnerPieces.pieces do
			table.insert(list, folder:FindFirstChild(`{name}_1`) :: Instance)
		end
		task.spawn(function()
			pcall(ContentProvider.PreloadAsync, ContentProvider, list :: any)
			warmed = true
		end)
	end
	if not warmed and os.clock() - (warming :: number) < PATIENCE then
		return nil, true
	end
	local made = {}
	for name in OwnerPieces.pieces do
		local part = (folder:FindFirstChild(`{name}_1`) :: BasePart):Clone()
		part.Anchored, part.Massless, part.CastShadow = true, true, false
		part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
		part.Color, part.Material, part.Transparency = Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, 0
		local short = string.sub(name, #"ownerfx_" + 1)
		made[short] = { part = part, center = part.Position, turn = part.CFrame.Rotation, size = part.Size }
	end
	return made, nil
end

-- Il pezzo al suo posto: `pivot` e' il suo perno nel mondo, `scale` la grandezza.
local function put(piece: Piece, into: Instance?, pivot: CFrame?, scale: number?, faint: number?)
	local part = piece.part
	part.Parent = into
	if into and pivot then
		local s = scale or 1
		part.Size = piece.size * s
		part.CFrame = pivot * CFrame.new(piece.center * s) * piece.turn
		part.Transparency = faint or 0
	end
end

-- Molla poco smorzata: apre le ali con un piccolo rimbalzo.
type Spring = { at: number, speed: number }
local function spring(state: Spring, target: number, dt: number): number
	state.speed += ((target - state.at) * 70 - state.speed * 9) * dt
	state.at += state.speed * dt
	return state.at
end

local function ease(x: number): number -- da 0 a 1, con un rimbalzo alla fine
	local k = math.clamp(x, 0, 1) - 1
	return 1 + k * k * (2.7 * k + 1.7)
end

local rad = math.rad

function OwnerLook.wear(player: Player, head: BasePart, root: BasePart)
	local mine = player == Players.LocalPlayer
	local tag = plate(player, head)
	local sign = tag.sign
	local gloss = 0
	local body = (root.Parent :: Instance):FindFirstChildOfClass("Humanoid")
	local high = if body and body.RigType == Enum.HumanoidRigType.R15 then body.HipHeight + root.Size.Y / 2 else 3
	local size = math.clamp(high / 3, 0.7, 1.6)
	-- la propria vista è da dietro: ali e aureola ridotte (gli altri le vedono grandi)
	local wing = if mine then 0.48 else 1.25
	local crownScale = if mine then 0.6 else 1

	local old: { [string]: Alive.Entry } = {}
	for _, name in { "owner_halo", "owner_dial", "owner_shard_1", "owner_shard_2", "owner_shard_3" } do
		if Meshes.models[name] then
			local scale = if string.match(name, "^owner_shard") then 0.68 else 1
			local model = build(name, CFrame.identity, scale)
			for _, part in model:GetChildren() do
				(part :: BasePart).CastShadow = false
			end
			old[name] = Alive.entry(model)
		end
	end

	local model = Instance.new("Model") -- i pezzi nuovi
	model.Name = "OwnerLook"
	local art: { [string]: Piece }? = nil
	local steps: { { piece: Piece, born: number, at: CFrame } } = {}

	local origin = attach(root)
	origin.Position = Vector3.new(0, -1.2, 0.8)
	local motes = spark(origin, ColorSequence.new(Ui.GOLD, Ui.PURPLE), 8)
	local faint = if mine then 0.35 else 0 -- solo le scie
	local right = ribbon(root, GOLD, if mine then 0.7 else 1.5, faint)
	local left = ribbon(root, VIOLET, if mine then 0.7 else 1.5, faint)
	local middle = ribbon(root, CYAN, if mine then 0.5 else 0.9, faint)
	local tips = { attach(root), attach(root) }
	local glints =
		{ spark(tips[1], ColorSequence.new(GOLD), 6), spark(tips[2], ColorSequence.new(VIOLET:Lerp(CYAN, 0.3)), 6) }

	local born = os.clock()
	local run: Spring, jump: Spring = { at = 0, speed = 0 }, { at = 0, speed = 0 }
	local last = root.Position
	local speed, rise, ground, lifted = 0, 0, root.Position.Y - high, -1
	local chimed, stepped, side = -1, 0, 1
	local arrived = false

	local function quietAll()
		for _, emitter in { motes, glints[1], glints[2] } do
			if emitter.Enabled then
				emitter:Clear()
				emitter.Enabled = false
			end
		end
		for _, made in { right, left, middle } do
			for _, trail in made.trails do
				if trail.Enabled then
					trail:Clear()
					trail.Enabled = false
				end
			end
		end
	end

	local step = RunService.RenderStepped:Connect(function(delta: number)
		local camera = workspace.CurrentCamera
		local distance = if camera then (camera.CFrame.Position - head.Position).Magnitude else math.huge
		local visible = distance < SEEN
			and head:IsDescendantOf(workspace)
			and not player:GetAttribute("Invisible")
			and camera ~= nil
			and camera.CameraType ~= Enum.CameraType.Scriptable
			and (not mine or distance > 1.5)
			and (not body or body.Health > 0)
		local quiet = Ui.calm() or Alive.light
		local clock = os.clock()
		local now = if quiet then 0 else clock
		local aura = visible and not player:GetAttribute("NoAura")
		local halo = visible and not player:GetAttribute("NoHalo")
		local full = aura and not quiet

		-- quanto corre e quanto sale: dalla posizione, vale anche per i personaggi degli altri
		local dt = math.clamp(delta, 1 / 240, 1 / 20)
		local moved = root.Position - last
		last = root.Position
		if moved.Magnitude > 20 then -- teletrasporto: niente strisce attraverso la mappa
			moved = Vector3.zero
			ground = root.Position.Y - high
			for _, made in { right, left, middle } do
				for _, trail in made.trails do
					trail:Clear()
				end
			end
		end
		speed = speed * 0.8 + Vector3.new(moved.X, 0, moved.Z).Magnitude / dt * 0.2
		rise = rise * 0.6 + moved.Y / dt * 0.4
		if math.abs(rise) > 5 then
			lifted = clock
		end
		local air = clock - lifted < 0.25 -- in cima al salto la velocita' passa da zero: il quadrante resta a terra
		ground = if air then math.min(ground, root.Position.Y - high) else root.Position.Y - high
		local running = spring(run, if quiet then 0 else math.clamp(speed / 14, 0, 1), dt)
		local jumping = spring(jump, if quiet or not air then 0 else 1, dt)

		local loading: boolean? = false
		if not art then
			art, loading = fetch()
			if art then
				-- controluce l'oro diventa marrone: una luce calda piccola che viaggia con l'aureola (e con gli oggetti vicini)
				local warm = Instance.new("PointLight")
				warm.Color, warm.Brightness, warm.Range, warm.Shadows = Color3.fromRGB(255, 214, 150), 1.2, 9, false
				warm.Parent = art.halo.part
				born = clock
				for _ = 1, STEPS do
					local copy = art.step.part:Clone()
					table.insert(steps, {
						piece = { part = copy, center = art.step.center, turn = art.step.turn, size = art.step.size },
						born = -10,
						at = CFrame.identity,
					})
				end
				for _, entry in old do
					entry.model:Destroy()
				end
				table.clear(old)
			end
		end
		-- più piccola ma con il bordo basso dov'era: così scende anche la targa, sotto la barra degli eventi
		local bottom = if art then art.halo.center.Y - art.halo.size.Y / 2 else 0
		local haloAt = HALO + (1 - crownScale) * bottom
		-- arrivo: quadrante che si accende, aureola che scende, ali che si aprono
		local age = if quiet then ARRIVAL else clock - born
		local lit, drop, open = ease(age / 0.6), 1 - ease((age - 0.25) / 0.8), ease((age - 0.7) / 0.9)

		-- rintocco: il primo e' quello dell'arrivo
		local since = if quiet then CHIME else (clock - born) % CHIME
		local count = if quiet then 0 else (clock - born) // CHIME
		local bump = if since < 1.4 then math.sin(math.pi * since / 1.4) else 0
		local snap = (count - 1 + ease(since / 0.45)) * 90

		-- ali: fermo respirano, in corsa si aprono, in salto si spalancano; bone, low e high in ritardo fra loro
		local beat = now * (2.2 + 4.5 * math.clamp(running, 0, 1))
		local reach = if quiet then 0 else 4 + 3 * math.clamp(running, 0, 1)
		local sweep, roll, fan = 24 + 18 * running, 2 + 10 * running, 5 * running
		sweep, roll, fan = sweep - 34 * jumping, roll + 18 * jumping, fan + 11 * jumping
		if mine then -- vista da dietro: basse e chiuse (opache: in trasparenza il contorno le annerisce)
			sweep, roll, fan = sweep + 30, roll * 0.3 - 24, fan * 0.4 - 4
		end
		sweep += (1 - open) * 60
		local back = root.CFrame
		local eye = if camera then camera.CFrame.Position else head.Position

		-- la targa: compare per ultima, lettera dopo lettera; lampeggia al rintocco, il riflesso corre con lui
		local whole = halo and aura -- con NoAura o NoHalo resta semplice
		local alive = whole and not quiet
		sign.Enabled = visible and (not mine or distance > 8) and (age > 1.1 or not art)
		tag.letters.MaxVisibleGraphemes = if art
				and not quiet
				and age < ARRIVAL + 0.4
			then math.max(0, math.floor((age - 1.1) / 0.11))
			else -1
		gloss += dt * (0.7 + 2.2 * math.clamp(math.max(running, jumping), 0, 1))
		tag.shine.Offset = Vector2.new(if alive then gloss % 2.4 - 1.2 else 0, 0)
		local flash = if alive and since < 0.45 then math.sin(math.pi * since / 0.45) else 0
		tag.pulse.Scale = 1 + 0.16 * flash
		local stroke = (tag.pulse.Parent :: any).UIStroke :: UIStroke
		stroke.Color = Ui.GOLD:Lerp(Color3.new(1, 1, 1), flash)
		for _, extra in tag.extras do
			extra.Visible = whole
		end
		for side_, cog in tag.cogs do
			cog.Rotation = if alive then (if side_ == 1 then 1 else -1) * (now * 0.9 * 57.3 + snap) % 360 else 0
		end
		if art then -- appena sopra la punta della corona, con lo stesso ondeggiamento
			local tip = (haloAt + (art.halo.center.Y + art.halo.size.Y / 2) * crownScale) * size -- la punta della corona
			local crown = tip + drop * 5 * size + (if halo then math.sin(now * 1.55) * 0.09 else 0)
			local height = sign.Size.Y.Scale
			local at = crown + height / 2 + 0.15
			sign.StudsOffsetWorldSpace = Vector3.new(0, at, 0)
			local title = head:FindFirstChild("Title")
			if title and title:IsA("BillboardGui") then -- il titolo sta sopra la targa
				title.StudsOffsetWorldSpace = Vector3.new(0, tip + height + 2.1, 0)
			end
		end

		if art then
			model.Parent = if visible then workspace else nil
			-- la luce cotta e' sul lato +Z di ogni pezzo: chi guarda deve vedere quello, o l'oro diventa marrone
			local ahead = (eye - head.Position):Dot(back.LookVector) > 0
			local top = CFrame.new(head.Position)
				* back.Rotation
				* CFrame.new(0, (haloAt + drop * 5) * size + math.sin(now * 1.55) * 0.09, 0.15 * size)
				* CFrame.Angles(rad(12), 0, 0)
				* CFrame.Angles(0, if ahead then math.pi else 0, 0)
			local showHalo = if halo and age > 0.25 then model else nil
			local haloSize = size * crownScale
			put(art.halo, showHalo, top, haloSize)
			put(
				art.ring,
				showHalo,
				top * CFrame.Angles(0, rad(24), 0) * CFrame.Angles(rad(52), 0, -now * 0.9),
				haloSize
			)
			put(art.hand_a, showHalo, top * CFrame.Angles(0, 0, -rad(snap) - now * 0.5), haloSize)
			put(art.hand_b, showHalo, top * CFrame.Angles(0, 0, rad(70) - now * 0.12), haloSize)
			put(art.core, showHalo, top * CFrame.new(0, 0, 0.02), haloSize * (0.9 + 0.25 * bump))

			local scale = wing * size * math.max(open, 0.05)
			local showWings = if aura and age > 0.6 then model else nil
			for index, s in { 1, -1 } do
				local function wave(lag: number): number
					return math.sin(beat - lag) * reach
				end
				local base = back
					* CFrame.new(Vector3.new(s * 0.42, 0.45, 0.78) * size)
					* CFrame.Angles(0, rad(-s * (sweep + wave(0) * 0.6)), 0)
					* CFrame.Angles(0, 0, rad(s * (roll + wave(0))))
				local flip = CFrame.Angles(0, if s == 1 then 0 else math.pi, 0)
				local suffix = if s == 1 then "r" else "l"
				-- la sinistra e' la stessa mesh girata: una copia per lato
				for _, name in { "gear", "bone", "low", "high" } do
					local key = `{name}_{suffix}`
					local piece = art[key]
					if not piece then
						local master = art[name]
						piece = {
							part = master.part:Clone(),
							center = master.center,
							turn = master.turn,
							size = master.size,
						}
						art[key] = piece
					end
					local frame = base
					if name == "low" then
						frame *= CFrame.Angles(0, 0, rad(-s * (fan - wave(0.7))))
					elseif name == "high" then
						frame *= CFrame.Angles(0, 0, rad(s * (fan * 0.6 + wave(1.4) * 0.9)))
					end
					frame *= flip
					if name == "gear" then
						frame *= CFrame.Angles(0, 0, s * now * 0.8 + rad(snap) * s)
					end
					put(piece, showWings, frame, if name == "gear" then 0.7 * size else scale)
				end
				-- la punta dell'ala, per scia e scintille
				local tip = back:PointToObjectSpace((base * CFrame.new(Vector3.new(s * 4.8, 3.4, 0) * scale)).Position)
				tips[index].Position = tip
				place(
					if s == 1 then right else left,
					if mine then Vector3.new(tip.X * 0.6, -1.4 * size, tip.Z) else tip
				)
			end

			local floor = CFrame.new(root.Position.X, ground + 0.06, root.Position.Z)
			local showFloor = if aura then model else nil
			local wide = size * math.max(lit, 0.05)
			put(art.dial_out, showFloor, floor * CFrame.Angles(0, now * 0.14, 0), wide)
			put(art.dial_in, showFloor, floor * CFrame.new(0, 0.04, 0) * CFrame.Angles(0, -now * 0.3, 0), wide)
			local showExtra = if full then model else nil
			put(art.dial_gears, showExtra, floor * CFrame.new(0, 0.02, 0) * CFrame.Angles(0, now * 0.55, 0), wide)
			put(art.dial_hands, showExtra, floor * CFrame.new(0, 0.07, 0) * CFrame.Angles(0, -rad(snap), 0), wide)
			put(
				art.wave,
				if full and since < 1.2 then model else nil,
				floor * CFrame.new(0, 0.3, 0),
				size * (1 + 9 * math.clamp(since / 1.2, 0, 1)),
				math.clamp(since / 1.2, 0, 1) ^ 2
			)
			for i, name in ORBIT do
				local angle = now * 0.75 + i * math.pi / 2
				local far = (3.4 + 1.8 * bump) * size
				local at = CFrame.new(root.Position)
					* CFrame.Angles(rad(9), 0, rad(-7))
					* CFrame.new(
						math.sin(angle) * far,
						(-0.4 + 0.8 * math.sin(angle + i)) * size,
						math.cos(angle) * far
					)
				local seen = eye - at.Position -- dondola, con il lato illuminato verso chi guarda
				local turn = math.atan2(seen.X, seen.Z) + 0.6 * math.sin(now * 1.4 + i)
				put(
					art[name],
					if full and age > 1 then model else nil,
					CFrame.new(at.Position) * CFrame.Angles(0, turn, rad(14)),
					size
				)
			end

			if full and not air and speed > 4 and clock - stepped > 0.3 then
				stepped, side = clock, -side
				local mark = table.remove(steps, 1) :: typeof(steps[1])
				mark.born = clock
				mark.at = CFrame.new(floor.Position) * back.Rotation * CFrame.new(side * 0.55 * size, 0.05, 0)
				table.insert(steps, mark)
			end
			for _, mark in steps do
				local faded = math.clamp((clock - mark.born) / 1.1, 0, 1)
				put(mark.piece, if full and faded < 1 then model else nil, mark.at, size, faded)
			end
		else
			place(right, Vector3.new(1, -0.8, 0.8))
			place(left, Vector3.new(-1, -0.8, 0.8))
			for name, entry in old do
				local isHalo = name == "owner_halo"
				if loading or not (if isHalo then halo else aura) then
					entry.model.Parent = nil
					continue
				end
				local frame: CFrame
				if isHalo then
					frame = CFrame.new(head.Position + Vector3.new(0, 1.24 + math.sin(now * 1.55) * 0.09, 0))
				elseif name == "owner_dial" then
					frame = CFrame.new(root.Position - Vector3.new(0, high - 0.04, 0))
				else
					local index = tonumber(string.sub(name, -1)) :: number
					local phase = index * math.pi * 2 / 3
					frame = CFrame.new(root.Position)
						* CFrame.Angles(0, phase, 0)
						* CFrame.Angles(0, 0, 0.33 + index * 0.09)
						* CFrame.Angles(0, now * 0.93, 0)
						* CFrame.new(2.85, 0, 0)
						* CFrame.Angles(0, now * 1.4, 0.28)
				end
				entry.model.Parent = workspace
				Alive.drive(entry, frame, now)
			end
			Alive.flush()
		end
		place(middle, Vector3.new(0, -0.6 * size, 0.9 * size))

		if not full then
			quietAll()
			return
		end
		motes.Enabled = true
		glints[1].Enabled, glints[2].Enabled = art ~= nil, art ~= nil
		for _, made in { right, left, middle } do
			for _, trail in made.trails do
				trail.Enabled = speed > 3 or air -- da fermo il battito delle ali lascerebbe solo baffi
			end
		end
		if art and visible and not arrived then
			arrived = true
			Sound.near("crown", head) -- piano, solo per chi è vicino
		end
		if art and count ~= chimed then
			chimed = count
			motes:Emit(24)
			glints[1]:Emit(12)
			glints[2]:Emit(12)
		end
	end)

	head.Destroying:Once(function()
		step:Disconnect()
		for _, entry in old do
			entry.model:Destroy()
		end
		model:Destroy()
		if art then
			for _, piece in art do
				piece.part:Destroy()
			end
		end
		for _, mark in steps do
			mark.piece.part:Destroy()
		end
		for _, made in { right, left, middle } do
			for index, trail in made.trails do
				trail:Destroy()
				made.ends[index * 2 - 1]:Destroy()
				made.ends[index * 2]:Destroy()
			end
		end
		origin:Destroy()
		tips[1]:Destroy()
		tips[2]:Destroy()
	end)
end

return OwnerLook
