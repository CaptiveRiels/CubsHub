-- CubsHub · loader.lua · v2.0.0
-- Nol shared secret. Satu-satunya kredensial di klien adalah kunci akses pengguna.
-- Gerbang kunci dibuat native supaya tidak butuh RLibrary sebelum kunci valid.

local CFG = {
	gate    = "https://rlib-worker.damms304-suspect321.workers.dev/",
	game    = "sellfries",
	adlink  = "https://cubs.pages.dev",
	keyFile = "CubsHub/key.txt",
	autoRun = true,
}

local Players = game:GetService("Players")
local HS = game:GetService("HttpService")
local req = (syn and syn.request) or http_request or request or (http and http.request)
assert(req, "Executor tidak mendukung request HTTP.")

local function hwid()
	local ok, id = pcall(function() return game:GetService("RbxAnalyticsService"):GetClientId() end)
	if ok and type(id) == "string" and #id > 8 then return id end
	if type(gethwid) == "function" then
		local ok2, v = pcall(gethwid)
		if ok2 and type(v) == "string" and #v > 8 then return v end
	end
	return tostring(Players.LocalPlayer.UserId)
end
local HWID = hwid()

local function call(path, key, method, body)
	local h = {["User-Agent"] = "CubsHub", ["Content-Type"] = "application/json"}
	if key and key ~= "" then h["X-Key"] = key; h["X-HWID"] = HWID end
	local ok, res = pcall(function()
		return req({Url = CFG.gate .. path, Method = method or "GET", Headers = h,
			Body = body and HS:JSONEncode(body) or nil, Timeout = 20000})
	end)
	if not ok or type(res) ~= "table" then return 0, nil end
	return tonumber(res.StatusCode or res.Status) or 0, res.Body or res.body
end

local function jdec(s)
	if type(s) ~= "string" then return nil end
	local ok, d = pcall(function() return HS:JSONDecode(s) end)
	return ok and type(d) == "table" and d or nil
end

local REASON = {
	missing_credentials = "Kunci atau HWID kosong.",
	invalid_key = "Kunci tidak dikenal.",
	expired = "Kunci kedaluwarsa. Ambil yang baru.",
	hwid_mismatch = "Kunci terikat perangkat lain.",
	rate_limited = "Terlalu banyak percobaan.",
	forbidden = "Ditolak server.",
	quota_exhausted = "Server sibuk, coba lagi.",
	worker_misconfigured = "Server belum dikonfigurasi.",
	key_service_unreachable = "Layanan kunci tidak terjangkau.",
	script_service_unreachable = "Layanan skrip tidak terjangkau.",
	script_not_found = "Skrip game tidak tersedia.",
	bad_game = "Nama game tidak valid.",
}
local function reasonText(st, body)
	local d = jdec(body)
	local r = d and d.reason
	if type(r) == "string" then
		local base = REASON[r] or r
		if d.retryAfterSec then base = base .. " Tunggu " .. tostring(d.retryAfterSec) .. "s." end
		return base
	end
	if st == 0 then return "Tidak ada respons jaringan." end
	return "Gagal (" .. tostring(st) .. ")."
end

local function readKey()
	if type(readfile) ~= "function" or type(isfile) ~= "function" then return nil end
	local ok, s = pcall(function()
		if not isfile(CFG.keyFile) then return nil end
		return readfile(CFG.keyFile)
	end)
	if ok and type(s) == "string" and #s > 8 then return (s:gsub("%s+", "")) end
	return nil
end
local function saveKey(k)
	pcall(function()
		if type(writefile) ~= "function" then return end
		if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("CubsHub") then
			makefolder("CubsHub")
		end
		writefile(CFG.keyFile, k)
	end)
end

-- ═══ gerbang native ═══
local parent = (type(gethui) == "function" and select(2, pcall(gethui))) or Players.LocalPlayer:WaitForChild("PlayerGui")
local old = parent:FindFirstChild("__cubs_gate")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "__cubs_gate"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 200
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local function new(class, props, p)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = p
	return o
end

local win = new("Frame", {
	Size = UDim2.fromOffset(400, 214), Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromHex("04222E"),
	BorderSizePixel = 0, Active = true, Draggable = true,
}, gui)
new("UICorner", {CornerRadius = UDim.new(0, 12)}, win)
new("UIStroke", {Color = Color3.fromHex("175A72"), Thickness = 1, Transparency = 0.3}, win)

