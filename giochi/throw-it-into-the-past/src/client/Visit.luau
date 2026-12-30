--!strict
-- Le epoche a piedi. Si entra nel Portale di persona, si vola sul fiume del tempo e si atterra su un'isola: la scena
-- dell'epoca, le statue dei suoi reperti (in ombra quelle da scoprire), i suoi abitanti e cinque schegge nascoste.
-- Un'isola alla volta, costruita qui: il server controlla solo le schegge (Net.Shard).

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Aim = require(script.Parent.Aim)
local Alive = require(script.Parent.Alive)
local Cinematic = require(script.Parent.Cinematic)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Parent.Effects)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Lands = require(ReplicatedStorage.Shared.Lands)
local Meshes = require(ReplicatedStorage.Shared.Meshes)
local Net = require(ReplicatedStorage.Shared.Net)
local Overlay = require(script.Parent.Overlay)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Trip = require(script.Parent.Trip)
local Ui = require(script.Parent.Ui)
local build = require(ReplicatedStorage.Shared.ModelBuilder).build
local vivid = require(ReplicatedStorage.Shared.Vivid)
local Palette = require(ReplicatedStorage.Shared.Palette)
local glow = require(ReplicatedStorage.Shared.Glow)

local WHITE, GOLD, ICE = Color3.new(1, 1, 1), Color3.fromHex("FFD23F"), Color3.fromHex("7CF3FF")
local REACH = 7 -- da quanto vicino si prende una scheggia
local ABYSS = -75 -- caduti fin qui si torna all'arrivo
local PEOPLE = 5

-- Cosa dicono gli abitanti. La prima frase è dell'epoca, le altre aiutano a trovare le schegge.
local TALK: { [string]: string } = {
	grandpa = "Sonny, have you seen my glasses?",
	pirate = "Yo ho! Who moved me treasure?",
	samurai = "Honor! Also, free noodles.",
	castle = "Bow before the king! ...or just wave.",
	viking = "SKÅL! Did you row all the way here?",
	pharaoh = "Shh... the mummies are napping.",
	atlantis = "Blub blub! I mean... welcome!",
	ice = "It's a warm day! Only -40.",
	dino = "Ooga! Big lizard ate my lunch!",
	lava = "Careful! The floor is ACTUALLY lava.",
	space = "The stars were born right here.",
}
local HINTS = {
	"FIVE time shards are hidden here!",
	"Climb the floating stones. What a view!",
	"I heard something shining under the edge...",
	"That spring throws you REALLY high!",
	"Follow the stones off the island!",
	"Have you looked behind the statues?",
}

type Shard = { model: Model, home: Vector3, taken: number? }
type Person = { model: Model, entry: any, angle: number, pace: number }
type Land = {
	era: number,
	center: CFrame,
	model: Model,
	shards: { Shard },
	people: { Person },
	springs: { { spot: Vector3, launch: Vector3 } },
	air: BasePart,
}

local Visit = {}
Visit.onBusy = nil :: ((boolean) -> ())? -- si parte per un'epoca, o si è tornati
Visit.save = nil :: Rules.Save?
Visit.at = nil :: number? -- l'epoca in cui si è a piedi

local player = Players.LocalPlayer
local atmosphere = Lighting:WaitForChild("Atmosphere") :: Atmosphere
local land: Land?
local moving = false

-- In alto l'epoca e le cinque schegge, a sinistra il ritorno.
local hud: Frame = Ui.make("Frame", {
	Name = "Visit",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
}, Ui.gui)
Ui.screen(hud)
local banner = Ui.title(hud, 0.2, 0.01, 0.6, 0.11)
local row: Frame = Ui.make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.125),
	Size = UDim2.fromScale(0.34, 0.085),
	BackgroundColor3 = Ui.DARK,
	BackgroundTransparency = 0.35,
}, hud)
Ui.make("UIAspectRatioConstraint", { AspectRatio = 6.4 }, row)
Ui.round(row, 0.5)
local gems: { TextLabel } = {}
for index = 1, Lands.COUNT do
	gems[index] = Ui.text(row, 0.04 + (index - 1) * 0.187, 0.04, 0.172, 0.92)
	Ui.symbol(gems[index], "◆")
