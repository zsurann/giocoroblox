-- Andata e ritorno: presa l'ombra, la corda riporta la rete indietro attraverso le stesse epoche, fino al Portale, e alla fine il
-- personaggio torna libero.
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local a = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
require("./ready")
task.wait(3)
local function client(code, ...)
	return headless.client(a, "local Client = game.Players.LocalPlayer.PlayerScripts.Client " .. code, ...)
end
local throw = {
	userId = a.UserId,
	object = "crown",
	era = 3,
	stage = 2,
	years = 5e7,
	first = false,
	perfect = true,
	frame = false,
	size = 3,
	mark = 1,
	rarity = 60,
	copies = 1,
	isNew = true,
	full = true,
	golden = false,
	luck = 2,
	clicks = 2,
}
client(
	[[
	local Aim, Hud, TripHud = require(Client.Aim), require(Client.Hud), require(Client.TripHud)
	local throw = ...
	_G.years, _G.eras = {}, {}
	task.spawn(function()
		Hud.setMode("aim")
		Aim.enter(4)
		Aim.show(Color3.new(1, 0.8, 0.2), true)
		Aim.charge(true)
		Aim.charged()
		Hud.setMode("show")
		TripHud.start(throw)
		local home, net = Aim.release(true)
		assert(home and net, "la mira non dà la rete")
		require(Client.Cinematic).play(throw, home, {
			onOmen = TripHud.omen,
			onTravel = function(era, years, changed, time, fraction)
				if _G.back then
					table.insert(_G.years, years)
					if changed then
						table.insert(_G.eras, era)
					end
				end
				TripHud.travel(era, years, changed, time, fraction)
			end,
			onRewind = function()
				_G.back = os.clock()
				TripHud.rewind()
			end,
			onStage = function(seconds) TripHud.arrive(throw, seconds) end,
			onReveal = function() TripHud.reveal(throw, nil) end,
			onLand = TripHud.hide,
		}, net)
		Aim.leave(false)
		_G.done = true
	end)
]],
	throw
)
local start = os.clock()
while not client("return _G.back ~= nil") do
	assert(os.clock() - start < 20, "il tempo non si riavvolge")
	task.wait(0.05)
end
local back = Rules.show(throw.era, true).back
local from = os.clock()
for index, at in { 0.12, 0.3, 0.45, 0.65, 0.85, 0.97 } do
	task.wait(math.max(0, from + at * back - os.clock()))
	headless.screenshot(a, { Path = `80-ritorno-{index}`, Scale = 2 })
end
while not client("return _G.done == true") do
	assert(os.clock() - from < 25, "la scena non finisce")
	task.wait(0.2)
end
local years, eras = client("return _G.years"), client("return _G.eras")
assert(
	years[1] >= Config.eras[throw.era].from
		and years[1] <= Config.eras[throw.era].to
		and years[#years] == Config.eras[1].to,
	`anni da {years[1]} a {years[#years]}`
)
for index = 2, #years do
	assert(years[index] >= years[index - 1] * 0.95 - 1, "tornando verso il Big Bang gli anni devono salire")
end
assert(eras[1] == throw.era - 1 and eras[#eras] == 1, "non si ripassa da tutte le epoche")
assert(client("return not game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored"), "il personaggio resta fermo")
print("ritorno ok")
