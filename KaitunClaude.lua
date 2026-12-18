-- Serviços
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Configurações
local Config = {
    ESP = true,
    Highlight3D = true,
    Aimbot = true,
    AutoPull = true,          -- Puxa automaticamente quem entrar no FOV
    FOVCircle = true,
    TeamCheck = false,        -- Desligado por padrão (FPS costuma ter time neutro/todos iguais)
    PrioritizeDistance = true,-- true: mais perto em 3D dentro do FOV | false: mais perto do centro
    FOVRadius = 160,
    Aggressive = true,        -- Puxada agressiva (trava direto)
    TargetPart = "Head",      -- Head, Torso, LeftArm, RightArm, LeftLeg, RightLeg, Nearest
    Keybind = Enum.KeyCode.LeftAlt
}

local AimHolding = false

-- ==========================================
-- 1. SCREEN GUI (IgnoreGuiInset para alinhar com Viewport)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PasseioPanelV2"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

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

-- ==========================================
-- 2. FOV CIRCLE CENTRALIZADO (ScreenGui Frame)
-- ==========================================
local FOVFrame = Instance.new("Frame")
FOVFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FOVFrame.Position = UDim2.fromScale(0.5, 0.5)
FOVFrame.Size = UDim2.fromOffset(Config.FOVRadius * 2, Config.FOVRadius * 2)
FOVFrame.BackgroundTransparency = 1
FOVFrame.Visible = Config.FOVCircle
FOVFrame.ZIndex = 5
FOVFrame.Parent = ScreenGui

local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOVFrame

local FOVStroke = Instance.new("UIStroke")
FOVStroke.Color = Color3.fromRGB(255, 255, 255)
FOVStroke.Thickness = 2
FOVStroke.Transparency = 0.25
FOVStroke.Parent = FOVFrame

local function UpdateFOVVisual()
    FOVFrame.Visible = Config.FOVCircle
    FOVFrame.Size = UDim2.fromOffset(Config.FOVRadius * 2, Config.FOVRadius * 2)
end

-- ==========================================
-- 3. PAINEL UI
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 410)
MainFrame.Position = UDim2.new(0, 15, 0, 70)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ZIndex = 20
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 32)
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
Title.Text = "[FPS] PASSEIO - V2"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.ZIndex = 21
Title.Parent = MainFrame
local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = Title

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 30, 0, 30)
MinimizeBtn.Position = UDim2.new(1, -32, 0, 1)
MinimizeBtn.BackgroundTransparency = 1
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
MinimizeBtn.TextSize = 20
MinimizeBtn.ZIndex = 22
MinimizeBtn.Parent = Title
MinimizeBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

local function CreateToggle(text, yPos, default, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 230, 0, 26)
    Btn.Position = UDim2.new(0, 15, 0, yPos)
    Btn.BackgroundColor3 = default and Color3.fromRGB(55, 130, 230) or Color3.fromRGB(42, 42, 54)
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 12
    Btn.Text = text .. ": " .. (default and "ON" or "OFF")
    Btn.ZIndex = 21
    Btn.Parent = MainFrame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = Btn

    local state = default
    Btn.MouseButton1Click:Connect(function()
        state = not state
        Btn.BackgroundColor3 = state and Color3.fromRGB(55, 130, 230) or Color3.fromRGB(42, 42, 54)
        Btn.Text = text .. ": " .. (state and "ON" or "OFF")
        callback(state)
    end)
end

CreateToggle("ESP 2D + Nome/Dist", 38, Config.ESP, function(v) Config.ESP = v end)
CreateToggle("Highlight 3D", 68, Config.Highlight3D, function(v) Config.Highlight3D = v end)
CreateToggle("Aimbot", 98, Config.Aimbot, function(v) Config.Aimbot = v end)
CreateToggle("Auto Pull (FOV)", 128, Config.AutoPull, function(v) Config.AutoPull = v end)
CreateToggle("FOV Circle", 158, Config.FOVCircle, function(v)
    Config.FOVCircle = v
    UpdateFOVVisual()
end)
CreateToggle("Team Check", 188, Config.TeamCheck, function(v) Config.TeamCheck = v end)
CreateToggle("Puxada Agressiva", 218, Config.Aggressive, function(v) Config.Aggressive = v end)

-- Seletor de parte do corpo
local PartLabel = Instance.new("TextLabel")
PartLabel.Size = UDim2.new(1, -30, 0, 18)
PartLabel.Position = UDim2.new(0, 15, 0, 250)
PartLabel.BackgroundTransparency = 1
PartLabel.Text = "Parte do Aimbot: " .. Config.TargetPart
PartLabel.TextColor3 = Color3.fromRGB(210, 210, 210)
PartLabel.Font = Enum.Font.Gotham
PartLabel.TextSize = 12
PartLabel.TextXAlignment = Enum.TextXAlignment.Left
PartLabel.ZIndex = 21
PartLabel.Parent = MainFrame

