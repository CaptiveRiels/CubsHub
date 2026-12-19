-- ═══════════════════════════════════════════
-- Mavoryn Loader (entry point loadstring)
-- ═══════════════════════════════════════════
if getgenv and getgenv().MavorynLoader then return end
if getgenv then getgenv().MavorynLoader = true end

-- SATU-SATUNYA tempat ganti URL repo.
-- Untuk mengunci ke commit tertentu:
--   getgenv().__MAVORYN_RAW = "https://raw.githubusercontent.com/CaptiveRiels/Mavoryn/<sha>/"
local RAW = (getgenv and getgenv().__MAVORYN_RAW)
	or "https://raw.githubusercontent.com/CaptiveRiels/Mavoryn/main/"

local function fetchMany(paths)
	local results = {}
	local remaining = #paths
	for _, path in ipairs(paths) do
		task.spawn(function()
			local ok, src = pcall(function() return game:HttpGet(RAW .. path, true) end)
			results[path] = { ok = ok, src = src }
			remaining = remaining - 1
		end)
	end
	while remaining > 0 do task.wait() end
	return results
end

local function compileModule(path, fetched)
	if not fetched.ok or not fetched.src or #fetched.src < 2 then
		error("[Mavoryn] Failed to fetch module: " .. path)
	end
	local fn, err = loadstring(fetched.src, "=" .. path)
	if not fn then error("[Mavoryn] Compile error " .. path .. ": " .. tostring(err)) end
	return fn
end

-- Module boleh return table langsung (config) ATAU factory function(CTX, UI).
local function loadModule(path, fetched, ...)
	local chunk = compileModule(path, fetched)
	local result = chunk()
	if type(result) == "function" then
		return result(...)
	end
	return result
end

