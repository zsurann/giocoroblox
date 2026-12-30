--!strict
-- Il recinto: le creature del tempo che rendono, vive. Il server scrive chi c'è (attributo "Keys"), ogni client le fa camminare per
-- conto suo: nessuna fisica, nessun traffico. Le proprie si vedono sempre, quelle degli altri a seconda del dispositivo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Alive = require(script.Parent.Alive)
local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Parent.Effects)
local Flair = require(script.Parent.Flair)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Museum = require(script.Parent.Museum)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Kit = require(script.Parent.StageKit)
local Ui = require(script.Parent.Ui)

local TOUCH = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local SIGHT = if TOUCH then 300 else 520
local CROWD = if TOUCH then 12 else 24 -- creature disegnate nel recinto di un altro, le più rare prima
local SCALE = 0.8 -- la più comune nel recinto; le rare crescono con Rules.grandeur
local PAY = 4 -- secondi fra un salto e l'altro, con i soldi che ne escono
local GREET = 20 -- ogni quanto una creatura risaluta il padrone
local TURN = math.pi * 2
local GREEN = Color3.fromHex("7CFF6B")

local FELICE = 2.2 -- quanto dura la festa dopo un salto

-- Come si muove ogni specie: velocità, passi al secondo, prontezza nel girarsi, e la posa a un certo punto del passo.
-- `stir`: 0 ferma, 1 in piena corsa. `bank`: quanto sta curvando.
type Gait =
	{ speed: number, beat: number, nimble: number, pose: (stride: number, stir: number, bank: number) -> CFrame }
local GAITS: { [string]: Gait } = {
	scurry = { -- zampettio fitto, muso basso; da ferma annusa
		speed = 9,
		beat = 2.4,
		nimble = 7,
		pose = function(stride, stir, bank)
			local quick = math.sin(stride * TURN)
			return CFrame.new(0, math.abs(quick) * 0.22 * stir, 0)
				* CFrame.Angles(
					0.07 * stir + math.sin(stride * 9) * 0.025 * (1 - stir),
					0,
					quick * 0.08 * stir - bank * 0.12
				)
		end,
	},
	flap = { -- in volo radente quando va, a terra quando si riposa; in curva si piega
		speed = 8,
		beat = 1.1,
		nimble = 3.6,
		pose = function(stride, stir, bank)
			return CFrame.new(0, (2.2 + math.sin(stride * TURN) * 0.5) * stir, 0)
				* CFrame.Angles(0.2 * stir, 0, -bank * 0.5 + math.sin(stride * 4) * 0.03 * (1 - stir))
		end,
	},
	bound = { -- balzi lunghi: su di muso, giù di muso
		speed = 11,
		beat = 1.35,
		nimble = 5,
		pose = function(stride, stir, bank)
			local at = stride % 1
			local up = math.sin(at * math.pi)
			return CFrame.new(0, up * 1.7 * stir, 0)
				* CFrame.Angles(
					-math.cos(at * math.pi) * 0.26 * stir,
					0,
					-bank * 0.2 + math.sin(stride * 3) * 0.03 * (1 - stir)
				)
		end,
	},
	float = { -- nuota nell'aria, sempre
		speed = 4.5,
		beat = 0.32,
		nimble = 1.8,
		pose = function(stride, stir, bank)
			return CFrame.new(0, 1.5 + math.sin(stride * TURN) * 0.55, 0)
				* CFrame.Angles(
					math.cos(stride * TURN) * 0.1 + 0.08 * stir,
					0,
					-bank * 0.35 + math.sin(stride * TURN * 0.5) * 0.06
				)
		end,
	},
	stomp = { -- un passo alla volta, tutto il peso da un lato all'altro
		speed = 3.8,
		beat = 0.75,
		nimble = 1.6,
		pose = function(stride, stir, _bank)
			local sway = math.sin(stride * TURN)
			return CFrame.new(sway * 0.16 * stir, math.abs(sway) * 0.24 * stir, 0)
				* CFrame.Angles(
					math.sin(stride * TURN * 2) * 0.025 * stir,
					0,
					sway * 0.085 * stir + math.sin(stride * 2) * 0.02 * (1 - stir)
				)
		end,
	},
}

