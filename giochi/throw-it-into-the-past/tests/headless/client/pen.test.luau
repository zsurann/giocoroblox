-- Il recinto: le creature ci sono, camminano dentro i cordoni, e la finestra PEN le mette, le toglie e sceglie le migliori.
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local a = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
require("./ready")
task.wait(1)
local Config, Rules, Hall = require(rs.Shared.Config), require(rs.Shared.Rules), require(rs.Shared.Hall)
local plot, origin
for index = 1, Config.maxPlayers do
	local each = workspace.Map[`Plot{index}`]
	if each:GetAttribute("Owner") == a.UserId then
		plot, origin = each, Hall.origin(index)
	end
end
local save = Rules.newSave()
save.cash = 1e15
for index, object in Config.objects do
	save.objects[object.id] = true
	local era = Config.eras[(index - 1) % #Config.eras + 1]
	local key = Rules.key(object.id, era.id)
	save.finds[key] = { size = index % 4 + 1, mark = index % 6 + 1, copies = index % 3 + 1 }
	plot.Finds:SetAttribute(key, Hall.write(save.finds[key]))
end
local best = table.clone(save)
best.pen = {}
Rules.equipBest(best)
save.pen = { best.pen[1] } -- le altre aspettano fuori: EQUIP BEST ha qualcosa da fare
local function client(source, ...)
	return headless.client(
		a,
		"local plot, client = (...), game.Players.LocalPlayer.PlayerScripts.Client local hud = game.Players.LocalPlayer.PlayerGui.Hud "
			.. source,
		...
	)
end
local function show(new)
	plot.Pen:SetAttribute("Keys", table.concat(new.pen, ","))
	rs.State:FireClient(a, new, 0)
	task.wait(1.5)
end
local function press(name)
	headless.tap(
		a,
		client(
			`local b = hud:FindFirstChild("{name}", true) return Vector2.new(b.AbsolutePosition.X, b.AbsolutePosition.Y) + b.AbsoluteSize / 2`
		)
	)
	task.wait(0.4)
end
client("game:GetService('UserInputService').TouchEnabled = true")
show(best)
-- Dove sono le creature, viste dal centro del museo.
local function where()
	return client(
		[[
		local _, origin = ...
		local spots = {}
		for _, model in plot.Creatures:GetChildren() do
			if model:IsA("Model") then table.insert(spots, origin:PointToObjectSpace(model:GetPivot().Position)) end
		end
		return spots
	]],
		plot,
		origin
	)
end
local before = where()
assert(#before == #best.pen, `nel recinto {#before} creature su {#best.pen}`)
local moved = 0
for _ = 1, 8 do
	task.wait(1)
	for index, at in where() do
		assert(math.abs(at.X) < Hall.PEN.X and math.abs(at.Z) < Hall.PEN.Z, `una creatura scappa: {at}`)
		assert(at.Y > 0.5 and at.Y < 16, `una creatura è a {at.Y} da terra`)
		moved += (at - before[index]).Magnitude
	end
end
assert(moved > 20, "le creature stanno ferme")

show(save)
assert(#where() == 1, "chi esce dal recinto si vede ancora")
press("PenButton")
headless.screenshot(a, { Path = "60-recinto", Scale = 2 })
assert(
	client([[return hud:FindFirstChild("Best", true).BackgroundColor3 == require(client.Ui).GREEN]]),
	"EQUIP BEST non si accende"
)
local worn = client([[
	local count = 0
	for _, item in hud.PenPanel:GetDescendants() do count += if item.Name == "Inside" then 1 else 0 end
	return count
]])
assert(worn == 1, `nel pannello risultano dentro {worn} creature`)
press("After")
assert(
	client([[
	for _, item in hud.PenPanel:GetDescendants() do
		if item:IsA("TextLabel") and string.find(item.Text, "Page 2", 1, true) then return true end
	end
	return false
]]),
	"la seconda pagina non si apre"
)
headless.screenshot(a, { Path = "60-recinto-2", Scale = 2 })
show(best) -- cambia con la finestra aperta: si aggiorna da sola
assert(
	client([[return hud:FindFirstChild("Best", true).BackgroundColor3 == require(client.Ui).GREY]]),
	"la finestra non segue il recinto"
)
press("Close")
print("recinto e finestra ok")
