local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local State = {
    UI_TITLE = "Assassin.exe",
    GLOBAL_KEY = "__ASSASSIN_EXE_UI_STATE__",
    Unloaded = false,
    AutoSprint = false,
    AutoSprintOriginalWalkSpeed = nil,
    AutoFarm = false,
    AutoFarmCollision = {},
    AutoFarmOriginalCFrame = nil,
    ServerHopPending = false,
    AutoFarmStop = nil,
    Connections = {},
    Threads = {},
    Instances = {},
    Window = nil,
    Unload = nil,
}

function State.TrackConnection(conn)
    if conn then
        table.insert(State.Connections, conn)
    end
    return conn
end

function State.TrackThread(co)
    if co then
        table.insert(State.Threads, co)
    end
    return co
end

function State.TrackInstance(inst)
    if inst then
        table.insert(State.Instances, inst)
    end
    return inst
end

State.TrackConnection(LocalPlayer.CharacterAdded:Connect(function()
    if State.Unloaded then
        return
    end
    State.AutoSprint = false
    State.AutoSprintOriginalWalkSpeed = nil
    State.AutoFarm = false
    State.AutoFarmOriginalCFrame = nil
end))

return State
