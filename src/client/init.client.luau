-- 🖥️ Клиентская часть игры "Лови шарики"
-- Обрабатывает UI и события от сервера

print("🖥️ Клиент загружен для:", game.Players.LocalPlayer.Name)

-- === ПОДКЛЮЧЕНИЕ СЕРВИСОВ ===
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

-- === ПОДКЛЮЧЕНИЕ МОДУЛЕЙ ===
local shared = ReplicatedStorage:WaitForChild("shared")

print("🔄 ПРИНУДИТЕЛЬНАЯ ПЕРЕЗАГРУЗКА SoundManager v6.0...")
local soundManagerModule = shared:WaitForChild("SoundManager")

local SoundManager = require(soundManagerModule)

-- РАСШИРЕННАЯ ДИАГНОСТИКА: Проверим, что именно загружено в SoundManager
print("🔍 ДИАГНОСТИКА SoundManager v6.0:")
print("  - Тип SoundManager:", type(SoundManager))
print("  - Есть ли Initialize:", type(SoundManager.Initialize))
print("  - Есть ли PlayCubeSpawn:", type(SoundManager.PlayCubeSpawn))
print("  - Есть ли PlayCubePickup:", type(SoundManager.PlayCubePickup))

-- Инициализация звуковой системы
SoundManager:Initialize()

-- ДИАГНОСТИКА: Проверим после инициализации
print("🔍 ДИАГНОСТИКА после Initialize v6.0:")
print("  - PlayCubeSpawn после Initialize:", type(SoundManager.PlayCubeSpawn))
print("  - PlayCubePickup после Initialize:", type(SoundManager.PlayCubePickup))

-- 🖥️ Клиентская часть игры "Лови шарики"
-- Обрабатывает UI и события от сервера

print("🖥️ Клиент загружен для:", game.Players.LocalPlayer.Name)

-- === ПОДКЛЮЧЕНИЕ СЕРВИСОВ ===
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

-- === ПОДКЛЮЧЕНИЕ МОДУЛЕЙ ===
local shared = ReplicatedStorage:WaitForChild("shared")

-- ПРИНУДИТЕЛЬНАЯ ПЕРЕЗАГРУЗКА МОДУЛЯ v7.0
print("🔄 ПРИНУДИТЕЛЬНАЯ ПЕРЕЗАГРУЗКА SoundManager v7.0...")
local soundManagerModule = shared:WaitForChild("SoundManager")  -- ВОЗВРАЩАЕМСЯ К ОСНОВНОМУ

local SoundManager = require(soundManagerModule)

-- РАСШИРЕННАЯ ДИАГНОСТИКА: Проверим, что именно загружено в SoundManager
print("🔍 ДИАГНОСТИКА SoundManager v7.0:")
print("  - Тип SoundManager:", type(SoundManager))
print("  - Есть ли Initialize:", type(SoundManager.Initialize))
print("  - Есть ли PlayCubeSpawn:", type(SoundManager.PlayCubeSpawn))
print("  - Есть ли PlayCubePickup:", type(SoundManager.PlayCubePickup))
print("  - Есть ли PlaySound:", type(SoundManager.PlaySound))

-- Инициализация звуковой системы (БЕЗ музыки)
if SoundManager.Initialize then
	SoundManager:Initialize()
else
	warn("❌ КРИТИЧЕСКАЯ ОШИБКА: SoundManager.Initialize не найден!")
end

-- ДИАГНОСТИКА: Проверим после инициализации
print("🔍 ДИАГНОСТИКА после Initialize v4.0:")
print("  - PlayCubeSpawn после Initialize:", type(SoundManager.PlayCubeSpawn))
print("  - PlayCubePickup после Initialize:", type(SoundManager.PlayCubePickup))
if SoundManager.GetSoundNames then
	print("  - Доступные звуки:", table.concat(SoundManager:GetSoundNames(), ", "))
else
	print("  - GetSoundNames не найден")
end

