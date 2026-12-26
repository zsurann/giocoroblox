-- Le bancarelle: ci si passa accanto e il negozio si apre, si compra, si indossa, ci si allontana e si chiude. Chi lo chiude
-- con la X non se lo ritrova davanti finché non si allontana. Su telefono, tablet e televisore.
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config = require(rs.Shared.Config)
local Hall = require(rs.Shared.Hall)
local a = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
local CHEAP = [[
	local Config = require(game.ReplicatedStorage.Shared.Config)
	Config.hourglasses[2].price, Config.styles.trail[2].price = 0, -1
]]
headless.client(a, CHEAP .. "game:GetService('UserInputService').TouchEnabled = true")
Config.hourglasses[2].price, Config.styles.trail[2].price = 0, -1
require("./ready")
task.wait(2)
headless.client(a, "game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)")
local function find(name)
	return headless.client(
		a,
		[[
		local item = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild(..., true)
		return item and item.AbsolutePosition + item.AbsoluteSize / 2, item and item.AbsoluteSize, item and item.Parent.Name
	]],
		name
	)
end
local function tap(name)
	local at, size = find(name)
	assert(at, `manca il tasto {name}`)
	assert(headless.viewport.Y > 400 or math.min(size.X, size.Y) >= 43, `{name} è piccolo per un dito: {size}`)
	headless.tap(a, at)
	task.wait(0.6)
end
local home
for index = 1, Config.maxPlayers do
	if workspace.Map[`Plot{index}`]:GetAttribute("Owner") == a.UserId then
		home = Hall.origin(index)
	end
end
local function go(kind, far)
	local at = home * Hall.STALLS[kind] * CFrame.new(Hall.STALL_PAD + Vector3.new(0, 3, far or 0))
	headless.client(a, "game.Players.LocalPlayer.Character:PivotTo(...)", at)
	a.Character:PivotTo(at)
	task.wait(0.8)
end
local function text(name, label)
	return headless.client(
		a,
		"local n, l = ... local b = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild(n, true) for _, t in b:GetDescendants() do if t:IsA('TextLabel') and t.Text ~= '' and (l == nil or t.Name == l) then return t.Text end end",
		name,
		label
	)
end

assert(not find("StallPanel"), "il negozio è aperto da lontano")
go("hourglass")
assert(find("StallPanel"), "accanto alla bancarella il negozio non si apre")
headless.screenshot(a, { Path = "bancarella-clessidre-telefono", Scale = 2 })
tap("Ware5")
assert(string.find(text("Buy"), "FIRST"), "una clessidra lontana sembra in vendita")
tap("Buy")
tap("Ware2")
tap("Buy")
assert(headless.client(a, "return _G.save.hourglass") == 2, "la clessidra non è arrivata")
headless.screenshot(a, { Path = "bancarella-clessidre-comprata", Scale = 2 })
task.wait(1.2)
assert(string.find(text("Buy"), "%$1"), `dopo l'acquisto non si passa alla prossima: {text("Buy")}`)
tap("Close")
task.wait(1)
assert(not find("StallPanel"), "la X non chiude, o il negozio si riapre addosso")
go("hourglass", 14)
go("hourglass")
assert(find("StallPanel"), "tornando il negozio non si riapre")
go("hourglass", 14)
assert(not find("StallPanel"), "allontanandosi il negozio resta aperto")

go("trail")
headless.screenshot(a, { Path = "bancarella-scie-telefono", Scale = 2 })
tap("Buy")
task.wait(0.4)
assert(headless.client(a, "return _G.save.trails.berry and _G.save.style.trail") == "berry", "la scia non è arrivata")
tap("Ware1")
assert(string.find(text("Buy"), "WEAR"), "una scia propria non si può rimettere")
tap("Buy")
assert(headless.client(a, "return _G.save.style.trail") == "auto", "la scia scelta non è addosso")
tap("Ware11")
headless.screenshot(a, { Path = "bancarella-scie-cara", Scale = 2 })
for name, view in { tablet = Vector2.new(1180, 820), tv = Vector2.new(1920, 1080) } do
	headless.viewport = view
	task.wait(0.4)
	headless.screenshot(a, { Path = `bancarella-scie-{name}` })
end
tap("Close")
go("hourglass")
headless.screenshot(a, { Path = "bancarella-clessidre-tv" })
tap("GoTrain")
task.wait(1)
assert(
	headless.client(a, "return game.Players.LocalPlayer.PlayerGui.Hud.Training.Visible"),
	"TRAIN non parte dalla bancarella"
)
print("bancarelle ok")
