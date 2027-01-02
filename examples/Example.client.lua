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
local function refreshDashboard()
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

-- SETTINGS
local Settings = Window:CreateTab("Settings", "settings")

local Interface = Settings:CreateSection("Interface")
Interface:AddToggle("Show Notifications", true, function(state)
    print("Notifications:", state)
end)
Interface:AddToggle("Compact Mode", false, function(state)
    print("Compact mode:", state)
end)
Interface:AddButton("Crimson theme", function()
    Window:SetAccent(Color3.fromRGB(235, 48, 65))
    Window:Notify("Appearance", "Crimson accent applied.")
end, "Restore the default Zayro red.")
Interface:AddButton("Ocean theme", function()
    Window:SetAccent(Color3.fromRGB(55, 145, 235))
    Window:Notify("Appearance", "Ocean accent applied.")
end, "Switch the accent to blue.")
Interface:AddButton("Violet theme", function()
    Window:SetAccent(Color3.fromRGB(151, 91, 235))
    Window:Notify("Appearance", "Violet accent applied.")
end, "Switch the accent to violet.")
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
