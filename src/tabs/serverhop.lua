local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local ServerHopTab = {}
local placeId = game.PlaceId
local MAX_PLAYERS = game.Players.MaxPlayers

local function findBestServerJobId()
	local cursor = ""
	local bestJobId = nil
	local highestCount = -1

	repeat
		local url = string.format(
			"https://games.roproxy.com/v1/games/%d/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100%s",
			placeId,
			cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or ""
		)

		local ok, response = pcall(function()
			return HttpService:GetAsync(url)
		end)

		if not ok then
			warn("RoProxy request failed:", response)
			break
		end

		local decodedOk, data = pcall(function()
			return HttpService:JSONDecode(response)
		end)

		if not decodedOk or type(data) ~= "table" or type(data.data) ~= "table" then
			warn("Failed to decode RoProxy response")
			break
		end

		for _, server in ipairs(data.data) do
			local playing = tonumber(server.playing) or 0
			local maxPlayers = tonumber(server.maxPlayers) or MAX_PLAYERS
			local jobId = server.id

			if type(jobId) == "string" and jobId ~= game.JobId and playing < maxPlayers and playing > highestCount then
				highestCount = playing
				bestJobId = jobId
			end
		end

		cursor = data.nextPageCursor or ""
	until cursor == ""

	return bestJobId
end

local function HopServer(Window)    
    if placeId == 0 then
        return false, "This place cannot be used for server hopping."
    end

    local targetJobId = findBestServerJobId()
	if targetJobId then
		local options = Instance.new("TeleportOptions")
		options.ServerInstanceId = targetJobId
		TeleportService:Teleport(placeId, { LocalPlayer }, options)
	else
		TeleportService:Teleport(placeId, { LocalPlayer })
	end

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
