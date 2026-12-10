local WindowSetup = {}

function WindowSetup.Create(State)
    local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

    local Window = Rayfield:CreateWindow({
        name = State.UI_TITLE,
        subtitle = "Assassin Exploit",
        sidebarLayout = true,
    })

    State.Window = Window
    return Window
end

return WindowSetup
