-- I regali sul telefono, con il server vero: uno solo, tutti insieme, il premio del giorno, la ruota, la stagione, e il controller.
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local a = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
require("./quick")
for _, gift in Config.gifts.play do -- pronti da subito, qui e sul client
	gift.seconds = 0
end
headless.client(
	a,
	[[
	for _, gift in require(game.ReplicatedStorage.Shared.Config).gifts.play do gift.seconds = 0 end
	_G.spins = {}
	game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)
	game.ReplicatedStorage.Gift.OnClientEvent:Connect(function(...) table.insert(_G.spins, { ... }) end)
]]
)
task.wait(1)
local function gui(source, ...)
	return headless.client(
		a,
		"local hud = game.Players.LocalPlayer.PlayerGui.Hud local Ui = require(game.Players.LocalPlayer.PlayerScripts.Client.Ui) "
			.. source,
		...
	)
end
local function press(name)
	local at, size = gui(
		"local b = hud:FindFirstChild(..., true) assert(b, 'manca ' .. ...) return b.AbsolutePosition + b.AbsoluteSize / 2, b.AbsoluteSize",
		name
	)
	assert(math.min(size.X, size.Y) >= 43, `{name} è piccolo per un dito: {size}`)
	headless.tap(a, at)
	task.wait(0.6)
end
local function seen(name)
	return gui("local b = hud:FindFirstChild(..., true) return b ~= nil and Ui.seen(b)", name)
end
local function shot(name)
	headless.screenshot(a, { Path = "56-regali-" .. name, Scale = 2 })
end
local function presents()
	return gui("return _G.save.presents")
end

assert(not seen("GiftsPanel"), "la finestra dei regali si apre da sola")
press("Gifts")
shot("minuti")
assert(seen("ClaimPlay"), "con tanti regali pronti manca CLAIM ALL")
press("Play1")
assert(Rules.playGift(gui("return _G.save"), 1) == "taken", "il primo regalo non arriva")
assert(gui("return _G.save.golden") >= 1, "il lancio d'oro non arriva")
press("ClaimPlay")
for index = 1, #Config.gifts.play do
	assert(Rules.playGift(gui("return _G.save"), index) == "taken", `il regalo {index} non è stato preso`)
end
assert(not seen("ClaimPlay"), "CLAIM ALL resta senza niente da prendere")

press("Tab_Daily")
shot("giorno")
press("ClaimDay")
assert(presents().streak == 1, "il premio del giorno non arriva")
assert(not seen("ClaimDay"), "il premio del giorno si può riprendere")

press("Tab_Wheel")
shot("ruota")
local total = 0
for index, slice in Config.gifts.wheel do
	local odds = gui("local pad = hud:FindFirstChild(..., true) return pad.Odds.Text", `Slice{index}`)
	assert(odds == `{slice.weight}%`, `spicchio {index}: probabilità {odds}`)
	total += slice.weight
end
assert(total == 100, `le probabilità della ruota fanno {total}`)
-- Dove si ferma: lo spicchio più in alto è quello mandato dal server
local function landed(what)
	local index = gui("return _G.spins[#_G.spins][2]")
	local high, best = math.huge, 0
	for number = 1, #Config.gifts.wheel do
		local y = gui(
			[[
			local pad = hud:FindFirstChild(..., true)
			local at, turn = pad.Position, math.rad(pad.Parent.Rotation)
			return (at.X.Scale - 0.5) * math.sin(turn) + (at.Y.Scale - 0.5) * math.cos(turn)
		]],
			`Slice{number}`
		)
		if y < high then
			high, best = y, number
		end
	end
	assert(best == index, `{what}: la ruota segna {best}, il server ha dato {index}`)
	assert(gui('return hud:FindFirstChild("Prize", true).Text') ~= "", `{what}: il premio non si legge`)
end
local function heard()
	return gui('local n = 0 for _, each in _G.spins do if each[1] == "spin" then n += 1 end end return n')
end
press("Spin")
assert(heard() == 1, "il giro non parte")
assert(gui('return hud:FindFirstChild("Prize", true).Text') == "", "il premio si vede prima della fine")
shot("gira")
press("Spin") -- salta l'attesa
landed("salto")
shot("premio")
gui("Ui.calm = function() return true end")
press("Spin") -- il giro in più arrivato con l'ultimo regalo
assert(heard() == 2, "il secondo giro non parte")
landed("calma")

press("Tab_Season pass")
shot("stagione")
press("Premium")
assert(seen("ShopPanel"), "PREMIUM non porta al negozio")
press("Close")

-- Con il controller: si apre, si cambia pagina, B chiude
headless.client(
	a,
	"game:GetService('GuiService').SelectedObject = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild('Gifts', true)"
)
local function hit(key)
	headless.key(a, key, true, Enum.UserInputType.Gamepad1)
	headless.key(a, key, false, Enum.UserInputType.Gamepad1)
	task.wait(0.4)
end
hit(Enum.KeyCode.ButtonA)
assert(seen("GiftsPanel"), "A non apre i regali")
hit(Enum.KeyCode.ButtonR1)
assert(seen("ClaimDay") or seen("Day1"), "R1 non cambia pagina")
hit(Enum.KeyCode.ButtonB)
assert(not seen("GiftsPanel"), "B non chiude i regali")

-- QUESTS: CLAIM ALL solo da due premi pronti in su
local save = Rules.newSave()
Rules.repair(save)
save.lifetime.throws = 10
rs.State:FireClient(a, save, 0)
local ready = 0
for _, item in Config.achievements do
	if Rules.progress(save, item) >= item.goal then
		ready += 1
	end
end
task.wait(0.4)
press("Menu")
press("Missions")
press("Tab_Achievements")
assert(seen("ClaimAll") == (ready >= 2), `con {ready} premi pronti CLAIM ALL è sbagliato`)
save.lifetime.throws, save.lifetime.perfect, save.lifetime.orbs = 5000, 5000, 5000
rs.State:FireClient(a, save, 0)
task.wait(0.4)
assert(seen("ClaimAll"), "con tanti premi pronti manca CLAIM ALL")
shot("imprese")
print("regali ok")
