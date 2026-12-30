plots[1].model:SetAttribute("Owner", 42) -- FLOORS apre il museo di chi gioca
start()
task.wait(1)
local save = Rules.newSave()
for _, o in Config.objects do
	for i, e in Config.eras do
		save.finds[Rules.key(o.id, e.id)] = { size = i % 4 + 1, mark = i % 6 + 1, copies = 7 }
	end
end
save.force, save.cash, save.rebirths, save.golden, save.best = 1e13, 1.234e14, 12, 3, 5000000
save.crossed = true -- senza, le epoche del futuro non hanno ancora il loro tasto
fire("State", save, 2)
task.wait(1)
local seen = {}
local function shown(d)
	while d ~= gui do
		if d:IsA("GuiObject") and (not d.Visible or d.AbsoluteSize.X < 3) then
			return false
		end
		d = d.Parent
	end
	return true
end
local function check(where)
	task.wait(0.4)
	for _, d in gui:GetDescendants() do
		if
			(d:IsA("TextLabel") or d:IsA("TextButton"))
			and d.Text ~= ""
			and d.AbsoluteSize.X > 0
			and shown(d)
			and not d.TextFits
			and not seen[d]
		then
			seen[d] = true
			print(where, "NON CI STA", d:GetFullName(), d.Text, d.AbsoluteSize, d.TextBounds)
		end
	end
end
check("casa")
local Hud, Ui = C("Hud"), C("Ui")
Hud.setMode("aim")
task.wait(2)
check("mira")
Hud.setMode("home")
task.wait(1)
for _, name in { "Book", "Rebirth", "Missions", "Settings", "TradeButton", "Floors", "Workshop" } do
	press(name)
	task.wait(0.6)
	check(name)
	if name == "Book" then
		for i = 1, #Config.eras + 1 do
			press("Tab" .. i)
			check("Tab" .. i)
		end
	end
	if name == "Rebirth" then
		press("TimeTree")
		task.wait(0.6)
		check("Albero")
	end
	if name == "Workshop" then
		press("Tab_capsule")
		check("Capsula")
	end
	if name == "TradeButton" then
		press("History")
		check("Storico")
	end
	press("Close")
	task.wait(0.4)
end
local items = {}
for key in Meshes.names do
	if #items < 7 then
		table.insert(items, { key = key, size = 4, mark = 4, copies = 12 })
	end
end
local four = { items[1], items[2], items[3], items[4] }
fire("TradeAsk", 43)
task.wait(1)
check("richiesta")
fire("Trade", {
	partner = "TwentyCharacterNames",
	mine = four,
	theirs = four,
	sendable = items,
	meReady = true,
	theyReady = false,
	saving = false,
})
task.wait(1)
check("scambio")
fire("Trade", nil)
task.wait(0.5)
fire("News", { userId = 42, name = "Tester", key = "crown_ice", size = 4, mark = 5, rarity = 5e6, isNew = true })
task.wait(1.5)
check("notizia")
print("finito")
