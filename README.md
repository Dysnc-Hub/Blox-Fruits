-- Join Discord For More Open Sources, Coming Soon https://discord.gg/axonic

repeat task.wait() until game:IsLoaded()

local players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local workspace = game:GetService("Workspace")
local tweens = game:GetService("TweenService")
local runService = game:GetService("RunService")
local player = players.LocalPlayer or players.PlayerAdded:Wait()
local enemies = workspace:WaitForChild("Enemies")
local env = (getgenv and getgenv()) or _G

if type(env.AxonicRawBloxFruitsStop) == "function" then
    env.AxonicRawBloxFruitsStop()
end

local sea = ({
    [2753915549] = "sea1", [85211729168715] = "sea1",
    [4442272183] = "sea2", [79091703265657] = "sea2",
    [7449423635] = "sea3", [100117331123089] = "sea3",
})[game.PlaceId]
if not sea then return end

local comm = storage:WaitForChild("Remotes"):WaitForChild("CommF_")
local net = storage:WaitForChild("Modules"):WaitForChild("Net")
local registerAttack = net:FindFirstChild("RE/RegisterAttack") or net:FindFirstChild("RegisterAttack")
local registerHit = net:FindFirstChild("RE/RegisterHit") or net:FindFirstChild("RegisterHit")

pcall(function() comm:InvokeServer("SetTeam", "Pirates") end)

local running = true
local speed = 75
local range = 65
local offset = Vector3.new(20, 25, 0)

local styles = {
    ["combat"] = true, ["dark step"] = true, ["black leg"] = true,
    ["electric"] = true, ["water kung fu"] = true, ["dragon breath"] = true,
    ["superhuman"] = true, ["death step"] = true, ["sharkman karate"] = true,
    ["electric claw"] = true, ["dragon talon"] = true, ["godhuman"] = true,
    ["sanguine art"] = true,
}

local function melee(tool)
    if not tool or not tool:IsA("Tool") then return false end
    if styles[tool.Name:lower()] then return true end
    local category = tostring(tool:GetAttribute("WeaponType") or tool.ToolTip or ""):lower()
    return category == "melee" or category == "fighting style"
end

local function equipMelee()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 or melee(character:FindFirstChildOfClass("Tool")) then return end

    local bag = player:FindFirstChildOfClass("Backpack")
    if not bag then return end
    local choice
    for _, tool in ipairs(bag:GetChildren()) do
        if melee(tool) then
            choice = tool
            if tool.Name:lower() == "combat" then break end
        end
    end
    if choice then humanoid:EquipTool(choice) end
end

local function characterRoot()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if humanoid and humanoid.Health > 0 then return root end
end

