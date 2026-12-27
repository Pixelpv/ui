--[[
    Redline UI
    Lightweight Roblox Studio UI library.
    Place this ModuleScript in ReplicatedStorage and require it from a LocalScript.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local UI = {}
UI.__index = UI

local THEME = {
    Background = Color3.fromRGB(13, 14, 18),
    Sidebar = Color3.fromRGB(17, 18, 23),
    Surface = Color3.fromRGB(23, 24, 30),
    SurfaceHover = Color3.fromRGB(31, 32, 40),
    Border = Color3.fromRGB(48, 49, 59),
    Text = Color3.fromRGB(245, 245, 248),
    Muted = Color3.fromRGB(151, 153, 164),
    Red = Color3.fromRGB(220, 40, 52),
    RedDark = Color3.fromRGB(105, 25, 34),
    White = Color3.fromRGB(255, 255, 255),
}

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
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
        Color = color or THEME.Border,
        Transparency = transparency or 0,
        Thickness = 1,
    }, parent)
end

local function tween(object, duration, properties)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    )
    animation:Play()
    return animation
end

local function label(parent, text, size, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color or THEME.Text,
        TextSize = size or 13,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        AutomaticSize = Enum.AutomaticSize.None,
    }, parent)
end

local function button(parent, text, size)
    local object = create("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = THEME.Surface,
        BorderSizePixel = 0,
        Size = size,
        Text = text or "",
        TextColor3 = THEME.Text,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
    }, parent)
    corner(object, 8)
    stroke(object, THEME.Border, 0.25)
    object.MouseEnter:Connect(function()
        tween(object, 0.12, { BackgroundColor3 = THEME.SurfaceHover })
    end)
    object.MouseLeave:Connect(function()
        tween(object, 0.12, { BackgroundColor3 = THEME.Surface })
    end)
    return object
end

local function makeList(parent, padding)
    return create("UIListLayout", {
        Padding = UDim.new(0, padding or 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, parent)
end

function UI.new(options)
    options = options or {}

    local self = setmetatable({}, UI)
    self._destroyed = false
    self._tabs = {}
    self._connections = {}
    self._selectedTab = nil
    self._collapsed = false
    self._expandedSize = UDim2.fromOffset(680, 440)

    local playerGui = options.Parent
    if not playerGui then
        local player = options.Player or LocalPlayer
        if not player then
            error("RedlineUI must be created from a LocalScript.")
        end
        playerGui = player:WaitForChild("PlayerGui")
    end

    self.Gui = create("ScreenGui", {
        Name = "RedlineUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, playerGui)

    self.Main = create("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = self._expandedSize,
        BackgroundColor3 = THEME.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, self.Gui)
    corner(self.Main, 12)
    stroke(self.Main, THEME.Border, 0.08)

    self.Topbar = create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundColor3 = THEME.Sidebar,
        BorderSizePixel = 0,
    }, self.Main)

    local accent = create("Frame", {
        BackgroundColor3 = THEME.Red,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 2),
    }, self.Topbar)

    local title = label(self.Topbar, options.Title or "REDLINE", 16, THEME.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(20, 9)
    title.Size = UDim2.new(1, -110, 0, 22)

    local subtitle = label(self.Topbar, options.Subtitle or "ROBLOX INTERFACE", 10, THEME.Muted)
    subtitle.Position = UDim2.fromOffset(21, 31)
    subtitle.Size = UDim2.new(1, -110, 0, 15)

    self.CollapseButton = button(self.Topbar, "—", UDim2.fromOffset(32, 28))
    self.CollapseButton.Position = UDim2.new(1, -48, 0, 15)
    self.CollapseButton.TextSize = 18
    self.CollapseButton.Activated:Connect(function()
        self._collapsed = not self._collapsed
        if self._collapsed then
            tween(self.Main, 0.2, { Size = UDim2.fromOffset(680, 58) })
            self.CollapseButton.Text = "+"
        else
            tween(self.Main, 0.2, { Size = self._expandedSize })
            self.CollapseButton.Text = "—"
        end
    end)

    self.Sidebar = create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 58),
        Size = UDim2.new(0, 158, 1, -58),
        BackgroundColor3 = THEME.Sidebar,
        BorderSizePixel = 0,
    }, self.Main)

    self.TabList = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 14),
        Size = UDim2.new(1, -24, 1, -28),
    }, self.Sidebar)
    makeList(self.TabList, 7)

    self.Content = create("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(158, 58),
        Size = UDim2.new(1, -158, 1, -58),
        BackgroundColor3 = THEME.Background,
        BorderSizePixel = 0,
    }, self.Main)

    self.PageTitle = label(self.Content, "WELCOME", 17, THEME.Text, Enum.Font.GothamBold)
    self.PageTitle.Position = UDim2.fromOffset(22, 17)
    self.PageTitle.Size = UDim2.new(1, -44, 0, 25)

    self.PageSubtitle = label(self.Content, "Choose a tab to get started.", 11, THEME.Muted)
    self.PageSubtitle.Position = UDim2.fromOffset(23, 43)
    self.PageSubtitle.Size = UDim2.new(1, -44, 0, 18)

    self.Pages = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(22, 76),
        Size = UDim2.new(1, -44, 1, -94),
    }, self.Content)

    -- Dragging is limited to the top bar so controls remain easy to use.
    local dragging = false
    local dragStart
    local startPosition
    self.Topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = self.Main.Position
        end
    end)
    self.Topbar.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            self.Main.Position = UDim2.new(
                startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
            )
        end
    end)
    self.Topbar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    local toggleKey = options.ToggleKey
    if toggleKey then
        table.insert(self._connections, UserInputService.InputBegan:Connect(function(input, processed)
            if not processed and input.KeyCode == toggleKey then
                self.Gui.Enabled = not self.Gui.Enabled
            end
        end))
    end

    return self
