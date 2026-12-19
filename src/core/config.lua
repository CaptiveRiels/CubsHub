return {
    HubName = "Mavoryn",
    Version = "2.0.0",

    -- Worker key. Ganti di sini saja kalau domain berubah.
    WorkerUrl = "https://hub-key.mavoryn.workers.dev",

    -- Lokasi key dan aset di filesystem executor.
    KeyFile = "Mavoryn/key.txt",
    AssetDir = "Mavoryn/assets",

    KeyDuration = 60 * 60 * 24, -- 24 jam
    Locale = "en",

    AdLinks = {
        { Name = "Work.ink", Provider = "workink" },
    },

    CriticalFunctions = {
        "hookmetamethod", "getnamecallmethod", "newcclosure",
        "checkcaller", "getrawmetatable", "loadstring", "request",
    },
    OptionalFunctions = {
        "hookfunction", "clonefunction", "restorefunction", "gethui",
        "fireproximityprompt", "firetouchinterest",
        "readfile", "writefile", "setclipboard", "getclipboard", "identifyexecutor",
    },
}
