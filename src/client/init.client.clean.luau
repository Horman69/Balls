-- 🖥️ Клиентская часть игры "Лови шарики" v6.0
print("🖥️ Клиент v6.0 загружен для:", game.Players.LocalPlayer.Name)

-- === СЕРВИСЫ ===
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")  
local TweenService = game:GetService("TweenService")

-- === МОДУЛИ ===
local shared = ReplicatedStorage:WaitForChild("shared")
local SoundManager = require(shared:WaitForChild("SoundManager"))

print("🔍 ДИАГНОСТИКА SoundManager:")
print("  - PlayCubeSpawn:", type(SoundManager.PlayCubeSpawn))
print("  - PlayCubePickup:", type(SoundManager.PlayCubePickup))

-- ИНИЦИАЛИЗАЦИЯ
SoundManager:Initialize()

-- === СОБЫТИЯ ===
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local UpdateUIEvent = RemoteEvents:WaitForChild("UpdateUI")
local GameEndedEvent = RemoteEvents:WaitForChild("GameEnded")

-- === ПЕРЕМЕННЫЕ ===
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

print("✅ Клиент полностью загружен!")

-- ОБРАБОТКА ЗВУКОВ
local PlaySoundEvent = RemoteEvents:WaitForChild("PlaySound")
PlaySoundEvent.OnClientEvent:Connect(function(soundName)
	print("🔊 Клиент получил звуковое событие:", soundName)
	
	if soundName == "CUBE_SPAWN" then
		print("🎲 Обработка CUBE_SPAWN")
		if SoundManager.PlayCubeSpawn then
			SoundManager:PlayCubeSpawn()
		else
			warn("❌ PlayCubeSpawn не найден!")
		end
	elseif soundName == "CUBE_PICKUP" then  
		print("✨ Обработка CUBE_PICKUP")
		if SoundManager.PlayCubePickup then
			SoundManager:PlayCubePickup()
		else
			warn("❌ PlayCubePickup не найден!")
		end
	elseif soundName == "BALL_PICKUP" then
		SoundManager:PlayBallPickup()
	elseif soundName == "BALL_SCORED" then
		SoundManager:PlayBallScored()
	elseif soundName == "SYSTEM_OVERLOAD" then
		SoundManager:PlaySystemOverload()
	elseif soundName == "START_BACKGROUND_MUSIC" then
		SoundManager:StartBackgroundMusic()
	elseif soundName == "STOP_BACKGROUND_MUSIC" then
		SoundManager:StopBackgroundMusic()
	end
end)

print("🔊 Обработчик звуков подключен")
