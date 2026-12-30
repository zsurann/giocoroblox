-- La capsula a passi larghi, per ogni rarità e ogni tempo di scena: nessun errore, nessun pezzo perso, e fino a quando la capsula non
-- è arrivata è tutto identico (cielo, camera, pezzi, suoni): non si capisce quanto è rara.
local a = game:GetService("Players"):GetPlayers()[1]
require("./ready")
task.wait(1)
local names = headless.client(
	a,
	[[
	local client = game.Players.LocalPlayer.PlayerScripts.Client
	local shared = game.ReplicatedStorage.Shared
	local Config = require(shared.Config)
	local Capsule, Sound, Ui = require(client.Capsule), require(client.Sound), require(client.Ui)
	local origin = CFrame.new(0, 4000, 6000)
	local heard = ""
	local play, calm = Sound.play, Ui.calm
	Sound.play = function(name, pitch, loud) heard ..= `{name} {pitch} {loud};` end
	local done = 0
	for name, timing in Config.reveals do
		local same = {}
		for rank = 1, 6 do
			Ui.calm = function() return name == "copy" end
			local root, cues, painted, said = Instance.new("Folder"), {}, false, ""
			root.Parent = workspace
			local scene = {
				origin = origin, root = root, key = "lotus_grandpa", color = Color3.fromHSV(rank / 6, 1, 1),
				view = { angle = 0, distance = 23, height = 6, look = 4.3, fov = 42 },
				paint = function(high, low) painted = `{high} {low}` end,
				cue = function(at, run) table.insert(cues, { at = at, run = run }) end,
			}
			local full = name ~= "copy"
			local twist = if full and rank >= Config.show.twist.from then Config.show.twist.length else 0
			local birth = timing.open + twist + (if full then Config.show.hatch[rank] else 0)
			local options = {
				rank = rank, full = full, birth = birth, open = timing.open, twist = twist,
				say = function(phase) said ..= phase .. " " end,
			}
			local openAt, arrive, from, chimes = Capsule.times(options)
			assert(openAt > 0 and openAt < birth and arrive <= openAt, `{name} {rank}: tempi`)
			assert(#chimes == (if full then rank - 1 else 0), `{name} {rank}: rintocchi`)
			for index, at in chimes do
				assert(at > (chimes[index - 1] or from) and at < openAt - 0.5, `{name} {rank}: rintocco {index} a {at}`)
			end
			heard = ""
			local step = Capsule.new(scene, options)
			local mark = heard
			for time = 0, birth + 1.4, 0.07 do
				for index = #cues, 1, -1 do
					if time >= cues[index].at then
						table.remove(cues, index).run()
					end
				end
				step(time)
				if full and time < math.min(arrive, from + 0.05) then
					local view = scene.view
					local now = `{painted} {heard} {view.angle} {view.distance} {view.height} {view.look}`
					for _, part in root:GetChildren() do
						if part:IsA("BasePart") and part.Position.Y < origin.Y + 500 then
							now ..= ` {part.Name} {part.Size} {part.Position} {part.Transparency}`
						end
					end
					local index = math.round(time / 0.07)
					same[index] = same[index] or now
					assert(same[index] == now, `{name} a {time} s: si capisce quanto è rara`)
				end
				for _, part in root:GetDescendants() do
					if part:IsA("BasePart") then
						local size, place = part.Size.Magnitude, part.Position.Magnitude
						assert(size == size and place == place and size < 500 and place < 20000,
							`{name} a {time} s: {part.Name} fuori posto, {part.Position} {part.Size}`)
					end
				end
				local view = scene.view
				assert(view.distance > 5 and view.fov > 20 and view.fov < 90, `{name} a {time} s: camera sbagliata`)
			end
			assert(#cues == 0 and painted and mark == "", `{name}: qualcosa non è mai successo`)
			assert(said == (if twist > 0 then "stop back " else ""), `{name} {rank}: falso finale "{said}"`)
			assert(not root:FindFirstChild("TimeNet"), `{name} {rank}: la rete resta sul palco`)
			assert(#root:GetDescendants() < 420, `{name} {rank}: {#root:GetDescendants()} pezzi sono troppi per un telefono`)
			root:Destroy()
		end
		done += 1
	end
	-- interrotta a metà, la rete se ne va col palco
	local root = Instance.new("Folder")
	root.Parent = workspace
	local net = require(client.Web).new(workspace, 5)
	local step = Capsule.new({
		origin = origin, root = root, key = "crown_dino", color = Color3.new(1, 0.5, 0), view = {},
		paint = function() end, cue = function() end,
	}, { rank = 3, full = true, net = net, birth = 6, open = 2, twist = 0, say = function() end })
	step(0.2)
	assert(net.model:IsDescendantOf(root), "la rete non appartiene al palco")
	root:Destroy()
	assert(not net.model.Parent, "interrotta, la rete resta nel mondo")
	Sound.play, Ui.calm = play, calm
	return done
]]
)
assert(names == 15, `{names} tempi provati`)
print("capsule ok")
