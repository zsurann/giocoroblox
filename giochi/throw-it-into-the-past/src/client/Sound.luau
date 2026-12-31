--!strict
-- Effetti, musica e ambienti: lavoro/suoni (PIANO.md, FONTI.md).

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

-- Un file, regioni separate da silenzio, vedi lavoro/suoni/FONTI.md.
local BANK = "rbxassetid://75618054466324"
local REGIONS: { [string]: { number } } = {
	click = { 0.14, 0.3, 0.4 },
	click2 = { 0.44, 0.6, 0.4 },
	click3 = { 0.74, 0.9, 0.4 },
	open = { 1.04, 1.34, 0.4 },
	close = { 1.48, 1.78, 0.4 },
	page = { 1.92, 2.1, 0.4 },
	switch = { 2.24, 2.506, 0.4 },
	action = { 2.646, 2.946, 0.45 },
	trade = { 3.086, 3.386, 0.4 },
	gear = { 3.526, 3.726, 0.4 },
	bag = { 3.866, 4.186, 0.4 },
	pet = { 4.326, 4.556, 0.4 },
	owner = { 4.696, 4.996, 0.4 },
	focus = { 5.136, 5.256, 0.36 },
	nope = { 5.396, 5.776, 0.45 },
	buy = { 5.916, 6.579, 0.6 },
	zoom = { 6.719, 8.18, 0.65 },
	boom = { 8.32, 9.54, 0.85 },
	tunnel = { 9.68, 12.551, 0.6 },
	era = { 12.691, 13.671, 0.45 },
	riser = { 13.811, 14.915, 0.55 },
	copy = { 15.055, 15.415, 0.45 },
	found = { 15.555, 16.992, 0.65 },
	jackpot = { 17.132, 19.9, 0.7 },
	sparkle = { 20.04, 21.481, 0.45 },
	slam = { 21.621, 22.171, 0.75 },
	crack = { 22.311, 22.858, 0.8 },
	shatter = { 22.998, 23.998, 0.65 },
	heart = { 24.138, 24.902, 0.9 },
	tick = { 25.042, 25.219, 0.45 },
	tick2 = { 25.359, 25.54, 0.45 },
	tick3 = { 25.68, 25.843, 0.45 },
	bell = { 25.983, 27.327, 0.5 },
	rubble = { 27.467, 29.101, 0.8 },
	event = { 29.241, 31.07, 0.7 },
	coin = { 31.21, 31.699, 0.4 },
	coin2 = { 31.839, 32.353, 0.4 },
	coin3 = { 32.493, 33.0, 0.4 },
	pop = { 33.14, 33.29, 0.55 },
	pop2 = { 33.43, 33.58, 0.55 },
	pop3 = { 33.72, 33.87, 0.55 },
	throw = { 34.01, 35.505, 0.7 },
	catch = { 35.645, 36.75, 0.85 },
	burst = { 36.89, 37.609, 0.65 },
	arrive = { 37.749, 38.919, 0.8 },
	grade = { 39.059, 40.279, 0.7 },
	hatch = { 40.419, 41.784, 0.75 },
	stop = { 41.924, 42.952, 0.8 },
	rewind = { 43.092, 43.777, 0.7 },
	digit = { 43.917, 44.097, 0.6 },
	digitlast = { 44.237, 45.467, 0.8 },
	birth1 = { 45.607, 46.986, 0.65 },
	birth2 = { 47.126, 48.73, 0.7 },
	birth3 = { 48.87, 50.988, 0.75 },
	birth4 = { 51.128, 53.782, 0.8 },
	birth5 = { 53.922, 57.128, 0.85 },
	birth6 = { 57.268, 61.231, 0.9 },
	prize = { 61.371, 62.849, 0.65 },
	crown = { 62.989, 65.008, 0.5 },
	chaos = { 65.148, 67.29, 0.85 },
}
-- Il lazo originale ha vinto il confronto diretto.
local KEPT = "rbxassetid://94685091406538"
local OLD: { [string]: { number } } = {
	swing = { 5.17, 5.63, 0.7 },
}
local MUSIC = 130430383169361 -- una sola musica per tutto il gioco

local Sound = {}
local categories = {
	{ "close", "close", "cancel", "back", "exit", "stop", "decline" },
	{ "page", "prev", "next", "page", "tab", "left", "right", "floor" },
	{ "switch", "toggle", "auto", "golden", "way", "mute", "enable", "disable" },
	{ "owner", "owner", "server", "moderate", "world", "players", "updateservers" },
	{ "trade", "trade", "gift", "accept", "send", "offer", "invite" },
	{ "pet", "pet", "pen", "feed", "equip", "guest", "creature" },
	{ "gear", "settings", "forge", "workshop", "upgrade", "train" },
	{ "bag", "bag", "inventory", "object", "shop", "buy" },
	{ "action", "throw", "confirm", "rebirth", "claim", "redeem", "collect", "launch" },
	{ "open", "menu", "book", "mission", "season", "voyage", "open", "explore", "info" },
}
function Sound.cue(name: string): string
	local key = string.lower(name)
	for _, group in categories do
		for i = 2, #group do
			if string.find(key, group[i], 1, true) then
				return group[1]
			end
		end
	end
	return "click"
end

