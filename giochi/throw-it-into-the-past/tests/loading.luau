-- Esegue il vero LocalScript con orologio virtuale e replica controllata.
local roblox = require("@lune/roblox")
local source = require("@lune/fs").readFile("src/first/Loading.client.luau")
local load = require("@lune/luau").load

local function join(profile, avatar, deck, visuals)
	local now, draw, closed = 0, nil, false
	local made, seen = {}, {} -- `seen`: la percentuale mostrata, secondo per secondo
	local function tick()
		now += 0.05
		assert(now < 15, "ingresso bloccato")
		draw(0.05)
		for _, item in made do
			local percent = item.Text and string.match(item.Text, "^(%d+)%%$")
			if percent then
				seen[math.floor(now)] = tonumber(percent)
			end
		end
	end
	local player = {
		UserId = 7,
		Character = {
			FindFirstChild = function()
				return now >= avatar
			end,
			FindFirstChildOfClass = function()
				return true
			end,
		},
		WaitForChild = function()
			return {}
		end,
		GetAttributeChangedSignal = function()
			return { Wait = tick }
		end,
		GetAttribute = function(_, name)
			return if name == "Ready" then now >= profile else name == "LaunchVisuals" and now >= visuals
		end,
		SetAttribute = function(self, name, value)
			if name == "Loaded" then
				assert(closed and now >= math.max(profile, avatar, deck))
			end
			self[name] = value
		end,
	}
	local plot = {
		GetAttribute = function()
			return 7
		end,
		FindFirstChild = function(_, name)
			return name == "Deck" or now >= deck
		end,
	}
	local services = {
		Players = { LocalPlayer = player },
		GuiService = { ReducedMotionEnabled = false },
		ReplicatedFirst = { RemoveDefaultLoadingScreen = function() end },
		RunService = {
			RenderStepped = {
				Connect = function(_, f)
					draw = f
					return { Disconnect = function() end }
				end,
			},
		},
		TweenService = {
			Create = function(_, _, duration)
				return {
					Play = function() end,
					Completed = {
						Wait = function()
							draw(duration)
							now += duration
						end,
					},
				}
			end,
		},
	}
	local env = table.clone(roblox)
	env.game = {
		GetService = function(_, name)
			return assert(services[name], name)
		end,
		IsLoaded = function()
			return true
		end,
	}
	env.workspace = {
		WaitForChild = function()
			return {
				GetChildren = function()
					return { plot }
				end,
			}
		end,
	}
	env.os = {
		clock = function()
			return now
		end,
	}
	env.task = { wait = tick }
	env.Instance = {
		new = function()
			local item = {
				AbsoluteSize = { X = 844, Y = 390 },
				Destroy = function()
					closed = true
				end,
			}
			table.insert(made, item)
			return item
		end,
	}
	env.TweenInfo = {
		new = function(t)
			return t
		end,
	}
	load(source, { environment = env })()
	assert(player.Loaded)
	return player.JoinSeconds, seen
end

assert(join(0, 0, 0, 0) < 0.2)
assert(join(0, 0, 0, math.huge) < 1.05)
assert(join(0, 0, 0, 0.4) >= 0.4)
assert(join(3, 0, 0, 0) >= 3)
assert(join(0, 4, 0, 0) >= 4)
assert(join(0, 0, 5, math.huge) >= 5)
local _, bar = join(12, 0, 0, 0) -- profilo lento: la barra avanza sempre, senza fingere di avere la tappa dopo
assert(
	bar[2] < bar[6] and bar[6] < bar[11] and bar[11] < 80,
	`barra ferma o troppo avanti: {bar[2]} {bar[6]} {bar[11]}`
)
print("Ingresso: 7 scenari ok")
