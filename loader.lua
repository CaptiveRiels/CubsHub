-- CubsHub · loader.lua · v3.0.0
-- Kontrak terbukti dari commit b35a0ed: POST /validate {key, hwid, script} → {ok, body}
-- HWID dan format file kunci kompatibel dengan loader lama.
-- Nol shared secret: satu-satunya kredensial di klien adalah kunci akses pengguna.

if getgenv and getgenv().CubsLoader then return end
if getgenv then getgenv().CubsLoader = true end

local CFG = {
	Hub = "https://hub-key.damms304-suspect321.workers.dev",
	KeyFile = "Cubs/key.txt",
	KeyDuration = 60 * 60 * 24,
	AdLink = "https://cubs.pages.dev",
}

local GAMES = {
	sellfries = {
		Name = "Sell Fries [Anomaly]",
		Routes = {
			[94891079210424] = "lobby",
			[139542527731344] = "main",
		},
		Scripts = {
			lobby = "sellfries/lobby.lua",
			main = "sellfries/main.lua",
		},
	},
}

local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local req = (syn and syn.request) or http_request or request or (http and http.request)
assert(req, "Executor tidak mendukung request HTTP.")

local function getHWID()
	local ok, h = pcall(function() return gethwid() end)
	if ok and h and h ~= "" then return tostring(h) end
	local ok2, e = pcall(identifyexecutor)
	return (ok2 and e or "UnknownExec") .. "-" .. Players.LocalPlayer.UserId
end
local HWID = getHWID()

local function post(path, body)
	local ok, res = pcall(function()
		return req({
			Url = CFG.Hub .. path, Method = "POST",
			Headers = {["Content-Type"] = "application/json"},
			Body = Http:JSONEncode(body or {}),
		})
	end)
	if not ok or not res then return nil, "network" end
	local ok2, data = pcall(function() return Http:JSONDecode(res.Body) end)
	if not ok2 then return nil, "bad_response" end
	return data, nil, res.StatusCode
end

local REASON = {
	missing_fields = "Kunci atau HWID kosong.",
	bad_json = "Permintaan rusak.",
	invalid_key = "Kunci tidak dikenal.",
	bad_script = "Path skrip tidak valid.",
	expired = "Kunci kedaluwarsa. Ambil yang baru.",
	hwid_mismatch = "Kunci terikat perangkat lain.",
	rate_limited = "Terlalu banyak percobaan.",
	quota_exhausted = "Server sibuk, coba lagi.",
	script_not_found = "Skrip tidak tersedia di server.",
	worker_misconfigured = "Server belum dikonfigurasi.",
	internal_error = "Kesalahan server.",
	unhandled_error = "Kesalahan server.",
	network = "Tidak ada respons jaringan.",
	bad_response = "Respons server rusak.",
	revoked_shared = "Kunci dicabut.",
}
local function reasonText(r, status)
	if type(r) == "string" then return REASON[r] or r end
	return "Gagal (" .. tostring(status) .. ")."
end

local function loadSaved()
	local ok, content = pcall(function()
		if type(readfile) ~= "function" then return nil end
		if type(isfile) == "function" and not isfile(CFG.KeyFile) then return nil end
		return readfile(CFG.KeyFile)
	end)
	if not ok or not content then return nil end
	local key, hwid, expiry = content:match("^(.-)\n(.-)\n(%d+)$")
	if not key or not expiry then return nil end
	if hwid ~= HWID then return nil end
	if os.time() > tonumber(expiry) then return nil end
	return key
end

local function saveKey(key)
	pcall(function()
		if type(writefile) ~= "function" then return end
		local folder = CFG.KeyFile:match("^(.+)/[^/]+$")
		if folder and type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(folder) then
			makefolder(folder)
		end
		writefile(CFG.KeyFile, key .. "\n" .. HWID .. "\n" .. (os.time() + CFG.KeyDuration))
	end)
end

local function clearKey()
	pcall(function()
		if type(delfile) == "function" and type(isfile) == "function" and isfile(CFG.KeyFile) then
			delfile(CFG.KeyFile)
		end
	end)
end

local function resolveScript()
	local pid = game.PlaceId
	for id, g in pairs(GAMES) do
		local mode = g.Routes and g.Routes[pid]
		if mode and g.Scripts and g.Scripts[mode] then
			return g.Scripts[mode], g.Name, mode, id
		end
	end
	for id, g in pairs(GAMES) do
		if g.Scripts and g.Scripts.main then
			return g.Scripts.main, g.Name, "main", id
		end
	end
	return nil
