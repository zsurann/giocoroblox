--!strict
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rules = require(ReplicatedStorage.Shared.Rules)

local Tuning = {}

local function apply(snapshot: ConfigSnapshot)
	local input = snapshot:GetValue("tuning")
	if type(input) == "string" then
		local ok, decoded = pcall(HttpService.JSONDecode, HttpService, input)
		input = if ok then decoded else nil
	end
	local values = {}
	if type(input) == "table" then
		for path, value in input do
			if type(path) == "string" and type(value) == "number" and math.abs(value) < math.huge then
				values[path] = value
			end
		end
	end
	-- Anche il server usa i numeri dopo la conversione JSON.
	local json = HttpService:JSONEncode(values)
	local decoded = HttpService:JSONDecode(json)
	ReplicatedStorage:SetAttribute("Tuning", json)
	Rules.tune(decoded)
end

function Tuning.start(service: ConfigService?)
	pcall(function()
		local snapshot = (service or game:GetService("ConfigService")):GetConfigAsync()
		snapshot.UpdateAvailable:Connect(function()
			pcall(function()
				snapshot:Refresh()
				apply(snapshot)
			end)
		end)
		apply(snapshot)
	end)
end

function Tuning.join(player: Player)
	pcall(function()
		local snapshot = game:GetService("ConfigService"):GetConfigForPlayerAsync(player)
		if snapshot:GetValue("all_buttons") == true then
			player:SetAttribute("AllButtons", true)
		end
	end)
end

return Tuning
