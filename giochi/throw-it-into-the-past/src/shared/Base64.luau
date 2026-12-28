--!strict
-- Decodifica Base64 in stringa di byte grezzi (solo per IconPack: niente altro in
-- Luau ha un decoder Base64 nativo). Scarta gli spazi e i caratteri di riga.

local ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local VALUES: { [string]: number } = {}
for index = 1, #ALPHABET do
	VALUES[string.sub(ALPHABET, index, index)] = index - 1
end

local Base64 = {}

-- Decodifica `encoded`. Se il testo non e' Base64 valido restituisce nil.
function Base64.decode(encoded: string): string?
	local clean = string.gsub(encoded, "[%s=]", "")
	local out = {}
	local accumulator = 0
	local bits = 0
	for index = 1, #clean do
		local value = VALUES[string.sub(clean, index, index)]
		if value == nil then
			return nil
		end
		accumulator = bit32.bor(bit32.lshift(accumulator, 6), value)
		bits += 6
		if bits >= 8 then
			bits -= 8
			table.insert(out, string.char(bit32.rshift(accumulator, bits) % 256))
		end
	end
	return table.concat(out)
end

return Base64
