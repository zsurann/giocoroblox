-- Partita vera con due giocatori: lanci, richieste truccate, acquisti, uscita e rientro.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config = require(rs.Shared.Config)
local Meshes = require(rs.Shared.Meshes)

-- La Tredicesima Ora, se capita durante la prova, regala un lancio d'oro a chi ha il recinto vuoto.
require(game.ReplicatedStorage.Shared.Rules).thirteenth = function() end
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
-- Qui si provano copie e recinto: il sorteggio dà sempre il Lotus (la stessa lista, con un peso che schiaccia gli altri).
local outcomes = Rules.treasureOutcomes
function Rules.treasureOutcomes(luck)
	local list = outcomes(luck)
	list[1].weight = 1e12
	return list
end
-- Lancia quando il cursore passa da quel punto della barra, come farebbe una persona.
local function throwAt(player, fraction, golden)
	while math.abs(Rules.cursor(workspace:GetServerTimeNow()) - fraction) > 0.03 do
		task.wait()
	end
	send(player, "Throw", workspace:GetServerTimeNow(), golden)
end

assert(plotOf(a) ~= plotOf(b), "due giocatori nello stesso museo")
for _, player in { a, b } do
	assert(player.Character, player.Name .. " non è nato")
	local distance = (player.Character:GetPivot().Position - player.RespawnLocation.Position).Magnitude
	assert(distance < 12, `{player.Name} è nato lontano dal suo museo: {distance}`)
end

-- Richieste truccate: nessun effetto e nessun errore.
send(a, "Throw", "0.5")
send(a, "Throw", 0 / 0)
send(a, "Throw", "x", { 1 })
assert(not rs:FindFirstChild("BuyBag", true), "la rete non si compra più")
send(a, "BuyHourglass")
send(a, "BuyTrail", "berry")
send(a, "BuyTrail", 0 / 0)
send(a, "Train", { "start" })
send(a, "Train", "grain")
assert(a:GetAttribute("Flip") == nil, "una richiesta truccata fa partire la Clessidra")
send(a, "Rebirth")
assert(finds(a) == 0 and a.leaderstats.Rebirths.Value == 0, "una richiesta truccata ha prodotto un reperto")

-- Il regalo del giorno c'è, e un lancio d'oro si paga uno solo.
headless.client(a, [[game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)]])

-- Lancio valido, poi uno troppo presto che viene ignorato.
local function caught(player) -- ciò che sa chi ha lanciato
	return headless.client(player, "local count = 0 for _ in _G.save.finds do count += 1 end return count")
end
throwAt(a, 0.3)
assert(caught(a) == 1 and finds(a) == 0, "la classifica svela la creatura prima della rivelazione")
send(a, "Throw", workspace:GetServerTimeNow())
assert(caught(a) == 1, "il tempo di attesa non è rispettato")
task.wait(Rules.show(1, true).landAt - 1) -- la rivelazione più breve
assert(next(plotOf(a).Finds:GetAttributes()) == nil, "il reperto compare prima della rivelazione")
task.wait(Rules.show(1, true, "midnight").total - Rules.show(1, true).landAt + 2)
assert(plotOf(a).Finds:GetAttribute("lotus_space"), "il reperto non è nel museo")
assert(next(plotOf(b).Finds:GetAttributes()) == nil, "il reperto è finito nel museo sbagliato")
assert(
	headless.client(a, "return _G.save.next == nil and _G.save.bag == nil"),
	"nello stato restano campi della vecchia rete"
)
send(a, "Gift", "streak")
local golden = headless.client(a, "return _G.save.golden")
assert(golden == Config.daily.gift, `lanci d'oro sbagliati: {golden}`)
assert(string.find(a.leaderstats.Rarest.Value, "1 in"), "il record di rarità non c'è")
throwAt(a, 0.9, true)
assert(finds(a) == 1 and finds(b) == 0)
assert(headless.client(a, "return _G.save.golden") == golden - 1, "il lancio d'oro non si paga")
task.wait(Rules.show(2, true, "midnight").total)
assert(headless.client(a, "return _G.save.finds.lotus_space.copies") >= 2, "la copia non conta")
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

