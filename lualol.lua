--[[
    lua.lol | universal exploit
    Aimbot (mobile tap toggle), ESP, Speed, Fly, Noclip, Inf Jump, Fullbright
]]

if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(0.3)

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInput  = game:GetService("UserInputService")
local Tween      = game:GetService("TweenService")
local Lighting   = game:GetService("Lighting")

local LP = Players.LocalPlayer
if not LP then
    repeat task.wait(0.1) until Players.LocalPlayer
    LP = Players.LocalPlayer
end
local Camera = workspace.CurrentCamera
local hasDrawing = (typeof(Drawing) == "table" and typeof(Drawing.new) == "function")

-- Parent
local function getParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h, "gethui" end
    end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg, "CoreGui" end
    return LP:WaitForChild("PlayerGui"), "PlayerGui"
end
local parent, parentName = getParent()
print("[lua.lol] parent:", parentName, "| drawing:", hasDrawing)

for _, c in ipairs(parent:GetChildren()) do
    if c.Name == "_lol_uni" then c:Destroy() end
end
pcall(function()
    for _, c in ipairs(LP.PlayerGui:GetChildren()) do
        if c.Name == "_lol_uni" then c:Destroy() end
    end
end)

-- Theme
local C = {
    bg      = Color3.fromRGB(10, 8, 14),
    surface = Color3.fromRGB(18, 14, 24),
    elev    = Color3.fromRGB(28, 22, 38),
    line    = Color3.fromRGB(48, 38, 62),
    text    = Color3.fromRGB(240, 238, 245),
    dim     = Color3.fromRGB(140, 128, 160),
    accent  = Color3.fromRGB(130, 90, 200),
    accent2 = Color3.fromRGB(160, 120, 220),
    red     = Color3.fromRGB(220, 60, 80),
    green   = Color3.fromRGB(70, 200, 130),
}

local EASE = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local SNAP = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function mk(cls, props, p)
    local i = Instance.new(cls)
    for k, v in pairs(props or {}) do i[k] = v end
    i.Parent = p
    return i
end
local function corner(inst, r) return mk("UICorner", { CornerRadius = UDim.new(0, r or 9) }, inst) end
local function stroke(inst, c, t)
    return mk("UIStroke", { Color = c or C.line, Thickness = t or 1 }, inst)
end

-- Root
local Gui = mk("ScreenGui", {
    Name = "_lol_uni",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 9999,
}, parent)

-- State
local S = {
    -- aimbot
    AimEnabled    = false,
    AimKeyHeld    = false,
    HoldMode      = false,
    AimFOV        = 300,
    AimSmooth     = 100,
    AimPart       = "Head",
    AimTeamCheck  = true,
    FOVCircle     = true,

    -- ESP
    ESPEnabled    = false,
    ESPNames      = true,
    ESPDist       = true,
    ESPBoxes      = true,
    ESPTracers    = false,
    ESPTeamCheck  = false,

    -- movement
    SpeedEnabled  = false,
    SpeedValue    = 60,
    FlyEnabled    = false,
    FlySpeed      = 50,
    Noclip        = false,
    InfJump       = false,

    -- visuals
    Fullbright    = false,
}

-- ============================================================
-- WINDOW
-- ============================================================
local W, H, HEAD_H, SIDEBAR_W = 480, 340, 46, 120

local Win = mk("Frame", {
    Size = UDim2.new(0, W, 0, H),
    Position = UDim2.new(0.5, -W/2, 0.5, -H/2),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Active = true,
    Visible = true,
    ClipsDescendants = true,
}, Gui)
corner(Win, 16)
stroke(Win, C.accent, 2).Transparency = 0.6

-- Header
local Head = mk("Frame", {
    Size = UDim2.new(1, 0, 0, HEAD_H),
    BackgroundColor3 = C.surface,
    BorderSizePixel = 0,
}, Win)
corner(Head, 16)
mk("Frame", {
    Size = UDim2.new(1, 0, 0, 16),
    Position = UDim2.new(0, 0, 1, -16),
    BackgroundColor3 = C.surface,
    BorderSizePixel = 0,
}, Head)

