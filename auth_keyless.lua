local auth = {}
function auth.authorize()
    return { ok = true, reason = "keyless" }
end
return auth
