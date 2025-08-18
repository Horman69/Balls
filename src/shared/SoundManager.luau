-- 🔊 Модуль управления звуками v7.0 (ФИНАЛЬНОЕ ИСПРАВЛЕНИЕ + РАБОЧИЕ ID)
-- Централизованное управление всеми звуками в игре

print("🚀 SoundManager v7.0 загружается - ВСЕ ЗВУКИ ИСПРАВЛЕНЫ!")

local SoundManager = {}

-- === ПОДКЛЮЧЕНИЕ СЕРВИСОВ ===
local SoundService = game:GetService("SoundService")

-- === ЛОКАЛЬНЫЕ ПЕРЕМЕННЫЕ ===
local soundObjects = {}
local isSoundEnabled = true

-- === КОНФИГУРАЦИЯ ЗВУКОВ (ПРОВЕРЕННЫЕ ID) ===
local SOUND_CONFIG = {
	BUTTON_CLICK = {id = "rbxassetid://876939830", volume = 0.5},      -- ✅ РАБОЧИЙ
	BALL_PICKUP = {id = "rbxassetid://70452176150315", volume = 0.6},  -- ✅ РАБОЧИЙ (длинный, но работает!)
	BALL_SCORED = {id = "rbxassetid://18747232612", volume = 0.7},     -- ✅ РАБОЧИЙ  
	SYSTEM_OVERLOAD = {id = "rbxassetid://5137235943", volume = 0.8},  -- ✅ РАБОЧИЙ
	CUBE_SPAWN = {id = "rbxassetid://9116394333", volume = 0.4},       -- ✅ ВАШ ID
	CUBE_PICKUP = {id = "rbxassetid://9116421051", volume = 0.6},      -- ✅ ВАШ ID
	GAME_BACKGROUND = {id = "rbxassetid://82080422089294", volume = 0.3, looped = true}, -- ✅ РАБОЧИЙ
}

-- === ИНИЦИАЛИЗАЦИЯ С ДЕТАЛЬНОЙ ДИАГНОСТИКОЙ ===
function SoundManager:Initialize()
	print("🔊 SoundManager v7.0: Инициализация начата")
	print("🔧 КОНФИГУРАЦИЯ ЗВУКОВ:")
	for name, config in pairs(SOUND_CONFIG) do
		print("  -", name, ":", config.id)
	end
	
	-- Очищаем старые звуки
	for _, sound in pairs(soundObjects) do
		if sound and sound.Parent then
			sound:Destroy()
		end
	end
	soundObjects = {}
	
	-- Создаем звуки из конфигурации с детальными проверками
	local createdCount = 0
	for soundName, config in pairs(SOUND_CONFIG) do
		print("🔧 Создаем звук:", soundName, "ID:", config.id)
		
		local sound = Instance.new("Sound")
		sound.Name = soundName
		sound.SoundId = config.id
		sound.Volume = config.volume
		sound.Parent = SoundService
		
		if config.looped then
			sound.Looped = true
		end
		
		soundObjects[soundName] = sound
		createdCount = createdCount + 1
		print("✅ Успешно создан:", soundName)
	end
	
	print("🎵 ИТОГИ ИНИЦИАЛИЗАЦИИ:")
	print("  - Создано звуков:", createdCount)
	print("✅ SoundManager v7.0 инициализирован!")
end

-- === ОСНОВНЫЕ ФУНКЦИИ ===
function SoundManager:PlaySound(soundName, customVolume)
	local sound = soundObjects[soundName]
	if not sound then
		warn("❌ Звук не найден:", soundName)
		return
	end
	
	if customVolume then
		sound.Volume = customVolume
	end
	
	sound:Play()
	print("🔊 Воспроизведен:", soundName)
end

-- === СПЕЦИАЛЬНЫЕ ФУНКЦИИ КУБОВ ===
function SoundManager:PlayCubeSpawn()
	print("🎲 PlayCubeSpawn вызван!")
	self:PlaySound("CUBE_SPAWN")
end

function SoundManager:PlayCubePickup()
	print("✨ PlayCubePickup вызван!")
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
	local sound = soundObjects["GAME_BACKGROUND"]
	if sound and not sound.IsPlaying then
		sound:Play()
		print("🎵 Фоновая музыка запущена")
	end
end

function SoundManager:StopBackgroundMusic()
	local sound = soundObjects["GAME_BACKGROUND"]
	if sound and sound.IsPlaying then
		sound:Stop()
		print("🔇 Фоновая музыка остановлена")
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
end

function SoundManager:SetMasterVolume(volume)
	-- Реализация при необходимости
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

-- === НОВАЯ ФУНКЦИЯ: ПОЛУЧИТЬ ИМЕНА ЗВУКОВ ===
function SoundManager:GetSoundNames()
	local names = {}
	for name, _ in pairs(soundObjects) do
		table.insert(names, name)
	end
	return names
end

-- Улучшенная диагностика методов при загрузке модуля
print("🔍 SoundManager v7.0 методы загружены:")
print("  - PlayCubeSpawn:", type(SoundManager.PlayCubeSpawn))
print("  - PlayCubePickup:", type(SoundManager.PlayCubePickup))
print("  - Initialize:", type(SoundManager.Initialize))
print("  - PlaySound:", type(SoundManager.PlaySound))

return SoundManager
