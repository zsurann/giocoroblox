-- Il primo viaggio che attraversa il presente: il volo lungo, chi lancia che guarda in su, il "???" che si rompe.
local Voyages = require("./voyages")
Voyages.voyage(13, true, false)
local first = Voyages.finish("prima volta")
local stay = first.crossed - first.times.cross
assert(stay > 3 and stay < 4, `il presente dura {stay} s`)
assert(first.mystery and not first.spoiled, "il ??? manca, o il futuro si vede prima che si rompa")
assert(Voyages.client("return workspace:FindFirstChild('Skylands') ~= nil"), "il futuro resta nascosto")
assert(first.visible > first.seen * 0.25 and first.tall > 0.08, "chi lancia non si vede dal cielo")
for index = 1, 13 do
	assert(first.eras[index] == index, `epoca {index} saltata`)
end
