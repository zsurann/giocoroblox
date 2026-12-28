--!strict
-- Accanto alla colonna dei tasti: i potenziamenti accesi, con i secondi che restano, e ogni tanto un'offerta sola, quando serve
-- davvero (recinto pieno, soldi che non bastano). Si chiude con un tocco e da sola; mai due di fila, mai la stessa due volte.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Rules = require(ReplicatedStorage.Shared.Rules)
local ShopPanel = require(script.Parent.ShopPanel)
local Sound = require(script.Parent.Sound)
local Ui = require(script.Parent.Ui)

local PAUSE, MOST, STAY = 600, 3, 15 -- secondi tra due offerte, quante al massimo per partita, quanto resta

local Offers = {}
local home: Frame
local pills: { [string]: { frame: Frame, label: TextLabel } } = {}
local card: Frame?
local seen: { [string]: boolean } = {}
local count, last = 0, -math.huge
local current: Rules.Save?

-- `column` è la colonna dei tasti a sinistra: ciò che sta qui entra ed esce con lei.
function Offers.start(column: Frame)
	home = column
	local shelf = Ui.make("Frame", { -- in fila verso il basso, solo quelli accesi: in alto al centro ci sono gli avvisi
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(1.12, 0),
		Size = UDim2.fromScale(1.5, 0.34),
	}, column)
	Ui.make("UIListLayout", { Padding = UDim.new(0.05, 0), SortOrder = Enum.SortOrder.Name }, shelf)
	for _, product in Config.products do
		local kind = product.boost or if product.everyone then "everyone" else nil
		if kind then
			local frame = Ui.make("Frame", {
				Name = `Boost_{kind}`,
				Size = UDim2.fromScale(1, 0.29),
				BackgroundColor3 = if kind == "luck" then Ui.PURPLE elseif kind == "everyone" then Ui.TEAL else Ui.GREEN,
				Visible = false,
			}, shelf) :: Frame
			Ui.round(frame, 0.5, 2.5)
			Ui.sticker(frame, product.icon, product.emoji, 0.14, 0.5, 1.2)
			local label = Ui.title(frame, 0.27, 0.12, 0.68, 0.76)
			pills[kind] = { frame = frame, label = label }
		end
	end
	task.spawn(function()
		while column.Parent do
			Offers.tick()
			task.wait(1)
		end
	end)
end

function Offers.tick()
	local save = current
	for kind, pill in pills do
		local left = if kind == "everyone"
			then math.max(0, (tonumber(workspace:GetAttribute("ServerLuck")) or 0) - workspace:GetServerTimeNow())
			elseif save then ShopPanel.left(save, kind, ShopPanel.receivedAt)
			else 0
		if left > 0 and not pill.frame.Visible then
			Ui.pop(pill.frame, 0.3, 0.4)
		end
		pill.frame.Visible = left > 0
		pill.label.Text = `{if kind == "everyone" then "ALL " else ""}x{Config.boost.factor}  {ShopPanel.clock(left)}`
	end
end

function Offers.update(save: Rules.Save)
	current = save
	Offers.tick()
end

local function close()
	if card then
		card:Destroy()
		card = nil
	end
end

local function offer(id: string, why: string, name: string, what: string, icon: string, emoji: string)
	if card or seen[id] or count >= MOST or os.clock() - last < PAUSE then
		return
	end
	seen[id], count, last = true, count + 1, os.clock()
	local frame = Ui.make("Frame", {
		Name = "Offer",
		Position = UDim2.fromScale(1.12, 0.37),
		Size = UDim2.fromScale(2.9, 0.47),
		BackgroundColor3 = Ui.NIGHT,
		ZIndex = 6,
	}, home) :: Frame
	card = frame
	Ui.round(frame, 0.12, 3)
	local reason = Ui.text(frame, 0.05, 0.05, 0.7, 0.17)
	reason.Text, reason.TextColor3 = why, Ui.GOLD
	Ui.sticker(frame, icon, emoji, 0.16, 0.42, 0.42)
	Ui.title(frame, 0.32, 0.23, 0.42, 0.17).Text = name
	Ui.text(frame, 0.32, 0.4, 0.62, 0.15).Text = what
	ShopPanel.buyButton(frame, id, 0.05, 0.57, 0.9, 0.38)(false)
	local cross = Ui.button(frame, "OfferClose", UDim2.fromScale(0.77, -0.08), UDim2.fromScale(0.26, 0.42), Ui.RED)
	Ui.symbol(Ui.title(cross, 0.1, 0.16, 0.8, 0.66), "X")
	cross.Activated:Connect(close)
	Ui.pop(frame, 0.3, 0.4)
	Sound.play("click", 1.3)
	task.delay(STAY, function()
		if card == frame then
			close()
		end
	end)
end

-- Il recinto è pieno e una creatura resta fuori: il posto in più.
function Offers.penFull(save: Rules.Save)
	for _, id in { "starter", "vip" } do
		for _, pass in Config.passes do
			if pass.id == id and pass.asset ~= 0 and not Rules.owns(save, id) then
				local slots = if id == "vip" then Config.vip.slots else Config.starter.slots
				offer(
					id,
					"Your pen is full!",
					pass.name,
					`+{slots} pen slot{if slots > 1 then "s" else ""}`,
					pass.icon,
					pass.emoji
				)
				return
			end
		end
	end
end

-- Mancano dei soldi: il pacco più piccolo che basta.
function Offers.shortOf(save: Rules.Save, missing: number)
	for _, product in Config.products do
		if product.income and product.asset ~= 0 and Rules.packCash(save, product.income) >= missing then
			offer(product.id, "Need more cash?", product.name, product.text, product.icon, product.emoji)
			return
		end
	end
end

return Offers
