-- DEVIL HUB / Null Core - Anime Pixel Legends Dumper
-- วิธีใช้:
-- 1. ใส่คีย์ใน KEY ด้านล่าง (หรือปล่อยว่างไว้ถ้าเคยรัน Devil Hub แล้วมีไฟล์คีย์เดิม / ตั้ง getgenv().script_key ไว้แล้ว)
-- 2. รันใน executor (รันในแมพ Anime Pixel Legends หรือแมพอื่นก็ได้)
-- 3. ไฟล์ทั้งหมดจะถูกเซฟไว้ในโฟลเดอร์ workspace/devil_dump/

local KEY = "NC-7MSEJ34S" -- ใส่คีย์ตรงนี้ เช่น "NC-XXXXXXXX" (ปล่อยว่างได้ถ้ามีคีย์แคชอยู่แล้ว)
local TARGET_GAME_ID = 127888232241302 -- Anime Pixel Legends
local RUN_ROUTER_TO_CAPTURE = true -- รัน router ใน sandbox เพื่อดึงไฟล์เกม Anime Pixel Legends อัตโนมัติ

local SITE = "https://devil-hub.dev"
local OLD_PREFIX = "https://raw.githubusercontent.com/Razahaider51216/devil-scripthub/"
local OUT_DIR = "devil_dump"

local Http = game:GetService("HttpService")
local Players = game:GetService("Players")
local host = (type(getfenv) == "function" and getfenv(1)) or _G
local genv = (type(getgenv) == "function" and getgenv()) or _G
local write = writefile or genv.writefile or shared.writefile
local read = readfile or genv.readfile or shared.readfile
local exists = isfile or genv.isfile or shared.isfile
local mkdir = makefolder or genv.makefolder or shared.makefolder
local nativeLoadstring = loadstring or genv.loadstring
local nativeSetfenv = setfenv or genv.setfenv

assert(type(write) == "function", "[DUMPER] writefile unavailable in this executor")

local send = (type(request) == "function" and request)
    or (type(http_request) == "function" and http_request)
    or (type(httprequest) == "function" and httprequest)
    or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
    or (type(http) == "table" and type(http.request) == "function" and http.request)
assert(type(send) == "function", "[DUMPER] executor HTTP request unavailable")

if type(mkdir) == "function" then
    pcall(mkdir, OUT_DIR)
end

local savedFiles = {}
local function sanitize(name)
    name = tostring(name or "chunk"):gsub("[^%w%._%-]+", "_"):gsub("^_+", ""):gsub("_+$", "")
    if #name > 64 then name = name:sub(#name - 63) end
    if name == "" then name = "chunk" end
    return name
end

