-- Le traduzioni: ogni frase del gioco c'è in ogni lingua, con gli stessi pezzi che cambiano ({1}, {2}...) dell'inglese.
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local phrases: { string } = serde.decode("json", process.exec("lune", { "run", "lingue/frasi", "json" }).stdout)
assert(#phrases > 1000, "l'elenco delle frasi è vuoto")

local function holes(words: string): string
	local found = {}
	for hole in string.gmatch(words, "{%d}") do
		table.insert(found, hole)
	end
	table.sort(found)
	return table.concat(found)
end

local mixed = {}
for _, phrase in phrases do
	if string.upper(phrase) ~= phrase then
		mixed[string.upper(phrase)] = true
	end
end
local csv = fs.readFile("src/lingue/Texts.csv")
local header = string.match(csv, "^[^\n]+") :: string
local languages = 0
for _, name in fs.readDir("lingue/tradotte") do
	local language = string.gsub(name, "%.json$", "")
	languages += 1
	assert(
		string.find(`{header},`, `,{language},`, 1, true),
		`{language} manca in Texts.csv: python3 lingue/traduci.py`
	)
	local known = serde.decode("json", fs.readFile(`lingue/tradotte/{name}`))
	for _, phrase in phrases do
		local words = known[phrase]
		assert(words or mixed[phrase], `{language}: manca "{phrase}": python3 lingue/traduci.py`)
		assert(not words or #words > 0 and holes(words) == holes(phrase), `{language}: "{phrase}" -> "{words}"`)
	end
end
assert(languages >= 44, `solo {languages} lingue`)
print(`lingue ok: {#phrases} frasi in {languages} lingue`)

-- Le scritte fisse del client: chi ne aggiunge una e la dimentica in testi.luau la lascerebbe in inglese per tutti.
local listed = {}
for _, phrase in phrases do
	listed[string.upper((string.gsub(phrase, "{%d}", "{}")))] = true
end
local composed = { -- righe montate a pezzi, in elenco già intere
	["Claim {}"] = true,
	["CREATURE PEN: {} {}"] = true,
	["Not found yet: {} + {}{}"] = true,
	["NEW {}: {}! Wear it in SETTINGS > STYLES"] = true,
	["Back in {}, even while you are away"] = true,
	["BASE · 1 IN "] = true,
	["BASE · 1 IN 987654"] = true,
	["SOON  {}{}"] = true,
	["GIFT  {}{}"] = true,
	-- parti del corpo (Web), non scritte
	["Right Shoulder"] = true,
	["Left Shoulder"] = true,
	["Right Arm"] = true,
}
local forgotten = {}
for _, name in fs.readDir("src/client") do
	if name == "OwnerPanel.luau" or not string.find(name, "%.luau$") then
		continue -- il pannello del proprietario resta in inglese
	end
	for line in string.gmatch(fs.readFile(`src/client/{name}`), "[^\n]+") do
		line = string.gsub(line, "%-%-.*$", "")
		for _, pattern in { '"([^"]*)"', "`([^`]*)`" } do
			for words in string.gmatch(line, pattern) do
				local whole = string.gsub(words, "%b{}", "{}")
				local seen = string.find(whole, "^%u.* %S")
					and not string.find(whole, "%%")
					and not string.find(whole, "{%w")
				if seen and not listed[string.upper(whole)] and not composed[whole] then
					table.insert(forgotten, `{name}: {whole}`)
				end
			end
		end
	end
end
assert(#forgotten == 0, `frasi da aggiungere a lingue/testi.luau:\n{table.concat(forgotten, "\n")}`)
