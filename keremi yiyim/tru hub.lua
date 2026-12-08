
--==================================================
-- TRU HUB DARK EDITION 3.5
-- FULL ORIGINAL VERSION
-- PART 1/3
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("TRU_HUB")
if oldGui then oldGui:Destroy() end

local oldCross = playerGui:FindFirstChild("TRU_Crosshair")
if oldCross then oldCross:Destroy() end

--==================================================
-- SETTINGS
--==================================================

local Settings = {
    Fly = false,
    FlySpeed = 55,
    Noclip = false,
    AirWalk = false,
    InfiniteJump = false,

    ESP = false,
    ESPColor = Color3.fromRGB(255,60,60),

    Crosshair = true,
    CrosshairSize = 12,
    CrosshairColor = Color3.fromRGB(255,60,60),
    CrosshairStyle = 1
}

local Theme = {
    Background = Color3.fromRGB(15,15,18),
    Text = Color3.fromRGB(235,235,235),
    Accent = Color3.fromRGB(255,65,65)
}

local character
local humanoid
local root

local flyAttachment
local flyVelocity
local oldAutoRotate
local oldPlatformStand

local noclipConnection
local noclipAddedConnection
local noclipParts = {}

local airPlatform
local airHeight

local espObjects = {}
local playerConnections = {}
local heldKeys = {}
local connections = {}

local settingsFrame

local function track(connection)
    table.insert(connections,connection)
    return connection
end

--==================================================
-- MAIN GUI
--==================================================

local gui = Instance.new("ScreenGui")
gui.Name = "TRU_HUB"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 20
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(520,360)
main.Position = UDim2.new(0.5,-260,0.5,-180)
main.BackgroundColor3 = Theme.Background
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner",main).CornerRadius = UDim.new(0,9)

local top = Instance.new("Frame")
top.Size = UDim2.new(1,0,0,42)
top.BackgroundColor3 = Color3.fromRGB(25,25,29)
top.BorderSizePixel = 0
top.Parent = main

Instance.new("UICorner",top).CornerRadius = UDim.new(0,9)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-90,1,0)
title.Position = UDim2.fromOffset(14,0)
title.BackgroundTransparency = 1
title.Text = "TRU HUB"
title.TextColor3 = Theme.Accent
title.Font = Enum.Font.GothamBold
title.TextSize = 19
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(34,28)
minimize.Position = UDim2.new(1,-43,0,7)
minimize.BackgroundColor3 = Color3.fromRGB(65,30,30)
minimize.Text = "X"
minimize.TextColor3 = Color3.new(1,1,1)
minimize.Font = Enum.Font.GothamBold
minimize.TextSize = 14
minimize.Parent = top

Instance.new("UICorner",minimize).CornerRadius = UDim.new(0,5)

local sidebar = Instance.new("Frame")
sidebar.Position = UDim2.fromOffset(0,42)
sidebar.Size = UDim2.new(0,132,1,-42)
sidebar.BackgroundColor3 = Color3.fromRGB(20,20,23)
sidebar.BorderSizePixel = 0
sidebar.Parent = main

local pages = Instance.new("Frame")
pages.Position = UDim2.fromOffset(145,52)
pages.Size = UDim2.new(1,-155,1,-85)
pages.BackgroundTransparency = 1
pages.Parent = main

local credit = Instance.new("TextLabel")
credit.Position = UDim2.new(0,140,1,-27)
credit.Size = UDim2.new(1,-150,0,18)
credit.BackgroundTransparency = 1
credit.Text = "TRU HUB DARK EDITION | created by ChatGPT & Yiğit"
credit.TextColor3 = Color3.fromRGB(115,115,120)
credit.Font = Enum.Font.Gotham
credit.TextSize = 10
credit.Parent = main

--==================================================
-- MINI BUTTON
--==================================================

local miniButton = Instance.new("TextButton")
miniButton.Size = UDim2.fromOffset(105,35)
miniButton.Position = UDim2.new(0,15,0.5,0)
miniButton.BackgroundColor3 = Color3.fromRGB(22,22,26)
miniButton.Text = "TRU HUB"
miniButton.TextColor3 = Theme.Accent
miniButton.Font = Enum.Font.GothamBold
miniButton.TextSize = 14
miniButton.Visible = false
miniButton.Parent = gui

Instance.new("UICorner",miniButton).CornerRadius = UDim.new(0,7)

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    miniButton.Visible = true
end)

miniButton.MouseButton1Click:Connect(function()
    main.Visible = true
    miniButton.Visible = false
end)

--==================================================
-- DRAGGING
--==================================================

local dragging = false
local dragStart
local startPosition

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

track(UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position-dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset+delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset+delta.Y
        )
    end
end))