mk("TextLabel", {
    Size = UDim2.new(1, -140, 0, 18),
    Position = UDim2.new(0, 16, 0, 8),
    BackgroundTransparency = 1,
    Text = "lua.lol",
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Head)

mk("TextLabel", {
    Size = UDim2.new(1, -140, 0, 12),
    Position = UDim2.new(0, 16, 0, 26),
    BackgroundTransparency = 1,
    Text = "universal",
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextColor3 = C.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Head)

-- status
local Pill = mk("Frame", {
    Size = UDim2.new(0, 54, 0, 18),
    Position = UDim2.new(1, -128, 0.5, -9),
    BackgroundColor3 = C.elev,
    BorderSizePixel = 0,
}, Head)
corner(Pill, 9)
mk("Frame", {
    Size = UDim2.new(0, 5, 0, 5),
    Position = UDim2.new(0, 9, 0.5, -2.5),
    BackgroundColor3 = C.red,
    BorderSizePixel = 0,
}, Pill)
Instance.new("UICorner", Pill:FindFirstChildOfClass("Frame")).CornerRadius = UDim.new(0, 2.5)
mk("TextLabel", {
    Size = UDim2.new(1, -18, 1, 0),
    Position = UDim2.new(0, 17, 0, 0),
    BackgroundTransparency = 1,
    Text = "live",
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = C.red,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Pill)

-- minimize
local MinBtn = mk("TextButton", {
    Size = UDim2.new(0, 22, 0, 22),
    Position = UDim2.new(1, -66, 0.5, -11),
    BackgroundColor3 = C.elev,
    Text = "–",
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = C.dim,
    BorderSizePixel = 0,
    AutoButtonColor = false,
}, Head)
corner(MinBtn, 7)

-- close
local CloseBtn = mk("TextButton", {
    Size = UDim2.new(0, 22, 0, 22),
    Position = UDim2.new(1, -40, 0.5, -11),
    BackgroundColor3 = C.elev,
    Text = "×",
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextColor3 = C.dim,
    BorderSizePixel = 0,
    AutoButtonColor = false,
}, Head)
corner(CloseBtn, 7)

-- drag
do
    local d, si, sp
    Head.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            d, si, sp = true, i.Position, Win.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then d = false end
            end)
        end
    end)
    UserInput.InputChanged:Connect(function(i)
        if not d then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            local delta = i.Position - si
            Win.Position = UDim2.new(sp.X.Scale, sp.X.Offset + delta.X, sp.Y.Scale, sp.Y.Offset + delta.Y)
        end
    end)
end

-- Sidebar
local Sidebar = mk("Frame", {
    Size = UDim2.new(0, SIDEBAR_W, 1, -HEAD_H),
    Position = UDim2.new(0, 0, 0, HEAD_H),
    BackgroundColor3 = C.surface,
    BorderSizePixel = 0,
}, Win)
mk("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, Sidebar)
mk("UIPadding", { PaddingTop = UDim.new(0, 8) }, Sidebar)

-- Content
local Content = mk("Frame", {
    Size = UDim2.new(1, -SIDEBAR_W, 1, -HEAD_H),
    Position = UDim2.new(0, SIDEBAR_W, 0, HEAD_H),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
}, Win)

-- Tab system
local tabs = {}
local currentTab = nil

local function createTab(name, order)
    local btn = mk("TextButton", {
        Size = UDim2.new(1, -20, 0, 34),
        BackgroundColor3 = C.bg,
        Text = name,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = C.dim,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        LayoutOrder = order,
    }, Sidebar)
    corner(btn, 9)

    local page = mk("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, Content)
    mk("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 16),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
    }, page)

    local tab = { name = name, btn = btn, page = page, order = 0 }
    table.insert(tabs, tab)

    btn.MouseButton1Click:Connect(function()
        for _, t in ipairs(tabs) do
            local on = t == tab
            Tween:Create(t.btn, SNAP, {
                BackgroundColor3 = on and C.elev or C.bg,
                TextColor3 = on and C.text or C.dim,
            }):Play()
            t.page.Visible = on
        end
        currentTab = tab
        page.CanvasPosition = Vector2.new(0, 0)
    end)

    if not currentTab then
        currentTab = tab
        btn.BackgroundColor3 = C.elev
        btn.TextColor3 = C.text
        page.Visible = true
    end
    return tab
end

local function nextOrder(tab)
    tab.order = tab.order + 1
    return tab.order
end

-- Components
local function section(tab, text)
    local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = nextOrder(tab) }, tab.page)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = string.upper(text),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = C.accent2,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, f)
