--!strict
-- I momenti che si ricordano, girati come scene di un film: l'ingresso nel gioco, la rinascita, il Portale del Futuro che si apre.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Aim = require(script.Parent.Aim)
local Alive = require(script.Parent.Alive)
local Cinematic = require(script.Parent.Cinematic)
local Effects = require(script.Parent.Effects)
local Flair = require(script.Parent.Flair)
local Lens = require(script.Parent.Lens)
local Overlay = require(script.Parent.Overlay)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local build = require(Shared.ModelBuilder).build

local OPENING = 2.6
local HIT, BACK, LONG = 3.2, 4.7, 5.8 -- secondi: il colpo, il mondo che torna, la fine
local DAYS = 48 -- le ore che scorrono all'indietro mentre si rinasce

local Moments = {
	onBusy = nil :: ((boolean) -> ())?,
}

local smooth = Cinematic.smooth

local headline = Ui.title(Ui.gui, 0.1, 0.12, 0.8, 0.2)
local caption = Ui.title(Ui.gui, 0.2, 0.32, 0.6, 0.1)
headline.Visible, caption.Visible = false, false

local function body(): (Model?, BasePart?)
	local character = Players.LocalPlayer.Character
	return character, character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- La camera di gioco dietro a chi sta in `spot`.
local function behind(spot: CFrame): CFrame
	return CFrame.lookAt((spot * CFrame.new(0, 5, 14)).Position, spot.Position + Vector3.new(0, 1.5, 0))
end

-- L'ingresso: dall'alto sopra il Portale la camera scende a spirale fin dietro al giocatore.
-- Si interrompe appena `free` dice di no: nessuno deve aspettare per giocare.
function Moments.opening(free: () -> boolean)
	local _, root = body()
	if not root or Lens.calm then
		return
	end
	local core = Effects.target(1).Position
	Lens.look("travel")
	local start = os.clock()
	while free() and root.Parent do
		local at = math.min((os.clock() - start) / OPENING, 1)
		local ease = smooth(smooth(at))
		local home = behind(root.CFrame)
		local flat = (home.Position - core) * Vector3.new(1, 0, 1)
		local angle = math.atan2(flat.X, flat.Z) + 1.7 * (1 - ease)
		local radius = 95 + (flat.Magnitude - 95) * ease
		local eye = Vector3.new(core.X + math.sin(angle) * radius, 0, core.Z + math.cos(angle) * radius)
		eye += Vector3.yAxis * (core.Y + 42 + (home.Y - core.Y - 42) * ease)
		local gaze = CFrame.lookAt(eye, core:Lerp(root.Position + Vector3.new(0, 1.5, 0), smooth(at * 1.25 - 0.25)))
		Cinematic.shoot(gaze, 58 + 12 * ease)
		if at == 1 then
			break
		end
		RunService.RenderStepped:Wait()
	end
	if free() and root.Parent then
		Cinematic.restore(behind(root.CFrame))
	else -- la scena nuova ha già la sua camera
		Lens.look(nil)
		local camera = workspace.CurrentCamera
		if camera and Ui.isPanelOpen() then
			Cinematic.restore(camera.CFrame)
		end
	end
end

local function hit(title: string, text: string, color: Color3)
	Overlay.bars(true)
	Overlay.focus(false)
	Overlay.flash(color:Lerp(Ui.WHITE, 0.5), 0.5)
	Overlay.streak(color, 0.6)
	Lens.look("burst", color, 0.1)
	Lens.pulse(10)
	Effects.shake = 2
	Sound.play("boom")
	Sound.play("jackpot")
	Sound.buzz("boom")
	headline.Text, headline.TextColor3, headline.Visible = title, color:Lerp(Ui.WHITE, 0.25), true
	Ui.letters(headline, "slam")
	task.delay(0.3, function()
		if headline.Visible then
			caption.Text, caption.Visible = text, true
			Ui.letters(caption, "unfold")
		end
	end)
end

local atmosphere = Lighting:WaitForChild("Atmosphere") :: Atmosphere

