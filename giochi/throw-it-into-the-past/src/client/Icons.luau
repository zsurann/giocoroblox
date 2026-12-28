--!strict
-- Le icone esatte del Free Icon Pack v3.1, dentro la UI.
--
-- I PNG sono quelli originali del pack (64px, intatti): IconPack li tiene
-- codificati in Base64, qui vengono decodificati una volta sola e messi in
-- un'EditableImage. Niente upload, niente asset ID, niente modelli 3D.
--
-- Se l'esperienza non ha le Image API attive (o la decodifica fallisce per
-- qualsiasi motivo) content() restituisce nil e Ui cade sull'emoji: le icone
-- non rompono mai la UI.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Base64 = require(ReplicatedStorage.Shared.Base64)
local IconPack = require(ReplicatedStorage.Shared.IconPack)
local PngDecode = require(ReplicatedStorage.Shared.PngDecode)

local Icons = {}

local cache: { [string]: Content? } = {}
local failed: { [string]: boolean } = {}

-- Se `name` e' una delle icone del pack (il ramo PNG) e non un modello 3D.
function Icons.has(name: string): boolean
	return IconPack.has(name)
end

-- Il contenuto pronto per un ImageLabel, o nil se l'icona non c'e' o non si puo' disegnare.
function Icons.content(name: string): Content?
	if not IconPack.has(name) then
		return nil
	end
	if failed[name] then
		return nil
	end
	local cached = cache[name]
	if cached ~= nil then
		return cached
	end
	local ok, content = pcall(function(): Content
		local encoded = IconPack.encoded(name) or error(`IconPack: manca {name}`)
		local bytes = Base64.decode(encoded) or error(`Base64: {name} non decodifica`)
		local width, height, pixels = PngDecode.decode(bytes)
		local image = AssetService:CreateEditableImage({ Size = Vector2.new(width, height) })
		image:WritePixelsBuffer(Vector2.zero, Vector2.new(width, height), pixels)
		return Content.fromObject(image)
	end)
	if not ok then
		failed[name] = true
		return nil
	end
	cache[name] = content
	return content
end

return Icons
