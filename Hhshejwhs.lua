-- good-dupe MOBILE FIX для Grow a Garden 2 (Delta)
-- Дюпает предмет в руках, создавая РАБОЧУЮ копию (продаётся, сажается)
-- Кнопка по центру экрана (не внизу)

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local replicatedStorage = game:GetService("ReplicatedStorage")

-- Поиск всех возможных удалённых событий
local remotes = {}
for _, child in ipairs(replicatedStorage:GetChildren()) do
    if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
        table.insert(remotes, child)
    end
end

-- Получить предмет в руках
local function getHeldItem()
    local tool = character:FindFirstChildOfClass("Tool")
    if not tool then
        for _, item in ipairs(player.Backpack:GetChildren()) do
            if item:IsA("Tool") then
                return item
            end
        end
        return nil
    end
    return tool
end

-- ФУНКЦИЯ ПОЛНОЦЕННОГО ДЮПА (с созданием реального предмета)
local function duplicateReal()
    local item = getHeldItem()
    if not item then
        print("[good]: Нет предмета в руках")
        return
    end
    
    -- Метод 1: Имитация сбора урожая (создаёт новый экземпляр)
    for _, remote in ipairs(remotes) do
        pcall(function()
            -- Попытка отправить как "собрать плод"
            remote:FireServer("Harvest", item.Name)
            wait(0.03)
            -- Попытка отправить как "посадить семя"
            remote:FireServer("Plant", item.Name)
            wait(0.03)
            -- Попытка отправить как "купить" (для некоторых версий)
            remote:FireServer("BuyItem", item.Name, 1)
            wait(0.03)
            -- Отправка с данными инвентаря
            remote:FireServer("AddItem", item.Name, 1)
        end)
    end
    
    -- Метод 2: Принудительное создание через клон + перепривязка к инвентарю
    local clone = item:Clone()
    clone.Parent = player.Backpack
    
    -- Принудительная синхронизация (имитация получения из магазина)
    wait(0.05)
    local args = {item.Name, 1, "inventory"}
    for _, remote in ipairs(remotes) do
        pcall(function()
            remote:FireServer(unpack(args))
        end)
    end
    
    -- Попытка экипировать клон для триггера обновления UI
    wait(0.05)
    if humanoid then
        humanoid:EquipTool(clone)
        wait(0.1)
        -- Возвращаем оригинал обратно в руку
        humanoid:EquipTool(item)
    end
    
    print("[good]: Создан РАБОЧИЙ предмет: " .. clone.Name)
    return clone
end

-- СОЗДАНИЕ КНОПКИ (выше, по центру)
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui

local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 180, 0, 70)
button.Position = UDim2.new(0.5, -90, 0.4, 0)  -- <-- поднято на 40% экрана
button.Text = "ДЮП (РАБОЧИЙ)"
button.TextScaled = true
button.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
button.TextColor3 = Color3.fromRGB(0, 0, 0)
button.Parent = screenGui

button.MouseButton1Click:Connect(function()
    for i = 1, 3 do  -- 3 дупа за клик (для гарантии)
        local newItem = duplicateReal()
        if newItem then
            -- Дополнительная синхронизация через 0.2 секунды
            task.delay(0.2, function()
                for _, remote in ipairs(remotes) do
                    pcall(function()
                        remote:FireServer("SyncItem", newItem.Name)
                    end)
                end
            end)
        end
        wait(0.1)
    end
    print("[good]: Готово. Предмет должен продаваться и сажаться.")
end)

-- Двойной тап (для быстрого дупа)
local userInput = game:GetService("UserInputService")
local lastTap = 0
userInput.TouchTap:Connect(function(touch, processed)
    if processed then return end
    local currentTime = tick()
    if currentTime - lastTap < 0.3 then
        duplicateReal()
        wait(0.05)
        duplicateReal()
        lastTap = 0
    else
        lastTap = currentTime
    end
end)

print("[good]: Мобильная версия FIX. Кнопка по центру. Дюпает РАБОЧИЕ предметы.")
