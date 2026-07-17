--[[
    Ryzen FPS One Tap - Полный скрипт для Delta Executor
    Группы: Combat, Visuals, Misc (раскрывающиеся)
    Автор: ixrmane (watermark)
--]]

-- === НАСТРОЙКИ ПО УМОЛЧАНИЮ ===
local SilentAim = {
    Enabled = false,
    TargetPart = "Head", -- Head, Torso, Legs, Random
    FOV = 100, -- радиус в пикселях (10-1000)
    ShowFOV = false
}
local Triggerbot = {
    Enabled = false,
    VisCheck = false
}
local Visuals = {
    ESP = false,
    Skeleton = false,
    Watermark = true
}

-- === СОЗДАНИЕ GUI ===
local GuiService = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RyzenFPSOneTap"
ScreenGui.Parent = GuiService

local MainFrame = Instance.new("Frame")
MainFrame.Name = "Main"
MainFrame.Size = UDim2.new(0, 200, 0, 0)
MainFrame.Position = UDim2.new(0, 10, 0, 100)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- Layout для группировки
local Layout = Instance.new("UIListLayout")
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.VerticalAlignment = Enum.VerticalAlignment.Top
Layout.Padding = UDim.new(0, 2)
Layout.Parent = MainFrame

-- Функция создания категории
local function CreateCategory(name, order)
    local Button = Instance.new("TextButton")
    Button.Name = name .. "Btn"
    Button.Size = UDim2.new(1, 0, 0, 35)
    Button.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.Font = Enum.Font.SourceSansBold
    Button.TextSize = 16
    Button.Text = name
    Button.LayoutOrder = order
    Button.AutoButtonColor = false
    Button.Parent = MainFrame
    return Button
end

local function CreateSettingsFrame(name, order)
    local Frame = Instance.new("Frame")
    Frame.Name = name .. "Settings"
    Frame.Size = UDim2.new(1, 0, 0, 0)
    Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    Frame.BorderSizePixel = 0
    Frame.Visible = false
    Frame.LayoutOrder = order
    Frame.ClipsDescendants = true
    Frame.Parent = MainFrame
    -- Внутренний layout
    local SubLayout = Instance.new("UIListLayout")
    SubLayout.SortOrder = Enum.SortOrder.LayoutOrder
    SubLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    SubLayout.Padding = UDim.new(0, 2)
    SubLayout.Parent = Frame
    return Frame
end

-- Создаём категории
local CombatBtn = CreateCategory("Combat", 1)
local VisualsBtn = CreateCategory("Visuals", 3)
local MiscBtn = CreateCategory("Misc", 5)

local CombatSettings = CreateSettingsFrame("Combat", 2)
local VisualsSettings = CreateSettingsFrame("Visuals", 4)
local MiscSettings = CreateSettingsFrame("Misc", 6)

-- Заполнение Combat
local function AddToggleButton(parent, text, callback, order, defaultState)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -10, 0, 30)
    Btn.Position = UDim2.new(0, 5, 0, 0)
    Btn.BackgroundColor3 = defaultState and Color3.fromRGB(170, 0, 0) or Color3.fromRGB(0, 170, 0)
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.SourceSans
    Btn.TextSize = 14
    Btn.Text = text .. ": OFF"
    Btn.LayoutOrder = order
    Btn.AutoButtonColor = false
    Btn.Parent = parent
    local state = defaultState or false
    Btn.MouseButton1Click:Connect(function()
        state = not state
        Btn.Text = text .. ": " .. (state and "ON" or "OFF")
        Btn.BackgroundColor3 = state and Color3.fromRGB(170, 0, 0) or Color3.fromRGB(0, 170, 0)
        callback(state)
    end)
    return Btn
end

-- Silent Aim Toggle
AddToggleButton(CombatSettings, "Silent Aim", function(v)
    SilentAim.Enabled = v
    -- Показать/скрыть дополнительные настройки
    PartSelection.Visible = v
    FOVSlider.Visible = v
    ShowFOVToggle.Visible = v
end, 1, false)