end
local exit = Ui.button(hud, "Leave", UDim2.fromScale(0.008, 0.02), UDim2.fromScale(0.115, 0.2), Ui.ORANGE)
Ui.make("UIAspectRatioConstraint", {}, exit)
Ui.sticker(exit, "icon_museum", "🏛️", 0.5, 0.42, 0.85)
Ui.title(exit, 0.04, 0.66, 0.92, 0.3).Text = "HOME"
Ui.keycap(exit, 1, 0.02, 0.42, Enum.KeyCode.ButtonB)

local function drawGems()
	local save, era = Visit.save, Visit.at
	if not save or not era then
		return
	end
	local now = land
	for index, gem in gems do
		local mine = Rules.hasShard(save, era, index) or now ~= nil and now.shards[index].taken ~= nil
		local color = if mine then ICE else Color3.fromHex("5A5480")
		if gem.TextColor3 ~= color then
			gem.TextColor3 = color
			local image = gem:FindFirstChild("Symbol") :: ImageLabel?
			if image then
				image.ImageColor3 = if mine then Ui.WHITE else color
			end
			if mine then
				Ui.pop(gem, 2.4, 0.5)
			end
		end
	end
end

function Visit.setSave(save: Rules.Save)
	Visit.save = save
	drawGems()
end

local function put(parent: Instance, name: string, frame: CFrame, scale: number, color: Color3?): Model?
	if not Meshes.models[name] then
		return nil
	end
	local model = build(name, frame, scale, nil, color)
	model.Parent = parent
	Alive.add(model)
	return model
end

-- Un piano su cui si cammina: solido e liscio. Si vede solo se manca il modello `name`, che ci si appoggia intorno.
local function ground(
	parent: Instance,
	name: string,
	frame: CFrame,
	radius: number,
	thick: number,
	color: Color3,
	scale: number,
	material: Enum.Material
)
	local disc = Hall.disc(parent, "Ground", radius, thick, frame * CFrame.new(0, -thick / 2, 0), color)
	Hall.solid(disc)
	Palette.skin(disc, material)
	local model = put(parent, name, frame, scale, color)
	if model then
		for index, data in Meshes.models[name] do
			local piece = model:FindFirstChild(`{name}_{index}`)
			if piece and string.find(data[1], "^Era") then -- il piano tinto dall'epoca, non bordi e ornamenti
				Palette.skin(piece :: BasePart, material)
			end
		end
	else
		disc.Transparency = 0
		disc.CastShadow = false
	end
end

local function tag(owner: Instance, words: string, color: Color3, height: number, far: number): BillboardGui
	local board = Instance.new("BillboardGui")
	board.Name = "Tag"
	board.Size = UDim2.fromScale(13, 2.6)
	board.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	board.MaxDistance = far
	board.LightInfluence = 0
	board.Adornee = owner:FindFirstChildWhichIsA("BasePart") :: BasePart
	local label = Ui.title(board, 0, 0, 1, 1)
	label.Text, label.TextColor3 = words, color
	board.Parent = owner
	return board
end

-- La scheggia: un cristallo tra due anelli d'orologio, con il suo raggio di luce.
local function shard(parent: Instance, spot: Vector3): Model
	local model = put(parent, "time_shard", CFrame.new(spot), 1)
	if not model then
		local made = Instance.new("Model")
		local gem = Hall.part(made, "Gem", Vector3.one * 2, CFrame.new(spot) * CFrame.Angles(0.6, 0.8, 0), ICE)
		Hall.decorative(gem)
		gem.Material = Enum.Material.Neon
		made.WorldPivot = CFrame.new(spot)
		made.Parent = parent
		model = made
	end
	local body = (model :: Model):FindFirstChildWhichIsA("BasePart") :: BasePart
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = ICE, 16, 1
	light.Parent = body
	Effects.dust(body, ICE, 9)
	return model :: Model
end