-- Проверим созданные звуки
local loadedSounds = SoundManager:GetLoadedSounds()
print("🎵 Загружено звуков:", #loadedSounds)
for _, sound in pairs(loadedSounds) do
	print("  -", sound.name, ":", sound.id)
end

-- Музыка будет запущена только при начале игры

-- === ПОДКЛЮЧЕНИЕ СОБЫТИЙ ===
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local JoinGameEvent = RemoteEvents:WaitForChild("JoinGame")
local LeaveGameEvent = RemoteEvents:WaitForChild("LeaveGame")
local UpdateUIEvent = RemoteEvents:WaitForChild("UpdateUI")
local GameEndedEvent = RemoteEvents:WaitForChild("GameEnded")

-- === ЛОКАЛЬНЫЕ ПЕРЕМЕННЫЕ ===
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local isInGame = false
local currentGameUI = nil
local currentWaitingUI = nil

-- === ВРЕМЕННЫЕ UI ФУНКЦИИ ===

-- Создать простое уведомление
local function showNotification(text, color)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "Notification"
	screenGui.Parent = playerGui

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 300, 0, 60)
	frame.Position = UDim2.new(0.5, -150, 0, 50)
	frame.BackgroundColor3 = color or Color3.fromRGB(45, 45, 45)
	frame.BorderSizePixel = 0
	frame.Parent = screenGui
	
	-- Закругления для уведомления
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame

	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.new(1, -20, 1, 0)
	textLabel.Position = UDim2.new(0, 10, 0, 0)
	textLabel.Text = text
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextScaled = true
	textLabel.BackgroundTransparency = 1
	textLabel.Font = Enum.Font.Gotham
	textLabel.Parent = frame

	-- Анимация появления и исчезновения
	frame.Position = UDim2.new(0.5, -150, 0, -70)
	local tween1 = TweenService:Create(frame, TweenInfo.new(0.4, Enum.EasingStyle.Back), {Position = UDim2.new(0.5, -150, 0, 50)})
	tween1:Play()

	task.spawn(function()
		task.wait(2.5)
		local tween2 = TweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {Position = UDim2.new(0.5, -150, 0, -70)})
		tween2:Play()
		tween2.Completed:Connect(function()
			screenGui:Destroy()
		end)
	end)
end