-- Выбор части тела (PartSelection)
local PartSelection = Instance.new("Frame")
PartSelection.Name = "PartSelection"
PartSelection.Size = UDim2.new(1, 0, 0, 30)
PartSelection.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
PartSelection.BorderSizePixel = 0
PartSelection.LayoutOrder = 2
PartSelection.Visible = false
PartSelection.Parent = CombatSettings

local PartButtons = {}
local parts = {"Head", "Torso", "Legs", "Random"}
for i, part in ipairs(parts) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 45, 0, 25)
    btn.Position = UDim2.new(0, 5 + (i-1)*50, 0, 3)
    btn.BackgroundColor3 = part == "Head" and Color3.fromRGB(80, 80, 200) or Color3.fromRGB(50, 50, 50)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 11
    btn.Text = part
    btn.AutoButtonColor = false
    btn.Parent = PartSelection
    btn.MouseButton1Click:Connect(function()
        SilentAim.TargetPart = part
        for _, b in ipairs(PartButtons) do
            b.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        end
        btn.BackgroundColor3 = Color3.fromRGB(80, 80, 200)
    end)
    table.insert(PartButtons, btn)
end

-- FOV Slider
local FOVSlider = Instance.new("Frame")
FOVSlider.Name = "FOVSlider"
FOVSlider.Size = UDim2.new(1, 0, 0, 40)
FOVSlider.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
FOVSlider.BorderSizePixel = 0
FOVSlider.LayoutOrder = 3
FOVSlider.Visible = false
FOVSlider.Parent = CombatSettings

local FOVLabel = Instance.new("TextLabel")
FOVLabel.Size = UDim2.new(1, -50, 0, 20)
FOVLabel.Position = UDim2.new(0, 5, 0, 5)
FOVLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255, 0)
FOVLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
FOVLabel.Font = Enum.Font.SourceSans
FOVLabel.TextSize = 12
FOVLabel.Text = "FOV Circle: " .. SilentAim.FOV
FOVLabel.Parent = FOVSlider

local function ChangeFOV(delta)
    SilentAim.FOV = math.clamp(SilentAim.FOV + delta, 10, 1000)
    FOVLabel.Text = "FOV Circle: " .. SilentAim.FOV
end

local FOVMinus = Instance.new("TextButton")
FOVMinus.Size = UDim2.new(0, 20, 0, 20)
FOVMinus.Position = UDim2.new(0, 5, 0, 25)
FOVMinus.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
FOVMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
FOVMinus.Font = Enum.Font.SourceSansBold
FOVMinus.TextSize = 14
FOVMinus.Text = "<"
FOVMinus.AutoButtonColor = false
FOVMinus.Parent = FOVSlider
FOVMinus.MouseButton1Click:Connect(function() ChangeFOV(-10) end)

local FOVPlus = Instance.new("TextButton")
FOVPlus.Size = UDim2.new(0, 20, 0, 20)
FOVPlus.Position = UDim2.new(0, 155, 0, 25)
FOVPlus.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
FOVPlus.TextColor3 = Color3.fromRGB(255, 255, 255)
FOVPlus.Font = Enum.Font.SourceSansBold
FOVPlus.TextSize = 14
FOVPlus.Text = ">"
FOVPlus.AutoButtonColor = false
FOVPlus.Parent = FOVSlider
FOVPlus.MouseButton1Click:Connect(function() ChangeFOV(10) end)

-- Show FOV Circle toggle (маленькая, появляется при Silent Aim)
local ShowFOVToggle = AddToggleButton(CombatSettings, "Show FOV Circle", function(v)
    SilentAim.ShowFOV = v
end, 4, false)
ShowFOVToggle.Visible = false

-- Triggerbot
AddToggleButton(CombatSettings, "Triggerbot", function(v)
    Triggerbot.Enabled = v
    VisCheckToggle.Visible = v
end, 5, false)

