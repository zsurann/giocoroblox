-- Partita vera con due giocatori: lanci, richieste truccate, acquisti, uscita e rientro.
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config = require(rs.Shared.Config)
local Meshes = require(rs.Shared.Meshes)

local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
assert(a and b, "servono 2 giocatori")
task.wait(3)

local function finds(player)
	return player:WaitForChild("leaderstats", 5).Finds.Value
end
local function plotOf(player)
	for _, plot in workspace.Map:GetChildren() do
		if plot:GetAttribute("Owner") == player.UserId then
			return plot
		end
	end
	error("nessun museo per " .. player.Name)
end
local function send(player, remote, ...)
	headless.client(player, `game.ReplicatedStorage.{remote}:FireServer(...)`, ...)
	task.wait(0.2)
end

local Rules = require(rs.Shared.Rules)
-- Lancia quando il cursore passa da quel punto della barra, come farebbe una persona.
local function throwAt(player, object, fraction, golden)
	while math.abs(Rules.cursor(workspace:GetServerTimeNow(), 0) - fraction) > 0.03 do
		task.wait()
	end
	send(player, "Throw", object, workspace:GetServerTimeNow(), golden)
end

assert(plotOf(a) ~= plotOf(b), "due giocatori nello stesso museo")
for _, player in { a, b } do
	assert(player.Character, player.Name .. " non è nato")
	local distance = (player.Character:GetPivot().Position - player.RespawnLocation.Position).Magnitude
	assert(distance < 12, `{player.Name} è nato lontano dal suo museo: {distance}`)
end

-- Richieste truccate: nessun effetto e nessun errore.
send(a, "Throw", "world", workspace:GetServerTimeNow()) -- oggetto non posseduto
send(a, "Throw", "nope", workspace:GetServerTimeNow())
send(a, "Throw", "lotus", "0.5")
send(a, "Throw", "lotus", 0 / 0)
send(a, "Throw", "lotus", "x", { 1 })
send(a, "BuyObject", "world")
send(a, "BuyObject", 5)
send(a, "BuyReach")
send(a, "Rebirth")
assert(finds(a) == 0 and a.leaderstats.Rebirths.Value == 0, "una richiesta truccata ha prodotto un reperto")

-- Il regalo del giorno c'è, e un lancio d'oro si paga uno solo.
headless.client(a, [[game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)]])

-- Lancio valido, poi uno troppo presto che viene ignorato.
throwAt(a, "lotus", 0.3)
assert(finds(a) == 1)
send(a, "Throw", "lotus", workspace:GetServerTimeNow())
assert(finds(a) == 1, "il tempo di attesa non è rispettato")
task.wait(Rules.show(1, true).landAt - 1) -- la rivelazione più breve
assert(next(plotOf(a).Finds:GetAttributes()) == nil, "il reperto compare prima della rivelazione")
task.wait(Rules.show(1, true, "midnight").total - Rules.show(1, true).landAt + 2)
assert(plotOf(a).Finds:GetAttribute("lotus_grandpa"), "il reperto non è nel museo")
assert(next(plotOf(b).Finds:GetAttributes()) == nil, "il reperto è finito nel museo sbagliato")
local golden = headless.client(a, "return _G.save.golden")
assert(golden == Config.daily.gift, `lanci d'oro sbagliati: {golden}`)
assert(string.find(a.leaderstats.Rarest.Value, "1 in"), "il record di rarità non c'è")
throwAt(a, "lotus", 0.9, true)
assert(finds(a) == 2 and finds(b) == 0)
assert(headless.client(a, "return _G.save.golden") == golden - 1, "il lancio d'oro non si paga")
task.wait(Rules.show(2, true, "midnight").total)
assert(headless.client(a, "return _G.save.daily.counts.throws or 2") == 2, "la missione dei lanci non conta")

-- Codici: valgono una volta, quelli finti o storti non fanno nulla, la raffica viene fermata.
local Codes = require(game:GetService("ServerScriptService").Server.Codes)
assert(not rs:FindFirstChild("Codes", true), "la lista dei codici arriva ai client")
headless.client(
	a,
	[[game.ReplicatedStorage.Code.OnClientEvent:Connect(function(won, text) _G.won, _G.text = won, text end)]]
)
local before = headless.client(a, "return _G.save.golden")
local function redeem(value)
	task.wait(1)
	send(a, "Code", value)
	return headless.client(a, "return _G.save.golden") - before
end
for _, junk in { "NOPE", "", string.rep("A", 5000), 5, 0 / 0, { "BIGBANG" }, "\255\254" } do
	assert(redeem(junk) == 0, "un codice finto ha dato un premio")
end
assert(redeem("big bang") == Codes.BIGBANG, "il codice giusto non paga")
assert(redeem("BIGBANG") == Codes.BIGBANG and headless.client(a, "return _G.won") == false, "un codice vale due volte")
send(a, "Code", "QUACK")
assert(headless.client(a, "return _G.save.golden") - before == Codes.BIGBANG, "la raffica di codici passa")