end

local function toggle(tab, name, default, cb)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = C.surface,
        BorderSizePixel = 0,
        LayoutOrder = nextOrder(tab),
    }, tab.page)
    corner(f); stroke(f)
    mk("TextLabel", {
        Size = UDim2.new(1, -58, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = name,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, f)
    local bg = mk("Frame", {
        Size = UDim2.new(0, 34, 0, 18),
        Position = UDim2.new(1, -46, 0.5, -9),
        BackgroundColor3 = default and C.accent or C.elev,
        BorderSizePixel = 0,
    }, f)
    corner(bg, 9)
    local knob = mk("Frame", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, default and 18 or 2, 0.5, -7),
        BackgroundColor3 = default and C.bg or C.dim,
        BorderSizePixel = 0,
    }, bg)
    corner(knob, 7)
    local state = default
    local click = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, f)
    click.MouseButton1Click:Connect(function()
        state = not state
        Tween:Create(bg, SNAP, { BackgroundColor3 = state and C.accent or C.elev }):Play()
        Tween:Create(knob, SNAP, {
            Position = UDim2.new(0, state and 18 or 2, 0.5, -7),
            BackgroundColor3 = state and C.bg or C.dim,
        }):Play()
        if cb then pcall(cb, state) end
    end)
    if cb then pcall(cb, default) end
end

local function slider(tab, name, mn, mx, default, suffix, cb)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 50),
        BackgroundColor3 = C.surface,
        BorderSizePixel = 0,
        LayoutOrder = nextOrder(tab),
    }, tab.page)
    corner(f); stroke(f)
    mk("TextLabel", {
        Size = UDim2.new(1, -70, 0, 16),
        Position = UDim2.new(0, 12, 0, 6),
        BackgroundTransparency = 1,
        Text = name,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, f)
    local val = mk("TextLabel", {
        Size = UDim2.new(0, 58, 0, 16),
        Position = UDim2.new(1, -68, 0, 6),
        BackgroundTransparency = 1,
        Text = tostring(default) .. (suffix or ""),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = C.accent2,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, f)
    local bar = mk("Frame", {
        Size = UDim2.new(1, -24, 0, 4),
        Position = UDim2.new(0, 12, 0, 34),
        BackgroundColor3 = C.line,
        BorderSizePixel = 0,
    }, f)
    corner(bar, 2)
    local fill = mk("Frame", {
        Size = UDim2.new((default - mn) / (mx - mn), 0, 1, 0),
        BackgroundColor3 = C.accent,
        BorderSizePixel = 0,
    }, bar)
    corner(fill, 2)
    local knob = mk("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((default - mn) / (mx - mn), 0, 0.5, 0),
        BackgroundColor3 = C.accent2,
        BorderSizePixel = 0,
    }, bar)
    corner(knob, 6)
    local dragging = false
    local function upd(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = math.floor(mn + (mx - mn) * rel + 0.5)
        val.Text = tostring(v) .. (suffix or "")
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        if cb then pcall(cb, v) end
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; upd(i.Position.X)
        end
    end)
    UserInput.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            upd(i.Position.X)
        end
    end)
    UserInput.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    if cb then pcall(cb, default) end
end

