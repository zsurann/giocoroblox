--!strict
local Config = require("../src/shared/Config")
local Rules = require("../src/shared/Rules")
local models = require("../src/shared/Hatchlings")
local combinations = {}
for size in Config.sizes do
	for mark in Config.marks do
		local odds = Rules.rarity(size, mark)
		local height = Rules.petHeight(size, mark)
		for other, studs in combinations do
			assert(math.sign(height - studs) == math.sign(odds - other), `Altezza errata per {size}/{mark}`)
		end
		combinations[odds] = height
	end
end
for era in Config.eras do
	local name = Config.pals[era].id
	local body = models["hatch_" .. name]
	assert(body and #body <= 48, name)
	local moves, eyes = 0, 0
	for _, part in body do
		assert(part[5] > 0 and part[6] > 0 and part[7] > 0, name)
		if part[8] then
			moves += 1
		end
		if part[1] == "Paint:20183C" then
			eyes += 1
		end
	end
	assert(moves > 0 and eyes >= 2, name)
end
print(
	#Config.eras,
	"specie,",
	#Config.sizes * #Config.marks,
	"rarità",
	Rules.petHeight(1, 1),
	Rules.petHeight(#Config.sizes, #Config.marks)
)
