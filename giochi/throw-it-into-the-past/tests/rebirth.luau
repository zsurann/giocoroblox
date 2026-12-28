--!strict
local Rules = require("../src/shared/Rules")
local Config = require("../src/shared/Config")

local function unlock(save: Rules.Save)
	for _, item in Config.objects do
		for _, era in Config.eras do
			if Rules.discoveries(save) >= Rules.rebirthFinds(save.rebirths) then
				return
			end
			Rules.record(save, Rules.key(item.id, era.id), 1, 1, 1)
		end
	end
end

for _, paradox in { false, true } do
	for _, style in { "berry", "auto", "spark", "royal", "jan", "owner" } do
		local reset = if paradox then Rules.paradox else Rules.rebirth
		local save = Rules.newSave()
		save.cash = 2e17
		assert(Rules.buyTrail(save, "eternity"))
		assert(Rules.buyTrail(save, "berry"))
		if style == "owner" then
			save.allTrails = true
			assert(Rules.wear(save, "trail", "royal"))
		elseif style == "spark" or style == "royal" then
			Rules.setPass(save, if style == "spark" then "starter" else "vip", true, true)
		elseif style == "jan" then
			save.souvenirs.trail_jan = true
			assert(Rules.wear(save, "trail", "jan"))
		else
			assert(Rules.wear(save, "trail", style))
		end
		local worn, cash = save.style.trail, save.cash
		assert(not reset(save) and save.cash == cash and save.style.trail == worn and save.trails.eternity)
		if paradox then
			save.rebirths = Rules.paradoxNeed(0)
		else
			unlock(save)
		end
		assert(reset(save) and not reset(save))
		local expected = if style == "owner" or style == "berry" then "auto" else style
		assert(save.style.trail == expected and not save.allTrails and not next(save.trails), style)
		Rules.repair(save)
		assert(
			save.style.trail == expected and Rules.bestTrail(save) == 1 and not Rules.wear(save, "trail", "eternity")
		)
		local sand = Rules.sand(save)
		assert(
			sand
				== Config.hourglasses[1].sand
					* (if paradox then 1 + Config.paradox.sandBonus else 1 + Config.rebirth.sandBonus)
					* (if style == "royal" then Config.vip.sand else 1)
		)
		save.cash = 400
		assert(Rules.buyTrail(save, "berry") and save.cash == 0 and Rules.sand(save) == sand * 1.5)
		assert(not reset(save) and save.trails.berry)
	end
end
print("Rinascita e Paradosso: 12 combinazioni scie ok")
