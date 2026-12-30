--!strict
-- I potenziamenti che l'Owner accende per tutti, e la voce comune a tutti i server.
-- MessagingService avvisa i server aperti, MemoryStore tiene ciò che è acceso per quelli che si aprono dopo o hanno perso il messaggio.
-- Vale sempre la decisione più recente (Rules.buffNewer): doppioni e ritardi non cambiano nulla.

local HttpService = game:GetService("HttpService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local MessagingService = game:GetService("MessagingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Rules = require(ReplicatedStorage.Shared.Rules)

local TOPIC, MAP = "OwnerPanel" .. Config.saves, "OwnerBuffs" .. Config.saves
local KEEP = Config.buffMinutes * 60 -- quanto resta scritta una decisione, anche quella di fermare
local EVERY = 60
local REMEMBER = 60 -- messaggi già visti

local Buffs = {}
local active: { [string]: Rules.Buff } = {}
local settle, sync = function() end, function() end
local handlers: { [string]: (any) -> () } = {}

-- Prima si accreditano i soldi fatti fin lì, poi cambia il moltiplicatore.
local function show(kind: string)
	local now = workspace:GetServerTimeNow()
	settle()
	Rules.setLive(kind, Rules.buffFactor(active[kind], now))
	local text = Rules.writeBuff(active[kind], now)
	workspace:SetAttribute(`Buff_{kind}`, if text ~= "" then text else nil)
	sync()
end

function Buffs.apply(buff: any): boolean
	if not Rules.buffValid(buff, workspace:GetServerTimeNow()) or not Rules.buffNewer(active[buff.kind], buff) then
		return false
	end
	active[buff.kind] = buff
	show(buff.kind)
	return true
end

local function store(): MemoryStoreSortedMap
	return MemoryStoreService:GetSortedMap(MAP)
end

function Buffs.poll()
	local ok, problem = pcall(function()
		for _, item in store():GetRangeAsync(Enum.SortDirection.Ascending, 20) do
			local handler = handlers[item.key] -- TIME CHAOS e l'ultimo evento; il resto sono potenziamenti
			if handler then
				handler(item.value)
			else
				Buffs.apply(item.value)
			end
		end
	end)
	if not ok then
		warn("Potenziamenti degli altri server non letti:", problem)
	end
end

-- Scrive per i server che si aprono dopo, se è più recente di ciò che c'è.
function Buffs.keep(key: string, value: { at: number }, seconds: number): boolean
	local ok, problem = pcall(function()
		store():UpdateAsync(key, function(saved: any)
			return if type(saved) ~= "table"
					or type(saved.at) ~= "number"
					or value.at > saved.at
				then value
				else nil :: any
		end, math.ceil(seconds))
	end)
	if not ok then
		warn("Non scritto per i server nuovi:", key, problem)
	end
	return ok
end

-- I moltiplicatori di TIME CHAOS, sopra i potenziamenti: stesso giro, prima i soldi fatti fin lì.
function Buffs.chaos(factors: { [string]: number }?)
	settle()
	for _, kind in Config.buffs do
		Rules.setLive(kind.id, if factors then factors[kind.id] or 1 else 1, true)
	end
	sync()
end

-- Ciò che si dice a tutti i server porta un numero, così arriva una volta sola.
local met: { string } = {}
function Buffs.receive(data: any)
	if type(data) ~= "table" or type(data.id) ~= "string" or table.find(met, data.id) then
		return
	end
	table.insert(met, 1, data.id)
	met[REMEMBER + 1] = nil
	local handler = handlers[data.kind]
	if handler then
		handler(data.value)
	end
end

-- Qui subito, altrove con MessagingService. Falso se gli altri server non l'hanno ricevuto.
function Buffs.tell(kind: string, value: any, all: boolean): boolean
	local data = { id = HttpService:GenerateGUID(false), kind = kind, value = value }
	Buffs.receive(data)
	if not all then
		return true
	end
	local ok, problem = pcall(MessagingService.PublishAsync, MessagingService, TOPIC, data)
	if not ok then
		warn("Messaggio agli altri server non partito:", problem)
	end
	return ok
end

-- `factor` 1 ferma. Falso se gli altri server potrebbero non saperlo.
function Buffs.set(kind: string, factor: number, minutes: number, player: Player, role: string, all: boolean): boolean
	local now = workspace:GetServerTimeNow()
	local old = active[kind]
	local at = if old then math.max(now, old.at + 0.001) else now
	local buff: Rules.Buff = {
		kind = kind,
		factor = factor,
		at = at,
		ends = at + minutes * 60,
		by = player.UserId,
		name = player.DisplayName,
		role = role,
		all = all,
	}
	if not all then
		return Buffs.apply(buff)
	end
	local ok = Buffs.keep(kind, buff, KEEP)
	return Buffs.tell("buff", buff, true) and ok
end

function Buffs.start(before: () -> (), after: () -> (), others: { [string]: (any) -> () })
	settle, sync, handlers = before, after, others
	function handlers.buff(buff)
		Buffs.apply(buff)
	end
	task.spawn(function()
		local ok, problem = pcall(function()
			MessagingService:SubscribeAsync(TOPIC, function(message)
				Buffs.receive(message.Data)
			end)
		end)
		if not ok then
			warn("Nessun avviso dagli altri server:", problem) -- restano le letture
		end
	end)
	task.spawn(function()
		while true do
			Buffs.poll()
			task.wait(EVERY + math.random(10))
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.25)
			for kind, buff in active do
				if workspace:GetAttribute(`Buff_{kind}`) and workspace:GetServerTimeNow() >= buff.ends then
					show(kind)
				end
			end
		end
	end)
end

return Buffs
