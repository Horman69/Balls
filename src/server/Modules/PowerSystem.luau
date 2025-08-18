-- ⚡ Система способностей для кубов
-- Управляет временными эффектами на игроков

local PowerSystem = {}

-- === ПОДКЛЮЧЕНИЕ СЕРВИСОВ ===
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- === ПОДКЛЮЧЕНИЕ КОНФИГУРАЦИИ ===
local GameConfig = require(script.Parent.Parent.GameConfig)

-- === ЛОКАЛЬНЫЕ ПЕРЕМЕННЫЕ ===
local activePowers = {}  -- {[player] = {powerId, endTime, originalWalkSpeed}}
local updateConnection = nil

-- === ИНИЦИАЛИЗАЦИЯ ===
function PowerSystem:Initialize()
	print("⚡ PowerSystem: Инициализация системы способностей")
	
	-- Запускаем обновление активных эффектов
	updateConnection = RunService.Heartbeat:Connect(function()
		self:UpdateActivePowers()
	end)
	
	print("✅ PowerSystem: Система инициализирована")
	return true
end

-- === ПРИМЕНЕНИЕ СПОСОБНОСТЕЙ ===
function PowerSystem:ApplyRandomPower(player)
	if not GameConfig.POWER_CUBES_ENABLED then
		return
	end
	
	-- Удаляем старый эффект если есть
	self:RemovePower(player)
	
	-- Выбираем случайную способность
	local selectedPower = self:SelectRandomPower()
	if not selectedPower then
		warn("❌ PowerSystem: Не удалось выбрать способность")
		return
	end
	
	print("⚡ PowerSystem: Применяем способность", selectedPower.name, "к игроку", player.Name)
	
	-- Применяем эффект
	self:ApplyPowerEffect(player, selectedPower)
	
	-- Уведомления отключены - игрок подбирает кубы незаметно
end

function PowerSystem:SelectRandomPower()
	local powers = GameConfig.CUBE_POWERS
	if #powers == 0 then return nil end
	
	-- Вычисляем общий вес
	local totalWeight = 0
	for _, power in pairs(powers) do
		totalWeight = totalWeight + power.chance
	end
	
	-- Случайный выбор
	local random = math.random(1, totalWeight)
	local currentWeight = 0
	
	for _, power in pairs(powers) do
		currentWeight = currentWeight + power.chance
		if random <= currentWeight then
			return power
		end
	end
	
	return powers[1] -- Fallback
end

function PowerSystem:ApplyPowerEffect(player, power)
	local character = player.Character
	if not character then return end
	
	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then return end
	
	-- Сохраняем оригинальные значения
	local endTime = tick() + power.duration
	
	if power.effect.type == "WALKSPEED" then
		activePowers[player] = {
			powerId = power.id,
			endTime = endTime,
			originalWalkSpeed = humanoid.WalkSpeed,
			effect = power.effect
		}
		
		-- Применяем новую скорость
		humanoid.WalkSpeed = humanoid.WalkSpeed * power.effect.multiplier
		
		print("🏃 PowerSystem: Скорость игрока", player.Name, "изменена на", humanoid.WalkSpeed)
	
	elseif power.effect.type == "SIZE_CHANGE" then
		-- Сохраняем оригинальные размеры частей тела
		local originalSizes = self:SaveOriginalSizes(character)
		
		activePowers[player] = {
			powerId = power.id,
			endTime = endTime,
			originalSizes = originalSizes,
			effect = power.effect
		}
		
		-- Применяем изменения размеров
		self:ApplySizeChanges(character, power.effect)
		
		print("🎭 PowerSystem: Размеры игрока", player.Name, "изменены (Большеголовый)")
	end
end

-- === ОБНОВЛЕНИЕ АКТИВНЫХ ЭФФЕКТОВ ===
function PowerSystem:UpdateActivePowers()
	local currentTime = tick()
	
	for player, powerData in pairs(activePowers) do
		if currentTime >= powerData.endTime then
			self:RemovePower(player)
		-- else - уведомления о времени отключены
		end
	end
end

-- === ФУНКЦИИ ДЛЯ РАБОТЫ С РАЗМЕРАМИ ===

