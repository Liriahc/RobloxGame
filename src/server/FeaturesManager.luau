-- Sprint 2: Showcase Plaza, podium pamer, profile card, daily quest, streak, event token.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local SaveManager = require(script.Parent.SaveManager)

local FeaturesManager = {}

local plazaEvent = Instance.new("RemoteEvent", ReplicatedStorage)
plazaEvent.Name = "PlazaEvent"

local playerPodium = {}
local nextPodium = 1
local podiums = {}
local plaza = nil

local function notify(player, message)
    local event = ReplicatedStorage:FindFirstChild("HudEvent")
    if event then
        event:FireClient(player, { message = message })
    end
end

local function today()
    return os.date("!%Y-%m-%d")
end

local function findPet(name)
    for _, pet in ipairs(Config.Pets) do
        if pet.Name == name then return pet end
    end
    return Config.Pets[1]
end

local function titleFor(streak)
    if streak >= 7 then return "Setia" end
    if streak >= 3 then return "Rajin" end
    return "Pemula"
end

local function ensurePlaza()
    plaza = workspace:WaitForChild("ShowcasePlaza", 3)

    if not plaza then
        plaza = Instance.new("Folder")
        plaza.Name = "ShowcasePlaza"
        plaza.Parent = workspace

        local base = Instance.new("Part")
        base.Name = "PlazaBase"
        base.Size = Vector3.new(70, 1, 70)
        base.Position = Vector3.new(100, 5, 0)
        base.Anchored = true
        base.Color = Color3.fromRGB(70, 60, 100)
        base.Parent = plaza
    end

    podiums = {}
    for i = 1, Config.PodiumCount do
        local podium = plaza:FindFirstChild("Podium" .. i)
        if not podium then
            local angle = (i - 1) / Config.PodiumCount * math.pi * 2
            podium = Instance.new("Part")
            podium.Name = "Podium" .. i
            podium.Size = Vector3.new(4, 1, 4)
            podium.Position = Vector3.new(
                100 + math.cos(angle) * 20,
                6,
                math.sin(angle) * 20
            )
            podium.Anchored = true
            podium.Color = Color3.fromRGB(200, 200, 220)
            podium.Parent = plaza
        end
        table.insert(podiums, podium)
    end
end

local function updatePodium(player)
    local index = playerPodium[player]
    local podium = podiums[index]
    if not podium or not plaza then return end

    -- Bersihkan pameran lama
    for _, child in ipairs(plaza:GetChildren()) do
        if child.Name == "PawsProfile_" .. player.UserId or child.Name == "PetDisplay_" .. player.UserId then
            child:Destroy()
        end
    end
    local oldGui = podium:FindFirstChild("PawsProfile_" .. player.UserId)
    if oldGui then oldGui:Destroy() end

    local leaderstats = player:FindFirstChild("leaderstats")
    local petName = leaderstats and leaderstats:FindFirstChild("PetName")
    local pet = findPet(petName and petName.Value or Config.Pets[1].Name)
    local data = SaveManager.get(player)
    local tierColor = Config.TierColors[pet.Tier] or Color3.new(1, 1, 1)

    -- Profile card di atas podium
    local gui = Instance.new("BillboardGui")
    gui.Name = "PawsProfile_" .. player.UserId
    gui.Adornee = podium
    gui.Size = UDim2.new(0, 420, 0, 110)
    gui.StudsOffset = Vector3.new(0, 4, 0)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 200
    gui.Parent = podium

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
    frame.BackgroundTransparency = 0.35
    frame.Parent = gui

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.FredokaOne
    label.TextSize = 24
    label.TextColor3 = tierColor
    label.Text = player.Name .. "\n[" .. pet.Tier .. "] " .. pet.Name .. "  •  " .. titleFor(data.streak)
    label.Parent = frame

    -- Display pet (bola berwarna sesuai tier)
    local display = Instance.new("Part")
    display.Name = "PetDisplay_" .. player.UserId
    display.Shape = Enum.PartType.Ball
    display.Size = Vector3.new(2.2, 2.2, 2.2)
    display.Position = podium.Position + Vector3.new(0, 2.4, 0)
    display.Color = pet.Color
    display.Anchored = true
    display.Material = Enum.Material.Neon
    display.Parent = plaza
