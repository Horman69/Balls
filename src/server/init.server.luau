  -- 🎮 Главный сервер игры "Лови шарики"
-- Координирует все модули игры

print("🎮 Сервер игры загружен")

-- === ПОДКЛЮЧЕНИЕ СЕРВИСОВ ===
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- === ПОДКЛЮЧЕНИЕ МОДУЛЕЙ ===
local PlayerManager = require(script.Modules.PlayerManager)
local GameState = require(script.Modules.GameState)
local BallSystem = require(script.Modules.BallSystem)
local CollisionHandler = require(script.Modules.CollisionHandler)
local PowerSystem = require(script.Modules.PowerSystem)

-- === ЗАГРУЗКА КОНФИГУРАЦИИ ===
local GameConfig = require(script.GameConfig)
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local JoinGameEvent = RemoteEvents:WaitForChild("JoinGame")
local LeaveGameEvent = RemoteEvents:WaitForChild("LeaveGame")
local UpdateUIEvent = RemoteEvents:WaitForChild("UpdateUI")
local GameEndedEvent = RemoteEvents:WaitForChild("GameEnded")

-- === ИНИЦИАЛИЗАЦИЯ МОДУЛЕЙ ===
if not CollisionHandler:Initialize(PlayerManager) then
	error("❌ Не удалось инициализировать CollisionHandler")
end

if not PowerSystem:Initialize() then
	error("❌ Не удалось инициализировать PowerSystem")
end

-- === ГЛАВНЫЕ ФУНКЦИИ ИГРЫ ===

-- Объявляем функции заранее (для использования в колбэках)
local endGame
local startWaiting
local startGame

-- Функция: Сброс игры для новой партии
local function resetGame()
	print("🔄 GameManager: Сброс для новой игры")

	-- Сбрасываем все модули
	PlayerManager:Reset()
	GameState:Reset()
	BallSystem:Reset()
	CollisionHandler:ClearAll()
	PowerSystem:Reset()

	print("✅ Готовы к новой игре!")
end

-- Функция: Завершить игру (теперь доступна для колбэков)
endGame = function(reason)
	print("🏁 GameManager: Завершаем игру. Причина:", reason)
	
	-- Воспроизводим системный звук завершения игры
	local RemoteEvents = ReplicatedStorage:FindFirstChild("RemoteEvents")
	if RemoteEvents then
		local PlaySoundEvent = RemoteEvents:FindFirstChild("PlaySound")
		if PlaySoundEvent then
			PlaySoundEvent:FireAllClients("SYSTEM_OVERLOAD")  -- Системное уведомление о завершении
			-- Останавливаем фоновую музыку
			PlaySoundEvent:FireAllClients("STOP_BACKGROUND_MUSIC")
		end
	end

	-- 1. Меняем состояние
	GameState:SetState("ENDED", reason)

	-- 2. Останавливаем таймер
	GameState:StopTimer()

	-- 3. Останавливаем спавн шариков
	BallSystem:StopSpawning()

	-- 4. Очищаем систему столкновений
	CollisionHandler:ClearAll()

	-- 5. Получаем результаты игры
	local leaderboard = PlayerManager:GetLeaderboard()

	print("🏆 Результаты игры:")
	for i, result in pairs(leaderboard) do
		print(string.format("  %d. %s - %d очков", i, result.name, result.score))
	end

	-- 6. Показываем результаты всем клиентам
	GameEndedEvent:FireAllClients({
		reason = reason,
		results = leaderboard,
		winner = leaderboard[1] and leaderboard[1].name or "Никто"
	})

	-- 7. Сбрасываем игру через 10 секунд (ТЗ: показать результаты)
	task.spawn(function()
		task.wait(GameConfig.RESULTS_DISPLAY_TIME)
		resetGame()
	end)
end

