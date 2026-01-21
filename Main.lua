-- [[ YUUTOES UNIVERSAL HUB - REJOIN EDITION ]] --
repeat task.wait() until game:IsLoaded() and game:GetService("Players").LocalPlayer

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local player = Players.LocalPlayer

-- State
local state = {
    autoAccept = false,
    giftLimit = 5,
    selectedItemName = nil,
    guiVisible = true
}

-- [[ UI CONSTRUCTION ]] --
local screenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
screenGui.Name = "YuutoesRejoinHub"
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 300, 0, 460) -- Slightly taller for rejoin button
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -230)
mainFrame.BackgroundColor3 = Color3.fromRGB(252, 248, 250)
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 15)

-- Draggable Logic
local dragging, dragStart, startPos
mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- [[ SILENT BYPASS LOOP ]] --
task.spawn(function()
    while task.wait(0.1) do
        if state.autoAccept then
            pcall(function()
                local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                if remotes then
                    -- Fire Accept and spam the Close remote you provided
                    local accept = remotes:FindFirstChild("GiftAcceptEvent")
                    if accept then accept:FireServer() end
                    
                    local close = remotes:FindFirstChild("CloseFrameEvent")
                    if close then close:FireServer() end
                end
            end)
        end
    end
end)

-- [[ DROPDOWN & BUTTONS ]] --
local scroll = Instance.new("ScrollingFrame", mainFrame)
scroll.Size = UDim2.new(1, -20, 0, 130)
scroll.Position = UDim2.new(0, 10, 0, 50)
scroll.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UIListLayout", scroll)

local function updateDropdown()
    for _, c in ipairs(scroll:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
    local seen = {}
    for _, item in ipairs(player.Backpack:GetChildren()) do
        if item:IsA("Tool") and not seen[item.Name] then
            seen[item.Name] = true
            local btn = Instance.new("TextButton", scroll)
            btn.Size = UDim2.new(1, 0, 0, 30)
            btn.Text = item.Name
            btn.BackgroundColor3 = (state.selectedItemName == item.Name) and Color3.fromRGB(200, 255, 200) or Color3.fromRGB(240, 240, 240)
            btn.MouseButton1Click:Connect(function()
                state.selectedItemName = item.Name
                updateDropdown()
            end)
        end
    end
end
updateDropdown()

local function createBtn(text, y, color, callback)
    local btn = Instance.new("TextButton", mainFrame)
    btn.Size = UDim2.new(1, -20, 0, 40)
    btn.Position = UDim2.new(0, 10, 0, y)
    btn.Text = text
    btn.BackgroundColor3 = color
    btn.Font = Enum.Font.SourceSansBold
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- Controls
local toggleAcc = createBtn("Auto-Accept/Close: OFF", 190, Color3.fromRGB(240, 200, 210), function()
    state.autoAccept = not state.autoAccept
    toggleAcc.Text = state.autoAccept and "Auto-Accept/Close: ON" or "Auto-Accept/Close: OFF"
end)

createBtn("🚀 AUTO GIFT (Nearest)", 240, Color3.fromRGB(200, 230, 200), function()
    local target, dist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local d = (player.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if d < dist then dist = d; target = p end
        end
    end
    if target and state.selectedItemName then
        player.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
        task.wait(0.2)
        local sent = 0
        for _, item in ipairs(player.Backpack:GetChildren()) do
            if sent >= state.giftLimit then break end
            if item.Name == state.selectedItemName then
                player.Character.Humanoid:EquipTool(item)
                task.wait(0.05)
                local prompt = target.Character:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt then fireproximityprompt(prompt) end
                sent = sent + 1
                task.wait(0.1)
            end
        end
    end
end)

-- THE REJOIN BUTTON
createBtn("🔄 REJOIN SERVER", 290, Color3.fromRGB(180, 200, 240), function()
    if #Players:GetPlayers() <= 1 then
        TeleportService:Teleport(game.PlaceId, player)
    else
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
    end
end)

-- Limit Input
local limitIn = Instance.new("TextBox", mainFrame)
limitIn.Size = UDim2.new(1, -20, 0, 30)
limitIn.Position = UDim2.new(0, 10, 0, 340)
limitIn.Text = "5"
limitIn.PlaceholderText = "Limit..."
limitIn.FocusLost:Connect(function() state.giftLimit = tonumber(limitIn.Text) or 5 end)

-- Toggle (Q)
UserInputService.InputBegan:Connect(function(i, p)
    if p then return end
    if i.KeyCode == Enum.KeyCode.Q then
        state.guiVisible = not state.guiVisible
        mainFrame.Visible = state.guiVisible
    end
end)