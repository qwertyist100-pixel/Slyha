--[[
    SWILL Fantom 1.0 ULTRA - Максимально упрощённый и мощный ESP
    - Сканирует ВСЕ MeshPart в Workspace
    - Показывает название и редкость над КАЖДЫМ MeshPart
    - Самое красивое меню с неоновой подсветкой
    - Работает на любом расстоянии
    - Для телефона и ПК
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- ===== КОНФИГУРАЦИЯ =====
local RarityConfig = {
    Common = { Color = Color3.fromRGB(180, 180, 180), Enabled = false, Rus = "Обычная" },
    Uncommon = { Color = Color3.fromRGB(50, 255, 50), Enabled = false, Rus = "Необычная" },
    Rare = { Color = Color3.fromRGB(0, 150, 255), Enabled = false, Rus = "Редкая" },
    Epic = { Color = Color3.fromRGB(170, 0, 255), Enabled = false, Rus = "Эпическая" },
    Legendary = { Color = Color3.fromRGB(255, 200, 0), Enabled = false, Rus = "Легендарная" }
}

local ESPObjects = {}
local ESPEnabled = false
local UpdateConnection = nil

-- ===== ОПРЕДЕЛЕНИЕ РЕДКОСТИ (МАКСИМАЛЬНО ПРОСТО) =====
local function GetRarity(part)
    local name = string.lower(part.Name)
    
    -- Проверяем по ключевым словам
    if string.find(name, "legend") or string.find(name, "легенд") then
        return "Legendary"
    elseif string.find(name, "epic") or string.find(name, "эпик") then
        return "Epic"
    elseif string.find(name, "rare") or string.find(name, "редк") then
        return "Rare"
    elseif string.find(name, "uncommon") or string.find(name, "необ") then
        return "Uncommon"
    else
        return "Common"
    end
end

-- ===== ПОЛУЧЕНИЕ НАЗВАНИЯ =====
local function GetName(part)
    local name = part.Name
    -- Убираем цифры и точки в конце
    name = string.gsub(name, "%.%d+$", "")
    name = string.gsub(name, "^mesh_", "")
    name = string.gsub(name, "^Mesh_", "")
    
    -- Если имя стало пустым или состоит из цифр, берём имя родителя
    if name == "" or string.match(name, "^%d+$") then
        local parent = part.Parent
        if parent and parent:IsA("Model") then
            name = parent.Name
            name = string.gsub(name, "%.%d+$", "")
        end
    end
    
    -- Если всё ещё пусто, ставим "Одежда"
    if name == "" then
        name = "Одежда"
    end
    
    return name
end

-- ===== СОЗДАНИЕ ESP =====
local function CreateESP(part)
    if not part or not part:IsA("MeshPart") then return end
    if ESPObjects[part] then return end
    
    local rarityKey = GetRarity(part)
    if not RarityConfig[rarityKey] or not RarityConfig[rarityKey].Enabled then
        return
    end
    
    local color = RarityConfig[rarityKey].Color
    local displayName = GetName(part)
    local rarityRus = RarityConfig[rarityKey].Rus
    
    -- BillboardGui
    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = part
    billboard.Size = UDim2.new(0, 400, 0, 70)
    billboard.StudsOffset = Vector3.new(0, 4, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 9999
    billboard.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Фон
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.5
    frame.BorderSizePixel = 3
    frame.BorderColor3 = color
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame
    
    -- Название (русское)
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0.6, 0)
    nameLabel.Position = UDim2.new(0, 0, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = displayName
    nameLabel.TextColor3 = color
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextStrokeTransparency = 0.2
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.Parent = frame
    
    -- Редкость
    local rarityLabel = Instance.new("TextLabel")
    rarityLabel.Size = UDim2.new(1, 0, 0.3, 0)
    rarityLabel.Position = UDim2.new(0, 0, 0.65, 0)
    rarityLabel.BackgroundTransparency = 1
    rarityLabel.Text = "✦ " .. rarityRus
    rarityLabel.TextColor3 = color
    rarityLabel.TextScaled = true
    rarityLabel.Font = Enum.Font.Gotham
    rarityLabel.TextStrokeTransparency = 0.3
    rarityLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    rarityLabel.Parent = frame
    
    frame.Parent = billboard
    billboard.Parent = part
    
    ESPObjects[part] = billboard
end

-- ===== ОЧИСТКА =====
local function ClearESP()
    for part, billboard in pairs(ESPObjects) do
        if billboard and billboard:IsA("BillboardGui") then
            billboard:Destroy()
        end
    end
    ESPObjects = {}
end

-- ===== ОБНОВЛЕНИЕ =====
local function UpdateESP()
    if not ESPEnabled then
        ClearESP()
        return
    end
    
    -- Удаляем устаревшие
    for part, billboard in pairs(ESPObjects) do
        if not part or not part.Parent or not part:IsA("MeshPart") then
            if billboard then billboard:Destroy() end
            ESPObjects[part] = nil
        else
            local rarity = GetRarity(part)
            if not RarityConfig[rarity] or not RarityConfig[rarity].Enabled then
                if billboard then billboard:Destroy() end
                ESPObjects[part] = nil
            end
        end
    end
    
    -- Сканируем ВСЕ MeshPart
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("MeshPart") then
            if not ESPObjects[obj] then
                CreateESP(obj)
            end
        end
    end
end

-- ===== СОЗДАНИЕ КРАСИВОГО МЕНЮ =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FantomGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Главное окно
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 360, 0, 480)
MainFrame.Position = UDim2.new(0.5, -180, 0.5, -240)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 12, 25)
MainFrame.BackgroundTransparency = 0.05
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- Скругление
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 20)
mainCorner.Parent = MainFrame