-- Classifica globale: ci finisce chi ha scoperto qualcosa, con il nome.
headless.client(a, [[game.ReplicatedStorage.Board.OnClientEvent:Connect(function(kind, list) _G[kind] = list end)]])
task.wait(Config.board.every + 2)
local board = headless.client(a, "return _G.global")
assert(#board == 1 and board[1].userId == a.UserId, "in classifica deve esserci solo chi ha scoperto qualcosa")
assert(board[1].score == finds(a), `punteggio sbagliato: {board[1].score}`)

-- Il recinto: la creatura nata dal primo lancio c'è già; si toglie, si rimette, e le richieste storte non fanno nulla.
local function pen(player)
	return plotOf(player).Pen:GetAttribute("Keys")
end
assert(pen(a) == "lotus_space", `nel recinto: {pen(a)}`)
for _, junk in { "nope", 5, 0 / 0, { 1 }, "world_castle", string.rep("a", 4000) } do
	send(a, "Pen", junk)
	send(a, "Pen", "equip", junk)
	send(b, "Pen", "sell", junk)
end
assert(pen(a) == "lotus_space" and pen(b) == "", "una richiesta storta cambia il recinto")
send(b, "Pen", "slot") -- senza soldi
assert(headless.client(a, "return _G.save.slots") == Config.pen.free, "un posto regalato")
send(a, "Pen", "equip", "lotus_space")
assert(pen(a) == "", "la creatura non esce")
send(a, "Pen", "best")
assert(pen(a) == "lotus_space", "EQUIP BEST non la rimette")
local copies = headless.client(a, "return _G.save.finds.lotus_space.copies")
local purse = headless.client(a, "return _G.save.cash")
send(a, "Pen", "sell") -- chi è nel recinto non si tocca, a meno di chiederlo
assert(headless.client(a, "return _G.save.finds.lotus_space.copies") == copies, "sono spariti doppioni del recinto")
send(a, "Pen", "sell", "lotus_space")
assert(headless.client(a, "return _G.save.finds.lotus_space.copies") == 1 and copies > 1, "i doppioni restano")
local sold = headless.client(a, "return _G.save.cash") - purse
assert(sold > 0, "i doppioni non pagano")

-- Con il tempo i soldi arrivano e gli acquisti funzionano.
task.wait(40)
local state
state = headless.client(a, "return _G.save")
local cash = state.cash
Config.hourglasses[2].price = 1
send(a, "BuyHourglass")
state = headless.client(a, "return _G.save")
assert(state.hourglass == 2, "la Clessidra non è stata comprata")

-- La Clessidra: un giro ogni due secondi, il granello d'oro accende la frenesia una volta sola.
headless.client(
	a,
	[[
	_G.grains, _G.flips, _G.rush = 0, 0, 0
	game.ReplicatedStorage.Train.OnClientEvent:Connect(function(news)
		_G.flips += if news.gained > 0 then 1 else 0
		_G.grains += if news.grain then 1 else 0
		_G.rush = news.rush
	end)
]]
)
local force = state.force
send(a, "Train", "start")
send(a, "Train", "start") -- due volte non raddoppia
send(a, "Train", "grain") -- non c'è ancora
task.wait(Config.training.flip * 2 + 0.6)
assert(a:GetAttribute("Flip") == "2,2,0", `Flip: {a:GetAttribute("Flip")}`)
send(a, "Train", "stop")
state = headless.client(a, "return _G.save")
assert(state.force == force + 2 * Rules.sand(state), `forza: {state.force}`)
assert(a:GetAttribute("Flip") == nil and headless.client(a, "return _G.flips") == 2, "i giri non tornano")
send(a, "Train", "start")
task.wait(Config.training.grain.first + 0.3)
assert(headless.client(a, "return _G.grains") == 1, "il granello d'oro non compare")
send(a, "Train", "grain")
send(a, "Train", "grain")
task.wait(0.5)
assert(string.sub(a:GetAttribute("Flip"), -2) == ",1", "la frenesia non parte")
task.wait(Config.training.rush.seconds + 1)
assert(string.sub(a:GetAttribute("Flip"), -2) == ",0", "la frenesia non finisce")
throwAt(a, 0.3) -- lanciare ferma l'allenamento
assert(a:GetAttribute("Flip") == nil, "si lancia allenandosi")
state = headless.client(a, "return _G.save")
local perSecond = Rules.income(state, 0) -- in tre minuti può passare anche un visitatore, col suo regalo
assert(
	state.cash >= 0 and state.cash < perSecond * (180 + Config.visitor.gift) + sold,
	`saldo strano: {state.cash} con {perSecond}/s`
)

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
assert(finds(again) == 1, "scoperte perse al rientro")
headless.client(again, [[game.ReplicatedStorage.State.OnClientEvent:Connect(function(save) _G.save = save end)]])
send(again, "BuyTrail", "nope")
local shown = 0
for _ in plotOf(again).Finds:GetAttributes() do
	shown += 1
end
assert(shown == 1, "reperti non rimessi al rientro")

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
for _, junk in { "nope", 5, 0 / 0, { "lotus_space" }, "" } do
	send(again, "Workshop", "fuse", junk)
	send(again, "Workshop", "bury", junk)
	send(again, "Workshop", junk, "lotus_space")
end
send(again, "Workshop", "dig")
send(again, "Workshop", "fuse", "lotus_space") -- una copia sola non basta
assert(finds(again) == 1 and not headless.client(again, "return _G.save.capsule"), "l'officina accetta di tutto")
send(again, "Workshop", "bury", "lotus_space")
local buried = headless.client(again, "return _G.save.capsule")
assert(buried and buried.key == "lotus_space" and finds(again) == 0, "il reperto non è stato sepolto")
assert(plotOf(again).Finds:GetAttribute("lotus_space") == nil, "il reperto sepolto è ancora in mostra")
send(again, "Workshop", "dig")
assert(finds(again) == 0, "si scava prima del tempo")
throwAt(again, 0.3) -- in un museo vuoto non viene nessuno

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
