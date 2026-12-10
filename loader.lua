local USER = "Vloneurable999"
local REPO = "Assassin.exe"
local BRANCH = "main"

local BASE_URL = string.format("https://raw.githubusercontent.com/%s/%s/%s/", USER, REPO, BRANCH)

local ModuleCache = {}

local function Import(path)
    if ModuleCache[path] ~= nil then
        return ModuleCache[path]
    end

    local source = game:HttpGet(BASE_URL .. path)
    local chunk, compileErr = loadstring(source, "@" .. path)
    if not chunk then
        error(string.format("Syntax error in '%s': %s", path, tostring(compileErr)))
    end

    local result = chunk(Import)
    ModuleCache[path] = result
    return result
end

Import("src/init.lua")