end

function UI:SelectTab(tab)
    if self._selectedTab then
        self._selectedTab.Page.Visible = false
        tween(self._selectedTab.Button, 0.12, { BackgroundColor3 = THEME.Sidebar })
        self._selectedTab.Button.TextColor3 = THEME.Muted
    end

    self._selectedTab = tab
    tab.Page.Visible = true
    self.PageTitle.Text = string.upper(tab.Name)
    self.PageSubtitle.Text = tab.Description or "Manage options in this section."
    tween(tab.Button, 0.12, { BackgroundColor3 = THEME.RedDark })
    tab.Button.TextColor3 = THEME.White
end

function UI:AddTab(name, description)
    local tab = {
        Name = name,
        Description = description,
        Sections = {},
    }

    tab.Button = button(self.TabList, "   " .. name, UDim2.new(1, 0, 0, 36))
    tab.Button.TextXAlignment = Enum.TextXAlignment.Left
    tab.Button.TextColor3 = THEME.Muted
    tab.Button.TextSize = 12

    tab.Page = create("ScrollingFrame", {
        Name = name .. "Page",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = THEME.Red,
        Visible = false,
    }, self.Pages)

    local pageList = makeList(tab.Page, 12)
    pageList.HorizontalAlignment = Enum.HorizontalAlignment.Center

    tab.Button.Activated:Connect(function()
        self:SelectTab(tab)
    end)

    function tab:AddSection(sectionName)
        local section = {}
        section.Frame = create("Frame", {
            BackgroundColor3 = THEME.Surface,
            BorderSizePixel = 0,
            Size = UDim2.new(1, -2, 0, 48),
            AutomaticSize = Enum.AutomaticSize.Y,
        }, tab.Page)
        corner(section.Frame, 9)
        stroke(section.Frame, THEME.Border, 0.35)

        local heading = label(section.Frame, sectionName, 12, THEME.Text, Enum.Font.GothamBold)
        heading.Position = UDim2.fromOffset(13, 8)
        heading.Size = UDim2.new(1, -26, 0, 22)

        section.Items = create("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 35),
            Size = UDim2.new(1, -24, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
        }, section.Frame)
        section.Layout = makeList(section.Items, 8)
        section.Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            section.Frame.Size = UDim2.new(1, -2, 0, 45 + section.Layout.AbsoluteContentSize.Y + 12)
        end)

        function section:AddLabel(text)
            local item = label(self.Items, text, 11, THEME.Muted)
            item.Size = UDim2.new(1, 0, 0, 22)
            return item
        end

        function section:AddButton(text, callback)
            local item = button(self.Items, text, UDim2.new(1, 0, 0, 34))
            item.TextSize = 12
            item.Activated:Connect(function()
                if callback then callback() end
            end)
            return item
        end

        function section:AddToggle(text, default, callback)
            local row = create("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 34),
            }, self.Items)
            local nameLabel = label(row, text, 12, THEME.Text)
            nameLabel.Size = UDim2.new(1, -58, 1, 0)

            local track = create("TextButton", {
                AutoButtonColor = false,
                Text = "",
                BackgroundColor3 = default and THEME.Red or THEME.Border,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(42, 23),
            }, row)
            corner(track, 20)

            local knob = create("Frame", {
                BackgroundColor3 = THEME.White,
                BorderSizePixel = 0,
                Size = UDim2.fromOffset(17, 17),
                Position = default and UDim2.new(1, -20, 0.5, -8) or UDim2.fromOffset(3, 3),
            }, track)
            corner(knob, 20)

            local value = default == true
            local function setValue(nextValue)
                value = nextValue
                tween(track, 0.14, { BackgroundColor3 = value and THEME.Red or THEME.Border })
                tween(knob, 0.14, {
                    Position = value and UDim2.new(1, -20, 0.5, -8) or UDim2.fromOffset(3, 3),
                })
                if callback then callback(value) end
            end
            track.Activated:Connect(function() setValue(not value) end)
            return {
                Get = function() return value end,
                Set = setValue,
            }
        end

        function section:AddSlider(text, min, max, default, callback)
            min, max = min or 0, max or 100
            local value = math.clamp(default or min, min, max)
            local wrap = create("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 48),
            }, self.Items)

            local nameLabel = label(wrap, text, 12, THEME.Text)
            nameLabel.Size = UDim2.new(1, -55, 0, 20)
            local valueLabel = label(wrap, tostring(value), 11, THEME.Red)
            valueLabel.TextXAlignment = Enum.TextXAlignment.Right
            valueLabel.Position = UDim2.new(1, -48, 0, 0)
            valueLabel.Size = UDim2.fromOffset(48, 20)

            local bar = create("TextButton", {
                AutoButtonColor = false,
                Text = "",
                BackgroundColor3 = THEME.Border,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(0, 29),
                Size = UDim2.new(1, 0, 0, 5),
            }, wrap)
            corner(bar, 8)

            local fill = create("Frame", {
                BackgroundColor3 = THEME.Red,
                BorderSizePixel = 0,
                Size = UDim2.new((value - min) / math.max(max - min, 1), 0, 1, 0),
            }, bar)
            corner(fill, 8)

            local knob = create("Frame", {
                BackgroundColor3 = THEME.White,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new((value - min) / math.max(max - min, 1), 0, 0.5, 0),
                Size = UDim2.fromOffset(13, 13),
            }, bar)
            corner(knob, 20)

            local function setFromX(x)
                local ratio = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                value = math.floor(min + (max - min) * ratio + 0.5)
                local progress = (value - min) / math.max(max - min, 1)
                fill.Size = UDim2.new(progress, 0, 1, 0)
                knob.Position = UDim2.new(progress, 0, 0.5, 0)
                valueLabel.Text = tostring(value)
                if callback then callback(value) end
            end

            local sliding = false
            bar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = true
                    setFromX(input.Position.X)
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Touch) then
                    setFromX(input.Position.X)
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = false
                end
            end)

            return {
                Get = function() return value end,
                Set = function(nextValue)
                    value = math.clamp(nextValue, min, max)
                    local progress = (value - min) / math.max(max - min, 1)
                    fill.Size = UDim2.new(progress, 0, 1, 0)
                    knob.Position = UDim2.new(progress, 0, 0.5, 0)
                    valueLabel.Text = tostring(value)
                    if callback then callback(value) end
                end,
            }
        end

        function section:AddDropdown(text, options, callback)
            local selected = nil
            local expanded = false
            local wrap = create("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 36),
                ClipsDescendants = false,
                ZIndex = 3,
            }, self.Items)

            local drop = button(wrap, text .. "   ▾", UDim2.new(1, 0, 0, 34))
            drop.TextXAlignment = Enum.TextXAlignment.Left
            drop.TextSize = 12
            drop.ZIndex = 4

            local choices = create("Frame", {
                BackgroundColor3 = THEME.Sidebar,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(0, 39),
                Size = UDim2.new(1, 0, 0, 0),
                ClipsDescendants = true,
                Visible = false,
                ZIndex = 8,
            }, wrap)
            corner(choices, 8)
            stroke(choices, THEME.Border, 0.1)
            local choiceLayout = makeList(choices, 2)

            local function close()
                expanded = false
                tween(choices, 0.14, { Size = UDim2.new(1, 0, 0, 0) })
                task.delay(0.15, function()
                    if not expanded then choices.Visible = false end
                end)
            end

            for _, option in ipairs(options or {}) do
                local choice = button(choices, tostring(option), UDim2.new(1, -8, 0, 28))
                choice.Position = UDim2.fromOffset(4, 0)
                choice.ZIndex = 9
                choice.Activated:Connect(function()
                    selected = option
                    drop.Text = tostring(option) .. "   ▾"
                    close()
                    if callback then callback(option) end
                end)
            end

            drop.Activated:Connect(function()
                expanded = not expanded
                if expanded then
                    choices.Visible = true
                    local height = math.min(#(options or {}) * 30 + 8, 150)
                    tween(choices, 0.14, { Size = UDim2.new(1, 0, 0, height) })
                else
                    close()
                end
            end)

            return {
                Get = function() return selected end,
                Set = function(option)
                    selected = option
                    drop.Text = tostring(option or text) .. "   ▾"
                    if callback then callback(option) end
                end,
            }
        end

        table.insert(tab.Sections, section)
        return section
    end

    table.insert(self._tabs, tab)
    if not self._selectedTab then
        self:SelectTab(tab)
    end
    return tab
end

function UI:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    for _, connection in ipairs(self._connections) do
        connection:Disconnect()
    end
    if self.Gui then
        self.Gui:Destroy()
    end
end

return UI