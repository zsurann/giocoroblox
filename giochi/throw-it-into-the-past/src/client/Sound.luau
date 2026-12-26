--!strict
-- I suoni del gioco: composti e suonati da lavoro/suoni (tutti in do maggiore, così stanno bene insieme) e caricati per questo gioco.

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

type Clip = { id: number, volume: number }
local CLIPS: { [string]: Clip } = {
	click = { id = 105306727276038, volume = 0.4 },
	nope = { id = 108693286561938, volume = 0.45 },
	buy = { id = 135248382060905, volume = 0.6 },
	swing = { id = 77401636481687, volume = 0.7 },
	zoom = { id = 130254268301442, volume = 0.7 },
	boom = { id = 135844142346930, volume = 0.85 },
	tunnel = { id = 73481681419039, volume = 0.55 },
	era = { id = 124458117739617, volume = 0.4 },
	riser = { id = 79667458340602, volume = 0.55 },
	copy = { id = 80355892121616, volume = 0.45 },
	found = { id = 88120361461669, volume = 0.65 },
	jackpot = { id = 90098350763330, volume = 0.7 },
	sparkle = { id = 83714033493836, volume = 0.45 },
	slam = { id = 75922673679579, volume = 0.75 },
	crack = { id = 137282160931158, volume = 0.8 },
	shatter = { id = 104874835296657, volume = 0.65 },
	heart = { id = 76943328300925, volume = 0.9 },
	tick = { id = 121840735068473, volume = 0.45 },
	bell = { id = 130503498723218, volume = 0.5 },
	rubble = { id = 111355650880717, volume = 0.8 },
	event = { id = 114944213526066, volume = 0.7 },
	coin = { id = 85756507542982, volume = 0.4 },
	pop = { id = 91112438904505, volume = 0.55 },
}
local MUSIC = 130430383169361 -- una sola musica per tutto il gioco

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

local function song(name: string, id: number): Sound
	local track = Instance.new("Sound")
	track.Name = name
	track.SoundId = `rbxassetid://{id}`
	track.Volume = 0
	track.Looped = true
	track.Parent = SoundService
	return track
end
local music = song("Music", MUSIC)
music:Play()

local loudness, hushed = 0, 0
function Sound.volume(level: number, clips: number)
	loudness = 0.2 * level / 100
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