-- Функция: Начать ожидание старта игры
startWaiting = function()
	print("⏳ GameManager: Начинаем ожидание старта!")
	
	-- Переводим в состояние ожидания
	GameState:SetState("WAITING_FOR_START", "Набрали минимум игроков")
	
	-- Запускаем таймер ожидания
	GameState:StartWaitingTimer(function(reason)
		if reason == "WAITING_TIME_UP" then
			print("⏰ Время ожидания вышло - начинаем игру!")
			startGame()
		end
	end)
	
	-- Уведомляем всех клиентов о начале ожидания
	local players = PlayerManager:GetPlayers()
	UpdateUIEvent:FireAllClients("WAITING_STARTED", {
		players = players,
		waitingTime = GameState:GetWaitingTimer(),
		playersCount = #players,
		maxPlayers = GameConfig.MAX_PLAYERS
	})
	
	print("✅ Ожидание запущено! Игроков:", #players, "/ Максимум:", GameConfig.MAX_PLAYERS)
end

-- Функция: Начать игру (координирует все модули)
startGame = function()
	print("🚀 GameManager: Начинаем игру!")
	
	-- Воспроизводим системный звук начала игры
	local RemoteEvents = ReplicatedStorage:FindFirstChild("RemoteEvents")
	if RemoteEvents then
		local PlaySoundEvent = RemoteEvents:FindFirstChild("PlaySound")
		if PlaySoundEvent then
			PlaySoundEvent:FireAllClients("SYSTEM_OVERLOAD")  -- Системное уведомление о старте
			-- Запускаем фоновую музыку
			PlaySoundEvent:FireAllClients("START_BACKGROUND_MUSIC")
		end
	end

	-- 1. Меняем состояние через модуль GameState
	GameState:SetState("PLAYING", "Достаточно игроков для старта")

	-- 2. Запускаем таймер (ТЗ: 60 секунд)
	GameState:StartTimer(function(reason)
		if reason == "TIME_UP" then
			print("⏰ Время вышло! Завершаем игру")
			endGame("TIME_UP")
		end
	end)

	-- 3. Получаем список игроков
	local players = PlayerManager:GetPlayers()
	print("👥 Игроков в партии:", #players)

	-- 4. Выводим назначение корзин
	for i, player in pairs(players) do
		local basketNumber = PlayerManager:GetPlayerBasket(player)
		print("📦 Игрок", player.Name, "→ Корзина №", basketNumber)
	end

	-- 5. Уведомляем всех клиентов о начале игры
	UpdateUIEvent:FireAllClients("GAME_STARTED", {
		players = players,
		timer = GameState:GetTimer(),
		state = "PLAYING"
	})

	-- 6. Инициализируем обработку столкновений (ДО запуска шариков!)
	CollisionHandler:ClearAll()

	-- 7. Запускаем систему шариков
	BallSystem:StartSpawning()

	print("✅ Игра успешно запущена!")
end

-- === ОБРАБОТКА ВХОДА В ИГРУ ===
local function handlePlayerJoin(player)
	print("📞 Запрос на вход от игрока:", player.Name)

	-- Проверяем состояние игры
	if not GameState:CanJoinGame() then
		local currentState = GameState:GetState()
		print("❌ Нельзя войти в игру. Состояние:", currentState)

		local eventType
		local reason
		if currentState == "ENDED" then
			eventType = "GAME_RELOADING"
			reason = "🔄 Игра перезагружается, попробуйте через несколько секунд"
		elseif currentState == "PLAYING" then
			eventType = "JOIN_FAILED"
			reason = "⏳ Игра уже началась, дождитесь следующей партии"
		else
			eventType = "JOIN_FAILED"
			reason = "🎮 Система готовится к новой игре"
		end

		-- Уведомляем игрока
		UpdateUIEvent:FireClient(player, eventType, {
			reason = reason
		})
		return
	end

	-- Проверка дублирования входа
	local players = PlayerManager:GetPlayers()
	for _, existingPlayer in pairs(players) do
		if existingPlayer == player then
			print("⚠️ Игрок", player.Name, "уже в игре")
			return
		end
	end

	-- Пытаемся добавить игрока
	local success, message = PlayerManager:AddPlayer(player)

	if success then
		print("✅ Игрок", player.Name, "добавлен в игру")
		
		local playersCount = PlayerManager:GetPlayerCount()

		-- Уведомляем игрока об успешном входе
		UpdateUIEvent:FireClient(player, "JOIN_SUCCESS", {
			basketNumber = PlayerManager:GetPlayerBasket(player),
			playersCount = playersCount,
			gameState = GameState:GetState()
		})

		-- Логика запуска/ожидания
		if playersCount >= GameConfig.AUTOSTART_PLAYERS then
			-- Максимум игроков - сразу запускаем игру
			print("🚀 Максимум игроков (", playersCount, ") - мгновенный старт!")
			GameState:StopWaitingTimer()  -- Останавливаем ожидание если было
			startGame()
		elseif playersCount >= GameConfig.MIN_PLAYERS then
			-- Минимум игроков - запускаем ожидание (если ещё не запущено)
			if GameState:CanStartGame() then
				print("⏳ Минимум игроков набран - запускаем ожидание!")
				startWaiting()
			else
				-- Уже ждем, просто уведомляем остальных
				print("⏳ Игрок присоединился во время ожидания")
				UpdateUIEvent:FireAllClients("PLAYER_JOINED_WAITING", {
					playerName = player.Name,
					playersCount = playersCount,
					waitingTime = GameState:GetWaitingTimer()
				})
			end
		else
			-- Недостаточно игроков
			local needed = GameConfig.MIN_PLAYERS - playersCount
			print("⏳ Ждем еще", needed, "игроков для начала ожидания")
		end
	else
		print("❌ Не удалось добавить игрока:", message)

		-- Уведомляем об ошибке
		UpdateUIEvent:FireClient(player, "JOIN_FAILED", {
			reason = message
		})
	end
end

-- === ОБРАБОТКА СОБЫТИЙ ===

-- Обработка входа в игру через RemoteEvent (если нужно)
JoinGameEvent.OnServerEvent:Connect(handlePlayerJoin)

-- Обработка выхода из игры по кнопке
LeaveGameEvent.OnServerEvent:Connect(function(player)
	print("🚪 Игрок покидает игру:", player.Name)

	local remainingPlayers = PlayerManager:RemovePlayer(player)

	-- Убираем игрока из системы столкновений
	CollisionHandler:RemovePlayer(player)

	-- Уведомляем игрока
	UpdateUIEvent:FireClient(player, "LEFT_GAME", {})

	-- Проверяем состояние игры и достаточность игроков
	local playersCount = PlayerManager:GetPlayerCount()
	
	if GameState:IsGameActive() and not PlayerManager:CanContinueGame() then
		-- Во время игры недостаточно игроков
		print("⏹️ Недостаточно игроков для продолжения игры (мин.", GameConfig.MIN_PLAYERS, ")")
		
		-- Воспроизводим системный звук критического события
		local RemoteEvents = ReplicatedStorage:FindFirstChild("RemoteEvents")
		if RemoteEvents then
			local PlaySoundEvent = RemoteEvents:FindFirstChild("PlaySound")
			if PlaySoundEvent then
				PlaySoundEvent:FireAllClients("SYSTEM_OVERLOAD")  -- Критическое системное событие
			end
		end
		
		endGame("NOT_ENOUGH_PLAYERS")
	elseif GameState:IsWaitingForStart() and playersCount < GameConfig.MIN_PLAYERS then
		-- Во время ожидания стало меньше минимума - отменяем ожидание
		print("⏹️ Недостаточно игроков для ожидания - возвращаемся к набору")
		GameState:StopWaitingTimer()
		GameState:SetState("WAITING", "Недостаточно игроков")
		
		-- Уведомляем оставшихся игроков
		UpdateUIEvent:FireAllClients("WAITING_CANCELLED", {
			reason = "Недостаточно игроков",
			playersCount = playersCount
		})
	end
end)

-- Обработка отключения игрока (ТЗ: через PlayerRemoving)
Players.PlayerRemoving:Connect(function(player)
	print("🌐 Игрок покинул сервер:", player.Name)

	-- Проверяем: был ли игрок в игре
	local players = PlayerManager:GetPlayers()
	local wasInGame = false

	for _, gamePlayer in pairs(players) do
		if gamePlayer == player then
			wasInGame = true
			break
		end
	end

	if wasInGame then
		local remainingPlayers = PlayerManager:RemovePlayer(player)

		-- Убираем игрока из системы столкновений
		CollisionHandler:RemovePlayer(player)

		print("📊 Игрок был в игре. Осталось игроков:", remainingPlayers)

		-- Проверяем условия завершения игры
		if GameState:IsGameActive() and not PlayerManager:CanContinueGame() then
			print("⏹️ Игра прекращена: недостаточно игроков")
			endGame("PLAYER_LEFT")
		end
	end
end)

-- === ПОДКЛЮЧЕНИЕ PROXIMITYPROMPТ ===

-- Находим ProximityPrompt в JoinZone
local joinZone = workspace:WaitForChild("JoinZone")
local joinPlatform = joinZone:WaitForChild("JoinPlatform")
local proximityPrompt = joinPlatform:WaitForChild("ProximityPrompt")

if proximityPrompt then
	-- Обработка активации ProximityPrompt
	proximityPrompt.Triggered:Connect(function(player)
		print("🎯 ProximityPrompt активирован игроком:", player.Name)
		handlePlayerJoin(player)
	end)
	print("🔔 ProximityPrompt подключен к системе")
else
	warn("❌ ProximityPrompt не найден!")
end

-- === ОТЛАДОЧНАЯ ИНФОРМАЦИЯ ===

-- Колбэк при смене состояния игры (для отладки)
GameState:OnStateChange(function(oldState, newState, reason)
	print("📊 Состояние игры:", oldState, "→", newState)
	if reason then
		print("   Причина:", reason)
	end

	-- Уведомляем всех клиентов о смене состояния
	UpdateUIEvent:FireAllClients("STATE_CHANGED", {
		state = newState,
		reason = reason,
		timer = GameState:GetTimer()
	})
end)

-- Периодическое обновление UI
task.spawn(function()
	while true do
		task.wait(GameConfig.UI_UPDATE_INTERVAL)

		local players = PlayerManager:GetPlayers()
		
		if GameState:IsGameActive() then
			-- Обновление UI во время игры
			for _, player in pairs(players) do
				UpdateUIEvent:FireClient(player, "TIMER_UPDATE", {
					timer = GameState:GetTimer(),
					formattedTime = GameState:GetFormattedTime(),
					score = PlayerManager:GetPlayerScore(player)
				})
			end
		elseif GameState:IsWaitingForStart() then
			-- Обновление UI во время ожидания
			for _, player in pairs(players) do
				UpdateUIEvent:FireClient(player, "WAITING_TIMER_UPDATE", {
					waitingTimer = GameState:GetWaitingTimer(),
					formattedWaitingTime = GameState:GetFormattedWaitingTime(),
					playersCount = #players,
					maxPlayers = GameConfig.MAX_PLAYERS
				})
			end
		end
	end
end)

-- === ГЛОБАЛЬНЫЕ ФУНКЦИИ ДЛЯ РЕГИСТРАЦИИ ОБЪЕКТОВ ===
-- Позволяют другим модулям регистрировать объекты без создания циклических зависимостей

function _G.RegisterBall(ball)
	if CollisionHandler then
		CollisionHandler:RegisterBall(ball)
	end
end

function _G.RegisterPowerCube(cube)
	if CollisionHandler then
		CollisionHandler:RegisterPowerCube(cube)
	end
end

print("✅ Сервер игры инициализирован")
