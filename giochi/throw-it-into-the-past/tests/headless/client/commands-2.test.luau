--!nocheck
-- PLAYERS ed ECONOMY.
local kit = require("./commands")
local b = kit.b
local photo = kit.photo
local press = kit.press
local write = kit.write
local sends = kit.sends
local Config = kit.Config
local other = b.UserId
press("PLAYERS")
press(`Player{other}`)
for _, action in { "go", "bring", "freeze", "unfreeze" } do
	sends(action, `{action} {other}`)
end
sends("kick", `kick {other}`, true)
for _, days in { 1, 7, -1 } do
	sends(`ban{days}`, `ban {other} {days}`, true)
end
sends("reset", `reset {other}`, true)
sends("wipe", `wipe {other}`, true)
write("join", "Friend_1")
sends("TpServer", "tpserver nil Friend_1")
for _, action in { "ages", "glasses", "trails", "pen", "throw" } do
	sends(action, `{action} {other}`)
end
for _, seconds in { 900, 3600, 14400 } do
	sends(`luck{seconds}`, `luck {other} {seconds}`)
end
local goods = {}
for _, product in Config.products do
	if not product.everyone then
		table.insert(goods, product.id)
	end
end
sends("GoodNext", false)
sends("GoodPrev", false)
sends("Give", `give {other} {goods[1]}`, true)
for _, name in { "ObjectNext", "AgeNext", "MarkNext" } do
	sends(name, false)
end
sends("find", `find {other} 2 2 2`)
write("banned", "OldBan")
sends("UnbanName", "unban nil OldBan")
photo("players")

press("ECONOMY")
for _, amount in { 10, 1000, 1000000 } do
	sends(`cash{amount}`, `cash {other} {amount}`)
end
sends("force", `force {other}`)
sends("golden", `golden {other}`)

print("comandi del pannello 2 ok")
