--!strict
-- L'archivio del pannello del creatore: aiutanti, registro delle azioni, codici, messaggi dei giocatori, incassi.
-- Sta in un DataStore suo, mai in quello dei giocatori. Se Roblox non risponde il gioco va avanti e il pannello lo dice.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)

local LOGS, NOTES, BUYS, ADMINS, DAYS = 100, 100, 10, 20, 40 -- quanto si tiene di ogni cosa
local QUIET = 600 -- secondi fra due messaggi dello stesso giocatore
local TRIES = 3
local QUEUE = 500 -- scritte in attesa per chiave: se Roblox non risponde a lungo cadono le più vecchie

export type Entry = { at: number, name: string, role: string, what: string, server: string, all: boolean }
export type Note = { at: number, id: number, text: string }
export type Buy = { at: number, product: string, robux: number }
export type Money = { total: number, days: { [string]: number }, items: { [string]: number } }

local Staff = {
	admins = {} :: { [string]: string }, -- userId -> nome
	off = {} :: { [string]: boolean }, -- codici spenti
	counting = not RunService:IsStudio(), -- in Studio gli acquisti sono finti
}

local function open(): DataStore
	return DataStoreService:GetDataStore("OwnerPanel" .. Config.saves)
end

local function try(work: () -> ()): boolean
	for attempt = 1, TRIES do
		local ok, problem = pcall(work)
		if ok then
			return true
		elseif attempt == TRIES then
			warn("Archivio del creatore:", problem)
		else
			task.wait(attempt)
		end
	end
	return false
end

-- Falso se Roblox non risponde: "non c'è niente" è un'altra cosa.
function Staff.read(key: string): (boolean, any)
	local value: any
	local ok = try(function()
		value = open():GetAsync(key)
	end)
	return ok, value
end

-- `change` riceve ciò che c'è e restituisce ciò che va scritto, o nil per lasciare tutto com'è.
function Staff.edit(key: string, change: (any) -> any): boolean
	return try(function()
		open():UpdateAsync(key, change)
	end)
end

-- Le scritture che non hanno fretta partono insieme: una per chiave ogni tanto, e alla chiusura del server.
-- shortcut: una scrittura riuscita che Roblox dà per fallita si ripete e conta due volte; se succede serve un numero per gruppo.
local waiting: { [string]: { (any) -> any } } = {}
local function later(key: string, change: (any) -> any)
	waiting[key] = waiting[key] or {}
	table.insert(waiting[key], change)
	if #waiting[key] > QUEUE then
		table.remove(waiting[key], 1)
	end
end

function Staff.flush()
	local batch = waiting
	waiting = {}
	for key, changes in batch do
		local done = Staff.edit(key, function(old)
			for _, change in changes do
				old = change(old)
			end
			return old
		end)
		if not done then
			for _, change in waiting[key] or {} do
				table.insert(changes, change)
			end
			while #changes > QUEUE do
				table.remove(changes, 1)
			end
			waiting[key] = changes
		end
	end
end

local function list(old: any): { any }
	return if type(old) == "table" then old else {}
end

-- In testa il più nuovo.
local function push(old: any, item: any, most: number): { any }
	local items = list(old)
	table.insert(items, 1, item)
	for index = #items, most + 1, -1 do
		items[index] = nil
	end
	return items
end

function Staff.server(): string
	return if game.JobId == "" then "LOCAL" else string.upper(string.sub(game.JobId, 1, 6))
end

function Staff.log(player: Player, role: string, what: string, all: boolean)
	print("Owner", role, player.UserId, what, if all then "ALL" else "")
	local entry: Entry =
		{ at = os.time(), name = player.DisplayName, role = role, what = what, server = Staff.server(), all = all }
	later("log", function(old)
		return push(old, entry, LOGS)
	end)
end

function Staff.refresh()
	local ok, admins = Staff.read("admins")
	if ok then
		local clean: { [string]: string } = {}
		for id, name in list(admins) :: any do
			if type(id) == "string" and tonumber(id) and type(name) == "string" then
				clean[id] = name
			end
		end
		Staff.admins = clean
	end
	local found, codes = Staff.read("codes")
	if found then
		Staff.off = if type(codes) == "table" and type(codes.off) == "table" then codes.off else {}
	end
end

-- Aggiunge o toglie (senza nome) un aiutante. Dice perché no.
function Staff.appoint(id: number, name: string?): (boolean, string?)
	local key, full, admins = tostring(id), false, {} :: { [string]: string }
	local ok = Staff.edit("admins", function(old)
		admins = list(old) :: any
		local count = 0
		for _ in admins do
			count += 1
		end
		full = name ~= nil and admins[key] == nil and count >= ADMINS
		if full then
			return nil
		end
		admins[key] = name
		return admins
	end)
	if not ok or full then
		return false, if full then `AT MOST {ADMINS} ADMINS` else nil
	end
	Staff.admins = admins
	return true, nil
end

-- I codici accesi adesso.
function Staff.codes(all: { [string]: number }): { [string]: number }
	local on = {}
	for code, reward in all do
		on[code] = if Staff.off[code] then nil else reward
	end
	return on
end

local function codeBook(old: any): any
	local book = list(old) :: any
	book.off, book.uses = list(book.off), list(book.uses)
	return book
end

function Staff.used(code: string)
	later("codes", function(old)
		local book = codeBook(old)
		book.uses[code] = (book.uses[code] or 0) + 1
		return book
	end)
end

function Staff.switch(code: string, on: boolean): boolean
	local ok = Staff.edit("codes", function(old)
		local book = codeBook(old)
		book.off[code] = if on then nil else true
		return book
	end)
	if ok then
		Staff.off[code] = if on then nil else true
	end
	return ok
end

-- Solo ricevute vere, una volta sola ciascuna: lo garantisce chi chiama (Shop).
function Staff.sold(userId: number, product: string, robux: unknown)
	if not Staff.counting or type(robux) ~= "number" or not (robux > 0 and robux < 1e7) then
		return
	end
	local now = os.time()
	later("revenue", function(old)
		local money = list(old) :: any
		money.total = (tonumber(money.total) or 0) + robux
		money.days, money.items = list(money.days), list(money.items)
		local today = now // 86400
		money.days[tostring(today)] = (money.days[tostring(today)] or 0) + robux
		money.items[product] = (money.items[product] or 0) + robux
		for day in money.days do
			if (tonumber(day) or 0) < today - DAYS then
				money.days[day] = nil
			end
		end
		return money
	end)
	later(`buyer_{userId}`, function(old)
		return push(old, { at = now, product = product, robux = robux } :: Buy, BUYS)
	end)
end

-- Il messaggio di un giocatore, già filtrato. Uno ogni dieci minuti, anche cambiando server.
function Staff.note(userId: number, text: string): (boolean, string)
	local now, soon = os.time(), false
	local ok = Staff.edit("feedback", function(old)
		soon = false
		for _, note in list(old) do
			if note.id == userId and now - note.at < QUIET then
				soon = true
				return nil
			end
		end
		return push(old, { at = now, id = userId, text = text } :: Note, NOTES)
	end)
	if not ok then
		return false, "Try again in a moment"
	end
	return not soon, if soon then "One message every 10 minutes" else "Thank you! Your message was sent"
end

function Staff.start(changed: () -> ())
	task.spawn(function()
		while true do
			Staff.refresh()
			changed()
			task.wait(300 + math.random(60)) -- per chi ha perso l'avviso degli altri server
		end
	end)
	task.spawn(function()
		while true do
			task.wait(15 + math.random(10))
			Staff.flush()
		end
	end)
	game:BindToClose(Staff.flush)
end

return Staff
