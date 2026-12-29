--!nocheck
-- I segni di novità del Libro con tanti reperti mai visti: uno piccolo per carta, spariscono dopo averli visti e non tornano
-- (rinascita, scambio di andata e ritorno, regalo dell'Owner).
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
headless.viewport = Vector2.new(844, 390)
require("./ready")
local a = Players:GetPlayers()[1]
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")

local function gui(source, ...)
	return headless.client(a, "local hud = game.Players.LocalPlayer.PlayerGui.Hud " .. source, ...)
end
local function press(name)
	headless.tap(
		a,
		gui(
			"local b = hud:FindFirstChild(..., true) assert(b, 'manca ' .. ...) return b.AbsolutePosition + b.AbsoluteSize / 2",
			name
		)
	)
	task.wait(0.5)
end
local save = Rules.newSave()
save.lifetime.throws = 100
local function send(finds, eras)
	save.finds = {}
	for era = 1, eras do
		for index = 1, finds do
			save.finds[Rules.key(Config.objects[index].id, Config.eras[era].id)] = { size = 1, mark = 1, copies = 1 }
		end
	end
	rs.State:FireClient(a, save, 0)
	task.wait(0.5)
end
-- quanti segni accesi sotto un oggetto, e il più grande rispetto a ciò che segna
local function dots(name)
	return gui(
		[[
		local count, biggest, words = 0, 0, ""
		for _, dot in hud:FindFirstChild(..., true):GetDescendants() do
			if dot.Name == "Badge" and dot.Visible then
				count += 1
				biggest = math.max(biggest, dot.AbsoluteSize.X / dot.Parent.AbsoluteSize.X)
				words = dot:FindFirstChildOfClass("TextLabel").Text
			end
		end
		return { count, biggest, words }
	]],
		name
	)
end

task.wait(1)
send(1, 1)
press("Book") -- il primo è già visto
press("Close")
assert(dots("Book")[1] == 0, "il libro guardato resta segnato")
send(6, 5) -- 29 novità in una volta, come un regalo dell'Owner
assert(dots("Book")[3] == "29", `il tasto BOOK non conta le novità: {dots("Book")[3]}`)
press("Book")
task.wait(0.6)
headless.screenshot(a, { Path = "55-libro-novita", Scale = 2 })
local shown = dots("BookPanel")
assert(shown[1] > 0, "nessun segno sulle carte nuove")
assert(shown[2] <= 0.2, `un segno copre la carta: {shown[2]}`)
for index = 1, 6 do
	local card = dots(Rules.key(Config.objects[index].id, Config.eras[5].id))
	assert(card[1] == 1 and card[3] == "", `carta {index}: {card[1]} segni, scritta "{card[3]}"`)
end
press("Tab4")
press("Tab5")
assert(dots(Rules.key("lotus", Config.eras[5].id))[1] == 0, "il segno resta dopo averlo visto")
assert(dots("Tab5")[1] == 0, "la linguetta vista resta segnata")
press("Close")
assert(dots("Book")[1] == 0, "il numero resta sul tasto BOOK")

save.rebirths = 1
send(0, 0) -- la rinascita svuota la collezione
repeat -- la sua scena: fino alla fine i salvataggi aspettano
	task.wait(0.5)
until gui("return require(hud.Parent.Parent.PlayerScripts.Client.Hud).atHome()")
task.wait(1)
send(6, 5)
assert(dots("Book")[1] == 0, "dopo la rinascita tornano nuovi quelli già visti")
send(3, 5) -- dati via in uno scambio, e tornati
send(6, 5)
assert(dots("Book")[1] == 0, "ciò che torna da uno scambio sembra nuovo")
send(7, 1)
assert(dots("Book")[3] == "1", `uno nuovo davvero non si conta: {dots("Book")[3]}`)
send(6, 1)
assert(dots("Book")[1] == 0, "il numero conta un reperto che non c'è più")
press("Book")
assert(dots("BookPanel")[1] == 0, "segni su un libro già visto")
print("libro ok")
