-- Konfigurasi permainan "Petualangan Paws"
local Config = {
    RoundTime = 45,
    FallY = -30,
    StartCFrame = CFrame.new(0, 7, 14),

    PlatformCount = 12,
    PlatformStep = 14,
    StartZ = 14,
    PathAmplitude = 5,
    BaseY = 5,
    RisePerPlatform = 0.5,

    CoinRespawn = 4,
    FinishBonusPerSecond = 2,

    -- Showcase Plaza
    PlazaCFrame = CFrame.new(100, 9, 15),
    PodiumCount = 12,

    PlatformColors = {
        Color3.fromRGB(255, 183, 197),
        Color3.fromRGB(180, 226, 255),
        Color3.fromRGB(203, 255, 197),
        Color3.fromRGB(255, 235, 168),
        Color3.fromRGB(211, 190, 255),
    },

    TierColors = {
        Common = Color3.fromRGB(190, 190, 190),
        Rare = Color3.fromRGB(90, 220, 130),
        Epic = Color3.fromRGB(90, 170, 255),
        Legendary = Color3.fromRGB(185, 120, 255),
        Mythic = Color3.fromRGB(255, 205, 70),
        Exclusive = Color3.fromRGB(255, 90, 120),
    },

    -- Currency: "coins" (Koin) atau "tokens" (Token event)
    Pets = {
        { Name = "Kucing",  Tier = "Common",    Cost = 0,   Currency = "coins",  Color = Color3.fromRGB(255, 180, 90) },
        { Name = "Anjing",  Tier = "Rare",      Cost = 50,  Currency = "coins",  Color = Color3.fromRGB(120, 200, 255) },
        { Name = "Rubah",   Tier = "Epic",      Cost = 150, Currency = "coins",  Color = Color3.fromRGB(255, 130, 90) },
        { Name = "Naga",    Tier = "Legendary", Cost = 300, Currency = "coins",  Color = Color3.fromRGB(150, 100, 255) },
        { Name = "Phoenix", Tier = "Mythic",    Cost = 10,  Currency = "tokens", Color = Color3.fromRGB(255, 205, 70) },
    },

    -- Daily quest: kumpulkan koin hari ini → dapat Token event
    Quests = {
        { CoinGoal = 20,  TokenReward = 2, Label = "Kumpulkan 20 koin hari ini" },
        { CoinGoal = 50,  TokenReward = 3, Label = "Kumpulkan 50 koin hari ini" },
        { CoinGoal = 100, TokenReward = 5, Label = "Kumpulkan 100 koin hari ini" },
    },
}

return Config
