local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local AutoFarmTab = {}
local BEHIND_OFFSET = 4

local function GetTargetCharacter()
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not playerGui then
        return nil
    end

    local screenGui = playerGui:FindFirstChild("ScreenGui")
    local targetText = screenGui
        and screenGui:FindFirstChild("UI")
        and screenGui.UI:FindFirstChild("Target")
        and screenGui.UI.Target:FindFirstChild("TargetText")

    if not targetText or type(targetText.Text) ~= "string" then
        return nil
    end

    local targetName = targetText.Text
    if targetName == "" or targetName == LocalPlayer.Name then
        return nil
    end

    local targetPlayer = Players:FindFirstChild(targetName)
    if targetPlayer then
        return targetPlayer.Character
    end

    return Workspace:FindFirstChild(targetName)
end

local function GetTargetHitbox(character)
    return character and (
        character:FindFirstChild("baseHitbox")
        or character:FindFirstChild("HumanoidRootPart")
        or character:FindFirstChild("Head")
    )
end

local function RestoreCharacterCollision(State)
    if State.AutoFarmCollision then
        for part, canCollide in pairs(State.AutoFarmCollision) do
            if part and part.Parent then
                pcall(function()
                    part.CanCollide = canCollide
                end)
            end
        end
    end
    State.AutoFarmCollision = {}
end

local function RestorePlayerPosition(State)
    if State.AutoFarmOriginalCFrame then
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            pcall(function()
                root.CFrame = State.AutoFarmOriginalCFrame
            end)
        end
    end
    State.AutoFarmOriginalCFrame = nil
end

local function ApplyNoclip(State)
    local character = LocalPlayer.Character
    if not character then
        return
    end

    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if State.AutoFarmCollision[part] == nil then
                State.AutoFarmCollision[part] = part.CanCollide
            end
            part.CanCollide = false
        end
    end
end

local function ThrowKnife(State)
    if State.Unloaded or not State.AutoFarm then
        return
    end

    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not humanoid or not backpack then
        return
    end

    local knife = backpack:FindFirstChild("Knife")
    if not knife then
        return
    end

    local targetCharacter = GetTargetCharacter()
    local targetHitbox = GetTargetHitbox(targetCharacter)
    if not targetHitbox then
        return
    end

    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local throwKnife = remotes and remotes:FindFirstChild("ThrowKnife")
    if not throwKnife or not throwKnife.FireServer then
        return
    end

    local ok = pcall(function()
        humanoid:EquipTool(knife)
        task.wait(0.1)
        humanoid:UnequipTools()
    end)
    if not ok then
        return
    end

    local function randompart()
			local hits = {
				0,
				1,
				2,
				-1,
				-2,
			}
			return hits[math.random(1, #hits)]
		end

    pcall(function()
        local Target = game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.UI.Target.TargetText.Text
		local x = game.Workspace[Target].HumanoidRootPart.Position.X + randompart()
		local y = game.Workspace[Target].HumanoidRootPart.Position.Y + randompart()
		local z = game.Workspace[Target].HumanoidRootPart.Position.Z + randompart()

        local args = {
							[1] = Vector3.new(x, y, z),
							[2] = 0,
							[3] = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
						}

                        game:GetService("Players").LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
						game:GetService("ReplicatedStorage").Remotes.ThrowKnife:FireServer(unpack(args))
						wait(.1)
						game:GetService("Players").LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
						wait(.6)
       --[[ throwKnife:FireServer(
            targetHitbox.Position,
            0,
            CFrame.new()
        )--]]
    end)
end

function AutoFarmTab.Init(Window, State)
    local Tab = Window:CreateTab({ name = "Auto Farm", icon = 93364949241311 })

    State.AutoFarm = false
    State.AutoFarmCollision = {}

    State.AutoFarmStop = function()
        State.AutoFarm = false
        RestoreCharacterCollision(State)
        RestorePlayerPosition(State)
    end

    Tab:CreateToggle({
        name = "Auto Farm",
        callback = function(value)
            if State.Unloaded then
                return
            end

            State.AutoFarm = value

            if not value then
                State.AutoFarmStop()
                Window:Notify({ title = "Auto Farm", content = "Disabled." })
                return
            end

            if not State.AutoFarmOriginalCFrame then
                local character = LocalPlayer.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if root then
                    State.AutoFarmOriginalCFrame = root.CFrame
                end
            end

            State.AutoFarmCollision = {}
            Window:Notify({ title = "Auto Farm", content = "Enabled." })
        end,
    })

    State.TrackConnection(RunService.RenderStepped:Connect(function()
        if State.Unloaded or not State.AutoFarm then
            return
        end

        ApplyNoclip(State)

        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root then
            return
        end

        local targetCharacter = GetTargetCharacter()
        local targetHitbox = GetTargetHitbox(targetCharacter)
        if not targetHitbox then
            return
        end

        root.CFrame = targetHitbox.CFrame * CFrame.new(0, 0, BEHIND_OFFSET)

        local knifeHost = Workspace:FindFirstChild("KnifeHost")
        if knifeHost then
            for _, part in ipairs(knifeHost:GetDescendants()) do
                if part:IsA("BasePart") and part.Archivable then
                    pcall(function()
                        part.CFrame = targetHitbox.CFrame
                    end)
                end
            end
        end
    end))

    State.TrackThread(task.spawn(function()
        while not State.Unloaded do
            if State.AutoFarm then
                ThrowKnife(State)
            end
            task.wait(0.5)
        end
    end))
end

return AutoFarmTab