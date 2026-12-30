local rs, sss = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService")
local Meshes = require(rs.Shared.Meshes)
local t0 = os.clock()
require(sss.Server.Assets).load()
print("caricati in", os.clock() - t0)
local folder = rs:WaitForChild("Meshes", 5)
local count, missing, badSize, badPos, worstS, worstP = 0, {}, {}, {}, 0, 0
local per = {}
for name, pieces in Meshes.models do
	for index, data in pieces do
		count += 1
		local part = folder:FindFirstChild(`{name}_{index}`)
		if not part then
			table.insert(missing, `{name}_{index}`)
			continue
		end
		local ds = (part.Size - Vector3.new(data[5], data[6], data[7])).Magnitude
		local dp = (part.Position - Vector3.new(data[2], data[3], data[4])).Magnitude
		worstS, worstP = math.max(worstS, ds), math.max(worstP, dp)
		if ds > 0.05 then
			table.insert(badSize, `{name}_{index} {part.Size} vs {data[5]},{data[6]},{data[7]}`)
		end
		if dp > 0.05 then
			table.insert(badPos, `{name}_{index}`)
		end
	end
end
local bare = {}
for name in require(rs.Shared.ScenePieces).pieces do
	local part = folder:FindFirstChild(`{name}_1`) :: any
	if part and not part:FindFirstChildOfClass("SurfaceAppearance") and part.TextureID == "" then
		table.insert(bare, name)
	end
end
print("scoperta senza texture", #bare, table.concat(bare, " "))
print(
	"pezzi",
	count,
	"presenti",
	#folder:GetChildren(),
	"assenti",
	#missing,
	"misura",
	#badSize,
	"posto",
	#badPos,
	worstS,
	worstP
)
print(table.concat(missing, " ", 1, math.min(10, #missing)))
for i = 1, math.min(12, #badSize) do
	print(badSize[i])
end
local s = folder:FindFirstChildWhichIsA("MeshPart")
if s then
	print(s.Name, s.MeshId, s.CFrame.Rotation, s.MeshSize, s.CollisionFidelity, s.RenderFidelity, s.DoubleSided)
end