local PartsList = {"Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "Nearest"}

local function CreatePartBtn(partName, x, y, w)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, w, 0, 24)
    b.Position = UDim2.new(0, x, 0, y)
    b.BackgroundColor3 = (Config.TargetPart == partName) and Color3.fromRGB(55, 130, 230) or Color3.fromRGB(45, 45, 58)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.Gotham
    b.TextSize = 11
    b.Text = partName
    b.ZIndex = 21
    b.Parent = MainFrame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 5)
    c.Parent = b

    b.MouseButton1Click:Connect(function()
        Config.TargetPart = partName
        PartLabel.Text = "Parte do Aimbot: " .. partName
        for _, child in ipairs(MainFrame:GetChildren()) do
            if child:IsA("TextButton") and child:FindFirstChildOfClass("UICorner") and child.Text ~= nil then
                if table.find(PartsList, child.Text) then
                    child.BackgroundColor3 = (child.Text == partName) and Color3.fromRGB(55, 130, 230) or Color3.fromRGB(45, 45, 58)
                end
            end
        end
    end)
end

-- Linha 1 de partes
CreatePartBtn("Head", 15, 272, 70)
CreatePartBtn("Torso", 90, 272, 70)
CreatePartBtn("Nearest", 165, 272, 80)
-- Linha 2 de partes
CreatePartBtn("LeftArm", 15, 300, 70)
CreatePartBtn("RightArm", 90, 300, 70)
CreatePartBtn("LeftLeg", 15, 328, 70)
CreatePartBtn("RightLeg", 90, 328, 70)

-- FOV + / -
local FovLabel = Instance.new("TextLabel")
FovLabel.Size = UDim2.new(1, -30, 0, 18)
FovLabel.Position = UDim2.new(0, 15, 0, 358)
FovLabel.BackgroundTransparency = 1
FovLabel.Text = "FOV: " .. Config.FOVRadius
FovLabel.TextColor3 = Color3.fromRGB(210, 210, 210)
FovLabel.Font = Enum.Font.Gotham
FovLabel.TextSize = 12
FovLabel.TextXAlignment = Enum.TextXAlignment.Left
FovLabel.ZIndex = 21
FovLabel.Parent = MainFrame

local FovMinus = Instance.new("TextButton")
FovMinus.Size = UDim2.new(0, 110, 0, 24)
FovMinus.Position = UDim2.new(0, 15, 0, 378)
FovMinus.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
FovMinus.Text = "- 10"
FovMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
FovMinus.ZIndex = 21
FovMinus.Parent = MainFrame

local FovPlus = Instance.new("TextButton")
FovPlus.Size = UDim2.new(0, 110, 0, 24)
FovPlus.Position = UDim2.new(0, 135, 0, 378)
FovPlus.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
FovPlus.Text = "+ 10"
FovPlus.TextColor3 = Color3.fromRGB(255, 255, 255)
FovPlus.ZIndex = 21
FovPlus.Parent = MainFrame

FovMinus.MouseButton1Click:Connect(function()
    Config.FOVRadius = math.max(40, Config.FOVRadius - 10)
    FovLabel.Text = "FOV: " .. Config.FOVRadius
    UpdateFOVVisual()
end)
FovPlus.MouseButton1Click:Connect(function()
    Config.FOVRadius = math.min(600, Config.FOVRadius + 10)
    FovLabel.Text = "FOV: " .. Config.FOVRadius
    UpdateFOVVisual()
end)

-- Botão Mobile AIM (liga/desliga ou segura)
local MobileAimBtn = Instance.new("TextButton")
MobileAimBtn.Size = UDim2.new(0, 64, 0, 64)
MobileAimBtn.Position = UDim2.new(1, -84, 0.5, -32)
MobileAimBtn.BackgroundColor3 = Color3.fromRGB(55, 130, 230)
MobileAimBtn.Text = "AIM"
MobileAimBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MobileAimBtn.Font = Enum.Font.GothamBold
MobileAimBtn.TextSize = 14
MobileAimBtn.ZIndex = 30
MobileAimBtn.Parent = ScreenGui

local MobileCorner = Instance.new("UICorner")
MobileCorner.CornerRadius = UDim.new(1, 0)
MobileCorner.Parent = MobileAimBtn

MobileAimBtn.MouseButton1Click:Connect(function()
    Config.AutoPull = not Config.AutoPull
    MobileAimBtn.BackgroundColor3 = Config.AutoPull and Color3.fromRGB(55, 130, 230) or Color3.fromRGB(220, 60, 60)
end)

