-- 👥 Модуль управления игроками
-- Отвечает за: вход/выход игроков, валидацию, назначение корзин

local PlayerManager = {}

-- Подключение конфигурации
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(script.Parent.Parent.GameConfig)

-- === ЛОКАЛЬНЫЕ ПЕРЕМЕННЫЕ ===
local gamePlayers = {}              -- Список активных игроков в игре
local playerScores = {}             -- Счет каждого игрока {player = score}
local playerBaskets = {}            -- Назначенные корзины {player = basketNumber}

-- === ФУНКЦИИ УПРАВЛЕНИЯ ИГРОКАМИ ===

-- Функция: Добавить игрока в игру
function PlayerManager:AddPlayer(player)
	if GameConfig.DEBUG_MODE then
		print("🎯 PlayerManager: Попытка добавить игрока", player.Name)
	end

	-- Проверка 1: Максимальное количество игроков (ТЗ: до 4)
	if #gamePlayers >= GameConfig.MAX_PLAYERS then
		print("❌ Игра переполнена. Максимум игроков:", GameConfig.MAX_PLAYERS)
		return false, "Игра переполнена"
	end

	-- Проверка 2: Игрок уже не в игре
	for _, existingPlayer in pairs(gamePlayers) do
		if existingPlayer == player then
			print("❌ Игрок", player.Name, "уже в игре")
			return false, "Игрок уже в игре"
		end
	end

	-- Добавляем игрока
	table.insert(gamePlayers, player)
	playerScores[player] = 0  -- Начальный счет = 0

	-- Назначаем корзину (по порядку добавления)
	local basketNumber = #gamePlayers
	playerBaskets[player] = basketNumber

	if GameConfig.DEBUG_MODE then
		print("✅ Игрок", player.Name, "добавлен. Корзина №", basketNumber)
		print("📊 Всего игроков в игре:", #gamePlayers)
	end

	return true, "Успешно добавлен в игру"
end

-- Функция: Удалить игрока из игры
function PlayerManager:RemovePlayer(player)
	if GameConfig.DEBUG_MODE then
		print("🚪 PlayerManager: Удаляем игрока", player.Name)
	end

	-- Ищем и удаляем игрока
	for i, existingPlayer in pairs(gamePlayers) do
		if existingPlayer == player then
			table.remove(gamePlayers, i)
			playerScores[player] = nil
			playerBaskets[player] = nil
			break
		end
	end

	if GameConfig.DEBUG_MODE then
		print("📊 Осталось игроков:", #gamePlayers)
	end

	return #gamePlayers  -- Возвращаем количество оставшихся игроков
end

-- === ФУНКЦИИ РАБОТЫ СО СЧЕТОМ ===

-- Функция: Добавить очки игроку (ТЗ: за доставку шарика в корзину)
function PlayerManager:AddScore(player, points)
	if playerScores[player] then
		playerScores[player] = playerScores[player] + points

		if GameConfig.DEBUG_MODE then
			print("📊", player.Name, "получил", points, "очков. Всего:", playerScores[player])
		end

		return playerScores[player]
	else
		print("❌ Игрок", player.Name, "не найден в игре")
		return 0
	end
end

-- Функция: Получить счет игрока
function PlayerManager:GetPlayerScore(player)
	return playerScores[player] or 0
end

-- === ГЕТТЕРЫ ===

-- Получить список всех игроков
function PlayerManager:GetPlayers()
	return gamePlayers
end

-- Получить количество игроков
function PlayerManager:GetPlayerCount()
	return #gamePlayers
end

-- Получить все счета
function PlayerManager:GetAllScores()
	return playerScores
end

-- Получить назначенную корзину игрока
function PlayerManager:GetPlayerBasket(player)
	return playerBaskets[player]
end

-- Получить таблицу результатов (отсортированную)
function PlayerManager:GetLeaderboard()
	local results = {}

	-- Преобразуем в массив для сортировки
	for player, score in pairs(playerScores) do
		table.insert(results, {
			player = player,
			name = player.Name,
			score = score
		})
	end

	-- Сортируем по убыванию очков
	table.sort(results, function(a, b)
		return a.score > b.score
	end)

	return results
end

-- === ПРОВЕРКИ ПО ТЗ ===

-- Проверить достаточность игроков для старта
function PlayerManager:CanStartGame()
	return #gamePlayers >= GameConfig.MIN_PLAYERS
end

-- Проверить достаточность игроков для продолжения
function PlayerManager:CanContinueGame()
	return #gamePlayers >= GameConfig.MIN_PLAYERS
end

-- === СБРОС ===

-- Сброс всех данных для новой игры
function PlayerManager:Reset()
	if GameConfig.DEBUG_MODE then
		print("🔄 PlayerManager: Сброс данных")
	end

	gamePlayers = {}
	playerScores = {}
	playerBaskets = {}
end

-- === ОТЛАДКА ===

-- Показать статус модуля
function PlayerManager:GetStatus()
	return {
		playersCount = #gamePlayers,
		players = gamePlayers,
		scores = playerScores,
		baskets = playerBaskets
	}
end

return PlayerManager
