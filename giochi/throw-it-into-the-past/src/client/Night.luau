--!strict
-- Notte al museo: a metà di ogni periodo tra due eventi cala la notte, uguale per tutti. Il sole tramonta in pochi secondi,
-- escono le lucciole e i reperti scendono a passeggiare (Effects.walk). Tocca solo ora e tinta: il resto della luce è di altri.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alive = require(script.Parent.Alive)
local Effects = require(script.Parent.Effects)
local Hud = require(script.Parent.Hud)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Sound = require(script.Parent.Sound)

local DAY, CALM = Lighting.ClockTime, Lighting.ExposureCompensation
local MOONLIGHT = Color3.fromHex("AFC0FF")

local tint = Instance.new("ColorCorrectionEffect")
tint.Name = "Night"
tint.Enabled = false
tint.Parent = Lighting

local meadow = Instance.new("Part")
meadow.Name = "Fireflies"
meadow.Size = Vector3.new(120, 12, 120)
meadow.Transparency = 1
meadow.Anchored = true
meadow.CanCollide, meadow.CanTouch, meadow.CanQuery = false, false, false
meadow.Parent = workspace
local fireflies = Instance.new("ParticleEmitter")
fireflies.Enabled = false
fireflies.Texture = "rbxasset://textures/particles/sparkles_main.dds"
fireflies.Color = ColorSequence.new(Color3.fromHex("FFF27A"), Color3.fromHex("9CFF6B"))
fireflies.LightEmission, fireflies.LightInfluence = 0.5, 0
fireflies.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.3, 0.9),
	NumberSequenceKeypoint.new(0.6, 0.35),
	NumberSequenceKeypoint.new(0.8, 0.9),
	NumberSequenceKeypoint.new(1, 0),
})
fireflies.Lifetime = NumberRange.new(4, 7)
fireflies.Speed = NumberRange.new(0.6, 2)
fireflies.SpreadAngle = Vector2.new(180, 180)
Alive.detail(meadow, function(full)
	fireflies.Rate = if full then 22 else 5
end)
fireflies.Parent = meadow

local shown = 0 -- quanto è notte sullo schermo
local dark = false
RunService.RenderStepped:Connect(function()
	local now = workspace:GetServerTimeNow()
	local camera = workspace.CurrentCamera
	local away = camera ~= nil and math.abs(camera.CFrame.Position.Y) > 1000 -- i viaggi hanno il loro cielo
	local night, falling = Rules.night(now)
	local share = if away then 0 else night
	if share ~= shown then
		shown = share
		-- la sera va avanti fino a mezzanotte, l'alba da mezzanotte al giorno dopo: il sole non torna mai indietro
		Lighting.ClockTime = (if falling then DAY + (24 - DAY) * share else DAY * (1 - share)) % 24
		Lighting.ExposureCompensation = CALM + 0.5 * share -- di notte si deve ancora vedere dove si va
		tint.Enabled = share > 0
		tint.TintColor = Color3.new(1, 1, 1):Lerp(MOONLIGHT, share)
	end
	local character = Players.LocalPlayer.Character
	if share > 0 and character then
		meadow.CFrame = CFrame.new(character:GetPivot().Position + Vector3.new(0, 5, 0))
	end
	fireflies.Enabled = share > 0.6
	local asleep = night < 0.6
	if dark == asleep then
		dark = not asleep
		Effects.walking = dark
		if dark then
			Hud.toast("NIGHT AT THE MUSEUM! Downstairs your finds are waking up...")
			Sound.play("bell", 0.8, 0.8)
		end
	end
end)

-- Una scena o una visita ha rimesso l'ora che aveva trovato: intanto può essere calata la notte.
return {
	refresh = function()
		shown = -1
	end,
}
