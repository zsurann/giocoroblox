--!strict
-- Free Icon Pack v3.1 di @gvesster. I PNG del gioco si decodificano una sola volta.
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Base64 = require(ReplicatedStorage.Shared.Base64)
local IconPack = require(ReplicatedStorage.Shared.IconPack)
local PngDecode = require(ReplicatedStorage.Shared.PngDecode)

local Icons = {}
local images: { [string]: Content } = {}
local previews: { [string]: Frame } = {}
local failed: { [string]: boolean } = {}

function Icons.has(name: string): boolean
	return IconPack.has(name)
end

-- Se Roblox nega EditableImage o finisce la memoria per le immagini, visualizza
-- un'anteprima dello stesso PNG con righe UIGradient (massimo 20 punti per riga).
local function preview(width: number, height: number, pixels: buffer): Frame
	local holder = Instance.new("Frame")
	holder.Name = "Preview"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromScale(1, 1)
	Instance.new("UIAspectRatioConstraint").Parent = holder
	local n = 20
	for y = 0, n - 1 do
		local colors, opacity = {}, {}
		local visible = false
		for x = 0, n - 1 do
			local u, v = math.floor((x + 0.5) * width / n), math.floor((y + 0.5) * height / n)
			local offset = (v * width + u) * 4
			local color = Color3.fromRGB(
				buffer.readu8(pixels, offset),
				buffer.readu8(pixels, offset + 1),
				buffer.readu8(pixels, offset + 2)
			)
			local alpha = buffer.readu8(pixels, offset + 3)
			visible = visible or alpha > 0
			table.insert(colors, ColorSequenceKeypoint.new(x / (n - 1), color))
			table.insert(opacity, NumberSequenceKeypoint.new(x / (n - 1), 1 - alpha / 255))
		end
		if visible then
			local strip = Instance.new("Frame")
			strip.BorderSizePixel = 0
			strip.Position = UDim2.fromScale(0, y / n)
			strip.Size = UDim2.fromScale(1, 1 / n)
			local gradient = Instance.new("UIGradient")
			gradient.Color = ColorSequence.new(colors)
			gradient.Transparency = NumberSequence.new(opacity)
			gradient.Parent = strip
			strip.Parent = holder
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
		previews[name] = preview(width, height, pixels)
	end
end

function Icons.draw(label: ImageLabel, name: string): boolean
	if not Icons.has(name) or failed[name] then
		return false
	end
	if label:GetAttribute("PackIcon") == name then
		return true
	end
	if not images[name] and not previews[name] and not pcall(loadIcon, name) then
		failed[name] = true
		return false
	end
	local old = label:FindFirstChild("Preview")
	if old then
		old:Destroy()
	end
	if images[name] then
		label.ImageContent = images[name]
	else
		label.Image = ""
		local copy = previews[name]:Clone()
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
