--!nocheck
-- Il pannello del creatore: potenziamenti, doppioni, server aperto dopo, aiutanti, codici, messaggi dei giocatori, incassi.
local server = game.ServerScriptService.Server
local Owner, Buffs, Staff = require(server.Owner), require(server.Buffs), require(server.Staff)
local rs = game.ReplicatedStorage
local Rules, Config = require(rs.Shared.Rules), require(rs.Shared.Config)
Rules.thirteenth = function() end -- l'evento a orario regalerebbe un lancio d'oro nel mezzo della prova
local a, b = game.Players:GetPlayers()[1], game.Players:GetPlayers()[2]
local id, other = a.UserId, b.UserId
Owner.is = function(player)
	return player.UserId == id
end
Owner.filter = function(_, words)
	return words
end
local kicks = {}
Owner.kick = function(player)
	kicks[player.UserId] = true
end
headless.users = { [other] = { Name = b.Name } }
for _, player in { a, b } do
	headless.client(
		player,
		[[
		local rs = game.ReplicatedStorage
		_G.said, _G.counts, _G.vfx, _G.info = {}, 0, 0, {}
		rs.State.OnClientEvent:Connect(function(s) _G.last = s end)
		rs.Owner.OnClientEvent:Connect(function(ok, bans, action, phrase, data)
			if action == "info" then
				if data then _G.info[data.what] = data.data or false end
			else _G.ok, _G.phrase = ok, phrase end
		end)
		rs.Staff.OnClientEvent:Connect(function(kind, value)
			if kind == "say" then table.insert(_G.said, value.text .. value.role) end
			if kind == "count" then _G.counts += 1 end
			if kind == "vfx" then _G.vfx += 1 end
		end)
		rs.Feedback.OnClientEvent:Connect(function(ok, words) _G.note, _G.noteWords = ok, words end)
		rs.Settings:FireServer(50,50,false,true)
	]]
	)
end
task.wait(3)
local function send(player, ...)
	headless.client(player, "_G.ok, _G.phrase = nil, nil game.ReplicatedStorage.Owner:FireServer(...)", ...)
	task.wait(0.6)
	return headless.client(player, "return _G.ok"), headless.client(player, "return _G.phrase")
end
local function act(...)
	local ok, phrase = send(a, ...)
	assert(ok == true, `rifiutato {tostring((...))}: {tostring(phrase)}`)
end
local function bad(...)
	assert(send(a, ...) ~= true, `accettato {tostring((...))}`)
end
local function ask(player, what, ...)
	headless.client(player, "game.ReplicatedStorage.Owner:FireServer('info', nil, ...)", what, ...)
	task.wait(1.2)
	return headless.client(player, "return _G.info[...]", what)
end

-- Un giocatore qualunque non fa nulla e non riceve nulla.
local OWNERS = {
	{ "buff", nil, "luck", 2, 15 },
	{ "stopbuff", nil, "luck" },
	{ "stopbuffs" },
	{ "event", nil, "storm" },
	{ "stopevent" },
	{ "luck" },
	{ "chaos", nil, 10, 0 },
	{ "chaosstop" },
	{ "rain" },
	{ "unban", nil, "Someone" },
	{ "gravity", nil, 50 },
	{ "walk", nil, 48 },
	{ "restart", nil, "no" },
	{ "restartall" },
	{ "update" },
	{ "code", nil, "QUACK", false },
	{ "addadmin", nil, b.Name },
	{ "tpserver", nil, "Someone" },
	{ "removeadmin", nil, other },
	{ "cash", other, 1e6 },
	{ "golden", other },
	{ "force", other },
	{ "ages", other },
	{ "glasses", other },
	{ "trails", other },
	{ "pen", other },
	{ "luck", other, 900 },
	{ "throw", other },
	{ "find", other, 1, 1, 3 },
	{ "give", other, "gift_force2" },
	{ "ban", id, 1 },
	{ "unban", id },
	{ "reset", other },
	{ "wipe", other },
	{ "Fly" },
	{ "speed", nil, 64 },
	{ "info", nil, "revenue" },
	{ "info", nil, "logs" },
	{ "message", nil, "all", "both", 1, 8, true },
	{ "vfx", nil, "coins", nil, nil, nil, true },
}
local HELPERS = {
	{ "message", nil, "hello", "both", 1, 8 },
	{ "countdown", nil, "go", 5 },
	{ "vfx", nil, "coins" },
	{ "freeze", other },
	{ "unfreeze", other },
	{ "kick", other },
	{ "kick", id },
	{ "bring", id },
	{ "go", id },
}
local function call(player, list)
	return send(player, table.unpack(list, 1, 7))
