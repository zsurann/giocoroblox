--!strict
-- Tutte le frasi che si leggono nel gioco, una per riga: `lune run lingue/frasi`. {1}, {2}... sono i pezzi che cambiano
-- (numeri, nomi): Roblox li riconosce da solo, e se il pezzo è a sua volta in elenco lo traduce.
-- Chi scrive una frase nuova nel gioco la aggiunge qui, poi lancia `python3 lingue/traduci.py`.
local Config = require("../src/shared/Config")
local Meshes = require("../src/shared/Meshes")
local Rules = require("../src/shared/Rules")
local process = require("@lune/process")

local list: { string }, known: { [string]: boolean } = {}, {}
local function add(...: string)
	for _, words in { ... } do
		if not known[words] and (string.find(words, "%a%a") or string.find(words, "{1}", 1, true)) then -- "+ {1}": il pezzo si traduce
			known[words] = true
			table.insert(list, (string.gsub(words, "\n", "\\n")))
		end
	end
end
local function both(words: string) -- si legge anche tutta maiuscola
	add(words, (string.upper(words)))
end

-- I nomi e le spiegazioni della configurazione.
for _, update in Config.updates do
	add(update.name)
end
for _, era in Config.eras do
	both(era.name)
	add(`{era.name} \{1\}`, `{string.upper(era.name)} \{1\}`)
	add((string.gsub(string.gsub(era.name, " Days", ""), " Age", ""))) -- sulle linguette del Libro
	add(
		Rules.powerText(era.id),
		(string.upper(Rules.powerText(era.id))),
		`⚡ {Rules.powerText(era.id)}`,
		Config.powers[era.id].name,
		`{Config.powers[era.id].name}!`
	)
end
for _, object in Config.objects do
	both(object.name)
	for _, era in Config.eras do
		both(Meshes.names[Rules.key(object.id, era.id)])
	end
end
for size = 1, #Config.sizes do
	both(Config.sizes[size].id)
	for mark = 1, #Config.marks do
		add((string.gsub(string.gsub(Rules.title(size, mark), "^%s+", ""), "%s+$", "")))
	end
end
for _, mark in Config.marks do
	both(mark.id)
end
for _, pal in Config.pals do
	both(`\{1\} {pal.species}`)
	add(pal.name)
end
for _, item in Config.achievements do
	local name = string.gsub(item.name, " I+$", " {1}")
	if name == item.name then
		add(name, item.title or "", `Claim {name}`, `🔒 {name}: \{1\}/\{2\}`)
	else
		add(name, item.title or "", `Claim {name} • \{2\}`, `🔒 {name}: \{2\}/\{3\}`)
	end
end
for _, group in
	{
		Config.hourglasses,
		Config.bag.forms,
		Config.museumLooks,
		Config.paradox.skies,
		Config.titles,
		Config.styles.portal,
		Config.styles.trail,
		Config.styles.party,
		Config.passTrails,
		Config.orb.levels,
		Config.passes,
		Config.products,
		Config.events,
		{ Config.guardianEvent },
	} :: { { any } }
do
	for _, item in group do
		add(item.name, item.text or "", (string.upper(item.text or "")))
	end
end
for _, event in { Config.guardianEvent, table.unpack(Config.events) } :: { any } do
	add(`{event.name}!`, `{event.name}! {event.text}`)
end
for _, level in Config.orb.levels do
	add(`{level.name} \{1\}/\{2\}`, `{level.name} \{1\}%`)
end
for _, mission in Config.missions do
	add(mission.text)
end
for _, month in Config.season.months do
	add(month.name, month.pal, month.royal)
end
local ways = {}
for _, source in Config.season.points do
	table.insert(ways, `{source.text} +{source.points}`)
end
add(table.concat(ways, "   "))
for _, challenge in Config.week.challenges do
	add(challenge.text)
end
for _, branch in Config.tree do
	local index = 0
	local words = string.gsub(branch.text, "%%d", function()
		index += 1
		return `\{{index}\}`
	end)
	words = string.gsub(words, "%%%%", "%%")
	add(branch.name, `{branch.name}  \{1\}`, words, `Now: {words}`)
end

-- I suggerimenti si leggono maiuscoli.
for _, words in
	{
		"Press THROW!",
		"Press GOLDEN: your next throw gets x{1} luck!",
		"Stall next to your pen: buy the {1} HOURGLASS!",
		"Stall next to your pen: buy the {1} TRAIL!",
		"You can REBIRTH: more cash forever!",
		"Your time capsule is ready: dig it up!",
		"Your explorers are back: open the chest!",
		"TRAIN with the hourglass to throw further!",
		"PEN: tap EQUIP BEST for more cash!",
		"You can buy a new PEN SLOT!",
		"UPGRADE your bag: {1} is coming!",
		"Throw {1} objects at once: look in your bag!",
		"TRAIN to reach {1}!",
	}
do
	add((string.gsub(string.upper(words), "X{1}", "X{1}")))
end

for words in string.gmatch(require("./testi"), "[^\n]+") do
	add((string.gsub(words, "\\n", "\n")))
end

if process.args[1] == "json" then
	print(require("@lune/serde").encode("json", list))
else
	for _, words in list do
		print(words)
	end
end
