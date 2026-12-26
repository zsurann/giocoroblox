start()
task.wait(1)
local save = Rules.newSave()
for _, o in Config.objects do
	save.objects[o.id] = true
end
save.force = 1e12
fire("State", save, 0)
World.setOwner(plots[1], player, 3)
local folder = plots[1].model
task.wait(1)
local base = #workspace:GetDescendants()
local t0, seen = os.clock(), {}
local CASES = { { 5, 1, 1, 3, 1 }, { 6, 1, 2, 4, 5 }, { 5, 2, 3, 5, 3 } } -- oggetto, epoca, taglia, segno, sfere: cambiali per provarne altri
while os.clock() - t0 < 50 do
	local case = table.remove(CASES, 1)
	if not case then
		break
	end
	local o, e, size, mark, clicks = table.unpack(case)
	local full = true
	local key = Rules.key(Config.objects[o].id, Config.eras[e].id)
	local reveal = Rules.reveal(key, size, mark, full)
	local show = Rules.show(e, full, reveal, Rules.rank(size, mark), clicks)
	local throw = {
		userId = 42,
		object = Config.objects[o].id,
		era = e,
		years = Config.eras[e].from * 1.4,
		stage = 2,
		perfect = true,
		frame = false,
		size = size,
		mark = mark,
		isNew = full,
		full = full,
		golden = false,
		copies = 1,
		rarity = Rules.rarity(size, mark),
		luck = 6,
		clicks = clicks,
		rest = if #CASES == 1 -- il secondo lancio è triplo
			then {
				{ object = "crown", size = 2, mark = 2, rarity = 40, isNew = true },
				{ object = "lotus", size = 1, mark = 1, rarity = 1, isNew = false },
			}
			else nil,
	}
	local frames, worst, last = 0, 0, os.clock()
	local c = RunReal.Heartbeat:Connect(function()
		local n = os.clock()
		frames += 1
		worst = math.max(worst, n - last)
		last = n
	end)
	local s = os.clock()
	task.delay(show.landAt, function()
		World.place(plots[1], key, { size = size, mark = mark, copies = 1 })
	end)
	fire("Threw", throw)
	task.wait(0.5)
	repeat
		task.wait(0.1)
	until camera.CameraType == Enum.CameraType.Custom or os.clock() - s > 30
	local took = os.clock() - s
	c:Disconnect()
	print(
		key,
		size,
		mark,
		reveal,
		string.format("%.1fs previsti %.1f fps %.0f peggiore %.0fms", took, show.total, frames / took, worst * 1000)
	)
	save.finds[key] = { size = size, mark = mark, copies = 1 }
	fire("State", save, 0)
	task.wait(0.4)
end
task.wait(3)
print(
	"istanze prima",
	base,
	"dopo",
	#workspace:GetDescendants(),
	"memoria",
	REAL:GetService("Stats"):GetTotalMemoryUsageMb()
)
