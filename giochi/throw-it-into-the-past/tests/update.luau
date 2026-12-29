local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
assert(serde.decode("json", fs.readFile("default.project.json")).tree.HttpService["$properties"].HttpEnabled == true)
local now, studio, missing, requests, guid = 100, true, false, 0, 0
local signal, attr
local http = {
	GetSecret = function(_, key)
		assert(key == "ROBLOX_RESTART_KEY" and not missing)
		return "mock"
	end,
	JSONEncode = function(_, data)
		return serde.encode("json", data)
	end,
	JSONDecode = function(_, data)
		return serde.decode("json", data)
	end,
	RequestAsync = function(_, req)
		requests += 1
		assert(req.Url == "https://apis.roblox.com/server-management/v1/universes/123/restarts")
		assert(req.Method == "POST" and req.Headers["x-api-key"] == "mock")
		local data = serde.decode("json", req.Body)
		assert(data.bleedOffDurationMinutes == 1 and data.places["456"].excludeCurrentVersion)
		return { Success = true, Body = '{"instancesImpacted":3}' }
	end,
	GenerateGUID = function()
		guid += 1
		return tostring(guid)
	end,
}
local game = {
	GameId = 123,
	PlaceId = 456,
	GetService = function(_, name)
		return if name == "HttpService"
			then http
			else {
				IsStudio = function()
					return studio
				end,
			}
	end,
	ServerRestartScheduled = {
		Connect = function(_, cb)
			signal = cb
		end,
	},
}
local workspace = {
	GetServerTimeNow = function()
		return now
	end,
	SetAttribute = function(_, key, value)
		assert(key == "UpdateAt")
		attr = value
	end,
}
local Update = luau.load(fs.readFile("src/server/Update.luau"), {
	environment = {
		game = game,
		workspace = workspace,
		Enum = { CloseReason = { DeveloperUpdate = 1 } },
		warn = function() end,
	},
})()
Update.listen()
assert(not Update.request() and requests == 0)
studio = false
missing = true
assert(select(2, Update.request()) == "MISSING RESTART KEY" and requests == 0 and not attr)
missing = false
now = 200
local ok, status = Update.request()
assert(ok and status == "3 SERVERS" and not attr)
assert(not Update.request() and requests == 1)
signal({ UnixTimestampMillis = 260000 }, 0)
assert(not attr)
signal({ UnixTimestampMillis = 260000 }, 1)
signal({ UnixTimestampMillis = 270000 }, 1)
assert(attr == 260)
local writes, finals = 0, 0
local profile = {
	Data = { cash = 10 },
	LastSavedData = {},
	IsActive = function()
		return true
	end,
	Save = function()
		writes += 1
	end,
}
local function step(t)
	now = t
	Update.checkpoint(profile, t, function(final)
		if final then
			finals += 1
		end
	end)
end
step(200)
step(203)
assert(writes == 1)
step(204)
step(205)
assert(writes == 2)
profile.LastSavedData = table.clone(profile.Data)
step(209)
assert(writes == 3)
profile.LastSavedData = table.clone(profile.Data)
step(214)
assert(writes == 3)
profile.Data.cash = 99
step(254)
assert(Update.closing(6) and writes == 4 and finals == 1)
profile.LastSavedData = table.clone(profile.Data)
step(259)
assert(writes == 4 and finals == 1 and profile.LastSavedData.cash == 99)
step(276)
assert(not Update.closing(20))
print("Update: owner request, schedule, checkpoints and retry OK")
