-- Il Treno del Tempo: si sale, si gira attorno alla mappa seduti, si scende alla stazione. In due, due posti diversi.
local Players = game:GetService("Players")
local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
headless.viewport = Vector2.new(844, 390)
require("./ready")
task.wait(2)
local HEAD = [[
	local Client = game.Players.LocalPlayer.PlayerScripts.Client
	local Train, Hud = require(Client.Train), require(Client.Hud)
	local character = game.Players.LocalPlayer.Character
]]
local function client(who, code)
	return headless.client(who, HEAD .. code)
end
local place = [[return character:GetPivot().Position]]
client(
	a,
	[[
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	local at = CFrame.Angles(0, math.pi / 6, 0)
	workspace.CurrentCamera.CFrame = CFrame.lookAt((at * CFrame.new(46, 34, 236)).Position, (at * CFrame.new(0, 12, 306)).Position)
]]
)
task.wait(0.3)
headless.screenshot(a, { Path = "60-stazione" })
client(
	a,
	[[
	workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(0, 90, 150), Vector3.new(0, 110, -400))
]]
)
task.wait(0.3)
headless.screenshot(a, { Path = "61-giganti" })
while (workspace:GetServerTimeNow() % 64) < 10 or (workspace:GetServerTimeNow() % 64) > 58 do -- non durante la fermata
	task.wait(0.5)
end
client(a, [[Train.ride()]])
task.wait(0.3)
client(b, [[Train.ride()]])
task.wait(0.4)
assert(client(a, [[return Train.riding and not Hud.atHome() and character.Humanoid.Sit]]), "non si è seduti")
local first, second = client(a, place), client(b, place)
assert((first - second).Magnitude > 3, "due nello stesso posto")
headless.screenshot(a, { Path = "62-a-bordo" })
client(b, [[character:BreakJoints()]]) -- chi rinasce non resta sul treno
task.wait(1.2) -- a bordo ogni secondo costa mezzo minuto di simulatore: basta vedere che il treno va
local later = client(a, place)
assert((later - first).Magnitude > 15, `il treno è fermo: {(later - first).Magnitude}`)
local flat = Vector3.new(later.X, 0, later.Z).Magnitude
assert(flat > 290 and flat < 330 and later.Y > 10, `fuori dalla ferrovia: {later}`)
headless.screenshot(a, { Path = "63-corsa" })
client(a, [[Train.leave()]])
task.wait(0.8)
assert(client(a, [[return not Train.riding and Hud.atHome() and not character.Humanoid.Sit]]), "non si scende")
local down = client(a, place)
assert((down - (CFrame.Angles(0, math.pi / 6, 0) * CFrame.new(0, 13, 300)).Position).Magnitude < 8, `sceso in {down}`)
task.wait(7)
assert(client(b, [[return not Train.riding]]), "rinato, ma ancora a bordo")
print("treno ok")
