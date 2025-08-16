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

local function findSpawnPoints()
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

-- === СОЗДАНИЕ ШАРИКОВ ===

function BallSystem:CreateBall(position)
	local ball = Instance.new("Part")
	ball.Name = "GameBall"
	ball.Shape = Enum.PartType.Ball
	ball.Size = GameConfig.BALL_SIZE
	ball.Material = Enum.Material.Neon
	ball.BrickColor = BrickColor.Random()
	ball.CanCollide = true
	ball.Position = position or self:GetRandomSpawnPosition()

	-- Добавляем физику падения
	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(0, math.huge, 0)
	bodyVelocity.Velocity = Vector3.new(0, GameConfig.BALL_FALL_SPEED, 0)
	bodyVelocity.Parent = ball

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
	local success, collisionHandler = pcall(function()
		return require(script.Parent.CollisionHandler)
	end)

	if success and collisionHandler then
		collisionHandler:RegisterBall(ball)
	end

	if GameConfig.DEBUG_MODE then
		print("⚽ Создан шарик на позиции:", ball.Position)
	end

	return ball
end

function BallSystem:GetRandomSpawnPosition()
	if #ballSpawnPoints > 0 then
		local randomPoint = ballSpawnPoints[math.random(1, #ballSpawnPoints)]
		return randomPoint
	else
		local randomX = math.random(-GameConfig.FIELD_SIZE/2, GameConfig.FIELD_SIZE/2)
		local randomZ = math.random(-GameConfig.FIELD_SIZE/2, GameConfig.FIELD_SIZE/2)
		return Vector3.new(randomX, GameConfig.FIELD_HEIGHT, randomZ)
	end
end

-- === УПРАВЛЕНИЕ СПАВНОМ ===

function BallSystem:StartSpawning()
	if isSpawning then
		print("⚠️ BallSystem: Спавн уже активен")
		return
	end

	print("🚀 BallSystem: Запуск спавна шариков")

	if not findSpawnPoints() then
		warn("❌ BallSystem: Не удалось найти точки спавна, спавн не запущен")
		return
	end

	isSpawning = true

	spawnConnection = task.spawn(function()
		while isSpawning do
			self:CreateBall()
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
	print("🧪 Тестовый шарик создан:", ball.Name)
	return ball
end

return BallSystem
