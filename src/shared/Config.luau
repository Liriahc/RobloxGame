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

    PlatformColors = {
        Color3.fromRGB(255, 183, 197),
        Color3.fromRGB(180, 226, 255),
        Color3.fromRGB(203, 255, 197),
        Color3.fromRGB(255, 235, 168),
        Color3.fromRGB(211, 190, 255),
    },

    Pets = {
        { Name = "Kucing", Cost = 0,   Color = Color3.fromRGB(255, 180, 90) },
        { Name = "Anjing", Cost = 50,  Color = Color3.fromRGB(120, 200, 255) },
        { Name = "Rubah",  Cost = 150, Color = Color3.fromRGB(255, 130, 90) },
        { Name = "Naga",   Cost = 300, Color = Color3.fromRGB(150, 100, 255) },
    },
}

return Config
