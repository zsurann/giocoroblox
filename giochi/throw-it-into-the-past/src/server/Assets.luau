--!strict
-- Carica i modelli 3D del gioco, li raddrizza e li mette dove server e client li copiano (ModelBuilder).

local AssetService = game:GetService("AssetService")
local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Meshes = require(ReplicatedStorage.Shared.Meshes)
require(ReplicatedStorage.Shared.Pets) -- aggiunge a Meshes i pet fatti in Blender
require(ReplicatedStorage.Shared.OwnerPieces) -- e i pezzi dell'Owner
local ScenePieces = require(ReplicatedStorage.Shared.ScenePieces) -- e quelli della scoperta (capsule, mondi, cifre)

local TRIES = 4
local WAIT = 25 -- oltre, il gioco parte con blocchi semplici al posto dei modelli mancanti

local Assets = {}

local function fetch(id: number): Instance?
	for try = 1, TRIES do
		local ok, result = pcall(function(): Instance
			-- due strade per la stessa cosa: se una è in difficoltà si prova l'altra
			return if try % 2 == 1 then AssetService:LoadAssetAsync(id) else InsertService:LoadAsset(id)
		end)
		if ok then
			return result
		end
		if try == TRIES then
			warn(`modello {id} non caricato: {result}`)
		end
		task.wait(try)
	end
	return nil
end

-- Roblox sceglie scala e rotazione quando importa un file: quattro tacche a distanza nota dicono quali.
local function straighten(asset: Instance, names: { string }, folder: Folder)
	local found: { [string]: MeshPart } = {}
	local all: { MeshPart } = {}
	for _, part in asset:GetDescendants() do
		if part:IsA("MeshPart") then
			table.insert(all, part)
			found[part.Name] = part
		end
	end
	if not found.mark_o and #all == #names then -- nomi persi: l'ordine è quello del file
		for index, name in names do
			found[name] = all[index]
		end
	end
	local o, x, y, z = found.mark_o, found.mark_x, found.mark_y, found.mark_z
	if not (o and x and y and z) then
		warn(`modello {asset.Name}: mancano le tacche`)
		return
	end
	local alongX, alongY = x.Position - o.Position, y.Position - o.Position
	local scale = Meshes.mark / alongX.Magnitude
	local axes = CFrame.fromMatrix(Vector3.zero, alongX.Unit, alongY.Unit, (z.Position - o.Position).Unit)
	for _, name in names do
		local part = found[name]
		local model, index = string.match(name, "^(.+)_(%d+)$")
		local piece = model and Meshes.models[model] and Meshes.models[model][tonumber(index) :: number]
		if part and piece then
			local straight = part:Clone()
			local pet = string.find(name, "^pet_") ~= nil -- pezzi di Blender: tengono la texture
				or string.find(name, "^ownerfx_") ~= nil
				or ScenePieces.pieces[model :: string] ~= nil
			for _, child in straight:GetChildren() do
				if not (pet and child:IsA("SurfaceAppearance")) then
					child:Destroy()
				end
			end
			straight.Name = name
			straight.Size = part.Size * scale
			straight.CFrame = CFrame.new(piece[2], piece[3], piece[4]) * axes:Inverse() * part.CFrame.Rotation
			if pet then
				straight.DoubleSided = false -- il contorno è un guscio rovesciato dentro la stessa mesh
			else
				straight.TextureID = ""
			end
			straight.Anchored = true
			straight.CanCollide, straight.CanTouch, straight.CanQuery = false, false, false
			straight.Parent = folder
		end
	end
end

function Assets.begin(): () -> ()
	local folder = Instance.new("Folder")
	folder.Name = "Meshes"
	local waiting = #Meshes.assets
	for _, info in Meshes.assets do
		task.spawn(function()
			local asset = fetch(info.id)
			if asset then
				local names = { "mark_o", "mark_x", "mark_y", "mark_z" }
				for _, model in info.models do
					for index in Meshes.models[model] do
						table.insert(names, `{model}_{index}`)
					end
				end
				straighten(asset, names, folder)
				asset:Destroy()
			end
			waiting -= 1
		end)
	end
	local deadline = os.clock() + WAIT
	return function()
		while waiting > 0 and os.clock() < deadline do
			task.wait()
		end
		folder:SetAttribute("Count", #folder:GetChildren())
		folder.Parent = ReplicatedStorage
	end
end

function Assets.load()
	local finish = Assets.begin()
	finish()
end

return Assets