track(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

--==================================================
-- GUI HELPERS
--==================================================

local function createPage(name)
    local page = Instance.new("Frame")
    page.Name = name
    page.Size = UDim2.fromScale(1,1)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = pages

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0,9)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    return page
end

local function createButton(parent,text,callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1,0,0,38)
    button.BackgroundColor3 = Color3.fromRGB(39,39,44)
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Theme.Text
    button.Font = Enum.Font.Gotham
    button.TextSize = 13
    button.Parent = parent

    Instance.new("UICorner",button).CornerRadius = UDim.new(0,6)

    button.MouseButton1Click:Connect(callback)
    return button
end

local function createToggle(parent,label,setting,callback)
    local button

    local function refresh()
        button.Text = label.."   ["..
            (Settings[setting] and "ON" or "OFF").."]"

        button.BackgroundColor3 = Settings[setting]
            and Color3.fromRGB(85,35,35)
            or Color3.fromRGB(39,39,44)
    end

    button = createButton(parent,label,function()
        local newState = not Settings[setting]
        Settings[setting] = newState

        if callback then
            callback(newState)
        end

        refresh()
    end)

    refresh()
    return button
end

--==================================================
-- PAGES AND TABS
--==================================================

local pageNames = {"Movement","ESP","Crosshair","Aim"}
local pageObjects = {}

for index,name in ipairs(pageNames) do
    local page = createPage(name)
    pageObjects[name] = page

    local tab = Instance.new("TextButton")
    tab.Size = UDim2.new(1,-12,0,38)
    tab.Position = UDim2.fromOffset(6,8+(index-1)*46)
    tab.BackgroundColor3 = Color3.fromRGB(38,38,43)
    tab.BorderSizePixel = 0
    tab.Text = name
    tab.TextColor3 = Theme.Text
    tab.Font = Enum.Font.GothamBold
    tab.TextSize = 13
    tab.Parent = sidebar

    Instance.new("UICorner",tab).CornerRadius = UDim.new(0,5)

    tab.MouseButton1Click:Connect(function()
        for _,child in ipairs(pages:GetChildren()) do
            if child:IsA("Frame") then
                child.Visible = false
            end
        end

        if settingsFrame then
            settingsFrame.Visible = false
        end

        page.Visible = true
    end)
end

--==================================================
-- SETTINGS BUTTON AND MENU
--==================================================

local settingsButton = Instance.new("TextButton")
settingsButton.Name = "SettingsButton"
settingsButton.Size = UDim2.fromOffset(42,42)
settingsButton.Position = UDim2.new(0,8,1,-52)
settingsButton.BackgroundColor3 = Color3.fromRGB(39,39,44)
settingsButton.Text = "⚙"
settingsButton.TextColor3 = Theme.Accent
settingsButton.TextSize = 25
settingsButton.Font = Enum.Font.GothamBold
settingsButton.Parent = sidebar

Instance.new("UICorner",settingsButton).CornerRadius = UDim.new(0,8)

settingsFrame = Instance.new("Frame")
settingsFrame.Name = "SettingsMenu"
settingsFrame.Size = UDim2.fromOffset(245,220)
settingsFrame.Position = UDim2.fromOffset(145,55)
settingsFrame.BackgroundColor3 = Theme.Background
settingsFrame.BorderSizePixel = 0
settingsFrame.Visible = false
settingsFrame.Parent = main

Instance.new("UICorner",settingsFrame).CornerRadius = UDim.new(0,9)

local settingsTitle = Instance.new("TextLabel")
settingsTitle.Size = UDim2.new(1,-45,0,35)
settingsTitle.Position = UDim2.fromOffset(12,4)
settingsTitle.BackgroundTransparency = 1
settingsTitle.Text = "SETTINGS"
settingsTitle.TextColor3 = Theme.Accent
settingsTitle.Font = Enum.Font.GothamBold
settingsTitle.TextSize = 16
settingsTitle.Parent = settingsFrame

local function settingButton(text,y,callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1,-20,0,34)
    button.Position = UDim2.fromOffset(10,y)
    button.BackgroundColor3 = Color3.fromRGB(39,39,44)
    button.Text = text
    button.TextColor3 = Theme.Text
    button.Font = Enum.Font.Gotham
    button.TextSize = 12
    button.Parent = settingsFrame

    Instance.new("UICorner",button).CornerRadius = UDim.new(0,5)
    button.MouseButton1Click:Connect(callback)

    return button
end

local guiColors = {
    Color3.fromRGB(15,15,18),
    Color3.fromRGB(25,25,35),
    Color3.fromRGB(20,35,45),
    Color3.fromRGB(35,25,40)
}

local textColors = {
    Color3.fromRGB(235,235,235),
    Color3.fromRGB(255,255,255),
    Color3.fromRGB(255,220,150),
    Color3.fromRGB(150,220,255)
}

