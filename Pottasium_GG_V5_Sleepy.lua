--[[
    POTTASIUM.GG V5 PREMIUM - Sleepy style
    Roblox Studio LocalScript
    Place in StarterPlayer > StarterPlayerScripts.

    - Compact mobile-friendly window (auto-scales to small screens)
    - Floating "P" button opens/closes the hub (drag it anywhere)
    - Desktop: press RightShift to open/close
    - Game-specific functionality connects through FeatureHandlers.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Theme
local C = {
    Window   = Color3.fromRGB(12, 12, 15),
    Panel    = Color3.fromRGB(17, 17, 21),
    Box      = Color3.fromRGB(20, 20, 25),
    Row      = Color3.fromRGB(26, 26, 32),
    Selected = Color3.fromRGB(28, 28, 34),
    Stroke   = Color3.fromRGB(46, 46, 56),
    Accent   = Color3.fromRGB(0, 165, 255),
    Text     = Color3.fromRGB(230, 230, 236),
    Dim      = Color3.fromRGB(115, 115, 128),
    Off      = Color3.fromRGB(40, 40, 48),
}

-- Sidebar layout (ordered). Every original category is here.
local Sections = {
    { "game", {
        "Combat Training", "Player Visuals", "Rage & Combat Lab",
        "Movement", "Match Tools", "World & Lighting",
    }},
    { "hubs", {
        "Sleepy Hub", "Axis Hub", "Matcha Hub", "Mobile Hub",
    }},
    { "settings", {
        "Utilities", "Lua Studio", "Audio Studio",
        "AI Assistant", "Extra Features",
    }},
}

local Features = {
    ["Combat Training"] = {
        "Aim Trainer", "Target Dummy", "FOV Display",
        "Aim Smoothness", "Target Selection", "Reaction Trainer",
        "Hitbox Visualizer", "Damage Display", "Shooting Practice",
        "Training Statistics"
    },
    ["Player Visuals"] = {
        "Player Names", "Team Indicators", "Distance Display",
        "Health Display", "Character Outlines", "Bounding Boxes",
        "Player Count", "Team Colors", "Local Crosshair",
        "Visual Debugger"
    },
    ["Rage & Combat Lab"] = {
        "Combat Simulator", "Dummy Targeting", "Recoil Trainer",
        "Fire Rate Display", "Weapon Statistics", "Hit Registration Test",
        "Damage Simulator", "Combat Analytics", "Training Mode",
        "Combat Notifications"
    },
    ["Movement"] = {
        "Walk Speed Display", "Jump Statistics", "Movement Trainer",
        "Sprint Toggle", "Movement Timer", "Velocity Display",
        "Landing Effects", "Jump Counter", "Movement Analytics",
        "Parkour Practice"
    },
    ["Sleepy Hub"] = {
        "Sleepy Theme", "Sleepy Notifications", "Night Mode",
        "Soft Animations", "Minimal Interface", "Sleepy Colors",
        "Relaxed Crosshair", "Ambient UI", "Compact Display",
        "Sleepy Preset"
    },
    ["Axis Hub"] = {
        "Axis Theme", "Axis Dashboard", "Axis Statistics",
        "Axis Notifications", "Axis Color Preset", "Axis Layout",
        "Axis Performance", "Axis Visualizer", "Axis Compact Mode",
        "Axis Configuration"
    },
    ["Matcha Hub"] = {
        "Matcha Theme", "Matcha Colors", "Matcha Dashboard",
        "Matcha Notifications", "Matcha Animations", "Matcha Layout",
        "Matcha Crosshair", "Matcha Statistics", "Matcha Preset",
        "Matcha Compact Mode"
    },
    ["World & Lighting"] = {
        "Clock Display", "Lighting Information", "Atmosphere Display",
        "Brightness Display", "World Information", "Weather Display",
        "Environment Debugger", "Color Preview", "Time Information",
        "World Statistics"
    },
    ["Utilities"] = {
        "FPS Display", "Session Timer", "Clock",
        "Coordinate Display", "Ping Display", "UI Scale",
        "Quick Notifications", "Reset Interface", "Help Panel",
        "Debug Console"
    },
    ["Lua Studio"] = {
        "Code Viewer", "Syntax Reference", "Lua Notes",
        "Function Library", "Code Formatter Helper", "Error Notes",
        "Script Information", "Variable Inspector", "API Reference",
        "Developer Mode"
    },
    ["Audio Studio"] = {
        "Music Interface", "Volume Display", "Audio Visualizer",
        "Sound Notifications", "Mute Interface Sounds", "Audio Settings",
        "Sound Test", "Music Information", "Audio Preset",
        "Audio Debugger"
    },
    ["Mobile Hub"] = {
        "Mobile Layout", "Touch Controls", "Large Buttons",
        "Mobile Notifications", "Touch Indicator", "Compact Sidebar",
        "Mobile Scaling", "Portrait Layout", "Landscape Layout",
        "Mobile Preset"
    },
    ["AI Assistant"] = {
        "Assistant Panel", "Help Assistant", "Code Tips",
        "Lua Help", "Debugging Guide", "Feature Guide",
        "Project Notes", "Quick Commands", "Developer Tips",
        "AI Settings"
    },
    ["Match Tools"] = {
        "Match Timer", "Match Statistics", "Round Counter",
        "Team Information", "Score Display", "Match Notifications",
        "Session Statistics", "Practice Timer", "Round History",
        "Match Dashboard"
    },
    ["Extra Features"] = {
        "Custom Theme", "Custom Accent", "Window Transparency",
        "Draggable Interface", "Show Watermark", "Hide Interface",
        "Interface Animation", "Configuration Preview",
        "Feature Counter", "About Pottasium"
    }
}

-- Feature state
local FeatureStates = {}
for _, items in pairs(Features) do
    for _, name in ipairs(items) do
        FeatureStates[name] = false
    end
end

-- Connect your own game-specific implementations here.
-- Example:
-- FeatureHandlers["Sprint Toggle"] = function(enabled)
--     print("Sprint:", enabled)
-- end
local FeatureHandlers = {}

-- Helpers
local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function label(parent, text, size, color, font, xAlign)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextSize = size
    l.TextColor3 = color
    l.Font = font or Enum.Font.Gotham
    l.TextXAlignment = xAlign or Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

-- Root GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PottasiumGG_V5"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 100
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

-- Main window (small for mobile)
local WIDTH, HEIGHT = 400, 250

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(WIDTH, HEIGHT)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.fromScale(0.5, 0.5)
Main.BackgroundColor3 = C.Window
Main.BorderSizePixel = 0
Main.Parent = ScreenGui
corner(Main, 6)
stroke(Main, C.Stroke, 1.5, 0.15)

-- Auto-shrink on small screens
local Scale = Instance.new("UIScale")
Scale.Parent = Main

local function applyScale()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    Scale.Scale = math.clamp(math.min(vp.X * 0.92 / WIDTH, vp.Y * 0.85 / HEIGHT), 0.5, 1)
end
applyScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale)
end

-- Header
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 28)
Header.BackgroundTransparency = 1
Header.Parent = Main

