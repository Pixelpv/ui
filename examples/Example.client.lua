-- Zayro UI - Executor showcase
-- Execute this script in your Roblox executor.

local LibraryURL = "https://raw.githubusercontent.com/Pixelpv/ui/main/src/Library.lua"

local loaded, Zayro = pcall(function()
    return loadstring(game:HttpGet(LibraryURL))()
end)

if not loaded or type(Zayro) ~= "table" then
    warn("[Zayro Hub] Could not load the UI library:", Zayro)
    return
end

local Window = Zayro.new({
    Name = "ZayroHub",
    Title = "ZAYRO HUB",
    Subtitle = "BLOX FRUITS  /  ADVANCED CONTROL CENTER",
    Size = UDim2.fromOffset(760, 485),
    MinimizeImage = "rbxassetid://74734086016648",
    ToggleKey = Enum.KeyCode.RightControl,
})

local refreshDashboard

-- MAIN
local Main = Window:CreateTab("Main", "house")

local Overview = Main:CreateSection("Overview")
Overview:AddLabel("LABEL TEST  •  Welcome to Zayro Hub.")
Overview:AddLabel("This is a styled information card. Labels now have their own visible panel.")

local Farming = Main:CreateSection("Farming")
Farming:AddToggle("Auto Farm Level", false, function(state)
    print("[Zayro] Auto Farm Level:", state)
    refreshDashboard()
end)
Farming:AddToggle("Auto Farm Boss", false, function(state)
    print("[Zayro] Auto Farm Boss:", state)
    refreshDashboard()
end)
Farming:AddToggle("Auto Farm Bone", false, function(state)
    print("[Zayro] Auto Farm Bone:", state)
    refreshDashboard()
end)
Farming:AddButton("Stop All Features", function()
    print("[Zayro] Stop All pressed")
    Window:Notify("Zayro Hub", "Stop All button pressed.")
end)

-- DASHBOARD
local Dashboard = Window:CreateTab("Dashboard", "target")
local Dash = Dashboard:CreateSection("Live Overview")
local tabCountLabel = Dash:AddLabel("Tabs: loading...")
local sessionCountLabel = Dash:AddLabel("Sessions: loading...")
local toggleCountLabel = Dash:AddLabel("Active toggles: 0")
refreshDashboard = function()
    local stats = Window:GetStats()
    tabCountLabel.Text = "Tabs available: " .. stats.Tabs
    sessionCountLabel.Text = "Sessions available: " .. stats.Sessions
    toggleCountLabel.Text = "Active toggles: " .. stats.ActiveToggles
end
refreshDashboard()
Dash:AddButton("Refresh dashboard", refreshDashboard, "Update the interface statistics.")

-- QUEST
local Quest = Window:CreateTab("Quest", "swords")

local Progression = Quest:CreateSection("Progression")
Progression:AddLabel("Choose a progression module to preview the dropdown.")
Progression:AddDropdown("Select Quest", {
    "Bartilo",
    "Saber",
    "Saber V2",
    "Tushita",
    "Yama",
    "Cursed Dual Katana",
}, function(value)
    print("[Zayro] Quest selected:", value)
end)
Progression:AddToggle("Auto Start Selected Quest", false, function(state)
    print("[Zayro] Auto Quest:", state)
end)

-- SEA EVENTS
local Sea = Window:CreateTab("Sea Events", "waves")

local Events = Sea:CreateSection("Sea Events")
Events:AddToggle("Auto Sea Events", false, function(state) print("Auto Sea Events:", state) end)
Events:AddToggle("Auto Sea Beast", false, function(state) print("Auto Sea Beast:", state) end)
Events:AddToggle("Auto Terrorshark", false, function(state) print("Auto Terrorshark:", state) end)
Events:AddToggle("Auto Ship Raid", false, function(state) print("Auto Ship Raid:", state) end)
Events:AddToggle("Auto Piranha", false, function(state) print("Auto Piranha:", state) end)

local SeaConfig = Sea:CreateSection("Sea Config")
SeaConfig:AddDropdown("Select Boat", {"Guardian", "Beast Hunter", "Sleigh"}, function(value)
    print("Boat:", value)
end)
SeaConfig:AddDropdown("Attack Mode", {"M1 Only", "Skills Only", "M1 + Skills"}, function(value)
    print("Attack mode:", value)
end)
SeaConfig:AddSlider("Boat Height", 1, 100, 9, function(value)
    print("Boat height:", value)
end)