local function attack(mob)
    local root = characterRoot()
    local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
    if not root or not mob or not tool or not melee(tool) then return end
    if not registerAttack or not registerHit then return end

    local hits, primary, closest = {}, nil, math.huge
    for _, enemy in ipairs(enemies:GetChildren()) do
        if enemy.Name == mob.Name and enemy:IsA("Model") then
            local humanoid = enemy:FindFirstChildOfClass("Humanoid")
            local targetRoot = enemy:FindFirstChild("HumanoidRootPart")
            if humanoid and humanoid.Health > 0 and targetRoot then
                local distance = (targetRoot.Position - root.Position).Magnitude
                if distance <= range then
                    if distance < closest then
                        closest = distance
                        primary = enemy:FindFirstChild("Head") or targetRoot
                    end
                    for _, part in ipairs(enemy:GetChildren()) do
                        if part:IsA("BasePart") then
                            hits[#hits + 1] = {enemy, part}
                        end
                    end
                end
            end
        end
    end
    if primary then
        pcall(function()
            registerAttack:FireServer(0.0001)
            registerHit:FireServer(primary, hits)
        end)
    end
end

local quests = {
    sea1 = {
        {min = 1, max = 9, mob = "Bandit", id = "BanditQuest1", index = 1, position = CFrame.new(1045.96, 27.00, 1560.82)},
        {min = 10, max = 14, mob = "Monkey", id = "JungleQuest", index = 1, position = CFrame.new(-1448.51, 67.85, 11.46)},
        {min = 15, max = 29, mob = "Gorilla", id = "JungleQuest", index = 2, position = CFrame.new(-1129.88, 40.46, -525.42)},
        {min = 30, max = 39, mob = "Pirate", id = "BuggyQuest1", index = 1, position = CFrame.new(-1103.51, 13.75, 3896.09)},
        {min = 40, max = 59, mob = "Brute", id = "BuggyQuest1", index = 2, position = CFrame.new(-1140.08, 14.80, 4322.92)},
        {min = 60, max = 74, mob = "Desert Bandit", id = "DesertQuest", index = 1, position = CFrame.new(924.79, 6.44, 4481.58)},
        {min = 75, max = 89, mob = "Desert Officer", id = "DesertQuest", index = 2, position = CFrame.new(1608.28, 8.61, 4371.00)},
        {min = 90, max = 99, mob = "Snow Bandit", id = "SnowQuest", index = 1, position = CFrame.new(1354.34, 87.27, -1393.94)},
        {min = 100, max = 119, mob = "Snowman", id = "SnowQuest", index = 2, position = CFrame.new(1201.64, 144.57, -1550.06)},
        {min = 120, max = 149, mob = "Chief Petty Officer", id = "MarineQuest2", index = 1, position = CFrame.new(-4881.23, 22.65, 4273.75)},
        {min = 150, max = 174, mob = "Sky Bandit", id = "SkyQuest", index = 1, position = CFrame.new(-4953.20, 295.74, -2899.22)},
        {min = 175, max = 189, mob = "Dark Master", id = "SkyQuest", index = 2, position = CFrame.new(-5259.84, 391.39, -2229.03)},
        {min = 190, max = 209, mob = "Prisoner", id = "PrisonerQuest", index = 1, position = CFrame.new(5098.97, -0.32, 474.23)},
        {min = 210, max = 249, mob = "Dangerous Prisoner", id = "PrisonerQuest", index = 2, position = CFrame.new(5654.56, 15.63, 866.29)},
        {min = 250, max = 274, mob = "Toga Warrior", id = "ColosseumQuest", index = 1, position = CFrame.new(-1820.21, 51.68, -2740.66)},
        {min = 275, max = 299, mob = "Gladiator", id = "ColosseumQuest", index = 2, position = CFrame.new(-1292.83, 56.38, -3339.03)},
        {min = 300, max = 324, mob = "Military Soldier", id = "MagmaQuest", index = 1, position = CFrame.new(-5411.16, 11.08, 8454.29)},
        {min = 325, max = 374, mob = "Military Spy", id = "MagmaQuest", index = 2, position = CFrame.new(-5802.86, 86.26, 8828.85)},
        {min = 375, max = 399, mob = "Fishman Warrior", id = "FishmanQuest", index = 1, position = CFrame.new(60878.30, 18.48, 1543.75)},
        {min = 400, max = 449, mob = "Fishman Commando", id = "FishmanQuest", index = 2, position = CFrame.new(61922.63, 18.48, 1493.93)},
        {min = 450, max = 474, mob = "God's Guard", id = "SkyExp1Quest", index = 1, position = CFrame.new(-4710.04, 845.27, -1927.30)},
        {min = 475, max = 524, mob = "Shanda", id = "SkyExp1Quest", index = 2, position = CFrame.new(-7678.48, 5566.40, -497.21)},
        {min = 525, max = 549, mob = "Royal Squad", id = "SkyExp2Quest", index = 1, position = CFrame.new(-7624.25, 5658.13, -1467.35)},
        {min = 550, max = 624, mob = "Royal Soldier", id = "SkyExp2Quest", index = 2, position = CFrame.new(-7836.75, 5645.66, -1790.62)},
        {min = 625, max = 649, mob = "Galley Pirate", id = "FountainQuest", index = 1, position = CFrame.new(5551.02, 78.90, 3930.41)},
        {min = 650, max = math.huge, mob = "Galley Captain", id = "FountainQuest", index = 2, position = CFrame.new(5441.95, 42.50, 4950.09)},
    },

    sea2 = {
        {min = 700, max = 724, mob = "Raider", id = "Area1Quest", index = 1, position = CFrame.new(-728.32, 52.77, 2345.77)},
        {min = 725, max = 774, mob = "Mercenary", id = "Area1Quest", index = 2, position = CFrame.new(-1004.32, 80.15, 1424.61)},
        {min = 775, max = 799, mob = "Swan Pirate", id = "Area2Quest", index = 1, position = CFrame.new(1068.66, 137.61, 1322.10)},
        {min = 800, max = 874, mob = "Factory Staff", id = "Area2Quest", index = 2, position = CFrame.new(73.07, 81.86, -27.47)},
        {min = 875, max = 899, mob = "Marine Lieutenant", id = "MarineQuest3", index = 1, position = CFrame.new(-2821.37, 75.89, -3070.08)},
        {min = 900, max = 949, mob = "Marine Captain", id = "MarineQuest3", index = 2, position = CFrame.new(-1861.23, 80.17, -3254.69)},
        {min = 950, max = 974, mob = "Zombie", id = "ZombieQuest", index = 1, position = CFrame.new(-5657.77, 78.96, -928.68)},
        {min = 975, max = 999, mob = "Vampire", id = "ZombieQuest", index = 2, position = CFrame.new(-6037.66, 32.18, -1340.65)},
        {min = 1000, max = 1049, mob = "Snow Trooper", id = "SnowMountainQuest", index = 1, position = CFrame.new(549.14, 427.38, -5563.69)},
        {min = 1050, max = 1099, mob = "Winter Warrior", id = "SnowMountainQuest", index = 2, position = CFrame.new(1142.74, 475.63, -5199.41)},
        {min = 1100, max = 1124, mob = "Lab Subordinate", id = "IceSideQuest", index = 1, position = CFrame.new(-5707.47, 15.95, -4513.39)},
        {min = 1125, max = 1174, mob = "Horned Warrior", id = "IceSideQuest", index = 2, position = CFrame.new(-6341.36, 15.95, -5723.16)},
        {min = 1175, max = 1199, mob = "Magma Ninja", id = "FireSideQuest", index = 1, position = CFrame.new(-5449.67, 76.65, -5808.20)},
        {min = 1200, max = 1249, mob = "Lava Pirate", id = "FireSideQuest", index = 2, position = CFrame.new(-5213.33, 49.73, -4701.45)},
        {min = 1250, max = 1274, mob = "Ship Deckhand", id = "ShipQuest1", index = 1, position = CFrame.new(1206.05859, 149.568085, 33092.4883)},
        {min = 1275, max = 1299, mob = "Ship Engineer", id = "ShipQuest1", index = 2, position = CFrame.new(1036.78174, 64.2843781, 33074.1406)},
        {min = 1300, max = 1324, mob = "Ship Steward", id = "ShipQuest2", index = 1, position = CFrame.new(1006.87549, 149.008331, 33366.9531)},
        {min = 1325, max = 1349, mob = "Ship Officer", id = "ShipQuest2", index = 2, position = CFrame.new(1182.53186, 204.897339, 33445.6094)},
        {min = 1350, max = 1374, mob = "Arctic Warrior", id = "FrostQuest", index = 1, position = CFrame.new(5966.24, 62.97, -6179.38)},
        {min = 1375, max = 1424, mob = "Snow Lurker", id = "FrostQuest", index = 2, position = CFrame.new(5407.07, 69.19, -6880.88)},
        {min = 1425, max = 1450, mob = "Sea Soldier", id = "ForgottenQuest", index = 1, position = CFrame.new(-2898.77637, 27.0079823, -9776.4082)},
        {min = 1450, max = math.huge, mob = "Water Fighter", id = "ForgottenQuest", index = 2, position = CFrame.new(-3309.07349, 325.16803, -10422.4375)}
    },

    sea3 = {
        {min = 1500, max = 1524, mob = "Pirate Millionaire", id = "PiratePortQuest", index = 1, position = CFrame.new(-246.00, 47.31, 5584.10)},
        {min = 1525, max = 1574, mob = "Pistol Billionaire", id = "PiratePortQuest", index = 2, position = CFrame.new(-187.33, 86.24, 6013.51)},
        {min = 1575, max = 1599, mob = "Dragon Crew Warrior", id = "DragonCrewQuest", index = 1, position = CFrame.new(7014.84, 196.36, -1024.29)},
        {min = 1600, max = 1624, mob = "Dragon Crew Archer", id = "DragonCrewQuest", index = 2, position = CFrame.new(6792.60, 535.42, 454.47)},
        {min = 1625, max = 1649, mob = "Hydra Enforcer", id = "VenomCrewQuest", index = 1, position = CFrame.new(4704.02, 1043.86, 679.61)},
        {min = 1650, max = 1699, mob = "Venomous Assailant", id = "VenomCrewQuest", index = 2, position = CFrame.new(4731.27, 1090.17, 1078.17)},
        {min = 1700, max = 1724, mob = "Marine Commodore", id = "MarineTreeIsland", index = 1, position = CFrame.new(2286.00, 73.13, -7159.80)},
        {min = 1725, max = 1774, mob = "Marine Rear Admiral", id = "MarineTreeIsland", index = 2, position = CFrame.new(3656.77, 160.52, -7001.59)},
        {min = 1775, max = 1824, mob = "Fishman Raider", id = "DeepForestIsland3", index = 1, position = CFrame.new(-10407.52, 331.76, -8368.51)},
        {min = 1825, max = 1849, mob = "Forest Pirate", id = "DeepForestIsland", index = 1, position = CFrame.new(-13274.47, 332.37, -7769.58)},
        {min = 1850, max = 1899, mob = "Mythological Pirate", id = "DeepForestIsland", index = 2, position = CFrame.new(-13680.60, 501.08, -6991.18)},
        {min = 1900, max = 1924, mob = "Jungle Pirate", id = "DeepForestIsland2", index = 1, position = CFrame.new(-12256.16, 331.73, -10485.83)},
        {min = 1925, max = 1974, mob = "Musketeer Pirate", id = "DeepForestIsland2", index = 2, position = CFrame.new(-13457.90, 391.54, -9859.17)},
        {min = 1975, max = 1999, mob = "Reborn Skeleton", id = "HauntedQuest1", index = 1, position = CFrame.new(-8763.72, 165.72, 6159.86)},
        {min = 2000, max = 2024, mob = "Living Zombie", id = "HauntedQuest1", index = 2, position = CFrame.new(-10144.13, 138.62, 5838.08)},
        {min = 2025, max = 2049, mob = "Demonic Soul", id = "HauntedQuest2", index = 1, position = CFrame.new(-9505.87, 172.10, 6158.99)},
        {min = 2050, max = 2074, mob = "Posessed Mummy", id = "HauntedQuest2", index = 2, position = CFrame.new(-9582.02, 6.25, 6205.47)},
        {min = 2075, max = 2099, mob = "Peanut Scout", id = "NutsIslandQuest", index = 1, position = CFrame.new(-2143.24, 47.72, -10029.99)},
        {min = 2100, max = 2124, mob = "Peanut President", id = "NutsIslandQuest", index = 2, position = CFrame.new(-1859.35, 38.10, -10422.42)},
        {min = 2125, max = 2149, mob = "Ice Cream Chef", id = "IceCreamIslandQuest", index = 1, position = CFrame.new(-872.24, 65.81, -10919.95)},
        {min = 2150, max = 2199, mob = "Ice Cream Commander", id = "IceCreamIslandQuest", index = 2, position = CFrame.new(-558.06, 112.04, -11290.77)},
        {min = 2200, max = 2224, mob = "Cookie Crafter", id = "CakeQuest1", index = 1, position = CFrame.new(-2374.13, 37.79, -12125.30)},
        {min = 2225, max = 2249, mob = "Cake Guard", id = "CakeQuest1", index = 2, position = CFrame.new(-1598.30, 43.77, -12244.58)},
        {min = 2250, max = 2274, mob = "Baking Staff", id = "CakeQuest2", index = 1, position = CFrame.new(-1887.80, 77.61, -12998.35)},
        {min = 2275, max = 2299, mob = "Head Baker", id = "CakeQuest2", index = 2, position = CFrame.new(-2216.18, 82.88, -12869.29)},
        {min = 2300, max = 2324, mob = "Cocoa Warrior", id = "ChocQuest1", index = 1, position = CFrame.new(-21.55, 80.57, -12352.38)},
        {min = 2325, max = 2349, mob = "Chocolate Bar Battler", id = "ChocQuest1", index = 2, position = CFrame.new(582.59, 77.18, -12463.16)},
        {min = 2350, max = 2374, mob = "Sweet Thief", id = "ChocQuest2", index = 1, position = CFrame.new(165.18, 76.05, -12600.83)},
        {min = 2375, max = 2399, mob = "Candy Rebel", id = "ChocQuest2", index = 2, position = CFrame.new(134.86, 77.24, -12876.54)},
        {min = 2400, max = 2449, mob = "Candy Pirate", id = "CandyQuest1", index = 1, position = CFrame.new(-1310.50, 26.01, -14562.40)},
        {min = 2450, max = 2474, mob = "Isle Outlaw", id = "TikiQuest1", index = 1, position = CFrame.new(-16303.14, 188.16, -268.92)},
        {min = 2475, max = 2524, mob = "Island Boy", id = "TikiQuest1", index = 2, position = CFrame.new(-16303.14, 188.16, -268.92)},
        {min = 2525, max = 2549, mob = "Isle Champion", id = "TikiQuest2", index = 2, position = CFrame.new(-16748.46, 94.38, 1129.71)},
        {min = 2550, max = 2599, mob = "Serpent Hunter", id = "TikiQuest3", index = 1, position = CFrame.new(-16959.27, 110.61, 1669.60)},
        {min = 2600, max = 2624, mob = "Reef Bandit", id = "SubmergedQuest1", index = 1, position = CFrame.new(11106, -2058, 9154)},
        {min = 2625, max = 2649, mob = "Coral Pirate", id = "SubmergedQuest1", index = 2, position = CFrame.new(10655, -2018, 9254)},
        {min = 2650, max = 2674, mob = "Sea Chanter", id = "SubmergedQuest2", index = 1, position = CFrame.new(10699, -1988, 9995)},
        {min = 2675, max = 2699, mob = "Ocean Prophet", id = "SubmergedQuest2", index = 2, position = CFrame.new(11110, -1950, 10128)},
        {min = 2700, max = math.huge, mob = "Grand Devotee", id = "SubmergedQuest3", index = 2, position = CFrame.new(9577, -1928, 9936)},
    }
}


local function level()
    local data = player:FindFirstChild("Data")
    local value = data and data:FindFirstChild("Level")
    return value and value.Value or 1
end

local function currentQuest()
    local currentLevel = level()
    for _, quest in ipairs(quests[sea]) do
        if currentLevel >= quest.min and currentLevel <= quest.max then
            return quest
        end
    end
end

local function questShown()
    local gui = player:FindFirstChildOfClass("PlayerGui")
    local main = gui and gui:FindFirstChild("Main")
    local frame = main and (main:FindFirstChild("Quest") or main:FindFirstChild("Quest", true))
    if not frame or not frame:IsA("GuiObject") or not frame.Visible then return false end
    local parent = frame.Parent
    while parent and parent ~= main do
        if parent:IsA("GuiObject") and not parent.Visible then return false end
        parent = parent.Parent
    end
    return true
end

local questMissingSince
local lastQuestAttempt = -math.huge
local function startQuest(quest)
    if questShown() then
        questMissingSince = nil
        return
    end

    local now = os.clock()
    if not questMissingSince then
        questMissingSince = now
        return
    end
    if now - questMissingSince < 2 or now - lastQuestAttempt < 5 then return end

    lastQuestAttempt = now
    pcall(function()
        comm:InvokeServer("StartQuest", quest.id, quest.index)
    end)
end

local function findMob(name)
    local root = characterRoot()
    if not root then return end
    local closest, target, prefix = math.huge, nil, name .. " ["
    for _, mob in ipairs(enemies:GetChildren()) do
        if mob.Name == name or mob.Name:sub(1, #prefix) == prefix then
            local humanoid = mob:FindFirstChildOfClass("Humanoid")
            local part = mob:FindFirstChild("HumanoidRootPart")
            if humanoid and part and humanoid.Health > 0 then
                local distance = (part.Position - root.Position).Magnitude
                if distance < closest then
                    closest, target = distance, mob
                end
            end
        end
    end
    return target
end

local function moveTo(quest, mob)
    local root = characterRoot()
    if not root then return end

    while running and root.Parent and characterRoot() == root and currentQuest() == quest do
        local targetRoot = mob and mob:FindFirstChild("HumanoidRootPart")
        local targetHumanoid = mob and mob:FindFirstChildOfClass("Humanoid")
        if mob and (not targetRoot or not targetHumanoid or targetHumanoid.Health <= 0) then break end

        local goal = (targetRoot and targetRoot.Position or quest.position.Position) + offset
        local direction = goal - root.Position
        local distance = direction.Magnitude
        if distance <= 5 then
            if mob then attack(mob) end
            break
        end

        local length = math.min(distance, 50)
        local nextPosition = root.Position + direction.Unit * length
        local tween = tweens:Create(root, TweenInfo.new(length / speed, Enum.EasingStyle.Linear), {
            CFrame = CFrame.new(nextPosition)
        })
        local done = false
        local connection = tween.Completed:Connect(function() done = true end)
        tween:Play()

        repeat
            task.wait(0.12)
            if mob then attack(mob) end
        until done or not running or characterRoot() ~= root or currentQuest() ~= quest
            or (mob and (not mob.Parent or targetHumanoid.Health <= 0))

        if not done then tween:Cancel() end
        connection:Disconnect()
        if not running or characterRoot() ~= root then break end
    end
end

local noclip = runService.Stepped:Connect(function()
    if not running or not player.Character then return end
    for _, part in ipairs(player.Character:GetDescendants()) do
        if part:IsA("BasePart") then part.CanCollide = false end
    end
end)

local Gui, ClosePopup, HubGui, GameGui
local UIS = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local Connections = {}
local function connect(signal, callback)
    local connection = signal:Connect(callback)
    Connections[#Connections + 1] = connection
    return connection
end

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local theme = {
    Window = Color3.fromRGB(13, 13, 15),
    Header = Color3.fromRGB(17, 17, 20),
    Card = Color3.fromRGB(20, 20, 24),
    Button = Color3.fromRGB(22, 22, 26),
    Hover = Color3.fromRGB(29, 30, 35),
    Border = Color3.fromRGB(40, 41, 47),
    BorderBright = Color3.fromRGB(64, 66, 75),
    Text = Color3.fromRGB(242, 243, 246),
    Muted = Color3.fromRGB(156, 158, 167),
    Faint = Color3.fromRGB(98, 100, 109),
    Active = Color3.fromRGB(118, 121, 136),
}

local function round(obj, n)
    make("UICorner", {CornerRadius = UDim.new(0, n)}, obj)
end
local function outline(obj, color, transparency)
    make("UIStroke", {Color = color or theme.Border, Thickness = 1, Transparency = transparency or .27}, obj)
end
local function label(parent, text, x, y, w, h, size, color, font)
    return make("TextLabel", {
        Position = UDim2.fromOffset(x,y), Size = UDim2.fromOffset(w,h),
        BackgroundTransparency = 1, Text = text, TextSize = size,
        TextColor3 = color or theme.Text, Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end
local function button(parent, text, x, y, w, h)
    local b = make("TextButton", {
        Position = UDim2.fromOffset(x,y), Size = UDim2.fromOffset(w,h),
        BackgroundColor3 = theme.Button, BorderSizePixel = 0, AutoButtonColor = false,
        Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = theme.Text,
    }, parent)
    round(b,3)
    outline(b)
    b.MouseEnter:Connect(function() b.BackgroundColor3 = theme.Hover end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = theme.Button end)
    return b
end

local function startupScale(viewport)
    return math.min(1, math.max(.12, math.min((viewport.X-48)/1226, (viewport.Y-32)/455)))
end

local function popup()
    local parent = player:WaitForChild("PlayerGui")
    local old = parent:FindFirstChild("AxonicBloxFruitsDiscord")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "AxonicBloxFruitsDiscord"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 100
    gui.Parent = parent
    Gui = gui

    local width, height = 360, 372

    local panel = make("Frame", {
        AnchorPoint = Vector2.new(1, .5),
        Position = UDim2.new(1, -14, .5, 0),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = theme.Window,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, gui)
    round(panel, 7)
    outline(panel, theme.BorderBright, .34)

    local scale = make("UIScale", {Scale = 1}, panel)

    local header = make("Frame", {
        Size = UDim2.new(1, 0, 0, 49),
        BackgroundColor3 = theme.Header,
        BorderSizePixel = 0
    }, panel)

    round(header, 7)

    make("Frame", {
        Position = UDim2.fromOffset(0, 7),
        Size = UDim2.new(1, 0, 1, -7),
        BackgroundColor3 = theme.Header,
        BorderSizePixel = 0
    }, header)

    make("Frame", {
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = theme.Border,
        BorderSizePixel = 0
    }, header)

    label(header, "Axonic", 15, 6, 220, 20, 15, theme.Text, Enum.Font.GothamBold)
    label(header, "Blox Fruits  /  Open Source", 15, 26, 225, 13, 10, theme.Muted)

    local dragHandle = make("TextButton", {
        Size = UDim2.new(1, -48, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        Active = true,
        AutoButtonColor = false,
        ZIndex = 2
    }, header)

    local close = make("TextButton", {
        Position = UDim2.new(1, -40, 0, 11),
        Size = UDim2.fromOffset(27, 27),
        BackgroundColor3 = theme.Button,
        Text = "×",
        TextSize = 15,
        Font = Enum.Font.GothamMedium,
        TextColor3 = theme.Muted,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 3
    }, header)
    round(close, 3)
    outline(close, theme.Border, .3)

    local popupConnections = {}

    local function popupConnect(signal, callback)
        local c = signal:Connect(callback)
        table.insert(popupConnections, c)
        return c
    end

    local function closePopup()
        for _, c in ipairs(popupConnections) do
            c:Disconnect()
        end
        table.clear(popupConnections)
        if gui.Parent then gui:Destroy() end
        if Gui == gui then Gui = nil end
        if ClosePopup == closePopup then ClosePopup = nil end
    end
    ClosePopup = closePopup

    close.MouseEnter:Connect(function()
        close.BackgroundColor3 = theme.Hover
    end)

    close.MouseLeave:Connect(function()
        close.BackgroundColor3 = theme.Button
    end)

    close.Activated:Connect(closePopup)

    local dragging = false
    local dragStart, startPosition, touchInput

    dragHandle.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end

        dragging = true
        dragStart = input.Position
        startPosition = panel.Position
        touchInput = kind == Enum.UserInputType.Touch and input or nil
    end)

    popupConnect(UIS.InputChanged, function(input)
        if not dragging or not panel.Parent then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input ~= touchInput then return end

        local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
        if not viewport then return end

        local delta = input.Position - dragStart
        local hw, hh = panel.AbsoluteSize.X * .5, panel.AbsoluteSize.Y * .5
        local x = viewport.X * startPosition.X.Scale + startPosition.X.Offset + delta.X
        local y = viewport.Y * startPosition.Y.Scale + startPosition.Y.Offset + delta.Y

        panel.Position = UDim2.fromOffset(
            math.clamp(x, math.min(panel.AbsoluteSize.X + 8, viewport.X * .5), math.max(panel.AbsoluteSize.X + 8, viewport.X - 8)),
            math.clamp(y, math.min(hh + 8, viewport.Y * .5), math.max(viewport.Y - hh - 8, viewport.Y * .5))
        )
    end)

    popupConnect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input == touchInput then
            dragging = false
            touchInput = nil
        end
    end)

    label(panel, "OPEN-SOURCE SCRIPTS", 15, 59, 220, 14, 10, theme.Faint, Enum.Font.GothamBold)

    for i, name in ipairs({"Blox Fruits", "Steal An Egg", "Murder Mystery 2", "RIVALS", "Fisch", "Shoot Animals", "Pet Simulator 99"}) do
        local row = make("Frame", {
            Position = UDim2.fromOffset(15, 79 + (i - 1) * 33),
            Size = UDim2.new(1, -30, 0, 29),
            BackgroundColor3 = theme.Card,
            BorderSizePixel = 0
        }, panel)

        round(row, 3)
        outline(row, theme.Border, .27)
        label(row, name, 13, 0, 285, 29, 12, theme.Text, Enum.Font.GothamMedium)
    end

    label(panel, "discord.gg/axonic", 15, 316, 180, 13, 10, theme.Muted)

    local copy = make("TextButton", {
        Position = UDim2.fromOffset(15, 336),
        Size = UDim2.new(1, -30, 0, 28),
        BackgroundColor3 = theme.Button,
        BorderSizePixel = 0,
        Text = "COPY DISCORD",
        TextSize = 11,
        TextColor3 = theme.Text,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false
    }, panel)

    round(copy, 4)
    outline(copy, theme.BorderBright, .3)

    copy.MouseEnter:Connect(function()
        copy.BackgroundColor3 = theme.Hover
    end)

    copy.MouseLeave:Connect(function()
        copy.BackgroundColor3 = theme.Button
    end)

    copy.Activated:Connect(function()
        local clipboard = setclipboard or toclipboard
        local copied = type(clipboard) == "function" and pcall(clipboard, "https://discord.gg/axonic")
        copy.Text = copied and "COPIED" or "discord.gg/axonic"
    end)

    local lastViewport

    local function fit()
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize
        if not viewport or viewport == lastViewport then return end

        lastViewport = viewport
        scale.Scale = startupScale(viewport)
        if not dragging then
            panel.Position = UDim2.new(1, -14, .5, 0)
        end
    end

    fit()
    popupConnect(runService.RenderStepped, function()
        if gui.Parent then fit() end
    end)
end

local function hubPopup()
    local parent = player:WaitForChild("PlayerGui")
    local old = parent:FindFirstChild("AxonicHubPromo")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "AxonicHubPromo"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 101
    gui.Parent = parent
    HubGui = gui

    local panel = make("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -14, 1, -14),
        Size = UDim2.fromOffset(264, 108),
        BackgroundColor3 = Color3.fromRGB(13, 13, 15),
        BorderSizePixel = 0
    }, gui)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, panel)
    make("UIStroke", {Color = Color3.fromRGB(64, 66, 75), Transparency = .34}, panel)
    local scale = make("UIScale", {Scale = 1}, panel)
    local function fit()
        local camera = workspace.CurrentCamera
        if camera then scale.Scale = startupScale(camera.ViewportSize) end
    end
    fit()
    connect(runService.RenderStepped, function() if gui.Parent then fit() end end)

    make("TextLabel", {
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -48, 0, 21),
        BackgroundTransparency = 1,
        Text = "Try Axonic Hub",
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = Color3.fromRGB(242, 243, 246),
        TextXAlignment = Enum.TextXAlignment.Left
    }, panel)

    make("TextLabel", {
        Position = UDim2.fromOffset(12, 31),
        Size = UDim2.new(1, -24, 0, 26),
        BackgroundTransparency = 1,
        Text = "Get access to more features.",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(156, 158, 167),
        TextXAlignment = Enum.TextXAlignment.Left
    }, panel)

    local close = make("TextButton", {
        Position = UDim2.new(1, -35, 0, 8),
        Size = UDim2.fromOffset(25, 25),
        BackgroundColor3 = Color3.fromRGB(22, 22, 26),
        BorderSizePixel = 0,
        Text = "×",
        Font = Enum.Font.GothamMedium,
        TextSize = 15,
        TextColor3 = Color3.fromRGB(156, 158, 167),
        AutoButtonColor = false
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 3)}, close)
    close.Activated:Connect(function()
        gui:Destroy()
        if HubGui == gui then HubGui = nil end
    end)

    local load = make("TextButton", {
        Position = UDim2.fromOffset(12, 66),
        Size = UDim2.new(1, -24, 0, 30),
        BackgroundColor3 = Color3.fromRGB(22, 22, 26),
        BorderSizePixel = 0,
        Text = "Load Script",
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(242, 243, 246),
        AutoButtonColor = false
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 4)}, load)
    make("UIStroke", {Color = Color3.fromRGB(64, 66, 75), Transparency = .3}, load)

    load.MouseEnter:Connect(function()
        load.BackgroundColor3 = Color3.fromRGB(29, 30, 35)
    end)
    load.MouseLeave:Connect(function()
        load.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
    end)

    local loading = false
    load.Activated:Connect(function()
        if loading then return end
        loading = true
        load.Text = "Loading..."
        local ok, loader = pcall(function()
            return assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/Kenniel123/AxonicHubLoader/refs/heads/main/AxonicHubLoader")))
        end)
        if not ok then
            loading = false
            if gui.Parent then load.Text = "Failed - Retry" end
            warn("[Axonic] Loader failed:", loader)
            return
        end
        if not gui.Parent then return end
        if type(env.AxonicRawBloxFruitsStop) == "function" then
            env.AxonicRawBloxFruitsStop()
        end
        local success, err = pcall(loader)
        if not success then warn("[Axonic] Hub failed:", err) end
    end)
