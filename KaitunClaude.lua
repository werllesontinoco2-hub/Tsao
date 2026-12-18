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
    SkeletonESP = true,
    Highlight3D = true,
    Aimbot = true,
    FireOnly = true,          -- Só reage ao atirar
    SnapOnShot = true,        -- true: 1 puxada no tiro e solta | false: puxa enquanto segura
    SnapStrength = 0.55,      -- Força do puxão no tiro (0.1 a 1.0)
    SnapCooldown = 0.12,      -- Tempo mínimo entre puxadas (segundos)
    AutoPull = false,
    FOVCircle = true,
    TeamCheck = false,
    PrioritizeDistance = true,
    FOVRadius = 160,
    Aggressive = false,       -- Usado apenas se SnapOnShot = false
    AimLerp = 0.35,
    TargetPart = "Head",      -- Head, Torso, LeftArm, RightArm, LeftLeg, RightLeg, Nearest
    Keybind = Enum.KeyCode.LeftAlt
}

local AimHolding = false
local MobileHolding = false
local FiringHolding = false
local LastSnapTime = 0

-- ==========================================
-- 1. SCREEN GUI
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
-- 2. FOV CIRCLE CENTRALIZADO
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
MainFrame.Size = UDim2.new(0, 260, 0, 496)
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
Title.Text = "[FPS] PASSEIO - V2.3"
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
    Btn.Size = UDim2.new(0, 230, 0, 25)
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
CreateToggle("ESP Skeleton", 67, Config.SkeletonESP, function(v) Config.SkeletonESP = v end)
CreateToggle("Highlight 3D", 96, Config.Highlight3D, function(v) Config.Highlight3D = v end)
CreateToggle("Aimbot", 125, Config.Aimbot, function(v) Config.Aimbot = v end)
CreateToggle("Só ao Atirar", 154, Config.FireOnly, function(v) Config.FireOnly = v end)
CreateToggle("Snap no Tiro (Solta)", 183, Config.SnapOnShot, function(v) Config.SnapOnShot = v end)
CreateToggle("Auto Pull (FOV)", 212, Config.AutoPull, function(v) Config.AutoPull = v end)
CreateToggle("FOV Circle", 241, Config.FOVCircle, function(v)
    Config.FOVCircle = v
    UpdateFOVVisual()
end)
CreateToggle("Team Check", 270, Config.TeamCheck, function(v) Config.TeamCheck = v end)
CreateToggle("Puxada Agressiva", 299, Config.Aggressive, function(v) Config.Aggressive = v end)

-- Seletor de parte do corpo
local PartLabel = Instance.new("TextLabel")
PartLabel.Size = UDim2.new(1, -30, 0, 18)
PartLabel.Position = UDim2.new(0, 15, 0, 331)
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

CreatePartBtn("Head", 15, 353, 70)
CreatePartBtn("Torso", 90, 353, 70)
CreatePartBtn("Nearest", 165, 353, 80)
CreatePartBtn("LeftArm", 15, 381, 70)
CreatePartBtn("RightArm", 90, 381, 70)
CreatePartBtn("LeftLeg", 15, 409, 70)
CreatePartBtn("RightLeg", 90, 409, 70)

-- FOV + / -
local FovLabel = Instance.new("TextLabel")
FovLabel.Size = UDim2.new(1, -30, 0, 18)
FovLabel.Position = UDim2.new(0, 15, 0, 441)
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
FovMinus.Position = UDim2.new(0, 15, 0, 462)
FovMinus.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
FovMinus.Text = "- 10"
FovMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
FovMinus.ZIndex = 21
FovMinus.Parent = MainFrame

local FovPlus = Instance.new("TextButton")
FovPlus.Size = UDim2.new(0, 110, 0, 24)
FovPlus.Position = UDim2.new(0, 135, 0, 462)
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

-- Botão Mobile AIM (segurar para puxar)
local MobileAimBtn = Instance.new("TextButton")
MobileAimBtn.Size = UDim2.new(0, 64, 0, 64)
MobileAimBtn.Position = UDim2.new(1, -84, 0.5, -32)
MobileAimBtn.BackgroundColor3 = Color3.fromRGB(55, 130, 230)
MobileAimBtn.Text = "HOLD"
MobileAimBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MobileAimBtn.Font = Enum.Font.GothamBold
MobileAimBtn.TextSize = 13
MobileAimBtn.ZIndex = 30
MobileAimBtn.Parent = ScreenGui

local MobileCorner = Instance.new("UICorner")
MobileCorner.CornerRadius = UDim.new(1, 0)
MobileCorner.Parent = MobileAimBtn

MobileAimBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        MobileHolding = true
        MobileAimBtn.BackgroundColor3 = Color3.fromRGB(60, 200, 110)
    end
end)
MobileAimBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        MobileHolding = false
        MobileAimBtn.BackgroundColor3 = Color3.fromRGB(55, 130, 230)
    end
end)

-- ==========================================
-- 4. ESP (BOX + SKELETON + HIGHLIGHT 3D)
-- ==========================================
local ESPCache = {}

local SKELETON_SEGMENTS = 12

local function CreateLineFrame()
    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.BackgroundColor3 = Color3.fromRGB(80, 240, 255)
    line.BorderSizePixel = 0
    line.Visible = false
    line.ZIndex = 9
    line.Parent = ScreenGui
    return line
end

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

    local lines = {}
    for i = 1, SKELETON_SEGMENTS do
        lines[i] = CreateLineFrame()
    end

    ESPCache[player] = {
        Box = Box,
        Stroke = BoxStroke,
        Name = NameTag,
        Dist = DistTag,
        Lines = lines,
        Highlight = nil
    }
end