function PowerSystem:GetAccessoryAttachmentPoint(accessory)
	-- Определяем к какой части тела прикреплен аксессуар
	local handle = accessory:FindFirstChild("Handle")
	if not handle then
		return "Head" -- по умолчанию
	end
	
	-- Ищем Attachment или Weld для определения точки крепления
	for _, child in pairs(handle:GetChildren()) do
		if child:IsA("Attachment") then
			local attachmentName = child.Name
			-- Проверяем стандартные точки крепления Roblox
			if string.find(attachmentName, "Hat") or string.find(attachmentName, "Hair") or 
			   string.find(attachmentName, "Face") or string.find(attachmentName, "Head") then
				if GameConfig.DEBUG_MODE then
					print("🎭 Аксессуар", accessory.Name, "определен как головной (attachment:", attachmentName, ")")
				end
				return "Head"
			elseif string.find(attachmentName, "Back") or string.find(attachmentName, "Shoulder") or
				   string.find(attachmentName, "Body") or string.find(attachmentName, "Waist") then
				if GameConfig.DEBUG_MODE then
					print("🎭 Аксессуар", accessory.Name, "определен как телесный (attachment:", attachmentName, ")")
				end
				return "Body"
			end
		elseif child:IsA("Weld") then
			-- Проверяем к чему приварен аксессуар
			if child.Part1 then
				if GameConfig.DEBUG_MODE then
					print("🎭 Аксессуар", accessory.Name, "приварен к:", child.Part1.Name)
				end
				return child.Part1.Name
			end
		end
	end
	
	-- Если не нашли специфическую информацию, пытаемся по имени аксессуара
	local accessoryName = accessory.Name:lower()
	if string.find(accessoryName, "hat") or string.find(accessoryName, "hair") or 
	   string.find(accessoryName, "face") or string.find(accessoryName, "mask") or
	   string.find(accessoryName, "head") then
		if GameConfig.DEBUG_MODE then
			print("🎭 Аксессуар", accessory.Name, "определен как головной (по имени)")
		end
		return "Head"
	elseif string.find(accessoryName, "wing") or string.find(accessoryName, "back") or
		   string.find(accessoryName, "shoulder") or string.find(accessoryName, "cape") then
		if GameConfig.DEBUG_MODE then
			print("🎭 Аксессуар", accessory.Name, "определен как телесный (по имени)")
		end
		return "Body"
	end
	
	if GameConfig.DEBUG_MODE then
		print("🎭 Аксессуар", accessory.Name, "определен как головной (по умолчанию)")
	end
	return "Head" -- По умолчанию считаем головным аксессуаром
end

function PowerSystem:SaveOriginalSizes(character)
	local originalSizes = {}
	
	-- Список частей тела для сохранения
	local bodyParts = {"Head", "Torso", "HumanoidRootPart", "Left Arm", "Right Arm", "Left Leg", "Right Leg"}
	
	for _, partName in pairs(bodyParts) do
		local part = character:FindFirstChild(partName)
		if part and part:IsA("BasePart") then
			originalSizes[partName] = part.Size
		end
	end
	
	-- Также сохраняем размеры аксессуаров
	for _, accessory in pairs(character:GetChildren()) do
		if accessory:IsA("Accessory") then
			local handle = accessory:FindFirstChild("Handle")
			if handle then
				local accessoryData = {
					size = handle.Size,
					attachmentPoint = PowerSystem:GetAccessoryAttachmentPoint(accessory)
				}
				originalSizes["Accessory_" .. accessory.Name] = accessoryData
				
				if GameConfig.DEBUG_MODE then
					print("💾 Сохранен размер аксессуара", accessory.Name, ":", handle.Size, "(тип:", accessoryData.attachmentPoint, ")")
				end
			else
				if GameConfig.DEBUG_MODE then
					warn("❌ Аксессуар", accessory.Name, "не имеет Handle")
				end
			end
		end
	end
	
	return originalSizes
end

function PowerSystem:ApplySizeChanges(character, effect)
	local headScale = effect.headScale or 1
	local bodyScale = effect.bodyScale or 1
	
	-- Изменяем голову
	local head = character:FindFirstChild("Head")
	if head then
		head.Size = head.Size * headScale
	end
	
	-- Изменяем части тела (кроме головы)
	local bodyParts = {"Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"}
	for _, partName in pairs(bodyParts) do
		local part = character:FindFirstChild(partName)
		if part and part:IsA("BasePart") then
			part.Size = part.Size * bodyScale
		end
	end
	
	-- Изменяем аксессуары в зависимости от точки крепления
	for _, accessory in pairs(character:GetChildren()) do
		if accessory:IsA("Accessory") then
			local handle = accessory:FindFirstChild("Handle")
			if handle then
				local attachmentPoint = self:GetAccessoryAttachmentPoint(accessory)
				if attachmentPoint == "Head" then
					-- Аксессуары головы масштабируются с головой
					handle.Size = handle.Size * headScale
				else
					-- Аксессуары тела масштабируются с телом
					handle.Size = handle.Size * bodyScale
				end
			end
		end
	end
