--[[
    ZAYRO UI
    Executor-ready interface library for Zayro Hub.
    Dark graphite surfaces, crimson accents, refined spacing and motion.
    No game automation is included.
]]

local Zayro = {}
Zayro.__index = Zayro

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local NotificationQueue = {}
local C = {
    Base = Color3.fromRGB(10, 11, 15),
    Sidebar = Color3.fromRGB(14, 15, 20),
    Panel = Color3.fromRGB(19, 20, 27),
    Card = Color3.fromRGB(23, 24, 32),
    Raised = Color3.fromRGB(29, 30, 40),
    Hover = Color3.fromRGB(36, 37, 48),
    Border = Color3.fromRGB(43, 44, 56),
    Text = Color3.fromRGB(245, 245, 248),
    Muted = Color3.fromRGB(133, 136, 151),
    Dim = Color3.fromRGB(83, 86, 101),
    Red = Color3.fromRGB(235, 48, 65),
    RedDark = Color3.fromRGB(91, 25, 37),
    RedSoft = Color3.fromRGB(54, 25, 33),
    White = Color3.fromRGB(255, 255, 255),
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function round(parent, radius)
    return make("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, parent)
end

local function outline(parent, color, transparency)
    return make("UIStroke", {
        Color = color or C.Border,
        Transparency = transparency or 0,
        Thickness = 1,
    }, parent)
end

local function inset(parent, l, r, t, b)
    return make("UIPadding", {
        PaddingLeft = UDim.new(0, l or 0),
        PaddingRight = UDim.new(0, r or 0),
        PaddingTop = UDim.new(0, t or 0),
        PaddingBottom = UDim.new(0, b or 0),
    }, parent)
end

local function gradient(parent, a, b, rotation)
    return make("UIGradient", {
        Color = ColorSequence.new(a, b),
        Rotation = rotation or 0,
    }, parent)
end

local function text(parent, value, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(value or ""),
        TextColor3 = color or C.Text,
        TextSize = size or 12,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, 20),
    }, parent)
end


