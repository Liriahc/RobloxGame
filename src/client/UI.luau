-- HUD, quest, dan tombol pamer untuk Petualangan Paws
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local UI = {}

local function padding()
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, 16)
    p.PaddingRight = UDim.new(0, 16)
    return p
end

local function makeLabel(parent, size, position, textSize, color, align)
    local label = Instance.new("TextLabel")
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.FredokaOne
    label.TextSize = textSize
    label.TextColor3 = color
    label.TextXAlignment = align
    label.Parent = parent
    local pad = padding()
    pad.Parent = label
    return label
end

function UI.start()
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")

    local gui = Instance.new("ScreenGui")
    gui.Name = "PawsHud"
    gui.ResetOnSpawn = false
    gui.Parent = playerGui

    -- Bar atas: koin & waktu
    local bar = Instance.new("Frame")
    bar.Name = "TopBar"
    bar.Size = UDim2.new(1, 0, 0, 64)
    bar.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    bar.BackgroundTransparency = 0.25
    bar.Parent = gui

    local coinLabel = makeLabel(bar, UDim2.new(0.5, 0, 1, 0), UDim2.new(0, 0, 0, 0), 26,
        Color3.fromRGB(255, 220, 90), Enum.TextXAlignment.Left)
    coinLabel.Text = "Koin: 0"

    local timeLabel = makeLabel(bar, UDim2.new(0.5, 0, 1, 0), UDim2.new(0.5, 0, 0, 0), 26,
        Color3.new(1, 1, 1), Enum.TextXAlignment.Right)
    timeLabel.Text = "Waktu: 45"

    -- Bar kedua: token, quest, streak
    local subBar = Instance.new("Frame")
    subBar.Name = "SubBar"
    subBar.Size = UDim2.new(1, 0, 0, 34)
    subBar.Position = UDim2.new(0, 0, 0, 64)
    subBar.BackgroundColor3 = Color3.fromRGB(20, 20, 32)
    subBar.BackgroundTransparency = 0.4
    subBar.Parent = gui

    local tokenLabel = makeLabel(subBar, UDim2.new(0.25, 0, 1, 0), UDim2.new(0, 0, 0, 0), 18,
        Color3.fromRGB(255, 205, 70), Enum.TextXAlignment.Left)
    tokenLabel.Text = "Token: 0"

    local questLabel = makeLabel(subBar, UDim2.new(0.5, 0, 1, 0), UDim2.new(0.25, 0, 0, 0), 18,
        Color3.fromRGB(180, 230, 255), Enum.TextXAlignment.Center)
    questLabel.Text = "Quest: 0/20 koin"

    local streakLabel = makeLabel(subBar, UDim2.new(0.25, 0, 1, 0), UDim2.new(0.75, 0, 0, 0), 18,
        Color3.fromRGB(255, 180, 220), Enum.TextXAlignment.Right)
    streakLabel.Text = "Streak: 0 hari"

    -- Pesan
    local message = makeLabel(gui, UDim2.new(0.8, 0, 0, 56), UDim2.new(0.1, 0, 0, 108), 30,
        Color3.new(1, 1, 1), Enum.TextXAlignment.Center)
    message.TextStrokeTransparency = 0.4
    message.Text = ""

    -- Tombol pindah tempat
    local plazaEvent = ReplicatedStorage:WaitForChild("PlazaEvent")

    local toPlaza = Instance.new("TextButton")
    toPlaza.Size = UDim2.new(0, 120, 0, 40)
    toPlaza.Position = UDim2.new(0, 20, 1, -96)
    toPlaza.BackgroundColor3 = Color3.fromRGB(150, 100, 255)
    toPlaza.TextColor3 = Color3.new(1, 1, 1)
    toPlaza.Font = Enum.Font.FredokaOne
    toPlaza.TextSize = 18
    toPlaza.Text = "Ke Plaza"
    toPlaza.Parent = gui
    toPlaza.MouseButton1Click:Connect(function()
        plazaEvent:FireServer("plaza")
    end)

    local toObby = Instance.new("TextButton")
    toObby.Size = UDim2.new(0, 120, 0, 40)
    toObby.Position = UDim2.new(0, 150, 1, -96)
    toObby.BackgroundColor3 = Color3.fromRGB(90, 170, 255)
    toObby.TextColor3 = Color3.new(1, 1, 1)
    toObby.Font = Enum.Font.FredokaOne
    toObby.TextSize = 18
    toObby.Text = "Ke Obby"
    toObby.Parent = gui
    toObby.MouseButton1Click:Connect(function()
        plazaEvent:FireServer("obby")
    end)

    -- Panel pet
    local panel = Instance.new("Frame")
    panel.Name = "PetPanel"
    panel.Size = UDim2.new(0, 560, 0, 76)
    panel.Position = UDim2.new(0.5, -280, 1, -92)
    panel.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    panel.BackgroundTransparency = 0.35
    panel.Parent = gui

    local list = Instance.new("UIListLayout")
    list.FillDirection = Enum.FillDirection.Horizontal
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center
    list.VerticalAlignment = Enum.VerticalAlignment.Center
    list.Padding = UDim.new(0, 8)
    list.Parent = panel
    local panelPad = padding()
    panelPad.Parent = panel

    local petEvent = ReplicatedStorage:WaitForChild("PetEvent")

    for index, pet in ipairs(Config.Pets) do
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(0, 100, 0, 56)
        button.BackgroundColor3 = pet.Color
        button.TextColor3 = Color3.new(1, 1, 1)
        button.Font = Enum.Font.FredokaOne
        button.TextSize = 13
        local currency = pet.Currency == "tokens" and "token" or "koin"
        button.Text = pet.Name .. " [" .. pet.Tier .. "]\n" ..
            (pet.Cost == 0 and "Gratis" or pet.Cost .. " " .. currency)
        button.Parent = panel
        button.MouseButton1Click:Connect(function()
            petEvent:FireServer(index)
        end)
    end

    -- Update dari server
    local hudEvent = ReplicatedStorage:WaitForChild("HudEvent")
    hudEvent.OnClientEvent:Connect(function(data)
        if data.coins then coinLabel.Text = "Koin: " .. data.coins end
        if data.time then timeLabel.Text = "Waktu: " .. data.time end
        if data.tokens then tokenLabel.Text = "Token: " .. data.tokens end
        if data.streak then streakLabel.Text = "Streak: " .. data.streak .. " hari" end
        if data.quest then questLabel.Text = data.quest end

        if data.message and data.message ~= "" then
            message.Text = data.message
            task.delay(2, function()
                if message.Text == data.message then
                    message.Text = ""
                end
            end)
        end
    end)
end

return UI
