--!strict
-- Collega i tasti, i remote, l'interfaccia e gli effetti.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

require(script.UpdateBanner)
require(script.Session)
local Aim = require(script.Aim)
local Alive = require(script.Alive)
local Cinematic = require(script.Cinematic)
require(script.Crack)
require(script.Chaos)
require(script.Guardian)
require(script.Thirteen)
require(script.Facade)
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyMath = require(ReplicatedStorage.Shared.EconomyMath)
local Effects = require(script.Effects)
local Flair = require(script.Flair)
local Hud = require(script.Hud)
local Lift = require(script.Lift)
local Moments = require(script.Moments)
local Net = require(ReplicatedStorage.Shared.Net)
local Pad = require(script.Pad)
local Present = require(script.Present)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Sound)
local Train = require(script.Train)
local Stalls = require(script.Stalls)
local Training = require(script.Training)
local TradeUi = require(script.TradeUi)
local TripHud = require(script.TripHud)
local Tutorial = require(script.Tutorial)
local Ui = require(script.Ui)
local Visit = require(script.Visit)
local Workshop = require(script.Workshop)
require(script.Star)
require(script.Ambient)
require(script.Giants)

local NO_ANSWER = 2.5 -- secondi: oltre, il lancio si considera rifiutato
local AUTO_REST = 1.3
local AUTO_AIM = NumberRange.new(0.9, 2.2)

local player = Players.LocalPlayer
local waiting: number? -- quando è partito il lancio che aspetta risposta
local revealing = false
local flying: Net.Throw? -- il proprio lancio, finché è in viaggio
local leaving = false
local aimedAt = 0
local netLevel = 1 -- l'aspetto della propria rete: cresce con l'epoca più lontana
local pending: { any }? -- stato arrivato durante la rivelazione: mostrarlo subito rovinerebbe la sorpresa

-- Si torna alla schermata normale, con lo stato arrivato nel frattempo.
local function goHome()
	if pending then
		Effects.wake(Rules.crossed(pending[1])) -- in viaggio il futuro lo scopre Present, al momento giusto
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
	if Ui.window or Ui.isPanelOpen() or waiting or revealing or leaving then
		return
	end
	if not Hud.aiming then
		aimedAt = os.clock()
		Hud.setMode("aim")
		Aim.enter(netLevel)
		return
	end
	if os.clock() - aimedAt < Aim.PULL then -- la rete si sta aprendo: un doppio tocco non deve lanciare
		return
	end
	local pressedAt = workspace:GetServerTimeNow()
	Net.Throw:FireServer(pressedAt, Hud.golden, Hud.brake)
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
		Hud.setAuto(false)
		giveUp()
	end
end
Hud.onBack = back

local function press()
	if Training.on then
		Training.grab()
	elseif revealing then
		Cinematic.skip()
		TripHud.grab()
	else
		throw()
	end
end
Pad.press = press
function Pad.cancel()
	if Visit.at then
		Visit.leave()
		return
	elseif Train.riding then
		Train.leave()
		return
	elseif Training.on then
		Training.stop()
		return
	end
	Hud.setAuto(false) -- anche durante il viaggio: è il tasto STOP
	back()
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or Visit.at or Train.riding then
		return
	elseif
		input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
	then
		Cinematic.skip()
	elseif input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonR2 then
		press()
	elseif input.KeyCode == Enum.KeyCode.G or input.KeyCode == Enum.KeyCode.ButtonY then
		Hud.toggleGolden()
	elseif input.KeyCode == Enum.KeyCode.R then
		if Training.on then
			Training.stop()
		else
			Hud.train()
		end
	elseif input.KeyCode == Enum.KeyCode.Q then
		if Training.on then
			Training.stop()
		else
			back()
		end
	end
end)

