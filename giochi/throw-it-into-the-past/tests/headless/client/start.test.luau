-- I primi minuti di un giocatore nuovo, sul telefono, tutto vero: caricamento corto, subito il primo lancio, un tasto alla volta, la mano sul
-- passo giusto, la prima schiusa almeno Crystal, la prima clessidra e la festa con i lanci d'oro.
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config, Hall = require(rs.Shared.Config), require(rs.Shared.Hall)
local a = Players:GetPlayers()[1]
local b = Players:GetPlayers()[2]
headless.viewport = Vector2.new(844, 390)
headless.client(
	a,
	[[
	game:GetService('UserInputService').TouchEnabled = true
]]
)
local function ask(code, ...)
	return headless.client(
		a,
		"local gui, Client = game.Players.LocalPlayer.PlayerGui.Hud, game.Players.LocalPlayer.PlayerScripts.Client local Ui = require(Client.Ui) "
			.. code,
		...
	)
end
local function wait(what, seconds, code, ...)
	local till = os.clock() + seconds
	while not ask(code, ...) do
		assert(os.clock() < till, `non arriva: {what}`)
		task.wait(0.1)
	end
end
local function seen(name)
	return ask("local item = gui:FindFirstChild(..., true) return item ~= nil and Ui.seen(item)", name)
end
local function press(name)
	local at, size = ask(
		"local item = gui:FindFirstChild(..., true) return item.AbsolutePosition + item.AbsoluteSize / 2, item.AbsoluteSize",
		name
	)
	assert(math.min(size.X, size.Y) >= 43, `{name} è piccolo per un dito: {size}`)
	headless.tap(a, at)
end
local function shot(name)
	headless.screenshot(a, { Path = "00-inizio-" .. name, Scale = 2 })
end
local function step(words)
	wait(words, 30, "local card = gui.Tutorial.Step return card.Visible and card.Task.Text == ...", words)
end
-- La punta del dito sta sul tasto giusto
local function points(name)
	local inside = ask(
		[[
		local hand, item = gui.Tutorial.Hand, gui:FindFirstChild(..., true)
		local at, from, size = hand.AbsolutePosition + hand.AbsoluteSize / 2, item.AbsolutePosition, item.AbsoluteSize
		return hand.Visible and at.X > from.X - 40 and at.X < from.X + size.X + 40 and at.Y > from.Y - 40 and at.Y < from.Y + size.Y + 40
	]],
		name
	)
	assert(inside, `la mano non indica {name}`)
end

while not headless.client(a, [[return game.Players.LocalPlayer:GetAttribute("Loaded") == true]]) do
	task.wait(0.1)
end
-- non guarda niente e raddoppia il costo di ogni fotogramma; via solo a caricamento finito, o le sue attese restano appese
while not headless.client(b, [[return game.Players.LocalPlayer:GetAttribute("Loaded") == true]]) do
	task.wait(0.1)
end
b:Kick()
-- solo adesso: chi ascolta per primo si prende gli eventi già in coda, e il gioco resterebbe senza
headless.client(
	a,
	[[
	game.ReplicatedStorage:WaitForChild("State").OnClientEvent:Connect(function(save) _G.save = save end)
	game.ReplicatedStorage:WaitForChild("Threw").OnClientEvent:Connect(function(throw)
		if throw.userId == game.Players.LocalPlayer.UserId then _G.throws = (_G.throws or 0) + 1 _G.throw = throw end
	end)
]]
)
assert(ask('return gui.Tutorial:FindFirstChild("Story") == nil'), "storia obbligatoria all'ingresso")
wait("lancio immediato", 2, 'return Ui.seen(gui:FindFirstChild("Throw", true))')
step("THROW THE NET!")
task.wait(1)
assert(seen("Throw"), "manca Throw")
assert(ask('return gui:FindFirstChild("BagUpgrade", true) == nil'), "il tasto della rete c'è ancora")
for _, name in { "Train", "Book", "PassShop", "Menu", "PenButton", "Auto", "Golden", "Brake", "Event" } do
	local shown = if name == "Event"
		then ask("return gui:FindFirstChild('Event', true):FindFirstChildOfClass('Frame').Visible")
		else seen(name)
	assert(not shown, `{name} si vede già al primo lancio`)
end
points("Throw")
shot("lancia")
press("Throw")
step("TAP AT THE VERY TOP!")
task.wait(1.2)
shot("mira")
headless.tap(a, Vector2.new(400, 200))
wait("il primo lancio", 10, "return _G.throws == 1")
assert(ask("return _G.throw.mark") >= Config.firstMark, "la prima schiusa è comune")
step("TRAIN TO THROW FURTHER!")
task.wait(1.5)
points("Train")
assert(seen("PenButton"), "dopo la prima creatura manca PETS")
shot("allenati")
press("Train")
step("EVERY FLIP MAKES YOU STRONGER!")
task.wait(1)
shot("clessidra")
step("NOW THROW AGAIN!")
points("ThrowNow")
shot("clessidra-fatta")
press("ThrowNow")
step("TOP = BIGGER PETS!")
task.wait(1.2)
headless.tap(a, Vector2.new(400, 200))
wait("il secondo lancio", 10, "return _G.throws == 2")
wait("il quarto passo", 40, "return gui.Tutorial.Step.Visible")
task.wait(1.2)
shot("soldi")
step("FOLLOW THE ARROWS!")
task.wait(0.3)
assert(ask('return workspace:FindFirstChild("TutorialPath") ~= nil'), "mancano le frecce per terra")
shot("frecce")
local home
for index = 1, Config.maxPlayers do
	if workspace.Map[`Plot{index}`]:GetAttribute("Owner") == a.UserId then
		home = Hall.origin(index)
	end
end
local at = home * Hall.STALLS.hourglass * CFrame.new(Hall.STALL_PAD + Vector3.new(0, 3, 0))
headless.client(a, "game.Players.LocalPlayer.Character:PivotTo(...)", at)
a.Character:PivotTo(at)
wait("il negozio", 5, "return gui:FindFirstChild('StallPanel', true) ~= nil")
task.wait(1)
points("Buy")
shot("compra")
press("Buy")
wait("la clessidra", 5, "return _G.save.hourglass == 2 and _G.save.taught")
assert(ask("return _G.save.golden") >= Config.lessons.golden, "mancano i lanci d'oro")
task.wait(0.7)
shot("festa")
assert(not ask("return gui.Tutorial.Step.Visible or gui.Tutorial.Hand.Visible"), "il tutorial resta sullo schermo")
assert(ask('return workspace:FindFirstChild("TutorialPath") == nil'), "le frecce restano per terra")
print("primi minuti ok")
