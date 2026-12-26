local function dump(who, root)
	local count = headless.client(who, [[
		_G.lines = {}
		local buffer, n = {}, 0
		for _, p in (]] .. root .. [[):GetDescendants() do
			if p:IsA("BasePart") and p.Name ~= "Terrain" and p.Transparency < 0.98 and (_G.near == nil or (p.Position - _G.near).Magnitude < _G.far + p.Size.Magnitude / 2) and p.Size.Magnitude > (_G.least or 0) then
				local c = { p.CFrame:GetComponents() }
				for i, v in c do c[i] = (string.format(if i < 4 then "%.1f" else "%.2f", v):gsub("%.?0+$", "")) if c[i] == "" or c[i] == "-" or c[i] == "-0" then c[i] = "0" end end
				local shape = if p:IsA("WedgePart") then "Wedge" elseif p:IsA("Part") then p.Shape.Name else "Mesh"
				table.insert(buffer, table.concat({ p.Name, table.concat(c, ","), string.format("%.1f,%.1f,%.1f", p.Size.X, p.Size.Y, p.Size.Z), p.Color:ToHex(), string.format("%.1f", p.Transparency), p.Material.Name, shape }, ";"))
				if #buffer == 150 then table.insert(_G.lines, table.concat(buffer, "|")) table.clear(buffer) end
			end
		end
		table.insert(_G.lines, table.concat(buffer, "|"))
		return #_G.lines
	]])
	for i = 1, count do
		print("PARTS" .. headless.client(who, `return _G.lines[{i}]`))
	end
end