type Beast = {
	key: string,
	find: Rules.Find,
	model: Model,
	entry: any,
	gait: Gait,
	scale: number,
	radius: number,
	height: number,
	at: Vector3, -- nel recinto: x, 0, z
	goal: Vector3?,
	turn: number,
	face: number?, -- dove guarda da ferma
	wait: number,
	stride: number,
	stir: number,
	bank: number,
	quick: number, -- ognuna ha il suo passo
	pay: number,
	leap: number, -- quando è partito l'ultimo salto
	joy: number, -- fino a quando fa festa
	greeted: number,
	busy: boolean, -- la muove qualcun altro: sta cadendo dal cielo
}
type Pen = {
	plot: Instance,
	finds: Instance,
	spot: Instance,
	origin: CFrame,
	folder: Folder,
	beasts: { [string]: Beast },
	shown: boolean,
	settled: boolean, -- chi entra da adesso in poi arriva in scena, non è un caricamento
	stale: boolean,
}

local Pen = {}
local player = Players.LocalPlayer
local pens: { Pen } = {}
local random = Random.new()

local function isMine(pen: Pen): boolean
	return pen.plot:GetAttribute("Owner") == player.UserId
end

local function place(pen: Pen, beast: Beast): CFrame
	return pen.origin * CFrame.new(beast.at.X, Hall.GRASS, beast.at.Z)
end

-- Libero da stagno, tane e clessidra. Con `from` anche tutta la strada per arrivarci.
local function free(at: Vector3, radius: number, from: Vector3?): boolean
	if math.abs(at.X) > Hall.PEN.X - radius or math.abs(at.Z) > Hall.PEN.Z - radius then
		return false
	end
	-- la strada si accontenta del margine con cui si viene scansati (live), o i grandi spinti vicino restano fermi
	local clear = if from then radius * 0.75 else radius
	for _, nook in Hall.NOOKS do
		local center = Vector3.new(nook.X, 0, nook.Y)
		local near = at
		if from then
			local way = at - from
			near = from + way * math.clamp((center - from):Dot(way) / math.max(way:Dot(way), 0.01), 0, 1)
		end
		if (center - near).Magnitude < nook.Z + clear then
			return false
		end
	end
	return true
end

local function wander(radius: number, from: Vector3?): Vector3?
	for _ = 1, 14 do
		local x, z = Hall.PEN.X - radius, Hall.PEN.Z - radius
		local at = Vector3.new(random:NextNumber(-x, x), 0, random:NextNumber(-z, z))
		if from and (at - from).Magnitude > 34 then -- passeggiate brevi: si resta a guardarle
			at = from + (at - from).Unit * random:NextNumber(12, 34)
		end
		if free(at, radius, from) then
			return at
		end
	end
	return nil
end

-- Quanto rende al secondo una creatura del proprio recinto, con tutti i bonus.
local function worth(beast: Beast): number
	local object, era = Rules.parse(beast.key)
	if not object or not era then
		return 0
	end
	return Rules.findIncome(object, era, beast.find)
		* Effects.multiplier
		* (Effects.setBonus[era] or 1)
		* Effects.penBoost
end

local function sign(beast: Beast, mine: boolean)
	local root = beast.entry.root :: BasePart
	local find = beast.find
	local color = Color3.fromHex(Rules.color(find.size, find.mark))
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.fromScale(11, if mine then 5.4 else 4)
	local above = beast.model:GetPivot().Position.Y + beast.height - root.Position.Y
	gui.StudsOffsetWorldSpace = Vector3.new(0, above + gui.Size.Height.Scale / 2 + 0.4, 0)
	gui.MaxDistance = if TOUCH then 42 else 58
	gui.LightInfluence = 0
	local rare = Rules.title(find.size, find.mark)
	Hall.label(gui, rare, 0, 0.24).TextColor3 = color
	Hall.label(gui, Rules.creatureName(beast.key), 0.25, 0.3)
	Hall.label(
		gui,
		`1 in {EconomyMath.formatNumber(math.round(Rules.rarity(find.size, find.mark, beast.key)))}`,
		0.55,
		0.2
	).TextColor3 =
		color
	if mine then
		local cash = Hall.label(gui, "", 0.76, 0.24)
		cash.Name, cash.TextColor3 = "Cash", GREEN
	end
	gui.Parent = root
	Museum.sparkle(root, math.max(find.size, find.mark), color, beast.model:GetPivot())