end
local function untouched(who)
	local save = headless.client(b, "return _G.last")
	assert(save.cash == 0 and save.golden == Rules.newSave().golden, who)
	assert(not next(kicks) or who ~= "giocatore")
	assert(workspace.Gravity > 190 and not workspace:GetAttribute("Walk") and not workspace:GetAttribute("ServerLuck"))
	assert(not workspace:GetAttribute("OwnerEvent") and not next(Staff.off) and not b:GetAttribute("Fly"))
	for kind, value in Rules.live do
		assert(value == 1 and not workspace:GetAttribute(`Buff_{kind}`), kind)
	end
	assert(not headless.client(b, "return next(_G.info) ~= nil"), "un non creatore ha ricevuto dati")
end
for _, list in { OWNERS, HELPERS } do
	for _, one in list do
		assert(call(b, one) == nil, `un giocatore ha avuto risposta a {one[1]}`)
	end
end
untouched("giocatore")
assert(#headless.client(b, "return _G.said") == 0 and not b:GetAttribute("Admin"))

-- Un aiutante: solo ciò che è permesso, e mai contro il creatore.
act("addadmin", nil, b.Name)
task.wait(2)
assert(b:GetAttribute("Admin") and Owner.role(b) == "ADMIN", "aiutante non nominato")
for _, one in OWNERS do
	assert(call(b, one) ~= true, `un aiutante ha fatto {one[1]}`)
end
untouched("aiutante")
for _, one in { HELPERS[1], HELPERS[2], HELPERS[3], { "go", id } } do
	task.wait(1)
	assert(call(b, one) == true, `un aiutante non può fare {one[1]}`)
end
for _, one in { { "kick", id }, { "freeze", id }, { "bring", id }, { "freeze", 0 }, { "kick", 0 } } do
	task.wait(0.4)
	assert(call(b, one) ~= true, `un aiutante contro il creatore: {one[1]}`)
end
assert(not next(kicks) and headless.client(a, "return _G.said[1]") == "helloADMIN")
act("removeadmin", nil, other)
task.wait(2)
assert(not b:GetAttribute("Admin") and call(b, HELPERS[3]) == nil, "aiutante tolto ma ancora attivo")

-- Numeri sbagliati.
for _, wrong in { 1, 0, -2, 2.5, 0 / 0, math.huge, 101, "2", {}, false } do
	bad("buff", nil, "luck", wrong, 15)
	bad("buff", nil, "luck", 2, if wrong == 1 or wrong == 101 then 121 else wrong)
end
bad("buff", nil, "gems", 2, 15)
bad("buff", nil, "mark", 21, 15)
bad("buff", 0, "luck", 2, 15)
bad("buff", nil, "luck", 2, 15, nil, "yes")
bad("vfx", nil, "boom")
bad("message", nil, "x", "both", 7, 8)
bad("message", nil, "x", "both", 1, 0 / 0)
bad("countdown", nil, "x", 601)
bad("gravity", nil, 0)
bad("cash", other, 10, nil, nil, nil, true) -- i soldi non vanno mai a tutti i server
assert(not workspace:GetAttribute("Buff_luck"))

-- Avvio, sostituzione, durata, fermata.
act("buff", nil, "luck", 2, 15)
local first = Rules.readBuff(workspace:GetAttribute("Buff_luck"))
assert(Rules.live.luck == 2 and first.by == id and not first.all)
act("buff", nil, "luck", 5, 1)
assert(Rules.live.luck == 5 and Rules.readBuff(workspace:GetAttribute("Buff_luck")).ends < first.ends, "non sostituito")
act("stopbuff", nil, "luck")
assert(Rules.live.luck == 1 and not workspace:GetAttribute("Buff_luck"))

-- I soldi: il potenziamento vale solo mentre è acceso.
act("find", other, 1, 1, 3)
act("buff", nil, "cash", 100, 15)
local income = headless.client(b, "return _G.last.cash")
task.wait(3)
act("stopbuff", nil, "cash")
local rich = headless.client(b, "return _G.last.cash")
assert(rich > income, "CASH RUSH non paga")
task.wait(2)
act("golden", other)
local later = headless.client(b, "return _G.last.cash")
assert(later - rich < (rich - income) / 5, "CASH RUSH continua dopo lo stop")

-- A tutti i server: il messaggio torna indietro (doppione) e lo stesso numero due volte non fa nulla.
act("buff", nil, "size", 3, 10, nil, true)
local wide = Rules.readBuff(workspace:GetAttribute("Buff_size"))
assert(wide.all and Rules.live.size == 3)
local stale = table.clone(wide)
stale.at, stale.factor = wide.at - 5, 10
assert(
	not Buffs.apply(stale) and not Buffs.apply(table.clone(wide)) and Rules.live.size == 3,
	"messaggio vecchio o doppio"
)
local before = #headless.client(a, "return _G.said")
local data = { id = "same", kind = "say", value = { text = "twice", role = "OWNER", by = id, name = "x" } }
Buffs.receive(data)
Buffs.receive(table.clone(data))
Buffs.receive("junk")
Buffs.receive({ id = "x", kind = "buff", value = { kind = "luck", factor = 1e9 } })
task.wait(0.3)
assert(#headless.client(a, "return _G.said") == before + 1 and Rules.live.luck == 1)
act("message", nil, "global", "both", 2, 8, true)
task.wait(1)
assert(#headless.client(a, "return _G.said") == before + 2, "messaggio globale doppio")

-- Un server aperto dopo, o che ha perso il messaggio, legge ciò che è acceso.
local map = game:GetService("MemoryStoreService"):GetSortedMap("OwnerBuffs" .. Config.saves)
local now = workspace:GetServerTimeNow()
local function decide(kind, factor, at, seconds)
	map:SetAsync(
		kind,
		{ kind = kind, factor = factor, at = at, ends = at + seconds, by = id, name = "x", role = "OWNER", all = true },
		600
	)
end
decide("force", 10, now, 4)
Buffs.poll()
assert(Rules.live.force == 10, "il server nuovo non legge MemoryStore")
task.wait(5)
assert(Rules.live.force == 1 and not workspace:GetAttribute("Buff_force"), "non scade")
decide("mark", 20, workspace:GetServerTimeNow(), 600)
Buffs.poll()
act("stopbuffs", nil, nil, nil, nil, nil, true)
Buffs.poll()
for kind, value in Rules.live do
	assert(value == 1, `STOP ALL non ferma {kind}`)
end
decide("mark", 20, workspace:GetServerTimeNow() - 60, 600) -- arrivato tardi, deciso prima
Buffs.poll()
assert(Rules.live.mark == 1, "una decisione vecchia vince su STOP ALL")

-- Codici.
act("code", nil, "QUACK", false)
assert(Staff.off.QUACK and not Staff.codes({ QUACK = 3 }).QUACK)
local golden = headless.client(b, "return _G.last.golden")
headless.client(b, "game.ReplicatedStorage.Code:FireServer('QUACK')")
task.wait(1)
assert(headless.client(b, "return _G.last.golden") == golden, "un codice spento funziona")
act("code", nil, "QUACK", true)
headless.client(b, "game.ReplicatedStorage.Code:FireServer('QUACK')")
task.wait(1.5)
assert(headless.client(b, "return _G.last.golden") == golden + 3)
for _, code in ask(a, "codes") do
	assert(code.on and code.uses == (if code.code == "QUACK" then 1 else 0), "usi del codice")
end

-- Un messaggio di un giocatore ogni dieci minuti.
local function note(text)
	headless.client(b, "_G.note = nil game.ReplicatedStorage.Feedback:FireServer(...)", text)
	task.wait(1)
	return headless.client(b, "return _G.note")
end
assert(note("x") == false)
task.wait(5)
assert(note("more dinosaurs please") == true)
task.wait(5)
assert(note("again") == false, "due messaggi in dieci minuti")
local notes = ask(a, "feedback")
assert(#notes == 1 and notes[1].id == other and notes[1].text == "more dinosaurs please")

-- Incassi: contano solo gli acquisti veri, mai i regali del creatore.
Staff.counting = true
act("give", other, "gift_force2")
assert(ask(a, "revenue").total == 0)
Staff.sold(other, "golden5", 49)
Staff.sold(other, "golden5", 0 / 0)
Staff.sold(other, "golden5", -5)
local money = ask(a, "revenue")
assert(money.total == 49 and money.today == 49 and money.week == 49 and #money.items == 1)

local found = ask(a, "lookup", b.Name)
assert(found and found.id == other and found.here and #found.buys == 1 and found.finds == 1, "LOOKUP")
local perf = ask(a, "perf")
assert(perf.players == 2 and perf.uptime > 0 and perf.memory >= 0)
local logs = ask(a, "logs")
assert(#logs > 10 and #logs <= 100 and logs[1].at >= logs[#logs].at)
assert(next(ask(a, "admins")) == nil)
act("event", nil, Config.events[1].id)
act("stopevent")
local _, active = Rules.happening(workspace:GetServerTimeNow())
assert(not active)
act("gravity", nil, 50)
act("walk", nil, 32)
assert(workspace.Gravity == 50 and b.Character.Humanoid.WalkSpeed == 32)
-- WALK è la velocità di tutti: chi ne ha scelta una sua la tiene, e 16 torna a seguire il server.
local function walk(player)
	return player.Character.Humanoid.WalkSpeed
end
act("speed", nil, 64)
act("walk", nil, 24)
assert(walk(a) == 64 and walk(b) == 24, "WALK tocca la velocità personale")
act("speed", nil, 16)
assert(walk(a) == 24 and a:GetAttribute("Speed") == nil)
act("walk", nil, 16)
assert(walk(a) == 16 and walk(b) == 16)

-- UNBAN anche per ban di prima, per id o per nome. Chi è qui non è bandito.
local unbanned = {}
Owner.unban = function(who)
	table.insert(unbanned, who)
end
headless.users[555] = { Name = "OldBan" }
act("unban", 777)
act("unban", nil, "888")
act("unban", nil, "OldBan")
assert(table.concat(unbanned, " ") == "777 888 555", table.concat(unbanned, " "))
bad("unban", nil, "Nobody_Here")
bad("unban", nil, "x y")
bad("unban", nil, b.Name)
bad("unban", other)
assert(#unbanned == 3)

-- Aiutanti: tolto, non comanda più.
act("addadmin", nil, b.Name)
assert(Owner.role(b) == "ADMIN")
act("removeadmin", nil, other)
assert(Owner.role(b) == nil and next(ask(a, "admins")) == nil)

-- Il registro tiene il testo filtrato, mai quello scritto. RESTART avvisa soltanto.
Owner.filter = function()
	return "######"
end
task.wait(1.2)
act("message", nil, "bad words", "both", 1, 8)
task.wait(1.2)
act("countdown", nil, "bad words", 5)
task.wait(1.2)
act("restart", nil, "bad words")
local seen = 0
for _, entry in ask(a, "logs") do
	assert(not string.find(entry.what, "bad words"), entry.what)
	if string.find(entry.what, "######") then
		seen += 1
	end
end
assert(seen == 3, `righe filtrate: {seen}`)
local rained = headless.client(b, "return _G.vfx")
act("vfx", nil, "coins")
assert(headless.client(b, "return _G.vfx") == rained + 1)
act("rain")
assert(#workspace.Parcels:GetChildren() == 6, "pioggia a mano")

-- UPDATE e RESTART ALL: al server arriva la richiesta giusta (la chiamata vera a Roblox è in tests/update).
local asked = {}
require(server.Update).request = function(everyone)
	table.insert(asked, everyone)
	return true, "2 SERVERS"
end
act("update")
assert(headless.client(a, "return _G.phrase") == "2 SERVERS")
act("restartall")
assert(asked[1] == false and asked[2] == true)

-- I regali del pannello PLAYERS, uno per uno, ciascuno col suo effetto.
local function state()
	task.wait(0.4)
	return headless.client(b, "return _G.last")
end
act("pen", other)
assert(#state().pen > 0, "BEST PEN")
act("luck", other, 900)
assert(state().boosts.luck >= 895, "LUCK x2")
local best = `{Config.objects[#Config.objects].id}_`
local function maxed()
	for key, find in state().finds do
		if string.sub(key, 1, #best) == best and find.size == #Config.sizes and find.mark == #Config.marks then
			return true
		end
	end
	return false
end
assert(state().given.force2, "il regalo non è arrivato")
act("reset", other)
local reset = state()
assert(next(reset.finds) == nil and reset.given.force2, "RESET PROGRESS toglie i progressi, non gli acquisti")
act("find", other, 1, 1, 3)
act("wipe", other)
local clean = state()
assert(next(clean.finds) == nil and next(clean.given) == nil and clean.golden == Rules.newSave().golden, "DATA RESET")
act("throw", other)
headless.client(b, "game.ReplicatedStorage.Throw:FireServer(workspace:GetServerTimeNow())")
task.wait(1.5)
assert(maxed(), "BEST THROW")

-- TP SERVER: solo verso chi sta giocando a questo gioco in un altro server.
local FAR, went = 987654, nil
headless.users[FAR] = { Name = "FarFriend" }
Owner.travel = function(player, where)
	went = { player, where }
end
Owner.where = function()
	error("offline")
end
bad("tpserver", nil, "FarFriend")
Owner.where = function()
	return game.PlaceId + 1, "elsewhere"
end
bad("tpserver", nil, "FarFriend")
Owner.where = function()
	return game.PlaceId, "server-2"
end
bad("tpserver", nil, "no")
bad("tpserver", nil, b.Name)
bad("tpserver", other, "FarFriend")
assert(not went, "TP SERVER parte senza una destinazione")
act("tpserver", nil, "FarFriend")
assert(went and went[1] == a and went[2] == "server-2", "TP SERVER")

-- La coda delle scritture ha un limite: se Roblox tace a lungo restano le ultime.
local function uses()
	for _, code in ask(a, "codes") do
		if code.code == "QUACK" then
			return code.uses
		end
	end
end
local earlier = uses()
for _ = 1, 700 do
	Staff.used("QUACK")
end
assert(uses() == earlier + 500, "coda senza limite")

-- Un pass in regalo a chi è uscito, per nome utente.
headless.leave(b)
task.wait(2)
act("give", b.Name, "gift_vip")
assert(headless.client(a, "return _G.phrase"):find("GIFT SENT"))

-- Le letture del DataStore hanno un limite al minuto.
headless.client(
	a,
	[[
	local rs = game.ReplicatedStorage
	rs.Owner.OnClientEvent:Connect(function(_, _, action, phrase) if action == "info" and phrase then _G.slow = phrase end end)
	for _ = 1, 40 do
		rs.Owner:FireServer("info", nil, "logs")
		task.wait(0.12)
	end
]]
)
task.wait(1)
assert(headless.client(a, "return _G.slow") == "TOO MANY REQUESTS, WAIT A MINUTE", "letture senza limite")
print("pannello sul server ok")
