-- Fly khusus Studio untuk testing tanpa mouse.
-- Tekan F: on/off | WASD: gerak | Q/E: turun/naik | I/J/K/L: putar kamera
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local FlyTest = {}
local player = Players.LocalPlayer
local enabled = false
local bodyVelocity = nil
local previousCameraType = nil
local yaw, pitch = 0, 0

local function toggle()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChild("Humanoid")
    if not root or not humanoid then return end

    local camera = workspace.CurrentCamera

    enabled = not enabled

    if enabled then
        local look = camera.CFrame.LookVector
        yaw = math.atan2(-look.X, -look.Z)
        pitch = math.asin(math.clamp(look.Y, -1, 1))

        previousCameraType = camera.CameraType
        camera.CameraType = Enum.CameraType.Scriptable

        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.Parent = root
        humanoid.PlatformStand = true
    else
        if bodyVelocity then
            bodyVelocity:Destroy()
            bodyVelocity = nil
        end
        humanoid.PlatformStand = false
        if previousCameraType then
            camera.CameraType = previousCameraType
            previousCameraType = nil
        end
    end
end

function FlyTest.start()
    -- Sengaja hanya jalan di Roblox Studio, bukan di game published.
    if not RunService:IsStudio() then return end

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.F then
            toggle()
        end
    end)

    RunService.RenderStepped:Connect(function()
        if not enabled or not bodyVelocity then return end

        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then return end

        local camera = workspace.CurrentCamera

        -- Putar kamera pakai keyboard
        local turnSpeed = 0.05
        if UserInputService:IsKeyDown(Enum.KeyCode.J) then yaw -= turnSpeed end
        if UserInputService:IsKeyDown(Enum.KeyCode.L) then yaw += turnSpeed end
        if UserInputService:IsKeyDown(Enum.KeyCode.I) then pitch = math.clamp(pitch + turnSpeed, -1.4, 1.4) end
        if UserInputService:IsKeyDown(Enum.KeyCode.K) then pitch = math.clamp(pitch - turnSpeed, -1.4, 1.4) end

        local rotation = CFrame.Angles(pitch, yaw, 0)
        local offset = rotation:VectorToWorldSpace(Vector3.new(0, 4, 10))
        camera.CFrame = CFrame.new(root.Position + offset) * rotation

        -- Gerak relatif terhadap kamera
        local move = Vector3.new(0, 0, 0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += Vector3.new(0, 0, -1) end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move += Vector3.new(0, 0, 1) end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move += Vector3.new(-1, 0, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += Vector3.new(1, 0, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.Q) then move += Vector3.new(0, -1, 0) end

        if move.Magnitude > 0 then
            bodyVelocity.Velocity = rotation:VectorToWorldSpace(move.Unit * 60)
        else
            bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        end
    end)
end

return FlyTest
