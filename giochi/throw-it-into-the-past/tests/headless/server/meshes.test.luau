-- I modelli 3D: arrivano tutti, raddrizzati, e se uno manca al suo posto c'è un blocco della stessa misura.
local rs = game:GetService("ReplicatedStorage")
local Meshes = require(rs.Shared.Meshes)
local build = require(rs.Shared.ModelBuilder).build
local folder = rs:WaitForChild("Meshes", 30)
assert(folder, "i modelli non sono arrivati")

local count = 0
for name, pieces in Meshes.models do
	for index, data in pieces do
		count += 1
		local part = folder:FindFirstChild(`{name}_{index}`)
		assert(part and part:IsA("MeshPart"), `manca {name}_{index}`)
		-- i file finti di tests/assets sono apposta fuori scala e girati: Assets deve rimetterli a posto
		local size, place = Vector3.new(data[5], data[6], data[7]), Vector3.new(data[2], data[3], data[4])
		assert((part.Size - size).Magnitude < 0.05, `misura di {name}_{index}: {part.Size} invece di {size}`)
		assert((part.Position - place).Magnitude < 0.05, `posto di {name}_{index}: {part.Position} invece di {place}`)
		assert(part.Anchored and not part.CanCollide and not part.CanQuery, `{name}_{index} non è solo da guardare`)
	end
end
-- i pezzi di Blender tengono la loro texture
for name in require(rs.Shared.ScenePieces).pieces do
	local part = folder[`{name}_1`]
	assert(part:FindFirstChildOfClass("SurfaceAppearance") or part.TextureID ~= "", `{name} senza texture`)
end
assert(folder:GetAttribute("Count") == count, `Count {folder:GetAttribute("Count")} invece di {count}`)
assert(#folder:GetChildren() == count, "ci sono modelli di troppo")

-- materie nere: ali e coda colorate ma non Neon (il Neon non ha ombre), salvo i pezzi nati Neon
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local Builder, Pets = require(rs.Shared.ModelBuilder), require(rs.Shared.Pets)
local lit = 0
for era, info in Config.eras do
	local id = Config.pals[era].id
	for _, mark in Pets[id] and { 5, 6 } or {} do
		local beast = Builder.creature(Rules.key(Config.objects[1].id, info.id), CFrame.identity, 1, mark)
		for index, data in Meshes.models[`pet_{id}`] do
			local part = beast[`pet_{id}_{index}`]
			local part_name = Pets[id].names[index]
			if part_name:match("^ala") or part_name:match("^coda") then
				local native = data[1]:match("^Neon") ~= nil
				assert(native or part.Material ~= Enum.Material.Neon, `{id} {part_name}: piatto`)
				assert(native or part.Color ~= Color3.new(1, 1, 1), `{id} {part_name}: senza colore`)
				lit += 1
			end
		end
		beast:Destroy()
	end
end
assert(lit > 0, "nessuna ala o coda controllata")

for index in Meshes.models.lotus do
	folder[`lotus_{index}`]:Destroy()
end
local model = build("lotus", CFrame.new(0, 50, 0), 2)
assert(#model:GetChildren() == #Meshes.models.lotus, "il modello di riserva non è intero")
for index, data in Meshes.models.lotus do
	local part = model[`lotus_{index}`]
	assert(part.ClassName == "Part", "senza la mesh serve un blocco")
	assert((part.Size - Vector3.new(data[5], data[6], data[7]) * 2).Magnitude < 0.01, "blocco di riserva fuori misura")
end
print("modelli ok")