-- Создать окно результатов игры
local function showGameResults(data)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "GameResults"
	screenGui.Parent = playerGui

	-- Затемнение фона
	local overlay = Instance.new("Frame")
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.Position = UDim2.new(0, 0, 0, 0)
	overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	overlay.BackgroundTransparency = 0.3
	overlay.BorderSizePixel = 0
	overlay.Parent = screenGui

	-- Главное окно результатов
	local mainFrame = Instance.new("Frame")
	mainFrame.Size = UDim2.new(0, 400, 0, 300)
	mainFrame.Position = UDim2.new(0.5, -200, 0.5, -150)
	mainFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	mainFrame.BorderSizePixel = 0
	mainFrame.Parent = screenGui
	
	-- Закругления
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = mainFrame

	-- Заголовок
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, 0, 0, 50)
	titleLabel.Position = UDim2.new(0, 0, 0, 0)
	titleLabel.Text = "ИГРА ЗАВЕРШЕНА"
	titleLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	titleLabel.TextScaled = true
	titleLabel.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	titleLabel.BorderSizePixel = 0
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.Parent = mainFrame
	
	local titleCorner = Instance.new("UICorner")
	titleCorner.CornerRadius = UDim.new(0, 12)
	titleCorner.Parent = titleLabel

	-- Статус победы/поражения
	local statusLabel = Instance.new("TextLabel")
	statusLabel.Size = UDim2.new(1, -40, 0, 40)
	statusLabel.Position = UDim2.new(0, 20, 0, 70)
	
	-- Проверяем победил ли локальный игрок
	local localPlayerName = localPlayer.Name
	local isWinner = data.winner == localPlayerName
	
	if isWinner then
		statusLabel.Text = "ПОБЕДА"
		statusLabel.BackgroundColor3 = Color3.fromRGB(50, 120, 50)
	else
		statusLabel.Text = "ПОРАЖЕНИЕ"
		statusLabel.BackgroundColor3 = Color3.fromRGB(120, 50, 50)
	end
	
	statusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	statusLabel.TextScaled = true
	statusLabel.BorderSizePixel = 0
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.Parent = mainFrame
	
	local statusCorner = Instance.new("UICorner")
	statusCorner.CornerRadius = UDim.new(0, 8)
	statusCorner.Parent = statusLabel

	-- Информация о победителе
	local winnerLabel = Instance.new("TextLabel")
	winnerLabel.Size = UDim2.new(1, -40, 0, 35)
	winnerLabel.Position = UDim2.new(0, 20, 0, 125)
	winnerLabel.Text = "Победитель: " .. data.winner
	winnerLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	winnerLabel.TextScaled = true
	winnerLabel.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
	winnerLabel.BorderSizePixel = 0
	winnerLabel.Font = Enum.Font.Gotham
	winnerLabel.Parent = mainFrame
	
	local winnerCorner = Instance.new("UICorner")
	winnerCorner.CornerRadius = UDim.new(0, 6)
	winnerCorner.Parent = winnerLabel

	-- Очки победителя (ищем в результатах)
	local winnerScore = 0
	if data.results and #data.results > 0 then
		winnerScore = data.results[1].score or 0
	end
	
	local scoreLabel = Instance.new("TextLabel")
	scoreLabel.Size = UDim2.new(1, -40, 0, 35)
	scoreLabel.Position = UDim2.new(0, 20, 0, 170)
	scoreLabel.Text = "Очки: " .. winnerScore
	scoreLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	scoreLabel.TextScaled = true
	scoreLabel.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
	scoreLabel.BorderSizePixel = 0
	scoreLabel.Font = Enum.Font.Gotham
	scoreLabel.Parent = mainFrame
	
	local scoreCorner = Instance.new("UICorner")
	scoreCorner.CornerRadius = UDim.new(0, 6)
	scoreCorner.Parent = scoreLabel

	-- Кнопка закрыть (необязательно, так как окно исчезнет автоматически)
	local closeButton = Instance.new("TextButton")
	closeButton.Size = UDim2.new(1, -40, 0, 40)
	closeButton.Position = UDim2.new(0, 20, 0, 220)
	closeButton.Text = "ОК"
	closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeButton.TextScaled = true
	closeButton.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
	closeButton.BorderSizePixel = 0
	closeButton.Font = Enum.Font.GothamBold
	closeButton.Parent = mainFrame
	
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 8)
	closeCorner.Parent = closeButton

	-- Анимация появления
	mainFrame.Size = UDim2.new(0, 0, 0, 0)
	mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	
	local tween = TweenService:Create(mainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
		Size = UDim2.new(0, 400, 0, 300),
		Position = UDim2.new(0.5, -200, 0.5, -150)
	})
	tween:Play()

	-- Автоматическое закрытие через 5 секунд или по кнопке
	local function closeResults()
		-- Стильная анимация закрытия: уменьшение с затуханием
		local closeTween = TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundTransparency = 1
		})
		
		-- Плавное затухание фона
		local overlayTween = TweenService:Create(overlay, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
			BackgroundTransparency = 1
		})
		
		closeTween:Play()
		overlayTween:Play()
		
		closeTween.Completed:Connect(function()
			screenGui:Destroy()
		end)
	end
	
	closeButton.MouseButton1Click:Connect(function()
		SoundManager:PlayButtonClick()  -- Звук нажатия кнопки
		closeResults()
	end)
	
	task.spawn(function()
		task.wait(5)
		if screenGui.Parent then
			closeResults()
		end
	end)
end

