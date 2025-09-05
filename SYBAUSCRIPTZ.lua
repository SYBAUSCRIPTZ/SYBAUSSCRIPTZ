-- // SYBAUSCRIPTZ v2 //
-- by Joseph M

-- Load Rayfield
local success, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)

if not success or not Rayfield then
    warn("SYBAUSCRIPTZ: Failed to load Rayfield!")
    return
end

-- Setup Window
local Window = Rayfield:CreateWindow({
    Name = "SYBAUSCRIPTZ",
    LoadingTitle = "SYBAUSCRIPTZ",
    LoadingSubtitle = "by Joseph M",
    ShowText = "Rayfield",
    Theme = "Default",
    ToggleUIKeybind = "K",
    ConfigurationSaving = { Enabled = true, FolderName = "SYBAUSCRIPTZ", FileName = "Config" }
})

-- Tabs
local PlayerTab = Window:CreateTab("Player", 4483362458)
local FootballTab = Window:CreateTab("Football", 4483362458)

-- Vars
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hrp = character:WaitForChild("HumanoidRootPart")
local hum = character:WaitForChild("Humanoid")

getgenv().MagnetRange = 15
getgenv().MagnetStrength = 0.2
getgenv().AutoJump = false
getgenv().AutoCatch = false
getgenv().QBHelper = false

-- Walkspeed Slider
PlayerTab:CreateSlider({
    Name = "Walkspeed",
    Range = {16, 200},
    Increment = 1,
    Suffix = " speed",
    CurrentValue = hum.WalkSpeed,
    Flag = "Walkspeed",
    Callback = function(val) hum.WalkSpeed = val end
})

-- JumpPower Slider
PlayerTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 300},
    Increment = 1,
    Suffix = " power",
    CurrentValue = hum.JumpPower,
    Flag = "JumpPower",
    Callback = function(val) hum.JumpPower = val end
})

-- Magnet Controls
FootballTab:CreateSlider({
    Name = "Magnet Range",
    Range = {5, 100},
    Increment = 1,
    Suffix = " studs",
    CurrentValue = 15,
    Flag = "MagnetRange",
    Callback = function(val) getgenv().MagnetRange = val end
})

FootballTab:CreateSlider({
    Name = "Magnet Strength",
    Range = {0.1, 1},
    Increment = 0.1,
    Suffix = " force",
    CurrentValue = 0.2,
    Flag = "MagnetStrength",
    Callback = function(val) getgenv().MagnetStrength = val end
})

-- Auto Jump
PlayerTab:CreateToggle({
    Name = "Auto Jump",
    CurrentValue = false,
    Flag = "AutoJump",
    Callback = function(v) getgenv().AutoJump = v end
})

-- Auto Catch
FootballTab:CreateToggle({
    Name = "Auto Catch",
    CurrentValue = false,
    Flag = "AutoCatch",
    Callback = function(v) getgenv().AutoCatch = v end
})

-- QB Helper
FootballTab:CreateToggle({
    Name = "QB Helper",
    CurrentValue = false,
    Flag = "QBHelper",
    Callback = function(v) getgenv().QBHelper = v end
})

-- Loops
game:GetService("RunService").RenderStepped:Connect(function()
    if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
    character = player.Character
    hrp = character.HumanoidRootPart
    hum = character:FindFirstChildOfClass("Humanoid")

    -- Magnet
    local ball = workspace:FindFirstChild("Football")
    if ball and ball:IsA("BasePart") then
        local dist = (ball.Position - hrp.Position).Magnitude
        if dist <= getgenv().MagnetRange then
            local newPos = ball.Position:Lerp(hrp.Position, getgenv().MagnetStrength)
            ball.CFrame = CFrame.new(newPos)
        end
    end

    -- Auto Catch
    if getgenv().AutoCatch and ball and (ball.Position - hrp.Position).Magnitude <= 10 then
        ball.CFrame = CFrame.new(hrp.Position + Vector3.new(0, 3, 0))
    end

    -- QB Helper
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "Quarterback" and obj:FindFirstChild("HumanoidRootPart") then
            local qhrp = obj.HumanoidRootPart
            if getgenv().QBHelper and not qhrp:FindFirstChild("QBHighlight") then
                local h = Instance.new("Highlight")
                h.Name = "QBHighlight"
                h.Adornee = qhrp
                h.FillColor = Color3.fromRGB(255, 0, 0)
                h.OutlineColor = Color3.fromRGB(255, 255, 255)
                h.Parent = qhrp
            elseif not getgenv().QBHelper and qhrp:FindFirstChild("QBHighlight") then
                qhrp.QBHighlight:Destroy()
            end
        end
    end
end)

-- Auto Jump Loop
game:GetService("RunService").Stepped:Connect(function()
    if getgenv().AutoJump and hum and hum.FloorMaterial ~= Enum.Material.Air then
        hum.Jump = true
    end
end)
