-- Anime Pixel Legends — Song Hub loader (adapted from stage2_loader_deobf.luau)
-- Source basis: songhub_anime_pixel_legends/stage2_loader_deobf.luau
--   (deobfuscated Song Hub Protected Loader; edge base URL:
--    https://song-hub-whitelist.song-hub-cloudflare-worker.workers.dev)
--
-- Default behavior (matches the original loader):
--   1. Detects Anime Pixel Legends (same detectGame mapping as the original loader).
--   2. Verifies the supplied license key via POST /api/verify-key (same HWID,
--      client signature, and request payload as the original loader).
--   3. Applies the verified session to getgenv()._SongHubAuth using the same
--      SH_AUTH_2026_V3 signature, and starts the normal Song Hub heartbeat
--      (POST /api/v1/heartbeat; POST /api/v1/session/close on exit/expiry).
--   4. Requests a script ticket when needed (POST /api/v1/script-ticket) and
--      downloads the CURRENT verified Anime Pixel Legends build from Song Hub
--      Edge (GET /scripts/anime_pixel_legends.luau?...&enc=7), including the
--      original SHENC4/SHENC5 decode, then launches it.
--      The stale local copy in this folder is NOT used by default.
--
-- Optional explicit local override (for a separately updated local copy):
--   getgenv().SONG_HUB_LOCAL_SCRIPT = "path/to/new/anime_pixel_legends.luau"
--   (also accepted: SONG_HUB_LOCAL_FILE, ANIME_PIXEL_LEGENDS_PATH)
--   When set, the loader skips the script-ticket/edge script download and
--   compiles that local file unchanged under the verified session. The
--   payload's own _SongHubAuth gate is left intact.
--
-- Deliberate differences from the original loader:
--   - No license key is embedded in this file, saved to disk, or written to
--     autoexec; the key is taken from memory only.
--   - No autoexec/SongHub.luau bootstrap is written.
--   - No WindUI download and no key-prompt UI. If no key is supplied this
--     loader exits before making any network request.
--   - downloadAndCompileScript returns (true, chunk) on success, matching the
--     original loader; the caller takes the SECOND value as the compiled
--     chunk. (Taking the first value would try to launch `true` and raise
--     "attempt to call a boolean value".)
--   - Optional payload dump (off by default): set
--       getgenv().SONG_HUB_SAVE_FILE = "anime_pixel_legends.edge.latest.luau"
--     (also SONG_HUB_DUMP_PATH, ANIME_PIXEL_LEGENDS_SAVE_FILE) before running
--     to write the decoded edge payload source (as delivered by Song Hub Edge)
--     with writefile. The source is also stored in
--     getgenv().SONG_HUB_LAST_SOURCE, and getgenv().SONG_HUB_ON_SOURCE may be
--     a function(source) callback. When no dump path is set, nothing is
--     written to disk.
--   - Before launching the payload, boolean-valued executor API globals (for
--     example an executor that exposes isfile = true instead of a function)
--     are cleared defensively so payloads that call them take their fallback
--     path. Payload errors are reported with a traceback.
--
-- Usage (key stays in memory; set it in your executor right before running):
--   getgenv().SONG_HUB_KEY = "FREE-XXXX-XXXX-XXXX"
--   loadstring(readfile("songhub_anime_pixel_legends/anime_pixel_legends.songhub_loader.luau"))()
--
--   The key may also be passed as the first chunk argument instead of SONG_HUB_KEY.
--   Accepted key globals: SONG_HUB_KEY, SONG_HUB_LICENSE_KEY, SongHubKey,
--   _SongHubKey, _SongHubInputKey.
--
-- Network calls made by this loader (HTTPS):
--   POST /api/verify-key, POST /api/v1/script-ticket (when required),
--   GET  /scripts/anime_pixel_legends.luau (current edge build),
--   POST /api/v1/heartbeat (periodic), POST /api/v1/session/close (exit/expiry).
--   No /auth, /code, or /getkey call is made.

if not game or not pcall(function() return game.PlaceId end) then
    return
end

local loadstringFn = loadstring or load
local bootRequest = request or (type(http) == "table" and http.request) or (type(syn) == "table" and syn.request) or http_request
if getgenv then
    local OIIOIll = os.clock()
    if getgenv()._SongHubLoading == true and (OIIOIll - (getgenv()._SongHubLastLoad or 0)) < 12 then
        print("[Song Hub] 🛡️ Loader is already running, skipping duplicate execution.")
        return
    end
    getgenv()._SongHubLoading = true
    getgenv()._SongHubLastLoad = OIIOIll
    getgenv()._SongHubRevokeCallbacks = getgenv()._SongHubRevokeCallbacks or {}
    getgenv()._SongHubSessionGeneration = tonumber(getgenv()._SongHubSessionGeneration) or 0
end
if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
    local l_O__OO = tick()
    while not game:IsLoaded() and (tick() - l_O__OO) < 20 do
        task.wait(0.25)
    end
end
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    local IlOOI_O = tick()
    while not Players.LocalPlayer and (tick() - IlOOI_O) < 15 do
        task.wait(0.25)
    end
    LocalPlayer = Players.LocalPlayer
end
local function detectGame()
    local II0OIlI = game.PlaceId
    local O0l0lOI = game.GameId
    local Ol1l10I = tick()
    while (O0l0lOI == 0 or II0OIlI == 0) and (tick() - Ol1l10I < 3) do
        task.wait(0.2)
        II0OIlI = game.PlaceId
        O0l0lOI = game.GameId
    end
    if O0l0lOI == 10774464152 or II0OIlI == 88452215181406 or (game:GetService("ReplicatedStorage"):FindFirstChild("Shared") and game:GetService("ReplicatedStorage").Shared:FindFirstChild("Net") and game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("SetTarget") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("Dungeon")) then
        return "Pet Hunt Party 🐾", "pet_hunt_party.luau"
    end
    if O0l0lOI == 10701622575 or II0OIlI == 133151378618377 or (game:GetService("ReplicatedStorage"):FindFirstChild("Shared") and game:GetService("ReplicatedStorage").Shared:FindFirstChild("Utilities") and game:GetService("ReplicatedStorage").Shared.Utilities:FindFirstChild("TreadmillUtil") and game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("Treadmill")) then
        return "Robar un paquete de anime 📦", "robar_un_paquete_de_anime.luau"
    end
    if O0l0lOI == 10774784939 or II0OIlI == 128749725449995 or (game:GetService("ReplicatedStorage"):FindFirstChild("Shared") and game:GetService("ReplicatedStorage").Shared:FindFirstChild("MeterMath") and game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("Shot")) then
        return "Shoot Arrows For Animals! 🏹", "shoot_arrows_for_animals.luau"
    end
    if O0l0lOI == 10778033190 or II0OIlI == 78266264678775 or II0OIlI == 79755351995296 or (game:GetService("ReplicatedStorage"):FindFirstChild("Config") and game:GetService("ReplicatedStorage").Config:FindFirstChild("BannerConfig") and game:GetService("ReplicatedStorage").Config:FindFirstChild("OverworldMode")) then
        return "Anime Champions X ⚔️", "anime_champions_x.luau"
    end
    if O0l0lOI == 10772133952 or II0OIlI == 89695026030574 or (game:GetService("ReplicatedStorage"):FindFirstChild("Shared") and game:GetService("ReplicatedStorage").Shared:FindFirstChild("ArmyRules") and game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("Arise")) then
        return "Summon a Pet Army 🐲", "summon_a_pet_army.luau"
    end
    if O0l0lOI == 10775182046 or II0OIlI == 129081220403721 or (game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("Throw") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("Aim")) then
        return "Throw a Seed 🌱", "throw_a_seed.luau"
    end
    if O0l0lOI == 10767621216 or II0OIlI == 93545804988403 or (game:GetService("ReplicatedStorage"):FindFirstChild("CasesConfig") and game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("RequestKick")) then
        return "Jump for Cases🎲", "jump_for_cases.luau"
    end
    if O0l0lOI == 10774764208 or II0OIlI == 127888232241302 or (game:GetService("ReplicatedStorage"):FindFirstChild("Shared") and game:GetService("ReplicatedStorage").Shared:FindFirstChild("Net") and game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("GearAbility")) then
        return "Anime Pixel Legends ⚔️", "anime_pixel_legends.luau"
    end
    if O0l0lOI == 9408815683 or II0OIlI == 81530008908818 or (game:GetService("ReplicatedStorage"):FindFirstChild("Game2D") and game:GetService("ReplicatedStorage").Game2D:FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Game2D.Remotes:FindFirstChild("BattleRequest") and game:GetService("ReplicatedStorage").Game2D.Remotes:FindFirstChild("GameRequest")) then
        return "Pixel Rangers ⚔️", "pixel_rangers.luau"
    end
    if O0l0lOI == 10771053183 or II0OIlI == 93898234979111 or (game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("ThrowNet")) then
        return "Net a Fish! 🐟", "net_a_fish.luau"
    end
    if O0l0lOI == 10770749098 or II0OIlI == 120299741604934 or (game:GetService("ReplicatedStorage"):FindFirstChild("Rep_Core") and game:GetService("ReplicatedStorage").Rep_Core:FindFirstChild("Magics")) or (game:GetService("ReplicatedStorage"):FindFirstChild("Rep_Core") and game:GetService("ReplicatedStorage").Rep_Core:FindFirstChild("Events") and game:GetService("ReplicatedStorage").Rep_Core.Events:FindFirstChild("GrimoireSpinsV2")) then
        return "Era dos Grimórios 📖", "era_dos_grimorios.luau"
    end
    if O0l0lOI == 10768652372 or II0OIlI == 137629355240872 or (game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and (game:GetService("ReplicatedStorage").Remotes:FindFirstChild("TrainRep") or game:GetService("ReplicatedStorage").Remotes:FindFirstChild("TrainStop"))) or (workspace:FindFirstChild("Lobby") and workspace.Lobby:FindFirstChild("Gym")) or (workspace:FindFirstChild("Lobby") and workspace.Lobby:FindFirstChild("Stations") and workspace.Lobby.Stations:FindFirstChild("RebirthShrine")) then
        return "GloryBound ⚔️", "glorybound.luau"
    end
    if O0l0lOI == 10770748262 or II0OIlI == 83869074416117 or II0OIlI == 85423571424083 or (game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("TowerDefense")) then
        return "Anime Galaxies ✨", "anime_galaxies.luau"
    end
    if O0l0lOI == 10769401924 or II0OIlI == 117483759937632 or game:GetService("ReplicatedStorage"):FindFirstChild("HalloweenRemotes") or workspace:FindFirstChild("Pumpkins") then
        return "Hunting Together 🎃", "hunting_together.luau"
    end
    if O0l0lOI == 10700618962 or II0OIlI == 132767904294856 or game:GetService("ReplicatedStorage"):FindFirstChild("FootballRemotes") or workspace:FindFirstChild("Goals") then
        return "Blue Lock Farm ⚽", "blue_lock_farm.luau"
    end
    if O0l0lOI == 10766972131 or II0OIlI == 120219252362013 or game:GetService("ReplicatedStorage"):FindFirstChild("AnimalRemotes") or workspace:FindFirstChild("FeederStands") then
        return "Throw Food For Animals 🥪", "throw_food.luau"
    end
    if O0l0lOI == 10772794231 or II0OIlI == 117419079466193 or game:GetService("ReplicatedStorage"):FindFirstChild("RCDrive") or workspace:FindFirstChild("MyCar") then
        return "Raycity RB 🏎️", "raycity_rb.luau"
    end
    local I100I1l, I_l_1_l = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(II0OIlI) end)
    if I100I1l and I_l_1_l and I_l_1_l.Name then
        local lOII0Il = I_l_1_l.Name:lower()
        if lOII0Il:find("pet hunt party") or lOII0Il:find("pet hunt") then
            return "Pet Hunt Party 🐾", "pet_hunt_party.luau"
        end
        if lOII0Il:find("paquete de anime") or lOII0Il:find("robar un paquete") or lOII0Il:find("steal an anime pack") then
            return "Robar un paquete de anime 📦", "robar_un_paquete_de_anime.luau"
        end
        if lOII0Il:find("shoot arrows") or lOII0Il:find("arrows for animals") then
            return "Shoot Arrows For Animals! 🏹", "shoot_arrows_for_animals.luau"
        end
        if lOII0Il:find("summon a pet army") or lOII0Il:find("pet army") then
            return "Summon a Pet Army 🐲", "summon_a_pet_army.luau"
        end
        if lOII0Il:find("throw a seed") or lOII0Il:find("throw a seeds") then
            return "Throw a Seed 🌱", "throw_a_seed.luau"
        end
        if lOII0Il:find("jump for cases") or lOII0Il:find("jump for case") then
            return "Jump for Cases🎲", "jump_for_cases.luau"
        end
        if lOII0Il:find("net a fish") or lOII0Il:find("fishing") then
            return "Net a Fish! 🐟", "net_a_fish.luau"
        end
        if lOII0Il:find("grimorio") or lOII0Il:find("grimoire") or lOII0Il:find("clover") then
            return "Era dos Grimórios 📖", "era_dos_grimorios.luau"
        end
        if lOII0Il:find("glorybound") or lOII0Il:find("gladiator") or lOII0Il:find("trials") then
            return "GloryBound ⚔️", "glorybound.luau"
        end
        if lOII0Il:find("anime galaxies") then
            return "Anime Galaxies ✨", "anime_galaxies.luau"
        end
        if lOII0Il:find("hunting together") then
            return "Hunting Together 🎃", "hunting_together.luau"
        end
        if lOII0Il:find("blue lock") then
            return "Blue Lock Farm ⚽", "blue_lock_farm.luau"
        end
        if lOII0Il:find("throw food") then
            return "Throw Food For Animals 🥪", "throw_food.luau"
        end
        if lOII0Il:find("raycity") then
            return "Raycity RB 🏎️", "raycity_rb.luau"
        end
        if lOII0Il:find("anime pixel") or lOII0Il:find("pixel legends") then
            return "Anime Pixel Legends ⚔️", "anime_pixel_legends.luau"
        end
        if lOII0Il:find("pixel rangers") then
            return "Pixel Rangers ⚔️", "pixel_rangers.luau"
        end
    end
    return nil, nil
