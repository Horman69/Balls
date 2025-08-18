-- 🔊 Модуль управления звуками v8.0 (PRODUCTION READY)
-- Централизованное управление всеми звуками в игре

local SoundManager = {}

-- === ПОДКЛЮЧЕНИЕ СЕРВИСОВ ===
local SoundService = game:GetService("SoundService")

-- === ЛОКАЛЬНЫЕ ПЕРЕМЕННЫЕ ===
local soundObjects = {}
local isSoundEnabled = true

-- === КОНФИГУРАЦИЯ ЗВУКОВ ===
local SOUND_CONFIG = {
	BUTTON_CLICK = {id = "rbxassetid://876939830", volume = 0.5},
	BALL_PICKUP = {id = "rbxassetid://70452176150315", volume = 0.6},
	BALL_SCORED = {id = "rbxassetid://18747232612", volume = 0.7},
	SYSTEM_OVERLOAD = {id = "rbxassetid://5137235943", volume = 0.8},
	CUBE_SPAWN = {id = "rbxassetid://9116394333", volume = 0.4},
	CUBE_PICKUP = {id = "rbxassetid://9116421051", volume = 0.6},
	GAME_BACKGROUND = {id = "rbxassetid://82080422089294", volume = 0.3, looped = true},
}

-- === ИНИЦИАЛИЗАЦИЯ ===
function SoundManager:Initialize()
	-- Очищаем старые звуки
	for _, sound in pairs(soundObjects) do
		if sound and sound.Parent then
			sound:Destroy()
		end
	end
	soundObjects = {}
	
	-- Создаем звуки из конфигурации
	for soundName, config in pairs(SOUND_CONFIG) do
		local sound = Instance.new("Sound")
		sound.Name = soundName
		sound.SoundId = config.id
		sound.Volume = config.volume
		sound.Parent = SoundService
		
		if config.looped then
			sound.Looped = true
		end
		
		soundObjects[soundName] = sound
	end
end

-- === ОСНОВНЫЕ ФУНКЦИИ ===
function SoundManager:PlaySound(soundName, customVolume)
	if not isSoundEnabled then return end
	
	local sound = soundObjects[soundName]
	if not sound then
		warn("❌ Звук не найден:", soundName)
		return
	end
	
	if customVolume then
		sound.Volume = customVolume
	end
	
	sound:Play()
end

-- === СПЕЦИАЛЬНЫЕ ФУНКЦИИ КУБОВ ===
function SoundManager:PlayCubeSpawn()
	self:PlaySound("CUBE_SPAWN")
end

function SoundManager:PlayCubePickup()
	self:PlaySound("CUBE_PICKUP")
end

-- === ОСТАЛЬНЫЕ ФУНКЦИИ ===
function SoundManager:PlayButtonClick()
	self:PlaySound("BUTTON_CLICK")
end

function SoundManager:PlayBallPickup()
	self:PlaySound("BALL_PICKUP")
end

function SoundManager:PlayBallScored()
	self:PlaySound("BALL_SCORED")
end

function SoundManager:PlaySystemOverload()
	self:PlaySound("SYSTEM_OVERLOAD")
end

function SoundManager:StartBackgroundMusic()
	if not isSoundEnabled then return end
	
	local sound = soundObjects["GAME_BACKGROUND"]
	if sound and not sound.IsPlaying then
		sound:Play()
	end
end

function SoundManager:StopBackgroundMusic()
	local sound = soundObjects["GAME_BACKGROUND"]
	if sound and sound.IsPlaying then
		sound:Stop()
	end
end

function SoundManager:PlayGameBackground()
	self:StartBackgroundMusic()
end

function SoundManager:IsBackgroundMusicPlaying()
	local sound = soundObjects["GAME_BACKGROUND"]
	return sound and sound.IsPlaying
end

function SoundManager:SetSoundEnabled(enabled)
	isSoundEnabled = enabled
	
	-- Если звуки отключены, останавливаем всё
	if not enabled then
		for _, sound in pairs(soundObjects) do
			if sound.IsPlaying then
				sound:Stop()
			end
		end
	end
end

function SoundManager:SetMasterVolume(volume)
	for _, sound in pairs(soundObjects) do
		local config = SOUND_CONFIG[sound.Name]
		if config then
			sound.Volume = config.volume * volume
		end
	end
end

function SoundManager:IsSoundEnabled()
	return isSoundEnabled
end

function SoundManager:GetLoadedSounds()
	local loadedSounds = {}
	for name, sound in pairs(soundObjects) do
		table.insert(loadedSounds, {
			name = name,
			id = sound.SoundId,
			volume = sound.Volume,
			isLoaded = sound.IsLoaded
		})
	end
	return loadedSounds
end

function SoundManager:GetSoundNames()
	local names = {}
	for name, _ in pairs(soundObjects) do
		table.insert(names, name)
	end
	return names
end

return SoundManager
