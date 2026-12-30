--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Net = require(ReplicatedStorage.Shared.Net)
local Odds = require(script.Parent.Odds)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Ui = require(script.Parent.Ui)
local glow = require(ReplicatedStorage.Shared.Glow)

-- La schiusa è privata. In piazza arriva solo il rintocco del reperto più raro.
local function announce(plot: Instance, stand: Instance, home: CFrame, news: Net.News)
	local grade = Rules.grade(math.round(news.rarity))
	if grade < 6 or stand:FindFirstChild("Beacon") or plot:GetAttribute("Owner") ~= news.userId then
		return
	end
	local color = Color3.fromHex(Config.odds[grade].color)
	local column = Hall.decorative(Hall.disc(stand, "Beacon", 4, 30, home * CFrame.new(0, 15, 0), color))
	column.Material, column.Color = Enum.Material.Neon, glow(color)
	local sign: BillboardGui = Ui.make("BillboardGui", {
		Size = UDim2.fromScale(30, 4),
		StudsOffsetWorldSpace = Vector3.new(0, 15, 0),
		LightInfluence = 0,
	}, column)
	local host: Frame = Ui.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, sign)
	local counter = Odds.new(host, news.rarity, color, true)
	local start, duration = os.clock(), Config.odds[grade].glow
	while plot:GetAttribute("Owner") == news.userId and os.clock() - start < duration do
		local time = os.clock() - start
		local light = math.min(time * 4, 1, (duration - time) * 2)
		column.Transparency = 1 - light * 0.24
		sign.Size = UDim2.fromScale(30 * light, 4 * light)
		counter.step(time - Config.odds[1].roll, duration - time)
		RunService.RenderStepped:Wait()
	end
	column:Destroy()
end

local function watch(index: number)
	local plot = workspace:WaitForChild("Map"):WaitForChild(`Plot{index}`)
	local finds = plot:WaitForChild("Finds")
	-- Sul lato della piazza, oltre il cartello e fuori dalla mira.
	local at = Hall.origin(index) * CFrame.new(41, 1.05, -48) * CFrame.Angles(0, math.pi, 0)
	local stand = Instance.new("Folder")
	stand.Name = "Pedestal"
	stand.Parent = plot
	local function ring(y: number, radius: number, height: number, color: string, material: Enum.Material)
		local part = Hall.decorative(Hall.disc(stand, "Ring", radius, height, at * CFrame.new(0, y, 0), color))
		part.Material = material
		return part
	end
	ring(0.35, 6.5, 0.7, "676088", Enum.Material.Slate)
	ring(0.85, 6, 0.3, Hall.GOLD, Enum.Material.Metal)
	ring(1.9, 5.3, 1.8, "CFC6E3", Enum.Material.Marble)
	ring(3, 6, 0.4, Hall.GOLD, Enum.Material.Metal)
	local top = ring(3.35, 5.6, 0.3, "443578", Enum.Material.Slate)
	local home = at * CFrame.new(0, 3.5, 0)
	Net.News.OnClientEvent:Connect(function(news: Net.News)
		announce(plot, stand, home, news)
	end)
	local sign = Instance.new("BillboardGui")
	sign.Name = "StarLabel"
	sign.Enabled = false
	sign.Size = UDim2.fromScale(17, 5)
	sign.LightInfluence = 0
	sign.MaxDistance = 115
	sign.Parent = top
	local name = Hall.label(sign, "", 0, 0.4)
	local title = Hall.label(sign, "", 0.4, 0.3)
	local rarity = Hall.label(sign, "", 0.7, 0.3)
	local model: Model?
	local shown = ""
	local started = 0
	local function refresh()
		local key = plot:GetAttribute("Star")
		local find = if type(key) == "string" then Hall.read(finds:GetAttribute(key)) else nil
		local id = if find then `{key}:{find.size}:{find.mark}` else ""
		if id == shown then
			return
		end
		shown = id
		if model then
			model:Destroy()
			model = nil
		end
		sign.Enabled = find ~= nil
		if not find or type(key) ~= "string" then
			return
		end
		-- da 2.4 a 4.2: oltre sporgerebbe troppo dal suo palco
		local beast = Builder.creature(key, home, 2.4 * Rules.grandeur(find.size, find.mark, 1.75), find.mark)
		beast.Parent = stand
		if beast:GetAttribute("Pet") then
			Alive.add(beast) -- respira sul palco
		end
		model = beast
		started = os.clock()
		sign.StudsOffsetWorldSpace = Vector3.new(0, beast:GetExtentsSize().Y + 3.5, 0)
		name.Text = Rules.creatureName(key)
		title.Text = Rules.title(find.size, find.mark)
		rarity.Text = `1 in {EconomyMath.formatNumber(math.round(Rules.rarity(find.size, find.mark, key)))}`
		rarity.TextColor3 = Color3.fromHex(Rules.color(find.size, find.mark))
		title.TextColor3 = rarity.TextColor3
	end
	plot:GetAttributeChangedSignal("Star"):Connect(refresh)
	finds.AttributeChanged:Connect(function(key)
		if key == plot:GetAttribute("Star") then
			refresh()
		end
	end)
	refresh()
	local last, moving = 0, false
	RunService.RenderStepped:Connect(function()
		local beast, camera, now = model, workspace.CurrentCamera, os.clock()
		if not beast or not camera or now - last < 1 / 30 then
			return
		end
		last = now
		if Alive.light or Ui.calm() or (home.Position - camera.CFrame.Position).Magnitude > 180 then
			if moving then
				moving = false
				beast:PivotTo(home)
			end
			return
		end
		moving = true
		local time = now - started
		local pop = math.sin(math.min(1, time / 0.38) * math.pi) * 1.4
		beast:PivotTo(home * CFrame.new(0, pop, 0) * CFrame.Angles(0, time * 0.4, 0))
	end)
end

for index = 1, Config.maxPlayers do
	task.spawn(watch, index)
end

return {}
