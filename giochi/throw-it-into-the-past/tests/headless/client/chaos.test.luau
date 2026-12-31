--!nocheck
-- TIME CHAOS come lo vede chi gioca, con uno spettacolo di 24 secondi: conto alla rovescia, le quattro fasi nel banner in alto, i
-- titoli, i pacchi, il finale. Il centro dello schermo resta libero.
headless.viewport = Vector2.new(844, 390)
require("./ready")
local server = game.ServerScriptService.Server
local Chaos = require(server.Chaos)
local Config = require(game.ReplicatedStorage.Shared.Config)
local a, b = game.Players:GetPlayers()[1], game.Players:GetPlayers()[2]
table.insert(Config.chaos.lengths, 0.4)
table.insert(Config.chaos.waits, 0.1)

local function see(player)
	return headless.client(
		player,
		[[
		local me = game.Players.LocalPlayer
		local hud = me.PlayerGui.Hud
		local screen = workspace.CurrentCamera.ViewportSize
		local banner, title = hud.ChaosBanner, hud:FindFirstChild("ChaosTitle")
		for _, item in { banner, title } do
			if item and item.Visible then
				assert(item.AbsolutePosition.Y + item.AbsoluteSize.Y - hud.AbsolutePosition.Y < screen.Y * 0.3, item.Name .. " copre il centro")
			end
		end
		return {
			on = banner.Visible,
			phase = banner.Phase.Text,
			boost = banner:FindFirstChild("Boost", true).Text,
			more = banner:FindFirstChild("More", true).Text,
			title = title and title.Big.Text,
		}
	]]
	)
end
local function until_(test, what)
	local deadline = os.clock() + 40
	local seen = see(b)
	while not test(seen) do
		assert(os.clock() < deadline, `{what}: {seen.phase} / {tostring(seen.title)}`)
		task.wait(0.1)
		seen = see(b)
	end
	return seen
end
local function photo(name)
	headless.screenshot(b, { Path = `chaos-{name}` })
end

task.wait(4)
assert(not see(b).on)
assert(Chaos.set(0.4, 0.1, a.UserId, false))
local seen = until_(function(s)
	return s.on and string.find(s.phase, "TIME CHAOS IN") ~= nil
end, "conto alla rovescia")
photo("countdown")
for index, phase in Config.chaos.phases do
	seen = until_(function(s)
		return s.phase == phase.name and s.title == phase.name
	end, `fase {index}`)
	assert(seen.boost == `LUCK x{phase.luck}`, seen.boost)
	task.wait(0.8)
	see(a)
	photo(`phase-{index}`)
	if index == 1 then
		assert(
			headless.client(b, "local f = workspace:FindFirstChild('Parcels') return f ~= nil and #f:GetChildren() > 0"),
			"i pacchi non si vedono"
		)
		local at = workspace.Parcels:GetChildren()[1]:GetPivot()
		task.wait(2.2)
		local camera = [[local camera = workspace.CurrentCamera camera.CameraType = Enum.CameraType.Scriptable
			local at = ... camera.CFrame = CFrame.lookAt(at + Vector3.new(0, 26, 10), at)]]
		headless.client(b, camera, at.Position)
		photo("parcels")
		headless.client(b, "workspace.CurrentCamera.CameraType = Enum.CameraType.Custom")
	elseif index == #Config.chaos.phases then
		assert(seen.more == "CASH x2", seen.more)
	end
end
until_(function(s)
	return not s.on and s.title == "COMPLETE!"
end, "finale")
task.wait(1)
photo("finale")
-- Fermato prima della fine: sparisce senza festa.
task.wait(5)
assert(Chaos.set(10, 0, a.UserId, false))
until_(function(s)
	return s.on
end, "riavvio")
task.wait(5)
-- in mira, viaggio e scoperta la barra si toglie
local hudMode = "require(game.Players.LocalPlayer.PlayerScripts.Client.Hud).setMode(...)"
headless.client(b, hudMode, "show")
task.wait(0.5)
assert(not see(b).on, "la barra resta sopra il lancio")
headless.client(b, hudMode, "home")
task.wait(0.5)
assert(see(b).on, "la barra non torna")
assert(Chaos.stop(a.UserId, false))
task.wait(0.6)
seen = see(b)
assert(not seen.on and seen.title ~= "COMPLETE!", "festa dopo STOP")
print("TIME CHAOS sul client ok")
