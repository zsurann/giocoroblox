-- Le Spedizioni dal vero: la finestra, la partenza, il ritorno (il server ha l'orologio più avanti) e il forziere aperto una volta sola.
local Players = game:GetService("Players")
local a = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
require("./quick")
Players:GetPlayers()[2]:Kick() -- non guarda niente, e raddoppia il costo di ogni fotogramma
local rs = game:GetService("ReplicatedStorage").Shared
local Net, Rules = require(rs.Net), require(rs.Rules)
local function client(source, ...)
	return headless.client(
		a,
		"local client = game.Players.LocalPlayer.PlayerScripts.Client\nlocal gui = game.Players.LocalPlayer.PlayerGui.Hud\nlocal Workshop = require(client.Workshop)\n"
			.. source,
		...
	)
end
local save
Net.State:FireClient(
	a,
	(function()
		save = Rules.newSave()
		Rules.repair(save)
		save.force, save.rebirths = 4000, 1
		for index, key in { "lotus_grandpa", "lotus_pirate", "hourglass_grandpa", "crown_pirate", "lotus_castle" } do
			Rules.record(save, key, math.min(index, 3), math.min(index, 4), 1)
		end
		save.voyages = {
			{ key = "crown_pirate", size = 3, mark = 4, era = 2, trip = 2, at = os.time() - 2 * 3600 - 900, life = 1 },
		}
		Rules.tidyPen(save)
		return save
	end)(),
	0
)
task.wait(9) -- finisce la scena della rinascita
assert(client("return gui:FindFirstChild('Voyage', true).Visible"), "manca il tasto")
client("require(client.Voyage).open()")
task.wait(0.8)
local text = client(
	"local t = '' for _, d in gui.VoyagePanel:GetDescendants() do if d:IsA('TextLabel') then t ..= d.Text .. '|' end end return t"
)
assert(string.find(text, "01:4") and string.find(text, "FREE BALLOON") and string.find(text, "REBIRTH 3"), text)
headless.screenshot(a, { Path = "spedizioni-telefono", Scale = 2 })
client("game:GetService('UserInputService').TouchEnabled = true")
headless.tap(
	a,
	client([[
		local button = gui.VoyagePanel:FindFirstChild("Post2", true).Act
		return button.AbsolutePosition + button.AbsoluteSize / 2
	]])
)
task.wait(0.8)
headless.screenshot(a, { Path = "spedizioni-scelta-telefono", Scale = 2 })
for _, size in { { "tablet", Vector2.new(1180, 820) }, { "tv", Vector2.new(1920, 1080) } } do
	headless.viewport = size[2]
	task.wait(0.4)
	headless.screenshot(a, { Path = `spedizioni-scelta-{size[1]}` })
end
headless.viewport = Vector2.new(844, 390)
client("require(client.Voyage).open()")
print("finestra ok")

-- le scene
local voyage = { key = "crown_pirate", size = 3, mark = 4, era = 2, trip = 3, at = 5, life = 1 }
local function pieces()
	return client(
		"local n = 0 for _, d in workspace:GetChildren() do n += if d:IsA('BasePart') or d.Name == 'Scene' then 1 else 0 end return n"
	)
end
local before = pieces()
Net.Voyage:FireClient(a, "go", voyage)
for shot, wait in { 0.55, 1.1, 1, 0.75, 0.6 } do
	task.wait(wait)
	headless.screenshot(a, { Path = `parte-{shot}` })
end
task.wait(3)
assert(not client("return Workshop.busy") and pieces() == before, "la partenza lascia qualcosa in giro")
local finds = {}
for index, key in { "lotus_pirate", "lotus_castle", "hourglass_grandpa", "crown_pirate", "crown_castle" } do
	finds[index] = {
		key = key,
		size = math.min(index, 4),
		mark = math.min(index, 5),
		rarity = 10 ^ index,
		isNew = index == 5,
		object = "x",
		units = {},
	}
end
Net.Voyage:FireClient(a, "open", voyage, { cash = 12345, golden = 2, finds = finds })
for shot, wait in { 0.9, 0.9, 0.7, 1.2, 1.5, 2.4 } do
	task.wait(wait)
	headless.screenshot(a, { Path = `torna-{shot}` })
end
task.wait(3)
assert(not client("return Workshop.busy") and pieces() == before, "il ritorno lascia qualcosa in giro")
assert(not client("return gui:FindFirstChild('Loot') ~= nil"))
print("spedizioni ok")