local function dropdown(tab, name, options, default, cb)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = C.surface,
        BorderSizePixel = 0,
        LayoutOrder = nextOrder(tab),
    }, tab.page)
    corner(f); stroke(f)
    mk("TextLabel", {
        Size = UDim2.new(0, 100, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = name,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, f)
    local b = mk("TextButton", {
        Size = UDim2.new(0, 110, 0, 22),
        Position = UDim2.new(1, -122, 0.5, -11),
        BackgroundColor3 = C.elev,
        Text = default,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextColor3 = C.text,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    }, f)
    corner(b, 5)
    local idx = 1
    for i, v in ipairs(options) do if v == default then idx = i; break end end
    b.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        b.Text = options[idx]
        if cb then pcall(cb, options[idx]) end
    end)
    if cb then pcall(cb, default) end
end

-- ============================================================
-- AIMBOT TAB
-- ============================================================
local tabAim = createTab("Aimbot", 1)
section(tabAim, "Lock")
toggle(tabAim, "Enable (or use TAP button)", false, function(v) S.AimEnabled = v; updateAimBtn() end)
toggle(tabAim, "Hold Mode (only while key held)", false, function(v) S.HoldMode = v end)
section(tabAim, "Settings")
slider(tabAim, "FOV Radius", 50, 800, 300, "px", function(v) S.AimFOV = v end)
slider(tabAim, "Smoothness (100 = instant)", 1, 100, 100, "%", function(v) S.AimSmooth = v end)
dropdown(tabAim, "Target Part", {"Head", "HumanoidRootPart", "Torso"}, "Head", function(v) S.AimPart = v end)
toggle(tabAim, "Team Check", true, function(v) S.AimTeamCheck = v end)
toggle(tabAim, "FOV Circle", true, function(v) S.FOVCircle = v end)

-- ============================================================
-- VISUALS TAB
-- ============================================================
local tabVis = createTab("Visuals", 2)
section(tabVis, "Player ESP")
toggle(tabVis, "ESP Enabled", false, function(v) S.ESPEnabled = v; updateESPState() end)
toggle(tabVis, "Names", true, function(v) S.ESPNames = v end)
toggle(tabVis, "Distance", true, function(v) S.ESPDist = v end)
toggle(tabVis, "Boxes", true, function(v) S.ESPBoxes = v end)
toggle(tabVis, "Tracers", false, function(v) S.ESPTracers = v end)
toggle(tabVis, "Team Check", false, function(v) S.ESPTeamCheck = v end)
section(tabVis, "Lighting")
toggle(tabVis, "Fullbright", false, function(v)
    S.Fullbright = v
    if v then
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
    else
        Lighting.Brightness = 1
    end
end)

-- ============================================================
-- MOVEMENT TAB
-- ============================================================
local tabMove = createTab("Movement", 3)
section(tabMove, "Speed")
toggle(tabMove, "Speed Boost", false, function(v) S.SpeedEnabled = v end)
slider(tabMove, "WalkSpeed", 16, 200, 60, "", function(v) S.SpeedValue = v end)
section(tabMove, "Fly")
toggle(tabMove, "Fly (Space/Ctrl for up/down)", false, function(v) S.FlyEnabled = v; if not v then stopFly() end end)
slider(tabMove, "Fly Speed", 10, 200, 50, "", function(v) S.FlySpeed = v end)
section(tabMove, "Misc")
toggle(tabMove, "Noclip", false, function(v) S.Noclip = v; if not v then restoreNoclip() end end)
toggle(tabMove, "Infinite Jump", false, function(v) S.InfJump = v end)

-- ============================================================
-- MOBILE AIM TAP BUTTON
-- ============================================================
local AimBtn = mk("TextButton", {
    Size = UDim2.new(0, 72, 0, 72),
    Position = UDim2.new(1, -100, 0.5, -36),
    BackgroundColor3 = C.elev,
    Text = "AIM",
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextColor3 = C.dim,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Visible = true,
}, Gui)
corner(AimBtn, 36)
local aimStroke = stroke(AimBtn, C.accent, 2)
aimStroke.Transparency = 0.3

function updateAimBtn()
    if S.AimEnabled then
        Tween:Create(AimBtn, SNAP, {
            BackgroundColor3 = C.accent,
            TextColor3 = C.text,
        }):Play()
        Tween:Create(aimStroke, SNAP, { Color = C.accent2, Transparency = 0 }):Play()
        AimBtn.Text = "ON"
    else
        Tween:Create(AimBtn, SNAP, {
            BackgroundColor3 = C.elev,
            TextColor3 = C.dim,
        }):Play()
        Tween:Create(aimStroke, SNAP, { Color = C.accent, Transparency = 0.3 }):Play()
        AimBtn.Text = "AIM"
    end
end

AimBtn.MouseButton1Click:Connect(function()
    S.AimEnabled = not S.AimEnabled
    updateAimBtn()
end)

-- draggable aim button
do
    local d, si, sp, moved
    AimBtn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            d, si, sp, moved = true, i.Position, AimBtn.Position, false
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then d = false end
            end)
        end
    end)
    UserInput.InputChanged:Connect(function(i)
        if not d then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            local delta = i.Position - si
            if delta.Magnitude > 6 then moved = true end
            AimBtn.Position = UDim2.new(sp.X.Scale, sp.X.Offset + delta.X, sp.Y.Scale, sp.Y.Offset + delta.Y)
        end
    end)