local accentColors = {
    Color3.fromRGB(255,65,65),
    Color3.fromRGB(60,170,255),
    Color3.fromRGB(80,255,120),
    Color3.fromRGB(190,100,255)
}

local gi,ti,ai = 1,1,1

local function applyTheme()
    main.BackgroundColor3 = Theme.Background
    settingsFrame.BackgroundColor3 = Theme.Background
    title.TextColor3 = Theme.Accent
    settingsTitle.TextColor3 = Theme.Accent
    settingsButton.TextColor3 = Theme.Accent
    miniButton.TextColor3 = Theme.Accent
    credit.TextColor3 = Theme.Text

    for _,object in ipairs(gui:GetDescendants()) do
        if object:IsA("TextLabel") or object:IsA("TextButton") then
            if object ~= title
            and object ~= settingsTitle
            and object ~= settingsButton
            and object ~= miniButton then
                object.TextColor3 = Theme.Text
            end
        end
    end
end

local guiColorButton
guiColorButton = settingButton("GUI Color: Dark",48,function()
    gi = gi % #guiColors + 1
    Theme.Background = guiColors[gi]

    guiColorButton.Text = "GUI Color: "..
        ({"Dark","Night Blue","Ocean","Purple"})[gi]

    applyTheme()
end)

local textColorButton
textColorButton = settingButton("Text Color: White",88,function()
    ti = ti % #textColors + 1
    Theme.Text = textColors[ti]

    textColorButton.Text = "Text Color: "..
        ({"White","Bright","Gold","Light Blue"})[ti]

    applyTheme()
end)

local accentColorButton
accentColorButton = settingButton("Accent Color: Red",128,function()
    ai = ai % #accentColors + 1
    Theme.Accent = accentColors[ai]

    accentColorButton.Text = "Accent Color: "..
        ({"Red","Blue","Green","Purple"})[ai]

    applyTheme()
end)

settingButton("Reset Colors",168,function()
    gi,ti,ai = 1,1,1

    Theme.Background = guiColors[1]
    Theme.Text = textColors[1]
    Theme.Accent = accentColors[1]

    guiColorButton.Text = "GUI Color: Dark"
    textColorButton.Text = "Text Color: White"
    accentColorButton.Text = "Accent Color: Red"

    applyTheme()
end)

local closeSettings = Instance.new("TextButton")
closeSettings.Size = UDim2.fromOffset(28,28)
closeSettings.Position = UDim2.new(1,-35,0,7)
closeSettings.BackgroundColor3 = Color3.fromRGB(65,30,30)
closeSettings.Text = "X"
closeSettings.TextColor3 = Color3.new(1,1,1)
closeSettings.Parent = settingsFrame

settingsButton.MouseButton1Click:Connect(function()
    settingsFrame.Visible = not settingsFrame.Visible

    for _,child in ipairs(pages:GetChildren()) do
        if child:IsA("Frame") then
            child.Visible = false
        end
    end
end)

closeSettings.MouseButton1Click:Connect(function()
    settingsFrame.Visible = false
    pageObjects.Movement.Visible = true
end)

--==================================================
-- CHARACTER HELPER
--==================================================

local function getCharacter()
    character = player.Character
    if not character then return false end

    humanoid = character:FindFirstChildOfClass("Humanoid")
    root = character:FindFirstChild("HumanoidRootPart")

    return humanoid ~= nil and root ~= nil
end


--==================================================
-- NOCLIP
--==================================================

local function restoreNoclip()
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end

    if noclipAddedConnection then
        noclipAddedConnection:Disconnect()
        noclipAddedConnection = nil
    end

    for part,oldValue in pairs(noclipParts) do
        if part and part.Parent then
            part.CanCollide = oldValue
        end
    end

    table.clear(noclipParts)
end

local function applyNoclipPart(part)
    if not Settings.Noclip then return end
    if not part:IsA("BasePart") then return end

    if noclipParts[part] == nil then
        noclipParts[part] = part.CanCollide
    end

    part.CanCollide = false
end

local function enableNoclip()
    if not getCharacter() then return end

    restoreNoclip()

    for _,part in ipairs(character:GetDescendants()) do
        applyNoclipPart(part)
    end

    noclipAddedConnection = character.DescendantAdded:Connect(function(part)
        if Settings.Noclip then
            applyNoclipPart(part)
        end
    end)

    noclipConnection = RunService.Stepped:Connect(function()
        if not Settings.Noclip then return end
        if not character or not character.Parent then return end

        for _,part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                applyNoclipPart(part)
            end
        end
    end)
end

local function setNoclip(enabled)
    Settings.Noclip = enabled

    if enabled then
        enableNoclip()
    else
        restoreNoclip()
    end
