local CONFIG = {
    PAYLOAD_URL = "https://raw.githubusercontent.com/DevineFeline/MasterHubV2/main/payload.lua",
    AUTH_URL    = "https://raw.githubusercontent.com/DevineFeline/MasterHubV2/main/auth_keyless.lua",
}

local auth_src = game:HttpGet(CONFIG.AUTH_URL)
local auth = loadstring(auth_src)()
local result = auth.authorize()
if not result.ok then
    warn("[loader] " .. tostring(result.reason or "unauthorized"))
    return
end

local payload_src = game:HttpGet(CONFIG.PAYLOAD_URL)
local payload = loadstring(payload_src)
if not payload then warn("[loader] payload failed to compile") return end
payload()
