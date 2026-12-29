--!strict
-- Effetti sintetizzati da lavoro/suoni/effects.py.

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

-- Un file, regioni separate da silenzio. Solo gli effetti usano questa banca.
local BANK = "rbxassetid://94685091406538"
local REGIONS: { [string]: { number } } = {
	click = { 0.14, 0.33, 0.4 },
	open = { 0.47, 0.66, 0.36 },
	close = { 0.8, 0.99, 0.36 },
	page = { 1.13, 1.32, 0.36 },
	switch = { 1.46, 1.65, 0.36 },
	action = { 1.79, 1.98, 0.36 },
	trade = { 2.12, 2.31, 0.36 },
	gear = { 2.45, 2.64, 0.36 },
	bag = { 2.78, 2.97, 0.36 },
	pet = { 3.11, 3.3, 0.36 },
	owner = { 3.44, 3.63, 0.36 },
	focus = { 3.77, 3.96, 0.36 },
	nope = { 4.1, 4.42, 0.45 },
	buy = { 4.56, 5.03, 0.6 },
	swing = { 5.17, 5.63, 0.7 },
	zoom = { 5.77, 6.62, 0.7 },
	boom = { 6.76, 8.09, 0.85 },
	tunnel = { 8.23, 9.91, 0.55 },
	era = { 10.05, 10.68, 0.4 },
	riser = { 10.82, 11.9, 0.55 },
	copy = { 12.04, 12.38, 0.45 },
	found = { 12.52, 13.2, 0.65 },
	jackpot = { 13.34, 14.86, 0.7 },
	sparkle = { 15.0, 15.64, 0.45 },
	slam = { 15.78, 16.33, 0.75 },
	crack = { 16.47, 16.88, 0.8 },
	shatter = { 17.02, 18.02, 0.65 },
	heart = { 18.16, 18.78, 0.9 },
	tick = { 18.92, 19.021, 0.45 },
	bell = { 19.161, 20.241, 0.5 },
	rubble = { 20.381, 21.721, 0.8 },
	event = { 21.861, 22.731, 0.7 },
	coin = { 22.871, 23.251, 0.4 },
	pop = { 23.391, 23.541, 0.55 },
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
-- Finché la banca privata non è caricata, usa i precedenti effetti autorizzati.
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
-- Tre suoni CC0 di SFXMint, banca costruita da lavoro/suoni/sfxmint.py. id 0 = non caricata: suonano gli effetti di prima.
Sound.mint = {
	id = 105557222612383,
	clips = {
		throw = { 0.14, 0.86, 0.65 },
		catch = { 1, 1.66, 0.93 },
		burst = { 1.8, 2.41, 0.6 },
	} :: { [string]: { number } },
}
if Sound.mint.id ~= 0 then
	for name, clip in Sound.mint.clips do
		add(name, `rbxassetid://{Sound.mint.id}`, clip)
	end
end

-- Ogni suono parte da una copia, così due uguali possono sovrapporsi. `pitch` moltiplica la velocità, `loud` il volume.
function Sound.play(name: string, pitch: number?, loud: number?)
	local source = sources[name]
	local sound = source:Clone()
	local ready = source.IsLoaded
	if not ready then
		sound.PlaybackRegionsEnabled = false
		sound.SoundId = "rbxassetid://" .. tostring(reserve[name] or reserve.click)
	end
	sound.PlaybackSpeed *= pitch or 1
	sound.Volume *= loud or 1
	sound.PlayOnRemove = false
	sound.Parent = SoundService
	sound.TimePosition = if ready then source.PlaybackRegion.Min else 0
	sound:Play()
	task.delay(8, sound.Destroy, sound)
end

-- Il suono di SFXMint se la sua banca è pronta; se no `old`, alla velocità `pitch` di sempre.
function Sound.moment(name: string, old: string, pitch: number)
	local source = sources[name]
	if source and source.IsLoaded then
		Sound.play(name)
	else
		Sound.play(old, pitch)
	end
end

-- L'ambiente (Ambient), sintetizzato da lavoro/suoni/ambiente.py. Un numero 0 si salta.
-- I letti girano senza stacco, uno per file: { numero, volume }. I suoni brevi stanno tutti in una banca, come gli effetti.
Sound.beds = {
	plaza = { 105328910224393, 0.3 },
	water = { 102896267534659, 0.4 },
	portal = { 127259845238803, 0.32 },
	space = { 127111029545313, 0.3 },
	lava = { 134619735593081, 0.3 },
	dino = { 94752409147717, 0.3 },
	ice = { 115675081812176, 0.3 },
	atlantis = { 86217568026016, 0.3 },
	pharaoh = { 90780566317620, 0.3 },
	viking = { 120725051791933, 0.3 },
	castle = { 118835289190618, 0.3 },
	samurai = { 104141927007601, 0.3 },
	pirate = { 128354623894745, 0.3 },
	grandpa = { 101983827292997, 0.3 },
	neon = { 91053383629340, 0.3 },
	robot = { 87843648666194, 0.3 },
	mars = { 119961807773922, 0.3 },
	["end"] = { 115750163491972, 0.3 },
} :: { [string]: { number } }
Sound.wild = {
	id = 102485355859486,
	clips = {
		chirp1 = { 0.14, 0.42, 0.4 },
		chirp2 = { 0.56, 0.99, 0.4 },
		chirp3 = { 1.13, 1.615, 0.36 },
		chirp4 = { 1.755, 2.315, 0.36 },
		rustle1 = { 2.455, 2.836, 0.4 },
		rustle2 = { 2.976, 3.484, 0.4 },
		rustle3 = { 3.624, 3.956, 0.4 },
		creak1 = { 4.096, 4.646, 0.32 },
		creak2 = { 4.786, 5.486, 0.32 },
		flap = { 5.626, 6.216, 0.45 },
		splash = { 6.356, 6.716, 0.4 },
		gust = { 6.856, 8.156, 0.45 },
		knock = { 8.296, 8.606, 0.45 },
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
