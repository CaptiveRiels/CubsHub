-- Mavoryn · core/router.lua
-- Daftar game diambil dari worker (GET /games). Tier free/key ditentukan
-- server, jadi client tidak pernah perlu menghitung waktu kedaluwarsa.
return function(CTX)
    local cfg = CTX.Config
    local Http = CTX.Services.Http
    local api = {}

    local function httpRequest()
        return (syn and syn.request) or http_request or request or (http and http.request)
    end

    local function req(path)
        local ok, res = pcall(function()
            return httpRequest()({
                Url = cfg.WorkerUrl .. path,
                Method = "GET",
                Headers = { ["User-Agent"] = "Mavoryn" },
            })
        end)
        if not ok or type(res) ~= "table" then return nil, "network" end
        local ok2, data = pcall(function() return Http:JSONDecode(res.Body or res.body or "") end)
        if not ok2 or type(data) ~= "table" then return nil, "bad_response" end
        return data
    end

    function api.loadGames()
        local data, err = req("/games")
        if not data then return nil, err end
        if not data.ok or type(data.games) ~= "table" then
            return nil, data.reason or "bad_payload"
        end

        local list = {}
        for _, g in ipairs(data.games) do
            if type(g) == "table" and type(g.name) == "string" then
                list[#list + 1] = {
                    Id = g.id,
                    Name = g.name,
                    UniverseId = g.universeId,
                    TeleportId = g.teleportId,
                    Routes = type(g.routes) == "table" and g.routes or {},
                    Scripts = type(g.scripts) == "table" and g.scripts or {},
                    Tier = g.tier == "free" and "free" or "key",
                    FreeUntil = g.freeUntil,
                }
            end
        end
        return list
    end

    function api.findCurrent(list)
        local placeId = tostring(game.PlaceId)
        for _, g in ipairs(list) do
            local mode = g.Routes[placeId]
            if type(mode) == "string" then return g, mode end
        end
        return nil
    end

    -- Urutan: game yang sedang dimainkan, lalu free, lalu key.
    function api.sort(list, currentId)
        local rank = { playing = 1, free = 2, key = 3 }
        local copy = {}
        for i, g in ipairs(list) do copy[i] = g end
        table.sort(copy, function(a, b)
            local ra = (a.Id == currentId) and rank.playing or (rank[a.Tier] or rank.key)
            local rb = (b.Id == currentId) and rank.playing or (rank[b.Tier] or rank.key)
            if ra ~= rb then return ra < rb end
            return a.Name < b.Name
        end)
        return copy
    end

    return api
end
