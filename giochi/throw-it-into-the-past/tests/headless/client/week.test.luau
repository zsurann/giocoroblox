--!nocheck
-- Le versioni nel Libro, le sfide della settimana e il tabellone dei PERFECT, su un telefono.
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
headless.viewport = Vector2.new(844, 390)
require("./ready")
local a = Players:GetPlayers()[1]
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
headless.client(a, "game:GetService('UserInputService').TouchEnabled = true")
task.wait(1)

local function gui(source, ...)
	return headless.client(a, "local hud = game.Players.LocalPlayer.PlayerGui.Hud " .. source, ...)
end
local function press(name)
	headless.tap(a, gui("local b = hud:FindFirstChild(..., true) return b.AbsolutePosition + b.AbsoluteSize / 2", name))
	task.wait(0.4)
end
local function reads(words)
	return gui(
		[[
		local words = ...
		for _, item in hud:GetDescendants() do
			if item:IsA("TextLabel") and string.find(item.Text, words, 1, true) then return true end
		end
		return false
	]],
		words
	)
end

local save = Rules.newSave()
Rules.startWeek(save, os.time())
for index, object in Config.objects do
	local key = Rules.key(object.id, "ice")
	Rules.record(save, key, 1, 1, 1)
	for mark = 2, #Config.marks do
		if (index * 7 + mark * 5) % (mark + 2) < 2 then
			Rules.record(save, key, 1, mark, 1)
		end
	end
end
save.force = Config.eras[3].force
save.lifetime.perfect += 34
save.lifetime.throws += 210
save.lifetime.visitors += 10
Rules.payWeek(save)
save.powers = {} -- niente scena del potere: coprirebbe le finestre
local ranks = {}
for index = 1, 9 do
	ranks[index] = { userId = 1000 + index, name = `Player {index}`, score = 100 - index * 9 }
end
local function send()
	rs.Board:FireClient(a, "week", ranks)
	rs.State:FireClient(a, save, 0)
	task.wait(0.3)
end
local function open(name)
	for _ = 1, 6 do -- il server rimanda il salvataggio vero quando vuole
		send()
		press(name)
		if reads("16/") then
			return
		end
		if gui("return hud:FindFirstChild('Close', true) ~= nil") then
			press("Close")
		end
	end
end

open("Book")
headless.screenshot(a, { Path = "45-libro", Scale = 2 })
press("Versions")
task.wait(0.4)
headless.screenshot(a, { Path = "45-versioni", Scale = 2 })
assert(reads("+1% cash forever"), "la pagina completa non lo dice")
assert(
	reads(
		`{save.lifetime.versions}/{(if Rules.crossed(save) then #Config.eras else Config.past) * #Config.objects * #Config.marks}`
	),
	"manca il conto delle versioni"
)
local size = gui("return hud:FindFirstChild('Versions', true).AbsoluteSize")
assert(size.X >= 44 and size.Y >= 44, `VERSIONS è piccolo: {size}`)
press("Tab2")
assert(reads("0/16"), "cambiando epoca le versioni spariscono")
press("Versions")
assert(gui("return hud:FindFirstChild('Detail', true) ~= nil"), "non si torna ai reperti")
press("Close")

press("Menu")
send()
press("Missions")
press("Tab_Weekly")
task.wait(0.4)
headless.screenshot(a, { Path = "45-settimana", Scale = 2 })
assert(reads("34 (#8)"), "manca il posto nella gara")
assert(reads(Rules.challenges(save.week.week)[1].text), "mancano le sfide")
local week = headless.client(
	a,
	[[
	for _, part in game:GetService("CollectionService"):GetTagged("Ranking") do
		if part:GetAttribute("Kind") == "week" then
			for _, item in part.Ranking:GetDescendants() do
				if item:IsA("TextLabel") and item.Text == "🎯 34" then return true end
			end
		end
	end
	return false
]]
)
assert(week, "il tabellone della settimana non mi mostra")
print("versioni e settimana ok")
