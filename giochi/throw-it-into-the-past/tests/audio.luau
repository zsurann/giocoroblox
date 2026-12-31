local fs = require("@lune/fs")
local luau = require("@lune/luau")
local src = fs.readFile("src/client/Sound.luau")

local function checkBank(clips, expected, duration)
	local count = 0
	for key, a in clips do
		count += 1
		assert(a[1] >= 0.14 and a[1] < a[2] and a[2] <= duration and a[3] > 0 and a[3] <= 1, key)
		for other, b in clips do
			assert(other == key or a[2] + 0.138 <= b[1] or b[2] + 0.138 <= a[1], key .. "/" .. other)
		end
	end
	assert(count == expected, count)
end

local function checkRegions(clips, expected)
	for name, region in expected do
		local clip = assert(clips[name], name)
		assert(clip[1] == region[1] and clip[2] == region[2] and clip[3] == region[3], name)
	end
end

assert(src:find('local KEPT = "rbxassetid://94685091406538"', 1, true))
local regions = assert(string.match(src, "local REGIONS.-= ({.-\n})"))
local clips = luau.load("return " .. regions)()
assert(src:find('local BANK = "rbxassetid://75618054466324"', 1, true))
checkBank(clips, 60, 67.29)
checkRegions(clips, {
	zoom = { 6.719, 8.18, 0.65 },
	tunnel = { 9.68, 12.551, 0.6 },
	found = { 15.555, 16.992, 0.65 },
	jackpot = { 17.132, 19.9, 0.7 },
	sparkle = { 20.04, 21.481, 0.45 },
	heart = { 24.138, 24.902, 0.9 },
	rubble = { 27.467, 29.101, 0.8 },
	throw = { 34.01, 35.505, 0.7 },
	catch = { 35.645, 36.75, 0.85 },
})
local kept = luau.load("return " .. assert(src:match("local OLD.-= ({.-\n})")))()
checkBank(kept, 1, 5.63)
assert(kept.swing and not clips.swing)
clips.swing = kept.swing
for rank = 1, 6 do
	assert(clips[`birth{rank}`])
end
for name in clips do
	if clips[name .. "2"] then
		assert(clips[name .. "3"], name)
	end
end
for _, f in fs.readDir("src/client") do
	if f:match("%.luau$") then
		local code = fs.readFile("src/client/" .. f)
		for id in code:gmatch('Sound%.play%("(%w+)"') do
			assert(clips[id], id)
		end
		for new, old in code:gmatch('Sound%.moment%("(%w+)", "(%w+)"') do
			assert(clips[new], new)
			assert(clips[old], old)
		end
	end
end

local wild = assert(src:match("Sound%.wild = (.-)\n}"))
assert(wild:match("id = (%d+)") == "127321353608972")
local details = luau.load("return " .. assert(wild:match("clips = ({.-\n\t})")))()
checkBank(details, 13, 10.787)
checkRegions(details, {
	chirp1 = { 0.14, 0.42, 0.4 },
	chirp2 = { 0.56, 0.99, 0.4 },
	chirp3 = { 1.13, 1.615, 0.36 },
	chirp4 = { 1.755, 2.315, 0.36 },
	rustle1 = { 2.455, 2.836, 0.4 },
	rustle2 = { 2.976, 3.484, 0.4 },
	rustle3 = { 3.624, 4.456, 0.4 },
	creak1 = { 4.596, 5.437, 0.32 },
	creak2 = { 5.577, 6.473, 0.32 },
	flap = { 6.613, 7.203, 0.45 },
	splash = { 7.343, 8.677, 0.4 },
	gust = { 8.817, 10.117, 0.45 },
	knock = { 10.257, 10.787, 0.45 },
})
local beds = luau.load("return " .. assert(src:match("Sound%.beds = ({.-\n})")))()
for name, id in
	{
		plaza = 88930051640439,
		water = 98630452323441,
		space = 93669325309473,
		lava = 85261132044047,
		dino = 97277056377020,
		robot = 110274613466839,
	}
do
	assert(beds[name][1] == id, name)
end
print("60 SFX + swing, 13 wild, 6 ambienti OK")