-- Создать UI ожидания старта
local function createWaitingUI(data)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "WaitingUI"
	screenGui.Parent = playerGui

	-- Фон панели
	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.new(0, 260, 0, 140)
	mainFrame.Position = UDim2.new(0, 30, 0.5, -70)
	mainFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	mainFrame.BorderSizePixel = 0
	mainFrame.Parent = screenGui
	
	-- Закругления для главной рамки
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = mainFrame

	-- Заголовок
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "TitleLabel"
	titleLabel.Size = UDim2.new(1, 0, 0, 32)
	titleLabel.Position = UDim2.new(0, 0, 0, 0)
	titleLabel.Text = "ОЖИДАНИЕ"
	titleLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	titleLabel.TextScaled = true
	titleLabel.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	titleLabel.BorderSizePixel = 0
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.Parent = mainFrame
	
	local titleCorner = Instance.new("UICorner")
	titleCorner.CornerRadius = UDim.new(0, 8)
	titleCorner.Parent = titleLabel

	-- Таймер ожидания
	local waitingTimerLabel = Instance.new("TextLabel")
	waitingTimerLabel.Name = "WaitingTimerLabel"
	waitingTimerLabel.Size = UDim2.new(1, -16, 0, 28)
	waitingTimerLabel.Position = UDim2.new(0, 8, 0, 38)
	waitingTimerLabel.Text = "Старт через " .. math.floor(data.waitingTime) .. " сек"
	waitingTimerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	waitingTimerLabel.TextScaled = true
	waitingTimerLabel.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
	waitingTimerLabel.BorderSizePixel = 0
	waitingTimerLabel.Font = Enum.Font.Gotham
	waitingTimerLabel.Parent = mainFrame
	
	local timerCorner = Instance.new("UICorner")
	timerCorner.CornerRadius = UDim.new(0, 6)
	timerCorner.Parent = waitingTimerLabel

	-- Счетчик игроков
	local playersLabel = Instance.new("TextLabel")
	playersLabel.Name = "PlayersLabel"
	playersLabel.Size = UDim2.new(1, -16, 0, 24)
	playersLabel.Position = UDim2.new(0, 8, 0, 72)
	playersLabel.Text = "Игроки " .. data.playersCount .. "/" .. data.maxPlayers
	playersLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	playersLabel.TextScaled = true
	playersLabel.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
	playersLabel.BorderSizePixel = 0
	playersLabel.Font = Enum.Font.Gotham
	playersLabel.Parent = mainFrame
	
	local playersCorner = Instance.new("UICorner")
	playersCorner.CornerRadius = UDim.new(0, 6)
	playersCorner.Parent = playersLabel

	-- Кнопка выхода
	local leaveButton = Instance.new("TextButton")
	leaveButton.Name = "LeaveButton"
	leaveButton.Size = UDim2.new(1, -16, 0, 28)
	leaveButton.Position = UDim2.new(0, 8, 0, 104) -- Более сбалансированное положение
	leaveButton.Text = "Покинуть"
	leaveButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	leaveButton.TextScaled = true
	leaveButton.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
	leaveButton.BorderSizePixel = 0
	leaveButton.Font = Enum.Font.GothamBold
	leaveButton.Parent = mainFrame
	
	local leaveCorner = Instance.new("UICorner")
	leaveCorner.CornerRadius = UDim.new(0, 6)
	leaveCorner.Parent = leaveButton

	-- Обработка нажатия кнопки выхода
	leaveButton.MouseButton1Click:Connect(function()
		SoundManager:PlayButtonClick()  -- Звук нажатия кнопки
		LeaveGameEvent:FireServer()
	end)

	return screenGui
end

-- Создать базовый игровой UI
local function createGameUI()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "GameUI"
	screenGui.Parent = playerGui

	-- Фон панели
	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.new(0, 260, 0, 120)
	mainFrame.Position = UDim2.new(0, 30, 0.5, -60)
	mainFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	mainFrame.BorderSizePixel = 0
	mainFrame.Parent = screenGui
	
	-- Закругления для главной рамки
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = mainFrame

	-- Заголовок
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "TitleLabel"
	titleLabel.Size = UDim2.new(1, 0, 0, 32)
	titleLabel.Position = UDim2.new(0, 0, 0, 0)
	titleLabel.Text = "ИГРА"
	titleLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	titleLabel.TextScaled = true
	titleLabel.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	titleLabel.BorderSizePixel = 0
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.Parent = mainFrame
	
	local titleCorner = Instance.new("UICorner")
	titleCorner.CornerRadius = UDim.new(0, 8)
	titleCorner.Parent = titleLabel

	-- Таймер
	local timerLabel = Instance.new("TextLabel")
	timerLabel.Name = "TimerLabel"
	timerLabel.Size = UDim2.new(0.48, 0, 0, 24)
	timerLabel.Position = UDim2.new(0, 8, 0, 38)
	timerLabel.Text = "Время 1:00"
	timerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	timerLabel.TextScaled = true
	timerLabel.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
	timerLabel.BorderSizePixel = 0
	timerLabel.Font = Enum.Font.Gotham
	timerLabel.Parent = mainFrame
	
	local timerCorner = Instance.new("UICorner")
	timerCorner.CornerRadius = UDim.new(0, 6)
	timerCorner.Parent = timerLabel

	-- Счет
	local scoreLabel = Instance.new("TextLabel")
	scoreLabel.Name = "ScoreLabel"
	scoreLabel.Size = UDim2.new(0.48, 0, 0, 24)
	scoreLabel.Position = UDim2.new(0.52, 0, 0, 38)
	scoreLabel.Text = "Очки 0"
	scoreLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	scoreLabel.TextScaled = true
	scoreLabel.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
	scoreLabel.BorderSizePixel = 0
	scoreLabel.Font = Enum.Font.Gotham
	scoreLabel.Parent = mainFrame
	
	local scoreCorner = Instance.new("UICorner")
	scoreCorner.CornerRadius = UDim.new(0, 6)
	scoreCorner.Parent = scoreLabel

	-- Кнопка выхода
	local leaveButton = Instance.new("TextButton")
	leaveButton.Name = "LeaveButton"
	leaveButton.Size = UDim2.new(1, -16, 0, 28)
	leaveButton.Position = UDim2.new(0, 8, 0, 64)
	leaveButton.Text = "Покинуть игру"
	leaveButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	leaveButton.TextScaled = true
	leaveButton.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
	leaveButton.BorderSizePixel = 0
	leaveButton.Font = Enum.Font.GothamBold
	leaveButton.Parent = mainFrame
	
	local leaveCorner = Instance.new("UICorner")
	leaveCorner.CornerRadius = UDim.new(0, 6)
	leaveCorner.Parent = leaveButton

	-- Обработка нажатия кнопки выхода
	leaveButton.MouseButton1Click:Connect(function()
		SoundManager:PlayButtonClick()  -- Звук нажатия кнопки
		LeaveGameEvent:FireServer()
	end)

	return screenGui