local Title = label(Header, "", 14, C.Text, Enum.Font.GothamBold)
Title.RichText = true
Title.Text = 'pottasium<font color="rgb(0,165,255)">.gg</font>'
Title.Size = UDim2.new(0, 140, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)

local Version = label(Header, "v5 premium", 9, C.Dim, Enum.Font.Gotham, Enum.TextXAlignment.Right)
Version.Size = UDim2.new(0, 80, 1, 0)
Version.Position = UDim2.new(1, -118, 0, 0)

local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(22, 18)
Close.Position = UDim2.new(1, -30, 0.5, -9)
Close.BackgroundColor3 = C.Row
Close.BorderSizePixel = 0
Close.Text = "x"
Close.TextColor3 = C.Dim
Close.TextSize = 12
Close.Font = Enum.Font.GothamBold
Close.AutoButtonColor = false
Close.Parent = Header
corner(Close, 4)

-- Sidebar
local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 108, 1, -54)
Sidebar.Position = UDim2.new(0, 8, 0, 30)
Sidebar.BackgroundColor3 = C.Panel
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.ScrollBarImageColor3 = C.Accent
Sidebar.CanvasSize = UDim2.new()
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.ScrollingDirection = Enum.ScrollingDirection.Y
Sidebar.Parent = Main
corner(Sidebar, 5)
stroke(Sidebar, C.Stroke, 1, 0.5)

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0, 2)
SideLayout.SortOrder = Enum.SortOrder.LayoutOrder
SideLayout.Parent = Sidebar

local SidePad = Instance.new("UIPadding")
SidePad.PaddingTop = UDim.new(0, 5)
SidePad.PaddingBottom = UDim.new(0, 5)
SidePad.PaddingLeft = UDim.new(0, 5)
SidePad.PaddingRight = UDim.new(0, 5)
SidePad.Parent = Sidebar

-- Content
local Content = Instance.new("ScrollingFrame")
Content.Name = "Content"
Content.Size = UDim2.new(1, -132, 1, -54)
Content.Position = UDim2.new(0, 124, 0, 30)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 2
Content.ScrollBarImageColor3 = C.Accent
Content.CanvasSize = UDim2.new()
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.ScrollingDirection = Enum.ScrollingDirection.Y
Content.Parent = Main

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 6)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Parent = Content

