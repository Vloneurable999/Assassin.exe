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
    return tostring(path):gsub("\\", "/"):gsub("^%./", "")
end

local function BaseName(path)
    local normalized = NormalizePath(path)
    local name = normalized:match("([^/]+)%.lua$") or normalized:match("([^/]+)$")
    return name and name:lower() or ""
end

local function TryImport(path)
    local ok, mod = pcall(Import, path)
    if ok and mod ~= nil then
        return true, mod, nil
    end
    if not ok then
        return false, nil, tostring(mod)
    end
    return false, nil, "returned nil"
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
                local ok, mod, err = TryImport(normalized)
                if not ok then
                    local fileOnly = normalized:match("([^/]+)$") or normalized
                    ok, mod, err = TryImport(dirPath .. "/" .. fileOnly)
                end
                if ok and mod ~= nil then
                    local key = BaseName(normalized)
                    results[key] = {
                        name = key,
                        path = normalized,
                        module = mod,
                    }
                else
                    warn(string.format("[AutoLoad] Failed %s (%s)", normalized, tostring(err)))
                end
            end
        end
    end

    return results
end

local function ResolveModule(folderTable, key, directCandidates)
    if folderTable[key] and folderTable[key].module ~= nil then
        return folderTable[key].module
    end
    for _, path in ipairs(directCandidates) do
        local ok, mod, err = TryImport(path)
        if ok and mod ~= nil then
            return mod
        end
        warn(string.format("[AutoLoad] Direct import failed for %s (%s)", path, tostring(err)))
    end
    return nil
end

local Core = LoadFolder("src/core")
local UI = LoadFolder("src/ui")
local Tabs = LoadFolder("src/tabs")

local State = ResolveModule(Core, "state", { "src/core/state.lua", "core/state.lua" })
local Unloader = ResolveModule(Core, "unload", { "src/core/unload.lua", "core/unload.lua" })
local WindowSetup = ResolveModule(UI, "window", { "src/ui/window.lua", "ui/window.lua" })

assert(State, "Failed to load state.lua (check [AutoLoad] warnings above)")
assert(Unloader, "Failed to load unload.lua (check [AutoLoad] warnings above)")
assert(WindowSetup, "Failed to load window.lua (check [AutoLoad] warnings above)")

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