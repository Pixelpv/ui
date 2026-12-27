-- LocalScript em StarterPlayerScripts
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ZayroUI = require(ReplicatedStorage:WaitForChild("ZayroUI"))

local window = ZayroUI:CreateWindow({
    Title = "ZAYRO UI",
    Subtitle = "Painel de demonstração",
})

local tab = window:CreateTab("Principal")
local section = tab:CreateSection("Componentes")

section:CreateButton({
    Name = "Testar botão",
    Callback = function()
        print("Botão pressionado!")
    end,
})

section:CreateToggle({
    Name = "Ativar exemplo",
    Default = false,
    Callback = function(enabled)
        print("Ativado:", enabled)
    end,
})

section:CreateSlider({
    Name = "Intensidade",
    Min = 0,
    Max = 100,
    Default = 35,
    Callback = function(value)
        print("Valor:", value)
    end,
})

section:CreateDropdown({
    Name = "Modo",
    Options = {"Padrão", "Compacto", "Avançado"},
    Default = "Padrão",
    Callback = function(value)
        print("Selecionado:", value)
    end,
})

section:CreateTextbox({
    Placeholder = "Digite algo...",
    Callback = function(text)
        print("Texto:", text)
    end,
})

local settingsTab = window:CreateTab("Configurações")
local settings = settingsTab:CreateSection("Ações")
settings:CreateButton({
    Name = "Fechar interface",
    Callback = function()
        window:Destroy()
    end,
})
