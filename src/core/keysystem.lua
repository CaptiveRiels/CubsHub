-- Mavoryn · core/keysystem.lua
return function(CTX)
    local cfg = CTX.Config
    local Http = CTX.Services.Http
    local Players = CTX.Services.Players
    local api = {}

    local function httpRequest()
        return (syn and syn.request) or http_request or request or (http and http.request)
    end

    local function req(path, body)
        local ok, res = pcall(function()
            return httpRequest()({
                Url = cfg.WorkerUrl .. path,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json",
                    ["User-Agent"] = "Mavoryn",
                },
                Body = Http:JSONEncode(body or {}),
            })
        end)
        if not ok or type(res) ~= "table" then return nil, "network" end
        local ok2, data = pcall(function() return Http:JSONDecode(res.Body or res.body or "") end)
        if not ok2 or type(data) ~= "table" then return nil, "bad_response" end
        return data, nil, tonumber(res.StatusCode or res.Status) or 0
    end

    function api.getHWID()
        local ok, h = pcall(function() return gethwid() end)
        if ok and h and h ~= "" then return tostring(h) end
        local ok2, e = pcall(identifyexecutor)
        return (ok2 and e or "UnknownExec") .. "-" .. Players.LocalPlayer.UserId
    end

    function api.loadSaved()
        local ok, content = pcall(function()
            if type(readfile) ~= "function" then return nil end
            if type(isfile) == "function" and not isfile(cfg.KeyFile) then return nil end
            return readfile(cfg.KeyFile)
        end)
        if not ok or not content then return nil end
        local key, hwid, expiry = content:match("^(.-)\n(.-)\n(%d+)$")
        if not key or not expiry then return nil end
        if hwid ~= api.getHWID() then return nil end
        if os.time() > tonumber(expiry) then return nil end
        return key
    end

    function api.save(key)
        pcall(function()
            if type(writefile) ~= "function" then return end
            local folder = cfg.KeyFile:match("^(.+)/[^/]+$")
            if folder and type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(folder) then
                makefolder(folder)
            end
            writefile(cfg.KeyFile, key .. "\n" .. api.getHWID() .. "\n" .. (os.time() + cfg.KeyDuration))
        end)
    end

    function api.clear()
        pcall(function()
            if type(delfile) == "function" and type(isfile) == "function" and isfile(cfg.KeyFile) then
                delfile(cfg.KeyFile)
            end
        end)
    end

    -- key boleh nil: server yang memutuskan apakah script itu sedang free.
    function api.request(scriptPath, key)
        local body = { hwid = api.getHWID(), script = scriptPath }
        if key and key ~= "" then body.key = key end
        local data, err, status = req("/validate", body)
        if not data then return false, err end
        if data.ok then return true, data end
        return false, data.reason or ("http_" .. tostring(status))
    end

    function api.prepareLink(provider)
        local data, err, status = req("/prepare", { hwid = api.getHWID(), provider = provider or "workink" })
        if not data then return false, err end
        if data.ok and data.url then return true, data.url end
        return false, data.reason or ("http_" .. tostring(status)), data.detail
    end

    return api
end