end

--==================================================
-- FLY
-- Camera direction movement
-- W/A/S/D only
-- NO SPACE / X / CTRL
--==================================================

local function stopFly()
    if flyVelocity then
        flyVelocity:Destroy()
        flyVelocity = nil
    end

    if flyAttachment then
        flyAttachment:Destroy()
        flyAttachment = nil
    end

    if humanoid then
        humanoid.PlatformStand = oldPlatformStand or false

        if oldAutoRotate ~= nil then
            humanoid.AutoRotate = oldAutoRotate
        end

        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end

    oldAutoRotate = nil
    oldPlatformStand = nil
end

local function startFly()
    if not getCharacter() then return end

    stopFly()

    oldAutoRotate = humanoid.AutoRotate
    oldPlatformStand = humanoid.PlatformStand

    humanoid.AutoRotate = false
    humanoid.PlatformStand = true

    flyAttachment = Instance.new("Attachment")
    flyAttachment.Name = "TRU_FlyAttachment"
    flyAttachment.Parent = root

    flyVelocity = Instance.new("LinearVelocity")
    flyVelocity.Name = "TRU_FlyVelocity"
    flyVelocity.Attachment0 = flyAttachment
    flyVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
    flyVelocity.VelocityConstraintMode =
        Enum.VelocityConstraintMode.Vector
    flyVelocity.MaxForce = 100000
    flyVelocity.VectorVelocity = Vector3.zero
    flyVelocity.Parent = root
end

local function setFly(enabled)
    Settings.Fly = enabled

    if enabled then
        startFly()
    else
        stopFly()
    end
end

--==================================================
-- INPUT CONTROL
--==================================================

track(UIS.InputBegan:Connect(function(input,processed)
    if input.KeyCode == Enum.KeyCode.RightControl then
        main.Visible = not main.Visible
        miniButton.Visible = not main.Visible
        return
    end

    if processed then return end

    if input.UserInputType == Enum.UserInputType.Keyboard then
        heldKeys[input.KeyCode] = true
    end
end))

track(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        heldKeys[input.KeyCode] = nil
    end
end))

--==================================================
-- FLY UPDATE
--==================================================

track(RunService.Heartbeat:Connect(function()
    if not Settings.Fly then return end
    if not root or not root.Parent then return end
    if not flyVelocity or not flyVelocity.Parent then return end

    local camera = workspace.CurrentCamera
    if not camera then return end

    local direction = Vector3.zero

    local look = camera.CFrame.LookVector
    local right = camera.CFrame.RightVector

    if heldKeys[Enum.KeyCode.W] then
        direction += look
    end

    if heldKeys[Enum.KeyCode.S] then
        direction -= look
    end

    if heldKeys[Enum.KeyCode.D] then
        direction += right
    end

    if heldKeys[Enum.KeyCode.A] then
        direction -= right
    end

    if direction.Magnitude > 1 then
        direction = direction.Unit
    end

    flyVelocity.VectorVelocity = direction * Settings.FlySpeed
end))

--==================================================
-- AIR WALK
--==================================================

local function stopAirWalk()
    if airPlatform then
        airPlatform:Destroy()
        airPlatform = nil
    end

    airHeight = nil
end

local function startAirWalk()
    if not getCharacter() then return end

    stopAirWalk()

    local bottomOffset = humanoid.HipHeight + root.Size.Y/2
    local platformTop = root.Position.Y-bottomOffset-0.12

    airHeight = platformTop-0.5

    airPlatform = Instance.new("Part")
    airPlatform.Name = "TRU_AirWalkPlatform"
    airPlatform.Size = Vector3.new(8,1,8)
    airPlatform.Anchored = true
    airPlatform.CanCollide = true
    airPlatform.CanTouch = false
    airPlatform.CanQuery = false
    airPlatform.Transparency = 0.35
    airPlatform.Color = Color3.fromRGB(255,65,65)
    airPlatform.Material = Enum.Material.ForceField

    airPlatform.Position = Vector3.new(
        root.Position.X,
        airHeight,
        root.Position.Z
    )

    airPlatform.Parent = workspace
end

local function setAirWalk(enabled)
    Settings.AirWalk = enabled

    if enabled then
        startAirWalk()
    else
        stopAirWalk()
    end
end

track(RunService.Heartbeat:Connect(function()
    if not Settings.AirWalk then return end
    if not airPlatform or not airPlatform.Parent then return end
    if not root or not root.Parent then return end

    airPlatform.Position = Vector3.new(
        root.Position.X,
        airHeight,
        root.Position.Z
    )
end))

--==================================================
-- MOVEMENT PAGE
--==================================================

local movement = pageObjects.Movement

createToggle(movement,"Fly","Fly",setFly)

local speedButton

