--[[ ============================================================================
  AnimePixelLegends - authorized payload capture
  Run AFTER setting: getgenv().script_key = "YOUR_KEY_HERE"
  Does NOT execute the returned code.
============================================================================ ]]

local SCRIPT_ID = "AnimePixelLegends"
local WORKER = "https://hamsterdiwa.com"
local OUT_FILE = "AnimePixelLegends.payload.luau"
local META_FILE = "AnimePixelLegends.capture.json"

local HttpService = game:GetService("HttpService")

local KEY = tostring((getgenv and getgenv().script_key) or script_key or "")
if KEY == "" then
    error("Set getgenv().script_key before running this capture script")
end

local req = (syn and syn.request)
    or (http and http.request)
    or http_request
    or (fluxus and fluxus.request)
    or request
if not req then
    error("This executor does not expose request/http_request")
end

local function hwid()
    local ok, id = pcall(function()
        if gethwid then
            return gethwid()
        end
        return game:GetService("RBXAnalyticsService"):GetClientId()
    end)
    return ok and tostring(id) or "unknown"
end

local function body_of(response)
    if type(response) ~= "table" then return nil end
    return response.Body or response.body
end

local function status_of(response)
    if type(response) ~= "table" then return nil end
    return tonumber(response.StatusCode or response.status_code or 200)
end

local nonce = HttpService:GenerateGUID(false) .. tostring(os.clock())
local auth_body = HttpService:JSONEncode({
    key = KEY,
    hwid = hwid(),
    script = SCRIPT_ID,
    nonce = nonce,
    chunk = true, -- ask for chunks; single data.code is handled too
})

local auth_ok, auth_response = pcall(req, {
    Url = WORKER .. "/auth",
    Method = "POST",
    Headers = { ["Content-Type"] = "application/json" },
    Body = auth_body,
})
if not auth_ok then
    error("Auth request failed: " .. tostring(auth_response))
end

local auth_text = body_of(auth_response)
if not auth_text then
    error("Auth response had no body")
end

local decode_ok, data = pcall(function()
    return HttpService:JSONDecode(auth_text)
end)
if not decode_ok or type(data) ~= "table" then
    error("Auth response was not valid JSON")
end
if data.nonce ~= nonce then
    error("Auth response nonce mismatch")
end
if not data.allowed then
    error("Auth denied: " .. tostring(data.reason or "unknown reason"))
end

local payload

if type(data.code) == "string" and #data.code > 0 then
    payload = data.code
    print("[capture] received single data.code blob")
elseif data.token and tonumber(data.len) then
    local total = tonumber(data.len)
    if total <= 0 then
        error("Auth response had an invalid data.len")
    end

    local chunk_size = 128000
    local parts = {}
    local received = 0

    local function fetch_chunk(start_pos, end_pos)
        local url = WORKER .. "/code/" .. tostring(data.token)
            .. "?s=" .. tostring(start_pos)
            .. "&e=" .. tostring(end_pos)
        local wanted = end_pos - start_pos
        local last_error

        for attempt = 1, 4 do
            local use_request = (attempt % 2 == 0)

            if use_request then
                local ok, response = pcall(req, {
                    Url = url,
                    Method = "GET",
                    Headers = { ["User-Agent"] = "Roblox/WinInet" },
                })
                local body = ok and body_of(response) or nil
                local status = ok and status_of(response) or nil
                if body and status == 200 and #body >= wanted then
                    return body:sub(1, wanted)
                end
                last_error = ok
                    and ("request chunk too short or bad status: "
                        .. tostring(#(body or "")) .. "/" .. tostring(wanted)
                        .. ", status " .. tostring(status))
                    or tostring(response)
            else
                local ok, body = pcall(function()
                    return game:HttpGet(url)
                end)
                if ok and type(body) == "string" and #body >= wanted then
                    return body:sub(1, wanted)
                end
                last_error = ok
                    and ("HttpGet chunk too short: "
                        .. tostring(#(body or "")) .. "/" .. tostring(wanted))
                    or tostring(body)
            end

            task.wait(0.4)
        end

        error("Chunk at " .. tostring(start_pos) .. " failed: " .. tostring(last_error))
    end

    for start_pos = 0, total - 1, chunk_size do
        local end_pos = math.min(start_pos + chunk_size, total)
        local part = fetch_chunk(start_pos, end_pos)
        parts[#parts + 1] = part
        received = received + #part
        print(string.format("[capture] %d/%d bytes", received, total))
        task.wait()
    end

    payload = table.concat(parts)
    if #payload < total then
        error("Payload short: " .. tostring(#payload) .. "/" .. tostring(total))
    end
else
    error("Auth response had neither data.code nor data.token/data.len")
end

if type(writefile) ~= "function" then
    error("This executor does not expose writefile")
end

writefile(OUT_FILE, payload)

local metadata = {
    script = SCRIPT_ID,
    savedAt = os.date("!%Y-%m-%dT%H:%M:%SZ"),
    bytes = #payload,
    chunked = data.token ~= nil,
    nonceChecked = true,
    source = WORKER,
}
pcall(function()
    writefile(META_FILE, HttpService:JSONEncode(metadata))
end)

print("[capture] saved " .. OUT_FILE .. " (" .. tostring(#payload) .. " bytes)")
print("[capture] saved " .. META_FILE)
print("[capture] do not execute the saved payload")
