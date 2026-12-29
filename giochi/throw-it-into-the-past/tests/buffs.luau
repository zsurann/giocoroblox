--!strict
-- I potenziamenti dell'Owner: conti, limiti, doppioni, scadenze e chi può fare cosa.
local Config = require("../src/shared/Config")
local EconomyMath = require("../src/shared/EconomyMath")
local Rules = require("../src/shared/Rules")

local now = 1798800000
local function buff(factor: number, at: number, minutes: number): Rules.Buff
	return {
		kind = "luck",
		factor = factor,
		at = at,
		ends = at + minutes * 60,
		by = 7,
		name = "A, B",
		role = "OWNER",
		all = true,
	}
end

for _, kind in Config.buffs do
	assert(Rules.buffAllowed(kind.id, 2, 1) and Rules.buffAllowed(kind.id, kind.most, 120), kind.id)
	for _, quick in kind.quick do
		assert(Rules.buffAllowed(kind.id, quick, 15), "un tasto pronto fuori dai limiti")
	end
	for _, wrong in { 1, 0, -2, 2.5, 0 / 0, math.huge, kind.most + 1, "2", {} } :: { any } do
		assert(not Rules.buffAllowed(kind.id, wrong, 15), "fattore sbagliato accettato")
		assert(
			wrong == 1
				or wrong == 2.5
				or not Rules.buffAllowed(kind.id, 2, if wrong == kind.most + 1 then 121 else wrong)
		)
	end
end
assert(not Rules.buffAllowed("gems", 2, 15) and not Rules.buffAllowed(nil, 2, 15))

local first, second = buff(2, now, 15), buff(5, now + 1, 10)
assert(Rules.buffNewer(nil, first) and Rules.buffNewer(first, second))
assert(not Rules.buffNewer(second, first) and not Rules.buffNewer(first, first), "doppione o ritardo applicato")
assert(
	Rules.buffFactor(first, now + 899) == 2
		and Rules.buffFactor(first, now + 900) == 1
		and Rules.buffFactor(nil, now) == 1
)
assert(Rules.buffValid(first, now) and Rules.buffValid(buff(1, now, 0), now), "la decisione di fermare non passa")
for _, wrong in
	{ buff(101, now, 15), buff(2, now + 3600, 15), buff(2, now, 121), buff(0 / 0, now, 1), 5, {} } :: { any }
do
	assert(not Rules.buffValid(wrong, now), "messaggio sbagliato accettato")
end
local back = Rules.readBuff(Rules.writeBuff(first, now)) :: Rules.Buff
for field, value in first :: any do
	assert((back :: any)[field] == value, field)
end
assert(Rules.writeBuff(first, now + 900) == "" and Rules.readBuff("") == nil and Rules.readBuff("luck,x") == nil)

-- Le probabilità mostrate sono quelle usate, anche con un potenziamento; spento, tutto torna com'era.
local function rare(): (number, number)
	local sizes, marks = Rules.sizeOutcomes(1), Rules.markOutcomes(1)
	return EconomyMath.oddsPercent(sizes)[sizes[#sizes].id], EconomyMath.oddsPercent(marks)[marks[#marks].id]
end
local save = Rules.newSave()
save.finds[Rules.key(Config.objects[1].id, Config.eras[1].id)] = { size = 1, mark = 1, copies = 1 }
local aim: any = { era = 1, perfect = false, frame = false, stage = 1 }
local size, mark = rare()
local luck, sand = Rules.throwLuck(save, aim, now, false), Rules.sand(save)
Rules.live.luck, Rules.live.force, Rules.live.size, Rules.live.mark = 3, 5, 10, 10
local bigger, brighter = rare()
assert(Rules.throwLuck(save, aim, now, false) == luck * 3 and Rules.sand(save) == sand * 5)
assert(bigger > size * 2 and brighter > mark * 3, "le probabilità mostrate non seguono il potenziamento")
for kind in Rules.live do
	Rules.live[kind] = 1
end
local again, same = rare()
assert(again == size and same == mark)

-- Fermare un evento: quello acceso a mano e quello a orario.
assert(Rules.startEvent(Config.events[1].id, now))
local _, active = Rules.happening(now + 1)
assert(active)
Rules.stopEvent(now + 2)
_, active = Rules.happening(now + 3)
assert(not active, "l'evento non si ferma")
for _ = 1, 400 do
	now += 60
	_, active = Rules.happening(now)
	if active then
		break
	end
end
assert(active, "nessun evento a orario")
Rules.stopEvent(now)
_, active = Rules.happening(now + 1)
assert(not active, "l'evento a orario non si ferma")

for _, action in { "message", "countdown", "vfx", "kick", "freeze", "unfreeze", "go", "bring" } do
	assert(
		Rules.staffMay("ADMIN", action, nil)
			and not Rules.staffMay("ADMIN", action, true)
			and not Rules.staffMay(nil, action, nil)
	)
end
for _, action in
	{ "buff", "stopbuffs", "cash", "give", "luck", "ban", "reset", "wipe", "code", "info", "addadmin", "event", "boh" }
do
	assert(not Rules.staffMay("ADMIN", action, nil) and Rules.staffMay("OWNER", action, true), action)
end
print("potenziamenti ok")
