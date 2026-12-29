local fs = require("@lune/fs")
local lighting = require("@lune/serde").decode("json", fs.readFile("default.project.json")).tree.Lighting
local base = lighting["$properties"]
assert(base.TimeOfDay == "15:42:00" and base.Brightness == 2)
for name, values in { Ambient = { 171, 179, 214 }, OutdoorAmbient = { 176, 191, 230 } } do
	for i, value in values do
		assert(math.round(base[name][i] * 255) == value)
	end
end
assert(lighting.Atmosphere["$properties"].Density == 0.2)
local grade = lighting.Grade["$properties"]
assert(grade.Saturation == 0.12 and grade.Contrast == 0.07)
print("Lighting OK")
