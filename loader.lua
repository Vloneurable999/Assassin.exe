local USER = "Vloneurable999"
local REPO = "Assassin.exe"
local BRANCH = "main"

local BASE_URL = string.format("https://raw.githubusercontent.com/%s/%s/%s/", USER, REPO, BRANCH)

local function FetchFile(path)
    local cleanPath = tostring(path):gsub("^%./", "")
    local url = BASE_URL .. cleanPath
    local req = request or http_request or (syn and syn.request)
    local requestError

    if type(req) == "function" then
        local ok, res = pcall(req, {
            Url = url,
            Method = "GET",
        })
        if ok and type(res) == "table" then
            if res.StatusCode == 200 and type(res.Body) == "string" then
                return res.Body
            end
            requestError = string.format("HTTP %s", tostring(res.StatusCode or "unknown"))
        elseif not ok then
            requestError = tostring(res)
        end
    end

    if type(game) == "table" and type(game.HttpGet) == "function" then
        local okGet, body = pcall(game.HttpGet, game, url)
        if okGet and type(body) == "string" then
            return body
        elseif not okGet then
            requestError = requestError and (requestError .. "; " .. tostring(body)) or tostring(body)
        end
    end

    error(string.format(
        "Failed to fetch '%s' from %s (%s)",
        cleanPath,
        url,
        requestError or "no supported HTTP method"
    ))
end

local ModuleCache = {}

local function Import(path)
    local cleanPath = tostring(path):gsub("^%./", "")
    if ModuleCache[cleanPath] ~= nil then
        return ModuleCache[cleanPath]
    end

    local source = FetchFile(cleanPath)
    local chunk, compileErr = loadstring(source, "@" .. cleanPath)
    if not chunk then
        error(string.format("Syntax error in '%s': %s", cleanPath, tostring(compileErr)))
    end

    local result = chunk(Import)
    ModuleCache[cleanPath] = result
    return result
end

Import("src/init.lua")