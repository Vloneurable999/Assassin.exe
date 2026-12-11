local WindowSetup = {}

function WindowSetup.Create(State)
    local url = "https://sirius.menu/gen2"
    local source
    local req = request or http_request or (syn and syn.request)

    if type(req) == "function" then
        local ok, response = pcall(req, {
            Url = url,
            Method = "GET",
        })
        if ok and type(response) == "table"
            and response.StatusCode == 200
            and type(response.Body) == "string" then
            source = response.Body
        end
    end

    if not source and type(game) == "table" and type(game.HttpGet) == "function" then
        local okHttp, response = pcall(game.HttpGet, game, url)
        if okHttp and type(response) == "string" then
            source = response
        end
    end

    assert(type(source) == "string", "Failed to download Rayfield")

    local okLoad, Rayfield = pcall(loadstring, source)
    assert(okLoad and type(Rayfield) == "function", "Failed to compile Rayfield")

    local okRun, RayfieldLibrary = pcall(Rayfield)
    assert(okRun and type(RayfieldLibrary) == "table", "Failed to initialize Rayfield")

    local Window = RayfieldLibrary:CreateWindow({
        name = State.UI_TITLE,
        subtitle = "Assassin Exploit",
        sidebarLayout = true,
    })

    State.Window = Window
    return Window
end

return WindowSetup
