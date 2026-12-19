-- Mavoryn · core/functioncheck.lua
-- Memeriksa fungsi executor. Mengembalikan ringkasan, tidak menggambar UI.
return function(CTX)
    local cfg = CTX.Config

    local REFS = {
        hookmetamethod = hookmetamethod,
        getnamecallmethod = getnamecallmethod,
        newcclosure = newcclosure,
        checkcaller = checkcaller,
        getrawmetatable = getrawmetatable,
        loadstring = loadstring,
        request = request,
        hookfunction = hookfunction,
        clonefunction = clonefunction,
        restorefunction = restorefunction,
        gethui = gethui,
        fireproximityprompt = fireproximityprompt,
        firetouchinterest = firetouchinterest,
        readfile = readfile,
        writefile = writefile,
        setclipboard = setclipboard,
        getclipboard = getclipboard,
        identifyexecutor = identifyexecutor,
    }

    local api = {}

    function api.scan()
        local list = {}
        for _, name in ipairs(cfg.CriticalFunctions) do
            list[#list + 1] = { name = name, critical = true }
        end
        for _, name in ipairs(cfg.OptionalFunctions) do
            list[#list + 1] = { name = name, critical = false }
        end

        local passed, missingCritical = 0, {}
        for _, entry in ipairs(list) do
            if type(REFS[entry.name]) == "function" then
                passed = passed + 1
            elseif entry.critical then
                missingCritical[#missingCritical + 1] = entry.name
            end
        end

        return {
            passed = passed,
            total = #list,
            criticalOk = #missingCritical == 0,
            missingCritical = missingCritical,
        }
    end

    return api
end