-- Visibility Check (маленькая, появляется при Triggerbot)
local VisCheckToggle = AddToggleButton(CombatSettings, "Visibility Check", function(v)
    Triggerbot.VisCheck = v
end, 6, false)
VisCheckToggle.Visible = false

-- Заполнение Visuals
AddToggleButton(VisualsSettings, "ESP Boxes", function(v) Visuals.ESP = v end, 1, false)
AddToggleButton(VisualsSettings, "Skeleton ESP", function(v) Visuals.Skeleton = v end, 2, false)
AddToggleButton(VisualsSettings, "Watermark", function(v) Visuals.Watermark = v end, 3, true)

-- Misc пока пусто, можно добавить заглушку
local MiscLabel = Instance.new("TextLabel")
MiscLabel.Size = UDim2.new(1, -10, 0, 30)
MiscLabel.Position = UDim2.new(0, 5, 0, 5)
MiscLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255, 0)
MiscLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
MiscLabel.Font = Enum.Font.SourceSans
MiscLabel.TextSize = 14
MiscLabel.Text = "Скоро новые функции"
MiscLabel.LayoutOrder = 1
MiscLabel.Parent = MiscSettings

-- === ЛОГИКА РАСКРЫТИЯ ГРУПП ===
local function CollapseAll(except)
    for _, frame in pairs({CombatSettings, VisualsSettings, MiscSettings}) do
        if frame ~= except then
            frame.Visible = false
            -- Анимация высоты
            frame.Size = UDim2.new(1, 0, 0, 0)
        end
    end
end

