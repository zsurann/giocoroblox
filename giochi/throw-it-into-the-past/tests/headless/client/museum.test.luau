-- Il museo a piani: a terra il recinto, sotto i reperti, che il client disegna solo sul piano in cui si è. L'ascensore.
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config, Rules, Hall = require(rs.Shared.Config), require(rs.Shared.Rules), require(rs.Shared.Hall)
local a = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
require("./ready")
task.wait(3)
local plot, origin
for index = 1, Config.maxPlayers do
	local each = workspace.Map[`Plot{index}`]
	if each:GetAttribute("Owner") == a.UserId then
		plot, origin = each, Hall.origin(index)
	end
end
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
local save = Rules.newSave()
save.force, save.cash = 1e13, 1e15
for index, object in Config.objects do
	save.objects[object.id] = true
	for era, info in Config.eras do
		local find = { size = index % 4 + 1, mark = (index + era) % 6 + 1, copies = 12 }
		save.finds[Rules.key(object.id, info.id)] = find
		plot.Finds:SetAttribute(Rules.key(object.id, info.id), Hall.write(find))
	end
end
local function client(source, ...)
	return headless.client(
		a,
		"local plot, client = (...), game.Players.LocalPlayer.PlayerScripts.Client " .. source,
		...
	)
end
local function shot(name)
	headless.screenshot(a, { Path = `30-{name}`, Scale = 2 })
end
rs.State:FireClient(a, save, 0)
task.wait(4)
-- Quanti reperti ci sono, e a che piano stanno.
local function shown()
	return client(
		[[
		local Hall = require(game.ReplicatedStorage.Shared.Hall)
		local floors = table.create(Hall.FLOORS, 0)
		for _, model in plot.Artifacts:GetChildren() do
			local y = model:GetPivot().Position.Y
			if y ~= y then error("posizione rotta: " .. model.Name) end
			floors[Hall.level(y)] += 1
		end
		return floors
	]],
		plot
	)
end
local half = #Config.objects * Config.museum.eras
local floors = shown()
assert(floors[1] == 0 and floors[2] == 0, `a terra ci sono solo creature: {floors[1]} reperti, sotto {floors[2]}`)

client([[task.spawn(require(client.Lift).open, plot)]], plot)
task.wait(0.5)
shot("piani")
local center = client([[
	local b = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild("Floor2", true)
	return b.AbsolutePosition + b.AbsoluteSize / 2
]])
headless.tap(a, center)
task.wait(6)
assert(client([[return require(client.Lift).busy]]) == false, "l'ascensore non arriva")
local y = client([[return game.Players.LocalPlayer.Character:GetPivot().Position.Y]])
assert(math.abs(y + Hall.DROP) < 9, `l'ascensore ha lasciato il giocatore a {y}`)
floors = shown()
assert(floors[2] == half, `al piano 2: {floors[2]} reperti`)
assert(floors[1] == 0 and floors[3] == 0, "si disegnano reperti di altri piani")
assert(client([[return workspace:FindFirstChild("Strata") ~= nil]]), "manca la sala sotto terra")
-- il pavimento regge
task.wait(2)
local later = client([[return game.Players.LocalPlayer.Character:GetPivot().Position.Y]])
assert(math.abs(later - y) < 3, `si cade: da {y} a {later}`)
print("museo ok")
