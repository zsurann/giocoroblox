-- La ruota della fortuna con il server vero: compare all'ingresso una volta sola, l'icona con il conto alla rovescia, il giro
-- gratis, l'acquisto, e chi non può comprare non se la trova davanti senza un giro.
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local Config = require(rs.Shared.Config)
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.viewport = Vector2.new(844, 390)
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
require("./open") -- senza ready.luau: qui la ruota non si spegne
-- Solo il client del gioco deve ricevere il primo State in coda: da quello dipende Loaded.
headless.client(
	a,
	"_G.spins = {} game:GetService('ReplicatedStorage'):WaitForChild('Gift', 30).OnClientEvent:Connect(function(...) table.insert(_G.spins, { ... }) end)"
)
for _, player in { a, b } do -- la schermata nasce dopo i remote
	headless.client(player, "assert(game.Players.LocalPlayer.PlayerGui:WaitForChild('Hud', 25), 'manca la schermata')")
end
local function gui(player, source, ...)
	return headless.client(
		player,
		"local hud = game.Players.LocalPlayer.PlayerGui.Hud local Ui = require(game.Players.LocalPlayer.PlayerScripts.Client.Ui) "
			.. source,
		...
	)
end
local function seen(name, player)
	return gui(player or a, "local b = hud:FindFirstChild(..., true) return b ~= nil and Ui.seen(b)", name)
end
local function words(name)
	return gui(a, "return hud:FindFirstChild(..., true).Text", name)
end
local function label(button) -- la scritta grande di un tasto
	return gui(
		a,
		[[
		for _, each in hud:FindFirstChild(..., true):GetChildren() do
			if each:IsA("TextLabel") then return each.Text end
		end
	]],
		button
	)
end
local function press(name)
	local at, size = gui(
		a,
		"local b = hud:FindFirstChild(..., true) assert(b, 'manca ' .. ...) return b.AbsolutePosition + b.AbsoluteSize / 2, b.AbsoluteSize",
		name
	)
	assert(math.min(size.X, size.Y) >= 44, `{name} è piccolo per un dito: {size}`)
	headless.tap(a, at)
	task.wait(0.6)
end
local function shot(name)
	headless.screenshot(a, { Path = "57-ruota-" .. name, Scale = 2 })
end
local function appears(player, what)
	local deadline = os.clock() + 25
	while not seen("WheelPanel", player) do
		assert(os.clock() < deadline, what)
		task.wait(0.2)
	end
	if player == a then
		print(
			"Ruota visibile a",
			os.clock(),
			"s, ingresso durato",
			gui(a, "return game.Players.LocalPlayer:GetAttribute('JoinSeconds')"),
			"s"
		)
	end
	task.wait(1)
end

appears(a, "all'ingresso la ruota non compare")
shot("ingresso")
local total = 0
for index, slice in Config.gifts.wheel do
	local odds = gui(a, "return hud:FindFirstChild(..., true).Odds.Text", `Slice{index}`)
	assert(odds == `{slice.weight}%`, `spicchio {index}: probabilità {odds}`)
	total += slice.weight
end
assert(total == 100 and words("Rare") == "FORTUNE PEACOCK  2%", words("Rare"))
assert(label("Spin") == "SPIN!", label("Spin"))

