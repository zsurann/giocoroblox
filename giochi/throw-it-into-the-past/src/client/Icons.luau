--!strict
-- Free Icon Pack v3.1 di @gvesster. I PNG del gioco si decodificano una sola volta.
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Base64 = require(ReplicatedStorage.Shared.Base64)
local IconPack = require(ReplicatedStorage.Shared.IconPack)
local PngDecode = require(ReplicatedStorage.Shared.PngDecode)

local Icons = {}
local images: { [string]: Content } = {}
local rasters: { [string]: Frame } = {}
local failed: { [string]: boolean } = {}

function Icons.has(name: string): boolean
	return IconPack.has(name)
end

-- Senza EditableImage, conserva tutte le righe e tutti i cambi di colore
-- del PNG. Una sequenza Roblox può contenere al massimo 20 punti.
local function raster(width: number, height: number, pixels: buffer): Frame
	local holder = Instance.new("Frame")
	holder.Name = "Raster"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromScale(1, 1)
	Instance.new("UIAspectRatioConstraint").Parent = holder
	for y = 0, height - 1 do
		local row = y * width
		local x = 0
		while x < width do
			if buffer.readu8(pixels, 4 * (row + x) + 3) == 0 then
				x += 1
				continue
			end
			local first = x
			local samples = { x }
			-- Estremi dei tratti uniformi, senza saltare i dettagli di un pixel.
			while x + 1 < width and #samples < 18 do
				local at = 4 * (row + x)
				if buffer.readu8(pixels, at + 7) == 0 then
					break
				end
				if buffer.readu32(pixels, at) ~= buffer.readu32(pixels, at + 4) then
					if samples[#samples] ~= x then
						table.insert(samples, x)
					end
					table.insert(samples, x + 1)
				end
				x += 1
			end
			if samples[#samples] ~= x then
				table.insert(samples, x)
			end
			local strip = Instance.new("Frame")
			strip.BorderSizePixel = 0
			strip.Position = UDim2.fromScale(first / width, y / height)
			strip.Size = UDim2.fromScale((x - first + 1) / width, 1 / height)
			local colors, alpha = {}, {}
			for i, column in samples do
				local at = 4 * (row + column)
				local c = Color3.fromRGB(
					buffer.readu8(pixels, at),
					buffer.readu8(pixels, at + 1),
					buffer.readu8(pixels, at + 2)
				)
				local a = 1 - buffer.readu8(pixels, at + 3) / 255
				local t = if i == 1 then 0 elseif i == #samples then 1 else (column - first + 0.5) / (x - first + 1)
				table.insert(colors, ColorSequenceKeypoint.new(t, c))
				table.insert(alpha, NumberSequenceKeypoint.new(t, a))
				if #samples == 1 then
					table.insert(colors, ColorSequenceKeypoint.new(1, c))
					table.insert(alpha, NumberSequenceKeypoint.new(1, a))
				end
			end
			local gradient = Instance.new("UIGradient")
			gradient.Color = ColorSequence.new(colors)
			gradient.Transparency = NumberSequence.new(alpha)
			gradient.Parent = strip
			strip.Parent = holder
			x += 1
		end
	end
	return holder
end

local function loadIcon(name: string)
	local bytes = Base64.decode(IconPack.encoded(name) or "") or error(name)
	local width, height, pixels = PngDecode.decode(bytes)
	local ok, content = pcall(function(): Content
		local image = AssetService:CreateEditableImage({ Size = Vector2.new(width, height) })
		image:WritePixelsBuffer(Vector2.zero, Vector2.new(width, height), pixels)
		return Content.fromObject(image)
	end)
	if ok then
		images[name] = content
	else
		rasters[name] = raster(width, height, pixels)
	end
end

function Icons.draw(label: ImageLabel, name: string): boolean
	if not Icons.has(name) or failed[name] then
		return false
	end
	if label:GetAttribute("PackIcon") == name then
		return true
	end
	if not images[name] and not rasters[name] and not pcall(loadIcon, name) then
		failed[name] = true
		return false
	end
	local old = label:FindFirstChild("Raster")
	if old then
		old:Destroy()
	end
	if images[name] then
		label.ImageContent = images[name]
	else
		label.Image = ""
		local copy = rasters[name]:Clone()
		for _, strip in copy:GetChildren() do
			if strip:IsA("Frame") then
				strip.BackgroundColor3 = label.ImageColor3
			end
		end
		copy.Parent = label
	end
	label:SetAttribute("PackIcon", name)
	return true
end

return Icons
