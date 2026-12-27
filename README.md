# ZAYRO UI

Biblioteca de interface em **Luau** para experiências próprias no Roblox Studio.

Tema dark/preto com vermelho, janela arrastável, minimizar, abas, seções, botões, toggles, sliders, dropdowns e caixas de texto.

## Instalação

1. Crie um **ModuleScript** chamado `ZayroUI` em `ReplicatedStorage`.
2. Copie `src/Library.lua` para esse ModuleScript.
3. Crie um **LocalScript** em `StarterPlayer > StarterPlayerScripts`.
4. Use `examples/Example.client.lua` como referência.

## Componentes

- `window:CreateTab("Principal")`
- `tab:CreateSection("Geral")`
- `section:CreateButton({Name = "...", Callback = function() end})`
- `section:CreateToggle({Name = "...", Default = false, Callback = function(value) end})`
- `section:CreateSlider({Name = "...", Min = 0, Max = 100, Default = 25, Callback = function(value) end})`
- `section:CreateDropdown({Name = "...", Options = {"A", "B"}, Callback = function(value) end})`
- `section:CreateTextbox({Placeholder = "...", Callback = function(text) end})`

Todos os callbacks são opcionais. A biblioteca é destinada a interfaces de experiências próprias no Roblox Studio; não inclui executor nem integração com jogos de terceiros.
