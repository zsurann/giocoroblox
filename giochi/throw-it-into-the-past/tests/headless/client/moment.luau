-- Una scena da film (Moments), dopo quella d'ingresso. Alla fine camera, luce, personaggio e schermata tornano come prima.
local a = game:GetService("Players"):GetPlayers()[1]
require("./ready")
local function client(source, ...)
	return headless.client(
		a,
		"local client = game.Players.LocalPlayer.PlayerScripts.Client\nlocal root = game.Players.LocalPlayer.Character.HumanoidRootPart\nlocal gui = game.Players.LocalPlayer.PlayerGui\n"
			.. source,
		...
	)
end
local function calm(when)
	task.wait(1) -- gli avvisi a casa hanno anche loro il titolo animato
	local state = client([[
		local camera, light = workspace.CurrentCamera, game.Lighting
		local letters = 0
		for _, item in gui:GetDescendants() do
			if item.Name == "Letters" and item.Parent.Name ~= "Toast" then
				letters += 1
			end
		end
		return `{camera.CameraType.Name} {root.Anchored} {light.LensFocus.Enabled} {light.LensBlur.Enabled} {math.round(light.LensGrade.Saturation * 100)} {letters} {require(client.Hud).aiming}`
	]])
	assert(state == "Custom false false false 0 0 false", `{when}: {state}`)
end
return function(name, view, era, more) -- `more`: i secondi in più di una scena più lunga
	assert(client("return workspace.CurrentCamera.CameraType.Name") == "Scriptable", "manca la ripresa d'ingresso")
	task.wait(4)
	calm("dopo l'ingresso")
	headless.viewport = view
	task.wait(0.3)
	local Rules = require(game.ReplicatedStorage.Shared.Rules)
	local clock, night = client("return game.Lighting.ClockTime"), Rules.night(workspace:GetServerTimeNow())
	client(
		[[
		local name, era = ...
		task.spawn(require(client.Moments).play, name, "x1.5 CASH FOREVER", era)
	]],
		name,
		era
	)
	task.wait(1)
	assert(client("return workspace.CurrentCamera.CameraType.Name") == "Scriptable", `{name}: la scena non parte`)
	task.wait(0.7)
	headless.screenshot(a, { Path = `moments-{name}-inizio` })
	task.wait(1.75)
	headless.screenshot(a, { Path = `moments-{name}-lettere` })
	task.wait(0.8)
	headless.screenshot(a, { Path = `moments-{name}` })
	task.wait(2.4 + (more or 0))
	calm(name)
	local now = client("return game.Lighting.ClockTime")
	local same = Rules.night(workspace:GetServerTimeNow()) == night -- se intanto cala la notte l'ora cambia
	assert(not same or math.abs(now - clock) < 0.01, `{name}: l'ora non è tornata: {clock} → {now}`)
end
