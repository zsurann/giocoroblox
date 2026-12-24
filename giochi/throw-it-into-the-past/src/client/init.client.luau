--!strict
-- Collega i tasti, i remote, l'interfaccia e gli effetti.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Cinematic = require(script.Cinematic)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Effects)
local Hud = require(script.Hud)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Ui = require(script.Ui)
require(script.TradeUi)

local NO_ANSWER = 2.5 -- secondi: oltre, il lancio si considera rifiutato

local player = Players.LocalPlayer
local waiting: number? -- quando è partito il lancio che aspetta risposta
local revealing = false
local pending: { any }? -- stato arrivato durante la rivelazione: mostrarlo subito rovinerebbe la sorpresa

local function throw()
	if not Hud.aiming or Ui.isPanelOpen() then
		return
	end
	local pressedAt = workspace:GetServerTimeNow()
	Hud.setAiming(false)
	local sentAt = os.clock()
	waiting = sentAt
	Net.Throw:FireServer(Hud.selected(), pressedAt)
	Effects.swing()
	task.delay(NO_ANSWER, function()
		if waiting == sentAt then -- il server non ha accettato: si riprova
			waiting = nil
			Hud.setAiming(true)
		end
	end)
end
Hud.onThrow = throw

UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and (input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonR2) then
		throw()
	end
end)

local function reveal(result: Net.Throw)
	revealing = true
	Hud.setCinema(true, result.perfect)
	Cinematic.play(result, {
		onTravel = Hud.travel,
		onReveal = function()
			Hud.showCard(result)
		end,
		onStage = Hud.hideTravel,
		onLand = function()
			Hud.setCinema(true)
		end,
	})
	revealing = false
	if pending then
		Hud.setState(pending[1], pending[2])
		pending = nil
	end
	Hud.setAiming(true)
end

Net.Threw.OnClientEvent:Connect(function(result: Net.Throw)
	if result.userId == player.UserId then
		waiting = nil
		Hud.setAiming(false)
		reveal(result)
		return
	end
	Effects.fly(result)
	if result.size == #Config.sizes then
		local other = Players:GetPlayerByUserId(result.userId)
		local artifact = Artifacts.finds[Rules.key(result.object, Config.eras[result.era].id)]
		if other then
			Hud.toast(`{other.DisplayName} found a COLOSSAL {artifact.name}!`)
		end
	end
end)

Net.State.OnClientEvent:Connect(function(save: Rules.Save, friends: number, offline: number?)
	if revealing or waiting then
		pending = { save, friends }
	else
		Hud.setState(save, friends)
	end
	if offline and offline > 0 then
		Hud.toast(`Your museum earned ${EconomyMath.formatNumber(offline)} while you were away!`)
	end
end)

Net.Notice.OnClientEvent:Connect(Hud.toast)

-- Gli eventi seguono l'orologio del server: qui si accorge che uno comincia o finisce.
local lastEvent: Config.Event?
while true do
	local event, active = Rules.eventAt(workspace:GetServerTimeNow())
	local current = if active then event else nil
	if current ~= lastEvent then
		lastEvent = current
		Effects.setEvent(current)
		if current then
			Hud.toast(`{current.name}! {current.text}`)
		end
	end
	task.wait(0.5)
end