-- Lightweight Lucide-style line icons rendered with Roblox UI primitives.
-- Use names such as "house", "swords", "waves", or "settings" in CreateTab.
local function createTabIcon(parent, iconName, color)
    local key = string.lower(tostring(iconName or ""))
    local root = make("Frame", {
        Name = "VectorIcon",
        Size = UDim2.fromOffset(24, 24),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
    local parts = {}

    local function line(x, y, w, h, rotation)
        local part = make("Frame", {
            Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(w, h or 2),
            Rotation = rotation or 0,
            BackgroundColor3 = color or C.Muted,
            BorderSizePixel = 0,
        }, root)
        round(part, 2)
        table.insert(parts, part)
        return part
    end

    local function ring(x, y, diameter, thickness)
        local part = make("Frame", {
            Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(diameter, diameter),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, root)
        round(part, diameter)
        local edge = outline(part, color or C.Muted, 0)
        edge.Thickness = thickness or 2
        table.insert(parts, edge)
        return part
    end

    local function rect(x, y, w, h, radius)
        local part = make("Frame", {
            Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(w, h),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, root)
        round(part, radius or 3)
        local edge = outline(part, color or C.Muted, 0)
        edge.Thickness = 2
        table.insert(parts, edge)
        return part
    end

    if key == "house" or key == "home" then
        line(3, 10, 11, 2, -42); line(11, 10, 11, 2, 42)
        line(6, 10, 2, 10); line(16, 10, 2, 10); line(6, 19, 12, 2)
        line(11, 14, 2, 6)
    elseif key == "swords" or key == "sword" then
        line(4, 3, 19, 2, 45); line(2, 5, 7, 2, 45)
        line(13, 17, 7, 2, 45); line(3, 17, 19, 2, -45)
        line(2, 15, 7, 2, -45); line(13, 5, 7, 2, -45)
    elseif key == "waves" or key == "sea" then
        line(2, 6, 10, 2, 0); line(11, 6, 10, 2, 0)
        line(2, 12, 9, 2, 0); line(10, 12, 11, 2, 0)
        line(2, 18, 10, 2, 0); line(11, 18, 10, 2, 0)
    elseif key == "settings" or key == "gear" then
        ring(6, 6, 12, 2); ring(10, 10, 4, 2)
        line(11, 1, 2, 5); line(11, 18, 2, 5)
        line(1, 11, 5, 2); line(18, 11, 5, 2)
        line(4, 4, 5, 2, 45); line(15, 4, 5, 2, -45)
        line(4, 18, 5, 2, -45); line(15, 18, 5, 2, 45)
    elseif key == "compass" then
        ring(2, 2, 20, 2); line(10, 4, 4, 2, 45); line(10, 10, 4, 2, 45)
    elseif key == "shield" then
        line(4, 4, 16, 2); line(4, 4, 2, 10, -0); line(18, 4, 2, 10)
        line(5, 13, 9, 2, 45); line(12, 13, 9, 2, -45)
    elseif key == "anchor" then
        ring(9, 2, 6, 2); line(11, 7, 2, 12); line(4, 11, 16, 2)
        line(4, 12, 2, 6, 35); line(18, 12, 2, 6, -35); line(3, 17, 7, 2, 25); line(14, 17, 7, 2, -25)
    elseif key == "target" then
        ring(2, 2, 20, 2); ring(7, 7, 10, 2); ring(10, 10, 4, 2)
    elseif key == "ship" then
        line(2, 15, 20, 2); line(4, 17, 16, 2, 0)
        line(5, 5, 2, 10); line(7, 5, 10, 2); line(16, 5, 2, 10)
        line(11, 1, 2, 5)
    elseif key == "skull" then
        ring(4, 2, 16, 2); line(7, 15, 10, 2); line(8, 16, 2, 5); line(14, 16, 2, 5)
        ring(7, 8, 3, 2); ring(14, 8, 3, 2)
    elseif key == "crown" then
        line(3, 8, 18, 2); line(4, 10, 2, 9); line(18, 10, 2, 9)
        line(5, 18, 14, 2); line(3, 5, 2, 5, -25); line(11, 2, 2, 7); line(19, 5, 2, 5, 25)
    elseif key == "map" then
        rect(2, 4, 7, 16, 2); rect(9, 4, 7, 16, 2); rect(16, 4, 6, 16, 2)
        line(10, 7, 2, 9, 0); line(17, 8, 2, 7, 0)
    elseif key == "zap" then
        line(12, 1, 2, 10, 20); line(7, 10, 11, 2, 0); line(10, 12, 2, 11, 20)
    elseif key == "backpack" then
        rect(5, 7, 14, 14, 4); line(8, 4, 8, 2); line(8, 4, 8, 2, 0)
        line(8, 12, 8, 2); line(8, 16, 8, 2)
    elseif key == "scroll" then
        rect(5, 3, 14, 18, 3); line(8, 8, 8, 2); line(8, 12, 8, 2); line(8, 16, 5, 2)
    elseif key == "fruit" then
        ring(4, 7, 16, 2); line(11, 3, 2, 5, -15); line(12, 3, 7, 2, -25)
    else
        -- Preserve compatibility with existing emoji or text glyphs.
        root:Destroy()
        local fallback = text(parent, tostring(iconName or "◇"), 15, color or C.Muted, Enum.Font.GothamBold)
        fallback.Size = UDim2.fromOffset(24, 39)
        fallback.TextXAlignment = Enum.TextXAlignment.Center
        return fallback, function(nextColor) fallback.TextColor3 = nextColor end
    end

    local function setColor(nextColor)
        for _, part in ipairs(parts) do
            if part:IsA("UIStroke") then
                part.Color = nextColor
            elseif part:IsA("Frame") then
                part.BackgroundColor3 = nextColor
            end
        end
    end
    return root, setColor
end

local function animate(obj, props, duration)
    TweenService:Create(obj, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end

function Zayro.new(options)
    options = options or {}
    local self = setmetatable({Tabs = {}, ActiveTab = nil, Destroyed = false, SearchItems = {}, ActiveToggles = 0}, Zayro)

    local gui = make("ScreenGui", {
        Name = options.Name or "ZayroUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 90,
    })
    local ok = pcall(function() gui.Parent = CoreGui end)
    if not ok then gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end
    self.Gui = gui
    self.MinimizeImage = options.MinimizeImage or "rbxassetid://74734086016648"

    local main = make("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = options.Size or UDim2.fromOffset(760, 485),
        BackgroundColor3 = C.Base,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    round(main, 12)
    outline(main, Color3.fromRGB(57, 58, 72), 0.12)

    -- Keep the full interface inside smaller mobile screens.
    local camera = workspace.CurrentCamera
    if camera then
        local viewport = camera.ViewportSize
        local fit = math.min((viewport.X - 20) / 760, (viewport.Y - 20) / 485, 1)
        local scale = make("UIScale", {Scale = math.max(0.45, fit)}, main)
        self.WindowScale = scale
        self.BaseScale = scale.Scale
        camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            local size = camera.ViewportSize
            scale.Scale = math.max(0.45, math.min((size.X - 20) / 760, (size.Y - 20) / 485, 1))
            self.BaseScale = scale.Scale
        end)
    end
    self.Main = main

    -- Topbar
    local top = make("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 66),
        BackgroundColor3 = C.Panel,
        BorderSizePixel = 0,
    }, main)
    local topGrad = gradient(top, Color3.fromRGB(27, 22, 30), C.Panel, 0)
    local brandMark = make("Frame", {
        Position = UDim2.fromOffset(20, 17),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = C.Red,
        BorderSizePixel = 0,
    }, top)
    round(brandMark, 10)
    gradient(brandMark, Color3.fromRGB(255, 83, 96), Color3.fromRGB(160, 23, 43), 45)
    local brandGlyph = text(brandMark, "Z", 20, C.White, Enum.Font.GothamBlack)
    brandGlyph.TextXAlignment = Enum.TextXAlignment.Center
    brandGlyph.Size = UDim2.fromScale(1, 1)

    local title = text(top, options.Title or "ZAYRO HUB", 15, C.Text, Enum.Font.GothamBlack)
    title.Position = UDim2.fromOffset(64, 12)
    title.Size = UDim2.new(0, 250, 0, 22)
    local subtitle = text(top, options.Subtitle or "BLOX FRUITS  /  CONTROL CENTER", 9, C.Muted, Enum.Font.GothamMedium)
    subtitle.Position = UDim2.fromOffset(65, 35)
    subtitle.Size = UDim2.new(0, 300, 0, 15)

    local live = make("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -60, 0.5, 0),
        Size = UDim2.fromOffset(104, 27),
        BackgroundColor3 = Color3.fromRGB(22, 35, 30),
        BorderSizePixel = 0,
    }, top)
    round(live, 8)
    local dot = make("Frame", {
        Position = UDim2.fromOffset(10, 10),
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = Color3.fromRGB(83, 220, 145),
        BorderSizePixel = 0,
    }, live)
    round(dot, 8)
    local liveText = text(live, "SYSTEM READY", 8, Color3.fromRGB(151, 224, 181), Enum.Font.GothamBold)
    liveText.Position = UDim2.fromOffset(23, 0)
    liveText.Size = UDim2.new(1, -26, 1, 0)

    local close = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -17, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = Color3.fromRGB(49, 27, 34),
        Text = "×",
        TextColor3 = Color3.fromRGB(255, 135, 145),
        TextSize = 21,
        Font = Enum.Font.Gotham,
        AutoButtonColor = false,
    }, top)
    round(close, 8)
    close.MouseButton1Click:Connect(function()
        self:Destroy()
    end)

    local accentLine = make("Frame", {
        Position = UDim2.new(0, 0, 0, 65),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = C.Red,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
    }, main)
    gradient(accentLine, C.RedDark, C.Red, 0)

    -- Sidebar
    local sidebar = make("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 66),
        Size = UDim2.new(0, 174, 1, -66),
        BackgroundColor3 = C.Sidebar,
        BorderSizePixel = 0,
    }, main)
    self.Sidebar = sidebar
    local navLabel = text(sidebar, "WORKSPACE", 9, C.Dim, Enum.Font.GothamBold)
    navLabel.Position = UDim2.fromOffset(19, 19)
    navLabel.Size = UDim2.new(1, -35, 0, 15)

    local tabList = make("ScrollingFrame", {
        Name = "TabList",
        Position = UDim2.fromOffset(10, 44),
        Size = UDim2.new(1, -20, 1, -98),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = C.Red,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, sidebar)
    make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, tabList)
    self.TabList = tabList

    local footer = make("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 11, 1, -13),
        Size = UDim2.new(1, -22, 0, 38),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
    }, sidebar)
    round(footer, 9)
    outline(footer, C.Border, 0.25)
    local footerDot = make("Frame", {
        Position = UDim2.fromOffset(11, 14),
        Size = UDim2.fromOffset(8, 8),
        BackgroundColor3 = C.Red,
        BorderSizePixel = 0,
    }, footer)
    round(footerDot, 8)
    local footerName = text(footer, "ZAYRO  •  PUBLIC", 8, C.Muted, Enum.Font.GothamBold)
    footerName.Position = UDim2.fromOffset(26, 0)
    footerName.Size = UDim2.new(1, -30, 1, 0)

    -- Main content
    local content = make("Frame", {
        Name = "Content",
        Position = UDim2.new(0, 174, 0, 66),
        Size = UDim2.new(1, -174, 1, -66),
        BackgroundColor3 = C.Base,
        BorderSizePixel = 0,
    }, main)
    self.Content = content

    local pageTitle = text(content, "Overview", 18, C.Text, Enum.Font.GothamBold)
    pageTitle.Position = UDim2.fromOffset(25, 18)
    pageTitle.Size = UDim2.new(1, -50, 0, 27)
    self.PageTitle = pageTitle
    local pageHint = text(content, "Manage your features and settings.", 10, C.Muted, Enum.Font.Gotham)
    pageHint.Position = UDim2.fromOffset(26, 45)
    pageHint.Size = UDim2.new(1, -50, 0, 17)

    local searchBox = make("TextBox", {
        Name = "FunctionSearch",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -25, 0, 17),
        Size = UDim2.fromOffset(175, 29),
        BackgroundColor3 = C.Raised,
        BorderSizePixel = 0,
        Text = "",
        PlaceholderText = "Search functions...",
        PlaceholderColor3 = C.Dim,
        TextColor3 = C.Text,
        TextSize = 9,
        Font = Enum.Font.Gotham,
        ClearTextOnFocus = false,
    }, content)
    round(searchBox, 8)
    outline(searchBox, C.Border, 0.2)
    inset(searchBox, 10, 8, 0, 0)
    searchBox.FocusLost:Connect(function()
        self:Search(searchBox.Text)
    end)

    local pageHost = make("Frame", {
        Name = "Pages",
        Position = UDim2.fromOffset(25, 75),
        Size = UDim2.new(1, -50, 1, -94),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, content)
    self.PageHost = pageHost

    -- Drag window
    local dragging, dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, input.Position, main.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)

    -- One persistent image control handles both minimize and restore.
    local floating = make("ImageButton", {
        Name = "ZayroMinimizeRestore",
        Position = self.RestorePosition or UDim2.new(0, 22, 0.68, 0),
        Size = UDim2.fromOffset(58, 58),
        BackgroundColor3 = C.Panel,
        Image = self.MinimizeImage,
        ScaleType = Enum.ScaleType.Crop,
        AutoButtonColor = false,
        ZIndex = 100,
    }, gui)
    round(floating, 12)
    outline(floating, C.Red, 0)
    self.RestoreButton = floating

    local draggingImage = false
    local movedImage = false
    local dragStartImage
    local imageStartPosition
    local activeTouch
    local dragMoveConnection
    local dragEndConnection

    floating.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end

        draggingImage = true
        movedImage = false
        activeTouch = input
        dragStartImage = input.Position
        imageStartPosition = floating.Position

        if dragMoveConnection then dragMoveConnection:Disconnect() end
        if dragEndConnection then dragEndConnection:Disconnect() end

        dragMoveConnection = UserInputService.InputChanged:Connect(function(changed)
            if not draggingImage then return end
            local isMouseMove = changed.UserInputType == Enum.UserInputType.MouseMovement
            local isTouchMove = changed == activeTouch
                or changed.UserInputType == Enum.UserInputType.Touch
            if isMouseMove or isTouchMove then
                local delta = changed.Position - dragStartImage
                if math.abs(delta.X) + math.abs(delta.Y) > 7 then movedImage = true end
                floating.Position = UDim2.new(
                    imageStartPosition.X.Scale, imageStartPosition.X.Offset + delta.X,
                    imageStartPosition.Y.Scale, imageStartPosition.Y.Offset + delta.Y
                )
                self.RestorePosition = floating.Position
            end
        end)

        dragEndConnection = UserInputService.InputEnded:Connect(function(ended)
            if ended == activeTouch or ended.UserInputType == Enum.UserInputType.MouseButton1 then
                draggingImage = false
                self.RestorePosition = floating.Position
                if dragMoveConnection then dragMoveConnection:Disconnect(); dragMoveConnection = nil end
                if dragEndConnection then dragEndConnection:Disconnect(); dragEndConnection = nil end
            end
        end)
    end)

    self:SetKeybind(options.ToggleKey or Enum.KeyCode.RightControl)

    floating.Activated:Connect(function()
        if movedImage then
            movedImage = false
            return
        end
        if self.Minimized then
            self:Maximize()
        else
            self:Minimize()
        end
    end)

    return self
