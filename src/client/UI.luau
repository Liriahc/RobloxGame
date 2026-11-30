-- HUD pet ranch: stat hewan, rawat, evolusi, quest, pamer.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local UI = {}

local function pad()
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, 16)
    p.PaddingRight = UDim.new(0, 16)
    return p
end

local function label(parent, size, position, textSize, color, align)
    local l = Instance.new("TextLabel")
    l.Size = size
    l.Position = position
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.FredokaOne
    l.TextSize = textSize
    l.TextColor3 = color
    l.TextXAlignment = align
    l.Parent = parent
    local p = pad()
    p.Parent = l
    return l
end

local function button(parent, text, pos, color, onClick)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 130, 0, 56)
    b.Position = pos
    b.BackgroundColor3 = color
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.FredokaOne
    b.TextSize = 17
    b.Text = text
    b.Parent = parent
    b.MouseButton1Click:Connect(onClick)
    return b
end

function UI.start()
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "PawsHud"
    gui.ResetOnSpawn = false
    gui.Parent = player:WaitForChild("PlayerGui")

    -- Atas
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 64)
    bar.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    bar.BackgroundTransparency = 0.25
    bar.Parent = gui

    local coinLabel = label(bar, UDim2.new(0.5, 0, 1, 0), UDim2.new(0, 0, 0, 0), 26,
        Color3.fromRGB(255, 220, 90), Enum.TextXAlignment.Left)
    coinLabel.Text = "Koin: 0"

    local petLabel = label(bar, UDim2.new(0.5, 0, 1, 0), UDim2.new(0.5, 0, 0, 0), 26,
        Color3.fromRGB(180, 255, 200), Enum.TextXAlignment.Right)
    petLabel.Text = "[Common] Ayam"

    local sub = Instance.new("Frame")
    sub.Size = UDim2.new(1, 0, 0, 34)
    sub.Position = UDim2.new(0, 0, 0, 64)
    sub.BackgroundColor3 = Color3.fromRGB(20, 20, 32)
    sub.BackgroundTransparency = 0.4
    sub.Parent = gui

    local tokenLabel = label(sub, UDim2.new(0.25, 0, 1, 0), UDim2.new(0, 0, 0, 0), 18,
        Color3.fromRGB(255, 205, 70), Enum.TextXAlignment.Left)
    tokenLabel.Text = "Token: 0"

    local questLabel = label(sub, UDim2.new(0.5, 0, 1, 0), UDim2.new(0.25, 0, 0, 0), 18,
        Color3.fromRGB(180, 230, 255), Enum.TextXAlignment.Center)
    questLabel.Text = "Quest: 0/20 koin"

    local streakLabel = label(sub, UDim2.new(0.25, 0, 1, 0), UDim2.new(0.75, 0, 0, 0), 18,
        Color3.fromRGB(255, 180, 220), Enum.TextXAlignment.Right)
    streakLabel.Text = "Streak: 0 hari"

    local message = label(gui, UDim2.new(0.8, 0, 0, 56), UDim2.new(0.1, 0, 0, 108), 30,
        Color3.new(1, 1, 1), Enum.TextXAlignment.Center)
    message.TextStrokeTransparency = 0.4
    message.Text = ""

    -- Stat hewan (kiri atas, di bawah bar)
    local statsFrame = Instance.new("Frame")
    statsFrame.Size = UDim2.new(0, 300, 0, 130)
    statsFrame.Position = UDim2.new(0, 20, 0, 180)
    statsFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    statsFrame.BackgroundTransparency = 0.45
    statsFrame.Parent = gui

    local stats = {}
    local names = { "Kenyang", "Senang", "Bersih", "Growth" }
    local colors = {
        Color3.fromRGB(255, 200, 90),
        Color3.fromRGB(255, 140, 190),
        Color3.fromRGB(120, 220, 255),
        Color3.fromRGB(150, 255, 170),
    }
    for i, name in ipairs(names) do
        local l = label(statsFrame, UDim2.new(1, 0, 0, 26), UDim2.new(0, 0, 0, (i - 1) * 30), 16, colors[i], Enum.TextXAlignment.Left)
        l.Text = name .. ": 0%"
        stats[name] = l
    end

    -- Tombol aksi
    local ranchEvent = ReplicatedStorage:WaitForChild("RanchEvent")
    local plazaEvent = ReplicatedStorage:WaitForChild("PlazaEvent")

    button(gui, "Makan\n5 koin", UDim2.new(0, 20, 1, -150), Color3.fromRGB(200, 150, 80), function()
        ranchEvent:FireServer("feed")
    end)
    button(gui, "Bersih", UDim2.new(0, 160, 1, -150), Color3.fromRGB(80, 170, 220), function()
        ranchEvent:FireServer("clean")
    end)
    button(gui, "Main", UDim2.new(0, 300, 1, -150), Color3.fromRGB(220, 100, 160), function()
        ranchEvent:FireServer("play")
    end)
    button(gui, "Evolusi", UDim2.new(0, 20, 1, -86), Color3.fromRGB(150, 100, 255), function()
        ranchEvent:FireServer("evolve")
    end)
    button(gui, "Ke Plaza", UDim2.new(0, 160, 1, -86), Color3.fromRGB(150, 100, 255), function()
        plazaEvent:FireServer("plaza")
    end)
    button(gui, "Ke Ranch", UDim2.new(0, 300, 1, -86), Color3.fromRGB(90, 170, 255), function()
        plazaEvent:FireServer("ranch")
    end)

    local hudEvent = ReplicatedStorage:WaitForChild("HudEvent")
    hudEvent.OnClientEvent:Connect(function(data)
        if data.coins then coinLabel.Text = "Koin: " .. data.coins end
        if data.tokens then tokenLabel.Text = "Token: " .. data.tokens end
        if data.streak then streakLabel.Text = "Streak: " .. data.streak .. " hari" end
        if data.quest then questLabel.Text = data.quest end

        if data.pet and data.tier then
            petLabel.Text = "[" .. data.tier .. "] " .. data.pet .. "  →  " .. (data.nextPet or "?")
            petLabel.TextColor3 = Config.TierColors[data.tier] or Color3.new(1, 1, 1)
        end

        if data.hunger then stats["Kenyang"].Text = "Kenyang: " .. data.hunger .. "%" end
        if data.happiness then stats["Senang"].Text = "Senang: " .. data.happiness .. "%" end
        if data.cleanliness then stats["Bersih"].Text = "Bersih: " .. data.cleanliness .. "%" end
        if data.growth then stats["Growth"].Text = "Growth: " .. data.growth .. "%" end

        if data.message and data.message ~= "" then
            message.Text = data.message
            task.delay(2, function()
                if message.Text == data.message then message.Text = "" end
            end)
        end
    end)
end

return UI
