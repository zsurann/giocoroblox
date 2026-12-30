--!strict
-- Telefono: missioni, codici, lancio d'oro e libro. Con le foto.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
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

local function icons(page: string, model: string)
	task.wait(0.5)
	headless.client(
		phone,
		[[
		local page, model = ...
		local hud = game.Players.LocalPlayer.PlayerGui.Hud
		local root = if page == "Hud" then hud else assert(hud:FindFirstChild(page, true), page)
		local found = false
		local picture = Instance.new("ImageLabel") -- le icone del gioco stanno tutte in un foglio solo
		local drawn = require(game.Players.LocalPlayer.PlayerScripts.Client.Icons).draw(picture, model)
		for _, item in root:GetDescendants() do
			if item:IsA("ViewportFrame") and item:GetAttribute("Model") == model then
				found = true
			elseif drawn and item:IsA("ImageLabel") and item.Image == picture.Image then
				found = found or item.ImageRectOffset == picture.ImageRectOffset
			elseif item:IsA("TextLabel") then
				local words = string.gsub(item.Text, utf8.char(0xFE0F), "")
				if utf8.len(words) == 1 then
					local emoji = utf8.codepoint(words) >= 0x1F000 or string.find("♾⚡✨⭐⏳☄⚙⚒⏪", words, 1, true)
					assert(not emoji, item:GetFullName() .. " " .. words)
				end
			end
		end
		assert(found, "manca " .. model)
	]],
		page,
		model
	)
	headless.screenshot(phone, { Path = "icone-" .. page })
end

-- Missioni e lanci d'oro compaiono dopo la prima scoperta: la prima si lancia senza interfaccia.
headless.client(phone, "game.ReplicatedStorage.Throw:FireServer(...)", workspace:GetServerTimeNow())
require("./landed")(phone)
icons("Hud", "icon_train")
press(phone, "Gifts")
icons("GiftsPanel", "icon_gift")
press(phone, "Tab_Season pass")
icons("GiftsPanel", "icon_golden")
press(phone, "Close")
task.wait(0.3)
press(phone, "PassShop")
icons("ShopPanel", "icon_shop") -- il VIP ora ha il suo quadro
press(phone, "Close")
task.wait(0.3)
press(phone, "Menu")
press(phone, "Missions")
task.wait(0.4)
headless.screenshot(phone, { Path = "4-missioni", Scale = 2 })
press(phone, "Tab_Achievements")
icons("Achievements", "icon_rocket")
press(phone, "Claim_throws_1")
task.wait(0.3)
assert(gui(phone, [[return not hud:FindFirstChild("Claim_throws_1",true).Visible]]))
press(phone, "Close")
task.wait(0.2)
press(phone, "Menu")
press(phone, "Settings")
icons("SettingsPanel", "icon_train") -- niente ingranaggi: la clessidra
press(phone, "Tab_Records")
icons("Records", "icon_fire")
press(phone, "Tab_Settings")
task.wait(0.3)
for _, name in { "musicMinus", "effectsMinus", "light", "trades" } do
	press(phone, name)
	task.wait(0.2)
end
assert(
	gui(
		phone,
		[[return math.abs(game.SoundService.Music.Volume-0.18)<0.001 and math.abs(game.SoundService.Effects.Volume-0.9)<0.001 and not game.Lighting.GlobalShadows]]
	)
)
assert(
	gui(
		phone,
		[[local box, guide = hud:FindFirstChild("CodeBox", true), hud:FindFirstChild("HowToPlay", true)
		return hud:FindFirstChild("Result", true).AbsolutePosition.X >= box.AbsolutePosition.X + box.AbsoluteSize.X
			and guide.AbsolutePosition.X >= hud:FindFirstChild("Result", true).AbsolutePosition.X + hud:FindFirstChild("Result", true).AbsoluteSize.X]]
	),
	"i codici coprono HOW TO PLAY"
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
assert(
	gui(phone, [[return hud:FindFirstChild("Board", true) == nil and hud:FindFirstChild("Top", true) == nil]]),
	"la classifica sta sui tabelloni della mappa, non sullo schermo"
)
press(phone, "Golden")
task.wait(0.5)
-- mirando resta solo la barra (lavoro/UI.md): che il lancio sia d'oro lo dice il tasto, prima
local function on()
	return gui(
		phone,
		[[for _, words in hud:FindFirstChild("Golden", true):GetDescendants() do
			if words:IsA("TextLabel") and words.Text == "ON!" then
				return true
			end
		end
		return false]]
	)
end
assert(on(), "il tasto non dice che il lancio d'oro è acceso")
headless.screenshot(phone, { Path = "4-oro", Scale = 2 })
press(phone, "Throw")
task.wait(0.7)
headless.screenshot(phone, { Path = "4-mira-oro", Scale = 2 })
press(phone, "Back")
task.wait(0.4)
assert(on(), "annullare la mira spegne il lancio d'oro")
press(phone, "Book")
task.wait(0.3)
headless.screenshot(phone, { Path = "4-libro", Scale = 2 })
press(phone, "Close")
task.wait(0.2)
assert(gui(phone, [[return hud:FindFirstChild("BookPanel") == nil]]), "il libro non si chiude")
print("pannelli ok")
