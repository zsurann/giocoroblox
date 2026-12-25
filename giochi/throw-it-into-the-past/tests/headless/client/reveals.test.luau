-- Tutte le rivelazioni, a passi larghi: nessun errore, nessun pezzo perso, e alla fine la scena torna vuota.
local a = game:GetService("Players"):GetPlayers()[1]
require("./ready")
task.wait(1)
local names = headless.client(
	a,
	[[
	local client = game.Players.LocalPlayer.PlayerScripts.Client
	local shared = game.ReplicatedStorage.Shared
	local Config, Meshes = require(shared.Config), require(shared.Meshes)
	local Reveals = require(client.Reveals)
	local origin = CFrame.new(0, 4000, 6000)
	local done = {}
	for name, timing in Config.reveals do
		assert(Reveals[name], "manca la rivelazione " .. name)
		for key in { lotus_grandpa = true, orrery_space = true } do
			local root, cues, plinth, painted = Instance.new("Folder"), {}, true, false
			root.Parent = workspace
			local scene = {
				origin = origin, root = root, key = key, color = Color3.new(1, 0.5, 0),
				view = { angle = 0, distance = 23, height = 6, look = 4.3, fov = 42 },
				paint = function() painted = true end,
				plinth = function(shown) plinth = shown end,
				place = function() end,
				twin = function() return { put = function() end, hide = function() end } end,
				cue = function(at, run) table.insert(cues, { at = at, run = run }) end,
			}
			local step = Reveals[name](scene)
			for time = 0, timing.open + timing.hold, 0.14 do
				for index = #cues, 1, -1 do
					if time >= cues[index].at then
						table.remove(cues, index).run()
					end
				end
				step(time)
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
			assert(#cues == 0 and painted, `{name}: qualcosa non è mai successo`)
			assert(plinth or name == "giant", `{name}: il piedistallo non torna`)
			assert(#root:GetDescendants() < 420, `{name}: {#root:GetDescendants()} pezzi sono troppi per un telefono`)
			root:Destroy()
		end
		table.insert(done, name)
	end
	return #done
]]
)
assert(names == 15, `{names} rivelazioni provate`)
print("rivelazioni ok")