speedButton = createButton(
    movement,
    "Fly Speed: 55",
    function()
        Settings.FlySpeed += 10

        if Settings.FlySpeed > 105 then
            Settings.FlySpeed = 25
        end

        speedButton.Text = "Fly Speed: "..Settings.FlySpeed
    end
)

createToggle(movement,"Noclip","Noclip",setNoclip)
createToggle(movement,"Air Walk","AirWalk",setAirWalk)
createToggle(movement,"Infinite Jump","InfiniteJump")


--==================================================
-- ESP
--==================================================

local function removeESP(target)
    local objects = espObjects[target]
    if not objects then return end

    if objects.highlight then
        objects.highlight:Destroy()
    end

    if objects.billboard then
        objects.billboard:Destroy()
    end

    espObjects[target] = nil
end

local function setupESP(target)
    if target == player or not Settings.ESP then return end
    if not target.Character then return end

    removeESP(target)

    local targetCharacter = target.Character
    local head = targetCharacter:FindFirstChild("Head")

    if not head then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "TRU_ESP"
    highlight.Adornee = targetCharacter
    highlight.FillColor = Settings.ESPColor
    highlight.OutlineColor = Settings.ESPColor
    highlight.FillTransparency = 0.75
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = targetCharacter

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "TRU_ESP_Name"
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(150,28)
    billboard.StudsOffset = Vector3.new(0,2.5,0)
    billboard.AlwaysOnTop = true
    billboard.Parent = playerGui

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1,1)
    label.BackgroundTransparency = 1
    label.Text = target.DisplayName
    label.TextColor3 = Settings.ESPColor
    label.TextStrokeTransparency = 0.2
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.Parent = billboard

    espObjects[target] = {
        highlight = highlight,
        billboard = billboard,
        label = label
    }
end

local function updateESP()
    for _,objects in pairs(espObjects) do
        if objects.highlight then
            objects.highlight.FillColor = Settings.ESPColor
            objects.highlight.OutlineColor = Settings.ESPColor
        end

        if objects.label then
            objects.label.TextColor3 = Settings.ESPColor
        end
    end
end

local function setESP(enabled)
    Settings.ESP = enabled

    if enabled then
        for _,target in ipairs(Players:GetPlayers()) do
            setupESP(target)
        end
    else
        for target in pairs(espObjects) do
            removeESP(target)
        end
    end
end

local function watchPlayer(target)
    if target == player then return end

    if playerConnections[target] then
        playerConnections[target]:Disconnect()
    end

    playerConnections[target] =
        target.CharacterAdded:Connect(function()
            task.wait(0.5)

            if Settings.ESP then
                setupESP(target)
            end
        end)

    if Settings.ESP then
        task.defer(setupESP,target)
    end
end

for _,target in ipairs(Players:GetPlayers()) do
    watchPlayer(target)
end

track(Players.PlayerAdded:Connect(watchPlayer))

track(Players.PlayerRemoving:Connect(function(target)
    removeESP(target)

    if playerConnections[target] then
        playerConnections[target]:Disconnect()
        playerConnections[target] = nil
    end
end))

--==================================================
-- ESP PAGE
--==================================================

local espPage = pageObjects.ESP

createToggle(espPage,"ESP","ESP",setESP)

local espColorButton

espColorButton = createButton(
    espPage,
    "ESP Color: Red",
    function()
        if Settings.ESPColor == Color3.fromRGB(255,60,60) then
            Settings.ESPColor = Color3.fromRGB(60,170,255)
            espColorButton.Text = "ESP Color: Blue"

        elseif Settings.ESPColor == Color3.fromRGB(60,170,255) then
            Settings.ESPColor = Color3.fromRGB(80,255,120)
            espColorButton.Text = "ESP Color: Green"

        else
            Settings.ESPColor = Color3.fromRGB(255,60,60)
            espColorButton.Text = "ESP Color: Red"
        end

        updateESP()
    end
)

--==================================================
-- CROSSHAIR
--==================================================

local crossGui = Instance.new("ScreenGui")
crossGui.Name = "TRU_Crosshair"
crossGui.IgnoreGuiInset = true
crossGui.ResetOnSpawn = false
crossGui.DisplayOrder = 10
crossGui.Parent = playerGui

local crossContainer = Instance.new("Frame")
crossContainer.Size = UDim2.fromOffset(1,1)
crossContainer.Position = UDim2.fromScale(0.5,0.5)
crossContainer.AnchorPoint = Vector2.new(0.5,0.5)
crossContainer.BackgroundTransparency = 1
crossContainer.Parent = crossGui

local crossLines = {}

for i = 1,4 do
    local line = Instance.new("Frame")
    line.BorderSizePixel = 0
    line.BackgroundColor3 = Settings.CrosshairColor
    line.Parent = crossContainer

    crossLines[i] = line
