--!strict
-- Ciò che tutti vedono quando chi comanda usa il pannello: il messaggio in alto, gli effetti, il fascio di luce in piazza col tempo
-- che resta, e una sola icona piccola tra i bonus accesi, sotto i tasti. Qui sta anche la finestra per scrivere al creatore.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local TextService = game:GetService("TextService")

local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Parent.Effects)
local Hall = require(ReplicatedStorage.Shared.Hall)
local Net = require(ReplicatedStorage.Shared.Net)
local News = require(script.Parent.News)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local FAR = 60 -- dal centro della piazza al fascio
local FRESH = 15 -- secondi: oltre, chi entra non rivede l'annuncio
local BLUE, RED, GOLD = "39C6FF", "FF4D55", "FFCF08"

local Buffs = {}
Buffs.COLORS = { "FFFFFF", "FFCF08", "7CE82B", "39C6FF", "FF6FD8", "FF4D55" } -- i sei colori dei messaggi

Buffs.free = function(): boolean -- si può spostare il personaggio adesso? lo dice init
	return true
end

function Buffs.face(parent: Instance, userId: number, properties: { [string]: any }): ImageLabel
	local face = Ui.make("ImageLabel", properties, parent)
	face.BackgroundColor3 = Ui.NIGHT
	face.Image = `rbxthumb://type=AvatarHeadShot&id={userId}&w=150&h=150`
	Ui.round(face, 0.5, 2)
	return face
end

