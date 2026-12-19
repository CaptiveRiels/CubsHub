-- Mavoryn · core/ui/kit.lua
-- Shell jendela: title bar, body, modal konfirmasi, dan komponen dasar.
-- Palet Night Swift.
return function(CTX)
    local cfg = CTX.Config

    local COL = {
        Bg = Color3.fromRGB(8, 10, 15),
        Panel = Color3.fromRGB(15, 19, 26),
        Input = Color3.fromRGB(22, 27, 36),
        Stroke = Color3.fromRGB(35, 42, 54),
        Text = Color3.fromRGB(230, 234, 242),
        Dim = Color3.fromRGB(135, 145, 165),
        Accent = Color3.fromRGB(139, 124, 255),
        AccentText = Color3.fromRGB(10, 12, 18),
        Aurora = Color3.fromRGB(56, 189, 248),
        Free = Color3.fromRGB(52, 211, 153),
        Key = Color3.fromRGB(245, 181, 68),
        Ok = Color3.fromRGB(52, 211, 153),
        Bad = Color3.fromRGB(248, 113, 113),
    }

    local W, H, TITLE_H = 780, 470, 48

    local UserInputService = game:GetService("UserInputService")
    local camera = workspace.CurrentCamera
    local connections = {}
    local destroyed = false

    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        connections[#connections + 1] = connection
        return connection
    end

    local Gui = Instance.new("ScreenGui")
    Gui.Name = "MavorynLoader"
    Gui.ResetOnSpawn = false
    Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    Gui.DisplayOrder = 999
    pcall(function() Gui.Parent = gethui() end)
    if not Gui.Parent then Gui.Parent = game:GetService("CoreGui") end

    local Main = Instance.new("Frame")
    Main.AnchorPoint = Vector2.new(0.5, 0.5)
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    Main.Size = UDim2.fromOffset(W, H)
    Main.BackgroundColor3 = COL.Bg
    Main.BorderSizePixel = 0
    Main.Parent = Gui
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
    Instance.new("UIStroke", Main).Color = COL.Stroke

    local Scale = Instance.new("UIScale")
    Scale.Scale = 1
    Scale.Parent = Main

    local function clampWindow()
        local viewport = camera.ViewportSize
        local width, height = W * Scale.Scale, H * Scale.Scale
        local minX, maxX = width / 2, viewport.X - width / 2
        local minY, maxY = height / 2, viewport.Y - height / 2
        local position = Main.Position
        local centerX = viewport.X * position.X.Scale + position.X.Offset
        local centerY = viewport.Y * position.Y.Scale + position.Y.Offset

        centerX = (maxX < minX) and (viewport.X / 2) or math.clamp(centerX, minX, maxX)
        centerY = (maxY < minY) and (viewport.Y / 2) or math.clamp(centerY, minY, maxY)

        Main.Position = UDim2.new(
            position.X.Scale, centerX - viewport.X * position.X.Scale,
            position.Y.Scale, centerY - viewport.Y * position.Y.Scale
        )
    end

    local function applyViewport()
        local viewport = camera.ViewportSize
        Scale.Scale = math.max(0.35, math.min(1, (viewport.X - 24) / W, (viewport.Y - 24) / H))
        clampWindow()
    end

    -- ── Title bar ─────────────────────────────────────────────────────
    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, TITLE_H)
    TitleBar.BackgroundColor3 = COL.Panel
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = Main
    Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 12)

    local barFix = Instance.new("Frame")
    barFix.Position = UDim2.new(0, 0, 1, -12)
    barFix.Size = UDim2.new(1, 0, 0, 12)
    barFix.BackgroundColor3 = COL.Panel
    barFix.BorderSizePixel = 0
    barFix.Parent = TitleBar

    local barLine = Instance.new("Frame")
    barLine.Position = UDim2.new(0, 0, 1, -1)
    barLine.Size = UDim2.new(1, 0, 0, 1)
    barLine.BackgroundColor3 = COL.Stroke
    barLine.BorderSizePixel = 0
    barLine.Parent = TitleBar

    local logo = Instance.new("ImageLabel")
    logo.AnchorPoint = Vector2.new(0, 0.5)
    logo.Position = UDim2.new(0, 16, 0.5, 0)
    logo.Size = UDim2.fromOffset(26, 26)
    logo.BackgroundTransparency = 1
    logo.Image = ""
    logo.Visible = false
    logo.Parent = TitleBar

    local title = Instance.new("TextLabel")
    title.AnchorPoint = Vector2.new(0, 0.5)
    title.Position = UDim2.new(0, 52, 0.5, 0)
    title.Size = UDim2.fromOffset(200, 22)
    title.BackgroundTransparency = 1
    title.Text = string.upper(cfg.HubName)
    title.TextColor3 = COL.Text
    title.TextSize = 15
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = TitleBar

    local ver = Instance.new("TextLabel")
    ver.AnchorPoint = Vector2.new(1, 0.5)
    ver.Position = UDim2.new(1, -52, 0.5, 0)
    ver.Size = UDim2.fromOffset(200, 18)
    ver.BackgroundTransparency = 1
    ver.Text = "v" .. cfg.Version
    ver.TextColor3 = COL.Dim
    ver.TextSize = 12
    ver.Font = Enum.Font.Gotham
    ver.TextXAlignment = Enum.TextXAlignment.Right
    ver.Parent = TitleBar

    local close = Instance.new("TextButton")
    close.AnchorPoint = Vector2.new(1, 0.5)
    close.Position = UDim2.new(1, -14, 0.5, 0)
    close.Size = UDim2.fromOffset(28, 28)
    close.BackgroundTransparency = 1
    close.Text = "✕"
    close.TextColor3 = COL.Dim
    close.TextSize = 15
    close.Font = Enum.Font.GothamBold
    close.Parent = TitleBar

    local Body = Instance.new("Frame")
    Body.Position = UDim2.new(0, 0, 0, TITLE_H)
    Body.Size = UDim2.new(1, 0, 1, -TITLE_H)
    Body.BackgroundTransparency = 1
    Body.Parent = Main

    -- ── Drag & viewport ───────────────────────────────────────────────
    local dragging, dragStart, windowStart
    connect(TitleBar.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = input
            dragStart = input.Position
            windowStart = Main.Position
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if not dragging then return end
        if input ~= dragging and input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            windowStart.X.Scale, windowStart.X.Offset + delta.X,
            windowStart.Y.Scale, windowStart.Y.Offset + delta.Y
        )
        clampWindow()
    end)
    connect(UserInputService.InputEnded, function(input)
        if input == dragging then dragging = nil end
    end)
    connect(camera:GetPropertyChangedSignal("ViewportSize"), applyViewport)
    applyViewport()

    -- ── Komponen ──────────────────────────────────────────────────────
    local UI = { COL = COL, Gui = Gui, Main = Main, Body = Body }

    function UI.New(cls, props, parent)
        local o = Instance.new(cls)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end

    function UI.Label(parent, text, size, pos, opts)
        opts = opts or {}
        return UI.New("TextLabel", {
            Size = size, Position = pos,
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = opts.Color or COL.Text,
            TextSize = opts.TextSize or 13,
            Font = opts.Font or Enum.Font.Gotham,
            TextXAlignment = opts.Left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
            TextYAlignment = opts.YCenter and Enum.TextYAlignment.Center or Enum.TextYAlignment.Top,
            TextWrapped = opts.Wrap == true,
            ZIndex = opts.ZIndex or 1,
        }, parent)
    end

    -- kind: "primary" | "ghost"
    function UI.Button(parent, text, size, pos, kind, opts)
        opts = opts or {}
        local primary = kind == "primary"
        local b = UI.New("TextButton", {
            Size = size, Position = pos,
            BackgroundColor3 = primary and COL.Accent or COL.Input,
            TextColor3 = primary and COL.AccentText or COL.Text,
            Text = text, TextSize = opts.TextSize or 13,
            Font = Enum.Font.GothamBold,
            BorderSizePixel = 0, AutoButtonColor = true,
            ZIndex = opts.ZIndex or 1,
        }, parent)
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        if not primary then
            Instance.new("UIStroke", b).Color = COL.Stroke
        end
        return b
    end

    function UI.Box(parent, size, pos, placeholder)
        local t = UI.New("TextBox", {
            Size = size, Position = pos,
            BackgroundColor3 = COL.Input, BorderSizePixel = 0,
            PlaceholderText = placeholder or "",
            PlaceholderColor3 = COL.Dim,
            Text = "", TextColor3 = COL.Text, TextSize = 13,
            Font = Enum.Font.Gotham, ClearTextOnFocus = false,
        }, parent)
        Instance.new("UICorner", t).CornerRadius = UDim.new(0, 8)
        Instance.new("UIStroke", t).Color = COL.Stroke
        local pad = Instance.new("UIPadding", t)
        pad.PaddingLeft = UDim.new(0, 12)
        pad.PaddingRight = UDim.new(0, 12)
        return t
    end

    -- Badge kecil berwarna (FREE / KEY).
    function UI.Badge(parent, text, color, size, pos)
        local b = UI.New("TextLabel", {
            Size = size, Position = pos,
            BackgroundColor3 = COL.Input,
            Text = text, TextColor3 = color,
            TextSize = 10, Font = Enum.Font.GothamBold,
            BorderSizePixel = 0,
        }, parent)
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        Instance.new("UIStroke", b).Color = COL.Stroke
        return b
    end

    function UI.Scroll(parent, size, pos)
        return UI.New("ScrollingFrame", {
            Size = size, Position = pos,
            BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = COL.Stroke,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
        }, parent)
    end

    function UI.SetLogo(url)
        if not url then return end
        logo.Image = url
        logo.Visible = true
    end

    -- Modal konfirmasi. Mengembalikan fungsi penutup.
    function UI.Confirm(opts)
        local overlay = UI.New("Frame", {
            Name = "Overlay",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            ZIndex = 50,
        }, Main)
        Instance.new("UICorner", overlay).CornerRadius = UDim.new(0, 12)

        local dialog = UI.New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.fromOffset(340, 172),
            BackgroundColor3 = COL.Panel,
            BorderSizePixel = 0,
            ZIndex = 51,
        }, overlay)
        Instance.new("UICorner", dialog).CornerRadius = UDim.new(0, 12)
        Instance.new("UIStroke", dialog).Color = COL.Stroke

        UI.Label(dialog, opts.Title or "", UDim2.new(1, -40, 0, 22), UDim2.new(0, 20, 0, 20),
            { Left = true, Font = Enum.Font.GothamBold, TextSize = 15, ZIndex = 52 })
        UI.Label(dialog, opts.Body or "", UDim2.new(1, -40, 0, 36), UDim2.new(0, 20, 0, 50),
            { Left = true, Color = COL.Dim, TextSize = 12, Wrap = true, ZIndex = 52 })

        local cancel = UI.Button(dialog, opts.CancelText or "Cancel",
            UDim2.new(0.5, -24, 0, 36), UDim2.new(0, 20, 1, -56), "ghost", { ZIndex = 52 })
        local confirm = UI.Button(dialog, opts.ConfirmText or "OK",
            UDim2.new(0.5, -24, 0, 36), UDim2.new(0.5, 4, 1, -56), "primary", { ZIndex = 52 })

        local function dismiss()
            if overlay.Parent then overlay:Destroy() end
        end

        cancel.Activated:Connect(dismiss)
        confirm.Activated:Connect(function()
            dismiss()
            if opts.OnConfirm then opts.OnConfirm() end
        end)

        return dismiss
    end

    function UI.Destroy(userClose)
        if destroyed then return end
        destroyed = true
        for _, connection in ipairs(connections) do connection:Disconnect() end
        pcall(function() Gui:Destroy() end)
        if userClose and getgenv then getgenv().MavorynLoader = nil end
    end

    connect(close.Activated, function() UI.Destroy(true) end)

    return UI
end
