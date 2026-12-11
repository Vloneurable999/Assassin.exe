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

local function BaseName(path)
    local normalized = path:gsub("\\", "/")
    local name = normalized:match("([^/]+)%.lua$") or normalized:match("([^/]+)$")
    return name and name:lower() or ""
end

local function LoadFolder(folder)
    local results = {}
    for _, path in ipairs(SafeList(folder)) do
        local normalized = path:gsub("\\", "/")
        if normalized:sub(-4) == ".lua" then
            local ok, mod = pcall(Import, normalized)
            if ok and mod ~= nil then
                results[BaseName(normalized)] = {
                    name = BaseName(normalized),
                    path = normalized,
                    module = mod,
                }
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

assert(State, "Failed to auto-load src/core/state.lua")
assert(Unloader, "Failed to auto-load src/core/unload.lua")
assert(WindowSetup, "Failed to auto-load src/ui/window.lua")

if type(Unloader.UnloadExisting) == "function" then
    Unloader.UnloadExisting()
end
if type(Unloader.RegisterCurrent) == "function" then
    Unloader.RegisterCurrent(State)
end

local Window = WindowSetup.Create(State)

-- Load tabs in deterministic order first, then any additional tabs found in src/tabs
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