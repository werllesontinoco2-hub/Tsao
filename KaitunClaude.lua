-- Serviços
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Configurações Iniciais
local Config = {
    ESP = true,
    Aimbot = false,
    FOVCircle = true,
    TeamCheck = true,
    FOVRadius = 150,
    Smoothness = 0.25, -- 0.1 = rápido / 1 = lento (ou 1 para instantâneo)
    TargetPart = "Head", -- "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"
    Keybind = Enum.KeyCode.LeftAlt,
    UseKeybind = true
}

local AimActive = false

-- ==========================================
-- 1. CRIAR PAINEL UI
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PasseioPanel"
ScreenGui.ResetOnSpawn = false
-- Tenta usar CoreGui se o executor permitir, senão PlayerGui
pcall(function()
    if gethui then
        ScreenGui.Parent = gethui()
    else
        ScreenGui.Parent = game:GetService("CoreGui")
    end
end)
if not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Janela Principal
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 330)
MainFrame.Position = UDim2.new(0, 20, 0, 80)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
Title.Text = " [FPS] PASSEIO PANEL"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = MainFrame
local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = Title

-- Botão de Fechar/Esconder
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 30, 0, 30)
MinimizeBtn.Position = UDim2.new(1, -32, 0, 3)
MinimizeBtn.BackgroundTransparency = 1
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
MinimizeBtn.TextSize = 20
MinimizeBtn.Parent = Title

-- Função auxiliar para criar toggles
local function CreateToggle(text, yPos, default, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 230, 0, 28)
    Btn.Position = UDim2.new(0, 15, 0, yPos)
    Btn.BackgroundColor3 = default and Color3.fromRGB(60, 130, 220) or Color3.fromRGB(45, 45, 55)
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 12
    Btn.Text = text .. ": " .. (default and "ON" or "OFF")
    Btn.Parent = MainFrame
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = Btn

    local state = default
    Btn.MouseButton1Click:Connect(function()
        state = not state
        Btn.BackgroundColor3 = state and Color3.fromRGB(60, 130, 220) or Color3.fromRGB(45, 45, 55)
        Btn.Text = text .. ": " .. (state and "ON" or "OFF")
        callback(state)
    end)
end

CreateToggle("ESP", 45, Config.ESP, function(v) Config.ESP = v end)
CreateToggle("Aimbot (Camera)", 78, Config.Aimbot, function(v) Config.Aimbot = v end)
CreateToggle("FOV Circle", 111, Config.FOVCircle, function(v) Config.FOVCircle = v end)
CreateToggle("Team Check", 144, Config.TeamCheck, function(v) Config.TeamCheck = v end)

-- Seletor de Parte do Corpo
local PartLabel = Instance.new("TextLabel")
PartLabel.Size = UDim2.new(1, -30, 0, 20)
PartLabel.Position = UDim2.new(0, 15, 0, 180)
PartLabel.BackgroundTransparency = 1
PartLabel.Text = "Alvo do Aimbot: " .. Config.TargetPart
PartLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
PartLabel.Font = Enum.Font.Gotham
PartLabel.TextSize = 12
PartLabel.TextXAlignment = Enum.TextXAlignment.Left
PartLabel.Parent = MainFrame

