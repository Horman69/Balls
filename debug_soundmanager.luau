-- Диагностика SoundManager
local SoundManager = require(script.Parent.src.shared.SoundManager)

print("=== ДИАГНОСТИКА SoundManager ===")
print("1. Тип модуля:", type(SoundManager))

print("\n2. Все методы в модуле:")
for name, value in pairs(SoundManager) do
	print("  ", name, ":", type(value))
end

print("\n3. Конкретные методы:")
print("  PlayCubeSpawn:", type(SoundManager.PlayCubeSpawn))
print("  PlayCubePickup:", type(SoundManager.PlayCubePickup))
print("  Initialize:", type(SoundManager.Initialize))

print("\n4. Пробуем инициализировать...")
SoundManager:Initialize()

print("\n5. После инициализации:")
print("  PlayCubeSpawn:", type(SoundManager.PlayCubeSpawn))
print("  PlayCubePickup:", type(SoundManager.PlayCubePickup))
