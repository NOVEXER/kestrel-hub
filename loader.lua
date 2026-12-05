repeat task.wait() until game:IsLoaded()

local Env = (getgenv and getgenv()) or _G
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local LoadToken = (HttpService and HttpService:GenerateGUID(false)) or tostring(os.clock())
Env.KestrelLoaderToken = LoadToken
Env.KESTREL_LOADED = nil

if type(Env.KestrelSnipeCleanup) == "function" then
	pcall(Env.KestrelSnipeCleanup)
end
if type(Env.KestrelThrowEggCleanup) == "function" then
	pcall(Env.KestrelThrowEggCleanup)
end
if type(Env.KestrelCleanup) == "function" then
	pcall(Env.KestrelCleanup)
end

local function Notify(Title, Text, Duration)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = Title,
			Text = Text,
			Duration = Duration or 6,
		})
	end)
end

local SupportedUniverses = {
	[7326934954] = "99 Nights in the Forest",
	[10776692342] = "Snipe For Animals",
	[10775691788] = "Throw An Egg Into Space",
}

if not SupportedUniverses[game.GameId] then
	local placeName = "Unknown Place"
	pcall(function()
		local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
		if info and info.Name then placeName = info.Name end
	end)
	Notify(
		"Kestrel Hub - Unsupported Game",
		placeName .. " (PlaceId: " .. tostring(game.PlaceId) .. " | Universe: " .. tostring(game.GameId) .. ") is not supported.",
		6
	)
	task.wait(1.2)
	pcall(function()
		LocalPlayer:Kick("Kestrel Hub: Unsupported game â€” " .. placeName .. " (PlaceId: " .. tostring(game.PlaceId) .. ", Universe: " .. tostring(game.GameId) .. "). Check our listings for supported games.")
	end)
	return
end

local FlowAuthURL = "https://flowauth.net/v1/loaders/522c8c25b06ef3d7f263bd7bc27a836b.lua"

local function CopyText(Str)
	if type(setclipboard) == "function" then
		return pcall(setclipboard, Str)
	end
	return false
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
	if Env.KestrelLoaderToken ~= LoadToken then
		return
	end
	if not Source or Source == "" then
		error("Empty server response (check connection or executor HTTP)")
	end

	local Loader, LoadErr = loadstring(Source)
	if not Loader then
		error("Compile error: " .. tostring(LoadErr))
	end

	if Env.KestrelLoaderToken ~= LoadToken then
		return
	end
	Loader()
end)

if not Success and Env.KestrelLoaderToken == LoadToken then
	local Raw = "[Kestrel Hub Loader Error] " .. tostring(Err)
	local Copied = CopyText(Raw)
	warn(Raw)
	Notify(
		"Kestrel Hub - Load Failed",
		(Copied and "Error copied to clipboard:\n" or "") .. tostring(Err),
		8
	)
end