end

-- === ОБРАБОТКА СОБЫТИЙ ОТ СЕРВЕРА ===

-- Обработка обновлений UI
UpdateUIEvent.OnClientEvent:Connect(function(eventType, data)
	print("� Клиент получил событие:", eventType)

	if eventType == "JOIN_SUCCESS" then
		isInGame = true
		showNotification("Подключен к игре. Корзина №" .. data.basketNumber, Color3.fromRGB(70, 70, 70))

	elseif eventType == "GAME_RELOADING" then
		-- Дружелюбное сообщение о перезагрузке (синий цвет)
		showNotification(data.reason, Color3.fromRGB(52, 152, 219))

	elseif eventType == "JOIN_FAILED" then
		showNotification("Ошибка подключения: " .. data.reason, Color3.fromRGB(220, 50, 50))

	elseif eventType == "GAME_STARTED" then
		print("🚀 Клиент: Игра началась!")
		
		-- Запускаем фоновую музыку при начале игры
		SoundManager:StartBackgroundMusic()
		
		-- Закрываем UI ожидания если был открыт
		if currentWaitingUI then
			currentWaitingUI:Destroy()
			currentWaitingUI = nil
		end
		
		currentGameUI = createGameUI()
		showNotification("Игра началась", Color3.fromRGB(50, 120, 50))

	elseif eventType == "TIMER_UPDATE" then
		-- Обновляем таймер и счет в UI
		if currentGameUI then
			local timerLabel = currentGameUI.MainFrame.TimerLabel
			local scoreLabel = currentGameUI.MainFrame.ScoreLabel

			timerLabel.Text = "Время " .. data.formattedTime
			scoreLabel.Text = "Очки " .. data.score
		end

	elseif eventType == "WAITING_TIMER_UPDATE" then
		-- Обновляем таймер ожидания
		if currentWaitingUI then
			local waitingTimerLabel = currentWaitingUI.MainFrame.WaitingTimerLabel
			local playersLabel = currentWaitingUI.MainFrame.PlayersLabel
			
			local remainingTime = math.floor(data.waitingTimer)
			waitingTimerLabel.Text = "Старт через " .. remainingTime .. " сек"
			playersLabel.Text = "Игроки " .. data.playersCount .. "/" .. data.maxPlayers
		end

	elseif eventType == "LEFT_GAME" then
		isInGame = false
		if currentGameUI then
			currentGameUI:Destroy()
			currentGameUI = nil
		end
		if currentWaitingUI then
			currentWaitingUI:Destroy()
			currentWaitingUI = nil
		end
		showNotification("Вы покинули игру", Color3.fromRGB(70, 70, 70))

	elseif eventType == "WAITING_STARTED" then
		print("⏳ Клиент: Начало ожидания игры!")
		currentWaitingUI = createWaitingUI(data)
		showNotification("Ожидание игры", Color3.fromRGB(70, 70, 70))

	elseif eventType == "PLAYER_JOINED_WAITING" then
		print("� Клиент: Игрок присоединился к ожиданию:", data.playerName)
		if currentWaitingUI then
			local playersLabel = currentWaitingUI.MainFrame.PlayersLabel
			playersLabel.Text = "Игроки " .. data.playersCount .. "/" .. (data.maxPlayers or 4)
			
			local waitingTimerLabel = currentWaitingUI.MainFrame.WaitingTimerLabel
			local remainingTime = math.floor(data.waitingTime or 0)
			waitingTimerLabel.Text = "Старт через " .. remainingTime .. " сек"
		end
		showNotification(data.playerName .. " присоединился", Color3.fromRGB(70, 70, 70))

	elseif eventType == "WAITING_CANCELLED" then
		print("❌ Клиент: Ожидание отменено")
		if currentWaitingUI then
			currentWaitingUI:Destroy()
			currentWaitingUI = nil
		end
		showNotification("Ожидание отменено", Color3.fromRGB(220, 50, 50))

	elseif eventType == "STATE_CHANGED" then
		print("📊 Клиент: Состояние игры:", data.state)
	end
end)