-- FRUITS
local Fruits = Window:CreateTab("Fruits", "fruit")
local FruitStatus = Fruits:CreateSection("Fruit Status")
FruitStatus:AddImageLabel("Fruit Scanner", "rbxassetid://74734086016648", "Visual preview of the image label component.")
FruitStatus:AddImageToggle("Auto Collect Fruits", "rbxassetid://74734086016648", false, function(state)
    print("Auto Collect Fruits:", state)
    if refreshDashboard then refreshDashboard() end
end)
FruitStatus:AddImageToggle("Fruit Notifications", "rbxassetid://74734086016648", true, function(state)
    print("Fruit Notifications:", state)
    if refreshDashboard then refreshDashboard() end
end)
local FruitOptions = Fruits:CreateSection("Fruit Options")
FruitOptions:AddLabel("Fruit settings preview")
FruitOptions:AddDropdown("Fruit Priority", {"Dragon", "Kitsune", "Leopard", "Dough", "Any"}, function(value)
    print("Fruit priority:", value)
end)
FruitOptions:AddToggle("Auto Store Fruit", false, function(state)
    print("Auto Store Fruit:", state)
    if refreshDashboard then refreshDashboard() end
end)

-- TELEPORT
local Teleport = Window:CreateTab("Teleport", "map")
local Islands = Teleport:CreateSection("Islands")
Islands:AddImageLabel("Sea 1", "rbxassetid://74734086016648", "First Sea destination group.")
Islands:AddToggle("Show Sea 1 Locations", false, function(state) print("Sea 1 locations:", state) end)
Islands:AddToggle("Show Sea 2 Locations", false, function(state) print("Sea 2 locations:", state) end)
Islands:AddToggle("Show Sea 3 Locations", false, function(state) print("Sea 3 locations:", state) end)
local TravelOptions = Teleport:CreateSection("Travel Options")
TravelOptions:AddLabel("Travel configuration")
TravelOptions:AddDropdown("Select Sea", {"First Sea", "Second Sea", "Third Sea"})
TravelOptions:AddToggle("Safe Travel Preview", false, function(state) print("Safe travel preview:", state) end)

-- RACE
local Race = Window:CreateTab("Race", "shield")
local RaceProgress = Race:CreateSection("Race Progress")
RaceProgress:AddImageLabel("Race Overview", "rbxassetid://74734086016648", "Race feature status and options.")
RaceProgress:AddToggle("Auto Race V2", false, function(state) print("Auto Race V2:", state) end)
RaceProgress:AddToggle("Auto Race V3", false, function(state) print("Auto Race V3:", state) end)
RaceProgress:AddToggle("Auto Race Awakening", false, function(state) print("Auto Race Awakening:", state) end)
local RaceSettings = Race:CreateSection("Race Settings")
RaceSettings:AddDropdown("Select Race", {"Human", "Rabbit", "Shark", "Angel", "Ghoul", "Cyborg"})
RaceSettings:AddToggle("Race Notifications", true, function(state) print("Race notifications:", state) end)

-- MISC
local Misc = Window:CreateTab("Misc", "backpack")
local Utility = Misc:CreateSection("Utilities")
Utility:AddImageToggle("Auto Rejoin", "rbxassetid://74734086016648", false, function(state) print("Auto Rejoin:", state) end)
Utility:AddToggle("Performance Mode", false, function(state) print("Performance mode:", state) end)
Utility:AddToggle("Show Status Panel", true, function(state) print("Status panel:", state) end)
local Extra = Misc:CreateSection("Extra")
Extra:AddImageLabel("Zayro Hub", "rbxassetid://74734086016648", "Executor-ready UI library preview.")
Extra:AddLabel("More interface components can be added through CreateSection.")
Extra:AddButton("Show UI information", function()
    Window:Notify("Zayro UI", "Image labels and image toggles are available.")
end)

-- SETTINGS
local Settings = Window:CreateTab("Settings", "settings")

local Interface = Settings:CreateSection("Interface")
Interface:AddToggle("Show Notifications", true, function(state)
    print("Notifications:", state)
end)
Interface:AddToggle("Compact Mode", false, function(state)
    print("Compact mode:", state)
end)
Interface:AddSlider("Window scale", 55, 125, 100, function(value)
    Window:SetScale(value / 100)
end)
Interface:AddSlider("Panel transparency", 0, 45, 0, function(value)
    Window:SetTransparency(value / 100)
end)
Interface:AddLabel("Search functions from the search field at the top of the content area.")
Interface:AddLabel("Keyboard shortcut: Right Control. On mobile, use the floating image.")
Interface:AddButton("Test Notification", function()
    Window:Notify("Zayro Hub", "The notification system is working.")
    Window:Notify("Second notification", "Notifications stack instead of overlapping.")
end, "Show stacked notifications with a timer bar.")

local About = Settings:CreateSection("About")
About:AddLabel("Zayro Hub UI Library")
About:AddLabel("Executor-ready • Dark graphite • Crimson accent")

refreshDashboard()
Window:Notify("Zayro Hub", "Interface loaded successfully.")
