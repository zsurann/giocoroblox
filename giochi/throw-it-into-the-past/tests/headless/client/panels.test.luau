--!strict
-- Telefono: missioni, codici, lancio d'oro e libro. Con le foto.
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local phone = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
require("./quick")
task.wait(1)

local function gui(player, source)
	return headless.client(player, "local hud = game.Players.LocalPlayer.PlayerGui.Hud " .. source)
end
local function press(player, name)
	local center =
		gui(player, `local b = hud:FindFirstChild("{name}", true) return b.AbsolutePosition + b.AbsoluteSize / 2`)
	headless.client(player, "game:GetService('UserInputService').TouchEnabled = true")
	headless.tap(player, center)
end

-- Missioni e lanci d'oro compaiono dopo la prima scoperta: la prima si lancia senza interfaccia.
headless.client(phone, "game.ReplicatedStorage.Throw:FireServer(...)", workspace:GetServerTimeNow())
task.wait(Rules.show(2, true).total + 1)
press(phone, "Menu")
press(phone, "Missions")
task.wait(0.4)
headless.screenshot(phone, { Path = "4-missioni", Scale = 2 })
press(phone, "Tab_Achievements")
task.wait(0.2)
press(phone, "Claim_throws_1")
task.wait(0.3)
assert(gui(phone, [[return not hud:FindFirstChild("Claim_throws_1",true).Visible]]))
press(phone, "Close")
task.wait(0.2)
press(phone, "Menu")
press(phone, "Settings")
task.wait(0.4)
for _, name in { "musicMinus", "effectsMinus", "light", "trades" } do
	press(phone, name)
	task.wait(0.2)
end
assert(
	gui(
		phone,
		[[return math.abs(game.SoundService.Music.Volume-0.144)<0.001 and math.abs(game.SoundService.Effects.Volume-0.9)<0.001 and not game.Lighting.GlobalShadows]]
	)
)
gui(phone, [[hud:FindFirstChild("CodeBox", true).Text = "quack"]])
press(phone, "Redeem")
task.wait(0.4)
assert(
	gui(phone, [[return hud:FindFirstChild("Result", true).Text]]) == "+3 GOLDEN THROWS!",
	"il codice non si riscatta dal telefono"
)
headless.screenshot(phone, { Path = "4-codici", Scale = 2 })
press(phone, "Close")
task.wait(0.2)
local function board()
	return gui(phone, [[return hud:FindFirstChild("Board", true).Visible]])
end
assert(board() == false, "la classifica deve partire chiusa")
press(phone, "Menu")
press(phone, "Top")
task.wait(0.7)
assert(board() == true, "TOP non apre la classifica")
headless.screenshot(phone, { Path = "4-classifica", Scale = 2 })
press(phone, "Menu")
press(phone, "Top")
task.wait(0.1)
assert(board() == false, "TOP non chiude la classifica")
press(phone, "Golden")
task.wait(0.5)
headless.screenshot(phone, { Path = "4-oro", Scale = 2 })
press(phone, "Throw")
task.wait(0.7)
assert(
	gui(
		phone,
		[[return string.find(hud:FindFirstChild("Launch", true).Parent:FindFirstChild("Luck").Text, "⭐ LUCK x", 1, true) ~= nil]]
	),
	"mirando non si vede la fortuna del lancio d'oro"
)
headless.screenshot(phone, { Path = "4-mira-oro", Scale = 2 })
press(phone, "Back")
task.wait(0.4)
press(phone, "Book")
task.wait(0.3)
headless.screenshot(phone, { Path = "4-libro", Scale = 2 })
press(phone, "Close")
task.wait(0.2)
assert(gui(phone, [[return hud:FindFirstChild("BookPanel") == nil]]), "il libro non si chiude")
print("pannelli ok")