end

local gameTitle, gameScriptFile = detectGame()
if not gameScriptFile or gameScriptFile ~= "anime_pixel_legends.luau" then
    if getgenv then
        getgenv()._SongHubLoading = false
    end
    warn("[Song Hub] ❌ This loader only supports Anime Pixel Legends. Current PlaceId: " .. tostring(game.PlaceId) .. " (detected: " .. tostring(gameTitle or "unsupported game") .. ")")
    return
end
local cleanScriptFile = "anime_pixel_legends.luau"

local HttpService = game:GetService("HttpService")
local edgeUrls = {"https://song-hub-whitelist.song-hub-cloudflare-worker.workers.dev"}
local edgeIndex = 1
local activeEdgeUrl = edgeUrls[edgeIndex]
local verifyKeyUrl = activeEdgeUrl .. "/api/verify-key"
local function rotateEdgeUrl(O00lO_l)
    if #edgeUrls <= 1 then
        return false
    end
    local O_001Il = edgeUrls[edgeIndex]
    if type(O00lO_l) == "string" and #O00lO_l > 0 and O00lO_l ~= O_001Il then
        return true
    end
    edgeIndex = (edgeIndex % #edgeUrls) + 1
    activeEdgeUrl = edgeUrls[edgeIndex]
    verifyKeyUrl = activeEdgeUrl .. "/api/verify-key"
    if getgenv then
        getgenv()._SongHubActiveEdgeUrl = activeEdgeUrl
    end
    return true
end
if getgenv then
    getgenv()._SongHubActiveEdgeUrl = activeEdgeUrl
end
local requireTicket = true
local function normalizeKey(ll1IllIII)
    if type(ll1IllIII) ~= "string" then
        return ""
    end
    local O101OlIlI = ll1IllIII:gsub("\226\128[\139\140\141]", ""):gsub("\239\187\191", ""):gsub("\194\160", " "):gsub("\226\128[\144\145\146\147\148\149]", "-"):gsub("−", "-"):gsub("－", "-"):gsub("ฟรี", "FREE"):upper():gsub("%s*%-%s*", "-")
    local IlOIllIOI = O101OlIlI:match("FREE%-%w+%-%w+%-%w+") or O101OlIlI:match("GALAXY%-%w+%-%w+%-%w+") or O101OlIlI:match("PREMIUM%-%w+%-%w+%-%w+") or O101OlIlI:match("SONGHUB%-%w+%-%w+%-%w+") or O101OlIlI:match("VIP%-%w+%-%w+%-%w+") or O101OlIlI:match("%w%w+%-%w%w+%-%w%w+%-%w%w+%-%w%w+") or O101OlIlI:match("%w%w+%-%w%w+%-%w%w+%-%w%w+") or O101OlIlI:match("%w%w+%-%w%w+%-%w%w+")
    if IlOIllIOI then
        return IlOIllIOI
    end
    return O101OlIlI:gsub("[^%w%-_]+", "")
end
local function getDeviceHwid()
    local function l00lOlI1l(ll_1OlI_l)
        if type(ll_1OlI_l) ~= "function" then
            return nil
        end
        local I01l_lIIl, I_llIlIll = pcall(ll_1OlI_l)
        if I01l_lIIl and I_llIlIll ~= nil then
            local lO0l1lIOO = tostring(I_llIlIll):gsub("[%c]", ""):gsub("^%s+", ""):gsub("%s+$", "")
            if #lO0l1lIOO > 0 and lO0l1lIOO ~= "nil" then
                return lO0l1lIOO
            end
        end
        return nil
    end
    local IO_11lI0O = l00lOlI1l(gethwid) or l00lOlI1l(get_hwid)
    if IO_11lI0O then
        return IO_11lI0O
    end
    local I0lIllI1O, Il_0_lI_O = pcall(function() return game:GetService("RbxAnalyticsService"):GetClientId() end)
    if I0lIllI1O and Il_0_lI_O and #tostring(Il_0_lI_O) > 0 then
        return "RBX_" .. tostring(Il_0_lI_O):gsub("[%c]", "")
    end
    local lIOOOlIII = LocalPlayer and LocalPlayer.UserId or 0
    if identifyexecutor then
        local OI1OOlIlI, l1lI0lIOI = pcall(identifyexecutor)
        if OI1OOlIlI and l1lI0lIOI and #tostring(l1lI0lIOI) > 0 then
            return tostring(l1lI0lIOI):gsub("[%c]", "") .. "_" .. tostring(lIOOOlIII)
        end
    end
    return "DEVICE_" .. tostring(lIOOOlIII)
end
local function getHttpTransports()
    local OI__IlI1l = {}
    local OIlO_lI_l = {}
    local function I__0_lIIl(OO1OOlIll, IO11IlIOO)
        if type(IO11IlIOO) == "function" and not OIlO_lI_l[IO11IlIOO] then
            OIlO_lI_l[IO11IlIOO] = true
            table.insert(OI__IlI1l, {["name"] = OO1OOlIll, ["fn"] = IO11IlIOO})
        end
    end
    I__0_lIIl("boot_request", bootRequest)
    I__0_lIIl("request", request)
    I__0_lIIl("http.request", type(http) == "table" and http.request or nil)
    I__0_lIIl("http_request", http_request)
    I__0_lIIl("syn.request", type(syn) == "table" and syn.request or nil)
    I__0_lIIl("fluxus.request", type(fluxus) == "table" and fluxus.request or nil)
    I__0_lIIl("krnl.request", type(krnl) == "table" and krnl.request or nil)
    return OI__IlI1l
end
local function parseHttpResponse(IlO1llI1O)
    if type(IlO1llI1O) == "string" then
        return 200, IlO1llI1O
    end
    if type(IlO1llI1O) == "table" then
        local O0_lIlI_O = tonumber(IlO1llI1O.StatusCode or IlO1llI1O.status_code or IlO1llI1O.Status or IlO1llI1O.status)
        local l_1IllIII = IlO1llI1O.Body or IlO1llI1O.body or IlO1llI1O.Content or IlO1llI1O.content or IlO1llI1O.Data or IlO1llI1O.data or IlO1llI1O.responseText
        return O0_lIlI_O, l_1IllIII
    end
    return nil, nil
end
local function buildQueryUrl(O00I1lIOI, lO0OIlI0I)
    local O1l1llI1l = {"softStatus=1", "_ts=" .. tostring(os.time()) .. "_" .. tostring(math.random(1000, 9999))}
    if type(lO0OIlI0I) == "table" then
        for l_I0OlI_l, O_1l_lIIl in pairs(lO0OIlI0I) do
            if O_1l_lIIl ~= nil then
                local O0llOlIll = tostring(O_1l_lIIl):gsub("[%c]", "")
                local Il00IlIOO, O0I01lI0O = pcall(function() return HttpService:UrlEncode(O0llOlIll) end)
                table.insert(O1l1llI1l, tostring(l_I0OlI_l) .. "=" .. (Il00IlIOO and O0I01lI0O or O0llOlIll))
            end
        end
    end
    return activeEdgeUrl .. O00I1lIOI .. "?" .. table.concat(O1l1llI1l, "&")
end
local function parseJsonObject(Ol100lI_O)
    if type(Ol100lI_O) ~= "string" then
        return nil
    end
    local l0l_IOIII = Ol100lI_O:gsub("^%s+", ""):gsub("%s+$", "")
    if #l0l_IOIII == 0 or l0l_IOIII:sub(1, 1) ~= "{" then
        return nil
    end
    local lOII1OIlI = nil
    pcall(function() lOII1OIlI = HttpService:JSONDecode(l0l_IOIII) end)
    if type(lOII1OIlI) == "table" and (lOII1OIlI.success ~= nil or lOII1OIlI.active ~= nil or lOII1OIlI.code ~= nil or lOII1OIlI.message ~= nil) then
        return lOII1OIlI
    end
    return nil
end
local function apiRequest(l0OOIOI0I, Il0_lOI1l, IIIIlOI_l, l001OOIIl)
    local O_1OlOIll = getHttpTransports()
    local Il00lOIOO = (Il0_lOI1l == "POST" and type(IIIIlOI_l) == "table") and HttpService:JSONEncode(IIIIlOI_l) or nil
    local llOIIOI0O = false
    local Ol111OI1O = {}
    local function I_OlOOI_O(I_11_OIII, O_1__OIlI)
        if tonumber(I_11_OIII) == 429 then
            return true
        end
        if type(O_1__OIlI) == "string" then
            if O_1__OIlI:find("error code: 1027", 1, true) or O_1__OIlI:find("temporarily rate limited", 1, true) then
                return true
            end
        end
        return false
    end
    for lI_1OOIOI = 1, #edgeUrls do
        local O_01lOI0I = activeEdgeUrl
        local O1__IOI1l = O_01lOI0I .. l0OOIOI0I
        local II_OOOI_l = buildQueryUrl(l0OOIOI0I, l001OOIIl)
        local OOI0OOIIl = {}
        local l1IO0OIll = false
        local OOOOIOIOO = false
        local O0_0OOI0O = false
        local function l0OI1OI1O(O1lOlOI_O)
            for IIOIIOIII, l1000OIlI in ipairs(O_1OlOIll) do
                local l00l0OIOI = (O1lOlOI_O == "POST" and Il00lOIOO) and {["Url"] = O1__IOI1l, ["Method"] = "POST", ["Headers"] = {["Content-Type"] = "application/json", ["Accept"] = "application/json"}, ["Body"] = Il00lOIOO} or {["Url"] = II_OOOI_l, ["Method"] = "GET"}
                local llllIOI0I, OI_OOOI1l = pcall(l1000OIlI.fn, l00l0OIOI)
                if llllIOI0I and OI_OOOI1l ~= nil then
                    local IO1I0OI_l, OlI0_OIIl = parseHttpResponse(OI_OOOI1l)
                    if I_OlOOI_O(IO1I0OI_l, OlI0_OIIl) then
                        l1IO0OIll = true
                        O0_0OOI0O = true
                        table.insert(OOI0OOIIl, l1000OIlI.name .. ":" .. O1lOlOI_O .. "=429(rate-limit)")
                        return false, nil, 429
                    end
                    local IlI11OIll = parseJsonObject(OlI0_OIIl)
                    if IlI11OIll then
                        if getgenv then
                            getgenv()._SongHubPreferredTransport = "request"
                        end
                        return true, IlI11OIll, IO1I0OI_l or 200
                    end
                    if IO1I0OI_l and IO1I0OI_l >= 200 and IO1I0OI_l < 600 then
                        O0_0OOI0O = true
                    end
                    if IO1I0OI_l and IO1I0OI_l >= 500 and IO1I0OI_l < 600 then
                        OOOOIOIOO = true
                        table.insert(OOI0OOIIl, l1000OIlI.name .. ":" .. O1lOlOI_O .. "=s" .. tostring(IO1I0OI_l))
                        return false, nil, IO1I0OI_l
                    end
                    local l_0OIOIOO = (type(OlI0_OIIl) == "string" and #OlI0_OIIl > 0) and (OlI0_OIIl:sub(1, 32):gsub("[\r\n]+", " ")) or "empty"
                    table.insert(OOI0OOIIl, l1000OIlI.name .. ":" .. O1lOlOI_O .. "=s" .. tostring(IO1I0OI_l) .. "(" .. l_0OIOIOO .. ")")
                    if O0_0OOI0O then
                        return false, nil, IO1I0OI_l
                    end
                else
                    table.insert(OOI0OOIIl, l1000OIlI.name .. ":" .. O1lOlOI_O .. "=err")
                end
            end
            return false, nil, nil
        end
        local function lI11OOI0O()
            if O0_0OOI0O or l1IO0OIll or OOOOIOIOO then
                return false, nil, l1IO0OIll and 429 or 503
            end
            local Ol1lIOI1O = { {["name"] = "game:HttpGet", ["fn"] = function(OOlO_OI_O) return game:HttpGet(OOlO_OI_O) end}, }
            if type(HttpGet) == "function" then
                table.insert(Ol1lIOI1O, {["name"] = "HttpGet", ["fn"] = function(OOI__0III) return HttpGet(OOI__0III) end})
            end
            table.insert(Ol1lIOI1O, {["name"] = "HttpGetAsync", ["fn"] = function(OO_ll0IlI) return game:HttpGetAsync(OO_ll0IlI) end})
            for IIIOI0IOI, lIO__0I0I in ipairs(Ol1lIOI1O) do
                local I0IO00I1l, I_llI0I_l = pcall(lIO__0I0I.fn, II_OOOI_l)
                if I0IO00I1l and type(I_llI0I_l) == "string" then
                    O0_0OOI0O = true
                    if I_OlOOI_O(nil, I_llI0I_l) then
                        l1IO0OIll = true
                        table.insert(OOI0OOIIl, lIO__0I0I.name .. "=429(rate-limit)")
                        return false, nil, 429
                    end
                    local lOOl00IIl = parseJsonObject(I_llI0I_l)
                    if lOOl00IIl then
                        if getgenv then
                            getgenv()._SongHubPreferredTransport = "httpget"
                        end
                        return true, lOOl00IIl, 200
                    end
                    local I01Il0Ill = #I_llI0I_l > 0 and (I_llI0I_l:sub(1, 32):gsub("[\r\n]+", " ")) or "empty"
                    table.insert(OOI0OOIIl, lIO__0I0I.name .. "=bad(" .. I01Il0Ill .. ")")
                    return false, nil, nil
                else
                    local OI_l00IOO = tostring(I_llI0I_l):gsub("[\r\n]+", " "):sub(1, 44)
                    if OI_l00IOO:find("429", 1, true) then
                        l1IO0OIll = true
                        O0_0OOI0O = true
                        table.insert(OOI0OOIIl, lIO__0I0I.name .. "=429(rate-limit)")
                        return false, nil, 429
                    end
                    if OI_l00IOO:find("502", 1, true) or OI_l00IOO:find("503", 1, true) or OI_l00IOO:find("504", 1, true) then
                        OOOOIOIOO = true
                        O0_0OOI0O = true
                        table.insert(OOI0OOIIl, lIO__0I0I.name .. "=5xx(" .. OI_l00IOO .. ")")
                        return false, nil, 503
                    end
                    table.insert(OOI0OOIIl, lIO__0I0I.name .. "=err(" .. OI_l00IOO .. ")")
                end
            end
            return false, nil, nil
        end
        local O1Ol00I0O = getgenv and getgenv()._SongHubPreferredTransport == "httpget"
        local O1l100I1O = nil
        if O1Ol00I0O then
            local O1OIO0I_O, ll1O00III, OI_000IlI = lI11OOI0O()
            if O1OIO0I_O then
                return true, ll1O00III, OI_000IlI
            end
            O1l100I1O = OI_000IlI or O1l100I1O
            if not O0_0OOI0O and not l1IO0OIll and not OOOOIOIOO and Il0_lOI1l == "POST" and Il00lOIOO then
                local I0_O00IOI, I00Ol0I0I, OOI_00I1l = l0OI1OI1O("POST")
                if I0_O00IOI then
                    return true, I00Ol0I0I, OOI_00I1l
                end
                O1l100I1O = OOI_00I1l or O1l100I1O
            end
            if not O0_0OOI0O and not l1IO0OIll and not OOOOIOIOO then
                local O11000I_l, OO_I_0IIl, II__l0Ill = l0OI1OI1O("GET")
                if O11000I_l then
                    return true, OO_I_0IIl, II__l0Ill
                end
                O1l100I1O = II__l0Ill or O1l100I1O
            end
        else
            if Il0_lOI1l == "POST" and Il00lOIOO then
                local ll0I00IOO, lI1_O0I0O, lOO0_0I1O = l0OI1OI1O("POST")
                if ll0I00IOO then
                    return true, lI1_O0I0O, lOO0_0I1O
                end
                O1l100I1O = lOO0_0I1O or O1l100I1O
            end
            if not O0_0OOI0O and not l1IO0OIll and not OOOOIOIOO then
                local I0_0_0I_O, Il1I00III, OO_1_0IlI = lI11OOI0O()
                if I0_0_0I_O then
                    return true, Il1I00III, OO_1_0IlI
                end
                O1l100I1O = OO_1_0IlI or O1l100I1O
            end
            if not O0_0OOI0O and not l1IO0OIll and not OOOOIOIOO then
                local OIO1I0IOI, OI__l0I0I, l11lO0I1l = l0OI1OI1O("GET")
                if OIO1I0IOI then
                    return true, OI__l0I0I, l11lO0I1l
                end
                O1l100I1O = l11lO0I1l or O1l100I1O
            end
        end
        llOIIOI0O = l1IO0OIll
        for lO0_l0I_l, ll0000IIl in ipairs(OOI0OOIIl) do
            table.insert(Ol111OI1O, ll0000IIl)
        end
        if lI_1OOIOI < #edgeUrls and rotateEdgeUrl(O_01lOI0I) then
        else
            if llOIIOI0O then
                return false, nil, 429, 429
            end
            local I11II0Ill = #Ol111OI1O > 0 and (" [" .. table.concat(Ol111OI1O, "; "):sub(1, 140) .. "]") or " [No HTTP transport]"
            return false, nil, I11II0Ill, O1l100I1O
        end
    end
    if llOIIOI0O then
        return false, nil, 429, 429
    end
    local IlOII0IOO = #Ol111OI1O > 0 and (" [" .. table.concat(Ol111OI1O, "; "):sub(1, 140) .. "]") or " [No HTTP transport]"
    return false, nil, IlOII0IOO, nil
end
local function closeSession(IO0_00I1O)
    if type(IO0_00I1O) ~= "string" or #IO0_00I1O == 0 then
        return
    end
    if IO0_00I1O:sub(1, 3) == "wl." then
        return
    end
    pcall(function() apiRequest("/api/v1/session/close", "POST", {["sessionToken"] = IO0_00I1O}, {["sessionToken"] = IO0_00I1O}) end)
end
local function mul32(I1I001lII, lI1011llI)
    local ll1l_1lOI = bit32.band(I1I001lII, 65535) * lI1011llI
    local lIl_11l0I = bit32.band(bit32.rshift(I1I001lII, 16) * lI1011llI, 65535) * 65536
    return (ll1l_1lOI + lIl_11l0I) % 4294967296
end
local function fnv1a32(l0O0O1l_l)
    local I_0ll1lIl = 2166136261
    for I1Ol11lll = 1, #l0O0O1l_l do
        I_0ll1lIl = mul32(bit32.bxor(I_0ll1lIl, string.byte(l0O0O1l_l, I1Ol11lll)), 16777619)
    end
    return I_0ll1lIl
end
local function computeClientSig(ll_0_1l0O, O1IlI1l1O, lI_1I1l_O, ll0O_1lII, I_Il11llI, OII_O1lOI)
    local IIOO01l0I = tostring(ll_0_1l0O or "") .. "|" .. tostring(O1IlI1l1O or "") .. "|" .. tostring(lI_1I1l_O or 0) .. "|" .. tostring(ll0O_1lII or "") .. "|" .. tostring(I_Il11llI or "") .. "|" .. tostring(OII_O1lOI or 0) .. "|SH_CLIENT_PROOF_V4_91A7"
    return string.format("%08x", fnv1a32(IIOO01l0I))
end
local serverTimeOffset = 0
local function syncServerTime(O_0I11lIl)
    local ll1O11lll = tonumber(O_0I11lIl)
    if ll1O11lll and ll1O11lll > 1700000000 then
        serverTimeOffset = math.floor(ll1O11lll - os.time())
    end
end
local function getSyncedTime()
    return os.time() + serverTimeOffset
end
local function verifyKey(l_1Ol1l1O)
    local I0_111l_O = normalizeKey(l_1Ol1l1O)
    local I_1lI1lII = getDeviceHwid()
    local Ol_OO1llI = LocalPlayer and LocalPlayer.UserId or 0
    local OIOlO1lOI = LocalPlayer and LocalPlayer.Name or ""
    local O0I_l1l0I = game.JobId or ""
    local Il_1_1l1l = tostring(game.PlaceId or "")
    local l_0Ol1l_l = tostring(game.GameId or "")
    local l0_0l1lIl = getSyncedTime()
    local Il0I11lll = computeClientSig(I0_111l_O, I_1lI1lII, Ol_OO1llI, Il_1_1l1l, O0I_l1l0I, l0_0l1lIl)
    local I00IO1lOO = {["key"] = I0_111l_O, ["hwid"] = I_1lI1lII, ["userId"] = Ol_OO1llI, ["username"] = OIOlO1lOI, ["jobId"] = O0I_l1l0I, ["placeId"] = Il_1_1l1l, ["gameId"] = l_0Ol1l_l, ["ts"] = l0_0l1lIl, ["clientSig"] = Il0I11lll}
    local I_0_O1l0O, l11lI1l1O, IOO__1l_O, Ol_0l_lII = apiRequest("/api/verify-key", "POST", I00IO1lOO, I00IO1lOO)
    if not I_0_O1l0O or type(l11lI1l1O) ~= "table" then
        local O1lll_llI = tonumber(Ol_0l_lII) or tonumber(IOO__1l_O)
        local O0O00_lOI = (O1lll_llI == 429)
        local l1I_I_l0I = (O1lll_llI ~= nil and O1lll_llI >= 400 and O1lll_llI < 500 and not O0O00_lOI)
        return false, {["networkError"] = (not O0O00_lOI and not l1I_I_l0I), ["rateLimited"] = O0O00_lOI, ["httpStatus"] = O1lll_llI, ["code"] = O0O00_lOI and "RATE_LIMITED" or (l1I_I_l0I and ("HTTP_" .. tostring(O1lll_llI)) or "NETWORK_ERROR"), ["message"] = O0O00_lOI and "Cloudflare Edge temporarily rate limited (HTTP 429). Please retry shortly." or ("Could not connect to Cloudflare Auth Edge!" .. (type(IOO__1l_O) == "string" and IOO__1l_O or (O1lll_llI and (" [HTTP " .. tostring(O1lll_llI) .. "]") or "")))}
    end
    syncServerTime(l11lI1l1O.serverTime)
    requireTicket = (l11lI1l1O.requireTicket ~= false)
    return l11lI1l1O.success == true, l11lI1l1O
end
local function fetchScriptTicket(O_O1__l_l)
    if type(O_O1__l_l) ~= "string" or #O_O1__l_l == 0 then
        return nil, "MISSING_TOKEN"
    end
    local III___lIl = getDeviceHwid()
    local O1100_lll = LocalPlayer and LocalPlayer.UserId or 0
    local I_010_lOO = tostring(game.PlaceId or "")
    local O0I0O_l0O = tostring(game.GameId or "")
    local O_0ll_l1O = game.JobId or ""
    local O0III_l_O = getSyncedTime()
    local Oll_l_lII = computeClientSig(O_O1__l_l, III___lIl, O1100_lll, I_010_lOO, O_0ll_l1O, O0III_l_O)
    local lOlII_llI = {["sessionToken"] = O_O1__l_l, ["hwid"] = III___lIl, ["userId"] = O1100_lll, ["placeId"] = I_010_lOO, ["gameId"] = O0I0O_l0O, ["jobId"] = O_0ll_l1O, ["ts"] = O0III_l_O, ["clientSig"] = Oll_l_lII}
    local l1O1O_lOI, IO11__l0I = apiRequest("/api/v1/script-ticket", "POST", lOlII_llI, lOlII_llI)
    if l1O1O_lOI and type(IO11__l0I) == "table" then
        syncServerTime(IO11__l0I.serverTime)
        if IO11__l0I.success == true and type(IO11__l0I.scriptTicket) == "string" and #IO11__l0I.scriptTicket > 16 then
            return IO11__l0I.scriptTicket, nil
        end
    end
    local IIOlO_l1l = (type(IO11__l0I) == "table" and (IO11__l0I.code or IO11__l0I.message)) or "TICKET_FAILED"
    return nil, IIOlO_l1l
end
local function isInvalidKeyCode(IlI00_lll)
    return IlI00_lll == "KEY_EXPIRED" or IlI00_lll == "KEY_REVOKED" or IlI00_lll == "KEY_DELETED" or IlI00_lll == "INVALID_KEY"
end

-- Loader adaptation: never read or write saved license-key files and never keep
-- a saved-key slot in getgenv(). Only in-memory key copies are cleared here.
local function clearSavedKey()
    if getgenv then
        local env = getgenv()
        env._SongHubSavedKey = nil
        env.SONG_HUB_KEY = nil
        env.SONG_HUB_LICENSE_KEY = nil
        env._SongHubKey = nil
        env._SongHubInputKey = nil
    end
end
local function cleanupHubUi()
    if getgenv then
        local Oll01Illl = getgenv()._SongHubRevokeCallbacks
        if type(Oll01Illl) == "table" then
            getgenv()._SongHubRevokeCallbacks = {}
            for OlI0lIlOO, OOl00Il0O in pairs(Oll01Illl) do
                if type(OOl00Il0O) == "function" then
                    pcall(OOl00Il0O)
                end
            end
        end
        if getgenv().AnimeGalaxiesHubShutdown then
            pcall(getgenv().AnimeGalaxiesHubShutdown)
        end
        if type(getgenv()._PRCleanup) == "function" then
            pcall(getgenv()._PRCleanup)
        end
        local IOl1OIl1O = {"_SongHubKeyPromptWindow", "_HT_CurrentWindow", "__BlueLockFarmWindow", "__ThrowFoodWindow", "_JFC_Window", "_NetAFish_Window", "_Grimorio_Window", "_GB_Window", "__RaycityHubWindow", "_AG_Window", "_PR_Window"}
        getgenv()._SongHubKeyPromptOpen = false
        for IlOI_Il_O, O1I00IlII in ipairs(IOl1OIl1O) do
            local lI_llIllI = getgenv()[O1I00IlII]
            if lI_llIllI and type(lI_llIllI) == "table" and lI_llIllI.Destroy then
                pcall(function() lI_llIllI:Destroy() end)
            end
            getgenv()[O1I00IlII] = nil
        end
        if getgenv()._HT_WindUI and type(getgenv()._HT_WindUI) == "table" then
            pcall(function() local l1l10IlOI = getgenv()._HT_WindUI if l1l10IlOI.ScreenGui then l1l10IlOI.ScreenGui:Destroy() end if l1l10IlOI.NotificationGui then l1l10IlOI.NotificationGui:Destroy() end if l1l10IlOI.DropdownGui then l1l10IlOI.DropdownGui:Destroy() end if l1l10IlOI.TooltipGui then l1l10IlOI.TooltipGui:Destroy() end; end)
            getgenv()._HT_WindUI = nil
        end
        getgenv()._HT_ScriptRunId = - 1
        getgenv()._HuntingTogetherRunning = false
        getgenv()._AG_RUNNING = nil
        getgenv().__BlueLockFarmRunId = - 1
        getgenv()._GrimorioRunId = - 1
        getgenv()._GloryBoundRunId = - 1
        getgenv()._JumpForCasesRunning = - 1
        getgenv()._NetAFishRunId = - 1
        getgenv().__RaycityHubRunId = - 1
        getgenv().__ThrowFoodRunId = - 1
        getgenv()._PixelRangersRunning = false
    end
    pcall(function() local O01I0Il0I = {} pcall(function() if gethui then table.insert(O01I0Il0I, gethui()) end end) pcall(function() local OIOOlIl1l = game:GetService("CoreGui") table.insert(O01I0Il0I, OIOOlIl1l) local I_011Il_l = OIOOlIl1l:FindFirstChild("RobloxGui") if I_011Il_l then table.insert(O01I0Il0I, I_011Il_l) end end) pcall(function() if LocalPlayer then local O0011IlIl = LocalPlayer:FindFirstChildOfClass("PlayerGui") if O0011IlIl then table.insert(O01I0Il0I, O0011IlIl) end end end) for I0I11Illl, I00O0IlOO in ipairs(O01I0Il0I) do if I00O0IlOO then for Ill1IIl0O, lI_lIIl1O in ipairs(I00O0IlOO:GetChildren()) do if lI_lIIl1O:IsA("ScreenGui") then local lI1_IIl_O = lI_lIIl1O.Name if lI1_IIl_O:find("WindUI", 1, true) or lI1_IIl_O:find("SongHub", 1, true) or lI1_IIl_O:find("Raycity", 1, true) or lI1_IIl_O:find("Hunting", 1, true) or lI1_IIl_O:find("BlueLock", 1, true) or lI1_IIl_O:find("AnimeGalaxies", 1, true) or lI1_IIl_O:find("Grimorio", 1, true) or lI1_IIl_O:find("GloryBound", 1, true) or lI1_IIl_O:find("NetAFish", 1, true) or lI1_IIl_O:find("ThrowFood", 1, true) or lI1_IIl_O:find("JumpForCases", 1, true) or lI1_IIl_O:find("JFC", 1, true) then pcall(function() lI_lIIl1O:Destroy() end) end end end end end; end)
end

local function terminateSession(reason, showPrompt, clearKey)
    -- Adapted loader has no WindUI prompt; showPrompt is accepted for call-site
    -- compatibility with startHeartbeat but no UI or key prompt is opened.
    local message = (type(reason) == "string" and #reason > 0) and reason or "Your license key has expired or session was terminated."
    warn("[Song Hub] 🔒 Session Ended: " .. message)
    if getgenv then
        if getgenv()._SongHubShuttingDown then
            return
        end
        getgenv()._SongHubShuttingDown = true
        local activeToken = getgenv()._SongHubAuth and getgenv()._SongHubAuth.sessionToken
        getgenv()._SongHubSessionExpired = true
        getgenv()._SongHubSessionGeneration = (tonumber(getgenv()._SongHubSessionGeneration) or 0) + 1
        getgenv()._SongHubHeartbeatRunning = false
        getgenv()._SongHubLoading = false
        getgenv()._SongHubAuth = {["valid"] = false, ["revoked"] = true, ["reason"] = message, ["endedClock"] = os.clock()}
        if type(activeToken) == "string" and #activeToken > 0 then
            task.spawn(closeSession, activeToken)
        end
        local activeThread = getgenv()._SongHubActiveGameThread
        getgenv()._SongHubActiveGameThread = nil
        if activeThread then
            pcall(task.cancel, activeThread)
        end
    end
    if clearKey == true then
        clearSavedKey()
    end
    cleanupHubUi()
    if getgenv then
        getgenv()._SongHubShuttingDown = false
    end
end
local function computeAuthSig(lO0OlIlOO, OOI_IIl0O)
    local O0llOIl1O = tostring(lO0OlIlOO or "") .. "|" .. tostring(OOI_IIl0O or 0) .. "|SH_AUTH_2026_V3"
    local lOIlOIl_O = 2166136261
    for lOO_IllII = 1, #O0llOIl1O do
        lOIlOIl_O = (bit32.bxor(lOIlOIl_O, string.byte(O0llOIl1O, lOO_IllII)) * 16777619) % 4294967296
    end
    return string.format("%08x", lOIlOIl_O)
end
local function applySessionAuth(O1IlIllOI, I__1Oll0I)
    local O0O1lll1l = tonumber(O1IlIllOI and O1IlIllOI.serverTime)
    local lOOIIll_l = tonumber(O1IlIllOI and O1IlIllOI.expiresAt)
    local II_lOllIl = (O1IlIllOI and O1IlIllOI.whitelisted == true) or false
    local O1II0llll = nil
    if lOOIIll_l and lOOIIll_l > 0 then
        local l_IllllOO = (O0O1lll1l and O0O1lll1l > 0) and O0O1lll1l or os.time()
        local l0_llll0O = lOOIIll_l - l_IllllOO
        if l0_llll0O <= 0 then
            return false, "Your license key has expired."
        end
        O1II0llll = os.clock() + l0_llll0O
    end
    if getgenv then
        local I0I1Ill1O = (O1IlIllOI and O1IlIllOI.sessionToken) or ""
        local ll1O1ll_O = LocalPlayer and LocalPlayer.UserId or 0
        local IO_O1llII = os.clock()
        getgenv()._SongHubSessionGeneration = (tonumber(getgenv()._SongHubSessionGeneration) or 0) + 1
        getgenv()._SongHubSessionExpired = false
        getgenv()._SongHubShuttingDown = false
        getgenv()._SongHubKeyPromptOpen = false
        getgenv()._SongHubAuth = {["valid"] = true, ["revoked"] = false, ["whitelisted"] = II_lOllIl, ["key"] = I__1Oll0I or "", ["sessionToken"] = I0I1Ill1O, ["userId"] = ll1O1ll_O, ["sig"] = computeAuthSig(I0I1Ill1O, ll1O1ll_O), ["expiresAt"] = lOOIIll_l, ["serverTime"] = O0O1lll1l, ["expiresAtClock"] = O1II0llll, ["verifiedClock"] = IO_O1llII, ["lastHeartbeatClock"] = IO_O1llII, ["leaseUntil"] = IO_O1llII + (tonumber(O1IlIllOI and O1IlIllOI.leaseTtlSec) or 3000), }
    end
    return true, nil
end
local function startHeartbeat(O1100llOI, I_l_0ll0I, O000lll1l)
    if not O1100llOI or #O1100llOI == 0 then
        return
    end
    local lIO_0ll_l = getgenv and getgenv()._SongHubSessionGeneration or 0
    if getgenv then
        getgenv()._SongHubHeartbeatRunning = true
    end
    local l11l0llIl = O1100llOI
    if getgenv and type(getgenv()._SongHubAuth) == "table" and getgenv()._SongHubAuth.sessionToken and #getgenv()._SongHubAuth.sessionToken > 0 then
        l11l0llIl = getgenv()._SongHubAuth.sessionToken
    elseif type(O000lll1l) == "table" and tonumber(O000lll1l.expiresAt) and tonumber(O000lll1l.expiresAt) > 0 then
        applySessionAuth(O000lll1l, I_l_0ll0I)
        lIO_0ll_l = getgenv and getgenv()._SongHubSessionGeneration or lIO_0ll_l
    end
    local OOl_Illll = 0
    task.spawn(function() while true do if getgenv and (getgenv()._SongHubSessionExpired == true or getgenv()._SongHubSessionGeneration ~= lIO_0ll_l) then break end local OIO0_llOO = getgenv and getgenv()._SongHubAuth local l0l1lll0O = OIO0_llOO and tonumber(OIO0_llOO.expiresAtClock) or nil local OO0O_ll1O = (type(l11l0llIl) == "string" and l11l0llIl:sub(1, 3) == "wl.") local lO0lIll_O = (OO0O_ll1O and not l0l1lll0O) and (1800 + math.random(0, 120)) or (1200 + math.random(0, 120)) if l0l1lll0O then local IlO_OllII = l0l1lll0O - os.clock() if IlO_OllII <= 0 then lO0lIll_O = 0 elseif IlO_OllII < lO0lIll_O then lO0lIll_O = math.max(0.5, IlO_OllII) end end if lO0lIll_O > 0 then task.wait(lO0lIll_O) end if getgenv and (getgenv()._SongHubSessionExpired == true or getgenv()._SongHubSessionGeneration ~= lIO_0ll_l) then break end OIO0_llOO = getgenv and getgenv()._SongHubAuth l0l1lll0O = OIO0_llOO and tonumber(OIO0_llOO.expiresAtClock) or nil local O0l_llllI = {["sessionToken"] = l11l0llIl, ["key"] = I_l_0ll0I or "", ["hwid"] = getDeviceHwid(), ["userId"] = LocalPlayer and LocalPlayer.UserId or 0, ["username"] = LocalPlayer and LocalPlayer.Name or "", ["jobId"] = game.JobId or "", ["placeId"] = tostring(game.PlaceId or "")} local I__1IllOI, lO011ll0I = apiRequest("/api/v1/heartbeat", "POST", O0l_llllI, O0l_llllI) if getgenv and (getgenv()._SongHubSessionExpired == true or getgenv()._SongHubSessionGeneration ~= lIO_0ll_l) then break end local O00lOll1l = false local O1OI0ll_l = false local IllO_llIl = "Your license key has expired or session was closed." local I0011llll = false if I__1IllOI and type(lO011ll0I) == "table" then if lO011ll0I.active == true then I0011llll = true OOl_Illll = 0 if type(lO011ll0I.refreshedToken) == "string" and #lO011ll0I.refreshedToken > 0 then l11l0llIl = lO011ll0I.refreshedToken if OIO0_llOO then OIO0_llOO.sessionToken = l11l0llIl end end if OIO0_llOO then OIO0_llOO.lastHeartbeatClock = os.clock() OIO0_llOO.leaseUntil = os.clock() + (tonumber(lO011ll0I.leaseTtlSec) or 3000) OIO0_llOO.sig = computeAuthSig(l11l0llIl, LocalPlayer and LocalPlayer.UserId or 0) end local I0O1IllOO = tonumber(lO011ll0I.expiresAt) local OlI_Ill0O = tonumber(lO011ll0I.serverTime) if lO011ll0I.whitelisted == true and (not I0O1IllOO or I0O1IllOO <= 0) then if OIO0_llOO then OIO0_llOO.expiresAt = nil OIO0_llOO.expiresAtClock = nil end l0l1lll0O = nil elseif I0O1IllOO and I0O1IllOO > 0 then local O0O11ll1O = (OlI_Ill0O and OlI_Ill0O > 0) and OlI_Ill0O or os.time() local l1Illll_O = I0O1IllOO - O0O11ll1O if l1Illll_O <= 0 then O00lOll1l = true O1OI0ll_l = true IllO_llIl = "Your license key has expired." elseif OIO0_llOO then OIO0_llOO.expiresAt = I0O1IllOO OIO0_llOO.serverTime = OlI_Ill0O OIO0_llOO.expiresAtClock = os.clock() + l1Illll_O l0l1lll0O = OIO0_llOO.expiresAtClock end end elseif lO011ll0I.active == false or lO011ll0I.success == false then local O_Il_OOII = tostring(lO011ll0I.code or "") if type(lO011ll0I.message) == "string" and #lO011ll0I.message > 0 then IllO_llIl = lO011ll0I.message end if O_Il_OOII == "KEY_EXPIRED" or O_Il_OOII == "KEY_REVOKED" then O00lOll1l = true O1OI0ll_l = true elseif O_Il_OOII == "WHITELIST_REMOVED" then O00lOll1l = true O1OI0ll_l = false elseif O_Il_OOII == "STATE_ERROR" or O_Il_OOII == "DO_THROW" then else if O_Il_OOII == "KEY_DELETED" or O_Il_OOII == "INVALID_KEY" then task.wait(1.5) end local I0O_lOOlI, lIO0_OOOI = verifyKey(I_l_0ll0I or "") if getgenv and (getgenv()._SongHubSessionExpired == true or getgenv()._SongHubSessionGeneration ~= lIO_0ll_l) then break end if I0O_lOOlI and type(lIO0_OOOI) == "table" then I0011llll = true OOl_Illll = 0 if type(lIO0_OOOI.sessionToken) == "string" and #lIO0_OOOI.sessionToken > 0 then l11l0llIl = lIO0_OOOI.sessionToken if OIO0_llOO then OIO0_llOO.sessionToken = l11l0llIl end end if OIO0_llOO then OIO0_llOO.lastHeartbeatClock = os.clock() OIO0_llOO.leaseUntil = os.clock() + (tonumber(lIO0_OOOI.leaseTtlSec) or 3000) OIO0_llOO.sig = computeAuthSig(l11l0llIl, LocalPlayer and LocalPlayer.UserId or 0) end local Il1lIOO0I = tonumber(lIO0_OOOI.expiresAt) local l_1I_OO1l = tonumber(lIO0_OOOI.serverTime) if lIO0_OOOI.whitelisted == true and (not Il1lIOO0I or Il1lIOO0I <= 0) then if OIO0_llOO then OIO0_llOO.expiresAt = nil OIO0_llOO.expiresAtClock = nil end l0l1lll0O = nil elseif Il1lIOO0I and Il1lIOO0I > 0 then local l1_IIOO_l = (l_1I_OO1l and l_1I_OO1l > 0) and l_1I_OO1l or os.time() local Ol_I0OOIl = Il1lIOO0I - l1_IIOO_l if Ol_I0OOIl > 0 and OIO0_llOO then OIO0_llOO.expiresAt = Il1lIOO0I OIO0_llOO.serverTime = l_1I_OO1l OIO0_llOO.expiresAtClock = os.clock() + Ol_I0OOIl l0l1lll0O = OIO0_llOO.expiresAtClock end end elseif type(lIO0_OOOI) == "table" then local I_0OlOOll = tostring(lIO0_OOOI.code or "") if isInvalidKeyCode(I_0OlOOll) then O00lOll1l = true O1OI0ll_l = true if type(lIO0_OOOI.message) == "string" and #lIO0_OOOI.message > 0 then IllO_llIl = lIO0_OOOI.message end elseif I_0OlOOll == "HWID_MISMATCH" or I_0OlOOll == "MAX_SESSIONS_EXCEEDED" then OOl_Illll = OOl_Illll + 1 if OOl_Illll >= 2 then O00lOll1l = true O1OI0ll_l = false if type(lIO0_OOOI.message) == "string" and #lIO0_OOOI.message > 0 then IllO_llIl = lIO0_OOOI.message end end end end end end end if not O00lOll1l and not I0011llll and l0l1lll0O and os.clock() >= l0l1lll0O then O00lOll1l = true O1OI0ll_l = true IllO_llIl = "Your license key has expired." end if O00lOll1l then terminateSession(IllO_llIl, true, O1OI0ll_l) break end if not I0011llll and lO0lIll_O == 0 then task.wait(5) end end if getgenv and getgenv()._SongHubSessionGeneration == lIO_0ll_l then getgenv()._SongHubHeartbeatRunning = false end end)
    local lOIl0OOOO = false
    local OlO1IOO0O = false
    if getgenv then
        getgenv()._SongHubTeleporting = false
    end
    pcall(function() if LocalPlayer and LocalPlayer.OnTeleport then local Ol00OOO1O Ol00OOO1O = LocalPlayer.OnTeleport:Connect(function(l_l01OO_O) if getgenv and getgenv()._SongHubSessionGeneration ~= lIO_0ll_l then if Ol00OOO1O then pcall(function() Ol00OOO1O:Disconnect() end) end return end if l_l01OO_O == Enum.TeleportState.Started or l_l01OO_O == Enum.TeleportState.InProgress then OlO1IOO0O = true if getgenv then getgenv()._SongHubTeleporting = true end elseif l_l01OO_O == Enum.TeleportState.Failed then OlO1IOO0O = false if getgenv then getgenv()._SongHubTeleporting = false end end end) end end)
    local function I0I0IOOII()
        if lOIl0OOOO then
            return
        end
        if getgenv and getgenv()._SongHubSessionGeneration ~= lIO_0ll_l then
            return
        end
        if OlO1IOO0O or (getgenv and getgenv()._SongHubTeleporting == true) then
            return
        end
        if type(l11l0llIl) ~= "string" or #l11l0llIl == 0 or l11l0llIl:sub(1, 3) == "wl." then
            return
        end
        lOIl0OOOO = true
        closeSession(l11l0llIl)
    end
    pcall(function() local O0000OOlI = game:GetService("Players") if O0000OOlI and O0000OOlI.PlayerRemoving then local OOOl1OOOI OOOl1OOOI = O0000OOlI.PlayerRemoving:Connect(function(l01I_OO0I) if getgenv and getgenv()._SongHubSessionGeneration ~= lIO_0ll_l then if OOOl1OOOI then pcall(function() OOOl1OOOI:Disconnect() end) end return end if l01I_OO0I == LocalPlayer then I0I0IOOII() end end) end end)
    pcall(function() if LocalPlayer and LocalPlayer.AncestryChanged then local Oll01OO1l Oll01OO1l = LocalPlayer.AncestryChanged:Connect(function(OIl_OOO_l, IOl0lOOIl) if getgenv and getgenv()._SongHubSessionGeneration ~= lIO_0ll_l then if Oll01OO1l then pcall(function() Oll01OO1l:Disconnect() end) end return end if not IOl0lOOIl then I0I0IOOII() end end) end end)
    pcall(function() game:BindToClose(function() I0I0IOOII() end) end)
end
local B85_ALPHABET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~"
local b85DecodeMap = nil
local function decodeSHENC4(l_l11OO1O, O_ll1OO_O)
    if type(l_l11OO1O) ~= "string" or l_l11OO1O:sub(1, 7) ~= "SHENC4:" then
        return l_l11OO1O, nil
    end
    if type(O_ll1OO_O) ~= "table" or type(O_ll1OO_O.sessionToken) ~= "string" or #O_ll1OO_O.sessionToken == 0 then
        return nil, "missing envelope session context"
    end
    local O0000OOII, O0ll1OOlI, O0_0IOOOI = l_l11OO1O:match("^SHENC4:([0-9a-fA-F]+):(%d+):(.+)$")
    local l0O1IOO0I = tonumber(O0ll1OOlI)
    if not O0000OOII or not l0O1IOO0I or l0O1IOO0I <= 0 or not O0_0IOOOI or #O0_0IOOOI < 5 then
        return nil, "malformed SHENC4 envelope"
    end
    if not b85DecodeMap then
        b85DecodeMap = {}
        for O_OlIOO1l = 1, 85 do
            b85DecodeMap[string.byte(B85_ALPHABET, O_OlIOO1l)] = O_OlIOO1l - 1
        end
    end
    local Il0OlOO_l = fnv1a32(O_ll1OO_O.sessionToken .. "|" .. tostring(O_ll1OO_O.userId or 0) .. "|" .. O0000OOII .. "|SH_ENV4_K1")
    local l_O11OOIl = fnv1a32(O0000OOII .. "|" .. O_ll1OO_O.sessionToken .. "|" .. tostring(O_ll1OO_O.placeId or "") .. "|SH_ENV4_K2")
    local lOI1OOOll = bit32.band
    local l1_IOOOOO = bit32.bxor
    local O_I0_OO0O = bit32.rshift
    local I1lIIOO1O = string.byte
    local I0I0OOO_O = b85DecodeMap
    local OIIIl0OII = (type(buffer) == "table" and type(buffer.create) == "function" and type(buffer.writeu8) == "function" and type(buffer.tostring) == "function")
    local lO1l_0OlI = OIIIl0OII and buffer.create(l0O1IOO0I) or nil
    local OO1_10OOI = (not OIIIl0OII) and {} or nil
    local O00_00O0I = (not OIIIl0OII) and {} or nil
    local lOlI_0O1l = 0
    local lIOII0O_l = 1
    local l10__0OIl = string.char
    local I0I_00Oll = unpack or table.unpack
    local I0__I0OOO = 0
    local l1l100O0O = #O0_0IOOOI
    local OIOI_0O1O = 1
    local O1l__0O_O = {0, 0, 0, 0}
    while OIOI_0O1O + 4 <= l1l100O0O and I0__I0OOO < l0O1IOO0I do
        local Ol_II0OII = I0I0OOO_O[I1lIIOO1O(O0_0IOOOI, OIOI_0O1O)]
        local O_O0l0OlI = I0I0OOO_O[I1lIIOO1O(O0_0IOOOI, OIOI_0O1O + 1)]
        local O0_IO0OOI = I0I0OOO_O[I1lIIOO1O(O0_0IOOOI, OIOI_0O1O + 2)]
        local l1__O0O0I = I0I0OOO_O[I1lIIOO1O(O0_0IOOOI, OIOI_0O1O + 3)]
        local O_I100O1l = I0I0OOO_O[I1lIIOO1O(O0_0IOOOI, OIOI_0O1O + 4)]
        if not Ol_II0OII or not O_O0l0OlI or not O0_IO0OOI or not l1__O0O0I or not O_I100O1l then
            return nil, "corrupt SHENC4 character"
        end
        local IlI_O0O_l = (((Ol_II0OII * 85 + O_O0l0OlI) * 85 + O0_IO0OOI) * 85 + l1__O0O0I) * 85 + O_I100O1l
        O1l__0O_O[1] = lOI1OOOll(O_I0_OO0O(IlI_O0O_l, 24), 255)
        O1l__0O_O[2] = lOI1OOOll(O_I0_OO0O(IlI_O0O_l, 16), 255)
        O1l__0O_O[3] = lOI1OOOll(O_I0_OO0O(IlI_O0O_l, 8), 255)
        O1l__0O_O[4] = lOI1OOOll(IlI_O0O_l, 255)
        for lIlI_0OIl = 1, 4 do
            if I0__I0OOO >= l0O1IOO0I then
                break
            end
            Il0OlOO_l = (mul32(Il0OlOO_l, 1664525) + 1013904223) % 4294967296
            l_O11OOIl = (mul32(l_O11OOIl, 1103515245) + 12345) % 4294967296
            local O0O010Oll = lOI1OOOll(l1_IOOOOO(O_I0_OO0O(Il0OlOO_l, 24), O_I0_OO0O(l_O11OOIl, 16)), 255)
            local O__Ol0OOO = l1_IOOOOO(O1l__0O_O[lIlI_0OIl], O0O010Oll)
            if OIIIl0OII then
                buffer.writeu8(lO1l_0OlI, I0__I0OOO, O__Ol0OOO)
            else
                lOlI_0O1l = lOlI_0O1l + 1
                O00_00O0I[lOlI_0O1l] = O__Ol0OOO
                if lOlI_0O1l >= 180 then
                    OO1_10OOI[lIOII0O_l] = l10__0OIl(I0I_00Oll(O00_00O0I, 1, lOlI_0O1l))
                    lIOII0O_l = lIOII0O_l + 1
                    lOlI_0O1l = 0
                end
            end
            I0__I0OOO = I0__I0OOO + 1
        end
        OIOI_0O1O = OIOI_0O1O + 5
    end
    if I0__I0OOO ~= l0O1IOO0I then
        return nil, "truncated SHENC4 payload"
    end
    if OIIIl0OII then
        return buffer.tostring(lO1l_0OlI), nil
    end
    if lOlI_0O1l > 0 then
        OO1_10OOI[lIOII0O_l] = l10__0OIl(I0I_00Oll(O00_00O0I, 1, lOlI_0O1l))
    end
    return table.concat(OO1_10OOI), nil
end
local function decodeSHENC5(OI1IO0O1O, I111_0O_O)
    if type(OI1IO0O1O) ~= "string" or OI1IO0O1O:sub(1, 7) ~= "SHENC5:" then
        return OI1IO0O1O, nil, nil
    end
    if type(I111_0O_O) ~= "table" or type(I111_0O_O.sessionToken) ~= "string" or #I111_0O_O.sessionToken == 0 then
        return nil, "missing envelope session context", nil
    end
    local l1_110OII, O_OOI0OlI, IlO_10OOI, l00100O0I = OI1IO0O1O:match("^SHENC5:([0-9a-fA-F]+):([0-9a-fA-F]+):(%d+):(.+)$")
    local IIl0O0O1l = tonumber(IlO_10OOI)
    if not l1_110OII or not O_OOI0OlI or #O_OOI0OlI ~= 16 or not IIl0O0O1l or IIl0O0O1l <= 0 or not l00100O0I or #l00100O0I < 5 then
        return nil, "malformed SHENC5 envelope", nil
    end
    if not b85DecodeMap then
        b85DecodeMap = {}
        for l00100O_l = 1, 85 do
            b85DecodeMap[string.byte(B85_ALPHABET, l00100O_l)] = l00100O_l - 1
        end
    end
    local l_lI_0OIl = bit32.band
    local IO01I0Oll = bit32.bxor
    local O1_100OOO = bit32.rshift
    local O1l0l0O0O = bit32.lshift
    local O_I0_0O1O = string.byte
    local l_0l_0O_O = b85DecodeMap
    local OlIIO1OII = tostring(I111_0O_O.userId or 0)
    local Ol0O01OlI = tostring(I111_0O_O.placeId or 0)
    local O1l_I1OOI = tostring(I111_0O_O.gameId or 0)
    local O0lO01O0I = fnv1a32(I111_0O_O.sessionToken .. "|" .. OlIIO1OII .. "|" .. l1_110OII .. "|SH_L5A")
    local I_O_l1O1l = fnv1a32(l1_110OII .. "|" .. Ol0O01OlI .. "|" .. O1l_I1OOI .. "|SH_L5B")
    local OII101O_l = tonumber(O_OOI0OlI:sub(1, 8), 16) or 0
    local I0I0I1OIl = tonumber(O_OOI0OlI:sub(9, 16), 16) or 0
    local III101Oll = string.format("%08x%08x", IO01I0Oll(OII101O_l, O0lO01O0I), IO01I0Oll(I0I0I1OIl, I_O_l1O1l))
    local O10O_1OOO = fnv1a32(I111_0O_O.sessionToken .. "|" .. OlIIO1OII .. "|" .. l1_110OII .. "|" .. III101Oll .. "|SH_ENV5_K1")
    local II1001O0O = fnv1a32(III101Oll .. "|" .. l1_110OII .. "|" .. Ol0O01OlI .. "|" .. O1l_I1OOI .. "|SH_ENV5_K2")
    if II1001O0O == 0 then
        II1001O0O = 2654435769
    end
    local lI__O1O1O = l_lI_0OIl(IO01I0Oll(O10O_1OOO, II1001O0O), 255)
    local l__lO1O_O = (type(buffer) == "table" and type(buffer.create) == "function" and type(buffer.writeu8) == "function" and type(buffer.tostring) == "function")
    local O_O001OII = l__lO1O_O and buffer.create(IIl0O0O1l) or nil
    local l01II1OlI = (not l__lO1O_O) and {} or nil
    local I1OI_1OOI = (not l__lO1O_O) and {} or nil
    local I__0I1O0I = 0
    local llOl01O1l = 1
    local IlOI_1O_l = string.char
    local OII001OIl = unpack or table.unpack
    local OIlOO1Oll = 0
    local O___11OOO = #l00100O0I
    local O1__11O0O = 1
    local OO__11O1O = {0, 0, 0, 0}
    while O1__11O0O + 4 <= O___11OOO and OIlOO1Oll < IIl0O0O1l do
        local l_10_1O_O = l_0l_0O_O[O_I0_0O1O(l00100O0I, O1__11O0O)]
        local l0IOl1OII = l_0l_0O_O[O_I0_0O1O(l00100O0I, O1__11O0O + 1)]
        local IO_Ol1OlI = l_0l_0O_O[O_I0_0O1O(l00100O0I, O1__11O0O + 2)]
        local lOO_l1OOI = l_0l_0O_O[O_I0_0O1O(l00100O0I, O1__11O0O + 3)]
        local O1_1l1O0I = l_0l_0O_O[O_I0_0O1O(l00100O0I, O1__11O0O + 4)]
        if not l_10_1O_O or not l0IOl1OII or not IO_Ol1OlI or not lOO_l1OOI or not O1_1l1O0I then
            return nil, "corrupt SHENC5 character", nil
        end
        local OO_0O1O1l = (((l_10_1O_O * 85 + l0IOl1OII) * 85 + IO_Ol1OlI) * 85 + lOO_l1OOI) * 85 + O1_1l1O0I
        OO__11O1O[1] = l_lI_0OIl(O1_100OOO(OO_0O1O1l, 24), 255)
        OO__11O1O[2] = l_lI_0OIl(O1_100OOO(OO_0O1O1l, 16), 255)
        OO__11O1O[3] = l_lI_0OIl(O1_100OOO(OO_0O1O1l, 8), 255)
        OO__11O1O[4] = l_lI_0OIl(OO_0O1O1l, 255)
        for O0_O_1O_l = 1, 4 do
            if OIlOO1Oll >= IIl0O0O1l then
                break
            end
            O10O_1OOO = (mul32(O10O_1OOO, 1664525) + 1013904223) % 4294967296
            II1001O0O = IO01I0Oll(II1001O0O, O1l0l0O0O(II1001O0O, 13))
            II1001O0O = IO01I0Oll(II1001O0O, O1_100OOO(II1001O0O, 17))
            II1001O0O = IO01I0Oll(II1001O0O, O1l0l0O0O(II1001O0O, 5))
            local I_0_11OIl = l_lI_0OIl(IO01I0Oll(O1_100OOO(O10O_1OOO, 24), O1_100OOO(II1001O0O, 16)), 255)
            local I1lOl1Oll = OO__11O1O[O0_O_1O_l]
            local l111I1OOO = IO01I0Oll(IO01I0Oll(I1lOl1Oll, I_0_11OIl), lI__O1O1O)
            lI__O1O1O = I1lOl1Oll
            if l__lO1O_O then
                buffer.writeu8(O_O001OII, OIlOO1Oll, l111I1OOO)
            else
                I__0I1O0I = I__0I1O0I + 1
                I1OI_1OOI[I__0I1O0I] = l111I1OOO
                if I__0I1O0I >= 180 then
                    l01II1OlI[llOl01O1l] = IlOI_1O_l(OII001OIl(I1OI_1OOI, 1, I__0I1O0I))
                    llOl01O1l = llOl01O1l + 1
                    I__0I1O0I = 0
                end
            end
            OIlOO1Oll = OIlOO1Oll + 1
        end
        O1__11O0O = O1__11O0O + 5
    end
    if OIlOO1Oll ~= IIl0O0O1l then
        return nil, "truncated SHENC5 payload", nil
    end
    if l__lO1O_O then
        return buffer.tostring(O_O001OII), nil, III101Oll
    end
    if I__0I1O0I > 0 then
        l01II1OlI[llOl01O1l] = IlOI_1O_l(OII001OIl(I1OI_1OOI, 1, I__0I1O0I))
    end
    return table.concat(l01II1OlI), nil, III101Oll
end
local lastDownloadError = nil
local lastAccessDenied = false
local lastAccessDeniedMsg = nil
local lastRateLimited = false

local function maybeExposeDownloadedSource(source)
    if type(source) ~= "string" or #source == 0 then
        return
    end
    local env = (type(getgenv) == "function" and getgenv()) or nil
    if not env then
        return
    end
    local callback = env.SONG_HUB_ON_SOURCE
    if type(callback) == "function" then
        pcall(callback, source)
    end
    local dumpPath = env.SONG_HUB_SAVE_FILE or env.SONG_HUB_DUMP_PATH or env.ANIME_PIXEL_LEGENDS_SAVE_FILE
    if type(dumpPath) ~= "string" or #dumpPath == 0 then
        return
    end
    env.SONG_HUB_LAST_SOURCE = source
    if type(writefile) ~= "function" then
        warn("[Song Hub] ⚠️ SONG_HUB_SAVE_FILE is set, but writefile is not available on this executor. Source kept in getgenv().SONG_HUB_LAST_SOURCE (" .. tostring(#source) .. " bytes).")
        return
    end
    local ok, writeErr = pcall(writefile, dumpPath, source)
    if ok then
        print("[Song Hub] 💾 Saved edge payload to " .. dumpPath .. " (" .. tostring(#source) .. " bytes)")
    else
        warn("[Song Hub] ⚠️ Could not save edge payload: " .. tostring(writeErr) .. " (source kept in getgenv().SONG_HUB_LAST_SOURCE)")
    end
end

local function downloadAndCompileScript(I_0Il_OOI, l1I0l_O0I)
    lastDownloadError = nil
    lastAccessDenied = false
    lastAccessDeniedMsg = nil
    lastRateLimited = false
    local function I1OOO_O1l(ll010_O_l, l__OO_OIl)
        if tonumber(ll010_O_l) == 429 then
            lastRateLimited = true
            lastDownloadError = "HTTP 429 rate limited"
            return true
        end
        if type(l__OO_OIl) == "string" then
            local I0Il0_Oll = l__OO_OIl:sub(1, 512)
            if I0Il0_Oll:find("error code: 1027", 1, true) or I0Il0_Oll:find("temporarily rate limited", 1, true) then
                lastRateLimited = true
                lastDownloadError = "Cloudflare Error 1027 rate limited"
                return true
            end
        end
        return false
    end
    local function IO10O_OOO(III0__O0O)
        if type(III0__O0O) == "string" then
            local lO_l0_O1O = III0__O0O:sub(1, 512):gsub("^%s+", "")
            local II_II_O_O = lO_l0_O1O:match("^%-%-%s*ACCESS_DENIED:%s*(.-)[\r\n]") or lO_l0_O1O:match("^%-%-%s*ACCESS_DENIED:%s*(.+)$")
            if II_II_O_O or lO_l0_O1O:find("ACCESS_DENIED", 1, true) then
                lastAccessDenied = true
                lastAccessDeniedMsg = II_II_O_O or "Access denied: Your license key has expired or session is invalid."
                lastDownloadError = lastAccessDeniedMsg
                return true
            end
        end
        return false
    end
    local function Il0OO_OII(I001l_OlI)
        if I1OOO_O1l(nil, I001l_OlI) then
            return nil
        end
        if IO10O_OOO(I001l_OlI) then
            return nil
        end
        if type(I001l_OlI) ~= "string" or #I001l_OlI <= 500 then
            lastDownloadError = "body too short (" .. tostring(type(I001l_OlI) == "string" and #I001l_OlI or type(I001l_OlI)) .. ")"
            return nil
        end
        local Il__I_OOI = I001l_OlI
        local lO0O1_O0I = nil
        if Il__I_OOI:sub(1, 7) == "SHENC5:" then
            local l_lO0_O1l, I_l1O_O_l, O0lOl_OIl = decodeSHENC5(Il__I_OOI, l1I0l_O0I)
            if not l_lO0_O1l then
                lastDownloadError = "SHENC5 decode error: " .. tostring(I_l1O_O_l)
                return nil
            end
            Il__I_OOI = l_lO0_O1l
            lO0O1_O0I = O0lOl_OIl
        elseif Il__I_OOI:sub(1, 7) == "SHENC4:" then
            local I10IO_Oll, I01l0_OOO = decodeSHENC4(Il__I_OOI, l1I0l_O0I)
            if not I10IO_Oll then
                lastDownloadError = "SHENC4 decode error: " .. tostring(I01l0_OOO)
                return nil
            end
            Il__I_OOI = I10IO_Oll
        end
        local IOII0_O0O = Il__I_OOI:sub(1, 512):gsub("^%s+", "")
        if IOII0_O0O == "" or IOII0_O0O:sub(1, 1) == "<" then
            lastDownloadError = "HTML or empty response"
            return nil
        end
        if IOII0_O0O:find("403" .. ": Forbidden", 1, true) or IOII0_O0O:find("404" .. ": Not Found", 1, true) or IOII0_O0O:find("-- Game script" .. " not found", 1, true) or IOII0_O0O:find("DEPLOYMENT_DISABLED", 1, true) then
            lastDownloadError = "HTTP error response: " .. IOII0_O0O:sub(1, 48)
            return nil
        end
        maybeExposeDownloadedSource(Il__I_OOI)
        local l00OI_O1O, I11_0_O_O = (loadstringFn or loadstring)(Il__I_OOI)
        Il__I_OOI = nil
        if type(l00OI_O1O) ~= "function" then
            lastDownloadError = "loadstring returned " .. type(l00OI_O1O) .. ": " .. tostring(I11_0_O_O)
            return nil
        end
        if l00OI_O1O then
            if lO0O1_O0I then
                local O__10_OII = false
                local Ol010_OlI = lO0O1_O0I
                lO0O1_O0I = nil
                return function(...)
                    local function I1__O_OOI(II1Ol_O0I)
                        if O__10_OII then
                            return 0, ""
                        end
                        O__10_OII = true
                        local I__IO_O1l = Ol010_OlI
                        Ol010_OlI = ""
                        return bit32.bxor(tonumber(II1Ol_O0I) or 0, 1513918951), I__IO_O1l
                    end
                    local function __songHubTraceback(err)
                        if type(debug) == "table" and type(debug.traceback) == "function" then
                            local traceOk, traceText = pcall(debug.traceback, tostring(err), 2)
                            if traceOk and type(traceText) == "string" and #traceText > 0 then
                                return traceText
                            end
                        end
                        return tostring(err)
                    end
                    local I_I_O_O_l, ll_O1_OIl = xpcall(l00OI_O1O, __songHubTraceback, I1__O_OOI, ...)
                    O__10_OII = true
                    Ol010_OlI = ""
                    if not I_I_O_O_l then
                        error(ll_O1_OIl, 0)
                    end
                    return ll_O1_OIl
                end
            end
            return l00OI_O1O
        end
        lastDownloadError = "loadstring error: " .. tostring(I11_0_O_O)
        return nil
    end
    local OI_ll_Oll = (type(I_0Il_OOI) == "string" and I_0Il_OOI:find("ticket=", 1, true) ~= nil)
    local OIlll_OOO = false
    local O0l0O_O0O = bootRequest or request or (type(http) == "table" and http.request) or (type(syn) == "table" and syn.request) or http_request
    if type(O0l0O_O0O) == "function" then
        local II0_0_O1O, Oll00_O_O = pcall(O0l0O_O0O, {["Url"] = I_0Il_OOI, ["Method"] = "GET", ["Headers"] = {["Cache-Control"] = "no-cache", ["User-Agent"] = "Roblox/WinInet", ["roblox-place-id"] = tostring(game.PlaceId or 0), ["x-roblox-place-id"] = tostring(game.PlaceId or 0), ["x-roblox-game-id"] = tostring(game.GameId or 0), ["x-roblox-userid"] = tostring(LocalPlayer and LocalPlayer.UserId or 0), }})
        if II0_0_O1O and type(Oll00_O_O) == "table" then
            local lI0O0IIII = tonumber(Oll00_O_O.StatusCode or Oll00_O_O.status_code) or 200
            local II1_IIIlI = Oll00_O_O.Body or Oll00_O_O.body
            if lI0O0IIII and lI0O0IIII >= 200 and lI0O0IIII < 600 then
                OIlll_OOO = true
            end
            if I1OOO_O1l(lI0O0IIII, II1_IIIlI) then
                return nil, nil
            end
            if lI0O0IIII == 401 or lI0O0IIII == 403 then
                if not IO10O_OOO(II1_IIIlI) then
                    lastAccessDenied = true
                    lastAccessDeniedMsg = "Access denied (HTTP " .. tostring(lI0O0IIII) .. "): Key expired or invalid session."
                    lastDownloadError = lastAccessDeniedMsg
                end
                return nil, nil
            elseif lI0O0IIII >= 500 and lI0O0IIII < 600 then
                lastDownloadError = "HTTP " .. tostring(lI0O0IIII) .. " transient edge error"
                return nil, nil
            elseif lI0O0IIII >= 200 and lI0O0IIII < 300 and type(II1_IIIlI) == "string" then
                local OIOI1IIOI = Il0OO_OII(II1_IIIlI)
                if OIOI1IIOI then
                    return true, OIOI1IIOI
                end
                if lastAccessDenied or lastRateLimited then
                    return nil, nil
                end
            else
                lastDownloadError = "request status " .. tostring(lI0O0IIII)
            end
        elseif not II0_0_O1O then
            lastDownloadError = "request error: " .. tostring(Oll00_O_O)
        end
    end
    if OIlll_OOO then
        return nil, nil
    end
    local I1l10II0I, ll1l0II1l = pcall(function() return game:HttpGet(I_0Il_OOI) end)
    if I1l10II0I then
        local I_1OIII_l = Il0OO_OII(ll1l0II1l)
        if I_1OIII_l then
            return true, I_1OIII_l
        end
        if lastAccessDenied or lastRateLimited then
            return nil, nil
        end
    else
        local O0_llIIIl = tostring(ll1l0II1l)
        lastDownloadError = "game:HttpGet error: " .. O0_llIIIl
        if O0_llIIIl:find("429", 1, true) then
            lastRateLimited = true
            return nil, nil
        end
        if O0_llIIIl:find("403", 1, true) or O0_llIIIl:find("Forbidden", 1, true) then
            lastAccessDenied = true
            lastAccessDeniedMsg = "Access denied (HTTP 403): Key expired or invalid session."
            return nil, nil
        end
    end
    return nil, nil
end

-- ======================================================================
-- Launch: current edge build by default, or an explicit local override
-- ======================================================================
local function resolveLocalOverridePath()
    if not getgenv then
        return nil
    end
    local env = getgenv()
    local candidates = { env.SONG_HUB_LOCAL_SCRIPT, env.SONG_HUB_LOCAL_FILE, env.ANIME_PIXEL_LEGENDS_PATH }
    for _, value in ipairs(candidates) do
        if type(value) == "string" and #value > 0 then
            return value
        end
    end
    return nil
end

local function compileLocalOverride(localPath)
    if type(readfile) ~= "function" then
        return nil, "readfile is not available in this executor."
    end
    if type(isfile) == "function" then
        local ok, exists = pcall(isfile, localPath)
        if ok and exists == false then
            return nil, string.format("local override file %q was not found. Put it in the executor workspace root or fix getgenv().SONG_HUB_LOCAL_SCRIPT.", tostring(localPath))
        end
    end
    local readOk, source = pcall(readfile, localPath)
    if not readOk then
        return nil, "readfile failed for " .. tostring(localPath) .. ": " .. tostring(source)
    end
    if type(source) ~= "string" or #source == 0 then
        return nil, "local override " .. tostring(localPath) .. " is empty or unreadable."
    end
    local compiler = loadstringFn or loadstring or load
    if type(compiler) ~= "function" then
        return nil, "loadstring/load is not available in this executor."
    end
    local compileOk, chunk, compileErr = pcall(compiler, source, "@" .. tostring(localPath))
    if not compileOk then
        return nil, "compiler threw: " .. tostring(chunk)
    end
    if type(chunk) ~= "function" then
        return nil, "compile error: " .. tostring(compileErr)
    end
    return chunk, nil
end

-- Some executors expose a boolean flag where the standard API is a function
-- (for example isfile = true). Payloads commonly guard with
-- `if isfile and readfile and isfile("...") then`, which raises
-- "attempt to call a boolean value". Clear only boolean API globals so the
-- payload takes its safe fallback path instead of crashing.
local function sanitizeExecutorGlobalsForPayload()
    local env = (type(getgenv) == "function" and getgenv()) or _G
    local targets = {}
    local seen = {}
    local function addTarget(candidate)
        if type(candidate) == "table" and not seen[candidate] then
            seen[candidate] = true
            table.insert(targets, candidate)
        end
    end
    addTarget(env)
    addTarget(_G)
    if type(getfenv) == "function" then
        local fenvOk, fenv = pcall(getfenv, 0)
        if fenvOk then
            addTarget(fenv)
        end
    end
    local apiNames = {
        "isfile", "isfolder", "readfile", "writefile", "appendfile", "listfiles", "delfile", "makefolder",
        "identifyexecutor", "getexecutorname", "gethui", "getrawmetatable", "setreadonly", "hookfunction",
        "setclipboard", "toclipboard", "request", "http_request", "getcustomasset", "queue_on_teleport",
        "setfpscap", "getcallingscript", "getscriptclosure", "getsenv", "getrenv", "getreg", "getgc",
        "getconnections", "firesignal", "fireclickdetector", "hookmetamethod", "setnamecallmethod",
        "getnamecallmethod", "newproxy",
    }
    for _, target in ipairs(targets) do
        for _, name in ipairs(apiNames) do
            local ok, value = pcall(function()
                return target[name]
            end)
            if ok and type(value) == "boolean" then
                local cleared = pcall(function()
                    target[name] = nil
                end)
                if cleared then
                    warn("[Song Hub] ⚠️ Executor global '" .. name .. "' was a boolean; cleared it for payload compatibility.")
                end
            end
        end
    end
end

local function buildPayloadTraceback(err)
    if type(debug) == "table" and type(debug.traceback) == "function" then
        local tbOk, traceText = pcall(debug.traceback, tostring(err), 2)
        if tbOk and type(traceText) == "string" and #traceText > 0 then
            return traceText
        end
    end
    return tostring(err)
end

local function launchCompiledChunk(chunk)
    if type(chunk) ~= "function" then
        warn("[Song Hub] ❌ Refusing to launch non-function payload chunk (" .. type(chunk) .. ").")
        if getgenv then
            getgenv()._SongHubBootSuccessJob = nil
            getgenv()._SongHubLoading = false
        end
        return nil
    end
    sanitizeExecutorGlobalsForPayload()
    if getgenv then
        getgenv()._SongHubBootSuccessJob = tostring(game.JobId or "")
        getgenv()._SongHubBootSuccessClock = os.clock()
        getgenv()._SongHubLoading = false
    end
    local gameThread = task.spawn(function()
        local ok, runErr = xpcall(chunk, buildPayloadTraceback)
        if not ok then
            warn("[Song Hub] ⚠️ Game script runtime error: " .. tostring(runErr))
            if getgenv then
                getgenv()._SongHubBootSuccessJob = nil
                getgenv()._SongHubLastGameError = tostring(runErr)
            end
        end
    end)
    if getgenv then
        getgenv()._SongHubActiveGameThread = gameThread
    end
    return gameThread
end

local function launchGameScript(sessionTokenInput, licenseKeyInput, scriptTicketInput)
    if getgenv and getgenv()._SongHubSessionExpired == true then
        if getgenv then
            getgenv()._SongHubLoading = false
        end
        return
    end
    local sessionToken = sessionTokenInput or ""
    local licenseKeyForRetry = licenseKeyInput or ""
    local pendingTicket = (type(scriptTicketInput) == "string" and #scriptTicketInput > 16) and scriptTicketInput or nil

    -- Optional explicit local override (off by default; the folder copy is old).
    local localOverride = resolveLocalOverridePath()
    if localOverride then
        print(string.format("[Song Hub] 🚀 Launching %s from explicit local override: %s", gameTitle, localOverride))
        local localChunk, localErr = compileLocalOverride(localOverride)
        if not localChunk then
            warn("[Song Hub] ❌ Failed to load local override: " .. tostring(localErr))
            if getgenv then
                getgenv()._SongHubBootSuccessJob = nil
                getgenv()._SongHubLoading = false
            end
            return
        end
        print("[Song Hub] ✅ Local override compiled unchanged. Launching UI...")
        launchCompiledChunk(localChunk)
        return
    end

    print(string.format("[Song Hub] 🚀 Launching %s securely from Song Hub Edge (current build)...", gameTitle))
    local userId = LocalPlayer and LocalPlayer.UserId or 0
    local placeIdText = tostring(game.PlaceId or 0)
    local gameIdText = tostring(game.GameId or 0)
    local jobIdText = tostring(game.JobId or "")
    local function buildScriptUrl(cacheBuster, token, ticket)
        local tokenPart = (#token > 0) and ("&token=" .. token) or ""
        local ticketPart = (type(ticket) == "string" and #ticket > 0) and ("&ticket=" .. HttpService:UrlEncode(ticket)) or ""
        return activeEdgeUrl .. "/scripts/" .. cleanScriptFile .. "?v=" .. cacheBuster .. tokenPart .. ticketPart .. "&enc=7" .. "&placeId=" .. placeIdText .. "&gameId=" .. gameIdText .. "&userId=" .. tostring(userId) .. "&jobId=" .. HttpService:UrlEncode(jobIdText)
    end
    local chunk, downloadErr = nil, nil
    local rotatedCount = 0
    local recheckedAccess = false
    local retryDelays = {1.0, 2.0, 3.5, 5.0}
    for attempt = 1, 5 do
        local cacheBuster = tostring(os.time()) .. "_" .. tostring(math.random(1000, 9999)) .. "_" .. tostring(attempt)
        local ticketForRequest = pendingTicket
        pendingTicket = nil
        if not ticketForRequest and requireTicket and #sessionToken > 0 then
            ticketForRequest = fetchScriptTicket(sessionToken)
        end
        local urlEdge = activeEdgeUrl
        local scriptUrl = buildScriptUrl(cacheBuster, sessionToken, ticketForRequest)
        local envelopeContext = {["sessionToken"] = sessionToken, ["userId"] = userId, ["placeId"] = placeIdText, ["gameId"] = gameIdText}
        local compileFlag, compiledChunk = downloadAndCompileScript(scriptUrl, envelopeContext)
        chunk = (type(compiledChunk) == "function") and compiledChunk or nil
        downloadErr = (chunk == nil) and tostring(compileFlag) or nil
        if chunk then
            break
        end
        local transient5xx = type(lastDownloadError) == "string" and (lastDownloadError:find("HTTP 5", 1, true) ~= nil or lastDownloadError:find("503", 1, true) ~= nil or lastDownloadError:find("502", 1, true) ~= nil)
        if (lastRateLimited or transient5xx) and rotatedCount < (#edgeUrls - 1) and rotateEdgeUrl(urlEdge) then
            rotatedCount = rotatedCount + 1
            local reverified, reverifyData = verifyKey(licenseKeyForRetry)
            if reverified and type(reverifyData) == "table" and type(reverifyData.sessionToken) == "string" and #reverifyData.sessionToken > 0 then
                sessionToken = reverifyData.sessionToken
                if getgenv and type(getgenv()._SongHubAuth) == "table" then
                    getgenv()._SongHubAuth.sessionToken = sessionToken
                    getgenv()._SongHubAuth.leaseUntil = os.clock() + (tonumber(reverifyData.leaseTtlSec) or 3000)
                    getgenv()._SongHubAuth.sig = computeAuthSig(sessionToken, userId)
                end
                pendingTicket = (type(reverifyData.scriptTicket) == "string" and #reverifyData.scriptTicket > 16) and reverifyData.scriptTicket or nil
            end
            continue
        end
        if lastRateLimited then
            warn("[Song Hub] ⚠️ Cloudflare Edge temporarily rate limited (HTTP 429). Aborting retries to preserve quota.")
            break
        end
        if lastAccessDenied then
            if not recheckedAccess then
                recheckedAccess = true
                local reverified, reverifyData = verifyKey(licenseKeyForRetry)
                if reverified and type(reverifyData) == "table" and type(reverifyData.sessionToken) == "string" and #reverifyData.sessionToken > 0 then
                    sessionToken = reverifyData.sessionToken
                    if getgenv and type(getgenv()._SongHubAuth) == "table" then
                        getgenv()._SongHubAuth.sessionToken = sessionToken
                        getgenv()._SongHubAuth.leaseUntil = os.clock() + (tonumber(reverifyData.leaseTtlSec) or 3000)
                        getgenv()._SongHubAuth.sig = computeAuthSig(sessionToken, userId)
                    end
                    local refreshedTicket = (type(reverifyData.scriptTicket) == "string" and #reverifyData.scriptTicket > 16) and reverifyData.scriptTicket or ((requireTicket and fetchScriptTicket(sessionToken)) or nil)
                    local retryUrl = buildScriptUrl(cacheBuster .. "_r", sessionToken, refreshedTicket)
                    local retryFlag, retryChunk = downloadAndCompileScript(retryUrl, {["sessionToken"] = sessionToken, ["userId"] = userId, ["placeId"] = placeIdText, ["gameId"] = gameIdText})
                    chunk = (type(retryChunk) == "function") and retryChunk or nil
                    downloadErr = (chunk == nil) and tostring(retryFlag) or nil
                    if chunk then
                        break
                    end
                elseif type(reverifyData) == "table" and isInvalidKeyCode(tostring(reverifyData.code or "")) then
                    warn("[Song Hub] 🔒 Edge rejected script launch: " .. tostring(reverifyData.message or lastAccessDeniedMsg))
                    terminateSession(reverifyData.message or lastAccessDeniedMsg or "Access denied: Your license key has expired.", true, true)
                    return
                end
            end
            if lastAccessDenied then
                warn("[Song Hub] 🔒 Edge rejected script launch: " .. tostring(lastAccessDeniedMsg))
                local expired = type(lastAccessDeniedMsg) == "string" and (lastAccessDeniedMsg:lower():find("expired", 1, true) or lastAccessDeniedMsg:lower():find("revoked", 1, true))
                terminateSession(lastAccessDeniedMsg or "Access denied: Your license key has expired or session is invalid.", true, expired == true)
                return
            end
        end
        if attempt < 5 then
            task.wait(retryDelays[attempt] or 3.5)
        end
    end
    if getgenv and getgenv()._SongHubSessionExpired == true then
        if getgenv then
            getgenv()._SongHubLoading = false
        end
        return
    end
    if type(chunk) == "function" then
        print("[Song Hub] ✅ Successfully compiled " .. gameTitle .. " (Online Latest)! Launching UI...")
        launchCompiledChunk(chunk)
    else
        if getgenv then
            getgenv()._SongHubBootSuccessJob = nil
            getgenv()._SongHubLoading = false
        end
        warn("[Song Hub] ❌ Could not download or compile " .. tostring(gameScriptFile) .. " from Cloudflare Edge! (" .. tostring(lastDownloadError) .. ")")
    end
end

-- ======================================================================
-- Main flow: key (memory only) -> verify -> session auth -> heartbeat -> launch
-- ======================================================================
local verifyRetryDelays = {1.5, 2.5, 4.0, 6.0, 8.0}

local function resolveSuppliedKey(...)
    local env = getgenv and getgenv() or {}
    local candidates = {}
    for index = 1, select("#", ...) do
        local value = select(index, ...)
        if type(value) == "string" and #value > 0 then
            table.insert(candidates, value)
            break
        end
    end
    local envCandidates = { env.SONG_HUB_KEY, env.SONG_HUB_LICENSE_KEY, env.SongHubKey, env._SongHubKey, env._SongHubInputKey }
    for _, value in ipairs(envCandidates) do
        table.insert(candidates, value)
    end
    for _, value in ipairs(candidates) do
        if type(value) == "string" and #value > 0 then
            return value
        end
    end
    return ""
end

local suppliedRawKey = resolveSuppliedKey(...)
local licenseKey = normalizeKey(suppliedRawKey)
suppliedRawKey = nil
if #licenseKey <= 3 then
    if getgenv then
        getgenv()._SongHubLoading = false
    end
    warn("[Song Hub] ❌ No license key was supplied; nothing was sent to the auth server.")
    warn('[Song Hub] Set it in memory first, e.g. getgenv().SONG_HUB_KEY = "FREE-XXXX-XXXX-XXXX", then run this loader again.')
    return
end

local verified, verifyData = false, nil
for attempt = 1, 6 do
    verified, verifyData = verifyKey(licenseKey)
    if verified then
        break
    end
    if type(verifyData) == "table" then
        if verifyData.rateLimited == true then
            warn("[Song Hub] ⚠️ Auth Edge rate limited (HTTP 429). Retry shortly.")
            if getgenv then
                getgenv()._SongHubLoading = false
            end
            return
        end
        local failureCode = tostring(verifyData.code or "")
        if isInvalidKeyCode(failureCode) then
            break
        end
        if not verifyData.networkError and verifyData.httpStatus and verifyData.httpStatus >= 400 and verifyData.httpStatus < 500 then
            break
        end
        if not verifyData.networkError and attempt >= 2 then
            break
        end
    end
    if attempt < 6 then
        task.wait(verifyRetryDelays[attempt] or 5.0)
    end
end

if not verified or type(verifyData) ~= "table" then
    local failureCode = (type(verifyData) == "table" and tostring(verifyData.code or "")) or "VERIFY_FAILED"
    local failureMessage = (type(verifyData) == "table" and tostring(verifyData.message or "")) or "Could not verify the license key."
    if isInvalidKeyCode(failureCode) then
        clearSavedKey()
    end
    if getgenv then
        getgenv()._SongHubLoading = false
    end
    warn("[Song Hub] ❌ Key verification failed: " .. failureMessage .. (failureCode ~= "" and (" (" .. failureCode .. ")") or ""))
    return
end

local sessionToken = (type(verifyData.sessionToken) == "string" and verifyData.sessionToken) or ""
if #sessionToken < 12 then
    if getgenv then
        getgenv()._SongHubLoading = false
    end
    warn("[Song Hub] ❌ Auth Edge returned no usable session token; refusing to launch the game script.")
    return
end

local isWhitelisted = verifyData.whitelisted == true
local sessionKey = isWhitelisted and "" or licenseKey
local authOk, authErr = applySessionAuth(verifyData, sessionKey)
if not authOk then
    if not isWhitelisted then
        clearSavedKey()
    end
    if getgenv then
        getgenv()._SongHubLoading = false
    end
    warn("[Song Hub] ❌ Session rejected: " .. tostring(authErr or "Invalid or expired key."))
    return
end
licenseKey = nil

if isWhitelisted then
    print(string.format("[Song Hub] ✅ Direct Whitelist passed! Welcome %s (%s)", LocalPlayer and LocalPlayer.Name or "Unknown", verifyData.role or "VIP/Owner"))
else
    print(string.format("[Song Hub] ✅ Key Verified! Type: %s (Live Sessions: %s/%s)", verifyData.keyType or "Active", tostring(verifyData.activeSessionsCount or 1), tostring(verifyData.maxSessions or 1)))
end

startHeartbeat(sessionToken, sessionKey, verifyData)
launchGameScript(sessionToken, sessionKey, verifyData.scriptTicket)

