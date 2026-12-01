
--[[
    SCRIPT OP V1
    Universal Roblox Local Utility
    GUI: Black & Purple Neon
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local Player = Players.LocalPlayer

local Fly, ESP, InfJump = false, false, false
local AntiLag, Locked = false, false
local Speed, Jump = false, false
local FlySpeed = 50

local Character, Humanoid, Root

local function setupCharacter(char)
    Character = char
    Humanoid = char:WaitForChild("Humanoid")
    Root = char:WaitForChild("HumanoidRootPart")
end

if Player.Character then
    setupCharacter(Player.Character)
end

Player.CharacterAdded:Connect(setupCharacter)

-- GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = "ScriptOPV1"
Gui.ResetOnSpawn = false
Gui.Parent = Player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 260, 0, 390)
Main.Position = UDim2.new(0.5, -130, 0.5, -195)
Main.BackgroundColor3 = Color3.fromRGB(17, 12, 27)
Main.BorderSizePixel = 0
Main.Parent = Gui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", Main)
Stroke.Color = Color3.fromRGB(155, 60, 255)
Stroke.Thickness = 2

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 45)
Title.BackgroundColor3 = Color3.fromRGB(75, 25, 125)
Title.Text = "SCRIPT OP V1"
Title.TextColor3 = Color3.new(1,1,1)
Title.TextSize = 20
Title.Font = Enum.Font.GothamBold
Title.Parent = Main

-- Drag GUI
local dragging, dragStart, startPos

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Position = UDim2.new(0, 10, 0, 55)
Scroll.Size = UDim2.new(1, -20, 1, -65)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 3
Scroll.CanvasSize = UDim2.new(0,0,0,480)
Scroll.Parent = Main

local Layout = Instance.new("UIListLayout", Scroll)
Layout.Padding = UDim.new(0, 7)

local function Button(name, callback)
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(1, -5, 0, 40)
    B.BackgroundColor3 = Color3.fromRGB(48, 30, 68)
    B.Text = name .. " : OFF"
    B.TextColor3 = Color3.new(1,1,1)
    B.Font = Enum.Font.GothamBold
    B.TextSize = 14
    B.Parent = Scroll

    Instance.new("UICorner", B).CornerRadius = UDim.new(0,8)

    local state = false

    B.MouseButton1Click:Connect(function()
        state = not state
        B.Text = name .. (state and " : ON" or " : OFF")
        B.BackgroundColor3 = state
            and Color3.fromRGB(120,40,200)
            or Color3.fromRGB(48,30,68)
        callback(state)
    end)
end

-- FLY
local BV, BG

Button("Fly", function(v)
    Fly = v
    if not Root then return end

    if v then
        BV = Instance.new("BodyVelocity")
        BV.MaxForce = Vector3.new(1e6,1e6,1e6)
        BV.Velocity = Vector3.zero
        BV.Parent = Root

        BG = Instance.new("BodyGyro")
        BG.MaxTorque = Vector3.new(1e6,1e6,1e6)
        BG.Parent = Root
    else
        if BV then BV:Destroy() BV = nil end
        if BG then BG:Destroy() BG = nil end
    end
end)

RunService.RenderStepped:Connect(function()
    if Fly and BV and Root then
        local cam = workspace.CurrentCamera
        local dir = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end

        BV.Velocity = dir.Magnitude > 0 and dir.Unit * FlySpeed or Vector3.zero
        BG.CFrame = cam.CFrame
    end
end)

-- SPEED
Button("Speed Boost", function(v)
    Speed = v
    if Humanoid then
        Humanoid.WalkSpeed = v and 50 or 16
    end
end)

-- JUMP
Button("Jump Boost", function(v)
    Jump = v
    if Humanoid then
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = v and 100 or 50
    end
end)

-- INFINITE JUMP
Button("Infinity Jump", function(v)
    InfJump = v
end)

UIS.JumpRequest:Connect(function()
    if InfJump and Humanoid then
        Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- ESP
local Highlights = {}

local function clearESP()
    for _, h in pairs(Highlights) do
        h:Destroy()
    end
    table.clear(Highlights)
end

local function updateESP()
    clearESP()
    if not ESP then return end

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= Player and p.Character then
            local h = Instance.new("Highlight")
            h.FillColor = Color3.fromRGB(180,60,255)
            h.OutlineColor = Color3.new(1,1,1)
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Adornee = p.Character
            h.Parent = Gui
            table.insert(Highlights,h)
        end
    end
end

Button("ESP Players", function(v)
    ESP = v
    updateESP()
end)

Players.PlayerAdded:Connect(function()
    task.wait(1)
    updateESP()
end)

Players.PlayerRemoving:Connect(updateESP)

-- ANTI LAG
Button("Anti Lag", function(v)
    AntiLag = v

    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Material = v and Enum.Material.SmoothPlastic
                or obj.Material
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
            obj.Enabled = not v
        end
    end

    Lighting.GlobalShadows = not v
end)

-- LOCK POSITION
local savedPosition

Button("Lock Position", function(v)
    Locked = v
    if v and Root then
        savedPosition = Root.CFrame
    end
end)

RunService.Heartbeat:Connect(function()
    if Locked and Root and savedPosition then
        Root.CFrame = savedPosition
        Root.AssemblyLinearVelocity = Vector3.zero
    end
end)

-- MINIMIZE
local Min = Instance.new("TextButton")
Min.Size = UDim2.new(0,35,0,35)
Min.Position = UDim2.new(1,-40,0,5)
Min.Text = "-"
Min.TextSize = 22
Min.BackgroundColor3 = Color3.fromRGB(35,15,55)
Min.TextColor3 = Color3.new(1,1,1)
Min.Parent = Title

Min.MouseButton1Click:Connect(function()
    Scroll.Visible = not Scroll.Visible
    Main.Size = Scroll.Visible
        and UDim2.new(0,260,0,390)
        or UDim2.new(0,260,0,50)
end)

print("SCRIPT OP V1 Loaded!")
