-- LocalScript em StarterPlayer > StarterPlayerScripts
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RedlineUI = require(ReplicatedStorage:WaitForChild("RedlineUI"))

local window = RedlineUI.new({
    Title = "REDLINE",
    Subtitle = "CONTROL CENTER",
    ToggleKey = Enum.KeyCode.RightControl,
})

local main = window:AddTab("Main", "Ações e opções principais")
local general = main:AddSection("General")

general:AddLabel("Bem-vindo à sua interface.")
general:AddButton("Test Button", function()
    print("Redline UI: botão pressionado")
end)

general:AddToggle("Example Toggle", false, function(enabled)
    print("Toggle:", enabled)
end)

general:AddSlider("Walk Speed Demo", 0, 100, 25, function(value)
    print("Slider:", value)
end)

general:AddDropdown("Choose an option", {
    "Option One",
    "Option Two",
    "Option Three",
}, function(option)
    print("Selecionado:", option)
end)

local settings = window:AddTab("Settings", "Preferências da interface")
local appearance = settings:AddSection("Appearance")
appearance:AddLabel("Tema: Dark / Red")
appearance:AddToggle("Example Setting", true, function(enabled)
    print("Setting:", enabled)
end)