-- Неоновый градиент
local glow = Instance.new("UIGradient")
glow.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 50, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 200, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 200))
})
glow.Rotation = 45
glow.Parent = MainFrame

-- Обводка с неоном
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(150, 100, 255)
stroke.Thickness = 2
stroke.Transparency = 0.3
stroke.Parent = MainFrame

-- ===== ЗАГОЛОВОК =====
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0.12, 0)
TitleBar.Position = UDim2.new(0, 0, 0, 0)
TitleBar.BackgroundColor3 = Color3.fromRGB(20, 22, 40)
TitleBar.BackgroundTransparency = 0.2
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 20)
titleCorner.Parent = TitleBar

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.7, 0, 1, 0)
Title.Position = UDim2.new(0.05, 0, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "✦ Fantom 1.0"
Title.TextColor3 = Color3.fromRGB(200, 220, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

-- Кнопка свернуть
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0.12, 0, 0.7, 0)
ToggleBtn.Position = UDim2.new(0.85, 0, 0.15, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(60, 40, 100)
ToggleBtn.BackgroundTransparency = 0.2
ToggleBtn.Text = "−"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.TextScaled = true
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.BorderSizePixel = 0
ToggleBtn.Parent = TitleBar

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 10)
toggleCorner.Parent = ToggleBtn

-- ===== КОНТЕНТ =====
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 0.88, 0)
Content.Position = UDim2.new(0, 0, 0.12, 0)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

-- Кнопка ESP (главная)
local ESPBtn = Instance.new("TextButton")
ESPBtn.Size = UDim2.new(0.92, 0, 0.1, 0)
ESPBtn.Position = UDim2.new(0.04, 0, 0.02, 0)
ESPBtn.BackgroundColor3 = Color3.fromRGB(40, 45, 70)
ESPBtn.BackgroundTransparency = 0.2
ESPBtn.Text = "🔮 ESP: ВЫКЛ"
ESPBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ESPBtn.TextScaled = true
ESPBtn.Font = Enum.Font.GothamBold
ESPBtn.BorderSizePixel = 2
ESPBtn.BorderColor3 = Color3.fromRGB(100, 150, 255)
ESPBtn.Parent = Content

local espCorner = Instance.new("UICorner")
espCorner.CornerRadius = UDim.new(0, 12)
espCorner.Parent = ESPBtn

-- Кнопка "Показать всё" (для быстрого включения всех редкостей)
local AllBtn = Instance.new("TextButton")
AllBtn.Size = UDim2.new(0.44, 0, 0.09, 0)
AllBtn.Position = UDim2.new(0.04, 0, 0.13, 0)
AllBtn.BackgroundColor3 = Color3.fromRGB(40, 60, 40)
AllBtn.BackgroundTransparency = 0.2
AllBtn.Text = "◉ Все"
AllBtn.TextColor3 = Color3.fromRGB(150, 255, 150)
AllBtn.TextScaled = true
AllBtn.Font = Enum.Font.Gotham
AllBtn.BorderSizePixel = 1
AllBtn.BorderColor3 = Color3.fromRGB(100, 200, 100)
AllBtn.Parent = Content

local allCorner = Instance.new("UICorner")
allCorner.CornerRadius = UDim.new(0, 10)
allCorner.Parent = AllBtn

-- Кнопка "Сбросить всё"
local ClearBtn = Instance.new("TextButton")
ClearBtn.Size = UDim2.new(0.44, 0, 0.09, 0)
ClearBtn.Position = UDim2.new(0.52, 0, 0.13, 0)
ClearBtn.BackgroundColor3 = Color3.fromRGB(60, 40, 40)
ClearBtn.BackgroundTransparency = 0.2
ClearBtn.Text = "◯ Сбросить"
ClearBtn.TextColor3 = Color3.fromRGB(255, 150, 150)
ClearBtn.TextScaled = true
ClearBtn.Font = Enum.Font.Gotham
ClearBtn.BorderSizePixel = 1
ClearBtn.BorderColor3 = Color3.fromRGB(200, 100, 100)
ClearBtn.Parent = Content

