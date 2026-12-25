--!strict
-- La classifica globale: un numero per giocatore in un OrderedDataStore, uguale in tutti i server.
-- È solo una vetrina: se Roblox non risponde resta l'ultima letta e il gioco va avanti.

local DataStoreService = game:GetService("DataStoreService")
local UserService = game:GetService("UserService")

local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Net = require(game:GetService("ReplicatedStorage").Shared.Net)
local Rules = require(game:GetService("ReplicatedStorage").Shared.Rules)

local Board = {}

local latest: { Rules.Rank } = {}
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
	for index = 1, math.min(Config.board.world + 1, #ranks) do -- una in più: chi guarda può scendere
		ids[index] = ranks[index].userId
	end
	local ok, infos = pcall(function()
		return UserService:GetUserInfosByUserIdsAsync(ids)
	end)
	for _, info in if ok then infos else {} do
		for _, rank in ranks do
			if rank.userId == info.Id then
				rank.name = info.DisplayName
			end
		end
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

function Board.send(player: Player)
	Net.Board:FireClient(player, latest)
end

-- `scores` dà i punteggi di chi è nel server adesso.
function Board.start(scores: () -> { [number]: number })
	task.spawn(function()
		while true do
			local here = scores()
			for userId in written do
				if not here[userId] then
					written[userId] = nil -- altrove può essere cambiato
				end
			end
			for userId, score in here do
				Board.write(userId, score)
			end
			local ok, ranks = pcall(read)
			if ok then
				latest = ranks
				Net.Board:FireAllClients(latest)
			else
				warn("Classifica non letta:", ranks)
			end
			task.wait(Config.board.every)
		end
	end)
end

return Board
