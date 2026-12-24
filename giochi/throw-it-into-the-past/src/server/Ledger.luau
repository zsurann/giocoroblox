--!strict
-- Il registro degli scambi: una riga per scambio, scritta una volta sola e mai cambiata.
-- È la riga a decidere se lo scambio è avvenuto. Se il server cade a metà, chi rientra la legge e si regola:
-- così i due musei finiscono sempre d'accordo.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local Rules = require(ReplicatedStorage.Shared.Rules)

export type Row = {
	done: boolean,
	at: number,
	gave: { [string]: { [string]: Rules.Find } }?, -- userId -> reperti dati, per capire cosa è successo se serve
}

local Ledger = {}

-- Scrive `row` se la riga non c'è ancora e restituisce la decisione che vale: la prima scritta vince.
-- Riprova finché il DataStore non risponde; nil se `isNeeded` diventa falso prima.
function Ledger.decide(id: string, row: Row, userIds: { number }, isNeeded: () -> boolean): boolean?
	if ProfileStore.DataStoreState ~= "Access" then
		return row.done -- in Studio senza accesso ai DataStore non si salva nulla
	end
	local pause = 1
	while isNeeded() do
		local done: boolean?
		local ok, problem = pcall(function()
			DataStoreService:GetDataStore("Trades"):UpdateAsync(id, function(old: Row?)
				done = (old or row).done
				return (if old then nil else row) :: any, userIds
			end)
		end)
		if ok then
			return done
		end
		warn(`Registro degli scambi, riprovo: {problem}`)
		task.wait(pause)
		pause = math.min(pause * 2, 8)
	end
	return nil
end

return Ledger