local function HideSkeleton(esp)
    for _, line in ipairs(esp.Lines) do
        line.Visible = false
    end
end

local function DrawLine(line, p1, p2, color)
    local delta = p2 - p1
    local dist = delta.Magnitude
    if dist < 1 then
        line.Visible = false
        return
    end
    line.Size = UDim2.fromOffset(dist, 1.8)
    line.Position = UDim2.fromOffset((p1.X + p2.X) * 0.5, (p1.Y + p2.Y) * 0.5)
    line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
    line.BackgroundColor3 = color
    line.Visible = true
end

local function UpdateSkeleton(char, esp, color)
    local head = char:FindFirstChild("Head")
    local upperTorso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    local lowerTorso = char:FindFirstChild("LowerTorso") or upperTorso

    local lShoulder = char:FindFirstChild("LeftUpperArm") or char:FindFirstChild("Left Arm")
    local lHand = char:FindFirstChild("LeftLowerArm") or lShoulder
    local rShoulder = char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Right Arm")
    local rHand = char:FindFirstChild("RightLowerArm") or rShoulder

    local lHip = char:FindFirstChild("LeftUpperLeg") or char:FindFirstChild("Left Leg")
    local lFoot = char:FindFirstChild("LeftLowerLeg") or lHip
    local rHip = char:FindFirstChild("RightUpperLeg") or char:FindFirstChild("Right Leg")
    local rFoot = char:FindFirstChild("RightLowerLeg") or rHip

    local bones = {
        {head, upperTorso},
        {upperTorso, lowerTorso},
        {upperTorso, lShoulder},
        {lShoulder, lHand},
        {upperTorso, rShoulder},
        {rShoulder, rHand},
        {lowerTorso, lHip},
        {lHip, lFoot},
        {lowerTorso, rHip},
        {rHip, rFoot},
        {lHip, rHip},
        {lShoulder, rShoulder}
    }

    for i, pair in ipairs(bones) do
        local line = esp.Lines[i]
        local pA, pB = pair[1], pair[2]
        if pA and pB and pA:IsA("BasePart") and pB:IsA("BasePart") then
            local sA, onA = Camera:WorldToViewportPoint(pA.Position)
            local sB, onB = Camera:WorldToViewportPoint(pB.Position)
            if (onA or onB) and sA.Z > 0 and sB.Z > 0 then
                DrawLine(line, Vector2.new(sA.X, sA.Y), Vector2.new(sB.X, sB.Y), color)
            else
                line.Visible = false
            end
        else
            line.Visible = false
        end
    end
end

local function RemoveESP(player)
    if ESPCache[player] then
        ESPCache[player].Box:Destroy()
        ESPCache[player].Name:Destroy()
        ESPCache[player].Dist:Destroy()
        for _, line in ipairs(ESPCache[player].Lines) do
            line:Destroy()
        end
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
    elseif partName == "LeftArm
then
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
        local color = Color3.fromRGB(255, 70, 70)

        if char and hum and hum.Health > 0 and not IsSameTeam(player) then
            local ok, cf, size = pcall(function()
                return char:GetBoundingBox()
            end)

            if ok and cf and size then
                local dist = (Camera.CFrame.Position - cf.Position).Magnitude
                if dist < 40 then
                    color = Color3.fromRGB(255, 180, 50)
                end

                if Config.ESP then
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

                        esp.Box.Position = UDim2.fromOffset(x, y)
                        esp.Box.Size = UDim2.fromOffset(width, height)
                        esp.Box.Visible = true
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

                if Config.SkeletonESP then
                    UpdateSkeleton(char, esp, color)
                else
                    HideSkeleton(esp)
                end
            end
        else
            HideSkeleton(esp)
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

local function ApplySnapToTarget(strength)
    local _, targetPart = GetClosestPlayerInFOV()
    if not targetPart then return end

    local camPos = Camera.CFrame.Position
    local targetCFrame = CFrame.lookAt(camPos, targetPart.Position)
    Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, math.clamp(strength, 0, 1))
end

-- ==========================================
-- 8. LOOP PRINCIPAL
-- ==========================================
RunService:BindToRenderStep("PasseioPanelESP", Enum.RenderPriority.Camera.Value + 1, function()
    UpdateESP()
end)

RunService:BindToRenderStep("PasseioAimbot", Enum.RenderPriority.Camera.Value + 2, function()
    if not Config.Aimbot or Config.SnapOnShot then return end

    local shouldAim
    if Config.FireOnly then
        shouldAim = FiringHolding or MobileHolding
    else
        shouldAim = Config.AutoPull or AimHolding or FiringHolding or MobileHolding
    end
    if not shouldAim then return end

    local _, targetPart = GetClosestPlayerInFOV()
    if targetPart then
        local camPos = Camera.CFrame.Position
        local targetCFrame = CFrame.lookAt(camPos, targetPart.Position)

        if Config.Aggressive then
            Camera.CFrame = targetCFrame
        else
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Config.AimLerp)
        end
    end
end)

-- ==========================================
-- 9. INPUT TECLADO / MOUSE / TOUCH
-- ==========================================
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        FiringHolding = true
        if Config.Aimbot and Config.SnapOnShot then
            local now = os.clock()
            if now - LastSnapTime >= Config.SnapCooldown then
                LastSnapTime = now
                ApplySnapToTarget(Config.SnapStrength)
            end
        end
    elseif input.KeyCode == Config.Keybind or input.UserInputType == Enum.UserInputType.MouseButton2 then
        AimHolding = true
    end
end)

UserInputService.InputEnded:Connect(function(input, processed)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        FiringHolding = false
    elseif input.KeyCode == Config.Keybind or input.UserInputType == Enum.UserInputType.MouseButton2 then
        AimHolding = false
    end
end)
