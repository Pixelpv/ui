--[[
    Zayro UI
    Lightweight dark UI library with red accents.
    Client-side Roblox Luau. No game automation is included.
]]

local Zayro = {}
Zayro.__index = Zayro

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local COLORS = {
    Background = Color3.fromRGB(13, 14, 18),
    Sidebar = Color3.fromRGB(17, 18, 23),
    Surface = Color3.fromRGB(23, 24, 30),
    SurfaceHover = Color3.fromRGB(31, 32, 40),
    Border = Color3.fromRGB(42, 43, 52),
    Text = Color3.fromRGB(240, 240, 244),
    Muted = Color3.fromRGB(139, 141, 153),
    Accent = Color3.fromRGB(220, 45, 58),
    AccentDark = Color3.fromRGB(120, 25, 35),
    White = Color3.fromRGB(255, 255, 255),
}

local function create(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function stroke(parent, color, transparency)
    return create("UIStroke", {
        Color = color or COLORS.Border,
        Transparency = transparency or 0,
        Thickness = 1,
    }, parent)
end

local function padding(parent, left, right, top, bottom)
    return create("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, parent)
end

local function label(parent, text, size, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color or COLORS.Text,
        TextSize = size or 13,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, 20),
    }, parent)
end

local function tween(object, properties, duration)
    TweenService:Create(object, TweenInfo.new(duration or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties):Play()
end

function Zayro.new(options)
    options = options or {}
    local self = setmetatable({}, Zayro)
    self.Tabs = {}
    self.ActiveTab = nil
    self.Destroyed = false

    local gui = create("ScreenGui", {
        Name = options.Name or "ZayroUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })

    local ok = pcall(function()
        gui.Parent = CoreGui
    end)
    if not ok then
        gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    end

    self.Gui = gui

    local main = create("Frame", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = options.Size or UDim2.fromOffset(680, 440),
        BackgroundColor3 = COLORS.Background,
        BorderSizePixel = 0,
    }, gui)
    corner(main, 12)
    stroke(main, COLORS.Border)
    self.Main = main

    local top = create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel = 0,
    }, main)
    corner(top, 12)
    local cover = create("Frame", {
        Position = UDim2.new(0, 0, 1, -12),
        Size = UDim2.new(1, 0, 0, 12),
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel = 0,
    }, top)

    local mark = create("Frame", {
        Position = UDim2.fromOffset(17, 15),
        Size = UDim2.fromOffset(4, 24),
        BackgroundColor3 = COLORS.Accent,
        BorderSizePixel = 0,
    }, top)
    corner(mark, 3)

    local title = label(top, options.Title or "ZAYRO HUB", 15, COLORS.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(31, 9)
    title.Size = UDim2.new(0, 220, 0, 20)

    local subtitle = label(top, options.Subtitle or "BLOX FRUITS  •  CONTROL CENTER", 9, COLORS.Muted, Enum.Font.GothamMedium)
    subtitle.Position = UDim2.fromOffset(32, 29)
    subtitle.Size = UDim2.new(0, 260, 0, 13)

    local close = create("TextButton", {
        Name = "Close",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -15, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = Color3.fromRGB(54, 27, 32),
        Text = "×",
        TextColor3 = Color3.fromRGB(255, 120, 130),
        TextSize = 22,
        Font = Enum.Font.Gotham,
        AutoButtonColor = false,
    }, top)
    corner(close, 7)
    close.MouseButton1Click:Connect(function()
        gui:Destroy()
        self.Destroyed = true
    end)

    local sidebar = create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 54),
        Size = UDim2.new(0, 158, 1, -54),
        BackgroundColor3 = COLORS.Sidebar,
        BorderSizePixel = 0,
    }, main)
    self.Sidebar = sidebar

    local sideTitle = label(sidebar, "NAVIGATION", 9, COLORS.Muted, Enum.Font.GothamBold)
    sideTitle.Position = UDim2.fromOffset(17, 15)
    sideTitle.Size = UDim2.new(1, -30, 0, 15)

    local tabList = create("Frame", {
        Name = "TabList",
        Position = UDim2.fromOffset(9, 39),
        Size = UDim2.new(1, -18, 1, -48),
        BackgroundTransparency = 1,
    }, sidebar)
    create("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabList)
    self.TabList = tabList

    local content = create("Frame", {
        Name = "Content",
        Position = UDim2.new(0, 158, 0, 54),
        Size = UDim2.new(1, -158, 1, -54),
        BackgroundColor3 = COLORS.Background,
        BorderSizePixel = 0,
    }, main)
    self.Content = content

    local pageTitle = label(content, "Overview", 17, COLORS.Text, Enum.Font.GothamBold)
    pageTitle.Position = UDim2.fromOffset(22, 17)
    pageTitle.Size = UDim2.new(1, -44, 0, 24)
    self.PageTitle = pageTitle

    local pageHost = create("Frame", {
        Name = "Pages",
        Position = UDim2.fromOffset(22, 52),
        Size = UDim2.new(1, -44, 1, -68),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, content)
    self.PageHost = pageHost

    -- Dragging
    local dragging, dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return self
end

function Zayro:CreateTab(name, icon)
    local page = create("ScrollingFrame", {
        Name = name:gsub("%W", "") .. "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = COLORS.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, self.PageHost)
    padding(page, 1, 7, 1, 8)
    create("UIListLayout", {
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)

    local button = create("TextButton", {
        Name = name .. "Tab",
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = COLORS.Sidebar,
        Text = "",
        AutoButtonColor = false,
    }, self.TabList)
    corner(button, 7)

    local iconLabel = create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.fromOffset(22, 36),
        Text = icon or "◇",
        TextColor3 = COLORS.Muted,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
    }, button)

    local tabLabel = create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(36, 0),
        Size = UDim2.new(1, -43, 1, 0),
        Text = name,
        TextColor3 = COLORS.Muted,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, button)

    local tab = { Name = name, Page = page, Button = button, Icon = iconLabel, Label = tabLabel }
    table.insert(self.Tabs, tab)

    local function activate()
        for _, other in ipairs(self.Tabs) do
            other.Page.Visible = false
            tween(other.Button, { BackgroundColor3 = COLORS.Sidebar })
            other.Icon.TextColor3 = COLORS.Muted
            other.Label.TextColor3 = COLORS.Muted
        end
        page.Visible = true
        self.ActiveTab = tab
        self.PageTitle.Text = name
        tween(button, { BackgroundColor3 = Color3.fromRGB(48, 25, 31) })
        iconLabel.TextColor3 = COLORS.Accent
        tabLabel.TextColor3 = COLORS.Text
    end

    button.MouseButton1Click:Connect(activate)
    if #self.Tabs == 1 then activate() end

    local tabApi = {}

    function tabApi:CreateSection(sectionName)
        local section = create("Frame", {
            Name = sectionName:gsub("%W", "") .. "Section",
            Size = UDim2.new(1, -2, 0, 48),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = COLORS.Surface,
            BorderSizePixel = 0,
        }, page)
        corner(section, 9)
        stroke(section, COLORS.Border)
        padding(section, 13, 13, 10, 12)
        create("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, section)
        local heading = label(section, sectionName, 12, COLORS.Text, Enum.Font.GothamBold)
        heading.Size = UDim2.new(1, 0, 0, 20)

        local sectionApi = {}

        local function row(height)
            local holder = create("Frame", {
                Size = UDim2.new(1, 0, 0, height or 34),
                BackgroundTransparency = 1,
            }, section)
            return holder
        end

        function sectionApi:AddButton(text, callback)
            local holder = row(34)
            local btn = create("TextButton", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Color3.fromRGB(38, 29, 33),
                Text = text,
                TextColor3 = COLORS.Text,
                TextSize = 11,
                Font = Enum.Font.GothamSemibold,
                AutoButtonColor = false,
            }, holder)
            corner(btn, 6)
            stroke(btn, COLORS.AccentDark)
            btn.MouseEnter:Connect(function() tween(btn, { BackgroundColor3 = Color3.fromRGB(57, 31, 38) }) end)
            btn.MouseLeave:Connect(function() tween(btn, { BackgroundColor3 = Color3.fromRGB(38, 29, 33) }) end)
            btn.MouseButton1Click:Connect(function()
                if callback then task.spawn(callback) end
            end)
            return btn
        end

        function sectionApi:AddToggle(text, default, callback)
            local holder = row(34)
            local name = label(holder, text, 11, COLORS.Text, Enum.Font.GothamMedium)
            name.Size = UDim2.new(1, -58, 1, 0)
            local switch = create("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(42, 23),
                BackgroundColor3 = default and COLORS.Accent or Color3.fromRGB(53, 54, 64),
                Text = "",
                AutoButtonColor = false,
            }, holder)
            corner(switch, 12)
            local knob = create("Frame", {
                Position = default and UDim2.fromOffset(22, 3) or UDim2.fromOffset(3, 3),
                Size = UDim2.fromOffset(17, 17),
                BackgroundColor3 = COLORS.White,
                BorderSizePixel = 0,
            }, switch)
            corner(knob, 10)
            local state = default == true
            local function set(value)
                state = value == true
                tween(switch, { BackgroundColor3 = state and COLORS.Accent or Color3.fromRGB(53, 54, 64) })
                tween(knob, { Position = state and UDim2.fromOffset(22, 3) or UDim2.fromOffset(3, 3) })
                if callback then callback(state) end
            end
            switch.MouseButton1Click:Connect(function() set(not state) end)
            return { Set = set, Get = function() return state end }
        end

        function sectionApi:AddLabel(text)
            local holder = row(22)
            local item = label(holder, text, 10, COLORS.Muted, Enum.Font.Gotham)
            item.Size = UDim2.fromScale(1, 1)
            return item
        end

        function sectionApi:AddDropdown(text, values, callback)
            local holder = row(58)
            local name = label(holder, text, 10, COLORS.Muted, Enum.Font.GothamMedium)
            name.Size = UDim2.new(1, 0, 0, 17)
            local selected = values and values[1] or "Select"
            local btn = create("TextButton", {
                Position = UDim2.fromOffset(0, 21),
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundColor3 = COLORS.Background,
                Text = "  " .. tostring(selected) .. "     ▾",
                TextColor3 = COLORS.Text,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.Gotham,
                AutoButtonColor = false,
            }, holder)
            corner(btn, 6)
            stroke(btn, COLORS.Border)
            local open = false
            local menu = create("Frame", {
                Visible = false,
                Position = UDim2.new(0, 0, 1, 4),
                Size = UDim2.new(1, 0, 0, math.min(#(values or {}), 5) * 29),
                BackgroundColor3 = COLORS.Surface,
                BorderSizePixel = 0,
                ZIndex = 5,
            }, btn)
            corner(menu, 6)
            stroke(menu, COLORS.Border)
            create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, menu)
            for _, value in ipairs(values or {}) do
                local option = create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 29),
                    BackgroundTransparency = 1,
                    Text = "  " .. tostring(value),
                    TextColor3 = COLORS.Text,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Gotham,
                    AutoButtonColor = false,
                    ZIndex = 6,
                }, menu)
                option.MouseButton1Click:Connect(function()
                    selected = value
                    btn.Text = "  " .. tostring(value) .. "     ▾"
                    menu.Visible = false
                    open = false
                    if callback then callback(value) end
                end)
            end
            btn.MouseButton1Click:Connect(function()
                open = not open
                menu.Visible = open
            end)
            return { Get = function() return selected end }
        end

        function sectionApi:AddSlider(text, min, max, default, callback)
            local holder = row(54)
            local name = label(holder, text, 10, COLORS.Muted, Enum.Font.GothamMedium)
            name.Size = UDim2.new(1, -50, 0, 18)
            local valueLabel = create("TextLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, 0, 0, 0),
                Size = UDim2.fromOffset(48, 18),
                Text = tostring(default or min),
                TextColor3 = COLORS.Text,
                TextSize = 10,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Right,
            }, holder)
            local bar = create("TextButton", {
                Position = UDim2.fromOffset(0, 31),
                Size = UDim2.new(1, 0, 0, 5),
                BackgroundColor3 = Color3.fromRGB(54, 55, 65),
                Text = "",
                AutoButtonColor = false,
            }, holder)
            corner(bar, 4)
            local fill = create("Frame", {
                Size = UDim2.new(0, 0, 1, 0),
                BackgroundColor3 = COLORS.Accent,
                BorderSizePixel = 0,
            }, bar)
            corner(fill, 4)
            local current = math.clamp(default or min, min, max)
            local function set(value)
                current = math.clamp(math.floor(value + 0.5), min, max)
                local alpha = (current - min) / math.max(1, max - min)
                fill.Size = UDim2.new(alpha, 0, 1, 0)
                valueLabel.Text = tostring(current)
                if callback then callback(current) end
            end
            local function update(input)
                local alpha = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                set(min + (max - min) * alpha)
            end
            bar.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
                update(input)
                local moveConnection
                local endConnection
                moveConnection = UserInputService.InputChanged:Connect(function(changed)
                    if changed.UserInputType == Enum.UserInputType.MouseMovement or changed.UserInputType == Enum.UserInputType.Touch then update(changed) end
                end)
                endConnection = UserInputService.InputEnded:Connect(function(ended)
                    if ended.UserInputType == Enum.UserInputType.MouseButton1 or ended.UserInputType == Enum.UserInputType.Touch then
                        moveConnection:Disconnect()
                        endConnection:Disconnect()
                    end
                end)
            end)
            set(current)
            return { Set = set, Get = function() return current end }
        end

        return sectionApi
    end

    return tabApi
