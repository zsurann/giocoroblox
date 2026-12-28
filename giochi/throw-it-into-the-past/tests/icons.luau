--!strict
-- Le icone del pack sono PNG veri, non approssimazioni: Base64 + decodifica
-- PNG devono restituire esattamente i 64x64 RGBA dei file originali.
local Base64 = require("../src/shared/Base64")
local IconPack = require("../src/shared/IconPack")
local PngDecode = require("../src/shared/PngDecode")

-- Base64: campioni noti (inclusi i byte di un PNG) e rifiuto del testo non Base64.
do
	assert(Base64.decode("TWFu") == "Man", "Base64: campione noto")
	assert(Base64.decode("TWE=") == "Ma", "Base64: padding")
	assert(Base64.decode("aGVsbG8=") == "hello", "Base64: parola nota")
	assert(Base64.decode("iVBORw0KGgo=") == "\137PNG\r\n\26\n", "Base64: firma PNG")
	assert(Base64.decode("!!!") == nil, "Base64: rifiuta caratteri fuori alfabeto")
end

-- IconPack: le 73 icone della UI, nessuna di piu', nessuna di meno.
do
	local count = 0
	for _ in IconPack.data do
		count += 1
	end
	assert(count == 73, `IconPack: attese 73 icone, trovate {count}`)
	for _, name in
		{
			"icon_auto",
			"icon_close",
			"icon_next",
			"icon_shard",
			"icon_bag",
			"icon_bolt",
			"icon_cash",
			"icon_crown",
			"icon_golden",
			"icon_museum",
			"icon_owner",
			"icon_voyage",
			"icon_way",
		}
	do
		assert(IconPack.has(name), `IconPack: manca {name}`)
		local encoded = IconPack.encoded(name)
		assert(encoded and #encoded > 1000, `IconPack: {name} troppo corta per essere un PNG`)
	end
	assert(not IconPack.has("icon_inesistente"), "IconPack: nomi sconosciuti rifiutati")
	assert(IconPack.encoded("icon_inesistente") == nil, "IconPack: encoded di sconosciuto e' nil")
end

-- PNG: ogni icona decodifica a 64x64 e ha almeno un pixel opaco.
for name, _ in IconPack.data do
	local encoded = IconPack.encoded(name) or error(`manca {name}`)
	local bytes = Base64.decode(encoded) or error(`Base64 fallita per {name}`)
	assert(string.sub(bytes, 1, 8) == "\137PNG\r\n\26\n", `{name}: firma PNG assente`)
	local width, height, pixels = PngDecode.decode(bytes)
	assert(width == 64 and height == 64, `{name}: dimensioni {width}x{height}, attese 64x64`)
	assert(buffer.len(pixels) == 64 * 64 * 4, `{name}: buffer RGBA della misura sbagliata`)
	local opaque = false
	for offset = 3, buffer.len(pixels) - 1, 4 do
		if buffer.readu8(pixels, offset) > 0 then
			opaque = true
			break
		end
	end
	assert(opaque, `{name}: tutti i pixel trasparenti`)
end

print("icone: ok")