end

function PowerSystem:RestoreOriginalSizes(character, originalSizes)
	if GameConfig.DEBUG_MODE then
		-- Подсчитываем количество аксессуаров для восстановления
		local accessoryCount = 0
		for partName, _ in pairs(originalSizes) do
			if string.find(partName, "Accessory_") then
				accessoryCount = accessoryCount + 1
			end
		end
		print("🔄 Начинаем восстановление размеров. Аксессуаров для восстановления:", accessoryCount)
	end
	
	-- Восстанавливаем части тела
	for partName, originalSize in pairs(originalSizes) do
		if not string.find(partName, "Accessory_") then
			local part = character:FindFirstChild(partName)
			if part and part:IsA("BasePart") then
				part.Size = originalSize
			end
		end
	end
	
	-- Восстанавливаем аксессуары
	for partName, originalData in pairs(originalSizes) do
		if string.find(partName, "Accessory_") then
			local accessoryName = string.sub(partName, 11) -- Убираем "Accessory_"
			local accessory = character:FindFirstChild(accessoryName)
			if accessory and accessory:IsA("Accessory") then
				local handle = accessory:FindFirstChild("Handle")
				if handle then
					local originalSize
					-- Проверяем тип данных для обратной совместимости
					if type(originalData) == "table" and originalData.size then
						originalSize = originalData.size
					else
						-- Старый формат (только размер)
						originalSize = originalData
					end
					
					if GameConfig.DEBUG_MODE then
						print("🔄 Восстанавливаем размер аксессуара", accessoryName, "с", handle.Size, "на", originalSize)
					end
					
					handle.Size = originalSize
				else
					if GameConfig.DEBUG_MODE then
						warn("❌ Не найден Handle для аксессуара", accessoryName)
					end
				end
			else
				if GameConfig.DEBUG_MODE then
					warn("❌ Не найден аксессуар для восстановления:", accessoryName)
					-- Попробуем найти похожий аксессуар
					for _, child in pairs(character:GetChildren()) do
						if child:IsA("Accessory") and string.find(child.Name:lower(), accessoryName:lower()) then
							print("🔍 Найден похожий аксессуар:", child.Name)
						end
					end
				end
			end
		end
	end
end

function PowerSystem:RemovePower(player)
	local powerData = activePowers[player]
	if not powerData then return end
	
	local character = player.Character
	if character then
		local humanoid = character:FindFirstChild("Humanoid")
		
		-- Восстанавливаем скорость
		if humanoid and powerData.originalWalkSpeed then
			humanoid.WalkSpeed = powerData.originalWalkSpeed
			print("🏃 PowerSystem: Скорость игрока", player.Name, "восстановлена до", humanoid.WalkSpeed)
		end
		
		-- Восстанавливаем размеры
		if powerData.originalSizes then
			self:RestoreOriginalSizes(character, powerData.originalSizes)
			print("🎭 PowerSystem: Размеры игрока", player.Name, "восстановлены")
		end
	end
	
	-- Уведомления о завершении способностей отключены
	activePowers[player] = nil
end

-- === СБРОС СИСТЕМЫ ===
function PowerSystem:Reset()
	print("🔄 PowerSystem: Сброс системы способностей")
	
	-- Удаляем все активные эффекты
	for player, _ in pairs(activePowers) do
		self:RemovePower(player)
	end
	
	activePowers = {}
end

function PowerSystem:Cleanup()
	if updateConnection then
		updateConnection:Disconnect()
		updateConnection = nil
	end
	
	self:Reset()
	print("🧹 PowerSystem: Система очищена")
end

-- === ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ===
function PowerSystem:GetActivePower(player)
	return activePowers[player]
end

function PowerSystem:HasActivePower(player)
	return activePowers[player] ~= nil
end

return PowerSystem