local effects = Instance.new("SoundGroup")
effects.Name = "Effects"
effects.Volume = 1
effects.Parent = SoundService
-- Durante il caricamento usa gli effetti precedenti.
local reserve: { [string]: number } = {
	click = 105306727276038,
	nope = 108693286561938,
	buy = 135248382060905,
	swing = 77401636481687,
	zoom = 130254268301442,
	boom = 135844142346930,
	tunnel = 73481681419039,
	era = 124458117739617,
	riser = 79667458340602,
	copy = 80355892121616,
	found = 88120361461669,
	jackpot = 90098350763330,
	sparkle = 83714033493836,
	slam = 75922673679579,
	crack = 137282160931158,
	shatter = 104874835296657,
	heart = 76943328300925,
	tick = 121840735068473,
	bell = 130503498723218,
	rubble = 111355650880717,
	event = 114944213526066,
	coin = 85756507542982,
	pop = 91112438904505,
}
local sources: { [string]: Sound } = {}
local function add(name: string, bank: string, clip: { number })
	local source = Instance.new("Sound")
	source.SoundGroup = effects
	source.Name = name
	source.SoundId = bank
	source.PlaybackRegionsEnabled = true
	source.PlaybackRegion = NumberRange.new(clip[1], clip[2])
	source.Volume = clip[3]
	source.Parent = SoundService -- da qui Roblox lo scarica da solo: al primo uso è pronto
	sources[name] = source
end
for name, clip in REGIONS do
	add(name, BANK, clip)
end
for name, clip in OLD do
	add(name, KEPT, clip)
end
-- Ogni suono parte da una copia, così due uguali possono sovrapporsi. `pitch` moltiplica la velocità, `loud` il volume.
-- Chi ha le varianti `nome2`, `nome3` le alterna.
local turn: { [string]: number } = {}
function Sound.play(name: string, pitch: number?, loud: number?): Sound
	local pick = name
	if sources[name .. "2"] then
		turn[name] = (turn[name] or 0) % 3 + 1
		if turn[name] > 1 then
			pick = name .. turn[name]
		end
	end
	local source = sources[pick]
	local sound = source:Clone()
	local old = reserve[pick]
	local ready = source.IsLoaded or not old
	if not ready then
		sound.PlaybackRegionsEnabled = false
		sound.SoundId = "rbxassetid://" .. tostring(old)
	end
	sound.PlaybackSpeed *= pitch or 1
	sound.Volume *= loud or 1
	sound.PlayOnRemove = false
	sound.Parent = SoundService
	sound.TimePosition = if ready then source.PlaybackRegion.Min else 0
	sound:Play()
	task.delay(8, sound.Destroy, sound)
	return sound
end

-- Lo stesso suono nel mondo, attaccato a un pezzo: lo sente solo chi è vicino.
function Sound.near(name: string, at: BasePart)
	local sound = Sound.play(name)
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance, sound.RollOffMaxDistance = 8, 45
	sound.Parent = at
end

-- Il lancio o la presa se la banca è pronta; se no `old`, alla velocità `pitch` di sempre.
function Sound.moment(name: string, old: string, pitch: number)
	local source = sources[name]
	if source and source.IsLoaded then
		Sound.play(name)
	else
		Sound.play(old, pitch)
	end
end

-- L'ambiente (Ambient), vedi lavoro/suoni/FONTI.md. Un numero 0 si salta.
-- I letti girano senza stacco, uno per file: { numero, volume }. I suoni brevi stanno tutti in una banca, come gli effetti.
Sound.beds = {
	plaza = { 88930051640439, 0.3 },
	water = { 98630452323441, 0.4 },
	portal = { 115991859688061, 0.32 },
	space = { 93669325309473, 0.3 },
	lava = { 85261132044047, 0.3 },
	dino = { 97277056377020, 0.3 },
	ice = { 89056280750283, 0.3 },
	atlantis = { 110102994746012, 0.3 },
	pharaoh = { 84193979709692, 0.3 },
	viking = { 85849194945088, 0.3 },
	castle = { 112589630772770, 0.3 },
	samurai = { 103738051925848, 0.3 },
	pirate = { 81689728430386, 0.3 },
	grandpa = { 137346508143826, 0.3 },
	neon = { 112028124440738, 0.3 },
	robot = { 110274613466839, 0.3 },
	mars = { 81515786258202, 0.3 },
	["end"] = { 104388290988484, 0.3 },
} :: { [string]: { number } }
Sound.wild = {
	id = 127321353608972,
	clips = {
		chirp1 = { 0.14, 0.42, 0.4 },
		chirp2 = { 0.56, 0.99, 0.4 },
		chirp3 = { 1.13, 1.615, 0.36 },
		chirp4 = { 1.755, 2.315, 0.36 },
		rustle1 = { 2.455, 2.836, 0.4 },
		rustle2 = { 2.976, 3.484, 0.4 },
		rustle3 = { 3.624, 4.456, 0.4 },
		creak1 = { 4.596, 5.437, 0.32 },
		creak2 = { 5.577, 6.473, 0.32 },
		flap = { 6.613, 7.203, 0.45 },
		splash = { 7.343, 8.677, 0.4 },
		gust = { 8.817, 10.117, 0.45 },
		knock = { 10.257, 10.787, 0.45 },
	} :: { [string]: { number } },
}

-- Un suono d'ambiente vuoto, fermo, che segue il volume degli effetti. Chi lo chiede lo riusa e lo toglie.
function Sound.ambient(parent: Instance): Sound
	local sound = Instance.new("Sound")
	sound.SoundGroup = effects
	sound.Name = "Ambient"
	sound.Volume = 0
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance, sound.RollOffMaxDistance = 14, 130
	sound.Parent = parent
	return sound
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
