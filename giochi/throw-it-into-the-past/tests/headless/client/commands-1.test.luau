--!nocheck
-- CHAOS, VFX, MESSAGES e BUFFS.
local kit = require("./commands")
local client = kit.client
local photo = kit.photo
local press = kit.press
local write = kit.write
local sends = kit.sends
local Config = kit.Config
-- CHAOS è la prima pagina.
assert(client("return Ui.window.Page:FindFirstChild('ChaosStart', true) ~= nil"), "CHAOS non è la prima pagina")
photo("chaos-page")
for _, name in { "Length10", "Wait5", "Length60", "Wait0" } do
	sends(name, false)
end
sends("ChaosStart", "chaos nil 60 0", true)
sends("ChaosStop", "chaosstop", true)
for _, event in Config.events do
	sends(event.id, `event nil {event.id}`)
end
sends("guardian", "event nil guardian")
sends("Rain", "rain")
sends("StopEvent", "stopevent")
photo("chaos-director")
press("Scope")
sends("Rain", "rain nil nil nil nil nil true")
press("Scope")
sends("GoVFX", false)
for _, effect in { "confetti", "fireworks", "eclipse", "stars", "bubbles", "petals", "coins", "nova" } do
	sends(effect, `vfx nil {effect}`)
end
press("CHAOS")
sends("GoMESSAGES", false)

write("message", "Hello")
for _, name in { "StyleNext", "StylePrev", "Colour2" } do
	sends(name, false)
end
sends("Send", "message nil Hello both 2 8")
write("after", "Go")
write("count", "12")
sends("Count", "countdown nil Go 12")

press("BUFFS")
for _, kind in Config.buffs do
	sends(`{kind.id}{kind.quick[2]}`, false)
	sends(`Start_{kind.id}`, `buff nil {kind.id} {kind.quick[2]} 15`)
	sends(`Stop_{kind.id}`, `stopbuff nil {kind.id}`)
end
sends("StopAll", "stopbuffs")

print("comandi del pannello 1 ok")
