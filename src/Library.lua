-- ZAYRO UI | Biblioteca para experiências próprias no Roblox Studio
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Player = Players.LocalPlayer
local UI = {}
local C = {
    bg = Color3.fromRGB(13, 14, 18),
    panel = Color3.fromRGB(20, 21, 27),
    item = Color3.fromRGB(29, 30, 38),
    stroke = Color3.fromRGB(48, 49, 59),
    text = Color3.fromRGB(244, 244, 248),
    muted = Color3.fromRGB(145, 147, 160),
    red = Color3.fromRGB(225, 45, 55),
    redDark = Color3.fromRGB(125, 24, 34),
}

local function new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function round(parent, radius)
    new("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, parent)
end

local function animate(obj, props)
    TweenService:Create(obj, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end

local function makeLabel(parent, text, size, color, font)
    return new("TextLabel", {
        BackgroundTransparency = 1, Text = text, TextSize = size or 12,
        TextColor3 = color or C.text, Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 22),
    }, parent)
end

local function drag(frame, handle)
    local active, origin, start
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            active, origin, start = true, input.Position, frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if active and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - origin
            frame.Position = UDim2.new(start.X.Scale, start.X.Offset + delta.X, start.Y.Scale, start.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then active = false end
    end)
end

function UI:CreateWindow(config)
    config = config or {}
    local gui = new("ScreenGui", {Name = "ZayroUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, Player:WaitForChild("PlayerGui"))
    local main = new("Frame", {
        Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(650, 420), BackgroundColor3 = C.bg, BorderSizePixel = 0,
    }, gui)
    round(main, 12)
    new("UIStroke", {Color = C.stroke, Thickness = 1}, main)

    local top = new("Frame", {Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = C.panel, BorderSizePixel = 0}, main)
    round(top, 12)
    local title = makeLabel(top, config.Title or "ZAYRO UI", 16, C.text, Enum.Font.GothamBold)
    title.Position, title.Size = UDim2.fromOffset(18, 7), UDim2.new(1, -80, 0, 24)
    local sub = makeLabel(top, config.Subtitle or "Interface Library", 11, C.muted)
    sub.Position, sub.Size = UDim2.fromOffset(19, 31), UDim2.new(1, -80, 0, 17)

    local minimize = new("TextButton", {
        Text = "—", TextSize = 18, Font = Enum.Font.GothamBold, TextColor3 = C.text,
        BackgroundColor3 = C.item, BorderSizePixel = 0, Size = UDim2.fromOffset(34, 30),
        Position = UDim2.new(1, -47, 0, 14), AutoButtonColor = false,
    }, top)
    round(minimize, 7)

    local body = new("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -58)}, main)
    local side = new("Frame", {BackgroundColor3 = C.panel, BorderSizePixel = 0, Size = UDim2.new(0, 155, 1, 0)}, body)
    local tabs = new("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(9, 13),
        Size = UDim2.new(1, -18, 1, -22), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2, ScrollBarImageColor3 = C.red,
    }, side)
    new("UIListLayout", {Padding = UDim.new(0, 7)}, tabs)
    local pages = new("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(155, 0), Size = UDim2.new(1, -155, 1, 0)}, body)

    local window = {_tabs = {}, _tabList = tabs, _pages = pages}
    function window:CreateTab(tabName)
        local button = new("TextButton", {
            Text = "   " .. tabName, TextSize = 12, Font = Enum.Font.GothamSemibold,
            TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundColor3 = C.panel, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 35), AutoButtonColor = false,
        }, self._tabList)
        round(button, 7)
        local marker = new("Frame", {BackgroundColor3 = C.red, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 6), Size = UDim2.new(0, 3, 1, -12), Visible = false}, button)
        round(marker, 3)
        local page = new("ScrollingFrame", {
            BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(17, 14),
            Size = UDim2.new(1, -34, 1, -28), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3, ScrollBarImageColor3 = C.red, Visible = false,
        }, self._pages)
        new("UIListLayout", {Padding = UDim.new(0, 11)}, page)
        local tab = {Page = page}
        function tab:CreateSection(sectionName)
            local frame = new("Frame", {BackgroundColor3 = C.panel, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 45), AutomaticSize = Enum.AutomaticSize.Y}, self.Page)
            round(frame, 9)
            new("UIStroke", {Color = C.stroke, Thickness = 1}, frame)
            local heading = makeLabel(frame, sectionName, 13, C.text, Enum.Font.GothamBold)
            heading.Position, heading.Size = UDim2.fromOffset(12, 7), UDim2.new(1, -24, 0, 22)
            local content = new("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(11, 34), Size = UDim2.new(1, -22, 0, 0), AutomaticSize = Enum.AutomaticSize.Y}, frame)
            new("UIListLayout", {Padding = UDim.new(0, 7)}, content)
            new("UIPadding", {PaddingBottom = UDim.new(0, 11)}, content)
            local section = {}

            function section:CreateButton(opt)
                opt = opt or {}
                local b = new("TextButton", {Text = opt.Name or "Button", TextSize = 12, Font = Enum.Font.GothamSemibold, TextColor3 = C.text, BackgroundColor3 = C.item, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 35), AutoButtonColor = false}, content)
                round(b, 7)
                b.MouseEnter:Connect(function() animate(b, {BackgroundColor3 = C.redDark}) end)
                b.MouseLeave:Connect(function() animate(b, {BackgroundColor3 = C.item}) end)
                b.Activated:Connect(function() if opt.Callback then task.spawn(opt.Callback) end end)
                return b
            end

            function section:CreateToggle(opt)
                opt = opt or {}
                local state = opt.Default == true
                local row = new("Frame", {BackgroundColor3 = C.item, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 37)}, content)
                round(row, 7)
                local txt = makeLabel(row, opt.Name or "Toggle", 12, C.text)
                txt.Position, txt.Size = UDim2.fromOffset(10, 0), UDim2.new(1, -60, 1, 0)
                local switch = new("TextButton", {Text = "", BackgroundColor3 = state and C.red or C.stroke, BorderSizePixel = 0, Size = UDim2.fromOffset(34, 18), Position = UDim2.new(1, -44, 0.5, -9), AutoButtonColor = false}, row)
                round(switch, 20)
                local dot = new("Frame", {BackgroundColor3 = C.text, BorderSizePixel = 0, Size = UDim2.fromOffset(12, 12), Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.fromOffset(3, 3)}, switch)
                round(dot, 20)
                local function set(value)
                    state = value == true
                    animate(switch, {BackgroundColor3 = state and C.red or C.stroke})
                    animate(dot, {Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.fromOffset(3, 3)})
                    if opt.Callback then task.spawn(opt.Callback, state) end
                end
                switch.Activated:Connect(function() set(not state) end)
                return {Set = set, Get = function() return state end, Frame = row}
            end

            function section:CreateSlider(opt)
                opt = opt or {}
                local min, max = opt.Min or 0, opt.Max or 100
                local value = math.clamp(opt.Default or min, min, max)
                local row = new("Frame", {BackgroundColor3 = C.item, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 57)}, content)
                round(row, 7)
                local txt = makeLabel(row, opt.Name or "Slider", 12, C.text)
                txt.Position, txt.Size = UDim2.fromOffset(10, 4), UDim2.new(1, -65, 0, 20)
                local number = makeLabel(row, tostring(value), 11, C.muted)
                number.TextXAlignment, number.Position, number.Size = Enum.TextXAlignment.Right, UDim2.new(1, -52, 0, 4), UDim2.fromOffset(42, 20)
                local bar = new("Frame", {BackgroundColor3 = C.stroke, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 36), Size = UDim2.new(1, -20, 0, 5)}, row)
                round(bar, 4)
                local fill = new("Frame", {BackgroundColor3 = C.red, BorderSizePixel = 0, Size = UDim2.new((value-min)/math.max(max-min, 1), 0, 1, 0)}, bar)
                round(fill, 4)
                local hit = new("TextButton", {Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, -8)}, bar)
                local function set(v)
                    value = math.clamp(v, min, max)
                    local pct = (value-min)/math.max(max-min, 1)
                    fill.Size = UDim2.new(pct, 0, 1, 0)
                    number.Text = tostring(math.floor(value*100)/100)
                    if opt.Callback then task.spawn(opt.Callback, value) end
                end
                local function update(input)
                    set(min + (max-min) * math.clamp((input.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1))
                end
                hit.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then update(input) end
                end)
                UserInputService.InputChanged:Connect(function(input)
                    if hit:IsDescendantOf(game) and input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then update(input) end
                end)
                return {Set = set, Get = function() return value end, Frame = row}
            end

            function section:CreateDropdown(opt)
                opt = opt or {}
                local chosen, opened = opt.Default, false
                local choices = opt.Options or {}
                local row = new("Frame", {BackgroundColor3 = C.item, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 36), ClipsDescendants = true}, content)
                round(row, 7)
                local trigger = new("TextButton", {Text = (opt.Name or "Dropdown") .. "  •  " .. tostring(chosen or "Selecionar"), TextSize = 12, Font = Enum.Font.Gotham, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 36)}, row)
                local list = new("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(7, 37), Size = UDim2.new(1, -14, 0, #choices*28)}, row)
                new("UIListLayout", {Padding = UDim.new(0, 3)}, list)
                local function refresh() trigger.Text = (opt.Name or "Dropdown") .. "  •  " .. tostring(chosen or "Selecionar") end
                for _, choice in ipairs(choices) do
                    local b = new("TextButton", {Text = tostring(choice), TextSize = 11, Font = Enum.Font.Gotham, TextColor3 = C.muted, BackgroundColor3 = C.bg, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 25)}, list)
                    round(b, 5)
                    b.Activated:Connect(function()
                        chosen, opened = choice, false
                        refresh()
                        animate(row, {Size = UDim2.new(1, 0, 0, 36)})
                        if opt.Callback then task.spawn(opt.Callback, chosen) end
                    end)
                end
                trigger.Activated:Connect(function()
                    opened = not opened
                    animate(row, {Size = UDim2.new(1, 0, 0, opened and (40 + #choices*28) or 36)})
                end)
                return {Get = function() return chosen end, Set = function(v) chosen = v; refresh() end, Frame = row}
            end

            function section:CreateTextbox(opt)
                opt = opt or {}
                local box = new("TextBox", {Text = opt.Default or "", PlaceholderText = opt.Placeholder or "Digite aqui...", PlaceholderColor3 = C.muted, TextColor3 = C.text, TextSize = 12, Font = Enum.Font.Gotham, ClearTextOnFocus = false, BackgroundColor3 = C.item, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 35)}, content)
                round(box, 7)
                new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, box)
                box.FocusLost:Connect(function(enter) if opt.Callback then task.spawn(opt.Callback, box.Text, enter) end end)
                return box
            end
            return section
        end

        button.Activated:Connect(function()
            for _, item in ipairs(self._tabs) do item.Page.Visible = false; item.Button.TextColor3 = C.muted; item.Marker.Visible = false end
            page.Visible, button.TextColor3, marker.Visible = true, C.text, true
        end)
        table.insert(self._tabs, {Page = page, Button = button, Marker = marker})
        if #self._tabs == 1 then page.Visible, button.TextColor3, marker.Visible = true, C.text, true end
        return tab
    end

    local minimized = false
    minimize.Activated:Connect(function()
        minimized = not minimized
        body.Visible = not minimized
        animate(main, {Size = minimized and UDim2.fromOffset(650, 58) or UDim2.fromOffset(650, 420)})
        minimize.Text = minimized and "+" or "—"
    end)
    drag(main, top)
    function window:Destroy() gui:Destroy() end
    return window
end

return UI