function Buffs.clock(seconds: number): string
	local left = math.max(0, math.ceil(seconds))
	return if left >= 3600
		then string.format("%d:%02d:%02d", left // 3600, left // 60 % 60, left % 60)
		else string.format("%d:%02d", left // 60, left % 60)
end

local function plain(words: string): string
	words = string.gsub(words, "&", "&amp;")
	words = string.gsub(words, "<", "&lt;")
	return (string.gsub(words, ">", "&gt;"))
end

local function chat(line: string)
	local channels = TextChatService:FindFirstChild("TextChannels")
	local channel = channels and channels:FindFirstChild("RBXGeneral")
	if channel and channel:IsA("TextChannel") then
		channel:DisplaySystemMessage(line)
	end
end

type Say = { text: string, by: number, name: string, role: string, seconds: number, color: string, ends: number? }

-- La riga in alto: faccia, ruolo, nome e parole. Grande e senza riquadro; una alla volta, mai insieme agli altri avvisi.
local queue: { Say } = {}
local showing = false
local function line(say: Say, words: string): (string, string)
	local tag, name = `[{say.role}]`, `{say.name}:`
	return `{tag} {name} {words}`,
		`<font color="#{if say.role == "OWNER" then RED else BLUE}">{tag}</font> ` .. `<font color="#{GOLD}">{plain(
			name
		)}</font> <font color="#{say.color}">{plain(words)}</font>`
end

local function step()
	local say = queue[1]
	if showing or not say then
		return
	end
	table.remove(queue, 1)
	showing = true
	while not Players.LocalPlayer:GetAttribute("Loaded") do
		Players.LocalPlayer:GetAttributeChangedSignal("Loaded"):Wait()
	end
	News.hold(true)
	local toast = Ui.gui:FindFirstChild("Toast") :: GuiObject?
	local patience = os.clock() + 2.5
	while toast and toast.Visible and os.clock() < patience do
		task.wait(0.1)
	end
	local screen = Ui.gui.AbsoluteSize
	local high = math.max(30, screen.Y * 0.07)
	local row: Frame = Ui.make("Frame", {
		Name = "StaffBanner",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.012 + Ui.topRoom),
		BackgroundTransparency = 1,
		ZIndex = 40,
	}, Ui.gui)
	Buffs.face(row, say.by, { Name = "Face", Size = UDim2.fromOffset(high, high) })
	local label = Ui.title(row, 0, 0, 1, 1)
	label.Name, label.RichText, label.AutoLocalize, label.TextScaled = "Words", true, false, false
	label.TextXAlignment = Enum.TextXAlignment.Left
	local function write(words: string)
		local bare, rich = line(say, words)
		local size = high * 0.82
		local wide = TextService:GetTextSize(bare, size, label.Font, Vector2.new(1e5, 1e5)).X
		local room = screen.X * 0.62 - high * 1.15
		label.TextSize = size * math.min(1, room / math.max(wide, 1))
		wide = math.min(wide, room) + 6
		row.Size = UDim2.fromOffset(high * 1.15 + wide, high)
		label.Position, label.Size = UDim2.fromOffset(high * 1.15, 0), UDim2.new(0, wide, 1, 0)
		label.Text = rich
	end
	if say.ends then
		local before = -1
		while row.Parent do
			local left = math.ceil(say.ends - workspace:GetServerTimeNow())
			if left <= 0 then
				break
			end
			if left ~= before then
				before = left
				write(tostring(left))
				if left <= 10 then
					Sound.play("tick", 1.2)
				end
			end
			task.wait(0.1)
		end
		Sound.play("event")
	end
	write(say.text)
	if not Ui.calm() then
		Ui.pop(row, 0.6, 0.35)
	end
	Sound.play("event")
	task.wait(say.seconds)
	row:Destroy()
	showing = false
	News.hold(false)
	step()
end

local function announce(say: Say)
	table.insert(queue, say)
	if #queue > 4 then
		table.remove(queue, 1)
	end
	task.spawn(step)
end

local VFX: { [string]: (Vector3) -> () } = {
	confetti = function(at)
		for index = -1, 1 do
			Effects.confetti(at + Vector3.new(index * 12, 6, index * 6), 1.6)
		end
	end,
	stars = function()
		News.rain()
	end,
	eclipse = function()
		Effects.eclipse()
	end,
}
for name, party in Effects.parties do
	local chosen: any
	for _, item in (Config.styles :: any).party do
		if item.id == name then
			chosen = item
		end
	end
	VFX[name] = function(at)
		party(at, 1, if chosen and chosen.colors then chosen.colors else { "FF4D8D", "FFD23F", "39E6FF" })
	end
end

Net.Staff.OnClientEvent:Connect(function(kind: string, value: any)
	if kind == "say" then
		local say: Say = {
			text = value.text,
			by = value.by,
			name = value.name,
			role = value.role,
			seconds = value.seconds,
			color = Buffs.COLORS[value.color] or "FFFFFF",
		}
		if value.style ~= "chat" then
			announce(say)
		end
		if value.style ~= "banner" then
			local _, rich = line(say, say.text)
			chat(rich)
		end
	elseif kind == "count" then
		announce({
			text = value.text,
			by = value.by,
			name = value.name,
			role = value.role,
			seconds = 5,
			color = "FFFFFF",
			ends = value.ends,
		})
	elseif kind == "vfx" and VFX[value.name] then
		if Ui.calm() then -- chi ha chiesto meno movimento non vede piogge né lampi
			return
		end
		local character, camera = Players.LocalPlayer.Character, workspace.CurrentCamera
		if character and camera then
			local look = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
			VFX[value.name](character:GetPivot().Position + look * 30 + Vector3.new(0, 10, 0))
			Sound.play("sparkle")
		end
	end
end)

-- I fasci in piazza: uno per potenziamento, sempre nello stesso posto, tra un museo e l'altro.
type Beam = { model: Model, time: TextLabel, buff: Rules.Buff }
local beams: { [string]: Beam } = {}

local function spot(index: number): CFrame
	return CFrame.Angles(0, (index - 0.5) * 2 * math.pi / Config.maxPlayers, 0) * CFrame.new(0, 0.9, FAR)
end

local function build(index: number, kind: typeof(Config.buffs[1]), buff: Rules.Buff): Beam
	local at, color = spot(index), Color3.fromHex(kind.color)
	local model = Instance.new("Model")
	model.Name = `Beam_{kind.id}`
	local function ring(name: string, radius: number, height: number, y: number, tint: string, clear: number): Part
		local part = Hall.decorative(Hall.disc(model, name, radius, height, at * CFrame.new(0, y, 0), tint))
		part.Transparency = clear
		return part
	end
	ring("Base", 7, 0.5, 0.2, "FFFFFF", 0).Material = Enum.Material.Marble
	ring("Machine", 5, 2, 1.4, kind.color, 0).Material = Enum.Material.SmoothPlastic
	ring("Top", 3.4, 1, 2.9, "FFFFFF", 0).Material = Enum.Material.Marble
	local light = ring("Light", 2.6, 150, 78, kind.color, 0.55)
	light.Material, light.CastShadow = Enum.Material.Neon, false
	ring("Heart", 1.1, 150, 78, color:Lerp(Ui.WHITE, 0.6):ToHex(), 0.35).Material = Enum.Material.Neon
	local anchor = Hall.decorative(Hall.disc(model, "Sign", 0.5, 0.5, at * CFrame.new(0, 13, 0), kind.color))
	anchor.Transparency = 1
	model.PrimaryPart = anchor
	local sign: BillboardGui = Ui.make("BillboardGui", {
		Size = UDim2.fromScale(26, 11),
		LightInfluence = 0,
		MaxDistance = 420,
		AlwaysOnTop = false,
		StudsOffset = Vector3.new(0, 0, 4),
	}, anchor)
	Buffs.face(sign, buff.by, {
		Position = UDim2.fromScale(0.13, 0.02),
		Size = UDim2.fromScale(0.32, 0.32),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
	})
	local by = Ui.text(sign, 0.3, 0, 0.6, 0.17)
	by.Text, by.TextXAlignment = "Activated by", Enum.TextXAlignment.Left
	local who = Ui.text(sign, 0.3, 0.17, 0.6, 0.17)
	who.Text, who.AutoLocalize, who.TextXAlignment = buff.name, false, Enum.TextXAlignment.Left
	local big = Ui.title(sign, 0, 0.38, 1, 0.38)
	big.Text, big.TextColor3 = `{kind.word} x{buff.factor}`, Ui.GOLD
	local time = Ui.title(sign, 0.2, 0.78, 0.6, 0.2)
	time.TextColor3 = color:Lerp(Ui.WHITE, 0.35)
	model.Parent = workspace
	return { model = model, time = time, buff = buff }
end

local function visit(index: number)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not character or not root or root.Anchored or not Buffs.free() then
		return
	end
	local to = spot(index)
	local stand = (to * CFrame.new(0, 3.2, 20)).Position
	character:PivotTo(CFrame.lookAt(stand, (to * CFrame.new(0, 3.2, 0)).Position))
	workspace.CurrentCamera.CFrame =
		CFrame.lookAt((to * CFrame.new(0, 12, 38)).Position, (to * CFrame.new(0, 11, 0)).Position)
	Sound.play("zoom")
end

function Buffs.read(kind: string): Rules.Buff?
	local buff = Rules.readBuff(workspace:GetAttribute(`Buff_{kind}`))
	return if buff and workspace:GetServerTimeNow() < buff.ends then buff else nil
end

local icon: TextButton?
local iconTime: TextLabel
local iconArt: Frame?
local iconCount: (string) -> ()
local shown = 0 -- quale potenziamento sta sull'icona: l'ultimo acceso

local function drawIcon()
	local latest, count = 0, 0
	for index, kind in Config.buffs do
		local beam = beams[kind.id]
		if beam then
			count += 1
			local top = Config.buffs[latest]
			if not top or beam.buff.at > beams[top.id].buff.at then
				latest = index
			end
		end
	end
	local shelf = Ui.gui:FindFirstChild("Boosts", true)
	if not icon and shelf then
		local made = Ui.button(shelf, "Buff", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Ui.GREEN)
		iconTime = Ui.title(made, 0.34, 0.14, 0.6, 0.72)
		iconTime.ZIndex = 4
		iconCount = Ui.badge(Ui.make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 2.2) }, made)) -- il tasto è basso: il numero si misura su un quadro più alto
		made.Activated:Connect(function()
			if shown > 0 then
				visit(shown)
			end
		end)
		icon = made
	end
	if not icon then
		return
	end
	icon.Visible = latest > 0
	iconCount(if count > 1 then tostring(count) else "")
	if latest ~= shown and latest > 0 then
		local kind = Config.buffs[latest]
		if iconArt then
			iconArt:Destroy()
		end
		iconArt = Ui.sticker(icon, kind.icon, "⭐", 0.17, 0.5, 1.1)
		icon.BackgroundColor3 = Color3.fromHex(kind.color):Lerp(Ui.DARK, 0.25)
		Ui.pop(icon, 0.4)
	end
	shown = latest
