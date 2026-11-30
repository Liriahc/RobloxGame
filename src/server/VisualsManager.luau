-- Bersihkan sisa objek lama dan rapikan tampilan obby + plaza.
local VisualsManager = {}

local LEGACY_NAMES = {
    "RojoObjects",
    "ObjekDariScript",
    "TestPart",
    "Baseplate",
    "Part",
}

local function cleanupLegacy()
    for _, name in ipairs(LEGACY_NAMES) do
        local object = workspace:FindFirstChild(name, true)
        if object then
            object:Destroy()
        end
    end
end

local function setupLighting()
    local lighting = game:GetService("Lighting")
    lighting.Ambient = Color3.fromRGB(110, 110, 150)
    lighting.Brightness = 1.25
    lighting.FogColor = Color3.fromRGB(175, 200, 255)
end

local function enhanceMap()
    local map = workspace:FindFirstChild("GameMap")
    if not map then return end

    for _, part in ipairs(map:GetChildren()) do
        if part.Name:match("^Coin") then
            part.Shape = Enum.PartType.Cylinder
            part.Orientation = Vector3.new(0, 0, 90)
            part.Material = Enum.Material.Neon
            part.Color = Color3.fromRGB(255, 215, 60)
        elseif part.Name:match("^Checkpoint") then
            part.Material = Enum.Material.Neon
            part.Color = Color3.fromRGB(90, 255, 170)
        elseif part.Name == "Finish" then
            part.Material = Enum.Material.Neon
            part.Color = Color3.fromRGB(255, 220, 80)
        elseif part.Name:match("^Platform") then
            part.Material = Enum.Material.SmoothPlastic
        end
    end
end

local function enhancePlaza()
    local plaza = workspace:FindFirstChild("ShowcasePlaza")
    if not plaza then return end

    local base = plaza:FindFirstChild("PlazaBase")
    if base then
        base.Color = Color3.fromRGB(75, 55, 120)
        base.Material = Enum.Material.SmoothPlastic
    end

    for _, podium in ipairs(plaza:GetChildren()) do
        if podium.Name:match("^Podium") then
            podium.Color = Color3.fromRGB(235, 235, 255)
            podium.Material = Enum.Material.SmoothPlastic
        end
    end

    -- Pilar dekoratif mengelilingi plaza
    for i = 1, 12 do
        if not plaza:FindFirstChild("PlazaPillar" .. i) then
            local angle = (i - 1) / 12 * math.pi * 2
            local pillar = Instance.new("Part")
            pillar.Name = "PlazaPillar" .. i
            pillar.Size = Vector3.new(1.5, 6, 1.5)
            pillar.Position = Vector3.new(
                100 + math.cos(angle) * 29,
                9,
                math.sin(angle) * 29
            )
            pillar.Anchored = true
            pillar.Color = Color3.fromRGB(180, 150, 255)
            pillar.Material = Enum.Material.Neon
            pillar.Parent = plaza
        end
    end

    -- Papan nama plaza
    if not base or plaza:FindFirstChild("PlazaSign") then return end

    local gui = Instance.new("BillboardGui")
    gui.Name = "PlazaSign"
    gui.Adornee = base
    gui.Size = UDim2.new(0, 600, 0, 120)
    gui.StudsOffset = Vector3.new(0, 8, 0)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 300
    gui.Parent = plaza

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.FredokaOne
    label.TextSize = 52
    label.TextColor3 = Color3.fromRGB(255, 220, 90)
    label.Text = "🐾 SHOWCASE PLAZA 🐾"
    label.Parent = gui
end

local function createSpawn()
    if workspace:FindFirstChild("PawsSpawn") then return end

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "PawsSpawn"
    spawn.Size = Vector3.new(6, 1, 6)
    spawn.Position = Vector3.new(0, 6, 14)
    spawn.Anchored = true
    spawn.Enabled = true
    spawn.Duration = 0
    spawn.Color = Color3.fromRGB(255, 183, 197)
    spawn.Parent = workspace
end

function VisualsManager.start()
    cleanupLegacy()
    setupLighting()
    enhanceMap()
    enhancePlaza()
    createSpawn()
end

return VisualsManager
