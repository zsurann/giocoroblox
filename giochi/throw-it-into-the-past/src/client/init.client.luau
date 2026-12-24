--!strict
-- Collega i tasti, i remote, l'interfaccia e gli effetti.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Aim = require(script.Aim)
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
local SETTLE = 0.35 -- la camera sta ancora arrivando: un doppio tocco non deve lanciare

local player = Players.LocalPlayer
local waiting: number? -- quando è partito il lancio che aspetta risposta
local revealing = false
local leaving = false
local aimedAt = 0
local pending: { any }? -- stato arrivato durante la rivelazione: mostrarlo subito rovinerebbe la sorpresa

-- Si torna alla schermata normale, con lo stato arrivato nel frattempo.
local function goHome()
	if pending then
		Hud.setState(pending[1], pending[2])
		pending = nil
	end
	Hud.setMode("home")
end

local function giveUp()
	leaving = true
	Hud.setMode("show")
	Aim.leave(true)
	leaving = false
	goHome()
end

-- Primo tocco: si mira. Secondo tocco: si lancia.
local function throw()
	if Ui.isPanelOpen() or waiting or revealing or leaving then
		return
	end
	if not Hud.aiming then
		aimedAt = os.clock()
		Hud.setMode("aim")
		Aim.enter(Hud.selected())
		return
	end
	if os.clock() - aimedAt < SETTLE then
		return
	end
	local pressedAt = workspace:GetServerTimeNow()
	Net.Throw:FireServer(Hud.selected(), pressedAt, Hud.golden)
	Aim.charge(Hud.strike(pressedAt))
	local sentAt = os.clock()
	waiting = sentAt
	task.delay(NO_ANSWER, function()
		if waiting == sentAt then -- il server non ha accettato: si riprova
			waiting = nil
			giveUp()
		end
	end)
end
Hud.onThrow = throw

local function back()
	if Hud.aiming and not Ui.isPanelOpen() then
		giveUp()
	end
end
Hud.onBack = back

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	elseif input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonR2 then
		throw()
	elseif input.KeyCode == Enum.KeyCode.G or input.KeyCode == Enum.KeyCode.ButtonY then
		Hud.toggleGolden()
	elseif input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonB then
		back()
	end
end)

local function reveal(result: Net.Throw)
	revealing = true
	if result.golden then
		Hud.golden = false -- uno alla volta: si sceglie ogni volta
	end
	Aim.charged()
	Hud.setMode("show")
	Cinematic.play(result, Aim.release(true), {
		onTravel = Hud.travel,
		onReveal = function()
			Hud.showCard(result)
		end,
		onStage = Hud.hideTravel,
		onLand = function()
			Hud.setMode("show")
		end,
	})
	Aim.leave(false)
	revealing = false
	goHome()
end

Net.Threw.OnClientEvent:Connect(function(result: Net.Throw)
	if result.userId == player.UserId then
		waiting = nil
		reveal(result)
		return
	end
	Effects.fly(result)
	if result.rarity >= Config.newsRarity then
		local other = Players:GetPlayerByUserId(result.userId)
		local artifact = Artifacts.finds[Rules.key(result.object, Config.eras[result.era].id)]
		if other then
			local rare = Rules.title(result.size, result.mark)
			Hud.toast(
				`{other.DisplayName} found {rare} {artifact.name}! 1 in {EconomyMath.formatNumber(
					math.round(result.rarity)
				)}`
			)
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
