-- Mavoryn · core/assets.lua
-- Mengunduh aset PNG dari repo publik, menyimpan ke cache lokal, lalu
-- mengubahnya menjadi URL yang bisa dipakai ImageLabel (getcustomasset).
return function(CTX)
    local cfg = CTX.Config
    local api = {}
    local cache = {}

    local PNG_SIG = "\137PNG\r\n\26\n"
    local JPG_SIG = "\255\216\255"

    local function hasFS()
        return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    end

    local function ensureFolder(path)
        if type(makefolder) ~= "function" or type(isfolder) ~= "function" then return end
        local dir = path:match("^(.*)/[^/]+$")
        if not dir or dir == "" then return end
        local acc = ""
        for seg in dir:gmatch("[^/]+") do
            acc = (acc == "") and seg or (acc .. "/" .. seg)
            if not isfolder(acc) then pcall(makefolder, acc) end
        end
    end

    local function customAsset(path)
        local fn = getcustomasset or getsynasset
        if type(fn) ~= "function" then return nil end
        local ok, url = pcall(fn, path)
        if ok and type(url) == "string" and url ~= "" then return url end
        return nil
    end

    local function isRaster(body)
        if type(body) ~= "string" or #body < 16 then return false end
        return body:sub(1, 8) == PNG_SIG or body:sub(1, 3) == JPG_SIG
    end

    local function httpRequest()
        return (syn and syn.request) or http_request or request or (http and http.request)
    end

    -- name: "mavoryn-mark.png". Return URL siap pakai, atau nil kalau tidak bisa.
    function api.image(name)
        if cache[name] ~= nil then return cache[name] or nil end
        if not hasFS() then cache[name] = false return nil end

        local path = cfg.AssetDir .. "/" .. name

        -- Cache lokal dulu, tidak perlu unduh ulang.
        local okExists, exists = pcall(isfile, path)
        if okExists and exists then
            local hit = customAsset(path)
            if hit then cache[name] = hit return hit end
        end

        local req = httpRequest()
        if not req then cache[name] = false return nil end

        local ok, res = pcall(function()
            return req({
                Url = CTX.Raw .. "assets/" .. name,
                Method = "GET",
                Headers = { ["User-Agent"] = "Mavoryn" },
            })
        end)
        if not ok or type(res) ~= "table" then cache[name] = false return nil end

        local status = tonumber(res.StatusCode or res.Status) or 0
        local body = res.Body or res.body
        if status < 200 or status >= 300 or not isRaster(body) then
            cache[name] = false
            return nil
        end

        ensureFolder(path)
        local okWrite = pcall(writefile, path, body)
        if not okWrite then cache[name] = false return nil end

        local url = customAsset(path)
        cache[name] = url or false
        return url
    end

    return api
end