new("TextLabel", {
	BackgroundTransparency = 1, Text = "CubsHub", Font = Enum.Font.GothamBold, TextSize = 16,
	TextColor3 = Color3.fromHex("FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 22),
}, win)
local sub = new("TextLabel", {
	BackgroundTransparency = 1, Text = "access gate · " .. CFG.game, Font = Enum.Font.Gotham, TextSize = 10,
	TextColor3 = Color3.fromHex("96CBDD"), TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(16, 33), Size = UDim2.new(1, -32, 0, 14),
}, win)

local box = new("TextBox", {
	BackgroundColor3 = Color3.fromHex("07303F"), BorderSizePixel = 0,
	Position = UDim2.fromOffset(16, 58), Size = UDim2.new(1, -32, 0, 32),
	Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromHex("FFFFFF"),
	PlaceholderColor3 = Color3.fromHex("66909E"), PlaceholderText = "CUBS-XXXX-XXXX-XXXX-XXXXXXXXXXXX",
	Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
}, win)
new("UICorner", {CornerRadius = UDim.new(0, 6)}, box)
new("UIPadding", {PaddingLeft = UDim.new(0, 10)}, box)

local status = new("TextLabel", {
	BackgroundTransparency = 1, Text = "Tempel kunci akses.", Font = Enum.Font.Gotham, TextSize = 10,
	TextColor3 = Color3.fromHex("C6ECF7"), TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Position = UDim2.fromOffset(16, 96), Size = UDim2.new(1, -32, 0, 16),
}, win)

local function button(text, x, w, accent, fn)
	local b = new("TextButton", {
		BackgroundColor3 = accent and Color3.fromHex("00D5FF") or Color3.fromHex("0B3B4C"),
		BorderSizePixel = 0, Position = UDim2.fromOffset(x, 122), Size = UDim2.new(0, w, 0, 32),
		Font = Enum.Font.GothamBold, TextSize = 11, Text = text,
		TextColor3 = accent and Color3.fromHex("04222E") or Color3.fromHex("FFFFFF"),
		AutoButtonColor = true,
	}, win)
	new("UICorner", {CornerRadius = UDim.new(0, 6)}, b)
	b.Activated:Connect(fn)
	return b
end

local function setStatus(t, good)
	status.Text = t
	status.TextColor3 = good and Color3.fromHex("2BD97F") or Color3.fromHex("FFC53D")
end

local busy = false
local function launch()
	if busy then return end
	local key = (box.Text or ""):gsub("%s+", "")
	if #key < 8 then setStatus("Kunci belum diisi.", false) return end
	busy = true
	setStatus("Memeriksa kunci…", true)

	local st, body = call("v1/session", key)
	if st ~= 200 then
		setStatus(reasonText(st, body), false)
		busy = false
		return
	end
	local d = jdec(body)
	saveKey(key)
	local hours = d and d.ttlLeft and math.floor(tonumber(d.ttlLeft) / 3600) or nil
	setStatus(hours and ("Valid. Sisa " .. hours .. " jam. Mengambil skrip…") or "Valid. Mengambil skrip…", true)

	local ss, script = call("v1/script?game=" .. CFG.game, key)
	if ss ~= 200 or type(script) ~= "string" or #script < 200 then
		setStatus(reasonText(ss, script), false)
		busy = false
		return
	end
	local fn, err = loadstring(script, "=" .. CFG.game)
	if not fn then
		setStatus("Skrip rusak: " .. tostring(err):sub(1, 50), false)
		busy = false
		return
	end

	setStatus("Menjalankan…", true)
	local G = (getgenv and getgenv()) or _G
	G.CubsHub = {gate = CFG.gate, key = key, hwid = HWID, game = CFG.game, call = call}
	task.spawn(function()
		local ok, e = pcall(fn)
		if not ok then warn("[CubsHub] skrip error: " .. tostring(e)) end
	end)
	task.delay(0.35, function() gui:Destroy() end)
end

button("Validate & Run", 16, 176, true, launch)
button("Get Key", 200, 88, false, function()
	if type(setclipboard) == "function" then
		pcall(function() setclipboard(CFG.adlink) end)
		setStatus("Tautan disalin. Selesaikan, lalu tempel kunci.", true)
	else
		setStatus(CFG.adlink, true)
	end
end)
button("Forget", 296, 88, false, function()
	pcall(function()
		if type(delfile) == "function" and type(isfile) == "function" and isfile(CFG.keyFile) then delfile(CFG.keyFile) end
	end)
	box.Text = ""
	setStatus("Kunci lokal dihapus.", true)
end)

new("TextLabel", {
	BackgroundTransparency = 1, Text = "kunci 24 jam · terikat perangkat ini", Font = Enum.Font.Gotham,
	TextSize = 9, TextColor3 = Color3.fromHex("66909E"), TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(16, 168), Size = UDim2.new(1, -32, 0, 14),
}, win)

box.FocusLost:Connect(function(enter) if enter then launch() end end)

local saved = readKey()
if saved then
	box.Text = saved
	if CFG.autoRun then task.spawn(function() task.wait(0.3) launch() end)
	else setStatus("Kunci tersimpan. Tekan Validate & Run.", true) end
end
