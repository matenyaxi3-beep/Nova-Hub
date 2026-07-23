local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local farmSpeed = 180
local isFarming = false
local farmConnection = nil

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomAutoFarmUI"
ScreenGui.Parent = game:CoreGui
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10) -- Глубокий черный
MainFrame.BackgroundTransparency = 0.1
MainFrame.Position = UDim2.new(0.05, 0, 0.35, 0)
MainFrame.Size = UDim2.new(0, 240, 0, 130)
MainFrame.Active = true
MainFrame.Draggable = true 

local FrameCorner = Instance.new("UICorner", MainFrame)
FrameCorner.CornerRadius = UDim.new(0, 12)
local Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 0, 0.1, 0)
Title.Size = UDim2.new(1, 0, 0.3, 0)
Title.Font = Enum.Font.GothamBold
Title.Text = "WORLD 2 AUTOFARM"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 16
local StartBtn = Instance.new("TextButton")
StartBtn.Name = "StartBtn"
StartBtn.Parent = MainFrame
StartBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25) 
StartBtn.Position = UDim2.new(0.05, 0, 0.5, 0)
StartBtn.Size = UDim2.new(0.9, 0, 0.35, 0)
StartBtn.Font = Enum.Font.GothamSemibold
StartBtn.Text = "Start AutoFarm World2"
StartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
StartBtn.TextSize = 14

local BtnCorner = Instance.new("UICorner", StartBtn)
BtnCorner.CornerRadius = UDim.new(0, 8)

local function getSortedWaypoints()
    local waypoints = {}
    local map = workspace:FindFirstChild("World 2") or workspace:FindFirstChild("World2") or workspace:FindFirstChild("Map2")
    
    if not map then
      v in pairs(workspace:GetChildren()) do
            if string.find(string.lower(v.Name), "world") and string.find(v.Name, "2") then
                map = v
                break
            end
        end
    end

    if map then
        for _, obj in pairs(map:GetDescendants()) do
            if obj:IsA("BasePart") and obj.CanTouch == true then
                table.insert(waypoints, obj)
            end
        end
        table.sort(waypoints, function(a, b)
            return a.Position.Z > b.Position.Z -- Меняй > на < если полетит назад
        end)
    end
    
    return waypoints
end

local function toggleFarm()
    isFarming = not isFarming
    
    if isFarming then
        StartBtn.Text = "STOP AUTOFARM"
        StartBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
        
        local waypoints = getSortedWaypoints()
        if #waypoints == 0 then
            warn("Карта мира 2 не найдена в Workspace!")
            isFarming = false
            StartBtn.Text = "Start AutoFarm World2"
            StartBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            return
        end
        
        local currentTargetIndex = 1
        farmConnection = RunService.Heartbeat:Connect(function(deltaTime)
            local character = player.Character
            local rootPart = character and character:FindFirstChild("HumanoidRootPart")
            
            if not rootPart or not isFarming then return end
            
            local targetPart = waypoints[currentTargetIndex]
            if not targetPart then
                local winPart = workspace:FindFirstChild("Win") or workspace:FindFirstChild("Reward")
                if winPart then
                    targetPart = winPart
                else
                    print("Пройдено! Награда забрана.")
                    toggleFarm()
                    return
                end
            end
            
            local targetPos = targetPart.Position + Vector3.new(0, 2.5, 0)
            local moveDirection = (targetPos - rootPart.Position).Unit
            local distance = (targetPos - rootPart.Position).Magnitude
            
            
            if distance < 4 then
                if firetouchinterest then
                    firetouchinterest(targetPart, rootPart, 0)
                    firetouchinterest(targetPart, rootPart, 1)
                end
                
                
                currentTargetIndex = currentTargetIndex + 1
            else
               
                rootPart.Velocity = Vector3.new(0,0,0) 
                rootPart.CFrame = rootPart.CFrame + (moveDirection * farmSpeed * deltaTime)
            end
        end)
        
    else

        if farmConnection then
            farmConnection:Disconnect()
            farmConnection = nil
        end
        StartBtn.Text = "Start AutoFarm World2"
        StartBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    end
end

StartBtn.MouseButton1Click:Connect(toggleFarm)
print("Скрипт точь-в-точь как на видео загружен!")
