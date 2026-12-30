-- I regali sul telefono, con il server vero: uno solo, tutti insieme, il premio del giorno, la stagione, e il controller.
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
	game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)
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

assert(gui('return hud:FindFirstChild("Tab_Wheel", true) == nil'), "la ruota è ancora fra i regali")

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
