-- GUI toko yang muncul saat dekat NPC penjual.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShopUI = {}

function ShopUI.start()
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local shopEvent = ReplicatedStorage:WaitForChild("ShopEvent")

    local gui = Instance.new("ScreenGui")
    gui.Name = "PawsShop"
    gui.ResetOnSpawn = false
    gui.Enabled = false
    gui.Parent = playerGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 520, 0, 430)
    frame.Position = UDim2.new(0.5, -260, 0.5, -215)
    frame.BackgroundColor3 = Color3.fromRGB(35, 30, 50)
    frame.BackgroundTransparency = 0.15
    frame.Parent = gui

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 60)
    header.BackgroundTransparency = 1
    header.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 1, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.FredokaOne
    title.TextSize = 34
    title.TextColor3 = Color3.fromRGB(255, 220, 120)
    title.Text = "Toko Hewan"
    title.Parent = header

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 50, 0, 50)
    close.Position = UDim2.new(1, -58, 0, 5)
    close.BackgroundColor3 = Color3.fromRGB(220, 90, 110)
    close.TextColor3 = Color3.new(1, 1, 1)
    close.Font = Enum.Font.FredokaOne
    close.TextSize = 24
    close.Text = "X"
    close.Parent = header
    close.MouseButton1Click:Connect(function()
        gui.Enabled = false
    end)

    local itemsFrame = Instance.new("Frame")
    itemsFrame.Size = UDim2.new(1, -20, 1, -75)
    itemsFrame.Position = UDim2.new(0, 10, 0, 70)
    itemsFrame.BackgroundTransparency = 1
    itemsFrame.Parent = frame

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 10)
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center
    list.Parent = itemsFrame

    local buttons = {}

    shopEvent.OnClientEvent:Connect(function(action, items)
        if action ~= "open" then return end

        for _, button in ipairs(buttons) do
            button:Destroy()
        end
        buttons = {}

        for _, item in ipairs(items) do
            local button = Instance.new("TextButton")
            button.Size = UDim2.new(0, 470, 0, 68)
            button.BackgroundColor3 = Color3.fromRGB(90, 75, 130)
            button.TextColor3 = Color3.new(1, 1, 1)
            button.Font = Enum.Font.FredokaOne
            button.TextSize = 20
            local currency = item.Currency == "tokens" and "Token" or "Koin"
            button.Text = item.Name .. "  —  " .. item.Cost .. " " .. currency .. "\n" .. item.Desc
            button.Parent = itemsFrame
            table.insert(buttons, button)

            button.MouseButton1Click:Connect(function()
                shopEvent:FireServer("buy", item.Key)
            end)
        end

        gui.Enabled = true
    end)
end

return ShopUI