local ContentPad = Instance.new("UIPadding")
ContentPad.PaddingRight = UDim.new(0, 6)
ContentPad.PaddingBottom = UDim.new(0, 4)
ContentPad.Parent = Content

-- Footer
local Status = label(Main, "ready", 9, C.Dim)
Status.Name = "Status"
Status.Size = UDim2.new(0.6, 0, 0, 16)
Status.Position = UDim2.new(0, 10, 1, -19)

local Credit = label(Main, "", 9, C.Dim, Enum.Font.Gotham, Enum.TextXAlignment.Right)
Credit.RichText = true
Credit.Text = 'pottasium<font color="rgb(0,165,255)">.gg</font>'
Credit.Size = UDim2.new(0.35, 0, 0, 16)
Credit.Position = UDim2.new(0.65, -10, 1, -19)

-- Feature rows
local function createToggleRow(parent, name, order)
    local Row = Instance.new("Frame")
    Row.Name = name
    Row.Size = UDim2.new(1, 0, 0, 24)
    Row.BackgroundTransparency = 1
    Row.LayoutOrder = order
    Row.Parent = parent

    local Label = label(Row, name, 11, C.Text)
    Label.Size = UDim2.new(1, -44, 1, 0)
    Label.Position = UDim2.new(0, 8, 0, 0)
    Label.TextTruncate = Enum.TextTruncate.AtEnd

    local Track = Instance.new("TextButton")
    Track.Size = UDim2.fromOffset(30, 14)
    Track.Position = UDim2.new(1, -36, 0.5, -7)
    Track.BackgroundColor3 = C.Off
    Track.BorderSizePixel = 0
    Track.Text = ""
    Track.AutoButtonColor = false
    Track.Parent = Row
    corner(Track, 7)

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.fromOffset(10, 10)
    Knob.Position = UDim2.new(0, 2, 0.5, -5)
    Knob.BackgroundColor3 = C.Dim
    Knob.BorderSizePixel = 0
    Knob.Parent = Track
    corner(Knob, 5)

    local info = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    local function refresh(animate)
        local on = FeatureStates[name]
        local goal = {
            Position = on and UDim2.new(1, -12, 0.5, -5) or UDim2.new(0, 2, 0.5, -5),
            BackgroundColor3 = on and Color3.new(1, 1, 1) or C.Dim,
        }
        local trackGoal = { BackgroundColor3 = on and C.Accent or C.Off }
        if animate then
            TweenService:Create(Knob, info, goal):Play()
            TweenService:Create(Track, info, trackGoal):Play()
        else
            Knob.Position = goal.Position
            Knob.BackgroundColor3 = goal.BackgroundColor3
            Track.BackgroundColor3 = trackGoal.BackgroundColor3
        end
    end

    refresh(false)

    Track.MouseButton1Click:Connect(function()
        FeatureStates[name] = not FeatureStates[name]
        refresh(true)

        local enabled = FeatureStates[name]
        local handler = FeatureHandlers[name]

        if handler then
            local success, err = pcall(handler, enabled)
            if not success then
                warn("[POTTASIUM] Feature error:", name, err)
                Status.Text = "error: " .. name:lower()
                return
            end
        end

        Status.Text = name:lower() .. (enabled and " enabled" or " disabled")
    end)
end

