local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local ServerHopTab = {}

local function HopServer(Window)
    local placeId = game.PlaceId
    
    if placeId == 0 then
        return false, "This place cannot be used for server hopping."
    end

    TeleportService:Teleport(placeId, LocalPlayer)

    return true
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
