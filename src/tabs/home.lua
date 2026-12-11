local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local HomeTab = {}

function HomeTab.Init(Window, State)
    local Tab = Window:CreateTab({ name = "Home", icon = 93364949241311 })

    Tab:CreateButton({
        name = "Say hello",
        callback = function()
            if State.Unloaded then
                return
            end
            Window:Notify({ title = "Hello", content = "Your first element works." })
        end,
    })

    Tab:CreateToggle({
        name = "Auto Sprint",
        callback = function(value)
            if State.Unloaded then
                return
            end
            State.AutoSprint = value

            if not value then
                local character = LocalPlayer.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if humanoid and State.AutoSprintOriginalWalkSpeed then
                    humanoid.WalkSpeed = State.AutoSprintOriginalWalkSpeed
                    State.AutoSprintOriginalWalkSpeed = nil
                end
            end

            print("Auto Sprint:", value)
        end,
    })

    State.TrackThread(task.spawn(function()
        while not State.Unloaded do
            if State.AutoSprint then
                local character = LocalPlayer.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if humanoid and humanoid.MoveDirection.Magnitude > 0 then
                    if not State.AutoSprintOriginalWalkSpeed then
                        State.AutoSprintOriginalWalkSpeed = humanoid.WalkSpeed
                    end
                    humanoid.WalkSpeed = 24
                end
            end
            task.wait(0.1)
        end
    end))
end

return HomeTab