-- L'isola. Prima ciò su cui si cammina, poi il resto, un pezzo per fotogramma: intanto il viaggio resta fluido.
local function raise(era: number, save: Rules.Save): Land
	local info = Config.eras[era]
	local center = Lands.center(era)
	local look = Trip.LOOKS[info.id]
	local color, grass = Color3.fromHex(info.color), vivid(Color3.fromHex(look.land))
	local model = Instance.new("Model")
	model.Name = "Land"
	local soil = Palette.GROUND[info.id] or Enum.Material.Grass
	local air = Hall.part(model, "Air", Vector3.new(130, 50, 130), center, WHITE)
	Hall.decorative(air)
	air.Transparency = 1
	local dust = Effects.dust(air, color:Lerp(WHITE, 0.35), 0)
	dust.Lifetime, dust.Speed = NumberRange.new(3, 5), NumberRange.new(2, 6)
	dust.Size = NumberSequence.new(0.9, 0)
	Alive.detail(model, function(full)
		dust.Rate = if full then 40 else 8
	end)
	local new: Land = { era = era, center = center, model = model, shards = {}, people = {}, springs = {}, air = air }

	ground(model, "land_isle", center, Lands.RADIUS, 6, grass, 1, soil)
	local path = Hall.disc(model, "Path", Lands.WALK + 7, 0.3, center * CFrame.new(0, 0.05, 0), color:Lerp(WHITE, 0.55))
	Palette.skin(path, Enum.Material.Cobblestone)
	local inner =
		Hall.disc(model, "Path", Lands.WALK - 7, 0.3, center * CFrame.new(0, 0.12, 0), grass:Lerp(WHITE, 0.12))
	Palette.skin(inner, soil)
	local arrive = center * Lands.ARRIVE
	local ring = Hall.disc(model, "Landing", 11, 0.4, arrive * CFrame.new(0, 0.1, 0), color:Lerp(WHITE, 0.55))
	Palette.skin(ring, Enum.Material.Cobblestone)
	local rug = Hall.disc(model, "Landing", 8, 0.4, arrive * CFrame.new(0, 0.2, 0), glow(color))
	rug.Material = Enum.Material.Neon
	Palette.skin(rug, Enum.Material.Fabric) -- con le materie dipinte è un tappeto, non una luce
	local top = center * CFrame.new(0, Lands.RISE, 0)
	local edge = Hall.disc(
		model,
		"PlateauEdge",
		Lands.PLATEAU,
		Lands.RISE,
		top * CFrame.new(0, -Lands.RISE / 2 - 0.4, 0),
		Palette.GOLD
	)
	Palette.skin(edge, Enum.Material.Metal)
	local plateau = Hall.disc(
		model,
		"Plateau",
		Lands.PLATEAU - 1.5,
		Lands.RISE,
		top * CFrame.new(0, -Lands.RISE / 2, 0),
		grass:Lerp(WHITE, 0.22)
	)
	Palette.skin(plateau, soil)
	for step = 1, 2 do -- la scalinata davanti
		local size = Vector3.new(26, Lands.RISE * step / 3, 5)
		local at = Lands.around(0, Lands.PLATEAU + 5.5 - step * 4, size.Y / 2)
		local stair = Hall.part(model, "Stair", size, center * at, color:Lerp(WHITE, 0.4))
		Palette.skin(stair, Enum.Material.Cobblestone)
	end
	Hall.solid(Hall.disc(model, "Core", Lands.CORE, 190, top * CFrame.new(0, 95, 0), WHITE))
	task.wait()
	put(model, `era_{info.id}`, top, Lands.SCENE)
	for _, at in Lands.climb(era) do
		ground(model, "land_step", center * at, 4.2, 1.4, color, 1, soil)
		task.wait()
	end
	local stones, islet = Lands.stones(era)
	for _, at in stones do
		ground(model, "land_step", center * at, 4.2, 1.4, color, 1, soil)
	end
	ground(model, "land_islet", center * islet, 14, 3, grass, 1, soil)
	put(model, `balloon_{info.id}`, center * islet * CFrame.new(-6, 0, -5), 1.6)
	task.wait()
	local ledge, spring = Lands.ledge(era), Lands.spring(era)
	ground(model, "land_ledge", center * ledge, 12, 3, grass, 1, soil)
	-- le molle: quella sulla terrazza riporta sull'isola, l'altra porta in cielo
	for _, each in { { ledge * CFrame.new(0, 0, -6), Vector3.new(0, 104, -44) }, { spring, Vector3.new(0, 108, 0) } } do
		local frame = center * (each[1] :: CFrame)
		if not put(model, "land_bounce", frame, 1, color) then
			Hall.disc(model, "Spring", 4, 1.4, frame * CFrame.new(0, 0.7, 0), "FF5DA2").Material = Enum.Material.Neon
		end
		local launch = frame:VectorToWorldSpace(each[2] :: Vector3)
		table.insert(new.springs, { spot = frame.Position, launch = launch })
	end
	put(model, "land_gate", center * Lands.GATE, 1, color)
	task.wait()
	for index = 1, 8 do
		local at, objectIndex = Lands.statue(era, index)
		local key = Rules.key(Config.objects[objectIndex].id, info.id)
		local find = save.finds[key]
		local frame = center * at
		local foot = Hall.disc(model, "Base", 11, 1.6, frame * CFrame.new(0, 0.6, 0), Palette.GOLD)
		Palette.skin(foot, Enum.Material.Metal)
		local seat = Hall.disc(model, "Base", 9.6, 2, frame * CFrame.new(0, 1, 0), Palette.SNOW)
		Palette.skin(seat, Enum.Material.Marble)
		if Meshes.models[key] then
			local statue = build(key, frame * CFrame.new(0, 2, 0), 3, if find then find.mark else nil)
			if not find then -- da scoprire: solo la sagoma
				for _, piece in statue:GetChildren() :: { any } do
					piece.Color, piece.Material = Color3.fromHex("2A2150"), Enum.Material.SmoothPlastic
					piece.Transparency, piece.Reflectance = 0, 0
				end
			end
			local size = statue:GetExtentsSize()
			statue.Parent = model
			Alive.add(statue)
			tag(statue, if find then Meshes.names[key] else "???", if find then GOLD else WHITE, size.Y / 2 + 4, 75)
			local thick = Vector3.new(size.X * 0.6, size.Y, size.Z * 0.6)
			Hall.solid(Hall.part(model, "StatueSolid", thick, frame * CFrame.new(0, 2 + size.Y / 2, 0), WHITE))
		end
		-- tra una statua e l'altra le piante e gli angoli dell'epoca, mai dove si atterra
		local between = (index % 8) * math.pi / 4
		if index % 8 ~= 0 then
			local spot = center * Lands.around(between, Lands.STATUES + 6, 0) * CFrame.Angles(0, math.pi, 0)
			if index % 2 == 0 then
				put(model, `nook_{info.id}`, spot, 1.5)
			elseif not put(model, `grow_{info.id}`, spot, 1.4) then
				put(model, "tree", spot, 1.8, color)
			end
		end
		task.wait()
	end
	-- chiazze di colore sul prato, e un bosco rado lungo il bordo: mai dove si cammina, si salta o si guarda la scena
	local open: { Vector3 } = { stones[1].Position, ledge.Position, spring.Position, Lands.GATE.Position }
	for index = 1, 22 do
		local angle, far = index * 2.4, 88 + index * 7 % 34
		local spot = Lands.around(angle, far, 0.04 + index % 3 * 0.02)
		local patch = Hall.decorative(
			Hall.disc(
				model,
				"Patch",
				4 + index * 5 % 6,
				0.1,
				center * spot,
				grass:Lerp(if index % 2 == 0 then color else WHITE, 0.22)
			)
		)
		Palette.skin(patch, soil)
		local tree = Lands.around(index * 2 * math.pi / 22 + 0.07, Lands.RADIUS - 6 - index % 3 * 2.5, 0)
		local clear = true
		for _, taken in open do
			clear = clear and ((tree.Position - taken) * Vector3.new(1, 0, 1)).Magnitude > 20
		end
		if clear then
			local size = 0.75 + index * 3 % 5 * 0.14
			local turned = center * tree * CFrame.Angles(0, index * 1.7, 0)
			if not put(model, `grow_{info.id}`, turned, size) then
				put(model, "tree", turned, size, color)
			end
		end
		if index % 4 == 0 then
			task.wait()
		end
	end
	for index = 1, PEOPLE do
		local name = `visitor_{info.id}`
		if Meshes.models[name] then
			local person = build(name, center, 1)
			person.Parent = model
			local words = if index == 1 then TALK[info.id] or HINTS[1] else HINTS[(era + index) % #HINTS + 1]
			tag(person, words, WHITE, 6.4, 46)
			new.people[index] = {
				model = person,
				entry = Alive.entry(person),
				angle = index * 2 * math.pi / PEOPLE + 0.5,
				pace = if index % 2 == 0 then 0.045 else -0.055,
			}
		end
	end
	for index, spot in Lands.shards(era) do
		local home = center * spot
		new.shards[index] = { model = shard(model, home), home = home }
	end
	return new
end

local function body(): (BasePart?, Humanoid?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return nil, nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?, humanoid
end

local function stand(root: BasePart, humanoid: Humanoid): number
	return root.Size.Y / 2 + humanoid.HipHeight
end

local calmSky, calmDecay, calmHaze, calmClock =
	atmosphere.Color, atmosphere.Decay, atmosphere.Density, Lighting.ClockTime
local function paint(era: number?)
	local look = if era then Trip.LOOKS[Config.eras[era].id] else nil
	atmosphere.Color = if look then vivid(Color3.fromHex(look.low)) else calmSky
	atmosphere.Decay = if look then vivid(Color3.fromHex(look.top)) else calmDecay
	atmosphere.Density = if look then 0.3 else calmHaze
	local top = if look then vivid(Color3.fromHex(look.top)) else WHITE
	Lighting.ClockTime = if look and math.max(top.R, top.G, top.B) < 0.25 then 0 else calmClock -- lava e spazio: notte stellata
end

local function clearLand()
	if land then
		land.model:Destroy()
		land = nil
	end
	Visit.at = nil
	hud.Visible = false
	paint(nil)
end

local function finish()
	moving = false
	if Visit.onBusy then
		Visit.onBusy(false)
	end
end

local function collect(now: Land, index: number)
	local item = now.shards[index]
	item.taken = os.clock()
	Net.Shard:FireServer(now.era, index)
	local count = 0
	for each in now.shards do
		local save = Visit.save
		if now.shards[each].taken or save and Rules.hasShard(save, now.era, each) then
			count += 1
		end
	end
	Sound.play("found", 0.9 + count * 0.12)
	Sound.play("sparkle", 1.2)
	Sound.buzz("hit")
	Effects.stars(item.home, ICE, 3)
	Effects.shockwave(CFrame.new(item.home), ICE, 16, 0.6)
	Overlay.flash(ICE, 0.35, 0.35)
	item.model.Parent = nil
	drawGems()
	if count == Lands.COUNT then
		Effects.confetti(item.home, 1.2)
		Effects.party(item.home + Vector3.new(0, 4, 0), 1)
		Sound.play("jackpot")
		Effects.popup(item.home + Vector3.new(0, 5, 0), `AGE EXPLORED! +{Config.shard.golden} GOLDEN THROWS`)
	else
		Effects.popup(item.home + Vector3.new(0, 4, 0), `TIME SHARD {count}/{Lands.COUNT}`)
	end
end

local function toArrival(now: Land, root: BasePart, humanoid: Humanoid)
	root.CFrame = now.center * Lands.ARRIVE * CFrame.new(0, 0.6 + stand(root, humanoid), 0)
	root.AssemblyLinearVelocity = Vector3.zero
end

local springAt = 0
local function live(now: Land, delta: number)
	local root, humanoid = body()
	if not root or not humanoid or (root.Position - now.center.Position).Magnitude > 600 then
		clearLand() -- rinati a casa
		finish()
		return
	end
	local time = workspace:GetServerTimeNow()
	now.air.CFrame = CFrame.new(root.Position + Vector3.new(0, 12, 0))
	local here = now.center:PointToObjectSpace(root.Position)
	if here.Y < ABYSS then
		Overlay.flash(WHITE, 0.5)
		Sound.play("swing", 0.7)
		toArrival(now, root, humanoid)
		return
	end
	for _, spring in now.springs do
		local gap = root.Position - spring.spot
		if Vector3.new(gap.X, 0, gap.Z).Magnitude < 4.6 and gap.Y > 0 and gap.Y < 6 and os.clock() - springAt > 0.6 then
			springAt = os.clock()
			root.AssemblyLinearVelocity = spring.launch
			humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
			Sound.play("swing", 1.5)
			Sound.buzz("hit")
			Effects.shockwave(CFrame.new(spring.spot + Vector3.new(0, 1, 0)), GOLD, 14, 0.5)
			Effects.puff(spring.spot + Vector3.new(0, 1, 0))
		end
	end
	local save = Visit.save
	for index, item in now.shards do
		if item.taken then
			if save and not Rules.hasShard(save, now.era, index) and os.clock() - item.taken > 2 then
				item.taken = nil -- il server non l'ha accettata: riappare
				drawGems()
			end
			continue
		end
		local got = save ~= nil and Rules.hasShard(save, now.era, index)
		if got then
			item.model.Parent = nil
			continue
		end
		item.model.Parent = now.model
		item.model:PivotTo(
			CFrame.new(item.home + Vector3.new(0, math.sin(time * 2 + index) * 0.5, 0))
				* CFrame.Angles(0, time * 1.6, 0)
		)
		if (item.home - root.Position).Magnitude < REACH then
			collect(now, index)
		end
	end
	for _, person in now.people do
		person.angle += person.pace * delta
		local spot = now.center * Lands.around(person.angle, Lands.WALK, 0.3)
		local face = if person.pace > 0 then math.pi / 2 else -math.pi / 2
		local near = (spot.Position - root.Position).Magnitude < 14
		if near then -- si ferma e saluta chi passa
			person.angle -= person.pace * delta
			local to = spot:PointToObjectSpace(root.Position)
			face = math.atan2(to.X, to.Z)
		end
		local hop = if near then math.abs(math.sin(time * 6)) * 0.8 else 0
		person.model:PivotTo(spot * CFrame.new(0, hop, 0) * CFrame.Angles(0, face, 0))
		Alive.pose(person.entry, if near then 0 else time)
	end
end
RunService.Heartbeat:Connect(function(delta)
	if land and Visit.at and not moving then
		live(land, delta)
	end
end)

function Visit.go(era: number)
	local save = Visit.save
	local root, humanoid = body()
	local character = player.Character
	if moving or Visit.at or not save or not root or not humanoid or not character or not Rules.landOpen(save, era) then
		return
	end
	moving = true
	if Visit.onBusy then
		Visit.onBusy(true)
	end
	local info = Config.eras[era]
	local color = Color3.fromHex(info.color)
	local tall = stand(root, humanoid)
	local plot = Effects.plotOf(player.UserId)
	local index = tonumber(string.match(if plot then plot.Name else "", "%d+")) or 1
	local turn = CFrame.Angles(0, (index - 1) * 2 * math.pi / Config.maxPlayers, 0)
	root.Anchored = true
	local ok, problem = pcall(function()
		-- ai piedi del Portale: la luce lo solleva a spirale, sempre più in fretta, fin dentro
		Overlay.flash(WHITE, 0.4)
		Overlay.bars(true)
		Effects.tintRift(color, 7)
		Sound.play("riser", 0.8)
		local foot = turn * CFrame.new(0, 11 + tall, 34)
		local core = Effects.front().Position
		Effects.shockwave(foot * CFrame.new(0, -tall, 0), color, 18, 0.8)
		Effects.animate(2.1, function(progress, time)
			local up = Cinematic.smooth(progress) ^ 1.7
			local angle = progress ^ 2 * 9
			local wide = 7 * math.sin(progress * math.pi)
			local spot = foot.Position:Lerp(core, up)
				+ turn:VectorToWorldSpace(Vector3.new(math.sin(angle) * wide, 0, math.cos(angle) * wide * 0.4))
			root.CFrame = CFrame.new(spot) * turn * CFrame.Angles(-0.5 * up, angle, 0)
			local eye = turn * CFrame.new(math.sin(time) * 5, 14 + up * 38, 74 - up * 26)
			Cinematic.shoot(CFrame.lookAt(eye.Position, spot:Lerp(core, 0.25)), 62 + 22 * up)
			Effects.shake = math.max(Effects.shake, up * 0.5)
		end)
		Effects.swallow(color)
		Sound.play("boom")
		Sound.buzz("boom")
		Overlay.flash(WHITE, 0.6)

		local made: Land?
		local raising = task.spawn(function()
			made = raise(era, save)
		end)
		local throw: Net.Throw = {
			userId = player.UserId,
			object = "",
			era = era,
			stage = 1,
			years = info.to,
			perfect = false,
			frame = false,
			size = 1,
			mark = 1,
			isNew = false,
			first = false,
			full = false,
			golden = false,
			clicks = 0,
			copies = 1,
			rarity = 1,
			luck = 1,
		}
		banner.TextColor3, row.Visible, exit.Visible, hud.Visible = WHITE, false, false, true
		Trip.run(throw, 2 + 0.4 * era, 0, Cinematic.shoot, function(now, years)
			banner.Text = `{EconomyMath.formatNumber(years)} YEAR{if years == 1 then "" else "S"} {Rules.side(era)}`
			banner.TextColor3 = Color3.fromHex(Config.eras[now].color):Lerp(WHITE, 0.4)
		end, Aim.double(character))
		while not made and coroutine.status(raising) ~= "dead" do
			task.wait()
		end
		assert(made, "isola non costruita")
		land, Visit.at = made, era
		made.model.Parent = workspace
		paint(era)

		-- l'arrivo: giù dal cielo sull'isola, con la camera che la mostra tutta
		banner.Text, banner.TextColor3 = string.upper(info.name), color:Lerp(WHITE, 0.4)
		Ui.letters(banner, "unfold")
		Overlay.streak(color)
		Sound.play("era", 0.8)
		local spot = made.center * Lands.ARRIVE * CFrame.new(0, 0.6 + tall, 0)
		local landed = false
		Effects.animate(3.4, function(progress)
			local fall = 1 - math.min(progress / 0.72, 1) ^ 2
			root.CFrame = spot * CFrame.new(0, 120 * fall, 0) * CFrame.Angles(-1.1 * math.min(fall * 3, 1), 0, 0)
			if fall == 0 and not landed then
				landed = true
				Effects.shake = 1
				Effects.shockwave(spot * CFrame.new(0, 0.3 - tall, 0), color, 30, 0.8)
				Effects.puff(spot.Position)
				Effects.stars(spot.Position, color, 3)
				Sound.play("slam")
				Sound.play("bell", 1.1)
				Sound.buzz("hit")
			end
			local near = Cinematic.smooth(progress / 0.85)
			local wide = made.center
				* CFrame.Angles(0, 1.5 * (1 - near), 0)
				* CFrame.new(0, 120 - 107 * near, 250 - 134 * near)
			local goal = made.center * Vector3.new(0, 30, 0)
			Cinematic.shoot(
				CFrame.lookAt(wide.Position, goal:Lerp(spot.Position + Vector3.new(0, 4, 0), near * 0.75)),
				70
			)
		end)
		root.CFrame = spot
	end)
	root.Anchored = false
	Overlay.bars(false)
	if ok then
		Cinematic.restore(CFrame.lookAt((root.CFrame * CFrame.new(0, 5, 14)).Position, root.Position))
		drawGems()
		row.Visible, exit.Visible, hud.Visible = true, true, true
		Ui.pop(row, 0.3)
		Ui.pop(exit, 0.3)
		moving = false
	else
		warn(problem)
		clearLand()
		Visit.home(root, tall)
		finish()
	end
end

-- Sulla propria pedana di lancio.
function Visit.home(root: BasePart, tall: number)
	local plot = Effects.plotOf(player.UserId)
	local index = tonumber(string.match(if plot then plot.Name else "", "%d+")) or 1
	local deck = Hall.origin(index) * CFrame.new(0, 1 + tall, Hall.DEPTH / 2 + Hall.DECK / 2 + 2)
	root.CFrame = deck
	root.AssemblyLinearVelocity = Vector3.zero
	Cinematic.restore(CFrame.lookAt((deck * CFrame.new(0, 5, 14)).Position, deck.Position))
end

function Visit.leave()
	local root, humanoid = body()
	if moving or not Visit.at or not root or not humanoid then
		return
	end
	moving = true
	exit.Visible, row.Visible = false, false
	local tall = stand(root, humanoid)
	root.Anchored = true
	Sound.play("riser", 1.6)
	Effects.shockwave(root.CFrame * CFrame.new(0, -tall, 0), GOLD, 20, 0.7)
	local from = root.CFrame
	local ok, problem = pcall(Effects.animate, 1.1, function(progress: number)
		local up = progress ^ 2.4
		root.CFrame = from * CFrame.new(0, up * 90, 0) * CFrame.Angles(0, progress ^ 2 * 14, 0)
		Cinematic.shoot(CFrame.lookAt((from * CFrame.new(0, 5, 17)).Position, root.Position), 70 + 12 * up)
	end)
	Overlay.flash(WHITE, 0.7)
	Sound.play("swing", 0.8)
	clearLand()
	Visit.home(root, tall)
	root.Anchored = false
	local deck = root.CFrame
	Effects.shockwave(deck * CFrame.new(0, 0.3 - tall, 0), GOLD, 18, 0.7)
	Effects.puff(deck.Position)
	finish()
	if not ok then
		warn(problem)
	end
end
exit.Activated:Connect(Visit.leave)

-- La scelta dell'epoca: una carta per ognuna, con le schegge già trovate.
function Visit.open()
	local save = Visit.save
	if not save or moving or Visit.at then
		return
	end
	local panel, close = Ui.panel("VisitPanel", "TIME TRAVEL", Ui.PURPLE, "icon_lift", "🌀")
	local note = Ui.text(panel, 0.5, 0.03, 0.42, 0.085)
	note.Text = "Walk through time and find 5 shards in each age"
	local last = if Rules.crossed(save) then #Config.eras else Config.past -- il futuro non si nomina prima di averlo raggiunto
	local rows = math.ceil(last / 4)
	local pages = math.max(rows / 2, 1)
	local shelf = Ui.shelf(panel, UDim2.fromScale(0.018, 0.18), UDim2.fromScale(0.964, 0.79), pages)
	for era, info in table.move(Config.eras, 1, last, 1, {}) do
		local open = Rules.landOpen(save, era)
		local color = Color3.fromHex(info.color)
		local card = Ui.button(
			shelf,
			`Land{era}`,
			UDim2.fromScale((era - 1) % 4 * 0.2425 + 0.008, ((era - 1) // 4 + 0.03) / rows),
			UDim2.fromScale(0.228, 0.92 / rows),
			if open then color:Lerp(Ui.DARK, 0.15) else Ui.SLATE,
			0.08
		)
		if Meshes.models[`visitor_{info.id}`] then
			Ui.icon(card, `visitor_{info.id}`, 1, 0.56, not open)
		end
		Ui.title(card, 0.04, 0.5, 0.92, 0.2).Text = info.name
		local line = Ui.text(card, 0.04, 0.72, 0.92, 0.2)
		if open then
			local count = Rules.shards(save, era)
			line.Text = string.rep("◆", count) .. string.rep("◇", Lands.COUNT - count)
			line.TextColor3 = if count == Lands.COUNT then GOLD else ICE
		else
			line.Text = "Throw into this age first"
		end
		card.Activated:Connect(function()
			if open then
				close()
				task.spawn(Visit.go, era)
			else
				Sound.play("nope")
			end
		end)
	end
end

-- Ai piedi del Portale, e accanto al cancello di ogni isola.
local function prompt(
	position: Vector3,
	action: string,
	object: string,
	distance: number,
	act: () -> ()
): ProximityPrompt
	local spot = Instance.new("Attachment")
	local new = Instance.new("ProximityPrompt")
	new.ActionText, new.ObjectText = action, object
	new.KeyboardKeyCode, new.GamepadKeyCode = Enum.KeyCode.F, Enum.KeyCode.ButtonX
	new.MaxActivationDistance = distance
	new.RequiresLineOfSight = false
	new.Parent = spot
	spot.Parent = workspace.Terrain
	spot.WorldPosition = position
	new.Triggered:Connect(function()
		if not Ui.isPanelOpen() then
			act()
		end
	end)
	return new
end
prompt(Vector3.new(0, 14, 0), "Walk through time", "Time Portal", 46, Visit.open)
for era in Config.eras do
	prompt(
		(Lands.center(era) * Lands.GATE * CFrame.new(0, 5, 0)).Position,
		"Back to the museum",
		"Time Gate",
		12,
		Visit.leave
	)
end

return Visit
