-- Le scritte dello spettacolo su telefono e PC: viaggio con una sfera, conto "1 in N", nome del reperto.
local rs = game:GetService("ReplicatedStorage")
local a = game:GetService("Players"):GetPlayers()[1]
local throw = {
	userId = a.UserId,
	object = "orrery",
	era = 6,
	years = 50_000_000,
	stage = 2,
	perfect = true,
	frame = false,
	size = 3,
	mark = 5,
	isNew = true,
	full = true,
	golden = false,
	copies = 1,
	rarity = 48_600,
	luck = 6,
	clicks = 3,
}
require("./ready")
task.wait(3)
local function client(source, ...)
	return headless.client(
		a,
		"local client = game.Players.LocalPlayer.PlayerScripts.Client\nlocal TripHud = require(client.TripHud)\n"
			.. source,
		...
	)
end
client([[
	require(client.Hud).setMode("show")
	_G.sent = {}
]])
for name, view in { phone = Vector2.new(844, 390), pc = Vector2.new(1280, 720) } do
	headless.viewport = view
	task.wait(0.2)
	local Rules = require(rs.Shared.Rules)
	local times = Rules.orbs(Rules.show(throw.era, true, nil, nil, throw.clicks), throw.clicks)
	client(
		[[
		local throw, first, second = ...
		TripHud.start(throw)
		TripHud.omen(2)
		TripHud.travel(1, 42, true, 0, 0)
		TripHud.travel(1, 80, false, first, 0.5)
		TripHud.travel(1, 80, false, first + 0.9, 0.5) -- l'anello è nel verde
		TripHud.grab()
		assert(game.Players.LocalPlayer.PlayerGui:FindFirstChild("Omen", true).Visible)
		TripHud.travel(2, 1250, true, second, 0.4)
		TripHud.travel(2, 1250, false, second + 0.75, 0.6)
	]],
		throw,
		times[1].at,
		times[2].at
	)
	task.wait(0.5)
	headless.screenshot(a, { Path = `show-{name}-viaggio` })
	client([[TripHud.arrive(..., 1.6)]], throw)
	task.wait(1.35)
	headless.screenshot(a, { Path = `show-{name}-conto` })
	task.wait(0.4)
	client(
		[[
		local throw = ...
		TripHud.reveal(throw)
		local root = Instance.new("Folder", workspace.Cinematic)
		local camera = workspace.CurrentCamera
		local update = require(client.NameWorld).prepare({root=root, origin=camera.CFrame*CFrame.new(0,0,-18)}, 4, throw, false)
		update(1.4, 1, 1.4)
		assert(root:GetAttribute("NameText") == "ORRERY SCARAB")
		assert(root:GetAttribute("TagText") == "NEW DISCOVERY!")
		assert(root:GetAttribute("RarityText") == "HUGE PARADOX")
		_G.sign = root
	]],
		throw
	)
	task.wait(1)
	headless.screenshot(a, { Path = `show-{name}-nome` })
	client([[_G.sign:Destroy() TripHud.hide()]])
end
print("scritte ok")
