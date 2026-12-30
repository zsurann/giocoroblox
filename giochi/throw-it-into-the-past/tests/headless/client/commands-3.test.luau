--!nocheck
-- WORLD, ADMINS, CODES e LOOKUP.
local kit = require("./commands")
local b = kit.b
local Staff = kit.Staff
local client = kit.client
local photo = kit.photo
local press = kit.press
local write = kit.write
local sends = kit.sends
local other = b.UserId
press("WORLD")
for _, value in { 196.2, 100, 50, 25 } do
	sends(`Gravity{value}`, `gravity nil {value}`)
end
for _, value in { 16, 24, 32, 48 } do
	sends(`Walk{value}`, `walk nil {value}`)
end
write("restart", "Soon")
sends("Notice", "restart nil Soon")
sends("UpdateServers", "update", true)
sends("RestartAll", "restartall", true)
for _, id in { "Fly", "Invisible", "NoAura", "NoHalo" } do
	sends(id, id)
end
for _, value in { 16, 32, 64 } do
	sends(`Speed{value}`, `speed nil {value}`)
end
for _, value in { 7, 16, 32 } do
	sends(`Jump{value}`, `jump nil {value}`)
end
photo("world")

Staff.admins[tostring(other)] = b.Name
press("ADMINS")
task.wait(1.5)
write("admin", "Friend_1")
sends("AddAdmin", "addadmin nil Friend_1", true)
sends(`Remove{other}`, `removeadmin nil {other}`, true)
Staff.admins[tostring(other)] = nil
press("CODES")
task.wait(2.5)
sends("CodeQUACK", "code nil QUACK false")
press("LOOKUP")
write("lookup", b.Name)
press("Search")
task.wait(1.5)
assert(
	client(
		"local w = '' for _, t in Ui.window.Page:GetDescendants() do if t:IsA('TextLabel') then w ..= t.Text .. '|' end end return w"
	):find("PLAYING HERE NOW"),
	"LOOKUP non mostra"
)
print("comandi del pannello 3 ok")
