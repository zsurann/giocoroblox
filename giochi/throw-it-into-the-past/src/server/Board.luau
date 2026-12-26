--!strict
-- La classifica globale, per i tabelloni nel mondo. Un numero per giocatore in un OrderedDataStore, uguale in tutti i server;
-- chi cambia punteggio lo dice subito agli altri server (MessagingService), senza aspettare la prossima lettura.
-- È solo una vetrina: se Roblox non risponde resta l'ultima letta e il gioco va avanti.

local DataStoreService = game:GetService("DataStoreService")
local MessagingService = game:GetService("MessagingService")
local UserService = game:GetService("UserService")

local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Net = require(game:GetService("ReplicatedStorage").Shared.Net)
local Rules = require(game:GetService("ReplicatedStorage").Shared.Rules)

local TOPIC = "Board"
local SEEN = Config.board.world + 1 -- una in più: chi guarda può scendere

local Board = {}

local latest: { Rules.Rank } = {}
local stored: { Rules.Rank } = {} -- l'ultima lettura
local fresh: { [number]: Rules.Rank } = {} -- chi è cambiato da poco, qui o altrove
local till: { [number]: number } = {} -- fin quando vale più della lettura
local names: { [number]: string } = {} -- un nome chiesto una volta non si richiede
local written: { [number]: number } = {} -- l'ultimo punteggio salvato: si scrive solo se cambia

local function store(): OrderedDataStore
	return DataStoreService:GetOrderedDataStore("Museums")
end

function Board.write(userId: number, score: number)
	if score > 0 and written[userId] ~= score then
		local ok, problem = pcall(function()
			store():SetAsync(`User_{userId}`, score)
		end)
		if ok then
			written[userId] = score
		else
			warn("Classifica non salvata:", problem)
		end
	end
end

-- I nomi servono solo per le righe che si vedono.
local function addNames(ranks: { Rules.Rank })
	local ids = {}
	for index = 1, math.min(SEEN, #ranks) do
		if not names[ranks[index].userId] then
			table.insert(ids, ranks[index].userId)
		end
	end
	if #ids > 0 then
		local ok, infos = pcall(function()
			return UserService:GetUserInfosByUserIdsAsync(ids)
		end)
		for _, info in if ok then infos else {} do
			names[info.Id] = info.DisplayName
		end
	end
	for _, rank in ranks do
		rank.name = names[rank.userId] or rank.name
	end
end

local function read(): { Rules.Rank }
	local ranks: { Rules.Rank } = {}
	for _, entry in store():GetSortedAsync(false, Config.board.size):GetCurrentPage() do
		local userId = tonumber(string.match(entry.key, "^User_(%-?%d+)$"))
		if userId then
			table.insert(ranks, { userId = userId, score = entry.value, name = "Explorer" })
		end
	end
	if #ranks > 0 then
		addNames(ranks)
	end
	return ranks
end

local function sign(ranks: { Rules.Rank }, count: number): string
	local parts = {}
	for index = 1, math.min(count, #ranks) do
		parts[index] = `{ranks[index].userId}:{ranks[index].score}:{ranks[index].name}`
	end
	return table.concat(parts, ",")
end

-- Rifà la classifica e la manda se fra le prime `count` righe è cambiato qualcosa.
local function refresh(count: number)
	local now = Rules.board(stored, fresh)
	if sign(now, count) ~= sign(latest, count) then
		latest = now
		Net.Board:FireAllClients(latest)
	end
end

local function mark(rank: Rules.Rank)
	fresh[rank.userId], till[rank.userId] = rank, os.clock() + Config.board.every * 3
end

function Board.send(player: Player)
	Net.Board:FireClient(player, latest)
end

-- `here` dà chi è nel server adesso, con il suo punteggio.
function Board.start(here: () -> { [number]: Rules.Rank })
	task.spawn(function()
		local ok, problem = pcall(function()
			MessagingService:SubscribeAsync(TOPIC, function(message)
				local rank = message.Data
				if type(rank) == "table" and type(rank.userId) == "number" and type(rank.score) == "number" then
					mark({ userId = rank.userId, score = rank.score, name = tostring(rank.name) })
				end
			end)
		end)
		if not ok then
			warn("Classifica senza avvisi dagli altri server:", problem) -- restano le letture
		end
	end)
	task.spawn(function() -- ogni secondo: chi è salito?
		local known: { [number]: number } = {}
		while true do
			local now = here()
			for userId in known do
				known[userId] = if now[userId] then known[userId] else nil
			end
			for userId, rank in now do
				local before = known[userId]
				if before ~= rank.score then
					known[userId] = rank.score
					mark(rank)
					local last = latest[SEEN]
					if before and (not last or rank.score >= last.score) then -- agli altri interessa solo ciò che si vede
						task.spawn(pcall, MessagingService.PublishAsync, MessagingService, TOPIC, rank)
					end
				end
			end
			for userId, time in till do
				if os.clock() > time then
					fresh[userId], till[userId] = nil, nil
				end
			end
			refresh(SEEN)
			task.wait(1)
		end
	end)
	task.spawn(function()
		while true do
			local now = here()
			for userId in written do
				if not now[userId] then
					written[userId] = nil -- altrove può essere cambiato
				end
			end
			for userId, rank in now do
				Board.write(userId, rank.score)
			end
			local ok, ranks = pcall(read)
			if ok then
				stored = ranks
				refresh(Config.board.size)
			else
				warn("Classifica non letta:", ranks)
			end
			task.wait(Config.board.every)
		end
	end)
end

return Board
