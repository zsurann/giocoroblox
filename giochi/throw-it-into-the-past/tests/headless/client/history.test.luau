-- Lo storico pieno, nei tre formati: pagine e caselle al massimo.
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.viewport = Vector2.new(844, 390)
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
require("./ready")
task.wait(2)
local function press(name)
	local center = headless.client(
		a,
		[[
		local b = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild(..., true)
		assert(b and b.Visible, "manca il pulsante " .. ...)
		return b.AbsolutePosition + b.AbsoluteSize / 2
	]],
		name
	)
	headless.tap(a, center)
	task.wait(0.25)
end
local function shows(text)
	return headless.client(
		a,
		[[
		for _, label in game.Players.LocalPlayer.PlayerGui.Hud.HistoryPanel:GetDescendants() do
			if label:IsA("TextLabel") and string.find(label.Text, ..., 1, true) then return true end
		end
		return false
	]],
		text
	)
end

press("Menu")
press("TradeButton")
press("History")
assert(shows("No trades yet"), "lo storico vuoto non lo dice")
press("Close")

local full, list = {}, {}
for _, key in { "lotus_grandpa", "hourglass_pirate", "butterfly_lava", "world_space" } do
	full[key] = { size = 4, mark = 5, copies = 12 }
end
for index = 1, 20 do
	list[index] = { at = os.time() - index * 5000, with = b.UserId, gave = full, got = full }
end
rs.History:FireClient(a, list)
for index, size in { Vector2.new(844, 390), Vector2.new(1024, 768), Vector2.new(1280, 720) } do
	headless.viewport = size
	task.wait(0.1)
	press("Menu")
	press("TradeButton")
	if index == 1 then
		headless.screenshot(a, { Path = "13-telefono-scambi", Scale = 2 })
	end
	press("History")
	press("Older")
	assert(shows("2 / 20") and shows(b.Name) and shows("2h ago"), "la pagina dello storico è sbagliata")
	headless.screenshot(a, { Path = `14-storico-{size.X}`, Scale = if index == 1 then 2 else 1 })
	press("Newer")
	assert(shows("1 / 20"))
	press("Close")
end
print("storico ok")
