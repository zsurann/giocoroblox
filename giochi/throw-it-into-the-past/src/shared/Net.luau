--!strict
-- I remote del gioco: li crea il server, il client li aspetta.
-- Throw(objectId, frazione della barra), BuyReach(), BuyObject(objectId): richieste del client.
-- State(Rules.Save, amici, soldi da spento?): al proprietario, dopo ogni cambiamento.
-- Threw(Throw): a tutti, a ogni lancio valido.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

export type Throw = {
	userId: number,
	object: string,
	era: number,
	years: number,
	perfect: boolean,
	size: number,
	isNew: boolean,
	copies: number,
}

local function remote(name: string): RemoteEvent
	if RunService:IsServer() then
		local event = Instance.new("RemoteEvent")
		event.Name = name
		event.Parent = ReplicatedStorage
		return event
	end
	return ReplicatedStorage:WaitForChild(name) :: RemoteEvent
end

return {
	Throw = remote("Throw"),
	BuyReach = remote("BuyReach"),
	BuyObject = remote("BuyObject"),
	State = remote("State"),
	Threw = remote("Threw"),
}
