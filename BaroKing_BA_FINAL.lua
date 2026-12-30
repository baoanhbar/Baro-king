--[[
    BAROKING BA | BLOX FRUITS AUTO CHEST
    Sea 1 | Teleport farm | Server Hop when no chests remain

    GitHub setup:
      1. Upload this final file as BaroKing_BA_FINAL.lua.
      2. RAW_GITHUB_URL is already set to this final file's GitHub raw URL.
      3. Run the loader shown in the chat response.

    Notes:
      - This is an executor-side community script, not an official Roblox script.
      - Chest names/streaming and touch behavior can change; compatibility is not guaranteed.
      - Server hopping requires an executor that supports HTTP requests and queue_on_teleport.
]]

local RAW_GITHUB_URL = "https://raw.githubusercontent.com/baoanhbar/Baro-king/refs/heads/main/BaroKing_BA_FINAL.lua"

-- Avoid duplicate copies if the script is executed more than once.
if getgenv and getgenv().BAROKING_BA_RUNNING then
    warn("[BAROKING BA] Already running.")
    return
end
if getgenv then
    getgenv().BAROKING_BA_RUNNING = true
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PLACE_ID = game.PlaceId
local AUTO_FARM = true
local HOPPING = false
local MENU_OPEN = true
local currentTarget = nil
local visited = setmetatable({}, {__mode = "k"})
local lastAttempt = setmetatable({}, {__mode = "k"})
local hopRequestedAt = 0

local function getRoot()
    local character = LocalPlayer.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function getRequestFunction()
    if syn and syn.request then return syn.request end
    if http_request then return http_request end
    if request then return request end
    return nil
end

local function getQueueFunction()
    if queue_on_teleport then return queue_on_teleport end
    if queueonteleport then return queueonteleport end
    if syn and syn.queue_on_teleport then return syn.queue_on_teleport end
    return nil
end

local function setStatus(text)
    if statusLabel then
        statusLabel.Text = "STATUS: " .. text
    end
end

-- A chest may be a BasePart or a Model containing BaseParts.
local function isChestPart(part)
    if not part or not part:IsA("BasePart") then return false end
    local n = string.lower(part.Name)
    return n:match("^chest") ~= nil or n:match("chest%d") ~= nil
end

local function getChestParts()
    local results = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if isChestPart(obj) then
            -- Ignore parts belonging to a character.
            if not obj:FindFirstAncestorOfClass("Model")
                or not Players:GetPlayerFromCharacter(obj:FindFirstAncestorOfClass("Model")) then
                table.insert(results, obj)
            end
        end
    end
    return results
end

local function findNearestChest()
    local root = getRoot()
    if not root then return nil end

    local nearest, nearestDistance = nil, math.huge
    for _, chest in ipairs(getChestParts()) do
        if chest.Parent and not visited[chest] then
            local last = lastAttempt[chest] or 0
            if os.clock() - last > 12 then
                local distance = (root.Position - chest.Position).Magnitude
                if distance < nearestDistance then
                    nearest = chest
                    nearestDistance = distance
                end
            end
        end
    end
    return nearest, nearestDistance
end

local function touchChest(chest)
    local root = getRoot()
    if not root or not chest or not chest.Parent then return false end

    lastAttempt[chest] = os.clock()
    local ok = pcall(function()
        root.CFrame = chest.CFrame * CFrame.new(0, 3, 0)
    end)
    if not ok then return false end

    task.wait(0.35)

    if typeof(firetouchinterest) == "function" then
        pcall(function()
            firetouchinterest(root, chest, 0)
            task.wait(0.12)
            firetouchinterest(root, chest, 1)
        end)
    end

    task.wait(1.1)
    -- Mark this chest as attempted so the loop can move on to the next one.
    -- If the game did not register the touch, rejoin/re-execute to retry.
    visited[chest] = true
    return true
end

local function queueRestart()
    local queue = getQueueFunction()
    if not queue then
        warn("[BAROKING BA] queue_on_teleport is unavailable; automatic restart may not work.")
        return false
    end

    if RAW_GITHUB_URL == "" or RAW_GITHUB_URL:find("PASTE_YOUR_GITHUB_RAW_URL_HERE", 1, true) then
        warn("[BAROKING BA] Set RAW_GITHUB_URL in the script before using auto-restart.")
        return false
    end

    local command = "task.wait(4); loadstring(game:HttpGet('" ..
        RAW_GITHUB_URL .. "'))()"
    local ok = pcall(queue, command)
    return ok
end

