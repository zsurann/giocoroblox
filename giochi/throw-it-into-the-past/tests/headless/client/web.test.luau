-- La Rete del Tempo: ogni gesto dà posizioni vere, non crea pezzi nuovi mentre si muove, non si sfilaccia e si pulisce.
local Players = game:GetService("Players")
local a = Players:GetPlayers()[1]
require("./ready")
local result = headless.client(
	a,
	[[
	local client = game.Players.LocalPlayer.PlayerScripts.Client
	local Web = require(client.Web)
	local out = {}
	local function finite(at) return at.Magnitude < 1e5 end -- falso anche per NaN
	for _, light in { false, true } do
		for _, rate in { 1 / 120, 1 / 20 } do
			local folder = Instance.new("Folder")
			folder.Parent = workspace
			local net = Web.new(folder, if light then 1 else 16, { light = light, calm = light })
			local home, far = CFrame.new(0, 20, 0), CFrame.new(0, 40, -120)
			local gestures = {
				{ "spin", function(s, t) net:spin(home, t, s) net:perfect(s > 0.5) end },
				{ "cast", function(s) net:perfect(false) net:cast(home, far, s) end },
				{ "fly", function(s, t) net:fly(CFrame.new(0, 500, -t * 90), s, t) end },
				{ "grab", function(s) net:grab(far, 5, s) end },
				{ "sack", function(s, t) net:sack(far * CFrame.new(0, 0, s * 60), 5, 1, t) end },
				{ "burst", function(s) net:burst(s) end },
				{ "spin", function(s, t) net:spin(home, 10 + t, 1) end }, -- dopo lo scoppio torna intera
			}
			local count = #folder:GetDescendants()
			local beams = {}
			for _, item in folder:GetDescendants() do
				if item:IsA("Beam") and item.Attachment1 ~= net.hold then table.insert(beams, item) end
				if item:IsA("BasePart") then
					assert(item.Anchored and not (item.CanCollide or item.CanQuery or item.CanTouch), "un pezzo si scontra")
				end
			end
			for _, gesture in gestures do
				local name, act = gesture[1], gesture[2]
				local worst = 0
				for index = 1, 200 do
					act(index / 200, index * rate)
					net:rope(if index % 50 == 0 then nil else home.Position)
					net:step(rate)
					for _, at in net.shown do assert(finite(at), name .. ": un nodo si perde") end
					if index > 40 and name ~= "burst" then
						for _, edge in net.edges do
							worst = math.max(worst, (net.shown[edge.a] - net.shown[edge.b]).Magnitude / (edge.rest * net.size))
						end
					end
				end
				assert(#folder:GetDescendants() == count, name .. " crea o perde pezzi")
				assert(worst < 1.5, `{name} a {1 / rate} fps: corda allungata {worst} volte`)
				local on = 0
				for _, beam in beams do on += if beam.Enabled then 1 else 0 end
				assert(on == (if name == "burst" then 0 else #beams), `{name}: {on} corde accese`)
				table.insert(out, `{name} {if light then "leggera" else "piena"} {math.round(1 / rate)}fps {math.round(worst * 100) / 100}`)
			end
			table.insert(out, `pezzi {count}, corde {#beams}`)
			net:destroy()
			assert(#folder:GetChildren() == 0, "la rete lascia pezzi in giro")
			folder:Destroy()
		end
	end

	-- La posa: muove le giunture che ci sono (R15 e R6), ignora quelle che mancano, e poi le lascia libere
	for _, name in { "RightShoulder", "Right Shoulder" } do
		local body = Instance.new("Model")
		local joint = Instance.new("Motor6D")
		joint.Name = name
		joint.C0 = if name == "Right Shoulder" then CFrame.Angles(0, math.pi / 2, 0) else CFrame.identity
		joint.Parent = body
		for _, kind in { "twirl", "whip", "pull" } do
			for index = 0, 60 do Web.pose(body, kind, index / 60, 0.7) end
		end
		Web.pose(body, "twirl", 0, 0)
		local arm = (joint.C0.Rotation * joint.Transform * joint.C0.Rotation:Inverse()) * Vector3.new(0, -1, 0)
		assert(arm.Y > 0.8, `{name}: il braccio non sale ({arm})`)
		Web.relax(body)
		assert(joint.Transform.LookVector:Dot(Vector3.new(0, 0, -1)) > 0.999, "il braccio resta alzato")
		body:Destroy()
	end
	assert(finite(Web.hand(game.Players.LocalPlayer.Character).Position), "manca la mano")
	return out
]]
)
print(table.concat(result, "\n"))
