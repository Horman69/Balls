-- 🎮 Модуль управления состоянием игры
-- Отвечает за: состояния игры, таймер, переходы между состояниями

local GameState = {}

-- Подключение сервисов и конфигурации
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(script.Parent.Parent.GameConfig)

-- === СОСТОЯНИЯ ИГРЫ ===
local STATES = {
	WAITING = "WAITING",           -- Ожидание игроков
	WAITING_FOR_START = "WAITING_FOR_START",  -- Ожидание старта (набрали минимум)
	PLAYING = "PLAYING",           -- Игра идет
	ENDED = "ENDED"                -- Игра завершена
}

-- === ЛОКАЛЬНЫЕ ПЕРЕМЕННЫЕ ===
local currentState = STATES.WAITING
local gameTimer = 0
local waitingTimer = 0              -- Таймер ожидания старта
local timerConnection = nil
local waitingTimerConnection = nil  -- Соединение для таймера ожидания
local stateChangeCallbacks = {}

-- === УПРАВЛЕНИЕ СОСТОЯНИЕМ ===

-- Функция: Установить новое состояние
function GameState:SetState(newState, reason)
	if currentState == newState then
		return  -- Состояние не изменилось
	end

	local oldState = currentState
	currentState = newState

	if GameConfig.DEBUG_MODE then
		print("🎮 GameState: Смена состояния", oldState, "→", newState)
		if reason then
			print("   Причина:", reason)
		end
	end

	-- Вызываем колбэки при смене состояния
	self:_triggerStateChangeCallbacks(oldState, newState, reason)
end

-- Функция: Получить текущее состояние
function GameState:GetState()
	return currentState
end

-- Функция: Проверить состояние
function GameState:IsState(state)
	return currentState == state
end

-- === УПРАВЛЕНИЕ ТАЙМЕРОМ ===

-- Функция: Запустить таймер игры (ТЗ: 60 секунд)
function GameState:StartTimer(callback)
	if GameConfig.DEBUG_MODE then
		print("⏰ GameState: Запуск таймера на", GameConfig.GAME_DURATION, "секунд")
	end

	gameTimer = GameConfig.GAME_DURATION

	-- Останавливаем предыдущий таймер если есть
	if timerConnection then
		timerConnection:Disconnect()
	end

	-- Запускаем новый таймер
	timerConnection = RunService.Heartbeat:Connect(function(deltaTime)
		if currentState == STATES.PLAYING then
			gameTimer = gameTimer - deltaTime

			-- Отладочные сообщения каждые 10 секунд
			if GameConfig.DEBUG_MODE and gameTimer % 10 < 0.1 and gameTimer > 1 then
				print("⏰ Осталось времени:", math.floor(gameTimer), "сек")
			end

			-- Время вышло (ТЗ: игра завершается через 60 сек)
			if gameTimer <= 0 then
				gameTimer = 0
				self:StopTimer()

				if callback then
					callback("TIME_UP")
				end
			end
		end
	end)
end

-- Функция: Остановить таймер
function GameState:StopTimer()
	if timerConnection then
		timerConnection:Disconnect()
		timerConnection = nil
	end

	if GameConfig.DEBUG_MODE then
		print("⏹️ GameState: Таймер остановлен")
	end
end

-- Функция: Получить оставшееся время
function GameState:GetTimer()
	return math.max(0, gameTimer)
end

-- Функция: Получить время в минутах и секундах
function GameState:GetFormattedTime()
	local totalSeconds = math.floor(self:GetTimer())
	local minutes = math.floor(totalSeconds / 60)
	local seconds = totalSeconds % 60

	return string.format("%d:%02d", minutes, seconds)
end

-- === УПРАВЛЕНИЕ ТАЙМЕРОМ ОЖИДАНИЯ ===

