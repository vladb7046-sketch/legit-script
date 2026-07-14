--// Universal Legit Aimbot, Hitbox Expander & ESP
--// Работает на Delta Executor (Mobile)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ================== НАСТРОЙКИ ПО УМОЛЧАНИЮ ==================
local Aimbot = {
    Enabled = false,
    AimPart = "Head",            -- "Head", "HumanoidRootPart", "UpperTorso" и т.д.
    FOV = 120,                   -- радиус FOV в пикселях
    Smoothness = 0.2,            -- скорость плавного прицеливания (0.1 - 0.5)
    TeamCheck = true,
    VisibilityCheck = true
}

local ESP = {
    Enabled = false,
    Boxes = true,
    Names = true,
    Distance = true,
    Health = true,
    Snaplines = false,
    TeamColor = true,
    TextSize = 14,
    BoxColor = Color3.fromRGB(255, 255, 255),
    SnaplineColor = Color3.fromRGB(255, 255, 255)
}

local Hitbox = {
    Enabled = false,
    Multiplier = 1.5,            -- множитель размера частей (1 = оригинал)
    Transparency = 0.6
}

-- ================== GUI МЕНЮ ==================
local function createGUI()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "LegitCheats"
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    ScreenGui.ResetOnSpawn = false

    -- Кнопка открытия меню
    local ToggleButton = Instance.new("TextButton")
    ToggleButton.Size = UDim2.new(0, 100, 0, 50)
    ToggleButton.Position = UDim2.new(1, -110, 0.05, 0)
    ToggleButton.Text = "EXPLOIT"
    ToggleButton.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    ToggleButton.TextColor3 = Color3.new(1, 1, 1)
    ToggleButton.Font = Enum.Font.SourceSansBold
    ToggleButton.TextSize = 18
    ToggleButton.Parent = ScreenGui

    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 240, 0, 300)
    MainFrame.Position = UDim2.new(1, -250, 0.05, 60)
    MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    MainFrame.BorderSizePixel = 0
    MainFrame.Visible = false
    MainFrame.Parent = ScreenGui

    -- Заголовок
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 30)
    Title.Text = "Legit Cheats"
    Title.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    Title.TextColor3 = Color3.new(1, 1, 1)
    Title.Font = Enum.Font.SourceSansBold
    Title.TextSize = 16
    Title.Parent = MainFrame

    -- Функция создания чекбоксов и слайдеров
    local function createCheckbox(parent, yOffset, text, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -10, 0, 25)
        frame.Position = UDim2.new(0, 5, 0, yOffset)
        frame.BackgroundTransparency = 1
        frame.Parent = parent

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.7, 0, 1, 0)
        label.Text = text
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.new(1, 1, 1)
        label.Font = Enum.Font.SourceSans
        label.TextSize = 14
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame

        local box = Instance.new("TextButton")
        box.Size = UDim2.new(0.3, 0, 1, 0)
        box.Position = UDim2.new(0.7, 0, 0, 0)
        box.Text = "OFF"
        box.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
        box.TextColor3 = Color3.new(1, 1, 1)
        box.Font = Enum.Font.SourceSansBold
        box.TextSize = 14
        box.Parent = frame

        local state = false
        box.MouseButton1Click:Connect(function()
            state = not state
            box.Text = state and "ON" or "OFF"
            box.BackgroundColor3 = state and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(100, 100, 100)
            callback(state)
        end)
        return {Toggle = function(s) state = s; box.Text = s and "ON" or "OFF"; box.BackgroundColor3 = s and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(100, 100, 100) end}
    end

    local function createSlider(parent, yOffset, text, min, max, default, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -10, 0, 45)
        frame.Position = UDim2.new(0, 5, 0, yOffset)
        frame.BackgroundTransparency = 1
        frame.Parent = parent

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 0, 20)
        label.Text = text .. ": " .. tostring(default)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.new(1, 1, 1)
        label.Font = Enum.Font.SourceSans
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame

        local slider = Instance.new("TextBox")
        slider.Size = UDim2.new(0.6, 0, 0, 20)
        slider.Position = UDim2.new(0.4, 0, 20, 0)
        slider.Text = tostring(default)
        slider.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        slider.TextColor3 = Color3.new(1, 1, 1)
        slider.Font = Enum.Font.SourceSans
        slider.TextSize = 12
        slider.Parent = frame

        slider.FocusLost:Connect(function(enter)
            local val = tonumber(slider.Text)
            if val then
                val = math.clamp(val, min, max)
                slider.Text = tostring(val)
                label.Text = text .. ": " .. tostring(val)
                callback(val)
            else
                slider.Text = tostring(default)
            end
        end)
        return {SetValue = function(v) slider.Text = tostring(v); label.Text = text .. ": " .. tostring(v); callback(v) end}
    end

    -- AIMBOT секция
    local aimLabel = Instance.new("TextLabel")
    aimLabel.Size = UDim2.new(1, 0, 0, 20)
    aimLabel.Position = UDim2.new(0, 0, 0, 35)
    aimLabel.Text = "AIMBOT"
    aimLabel.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    aimLabel.TextColor3 = Color3.new(1, 1, 1)
    aimLabel.Font = Enum.Font.SourceSansBold
    aimLabel.TextSize = 13
    aimLabel.Parent = MainFrame

    local aimToggle = createCheckbox(MainFrame, 60, "Enable", function(s) Aimbot.Enabled = s end)
    local fovSlider = createSlider(MainFrame, 90, "FOV", 30, 300, 120, function(v) Aimbot.FOV = v end)
    local smoothSlider = createSlider(MainFrame, 140, "Smooth", 0.1, 0.5, 0.2, function(v) Aimbot.Smoothness = v end)
    local aimPartSlider = createSlider(MainFrame, 190, "AimPart", 1, 2, 1, function(v)
        local parts = {"Head", "HumanoidRootPart"}
        Aimbot.AimPart = parts[v] or "Head"
    end)
    aimPartSlider.SetValue(1) -- 1=Head, 2=HRP

    -- ESP секция
    local espLabel = Instance.new("TextLabel")
    espLabel.Size = UDim2.new(1, 0, 0, 20)
    espLabel.Position = UDim2.new(0, 0, 0, 230)
    espLabel.Text = "ESP"
    espLabel.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    espLabel.TextColor3 = Color3.new(1, 1, 1)
    espLabel.Font = Enum.Font.SourceSansBold
    espLabel.TextSize = 13
    espLabel.Parent = MainFrame

    local espToggle = createCheckbox(MainFrame, 255, "Enable", function(s) ESP.Enabled = s end)
    local boxToggle = createCheckbox(MainFrame, 285, "Boxes", function(s) ESP.Boxes = s end)
    local nameToggle = createCheckbox(MainFrame, 315, "Names", function(s) ESP.Names = s end)
    local distToggle = createCheckbox(MainFrame, 345, "Distance", function(s) ESP.Distance = s end)
    local healthToggle = createCheckbox(MainFrame, 375, "Health", function(s) ESP.Health = s end)
    local snapToggle = createCheckbox(MainFrame, 405, "Snaplines", function(s) ESP.Snaplines = s end)

    -- HITBOX секция
    local hitboxLabel = Instance.new("TextLabel")
    hitboxLabel.Size = UDim2.new(1, 0, 0, 20)
    hitboxLabel.Position = UDim2.new(0, 0, 0, 435)
    hitboxLabel.Text = "HITBOX"
    hitboxLabel.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    hitboxLabel.TextColor3 = Color3.new(1, 1, 1)
    hitboxLabel.Font = Enum.Font.SourceSansBold
    hitboxLabel.TextSize = 13
    hitboxLabel.Parent = MainFrame

    local hitboxToggle = createCheckbox(MainFrame, 460, "Enable", function(s) Hitbox.Enabled = s end)
    local multiSlider = createSlider(MainFrame, 490, "Multiplier", 1.0, 3.0, 1.5, function(v) Hitbox.Multiplier = v end)

    ToggleButton.MouseButton1Click:Connect(function()
        MainFrame.Visible = not MainFrame.Visible
    end)
