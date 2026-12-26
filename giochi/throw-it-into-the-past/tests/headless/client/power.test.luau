-- La scena di un'epoca completata: i reperti girano, il potere arriva, e non resta niente in giro. Poi il museo che risorge.
local a = game:GetService("Players"):GetPlayers()[1]
require("./moment")("power", Vector2.new(844, 390), "pirate")
local left = headless.client(
	a,
	[[
	local count = 0
	for _, item in workspace:GetChildren() do
		count += if item:IsA("Model") and string.find(item.Name, "_pirate$") then 1 else 0
	end
	return count
]]
)
assert(left == 0, `{left} reperti rimasti in giro`)

local rs = game:GetService("ReplicatedStorage").Shared
local Config, Rules = require(rs.Config), require(rs.Rules)
local plot
for _, each in workspace.Map:GetChildren() do
	plot = if each:GetAttribute("Owner") == a.UserId then each else plot
end
local function places()
	return headless.client(
		a,
		[[
		local list = {}
		for index, model in workspace.Map[...].Growth:GetChildren() do
			list[index] = model:GetPivot().Position
		end
		return list
	]],
		plot.Name
	)
end
local before = places()
assert(#before == plot.Growth:GetAttribute("Count") and #before > 20, "la fiera non è montata")
plot:SetAttribute("Grown", workspace:GetServerTimeNow())
task.wait(1)
assert(places()[1].Y < before[1].Y - 20, "il museo nuovo non aspetta sotto terra")
task.wait(2.9)
headless.screenshot(a, { Path = "museo-sorge" })
task.wait(2)
for index, spot in places() do
	assert((spot - before[index]).Magnitude < 0.01, "una parte del museo non è tornata al suo posto")
end
-- La finestra della rinascita dice quale museo viene dopo, e il Libro mostra il potere
assert(Config.museumLooks[select(1, Rules.museum(1))].name == "MARBLE MUSEUM")
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
headless.client(
	a,
	[[
	local client = game.Players.LocalPlayer.PlayerScripts.Client
	local Rules = require(game.ReplicatedStorage.Shared.Rules)
	local save = Rules.newSave()
	Rules.repair(save)
	for _, object in require(game.ReplicatedStorage.Shared.Config).objects do
		Rules.record(save, Rules.key(object.id, "grandpa"), 1, 1, 1)
	end
	require(client.Book).open(save, 1)
]]
)
task.wait(1)
headless.screenshot(a, { Path = "libro-potere", Scale = 2 })
print("potere e museo ok")
