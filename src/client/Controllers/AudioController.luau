--!strict
-- AudioController: Client-side audio management
-- Handles music, SFX, ambient sounds with crossfading and volume control

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local AudioController = {}

-- Sound groups
local musicGroup: SoundGroup = nil :: any
local sfxGroup: SoundGroup = nil :: any
local ambientGroup: SoundGroup = nil :: any

-- State
local currentMusic: Sound? = nil
local currentAmbient: Sound? = nil
local volumes = {
	master = 1,
	music = 0.5,
	sfx = 0.8,
	ambient = 0.6,
}

local function createSoundGroup(name: string, volume: number): SoundGroup
	local group = Instance.new("SoundGroup")
	group.Name = name
	group.Volume = volume
	group.Parent = SoundService
	return group
end

local function createSound(soundId: string, group: SoundGroup, properties: { [string]: any }?): Sound
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.SoundGroup = group
	if properties then
		for key, value in properties do
			(sound :: any)[key] = value
		end
	end
	sound.Parent = group
	return sound
end

function AudioController.Init(_player: Player)
	musicGroup = createSoundGroup("Music", volumes.music)
	sfxGroup = createSoundGroup("SFX", volumes.sfx)
	ambientGroup = createSoundGroup("Ambient", volumes.ambient)
end

function AudioController.Start()
	-- Nothing to start by default
end

-- Play a music track with crossfade
function AudioController.PlayMusic(soundId: string, fadeTime: number?)
	local duration = fadeTime or 1

	-- Fade out current music
	if currentMusic and currentMusic.IsPlaying then
		local oldMusic = currentMusic
		TweenService:Create(oldMusic, TweenInfo.new(duration), { Volume = 0 }):Play()
		task.delay(duration, function()
			oldMusic:Stop()
			oldMusic:Destroy()
		end)
	end

	-- Create and fade in new music
	local newMusic = createSound(soundId, musicGroup, {
		Volume = 0,
		Looped = true,
	})
	newMusic:Play()
	TweenService:Create(newMusic, TweenInfo.new(duration), { Volume = 1 }):Play()
	currentMusic = newMusic
end

-- Stop music with fade
function AudioController.StopMusic(fadeTime: number?)
	local duration = fadeTime or 1
	if currentMusic and currentMusic.IsPlaying then
		local music = currentMusic
		currentMusic = nil
		TweenService:Create(music, TweenInfo.new(duration), { Volume = 0 }):Play()
		task.delay(duration, function()
			music:Stop()
			music:Destroy()
		end)
	end
end

-- Play a one-shot sound effect
function AudioController.PlaySFX(soundId: string, properties: { [string]: any }?): Sound
	local sound = createSound(soundId, sfxGroup, properties)
	sound:Play()
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	return sound
end

-- Play a 3D positional sound effect
function AudioController.PlaySFX3D(soundId: string, parent: BasePart | Attachment, properties: { [string]: any }?): Sound
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.SoundGroup = sfxGroup
	sound.RollOffMinDistance = 10
	sound.RollOffMaxDistance = 100
	if properties then
		for key, value in properties do
			(sound :: any)[key] = value
		end
	end
	sound.Parent = parent
	sound:Play()
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	return sound
end

-- Set ambient sound (crossfades)
function AudioController.SetAmbient(soundId: string, fadeTime: number?)
	local duration = fadeTime or 2

	if currentAmbient and currentAmbient.IsPlaying then
		local oldAmbient = currentAmbient
		TweenService:Create(oldAmbient, TweenInfo.new(duration), { Volume = 0 }):Play()
		task.delay(duration, function()
			oldAmbient:Stop()
			oldAmbient:Destroy()
		end)
	end

	local newAmbient = createSound(soundId, ambientGroup, {
		Volume = 0,
		Looped = true,
	})
	newAmbient:Play()
	TweenService:Create(newAmbient, TweenInfo.new(duration), { Volume = 1 }):Play()
	currentAmbient = newAmbient
end

-- Volume control
function AudioController.SetVolume(category: string, volume: number)
	volume = math.clamp(volume, 0, 1)
	volumes[category] = volume

	if category == "music" and musicGroup then
		musicGroup.Volume = volume
	elseif category == "sfx" and sfxGroup then
		sfxGroup.Volume = volume
	elseif category == "ambient" and ambientGroup then
		ambientGroup.Volume = volume
	elseif category == "master" then
		SoundService.Volume = volume -- Roblox 2025+: SoundService has a Volume property
	end
end

function AudioController.GetVolume(category: string): number
	return volumes[category] or 1
end

return AudioController
