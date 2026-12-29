-- BARO KING | GUI + Fruit ESP
-- Client-side Roblox Lua script. Fruit detection is generic; adjust isFruit()
-- if the target game uses different object names or containers.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local GUI_NAME = "BARO_KING_GUI"

-- Remove an older copy so re-executing the script won't stack interfaces.
pcall(function()
    local old = CoreGui:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end)
pcall(function()
    local old = LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parentOk = pcall(function()
    gui.Parent = CoreGui
end)
if not parentOk then
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 12)
    c.Parent = object
end

local function stroke(object, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(235, 235, 235)
    s.Thickness = thickness or 1.5
    s.Parent = object
end

-- Large floating BA logo. Tap once to open, tap again to close.
local logo = Instance.new("TextButton")
logo.Name = "ToggleLogo"
logo.Size = UDim2.fromOffset(76, 76)
logo.Position = UDim2.new(0, 24, 0.42, 0)
logo.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
logo.Text = "BA"
logo.TextColor3 = Color3.fromRGB(255, 255, 255)
logo.TextSize = 30
logo.Font = Enum.Font.GothamBlack
logo.AutoButtonColor = true
logo.Parent = gui
corner(logo, 20)
stroke(logo, Color3.fromRGB(245, 245, 245), 2)

local menu = Instance.new("Frame")
menu.Name = "MainMenu"
menu.Size = UDim2.fromOffset(600, 390)
menu.Position = UDim2.new(0.5, -300, 0.5, -195)
menu.BackgroundColor3 = Color3.fromRGB(18, 18, 20)
menu.Visible = false
menu.Parent = gui
corner(menu, 18)
stroke(menu, Color3.fromRGB(235, 235, 235), 1.5)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 76)
header.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
header.Parent = menu
corner(header, 18)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(24, 8)
title.Size = UDim2.new(1, -48, 0, 36)
title.Font = Enum.Font.GothamBlack
title.Text = "BARO KING"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 27
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(25, 43)
subtitle.Size = UDim2.new(1, -50, 0, 20)
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "CONTROL PANEL  •  FRUIT ESP"
subtitle.TextColor3 = Color3.fromRGB(165, 165, 170)
subtitle.TextSize = 12
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = header

local content = Instance.new("Frame")
content.BackgroundTransparency = 1
content.Position = UDim2.fromOffset(22, 96)
content.Size = UDim2.new(1, -44, 1, -118)
content.Parent = menu

local section = Instance.new("TextLabel")
section.BackgroundTransparency = 1
section.Size = UDim2.new(1, 0, 0, 28)
section.Font = Enum.Font.GothamBold
section.Text = "FEATURES"
section.TextColor3 = Color3.fromRGB(235, 235, 235)
section.TextSize = 15
section.TextXAlignment = Enum.TextXAlignment.Left
section.Parent = content

local espButton = Instance.new("TextButton")
espButton.Position = UDim2.fromOffset(0, 42)
espButton.Size = UDim2.new(1, 0, 0, 58)
espButton.BackgroundColor3 = Color3.fromRGB(38, 38, 42)
espButton.Text = "FRUIT ESP  :  OFF"
espButton.TextColor3 = Color3.fromRGB(255, 255, 255)
espButton.TextSize = 17
espButton.Font = Enum.Font.GothamBold
espButton.Parent = content
corner(espButton, 12)
stroke(espButton, Color3.fromRGB(90, 90, 95), 1)

local info = Instance.new("TextLabel")
info.BackgroundTransparency = 1
info.Position = UDim2.fromOffset(2, 112)
info.Size = UDim2.new(1, -4, 0, 54)
info.Font = Enum.Font.Gotham
info.Text = "Fruit ESP sẽ đánh dấu vật thể có tên chứa “fruit”\nhoặc các Tool trong Workspace."
info.TextColor3 = Color3.fromRGB(170, 170, 175)
info.TextSize = 13
info.TextWrapped = true
info.TextXAlignment = Enum.TextXAlignment.Left
info.Parent = content

local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1
status.Position = UDim2.new(0, 2, 1, -30)
status.Size = UDim2.new(1, -4, 0, 24)
status.Font = Enum.Font.Gotham
status.Text = "STATUS: READY"
status.TextColor3 = Color3.fromRGB(125, 220, 150)
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = content

local menuOpen = false
local espEnabled = false
local tracked = {}

local function setMenu(open)
    menuOpen = open
    menu.Visible = open
end

logo.Activated:Connect(function()
    setMenu(not menuOpen)
end)

local function clearMark(object)
    local data = tracked[object]
    if not data then return end
    if data.highlight then data.highlight:Destroy() end
    if data.billboard then data.billboard:Destroy() end
    tracked[object] = nil
end

local function getAdornee(object)
    if object:IsA("BasePart") then return object end
    if object:IsA("Model") then
        return object.PrimaryPart or object:FindFirstChildWhichIsA("BasePart", true)
    end
    if object:IsA("Tool") then
        return object:FindFirstChildWhichIsA("BasePart", true)
    end
    return object:FindFirstChildWhichIsA("BasePart", true)
end

local function isFruit(object)
    local n = string.lower(object.Name)
    if string.find(n, "fruit", 1, true) then return true end
    -- Generic fallback: many Roblox games represent dropped items as Tools.
    if object:IsA("Tool") then return true end
    return false
end

local function addMark(object)
    if tracked[object] or not isFruit(object) then return end
    local adornee = getAdornee(object)
    if not adornee then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "BaroKingFruitHighlight"
    highlight.Adornee = object
    highlight.FillColor = Color3.fromRGB(255, 210, 70)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.68
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = object

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "BaroKingFruitLabel"
    billboard.Adornee = adornee
    billboard.Size = UDim2.fromOffset(150, 34)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = gui

    local label = Instance.new("TextLabel")
    label.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    label.BackgroundTransparency = 0.18
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.Text = "FRUIT  •  " .. object.Name
    label.TextColor3 = Color3.fromRGB(255, 225, 105)
    label.TextSize = 12
    label.TextStrokeTransparency = 0.65
    label.Parent = billboard
    corner(label, 8)

    tracked[object] = {highlight = highlight, billboard = billboard}
end

local function refreshESP()
    if not espEnabled then return end

    for _, object in ipairs(Workspace:GetDescendants()) do
        if isFruit(object) then
            addMark(object)
        end
    end

    for object in pairs(tracked) do
        if not object:IsDescendantOf(Workspace) then
            clearMark(object)
        end
    end
end

espButton.Activated:Connect(function()
    espEnabled = not espEnabled
    if espEnabled then
        espButton.Text = "FRUIT ESP  :  ON"
        espButton.BackgroundColor3 = Color3.fromRGB(45, 105, 68)
        status.Text = "STATUS: FRUIT ESP ENABLED"
        refreshESP()
    else
        espButton.Text = "FRUIT ESP  :  OFF"
        espButton.BackgroundColor3 = Color3.fromRGB(38, 38, 42)
        status.Text = "STATUS: FRUIT ESP DISABLED"
        for object in pairs(tracked) do
            clearMark(object)
        end
    end
end)

-- Keep scanning while the script is running, even when the menu is hidden.
task.spawn(function()
    while gui.Parent do
        if espEnabled then
            pcall(refreshESP)
        end
        task.wait(2)
    end
end)

-- Drag the logo and menu on touch or mouse devices.
local UserInputService = game:GetService("UserInputService")
local function makeDraggable(handle, target)
    local dragging = false
    local dragStart, startPos, inputObject

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            inputObject = input
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

makeDraggable(logo, logo)
makeDraggable(header, menu)
