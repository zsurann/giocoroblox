-- La schermata di caricamento: sale senza mai tornare indietro, sparisce solo a 100% e lascia il gioco pronto.
local a = game:GetService("Players"):GetPlayers()[1]
local LOOK = [[
	local gui = game.Players.LocalPlayer.PlayerGui:FindFirstChild("Loading")
	if not gui then return nil end
	for _, item in gui:GetDescendants() do
		if item:IsA("TextLabel") and string.match(item.Text, "^%d+%%$") then
			return tonumber((string.gsub(item.Text, "%%", ""))), game.Players.LocalPlayer:GetAttribute("Loaded") == true
		end
	end
]]
local last, seen, shots = 0, 0, 0
for _ = 1, 600 do
	local now, loaded = headless.client(a, LOOK)
	if not now then
		if seen > 0 then
			break
		end
	else
		assert(now >= last, `la percentuale torna indietro: {last} -> {now}`)
		assert(not loaded or now == 100, `si entra al {now}%`)
		seen += 1
		if now >= shots * 33 and shots < 4 then
			headless.screenshot(a, { Path = `01-caricamento-{shots}` })
			shots += 1
		end
		last = now
	end
	task.wait()
end
assert(seen > 0 and last == 100, `caricamento finito al {last}% dopo {seen} fotogrammi`)
print(`caricamento: {seen} fotogrammi`)
task.wait(1)
assert(headless.client(a, [[return game.Players.LocalPlayer.PlayerGui:FindFirstChild("Loading") == nil]]))
headless.screenshot(a, { Path = "01-pronto" })
