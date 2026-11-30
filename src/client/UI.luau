-- HUD dan tombol hewan untuk Petualangan Paws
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

function UI.start()
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")

    local gui = Instance.new("ScreenGui")
    gui.Name = "PawsHud"
    gui.ResetOnSpawn = false
    gui.Parent = playerGui

    local bar = Instance.new("Frame")
    bar.Name = "TopBar"
    bar.Size = UDim2.new(1, 0, 0, 64)
    bar.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    bar.BackgroundTransparency = 0.25
    bar.Parent = gui

    local coinLabel = Instance.new("TextLabel")
    coinLabel.Size = UDim2.new(0.5, 0, 1, 0)
    coinLabel.Position = UDim2.new(0, 0, 0, 0)
    coinLabel.BackgroundTransparency = 1
    coinLabel.TextColor3 = Color3.fromRGB(255, 220, 90)
    coinLabel.Font = Enum.Font.FredokaOne
    coinLabel.TextSize = 26
    coinLabel.TextXAlignment = Enum.TextXAlignment.Left
    coinLabel.Text = "Koin: 0"
    coinLabel.Parent = bar
    coinLabel:AddChild(padding())

    local timeLabel = Instance.new("TextLabel")
    timeLabel.Size = UDim2.new(0.5, 0, 1, 0)
    timeLabel.Position = UDim2.new(0.5, 0, 0, 0)
    timeLabel.BackgroundTransparency = 1
    timeLabel.TextColor3 = Color3.new(1, 1, 1)
    timeLabel.Font = Enum.Font.FredokaOne
    timeLabel.TextSize = 26
    timeLabel.TextXAlignment = Enum.TextXAlignment.Right
    timeLabel.Text = "Waktu: 45"
    timeLabel.Parent = bar
    timeLabel:AddChild(padding())

    local message = Instance.new("TextLabel")
    message.Size = UDim2.new(0.8, 0, 0, 56)
    message.Position = UDim2.new(0.1, 0, 0, 76)
    message.BackgroundTransparency = 1
    message.TextColor3 = Color3.fromRGB(255, 255, 255)
    message.Font = Enum.Font.FredokaOne
    message.TextSize = 30
    message.TextStrokeTransparency = 0.4
    message.Text = ""
    message.Parent = gui

    local panel = Instance.new("Frame")
    panel.Name = "PetPanel"
    panel.Size = UDim2.new(0, 460, 0, 76)
    panel.Position = UDim2.new(0.5, -230, 1, -92)
    panel.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    panel.BackgroundTransparency = 0.35
    panel.Parent = gui

    local list = Instance.new("UIListLayout")
    list.FillDirection = Enum.FillDirection.Horizontal
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center
    list.VerticalAlignment = Enum.VerticalAlignment.Center
    list.Padding = UDim.new(0, 8)
    list.Parent = panel
    panel:AddChild(padding())

    local petEvent = ReplicatedStorage:WaitForChild("PetEvent")

    for index, pet in ipairs(Config.Pets) do
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(0, 100, 0, 56)
        button.BackgroundColor3 = pet.Color
        button.TextColor3 = Color3.new(1, 1, 1)
        button.Font = Enum.Font.FredokaOne
        button.TextSize = 15
        button.Text = pet.Name .. "\n" .. (pet.Cost == 0 and "Gratis" or pet.Cost .. " koin")
        button.Parent = panel
        button.MouseButton1Click:Connect(function()
            petEvent:FireServer(index)
        end)
    end

    local hudEvent = ReplicatedStorage:WaitForChild("HudEvent")
    hudEvent.OnClientEvent:Connect(function(data)
        if data.coins then
            coinLabel.Text = "Koin: " .. data.coins
        end
        if data.time then
            timeLabel.Text = "Waktu: " .. data.time
        end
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
