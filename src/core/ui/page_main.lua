-- Mavoryn · core/ui/page_main.lua
-- Halaman utama: panel key di kiri, daftar game di kanan.
return function(CTX, UI)
    local cfg = CTX.Config
    local COL = UI.COL
    local T = CTX.I18n.T
    local TeleportService = CTX.Services.TeleportService

    local PAD = 18
    local LEFT_W = 330
    local GAP = 16
    local RIGHT_X = PAD + LEFT_W + GAP

    -- Dideklarasikan di depan karena dipakai handler tombol adlink di bawah.
    local setStatus

    local page = UI.New("Frame", {
        Name = "Main",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
    }, UI.Body)

    -- ══ Panel kiri: key ══════════════════════════════════════════════
    local left = UI.New("Frame", {
        Position = UDim2.new(0, PAD, 0, 16),
        Size = UDim2.new(0, LEFT_W, 1, -32),
        BackgroundTransparency = 1,
    }, page)

    UI.Label(left, T("title_key"), UDim2.new(0.6, 0, 0, 20), UDim2.new(0, 0, 0, 0),
        { Left = true, Font = Enum.Font.GothamBold, TextSize = 12, Color = COL.Dim })

    local modeBadge = UI.Badge(left, "—", COL.Dim, UDim2.fromOffset(84, 22), UDim2.new(1, -84, 0, -1))

    local keyBox = UI.Box(left, UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, 0, 28), T("key_placeholder"))

    local checkBtn = UI.Button(left, T("btn_check"), UDim2.new(0.62, -6, 0, 38), UDim2.new(0, 0, 0, 78), "primary")
    local pasteBtn = UI.Button(left, T("btn_paste"), UDim2.new(0.38, -6, 0, 38), UDim2.new(0.62, 6, 0, 78), "ghost")
    if type(getclipboard) ~= "function" then
        pasteBtn.Visible = false
        checkBtn.Size = UDim2.new(1, 0, 0, 38)
    end

    local status = UI.Label(left, "", UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, 0, 124),
        { Left = true, Color = COL.Dim, TextSize = 12, Wrap = true })

    local divider = UI.New("Frame", {
        Position = UDim2.new(0, 0, 0, 174),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = COL.Stroke,
        BorderSizePixel = 0,
    }, left)

    UI.Label(left, T("label_get_key"), UDim2.new(1, 0, 0, 18), UDim2.new(0, 0, 0, 188),
        { Left = true, Font = Enum.Font.GothamBold, TextSize = 11, Color = COL.Dim })

    local linkButtons = {}
    local lx = 0
    for _, link in ipairs(cfg.AdLinks) do
        local b = UI.Button(left, link.Name, UDim2.fromOffset(126, 34), UDim2.new(0, lx, 0, 212), "ghost")
        linkButtons[#linkButtons + 1] = b
        b.Activated:Connect(function()
            setStatus(T("status_preparing"), "dim")
            task.spawn(function()
                local ok, url, detail = CTX.Key.prepareLink(link.Provider)
                if not ok then
                    local reason = tostring(url)
                    if detail then reason = reason .. " (" .. tostring(detail) .. ")" end
                    setStatus(T("err_link", reason), "bad")
                    return
                end
                if type(setclipboard) == "function" and pcall(setclipboard, url) then
                    setStatus(T("status_link_copied"), "ok")
                else
                    setStatus(T("status_link_manual", url), "dim")
                end
            end)
        end)
        lx = lx + 134
    end

    local envLabel = UI.Label(left, "", UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 1, -34),
        { Left = true, Color = COL.Dim, TextSize = 11 })
    local checkLabel = UI.Label(left, "", UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 1, -16),
        { Left = true, Color = COL.Dim, TextSize = 11 })

    -- ══ Panel kanan: daftar game ═════════════════════════════════════
    local right = UI.New("Frame", {
        Position = UDim2.new(0, RIGHT_X, 0, 16),
        Size = UDim2.new(1, -(RIGHT_X + PAD), 1, -32),
        BackgroundTransparency = 1,
    }, page)

    UI.Label(right, T("title_games"), UDim2.new(0.6, 0, 0, 20), UDim2.new(0, 0, 0, 0),
        { Left = true, Font = Enum.Font.GothamBold, TextSize = 12, Color = COL.Dim })

    local countLabel = UI.Label(right, "", UDim2.new(0.4, 0, 0, 20), UDim2.new(0.6, 0, 0, 0),
        { Color = COL.Dim, TextSize = 11 })

    local scroll = UI.Scroll(right, UDim2.new(1, 0, 1, -28), UDim2.new(0, 0, 0, 28))
    local listLayout = Instance.new("UIListLayout", scroll)
    listLayout.Padding = UDim.new(0, 8)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder

    -- ══ State ════════════════════════════════════════════════════════
    local onSubmit, onLaunch, onTeleport = nil, nil, nil
    local busy = false
    local keyMode = "loading"

    setStatus = function(text, kind)
        status.Text = text or ""
        status.TextColor3 = (kind == "ok") and COL.Ok or (kind == "bad") and COL.Bad or COL.Dim
    end

    local function setBusy(value)
        busy = value
        checkBtn.Text = busy and T("btn_checking") or T("btn_check")
        checkBtn.AutoButtonColor = not busy
    end

    local function refreshEnabled()
        local editable = keyMode == "key" and not busy
        keyBox.TextEditable = editable
        keyBox.TextTransparency = editable and 0 or 0.5
        checkBtn.Active = editable
        checkBtn.AutoButtonColor = editable
        checkBtn.TextTransparency = editable and 0 or 0.5
        pasteBtn.Active = editable
        pasteBtn.TextTransparency = editable and 0 or 0.5
    end

    local function setKeyMode(mode)
        keyMode = mode
        if mode == "key" then
            modeBadge.Text = T("badge_key")
            modeBadge.TextColor3 = COL.Key
        elseif mode == "free" then
            modeBadge.Text = T("badge_free")
            modeBadge.TextColor3 = COL.Free
        else
            modeBadge.Text = "—"
            modeBadge.TextColor3 = COL.Dim
        end
        refreshEnabled()
    end

    pasteBtn.Activated:Connect(function()
        local ok, clip = pcall(function() return getclipboard() end)
        if ok and clip then keyBox.Text = clip end
    end)

    checkBtn.Activated:Connect(function()
        if busy or keyMode ~= "key" or not onSubmit then return end
        setBusy(true)
        refreshEnabled()
        onSubmit(keyBox.Text)
    end)

    -- ══ Baris game ═══════════════════════════════════════════════════
    local function addRow(g, isCurrent, order)
        local row = UI.New("Frame", {
            Size = UDim2.new(1, -6, 0, 66),
            BackgroundColor3 = COL.Panel,
            BorderSizePixel = 0,
            LayoutOrder = order,
        }, scroll)
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)
        local stroke = Instance.new("UIStroke", row)
        stroke.Color = isCurrent and COL.Accent or COL.Stroke
        stroke.Transparency = isCurrent and 0.25 or 0

        local icon = UI.New("ImageLabel", {
            Position = UDim2.new(0, 10, 0.5, -22),
            Size = UDim2.fromOffset(44, 44),
            BackgroundColor3 = COL.Input,
            Image = "rbxthumb://type=GameIcon&id=" .. tostring(g.UniverseId or 0) .. "&w=150&h=150",
        }, row)
        Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 8)

        UI.Label(row, g.Name, UDim2.new(1, -64 - 100 - 60, 0, 20), UDim2.new(0, 64, 0, 11),
            { Left = true, Font = Enum.Font.GothamBold, TextSize = 13 })

        local subText, subColor
        if isCurrent then
            subText, subColor = T("label_playing"), COL.Accent
        elseif g.Tier == "free" and type(g.FreeUntil) == "string" then
            local date = g.FreeUntil:match("^(%d%d%d%d%-%d%d%-%d%d)")
            subText = date and T("badge_free_until", date) or T("badge_free")
            subColor = COL.Free
        elseif g.Tier == "free" then
            subText, subColor = T("badge_free"), COL.Free
        else
            subText, subColor = T("badge_key"), COL.Key
        end

        UI.Label(row, subText, UDim2.new(1, -64 - 100 - 60, 0, 16), UDim2.new(0, 64, 0, 34),
            { Left = true, Color = subColor, TextSize = 11 })

        UI.Badge(row, g.Tier == "free" and T("badge_free") or T("badge_key"),
            g.Tier == "free" and COL.Free or COL.Key,
            UDim2.fromOffset(52, 22), UDim2.new(1, -160, 0.5, -11))

        local action = UI.Button(row, isCurrent and T("btn_launch") or T("btn_teleport"),
            UDim2.fromOffset(90, 32), UDim2.new(1, -100, 0.5, -16),
            isCurrent and "primary" or "ghost", { TextSize = 12 })

        action.Activated:Connect(function()
            if isCurrent then
                if onLaunch then onLaunch(g) end
                return
            end
            if not g.TeleportId then return end
            UI.Confirm({
                Title = T("confirm_title", g.Name),
                Body = T("confirm_body"),
                ConfirmText = T("btn_teleport"),
                CancelText = T("btn_cancel"),
                OnConfirm = function()
                    if onTeleport then
                        onTeleport(g)
                    else
                        pcall(function() TeleportService:Teleport(g.TeleportId) end)
                    end
                end,
            })
        end)
    end

    -- ══ API ══════════════════════════════════════════════════════════
    local api = {}

    function api.SetStatus(text, kind) setStatus(text, kind) end
    function api.SetBusy(value)
        setBusy(value)
        refreshEnabled()
    end
    function api.SetKeyMode(mode) setKeyMode(mode) end
    function api.SetOnSubmit(fn) onSubmit = fn end
    function api.SetOnLaunch(fn) onLaunch = fn end
    function api.SetOnTeleport(fn) onTeleport = fn end
    function api.SetKeyText(text) keyBox.Text = text or "" end

    function api.SetEnv(execName, placeId, check)
        envLabel.Text = T("env_line", tostring(execName), tostring(placeId))
        if check then
            checkLabel.Text = check.criticalOk
                and T("env_check_ok") .. "  (" .. check.passed .. "/" .. check.total .. ")"
                or T("env_check", check.passed, check.total)
            checkLabel.TextColor3 = check.criticalOk and COL.Dim or COL.Bad
        end
    end

    function api.SetGames(list, currentId)
        for _, child in ipairs(scroll:GetChildren()) do
            if child:IsA("Frame") then child:Destroy() end
        end
        countLabel.Text = tostring(#list)
        for i, g in ipairs(list) do
            addRow(g, g.Id == currentId, i)
        end
    end

    setKeyMode("loading")
    setStatus(T("status_ready"), "dim")

    return api
end
