-- Le scene grandi, una per una: Spedizioni, Guardiano, Tredicesima Ora, rinascita e Paradosso.
start()
task.wait(1)
local save = Rules.newSave()
save.force, save.rebirths, save.lifetime.rebirths, save.bag = 1e12, 9, 9, 8
for _, e in Config.eras do
	for i, o in Config.objects do
		if i % 3 == 0 then
			save.finds[Rules.key(o.id, e.id)] = { size = 1, mark = 1 + i % 4, copies = 1 }
		end
	end
end
Rules.repair(save)
Rules.equipBest(save)
World.setOwner(plots[1], player, save.rebirths, 0)
fire("State", save, 0)
task.wait(2)
local base = #workspace:GetDescendants()
local function wait(name, most, done) -- finché `done`; dice il fotogramma peggiore
	local worst, frames, last, from = 0, 0, os.clock(), os.clock()
	local c = RunReal.Heartbeat:Connect(function()
		local now = os.clock()
		frames, worst, last = frames + 1, math.max(worst, now - last), now
	end)
	repeat
		task.wait(0.1)
	until done(os.clock() - from) or os.clock() - from > most
	c:Disconnect()
	local took = os.clock() - from
	print(string.format("%s %.1fs fps %.0f peggiore %.0fms", name, took, frames / took, worst * 1000))
	if took > most then
		print("PROBLEMA non finisce", name)
	end
end
local function home(least) -- la scena è finita: la camera è tornata al giocatore
	return function(time)
		return time > least and camera.CameraType == Enum.CameraType.Custom
	end
end
local function clean(name, thing)
	if workspace:FindFirstChild(thing, true) then
		print("PROBLEMA resta nel mondo", name, thing)
	end
end

local key = next(save.finds)
local now = workspace:GetServerTimeNow()
if not Rules.explore(save, key, 3, 1, now - 9 * 3600) then
	print("PROBLEMA la spedizione non parte")
end
fire("Voyage", "go", save.voyages[1])
wait("spedizione: partenza", 25, home(2))
local chest, voyage = Rules.unpack(save, 1, now - 9 * 3600, now, math.random)
fire("Voyage", "open", voyage, chest)
wait("spedizione: forziere", 30, home(2))

workspace:SetAttribute("Guardian", 0)
wait("guardiano: arriva", 9, function(time)
	return time > 5
end)
if not workspace:FindFirstChild("guardian_face") then
	print("PROBLEMA il Guardiano non si vede")
end
workspace:SetAttribute("Guardian", 0.55)
wait("guardiano: spinto", 9, function(time)
	return time > 3
end)
workspace:SetAttribute("Guardian", 1)
wait("guardiano: cade", 12, function(time)
	return time > 9
end)
clean("guardiano", "guardian_face")
workspace:SetAttribute("Guardian", nil)

while Config.events[1].id ~= "thirteen" do
	table.remove(Config.events, 1)
end
local hour = Config.thirteen
hour.strokes, hour.from, hour.turn, hour.turns = 3, 3, 10, 1
Config.eventTiming.every, Config.eventTiming.seconds = workspace:GetServerTimeNow() + 20.5, 20
wait("tredicesima ora", 30, function(time)
	return time > 6 and not workspace:FindFirstChild("TimeHand")
end)
clean("tredicesima ora", "TimeHand")
Config.eventTiming.seconds = 0

for _, e in Config.eras do -- il museo intero: solo così si rinasce
	for _, o in Config.objects do
		Rules.record(save, Rules.key(o.id, e.id), 1, 1, 1)
	end
end
fire("State", save, 0)
task.wait(1)
for _, step in { { "rinascita", Rules.rebirth }, { "paradosso", Rules.paradox } } do
	if not step[2](save) then
		print("PROBLEMA non si può", step[1])
	end
	World.clear(plots[1])
	World.setOwner(plots[1], player, save.rebirths, save.paradoxes)
	plots[1].model:SetAttribute("Grown", workspace:GetServerTimeNow())
	fire("State", save, 0)
	wait(step[1], 25, home(3))
	task.wait(2)
end
clean("paradosso", "OtherSelf")
local sky = plots[1].growth:FindFirstChild("sky_1")
print("cielo", sky and sky:GetPivot().Position, "istanze prima", base, "dopo", #workspace:GetDescendants())
if not sky or math.abs(sky:GetPivot().Position.Y - 2) > 0.1 then
	print("PROBLEMA il cielo non è al suo posto")
end
