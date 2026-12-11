local Import = ...

local function SafeList(folder)
    if type(listfiles) ~= "function" then
        return {}
    end
    local ok, files = pcall(listfiles, folder)
    if ok and type(files) == "table" then
        return files
    end
    return {}
end

local function NormalizePath(path)
    return path:gsub("\\", "/"):gsub("^%./", "")
end

local function BaseName(path)
    local normalized = NormalizePath(path)
    local name = normalized:match("([^/]+)%.lua$") or normalized:match("([^/]+)$")
    return name and name:lower() or ""
end

local function LoadFolder(folder)
    local results = {}
    local candidates = {
        folder,
        "./" .. folder,
        folder:gsub("^src/", ""),
        "./" .. folder:gsub("^src/", ""),
    }

    for _, dirPath in ipairs(candidates) do
        local entries = SafeList(dirPath)
        for _, rawPath in ipairs(entries) do
            local normalized = NormalizePath(rawPath)
            if normalized:sub(-4) == ".lua" then
                local ok, mod = pcall(Import, normalized)
                if not ok or mod == nil then
                    ok, mod = pcall(Import, dirPath .. "/" .. normalized:match("([^/]+)$"))
                end
                if ok and mod ~= nil then
                    local key = BaseName(normalized)
                    results[key] = {
                        name = key,
                        path = normalized,
                        module = mod,
                    }
                end
            end
        end
    end

    return results
end

local Core = LoadFolder("src/core")
local UI = LoadFolder("src/ui")
local Tabs = LoadFolder("src/tabs")

local State = Core.state and Core.state.module
local Unloader = Core.unload and Core.unload.module
local WindowSetup = UI.window and UI.window.module

assert(State, "Failed to auto-load state.lua (check src/core/state.lua path and return value)")
assert(Unloader, "Failed to auto-load unload.lua (check src/core/unload.lua path and return value)")
assert(WindowSetup, "Failed to auto-load window.lua (check src/ui/window.lua path and return value)")

if type(Unloader.UnloadExisting) == "function" then
    Unloader.UnloadExisting()
end
if type(Unloader.RegisterCurrent) == "function" then
    Unloader.RegisterCurrent(State)
end

local Window = WindowSetup.Create(State)

local OrderedTabs = { "home", "performance" }
local LoadedTabNames = {}

for _, tabKey in ipairs(OrderedTabs) do
    local entry = Tabs[tabKey]
    if entry and type(entry.module) == "table" and type(entry.module.Init) == "function" then
        entry.module.Init(Window, State, Unloader)
        LoadedTabNames[tabKey] = true
    end
end

local ExtraTabs = {}
for tabKey, entry in pairs(Tabs) do
    if not LoadedTabNames[tabKey] and type(entry.module) == "table" and type(entry.module.Init) == "function" then
        table.insert(ExtraTabs, entry)
    end
end
table.sort(ExtraTabs, function(a, b)
    return a.name < b.name
end)

for _, entry in ipairs(ExtraTabs) do
    entry.module.Init(Window, State, Unloader)
end