local function serverHop()
    if HOPPING then return end
    HOPPING = true
    setStatus("SERVER HOP...")

    local req = getRequestFunction()
    if not req then
        setStatus("HTTP REQUEST UNSUPPORTED")
        HOPPING = false
        return
    end

    queueRestart()

    local cursor = ""
    local chosenServer = nil
    local attempts = 0

    while attempts < 5 and not chosenServer do
        attempts += 1
        local url = "https://games.roblox.com/v1/games/" .. tostring(PLACE_ID) ..
            "/servers/Public?sortOrder=Asc&limit=100"
        if cursor ~= "" then
            url = url .. "&cursor=" .. HttpService:UrlEncode(cursor)
        end

        local ok, response = pcall(function()
            return req({
                Url = url,
                Method = "GET",
                Headers = {["Content-Type"] = "application/json"}
            })
        end)

        if ok and response and response.Body then
            local decodedOk, data = pcall(function()
                return HttpService:JSONDecode(response.Body)
            end)
            if decodedOk and data and data.data then
                for _, server in ipairs(data.data) do
                    if server.id ~= game.JobId
                        and server.playing < server.maxPlayers
                        and server.playing < 12 then
                        chosenServer = server.id
                        break
                    end
                end
                cursor = data.nextPageCursor or ""
                if cursor == "" then break end
            else
                break
            end
        else
            break
        end
        task.wait(0.4)
    end

    if chosenServer then
        setStatus("JOINING NEW SERVER...")
        local ok = pcall(function()
            TeleportService:TeleportToPlaceInstance(PLACE_ID, chosenServer, LocalPlayer)
        end)
        if not ok then
            setStatus("HOP FAILED - RETRY LATER")
            HOPPING = false
        end
    else
        setStatus("NO SERVER FOUND")
        HOPPING = false
    end
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "BAROKING_BA_GUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parentOk = pcall(function() gui.Parent = CoreGui end)
if not parentOk then
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(245, 174)
panel.Position = UDim2.new(0.5, -122, 0.35, 0)
panel.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(215, 169, 48)
stroke.Thickness = 1.5
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -54, 0, 36)
title.Position = UDim2.fromOffset(12, 3)
title.BackgroundTransparency = 1
title.Text = "BAROKING  |  SEA 1"
title.TextColor3 = Color3.fromRGB(255, 211, 90)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(30, 28)
closeButton.Position = UDim2.new(1, -38, 0, 6)
closeButton.BackgroundColor3 = Color3.fromRGB(50, 53, 68)
closeButton.Text = "—"
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 18
closeButton.Parent = panel
Instance.new("UICorner", closeButton).CornerRadius = UDim.new(0, 7)

local function makeButton(text, y, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -24, 0, 34)
    b.Position = UDim2.fromOffset(12, y)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Parent = panel
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    return b
end

local farmButton = makeButton("AUTO CHEST: ON", 44, Color3.fromRGB(34, 145, 82))
local hopButton = makeButton("SERVER HOP NOW", 84, Color3.fromRGB(63, 91, 157))

statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -24, 0, 28)
statusLabel.Position = UDim2.fromOffset(12, 128)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "STATUS: STARTING"
statusLabel.TextColor3 = Color3.fromRGB(205, 209, 220)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 10
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = panel

-- Floating BA logo toggles the menu.
local logo = Instance.new("TextButton")
logo.Name = "BA_Floating_Logo"
logo.Size = UDim2.fromOffset(48, 48)
logo.Position = UDim2.new(0, 18, 0.5, -24)
logo.BackgroundColor3 = Color3.fromRGB(27, 31, 48)
logo.Text = "BA"
logo.TextColor3 = Color3.fromRGB(255, 211, 90)
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 20
logo.Parent = gui
Instance.new("UICorner", logo).CornerRadius = UDim.new(1, 0)
local logoStroke = Instance.new("UIStroke")
logoStroke.Color = Color3.fromRGB(215, 169, 48)
logoStroke.Thickness = 2
logoStroke.Parent = logo

closeButton.MouseButton1Click:Connect(function()
    MENU_OPEN = false
    panel.Visible = false
end)

logo.MouseButton1Click:Connect(function()
    MENU_OPEN = not MENU_OPEN
    panel.Visible = MENU_OPEN
end)

farmButton.MouseButton1Click:Connect(function()
    AUTO_FARM = not AUTO_FARM
    if AUTO_FARM then
        farmButton.Text = "AUTO CHEST: ON"
        farmButton.BackgroundColor3 = Color3.fromRGB(34, 145, 82)
        setStatus("FARMING")
    else
        farmButton.Text = "AUTO CHEST: OFF"
        farmButton.BackgroundColor3 = Color3.fromRGB(155, 55, 55)
        setStatus("FARM PAUSED")
    end
end)

hopButton.MouseButton1Click:Connect(function()
    task.spawn(serverHop)
end)

-- Drag panel and floating logo on touch or mouse.
local function makeDraggable(object)
    local dragging, dragInput, dragStart, startPos
    object.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = object.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    object.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            object.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end
makeDraggable(panel)
makeDraggable(logo)

-- Farm loop: only hops after repeated empty scans.
task.spawn(function()
    local emptyScans = 0
    while gui.Parent do
        if AUTO_FARM and not HOPPING then
            local chest = findNearestChest()
            if chest then
                emptyScans = 0
                currentTarget = chest
                setStatus("TELEPORTING TO CHEST")
                touchChest(chest)
                currentTarget = nil
                task.wait(0.35)
            else
                emptyScans += 1
                setStatus("NO CHEST - CHECK " .. tostring(emptyScans) .. "/3")
                if emptyScans >= 3 and os.clock() - hopRequestedAt > 20 then
                    hopRequestedAt = os.clock()
                    emptyScans = 0
                    serverHop()
                else
                    task.wait(2)
                end
            end
        else
            task.wait(0.5)
        end
    end
end)

setStatus("READY")
print("[BAROKING BA] Loaded. Tap the BA logo to hide/show the menu.")
