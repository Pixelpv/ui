# Zayro UI

A lightweight Roblox Luau interface library for Zayro Hub.

## Style

- Dark surfaces with red accents
- Draggable window
- Sidebar tabs
- Sections and scrolling pages
- Buttons, toggles, labels, dropdowns and sliders
- Toast notifications
- Touch-friendly input support

## Installation

Place `src/Library.lua` in your project as a ModuleScript named `Library`, then require it from a LocalScript.

## Quick start

```lua
local Zayro = require(path.to.Library)

local Window = Zayro.new({
    Title = "ZAYRO HUB",
    Subtitle = "BLOX FRUITS  •  CONTROL CENTER",
})

local Main = Window:CreateTab("Main", "⌂")
local Farm = Main:CreateSection("Main Farm")

Farm:AddToggle("Auto Farm Level", false, function(enabled)
    print("Auto Farm Level:", enabled)
end)

Farm:AddButton("Stop All", function()
    print("Stop all")
end)

Window:Notify("Zayro Hub", "Loaded successfully")
```

See [examples/Example.client.lua](examples/Example.client.lua) for a fuller example.

## API

- `Zayro.new(options)` — creates the window.
- `Window:CreateTab(name, icon)` — creates a tab.
- `Tab:CreateSection(name)` — creates a section.
- `Section:AddButton(text, callback)`
- `Section:AddToggle(text, default, callback)` — returns `Set(value)` and `Get()`.
- `Section:AddLabel(text)`
- `Section:AddDropdown(text, values, callback)` — returns `Get()`.
- `Section:AddSlider(text, min, max, default, callback)` — returns `Set(value)` and `Get()`.
- `Window:Notify(title, message, duration)`
- `Window:Destroy()`

This repository contains UI components only; connect callbacks to your own project logic.