end

function Zayro:CreateTab(name, icon)
    local owner = self
    local page = make("Frame", {
        Name = name:gsub("%W", "") .. "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
    }, self.PageHost)
    local sessionBar = make("ScrollingFrame", {
        Name = "Sessions",
        Size = UDim2.new(1, 0, 0, 39),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.X,
    }, page)
    local sessionLayout = make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, sessionBar)
    local sessionHost = make("Frame", {
        Name = "SessionContent",
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 1, -48),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, page)
    self.ActiveSession = nil

    local button = make("TextButton", {
        Name = name .. "Tab",
        Size = UDim2.new(1, 0, 0, 39),
        BackgroundColor3 = C.Sidebar,
        Text = "",
        AutoButtonColor = false,
    }, self.TabList)
    round(button, 9)

    local indicator = make("Frame", {
        Position = UDim2.fromOffset(0, 9),
        Size = UDim2.fromOffset(3, 21),
        BackgroundColor3 = C.Red,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, button)
    round(indicator, 3)
    local iconLabel, setIconColor = createTabIcon(button, icon or "◇", C.Muted)
    iconLabel.Position = UDim2.fromOffset(12, 7)
    local tabLabel = text(button, name, 11, C.Muted, Enum.Font.GothamSemibold)
    tabLabel.Position = UDim2.fromOffset(43, 0)
    tabLabel.Size = UDim2.new(1, -50, 1, 0)

    local tab = {Name = name, Page = page, Button = button, Icon = iconLabel, SetIconColor = setIconColor, Label = tabLabel}
    table.insert(self.Tabs, tab)

    local function activate()
        for _, other in ipairs(self.Tabs) do
            other.Page.Visible = false
            animate(other.Button, {BackgroundColor3 = C.Sidebar})
            other.SetIconColor(C.Muted)
            other.Label.TextColor3 = C.Muted
            other.Indicator.BackgroundTransparency = 1
        end
        page.Visible = true
        page.Position = UDim2.fromOffset(5, 0)
        animate(page, {Position = UDim2.fromOffset(0, 0)}, 0.20)
        self.ActiveTab = tab
        self.PageTitle.Text = name
        animate(button, {BackgroundColor3 = C.RedSoft})
        setIconColor(C.Red)
        tabLabel.TextColor3 = C.Text
        indicator.BackgroundTransparency = 0
    end
    tab.Indicator = indicator
    button.MouseButton1Click:Connect(activate)
    if #self.Tabs == 1 then activate() end

    local api = {}
    function api:CreateSection(sectionName)
        local panel = make("ScrollingFrame", {
            Name = sectionName:gsub("%W", "") .. "Session",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = C.Red,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
        }, sessionHost)
        inset(panel, 1, 8, 2, 10)
        make("UIListLayout", {Padding = UDim.new(0, 13), SortOrder = Enum.SortOrder.LayoutOrder}, panel)

        local sessionButton = make("TextButton", {
            Name = sectionName .. "SessionTab",
            Size = UDim2.fromOffset(math.max(94, #sectionName * 7 + 27), 32),
            BackgroundColor3 = C.Raised,
            Text = sectionName,
            TextColor3 = C.Muted,
            TextSize = 9,
            Font = Enum.Font.GothamBold,
            AutoButtonColor = false,
        }, sessionBar)
        round(sessionButton, 8)
        outline(sessionButton, C.Border, 0.25)

        local session = {Name = sectionName, Panel = panel, Button = sessionButton}
        local function activateSession()
            for _, other in ipairs(api.Sessions) do
                other.Panel.Visible = false
                other.Button.BackgroundColor3 = C.Raised
                other.Button.TextColor3 = C.Muted
            end
            panel.Visible = true
            panel.Position = UDim2.fromOffset(0, 5)
            animate(panel, {Position = UDim2.fromOffset(0, 0)}, 0.18)
            sessionButton.BackgroundColor3 = C.RedSoft
            sessionButton.TextColor3 = C.Text
            api.ActiveSession = session
        end
        api.Sessions = api.Sessions or {}
        table.insert(api.Sessions, session)
        sessionButton.MouseButton1Click:Connect(activateSession)
        if #api.Sessions == 1 then activateSession() end

        local section = panel
        inset(section, 14, 14, 12, 13)
        local sectionApi = {}
        local function row(height, searchText)
            local holder = make("Frame", {Size = UDim2.new(1, 0, 0, height or 36), BackgroundTransparency = 1}, section)
            holder:SetAttribute("ZayroSearchText", tostring(searchText or ""))
            table.insert(owner.SearchItems, holder)
            return holder
        end

        function sectionApi:AddButton(caption, callback, tooltipText)
            local holder = row(36, caption)
            local btn = make("TextButton", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = C.Raised,
                Text = "",
                AutoButtonColor = false,
            }, holder)
            round(btn, 8)
            outline(btn, C.Border, 0.25)
            local accent = make("Frame", {
                Position = UDim2.fromOffset(0, 9),
                Size = UDim2.fromOffset(3, 18),
                BackgroundColor3 = C.Red,
                BorderSizePixel = 0,
            }, btn)
            round(accent, 2)
            local captionLabel = text(btn, caption, 10, C.Text, Enum.Font.GothamSemibold)
            captionLabel.Position = UDim2.fromOffset(13, 0)
            captionLabel.Size = UDim2.new(1, -30, 1, 0)
            local arrow = text(btn, "›", 18, C.Muted, Enum.Font.Gotham)
            arrow.TextXAlignment = Enum.TextXAlignment.Center
            arrow.Position = UDim2.new(1, -27, 0, 0)
            arrow.Size = UDim2.fromOffset(20, 36)
            local tip
            btn.MouseEnter:Connect(function()
                animate(btn, {BackgroundColor3 = C.Hover})
                if tooltipText and tostring(tooltipText) ~= "" then
                    tip = make("TextLabel", {
                        Text = tostring(tooltipText), TextSize = 9, Font = Enum.Font.Gotham,
                        TextColor3 = C.Text, BackgroundColor3 = C.Panel,
                        BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.XY,
                        Position = UDim2.new(0, 8, 1, 3), ZIndex = 80,
                    }, btn)
                    inset(tip, 8, 8, 5, 5)
                    round(tip, 6)
                    outline(tip, C.Border, 0.1)
                end
            end)
            btn.MouseLeave:Connect(function()
                animate(btn, {BackgroundColor3 = C.Raised})
                if tip then tip:Destroy(); tip = nil end
            end)
            btn.MouseButton1Click:Connect(function() if callback then task.spawn(callback) end end)
            return btn
        end

        function sectionApi:AddToggle(caption, default, callback)
            local holder = row(35, caption)
            local name = text(holder, caption, 10, C.Text, Enum.Font.GothamMedium)
            name.Size = UDim2.new(1, -65, 1, 0)
            local switch = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(43, 24),
                BackgroundColor3 = C.Raised,
                Text = "",
                AutoButtonColor = false,
            }, holder)
            round(switch, 12)
            outline(switch, C.Border, 0.25)
            local knob = make("Frame", {
                Position = UDim2.fromOffset(3, 3),
                Size = UDim2.fromOffset(18, 18),
                BackgroundColor3 = Color3.fromRGB(190, 192, 201),
                BorderSizePixel = 0,
            }, switch)
            round(knob, 10)
            local state = default == true
            if state then owner.ActiveToggles = (owner.ActiveToggles or 0) + 1 end
            local function set(value)
                local nextState = value == true
                if state ~= nextState then
                    owner.ActiveToggles = math.max(0, owner.ActiveToggles + (nextState and 1 or -1))
                end
                state = nextState
                animate(switch, {BackgroundColor3 = state and C.Red or C.Raised})
                animate(knob, {
                    Position = state and UDim2.fromOffset(22, 3) or UDim2.fromOffset(3, 3),
                    BackgroundColor3 = C.White,
                })
                if callback then callback(state) end
            end
            if state then
                switch.BackgroundColor3 = C.Red
                knob.Position = UDim2.fromOffset(22, 3)
            end
            switch.MouseButton1Click:Connect(function() set(not state) end)
            return {Set = set, Get = function() return state end}
        end

        function sectionApi:AddLabel(caption)
            local holder = row(42, caption)
            local card = make("Frame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = C.Card,
                BorderSizePixel = 0,
            }, holder)
            round(card, 9)
            outline(card, C.Border, 0.28)
            local accent = make("Frame", {
                Position = UDim2.fromOffset(0, 9),
                Size = UDim2.fromOffset(3, 24),
                BackgroundColor3 = C.Red,
                BorderSizePixel = 0,
            }, card)
            round(accent, 2)
            local item = text(card, caption, 9, C.Text, Enum.Font.GothamMedium)
            item.Position = UDim2.fromOffset(13, 4)
            item.Size = UDim2.new(1, -24, 1, -8)
            item.TextWrapped = true
            item.TextYAlignment = Enum.TextYAlignment.Center
            return item
        end

        function sectionApi:AddImageLabel(caption, imageId, description)
            local holder = row(description and 66 or 50, caption)
            local card = make("Frame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = C.Card,
                BorderSizePixel = 0,
            }, holder)
            round(card, 9)
            outline(card, C.Border, 0.28)

            local image = make("ImageLabel", {
                Name = "LabelImage",
                Position = UDim2.fromOffset(9, 8),
                Size = UDim2.fromOffset(34, 34),
                BackgroundColor3 = C.Raised,
                Image = tostring(imageId or ""),
                ScaleType = Enum.ScaleType.Crop,
                BorderSizePixel = 0,
            }, card)
            round(image, 7)

            local titleLabel = text(card, caption, 10, C.Text, Enum.Font.GothamSemibold)
            titleLabel.Position = UDim2.fromOffset(52, description and 8 or 0)
            titleLabel.Size = UDim2.new(1, -62, 0, description and 21 or 50)
            titleLabel.TextWrapped = true
            if description then
                local detail = text(card, description, 8, C.Muted, Enum.Font.Gotham)
                detail.Position = UDim2.fromOffset(52, 30)
                detail.Size = UDim2.new(1, -62, 0, 25)
                detail.TextWrapped = true
            end
            return {Frame = card, Image = image, Title = titleLabel}
        end

        function sectionApi:AddImageToggle(caption, imageId, default, callback)
            local holder = row(50, caption)
            local image = make("ImageLabel", {
                Name = "ToggleImage",
                Position = UDim2.fromOffset(0, 8),
                Size = UDim2.fromOffset(34, 34),
                BackgroundColor3 = C.Raised,
                Image = tostring(imageId or ""),
                ScaleType = Enum.ScaleType.Crop,
                BorderSizePixel = 0,
            }, holder)
            round(image, 7)
            local name = text(holder, caption, 10, C.Text, Enum.Font.GothamMedium)
            name.Position = UDim2.fromOffset(44, 0)
            name.Size = UDim2.new(1, -105, 1, 0)
            name.TextWrapped = true

            local switch = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(43, 24),
                BackgroundColor3 = C.Raised,
                Text = "",
                AutoButtonColor = false,
            }, holder)
            round(switch, 12)
            outline(switch, C.Border, 0.25)
            local knob = make("Frame", {
                Position = UDim2.fromOffset(3, 3),
                Size = UDim2.fromOffset(18, 18),
                BackgroundColor3 = Color3.fromRGB(190, 192, 201),
                BorderSizePixel = 0,
            }, switch)
            round(knob, 10)

            local state = default == true
            if state then owner.ActiveToggles = (owner.ActiveToggles or 0) + 1 end
            local function set(value)
                local nextState = value == true
                if state ~= nextState then
                    owner.ActiveToggles = math.max(0, owner.ActiveToggles + (nextState and 1 or -1))
                end
                state = nextState
                animate(switch, {BackgroundColor3 = state and C.Red or C.Raised})
                animate(knob, {
                    Position = state and UDim2.fromOffset(22, 3) or UDim2.fromOffset(3, 3),
                    BackgroundColor3 = C.White,
                })
                if callback then callback(state) end
            end
            if state then
                switch.BackgroundColor3 = C.Red
                knob.Position = UDim2.fromOffset(22, 3)
            end
            switch.MouseButton1Click:Connect(function() set(not state) end)
            return {Set = set, Get = function() return state end, Image = image}
        end

        function sectionApi:AddDropdown(caption, values, callback)
            values = values or {}
            local holder = row(61, caption)
            local name = text(holder, caption, 9, C.Muted, Enum.Font.GothamMedium)
            name.Size = UDim2.new(1, 0, 0, 17)
            local selected = values[1] or "Select"
            local btn = make("TextButton", {
                Position = UDim2.fromOffset(0, 22),
                Size = UDim2.new(1, 0, 0, 36),
                BackgroundColor3 = C.Raised,
                Text = "",
                AutoButtonColor = false,
            }, holder)
            round(btn, 8)
            outline(btn, C.Border, 0.2)
            local valueText = text(btn, tostring(selected), 10, C.Text, Enum.Font.GothamMedium)
            valueText.Position = UDim2.fromOffset(12, 0)
            valueText.Size = UDim2.new(1, -38, 1, 0)
            local chevron = text(btn, "⌄", 15, C.Muted, Enum.Font.GothamBold)
            chevron.Position = UDim2.new(1, -29, 0, 0)
            chevron.Size = UDim2.fromOffset(20, 36)
            chevron.TextXAlignment = Enum.TextXAlignment.Center
            local opened = false
            local menu = make("Frame", {
                Visible = false,
                Position = UDim2.new(0, 0, 1, 5),
                Size = UDim2.new(1, 0, 0, math.min(#values, 5) * 30),
                BackgroundColor3 = C.Panel,
                BorderSizePixel = 0,
                ZIndex = 20,
            }, btn)
            round(menu, 8)
            outline(menu, C.Border)
            make("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, menu)
            for _, optionValue in ipairs(values) do
                local option = make("TextButton", {
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundTransparency = 1,
                    Text = "   " .. tostring(optionValue),
                    TextColor3 = C.Text,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Gotham,
                    AutoButtonColor = false,
                    ZIndex = 21,
                }, menu)
                option.MouseEnter:Connect(function() option.BackgroundTransparency = 0; option.BackgroundColor3 = C.Raised end)
                option.MouseLeave:Connect(function() option.BackgroundTransparency = 1 end)
                option.MouseButton1Click:Connect(function()
                    selected = optionValue
                    valueText.Text = tostring(optionValue)
                    menu.Visible = false
                    opened = false
                    if callback then callback(optionValue) end
                end)
            end
            btn.MouseButton1Click:Connect(function()
                opened = not opened
                menu.Visible = opened
            end)
            return {Get = function() return selected end}
        end

        function sectionApi:AddSlider(caption, min, max, default, callback)
            local holder = row(57, caption)
            local name = text(holder, caption, 9, C.Muted, Enum.Font.GothamMedium)
            name.Size = UDim2.new(1, -55, 0, 18)
            local valueLabel = text(holder, tostring(default or min), 10, C.Text, Enum.Font.GothamBold)
            valueLabel.Position = UDim2.new(1, -50, 0, 0)
            valueLabel.Size = UDim2.fromOffset(50, 18)
            valueLabel.TextXAlignment = Enum.TextXAlignment.Right
            local bar = make("TextButton", {
                Position = UDim2.fromOffset(0, 34),
                Size = UDim2.new(1, 0, 0, 5),
                BackgroundColor3 = C.Raised,
                Text = "",
                AutoButtonColor = false,
            }, holder)
            round(bar, 5)
            local fill = make("Frame", {
                Size = UDim2.new(0, 0, 1, 0),
                BackgroundColor3 = C.Red,
                BorderSizePixel = 0,
            }, bar)
            round(fill, 5)
            local knob = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.fromOffset(13, 13),
                BackgroundColor3 = C.White,
                BorderSizePixel = 0,
            }, bar)
            round(knob, 8)
            outline(knob, C.Red, 0)
            local current = math.clamp(default or min, min, max)
            local function set(value)
                current = math.clamp(math.floor(value + 0.5), min, max)
                local alpha = (current - min) / math.max(1, max - min)
                fill.Size = UDim2.new(alpha, 0, 1, 0)
                knob.Position = UDim2.new(alpha, 0, 0.5, 0)
                valueLabel.Text = tostring(current)
                if callback then callback(current) end
            end
            local function update(input)
                local alpha = math.clamp((input.Position.X - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
                set(min + (max - min) * alpha)
            end
            bar.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
                update(input)
                local moveConn, endConn
                moveConn = UserInputService.InputChanged:Connect(function(changed)
                    if changed.UserInputType == Enum.UserInputType.MouseMovement or changed.UserInputType == Enum.UserInputType.Touch then update(changed) end
                end)
                endConn = UserInputService.InputEnded:Connect(function(ended)
                    if ended.UserInputType == Enum.UserInputType.MouseButton1 or ended.UserInputType == Enum.UserInputType.Touch then
                        moveConn:Disconnect()
                        endConn:Disconnect()
                    end
                end)
            end)
            set(current)
            return {Set = set, Get = function() return current end}
        end

        return sectionApi
    end
    return api
end

function Zayro:Notify(titleText, message, duration)
    if self.Destroyed then return end
    duration = duration or 3
    local slot = #NotificationQueue + 1
    local toast = make("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -20, 1, 100 + (slot - 1) * 91),
        Size = UDim2.fromOffset(285, 82),
        BackgroundColor3 = C.Panel,
        BorderSizePixel = 0,
        ZIndex = 50,
    }, self.Gui)
    round(toast, 11)
    outline(toast, C.Border)
    local stripe = make("Frame", {Size = UDim2.new(0, 3, 1, -20), Position = UDim2.fromOffset(0, 10), BackgroundColor3 = C.Red, BorderSizePixel = 0, ZIndex = 51}, toast)
    round(stripe, 3)
    local heading = text(toast, titleText or "Zayro Hub", 11, C.Text, Enum.Font.GothamBold)
    heading.Position = UDim2.fromOffset(16, 11)
    heading.Size = UDim2.new(1, -30, 0, 20)
    heading.ZIndex = 51
    local body = text(toast, message or "", 9, C.Muted, Enum.Font.Gotham)
    body.Position = UDim2.fromOffset(16, 34)
    body.Size = UDim2.new(1, -30, 0, 34)
    body.TextWrapped = true
    body.ZIndex = 51
    local timerTrack = make("Frame", {
        Position = UDim2.new(0, 16, 1, -7), Size = UDim2.new(1, -32, 0, 2),
        BackgroundColor3 = C.Raised, BorderSizePixel = 0, ZIndex = 51,
    }, toast)
    round(timerTrack, 2)
    local timerFill = make("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Red,
        BorderSizePixel = 0, ZIndex = 52,
    }, timerTrack)
    round(timerFill, 2)
    table.insert(NotificationQueue, toast)
    local targetY = 20 + (slot - 1) * 91
    animate(toast, {Position = UDim2.new(1, -20, 1, -targetY)}, 0.24)
    TweenService:Create(timerFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 1, 0)}):Play()
    task.delay(duration, function()
        if toast.Parent then
            animate(toast, {Position = UDim2.new(1, -20, 1, 100)}, 0.2)
            task.wait(0.22)
            if toast.Parent then toast:Destroy() end
        end
        for i, item in ipairs(NotificationQueue) do
            if item == toast then table.remove(NotificationQueue, i); break end
        end
        for i, item in ipairs(NotificationQueue) do
            if item.Parent then animate(item, {Position = UDim2.new(1, -20, 1, -(20 + (i - 1) * 91))}, 0.18) end
        end
    end)