-- La rinascita: chi gioca è dentro alla clessidra del tempo. I granelli risalgono, il sole corre all'indietro sempre più svelto,
-- tutto si chiude in un punto sopra la testa, un attimo di silenzio, e la sabbia d'oro piove piano sul museo che si risveglia.
local function rebirth(character: Model, root: BasePart, spot: CFrame, text: string)
	local floor = (spot * CFrame.new(0, -2.6, 0)).Position
	local clock = Lighting.ClockTime
	local top = floor + Vector3.new(0, 15, 0)
	local held, struck = false, false
	Flair.hourglass(floor, HIT, LONG)
	Effects.shockwave(CFrame.new(floor), Ui.PINK, 30, 0.8)
	Sound.play("riser", 0.75)
	Sound.play("tunnel", 0.7, 0.6)
	local started = os.clock()
	Aim.pose(character, function(): (number?, number?)
		local time = os.clock() - started
		if time > BACK then
			return nil, nil
		end
		return if time < HIT then 165 * smooth(time / 0.6) else 165 * (1 - smooth((time - HIT) / 0.5)), 0
	end)
	Effects.animate(LONG, function(_, time)
		local wind = math.min(time / (HIT - 0.35), 1) -- si ferma un attimo prima del colpo
		Lighting.ClockTime = if struck then clock else (clock - DAYS * wind ^ 2.6) % 24
		if time < HIT then
			Effects.shake = math.max(Effects.shake, 0.3 * wind ^ 2)
			if wind == 1 and not held then
				held = true
				Effects.shake = 0
				Lens.look("dusk", Ui.PINK, 0.2)
				Sound.play("heart", 0.9)
			end
		elseif not struck then
			struck = true
			hit("REBIRTH!", text, Ui.GOLD)
			Effects.stars(top, Ui.GOLD, 5)
			Effects.shockwave(CFrame.new(top), Ui.GOLD, 60, 1.2)
			Effects.shockwave(CFrame.new(floor), Ui.WHITE, 90, 1.4)
			Effects.ripple(floor)
			Sound.play("shatter", 1.3, 0.6)
		end
		-- la camera striscia ai suoi piedi e gli gira attorno guardando in su; al colpo si alza e scopre il museo
		local come = if Lens.calm then 1 else smooth(time / HIT)
		local after = math.max(time - HIT, 0)
		local open = 1 - math.exp(-2.2 * after)
		local home = smooth((time - BACK) / (LONG - BACK))
		local eye = spot
			* CFrame.Angles(0, 2.6 * (1 - come) + 0.12 * after, 0)
			* CFrame.new(0, 1.5 * come + 11 * open - 6 * home, 25 - 3 * come + 7 * open - 14 * home)
		local gaze = root.Position:Lerp(top, 0.36 * (1 - open))
		Cinematic.shoot(CFrame.lookAt(eye.Position, gaze), 62 + 12 * open + 12 * math.exp(-4 * after) * open, gaze)
	end)
	Lighting.ClockTime = clock
end

