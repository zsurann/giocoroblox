-- I premi per chi gioca sul server vero: richieste storte, doppi tocchi, raffiche; il client non sceglie né tempo né sorte.
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local Config = require(rs.Shared.Config)
local Rules = require(rs.Shared.Rules)
Rules.thirteenth = function() end
local sessions = {} -- i salvataggi veri, per spostare il tempo giocato
local tick = Rules.tickGifts
function Rules.tickGifts(save, ...)
	sessions[save] = true
	return tick(save, ...)
end
task.wait(3)
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.client(
	a,
	[[
	_G.got = {}
	local rs = game.ReplicatedStorage
	rs.State.OnClientEvent:Connect(function(save) _G.save = save end)
	rs.Gift.OnClientEvent:Connect(function(...) table.insert(_G.got, { ... }) end)
]]
)
local function send(...)
	headless.client(a, "game.ReplicatedStorage.Gift:FireServer(...)", ...)
	task.wait(0.2)
end
local function state()
	return headless.client(a, "return _G.save")
end
local function got()
	return headless.client(a, "return #_G.got")
end
for _, bad in { "nope", 5, 0 / 0, {}, string.rep("a", 4000) } do
	send(bad)
	send("play", bad)
	send("season", bad, bad)
end
send("play", 1)
send("play")
assert(got() == 0, "un regalo non ancora pronto")

send("streak")
send("streak")
assert(got() == 1 and state().golden == Config.daily.gift and state().presents.streak == 1, "premio del giorno doppio")
send("spin", 8) -- lo spicchio lo sceglie il server
send("spin")
local spin = headless.client(a, "return _G.got[2]")
assert(got() == 2 and spin[1] == "spin" and Config.gifts.wheel[spin[2]] and state().presents.spins == 0, "due giri")
assert(
	math.abs(os.time() - state().presents.wheelAt) < 30 and Rules.spins(state(), os.time()) == 0,
	"il gratis non riparte"
)

for save in sessions do -- venti minuti dopo
	save.presents.seconds = 20 * 60
end
headless.client(a, "for _ = 1, 20 do game.ReplicatedStorage.Gift:FireServer('play', 1) end")
task.wait(0.5)
assert(got() == 3 and state().presents.taken == 1, "raffica di ritiri")
send("play")
send("play")
assert(got() == 4 and #headless.client(a, "return _G.got[4]")[2] == 3 and state().presents.taken == 15)
assert(state().presents.seconds >= 20 * 60 and b.leaderstats.Finds.Value == 0)
send("quests")
assert(got() == 4, "traguardi mai raggiunti")
print("premi ok")
