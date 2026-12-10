local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local heartbeatConnection = nil
local stateConnection = nil

pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "system anti fling loaded",
        Text = "anti fling has active",
        Duration = 3.5
    })
end)

local function cleanup()
    if heartbeatConnection then
        heartbeatConnection:Disconnect()
        heartbeatConnection = nil
    end
    if stateConnection then
        stateConnection:Disconnect()
        stateConnection = nil
    end
end

local function applyProtections(character)
    cleanup()
    local humanoid = character:WaitForChild("Humanoid", 10)
    local rootPart = character:WaitForChild("HumanoidRootPart", 10)
    if not humanoid or not rootPart then
        return
    end

    stateConnection = humanoid.StateChanged:Connect(function(_, newState)
        if newState == Enum.HumanoidStateType.Ragdoll 
        or newState == Enum.HumanoidStateType.FallingDown 
        or newState == Enum.HumanoidStateType.PlatformStanding then
            task.defer(function()
                if humanoid and humanoid.Parent then
                    humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
            end)
        end
    end)

    heartbeatConnection = RunService.Heartbeat:Connect(function()
        if not character:IsDescendantOf(workspace) or humanoid.Health <= 0 then
            return
        end

        local currentState = humanoid:GetState()
        local isRagdolled = (
            currentState == Enum.HumanoidStateType.Ragdoll 
            or currentState == Enum.HumanoidStateType.FallingDown 
            or currentState == Enum.HumanoidStateType.PlatformStanding
        )

        if isRagdolled then
            if rootPart.AssemblyLinearVelocity.Magnitude > 30 then
                rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end
            if rootPart.AssemblyAngularVelocity.Magnitude > 30 then
                rootPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
            end
        end
    end)
end

if LocalPlayer.Character then
    applyProtections(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(applyProtections)

RunService.Stepped:Connect(function()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            for _, child in ipairs(player.Character:GetDescendants()) do
                if child:IsA("BasePart") and child.CanCollide then
                    child.CanCollide = false
                end
            end
        end
    end
end)