end

local function awardQuests(player, data, leaderstats)
    for index, quest in ipairs(Config.Quests) do
        if not data.claimed[index] and data.dailyCoins >= quest.CoinGoal then
            data.claimed[index] = true
            data.tokens += quest.TokenReward

            local tokenStat = leaderstats:FindFirstChild("Token")
            if tokenStat then
                tokenStat.Value = data.tokens
            end

            SaveManager.save(player)
            notify(player, "Quest selesai! +" .. quest.TokenReward .. " Token")
        end
    end
end

local function onPlayerAdded(player)
    local leaderstats = player:WaitForChild("leaderstats")
    local data = SaveManager.load(player)

    -- Reset harian & streak
    local currentDay = today()
    if data.lastDay ~= currentDay then
        local yesterday = os.date("!%Y-%m-%d", os.time() - 86400)
        data.streak = (data.lastDay == yesterday) and (data.streak + 1) or 1
        data.lastDay = currentDay
        data.dailyCoins = 0
        data.claimed = {}
        SaveManager.save(player)
        notify(player, "Hari baru! Streak " .. data.streak .. " hari")
    end

    -- Token event
    local tokenStat = leaderstats:FindFirstChild("Token")
    if not tokenStat then
        tokenStat = Instance.new("IntValue")
        tokenStat.Name = "Token"
        tokenStat.Parent = leaderstats
    end
    tokenStat.Value = data.tokens

    -- Podium
    playerPodium[player] = ((nextPodium - 1) % Config.PodiumCount) + 1
    nextPodium += 1
    updatePodium(player)

    -- Quest progress dari Koin yang bertambah
    local coinStat = leaderstats:WaitForChild("Koin")
    local lastCoins = coinStat.Value
    coinStat.Changed:Connect(function()
        local newValue = coinStat.Value
        local delta = newValue - lastCoins
        lastCoins = newValue
        if delta > 0 then
            data.dailyCoins += delta
            awardQuests(player, data, leaderstats)
        end
    end)

    -- Update podium kalau ganti pet
    local petNameStat = leaderstats:FindFirstChild("PetName")
    if petNameStat then
        petNameStat.Changed:Connect(function()
            updatePodium(player)
        end)
    end

    player.CharacterAdded:Connect(function()
        task.wait(0.2)
        updatePodium(player)
    end)
end

plazaEvent.OnServerEvent:Connect(function(player, action)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    if action == "plaza" then
        root.CFrame = Config.PlazaCFrame
        notify(player, "Selamat datang di Showcase Plaza!")
    elseif action == "ranch" then
        root.CFrame = Config.StartCFrame
        notify(player, "Kembali ke ranch!")
    end
end)

task.spawn(function()
    while true do
        task.wait(1)

        for _, player in ipairs(Players:GetPlayers()) do
            local leaderstats = player:FindFirstChild("leaderstats")
            if leaderstats then
                local data = SaveManager.get(player)
                local event = ReplicatedStorage:FindFirstChild("HudEvent")
                if event then
                    local questText = "Semua quest selesai!"
                    for index, quest in ipairs(Config.Quests) do
                        if not data.claimed[index] then
                            questText = "Quest: " .. math.min(data.dailyCoins, quest.CoinGoal) .. "/" .. quest.CoinGoal .. " koin"
                            break
                        end
                    end

                    event:FireClient(player, {
                        tokens = data.tokens,
                        streak = data.streak,
                        quest = questText,
                    })
                end
            end
        end
    end
end)

function FeaturesManager.start()
    ensurePlaza()

    Players.PlayerAdded:Connect(onPlayerAdded)
    for _, player in ipairs(Players:GetPlayers()) do
        onPlayerAdded(player)
    end
end

return FeaturesManager