-- Функция: Запустить таймер ожидания старта
function GameState:StartWaitingTimer(callback)
	if GameConfig.DEBUG_MODE then
		print("⏳ GameState: Запуск таймера ожидания на", GameConfig.WAITING_TIME, "секунд")
	end

	waitingTimer = GameConfig.WAITING_TIME

	-- Останавливаем предыдущий таймер ожидания если есть
	if waitingTimerConnection then
		waitingTimerConnection:Disconnect()
	end

	-- Запускаем новый таймер ожидания
	waitingTimerConnection = RunService.Heartbeat:Connect(function(deltaTime)
		if currentState == STATES.WAITING_FOR_START then
			waitingTimer = waitingTimer - deltaTime

			-- Отладочные сообщения каждые 10 секунд
			if GameConfig.DEBUG_MODE and waitingTimer % 10 < 0.1 and waitingTimer > 1 then
				print("⏳ Ожидание старта, осталось:", math.floor(waitingTimer), "сек")
			end

			-- Время ожидания вышло - начинаем игру
			if waitingTimer <= 0 then
				waitingTimer = 0
				self:StopWaitingTimer()

				if callback then
					callback("WAITING_TIME_UP")
				end
			end
		end
	end)
end

-- Функция: Остановить таймер ожидания
function GameState:StopWaitingTimer()
	if waitingTimerConnection then
		waitingTimerConnection:Disconnect()
		waitingTimerConnection = nil
	end

	if GameConfig.DEBUG_MODE then
		print("⏹️ GameState: Таймер ожидания остановлен")
	end
end

-- Функция: Получить оставшееся время ожидания
function GameState:GetWaitingTimer()
	return math.max(0, waitingTimer)
end

-- Функция: Получить время ожидания в формате
function GameState:GetFormattedWaitingTime()
	local totalSeconds = math.floor(self:GetWaitingTimer())
	local minutes = math.floor(totalSeconds / 60)
	local seconds = totalSeconds % 60

	return string.format("%d:%02d", minutes, seconds)
end

-- === КОЛБЭКИ ПРИ СМЕНЕ СОСТОЯНИЯ ===

-- Функция: Добавить колбэк при смене состояния
function GameState:OnStateChange(callback)
	table.insert(stateChangeCallbacks, callback)
end

-- Внутренняя функция: Вызвать все колбэки
function GameState:_triggerStateChangeCallbacks(oldState, newState, reason)
	for _, callback in pairs(stateChangeCallbacks) do
		local success, error = pcall(callback, oldState, newState, reason)
		if not success then
			print("❌ Ошибка в колбэке смены состояния:", error)
		end
	end
end

-- === ПРОВЕРКИ СОСТОЯНИЙ ===

-- Можно ли подключиться к игре
function GameState:CanJoinGame()
	return currentState == STATES.WAITING or currentState == STATES.WAITING_FOR_START
end

-- Можно ли начать игру (запустить таймер ожидания)
function GameState:CanStartGame()
	return currentState == STATES.WAITING
end

-- Идет ли ожидание старта
function GameState:IsWaitingForStart()
	return currentState == STATES.WAITING_FOR_START
end

-- Идет ли игра сейчас
function GameState:IsGameActive()
	return currentState == STATES.PLAYING
end

-- Завершена ли игра
function GameState:IsGameEnded()
	return currentState == STATES.ENDED
end

-- === СБРОС ===

-- Функция: Сброс для новой игры
function GameState:Reset()
	if GameConfig.DEBUG_MODE then
		print("🔄 GameState: Сброс состояния")
	end

	self:StopTimer()
	self:StopWaitingTimer()
	currentState = STATES.WAITING
	gameTimer = 0
	waitingTimer = 0
end

-- === КОНСТАНТЫ ДЛЯ ЭКСПОРТА ===
GameState.STATES = STATES

-- === ОТЛАДКА ===

-- Получить статус модуля
function GameState:GetStatus()
	return {
		state = currentState,
		timer = gameTimer,
		formattedTime = self:GetFormattedTime(),
		isActive = self:IsGameActive()
	}
end

return GameState
