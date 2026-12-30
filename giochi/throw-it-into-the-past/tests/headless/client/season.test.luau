--!nocheck
-- La stagione su un telefono: la finestra, la Premium comprata con un numero finto, la creatura che segue, la fortuna per tutti.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local rs = game:GetService("ReplicatedStorage")
local Config = require(rs.Shared.Config)
local Rules = require(rs.Shared.Rules)
headless.viewport = Vector2.new(844, 390)
require("./ready")
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
a:SetAttribute("CanBuyThrows", true)
for _, player in { a, b } do
	headless.client(player, "game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)")
end
task.wait(1)
local function find(name)
	return headless.client(
		a,
		[[
		local item = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild(..., true)
		return item and item.AbsolutePosition + item.AbsoluteSize / 2, item and item.AbsoluteSize
	]],
		name
	)
end
local function tap(name)
	local at, size = find(name)
	assert(at, `manca il tasto {name}`)
	assert(math.min(size.X, size.Y) >= 43, `{name} è piccolo per un dito: {size}`)
	headless.tap(a, at)
	task.wait(0.5)
end
local function shot(name)
	headless.screenshot(a, { Path = "47-" .. name, Scale = 2 })
end
for index, product in Config.products do
	product.asset = 9000 + index
end
local function buy(id)
	local before = #headless.receipts
	headless.purchase = true
	MarketplaceService:PromptProductPurchase(a, Config.productById[id].asset)
	local deadline = os.clock() + 40
	while #headless.receipts == before do
		assert(os.clock() < deadline, `la ricevuta di {id} non arriva`)
		task.wait(0.2)
	end
	task.wait(0.6)
	return headless.client(a, "return _G.save.receipts[#_G.save.receipts] ~= nil")
end

-- Metà stagione: un salvataggio mostrato e basta, il server ha il suo
local save = Rules.newSave()
Rules.startSeason(save, os.time())
save.lifetime.discoveries = 3
save.lifetime.throws += 1500
Rules.claimSeason(save)
rs.State:FireClient(a, save, 0)
task.wait(0.3)
-- Finestra o cassetto aperti: joystick e salto spariscono, poi tornano
local function touch(on: boolean)
	assert(headless.client(a, "return game:GetService('GuiService').TouchControlsEnabled") == on, `controlli: non {on}`)
end
tap("Menu")
shot("menu")
touch(false)
headless.tap(
	a,
	headless.client(
		a,
		"local d = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild('Drawer', true) return d.AbsolutePosition + d.AbsoluteSize * Vector2.new(0.5, 0.97)"
	)
)
task.wait(0.4)
touch(false) -- un tocco nel vuoto del MENU non lo chiude
tap("CloseMenu")
touch(true)
tap("Gifts")
touch(false)
tap("Tab_Season pass")
rs.State:FireClient(a, save, 0)
task.wait(0.4)
shot("stagione")
tap("Close")
tap("PassShop")
tap("Tab_season")
shot("negozio")
tap("Close")
touch(true)

-- Un regalo annullato non devia l'acquisto dopo
headless.purchase = false
headless.client(a, "require(game.ReplicatedStorage.Shared.Net).Buy:FireServer('boost_cash', ...)", b.UserId)
task.wait(3)
assert(#headless.purchasePrompts == 1, "il regalo non si può chiedere")
assert(buy("boost_cash"), "il potenziamento non è segnato")
assert(headless.client(a, "return (_G.save.boosts.cash or 0) > 0"), "l'acquisto è finito a chi doveva avere il regalo")

-- La Premium vera, e la fortuna per tutti
assert(buy("season"), "la Premium non è confermata")
task.wait(0.5)
assert(headless.client(a, "return _G.save.season.premium"), "la Premium non arriva")
assert(buy("server_luck"), "la fortuna per tutti non è segnata")
task.wait(1.2)
local till = workspace:GetAttribute("ServerLuck")
assert(till and till - workspace:GetServerTimeNow() > 880, "la fortuna per tutti non parte")
assert(
	headless.client(b, "return game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild('Boost_everyone', true).Visible"),
	"gli altri non vedono la fortuna"
)
shot("fortuna")

assert(a:GetAttribute("Pal") == nil)
print("stagione ok")