end

function Zayro:Notify(titleText, message, duration)
    if self.Destroyed then return end
    local toast = create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -18, 1, 70),
        Size = UDim2.fromOffset(260, 76),
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel = 0,
        ZIndex = 20,
    }, self.Gui)
    corner(toast, 9)
    stroke(toast, COLORS.Border)
    local accent = create("Frame", {
        Size = UDim2.new(0, 3, 1, -18),
        Position = UDim2.fromOffset(0, 9),
        BackgroundColor3 = COLORS.Accent,
        BorderSizePixel = 0,
        ZIndex = 21,
    }, toast)
    corner(accent, 2)
    local heading = label(toast, titleText or "Zayro Hub", 12, COLORS.Text, Enum.Font.GothamBold)
    heading.Position = UDim2.fromOffset(15, 10)
    heading.Size = UDim2.new(1, -28, 0, 19)
    heading.ZIndex = 21
    local body = label(toast, message or "", 10, COLORS.Muted, Enum.Font.Gotham)
    body.Position = UDim2.fromOffset(15, 32)
    body.Size = UDim2.new(1, -28, 0, 30)
    body.TextWrapped = true
    body.ZIndex = 21
    tween(toast, { Position = UDim2.new(1, -18, 1, -18) }, 0.22)
    task.delay(duration or 3, function()
        if toast.Parent then
            tween(toast, { Position = UDim2.new(1, -18, 1, 70) }, 0.2)
            task.wait(0.22)
            toast:Destroy()
        end
    end)
end

function Zayro:Destroy()
    self.Destroyed = true
    if self.Gui then self.Gui:Destroy() end
end

return Zayro
