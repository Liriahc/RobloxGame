-- Logika server untuk Petualangan Paws
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local GameManager = {}

local hudEvent = Instance.new("RemoteEvent", ReplicatedStorage)
hudEvent.Name = "HudEvent"
local petEvent = Instance.new("RemoteEvent", ReplicatedStorage)
petEvent.Name = "PetEvent"

local checkpoints = {} -- player -> CFrame
local roundEnds = {}   -- player -> os.clock()
local playerPet = {}   -- player -> index
local coinDebounce = {} -- coin -> {[player] = true}

local function notify(player, message)
    hudEvent:FireClient(player, { message = message })
end

local function applyPet(player)
    local pet = Config.Pets[playerPet[player] or 1]
    local character = player.Character
    if not pet or not character then return end

    local bodyColors = character:FindFirstChild("BodyColors")
    if not bodyColors then
        bodyColors = Instance.new("BodyColors")
        bodyColors.Parent = character
    end
    bodyColors.HeadColor3 = pet.Color
    bodyColors.TorsoColor3 = pet.Color
    bodyColors.LeftArmColor3 = pet.Color
    bodyColors.RightArmColor3 = pet.Color
    bodyColors.LeftLegColor3 = pet.Color
    bodyColors.RightLegColor3 = pet.Color

    local leaderstats = player:FindFirstChild("leaderstats")
    local petName = leaderstats and leaderstats:FindFirstChild("PetName")
    if petName then
        petName.Value = pet.Name
    end
end

local function teleport(player, cframe)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root then
        root.CFrame = cframe
    end
end

local function startRound(player)
    checkpoints[player] = Config.StartCFrame
    roundEnds[player] = os.clock() + Config.RoundTime
    teleport(player, Config.StartCFrame)
end

local function addCoins(player, amount)
    local leaderstats = player:FindFirstChild("leaderstats")
    local coins = leaderstats and leaderstats:FindFirstChild("Koin")
    if coins then
        coins.Value += amount
    end
end

-- Pasang event untuk checkpoint, finish, dan koin yang sudah ada di GameMap.
local function wireMap(folder)
    for _, part in ipairs(folder:GetChildren()) do
        local name = part.Name

        if name:match("^Coin") then
            coinDebounce[part] = {}
            part.Touched:Connect(function(hit)
                local player = Players:GetPlayerFromCharacter(hit.Parent)
                if not player then return end
                if coinDebounce[part][player] then return end

                coinDebounce[part][player] = true
                addCoins(player, 1)
                part.Transparency = 1
                part.CanTouch = false

                task.delay(Config.CoinRespawn, function()
                    if part.Parent then
                        part.Transparency = 0
                        part.CanTouch = true
                    end
                    coinDebounce[part][player] = nil
                end)
            end)

        elseif name:match("^Checkpoint") then
            local markerDebounce = {}
            local cx, cy, cz = part.Position.X, part.Position.Y, part.Position.Z
            part.Touched:Connect(function(hit)
                local player = Players:GetPlayerFromCharacter(hit.Parent)
                if not player or markerDebounce[player] then return end
                markerDebounce[player] = true
                checkpoints[player] = CFrame.new(cx, cy + 4, cz)
                notify(player, name .. "!")
                task.delay(2, function() markerDebounce[player] = nil end)
            end)

        elseif name == "Finish" then
            local finishDebounce = {}
            part.Touched:Connect(function(hit)
                local player = Players:GetPlayerFromCharacter(hit.Parent)
                if not player or finishDebounce[player] then return end
                finishDebounce[player] = true

                local timeLeft = math.max(0, (roundEnds[player] or 0) - os.clock())
                local bonus = math.floor(timeLeft) * Config.FinishBonusPerSecond
                addCoins(player, bonus)

                local leaderstats = player:FindFirstChild("leaderstats")
                local best = leaderstats and leaderstats:FindFirstChild("Terbaik")
                if best then
                    best.Value = math.max(best.Value, bonus)
                end

                notify(player, "Selesai! +" .. bonus .. " koin")
                startRound(player)
                task.delay(2, function() finishDebounce[player] = nil end)
            end)
        end
    end
end

