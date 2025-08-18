-- ⚽ Модуль системы шариков
-- Отвечает за: создание, спавн, управление шариками по ТЗ

local BallSystem = {}

-- === ПОДКЛЮЧЕНИЕ СЕРВИСОВ ===
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

-- === ПОДКЛЮЧЕНИЕ КОНФИГУРАЦИИ ===
local GameConfig = require(script.Parent.Parent.GameConfig)

-- === ЛОКАЛЬНЫЕ ПЕРЕМЕННЫЕ ===
local activeBalls = {}
local spawnConnection = nil
local isSpawning = false
local ballSpawnPoints = {}

-- === ИНИЦИАЛИЗАЦИЯ ===

function BallSystem:Initialize()
	print("🚀 BallSystem: Инициализация с режимом:", GameConfig.BALL_SPAWN_MODE)
	
	if GameConfig.BALL_SPAWN_MODE == "POINTS" then
		-- Режим точек - ищем точки спавна
		local foundPoints = self:findSpawnPoints()
		if not foundPoints then
			warn("⚠️ BallSystem: Точки спавна не найдены! Переключение на режим AREA")
			GameConfig.BALL_SPAWN_MODE = "AREA"
		else
			print("✅ BallSystem: Режим POINTS активирован с", #ballSpawnPoints, "точками")
		end
	end
	
	if GameConfig.BALL_SPAWN_MODE == "AREA" then
		-- Режим области - создаем виртуальную область спавна
		local areaSize = GameConfig.SPAWN_AREA_SIZE
		print("✅ BallSystem: Режим AREA активирован")
		print("📏 Размер области спавна:", areaSize.X .. "x" .. areaSize.Z, "на высоте", GameConfig.SPAWN_AREA_HEIGHT)
		
		-- НЕ создаем визуальную зону - используем готовые блоки
		-- self:CreateSpawnAreaVisualization()
	end
	
	return true
end

function BallSystem:findSpawnPoints()
	local spawnFolder = workspace:FindFirstChild("BallSpawnPoints")
	if not spawnFolder then
		warn("❌ BallSystem: Не найдена папка BallSpawnPoints в Workspace")
		return false
	end

	ballSpawnPoints = {}
	for _, spawnPoint in pairs(spawnFolder:GetChildren()) do
		if spawnPoint:IsA("BasePart") then
			table.insert(ballSpawnPoints, spawnPoint.Position)
		end
	end

	print("📍 BallSystem: Найдено", #ballSpawnPoints, "точек спавна")
	return #ballSpawnPoints > 0
end

-- === СОЗДАНИЕ КУБОВ СПОСОБНОСТЕЙ ===

function BallSystem:CreatePowerCube(position)
	local cube = Instance.new("Part")
	cube.Name = "PowerCube"
	cube.Shape = Enum.PartType.Block
	cube.Size = GameConfig.CUBE_SIZE
	cube.Anchored = false
	cube.CanCollide = true
	cube.Position = position or self:GetRandomSpawnPosition()
	cube.Material = Enum.Material.Neon
	cube.BrickColor = BrickColor.new("Bright yellow")  -- Золотистый цвет для выделения
	
	-- Применяем текстуру знака вопроса на все стороны
	local decals = {
		"Front", "Back", "Left", "Right", "Top", "Bottom"
	}
	
	for _, face in pairs(decals) do
		local decal = Instance.new("Decal")
		decal.Texture = GameConfig.CUBE_TEXTURE
		decal.Face = Enum.NormalId[face]
		decal.Parent = cube
	end
	
	-- Добавляем светящийся эффект
	local pointLight = Instance.new("PointLight")
	pointLight.Color = Color3.fromRGB(255, 255, 0)
	pointLight.Brightness = 1
	pointLight.Range = 10
	pointLight.Parent = cube
	
	print("🎲 BallSystem: Куб способностей создан")
	
	cube.Parent = workspace.GameArea
	table.insert(activeBalls, cube)  -- Используем тот же массив для упрощения
	
	-- Автоудаление через 25 секунд (чуть быстрее чем шарики)
	Debris:AddItem(cube, 25)
	
	-- Мониторинг падения
	local fallCheckConnection
	fallCheckConnection = RunService.Heartbeat:Connect(function()
		if cube and cube.Parent and cube.Position.Y < -10 then
			fallCheckConnection:Disconnect()
			self:RemoveBall(cube)
			if GameConfig.DEBUG_MODE then
				print("🗑️ Куб способностей упал под карту и удален")
			end
		elseif not cube or not cube.Parent then
			fallCheckConnection:Disconnect()
		end
	end)
	
	-- Убираем из списка при уничтожении
	cube.AncestryChanged:Connect(function()
		if not cube.Parent then
			self:RemoveBall(cube)
		end
	end)
	
	-- Регистрируем куб в CollisionHandler для обработки столкновений
	if _G.RegisterPowerCube then
		_G.RegisterPowerCube(cube)
	end

	if GameConfig.DEBUG_MODE then
		print("🎲 Создан куб способностей на позиции:", cube.Position)
	end
	
	-- Воспроизводим звук появления куба для всех игроков
	local RemoteEvents = ReplicatedStorage:FindFirstChild("RemoteEvents")
	if RemoteEvents then
		local PlaySoundEvent = RemoteEvents:FindFirstChild("PlaySound")
		if PlaySoundEvent then
			PlaySoundEvent:FireAllClients("CUBE_SPAWN")
		end
	end
	
	return cube
end

-- === СОЗДАНИЕ ШАРИКОВ ===

function BallSystem:CreateBall(position)
	local ball = Instance.new("Part")
	ball.Name = "GameBall"
	ball.Shape = Enum.PartType.Ball
	ball.Size = GameConfig.BALL_SIZE
	ball.Anchored = false  -- ВАЖНО: выключаем Anchored для физики
	ball.CanCollide = true
	ball.Position = position or self:GetRandomSpawnPosition()
	
	-- Случайные материалы для разнообразия
	local materials = {
		Enum.Material.Neon,
		Enum.Material.ForceField, 
		Enum.Material.Glass,
		Enum.Material.Ice,
		Enum.Material.Marble
	}
	ball.Material = materials[math.random(1, #materials)]
	ball.BrickColor = BrickColor.Random()
	
	-- Случайный размер для разнообразия (±20%)
	local sizeVariation = math.random(80, 120) / 100
	ball.Size = GameConfig.BALL_SIZE * sizeVariation

	-- Естественная физика Roblox - шар просто падает вниз
	-- Никаких дополнительных сил или принудительного движения!
	
	print("⚽ BallSystem: Шарик создан с естественной физикой")

	ball.Parent = workspace.GameArea
	table.insert(activeBalls, ball)

	-- Автоудаление через 30 секунд (оптимизация)
	Debris:AddItem(ball, 30)

	-- Мониторинг падения под карту (оптимизировано)
	local fallCheckConnection
	fallCheckConnection = RunService.Heartbeat:Connect(function()
		if ball and ball.Parent and ball.Position.Y < -10 then
			fallCheckConnection:Disconnect()
			self:RemoveBall(ball)
			if GameConfig.DEBUG_MODE then
				print("🗑️ Шарик упал под карту и удален")
			end
		elseif not ball or not ball.Parent then
			fallCheckConnection:Disconnect()
		end
	end)

	-- Убираем из списка при уничтожении
	ball.AncestryChanged:Connect(function()
		if not ball.Parent then
			for i, activeBall in pairs(activeBalls) do
				if activeBall == ball then
					table.remove(activeBalls, i)
					break
				end
			end
		end
	end)

	-- Регистрируем шарик в системе столкновений
	if _G.RegisterBall then
		_G.RegisterBall(ball)
	end

	if GameConfig.DEBUG_MODE then
		print("⚽ Создан шарик на позиции:", ball.Position)
	end

	return ball
end

function BallSystem:GetRandomSpawnPosition()
	-- Проверяем режим спавна из конфигурации
	if GameConfig.BALL_SPAWN_MODE == "POINTS" then
		-- Режим точек - спавн из предустановленных точек
		if #ballSpawnPoints > 0 then
			local randomPoint = ballSpawnPoints[math.random(1, #ballSpawnPoints)]
			return randomPoint
		else
			warn("⚠️ BallSystem: Режим POINTS выбран, но точки спавна не найдены! Переключение на режим AREA")
			GameConfig.BALL_SPAWN_MODE = "AREA"
		end
	end
	
	-- Режим области - случайный спавн в заданной области
	if GameConfig.BALL_SPAWN_MODE == "AREA" then
		local spawnArea = GameConfig.SPAWN_AREA_SIZE
		local spawnHeight = GameConfig.SPAWN_AREA_HEIGHT
		
		local randomX = math.random(-spawnArea.X/2, spawnArea.X/2)
		local randomZ = math.random(-spawnArea.Z/2, spawnArea.Z/2)
		
		print("🎲 BallSystem: Спавн в режиме AREA на позиции:", randomX, spawnHeight, randomZ)
		return Vector3.new(randomX, spawnHeight, randomZ)
	end
	
	-- Fallback - если режим не распознан
	warn("❌ BallSystem: Неизвестный режим спавна:", GameConfig.BALL_SPAWN_MODE, "- используется режим AREA")
	local randomX = math.random(-GameConfig.FIELD_SIZE/2, GameConfig.FIELD_SIZE/2)
	local randomZ = math.random(-GameConfig.FIELD_SIZE/2, GameConfig.FIELD_SIZE/2)
	return Vector3.new(randomX, GameConfig.FIELD_HEIGHT, randomZ)
end

-- === УПРАВЛЕНИЕ СПАВНОМ ===

function BallSystem:StartSpawning()
	if isSpawning then
		print("⚠️ BallSystem: Спавн уже активен")
		return
	end

	print("🚀 BallSystem: Запуск спавна шариков")

	-- Инициализируем систему, если еще не сделано
	self:Initialize()

	isSpawning = true

	spawnConnection = task.spawn(function()
		while isSpawning do
			-- Определяем что создать: куб или шарик
			if GameConfig.POWER_CUBES_ENABLED and math.random(1, 100) <= GameConfig.CUBE_SPAWN_CHANCE then
				self:CreatePowerCube()
				print("🎲 BallSystem: Заспавнен куб способностей")
			else
				self:CreateBall()
			end
			task.wait(GameConfig.BALL_SPAWN_INTERVAL)
		end
	end)
end

function BallSystem:StopSpawning()
	if not isSpawning then
		return
	end

	print("⏹️ BallSystem: Остановка спавна шариков")
	isSpawning = false

	if spawnConnection then
		task.cancel(spawnConnection)
		spawnConnection = nil
	end
end

-- === УПРАВЛЕНИЕ АКТИВНЫМИ ШАРИКАМИ ===

function BallSystem:GetActiveBalls()
	return activeBalls
end

function BallSystem:GetActiveBallCount()
	return #activeBalls
end

function BallSystem:RemoveBall(ball)
	if ball and ball.Parent then
		ball:Destroy()
	end

	for i, activeBall in pairs(activeBalls) do
		if activeBall == ball then
			table.remove(activeBalls, i)
			break
		end
	end
end

function BallSystem:ClearAllBalls()
	print("🧹 BallSystem: Очистка всех шариков")

	for _, ball in pairs(activeBalls) do
		if ball and ball.Parent then
			ball:Destroy()
		end
	end

	activeBalls = {}
end

-- === СБРОС СИСТЕМЫ ===

function BallSystem:Reset()
	print("🔄 BallSystem: Сброс системы")

	self:StopSpawning()
	self:ClearAllBalls()

	isSpawning = false
end

-- === ВИЗУАЛИЗАЦИЯ ОБЛАСТИ СПАВНА ===

function BallSystem:CreateSpawnAreaVisualization()
	-- Визуализация отключена - используем готовые блоки в игре
	if GameConfig.DISABLE_WORKSPACE_CREATION then
		print("🚫 BallSystem: Создание визуализации отключено - используем готовые блоки")
		return
	end
	
	-- Удаляем предыдущую визуализацию
	local existingArea = workspace:FindFirstChild("SpawnAreaVisualization")
	if existingArea then
		existingArea:Destroy()
	end
	
	local areaSize = GameConfig.SPAWN_AREA_SIZE
	local spawnHeight = GameConfig.SPAWN_AREA_HEIGHT
	
	-- Создаем полупрозрачную платформу для визуализации
	local visualPart = Instance.new("Part")
	visualPart.Name = "SpawnAreaVisualization"
	visualPart.Size = areaSize
	visualPart.Position = Vector3.new(0, spawnHeight - areaSize.Y/2, 0)
	visualPart.Material = Enum.Material.ForceField
	visualPart.BrickColor = BrickColor.new("Bright green")
	visualPart.Transparency = 0.8  -- Еще более прозрачная
	visualPart.CanCollide = false
	visualPart.Anchored = true
	visualPart.Parent = workspace
	
	print("🟢 BallSystem: Создана чистая визуализация области спавна")
end

-- === УПРАВЛЕНИЕ РЕЖИМАМИ ===

function BallSystem:SetSpawnMode(mode)
	local validModes = {"POINTS", "AREA"}
	
	if not table.find(validModes, mode) then
		warn("❌ BallSystem: Неверный режим спавна:", mode, "Доступные:", table.concat(validModes, ", "))
		return false
	end
	
	print("🔄 BallSystem: Смена режима спавна с", GameConfig.BALL_SPAWN_MODE, "на", mode)
	GameConfig.BALL_SPAWN_MODE = mode
	
	-- Переинициализация с новым режимом
	self:Initialize()
	
	return true
end

function BallSystem:GetCurrentMode()
	return GameConfig.BALL_SPAWN_MODE
end

-- === ОТЛАДКА ===

function BallSystem:GetStatus()
	return {
		isSpawning = isSpawning,
		activeBallsCount = #activeBalls,
		spawnPointsCount = #ballSpawnPoints
	}
end

function BallSystem:SpawnTestBall()
	local ball = self:CreateBall()
	print("🧪 Тестовый шарик создан:", ball.Name, "в режиме:", GameConfig.BALL_SPAWN_MODE)
	return ball
end

-- === ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ДЛЯ ТЕСТИРОВАНИЯ ===

function BallSystem:TestSpawnModes()
	print("🧪 BallSystem: Начинаем тест режимов спавна")
	
	-- Тест режима AREA
	self:SetSpawnMode("AREA")
	local areaBall = self:SpawnTestBall()
	task.wait(2)
	
	-- Тест режима POINTS (если доступен)
	self:SetSpawnMode("POINTS")
	local pointBall = self:SpawnTestBall()
	
	print("✅ Тест режимов завершен!")
	return {areaBall, pointBall}
end

return BallSystem
