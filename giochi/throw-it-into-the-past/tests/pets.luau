--!strict
-- I pet di Blender (Pets.luau, generato): ogni pezzo ha la sua traccia e nessun ciclo fa uno scatto.
local Config = require("../src/shared/Config")
local Meshes = require("../src/shared/Meshes")
local Pets = require("../src/shared/Pets")

local known: { [string]: boolean } = {}
for _, pal in Config.pals do
	known[pal.id] = true
end

-- Il pavone è il premio della ruota, non il pet di un'epoca: sta fra gli esclusivi e mai in Config.pals.
local PRIZE = "peacock"
assert(not known[PRIZE], "il pavone è diventato il pet di un'epoca")
local exclusive = false
for _, pal in Config.seasonPals do
	exclusive = exclusive or pal.id == PRIZE and pal.look == PRIZE
end
assert(exclusive and Pets[PRIZE] and Pets[PRIZE].id > 0, "il pavone non è fra gli esclusivi con il suo modello")

local count = 0
for id, pet in Pets do
	count += 1
	assert(known[id] or id == PRIZE, `{id}: non è una creatura di Config.pals`)
	assert(pet.names[1] == "corpo" and #pet.names == #pet.pieces and #pet.pieces <= 9, `{id}: pezzi`)
	local seen: { [string]: boolean } = {}
	for _, name in pet.names do
		assert(not seen[name], `{id}: {name} due volte`)
		seen[name] = true
	end
	assert(#pet.tints == 3 and pet.seat[1] > 0, `{id}: tinte o posto del carico`)
	assert(pet.id == 0 or Meshes.models[`pet_{id}`] == pet.pieces, `{id}: ha il numero ma non è fra i modelli`)
	assert(pet.anims.idle and pet.anims.passo and pet.anims.felice and not pet.anims.felice.loop, `{id}: animazioni`)
	for name, anim in pet.anims do
		local values: { number } = {}
		for word in string.gmatch(anim.data, "%S+") do
			table.insert(values, (assert(tonumber(word), `{id} {name}: {word}`)))
		end
		local wide = #pet.pieces * 6
		assert(#values == anim.samples * wide, `{id} {name}: {#values} numeri invece di {anim.samples * wide}`)
		-- salto da un campione al successivo (gradi presi per la via breve)
		local function jump(from: number, to: number): (number, number)
			local move, turn = 0, 0
			for at = 1, wide do
				local gap = values[to * wide + at] - values[from * wide + at]
				if (at - 1) % 6 < 3 then
					move = math.max(move, math.abs(gap))
				else
					turn = math.max(turn, math.abs((gap + 180) % 360 - 180))
				end
			end
			return move, turn
		end
		local move, turn = 0, 0
		for sample = 0, anim.samples - 2 do
			local m, t = jump(sample, sample + 1)
			move, turn = math.max(move, m), math.max(turn, t)
		end
		if anim.loop then -- dall'ultimo si torna al primo come fra due campioni qualunque
			local m, t = jump(anim.samples - 1, 0)
			assert(m <= move * 1.5 + 0.05 and t <= turn * 1.5 + 2, `{id} {name}: il ciclo non si chiude`)
		else -- parte e finisce a riposo
			for at = 1, wide do
				assert(math.abs(values[at]) < 0.06, `{id} {name}: non parte da fermo`)
				assert(math.abs(values[#values - wide + at]) < 0.06, `{id} {name}: non finisce da fermo`)
			end
		end
	end
end
assert(count > 0, "nessun pet")
print(`pet ok: {count}`)