end

-- ============================================================
-- ESP IMPLEMENTATION
-- ============================================================
local ESP = {}

local function clearESPFor(pl)
    local e = ESP[pl]
    if not e then return end
    if e.name then pcall(function() e.name:Remove() end) end
    if e.dist then pcall(function() e.dist:Remove() end) end
    if e.box then pcall(function() e.box:Remove() end) end
    if e.tracer then pcall(function() e.tracer:Remove() end) end
    ESP[pl] = nil
end

local function createESPFor(pl)
    if not hasDrawing then return nil end
    local e = {}
    e.name = Drawing.new("Text")
    e.name.Center = true
    e.name.Outline = true
    e.name.OutlineColor = Color3.fromRGB(0, 0, 0)
    e.name.Size = 13
    e.name.Color = C.accent2
    e.name.Visible = false

    e.dist = Drawing.new("Text")
    e.dist.Center = true
    e.dist.Outline = true
    e.dist.OutlineColor = Color3.fromRGB(0, 0, 0)
    e.dist.Size = 11
    e.dist.Color = C.text
    e.dist.Visible = false

    e.box = Drawing.new("Square")
    e.box.Thickness = 1
    e.box.Filled = false
    e.box.Color = C.accent
    e.box.Visible = false

    e.tracer = Drawing.new("Line")
    e.tracer.Thickness = 1
    e.tracer.Color = C.accent2
    e.tracer.Visible = false

    ESP[pl] = e
    return e
end

function updateESPState()
    if not S.ESPEnabled then
        for _, e in pairs(ESP) do
            if e.name then e.name.Visible = false end
            if e.dist then e.dist.Visible = false end
            if e.box then e.box.Visible = false end
            if e.tracer then e.tracer.Visible = false end
        end
    end
end

local function renderESP()
    if not hasDrawing then return end
    if not S.ESPEnabled then
        updateESPState()
        return
    end

    local camPos = Camera.CFrame.Position
    local vp = Camera.ViewportSize
    local bottom = Vector2.new(vp.X / 2, vp.Y)

    for _, pl in ipairs(Players:GetPlayers()) do
        if pl == LP then continue end
        if S.ESPTeamCheck and pl.Team and LP.Team and pl.Team == LP.Team then
            local e = ESP[pl]
            if e then
                e.name.Visible = false
                e.dist.Visible = false
                e.box.Visible = false
                e.tracer.Visible = false
            end
            continue
        end

        local char = pl.Character
        local e = ESP[pl] or createESPFor(pl)

        if not e then continue end

        local valid = false
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            local head = char:FindFirstChild("Head")
            local hrp = char:FindFirstChild("HumanoidRootPart")

            if hum and hum.Health > 0 and head and hrp then
                local headPos = head.Position + Vector3.new(0, 0.5, 0)
                local feetPos = hrp.Position - Vector3.new(0, 3, 0)
                local screenHead, onHead = Camera:WorldToViewportPoint(headPos)
                local screenFeet, onFeet = Camera:WorldToViewportPoint(feetPos)

                if onHead and onFeet then
                    valid = true
                    local sx = screenHead.X
                    local sy = screenHead.Y

                    if S.ESPNames then
                        e.name.Text = pl.Name
                        e.name.Position = Vector2.new(sx, sy - 22)
                        e.name.Visible = true
                    else
                        e.name.Visible = false
                    end

                    if S.ESPDist then
                        local d = (headPos - camPos).Magnitude
                        e.dist.Text = math.floor(d * 0.28) .. "m"
                        e.dist.Position = Vector2.new(sx, sy - 8)
                        e.dist.Visible = true
                    else
                        e.dist.Visible = false
                    end

                    if S.ESPBoxes then
                        local h = screenFeet.Y - screenHead.Y
                        local w = h * 0.55
                        e.box.Size = Vector2.new(w, h)
                        e.box.Position = Vector2.new(sx - w/2, sy)
                        e.box.Visible = true
                    else
                        e.box.Visible = false
                    end

                    if S.ESPTracers then
                        e.tracer.From = bottom
                        e.tracer.To = Vector2.new(sx, sy)
                        e.tracer.Visible = true
                    else
                        e.tracer.Visible = false
                    end
                end
            end
        end

        if not valid then
            e.name.Visible = false
            e.dist.Visible = false
            e.box.Visible = false
            e.tracer.Visible = false
        end
    end

    for pl, e in pairs(ESP) do
        if not pl.Parent then
            clearESPFor(pl)
        end
    end
