--!strict
local fs = require("@lune/fs")
local source = fs.readFile("src/client/Icons.luau")
local loader = require("@lune/luau").load(source, { environment = { Vector2 = require("@lune/roblox").Vector2 } })
local icons = loader()
-- Il CSV e il generatore ordinano i nomi dei file prima di comporre il foglio.
local mapping, slugs, ordered = {}, {}, {}
for key, slug in fs.readFile("art/ui-icons.csv"):gmatch("(icon_[%w_]+),([%w%-]+)") do
	assert(not mapping[key], key)
	mapping[key] = slug
	if not slugs[slug] then
		slugs[slug] = true
		table.insert(ordered, slug)
	end
end
table.sort(ordered)
local names, cells = {}, {}
for name in string.gmatch(source, "(icon_[%w_]+)%s*=%s*%d+") do
	local label = {}
	assert(icons.draw(label, name) and icons.has(name))
	assert(string.match(label.Image, "^rbxassetid://%d+$"))
	assert(label.ImageRectSize.X == 108 and label.ImageRectSize.Y == 108)
	local x, y = label.ImageRectOffset.X, label.ImageRectOffset.Y
	assert(x >= 2 and y >= 2 and x + 108 <= 1024 and y + 108 <= 1024)
	assert((x - 2) % 112 == 0 and (y - 2) % 112 == 0)
	assert(ordered[1 + (x - 2) / 112 + 9 * (y - 2) / 112] == mapping[name], name)
	mapping[name] = nil
	cells[x + y * 1024] = true
	table.insert(names, name)
end
local used = 0
for _ in cells do
	used += 1
end
assert(#names == 73 and used == 72 and next(mapping) == nil)
assert(not icons.draw({}, "beast:lotus_grandpa"))
local dynamicKeys = {
	"icon_music_on",
	"icon_music_off",
	"icon_sound_on",
	"icon_sound_off",
	"icon_medal_1",
	"icon_medal_2",
	"icon_medal_3",
}
for _, key in dynamicKeys do
	assert(icons.has(key))
end
for _, folder in { "src/client", "src/shared" } do
	for _, file in fs.readDir(folder) do
		if file:match("%.luau$") then
			local code = fs.readFile(folder .. "/" .. file)
			for key in code:gmatch('"(icon_[%w_]*%w)"') do
				assert(icons.has(key), file .. " richiede " .. key)
			end
		end
	end
end
print("UI: 73 icone, 72 ritagli con 2px di margine")
