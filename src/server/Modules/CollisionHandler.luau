-- 💥 Модуль обработки столкновений
-- Отвечает за: подбор шариков, доставку в корзины, подсчет очков по ТЗ

local CollisionHandler = {}

-- === ПОДКЛЮЧЕНИЕ СЕРВИСОВ ===
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- === ПОДКЛЮЧЕНИЕ МОДУЛЕЙ ===
local GameConfig = require(script.Parent.Parent.GameConfig)

-- === ПОДКЛЮЧЕНИЕ СОБЫТИЙ ===
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local BallPickupEvent = RemoteEvents:WaitForChild("BallPickup")
local ScoreUpdateEvent = RemoteEvents:WaitForChild("ScoreUpdate")
local UpdateUIEvent = RemoteEvents:WaitForChild("UpdateUI")

-- === ЛОКАЛЬНЫЕ ПЕРЕМЕННЫЕ ===
local PlayerManager = nil
local activeBallConnections = {}
local playerCarriedBalls = {}
local basketTriggers = {}
local basketConnections = {}
local ballUpdateConnections = {}  -- Для обновления позиций шариков

-- === ИНИЦИАЛИЗАЦИЯ ===

function CollisionHandler:Initialize(playerManagerModule)
	PlayerManager = playerManagerModule
	print("💥 CollisionHandler: Инициализирован")
	
	if not self:FindBasketTriggers() then
		warn("❌ CollisionHandler: Не удалось найти триггеры корзин")
		return false
	end
	
	return true
end

function CollisionHandler:FindBasketTriggers()
	local basketFolder = workspace:FindFirstChild("PlayerBaskets")
	if not basketFolder then
		warn("❌ CollisionHandler: Не найдена папка PlayerBaskets в Workspace")
		return false
	end

	basketTriggers = {}
	for i = 1, GameConfig.MAX_PLAYERS do
		local basketModel = basketFolder:FindFirstChild("Basket" .. i)
		if basketModel then
			local trigger = basketModel:FindFirstChild("BasketTrigger")
			if trigger then
				basketTriggers[i] = trigger
				print("📦 Найден триггер корзины", i)
			else
				warn("❌ Не найден BasketTrigger в корзине", i)
			end
		else
			warn("❌ Не найдена корзина Basket" .. i)
		end
	end

	return #basketTriggers > 0
end

-- === ОБРАБОТКА ШАРИКОВ ===

function CollisionHandler:RegisterBall(ball)
	if not ball or not ball.Parent then
		return
	end

	local connection = ball.Touched:Connect(function(hit)
		self:OnBallTouched(ball, hit)
	end)

	activeBallConnections[ball] = connection

	if GameConfig.DEBUG_MODE then
		print("💥 Зарегистрирован шарик для обработки столкновений")
	end
end

function CollisionHandler:OnBallTouched(ball, hit)
	if not ball or not ball.Parent then
		return
	end

	-- Проверяем что шарик не уже подобран
	if not ball.CanCollide then
		return
	end

	-- Проверяем: касание от игрока?
	local character = hit.Parent
	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then
		return
	end

	-- Получаем игрока
	local player = Players:GetPlayerFromCharacter(character)
	if not player then
		return
	end

	-- Добавляем задержку между подборами
	local currentTime = tick()
	if not player:GetAttribute("LastPickupTime") then
		player:SetAttribute("LastPickupTime", 0)
	end

	if currentTime - player:GetAttribute("LastPickupTime") < 1 then
		return
	end

	-- Проверяем: игрок участвует в игре?
	if not PlayerManager then
		return
	end

	local gamePlayers = PlayerManager:GetPlayers()
	local isInGame = false
	for _, gamePlayer in pairs(gamePlayers) do
		if gamePlayer == player then
			isInGame = true
			break
		end
	end

	if not isInGame then
		return
	end

	-- Проверяем: игрок уже несет шарик?
	if playerCarriedBalls[player] then
		if GameConfig.DEBUG_MODE then
			print("⚠️ Игрок", player.Name, "уже несет шарик")
		end
		return
	end

	-- Устанавливаем время последнего подбора
	player:SetAttribute("LastPickupTime", currentTime)

	-- ПОДБИРАЕМ ШАРИК
	self:PickupBall(player, ball)
end

function CollisionHandler:PickupBall(player, ball)
	print("⚽ Игрок", player.Name, "подобрал шарик!")

	-- Убираем обработчик столкновений шарика
	if activeBallConnections[ball] then
		activeBallConnections[ball]:Disconnect()
		activeBallConnections[ball] = nil
	end

	local character = player.Character
	if character then
		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
		if humanoidRootPart then
			-- Убираем физику и делаем шарик "невидимым" для столкновений
			ball.CanCollide = false
			ball.Anchored = true

			-- Сохраняем что игрок несет шарик
			playerCarriedBalls[player] = ball

			-- Обновляем позицию шарика через RunService
			local connection
			connection = RunService.Heartbeat:Connect(function()
				if ball and ball.Parent and character and character.Parent then
					local rootPart = character:FindFirstChild("HumanoidRootPart")
					if rootPart then
						ball.CFrame = rootPart.CFrame + Vector3.new(0, 6, 0)
					end
				else
					connection:Disconnect()
					ballUpdateConnections[ball] = nil
				end
			end)

			ballUpdateConnections[ball] = connection

			-- Начинаем отслеживать корзины
			self:StartBasketDetection(player)

			-- Уведомляем клиента
			BallPickupEvent:FireClient(player, "BALL_PICKED_UP")

			if GameConfig.DEBUG_MODE then
				print("✅ Шарик прикреплен к игроку", player.Name)
			end
		end
	end