local function reveal(result: Net.Throw)
	revealing = true
	if result.golden then
		Hud.golden = false -- uno alla volta: si sceglie ogni volta
	end
	Aim.charged()
	Hud.setMode("show")
	flying = result
	TripHud.start(result)
	local home, net = Aim.release(true)
	Cinematic.play(result, home, {
		onOmen = TripHud.omen,
		onTravel = TripHud.travel,
		onRewind = TripHud.rewind,
		onStage = function(seconds, twist)
			flying = nil -- il reperto è deciso
			TripHud.arrive(result, seconds, twist)
		end,
		onTwist = function(phase)
			TripHud.twist(result, phase)
		end,
		onReveal = function()
			TripHud.reveal(result)
		end,
		onLand = TripHud.hide,
	}, net)
	TripHud.hide() -- anche se lo spettacolo si è interrotto
	flying = nil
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
	Present.guest(result)
end)

-- Una sfera presa in viaggio può aver migliorato il reperto: lo si scopre solo sul palco.
Net.Orb.OnClientEvent:Connect(function(better: { size: number, mark: number, rarity: number, featured: number? })
	if flying then
		flying.size, flying.mark, flying.rarity = better.size, better.mark, better.rarity
		flying.featured = better.featured
	end
end)

-- La corsa in ascensore e le scene dell'officina: niente lanci né finestre finché durano.
local function busy(on: boolean)
	revealing = on
	if on then
		Hud.setMode("show")
	else
		goHome()
	end
end
Lift.onBusy, Workshop.onBusy = busy, busy
local function away(on: boolean)
	Hud.setAuto(false)
	busy(on)
end
Visit.onBusy, Train.onBusy = away, away
Moments.onBusy, Tutorial.onBusy = busy, busy
local afterTraining: (() -> ())? -- la scena guadagnata allenandosi: il Portale del Futuro che si sveglia
Training.onBusy = function(on)
	away(on)
	if not on and afterTraining then
		task.defer(afterTraining)
		afterTraining = nil
	end
end
local onOpen = Ui.onOpen
Ui.onOpen = function() -- una finestra (uno scambio che parte) chiude l'allenamento
	if onOpen then
		onOpen()
	end
	Training.stop()
end
function Stalls.free(): boolean
	return not (revealing or waiting or leaving or Hud.aiming or Training.on or Visit.at or Train.riding)
end
require(script.Buffs).free = Stalls.free
task.spawn(function() -- la ruota, alla prima casa libera
	repeat
		task.wait(1)
	until not Tutorial.busy() and Stalls.free() and Hud.greetWheel()
end)
Training.onThrow = function()
	task.defer(throw)
end
Hud.onTrain = function()
	if not waiting and not revealing and not leaving then
		Training.start()
	end
end
function Hud.onMoment(name: string, text: string, era: string?)
	if Training.on then
		afterTraining = function()
			Moments.play(name, text, era)
		end
		return
	end
	task.defer(function() -- dopo che la schermata normale è tornata
		if revealing or waiting or Hud.aiming then -- già in un'altra scena: basta una festa
			Sound.play("jackpot")
			Flair.collected(Ui.GOLD)
		else
			Moments.play(name, text, era)
		end
	end)
end

-- Prepara i tasti nella posizione finale. Nessuna animazione di ingresso prima del primo tocco.
if not player:GetAttribute("Loaded") then
	revealing = true
	Ui.gui.Enabled = false
	player:GetAttributeChangedSignal("Loaded"):Once(function()
		Ui.gui.Enabled = true
		busy(false)
		Sound.play("zoom", 0.8, 0.7)
		if Tutorial.wanted() then
			return -- la mano guida subito al lancio. Storia disponibile in HOW TO PLAY.
		end
		Moments.opening(function() -- finché il giocatore non fa altro
			return not revealing and not Hud.aiming and not Ui.isPanelOpen()
		end)
	end)
end

Net.News.OnClientEvent:Connect(function(news: Net.News)
	Hud.news(news)
	if news.mark == #Config.marks then -- un'Eclisse: il sole si spegne per tutti
		Effects.eclipse()
	end
end)

