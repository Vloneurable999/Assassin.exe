local Import = ...

local State = Import("src/core/state.lua")
local Unloader = Import("src/core/unload.lua")
local WindowSetup = Import("src/ui/window.lua")
local HomeTab = Import("src/tabs/home.lua")
local PerformanceTab = Import("src/tabs/performance.lua")

-- Unload any previous instance before initializing
Unloader.UnloadExisting()
Unloader.RegisterCurrent(State)

local Window = WindowSetup.Create(State)
HomeTab.Init(Window, State)
PerformanceTab.Init(Window, State, Unloader)