-- Classifica globale: ci finisce chi ha scoperto qualcosa, con il nome; la preferenza accetta solo vero o falso.
headless.client(a, [[game.ReplicatedStorage.Board.OnClientEvent:Connect(function(list) _G.board = list end)]])
task.wait(Config.board.every + 2)
local board = headless.client(a, "return _G.board")
assert(#board == 1 and board[1].userId == a.UserId, "in classifica deve esserci solo chi ha scoperto qualcosa")
assert(board[1].score == finds(a), `punteggio sbagliato: {board[1].score}`)
assert(headless.client(a, "return _G.save.board") == false, "la classifica non parte chiusa")
for _, junk in { "true", 1, 0 / 0, { true } } do
	send(a, "Board", junk)
end
send(a, "BuyObject", "nope") -- qualunque richiesta fa rispedire lo stato
assert(headless.client(a, "return _G.save.board") == false, "la preferenza accetta di tutto")
send(a, "Board", true)

-- Con il tempo i soldi arrivano e gli acquisti funzionano.
task.wait(40)
local state
send(a, "BuyReach")
state = headless.client(a, "return _G.save")
assert(state.reach == 1, "la gittata non è stata comprata")
local perSecond = Rules.income(state, 0)
assert(state.cash >= 0 and state.cash < perSecond * 180, `saldo strano: {state.cash} con {perSecond}/s`)

-- Morire fa rinascere nel proprio museo.
a.Character.Humanoid.Health = 0
task.wait(Players.RespawnTime + 2)
assert(a.Character and a.Character.Humanoid.Health > 0, "non rinasce")

-- Uscita e rientro: il museo resta, e paga il tempo da spento.
local id, name = a.UserId, a.Name
local plot = plotOf(a)
headless.leave(a)
task.wait(2)
assert(
	plot:GetAttribute("Owner") == nil and next(plot.Finds:GetAttributes()) == nil and plot:GetAttribute("Visit") == nil,
	"museo non liberato"
)
task.wait(120)
local again = headless.join(id, name)
task.wait(5)
assert(finds(again) == 2, "scoperte perse al rientro")
headless.client(again, [[game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)]])
send(again, "BuyObject", "nope")
assert(headless.client(again, "return _G.save.board") == true, "la classifica aperta non resta aperta al rientro")
local shown = 0
for _ in plotOf(again).Finds:GetAttributes() do
	shown += 1
end
assert(shown == 2, "reperti non rimessi al rientro")

-- Ogni reperto si costruisce, sta nel suo posto e non è enorme.
local build = require(rs.Shared.ModelBuilder).build
for key in Meshes.names do
	local model = build(key, CFrame.identity, Config.sizes[4].scale, #Config.marks)
	local size = model:GetExtentsSize()
	assert(size.X < 19 and size.Z < 19 and size.Y < 24, `{key} troppo grande: {size}`)
	model:Destroy()
end
print("partita ok")

-- Officina e capsula: le richieste storte non fanno nulla; un reperto sepolto esce dal museo e non si scava prima del tempo.
for _, junk in { "nope", 5, 0 / 0, { "lotus_grandpa" }, "" } do
	send(again, "Workshop", "fuse", junk)
	send(again, "Workshop", "bury", junk)
	send(again, "Workshop", junk, "lotus_grandpa")
end
send(again, "Workshop", "dig")
send(again, "Workshop", "fuse", "lotus_grandpa") -- una copia sola non basta
assert(finds(again) == 2 and not headless.client(again, "return _G.save.capsule"), "l'officina accetta di tutto")
send(again, "Workshop", "bury", "lotus_grandpa")
local buried = headless.client(again, "return _G.save.capsule")
assert(buried and buried.key == "lotus_grandpa" and finds(again) == 1, "il reperto non è stato sepolto")
assert(plotOf(again).Finds:GetAttribute("lotus_grandpa") == nil, "il reperto sepolto è ancora in mostra")
send(again, "Workshop", "dig")
assert(finds(again) == 1, "si scava prima del tempo")

-- I visitatori: arriva, gira, se ne va lasciando la mancia; poi il museo torna libero.
local function visit()
	return Rules.readVisit(plotOf(again):GetAttribute("Visit"))
end
local deadline = os.clock() + Config.visitor.every + 5
while not (visit() and visit().state == "walk") and os.clock() < deadline do
	task.wait(1)
end
assert(visit() and visit().state == "walk", "non arriva nessun visitatore")
while visit() and visit().state == "walk" do
	task.wait(1)
end
assert(visit().state == "bye" and visit().paid >= 0, "il visitatore non saluta")
task.wait(Config.visitor.leave + 2)
assert(visit() == nil, "il visitatore resta nel museo")
print("officina e visitatori ok")
