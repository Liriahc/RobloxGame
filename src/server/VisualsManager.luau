-- Rapikan tampilan pet ranch & plaza.
local VisualsManager = {}

local LEGACY_NAMES = {
    "RojoObjects",
    "ObjekDariScript",
    "TestPart",
    "Baseplate",
    "Part",
    "GameMap",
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

local function enhanceRanch()
    local ranch = workspace:FindFirstChild("PetRanch")
    if not ranch then return end

    local ground = ranch:FindFirstChild("RanchGround")
    if ground then
        ground.Material = Enum.Material.Grass
    end

    local pond = ranch:FindFirstChild("Pond")
    if pond then
        pond.Material = Enum.Material.Water
        pond.Transparency = 0.25
    end

    for _, part in ipairs(ranch:GetChildren()) do
        if part.Name:match("^Pen") then
            part.Material = Enum.Material.SmoothPlastic
        elseif part.Name:match("^Fence") then
            part.Material = Enum.Material.Wood
        end
    end

    if not ranch:FindFirstChild("RanchSign") then
        local gui = Instance.new("BillboardGui")
        gui.Name = "RanchSign"
        gui.Adornee = ground
        gui.Size = UDim2.new(0, 600, 0, 120)
        gui.StudsOffset = Vector3.new(0, 10, 0)
        gui.AlwaysOnTop = true
        gui.MaxDistance = 300
        gui.Parent = ranch

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.FredokaOne
        label.TextSize = 52
        label.TextColor3 = Color3.fromRGB(255, 235, 120)
        label.TextStrokeTransparency = 0.4
        label.Text = "🐾 PAWS RANCH 🐾"
        label.Parent = gui
    end
end

local function enhancePlaza()
    local plaza = workspace:FindFirstChild("ShowcasePlaza")
    if not plaza then return end

    local base = plaza:FindFirstChild("PlazaBase")
    if base then
        base.Color = Color3.fromRGB(250, 250, 248)
        base.Material = Enum.Material.SmoothPlastic
    end

    for _, podium in ipairs(plaza:GetChildren()) do
        if podium.Name:match("^Podium") then
            podium.Color = Color3.fromRGB(235, 235, 255)
            podium.Material = Enum.Material.SmoothPlastic
        end
    end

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
    spawn.Position = Vector3.new(0, 4, 18)
    spawn.Anchored = true
    spawn.Color = Color3.fromRGB(255, 183, 197)
    spawn.Parent = workspace
end

function VisualsManager.start()
    cleanupLegacy()
    setupLighting()
    enhanceRanch()
    enhancePlaza()
    createSpawn()
end

return VisualsManager
