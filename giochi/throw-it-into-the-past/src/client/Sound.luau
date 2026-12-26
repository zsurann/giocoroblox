--!strict
-- I suoni del gioco: tutti ufficiali (Roblox, APM, Pro Sound Effects), gratuiti per ogni esperienza.

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

type Clip = { id: number, volume: number, speed: number? }
local CLIPS: { [string]: Clip } = {
	click = { id = 16480556621, volume = 0.5, speed = 1.3 },
	nope = { id = 16480580213, volume = 0.4, speed = 0.6 },
	buy = { id = 9113728625, volume = 0.7 },
	swing = { id = 9126229255, volume = 0.9, speed = 1.1 },
	zoom = { id = 9125648149, volume = 0.9, speed = 0.9 },
	boom = { id = 9043367506, volume = 0.8, speed = 0.8 },
	tunnel = { id = 108306323478967, volume = 0.6, speed = 1.2 },
	era = { id = 16480578434, volume = 0.45 },
	riser = { id = 16480577565, volume = 0.5 },
	copy = { id = 16480570986, volume = 0.7, speed = 1.3 },
	found = { id = 1840076509, volume = 0.6 },
	jackpot = { id = 1847213234, volume = 0.65 },
	sparkle = { id = 9125635426, volume = 0.8 },
	slam = { id = 9118617342, volume = 0.6, speed = 0.8 },
	crack = { id = 9113581977, volume = 0.8 },
	shatter = { id = 9114591552, volume = 0.9 },
	heart = { id = 9113041683, volume = 1 },
	tick = { id = 9113133643, volume = 0.45, speed = 1.2 },
	bell = { id = 9113416142, volume = 0.9, speed = 0.7 },
	rubble = { id = 9113219393, volume = 0.8 },
	event = { id = 9125635667, volume = 0.9 },
}

local Sound = {}

local effects = Instance.new("SoundGroup")
effects.Name = "Effects"
effects.Volume = 1
effects.Parent = SoundService
local sources: { [string]: Sound } = {}
for name, clip in CLIPS do
	local source = Instance.new("Sound")
	source.SoundGroup = effects
	source.Name = name
	source.SoundId = `rbxassetid://{clip.id}`
	source.Volume = clip.volume
	source.PlaybackSpeed = clip.speed or 1
	source.Parent = SoundService -- da qui Roblox lo scarica da solo: al primo uso è pronto
	sources[name] = source
end

-- Ogni suono parte da una copia, così due uguali possono sovrapporsi. `pitch` moltiplica la velocità, `loud` il volume.
function Sound.play(name: string, pitch: number?, loud: number?)
	local sound = sources[name]:Clone()
	sound.PlaybackSpeed *= pitch or 1
	sound.Volume *= loud or 1
	sound.PlayOnRemove = false
	sound.Parent = SoundService
	sound:Play()
	task.delay(8, sound.Destroy, sound)
end

-- La vibrazione di telefoni e controller, nei momenti forti. Chi non ce l'ha non sente nulla.
local haptics: { [string]: HapticEffect } = {}
local kinds: { [string]: Enum.HapticEffectType } = {
	tap = Enum.HapticEffectType.UIClick,
	hit = Enum.HapticEffectType.GameplayCollision,
	boom = Enum.HapticEffectType.GameplayExplosion,
}
for name, kind in kinds do
	local effect = Instance.new("HapticEffect")
	effect.Name = name
	effect.Type = kind
	effect.Parent = workspace
	haptics[name] = effect
end
function Sound.buzz(name: "tap" | "hit" | "boom")
	haptics[name]:Play()
end

local music = Instance.new("Sound")
music.Name = "Music"
music.SoundId = "rbxassetid://9047837288" -- Playful Promenade (APM)
music.Volume = 0
music.Looped = true
music.Parent = SoundService
music:Play()

local loudness, hushed = 0, 0
function Sound.volume(song: number, clips: number)
	loudness = 0.16 * song / 100
	music.Volume = if os.clock() < hushed then 0 else loudness
	effects.Volume = clips / 100
end

-- La musica tace di colpo per `seconds`, poi rientra piano.
function Sound.hush(seconds: number)
	hushed = os.clock() + seconds
	music.Volume = 0
	task.delay(seconds, function()
		if os.clock() >= hushed - 0.05 then
			TweenService:Create(music, TweenInfo.new(1.2), { Volume = loudness }):Play()
		end
	end)
end

return Sound
