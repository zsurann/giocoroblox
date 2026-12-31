--!strict
-- Il presente: fra passato e futuro la rete sbuca da uno strappo nel cielo vero della piazza, passa sopra a chi l'ha lanciata, che la
-- guarda dal basso, gira attorno al Portale e si tuffa nel suo retro. E alla fine del ritorno, il Portale che la sputa fuori.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Lens = require(script.Parent.Lens)
local Net = require(ReplicatedStorage.Shared.Net)
local Overlay = require(script.Parent.Overlay)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)
local Web = require(script.Parent.Web)
local glow = require(ReplicatedStorage.Shared.Glow)

local FIRST, AGAIN = 3.6, 1.5 -- quanto dura, al massimo: la prima volta e le altre
local GOLD, AMBER, NIGHT = Color3.fromHex("FFC629"), Color3.fromHex("FF8A1E"), Color3.fromHex("1C0B4A")
local BREAK = 0.86 -- quando il "???" si rompe
local CUT = 0.55 -- lo stacco fra le due inquadrature del passaggio breve

-- Dal cuore del Portale: X alla destra di chi guarda, Z verso di lui. Le curve sono disegnate per chi sta in PLAYER: a metà volo
-- rete e camera si spostano insieme fin dove sta davvero.
local PLAYER = Vector3.new(0, -58, 103)
local PATH = {
	Vector3.new(48, 44, -66), -- lo strappo
	Vector3.new(60, 20, -22),
	Vector3.new(50, -8, 26),
	Vector3.new(24, -28, 68),
	Vector3.new(2, -36, 84), -- sopra la sua testa
	Vector3.new(-36, -14, 62),
	Vector3.new(-62, 30, 0),
	Vector3.new(-24, 26, -46), -- dietro al Portale
	Vector3.zero,
}
local EYES = {
	Vector3.new(58, 62, -106),
	Vector3.new(76, 40, -62),
	Vector3.new(70, 14, -10),
	Vector3.new(42, -10, 40),
	Vector3.new(16, -20, 56),
	Vector3.new(-2, -8, 70),
	Vector3.new(-66, 46, 46),
	Vector3.new(-54, 54, -76),
	Vector3.new(-6, 12, -44),
}
-- Quanto la camera guarda chi ha lanciato (X) e il Portale (Y) invece della rete
local GAZE = {
	Vector3.new(0.1, 0),
	Vector3.new(0.2, 0),
	Vector3.new(0.35, 0),
	Vector3.new(0.5, 0),
	Vector3.new(0.5, 0),
	Vector3.new(0.05, 0.05),
	Vector3.new(0, 0.5),
	Vector3.new(0, 0.5),
	Vector3.zero,
}

local Present = {}

