-- NPC penjual barang hewan. Beli lewat ProximityPrompt, bukan tombol HUD.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local SaveManager = require(script.Parent.SaveManager)

local ShopManager = {}

local shopEvent = Instance.new("RemoteEvent", ReplicatedStorage)
shopEvent.Name = "ShopEvent"

local function notify(player, message)
    local event = ReplicatedStorage:FindFirstChild("HudEvent")
    if event then
        event:FireClient(player, { message = message })
    end
end

local function findItem(key)
    for _, item in ipairs(Config.ShopItems) do
        if item.Key == key then return item end
    end
    return nil
end

local function buy(player, key)
    local item = findItem(key)
    local data = SaveManager.get(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not item or not data or not leaderstats then return end

    local statName = item.Currency == "tokens" and "Token" or "Koin"
    local stat = leaderstats:FindFirstChild(statName)
    if not stat then return end

    if item.Key == "star" and data.stats.growth < 100 then
        notify(player, "Growth belum 100% — rawat hewanmu dulu")
        return
    end

    if item.Key == "star" and not Config.Pets[data.petIndex + 1] then
        notify(player, "Sudah pakai hewan tier tertinggi!")
        return
    end

    if stat.Value < item.Cost then
        notify(player, (item.Currency == "tokens" and "Token" or "Koin") .. " belum cukup")
        return
    end

    stat.Value -= item.Cost

    if item.Key == "star" then
        local nextPet = Config.Pets[data.petIndex + 1]
        data.petIndex += 1
        data.stats.growth = 0
        data.stats.hunger = 60
        data.stats.happiness = 60
        data.stats.cleanliness = 60
        local petName = leaderstats:FindFirstChild("PetName")
        if petName then petName.Value = nextPet.Name end
        notify(player, "Evolusi! Sekarang " .. nextPet.Name .. " [" .. nextPet.Tier .. "]")
    else
        local statField = item.Key == "food" and "hunger"
            or item.Key == "soap" and "cleanliness"
            or "happiness"
        data.stats[statField] = math.clamp(data.stats[statField] + Config.CareGain, 0, 100)
        data.stats.growth = math.clamp(data.stats.growth + Config.GrowthPerCare, 0, 100)
        local coins = leaderstats:FindFirstChild("Koin")
        if coins then coins.Value += Config.CoinPerCare end
        notify(player, "Beli " .. item.Name .. "! +" .. Config.CoinPerCare .. " koin")
    end

    SaveManager.save(player)
end

shopEvent.OnServerEvent:Connect(function(player, action, key)
    if action == "buy" then
        buy(player, key)
    end
end)

local function makeNpc(parent, name, position, shirtColor)
    local model = Instance.new("Model")
    model.Name = name
    model.Parent = parent

    local body = Instance.new("Part")
    body.Name = "Body"
    body.Size = Vector3.new(2.4, 3.4, 1.6)
    body.Position = position + Vector3.new(0, 2.2, 0)
    body.Color = shirtColor
    body.Anchored = true
    body.Material = Enum.Material.SmoothPlastic
    body.Parent = model

    local head = Instance.new("Part")
    head.Name = "Head"
    head.Size = Vector3.new(1.8, 1.8, 1.8)
    head.Shape = Enum.PartType.Ball
    head.Position = position + Vector3.new(0, 4.7, 0)
    head.Color = Color3.fromRGB(255, 220, 190)
    head.Anchored = true
    head.Parent = model

    local hat = Instance.new("Part")
    hat.Name = "Hat"
    hat.Size = Vector3.new(2, 0.8, 2)
    hat.Shape = Enum.PartType.Cylinder
    hat.Position = position + Vector3.new(0, 5.6, 0)
    hat.Color = Color3.fromRGB(255, 200, 80)
    hat.Anchored = true
    hat.Parent = model

    local stand = Instance.new("Part")
    stand.Name = "Stand"
    stand.Size = Vector3.new(6, 1, 3)
    stand.Position = position + Vector3.new(0, 0.5, -2)
    stand.Color = Color3.fromRGB(180, 125, 85)
    stand.Material = Enum.Material.Wood
    stand.Anchored = true
    stand.Parent = model

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "ShopPrompt"
    prompt.ActionText = "Beli Barang"
    prompt.ObjectText = "Toko Hewan"
    prompt.MaxActivationDistance = 12
    prompt.HoldDuration = 0
    prompt.Parent = body

    prompt.Triggered:Connect(function(player)
        shopEvent:FireClient(player, "open", Config.ShopItems)
    end)
end

function ShopManager.start()
    local npcs = Instance.new("Folder")
    npcs.Name = "ShopNPCs"
    npcs.Parent = workspace

    makeNpc(npcs, "PedagangRanch", Vector3.new(8, 0, 10), Color3.fromRGB(120, 200, 255))
    makeNpc(npcs, "PedagangPlaza", Vector3.new(100, 5.5, 25), Color3.fromRGB(255, 180, 200))
end

return ShopManager
