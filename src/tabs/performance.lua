local PerformanceTab = {}

function PerformanceTab.Init(Window, State, Unloader)
    local Tab = Window:CreateTab({ name = "Performance", icon = 93364949241311 })

    Tab:CreateButton({
        name = "Disable Effects",
        
        callback = function()
            if State.Unloaded then
                return
            end

            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ParticleEmitter")
                    or obj:IsA("Trail")
                    or obj:IsA("Beam")
                    or obj:IsA("Fire")
                    or obj:IsA("Smoke")
                    or obj:IsA("Sparkles") then
                    obj.Enabled = false
                end
            end

            Window:Notify({ title = "Disable Effects", content = "Disabled workspace effects." })
        end,
    })

    Tab:CreateButton({
        name = "Unload UI",
       
        callback = function()
            if State.Unload then
                State.Unload()
            end
        end,
    })
end

return PerformanceTab
