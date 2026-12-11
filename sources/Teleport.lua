local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local PLACE_ID = game.PlaceId
local MAX_PLAYERS = game.Players.MaxPlayers

local function findBestServerJobId()
	local cursor = ""
	local bestJobId = nil
	local highestCount = -1

	repeat
		local url = string.format(
			"https://games.roproxy.com/v1/games/%d/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100%s",
			PLACE_ID,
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

local function teleportToFullestWithRoom(player)
	local targetJobId = findBestServerJobId()
	if targetJobId then
		local options = Instance.new("TeleportOptions")
		options.ServerInstanceId = targetJobId
		TeleportService:TeleportAsync(PLACE_ID, { player }, options)
	else
		TeleportService:TeleportAsync(PLACE_ID, { player })
	end
end

return {
	FindBestServerJobId = findBestServerJobId,
	TeleportToFullestWithRoom = teleportToFullestWithRoom,
}