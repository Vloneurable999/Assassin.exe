local USER = "Vloneurable999"
local REPO = "Assassin.exe"
local BRANCH = "main"

local BASE_URL = string.format("https://raw.githubusercontent.com/%s/%s/%s/", USER, REPO, BRANCH)

local function FetchFile(path)
    local url = BASE_URL .. path
    local req = request or http_request or (syn and syn.request)
    if type(req) == "function" then
        local ok, res = pcall(req, {
            Url = url,
            Method = "GET",
        })
        if ok and type(res) == "table" then
            if res.StatusCode == 200 and type(res.Body) == "string" then
                return res.Body
            end
            error(string.format("Failed to fetch '%s' from %s (HTTP %s)", path, url, tostring(res.StatusCode)))
        end
    end

    local okGet, body = pcall(game.HttpGet, game, url)
    if okGet and type(body) == "string" then
        return body
    end

    error(string.format("Failed to fetch '%s' from %s (%s)", path, url, tostring(body)))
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