-- ==========================================
-- 4. ESP (SCREEN GUI + HIGHLIGHT 3D)
-- ==========================================
local ESPCache = {}

local function CreateESP(player)
    local Box = Instance.new("Frame")
    Box.BackgroundTransparency = 1
    Box.Visible = false
    Box.ZIndex = 10
    Box.Parent = ScreenGui

    local BoxStroke = Instance.new("UIStroke")
    BoxStroke.Color = Color3.fromRGB(255, 60, 60)
    BoxStroke.Thickness = 1.5
    BoxStroke.Parent = Box

    local NameTag = Instance.new("TextLabel")
    NameTag.BackgroundTransparency = 1
    NameTag.TextColor3 = Color3.fromRGB(255, 255, 255)
    NameTag.TextStrokeTransparency = 0
    NameTag.Font = Enum.Font.GothamBold
    NameTag.TextSize = 12
    NameTag.Visible = false
    NameTag.ZIndex = 11
    NameTag.Parent = ScreenGui

    local DistTag = Instance.new("TextLabel")
    DistTag.BackgroundTransparency = 1
    DistTag.TextColor3 = Color3.fromRGB(210, 210, 210)
    DistTag.TextStrokeTransparency = 0
    DistTag.Font = Enum.Font.Gotham
    DistTag.TextSize = 11
    DistTag.Visible = false
    DistTag.ZIndex = 11
    DistTag.Parent = ScreenGui

    ESPCache[player] = {
        Box = Box,
        Stroke = BoxStroke,
        Name = NameTag,
        Dist = DistTag,
        Highlight = nil
    }
end

local function RemoveESP(player)
    if ESPCache[player] then
        ESPCache[player].Box:Destroy()
        ESPCache[player].Name:Destroy()
        ESPCache[player].Dist:Destroy()
        if ESPCache[player].Highlight then
            ESPCache[player].Highlight:Destroy()
        end
        ESPCache[player] = nil
    end
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then CreateESP(p) end
end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(RemoveESP)

-- ==========================================
-- 5. FUNÇÕES DE PARTE DO CORPO / TIME
-- ==========================================
local function IsSameTeam(player)
    if not Config.TeamCheck then return false end
    if LocalPlayer.Team and player.Team and LocalPlayer.Team == player.Team then
        return true
    end
    return false
end

local function GetAllBodyParts(char)
    local parts = {}
    local names = {
        "Head",
        "Torso", "UpperTorso", "LowerTorso",
        "Left Arm", "Right Arm", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
        "Left Leg", "Right Leg", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg"
    }
    for _, n in ipairs(names) do
        local p = char:FindFirstChild(n)
        if p and p:IsA("BasePart") then
            table.insert(parts, p)
        end
    end
    return parts
end

local function GetTargetPart(char, partName)
    if partName == "Nearest" then
        local parts = GetAllBodyParts(char)
        local bestPart, bestDist = nil, math.huge
        local center = Camera.ViewportSize / 2

        for _, p in ipairs(parts) do
            local sp, on = Camera:WorldToViewportPoint(p.Position)
            if on and sp.Z > 0 then
                local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestPart = p
                end
            end
        end
        return bestPart
    elseif partName == "Head" then
        return char:FindFirstChild("Head")
    elseif partName == "Torso" then
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    elseif partName == "LeftArm" then
        return char:FindFirstChild("LeftUpperArm") or char:FindFirstChild("Left Arm") or char:FindFirstChild("LeftLowerArm")
    elseif partName == "RightArm" then
        return char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Right Arm") or char:FindFirstChild("RightLowerArm")
    elseif partName == "LeftLeg" then
        return char:FindFirstChild("LeftUpperLeg") or char:FindFirstChild("Left Leg") or char:FindFirstChild("LeftLowerLeg")
    elseif partName == "RightLeg" then
        return char:FindFirstChild("RightUpperLeg") or char:FindFirstChild("Right Leg") or char:FindFirstChild("RightLowerLeg")
    end
    return char:FindFirstChild("Head")
end

