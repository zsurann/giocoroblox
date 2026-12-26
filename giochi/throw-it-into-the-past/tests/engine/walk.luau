World.setOwner(plots[1], player, 5)
local Hall = require(rs.Shared.Hall)
for _, o in Config.objects do
	for _, e in Config.eras do
		World.place(plots[1], Rules.key(o.id, e.id), { size = 4, mark = 5, copies = 1 })
	end
end
character.Parent = nil
local PFS = REAL:GetService("PathfindingService")
local home = plots[1].spawn.CFrame
task.wait(2)
local function go(name, a, b)
	local path = PFS:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
	local ok, e = pcall(path.ComputeAsync, path, a, b)
	local jumps, len, last = 0, 0, a
	for _, w in path:GetWaypoints() do
		if w.Action == Enum.PathWaypointAction.Jump then
			jumps += 1
		end
		len += (w.Position - last).Magnitude
		last = w.Position
	end
	print(name, ok and path.Status.Name or e, "lungo", math.round(len), "salti", jumps)
end
for i, plot in plots do
	if i > 1 then
		go("pedana 1 → pedana " .. i, home.Position, plot.spawn.Position)
	end
end
for name, at in { nord = Vector3.new(0, 3, -44), est = Vector3.new(50, 3, 0), ovest = Vector3.new(-50, 3, 0) } do
	go("passeggiata " .. name, home.Position, (plots[1].origin * CFrame.new(at)).Position)
end
for name, spot in { ascensore = Hall.LIFT, officina = Hall.FORGE, capsula = Hall.CAPSULE } do
	go(name, home.Position, (plots[1].origin * spot * CFrame.new(0, 3, 12)).Position)
end
-- lo spazio sopra le pedane è libero?
for i, plot in plots do
	local hits = workspace:GetPartBoundsInBox(plot.spawn.CFrame * CFrame.new(0, 3.5, 0), Vector3.new(4, 5, 4))
	for _, h in hits do
		if h.CanCollide then
			print("pedana", i, "ingombra da", h:GetFullName())
		end
	end
end
