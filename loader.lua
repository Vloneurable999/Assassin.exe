-- Replace USER, REPO, and TOKEN with your private repo details
local USER = "Vloneurable999"
local REPO = "Assassin.exe"
local BRANCH = "main"
local TOKEN = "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"

local BASE_URL = string.format("https://raw.githubusercontent.com/%s/%s/%s/", USER, REPO, BRANCH)

local function FetchFile(path)
    local req = request or http_request or (syn and syn.request)
    if req and TOKEN ~= "" and TOKEN ~= "YOUR_GITHUB_PAT" then
        local res = req({
            Url = BASE_URL .. path,
            Method = "GET",
            Headers = {
                ["Authorization"] = "token " .. TOKEN,
            },
        })
        if res and res.StatusCode == 200 and res.Body then
            return res.Body
        end
        error(string.format("Failed to fetch '%s' (HTTP %s)", path, tostring(res and res.StatusCode)))
    end

    return game:HttpGet(BASE_URL .. path)
end

local ModuleCache = {}

local function Import(path)
    if ModuleCache[path] ~= nil then
        return ModuleCache[path]
    end

    local source = FetchFile(path)
    local chunk, compileErr = loadstring(source, "@" .. path)
    if not chunk then
        error(string.format("Syntax error in '%s': %s", path, tostring(compileErr)))
    end

    local result = chunk(Import)
    ModuleCache[path] = result
    return result
end

Import("src/init.lua")
