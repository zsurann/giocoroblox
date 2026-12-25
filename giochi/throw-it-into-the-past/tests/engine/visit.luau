start()
task.wait(1)
local save = Rules.newSave()
for _, e in Config.eras do
	for i, o in Config.objects do
		if i % 2 == 0 then
			save.finds[Rules.key(o.id, e.id)] = { size = 1, mark = 1, copies = 1 }
		end
	end
	save.shards[e.id] = 0
end
fire("State", save, 0)
task.wait(1)
local Visit, Train = C("Visit"), C("Train")
local base = #workspace:GetDescendants()
local function worst(name, code) -- quanto dura, e il fotogramma peggiore
	local most, frames, last, from = 0, 0, os.clock(), os.clock()
	local c = RunReal.Heartbeat:Connect(function()
		local now = os.clock()
		frames, most, last = frames + 1, math.max(most, now - last), now
	end)
	code()
	c:Disconnect()
	local took = os.clock() - from
	print(string.format("%s %.1fs fps %.0f peggiore %.0fms", name, took, frames / took, most * 1000))
end
for _, era in { 1, #Config.eras } do
	worst("viaggio " .. Config.eras[era].id, function()
		Visit.go(era)
	end)
	if Visit.at ~= era then
		print("PROBLEMA non si arriva", era)
	end
	print("istanze dell'isola", #workspace:GetDescendants() - base)
	worst("sull'isola", function()
		task.wait(2)
	end)
	Visit.leave()
	task.wait(1)
end
print("istanze rimaste", #workspace:GetDescendants() - base)
worst("sul treno", function()
	Train.ride()
	task.wait(4)
end)
if not Train.riding then
	print("PROBLEMA non si sale sul treno")
end
Train.leave()
