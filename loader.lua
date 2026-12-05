local CONFIG = {
    VERSION      = "1.0.0",
    BASE         = "https://raw.githubusercontent.com/DevineFeline/MasterHubV2/main",
    VERSION_URL  = ".../version.json",
    PAYLOAD_URL  = ".../payload.lua",
    AUTH_URL     = ".../auth_keyless.lua",  -- flip to auth_keyed.lua later
}

local HttpService = game:GetService("HttpService")

local function semver_lt(a, b)
    local A, B = {}, {}
    for n in string.gmatch(a, "%d+") do table.insert(A, tonumber(n)) end
    for n in string.gmatch(b, "%d+") do table.insert(B, tonumber(n)) end
    for i = 1, 3 do
        if (A[i] or 0) < (B[i] or 0) then return true end
        if (A[i] or 0) > (B[i] or 0) then return false end
    end
    return false
end

-- 1. update check (fails open: can't reach GitHub -> still run last good behavior? No: fail closed, tell user)
local ok, manifest = pcall(function()
    return HttpService:JSONDecode(game:HttpGet(CONFIG.VERSION_URL))
end)
if not ok then
    warn("[loader] could not reach version manifest")
    return
end
if manifest.force_update and semver_lt(CONFIG.VERSION, manifest.version) then
    warn("[loader] update required: " .. manifest.version .. " — grab the new loader")
    return
end

-- 2. auth (swappable module)
local auth_src = game:HttpGet(CONFIG.AUTH_URL)
local auth = loadstring(auth_src)()
local result = auth.authorize()
if not result.ok then
    warn("[loader] " .. tostring(result.reason or "unauthorized"))
    return
end

-- 3. payload
local payload_src = game:HttpGet(CONFIG.PAYLOAD_URL)
local payload = loadstring(payload_src)
if not payload then warn("[loader] payload failed to compile") return end
payload()
