-- Hub.lua
local BASE = "https://raw.githubusercontent.com/KarsZombie/Kars-Code/main/"

local Library = loadstring(game:HttpGet(BASE .. "Library.lua"))()

local Hub = Library:CreateWindow({ Name = "Kars Hub" })

local MainTab = Hub:CreateTab({ Name = "Principal" })
local PlayerTab = Hub:CreateTab({ Name = "Jogador" })

MainTab:CreateButton({
    Name = "Testar notificação",
    Callback = function()
        Hub:Notify("Kars Hub carregado com sucesso!", 3)
    end
})

PlayerTab:CreateToggle({
    Name = "Speed Hack",
    Default = false,
    Flag = "speed",
    Callback = function(state)
        local char = game.Players.LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.WalkSpeed = state and 50 or 16
        end
        Hub:Notify(state and "Speed ON" or "Speed OFF", 2)
    end
})