end

function Zayro:Minimize()
    if self.Destroyed or self.Minimized then return end
    self.Minimized = true
    if self.WindowScale then
        local tween = TweenService:Create(
            self.WindowScale,
            TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
            {Scale = (self.BaseScale or 1) * 0.88}
        )
        tween:Play()
        tween.Completed:Once(function()
            if self.Minimized and self.Main then self.Main.Visible = false end
        end)
    elseif self.Main then
        self.Main.Visible = false
    end
end

function Zayro:Maximize()
    if self.Destroyed or not self.Minimized then return end
    self.Minimized = false
    if self.Main then
        self.Main.Visible = true
        if self.WindowScale then
            self.WindowScale.Scale = (self.BaseScale or 1) * 0.88
            TweenService:Create(
                self.WindowScale,
                TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                {Scale = self.BaseScale or 1}
            ):Play()
        end
    end
end

function Zayro:SetKeybind(keyCode)
    self.ToggleKey = keyCode or Enum.KeyCode.RightControl
    if self.KeyConnection then self.KeyConnection:Disconnect() end
    self.KeyConnection = UserInputService.InputBegan:Connect(function(input, processed)
        if processed or UserInputService:GetFocusedTextBox() then return end
        if input.KeyCode == self.ToggleKey then
            if self.Minimized then self:Maximize() else self:Minimize() end
        end
    end)