-- Il Portale del Futuro: cala la notte, tessere di luce salgono da terra e scattano una a una sul suo cerchio;
-- all'ultima, buio, e il Portale si accende.
local DARK = 0.4
local function future(_: Model, _: BasePart, spot: CFrame, text: string)
	local core = Effects.target(#Config.eras)
	local face = CFrame.lookAt(core.Position, Vector3.new(spot.X, core.Position.Y, spot.Z))
		* CFrame.Angles(0, math.pi, 0)
	local color = Color3.fromHex(Config.eras[Config.past + 1].color)
	local clock, air = Lighting.ClockTime, atmosphere.Color
	local night = if clock < 12 then -clock else 24 - clock
	local black, struck, ticked = false, false, 0
	Flair.assemble(face * CFrame.new(0, 0, 9), 28, color, HIT, LONG)
	Sound.play("riser", 0.75)
	Lens.look("dusk", color, 0.4)
	Effects.tintRift(color, 7, true)
	Effects.animate(LONG, function(_, time)
		local dark = smooth(time / 0.8) * (1 - smooth((time - BACK) / (LONG - BACK)))
		Lighting.ClockTime = (clock + night * dark) % 24
		atmosphere.Color = air:Lerp(color:Lerp(Color3.fromHex("0B1030"), 0.7), dark)
		local wind = smooth(time / HIT)
		if time < HIT then
			if time > ticked and time < HIT - DARK then -- ogni tessera che scatta al suo posto
				ticked = time + 0.2 - 0.12 * wind
				Sound.play("tick", 0.9 + wind, 0.6)
			end
			Effects.shake = math.max(Effects.shake, wind * 0.4)
			if time > HIT - DARK and not black then
				black = true
				Overlay.black(color, DARK)
				Sound.play("swing", 0.6)
			end
		elseif not struck then
			struck = true
			Overlay.dawn()
			hit("THE FUTURE IS OPEN!", text, color)
			Effects.swallow(color, #Config.eras)
			Effects.shockwave(core.CFrame, color, 200, 1.6)
			Effects.party(core.Position + Vector3.new(0, 10, 0), 1)
		end
		local after = math.max(time - HIT, 0)
		local open = 1 - math.exp(-3 * after)
		local eye = face
			* CFrame.Angles(0, 0.9 - 0.7 * wind - 0.05 * after, 0)
			* CFrame.new(0, -8 + 10 * wind + 8 * open, 88 - 10 * wind + 16 * open)
		Cinematic.shoot(CFrame.lookAt(eye.Position, core.Position), 76 - 16 * wind + 16 * open, core.Position)
	end)
	Lighting.ClockTime, atmosphere.Color = clock, air
	Effects.tintRift(nil)
end

-- Un'epoca completata: i suoi reperti salgono da terra uno a uno e girano attorno al giocatore come le ore di un orologio,
-- poi si stringono in un punto sopra la testa e da lì nasce il potere, che piove del colore dell'epoca.
local POWER_HIT, POWER_BACK, POWER_LONG = 2.4, 3.9, 4.8
local function power(_: Model, root: BasePart, spot: CFrame, text: string, era: string?)
	local info = Config.eras[1]
	for _, each in Config.eras do
		info = if each.id == era then each else info
	end
	local id = info.id
	local color = Color3.fromHex(info.color)
	local floor = (spot * CFrame.new(0, -2.6, 0)).Position
	local top = floor + Vector3.new(0, 11, 0)
	local count = if Alive.light then #Config.objects // 2 else #Config.objects
	local finds: { { model: Model, scale: number } } = {}
	local step = #Config.objects // count
	for index = 1, count do
		local key = `{Config.objects[(index - 1) * step + 1].id}_{id}`
		finds[index] = { model = build(key, CFrame.new(floor - Vector3.new(0, 30, 0)), 0.3), scale = 0.3 }
		finds[index].model.Parent = workspace
	end
	Flair.gather(floor, top, color, POWER_HIT)
	Effects.shockwave(CFrame.new(floor), color, 24, 0.8)
	Sound.play("riser", 0.9)
	Lens.look("dusk", color, 0.4)
	local struck, up = false, 0
	local ok, problem = pcall(Effects.animate, POWER_LONG, function(_, time)
		local close = smooth((time - 1.55) / (POWER_HIT - 1.55)) ^ 1.6
		for index, find in finds do
			local come = math.clamp((time - (index - 1) * 1.1 / count) / 0.45, 0, 1)
			if come > 0 and index > up then -- ogni reperto che esce suona una nota più alta
				up = index
				Sound.play("tick", 0.8 + index * 0.05, 0.7)
			end
			local rise = 1 - (1 - come) ^ 3
			local angle = index / count * math.pi * 2 + time * 0.9 + close * 5
			local ring = floor + Vector3.new(math.cos(angle) * 8.5, 1 + 3.6 * rise, math.sin(angle) * 8.5)
			if struck then
				continue
			end
			find.model:PivotTo(CFrame.new(ring:Lerp(top, close)) * CFrame.Angles(0, time * 3 + index, 0))
			local scale = 0.3 * math.max(rise * (1 + 0.35 * math.sin(come * math.pi)) * (1 - 0.8 * close), 0.05)
			if math.abs(scale - find.scale) > 0.012 then -- ingrandire costa: solo quando si vede
				find.scale = scale
				find.model:ScaleTo(scale)
			end
		end
		if time >= POWER_HIT and not struck then
			struck = true
			for _, find in finds do
				find.model:Destroy()
			end
			hit(`{Config.powers[id].name}!`, text, color)
			Effects.stars(top, color, 5)
			Effects.shockwave(CFrame.new(top), color, 46, 1.1)
			Effects.ripple(floor)
			Flair.helix(function()
				return floor
			end, color, 1.6, 1.4)
		end
		local come = if Lens.calm then 1 else smooth(time / POWER_HIT)
		local after = math.max(time - POWER_HIT, 0)
		local open = 1 - math.exp(-3 * after)
		local home = smooth((time - POWER_BACK) / (POWER_LONG - POWER_BACK))
		local eye = spot
			* CFrame.Angles(0, -1.5 * (1 - come) - 0.1 * after, 0)
			* CFrame.new(0, 3 + 3 * come + 3 * open - 4 * home, 25 - 4 * come + 4 * open - 11 * home)
		local gaze = root.Position:Lerp(top, 0.45 * (1 - 0.6 * home))
		Cinematic.shoot(CFrame.lookAt(eye.Position, gaze), 60 + 10 * math.exp(-4 * after) * open, gaze)
	end)
	for _, find in finds do -- anche se la scena si interrompe
		find.model:Destroy()
	end
	if not ok then
		error(problem, 0)
	end
end

-- Il Paradosso: la porta tra due vite si apre sulla pedana e ne esce l'altro sé. Si vengono incontro con le mani tese, il tempo
-- rallenta e, appena si toccano, si rompe come uno specchio. Dietro al museo sorge un cielo nuovo (Facade), e lo si vede tutto.
local MEET, FAR, NEAR, FULL = 0.9, 25, 3.1, 8
local VIOLET, OTHER = Color3.fromHex("9B4DFF"), Color3.fromHex("59E8FF")
local function shards(mirror: CFrame, color: Color3)
	Effects.flock({
		shape = Enum.PartType.Block,
		size = Vector3.new(1.5, 2.1, 0.12),
		colors = { "BFF4FF", "59E8FF", color:ToHex(), "9B4DFF" },
		count = 84,
		seconds = 2.6,
	}, function(index, progress, time)
		local angle, ring = index * 2.4, math.sqrt(index / 84)
		local fly = 1 - math.exp(-2.6 * time)
		local out = (3 + index * 7 % 11) * (if index % 2 == 0 then 1 else -1)
		return mirror * CFrame.new(
			math.cos(angle) * ring * (6 + 16 * fly),
			math.sin(angle) * ring * (7 + 9 * fly) - 5 * time ^ 2,
			out * fly
		) * CFrame.Angles(index + time * 3, time * (2 + index % 3), index),
			(0.5 + index * 5 % 7 / 7) * math.min((1 - progress) * 3, 1)
	end)
end
local function paradox(character: Model, root: BasePart, spot: CFrame, text: string)
	local clock = Lighting.ClockTime
	local plot = Effects.plotOf(Players.LocalPlayer.UserId)
	local growth = plot and plot:FindFirstChild("Growth")
	local color = VIOLET
	for index, sky in Config.paradox.skies do
		color = if growth and growth:FindFirstChild(`sky_{index}`) then Color3.fromHex(sky.color) else color
	end
	local started = os.clock()
	Aim.pose(character, function(): (number?, number?)
		local time = os.clock() - started
		if time > HIT + 2.6 then
			return nil, nil
		elseif time < HIT then
			return 92 * smooth(time / 0.35), 0
		end
		return 92 + 75 * smooth((time - HIT) / 0.3) - 167 * smooth((time - HIT - 1.8) / 0.7), 0 -- braccia al cielo
	end)
	task.wait(0.4) -- le mani sono tese: l'altro sé nasce nella stessa posa
	started += 0.4 - (os.clock() - started)
	local other = Aim.double(character)
	local tint = Instance.new("Highlight")
	tint.FillColor, tint.FillTransparency, tint.OutlineColor = OTHER, 0.62, VIOLET
	if other then
		other.Name = "OtherSelf"
		tint.Parent = other
	end
	local door = spot * CFrame.new(0, 2.4, -FAR - 1.5)
	Flair.assemble(door, 6.5, VIOLET, 1.2, 2.9)
	Sound.play("riser", 0.7)
	local struck, held, beat = false, false, 1.4
	local ok, problem = pcall(Effects.animate, FULL, function(_, time)
		local come = smooth((time - MEET) / (HIT - 0.3 - MEET))
		local gap = FAR + (NEAR - FAR) * (1 - (1 - come) ^ 1.6)
		local dark = smooth(time / 1.2) * (1 - smooth((time - HIT) / 0.8))
		Lighting.ClockTime = clock + (18.3 - clock) * dark
		if time < HIT then
			if other then
				other.Parent = if time > 0.7 then workspace else nil
				local step = math.sin(time * 9) * (1 - come)
				other:PivotTo(
					spot * CFrame.new(0, math.abs(step) * 0.3, -gap) * CFrame.Angles(0, math.pi, math.rad(3) * step)
				)
			end
			if time > beat then -- il cuore dei due, sempre più lento
				Sound.play("heart", 1.1 - 0.3 * come)
				beat = time + 0.4 + 0.35 * come
			end
			Effects.shake = math.max(Effects.shake, 0.25 * come ^ 3)
			if come == 1 and not held then
				held, Effects.shake = true, 0
				Lens.look("dusk", VIOLET, 0.15)
			end
		elseif not struck then
			struck = true
			if other then
				other:Destroy()
			end
			local mirror = spot * CFrame.new(0, 1, -NEAR / 2)
			shards(mirror, color)
			hit("PARADOX!", text, color)
			Effects.shockwave(mirror, OTHER, 46, 0.9)
			Effects.shockwave(CFrame.new((spot * CFrame.new(0, -2.6, 0)).Position), color, 110, 1.6)
			Effects.stars(mirror.Position, color, 4)
			Sound.play("shatter", 0.9)
		end
		-- prima si gira attorno ai due fino a vederli di fianco; poi si guarda chi ha rotto il tempo, e dietro di lui sorge il cielo
		local eye, gaze, fov
		if time < HIT then
			local turn = if Lens.calm then 1 else smooth(time / (HIT - 0.4))
			local middle = spot * CFrame.new(0, 0.6, -gap / 2)
			eye = (middle * CFrame.Angles(0, 0.45 + 0.95 * turn, 0) * CFrame.new(0, 1.2, 8 + gap * 0.62)).Position
			gaze, fov = middle.Position, 58 - 12 * come ^ 2
		else
			local after = time - HIT
			local open = if Lens.calm then 1 else 1 - math.exp(-1.5 * after)
			local home = if Lens.calm then 0 else smooth((time - FULL + 1.7) / 1.7)
			local turn = math.pi * (1 - home)
			eye = (spot * CFrame.Angles(0, turn + 0.1 * (1 - home), 0) * CFrame.new(
				0,
				-1.4 + 2.5 * open + 4 * home,
				11 + 17 * open - 14 * home
			)).Position
			gaze = spot.Position + Vector3.new(0, 2 + 11 * open * (1 - home), 0)
			fov = 62 + 14 * open - 6 * home
		end
		Cinematic.shoot(CFrame.lookAt(eye, gaze), fov, root.Position)
	end)
	if other then
		other:Destroy()
	end
	Lighting.ClockTime = clock
	if not ok then
		error(problem, 0)
	end
end

local SCENES: { [string]: (Model, BasePart, CFrame, string, string?) -> () } =
	{ rebirth = rebirth, paradox = paradox, future = future, power = power }
local playing = false
function Moments.play(name: string, text: string, era: string?)
	local character, root = body()
	if playing or not character or not root then
		return
	end
	playing = true
	if Moments.onBusy then
		Moments.onBusy(true)
	end
	local spot = Aim.stand(character, root, Effects.target(1).Position)
	root.Anchored = true
	root.CFrame = spot
	Overlay.bars(true, true)
	Overlay.focus(true)
	Lens.look("hush", Ui.PINK, 0.4)
	local clock, air = Lighting.ClockTime, atmosphere.Color
	local ok, problem = pcall(SCENES[name], character, root, spot, text, era)
	if not ok then -- qualunque cosa succeda, il mondo torna com'era
		warn(problem)
		Lighting.ClockTime, atmosphere.Color = clock, air
		Overlay.dawn()
	end
	headline.Visible, caption.Visible = false, false
	Overlay.bars(false)
	Overlay.focus(false)
	root.CFrame = spot
	root.Anchored = false
	Cinematic.restore(behind(spot))
	playing = false
	if Moments.onBusy then
		Moments.onBusy(false)
	end
end

return Moments
