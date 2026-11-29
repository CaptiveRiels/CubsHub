return {
    HubName = "Cubs",
    Version = "1.0.0",
    WorkerUrl = "https://hub-key.damms304-suspect321.workers.dev",
    KeyFile = "Cubs/key.txt",
    KeyDuration = 60 * 60 * 24, -- 24 jam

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
