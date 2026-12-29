-- L'attesa con la rete gonfia, a passi larghi, per ogni rarità: nessun errore, nessun pezzo perso, e fino all'ultimo istante tutto è
-- identico (luce, camera, fondale, suoni). Poi le sei catture con la rete tornata dal viaggio e le altre creature del lancio.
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
	local Sound = require(client.Sound)
	local origin = CFrame.new(0, 4000, 6000)
	local done = {}
	local same, heard = {}, ""
	local play = Sound.play
	Sound.play = function(name, pitch, loud) heard ..= `{name} {pitch} {loud};` end
	local colors = 0
	for name, timing in Config.reveals do
		assert(Reveals[name], "manca la rivelazione " .. name)
		for key in { lotus_grandpa = true, orrery_space = true } do
			colors += 1
			local root, cues, plinth, painted = Instance.new("Folder"), {}, true, false
			root.Parent = workspace
			local scene = {
				origin = origin, root = root, key = key, color = Color3.fromHSV(colors % 10 / 10, 1, 1),
				view = { angle = 0, distance = 23, height = 6, look = 4.3, fov = 42 },
				paint = function(back, front) painted = `{back} {front}` end,
				plinth = function(shown) plinth = shown end,
				place = function() end,
				twin = function() return { put = function() end, hide = function() end } end,
				cue = function(at, run) table.insert(cues, { at = at, run = run }) end,
			}
			local step = Reveals[name](scene)
			heard = ""
			for time = 0, timing.open + timing.hold, 0.14 do
				for index = #cues, 1, -1 do
					if time >= cues[index].at then
						table.remove(cues, index).run()
					end
				end
				step(time)
				if name ~= "copy" and time < timing.open - 0.5 then
					local view = scene.view
					local now = `{painted} {heard} {view.angle} {view.distance} {view.height} {view.look}`
					for _, part in root:GetChildren() do
						if part:IsA("BasePart") then now ..= ` {part.Color} {part.Size} {part.Position} {part.Transparency}` end
					end
					local index = math.round(time / 0.14)
					same[index] = same[index] or now
					assert(same[index] == now, `{name} a {time} s: si capisce chi c'è nella rete`)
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
			assert(#cues == 0 and painted, `{name}: qualcosa non è mai successo`)
			assert(plinth, `{name}: il piedistallo non torna`)
			assert(#root:GetDescendants() < 420, `{name}: {#root:GetDescendants()} pezzi sono troppi per un telefono`)
			root:Destroy()
		end
		table.insert(done, name)
	end

	-- Le catture: la rete passata è quella che scoppia, sparisce da sola, e le altre creature entrano ed escono
	local Births, Builder, Web = require(client.Births), require(shared.ModelBuilder), require(client.Web)
	local Ui = require(client.Ui)
	local calm = Ui.calm
	local function run(rank, still, stop)
		Ui.calm = function() return still end
		local root, cues, key, pal = Instance.new("Folder"), {}, "crown_dino", nil
		root.Parent = workspace
		local function cue(at, act) table.insert(cues, { at = at, run = act }) end
		local scene = {
			origin = origin, root = root, key = key, color = Color3.new(1, 0.5, 0), view = {},
			paint = function() end, plinth = function() end, cue = cue,
		}
		for index, era in Config.eras do
			if era.id == "dino" then pal = `pal_{Config.pals[index].id}` end
		end
		local function creature()
			local model = Builder.creature(key, origin, 1, 1)
			model.Parent = root
			return model
		end
		local relic = Builder.build(key, origin, 1, 1)
		relic.Parent = root
		local treasure = Births.actor(scene, relic, key)
		local body = Births.actor(scene, creature(), pal)
		local others = { creature(), creature(), creature() }
		local net = Web.new(workspace, 5)
		local length = Config.show.hatch[rank]
		local cast = {
			relic = treasure, body = body, plain = body, scale = 1, tall = 6, wide = 5, net = net, others = others,
			length = length, color = scene.color, cue = cue, say = function() end,
			twin = function() return Births.actor(scene, creature(), pal) end,
		}
		local step = Births.scenes[rank](scene, cast)
		assert(net.model:IsDescendantOf(root), "la rete non appartiene al palco")
		local most, out = 0, 0
		for time = 0, stop or length + 1.5, 0.05 do
			for index = #cues, 1, -1 do
				if time >= cues[index].at then table.remove(cues, index).run() end
			end
			step(time)
			for _, part in treasure.prop.parts do
				assert(part.Position.Y > origin.Y + 500, `cattura {rank}: il tesoro si vede già a {time} s`)
			end
			for index, model in others do
				if model.Parent then
					out = math.max(out, index)
					most = math.max(most, math.abs(model:GetPivot().X))
				end
			end
		end
		if stop then
			assert(net.model.Parent, "la rete è sparita troppo presto")
		else
			assert(not net.model.Parent, `cattura {rank}: la rete resta sul palco`)
			assert(out == 3 and most > 6, `cattura {rank}: le altre creature non si vedono`)
			for _, model in others do assert(not model.Parent, "un'altra creatura resta sul palco") end
			local last = body.prop.parts[1].Position - origin.Position
			assert(last.Magnitude < 12, `cattura {rank}: la creatura finisce a {last}`)
		end
		root:Destroy()
		assert(not net.model.Parent, "interrotta, la rete resta nel mondo")
	end
	for rank = 1, 6 do
		run(rank, false)
		run(rank, true)
		run(rank, false, 0.3)
	end
	Ui.calm, Sound.play = calm, play
	return #done
]]
)
assert(names == 15, `{names} rivelazioni provate`)
print("rivelazioni ok")
