--!strict
-- TIME CHAOS sul server: una riga di stato per tutti i server (Buffs la tiene e la manda), le fasi dall'ora del server
-- (Rules.chaos), i pacchi che piovono e il premio di presenza. Chi prende, quanto e quando lo decide solo il server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Buffs = require(script.Parent.Buffs)
local Config = require(ReplicatedStorage.Shared.Config)
local ModelBuilder = require(ReplicatedStorage.Shared.ModelBuilder)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)

export type Change = (player: Player, work: (save: Rules.Save, friends: number) -> ("sync" | "save")?) -> ()

local PARCEL = Config.chaos.parcel
local BETWEEN = 5 -- secondi fra due piogge chiamate a mano

type Parcel = { model: Model, at: Vector3, land: number, gone: number, took: { [Player]: number } }

local Chaos = {}
local row: Rules.Chaos?
local current: number? -- la fase in corso qui, 0 il conto alla rovescia
local lastWave, lastRain = -1, -math.huge
local parcels: { Parcel } = {}
local change: Change

local function now(): number
	return workspace:GetServerTimeNow()
end

function Chaos.running(): boolean
	return row ~= nil and not row.stopped and now() < row.start + row.duration
end

local function folder(): Instance
	local found = workspace:FindFirstChild("Parcels")
	if not found then
		found = Instance.new("Folder")
		found.Name, found.Parent = "Parcels", workspace
	end
	return found :: Instance
end

local function clear()
	for _, parcel in parcels do
		parcel.model:SetAttribute("Gone", true) -- i client lo dissolvono prima che sparisca
		task.delay(0.6, parcel.model.Destroy, parcel.model)
	end
	table.clear(parcels)
end

-- Un'ondata: qualche pacco intorno a ciascuno, per tutti gli stessi, e ognuno ne prende al massimo `count`.
function Chaos.rain()
	if now() - lastRain < BETWEEN then
		return
	end
	lastRain = now()
	local took: { [Player]: number }, random = {}, Random.new()
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root or not root:IsA("BasePart") then
			continue
		end
		for index = 1, PARCEL.count do
			local turn = (index + random:NextNumber(-0.3, 0.3)) * 2 * math.pi / PARCEL.count
			local at = root.Position
				+ CFrame.Angles(0, turn, 0).LookVector * random:NextNumber(9, 20)
				- Vector3.yAxis * 3
			local model = Instance.new("Model")
			model.Name = "Parcel"
			for _, name in { "capsule_pod", "capsule_lid" } do
				ModelBuilder.build(name, CFrame.new(at), 0.8).Parent = model
			end
			local land = now() + PARCEL.fall
			model.WorldPivot = CFrame.new(at)
			model:SetAttribute("Land", land)
			model.Parent = folder()
			table.insert(parcels, { model = model, at = at, land = land, gone = land + PARCEL.stay, took = took })
		end
	end
end

local function grab(player: Player, parcel: Parcel)
	change(player, function(save, friends)
		local start = if row and Chaos.running() then row.start else now() // 3600 * 3600
		local cash, golden = Rules.chaosParcel(save, start, friends, math.random())
		Net.Staff:FireClient(player, "parcel", { at = parcel.at, cash = cash, golden = golden })
		return "sync"
	end)
end

local function catch()
	local time = now()
	for index = #parcels, 1, -1 do
		local parcel = parcels[index]
		local taken = time >= parcel.gone
		if not taken and time >= parcel.land then
			for _, player in Players:GetPlayers() do
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if not root or not root:IsA("BasePart") or (parcel.took[player] or 0) >= PARCEL.count then
					continue
				end
				local away = root.Position - parcel.at
				if math.abs(away.Y) < 14 and Vector2.new(away.X, away.Z).Magnitude <= PARCEL.reach then
					parcel.took[player] = (parcel.took[player] or 0) + 1
					taken = true
					task.spawn(grab, player, parcel)
					break
				end
			end
		end
		if taken then
			table.remove(parcels, index)
			parcel.model:Destroy()
		end
	end
end