end
createGUI()

-- ================== ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ==================
local function isTeammate(player)
    if not Aimbot.TeamCheck then return false end
    return player.Team == LocalPlayer.Team and player.Team ~= nil
end

local function isVisible(part)
    if not Aimbot.VisibilityCheck then return true end
    local origin = Camera.CFrame.Position
    local direction = (part.Position - origin).Unit * (part.Position - origin).Magnitude
    local raycastParams = RaycastParams.new()
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, part.Parent}
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    local result = workspace:Raycast(origin, direction, raycastParams)
    return result == nil or result.Instance:IsDescendantOf(part.Parent)
end

local function getClosestPlayerInFOV()
    local mousePos = UserInputService:GetMouseLocation()
    local closest = nil
    local minDistance = Aimbot.FOV
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and not isTeammate(plr) then
            local aimPart = plr.Character:FindFirstChild(Aimbot.AimPart) or plr.Character:FindFirstChild("Head")
            if aimPart and isVisible(aimPart) then
                local screenPos, onScreen = Camera:WorldToViewportPoint(aimPart.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    if dist < minDistance then
                        minDistance = dist
                        closest = plr
                    end
                end
            end
        end
    end
    return closest
end

-- ================== АИМБОТ ==================
RunService.RenderStepped:Connect(function()
    if not Aimbot.Enabled then return end
    local target = getClosestPlayerInFOV()
    if target and target.Character then
        local aimPart = target.Character:FindFirstChild(Aimbot.AimPart) or target.Character:FindFirstChild("Head")
        if aimPart then
            local targetPos = aimPart.Position
            local camCFrame = Camera.CFrame
            local newCFrame = CFrame.new(camCFrame.Position, targetPos)
            Camera.CFrame = camCFrame:Lerp(newCFrame, Aimbot.Smoothness)
        end
    end
end)

-- ================== ESP (используем Drawing) ==================
local drawings = {}
local function clearESP()
    for _, d in pairs(drawings) do
        if d.Remove then d:Remove() end
    end
    drawings = {}
end

local function createDrawing(type, properties)
    local d = Drawing.new(type)
    for k, v in pairs(properties) do
        d[k] = v
    end
    table.insert(drawings, d)
    return d
end

RunService.RenderStepped:Connect(function()
    clearESP()
    if not ESP.Enabled then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local humanoidRootPart = plr.Character:FindFirstChild("HumanoidRootPart")
            local head = plr.Character:FindFirstChild("Head")
            if not humanoidRootPart or not head then continue end

            local rootPos, onScreenRoot = Camera:WorldToViewportPoint(humanoidRootPart.Position)
            local headPos, onScreenHead = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
            if not onScreenRoot and not onScreenHead then continue end

            local height = (headPos - rootPos).Magnitude
            local width = height / 2
            local topLeft = Vector2.new(rootPos.X - width/2, headPos.Y)
            local bottomRight = Vector2.new(rootPos.X + width/2, rootPos.Y)

            local color = ESP.TeamColor and (plr.Team and plr.Team.TeamColor.Color or Color3.fromRGB(255, 255, 255)) or ESP.BoxColor

            if ESP.Boxes then
                createDrawing("Square", {
                    Position = topLeft,
                    Size = bottomRight - topLeft,
                    Color = color,
                    Thickness = 1,
                    Filled = false,
                    Visible = true
                })
            end

            if ESP.Snaplines then
                createDrawing("Line", {
                    From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y),
                    To = Vector2.new(rootPos.X, rootPos.Y),
                    Color = ESP.SnaplineColor,
                    Thickness = 1,
                    Visible = true
                })
            end

            if ESP.Names then
                createDrawing("Text", {
                    Text = plr.Name,
                    Position = Vector2.new(rootPos.X, topLeft.Y - 15),
                    Color = color,
                    Size = ESP.TextSize,
                    Center = true,
                    Outline = true,
                    Visible = true
                })
            end

            if ESP.Distance then
                local dist = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character.HumanoidRootPart.Position or Vector3.zero)
                dist = (humanoidRootPart.Position - dist).Magnitude
                createDrawing("Text", {
                    Text = math.floor(dist) .. "m",
                    Position = Vector2.new(rootPos.X, bottomRight.Y + 5),
                    Color = color,
                    Size = ESP.TextSize,
                    Center = true,
                    Outline = true,
                    Visible = true
                })
            end

            if ESP.Health then
                local humanoid = plr.Character:FindFirstChild("Humanoid")
                if humanoid then
                    local health = humanoid.Health / humanoid.MaxHealth
                    local barWidth = width * 0.8
                    local barX = rootPos.X - barWidth/2
                    createDrawing("Line", {
                        From = Vector2.new(barX, bottomRight.Y + 15),
                        To = Vector2.new(barX + barWidth, bottomRight.Y + 15),
                        Color = Color3.fromRGB(255, 0, 0),
                        Thickness = 3,
                        Visible = true
                    })
                    createDrawing("Line", {
                        From = Vector2.new(barX, bottomRight.Y + 15),
                        To = Vector2.new(barX + barWidth * health, bottomRight.Y + 15),
                        Color = Color3.fromRGB(0, 255, 0),
                        Thickness = 3,
                        Visible = true
                    })
                end
            end
        end
    end
