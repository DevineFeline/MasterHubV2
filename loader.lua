local CONFIG = {
    VERSION = "1.0.0",
    REPO    = "DevineFeline/MasterHubv2",
    BRANCH  = "main",
}
CONFIG.BASE        = "https://raw.githubusercontent.com/" .. CONFIG.REPO .. "/" .. CONFIG.BRANCH
CONFIG.VERSION_URL = CONFIG.BASE .. "/version.json"
CONFIG.AUTH_URL    = CONFIG.BASE .. "/auth_keyless.lua"
CONFIG.PAYLOAD_URL = CONFIG.BASE .. "/payload.lua"

local HttpService = game:GetService("HttpService")

local function http_get(url)
    if string.sub(url, 1, 8) ~= "https://" then
        return nil, "url missing https://"
    end

    local ok, result = pcall(function()
        local req = (syn and syn.request) or (http and http.request) or request
        if req then
            local res = req({ Url = url, Method = "GET" })
            return res and res.Body or nil
        end
        return game:HttpGet(url)
    end)

    if not ok then return nil, tostring(result) end
    if type(result) ~= "string" or result == "" then
        return nil, "empty response"
    end
    return result, nil
end

local function semver_lt(a, b)
    local function parts(v)
        local t = {}
        for n in string.gmatch(tostring(v), "%d+") do table.insert(t, tonumber(n)) end
        return t
    end
    local A, B = parts(a), parts(b)
    for i = 1, 3 do
        if (A[i] or 0) < (B[i] or 0) then return true end
        if (A[i] or 0) > (B[i] or 0) then return false end
    end
    return false
end

local body, err = http_get(CONFIG.VERSION_URL)
if not body then
    warn("[loader] manifest fetch failed: " .. tostring(err))
    return
end

local ok, manifest = pcall(function() return HttpService:JSONDecode(body) end)
if not ok or type(manifest) ~= "table" then
    warn("[loader] manifest JSON invalid")
    return
end

if manifest.force_update and semver_lt(CONFIG.VERSION, manifest.version) then
    warn("[loader] update required -> " .. tostring(manifest.version))
    return
end

local auth_body, auth_err = http_get(CONFIG.AUTH_URL)
if not auth_body then
    warn("[loader] auth fetch failed: " .. tostring(auth_err))
    return
end

local auth_fn = loadstring(auth_body)
if not auth_fn then
    warn("[loader] auth failed to compile")
    return
end

local result = auth_fn().authorize()
if not result.ok then
    warn("[loader] " .. tostring(result.reason or "unauthorized"))
    return
end

local payload_body, payload_err = http_get(CONFIG.PAYLOAD_URL)
if not payload_body then
    warn("[loader] payload fetch failed: " .. tostring(payload_err))
    return
end

local payload = loadstring(payload_body)
if not payload then
    warn("[loader] payload failed to compile")
    return
end

payload()
