getgenv().decompile = nil

local h1, h2, h3, h4 = "127", "0", "0", "1"
local p1, p2 = "30", "00"
local ep1, ep2 = "/de", "compile"

local req = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request

local function enc(d)
    local e = (crypt and crypt.base64encode) or (crypt and crypt.base64 and crypt.base64.encode) or (base64_encode)
    if e then
        local ok, r = pcall(e, d)
        if ok and r then return r end
    end
    local b = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
    return ((d:gsub('.', function(x)
        local r, bt = '', x:byte()
        for i = 8, 1, -1 do r = r .. (bt % 2^i - bt % 2^(i-1) > 0 and '1' or '0') end
        return r
    end)..'0000'):gsub('%d%d%d?%d?%d?%d?', function(x)
        if #x < 6 then return '' end
        local c = 0
        for i = 1, 6 do c = c + (x:sub(i, i) == '1' and 2^(6-i) or 0) end
        return b:sub(c+1, c+1)
    end)..({ '', '==', '=' })[#d % 3 + 1])
end

getgenv().decompile = function(scr)
    local ok, bc = pcall(getscriptbytecode, scr)
    if not ok or not bc or #bc == 0 then
        return "-- failed to read data"
    end

    local sent, resp = pcall(req, {
        Url = "http://" .. h1 .. "." .. h2 .. "." .. h3 .. "." .. h4 .. ":" .. p1 .. p2 .. ep1 .. ep2,
        Method = "POST",
        Headers = { ["Content-Type"] = "text/plain" },
        Body = enc(bc),
    })

    if not sent or type(resp) ~= "table" then
        return "-- connection error"
    end

    local code = resp.StatusCode or resp.status or resp.statusCode
    if code and code ~= 200 then
        return "-- operation failed"
    end
    if resp.Success == false then
        return "-- operation failed"
    end

    local body = resp.Body or resp.body
    if type(body) ~= "string" or #body == 0 then
        return "-- operation failed"
    end

    return body
end