local function saveFile(filename, content)
    if type(content) ~= "string" then return nil end
    local fullPath = OUT_DIR .. "/" .. filename
    local ok = pcall(write, fullPath, content)
    if not ok then
        fullPath = OUT_DIR .. "_" .. filename
        ok = pcall(write, fullPath, content)
    end
    if ok then
        savedFiles[#savedFiles + 1] = string.format("%s (%d bytes)", fullPath, #content)
        print("[DUMPER] Saved:", fullPath, "(" .. #content .. " bytes)")
        return fullPath
    else
        warn("[DUMPER] Failed to save:", filename)
        return nil
    end
end

local function getDeviceId()
    for _, fn in ipairs({ gethwid or false, get_hwid or false, genv.gethwid or false, genv.get_hwid or false }) do
        if type(fn) == "function" then
            local ok, value = pcall(fn)
            if ok and type(value) == "string" and #value >= 8 and #value <= 500 then
                return "executor:" .. value
            end
        end
    end
    local ok, value = pcall(function()
        return game:GetService("RbxAnalyticsService"):GetClientId()
    end)
    if ok and type(value) == "string" and #value >= 8 and #value <= 500 then
        return "client:" .. value
    end
    return nil
end

local function getKey()
    if type(KEY) == "string" and KEY ~= "" then
        return KEY:match("^%s*(.-)%s*$")
    end
    for _, candidate in ipairs({ script_key, genv.script_key, shared.script_key }) do
        if type(candidate) == "string" and candidate ~= "" then
            return candidate:match("^%s*(.-)%s*$")
        end
    end
    if type(read) == "function" and Players.LocalPlayer then
        local cacheName = "DevilPrivateRuntimeKey_" .. tostring(Players.LocalPlayer.UserId) .. ".json"
        if (type(exists) ~= "function" or exists(cacheName)) then
            local ok, raw = pcall(read, cacheName)
            if ok and type(raw) == "string" then
                local ok2, data = pcall(Http.JSONDecode, Http, raw)
                if ok2 and type(data) == "table" and type(data.key) == "string" and data.key ~= "" then
                    print("[DUMPER] Loaded cached key from", cacheName)
                    return data.key
                end
            end
        end
    end
    return nil
end

local key = getKey()
assert(key, "[DUMPER] ไม่พบคีย์! กรุณาใส่คีย์ในตัวแปร KEY ด้านบน หรือรัน Devil Hub ปกติ 1 ครั้งก่อน")

local device = getDeviceId()
assert(device, "[DUMPER] device ID unavailable")

local effectiveGameId = TARGET_GAME_ID
local effectivePlaceId = (game.GameId == TARGET_GAME_ID) and game.PlaceId or 0

print("[DUMPER] Requesting session for GameId =", effectiveGameId, "PlaceId =", effectivePlaceId)
local reply = send({
    Url = SITE .. "/api/runtime/session",
    Method = "POST",
    Headers = { ["Content-Type"] = "application/json" },
    Body = Http:JSONEncode({
        key = key,
        hwid = device,
        bootstrap = "private-runtime-domain-20261028-2",
        gameId = effectiveGameId,
        placeId = effectivePlaceId,
    }),
})

assert(type(reply) == "table" and tonumber(reply.StatusCode or reply.Status) == 200,
    "[DUMPER] /api/runtime/session failed: status=" .. tostring(type(reply) == "table" and (reply.StatusCode or reply.Status) or "nil")
    .. " body=" .. tostring(type(reply) == "table" and reply.Body or ""))

saveFile("session.json", reply.Body or "")
local session = Http:JSONDecode(reply.Body or "")
assert(type(session) == "table" and type(session.prefix) == "string" and type(session.entry) == "string",
    "[DUMPER] Invalid session response")

print("[DUMPER] Fetching entry:", session.entry)
local entrySource = game:HttpGet(session.entry)
assert(type(entrySource) == "string" and #entrySource > 0, "[DUMPER] Empty entry source")
saveFile("00_entry_router.lua", entrySource)

if type(session.premiumEntry) == "string" and session.premiumEntry ~= "" then
    local ok, prem = pcall(function() return game:HttpGet(session.premiumEntry) end)
    if ok and type(prem) == "string" and #prem > 0 then
        saveFile("00_premium_entry.lua", prem)
    end
end

-- สแกนหา path ที่อ้างถึง devil-scripthub ใน entry router
do
    local seen, urls = {}, {}
    for path in entrySource:gmatch(OLD_PREFIX:gsub("([%-%.%+%[%]%(%)%$%^%%%?%*])", "%%%1") .. "([^\"'%s]+)") do
        if not seen[path] then
            seen[path] = true
            urls[#urls + 1] = path
        end
    end
    if #urls > 0 then
        saveFile("urls_in_router.txt", table.concat(urls, "\n"))
    end
end

if not RUN_ROUTER_TO_CAPTURE then
    print("[DUMPER] Done (router execution skipped). Files:", #savedFiles)
    return
end

-- รัน router ใน sandbox พร้อมดักบันทึกทุกไฟล์ที่โหลดผ่าน HttpGet / request / loadstring
local httpCount = 0
local loadCount = 0
local seenHttp = {}
local seenLoad = {}

local function resolveUrl(url)
    if type(url) ~= "string" then return url end
    if url:sub(1, #OLD_PREFIX) ~= OLD_PREFIX then return url end
    local path = url:sub(#OLD_PREFIX + 1)
    local bare = path:match("^[^?#]+") or path
    if bare == "main/loader" or bare == "refs/heads/main/loader" then
        return SITE .. "/loader"
    end
    return session.prefix .. path
end

local function rewriteUrlsInCode(code)
    local chunks, from = {}, 1
    while true do
        local at = code:find(OLD_PREFIX, from, true)
        if not at then
            chunks[#chunks + 1] = code:sub(from)
            break
        end
        chunks[#chunks + 1] = code:sub(from, at - 1)
        local tail = code:sub(at + #OLD_PREFIX)
        local entryPath = tail:match("^(main/loader)[%?\"'%s]") or tail:match("^(refs/heads/main/loader)[%?\"'%s]")
        local quote = code:sub(at - 1, at - 1)
        local slashes = 0
        if quote == '"' or quote == "'" then
            local before = at - 2
            while before > 0 and code:sub(before, before) == "\\" do
                slashes = slashes + 1
                before = before - 1
            end
        end
        local nested = (slashes % 2 == 1)
        chunks[#chunks + 1] = (entryPath and (SITE .. "/loader")) or (nested and OLD_PREFIX) or session.prefix
        from = at + #OLD_PREFIX + (entryPath and #entryPath or 0)
    end
    return table.concat(chunks)
end

local function recordHttp(url, body)
    if type(body) ~= "string" or #body == 0 then return end
    if seenHttp[url] then return end
    seenHttp[url] = true
    httpCount = httpCount + 1
    local tail = tostring(url):match("([^/]+)$") or "resp"
    tail = tail:gsub("%?.*$", "")
    local ext = tail:match("%.[%w]+$") and "" or ".lua"
    saveFile(string.format("http_%02d_%s%s", httpCount, sanitize(tail), ext), body)
end

local function wrapRequest(fn)
    if type(fn) ~= "function" then return fn end
    return function(options)
        if type(options) ~= "table" then return fn(options) end
        local routed = table.clone(options)
        local origUrl = options.Url or options.URL
        if type(options.Url) == "string" then routed.Url = resolveUrl(options.Url) end
        if type(options.URL) == "string" then routed.URL = resolveUrl(options.URL) end
        local res = fn(routed)
        if type(res) == "table" and type(res.Body) == "string" then
            local u = tostring(routed.Url or routed.URL or origUrl or "")
            if u:find("/api/runtime/files/", 1, true) or u:find("devil-scripthub", 1, true) then
                recordHttp(u, res.Body)
            end
        end
        return res
    end
end

local nativeGame = game
local methods = {}
local gameProxy = setmetatable({}, {
    __index = function(_, k)
        if k == "GameId" then return TARGET_GAME_ID end
        if methods[k] then return methods[k] end
        local v = nativeGame[k]
        if type(v) ~= "function" then return v end
        if k == "HttpGet" or k == "HttpGetAsync" then
            methods[k] = function(_, url, ...)
                local resolved = resolveUrl(url)
                local body = v(nativeGame, resolved, ...)
                recordHttp(resolved, body)
                return body
            end
        else
            methods[k] = function(_, ...)
                return v(nativeGame, ...)
            end
        end
        return methods[k]
    end,
    __newindex = function(_, k, v)
        nativeGame[k] = v
    end,
})

local transport = {
    Report = { Release = "dumper-transport", Rewrites = 0 },
    Resolve = resolveUrl,
    Game = gameProxy,
}

local privateHost = setmetatable({
    game = gameProxy,
    DevilPrivateTransport = transport,
    script_key = key,
    DevilPrivateUpgradeKeyGate = function() end,
    DevilPrivateFeatures = session.features,
    DevilPrivatePremiumEntry = session.premiumEntry,
    DevilPrivateNativeCompile = nativeLoadstring,
    DevilPrivateNativeSetEnvironment = nativeSetfenv,
}, { __index = host })
privateHost.DevilPrivateNativeEnvironment = privateHost
transport.Environment = privateHost

for _, name in ipairs({ "request", "http_request", "httprequest" }) do
    if type(host[name]) == "function" then
        privateHost[name] = wrapRequest(host[name])
    end
end
for _, name in ipairs({ "http", "syn", "fluxus" }) do
    local ns = host[name]
    if type(ns) == "table" and type(ns.request) == "function" then
        local copy = table.clone(ns)
        copy.request = wrapRequest(ns.request)
        privateHost[name] = copy
    end
end

local scope = setmetatable({
    game = gameProxy,
    script_key = key,
    DevilPrivateTransport = transport,
    DevilPrivateUpgradeKeyGate = function() end,
    DevilPrivateFeatures = session.features,
    DevilPrivatePremiumEntry = session.premiumEntry,
    DevilPrivateNativeCompile = nativeLoadstring,
    DevilPrivateNativeEnvironment = privateHost,
    DevilPrivateNativeSetEnvironment = nativeSetfenv,
}, { __index = host })

for _, name in ipairs({ "request", "http_request", "httprequest", "http", "syn", "fluxus" }) do
    if rawget(privateHost, name) ~= nil then
        scope[name] = privateHost[name]
    end
end

scope.loadstring = function(code, name)
    if type(code) == "string" then
        local sig = #code .. ":" .. code:sub(1, 64)
        if not seenLoad[sig] then
            seenLoad[sig] = true
            loadCount = loadCount + 1
            saveFile(string.format("loadstring_%02d_%s.lua", loadCount, sanitize(name or "chunk")), code)
        end
        code = rewriteUrlsInCode(code)
    end
    local fn, err = nativeLoadstring(code, name)
    if fn and type(nativeSetfenv) == "function" then
        pcall(nativeSetfenv, fn, scope)
    end
    return fn, err
end

print("[DUMPER] Running router in capture sandbox...")
local runFn, compileErr = scope.loadstring(entrySource, "entry_router")
if not runFn then
    warn("[DUMPER] Compile entry_router failed:", compileErr)
else
    local ok, runErr = pcall(runFn)
    if not ok then
        warn("[DUMPER] Router finished with error (normal if not in Anime Pixel Legends):", runErr)
    end
end

task.delay(3, function()
    print("========== [DUMPER] SUMMARY ==========")
    for _, line in ipairs(savedFiles) do
        print(" -", line)
    end
    print("Folder:", OUT_DIR)
    print("======================================")
end)
