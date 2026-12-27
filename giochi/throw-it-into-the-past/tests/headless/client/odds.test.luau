--!strict
-- Il numero si legge dai rulli visibili, senza consultare il risultato del lancio.
local player = game:GetService("Players"):GetPlayers()[1]
local values = { 37, 199, 1056, 48600, 333333, 3333333, 12345678, 987654321, 1000000000 }
local function client(source: string, ...: any)
	return headless.client(player, [[
		local client = game.Players.LocalPlayer.PlayerScripts.Client
		local Ui = require(client.Ui)
		local stage = Ui.gui.Stage
	]] .. source, ...)
end
headless.viewport = Vector2.new(844, 390)
require("./ready")
task.wait(3)
client([[
	require(client.Hud).setMode("show")
	_G.instances = function()
		return #stage:GetDescendants() + #workspace.Cinematic:GetDescendants()
	end
	_G.before = _G.instances()
	_G.check = function(n, phase, grade, mode)
		local camera = workspace.CurrentCamera
		assert(camera.CFrame.Y > 3500 and not stage.Veil.Visible, "schiusa fuori campo")
		local screen = camera.ViewportSize
		local boxes = {}
		local odds = assert(stage:FindFirstChild("Odds"))
		assert(Ui.seen(odds))
		local dial, title = odds.Dial, odds.Milestone
		local world = grade >= 6 and phase == "afterglow" and not mode
		local born = phase ~= "anticipation"
		assert(Ui.seen(dial) ~= world)
		assert(Ui.seen(stage.Creature) == born)
		assert(Ui.seen(title) == (born and (grade == 6 or grade == 9)))
		local inset = screen.Y - Ui.gui.AbsoluteSize.Y
		local titleBottom, bottom = 0, 0
		if Ui.seen(title) then
			assert(title.AbsoluteSize.Y > stage.Creature.AbsoluteSize.Y)
			assert(title.AbsolutePosition.Y >= stage.AbsolutePosition.Y)
			titleBottom = title.AbsolutePosition.Y + title.AbsoluteSize.Y + inset
			bottom = titleBottom
		end
		if not world then
			assert(dial.AbsoluteSize.X <= stage.AbsoluteSize.X * 0.8 + 1)
			assert(dial.AbsolutePosition.Y >= stage.AbsolutePosition.Y and dial.AbsolutePosition.Y + inset >= titleBottom)
			assert(dial.AbsolutePosition.X >= stage.AbsolutePosition.X)
			assert(dial.AbsolutePosition.X + dial.AbsoluteSize.X <= stage.AbsolutePosition.X + stage.AbsoluteSize.X + 1)
			if grade >= 4 then assert(dial.BackgroundTransparency == 1) end
			if born then
				local small = grade >= 6 and phase == "return" and not mode
				local target = if small then 0.078 else 0.07 + (grade - 1) * 0.01125
				assert(math.abs(dial.AbsoluteSize.Y / stage.AbsoluteSize.Y - target) < 0.008)
			end
			bottom = dial.AbsolutePosition.Y + dial.AbsoluteSize.Y + inset
			local digits = ""
			for i = 1, 20 do
				local reel = odds.Dial:FindFirstChild("Reel" .. i)
				if not reel or not Ui.seen(reel) then break end
				local front = reel.Front
				if grade >= 4 then
					assert(reel.BackgroundTransparency == 1 and front:FindFirstChildOfClass("UIStroke").Thickness > 0)
				end
				assert(Ui.seen(front) and front.TextTransparency < 1)
				digits = front.Text .. digits
				if phase ~= "anticipation" then
					assert(front.Position.Y.Scale == 0 and not reel.Back.Visible)
				end
			end
			local shown = assert(tonumber(digits))
			local separators = 0
			for _, item in odds.Dial:GetChildren() do
				if item.Name == "Separator" and Ui.seen(item) then
					assert(item.Text ~= "")
					separators += 1
				end
			end
			assert(separators == (#digits - 1) // 3)
			if born then
				assert(shown == n, `{shown} invece di {n}`)
			else
				assert(shown >= 1 and shown < n)
			end
		end
		-- Proietto gli otto vertici di ogni pezzo, compresa la corona indossata.
		local focal = screen.Y / (2 * math.tan(math.rad(camera.FieldOfView) / 2))
		local function project(box, part)
			local pose = camera.CFrame:ToObjectSpace(part.CFrame)
			for i = 0, 7 do
				local corner = Vector3.new(i%2, i//2%2, i//4) - Vector3.one * 0.5
				local p = pose * (corner * part.Size)
				assert(p.Z < 0)
				local x, y = screen.X/2 - focal*p.X/p.Z, screen.Y/2 + focal*p.Y/p.Z
				box.left, box.right = math.min(box.left,x), math.max(box.right,x)
				box.top, box.bottom = math.min(box.top,y), math.max(box.bottom,y)
				box.near, box.far = math.min(box.near,-p.Z), math.max(box.far,-p.Z)
			end
		end
		local body = { left = math.huge, right = 0, top = math.huge, bottom = 0, near = math.huge, far = 0 }
		local number = table.clone(body)
		local segments = {}
		for _, item in workspace.Cinematic.Reveal:GetChildren() do
			local index, id = item.Name:match("^Digit(%d+)(%a)$")
			if index and item.Transparency < 1 then
				assert(world, "cifre doppie")
				project(number, item)
				segments[index .. id] = true
			elseif born and item:IsA("Model") and item:GetAttribute("Held") then
				-- I gemelli senza reperto sono già dietro le quinte.
				if not item:FindFirstChild(item:GetAttribute("Held") .. "_1") then continue end
				for _, part in item:GetChildren() do
					if part:IsA("BasePart") and part.Transparency < 1 then project(body, part) end
				end
			end
		end
		if world then
			local expected = {"abcdef","bc","abdeg","abcdg","bcfg","acdfg","acdefg","abc","abcdefg","abcdfg"}
			local text = string.format("%.0f", n)
			for i = 1, #text do
				for id in expected[tonumber(text:sub(i,i))+1]:gmatch(".") do
					assert(segments[i .. id], "segmento mancante")
					segments[i .. id] = nil
				end
			end
			assert(not next(segments), "segmento di troppo")
			local width = number.right - number.left
			assert(width > (body.right - body.left) * 1.5 and width <= screen.X * 0.8)
			assert(number.left >= 0 and number.right <= screen.X and number.top >= inset)
			assert(number.bottom - number.top > screen.Y * 0.1)
			assert(titleBottom < number.top and number.near > body.far)
			bottom = number.bottom
		end
		if born then
			assert(body.top < math.huge and bottom < body.top, `{phase}: numero fino a {bottom}, creatura da {body.top}`)
			assert(bottom < stage.Creature.AbsolutePosition.Y + inset)
			local discovery = false
			for _, item in stage:GetDescendants() do
				if item:IsA("TextLabel") and item.Text == "NEW DISCOVERY!" and Ui.seen(item) then
					assert(bottom < item.Parent.AbsolutePosition.Y + inset)
					discovery = true
				end
			end
			assert(discovery)
		end
		for _, item in stage:GetDescendants() do
			if not item:IsA("TextLabel") or not Ui.seen(item) or item.Text == "" or item.MaxVisibleGraphemes == 0 then continue end
			local low, high = item.AbsolutePosition, item.AbsolutePosition + item.AbsoluteSize
			local parent = item.Parent
			while parent ~= stage do
				if parent.ClipsDescendants then
					local a, b = parent.AbsolutePosition, parent.AbsolutePosition + parent.AbsoluteSize
					low = Vector2.new(math.max(low.X,a.X), math.max(low.Y,a.Y))
					high = Vector2.new(math.min(high.X,b.X), math.min(high.Y,b.Y))
				end
				parent = parent.Parent
			end
			if low.X >= high.X or low.Y >= high.Y then continue end
			assert(low.X >= -1 and low.Y >= -1 and high.X <= screen.X + 1 and high.Y <= screen.Y + 1, item:GetFullName())
			for _, box in boxes do
				assert(math.min(box.high.X,high.X) - math.max(box.low.X,low.X) <= 1
					or math.min(box.high.Y,high.Y) - math.max(box.low.Y,low.Y) <= 1,
					`{phase}: {box.name} copre {item:GetFullName()}`)
			end
			table.insert(boxes, { low = low, high = high, name = item:GetFullName() })
		end
		assert(#boxes >= 2)
	end
]])
for _, size in { Vector2.new(844, 390), Vector2.new(1024, 768), Vector2.new(1280, 720), Vector2.new(1920, 1080) } do
	headless.viewport = size
	task.wait(0.1)
	for _, case in if size.X == 844 then { 1, 2, 3, 4, 5, 6, 7, 8, 9, "light", "calm" } else { 1, 5, 6, 9 } do
		local grade = if type(case) == "number" then case else 9
		local mode = if type(case) == "string" then case else false
		client(
			[[
			local n, mode = ...
			local Alive = require(client.Alive)
			local light, calm = Alive.light, Ui.calm
			Alive.light = mode == "light"
			Ui.calm = function() return mode == "calm" end
			_G.phase, _G.done, _G.problem = nil, false, nil
			task.spawn(function()
				local ok, problem = pcall(require(client.Cinematic).preview, n, function(phase)
					_G.phase = phase
					repeat task.wait() until not _G.phase
				end)
				if not ok then _G.problem = tostring(problem) end
				Alive.light, Ui.calm = light, calm
				_G.done = true
			end)
		]],
			values[grade],
			mode
		)
		for _, phase in { "anticipation", "strike", "afterglow", "return" } do
			local deadline = os.clock() + 35
			repeat
				task.wait()
				assert(os.clock() < deadline, `attesa di {phase}`)
			until client("assert(not _G.problem, _G.problem) return _G.phase == ...", phase)
			task.wait(0.15)
			headless.screenshot(player, { Path = `odds-{size.X}-{case}-{phase}` })
			client("_G.check(...) _G.phase = nil", values[grade], phase, grade, mode)
		end
		repeat
			task.wait()
		until client("assert(not _G.problem, _G.problem) return _G.done")
		client([[
			assert(not stage.Visible and not stage:FindFirstChild("Odds"))
			assert(not workspace.Cinematic:FindFirstChild("Reveal"))
			assert(_G.instances() == _G.before, `rimasti {_G.instances() - _G.before} pezzi`)
		]])
	end
end
print("nove gradi ok")
