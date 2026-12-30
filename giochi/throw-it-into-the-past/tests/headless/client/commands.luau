--!nocheck
-- Per le prove dei tasti (commands-*): ogni tasto del pannello manda al server ciò che dice. L'effetto di ogni comando lo provano le prove del server: qui il server
-- ascolta e non esegue, così si premono tutti, BAN e DATA RESET compresi.
local kit = require("./panel")(Vector2.new(1280, 720))
local a, b, Staff, client, photo = kit.a, kit.b, kit.Staff, kit.client, kit.photo
local press, write = kit.press, kit.write
local rs = game.ReplicatedStorage
local Rules, Config, Net = require(rs.Shared.Rules), require(rs.Shared.Config), require(rs.Shared.Net)
task.wait(6)
Rules.staffMay = function(_, action)
	return action == "info"
end
local got = {}
Net.Owner.OnServerEvent:Connect(function(_, action, ...)
	if action ~= "info" then
		local words, last = { action }, 0
		for index = 1, select("#", ...) do
			if select(index, ...) ~= nil then
				last = index
			end
		end
		for index = 1, last do
			table.insert(words, tostring((select(index, ...))))
		end
		table.insert(got, table.concat(words, " "))
	end
end)
-- `want`: ciò che deve arrivare, senza i nil in coda. false: il tasto lavora solo sullo schermo.
local function sends(name, want, sure)
	local before = #got
	press(name)
	if sure then
		assert(#got == before, `{name} parte senza conferma`)
		assert(client("return Ui.window:FindFirstChild('Ask') ~= nil"), `{name} non chiede`)
		press("Confirm")
	end
	task.wait(0.2)
	if not want then
		assert(#got == before, `{name} manda {tostring(got[#got])}`)
	else
		assert(#got == before + 1 and got[#got] == want, `{name}: {tostring(got[#got])} invece di {want}`)
	end
end
press("Menu")
press("Owner")
return {
	a = a,
	b = b,
	Staff = Staff,
	client = client,
	photo = photo,
	press = press,
	write = write,
	sends = sends,
	Config = Config,
}
