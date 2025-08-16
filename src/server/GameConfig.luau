-- ⚙️ Конфигурация игры "Лови шарики"

local GameConfig = {}

-- === ИГРОКИ ===
GameConfig.MIN_PLAYERS = 1          -- Минимум игроков для старта (для тестов: 1, по ТЗ: 2)
GameConfig.MAX_PLAYERS = 4          -- Максимум игроков (по ТЗ)
GameConfig.GAME_DURATION = 60       -- Длительность игры (сек, по ТЗ)

-- === СИСТЕМА ОЖИДАНИЯ ===
GameConfig.WAITING_TIME = 60        -- Время ожидания игроков (сек)
GameConfig.AUTOSTART_PLAYERS = 4    -- Автостарт при достижении максимума игроков

-- === ШАРИКИ ===
GameConfig.BALL_SPAWN_INTERVAL = 3  -- Интервал спавна (сек)
GameConfig.BALL_SIZE = Vector3.new(2, 2, 2)
GameConfig.BALL_FALL_SPEED = -15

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

-- === ОТЛАДКА ===
GameConfig.DEBUG_MODE = true

return GameConfig
