local Import = ...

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

local function ResolveModule(key, directCandidates)
    for _, path in ipairs(directCandidates) do
        local ok, mod, err = TryImport(path)
        if ok and mod ~= nil then
            return mod
        end
        warn(string.format("[AutoLoad] Direct import failed for %s (%s)", path, tostring(err)))
    end
    return nil
end

local State = ResolveModule("state", { "src/core/state.lua", "core/state.lua" })
local Unloader = ResolveModule("unload", { "src/core/unload.lua", "core/unload.lua" })
local WindowSetup = ResolveModule("window", { "src/ui/window.lua", "ui/window.lua" })
local HomeTab = ResolveModule("home", { "src/tabs/home.lua", "tabs/home.lua" })
local PerformanceTab = ResolveModule("performance", { "src/tabs/performance.lua", "tabs/performance.lua" })
local AutoFarmTab = ResolveModule("autofarm", { "src/tabs/autofarm.lua", "tabs/autofarm.lua" })
local ServerHopTab = ResolveModule("serverhop", { "src/tabs/serverhop.lua", "tabs/serverhop.lua" })

assert(State, "Failed to load state.lua (check [AutoLoad] warnings above)")
assert(Unloader, "Failed to load unload.lua (check [AutoLoad] warnings above)")
assert(WindowSetup, "Failed to load window.lua (check [AutoLoad] warnings above)")
assert(HomeTab, "Failed to load home.lua (check [AutoLoad] warnings above)")
assert(PerformanceTab, "Failed to load performance.lua (check [AutoLoad] warnings above)")
assert(AutoFarmTab, "Failed to load autofarm.lua (check [AutoLoad] warnings above)")
assert(ServerHopTab, "Failed to load serverhop.lua (check [AutoLoad] warnings above)")

if type(Unloader.UnloadExisting) == "function" then
    Unloader.UnloadExisting()
end
if type(Unloader.RegisterCurrent) == "function" then
    Unloader.RegisterCurrent(State)
end

local Window = WindowSetup.Create(State)

HomeTab.Init(Window, State, Unloader)
PerformanceTab.Init(Window, State, Unloader)
AutoFarmTab.Init(Window, State, Unloader)
ServerHopTab.Init(Window, State, Unloader)