--!nocheck
-- Ciò che vedono tutti quando chi comanda usa il pannello: striscione, fascio in piazza, icona, FEEDBACK; e il pannello di un aiutante.
local kit = require("./panel")(Vector2.new(1280, 720))
local a, b, Staff, client, photo = kit.a, kit.b, kit.Staff, kit.client, kit.photo
local press, write, status, check, faults = kit.press, kit.write, kit.status, kit.check, kit.faults
task.wait(6)

-- Un messaggio a tutti i server: riga in alto sopra il pannello, a chi manda e agli altri.
press("Menu")
press("Owner")
press("BUFFS")
press("Start_luck")
press("Scope")
press("MESSAGES")
write("message", "Anybody here?")
press("Send")
task.wait(1)
assert(status() == "MESSAGE SENT TO ALL SERVERS", status())
task.wait(6.5) -- prima finisce la riga del potenziamento: una alla volta
photo("banner")
local seen = headless.client(
	b,
	[[
	local banner = game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild("StaffBanner")
	return banner and banner.Words.Text .. (banner.AbsolutePosition.Y + banner.AbsoluteSize.Y < workspace.CurrentCamera.ViewportSize.Y * 0.2 and "" or "BASSO")
]]
)
assert(
	seen and string.find(seen, "Anybody here") and string.find(seen, "%[OWNER%]") and not string.find(seen, "BASSO"),
	tostring(seen)
)
press("BUFFS")
write("x_cash", "50")
press("Start_cash")
assert(string.find(client("return Ui.window.Ask.Question.Text"), "x50.*ALL SERVERS"), "niente conferma oltre x10")
press("Confirm")
task.wait(0.6)
photo("buffs-all")
press("Close")
task.wait(9)
-- Fascio in piazza e icona col tempo; toccandola si va lì.
local beams = headless.client(
	b,
	[[
	local hud = game.Players.LocalPlayer.PlayerGui.Hud
	local icon = hud:FindFirstChild("Buff", true)
	return workspace:FindFirstChild("Beam_cash") ~= nil and workspace:FindFirstChild("Beam_luck") ~= nil and icon.Visible
]]
)
assert(beams, "fascio o icona mancanti")
photo("hud")
local from = a.Character:GetPivot().Position
press("Buff")
task.wait(0.8)
assert(
	(client("return game.Players.LocalPlayer.Character:GetPivot().Position") - from).Magnitude > 5,
	"l'icona non porta al fascio"
)
photo("beam")
press("Menu")
press("Owner")
press("BUFFS")
press("StopAll")
task.wait(0.8)
assert(
	headless.client(
		b,
		"return workspace:FindFirstChild('Beam_cash') == nil and workspace:FindFirstChild('Beam_luck') == nil and not game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild('Buff', true).Visible"
	)
)
press("Close")
task.wait(0.4)
client("require(game.Players.LocalPlayer.PlayerScripts.Client.Buffs).feedback()")
task.wait(0.5)
check("feedback")
write("Message", "I love it")
photo("feedback")
press("Send")
task.wait(1)
assert(#faults == 0, table.concat(faults, "\n"))
assert(client("return Ui.window:FindFirstChild('Message', true).Text") == "", "messaggio non partito")
press("Close")
task.wait(0.4)

-- Un aiutante: tre schede, e il raggio non si cambia.
assert(Staff.appoint(b.UserId, b.Name))
b:SetAttribute("Admin", true)
task.wait(0.3)
local helper = headless.client(
	b,
	[[
	local client = game.Players.LocalPlayer.PlayerScripts.Client
	local Ui = require(client.Ui)
	require(client.OwnerPanel).open()
	task.wait(0.4)
	local names = {}
	for _, item in Ui.window.Tabs:GetChildren() do
		if item:IsA("TextButton") then table.insert(names, item.Name) end
	end
	table.sort(names)
	return table.concat(names, " ") .. " " .. Ui.window.Head:FindFirstChildOfClass("TextLabel").Text
]]
)
assert(helper == "MESSAGES PLAYERS VFX ADMIN PANEL", helper)
headless.screenshot(b, { Path = "panel-admin" })
print("pannello sul client ok")
