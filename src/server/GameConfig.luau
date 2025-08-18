-- ⚙️ Конфигурация игры "Лови шарики"

local GameConfig = {}

-- === ИГРОКИ ===
GameConfig.MIN_PLAYERS = 1          -- Минимум игроков для старта (для тестов: 1, по ТЗ: 2)
GameConfig.MAX_PLAYERS = 4          -- Максимум игроков (по ТЗ)
GameConfig.GAME_DURATION = 60       -- Длительность игры (сек, по ТЗ)

-- === СИСТЕМА ОЖИДАНИЯ ===
GameConfig.WAITING_TIME = 60        -- Время ожидания игроков (сек)
GameConfig.AUTOSTART_PLAYERS = 1    -- Автостарт при достижении максимума игроков (было: 1)

-- === ШАРИКИ ===
GameConfig.BALL_SPAWN_INTERVAL = 3  -- Интервал спавна (сек)
GameConfig.BALL_SIZE = Vector3.new(2, 2, 2)  -- Размер шариков
GameConfig.BALL_SPAWN_MODE = "AREA" -- Режим спавна: "AREA" (область) или "POINTS" (точки)
GameConfig.SPAWN_AREA_SIZE = Vector3.new(40, 5, 40)  -- Размер области спавна
GameConfig.SPAWN_AREA_HEIGHT = 35   -- Высота области спавна
GameConfig.DISABLE_WORKSPACE_CREATION = true  -- Не создавать объекты в Workspace (используем готовые)

-- === ОЧКИ ===
GameConfig.POINTS_PER_BALL = 1      -- Очков за доставку

-- === ИГРОВОЕ ПОЛЕ ===
GameConfig.FIELD_SIZE = 50          -- Размер поля
GameConfig.FIELD_HEIGHT = 35        -- Высота спавна
GameConfig.WALL_HEIGHT = 10

-- === КОРЗИНЫ ===
GameConfig.BASKET_POSITIONS = {
	Vector3.new(-20, 2, -20),  -- Корзина 1
	Vector3.new(20, 2, -20),   -- Корзина 2
	Vector3.new(-20, 2, 20),   -- Корзина 3
	Vector3.new(20, 2, 20)     -- Корзина 4
}

GameConfig.BASKET_SIZE = Vector3.new(6, 1, 6)
GameConfig.BASKET_WALL_HEIGHT = 3
GameConfig.BASKET_TRIGGER_SIZE = Vector3.new(8, 4, 8)

-- === UI ===
GameConfig.UI_UPDATE_INTERVAL = 1   -- Обновление UI (сек)
GameConfig.RESULTS_DISPLAY_TIME = 10 -- Показ результатов (сек)

-- === КУБЫ СПОСОБНОСТЕЙ ===
GameConfig.POWER_CUBES_ENABLED = true        -- Включить систему кубов
GameConfig.CUBE_SPAWN_CHANCE = 15             -- Шанс спавна куба вместо сферы (%)
GameConfig.CUBE_SIZE = Vector3.new(2.5, 2.5, 2.5)  -- Размер кубов
GameConfig.CUBE_TEXTURE = "http://www.roblox.com/asset/?id=12887147236"  -- Текстура знака вопроса

-- Конфигурация способностей (легко добавлять новые)
GameConfig.CUBE_POWERS = {
	{
		id = "SPEED_UP",
		name = "Ускорение",
		description = "Увеличивает скорость на 7 секунд",
		duration = 7,
		effect = {type = "WALKSPEED", multiplier = 1.5},
		chance = 50,  -- Восстановили обычный шанс
		isPositive = true
	},
	{
		id = "SPEED_DOWN", 
		name = "Замедление",
		description = "Замедляет движение на 7 секунд",
		duration = 7,
		effect = {type = "WALKSPEED", multiplier = 0.6},
		chance = 50,  -- Восстановили обычный шанс
		isPositive = false
	}
	-- BIG_HEAD временно отключен
}

-- === ЗВУКИ ===
GameConfig.SOUNDS_ENABLED = true    -- Включить звуки
GameConfig.MASTER_VOLUME = 1.0      -- Общая громкость

-- === ОТЛАДКА ===
GameConfig.DEBUG_MODE = true

return GameConfig