local PartsList = {"Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}
local CurrentPartIndex = 1

local CyclePartBtn = Instance.new("TextButton")
CyclePartBtn.Size = UDim2.new(0, 230, 0, 28)
CyclePartBtn.Position = UDim2.new(0, 15, 0, 202)
CyclePartBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
CyclePartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CyclePartBtn.Font = Enum.Font.Gotham
CyclePartBtn.TextSize = 12
CyclePartBtn.Text = "Trocar Parte do Corpo"
CyclePartBtn.Parent = MainFrame
local CycleCorner = Instance.new("UICorner")
CycleCorner.CornerRadius = UDim.new(0, 6)
CycleCorner.Parent = CyclePartBtn

CyclePartBtn.MouseButton1Click:Connect(function()
    CurrentPartIndex = (CurrentPartIndex % #PartsList) + 1
    Config.TargetPart = PartsList[CurrentPartIndex]
    PartLabel.Text = "Alvo do Aimbot: " .. Config.TargetPart
end)

-- Ajuste de FOV (+ / -)
local FovLabel = Instance.new("TextLabel")
FovLabel.Size = UDim2.new(1, -30, 0, 20)
FovLabel.Position = UDim2.new(0, 15, 0, 238)
FovLabel.BackgroundTransparency = 1
FovLabel.Text = "FOV: " .. Config.FOVRadius
FovLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
FovLabel.Font = Enum.Font.Gotham
FovLabel.TextSize = 12
FovLabel.TextXAlignment = Enum.TextXAlignment.Left
FovLabel.Parent = MainFrame

local FovMinus = Instance.new("TextButton")
FovMinus.Size = UDim2.new(0, 110, 0, 26)
FovMinus.Position = UDim2.new(0, 15, 0, 260)
FovMinus.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
FovMinus.Text = "- 10"
FovMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
FovMinus.Parent = MainFrame

local FovPlus = Instance.new("TextButton")
FovPlus.Size = UDim2.new(0, 110, 0, 26)
FovPlus.Position = UDim2.new(0, 135, 0, 260)
FovPlus.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
FovPlus.Text = "+ 10"
FovPlus.TextColor3 = Color3.fromRGB(255, 255, 255)
FovPlus.Parent = MainFrame

FovMinus.MouseButton1Click:Connect(function()
    Config.FOVRadius = math.max(30, Config.FOVRadius - 10)
    FovLabel.Text = "FOV: " .. Config.FOVRadius
end)
FovPlus.MouseButton1Click:Connect(function()
    Config.FOVRadius = math.min(600, Config.FOVRadius + 10)
    FovLabel.Text = "FOV: " .. Config.FOVRadius
end)

-- Botão Mobile para Segurar/Ativar Aimbot
local MobileAimBtn = Instance.new("TextButton")
MobileAimBtn.Size = UDim2.new(0, 60, 0, 60)
MobileAimBtn.Position = UDim2.new(1, -90, 0.5, -30)
MobileAimBtn.BackgroundColor3 = Color3.fromRGB(60, 130, 220)
MobileAimBtn.Text = "AIM"
MobileAimBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MobileAimBtn.Font = Enum.Font.GothamBold
MobileAimBtn.TextSize = 14
MobileAimBtn.Parent = ScreenGui
local MobileCorner = Instance.new("UICorner")
MobileCorner.CornerRadius = UDim.new(1, 0)
MobileCorner.Parent = MobileAimBtn

MobileAimBtn.MouseButton1Down:Connect(function() AimActive = true end)
MobileAimBtn.MouseButton1Up:Connect(function() AimActive = false end)

MinimizeBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- ==========================================
-- 2. FOV CIRCLE (Usando Drawing API)
-- ==========================================
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.NumSides = 60
FOVCircle.Radius = Config.FOVRadius
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Transparency = 0.7
FOVCircle.Filled = false

-- ==========================================
-- 3. SISTEMA DE ESP
-- ==========================================
local ESPCache = {}

local function CreateESP(player)
    local Box = Drawing.new("Square")
    Box.Thickness = 1
    Box.Filled = false
    Box.Color = Color3.fromRGB(255, 60, 60)
    Box.Visible = false

    local NameTag = Drawing.new("Text")
    NameTag.Size = 13
    NameTag.Center = true
    NameTag.Outline = true
    NameTag.Color = Color3.fromRGB(255, 255, 255)
    NameTag.Visible = false

    local DistTag = Drawing.new("Text")
    DistTag.Size = 12
    DistTag.Center = true
    DistTag.Outline = true
    DistTag.Color = Color3.fromRGB(200, 200, 200)
    DistTag.Visible = false

    ESPCache[player] = {Box = Box, Name = NameTag, Dist = DistTag}
end

local function RemoveESP(player)
    if ESPCache[player] then
        ESPCache[player].Box:Remove()
        ESPCache[player].Name:Remove()
        ESPCache[player].Dist:Remove()
        ESPCache[player] = nil
    end
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then CreateESP(p) end
end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(RemoveESP)

-- ==========================================
-- 4. FUNÇÃO PARA PEGAR PARTE DO CORPO (R6/R15)
-- ==========================================
local function GetTargetPart(character, partName)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return nil end
    
    local isR15 = humanoid.RigType == Enum.HumanoidRigType.R15

    if partName == "Head" then
        return character:FindFirstChild("Head")
    elseif partName == "Torso" then
        return isR15 and (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso"))
            or character:FindFirstChild("Torso")
    elseif partName == "LeftArm" then
        return isR15 and (character:FindFirstChild("LeftUpperArm") or character:FindFirstChild("Left Arm"))
            or character:FindFirstChild("Left Arm")
    elseif partName == "RightArm" then
        return isR15 and (character:FindFirstChild("RightUpperArm") or character:FindFirstChild("Right Arm"))
            or character:FindFirstChild("Right Arm")
    elseif partName == "LeftLeg" then
        return isR15 and (character:FindFirstChild("LeftUpperLeg") or character:FindFirstChild("Left Leg"))
            or character:FindFirstChild("Left Leg")
    elseif partName == "RightLeg" then
        return isR15 and (character:FindFirstChild("RightUpperLeg") or character:FindFirstChild("Right Leg"))
            or character:FindFirstChild("Right Leg")
    end
    return character:FindFirstChild("Head")
end

-- ==========================================
-- 5. LOOP PRINCIPAL (ESP + AIMBOT + FOV)
-- ==========================================
local function GetClosestPlayerInFOV()
    local closestPlayer = nil
    local closestPart = nil
    local shortestDist = Config.FOVRadius
    local centerScreen = Camera.ViewportSize / 2

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                -- Verificação de Time
                local skip = false
                if Config.TeamCheck and LocalPlayer.Team and player.Team and LocalPlayer.Team == player.Team then
                    skip = true
                end

                if not skip then
                    local part = GetTargetPart(char, Config.TargetPart)
                    if part then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local distFromCenter = (Vector2.new(screenPos.X, screenPos.Y) - centerScreen).Magnitude
                            if distFromCenter < shortestDist then
                                shortestDist = distFromCenter
                                closestPlayer = player
                                closestPart = part
                            end
                        end
                    end
                end
            end
        end
    end
    return closestPlayer, closestPart
end

RunService:BindToRenderStep("PasseioPanelUpdate", Enum.RenderPriority.Camera.Value + 1, function(deltaTime)
    local viewportSize = Camera.ViewportSize
    local centerScreen = viewportSize / 2

    -- Atualiza Círculo de FOV
    FOVCircle.Visible = Config.FOVCircle
    FOVCircle.Position = centerScreen
    FOVCircle.Radius = Config.FOVRadius

    -- Atualiza ESP
    for player, esp in pairs(ESPCache) do
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")

        if Config.ESP and hum and hum.Health > 0 and root then
            local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
            if onScreen then
                local distance = (Camera.CFrame.Position - root.Position).Magnitude
                local height = math.clamp(1500 / distance, 25, 300)
                local width = height * 0.55

                local boxPos = Vector2.new(pos.X - width / 2, pos.Y - height / 2)

                esp.Box.Size = Vector2.new(width, height)
                esp.Box.Position = boxPos
                esp.Box.Visible = true

                esp.Name.Text = player.Name
                esp.Name.Position = Vector2.new(pos.X, boxPos.Y - 16)
                esp.Name.Visible = true

                esp.Dist.Text = string.format("[%dm]", math.floor(distance))
                esp.Dist.Position = Vector2.new(pos.X, boxPos.Y + height + 2)
                esp.Dist.Visible = true
            else
                esp.Box.Visible = false
                esp.Name.Visible = false
                esp.Dist.Visible = false
            end
        else
            esp.Box.Visible = false
            esp.Name.Visible = false
            esp.Dist.Visible = false
        end
    end

    -- Lógica de Aimbot
    if Config.Aimbot and AimActive then
        local targetPlayer, targetPart = GetClosestPlayerInFOV()
        if targetPart then
            local camPos = Camera.CFrame.Position
            local targetCFrame = CFrame.lookAt(camPos, targetPart.Position)
            if Config.Smoothness >= 1 then
                Camera.CFrame = targetCFrame
            else
                Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, math.clamp(deltaTime * (1 / Config.Smoothness) * 10, 0, 1))
            end
        end
    end
end)

-- ==========================================
-- 6. INPUTS DE TECLADO / MOUSE
-- ==========================================
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Config.Keybind or input.UserInputType == Enum.UserInputType.MouseButton2 then
        AimActive = true
    end
end)

UserInputService.InputEnded:Connect(function(input, processed)
    if input.KeyCode == Config.Keybind or input.UserInputType == Enum.UserInputType.MouseButton2 then
        AimActive = false
    end
end)