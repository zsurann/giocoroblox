--!strict
-- Fonti delle tre scritte da cercare nella LocalizationTable.
local Config = require("../src/shared/Config")
local Meshes = require("../src/shared/Meshes")
local Rules = require("../src/shared/Rules")
for _, tag in { "NEW DISCOVERY!", "STARTER GIFT", "RARE!", "COPY x{1}" } do
	print(tag)
end
for _, era in Config.eras do
	print(era.name .. " {1}")
end
for _, object in Config.objects do
	print(string.upper(object.name))
	for _, era in Config.eras do
		print(string.upper(Meshes.names[Rules.key(object.id, era.id)]))
	end
end
for _, pal in Config.pals do
	print("{1} " .. string.upper(pal.species))
end
for size in Config.sizes do
	for mark in Config.marks do
		if size + mark > 2 then
			print(Rules.title(size, mark))
		end
	end
end