-- AUTO: mira e lancia in un istante a caso, senza cercare il PERFECT. Il server convalida come sempre.
task.spawn(function()
	while true do
		task.wait(AUTO_REST) -- un respiro a casa: si vede ciò che è cambiato e si può spegnere
		if Hud.auto and not Hud.victory and not Hud.aiming then
			throw()
			task.wait(AUTO_AIM.Min + math.random() * (AUTO_AIM.Max - AUTO_AIM.Min))
			if Hud.auto and Hud.aiming then
				throw()
			end
		end
	end
end)

-- Prima di giocare: la rete equipaggiata, le icone, i tasti e la prima scoperta. Il resto arriva in sottofondo.
local function warmLaunch(save: Rules.Save)
	local items: { Instance } = {}
	local scenesReady = false
	local Builder = require(ReplicatedStorage.Shared.ModelBuilder)
	task.spawn(function()
		pcall(Builder.fetchScenes, { "pod", "capsule_1", "world_1", "glyph", "letter" })
		scenesReady = true
	end)
	local meshes = ReplicatedStorage:FindFirstChild("Meshes")
	local models = require(ReplicatedStorage.Shared.Meshes).models
	if meshes then
		local name = `bag_{Rules.netLook(save)}`
		for index in models[name] or {} do
			local part = meshes:FindFirstChild(`{name}_{index}`)
			if part then
				table.insert(items, part)
			end
		end
	end
	local image = Instance.new("ImageLabel")
	require(script.Icons).draw(image, "icon_book")
	table.insert(items, image)
	local skin = Instance.new("ImageLabel") -- il foglio dei tasti: se no si vestono sotto gli occhi
	skin.Image = require(script.Chrome).sheet
	table.insert(items, skin)
	pcall(function()
		game:GetService("ContentProvider"):PreloadAsync(items :: { any })
	end)
	image:Destroy()
	skin:Destroy()
	while not scenesReady do
		task.wait()
	end
	player:SetAttribute("LaunchVisuals", true) -- finito, anche se qualcosa non è arrivato: aspettare non serve più
	pcall(Builder.warmRest)
end

Net.State.OnClientEvent:Connect(function(save: Rules.Save, friends: number, offline: number?)
	netLevel = if Rules.owns(save, "vip") then #Config.objects else Rules.farthest(save)
	Visit.setSave(save) -- subito: le schegge si raccolgono lontano da casa
	Training.setSave(save)
	Stalls.update(save)
	Tutorial.update(save)
	TradeUi.setSave(save)
	-- Lo stato iniziale prepara la sacca anche con i comandi ancora nascosti.
	if player:GetAttribute("Loaded") and ((revealing and not Training.on) or waiting) then
		pending = { save, friends }
	else
		Effects.wake(Rules.crossed(save))
		Hud.setState(save, friends)
	end
	if not player:GetAttribute("Ready") then
		player:SetAttribute("Ready", true)
		task.spawn(warmLaunch, save)
	end
	if offline and offline > 0 then
		Hud.toast(`Your museum earned ${EconomyMath.formatNumber(offline)} while you were away!`)
	end
end)

Net.Notice.OnClientEvent:Connect(Hud.toast)
Alive.onSlow = function()
	Hud.toast("Light graphics on for smoother play: change it in SETTINGS")
end

-- Gli eventi seguono l'orologio del server: qui si accorge che uno comincia o finisce.
local lastEvent: Config.Event?
local warned = false -- il Guardiano è già stato annunciato
while true do
	local event, active = Rules.happening(workspace:GetServerTimeNow())
	local current = if active
			and workspace:GetAttribute("Guardian") ~= 1
			and workspace:GetAttribute("Crack") ~= 1
		then event
		else nil
	if event == Config.guardianEvent and not active and not warned then
		Hud.toast("THE TIME GUARDIAN IS COMING!")
		Sound.play("bell", 0.6)
	end
	warned = event == Config.guardianEvent
	if current ~= lastEvent then
		lastEvent = current
		Effects.setEvent(current)
		if current then
			Hud.toast(`{current.name}! {current.text}`)
		end
	end
	task.wait(0.5)
end
