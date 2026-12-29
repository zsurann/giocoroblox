-- I viaggi della rete: uno che resta nel passato (toccando SALTA di continuo), il primo che attraversa il presente e uno dei
-- successivi, durante il quale chi lancia muore. Dopo ognuno camera, luce e aria tornano come prima, e non resta niente in giro.
local rs = game:GetService("ReplicatedStorage")
local a = game:GetService("Players"):GetPlayers()[1]
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
headless.viewport = Vector2.new(1280, 720)
require("./ready")
task.wait(3)
local function client(code, ...)
	return headless.client(a, "local Client = game.Players.LocalPlayer.PlayerScripts.Client " .. code, ...)
end
local function voyage(era, first, skips)
	local throw = {
		userId = a.UserId,
		object = "crown",
		era = era,
		stage = 2,
		years = math.floor(Rules.yearsAt(era, 0.4)),
		first = first,
		perfect = true,
		frame = false,
		size = 1,
		mark = 1,
		rarity = 60,
		copies = 1,
		isNew = true,
		full = true,
		golden = false,
		luck = 2,
		clicks = 2,
		rest = { { object = "lotus", size = 1, mark = 1, rarity = 2, isNew = false, copies = 1 } },
	}
	client(
		[[
		local throw, skips = ...
		local Aim, Cinematic, Effects = require(Client.Aim), require(Client.Cinematic), require(Client.Effects)
		local Lighting, camera = game:GetService("Lighting"), workspace.CurrentCamera
		local log = { times = {}, eras = {}, nets = 0, seen = 0, visible = 0, tall = 0, mystery = false, haze = Lighting.Atmosphere.Density }
		_G.log, _G.done = log, false
		local began = os.clock()
		local function places() -- dove può stare una rete: nel mondo o sul palco
			local all = workspace:GetChildren()
			local root = workspace.Cinematic:FindFirstChild("Reveal")
			return if root then table.move(root:GetChildren(), 1, #root:GetChildren(), #all + 1, all) else all
		end
		local function mark(name) log.times[name] = log.times[name] or os.clock() - began end
		local watch = game:GetService("RunService").RenderStepped:Connect(function()
			if skips then Cinematic.skip() end
			local at = camera.CFrame.Position
			if at.Magnitude ~= at.Magnitude or at.Magnitude > 1e5 then log.lost = true end
			local nets = 0
			for _, item in places() do nets += if item.Name == "TimeNet" then 1 else 0 end
			log.nets = math.max(log.nets, nets)
			local sky = workspace:FindFirstChild("Present")
			if sky then
				mark("cross")
				log.crossed = os.clock() - began
				log.seen += 1
				if workspace:FindFirstChild("Trip") then log.both = true end
				local sign = sky:FindFirstChildWhichIsA("BillboardGui")
				log.mystery = log.mystery or sign ~= nil
				if sign and workspace:FindFirstChild("Skylands") then log.spoiled = true end
				local body = game.Players.LocalPlayer.Character
				local head = body and body:FindFirstChild("Head")
				if head then
					local spot = camera.CFrame:PointToObjectSpace(head.Position)
					local half = -spot.Z * math.tan(math.rad(camera.FieldOfView) / 2)
					if spot.Z < 0 and math.abs(spot.Y) < half * 0.85 and math.abs(spot.X) < half * 1.5 then
						log.visible += 1
						log.tall = math.max(log.tall, 5.5 / (2 * half))
					end
				end
			end
		end)
		task.spawn(function()
			Aim.enter(8)
			task.wait(0.8)
			Aim.charge(true)
			Aim.charged()
			local home, net = Aim.release(true)
			mark("flight")
			Cinematic.play(throw, home, {
				onOmen = function() end,
				onTravel = function(era, years, changed)
					mark("run")
					if changed then table.insert(log.eras, era) end
				end,
				onRewind = function() mark("caught") end,
				onStage = function()
					mark("stage")
					log.sack = net.mode == "sack" and net.model.Parent ~= nil
				end,
				onTwist = function() end,
				onReveal = function() mark("born") end,
				onLand = function() mark("land") end,
			}, net)
			mark("end")
			Aim.leave(false)
			task.wait(1)
			watch:Disconnect()
			log.camera = { camera.CameraType == Enum.CameraType.Custom, math.round(camera.FieldOfView) }
			log.air = Lighting.Atmosphere.Density
			local grade = Lighting.LensGrade
			log.grade = math.abs(grade.Brightness) + math.abs(grade.Contrast)
			log.left = 0
			for _, item in places() do
				if item.Name == "TimeNet" or item.Name == "Present" or item.Name == "Trip" then log.left += 1 end
			end
			log.facing = Effects.facing
			_G.done = true
		end)
	]],
		throw,
		skips
	)
	return throw
end
local function finish(name)
	local start = os.clock()
	while not client("return _G.done") do
		assert(os.clock() - start < 60, `{name}: lo spettacolo non finisce`)
		task.wait(0.25)
	end
	local log = client("return _G.log")
	local steps = {}
	for _, step in { "flight", "run", "cross", "caught", "stage", "born", "land", "end" } do
		table.insert(steps, `{step} {if log.times[step] then math.round(log.times[step] * 100) / 100 else "-"}`)
	end
	print(`{name}: {table.concat(steps, ", ")}; visibile {log.visible}/{log.seen}, alto {math.round(log.tall * 100)}%`)
	assert(not log.lost, `{name}: la camera si perde`)
	assert(log.nets == 1, `{name}: {log.nets} reti insieme`)
	assert(log.sack, `{name}: sul palco la rete non è un sacco`)
	assert(log.camera[1] and log.camera[2] == 70, `{name}: la camera non torna`)
	assert(log.air == log.haze and log.grade < 0.02, `{name}: aria {log.air}, colori {log.grade}`)
	assert(log.left == 0 and log.facing == nil, `{name}: restano {log.left} pezzi in giro`)
	assert(not log.both, `{name}: il viaggio e la piazza si vedono insieme`)
	return log
end

voyage(3, false, true)
local past = finish("passato")
assert(past.seen == 0, "un lancio nel passato attraversa il presente")
assert(past.eras[1] == 1 and past.eras[3] == 3, "le epoche non vanno dalla più antica in poi")

voyage(13, true, false)
local first = finish("prima volta")
local stay = first.crossed - first.times.cross
assert(stay > 3 and stay < 4, `il presente dura {stay} s`)
assert(first.mystery and not first.spoiled, "il ??? manca, o il futuro si vede prima che si rompa")
assert(client("return workspace:FindFirstChild('Skylands') ~= nil"), "il futuro resta nascosto")
assert(first.visible > first.seen * 0.25 and first.tall > 0.08, "chi lancia non si vede dal cielo")
for index = 1, 13 do
	assert(first.eras[index] == index, `epoca {index} saltata`)
end

voyage(Config.past + 1, false, false)
while not client("return workspace:FindFirstChild('Present') ~= nil") do
	task.wait()
end
a.Character.Humanoid.Health = 0
task.wait(0.4)
a:LoadCharacterAsync()
local later = finish("di nuovo, morendo")
stay = later.crossed - later.times.cross
assert(stay > 1.2 and stay < 1.7 and not later.mystery, `il secondo passaggio dura {stay} s`)
print("viaggi ok")
