--!strict
-- La pelle 3D dell'interfaccia: pezzi di un solo foglio reso in Blender (art/ui3d, lavoro/UI3D.md).
-- Finché il foglio non è arrivato si vede la versione piatta: nessun tasto resta mai invisibile.
local ContentProvider = game:GetService("ContentProvider")

local Chrome = require(script.Parent.Chrome)

local Skin = {}
local DARK = Color3.fromHex("1B1433") -- il bordo di sempre (Ui.DARK)
local FLAT = "Flat" -- attributo: un ornamento della versione piatta, che il 3D sostituisce
local FINE = 0.29 -- quanto è fine il disegno rispetto allo schermo
local SLIM = 0.72 -- i bordi fermi occupano al massimo questa parte del pezzo: i tasti piccoli restano colore, non cornice

local ready = false
local waiting: { () -> () } = {}
local function whenReady(action: () -> ())
	if ready then
		task.spawn(action)
	else
		table.insert(waiting, action)
	end
end

local function unit(): number
	local camera = workspace.CurrentCamera
	return if camera then math.clamp(camera.ViewportSize.Y / 420, 0.7, 2.6) else 1
end

function Skin.cut(image: ImageLabel, name: string)
	local piece = Chrome.pieces[name]
	image.ImageRectOffset = Vector2.new(piece[1], piece[2])
	image.ImageRectSize = Vector2.new(piece[3], piece[4])
	if piece[5] then
		image.SliceCenter = Rect.new(piece[5], piece[6], piece[3] - piece[7], piece[4] - piece[8])
	end
end

-- Un pezzo grande quanto `parent`. `fine`: spessore dei bordi (1 = quello dei tasti).
function Skin.put(parent: Instance, name: string, layer: number, fine: number?): ImageLabel
	local piece = Chrome.pieces[name]
	local image = Instance.new("ImageLabel")
	image.Name = "Skin"
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.ZIndex = layer
	image.Image = Chrome.sheet
	image:SetAttribute("Still", true)
	Skin.cut(image, name)
	if piece[5] then
		image.ScaleType = Enum.ScaleType.Slice
		-- i bordi fermi non devono mai essere più grandi del pezzo: si accavallerebbero
		local function fit()
			local size = image.AbsoluteSize
			local scale = math.min(
				unit() * FINE * (fine or 1),
				size.X * SLIM / (piece[5] + piece[7]),
				size.Y * SLIM / (piece[6] + piece[8])
			)
			if scale > 0 and math.abs(scale - image.SliceScale) > 0.01 then
				image.SliceScale = scale
			end
		end
		image:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		fit()
	else
		image.ScaleType = Enum.ScaleType.Fit
	end
	image.Parent = parent
	return image
end

-- Toglie dalla vista la versione piatta di `target`: fondo, bordo scuro e ornamenti.
-- Il bordo torna quando ha un altro colore: è così che le finestre segnano la casella scelta.
local function undress(target: GuiObject)
	target.BackgroundTransparency = 1
	for _, child in target:GetChildren() do
		if child:GetAttribute(FLAT) then
			if child:IsA("GuiObject") then
				child.Visible = false
			end
		elseif child:IsA("UIStroke") and child.Name ~= "Rim" then
			local function mark()
				child.Enabled = child.Color ~= DARK
			end
			child:GetPropertyChangedSignal("Color"):Connect(mark)
			mark()
		end
	end
end

function Skin.flat(target: Instance)
	target:SetAttribute(FLAT, true)
end

-- La faccia prende il colore di `target` e la sua sfumatura vera (campioni di colore, cieli): quelle di solo rilievo sono Flat.
local function follow(face: ImageLabel, target: GuiObject)
	local function tint()
		face.ImageColor3 = target.BackgroundColor3
	end
	target:GetPropertyChangedSignal("BackgroundColor3"):Connect(tint)
	tint()
	local function take(child: Instance)
		if child:IsA("UIGradient") and not child:GetAttribute(FLAT) then
			child.Parent = face
		end
	end
	target.ChildAdded:Connect(function(child)
		task.defer(take, child)
	end)
	for _, child in target:GetChildren() do
		take(child)
	end
end

-- Veste `target` con `<kind>_faccia`, tinta come il suo BackgroundColor3 (che resta quello da cambiare), e `<kind>_orlo` d'oro.
-- Restituisce la funzione che lo preme e lo rilascia.
function Skin.dress(target: GuiObject, kind: string, fine: number?): (down: boolean) -> ()
	local face: ImageLabel?, rim: ImageLabel?
	local pressed = `{kind}_giu`
	local shift: UIPadding?
	whenReady(function()
		if not target.Parent or target.BackgroundTransparency >= 1 then -- chi è voluto invisibile resta invisibile
			return
		end
		undress(target)
		local front = Skin.put(target, `{kind}_faccia`, -2, fine)
		face, rim = front, Skin.put(target, `{kind}_orlo`, -1, fine)
		follow(front, target)
	end)
	return function(down)
		local front, edge = face, rim
		if not front or not edge or not Chrome.pieces[`{pressed}_faccia`] then
			return
		end
		Skin.cut(front, if down then `{pressed}_faccia` else `{kind}_faccia`)
		Skin.cut(edge, if down then `{pressed}_orlo` else `{kind}_orlo`)
		-- anche ciò che sta sul tasto scende con la faccia
		local pad = shift or Instance.new("UIPadding")
		shift = pad
		local drop = if down then 0.07 else 0
		pad.PaddingTop, pad.PaddingBottom = UDim.new(drop, 0), UDim.new(-drop, 0)
		pad.Parent = target
		local back = UDim2.fromScale(0, -drop)
		front.Position, edge.Position = back, back
	end
end

-- Un pezzo solo (casella, nastro, tubo...) al posto del fondo piatto. `tinted`: segue BackgroundColor3.
function Skin.back(target: GuiObject, name: string, fine: number?, tinted: boolean?)
	whenReady(function()
		if target.Parent and target.BackgroundTransparency == 0 then
			undress(target)
			local made = Skin.put(target, name, -2, fine)
			if tinted then
				follow(made, target)
			end
		end
	end)
end

Skin.whenReady = whenReady

task.spawn(function()
	local probe = Instance.new("ImageLabel")
	probe.Image = Chrome.sheet
	local pause = 1
	while not ready do
		local fine = false
		pcall(function()
			ContentProvider:PreloadAsync({ probe }, function(_: string, status: Enum.AssetFetchStatus)
				fine = status == Enum.AssetFetchStatus.Success
			end)
		end)
		if fine then
			ready = true
		else
			task.wait(pause)
			pause = math.min(pause * 2, 20)
		end
	end
	probe:Destroy()
	for _, action in waiting do
		task.spawn(action)
	end
	table.clear(waiting)
end)

return Skin
