-- BARO KING - client-side UI script
-- Run in your own experience or an environment where client UI scripts are authorized.
-- UI/settings only: no player targeting or automated attacks.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove an older copy if the script is run again.
local oldGui = playerGui:FindFirstChild("BaroKingGui")
if oldGui then
    oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "BaroKingGui"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local logo = Instance.new("TextButton")
logo.Name = "Logo"
logo.Size = UDim2.fromOffset(30, 30)
logo.Position = UDim2.new(0, 18, 0.45, 0)
logo.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
logo.Text = "BA"
logo.TextColor3 = Color3.fromRGB(255, 255, 255)
logo.TextSize = 13
logo.Font = Enum.Font.GothamBold
logo.Parent = gui
Instance.new("UICorner", logo).CornerRadius = UDim.new(1, 0)

local logoStroke = Instance.new("UIStroke")
logoStroke.Color = Color3.fromRGB(80, 170, 255)
logoStroke.Thickness = 1.5
logoStroke.Parent = logo

local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.fromOffset(245, 220)
panel.Position = UDim2.new(0, 68, 0.45, -84)
panel.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(80, 170, 255)
panelStroke.Thickness = 1.5
panelStroke.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 38)
title.Position = UDim2.fromOffset(8, 4)
title.BackgroundTransparency = 1
title.Text = "BARO KING"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.Parent = panel

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 24)
subtitle.Position = UDim2.fromOffset(10, 39)
subtitle.BackgroundTransparency = 1
subtitle.Text = "CLIENT SETTINGS"
subtitle.TextColor3 = Color3.fromRGB(150, 160, 175)
subtitle.TextSize = 10
subtitle.Font = Enum.Font.Gotham
subtitle.Parent = panel

local settings = {
    AimAssist = false,
    FastAttack = false,
}

local function makeToggle(labelText, settingName, y)
    local button = Instance.new("TextButton")
    button.Name = settingName
    button.Size = UDim2.new(1, -24, 0, 42)
    button.Position = UDim2.fromOffset(12, y)
    button.BackgroundColor3 = Color3.fromRGB(42, 44, 52)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 13
    button.Font = Enum.Font.GothamSemibold
    button.AutoButtonColor = true
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

    local function refresh()
        button.Text = labelText .. "  [" .. (settings[settingName] and "ON" or "OFF") .. "]"
        button.BackgroundColor3 = settings[settingName]
            and Color3.fromRGB(35, 95, 145)
            or Color3.fromRGB(42, 44, 52)
    end

    button.Activated:Connect(function()
        settings[settingName] = not settings[settingName]
        refresh()
        print("[BARO KING] " .. settingName .. " = " .. tostring(settings[settingName]))
    end)

    refresh()
    return button
end

makeToggle("Aim Assist setting", "AimAssist", 72)
makeToggle("Fast Attack setting", "FastAttack", 122)

local note = Instance.new("TextLabel")
note.Size = UDim2.new(1, -20, 0, 36)
note.Position = UDim2.fromOffset(10, 174)
note.BackgroundTransparency = 1
note.Text = "Settings UI only. Connect approved game systems in your own experience."
note.TextWrapped = true
note.TextColor3 = Color3.fromRGB(170, 175, 185)
note.TextSize = 9
note.Font = Enum.Font.Gotham
note.Parent = panel

logo.Activated:Connect(function()
    panel.Visible = not panel.Visible
end)

-- Make the floating logo draggable on mouse or touch.
local dragging = false
local dragInput
local dragStart
local startPosition

logo.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = logo.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

logo.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        logo.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
        if panel.Visible then
            panel.Position = UDim2.new(
                0, logo.Position.X.Offset + 44,
                logo.Position.Y.Scale,
                logo.Position.Y.Offset - 84
            )
        end
    end
end)

print("[BARO KING] Client menu loaded.")
