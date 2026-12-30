--!strict
-- Le classifiche per i tabelloni nel mondo, quella globale e quella della settimana. Un numero per giocatore in un
-- OrderedDataStore, uguale in tutti i server; chi cambia punteggio lo dice subito agli altri server (MessagingService), senza aspettare la prossima lettura.
-- È solo una vetrina: se Roblox non risponde resta l'ultima letta e il gioco va avanti.

local DataStoreService = game:GetService("DataStoreService")
local MessagingService = game:GetService("MessagingService")
local UserService = game:GetService("UserService")

local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Net = require(game:GetService("ReplicatedStorage").Shared.Net)
local Owner = require(script.Parent.Owner)
local Rules = require(game:GetService("ReplicatedStorage").Shared.Rules)

local SEEN = Config.board.world + 1 -- una in più: chi guarda può scendere

type Ranks = { [number]: Rules.Rank }
export type Board = {
	write: (userId: number, score: number) -> (),
	send: (player: Player) -> (),
	start: (here: () -> Ranks) -> (),
}

local names: { [number]: string } = {} -- un nome chiesto una volta non si richiede

local function open(name: string): OrderedDataStore
	return DataStoreService:GetOrderedDataStore(name .. Config.saves)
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

local function read(name: string): { Rules.Rank }
	local ranks: { Rules.Rank } = {}
	for _, entry in open(name):GetSortedAsync(false, Config.board.size):GetCurrentPage() do
		local userId = tonumber(string.match(entry.key, "^User_(%-?%d+)$"))
		if userId and not Owner.is({ UserId = userId }) then
			table.insert(ranks, { userId = userId, score = entry.value, name = "Explorer" })
		end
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

-- Una classifica: `kind` dice ai client quale tabellone è, `storeName` dove sta (quella della settimana cambia ogni lunedì).
local function new(kind: string, storeName: () -> string): Board
	local latest: { Rules.Rank } = {}
	local stored: { Rules.Rank } = {} -- l'ultima lettura
	local fresh: Ranks = {} -- chi è cambiato da poco, qui o altrove
	local till: { [number]: number } = {} -- fin quando vale più della lettura
	local written: { [number]: number } = {} -- l'ultimo punteggio salvato: si scrive solo se cambia
	local current = storeName()

	-- Lunedì: tabellone vuoto.
	local function turn()
		if storeName() ~= current then
			current = storeName()
			stored, fresh, till, written = {}, {}, {}, {}
		end
	end

	-- Rifà la classifica e la manda se fra le prime `count` righe è cambiato qualcosa.
	local function refresh(count: number)
		local now = Rules.board(stored, fresh)
		if sign(now, count) ~= sign(latest, count) or #latest > 0 and #now == 0 then
			latest = now
			Net.Board:FireAllClients(kind, latest)
		end
	end

	local function mark(rank: Rules.Rank)
		fresh[rank.userId], till[rank.userId] = rank, os.clock() + Config.board.every * 3
	end

	local function write(userId: number, score: number)
		if score > 0 and written[userId] ~= score and not Owner.is({ UserId = userId }) then
			local name = current
			local ok, problem = pcall(function()
				open(name):SetAsync(`User_{userId}`, score)
			end)
			if not ok then
				warn("Classifica non salvata:", problem)
			elseif name == current then
				written[userId] = score
			end
		end
	end

	local function start(here: () -> Ranks)
		task.spawn(function()
			local ok, problem = pcall(function()
				MessagingService:SubscribeAsync(`Board_{kind}{Config.saves}`, function(message)
					local rank = message.Data
					if
						type(rank) == "table"
						and rank.store == current
						and type(rank.userId) == "number"
						and type(rank.score) == "number"
						and not Owner.is({ UserId = rank.userId })
					then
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
				turn()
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
							local news = { userId = userId, score = rank.score, name = rank.name, store = current }
							task.spawn(
								pcall,
								MessagingService.PublishAsync,
								MessagingService,
								`Board_{kind}{Config.saves}`,
								news
							)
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
				turn()
				local now = here()
				for userId in written do
					if not now[userId] then
						written[userId] = nil -- altrove può essere cambiato
					end
				end
				for userId, rank in now do
					write(userId, rank.score)
				end
				local name = current
				local ok, ranks = pcall(read, name)
				if not ok then
					warn("Classifica non letta:", ranks)
				elseif name == current then
					addNames(ranks)
					stored = ranks
					refresh(Config.board.size)
				end
				task.wait(Config.board.every)
			end
		end)
	end

	return {
		write = write,
		start = start,
		send = function(player)
			Net.Board:FireClient(player, kind, latest)
		end,
	}
end

local function weekStore(week: number): string
	return `Week_{week}`
end

local finals: { [number]: { [number]: number } } = {} -- le gare finite: a che posto è arrivato chi

-- A che posto si è arrivati in una settimana finita: nil fuori dai primi `Config.board.size`. Se Roblox non risponde dà errore.
local function final(week: number, userId: number): number?
	if not finals[week] then
		local places = {}
		for place, rank in read(weekStore(week)) do
			places[rank.userId] = place
		end
		finals[week] = places
	end
	return finals[week][userId]
end

return {
	global = new("global", function()
		return "Museums"
	end),
	week = new("week", function()
		return weekStore(Rules.week(os.time()))
	end),
	final = final,
}