local okMain, errMain = pcall(function()
	local CTX = {
		Raw = RAW,
		Services = {
			Players = game:GetService("Players"),
			TeleportService = game:GetService("TeleportService"),
			TweenService = game:GetService("TweenService"),
			Http = game:GetService("HttpService"),
		},
	}

	-- Shell: semua yang dibutuhkan untuk menampilkan jendela.
	local shell = fetchMany({
		"src/core/config.lua",
		"src/core/i18n.lua",
		"src/core/assets.lua",
		"src/core/ui/kit.lua",
		"src/core/ui/page_main.lua",
	})

	CTX.Config = loadModule("src/core/config.lua", shell["src/core/config.lua"])
	CTX.I18n = loadModule("src/core/i18n.lua", shell["src/core/i18n.lua"], CTX)
	CTX.Assets = loadModule("src/core/assets.lua", shell["src/core/assets.lua"], CTX)

	local UI = loadModule("src/core/ui/kit.lua", shell["src/core/ui/kit.lua"], CTX)
	CTX.UI = UI
	local Page = loadModule("src/core/ui/page_main.lua", shell["src/core/ui/page_main.lua"], CTX, UI)

	local T = CTX.I18n.T

	-- Logo dimuat belakangan supaya tidak memblokir jendela.
	task.spawn(function()
		UI.SetLogo(CTX.Assets.image("mavoryn-mark.png"))
	end)

	local function runScriptBody(body)
		local fn, err = loadstring(body, "=MavorynScript")
		if not fn then
			Page.SetStatus(T("err_compile", tostring(err)), "bad")
			return
		end
		task.spawn(function()
			local result = fn()
			if type(result) == "table" and type(result.Load) == "function" then
				result.Load()
			end
		end)
		task.delay(0.4, function() pcall(function() UI.Destroy() end) end)
	end

	local modules = fetchMany({
		"src/core/keysystem.lua",
		"src/core/router.lua",
		"src/core/functioncheck.lua",
	})

	local okModules, errModules = pcall(function()
		CTX.Key = loadModule("src/core/keysystem.lua", modules["src/core/keysystem.lua"], CTX)
		CTX.Router = loadModule("src/core/router.lua", modules["src/core/router.lua"], CTX)
		CTX.FuncCheck = loadModule("src/core/functioncheck.lua", modules["src/core/functioncheck.lua"], CTX)
	end)
	if not okModules then
		Page.SetStatus(T("err_games") .. " (" .. tostring(errModules) .. ")", "bad")
		return
	end

	task.spawn(function()
		-- 1. Lingkungan executor
		local execName = "unknown"
		pcall(function() execName = identifyexecutor() end)

		local check = CTX.FuncCheck.scan()
		Page.SetEnv(execName, game.PlaceId, check)
		if not check.criticalOk then
			Page.SetStatus(T("err_executor"), "bad")
			return
		end

		-- 2. Daftar game (tier ditentukan server)
		local games, err = CTX.Router.loadGames()
		if not games then
			Page.SetStatus(T("err_games") .. " (" .. tostring(err) .. ")", "bad")
			return
		end

		local current, mode = CTX.Router.findCurrent(games)
		local currentId = current and current.Id or nil
		Page.SetGames(CTX.Router.sort(games, currentId), currentId)

		Page.SetOnTeleport(function(g)
			pcall(function() CTX.Services.TeleportService:Teleport(g.TeleportId) end)
		end)

		if not current then
			Page.SetKeyMode("unsupported")
			Page.SetStatus(T("status_unsupported"), "dim")
			return
		end

		local scriptPath = current.Scripts and current.Scripts[mode]
		if not scriptPath then
			Page.SetKeyMode("unsupported")
			Page.SetStatus(T("err_mode", tostring(mode)), "bad")
			return
		end

		local function launch(key)
			local ok, data = CTX.Key.request(scriptPath, key)
			if not ok then return false, data end
			runScriptBody(data.body)
			return true
		end

		Page.SetOnLaunch(function()
			if current.Tier == "free" then
				launch(nil)
				return
			end
			local saved = CTX.Key.loadSaved()
			if not saved then
				Page.SetStatus(T("status_ready"), "dim")
				return
			end
			local ok, reason = launch(saved)
			if not ok then Page.SetStatus("✕ " .. tostring(reason), "bad") end
		end)

		-- 3. Game free: langsung jalan tanpa key
		if current.Tier == "free" then
			Page.SetKeyMode("free")
			Page.SetStatus(T("status_free_launching"), "ok")
			local ok = launch(nil)
			if not ok then
				-- Server sudah mengubahnya jadi key; jatuhkan ke panel key.
				Page.SetKeyMode("key")
				Page.SetStatus(T("status_ready"), "dim")
			end
			return
		end

		-- 4. Key tersimpan
		local saved = CTX.Key.loadSaved()
		if saved then
			Page.SetKeyMode("key")
			Page.SetStatus(T("status_validating"), "dim")
			local ok, data = CTX.Key.request(scriptPath, saved)
			if ok then
				Page.SetStatus(T("status_valid"), "ok")
				task.wait(0.3)
				runScriptBody(data.body)
				return
			end
			if data == "expired" or data == "invalid_key" or data == "revoked_shared" then
				CTX.Key.clear()
			end
		end

		-- 5. Minta key
		Page.SetKeyMode("key")
		Page.SetStatus(T("status_ready"), "dim")

		Page.SetOnSubmit(function(keyText)
			Page.SetStatus(T("status_validating"), "dim")
			task.spawn(function()
				local ok, data = CTX.Key.request(scriptPath, keyText)
				if ok then
					CTX.Key.save(keyText)
					Page.SetStatus(T("status_valid"), "ok")
					task.wait(0.3)
					runScriptBody(data.body)
				else
					Page.SetBusy(false)
					Page.SetStatus("✕ " .. tostring(data), "bad")
				end
			end)
		end)
	end)
end)

if not okMain then
	if getgenv then getgenv().MavorynLoader = nil end
	warn("[Mavoryn] Loader error: " .. tostring(errMain))
end
