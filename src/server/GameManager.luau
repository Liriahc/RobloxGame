-- Logika server "Paws Ranch": rawat hewan, evolusi, koin, leaderstats.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local SaveManager = require(script.Parent.SaveManager)

local GameManager = {}

local hudEvent = Instance.new("RemoteEvent", ReplicatedStorage)
hudEvent.Name = "HudEvent"
local ranchEvent = Instance.new("RemoteEvent", ReplicatedStorage)
ranchEvent.Name = "RanchEvent"

local playerData = {}

local function notify(player, message)
    hudEvent:FireClient(player, { message = message })
end

local function currentPet(player)
    local data = playerData[player]
    return Config.Pets[data and data.petIndex or 1]
end

local function updateDisplay(player)
    local data = playerData[player]
    local pet = currentPet(player)
    local ranch = workspace:FindFirstChild("PetRanch")
    if not ranch or not data then return end

    local display = ranch:FindFirstChild("PetDisplay")
    if not display then
        display = Instance.new("Part")
        display.Name = "PetDisplay"
        display.Shape = Enum.PartType.Ball
        display.Size = Vector3.new(4, 4, 4)
        display.Position = Vector3.new(0, 3, 0)
        display.Anchored = true
        display.Parent = ranch
    end
    display.Color = pet.Color
    display.Material = Enum.Material.Neon

    local gui = ranch:FindFirstChild("PetDisplayGui")
    if not gui then
        gui = Instance.new("BillboardGui")
        gui.Name = "PetDisplayGui"
        gui.Adornee = display
        gui.Size = UDim2.new(0, 420, 0, 110)
        gui.StudsOffset = Vector3.new(0, 4, 0)
        gui.AlwaysOnTop = true
        gui.MaxDistance = 200
        gui.Parent = ranch
    end
    local label = gui:FindFirstChild("Label")
    if not label then
        label = Instance.new("TextLabel")
        label.Name = "Label"
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.FredokaOne
        label.TextSize = 30
        label.TextStrokeTransparency = 0.4
        label.Parent = gui
    end
    label.TextColor3 = Config.TierColors[pet.Tier] or Color3.new(1, 1, 1)
    label.Text = player.Name .. "  [" .. pet.Tier .. "] " .. pet.Name ..
        "  🌱 " .. math.floor(data.stats.growth) .. "%"
end

local function syncStat(player)
    local data = playerData[player]
    local leaderstats = player:FindFirstChild("leaderstats")
    if not data or not leaderstats then return end

    local petName = leaderstats:FindFirstChild("PetName")
    if petName then
        petName.Value = currentPet(player).Name
    end

    local tokenStat = leaderstats:FindFirstChild("Token")
    if tokenStat then
        tokenStat.Value = data.tokens
    end

    updateDisplay(player)
end

local function addCoins(player, amount)
    local leaderstats = player:FindFirstChild("leaderstats")
    local coins = leaderstats and leaderstats:FindFirstChild("Koin")
    if coins then
        coins.Value += amount
    end
end

local function care(player, action)
    local data = playerData[player]
    if not data then return end

    local stat = data.stats
    local message = ""

    if action == "feed" then
        local leaderstats = player:FindFirstChild("leaderstats")
        local coins = leaderstats and leaderstats:FindFirstChild("Koin")
        if not coins or coins.Value < 5 then
            notify(player, "Butuh 5 koin untuk beli makanan")
            return
        end
        coins.Value -= 5
        stat.hunger = math.clamp(stat.hunger + Config.CareGain, 0, 100)
        stat.growth = math.clamp(stat.growth + Config.GrowthPerCare, 0, 100)
        message = "Diberi makan! 🌾"
    elseif action == "clean" then
        stat.cleanliness = math.clamp(stat.cleanliness + Config.CareGain, 0, 100)
        stat.growth = math.clamp(stat.growth + Config.GrowthPerCare, 0, 100)
        message = "Dibersihkan! 🧼"
    elseif action == "play" then
        stat.happiness = math.clamp(stat.happiness + Config.CareGain, 0, 100)
        stat.growth = math.clamp(stat.growth + Config.GrowthPerCare, 0, 100)
        message = "Diajak main! 🎾"
    end

    if message == "" then return end

    addCoins(player, Config.CoinPerCare)
    SaveManager.save(player)
    syncStat(player)
    notify(player, message .. " +" .. Config.CoinPerCare .. " koin")
end

local function evolve(player)
    local data = playerData[player]
    if not data then return end

    if data.stats.growth < 100 then
        notify(player, "Growth belum 100% — rawat hewanmu dulu")
        return
    end

    local nextIndex = data.petIndex + 1
    local nextPet = Config.Pets[nextIndex]
    if not nextPet then
        notify(player, "Sudah pakai hewan tier tertinggi!")
        return
    end

    local leaderstats = player:FindFirstChild("leaderstats")
    local statName = nextPet.Currency == "tokens" and "Token" or "Koin"
    local stat = leaderstats and leaderstats:FindFirstChild(statName)
    if not stat then return end

    if stat.Value < nextPet.Cost then
        notify(player, (nextPet.Currency == "tokens" and "Token" or "Koin") .. " belum cukup untuk " .. nextPet.Name)
        return
    end

    stat.Value -= nextPet.Cost
    data.petIndex = nextIndex
    data.stats.growth = 0
    data.stats.hunger = 60
    data.stats.happiness = 60
    data.stats.cleanliness = 60

    SaveManager.save(player)
    syncStat(player)
    notify(player, "Evolusi! Sekarang " .. nextPet.Name .. " [" .. nextPet.Tier .. "]")
end

ranchEvent.OnServerEvent:Connect(function(player, action)
    if action == "feed" or action == "clean" or action == "play" then
        care(player, action)
    elseif action == "evolve" then
        evolve(player)
    end
end)

local function onPlayerAdded(player)
    local data = SaveManager.load(player)
    playerData[player] = data

    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local coins = Instance.new("IntValue")
    coins.Name = "Koin"
    coins.Value = 0
    coins.Parent = leaderstats

    local best = Instance.new("IntValue")
    best.Name = "Terbaik"
    best.Parent = leaderstats

    local token = Instance.new("IntValue")
    token.Name = "Token"
    token.Value = data.tokens
    token.Parent = leaderstats

    local petName = Instance.new("StringValue")
    petName.Name = "PetName"
    petName.Parent = leaderstats

    syncStat(player)
end

RunService.Heartbeat:Connect(function()
    for _, player in ipairs(Players:GetPlayers()) do
        local data = playerData[player]
        local leaderstats = player:FindFirstChild("leaderstats")
        if data and leaderstats then
            hudEvent:FireClient(player, {
                coins = (leaderstats:FindFirstChild("Koin") or {}).Value,
                pet = currentPet(player).Name,
                tier = currentPet(player).Tier,
                hunger = math.floor(data.stats.hunger),
                happiness = math.floor(data.stats.happiness),
                cleanliness = math.floor(data.stats.cleanliness),
                growth = math.floor(data.stats.growth),
                nextPet = Config.Pets[data.petIndex + 1] and Config.Pets[data.petIndex + 1].Name or "MAX",
            })
        end
    end
end)

function GameManager.start()
    Players.PlayerAdded:Connect(onPlayerAdded)
    for _, player in ipairs(Players:GetPlayers()) do
        onPlayerAdded(player)
    end
end

return GameManager