end

local function updateCrosshair()
    local s = Settings.CrosshairSize
    local color = Settings.CrosshairColor

    for _,line in ipairs(crossLines) do
        line.BackgroundColor3 = color
    end

    if Settings.CrosshairStyle == 1 then
        crossLines[1].Position = UDim2.fromOffset(-1,-s-3)
        crossLines[1].Size = UDim2.fromOffset(2,s)

        crossLines[2].Position = UDim2.fromOffset(-1,3)
        crossLines[2].Size = UDim2.fromOffset(2,s)

        crossLines[3].Position = UDim2.fromOffset(-s-3,-1)
        crossLines[3].Size = UDim2.fromOffset(s,2)

        crossLines[4].Position = UDim2.fromOffset(3,-1)
        crossLines[4].Size = UDim2.fromOffset(s,2)

    else
        local positions = {
            UDim2.fromOffset(-s,-s),
            UDim2.fromOffset(s,-s),
            UDim2.fromOffset(-s,s),
            UDim2.fromOffset(s,s)
        }

        for i,line in ipairs(crossLines) do
            line.Size = UDim2.fromOffset(2,2)
            line.Position = positions[i]
        end
    end

    crossGui.Enabled = Settings.Crosshair
end

updateCrosshair()

--==================================================
-- CROSSHAIR PAGE
--==================================================

local crossPage = pageObjects.Crosshair

createToggle(
    crossPage,
    "Crosshair",
    "Crosshair",
    function()
        updateCrosshair()
    end
)

local sizeButton

sizeButton = createButton(
    crossPage,
    "Crosshair Size: 12",
    function()
        Settings.CrosshairSize += 2

        if Settings.CrosshairSize > 24 then
            Settings.CrosshairSize = 6
        end

        sizeButton.Text =
            "Crosshair Size: "..Settings.CrosshairSize

        updateCrosshair()
    end
)

local styleButton

styleButton = createButton(
    crossPage,
    "Crosshair Style: Cross",
    function()
        Settings.CrosshairStyle += 1

        if Settings.CrosshairStyle > 2 then
            Settings.CrosshairStyle = 1
        end

        styleButton.Text =
            Settings.CrosshairStyle == 1
            and "Crosshair Style: Cross"
            or "Crosshair Style: Square"

        updateCrosshair()
    end
)

local colorButton

colorButton = createButton(
    crossPage,
    "Crosshair Color: Red",
    function()
        if Settings.CrosshairColor == Color3.fromRGB(255,60,60) then
            Settings.CrosshairColor = Color3.fromRGB(60,170,255)
            colorButton.Text = "Crosshair Color: Blue"

        elseif Settings.CrosshairColor == Color3.fromRGB(60,170,255) then
            Settings.CrosshairColor = Color3.fromRGB(80,255,120)
            colorButton.Text = "Crosshair Color: Green"

        else
            Settings.CrosshairColor = Color3.fromRGB(255,60,60)
            colorButton.Text = "Crosshair Color: Red"
        end

        updateCrosshair()
    end
)

--==================================================
-- INFINITE JUMP
--==================================================

local jumpTimer = 0

track(RunService.Heartbeat:Connect(function(deltaTime)
    if not Settings.InfiniteJump then return end

    if not heldKeys[Enum.KeyCode.Space] then
        jumpTimer = 0
        return
    end

    if not humanoid or humanoid.Health <= 0 then
        return
    end

    jumpTimer += deltaTime

    if jumpTimer >= 0.15 then
        jumpTimer = 0
        humanoid.Jump = true
        humanoid:ChangeState(
            Enum.HumanoidStateType.Jumping
        )
    end
end))

--==================================================
-- CHARACTER RESPAWN
--==================================================

local function onCharacterAdded(newCharacter)
    stopFly()
    stopAirWalk()
    restoreNoclip()

    character = newCharacter
    humanoid = nil
    root = nil

    humanoid = newCharacter:WaitForChild("Humanoid",10)
    root = newCharacter:WaitForChild("HumanoidRootPart",10)

    if not humanoid or not root then
        return
    end

    task.wait(0.2)

    if Settings.Noclip then
        enableNoclip()
    end

    if Settings.AirWalk then
        startAirWalk()
    end

    if Settings.Fly then
        startFly()
    end
end

track(player.CharacterAdded:Connect(onCharacterAdded))

if player.Character then
    task.spawn(onCharacterAdded,player.Character)
end

--==================================================
-- AIM PAGE | MODERATION DETECTION / SPECTATE
-- Finds player characters and NPC humanoid models in the
-- screen-center FOV. Spectate follows the selected Humanoid;
-- it does not redirect weapon fire or automate shooting.
--==================================================