end)

-- ================== ХИТБОКСЫ ==================
local bodyParts = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg",
                    "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm",
                    "LeftLowerArm", "RightLowerArm", "LeftUpperLeg", "RightUpperLeg",
                    "LeftLowerLeg", "RightLowerLeg"}

local originalSizes = {}

local function applyHitboxes(character)
    for _, partName in ipairs(bodyParts) do
        local part = character:FindFirstChild(partName)
        if part and part:IsA("BasePart") then
            if not originalSizes[part] then
                originalSizes[part] = part.Size
            end
            part.Size = originalSizes[part] * Hitbox.Multiplier
            part.Transparency = Hitbox.Transparency
        end
    end
end

local function restoreHitboxes(character)
    for _, partName in ipairs(bodyParts) do
        local part = character:FindFirstChild(partName)
        if part and part:IsA("BasePart") and originalSizes[part] then
            part.Size = originalSizes[part]
            part.Transparency = 0
            originalSizes[part] = nil
        end
    end
end

RunService.RenderStepped:Connect(function()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            if Hitbox.Enabled then
                applyHitboxes(plr.Character)
            else
                restoreHitboxes(plr.Character)
            end
        end
    end
end)

-- Очистка при отключении скрипта (необязательно)
game:GetService("CoreGui").ChildRemoved:Connect(function(child)
    if child.Name == "LegitCheats" then
        Hitbox.Enabled = false
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character then restoreHitboxes(plr.Character) end
        end
        clearESP()
    end
end)
