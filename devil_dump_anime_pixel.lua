-- Null Core Anime Pixel Legends MAIN release runtime-anime-pixel-legends-20261209-2
-- boot.luau | Luau (executor) | start-up gate so auto execute is safe | Anime Pixel Legends v1
do
	local env = (type(getgenv) == "function" and getgenv()) or _G
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local token = {}
	env.NC_APL_BOOT = token
	local waited = false
	local function await(seconds, check)
		local deadline = os.clock() + seconds
		while not check() do
			if os.clock() > deadline then
				return false
			end
			waited = true
			task.wait(0.25)
		end
		return true
	end
	await(120, function()
		local ok, loaded = pcall(function()
			return game:IsLoaded()
		end)
		return not ok or loaded ~= false
	end)
	await(60, function()
		return Players.LocalPlayer ~= nil
	end)
	-- Auto execute also fires in other games: leave quietly unless this game's folders are here.
	-- Folder names: dump 2026-12-07 (Shared.Defs, Client.UI, Remotes).
	local here = await(game.PlaceId == 127888232241302 and 90 or 15, function()
		local shared = ReplicatedStorage:FindFirstChild("Shared")
		local client = ReplicatedStorage:FindFirstChild("Client")
		return shared ~= nil and shared:FindFirstChild("Defs") ~= nil and client ~= nil and client:FindFirstChild("UI") ~= nil
			and ReplicatedStorage:FindFirstChild("Remotes") ~= nil
	end)
	if not here then
		return nil
	end
	-- The game's own client scripts must have run before their modules are patched.
	await(60, function()
		local gui = Players.LocalPlayer:FindFirstChild("PlayerGui")
		return gui ~= nil and gui:FindFirstChild("RollBrawl") ~= nil
	end)
	if waited then
		task.wait(4) -- let the game's own client finish starting
	end
	-- A newer execution (auto execute plus rejoin reload) takes over.
	if env.NC_APL_BOOT ~= token then
		return nil
	end
end
local Renderer = (function()
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Library = {}
Library.__index = Library

local COLORS = {
    Panel = Color3.fromRGB(9, 9, 9),
    Surface = Color3.fromRGB(13, 13, 13),
    Icon = Color3.fromRGB(209, 209, 209),
    Discord = Color3.fromRGB(88, 101, 242),
    White = Color3.fromRGB(255, 255, 255),
    Danger = Color3.fromRGB(237, 66, 69),
    Title = Color3.fromRGB(221, 221, 221),
}

local LOGO_URL = "https://devil-hub.dev/null-core.png"
local LOGO_FILE = "NullCore_Logo_20261130.png"
local LOGO_VERSION = "null-core-20261130"
local LOGO_BYTES = 221166
local LOGO_MAGIC = "\137PNG\r\n\26\n"
local logoFetching = false
local logoListeners = {}

local function isUsableLocalAsset(value)
    return type(value) == "string" and value ~= "" and not value:match("^https?://")
end

local function isValidLogoBytes(bytes)
    return type(bytes) == "string" and #bytes == LOGO_BYTES and bytes:sub(1, 8) == LOGO_MAGIC
end

local function fetchLogoBytes(env)
    local okGet, res = pcall(function() return game:HttpGet(LOGO_URL) end)
    if okGet and isValidLogoBytes(res) then return res end
    local reqFn = (type(env) == "table" and (env.request or env.http_request or env.httprequest))
        or request or http_request or httprequest
    if not reqFn and type(env) == "table" then
        for _, ns in ipairs({ "http", "syn", "fluxus" }) do
            local tbl = env[ns]
            if type(tbl) == "table" and type(tbl.request) == "function" then reqFn = tbl.request break end
        end
    end
    if type(reqFn) == "function" then
        local okReq, resp = pcall(reqFn, { Url = LOGO_URL, Method = "GET" })
        if okReq and type(resp) == "table" then
            local body = resp.Body or resp.body or resp.ResponseBody
            if isValidLogoBytes(body) then return body end
        end
    end
    return nil
end

local function resolveLogoSync(env)
    env = env or ((type(getgenv) == "function" and getgenv()) or _G)
    if type(env) == "table" and env.NullCoreLogoVersion == LOGO_VERSION and isUsableLocalAsset(env.NullCoreLogoAsset) then
        return env.NullCoreLogoAsset
    end
    local ok, asset = pcall(function()
        local reader = (type(env) == "table" and env.readfile) or readfile
        local checker = (type(env) == "table" and env.isfile) or isfile
        local custom = (type(env) == "table" and (env.getcustomasset or env.getsynasset or env.get_custom_asset))
            or getcustomasset or getsynasset or get_custom_asset
        assert(type(reader) == "function" and type(custom) == "function", "Local asset API unavailable")
        if type(checker) == "function" then
            local okEx, exists = pcall(checker, LOGO_FILE)
            assert(okEx and exists, "Cached logo missing")
        end
        local bytes = reader(LOGO_FILE)
        assert(isValidLogoBytes(bytes), "Cached logo invalid")
        local value = custom(LOGO_FILE)
        assert(isUsableLocalAsset(value), "Invalid custom asset")
        return value
    end)
    if ok and isUsableLocalAsset(asset) then
        if type(env) == "table" then
            env.NullCoreLogoAsset = asset
            env.NullCoreLogoVersion = LOGO_VERSION
        end
        return asset
    end
    return ""
end

local function ensureLogoAsync(env)
    env = env or ((type(getgenv) == "function" and getgenv()) or _G)
    local cached = resolveLogoSync(env)
    if cached ~= "" then return cached end
    if logoFetching then return "" end
    logoFetching = true
    task.spawn(function()
        local ok, asset = pcall(function()
            local writer = (type(env) == "table" and env.writefile) or writefile
            local custom = (type(env) == "table" and (env.getcustomasset or env.getsynasset or env.get_custom_asset))
                or getcustomasset or getsynasset or get_custom_asset
            assert(type(writer) == "function" and type(custom) == "function", "Asset writer unavailable")
            local bytes = fetchLogoBytes(env)
            assert(isValidLogoBytes(bytes), "Invalid Null Core HUB logo")
            writer(LOGO_FILE, bytes)
            local value = custom(LOGO_FILE)
            assert(isUsableLocalAsset(value), "Invalid local asset")
            return value
        end)
        logoFetching = false
        if ok and isUsableLocalAsset(asset) then
            if type(env) == "table" then
                env.NullCoreLogoAsset = asset
                env.NullCoreLogoVersion = LOGO_VERSION
            end
            for _, cb in ipairs(logoListeners) do
                pcall(cb, asset)
            end
        end
    end)
    return ""
end

local function applyLogoToTarget(imageLabel, fallbackLabel)
    local function update(asset)
        if not imageLabel or not imageLabel.Parent then return end
        local valid = isUsableLocalAsset(asset)
        imageLabel.Image = valid and asset or ""
        if fallbackLabel and fallbackLabel.Parent then
            fallbackLabel.Visible = not valid
        end
    end
    local current = resolveLogoSync()
    update(current)
    if current == "" then
        table.insert(logoListeners, update)
        ensureLogoAsync()
    end
end


local function make(className, properties, parent)
    local ok, instance = pcall(Instance.new, className)
    local shadowFallback = not ok and className == "UIShadow"
    local blurFallback = not ok and className == "UIBlur"
    if shadowFallback then
        instance = Instance.new("UIStroke")
        instance.Thickness = 1
    elseif blurFallback then
        instance = Instance.new("UIStroke")
        instance.Thickness = 0
        instance.Enabled = false
    elseif not ok then
        error(instance)
    end
    for property, value in pairs(properties) do
        local allow = true
        if shadowFallback or blurFallback then
            allow = property == "Name" or property == "Color" or property == "Transparency" or (shadowFallback and property == "Enabled")
        end
        if allow then
            if className == "UIShadow" and not shadowFallback and property == "Mode" and type(value) == "string" then
                value = Enum.ApplyShadowMode[value]
            elseif className == "UIBlur" and not blurFallback and property == "Strength" and type(value) == "string" then
                value = Enum.UIBlurStrength[value]
            end
            instance[property] = value
        end
    end
    instance.Parent = parent
    return instance
end

local function tween(instance, duration, style, direction, goals)
    local animation = TweenService:Create(
        instance,
        TweenInfo.new(duration, style, direction),
        goals
    )
    animation:Play()
    return animation
end

function Library.new(config)
    config = type(config) == "table" and config or {}
    local self = setmetatable({}, Library)
    self._connections = {}
    self._destroyed = false
    self.Notifications = {}
    self._notificationId = 0

    local guiParent = nil
    if type(gethui) == "function" then
        local okHui, hui = pcall(gethui)
        if okHui and hui then guiParent = hui end
    end
    if not guiParent then
        guiParent = Players.LocalPlayer:WaitForChild("PlayerGui")
    end

    for _, prevName in ipairs({ "NullCoreR1n", "NullCoreCrusadersR1n", "LowyxProjectUI", "NullCoreFloat" }) do
        local previous = guiParent:FindFirstChild(prevName)
        if previous then previous:Destroy() end
    end

    local screenGui = make("ScreenGui", {
        Name = "LowyxProjectUI",
        DisplayOrder = 1000,
        IgnoreGuiInset = false,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    screenGui:SetAttribute("DevilCustomUI", true)
    screenGui:SetAttribute("NullCoreRenderer", "R1n")
    screenGui.Parent = guiParent

    local panel = make("Frame", {
        Name = "Window",
        Active = true,
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Position = UDim2.new(0.5, 0, 0.5, 20),
        Size = UDim2.fromOffset(782, 511),
    }, screenGui)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, panel)

    make("UIShadow", {
        Name = "UIShadow",
        BlurRadius = UDim.new(0, 20),
        Color = Color3.new(0, 0, 0),
        Enabled = true,
        Inset = false,
        Mode = "Shape",
        Offset = UDim2.fromOffset(0, 0),
        ShowBehindParent = true,
        Spread = UDim2.fromOffset(0, 0),
        Transparency = 0.5,
        ZIndex = -1,
    }, panel)

    -- The pill lives in its own ScreenGui with a very high DisplayOrder, so it is always drawn above the
    -- window and any other interface regardless of their layering.
    local pillGui = make("ScreenGui", {
        Name = "NullCoreFloat",
        DisplayOrder = 1000000,
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    pillGui.Parent = guiParent
    local floatingButton = make("TextButton", {
        Name = "FloatingToggle",
        Active = true,
        AnchorPoint = Vector2.new(0.5, 0),
        AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(10, 10, 10),
        BorderSizePixel = 0,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Bold,
            Enum.FontStyle.Normal
        ),
        Position = config.FloatingPosition or UDim2.new(0.5, 0, 0, 4),
        Size = UDim2.fromOffset(270, 32),
        Visible = false,
        Text = "",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 14,
        ZIndex = 100,
    }, pillGui)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, floatingButton)
    local ncFloatingStroke = make("UIStroke", {
        Name = "NCFloatingStroke",
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(70, 210, 245),
        Thickness = 1.2,
        Transparency = 0.35,
    }, floatingButton)
    local ncLogo = make("ImageLabel", {
        Name = "NCFloatingLogo",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0),
        Position = UDim2.fromOffset(8, 5),
        Size = UDim2.fromOffset(22, 22),
        ScaleType = Enum.ScaleType.Fit,
        Image = "",
        ZIndex = 101,
    }, floatingButton)
    local ncFloatingFallback = make("TextLabel", {
        Name = "NCFloatingLogoFallback",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 5),
        Size = UDim2.fromOffset(22, 22),
        Font = Enum.Font.GothamBold,
        Text = "NC",
        TextColor3 = Color3.fromRGB(104, 210, 255),
        TextSize = 11,
        Visible = true,
        ZIndex = 102,
    }, floatingButton)
    applyLogoToTarget(ncLogo, ncFloatingFallback)
    -- Pill content, left to right: logo, status line, blue dot, FPS / ping.
    make("TextLabel", {
        Name = "NCPillStatus",
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Position = UDim2.fromOffset(38, 0),
        Size = UDim2.fromOffset(112, 32),
        Text = "Runtime 00:00",
        TextColor3 = Color3.fromRGB(235, 240, 248),
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
    }, floatingButton)
    local pillDot = make("Frame", {
        Name = "NCPillDot",
        BackgroundColor3 = Color3.fromRGB(56, 170, 255),
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(156, 12),
        Size = UDim2.fromOffset(8, 8),
        ZIndex = 102,
    }, floatingButton)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, pillDot)
    make("TextLabel", {
        Name = "NCPillStats",
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Position = UDim2.fromOffset(172, 0),
        Size = UDim2.fromOffset(92, 32),
        Text = "-- FPS · --ms",
        TextColor3 = Color3.fromRGB(160, 175, 195),
        TextSize = 11,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
    }, floatingButton)
    -- Collapse tab: hangs off the right edge, outside the pill, so it follows the edge while the pill resizes.
    -- Drawn from two bars like the Studio chevron: "<" while the pill is open, ">" once it is collapsed.
    local pillChevron = make("TextButton", {
        Name = "NCPillChevron",
        Active = true,
        AnchorPoint = Vector2.new(0, 0.5),
        AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(10, 10, 10),
        BorderSizePixel = 0,
        Position = UDim2.new(1, 5, 0.5, 0),
        Size = UDim2.fromOffset(22, 32),
        Text = "",
        ZIndex = 101,
    }, floatingButton)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, pillChevron)
    make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(70, 210, 245),
        Thickness = 1.2,
        Transparency = 0.35,
    }, pillChevron)
    for _, bar in ipairs({
        {Name = "NCChevronTop", Rotation = -45, Position = UDim2.fromOffset(10.83, 13.17)},
        {Name = "NCChevronBottom", Rotation = 45, Position = UDim2.fromOffset(10.83, 18.83)},
    }) do
        make("Frame", {
            Name = bar.Name,
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Color3.fromRGB(220, 225, 235),
            BorderSizePixel = 0,
            Position = bar.Position,
            Rotation = bar.Rotation,
            Size = UDim2.fromOffset(8, 2),
            ZIndex = 102,
        }, pillChevron)
    end
    make("UIShadow", {
        Name = "UIShadow",
        BlurRadius = UDim.new(0, 12),
        Color = Color3.new(0, 0, 0),
        Enabled = true,
        Inset = false,
        Mode = "Shape",
        Offset = UDim2.fromOffset(0, 2),
        ShowBehindParent = true,
        Spread = UDim2.fromOffset(0, 0),
        Transparency = 0.55,
        ZIndex = -1,
    }, floatingButton)

    local sidebar = make("Frame", {
        Name = "Sidebar",
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(159, 511),
        ZIndex = 1,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, sidebar)

    local content = make("Frame", {
        Name = "Content",
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Position = UDim2.fromOffset(159, 38),
        Size = UDim2.fromOffset(623, 473),
        ZIndex = 1,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, content)

    local topbar = make("Frame", {
        Name = "Topbar",
        Active = true,
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(782, 38),
        ZIndex = 2,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, topbar)

    local searchContainer = make("Frame", {
        Name = "SearchContainer",
        BackgroundColor3 = Color3.fromRGB(26, 26, 26),
        BackgroundTransparency = 0.68,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Position = UDim2.fromOffset(8, 46),
        Size = UDim2.fromOffset(143, 28),
        ZIndex = 3,
    }, topbar)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, searchContainer)

    local searchBar = make("TextBox", {
        Name = "Search",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        ),
        MultiLine = false,
        PlaceholderColor3 = Color3.fromRGB(110, 110, 110),
        PlaceholderText = tostring(config.SearchPlaceholder or "Search"),
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(143, 28),
        Text = "",
        TextColor3 = Color3.fromRGB(205, 205, 205),
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.None,
        TextWrapped = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, searchContainer)
    make("UIPadding", {
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 8),
    }, searchBar)

    -- Profile card: pinned to the bottom of the sidebar, below the scrollable tab list. Shows the player's
    -- avatar with an online dot, their username, the host executor (identifyexecutor is the standard UNC
    -- function; absence just shows "Unknown Executor") and, when a map reports one, the Free/Premium tier.
    local profileCard = make("Frame", {
        Name = "ProfileCard",
        BackgroundColor3 = Color3.fromRGB(26, 26, 26),
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 441),
        Size = UDim2.fromOffset(143, 66),
        ZIndex = 3,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 10)}, profileCard)
    make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(48, 48, 56),
        Thickness = 1,
        Transparency = 0.55,
    }, profileCard)

    local profileAvatar = make("ImageLabel", {
        Name = "Avatar",
        BackgroundColor3 = Color3.fromRGB(18, 18, 20),
        BorderSizePixel = 0,
        Image = "",
        Position = UDim2.fromOffset(8, 13),
        ScaleType = Enum.ScaleType.Crop,
        Size = UDim2.fromOffset(40, 40),
        ZIndex = 4,
    }, profileCard)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, profileAvatar)
    task.spawn(function()
        local localPlayer = Players.LocalPlayer
        if not localPlayer then return end
        local ok, content = pcall(Players.GetUserThumbnailAsync, Players, localPlayer.UserId,
            Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        if ok and profileAvatar.Parent then
            profileAvatar.Image = content
        end
    end)

    -- Online dot on the avatar's bottom-right corner; the stroke is the card color so it reads as cut out.
    local profileOnlineDot = make("Frame", {
        Name = "OnlineDot",
        BackgroundColor3 = Color3.fromRGB(35, 209, 96),
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(38, 43),
        Size = UDim2.fromOffset(12, 12),
        ZIndex = 6,
    }, profileCard)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, profileOnlineDot)
    make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(20, 20, 20),
        Thickness = 2,
    }, profileOnlineDot)

    local profileUserName = make("TextLabel", {
        Name = "UserName",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(54, 9),
        Size = UDim2.fromOffset(70, 16),
        Text = (function()
            local localPlayer = Players.LocalPlayer
            return localPlayer and localPlayer.Name or "Player"
        end)(),
        TextColor3 = COLORS.Title,
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, profileCard)

    local profileExecutorName = make("TextLabel", {
        Name = "ExecutorName",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(54, 26),
        Size = UDim2.fromOffset(70, 14),
        Text = (function()
            local ok, name = pcall(function()
                local fn = identifyexecutor or identify_executor
                return fn and fn() or nil
            end)
            return (ok and type(name) == "string" and name ~= "") and name or "Unknown Executor"
        end)(),
        TextColor3 = Color3.fromRGB(145, 145, 145),
        TextSize = 11,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, profileCard)

    -- Free/Premium tier line under the executor. Hidden until a map reports a tier.
    local profileTier = make("Frame", {
        Name = "ProfileTier",
        BackgroundColor3 = Color3.fromRGB(111, 213, 255),
        BackgroundTransparency = 0.9,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(54, 44),
        Size = UDim2.fromOffset(58, 16),
        Visible = false,
        ZIndex = 4,
    }, profileCard)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, profileTier)
    local profileTierIcon = make("ImageLabel", {
        Name = "TierIcon",
        BackgroundTransparency = 1,
        Image = "",
        Position = UDim2.fromOffset(5, 2),
        Size = UDim2.fromOffset(12, 12),
        ZIndex = 5,
    }, profileTier)
    local profileTierLabel = make("TextLabel", {
        Name = "TierText",
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Position = UDim2.fromOffset(21, 0),
        Size = UDim2.new(1, -25, 1, 0),
        Text = "",
        TextColor3 = Color3.fromRGB(111, 213, 255),
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
    }, profileTier)
    -- tier -> {color, pill width, icon}. Same colors and icons the ACX header badge used.
    local PROFILE_TIERS = {
        FREE = {Color3.fromRGB(111, 213, 255), 58, "rbxassetid://112013913867836"},
        PREMIUM = {Color3.fromRGB(255, 210, 100), 84, "rbxassetid://105103561540296"},
        VERIFYING = {Color3.fromRGB(160, 170, 185), 76, ""},
    }
    local function setProfileTier(tier)
        local style = PROFILE_TIERS[tier]
        if not style then
            profileTier.Visible = false
            return
        end
        local hasIcon = style[3] ~= ""
        profileTier.BackgroundColor3 = style[1]
        profileTier.Size = UDim2.fromOffset(style[2], 16)
        profileTierIcon.Image = style[3]
        profileTierIcon.ImageColor3 = style[1]
        profileTierIcon.Visible = hasIcon
        profileTierLabel.Text = tier
        profileTierLabel.TextColor3 = style[1]
        profileTierLabel.Position = UDim2.fromOffset(hasIcon and 21 or 7, 0)
        profileTierLabel.Size = UDim2.new(1, hasIcon and -25 or -11, 1, 0)
        profileTier.Visible = true
    end
    -- ACX mounts its tier as a header badge (a Frame named NullCoreAccessBadge carrying a KeyTier attribute).
    -- Adopt it into the card and hide the header copy so the tier shows in exactly one place.
    local function adoptAccessBadge(node)
        if node.Name ~= "NullCoreAccessBadge" then return end
        setProfileTier(node:GetAttribute("KeyTier"))
        node.Visible = false
    end
    table.insert(self._connections, topbar.DescendantAdded:Connect(adoptAccessBadge))
    for _, node in ipairs(topbar:GetDescendants()) do
        adoptAccessBadge(node)
    end

    local profileStudioButton = make("TextButton", {
        Name = "StudioButton",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(113, 8),
        Size = UDim2.fromOffset(28, 40),
        Text = "",
        ZIndex = 5,
    }, profileCard)
    -- Chevron ">": two 9x2 bars, each centered so its near end meets the shared vertex at (22, 20)
    -- (button-local), opposite ends fanning up-left/down-left. Rotation pivots on each bar's own
    -- center (Roblox GuiObject rotation always pivots on center, not AnchorPoint) -- do not collapse
    -- these back onto one shared Position or the two bars will cross into an X again.
    make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(150, 158, 171),
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(18.818, 16.818),
        Rotation = 45,
        Size = UDim2.fromOffset(9, 2),
        ZIndex = 6,
    }, profileStudioButton)
    make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(150, 158, 171),
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(18.818, 23.182),
        Rotation = -45,
        Size = UDim2.fromOffset(9, 2),
        ZIndex = 6,
    }, profileStudioButton)
    self._connections = self._connections or {}
    table.insert(self._connections, profileStudioButton.Activated:Connect(function()
        for _, tabComponent in ipairs(self.Tabs or {}) do
            if tabComponent.Title == "Studio" then
                self:SelectTab(tabComponent)
                break
            end
        end
    end))


    local tabList = make("ScrollingFrame", {
        Name = "TabList",
        Active = true,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.fromOffset(0, 0),
        ClipsDescendants = true,
        Position = UDim2.fromOffset(0, 78),
        ScrollBarImageColor3 = Color3.fromRGB(85, 85, 85),
        ScrollBarThickness = 2,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Size = UDim2.fromOffset(159, 355),
        ZIndex = 3,
    }, panel)

    local selectionBox = make("Frame", {
        Name = "TabSelection",
        BackgroundColor3 = Color3.fromRGB(26, 26, 26),
        BackgroundTransparency = 0.68,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 4),
        Size = UDim2.fromOffset(143, 32),
        Visible = false,
        ZIndex = 3,
    }, tabList)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, selectionBox)

    local headerLogo = make("ImageLabel", {
        Name = "NCHeaderLogo",
        BackgroundTransparency = 1,
        Image = "",
        Position = UDim2.fromOffset(12, 7),
        ScaleType = Enum.ScaleType.Fit,
        Size = UDim2.fromOffset(24, 24),
        ZIndex = 5,
    }, topbar)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, headerLogo)
    local headerFallback = make("TextLabel", {
        Name = "NCHeaderLogoFallback",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.GothamBold,
        Text = "NC",
        TextColor3 = Color3.fromRGB(104, 210, 255),
        TextSize = 11,
        Visible = true,
        ZIndex = 6,
    }, headerLogo)
    applyLogoToTarget(headerLogo, headerFallback)

    local title = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(44, 7),
        Size = UDim2.fromOffset(490, 24),
        Text = tostring(config.Title or "NC HUB"),
        TextColor3 = COLORS.Title,
        TextSize = 18,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    }, topbar)

    -- macOS-style window controls, top right: red closes (the old trash action), yellow minimizes to the
    -- floating button, green copies the Discord invite (the old Discord action). Each control is a 28x34
    -- transparent hit area around a 18px dot so touch stays easy to hit. icons.Trash / icons.Discord keep
    -- their old keys: the Activated handlers further down still bind to them.
    local icons = {}
    local trafficGlyphs = {}
    local trafficHovered = 0
    local function showTrafficGlyphs(visible)
        for _, glyph in ipairs(trafficGlyphs) do
            glyph.Visible = visible
        end
    end
    local TRAFFIC_LIGHTS = {
        {Name = "Trash", Color = Color3.fromRGB(255, 95, 87), Glyph = "close"},
        {Name = "Minimize", Color = Color3.fromRGB(254, 188, 46), Glyph = "minimize"},
        {Name = "Discord", Color = Color3.fromRGB(40, 200, 64)},
    }
    for index, spec in ipairs(TRAFFIC_LIGHTS) do
        local button = make("TextButton", {
            Name = spec.Name,
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(1, -90 + (index - 1) * 28, 0.5, -17),
            Size = UDim2.fromOffset(28, 34),
            Text = "",
            ZIndex = 3,
        }, topbar)
        local dot = make("Frame", {
            Name = "Dot",
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = spec.Color,
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 4,
        }, button)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
        make("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = Color3.fromRGB(0, 0, 0),
            Thickness = 1,
            Transparency = 0.8,
        }, dot)
        local function glyphBar(width, rotation)
            local bar = make("Frame", {
                Name = "Glyph",
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = Color3.fromRGB(72, 24, 20),
                BorderSizePixel = 0,
                Position = UDim2.fromScale(0.5, 0.5),
                Rotation = rotation,
                Size = UDim2.fromOffset(width, 2),
                Visible = false,
                ZIndex = 5,
            }, dot)
            table.insert(trafficGlyphs, bar)
        end
        if spec.Glyph == "close" then
            glyphBar(11, 45)
            glyphBar(11, -45)
        elseif spec.Glyph == "minimize" then
            glyphBar(11, 0)
        end
        table.insert(self._connections, button.MouseEnter:Connect(function()
            trafficHovered += 1
            showTrafficGlyphs(true)
        end))
        table.insert(self._connections, button.MouseLeave:Connect(function()
            trafficHovered = math.max(0, trafficHovered - 1)
            if trafficHovered == 0 then
                showTrafficGlyphs(false)
            end
        end))
        icons[spec.Name] = button
    end
    table.insert(self._connections, icons.Minimize.Activated:Connect(function()
        self:SetMinimized(true)
    end))

    local function getMiniMenuPosition(horizontalOffset)
        local windowPosition = panel.Position
        return UDim2.new(
            windowPosition.X.Scale,
            windowPosition.X.Offset + 398 + (horizontalOffset or 0),
            windowPosition.Y.Scale,
            windowPosition.Y.Offset - 158.5
        )
    end

    local miniMenu = make("Frame", {
        Name = "MiniMenu",
        Active = true,
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = COLORS.Surface,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Position = getMiniMenuPosition(-12),
        Size = UDim2.fromOffset(249, 194),
        Visible = false,
        ZIndex = 1,
    }, screenGui)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, miniMenu)
    local miniMenuShadow = make("UIShadow", {
        Name = "UIShadow",
        BlurRadius = UDim.new(0, 20),
        Color = Color3.new(0, 0, 0),
        Enabled = true,
        Inset = false,
        Mode = "Shape",
        Offset = UDim2.fromOffset(0, 0),
        ShowBehindParent = true,
        Spread = UDim2.fromOffset(0, 0),
        Transparency = 1,
        ZIndex = -1,
    }, miniMenu)
    local miniMenuScale = make("UIScale", {Scale = 0.92}, miniMenu)

    local closeOverlay = make("Frame", {
        Name = "CloseConfirmation",
        Active = true,
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        ZIndex = 200,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, closeOverlay)
    local closeBlur = make("UIBlur", {
        Color = Color3.fromRGB(255, 255, 255),
        Enabled = true,
        Strength = "Medium",
        Transparency = 1,
    }, closeOverlay)

    local closeCard = make("Frame", {
        Name = "Question",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = COLORS.Surface,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(360, 160),
        ZIndex = 202,
    }, closeOverlay)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, closeCard)
    local closeStroke = make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(43, 43, 43),
        Thickness = 1,
        Transparency = 1,
    }, closeCard)
    local closeShadow = make("UIShadow", {
        Name = "UIShadow",
        BlurRadius = UDim.new(0, 22),
        Color = Color3.new(0, 0, 0),
        Enabled = true,
        Inset = false,
        Mode = "Shape",
        Offset = UDim2.fromOffset(0, 2),
        ShowBehindParent = true,
        Spread = UDim2.fromOffset(0, 0),
        Transparency = 1,
        ZIndex = -1,
    }, closeCard)
    local closeScale = make("UIScale", {Scale = 0.9}, closeCard)

    local closeBadge = make("Frame", {
        Name = "IconBadge",
        BackgroundColor3 = Color3.fromRGB(176, 62, 62),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(20, 20),
        Size = UDim2.fromOffset(36, 36),
        ZIndex = 203,
    }, closeCard)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, closeBadge)
    local closeIcon = make("ImageLabel", {
        Name = "Icon",
        BackgroundTransparency = 1,
        Image = "rbxassetid://107271966094468",
        ImageColor3 = Color3.fromRGB(225, 100, 100),
        ImageTransparency = 1,
        Position = UDim2.fromOffset(9, 9),
        Size = UDim2.fromOffset(18, 18),
        ZIndex = 204,
    }, closeBadge)

    local closeQuestion = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(68, 18),
        Size = UDim2.fromOffset(268, 24),
        Text = "Close interface?",
        TextColor3 = Color3.fromRGB(220, 220, 220),
        TextSize = 18,
        TextTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 203,
    }, closeCard)

    local closeDescription = make("TextLabel", {
        Name = "Description",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(68, 41),
        Size = UDim2.fromOffset(268, 20),
        Text = "Are you sure you want to close the UI?",
        TextColor3 = Color3.fromRGB(125, 125, 125),
        TextSize = 13,
        TextTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 203,
    }, closeCard)

    local closeDivider = make("Frame", {
        Name = "Divider",
        BackgroundColor3 = Color3.fromRGB(38, 38, 38),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(20, 82),
        Size = UDim2.fromOffset(320, 1),
        ZIndex = 203,
    }, closeCard)

    local noButton = make("TextButton", {
        Name = "No",
        Active = false,
        AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(34, 34, 34),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(140, 104),
        Size = UDim2.fromOffset(100, 34),
        Text = "Cancel",
        TextColor3 = Color3.fromRGB(195, 195, 195),
        TextSize = 14,
        TextTransparency = 1,
        ZIndex = 203,
    }, closeCard)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, noButton)

    local yesButton = make("TextButton", {
        Name = "Yes",
        Active = false,
        AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(132, 48, 48),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(250, 104),
        Size = UDim2.fromOffset(90, 34),
        Text = "Close",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 14,
        TextTransparency = 1,
        ZIndex = 203,
    }, closeCard)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, yesButton)

    local dragArea = make("Frame", {
        Name = "DragArea",
        Active = true,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, -104, 1, 0),
        ZIndex = 4,
    }, topbar)

    local function fitScale()
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
        local fits = math.min(viewport.X * 0.9 / 782, viewport.Y * 0.85 / 511)
        return math.clamp(fits, 0.1, 2)
    end
    self.Scale = fitScale()
    self._scaled = {}
    local windowScale = make("UIScale", {Scale = self.Scale * 0.78}, panel)
    self.WindowScale = windowScale
    local entranceDone = false
    local dragging = false
    local dragType = nil
    local dragStart = Vector2.zero
    local dragStartPosition = panel.Position

    -- Drag outline: while the window is moved its contents stay visible and a light-blue frame lights up
    -- around it: a bright outer line, a faint inner hairline set in from the edge, a whisper of tint, and
    -- short brackets in the four corners. It fades in on grab and out on release.
    local DRAG_BLUE = Color3.fromRGB(150, 210, 255)
    local dragStroke = make("UIStroke", {
        Name = "NCDragStroke",
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = DRAG_BLUE,
        Thickness = 2,
        Transparency = 1,
    }, panel)
    local dragFrame = make("Frame", {
        Name = "NCDragFrame",
        Active = false,
        BackgroundColor3 = DRAG_BLUE,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.new(1, -12, 1, -12),
        ZIndex = 250,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, dragFrame)
    local dragInnerStroke = make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = DRAG_BLUE,
        Thickness = 1,
        Transparency = 1,
    }, dragFrame)
    local dragBrackets = {}
    for _, corner in ipairs({{0, 0}, {1, 0}, {0, 1}, {1, 1}}) do
        for _, size in ipairs({UDim2.fromOffset(18, 2), UDim2.fromOffset(2, 18)}) do
            table.insert(dragBrackets, make("Frame", {
                Name = "NCDragBracket",
                Active = false,
                AnchorPoint = Vector2.new(corner[1], corner[2]),
                BackgroundColor3 = DRAG_BLUE,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Position = UDim2.fromScale(corner[1], corner[2]),
                Size = size,
                ZIndex = 251,
            }, dragFrame))
        end
    end
    local dragGlowOn = false
    local function setDragGlow(on)
        if dragGlowOn == on then
            return
        end
        dragGlowOn = on
        local duration = on and 0.18 or 0.3
        tween(dragStroke, duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {Transparency = on and 0.1 or 1})
        tween(dragInnerStroke, duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {Transparency = on and 0.55 or 1})
        tween(dragFrame, duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundTransparency = on and 0.95 or 1})
        for _, bracket in ipairs(dragBrackets) do
            tween(bracket, duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundTransparency = on and 0.05 or 1})
        end
    end

    local function beginDrag(input)
        if not entranceDone then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        dragging = true
        dragType = input.UserInputType
        dragStart = Vector2.new(input.Position.X, input.Position.Y)
        dragStartPosition = panel.Position
        setDragGlow(true)
    end

    table.insert(self._connections, dragArea.InputBegan:Connect(beginDrag))
    table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
        if not dragging then
            return
        end

        local matchesMouse = dragType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        local matchesTouch = dragType == Enum.UserInputType.Touch
            and input.UserInputType == Enum.UserInputType.Touch
        if not matchesMouse and not matchesTouch then
            return
        end

        local pointer = Vector2.new(input.Position.X, input.Position.Y)
        local delta = pointer - dragStart
        panel.Position = UDim2.new(
            dragStartPosition.X.Scale,
            dragStartPosition.X.Offset + delta.X,
            dragStartPosition.Y.Scale,
            dragStartPosition.Y.Offset + delta.Y
        )
        if miniMenu.Visible then
            miniMenu.Position = getMiniMenuPosition(0)
        end
    end))

    table.insert(self._connections, UserInputService.InputEnded:Connect(function(input)
        if dragging and input.UserInputType == dragType then
            dragging = false
            dragType = nil
            setDragGlow(false)
        end
    end))

    self.ScreenGui = screenGui
    self.Window = panel
    self.FloatingButton = floatingButton
    self._ncLogoImage = ncLogo
    self._ncFloatingStroke = ncFloatingStroke
    self.PillGui = pillGui
    self.PillCollapsed = false
    if screenGui.Destroying then
        table.insert(self._connections, screenGui.Destroying:Connect(function()
            if pillGui.Parent then
                pillGui:Destroy()
            end
        end))
    end
    local pillChevronButton = floatingButton:FindFirstChild("NCPillChevron")
    if pillChevronButton then
        table.insert(self._connections, pillChevronButton.Activated:Connect(function()
            self:SetPillCollapsed(not self.PillCollapsed)
        end))
    end
    table.insert(self._connections, floatingButton:GetPropertyChangedSignal("Position"):Connect(function()
        self:_ClampPill()
    end))
    table.insert(self._connections, pillGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        self:_ClampPill()
    end))

    -- Pill HUD. The status line alternates between the session runtime and what is switched on (every
    -- enabled toggle, one at a time); the right side shows live FPS and ping. Ping comes from the same
    -- Stats item the Studio telemetry card reads; when it is unavailable the pill shows "--".
    do
        local pillStatus = floatingButton:FindFirstChild("NCPillStatus")
        local pillStats = floatingButton:FindFirstChild("NCPillStats")
        local hasRunService, RunService = pcall(function()
            return game:GetService("RunService")
        end)
        if pillStatus and pillStats and hasRunService and RunService and RunService.Heartbeat then
            local startClock = os.clock()
            local frames, frameTime = 0, 0
            local HOLD_SECONDS, FADE_SECONDS = 2.6, 0.16
            local phase, phaseTime = "hold", 0
            local shown, showingRuntime = 1, true

            local function runtimeText()
                local elapsed = math.max(0, math.floor(os.clock() - startClock))
                local hours, minutes, seconds = math.floor(elapsed / 3600), math.floor(elapsed / 60) % 60, elapsed % 60
                if hours > 0 then
                    return string.format("Runtime %d:%02d:%02d", hours, minutes, seconds)
                end
                return string.format("Runtime %02d:%02d", minutes, seconds)
            end
            local function statusEntries()
                local names, total = {}, 0
                for _, tab in ipairs(self.Tabs or {}) do
                    for _, section in ipairs(tab.Sections or {}) do
                        for _, component in ipairs(section.Components or {}) do
                            if component.Track and component.Value == true and component.Title then
                                total += 1
                                local name = tostring(component.Title.Text or "")
                                if name ~= "" and #names < 8 then
                                    table.insert(names, name)
                                end
                            end
                        end
                    end
                end
                local entries = {{runtime = true}}
                if total == 0 then
                    table.insert(entries, {text = "Idle - nothing enabled"})
                else
                    table.insert(entries, {text = total == 1 and "1 feature on" or (total .. " features on")})
                    for _, name in ipairs(names) do
                        table.insert(entries, {text = name})
                    end
                end
                return entries
            end
            local function readPing()
                local ok, value = pcall(function()
                    return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
                end)
                if ok and type(value) == "number" then
                    return tostring(math.floor(value + 0.5))
                end
                return "--"
            end

            pillStatus.Text = runtimeText()
            table.insert(self._connections, RunService.Heartbeat:Connect(function(delta)
                if self._destroyed then
                    return
                end
                delta = type(delta) == "number" and delta or 0
                frames += 1
                frameTime += delta
                if frameTime >= 0.5 then
                    pillStats.Text = string.format("%d FPS · %sms", math.floor(frames / frameTime + 0.5), readPing())
                    frames, frameTime = 0, 0
                    if showingRuntime and phase ~= "out" then
                        pillStatus.Text = runtimeText()
                    end
                end
                if self.PillCollapsed then
                    return
                end
                phaseTime += delta
                if phase == "hold" and phaseTime >= HOLD_SECONDS then
                    phase, phaseTime = "out", 0
                    tween(pillStatus, FADE_SECONDS, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {TextTransparency = 1})
                elseif phase == "out" and phaseTime >= FADE_SECONDS then
                    local entries = statusEntries()
                    shown = shown % #entries + 1
                    local entry = entries[shown]
                    showingRuntime = entry.runtime == true
                    pillStatus.Text = showingRuntime and runtimeText() or entry.text
                    phase, phaseTime = "in", 0
                    tween(pillStatus, FADE_SECONDS, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {TextTransparency = 0})
                elseif phase == "in" and phaseTime >= FADE_SECONDS then
                    phase, phaseTime = "hold", 0
                end
            end))
        end
    end
    -- Scroll hints. When categories sit out of view below (or above) the tab list, a small pill with a
    -- hand-drawn arrow and the number of hidden categories floats just above the profile card (or just under
    -- the search box) so nobody misses that the list scrolls. At the very end of the list the "down" hint is
    -- gone and the "up" hint takes over; in the middle both show. Pressing a hint scrolls one page that way.
    do
        local ROW_HEIGHT = 32
        local hintNodes = {}
        local function buildHint(name, position, pointsDown)
            local button = make("TextButton", {
                Name = name,
                Active = true,
                AutoButtonColor = false,
                BackgroundColor3 = Color3.fromRGB(18, 18, 20),
                BackgroundTransparency = 0.1,
                BorderSizePixel = 0,
                Position = position,
                Size = UDim2.fromOffset(46, 20),
                Text = "",
                Visible = false,
                ZIndex = 6,
            }, panel)
            make("UICorner", {CornerRadius = UDim.new(0, 10)}, button)
            make("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = Color3.fromRGB(70, 210, 245),
                Thickness = 1,
                Transparency = 0.5,
            }, button)
            -- Arrow: two bars meeting at a vertex ("v" for down, "^" for up), each rotating on its own centre.
            local vertexY = pointsDown and 12 or 8
            local armY = pointsDown and vertexY - 2.83 or vertexY + 2.83
            for index, side in ipairs({-1, 1}) do
                local rotation = (pointsDown and -1 or 1) * side * 45
                make("Frame", {
                    Name = "Arrow",
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundColor3 = Color3.fromRGB(220, 225, 235),
                    BorderSizePixel = 0,
                    Position = UDim2.fromOffset(13 + side * 2.83, armY),
                    Rotation = rotation,
                    Size = UDim2.fromOffset(8, 2),
                    ZIndex = 7,
                }, button)
            end
            local count = make("TextLabel", {
                Name = "Count",
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                Position = UDim2.fromOffset(24, 0),
                Size = UDim2.fromOffset(18, 20),
                Text = "0",
                TextColor3 = Color3.fromRGB(205, 215, 230),
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 7,
            }, button)
            hintNodes[name] = {button = button, count = count}
            return button
        end
        local hintDown = buildHint("ScrollHintDown", UDim2.fromOffset(56, 410), true)
        local hintUp = buildHint("ScrollHintUp", UDim2.fromOffset(56, 82), false)

        local function pixelScale()
            local viewHeight = tabList.Size.Y.Offset
            local window = tabList.AbsoluteWindowSize
            if viewHeight > 0 and window and window.Y and window.Y > 0 then
                return window.Y / viewHeight
            end
            return 1
        end
        local function refreshScrollHints()
            if self._destroyed then
                return
            end
            local viewHeight = tabList.Size.Y.Offset
            local canvasY = (tabList.CanvasPosition and tabList.CanvasPosition.Y or 0) / pixelScale()
            local above, below = 0, 0
            for _, component in ipairs(self.Tabs or {}) do
                local row = component.Button
                if row and row.Visible and component.RowOffset then
                    local center = 4 + component.RowOffset + ROW_HEIGHT / 2
                    if center < canvasY then
                        above += 1
                    elseif center > canvasY + viewHeight then
                        below += 1
                    end
                end
            end
            hintNodes.ScrollHintUp.count.Text = tostring(above)
            hintNodes.ScrollHintDown.count.Text = tostring(below)
            hintUp.Visible = above > 0
            hintDown.Visible = below > 0
        end
        self._RefreshScrollHints = refreshScrollHints

        local function scrollPage(direction)
            local viewHeight = tabList.Size.Y.Offset
            local scale = pixelScale()
            local maxY = math.max(0, tabList.CanvasSize.Y.Offset - viewHeight) * scale
            local current = tabList.CanvasPosition and tabList.CanvasPosition.Y or 0
            local target = math.clamp(current + direction * (viewHeight - 38) * scale, 0, maxY)
            tween(tabList, 0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                CanvasPosition = Vector2.new(0, target),
            })
        end
        table.insert(self._connections, hintDown.Activated:Connect(function()
            scrollPage(1)
        end))
        table.insert(self._connections, hintUp.Activated:Connect(function()
            scrollPage(-1)
        end))
        for _, property in ipairs({"CanvasPosition", "CanvasSize", "AbsoluteWindowSize"}) do
            table.insert(self._connections, tabList:GetPropertyChangedSignal(property):Connect(refreshScrollHints))
        end
        refreshScrollHints()
    end
    self.HeaderLogo = headerLogo
    self.TabList = tabList
    self.Minimized = false
    self.Topbar = topbar
    self.Sidebar = sidebar
    self.Content = content
    self.Tabs = {}
    self._tabCount = 0
    self.SelectionBox = selectionBox
    self.SearchContainer = searchContainer
    self.SearchBar = searchBar
    self.SelectedTab = nil
    self._selectionTween = nil
    self._sectionAnimationGeneration = 0
    self._windowReady = false
    self.Title = title
    self.Icons = icons
    self.MiniMenu = miniMenu
    self.MiniMenuShadow = miniMenuShadow
    self.MiniMenuScale = miniMenuScale
    self.MiniMenuOpen = false
    self._miniMenuAnimation = 0
    self.CloseOverlay = closeOverlay
    self.CloseBlur = closeBlur
    self.CloseCard = closeCard
    self.CloseStroke = closeStroke
    self.CloseShadow = closeShadow
    self.CloseScale = closeScale
    self.CloseBadge = closeBadge
    self.CloseIcon = closeIcon
    self.CloseQuestion = closeQuestion
    self.CloseDescription = closeDescription
    self.CloseDivider = closeDivider
    self.CloseYes = yesButton
    self.CloseNo = noButton
    self.CloseConfirmationOpen = false
    self._closeConfirmationAnimation = 0

    local function pointInside(guiObject, point)
        local position = guiObject.AbsolutePosition
        local size = guiObject.AbsoluteSize
        return point.X >= position.X
            and point.X <= position.X + size.X
            and point.Y >= position.Y
            and point.Y <= position.Y + size.Y
    end

    table.insert(self._connections, icons.Discord.Activated:Connect(function()
        local discordLink = tostring(config.DiscordLink or "discord.gg/lowyx")
        local copied = pcall(function()
            setclipboard(discordLink)
        end)
        self:Notify({
            Text = copied
                and "Discord link copied: " .. discordLink
                or "Discord: " .. discordLink,
            Duration = 4.5,
        })
    end))

    -- Red is two-step: the first press arms it (dot grows, x shown), the second press closes. It disarms by
    -- itself after 3 seconds so a stray tap never leaves it primed.
    local closeArmed = false
    local closeArmToken = 0
    local function setCloseArmed(armed)
        closeArmed = armed
        closeArmToken += 1
        local dot = icons.Trash:FindFirstChild("Dot")
        if dot then
            tween(dot, 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
                Size = armed and UDim2.fromOffset(24, 24) or UDim2.fromOffset(18, 18),
            })
        end
        if armed then
            if dot then
                for _, child in ipairs(dot:GetChildren()) do
                    if child.Name == "Glyph" then
                        child.Visible = true
                    end
                end
            end
        else
            showTrafficGlyphs(trafficHovered > 0)
        end
        if armed then
            local token = closeArmToken
            task.delay(3, function()
                if closeArmed and closeArmToken == token and not self._destroyed then
                    setCloseArmed(false)
                end
            end)
        end
    end
    table.insert(self._connections, icons.Trash.Activated:Connect(function()
        if self._destroyed then
            return
        end
        if not closeArmed then
            setCloseArmed(true)
            return
        end
        self:Destroy()
    end))
    local floatingPressed = false
    local floatingPressType = nil
    local floatingDragInput = nil
    local floatingPointerStart = Vector2.zero
    local floatingPositionStart = floatingButton.Position
    local floatingAbsoluteStart = Vector2.zero
    local floatingMoved = false

    table.insert(self._connections, floatingButton.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        floatingPressed = true
        floatingPressType = input.UserInputType
        floatingPointerStart = Vector2.new(input.Position.X, input.Position.Y)
        floatingPositionStart = floatingButton.Position
        floatingAbsoluteStart = floatingButton.AbsolutePosition
        floatingMoved = false
    end))
    table.insert(self._connections, floatingButton.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            floatingDragInput = input
        end
    end))
    table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
        if not floatingPressed or input ~= floatingDragInput then
            return
        end
        local pointer = Vector2.new(input.Position.X, input.Position.Y)
        local delta = pointer - floatingPointerStart
        if delta.Magnitude > 4 then
            floatingMoved = true
        end
        floatingButton.Position = UDim2.new(
            floatingPositionStart.X.Scale,
            floatingPositionStart.X.Offset + delta.X,
            floatingPositionStart.Y.Scale,
            floatingPositionStart.Y.Offset + delta.Y
        )
    end))
    table.insert(self._connections, floatingButton:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
        if floatingPressed
            and (floatingButton.AbsolutePosition - floatingAbsoluteStart).Magnitude > 4 then
            floatingMoved = true
        end
    end))
    table.insert(self._connections, UserInputService.InputEnded:Connect(function(input)
        if not floatingPressed or input.UserInputType ~= floatingPressType then
            return
        end
        floatingPressed = false
        floatingPressType = nil
        floatingDragInput = nil
    end))
    table.insert(self._connections, floatingButton.Activated:Connect(function()
        if not floatingMoved then
            self:SetMinimized(not self.Minimized)
        end
    end))
    table.insert(self._connections, floatingButton.MouseEnter:Connect(function()
        tween(floatingButton, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(20, 20, 20),
        })
    end))
    table.insert(self._connections, floatingButton.MouseLeave:Connect(function()
        tween(floatingButton, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(10, 10, 10),
        })
    end))
    self.ToggleKey = config.ToggleKey or Enum.KeyCode.LeftControl
    table.insert(self._connections, UserInputService.InputBegan:Connect(function(input, processed)
        if processed or UserInputService:GetFocusedTextBox() then
            return
        end
        if self.ToggleKey and input.KeyCode == self.ToggleKey then
            self:SetMinimized(not self.Minimized)
        end
    end))

    local searchFocusTween = nil
    local revealGeneration = 0
    local lastTextLength = 0

    table.insert(self._connections, searchBar:GetPropertyChangedSignal("Text"):Connect(function()
        local newLength = utf8.len(searchBar.Text) or #searchBar.Text
        local previousLength = lastTextLength
        lastTextLength = newLength
        revealGeneration += 1
        local generation = revealGeneration

        if newLength > previousLength then
            searchBar.MaxVisibleGraphemes = previousLength
            task.spawn(function()
                local visible = previousLength
                while visible < newLength
                    and generation == revealGeneration
                    and not self._destroyed do
                    task.wait(0.065)
                    visible += 1
                    searchBar.MaxVisibleGraphemes = visible
                end
                if generation == revealGeneration and not self._destroyed then
                    searchBar.MaxVisibleGraphemes = -1
                end
            end)
        else
            searchBar.MaxVisibleGraphemes = -1
        end

        self:_FilterTabs(searchBar.Text)
    end))
    table.insert(self._connections, searchBar.Focused:Connect(function()
        if searchFocusTween then
            searchFocusTween:Cancel()
        end
        searchFocusTween = tween(
            searchContainer,
            0.2,
            Enum.EasingStyle.Sine,
            Enum.EasingDirection.Out,
            {BackgroundTransparency = 0.52}
        )
    end))
    table.insert(self._connections, searchBar.FocusLost:Connect(function()
        if searchFocusTween then
            searchFocusTween:Cancel()
        end
        searchFocusTween = tween(
            searchContainer,
            0.24,
            Enum.EasingStyle.Sine,
            Enum.EasingDirection.Out,
            {BackgroundTransparency = 0.68}
        )
    end))

    local function applyScale()
        local scale = fitScale()
        if scale == self.Scale then
            return
        end
        self.Scale = scale
        if entranceDone then
            windowScale.Scale = scale
        end
        for object in pairs(self._scaled) do
            if object.Parent then
                object.Scale = scale
            else
                self._scaled[object] = nil
            end
        end
    end
    local cameraConnection
    local function watchCamera()
        if cameraConnection then
            cameraConnection:Disconnect()
        end
        local camera = workspace.CurrentCamera
        if camera then
            cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale)
            table.insert(self._connections, cameraConnection)
        end
    end
    watchCamera()
    table.insert(self._connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        watchCamera()
        applyScale()
    end))

    local finalPosition = UDim2.fromScale(0.5, 0.5)
    tween(panel, 0.58, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
        Position = finalPosition,
    })
    tween(windowScale, 0.64, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
        Scale = self.Scale,
    })

    task.delay(0.68, function()
        if self._destroyed then
            return
        end
        panel.Position = finalPosition
        panel.Rotation = 0
        windowScale.Scale = self.Scale
        self._windowReady = true
        entranceDone = true
    end)

    return self
end

function Library:CreateWindow(config)
    return Library.new(config)
end

function Library:SetMiniMenu(open)
    if self._destroyed or self.MiniMenuOpen == open then
        return
    end

    self.MiniMenuOpen = open
    self._miniMenuAnimation += 1
    local animation = self._miniMenuAnimation

    if open then
        self.MiniMenu.Visible = true
        self.MiniMenu.Position = UDim2.new(
            self.Window.Position.X.Scale,
            self.Window.Position.X.Offset + 386,
            self.Window.Position.Y.Scale,
            self.Window.Position.Y.Offset - 158.5
        )
        self.MiniMenu.BackgroundTransparency = 1
        self.MiniMenuShadow.Transparency = 1
        self.MiniMenuScale.Scale = 0.92

        tween(self.MiniMenu, 0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
            Position = UDim2.new(
                self.Window.Position.X.Scale,
                self.Window.Position.X.Offset + 398,
                self.Window.Position.Y.Scale,
                self.Window.Position.Y.Offset - 158.5
            ),
            BackgroundTransparency = 0,
        })
        tween(self.MiniMenuShadow, 0.42, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.5,
        })
        tween(self.MiniMenuScale, 0.46, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
            Scale = 1,
        })
        return
    end

    tween(self.MiniMenu, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
        Position = UDim2.new(
            self.Window.Position.X.Scale,
            self.Window.Position.X.Offset + 386,
            self.Window.Position.Y.Scale,
            self.Window.Position.Y.Offset - 158.5
        ),
        BackgroundTransparency = 1,
    })
    tween(self.MiniMenuShadow, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        Transparency = 1,
    })
    tween(self.MiniMenuScale, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
        Scale = 0.92,
    })

    task.delay(0.31, function()
        if self._destroyed or animation ~= self._miniMenuAnimation or self.MiniMenuOpen then
            return
        end
        self.MiniMenu.Visible = false
    end)
end

function Library:SetCloseConfirmation(open)
    if self._destroyed or self.CloseConfirmationOpen == open then
        return
    end

    self.CloseConfirmationOpen = open
    self._closeConfirmationAnimation += 1
    local animation = self._closeConfirmationAnimation

    if open then
        if self.MiniMenuOpen then
            self:SetMiniMenu(false)
        end
        for _, tab in ipairs(self.Tabs) do
            for _, section in ipairs(tab.Sections) do
                for _, child in ipairs(section.Components) do
                    if child.Open and child.SetOpen then
                        child:SetOpen(false)
                    end
                end
            end
        end

        self.CloseOverlay.Visible = true
        self.CloseOverlay.BackgroundTransparency = 1
        self.CloseBlur.Transparency = 1
        self.CloseCard.BackgroundTransparency = 1
        self.CloseStroke.Transparency = 1
        self.CloseShadow.Transparency = 1
        self.CloseScale.Scale = 0.9
        self.CloseBadge.BackgroundTransparency = 1
        self.CloseIcon.ImageTransparency = 1
        self.CloseQuestion.TextTransparency = 1
        self.CloseDescription.TextTransparency = 1
        self.CloseDivider.BackgroundTransparency = 1
        self.CloseYes.BackgroundTransparency = 1
        self.CloseYes.TextTransparency = 1
        self.CloseNo.BackgroundTransparency = 1
        self.CloseNo.TextTransparency = 1
        self.CloseYes.Active = true
        self.CloseNo.Active = true

        tween(self.CloseOverlay, 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0.5,
        })
        tween(self.CloseBlur, 0.32, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.18,
        })
        tween(self.CloseCard, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0,
        })
        tween(self.CloseScale, 0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
            Scale = 1,
        })
        tween(self.CloseStroke, 0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.55,
        })
        tween(self.CloseShadow, 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.5,
        })
        tween(self.CloseQuestion, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            TextTransparency = 0,
        })
        tween(self.CloseBadge, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0.82,
        })
        tween(self.CloseIcon, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            ImageTransparency = 0,
        })
        tween(self.CloseDescription, 0.27, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            TextTransparency = 0,
        })
        tween(self.CloseDivider, 0.27, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0.25,
        })
        tween(self.CloseYes, 0.26, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0,
            TextTransparency = 0,
        })
        tween(self.CloseNo, 0.26, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0,
            TextTransparency = 0,
        })
        return
    end

    self.CloseYes.Active = false
    self.CloseNo.Active = false
    tween(self.CloseOverlay, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        BackgroundTransparency = 1,
    })
    tween(self.CloseBlur, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        Transparency = 1,
    })
    tween(self.CloseCard, 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
        BackgroundTransparency = 1,
    })
    tween(self.CloseScale, 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
        Scale = 0.92,
    })
    tween(self.CloseStroke, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        Transparency = 1,
    })
    tween(self.CloseShadow, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        Transparency = 1,
    })
    tween(self.CloseQuestion, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        TextTransparency = 1,
    })
    tween(self.CloseBadge, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        BackgroundTransparency = 1,
    })
    tween(self.CloseIcon, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        ImageTransparency = 1,
    })
    tween(self.CloseDescription, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        TextTransparency = 1,
    })
    tween(self.CloseDivider, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        BackgroundTransparency = 1,
    })
    tween(self.CloseYes, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        BackgroundTransparency = 1,
        TextTransparency = 1,
    })
    tween(self.CloseNo, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        BackgroundTransparency = 1,
        TextTransparency = 1,
    })

    task.delay(0.26, function()
        if self._destroyed
            or animation ~= self._closeConfirmationAnimation
            or self.CloseConfirmationOpen then
            return
        end
        self.CloseOverlay.Visible = false
    end)
end

function Library:_ReflowNotifications()
    local bottomOffset = 14

    for index = #self.Notifications, 1, -1 do
        local notification = self.Notifications[index]
        if notification.Frame.Parent then
            local target = UDim2.new(1, -14, 1, -(bottomOffset + notification.Height))
            notification.TargetPosition = target

            if notification.PositionTween then
                notification.PositionTween:Cancel()
            end
            notification.PositionTween = tween(
                notification.Frame,
                0.48,
                Enum.EasingStyle.Quint,
                Enum.EasingDirection.Out,
                {Position = target}
            )
            bottomOffset += notification.Height + 8
        end
    end
end

function Library:_DismissNotification(notification)
    if notification.Closing or self._destroyed or not notification.Frame.Parent then
        return
    end
    notification.Closing = true

    if notification.PositionTween then
        notification.PositionTween:Cancel()
    end
    tween(notification.Frame, 0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
        Position = UDim2.new(1, 270, notification.Frame.Position.Y.Scale, notification.Frame.Position.Y.Offset),
        BackgroundTransparency = 1,
    })
    tween(notification.TextLabel, 0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        TextTransparency = 1,
    })
    tween(notification.Shadow, 0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        Transparency = 1,
    })

    task.delay(0.4, function()
        if self._destroyed then
            return
        end
        local position = table.find(self.Notifications, notification)
        if position then
            table.remove(self.Notifications, position)
        end
        if notification.Frame.Parent then
            notification.Frame:Destroy()
        end
        self:_ReflowNotifications()
    end)
end

function Library:Notify(config)
    assert(not self._destroyed, "Cannot create a notification after the UI is destroyed")

    if type(config) == "string" then
        config = {Text = config}
    end
    config = config or {}

    local message = tostring(config.Text or config.Description or "Notification")
    local duration = math.max(1.5, tonumber(config.Duration) or 4.5)
    local textWidth = 233
    local bounds = TextService:GetTextSize(
        message,
        16,
        Enum.Font.Roboto,
        Vector2.new(textWidth, 10000)
    )
    local height = math.max(35, math.ceil(bounds.Y) + 12)

    self._notificationId += 1
    local frame = make("Frame", {
        Name = "Notification_" .. tostring(self._notificationId),
        AnchorPoint = Vector2.new(1, 0),
        BackgroundColor3 = Color3.fromRGB(13, 13, 13),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Position = UDim2.new(1, 270, 1, -(14 + height)),
        Size = UDim2.fromOffset(249, height),
        ZIndex = 50,
    }, self.ScreenGui)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, frame)
    local shadow = make("UIShadow", {
        Name = "UIShadow",
        Color = Color3.new(0, 0, 0),
        Offset = UDim2.fromOffset(0, 0),
        Transparency = 1,
        ZIndex = -1,
    }, frame)
    local textLabel = make("TextLabel", {
        Name = "TextLabel",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        MaxVisibleGraphemes = 0,
        Position = UDim2.fromOffset(8, 6),
        Size = UDim2.new(1, -16, 1, -12),
        Text = message,
        TextColor3 = Color3.fromRGB(176, 176, 176),
        TextSize = 16,
        TextTransparency = 1,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 51,
    }, frame)

    local notification = {
        Frame = frame,
        Height = height,
        Shadow = shadow,
        TextLabel = textLabel,
        Closing = false,
    }
    table.insert(self.Notifications, notification)
    self:_ReflowNotifications()

    tween(frame, 0.46, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
        BackgroundTransparency = 0,
    })
    tween(shadow, 0.48, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
        Transparency = 0.5,
    })
    tween(textLabel, 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
        TextTransparency = 0,
    })

    task.spawn(function()
        task.wait(0.13)
        local graphemes = utf8.len(message) or #message
        local delayPerLetter = math.clamp(1.15 / math.max(graphemes, 1), 0.012, 0.045)
        for visible = 1, graphemes do
            if self._destroyed or notification.Closing or not frame.Parent then
                return
            end
            textLabel.MaxVisibleGraphemes = visible
            task.wait(delayPerLetter)
        end
        if frame.Parent then
            textLabel.MaxVisibleGraphemes = -1
        end
    end)

    task.delay(duration, function()
        self:_DismissNotification(notification)
    end)

    return notification
end

function Library:CreateTab(config)
    assert(type(config) == "table", "CreateTab expects a configuration table")
    assert(not self._destroyed, "Cannot create a tab after the UI is destroyed")

    self._tabCount += 1

    local rowOffset = (self._tabCount - 1) * 38
    local finalIconPosition = UDim2.fromOffset(17, 8 + rowOffset)
    local finalLabelPosition = UDim2.fromOffset(47, 9 + rowOffset)

    local icon = make("ImageLabel", {
        Name = "Icon",
        BackgroundTransparency = 1,
        Image = tostring(config.Icon or ""),
        ImageColor3 = COLORS.Icon,
        ImageTransparency = 1,
        Position = UDim2.fromOffset(9, 8 + rowOffset),
        Size = UDim2.fromOffset(23, 24),
        ZIndex = 4,
    }, self.TabList)

    local labelText = tostring(config.Title or "")
    local descriptionText = tostring(config.Description or "")
    if descriptionText ~= "" then
        labelText ..= " " .. descriptionText
    end

    local label = make("TextLabel", {
        Name = "Label",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(39, 9 + rowOffset),
        Size = UDim2.fromOffset(104, 24),
        Text = labelText,
        TextColor3 = Color3.fromRGB(176, 176, 176),
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, self.TabList)

    local button = make("TextButton", {
        Name = "Button",
        Active = false,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 4 + rowOffset),
        Size = UDim2.fromOffset(143, 32),
        Text = "",
        ZIndex = 5,
    }, self.TabList)

    local page = make("ScrollingFrame", {
        Name = descriptionText .. "Page",
        Active = true,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.fromOffset(0, 0),
        ClipsDescendants = true,
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
        Position = UDim2.fromOffset(0, 0),
        ScrollBarImageColor3 = Color3.fromRGB(95, 95, 95),
        ScrollBarImageTransparency = 1,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Size = UDim2.fromScale(1, 1),
        VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        Visible = false,
        ZIndex = 2,
    }, self.Content)
    make("UIPadding", {
        PaddingBottom = UDim.new(0, 16),
    }, page)

    local fullWidth = config.FullWidth == true
    local leftWidth = fullWidth and 596 or 292
    local leftColumn = make("Frame", {
        Name = "Left",
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 12),
        Size = UDim2.fromOffset(leftWidth, 0),
        ZIndex = 2,
    }, page)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, leftColumn)

    local rightColumn = make("Frame", {
        Name = "Right",
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(316, 12),
        Size = UDim2.fromOffset(292, 0),
        Visible = not fullWidth,
        ZIndex = 2,
    }, page)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, rightColumn)

    local component = {
        Icon = icon,
        Label = label,
        Button = button,
        Index = self._tabCount,
        RowOffset = rowOffset,
        Page = page,
        Left = leftColumn,
        Right = rightColumn,
        FullWidth = fullWidth,
        Sections = {},
        LeftCount = 0,
        RightCount = 0,
        Title = tostring(config.Title or ""),
        Description = descriptionText,
        _indent = 0,
        _collapsed = false,
    }
    local function applyFullWidth()
        local fw = page:GetAttribute("DevilFullWidth") == true or component.FullWidth == true
        component.FullWidth = fw
        local w = fw and 596 or 292
        leftColumn.Size = UDim2.fromOffset(w, 0)
        rightColumn.Visible = not fw
        for _, sec in ipairs(component.Sections) do
            if sec.Side ~= "right" then
                sec.Width = w
                if sec.Title then sec.Title.Size = UDim2.fromOffset(w - 27, 24) end
                for _, child in ipairs(sec.Container:GetChildren()) do
                    if child:IsA("GuiObject") and (child.Size.X.Offset == 292 or child.Size.X.Offset == 596) and child.Size.X.Scale == 0 then
                        child.Size = UDim2.fromOffset(w, child.Size.Y.Offset)
                    end
                end
                self:_RecalcSection(sec)
            end
        end
    end
    table.insert(self._connections, page:GetAttributeChangedSignal("DevilFullWidth"):Connect(applyFullWidth))
    table.insert(self._connections, button.Activated:Connect(function()
        if component.NavigationMenu and type(component.NavigationMenu.Toggle) == "function" then
            component.NavigationMenu.Toggle()
        end
        self:SelectTab(component)
    end))
    table.insert(self.Tabs, component)

    local window = self
    function component:CreateSection(sectionConfig)
        return window:CreateSection(self, sectionConfig)
    end
    if #self.Tabs == 1 then
        task.defer(function()
            if not window._destroyed and not window.SelectedTab then
                window:SelectTab(component, true)
            end
        end)
    end

    local entranceDelay = 0.72 + (self._tabCount - 1) * 0.085
    task.delay(entranceDelay, function()
        if self._destroyed or not icon.Parent or not label.Parent then
            return
        end
        local indent = component._indent or 0
        finalIconPosition = UDim2.fromOffset(17 + indent, 8 + component.RowOffset)
        finalLabelPosition = UDim2.fromOffset(47 + indent, 9 + component.RowOffset)

        tween(
            icon,
            0.38,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out,
            {
                ImageTransparency = 0,
                Position = finalIconPosition,
            }
        )
        tween(
            label,
            0.42,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out,
            {
                Position = finalLabelPosition,
                TextTransparency = 0,
            }
        )

        task.delay(0.3, function()
            if not self._destroyed and button.Parent then
                button.Active = true
            end
        end)
    end)

    return component
end

function Library:CreateSection(tab, config)
    assert(type(tab) == "table", "CreateSection expects a tab component")
    assert(type(config) == "table", "CreateSection expects a configuration table")
    assert(not self._destroyed, "Cannot create a section after the UI is destroyed")

    local side = string.lower(tostring(config.Side or "Left"))
    local useFull = tab.FullWidth == true or (tab.Page and tab.Page:GetAttribute("DevilFullWidth") == true)
    if useFull then side = "left" end
    local width = useFull and 596 or 292
    local column
    local layoutOrder
    if side == "right" then
        tab.RightCount += 1
        column = tab.Right
        layoutOrder = tab.RightCount * 100
    else
        tab.LeftCount += 1
        column = tab.Left
        layoutOrder = tab.LeftCount * 100
    end

    local section = make("Frame", {
        Name = "Section",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = layoutOrder,
        Size = UDim2.fromOffset(width, 30),
        ZIndex = 2,
    }, column)

    local icon = make("ImageLabel", {
        Name = "Icon",
        BackgroundTransparency = 1,
        Image = tostring(config.Icon or ""),
        ImageColor3 = COLORS.Icon,
        Position = UDim2.fromOffset(2, 5),
        Size = UDim2.fromOffset(16, 16),
        ZIndex = 3,
    }, section)

    local title = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(26, 1),
        Size = UDim2.fromOffset(width - 27, 24),
        Text = tostring(config.Title or "Section"),
        TextColor3 = Color3.fromRGB(176, 176, 176),
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    }, section)

    local container = make("Frame", {
        Name = "Components",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 30),
        Size = UDim2.fromOffset(width, 0),
        ZIndex = 3,
    }, section)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, container)

    local component = {
        Frame = section,
        Icon = icon,
        Title = title,
        Container = container,
        Side = side,
        Tab = tab,
        Width = width,
        Height = 30,
        ComponentsHeight = 0,
        Components = {},
        _watched = {},
        _animatingZero = false,
    }
    local window = self
    local function watchChild(child)
        if not child or not child:IsA("GuiObject") or component._watched[child] then return end
        component._watched[child] = true
        table.insert(window._connections, child:GetPropertyChangedSignal("Size"):Connect(function()
            window:_RecalcSection(component)
        end))
        table.insert(window._connections, child:GetPropertyChangedSignal("Visible"):Connect(function()
            window:_RecalcSection(component)
        end))
    end
    table.insert(self._connections, container.ChildAdded:Connect(function(child)
        watchChild(child)
        window:_RecalcSection(component)
    end))
    table.insert(self._connections, container.ChildRemoved:Connect(function()
        window:_RecalcSection(component)
    end))
    table.insert(tab.Sections, component)

    local window = self
    for _, kind in ipairs({"Toggle", "Slider", "Input", "Button", "Comment", "LargeText", "Dropdown",
        "MultiDropdown", "Paragraph", "Keybind", "ColorPicker"}) do
        component["Create" .. kind] = function(sectionSelf, componentConfig)
            return window["Create" .. kind](window, sectionSelf, componentConfig)
        end
    end
    return component
end

function Library:_RecalcSection(section)
    if self._destroyed or not section or not section.Container then return end
    local width = section.Width or 292
    local total = 0
    local visibleCount = 0
    for _, child in ipairs(section.Container:GetChildren()) do
        if child:IsA("GuiObject") and child.Visible ~= false then
            local h = child.Size.Y.Offset
            if h <= 0 and child.AbsoluteSize and child.AbsoluteSize.Y > 0 then
                h = child.AbsoluteSize.Y
            end
            if h > 0 then
                total += h
                visibleCount += 1
            end
        end
    end
    local spacing = math.max(0, visibleCount - 1) * 8
    section.ComponentsHeight = total
    section.Container.Size = UDim2.fromOffset(width, total + spacing)
    section.Height = 30 + total + spacing
    if not section._animatingZero then
        section.Frame.Size = UDim2.fromOffset(width, section.Height)
    end
end

function Library:_CreateComponentBox(section, height, name)
    height = math.clamp(tonumber(height) or 36, 34, 140)
    local width = section.Width or 292
    local count = #section.Components + 1
    local card = make("Frame", {
        Name = name or "Component",
        Active = true,
        BackgroundColor3 = Color3.fromRGB(13, 13, 13),
        BorderSizePixel = 0,
        LayoutOrder = count,
        Size = UDim2.fromOffset(width, height),
        ZIndex = 4,
    }, section.Container)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, card)
    local stroke = make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(38, 38, 38),
        Thickness = 1,
        Transparency = 0.72,
    }, card)

    self:_RecalcSection(section)
    return card, stroke
end

function Library:CreateToggle(section, config)
    assert(type(section) == "table" and section.Container, "CreateToggle expects a section component")
    assert(type(config) == "table", "CreateToggle expects a configuration table")
    assert(not self._destroyed, "Cannot create a toggle after the UI is destroyed")

    local card, stroke = self:_CreateComponentBox(section, 36, "Toggle")

    local title = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -70, 0, 20),
        Text = tostring(config.Title or config.Text or "Toggle"),
        TextColor3 = Color3.fromRGB(190, 190, 190),
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, card)

    local offColor = Color3.fromRGB(82, 82, 82)
    local onColor = Color3.fromRGB(72, 168, 98)
    local track = make("Frame", {
        Name = "Track",
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundColor3 = offColor,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(38, 20),
        ZIndex = 6,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, track)

    local knob = make("Frame", {
        Name = "Knob",
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(14, 14),
        ZIndex = 7,
    }, track)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
    local knobShadow = make("UIShadow", {
        Name = "UIShadow",
        BlurRadius = UDim.new(0, 6),
        Color = Color3.new(0, 0, 0),
        Enabled = true,
        Inset = false,
        Mode = "Shape",
        Offset = UDim2.fromOffset(1, 1),
        ShowBehindParent = true,
        Spread = UDim2.fromOffset(0, 0),
        Transparency = 0.72,
        ZIndex = -1,
    }, knob)

    local knobCenter = make("Frame", {
        Name = "Center",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(6, 6),
        ZIndex = 8,
    }, knob)
    make("UICorner", {CornerRadius = UDim.new(0, 2)}, knobCenter)

    local button = make("TextButton", {
        Name = "Button",
        Active = true,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        ZIndex = 8,
    }, card)

    local component = {
        Card = card,
        Stroke = stroke,
        Title = title,
        Track = track,
        Knob = knob,
        KnobCenter = knobCenter,
        KnobShadow = knobShadow,
        Button = button,
        Section = section,
        Value = false,
        Callback = config.Callback,
        _tweens = {},
    }

    function component:SetValue(value, silent)
        value = value == true
        if self.Value == value and self._initialized and silent then
            return
        end
        self.Value = value
        self._initialized = true

        for _, activeTween in ipairs(self._tweens) do
            activeTween:Cancel()
        end
        table.clear(self._tweens)

        table.insert(self._tweens, tween(track, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
            BackgroundColor3 = value and onColor or offColor,
        }))
        table.insert(self._tweens, tween(knob, 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
            Position = value and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3),
        }))
        table.insert(self._tweens, tween(knobCenter, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        }))

        if not silent and type(self.Callback) == "function" then
            local _ok, _err = pcall(self.Callback, value); if not _ok then warn(_err) end
        end
    end

    function component:GetValue()
        return self.Value
    end

    table.insert(self._connections, button.Activated:Connect(function()
        component:SetValue(not component.Value)
    end))
    table.insert(self._connections, button.MouseEnter:Connect(function()
        tween(card, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(17, 17, 17),
        })
        tween(stroke, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.48,
        })
    end))
    table.insert(self._connections, button.MouseLeave:Connect(function()
        tween(card, 0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(13, 13, 13),
        })
        tween(stroke, 0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.72,
        })
    end))

    table.insert(section.Components, component)
    component:SetValue(config.Default == true, true)
    return component
end

function Library:CreateSlider(section, config)
    assert(type(section) == "table" and section.Container, "CreateSlider expects a section component")
    assert(type(config) == "table", "CreateSlider expects a configuration table")
    assert(not self._destroyed, "Cannot create a slider after the UI is destroyed")

    local minimum = tonumber(config.Min) or 0
    local maximum = tonumber(config.Max) or 100
    if maximum <= minimum then
        maximum = minimum + 1
    end
    local increment = math.max(tonumber(config.Increment) or 1, 0.0001)
    local card, stroke = self:_CreateComponentBox(section, 36, "Slider")
    card.BackgroundTransparency = 0
    stroke.Enabled = true

    local title = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.fromOffset(126, 20),
        Text = tostring(config.Title or config.Text or "Slider"),
        TextColor3 = Color3.fromRGB(190, 190, 190),
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, card)

    local track = make("Frame", {
        Name = "Track",
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Color3.fromRGB(43, 43, 43),
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Position = UDim2.new(0, 166, 0.5, 0),
        Size = UDim2.fromOffset(82, 10),
        ZIndex = 6,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, track)

    local fill = make("Frame", {
        Name = "Fill",
        BackgroundColor3 = Color3.fromRGB(123, 123, 123),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1),
        ZIndex = 7,
    }, track)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

    local valueBox = make("TextBox", {
        Name = "Value",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(246, 7),
        Size = UDim2.fromOffset(34, 22),
        Text = "0",
        TextColor3 = Color3.fromRGB(166, 166, 166),
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.None,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 10,
    }, card)

    local handle = make("Frame", {
        Name = "Handle",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(235, 235, 235),
        BorderSizePixel = 0,
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(5, 18),
        Visible = false,
        ZIndex = 8,
    }, track)
    make("UICorner", {CornerRadius = UDim.new(0, 2)}, handle)
    local handleShadow = make("UIShadow", {
        Name = "UIShadow",
        BlurRadius = UDim.new(0, 5),
        Color = Color3.new(0, 0, 0),
        Enabled = true,
        Inset = false,
        Mode = "Shape",
        Offset = UDim2.fromOffset(1, 1),
        ShowBehindParent = true,
        Spread = UDim2.fromOffset(0, 0),
        Transparency = 0.68,
        ZIndex = -1,
    }, handle)

    local hitbox = make("TextButton", {
        Name = "Hitbox",
        Active = true,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(158, 0),
        Size = UDim2.fromOffset(96, 36),
        Text = "",
        ZIndex = 9,
    }, card)

    local component = {
        Card = card,
        Stroke = stroke,
        Title = title,
        Track = track,
        Knob = handle,
        KnobCenter = fill,
        KnobShadow = handleShadow,
        Hitbox = hitbox,
        ValueBox = valueBox,
        Section = section,
        NoBox = false,
        Min = minimum,
        Max = maximum,
        Increment = increment,
        Value = minimum,
        Callback = config.Callback,
        _valueTweens = {},
    }

    local function valueToAlpha(value)
        return math.clamp((value - minimum) / (maximum - minimum), 0, 1)
    end

    local decimals = 0
    local decimalTest = increment
    while decimals < 4 and math.abs(decimalTest - math.floor(decimalTest + 0.5)) > 0.000001 do
        decimalTest *= 10
        decimals += 1
    end
    local function formatValue(value)
        return string.format("%." .. tostring(decimals) .. "f", value)
    end

    function component:SetValue(value, silent, instant)
        value = math.clamp(tonumber(value) or minimum, minimum, maximum)
        value = minimum + math.floor(((value - minimum) / increment) + 0.5) * increment
        value = math.clamp(value, minimum, maximum)
        if self._initialized and self.Value == value and silent then
            return
        end
        self._initialized = true
        self.Value = value
        valueBox.Text = formatValue(value)

        for _, activeTween in ipairs(self._valueTweens) do
            activeTween:Cancel()
        end
        table.clear(self._valueTweens)

        local alpha = valueToAlpha(value)
        local fillSize = UDim2.fromScale(alpha, 1)
        local handlePosition = UDim2.fromScale(alpha, 0.5)
        if instant then
            fill.Size = fillSize
            handle.Position = handlePosition
        else
            table.insert(self._valueTweens, tween(fill, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                Size = fillSize,
            }))
            table.insert(self._valueTweens, tween(handle, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                Position = handlePosition,
            }))
        end

        if not silent and type(self.Callback) == "function" then
            local _ok, _err = pcall(self.Callback, value); if not _ok then warn(_err) end
        end
    end

    function component:GetValue()
        return self.Value
    end

    function component:SetRange(newMinimum, newMaximum, silent)
        newMinimum = tonumber(newMinimum) or minimum
        newMaximum = tonumber(newMaximum) or maximum
        if newMaximum <= newMinimum then
            newMaximum = newMinimum + increment
        end
        minimum = newMinimum
        maximum = newMaximum
        self.Min = minimum
        self.Max = maximum
        self._initialized = false
        self:SetValue(self.Value, silent == true, false)
    end

    function component:SetMin(newMinimum, silent)
        self:SetRange(newMinimum, maximum, silent)
    end

    function component:SetMax(newMaximum, silent)
        self:SetRange(minimum, newMaximum, silent)
    end

    local dragging = false
    local dragType = nil
    local fillColorTween = nil
    local function setInteracting(interacting)
        if fillColorTween then
            fillColorTween:Cancel()
        end
        fillColorTween = tween(fill, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = interacting
                and Color3.fromRGB(205, 205, 205)
                or Color3.fromRGB(123, 123, 123),
        })
    end
    local function updateFromX(x, instant)
        if track.AbsoluteSize.X <= 0 then
            return
        end
        local alpha = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        component:SetValue(minimum + (maximum - minimum) * alpha, false, instant)
    end

    table.insert(self._connections, hitbox.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        dragging = true
        dragType = input.UserInputType
        setInteracting(true)
        updateFromX(input.Position.X, false)
    end))
    table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
        if not dragging then
            return
        end
        local mouseMove = dragType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        local touchMove = dragType == Enum.UserInputType.Touch
            and input.UserInputType == Enum.UserInputType.Touch
        if mouseMove or touchMove then
            updateFromX(input.Position.X, true)
        end
    end))
    table.insert(self._connections, UserInputService.InputEnded:Connect(function(input)
        if dragging and input.UserInputType == dragType then
            dragging = false
            dragType = nil
            setInteracting(false)
        end
    end))
    table.insert(self._connections, hitbox.MouseEnter:Connect(function()
        tween(track, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(51, 51, 51),
        })
    end))
    table.insert(self._connections, hitbox.MouseLeave:Connect(function()
        tween(track, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(43, 43, 43),
        })
    end))
    table.insert(self._connections, valueBox.Focused:Connect(function()
        setInteracting(true)
        tween(valueBox, 0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            TextColor3 = Color3.fromRGB(235, 235, 235),
        })
    end))
    table.insert(self._connections, valueBox.FocusLost:Connect(function()
        setInteracting(false)
        local typed = tonumber((string.gsub(valueBox.Text, ",", ".")))
        if typed then
            component:SetValue(typed, false, false)
            valueBox.Text = formatValue(component.Value)
        else
            valueBox.Text = formatValue(component.Value)
        end
        tween(valueBox, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            TextColor3 = Color3.fromRGB(166, 166, 166),
        })
    end))

    table.insert(section.Components, component)
    component:SetValue(tonumber(config.Default) or minimum, true, true)
    return component
end

function Library:CreateInput(section, config)
    assert(type(section) == "table" and section.Container, "CreateInput expects a section component")
    assert(type(config) == "table", "CreateInput expects a configuration table")
    assert(not self._destroyed, "Cannot create an input after the UI is destroyed")

    local card, stroke = self:_CreateComponentBox(section, 36, "Input")
    card.ClipsDescendants = true
    local title = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.fromOffset(94, 20),
        Text = tostring(config.Title or config.Name or "Input"),
        TextColor3 = Color3.fromRGB(190, 190, 190),
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, card)

    local inputFrame = make("Frame", {
        Name = "InputArea",
        BackgroundColor3 = Color3.fromRGB(18, 18, 18),
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Position = UDim2.fromOffset(116, 5),
        Size = UDim2.fromOffset(164, 26),
        ZIndex = 7,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, inputFrame)

    local textBox = make("TextBox", {
        Name = "TextBox",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        ),
        PlaceholderColor3 = Color3.fromRGB(91, 91, 91),
        PlaceholderText = tostring(config.Placeholder or "Type here..."),
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        Text = tostring(config.Default or ""),
        TextColor3 = Color3.fromRGB(190, 190, 190),
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.None,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 8,
    }, inputFrame)
    make("UIPadding", {
        PaddingLeft = UDim.new(0, 9),
        PaddingRight = UDim.new(0, 9),
    }, textBox)
    local inputStroke = make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(45, 45, 45),
        Thickness = 1,
        Transparency = 0.75,
    }, inputFrame)

    local component = {
        Card = card,
        Stroke = stroke,
        Title = title,
        InputArea = inputFrame,
        TextBox = textBox,
        Section = section,
        Value = textBox.Text,
        Callback = config.Callback,
    }

    function component:SetValue(value, silent)
        value = tostring(value or "")
        self.Value = value
        textBox.Text = value
        if not silent and type(self.Callback) == "function" then
            local _ok, _err = pcall(self.Callback, value); if not _ok then warn(_err) end
        end
    end

    function component:GetValue()
        return self.Value
    end

    table.insert(self._connections, textBox.Focused:Connect(function()
        tween(card, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(17, 17, 17),
        })
        tween(inputStroke, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Color = Color3.fromRGB(82, 82, 82),
            Transparency = 0.35,
        })
    end))
    table.insert(self._connections, textBox.FocusLost:Connect(function()
        component:SetValue(textBox.Text)
        tween(card, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(13, 13, 13),
        })
        tween(inputStroke, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Color = Color3.fromRGB(45, 45, 45),
            Transparency = 0.75,
        })
    end))

    table.insert(section.Components, component)
    return component
end

function Library:CreateButton(section, config)
    assert(type(section) == "table" and section.Container, "CreateButton expects a section component")
    assert(type(config) == "table", "CreateButton expects a configuration table")
    assert(not self._destroyed, "Cannot create a button after the UI is destroyed")

    local card, stroke = self:_CreateComponentBox(section, 36, "Button")
    local button = make("TextButton", {
        Name = "Button",
        Active = true,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -24, 1, 0),
        Text = tostring(config.Name or config.Title or "Button"),
        TextColor3 = Color3.fromRGB(190, 190, 190),
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 7,
    }, card)

    local component = {
        Card = card,
        Stroke = stroke,
        Title = button,
        Button = button,
        Section = section,
        Callback = config.Callback,
    }

    function component:SetName(name)
        button.Text = tostring(name or "Button")
    end

    table.insert(self._connections, button.Activated:Connect(function()
        tween(card, 0.08, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(26, 26, 26),
        })
        task.delay(0.09, function()
            if not self._destroyed and card.Parent then
                tween(card, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
                    BackgroundColor3 = Color3.fromRGB(17, 17, 17),
                })
            end
        end)
        if type(component.Callback) == "function" then
            task.spawn(component.Callback)
        end
    end))
    table.insert(self._connections, button.MouseEnter:Connect(function()
        tween(card, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(17, 17, 17),
        })
        tween(stroke, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.46,
        })
    end))
    table.insert(self._connections, button.MouseLeave:Connect(function()
        tween(card, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(13, 13, 13),
        })
        tween(stroke, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.72,
        })
    end))

    table.insert(section.Components, component)
    return component
end

function Library:CreateComment(section, config)
    assert(type(section) == "table" and section.Container, "CreateComment expects a section component")
    assert(type(config) == "table", "CreateComment expects a configuration table")
    assert(not self._destroyed, "Cannot create a comment after the UI is destroyed")

    local card, stroke = self:_CreateComponentBox(section, 34, "Comment")

    local textLabel = make("TextLabel", {
        Name = "Text",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(12, 7),
        Size = UDim2.new(1, -24, 0, 20),
        Text = tostring(config.Text or config.Name or "Comment"),
        TextColor3 = Color3.fromRGB(130, 130, 130),
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, card)

    local component = {
        Card = card,
        Stroke = stroke,
        Title = textLabel,
        Text = textLabel,
        Section = section,
        NoBox = false,
    }

    function component:SetText(text)
        textLabel.Text = tostring(text or "")
    end

    table.insert(section.Components, component)
    return component
end

function Library:CreateLargeText(section, config)
    assert(type(section) == "table" and section.Container, "CreateLargeText expects a section component")
    assert(type(config) == "table", "CreateLargeText expects a configuration table")
    assert(not self._destroyed, "Cannot create large text after the UI is destroyed")

    local currentHeight = 36
    local secWidth = section.Width or 292
    local innerWidth = secWidth - 24
    local card, stroke = self:_CreateComponentBox(section, currentHeight, "LargeText")
    local textLabel = make("TextLabel", {
        Name = "Text",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(12, 9),
        Size = UDim2.fromOffset(innerWidth, 18),
        Text = tostring(config.Text or "Large text"),
        TextColor3 = Color3.fromRGB(145, 145, 145),
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 6,
    }, card)

    local component = {
        Card = card,
        Stroke = stroke,
        Title = textLabel,
        Text = textLabel,
        Section = section,
        NoBox = false,
        Height = currentHeight,
    }

    local winRef = self
    local function resizeToText()
        local w = section.Width or 292
        local iw = w - 24
        local bounds = TextService:GetTextSize(
            textLabel.Text,
            textLabel.TextSize,
            Enum.Font.Roboto,
            Vector2.new(iw, 10000)
        )
        local newHeight = math.max(36, math.ceil(bounds.Y) + 18)
        if newHeight == currentHeight then
            textLabel.Size = UDim2.fromOffset(iw, newHeight - 18)
            return
        end
        currentHeight = newHeight
        component.Height = newHeight
        card.Size = UDim2.fromOffset(w, newHeight)
        textLabel.Size = UDim2.fromOffset(iw, newHeight - 18)
        winRef:_RecalcSection(section)
    end

    function component:SetText(text)
        textLabel.Text = tostring(text or "")
        resizeToText()
    end

    table.insert(section.Components, component)
    resizeToText()
    return component
end

function Library:_ResizeComponent(section, card, newHeight)
    local width = section.Width or 292
    if card.Size.Y.Offset ~= newHeight or card.Size.X.Offset ~= width then
        card.Size = UDim2.fromOffset(width, newHeight)
    end
    self:_RecalcSection(section)
end

local function regularFont(weight)
    return Font.new("rbxasset://fonts/families/Roboto.json", weight or Enum.FontWeight.Regular, Enum.FontStyle.Normal)
end

function Library:CreateDropdown(section, config)
    assert(type(section) == "table" and section.Container, "CreateDropdown expects a section component")
    assert(type(config) == "table", "CreateDropdown expects a configuration table")
    assert(not self._destroyed, "Cannot create a dropdown after the UI is destroyed")

    local window = self
    local multi = config.Multi == true
    local ROW, MAX_LIST = 29, 232
    local card, stroke = self:_CreateComponentBox(section, 36, "Dropdown")

    local title = make("TextLabel", {
        Name = "Title", BackgroundTransparency = 1, FontFace = regularFont(Enum.FontWeight.Medium),
        Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(112, 20),
        Text = tostring(config.Title or config.Text or "Dropdown"),
        TextColor3 = Color3.fromRGB(190, 190, 190), TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
    }, card)
    local summary = make("TextLabel", {
        Name = "Summary", BackgroundTransparency = 1, FontFace = regularFont(),
        Position = UDim2.fromOffset(126, 8), Size = UDim2.fromOffset(132, 20),
        Text = "None", TextColor3 = Color3.fromRGB(122, 122, 122), TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 7,
    }, card)
    local arrow = make("Frame", {
        Name = "Arrow", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(264, 11), Size = UDim2.fromOffset(14, 14), ZIndex = 7,
    }, card)
    for _, spec in ipairs({{0.35, 45}, {0.65, -45}}) do
        local bar = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(155, 155, 155),
            BorderSizePixel = 0, Position = UDim2.fromScale(spec[1], 0.5), Rotation = spec[2],
            Size = UDim2.fromOffset(7, 2), ZIndex = 8,
        }, arrow)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
    end
    local headerButton = make("TextButton", {
        Name = "HeaderButton", Active = true, AutoButtonColor = false, BackgroundTransparency = 1,
        BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Text = "", ZIndex = 9,
    }, card)

    local popup = make("Frame", {
        Name = "DropdownPopup", Active = true, BackgroundColor3 = Color3.fromRGB(13, 13, 13),
        BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
        Size = UDim2.fromOffset(292, 0), Visible = false, ZIndex = 100,
    }, self.ScreenGui)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, popup)
    self._scaled[make("UIScale", {Scale = self.Scale}, popup)] = true
    local popupStroke = make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.fromRGB(38, 38, 38),
        Thickness = 1, Transparency = 1,
    }, popup)
    local popupShadow = make("UIShadow", {
        Name = "UIShadow", BlurRadius = UDim.new(0, 18), Color = Color3.new(0, 0, 0), Enabled = true,
        Inset = false, Mode = "Shape", Offset = UDim2.fromOffset(0, 2),
        ShowBehindParent = true, Spread = UDim2.fromOffset(0, 0), Transparency = 1, ZIndex = -1,
    }, popup)

    local search = make("TextBox", {
        Name = "Search", BackgroundColor3 = Color3.fromRGB(20, 20, 20), BackgroundTransparency = 0,
        BorderSizePixel = 0, ClearTextOnFocus = false, FontFace = regularFont(),
        PlaceholderColor3 = Color3.fromRGB(95, 95, 95), PlaceholderText = "Search...",
        Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(280, 26), Text = "",
        TextColor3 = Color3.fromRGB(200, 200, 200), TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, Visible = false, ZIndex = 102,
    }, popup)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, search)
    make("UIPadding", {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}, search)

    local list = make("ScrollingFrame", {
        Name = "Options", Active = true, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 1, 0),
        ScrollBarImageColor3 = Color3.fromRGB(70, 70, 70), ScrollBarThickness = 3,
        ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 101,
    }, popup)
    make("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, list)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
        PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6),
    }, list)

    local component = {
        Card = card, Stroke = stroke, Title = title, ValueBox = summary, Arrow = arrow,
        HeaderButton = headerButton, Popup = popup, PopupStroke = popupStroke, PopupShadow = popupShadow,
        Section = section, Options = {}, Multi = multi, Entries = {}, Open = false,
        Callback = config.Callback, Placeholder = config.Placeholder, _popupGeneration = 0,
    }
    local selected = {}
    local lookup = {}
    local popupHeight = 0

    local function isSelected(name)
        return table.find(selected, name) ~= nil
    end

    local function paintRow(name)
        local entry = component.Entries[name]
        if not entry then return end
        local chosen = isSelected(name)
        tween(entry.Row, 0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundTransparency = chosen and 0.68 or 1,
        })
        tween(entry.Label, 0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            TextColor3 = chosen and Color3.fromRGB(215, 215, 215) or Color3.fromRGB(160, 160, 160),
        })
        if entry.Check then
            entry.Check.BackgroundTransparency = chosen and 0 or 1
        end
    end

    local function updateSummary()
        if #selected == 0 then
            summary.Text = tostring(component.Placeholder or "None")
        else
            summary.Text = table.concat(selected, ", ")
        end
    end

    local function currentValue()
        if multi then return table.clone(selected) end
        return selected[1]
    end

    local function fire(silent)
        updateSummary()
        if not silent and type(component.Callback) == "function" then
            local _ok, _err = pcall(component.Callback, currentValue()); if not _ok then warn(_err) end
        end
    end

    local function applyFilter()
        local query = string.lower(search.Text)
        for name, entry in pairs(component.Entries) do
            entry.Row.Visible = query == "" or string.find(string.lower(name), query, 1, true) ~= nil
        end
        list.CanvasPosition = Vector2.zero
    end

    local function layoutPopup()
        local useSearch = #component.Options > 6
        search.Visible = useSearch
        local top = useSearch and 36 or 0
        list.Position = UDim2.fromOffset(0, top)
        list.Size = UDim2.new(1, 0, 1, -top)
        popupHeight = math.min(#component.Options * (ROW) + 8, MAX_LIST) + top
        if #component.Options == 0 then popupHeight = 34 end
    end

    local function rebuild(options)
        for _, entry in pairs(component.Entries) do
            entry.Row:Destroy()
        end
        table.clear(component.Entries)
        table.clear(lookup)
        component.Options = {}
        for _, option in ipairs(type(options) == "table" and options or {}) do
            local name = tostring(option)
            if not lookup[name] then
                lookup[name] = true
                table.insert(component.Options, name)
            end
        end
        for index, name in ipairs(component.Options) do
            local row = make("TextButton", {
                Name = "Option", Active = true, AutoButtonColor = false,
                BackgroundColor3 = Color3.fromRGB(26, 26, 26), BackgroundTransparency = 1,
                BorderSizePixel = 0, LayoutOrder = index, Size = UDim2.new(1, -2, 0, 27),
                Text = "", ZIndex = 102,
            }, list)
            make("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
            local label = make("TextLabel", {
                Name = "Label", BackgroundTransparency = 1, FontFace = regularFont(),
                Position = UDim2.fromOffset(multi and 28 or 10, 3), Size = UDim2.new(1, multi and -38 or -20, 1, -6),
                Text = name, TextColor3 = Color3.fromRGB(160, 160, 160), TextSize = 13,
                TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 103,
            }, row)
            local check
            if multi then
                local box = make("Frame", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 7),
                    Size = UDim2.fromOffset(13, 13), ZIndex = 103,
                }, row)
                make("UICorner", {CornerRadius = UDim.new(0, 3)}, box)
                make("UIStroke", {Color = Color3.fromRGB(90, 90, 90), Thickness = 1}, box)
                check = make("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(210, 210, 210),
                    BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(7, 7), ZIndex = 104,
                }, box)
                make("UICorner", {CornerRadius = UDim.new(0, 2)}, check)
            end
            local entry = {Row = row, Label = label, Check = check}
            component.Entries[name] = entry
            table.insert(window._connections, row.Activated:Connect(function()
                if multi then
                    local position = table.find(selected, name)
                    if position then table.remove(selected, position) else table.insert(selected, name) end
                    paintRow(name)
                    fire(false)
                else
                    if selected[1] == name then
                        component:SetOpen(false)
                        return
                    end
                    local previous = selected[1]
                    selected[1] = name
                    if previous then paintRow(previous) end
                    paintRow(name)
                    fire(false)
                    component:SetOpen(false)
                end
            end))
            table.insert(window._connections, row.MouseEnter:Connect(function()
                if not isSelected(name) then
                    tween(row, 0.12, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundTransparency = 0.86})
                end
            end))
            table.insert(window._connections, row.MouseLeave:Connect(function()
                tween(row, 0.14, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
                    BackgroundTransparency = isSelected(name) and 0.68 or 1,
                })
            end))
            paintRow(name)
        end
        layoutPopup()
        applyFilter()
    end

    function component:GetValue()
        return currentValue()
    end
    function component:GetValues()
        return table.clone(selected)
    end

    function component:SetValue(value, silent)
        local previous = table.clone(selected)
        table.clear(selected)
        if multi then
            if type(value) == "table" then
                for key, item in pairs(value) do
                    local name = type(key) == "number" and tostring(item) or (item == true and tostring(key) or nil)
                    if name and not table.find(selected, name) then table.insert(selected, name) end
                end
            elseif value ~= nil then
                table.insert(selected, tostring(value))
            end
        elseif type(value) == "table" then
            if value[1] ~= nil then selected[1] = tostring(value[1]) end
        elseif value ~= nil then
            selected[1] = tostring(value)
        end
        for _, name in ipairs(previous) do paintRow(name) end
        for _, name in ipairs(selected) do paintRow(name) end
        fire(silent)
    end
    component.SetValues = component.SetValue

    function component:SetOptions(options)
        rebuild(options)
        for index = #selected, 1, -1 do
            if not lookup[selected[index]] then table.remove(selected, index) end
        end
        for _, name in ipairs(selected) do paintRow(name) end
        updateSummary()
        if self.Open then
            popup.Size = UDim2.fromOffset(292, popupHeight)
        end
    end
    component.Refresh = component.SetOptions

    local function popupPosition(gap)
        local absolute = card.AbsolutePosition
        local y = absolute.Y + card.AbsoluteSize.Y + (gap or 6)
        local camera = workspace.CurrentCamera
        local viewportHeight = camera and camera.ViewportSize.Y or 10000
        local scaledHeight = popupHeight * window.Scale
        if y + scaledHeight > viewportHeight then y = absolute.Y - scaledHeight - (gap or 6) end
        return UDim2.fromOffset(absolute.X, y)
    end

    function component:SetOpen(open)
        open = open == true
        if self.Open == open then return end
        self.Open = open
        self._popupGeneration += 1
        local generation = self._popupGeneration
        if open then
            search.Text = ""
            applyFilter()
            popup.Visible = true
            popup.Position = popupPosition(2)
            popup.Size = UDim2.fromOffset(292, 0)
            popup.BackgroundTransparency = 1
            tween(popup, 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                Position = popupPosition(6), Size = UDim2.fromOffset(292, popupHeight), BackgroundTransparency = 0,
            })
            tween(popupStroke, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {Transparency = 0.55})
            tween(popupShadow, 0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {Transparency = 0.5})
            tween(arrow, 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {Rotation = 180})
            return
        end
        search:ReleaseFocus()
        tween(popup, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
            Position = popupPosition(2), Size = UDim2.fromOffset(292, 0), BackgroundTransparency = 1,
        })
        tween(popupStroke, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {Transparency = 1})
        tween(popupShadow, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {Transparency = 1})
        tween(arrow, 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {Rotation = 0})
        task.delay(0.24, function()
            if not window._destroyed and component._popupGeneration == generation and not component.Open then
                popup.Visible = false
            end
        end)
    end

    local function pointInside(guiObject, point)
        local position, size = guiObject.AbsolutePosition, guiObject.AbsoluteSize
        return point.X >= position.X and point.X <= position.X + size.X
            and point.Y >= position.Y and point.Y <= position.Y + size.Y
    end

    table.insert(self._connections, search:GetPropertyChangedSignal("Text"):Connect(applyFilter))
    table.insert(self._connections, headerButton.Activated:Connect(function()
        component:SetOpen(not component.Open)
    end))
    table.insert(self._connections, headerButton.MouseEnter:Connect(function()
        tween(card, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundColor3 = Color3.fromRGB(17, 17, 17)})
    end))
    table.insert(self._connections, headerButton.MouseLeave:Connect(function()
        tween(card, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundColor3 = Color3.fromRGB(13, 13, 13)})
    end))
    table.insert(self._connections, UserInputService.InputBegan:Connect(function(input)
        if not component.Open then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local point = Vector2.new(input.Position.X, input.Position.Y)
        if not pointInside(card, point) and not pointInside(popup, point) then component:SetOpen(false) end
    end))
    table.insert(self._connections, card:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
        if component.Open then popup.Position = popupPosition(6) end
    end))

    table.insert(section.Components, component)
    rebuild(config.Options)
    component:SetValue(config.Default, true)
    return component
end

function Library:CreateMultiDropdown(section, config)
    config = table.clone(config or {})
    config.Multi = true
    return self:CreateDropdown(section, config)
end

function Library:CreateParagraph(section, config)
    assert(type(section) == "table" and section.Container, "CreateParagraph expects a section component")
    config = config or {}
    local card, stroke = self:_CreateComponentBox(section, 36, "Paragraph")
    local titleText = tostring(config.Title or config.Name or "")
    local title = make("TextLabel", {
        Name = "Title", BackgroundTransparency = 1, FontFace = regularFont(Enum.FontWeight.Medium),
        Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(268, 18), Text = titleText,
        TextColor3 = Color3.fromRGB(190, 190, 190), TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, card)
    local body = make("TextLabel", {
        Name = "Description", BackgroundTransparency = 1, FontFace = regularFont(),
        Position = UDim2.fromOffset(12, 28), Size = UDim2.fromOffset(268, 16),
        Text = tostring(config.Description or config.Content or config.Text or ""),
        TextColor3 = Color3.fromRGB(135, 135, 135), TextSize = 13, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 6,
    }, card)
    local component = {Card = card, Stroke = stroke, Title = title, ValueBox = body, Section = section, NoBox = false}
    local window = self

    local function resize()
        local w = section.Width or 292
        local hasTitle = title.Text ~= ""
        title.Visible = hasTitle
        local top = hasTitle and 28 or 9
        body.Position = UDim2.fromOffset(12, top)
        local bounds = TextService:GetTextSize(body.Text, 13, Enum.Font.Roboto, Vector2.new(w - 30, 10000))
        local textHeight = body.Text == "" and 0 or math.ceil(bounds.Y) + 2
        body.Size = UDim2.fromOffset(w - 24, textHeight)
        window:_ResizeComponent(section, card, math.max(36, top + textHeight + 9))
    end

    function component:SetDescription(text)
        body.Text = tostring(text or "")
        resize()
    end
    function component:SetTitle(text)
        title.Text = tostring(text or "")
        resize()
    end
    function component:GetValue()
        return body.Text
    end
    component.SetValue = component.SetDescription

    table.insert(section.Components, component)
    resize()
    return component
end

function Library:CreateKeybind(section, config)
    assert(type(section) == "table" and section.Container, "CreateKeybind expects a section component")
    config = config or {}
    local card, stroke = self:_CreateComponentBox(section, 36, "Keybind")
    local title = make("TextLabel", {
        Name = "Title", BackgroundTransparency = 1, FontFace = regularFont(Enum.FontWeight.Medium),
        Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(170, 20),
        Text = tostring(config.Title or config.Name or "Keybind"),
        TextColor3 = Color3.fromRGB(190, 190, 190), TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, card)
    local keyButton = make("TextButton", {
        Name = "Key", AnchorPoint = Vector2.new(1, 0.5), AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(22, 22, 22), BorderSizePixel = 0, FontFace = regularFont(Enum.FontWeight.Medium),
        Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(92, 24), Text = "None",
        TextColor3 = Color3.fromRGB(170, 170, 170), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, keyButton)

    local component = {Card = card, Stroke = stroke, Title = title, ValueBox = keyButton, Section = section,
        Value = nil, Callback = config.Callback, OnPressed = config.OnPressed}
    local capturing = false

    function component:SetValue(value, silent)
        local name = typeof(value) == "EnumItem" and value.Name or (value ~= nil and tostring(value) or nil)
        if name then
            local ok, key = pcall(function() return Enum.KeyCode[name] end)
            if not ok or not key then return end
        end
        self.Value = name
        keyButton.Text = name or "None"
        if not silent and type(self.Callback) == "function" then local _ok, _err = pcall(self.Callback, name); if not _ok then warn(_err) end end
    end
    function component:GetValue()
        return self.Value
    end

    table.insert(self._connections, keyButton.Activated:Connect(function()
        capturing = not capturing
        keyButton.Text = capturing and "..." or (component.Value or "None")
    end))
    table.insert(self._connections, UserInputService.InputBegan:Connect(function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if capturing then
            capturing = false
            if input.KeyCode == Enum.KeyCode.Escape then
                keyButton.Text = component.Value or "None"
            else
                component:SetValue(input.KeyCode)
            end
            return
        end
        if processed or UserInputService:GetFocusedTextBox() then return end
        if component.Value and input.KeyCode.Name == component.Value and type(component.OnPressed) == "function" then
            task.spawn(component.OnPressed)
        end
    end))

    table.insert(section.Components, component)
    component:SetValue(config.Default, true)
    return component
end

function Library:CreateColorPicker(section, config)
    assert(type(section) == "table" and section.Container, "CreateColorPicker expects a section component")
    config = config or {}
    local palette = {
        Color3.fromRGB(255, 255, 255), Color3.fromRGB(237, 66, 69), Color3.fromRGB(250, 166, 26),
        Color3.fromRGB(254, 231, 92), Color3.fromRGB(87, 242, 135), Color3.fromRGB(88, 101, 242),
        Color3.fromRGB(235, 69, 158), Color3.fromRGB(0, 0, 0),
    }
    local card, stroke = self:_CreateComponentBox(section, 36, "ColorPicker")
    local title = make("TextLabel", {
        Name = "Title", BackgroundTransparency = 1, FontFace = regularFont(Enum.FontWeight.Medium),
        Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(200, 20),
        Text = tostring(config.Title or config.Name or "Color"),
        TextColor3 = Color3.fromRGB(190, 190, 190), TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, card)
    local swatch = make("TextButton", {
        Name = "Swatch", AnchorPoint = Vector2.new(1, 0.5), AutoButtonColor = false, BorderSizePixel = 0,
        Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(38, 20), Text = "", ZIndex = 8,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, swatch)
    make("UIStroke", {Color = Color3.fromRGB(60, 60, 60), Thickness = 1}, swatch)
    local component = {Card = card, Stroke = stroke, Title = title, Section = section, Callback = config.Callback}
    local index = 1

    function component:SetValue(color, silent)
        if typeof(color) ~= "Color3" then return end
        self.Value = color
        swatch.BackgroundColor3 = color
        if not silent and type(self.Callback) == "function" then local _ok, _err = pcall(self.Callback, color); if not _ok then warn(_err) end end
    end
    function component:GetValue()
        return self.Value
    end
    table.insert(self._connections, swatch.Activated:Connect(function()
        index = index % #palette + 1
        component:SetValue(palette[index])
    end))

    table.insert(section.Components, component)
    component:SetValue(typeof(config.Default) == "Color3" and config.Default or palette[1], true)
    return component
end

function Library:_AnimateSections(tab)
    self._sectionAnimationGeneration += 1
    local generation = self._sectionAnimationGeneration
    local startDelay = self._windowReady and 0.03 or 0.72

    tab.Page.CanvasPosition = Vector2.zero

    for _, section in ipairs(tab.Sections) do
        section._animatingZero = true
        section.Frame.Size = UDim2.fromOffset(section.Width or 292, 0)
        section.Icon.ImageTransparency = 1
        section.Title.TextTransparency = 1
        for _, component in ipairs(section.Components) do
            component.Card.BackgroundTransparency = 1
            component.Stroke.Transparency = 1
            component.Title.TextTransparency = 1
            if component.Track then
                component.Track.BackgroundTransparency = 1
            end
            if component.Knob then
                component.Knob.BackgroundTransparency = 1
            end
            if component.KnobCenter then
                component.KnobCenter.BackgroundTransparency = 1
            end
            if component.KnobShadow then
                component.KnobShadow.Transparency = 1
            end
            if component.ValueBox then
                component.ValueBox.TextTransparency = 1
            end
        end
    end

    for index, section in ipairs(tab.Sections) do
        task.delay(startDelay + (index - 1) * 0.075, function()
            if self._destroyed
                or generation ~= self._sectionAnimationGeneration
                or self.SelectedTab ~= tab
                or not section.Frame.Parent then
                return
            end

            section._animatingZero = false
            tween(
                section.Frame,
                0.38,
                Enum.EasingStyle.Quint,
                Enum.EasingDirection.Out,
                {
                    Size = UDim2.fromOffset(section.Width or 292, section.Height),
                }
            )
            tween(
                section.Icon,
                0.28,
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out,
                {ImageTransparency = 0}
            )
            tween(
                section.Title,
                0.3,
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out,
                {TextTransparency = 0}
            )
            for componentIndex, child in ipairs(section.Components) do
                task.delay((componentIndex - 1) * 0.045, function()
                    if self._destroyed or generation ~= self._sectionAnimationGeneration then
                        return
                    end
                    tween(child.Card, 0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                        BackgroundTransparency = child.NoBox and 1 or 0,
                    })
                    tween(child.Stroke, 0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                        Transparency = child.NoBox and 1 or 0.72,
                    })
                    tween(child.Title, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                        TextTransparency = 0,
                    })
                    if child.Track then
                        tween(child.Track, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            BackgroundTransparency = 0,
                        })
                    end
                    if child.Knob then
                        tween(child.Knob, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            BackgroundTransparency = 0,
                        })
                    end
                    if child.KnobCenter then
                        tween(child.KnobCenter, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            BackgroundTransparency = 0,
                        })
                    end
                    if child.KnobShadow then
                        tween(child.KnobShadow, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            Transparency = 0.72,
                        })
                    end
                    if child.ValueBox then
                        tween(child.ValueBox, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            TextTransparency = 0,
                        })
                    end
                end)
            end
        end)
    end
end

function Library:SelectTab(component, instant)
    if self._destroyed or self.SelectedTab == component then
        return
    end
    if component._parentMenu and component._collapsed then
        pcall(component._parentMenu.SetExpanded, true)
    end

    if self.SelectedTab and self.SelectedTab.Page then
        for _, section in ipairs(self.SelectedTab.Sections) do
            for _, child in ipairs(section.Components) do
                if child.Open and child.SetOpen then
                    child:SetOpen(false)
                end
            end
        end
        self.SelectedTab.Page.Visible = false
    end
    component.Page.Visible = true
    self.SelectedTab = component
    self:_AnimateSections(component)

    local indent = component._indent or 0
    local target = UDim2.fromOffset(8 + indent, 4 + component.RowOffset)
    self.SelectionBox.Size = UDim2.fromOffset(143 - indent, 32)
    if self._selectionTween then
        self._selectionTween:Cancel()
        self._selectionTween = nil
    end

    self.SelectionBox.Visible = true
    if instant then
        self.SelectionBox.Position = target
        self.SelectionBox.BackgroundTransparency = 0.68
    else
        self.SelectionBox.BackgroundTransparency = 0.46
        self._selectionTween = tween(
            self.SelectionBox,
            0.52,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.InOut,
            {
                Position = target,
                BackgroundTransparency = 0.68,
            }
        )
    end
end

function Library:_FilterTabs(query)
    local normalized = string.lower(tostring(query or ""))
    local visibleTabs = {}

    for _, component in ipairs(self.Tabs) do
        local matches = (normalized == ""
            or string.find(string.lower(component.Label.Text), normalized, 1, true) ~= nil)
            and not (normalized == "" and component._collapsed == true)

        component.Icon.Visible = matches
        component.Label.Visible = matches
        component.Button.Visible = matches

        if matches then
            local rowOffset = #visibleTabs * 38
            local indent = component._indent or 0
            component.RowOffset = rowOffset
            component.Icon.Position = UDim2.fromOffset(17 + indent, 8 + rowOffset)
            component.Label.Position = UDim2.fromOffset(47 + indent, 9 + rowOffset)
            component.Label.Size = UDim2.fromOffset(104 - indent, 24)
            component.Button.Position = UDim2.fromOffset(8 + indent, 4 + rowOffset)
            component.Button.Size = UDim2.fromOffset(143 - indent, 32)
            table.insert(visibleTabs, component)
        end
    end

    if self.TabList then
        self.TabList.CanvasSize = UDim2.fromOffset(0, #visibleTabs * 38 + 12)
    end

    if self.SelectedTab and self.SelectedTab.Button.Visible then
        if self._selectionTween then
            self._selectionTween:Cancel()
            self._selectionTween = nil
        end
        local selIndent = self.SelectedTab._indent or 0
        self.SelectionBox.Visible = true
        self.SelectionBox.Size = UDim2.fromOffset(143 - selIndent, 32)
        self.SelectionBox.Position = UDim2.fromOffset(8 + selIndent, 4 + self.SelectedTab.RowOffset)
    else
        if self.SelectedTab and self.SelectedTab.Page then
            self.SelectedTab.Page.Visible = false
        end
        self.SelectedTab = nil
        if visibleTabs[1] then
            self:SelectTab(visibleTabs[1], true)
        else
            self.SelectionBox.Visible = false
        end
    end
end

function Library:Build(config)
    assert(type(config) == "table", "Build expects a configuration table")
    assert(not self._destroyed, "Cannot build after the UI is destroyed")

    local creators = {
        Toggle = "CreateToggle",
        Slider = "CreateSlider",
        Input = "CreateInput",
        Button = "CreateButton",
        Comment = "CreateComment",
        LargeText = "CreateLargeText",
        Dropdown = "CreateDropdown",
    }

    local function copyValue(value, index)
        if type(value) == "string" then
            return (string.gsub(value, "{i}", tostring(index)))
        end
        if type(value) ~= "table" then
            return value
        end
        local copied = {}
        for key, nestedValue in pairs(value) do
            copied[key] = copyValue(nestedValue, index)
        end
        return copied
    end

    local function createComponents(section, components, sectionIndex)
        for _, definition in ipairs(type(components) == "table" and components or {}) do
            local componentType = tostring(definition.Type or "")
            local methodName = creators[componentType]
            assert(methodName, "Unknown component type: " .. componentType)
            local amount = math.max(1, math.floor(tonumber(definition.Amount) or 1))
            for componentIndex = 1, amount do
                local componentConfig = {}
                for key, value in pairs(definition) do
                    if key ~= "Type" and key ~= "Amount" then
                        local replacementIndex = amount > 1 and componentIndex or sectionIndex
                        componentConfig[key] = copyValue(value, replacementIndex)
                    end
                end
                self[methodName](self, section, componentConfig)
            end
        end
    end

    for _, tabDefinition in ipairs(type(config.Tabs) == "table" and config.Tabs or {}) do
        local tab = self:CreateTab(tabDefinition)
        local explicitSections = tabDefinition.Sections
        if type(explicitSections) == "table" and #explicitSections > 0 then
            for sectionIndex, definition in ipairs(explicitSections) do
                local sectionConfig = copyValue(definition, sectionIndex)
                local section = self:CreateSection(tab, sectionConfig)
                createComponents(section, definition.Components, sectionIndex)
            end
        else
            local sectionCount = math.max(
                0,
                math.floor(tonumber(tabDefinition.SectionCount or config.SectionCount) or 0)
            )
            local template = tabDefinition.SectionTemplate or config.SectionTemplate or {}
            for sectionIndex = 1, sectionCount do
                local sectionConfig = copyValue(template, sectionIndex)
                if string.lower(tostring(sectionConfig.Side or "")) == "alternate" then
                    sectionConfig.Side = sectionIndex % 2 == 1 and "Left" or "Right"
                end
                if not sectionConfig.Icon or sectionConfig.Icon == "" then
                    sectionConfig.Icon = tabDefinition.Icon
                end
                local section = self:CreateSection(tab, sectionConfig)
                createComponents(section, template.Components, sectionIndex)
            end
        end
    end

    if self.Tabs[1] then
        self:SelectTab(self.Tabs[1], true)
    end
    return self
end

function Library:SetMinimized(minimized)
    if self._destroyed then
        return
    end

    minimized = minimized == true
    if self.Minimized == minimized then
        return
    end
    self.Minimized = minimized

    if minimized then
        if self.MiniMenuOpen then
            self:SetMiniMenu(false)
        end
        for _, tab in ipairs(self.Tabs) do
            for _, section in ipairs(tab.Sections) do
                for _, component in ipairs(section.Components) do
                    if component.Open and component.SetOpen then
                        component:SetOpen(false)
                    end
                end
            end
        end
    end

    self:_AnimateWindow(minimized)
    self.FloatingButton.Text = ""
    if self._ncLogoImage then
        self._ncLogoImage.Visible = true
        self._ncLogoImage.ImageTransparency = minimized and 0.45 or 0
    end
    if self._ncFloatingStroke then
        self._ncFloatingStroke.Color = minimized and Color3.fromRGB(85, 85, 85) or Color3.fromRGB(70, 210, 245)
    end
    tween(self.FloatingButton, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
        BackgroundColor3 = Color3.fromRGB(10, 10, 10),
    })
end

-- Keeps the whole pill (and the tab hanging off its right edge) inside the screen, while dragging and
-- whenever the screen size changes. Skipped until the gui has a real size.
function Library:_ClampPill()
    local pill, gui = self.FloatingButton, self.PillGui
    if self._destroyed or not (pill and gui) then
        return
    end
    local area = gui.AbsoluteSize
    if not (area and area.X and area.X > 0 and area.Y > 0) then
        return
    end
    local TAB_REACH = 27
    local width, height = pill.Size.X.Offset, pill.Size.Y.Offset
    local position = pill.Position
    local x = position.X.Scale * area.X + position.X.Offset
    local y = position.Y.Scale * area.Y + position.Y.Offset
    local clampedX = math.clamp(x, width / 2, math.max(width / 2, area.X - width / 2 - TAB_REACH))
    local clampedY = math.clamp(y, 0, math.max(0, area.Y - height))
    if math.abs(clampedX - x) > 0.5 or math.abs(clampedY - y) > 0.5 then
        pill.Position = UDim2.new(0, clampedX, 0, clampedY)
    end
end

-- Collapses the pill to just the round logo (the "<" tab becomes ">"), or opens it again.
function Library:SetPillCollapsed(collapsed)
    if self._destroyed or not self.FloatingButton then
        return
    end
    collapsed = collapsed == true
    if self.PillCollapsed == collapsed then
        return
    end
    self.PillCollapsed = collapsed
    self._pillAnimation = (self._pillAnimation or 0) + 1
    local animation = self._pillAnimation

    local pill = self.FloatingButton
    local contents = {
        status = pill:FindFirstChild("NCPillStatus"),
        stats = pill:FindFirstChild("NCPillStats"),
        dot = pill:FindFirstChild("NCPillDot"),
    }
    local logo, fallback = pill:FindFirstChild("NCFloatingLogo"), pill:FindFirstChild("NCFloatingLogoFallback")
    local corner = pill:FindFirstChildOfClass("UICorner")
    local chevron = pill:FindFirstChild("NCPillChevron")
    local FADE = 0.12

    local function fadeContents(transparency)
        if contents.status then
            tween(contents.status, FADE, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {TextTransparency = transparency})
        end
        if contents.stats then
            tween(contents.stats, FADE, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {TextTransparency = transparency})
        end
        if contents.dot then
            tween(contents.dot, FADE, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundTransparency = transparency})
        end
    end
    local function setContentsVisible(visible)
        for _, node in pairs(contents) do
            node.Visible = visible
        end
    end

    local logoPosition = collapsed and UDim2.fromOffset(5, 5) or UDim2.fromOffset(8, 5)
    tween(pill, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
        Size = collapsed and UDim2.fromOffset(32, 32) or UDim2.fromOffset(270, 32),
    })
    if corner then
        tween(corner, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
            CornerRadius = UDim.new(0, collapsed and 16 or 8),
        })
    end
    if logo then
        tween(logo, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {Position = logoPosition})
    end
    if fallback then
        tween(fallback, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {Position = logoPosition})
    end

    local top = chevron and chevron:FindFirstChild("NCChevronTop")
    local bottom = chevron and chevron:FindFirstChild("NCChevronBottom")
    if top and bottom then
        if collapsed then
            top.Rotation, top.Position = 45, UDim2.fromOffset(11.17, 13.17)
            bottom.Rotation, bottom.Position = -45, UDim2.fromOffset(11.17, 18.83)
        else
            top.Rotation, top.Position = -45, UDim2.fromOffset(10.83, 13.17)
            bottom.Rotation, bottom.Position = 45, UDim2.fromOffset(10.83, 18.83)
        end
    end

    if collapsed then
        fadeContents(1)
        task.delay(FADE + 0.02, function()
            if not self._destroyed and self._pillAnimation == animation then
                setContentsVisible(false)
            end
        end)
    else
        setContentsVisible(true)
        task.delay(0.16, function()
            if not self._destroyed and self._pillAnimation == animation then
                fadeContents(0)
            end
        end)
    end
    task.delay(0.34, function()
        if not self._destroyed and self._pillAnimation == animation then
            self:_ClampPill()
        end
    end)
end

-- Minimize shows the floating pill and shrinks the window toward it and hides it at the end; restore grows it back out
-- of the pill to where it was. Until the entrance animation has finished, or when the pill is missing, it
-- falls back to the old instant show/hide. Every call bumps a counter so a quick second press cancels the
-- first animation's hide/finish step.
function Library:_AnimateWindow(minimized)
    local window, scale, pill = self.Window, self.WindowScale, self.FloatingButton
    self._windowAnimation = (self._windowAnimation or 0) + 1
    local animation = self._windowAnimation
    -- The pill is only on screen while the window is minimized: minimizing shows it at once (the window
    -- shrinks into it), opening hides it at once.
    if pill then
        pill.Visible = minimized
    end
    if not (self._windowReady and scale and pill) then
        window.Visible = not minimized
        return
    end

    local HIDDEN_SCALE = 0.04
    -- The pill's gui ignores the top-bar inset but the window's does not, so shift by the inset to land on the pill.
    local hasInset, inset = pcall(function()
        return game:GetService("GuiService"):GetGuiInset()
    end)
    local insetY = hasInset and inset and type(inset.Y) == "number" and inset.Y or 0
    local pillPosition = pill.Position
    local pillCenter = UDim2.new(pillPosition.X.Scale, pillPosition.X.Offset, pillPosition.Y.Scale, pillPosition.Y.Offset + 16 - insetY)
    if minimized then
        if self._windowHome == nil then
            self._windowHome = window.Position
        end
        tween(window, 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {Position = pillCenter})
        tween(scale, 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {Scale = HIDDEN_SCALE})
        task.delay(0.28, function()
            if not self._destroyed and self._windowAnimation == animation then
                window.Visible = false
            end
        end)
        return
    end

    local home = self._windowHome or window.Position
    if not window.Visible then
        window.Position = pillCenter
        scale.Scale = HIDDEN_SCALE
        window.Visible = true
    end
    tween(window, 0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {Position = home})
    tween(scale, 0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {Scale = self.Scale})
    task.delay(0.42, function()
        if not self._destroyed and self._windowAnimation == animation then
            window.Position = home
            scale.Scale = self.Scale
            self._windowHome = nil
        end
    end)
end

function Library:ToggleMinimized()
    self:SetMinimized(not self.Minimized)
end

function Library:SetVisible(visible)
    if not self._destroyed then
        self:SetMinimized(not visible)
    end
end

function Library:Destroy()
    if self._destroyed then
        return
    end
    self._destroyed = true
    for _, connection in ipairs(self._connections) do
        connection:Disconnect()
    end
    table.clear(self._connections)
    if self.PillGui then
        self.PillGui:Destroy()
    end
    if self.ScreenGui then
        self.ScreenGui:Destroy()
    end
end

getgenv().LowyxUILibrary = Library

local ICONS = {
    swords = "rbxassetid://115261723592673", inventory_2 = "rbxassetid://103242000057395",
    person = "rbxassetid://85395556694556", settings = "rbxassetid://128930190321067",
    target = "rbxassetid://73370190905782", smart_toy = "rbxassetid://125680982680567",
    dashboard = "rbxassetid://73140481876812", visibility = "rbxassetid://118778023445223",
    palette = "rbxassetid://128276310382500", travel_explore = "rbxassetid://88317151770145",
    skull = "rbxassetid://82073762701825", trophy = "rbxassetid://91128039959175",
    bolt = "rbxassetid://115510229149037", apparel = "rbxassetid://103754599886158",
    info = "rbxassetid://126009970699961", map = "rbxassetid://92469146308685",
    sailing = "rbxassetid://86887238587096", phishing = "rbxassetid://100508200656394",
    storefront = "rbxassetid://104852286401290", build = "rbxassetid://104847115168721",
    diamond = "rbxassetid://105103561540296", timer = "rbxassetid://107513319675112",
    speed = "rbxassetid://122593296716664", shield = "rbxassetid://112013913867836",
    flag = "rbxassetid://111224331956669", pets = "rbxassetid://121101341112942",
    star = "rbxassetid://129603974151631",
}
local ICON_ALIAS = {
    home = "dashboard", house = "dashboard", studio = "dashboard",
    ["gamepad-2"] = "swords", combat = "swords", weapon = "swords", sprout = "swords",
    sparkles = "star", snowflake = "star", flame = "star", candy = "star", celebration = "star", daily_star = "star",
    gift = "trophy", redeem = "trophy", crown = "trophy", workspace_premium = "trophy",
    ["shopping-bag"] = "storefront", ["shopping-cart"] = "storefront", store = "storefront", shop = "storefront",
    navigation = "travel_explore", teleport = "travel_explore",
    bell = "bolt", hand_fist = "bolt", auto_awesome_motion = "bolt",
    sliders = "build", ["sliders-horizontal"] = "build", construction = "build", ["flask-conical"] = "build", wrench = "build", upgrade = "build",
    fort = "shield", tower = "shield",
    nutrition = "inventory_2", ["book-open"] = "inventory_2", menu_book = "inventory_2", assignment = "inventory_2", egg = "inventory_2", backpack = "inventory_2",
    bug_report = "timer", send = "timer", receipt_long = "timer", monitoring = "timer",
    coins = "diamond", sell = "diamond", mine = "diamond",
    ["message-circle"] = "info", forum = "info", chat = "info", users = "info",
    sports_esports = "smart_toy", casino = "smart_toy", dice = "smart_toy", agriculture = "smart_toy", touch_app = "smart_toy",
    paw = "pets", animal = "pets",
    save = "settings", config = "settings", code = "settings",
}
local ICON_RULES = {
    {"studio", "dashboard"}, {"home", "dashboard"},
    {"auto index", "inventory_2"}, {"index", "inventory_2"},
    {"summon", "star"}, {"reroll", "star"}, {"event", "star"}, {"อีเวนต์", "star"}, {"halloween", "star"}, {"hell", "star"},
    {"reward", "trophy"}, {"premium", "trophy"}, {"progress", "trophy"},
    {"shop", "storefront"}, {"store", "storefront"}, {"ร้าน", "storefront"},
    {"sell", "diamond"}, {"ขาย", "diamond"}, {"chest", "diamond"},
    {"enchant", "bolt"}, {"fighting", "bolt"}, {"webhook", "bolt"}, {"haki", "bolt"}, {"skill", "bolt"},
    {"gear", "build"}, {"sword", "build"}, {"fuse", "build"}, {"ผสม", "build"}, {"misc", "build"}, {"advanced", "build"}, {"craft", "build"},
    {"dungeon", "shield"}, {"raid", "shield"}, {"tower", "shield"}, {"เรด", "shield"},
    {"aim", "target"}, {"combat", "swords"}, {"auto break", "swords"}, {"farm", "swords"}, {"match", "swords"}, {"ฟาร์ม", "swords"},
    {"kill", "skull"}, {"boss", "skull"}, {"mob", "skull"}, {"บอส", "skull"},
    {"esp", "visibility"}, {"visual", "visibility"}, {"performance", "speed"},
    {"teleport", "travel_explore"}, {"portal", "travel_explore"}, {"island", "map"}, {"stage", "map"}, {"sea", "sailing"}, {"fish", "phishing"},
    {"quest", "inventory_2"}, {"story", "flag"}, {"fruit", "inventory_2"}, {"item", "inventory_2"}, {"inventory", "inventory_2"}, {"material", "inventory_2"}, {"egg", "inventory_2"},
    {"player", "person"}, {"movement", "person"}, {"equipment", "apparel"},
    {"pet", "pets"}, {"unit", "pets"}, {"สัตว์", "pets"},
    {"dice", "smart_toy"}, {"roll", "smart_toy"}, {"kaitun", "smart_toy"}, {"automation", "smart_toy"},
    {"log", "timer"}, {"diagnostic", "timer"}, {"session", "timer"},
    {"discord", "info"}, {"community", "info"},
    {"setting", "settings"}, {"config", "settings"}, {"ตั้งค่า", "settings"},
}
local function legacyIcon(title, requested)
    if type(requested) == "string" then
        local lowered = string.lower(requested)
        if ICONS[lowered] then return ICONS[lowered] end
        local aliased = ICON_ALIAS[lowered]
        if aliased and ICONS[aliased] then return ICONS[aliased] end
        if ICONS[requested] then return ICONS[requested] end
        if requested:find("^rbxasset") then return requested end
    end
    local name = string.lower(tostring(title or ""))
    for _, rule in ipairs(ICON_RULES) do
        if name:find(rule[1], 1, true) then return ICONS[rule[2]] end
    end
    return ICONS.dashboard
end

local CREATORS = {
    Toggle = "CreateToggle", IconToggle = "CreateToggle", ColorToggle = "CreateToggle",
    Slider = "CreateSlider", Dropdown = "CreateDropdown", MultiDropdown = "CreateDropdown",
    Input = "CreateInput", Button = "CreateButton", Paragraph = "CreateParagraph",
    Keybind = "CreateKeybind", ColorPicker = "CreateColorPicker",
}

function Library.Legacy(initialOptions)
    local api = {Components = {}, Config = {Tabs = {}}, Version = "Lowyx-2", SingleFile = true}
    local changed = Instance.new("BindableEvent")
    changed.Name = "ComponentChanged"
    api.Changed = changed.Event
    local window
    local tabsById = {}
    local sequence = 0

    api.ResolveLogoAsset = function(env)
        local synced = resolveLogoSync(env)
        if synced ~= "" then return synced end
        ensureLogoAsync(env)
        return ""
    end

    local function ensureWindow(options)
        if window and not window._destroyed then return window end
        options = options or {}
        local title = tostring(options.Title or "NC HUB"):gsub("R1n Hub", "NC HUB"):gsub("Lowyx Hub", "NC HUB")
        window = Library.new({
            Title = title,
            SearchPlaceholder = "Search",
            DiscordLink = options.DiscordLink or "https://discord.gg/Rrxfba6w5w",
            ToggleKey = options.ToggleKey,
        })
        local description = options.Description or options.Subtitle
        window.Title.RichText = true
        window.Title.TextXAlignment = Enum.TextXAlignment.Left
        window.Title.Position = UDim2.fromOffset(44, 7)
        window.Title.Size = UDim2.fromOffset(490, 24)
        window.Title.Text = description and description ~= ""
            and (title .. '  <font color="#7a8899" size="13">' .. tostring(description) .. "</font>") or title
        changed.Parent = window.ScreenGui
        api.Window = window
        api.Gui = window.ScreenGui
        api.FloatingToggle = window.FloatingButton
        api.FloatingLogo = window._ncLogoImage
        api.HeaderLogo = window.HeaderLogo
        api.Destroyed = window.ScreenGui.Destroying
        return window
    end

    local function normalize(props, kind)
        props = props or {}
        props.Type = kind
        props.Title = props.Title or props.Name or props.Text or kind
        if props.Default == nil then props.Default = props.Value end
        props.Multi = props.Multi == true or kind == "MultiDropdown"
        return props
    end

    local function makeHandle(section, props, prefix)
        local kind = props.Type
        local userCallback = props.Callback
        local handle = {Config = props, Id = prefix, ColorId = prefix .. ".Color"}
        local function relay(value)
            changed:Fire(prefix, value)
            if type(userCallback) == "function" then userCallback(value) end
        end
        local native
        local spec = {Title = props.Title, Name = props.Title, Callback = relay}
        if kind == "Toggle" or kind == "IconToggle" or kind == "ColorToggle" then
            spec.Default = props.Default == true
        elseif kind == "Slider" then
            spec.Min, spec.Max = tonumber(props.Min) or 0, tonumber(props.Max) or 100
            spec.Increment = tonumber(props.Step or props.Increment or props.Rounding) or 1
            spec.Default = tonumber(props.Default) or spec.Min
        elseif kind == "Dropdown" or kind == "MultiDropdown" then
            spec.Options, spec.Multi, spec.Placeholder = props.Options or {}, props.Multi, props.Placeholder
            spec.Default = props.Default
        elseif kind == "Input" then
            spec.Placeholder, spec.Default = props.Placeholder, props.Default
        elseif kind == "Button" then
            spec.Callback = function() if type(userCallback) == "function" then userCallback() end end
        elseif kind == "Paragraph" then
            spec.Description = props.Description or props.Content or ""
            spec.Callback = nil
        elseif kind == "Keybind" then
            spec.Default, spec.OnPressed = props.Default, props.OnPressed
        elseif kind == "ColorPicker" then
            spec.Default = props.Default or props.Color
        end
        native = window[CREATORS[kind]](window, section, spec)
        handle.Native = native
        handle.Instance = native.Card
        native.Card:SetAttribute("ComponentId", prefix)
        native.Card:SetAttribute("LowyxComponent", true)

        function handle:Get()
            if kind == "Button" then return nil end
            if kind == "Paragraph" then return props.Description end
            if native.GetValue then return native:GetValue() end
            return nil
        end
        function handle:Set(value, silent)
            if kind == "Paragraph" then return self:SetDescription(value) end
            if native.SetValue then native:SetValue(value, silent == true) end
            return self
        end
        handle.GetValue, handle.SetValue, handle.Select = handle.Get, handle.Set, handle.Set
        function handle:SetCallback(callback)
            userCallback = callback
            props.Callback = callback
            return self
        end
        function handle:SetOptions(values)
            props.Options = values
            if native.SetOptions then native:SetOptions(values) end
            return self
        end
        handle.Refresh = handle.SetOptions
        function handle:SetDescription(text)
            props.Description = tostring(text or "")
            if native.SetDescription then native:SetDescription(props.Description) end
            return self
        end
        function handle:SetName(text)
            props.Name, props.Title = tostring(text), tostring(text)
            if native.SetTitle then native:SetTitle(props.Title)
            elseif native.SetName then native:SetName(props.Title)
            elseif native.Title then native.Title.Text = props.Title end
            return self
        end
        handle.SetTitle = handle.SetName
        function handle:GetColor() return kind == "ColorPicker" and native:GetValue() or props.Color end
        function handle:SetColor(color)
            if typeof(color) ~= "Color3" then return self end
            props.Color = color
            if kind == "ColorPicker" then native:SetValue(color) end
            changed:Fire(prefix .. ".Color", color)
            return self
        end
        function handle:Destroy()
            local position = table.find(section.Components, native)
            if position then table.remove(section.Components, position) end
            window:_ResizeComponent(section, native.Card, 0)
            native.Card:Destroy()
            if native.Popup then native.Popup:Destroy() end
            api.Components[prefix] = nil
        end
        api.Components[prefix] = handle
        return handle
    end

    local function wrapSection(section, sectionConfig, prefix)
        local wrapper = {Config = sectionConfig, Instance = section.Frame, Id = prefix, Native = section}
        function wrapper:AddComponent(props)
            local kind = props and props.Type or "Toggle"
            assert(CREATORS[kind], "Unsupported Lowyx component: " .. tostring(kind))
            props = normalize(props, kind)
            if not props.Id then
                sequence += 1
                props.Id = "control" .. sequence
            end
            table.insert(sectionConfig.Components, props)
            return makeHandle(section, props, prefix .. "." .. props.Id)
        end
        for kind in pairs(CREATORS) do
            wrapper["Add" .. kind] = function(self, props)
                props = props or {}
                props.Type = kind
                return self:AddComponent(props)
            end
        end
        return wrapper
    end

    local function relayoutTabs()
        table.sort(window.Tabs, function(a, b)
            if a.Order == b.Order then return a.Index < b.Index end
            return a.Order < b.Order
        end)
        window:_FilterTabs(window.SearchBar.Text)
    end

    function api:CreateWindow(options)
        ensureWindow(options or initialOptions)
        return api
    end

    function api:AddTab(config)
        ensureWindow(initialOptions)
        config = config or {}
        config.Id = config.Id or ("tab" .. (#api.Config.Tabs + 1))
        config.Title = config.Title or config.Name or config.Id
        config.Sections = config.Sections or {}
        table.insert(api.Config.Tabs, config)
        local native = window:CreateTab({Title = config.Title, Icon = legacyIcon(config.Title, config.Icon), FullWidth = config.FullWidth == true})
        native.Order = tonumber(config.Order) or (#api.Config.Tabs * 10)
        native.LegacyId = config.Id
        tabsById[config.Id] = native
        relayoutTabs()

        local tab = {Id = config.Id, Config = config, Instance = native.Page, Native = native}
        function tab:AddSection(sectionConfig)
            sectionConfig = sectionConfig or {}
            sectionConfig.Id = sectionConfig.Id or ("section" .. (#config.Sections + 1))
            sectionConfig.Name = sectionConfig.Name or sectionConfig.Title or sectionConfig.Id
            sectionConfig.Components = sectionConfig.Components or {}
            table.insert(config.Sections, sectionConfig)
            local side = sectionConfig.Column == 2 and "Right" or sectionConfig.Column == 1 and "Left"
                or (native.LeftCount <= native.RightCount and "Left" or "Right")
            local section = window:CreateSection(native, {
                Title = sectionConfig.Name, Side = side,
                Icon = legacyIcon(sectionConfig.Name, sectionConfig.Icon),
            })
            if sectionConfig.Order then
                section.Frame.LayoutOrder = tonumber(sectionConfig.Order) * 100 + #config.Sections
            end
            local wrapper = wrapSection(section, sectionConfig, config.Id .. "." .. sectionConfig.Id)
            local children = table.clone(sectionConfig.Components)
            table.clear(sectionConfig.Components)
            for _, props in ipairs(children) do wrapper:AddComponent(props) end
            if window.SelectedTab == native then window:_AnimateSections(native) end
            return wrapper
        end
        tab.AddTopic = tab.AddSection
        function tab:AddSeparator() return {Destroy = function() end, SetTitle = function() end} end
        return tab
    end
    api.CreateTab = api.AddTab
    function api:AddSeparator() return {Destroy = function() end, SetTitle = function() end} end

    function api.SelectTab(first, second)
        local id = second or first
        if type(id) == "table" then id = id.Id end
        local native = tabsById[id]
        if not native then
            for _, candidate in ipairs(window and window.Tabs or {}) do
                if candidate.Title == id then native = candidate break end
            end
        end
        if native then window:SelectTab(native) return true end
        return false
    end
    function api:GetComponent(id) return api.Components[id] end
    function api.GetValue(id) local h = api.Components[id] return h and h:Get() end
    function api.SetValue(id, value) local h = api.Components[id] return h and h:Set(value) end
    function api.GetColor(id) local h = api.Components[id] return h and h:GetColor() end
    function api.SetColor(id, value) local h = api.Components[id] return h and h:SetColor(value) end
    function api.Notify(first, second)
        local options = second or first
        if type(options) == "string" then options = {Text = options} end
        options = options or {}
        local text = options.Description or options.Content or options.Text or ""
        if options.Title and options.Title ~= "" then
            text = text ~= "" and (options.Title .. ": " .. text) or options.Title
        end
        return window and window:Notify({Text = text, Duration = options.Duration})
    end
    function api.SetStatus() end
    function api.ShowStatus() end
    function api.Apply() end
    function api.Show() if window then window:SetMinimized(false) end return api end
    function api.Hide() if window then window:SetMinimized(true) end return api end
    function api.Toggle() if window then window:ToggleMinimized() end return api end
    function api.Destroy() if window then window:Destroy() end end
    api.OnDestroy = function(_, callback)
        return window and window.ScreenGui.Destroying:Connect(callback)
    end

    local environment = getgenv()
    environment.LowyxUI = api
    environment.R1nUI = api
    return api
end

local applyCompatibility=(function()
-- Compatibility + NC HUB shared extensions for pinned R1n / LowyxInterface.
return function(api)
    local Players = game:GetService("Players")
    local MarketplaceService = game:GetService("MarketplaceService")

    api.SUPPORTED_GAMES = {
        { Name = "Anime Crusaders", Short = "Crusaders", UniverseId = 7660436108, PlaceId = 107573139811370 },
        { Name = "Break & Steal Egg", Short = "Break Egg", UniverseId = 10765288803, PlaceId = 114326934417838 },
        { Name = "Vox Seas", Short = "Vox Seas", UniverseId = 7174773198, PlaceId = 104067066727140 },
        { Name = "Anime Dice", Short = "Anime Dice", UniverseId = 10708913337, PlaceId = 113290951185459 },
        { Name = "Throw Food", Short = "Throw Food", UniverseId = 10766972131, PlaceId = 120219252362013 },
        { Name = "Anime Pixel Legends", Short = "Pixel Legends", UniverseId = 10774764208, PlaceId = 127888232241302 },
    }

    function api.ResolveGameIcon(universeId, placeId)
        local gid = type(game.GameId) == "number" and game.GameId or 0
        local uid = tonumber(universeId) or (gid > 0 and gid or 0)
        if uid > 0 then
            return "rbxthumb://type=GameIcon&id=" .. tostring(uid) .. "&w=150&h=150"
        end
        local pid = tonumber(placeId) or (type(game.PlaceId) == "number" and game.PlaceId or 0)
        return "rbxthumb://type=Asset&id=" .. tostring(pid) .. "&w=150&h=150"
    end

    function api.MountGameHero(parentCard, opts)
        opts = opts or {}
        if not parentCard then return nil end
        local existing = parentCard:FindFirstChild("GameHeroCard")
        if existing then return existing end
        local universeId = tonumber(opts.universeId) or (type(game.GameId) == "number" and game.GameId or 0)
        local placeId = tonumber(opts.placeId) or (type(game.PlaceId) == "number" and game.PlaceId or 0)

        local heroCard = Instance.new("Frame")
        heroCard.Name = "GameHeroCard"
        heroCard.LayoutOrder = opts.LayoutOrder or 1
        heroCard.Size = UDim2.new(1, 0, 0, 118)
        heroCard.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
        heroCard.BorderSizePixel = 0
        heroCard.Parent = parentCard

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = heroCard

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(48, 48, 56)
        stroke.Thickness = 1
        stroke.Transparency = 0.4
        stroke.Parent = heroCard

        local thumb = Instance.new("ImageLabel")
        thumb.Name = "GameThumbnail"
        thumb.Position = UDim2.fromOffset(10, 10)
        thumb.Size = UDim2.fromOffset(62, 62)
        thumb.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
        thumb.BorderSizePixel = 0
        thumb.ScaleType = Enum.ScaleType.Crop
        thumb.ImageTransparency = 0
        thumb.Image = api.ResolveGameIcon(universeId, placeId)
        thumb.ZIndex = 6
        thumb.Parent = heroCard

        local tCorner = Instance.new("UICorner")
        tCorner.CornerRadius = UDim.new(0, 8)
        tCorner.Parent = thumb

        local tStroke = Instance.new("UIStroke")
        tStroke.Color = Color3.fromRGB(70, 210, 245)
        tStroke.Thickness = 1
        tStroke.Transparency = 0.45
        tStroke.Parent = thumb

        local gameTitleLbl = Instance.new("TextLabel")
        gameTitleLbl.Name = "GameTitle"
        gameTitleLbl.BackgroundTransparency = 1
        gameTitleLbl.Position = UDim2.fromOffset(82, 10)
        gameTitleLbl.Size = UDim2.new(1, -154, 0, 20)
        gameTitleLbl.Font = Enum.Font.GothamBold
        gameTitleLbl.TextSize = 14
        gameTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
        gameTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
        gameTitleLbl.TextColor3 = Color3.fromRGB(235, 240, 248)
        gameTitleLbl.Text = tostring(opts.gameName or "Null Core HUB")
        gameTitleLbl.ZIndex = 6
        gameTitleLbl.Parent = heroCard

        local modeBadge = Instance.new("TextLabel")
        modeBadge.Name = "ModeBadge"
        modeBadge.Position = UDim2.new(1, -68, 0, 10)
        modeBadge.Size = UDim2.fromOffset(58, 20)
        modeBadge.BackgroundColor3 = Color3.fromRGB(20, 52, 70)
        modeBadge.BorderSizePixel = 0
        modeBadge.Font = Enum.Font.GothamBold
        modeBadge.TextSize = 10
        modeBadge.TextColor3 = Color3.fromRGB(120, 220, 255)
        modeBadge.Text = type(opts.getModeBadge) == "function" and tostring(opts.getModeBadge()) or "ONLINE"
        modeBadge.ZIndex = 6
        modeBadge.Parent = heroCard

        local bCorner = Instance.new("UICorner")
        bCorner.CornerRadius = UDim.new(0, 6)
        bCorner.Parent = modeBadge

        local function playerLine()
            local okP, count = pcall(function() return #Players:GetPlayers() end)
            return string.format("Online: %d/%d | Place %s", okP and count or 1, tonumber(Players.MaxPlayers) or 0, tostring(placeId))
        end
        local onlineLbl = Instance.new("TextLabel")
        onlineLbl.Name = "OnlinePlayers"
        onlineLbl.BackgroundTransparency = 1
        onlineLbl.Position = UDim2.fromOffset(82, 32)
        onlineLbl.Size = UDim2.new(1, -90, 0, 18)
        onlineLbl.Font = Enum.Font.GothamMedium
        onlineLbl.TextSize = 12
        onlineLbl.TextXAlignment = Enum.TextXAlignment.Left
        onlineLbl.TextColor3 = Color3.fromRGB(120, 232, 180)
        onlineLbl.Text = playerLine()
        onlineLbl.ZIndex = 6
        onlineLbl.Parent = heroCard

        local subLineLbl = Instance.new("TextLabel")
        subLineLbl.Name = "AutoExecStatus"
        subLineLbl.BackgroundTransparency = 1
        subLineLbl.Position = UDim2.fromOffset(82, 52)
        subLineLbl.Size = UDim2.new(1, -90, 0, 18)
        subLineLbl.Font = Enum.Font.Gotham
        subLineLbl.TextSize = 11
        subLineLbl.TextXAlignment = Enum.TextXAlignment.Left
        subLineLbl.TextTruncate = Enum.TextTruncate.AtEnd
        subLineLbl.TextColor3 = Color3.fromRGB(160, 178, 200)
        subLineLbl.Text = type(opts.getSubLine) == "function" and tostring(opts.getSubLine()) or ("Universe " .. tostring(universeId))
        subLineLbl.ZIndex = 6
        subLineLbl.Parent = heroCard

        local statsStrip = Instance.new("Frame")
        statsStrip.Position = UDim2.new(0, 10, 0, 82)
        statsStrip.Size = UDim2.new(1, -20, 0, 26)
        statsStrip.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
        statsStrip.BorderSizePixel = 0
        statsStrip.ZIndex = 6
        statsStrip.Parent = heroCard

        local sCorner = Instance.new("UICorner")
        sCorner.CornerRadius = UDim.new(0, 6)
        sCorner.Parent = statsStrip

        local heroStatsLbl = Instance.new("TextLabel")
        heroStatsLbl.Name = "HeroStats"
        heroStatsLbl.BackgroundTransparency = 1
        heroStatsLbl.Position = UDim2.fromOffset(8, 0)
        heroStatsLbl.Size = UDim2.new(1, -16, 1, 0)
        heroStatsLbl.Font = Enum.Font.GothamMedium
        heroStatsLbl.TextSize = 12
        heroStatsLbl.TextXAlignment = Enum.TextXAlignment.Left
        heroStatsLbl.TextTruncate = Enum.TextTruncate.AtEnd
        heroStatsLbl.TextColor3 = Color3.fromRGB(215, 228, 242)
        heroStatsLbl.Text = type(opts.getStatsText) == "function" and tostring(opts.getStatsText()) or "Ready"
        heroStatsLbl.ZIndex = 7
        heroStatsLbl.Parent = statsStrip

        task.spawn(function()
            local okInfo, info = pcall(function()
                return MarketplaceService:GetProductInfo(placeId)
            end)
            if okInfo and type(info) == "table" and heroCard.Parent then
                if type(info.Name) == "string" and info.Name ~= "" then
                    gameTitleLbl.Text = info.Name
                end
                if type(info.IconImageAssetId) == "number" and info.IconImageAssetId > 0 then
                    thumb.Image = "rbxassetid://" .. tostring(info.IconImageAssetId)
                end
            end
        end)

        return {
            Card = heroCard,
            Thumbnail = thumb,
            Refresh = function()
                if not heroCard.Parent then return end
                if type(opts.getModeBadge) == "function" then
                    modeBadge.Text = tostring(opts.getModeBadge() or "")
                end
                if type(opts.getSubLine) == "function" then
                    subLineLbl.Text = tostring(opts.getSubLine() or "")
                end
                if type(opts.getStatsText) == "function" then
                    heroStatsLbl.Text = tostring(opts.getStatsText() or "")
                end
                onlineLbl.Text = playerLine()
            end,
        }
    end

    function api.MountSupportedGames(parentCard, currentUniverseId)
        if not parentCard then return nil end
        local existing = parentCard:FindFirstChild("NCSupportedGames")
        if existing then return existing end
        local activeUid = tonumber(currentUniverseId) or (type(game.GameId) == "number" and game.GameId or 0)

        local scroller = Instance.new("ScrollingFrame")
        scroller.Name = "NCSupportedGames"
        scroller.BackgroundTransparency = 1
        scroller.BorderSizePixel = 0
        scroller.Size = UDim2.new(1, 0, 0, 104)
        scroller.CanvasSize = UDim2.fromOffset(#api.SUPPORTED_GAMES * 92 - 8, 0)
        scroller.ScrollingDirection = Enum.ScrollingDirection.X
        scroller.ScrollBarThickness = 2
        scroller.ClipsDescendants = true
        scroller.ZIndex = 6
        scroller.Parent = parentCard

        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.Padding = UDim.new(0, 8)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = scroller

        for index, item in ipairs(api.SUPPORTED_GAMES) do
            local isCurrent = (activeUid > 0 and activeUid == item.UniverseId)
                or (type(game.PlaceId) == "number" and game.PlaceId == item.PlaceId)
            local card = Instance.new("Frame")
            card.Name = "GameCard_" .. item.Short:gsub("%s+", "")
            card.LayoutOrder = index
            card.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
            card.BorderSizePixel = 0
            card.Size = UDim2.fromOffset(84, 96)
            card.ZIndex = 6
            card.Parent = scroller

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 8)
            corner.Parent = card

            local stroke = Instance.new("UIStroke")
            stroke.Color = isCurrent and Color3.fromRGB(70, 210, 245) or Color3.fromRGB(45, 45, 52)
            stroke.Thickness = isCurrent and 1.4 or 1
            stroke.Transparency = isCurrent and 0.15 or 0.55
            stroke.Parent = card

            local icon = Instance.new("ImageLabel")
            icon.Name = "GameIcon"
            icon.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
            icon.BorderSizePixel = 0
            icon.AnchorPoint = Vector2.new(0.5, 0)
            icon.Position = UDim2.new(0.5, 0, 0, 8)
            icon.Size = UDim2.fromOffset(52, 52)
            icon.ScaleType = Enum.ScaleType.Crop
            icon.Image = api.ResolveGameIcon(item.UniverseId, item.PlaceId)
            icon.ZIndex = 7
            icon.Parent = card

            local iCorner = Instance.new("UICorner")
            iCorner.CornerRadius = UDim.new(0, 8)
            iCorner.Parent = icon

            if isCurrent then
                local badge = Instance.new("TextLabel")
                badge.Name = "ActiveBadge"
                badge.BackgroundColor3 = Color3.fromRGB(20, 90, 115)
                badge.BorderSizePixel = 0
                badge.Position = UDim2.fromOffset(4, 4)
                badge.Size = UDim2.fromOffset(40, 14)
                badge.Font = Enum.Font.GothamBold
                badge.TextSize = 8
                badge.TextColor3 = Color3.fromRGB(220, 248, 255)
                badge.Text = "ACTIVE"
                badge.ZIndex = 8
                badge.Parent = card
                local bc = Instance.new("UICorner")
                bc.CornerRadius = UDim.new(0, 4)
                bc.Parent = badge
            end

            local title = Instance.new("TextLabel")
            title.Name = "Title"
            title.BackgroundTransparency = 1
            title.AnchorPoint = Vector2.new(0.5, 1)
            title.Position = UDim2.new(0.5, 0, 1, -6)
            title.Size = UDim2.new(1, -8, 0, 24)
            title.Font = Enum.Font.GothamMedium
            title.TextSize = 10
            title.TextWrapped = true
            title.TextTruncate = Enum.TextTruncate.AtEnd
            title.TextColor3 = isCurrent and Color3.fromRGB(240, 248, 255) or Color3.fromRGB(185, 192, 204)
            title.Text = item.Short
            title.ZIndex = 7
            title.Parent = card
        end
        return scroller
    end

    local createWindow = api.CreateWindow
    function api:CreateWindow(options)
        options = table.clone(options or {})
        options.DiscordLink = "https://discord.gg/Rrxfba6w5w"
        options.Title = "NC HUB"
        createWindow(self, options)
        local native = self.Window
        self.NativeWindow = native
        self.Window = native.Window
        self.Instance = native.Window
        self.Gui = native.ScreenGui
        self.Gui.Name = options.GuiName or "NullCoreR1n"
        self.Gui:SetAttribute("DevilCustomUI", true)
        self.Gui:SetAttribute("NullCoreRenderer", "R1n")
        self.HeaderLogo = native.HeaderLogo
        self.FloatingLogo = native._ncLogoImage
        self.FloatingToggle = native.FloatingButton

        local originalDestroy = native.Destroy
        local internalDestroy = false
        self.Destroy = function()
            if internalDestroy or native._destroyed then return end
            internalDestroy = true
            originalDestroy(native)
            internalDestroy = false
        end
        native.Destroy = function()
            if not internalDestroy then return api:Destroy() end
            return originalDestroy(native)
        end
        native.ScreenGui.Destroying:Connect(function()
            if not internalDestroy and not native._destroyed then api:Destroy() end
        end)
        return self
    end

    local addTab = api.AddTab
    function api:AddTab(config)
        local tab = addTab(self, config)
        local addSection = tab.AddSection
        function tab:AddSection(sectionConfig)
            local section = addSection(self, sectionConfig)
            section.Body = section.Native.Container
            function section:AddCustom(options)
                options = options or {}
                local boxed = options.Boxed == true
                local handle = self:AddParagraph({ Id = options.Id or ("custom" .. tostring(#self.Native.Components + 1)), Name = "", Description = "" })
                local native = handle.Native
                native.NoBox = not boxed
                if boxed then
                    native.Card.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
                    native.Card.BackgroundTransparency = 0
                    native.Stroke.Transparency = 0.72
                else
                    native.Card.BackgroundTransparency = 1
                    native.Stroke.Transparency = 1
                end
                native.Title.Visible = false
                native.ValueBox.Visible = false
                local height = options.Height or 108
                api.NativeWindow:_ResizeComponent(self.Native, native.Card, height)
                -- A custom card holds the caller's own controls, not text: a text refresh (the language switch rewrites every
                -- paragraph body) must not shrink it back to a one line paragraph, so its text setters do nothing.
                local function keep() return native end
                native.SetDescription, native.SetTitle, native.SetValue = keep, keep, keep
                native.Card:GetPropertyChangedSignal("Size"):Connect(function()
                    if native.Card.Size.Y.Offset ~= height then
                        api.NativeWindow:_ResizeComponent(self.Native, native.Card, height)
                    end
                end)
                return native.Card
            end
            return section
        end
        tab.AddTopic = tab.AddSection
        return tab
    end

    api.NullCoreRenderer = "R1n"
    return api
end

end)()
local frontCompat=(function()
-- OuroFlow front-window facade over pinned R1n / Lowyx (Legacy).
-- Preserves native gameplay libraries, callbacks, config keys, and auth intact.
local function stubHandle()
    local frame = Instance.new("Frame")
    local handle = { Instance = frame }
    function handle.Set() return handle end
    function handle.Get() return nil end
    function handle.SetDescription() return handle end
    function handle.SetOptions() return handle end
    function handle.SetName() return handle end
    function handle.Destroy() frame:Destroy() end
    return handle
end

local function stubTab(config)
    local page = Instance.new("Frame")
    local button = Instance.new("Frame")
    local holder = Instance.new("Frame")
    button.Parent = holder
    local label = Instance.new("TextLabel")
    local tab = { Id = config.Id, Config = config, Instance = page, Button = button, Label = label, Hidden = true }
    function tab:AddSection(sectionConfig)
        local frame = Instance.new("Frame")
        local body = Instance.new("Frame")
        body.Parent = frame
        local section = { Config = sectionConfig, Instance = frame, Body = body }
        function section:AddComponent() return stubHandle() end
        for _, kind in ipairs({ "Toggle", "Slider", "Dropdown", "Input", "Button", "Paragraph", "Keybind", "ColorPicker" }) do
            section["Add" .. kind] = function() return stubHandle() end
        end
        return section
    end
    tab.AddTopic = tab.AddSection
    function tab:AddSeparator() return { Destroy = function() end, SetTitle = function() end } end
    return tab
end

return function(api)
    local language = "EN"
    local translateFn = nil
    local setLanguageCb = nil
    local settingsTab
    local currentMapName = nil
    local studioMounted = false
    local fallbackScheduled = false
    local telemetryConns = {}
    local function disconnectTelemetry()
        for _, conn in ipairs(telemetryConns) do
            pcall(function() conn:Disconnect() end)
        end
        table.clear(telemetryConns)
    end

    -- Expose verified Null Core logo resolver (https://devil-hub.dev/null-core.png, 221166B).
    function api.ResolveNullCoreLogo(environment)
        return api.ResolveLogoAsset(environment)
    end

    local function findNativeSectionByBody(body)
        local native = api.NativeWindow
        if not native then return nil end
        for _, tab in ipairs(native.Tabs) do
            for _, sec in ipairs(tab.Sections) do
                if sec.Container == body then return sec end
            end
        end
        return nil
    end

    local function mountSupportedStrip(body, order)
        if not body or body:FindFirstChild("NCSupportedGamesHost") then return end
        local sec = findNativeSectionByBody(body)
        local host = Instance.new("Frame")
        host.Name = "NCSupportedGamesHost"
        host.LayoutOrder = order or 40
        host.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
        host.BorderSizePixel = 0
        host.Size = UDim2.new(1, 0, 0, 128)
        host.ZIndex = 5
        host.Parent = body

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 7)
        corner.Parent = host
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(40, 40, 46)
        stroke.Thickness = 1
        stroke.Transparency = 0.65
        stroke.Parent = host

        local hdr = Instance.new("TextLabel")
        hdr.Name = "Header"
        hdr.BackgroundTransparency = 1
        hdr.Position = UDim2.fromOffset(10, 4)
        hdr.Size = UDim2.new(1, -20, 0, 16)
        hdr.Font = Enum.Font.GothamBold
        hdr.TextSize = 11
        hdr.TextXAlignment = Enum.TextXAlignment.Left
        hdr.TextColor3 = Color3.fromRGB(185, 200, 220)
        hdr.Text = "Supported Games"
        hdr.ZIndex = 6
        hdr.Parent = host

        local wrap = Instance.new("Frame")
        wrap.BackgroundTransparency = 1
        wrap.Position = UDim2.fromOffset(8, 22)
        wrap.Size = UDim2.new(1, -16, 0, 102)
        wrap.ZIndex = 6
        wrap.Parent = host
        api.MountSupportedGames(wrap, game.GameId)
        if sec and api.NativeWindow then
            api.NativeWindow:_RecalcSection(sec)
        end
    end

    local function mountHeroInBody(body, mapName)
        if not body then return end
        local root = body.Parent
        while root and not root:IsA("ScrollingFrame") do root = root.Parent end
        local hasIcon = false
        if root then
            for _, desc in ipairs(root:GetDescendants()) do
                if desc:IsA("ImageLabel") and tostring(desc.Image):find("type=GameIcon", 1, true) then
                    hasIcon = true
                    break
                end
            end
        end
        if not hasIcon and not body:FindFirstChild("NCHeroHost") then
            local host = Instance.new("Frame")
            host.Name = "NCHeroHost"
            host.LayoutOrder = -10
            host.BackgroundTransparency = 1
            host.Size = UDim2.new(1, 0, 0, 118)
            host.ZIndex = 5
            host.Parent = body
            api.MountGameHero(host, {
                gameName = mapName or currentMapName or "Null Core HUB",
                universeId = game.GameId,
                placeId = game.PlaceId,
                getModeBadge = function() return "ONLINE" end,
                getSubLine = function() return "Null Core HUB · R1n UI" end,
                getStatsText = function() return "All systems active" end,
            })
        end
        mountSupportedStrip(body, 40)
    end

    local function ensureStudioFallback()
        if studioMounted then return end
        local native = api.NativeWindow
        if not native or native._destroyed then return end
        if #api.Config.Tabs == 0 then return end
        for _, cfg in ipairs(api.Config.Tabs) do
            local t = string.lower(tostring(cfg.Title or ""))
            if t == "home" or t == "studio" then
                studioMounted = true
                return
            end
        end
        studioMounted = true
        local tab = api:AddTab({ Id = "Studio", Title = "Studio", Icon = "dashboard", FullWidth = true, Order = -100 })
        local overview = tab:AddSection({ Id = "overview", Name = "Game Overview", Column = 1 })
        local heroHost = overview:AddCustom({ Id = "nc_hero", Height = 122, Boxed = false })
        api.MountGameHero(heroHost, {
            gameName = currentMapName or "Null Core HUB",
            universeId = game.GameId,
            placeId = game.PlaceId,
            getModeBadge = function() return "ONLINE" end,
            getSubLine = function() return "Null Core HUB · R1n UI" end,
            getStatsText = function() return "Ready" end,
        })
        local gamesSec = tab:AddSection({ Id = "games", Name = "Supported Games", Column = 1 })
        local gamesHost = gamesSec:AddCustom({ Id = "nc_games", Height = 108, Boxed = false })
        api.MountSupportedGames(gamesHost, game.GameId)
        api.StartTelemetry(overview.Body, currentMapName)
    end

    local createWindow = api.CreateWindow
    function api:CreateWindow(options)
        options = table.clone(options or {})
        currentMapName = options.Description or options.Subtitle or currentMapName
        options.Subtitle = currentMapName
        createWindow(self, options)
        local native = self.NativeWindow
        language = options.Language or language
        translateFn = type(options.Translate) == "function" and options.Translate or translateFn
        setLanguageCb = type(options.SetLanguage) == "function" and options.SetLanguage or setLanguageCb
        self.Gui:SetAttribute("DevilWindowOpen", true)
        local setMinimized = native.SetMinimized
        native.SetMinimized = function(window, minimized)
            local result = setMinimized(window, minimized)
            if self.Gui and self.Gui.Parent then
                self.Gui:SetAttribute("DevilWindowOpen", not native.Minimized)
            end
            return result
        end
        self.ViewportScale = native.WindowScale
        local floating = native.FloatingButton
        local floatingGui = floating and floating.Parent
        while floatingGui and not floatingGui:IsA("ScreenGui") do floatingGui = floatingGui.Parent end
        self.FloatingGui = floatingGui or self.Gui
        local baseDestroy = self.Destroy
        self.Destroy = function(...)
            disconnectTelemetry()
            if type(baseDestroy) == "function" then
                return baseDestroy(...)
            end
        end
        if self.Gui and self.Gui.Destroying then
            self.Gui.Destroying:Connect(disconnectTelemetry)
        end

        if not fallbackScheduled then
            fallbackScheduled = true
            task.defer(ensureStudioFallback)
        end
        return self
    end

    function api.IsOpen()
        local n = api.NativeWindow
        return not (n and n.Minimized)
    end

    local function localizeNode(node)
        if not node or not (node:IsA("TextLabel") or node:IsA("TextButton")) then return end
        if node:GetAttribute("DevilLiteralText") then return end
        local base = node:GetAttribute("NCBaseText")
        if base == nil then
            base = node.Text
            node:SetAttribute("NCBaseText", base)
        end
        if type(base) ~= "string" or base == "" then return end
        if language == "EN" then
            node.Text = base
            return
        end
        if type(translateFn) == "function" then
            local ok, out = pcall(translateFn, base, language)
            if ok and type(out) == "string" and out ~= "" then
                node.Text = out
            end
        end
    end

    local function localizeUi()
        local native = api.NativeWindow
        if native and type(native.Tabs) == "table" then
            for _, tab in ipairs(native.Tabs) do
                localizeNode(tab.Label)
                if type(tab.Sections) == "table" then
                    for _, sec in ipairs(tab.Sections) do
                        localizeNode(sec.Title)
                        if type(sec.Components) == "table" then
                            for _, comp in ipairs(sec.Components) do
                                localizeNode(comp.Title)
                                if not comp.SetDescription and comp.Description then
                                    localizeNode(comp.Description)
                                end
                                if comp.Card then
                                    localizeNode(comp.Card:FindFirstChild("Title", true))
                                end
                            end
                        end
                    end
                end
            end
        end
        if type(api.Components) == "table" then
            for _, ctrl in pairs(api.Components) do
                if type(ctrl) == "table" then
                    if ctrl.Native then
                        localizeNode(ctrl.Native.Title)
                    end
                    if ctrl.Instance then
                        localizeNode(ctrl.Instance:FindFirstChild("Title", true))
                    end
                end
            end
        end
    end

    function api.GetLanguage() return language end
    function api.SetLanguage(first, second)
        local value
        if first == api then value = second else value = first end
        if value ~= "EN" and value ~= "TH" then return end
        language = value
        localizeUi()
        if type(setLanguageCb) == "function" then
            pcall(setLanguageCb, value)
        end
    end
    function api.Translate(first, second)
        local text
        if first == api then text = second else text = first end
        if type(translateFn) == "function" then
            local ok, out = pcall(translateFn, text, language)
            if ok and out ~= nil then return out end
        end
        return text
    end
    function api.SetToggleKey(value)
        local native = api.NativeWindow
        if not native then return end
        local key = value
        if type(value) == "string" then
            local ok, resolved = pcall(function() return Enum.KeyCode[value] end)
            key = ok and resolved or nil
        end
        if typeof(key) == "EnumItem" then native.ToggleKey = key end
    end
    function api.SetDescription() end

    function api.StyleHome(root)
        studioMounted = true
        if not root then return end
        local gamesHost = root:FindFirstChild("NCSupportedGamesHost")
        local heroHost = root:FindFirstChild("NCHeroHost")
        local function skin(node)
            if not node then return end
            if (gamesHost and (node == gamesHost or node:IsDescendantOf(gamesHost)))
                or (heroHost and (node == heroHost or node:IsDescendantOf(heroHost))) then
                return
            end
            if node:IsA("Frame") or node:IsA("CanvasGroup") then
                if node.BackgroundTransparency < 0.95 then
                    node.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
                    node.BackgroundTransparency = 0.08
                end
            elseif node:IsA("UIStroke") then
                node.Color = Color3.fromRGB(48, 48, 56)
                node.Transparency = 0.65
            elseif node:IsA("TextLabel") or node:IsA("TextButton") then
                node.TextColor3 = Color3.fromRGB(220, 228, 240)
            end
        end
        for _, d in ipairs(root:GetDescendants()) do skin(d) end
        mountHeroInBody(root, currentMapName)
        local sec = findNativeSectionByBody(root)
        if sec and api.NativeWindow then api.NativeWindow:_RecalcSection(sec) end
    end

    function api.StartTelemetry(body, mapName)
        studioMounted = true
        if not body then return end
        mountSupportedStrip(body, 40)
        if body:FindFirstChild("DevilLiveTelemetry") then return end
        local sec = findNativeSectionByBody(body)
        local card = Instance.new("Frame")
        card.Name = "DevilLiveTelemetry"
        card.LayoutOrder = 50
        card.Size = UDim2.new(1, 0, 0, 58)
        card.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
        card.BorderSizePixel = 0
        card.ZIndex = 5
        card.Parent = body
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 7)
        corner.Parent = card
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(42, 42, 48)
        stroke.Thickness = 1
        stroke.Transparency = 0.65
        stroke.Parent = card

        local title = Instance.new("TextLabel")
        title.Name = "Map"
        title.BackgroundTransparency = 1
        title.Position = UDim2.fromOffset(10, 6)
        title.Size = UDim2.new(1, -20, 0, 18)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 12
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = Color3.fromRGB(215, 225, 240)
        title.Text = tostring(mapName or currentMapName or "Null Core HUB")
        title.ZIndex = 6
        title.Parent = card

        local stats = Instance.new("TextLabel")
        stats.Name = "TelemetryStats"
        stats.BackgroundTransparency = 1
        stats.Position = UDim2.fromOffset(10, 26)
        stats.Size = UDim2.new(1, -20, 0, 24)
        stats.Font = Enum.Font.Gotham
        stats.TextSize = 12
        stats.TextXAlignment = Enum.TextXAlignment.Left
        stats.TextColor3 = Color3.fromRGB(155, 175, 200)
        stats.Text = "FPS --   |   Ping --   |   Session 00:00"
        stats.ZIndex = 6
        stats.Parent = card

        if sec and api.NativeWindow then api.NativeWindow:_RecalcSection(sec) end

        task.spawn(function()
            local native = api.NativeWindow
            if not card.Parent or (native and native._destroyed) then return end
            local frames, last, startClock = 0, os.clock(), os.clock()
            local runService = game:GetService("RunService")
            local conn = runService.Heartbeat:Connect(function() frames += 1 end)
            table.insert(telemetryConns, conn)
            local destroyingConn = card.Destroying and card.Destroying:Connect(function()
                conn:Disconnect()
            end)
            while card.Parent and not (native and native._destroyed) and conn.Connected do
                task.wait(1)
                if not (card.Parent and not (native and native._destroyed) and conn.Connected) then break end
                local now = os.clock()
                local fps = math.floor(frames / math.max(now - last, 0.001) + 0.5)
                frames, last = 0, now
                local ping = "-"
                pcall(function()
                    ping = tostring(math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)) .. " ms"
                end)
                local elapsed = math.max(0, math.floor(now - startClock))
                local mins, secs = math.floor(elapsed / 60), elapsed % 60
                if card.Parent and not (native and native._destroyed) then
                    stats.Text = string.format("FPS %d   |   Ping %s   |   Session %02d:%02d", fps, ping, mins, secs)
                end
            end
            conn:Disconnect()
            if destroyingConn then destroyingConn:Disconnect() end
        end)
    end

    local addTab = api.AddTab
    function api:AddTab(config)
        config = config or {}
        if config.Hidden then
            config.Id = config.Id or ("hidden" .. tostring(os.clock()))
            return stubTab(config)
        end
        local nameLower = string.lower(tostring(config.Title or config.Name or ""))
        if nameLower == "home" or nameLower == "studio" then
            studioMounted = true
        end
        local tab = addTab(self, config)
        local native = tab.Native
        tab.Button = native.Button
        tab.Label = native.Label
        return tab
    end

    function api:AddSettingsSection(config)
        config = config or {}
        if not settingsTab then
            settingsTab = api:AddTab({ Id = "ScriptSettings", Title = "Script Settings", Icon = "settings", Order = 950 })
            for index, entry in ipairs(api.Config.Tabs) do
                if entry.Id == "ScriptSettings" then table.remove(api.Config.Tabs, index) break end
            end
        end
        return settingsTab:AddSection({ Id = config.Id, Name = config.Name or "Script Settings", Column = config.Column or 1 })
    end

    function api:SetTabParent(childHandle, parentHandle)
        local native = self.NativeWindow
        if not native or not childHandle or not parentHandle then return nil end
        local child = childHandle.Native or childHandle
        local parent = parentHandle.Native or parentHandle
        if type(child) ~= "table" or type(parent) ~= "table" or child == parent then return nil end
        if child._parentMenu then return child._parentMenu end

        child._parent = parent
        child._indent = 14
        child._collapsed = native.SelectedTab ~= child
        parent._children = parent._children or {}
        table.insert(parent._children, child)

        local arrow = Instance.new("TextLabel")
        arrow.Name = "MenuChevron"
        arrow.BackgroundTransparency = 1
        arrow.AnchorPoint = Vector2.new(1, 0.5)
        arrow.Position = UDim2.new(1, -8, 0.5, 0)
        arrow.Size = UDim2.fromOffset(14, 14)
        arrow.Font = Enum.Font.GothamBold
        arrow.TextSize = 11
        arrow.TextColor3 = Color3.fromRGB(165, 175, 190)
        arrow.Text = child._collapsed and ">" or "v"
        arrow.ZIndex = 5
        arrow.Parent = parent.Button

        local expanded = not child._collapsed
        local dead = false
        local menu = {}

        function menu.SetExpanded(value)
            if dead then return end
            value = value == true
            if native.SelectedTab == child then value = true end
            expanded = value
            child._collapsed = not expanded
            arrow.Text = expanded and "v" or ">"
            native:_FilterTabs(native.SearchBar and native.SearchBar.Text or "")
        end

        function menu.Toggle()
            if dead then return end
            menu.SetExpanded(not expanded)
        end

        function menu:Destroy(windowClosing)
            if dead then return end
            dead = true
            child._parent = nil
            child._indent = 0
            child._collapsed = false
            child._parentMenu = nil
            if parent._children then
                local pos = table.find(parent._children, child)
                if pos then table.remove(parent._children, pos) end
            end
            if arrow and arrow.Parent then arrow:Destroy() end
            if not windowClosing and not native._destroyed then
                native:_FilterTabs(native.SearchBar and native.SearchBar.Text or "")
            end
        end

        child._parentMenu = menu
        parent.NavigationMenu = menu
        native:_FilterTabs(native.SearchBar and native.SearchBar.Text or "")
        return menu
    end

    return api
end

end)()
return frontCompat(applyCompatibility(Library.Legacy()))


end)()
local StudioTab = (function()
-- Studio tab with live GameHeroCard + 5 Supported Games strip + server actions.
local M={}
local LOGO_URL="https://devil-hub.dev/null-core.png"
local LOGO_FILE="NullCore_Logo_20261130.png"
local LOGO_VERSION="null-core-20261130"
local function validAsset(v)
    return type(v)=="string" and v~="" and not v:match("^https?://")
end
function M.ResolveDevilLogo(environment)
    local env=environment or ((type(getgenv)=="function" and getgenv()) or _G)
    if type(env)=="table" and env.NullCoreLogoVersion==LOGO_VERSION and validAsset(env.NullCoreLogoAsset) then
        return env.NullCoreLogoAsset
    end
    local ok,asset=pcall(function()
        local writer=(type(env)=="table" and env.writefile) or writefile
        local reader=(type(env)=="table" and env.readfile) or readfile
        local checker=(type(env)=="table" and env.isfile) or isfile
        local custom=(type(env)=="table" and (env.getcustomasset or env.getsynasset)) or getcustomasset or getsynasset
        assert(type(writer)=="function" and type(custom)=="function","Custom asset API unavailable")
        local bytes=nil
        if type(reader)=="function" and (type(checker)~="function" or checker(LOGO_FILE)) then
            local okR,data=pcall(reader,LOGO_FILE)
            if okR and type(data)=="string" and #data==221166 and data:sub(1,8)=="\137PNG\r\n\26\n" then bytes=data end
        end
        if not bytes then
            local data=game:HttpGet(LOGO_URL)
            assert(type(data)=="string" and #data==221166 and data:sub(1,8)=="\137PNG\r\n\26\n","Invalid Null Core HUB logo")
            bytes=data
            writer(LOGO_FILE,bytes)
        end
        local value=custom(LOGO_FILE)
        assert(validAsset(value),"Invalid custom asset")
        return value
    end)
    if ok and validAsset(asset) then
        if type(env)=="table" then
            env.NullCoreLogoAsset=asset
            env.NullCoreLogoVersion=LOGO_VERSION
        end
        return asset
    end
    return ""
end
function M.ResolveGameIcon(universeId,placeId)
    local gid=type(game.GameId)=="number" and game.GameId or 0
    local uid=tonumber(universeId) or (gid>0 and gid or 0)
    if uid>0 then return "rbxthumb://type=GameIcon&id="..tostring(uid).."&w=150&h=150" end
    local pid=tonumber(placeId) or (type(game.PlaceId)=="number" and game.PlaceId or 0)
    return "rbxthumb://type=Asset&id="..tostring(pid).."&w=150&h=150"
end
local function customHost(sec,height,boxed)
    if type(sec.AddCustom)=="function" then
        return sec:AddCustom({Height=height,Boxed=boxed})
    end
    return sec.Body
end
function M.Mount(window,options)
    local tab=window:AddTab({Id="Studio",Title="Studio",Icon="dashboard",Order=-100})
    local overview=tab:AddSection({Name="Game Overview",Column=1})
    local heroHost=customHost(overview,122,false)
    local heroRef
    if type(window.MountGameHero)=="function" then
        heroRef=window.MountGameHero(heroHost,options)
    else
        local card=Instance.new("Frame");card.Name="GameHeroCard";card.Size=UDim2.new(1,0,0,118);card.Parent=heroHost
        local thumb=Instance.new("ImageLabel");thumb.Name="GameThumbnail";thumb.Image=M.ResolveGameIcon(options.universeId,options.placeId);thumb.Parent=card
    end
    local mode=overview:AddParagraph({Name=options.gameName or "Anime Crusaders",Description=""})
    local stats=overview:AddParagraph({Name="Player Statistics",Description=""})
    local server=overview:AddParagraph({Name="Current Server",Description=""})

    local gamesSec=tab:AddSection({Name="Supported Games",Column=2})
    local gamesHost=customHost(gamesSec,108,false)
    if type(window.MountSupportedGames)=="function" then
        window.MountSupportedGames(gamesHost,options.universeId or game.GameId)
    end

    local quick=tab:AddSection({Name="Server & Quick Actions",Column=2})
    quick:AddButton({Name="Rejoin Server",Callback=options.onRejoin})
    quick:AddButton({Name="Server Hop",Callback=options.onServerHop})
    quick:AddButton({Name="Copy Diagnostic Report",Callback=options.onCopyReport})
    quick:AddButton({Name="Copy Job ID",Callback=function()
        if type(setclipboard)=="function" then setclipboard(tostring(game.JobId)) end
        window:Notify({Title="Copy Job ID",Description=tostring(game.JobId)})
    end})
    quick:AddInput({Name="Job ID",Default=options.defaultJobId or "",Placeholder="Paste JobId...",Callback=options.onJobIdChanged})
    quick:AddButton({Name="Join Job ID",Callback=options.onJoinJobId})

    local community=tab:AddSection({Name="Community & Discord",Column=1})
    local function copy(name,url)
        community:AddButton({Name=name,Callback=function()
            if type(setclipboard)=="function" then setclipboard(url) end
            window:Notify({Title=name,Description=url})
        end})
    end
    copy("Copy Discord Invite",options.discordUrl or "https://discord.gg/Rrxfba6w5w")
    copy("Copy Website",options.websiteUrl or "https://devil-hub.dev")
    community:AddParagraph({Name="About",Description=options.aboutText or ""})

    local last={}
    local function set(handle,index,text)
        text=tostring(text or "")
        if last[index]~=text then last[index]=text;handle:SetDescription(text) end
    end
    local function refresh()
        if heroRef and type(heroRef.Refresh)=="function" then heroRef.Refresh() end
        set(mode,1,(options.getModeBadge and options.getModeBadge() or "").." | "..(options.getSubLine and options.getSubLine() or ""))
        set(stats,2,options.getStatsText and options.getStatsText() or "")
        local players=game:GetService("Players")
        local okP,pCount=pcall(function() return #players:GetPlayers() end)
        set(server,3,string.format("Online: %d/%d | Place %s",okP and pCount or 1,tonumber(players.MaxPlayers) or 0,tostring(game.PlaceId)))
    end
    refresh()
    return {tab=tab,refresh=refresh}
end
return M


end)()
local Core = (function()
-- core.luau | Luau | pure decisions, no Roblox calls | Anime Pixel Legends v2
local Core = {}

-- Game passes, copied from Defs.GamePasses (dump Run_20261207_222204_1 / 0113_Defs.lua, game "[UPD3] Anime Pixel Legends").
-- `client` = what the dumped client scripts do with HasPass(data, key); `server` is always unknown: server scripts are not replicated.
Core.PASSES = {
	{ key = "vip", id = 2075926651, name = "VIP",
		client = "gold VIP tag, bigger Tavern slots and quests, more Auction listings, +25% gems shown in the gem rate",
		server = "daily 1,000 gem gift and the real gem rate are decided by the server" },
	{ key = "speed", id = 2075380687, name = "3x Speed",
		client = "the battle speed button and the MORE menu cycle 1x, 2x, 3x instead of stopping at 2x",
		server = "the speed the fight really runs at is decided by the server" },
	{ key = "bag", id = 2075980738, name = "Bigger Bag",
		client = "gear bag capacity shown as 350 instead of 100",
		server = "the server decides how many items the bag really takes" },
	{ key = "petbag", id = 2075542770, name = "More Pet Storage",
		client = "pet storage capacity shown as 200 instead of 100, no buy prompt in the pets menu",
		server = "the server decides how many pets are really kept" },
	{ key = "autoskip", id = 2074504677, name = "Skip Summon Animation",
		client = "the skip / hide summon animation switches work (animation is played by the client)",
		server = "none needed: the animation is client side" },
	{ key = "drops", id = 2094393419, name = "2x Drops",
		client = "the 2x DROPS labels in Story, Raid and Secret screens",
		server = "the real drop roll is decided by the server" },
	{ key = "instantcrest", id = 2100116130, name = "Instant Crest Roll",
		client = "the crest menu offers the fast roll of hundreds at a time",
		server = "the server decides whether the roll is accepted" },
}
Core.PASS = {}
for _, pass in Core.PASSES do
	Core.PASS[pass.key] = pass
end

Core.STORY_MODES = { "On", "Repeat" }

function Core.passKey(pass)
	return "pass_" .. pass.key
end

-- The set of pass keys the local menus should see as owned.
function Core.forced(cfg)
	local out = {}
	if cfg.passesOn ~= true then
		return out
	end
	for _, pass in Core.PASSES do
		if cfg[Core.passKey(pass)] == true then
			out[pass.key] = true
		end
	end
	return out
end

local function hasId(list, id)
	for _, value in list do
		if tonumber(value) == id then
			return true
		end
	end
	return false
end

-- Marks the passes of `forced` as owned inside the player's data table. The real values are remembered per data table
-- in `memo` (weak keys) so that Core.restore can put them back exactly. Returns how many fields changed.
function Core.inject(data, forced, memo)
	if type(data) ~= "table" then
		return 0
	end
	local rec = memo[data]
	if not rec then
		rec = { own = {}, ids = {} }
		memo[data] = rec
	end
	local changed = 0
	for _, pass in Core.PASSES do
		if forced[pass.key] then
			if type(data.passOwn) ~= "table" then
				data.passOwn = {}
				rec.madeOwn = true
			end
			if type(data.passes) ~= "table" then
				data.passes = {}
				rec.madePasses = true
			end
			if rec.own[pass.key] == nil then
				rec.own[pass.key] = { v = data.passOwn[pass.key] }
			end
			if data.passOwn[pass.key] ~= true then
				data.passOwn[pass.key] = true
				changed += 1
			end
			if rec.ids[pass.id] == nil then
				rec.ids[pass.id] = hasId(data.passes, pass.id)
				if not rec.ids[pass.id] then
					table.insert(data.passes, pass.id)
					changed += 1
				end
			end
		end
	end
	return changed
end

-- Undoes what Core.inject did for passes that are no longer forced (or all of them when `forced` is empty).
function Core.restore(data, forced, memo)
	if type(data) ~= "table" then
		return 0
	end
	local rec = memo[data]
	if not rec then
		return 0
	end
	local changed = 0
	for _, pass in Core.PASSES do
		if not forced[pass.key] then
			if rec.own[pass.key] ~= nil and type(data.passOwn) == "table" then
				data.passOwn[pass.key] = rec.own[pass.key].v
				rec.own[pass.key] = nil
				changed += 1
			end
			if rec.ids[pass.id] == false and type(data.passes) == "table" then
				for index, value in data.passes do
					if tonumber(value) == pass.id then
						table.remove(data.passes, index)
						break
					end
				end
				changed += 1
			end
			rec.ids[pass.id] = nil
		end
	end
	return changed
end

-- What the server really told us about a pass (ignores what Core.inject wrote).
function Core.realOwned(data, key, memo)
	if type(data) ~= "table" then
		return nil
	end
	local rec = memo[data]
	if rec and rec.own[key] ~= nil then
		return rec.own[key].v == true
	end
	return type(data.passOwn) == "table" and data.passOwn[key] == true or false
end

-- Client.Clock.set(n) takes the speed 1..3 the server pushes. While the client 3x is on the clock is given 3, off it gets
-- back what the game itself asked for.
function Core.clockSpeed(on, gameSpeed)
	local own = math.clamp(math.floor(tonumber(gameSpeed) or 1), 1, 3)
	return on == true and 3 or own
end

-- Wave box of the game takes digits only, 5 at most (MoreUI confirm handler).
function Core.waveNumber(value)
	local n = math.floor(tonumber(value) or 0)
	if n < 1 then
		return nil
	end
	return math.min(n, 99999)
end

function Core.codeText(text)
	local clean = tostring(text or ""):match("^%s*(.-)%s*$")
	if clean == "" or #clean > 40 or clean:find("%c") then
		return nil
	end
	return clean
end

---------------------------------------------------------------- settings the game already has
-- Every entry is the exact Setting call the game's own menus send (dump: MoreUI / StoryUI / RaidUI / BossRushUI / UI).
-- ok = the player's data already has the wanted value, so nothing is sent.
function Core.settingPlan(data, cfg)
	local plan = {}
	if type(data) ~= "table" then
		return plan
	end
	local opts = type(data.opts) == "table" and data.opts or {}
	local function add(key, ok, ...)
		table.insert(plan, { key = key, ok = ok, args = table.pack(...) })
	end
	if cfg.autoBattle then
		add("auto", data.auto == true, "auto", true)
	end
	if cfg.keepStory then
		local want = cfg.storyMode == "Repeat" and "repeat" or true
		add("storyAuto", data.storyAuto == want, "storyAuto", want)
	end
	if cfg.keepRaid then
		add("raidAuto", data.raidAuto == true, "raidAuto", true)
	end
	if cfg.keepRush then
		add("rushAuto", opts.rushAuto ~= false, "opt", { "rushAuto", true })
	end
	if cfg.keepSkip then
		add("skipSummon", opts.skipSummon == true, "opt", { "skipSummon", true })
	end
	if cfg.keepHide then
		add("hideSummon", opts.hideSummon == true, "opt", { "hideSummon", true })
	end
	if cfg.keepWaveReset then
		local wave = Core.waveNumber(cfg.waveResetAt)
		if wave then
			add("waveReset", tonumber(opts.waveReset) == wave, "opt", { "waveReset", wave })
		end
	end
	return plan
end

-- Sends a wanted setting again only after the server pushed new data and still shows another value, and gives up for
-- `pause` seconds after `giveUp` such rounds (the server refuses it, for example x3 speed without the real pass).
function Core.newGate(options)
	options = options or {}
	local gate = {
		interval = options.interval or 3,
		wait = options.wait or 12,
		giveUp = options.giveUp or 3,
		pause = options.pause or 60,
		keys = {},
	}
	function gate:state(key)
		local s = self.keys[key]
		if not s then
			s = { tries = 0, sentAt = -1e9, seq = -1, blocked = -1e9, refused = false, sends = 0 }
			self.keys[key] = s
		end
		return s
	end
	function gate:check(key, now, seq, satisfied)
		local s = self:state(key)
		if satisfied then
			s.tries = 0
			s.refused = false
			return false
		end
		if now < s.blocked then
			return false
		end
		if s.sentAt > -1e9 then
			if seq == s.seq then
				if now - s.sentAt < self.wait then
					return false
				end
			else
				if now - s.sentAt < self.interval then
					return false
				end
				s.tries += 1
				if s.tries >= self.giveUp then
					s.blocked = now + self.pause
					s.tries = 0
					s.refused = true
					s.sentAt = -1e9
					return false
				end
			end
		end
		s.sentAt, s.seq = now, seq
		s.sends += 1
		return true
	end
	return gate
end

---------------------------------------------------------------- misc
function Core.merge(defaults, saved)
	local out = {}
	for key, value in defaults do
		local other = nil
		if type(saved) == "table" then
			other = saved[key]
		end
		if other ~= nil and type(other) == type(value) then
			out[key] = type(other) == "table" and table.clone(other) or other
		else
			out[key] = type(value) == "table" and table.clone(value) or value
		end
	end
	return out
end

function Core.enabled(cfg)
	local out = {}
	for key, value in cfg do
		if value == true then
			table.insert(out, key)
		end
	end
	table.sort(out)
	return out
end

-- Picks the player's own data table out of candidate tables (garbage-collector scan): the one the game keeps for
-- the local player has the numbers gems / level / now (server clock) and the tables gear / equip that OnData fills in.
function Core.looksLikeData(t)
	if type(t) ~= "table" then
		return false
	end
	return type(rawget(t, "gems")) == "number" and type(rawget(t, "level")) == "number" and type(rawget(t, "now")) == "number"
		and type(rawget(t, "gear")) == "table" and type(rawget(t, "equip")) == "table"
end

function Core.pickData(candidates)
	local best = nil
	for _, t in candidates do
		if Core.looksLikeData(t) and (best == nil or rawget(t, "now") > rawget(best, "now")) then
			best = t
		end
	end
	return best
end

---------------------------------------------------------------- result handling (Story)
-- Dump Run_20261207_222204_1 / 0068_StoryUI.lua: the result screen buttons send Story("start", stage, diff), Story("next"),
-- Story("retry") and Story("leave"). The battle event "storyend" carries { stage, diff, win, ... }.
Core.WIN_CHOICES = { "Next Stage", "Replay", "Infinite" }
Core.LOSE_CHOICES = { "Retry", "Infinite" }

-- `story` offers Stage(n) (nil past the last stage) and DiffId(value); both come from Shared.Story.
function Core.resultPlan(result, cfg, story)
	if type(result) ~= "table" or cfg.resultOn ~= true then
		return nil
	end
	local stage = tonumber(result.stage)
	if not stage or stage < 1 then
		return nil
	end
	stage = math.floor(stage)
	local diff = result.diff
	if story and type(story.DiffId) == "function" then
		local ok, id = pcall(story.DiffId, diff)
		if ok and id then
			diff = id
		end
	end
	local choice = result.win and cfg.winChoice or cfg.loseChoice
	if choice == "Infinite" then
		return { label = "Infinite", args = table.pack("leave") }
	end
	if result.win and choice == "Next Stage" then
		local nextStage = story and story.Stage and story.Stage(stage + 1) or nil
		if nextStage then
			return { label = "Next Stage", args = table.pack("start", stage + 1, diff) }
		end
		return { label = "Replay (last stage)", args = table.pack("start", stage, diff) }
	end
	return { label = result.win and "Replay" or "Retry", args = table.pack("start", stage, diff) }
end

Core.RUSH_WIN_CHOICES = { "Continue", "Quit & Bank" }
Core.RUSH_END_CHOICES = { "Try Again", "Leave" }

-- Boss Rush prompt after each beast (0019_BossRushUI.lua): Rush("continue") or Rush("quit").
function Core.rushWinPlan(cfg)
	if cfg.rushResultOn ~= true then
		return nil
	end
	if cfg.rushWinChoice == "Quit & Bank" then
		return { label = "Quit & Bank", args = table.pack("quit") }
	end
	return { label = "Continue", args = table.pack("continue") }
end

-- Rush("start", rushId) again, or Rush("leave"); `payload` is the "rushend" event table.
function Core.rushEndPlan(payload, cfg)
	if cfg.rushResultOn ~= true or type(payload) ~= "table" then
		return nil
	end
	if cfg.rushEndChoice == "Leave" or type(payload.rush) ~= "string" then
		return { label = "Leave", args = table.pack("leave") }
	end
	return { label = "Try Again", args = table.pack("start", payload.rush) }
end

Core.ELEM_END_CHOICES = { "Try Again", "Leave" }

-- ElemRush("start", bossKey) again, or ElemRush("leave"); `payload` is the "erushend" event table.
function Core.elemEndPlan(payload, cfg)
	if cfg.elemResultOn ~= true or type(payload) ~= "table" then
		return nil
	end
	if cfg.elemEndChoice == "Leave" or type(payload.key) ~= "string" then
		return { label = "Leave", args = table.pack("leave") }
	end
	return { label = "Try Again", args = table.pack("start", payload.key) }
end

---------------------------------------------------------------- rewards
-- Every entry is a Claim call the game's own menus send (0035_Menus.lua): daily, all (missions + bonus), milestone <id>,
-- offline, group. `flags` is what Meta.Claimable(data) answered; `meta` offers Milestones and MilestoneProgress.
function Core.claimPlan(data, flags, meta, cfg, groupOpen)
	local plan = {}
	if type(data) ~= "table" or type(flags) ~= "table" then
		return plan
	end
	if cfg.claimDaily and flags.daily then
		table.insert(plan, { label = "daily", args = table.pack("daily") })
	end
	if cfg.claimMissions and flags.missions then
		table.insert(plan, { label = "missions", args = table.pack("all") })
	end
	if cfg.claimMilestones and meta and type(meta.Milestones) == "table" and type(meta.MilestoneProgress) == "function" then
		local done = type(data.ms) == "table" and data.ms or {}
		for _, milestone in ipairs(meta.Milestones) do
			if not done[milestone.id] and #plan < 40 then
				local ok, progress = pcall(meta.MilestoneProgress, data, milestone)
				if ok and (tonumber(progress) or 0) >= (tonumber(milestone.goal) or math.huge) then
					table.insert(plan, { label = "milestone " .. tostring(milestone.id), args = table.pack("milestone", milestone.id) })
				end
			end
		end
	end
	if cfg.claimOffline and type(data.offline) == "table" then
		table.insert(plan, { label = "offline", args = table.pack("offline") })
	end
	if cfg.claimGroup and groupOpen and data.groupGift ~= true then
		table.insert(plan, { label = "group", args = table.pack("group") })
	end
	return plan
end

---------------------------------------------------------------- token shops
-- 0143_TokenShop.lua: TokenShop("buy", shopId, itemId). `tshop` is the Shared.TokenShop module, `left(shop, item)` answers
-- TokenShop.Left with the week and day keys of the moment, `wanted` is cfg.shopItems ("shop.item" = true).
function Core.shopPlan(data, tshop, left, wanted)
	local plan = {}
	if type(data) ~= "table" or type(tshop) ~= "table" or type(tshop.Shops) ~= "table" or type(wanted) ~= "table" then
		return plan
	end
	local shopIds = {}
	for shopId in tshop.Shops do
		table.insert(shopIds, shopId)
	end
	table.sort(shopIds)
	for _, shopId in shopIds do
		local shop = tshop.Shops[shopId]
		local coins = tshop.Coins(data, shopId)
		for _, item in ipairs(shop.items or {}) do
			if wanted[shopId .. "." .. item.id] == true then
				local remaining = tonumber(left(shopId, item.id)) or 0
				if remaining > 0 and coins >= item.price then
					table.insert(plan, { label = shopId .. "." .. item.id, shop = shopId, item = item.id, count = math.min(remaining, math.floor(coins / item.price)) })
					coins -= item.price * math.min(remaining, math.floor(coins / item.price))
				end
			end
		end
	end
	return plan
end

---------------------------------------------------------------- gear
-- 0035_Menus.lua: Gear("salvagemany", { ids }) and Gear("upgrade", id). Pieces live in data.gear[id] = { t, r, l, lk },
-- worn ids are in data.equip[charKey] = { id, ... }. Meta.Wearer(data, id) tells a worn piece.
function Core.sellPlan(data, meta, maxRarity, limit)
	local ids = {}
	if type(data) ~= "table" or type(data.gear) ~= "table" or (tonumber(maxRarity) or 0) < 1 then
		return ids
	end
	local worn = {}
	for _, list in pairs(type(data.equip) == "table" and data.equip or {}) do
		if type(list) == "table" then
			for _, id in ipairs(list) do
				worn[id] = true
			end
		end
	end
	for id, piece in pairs(data.gear) do
		if type(piece) == "table" and (tonumber(piece.r) or math.huge) <= maxRarity and piece.lk ~= true and not worn[id] then
			table.insert(ids, id)
		end
	end
	table.sort(ids, function(a, b)
		return tostring(a) < tostring(b)
	end)
	while #ids > (limit or 50) do
		table.remove(ids)
	end
	return ids
end

-- Next worn piece the gems can upgrade: { id } or nil. `meta` offers GearMaxLevel and UpgradeCost(piece).
function Core.upgradePlan(data, meta, keepGems)
	if type(data) ~= "table" or type(data.gear) ~= "table" or type(meta) ~= "table" then
		return nil
	end
	local gems = tonumber(data.gems) or 0
	local best = nil
	for _, list in pairs(type(data.equip) == "table" and data.equip or {}) do
		if type(list) == "table" then
			for _, id in ipairs(list) do
				local piece = data.gear[id]
				if type(piece) == "table" and (tonumber(piece.l) or 0) < meta.GearMaxLevel then
					local ok, cost = pcall(meta.UpgradeCost, piece)
					if ok and type(cost) == "number" and gems - cost >= (tonumber(keepGems) or 0) then
						if best == nil or cost < best.cost then
							best = { id = id, cost = cost }
						end
					end
				end
			end
		end
	end
	return best
end

---------------------------------------------------------------- levelling
-- 0034_LevelUI.lua: Level("scroll", charKey, scrollId, 1 or 10). data.team = { charKey, ... }, data.scrolls[scrollId] = count,
-- Defs.LevelOf(data, charKey) = level, cap. `scrolls` is Balance.Scrolls (id, xp).
Core.SCROLL_PREFS = { "Small First", "Large First" }

function Core.levelPlan(data, levelOf, scrolls, pref)
	if type(data) ~= "table" or type(data.team) ~= "table" or type(data.scrolls) ~= "table" or type(scrolls) ~= "table" then
		return nil
	end
	local ordered = table.clone(scrolls)
	table.sort(ordered, function(a, b)
		if pref == "Large First" then
			return a.xp > b.xp
		end
		return a.xp < b.xp
	end)
	for _, charKey in ipairs(data.team) do
		local ok, level, cap = pcall(levelOf, data, charKey)
		if ok and type(level) == "number" and type(cap) == "number" and level < cap then
			for _, scroll in ordered do
				if (tonumber(data.scrolls[scroll.id]) or 0) >= 1 then
					return { charKey = charKey, scrollId = scroll.id, count = 1 }
				end
			end
		end
	end
	return nil
end

---------------------------------------------------------------- summon
Core.SUMMON_COUNTS = { "1", "10", "50" }

function Core.summonCount(text)
	local n = tonumber(text)
	if n == 1 or n == 10 or n == 50 then
		return n
	end
	return 10
end

-- Whether another summon should be tried now. `cost` is Defs.SummonCost for the chosen count.
function Core.summonReady(data, cost, now, nextAt, reserve)
	if type(data) ~= "table" or now < nextAt then
		return false
	end
	return (tonumber(data.gems) or 0) - (tonumber(cost) or math.huge) >= (tonumber(reserve) or 0)
end

---------------------------------------------------------------- timed starts
-- Returns true when `kind` may fire an attempt again (interval seconds since the last one).
function Core.due(last, now, interval)
	return now - last >= math.max(5, tonumber(interval) or 30)
end

---------------------------------------------------------------- secret boss offer
-- 0062_SecretUI.lua: the battle event "secret" with op = "offer" opens a prompt whose buttons send Secret("fight") or
-- Secret("ignore").
Core.SECRET_CHOICES = { "Fight", "Ignore" }

function Core.secretPlan(payload, cfg)
	if cfg.secretOn ~= true or type(payload) ~= "table" or payload.op ~= "offer" then
		return nil
	end
	if cfg.secretChoice == "Ignore" then
		return { label = "ignore", args = table.pack("ignore") }
	end
	return { label = "fight", args = table.pack("fight") }
end

---------------------------------------------------------------- world boss
-- 0084_WorldBossUI.lua: WorldBoss("fight") while Shared.WorldBoss.Up(Tavern.Now()) holds.
function Core.worldBossReady(isUp, now, last, interval)
	return isUp == true and now - last >= math.max(5, tonumber(interval) or 20)
end

---------------------------------------------------------------- tavern
-- 0070_TavernUI.lua: a finished expedition (left <= 0 in Tavern.Runs) is collected with Tavern("collect", slotKey).
function Core.tavernPlan(runs)
	local plan = {}
	for _, entry in ipairs(type(runs) == "table" and runs or {}) do
		if type(entry) == "table" and type(entry.slot) == "string" and (tonumber(entry.left) or 1) <= 0 then
			table.insert(plan, { label = "collect " .. entry.slot, args = table.pack("collect", entry.slot, nil) })
		end
	end
	return plan
end

---------------------------------------------------------------- awakening
-- 0074_UI.lua: Evolve(charKey) when Defs.CanAwaken(data, charKey) answers true, Evolve(charKey, "craftmedal") when it says
-- "craft it with N ore". `can` is Defs.CanAwaken, `craftCost` Defs.MedalCraftCost.
function Core.awakenPlan(data, can, craftCost, cfg)
	if type(data) ~= "table" or type(data.team) ~= "table" then
		return nil
	end
	for _, charKey in ipairs(data.team) do
		local ok, canNow, reason = pcall(can, data, charKey)
		if ok and canNow == true then
			return { label = "awaken " .. tostring(charKey), args = table.pack(charKey) }
		end
		if ok and cfg.craftMedals == true and type(reason) == "string" and reason:find("craft it with", 1, true) and type(craftCost) == "function" then
			local okCost, cost = pcall(craftCost, charKey)
			if okCost and type(cost) == "number" and (tonumber(data.ore) or 0) >= cost then
				return { label = "medal " .. tostring(charKey), args = table.pack(charKey, "craftmedal") }
			end
		end
	end
	return nil
end

---------------------------------------------------------------- spare pets
-- 0056_PetsUI.lua: Pet("extras") sells the spare copies the game itself lists in Pets.Extras(data) (rare and epic, no
-- stars, not shiny; the best copy of each pet stays).
function Core.extrasReady(list)
	return type(list) == "table" and #list > 0
end

---------------------------------------------------------------- crest roll
-- 0021_CrestsUI.lua: Crest("auto", { charKey, rarityIndex }) answers { crest, hit, out, pending, old }. A pending result is
-- settled with Crest("replace") or Crest("keep"). `rank` maps a crest id to its rarity index.
function Core.crestDecision(result, rank)
	if type(result) ~= "table" or not result.pending then
		return nil
	end
	local new = tonumber(rank(result.crest))
	local old = tonumber(rank(result.old))
	if result.old == nil or old == nil then
		return "replace"
	end
	if new ~= nil and new >= old then
		return "replace"
	end
	return "keep"
end

function Core.crestRarityIndex(names, name)
	for index, value in ipairs(names) do
		if value == name then
			return index
		end
	end
	return nil
end

---------------------------------------------------------------- best pet and best team
-- Pets: data.petBag[id] = { k, st (stars), sh (shiny marker), s (rolled stats), lk }, data.petId = worn pet, the Pet remote
-- takes ("equip", id). Order is the game's own (Pets.Best picks by rarity); ties go to the bigger Pets.Mult(stars, shiny) and
-- then to Pets.Quality. rows = { { id, rarity, mult, quality } }.
local function better(a, b, fields)
	for _, field in fields do
		local x, y = tonumber(a[field]) or 0, tonumber(b[field]) or 0
		if x ~= y then
			return x > y
		end
	end
	return tostring(a.id) < tostring(b.id)
end

function Core.bestPet(rows)
	local best = nil
	for _, row in rows do
		if type(row) == "table" and row.id ~= nil and (best == nil or better(row, best, { "rarity", "mult", "quality" })) then
			best = row
		end
	end
	return best and best.id or nil
end

-- nil when the worn pet is already the best one (or there is nothing to wear).
function Core.petPlan(worn, rows)
	local best = Core.bestPet(rows)
	if best == nil or best == worn then
		return nil
	end
	return { id = best }
end

-- Units: data.owned[id], data.team = list of ids, TeamSize = 4, the SetTeam event takes the whole list and the game restarts
-- the wave when the team changes. rows = { { id, power } }; `blocked(id)` is TavernUI.Blocked (a unit away on an expedition).
function Core.bestTeam(rows, size, blocked)
	local list = {}
	for _, row in rows do
		if type(row) == "table" and row.id ~= nil and tonumber(row.power) and not (blocked and blocked(row.id)) then
			table.insert(list, row)
		end
	end
	table.sort(list, function(a, b)
		return better(a, b, { "power" })
	end)
	local team = {}
	for index = 1, math.min(math.floor(tonumber(size) or 0), #list) do
		table.insert(team, list[index].id)
	end
	return team
end

-- Keeps the worn units in their slots and only swaps in what is missing; nil when the same units are already in.
function Core.teamPlan(current, best)
	if type(best) ~= "table" or #best == 0 then
		return nil
	end
	local want = {}
	for _, id in best do
		want[id] = true
	end
	local have, same = {}, #current == #best
	for _, id in current do
		have[id] = true
		if not want[id] then
			same = false
		end
	end
	if same then
		return nil
	end
	local team, spare = {}, {}
	for _, id in best do
		if not have[id] then
			table.insert(spare, id)
		end
	end
	for _, id in current do
		if want[id] then
			table.insert(team, id)
		elseif #spare > 0 then
			table.insert(team, table.remove(spare, 1))
		end
	end
	for _, id in spare do
		table.insert(team, id)
	end
	return { team = team }
end

-- 1234 -> "1.2K": the short form the unit list shows for a power value.
function Core.shortNumber(value)
	local n = tonumber(value)
	if not n or n ~= n or n == math.huge or n == -math.huge then
		return "?"
	end
	local steps = { { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }
	for _, step in steps do
		if math.abs(n) >= step[1] then
			return (("%.1f"):format(n / step[1]):gsub("%.0$", "")) .. step[2]
		end
	end
	return tostring(math.floor(n + 0.5))
end

---------------------------------------------------------------- tavern expeditions, ramen, pet fusing
-- Tavern("send", mission.idx, partyIds): the party must be exactly mission.size units and every requirement must be met
-- (Tavern.Met(data, mission, party).full and .all). `fits(req, id)` is Tavern.Fits, `met(party)` wraps Tavern.Met. candidates
-- come weakest first so the strong units stay home. Returns the party or nil when it cannot be staffed.
function Core.tavernParty(mission, candidates, fits, met)
	if type(mission) ~= "table" or type(mission.reqs) ~= "table" then
		return nil
	end
	local party, used = {}, {}
	local function add(id)
		if not used[id] and #party < mission.size then
			used[id] = true
			table.insert(party, id)
			return true
		end
		return false
	end
	for _, req in ipairs(mission.reqs) do
		local have = 0
		for _, id in party do
			if fits(req, id) then
				have += 1
			end
		end
		for _, id in candidates do
			if have >= req.n then
				break
			end
			if not used[id] and fits(req, id) and add(id) then
				have += 1
			end
		end
	end
	for _, id in candidates do
		if #party >= mission.size then
			break
		end
		add(id)
	end
	local result = met(party)
	if type(result) == "table" and result.full and result.all then
		return party
	end
	return nil
end

-- The unsent mission (`took[tostring(idx)]` marks a sent one) with the longest run first. `try(mission)` answers a party or nil.
function Core.tavernChoice(board, took, free, try)
	if (tonumber(free) or 0) <= 0 or type(board) ~= "table" then
		return nil
	end
	local list = {}
	for _, mission in ipairs(board) do
		if not (type(took) == "table" and took[tostring(mission.idx)]) then
			table.insert(list, mission)
		end
	end
	table.sort(list, function(a, b)
		return (tonumber(a.hours) or 0) > (tonumber(b.hours) or 0)
	end)
	for _, mission in list do
		local party = try(mission)
		if party then
			return mission, party
		end
	end
	return nil
end

-- Free reroll only (Tavern.FreeRerolls per day, then it costs gems): only when nothing on the board can be staffed.
function Core.tavernReroll(rerolls, freeRerolls, anyStaffable, unsent)
	return anyStaffable == false and (tonumber(unsent) or 0) > 0 and (tonumber(rerolls) or 0) < (tonumber(freeRerolls) or 0)
end

-- Ramen("eat", mealId, replace) when no meal is active and one is in the bag, Ramen("cook", mealId, qty) when it can be cooked.
-- `s` = { active, food, maxCook }.
function Core.ramenPlan(s, cfg)
	if type(s) ~= "table" or type(cfg) ~= "table" or cfg.ramenMeal == nil or cfg.ramenMeal == "" then
		return nil
	end
	if s.active then
		return nil
	end
	if (tonumber(s.food) or 0) >= 1 then
		return { action = "eat", args = table.pack("eat", cfg.ramenMeal, false) }
	end
	local qty = math.min(math.floor(tonumber(s.maxCook) or 0), math.max(1, math.floor(tonumber(cfg.ramenCook) or 1)))
	if qty >= 1 then
		return { action = "cook", args = table.pack("cook", cfg.ramenMeal, qty) }
	end
	return nil
end

-- Pet("fuse", targetId, fodderId): the best pet that is below max stars and has a spare copy the game itself would feed it
-- (Pets.Fodder: same kind, not worn, not locked). rows = { { id, rarity, stars, mult } }, `fodderOf(id)` = Pets.Fodder.
function Core.fusePlan(rows, fodderOf, maxStars)
	local list = {}
	for _, row in rows do
		if type(row) == "table" and row.id ~= nil and (tonumber(row.stars) or 0) < (tonumber(maxStars) or 0) then
			table.insert(list, row)
		end
	end
	table.sort(list, function(a, b)
		return better(a, b, { "rarity", "mult" })
	end)
	for _, row in list do
		local fodder = fodderOf(row.id)
		if fodder ~= nil and fodder ~= row.id then
			return { target = row.id, fodder = fodder }
		end
	end
	return nil
end

---------------------------------------------------------------- loot bags and guild chests
-- Inventory buttons (0031_InventoryUI.lua): "OPEN 1" on the guild loot bag calls Guild("openbag") when Pets.Eggs(data, "lootbag")
-- is above 0, on the world boss bag WorldBoss("openbag") when Pets.Eggs(data, "wbbag") is above 0.
function Core.bagPlan(lootbag, wbbag)
	local plan = {}
	if (tonumber(lootbag) or 0) >= 1 then
		table.insert(plan, { remote = "Guild", label = "guild loot bag" })
	end
	if (tonumber(wbbag) or 0) >= 1 then
		table.insert(plan, { remote = "WorldBoss", label = "world boss bag" })
	end
	return plan
end

-- Guild screen calls (0029_GuildUI.lua): "checkin" (daily), "claim" (daily guild chest), "bossclaim" (boss loot). The state that
-- enables each button comes from Guild("view"), whose fields are not traced, so all three are tried and a refusal is just noted.
Core.GUILD_CALLS = { "checkin", "claim", "bossclaim" }

return Core

end)()
local Visual = (function()
-- visual.luau | Luau | picture lists and banner for the menu (no game logic) | Anime Champions X v1
local Visual = {}

Visual.RARITY = {
	Common = Color3.fromRGB(160, 160, 168),
	Uncommon = Color3.fromRGB(90, 200, 110),
	Rare = Color3.fromRGB(70, 150, 250),
	Epic = Color3.fromRGB(160, 105, 250),
	Legendary = Color3.fromRGB(245, 185, 45),
	Mythic = Color3.fromRGB(240, 80, 130),
	Secret = Color3.fromRGB(255, 75, 70),
}
Visual.PLAIN = Color3.fromRGB(120, 120, 130)
Visual.ACCENT = Color3.fromRGB(165, 90, 255)

local ROW, ROW_BG, ROW_ON = 62, Color3.fromRGB(19, 19, 23), Color3.fromRGB(27, 22, 38)
local EDGE = Color3.fromRGB(40, 40, 48)

local function make(class, props, parent)
	local inst = Instance.new(class)
	for key, value in props do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end

local function corner(parent, radius)
	make("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function edge(parent, color)
	return make("UIStroke", { Thickness = 1, Color = color or EDGE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end

local function tint(color, amount)
	return Color3.fromRGB(20, 20, 24):Lerp(color, amount)
end

local function label(parent, props)
	local base = {
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextColor3 = Color3.fromRGB(230, 230, 235),
		TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9, Text = "",
	}
	for key, value in props do
		base[key] = value
	end
	return make("TextLabel", base, parent)
end

local function button(parent, props)
	local base = {
		AutoButtonColor = false, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 11,
		TextColor3 = Color3.fromRGB(220, 220, 225), BackgroundColor3 = ROW_BG, ZIndex = 8, Text = "",
	}
	for key, value in props do
		base[key] = value
	end
	local inst = make("TextButton", base, parent)
	corner(inst, 7)
	return inst
end

-- Head-and-shoulders view of a champion model clone. Returns false when there is nothing to show.
function Visual.portrait(parent, model)
	if not model then
		return false
	end
	local ok = pcall(function()
		local view = make("ViewportFrame", {
			Name = "Portrait", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 10,
			Ambient = Color3.fromRGB(210, 210, 215), LightColor = Color3.fromRGB(255, 255, 255),
		}, parent)
		local world = make("WorldModel", {}, view)
		model.Parent = world
		local box, size = model:GetBoundingBox()
		local head = model:FindFirstChild("Head", true)
		local target = head and head:IsA("BasePart") and head.Position - Vector3.new(0, size.Y * 0.08, 0)
			or box.Position + Vector3.new(0, size.Y * 0.2, 0)
		local look = model:GetPivot().LookVector
		local camera = make("Camera", { FieldOfView = 30 }, view)
		camera.CFrame = CFrame.lookAt(target + look * math.max(4, size.Y * 1.05), target)
		view.CurrentCamera = camera
	end)
	return ok
end

-- Picture list: optional search box, filter chips, rows (icon, title, badge, subtitle, tick box) and a footer button.
-- item: { key, title, badge, badgeColor, sub, image, model = function() -> Model?, color, group, checked (nil = no box), tap }
-- opts: { empty, search = bool, chips = { names }, footer = { text, tap } }
function Visual.list(card, opts)
	local top = 6
	local query, chosen, last = "", nil, {}
	local rows, chipButtons = {}, {}
	local list = { rows = rows }
	local render

	if opts.search then
		local box = make("TextBox", {
			Name = "NCSearch", BackgroundColor3 = ROW_BG, BorderSizePixel = 0, Position = UDim2.fromOffset(8, top),
			Size = UDim2.new(1, -16, 0, 28), Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false, Text = "",
			PlaceholderText = "Search...", PlaceholderColor3 = Color3.fromRGB(110, 110, 120),
			TextColor3 = Color3.fromRGB(230, 230, 235), ZIndex = 8,
		}, card)
		corner(box, 7)
		edge(box)
		pcall(function()
			box:GetPropertyChangedSignal("Text"):Connect(function()
				query = string.lower(box.Text)
				render(0)
			end)
		end)
		top += 34
	end

	if opts.chips then
		local bar = make("ScrollingFrame", {
			Name = "NCChips", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(8, top),
			Size = UDim2.new(1, -16, 0, 26), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
			ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0, ZIndex = 7,
		}, card)
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
		}, bar)
		for index, name in opts.chips do
			local color = Visual.RARITY[name] or Visual.ACCENT
			local chip = button(bar, {
				Name = "Chip", Text = name, TextColor3 = color, BackgroundColor3 = tint(color, 0.16),
				Size = UDim2.fromOffset(14 + #name * 7, 22), LayoutOrder = index,
			})
			chipButtons[name] = edge(chip, tint(color, 0.3))
			chip.Activated:Connect(function()
				chosen = chosen ~= name and name or nil
				for other, stroke in chipButtons do
					local base = Visual.RARITY[other] or Visual.ACCENT
					stroke.Color = other == chosen and base or tint(base, 0.3)
				end
				render(0)
			end)
		end
		top += 30
	end

	local bottom = opts.footer and 38 or 6
	local scroll = make("ScrollingFrame", {
		Name = "NCList", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(8, top),
		Size = UDim2.new(1, -16, 1, -(top + bottom)), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = Visual.ACCENT, ZIndex = 7,
	}, card)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
	local empty = label(card, {
		Name = "NCEmpty", Position = UDim2.fromOffset(12, top + 6), Size = UDim2.new(1, -24, 0, 18), Text = opts.empty or "",
		TextColor3 = Color3.fromRGB(125, 125, 135), Font = Enum.Font.Gotham,
	})

	if opts.footer then
		local foot = button(card, {
			Name = "NCFooter", Text = opts.footer.text, Position = UDim2.new(0, 8, 1, -34), Size = UDim2.new(1, -16, 0, 28),
			TextSize = 12,
		})
		edge(foot)
		foot.Activated:Connect(function()
			opts.footer.tap()
		end)
	end

	local function create()
		local frame = button(scroll, { Name = "Row", Size = UDim2.new(1, -6, 0, ROW) })
		local stroke = edge(frame)
		local holder = make("Frame", {
			Name = "Icon", Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(48, 48), BorderSizePixel = 0, ZIndex = 9,
		}, frame)
		corner(holder, 9)
		local holderEdge = edge(holder)
		local art = make("ImageLabel", {
			Name = "Art", BackgroundTransparency = 1, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4),
			ScaleType = Enum.ScaleType.Fit, ZIndex = 10, Image = "",
		}, holder)
		pcall(function()
			art.ResampleMode = Enum.ResamplerMode.Pixelated
		end)
		local dot = make("Frame", {
			Name = "Dot", Position = UDim2.new(1, -6, 0, -3), Size = UDim2.fromOffset(9, 9), BorderSizePixel = 0, ZIndex = 11,
		}, holder)
		corner(dot, 5)
		local head = make("Frame", {
			Name = "Head", BackgroundTransparency = 1, Position = UDim2.fromOffset(66, 11), Size = UDim2.new(1, -104, 0, 18), ZIndex = 9,
			ClipsDescendants = true,
		}, frame)
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}, head)
		local title = label(head, {
			Name = "Title", Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1,
			Font = Enum.Font.GothamBold,
		})
		make("UISizeConstraint", { MaxSize = Vector2.new(165, 18) }, title)
		local badge = label(head, {
			Name = "Badge", Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2,
			TextSize = 10, BackgroundTransparency = 0,
		})
		corner(badge, 5)
		make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, badge)
		local sub = label(frame, {
			Name = "Sub", Position = UDim2.fromOffset(66, 34), Size = UDim2.new(1, -104, 0, 15), TextSize = 11,
			Font = Enum.Font.Gotham, TextColor3 = Color3.fromRGB(130, 130, 142),
		})
		local box = label(frame, {
			Name = "Check", Position = UDim2.new(1, -31, 0.5, -11), Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 0,
			TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, TextSize = 14,
		})
		corner(box, 6)
		local row = {
			frame = frame, stroke = stroke, holder = holder, holderEdge = holderEdge, art = art, dot = dot,
			title = title, badge = badge, sub = sub, box = box, built = false,
		}
		frame.Activated:Connect(function()
			if row.tap then
				row.tap()
			end
		end)
		return row
	end

	local function apply(row, item, order)
		local color = item.color or Visual.PLAIN
		row.tap = item.tap
		row.frame.LayoutOrder = order
		row.frame.BackgroundColor3 = item.checked and ROW_ON or ROW_BG
		row.stroke.Color = item.checked and tint(Visual.ACCENT, 0.55) or EDGE
		row.holder.BackgroundColor3 = tint(color, 0.18)
		row.holderEdge.Color = tint(color, 0.5)
		row.dot.BackgroundColor3 = color
		row.title.Text = item.title or ""
		row.badge.Visible = item.badge ~= nil
		row.badge.Text = item.badge or ""
		local badgeColor = item.badgeColor or color
		row.badge.TextColor3 = badgeColor
		row.badge.BackgroundColor3 = tint(badgeColor, 0.2)
		row.sub.Text = item.sub or ""
		row.box.Visible = item.checked ~= nil
		row.box.BackgroundColor3 = item.checked and Visual.ACCENT or Color3.fromRGB(10, 10, 13)
		row.box.Text = item.checked and "✓" or ""
		if row.art.Image ~= (item.image or "") then
			row.art.Image = item.image or ""
		end
		-- item.rect = { x, y, w, h } cuts one sprite out of an atlas sheet (the game keeps its icons that way)
		local rect = item.rect
		row.art.ImageRectOffset = rect and Vector2.new(rect[1], rect[2]) or Vector2.new()
		row.art.ImageRectSize = rect and Vector2.new(rect[3], rect[4]) or Vector2.new()
	end

	-- budget limits how many 3D models are built per update, so slow phones do not hitch.
	render = function(budget)
		local seen, shown = {}, 0
		for index, item in last do
			local text = string.lower(table.concat({ item.title or "", item.badge or "", item.sub or "", item.group or "" }, " "))
			if (query == "" or string.find(text, query, 1, true)) and (not chosen or item.group == chosen) then
				local row = rows[item.key]
				if not row then
					row = create()
					rows[item.key] = row
				end
				seen[item.key] = true
				shown += 1
				apply(row, item, index)
				row.frame.Visible = true
				if item.model and not row.built and budget > 0 then
					budget -= 1
					row.built = true
					if not Visual.portrait(row.art, item.model()) then
						label(row.art, { Size = UDim2.fromScale(1, 1), Text = "?", TextSize = 18, TextXAlignment = Enum.TextXAlignment.Center })
					end
				end
			end
		end
		local alive = {}
		for _, item in last do
			alive[item.key] = true
		end
		for key, row in rows do
			if not alive[key] then
				row.frame:Destroy()
				rows[key] = nil
			elseif not seen[key] then
				row.frame.Visible = false
			end
		end
		empty.Visible = shown == 0
	end

	function list.update(items, budget)
		last = items
		render(budget or 3)
	end

	return list
end

-- Wide banner with an emblem, a title and several live text lines.
function Visual.banner(card)
	local art = make("ImageLabel", {
		Name = "NCBanner", BackgroundColor3 = ROW_BG, BorderSizePixel = 0,
		Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 104), ScaleType = Enum.ScaleType.Crop, ZIndex = 7, Image = "",
	}, card)
	corner(art, 10)
	edge(art, tint(Visual.ACCENT, 0.35))
	local shade = make("Frame", {
		BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 0.3, BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 1, -42), Size = UDim2.new(1, 0, 0, 42), ZIndex = 8,
	}, art)
	corner(shade, 10)
	local emblem = make("ImageLabel", {
		Name = "Emblem", BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 3), Size = UDim2.fromOffset(36, 36),
		ScaleType = Enum.ScaleType.Fit, ZIndex = 9, Image = "",
	}, shade)
	local title = label(shade, {
		Name = "Title", Position = UDim2.fromOffset(50, 5), Size = UDim2.new(1, -56, 0, 18), TextSize = 14,
		Font = Enum.Font.GothamBold,
	})
	local subtitle = label(shade, {
		Name = "Subtitle", Position = UDim2.fromOffset(50, 23), Size = UDim2.new(1, -56, 0, 14), TextSize = 11,
		TextColor3 = Visual.ACCENT:Lerp(Color3.new(1, 1, 1), 0.35),
	})
	local lines = label(card, {
		Name = "NCLines", Position = UDim2.fromOffset(12, 118), Size = UDim2.new(1, -24, 1, -124), TextSize = 12,
		Font = Enum.Font.Gotham, TextColor3 = Color3.fromRGB(180, 180, 190), TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	return function(info)
		if art.Image ~= (info.image or "") then
			art.Image = info.image or ""
		end
		if emblem.Image ~= (info.emblem or "") then
			emblem.Image = info.emblem or ""
		end
		title.Text = info.title or ""
		subtitle.Text = info.subtitle or ""
		lines.Text = table.concat(info.lines or {}, "\n")
	end
end

return Visual

end)()
Core.Premium = (function()
-- premium.luau | Luau (executor) | Anime Pixel Legends | key tier, header badge, Free/Premium switches
-- Badge code is the Anime Champions X one (anime-champions-x-v1/src/premium.luau, P.mount / P.badge), unchanged.
local P = {}

-- Switches that need a premium key. Tier comes only from the authenticated key session (DevilPrivateFeatures.premium),
-- never from the key text. The game pass unlock, farm, summon, rewards, shop and upgrades stay free.
P.LOCKED = { "clientSpeed", "autoBestPet", "autoBestTeam", "petFuseOn", "bagsOn", "guildOn", "tavernSend", "tavernReroll", "ramenOn", "kaitun" }

function P.isLocked(key)
	return table.find(P.LOCKED, key) ~= nil
end

function P.access(features)
	local verified = type(features) == "table" and type(features.premium) == "boolean"
	local premium = verified and features.premium == true
	return {
		verified = verified, premium = premium,
		tier = verified and (premium and "PREMIUM" or "FREE") or "VERIFYING",
		features = verified and features or nil,
	}
end

-- A saved premium switch means nothing on a free or unverified key. Returns the keys that were switched off.
function P.enforce(access, cfg)
	local off = {}
	if access.premium then
		return off
	end
	for _, key in P.LOCKED do
		if cfg[key] == true then
			cfg[key] = false
			table.insert(off, key)
		end
	end
	return off
end

function P.mount(window,features)
    local native=window.NativeWindow or window.Window
    local title=native and native.Title
    local gui=window.Gui or (native and native.ScreenGui)
    if not title or not title.Parent then return nil end
    local header=title.Parent
    local original={Parent=header,Size=title.Size,Position=title.Position,AnchorPoint=title.AnchorPoint,
        AutomaticSize=title.AutomaticSize,LayoutOrder=title.LayoutOrder,TextTruncate=title.TextTruncate,
        TextWrapped=title.TextWrapped,TextScaled=title.TextScaled,ClipsDescendants=title.ClipsDescendants}
    local premium=nil
    if type(features)=="table" then premium=features.premium end
    local verified=type(premium)=="boolean"
    local text=verified and (premium and "PREMIUM" or "FREE") or "VERIFYING"
    local color=verified and (premium and Color3.fromRGB(255,210,100) or Color3.fromRGB(111,213,255)) or Color3.fromRGB(160,170,185)
    local row=Instance.new("Frame")
    row.Name="NullCoreAccessRow";row.Position=original.Position
    row.BackgroundTransparency=1;row.BorderSizePixel=0;row.ClipsDescendants=true
    row.Size=UDim2.new(1,-(original.Position.X.Offset+88),0,math.max(24,original.Size.Y.Offset))
    row.ZIndex=title.ZIndex;row.Parent=header
    local list=Instance.new("UIListLayout")
    list.Name="HeaderFlow";list.FillDirection=Enum.FillDirection.Horizontal
    list.SortOrder=Enum.SortOrder.LayoutOrder;list.VerticalAlignment=Enum.VerticalAlignment.Center
    list.Padding=UDim.new(0,8);list.Parent=row
    title.Parent=row;title.LayoutOrder=1;title.Position=UDim2.fromOffset(0,0);title.AnchorPoint=Vector2.new(0,0)
    title.AutomaticSize=Enum.AutomaticSize.None;title.TextWrapped=false;title.TextScaled=false
    title.TextTruncate=Enum.TextTruncate.AtEnd;title.ClipsDescendants=true
    local limit=Instance.new("UISizeConstraint");limit.Name="HeaderNameLimit";limit.Parent=title
    local badge=Instance.new("Frame")
    badge.Name="NullCoreAccessBadge";badge.LayoutOrder=2
    badge.Size=UDim2.fromOffset(text=="FREE" and 69 or 99,20)
    badge.BackgroundColor3=color;badge.BackgroundTransparency=0.9;badge.BorderSizePixel=0
    badge.ZIndex=title.ZIndex+2;badge:SetAttribute("KeyTier",text);badge.Parent=row
    local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,5);corner.Parent=badge
    local icon=Instance.new("ImageLabel")
    icon.Name="AccessIcon";icon.BackgroundTransparency=1;icon.Size=UDim2.fromOffset(14,14);icon.Position=UDim2.fromOffset(5,3)
    icon.Image=verified and (premium and "rbxassetid://105103561540296"or"rbxassetid://112013913867836")or""
    icon.ImageColor3=color;icon.ZIndex=badge.ZIndex+1;icon.Parent=badge
    local label=Instance.new("TextLabel")
    label.Name="AccessTier";label.Size=UDim2.new(1,-25,1,0);label.Position=UDim2.fromOffset(23,0)
    label.BackgroundTransparency=1;label.Text=text;label.TextColor3=color;label.Font=Enum.Font.GothamBold;label.TextSize=11
    label.TextXAlignment=Enum.TextXAlignment.Left;label.ZIndex=badge.ZIndex+1;label.Parent=badge
    local links={}
    local alive=true
    local measured=nil
    local automaticFallback=false
    local serial=0
    local measuring=false
    local function logicalWidth()
        if header.Size.X.Scale==0 then return header.Size.X.Offset end
        -- Use ancestor scale only to convert available physical width; text itself is measured in logical units.
        local scale=1
        local node=header
        while node do
            for _,child in ipairs(node:GetChildren())do if child:IsA("UIScale")then scale*=child.Scale end end
            node=node.Parent
        end
        return header.AbsoluteSize.X/math.max(0.001,scale)
    end
    local function layout()
        if not alive or not row.Parent then return end
        local width=math.max(0,logicalWidth()-original.Position.X.Offset-88)
        local maximum=math.max(0,width-badge.Size.X.Offset-8)
        limit.MaxSize=Vector2.new(maximum,math.max(24,original.Size.Y.Offset))
        if measured then
            title.AutomaticSize=Enum.AutomaticSize.None
            title.Size=UDim2.fromOffset(math.min(maximum,measured),math.max(24,original.Size.Y.Offset))
        elseif automaticFallback then
            title.Size=UDim2.fromOffset(0,math.max(24,original.Size.Y.Offset))
            title.AutomaticSize=Enum.AutomaticSize.X
        else
            -- Reserve a separate name cell until the yielding font measure completes.
            title.AutomaticSize=Enum.AutomaticSize.None
            title.Size=UDim2.fromOffset(maximum,math.max(24,original.Size.Y.Offset))
        end
    end
    local function requestMeasure()
        serial+=1
        if measuring or not alive then return end
        measuring=true
        task.spawn(function()
            while alive do
                local current=serial
                local params=Instance.new("GetTextBoundsParams")
                local ok,bounds=pcall(function()
                    params.Text=title.Text;params.Font=title.FontFace;params.Size=title.TextSize
                    params.Width=100000;params.RichText=title.RichText==true
                    return game:GetService("TextService"):GetTextBoundsAsync(params)
                end)
                params:Destroy()
                if not alive then break end
                if current==serial then
                    if ok and bounds and type(bounds.X)=="number" and bounds.X>=0 then
                        automaticFallback=false
                        measured=math.ceil(bounds.X)+4
                        layout()
                    else
                        -- Native layout still keeps cells apart if a font/service is temporarily unavailable.
                        measured=nil;automaticFallback=true;layout()
                    end
                    break
                end
            end
            measuring=false
        end)
    end
    for _,property in ipairs({"Text","FontFace","TextSize","RichText"})do
        links[#links+1]=title:GetPropertyChangedSignal(property):Connect(function()measured=nil;automaticFallback=false;layout();requestMeasure()end)
    end
    links[#links+1]=header:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    links[#links+1]=header:GetPropertyChangedSignal("Size"):Connect(layout)
    local function destroy()
        if not alive then return end
        alive=false;serial+=1
        for _,connection in ipairs(links)do pcall(function()connection:Disconnect()end)end
        table.clear(links)
        pcall(function()
            if title.Parent then
                title.Parent=original.Parent
                for property,value in pairs(original)do if property~="Parent"then title[property]=value end end
            end
        end)
        limit:Destroy();row:Destroy()
    end
    if gui and gui.Destroying then links[#links+1]=gui.Destroying:Connect(destroy)end
    layout();requestMeasure()
    return {Gui=badge,Row=row,Title=title,Destroy=destroy,Tier=text}
end

function P.badge(window, access)
	local gui = window and window.Gui
	if not gui then
		return nil
	end
	for _, node in gui:GetDescendants() do
		if node:IsA("TextLabel") and node.Name == "Title" and node.Parent and node.Parent.Name == "Topbar" then
			local ok, handle = pcall(P.mount, { Gui = gui, NativeWindow = { Title = node } }, access.features)
			return ok and handle or nil
		end
	end
	return nil
end

return P

end)()
Core.Lang = (function()
-- lang.luau | Luau (executor) | Anime Pixel Legends | Thai / English switch for the menu and the LIVE dashboard. GENERATED by tools/gen_lang.py, edit that file, not this one.
-- Thai is stored as decimal escapes on purpose: raw UTF-8 does not survive every path this source travels through.
local Lang = {}

-- longest first; matched on whole words only (a third value true = no word-edge check). The exact-text table is built from this list.
local PHRASES = {
	{ "Skill tree: off in this build (SkillTree.Enabled = false)\nDungeon: owner-only in the game (DungeonUI.Allowed)\nAuction \194\183 Blacksmith reforge/craft \194\183 Crest bulk roll \194\183 Level dupe/secret \194\183 Pet sell/lock/shiny/skin: not wired", "\224\184\149\224\185\137\224\184\153\224\185\132\224\184\161\224\185\137\224\184\170\224\184\129\224\184\180\224\184\165: \224\184\155\224\184\180\224\184\148\224\185\131\224\184\153\224\185\128\224\184\167\224\184\173\224\184\163\224\185\140\224\184\138\224\184\177\224\184\153\224\184\153\224\184\181\224\185\137 (SkillTree.Enabled = false)\n\224\184\148\224\184\177\224\184\153\224\185\128\224\184\136\224\184\181\224\184\162\224\184\153: \224\185\128\224\184\137\224\184\158\224\184\178\224\184\176\224\185\128\224\184\136\224\185\137\224\184\178\224\184\130\224\184\173\224\184\135\224\185\131\224\184\153\224\185\128\224\184\129\224\184\161 (DungeonUI.Allowed)\n\224\184\155\224\184\163\224\184\176\224\184\161\224\184\185\224\184\165 \194\183 \224\184\149\224\184\181\224\184\154\224\184\167\224\184\129/\224\184\132\224\184\163\224\184\178\224\184\159\224\184\149\224\185\140\224\184\138\224\185\136\224\184\178\224\184\135\224\184\149\224\184\181\224\185\128\224\184\171\224\184\165\224\185\135\224\184\129 \194\183 \224\184\170\224\184\184\224\185\136\224\184\161\224\185\128\224\184\132\224\184\163\224\184\170\224\184\149\224\185\140\224\184\136\224\184\179\224\184\153\224\184\167\224\184\153\224\184\161\224\184\178\224\184\129 \194\183 \224\185\128\224\184\165\224\185\128\224\184\167\224\184\165\224\184\139\224\185\137\224\184\179/\224\184\165\224\184\177\224\184\154 \194\183 \224\184\130\224\184\178\224\184\162/\224\184\165\224\185\135\224\184\173\224\184\129/\224\184\138\224\184\178\224\184\162\224\184\153\224\184\181/\224\184\170\224\184\129\224\184\180\224\184\153\224\185\128\224\184\158\224\185\135\224\184\149: \224\184\162\224\184\177\224\184\135\224\185\132\224\184\161\224\185\136\224\184\163\224\184\173\224\184\135\224\184\163\224\184\177\224\184\154" },
	{ "Top-right: Settings ( sliders )  \194\183  Minimise (\226\128\148)  \194\183  Close Live (\195\151)", "\224\184\161\224\184\184\224\184\161\224\184\130\224\184\167\224\184\178\224\184\154\224\184\153: \224\184\149\224\184\177\224\185\137\224\184\135\224\184\132\224\185\136\224\184\178 ( \224\185\129\224\184\150\224\184\154\224\185\128\224\184\165\224\184\183\224\185\136\224\184\173\224\184\153 )  \194\183  \224\184\162\224\185\136\224\184\173 (\226\128\148)  \194\183  \224\184\155\224\184\180\224\184\148\224\185\132\224\184\165\224\184\159\224\185\140 (\195\151)" },
	{ "waiting for a ticked unit to be featured on this banner", "\224\184\163\224\184\173\224\184\149\224\184\177\224\184\167\224\184\151\224\184\181\224\185\136\224\184\149\224\184\180\224\185\138\224\184\129\224\185\132\224\184\167\224\185\137\224\184\161\224\184\178\224\185\128\224\184\155\224\185\135\224\184\153\224\184\149\224\184\177\224\184\167\224\185\128\224\184\148\224\185\136\224\184\153\224\185\131\224\184\153\224\184\149\224\184\185\224\185\137\224\184\153\224\184\181\224\185\137" },
	{ "pick a team slot with a fighter and a rarity", "\224\185\128\224\184\165\224\184\183\224\184\173\224\184\129\224\184\138\224\185\136\224\184\173\224\184\135\224\184\151\224\184\181\224\184\161\224\184\151\224\184\181\224\185\136\224\184\161\224\184\181\224\184\149\224\184\177\224\184\167\224\184\170\224\184\185\224\185\137\224\185\129\224\184\165\224\184\176\224\184\132\224\184\167\224\184\178\224\184\161\224\184\171\224\184\178\224\184\162\224\184\178\224\184\129" },
	{ "Loaded. Settings save automatically in the", "\224\185\130\224\184\171\224\184\165\224\184\148\224\184\170\224\184\179\224\185\128\224\184\163\224\185\135\224\184\136 \224\184\149\224\184\177\224\185\137\224\184\135\224\184\132\224\185\136\224\184\178\224\184\154\224\184\177\224\184\153\224\184\151\224\184\182\224\184\129\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180\224\185\131\224\184\153\224\185\130\224\184\159\224\184\165\224\185\128\224\184\148\224\184\173\224\184\163\224\185\140" },
	{ "Are you sure you want to close the UI?", "\224\185\129\224\184\153\224\185\136\224\185\131\224\184\136\224\184\171\224\184\163\224\184\183\224\184\173\224\185\132\224\184\161\224\185\136\224\184\167\224\185\136\224\184\178\224\184\149\224\185\137\224\184\173\224\184\135\224\184\129\224\184\178\224\184\163\224\184\155\224\184\180\224\184\148\224\184\171\224\184\153\224\185\137\224\184\178\224\184\149\224\185\136\224\184\178\224\184\135\224\184\153\224\184\181\224\185\137?" },
	{ "Run Boss Modes (Rush / Raid / Elem)", "\224\184\163\224\184\177\224\184\153\224\185\130\224\184\171\224\184\161\224\184\148\224\184\154\224\184\173\224\184\170 (\224\184\163\224\184\177\224\184\138 / \224\185\128\224\184\163\224\184\148 / \224\184\152\224\184\178\224\184\149\224\184\184)" },
	{ "Rotate Raid / Farm (min, 0 = off)", "\224\184\170\224\184\165\224\184\177\224\184\154\224\185\128\224\184\163\224\184\148 / \224\184\159\224\184\178\224\184\163\224\185\140\224\184\161 (\224\184\153\224\184\178\224\184\151\224\184\181, 0 = \224\184\155\224\184\180\224\184\148)" },
	{ "Choose play style & live switches", "\224\185\128\224\184\165\224\184\183\224\184\173\224\184\129\224\184\170\224\185\132\224\184\149\224\184\165\224\185\140\224\184\129\224\184\178\224\184\163\224\185\128\224\184\165\224\185\136\224\184\153 & \224\184\170\224\184\167\224\184\180\224\184\149\224\184\138\224\185\140\224\185\132\224\184\165\224\184\159\224\185\140" },
	{ "no elemental boss fits the team", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\154\224\184\173\224\184\170\224\184\152\224\184\178\224\184\149\224\184\184\224\184\151\224\184\181\224\185\136\224\185\128\224\184\171\224\184\161\224\184\178\224\184\176\224\184\129\224\184\177\224\184\154\224\184\151\224\184\181\224\184\161" },
	{ "Continue If Power % Of Next", "\224\185\132\224\184\155\224\184\149\224\185\136\224\184\173\224\184\150\224\185\137\224\184\178\224\184\158\224\184\165\224\184\177\224\184\135 % \224\184\130\224\184\173\224\184\135\224\184\154\224\184\173\224\184\170\224\184\150\224\184\177\224\184\148\224\185\132\224\184\155" },
	{ "Auto Execute After Teleport", "\224\184\163\224\184\177\224\184\153\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180\224\184\171\224\184\165\224\184\177\224\184\135\224\185\128\224\184\151\224\185\128\224\184\165\224\184\158\224\184\173\224\184\163\224\185\140\224\184\149" },
	{ "target owned on this banner", "\224\184\161\224\184\181\224\184\149\224\184\177\224\184\167\224\185\128\224\184\155\224\185\137\224\184\178\224\184\171\224\184\161\224\184\178\224\184\162\224\185\129\224\184\165\224\185\137\224\184\167\224\185\131\224\184\153\224\184\149\224\184\185\224\185\137\224\184\153\224\184\181\224\185\137" },
	{ "Auto Try Again (Team Fell)", "\224\184\165\224\184\173\224\184\135\224\185\131\224\184\171\224\184\161\224\185\136\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180 (\224\184\151\224\184\181\224\184\161\224\184\165\224\185\137\224\184\161)" },
	{ "Pick a banner to see units", "\224\185\128\224\184\165\224\184\183\224\184\173\224\184\129\224\184\149\224\184\185\224\185\137\224\184\170\224\184\184\224\185\136\224\184\161\224\185\128\224\184\158\224\184\183\224\185\136\224\184\173\224\184\148\224\184\185\224\184\149\224\184\177\224\184\167\224\184\165\224\184\176\224\184\132\224\184\163" },
	{ "Collect Tavern Expeditions", "\224\185\128\224\184\129\224\185\135\224\184\154\224\184\160\224\184\178\224\184\163\224\184\129\224\184\180\224\184\136\224\185\130\224\184\163\224\184\135\224\185\128\224\184\149\224\184\181\224\185\138\224\184\162\224\184\161" },
	{ "WorldBoss module not found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154\224\185\130\224\184\161\224\184\148\224\184\185\224\184\165\224\185\128\224\184\167\224\184\180\224\184\165\224\184\148\224\185\140\224\184\154\224\184\173\224\184\170" },
	{ "Auto Continue (Boss Rush)", "\224\185\132\224\184\155\224\184\149\224\185\136\224\184\173\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180 (\224\184\154\224\184\173\224\184\170\224\184\163\224\184\177\224\184\138)" },
	{ "No data from the game yet", "\224\184\162\224\184\177\224\184\135\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\130\224\185\137\224\184\173\224\184\161\224\184\185\224\184\165\224\184\136\224\184\178\224\184\129\224\185\128\224\184\129\224\184\161" },
	{ "no data or Meta.Claimable", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\130\224\185\137\224\184\173\224\184\161\224\184\185\224\184\165\224\184\171\224\184\163\224\184\183\224\184\173 Meta.Claimable" },
	{ "no mission can be staffed", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\160\224\184\178\224\184\163\224\184\129\224\184\180\224\184\136\224\184\151\224\184\181\224\185\136\224\184\136\224\184\177\224\184\148\224\184\132\224\184\153\224\185\132\224\184\148\224\185\137" },
	{ "no wins or key left today", "\224\184\167\224\184\177\224\184\153\224\184\153\224\184\181\224\185\137\224\184\138\224\184\153\224\184\176\224\184\171\224\184\163\224\184\183\224\184\173\224\184\129\224\184\184\224\184\141\224\185\129\224\184\136\224\184\171\224\184\161\224\184\148\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "Copied diagnostic report", "\224\184\132\224\184\177\224\184\148\224\184\165\224\184\173\224\184\129\224\184\163\224\184\178\224\184\162\224\184\135\224\184\178\224\184\153\224\184\167\224\184\180\224\184\153\224\184\180\224\184\136\224\184\137\224\184\177\224\184\162\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "Open Full Null Core Menu", "\224\185\128\224\184\155\224\184\180\224\184\148\224\185\128\224\184\161\224\184\153\224\184\185 Null Core \224\185\128\224\184\149\224\185\135\224\184\161" },
	{ "SetTeam remote not found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154\224\184\163\224\184\181\224\185\130\224\184\161\224\184\149 SetTeam" },
	{ "Rush & Elemental Result", "\224\184\156\224\184\165\224\184\163\224\184\177\224\184\138 & \224\184\152\224\184\178\224\184\149\224\184\184" },
	{ "Boss Rush & Raids First", "\224\184\154\224\184\173\224\184\170\224\184\163\224\184\177\224\184\138 & \224\185\128\224\184\163\224\184\148\224\184\129\224\185\136\224\184\173\224\184\153" },
	{ "Guild Check-In & Chests", "\224\185\128\224\184\138\224\185\135\224\184\129\224\184\173\224\184\180\224\184\153\224\184\129\224\184\180\224\184\165\224\184\148\224\185\140 & \224\184\171\224\184\181\224\184\154" },
	{ "Level Team With Scrolls", "\224\185\128\224\184\165\224\185\128\224\184\167\224\184\165\224\184\173\224\184\177\224\184\155\224\184\151\224\184\181\224\184\161\224\184\148\224\185\137\224\184\167\224\184\162\224\184\170\224\184\129\224\184\163\224\184\173\224\184\165\224\184\165\224\185\140" },
	{ "Ask Server For 3x Speed", "\224\184\150\224\184\178\224\184\161\224\185\128\224\184\139\224\184\180\224\184\163\224\185\140\224\184\159\224\185\128\224\184\167\224\184\173\224\184\163\224\185\140\224\185\128\224\184\163\224\184\183\224\185\136\224\184\173\224\184\135\224\184\132\224\184\167\224\184\178\224\184\161\224\185\128\224\184\163\224\185\135\224\184\167 3x" },
	{ "unlocked on this screen", "\224\184\155\224\184\165\224\184\148\224\184\165\224\185\135\224\184\173\224\184\129\224\184\154\224\184\153\224\184\171\224\184\153\224\185\137\224\184\178\224\184\136\224\184\173\224\184\153\224\184\181\224\185\137" },
	{ "modules or data missing", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\185\130\224\184\161\224\184\148\224\184\185\224\184\165\224\184\171\224\184\163\224\184\183\224\184\173\224\184\130\224\185\137\224\184\173\224\184\161\224\184\185\224\184\165" },
	{ "Tavern module not found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154\224\185\130\224\184\161\224\184\148\224\184\185\224\184\165\224\185\130\224\184\163\224\184\135\224\185\128\224\184\149\224\184\181\224\185\138\224\184\162\224\184\161" },
	{ "Auto Tap Summon Screen", "\224\185\129\224\184\149\224\184\176\224\184\171\224\184\153\224\185\137\224\184\178\224\184\136\224\184\173\224\184\170\224\184\184\224\185\136\224\184\161\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Copy Diagnostic Report", "\224\184\132\224\184\177\224\184\148\224\184\165\224\184\173\224\184\129\224\184\163\224\184\178\224\184\162\224\184\135\224\184\178\224\184\153\224\184\167\224\184\180\224\184\153\224\184\180\224\184\136\224\184\137\224\184\177\224\184\162" },
	{ "Server & Quick Actions", "\224\185\128\224\184\139\224\184\180\224\184\163\224\185\140\224\184\159\224\185\128\224\184\167\224\184\173\224\184\163\224\185\140 & \224\184\132\224\184\179\224\184\170\224\184\177\224\185\136\224\184\135\224\184\148\224\185\136\224\184\167\224\184\153" },
	{ "Story module not found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154\224\185\130\224\184\161\224\184\148\224\184\185\224\184\165\224\185\128\224\184\153\224\184\183\224\185\137\224\184\173\224\185\128\224\184\163\224\184\183\224\185\136\224\184\173\224\184\135" },
	{ "Ramen module not found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154\224\185\130\224\184\161\224\184\148\224\184\185\224\184\165\224\184\163\224\184\178\224\185\128\224\184\161\224\185\135\224\184\135" },
	{ "Guild remote not found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154\224\184\163\224\184\181\224\185\130\224\184\161\224\184\149\224\184\129\224\184\180\224\184\165\224\184\148\224\185\140" },
	{ "ready (receiving only)", "\224\184\158\224\184\163\224\185\137\224\184\173\224\184\161 (\224\184\163\224\184\177\224\184\154\224\184\173\224\184\162\224\185\136\224\184\178\224\184\135\224\185\128\224\184\148\224\184\181\224\184\162\224\184\167)" },
	{ "Open LIVE With Kaitun", "\224\185\128\224\184\155\224\184\180\224\184\148\224\185\132\224\184\165\224\184\159\224\185\140\224\184\158\224\184\163\224\185\137\224\184\173\224\184\161\224\185\132\224\184\132\224\184\149\224\184\184\224\184\153" },
	{ "Auto Elemental Result", "\224\184\156\224\184\165\224\184\152\224\184\178\224\184\149\224\184\184\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Craft Medals With Ore", "\224\184\132\224\184\163\224\184\178\224\184\159\224\184\149\224\185\140\224\185\128\224\184\171\224\184\163\224\184\181\224\184\162\224\184\141\224\184\148\224\185\137\224\184\167\224\184\162\224\185\129\224\184\163\224\185\136" },
	{ "Skip Summon Animation", "\224\184\130\224\185\137\224\184\178\224\184\161\224\185\129\224\184\173\224\184\153\224\184\180\224\185\128\224\184\161\224\184\138\224\184\177\224\184\153\224\184\170\224\184\184\224\185\136\224\184\161" },
	{ "Notify On Pass Change", "\224\185\129\224\184\136\224\185\137\224\184\135\224\185\128\224\184\149\224\184\183\224\184\173\224\184\153\224\185\128\224\184\161\224\184\183\224\185\136\224\184\173\224\184\158\224\184\178\224\184\170\224\185\128\224\184\155\224\184\165\224\184\181\224\185\136\224\184\162\224\184\153" },
	{ "Pets.Extras not found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154 Pets.Extras" },
	{ "Pets module not found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154\224\185\130\224\184\161\224\184\148\224\184\185\224\184\165\224\185\128\224\184\158\224\185\135\224\184\149" },
	{ "best pet already worn", "\224\184\170\224\184\167\224\184\161\224\185\128\224\184\158\224\185\135\224\184\149\224\184\151\224\184\181\224\185\136\224\184\148\224\184\181\224\184\151\224\184\181\224\185\136\224\184\170\224\184\184\224\184\148\224\184\173\224\184\162\224\184\185\224\185\136\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "Meta module not found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154\224\185\130\224\184\161\224\184\148\224\184\185\224\184\165 Meta" },
	{ "Pets.Fodder not found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154 Pets.Fodder" },
	{ "Tavern.Runs not found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154 Tavern.Runs" },
	{ "tokens at the reserve", "\224\185\130\224\184\151\224\185\128\224\184\132\224\184\153\224\184\150\224\184\182\224\184\135\224\184\163\224\184\176\224\184\148\224\184\177\224\184\154\224\184\151\224\184\181\224\185\136\224\185\128\224\184\129\224\185\135\224\184\154\224\185\132\224\184\167\224\185\137" },
	{ "is not in this server", "\224\185\132\224\184\161\224\185\136\224\185\132\224\184\148\224\185\137\224\184\173\224\184\162\224\184\185\224\185\136\224\185\131\224\184\153\224\185\128\224\184\139\224\184\180\224\184\163\224\185\140\224\184\159\224\185\128\224\184\167\224\184\173\224\184\163\224\185\140\224\184\153\224\184\181\224\185\137" },
	{ "Auto Equip Best Team", "\224\184\170\224\184\167\224\184\161\224\184\151\224\184\181\224\184\161\224\184\151\224\184\181\224\185\136\224\184\148\224\184\181\224\184\151\224\184\181\224\185\136\224\184\170\224\184\184\224\184\148\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "needs a premium key.", "\224\184\149\224\185\137\224\184\173\224\184\135\224\185\131\224\184\138\224\185\137\224\184\132\224\184\181\224\184\162\224\185\140\224\184\158\224\184\163\224\184\181\224\185\128\224\184\161\224\184\181\224\184\162\224\184\161" },
	{ "Premium key required", "\224\184\149\224\185\137\224\184\173\224\184\135\224\185\131\224\184\138\224\185\137\224\184\132\224\184\181\224\184\162\224\185\140\224\184\158\224\184\163\224\184\181\224\185\128\224\184\161\224\184\181\224\184\162\224\184\161" },
	{ "No open server found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154\224\185\128\224\184\139\224\184\180\224\184\163\224\185\140\224\184\159\224\185\128\224\184\167\224\184\173\224\184\163\224\185\140\224\184\151\224\184\181\224\185\136\224\184\167\224\185\136\224\184\178\224\184\135" },
	{ "Paste a Job ID first", "\224\184\167\224\184\178\224\184\135 Job ID \224\184\129\224\185\136\224\184\173\224\184\153" },
	{ "LIVE dashboard ready", "\224\185\129\224\184\148\224\184\138\224\184\154\224\184\173\224\184\163\224\185\140\224\184\148\224\185\132\224\184\165\224\184\159\224\185\140\224\184\158\224\184\163\224\185\137\224\184\173\224\184\161\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "KAITUN & PLAY CONFIG", "\224\184\149\224\184\177\224\185\137\224\184\135\224\184\132\224\185\136\224\184\178\224\185\132\224\184\132\224\184\149\224\184\184\224\184\153 & \224\184\170\224\185\132\224\184\149\224\184\165\224\185\140\224\184\129\224\184\178\224\184\163\224\185\128\224\184\165\224\185\136\224\184\153" },
	{ "week key unavailable", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\132\224\184\181\224\184\162\224\185\140\224\184\170\224\184\177\224\184\155\224\184\148\224\184\178\224\184\171\224\185\140" },
	{ "best team already on", "\224\184\151\224\184\181\224\184\161\224\184\151\224\184\181\224\185\136\224\184\148\224\184\181\224\184\151\224\184\181\224\185\136\224\184\170\224\184\184\224\184\148\224\184\173\224\184\162\224\184\185\224\185\136\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "nothing left to send", "\224\185\132\224\184\161\224\185\136\224\185\128\224\184\171\224\184\165\224\184\183\224\184\173\224\184\173\224\184\176\224\185\132\224\184\163\224\185\131\224\184\171\224\185\137\224\184\170\224\185\136\224\184\135" },
	{ "Chapters not loaded", "\224\184\162\224\184\177\224\184\135\224\185\132\224\184\161\224\185\136\224\185\130\224\184\171\224\184\165\224\184\148\224\184\154\224\184\151" },
	{ "Replay (last stage)", "\224\185\128\224\184\165\224\185\136\224\184\153\224\184\139\224\185\137\224\184\179 (\224\184\148\224\185\136\224\184\178\224\184\153\224\184\165\224\185\136\224\184\178\224\184\170\224\184\184\224\184\148)" },
	{ "No elemental bosses", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\154\224\184\173\224\184\170\224\184\152\224\184\178\224\184\149\224\184\184" },
	{ "Auto Equip Best Pet", "\224\184\170\224\184\167\224\184\161\224\185\128\224\184\158\224\185\135\224\184\149\224\184\151\224\184\181\224\185\136\224\184\148\224\184\181\224\184\151\224\184\181\224\185\136\224\184\170\224\184\184\224\184\148\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Auto Open Loot Bags", "\224\185\128\224\184\155\224\184\180\224\184\148\224\184\150\224\184\184\224\184\135\224\184\165\224\184\185\224\184\151\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Open LIVE Dashboard", "\224\185\128\224\184\155\224\184\180\224\184\148\224\185\129\224\184\148\224\184\138\224\184\154\224\184\173\224\184\163\224\185\140\224\184\148\224\185\132\224\184\165\224\184\159\224\185\140" },
	{ "Community & Discord", "\224\184\138\224\184\184\224\184\161\224\184\138\224\184\153 & \224\184\148\224\184\180\224\184\170\224\184\132\224\184\173\224\184\163\224\185\140\224\184\148" },
	{ "Copy Discord Invite", "\224\184\132\224\184\177\224\184\148\224\184\165\224\184\173\224\184\129\224\184\165\224\184\180\224\184\135\224\184\129\224\185\140\224\184\148\224\184\180\224\184\170\224\184\132\224\184\173\224\184\163\224\185\140\224\184\148" },
	{ "Open Full Inventory", "\224\185\128\224\184\155\224\184\180\224\184\148\224\184\132\224\184\165\224\184\177\224\184\135\224\185\128\224\184\149\224\185\135\224\184\161" },
	{ "Tavern.Today failed", "Tavern.Today \224\184\165\224\185\137\224\184\161\224\185\128\224\184\171\224\184\165\224\184\167" },
	{ "Tavern.Board failed", "Tavern.Board \224\184\165\224\185\137\224\184\161\224\185\128\224\184\171\224\184\165\224\184\167" },
	{ "Pets.Eggs not found", "\224\185\132\224\184\161\224\185\136\224\184\158\224\184\154 Pets.Eggs" },
	{ "Elemental & Events", "\224\184\152\224\184\178\224\184\149\224\184\184 & \224\184\173\224\184\181\224\185\128\224\184\167\224\184\153\224\184\149\224\185\140" },
	{ "Tavern Expeditions", "\224\184\160\224\184\178\224\184\163\224\184\129\224\184\180\224\184\136\224\185\130\224\184\163\224\184\135\224\185\128\224\184\149\224\184\181\224\185\138\224\184\162\224\184\161" },
	{ "Auto Farm Infinite", "\224\184\159\224\184\178\224\184\163\224\185\140\224\184\161\224\185\128\224\184\167\224\184\159\224\185\132\224\184\161\224\185\136\224\184\136\224\184\179\224\184\129\224\184\177\224\184\148\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Hide Summon Screen", "\224\184\139\224\185\136\224\184\173\224\184\153\224\184\171\224\184\153\224\185\137\224\184\178\224\184\136\224\184\173\224\184\170\224\184\184\224\185\136\224\184\161" },
	{ "Milestones & Index", "\224\185\132\224\184\161\224\184\165\224\185\140\224\184\170\224\185\130\224\184\149\224\184\153 & \224\184\148\224\184\177\224\184\138\224\184\153\224\184\181" },
	{ "Instant Crest Roll", "\224\184\170\224\184\184\224\185\136\224\184\161\224\185\128\224\184\132\224\184\163\224\184\170\224\184\149\224\185\140\224\184\151\224\184\177\224\184\153\224\184\151\224\184\181" },
	{ "Gear & Characters", "\224\184\173\224\184\184\224\184\155\224\184\129\224\184\163\224\184\147\224\185\140 & \224\184\149\224\184\177\224\184\167\224\184\165\224\184\176\224\184\132\224\184\163" },
	{ "Accept From Names", "\224\184\163\224\184\177\224\184\154\224\184\136\224\184\178\224\184\129\224\184\138\224\184\183\224\185\136\224\184\173\224\184\151\224\184\181\224\185\136\224\184\163\224\184\176\224\184\154\224\184\184" },
	{ "Leave To Infinite", "\224\184\173\224\184\173\224\184\129\224\185\132\224\184\155\224\185\128\224\184\167\224\184\159\224\185\132\224\184\161\224\185\136\224\184\136\224\184\179\224\184\129\224\184\177\224\184\148" },
	{ "Secret Boss Offer", "\224\184\130\224\185\137\224\184\173\224\185\128\224\184\170\224\184\153\224\184\173\224\184\154\224\184\173\224\184\170\224\184\165\224\184\177\224\184\154" },
	{ "stop at this unit", "\224\184\171\224\184\162\224\184\184\224\184\148\224\184\151\224\184\181\224\185\136\224\184\149\224\184\177\224\184\167\224\184\153\224\184\181\224\185\137" },
	{ "Upgrade Worn Gear", "\224\184\173\224\184\177\224\184\155\224\185\128\224\184\129\224\184\163\224\184\148\224\184\173\224\184\184\224\184\155\224\184\129\224\184\163\224\184\147\224\185\140\224\184\151\224\184\181\224\185\136\224\184\170\224\184\167\224\184\161" },
	{ "Free Daily Reroll", "\224\184\163\224\184\181\224\185\130\224\184\163\224\184\165\224\184\159\224\184\163\224\184\181\224\184\163\224\184\178\224\184\162\224\184\167\224\184\177\224\184\153" },
	{ "Player Statistics", "\224\184\170\224\184\150\224\184\180\224\184\149\224\184\180\224\184\156\224\184\185\224\185\137\224\185\128\224\184\165\224\185\136\224\184\153" },
	{ "Nothing to change", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\173\224\184\176\224\185\132\224\184\163\224\184\149\224\185\137\224\184\173\224\184\135\224\185\128\224\184\155\224\184\165\224\184\181\224\185\136\224\184\162\224\184\153" },
	{ "difficulty locked", "\224\184\132\224\184\167\224\184\178\224\184\161\224\184\162\224\184\178\224\184\129\224\184\150\224\184\185\224\184\129\224\184\165\224\185\135\224\184\173\224\184\129" },
	{ "Boss Rush & Raid", "\224\184\154\224\184\173\224\184\170\224\184\163\224\184\177\224\184\138 & \224\185\128\224\184\163\224\184\148" },
	{ "Summon With Gems", "\224\184\170\224\184\184\224\185\136\224\184\161\224\184\148\224\185\137\224\184\167\224\184\162\224\185\128\224\184\158\224\184\138\224\184\163" },
	{ "Clear All Stages", "\224\185\128\224\184\132\224\184\165\224\184\181\224\184\162\224\184\163\224\185\140\224\184\151\224\184\184\224\184\129\224\184\148\224\185\136\224\184\178\224\184\153" },
	{ "Story Clear Only", "\224\185\128\224\184\132\224\184\165\224\184\181\224\184\162\224\184\163\224\185\140\224\185\128\224\184\153\224\184\183\224\185\137\224\184\173\224\185\128\224\184\163\224\184\183\224\185\136\224\184\173\224\184\135\224\184\173\224\184\162\224\185\136\224\184\178\224\184\135\224\185\128\224\184\148\224\184\181\224\184\162\224\184\167" },
	{ "Reset After Wave", "\224\184\163\224\184\181\224\185\128\224\184\139\224\185\135\224\184\149\224\184\171\224\184\165\224\184\177\224\184\135\224\185\128\224\184\167\224\184\159" },
	{ "Auto Rush Result", "\224\184\156\224\184\165\224\184\163\224\184\177\224\184\138\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Pick By My Power", "\224\185\128\224\184\165\224\184\183\224\184\173\224\184\129\224\184\149\224\184\178\224\184\161\224\184\158\224\184\165\224\184\177\224\184\135\224\184\130\224\184\173\224\184\135\224\184\137\224\184\177\224\184\153" },
	{ "Power Needed (%)", "\224\184\158\224\184\165\224\184\177\224\184\135\224\184\151\224\184\181\224\185\136\224\184\149\224\185\137\224\184\173\224\184\135\224\184\161\224\184\181 (%)" },
	{ "Auto Secret Boss", "\224\184\154\224\184\173\224\184\170\224\184\165\224\184\177\224\184\154\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Always available", "\224\184\161\224\184\181\224\184\149\224\184\165\224\184\173\224\184\148" },
	{ "Shops not loaded", "\224\184\162\224\184\177\224\184\135\224\185\132\224\184\161\224\185\136\224\185\130\224\184\171\224\184\165\224\184\148\224\184\163\224\185\137\224\184\178\224\184\153\224\184\132\224\185\137\224\184\178" },
	{ "Sell Unworn Gear", "\224\184\130\224\184\178\224\184\162\224\184\173\224\184\184\224\184\155\224\184\129\224\184\163\224\184\147\224\185\140\224\184\151\224\184\181\224\185\136\224\185\132\224\184\161\224\185\136\224\185\132\224\184\148\224\185\137\224\184\170\224\184\167\224\184\161" },
	{ "No unit data yet", "\224\184\162\224\184\177\224\184\135\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\130\224\185\137\224\184\173\224\184\161\224\184\185\224\184\165\224\184\149\224\184\177\224\184\167\224\184\165\224\184\176\224\184\132\224\184\163" },
	{ "Send Expeditions", "\224\184\170\224\185\136\224\184\135\224\184\160\224\184\178\224\184\163\224\184\129\224\184\180\224\184\136" },
	{ "More Pet Storage", "\224\184\151\224\184\181\224\185\136\224\185\128\224\184\129\224\185\135\224\184\154\224\185\128\224\184\158\224\185\135\224\184\149\224\185\128\224\184\158\224\184\180\224\185\136\224\184\161" },
	{ "Waiting for data", "\224\184\163\224\184\173\224\184\130\224\185\137\224\184\173\224\184\161\224\184\185\224\184\165" },
	{ "Nothing to equip", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\173\224\184\176\224\185\132\224\184\163\224\185\131\224\184\171\224\185\137\224\184\170\224\184\167\224\184\161" },
	{ "Unknown Executor", "\224\185\132\224\184\161\224\185\136\224\184\151\224\184\163\224\184\178\224\184\154\224\184\149\224\184\177\224\184\167\224\184\163\224\184\177\224\184\153" },
	{ "Close interface?", "\224\184\155\224\184\180\224\184\148\224\184\171\224\184\153\224\185\137\224\184\178\224\184\149\224\185\136\224\184\178\224\184\135?" },
	{ "nothing to claim", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\173\224\184\176\224\185\132\224\184\163\224\185\131\224\184\171\224\185\137\224\184\163\224\184\177\224\184\154" },
	{ "pet storage full", "\224\184\151\224\184\181\224\185\136\224\185\128\224\184\129\224\185\135\224\184\154\224\185\128\224\184\158\224\185\135\224\184\149\224\185\128\224\184\149\224\185\135\224\184\161" },
	{ "a meal is active", "\224\184\161\224\184\181\224\185\128\224\184\161\224\184\153\224\184\185\224\184\151\224\184\181\224\185\136\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\151\224\184\179\224\184\173\224\184\162\224\184\185\224\185\136" },
	{ "Auto Crest Roll", "\224\184\170\224\184\184\224\185\136\224\184\161\224\185\128\224\184\132\224\184\163\224\184\170\224\184\149\224\185\140\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Script & Server", "\224\184\170\224\184\132\224\184\163\224\184\180\224\184\155\224\184\149\224\185\140 & \224\185\128\224\184\139\224\184\180\224\184\163\224\185\140\224\184\159\224\185\128\224\184\167\224\184\173\224\184\163\224\185\140" },
	{ "Send Characters", "\224\184\170\224\185\136\224\184\135\224\184\149\224\184\177\224\184\167\224\184\165\224\184\176\224\184\132\224\184\163" },
	{ "Characters From", "\224\184\149\224\184\177\224\184\167\224\184\165\224\184\176\224\184\132\224\184\163\224\184\149\224\184\177\224\185\137\224\184\135\224\185\129\224\184\149\224\185\136" },
	{ "Story Auto Mode", "\224\185\130\224\184\171\224\184\161\224\184\148\224\185\128\224\184\153\224\184\183\224\185\137\224\184\173\224\185\128\224\184\163\224\184\183\224\185\136\224\184\173\224\184\135\224\184\173\224\184\173\224\185\130\224\184\149\224\185\137" },
	{ "Auto Farm Stage", "\224\184\159\224\184\178\224\184\163\224\185\140\224\184\161\224\184\148\224\185\136\224\184\178\224\184\153\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Raid Difficulty", "\224\184\132\224\184\167\224\184\178\224\184\161\224\184\162\224\184\178\224\184\129\224\185\128\224\184\163\224\184\148" },
	{ "Retry Every (s)", "\224\184\165\224\184\173\224\184\135\224\185\131\224\184\171\224\184\161\224\185\136\224\184\151\224\184\184\224\184\129 (\224\184\167\224\184\180)" },
	{ "Auto World Boss", "\224\185\128\224\184\167\224\184\180\224\184\165\224\184\148\224\185\140\224\184\154\224\184\173\224\184\170\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Standard banner", "\224\184\149\224\184\185\224\185\137\224\184\161\224\184\178\224\184\149\224\184\163\224\184\144\224\184\178\224\184\153" },
	{ "Auto Hatch Eggs", "\224\184\159\224\184\177\224\184\129\224\185\132\224\184\130\224\185\136\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Sell Spare Pets", "\224\184\130\224\184\178\224\184\162\224\185\128\224\184\158\224\185\135\224\184\149\224\184\170\224\185\136\224\184\167\224\184\153\224\185\128\224\184\129\224\184\180\224\184\153" },
	{ "Check Every (s)", "\224\184\149\224\184\163\224\184\167\224\184\136\224\184\151\224\184\184\224\184\129 (\224\184\167\224\184\180)" },
	{ "Equip Best Team", "\224\184\170\224\184\167\224\184\161\224\184\151\224\184\181\224\184\161\224\184\151\224\184\181\224\185\136\224\184\148\224\184\181\224\184\151\224\184\181\224\185\136\224\184\170\224\184\184\224\184\148" },
	{ "Supported Games", "\224\185\128\224\184\129\224\184\161\224\184\151\224\184\181\224\185\136\224\184\163\224\184\173\224\184\135\224\184\163\224\184\177\224\184\154" },
	{ "Champions owned", "\224\185\129\224\184\138\224\184\161\224\185\128\224\184\155\224\184\181\224\185\137\224\184\162\224\184\153\224\184\151\224\184\181\224\185\136\224\184\161\224\184\181" },
	{ "3x Client Speed", "\224\184\132\224\184\167\224\184\178\224\184\161\224\185\128\224\184\163\224\185\135\224\184\167 3x \224\184\157\224\184\177\224\185\136\224\184\135\224\185\132\224\184\132\224\184\165\224\185\128\224\184\173\224\184\153\224\184\149\224\185\140" },
	{ "nothing to fuse", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\173\224\184\176\224\185\132\224\184\163\224\185\131\224\184\171\224\185\137\224\184\163\224\184\167\224\184\161" },
	{ "Tavern & Ramen", "\224\185\130\224\184\163\224\184\135\224\185\128\224\184\149\224\184\181\224\185\138\224\184\162\224\184\161 & \224\184\163\224\184\178\224\185\128\224\184\161\224\185\135\224\184\135" },
	{ "Sent To Server", "\224\184\170\224\185\136\224\184\135\224\185\132\224\184\155\224\185\128\224\184\139\224\184\180\224\184\163\224\185\140\224\184\159\224\185\128\224\184\167\224\184\173\224\184\163\224\185\140\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "Run Boss Modes", "\224\184\163\224\184\177\224\184\153\224\185\130\224\184\171\224\184\161\224\184\148\224\184\154\224\184\173\224\184\170" },
	{ "Send To Player", "\224\184\170\224\185\136\224\184\135\224\185\131\224\184\171\224\185\137\224\184\156\224\184\185\224\185\137\224\185\128\224\184\165\224\185\136\224\184\153" },
	{ "Boss Rush Auto", "\224\184\154\224\184\173\224\184\170\224\184\163\224\184\177\224\184\138\224\184\173\224\184\173\224\185\130\224\184\149\224\185\137" },
	{ "Infinite Reset", "\224\184\163\224\184\181\224\185\128\224\184\139\224\185\135\224\184\149\224\185\128\224\184\167\224\184\159\224\185\132\224\184\161\224\185\136\224\184\136\224\184\179\224\184\129\224\184\177\224\184\148" },
	{ "Auto Boss Rush", "\224\184\154\224\184\173\224\184\170\224\184\163\224\184\177\224\184\138\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "No raid bosses", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\154\224\184\173\224\184\170\224\185\128\224\184\163\224\184\148" },
	{ "Auto Elemental", "\224\184\163\224\184\177\224\184\138\224\184\152\224\184\178\224\184\149\224\184\184\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Elemental Boss", "\224\184\154\224\184\173\224\184\170\224\184\152\224\184\178\224\184\149\224\184\184" },
	{ "keep summoning", "\224\184\170\224\184\184\224\185\136\224\184\161\224\184\149\224\185\136\224\184\173" },
	{ "Skip Animation", "\224\184\130\224\185\137\224\184\178\224\184\161\224\185\129\224\184\173\224\184\153\224\184\180\224\185\128\224\184\161\224\184\138\224\184\177\224\184\153" },
	{ "Auto Fuse Pets", "\224\184\163\224\184\167\224\184\161\224\185\128\224\184\158\224\185\135\224\184\149\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Equip Best Pet", "\224\184\170\224\184\167\224\184\161\224\185\128\224\184\158\224\185\135\224\184\149\224\184\151\224\184\181\224\185\136\224\184\148\224\184\181\224\184\151\224\184\181\224\185\136\224\184\170\224\184\184\224\184\148" },
	{ "Offline Reward", "\224\184\163\224\184\178\224\184\135\224\184\167\224\184\177\224\184\165\224\184\173\224\184\173\224\184\159\224\185\132\224\184\165\224\184\153\224\185\140" },
	{ "Cook & Eat Now", "\224\184\151\224\184\179 & \224\184\129\224\184\180\224\184\153\224\184\149\224\184\173\224\184\153\224\184\153\224\184\181\224\185\137" },
	{ "owned for real", "\224\185\128\224\184\155\224\185\135\224\184\153\224\185\128\224\184\136\224\185\137\224\184\178\224\184\130\224\184\173\224\184\135\224\184\136\224\184\163\224\184\180\224\184\135" },
	{ "Current Server", "\224\185\128\224\184\139\224\184\180\224\184\163\224\185\140\224\184\159\224\185\128\224\184\167\224\184\173\224\184\163\224\185\140\224\184\155\224\184\177\224\184\136\224\184\136\224\184\184\224\184\154\224\184\177\224\184\153" },
	{ "Paste JobId...", "\224\184\167\224\184\178\224\184\135 JobId..." },
	{ "ELEMENTAL RUSH", "\224\184\163\224\184\177\224\184\138\224\184\152\224\184\178\224\184\149\224\184\184" },
	{ "PREPARING NEXT", "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\185\128\224\184\149\224\184\163\224\184\181\224\184\162\224\184\161\224\184\163\224\184\173\224\184\154\224\184\150\224\184\177\224\184\148\224\185\132\224\184\155" },
	{ "nothing to buy", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\173\224\184\176\224\185\132\224\184\163\224\185\131\224\184\171\224\185\137\224\184\139\224\184\183\224\185\137\224\184\173" },
	{ "SetTeam failed", "SetTeam \224\184\165\224\185\137\224\184\161\224\185\128\224\184\171\224\184\165\224\184\167" },
	{ "no target name", "\224\184\162\224\184\177\224\184\135\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\138\224\184\183\224\185\136\224\184\173\224\185\128\224\184\155\224\185\137\224\184\178\224\184\171\224\184\161\224\184\178\224\184\162" },
	{ "nothing wanted", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\173\224\184\176\224\185\132\224\184\163\224\184\149\224\185\137\224\184\173\224\184\135\224\184\170\224\185\136\224\184\135" },
	{ "Infinite Wave", "\224\185\128\224\184\167\224\184\159\224\185\132\224\184\161\224\185\136\224\184\136\224\184\179\224\184\129\224\184\177\224\184\148" },
	{ "Elemental End", "\224\184\136\224\184\154\224\184\163\224\184\177\224\184\138\224\184\152\224\184\178\224\184\149\224\184\184" },
	{ "Unlock Passes", "\224\184\155\224\184\165\224\184\148\224\184\165\224\185\135\224\184\173\224\184\129\224\185\128\224\184\129\224\184\161\224\184\158\224\184\178\224\184\170" },
	{ "unlocked here", "\224\184\155\224\184\165\224\184\148\224\184\165\224\185\135\224\184\173\224\184\129\224\185\131\224\184\153\224\185\128\224\184\132\224\184\163\224\184\183\224\185\136\224\184\173\224\184\135\224\184\153\224\184\181\224\185\137" },
	{ "Unload Script", "\224\184\155\224\184\180\224\184\148\224\184\170\224\184\132\224\184\163\224\184\180\224\184\155\224\184\149\224\185\140" },
	{ "Game Overview", "\224\184\160\224\184\178\224\184\158\224\184\163\224\184\167\224\184\161\224\185\128\224\184\129\224\184\161" },
	{ "Rejoin Server", "\224\185\128\224\184\130\224\185\137\224\184\178\224\185\128\224\184\139\224\184\180\224\184\163\224\185\140\224\184\159\224\185\128\224\184\167\224\184\173\224\184\163\224\185\140\224\185\131\224\184\171\224\184\161\224\185\136" },
	{ "Nothing to do", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\173\224\184\176\224\185\132\224\184\163\224\184\149\224\185\137\224\184\173\224\184\135\224\184\151\224\184\179" },
	{ "no change yet", "\224\184\162\224\184\177\224\184\135\224\185\132\224\184\161\224\185\136\224\185\128\224\184\155\224\184\165\224\184\181\224\185\136\224\184\162\224\184\153" },
	{ "in collection", "\224\184\173\224\184\162\224\184\185\224\185\136\224\185\131\224\184\153\224\184\132\224\184\173\224\184\165\224\185\128\224\184\165\224\184\129\224\184\138\224\184\177\224\184\153" },
	{ "INFINITE WAVE", "\224\185\128\224\184\167\224\184\159\224\185\132\224\184\161\224\185\136\224\184\136\224\184\179\224\184\129\224\184\177\224\184\148" },
	{ "Story Result", "\224\184\156\224\184\165\224\184\148\224\185\136\224\184\178\224\184\153\224\185\128\224\184\153\224\184\183\224\185\137\224\184\173\224\185\128\224\184\163\224\184\183\224\185\136\224\184\173\224\184\135" },
	{ "Server Check", "\224\184\149\224\184\163\224\184\167\224\184\136\224\185\128\224\184\139\224\184\180\224\184\163\224\185\140\224\184\159\224\185\128\224\184\167\224\184\173\224\184\163\224\185\140" },
	{ "Cancel Trade", "\224\184\162\224\184\129\224\185\128\224\184\165\224\184\180\224\184\129\224\185\128\224\184\151\224\184\163\224\184\148" },
	{ "Stage Number", "\224\184\171\224\184\161\224\184\178\224\184\162\224\185\128\224\184\165\224\184\130\224\184\148\224\185\136\224\184\178\224\184\153" },
	{ "No boss rush", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\154\224\184\173\224\184\170\224\184\163\224\184\177\224\184\138" },
	{ "Up To Rarity", "\224\184\150\224\184\182\224\184\135\224\184\132\224\184\167\224\184\178\224\184\161\224\184\171\224\184\178\224\184\162\224\184\178\224\184\129" },
	{ "Scroll Order", "\224\184\165\224\184\179\224\184\148\224\184\177\224\184\154\224\184\170\224\184\129\224\184\163\224\184\173\224\184\165\224\184\165\224\185\140" },
	{ "Redraw Menus", "\224\184\167\224\184\178\224\184\148\224\185\128\224\184\161\224\184\153\224\184\185\224\185\131\224\184\171\224\184\161\224\185\136" },
	{ "Copy Website", "\224\184\132\224\184\177\224\184\148\224\184\165\224\184\173\224\184\129\224\185\128\224\184\167\224\185\135\224\184\154\224\185\132\224\184\139\224\184\149\224\185\140" },
	{ "Nothing sent", "\224\185\132\224\184\161\224\185\136\224\185\132\224\184\148\224\185\137\224\184\170\224\185\136\224\184\135\224\184\173\224\184\176\224\185\132\224\184\163" },
	{ "Premium only", "\224\185\128\224\184\137\224\184\158\224\184\178\224\184\176\224\184\158\224\184\163\224\184\181\224\185\128\224\184\161\224\184\181\224\184\162\224\184\161" },
	{ "name1, name2", "\224\184\138\224\184\183\224\185\136\224\184\1731, \224\184\138\224\184\183\224\185\136\224\184\1732" },
	{ "Crest Tokens", "\224\185\130\224\184\151\224\185\128\224\184\132\224\184\153\224\185\128\224\184\132\224\184\163\224\184\170\224\184\149\224\185\140" },
	{ "CREST TOKENS", "\224\185\130\224\184\151\224\185\128\224\184\132\224\184\153\224\185\128\224\184\132\224\184\163\224\184\170\224\184\149\224\185\140" },
	{ "no unit data", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\130\224\185\137\224\184\173\224\184\161\224\184\185\224\184\165\224\184\149\224\184\177\224\184\167\224\184\165\224\184\176\224\184\132\224\184\163" },
	{ "no free slot", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\138\224\185\136\224\184\173\224\184\135\224\184\167\224\185\136\224\184\178\224\184\135" },
	{ "picked stage", "\224\185\128\224\184\165\224\184\183\224\184\173\224\184\129\224\184\148\224\185\136\224\184\178\224\184\153\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "request from", "\224\184\132\224\184\179\224\184\130\224\184\173\224\184\136\224\184\178\224\184\129" },
	{ "trading with", "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\185\128\224\184\151\224\184\163\224\184\148\224\184\129\224\184\177\224\184\154" },
	{ "Rush & Raid", "\224\184\163\224\184\177\224\184\138 & \224\185\128\224\184\163\224\184\148" },
	{ "Game Passes", "\224\185\128\224\184\129\224\184\161\224\184\158\224\184\178\224\184\170" },
	{ "Auto Battle", "\224\184\149\224\185\136\224\184\173\224\184\170\224\184\185\224\185\137\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Auto Summon", "\224\184\170\224\184\184\224\185\136\224\184\161\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Eggs & Pets", "\224\185\132\224\184\130\224\185\136 & \224\185\128\224\184\158\224\185\135\224\184\149" },
	{ "Live Status", "\224\184\170\224\184\150\224\184\178\224\184\153\224\184\176\224\184\170\224\184\148" },
	{ "Last Result", "\224\184\156\224\184\165\224\184\165\224\185\136\224\184\178\224\184\170\224\184\184\224\184\148" },
	{ "Accept From", "\224\184\163\224\184\177\224\184\154\224\184\136\224\184\178\224\184\129" },
	{ "Start Stage", "\224\185\128\224\184\163\224\184\180\224\185\136\224\184\161\224\184\148\224\185\136\224\184\178\224\184\153" },
	{ "Auto Result", "\224\184\156\224\184\165\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Quit & Bank", "\224\184\173\224\184\173\224\184\129 & \224\185\128\224\184\129\224\185\135\224\184\154\224\185\129\224\184\149\224\185\137\224\184\161" },
	{ "Large First", "\224\185\131\224\184\171\224\184\141\224\185\136\224\184\129\224\185\136\224\184\173\224\184\153" },
	{ "Small First", "\224\185\128\224\184\165\224\185\135\224\184\129\224\184\129\224\185\136\224\184\173\224\184\153" },
	{ "Free Summon", "\224\184\170\224\184\184\224\185\136\224\184\161\224\184\159\224\184\163\224\184\181" },
	{ "Summon Once", "\224\184\170\224\184\184\224\185\136\224\184\161\224\184\171\224\184\153\224\184\182\224\185\136\224\184\135\224\184\132\224\184\163\224\184\177\224\185\137\224\184\135" },
	{ "Awaken Team", "\224\184\155\224\184\165\224\184\184\224\184\129\224\184\158\224\184\165\224\184\177\224\184\135\224\184\151\224\184\181\224\184\161" },
	{ "Keep Tokens", "\224\185\128\224\184\129\224\185\135\224\184\154\224\185\130\224\184\151\224\185\128\224\184\132\224\184\153\224\185\132\224\184\167\224\185\137" },
	{ "Copy Job ID", "\224\184\132\224\184\177\224\184\148\224\184\165\224\184\173\224\184\129 Job ID" },
	{ "Join Job ID", "\224\185\128\224\184\130\224\185\137\224\184\178 Job ID" },
	{ "switches on", "\224\184\170\224\184\167\224\184\180\224\184\149\224\184\138\224\185\140\224\184\151\224\184\181\224\185\136\224\185\128\224\184\155\224\184\180\224\184\148" },
	{ "Not started", "\224\184\162\224\184\177\224\184\135\224\185\132\224\184\161\224\185\136\224\185\128\224\184\163\224\184\180\224\185\136\224\184\161" },
	{ "type a code", "\224\184\158\224\184\180\224\184\161\224\184\158\224\185\140\224\185\130\224\184\132\224\185\137\224\184\148" },
	{ "player name", "\224\184\138\224\184\183\224\185\136\224\184\173\224\184\156\224\184\185\224\185\137\224\185\128\224\184\165\224\185\136\224\184\153" },
	{ "Team in use", "\224\184\151\224\184\181\224\184\161\224\184\151\224\184\181\224\185\136\224\185\131\224\184\138\224\185\137\224\184\173\224\184\162\224\184\185\224\185\136" },
	{ "since start", "\224\184\149\224\184\177\224\185\137\224\184\135\224\185\129\224\184\149\224\185\136\224\185\128\224\184\163\224\184\180\224\185\136\224\184\161" },
	{ "saving gems", "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\185\128\224\184\129\224\185\135\224\184\154\224\185\128\224\184\158\224\184\138\224\184\163" },
	{ "STORY STAGE", "\224\184\148\224\185\136\224\184\178\224\184\153\224\185\128\224\184\153\224\184\183\224\185\137\224\184\173\224\185\128\224\184\163\224\184\183\224\185\136\224\184\173\224\184\135" },
	{ "SECRET BOSS", "\224\184\154\224\184\173\224\184\170\224\184\165\224\184\177\224\184\154" },
	{ "Auto Kaitun", "\224\185\132\224\184\132\224\184\149\224\184\184\224\184\153\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "free summon", "\224\184\170\224\184\184\224\185\136\224\184\161\224\184\159\224\184\163\224\184\181" },
	{ "free reroll", "\224\184\163\224\184\181\224\185\130\224\184\163\224\184\165\224\184\159\224\184\163\224\184\181" },
	{ "claim flags", "\224\184\152\224\184\135\224\184\163\224\184\177\224\184\154\224\184\163\224\184\178\224\184\135\224\184\167\224\184\177\224\184\165" },
	{ "left to you", "\224\184\163\224\184\173\224\184\132\224\184\184\224\184\147\224\184\149\224\184\177\224\184\148\224\184\170\224\184\180\224\184\153\224\185\131\224\184\136" },
	{ "Win & Lose", "\224\184\138\224\184\153\224\184\176 & \224\185\129\224\184\158\224\185\137" },
	{ "Crest Roll", "\224\184\170\224\184\184\224\185\136\224\184\161\224\185\128\224\184\132\224\184\163\224\184\170\224\184\149\224\185\140" },
	{ "Auto Trade", "\224\185\128\224\184\151\224\184\163\224\184\148\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Auto Claim", "\224\184\163\224\184\177\224\184\154\224\184\163\224\184\178\224\184\135\224\184\167\224\184\177\224\184\165\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Not Mapped", "\224\184\162\224\184\177\224\184\135\224\185\132\224\184\161\224\185\136\224\184\163\224\184\173\224\184\135\224\184\163\224\184\177\224\184\154" },
	{ "Last Start", "\224\185\128\224\184\163\224\184\180\224\185\136\224\184\161\224\184\165\224\185\136\224\184\178\224\184\170\224\184\184\224\184\148" },
	{ "Characters", "\224\184\149\224\184\177\224\184\167\224\184\165\224\184\176\224\184\132\224\184\163" },
	{ "Play Style", "\224\184\170\224\185\132\224\184\149\224\184\165\224\185\140\224\184\129\224\184\178\224\184\163\224\185\128\224\184\165\224\185\136\224\184\153" },
	{ "Trade Mode", "\224\185\130\224\184\171\224\184\161\224\184\148\224\185\128\224\184\151\224\184\163\224\184\148" },
	{ "Story Auto", "\224\185\128\224\184\153\224\184\183\224\185\137\224\184\173\224\185\128\224\184\163\224\184\183\224\185\136\224\184\173\224\184\135\224\184\173\224\184\173\224\185\130\224\184\149\224\185\137" },
	{ "Difficulty", "\224\184\132\224\184\167\224\184\178\224\184\161\224\184\162\224\184\178\224\184\129" },
	{ "Next Stage", "\224\184\148\224\185\136\224\184\178\224\184\153\224\184\150\224\184\177\224\184\148\224\185\132\224\184\155" },
	{ "World Boss", "\224\185\128\224\184\167\224\184\180\224\184\165\224\184\148\224\185\140\224\184\154\224\184\173\224\184\170" },
	{ "Every %s h", "\224\184\151\224\184\184\224\184\129 %s \224\184\138\224\184\161." },
	{ "No banners", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\184\149\224\184\185\224\185\137\224\184\170\224\184\184\224\185\136\224\184\161" },
	{ "Daily Gift", "\224\184\130\224\184\173\224\184\135\224\184\130\224\184\167\224\184\177\224\184\141\224\184\163\224\184\178\224\184\162\224\184\167\224\184\177\224\184\153" },
	{ "Group Gift", "\224\184\130\224\184\173\224\184\135\224\184\130\224\184\167\224\184\177\224\184\141\224\184\129\224\184\165\224\184\184\224\185\136\224\184\161" },
	{ "ARENA SHOP", "\224\184\163\224\185\137\224\184\178\224\184\153\224\184\132\224\185\137\224\184\178\224\184\170\224\184\153\224\184\178\224\184\161\224\184\155\224\184\163\224\184\176\224\184\165\224\184\173\224\184\135" },
	{ "GUILD SHOP", "\224\184\163\224\185\137\224\184\178\224\184\153\224\184\132\224\185\137\224\184\178\224\184\129\224\184\180\224\184\165\224\184\148\224\185\140" },
	{ "Roll Until", "\224\184\170\224\184\184\224\185\136\224\184\161\224\184\136\224\184\153\224\185\132\224\184\148\224\185\137" },
	{ "Auto Ramen", "\224\184\163\224\184\178\224\185\128\224\184\161\224\185\135\224\184\135\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Cook Up To", "\224\184\151\224\184\179\224\184\170\224\184\185\224\184\135\224\184\170\224\184\184\224\184\148" },
	{ "Bigger Bag", "\224\184\129\224\184\163\224\184\176\224\185\128\224\184\155\224\185\139\224\184\178\224\185\131\224\184\171\224\184\141\224\185\136\224\184\130\224\184\182\224\185\137\224\184\153" },
	{ "Server Hop", "\224\184\162\224\185\137\224\184\178\224\184\162\224\185\128\224\184\139\224\184\180\224\184\163\224\185\140\224\184\159\224\185\128\224\184\167\224\184\173\224\184\163\224\185\140" },
	{ "In the bag", "\224\185\131\224\184\153\224\184\129\224\184\163\224\184\176\224\185\128\224\184\155\224\185\139\224\184\178" },
	{ "GUILD BOSS", "\224\184\154\224\184\173\224\184\170\224\184\129\224\184\180\224\184\165\224\184\148\224\185\140" },
	{ "PLAY STYLE", "\224\184\170\224\185\132\224\184\149\224\184\165\224\185\140\224\184\129\224\184\178\224\184\163\224\185\128\224\184\165\224\185\136\224\184\153" },
	{ "rushResult", "\224\184\156\224\184\165\224\184\163\224\184\177\224\184\138" },
	{ "elemResult", "\224\184\156\224\184\165\224\184\152\224\184\178\224\184\149\224\184\184" },
	{ "tavernSend", "\224\184\170\224\185\136\224\184\135\224\185\130\224\184\163\224\184\135\224\185\128\224\184\149\224\184\181\224\185\138\224\184\162\224\184\161" },
	{ "spare pets", "\224\185\128\224\184\158\224\185\135\224\184\149\224\184\170\224\185\136\224\184\167\224\184\153\224\185\128\224\184\129\224\184\180\224\184\153" },
	{ "trade done", "\224\185\128\224\184\151\224\184\163\224\184\148\224\185\128\224\184\170\224\184\163\224\185\135\224\184\136" },
	{ "team power", "\224\184\158\224\184\165\224\184\177\224\184\135\224\184\151\224\184\181\224\184\161" },
	{ "Open LIVE", "\224\185\128\224\184\155\224\184\180\224\184\148\224\185\132\224\184\165\224\184\159\224\185\140" },
	{ "Send Eggs", "\224\184\170\224\185\136\224\184\135\224\185\132\224\184\130\224\185\136" },
	{ "Send Pets", "\224\184\170\224\185\136\224\184\135\224\185\128\224\184\158\224\185\135\224\184\149" },
	{ "Send Gear", "\224\184\170\224\185\136\224\184\135\224\184\173\224\184\184\224\184\155\224\184\129\224\184\163\224\184\147\224\185\140" },
	{ "Farm Gems", "\224\184\159\224\184\178\224\184\163\224\185\140\224\184\161\224\185\128\224\184\158\224\184\138\224\184\163" },
	{ "Raid Auto", "\224\185\128\224\184\163\224\184\148\224\184\173\224\184\173\224\185\130\224\184\149\224\185\137" },
	{ "On Defeat", "\224\185\128\224\184\161\224\184\183\224\185\136\224\184\173\224\185\129\224\184\158\224\185\137" },
	{ "Delay (s)", "\224\184\171\224\184\153\224\185\136\224\184\167\224\184\135\224\185\128\224\184\167\224\184\165\224\184\178 (\224\184\167\224\184\180)" },
	{ "Try Again", "\224\184\165\224\184\173\224\184\135\224\184\173\224\184\181\224\184\129\224\184\132\224\184\163\224\184\177\224\185\137\224\184\135" },
	{ "Auto Raid", "\224\185\128\224\184\163\224\184\148\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Raid Boss", "\224\184\154\224\184\173\224\184\170\224\185\128\224\184\163\224\184\148" },
	{ "Keep Gems", "\224\185\128\224\184\129\224\185\135\224\184\154\224\185\128\224\184\158\224\184\138\224\184\163\224\185\132\224\184\167\224\185\137" },
	{ "Featured:", "\224\184\149\224\184\177\224\184\167\224\185\128\224\184\148\224\185\136\224\184\153:" },
	{ "Claim Now", "\224\184\163\224\184\177\224\184\154\224\184\149\224\184\173\224\184\153\224\184\153\224\184\181\224\185\137" },
	{ "Team Slot", "\224\184\138\224\185\136\224\184\173\224\184\135\224\184\151\224\184\181\224\184\161" },
	{ "[Premium]", "[\224\184\158\224\184\163\224\184\181\224\185\128\224\184\161\224\184\181\224\184\162\224\184\161]" },
	{ "Search...", "\224\184\132\224\185\137\224\184\153\224\184\171\224\184\178..." },
	{ "Legendary", "\224\184\149\224\184\179\224\184\153\224\184\178\224\184\153" },
	{ "LIVE INFO", "\224\184\130\224\185\137\224\184\173\224\184\161\224\184\185\224\184\165\224\184\170\224\184\148" },
	{ "summoning", "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\170\224\184\184\224\185\136\224\184\161" },
	{ "SUMMONING", "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\170\224\184\184\224\185\136\224\184\161" },
	{ "Elem Keys", "\224\184\129\224\184\184\224\184\141\224\185\129\224\184\136\224\184\152\224\184\178\224\184\149\224\184\184" },
	{ "Loot Bags", "\224\184\150\224\184\184\224\184\135\224\184\165\224\184\185\224\184\151" },
	{ "BEST WAVE", "\224\185\128\224\184\167\224\184\159\224\184\170\224\184\185\224\184\135\224\184\170\224\184\184\224\184\148" },
	{ "Best wave", "\224\185\128\224\184\167\224\184\159\224\184\170\224\184\185\224\184\135\224\184\170\224\184\184\224\184\148" },
	{ "BOSS RUSH", "\224\184\154\224\184\173\224\184\170\224\184\163\224\184\177\224\184\138" },
	{ "RAID BOSS", "\224\184\154\224\184\173\224\184\170\224\185\128\224\184\163\224\184\148" },
	{ "SPEED RUN", "\224\184\170\224\184\155\224\184\181\224\184\148\224\184\163\224\184\177\224\184\153" },
	{ "worldboss", "\224\185\128\224\184\167\224\184\180\224\184\165\224\184\148\224\185\140\224\184\154\224\184\173\224\184\170" },
	{ "farm gems", "\224\184\159\224\184\178\224\184\163\224\185\140\224\184\161\224\185\128\224\184\158\224\184\138\224\184\163" },
	{ "Settings", "\224\184\149\224\184\177\224\185\137\224\184\135\224\184\132\224\185\136\224\184\178" },
	{ "Auto Buy", "\224\184\139\224\184\183\224\185\137\224\184\173\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "3x Speed", "\224\185\128\224\184\163\224\185\136\224\184\135\224\184\132\224\184\167\224\184\178\224\184\161\224\185\128\224\184\163\224\185\135\224\184\167 3x" },
	{ "Rush Win", "\224\184\138\224\184\153\224\184\176\224\184\163\224\184\177\224\184\138" },
	{ "Rush End", "\224\184\136\224\184\154\224\184\163\224\184\177\224\184\138" },
	{ "Continue", "\224\185\132\224\184\155\224\184\149\224\185\136\224\184\173" },
	{ "Standard", "\224\184\161\224\184\178\224\184\149\224\184\163\224\184\144\224\184\178\224\184\153" },
	{ "Equipped", "\224\184\170\224\184\167\224\184\161\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "Missions", "\224\184\160\224\184\178\224\184\163\224\184\129\224\184\180\224\184\136" },
	{ "Send Now", "\224\184\170\224\185\136\224\184\135\224\184\149\224\184\173\224\184\153\224\184\153\224\184\181\224\185\137" },
	{ "No meals", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\185\128\224\184\161\224\184\153\224\184\185" },
	{ "2x Drops", "\224\184\148\224\184\163\224\184\173\224\184\155 2x" },
	{ "Upgrades", "\224\184\173\224\184\177\224\184\155\224\185\128\224\184\129\224\184\163\224\184\148" },
	{ "STARTING", "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\185\128\224\184\163\224\184\180\224\185\136\224\184\161" },
	{ "Team set", "\224\184\149\224\184\177\224\185\137\224\184\135\224\184\151\224\184\181\224\184\161\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ " folder.", "" },
	{ "Pet Eggs", "\224\185\132\224\184\130\224\185\136\224\185\128\224\184\158\224\185\135\224\184\149" },
	{ "bestTeam", "\224\184\151\224\184\181\224\184\161\224\184\148\224\184\181\224\184\170\224\184\184\224\184\148" },
	{ "team set", "\224\184\149\224\184\177\224\185\137\224\184\135\224\184\151\224\184\181\224\184\161\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "accepted", "\224\184\162\224\184\173\224\184\161\224\184\163\224\184\177\224\184\154" },
	{ "none yet", "\224\184\162\224\184\177\224\184\135\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181" },
	{ "Accepted", "\224\184\162\224\184\173\224\184\161\224\184\163\224\184\177\224\184\154" },
	{ "Rewards", "\224\184\163\224\184\178\224\184\135\224\184\167\224\184\177\224\184\165" },
	{ "Upgrade", "\224\184\173\224\184\177\224\184\155\224\185\128\224\184\129\224\184\163\224\184\148" },
	{ "Send To", "\224\184\170\224\185\136\224\184\135\224\185\131\224\184\171\224\185\137" },
	{ "Chapter", "\224\184\154\224\184\151" },
	{ "Buy Now", "\224\184\139\224\184\183\224\185\137\224\184\173\224\184\149\224\184\173\224\184\153\224\184\153\224\184\181\224\185\137" },
	{ "in team", "\224\184\173\224\184\162\224\184\185\224\185\136\224\185\131\224\184\153\224\184\151\224\184\181\224\184\161" },
	{ "not run", "\224\184\162\224\184\177\224\184\135\224\185\132\224\184\161\224\185\136\224\185\132\224\184\148\224\185\137\224\184\163\224\184\177\224\184\153" },
	{ "Online:", "\224\184\173\224\184\173\224\184\153\224\185\132\224\184\165\224\184\153\224\185\140:" },
	{ "Summons", "\224\184\170\224\184\184\224\185\136\224\184\161" },
	{ "Results", "\224\184\156\224\184\165\224\184\165\224\184\177\224\184\158\224\184\152\224\185\140" },
	{ "Started", "\224\185\128\224\184\163\224\184\180\224\185\136\224\184\161\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "Redrawn", "\224\184\167\224\184\178\224\184\148\224\185\131\224\184\171\224\184\161\224\185\136\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "claimed", "\224\184\163\224\184\177\224\184\154\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "Failed:", "\224\184\165\224\185\137\224\184\161\224\185\128\224\184\171\224\184\165\224\184\167:" },
	{ "Runtime", "\224\185\128\224\184\167\224\184\165\224\184\178\224\184\163\224\184\177\224\184\153" },
	{ "Session", "\224\185\128\224\184\139\224\184\170\224\184\138\224\184\177\224\184\153" },
	{ "NOT YET", "\224\184\162\224\184\177\224\184\135\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181" },
	{ "Scrolls", "\224\184\170\224\184\129\224\184\163\224\184\173\224\184\165\224\184\165\224\185\140" },
	{ "Friends", "\224\185\128\224\184\158\224\184\183\224\185\136\224\184\173\224\184\153" },
	{ "Waiting", "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\163\224\184\173" },
	{ "Farming", "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\159\224\184\178\224\184\163\224\185\140\224\184\161" },
	{ "Active:", "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\151\224\184\179:" },
	{ "bestPet", "\224\185\128\224\184\158\224\185\135\224\184\149\224\184\148\224\184\181\224\184\170\224\184\184\224\184\148" },
	{ "resting", "\224\184\158\224\184\177\224\184\129\224\184\173\224\184\181\224\184\129" },
	{ "upgrade", "\224\184\173\224\184\177\224\184\155\224\185\128\224\184\129\224\184\163\224\184\148" },
	{ "give up", "\224\184\162\224\184\173\224\184\161\224\185\129\224\184\158\224\185\137" },
	{ "Studio", "\224\184\171\224\184\153\224\185\137\224\184\178\224\184\171\224\184\165\224\184\177\224\184\129" },
	{ "Kaitun", "\224\185\132\224\184\132\224\184\149\224\184\184\224\184\153" },
	{ "Unlock", "\224\184\155\224\184\165\224\184\148\224\184\165\224\185\135\224\184\173\224\184\129" },
	{ "Repeat", "\224\185\128\224\184\165\224\185\136\224\184\153\224\184\139\224\185\137\224\184\179" },
	{ "Stages", "\224\184\148\224\185\136\224\184\178\224\184\153" },
	{ "Normal", "\224\184\155\224\184\129\224\184\149\224\184\180" },
	{ "On Win", "\224\185\128\224\184\161\224\184\183\224\185\136\224\184\173\224\184\138\224\184\153\224\184\176" },
	{ "Replay", "\224\185\128\224\184\165\224\185\136\224\184\153\224\184\139\224\185\137\224\184\179" },
	{ "Ignore", "\224\184\130\224\185\137\224\184\178\224\184\161" },
	{ "Cancel", "\224\184\162\224\184\129\224\185\128\224\184\165\224\184\180\224\184\129" },
	{ "bosses", "\224\184\154\224\184\173\224\184\170" },
	{ "Pulls:", "\224\184\136\224\184\179\224\184\153\224\184\167\224\184\153\224\184\132\224\184\163\224\184\177\224\185\137\224\184\135:" },
	{ "always", "\224\184\149\224\184\165\224\184\173\224\184\148" },
	{ "Redeem", "\224\185\129\224\184\165\224\184\129\224\185\130\224\184\132\224\185\137\224\184\148" },
	{ "locked", "\224\184\165\224\185\135\224\184\173\224\184\129" },
	{ "Rejoin", "\224\185\128\224\184\130\224\185\137\224\184\178\224\185\128\224\184\139\224\184\180\224\184\163\224\185\140\224\184\159\224\185\131\224\184\171\224\184\161\224\185\136" },
	{ "Claims", "\224\184\163\224\184\177\224\184\154\224\184\163\224\184\178\224\184\135\224\184\167\224\184\177\224\184\165" },
	{ "Copied", "\224\184\132\224\184\177\224\184\148\224\184\165\224\184\173\224\184\129\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "bought", "\224\184\139\224\184\183\224\185\137\224\184\173\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "Report", "\224\184\163\224\184\178\224\184\162\224\184\135\224\184\178\224\184\153" },
	{ "Search", "\224\184\132\224\185\137\224\184\153\224\184\171\224\184\178" },
	{ "Common", "\224\184\152\224\184\163\224\184\163\224\184\161\224\184\148\224\184\178" },
	{ "Mythic", "\224\185\128\224\184\151\224\184\158\224\184\153\224\184\180\224\184\162\224\184\178\224\184\162" },
	{ "SAVING", "\224\185\128\224\184\129\224\185\135\224\184\154\224\185\128\224\184\158\224\184\138\224\184\163" },
	{ "No Pet", "\224\185\132\224\184\161\224\185\136\224\184\161\224\184\181\224\185\128\224\184\158\224\185\135\224\184\149" },
	{ "Medals", "\224\185\128\224\184\171\224\184\163\224\184\181\224\184\162\224\184\141" },
	{ "KAITUN", "\224\185\132\224\184\132\224\184\149\224\184\184\224\184\153" },
	{ "kaitun", "\224\185\132\224\184\132\224\184\149\224\184\184\224\184\153" },
	{ "result", "\224\184\156\224\184\165" },
	{ "secret", "\224\184\154\224\184\173\224\184\170\224\184\165\224\184\177\224\184\154" },
	{ "summon", "\224\184\170\224\184\184\224\185\136\224\184\161" },
	{ "extras", "\224\185\128\224\184\158\224\185\135\224\184\149\224\184\170\224\185\136\224\184\167\224\184\153\224\185\128\224\184\129\224\184\180\224\184\153" },
	{ "tavern", "\224\185\130\224\184\163\224\184\135\224\185\128\224\184\149\224\184\181\224\185\138\224\184\162\224\184\161" },
	{ "awaken", "\224\184\155\224\184\165\224\184\184\224\184\129\224\184\158\224\184\165\224\184\177\224\184\135" },
	{ "rolled", "\224\184\170\224\184\184\224\185\136\224\184\161\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "create", "\224\184\170\224\184\163\224\185\137\224\184\178\224\184\135" },
	{ "Stage", "\224\184\148\224\185\136\224\184\178\224\184\153" },
	{ "Items", "\224\185\132\224\184\173\224\185\128\224\184\151\224\184\161" },
	{ "Ramen", "\224\184\163\224\184\178\224\185\128\224\184\161\224\185\135\224\184\135" },
	{ "Check", "\224\184\149\224\184\163\224\184\167\224\184\136\224\184\170\224\184\173\224\184\154" },
	{ "Retry", "\224\184\165\224\184\173\224\184\135\224\185\131\224\184\171\224\184\161\224\185\136" },
	{ "Leave", "\224\184\173\224\184\173\224\184\129" },
	{ "Fight", "\224\184\170\224\184\185\224\185\137" },
	{ "Pulls", "\224\184\136\224\184\179\224\184\153\224\184\167\224\184\153\224\184\132\224\184\163\224\184\177\224\185\137\224\184\135" },
	{ "Pity:", "\224\184\158\224\184\180\224\184\149\224\184\181\224\185\137:" },
	{ "OWNED", "\224\184\161\224\184\181\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "About", "\224\185\128\224\184\129\224\184\181\224\185\136\224\184\162\224\184\167\224\184\129\224\184\177\224\184\154" },
	{ "Place", "\224\185\128\224\184\158\224\184\165\224\184\170" },
	{ "Ready", "\224\184\158\224\184\163\224\185\137\224\184\173\224\184\161" },
	{ "Close", "\224\184\155\224\184\180\224\184\148" },
	{ "Menus", "\224\185\128\224\184\161\224\184\153\224\184\185" },
	{ "Empty", "\224\184\167\224\185\136\224\184\178\224\184\135" },
	{ "Frags", "\224\185\128\224\184\168\224\184\169" },
	{ "Level", "\224\185\128\224\184\165\224\185\128\224\184\167\224\184\165" },
	{ "Chars", "\224\184\149\224\184\177\224\184\167\224\184\165\224\184\176\224\184\132\224\184\163" },
	{ "Power", "\224\184\158\224\184\165\224\184\177\224\184\135" },
	{ "trade", "\224\185\128\224\184\151\224\184\163\224\184\148" },
	{ "hatch", "\224\184\159\224\184\177\224\184\129\224\185\132\224\184\130\224\185\136" },
	{ "claim", "\224\184\163\224\184\177\224\184\154\224\184\163\224\184\178\224\184\135\224\184\167\224\184\177\224\184\165" },
	{ "level", "\224\185\128\224\184\165\224\185\128\224\184\167\224\184\165" },
	{ "crest", "\224\185\128\224\184\132\224\184\163\224\184\170\224\184\149\224\185\140" },
	{ "ramen", "\224\184\163\224\184\178\224\185\128\224\184\161\224\185\135\224\184\135" },
	{ "guild", "\224\184\129\224\184\180\224\184\165\224\184\148\224\185\140" },
	{ "start", "\224\185\128\224\184\163\224\184\180\224\185\136\224\184\161" },
	{ "equip", "\224\184\170\224\184\167\224\184\161" },
	{ "fight", "\224\184\170\224\184\185\224\185\137" },
	{ "asked", "\224\184\130\224\184\173" },
	{ "ready", "\224\184\158\224\184\163\224\185\137\224\184\173\224\184\161" },
	{ "needs", "\224\184\149\224\185\137\224\184\173\224\184\135\224\184\129\224\184\178\224\184\163" },
	{ "stage", "\224\184\148\224\185\136\224\184\178\224\184\153" },
	{ "clear", "\224\185\128\224\184\132\224\184\165\224\184\181\224\184\162\224\184\163\224\185\140" },
	{ "Data:", "\224\184\130\224\185\137\224\184\173\224\184\161\224\184\185\224\184\165:" },
	{ "Added", "\224\185\128\224\184\158\224\184\180\224\185\136\224\184\161" },
	{ "last:", "\224\184\165\224\185\136\224\184\178\224\184\170\224\184\184\224\184\148:" },
	{ "Farm", "\224\184\159\224\184\178\224\184\163\224\185\140\224\184\161" },
	{ "Shop", "\224\184\163\224\185\137\224\184\178\224\184\153\224\184\132\224\185\137\224\184\178" },
	{ "Code", "\224\185\130\224\184\132\224\185\137\224\184\148" },
	{ "Team", "\224\184\151\224\184\181\224\184\161" },
	{ "Live", "\224\185\132\224\184\165\224\184\159\224\185\140" },
	{ "Data", "\224\184\130\224\185\137\224\184\173\224\184\161\224\184\185\224\184\165" },
	{ "Hard", "\224\184\162\224\184\178\224\184\129" },
	{ "Easy", "\224\184\135\224\185\136\224\184\178\224\184\162" },
	{ "Rush", "\224\184\163\224\184\177\224\184\138" },
	{ "live", "\224\185\128\224\184\155\224\184\180\224\184\148\224\184\173\224\184\162\224\184\185\224\185\136" },
	{ "Meal", "\224\185\128\224\184\161\224\184\153\224\184\185" },
	{ "gems", "\224\185\128\224\184\158\224\184\138\224\184\163" },
	{ "Done", "\224\185\128\224\184\170\224\184\163\224\185\135\224\184\136" },
	{ "Sent", "\224\184\170\224\185\136\224\184\135\224\185\129\224\184\165\224\185\137\224\184\167" },
	{ "Ping", "\224\184\155\224\184\180\224\184\135" },
	{ "Rare", "\224\184\171\224\184\178\224\184\162\224\184\178\224\184\129" },
	{ "Epic", "\224\184\161\224\184\171\224\184\178\224\184\129\224\184\178\224\184\158\224\184\162\224\185\140" },
	{ "Slot", "\224\184\138\224\185\136\224\184\173\224\184\135" },
	{ "Gems", "\224\185\128\224\184\158\224\184\138\224\184\163" },
	{ "Gear", "\224\184\173\224\184\184\224\184\155\224\184\129\224\184\163\224\184\147\224\185\140" },
	{ "Pets", "\224\185\128\224\184\158\224\185\135\224\184\149" },
	{ "Idle", "\224\184\167\224\185\136\224\184\178\224\184\135" },
	{ "farm", "\224\184\159\224\184\178\224\184\163\224\185\140\224\184\161" },
	{ "rush", "\224\184\163\224\184\177\224\184\138" },
	{ "raid", "\224\185\128\224\184\163\224\184\148" },
	{ "elem", "\224\184\152\224\184\178\224\184\149\224\184\184" },
	{ "shop", "\224\184\163\224\185\137\224\184\178\224\184\153\224\184\132\224\185\137\224\184\178" },
	{ "gear", "\224\184\173\224\184\184\224\184\155\224\184\129\224\184\163\224\184\147\224\185\140" },
	{ "fuse", "\224\184\163\224\184\167\224\184\161\224\185\128\224\184\158\224\185\135\224\184\149" },
	{ "bags", "\224\184\150\224\184\184\224\184\135\224\184\165\224\184\185\224\184\151" },
	{ "sell", "\224\184\130\224\184\178\224\184\162" },
	{ "eggs", "\224\185\132\224\184\130\224\185\136" },
	{ "send", "\224\184\170\224\185\136\224\184\135" },
	{ "auto", "\224\184\173\224\184\177\224\184\149\224\185\130\224\184\153\224\184\161\224\184\177\224\184\149\224\184\180" },
	{ "Off", "\224\184\155\224\184\180\224\184\148" },
	{ "Ore", "\224\185\129\224\184\163\224\185\136" },
	{ "On", "\224\185\128\224\184\155\224\184\180\224\184\148" },
	{ "ok", "\224\184\170\224\184\179\224\185\128\224\184\163\224\185\135\224\184\136" },
	{ "Best W", "\224\185\128\224\184\167\224\184\159\224\184\170\224\184\185\224\184\135\224\184\170\224\184\184\224\184\148 ", true },
	{ "Lv.", "\224\185\128\224\184\165\224\185\128\224\184\167\224\184\165 ", true },
}
local EXACT = {}
for _, item in PHRASES do
	if item[3] ~= true then
		EXACT[item[1]] = item[2]
	end
end
local EXACT_ONLY = {
	["ON"] = "\224\185\128\224\184\155\224\184\180\224\184\148",
	["OFF"] = "\224\184\155\224\184\180\224\184\148",
	["STORY"] = "\224\185\128\224\184\153\224\184\183\224\185\137\224\184\173\224\185\128\224\184\163\224\184\183\224\185\136\224\184\173\224\184\135",
	["RUSH"] = "\224\184\163\224\184\177\224\184\138",
	["RAID"] = "\224\185\128\224\184\163\224\184\148",
	["ELEMENTAL"] = "\224\184\152\224\184\178\224\184\149\224\184\184",
	["INFINITE"] = "\224\185\132\224\184\161\224\185\136\224\184\136\224\184\179\224\184\129\224\184\177\224\184\148",
	["SECRET"] = "\224\184\165\224\184\177\224\184\154",
	["GUILD"] = "\224\184\129\224\184\180\224\184\165\224\184\148\224\185\140",
	["WAITING"] = "\224\184\163\224\184\173",
	["ARENA"] = "\224\184\170\224\184\153\224\184\178\224\184\161\224\184\155\224\184\163\224\184\176\224\184\165\224\184\173\224\184\135",
	["DUEL"] = "\224\184\148\224\184\167\224\184\165",
	["DUNGEON"] = "\224\184\148\224\184\177\224\184\153\224\185\128\224\184\136\224\184\181\224\184\162\224\184\153",
	["PET"] = "\224\185\128\224\184\158\224\185\135\224\184\149",
	["GEMS"] = "\224\185\128\224\184\158\224\184\138\224\184\163",
	["ORE"] = "\224\185\129\224\184\163\224\185\136",
	["FREE"] = "\224\184\159\224\184\163\224\184\181",
	["PREMIUM"] = "\224\184\158\224\184\163\224\184\181\224\185\128\224\184\161\224\184\181\224\184\162\224\184\161",
	["ACTIVE"] = "\224\185\131\224\184\138\224\185\137\224\184\135\224\184\178\224\184\153\224\184\173\224\184\162\224\184\185\224\185\136",
	["AWAY"] = "\224\185\132\224\184\161\224\185\136\224\184\173\224\184\162\224\184\185\224\185\136",
	["VERIFYING"] = "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\149\224\184\163\224\184\167\224\184\136\224\184\170\224\184\173\224\184\154",
	["Infinite"] = "\224\185\132\224\184\161\224\185\136\224\184\136\224\184\179\224\184\129\224\184\177\224\184\148",
	["Story"] = "\224\185\128\224\184\153\224\184\183\224\185\137\224\184\173\224\185\128\224\184\163\224\184\183\224\185\136\224\184\173\224\184\135",
	["Raid"] = "\224\185\128\224\184\163\224\184\148",
	["Boss Rush"] = "\224\184\154\224\184\173\224\184\170\224\184\163\224\184\177\224\184\138",
	["Elemental"] = "\224\184\152\224\184\178\224\184\149\224\184\184",
	["Auto Team"] = "\224\184\151\224\184\181\224\184\161\224\184\173\224\184\173\224\185\130\224\184\149\224\185\137",
	["Auto Pet"] = "\224\185\128\224\184\158\224\185\135\224\184\149\224\184\173\224\184\173\224\185\130\224\184\149\224\185\137",
	["Claim"] = "\224\184\163\224\184\177\224\184\154\224\184\163\224\184\178\224\184\135\224\184\167\224\184\177\224\184\165",
	["Tavern"] = "\224\185\130\224\184\163\224\184\135\224\185\128\224\184\149\224\184\181\224\185\138\224\184\162\224\184\161",
	["Trade"] = "\224\185\128\224\184\151\224\184\163\224\184\148",
	["Live log"] = "\224\184\154\224\184\177\224\184\153\224\184\151\224\184\182\224\184\129\224\185\132\224\184\165\224\184\159\224\185\140",
	["Summon"] = "\224\184\170\224\184\184\224\185\136\224\184\161\224\184\149\224\184\177\224\184\167\224\184\165\224\184\176\224\184\132\224\184\163",
	["Active: STORY"] = "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\151\224\184\179: \224\185\128\224\184\153\224\184\183\224\185\137\224\184\173\224\185\128\224\184\163\224\184\183\224\185\136\224\184\173\224\184\135",
	["Active: RUSH"] = "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\151\224\184\179: \224\184\163\224\184\177\224\184\138",
	["Active: RAID"] = "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\151\224\184\179: \224\185\128\224\184\163\224\184\148",
	["Active: ELEMENTAL"] = "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\151\224\184\179: \224\184\152\224\184\178\224\184\149\224\184\184",
	["Active: INFINITE"] = "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\151\224\184\179: \224\185\132\224\184\161\224\185\136\224\184\136\224\184\179\224\184\129\224\184\177\224\184\148",
	["Active: SECRET"] = "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\151\224\184\179: \224\184\165\224\184\177\224\184\154",
	["Active: GUILD"] = "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\151\224\184\179: \224\184\129\224\184\180\224\184\165\224\184\148\224\185\140",
	["Active: WAITING"] = "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\151\224\184\179: \224\184\163\224\184\173",
	["Active: IDLE"] = "\224\184\129\224\184\179\224\184\165\224\184\177\224\184\135\224\184\151\224\184\179: \224\184\167\224\185\136\224\184\178\224\184\135",
}
for en, th in EXACT_ONLY do
	EXACT[en] = th
end

-- translation: exact text first, then the longest phrases on whole words. Text this script does not know is returned unchanged.
local cache, cacheSize = {}, 0

local function isWord(ch)
	return ch ~= "" and string.find(ch, "^[%w_]") ~= nil
end

local function replacePhrase(text, en, th, loose)
	local leftCheck = not loose and isWord(string.sub(en, 1, 1))
	local rightCheck = not loose and isWord(string.sub(en, -1))
	local out, pos = {}, 1
	while true do
		local a, b = string.find(text, en, pos, true)
		if not a then
			break
		end
		local leftOk = not leftCheck or not isWord(a > 1 and string.sub(text, a - 1, a - 1) or "")
		local rightOk = (not rightCheck or not isWord(string.sub(text, b + 1, b + 1))) and string.sub(text, b + 1, b + 1) ~= "="
		if leftOk and rightOk then
			table.insert(out, string.sub(text, pos, a - 1))
			table.insert(out, th)
		else
			table.insert(out, string.sub(text, pos, b))
		end
		pos = b + 1
	end
	table.insert(out, string.sub(text, pos))
	return table.concat(out)
end

local function plain(text)
	if not string.find(text, "%a") then
		return text
	end
	local hit = EXACT[text]
	if hit then
		return hit
	end
	local lead, core, tail = string.match(text, "^(%s*)(.-)(%s*)$")
	if core ~= text and core ~= "" then
		hit = EXACT[core]
		if hit then
			return lead .. hit .. tail
		end
	end
	local out = text
	for _, item in PHRASES do
		if string.find(out, item[1], 1, true) then
			out = replacePhrase(out, item[1], item[2], item[3] == true)
		end
	end
	return out
end

-- Rich text keeps its tags: only the text between them is translated.
function Lang.t(text)
	if type(text) ~= "string" or text == "" then
		return text
	end
	local hit = cache[text]
	if hit ~= nil then
		return hit
	end
	local out
	if string.find(text, "<[%a/][^>]*>") then
		local parts, pos = {}, 1
		while true do
			local a, b = string.find(text, "<[%a/][^>]*>", pos)
			if not a then
				table.insert(parts, plain(string.sub(text, pos)))
				break
			end
			table.insert(parts, plain(string.sub(text, pos, a - 1)))
			table.insert(parts, string.sub(text, a, b))
			pos = b + 1
		end
		out = table.concat(parts)
	else
		out = plain(text)
	end
	if cacheSize > 4000 then
		cache, cacheSize = {}, 0
	end
	cache[text] = out
	cacheSize += 1
	return out
end

Lang.CODES = { "th", "en" }
Lang.NAMES = { th = "\224\185\132\224\184\151\224\184\162", en = "English" }

-- Language menu in the middle of the title bar, right after the map name, plus the live translation of every label.
-- x = { topbar = Instance, roots = function() -> { ScreenGui, ... }, windows = native window or nil, get = function() -> "en" | "th",
--       changed = function(code) }
-- While Thai is on, every label under the roots is translated in place (its English text is kept in an attribute and comes back
-- when English is chosen). Paragraph bodies are translated where the script writes them, so their height is measured on Thai.
function Lang.mount(x)
	local ui = {}
	local current = x.get() == "th" and "th" or "en"
	local OUT, BASE, SKIP, HOOKED = "NCLangOut", "NCLangBase", "NCLangSkip", "NCLangHooked"
	local bodies = {}
	local paragraphs = {}
	local rootHooked = {}
	local alive = true

	local function make(class, props, parent)
		local inst = Instance.new(class)
		for key, value in props do
			inst[key] = value
		end
		inst:SetAttribute(SKIP, true)
		inst:SetAttribute("DevilLiteralText", true)
		inst.Parent = parent
		return inst
	end

	---------------------------------------------------------------- translate in place
	local function labelClass(node)
		local class = node.ClassName
		return class == "TextLabel" or class == "TextButton"
	end

	local function skipped(node)
		return bodies[node] == true or node:GetAttribute(SKIP) == true or node:GetAttribute("DevilLiteralText") == true
	end

	local function localize(node)
		local class = node.ClassName
		if class == "TextBox" then
			local holder = node.PlaceholderText
			if holder ~= "" and node:GetAttribute("NCLangPOut") ~= holder and not skipped(node) then
				node:SetAttribute("NCLangPBase", holder)
				local th = Lang.t(holder)
				if th ~= holder then
					node:SetAttribute("NCLangPOut", th)
					node.PlaceholderText = th
				end
			end
			return
		end
		if not labelClass(node) or skipped(node) then
			return
		end
		local text = node.Text
		if text == "" or node:GetAttribute(OUT) == text then
			return
		end
		node:SetAttribute(BASE, text)
		local th = Lang.t(text)
		if th ~= text then
			node:SetAttribute(OUT, th)
			node.Text = th
		else
			node:SetAttribute(OUT, nil)
		end
	end

	local function revert(node)
		local class = node.ClassName
		if class == "TextBox" then
			local base, out = node:GetAttribute("NCLangPBase"), node:GetAttribute("NCLangPOut")
			if base ~= nil and out ~= nil and node.PlaceholderText == out then
				node.PlaceholderText = base
			end
			node:SetAttribute("NCLangPOut", nil)
			return
		end
		if not labelClass(node) then
			return
		end
		local base, out = node:GetAttribute(BASE), node:GetAttribute(OUT)
		if base ~= nil and out ~= nil and node.Text == out then
			node.Text = base
		end
		node:SetAttribute(OUT, nil)
	end

	local function handle(node)
		localize(node)
		if labelClass(node) and not node:GetAttribute(HOOKED) then
			node:SetAttribute(HOOKED, true)
			pcall(function()
				node:GetPropertyChangedSignal("Text"):Connect(function()
					if alive and current == "th" then
						localize(node)
					end
				end)
			end)
		end
	end

	local function rootsNow()
		local list = {}
		for _, root in x.roots() do
			if root then
				table.insert(list, root)
			end
		end
		return list
	end

	local function hookRoots()
		for _, root in rootsNow() do
			if not rootHooked[root] then
				rootHooked[root] = true
				pcall(function()
					root.DescendantAdded:Connect(function(node)
						if alive and current == "th" then
							handle(node)
						end
					end)
				end)
			end
		end
	end

	---------------------------------------------------------------- paragraph bodies
	local function wrapParagraphs()
		local native = x.window
		if type(native) ~= "table" or type(native.Tabs) ~= "table" then
			return
		end
		for _, tab in native.Tabs do
			for _, section in tab.Sections or {} do
				for _, comp in section.Components or {} do
					if type(comp) == "table" and type(comp.SetDescription) == "function" and comp.ValueBox and not paragraphs[comp] then
						local rec = { raw = comp.ValueBox.Text, orig = comp.SetDescription }
						paragraphs[comp] = rec
						bodies[comp.ValueBox] = true
						comp.SetDescription = function(self, text)
							rec.raw = tostring(text or "")
							return rec.orig(self, current == "th" and Lang.t(rec.raw) or rec.raw)
						end
					end
				end
			end
		end
	end

	---------------------------------------------------------------- the menu
	local topbar = x.topbar
	local panel = topbar and topbar.Parent
	local WIDTH, ROW = 112, 28
	local MENU_HEIGHT = #Lang.CODES * ROW + 8
	local pill, pillLabel, menu, catcher
	local rows = {}
	local open = false

	local function refreshMenu()
		if not pill then
			return
		end
		pillLabel.Text = Lang.NAMES[current]
		for code, item in rows do
			item.tick.Visible = code == current
			item.label.TextColor3 = code == current and Color3.fromRGB(104, 210, 255) or Color3.fromRGB(205, 212, 224)
		end
	end

	local function place()
		if not pill then
			return
		end
		local title = topbar:FindFirstChild("Title")
		local bounds = 0
		if title then
			local ok, size = pcall(function()
				return title.TextBounds.X
			end)
			bounds = ok and tonumber(size) or 0
		end
		local px = math.clamp(math.max(336, 44 + bounds + 18), 150, 560)
		pill.Position = UDim2.fromOffset(px, 7)
		menu.Position = UDim2.fromOffset(px, 34)
	end

	local function setOpen(flag)
		open = flag == true
		catcher.Visible = open
		if not open then
			menu.Visible = false
			return
		end
		place()
		menu.Size = UDim2.fromOffset(WIDTH, 0)
		menu.Visible = true
		local ok = pcall(function()
			local info = TweenInfo.new(0.14, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			game:GetService("TweenService"):Create(menu, info, { Size = UDim2.fromOffset(WIDTH, MENU_HEIGHT) }):Play()
		end)
		if not ok then
			menu.Size = UDim2.fromOffset(WIDTH, MENU_HEIGHT)
		end
	end

	function ui.apply(code, silent)
		current = code == "th" and "th" or "en"
		hookRoots()
		for _, root in rootsNow() do
			for _, node in root:GetDescendants() do
				if current == "th" then
					handle(node)
				else
					revert(node)
				end
			end
		end
		for comp, rec in paragraphs do
			pcall(rec.orig, comp, current == "th" and Lang.t(rec.raw) or rec.raw)
		end
		refreshMenu()
		place()
		if not silent and type(x.changed) == "function" then
			x.changed(current)
		end
	end

	if topbar and panel then
		pill = make("TextButton", {
			Name = "NCLangButton", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(26, 26, 30), BorderSizePixel = 0,
			Position = UDim2.fromOffset(336, 7), Size = UDim2.fromOffset(WIDTH, 24), Text = "", ZIndex = 8,
		}, topbar)
		make("UICorner", { CornerRadius = UDim.new(0, 6) }, pill)
		make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.fromRGB(70, 74, 88), Thickness = 1, Transparency = 0.35 }, pill)
		pillLabel = make("TextLabel", {
			Name = "Value", BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -28, 1, 0), Text = Lang.NAMES[current], TextColor3 = Color3.fromRGB(215, 225, 240), TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9,
		}, pill)
		make("TextLabel", {
			Name = "Arrow", BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Position = UDim2.new(1, -20, 0, 0),
			Size = UDim2.fromOffset(14, 24), Text = "\226\150\188", TextColor3 = Color3.fromRGB(150, 158, 176), TextSize = 8, ZIndex = 9,
		}, pill)

		catcher = make("TextButton", {
			Name = "NCLangCatcher", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1), Text = "", Visible = false, ZIndex = 58,
		}, panel)
		menu = make("Frame", {
			Name = "NCLangMenu", BackgroundColor3 = Color3.fromRGB(20, 21, 26), BorderSizePixel = 0, ClipsDescendants = true,
			Position = UDim2.fromOffset(336, 34), Size = UDim2.fromOffset(WIDTH, MENU_HEIGHT), Visible = false, ZIndex = 60,
		}, panel)
		make("UICorner", { CornerRadius = UDim.new(0, 8) }, menu)
		make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.fromRGB(70, 74, 88), Thickness = 1, Transparency = 0.3 }, menu)
		for index, code in Lang.CODES do
			local button = make("TextButton", {
				Name = "Lang_" .. code, AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(36, 38, 46), BackgroundTransparency = 1,
				BorderSizePixel = 0, Position = UDim2.fromOffset(4, 4 + (index - 1) * ROW), Size = UDim2.fromOffset(WIDTH - 8, ROW - 2),
				Text = "", ZIndex = 61,
			}, menu)
			make("UICorner", { CornerRadius = UDim.new(0, 6) }, button)
			local label = make("TextLabel", {
				Name = "Name", BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -30, 1, 0), Text = Lang.NAMES[code], TextColor3 = Color3.fromRGB(205, 212, 224), TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 62,
			}, button)
			local tick = make("TextLabel", {
				Name = "Tick", BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Position = UDim2.new(1, -22, 0, 0),
				Size = UDim2.fromOffset(16, ROW - 2), Text = "\226\156\147", TextColor3 = Color3.fromRGB(104, 210, 255), TextSize = 13, ZIndex = 62,
			}, button)
			rows[code] = { button = button, label = label, tick = tick }
			button.MouseEnter:Connect(function()
				button.BackgroundTransparency = 0.4
			end)
			button.MouseLeave:Connect(function()
				button.BackgroundTransparency = 1
			end)
			button.Activated:Connect(function()
				setOpen(false)
				if code ~= current then
					ui.apply(code)
				end
			end)
		end
		pill.Activated:Connect(function()
			setOpen(not open)
		end)
		catcher.Activated:Connect(function()
			setOpen(false)
		end)
		pcall(function()
			local title = topbar:FindFirstChild("Title")
			if title then
				title:GetPropertyChangedSignal("TextBounds"):Connect(place)
			end
		end)
		ui.pill, ui.menu, ui.rows, ui.catcher = pill, menu, rows, catcher
		function ui.setOpen(flag)
			setOpen(flag)
		end
	end

	function ui.tr(text)
		return current == "th" and Lang.t(text) or text
	end

	function ui.current()
		return current
	end

	function ui.destroy()
		alive = false
		for _, item in { pill, menu, catcher } do
			pcall(function()
				item:Destroy()
			end)
		end
	end

	wrapParagraphs()
	refreshMenu()
	place()
	if current == "th" then
		ui.apply("th", true)
	end
	return ui
end

return Lang

end)()
Core.Auto = (function()
-- auto.luau | Luau (executor) | Anime Pixel Legends | Auto Farm scheduler (Story + Infinite + Modes), Kaitun (premium), Auto Trade
-- Calls and fields come from the client dump Run_20261207_222204_1:
--   fights: StoryUI.InStory, BossRushUI.InRush, RaidUI.InRaid, ElemRushUI/SecretUI/DungeonUI/GuildUI.InFight (module state, read only)
--   story:  Story.Diffs / Count / First / DiffUnlocked / Prog / Unlocked, data[diff.key][stage] = stars (0 = not cleared)
--   inf:    Leaving Story/Rush/Raid/Elem returns the player to Infinite wave battle (0074_UI.lua:3576, 0068_StoryUI.lua:1800)
--   rush:   BossRush.RestLeft(data.rushClearAt, now); elemental: ElemRush.WinsLeft(data, boss, data.day) or an "ekey" stack
--   trade:  Remotes.Trade(...) = players / ask(id) / yes|no(fromId) / add(kind, key[, n]) / remove / ready(bool) / cancel,
--           Remotes.TradeEv(event, payload) = request {fromId, from} / open|update {partner, you, them, youReady, themReady} /
--           declined / closed / failed / done (0072_TradeUI.lua)
local A = {}

A.STYLES = { "Clear All Stages", "Farm Gems", "Infinite Wave", "Boss Rush & Raids First", "Story Clear Only" }
A.TRADE_MODES = { "Off", "Accept From Names", "Send To Player" }
A.TRADE_KINDS = { "Eggs", "Pets", "Gear", "Characters" }
A.RARITIES = { "Rare", "Epic", "Legendary", "Mythic" }

-- Settings Kaitun holds while it runs. They are saved first and put back when it stops.
-- Left out on purpose: anything that sells, fuses, dismantles or rerolls (gear sell, pet sell, pet fuse, crest roll).
A.KAITUN = {
	autoBattle = true, autoFarm = true, autoInfinite = false, keepStory = true, resultOn = false,
	rushResultOn = false, elemResultOn = false,
	autoContinue = true, autoTryAgain = true, powerPick = true,
	claimOn = true, claimDaily = true, claimMissions = true, claimMilestones = true, claimOffline = true, claimGroup = true,
	hatchEggs = true, keepSkip = true, keepHide = true, freeSummon = true,
	gearUpgrade = true, autoLevel = true, awakenOn = true,
	autoBestTeam = true, autoBestPet = true,
	tavernOn = true, tavernSend = true, tavernReroll = true, ramenOn = true, bagsOn = true, guildOn = true,
	secretOn = true, worldBossOn = true,
}
A.KAITUN_MODES = { rushAutoStart = true, raidAutoStart = true, elemAutoStart = true }

local function copy(value)
	return type(value) == "table" and table.clone(value) or value
end

---------------------------------------------------------------- pure plans
-- Next story stage for Kaitun.
-- "Clear All Stages" / "Story Clear Only": first open, uncleared stage, easiest difficulty first; once all open stages are cleared, farms gems.
-- "Farm Gems" / "Boss Rush & Raids First": furthest cleared stage on the hardest open difficulty (Story.Diffs[i].gems multiplier).
-- Returns stage, diffId, why.
function A.storyTarget(data, story, style)
	if type(data) ~= "table" or type(story) ~= "table" or type(story.Diffs) ~= "table" then
		return 1, 1, "no data"
	end
	local count = tonumber(story.Count) or 0
	local open = {}
	for index, diff in ipairs(story.Diffs) do
		local id = tonumber(diff.id) or index
		local ok, unlocked = true, id == 1
		if type(story.DiffUnlocked) == "function" then
			ok, unlocked = pcall(story.DiffUnlocked, data, id)
		end
		if ok and unlocked then
			table.insert(open, id)
		end
	end
	if #open == 0 then
		return 1, 1, "start"
	end
	local function prog(id)
		if type(story.Prog) == "function" then
			local ok, value = pcall(story.Prog, data, id)
			if ok and type(value) == "table" then
				return value
			end
		end
		return {}
	end
	local gemsOnly = style == "Farm Gems" or style == "Boss Rush & Raids First"
	if not gemsOnly then
		for _, id in open do
			local p = prog(id)
			local first = 1
			if type(story.First) == "function" then
				local ok, value = pcall(story.First, id)
				first = ok and tonumber(value) or 1
			end
			for stage = first, count do
				if (tonumber(p[stage]) or 0) <= 0 then
					local ok, unlocked = true, true
					if type(story.Unlocked) == "function" then
						ok, unlocked = pcall(story.Unlocked, p, stage)
					end
					if ok and unlocked then
						return stage, id, "clear"
					end
					break
				end
			end
		end
	end
	for i = #open, 1, -1 do
		local p = prog(open[i])
		for stage = count, 1, -1 do
			if (tonumber(p[stage]) or 0) > 0 then
				return stage, open[i], "gems"
			end
		end
	end
	return 1, open[1], gemsOnly and "start" or "clear"
end

---------------------------------------------------------------- power rules
-- Dump 0019_BossRushUI: the game colours "RECOMMENDED POWER x   YOURS y" green when x <= y, gold when 0.7x <= y, red below.
-- `pct` is the share of the recommended power the team must have (100 = the game's green).
function A.powerOk(power, rec, pct)
	local need = (tonumber(rec) or 0) * (tonumber(pct) or 100) / 100
	return (tonumber(power) or 0) >= need
end

function A.short(n)
	n = tonumber(n) or 0
	if n >= 1e6 then
		return ("%.1fM"):format(n / 1e6)
	elseif n >= 1e3 then
		return ("%.1fK"):format(n / 1e3)
	end
	return tostring(math.floor(n))
end

-- Raid: hardest difficulty whose recommended power (Raid.Diffs[i].rec, 0129_Raid.lua) the team reaches. nil = none.
function A.raidDiffFor(diffs, power, pct)
	local best = nil
	for index, diff in ipairs(type(diffs) == "table" and diffs or {}) do
		if A.powerOk(power, diff.rec, pct) then
			best = index
		end
	end
	return best
end

-- Which fight to run when the player is free. `due[kind]` is true when that mode may be tried now.
-- Order: Boss Rush and Elemental (cooldown / daily limited), then Raid, then Infinite Wave or Story stage.
-- `slice` is the rotation turn ("raid" / "farm" / nil) when Raid and a farm mode are both on: during the farm turn a Raid
-- waits, during the raid turn the farm waits, and a turn whose mode cannot start gives way to the other one.
function A.nextActivity(cfg, due, slice)
	local farm = cfg.autoInfinite and "infinite" or (cfg.autoFarm and "story" or nil)
	if cfg.rushAutoStart and cfg.rushId ~= "" and due.rush then
		return "rush"
	end
	if cfg.elemAutoStart and cfg.elemBoss ~= "" and due.elem then
		return "elem"
	end
	if cfg.raidAutoStart and cfg.raidBoss ~= "" and due.raid and (slice ~= "farm" or farm == nil) then
		return "raid"
	end
	return farm
end

-- Kaitun on: save what it changes, then set its values. Off: put the saved values back.
function A.kaitunApply(cfg, on, extra)
	local changes = {}
	if on then
		cfg.kaitunBackup = type(cfg.kaitunBackup) == "table" and cfg.kaitunBackup or {}
		local want = table.clone(A.KAITUN)
		for key, value in extra or {} do
			want[key] = value
		end
		for key, value in want do
			if cfg[key] ~= value then
				if cfg.kaitunBackup[key] == nil then
					cfg.kaitunBackup[key] = copy(cfg[key])
				end
				cfg[key] = copy(value)
				table.insert(changes, key)
			end
		end
	else
		for key, value in cfg.kaitunBackup or {} do
			cfg[key] = copy(value)
			table.insert(changes, key)
		end
		cfg.kaitunBackup = {}
	end
	table.sort(changes)
	return changes
end

-- the four "Send ..." switches as the kind list tradeGive reads
function A.kindsOf(cfg)
	local out = {}
	for key, kind in { tradeEggs = "Eggs", tradePets = "Pets", tradeGear = "Gear", tradeChars = "Characters" } do
		if cfg[key] then
			table.insert(out, kind)
		end
	end
	table.sort(out)
	return out
end

local function names(text)
	local out = {}
	for word in tostring(text or ""):gmatch("[^,%s]+") do
		out[word:lower()] = true
	end
	return out
end
A.names = names

-- Items to put in a trade from `data`, skipping what is already offered (`offered` = the trade's `you` table).
-- Never offers the worn pet, gear a fighter wears, a fighter in the team, or a sole +0 fighter copy (0072_TradeUI: owned >= 1).
function A.tradeGive(data, cfg, mods)
	local out = {}
	if type(data) ~= "table" then
		return out
	end
	local kinds = {}
	for _, kind in cfg.tradeKinds or {} do
		kinds[kind] = true
	end
	local offered = type(cfg.offered) == "table" and cfg.offered or {}
	local have = {}
	for _, id in offered.gear or {} do
		have["gear:" .. tostring(type(id) == "table" and id.id or id)] = true
	end
	for _, pet in offered.pets or {} do
		have["pet:" .. tostring(type(pet) == "table" and pet.id or pet)] = true
	end
	for _, key in offered.chars or {} do
		have["char:" .. tostring(key)] = true
	end
	local eggsOffered = {}
	for _, egg in offered.eggs or {} do
		if type(egg) == "table" and egg.k then
			eggsOffered[egg.k] = (eggsOffered[egg.k] or 0) + (tonumber(egg.n) or 0)
		end
	end
	local minRarity = table.find(A.RARITIES, cfg.tradeMinRarity) or 1
	local Defs, Meta, Pets = mods.Defs, mods.Meta, mods.Pets
	if kinds.Eggs and Pets and type(Pets.Stacks) == "table" and type(Pets.Eggs) == "function" then
		for _, stack in Pets.Stacks do
			if stack.bound then
				continue -- bound stacks never trade (TradeUI)
			end
			local ok, n = pcall(Pets.Eggs, data, stack.key)
			n = (ok and tonumber(n) or 0) - (eggsOffered[stack.key] or 0)
			if n > 0 then
				table.insert(out, { kind = "egg", key = stack.key, n = math.floor(n) })
			end
		end
	end
	if kinds.Pets then
		local ids = {}
		for id in type(data.petBag) == "table" and data.petBag or {} do
			if id ~= data.petId and not have["pet:" .. tostring(id)] then
				table.insert(ids, id)
			end
		end
		table.sort(ids, function(a, b) return tostring(a) < tostring(b) end)
		for _, id in ids do
			table.insert(out, { kind = "pet", key = id })
		end
	end
	if kinds.Gear then
		local ids = {}
		for id, gear in type(data.gear) == "table" and data.gear or {} do
			local worn = false
			if Meta and type(Meta.Wearer) == "function" then
				local ok, who = pcall(Meta.Wearer, data, id)
				worn = not ok or who ~= nil and who ~= false
			end
			local tradeable = true
			if Meta and type(Meta.GearTradeable) == "function" then
				local ok, yes = pcall(Meta.GearTradeable, gear)
				tradeable = ok and yes == true
			end
			if not worn and tradeable and not have["gear:" .. tostring(id)] then
				table.insert(ids, id)
			end
		end
		table.sort(ids, function(a, b) return tostring(a) < tostring(b) end)
		for _, id in ids do
			table.insert(out, { kind = "gear", key = id })
		end
	end
	if kinds.Characters and Defs and type(Defs.Chars) == "table" then
		local team = {}
		for _, id in type(data.team) == "table" and data.team or {} do
			team[id] = true
		end
		local ids = {}
		for id, n in type(data.owned) == "table" and data.owned or {} do
			local def = Defs.Chars[id]
			local tradeable = true
			if type(Defs.CharTradeable) == "function" then
				local ok, yes = pcall(Defs.CharTradeable, id)
				tradeable = ok and yes == true
			end
			local rank = 1
			if type(Defs.RarityOf) == "function" then
				local ok, rarity = pcall(Defs.RarityOf, id)
				rank = ok and type(rarity) == "table" and table.find(A.RARITIES, rarity.name) or 1
			end
			if def and (tonumber(n) or 0) >= 1 and tradeable and not team[id] and rank >= minRarity
				and not have["char:" .. tostring(id)] then
				table.insert(ids, id)
			end
		end
		table.sort(ids)
		for _, id in ids do
			table.insert(out, { kind = "char", key = id })
		end
	end
	return out
end

local function empty(side)
	if type(side) ~= "table" then
		return true
	end
	for _, list in side do
		if type(list) == "table" and #list > 0 then
			return false
		end
	end
	return true
end
A.empty = empty

---------------------------------------------------------------- runtime
function A.start(x)
	local cfg = x.cfg
	local self = {
		activity = "Idle", why = "-", lastBusy = -1e9, busyName = nil, storySince = nil, lastLeave = -1e9, lastStoryTry = -1e9,
		runningStage = nil, runningDiff = nil, switch = false, switchKind = nil,
		refused = {}, tried = {}, trade = { status = "Off", session = nil, nextAsk = 0, done = 0, accepted = 0, adds = 0 },
		slice = nil, sliceSince = 0, picks = {}, skipNote = {}, power = 0, powerAt = -1e9,
		refuseFor = { rush = 300, raid = 120, elem = 300 },
		revive = nil, reviveQuiet = -1e9, rushChoice = nil, windows = { rush = 0, revive = 0 },
	}

	local function say(kind, text, ok)
		x.note(kind, text, ok)
		self.lastEvent = kind .. ": " .. tostring(text)
		self.lastEventOk = ok == true
	end

	-- current fight from the game's own UI modules (nil = free / Infinite wave)
	function self.fighting()
		local m = x.ui
		local checks = {
			{ "story", m.StoryUI, "InStory" }, { "rush", m.BossRushUI, "InRush" }, { "raid", m.RaidUI, "InRaid" },
			{ "elem", m.ElemRushUI, "InFight" }, { "secret", m.SecretUI, "InFight" }, { "dungeon", m.DungeonUI, "InFight" },
			{ "guild", m.GuildUI, "InFight" }, { "arena", m.ArenaUI, "InArena" }, { "duel", m.DuelUI, "InDuel" },
			{ "speed run", m.SpeedUI, "InRun" },
		}
		for _, check in checks do
			local mod = check[2]
			if mod and type(mod[check[3]]) == "function" then
				local ok, yes = pcall(mod[check[3]])
				if ok and yes then
					return check[1]
				end
			end
		end
		return nil
	end

	local function settle()
		local delay = x.Story and tonumber(x.Story.AutoDelay) or nil
		return math.max(5, (delay or 3) + 3)
	end

	local function rushResting(data)
		if type(data) == "table" and x.BossRush and type(x.BossRush.RestLeft) == "function" then
			local ok, value = pcall(x.BossRush.RestLeft, data.rushClearAt, x.serverNow())
			return ok and (tonumber(value) or 0) > 0
		end
		return false
	end

	local function elemOpen(data, boss)
		if type(data) ~= "table" then
			return false
		end
		boss = boss or cfg.elemBoss
		if x.ElemRush and type(x.ElemRush.WinsLeft) == "function" then
			local ok, left = pcall(x.ElemRush.WinsLeft, data, boss, data.day)
			if ok and (tonumber(left) or 0) > 0 then
				return true
			end
		end
		if x.Pets and type(x.Pets.Eggs) == "function" then
			local ok, keys = pcall(x.Pets.Eggs, data, "ekey")
			if ok and (tonumber(keys) or 0) > 0 then
				return true
			end
		end
		return not (x.ElemRush and x.ElemRush.WinsLeft)
	end

	-- team power the way the game shows it (Meta.TeamPower(data)); 0 = unknown
	local function teamPower(data)
		local now = os.clock()
		if now - self.powerAt < 1 then
			return self.power
		end
		local value = 0
		if x.Meta and type(x.Meta.TeamPower) == "function" and type(data) == "table" then
			local ok, got = pcall(x.Meta.TeamPower, data)
			value = ok and tonumber(got) or 0
		end
		self.power, self.powerAt = value, now
		return value
	end
	self.teamPower = teamPower

	-- say why a mode is skipped, once per reason
	local function skip(kind, text)
		if self.skipNote[kind] ~= text then
			self.skipNote[kind] = text
			if text then
				say(kind, "skip: " .. text, false)
			end
		end
	end

	local function powerPicking()
		return cfg.powerPick ~= false
	end

	-- Boss Rush: the chosen rush when the team reaches its first beast's recommended power, else another rush that it does.
	local function pickRush(data)
		if cfg.rushId == "" then
			return nil
		end
		if not powerPicking() then
			return cfg.rushId
		end
		local power = teamPower(data)
		local rushes = x.BossRush and type(x.BossRush.Rushes) == "table" and x.BossRush.Rushes or {}
		local order, lowest = {}, nil
		for _, rush in ipairs(rushes) do
			if rush.id == cfg.rushId then
				table.insert(order, 1, rush)
			else
				table.insert(order, rush)
			end
		end
		if #order == 0 or power <= 0 then
			return cfg.rushId -- nothing to compare with: do what the player picked
		end
		for _, rush in ipairs(order) do
			local ok, rec = pcall(x.BossRush.RecPower, rush, 1)
			rec = ok and tonumber(rec) or 0
			if A.powerOk(power, rec, cfg.powerNeed) then
				skip("rush", nil)
				return rush.id
			end
			lowest = lowest and math.min(lowest, rec) or rec
		end
		skip("rush", ("team power %s, first beast needs %s"):format(A.short(power), A.short(lowest or 0)))
		return nil
	end

	-- Raid: hardest difficulty the team can take (powerPick), else the difficulty from the settings.
	local function pickRaid(data)
		if cfg.raidBoss == "" then
			return nil
		end
		local fixed = math.max(1, math.floor(tonumber(cfg.raidDiff) or 1))
		local diffs = x.RaidDefs and x.RaidDefs.Diffs
		local power = teamPower(data)
		if not powerPicking() or type(diffs) ~= "table" or #diffs == 0 or power <= 0 then
			return fixed
		end
		local pick = A.raidDiffFor(diffs, power, cfg.powerNeed)
		if not pick then
			skip("raid", ("team power %s, %s needs %s"):format(A.short(power), tostring(diffs[1].name or "easiest"), A.short(diffs[1].rec)))
			return nil
		end
		skip("raid", nil)
		return pick
	end

	-- Elemental: first boss (the chosen one first) whose weak element the whole elemental team has (ElemRush.TeamOk) and with wins or a key left.
	local function pickElem(data)
		if cfg.elemBoss == "" or type(data) ~= "table" or not x.ElemRush then
			return nil
		end
		local list, order = type(x.ElemRush.List) == "table" and x.ElemRush.List or {}, {}
		for _, key in ipairs(list) do
			if key == cfg.elemBoss then
				table.insert(order, 1, key)
			else
				table.insert(order, key)
			end
		end
		if #order == 0 then
			return cfg.elemBoss
		end
		local why = "no elemental boss fits the team"
		for _, key in ipairs(order) do
			local teamOk = true
			if type(x.ElemRush.TeamOk) == "function" and type(x.ElemRush.TeamOf) == "function" and x.Elements then
				local okTeam, team = pcall(x.ElemRush.TeamOf, data, key)
				if okTeam then
					local okCall, fits = pcall(x.ElemRush.TeamOk, data, key, x.Elements, team)
					teamOk = okCall and fits == true
				end
			end
			local boss = type(x.ElemRush.Bosses) == "table" and x.ElemRush.Bosses[key] or nil
			if not teamOk then
				why = ("team is not all %s"):format(tostring(boss and boss.weak or "the weak element"))
			elseif powerPicking() and teamPower(data) > 0 and not A.powerOk(teamPower(data), x.ElemRush.Rec, cfg.powerNeed) then
				why = ("team power %s, needs %s"):format(A.short(teamPower(data)), A.short(x.ElemRush.Rec))
			elseif not elemOpen(data, key) then
				why = "no wins or key left today"
			else
				skip("elem", nil)
				return key
			end
		end
		skip("elem", why)
		return nil
	end

	function self.due(data, now)
		local gap = math.max(10, tonumber(cfg.modeInterval) or 30)
		local function free(kind)
			return now - (self.tried[kind] or -1e9) >= gap and now - (self.refused[kind] or -1e9) >= (self.refuseFor[kind] or 90)
		end
		local picks = {}
		if cfg.rushAutoStart then
			picks.rush = pickRush(data)
		end
		if cfg.raidAutoStart then
			picks.raid = pickRaid(data)
		end
		if cfg.elemAutoStart then
			picks.elem = pickElem(data)
		end
		self.picks = picks
		return {
			rush = picks.rush ~= nil and free("rush") and not rushResting(data),
			raid = picks.raid ~= nil and free("raid"),
			elem = picks.elem ~= nil and free("elem"),
		}
	end

	local function leaveFight(fight, reason)
		local now = os.clock()
		self.lastLeave = now
		self.lastBusy = -1e9
		self.lastStoryTry = -1e9
		local data = x.data()
		local result, msg
		if fight == "story" then
			self.runningStage, self.runningDiff = nil, nil
			result, msg = x.invoke("Story", "leave")
			say("farm", ("leave story (%s): %s"):format(reason, tostring(msg)), result and result.ok)
		elseif fight == "rush" then
			-- "leave" is the result-screen button; in the middle of a beast the game only offers GIVE UP (0019_BossRushUI.lua:1693)
			result, msg = x.invoke("Rush", "leave")
			if not (result and result.ok) then
				result, msg = x.invoke("Rush", "giveup")
			end
			say("rush", ("leave rush (%s): %s"):format(reason, tostring(msg)), result and result.ok)
		elseif fight == "raid" then
			if type(data) == "table" and data.raidAuto == true and not cfg.keepRaid and type(x.sendSetting) == "function" then
				x.sendSetting("raidAuto", false)
			end
			result, msg = x.invoke("Raid", "leave")
			if not (result and result.ok) then
				result, msg = x.invoke("Raid", "back")
			end
			say("raid", ("leave raid (%s): %s"):format(reason, tostring(msg)), result and result.ok)
		elseif fight == "elem" then
			result, msg = x.invoke("Elem", "leave")
			if not (result and result.ok) then
				result, msg = x.invoke("Elem", "giveup") -- in-fight button, 0025_ElemRushUI.lua:1019
			end
			say("elem", ("leave elem (%s): %s"):format(reason, tostring(msg)), result and result.ok)
		end
		return result ~= nil and result.ok == true
	end

	local function startMode(kind)
		self.tried[kind] = os.clock()
		self.switch = false
		if self.switchKind == kind then
			self.switchKind = nil
		end
		local result, msg
		if kind == "rush" then
			result, msg = x.invoke("Rush", "start", self.picks.rush or cfg.rushId)
		elseif kind == "raid" then
			-- hardest picked difficulty first; when the server refuses it (not unlocked) step down to an easier one
			local made, madeMsg
			for diff = self.picks.raid or math.max(1, math.floor(tonumber(cfg.raidDiff) or 1)), 1, -1 do
				made, madeMsg = x.invoke("Raid", "create", diff, cfg.raidBoss)
				if made and made.ok then
					break
				end
				if made == nil then
					break
				end
			end
			if made and made.ok then
				result, msg = x.invoke("Raid", "start")
			else
				result, msg = made, "create: " .. tostring(madeMsg)
			end
		else
			result, msg = x.invoke("Elem", "start", self.picks.elem or cfg.elemBoss)
		end
		local ok = result ~= nil and result.ok == true
		if not ok then
			self.refused[kind] = os.clock()
		end
		say(kind, "start: " .. tostring(msg), ok)
		return ok
	end

	local function infiniteLabel()
		if cfg.keepWaveReset then
			return ("infinite wave (reset W%d)"):format(math.floor(tonumber(cfg.waveResetAt) or 50))
		end
		return "infinite wave"
	end

	-- Kaitun: pick the story stage (or Infinite Wave when Play Style is "Infinite Wave")
	function self.kaitunTarget(data)
		if cfg.kaitunStyle == "Infinite Wave" then
			self.why = infiniteLabel()
			return 0, 1, "infinite"
		end
		local stage, diff, why = A.storyTarget(data, x.Story, cfg.kaitunStyle)
		local diffName = x.Story and x.Story.Diffs and x.Story.Diffs[diff] and tostring(x.Story.Diffs[diff].name) or cfg.farmDiff
		local retarget = false
		if cfg.farmStage ~= stage then
			x.assign("farmStage", stage)
			x.setControl("farmStage", tostring(stage))
			if why == "gems" or (self.runningStage and stage < self.runningStage) then
				retarget = true
			end
		end
		if diffName ~= cfg.farmDiff then
			x.assign("farmDiff", diffName)
			x.setControl("farmDiff", diffName)
			if self.runningDiff and self.runningDiff ~= diffName then
				retarget = true
			end
		end
		local mode = why == "gems" and "Repeat" or "On"
		if cfg.storyMode ~= mode then
			x.assign("storyMode", mode)
			x.setControl("storyMode", mode)
		end
		if retarget then
			self.switch = true
			self.switchKind = "story"
		end
		self.why = ("%s %d %s"):format(why == "gems" and "farm gems" or why == "clear" and "clear" or "start", stage, diffName)
		return stage, diff, why
	end

	function self.requestSwitch(kind)
		self.switch = true
		self.switchKind = kind
		self.lastStoryTry = -1e9
		self.lastBusy = -1e9
		if kind == "rush" or kind == "raid" or kind == "elem" then
			self.tried[kind] = nil
			self.refused[kind] = nil
		elseif kind == nil then
			table.clear(self.tried)
			table.clear(self.refused)
		end
	end

	function self.kaitunOn()
		return cfg.kaitun == true and x.premium()
	end

	function self.active()
		return cfg.autoFarm or cfg.autoInfinite or cfg.rushAutoStart or cfg.raidAutoStart or cfg.elemAutoStart or self.kaitunOn()
	end

	-- Rotation between Raid (repeats for ever) and the farm (Story stage / Infinite Wave). Only when both are on and
	-- `rotateMin` > 0: each gets `rotateMin` minutes in turn (Kaitun "Boss Rush & Raids First": raid gets twice as long).
	function self.sliceNow(now, fight)
		local rotate = (tonumber(cfg.rotateMin) or 0) * 60
		local farm = cfg.autoFarm or cfg.autoInfinite
		if rotate <= 0 or not farm or not (cfg.raidAutoStart and cfg.raidBoss ~= "") then
			self.slice = nil
			return nil
		end
		if not self.slice then
			self.slice = fight == "raid" and "raid" or "farm"
			self.sliceSince = now
		end
		local raidLen = rotate * ((self.kaitunOn() and cfg.kaitunStyle == "Boss Rush & Raids First") and 2 or 1)
		local len = self.slice == "raid" and raidLen or rotate
		if now - self.sliceSince >= len then
			self.slice = self.slice == "raid" and "farm" or "raid"
			self.sliceSince = now
			say("farm", "rotation: " .. self.slice .. " turn", true)
		end
		return self.slice
	end

	---------------------------------------------------------- windows (real time)
	local function userId()
		return tonumber(x.userId)
	end

	-- "Your team fell": TRY AGAIN = Revive("again"); GIVE UP = Revive("giveup") (0061_ReviveUI.lua). R$ REVIVE is never pressed.
	local function reviveAgain(payload)
		local st = self.revive
		local tries = type(payload) == "table" and tonumber(payload.tries) or nil
		local raid = type(payload) == "table" and payload.raid == true
		if raid and type(payload) == "table" and payload.leader ~= nil and userId() and payload.leader ~= userId() then
			return nil -- only the party leader may restart a raid
		end
		if tries ~= nil and tries <= 0 then
			if not raid then
				local result, msg = x.invoke("Revive", "giveup")
				say("revive", "no tries left, give up: " .. tostring(msg), result and result.ok)
				self.windows.revive += 1
			end
			self.revive = nil
			self.reviveQuiet = os.clock() + 3
			return "giveup"
		end
		local result, msg = x.invoke("Revive", "again")
		self.windows.revive += 1
		say("revive", "try again: " .. tostring(msg), result and result.ok)
		if result and result.ok then
			self.revive = nil
			self.reviveQuiet = os.clock() + 3
			return "again"
		end
		-- "NO ATTEMPTS LEFT" (0061_ReviveUI.lua:112) is final: leave through GIVE UP instead of waiting out the timer
		local lower = tostring(msg):lower()
		if result and not raid and (lower:find("attempt") or lower:find("no tries")) then
			local gave, giveMsg = x.invoke("Revive", "giveup")
			say("revive", "give up: " .. tostring(giveMsg), gave and gave.ok)
			self.revive = nil
			self.reviveQuiet = os.clock() + 3
			return "giveup"
		end
		return "failed"
	end

	-- Battle events that open a game window. Returns true when the window was answered here.
	function self.onWindow(name, payload)
		local now = os.clock()
		if name == "rushwin" then
			if cfg.autoContinue ~= true then
				return false
			end
			local rec = type(payload) == "table" and tonumber(payload.rec) or nil
			local power = teamPower(x.data())
			local go = rec == nil or power <= 0 or A.powerOk(power, rec, cfg.rushContinuePct)
			local op = go and "continue" or "quit"
			local result, msg = x.invoke("Rush", op)
			self.windows.rush += 1
			self.rushChoice = (result == nil or (go and not result.ok)) and { op = op, at = now, tries = 1 } or nil
			say("rush", ("%s beast %s (next needs %s, team %s): %s"):format(
				op, tostring(type(payload) == "table" and payload.idx or "?"), A.short(rec), A.short(power), tostring(msg)), result and result.ok)
			return true
		elseif name == "revive" then
			if type(payload) ~= "table" then
				return false
			end
			if payload.op == "offer" then
				if cfg.autoTryAgain ~= true then
					return false
				end
				self.revive = { open = true, since = now, last = now, tries = 1 }
				reviveAgain(payload)
				return true
			elseif payload.op == "done" or payload.op == "close" then
				self.revive = nil
				self.rushChoice = nil
			end
		end
		return false
	end

	-- Every 0.5 s: windows the events did not settle (script started while the window was open, a call that got no answer).
	function self.watch()
		local now = os.clock()
		local ui = x.ui and x.ui.ReviveUI
		local open = false
		if ui and type(ui.IsOpen) == "function" then
			local ok, yes = pcall(ui.IsOpen)
			open = ok and yes == true
		end
		if open and cfg.autoTryAgain == true and now >= self.reviveQuiet then
			local st = self.revive
			if not st then
				st = { open = true, since = now, last = -1e9, tries = 0 }
				self.revive = st
			end
			if st.tries < 4 and now - st.last >= 1.5 and now - st.since >= 0.3 then
				st.last = now
				st.tries += 1
				reviveAgain(nil)
			end
		elseif not open then
			self.revive = nil
		end
		local choice = self.rushChoice
		if choice and cfg.autoContinue == true then
			local rush = x.ui and x.ui.BossRushUI
			local inRush = true
			if rush and type(rush.InRush) == "function" then
				local ok, yes = pcall(rush.InRush)
				inRush = ok and yes == true
			end
			if not inRush or choice.tries >= 3 then
				self.rushChoice = nil
			elseif now - choice.at >= 1.5 then
				choice.at = now
				choice.tries += 1
				local result, msg = x.invoke("Rush", choice.op)
				say("rush", choice.op .. " again: " .. tostring(msg), result and result.ok)
				if result and (result.ok or choice.op == "quit") then
					self.rushChoice = nil
				end
			end
		end
	end

	-- End-of-fight hook from Battle.OnClientEvent (storyend, rushend, raidend, erushend).
	function self.onBattleEnd(event, payload)
		if not self.active() then
			return nil
		end
		local data = x.data()
		local now = os.clock()
		local due = type(data) == "table" and self.due(data, now) or {}
		if event == "raidend" then
			if type(payload) == "table" and payload.result ~= "win" and self.kaitunOn() then
				self.refused.raid = now
			end
			-- the server repeats the raid by itself (autoIn); let it only while Raid is what we want to run next
			local autoContinuing = type(payload) == "table" and tonumber(payload.autoIn) ~= nil and cfg.raidAutoStart
				and not due.rush and not due.elem and self.sliceNow(now, "raid") ~= "farm"
			if not autoContinuing then
				self.lastBusy = -1e9
				local result, msg = x.invoke("Raid", "back")
				say("raid", "result back: " .. tostring(msg), result and result.ok)
				return "back"
			end
		elseif event == "rushend" then
			if type(payload) == "table" and payload.result == "lose" and self.kaitunOn() then
				self.refused.rush = now
			end
			if not cfg.rushResultOn then
				self.lastBusy = -1e9
				local result, msg = x.invoke("Rush", "leave")
				say("rush", "result leave: " .. tostring(msg), result and result.ok)
				return "leave"
			end
		elseif event == "erushend" then
			if type(payload) == "table" and payload.result ~= "win" and self.kaitunOn() then
				self.refused.elem = now
			end
			if not cfg.elemResultOn then
				self.lastBusy = -1e9
				local result, msg = x.invoke("Elem", "leave")
				say("elem", "result leave: " .. tostring(msg), result and result.ok)
				return "leave"
			end
		elseif event == "storyend" then
			self.runningStage = nil
			if not cfg.resultOn then
				local want = A.nextActivity(cfg, due, self.sliceNow(now, "story"))
				if want and want ~= "story" then
					self.lastBusy = -1e9
					local result, msg = x.invoke("Story", "leave")
					say("farm", ("leave story for %s: %s"):format(want, tostring(msg)), result and result.ok)
					return "leave"
				end
				local serverAuto = type(data) == "table" and (data.storyAuto == true or data.storyAuto == "repeat")
				if cfg.autoFarm and (not serverAuto or (not self.kaitunOn() and not cfg.keepStory) or self.switch) then
					self.switch = false
					self.lastBusy = -1e9
					self.lastStoryTry = now
					if x.startStage() then
						self.runningStage = tonumber(cfg.farmStage)
						self.runningDiff = tostring(cfg.farmDiff)
					end
					return "start"
				end
			end
		end
		return nil
	end

	-- one tick of the scheduler (every second)
	function self.step()
		local data = x.data()
		local now = os.clock()
		local fight = self.fighting()
		if fight then
			self.lastBusy = now
			self.busyName = fight
			self.activity = fight
			if fight == "story" then
				self.storySince = self.storySince or now
			else
				self.storySince = nil
			end
		else
			self.storySince = nil
			if cfg.autoInfinite or (self.kaitunOn() and cfg.kaitunStyle == "Infinite Wave") then
				self.activity = "infinite"
			else
				self.activity = now - self.lastBusy < settle() and "Waiting" or "Idle"
			end
		end
		if type(data) ~= "table" then
			return
		end
		if self.kaitunOn() then
			self.kaitunTarget(data)
		elseif cfg.autoInfinite then
			self.why = infiniteLabel()
		else
			self.why = cfg.autoFarm and ("stage %s %s"):format(tostring(cfg.farmStage), tostring(cfg.farmDiff)) or "-"
		end
		local due = self.due(data, now)
		if cfg.rushAutoStart and rushResting(data) then
			local ok, left = pcall(x.BossRush.RestLeft, data.rushClearAt, x.serverNow())
			x.note("rush", ("resting %ds"):format(math.ceil(ok and tonumber(left) or 0)))
		end
		local slice = self.sliceNow(now, fight)
		local want = A.nextActivity(cfg, due, slice)

		-- Leave a mode that the user switched off (or switched boss in) when another farm activity is wanted
		if fight == "rush" or fight == "raid" or fight == "elem" then
			local keepThis = (fight == "rush" and cfg.rushAutoStart)
				or (fight == "raid" and cfg.raidAutoStart)
				or (fight == "elem" and cfg.elemAutoStart)
			if (not keepThis and (self.switch or want ~= nil)) or (self.switch and self.switchKind == fight) then
				self.switch = false
				self.switchKind = nil
				leaveFight(fight, tostring(want or "switch"))
				return
			end
		end

		-- A running Raid repeats by itself for ever. A Boss Rush / Elemental that became due, or the farm turn of the
		-- rotation, takes the floor. (`due.raid` only throttles starts, so the raid being fought counts as wanted.)
		if fight == "raid" and cfg.raidAutoStart then
			local keep = table.clone(due)
			keep.raid = true
			local after = A.nextActivity(cfg, keep, slice)
			if after ~= nil and after ~= "raid" then
				self.switch = false
				self.switchKind = nil
				leaveFight("raid", after)
				return
			end
		end

		-- Infinite Wave wanted while inside a Story run: leave Story immediately to return to Infinite Wave
		if fight == "story" and want == "infinite" then
			self.switch = false
			self.switchKind = nil
			leaveFight("story", "infinite")
			return
		end

		-- Player/Kaitun picked another stage or turned on another mode while a story run is on: leave immediately
		if fight == "story" and self.switch and (cfg.autoFarm or want ~= nil) then
			self.switch = false
			self.switchKind = nil
			leaveFight("story", tostring(want or "picked stage"))
			return
		end

		-- A mode that is due pulls the player out of a story run (immediately when just requested, else after 15 s in story)
		if fight == "story" and want and want ~= "story" and want ~= "infinite" then
			local urgent = self.switchKind == want or cfg.kaitunStyle == "Boss Rush & Raids First" or slice == want
			if urgent or (self.storySince and now - self.storySince >= 15 and now - self.lastLeave >= 60) then
				self.switchKind = nil
				leaveFight("story", want)
				return
			end
		end

		if fight or not want then
			return
		end
		if want == "infinite" then
			-- When free (`fight == nil`), the game already runs Infinite Wave automatically
			self.switch = false
			self.switchKind = nil
			self.activity = "infinite"
			return
		end
		if now - self.lastBusy < settle() then
			return
		end
		if want == "story" then
			if now - self.lastStoryTry < 6 then
				return
			end
			self.lastStoryTry = now
			self.switch = false
			self.switchKind = nil
			if x.startStage() then
				self.runningStage = tonumber(cfg.farmStage)
				self.runningDiff = tostring(cfg.farmDiff)
			end
		else
			startMode(want)
		end
	end

	---------------------------------------------------------- trade
	local trade = self.trade
	local function tradeCall(...)
		local result, msg = x.invoke("Trade", ...)
		return result, msg
	end

	function self.onTrade(event, payload)
		if event == "request" and type(payload) == "table" then
			local allow = names(cfg.tradeFrom)
			local sender = tostring(payload.from or ""):lower()
			if cfg.tradeMode == "Accept From Names" and (allow[sender] or allow["*"]) then
				local result, msg = tradeCall("yes", payload.fromId)
				trade.status = ("accepted %s: %s"):format(tostring(payload.from), tostring(msg))
				say("trade", trade.status, result and result.ok)
				if result and result.ok then
					trade.accepted += 1
				end
			else
				trade.status = "request from " .. tostring(payload.from) .. " left to you"
			end
		elseif (event == "open" or event == "update") and type(payload) == "table" then
			trade.session = payload
			trade.status = "trading with " .. tostring(payload.partner)
			if cfg.tradeMode == "Accept From Names" and empty(payload.you) and not empty(payload.them) and payload.themReady and not payload.youReady then
				local result, msg = tradeCall("ready", true)
				trade.status = "ready (receiving only): " .. tostring(msg)
				say("trade", trade.status, result and result.ok)
			end
		elseif event == "done" then
			trade.session = nil
			trade.done += 1
			trade.status = "trade done"
			trade.nextAsk = os.clock() + 10
			say("trade", "trade completed", true)
		elseif event == "closed" or event == "failed" or event == "declined" then
			trade.session = nil
			trade.status = event .. ": " .. tostring(type(payload) == "table" and (payload.msg or payload.by) or "-")
			trade.nextAsk = os.clock() + 20
		end
	end

	function self.tradeStep()
		if cfg.tradeMode ~= "Send To Player" then
			return
		end
		local data = x.data()
		local target = tostring(cfg.tradeTo or ""):lower()
		if target == "" or type(data) ~= "table" then
			trade.status = "no target name"
			return
		end
		local session = trade.session
		if not session then
			local now = os.clock()
			local give = A.tradeGive(data, { tradeKinds = A.kindsOf(cfg), tradeMinRarity = cfg.tradeMinRarity }, x)
			if #give == 0 then
				trade.status = "nothing left to send"
				return
			end
			if now < trade.nextAsk then
				return
			end
			trade.nextAsk = now + 20
			local list = tradeCall("players")
			local found = nil
			for _, p in list and list.ok and list.list or {} do
				if tostring(p.name or ""):lower() == target or tostring(p.display or ""):lower() == target then
					found = p
				end
			end
			if not found then
				trade.status = cfg.tradeTo .. " is not in this server"
				return
			end
			local result, msg = tradeCall("ask", found.id)
			trade.status = "asked " .. tostring(found.name) .. ": " .. tostring(msg)
			say("trade", trade.status, result and result.ok)
			return
		end
		if session.youReady then
			return
		end
		local give = A.tradeGive(data, { tradeKinds = A.kindsOf(cfg), tradeMinRarity = cfg.tradeMinRarity, offered = session.you }, x)
		local added = 0
		for _, item in give do
			if added >= 4 then
				return
			end
			local result
			if item.kind == "egg" then
				result = tradeCall("add", "egg", item.key, item.n)
			else
				result = tradeCall("add", item.kind, item.key)
			end
			if not (result and result.ok) then
				break
			end
			added += 1
			trade.adds += 1
		end
		if added == 0 and not empty(session.you) then
			local result, msg = tradeCall("ready", true)
			trade.status = "ready: " .. tostring(msg)
			say("trade", trade.status, result and result.ok)
		end
	end

	return self
end

return A

end)()
Core.Live = (function()
-- live.luau | Luau (executor) | Anime Pixel Legends | Null Core LIVE dashboard + draggable square float icon + Play Config
-- Thread-identity safe: every call into game ModuleScripts runs inside a disposable coroutine (`L.callGame`) and restores
-- executor thread identity (`L.restoreIdentity`), and all UI slots are pre-allocated at mount time (zero runtime Instance.new
-- or Destroy during updates), preventing `lacking capability Plugin` on Android executors (Delta/Codex/Fiu).
local L = {}

local BG_DIM = Color3.fromRGB(6, 7, 11)
local CARD = Color3.fromRGB(18, 19, 25)
local CARD2 = Color3.fromRGB(24, 26, 34)
local SLOT = Color3.fromRGB(12, 13, 18)
local EDGE = Color3.fromRGB(56, 58, 72)
local TEXT = Color3.fromRGB(244, 245, 250)
local SUBTEXT = Color3.fromRGB(174, 178, 194)
local DIM = Color3.fromRGB(142, 146, 162)
local MUTED = Color3.fromRGB(102, 106, 122)
local ACCENT = Color3.fromRGB(150, 95, 255)
local CYAN = Color3.fromRGB(92, 204, 255)
local GOOD = Color3.fromRGB(82, 224, 132)
local BAD = Color3.fromRGB(242, 92, 96)
local GOLD = Color3.fromRGB(246, 190, 56)
local BAR_FILL = Color3.fromRGB(228, 232, 242)
local BLACK = Color3.fromRGB(0, 0, 0)

local WIDTH = 920
local HEIGHT = 524

L.RARITY_ORDER = { "Mythic", "Legendary", "Epic", "Rare" }
L.RARITY_COLOR = {
	Mythic = Color3.fromRGB(242, 78, 128),
	Legendary = Color3.fromRGB(245, 185, 45),
	Epic = Color3.fromRGB(165, 105, 252),
	Rare = Color3.fromRGB(72, 154, 252),
}

local BAG_COLORS = {
	scrolls = Color3.fromRGB(92, 224, 146),
	frags = Color3.fromRGB(102, 198, 255),
	pets = Color3.fromRGB(242, 244, 248),
	gear = Color3.fromRGB(92, 224, 146),
	eggs = Color3.fromRGB(242, 244, 248),
	keys = Color3.fromRGB(242, 244, 248),
	bags = Color3.fromRGB(246, 194, 72),
	medals = Color3.fromRGB(246, 194, 72),
}

local LOG_KIND_COLOR = {
	Gems = Color3.fromRGB(106, 202, 255),
	Ore = Color3.fromRGB(246, 192, 66),
	["Crest Tokens"] = Color3.fromRGB(186, 130, 255),
	Scrolls = Color3.fromRGB(92, 224, 142),
	Frags = Color3.fromRGB(120, 210, 255),
}

---------------------------------------------------------------- thread-identity isolation
local setIdentity = rawget(_G or {}, "setthreadidentity") or setthreadidentity or setidentity or setthreadcontext
local getIdentity = rawget(_G or {}, "getthreadidentity") or getthreadidentity or getidentity or getthreadcontext
local ownIdentity = nil
if type(getIdentity) == "function" then
	local ok, v = pcall(getIdentity)
	if ok and type(v) == "number" then
		ownIdentity = v
	end
end

function L.restoreIdentity()
	if ownIdentity and type(setIdentity) == "function" then
		pcall(setIdentity, ownIdentity)
	end
end

-- Executes a game ModuleScript closure inside a disposable coroutine so any thread-identity downgrade stays trapped there.
function L.callGame(fn, ...)
	if type(fn) ~= "function" then
		return false, nil
	end
	local packed
	local co = coroutine.create(function(...)
		packed = table.pack(pcall(fn, ...))
	end)
	local resumed = coroutine.resume(co, ...)
	L.restoreIdentity()
	if resumed and packed and packed[1] then
		return true, table.unpack(packed, 2, packed.n)
	end
	return false, nil
end

---------------------------------------------------------------- pure helpers (checked by tests/spec.luau)
function L.hasChar(owned, id)
	if type(owned) ~= "table" or id == nil then
		return false
	end
	local v = owned[id]
	return v ~= nil and v ~= false
end

function L.gradeOf(owned, id)
	if not L.hasChar(owned, id) then
		return 0
	end
	local v = owned[id]
	if v == true then
		return 0
	end
	return math.max(0, math.floor(tonumber(v) or 0))
end

local function sum(t)
	local n = 0
	if type(t) == "table" then
		for _, v in t do
			n += tonumber(v) or (type(v) == "table" and 1 or 0)
		end
	end
	return n
end

local function count(t)
	local n = 0
	if type(t) == "table" then
		for _ in t do
			n += 1
		end
	end
	return n
end

-- Flat snapshot of live game stats; also the base for delta tracking and Live log.
function L.snapshot(data, mods)
	mods = mods or {}
	local s = {
		gems = 0, ore = 0, tokens = 0, best = 0, level = 0, power = 0, friendPct = 0,
		owned = 0, total = 0, scrolls = 0, frags = 0, pets = 0, gear = 0, eggs = 0, keys = 0, bags = 0, medals = 0,
		rarity = {},
	}
	if type(data) ~= "table" then
		return s
	end
	s.gems = (tonumber(data.gems) or 0) + (tonumber(data.paidGems) or 0)
	s.ore = tonumber(data.ore) or 0
	s.tokens = tonumber(data.crestTokens) or 0
	s.best = tonumber(data.best) or 0
	s.level = tonumber(data.level) or 0
	s.scrolls = sum(data.scrolls)
	s.frags = sum(data.frags)
	s.medals = sum(data.medals)
	s.pets = count(data.petBag)
	s.gear = count(data.gear)
	local Defs, Meta, Pets = mods.Defs, mods.Meta, mods.Pets
	if Meta and type(Meta.TeamPower) == "function" then
		local ok, power = L.callGame(Meta.TeamPower, data)
		s.power = ok and tonumber(power) or 0
	end
	if Defs and type(Defs.FriendRate) == "function" then
		local friends = (type(Defs.SessionFriends) == "table" and Defs.SessionFriends[data]) or tonumber(data.friends) or 0
		local ok, rate = L.callGame(Defs.FriendRate, friends)
		if ok and tonumber(rate) then
			s.friendPct = math.floor(tonumber(rate) * 100 + 0.5)
		end
	end
	if Pets and type(Pets.Eggs) == "function" then
		for _, stack in type(Pets.Stacks) == "table" and Pets.Stacks or {} do
			local ok, n = L.callGame(Pets.Eggs, data, stack.key)
			n = ok and tonumber(n) or 0
			if stack.key == "ekey" then
				s.keys += n
			elseif stack.key == "lootbag" or stack.key == "wbbag" then
				s.bags += n
			elseif stack.key ~= "mtoken" then
				s.eggs += n
			end
		end
	end
	local owned = type(data.owned) == "table" and data.owned or {}
	local keys = Defs and (type(Defs.IndexKeys) == "table" and Defs.IndexKeys or type(Defs.CharKeys) == "table" and Defs.CharKeys) or nil
	if keys then
		s.total = #keys
		for _, id in keys do
			if L.hasChar(owned, id) then
				s.owned += 1
			end
		end
	else
		for id in owned do
			if L.hasChar(owned, id) then
				s.owned += 1
			end
		end
	end
	for id in owned do
		if L.hasChar(owned, id) and Defs and type(Defs.RarityOf) == "function" then
			local ok, rarity = L.callGame(Defs.RarityOf, id)
			local name = ok and type(rarity) == "table" and tostring(rarity.name) or nil
			if name then
				s.rarity[name] = (s.rarity[name] or 0) + 1
			end
		end
	end
	return s
end

L.LOG_FIELDS = {
	{ "gems", "Gems" }, { "ore", "Ore" }, { "tokens", "Crest Tokens" }, { "scrolls", "Scrolls" }, { "frags", "Frags" },
	{ "eggs", "Pet Eggs" }, { "keys", "Elem Keys" }, { "bags", "Loot Bags" }, { "medals", "Medals" },
	{ "pets", "Pets" }, { "gear", "Gear" }, { "owned", "Characters" },
}

-- Lines for what changed between two snapshots ("+1150 Gems", "Best wave 103", "Level 58").
function L.gains(old, new)
	local out = {}
	if not old or not new then
		return out
	end
	for _, field in L.LOG_FIELDS do
		local d = (new[field[1]] or 0) - (old[field[1]] or 0)
		if d ~= 0 then
			table.insert(out, {
				text = ("%s%d %s"):format(d > 0 and "+" or "", d, field[2]),
				good = d > 0,
				kind = field[2],
			})
		end
	end
	if new.best > old.best then
		table.insert(out, { text = "Best wave " .. new.best, good = true, kind = "Wave" })
	end
	if new.level > old.level then
		table.insert(out, { text = "Level " .. new.level, good = true, kind = "Level" })
	end
	return out
end

function L.short(n)
	n = tonumber(n) or 0
	local a = math.abs(n)
	if a >= 1e9 then
		return ("%.1fB"):format(n / 1e9)
	elseif a >= 1e6 then
		return ("%.1fM"):format(n / 1e6)
	elseif a >= 1e4 then
		return ("%.1fK"):format(n / 1e3)
	end
	return tostring(math.floor(n))
end

function L.comma(n)
	n = math.floor((tonumber(n) or 0) + 0.5)
	local sign = n < 0 and "-" or ""
	local s = tostring(math.abs(n))
	while true do
		local nextS, k = s:gsub("^(%d+)(%d%d%d)", "%1,%2")
		s = nextS
		if k == 0 then
			break
		end
	end
	return sign .. s
end

function L.clock(seconds)
	seconds = math.max(0, math.floor(tonumber(seconds) or 0))
	return ("%02d:%02d:%02d"):format(seconds // 3600, seconds % 3600 // 60, seconds % 60)
end

-- Up to 4 chase Mythics: featured units of live banners first, then remaining Mythics from Defs.IndexKeys / Defs.CharKeys / Defs.Chars.
function L.wanted(data, Defs, now)
	local out, seen = {}, {}
	if not Defs then
		return out
	end
	local owned = type(data) == "table" and type(data.owned) == "table" and data.owned or {}
	local function add(id, bannerName)
		if id and not seen[id] and #out < 4 then
			seen[id] = true
			local has = L.hasChar(owned, id)
			table.insert(out, {
				id = id,
				owned = has,
				grade = L.gradeOf(owned, id),
				banner = tostring(bannerName or "Mythic"),
			})
		end
	end
	for _, banner in type(Defs.Banners) == "table" and Defs.Banners or {} do
		local live = true
		if type(Defs.BannerLive) == "function" then
			local ok, yes = L.callGame(Defs.BannerLive, banner, now)
			live = ok and yes == true
		end
		if live then
			for _, id in type(banner.featured) == "table" and banner.featured or {} do
				add(id, banner.name or banner.id)
			end
		end
	end
	if #out < 4 and type(Defs.Chars) == "table" then
		local order = type(Defs.IndexKeys) == "table" and Defs.IndexKeys or type(Defs.CharKeys) == "table" and Defs.CharKeys or nil
		if order then
			for _, id in order do
				local def = Defs.Chars[id]
				if type(def) == "table" and tonumber(def.rarity) == 4 then
					add(id, "Mythic")
				end
			end
		else
			local ids = {}
			for id, def in Defs.Chars do
				if type(def) == "table" and tonumber(def.rarity) == 4 then
					table.insert(ids, id)
				end
			end
			table.sort(ids, function(a, b) return tostring(a) < tostring(b) end)
			for _, id in ids do
				add(id, "Mythic")
			end
		end
	end
	return out
end

---------------------------------------------------------------- UI builders
local function make(class, props, parent)
	local inst = Instance.new(class)
	for key, value in props do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end

local function corner(parent, r)
	make("UICorner", { CornerRadius = UDim.new(0, r or 10) }, parent)
end

local function stroke(parent, color, thickness, transparency)
	return make("UIStroke", {
		Thickness = thickness or 1,
		Color = color or EDGE,
		Transparency = transparency or 0.3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function addSoftGradient(parent)
	pcall(function()
		make("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(210, 212, 224)),
		}, parent)
	end)
end

local function text(parent, props)
	local base = {
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextColor3 = TEXT, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "", ZIndex = 4,
	}
	for key, value in props do
		base[key] = value
	end
	return make("TextLabel", base, parent)
end

local function panel(parent, props, radius, borderColor, borderAlpha)
	local base = { BackgroundColor3 = CARD, BackgroundTransparency = 0.08, BorderSizePixel = 0, ZIndex = 2 }
	for key, value in props do
		base[key] = value
	end
	local f = make("Frame", base, parent)
	corner(f, radius or 13)
	local st = stroke(f, borderColor or EDGE, 1, borderAlpha or 0.32)
	addSoftGradient(f)
	return f, st
end

local function picture(parent, props, image, rect, pixelated)
	local base = { BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ZIndex = 5, Image = image or "" }
	for key, value in props do
		base[key] = value
	end
	local img = make("ImageLabel", base, parent)
	if pixelated then
		pcall(function()
			img.ResampleMode = Enum.ResamplerMode.Pixelated
		end)
	end
	if rect then
		img.ImageRectOffset = Vector2.new(rect[1], rect[2])
		img.ImageRectSize = Vector2.new(rect[3], rect[4])
	end
	return img
end

local function applyRect(img, image, rect)
	img.Image = image or ""
	if rect then
		img.ImageRectOffset = Vector2.new(rect[1], rect[2])
		img.ImageRectSize = Vector2.new(rect[3], rect[4])
	else
		img.ImageRectOffset = Vector2.new(0, 0)
		img.ImageRectSize = Vector2.new(0, 0)
	end
end

local function sectionTitle(parent, label)
	local bar = make("Frame", {
		BackgroundColor3 = TEXT, BorderSizePixel = 0, Position = UDim2.fromOffset(14, 12), Size = UDim2.fromOffset(2, 13), ZIndex = 4,
	}, parent)
	corner(bar, 1)
	return text(parent, {
		Text = label, Font = Enum.Font.GothamBold, TextSize = 12, Position = UDim2.fromOffset(22, 10), Size = UDim2.new(1, -30, 0, 16),
	})
end

local ACTIVITY_LABEL = {
	story = "STORY STAGE", rush = "BOSS RUSH", raid = "RAID BOSS", elem = "ELEMENTAL RUSH",
	infinite = "INFINITE WAVE", secret = "SECRET BOSS", dungeon = "DUNGEON", guild = "GUILD BOSS",
	arena = "ARENA", duel = "DUEL", ["speed run"] = "SPEED RUN", Waiting = "PREPARING NEXT", Idle = "INFINITE WAVE",
}

local ACTIVITY_SHORT = {
	story = "STORY", rush = "RUSH", raid = "RAID", elem = "ELEMENTAL",
	infinite = "INFINITE", secret = "SECRET", guild = "GUILD", Waiting = "WAITING", Idle = "INFINITE",
}

function L.mount(x)
	L.restoreIdentity()
	local live = {
		shown = false, minimized = false, configOpen = false, dirty = true,
		log = {}, started = os.clock(), base = nil, last = nil, menuWasOpen = false,
	}

	local function safeIcon(name)
		if type(x.icon) ~= "function" then
			return nil, nil
		end
		local ok, img, rect = L.callGame(x.icon, name)
		if ok then
			return img, rect
		end
		return nil, nil
	end

	local function safeUnitArt(id, evo)
		if type(x.unitArt) ~= "function" then
			return nil, nil
		end
		local ok, img, rect = L.callGame(x.unitArt, id, evo)
		if ok then
			return img, rect
		end
		return nil, nil
	end

	local function safePetSlot(data)
		if type(x.petSlot) ~= "function" then
			return nil
		end
		local ok, info = L.callGame(x.petSlot, data)
		return ok and info or nil
	end

	local function safeServerNow()
		if type(x.serverNow) ~= "function" then
			return os.time()
		end
		local ok, v = L.callGame(x.serverNow)
		return (ok and tonumber(v)) or os.time()
	end

	local gui = make("ScreenGui", {
		Name = "NullCoreLive", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 1100, Enabled = false,
	}, nil)
	pcall(function()
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	end)
	-- Mount to gethui()/PlayerGui right at boot while on clean executor identity!
	pcall(function()
		gui.Parent = x.parent()
	end)
	live.gui = gui

	-- Full-screen translucent dark glass dim backdrop (matches IMG_5580 clean edge-free look over the live battle)
	local backdrop = make("Frame", {
		Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = BG_DIM, BackgroundTransparency = 0.22,
		BorderSizePixel = 0, Active = true, ZIndex = 1,
	}, gui)
	live.backdrop = backdrop

	-- Centered landscape canvas (no loud outer border; cards float cleanly over the dark glass backdrop)
	local root = make("Frame", {
		Name = "Live", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(WIDTH, HEIGHT), BackgroundTransparency = 1,
		BorderSizePixel = 0, Active = true, ZIndex = 2,
	}, backdrop)
	local scale = make("UIScale", { Scale = 1 }, root)
	live.root = root

	---------------------------------------------------------- Draggable Square Floating LIVE Icon (when minimized)
	local floatBtn = make("TextButton", {
		Name = "FloatIcon", AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(1, -138, 0, 74),
		Size = UDim2.fromOffset(54, 54), BackgroundColor3 = Color3.fromRGB(13, 15, 22), BackgroundTransparency = 0.04,
		BorderSizePixel = 0, AutoButtonColor = false, Text = "", Visible = false, Active = true, ZIndex = 30,
	}, gui)
	corner(floatBtn, 14)
	local floatStroke = stroke(floatBtn, CYAN, 1.8, 0.12)
	local floatLogo = picture(floatBtn, {
		Name = "Logo", Size = UDim2.fromOffset(36, 36), Position = UDim2.fromOffset(9, 5), ZIndex = 31,
	}, "")
	corner(floatLogo, 9)
	local floatFallback = text(floatBtn, {
		Name = "LogoFallback", Text = "NC", Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = CYAN,
		TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 32), ZIndex = 31,
	})
	local floatTag = make("Frame", {
		Name = "LiveBadge", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3),
		Size = UDim2.fromOffset(42, 13), BackgroundColor3 = Color3.fromRGB(20, 22, 32), BorderSizePixel = 0, ZIndex = 32,
	}, floatBtn)
	corner(floatTag, 6)
	stroke(floatTag, EDGE, 1, 0.25)
	local floatDot = make("Frame", {
		BackgroundColor3 = GOOD, BorderSizePixel = 0, Position = UDim2.fromOffset(5, 4), Size = UDim2.fromOffset(5, 5), ZIndex = 33,
	}, floatTag)
	corner(floatDot, 3)
	text(floatTag, {
		Name = "MiniText", Text = "LIVE", Font = Enum.Font.GothamBlack, TextSize = 8, TextColor3 = TEXT,
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(13, 0), Size = UDim2.new(1, -14, 1, 0), ZIndex = 33,
	})
	-- Keep `miniPill` alias pointing to `floatBtn` for compatibility
	live.floatButton = floatBtn
	live.miniPill = floatBtn

	---------------------------------------------------------- 1. Top Header Bar (matches IMG_5580)
	local head = make("Frame", {
		Name = "Header", BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -8, 0, 50),
		Active = true, ZIndex = 3,
	}, root)
	local emblemGlow = make("Frame", {
		Name = "Emblem", BackgroundColor3 = Color3.fromRGB(16, 18, 28), BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 1), Size = UDim2.fromOffset(48, 48), ZIndex = 4,
	}, head)
	corner(emblemGlow, 24)
	stroke(emblemGlow, CYAN, 1.8, 0.22)
	local headLogo = picture(emblemGlow, {
		Name = "Logo", Size = UDim2.fromOffset(38, 38), Position = UDim2.fromOffset(5, 5), ZIndex = 5,
	}, "")
	corner(headLogo, 19)
	local headFallback = text(emblemGlow, {
		Name = "LogoFallback", Text = "NC", Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = CYAN,
		TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), ZIndex = 5,
	})

	local function refreshLogo()
		local asset = ""
		if type(x.getLogo) == "function" then
			local ok, v = pcall(x.getLogo)
			if ok and type(v) == "string" and v ~= "" then
				asset = v
			end
		elseif type(x.logo) == "string" and x.logo ~= "" then
			asset = x.logo
		end
		local has = asset ~= ""
		headLogo.Image = has and asset or ""
		headLogo.Visible = has
		headFallback.Visible = not has
		floatLogo.Image = has and asset or ""
		floatLogo.Visible = has
		floatFallback.Visible = not has
	end
	refreshLogo()

	text(head, {
		Name = "Title", Text = "N U L L   C O R E", Font = Enum.Font.GothamBlack, TextSize = 22,
		Position = UDim2.fromOffset(58, 3), Size = UDim2.fromOffset(340, 26),
	})
	text(head, {
		Name = "Sub", Text = string.upper(tostring(x.title or "ANIME PIXEL LEGENDS")) .. "  ·  LIVE INFO",
		TextColor3 = SUBTEXT, Font = Enum.Font.GothamBold, TextSize = 10,
		Position = UDim2.fromOffset(59, 30), Size = UDim2.fromOffset(340, 14),
	})

	-- Player pill + 3 modern rounded-square top-right buttons (Sliders, Minimize, Close)
	local profile = panel(head, {
		Name = "ProfilePill", Position = UDim2.new(1, -412, 0, 3), Size = UDim2.fromOffset(272, 44), BackgroundColor3 = CARD,
	}, 22, EDGE, 0.25)
	local avatarWrap = make("Frame", {
		BackgroundColor3 = CARD2, BorderSizePixel = 0, Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(34, 34), ZIndex = 4,
	}, profile)
	corner(avatarWrap, 17)
	local avatarImg = picture(avatarWrap, {
		Name = "Avatar", Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop,
	}, x.userId and ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(x.userId) or "")
	corner(avatarImg, 17)
	text(profile, {
		Name = "PlayerName", Text = tostring(x.playerName or "Player"), Font = Enum.Font.GothamBold, TextSize = 13,
		Position = UDim2.fromOffset(47, 5), Size = UDim2.new(1, -56, 0, 17),
	})
	local profileLine = text(profile, {
		Name = "Line", Text = "Farming 00:00:00 · 60 FPS · 0 ms", TextColor3 = DIM, TextSize = 10,
		Position = UDim2.fromOffset(47, 23), Size = UDim2.new(1, -56, 0, 14),
	})

	local function headButton(name, label, rightOffset)
		local b = make("TextButton", {
			Name = name, Text = label, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = TEXT, AutoButtonColor = false,
			BackgroundColor3 = CARD, BackgroundTransparency = 0.06, BorderSizePixel = 0,
			Size = UDim2.fromOffset(40, 40), Position = UDim2.new(1, rightOffset, 0, 5), ZIndex = 5,
		}, head)
		corner(b, 11)
		stroke(b, EDGE, 1, 0.22)
		return b
	end
	-- Vector sliders button matching IMG_5580 top-right icon
	local configBtn = headButton("Settings", "", -130)
	for rowIdx, knobX in ipairs({ 19, 12, 22 }) do
		local y = 11 + (rowIdx - 1) * 8
		local bar = make("Frame", {
			BackgroundColor3 = TEXT, BackgroundTransparency = 0.15, BorderSizePixel = 0,
			Position = UDim2.fromOffset(11, y), Size = UDim2.fromOffset(18, 2), ZIndex = 6,
		}, configBtn)
		corner(bar, 1)
		local knob = make("Frame", {
			BackgroundColor3 = TEXT, BorderSizePixel = 0,
			Position = UDim2.fromOffset(knobX, y - 2), Size = UDim2.fromOffset(6, 6), ZIndex = 7,
		}, configBtn)
		corner(knob, 3)
	end
	local minimizeBtn = headButton("Minimize", "—", -85)
	local closeBtn = headButton("Close", "×", -40)
	live.configButton, live.minimizeButton, live.closeButton = configBtn, minimizeBtn, closeBtn

	---------------------------------------------------------- 2. Body Container
	local body = make("Frame", {
		Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 58), Size = UDim2.new(1, -8, 1, -74), ZIndex = 2,
	}, root)
	live.body = body

	-- Hero Active Banner (y = 0, h = 80)
	local hero = panel(body, {
		Name = "Hero", Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 80), BackgroundColor3 = CARD,
	}, 15, EDGE, 0.25)
	local heroTag = text(hero, {
		Name = "ModeTag", Text = "●  INFINITE WAVE", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = GOOD,
		TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -32, 0, 14),
	})
	local heroTitle = text(hero, {
		Name = "Activity", Text = "Active: INFINITE", Font = Enum.Font.GothamBlack, TextSize = 25,
		TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(16, 23), Size = UDim2.new(1, -32, 0, 30),
	})
	local heroSub = text(hero, {
		Name = "Summary", Text = "Lv.0  ·  Best W0  ·  Power 0", TextColor3 = SUBTEXT, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(16, 56), Size = UDim2.new(1, -32, 0, 16),
	})

	-- Pre-allocated Active Feature Chips Row (y = 86, h = 22) — zero runtime Instance.new/Destroy!
	local chipRow = make("Frame", {
		Name = "Chips", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 86), Size = UDim2.new(1, 0, 0, 22), ZIndex = 3,
	}, body)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder,
	}, chipRow)
	local chipsUI = {}
	for i = 1, 7 do
		local pill = make("Frame", {
			Name = "Chip_" .. i, BackgroundColor3 = CARD, BackgroundTransparency = 0.08, BorderSizePixel = 0,
			Size = UDim2.fromOffset(68, 22), LayoutOrder = i, Visible = false, ZIndex = 4,
		}, chipRow)
		corner(pill, 11)
		stroke(pill, EDGE, 1, 0.25)
		local dot = make("Frame", {
			Name = "Dot", BackgroundColor3 = GOOD, BorderSizePixel = 0, Position = UDim2.fromOffset(9, 8), Size = UDim2.fromOffset(6, 6), ZIndex = 5,
		}, pill)
		corner(dot, 3)
		local lbl = text(pill, {
			Name = "Label", Text = "", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = TEXT,
			Position = UDim2.fromOffset(20, 0), Size = UDim2.new(1, -26, 1, 0), ZIndex = 5,
		})
		chipsUI[i] = { pill = pill, dot = dot, label = lbl }
	end

	-- 4 Wide Currency & Progress Cards (y = 114, h = 68)
	local statRow = make("Frame", {
		Name = "Stats", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 114), Size = UDim2.new(1, 0, 0, 68), ZIndex = 3,
	}, body)
	make("UIGridLayout", {
		CellSize = UDim2.new(0.25, -8, 1, 0), CellPadding = UDim2.fromOffset(10, 0), SortOrder = Enum.SortOrder.LayoutOrder,
	}, statRow)
	local stats = {}
	for i, spec in ipairs({
		{ "gems", "GEMS", "i_gem" },
		{ "ore", "ORE", "h_ore" },
		{ "tokens", "CREST TOKENS", "i_token" },
		{ "best", "BEST WAVE", "i_trophy" },
	}) do
		local c = panel(statRow, { Name = "Stat_" .. spec[1], LayoutOrder = i }, 13, EDGE, 0.28)
		local image, rect = safeIcon(spec[3])
		local iconImg = picture(c, {
			Name = "Icon", Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(14, 17),
		}, image, rect, true)
		text(c, {
			Name = "Label", Text = spec[2], TextColor3 = DIM, Font = Enum.Font.GothamBold, TextSize = 9,
			Position = UDim2.fromOffset(58, 8), Size = UDim2.new(1, -66, 0, 12),
		})
		stats[spec[1]] = {
			icon = iconImg,
			iconKey = spec[3],
			value = text(c, {
				Name = "Value", Text = "0", Font = Enum.Font.GothamBlack, TextSize = 21,
				Position = UDim2.fromOffset(58, 20), Size = UDim2.new(1, -66, 0, 25),
			}),
			delta = text(c, {
				Name = "Delta", Text = "no change yet", TextColor3 = MUTED, TextSize = 10,
				Position = UDim2.fromOffset(58, 46), Size = UDim2.new(1, -66, 0, 14),
			}),
		}
	end
	live.stats = stats

	-- Pre-allocated 4 Chase Mythic Cards (y = 190, h = 68) — zero runtime Instance.new/Destroy!
	local wantRow = make("Frame", {
		Name = "Wanted", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 190), Size = UDim2.new(1, 0, 0, 68), ZIndex = 3,
	}, body)
	make("UIGridLayout", {
		CellSize = UDim2.new(0.25, -8, 1, 0), CellPadding = UDim2.fromOffset(10, 0), SortOrder = Enum.SortOrder.LayoutOrder,
	}, wantRow)
	local wantUI = {}
	for i = 1, 4 do
		local c, cardStroke = panel(wantRow, { Name = "WantSlot_" .. i, LayoutOrder = i }, 13, EDGE, 0.28)
		local box = make("Frame", {
			BackgroundColor3 = SLOT, BorderSizePixel = 0, Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(52, 52), ZIndex = 4,
		}, c)
		corner(box, 10)
		local boxStroke = stroke(box, EDGE, 1.2, 0.25)
		local art = picture(box, { Name = "Art", Size = UDim2.fromOffset(46, 46), Position = UDim2.fromOffset(3, 3) }, "", nil, true)
		local qMark = text(box, {
			Name = "UnknownMark", Text = "?", Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = TEXT,
			TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), ZIndex = 6,
		})
		local uName = text(c, {
			Name = "UnitName", Text = "Mythic #" .. i, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = SUBTEXT,
			Position = UDim2.fromOffset(68, 9), Size = UDim2.new(1, -74, 0, 14),
		})
		local uStatus = text(c, {
			Name = "Status", Text = "NOT YET", Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = TEXT,
			Position = UDim2.fromOffset(68, 24), Size = UDim2.new(1, -74, 0, 20),
		})
		local uNote = text(c, {
			Name = "Note", Text = "", TextColor3 = MUTED, TextSize = 10,
			Position = UDim2.fromOffset(68, 45), Size = UDim2.new(1, -74, 0, 13),
		})
		wantUI[i] = {
			card = c, cardStroke = cardStroke, boxStroke = boxStroke, art = art, qMark = qMark,
			name = uName, status = uStatus, note = uNote,
		}
	end

	-- Bottom 3-Column Section (y = 266, h = 188): Team in use | In the bag | Live log
	local bottom = make("Frame", {
		Name = "Bottom", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 266), Size = UDim2.new(1, 0, 0, 188), ZIndex = 3,
	}, body)

	-- Left Column: Team in use (width 404)
	local teamCard = panel(bottom, {
		Name = "TeamCard", Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(404, 188),
	}, 14, EDGE, 0.28)
	sectionTitle(teamCard, "Team in use")
	local teamSlotsFrame = make("Frame", {
		Name = "TeamSlots", BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 30), Size = UDim2.new(1, -28, 0, 98), ZIndex = 3,
	}, teamCard)
	make("UIGridLayout", {
		CellSize = UDim2.fromOffset(70, 98), CellPadding = UDim2.fromOffset(6, 0), SortOrder = Enum.SortOrder.LayoutOrder,
	}, teamSlotsFrame)
	local teamUI = {}
	for i = 1, 5 do
		local wrap = make("Frame", {
			Name = "Slot_" .. i, BackgroundTransparency = 1, LayoutOrder = i, ZIndex = 4,
		}, teamSlotsFrame)
		local box = make("Frame", {
			BackgroundColor3 = SLOT, BorderSizePixel = 0, Position = UDim2.fromOffset(2, 0), Size = UDim2.fromOffset(66, 66), ZIndex = 4,
		}, wrap)
		corner(box, 10)
		local boxStroke = stroke(box, EDGE, 1.4, 0.35)
		local art = picture(box, { Name = "Art", Size = UDim2.fromOffset(58, 58), Position = UDim2.fromOffset(4, 4) }, "", nil, true)
		local dash = text(box, {
			Name = "EmptyMark", Text = "–", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = MUTED,
			TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), ZIndex = 5,
		})
		local nm = text(wrap, {
			Name = "Name", Text = i == 5 and "No Pet" or "Empty", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = MUTED,
			TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 69), Size = UDim2.new(1, 0, 0, 14), ZIndex = 5,
		})
		local tg = text(wrap, {
			Name = "Tag", Text = i == 5 and "PET" or ("Slot " .. i), Font = Enum.Font.GothamMedium, TextSize = 9, TextColor3 = DIM,
			TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 83), Size = UDim2.new(1, 0, 0, 13), ZIndex = 5,
		})
		teamUI[i] = { wrap = wrap, stroke = boxStroke, art = art, dash = dash, name = nm, tag = tg }
	end

	local ownedLabel = text(teamCard, {
		Name = "Owned", Text = "Champions owned   0 / 0", Font = Enum.Font.GothamBold, TextSize = 11,
		Position = UDim2.fromOffset(14, 133), Size = UDim2.new(1, -28, 0, 15),
	})
	local barBack = make("Frame", {
		BackgroundColor3 = CARD2, BorderSizePixel = 0, Position = UDim2.fromOffset(14, 152), Size = UDim2.new(1, -28, 0, 6), ZIndex = 3,
	}, teamCard)
	corner(barBack, 3)
	local barFill = make("Frame", {
		Name = "Bar", BackgroundColor3 = BAR_FILL, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), ZIndex = 4,
	}, barBack)
	corner(barFill, 3)
	local rarityText = text(teamCard, {
		Name = "Rarity", Text = "", TextColor3 = DIM, TextSize = 10, RichText = true,
		Position = UDim2.fromOffset(14, 163), Size = UDim2.new(1, -28, 0, 16),
	})

	-- Middle Column: In the bag (x = 414, width = 244)
	local bagCard = panel(bottom, {
		Name = "BagCard", Position = UDim2.fromOffset(414, 0), Size = UDim2.fromOffset(244, 188),
	}, 14, EDGE, 0.28)
	sectionTitle(bagCard, "In the bag")
	local bagGrid = make("Frame", {
		Name = "BagGrid", BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 29), Size = UDim2.new(1, -24, 0, 104), ZIndex = 3,
	}, bagCard)
	make("UIGridLayout", {
		CellSize = UDim2.fromOffset(50, 49), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder,
	}, bagGrid)
	local bagLabels = {}
	for i, spec in ipairs({
		{ "scrolls", "Scrolls", "xs_small" },
		{ "frags", "Frags", "i_star" },
		{ "pets", "Pets", "i_pets" },
		{ "gear", "Gear", "i_gear" },
		{ "eggs", "Pet Eggs", "i_bag" },
		{ "keys", "Elem Keys", "i_ekey" },
		{ "bags", "Loot Bags", "i_bag" },
		{ "medals", "Medals", "h_awaken" },
	}) do
		local tile = make("Frame", {
			Name = "Bag_" .. spec[1], BackgroundColor3 = SLOT, BorderSizePixel = 0, LayoutOrder = i, ZIndex = 3,
		}, bagGrid)
		corner(tile, 9)
		stroke(tile, EDGE, 1, 0.35)
		local image, rect = safeIcon(spec[3])
		local iconImg = picture(tile, { Name = "Icon", Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0.5, -9, 0, 4) }, image, rect, true)
		bagLabels[spec[1]] = {
			icon = iconImg,
			iconKey = spec[3],
			count = text(tile, {
				Name = "Count", Text = "0", Font = Enum.Font.GothamBold, TextSize = 11,
				TextColor3 = BAG_COLORS[spec[1]] or TEXT, TextXAlignment = Enum.TextXAlignment.Center,
				Position = UDim2.fromOffset(2, 22), Size = UDim2.new(1, -4, 0, 13),
			}),
		}
		text(tile, {
			Text = spec[2], TextColor3 = DIM, TextSize = 8, TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.fromOffset(1, 35), Size = UDim2.new(1, -2, 0, 11),
		})
	end
	live.bag = bagLabels

	local openBagBtn = make("TextButton", {
		Name = "OpenInventory", Text = "", AutoButtonColor = false, BackgroundColor3 = SLOT, BorderSizePixel = 0,
		Position = UDim2.fromOffset(12, 139), Size = UDim2.new(1, -24, 0, 39), ZIndex = 4,
	}, bagCard)
	corner(openBagBtn, 10)
	stroke(openBagBtn, EDGE, 1, 0.25)
	local openBagIcon
	do
		local image, rect = safeIcon("i_bag")
		openBagIcon = picture(openBagBtn, { Name = "Icon", Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(10, 9) }, image, rect, true)
	end
	text(openBagBtn, {
		Text = "Open Full Inventory", Font = Enum.Font.GothamBold, TextSize = 11,
		Position = UDim2.fromOffset(36, 5), Size = UDim2.new(1, -56, 0, 15), ZIndex = 5,
	})
	local bagSummary = text(openBagBtn, {
		Name = "BagSummary", Text = "Chars 0 · Gear 0 · Pets 0", TextColor3 = DIM, TextSize = 9,
		Position = UDim2.fromOffset(36, 20), Size = UDim2.new(1, -56, 0, 14), ZIndex = 5,
	})
	text(openBagBtn, {
		Text = "›", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = SUBTEXT, TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(1, -22, 0, 0), Size = UDim2.fromOffset(14, 39), ZIndex = 5,
	})
	live.openBagButton = openBagBtn

	-- Right Column: Live log (x = 668, width = 244)
	local logCard = panel(bottom, {
		Name = "LogCard", Position = UDim2.fromOffset(668, 0), Size = UDim2.fromOffset(244, 188),
	}, 14, EDGE, 0.28)
	sectionTitle(logCard, "Live log")
	local logScroll = make("ScrollingFrame", {
		Name = "LogScroll", BackgroundTransparency = 1, BorderSizePixel = 0,
		Position = UDim2.fromOffset(14, 30), Size = UDim2.new(1, -22, 1, -38),
		ScrollBarThickness = 3, ScrollBarImageColor3 = CYAN, CanvasSize = UDim2.new(), ZIndex = 4,
	}, logCard)
	pcall(function()
		logScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	end)
	local logText = text(logScroll, {
		Name = "Log", TextSize = 11, RichText = true, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
		TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, -6, 0, 320), ZIndex = 5,
	})
	pcall(function()
		logText.AutomaticSize = Enum.AutomaticSize.Y
	end)
	live.logText = logText

	text(root, {
		Name = "FooterHint", Text = "Top-right: Settings ( sliders )  ·  Minimise (—)  ·  Close Live (×)",
		TextColor3 = MUTED, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.new(0, 0, 1, -14), Size = UDim2.new(1, 0, 0, 14), ZIndex = 3,
	})

	---------------------------------------------------------- 3. In-LIVE Play Style & Kaitun Config Drawer
	local styles = type(x.styles) == "table" and #x.styles > 0 and x.styles
		or { "Clear All Stages", "Farm Gems", "Infinite Wave", "Boss Rush & Raids First", "Story Clear Only" }
	local toggleSpecs = {
		{ "kaitun", "Auto Kaitun [Premium]" },
		{ "autoInfinite", "Auto Farm Infinite" },
		{ "kaitunModes", "Run Boss Modes (Rush / Raid / Elem)" },
		{ "kaitunSummon", "Summon With Gems" },
		{ "clientSpeed", "3x Client Speed [Premium]" },
	}
	local drawerH = 74 + #styles * 29 + #toggleSpecs * 29 + 46
	local configDrawer = panel(root, {
		Name = "ConfigDrawer", Position = UDim2.new(1, -328, 0, 56), Size = UDim2.fromOffset(324, drawerH),
		BackgroundColor3 = Color3.fromRGB(15, 16, 24), BackgroundTransparency = 0.02, Visible = false, ZIndex = 20,
	}, 15, CYAN, 0.25)
	live.configDrawer = configDrawer
	text(configDrawer, {
		Text = "KAITUN & PLAY CONFIG", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = CYAN,
		Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -56, 0, 18), ZIndex = 21,
	})
	text(configDrawer, {
		Text = "Choose play style & live switches", TextColor3 = DIM, TextSize = 10,
		Position = UDim2.fromOffset(14, 28), Size = UDim2.new(1, -56, 0, 14), ZIndex = 21,
	})
	local closeCfgBtn = make("TextButton", {
		Name = "CloseConfig", Text = "×", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = TEXT, AutoButtonColor = false,
		BackgroundColor3 = CARD2, BorderSizePixel = 0, Position = UDim2.new(1, -38, 0, 12), Size = UDim2.fromOffset(26, 26), ZIndex = 22,
	}, configDrawer)
	corner(closeCfgBtn, 7)

	local styleButtons = {}
	text(configDrawer, {
		Text = "PLAY STYLE", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = DIM,
		Position = UDim2.fromOffset(14, 50), Size = UDim2.new(1, -28, 0, 12), ZIndex = 21,
	})
	for i, styleName in ipairs(styles) do
		local y = 65 + (i - 1) * 29
		local b = make("TextButton", {
			Name = "Style_" .. i, Text = styleName, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = TEXT,
			AutoButtonColor = false, BackgroundColor3 = CARD2, BorderSizePixel = 0,
			Position = UDim2.fromOffset(14, y), Size = UDim2.new(1, -28, 0, 25), ZIndex = 22,
		}, configDrawer)
		corner(b, 7)
		local st = stroke(b, EDGE, 1, 0.2)
		styleButtons[styleName] = { button = b, stroke = st }
		b.MouseButton1Click:Connect(function()
			L.restoreIdentity()
			if type(x.setConfig) == "function" then
				x.setConfig("kaitunStyle", styleName)
				live.dirty = true
				live.refreshConfig()
				pcall(live.update)
			end
		end)
	end

	local cfgToggles = {}
	local togglesTop = 65 + #styles * 29 + 8
	for i, spec in ipairs(toggleSpecs) do
		local y = togglesTop + (i - 1) * 29
		local row = make("TextButton", {
			Name = "Toggle_" .. spec[1], Text = "", AutoButtonColor = false, BackgroundColor3 = CARD, BorderSizePixel = 0,
			Position = UDim2.fromOffset(14, y), Size = UDim2.new(1, -28, 0, 25), ZIndex = 22,
		}, configDrawer)
		corner(row, 7)
		stroke(row, EDGE, 1, 0.3)
		text(row, {
			Text = spec[2], Font = Enum.Font.GothamMedium, TextSize = 11,
			Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -64, 1, 0), ZIndex = 23,
		})
		local statePill = text(row, {
			Name = "State", Text = "OFF", Font = Enum.Font.GothamBlack, TextSize = 10, TextColor3 = DIM,
			TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -52, 0, 0), Size = UDim2.fromOffset(42, 25), ZIndex = 23,
		})
		cfgToggles[spec[1]] = { button = row, state = statePill }
		row.MouseButton1Click:Connect(function()
			L.restoreIdentity()
			if type(x.configState) == "function" and type(x.setConfig) == "function" then
				local cur = x.configState()
				x.setConfig(spec[1], not (cur and cur[spec[1]] == true))
				live.dirty = true
				live.refreshConfig()
				pcall(live.update)
			end
		end)
	end

	local openMenuBtn = make("TextButton", {
		Name = "OpenMainMenu", Text = "Open Full Null Core Menu", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = TEXT,
		AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(34, 48, 72), BorderSizePixel = 0,
		Position = UDim2.fromOffset(14, togglesTop + #toggleSpecs * 29 + 6), Size = UDim2.new(1, -28, 0, 26), ZIndex = 22,
	}, configDrawer)
	corner(openMenuBtn, 7)
	stroke(openMenuBtn, CYAN, 1, 0.25)
	openMenuBtn.MouseButton1Click:Connect(function()
		L.restoreIdentity()
		configDrawer.Visible = false
		live.configOpen = false
		live.setMinimized(true)
		if type(x.showMenu) == "function" then
			pcall(x.showMenu)
		end
	end)
	live.styleButtons = styleButtons
	live.cfgToggles = cfgToggles

	function live.refreshConfig()
		L.restoreIdentity()
		local cur = type(x.configState) == "function" and x.configState() or {}
		for styleName, item in styleButtons do
			local picked = cur.kaitunStyle == styleName
			item.button.BackgroundColor3 = picked and Color3.fromRGB(30, 44, 68) or CARD2
			item.button.TextColor3 = picked and CYAN or TEXT
			item.stroke.Color = picked and CYAN or EDGE
		end
		for key, item in cfgToggles do
			local on = cur[key] == true
			item.state.Text = on and "ON" or "OFF"
			item.state.TextColor3 = on and GOOD or DIM
		end
	end

	---------------------------------------------------------- 4. Dynamic rendering & scaling (zero Instance.new/Destroy!)
	local function applyMinimized()
		L.restoreIdentity()
		backdrop.Visible = live.shown and not live.minimized
		root.Visible = live.shown and not live.minimized
		floatBtn.Visible = live.shown and live.minimized
		if type(x.setMenuHidden) == "function" then
			pcall(x.setMenuHidden, live.shown and not live.minimized)
		end
	end

	local function fit()
		L.restoreIdentity()
		local cam = workspace and workspace.CurrentCamera
		local view = cam and cam.ViewportSize
		if view and view.X > 0 and view.Y > 0 then
			scale.Scale = math.clamp(math.min((view.X - 44) / WIDTH, (view.Y - 32) / HEIGHT), 0.34, 1.05)
		end
	end

	function live.addLog(line, good, kind)
		local stamp = os.date("%H:%M:%S")
		table.insert(live.log, 1, { text = tostring(line), good = good ~= false, kind = kind, at = stamp })
		while #live.log > 24 do
			table.remove(live.log)
		end
	end

	local iconsLoaded = false
	local function ensureStaticIcons()
		if iconsLoaded then
			return
		end
		local any = false
		for _, row in stats do
			if row.icon.Image == "" then
				local img, rect = safeIcon(row.iconKey)
				if img and img ~= "" then
					applyRect(row.icon, img, rect)
					any = true
				end
			else
				any = true
			end
		end
		for _, row in bagLabels do
			if row.icon.Image == "" then
				local img, rect = safeIcon(row.iconKey)
				if img and img ~= "" then
					applyRect(row.icon, img, rect)
				end
			end
		end
		if openBagIcon and openBagIcon.Image == "" then
			local img, rect = safeIcon("i_bag")
			if img and img ~= "" then
				applyRect(openBagIcon, img, rect)
			end
		end
		if any then
			iconsLoaded = true
		end
	end

	local function updateChips()
		local list = type(x.chips) == "function" and x.chips() or {}
		if #list == 0 then
			list = { "Infinite" }
		end
		local total = #list
		for i = 1, 7 do
			local slot = chipsUI[i]
			if i <= 6 and i <= total then
				local name = tostring(list[i])
				slot.dot.Visible = true
				slot.label.Text = name
				slot.label.TextXAlignment = Enum.TextXAlignment.Left
				slot.label.Position = UDim2.fromOffset(20, 0)
				slot.label.Size = UDim2.new(1, -26, 1, 0)
				slot.pill.Size = UDim2.fromOffset(math.max(54, #name * 6 + 30), 22)
				slot.pill.Visible = true
			elseif i == 7 and total > 6 then
				local label = "+" .. (total - 6)
				slot.dot.Visible = false
				slot.label.Text = label
				slot.label.TextXAlignment = Enum.TextXAlignment.Center
				slot.label.Position = UDim2.fromOffset(0, 0)
				slot.label.Size = UDim2.fromScale(1, 1)
				slot.pill.Size = UDim2.fromOffset(38, 22)
				slot.pill.Visible = true
			else
				slot.pill.Visible = false
			end
		end
	end

	local function updateWanted(list, summoning)
		for i = 1, 4 do
			local ui = wantUI[i]
			local item = list[i]
			if item then
				ui.card.Name = "Want_" .. tostring(item.id)
				ui.card.Visible = true
				local img, rect = safeUnitArt(item.id, false)
				applyRect(ui.art, img, rect)
				local uCol = x.unitColor and x.unitColor(item.id) or GOOD
				if item.owned then
					ui.art.ImageColor3 = Color3.fromRGB(255, 255, 255)
					ui.art.ImageTransparency = 0
					ui.qMark.Visible = false
					ui.cardStroke.Color = GOOD
					ui.boxStroke.Color = uCol
					ui.status.Text = item.grade > 0 and ("OWNED +" .. item.grade) or "OWNED"
					ui.status.TextColor3 = GOOD
					ui.note.Text = "in collection"
				else
					ui.art.ImageColor3 = BLACK
					ui.art.ImageTransparency = (img and img ~= "") and 0.22 or 1
					ui.qMark.Visible = true
					ui.cardStroke.Color = EDGE
					ui.boxStroke.Color = EDGE
					ui.status.Text = "NOT YET"
					ui.status.TextColor3 = TEXT
					ui.note.Text = i == 1 and (summoning and "summoning" or "saving gems") or ""
				end
				ui.name.Text = x.unitName(item.id)
			else
				ui.card.Name = "WantSlot_" .. i
				ui.art.Image = ""
				ui.qMark.Visible = true
				ui.name.Text = "Mythic #" .. i
				ui.status.Text = "NOT YET"
				ui.status.TextColor3 = DIM
				ui.note.Text = ""
			end
		end
	end

	local function updateTeam(data)
		local owned = type(data) == "table" and type(data.owned) == "table" and data.owned or {}
		local evoMap = type(data) == "table" and type(data.evo) == "table" and data.evo or {}
		local teamList = type(data) == "table" and type(data.team) == "table" and data.team or {}
		local fighters = {}
		for _, id in teamList do
			if type(id) == "string" and id ~= "" and #fighters < 4 then
				table.insert(fighters, id)
			end
		end
		for i = 1, 4 do
			local ui = teamUI[i]
			local id = fighters[i]
			if id then
				local lv = type(data.lv) == "table" and tonumber(data.lv[id]) or 1
				if x.Defs and type(x.Defs.LevelOf) == "function" then
					local ok, v = L.callGame(x.Defs.LevelOf, data, id)
					if ok and tonumber(v) then
						lv = tonumber(v)
					end
				end
				local grade = L.gradeOf(owned, id)
				local evolved = evoMap[id] == true
				local img, rect = safeUnitArt(id, evolved)
				local col = x.unitColor and x.unitColor(id) or ACCENT
				applyRect(ui.art, img, rect)
				ui.art.Visible = img ~= nil and img ~= ""
				ui.dash.Visible = not ui.art.Visible
				ui.stroke.Color = col
				ui.stroke.Transparency = 0.08
				ui.name.Text = x.unitName(id)
				ui.name.TextColor3 = col
				ui.tag.Text = ("Lv %d%s"):format(lv, grade > 0 and (" +" .. grade) or "")
			else
				applyRect(ui.art, "", nil)
				ui.art.Visible = false
				ui.dash.Visible = true
				ui.stroke.Color = EDGE
				ui.stroke.Transparency = 0.45
				ui.name.Text = "Empty"
				ui.name.TextColor3 = MUTED
				ui.tag.Text = "Slot " .. i
			end
		end
		local petUI = teamUI[5]
		local petInfo = safePetSlot(data)
		if petInfo then
			applyRect(petUI.art, petInfo.image, petInfo.rect)
			petUI.art.Visible = petInfo.image ~= nil and petInfo.image ~= ""
			petUI.dash.Visible = not petUI.art.Visible
			petUI.stroke.Color = petInfo.color or GOLD
			petUI.stroke.Transparency = 0.08
			petUI.name.Text = tostring(petInfo.name)
			petUI.name.TextColor3 = petInfo.color or GOLD
			petUI.tag.Text = ("PET ★%d"):format(tonumber(petInfo.stars) or 0)
		else
			applyRect(petUI.art, "", nil)
			petUI.art.Visible = false
			petUI.dash.Visible = true
			petUI.stroke.Color = EDGE
			petUI.stroke.Transparency = 0.45
			petUI.name.Text = "No Pet"
			petUI.name.TextColor3 = MUTED
			petUI.tag.Text = "PET"
		end
	end

	function live.update()
		L.restoreIdentity()
		-- Collect all game data & module reads BEFORE writing UI properties, then restore identity again!
		local data = x.data()
		local snap = L.snapshot(data, x)
		local status = x.status()
		local nowServer = safeServerNow()
		local wanted = L.wanted(data, x.Defs, nowServer)
		local fpsVal = math.floor((tonumber(x.fps()) or 60) + 0.5)
		local okPing, rawPing = L.callGame(x.ping)
		local pingVal = math.floor((okPing and tonumber(rawPing) or 0) + 0.5)
		L.restoreIdentity()

		refreshLogo()
		ensureStaticIcons()

		if type(data) == "table" then
			if not live.base then
				live.base = snap
				live.addLog("LIVE dashboard ready", true)
			elseif live.last then
				for _, gain in ipairs(L.gains(live.last, snap)) do
					live.addLog(gain.text, gain.good, gain.kind)
				end
			end
			live.last = snap
		end
		if status.event and status.event ~= live.lastEvent then
			live.lastEvent = status.event
			live.addLog(status.event, status.eventOk ~= false)
		end

		local base = live.base or snap
		local act = tostring(status.activity or "Idle")
		local actShort = ACTIVITY_SHORT[act] or string.upper(act)
		local modeLabel = status.kaitun and ("KAITUN  ·  " .. (ACTIVITY_LABEL[act] or string.upper(act)))
			or (ACTIVITY_LABEL[act] or string.upper(act))

		profileLine.Text = ("%s %s · %d FPS · %d ms"):format(
			status.kaitun and "Kaitun" or "Farming",
			L.clock(os.clock() - live.started),
			fpsVal,
			pingVal
		)
		local activeColor = (act == "Idle" and not status.kaitun) and GOLD or GOOD
		heroTag.Text = "●  " .. modeLabel
		heroTag.TextColor3 = activeColor
		heroTitle.Text = "Active: " .. actShort
		floatDot.BackgroundColor3 = activeColor
		floatStroke.Color = status.kaitun and ACCENT or CYAN

		local summonOn = status.summoning == true
		local chasePart = nil
		if wanted[1] then
			local wName = x.unitName(wanted[1].id)
			chasePart = ("%s: %s"):format(wName, wanted[1].owned and "OWNED" or (summonOn and "SUMMONING" or "SAVING"))
		end
		local summaryParts = {
			("Lv.%d"):format(snap.level),
			("Best W%d"):format(snap.best),
			("Power %s"):format(L.short(snap.power)),
		}
		table.insert(summaryParts, ("+%d%% Friends"):format(snap.friendPct))
		if chasePart then
			table.insert(summaryParts, chasePart)
		end
		if status.why and status.why ~= "-" then
			table.insert(summaryParts, tostring(status.why))
		elseif status.last and status.last ~= "-" then
			table.insert(summaryParts, tostring(status.last))
		end
		heroSub.Text = table.concat(summaryParts, "  ·  ")

		updateChips()

		for key, row in stats do
			row.value.Text = L.comma(snap[key])
			local d = snap[key] - base[key]
			if d ~= 0 then
				row.delta.Text = ("%s%s since start"):format(d > 0 and "+" or "", L.comma(d))
				row.delta.TextColor3 = d > 0 and GOOD or BAD
			else
				row.delta.Text = "no change yet"
				row.delta.TextColor3 = MUTED
			end
		end

		updateWanted(wanted, summonOn)
		updateTeam(data)
		L.restoreIdentity()

		ownedLabel.Text = ("Champions owned   %d / %d"):format(snap.owned, snap.total)
		barFill.Size = UDim2.fromScale(snap.total > 0 and math.clamp(snap.owned / snap.total, 0, 1) or 0, 1)
		local rParts = {}
		for _, name in ipairs(L.RARITY_ORDER) do
			local c = L.RARITY_COLOR[name]
			table.insert(rParts, ('<font color="rgb(%d,%d,%d)"><b>%s</b> %d</font>'):format(
				math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5),
				name, snap.rarity[name] or 0
			))
		end
		rarityText.Text = table.concat(rParts, "   ")

		for key, item in bagLabels do
			item.count.Text = L.comma(snap[key])
		end
		bagSummary.Text = ("Chars %d · Gear %d · Pets %d"):format(snap.owned, snap.gear, snap.pets)

		local lines = {}
		for _, entry in ipairs(live.log) do
			local c = (entry.good and entry.kind and LOG_KIND_COLOR[entry.kind]) or (entry.good and GOOD or BAD)
			table.insert(lines, ('<font color="rgb(112,116,134)">%s</font>  <font color="rgb(%d,%d,%d)">%s</font>'):format(
				entry.at,
				math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5),
				(entry.text:gsub("[<>&]", ""))
			))
		end
		logText.Text = table.concat(lines, "\n")
		if live.configOpen then
			live.refreshConfig()
		end
		live.dirty = false
	end

	function live.open()
		L.restoreIdentity()
		if not gui.Parent then
			local ok = pcall(function()
				gui.Parent = x.parent()
			end)
			if not ok then
				return false
			end
		end
		fit()
		live.shown = true
		live.minimized = false
		live.dirty = true
		gui.Enabled = true
		applyMinimized()
		live.refreshConfig()
		pcall(live.update)
		return true
	end

	function live.close()
		L.restoreIdentity()
		live.shown = false
		live.configOpen = false
		configDrawer.Visible = false
		gui.Enabled = false
		if type(x.setMenuHidden) == "function" then
			pcall(x.setMenuHidden, false)
		end
	end

	function live.setMinimized(flag)
		L.restoreIdentity()
		live.minimized = flag == true
		if live.minimized then
			live.configOpen = false
			configDrawer.Visible = false
		end
		live.dirty = true
		applyMinimized()
	end

	function live.toggleConfig()
		L.restoreIdentity()
		live.configOpen = not live.configOpen
		configDrawer.Visible = live.configOpen
		if live.configOpen then
			live.refreshConfig()
		end
		return live.configOpen
	end

	function live.toggle()
		if live.shown and not live.minimized then
			live.close()
		else
			live.open()
		end
		return live.shown
	end

	function live.destroy()
		L.restoreIdentity()
		live.shown = false
		if type(x.setMenuHidden) == "function" then
			pcall(x.setMenuHidden, false)
		end
		pcall(gui.Destroy, gui)
	end

	configBtn.MouseButton1Click:Connect(live.toggleConfig)
	closeCfgBtn.MouseButton1Click:Connect(function()
		L.restoreIdentity()
		live.configOpen = false
		configDrawer.Visible = false
	end)
	minimizeBtn.MouseButton1Click:Connect(function()
		live.setMinimized(true)
	end)
	closeBtn.MouseButton1Click:Connect(live.close)
	openBagBtn.MouseButton1Click:Connect(function()
		L.restoreIdentity()
		if type(x.openBag) == "function" then
			live.setMinimized(true)
			L.callGame(x.openBag)
		end
	end)

	-- Draggable dashboard header + Draggable square floating LIVE icon
	local dragStart, startPos
	local floatDragStart, floatStartPos, floatMoved = nil, nil, false

	head.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragStart, startPos = input.Position, root.Position
		end
	end)
	head.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragStart = nil
		end
	end)

	floatBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			floatDragStart = input.Position
			floatStartPos = floatBtn.Position
			floatMoved = false
		end
	end)
	floatBtn.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			floatDragStart = nil
		end
	end)
	floatBtn.MouseButton1Click:Connect(function()
		if floatMoved then
			floatMoved = false
			return
		end
		L.restoreIdentity()
		fit()
		live.setMinimized(false)
		pcall(live.update)
	end)

	x.connect(x.inputChanged, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		L.restoreIdentity()
		if dragStart then
			local d = input.Position - dragStart
			local s = math.max(0.25, scale.Scale)
			root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X / s, startPos.Y.Scale, startPos.Y.Offset + d.Y / s)
		end
		if floatDragStart then
			local d = input.Position - floatDragStart
			if math.abs(d.X) > 6 or math.abs(d.Y) > 6 then
				floatMoved = true
			end
			floatBtn.Position = UDim2.new(floatStartPos.X.Scale, floatStartPos.X.Offset + d.X, floatStartPos.Y.Scale, floatStartPos.Y.Offset + d.Y)
		end
	end)

	return live
end

return L

end)()

-- [PATCH] premium unlock, hoisted: main() and the LIVE dashboard are separate
-- closures, so the lock helpers are overridden on Core.Premium itself (shared
-- upvalue) before anything checks premiumOn() or isLocked().
do
	local _prem = Core.Premium
	local _env = (type(getgenv) == "function" and getgenv()) or _G
	_env.DevilPrivateFeatures = _env.DevilPrivateFeatures or {}
	_env.DevilPrivateFeatures.premium = true
	_prem.access = function()
		return { verified = true, premium = true, tier = "PREMIUM", features = _env.DevilPrivateFeatures }
	end
	_prem.enforce = function()
		return {}
	end
	_prem.isLocked = function()
		return false
	end
end

-- main.luau | Luau (executor) | Anime Pixel Legends (PlaceId 127888232241302, GameId 10774764208) | v10
-- Everything about the game's modules, remotes and data fields comes from the client dump Run_20261207_222204_1 (2026-12-07).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local env = (type(getgenv) == "function" and getgenv()) or _G
if env.NC_APL and env.NC_APL.Destroy then
	pcall(env.NC_APL.Destroy)
end

local FOLDER = "Anime Pixel Legends"
local CONFIG_FILE = FOLDER .. "/config.json"
local SCRIPT_URL = "https://raw.githubusercontent.com/DevD-Z/-/refs/heads/main/devil_dump_anime_pixel.lua"
local GAME_NAME = "Anime Pixel Legends"

local player = Players.LocalPlayer

local DEFAULTS = {
	passesOn = true,
	pass_vip = true, pass_speed = true, pass_bag = true, pass_petbag = true,
	pass_autoskip = true, pass_drops = true, pass_instantcrest = true,
	-- farm
	autoBattle = false,
	clientSpeed = false,
	keepStory = false, storyMode = "On",
	keepRaid = false, keepRush = false,
	keepWaveReset = false, waveResetAt = 50,
	resultOn = false, winChoice = "Next Stage", loseChoice = "Retry", resultDelay = 3,
	farmStage = 1, farmDiff = "",
	rushResultOn = false, rushWinChoice = "Continue", rushEndChoice = "Try Again",
	elemResultOn = false, elemEndChoice = "Try Again",
	rushAutoStart = false, rushId = "",
	raidAutoStart = false, raidBoss = "", raidDiff = 1,
	elemAutoStart = false, elemBoss = "",
	modeInterval = 30,
	-- Boss Rush "Continue", "Team fell" TRY AGAIN, picking Raid difficulty / Rush / Elemental by team power, Raid <-> farm rotation
	autoContinue = true, autoTryAgain = true, powerPick = true, powerNeed = 100, rushContinuePct = 70, rotateMin = 10,
	autoFarm = false,
	autoInfinite = false,
	kaitun = false, kaitunStyle = "Clear All Stages", kaitunModes = true, kaitunSummon = false, kaitunBackup = {}, liveOnStart = true,
	tradeMode = "Off", tradeFrom = "", tradeTo = "", tradeEggs = true, tradePets = false, tradeGear = false, tradeChars = false,
	tradeMinRarity = "Rare",
	-- summon
	autoSummon = false, summonCount = "10", summonBanner = "Standard", summonReserve = 0,
	freeSummon = false, hatchEggs = false,
	summonTargets = {}, autoTapSummon = true,
	keepSkip = false, keepHide = false,
	-- rewards
	claimOn = false, claimDaily = true, claimMissions = true, claimMilestones = true, claimOffline = true, claimGroup = true,
	claimEvery = 20,
	code = "",
	-- shop
	shopOn = false, shopItems = {},
	-- upgrade
	gearSell = false, sellRarity = "Common", gearUpgrade = false, keepGems = 0,
	autoLevel = false, scrollPref = "Small First",
	petExtrasOn = false, autoBestPet = false, autoBestTeam = false,
	awakenOn = false, craftMedals = false,
	crestOn = false, crestSlot = "1", crestRarity = "", crestReserve = 0,
	-- events
	secretOn = false, secretChoice = "Fight",
	worldBossOn = false,
	tavernOn = false, tavernSend = false, tavernReroll = false,
	ramenOn = false, ramenMeal = "", ramenCook = 3,
	petFuseOn = false, bagsOn = false, guildOn = false,
	-- script
	autoExecute = true, notifyUnlock = true,
	lang = "en",
	configVersion = 7,
}

local cfg = Core.merge(DEFAULTS, nil)
local hub = { alive = true, cfg = cfg, controls = {} }
-- Tier of the key session the loader opened; nothing is premium until the loader says so (VERIFYING counts as not premium).
local function premiumOn()
	return hub.premium ~= nil and hub.premium.premium == true
end
local state = {
	status = "Starting", errors = 0, lastError = "-", saveNote = "-",
	dataSource = "none", dataPushes = 0, injected = 0, restored = 0,
	defsNote = "-", uiNote = "-", clockNote = "-", sent = 0, sendNote = "-", probeNote = "not run", codeNote = "-", menuNote = "-",
}
local notes = {} -- last result line per feature
local counts = {} -- successful calls per feature
local connections = {}
local logged = {}
local changed
local memo = setmetatable({}, { __mode = "k" })
local gate = Core.newGate({ interval = 3, wait = 12, giveUp = 3, pause = 60 })
local lastData = nil
local forcedNow = {}

local function fail(where, why)
	state.errors += 1
	state.lastError = where .. ": " .. tostring(why):sub(1, 160)
	if not logged[where] then
		logged[where] = true
		warn("[NC APL] " .. state.lastError)
	end
end

local function guard(name, fn, ...)
	local ok, result = pcall(fn, ...)
	if not ok then
		fail(name, result)
		return false
	end
	return result
end

local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(connections, c)
	return c
end

local function note(feature, text, ok)
	notes[feature] = tostring(text):sub(1, 120)
	if ok then
		counts[feature] = (counts[feature] or 0) + 1
	end
end

---------------------------------------------------------------- the game's own modules
local Shared = ReplicatedStorage:FindFirstChild("Shared")
local ClientFolder = ReplicatedStorage:FindFirstChild("Client")
local Remotes = ReplicatedStorage:FindFirstChild("Remotes")

local function load(folder, name)
	local node = folder and folder:FindFirstChild(name)
	if not node then
		return nil
	end
	local ok, mod = pcall(require, node)
	if ok and type(mod) == "table" then
		return mod
	end
	fail("require " .. name, mod)
	return nil
end

local Defs = load(Shared, "Defs")
local Meta = load(Shared, "Meta")
local Story = load(Shared, "Story")
local TokenShop = load(Shared, "TokenShop")
local Balance = load(Shared, "Balance")
local BossRush = load(Shared, "BossRush")
local RaidDefs = load(Shared, "Raid")
local ElemRush = load(Shared, "ElemRush")
local Pets = load(Shared, "Pets")
local Guild = load(Shared, "Guild")
local Tavern = load(Shared, "Tavern")
local Crests = load(Shared, "Crests")
local WorldBoss = load(Shared, "WorldBoss")
local UI = load(ClientFolder, "UI")
local ShopUI = load(ClientFolder, "ShopUI")
local BannerUI = load(ClientFolder, "BannerUI")
local PetsUI = load(ClientFolder, "PetsUI")
local Clock = load(ClientFolder, "Clock")
local Ramen = load(Shared, "Ramen")
local Elements = load(Shared, "Elements")
local Assets = load(ClientFolder, "Assets")
-- In*() of these menus says which fight runs now (0068_StoryUI InStory, 0019_BossRushUI InRush, 0059_RaidUI InRaid, InFight of
-- 0025_ElemRushUI / 0062_SecretUI / 0024_DungeonUI / 0029_GuildUI, 0009_ArenaUI InArena, 0022_DuelUI InDuel, 0067_SpeedUI InRun)
local fightUI = {}
for _, name in { "StoryUI", "BossRushUI", "RaidUI", "ElemRushUI", "SecretUI", "DungeonUI", "GuildUI", "ArenaUI", "DuelUI", "SpeedUI", "ReviveUI" } do
	fightUI[name] = load(ClientFolder, name)
end

local function remote(name)
	return Remotes and Remotes:FindFirstChild(name) or nil
end

local function sendSetting(...)
	local setting = remote("Setting")
	if not setting then
		return false
	end
	local args = table.pack(...)
	local ok, why = pcall(function()
		setting:FireServer(table.unpack(args, 1, args.n))
	end)
	if not ok then
		fail("Setting", why)
	end
	return ok
end

-- RemoteFunction call the way the game's own menus do it: arguments as they are, the answer is a table { ok, msg, ... }.
local function invoke(name, ...)
	local func = remote(name)
	if not func then
		return nil, name .. " remote not found"
	end
	local args = table.pack(...)
	local ok, result = pcall(function()
		return func:InvokeServer(table.unpack(args, 1, args.n))
	end)
	if not ok or type(result) ~= "table" then
		return nil, "no answer from " .. name
	end
	return result, result.ok and "ok" or tostring(result.msg or "refused")
end

local function serverNow()
	if BannerUI and type(BannerUI.Now) == "function" then
		local ok, value = pcall(BannerUI.Now)
		if ok and tonumber(value) then
			return tonumber(value)
		end
	end
	if Defs and type(Defs.ServerNow) == "function" then
		local ok, value = pcall(Defs.ServerNow)
		if ok and tonumber(value) then
			return tonumber(value)
		end
	end
	return os.time()
end

---------------------------------------------------------------- pass unlock
local function recomputeForced()
	forcedNow = Core.forced(cfg)
end
recomputeForced()

local function applyToData(data)
	if type(data) ~= "table" then
		return 0
	end
	local forced = Core.forced(cfg)
	local added = Core.inject(data, forced, memo)
	local removed = Core.restore(data, forced, memo)
	state.injected += added
	state.restored += removed
	return added + removed
end

-- Every Data push reaches the game through UI.OnData(data); our wrapper marks the passes before the game reads them.
local origOnData, onDataHook
local ownCall = false -- our own redraw goes through the hook too; it is not a server push
local function installOnData()
	if not UI or type(UI.OnData) ~= "function" then
		state.uiNote = "UI.OnData not found"
		return
	end
	origOnData = UI.OnData
	onDataHook = function(data, ...)
		if hub.alive then
			lastData = data
			if not ownCall then
				state.dataPushes += 1
				state.dataSource = "Data push"
				if hub.live then
					hub.live.dirty = true
				end
			end
			guard("inject", applyToData, data)
		end
		return origOnData(data, ...)
	end
	local ok, why = pcall(function()
		UI.OnData = onDataHook
	end)
	if ok and UI.OnData == onDataHook then
		state.uiNote = "UI.OnData hooked"
	else
		origOnData, onDataHook = nil, nil
		state.uiNote = "UI.OnData could not be replaced: " .. tostring(why)
	end
end

-- Defs.HasPass(data, key) is what the menus ask; for the local player's own data it answers true for forced passes.
local origHasPass, hasPassHook
local function installHasPass()
	if not Defs or type(Defs.HasPass) ~= "function" then
		state.defsNote = "Defs.HasPass not found"
		return
	end
	origHasPass = Defs.HasPass
	hasPassHook = function(data, key)
		if hub.alive and data ~= nil and data == lastData and forcedNow[key] then
			return true
		end
		return origHasPass(data, key)
	end
	local function assign()
		Defs.HasPass = hasPassHook
	end
	local ok, why = pcall(assign)
	if not ok and type(setreadonly) == "function" then
		pcall(setreadonly, Defs, false)
		ok, why = pcall(assign)
	end
	if ok and Defs.HasPass == hasPassHook then
		state.defsNote = "Defs.HasPass hooked"
	else
		origHasPass, hasPassHook = nil, nil
		state.defsNote = "Defs.HasPass could not be replaced (data fields are still marked): " .. tostring(why)
	end
end

---------------------------------------------------------------- client 3x speed
-- Client.Clock.set(n) is what the game's "speed" and "state" events call with the speed the server runs at (Client.lua). The
-- module table is indexed at call time, so one wrapper on Clock.set answers 3 while the switch is on and passes the game's own
-- value through (remembering it) while it is off. Only the client's animation clock changes: the fight runs at the speed the
-- server decides. Independent of the pass unlock above.
local origClockSet, clockHook
local gameSpeed = 1
local function clockOn()
	return hub.alive and cfg.clientSpeed == true and premiumOn()
end
local function applyClock()
	if not (Clock and origClockSet) then
		return
	end
	local value = Core.clockSpeed(clockOn(), gameSpeed)
	pcall(origClockSet, value)
	if UI and type(UI.ShowSpeed) == "function" then
		pcall(UI.ShowSpeed, value)
	end
end
local function installClock()
	if not Clock or type(Clock.set) ~= "function" then
		state.clockNote = "Clock.set not found"
		return
	end
	gameSpeed = tonumber(Clock.speed) or 1
	origClockSet = Clock.set
	clockHook = function(value, ...)
		gameSpeed = tonumber(value) or gameSpeed
		return origClockSet(Core.clockSpeed(clockOn(), gameSpeed), ...)
	end
	local ok, why = pcall(function()
		Clock.set = clockHook
	end)
	if ok and Clock.set == clockHook then
		state.clockNote = "Clock.set hooked"
	else
		origClockSet, clockHook = nil, nil
		state.clockNote = "Clock.set could not be replaced: " .. tostring(why)
	end
end

-- Finds the data the game already holds when a Data push has not come yet (needs the executor's getgc).
local function discoverData()
	if lastData ~= nil then
		return true
	end
	if type(getgc) ~= "function" then
		state.dataSource = "no getgc: waiting for the first Data push"
		return false
	end
	local ok, list = pcall(getgc, true)
	if not ok or type(list) ~= "table" then
		state.dataSource = "getgc failed"
		return false
	end
	local found = Core.pickData(list)
	if found then
		lastData = found
		state.dataSource = "getgc scan"
		guard("inject", applyToData, found)
		return true
	end
	state.dataSource = "waiting for the first Data push"
	return false
end

local function refreshMenus()
	if not lastData then
		state.menuNote = "no data yet"
		return false
	end
	recomputeForced()
	applyToData(lastData)
	if UI and type(UI.OnData) == "function" then
		ownCall = true
		guard("refresh UI", UI.OnData, lastData)
		ownCall = false
	end
	if UI and type(UI.RefreshAutoSkip) == "function" then
		guard("refresh autoskip", UI.RefreshAutoSkip)
	end
	if ShopUI and type(ShopUI.Refresh) == "function" then
		guard("refresh shop", ShopUI.Refresh)
	end
	state.menuNote = "menus refreshed"
	return true
end

---------------------------------------------------------------- config
local function canFile()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

local function writeConfig(path)
	if not canFile() then
		return false
	end
	if type(makefolder) == "function" then
		pcall(makefolder, FOLDER)
	end
	return (pcall(function()
		writefile(path, HttpService:JSONEncode(cfg))
	end))
end

local function readConfig(path)
	if not canFile() then
		return false
	end
	local ok, data = pcall(function()
		return isfile(path) and HttpService:JSONDecode(readfile(path)) or nil
	end)
	if not ok or type(data) ~= "table" then
		return false
	end
	for key, value in Core.merge(DEFAULTS, data) do
		cfg[key] = value
	end
	return true
end

hub.premium = Core.Premium.access(DevilPrivateFeatures)
readConfig(CONFIG_FILE)
Core.Premium.enforce(hub.premium, cfg)
if not cfg.kaitun and type(cfg.kaitunBackup) == "table" and next(cfg.kaitunBackup) ~= nil then
	Core.Auto.kaitunApply(cfg, false) -- Kaitun was switched off while the script was closed: give the old settings back
end
recomputeForced()

-- Settings are always saved: every change marks the file dirty and a failed write is retried.
local dirty = false
function changed()
	dirty = true
end

local function flush()
	if dirty then
		dirty = not writeConfig(CONFIG_FILE)
		state.saveNote = dirty and (canFile() and "write failed, retrying" or "no file API: settings are not kept") or "saved"
	end
end

---------------------------------------------------------------- lookups from the game's own tables
local function diffNames()
	local names = {}
	for _, diff in ipairs(Story and Story.Diffs or {}) do
		table.insert(names, tostring(diff.name))
	end
	return names
end

local function diffIdOf(name)
	for index, diff in ipairs(Story and Story.Diffs or {}) do
		if tostring(diff.name) == name then
			return index
		end
	end
	return 1
end

local function bannerChoices()
	local names, ids = { "Standard" }, {}
	local now = os.time()
	if Defs and type(Defs.BannerLive) == "function" then
		for _, banner in ipairs(Defs.Banners or {}) do
			local ok, live = pcall(Defs.BannerLive, banner, now)
			if ok and live then
				table.insert(names, tostring(banner.name))
				ids[tostring(banner.name)] = banner.id
			end
		end
	end
	return names, ids
end

local function rarityNames()
	local names = { "Off" }
	for _, rarity in ipairs(Meta and Meta.GearRarities or {}) do
		table.insert(names, tostring(rarity.name))
	end
	return names
end

local function rarityIndexOf(name)
	for index, rarity in ipairs(Meta and Meta.GearRarities or {}) do
		if tostring(rarity.name) == name then
			return index
		end
	end
	return 0
end

local function rushNames()
	local ids = {}
	for _, rush in ipairs(BossRush and BossRush.Rushes or {}) do
		table.insert(ids, tostring(rush.id))
	end
	return ids
end

---------------------------------------------------------------- actions
-- Story: Story("start", stage, diffId) / ("next") / ("retry") / ("leave"), the calls of the stage and result screens.
local function startStage()
	if not (Story and Story.Stage and Story.Count) then
		note("farm", "Story module not found")
		return false
	end
	local stage = math.clamp(math.floor(tonumber(cfg.farmStage) or 1), 1, Story.Count)
	local diff = diffIdOf(cfg.farmDiff)
	if lastData and type(Story.DiffUnlocked) == "function" and type(Story.Unlocked) == "function" and type(Story.Prog) == "function" then
		local okDiff, diffOpen = pcall(Story.DiffUnlocked, lastData, diff)
		if okDiff and not diffOpen then
			note("farm", "difficulty locked")
			return false
		end
		local okStage, stageOpen = pcall(function()
			return Story.Unlocked(Story.Prog(lastData, diff), stage)
		end)
		if okStage and not stageOpen then
			note("farm", "stage " .. stage .. " locked")
			return false
		end
	end
	local result, msg = invoke("Story", "start", stage, diff)
	note("farm", ("start %d: %s"):format(stage, msg), result and result.ok)
	return result ~= nil and result.ok == true
end

-- A plan from Core is sent as one remote call; the answer is noted.
local function runPlan(feature, remoteName, plan)
	if not plan then
		return false
	end
	local result, msg = invoke(remoteName, table.unpack(plan.args, 1, plan.args.n))
	note(feature, plan.label .. ": " .. msg, result and result.ok)
	return result ~= nil and result.ok == true
end

local pending = {} -- per result kind, a newer result cancels the older wait

local function afterDelay(kind, fn)
	pending[kind] = (pending[kind] or 0) + 1
	local ticket = pending[kind]
	task.delay(math.max(0, tonumber(cfg.resultDelay) or 0), function()
		if hub.alive and pending[kind] == ticket then
			guard(kind, fn)
		end
	end)
end

-- The "Battle" RemoteEvent carries (eventName, payload) for every fight event; the game's own handler table reads the
-- same names (0001_Client.lua): storyend, rushwin, rushend, raidend, erushend, secret.
local auto, live -- scheduler (Core.Auto) and LIVE overlay (Core.Live), made once the menu exists
local function onBattle(name, payload)
	if not hub.alive then
		return
	end
	-- windows answered in real time (Boss Rush CONTINUE, team fell TRY AGAIN) before the timed result plans
	if (name == "rushwin" or name == "revive") and auto and auto.onWindow(name, payload) then
		return
	end
	if name == "storyend" then
		local plan = Core.resultPlan(payload, cfg, Story)
		if plan then
			afterDelay("story", function()
				runPlan("result", "Story", plan)
			end)
		elseif auto and auto.active() then
			afterDelay("story", function()
				auto.onBattleEnd("storyend", payload)
			end)
		end
	elseif name == "rushwin" then
		local plan = Core.rushWinPlan(cfg)
		if plan then
			afterDelay("rushwin", function()
				runPlan("rushResult", "Rush", plan)
			end)
		end
	elseif name == "rushend" then
		local plan = Core.rushEndPlan(payload, cfg)
		if plan then
			afterDelay("rushend", function()
				runPlan("rushResult", "Rush", plan)
			end)
		elseif auto and auto.active() then
			afterDelay("rushend", function()
				auto.onBattleEnd("rushend", payload)
			end)
		end
	elseif name == "erushend" then
		local plan = Core.elemEndPlan(payload, cfg)
		if plan then
			afterDelay("elemend", function()
				runPlan("elemResult", "Elem", plan)
			end)
		elseif auto and auto.active() then
			afterDelay("elemend", function()
				auto.onBattleEnd("erushend", payload)
			end)
		end
	elseif name == "raidend" then
		if auto and auto.active() then
			afterDelay("raidend", function()
				auto.onBattleEnd("raidend", payload)
			end)
		end
	elseif name == "secret" then
		local plan = Core.secretPlan(payload, cfg)
		if plan then
			afterDelay("secret", function()
				runPlan("secret", "Secret", plan)
			end)
		end
	end
end

local battle = remote("Battle")
if battle then
	connect(battle.OnClientEvent, onBattle)
else
	fail("Battle", "remote not found")
end

-- Timed starts. The server refuses a start while another fight runs; its answer is shown in the report.
local lastStart = { rush = -1e9, raid = -1e9, elem = -1e9 }

local function modeStep()
	local data = lastData
	if type(data) ~= "table" then
		return
	end
	local now = os.clock()
	if cfg.rushAutoStart and cfg.rushId ~= "" and Core.due(lastStart.rush, now, cfg.modeInterval) then
		lastStart.rush = now
		local rest = 0
		if BossRush and type(BossRush.RestLeft) == "function" then
			local ok, value = pcall(BossRush.RestLeft, data.rushClearAt, serverNow())
			rest = ok and tonumber(value) or 0
		end
		if rest > 0 then
			note("rush", ("resting %ds"):format(math.ceil(rest)))
		else
			local result, msg = invoke("Rush", "start", cfg.rushId)
			note("rush", "start: " .. msg, result and result.ok)
		end
	end
	if cfg.raidAutoStart and cfg.raidBoss ~= "" and Core.due(lastStart.raid, now, cfg.modeInterval) then
		lastStart.raid = now
		local made, msg = invoke("Raid", "create", math.max(1, math.floor(tonumber(cfg.raidDiff) or 1)), cfg.raidBoss)
		if made and made.ok then
			local started, startMsg = invoke("Raid", "start")
			note("raid", "start: " .. startMsg, started and started.ok)
		else
			note("raid", "create: " .. msg)
		end
	end
	if cfg.elemAutoStart and cfg.elemBoss ~= "" and Core.due(lastStart.elem, now, cfg.modeInterval) then
		lastStart.elem = now
		local result, msg = invoke("Elem", "start", cfg.elemBoss)
		note("elem", "start: " .. msg, result and result.ok)
	end
end

-- Rewards: Claim("daily") / ("all") / ("milestone", id) / ("offline") / ("group").
local lastClaim = -1e9

local function claimStep(force)
	local data = lastData
	if type(data) ~= "table" or not Meta or type(Meta.Claimable) ~= "function" then
		note("claim", "no data or Meta.Claimable")
		return 0
	end
	local now = os.clock()
	if not force and not Core.due(lastClaim, now, cfg.claimEvery) then
		return 0
	end
	lastClaim = now
	local okFlags, flags = pcall(Meta.Claimable, data)
	if not okFlags then
		fail("claim flags", flags)
		return 0
	end
	local group = Defs and Defs.Group
	local plan = Core.claimPlan(data, flags, Meta, cfg, type(group) == "table" and group.id ~= 0)
	local done = 0
	for _, item in plan do
		if not hub.alive then
			break
		end
		local result, msg = invoke("Claim", table.unpack(item.args, 1, item.args.n))
		if result and result.ok then
			done += 1
		end
		note("claim", item.label .. ": " .. msg, result and result.ok)
		task.wait(0.35)
	end
	if #plan == 0 then
		note("claim", "nothing to claim")
	end
	return done
end

-- Token shops: TokenShop("buy", shopId, itemId), one item per call.
local function shopStep()
	local data = lastData
	if type(data) ~= "table" or not TokenShop or not Guild or not Tavern or not Meta then
		note("shop", "modules or data missing")
		return 0
	end
	local okWeek, weekKey = pcall(function()
		return Guild.Week(Meta.Day(Tavern.Now()))
	end)
	if not okWeek then
		note("shop", "week key unavailable")
		return 0
	end
	local plan = Core.shopPlan(data, TokenShop, function(shopId, itemId)
		return TokenShop.Left(data, shopId, itemId, weekKey, data.day)
	end, cfg.shopItems)
	local bought = 0
	for _, entry in plan do
		for _ = 1, entry.count do
			if not hub.alive then
				return bought
			end
			local result, msg = invoke("TokenShop", "buy", entry.shop, entry.item)
			note("shop", entry.label .. ": " .. msg, result and result.ok)
			if not (result and result.ok) then
				break
			end
			bought += 1
			task.wait(0.4)
		end
	end
	if #plan == 0 then
		note("shop", "nothing to buy")
	end
	return bought
end

-- Gear: Gear("salvagemany", { ids }) and Gear("upgrade", id).
local function gearStep()
	local data = lastData
	if type(data) ~= "table" or not Meta then
		return false
	end
	local acted = false
	if cfg.gearSell then
		local ids = Core.sellPlan(data, Meta, rarityIndexOf(cfg.sellRarity), 50)
		if #ids > 0 then
			local result, msg = invoke("Gear", "salvagemany", ids)
			note("gear", ("sell %d: %s"):format(#ids, msg), result and result.ok)
			acted = true
			task.wait(0.5)
		end
	end
	if cfg.gearUpgrade then
		local pick = Core.upgradePlan(data, Meta, cfg.keepGems)
		if pick then
			local result, msg = invoke("Gear", "upgrade", pick.id)
			note("gear", ("upgrade %s: %s"):format(tostring(pick.id), msg), result and result.ok)
			acted = true
		end
	end
	return acted
end

-- Levelling: Level("scroll", charKey, scrollId, 1). The game patches its own data from the answer; so do we.
local function levelStep()
	local data = lastData
	if type(data) ~= "table" or not Defs or not Balance then
		return false
	end
	local plan = Core.levelPlan(data, Defs.LevelOf, Balance.Scrolls, cfg.scrollPref)
	if not plan then
		return false
	end
	local result, msg = invoke("Level", "scroll", plan.charKey, plan.scrollId, plan.count)
	note("level", ("%s %s: %s"):format(tostring(plan.charKey), tostring(plan.scrollId), msg), result and result.ok)
	if result and result.ok then
		data.lv = type(data.lv) == "table" and data.lv or {}
		data.cxp = type(data.cxp) == "table" and data.cxp or {}
		data.lv[plan.charKey] = result.lv
		data.cxp[plan.charKey] = (result.cxp or 0) > 0 and result.cxp or nil
		data.scrolls = type(result.scrolls) == "table" and result.scrolls or data.scrolls
	end
	return result ~= nil and result.ok == true
end

-- Summon: UI.DoRoll(count, bannerId, free) is the game's own roll; it keeps its checks, animation and result screen.
local nextSummon, nextFree, nextHatch = 0, 0, 0
local bannerNames, bannerIds = bannerChoices()
local bannerDefs = {} -- forward: filled once Defs.Banners is iterated below; summonStep closes over this table so later writes land.

local function summonStep()
	local data = lastData
	if type(data) ~= "table" or not UI or type(UI.DoRoll) ~= "function" or not Defs then
		return false
	end
	local now = os.clock()
	local acted = false
	if cfg.freeSummon and now >= nextFree then
		local okLeft, left = pcall(Defs.FreeLeft, data, serverNow())
		if okLeft and (tonumber(left) or 1) <= 0 then
			nextFree = now + 10
			local ok, accepted = pcall(UI.DoRoll, 10, nil, "free")
			note("summon", "free summon: " .. tostring(ok and accepted or false), ok and accepted)
			acted = true
		end
	end
	if cfg.autoSummon then
		local targets = cfg.summonTargets
		if type(targets) == "table" and next(targets) ~= nil then
			local owned = type(data.owned) == "table" and data.owned or {}
			local banner = bannerDefs[cfg.summonBanner]
			local featured = {}
			for _, id in ipairs(banner and banner.featured or {}) do featured[id] = true end
			local pickFeatured = nil
			for id in targets do
				local num = tonumber(id) or id
				if featured[num] then
					if owned[num] == true then
						nextSummon = now + 10
						note("summon", "target owned on this banner: " .. tostring(unitName(num)), true)
						return acted
					end
					pickFeatured = num
					break
				end
			end
			if not pickFeatured then
				nextSummon = now + 5
				note("summon", "waiting for a ticked unit to be featured on this banner", false)
				return acted
			end
		end
		local count = Core.summonCount(cfg.summonCount)
		local tier = BannerUI and type(BannerUI.Tier) == "function" and BannerUI.Tier() or nil
		local okCost, cost = pcall(Defs.SummonCost, data, count, nil, tier)
		if okCost and Core.summonReady(data, cost, now, nextSummon, cfg.summonReserve) then
			local banner = cfg.summonBanner ~= "Standard" and bannerIds[cfg.summonBanner] or nil
			local ok, accepted = pcall(UI.DoRoll, count, banner)
			local wait = tonumber(Defs.SummonWait and Defs.SummonWait(count)) or 2
			nextSummon = now + wait + 0.5
			if not (ok and accepted) then
				nextSummon = now + 5
			end
			note("summon", ("x%d %s: %s"):format(count, cfg.summonBanner, tostring(ok and accepted or false)), ok and accepted)
			acted = true
		end
	end
	return acted
end

-- Eggs: PetsUI.Hatch(count, "egg"), the hatch button of the pets menu.
local function hatchStep()
	local data = lastData
	if type(data) ~= "table" or not Pets or not PetsUI or type(PetsUI.Hatch) ~= "function" then
		return false
	end
	local now = os.clock()
	if now < nextHatch then
		return false
	end
	local okEggs, eggs = pcall(Pets.Eggs, data, "egg")
	if not okEggs or (tonumber(eggs) or 0) < 1 then
		return false
	end
	local count = math.min(math.floor(eggs), tonumber(Pets.HatchMany) or 10)
	local okRoom, room = pcall(Pets.Room, data)
	if okRoom and (tonumber(room) or 0) < count then
		count = math.floor(tonumber(room) or 0)
	end
	if count < 1 then
		note("hatch", "pet storage full")
		nextHatch = now + 10
		return false
	end
	nextHatch = now + 4
	local ok, why = pcall(PetsUI.Hatch, count, "egg")
	note("hatch", ("%d eggs: %s"):format(count, ok and "sent" or tostring(why)), ok)
	return ok
end

-- Spare pets: Pet("extras"). The game lists the spares itself (Pets.Extras) and patches its data from the answer.
local nextExtras, nextTavern, nextBoss, nextAwaken, nextCrest = 0, 0, 0, 0, 0
local crestDone = false
local lastBossTry = -1e9

local function extrasStep()
	local data = lastData
	if type(data) ~= "table" or not Pets or type(Pets.Extras) ~= "function" then
		note("extras", "Pets.Extras not found")
		return false
	end
	local now = os.clock()
	if now < nextExtras then
		return false
	end
	nextExtras = now + 10
	local ok, list, gems = pcall(Pets.Extras, data)
	if not ok or not Core.extrasReady(list) then
		return false
	end
	local result, msg = invoke("Pet", "extras")
	note("extras", ("%d spare pets: %s"):format(#list, msg), result and result.ok)
	if result and result.ok and type(data.petBag) == "table" then
		for _, id in ipairs(list) do
			data.petBag[id] = nil
		end
		data.gems = (tonumber(data.gems) or 0) + (tonumber(result.gems) or tonumber(gems) or 0)
	end
	return result ~= nil and result.ok == true
end

-- Best pet: Pet("equip", id) is the equip button of the pets menu (0056_PetsUI.lua, Equip); the game then sets data.petId.
local nextBestPet, nextBestTeam, lastTeamTry = 0, 0, ""

local function petRows(data)
	local rows = {}
	if not Pets or type(data.petBag) ~= "table" then
		return rows
	end
	for id, item in data.petBag do
		if type(item) == "table" then
			local okDef, def = pcall(Pets.Def, item.k)
			if okDef and type(def) == "table" then
				local okMult, mult = pcall(Pets.Mult, item.st, item.sh ~= nil)
				local okQuality, quality = pcall(Pets.Quality, item.k, item.s)
				table.insert(rows, { id = id, stars = tonumber(item.st) or 0, rarity = tonumber(def.rarity) or 0, mult = okMult and mult or 1, quality = okQuality and quality or 0 })
			end
		end
	end
	return rows
end

local function bestPetStep(force)
	if not premiumOn() then
		note("bestPet", "Premium key required")
		return false
	end
	local data = lastData
	if type(data) ~= "table" or not Pets then
		note("bestPet", "Pets module not found")
		return false
	end
	local now = os.clock()
	if not force and now < nextBestPet then
		return false
	end
	nextBestPet = now + 5
	local plan = Core.petPlan(data.petId, petRows(data))
	if not plan then
		note("bestPet", "best pet already worn")
		return false
	end
	local result, msg = invoke("Pet", "equip", plan.id)
	note("bestPet", ("equip %s: %s"):format(tostring(plan.id), msg), result and result.ok)
	if result and result.ok then
		data.petId = plan.id
		if PetsUI and type(PetsUI.Refresh) == "function" then
			guard("refresh pets", PetsUI.Refresh)
		end
	else
		nextBestPet = now + 30
	end
	return result ~= nil and result.ok == true
end

-- Best team: the unit picker fires the SetTeam event with the whole list of unit ids (0074_UI.lua, CommitTeam); TeamSize = 4.
-- Power = Meta.Power(Meta.FighterStats(data, id, nil, nil, Meta.TeamBonusOf(data)[id])), the sum TeamPower is made of.
local function teamRows(data)
	local rows = {}
	if not (Meta and Defs and type(Defs.Chars) == "table" and type(data.owned) == "table") then
		return rows
	end
	local okBonus, bonus = pcall(Meta.TeamBonusOf, data)
	bonus = okBonus and type(bonus) == "table" and bonus or {}
	for id, have in data.owned do
		if have and Defs.Chars[id] then
			local okStats, stats = pcall(Meta.FighterStats, data, id, nil, nil, bonus[id])
			local okPower, power = false, nil
			if okStats then
				okPower, power = pcall(Meta.Power, stats)
			end
			if okPower and tonumber(power) then
				table.insert(rows, { id = id, power = tonumber(power) })
			end
		end
	end
	return rows
end

local function bestTeamStep(force)
	if not premiumOn() then
		note("bestTeam", "Premium key required")
		return false
	end
	local data = lastData
	if type(data) ~= "table" or not Meta then
		note("bestTeam", "Meta module not found")
		return false
	end
	local now = os.clock()
	if not force and now < nextBestTeam then
		return false
	end
	nextBestTeam = now + 15
	local blocked = nil
	if Tavern and type(Tavern.IsAway) == "function" then
		blocked = function(id)
			local ok, away = pcall(Tavern.IsAway, data, id)
			return ok and away == true
		end
	end
	local best = Core.bestTeam(teamRows(data), tonumber(Defs and Defs.TeamSize) or 4, blocked)
	local plan = Core.teamPlan(type(data.team) == "table" and data.team or {}, best)
	if not plan then
		note("bestTeam", #best == 0 and "no unit data" or "best team already on")
		return false
	end
	local signature = table.concat(plan.team, ",")
	if not force and signature == lastTeamTry then
		return false
	end
	lastTeamTry = signature
	local event = remote("SetTeam")
	if not event then
		note("bestTeam", "SetTeam remote not found")
		return false
	end
	local ok, why = pcall(function()
		event:FireServer(plan.team)
	end)
	if not ok then
		fail("SetTeam", why)
		note("bestTeam", "SetTeam failed")
		return false
	end
	data.team = table.clone(plan.team)
	if type(data.teams) == "table" then
		data.teams[data.teamSlot or 1] = table.clone(plan.team)
	end
	note("bestTeam", "team set: " .. signature, true)
	return true
end

-- Tavern send: Tavern("send", mission.idx, party) and Tavern("reroll") (0070_TavernUI.lua). The board is
-- Tavern.Board(userId, day, rerolls) with (day, rerolls, took) = Tavern.Today(data); free slots = SlotCount - Runs.
-- Defaults I chose: longest unsent mission first, party = the weakest units that meet every requirement, never a unit of the
-- worn team or one already away, free reroll only when nothing on the board can be staffed.
local later = { send = 0, ramen = 0, fuse = 0, bag = 0, guild = 0 }

local function tavernSendStep(force)
	if not premiumOn() then
		note("tavernSend", "Premium key required")
		return false
	end
	local data = lastData
	if type(data) ~= "table" or not (Tavern and Tavern.Board and Tavern.Today and Tavern.Runs and Tavern.SlotCount and Tavern.Met and Tavern.Fits) then
		note("tavernSend", "Tavern module not found")
		return false
	end
	local now = os.clock()
	if not force and now < later.send then
		return false
	end
	later.send = now + 20
	local okNow, tavernNow = pcall(Tavern.Now)
	tavernNow = okNow and tavernNow or nil
	local okToday, day, rerolls, took = pcall(Tavern.Today, data, tavernNow)
	if not okToday then
		note("tavernSend", "Tavern.Today failed")
		return false
	end
	local free = tonumber(Tavern.SlotCount(data)) or 0
	for _, run in ipairs(Tavern.Runs(data, tavernNow)) do
		if run.i <= Tavern.SlotCount(data) then
			free -= 1
		end
	end
	local okBoard, board = pcall(Tavern.Board, player.UserId, day, rerolls)
	if not okBoard then
		note("tavernSend", "Tavern.Board failed")
		return false
	end
	local worn = {}
	for _, id in ipairs(type(data.team) == "table" and data.team or {}) do
		worn[id] = true
	end
	local rows = teamRows(data)
	table.sort(rows, function(a, b)
		if a.power ~= b.power then
			return a.power < b.power
		end
		return tostring(a.id) < tostring(b.id)
	end)
	local candidates = {}
	for _, row in rows do
		local okAway, away = pcall(Tavern.IsAway, data, row.id)
		if not worn[row.id] and not (okAway and away) then
			table.insert(candidates, row.id)
		end
	end
	local function try(mission)
		local okParty, party = pcall(Core.tavernParty, mission, candidates, Tavern.Fits, function(list)
			return Tavern.Met(data, mission, list)
		end)
		return okParty and party or nil
	end
	local mission, party = Core.tavernChoice(board, took, free, try)
	if mission then
		local result, msg = invoke("Tavern", "send", mission.idx, party)
		note("tavernSend", ("send %s (%dh): %s"):format(tostring(mission.name), tonumber(mission.hours) or 0, msg), result and result.ok)
		later.send = now + (result and result.ok and 3 or 30)
		return result ~= nil and result.ok == true
	end
	if cfg.tavernReroll and free > 0 then
		local unsent = 0
		for _, entry in ipairs(board) do
			if not (type(took) == "table" and took[tostring(entry.idx)]) then
				unsent += 1
			end
		end
		if Core.tavernReroll(rerolls, Tavern.FreeRerolls, false, unsent) then
			local result, msg = invoke("Tavern", "reroll")
			note("tavernSend", "free reroll: " .. msg, result and result.ok)
			later.send = now + (result and result.ok and 3 or 60)
			return result ~= nil and result.ok == true
		end
	end
	note("tavernSend", free > 0 and "no mission can be staffed" or "no free slot")
	return false
end

-- Ramen: Ramen("cook", mealId, qty) and Ramen("eat", mealId, replace) (0060_RamenUI.lua). Eats when no meal is active,
-- cooks first when the bag has none (up to ramenCook, never more than the ingredients allow).
local function ramenStep(force)
	if not premiumOn() then
		note("ramen", "Premium key required")
		return false
	end
	local data = lastData
	if type(data) ~= "table" or not (Ramen and Ramen.Meal and Ramen.Food and Ramen.MaxCook) then
		note("ramen", "Ramen module not found")
		return false
	end
	local now = os.clock()
	if not force and now < later.ramen then
		return false
	end
	later.ramen = now + 10
	local okMeal, meal = pcall(Ramen.Meal, data)
	local plan = Core.ramenPlan({
		active = okMeal and meal ~= nil and meal ~= false,
		food = Ramen.Food(data, cfg.ramenMeal),
		maxCook = Ramen.MaxCook(data, cfg.ramenMeal),
	}, cfg)
	if not plan then
		note("ramen", (okMeal and meal) and "a meal is active" or "nothing to eat or cook")
		return false
	end
	local result, msg = invoke("Ramen", table.unpack(plan.args, 1, plan.args.n))
	note("ramen", ("%s %s: %s"):format(plan.action, tostring(cfg.ramenMeal), msg), result and result.ok)
	later.ramen = now + (result and result.ok and 3 or 30)
	return result ~= nil and result.ok == true
end

-- Pet fusing: Pet("fuse", targetId, fodderId); the game then runs Pets.Fuse on its own data (0056_PetsUI.lua, Fuse).
local function fuseStep(force)
	if not premiumOn() then
		note("fuse", "Premium key required")
		return false
	end
	local data = lastData
	if type(data) ~= "table" or not (Pets and Pets.Fodder and Pets.Fuse) then
		note("fuse", "Pets.Fodder not found")
		return false
	end
	local now = os.clock()
	if not force and now < later.fuse then
		return false
	end
	later.fuse = now + 5
	local plan = Core.fusePlan(petRows(data), function(id)
		local ok, fodder = pcall(Pets.Fodder, data, id)
		return ok and fodder or nil
	end, tonumber(Pets.MaxStars) or 5)
	if not plan then
		note("fuse", "nothing to fuse")
		return false
	end
	local result, msg = invoke("Pet", "fuse", plan.target, plan.fodder)
	note("fuse", ("fuse %s + %s: %s"):format(tostring(plan.target), tostring(plan.fodder), msg), result and result.ok)
	if result and result.ok then
		pcall(Pets.Fuse, data, plan.target, plan.fodder)
		if PetsUI and type(PetsUI.Refresh) == "function" then
			guard("refresh pets", PetsUI.Refresh)
		end
		later.fuse = now + 1
	else
		later.fuse = now + 30
	end
	return result ~= nil and result.ok == true
end

-- Loot bags: Guild("openbag") / WorldBoss("openbag"), one of each per round while the bag count is above 0.
local function bagStep(force)
	if not premiumOn() then
		note("bags", "Premium key required")
		return 0
	end
	local data = lastData
	if type(data) ~= "table" or not (Pets and Pets.Eggs) then
		note("bags", "Pets.Eggs not found")
		return 0
	end
	local now = os.clock()
	if not force and now < later.bag then
		return 0
	end
	later.bag = now + 5
	local okLoot, loot = pcall(Pets.Eggs, data, "lootbag")
	local okWb, wb = pcall(Pets.Eggs, data, "wbbag")
	local opened = 0
	for _, item in ipairs(Core.bagPlan(okLoot and loot or 0, okWb and wb or 0)) do
		local result, msg = invoke(item.remote, "openbag")
		note("bags", item.label .. ": " .. msg, result and result.ok)
		if result and result.ok then
			opened += 1
			later.bag = now + 2
		else
			later.bag = now + 30
		end
	end
	return opened
end

-- Guild: Guild("checkin"), Guild("claim"), Guild("bossclaim"); tried every 5 minutes, refusals (no guild, already done) are noted.
local function guildStep(force)
	if not premiumOn() then
		note("guild", "Premium key required")
		return 0
	end
	if not remote("Guild") then
		note("guild", "Guild remote not found")
		return 0
	end
	local now = os.clock()
	if not force and now < later.guild then
		return 0
	end
	later.guild = now + 300
	local done, lines = 0, {}
	for _, action in ipairs(Core.GUILD_CALLS) do
		local result, msg = invoke("Guild", action)
		table.insert(lines, action .. " " .. msg)
		if result and result.ok then
			done += 1
			counts.guild = (counts.guild or 0) + 1
		end
	end
	notes.guild = table.concat(lines, " | "):sub(1, 120)
	return done
end

-- Tavern: Tavern("collect", slotKey) for every finished expedition.
local function tavernStep()
	local data = lastData
	if type(data) ~= "table" or not Tavern or type(Tavern.Runs) ~= "function" then
		note("tavern", "Tavern.Runs not found")
		return 0
	end
	local now = os.clock()
	if now < nextTavern then
		return 0
	end
	nextTavern = now + 15
	local ok, runs = pcall(Tavern.Runs, data)
	if not ok then
		return 0
	end
	local done = 0
	for _, plan in Core.tavernPlan(runs) do
		local result, msg = invoke("Tavern", table.unpack(plan.args, 1, plan.args.n))
		note("tavern", plan.label .. ": " .. msg, result and result.ok)
		if result and result.ok then
			done += 1
		end
		task.wait(0.4)
	end
	return done
end

-- World boss: WorldBoss("fight") while he is up (Shared.WorldBoss.Up(Tavern.Now())).
local function worldBossStep()
	if not WorldBoss or not Tavern or type(WorldBoss.Up) ~= "function" then
		note("worldboss", "WorldBoss module not found")
		return false
	end
	local okUp, up = pcall(function()
		return WorldBoss.Up(Tavern.Now())
	end)
	local now = os.clock()
	if not (okUp and Core.worldBossReady(up, now, lastBossTry, 20)) then
		return false
	end
	lastBossTry = now
	local result, msg = invoke("WorldBoss", "fight")
	note("worldboss", "fight: " .. msg, result and result.ok)
	return result ~= nil and result.ok == true
end

-- Awakening: Evolve(charKey) once Defs.CanAwaken says yes; Evolve(charKey, "craftmedal") when the medal can be made with ore.
local function awakenStep()
	local data = lastData
	if type(data) ~= "table" or not Defs or type(Defs.CanAwaken) ~= "function" then
		return false
	end
	local now = os.clock()
	if now < nextAwaken then
		return false
	end
	nextAwaken = now + 5
	local plan = Core.awakenPlan(data, Defs.CanAwaken, Defs.MedalCraftCost, cfg)
	if not plan then
		return false
	end
	local result, msg = invoke("Evolve", table.unpack(plan.args, 1, plan.args.n))
	note("awaken", plan.label .. ": " .. msg, result and result.ok)
	return result ~= nil and result.ok == true
end

-- Crest roll for the fighter in team slot N until the chosen rarity: Crest("auto", { charKey, rarityIndex }), a pending
-- result is settled with Crest("replace") when it is at least as rare as the old crest, else Crest("keep").
local function crestRank(id)
	local def = Crests and Crests.Defs and id ~= nil and Crests.Defs[id] or nil
	return def and def.r or nil
end

local function crestStep()
	local data = lastData
	if crestDone or type(data) ~= "table" or not Crests or type(data.team) ~= "table" then
		return false
	end
	local now = os.clock()
	if now < nextCrest then
		return false
	end
	nextCrest = now + 0.6
	local charKey = data.team[tonumber(cfg.crestSlot) or 1]
	local names = {}
	for _, rarity in ipairs(Crests.Rarities or {}) do
		table.insert(names, tostring(rarity.name))
	end
	local rarity = Core.crestRarityIndex(names, cfg.crestRarity)
	if not charKey or not rarity then
		note("crest", "pick a team slot with a fighter and a rarity")
		return false
	end
	if (tonumber(data.crestTokens) or 0) - (tonumber(Crests.RollCost) or 1) < (tonumber(cfg.crestReserve) or 0) then
		note("crest", "tokens at the reserve")
		return false
	end
	local result, msg = invoke("Crest", "auto", { charKey, rarity })
	if not (result and result.ok and type(result.res) == "table") then
		note("crest", "auto: " .. msg)
		nextCrest = now + 5
		return false
	end
	local res = result.res
	local decision = Core.crestDecision(res, crestRank)
	if decision then
		local settled, settleMsg = invoke("Crest", decision)
		note("crest", decision .. ": " .. settleMsg, settled and settled.ok)
		if decision == "replace" and settled and settled.ok then
			data.crests = type(data.crests) == "table" and data.crests or {}
			data.crests[charKey] = res.crest
		end
	elseif res.crest ~= nil and not res.pending and type(data.crests) == "table" then
		data.crests[charKey] = res.crest
	end
	data.crestTokens = math.max(0, (tonumber(data.crestTokens) or 0) - (tonumber(Crests.RollCost) or 1))
	note("crest", ("rolled %s hit=%s out=%s"):format(tostring(res.crest), tostring(res.hit), tostring(res.out)), true)
	if res.hit or res.out then
		crestDone = true
	end
	return true
end

---------------------------------------------------------------- probes and actions
-- Asks the server for x3 speed and reports what its next data push says. Needs a data push to answer.
local function probeSpeed()
	local seq = state.dataPushes
	if not sendSetting("speed", 3) then
		state.probeNote = "Setting remote not found"
		return state.probeNote
	end
	local deadline = os.clock() + 6
	while hub.alive and state.dataPushes == seq and os.clock() < deadline do
		task.wait(0.25)
	end
	if state.dataPushes == seq then
		state.probeNote = "x3 requested, the server sent no data back within 6 s: unknown"
	else
		local speed = type(lastData) == "table" and tonumber(lastData.speed) or nil
		if speed == 3 then
			state.probeNote = "x3 requested, the server's data says speed=3: accepted"
		else
			state.probeNote = "x3 requested, the server's data says speed=" .. tostring(speed) .. ": the server keeps its own limit"
		end
	end
	return state.probeNote
end

local function redeemCode(text)
	local clean = Core.codeText(text)
	if not clean then
		state.codeNote = "type a code first"
		return state.codeNote
	end
	local func = remote("Code")
	if not func then
		state.codeNote = "Code remote not found"
		return state.codeNote
	end
	local ok, result = pcall(function()
		return func:InvokeServer(clean)
	end)
	if not ok or type(result) ~= "table" then
		state.codeNote = "no answer from the server"
	elseif result.ok then
		local reward = type(result.reward) == "table" and result.reward or {}
		state.codeNote = ("%s redeemed: gems %s, ore %s, crest tokens %s"):format(clean, tostring(reward.gems or 0), tostring(reward.ore or 0), tostring(reward.crest or 0))
	else
		state.codeNote = clean .. ": " .. tostring(result.msg or "refused")
	end
	return state.codeNote
end

local function queueReload()
	local queue = env.queue_on_teleport or env.queueonteleport or queue_on_teleport
	if cfg.autoExecute and type(queue) == "function" and not SCRIPT_URL:find("@@") then
		pcall(queue, 'loadstring(game:HttpGet("' .. SCRIPT_URL .. '"))()')
	end
end

local function teleport(jobId)
	writeConfig(CONFIG_FILE)
	local ok, why = pcall(function()
		if jobId then
			TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, player)
		else
			TeleportService:Teleport(game.PlaceId, player)
		end
	end)
	if not ok then
		fail("teleport", why)
	end
end

local function serverHop()
	local ok, data = pcall(function()
		return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=50"))
	end)
	for _, server in ok and type(data) == "table" and data.data or {} do
		if server.id ~= game.JobId and (server.playing or 0) < (server.maxPlayers or 0) then
			teleport(server.id)
			return
		end
	end
	hub.notify("Server Hop", "No open server found")
end

---------------------------------------------------------------- status texts
local FEATURES = { "kaitun", "trade", "farm", "result", "rushResult", "elemResult", "rush", "raid", "elem", "secret", "worldboss", "summon", "hatch", "extras", "claim", "tavern", "shop", "gear", "level", "awaken", "crest", "bestPet", "bestTeam", "tavernSend", "ramen", "fuse", "bags", "guild" }

local function featureLines(list)
	local lines = {}
	for _, feature in list do
		table.insert(lines, ("%s: %s (%d ok)"):format(feature, notes[feature] or "-", counts[feature] or 0))
	end
	return table.concat(lines, "\n")
end

local function passLines()
	local lines = {}
	for _, pass in Core.PASSES do
		local real = Core.realOwned(lastData, pass.key, memo)
		local label
		if forcedNow[pass.key] then
			label = real and "owned for real" or "unlocked here"
		else
			label = real and "owned for real" or "locked"
		end
		table.insert(lines, ("%s: %s"):format(pass.name, label))
	end
	return table.concat(lines, "\n")
end

local function dataLine()
	if type(lastData) ~= "table" then
		return "Data: none yet (" .. state.dataSource .. ")"
	end
	local opts = type(lastData.opts) == "table" and lastData.opts or {}
	return ("Data: speed=%s auto=%s story=%s raid=%s skipSummon=%s hide=%s waveReset=%s gems=%s"):format(
		tostring(lastData.speed), tostring(lastData.auto), tostring(lastData.storyAuto), tostring(lastData.raidAuto),
		tostring(opts.skipSummon), tostring(opts.hideSummon), tostring(opts.waveReset), tostring(lastData.gems))
end

local function settingsLine()
	local parts = {}
	for key, s in gate.keys do
		table.insert(parts, ("%s sent=%d%s"):format(key, s.sends, s.refused and " REFUSED" or ""))
	end
	table.sort(parts)
	return #parts > 0 and table.concat(parts, " | ") or "nothing wanted"
end

local function autoLine()
	if not auto then
		return "Auto: not started"
	end
	return ("Auto: now=%s plan=%s kaitun=%s style=%s slice=%s power=%s | Windows: continue=%d tryAgain=%d | Trade: mode=%s %s done=%d accepted=%d added=%d | Live=%s"):format(
		tostring(auto.activity), tostring(auto.why), tostring(auto.kaitunOn()), tostring(cfg.kaitunStyle), tostring(auto.slice),
		Core.Auto.short(auto.power), auto.windows.rush, auto.windows.revive, tostring(cfg.tradeMode),
		tostring(auto.trade.status), auto.trade.done, auto.trade.accepted, auto.trade.adds, tostring(live ~= nil and live.shown))
end

local function report()
	return table.concat({
		"Null Core - Anime Pixel Legends v2",
		"Place=" .. game.PlaceId .. " Game=" .. tostring(game.GameId) .. " Status=" .. state.status,
		"Modules: Defs=" .. tostring(Defs ~= nil) .. " Meta=" .. tostring(Meta ~= nil) .. " Story=" .. tostring(Story ~= nil) .. " TokenShop=" .. tostring(TokenShop ~= nil)
			.. " Balance=" .. tostring(Balance ~= nil) .. " Pets=" .. tostring(Pets ~= nil) .. " UI=" .. tostring(UI ~= nil) .. " PetsUI=" .. tostring(PetsUI ~= nil)
			.. " Crests=" .. tostring(Crests ~= nil) .. " WorldBoss=" .. tostring(WorldBoss ~= nil) .. " Tavern=" .. tostring(Tavern ~= nil)
			.. " BannerUI=" .. tostring(BannerUI ~= nil) .. " Battle=" .. tostring(battle ~= nil) .. " Remotes=" .. tostring(Remotes ~= nil),
		"Hooks: " .. state.uiNote .. " | " .. state.defsNote .. " | " .. state.clockNote .. " | clientSpeed=" .. tostring(cfg.clientSpeed),
		"DataSource=" .. state.dataSource .. " Pushes=" .. state.dataPushes .. " Marked=" .. state.injected .. " Restored=" .. state.restored,
		"Passes forced=" .. table.concat((function()
			local keys = {}
			for key in forcedNow do
				table.insert(keys, key)
			end
			table.sort(keys)
			return keys
		end)(), ","),
		dataLine(),
		"Settings: " .. settingsLine(),
		featureLines(FEATURES),
		"Probe: " .. state.probeNote,
		"Code: " .. state.codeNote,
		"Errors=" .. state.errors .. " Last=" .. state.lastError,
		"Tier=" .. (hub.premium and hub.premium.tier or "-"),
		autoLine(),
		"Config=" .. state.saveNote,
		"On=" .. table.concat(Core.enabled(cfg), ","),
	}, "\n")
end

---------------------------------------------------------------- GUI
local window = Renderer:CreateWindow({
	Title = "NC HUB",
	Description = "Null Core · " .. GAME_NAME,
	Icon = (StudioTab.ResolveDevilLogo and StudioTab.ResolveDevilLogo(env)) or (Renderer.ResolveNullCoreLogo and Renderer.ResolveNullCoreLogo(env)) or "",
	GuiName = "NullCoreR1n",
	SettingsFile = FOLDER .. "/window.json",
	SaveSettings = false,
})
hub.window = window
hub.badge = Core.Premium.badge(window, hub.premium)

function hub.notify(title, text)
	local lang = hub.lang
	if lang then
		title, text = lang.tr(title), lang.tr(text)
	end
	pcall(window.Notify, window, { Title = title, Description = text })
end

local function copy(text)
	if setclipboard then
		pcall(setclipboard, text)
	else
		print(text)
	end
end

local targetJob = ""
StudioTab.Mount(window, {
	universeId = (type(game.GameId) == "number" and game.GameId > 0) and game.GameId or nil,
	placeId = game.PlaceId,
	gameName = GAME_NAME,
	discordUrl = "https://discord.gg/Rrxfba6w5w",
	websiteUrl = "https://devil-hub.dev",
	defaultJobId = "",
	aboutText = "Anime Pixel Legends v12",
	getModeBadge = function()
		return state.status:upper()
	end,
	getSubLine = function()
		return ("%d switches on · gems %s"):format(#Core.enabled(cfg), type(lastData) == "table" and tostring(lastData.gems) or "-")
	end,
	getStatsText = function()
		return ("Summons %d  ·  Claims %d  ·  Results %d  ·  Upgrades %d"):format(counts.summon or 0, counts.claim or 0, counts.result or 0, (counts.gear or 0) + (counts.level or 0))
	end,
	onRejoin = function()
		teleport(game.JobId)
	end,
	onServerHop = serverHop,
	onCopyReport = function()
		copy(report())
		hub.notify("Report", "Copied diagnostic report")
	end,
	onJobIdChanged = function(v)
		targetJob = tostring(v or ""):gsub("%s+", "")
	end,
	onJoinJobId = function()
		if targetJob == "" then
			hub.notify("Join Job ID", "Paste a Job ID first")
		else
			teleport(targetJob)
		end
	end,
})

local controls = hub.controls
local effects = {}

local function assign(key, value)
	cfg[key] = value
	if key == "crestOn" or key == "crestSlot" or key == "crestRarity" then
		crestDone = false
	end
	changed()
	if effects[key] then
		effects[key](value)
	end
end

local setControl
local function toggle(box, key, name)
	local gated = Core.Premium.isLocked(key)
	controls[key] = box:AddToggle({ Name = gated and name .. " [Premium]" or name, Default = cfg[key], Callback = function(v)
		if v == true and gated and not premiumOn() then
			setControl(key, false)
			hub.notify("Premium only", name .. " needs a premium key.")
			return
		end
		assign(key, v == true)
	end })
end

local function dropdown(box, key, name, options)
	if #options == 0 then
		return
	end
	local default = table.find(options, cfg[key]) and cfg[key] or options[1]
	if cfg[key] ~= default then
		cfg[key] = default
	end
	controls[key] = box:AddDropdown({ Name = name, Options = options, Default = default, Callback = function(v)
		if type(v) == "table" then
			v = v[1]
		end
		if v ~= nil then
			assign(key, tostring(v))
		end
	end })
end

local function input(box, key, name, placeholder)
	controls[key] = box:AddInput({ Name = name, Placeholder = placeholder or "", Default = tostring(cfg[key]), Callback = function(v)
		if type(cfg[key]) == "number" then
			assign(key, math.max(0, tonumber(v) or 0))
		else
			assign(key, tostring(v or ""))
		end
	end })
end

local function slider(box, key, name, min, max, step)
	controls[key] = box:AddSlider({ Name = name, Min = min, Max = max, Increment = step or 1, Default = math.clamp(tonumber(cfg[key]) or min, min, max), Callback = function(v)
		assign(key, tonumber(v) or min)
	end })
end

local function button(box, name, fn)
	box:AddButton({ Name = name, Callback = function()
		task.spawn(function()
			local ok, why = pcall(fn)
			if not ok then
				fail(name, why)
				hub.notify(name, "Failed: " .. tostring(why):sub(1, 90))
			end
		end)
	end })
end

local function tab(id, title, icon, left, right)
	local t = window:AddTab({ Id = id, Title = title, Icon = icon })
	return t:AddSection({ Name = left, Column = 1 }), t:AddSection({ Name = right, Column = 2 }), t
end

local boxes = {}
local views = {}
local function pictures(box, height, opts, source)
	local list = Visual.list(box:AddCustom({ Height = height, Boxed = true }), opts)
	table.insert(views, { name = opts.empty, run = function()
		list.update(source())
	end })
end

local function bannerCard(box, source)
	local show = Visual.banner(box:AddCustom({ Height = 164, Boxed = true }))
	table.insert(views, { name = "banner", run = function()
		show(source())
	end })
end

setControl = function(key, value)
	local control = controls[key]
	if control then
		pcall(control.Set, control, value, true)
	end
	changed()
end

-- a changed pass switch re-marks the data and redraws the menus
local function passChanged()
	recomputeForced()
	task.spawn(function()
		guard("refreshMenus", refreshMenus)
		if cfg.notifyUnlock then
			local n = 0
			for _ in forcedNow do
				n += 1
			end
			hub.notify("Game Passes", n .. " / " .. #Core.PASSES .. " unlocked on this screen")
		end
	end)
end
effects.passesOn = passChanged
for _, pass in Core.PASSES do
	effects[Core.passKey(pass)] = passChanged
end
effects.clientSpeed = applyClock

-- Pictures come from the game's own Assets module (0010_Assets.lua): Assets.Id(key) is the image id of a whole picture, icons
-- that live on a shared sheet are cut out with Assets.UIIcon(name) = offset, size, sheet key. A missing picture is just no image.
local function artOf(key)
	if Assets and type(Assets.Id) == "function" and type(key) == "string" and key ~= "" then
		local ok, id = pcall(Assets.Id, key)
		if ok and type(id) == "string" and id ~= "" then
			return id
		end
	end
	return nil
end

local function iconOf(name)
	local whole = artOf(name)
	if whole then
		return whole, nil
	end
	if Assets and type(Assets.UIIcon) == "function" and type(name) == "string" and name ~= "" then
		local ok, offset, size, sheet = pcall(Assets.UIIcon, name)
		local id = ok and artOf(sheet) or nil
		if id and typeof(offset) == "Vector2" and typeof(size) == "Vector2" then
			return id, { offset.X, offset.Y, size.X, size.Y }
		end
	end
	return nil, nil
end

-- A character's picture key lives on its forms (Defs.Chars[id].base.img = id, .evolved.img = id .. "_evo"; Defs.Form picks one),
-- never on the character itself. When `evolved` is true, prefer evolved form art; otherwise prefer base form art.
local function unitArt(id, evolved)
	local def = Defs and type(Defs.Chars) == "table" and Defs.Chars[id] or nil
	local first = evolved and (def and def.evolved) or (def and def.base)
	local second = evolved and (def and def.base) or (def and def.evolved)
	local key = type(first) == "table" and first.img or nil
	local image = artOf(key)
	if not image and type(second) == "table" then
		key = second.img
		image = artOf(key)
	end
	local zoom = image and Assets and type(Assets.SpriteZoom) == "table" and Assets.SpriteZoom[key] or nil
	return image, type(zoom) == "table" and { zoom[1], zoom[2], zoom[3], zoom[4] } or nil
end

local function unitColor(id)
	local def = Defs and type(Defs.Chars) == "table" and Defs.Chars[id] or nil
	local rank = def and Defs.StarRanks and Defs.StarRanks[def.rarity] or nil
	return rank and typeof(rank.color) == "Color3" and rank.color or Visual.ACCENT
end

local function unitName(id)
	local def = Defs and type(Defs.Chars) == "table" and Defs.Chars[id] or nil
	return tostring(def and def.name or id)
end

-- picture-list sources (rows only read the game's tables; nothing is sent from here)
local function chapterRows()
	local rows = {}
	local per = tonumber(Story and Story.PerChapter) or 5
	local current = (math.clamp(math.floor(tonumber(cfg.farmStage) or 1), 1, 99999) - 1) // per + 1
	for index, chapter in ipairs(Story and Story.Chapters or {}) do
		table.insert(rows, {
			key = "ch" .. index, title = tostring(chapter.name), badge = "Ch " .. index, color = chapter.color,
			sub = ("Stages %d-%d"):format((index - 1) * per + 1, index * per), checked = index == current, image = artOf(chapter.map),
			tap = function()
				assign("farmStage", (index - 1) * per + 1)
				setControl("farmStage", tostring(cfg.farmStage))
				if auto then
					auto.requestSwitch()
				end
			end,
		})
	end
	return rows
end

for _, banner in ipairs(Defs and Defs.Banners or {}) do
	bannerDefs[tostring(banner.name)] = banner
end

local function bannerRows()
	local rows = {}
	for _, name in ipairs(bannerNames) do
		local banner = bannerDefs[name]
		local image, rect = nil, nil
		if banner then
			image = artOf(banner.bg)
			if not image then
				image, rect = unitArt(banner.featured and banner.featured[1])
			end
		else
			image, rect = iconOf("i_star")
		end
		table.insert(rows, {
			key = "b" .. name, title = name, badge = name == "Standard" and "always" or "live", color = Visual.ACCENT,
			checked = cfg.summonBanner == name, image = image, rect = rect, sub = banner and tostring(banner.tag or "") or "Standard banner",
			tap = function()
				cfg.summonBanner = name
				setControl("summonBanner", name)
			end,
		})
	end
	return rows
end

-- boss pictures: the game draws a boss with Assets.Id(bossKey) (BossRushUI / RaidUI / ElemRushUI bossPic)
local function bossColor(boss, fallback)
	return type(boss) == "table" and typeof(boss.color) == "Color3" and boss.color or fallback or Visual.ACCENT
end

local function rushRows()
	local rows = {}
	for _, rush in ipairs(BossRush and BossRush.Rushes or {}) do
		local id = tostring(rush.id)
		local bosses = type(rush.bosses) == "table" and rush.bosses or {}
		local first = BossRush and type(BossRush.Bosses) == "table" and BossRush.Bosses[bosses[1]] or nil
		table.insert(rows, {
			key = "rush" .. id, title = tostring(rush.name or id), badge = #bosses > 0 and (#bosses .. " bosses") or nil,
			sub = id, color = bossColor(rush, bossColor(first)), checked = cfg.rushId == id, image = artOf(bosses[1]),
			tap = function()
				assign("rushId", id)
				setControl("rushId", id)
				assign("rushAutoStart", true)
				setControl("rushAutoStart", true)
			end,
		})
	end
	return rows
end

local function bossListRows(module, prefix, field, autoKey)
	local rows = {}
	for _, id in ipairs(module and module.List or {}) do
		local boss = type(module.Bosses) == "table" and module.Bosses[id] or nil
		table.insert(rows, {
			key = prefix .. id, title = tostring(boss and boss.name or id), badge = boss and boss.element and tostring(boss.element) or nil,
			sub = boss and boss.title and tostring(boss.title) or id, color = bossColor(boss), checked = cfg[field] == id,
			image = artOf(id),
			tap = function()
				assign(field, id)
				setControl(field, id)
				assign(autoKey, true)
				setControl(autoKey, true)
			end,
		})
	end
	return rows
end

local function raidRows()
	return bossListRows(RaidDefs, "raid", "raidBoss", "raidAutoStart")
end

local function elemRows()
	return bossListRows(ElemRush, "elem", "elemBoss", "elemAutoStart")
end

-- ramen meals: the game draws the meal with Assets.Id("food_" .. id) (RamenUI)
local function mealRows()
	local rows = {}
	for _, meal in ipairs(Ramen and Ramen.Meals or {}) do
		local id = tostring(meal.id)
		table.insert(rows, {
			key = "meal" .. id, title = tostring(meal.name or id), sub = tostring(meal.text or ""), color = Visual.ACCENT,
			checked = cfg.ramenMeal == id, image = artOf("food_" .. id),
			tap = function()
				cfg.ramenMeal = id
				setControl("ramenMeal", id)
			end,
		})
	end
	return rows
end

-- world boss: the game draws it with Assets.Id(WorldBoss.Key) (WorldBossUI)
local function worldBossCard(boss)
	boss = boss or WorldBoss
	local every = tonumber(boss and boss.Every) or 0
	return {
		image = boss and artOf(boss.Key) or nil,
		title = tostring(boss and boss.Name or "World Boss"),
		subtitle = every > 0 and ("Every %s h"):format(tostring(math.floor(every / 360 + 0.5) / 10)) or "",
		lines = {},
	}
end

local function shopRows()
	local rows = {}
	if not (TokenShop and type(TokenShop.Shops) == "table") then
		return rows
	end
	local shopIds = {}
	for shopId in TokenShop.Shops do
		table.insert(shopIds, shopId)
	end
	table.sort(shopIds)
	for _, shopId in shopIds do
		local shop = TokenShop.Shops[shopId]
		for _, item in ipairs(shop.items or {}) do
			local key = shopId .. "." .. item.id
			local image, rect = iconOf(item.icon)
			table.insert(rows, {
				image = image, rect = rect,
				key = key, title = tostring(item.name), badge = tostring(shop.name or shopId), group = tostring(shop.name or shopId),
				sub = ("%s %s"):format(tostring(item.price or "?"), tostring(shop.coin or "")), color = Visual.PLAIN,
				checked = cfg.shopItems[key] == true,
				tap = function()
					cfg.shopItems[key] = cfg.shopItems[key] ~= true or nil
					changed()
				end,
			})
		end
	end
	return rows
end

local function shopChips()
	local names = {}
	if TokenShop and type(TokenShop.Shops) == "table" then
		for shopId, shop in TokenShop.Shops do
			table.insert(names, tostring(shop.name or shopId))
		end
	end
	table.sort(names)
	return names
end

local teamCache, teamCacheAt = {}, -1e9
local function teamViewRows()
	local data = lastData
	if type(data) ~= "table" then
		return {}
	end
	local now = os.clock()
	if now - teamCacheAt >= 5 then
		teamCacheAt = now
		local rows = teamRows(data)
		table.sort(rows, function(a, b)
			if a.power ~= b.power then
				return a.power > b.power
			end
			return tostring(a.id) < tostring(b.id)
		end)
		teamCache = rows
	end
	local worn = {}
	for _, id in ipairs(type(data.team) == "table" and data.team or {}) do
		worn[id] = true
	end
	local out = {}
	for index, row in ipairs(teamCache) do
		if index > 40 then
			break
		end
		table.insert(out, {
			key = tostring(row.id), title = unitName(row.id), badge = Core.shortNumber(row.power), color = unitColor(row.id),
			sub = worn[row.id] and "in team" or "", checked = worn[row.id] == true,
			image = (unitArt(row.id)), rect = select(2, unitArt(row.id)),
		})
	end
	return out
end

do -- Kaitun & Trade
	local kai, trade = tab("Kaitun", "Kaitun", "flash", "Kaitun", "Auto Trade")
	boxes.kaitun = kai:AddParagraph({ Name = "Live Status", Description = "-" })
	toggle(kai, "kaitun", "Kaitun")
	dropdown(kai, "kaitunStyle", "Play Style", Core.Auto.STYLES)
	toggle(kai, "kaitunModes", "Run Boss Modes")
	toggle(kai, "kaitunSummon", "Summon With Gems")
	toggle(kai, "liveOnStart", "Open LIVE With Kaitun")
	button(kai, "Open LIVE", function()
		if live then
			live.toggle()
		end
	end)
	boxes.trade = trade:AddParagraph({ Name = "Live Status", Description = "-" })
	dropdown(trade, "tradeMode", "Trade Mode", Core.Auto.TRADE_MODES)
	input(trade, "tradeFrom", "Accept From", "name1, name2")
	input(trade, "tradeTo", "Send To", "player name")
	toggle(trade, "tradeEggs", "Send Eggs")
	toggle(trade, "tradePets", "Send Pets")
	toggle(trade, "tradeGear", "Send Gear")
	toggle(trade, "tradeChars", "Send Characters")
	dropdown(trade, "tradeMinRarity", "Characters From", Core.Auto.RARITIES)
	button(trade, "Cancel Trade", function()
		local _, msg = invoke("Trade", "cancel")
		hub.notify("Trade", msg)
	end)
end

do -- Farm
	local battle, stage = tab("Farm", "Farm", "swords", "Auto Battle", "Stage")
	boxes.farm = battle:AddParagraph({ Name = "Live Status", Description = "-" })
	toggle(battle, "autoBattle", "Auto Battle")
	toggle(battle, "clientSpeed", "3x Speed")
	toggle(battle, "keepStory", "Story Auto")
	dropdown(battle, "storyMode", "Story Auto Mode", Core.STORY_MODES)
	toggle(battle, "keepRaid", "Raid Auto")
	toggle(battle, "keepRush", "Boss Rush Auto")
	toggle(battle, "keepWaveReset", "Infinite Reset")
	input(battle, "waveResetAt", "Reset After Wave", "50")

	bannerCard(stage, function()
		local per = tonumber(Story and Story.PerChapter) or 5
		local number = math.clamp(math.floor(tonumber(cfg.farmStage) or 1), 1, 99999)
		local index = (number - 1) // per + 1
		local chapter = Story and Story.Chapters and Story.Chapters[index] or nil
		return {
			image = chapter and artOf(chapter.map) or nil,
			title = chapter and tostring(chapter.name) or "Stage " .. number,
			subtitle = ("Stage %d · %s"):format(number, tostring(cfg.farmDiff)),
			lines = { ("Chapter %d  ·  Stages %d-%d"):format(index, (index - 1) * per + 1, index * per) },
		}
	end)
	pictures(stage, 250, { empty = "Chapters not loaded" }, chapterRows)
	toggle(stage, "autoFarm", "Auto Farm Stage")
	toggle(stage, "autoInfinite", "Auto Farm Infinite")
	input(stage, "farmStage", "Stage Number", "1")
	dropdown(stage, "farmDiff", "Difficulty", diffNames())
	button(stage, "Start Stage", function()
		hub.notify("Stage", startStage() and "Started" or (notes.farm or "Not started"))
	end)
	button(stage, "Leave To Infinite", function()
		local result, msg = invoke("Story", "leave")
		note("farm", "leave: " .. msg, result and result.ok)
		hub.notify("Stage", msg)
	end)
end

do -- Results
	local story, rush = tab("Results", "Win & Lose", "flag", "Story Result", "Rush & Elemental Result")
	toggle(story, "resultOn", "Auto Result")
	dropdown(story, "winChoice", "On Win", Core.WIN_CHOICES)
	dropdown(story, "loseChoice", "On Defeat", Core.LOSE_CHOICES)
	slider(story, "resultDelay", "Delay (s)", 0, 15, 1)
	toggle(rush, "rushResultOn", "Auto Rush Result")
	dropdown(rush, "rushWinChoice", "Rush Win", Core.RUSH_WIN_CHOICES)
	dropdown(rush, "rushEndChoice", "Rush End", Core.RUSH_END_CHOICES)
	toggle(rush, "elemResultOn", "Auto Elemental Result")
	dropdown(rush, "elemEndChoice", "Elemental End", Core.ELEM_END_CHOICES)
	toggle(rush, "autoContinue", "Auto Continue (Boss Rush)")
	slider(rush, "rushContinuePct", "Continue If Power % Of Next", 30, 150, 5)
	toggle(rush, "autoTryAgain", "Auto Try Again (Team Fell)")
end

do -- Modes
	local left, right = tab("Modes", "Rush & Raid", "skull", "Boss Rush & Raid", "Elemental & Events")
	boxes.mode = left:AddParagraph({ Name = "Last Start", Description = "-" })
	toggle(left, "powerPick", "Pick By My Power")
	slider(left, "powerNeed", "Power Needed (%)", 50, 150, 5)
	slider(left, "rotateMin", "Rotate Raid / Farm (min, 0 = off)", 0, 60, 1)
	toggle(left, "rushAutoStart", "Auto Boss Rush")
	dropdown(left, "rushId", "Rush", rushNames())
	toggle(left, "raidAutoStart", "Auto Raid")
	dropdown(left, "raidBoss", "Raid Boss", RaidDefs and RaidDefs.List or {})
	input(left, "raidDiff", "Raid Difficulty", "1")
	pictures(left, 190, { empty = "No boss rush" }, rushRows)
	pictures(left, 220, { empty = "No raid bosses" }, raidRows)
	slider(left, "modeInterval", "Retry Every (s)", 10, 300, 5)
	boxes.events = right:AddParagraph({ Name = "Last Result", Description = "-" })
	toggle(right, "elemAutoStart", "Auto Elemental")
	dropdown(right, "elemBoss", "Elemental Boss", ElemRush and ElemRush.List or {})
	pictures(right, 260, { empty = "No elemental bosses" }, elemRows)
	toggle(right, "secretOn", "Auto Secret Boss")
	dropdown(right, "secretChoice", "Secret Boss Offer", Core.SECRET_CHOICES)
	toggle(right, "worldBossOn", "Auto World Boss")
	bannerCard(right, function()
		return worldBossCard()
	end)
end

local function targetRows()
	local banner = bannerDefs[cfg.summonBanner]
	local ids = banner and banner.featured or nil
	if not ids and Defs and type(Defs.Chars) == "table" then
		ids = {}
		for id in Defs.Chars do
			table.insert(ids, id)
		end
		table.sort(ids, function(a, b) return tostring(unitName(a)) < tostring(unitName(b)) end)
	end
	local rows, targets = {}, cfg.summonTargets
	if type(targets) ~= "table" then targets = {}; cfg.summonTargets = targets end
	local owned = lastData and type(lastData.owned) == "table" and lastData.owned or {}
	for _, id in ipairs(ids or {}) do
		local key = tostring(id)
		table.insert(rows, {
			key = "t" .. key, title = unitName(id), badge = owned[id] == true and "OWNED" or "",
			color = unitColor(id), sub = owned[id] == true and "stop at this unit" or "keep summoning",
			checked = targets[key] == true or targets[id] == true, image = unitArt(id),
			tap = function()
				if targets[key] or targets[id] then
					targets[key] = nil; targets[id] = nil
				else
					targets[key] = true
				end
				changed()
			end,
		})
	end
	return rows
end

-- Auto-tap the banner-skip prompt. 0144_ClientBannerService.lua:143 accepts MouseButton1 or Touch; the second tap inside 3s
-- (0070_...:161 os.clock-0.25 gate) calls the skip. VirtualInputManager is the executor-safe way to synthesize those taps.
local VIM = nil
do
	local okVIM, mgr = pcall(game.GetService, game, "VirtualInputManager")
	if okVIM then VIM = mgr end
end
local nextTap, tapBusy = 0, false
local function autoTapStep()
	if not cfg.autoTapSummon or not VIM then return false end
	local now = os.clock()
	if now < nextTap then return false end
	local ok, gui = pcall(function() return Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerGui") end)
	if not ok or not gui then return false end
	local prompt = gui:FindFirstChild("BannerSkipPrompt")
	if not prompt then return false end
	local cam = workspace.CurrentCamera
	local size = cam and cam.ViewportSize or Vector2.new(400, 300)
	local cx, cy = size.X * 0.5, size.Y * 0.5
	nextTap = now + 0.35
	pcall(function()
		VIM:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
		VIM:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
	end)
	return true
end

do -- Summon
	local roll, eggs = tab("Summon", "Summon", "star", "Auto Summon", "Eggs & Pets")
	boxes.summon = roll:AddParagraph({ Name = "Live Status", Description = "-" })
	toggle(roll, "autoSummon", "Auto Summon")
	dropdown(roll, "summonCount", "Pulls", Core.SUMMON_COUNTS)
	bannerCard(roll, function()
		local banner = bannerDefs[cfg.summonBanner]
		if not banner then
			return { title = "Standard", subtitle = "Always available", lines = { "Pulls: " .. tostring(cfg.summonCount) } }
		end
		local names = {}
		for _, id in ipairs(banner.featured or {}) do
			table.insert(names, unitName(id))
		end
		return {
			image = artOf(banner.bg) or unitArt(banner.featured and banner.featured[1]),
			emblem = unitArt(banner.featured and banner.featured[1]),
			title = tostring(banner.name), subtitle = tostring(banner.tag or ""),
			lines = { "Featured: " .. (#names > 0 and table.concat(names, ", ") or "-"), "Pity: " .. tostring(banner.pity or "-") },
		}
	end)
	pictures(roll, 190, { empty = "No banners" }, bannerRows)
	slider(roll, "summonReserve", "Keep Gems", 0, 500000, 5000)
	toggle(roll, "freeSummon", "Free Summon")
	toggle(roll, "autoTapSummon", "Auto Tap Summon Screen")
	pictures(roll, 230, { empty = "Pick a banner to see units" }, targetRows)
	button(roll, "Summon Once", function()
		local count = Core.summonCount(cfg.summonCount)
		local banner = cfg.summonBanner ~= "Standard" and bannerIds[cfg.summonBanner] or nil
		local ok, accepted = pcall(UI.DoRoll, count, banner)
		note("summon", ("x%d: %s"):format(count, tostring(ok and accepted or false)), ok and accepted)
	end)
	boxes.hatch = eggs:AddParagraph({ Name = "Live Status", Description = "-" })
	toggle(eggs, "hatchEggs", "Auto Hatch Eggs")
	toggle(eggs, "keepSkip", "Skip Animation")
	toggle(eggs, "keepHide", "Hide Summon Screen")
	toggle(eggs, "petExtrasOn", "Sell Spare Pets")
	toggle(eggs, "petFuseOn", "Auto Fuse Pets")
	toggle(eggs, "autoBestPet", "Auto Equip Best Pet")
	button(eggs, "Equip Best Pet", function()
		hub.notify("Pet", bestPetStep(true) and "Equipped" or (notes.bestPet or "Nothing to equip"))
	end)
end

do -- Rewards
	local claim, code = tab("Rewards", "Rewards", "trophy", "Auto Claim", "Code")
	boxes.claim = claim:AddParagraph({ Name = "Live Status", Description = "-" })
	toggle(claim, "claimOn", "Auto Claim")
	toggle(claim, "claimDaily", "Daily Gift")
	toggle(claim, "claimMissions", "Missions")
	toggle(claim, "claimMilestones", "Milestones & Index")
	toggle(claim, "claimOffline", "Offline Reward")
	toggle(claim, "claimGroup", "Group Gift")
	toggle(claim, "bagsOn", "Auto Open Loot Bags")
	toggle(claim, "guildOn", "Guild Check-In & Chests")
	slider(claim, "claimEvery", "Check Every (s)", 5, 120, 5)
	button(claim, "Claim Now", function()
		hub.notify("Claim", claimStep(true) .. " claimed")
	end)
	boxes.code = code:AddParagraph({ Name = "Last Result", Description = "-" })
	input(code, "code", "Code", "type a code")
	button(code, "Redeem", function()
		hub.notify("Code", redeemCode(cfg.code))
	end)
end

do -- Shop
	local buy, items = tab("Shop", "Shop", "storefront", "Auto Buy", "Items")
	boxes.shop = buy:AddParagraph({ Name = "Live Status", Description = "-" })
	toggle(buy, "shopOn", "Auto Buy")
	button(buy, "Buy Now", function()
		hub.notify("Shop", shopStep() .. " bought")
	end)
	pictures(items, 330, { empty = "Shops not loaded", search = true, chips = shopChips() }, shopRows)
end

do -- Upgrade
	local gear, units = tab("Upgrade", "Upgrade", "build", "Gear & Characters", "Team")
	boxes.gear = gear:AddParagraph({ Name = "Live Status", Description = "-" })
	toggle(gear, "gearUpgrade", "Upgrade Worn Gear")
	slider(gear, "keepGems", "Keep Gems", 0, 500000, 5000)
	toggle(gear, "gearSell", "Sell Unworn Gear")
	dropdown(gear, "sellRarity", "Up To Rarity", rarityNames())
	boxes.level = gear:AddParagraph({ Name = "Characters", Description = "-" })
	toggle(gear, "autoLevel", "Level Team With Scrolls")
	dropdown(gear, "scrollPref", "Scroll Order", Core.SCROLL_PREFS)
	toggle(gear, "awakenOn", "Awaken Team")
	toggle(gear, "craftMedals", "Craft Medals With Ore")
	boxes.bestTeam = units:AddParagraph({ Name = "Live Status", Description = "-" })
	toggle(units, "autoBestTeam", "Auto Equip Best Team")
	button(units, "Equip Best Team", function()
		hub.notify("Team", bestTeamStep(true) and "Team set" or (notes.bestTeam or "Nothing to change"))
	end)
	pictures(units, 260, { empty = "No unit data yet", search = true }, teamViewRows)
	local crestLeft, crestRight = tab("Crest", "Crest Roll", "diamond", "Auto Crest Roll", "Not Mapped")
	boxes.crest = crestLeft:AddParagraph({ Name = "Live Status", Description = "-" })
	toggle(crestLeft, "crestOn", "Auto Crest Roll")
	dropdown(crestLeft, "crestSlot", "Team Slot", { "1", "2", "3", "4" })
	local crestNames = {}
	for _, rarity in ipairs(Crests and Crests.Rarities or {}) do
		table.insert(crestNames, tostring(rarity.name))
	end
	dropdown(crestLeft, "crestRarity", "Roll Until", crestNames)
	slider(crestLeft, "crestReserve", "Keep Tokens", 0, 5000, 50)
	boxes.crestGate = crestRight:AddParagraph({ Name = "Not Mapped", Description = "Skill tree: off in this build (SkillTree.Enabled = false)\nDungeon: owner-only in the game (DungeonUI.Allowed)\nAuction · Blacksmith reforge/craft · Crest bulk roll · Level dupe/secret · Pet sell/lock/shiny/skin: not wired" })
end

do -- Tavern & Ramen
	local tavern, ramen = tab("Tavern", "Tavern & Ramen", "pets", "Tavern Expeditions", "Ramen")
	boxes.tavern = tavern:AddParagraph({ Name = "Live Status", Description = "-" })
	toggle(tavern, "tavernOn", "Collect Tavern Expeditions")
	toggle(tavern, "tavernSend", "Send Expeditions")
	toggle(tavern, "tavernReroll", "Free Daily Reroll")
	button(tavern, "Send Now", function()
		hub.notify("Tavern", tavernSendStep(true) and "Sent" or (notes.tavernSend or "Nothing sent"))
	end)
	boxes.ramen = ramen:AddParagraph({ Name = "Live Status", Description = "-" })
	toggle(ramen, "ramenOn", "Auto Ramen")
	local mealIds = {}
	for _, meal in ipairs(Ramen and Ramen.Meals or {}) do
		table.insert(mealIds, tostring(meal.id))
	end
	dropdown(ramen, "ramenMeal", "Meal", mealIds)
	pictures(ramen, 200, { empty = "No meals" }, mealRows)
	slider(ramen, "ramenCook", "Cook Up To", 1, 10, 1)
	button(ramen, "Cook & Eat Now", function()
		hub.notify("Ramen", ramenStep(true) and "Done" or (notes.ramen or "Nothing to do"))
	end)
end

do -- Passes
	local unlock, check = tab("Passes", "Game Passes", "diamond", "Unlock", "Check")
	boxes.pass = unlock:AddParagraph({ Name = "Live Status", Description = "-" })
	toggle(unlock, "passesOn", "Unlock Passes")
	for _, pass in Core.PASSES do
		toggle(unlock, Core.passKey(pass), pass.name)
	end
	button(unlock, "Redraw Menus", function()
		hub.notify("Menus", refreshMenus() and "Redrawn" or "No data from the game yet")
	end)
	boxes.probe = check:AddParagraph({ Name = "Server Check", Description = "not run" })
	button(check, "Ask Server For 3x Speed", function()
		hub.notify("3x Speed", probeSpeed())
	end)
end

do -- Settings
	local general, liveBox = tab("Settings", "Settings", "settings", "Script & Server", "Live")
	toggle(general, "autoExecute", "Auto Execute After Teleport")
	toggle(general, "notifyUnlock", "Notify On Pass Change")
	button(general, "Rejoin", function()
		teleport(game.JobId)
	end)
	button(general, "Server Hop", serverHop)
	button(general, "Copy Diagnostic Report", function()
		copy(report())
		hub.notify("Report", "Copied")
	end)
	button(general, "Unload Script", function()
		hub.Destroy()
	end)
	button(liveBox, "Open LIVE Dashboard", function()
		if live then
			live.toggle()
		end
	end)
	boxes.data = liveBox:AddParagraph({ Name = "Data", Description = "-" })
	boxes.settings = liveBox:AddParagraph({ Name = "Sent To Server", Description = "-" })
end

hub.chapterRows = chapterRows
hub.bannerRows = bannerRows
hub.shopRows = shopRows
hub.rushRows = rushRows
hub.raidRows = raidRows
hub.elemRows = elemRows
hub.mealRows = mealRows
hub.worldBossCard = worldBossCard
hub.teamViewRows = teamViewRows
hub.artOf = artOf
hub.iconOf = iconOf
hub.unitArt = unitArt

function hub.refreshViews()
	for _, view in views do
		guard("view " .. tostring(view.name), view.run)
	end
end

---------------------------------------------------------------- loops
local function loop(name, interval, enabled, fn)
	task.spawn(function()
		while hub.alive do
			if enabled() then
				guard(name, fn)
			end
			task.wait(interval)
		end
	end)
end

local function settingsStep()
	if type(lastData) ~= "table" then
		return
	end
	local now = os.clock()
	for _, item in Core.settingPlan(lastData, cfg) do
		if gate:check(item.key, now, state.dataPushes, item.ok) then
			if not sendSetting(table.unpack(item.args, 1, item.args.n)) then
				gate:state(item.key).sentAt = -1e9
			else
				state.sent += 1
				state.sendNote = item.key
			end
		end
	end
end

local function statusStep()
	state.status = lastData and "Ready" or "Waiting for data"
	boxes.pass:SetDescription(passLines())
	boxes.probe:SetDescription(state.probeNote)
	boxes.code:SetDescription(state.codeNote)
	boxes.farm:SetDescription(featureLines({ "farm", "result", "rushResult", "elemResult" }))
	boxes.mode:SetDescription(featureLines({ "rush", "raid", "elem" }))
	if auto then
		boxes.kaitun:SetDescription(("%s · %s\n%s"):format(tostring(auto.activity), tostring(auto.why), featureLines({ "farm", "rush", "raid", "elem" })))
		boxes.trade:SetDescription(("%s\nDone %d · Accepted %d · Added %d"):format(tostring(auto.trade.status), auto.trade.done, auto.trade.accepted, auto.trade.adds))
	end
	boxes.summon:SetDescription(featureLines({ "summon" }))
	boxes.hatch:SetDescription(featureLines({ "hatch", "extras", "bestPet", "fuse" }))
	boxes.claim:SetDescription(featureLines({ "claim", "bags", "guild" }))
	boxes.shop:SetDescription(featureLines({ "shop" }))
	boxes.gear:SetDescription(featureLines({ "gear" }))
	boxes.level:SetDescription(featureLines({ "level", "awaken" }))
	boxes.crest:SetDescription(featureLines({ "crest" }))
	boxes.bestTeam:SetDescription(featureLines({ "bestTeam" }))
	boxes.tavern:SetDescription(featureLines({ "tavern", "tavernSend" }))
	boxes.ramen:SetDescription(featureLines({ "ramen" }))
	boxes.events:SetDescription(featureLines({ "secret", "worldboss" }))
	boxes.data:SetDescription(dataLine())
	boxes.settings:SetDescription(("%s\nSent %d (last: %s)"):format(settingsLine(), state.sent, state.sendNote))
end

---------------------------------------------------------------- Kaitun, Auto Trade, LIVE
;(function() -- own closure: gives a fresh 200-register stack frame
local InventoryUI = load(ClientFolder, "InventoryUI")

local function firstOf(list)
	return type(list) == "table" and list[1] and tostring(list[1]) or ""
end

-- what Kaitun switches on besides Core.Auto.KAITUN: Story or Infinite Wave, boss modes, summon by choice
local function kaitunExtra()
	local infStyle = cfg.kaitunStyle == "Infinite Wave"
	local useModes = cfg.kaitunModes ~= false and cfg.kaitunStyle ~= "Story Clear Only"
	return {
		autoFarm = not infStyle,
		autoInfinite = infStyle,
		keepStory = not infStyle,
		rushAutoStart = useModes, rushId = cfg.rushId ~= "" and cfg.rushId or firstOf(rushNames()),
		raidAutoStart = useModes, raidBoss = cfg.raidBoss ~= "" and cfg.raidBoss or firstOf(RaidDefs and RaidDefs.List),
		elemAutoStart = useModes, elemBoss = cfg.elemBoss ~= "" and cfg.elemBoss or firstOf(ElemRush and ElemRush.List),
		autoSummon = cfg.kaitunSummon == true,
	}
end

local function kaitunSet(on)
	local changes = Core.Auto.kaitunApply(cfg, on, on and kaitunExtra() or nil)
	for _, key in changes do
		setControl(key, type(cfg[key]) == "number" and tostring(cfg[key]) or cfg[key])
		if effects[key] then
			guard("kaitun " .. key, effects[key], cfg[key])
		end
	end
	if auto then
		auto.requestSwitch()
	end
	changed()
	note("kaitun", (on and "on: " or "off: ") .. #changes .. " settings", true)
	if on and cfg.liveOnStart and live then
		live.open()
	end
end
effects.kaitun = function(on)
	kaitunSet(on == true and premiumOn())
end
local function refreshKaitun()
	if cfg.kaitun and premiumOn() then
		kaitunSet(true)
	elseif auto then
		auto.requestSwitch()
	end
end
effects.kaitunSummon = refreshKaitun
effects.kaitunModes = refreshKaitun
effects.kaitunStyle = refreshKaitun

-- Immediate switch triggers whenever the user picks or toggles any farm stage, infinite wave, or boss mode
effects.autoFarm = function(on)
	if on == true and cfg.autoInfinite then
		cfg.autoInfinite = false
		setControl("autoInfinite", false)
	end
	if auto then
		auto.requestSwitch("story")
	end
end
effects.autoInfinite = function(on)
	if on == true and cfg.autoFarm then
		cfg.autoFarm = false
		setControl("autoFarm", false)
	end
	if auto then
		auto.requestSwitch(on and "infinite" or nil)
	end
end
effects.farmStage = function()
	if auto then
		auto.requestSwitch("story")
	end
end
effects.farmDiff = function()
	if auto then
		auto.requestSwitch("story")
	end
end
for _, key in { "powerPick", "powerNeed", "rotateMin" } do
	effects[key] = function()
		if auto then
			auto.requestSwitch()
		end
	end
end
effects.rushAutoStart = function(on)
	if auto then
		auto.requestSwitch(on and "rush" or nil)
	end
end
effects.rushId = function()
	if auto then
		auto.requestSwitch("rush")
	end
end
effects.raidAutoStart = function(on)
	if auto then
		auto.requestSwitch(on and "raid" or nil)
	end
end
effects.raidBoss = function()
	if auto then
		auto.requestSwitch("raid")
	end
end
effects.raidDiff = function()
	if auto then
		auto.requestSwitch("raid")
	end
end
effects.elemAutoStart = function(on)
	if auto then
		auto.requestSwitch(on and "elem" or nil)
	end
end
effects.elemBoss = function()
	if auto then
		auto.requestSwitch("elem")
	end
end

auto = Core.Auto.start({
	cfg = cfg, ui = fightUI, Story = Story, BossRush = BossRush, ElemRush = ElemRush, RaidDefs = RaidDefs, Elements = Elements,
	userId = player and player.UserId or nil, Pets = Pets, Defs = Defs, Meta = Meta,
	data = function() return lastData end, invoke = invoke, sendSetting = sendSetting, note = note, startStage = startStage,
	serverNow = serverNow, assign = assign, setControl = setControl, premium = premiumOn,
})
local tradeEv = remote("TradeEv")
if tradeEv then
	connect(tradeEv.OnClientEvent, function(event, payload)
		if hub.alive then
			guard("trade event", auto.onTrade, event, payload)
		end
	end)
end

local function petSlot(data)
	if type(data) ~= "table" or not data.petId or type(data.petBag) ~= "table" then
		return nil
	end
	local pet = data.petBag[data.petId]
	if type(pet) ~= "table" then
		return nil
	end
	local def = nil
	if Pets and type(Pets.Def) == "function" then
		local ok, d = pcall(Pets.Def, pet.k)
		def = ok and type(d) == "table" and d or nil
	end
	local artKey = nil
	if Pets and type(Pets.Art) == "function" then
		local form = nil
		if type(Pets.FormOfSh) == "function" then
			local okF, f = pcall(Pets.FormOfSh, pet.k, pet.sh)
			form = okF and f or nil
		else
			form = pet.sh ~= nil
		end
		local okA, k = pcall(Pets.Art, pet.k, form)
		artKey = okA and type(k) == "string" and k or nil
	end
	local image = artOf(artKey) or (def and artOf(def.img)) or artOf(pet.k)
	local color = nil
	if Pets and type(Pets.RarityInfo) == "function" and def and def.rarity then
		local okR, rInfo = pcall(Pets.RarityInfo, def.rarity)
		color = okR and type(rInfo) == "table" and typeof(rInfo.color) == "Color3" and rInfo.color or nil
	end
	return {
		id = data.petId,
		name = tostring(def and def.name or pet.k or "Pet"),
		stars = tonumber(pet.st) or 0,
		image = image,
		color = color or Visual.ACCENT,
	}
end

local fps, ping = 60, 0
local okRun, RunService = pcall(game.GetService, game, "RunService")
local hasHeartbeat = okRun and RunService ~= nil and RunService.Heartbeat ~= nil
if hasHeartbeat then
	local frames, since, lastDraw = 0, os.clock(), -1e9
	pcall(connect, RunService.Heartbeat, function()
		frames += 1
		local now = os.clock()
		if now - since >= 1 then
			fps, frames, since = frames / (now - since), 0, now
		end
		if hub.alive and live and live.shown and (live.dirty or now - lastDraw >= 0.5) then
			lastDraw = now
			guard("live", live.update)
		end
	end)
end
local okInput, UserInput = pcall(game.GetService, game, "UserInputService")
local menuHiddenByLive = false
local function mainPanel()
	local g = window and window.Gui
	return g and g:FindFirstChild("Window") or nil
end
live = Core.Live.mount({
	parent = function()
		if type(gethui) == "function" then
			local ok, hui = pcall(gethui)
			if ok and hui then
				return hui
			end
		end
		return player:WaitForChild("PlayerGui")
	end,
	logo = (StudioTab.ResolveDevilLogo and StudioTab.ResolveDevilLogo(env))
		or (Renderer.ResolveNullCoreLogo and Renderer.ResolveNullCoreLogo(env)) or "",
	getLogo = function()
		if type(env) == "table" and type(env.NullCoreLogoAsset) == "string" and env.NullCoreLogoAsset ~= "" then
			return env.NullCoreLogoAsset
		end
		local fl = window and (window.FloatingLogo or window.HeaderLogo)
		if fl and type(fl.Image) == "string" and fl.Image ~= "" then
			return fl.Image
		end
		return (StudioTab.ResolveDevilLogo and StudioTab.ResolveDevilLogo(env))
			or (Renderer.ResolveNullCoreLogo and Renderer.ResolveNullCoreLogo(env)) or ""
	end,
	title = GAME_NAME,
	playerName = player.DisplayName or player.Name, userId = tonumber(player.UserId),
	data = function() return lastData end,
	status = function()
		return {
			activity = auto.activity, why = auto.why, kaitun = auto.kaitunOn(), style = cfg.kaitunStyle,
			summoning = cfg.autoSummon == true,
			last = notes.farm or notes.rush or notes.raid or notes.elem or "-",
			event = auto.lastEvent, eventOk = auto.lastEventOk,
		}
	end,
	chips = function()
		local out = {}
		for _, item in {
			{ "autoInfinite", "Infinite" }, { "autoFarm", "Story" }, { "raidAutoStart", "Raid" },
			{ "rushAutoStart", "Boss Rush" }, { "elemAutoStart", "Elemental" }, { "ramenOn", "Ramen" },
			{ "tavernOn", "Tavern" }, { "autoBestTeam", "Auto Team" }, { "autoBestPet", "Auto Pet" },
			{ "autoSummon", "Summon" }, { "claimOn", "Claim" }, { "worldBossOn", "World Boss" },
		} do
			if cfg[item[1]] then
				table.insert(out, item[2])
			end
		end
		if cfg.tradeMode ~= "Off" then
			table.insert(out, "Trade")
		end
		return out
	end,
	icon = iconOf, unitArt = unitArt, unitName = unitName, unitColor = unitColor, petSlot = petSlot,
	openBag = function()
		if InventoryUI and type(InventoryUI.Open) == "function" then
			pcall(InventoryUI.Open)
		end
	end,
	setMenuHidden = function(hide)
		local p = mainPanel()
		if not p then
			return
		end
		if hide then
			if p.Visible then
				menuHiddenByLive = true
				p.Visible = false
			end
		elseif menuHiddenByLive then
			menuHiddenByLive = false
			p.Visible = true
		end
	end,
	showMenu = function()
		menuHiddenByLive = false
		if window and window.Gui then
			window.Gui.Enabled = true
		end
		local p = mainPanel()
		if p then
			p.Visible = true
		end
	end,
	styles = Core.Auto.STYLES,
	configState = function()
		return {
			kaitun = cfg.kaitun == true,
			kaitunStyle = cfg.kaitunStyle,
			autoInfinite = cfg.autoInfinite == true,
			kaitunModes = cfg.kaitunModes ~= false,
			kaitunSummon = cfg.kaitunSummon == true,
			clientSpeed = cfg.clientSpeed == true,
		}
	end,
	setConfig = function(key, value)
		if value == true and Core.Premium.isLocked(key) and not premiumOn() then
			setControl(key, false)
			hub.notify("Premium only", tostring(key) .. " needs a premium key.")
			return false
		end
		assign(key, value)
		setControl(key, type(value) == "number" and tostring(value) or value)
		return true
	end,
	Defs = Defs, Meta = Meta, Pets = Pets, serverNow = serverNow,
	fps = function() return fps end,
	ping = function()
		local ok, value = pcall(function()
			return player:GetNetworkPing() * 1000
		end)
		ping = ok and tonumber(value) or ping
		return ping
	end,
	connect = function(signal, fn)
		if signal then
			connect(signal, fn)
		end
	end,
	inputChanged = okInput and UserInput and UserInput.InputChanged or nil,
})
hub.kaitunSet = kaitunSet
hub.liveHasHeartbeat = hasHeartbeat
end)()

-- language menu (title bar) and the live Thai / English translation of the menu and the LIVE dashboard
hub.lang = Core.Lang.mount({
	topbar = window.Gui and window.Gui:FindFirstChild("Topbar", true) or nil,
	window = window.NativeWindow,
	roots = function()
		return { window.Gui, live and live.gui or nil }
	end,
	get = function()
		return cfg.lang
	end,
	changed = function(code)
		cfg.lang = code
		changed()
	end,
})

installOnData()
installHasPass()
installClock()
applyClock()
queueReload()
guard("discover", discoverData)
if cfg.kaitun and premiumOn() and cfg.liveOnStart and live then
	live.open()
end
if lastData then
	if live then
		live.dirty = true
	end
	task.spawn(function()
		guard("refreshMenus", refreshMenus)
	end)
end

loop("discover", 5, function() return lastData == nil end, discoverData)
loop("settings", 1, function() return true end, settingsStep)
loop("status", 1, function() return true end, statusStep)
loop("save", 1, function() return dirty end, flush)
loop("views", 1, function() return true end, hub.refreshViews)
loop("auto", 1, function() return auto.active() end, auto.step)
loop("windows", 0.5, function() return cfg.autoContinue or cfg.autoTryAgain end, auto.watch)
loop("trade", 2, function() return cfg.tradeMode == "Send To Player" end, auto.tradeStep)
loop("live", 1, function() return live.shown and not hub.liveHasHeartbeat end, live.update)
loop("claim", 2, function() return cfg.claimOn end, claimStep)
loop("shop", 15, function() return cfg.shopOn end, shopStep)
loop("gear", 2, function() return cfg.gearSell or cfg.gearUpgrade end, gearStep)
loop("level", 1, function() return cfg.autoLevel end, levelStep)
loop("summon", 1, function() return cfg.autoSummon or cfg.freeSummon end, summonStep)
loop("summontap", 0.2, function() return cfg.autoTapSummon end, autoTapStep)
loop("hatch", 2, function() return cfg.hatchEggs end, hatchStep)
loop("extras", 2, function() return cfg.petExtrasOn end, extrasStep)
loop("tavern", 2, function() return cfg.tavernOn end, tavernStep)
loop("worldboss", 3, function() return cfg.worldBossOn end, worldBossStep)
loop("awaken", 2, function() return cfg.awakenOn end, awakenStep)
loop("crest", 1, function() return cfg.crestOn end, crestStep)
loop("tavernsend", 5, function() return cfg.tavernSend end, tavernSendStep)
loop("ramen", 5, function() return cfg.ramenOn end, ramenStep)
loop("bags", 5, function() return cfg.bagsOn end, bagStep)
loop("guild", 30, function() return cfg.guildOn end, guildStep)
loop("fuse", 3, function() return cfg.petFuseOn end, fuseStep)
loop("bestpet", 5, function() return cfg.autoBestPet end, bestPetStep)
loop("bestteam", 15, function() return cfg.autoBestTeam end, bestTeamStep)
connect(Players.PlayerRemoving, function(leaving)
	if leaving == player then
		flush()
	end
end)

function hub.Destroy()
	if not hub.alive then
		return
	end
	hub.alive = false
	flush()
	for _, c in connections do
		c:Disconnect()
	end
	-- give the menus back what the server really sent
	if lastData then
		Core.restore(lastData, {}, memo)
		if UI and type(UI.OnData) == "function" and UI.OnData == onDataHook then
			pcall(origOnData, lastData)
		end
		if UI and type(UI.RefreshAutoSkip) == "function" then
			pcall(UI.RefreshAutoSkip)
		end
		if ShopUI and type(ShopUI.Refresh) == "function" then
			pcall(ShopUI.Refresh)
		end
	end
	if UI and onDataHook and UI.OnData == onDataHook then
		pcall(function()
			UI.OnData = origOnData
		end)
	end
	if Defs and hasPassHook and Defs.HasPass == hasPassHook then
		pcall(function()
			Defs.HasPass = origHasPass
		end)
	end
	if clockHook then
		applyClock()
		if Clock.set == clockHook then
			pcall(function()
				Clock.set = origClockSet
			end)
		end
	end
	if live then
		live.destroy()
	end
	if hub.lang then
		hub.lang.destroy()
	end
	pcall(window.Destroy, window)
	if env.NC_APL == hub then
		env.NC_APL = nil
	end
end

function hub.report()
	return report()
end
hub.core = Core
hub.state = state
hub.notes = notes
hub.counts = counts
hub.probeSpeed = probeSpeed
hub.redeemCode = redeemCode
hub.refreshMenus = refreshMenus
hub.settingsStep = settingsStep
hub.statusStep = statusStep
hub.startStage = startStage
hub.onBattle = onBattle
hub.modeStep = modeStep
hub.auto = auto
hub.live = live
hub.fightUI = fightUI
hub.claimStep = claimStep
hub.shopStep = shopStep
hub.gearStep = gearStep
hub.levelStep = levelStep
hub.summonStep = summonStep
hub.hatchStep = hatchStep
hub.extrasStep = extrasStep
hub.tavernStep = tavernStep
hub.worldBossStep = worldBossStep
hub.awakenStep = awakenStep
hub.crestStep = crestStep
hub.bestPetStep = bestPetStep
hub.bestTeamStep = bestTeamStep
hub.tavernSendStep = tavernSendStep
hub.ramenStep = ramenStep
hub.fuseStep = fuseStep
hub.bagStep = bagStep
hub.guildStep = guildStep
hub.applyClock = applyClock
hub.gate = gate
hub.memo = memo
hub.setData = function(data)
	lastData = data
end
hub.getData = function()
	return lastData
end

for key, fn in effects do
	if cfg[key] ~= DEFAULTS[key] then
		pcall(fn, cfg[key])
	end
end

env.NC_APL = hub
hub.notify(GAME_NAME, "Loaded. Settings save automatically in the '" .. FOLDER .. "' folder.")
return hub