local clearCorner = Instance.new("UICorner")
clearCorner.CornerRadius = UDim.new(0, 10)
clearCorner.Parent = ClearBtn

-- Создание кнопок редкостей
local function CreateRarityButton(rarityKey, color, yPos)
    local rusName = RarityConfig[rarityKey].Rus
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.85, 0, 0.1, 0)
    btn.Position = UDim2.new(0.075, 0, yPos, 0)
    btn.BackgroundColor3 = color
    btn.BackgroundTransparency = 0.75
    btn.Text = "◯ " .. rusName
    btn.TextColor3 = color
    btn.TextScaled = true
    btn.Font = Enum.Font.Gotham
    btn.BorderSizePixel = 2
    btn.BorderColor3 = color
    btn.Parent = Content
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 10)
    btnCorner.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        RarityConfig[rarityKey].Enabled = not RarityConfig[rarityKey].Enabled
        if RarityConfig[rarityKey].Enabled then
            btn.BackgroundTransparency = 0.2
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Text = "● " .. rusName
        else
            btn.BackgroundTransparency = 0.75
            btn.TextColor3 = color
            btn.Text = "◯ " .. rusName
        end
        if ESPEnabled then UpdateESP() end
    end)
    
    return btn
end

-- Создаём кнопки
local yStart = 0.23
local yStep = 0.13
local rarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary"}
for i, rarity in ipairs(rarityOrder) do
    CreateRarityButton(rarity, RarityConfig[rarity].Color, yStart + (i-1) * yStep)
end

-- ===== ОБРАБОТЧИКИ =====

-- ESP Вкл/Выкл
ESPBtn.MouseButton1Click:Connect(function()
    ESPEnabled = not ESPEnabled
    ESPBtn.Text = ESPEnabled and "🔮 ESP: ВКЛ" or "🔮 ESP: ВЫКЛ"
    ESPBtn.BorderColor3 = ESPEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(100, 150, 255)
    
    if ESPEnabled then
        UpdateESP()
        if not UpdateConnection then
            UpdateConnection = RunService.RenderStepped:Connect(function()
                if ESPEnabled then UpdateESP() end
            end)
        end
    else
        ClearESP()
        if UpdateConnection then
            UpdateConnection:Disconnect()
            UpdateConnection = nil
        end
    end
end)

-- Все
AllBtn.MouseButton1Click:Connect(function()
    for rarity, config in pairs(RarityConfig) do
        config.Enabled = true
    end
    -- Обновляем вид кнопок
    for _, btn in pairs(Content:GetChildren()) do
        if btn:IsA("TextButton") then
            for rarity, config in pairs(RarityConfig) do
                if string.find(btn.Text, config.Rus) then
                    btn.BackgroundTransparency = 0.2
                    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
                    btn.Text = "● " .. config.Rus
                end
            end
        end
    end
    if ESPEnabled then UpdateESP() end
end)

-- Сбросить
ClearBtn.MouseButton1Click:Connect(function()
    for rarity, config in pairs(RarityConfig) do
        config.Enabled = false
    end
    for _, btn in pairs(Content:GetChildren()) do
        if btn:IsA("TextButton") then
            for rarity, config in pairs(RarityConfig) do
                if string.find(btn.Text, config.Rus) then
                    btn.BackgroundTransparency = 0.75
                    btn.TextColor3 = config.Color
                    btn.Text = "◯ " .. config.Rus
                end
            end
        end
    end
    if ESPEnabled then UpdateESP() end
end)

-- Свернуть/Развернуть
local isCollapsed = false
local fullSize = MainFrame.Size
local collapsedSize = UDim2.new(0, 70, 0, 50)

ToggleBtn.MouseButton1Click:Connect(function()
    isCollapsed = not isCollapsed
    ToggleBtn.Text = isCollapsed and "+" or "−"
    
    local targetSize = isCollapsed and collapsedSize or fullSize
    local targetPos = isCollapsed and UDim2.new(0.5, -35, 0.5, -25) or UDim2.new(0.5, -180, 0.5, -240)
    
    local tween = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
        Size = targetSize,
        Position = targetPos
    })
    tween:Play()
    
    Content.Visible = not isCollapsed
    TitleBar.Size = isCollapsed and UDim2.new(1, 0, 1, 0) or UDim2.new(1, 0, 0.12, 0)
end)

-- Горячая клавиша Insert
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

print("✦ SWILL Fantom 1.0 ULTRA загружен!")
print("📌 Нажми Insert для скрытия/показа меню")
print("🔮 Включи ESP и выбери редкости")

MainFrame.Visible = true