end

local function drop(pen: Pen, beast: Beast)
	if pen.beasts[beast.key] == beast then
		pen.beasts[beast.key] = nil
	end
	beast.model:Destroy()
end

local function raise(pen: Pen, key: string, find: Rules.Find, at: Vector3?): Beast
	local _, era = Rules.parse(key)
	local scale = SCALE * Rules.grandeur(find.size, find.mark)
	local model = Builder.creature(key, CFrame.identity, scale, find.mark, true)
	local extents = model:GetExtentsSize()
	local radius = math.clamp(math.max(extents.X, extents.Z) * 0.5, 1.4, 10)
	local gait = GAITS[Config.pals[era or 1].gait]
	local now = os.clock()
	local beast: Beast = {
		key = key,
		find = find,
		model = model,
		entry = nil,
		gait = gait,
		scale = scale,
		radius = radius,
		height = extents.Y,
		at = at or wander(radius) or Vector3.zero,
		goal = nil,
		turn = random:NextNumber(-math.pi, math.pi),
		face = nil,
		wait = now + random:NextNumber(0, 3),
		stride = random:NextNumber(0, 10),
		stir = 0,
		bank = 0,
		quick = random:NextNumber(0.85, 1.15) * (1.15 - 0.12 * find.size),
		pay = now + random:NextNumber(1, PAY + 1),
		leap = -1,
		joy = 0,
		greeted = -GREET,
		busy = false,
	}
	model:PivotTo(place(pen, beast))
	model.Parent = pen.folder
	beast.entry = Alive.add(model, true)
	sign(beast, isMine(pen))
	pen.beasts[key] = beast
	return beast
end

-- Appena nata: cade dal cielo sul nido, saluta e va a conoscere le altre, che saltano per l'impatto.
local function arrive(pen: Pen, beast: Beast)
	beast.busy, beast.at, beast.turn = true, Hall.NEST.Position * Vector3.new(1, 0, 1), 0
	local home = pen.origin * Hall.NEST
	beast.model:PivotTo(home * CFrame.new(0, 90, 0))
	Effects.slam(beast.model, home, isMine(pen))
	local now = os.clock()
	beast.busy, beast.joy, beast.wait, beast.face = false, now + 1.4, now + 2, 0
	for _, other in pen.beasts do
		if other ~= beast then
			other.leap = now + (other.at - beast.at).Magnitude / 60
		end
	end
	if isMine(pen) then
		local top = home.Position + Vector3.new(0, beast.height + 2, 0)
		Effects.popup(top, `+${EconomyMath.formatNumber(worth(beast))}/s`)
	end
end