end

function Zayro:Search(query)
    query = string.lower(tostring(query or ""))
    local shown = 0
    for _, holder in ipairs(self.SearchItems) do
        if holder and holder.Parent then
            local match = query == "" or string.find(string.lower(holder:GetAttribute("ZayroSearchText") or ""), query, 1, true) ~= nil
            holder.Visible = match
            if match then shown = shown + 1 end
        end
    end
    return shown
end

function Zayro:GetStats()
    local tabs, sessions = #self.Tabs, 0
    for _, tab in ipairs(self.Tabs) do
        if tab.Page then
            local bar = tab.Page:FindFirstChild("Sessions")
            if bar then
                for _, child in ipairs(bar:GetChildren()) do
                    if child:IsA("TextButton") then sessions = sessions + 1 end
                end
            end
        end
    end
    return {Tabs = tabs, Sessions = sessions, ActiveToggles = owner.ActiveToggles or 0}
end

function Zayro:SetAccent(color)
    if typeof(color) ~= "Color3" then return end
    local previous = C.Red
    C.Red = color
    for _, item in ipairs(self.Gui:GetDescendants()) do
        if item:IsA("Frame") and item.BackgroundColor3 == previous then
            item.BackgroundColor3 = color
        elseif item:IsA("UIStroke") and item.Color == previous then
            item.Color = color
        end
    end
end

function Zayro:SetTransparency(value)
    value = math.clamp(tonumber(value) or 0, 0, 0.45)
    for _, item in ipairs(self.Gui:GetDescendants()) do
        if item:IsA("Frame") and (item.Name == "Window" or item.Name == "Content" or item.Name == "Sidebar") then
            item.BackgroundTransparency = value
        end
    end
end

function Zayro:SetScale(value)
    if self.WindowScale then
        self.BaseScale = math.clamp(tonumber(value) or 1, 0.55, 1.25)
        self.WindowScale.Scale = self.BaseScale
    end
end

function Zayro:Destroy()
    self.Destroyed = true
    if self.KeyConnection then self.KeyConnection:Disconnect() end
    if self.Gui then self.Gui:Destroy() end
end

return Zayro
