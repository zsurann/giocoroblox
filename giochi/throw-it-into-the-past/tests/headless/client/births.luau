-- La capsula dal vivo, una per rarità: arriva nella rete, il pet non si vede prima che si apra, nessun pezzo si perde e alla fine
-- il palco è vuoto.
-- In più file (births-1, births-2, births-3), così girano in parallelo.
local CASES = {
	{ "crown", 1 },
	{ "lighthouse", 2 },
	{ "butterfly", 4 },
	{ "crown", 9 },
	{ "lotus", 3 },
	{ "crown", 7 },
}
return function(ranks)
	local a = game:GetService("Players"):GetPlayers()[1]
	require("./ready")
	task.wait(1)
	local function client(source, ...)
		return headless.client(
			a,
			"local client, shared = game.Players.LocalPlayer.PlayerScripts.Client, game.ReplicatedStorage.Shared "
				.. source,
			...
		)
	end
	client([[
	require(client.Trip).run = function() end
	require(client.Hud).setMode("show")
]])
	for _, rank in ranks do
		local case = CASES[rank]
		local show = client(
			[[
		local rank, object, era = ...
		local Config, Rules = require(shared.Config), require(shared.Rules)
		local TripHud = require(client.TripHud)
		local key = Rules.key(object, Config.eras[era].id)
		local throw = {
			userId = game.Players.LocalPlayer.UserId, object = object, era = era, stage = 2, years = 5000, perfect = true, frame = false,
			size = 1, mark = rank, isNew = true, full = true, golden = false, copies = 1, rarity = Rules.rarity(1, rank), luck = 5, clicks = 1,
		}
		_G.said, _G.stage, _G.shown, _G.over = {}, nil, nil, false
		task.spawn(function()
			TripHud.start(throw)
			require(client.Cinematic).play(throw, nil, {
				onOmen = function() end,
				onTravel = function() end,
				onRewind = function() end,
				onStage = function(seconds, twist)
					_G.stage = os.clock()
					TripHud.arrive(throw, seconds, twist)
				end,
				onTwist = function(phase)
					table.insert(_G.said, phase)
					TripHud.twist(throw, phase)
				end,
				onReveal = function()
					_G.shown = os.clock()
					TripHud.reveal(throw, nil)
				end,
				onLand = function()
					TripHud.hide()
				end,
			})
			_G.over = true
		end)
		return Rules.show(era, true, Rules.reveal(key, 1, rank, true), rank)
	]],
			rank,
			case[1],
			case[2]
		)
		repeat
			task.wait(0.05)
		until client("return _G.stage ~= nil")
		local most, nets = 0, 0
		local sample = 0
		repeat
			task.wait(0.12)
			sample += 1
			if sample == 6 then
				headless.screenshot(a, { Path = `cattura-{rank}-attesa` })
			end
			nets += client(
				[[
			local born, object = ...
			local time = os.clock() - _G.stage
			local root = workspace.Cinematic:FindFirstChild("Reveal")
			local net = root and root:FindFirstChild("TimeNet")
			if root and time < born - 0.8 then
				assert(not root:FindFirstChild(object, true), `il tesoro si vede già a {time} s`)
			end
			if root and time < 0.5 then
				assert(net, `a {time} s manca la rete`)
				for _, item in net:GetDescendants() do
					assert(not item:IsA("Beam") or item.Enabled or item.Attachment1.Parent ~= item.Parent, "la rete è già rotta")
				end
				return 1
			end
			assert(not net or time < 2, `la rete resta a {time} s`)
			return 0
		]],
				show.born,
				`{case[1]}_{client([[return require(shared.Config).eras[...].id]], case[2])}`
			)
			most = math.max(
				most,
				client(
					[[
			local born, pal = ...
			local time, seen, count = os.clock() - _G.stage, 0, 0
			local root = workspace.Cinematic:FindFirstChild("Reveal")
			for _, part in if root then root:GetDescendants() else {} do
				if part:IsA("BasePart") then
					count += 1
					local size, place = part.Size.Magnitude, part.Position.Magnitude
					assert(size == size and place == place and size < 900 and place < 20000, `{part.Name} fuori posto a {time} s`)
					if string.sub(part.Name, 1, #pal) == pal and part.Transparency < 1 and part.Position.Y < 4500 then seen += 1 end
				end
			end
			assert(time > born - 0.8 or seen == 0, `si vede chi nascerà già a {time} s`)
			return count
		]],
					show.born,
					client([[return "pal_" .. require(shared.Config).pals[...].id]], case[2])
				)
			)
		until client("return _G.over")
		local born = client("return _G.shown - _G.stage")
		assert(math.abs(born - show.born) < 0.5, `rarità {rank}: nata a {born} s invece di {show.born}`)
		assert(
			client("return table.concat(_G.said, ' ')") == (if show.twist > 0 then "stop back" else ""),
			"falso finale"
		)
		assert(client([[return workspace.Cinematic:FindFirstChild("Reveal") == nil]]), "il palco resta pieno")
		assert(nets >= 1, `rarità {rank}: la rete si vede in {nets} istanti`)
		assert(most > 10 and most < 700, `rarità {rank}: {most} pezzi`)
		print(`capsula {rank}, {nets} istanti con la rete: {most} pezzi al massimo, nata a {born}`)
		task.wait(1)
		client([[
			local grade = game.Lighting.LensGrade
			assert(math.abs(grade.Brightness) < 0.01 and grade.TintColor.R > 0.99, "la piazza non ritrova i suoi colori")
		]])
	end
	print("schiuse ok")
end
