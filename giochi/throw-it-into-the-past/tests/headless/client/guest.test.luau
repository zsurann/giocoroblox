-- Un visitatore nel museo: entra, gira, è contento, se ne va. Da sola: con il museo pieno ogni secondo costa molto.
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config, Rules, Hall = require(rs.Shared.Config), require(rs.Shared.Rules), require(rs.Shared.Hall)
local a = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
Players:GetPlayers()[2]:Kick() -- non guarda niente, e raddoppia il costo di ogni fotogramma
require("./ready")
task.wait(3)
local plot, origin
for index = 1, Config.maxPlayers do
	local each = workspace.Map[`Plot{index}`]
	if each:GetAttribute("Owner") == a.UserId then
		plot, origin = each, Hall.origin(index)
	end
end
local function client(source)
	return headless.client(a, source)
end
local function shot(name)
	headless.screenshot(a, { Path = `30-{name}`, Scale = 2 })
end

-- Un visitatore entra, gira, è contento.
local visit = {
	era = 10, -- i Pirati
	from = math.floor(workspace:GetServerTimeNow()),
	till = math.floor(workspace:GetServerTimeNow()) + Config.visitor.stay,
	wish = { kind = "size", value = 2 },
	state = "walk",
	paid = 0,
}
plot:SetAttribute("Visit", Rules.writeVisit(visit))
task.wait(1)
shot("visitatore")
local last
for _ = 1, 12 do
	task.wait(6)
	local at = client([[
		local model = workspace:FindFirstChild("visitor_pirate")
		return if model then model:GetPivot().Position else nil
	]])
	if at then
		last = at
		local inside = origin:PointToObjectSpace(at)
		assert(
			math.abs(inside.X) <= Hall.WIDTH / 2 and math.abs(inside.Z) <= Hall.DEPTH / 2 + 6,
			`fuori dal museo: {inside}`
		)
	end
end
assert(last or not require(rs.Shared.Meshes).models.visitor_pirate, "il visitatore non si vede")
visit.state, visit.paid, visit.till = "happy", 5000, workspace:GetServerTimeNow() + 4
plot:SetAttribute("Visit", Rules.writeVisit(visit))
task.wait(1)
shot("visitatore-contento")
plot:SetAttribute("Visit", nil)
task.wait(0.5)
assert(client([[return workspace:FindFirstChild("visitor_pirate") == nil]]), "il visitatore non se ne va")

print("visitatore ok")
