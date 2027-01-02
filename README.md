# Zayro UI

A lightweight Roblox Luau interface library for Zayro Hub, designed to be loaded directly from a Roblox executor (not Roblox Studio).

## Style

- Dark surfaces with red accents
- Draggable window
- Sidebar tabs with built-in Lucide-style vector icons
- Horizontal session navigation at the top of each tab, with scrollable session content
- Floating image button to restore the minimized window
- Buttons, toggles, labels, image labels and image toggles
- Dashboard, function search, keybind and appearance controls
- Toast notifications
- Touch-friendly input support

## Run from an executor

Copy the complete script from [examples/Example.client.lua](examples/Example.client.lua) and execute it in your executor.

The example downloads `src/Library.lua` from this repository using `game:HttpGet` and evaluates it with `loadstring`. Your executor must support those functions and permit the request. No ModuleScript or Roblox Studio setup is required.

## Quick start

```lua
local LibraryURL = "https://raw.githubusercontent.com/Pixelpv/ui/main/src/Library.lua"
local Zayro = loadstring(game:HttpGet(LibraryURL))()

local Window = Zayro.new({
    Title = "ZAYRO HUB",
    Subtitle = "BLOX FRUITS  •  CONTROL CENTER",
    MinimizeImage = "rbxassetid://74734086016648",
})

local Main = Window:CreateTab("Main", "house")
local Farm = Main:CreateSection("Main Farm")

Farm:AddToggle("Auto Farm Level", false, function(enabled)
    print("Auto Farm Level:", enabled)
end)

Farm:AddButton("Stop All", function()
    print("Stop all")
end)

Window:Notify("Zayro Hub", "Loaded successfully")
```

## API

- `Zayro.new(options)` — creates the window.
- `Window:CreateTab(name, icon)` — creates a tab. Use built-in icon names such as `house`, `swords`, `waves`, `settings`, `compass`, `shield`, `anchor`, `target`, `ship`, `skull`, `crown`, `map`, `zap`, `backpack`, `scroll`, or `fruit`. Existing text/emoji glyphs remain supported as a fallback.
- `Tab:CreateSection(name)` — creates a session tab in the horizontal bar at the top of the selected page; its controls appear below.
- `Section:AddButton(text, callback)`
- `Section:AddToggle(text, default, callback)` — returns `Set(value)` and `Get()`.
- `Section:AddLabel(text)`
- `Section:AddImageLabel(text, imageId, description)` — creates a label card with an image on the left.
- `Section:AddImageToggle(text, imageId, default, callback)` — creates a toggle row with an image on the left; returns `Set(value)` and `Get()`.
- `Section:AddDropdown(text, values, callback)` — returns `Get()`.
- `Section:AddSlider(text, min, max, default, callback)` — returns `Set(value)` and `Get()`.
- `Window:Minimize()` / `Window:Maximize()` — minimize to and restore from the floating image button.
- `Window:Notify(title, message, duration)`
- `Window:GetStats()` — returns tab, session and active-toggle counts.
- `Window:Search(query)` — filters controls by their labels.
- `Window:SetKeybind(keyCode)` — changes the keyboard minimize/restore shortcut.
- `Window:SetScale(value)` / `Window:SetTransparency(value)`
- `Window:Destroy()`

This repository contains UI components only; connect callbacks to your own project logic.