-- Mette in scena chi deve esserci e toglie chi non c'è più.
local function read(pen: Pen)
	pen.stale = false
	local mine = isMine(pen)
	local keys: { string } = {}
	local wanted: { [string]: Rules.Find } = {}
	for key in string.gmatch((pen.spot:GetAttribute("Keys") or "") :: string, "[^,]+") do
		local find = Hall.read(pen.finds:GetAttribute(key))
		if find and Rules.parse(key) then
			table.insert(keys, key)
			wanted[key] = find
		end
	end
	if not mine and #keys > (if Alive.light then 6 else CROWD) then
		table.sort(keys, function(a, b)
			local one, two = wanted[a], wanted[b]
			return Rules.rarity(one.size, one.mark, a) > Rules.rarity(two.size, two.mark, b)
		end)
		for index = #keys, (if Alive.light then 6 else CROWD) + 1, -1 do
			wanted[table.remove(keys, index) :: string] = nil
		end
	end
	local settled = pen.settled and pen.shown
	for key, beast in table.clone(pen.beasts) do
		local find = wanted[key]
		if not find then
			if settled and not beast.busy then
				Flair.sands(place(pen, beast).Position, false, beast.radius)
			end
			drop(pen, beast)
		elseif find.size ~= beast.find.size or find.mark ~= beast.find.mark then -- più rara: rinasce dov'era
			drop(pen, beast)
			local new = raise(pen, key, find, beast.at)
			if key == Effects.awaiting then
				task.spawn(arrive, pen, new)
			elseif settled then
				new.joy = os.clock() + 1.5
				Flair.sands(place(pen, new).Position, true, new.radius)
			end
		else
			if find.copies > beast.find.copies and settled then
				beast.joy = os.clock() + 1.2 -- una copia in più: salta di gioia
				Effects.stars(place(pen, beast).Position + Vector3.new(0, beast.height, 0), GREEN, 0.8)
			end
			beast.find = find
		end
	end
	for _, key in keys do
		if not pen.beasts[key] then
			local new = raise(pen, key, wanted[key])
			if key == Effects.awaiting and mine then
				task.spawn(arrive, pen, new)
			elseif settled then -- esce dal Libro del Tempo in un vortice di sabbia
				new.joy = os.clock() + 1.2
				Flair.sands(place(pen, new).Position, true, new.radius)
				if mine then
					Sound.play("pop", 1.2, 0.7)
				end
			end
		end
	end
	pen.settled = true
end

local function watch(index: number)
	local plot = workspace:WaitForChild("Map"):WaitForChild(`Plot{index}`)
	local folder = Instance.new("Folder")
	folder.Name = "Creatures"
	folder.Parent = plot
	local pen: Pen = {
		plot = plot,
		finds = plot:WaitForChild("Finds"),
		spot = plot:WaitForChild("Pen"),
		origin = Hall.origin(index),
		folder = folder,
		beasts = {},
		shown = false,
		settled = false,
		stale = true,
	}
	pens[index] = pen
	local function stale()
		pen.stale = true
	end
	pen.spot:GetAttributeChangedSignal("Keys"):Connect(stale)
	pen.finds.AttributeChanged:Connect(stale)
	plot:GetAttributeChangedSignal("Owner"):Connect(function() -- un altro museo: si ricomincia senza scene
		pen.settled = false
		stale()
	end)
end
for index = 1, Config.maxPlayers do
	task.spawn(watch, index)
end

-- Quanto è alto e girato chi sta saltando adesso.
local LEAP = 0.55
local function jump(beast: Beast, now: number): CFrame
	local progress = (now - beast.leap) / LEAP
	if progress > 0 and progress < 1 then
		return CFrame.new(0, math.sin(progress * math.pi) * (1.6 + 0.8 * beast.scale), 0)
			* CFrame.Angles(0, TURN * Kit.smooth(progress), 0)
	elseif now < beast.joy then
		return CFrame.new(0, math.abs(math.sin(now * 8)) * 1.6, 0) * CFrame.Angles(0, 0, math.sin(now * 8) * 0.12)
	end
	return CFrame.identity
end

