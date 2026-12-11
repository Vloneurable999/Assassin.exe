local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Unloader = {}

local function getRootEnvironment()
    if type(getgenv) == "function" then
        local ok, env = pcall(getgenv)
        if ok and type(env) == "table" then
            return env
        end
    end
    return shared
end

function Unloader.DestroyMatchingUIs(uiTitle)
    local targets = { PlayerGui }
    pcall(function()
        table.insert(targets, CoreGui)
    end)

    for _, container in ipairs(targets) do
        for _, child in ipairs(container:GetChildren()) do
            if child.Name == uiTitle or child:FindFirstChild(uiTitle, true) then
                pcall(function()
                    child:Destroy()
                end)
            end
        end
    end
end

function Unloader.UnloadExisting()
    local rootEnv = getRootEnvironment()
    local previous = rootEnv["__ASSASSIN_EXE_UI_STATE__"]
    if type(previous) == "table" and type(previous.Unload) == "function" then
        pcall(previous.Unload)
    end
    Unloader.DestroyMatchingUIs("Assassin.exe")
end

function Unloader.RegisterCurrent(State)
    local rootEnv = getRootEnvironment()

    local function Unload()
        if State.Unloaded then
            return
        end
        State.Unloaded = true
        State.AutoSprint = false

        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid and State.AutoSprintOriginalWalkSpeed then
            humanoid.WalkSpeed = State.AutoSprintOriginalWalkSpeed
        end
        State.AutoSprintOriginalWalkSpeed = nil

        if type(State.AutoFarmStop) == "function" then
            pcall(State.AutoFarmStop)
        end
        State.AutoFarmStop = nil

        for _, conn in ipairs(State.Connections) do
            pcall(function()
                if conn.Connected then
                    conn:Disconnect()
                end
            end)
        end
        table.clear(State.Connections)

        for _, co in ipairs(State.Threads) do
            pcall(function()
                if coroutine.status(co) ~= "dead" then
                    task.cancel(co)
                end
            end)
        end
        table.clear(State.Threads)

        if State.Window then
            pcall(function()
                if type(State.Window.Destroy) == "function" then
                    State.Window:Destroy()
                elseif type(State.Window.Unload) == "function" then
                    State.Window:Unload()
                end
            end)
            State.Window = nil
        end

        for _, inst in ipairs(State.Instances) do
            pcall(function()
                if inst and inst.Parent then
                    inst:Destroy()
                end
            end)
        end
        table.clear(State.Instances)

        Unloader.DestroyMatchingUIs(State.UI_TITLE)

        if rootEnv[State.GLOBAL_KEY] == State then
            rootEnv[State.GLOBAL_KEY] = nil
        end
    end

    State.Unload = Unload
    rootEnv[State.GLOBAL_KEY] = State
end

return Unloader
