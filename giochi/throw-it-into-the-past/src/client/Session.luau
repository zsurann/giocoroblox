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