local function clearContent()
    for _, child in ipairs(Content:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
end

local CurrentCategory
local SideButtons = {}

local function setSelected(category)
    for cat, btn in pairs(SideButtons) do
        local selected = (cat == category)
        btn.Button.BackgroundTransparency = selected and 0 or 1
        btn.Button.TextColor3 = selected and C.Text or C.Dim
        btn.Bar.Visible = selected
    end
end

local function showCategory(category)
    CurrentCategory = category
    clearContent()
    setSelected(category)
    Content.CanvasPosition = Vector2.new(0, 0)

    local Box = Instance.new("Frame")
    Box.Name = "Box"
    Box.Size = UDim2.new(1, 0, 0, 0)
    Box.AutomaticSize = Enum.AutomaticSize.Y
    Box.BackgroundColor3 = C.Box
    Box.BorderSizePixel = 0
    Box.Parent = Content
    corner(Box, 5)
    stroke(Box, C.Stroke, 1, 0.5)

    local BoxLayout = Instance.new("UIListLayout")
    BoxLayout.Padding = UDim.new(0, 1)
    BoxLayout.SortOrder = Enum.SortOrder.LayoutOrder
    BoxLayout.Parent = Box

    local BoxPad = Instance.new("UIPadding")
    BoxPad.PaddingTop = UDim.new(0, 4)
    BoxPad.PaddingBottom = UDim.new(0, 5)
    BoxPad.PaddingLeft = UDim.new(0, 4)
    BoxPad.PaddingRight = UDim.new(0, 4)
    BoxPad.Parent = Box

    local Head = Instance.new("Frame")
    Head.Size = UDim2.new(1, 0, 0, 22)
    Head.BackgroundTransparency = 1
    Head.LayoutOrder = 0
    Head.Parent = Box

    local Dot = Instance.new("Frame")
    Dot.Size = UDim2.fromOffset(3, 12)
    Dot.Position = UDim2.new(0, 4, 0.5, -6)
    Dot.BackgroundColor3 = C.Accent
    Dot.BorderSizePixel = 0
    Dot.Parent = Head
    corner(Dot, 2)

    local HeadText = label(Head, category:lower(), 11, C.Text, Enum.Font.GothamBold)
    HeadText.Size = UDim2.new(1, -16, 1, 0)
    HeadText.Position = UDim2.new(0, 14, 0, 0)

    local Divider = Instance.new("Frame")
    Divider.Size = UDim2.new(1, 0, 0, 1)
    Divider.BackgroundColor3 = C.Stroke
    Divider.BackgroundTransparency = 0.5
    Divider.BorderSizePixel = 0
    Divider.LayoutOrder = 1
    Divider.Parent = Box

    for i, name in ipairs(Features[category]) do
        createToggleRow(Box, name, i + 1)
    end
end

-- Sidebar buttons
do
    local order = 0
    for _, section in ipairs(Sections) do
        order += 1
        local Header = label(Sidebar, section[1], 9, C.Dim, Enum.Font.GothamMedium)
        Header.Size = UDim2.new(1, 0, 0, 16)
        Header.LayoutOrder = order
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 4)
        pad.Parent = Header

        for _, category in ipairs(section[2]) do
            order += 1
            local Button = Instance.new("TextButton")
            Button.Size = UDim2.new(1, 0, 0, 22)
            Button.BackgroundColor3 = C.Selected
            Button.BackgroundTransparency = 1
            Button.BorderSizePixel = 0
            Button.Text = category:lower()
            Button.TextColor3 = C.Dim
            Button.TextSize = 10
            Button.Font = Enum.Font.GothamMedium
            Button.TextXAlignment = Enum.TextXAlignment.Left
            Button.AutoButtonColor = false
            Button.LayoutOrder = order
            Button.Parent = Sidebar
            corner(Button, 4)

            local textPad = Instance.new("UIPadding")
            textPad.PaddingLeft = UDim.new(0, 10)
            textPad.Parent = Button

            local Bar = Instance.new("Frame")
            Bar.Size = UDim2.fromOffset(2, 12)
            Bar.Position = UDim2.new(0, -6, 0.5, -6)
            Bar.BackgroundColor3 = C.Accent
            Bar.BorderSizePixel = 0
            Bar.Visible = false
            Bar.Parent = Button
            corner(Bar, 1)

            SideButtons[category] = { Button = Button, Bar = Bar }

            Button.MouseButton1Click:Connect(function()
                showCategory(category)
            end)
        end
    end
end

-- Dragging helper (mouse + touch)
local function makeDraggable(handle, target, onTap)
    local dragging = false
    local moved = false
    local dragStart, startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = target.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - dragStart
            if delta.Magnitude > 4 then
                moved = true
            end
            if moved then
                target.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            dragging = false
            if not moved and onTap then
                onTap()
            end
        end
    end)
end

makeDraggable(Header, Main)

-- Open / close button
local OpenButton = Instance.new("TextButton")
OpenButton.Name = "OpenButton"
OpenButton.Size = UDim2.fromOffset(38, 38)
OpenButton.Position = UDim2.new(0, 12, 0.5, -19)
OpenButton.BackgroundColor3 = C.Window
OpenButton.BorderSizePixel = 0
OpenButton.Text = "P"
OpenButton.TextColor3 = C.Accent
OpenButton.TextSize = 18
OpenButton.Font = Enum.Font.GothamBold
OpenButton.AutoButtonColor = false
OpenButton.ZIndex = 10
OpenButton.Parent = ScreenGui
corner(OpenButton, 19)
stroke(OpenButton, C.Accent, 1.5, 0.2)

local function setOpen(open)
    Main.Visible = open
    OpenButton.TextColor3 = open and C.Text or C.Accent
end

local function toggleOpen()
    setOpen(not Main.Visible)
end

makeDraggable(OpenButton, OpenButton, toggleOpen)
Close.MouseButton1Click:Connect(function()
    setOpen(false)
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        toggleOpen()
    end
end)

showCategory("Combat Training")
setOpen(true)

print("[POTTASIUM.GG] V5 PREMIUM (sleepy style) loaded.")
