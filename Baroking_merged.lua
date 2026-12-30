-- ============================================================================
-- BAROKING LUA SCRIPT (Completed UI Version)
-- Based on the source supplied by the user.
-- Logo: "BA" | Name: "Baroking"
-- Includes UI tabs and toggle controls.
-- Note: feature toggles are UI state only; game-specific functionality is not
-- implemented here.
-- ============================================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local UserGui = LocalPlayer:WaitForChild("PlayerGui")

-- ============================================================================
-- CONFIGURATION
-- ============================================================================
local SCRIPT_NAME = "Baroking"
local LOGO_TEXT = "BA"
local VERSION = "1.0"
local ACCENT_COLOR = Color3.fromRGB(0, 120, 255)
local BG_COLOR = Color3.fromRGB(20, 20, 20)
local TAB_COLOR = Color3.fromRGB(30, 30, 30)
local TEXT_COLOR = Color3.fromRGB(255, 255, 255)

-- Remove a previous copy when re-executed.
local previous = UserGui:FindFirstChild("BarokingUI")
if previous then
    previous:Destroy()
end

-- ============================================================================
-- UI SYSTEM
-- ============================================================================
local Library = {
    Tabs = {},
    CurrentTab = nil,
    Elements = {}
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BarokingUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = UserGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 350, 0, 460)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = BG_COLOR
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local Logo = Instance.new("TextLabel")
Logo.Name = "Logo"
Logo.Size = UDim2.new(0, 30, 0, 30)
Logo.Position = UDim2.new(0, 10, 0, 5)
Logo.BackgroundTransparency = 1
Logo.Text = LOGO_TEXT
Logo.TextSize = 18
Logo.Font = Enum.Font.GothamBold
Logo.TextColor3 = TEXT_COLOR
Logo.TextXAlignment = Enum.TextXAlignment.Left
Logo.Parent = TitleBar

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, -90, 0, 30)
Title.Position = UDim2.new(0, 45, 0, 5)
Title.BackgroundTransparency = 1
Title.Text = SCRIPT_NAME .. "  v" .. VERSION
Title.TextSize = 16
Title.Font = Enum.Font.GothamBold
Title.TextColor3 = TEXT_COLOR
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 5)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "X"
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
CloseBtn.Parent = TitleBar
CloseBtn.Activated:Connect(function()
    ScreenGui:Destroy()
end)

-- Drag window with mouse or touch.
do
    local dragging = false
    local dragInput
    local dragStart
    local startPosition

    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = MainFrame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    TitleBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)
end

local TabContainer = Instance.new("Frame")
TabContainer.Name = "TabContainer"
TabContainer.Size = UDim2.new(1, 0, 0, 40)
TabContainer.Position = UDim2.new(0, 0, 1, -40)
TabContainer.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
TabContainer.BorderSizePixel = 0
TabContainer.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Padding = UDim.new(0, 2)
TabLayout.Parent = TabContainer

local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "Content"
ContentFrame.Size = UDim2.new(1, 0, 1, -80)
ContentFrame.Position = UDim2.new(0, 0, 0, 40)
ContentFrame.BackgroundTransparency = 1
ContentFrame.BorderSizePixel = 0
ContentFrame.ClipsDescendants = true
ContentFrame.Parent = MainFrame

-- ============================================================================
-- UI FUNCTIONS
-- ============================================================================

function Library:AddTab(name)
    local TabBtn = Instance.new("TextButton")
    TabBtn.Name = name .. "Button"
    TabBtn.Size = UDim2.new(0, 80, 1, 0)
    TabBtn.BackgroundColor3 = TAB_COLOR
    TabBtn.BorderSizePixel = 0
    TabBtn.Text = name
    TabBtn.TextSize = 12
    TabBtn.Font = Enum.Font.GothamBold
    TabBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
    TabBtn.Parent = TabContainer

    local TabContent = Instance.new("ScrollingFrame")
    TabContent.Name = name .. "Content"
    TabContent.Size = UDim2.new(1, 0, 1, 0)
    TabContent.BackgroundTransparency = 1
    TabContent.BorderSizePixel = 0
    TabContent.ScrollBarThickness = 4
    TabContent.ScrollBarImageColor3 = ACCENT_COLOR
    TabContent.CanvasSize = UDim2.new(0, 0, 0, 0)
    TabContent.Visible = false
    TabContent.Parent = ContentFrame

    local TabData = {
        Content = TabContent,
        Button = TabBtn,
        OffsetY = 0
    }

    Library.Tabs[name] = TabData

    TabBtn.Activated:Connect(function()
        for _, tab in pairs(Library.Tabs) do
            tab.Button.TextColor3 = Color3.fromRGB(150, 150, 150)
            tab.Content.Visible = false
        end
        TabBtn.TextColor3 = ACCENT_COLOR
        TabContent.Visible = true
        Library.CurrentTab = name
    end)

    return TabData
