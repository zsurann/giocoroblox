--!nocheck
-- TIME CHAOS sul server, con uno spettacolo di 24 secondi: avvio, fasi, pacchi, chi apre un server a metà, presenza, STOP, e un
-- aiutante che ci prova.
local server = game.ServerScriptService.Server
local Owner, Buffs, Staff = require(server.Owner), require(server.Buffs), require(server.Staff)
local rs = game.ReplicatedStorage
local Rules, Config = require(rs.Shared.Rules), require(rs.Shared.Config)
local a, b = game.Players:GetPlayers()[1], game.Players:GetPlayers()[2]
Owner.is = function(player)
	return player.UserId == a.UserId
end
table.insert(Config.chaos.lengths, 0.4)
for _, player in { a, b } do
	headless.client(
		player,
		[[
		local rs = game.ReplicatedStorage
		_G.parcels, _G.notices = {}, {}
		rs.State.OnClientEvent:Connect(function(s) _G.last = s end)
		rs.Owner.OnClientEvent:Connect(function(ok, _, _, phrase) _G.ok, _G.phrase = ok, phrase end)
		rs.Staff.OnClientEvent:Connect(function(kind, value) if kind == "parcel" then table.insert(_G.parcels, value) end end)
		rs.Notice.OnClientEvent:Connect(function(text) table.insert(_G.notices, text) end)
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
local function state(player)
	return headless.client(player, "return _G.last")
end
local function parcels()
	local folder = workspace:FindFirstChild("Parcels")
	return if folder then folder:GetChildren() else {}
end
local function quiet(where)
	for kind, value in Rules.live do
		assert(value == 1, `{where}: {kind} è x{value}`)
	end
	assert(not workspace:GetAttribute("Chaos"), where)
end
local function wait_(test, seconds, what)
	local deadline = os.clock() + seconds
	while not test() do
		assert(os.clock() < deadline, what)
		task.wait(0.1)
	end
end

-- Un giocatore e un aiutante: né TIME CHAOS né la pioggia.
local function refused(player)
	for _, one in { { "chaos", nil, 10, 0 }, { "chaosstop" }, { "rain" } } do
		assert(send(player, table.unpack(one, 1, 4)) ~= true, `accettato {one[1]}`)
		task.wait(0.5)
	end
	quiet("rifiutato")
	assert(#parcels() == 0)
end
refused(b)
Staff.admins[tostring(b.UserId)] = b.Name
assert(Owner.role(b) == "ADMIN")
refused(b)
Staff.admins[tostring(b.UserId)] = nil

-- Conto alla rovescia, doppio avvio, STOP prima di cominciare.
for _, wrong in { { 11, 0 }, { 10, 3 }, { "10", 0 } } do
	assert(send(a, "chaos", nil, wrong[1], wrong[2]) ~= true, "durata o attesa sbagliata")
end
-- decide l'interruttore: su THIS SERVER niente scritto per gli altri, su ALL SERVERS sì
local map = game:GetService("MemoryStoreService"):GetSortedMap("OwnerBuffs" .. Config.saves)
local function everywhere(action, a_, b_)
	local ok, phrase = send(a, action, nil, a_, b_, nil, nil, true)
	assert(ok == true, `rifiutato {action}: {tostring(phrase)}`)
	return phrase
end
assert(everywhere("chaos", 10, 5) == "TIME CHAOS IN 5 MIN ON ALL SERVERS" and map:GetAsync("chaos"), "non va a tutti")
everywhere("chaosstop")
task.wait(0.5)
map:RemoveAsync("chaos")
act("chaos", nil, 10, 5)
assert(map:GetAsync("chaos") == nil, "solo qui, ma scritto per tutti")
assert(workspace:GetAttribute("Chaos") and Rules.live.luck == 1)
assert(send(a, "chaos", nil, 10, 0) ~= true, "due spettacoli insieme")
act("chaosstop")
task.wait(0.5)
quiet("fermato nel conto")
assert(send(a, "chaosstop") ~= true)

-- Lo spettacolo vero: 24 secondi, quattro fasi di 6.
local before = state(b)
act("chaos", nil, 0.4, 0)
local start = tonumber(string.match(workspace:GetAttribute("Chaos"), "^[%d.]+"))
local function at(seconds)
	wait_(function()
		return workspace:GetServerTimeNow() >= start + seconds
	end, 40, "orologio")
end
assert(Rules.live.luck == 3 and Rules.live.cash == 1 and #parcels() == 6, "fase 1")
act("buff", nil, "luck", 2, 1)
assert(Rules.live.luck == 6, "potenziamento e spettacolo si moltiplicano")
act("stopbuff", nil, "luck")
assert(Rules.live.luck == 3, "STOP del potenziamento non ferma lo spettacolo")

-- I pacchi: solo da vicino, dopo che sono atterrati, ognuno una volta e al massimo tre a testa per ondata.
assert(#headless.client(b, "return _G.parcels") == 0, "preso in volo o da lontano")
at(3)
local root = b.Character.HumanoidRootPart
local taken = 0
for _, parcel in parcels() do
	b.Character:PivotTo(parcel:GetPivot() + Vector3.new(0, 3, 0))
	task.wait(0.45)
	taken = #headless.client(b, "return _G.parcels")
end
local ofA = #headless.client(a, "return _G.parcels")
assert(taken >= 1 and taken <= 3, `presi {taken}`)
assert(#parcels() == 6 - taken - ofA, "un pacco preso resta")
assert(state(b).cash > before.cash, "il pacco non paga")

at(6.5)
assert(Rules.live.luck == 5 and Rules.live.mark == 3 and Rules.live.size == 1, "fase 2")
at(12.5)
assert(Rules.live.size == 3 and Rules.live.mark == 1, "fase 3")
assert(Rules.guardianAt(workspace:GetServerTimeNow()) == "here", "il Guardiano dei giganti")
at(18.5)
assert(Rules.live.luck == 10 and Rules.live.cash == 2, "fase 4")
assert(Rules.eventAt(workspace:GetServerTimeNow()).id == "crack", "la crepa del finale")

-- Alla fine il premio di presenza, una volta.
local golden = { state(a).golden, state(b).golden }
at(25)
wait_(function()
	return not workspace:GetAttribute("Chaos")
end, 5, "non finisce")
task.wait(1)
quiet("finito")
local left = Rules.eventAt(workspace:GetServerTimeNow())
assert(#parcels() == 0 and not (left and left.id == "crack"), "alla fine restano pacchi o crepa")
for index, player in { a, b } do
	local save = state(player)
	assert(save.souvenirs.trail_chaos, "manca la scia")
	assert(save.golden >= golden[index] + Config.chaos.golden, "mancano i lanci d'oro")
	assert(save.chaos.paid and save.chaos.seconds >= 14, `presenza {save.chaos.seconds}`)
	assert(
		table.find(
			headless.client(player, "return _G.notices"),
			`TIME CHAOS SURVIVED! +{Config.chaos.golden} GOLDEN THROWS AND THE CHAOS TRAIL`
		)
	)
end

-- Un server aperto a metà legge la riga ed è alla stessa fase; STOP toglie tutto e non premia.
for _, parcel in parcels() do
	parcel:Destroy()
end
local now = workspace:GetServerTimeNow()
map:SetAsync("chaos", { at = now, start = now - 13, duration = 24, by = a.UserId }, 600)
Buffs.poll()
task.wait(0.5)
assert(Rules.live.luck == 5 and Rules.live.size == 3, "il server nuovo non è alla fase 3")
golden = state(b).golden
local rain = select(2, send(a, "rain"))
assert(rain == "PARCEL RAIN STARTED ON THIS SERVER" and #parcels() > 0, "pioggia a mano")
everywhere("chaosstop")
task.wait(0.8)
quiet("STOP")
assert(#parcels() == 0 and Rules.guardianAt(workspace:GetServerTimeNow()) ~= "here", "STOP lascia pacchi o Guardiano")
assert(map:GetAsync("chaos").stopped, "i server nuovi non sanno dello STOP")
Buffs.poll()
task.wait(0.5)
quiet("riletto dopo STOP")
assert(state(b).golden == golden, "premio dopo STOP")

-- Anche gli eventi arrivano a chi apre dopo, e rileggerli non ricomincia l'impresa.
act("event", nil, "guardian", nil, nil, nil, true)
local saved = map:GetAsync("event")
assert(saved and saved.id == "guardian", "evento non scritto")
workspace:SetAttribute("Guardian", 0.5)
Buffs.poll()
task.wait(0.3)
assert(workspace:GetAttribute("Guardian") == 0.5, "la rilettura azzera l'impresa")
now = workspace:GetServerTimeNow()
map:SetAsync("event", { id = "echo", at = now }, 600)
Buffs.poll()
task.wait(0.3)
assert(Rules.eventAt(workspace:GetServerTimeNow()).id == "echo", "il server nuovo non ha l'evento")
assert(workspace:GetAttribute("OwnerEvent") == `echo,{now}`)
act("stopevent", nil, nil, nil, nil, nil, true)
assert(map:GetAsync("event").id == "stop")
print("TIME CHAOS sul server ok")