-- Una curva liscia che passa per tutti i punti (Catmull-Rom).
local function along(points: { Vector3 }, at: number): Vector3
	local x = math.clamp(at, 0, 1) * (#points - 1)
	local index = math.min(math.floor(x), #points - 2)
	local t = x - index
	local b, c = points[index + 1], points[index + 2]
	local a, d = points[math.max(index, 1)], points[math.min(index + 3, #points)]
	return (b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t ^ 2 + (b * 3 - a - c * 3 + d) * t ^ 3) * 0.5
end

-- Lo stesso, spostato verso chi lancia: del tutto a metà strada, per niente vicino al Portale.
local function near(points: { Vector3 }, at: number, shift: Vector3): Vector3
	local share = math.clamp((0.38 - math.abs(at - 0.5)) / 0.24, 0, 1)
	return along(points, at) + shift * (share * share * (3 - 2 * share))
end

local function piece(size: Vector3, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Size, part.Color, part.Material = size, glow(color), Enum.Material.Neon
	part.Anchored, part.CastShadow = true, false
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Parent = parent
	return part
end

-- Lo strappo dorato: lame di luce incrociate, con la notte del tempo dentro.
local function tear(parent: Instance): Model
	local model = Instance.new("Model")
	for index = 1, 7 do
		local long = if index % 2 == 0 then 21 else 34
		local turn = CFrame.Angles(0, 0, index * 0.449 + index % 3 * 0.1)
		local rim = piece(Vector3.new(4.4, long, 1), if index % 2 == 0 then GOLD else AMBER, model)
		rim.CFrame = turn
		piece(Vector3.new(2.8, long - 5, 2.4), NIGHT, model).CFrame = turn -- sporge davanti e dietro
	end
	model.WorldPivot = CFrame.identity
	model.Parent = parent
	return model
end

-- La pedana di chi lancia: vale anche se il personaggio è morto, rinato o altrove.
local function standOf(userId: number): Vector3
	local plot = Effects.plotOf(userId)
	local pad = plot and plot:FindFirstChild("LaunchDisc") :: BasePart?
	return if pad then pad.Position + Vector3.new(0, 4, 0) else Effects.core.Position + Vector3.new(0, -58, 103)
end

-- Il cuore del Portale, con +Z verso chi lancia.
local function axes(stand: Vector3): CFrame
	local core = Effects.core.Position
	return CFrame.lookAt(core, Vector3.new(2 * core.X - stand.X, core.Y, 2 * core.Z - stand.Z))
end

-- `step` riceve i secondi dall'inizio e quelli passati dal fotogramma prima. `finish` va chiamata sempre: rimette tutto com'era.
export type Scene = { step: (number, number) -> (), finish: () -> () }
export type Shoot = (CFrame, number, Vector3?) -> ()

-- Quanto dura il passaggio, dentro al tempo che gli lascia il server.
function Present.seconds(throw: Net.Throw): number
	return math.min(
		Rules.show(throw.era, throw.full, nil, nil, nil, nil, throw.quick).present,
		if throw.first then FIRST else AGAIN
	)
end

-- L'attraversamento. Senza `shoot` è la rete di un altro, vista dalla piazza.
function Present.cross(throw: Net.Throw, net: Web.Net, shoot: Shoot?): Scene
	local seconds = Present.seconds(throw)
	local core, stand = Effects.core.Position, standOf(throw.userId)
	local base = axes(stand)
	local shift = base:PointToObjectSpace(stand) - PLAYER
	-- La prima volta un volo intero, lento a metà strada. Poi, e per chi vuole meno movimento, due inquadrature: sopra di sé, e il tuffo.
	local whole = throw.first and not Ui.calm()
	local function progress(time: number): number
		local at = math.clamp(time / seconds, 0, 1)
		if whole then
			return at + 0.65 * math.sin(at * math.pi * 2) / (math.pi * 2)
		end
		return if at < CUT then 0.38 + 0.14 * at / CUT else 0.86 + 0.14 * ((at - CUT) / (1 - CUT)) ^ 1.5
	end

	local folder = Instance.new("Folder")
	folder.Name = "Present"
	folder.Parent = workspace
	local hole = base * near(PATH, progress(0), shift)
	local gate = tear(folder)
	gate:PivotTo(CFrame.lookAt(hole, base * near(PATH, progress(0) + 0.02, shift)))
	local mystery: BillboardGui?
	if throw.first and shoot then -- fino a oggi, dietro al Portale c'era solo questo
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromScale(46, 24)
		gui.LightInfluence, gui.AlwaysOnTop = 0, true
		gui.StudsOffsetWorldSpace = base.LookVector * 8
		gui.Adornee = Effects.core
		gui.Parent = folder
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency, label.Size = 1, UDim2.fromScale(1, 1)
		label.Font, label.TextScaled = Enum.Font.FredokaOne, true
		label.Text, label.TextColor3 = "???", GOLD
		label.Parent = gui
		local stroke = Instance.new("UIStroke")
		stroke.Thickness, stroke.Color = 5, NIGHT
		stroke.Parent = label
		mystery = gui
	end
	local shards: { Part } = {}

	local seen = hole
	local gazing: Model?
	local stopGaze: (() -> ())?
	local function gaze() -- il corpo può cambiare a metà: chi rinasce alza la testa anche lui
		local who = Players:GetPlayerByUserId(throw.userId)
		local character = who and who.Character
		if character ~= gazing then
			if stopGaze then
				stopGaze()
			end
			gazing = character
			stopGaze = character and Web.watch(character, function()
				return seen
			end)
		end
	end
	if shoot then
		Effects.facing = stand -- la camera passa dietro al Portale: lui resta girato verso chi lancia
		Lens.look("present", nil, 0.15)
		Overlay.lines(0)
		Overlay.streak(GOLD)
		Sound.play("shatter", 0.7)
		Sound.play("riser", 1.2 / seconds, 0.6)
		Sound.buzz("hit")
	end
	Effects.stars(hole, GOLD, 4)
	Effects.shockwave(gate:GetPivot() * CFrame.Angles(math.pi / 2, 0, 0), AMBER, 46, 0.6)

	local passed, dived, brokenAt = false, false, nil :: number?
	local scene = {}
	function scene.step(time: number, delta: number)
		local at = progress(time)
		local here = base * near(PATH, at, shift)
		local behind = math.max(at - 0.015, 0)
		local way = base:VectorToWorldSpace(near(PATH, behind + 0.015, shift) - near(PATH, behind, shift))
		seen = here
		gaze()
		net:fly(CFrame.lookAt(here, here + way), 1, time)
		net:rope(if whole or time < seconds * CUT then hole else nil)
		net:step(delta)
		gate:ScaleTo(math.max(math.min(time / 0.25, 1, math.max(seconds - time, 0) / 0.3), 0.02))
		if shoot then
			if not passed and at > 0.42 then -- la rete gli passa sopra: il tempo trattiene il fiato
				passed = true
				Sound.play("swing", 0.6)
				Sound.play("sparkle", 0.8)
			elseif not dived and at > 0.86 then
				dived = true
				Effects.tintRift(GOLD, 9)
				Sound.play("zoom", 1.3)
				Overlay.lines(0.6)
			end
			local eye = base * near(EYES, if whole then at elseif at < 0.7 then 0.47 else 0.95, shift)
			local gazeAt = along(GAZE, at)
			local look = here + (stand - here) * gazeAt.X + (core - here) * gazeAt.Y
			local close = math.exp(-((at - 0.48) / 0.06) ^ 2)
			shoot(CFrame.lookAt(eye, look), 64 - 20 * close, if close > 0.5 then here else nil)
		end
		if mystery and time > seconds * BREAK then -- il futuro si scopre
			mystery:Destroy()
			mystery = nil
			brokenAt = time
			Effects.wake(true)
			for index = 1, if Ui.calm() then 0 else 18 do
				local era = Config.eras[Config.past + 1 + index % (#Config.eras - Config.past)]
				shards[index] = piece(Vector3.new(1 + index % 3, 2 + index % 4, 0.6), Color3.fromHex(era.color), folder)
			end
			Overlay.streak(GOLD)
			Effects.shake = 1.4
			Effects.stars(core, GOLD, 5)
			Sound.play("shatter", 1.1)
			Sound.play("jackpot", 1.2, 0.7)
			Sound.buzz("boom")
		end
		if brokenAt then
			local since = time - brokenAt
			for index, shard in shards do
				local angle = index * 2.4
				local out = Vector3.new(math.cos(angle) * index, math.sin(angle) * index, -8) * (0.6 + 3 * since)
				shard.CFrame = base * CFrame.new(out) * CFrame.Angles(since * index, since * 9, angle)
			end
		end
	end
	function scene.finish()
		if stopGaze then
			stopGaze()
		end
		folder:Destroy()
		if shoot then
			Effects.facing = nil
			Effects.tintRift(nil)
		end
		Effects.swallow(GOLD)
	end
	return scene
end

-- La fine del ritorno: il Portale trema e sputa fuori la rete, gonfia e scossa.
function Present.out(net: Web.Net, seconds: number, shoot: Shoot): Scene
	local core, stand = Effects.core.Position, standOf(Players.LocalPlayer.UserId)
	local base = axes(stand)
	local eye = base * Vector3.new(9, 14, 58) -- dall'alto: davanti fluttuano i cristalli
	Effects.facing = stand
	Effects.swallow(AMBER)
	Effects.tintRift(AMBER, 12)
	Sound.play("rubble", 1.5, 0.7)
	Sound.play("boom", 1.2)
	Sound.buzz("boom")
	local scene = {}
	function scene.step(time: number, delta: number)
		local at = math.clamp(time / seconds, 0, 1)
		local out = 1 - (1 - at) ^ 2
		Effects.shake = math.max(Effects.shake, 0.9 * (1 - at))
		local here = base * Vector3.new(0, 6 * math.sin(at * math.pi) - 4 * at, 30 * out)
		net:sack(base.Rotation * CFrame.Angles(math.rad(35), 0, 0) + here, 1.5 + 3 * out, 1, time) -- la corda tira verso di sé
		net:rope(stand + Vector3.new(0, 2, 0))
		net:step(delta)
		shoot(CFrame.lookAt(eye, core:Lerp(here, 0.6)), 62 + 10 * (1 - at), here)
	end
	function scene.finish()
		Effects.facing = nil
		Effects.tintRift(nil)
	end
	return scene
end

-- Il lancio di un altro che attraversa il presente: la sua rete sbuca nel cielo della piazza quando sbuca per lui.
function Present.guest(throw: Net.Throw)
	local seconds = Present.seconds(throw)
	if seconds == 0 then
		return
	end
	local show = Rules.show(throw.era, throw.full, nil, nil, throw.clicks, nil, throw.quick)
	task.wait(show.omen + show.cross)
	local net = Web.new(workspace, throw.era, { light = true, calm = Ui.calm() })
	local scene = Present.cross(throw, net)
	local before = 0
	local ok, problem = pcall(Effects.animate, seconds, function(_, time)
		scene.step(time, time - before)
		before = time
	end)
	scene.finish()
	net:destroy()
	if not ok then
		warn(problem)
	end
end

return Present