local aimPage = pageObjects.Aim

local AimSettings = {
    CircleEnabled = true,
    DetectionEnabled = true,
    SpectateEnabled = false,
    FOVRadius = 150,
    TargetPart = "Head"
}

local AimTarget = nil
local AimTargetHumanoid = nil
local AimTargetName = nil
local AimScanAccumulator = 0
local aimOriginalCameraSubject = nil

-- Separate overlay so the FOV circle remains centered on the screen
-- even when the main TRU HUB window is minimized.
local aimOverlay = Instance.new("ScreenGui")
aimOverlay.Name = "TRU_AimOverlay"
aimOverlay.IgnoreGuiInset = true
aimOverlay.ResetOnSpawn = false
aimOverlay.DisplayOrder = 9
aimOverlay.Parent = playerGui

local aimCircle = Instance.new("Frame")
aimCircle.Name = "FOVCircle"
aimCircle.AnchorPoint = Vector2.new(0.5, 0.5)
aimCircle.Position = UDim2.fromScale(0.5, 0.5)
aimCircle.Size = UDim2.fromOffset(AimSettings.FOVRadius * 2, AimSettings.FOVRadius * 2)
aimCircle.BackgroundTransparency = 1
aimCircle.BorderSizePixel = 0
aimCircle.Visible = AimSettings.CircleEnabled
 aimCircle.Parent = aimOverlay

local aimCircleCorner = Instance.new("UICorner")
aimCircleCorner.CornerRadius = UDim.new(1, 0)
aimCircleCorner.Parent = aimCircle

local aimCircleStroke = Instance.new("UIStroke")
aimCircleStroke.Color = Theme.Accent
 aimCircleStroke.Thickness = 1.5
 aimCircleStroke.Transparency = 0.1
 aimCircleStroke.Parent = aimCircle

local aimStatus = Instance.new("TextLabel")
aimStatus.Name = "AimStatus"
aimStatus.Size = UDim2.new(1, 0, 0, 28)
aimStatus.BackgroundTransparency = 1
aimStatus.Text = "Target: None"
aimStatus.TextColor3 = Theme.Text
aimStatus.Font = Enum.Font.Gotham
 aimStatus.TextSize = 12
 aimStatus.TextXAlignment = Enum.TextXAlignment.Left
 aimStatus.Parent = aimPage

local function updateAimCircle()
    aimCircle.Visible = AimSettings.CircleEnabled
    aimCircle.Size = UDim2.fromOffset(AimSettings.FOVRadius * 2, AimSettings.FOVRadius * 2)
    aimCircleStroke.Color = Theme.Accent
end

local function restoreAimCamera()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local ownCharacter = player.Character
    local ownHumanoid = ownCharacter and ownCharacter:FindFirstChildOfClass("Humanoid")
    camera.CameraType = Enum.CameraType.Custom
    camera.CameraSubject = ownHumanoid or aimOriginalCameraSubject
    aimOriginalCameraSubject = nil
end

local function aimButton(text, callback)
    return createButton(aimPage, text, callback)
end

local aimCircleButton
 aimCircleButton = aimButton("FOV Circle: ON", function()
    AimSettings.CircleEnabled = not AimSettings.CircleEnabled
    aimCircleButton.Text = "FOV Circle: " .. (AimSettings.CircleEnabled and "ON" or "OFF")
    updateAimCircle()
end)

local aimDetectionButton
 aimDetectionButton = aimButton("Detection: ON", function()
    AimSettings.DetectionEnabled = not AimSettings.DetectionEnabled
    aimDetectionButton.Text = "Detection: " .. (AimSettings.DetectionEnabled and "ON" or "OFF")

    if not AimSettings.DetectionEnabled then
        AimTarget = nil
        AimTargetHumanoid = nil
        AimTargetName = nil
        aimStatus.Text = "Target: None"
        if AimSettings.SpectateEnabled then
            restoreAimCamera()
        end
    end
end)

local aimSizeButton
 aimSizeButton = aimButton("FOV Radius: 150", function()
    AimSettings.FOVRadius += 25
    if AimSettings.FOVRadius > 400 then
        AimSettings.FOVRadius = 50
    end
    aimSizeButton.Text = "FOV Radius: " .. AimSettings.FOVRadius
    updateAimCircle()
end)

local aimPartButton
 aimPartButton = aimButton("Target Part: Head", function()
    AimSettings.TargetPart = AimSettings.TargetPart == "Head" and "HumanoidRootPart" or "Head"
    aimPartButton.Text = AimSettings.TargetPart == "Head" and "Target Part: Head" or "Target Part: Body"
end)