-- Un passo di vita: decide, si gira, va, si scansa.
local function live(pen: Pen, beast: Beast, now: number, delta: number, master: Vector3?)
	local gait = beast.gait
	local want: number? = beast.face
	local pace = 0
	local calm = now >= beast.joy
	if master and calm and now - beast.greeted > GREET then
		local gap = master - beast.at
		if gap.Magnitude < 13 + beast.radius then -- il padrone è qui: si ferma, lo guarda e gli fa festa
			beast.greeted, beast.goal, beast.wait = now, nil, now + 3.2
			beast.face, beast.leap = math.atan2(gap.X, gap.Z), now + 0.35
		end
	end
	local goal = beast.goal
	if goal then
		local gap = goal - beast.at
		if gap.Magnitude < 1 then
			beast.goal, beast.wait = nil, now + random:NextNumber(1.5, 6)
		else
			local angle = math.atan2(gap.X, gap.Z)
			want = angle
			local off = math.cos(angle - beast.turn)
			pace = math.clamp(off, 0.12, 1) * math.min(gap.Magnitude / 4 + 0.25, 1) -- rallenta in curva e all'arrivo
		end
	elseif now > beast.wait and calm then
		if random:NextNumber() < 0.35 then -- resta lì e guarda da un'altra parte
			beast.face, beast.wait = beast.turn + random:NextNumber(-1.6, 1.6), now + random:NextNumber(1.5, 3.5)
		else
			beast.goal, beast.face = wander(beast.radius, beast.at), nil
			beast.wait = now + 1
		end
	end
	beast.stir += (pace - beast.stir) * (1 - math.exp(-4 * delta))
	local swing = 0
	if want then
		swing = (want - beast.turn + math.pi) % TURN - math.pi
		beast.turn += swing * (1 - math.exp(-gait.nimble * 0.6 * delta))
	end
	beast.bank += (math.clamp(swing, -1, 1) * beast.stir - beast.bank) * (1 - math.exp(-5 * delta))
	beast.stride += delta * gait.beat * beast.quick * (0.35 + 0.65 * beast.stir)
	local speed = gait.speed * beast.quick * (0.7 + 0.3 * beast.scale)
	local at = beast.at + Vector3.new(math.sin(beast.turn), 0, math.cos(beast.turn)) * speed * beast.stir * delta
	for _, other in pen.beasts do
		if other ~= beast then
			local gap = at - other.at
			local near = (beast.radius + other.radius) * 0.85
			local far = gap.Magnitude
			if far < near then
				local way = if far > 0.01 then gap / far else Vector3.xAxis
				at += way * (near - far) * math.min(delta * 2.5, 1) -- con garbo: si fanno posto
			end
		end
	end
	for _, nook in Hall.NOOKS do
		local gap = at - Vector3.new(nook.X, 0, nook.Y)
		local near = nook.Z + beast.radius * 0.8
		if gap.Magnitude < near and gap.Magnitude > 0.01 then
			at += gap.Unit * (near - gap.Magnitude) * math.min(delta * 4, 1)
		end
	end
	local x, z = Hall.PEN.X - beast.radius, Hall.PEN.Z - beast.radius
	beast.at = Vector3.new(math.clamp(at.X, -x, x), 0, math.clamp(at.Z, -z, z))
end