end

Players.PlayerRemoving:Connect(function(pl)
    clearESPFor(pl)
end)

-- ============================================================
-- AIMBOT LOOP
-- ============================================================
local fovCircle
if hasDrawing then
    pcall(function()
        fovCircle = Drawing.new("Circle")
        fovCircle.Thickness = 1
        fovCircle.NumSides = 64
        fovCircle.Filled = false
        fovCircle.Color = C.accent2
        fovCircle.Transparency = 0.6
        fovCircle.Visible = false
    end)
end

local function getAimPart(char)
    local p = char:FindFirstChild(S.AimPart)
    if p and p:IsA("BasePart") then return p end
    p = char:FindFirstChild("Head")
    if p and p:IsA("BasePart") then return p end
    return char:FindFirstChild("HumanoidRootPart")
end

local function findTarget()
    local vp = Camera.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local best, bestDist = nil, math.huge

    for _, pl in ipairs(Players:GetPlayers()) do
        if pl == LP then continue end
        if S.AimTeamCheck and pl.Team and LP.Team and pl.Team == LP.Team then continue end
        local char = pl.Character
        if not char then continue end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end
        local part = getAimPart(char)
        if not part then continue end
        local screen, on = Camera:WorldToViewportPoint(part.Position)
        if on then
            local d = (Vector2.new(screen.X, screen.Y) - center).Magnitude
            if d <= S.AimFOV and d < bestDist then
                bestDist = d
                best = part
            end
        end
    end
    return best
end

local aimActive = false

RunService.RenderStepped:Connect(function()
    if S.HoldMode then
        aimActive = S.AimKeyHeld and S.AimEnabled
    else
        aimActive = S.AimEnabled
    end

    -- fov circle
    if fovCircle then
        if aimActive and S.FOVCircle then
            local vp = Camera.ViewportSize
            fovCircle.Position = Vector2.new(vp.X / 2, vp.Y / 2)
            fovCircle.Radius = S.AimFOV
            fovCircle.Visible = true
        else
            fovCircle.Visible = false
        end
    end

    if not aimActive then return end

    local target = findTarget()
    if not target then return end

    local goal = CFrame.lookAt(Camera.CFrame.Position, target.Position)
    if S.AimSmooth >= 100 then
        Camera.CFrame = goal
    else
        local alpha = math.clamp(S.AimSmooth / 100, 0.02, 1)
        Camera.CFrame = Camera.CFrame:Lerp(goal, alpha)
    end
end)

-- Keybind for PC
UserInput.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    if i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode == Enum.KeyCode.E then
        S.AimKeyHeld = true
    end
end)
UserInput.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode == Enum.KeyCode.E then
        S.AimKeyHeld = false
    end
end)

-- ============================================================
-- MOVEMENT IMPLEMENTATION
-- ============================================================
local flyBV, flyBG

function stopFly()
    if flyBV then pcall(function() flyBV:Destroy() end); flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end); flyBG = nil end
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = false end
end

local function updateFly()
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end
    if not flyBV or flyBV.Parent ~= root then
        if flyBV then flyBV:Destroy() end
        if flyBG then flyBG:Destroy() end
        flyBV = Instance.new("BodyVelocity")
        flyBV.Name = "_lol_fly"
        flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = root
        flyBG = Instance.new("BodyGyro")
        flyBG.Name = "_lol_gyro"
        flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        flyBG.P = 1000
        flyBG.D = 50
        flyBG.CFrame = root.CFrame
        flyBG.Parent = root
        hum.PlatformStand = true
    end
    local dir = Vector3.zero
    if hum.MoveDirection.Magnitude > 0 then dir = Camera.CFrame.LookVector end
    if UserInput:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.yAxis end
    if UserInput:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.yAxis end
    if dir.Magnitude > 0 then dir = dir.Unit end
    flyBV.Velocity = dir * S.FlySpeed
    if flyBG then flyBG.CFrame = Camera.CFrame end
end