-- Обработка завершения игры
GameEndedEvent.OnClientEvent:Connect(function(data)
	print("🏁 Клиент: Игра завершена!")

	-- Останавливаем фоновую музыку
	SoundManager:StopBackgroundMusic()

	-- Скрываем игровой UI
	if currentGameUI then
		currentGameUI:Destroy()
		currentGameUI = nil
	end
	
	-- Скрываем UI ожидания если был
	if currentWaitingUI then
		currentWaitingUI:Destroy()
		currentWaitingUI = nil
	end

	-- Показываем красивое окно результатов
	showGameResults(data)

	isInGame = false
end)

-- === ОБРАБОТКА ЗВУКОВЫХ СОБЫТИЙ ===
local PlaySoundEvent = RemoteEvents:WaitForChild("PlaySound")
PlaySoundEvent.OnClientEvent:Connect(function(soundName)
	print("🔊 Клиент получил звуковое событие:", soundName)
	
	-- Обрабатываем различные звуки
	if soundName == "BALL_PICKUP" then
		SoundManager:PlayBallPickup()
	elseif soundName == "BALL_SCORED" then
		SoundManager:PlayBallScored()
	elseif soundName == "CUBE_SPAWN" then
		print("🔍 ОБРАБОТКА CUBE_SPAWN:")
		print("  - SoundManager тип:", type(SoundManager))
		print("  - PlayCubeSpawn тип:", type(SoundManager.PlayCubeSpawn))
		
		-- Проверим звуковые объекты
		local loadedSounds = SoundManager:GetLoadedSounds()
		print("  - Загружено звуков:", #loadedSounds)
		
		if SoundManager.PlayCubeSpawn then
			SoundManager:PlayCubeSpawn()
		else
			warn("❌ PlayCubeSpawn НЕ НАЙДЕН! Переинициализируем...")
			SoundManager:Initialize()  -- Переинициализация
			if SoundManager.PlayCubeSpawn then
				SoundManager:PlayCubeSpawn()
			else
				warn("❌ Даже после переинициализации не работает!")
			end
		end
	elseif soundName == "CUBE_PICKUP" then
		print("🔍 ОБРАБОТКА CUBE_PICKUP:")
		print("  - PlayCubePickup тип:", type(SoundManager.PlayCubePickup))
		if SoundManager.PlayCubePickup then
			SoundManager:PlayCubePickup()
		else
			warn("❌ PlayCubePickup НЕ НАЙДЕН! Используем запасной вариант")
			SoundManager:PlaySound("CUBE_PICKUP")
		end
	elseif soundName == "SYSTEM_OVERLOAD" then
		SoundManager:PlaySystemOverload()
	elseif soundName == "START_BACKGROUND_MUSIC" then
		SoundManager:StartBackgroundMusic()
	elseif soundName == "STOP_BACKGROUND_MUSIC" then
		SoundManager:StopBackgroundMusic()
	else
		warn("❌ Неизвестный звук:", soundName)
	end
end)

print("✅ Клиент инициализирован")