local frame = 0
RunService.RenderStepped:Connect(function(delta)
	frame += 1
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local real = camera.CFrame.Position
	local eye = Museum.eye()
	local away = math.abs(real.Y) > 1000 -- si sta guardando un lancio: qui nessuno le vede
	local now = os.clock()
	delta = math.min(delta, 0.1)
	for index, pen in pens do
		local mine = isMine(pen)
		local distance = ((pen.origin.Position - eye) * Vector3.new(1, 0, 1)).Magnitude
		local shown = Hall.level(eye.Y) == 1 and distance < SIGHT or mine and Effects.awaiting ~= nil
		if shown ~= pen.shown then
			pen.shown = shown
			pen.folder.Parent = if shown then pen.plot else nil
		end
		if not shown then
			continue
		end
		if pen.stale and (mine or (frame + index) % 5 == 0) then
			read(pen)
		end
		if away or distance > 190 and (frame + index) % 3 ~= 0 then
			continue -- da lontano bastano meno fotogrammi
		end
		local character = player.Character
		local master = if mine and character
			then pen.origin:PointToObjectSpace(character:GetPivot().Position) * Vector3.new(1, 0, 1)
			else nil
		local step = if distance > 190 then delta * 3 else delta
		for _, beast in pen.beasts do
			if beast.busy then
				continue
			end
			live(pen, beast, now, step, master)
			local species = beast.gait
			local own = beast.entry.pet ~= nil -- ha le sue animazioni: del passo gli serve solo la quota di volo
			local pose = if own
				then CFrame.new(
					0,
					if species == GAITS.flap then 2.2 * beast.stir elseif species == GAITS.float then 1.5 else 0,
					0
				) * CFrame.Angles(0, 0, -beast.bank * 0.2)
				else species.pose(beast.stride, beast.stir, beast.bank)
			if own then
				local happy = now < beast.joy or now >= beast.leap and now - beast.leap < FELICE
				local flies = species == GAITS.flap or species == GAITS.float
				local going = if beast.stir > 0.15 then (if flies then "volo" else "passo") else "idle"
				Alive.play(beast.entry, if happy and not Ui.calm() then "felice" else going, now)
			end
			local pivot = place(pen, beast) * CFrame.Angles(0, beast.turn, 0) * jump(beast, now) * pose
			Alive.drive(beast.entry, pivot, now)
			if mine and now > beast.pay then
				beast.pay = now + PAY
				if (pivot.Position - real).Magnitude < 70 then
					beast.leap = now
					local cash = worth(beast)
					Effects.popup(
						pivot.Position + Vector3.new(0, beast.height + 1, 0),
						`+${EconomyMath.formatNumber(cash * PAY)}`
					)
					local label = beast.model:FindFirstChild("Cash", true) :: TextLabel?
					if label then
						label.Text = `${EconomyMath.formatNumber(cash)}/s`
					end
				end
			end
		end
	end
	Alive.flush()
end)

-- Aspetta che la creatura del lancio in corso sia nel proprio recinto. Se non c'è posto arriva lo stesso, saluta e torna sabbia.
-- Restituisce il nido, e se è rimasta.
function Pen.await(key: string, seconds: number): (CFrame?, boolean)
	local deadline = os.clock() + seconds
	repeat
		for _, pen in pens do
			if isMine(pen) then
				if pen.beasts[key] then
					return pen.origin * Hall.NEST, true
				end
				local find = Hall.read(pen.finds:GetAttribute(key))
				if find and not pen.stale and not pen.beasts[key] then
					task.spawn(function()
						local guest = raise(pen, key, find)
						pen.beasts[key] = nil -- è solo di passaggio: chi legge il recinto non deve toccarla
						arrive(pen, guest)
						local nest = pen.origin * Hall.NEST
						Alive.play(guest.entry, "felice", os.clock())
						Effects.animate(FELICE, function(_, time)
							Alive.drive(
								guest.entry,
								nest * jump(guest, os.clock()) * guest.gait.pose(time, 0, 0),
								os.clock()
							)
							Alive.flush()
						end)
						Flair.sands(nest.Position, false, guest.radius)
						guest.model:Destroy()
					end)
					return pen.origin * Hall.NEST, false
				end
			end
		end
		task.wait()
	until os.clock() > deadline
	return nil, false
end

-- Le creature ferme si voltano verso chi passa accanto al recinto (Ambient).
function Pen.notice(at: Vector3)
	local now = os.clock()
	for _, pen in pens do
		if not pen.shown then
			continue
		end
		local spot = pen.origin:PointToObjectSpace(at)
		if math.abs(spot.X) > Hall.PEN.X + 14 or math.abs(spot.Z) > Hall.PEN.Z + 14 or math.abs(spot.Y) > 14 then
			continue
		end
		for _, beast in pen.beasts do
			local gap = Vector3.new(spot.X, 0, spot.Z) - beast.at
			if not beast.busy and not beast.goal and now > beast.joy and gap.Magnitude < 18 + beast.radius then
				beast.face, beast.wait = math.atan2(gap.X, gap.Z), math.max(beast.wait, now + 1.2)
			end
		end
	end
end

-- Tutte le proprie creature fanno festa.
function Pen.cheer()
	local now = os.clock()
	for _, pen in pens do
		if isMine(pen) then
			for _, beast in pen.beasts do
				beast.leap = now + random:NextNumber(0, 0.5)
			end
		end
	end
end

return Pen