-- Il giro gratis: si ferma sullo spicchio mandato dal server, quello più in alto
local function landed(what)
	local index = gui(a, "return _G.spins[#_G.spins][2]")
	local high, best = math.huge, 0
	for number = 1, #Config.gifts.wheel do
		local y = gui(
			a,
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
	assert(words("Prize") ~= "", `{what}: il premio non si legge`)
end
press("Spin")
assert(words("Prize") == "", "il premio si vede prima della fine")
shot("gira")
press("Spin") -- salta l'attesa
landed("salto")
shot("premio")
if seen("Jackpot") then
	press("Jackpot")
end
assert(string.find(label("Spin"), "^FREE IN 2[34]h"), label("Spin"))

-- Senza giri il tasto d'acquisto diventa quello grande; dove è vietato non esiste
a:SetAttribute("CanBuyThrows", true)
task.wait(1.2)
assert(seen("Buy_spins_3"), "manca il tasto d'acquisto")
assert(
	gui(
		a,
		"return hud:FindFirstChild('Buy_spins_3', true).AbsoluteSize.Y > hud:FindFirstChild('Spin', true).AbsoluteSize.Y"
	)
)
shot("senza-giri")
a:SetAttribute("CanBuyThrows", false)
task.wait(1.2)
assert(not seen("Buy_spins_3"), "i giri si vendono dove è vietato")
a:SetAttribute("CanBuyThrows", true)

-- Chiusa, non torna; l'icona dice quanto manca e la riapre
press("Close")
task.wait(4)
assert(not seen("WheelPanel"), "la ruota torna da sola")
assert(seen("WheelIcon") and string.find(words("WheelClock"), "^2[34]h"), words("WheelClock"))
shot("casa")
press("WheelIcon")
assert(seen("WheelPanel"), "l'icona non apre la ruota")

-- Un acquisto simulato: la finestra resta aperta e i tre giri arrivano
local product = Config.productById.spins_3
product.asset = 9901
headless.client(a, "require(game.ReplicatedStorage.Shared.Config).productById.spins_3.asset = 9901")
headless.purchase = true
task.wait(1.2)
press("Buy_spins_3")
local deadline = os.clock() + 40
while label("Spin") ~= "SPIN! x3" do
	assert(os.clock() < deadline, `i giri comprati non arrivano: {label("Spin")}`)
	task.wait(0.2)
end
assert(seen("WheelPanel"))
shot("comprati")
gui(a, "Ui.calm = function() return true end")
press("Spin")
landed("calma")
if seen("Jackpot") then
	press("Jackpot")
end
gui(a, "Ui.calm = function() return false end")

-- Il pavone: il momento grande
gui(a, "for _, c in hud:GetDescendants() do if c.Name == 'Wheel' then _G.wheel = c end end")
rs.Gift:FireClient(a, "spin", 1, { pal = true })
task.wait(7)
assert(seen("Jackpot"), "il pavone non ha il suo momento")
shot("pavone")
press("Jackpot")
press("Close")

-- Il posto dell'icona: non copre nulla, su tutti gli schermi
for name, size in
	{
		pc = Vector2.new(1280, 720),
		telefono = Vector2.new(844, 390),
		tablet = Vector2.new(1024, 768),
		tv = Vector2.new(1920, 1080),
	}
do
	headless.viewport = size
	task.wait(1.5)
	local problem = gui(
		a,
		[[
		local icon = hud:FindFirstChild("WheelIcon", true)
		local at, mine = icon.AbsolutePosition, icon.AbsoluteSize
		if math.min(mine.X, mine.Y) < 44 then return `piccola: {mine}` end
		if not icon.Selectable then return "il controller non la raggiunge" end
		local clock = hud:FindFirstChild("WheelClock", true)
		local low = clock.AbsolutePosition.Y + clock.AbsoluteSize.Y
		for _, other in hud:GetDescendants() do
			if other:IsA("GuiButton") and other ~= icon and Ui.seen(other) and other.AbsoluteSize.X > 0 then
				local p, s = other.AbsolutePosition, other.AbsoluteSize
				if p.X < at.X + mine.X and at.X < p.X + s.X and p.Y < low and at.Y < p.Y + s.Y then
					return `copre {other.Name}`
				end
			end
		end
		return ""
	]]
	)
	assert(problem == "", `{name}: {problem}`)
	shot("casa-" .. name)
	press("WheelIcon")
	shot("finestra-" .. name)
	-- con la cornice d'oro (5% sotto il riquadro) sta tutta nello schermo
	local out = gui(
		a,
		[[
		local panel = hud.WheelPanel:FindFirstChildOfClass("Frame")
		return panel.AbsolutePosition.Y + panel.AbsoluteSize.Y * 1.05 - (hud.AbsolutePosition.Y + hud.AbsoluteSize.Y)
	]]
	)
	assert(out <= 0, `{name}: la ruota esce in basso di {out}`)
	press("Close")
end
headless.viewport = Vector2.new(844, 390)

-- Chi torna senza giro: la vede solo se può comprare
local id, name = b.UserId, b.Name
appears(b, "al secondo giocatore la ruota non compare")
headless.client(b, "game.ReplicatedStorage.Gift:FireServer('spin')")
task.wait(2)
local function rejoin(can)
	headless.leave(b)
	task.wait(4)
	b = headless.join(id, name)
	headless.client(
		b,
		"require(game:GetService('ReplicatedStorage'):WaitForChild('Shared'):WaitForChild('Config')).productById.spins_3.asset = 9901"
	)
	b:WaitForChild("leaderstats", 20)
	local deadline = os.clock() + 25
	while not headless.client(b, "return game.Players.LocalPlayer:GetAttribute('Loaded') == true") do
		assert(os.clock() < deadline, "b non ha caricato")
		task.wait(0.2)
	end
	-- b non ha mai lanciato: il tutorial la tratterrebbe. Prima la legge del paese, poi si toglie il tutorial.
	b:SetAttribute("CanBuyThrows", can)
	task.wait(0.5)
	headless.client(b, "require(game.Players.LocalPlayer.PlayerScripts.Client.Hud).coached = false")
end
rejoin(false)
task.wait(5)
assert(not seen("WheelPanel", b), "compare a chi non ha giri e non può comprare")
rejoin(true)
appears(b, "a chi può comprare non compare")
print("ruota ok")