local function ToggleCategory(settingsFrame)
    if settingsFrame.Visible then
        -- Скрыть
        settingsFrame.Visible = false
        settingsFrame.Size = UDim2.new(1, 0, 0, 0)
    else
        CollapseAll(settingsFrame)
        settingsFrame.Visible = true
        -- Автовысота: пересчитать размер детей
        local totalHeight = 0
        for _, child in ipairs(settingsFrame:GetChildren()) do
            if child:IsA("GuiObject") then
                totalHeight = totalHeight + child.Size.Y.Offset
            end
        end
        settingsFrame.Size = UDim2.new(1, 0, 0, totalHeight + #settingsFrame:GetChildren() * 2)
    end
    -- Обновить размер главного фрейма
    local sumHeight = 0
    for _, child in ipairs(MainFrame:GetChildren()) do
        if child:IsA("GuiObject") and child.Visible then
            sumHeight = sumHeight + child.Size.Y.Offset
        end
    end
    MainFrame.Size = UDim2.new(0, 200, 0, sumHeight + #MainFrame:GetChildren() * 2)
end

CombatBtn.MouseButton1Click:Connect(function() ToggleCategory(CombatSettings) end)
VisualsBtn.MouseButton1Click:Connect(function() ToggleCategory(VisualsSettings) end)
MiscBtn.MouseButton1Click:Connect(function() ToggleCategory(MiscSettings) end)

-- === SILENT AIM ===
local camera = workspace.CurrentCamera
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = false
FOVCircle.Thickness = 2
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Transparency = 0.8
FOVCircle.Radius = SilentAim.FOV
FOVCircle.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)

-- Функция получения цели для Silent Aim (ближайший враг в FOV круге на экране)
local function GetSilentAimTarget()
    local center = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
    local closestDist = SilentAim.FOV
    local targetPlayer = nil
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local pos, onScreen = camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
            if onScreen then
                local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    targetPlayer = player
                end
            end
        end
    end
    return targetPlayer
end

-- Хук Raycast для Silent Aim
local oldRaycast = workspace.Raycast
workspace.Raycast = function(origin, direction, raycastParams, ...)
    if SilentAim.Enabled then
        local target = GetSilentAimTarget()
        if target and target.Character then
            local targetChar = target.Character
            -- Определяем часть для аима
            local aimPart = nil
            local partName = SilentAim.TargetPart
            if partName == "Random" then
                local parts = {"Head", "Torso", "LeftLeg", "RightLeg"}
                partName = parts[math.random(1, #parts)]
            end
            if partName == "Legs" then
                aimPart = targetChar:FindFirstChild("LeftLeg") or targetChar:FindFirstChild("RightLeg")
            else
                aimPart = targetChar:FindFirstChild(partName)
            end
            if not aimPart then
                aimPart = targetChar:FindFirstChild("HumanoidRootPart")
            end
            if aimPart then
                -- Проверяем, что луч направлен примерно в сторону цели (FOV проверка)
                local targetScreenPos = camera:WorldToViewportPoint(aimPart.Position)
                local center = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
                local screenDist = (Vector2.new(targetScreenPos.X, targetScreenPos.Y) - center).Magnitude
                if screenDist <= SilentAim.FOV then
                    -- Выполняем честный луч с игнорированием своего персонажа
                    local ignoreList = {LocalPlayer.Character}
                    local ray = Ray.new(origin, (aimPart.Position - origin).Unit * 1000)
                    local part, pos, norm, mat = workspace:FindPartOnRayWithIgnoreList(ray, ignoreList)
                    if part and part:IsDescendantOf(targetChar) then
                        -- Создаём поддельный RaycastResult
                        local result = RaycastResult.new(part, pos, norm, mat)
                        return result
                    end
                end
            end
        end
    end
    return oldRaycast(workspace, origin, direction, raycastParams, ...)
end

-- Обновление FOV Circle
RunService.RenderStepped:Connect(function()
    FOVCircle.Radius = SilentAim.FOV
    FOVCircle.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
    FOVCircle.Visible = SilentAim.Enabled and SilentAim.ShowFOV
end)

-- === TRIGGERBOT ===
local VirtualInputManager = game:GetService("VirtualInputManager")
RunService.RenderStepped:Connect(function()
    if not Triggerbot.Enabled then return end
    local center = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
    -- Делаем луч из камеры в центр экрана
    local ray = camera:ViewportPointToRay(center.X, center.Y)
    local ignoreList = {LocalPlayer.Character}
    local part, pos = workspace:FindPartOnRayWithIgnoreList(ray, ignoreList)
    if part then
        local player = Players:GetPlayerFromCharacter(part.Parent)
        if player and player ~= LocalPlayer then
            -- Проверка видимости, если включена
            if Triggerbot.VisCheck then
                local visRay = Ray.new(ray.Origin, (pos - ray.Origin).Unit * 1000)
                local visPart = workspace:FindPartOnRayWithIgnoreList(visRay, ignoreList)
                if visPart and visPart:IsDescendantOf(player.Character) then
                    VirtualInputManager:SendMouseButtonEvent(center.X, center.Y, 0, true, game, 1)
                    wait(0.05)
                    VirtualInputManager:SendMouseButtonEvent(center.X, center.Y, 0, false, game, 1)
                end
            else
                VirtualInputManager:SendMouseButtonEvent(center.X, center.Y, 0, true, game, 1)
                wait(0.05)
                VirtualInputManager:SendMouseButtonEvent(center.X, center.Y, 0, false, game, 1)
            end
        end
    end
end)

-- === ESP ===
local espConnections = {}
local espDrawings = {}

-- Функция очистки ESP
local function ClearESP()
    for _, v in pairs(espDrawings) do
        if v.Remove then v:Remove() end
    end
    table.clear(espDrawings)
    for _, conn in pairs(espConnections) do
        conn:Disconnect()
    end
    table.clear(espConnections)
end

-- Пары костей для скелетона
local skeletonPairs = {
    {"Head", "UpperTorso"},
    {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"},
    {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"},
    {"RightUpperArm", "RightLowerArm"},
    {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"},
    {"RightUpperLeg", "RightLowerLeg"},
    {"RightLowerLeg", "RightFoot"}
}

local function CreateESPForPlayer(player)
    if player == LocalPlayer then return end
    local character = player.Character
    if not character then return end

    -- Box
    local box = Drawing.new("Square")
    box.Visible = false
    box.Color = Color3.fromRGB(255, 0, 0)
    box.Thickness = 2
    box.Filled = false
    espDrawings[player.UserId .. "_box"] = box

    -- Name
    local nameTag = Drawing.new("Text")
    nameTag.Visible = false
    nameTag.Text = player.Name
    nameTag.Size = 14
    nameTag.Color = Color3.fromRGB(255, 255, 255)
    nameTag.Center = true
    nameTag.Outline = true
    nameTag.OutlineColor = Color3.fromRGB(0, 0, 0)
    espDrawings[player.UserId .. "_name"] = nameTag

    -- HP Bar
    local hpBar = Drawing.new("Line")
    hpBar.Visible = false
    hpBar.Color = Color3.fromRGB(0, 255, 0)
    hpBar.Thickness = 3
    espDrawings[player.UserId .. "_hp"] = hpBar

    -- Skeleton lines
    local skeletonLines = {}
    for i, pair in ipairs(skeletonPairs) do
        local line = Drawing.new("Line")
        line.Visible = false
        line.Color = Color3.fromRGB(0, 255, 255)
        line.Thickness = 1
        skeletonLines[pair[1] .. "_" .. pair[2]] = line
        espDrawings[player.UserId .. "_skel_" .. i] = line
    end

    local function update()
        if not character or not character:FindFirstChild("HumanoidRootPart") then
            box.Visible = false
            nameTag.Visible = false
            hpBar.Visible = false
            for _, l in pairs(skeletonLines) do l.Visible = false end
            return
        end
        local root = character.HumanoidRootPart
        local head = character:FindFirstChild("Head")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid or not head then
            box.Visible = false
            nameTag.Visible = false
            hpBar.Visible = false
            for _, l in pairs(skeletonLines) do l.Visible = false end
            return
        end

        local rootPos, onScreen = camera:WorldToViewportPoint(root.Position)
        local scale = 1000 / math.max((camera.CFrame.Position - root.Position).Magnitude, 1)
        local width = math.clamp(15 * scale, 10, 80)
        local height = math.clamp(40 * scale, 20, 160)

        if onScreen then
            box.Size = Vector2.new(width, height)
            box.Position = Vector2.new(rootPos.X - width/2, rootPos.Y - height/2)
            box.Visible = Visuals.ESP

            -- Name
            nameTag.Position = Vector2.new(rootPos.X, rootPos.Y - height/2 - 12)
            nameTag.Visible = Visuals.ESP

            -- HP Bar
            local health = humanoid.Health / humanoid.MaxHealth
            local hpHeight = height * health
            local hpX = rootPos.X - width/2 - 4
            local hpY = rootPos.Y + height/2 - hpHeight
            hpBar.From = Vector2.new(hpX, hpY)
            hpBar.To = Vector2.new(hpX, hpY + hpHeight)
            hpBar.Color = Color3.fromRGB(255 * (1 - health), 255 * health, 0)
            hpBar.Visible = Visuals.ESP

            -- Skeleton
            if Visuals.Skeleton then
                for _, pair in ipairs(skeletonPairs) do
                    local partA = character:FindFirstChild(pair[1])
                    local partB = character:FindFirstChild(pair[2])
                    local line = skeletonLines[pair[1] .. "_" .. pair[2]]
                    if line and partA and partB then
                        local posA, onA = camera:WorldToViewportPoint(partA.Position)
                        local posB, onB = camera:WorldToViewportPoint(partB.Position)
                        if onA and onB then
                            line.From = Vector2.new(posA.X, posA.Y)
                            line.To = Vector2.new(posB.X, posB.Y)
                            line.Visible = true
                        else
                            line.Visible = false
                        end
                    else
                        line.Visible = false
                    end
                end
         
