--!strict
-- L'obiettivo della cinepresa, uguale per ogni scena (Cinematic.shoot): respiro a mano, inclinazione in curva,
-- scia di movimento, messa a fuoco sul soggetto, colore della scena. Gli stacchi li riconosce da solo.

local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local Alive = require(script.Parent.Alive)

local WHITE = Color3.new(1, 1, 1)
local PAUSE = 0.25 -- secondi senza riprese: quella dopo è una scena nuova
local CUT, WHIP = 80, 0.8 -- uno stacco: la camera salta di tanti studs o gira di tanti radianti in un fotogramma
local MOST = 11 -- la sfocatura più forte: oltre non si capisce più cosa succede

type Mood = { saturation: number, contrast: number, brightness: number, tint: number }
local MOODS: { [string]: Mood } = {
	hush = { saturation = 0, contrast = 0.12, brightness = -0.03, tint = 0.2 }, -- il fiato sospeso: tutto prende il colore del segreto
	burst = { saturation = 0.3, contrast = 0.07, brightness = 0, tint = 0.06 }, -- il colpo di scena: si riaccendono di colpo
	-- il mondo si oscura e brilla solo ciò che conta: chi lancia, il Portale
	dusk = { saturation = 0.12, contrast = 0.2, brightness = -0.13, tint = 0.22 },
	travel = { saturation = 0.18, contrast = 0.07, brightness = 0, tint = 0.1 },
	aim = { saturation = 0.04, contrast = 0.12, brightness = -0.07, tint = 0.08 }, -- il lazo: la piazza fa un passo indietro
	present = { saturation = 0.22, contrast = 0.05, brightness = 0, tint = 0 }, -- il cielo vero, limpido
	grab = { saturation = 0.05, contrast = 0.2, brightness = -0.12, tint = 0.38 }, -- la presa: un solo colore freddo e scuro
	haul = { saturation = 0.12, contrast = 0.24, brightness = -0.15, tint = 0.12 }, -- il recupero: tutto buio, calda solo la corda
}

local Lens = {
	calm = GuiService.ReducedMotionEnabled, -- chi ha chiesto meno movimento: camera ferma e niente scie
}
GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
	Lens.calm = GuiService.ReducedMotionEnabled
end)

local blur = Instance.new("BlurEffect")
blur.Name, blur.Size, blur.Enabled = "LensBlur", 0, false
blur.Parent = Lighting
local depth = Instance.new("DepthOfFieldEffect")
depth.Name, depth.Enabled = "LensFocus", false
depth.Parent = Lighting
local grade = Instance.new("ColorCorrectionEffect")
grade.Name = "LensGrade"
-- La correzione permanente è già in Lighting.Grade. LensGrade aggiunge solo effetti di scena.
local daylight = { saturation = 0, contrast = 0, brightness = 0, tint = 0 }
grade.Saturation, grade.Contrast, grade.Brightness = daylight.saturation, daylight.contrast, daylight.brightness
grade.Parent = Lighting

local last, lastAt = CFrame.identity, -math.huge
local pulse, swing, bank = 0, 0, 0 -- colpo di sfocato, scia del movimento, inclinazione
local open, distance = 0, 40 -- quanto è aperto il diaframma, dov'è il fuoco
local easing: Tween?

-- Un colpo di sfocato che si riassorbe: porte, impatti.
function Lens.pulse(size: number)
	pulse = math.max(pulse, math.min(size, MOST))
end

-- Il colore della scena; senza `mood` torna ai colori della piazza.
function Lens.look(mood: string?, color: Color3?, seconds: number?)
	local goal = if mood then MOODS[mood] else daylight
	TweenService:Create(grade, TweenInfo.new(seconds or 0.4), {
		Saturation = goal.saturation,
		Contrast = goal.contrast,
		Brightness = goal.brightness,
		TintColor = WHITE:Lerp(color or WHITE, goal.tint),
	}):Play()
end

-- Effetto vertigine: di quanto va cambiata la distanza perché il soggetto resti grande uguale mentre lo zoom passa da `from` a `to`.
function Lens.dolly(from: number, to: number): number
	return if Lens.calm then 1 else math.tan(math.rad(from) / 2) / math.tan(math.rad(to) / 2)
end

-- Una ripresa. Restituisce dove mettere davvero la camera. `focus` è il soggetto da tenere a fuoco, se c'è.
function Lens.shot(frame: CFrame, focus: Vector3?): CFrame
	local now = os.clock()
	local step = math.max(now - lastAt, 1 / 240)
	local turned = math.acos(math.clamp(frame.LookVector:Dot(last.LookVector), -1, 1))
	local cut = step > PAUSE or (frame.Position - last.Position).Magnitude > CUT or turned > WHIP
	if cut then
		if step <= PAUSE then
			Lens.pulse(9) -- lo stacco si nasconde nella scia, come nei video
		end
		step, swing, bank = 1 / 60, 0, 0
	else
		swing += (math.clamp((turned / step - 2.2) * 2, 0, 7) - swing) * math.min(1, step * 14)
		local side = last:VectorToObjectSpace(frame.LookVector).X / step
		bank += (math.clamp(-side * 0.035, -0.07, 0.07) - bank) * math.min(1, step * 5)
	end
	last, lastAt = frame, now
	pulse *= math.exp(-7 * math.min(step, 0.1))

	if easing then
		easing:Cancel()
		easing = nil
	end
	local rich = not Alive.light -- con la grafica leggera restano solo camera e colori
	local size = if rich and not Lens.calm then math.max(pulse, swing) else 0
	blur.Enabled = size > 0.6
	blur.Size = size

	open += ((if focus and rich then 1 else 0) - open) * math.min(1, step * 6)
	if focus then
		local far = (focus - frame.Position).Magnitude
		distance = if cut then far * 0.45 else distance + (far - distance) * math.min(1, step * 5)
	end
	depth.Enabled = open > 0.03
	depth.FocusDistance = math.clamp(distance, 0, 200)
	depth.InFocusRadius = math.clamp(distance * 0.35 + 5, 5, 50)
	depth.FarIntensity, depth.NearIntensity = 0.32 * open, 0.18 * open

	if Lens.calm then
		return frame
	end
	return frame
		* CFrame.Angles(
			math.noise(now * 0.7, 3) * 0.012,
			math.noise(now * 0.6, 7) * 0.014,
			math.noise(now * 0.5, 11) * 0.01 + bank
		)
end

-- Le riprese sono finite: tutto torna nitido e neutro.
function Lens.rest()
	pulse, swing, bank, open, lastAt = 0, 0, 0, 0, -math.huge
	depth.Enabled = false
	Lens.look(nil)
	blur.Enabled = not Alive.light and not Lens.calm
	blur.Size = 8 -- anche il ritorno al gioco è uno stacco morbido
	local tween = TweenService:Create(blur, TweenInfo.new(0.35), { Size = 0 })
	easing = tween
	tween.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed then
			blur.Enabled = false
		end
	end)
	tween:Play()
end

return Lens