local function pay(done: Rules.Chaos)
	for _, player in Players:GetPlayers() do
		change(player, function(save)
			if not Rules.chaosReward(save, done.start, done.duration) then
				return nil
			end
			Net.Notice:FireClient(
				player,
				`TIME CHAOS SURVIVED! +{Config.chaos.golden} GOLDEN THROWS AND THE CHAOS TRAIL`
			)
			return "save"
		end)
	end
end

local function attribute(): string?
	return if row and current then `{row.start},{row.duration}` else nil
end

-- La fase è cambiata: moltiplicatori, evento del mondo, e alla fine il premio.
local function enter(phase: number?)
	local was = current
	current, lastWave = phase, -1
	local info = if phase then Config.chaos.phases[phase] else nil
	local factors: { [string]: number }? = nil
	if info then
		factors = { luck = info.luck, cash = info.cash or 1, mark = info.mark or 1, size = info.size or 1 }
	end
	Buffs.chaos(factors)
	workspace:SetAttribute("Chaos", attribute())
	if row and info and info.event then
		local at = row.start + (phase :: number - 1) * row.duration / #Config.chaos.phases
		Buffs.tell("event", { id = info.event, at = at }, false)
	end
	if not phase then
		clear() -- fine o STOP: via subito pacchi e crepa
		if was and was >= 3 then
			Buffs.tell("event", { id = "stop", at = now() }, false)
		end
		if row and not row.stopped and was and was > 0 then
			pay(row)
		end
	end
end

local function step()
	local time = now()
	local phase = if row and not row.stopped then Rules.chaos(row.start, row.duration, time) else nil
	if phase ~= current then
		enter(phase)
	end
	local every = if phase and phase > 0 then Config.chaos.phases[phase].rain else nil
	if row and every then
		local since = time - row.start - (phase :: number - 1) * row.duration / #Config.chaos.phases
		local wave = math.floor(since / every)
		if wave ~= lastWave then
			lastWave = wave
			Chaos.rain()
		end
	end
	catch()
end

-- La riga arrivata da qui, da un altro server o da MemoryStore: vale la decisione più recente.
function Chaos.hear(value: any)
	if not Rules.chaosValid(value, now()) or row and value.at <= row.at then
		return
	end
	if row and current and value.start ~= row.start then
		enter(nil) -- uno spettacolo nuovo sopra uno finito proprio ora
	end
	row = value
	step()
end

local function decide(new: Rules.Chaos, all: boolean): boolean
	-- solo qui: non lo scrivo per i server nuovi
	local kept = not all or Buffs.keep("chaos", new, math.max(0, new.start - new.at) + new.duration + 900)
	return Buffs.tell("chaos", new, all) and kept
end

function Chaos.set(minutes: number, wait: number, by: number, all: boolean): (boolean, string)
	if Chaos.running() then
		return false, "TIME CHAOS IS ALREADY ON: STOP IT FIRST"
	end
	local at = now()
	if row then
		at = math.max(at, row.at + 0.001)
	end
	local sent = decide({ at = at, start = at + wait * 60, duration = minutes * 60, by = by }, all)
	local words = if wait > 0 then `TIME CHAOS IN {wait} MIN` else "TIME CHAOS STARTED"
	return sent,
		if sent
			then `{words} ON {if all then "ALL SERVERS" else "THIS SERVER"}`
			else `{words} HERE. OTHER SERVERS DID NOT ANSWER`
end

function Chaos.stop(by: number, all: boolean): (boolean, string)
	if not row or not Chaos.running() then
		return false, "TIME CHAOS IS NOT ON"
	end
	local stopped = table.clone(row)
	stopped.stopped, stopped.by, stopped.at = true, by, math.max(now(), row.at + 0.001)
	local sent = decide(stopped, all)
	return sent,
		if sent
			then `TIME CHAOS STOPPED ON {if all then "ALL SERVERS" else "THIS SERVER"}`
			else "STOPPED HERE. OTHER SERVERS DID NOT ANSWER"
end

function Chaos.start(host: Change)
	change = host
	task.spawn(function()
		while true do
			task.wait(0.2)
			step()
		end
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			if row and current and (current :: number) > 0 then
				local start = (row :: Rules.Chaos).start
				for _, player in Players:GetPlayers() do
					change(player, function(save)
						Rules.chaosSecond(save, start)
						return nil
					end)
				end
			end
		end
	end)
end

return Chaos