local aimSpectateButton
 aimSpectateButton = aimButton("Camera Spectate: OFF", function()
    AimSettings.SpectateEnabled = not AimSettings.SpectateEnabled
    aimSpectateButton.Text = "Camera Spectate: " .. (AimSettings.SpectateEnabled and "ON" or "OFF")

    if AimSettings.SpectateEnabled then
        local camera = workspace.CurrentCamera
        if camera then
            aimOriginalCameraSubject = camera.CameraSubject
        end
    else
        restoreAimCamera()
    end
end)

local function getAimPart(model)
    if not model then return nil end

    if AimSettings.TargetPart == "Head" then
        return model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
    end

    return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
end

local function collectAimTargets()
    local targets = {}
    local seenModels = {}

    -- Player characters
    for _, targetPlayer in ipairs(Players:GetPlayers()) do
        if targetPlayer ~= player then
            local model = targetPlayer.Character
            if model and not seenModels[model] then
                local targetHumanoid = model:FindFirstChildOfClass("Humanoid")
                local targetRoot = model:FindFirstChild("HumanoidRootPart")
                if targetHumanoid and targetRoot and targetHumanoid.Health > 0 then
                    seenModels[model] = true
                    targets[#targets + 1] = {
                        Model = model,
                        Humanoid = targetHumanoid,
                        Name = targetPlayer.DisplayName .. " (Player)"
                    }
                end
            end
        end
    end

    -- NPCs: any other workspace Model with a living Humanoid and root part
    for _, object in ipairs(workspace:GetDescendants()) do
        if object:IsA("Model") and object ~= player.Character and not seenModels[object]
            and not Players:GetPlayerFromCharacter(object) then
            local targetHumanoid = object:FindFirstChildOfClass("Humanoid")
            local targetRoot = object:FindFirstChild("HumanoidRootPart")
            if targetHumanoid and targetRoot and targetHumanoid.Health > 0 then
                seenModels[object] = true
                targets[#targets + 1] = {
                    Model = object,
                    Humanoid = targetHumanoid,
                    Name = object.Name .. " (NPC)"
                }
            end
        end
    end

    return targets
end

local function findAimTarget()
    local camera = workspace.CurrentCamera
    if not camera then return nil end

    local viewport = camera.ViewportSize
    local screenCenter = Vector2.new(viewport.X / 2, viewport.Y / 2)
    local closestTarget = nil
    local closestDistance = AimSettings.FOVRadius

    for _, candidate in ipairs(collectAimTargets()) do
        local part = getAimPart(candidate.Model)
        if part then
            local screenPosition, onScreen = camera:WorldToViewportPoint(part.Position)
            if onScreen and screenPosition.Z > 0 then
                local distance = (Vector2.new(screenPosition.X, screenPosition.Y) - screenCenter).Magnitude
                if distance <= closestDistance then
                    closestDistance = distance
                    closestTarget = candidate
                end
            end
        end
    end

    return closestTarget
end

track(RunService.Heartbeat:Connect(function(deltaTime)
    AimScanAccumulator += deltaTime
    if AimScanAccumulator < 0.25 then return end
    AimScanAccumulator = 0

    if not AimSettings.DetectionEnabled then return end

    local selected = findAimTarget()
    if selected then
        AimTarget = selected.Model
        AimTargetHumanoid = selected.Humanoid
        AimTargetName = selected.Name
        aimStatus.Text = "Target: " .. selected.Name

        if AimSettings.SpectateEnabled then
            local camera = workspace.CurrentCamera
            if camera and selected.Humanoid.Parent then
                camera.CameraType = Enum.CameraType.Custom
                camera.CameraSubject = selected.Humanoid
            end
        end
    else
        AimTarget = nil
        AimTargetHumanoid = nil
        AimTargetName = nil
        aimStatus.Text = "Target: None"

        if AimSettings.SpectateEnabled then
            restoreAimCamera()
        end
    end
end))

-- Keep the FOV circle in sync with theme changes.
track(RunService.RenderStepped:Connect(function()
    if aimCircleStroke and aimCircleStroke.Parent then
        aimCircleStroke.Color = Theme.Accent
    end
end))

updateAimCircle()

--==================================================
-- INITIAL PAGE
--==================================================

pageObjects.Movement.Visible = true

--==================================================
-- CLEANUP
--==================================================

gui.Destroying:Connect(function()
    Settings.Fly = false
    Settings.AirWalk = false
    Settings.Noclip = false
    Settings.ESP = false

    stopFly()
    stopAirWalk()
    restoreNoclip()

    for target in pairs(espObjects) do
        removeESP(target)
    end

    for _,connection in ipairs(connections) do
        connection:Disconnect()
    end

    AimSettings.SpectateEnabled = false
    restoreAimCamera()

    if aimOverlay then
        aimOverlay:Destroy()
    end

    if crossGui then
        crossGui:Destroy()
    end
end)
