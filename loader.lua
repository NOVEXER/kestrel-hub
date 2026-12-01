repeat task.wait() until game:IsLoaded()

local Env = (getgenv and getgenv()) or _G
if Env.KESTREL_LOADED then
    warn("[Kestrel Hub] Already loaded or currently loading.")
    return
end
Env.KESTREL_LOADED = true

local FlowAuthURL = "https://flowauth.net/v1/loaders/4164bdcfeaf2279833797daa6cde11ae.lua"

local function Notify(Title, Text, Duration)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = Title,
            Text = Text,
            Duration = Duration or 6
        })
    end)
end

local function CopyUnexpectedError(Error)
    Env.KESTREL_LOADED = false
    local Raw = "[Kestrel Hub Loader Error] " .. tostring(Error)
    local Copied = false

    if type(setclipboard) == "function" then
        Copied = pcall(setclipboard, Raw)
    end

    warn(Raw)
    Notify(
        "Kestrel Hub - Load Failed",
        (Copied and "Error copied to clipboard:\n" or "") .. tostring(Error),
        8
    )
end

local function FetchSource(Url)
    local HttpRequest = request or http_request or (http and http.request) or (syn and syn.request)
    if type(HttpRequest) == "function" then
        local Res = HttpRequest({ Url = Url, Method = "GET" })
        if Res and Res.StatusCode == 200 and Res.Body and Res.Body ~= "" then
            return Res.Body
        end
    end
    return game:HttpGet(Url)
end

local Success, Err = pcall(function()
    local Source = FetchSource(FlowAuthURL)
    if not Source or Source == "" then
        error("Empty server response (check connection or executor HTTP)")
    end

    local Loader, LoadErr = loadstring(Source)
    if not Loader then
        error("Compile error: " .. tostring(LoadErr))
    end

    Loader()
end)

if not Success then
    CopyUnexpectedError(Err)
end