end

local function refresh(index: number, kind: typeof(Config.buffs[1]))
	local buff, old = Buffs.read(kind.id), beams[kind.id]
	Rules.setLive(kind.id, if buff then buff.factor else 1)
	if old and (not buff or old.buff.at ~= buff.at) then
		old.model:Destroy()
		beams[kind.id] = nil
	end
	if buff and not beams[kind.id] then
		beams[kind.id] = build(index, kind, buff)
		if workspace:GetServerTimeNow() - buff.at < FRESH then
			local words = Ui.translate(`x{buff.factor} {kind.word} for {math.round((buff.ends - buff.at) / 60)} min!`)
			local say: Say =
				{ text = words, by = buff.by, name = buff.name, role = buff.role, seconds = 6, color = GOLD }
			announce(say)
			local _, rich = line(say, words)
			chat(rich)
		end
	end
	drawIcon()
end

for index, kind in Config.buffs do
	workspace:GetAttributeChangedSignal(`Buff_{kind.id}`):Connect(function()
		refresh(index, kind)
	end)
	task.spawn(refresh, index, kind)
end
task.spawn(function()
	while true do
		for index, kind in Config.buffs do
			local beam = beams[kind.id]
			if beam then
				local left = beam.buff.ends - workspace:GetServerTimeNow()
				if left <= 0 then
					refresh(index, kind)
				else
					beam.time.Text = Buffs.clock(left)
					if index == shown and icon then
						iconTime.Text = beam.time.Text
					end
				end
			end
		end
		task.wait(0.25)
	end
end)

