local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

getgenv().OP_AIM_ENABLED = not (getgenv().OP_AIM_ENABLED or false)

if getgenv().OP_AIM_CONNECTION then
    getgenv().OP_AIM_CONNECTION:Disconnect()
end

if not getgenv().OP_AIM_ENABLED then
    return
end

local function hasTool()
    local char = LocalPlayer.Character
    if not char then return false end

    for _, v in pairs(char:GetChildren()) do
        if v:IsA("Tool") then
            return true
        end
    end

    return false
end

local function isVisible(head)
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {LocalPlayer.Character}
    params.FilterType = Enum.RaycastFilterType.Blacklist

    local result = workspace:Raycast(
        Camera.CFrame.Position,
        head.Position - Camera.CFrame.Position,
        params
    )

    return result and result.Instance and result.Instance:IsDescendantOf(head.Parent)
end

local function getClosest()
    local closest = nil
    local shortest = math.huge
    local myPos = Camera.CFrame.Position

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local head = player.Character:FindFirstChild("Head")
            local hum = player.Character:FindFirstChildOfClass("Humanoid")

            if head and hum and hum.Health > 0 and isVisible(head) then
                local dist = (head.Position - myPos).Magnitude
                if dist < shortest then
                    shortest = dist
                    closest = head
                end
            end
        end
    end

    return closest
end

getgenv().OP_AIM_CONNECTION = RunService.RenderStepped:Connect(function()
    if not hasTool() then return end

    local target = getClosest()
    if target then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
    end
end)