end

local SCRIPT, GAME_NAME, MODE, GAME_ID = resolveScript()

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
	Size = UDim2.fromOffset(400, 208), Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromHex("04222E"),
	BorderSizePixel = 0, Active = true, Draggable = true,
}, gui)
new("UICorner", {CornerRadius = UDim.new(0, 12)}, win)
new("UIStroke", {Color = Color3.fromHex("175A72"), Thickness = 1, Transparency = 0.3}, win)

new("TextLabel", {
	BackgroundTransparency = 1, Text = "Cubs", Font = Enum.Font.GothamBold, TextSize = 16,
	TextColor3 = Color3.fromHex("FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 22),
}, win)
new("TextLabel", {
	BackgroundTransparency = 1,
	Text = SCRIPT and (GAME_NAME .. " · " .. MODE) or "game tidak dikenali",
	Font = Enum.Font.Gotham, TextSize = 10,
	TextColor3 = Color3.fromHex("96CBDD"), TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(16, 33), Size = UDim2.new(1, -32, 0, 14),
}, win)

local box = new("TextBox", {
	BackgroundColor3 = Color3.fromHex("07303F"), BorderSizePixel = 0,
	Position = UDim2.fromOffset(16, 58), Size = UDim2.new(1, -32, 0, 32),
	Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromHex("FFFFFF"),
	PlaceholderColor3 = Color3.fromHex("66909E"), PlaceholderText = "tempel kunci akses",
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

local function setStatus(t, tone)
	status.Text = t
	status.TextColor3 = tone == "ok" and Color3.fromHex("2BD97F")
		or tone == "bad" and Color3.fromHex("FF6B6B")
		or Color3.fromHex("FFC53D")
end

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

local function runBody(body)
	local fn, err = loadstring(body, "=CubsScript")
	if not fn then
		setStatus("Compile error: " .. tostring(err):sub(1, 46), "bad")
		return false
	end
	setStatus("Menjalankan…", "ok")
	task.spawn(function()
		local ok, result = pcall(fn)
		if not ok then
			warn("[Cubs] skrip error: " .. tostring(result))
			return
		end
		if type(result) == "table" and type(result.Load) == "function" then
			pcall(result.Load)
		end
	end)
	task.delay(0.4, function() pcall(function() gui:Destroy() end) end)
	return true
end

local busy = false
local function submit(keyText)
	if busy then return end
	if not SCRIPT then
		setStatus("PlaceId ini tidak terdaftar di registry.", "bad")
		return
	end
	local key = tostring(keyText or ""):gsub("%s+", "")
	if #key < 8 then setStatus("Kunci belum diisi.", "warn") return end
	busy = true
	setStatus("Memvalidasi kunci…", "warn")

	local data, err, status = post("/validate", {key = key, hwid = HWID, script = SCRIPT})
	if not data then
		setStatus(reasonText(err, status), "bad")
		busy = false
		return
	end
	if not data.ok then
		local r = data.reason
		setStatus(reasonText(r, status), "bad")
		if r == "expired" or r == "invalid_key" or r == "revoked_shared" then clearKey() end
		busy = false
		return
	end

	saveKey(key)
	if type(data.body) ~= "string" or #data.body < 200 then
		setStatus("Server tidak mengirim isi skrip.", "bad")
		busy = false
		return
	end
	runBody(data.body)
	busy = false
end

button("Validate & Run", 16, 176, true, function() submit(box.Text) end)
button("Get Key", 200, 88, false, function()
	if type(setclipboard) == "function" then
		pcall(function() setclipboard(CFG.AdLink) end)
		setStatus("Tautan disalin. Selesaikan, lalu tempel kunci.", "ok")
	else
		setStatus(CFG.AdLink, "ok")
	end
end)
button("Forget", 296, 88, false, function()
	clearKey()
	box.Text = ""
	setStatus("Kunci lokal dihapus.", "ok")
end)

new("TextLabel", {
	BackgroundTransparency = 1, Text = "kunci 24 jam · terikat perangkat ini",
	Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = Color3.fromHex("66909E"),
	TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(16, 166), Size = UDim2.new(1, -32, 0, 14),
}, win)

box.FocusLost:Connect(function(enter) if enter then submit(box.Text) end end)

local saved = loadSaved()
if saved then
	box.Text = saved
	task.spawn(function() task.wait(0.25) submit(saved) end)
elseif SCRIPT then
	setStatus("Tempel kunci, atau ambil lewat Get Key.", "warn")
end
