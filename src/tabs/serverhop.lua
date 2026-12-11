local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local ServerHopTab = {}

local function HopServer(Window)
    local placeId = game.PlaceId
    if placeId == 0 then
        return false, "This place cannot be used for server hopping."
    end

    local teleportAsync = TeleportService.TeleportAsync
    if type(teleportAsync) == "function" then
        local ok, err = pcall(TeleportService.TeleportAsync, TeleportService, placeId, { LocalPlayer })
        if not ok then
            return false, tostring(err)
        end
        return true
    end

    local teleport = TeleportService.Teleport
    if type(teleport) == "function" then
        local ok, err = pcall(TeleportService.Teleport, TeleportService, placeId, LocalPlayer)
        if not ok then
            return false, tostring(err)
        end
        return true
    end

    return false, "TeleportService does not support teleporting in this environment."
end

function ServerHopTab.Init(Window, State)
    local Tab = Window:CreateTab({ name = "Server", icon = 93364949241311 })

    State.ServerHopPending = false

    Tab:CreateToggle({
        name = "Server Hop",
        callback = function(value)
            if State.Unloaded or not value or State.ServerHopPending then
                return
            end

            State.ServerHopPending = true
            local ok, err = HopServer(Window)

            if not ok then
                State.ServerHopPending = false
                Window:Notify({
                    title = "Server Hop",
                    content = err or "Teleport failed.",
                })
            end
        end,
    })
end

return ServerHopTab
