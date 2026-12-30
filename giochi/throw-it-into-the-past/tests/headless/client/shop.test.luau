-- Lancio multiplo e negozio: si compra il secondo posto dalla rete, due oggetti partono e tornano insieme, tutti e due
-- finiscono nel museo; il negozio dice prezzi e probabilità e finché i pass non esistono non vende nulla.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config = require(rs.Shared.Config)
local a = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
require("./quick")
a:SetAttribute("CanBuyThrows", true)
headless.purchase = true
local Rules = require(rs.Shared.Rules)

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
-- Il negozio mostra due file: le carte sotto si raggiungono scorrendo, come farebbe il dito.
local function scrollTo(name)
	headless.client(
		a,
		[[
		local item = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild(..., true)
		local list = item and item:FindFirstAncestorWhichIsA("ScrollingFrame")
		if list and item.AbsolutePosition.Y + item.AbsoluteSize.Y > list.AbsolutePosition.Y + list.AbsoluteSize.Y then
			list.CanvasPosition += Vector2.new(0, item.AbsolutePosition.Y + item.AbsoluteSize.Y - list.AbsolutePosition.Y - list.AbsoluteSize.Y)
		end
	]],
		name
	)
	task.wait(0.2)
end
local function tap(name)
	scrollTo(name)
	local at, size = find(name)
	assert(at, `manca il tasto {name}`)
	assert(math.min(size.X, size.Y) >= 43, `{name} è piccolo per un dito: {size}`)
	headless.tap(a, at)
	task.wait(0.5)
end
headless.client(
	a,
	[[
	_G.threw = {}
	_G.stateLeak = false
	game.ReplicatedStorage.State.OnClientEvent:Connect(function(save)
		_G.save = save
		if save.next ~= nil or save.more ~= nil then
			_G.stateLeak = true
		end
	end)
	game.ReplicatedStorage.Threw.OnClientEvent:Connect(function(throw) table.insert(_G.threw, throw) end)
]]
)

-- Senza soldi non si compra
tap("Menu")
tap("BagOpen")
tap("Hand2")
task.wait(0.3)
Config.hands.prices[1] = 0 -- solo sul server: basta a comprare
headless.screenshot(a, { Path = "sacca-telefono", Scale = 2 })
tap("Hand2")
task.wait(0.5)
assert(headless.client(a, "return _G.save.hands") == 2, "il secondo posto non è arrivato")
tap("Hand4") -- un posto dei Robux porta al negozio
assert(find("ShopPanel"), "il negozio non si apre dalla rete")
headless.screenshot(a, { Path = "negozio-telefono", Scale = 2 })
-- Un prodotto senza numero non vende nulla, anche se Roblox direbbe di sì
for _, list in { Config.passes, Config.products } do
	for _, thing in list do
		thing.asset = 0
	end
end
headless.client(
	a,
	[[
	local Config = require(game.ReplicatedStorage.Shared.Config)
	for _, list in { Config.passes, Config.products } do
		for _, thing in list do
			thing.asset = 0
		end
	end
]]
)
for _, name in { "Buy_vip", "Buy_cash2", "Buy_starter", "Buy_hand4", "Buy_hands", "Odds" } do
	tap(name)
	if name == "Odds" then
		assert(find("BagPanel"), "le probabilità non si aprono")
	end
end
assert(headless.client(a, "return next(_G.save.owned) == nil"), "un pass senza numero è stato consegnato")
tap("Close")

-- Un lancio vero: due oggetti
assert(
	headless.client(a, "return require(game.ReplicatedStorage.Shared.Rules).hands(_G.save) == 2"),
	"la sacca non è pronta per un lancio multiplo"
)
assert(headless.client(a, "return not _G.stateLeak"), "un aggiornamento dello stato espone i tesori prima del lancio")
local era = Config.eras[1].id
headless.client(a, "game.ReplicatedStorage.Throw:FireServer(...)", workspace:GetServerTimeNow())
task.wait(0.3)
local throw = headless.client(a, "return _G.threw[1]")
assert(throw and throw.rest and #throw.rest == 1, "è partito un oggetto solo")
local pair = { throw.object, throw.rest[1].object }
local home = os.clock() + 12
repeat
	task.wait(0.5)
until headless.client(
		a,
		"return game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild('PassShop', true).AbsolutePosition.X >= 0"
	) or os.clock() > home
task.wait(2)
for _, id in pair do
	assert(headless.client(a, "return _G.save.finds[...] ~= nil", Rules.key(id, era)), `{id} non è nel museo`)
end

-- Con un numero vero il VIP si compra dalla finestra di Roblox, e il server consegna solo ciò che Roblox conferma
assert(headless.client(a, "return not _G.stateLeak"), "il lancio multiplo espone la prossima uscita")
local income = Rules.income(headless.client(a, "return _G.save"), 0)
for _, pass in Config.passes do
	pass.asset = if pass.id == "vip" then 777001 else 0
end
headless.client(
	a,
	[[
	for _, pass in require(game.ReplicatedStorage.Shared.Config).passes do
		pass.asset = if pass.id == "vip" then 777001 else 0
	end
]]
)
headless.purchase = false -- chi ci ripensa non riceve nulla
tap("PassShop")
tap("Buy_vip")
task.wait(0.5)
assert(not headless.client(a, "return _G.save.owned.vip"), "il VIP è arrivato senza comprarlo")
headless.purchase = true
tap("Buy_vip")
task.wait(1)
local save = headless.client(a, "return _G.save")
assert(save.owned.vip and a:GetAttribute("Vip") == true, "il VIP non è arrivato")
assert(save.style.trail == "royal", "la scia reale non è addosso")
assert(math.abs(Rules.income(save, 0) / income - Config.vip.cash) < 1e-6, "il VIP non moltiplica i soldi")
headless.screenshot(a, { Path = "vip-negozio-telefono", Scale = 2 })
tap("Close")
task.wait(0.4)
headless.screenshot(a, { Path = "vip-casa", Scale = 2 })
for name, view in { tablet = Vector2.new(1180, 820), tv = Vector2.new(1920, 1080) } do
	headless.viewport = view
	task.wait(0.3)
	tap("PassShop")
	headless.screenshot(a, { Path = `vip-negozio-{name}` })
	tap("Close")
	tap("Menu")
	tap("BagOpen")
	headless.screenshot(a, { Path = `vip-sacca-{name}` })
	tap("Close")
end
