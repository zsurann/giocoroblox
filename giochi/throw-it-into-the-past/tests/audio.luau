local fs = require("@lune/fs")
local src = fs.readFile("src/client/Sound.luau")
local regions = assert(string.match(src, "local REGIONS.-= ({.-\n})"))
local clips = require("@lune/luau").load("return " .. regions)()
local count = 0
for key, a in clips do
	count += 1
	assert(a[1] >= 0 and a[1] < a[2] and a[3] > 0 and a[3] <= 1)
	for other, b in clips do
		assert(other == key or a[2] <= b[1] or b[2] <= a[1])
	end
end
assert(count == 34)
for _, f in fs.readDir("src/client") do
	if f:match("%.luau$") then
		for id in fs.readFile("src/client/" .. f):gmatch('Sound%.play%("(%w+)"') do
			assert(clips[id], id)
		end
	end
end

local mint = require("@lune/luau").load("return " .. assert(string.match(src, "clips = ({.-\n\t}) ::")))()
for _, a in mint do
	assert(a[1] >= 0 and a[1] < a[2] and a[3] > 0 and a[3] <= 1)
end
for _, f in fs.readDir("src/client") do
	if f:match("%.luau$") then
		for new, old in fs.readFile("src/client/" .. f):gmatch('Sound%.moment%("(%w+)", "(%w+)"') do
			assert(mint[new], new)
			assert(clips[old], old)
		end
	end
end
print("34 SFX OK")
