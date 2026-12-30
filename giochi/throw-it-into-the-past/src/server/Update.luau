--!strict
local http = game:GetService("HttpService")
local Update = {}
local deadline: number? = nil
local nextRequest = 0

function Update.listen()
	-- Anche i riavvii programmati dal Creator Hub usano lo stesso percorso.
	game.ServerRestartScheduled:Connect(function(at, reason)
		if reason ~= Enum.CloseReason.DeveloperUpdate then
			return
		end
		local now = workspace:GetServerTimeNow()
		local timeAt = at.UnixTimestampMillis / 1000
		if deadline and deadline > now and deadline <= timeAt then
			return
		end
		deadline = timeAt
		workspace:SetAttribute("UpdateAt", timeAt)
	end)
end

function Update.closing(seconds: number): boolean
	if not deadline then
		return false
	end
	local left = deadline - workspace:GetServerTimeNow()
	return left <= seconds and left > -15
end

-- Chiamare solo dopo l'autorizzazione Owner. `everyone`: anche i server già aggiornati, non solo quelli vecchi.
function Update.request(everyone: boolean?): (boolean, string)
	local now = workspace:GetServerTimeNow()
	if game:GetService("RunService"):IsStudio() or game.GameId <= 0 or game.PlaceId <= 0 then
		return false, "LIVE ONLY"
	end
	if now < nextRequest or (deadline and deadline > now) then
		return false, "WAIT"
	end
	local found, key = pcall(function()
		return http:GetSecret("ROBLOX_RESTART_KEY")
	end)
	if not found or not key then
		return false, "MISSING RESTART KEY"
	end
	nextRequest = now + 65
	local ok, response = pcall(function()
		return http:RequestAsync({
			Url = "https://apis.roblox.com/server-management/v1/universes/" .. tostring(game.GameId) .. "/restarts",
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json", ["x-api-key"] = key },
			Body = http:JSONEncode({
				bleedOffDurationMinutes = 1,
				places = { [tostring(game.PlaceId)] = { excludeCurrentVersion = not everyone } },
			}),
		})
	end)
	if not ok then
		return false, "HTTP FAILED"
	end
	if not response.Success then
		return false, "HTTP " .. tostring(response.StatusCode)
	end
	local decoded, body = pcall(function()
		return http:JSONDecode(response.Body or "")
	end)
	if not decoded or type(body) ~= "table" or type(body.instancesImpacted) ~= "number" then
		return false, "CHECK HUB"
	end
	return true, if body.instancesImpacted == 0 then "UP TO DATE" else tostring(body.instancesImpacted) .. " SERVERS"
end

type Check = { at: number, sent: number, token: string, final: boolean, retried: boolean }
local checks: { [any]: Check } = setmetatable({}, { __mode = "k" }) :: any

-- Save è asincrono. Solo il token riletto dal DataStore conferma quella scrittura.
function Update.checkpoint(profile: any, now: number, prepare: (boolean) -> ())
	if not deadline then
		return
	end
	local left = deadline - now
	if left < -15 or not profile or not profile:IsActive() then
		return
	end
	local check = checks[profile]
	local final = left <= 6
	if check and check.at == deadline then
		local age = now - check.sent
		local confirmed = profile.LastSavedData and profile.LastSavedData.updateCheckpoint == check.token
		if not confirmed and age >= 4 and not check.retried and (not final or check.final) then
			check.retried = true
			warn("Update checkpoint pending, retrying")
			profile:Save()
			return
		end
		if check.final or (not final and (age < 9 or left < 12)) then
			return
		end
	end
	prepare(final)
	local token = http:GenerateGUID(false)
	profile.Data.updateCheckpoint = token
	checks[profile] = { at = deadline, sent = now, token = token, final = final, retried = false }
	profile:Save()
end
return Update