end

-- === ОБРАБОТКА КОРЗИН ===

function CollisionHandler:StartBasketDetection(player)
	local ball = playerCarriedBalls[player]
	if not ball then
		return
	end

	local basketNumber = PlayerManager:GetPlayerBasket(player)
	local basketTrigger = basketTriggers[basketNumber]

	if not basketTrigger then
		print("❌ Не найден триггер корзины для игрока", player.Name)
		return
	end

	local connection = basketTrigger.Touched:Connect(function(hit)
		self:OnBasketTouched(player, basketTrigger, hit)
	end)

	basketConnections[player] = connection
end

function CollisionHandler:OnBasketTouched(player, basketTrigger, hit)
	local character = player.Character
	if not character or hit.Parent ~= character then
		return
	end

	local ball = playerCarriedBalls[player]
	if not ball then
		return
	end

	self:DeliverBall(player, ball)
end

function CollisionHandler:DeliverBall(player, ball)
	print("🏆 Игрок", player.Name, "доставил шарик в корзину!")

	-- Отключаем обработчик корзины
	local basketConnection = basketConnections[player]
	if basketConnection then
		basketConnection:Disconnect()
		basketConnections[player] = nil
	end

	-- Отключаем обновление позиции
	local updateConnection = ballUpdateConnections[ball]
	if updateConnection then
		updateConnection:Disconnect()
		ballUpdateConnections[ball] = nil
	end

	-- Убираем шарик от игрока
	playerCarriedBalls[player] = nil

	-- Уничтожаем шарик
	ball:Destroy()

	-- ДОБАВЛЯЕМ ОЧКО ИГРОКУ
	local newScore = PlayerManager:AddScore(player, GameConfig.POINTS_PER_BALL)

	-- Уведомляем клиента
	ScoreUpdateEvent:FireClient(player, {
		score = newScore,
		message = "Шарик доставлен! +1 очко"
	})

	UpdateUIEvent:FireClient(player, "SCORE_UPDATED", {
		score = newScore
	})

	if GameConfig.DEBUG_MODE then
		print("📊 Игрок", player.Name, "получил очко. Всего:", newScore)
	end
end

-- === УПРАВЛЕНИЕ ===

function CollisionHandler:ClearAll()
	print("🧹 CollisionHandler: Очистка всех подключений")

	-- Отключаем все подключения шариков
	for ball, connection in pairs(activeBallConnections) do
		if connection then
			connection:Disconnect()
		end
	end
	activeBallConnections = {}

	-- Отключаем все подключения корзин
	for player, connection in pairs(basketConnections) do
		if connection then
			connection:Disconnect()
		end
	end
	basketConnections = {}

	-- Отключаем обновления позиций
	for ball, connection in pairs(ballUpdateConnections) do
		if connection then
			connection:Disconnect()
		end
	end
	ballUpdateConnections = {}

	-- Очищаем переносимые шарики
	for player, ball in pairs(playerCarriedBalls) do
		if ball and ball.Parent then
			ball:Destroy()
		end
	end
	playerCarriedBalls = {}
end

function CollisionHandler:RemovePlayer(player)
	local ball = playerCarriedBalls[player]
	if ball then
		-- Отключаем обработчик корзины
		local basketConnection = basketConnections[player]
		if basketConnection then
			basketConnection:Disconnect()
			basketConnections[player] = nil
		end

		-- Отключаем обновление позиции
		local updateConnection = ballUpdateConnections[ball]
		if updateConnection then
			updateConnection:Disconnect()
			ballUpdateConnections[ball] = nil
		end

		-- Возвращаем шарик в игру
		ball.CanCollide = true
		ball.Anchored = false

		-- Добавляем физику падения
		if not ball:FindFirstChild("BodyVelocity") then
			local bodyVelocity = Instance.new("BodyVelocity")
			bodyVelocity.MaxForce = Vector3.new(0, math.huge, 0)
			bodyVelocity.Velocity = Vector3.new(0, GameConfig.BALL_FALL_SPEED, 0)
			bodyVelocity.Parent = ball
		end

		-- Перерегистрируем шарик
		self:RegisterBall(ball)

		playerCarriedBalls[player] = nil

		print("🚪 Шарик игрока", player.Name, "возвращен в игру")
	end
end

function CollisionHandler:GetStatus()
	return {
		activeBalls = #activeBallConnections,
		carriedBalls = #playerCarriedBalls,
		basketTriggers = #basketTriggers,
		basketConnections = #basketConnections
	}
end

return CollisionHandler