-- Pakai peta statis dari Rojo kalau ada; kalau nggak ada, buat cadangan saat runtime.
local function buildMap()
    local folder = workspace:FindFirstChild("GameMap")

    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "GameMap"
        folder.Parent = workspace

        for i = 1, Config.PlatformCount do
            local x = math.sin(i * 0.85) * Config.PathAmplitude
            local y = Config.BaseY + (i - 1) * Config.RisePerPlatform
            local z = Config.StartZ - (i - 1) * Config.PlatformStep

            local platform = Instance.new("Part")
            platform.Name = "Platform" .. i
            platform.Size = Vector3.new(14, 1, 14)
            platform.Position = Vector3.new(x, y, z)
            platform.Anchored = true
            platform.Color = Config.PlatformColors[(i - 1) % #Config.PlatformColors + 1]
            platform.Parent = folder

            if i == 4 or i == 8 then
                local marker = Instance.new("Part")
                marker.Name = "Checkpoint" .. i
                marker.Size = Vector3.new(4, 0.4, 4)
                marker.Position = Vector3.new(x, y + 0.7, z)
                marker.Anchored = true
                marker.Color = Color3.fromRGB(120, 255, 180)
                marker.Material = Enum.Material.Neon
                marker.Parent = folder
            end

            if i == Config.PlatformCount then
                local finish = Instance.new("Part")
                finish.Name = "Finish"
                finish.Size = Vector3.new(12, 0.5, 4)
                finish.Position = Vector3.new(x, y + 0.8, z)
                finish.Anchored = true
                finish.Color = Color3.fromRGB(255, 220, 80)
                finish.Material = Enum.Material.Neon
                finish.Parent = folder
            end

            for c = 1, 3 do
                local coin = Instance.new("Part")
                coin.Name = "Coin" .. i .. "_" .. c
                coin.Size = Vector3.new(1.2, 1.2, 1.2)
                coin.Position = Vector3.new(x + (c - 2) * 3.5, y + 3, z)
                coin.Color = Color3.fromRGB(255, 215, 60)
                coin.Material = Enum.Material.Neon
                coin.Anchored = true
                coin.Parent = folder
            end
        end
    end

    wireMap(folder)
    return folder
end

local function onPlayerAdded(player)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local coins = Instance.new("IntValue")
    coins.Name = "Koin"
    coins.Parent = leaderstats

    local best = Instance.new("IntValue")
    best.Name = "Terbaik"
    best.Parent = leaderstats

    local petName = Instance.new("StringValue")
    petName.Name = "PetName"
    petName.Value = Config.Pets[1].Name
    petName.Parent = leaderstats

    playerPet[player] = 1

    player.CharacterAdded:Connect(function()
        task.wait(0.2)
        applyPet(player)
        if not roundEnds[player] then
            startRound(player)
        else
            teleport(player, checkpoints[player] or Config.StartCFrame)
        end
    end)

    if player.Character then
        task.wait(0.2)
        applyPet(player)
        startRound(player)
    end
end

petEvent.OnServerEvent:Connect(function(player, petIndex)
    local pet = Config.Pets[petIndex]
    if not pet then return end

    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then return end

    local currency = pet.Currency or "coins"
    local statName = currency == "tokens" and "Token" or "Koin"
    local stat = leaderstats:FindFirstChild(statName)
    if not stat then return end

    if stat.Value < pet.Cost then
        notify(player, (currency == "tokens" and "Token" or "Koin") .. " belum cukup untuk " .. pet.Name)
        return
    end

    stat.Value -= pet.Cost
    playerPet[player] = petIndex
    applyPet(player)
    notify(player, "Sekarang pakai " .. pet.Name .. "!")
end)

RunService.Heartbeat:Connect(function()
    local now = os.clock()

    for _, player in ipairs(Players:GetPlayers()) do
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")

        if root and root.Position.Y < Config.FallY then
            teleport(player, checkpoints[player] or Config.StartCFrame)
            notify(player, "Jatuh! Kembali ke checkpoint")
        end

        local endTime = roundEnds[player]
        if endTime then
            local remaining = math.max(0, math.ceil(endTime - now))
            local leaderstats = player:FindFirstChild("leaderstats")
            local coins = leaderstats and leaderstats:FindFirstChild("Koin")

            hudEvent:FireClient(player, {
                coins = coins and coins.Value or 0,
                time = remaining,
            })

            if now >= endTime then
                startRound(player)
                notify(player, "Waktu habis! Putaran baru")
            end
        end
    end
end)

function GameManager.start()
    buildMap()

    Players.PlayerAdded:Connect(onPlayerAdded)
    for _, player in ipairs(Players:GetPlayers()) do
        onPlayerAdded(player)
    end
end

return GameManager
