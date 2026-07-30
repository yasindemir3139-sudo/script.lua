local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local targetPlayer = nil
local active = false

-- Key GUI
local KeyGui = Instance.new("ScreenGui")
KeyGui.Name = "KeySystem"
KeyGui.ResetOnSpawn = false
KeyGui.Parent = player:WaitForChild("PlayerGui")

local KeyFrame = Instance.new("Frame")
KeyFrame.Parent = KeyGui
KeyFrame.Size = UDim2.new(0, 250, 0, 120)
KeyFrame.Position = UDim2.new(0.5, -125, 0.5, -60)
KeyFrame.BackgroundColor3 = Color3.fromRGB(40,40,40)

local Title = Instance.new("TextLabel")
Title.Parent = KeyFrame
Title.Size = UDim2.new(1,0,0,30)
Title.Text = "Enter Key"
Title.TextColor3 = Color3.fromRGB(255,255,255)
Title.BackgroundColor3 = Color3.fromRGB(120,0,0)

local TextBox = Instance.new("TextBox")
TextBox.Parent = KeyFrame
TextBox.Size = UDim2.new(1,-20,0,30)
TextBox.Position = UDim2.new(0,10,0,40)
TextBox.PlaceholderText = "Type your key..."
TextBox.Text = ""
TextBox.BackgroundColor3 = Color3.fromRGB(60,60,60)
TextBox.TextColor3 = Color3.fromRGB(255,255,255)

local Submit = Instance.new("TextButton")
Submit.Parent = KeyFrame
Submit.Size = UDim2.new(1,-20,0,30)
Submit.Position = UDim2.new(0,10,0,80)
Submit.Text = "Submit"
Submit.BackgroundColor3 = Color3.fromRGB(0,120,200)
Submit.TextColor3 = Color3.fromRGB(255,255,255)

-- Main Panel (hidden until key is correct)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TeleportPlayerPanel"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")
ScreenGui.Enabled = false

local Frame = Instance.new("Frame")
Frame.Parent = ScreenGui
Frame.Size = UDim2.new(0, 200, 0, 160)
Frame.Position = UDim2.new(0.5, -100, 0.5, -80)
Frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
Frame.Active = true
Frame.Draggable = true

-- Title
local Title2 = Instance.new("TextLabel")
Title2.Parent = Frame
Title2.Size = UDim2.new(1, 0, 0, 30)
Title2.Text = "Teleport Player"
Title2.TextColor3 = Color3.fromRGB(255, 255, 255)
Title2.BackgroundColor3 = Color3.fromRGB(120, 0, 0)

-- Player List button
local MainButton = Instance.new("TextButton")
MainButton.Parent = Frame
MainButton.Size = UDim2.new(1, 0, 0, 40)
MainButton.Position = UDim2.new(0, 0, 0, 30)
MainButton.Text = "Player List"
MainButton.BackgroundColor3 = Color3.fromRGB(0, 120, 200)

-- Teleport toggle button
local TeleportButton = Instance.new("TextButton")
TeleportButton.Parent = Frame
TeleportButton.Size = UDim2.new(1, 0, 0, 40)
TeleportButton.Position = UDim2.new(0, 0, 0, 70)
TeleportButton.Text = "Teleport: Off"
TeleportButton.BackgroundColor3 = Color3.fromRGB(0, 150, 100)

TeleportButton.MouseButton1Click:Connect(function()
    active = not active
    if active then
        TeleportButton.Text = "Teleport: On"
    else
        TeleportButton.Text = "Teleport: Off"
        targetPlayer = nil
    end
end)

-- Kill counter button
local KillButton = Instance.new("TextButton")
KillButton.Parent = Frame
KillButton.Size = UDim2.new(1, 0, 0, 40)
KillButton.Position = UDim2.new(0, 0, 0, 110)
KillButton.Text = "Kills: 0"
KillButton.BackgroundColor3 = Color3.fromRGB(200, 100, 0)

-- Update kills
local function updateKills()
    local stats = player:FindFirstChild("leaderstats")
    if stats and stats:FindFirstChild("Kills") then
        KillButton.Text = "Kills: " .. stats.Kills.Value
    end
end

local stats = player:WaitForChild("leaderstats", 10)
if stats and stats:FindFirstChild("Kills") then
    stats.Kills:GetPropertyChangedSignal("Value"):Connect(updateKills)
    updateKills()
end

-- Player list frame
local ListFrame = Instance.new("ScrollingFrame")
ListFrame.Parent = Frame
ListFrame.Size = UDim2.new(1, 0, 0, 100)
ListFrame.Position = UDim2.new(0, 0, 0, 30)
ListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ListFrame.ScrollBarThickness = 6
ListFrame.Visible = false
ListFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60)

MainButton.MouseButton1Click:Connect(function()
    ListFrame.Visible = not ListFrame.Visible
    TeleportButton.Visible = not ListFrame.Visible
    KillButton.Visible = not ListFrame.Visible
end)

-- Select player
local function selectPlayer(p)
    ListFrame.Visible = false
    TeleportButton.Visible = true
    KillButton.Visible = true
    MainButton.Text = p.Name
    if active then
        targetPlayer = p
    end
end

-- Add player buttons
local function addPlayerButton(targetPlayerObj)
    local Button = Instance.new("TextButton")
    Button.Parent = ListFrame
    Button.Size = UDim2.new(1, -10, 0, 25)
    Button.Position = UDim2.new(0, 5, 0, (#ListFrame:GetChildren()-1) * 28)
    Button.Text = targetPlayerObj.Name
    Button.BackgroundColor3 = Color3.fromRGB(0, 100, 200)

    Button.MouseButton1Click:Connect(function()
        selectPlayer(targetPlayerObj)
    end)

    ListFrame.CanvasSize = UDim2.new(0, 0, 0, (#ListFrame:GetChildren()-1) * 28)
end

for _, p in pairs(Players:GetPlayers()) do
    if p ~= player then
        addPlayerButton(p)
    end
end

Players.PlayerAdded:Connect(function(p)
    if p ~= player then
        addPlayerButton(p)
    end
end)

Players.PlayerRemoving:Connect(function(p)
    for _, child in pairs(ListFrame:GetChildren()) do
        if child:IsA("TextButton") and child.Text == p.Name then
            child:Destroy()
        end
    end
    ListFrame.CanvasSize = UDim2.new(0, 0, 0, (#ListFrame:GetChildren()-1) * 28)
end)

-- Follow system (teleport)
RunService.RenderStepped:Connect(function()
    if active and targetPlayer and targetPlayer.Character then
        local targetRoot = targetPlayer.Character:FindFirstChild("HumanoidRootPart") or targetPlayer.Character.PrimaryPart
        local myChar = player.Character
        local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar.PrimaryPart)

        if targetRoot and myRoot then
            myRoot.CFrame = targetRoot.CFrame * CFrame.new(2,0,2)
        end
    end
end)

-- Key check
Submit.MouseButton1Click:Connect(function()
    if TextBox.Text == "Yasin" then
        KeyGui.Enabled = false
        ScreenGui.Enabled = true
    else
        Submit.Text = "Wrong Key!"
        Submit.BackgroundColor3 = Color3.fromRGB(200,0,0)
    end
end)