-- ==========================================
-- 6. LOOP DE ESP
-- ==========================================
local function UpdateESP()
    for player, esp in pairs(ESPCache) do
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local visible = false

        if Config.ESP and char and hum and hum.Health > 0 and not IsSameTeam(player) then
            local ok, cf, size = pcall(function()
                return char:GetBoundingBox()
            end)

            if ok and cf and size then
                local topPos = cf.Position + Vector3.new(0, size.Y / 2, 0)
                local bottomPos = cf.Position - Vector3.new(0, size.Y / 2, 0)

                local topScreen, topOn = Camera:WorldToViewportPoint(topPos)
                local bottomScreen, bottomOn = Camera:WorldToViewportPoint(bottomPos)

                if (topOn or bottomOn) and topScreen.Z > 0 and bottomScreen.Z > 0 then
                    local height = math.abs(bottomScreen.Y - topScreen.Y)
                    local width = math.max(10, height * 0.55)

                    local centerX = (topScreen.X + bottomScreen.X) / 2
                    local x = centerX - width / 2
                    local y = math.min(topScreen.Y, bottomScreen.Y)

                    local dist = (Camera.CFrame.Position - cf.Position).Magnitude

                    esp.Box.Position = UDim2.fromOffset(x, y)
                    esp.Box.Size = UDim2.fromOffset(width, height)
                    esp.Box.Visible = true

                    local color = Color3.fromRGB(255, 70, 70)
                    if dist < 40 then
                        color = Color3.fromRGB(255, 180, 50)
                    end
                    esp.Stroke.Color = color

                    esp.Name.Text = player.Name
                    esp.Name.Position = UDim2.fromOffset(centerX - 100, y - 16)
                    esp.Name.Size = UDim2.fromOffset(200, 14)
                    esp.Name.Visible = true

                    esp.Dist.Text = string.format("[%dm]", math.floor(dist))
                    esp.Dist.Position = UDim2.fromOffset(centerX - 100, y + height + 1)
                    esp.Dist.Size = UDim2.fromOffset(200, 14)
                    esp.Dist.Visible = true

                    visible = true
                end
            end
        end

        if not visible then
            esp.Box.Visible = false
            esp.Name.Visible = false
            esp.Dist.Visible = false
        end

        -- Highlight 3D
        if Config.Highlight3D and char and hum and hum.Health > 0 and not IsSameTeam(player) then
            if not esp.Highlight or esp.Highlight.Parent ~= char then
                if esp.Highlight then esp.Highlight:Destroy() end
                local h = Instance.new("Highlight")
                h.Name = "PasseioESP"
                h.FillTransparency = 1
                h.OutlineColor = Color3.fromRGB(255, 60, 60)
                h.OutlineTransparency = 0
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.Parent = char
                esp.Highlight = h
            end
        else
            if esp.Highlight then
                esp.Highlight:Destroy()
                esp.Highlight = nil
            end
        end
    end
end

-- ==========================================
-- 7. FUNÇÃO DE ALVO NO FOV (PRIORIZA MAIS PERTO EM 3D)
-- ==========================================
local function GetClosestPlayerInFOV()
    local closestPlayer = nil
    local closestPart = nil
    local bestScore = math.huge
    local centerScreen = Camera.ViewportSize / 2
    local camPos = Camera.CFrame.Position

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and not IsSameTeam(player) then
            local char = player.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")

            if hum and hum.Health > 0 and root then
                local part = GetTargetPart(char, Config.TargetPart)
                if part then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen and screenPos.Z > 0 then
                        local distFromCenter = (Vector2.new(screenPos.X, screenPos.Y) - centerScreen).Magnitude
                        if distFromCenter <= Config.FOVRadius then
                            local score
                            if Config.PrioritizeDistance then
                                local dist3D = (root.Position - camPos).Magnitude
                                score = dist3D + (distFromCenter * 0.05)
                            else
                                score = distFromCenter
                            end

                            if score < bestScore then
                                bestScore = score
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

-- ==========================================
-- 8. LOOP PRINCIPAL (PRIORIDADE MÁXIMA NA CÂMERA)
-- ==========================================
RunService:BindToRenderStep("PasseioPanelESP", Enum.RenderPriority.Camera.Value + 1, function()
    UpdateESP()
end)

RunService:BindToRenderStep("PasseioAimbotAggressive", Enum.RenderPriority.Last.Value, function()
    if not Config.Aimbot then return end

    local shouldAim = Config.AutoPull or AimHolding
    if not shouldAim then return end

    local targetPlayer, targetPart = GetClosestPlayerInFOV()
    if targetPart then
        local camPos = Camera.CFrame.Position
        local targetCFrame = CFrame.lookAt(camPos, targetPart.Position)

        if Config.Aggressive then
            Camera.CFrame = targetCFrame
        else
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, 0.85)
        end
    end
end)

-- ==========================================
-- 9. INPUT TECLADO / MOUSE
-- ==========================================
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Config.Keybind or input.UserInputType == Enum.UserInputType.MouseButton2 then
        AimHolding = true
    end
end)

UserInputService.InputEnded:Connect(function(input, processed)
    if input.KeyCode == Config.Keybind or input.UserInputType == Enum.UserInputType.MouseButton2 then
        AimHolding = false
    end
end)