-- Il futuro resta un segreto: finché non lo si raggiunge, nessuna finestra ne dice il nome, nemmeno quando lo trova un altro.
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.viewport = Vector2.new(844, 390)
require("./ready")
local save = Rules.newSave()
save.force = 1e13
for era = 1, Config.past do -- tutto il passato, e niente di più
	save.finds[Rules.key("lotus", Config.eras[era].id)] = { size = 1, mark = 1, copies = 1 }
end
Rules.repair(save)
save.lifetime.throws = 900
assert(not Rules.crossed(save), "il salvataggio di prova ha già passato il presente")
local secrets = {}
for era = Config.past + 1, #Config.eras do
	table.insert(secrets, string.upper(Config.eras[era].name))
	table.insert(secrets, string.upper(Rules.creatureName(Rules.key("lotus", Config.eras[era].id))))
end
local function hud(source, ...)
	return headless.client(
		a,
		"local Client = game.Players.LocalPlayer.PlayerScripts.Client local gui = game.Players.LocalPlayer.PlayerGui.Hud "
			.. source,
		...
	)
end
local function check(where)
	task.wait(0.6)
	local told = hud(
		[[
		for _, item in gui:GetDescendants() do
			if item:IsA("TextLabel") or item:IsA("TextButton") then
				for _, secret in ... do
					if string.find(string.upper(item.Text), secret, 1, true) then return item:GetFullName() .. ": " .. item.Text end
				end
			end
		end
		return ""
	]],
		secrets
	)
	assert(told == "", `{where} svela il futuro: {told}`)
end
rs.State:FireClient(a, save, 0)
check("casa")
for name, open in
	{
		Book = "require(Client.Book).open(..., 1)",
		TimeTravel = "local Visit = require(Client.Visit) Visit.save = ... Visit.open()",
		Records = "require(Client.Profile).open(...)",
		Brake = "require(Client.Brake).open(..., nil, function() end)",
	}
do
	hud(open, save)
	check(name)
	headless.screenshot(a, { Path = "57-segreto-" .. name, Scale = 2 })
	hud("local Ui = require(Client.Ui) if Ui.back then Ui.back() end")
	task.wait(0.4)
end
rs.News:FireClient(a, {
	userId = b.UserId,
	name = "Friend",
	key = Rules.key("lotus", Config.eras[#Config.eras].id),
	size = 1,
	mark = 1,
	rarity = 5000,
	isNew = true,
})
task.wait(0.6)
assert(hud('return gui:FindFirstChild("News", true) ~= nil'), "la notizia non arriva")
check("notizia")
print("segreto ok")
