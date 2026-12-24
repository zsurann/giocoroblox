World.setOwner(plots[1], player, 5)
for o in Config.objects do
	for e in Config.eras do
		World.place(plots[1], o, e, { size = 4, mark = 5, copies = 1 })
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
local far = 0
for o = 1, #Config.objects do
	for e = 1, #Config.eras do
		local key = Rules.key(Config.objects[o].id, Config.eras[e].id)
		local m = plots[1].artifacts:FindFirstChild(key)
		if not m then
			print("manca", key)
		elseif (e == 1 or e == 8) and (o == 1 or o == 8) then
			local at = m:GetPivot().Position
			go(
				key,
				home.Position,
				Vector3.new(at.X, home.Position.Y, at.Z) + ((home.Position - at) * Vector3.new(1, 0, 1)).Unit * 7
			)
		end
	end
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
