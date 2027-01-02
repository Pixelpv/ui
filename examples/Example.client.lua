-- Example.client.lua
-- Place Library.lua in a ModuleScript named Library, then require it.

local Zayro = require(script.Parent.Library)

local Window = Zayro.new({
    Name = "ZayroHub",
    Title = "ZAYRO HUB",
    Subtitle = "BLOX FRUITS  •  CONTROL CENTER",
    Size = UDim2.fromOffset(680, 440),
})

local Main = Window:CreateTab("Main", "⌂")
local Quest = Window:CreateTab("Quest", "◇")
local Sea = Window:CreateTab("Sea Events", "≈")
local Settings = Window:CreateTab("Settings", "⚙")

local Farm = Main:CreateSection("Main Farm")
Farm:AddToggle("Auto Farm Level", false, function(enabled)
    print("Auto Farm Level:", enabled)
end)
Farm:AddToggle("Auto Farm Boss", false, function(enabled)
    print("Auto Farm Boss:", enabled)
end)
Farm:AddButton("Stop All", function()
    print("Stop all requested")
end)

local QuestSection = Quest:CreateSection("Progression")
QuestSection:AddDropdown("Select Quest", {
    "Bartilo",
    "Saber",
    "Tushita",
    "Yama",
    "CDK",
}, function(value)
    print("Quest selected:", value)
end)

local SeaConfig = Sea:CreateSection("Sea Config")
SeaConfig:AddDropdown("Select Boat", {
    "Guardian",
    "Beast Hunter",
    "Sleigh",
}, function(value)
    print("Boat:", value)
end)
SeaConfig:AddSlider("Boat Height", 1, 100, 9, function(value)
    print("Boat height:", value)
end)

local UiSettings = Settings:CreateSection("Interface")
UiSettings:AddToggle("Show Notifications", true, function(enabled)
    print("Notifications:", enabled)
end)
UiSettings:AddButton("Test Notification", function()
    Window:Notify("Zayro Hub", "Interface loaded successfully.")
end)

Window:Notify("Zayro Hub", "UI loaded successfully.")