end

function Library:CreateLabel(parent, text, yOffset)
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -10, 0, 20)
    Label.Position = UDim2.new(0, 5, 0, (yOffset or parent.OffsetY or 0) + 5)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextSize = 11
    Label.Font = Enum.Font.Gotham
    Label.TextColor3 = Color3.fromRGB(200, 200, 200)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextYAlignment = Enum.TextYAlignment.Center
    Label.Parent = parent.Content

    parent.OffsetY = math.max(parent.OffsetY or 0, (yOffset or parent.OffsetY or 0) + 25)
    parent.Content.CanvasSize = UDim2.new(0, 0, 0, parent.OffsetY + 8)
    return Label
end

function Library:CreateToggle(parent, text, callback)
    local y = (parent.OffsetY or 0) + 5

    local Container = Instance.new("Frame")
    Container.Name = text .. "Container"
    Container.Size = UDim2.new(1, -10, 0, 35)
    Container.Position = UDim2.new(0, 5, 0, y)
    Container.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Container.BorderSizePixel = 0
    Container.Parent = parent.Content
    Instance.new("UICorner", Container).CornerRadius = UDim.new(0, 5)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.Position = UDim2.new(0, 8, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextSize = 12
    Label.Font = Enum.Font.GothamBold
    Label.TextColor3 = TEXT_COLOR
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Container

    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Name = "Toggle"
    ToggleBtn.Size = UDim2.new(0, 42, 0, 24)
    ToggleBtn.Position = UDim2.new(1, -50, 0.5, -12)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    ToggleBtn.BorderSizePixel = 0
    ToggleBtn.Text = ""
    ToggleBtn.Parent = Container
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

    local Inner = Instance.new("Frame")
    Inner.Size = UDim2.new(0, 18, 0, 18)
    Inner.Position = UDim2.new(0, 3, 0.5, -9)
    Inner.BackgroundColor3 = Color3.fromRGB(220, 220, 220)
    Inner.BorderSizePixel = 0
    Inner.Parent = ToggleBtn
    Instance.new("UICorner", Inner).CornerRadius = UDim.new(1, 0)

    local enabled = false

    local function refresh()
        local buttonColor = enabled and ACCENT_COLOR or Color3.fromRGB(50, 50, 50)
        local innerPosition = enabled
            and UDim2.new(1, -21, 0.5, -9)
            or UDim2.new(0, 3, 0.5, -9)

        ToggleBtn.BackgroundColor3 = buttonColor
        TweenService:Create(
            Inner,
            TweenInfo.new(0.15),
            {Position = innerPosition}
        ):Play()
    end

    ToggleBtn.Activated:Connect(function()
        enabled = not enabled
        refresh()

        if callback then
            local ok, err = pcall(callback, enabled)
            if not ok then
                warn("[Baroking] Toggle callback error: " .. tostring(err))
            end
        end
    end)

    parent.OffsetY = (parent.OffsetY or 0) + 40
    return Container
end

-- ============================================================================
-- TABS AND CONTROLS
-- ============================================================================

local MainTab = Library:AddTab("Main")
local VisualTab = Library:AddTab("Visual")
local SettingsTab = Library:AddTab("Settings")

Library:CreateLabel(MainTab.Content, "MAIN FEATURES", 0)

-- These callbacks currently report the switch state only.
-- Add authorized game-specific logic inside each callback if this is your own game.
Library:CreateToggle(MainTab.Content, "Auto Farm", function(state)
    print("[Baroking] Auto Farm switch:", state)
end)

Library:CreateToggle(MainTab.Content, "Auto Click", function(state)
    print("[Baroking] Auto Click switch:", state)
end)

Library:CreateToggle(MainTab.Content, "Kill Aura", function(state)
    print("[Baroking] Kill Aura switch:", state)
end)

Library:CreateLabel(VisualTab.Content, "VISUAL FEATURES", 0)
Library:CreateToggle(VisualTab.Content, "ESP", function(state)
    print("[Baroking] ESP switch:", state)
end)

Library:CreateLabel(SettingsTab.Content, "SCRIPT SETTINGS", 0)
Library:CreateToggle(SettingsTab.Content, "Low Graphics", function(state)
    if state then
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
    else
        print("[Baroking] Low Graphics disabled; restore graphics quality in Roblox settings if needed.")
    end
end)

-- Select Main tab on startup.
MainTab.Button.TextColor3 = ACCENT_COLOR
MainTab.Content.Visible = true
Library.CurrentTab = "Main"

print("[Baroking] UI loaded successfully.")
