--!nocheck
-- I potenziamenti, i pacchi di soldi e i regali: finché i prodotti non esistono non si vende nulla; con un numero finto si prova
-- la strada vera, dalla ricevuta alla consegna, una volta sola anche se Roblox la ripete.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local rs = game:GetService("ReplicatedStorage")
local Config = require(rs.Shared.Config)
headless.viewport = Vector2.new(844, 390)
require("./ready")
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
a:SetAttribute("CanBuyThrows", true)
b:SetAttribute("CanBuyThrows", true)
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
	assert(math.min(size.X, size.Y) >= 44, `{name} è piccolo per un dito: {size}`)
	headless.tap(a, at)
	task.wait(0.5)
end
local function shot(name)
	headless.screenshot(a, { Path = "46-" .. name, Scale = 2 })
end

local boxes = {}
for _, name in { "PassShop", "Book", "Menu" } do
	local center, size = find(name)
	assert(center, `manca il tasto {name}`)
	assert(size.X >= 44 and size.Y >= 44, `{name} è piccolo per un dito: {size}`)
	assert(center.Y + size.Y / 2 <= headless.viewport.Y, `{name} esce dallo schermo`)
	for _, box in boxes do
		local apart = (center - box.center):Abs() - (size + box.size) / 2
		assert(math.max(apart.X, apart.Y) >= -0.5, `{name} si sovrappone a un altro tasto`)
	end
	table.insert(boxes, { center = center, size = size })
end

tap("PassShop")
shot("negozio")
tap("Tab_boosts")
tap("Buy_boost_cash")
shot("potenziamenti")
assert(
	headless.client(a, "return not _G.save or next(_G.save.boosts) == nil"),
	"un prodotto senza numero è stato consegnato"
)
tap("Tab_cash")
shot("soldi")
tap("Gift")
shot("regalo")
tap("Tab_passes")
shot("regalo-pass")
tap("Tab_boosts")
tap("Odds")
shot("probabilita")
tap("Close")

-- Un acquisto vero: numeri finti, sul server e basta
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
assert(buy("boost_cash"), "la ricevuta non è segnata")
task.wait(1)
local left = headless.client(a, "return _G.save.boosts.cash")
assert(left > 850 and left <= 900, `il potenziamento dura {left}`)
assert(find("Boost_cash"), "manca il contatore")
shot("acceso")
local before = headless.client(a, "return _G.save.cash")
assert(buy("cash_30"), "il pacco non è segnato")
task.wait(0.5)
assert(headless.client(a, "return _G.save.cash") >= before + Config.boost.least, "i soldi non sono arrivati")

-- Il regalo: dal negozio di uno al salvataggio dell'altro
headless.purchase = true
headless.client(
	a,
	"for index, product in require(game.ReplicatedStorage.Shared.Config).products do product.asset = 9000 + index end"
)
tap("PassShop")
tap("Gift")
tap("Buy_cash2")
local deadline = os.clock() + 20
while not headless.client(b, "return _G.save and _G.save.given.cash2 == true") do
	assert(os.clock() < deadline, "il regalo non è arrivato")
	task.wait(0.5)
end
assert(headless.client(a, "return _G.save.given.cash2 == nil"), "chi regala se l'è tenuto")
tap("Close")

-- L'offerta: una, quando il recinto è pieno, e si chiude con un tocco
for _, pass in Config.passes do
	pass.asset = 8000
end
headless.client(
	a,
	[[
	local Client = game.Players.LocalPlayer.PlayerScripts.Client
	local Config = require(game.ReplicatedStorage.Shared.Config)
	for _, pass in Config.passes do pass.asset = 8000 end
	require(Client.Offers).penFull(_G.save)
]]
)
task.wait(0.6)
shot("offerta")
tap("OfferClose")
assert(not find("Offer"), "l'offerta non si chiude")
headless.client(a, "require(game.Players.LocalPlayer.PlayerScripts.Client.Offers).penFull(_G.save)")
task.wait(0.3)
assert(not find("Offer"), "la stessa offerta torna subito")