end

local function decodeArtwork(value)
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local lookup = {}
    for i = 1, #alphabet do lookup[alphabet:sub(i,i)] = i - 1 end
    value = value:gsub("%s", "")
    local chunks = table.create(math.ceil(#value / 4))
    for i = 1, #value, 4 do
        local a,b,c,d = value:sub(i,i),value:sub(i+1,i+1),value:sub(i+2,i+2),value:sub(i+3,i+3)
        local n = lookup[a]*262144 + lookup[b]*4096 + (lookup[c] or 0)*64 + (lookup[d] or 0)
        local x,y,z = math.floor(n/65536)%256, math.floor(n/256)%256,n%256
        chunks[#chunks+1] = c == "=" and string.char(x) or d == "=" and string.char(x,y) or string.char(x,y,z)
    end
    return table.concat(chunks)
end

local artworkUrl = "https://raw.githubusercontent.com/Kenniel123/Hammer-Bound-Photo/refs/heads/main/Hammer%20Bound%20Photo"

local function showHammerBoundArtwork(image)
    local fetched, payload = pcall(game.HttpGet, game, artworkUrl)
    if not fetched or type(payload) ~= "string" then
        return false
    end
    payload = payload:gsub("\r", "")
    local pngData, pixelData = payload:match("^(.-)\n%-%-PIXELS%-%-\n(.*)$")
    if not pngData or not pixelData or not image.Parent then
        return false
    end

    local asset = getcustomasset or getsynasset
    if type(asset) == "function" and type(writefile) == "function" then
        local ok, uri = pcall(function()
            local name = "Axonic_HammerBound_Christmas.png"
            local bytes = decodeArtwork(pngData)
            assert(bytes:sub(1,8) == "\137PNG\r\n\26\n", "Invalid PNG data")
            writefile(name, bytes)
            return asset(name)
        end)
        if ok and type(uri) == "string" and uri ~= "" and image.Parent then
            image.Image = uri
            return true
        end
    end
    if not image.Parent then return false end
    local editable
    local ok = pcall(function()
        local data = decodeArtwork(pixelData)
        assert(#data == 768 + 320*180, "Invalid pixel data")
        editable = game:GetService("AssetService"):CreateEditableImage({Size = Vector2.new(320,180)})
        assert(editable, "EditableImage unavailable")
        local pixels = buffer.create(320*180*4)
        for i=0,320*180-1 do
            local color = data:byte(769+i)*3+1
            local r,g,b = data:byte(color,color+2)
            buffer.writeu32(pixels,i*4,r+g*256+b*65536+4278190080)
        end
        editable:WritePixelsBuffer(Vector2.zero, Vector2.new(320,180), pixels)
        assert(image.Parent, "Popup closed")
        image.ImageContent = Content.fromObject(editable)
    end)
    if ok then
        image.Destroying:Connect(function() if editable then editable:Destroy() end end)
        return true
    end
    if editable then pcall(function() editable:Destroy() end) end
    return false
end
local function gamePopup()
    local pg=player:WaitForChild("PlayerGui")
    local old=pg:FindFirstChild("AxonicHammerBoundPromo")
    if old then old:Destroy() end
    local gui=make("ScreenGui",{Name="AxonicHammerBoundPromo",ResetOnSpawn=false,DisplayOrder=103,IgnoreGuiInset=true},pg)
    GameGui=gui

    local width,height=474,232
    local panel=make("Frame",{
        AnchorPoint=Vector2.new(.5,.5),
        Position=UDim2.fromScale(.5,.5),
        Size=UDim2.fromOffset(width,height),
        BackgroundColor3=theme.Window,
        BorderSizePixel=0,
        ClipsDescendants=true
    },gui)
    round(panel,7)
    outline(panel,theme.BorderBright)
    local scale=make("UIScale",{Scale=1},panel)

    local header=make("Frame",{Size=UDim2.new(1,0,0,49),BackgroundColor3=theme.Header,BorderSizePixel=0},panel)
    round(header,7)
    make("Frame",{Position=UDim2.fromOffset(0,7),Size=UDim2.new(1,0,1,-7),BackgroundColor3=theme.Header,BorderSizePixel=0},header)
    make("Frame",{Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),BackgroundColor3=theme.Border,BorderSizePixel=0},header)
    label(header,"Play my Roblox game!",15,6,250,20,15,theme.Text,Enum.Font.GothamBold)
    label(header,"Hammer Bound  /  Christmas Update  /  16+",15,26,340,13,10,theme.Muted)

    local close=make("TextButton",{Position=UDim2.new(1,-40,0,11),Size=UDim2.fromOffset(27,27),BackgroundColor3=theme.Button,BorderSizePixel=0,Text="×",TextColor3=theme.Muted,TextSize=15,Font=Enum.Font.GothamMedium,AutoButtonColor=false},header)
    round(close,3)
    outline(close,theme.Border,.3)
    close.MouseEnter:Connect(function() close.BackgroundColor3=theme.Hover end)
    close.MouseLeave:Connect(function() close.BackgroundColor3=theme.Button end)
    close.Activated:Connect(function() gui:Destroy(); GameGui=nil end)

    local iconCard=make("Frame",{Position=UDim2.fromOffset(15,73),Size=UDim2.fromOffset(186,105),BackgroundColor3=theme.Card,BorderSizePixel=0,ClipsDescendants=true},panel)
    round(iconCard,5)
    outline(iconCard,theme.Border,.27)
    local icon=make("ImageLabel",{Position=UDim2.fromOffset(0,0),Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Image="",ScaleType=Enum.ScaleType.Fit},iconCard)
    make("UICorner",{CornerRadius=UDim.new(0,5)},icon)
    task.spawn(function()
        if not showHammerBoundArtwork(icon) and icon.Parent then
            local message=label(iconCard,"Artwork unavailable on this client",8,0,170,105,11,theme.Muted)
            message.TextWrapped=true
            message.TextXAlignment=Enum.TextXAlignment.Center
        end
    end)

    label(panel,"Hammer Bound",219,68,220,22,16,theme.Text,Enum.Font.GothamBold)
    local desc=label(panel,"Fight players with giant hammers, enjoy the Christmas update, and check out the new limited hammer.",219,95,235,50,12,theme.Muted,Enum.Font.Gotham)
    desc.TextWrapped=true
    desc.TextYAlignment=Enum.TextYAlignment.Top
    label(panel,"Support the game and join up if you want to try it out.",219,145,220,18,11,theme.Faint,Enum.Font.Gotham)

    local url="https://www.roblox.com/games/90816524951513/Hammer-Bound"
    local play=button(panel,"Play Game",219,174,108,32)
    local copy=button(panel,"Copy Link",334,174,108,32)
    local busy=false
    play.Activated:Connect(function()
        if busy then return end
        busy=true
        play.Text="Joining..."
        local ok=pcall(TeleportService.Teleport, TeleportService, 90816524951513, player)
        if not ok then
            play.Text="Try Again"
            busy=false
        else
            task.delay(8,function()
                if play.Parent then
                    play.Text="Play Game"
                    busy=false
                end
            end)
        end
    end)
    copy.Activated:Connect(function()
        local fn=setclipboard or toclipboard
        if type(fn)=="function" and pcall(fn,url) then
            copy.Text="Copied"
            task.delay(1.2,function() if copy.Parent then copy.Text="Copy Link" end end)
        else
            copy.Text="Unavailable"
            task.delay(1.2,function() if copy.Parent then copy.Text="Copy Link" end end)
        end
    end)

    local previous
    local function fit()
        local v=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
        if not v or v==previous then return end
        previous=v
        scale.Scale=startupScale(v)
    end
    fit()
    connect(runService.RenderStepped,function() if gui.Parent then fit() end end)
end


task.spawn(function()
    while running do
        task.wait(0.15)
        local root = characterRoot()
        local quest = currentQuest()
        if root and quest then
            equipMelee()
            startQuest(quest)
            local mob = findMob(quest.mob)
            if mob then
                moveTo(quest, mob)
            else
                moveTo(quest)
            end
        end
    end
end)

env.AxonicRawBloxFruitsStop = function()
    running = false
    noclip:Disconnect()
    for _, connection in ipairs(Connections) do
        connection:Disconnect()
    end
    table.clear(Connections)
    if ClosePopup then ClosePopup() elseif Gui then Gui:Destroy() end
    if HubGui then HubGui:Destroy(); HubGui = nil end
    if GameGui then GameGui:Destroy(); GameGui = nil end
    env.AxonicRawBloxFruitsStop = nil
end

for _, createPopup in ipairs({popup, hubPopup, gamePopup}) do
    local ok, err = pcall(createPopup)
    if not ok then warn(err) end
end
