-- 🐾 Pet Enlarger GUI (Proportional Scaling - No Shape Loss, Draggable, Live KG)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

-- 📌 Create GUI
local gui = Instance.new("ScreenGui")
gui.Name = "PetEnlargerGUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

-- 📦 Main Frame
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 250, 0, 120)
frame.Position = UDim2.new(0.5, -125, 0.5, -50)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "🐾 Pet Enlarger"
title.Font = Enum.Font.FredokaOne
title.TextSize = 20
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Parent = frame

-- Live KG Label
local weightLabel = Instance.new("TextLabel")
weightLabel.Size = UDim2.new(1, 0, 0, 20)
weightLabel.Position = UDim2.new(0, 0, 0.25, 0)
weightLabel.BackgroundTransparency = 1
weightLabel.Text = "Weight: 0 KG"
weightLabel.Font = Enum.Font.FredokaOne
weightLabel.TextSize = 16
weightLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
weightLabel.Parent = frame

-- Button
local enlargeBtn = Instance.new("TextButton")
enlargeBtn.Size = UDim2.new(0.8, 0, 0, 40)
enlargeBtn.Position = UDim2.new(0.1, 0, 0.55, 0)
enlargeBtn.BackgroundColor3 = Color3.fromRGB(60, 120, 60)
enlargeBtn.Text = "Enlarge Pet x20"
enlargeBtn.Font = Enum.Font.FredokaOne
enlargeBtn.TextSize = 18
enlargeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
enlargeBtn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 8)
btnCorner.Parent = enlargeBtn

-- Hover effect
enlargeBtn.MouseEnter:Connect(function()
    TweenService:Create(enlargeBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(80, 160, 80)}):Play()
end)
enlargeBtn.MouseLeave:Connect(function()
    TweenService:Create(enlargeBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(60, 120, 60)}):Play()
end)

-- 📏 True proportional scaling function
local function scaleModel(model, factor)
    for _, obj in ipairs(model:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Size = obj.Size * factor
            obj.Position = obj.Position * factor
        elseif obj:IsA("SpecialMesh") then
            obj.Scale = obj.Scale * factor
        elseif obj:IsA("Attachment") then
            obj.Position = obj.Position * factor
        end
    end
end

-- 🐕 Enlarge Pet + Live KG
local currentPet
local baseWeight = 5 -- weight per unit size (example)

local function enlargePet(petTool)
    if petTool:IsA("Model") then
        scaleModel(petTool, 20)
        currentPet = petTool
    elseif petTool:IsA("Tool") then
        for _, obj in ipairs(petTool:GetChildren()) do
            if obj:IsA("Model") then
                scaleModel(obj, 20)
                currentPet = obj
            elseif obj:IsA("BasePart") then
                local mesh = obj:FindFirstChildOfClass("SpecialMesh")
                if mesh then
                    mesh.Scale = mesh.Scale * 20
                else
                    obj.Size = obj.Size * 20
                end
                currentPet = petTool
            end
        end
    end
end

-- Weight updater
RunService.Heartbeat:Connect(function()
    if currentPet and currentPet:IsDescendantOf(workspace) then
        local totalSize = 0
        for _, part in ipairs(currentPet:GetDescendants()) do
            if part:IsA("BasePart") then
                totalSize += part.Size.Magnitude
            end
        end
        local weight = math.floor(totalSize * baseWeight)
        weightLabel.Text = "Weight: " .. weight .. " KG"
    end
end)

-- Button click
enlargeBtn.MouseButton1Click:Connect(function()
    local char = player.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool") or player.Backpack:FindFirstChildOfClass("Tool")
    if tool then
        task.spawn(function()
            task.wait(0.2) -- wait for full spawn
            enlargePet(tool)
        end)
    else
        warn("⚠ No pet/tool equipped to enlarge!")
    end
end)

-- 🎯 Draggable GUI
local dragging = false
local dragStart, startPos

frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)

frame.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)
