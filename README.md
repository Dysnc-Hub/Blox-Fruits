-- ============================================================
-- Fisch Teleport | WindUI
-- ============================================================

local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local teleportEnabled = false
local savedPosition = nil
local selectedOption = nil

local SAVED_KEY = "Minha Posição Salva"

local locations = {
    { name = "Madeira de Musgo",               pos = Vector3.new(392.83, 134.58, 250.39) },
    { name = "Baía de Roslit",                 pos = Vector3.new(-1471.19, 133.00, 655.28) },
    { name = "Sunstone Island",                pos = Vector3.new(-925.16, 134.04, -1125.12) },
    { name = "Altar do Guardião",              pos = Vector3.new(18.84, 153.09, -1019.27) },
    { name = "Pântano de Mushgrove",           pos = Vector3.new(2550.11, 132.58, -856.15) },
    { name = "Vertigem",                       pos = Vector3.new(-106.97, -731.91, 1208.69) },
    { name = "The Deeps",                      pos = Vector3.new(941.78, -714.97, 1266.91) },
    { name = "Coral Bastion",                  pos = Vector3.new(2460.42, -1096.09, 749.26) },
    { name = "Ruínas Colapsadas",              pos = Vector3.new(3134.37, -1101.95, 1601.48) },
    { name = "Ruínas Coroadas",                pos = Vector3.new(3121.54, -1126.79, 2040.72) },
    { name = "Local de Música Subterrâneo",    pos = Vector3.new(2030.14, -644.93, 2469.19) },
    { name = "Calm Zone",                      pos = Vector3.new(-4371.92, -11176.09, 3708.25) },
    { name = "Toxic Grove",                    pos = Vector3.new(-2700.14, -311.82, -2287.74) },
    { name = "Living Garden",                  pos = Vector3.new(-2477.22, -317.67, -2873.75) },
    { name = "Skycrest",                       pos = Vector3.new(2753.76, 1619.81, 838.99) },
    { name = "Ancient Island",                 pos = Vector3.new(5977.33, 199.50, 328.27) },
}

-- ============================================================
-- Função de teleporte
-- ============================================================
local function teleportTo(position)
    local character = LocalPlayer.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.SeatPart then
        humanoid.Sit = false
        task.wait(0.1)
    end

    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    hrp.CFrame = CFrame.new(position + Vector3.new(0, 5, 0))
    task.wait(0.2)
end

-- ============================================================
-- Resolve a escolha e teleporta
-- ============================================================
local function resolveAndTeleport(option)
    if not option or option == "" then return end

    if option == SAVED_KEY then
        if not savedPosition then
            WindUI:Notify({
                Title = "Teleporte",
                Content = "Nenhuma posição salva. Use 'Salvar Posição Atual' primeiro.",
                Duration = 3,
            })
            return
        end
        teleportTo(savedPosition)
        WindUI:Notify({
            Title = "Teleporte",
            Content = "Teleportado para a posição salva.",
            Duration = 2,
        })
        return
    end

    for _, loc in ipairs(locations) do
        if loc.name == option then
            teleportTo(loc.pos)
            WindUI:Notify({
                Title = "Teleporte",
                Content = "Teleportado para " .. option,
                Duration = 2,
            })
            return
        end
    end
end

-- ============================================================
-- Janela principal
-- ============================================================
local Window = WindUI:CreateWindow({
    Title = "Fisch Teleport",
    Icon = "fish",
    Author = "karpa",
    Folder = "FischTeleport",
})

local TeleportTab = Window:Tab({
    Title = "Teleporte",
    Icon = "map-pin",
})

-- ============================================================
-- Toggle "Teleporta"
-- ============================================================
TeleportTab:Toggle({
    Title = "Teleporta",
    Desc = "Ativa ou desativa o sistema de teleporte",
    Icon = "zap",
    Value = false,
    Callback = function(state)
        teleportEnabled = state
        WindUI:Notify({
            Title = "Teleporte",
            Content = state and "Ativado" or "Desativado",
            Duration = 2,
        })

        if state and selectedOption then
            resolveAndTeleport(selectedOption)
        end
    end,
})

-- ============================================================
-- Botão "Salvar Posição Atual"
-- ============================================================
TeleportTab:Button({
    Title = "Salvar Posição Atual",
    Desc = "Guarda a posição exata onde você está agora",
    Icon = "save",
    Callback = function()
        local character = LocalPlayer.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        savedPosition = hrp.Position
        WindUI:Notify({
            Title = "Posição Salva",
            Content = string.format("X: %.2f   Y: %.2f   Z: %.2f",
                savedPosition.X, savedPosition.Y, savedPosition.Z),
            Duration = 4,
        })
    end,
})

-- ============================================================
-- Dropdown de áreas
-- ============================================================
local areaNames = {}
for _, loc in ipairs(locations) do
    table.insert(areaNames, loc.name)
end
table.insert(areaNames, SAVED_KEY)

TeleportTab:Dropdown({
    Title = "Áreas",
    Desc = "Selecione uma área para teleportar (apenas uma por vez)",
    Values = areaNames,
    Callback = function(option)
        selectedOption = option

        if not teleportEnabled then
            WindUI:Notify({
                Title = "Área selecionada",
                Content = "Ative o toggle 'Teleporta' para ir até " .. tostring(option),
                Duration = 3,
            })
            return
        end

        resolveAndTeleport(option)
    end,
})

-- ============================================================
-- Botão "Ir para a Área Selecionada"
-- ============================================================
TeleportTab:Button({
    Title = "Ir para a Área Selecionada",
    Desc = "Teleporta para a área atualmente escolhida no Dropdown",
    Icon = "navigation",
    Callback = function()
        if not teleportEnabled then
            WindUI:Notify({
                Title = "Teleporte",
                Content = "Ative o toggle 'Teleporta' primeiro.",
                Duration = 3,
            })
            return
        end
        if not selectedOption then
            WindUI:Notify({
                Title = "Teleporte",
                Content = "Nenhuma área selecionada no Dropdown.",
                Duration = 3,
            })
            return
        end
        resolveAndTeleport(selectedOption)
    end,
})
