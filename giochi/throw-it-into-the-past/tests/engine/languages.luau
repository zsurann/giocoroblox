-- La tabella delle traduzioni nel motore vero: le frasi composte trovano la loro riga in ogni lingua.
local texts = game:GetService("LocalizationService"):FindFirstChildOfClass("LocalizationTable")
assert(texts, "manca la tabella delle traduzioni")
local SAYINGS = {
	"THROW!",
	"BUY $9.0K",
	"PIRATE AGE II",
	"NEXT: TIME GUARDIAN",
	"LUCKY 1/3",
	"GOT IT! +75%",
	"1,250 YEARS AGO",
	"HUGE PARADOX  1 IN 48,600",
	"CROWN FOX",
	"DEEP LUCK: +20% luck, forever!",
	"Crown joins at bag level 4",
	"x1.5 ▶ x3 FORCE",
	"STALL NEXT TO YOUR PEN: BUY THE BRONZE HOURGLASS!",
	"Anna's Museum",
}
for _, language in
	{
		"it-it",
		"es-es",
		"fr-fr",
		"de-de",
		"pt-br",
		"ru-ru",
		"ja-jp",
		"ko-kr",
		"zh-cn",
		"ar-001",
		"hi-in",
		"tr-tr",
		"nl-nl",
		"fil-ph",
	}
do
	local translator = texts:GetTranslator(language)
	local line = {}
	for _, words in SAYINGS do
		local done = translator:Translate(game, words)
		if done == words and words ~= "Anna's Museum" then
			print(`{language}: "{words}" non si traduce`)
		end
		table.insert(line, done)
	end
	print(`{language}: {table.concat(line, " | ")}`)
end