local answer: ((boolean, string) -> ())?
Net.Feedback.OnClientEvent:Connect(function(ok: boolean, message: string)
	if answer then
		answer(ok, message)
	end
end)

function Buffs.feedback()
	local panel = Ui.panel("FeedbackPanel", "FEEDBACK", Ui.BLUE, "icon_missions", "⭐")
	local field: TextBox = Ui.make("TextBox", {
		Name = "Message",
		Position = UDim2.fromScale(0.03, 0.2),
		Size = UDim2.fromScale(0.94, 0.42),
		BackgroundColor3 = Ui.DARK,
		TextColor3 = Ui.WHITE,
		Font = Enum.Font.FredokaOne,
		TextScaled = true,
		TextWrapped = true,
		MultiLine = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		PlaceholderText = "What would make the game better?",
		PlaceholderColor3 = Ui.GREY,
		Text = "",
		ClearTextOnFocus = false,
	}, panel)
	Ui.round(field, 0.1, 2)
	Ui.field(field)
	Ui.make("UITextSizeConstraint", { MaxTextSize = 34 }, field)
	Ui.make("UIPadding", {
		PaddingTop = UDim.new(0.06, 0),
		PaddingBottom = UDim.new(0.06, 0),
		PaddingLeft = UDim.new(0.02, 0),
		PaddingRight = UDim.new(0.02, 0),
	}, field)
	field:GetPropertyChangedSignal("Text"):Connect(function()
		local cut = utf8.offset(field.Text, 201)
		if cut and cut <= #field.Text then
			field.Text = string.sub(field.Text, 1, cut - 1)
		end
	end)
	local status = Ui.text(panel, 0.03, 0.66, 0.94, 0.09)
	status.Text = "Only the creator of the game reads it"
	local send = Ui.button(panel, "Send", UDim2.fromScale(0.3, 0.77), UDim2.fromScale(0.4, 0.19), Ui.GREEN)
	Ui.title(send, 0.06, 0.18, 0.88, 0.64).Text = "SEND"
	send.Activated:Connect(function()
		Net.Feedback:FireServer(field.Text)
	end)
	answer = function(ok, message)
		status.Text, status.TextColor3 = message, if ok then Ui.LIME else Ui.GOLD
		Sound.play(if ok then "buy" else "nope")
		if ok then
			field.Text = ""
		end
	end
	panel.Destroying:Once(function()
		answer = nil
	end)
end

return Buffs