local origCollide = {}
function restoreNoclip()
    local char = LP.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and origCollide[p] ~= nil then
            p.CanCollide = origCollide[p]
        end
    end
    origCollide = {}
end

local function applyNoclip()
    local char = LP.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            if origCollide[p] == nil then origCollide[p] = p.CanCollide end
            p.CanCollide = false
        end
    end
end

RunService.Heartbeat:Connect(function()
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    if S.SpeedEnabled then
        hum.WalkSpeed = S.SpeedValue
    elseif hum.WalkSpeed ~= 16 and not S.FlyEnabled then
        hum.WalkSpeed = 16
    end

    if S.Noclip then applyNoclip() end

    if S.FlyEnabled then updateFly() elseif flyBV then stopFly() end

    pcall(renderESP)
end)

UserInput.JumpRequest:Connect(function()
    if not S.InfJump then return end
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
end)

-- ============================================================
-- MINIMIZE / CLOSE / LOGO
-- ============================================================
local minimized = false
local W_orig, H_orig = W, H

MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        Tween:Create(Win, EASE, { Size = UDim2.new(0, W_orig, 0, HEAD_H) }):Play()
        Sidebar.Visible = false
        Content.Visible = false
        MinBtn.Text = "+"
    else
        Tween:Create(Win, EASE, { Size = UDim2.new(0, W_orig, 0, H_orig) }):Play()
        Sidebar.Visible = true
        Content.Visible = true
        MinBtn.Text = "–"
    end
end)

local Logo = mk("TextButton", {
    Size = UDim2.new(0, 50, 0, 50),
    Position = UDim2.new(0, 20, 0, 80),
    BackgroundColor3 = C.surface,
    Text = "L",
    Font = Enum.Font.GothamBold,
    TextSize = 22,
    TextColor3 = C.accent2,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Visible = false,
}, Gui)
corner(Logo, 25)
stroke(Logo, C.accent, 2).Transparency = 0.4

CloseBtn.MouseButton1Click:Connect(function()
    Tween:Create(Win, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 40, 0, 40),
        BackgroundTransparency = 1,
    }):Play()
    task.delay(0.27, function()
        Win.Visible = false
        Win.Size = UDim2.new(0, W_orig, 0, H_orig)
        Win.BackgroundTransparency = 0
        if minimized then
            minimized = false
            Sidebar.Visible = true
            Content.Visible = true
            MinBtn.Text = "–"
        end
        Logo.Visible = true
        Logo.Size = UDim2.new(0, 0, 0, 0)
        Tween:Create(Logo, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 50, 0, 50),
        }):Play()
    end)
end)

local logoDrag, logoStart, logoPos, logoMoved
Logo.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        logoDrag, logoStart, logoPos, logoMoved = true, i.Position, Logo.Position, false
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then logoDrag = false end
        end)
    end
end)
UserInput.InputChanged:Connect(function(i)
    if not logoDrag then return end
    if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
        local delta = i.Position - logoStart
        if delta.Magnitude > 4 then logoMoved = true end
        Logo.Position = UDim2.new(logoPos.X.Scale, logoPos.X.Offset + delta.X, logoPos.Y.Scale, logoPos.Y.Offset + delta.Y)
    end
end)

Logo.MouseButton1Click:Connect(function()
    if logoMoved then return end
    Tween:Create(Logo, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 0),
    }):Play()
    task.delay(0.18, function()
        Logo.Visible = false
        Win.Size = UDim2.new(0, 40, 0, 40)
        Win.BackgroundTransparency = 1
        Win.Visible = true
        Tween:Create(Win, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, W_orig, 0, H_orig),
            BackgroundTransparency = 0,
        }):Play()
    end)
end)

-- RightShift toggle
UserInput.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        Win.Visible = not Win.Visible
    end
end)

-- Respawn watchdog
LP.CharacterAdded:Connect(function()
    task.wait(1)
    if not Win.Parent then Win.Parent = Gui end
    if not Logo.Parent then Logo.Parent = Gui end
    if not AimBtn.Parent then AimBtn.Parent = Gui end
    if flyBV then stopFly() end
end)

updateAimBtn()

print("[lua.lol] READY")
print("  drawing:", hasDrawing)
print("  parent:", parentName)
print("  window:", Win.Visible, "| aim button:", AimBtn.Visible)
