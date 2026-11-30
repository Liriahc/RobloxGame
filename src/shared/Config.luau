-- Konfigurasi "Paws Ranch" - game pelihara hewan
local Config = {
    StartCFrame = CFrame.new(0, 4, 18),
    PlazaCFrame = CFrame.new(100, 9, 15),

    PodiumCount = 12,
    CoinPerCare = 3,
    CareGain = 25,
    GrowthPerCare = 8,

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

    -- Hewan ternak di awal, fantasi di tier tinggi
    Pets = {
        { Name = "Ayam",     Tier = "Common",    Cost = 0,   Currency = "coins",  Color = Color3.fromRGB(255, 215, 90) },
        { Name = "Kambing",  Tier = "Rare",      Cost = 50,  Currency = "coins",  Color = Color3.fromRGB(235, 230, 220) },
        { Name = "Kuda",     Tier = "Epic",      Cost = 150, Currency = "coins",  Color = Color3.fromRGB(140, 100, 80) },
        { Name = "Naga",     Tier = "Legendary", Cost = 300, Currency = "coins",  Color = Color3.fromRGB(150, 100, 255) },
        { Name = "Phoenix",  Tier = "Mythic",    Cost = 10,  Currency = "tokens", Color = Color3.fromRGB(255, 205, 70) },
    },

    -- Barang yang dijual NPC (dibeli pakai Koin / Token)
    ShopItems = {
        { Key = "food",   Name = "Makanan",        Cost = 5,  Currency = "coins",  Desc = "+Kenyang & Growth" },
        { Key = "soap",   Name = "Sabun",          Cost = 3,  Currency = "coins",  Desc = "+Bersih & Growth" },
        { Key = "ball",   Name = "Bola",           Cost = 4,  Currency = "coins",  Desc = "+Senang & Growth" },
        { Key = "star",   Name = "Bintang Evolusi", Cost = 10, Currency = "tokens", Desc = "Evolusi ke hewan berikutnya" },
    },

    -- Quest harian: rawat hewan sampai dapat koin
    Quests = {
        { CoinGoal = 20,  TokenReward = 2, Label = "Kumpulkan 20 koin hari ini" },
        { CoinGoal = 50,  TokenReward = 3, Label = "Kumpulkan 50 koin hari ini" },
        { CoinGoal = 100, TokenReward = 5, Label = "Kumpulkan 100 koin hari ini" },
    },
}

return Config
