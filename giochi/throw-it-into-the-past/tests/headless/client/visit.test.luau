-- Le epoche a piedi: si entra dal Portale, si atterra, si raccolgono le cinque schegge, si torna a casa.
-- Il server accetta solo schegge vere, di un'epoca aperta, da chi ci sta accanto.
for index = 2, 4 do -- lanci tutti NORMAL: i tempi sono sempre gli stessi
	require(game.ReplicatedStorage.Shared.Config).orb.levels[index].weight = 1e-9
end
local rs = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local a = Players:GetPlayers()[1]
headless.viewport = Vector2.new(844, 390)
require("./ready")
task.wait(2)
local HEAD = [[
	local Client = game.Players.LocalPlayer.PlayerScripts.Client
	local Visit, Hud = require(Client.Visit), require(Client.Hud)
	local Lands, Rules = require(game.ReplicatedStorage.Shared.Lands), require(game.ReplicatedStorage.Shared.Rules)
	local Net = require(game.ReplicatedStorage.Shared.Net)
	local character = game.Players.LocalPlayer.Character
]]
local function client(code)
	return headless.client(a, HEAD .. code)
end
local function shot(name)
	headless.screenshot(a, { Path = name })
end
local function until_(seconds, code)
	for _ = 1, seconds * 2 do
		if client(code) then
			return true
		end
		task.wait(0.5)
	end
	return false
end

-- un lancio vero, per avere un reperto: solo la sua epoca si apre
client([[Net.Throw:FireServer(workspace:GetServerTimeNow(), false)]])
assert(until_(40, [[return Hud.atHome() and Visit.save ~= nil and next(Visit.save.finds) ~= nil]]), "nessun reperto")
local era = client([[
	for index in require(game.ReplicatedStorage.Shared.Config).eras do
		if Rules.landOpen(Visit.save, index) then return index end
	end
]])
client([[Visit.open()]])
task.wait(1)
shot("50-viaggi")
client([[require(Client.Ui).back()]])
task.wait(0.5)
-- da casa nessuna scheggia, nemmeno con dati storti
for _, bad in { `{era}, 1`, `99, 1`, `{era}, 9`, '"1", {}', `0/0, 0/0`, `{era}, 1.5` } do
	client(`Net.Shard:FireServer({bad})`)
	task.wait(0.15)
end
client(`task.spawn(Visit.go, {era % 9 + 1})`) -- chiusa: non si parte
task.wait(0.5)
assert(client([[return Hud.atHome() and next(Visit.save.shards) == nil]]), "epoca chiusa o scheggia da lontano")

-- il viaggio è lo stesso dei lanci, già provato altrove: qui si salta, perché nel simulatore è lentissimo
client(
	`local Effects = require(Client.Effects) local animate = Effects.animate Effects.animate = function(seconds, frame) frame(0, 0) frame(1, seconds) end require(Client.Trip).run = function() end Visit.go({era}) Effects.animate = animate`
)
assert(until_(30, `return Visit.at == {era}`), "mai arrivati")
task.wait(1.2)
shot("53-arrivo")
assert(until_(12, [[return workspace.CurrentCamera.CameraType == Enum.CameraType.Custom]]), "la camera non torna")
task.wait(1)
shot("54-isola")
assert(
	client([[return not Hud.atHome() and Client.Parent.Parent.PlayerGui.Hud.Visit.Leave.Visible]]),
	"manca il tasto HOME"
)
local floor = client([[return (Lands.center(Visit.at):PointToObjectSpace(character:GetPivot().Position)).Y]])
assert(floor > 1 and floor < 6, `non si sta in piedi: {floor}`)

for index = 1, 5 do
	client(`character:PivotTo(CFrame.new(Lands.shard(Visit.at, {index}) + Vector3.new(0, 2, 0)))`)
	assert(until_(8, `return Rules.hasShard(Visit.save, Visit.at, {index})`), `scheggia {index} non presa`)
	if index == 1 then
		shot("55-cima")
	end
end
local after = client([[return { golden = Visit.save.golden, shards = Visit.save.lifetime.shards }]])
assert(after.shards == 5, `schegge {after.shards}`)
shot("56-cinque")
-- caduti nel vuoto si torna all'arrivo
client([[character:PivotTo(Lands.center(Visit.at) * CFrame.new(300, -90, 0))]])
task.wait(0.6)
assert(
	client([[return (character:GetPivot().Position - (Lands.center(Visit.at) * Lands.ARRIVE).Position).Magnitude < 20]]),
	"perso nel vuoto"
)
-- la molla lancia fino alla scheggia
client([[character:PivotTo(Lands.center(Visit.at) * Lands.spring(Visit.at) * CFrame.new(0, 3, 0))]])
assert(
	until_(6, [[return Lands.center(Visit.at):PointToObjectSpace(character:GetPivot().Position).Y > 12]]),
	"la molla non lancia"
)
task.wait(1)
client([[task.spawn(Visit.leave)]])
assert(until_(8, [[return Hud.atHome() and Visit.at == nil]]), "non si torna")
task.wait(0.8)
shot("57-casa")
local pal = a:GetAttribute("Pal") -- la quinta scheggia porta il compagno dell'epoca, che segue subito
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local mine
for _, info in Config.pals do
	if info.era == Config.eras[era].id then
		mine = info.id
	end
end
assert(pal == `{mine},1`, `compagno {pal}, non {mine}`)
assert(
	client([[
	local look = "pal_" .. game.Players.LocalPlayer:GetAttribute("Pal"):split(",")[1]
	for _, model in workspace:GetChildren() do
		if model:GetAttribute("Look") == look then
			return (model:GetPivot().Position - character:GetPivot().Position).Magnitude < 12
		end
	end
]]),
	"il compagno non segue"
)
assert(
	client([[return character:GetPivot().Position.Y < 20 and workspace:FindFirstChild("Land") == nil]]),
	"resti dell'isola"
)
print("visita ok", era, after.golden)
