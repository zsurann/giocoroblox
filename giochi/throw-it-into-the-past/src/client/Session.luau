--!strict
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)

local function tune()
	local json = ReplicatedStorage:GetAttribute("Tuning")
	Rules.tune(if type(json) == "string" then HttpService:JSONDecode(json) else {})
end
ReplicatedStorage:GetAttributeChangedSignal("Tuning"):Connect(tune)
tune()

local function updateEvent()
	local id, at = string.match(tostring(workspace:GetAttribute("OwnerEvent")), "^(%a+),([%d.]+)$")
	if id == "stop" and tonumber(at) then
		Rules.stopEvent(tonumber(at) :: number)
	elseif id and tonumber(at) then
		Rules.startEvent(id, tonumber(at) :: number)
	end
end
workspace:GetAttributeChangedSignal("OwnerEvent"):Connect(updateEvent)
updateEvent()

local player = Players.LocalPlayer
task.spawn(function()
	while not player:GetAttribute("Loaded") do
		player:GetAttributeChangedSignal("Loaded"):Wait()
	end
	local seconds = math.clamp(time(), 0, 600)
	while not player:GetAttribute("Ready") do
		player:GetAttributeChangedSignal("Ready"):Wait()
	end
	Net.Loaded:FireServer(seconds)
end)

return {}
