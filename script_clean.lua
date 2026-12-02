-- //============================================================
-- //   CRAZY 8 BALL VIN-X  v4.0
-- //   Machined by Anonymous Group
-- //   discord.gg/NBbTgaeyds
-- //============================================================

-- ============================================================
--  SERVICES + CORE
-- ============================================================
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local TeleportService  = game:GetService("TeleportService")
local Workspace        = game:GetService("Workspace")
local CoreGui          = game:GetService("CoreGui")

local lp    = Players.LocalPlayer
local mouse = lp:GetMouse()
local cam   = Workspace.CurrentCamera

-- ============================================================
--  PRINT BANNER
-- ============================================================
print("╔══════════════════════════════════════════╗")
print("║  🎱  CRAZY 8 BALL — VIN-X  v4.0          ║")
print("║  Machined by Anonymous Group              ║")
print("║  discord.gg/NBbTgaeyds                    ║")
print("╠══════════════════════════════════════════╣")
print("║  [+] Auto Win      [+] Auto Aim           ║")
print("║  [+] Silent Aim    [+] Snake (5-rail)     ║")
print("║  [+] Ghost Ball    [+] Ball ESP            ║")
print("║  [+] Pocket ESP    [+] Anti Foul           ║")
print("║  [+] Inf Turn      [+] Auto Rejoin         ║")
print("║  [+] Auto Join     [+] Pocket Snap         ║")
print("║  [+] Foul Rescue   [+] Zero-lag loops      ║")
print("╚══════════════════════════════════════════╝")

-- ============================================================
--  STATE
-- ============================================================
local S = {
    AutoWin    = false,
    AutoAim    = false,
    SilentAim  = false,
    BallTP     = false,
    MaxPower   = false,
    Snake      = false,
    GhostBall  = false,
    PocketESP  = false,
    BallESP    = false,
    AutoSpin   = false,
    AntiAFK    = false,
    AutoRejoin = false,
    InfTurn    = false,
    AntiFoul   = false,
    PocketSnap = false,  -- pocket-to-ball auto-pull when no range
    AutoJoin   = false,  -- auto queue into next available match
    FoulRescue = false,  -- move foul'd ball to safe centre
}

local ShotForce  = 75
local SpinStr    = 50
local sessBalls  = 0
local sessWins   = 0
local sessStreak = 0
local statLbls   = {}

-- ============================================================
--  THROTTLE TABLE — per-feature cooldown, kills lag
--  each feature only fires every N heartbeat seconds
-- ============================================================
local _cd = {}
local function Throttle(key, interval)
    local now = tick()
    if (now - (_cd[key] or 0)) >= interval then
        _cd[key] = now
        return true
    end
    return false
end

-- ============================================================
--  HELPERS
-- ============================================================
local _holeCache, _holeCacheT = {}, 0
local function GetHoles()
    if tick() - _holeCacheT < 3 then return _holeCache end
    local t = {}
    for _, v in ipairs(Workspace:GetDescendants()) do
        local n = v.Name:lower()
        if (n:find("hole") or n:find("pocket")) and v:IsA("BasePart") then
            t[#t+1] = v
        end
    end
    _holeCache, _holeCacheT = t, tick()
    return t
end

local _ballCache, _ballCacheT = {}, 0
local function GetAllBalls()
    if tick() - _ballCacheT < 1 then return _ballCache end
    local t = {}
    for _, v in ipairs(Workspace:GetDescendants()) do
        local n = v.Name:lower()
        if n:find("ball") and v:IsA("BasePart") and not n:find("cue") then
            t[#t+1] = v
        end
    end
    _ballCache, _ballCacheT = t, tick()
    return t
end

local function GetCueBall()
    for _, v in ipairs(Workspace:GetDescendants()) do
        local n = v.Name:lower()
        if (n=="cueball" or n=="cue ball" or n=="whiteball"
            or n=="ball0" or n=="white") and v:IsA("BasePart") then
            return v
        end
    end
end

local function NearestHole(pos)
    local holes = GetHoles()
    if #holes == 0 then return nil end
    local best, bd = holes[1], math.huge
    for _, h in ipairs(holes) do
        local d = (h.Position - pos).Magnitude
        if d < bd then best, bd = h, d end
    end
    return best
end

local function PushBall(ball, target)
    if not ball or not ball.Parent then return end
    local bp = ball:FindFirstChildOfClass("BodyPosition")
    if not bp then
        bp = Instance.new("BodyPosition")
        bp.MaxForce = Vector3.new(1e6,1e6,1e6)
        bp.P = 2e4; bp.D = 400
        bp.Parent = ball
    end
    bp.Position = target
end

-- ============================================================
--  AUTO JOIN — searches lobby/match frames by common names
-- ============================================================
local function TryAutoJoin()
    -- scan for a "Play" or "Join" button in any GUI and fire it
    local function ScanGui(root)
        for _, v in ipairs(root:GetDescendants()) do
            if v:IsA("TextButton") or v:IsA("ImageButton") then
                local t = v.Name:lower()
                local tx = (v:IsA("TextButton") and v.Text:lower()) or ""
                if t:find("play") or t:find("join") or t:find("queue")
                    or tx:find("play") or tx:find("join") or tx:find("queue") then
                    pcall(function()
                        v.MouseButton1Click:Fire()
                    end)
                    return true
                end
            end
        end
        return false
    end

    -- check PlayerGui and CoreGui
    for _, g in ipairs({lp:FindFirstChild("PlayerGui"), CoreGui}) do
        if g and ScanGui(g) then return end
    end

    -- fallback: teleport to same game
    pcall(function()
        local placeId = game.PlaceId
        if placeId and placeId ~= 0 then
            TeleportService:Teleport(placeId, lp)
        end
    end)
end

-- ============================================================
--  UI HELPERS
-- ============================================================
local function Corner(r, p)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0,r); c.Parent = p
end
local function Stroke(col, t, p)
    local s = Instance.new("UIStroke")
    s.Color = col; s.Thickness = t; s.Parent = p
end
local function Shadow(p)
    local s = Instance.new("ImageLabel")
    s.Name = "Shadow"
    s.AnchorPoint = Vector2.new(0.5,0.5)
    s.BackgroundTransparency = 1
    s.Position = UDim2.new(0.5,0,0.5,4)
    s.Size = UDim2.new(1,24,1,24)
    s.ZIndex = p.ZIndex - 1
    s.Image = "rbxassetid://6014261993"
    s.ImageColor3 = Color3.fromRGB(0,0,0)
    s.ImageTransparency = 0.5
    s.SliceCenter = Rect.new(49,49,450,450)
    s.ScaleType = Enum.ScaleType.Slice
    s.Parent = p
end

-- ============================================================
--  GUI ROOT — Delta/Synapse/Krnl/Fluxus/mobile fallback
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name           = "VinX_CB_v4"
gui.ResetOnSpawn   = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
gui.DisplayOrder   = 999

local ok = false
if not ok then pcall(function()
    if syn and syn.protect_gui then syn.protect_gui(gui) end
    gui.Parent = CoreGui; ok = true
end) end
if not ok then pcall(function()
    gui.Parent = gethui(); ok = true
end) end
if not ok then
    gui.Parent = lp:WaitForChild("PlayerGui")
end

-- ============================================================
--  FLOATING ICON BUTTON (drag anywhere on screen)
-- ============================================================
local IconBtn = Instance.new("ImageButton")
IconBtn.Name              = "VinXIcon"
IconBtn.Size              = UDim2.new(0,54,0,54)
IconBtn.Position          = UDim2.new(0,16,0.5,-27)
IconBtn.BackgroundColor3  = Color3.fromRGB(18,0,40)
IconBtn.BorderSizePixel   = 0
IconBtn.ZIndex            = 100
IconBtn.Image             = ""
IconBtn.Parent            = gui
Corner(27, IconBtn)
Stroke(Color3.fromRGB(140,0,255), 2, IconBtn)
Shadow(IconBtn)

local glow = Instance.new("Frame")
glow.Size                = UDim2.new(1,10,1,10)
glow.Position            = UDim2.new(0,-5,0,-5)
glow.BackgroundColor3    = Color3.fromRGB(120,0,220)
glow.BackgroundTransparency = 0.7
glow.BorderSizePixel     = 0
glow.ZIndex              = 99
glow.Parent              = IconBtn
Corner(32, glow)

local iconLbl = Instance.new("TextLabel")
iconLbl.Size                = UDim2.new(1,0,1,0)
iconLbl.BackgroundTransparency = 1
iconLbl.Text                = "8"
iconLbl.TextColor3          = Color3.fromRGB(255,255,255)
iconLbl.Font                = Enum.Font.GothamBold
iconLbl.TextSize            = 26
iconLbl.TextXAlignment      = Enum.TextXAlignment.Center
iconLbl.ZIndex              = 101
iconLbl.Parent              = IconBtn

TweenService:Create(glow, TweenInfo.new(1.1,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true), {
    BackgroundTransparency = 0.95,
    Size     = UDim2.new(1,18,1,18),
    Position = UDim2.new(0,-9,0,-9),
}):Play()

-- drag logic — works for touch AND mouse
local iconDragging = false
local iconDragStart, iconStartPos
IconBtn.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1
       or inp.UserInputType == Enum.UserInputType.Touch then
        iconDragging    = false
        iconDragStart   = inp.Position
        iconStartPos    = IconBtn.Position
    end
end)
IconBtn.InputChanged:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseMovement
       or inp.UserInputType == Enum.UserInputType.Touch then
        if iconDragStart then
            local delta = inp.Position - iconDragStart
            if delta.Magnitude > 6 then
                iconDragging = true
                -- clamp to screen edges
                local vp = cam.ViewportSize
                local nx = math.clamp(iconStartPos.X.Offset + delta.X, 0, vp.X-54)
                local ny = math.clamp(iconStartPos.Y.Offset + delta.Y, 0, vp.Y-54)
                IconBtn.Position = UDim2.new(0, nx, 0, ny)
            end
        end
    end
end)
IconBtn.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1
       or inp.UserInputType == Enum.UserInputType.Touch then
        iconDragStart = nil
    end
end)

-- ============================================================
--  MAIN WINDOW  (wider, taller, scrollable panes)
-- ============================================================
local WIN = Instance.new("Frame")
WIN.Name              = "Main"
WIN.Size              = UDim2.new(0,320,0,500)
WIN.Position          = UDim2.new(0,80,0.5,-250)
WIN.BackgroundColor3  = Color3.fromRGB(10,10,20)
WIN.BorderSizePixel   = 0
WIN.Active            = true
WIN.Draggable         = true
WIN.ClipsDescendants  = true
WIN.Visible           = false
WIN.ZIndex            = 50
WIN.Parent            = gui
Corner(14, WIN)
Stroke(Color3.fromRGB(90,0,180), 1.5, WIN)
Shadow(WIN)

-- also allow swipe-scroll on win itself for mobile
local winDragging = false
local winDS, winSP
WIN.InputBegan:Connect(function(inp)
    if WIN.Draggable then return end  -- if normal drag already active, skip
    if inp.UserInputType == Enum.UserInputType.Touch then
        winDragging = true; winDS = inp.Position; winSP = WIN.Position
    end
end)
WIN.InputChanged:Connect(function(inp)
    if winDragging and inp.UserInputType == Enum.UserInputType.Touch then
        local d = inp.Position - winDS
        WIN.Position = UDim2.new(winSP.X.Scale, winSP.X.Offset+d.X,
                                 winSP.Y.Scale, winSP.Y.Offset+d.Y)
    end
end)
WIN.InputEnded:Connect(function() winDragging = false end)

IconBtn.MouseButton1Click:Connect(function()
    if iconDragging then return end
    WIN.Visible = not WIN.Visible
    TweenService:Create(WIN, TweenInfo.new(0.2,Enum.EasingStyle.Back,Enum.EasingDirection.Out), {
        Size = WIN.Visible and UDim2.new(0,320,0,500) or UDim2.new(0,320,0,0)
    }):Play()
    TweenService:Create(iconLbl, TweenInfo.new(0.25), {
        TextColor3 = WIN.Visible
            and Color3.fromRGB(180,100,255)
            or  Color3.fromRGB(255,255,255)
    }):Play()
end)

-- ============================================================
--  HEADER
-- ============================================================
local HDR = Instance.new("Frame")
HDR.Size             = UDim2.new(1,0,0,46)
HDR.BackgroundColor3 = Color3.fromRGB(14,0,30)
HDR.BorderSizePixel  = 0; HDR.Parent = WIN
Corner(14, HDR)

do  -- gradient bar
    local g = Instance.new("Frame")
    g.Size = UDim2.new(1,0,0,2); g.Position = UDim2.new(0,0,1,-2)
    g.BackgroundColor3 = Color3.fromRGB(100,0,220); g.BorderSizePixel = 0
    g.Parent = HDR
end

local TITL = Instance.new("TextLabel")
TITL.Size       = UDim2.new(1,-90,0,24); TITL.Position = UDim2.new(0,38,0,5)
TITL.BackgroundTransparency = 1
TITL.Text       = "CRAZY 8 BALL  *  VIN-X"
TITL.TextColor3 = Color3.fromRGB(210,130,255)
TITL.Font       = Enum.Font.GothamBold; TITL.TextSize = 12
TITL.TextXAlignment = Enum.TextXAlignment.Left; TITL.Parent = HDR

local SUBT = Instance.new("TextLabel")
SUBT.Size       = UDim2.new(1,-90,0,14); SUBT.Position = UDim2.new(0,38,0,27)
SUBT.BackgroundTransparency = 1
SUBT.Text       = "v4.0  |  Anonymous Group"
SUBT.TextColor3 = Color3.fromRGB(80,40,120)
SUBT.Font       = Enum.Font.Gotham; SUBT.TextSize = 9
SUBT.TextXAlignment = Enum.TextXAlignment.Left; SUBT.Parent = HDR

local iHdr = Instance.new("TextLabel")
iHdr.Size = UDim2.new(0,30,0,30); iHdr.Position = UDim2.new(0,6,0.5,-15)
iHdr.BackgroundColor3 = Color3.fromRGB(100,0,200)
iHdr.BorderSizePixel = 0
iHdr.Text = "8"; iHdr.TextColor3 = Color3.new(1,1,1)
iHdr.Font = Enum.Font.GothamBold; iHdr.TextSize = 16
iHdr.Parent = HDR; Corner(15, iHdr)

local function HBtn(txt, xOff, bg)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0,24,0,24); b.Position = UDim2.new(1,xOff,0.5,-12)
    b.BackgroundColor3 = bg; b.Text = txt
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold; b.TextSize = 11
    b.BorderSizePixel = 0; b.Parent = HDR
    Corner(5,b); return b
end
local BMIN = HBtn("-", -52, Color3.fromRGB(30,30,55))
local BCLS = HBtn("X", -24, Color3.fromRGB(100,18,18))

-- ============================================================
--  TAB BAR
-- ============================================================
local TABBAR = Instance.new("Frame")
TABBAR.Size             = UDim2.new(1,0,0,30)
TABBAR.Position         = UDim2.new(0,0,0,46)
TABBAR.BackgroundColor3 = Color3.fromRGB(8,8,16)
TABBAR.BorderSizePixel  = 0; TABBAR.Parent = WIN

local TABNAMES = {"Aim","Visual","Misc","Stats"}
local TABICONS = {"[>]","[*]","[~]","[#]"}
local tabBtns = {}; local panes = {}

for i, name in ipairs(TABNAMES) do
    local b = Instance.new("TextButton")
    b.Size               = UDim2.new(0.25,0,1,0)
    b.Position           = UDim2.new(0.25*(i-1),0,0,0)
    b.BackgroundTransparency = 1
    b.Text               = TABICONS[i].." "..name
    b.TextColor3         = Color3.fromRGB(80,55,110)
    b.Font               = Enum.Font.GothamBold; b.TextSize = 10
    b.BorderSizePixel    = 0; b.Parent = TABBAR
    tabBtns[i]           = b

    local line = Instance.new("Frame")
    line.Name            = "Line"
    line.Size            = UDim2.new(0.8,0,0,2)
    line.Position        = UDim2.new(0.1,0,1,-2)
    line.BackgroundColor3 = Color3.fromRGB(120,0,220)
    line.BorderSizePixel = 0; line.Visible = false; line.Parent = b
    Corner(1,line)

    -- SCROLLING FRAME — vertical AND horizontal, mobile-friendly
    local p = Instance.new("ScrollingFrame")
    p.Size                 = UDim2.new(1,0,1,-76)
    p.Position             = UDim2.new(0,0,0,76)
    p.BackgroundTransparency = 1; p.BorderSizePixel = 0
    p.ScrollBarThickness   = 3
    p.ScrollBarImageColor3 = Color3.fromRGB(100,0,200)
    p.CanvasSize           = UDim2.new(0,0,0,0)
    p.AutomaticCanvasSize  = Enum.AutomaticSize.Y
    p.ScrollingDirection   = Enum.ScrollingDirection.Y
    p.ElasticBehavior      = Enum.ElasticBehavior.WhenScrollable
    p.Visible              = false; p.Parent = WIN

    local ul = Instance.new("UIListLayout")
    ul.SortOrder = Enum.SortOrder.LayoutOrder
    ul.Padding   = UDim.new(0,4); ul.Parent = p

    local up = Instance.new("UIPadding")
    up.PaddingLeft   = UDim.new(0,8); up.PaddingRight  = UDim.new(0,8)
    up.PaddingTop    = UDim.new(0,6); up.PaddingBottom = UDim.new(0,8)
    up.Parent        = p
    panes[i] = p
end

local activeTab = 1
local function SetTab(i)
    activeTab = i
    for j, b in ipairs(tabBtns) do
        local on = (j==i)
        b.TextColor3 = on and Color3.fromRGB(210,130,255) or Color3.fromRGB(80,55,110)
        b:FindFirstChild("Line").Visible = on
    end
    for j, p in ipairs(panes) do p.Visible = (j==i) end
end
for i, b in ipairs(tabBtns) do
    b.MouseButton1Click:Connect(function() SetTab(i) end)
end
SetTab(1)

-- ============================================================
--  UI BUILDER HELPERS
-- ============================================================
local function Sec(parent, txt)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1,0,0,18); l.BackgroundTransparency = 1
    l.Text = txt; l.TextColor3 = Color3.fromRGB(100,30,160)
    l.Font = Enum.Font.GothamBold; l.TextSize = 9
    l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = parent
end

local function Toggle(parent, label, sub, key)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,0,0,46)
    row.BackgroundColor3 = Color3.fromRGB(14,14,26)
    row.BorderSizePixel  = 0; row.Parent = parent
    Corner(9, row); Stroke(Color3.fromRGB(30,20,50), 1, row)

    local nm = Instance.new("TextLabel")
    nm.Size = UDim2.new(1,-54,0,20); nm.Position = UDim2.new(0,10,0,5)
    nm.BackgroundTransparency = 1; nm.Text = label
    nm.TextColor3 = Color3.fromRGB(220,210,245)
    nm.Font = Enum.Font.GothamBold; nm.TextSize = 12
    nm.TextXAlignment = Enum.TextXAlignment.Left; nm.Parent = row

    local sb = Instance.new("TextLabel")
    sb.Size = UDim2.new(1,-54,0,14); sb.Position = UDim2.new(0,10,0,27)
    sb.BackgroundTransparency = 1; sb.Text = sub
    sb.TextColor3 = Color3.fromRGB(70,50,100)
    sb.Font = Enum.Font.Gotham; sb.TextSize = 9
    sb.TextXAlignment = Enum.TextXAlignment.Left; sb.Parent = row

    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0,40,0,22); pill.Position = UDim2.new(1,-50,0.5,-11)
    pill.BackgroundColor3 = Color3.fromRGB(28,28,45)
    pill.BorderSizePixel  = 0; pill.Parent = row
    Corner(11, pill)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0,16,0,16); knob.Position = UDim2.new(0,3,0.5,-8)
    knob.BackgroundColor3 = Color3.fromRGB(70,60,100)
    knob.BorderSizePixel  = 0; knob.Parent = pill
    Corner(8, knob)

    local function Refresh()
        local on = S[key]
        TweenService:Create(pill, TweenInfo.new(0.14), {
            BackgroundColor3 = on and Color3.fromRGB(120,0,210) or Color3.fromRGB(28,28,45)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.14), {
            Position         = on and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8),
            BackgroundColor3 = on and Color3.fromRGB(220,170,255) or Color3.fromRGB(70,60,100)
        }):Play()
        TweenService:Create(row, TweenInfo.new(0.14), {
            BackgroundColor3 = on and Color3.fromRGB(20,10,38) or Color3.fromRGB(14,14,26)
        }):Play()
    end

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,0,1,0); btn.BackgroundTransparency = 1
    btn.Text = ""; btn.Parent = row
    btn.MouseButton1Click:Connect(function()
        S[key] = not S[key]; Refresh()
        print("[VIN-X] "..label.." >> "..(S[key] and "ON" or "OFF"))
    end)
    Refresh()
end

local function Slider(parent, label, initVal, minV, maxV, onChange)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,0,0,54)
    row.BackgroundColor3 = Color3.fromRGB(14,14,26)
    row.BorderSizePixel  = 0; row.Parent = parent
    Corner(9, row); Stroke(Color3.fromRGB(30,20,50), 1, row)

    local nm = Instance.new("TextLabel")
    nm.Size = UDim2.new(0.6,0,0,18); nm.Position = UDim2.new(0,10,0,6)
    nm.BackgroundTransparency = 1; nm.Text = label
    nm.TextColor3 = Color3.fromRGB(220,210,245)
    nm.Font = Enum.Font.GothamBold; nm.TextSize = 12
    nm.TextXAlignment = Enum.TextXAlignment.Left; nm.Parent = row

    local vl = Instance.new("TextLabel")
    vl.Size = UDim2.new(0.35,0,0,18); vl.Position = UDim2.new(0.65,0,0,6)
    vl.BackgroundTransparency = 1; vl.Text = tostring(initVal).."%"
    vl.TextColor3 = Color3.fromRGB(180,100,255)
    vl.Font = Enum.Font.GothamBold; vl.TextSize = 12
    vl.TextXAlignment = Enum.TextXAlignment.Right; vl.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1,-20,0,6); track.Position = UDim2.new(0,10,0,36)
    track.BackgroundColor3 = Color3.fromRGB(28,28,45)
    track.BorderSizePixel  = 0; track.Parent = row
    Corner(3, track)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((initVal-minV)/(maxV-minV),0,1,0)
    fill.BackgroundColor3 = Color3.fromRGB(120,0,210)
    fill.BorderSizePixel  = 0; fill.Parent = track
    Corner(3, fill)

    local thumb = Instance.new("TextButton")
    thumb.Size = UDim2.new(0,18,0,18); thumb.AnchorPoint = Vector2.new(0.5,0.5)
    thumb.Position = UDim2.new((initVal-minV)/(maxV-minV),0,0.5,0)
    thumb.BackgroundColor3 = Color3.fromRGB(200,140,255)
    thumb.Text = ""; thumb.BorderSizePixel = 0; thumb.Parent = track
    Corner(9, thumb)

    local dragging = false
    thumb.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
           or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
           or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
                        or i.UserInputType == Enum.UserInputType.Touch) then
            local rel = math.clamp(
                (i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            local val = math.floor(minV + rel*(maxV-minV))
            vl.Text = tostring(val).."%"
            fill.Size  = UDim2.new(rel,0,1,0)
            thumb.Position = UDim2.new(rel,0,0.5,0)
            onChange(val)
        end
    end)
end

local function StatGrid(parent, pairs_)
    local grid = Instance.new("Frame")
    grid.Size = UDim2.new(1,0,0,90); grid.BackgroundTransparency = 1; grid.Parent = parent
    local gl = Instance.new("UIGridLayout")
    gl.CellSize    = UDim2.new(0.5,-4,1,0)
    gl.CellPadding = UDim2.new(0,6,0,6); gl.Parent = grid
    for _, pr in ipairs(pairs_) do
        local card = Instance.new("Frame")
        card.BackgroundColor3 = Color3.fromRGB(14,14,26)
        card.BorderSizePixel  = 0; card.Parent = grid
        Corner(9, card); Stroke(Color3.fromRGB(40,0,80), 1, card)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1,0,0,16); lbl.Position = UDim2.new(0,0,0,8)
        lbl.BackgroundTransparency = 1; lbl.Text = pr[1]
        lbl.TextColor3 = Color3.fromRGB(80,50,120)
        lbl.Font = Enum.Font.Gotham; lbl.TextSize = 9
        lbl.TextXAlignment = Enum.TextXAlignment.Center; lbl.Parent = card
        local val = Instance.new("TextLabel")
        val.Size = UDim2.new(1,0,0,30); val.Position = UDim2.new(0,0,0,24)
        val.BackgroundTransparency = 1; val.Text = "0"
        val.TextColor3 = Color3.fromRGB(200,120,255)
        val.Font = Enum.Font.GothamBold; val.TextSize = 24
        val.TextXAlignment = Enum.TextXAlignment.Center; val.Parent = card
        statLbls[pr[2]] = val
    end
end

-- ============================================================
--  BUILD PANES
-- ============================================================
Sec(panes[1], "── POOL CHEATS ──")
Toggle(panes[1], "Auto Win",       "Bot masukin semua bola ke pocket",          "AutoWin")
Toggle(panes[1], "Auto Aim",       "Lock aim ke pocket, kamu yang narik",       "AutoAim")
Toggle(panes[1], "Silent Aim",     "Aim ke pocket tanpa gerak kamera",          "SilentAim")
Toggle(panes[1], "Ball Teleport",  "TP bola ke pocket terdekat",                "BallTP")
Toggle(panes[1], "Pocket Snap",    "Tarik bola ke pocket saat di luar jangkau", "PocketSnap")
Sec(panes[1], "── SHOT POWER ──")
Slider(panes[1], "Shot Force", ShotForce, 0, 100, function(v) ShotForce=v end)
Toggle(panes[1], "Max Power Lock", "Force max tiap tembakan",                   "MaxPower")

Sec(panes[2], "── TRAJECTORY ──")
Toggle(panes[2], "Snake Mode",   "Prediksi pantul 5 rail berwarna",             "Snake")
Toggle(panes[2], "Ghost Ball",   "Preview impact cueball",                      "GhostBall")
Toggle(panes[2], "Pocket ESP",   "Highlight semua pocket",                      "PocketESP")
Toggle(panes[2], "Ball ESP",     "Label nomor di atas tiap bola",               "BallESP")
Sec(panes[2], "── SPIN ──")
Toggle(panes[2], "Auto Spin",    "AI pilih spin optimal ke pocket",             "AutoSpin")
Slider(panes[2], "Spin Strength", SpinStr, 0, 100, function(v) SpinStr=v end)

Sec(panes[3], "── GAME MISC ──")
Toggle(panes[3], "Anti AFK",     "Gerak kecil tiap 30 detik",                   "AntiAFK")
Toggle(panes[3], "Auto Rejoin",  "Rejoin otomatis jika kick/dc",                "AutoRejoin")
Toggle(panes[3], "Auto Join",    "Otomatis join match baru",                    "AutoJoin")
Toggle(panes[3], "Inf Turn Time","Freeze timer giliran kamu",                   "InfTurn")
Toggle(panes[3], "Anti Foul",    "Cegah scratch / cue off table",               "AntiFoul")
Toggle(panes[3], "Foul Rescue",  "Pindahin bola foul ke tengah aman",           "FoulRescue")

Sec(panes[4], "── SESSION STATS ──")
StatGrid(panes[4], {
    {"Wins",         "wins"},
    {"Balls Potted", "balls"},
    {"Streak",       "streak"},
    {"Win Rate",     "wr"},
})
local statNote = Instance.new("TextLabel")
statNote.Size               = UDim2.new(1,0,0,30)
statNote.BackgroundTransparency = 1
statNote.Text               = "Stats update tiap Auto Win aktif"
statNote.TextColor3         = Color3.fromRGB(60,40,90)
statNote.Font               = Enum.Font.Gotham; statNote.TextSize = 10
statNote.TextXAlignment     = Enum.TextXAlignment.Center
statNote.Parent             = panes[4]

-- ============================================================
--  WINDOW CONTROLS
-- ============================================================
local minimized = false
BMIN.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _, p in ipairs(panes) do
        if minimized then p.Visible = false end
    end
    TABBAR.Visible = not minimized
    TweenService:Create(WIN, TweenInfo.new(0.18), {
        Size = minimized and UDim2.new(0,320,0,46) or UDim2.new(0,320,0,500)
    }):Play()
    BMIN.Text = minimized and "^" or "-"
    if not minimized then SetTab(activeTab) end
end)
BCLS.MouseButton1Click:Connect(function() WIN.Visible = false end)

-- ============================================================
--  TOAST
-- ============================================================
local toast = Instance.new("Frame")
toast.Size             = UDim2.new(0,280,0,40)
toast.Position         = UDim2.new(0.5,-140,0,12)
toast.BackgroundColor3 = Color3.fromRGB(14,0,30)
toast.BorderSizePixel  = 0; toast.ZIndex = 200; toast.Parent = gui
Corner(10,toast); Stroke(Color3.fromRGB(100,0,200),1,toast)

local toastIcon = Instance.new("TextLabel")
toastIcon.Size = UDim2.new(0,30,1,0); toastIcon.BackgroundTransparency = 1
toastIcon.Text = "8"; toastIcon.TextColor3 = Color3.fromRGB(180,80,255)
toastIcon.Font = Enum.Font.GothamBold; toastIcon.TextSize = 18
toastIcon.ZIndex = 201; toastIcon.Parent = toast

local toastTxt = Instance.new("TextLabel")
toastTxt.Size = UDim2.new(1,-36,1,0); toastTxt.Position = UDim2.new(0,32,0,0)
toastTxt.BackgroundTransparency = 1
toastTxt.Text = "VIN-X v4.0 Loaded  |  Tap 8-ball to open"
toastTxt.TextColor3 = Color3.fromRGB(200,160,255)
toastTxt.Font = Enum.Font.GothamBold; toastTxt.TextSize = 11
toastTxt.TextXAlignment = Enum.TextXAlignment.Left
toastTxt.ZIndex = 201; toastTxt.Parent = toast

task.delay(3.5, function()
    TweenService:Create(toast, TweenInfo.new(0.5), {
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5,-140,0,-50),
    }):Play()
    for _, v in ipairs(toast:GetChildren()) do
        if v:IsA("TextLabel") then
            TweenService:Create(v, TweenInfo.new(0.5), {TextTransparency=1}):Play()
        end
    end
    task.delay(0.6, function() toast:Destroy() end)
end)

-- ============================================================
--  LOGIC LOOPS
--  All throttled — no more frame-drain lag
-- ============================================================

-- Auto Aim (RenderStepped, light)
RunService.RenderStepped:Connect(function()
    if not S.AutoAim then return end
    if not Throttle("autoaim", 0.05) then return end
    local cb = GetCueBall(); if not cb then return end
    local h = NearestHole(cb.Position); if not h then return end
    cam.CFrame = CFrame.lookAt(cam.CFrame.Position, h.Position)
end)

-- Silent Aim
RunService.RenderStepped:Connect(function()
    if not S.SilentAim then return end
    if not Throttle("silentaim", 0.05) then return end
    local cb = GetCueBall(); if not cb then return end
    local h = NearestHole(cb.Position); if not h then return end
    local flat = Vector3.new(h.Position.X, cb.Position.Y, h.Position.Z)
    cam.CFrame = CFrame.new(cam.CFrame.Position, flat)
end)

-- Auto Win — throttled to 0.08s, caches balls
RunService.Heartbeat:Connect(function()
    if not S.AutoWin then return end
    if not Throttle("autowin", 0.08) then return end
    local changed = false
    for _, ball in ipairs(GetAllBalls()) do
        local h = NearestHole(ball.Position)
        if h and (ball.Position-h.Position).Magnitude > 1.5 then
            PushBall(ball, h.Position)
            sessBalls = sessBalls + 1; changed = true
        end
    end
    if changed then
        if statLbls["balls"] then statLbls["balls"].Text = tostring(sessBalls) end
    end
end)

-- Ball TP — 0.1s throttle
RunService.Heartbeat:Connect(function()
    if not S.BallTP then return end
    if not Throttle("balltp", 0.1) then return end
    for _, ball in ipairs(GetAllBalls()) do
        local h = NearestHole(ball.Position)
        if h then PushBall(ball, h.Position) end
    end
end)

-- Pocket Snap — fires when cue ball is > snapRange from every pocket
-- range: 10 studs; pulls slowly, not instant — feels legit
local SNAP_RANGE = 10
RunService.Heartbeat:Connect(function()
    if not S.PocketSnap then return end
    if not Throttle("pocketsnap", 0.12) then return end
    local balls = GetAllBalls()
    local holes = GetHoles()
    if #holes == 0 then return end
    for _, ball in ipairs(balls) do
        local inRange = false
        for _, h in ipairs(holes) do
            if (ball.Position-h.Position).Magnitude < SNAP_RANGE then
                inRange = true; break
            end
        end
        if not inRange then
            local h = NearestHole(ball.Position)
            if h then PushBall(ball, h.Position) end
        end
    end
end)

-- Max Power
RunService.Heartbeat:Connect(function()
    if not S.MaxPower then return end
    if not Throttle("maxpower", 0.1) then return end
    local cb = GetCueBall(); if not cb then return end
    local lv = cb:FindFirstChildOfClass("LinearVelocity")
    if lv then lv.MaxForce = 1e7 end
end)

-- Snake (5-rail, colour-coded, pooled parts)
-- Part pool to avoid Instance.new spam every frame
local snakePool = {}
local snakeActive = {}
local SNAKE_MAX = 5
local snakeCols = {
    Color3.fromRGB(80,120,255),
    Color3.fromRGB(80,255,160),
    Color3.fromRGB(255,200,80),
    Color3.fromRGB(255,100,80),
    Color3.fromRGB(220,80,255),
}

local function GetPoolPart()
    if #snakePool > 0 then
        local p = table.remove(snakePool); p.Transparency = 0.3; return p
    end
    local p = Instance.new("Part")
    p.Anchored=true; p.CanCollide=false; p.CastShadow=false
    p.Material=Enum.Material.Neon; p.Parent=Workspace
    return p
end

local function ReturnPool(parts)
    for _, p in ipairs(parts) do
        p.Transparency = 1   -- hide instead of destroy
        snakePool[#snakePool+1] = p
    end
end

RunService.RenderStepped:Connect(function()
    ReturnPool(snakeActive); snakeActive = {}
    if not S.Snake then return end
    local cb = GetCueBall(); if not cb then return end
    local raw = mouse.Hit.Position - cb.Position
    local dir = Vector3.new(raw.X,0,raw.Z)
    if dir.Magnitude < 0.01 then return end
    dir = dir.Unit; local pos = cb.Position

    for i = 1, SNAKE_MAX do
        local ray = Ray.new(pos, dir*55)
        local hit, hitPos, normal = Workspace:FindPartOnRayWithIgnoreList(
            ray, {lp.Character or Instance.new("Model"), cb})
        local endP = hitPos or (pos+dir*55)
        local d = (endP-pos).Magnitude
        if d > 0.1 then
            local p = GetPoolPart()
            p.Size   = Vector3.new(0.07,0.07,d)
            p.CFrame = CFrame.lookAt(pos,endP)*CFrame.new(0,0,-d/2)
            p.Color  = snakeCols[i]
            snakeActive[#snakeActive+1] = p
        end
        if not hit then break end
        dir = dir - 2*dir:Dot(normal)*normal
        pos = endP + dir*0.05
    end
end)

-- Ghost Ball (pooled, single part)
local ghost = nil
RunService.RenderStepped:Connect(function()
    if not S.GhostBall then
        if ghost then ghost.Transparency=1 end; return
    end
    local cb = GetCueBall(); if not cb then return end
    if not ghost then
        ghost = Instance.new("Part")
        ghost.Anchored=true; ghost.CanCollide=false; ghost.CastShadow=false
        ghost.Shape=Enum.PartType.Ball; ghost.Material=Enum.Material.Neon
        ghost.Color=Color3.new(1,1,1); ghost.Size=cb.Size; ghost.Parent=Workspace
    end
    local raw = mouse.Hit.Position - cb.Position
    local dir = Vector3.new(raw.X,0,raw.Z)
    if dir.Magnitude < 0.01 then return end
    dir = dir.Unit
    local ray = Ray.new(cb.Position, dir*80)
    local _, hitPos = Workspace:FindPartOnRayWithIgnoreList(
        ray, {lp.Character or Instance.new("Model"), cb, ghost})
    ghost.CFrame = CFrame.new(hitPos or cb.Position+dir*80)
    ghost.Transparency = 0.4
end)

-- Pocket ESP (SelectionBox pool)
local pESPPool, pESPActive = {}, {}
RunService.RenderStepped:Connect(function()
    for _, b in ipairs(pESPActive) do b.Adornee = nil end
    pESPActive = {}
    if not S.PocketESP then return end
    if not Throttle("pesp", 0.15) then return end
    local holes = GetHoles()
    for idx, h in ipairs(holes) do
        local sb = pESPPool[idx]
        if not sb then
            sb = Instance.new("SelectionBox")
            sb.Color3 = Color3.fromRGB(0,200,255)
            sb.LineThickness = 0.04
            sb.SurfaceTransparency = 0.8
            sb.SurfaceColor3 = Color3.fromRGB(0,200,255)
            sb.Parent = Workspace
            pESPPool[idx] = sb
        end
        sb.Adornee = h
        pESPActive[#pESPActive+1] = sb
    end
end)

-- Ball ESP (BillboardGui pool)
local bESPPool, bESPActive = {}, {}
RunService.RenderStepped:Connect(function()
    for _, bg in ipairs(bESPActive) do bg.Adornee = nil end
    bESPActive = {}
    if not S.BallESP then return end
    if not Throttle("besp", 0.1) then return end
    local balls = GetAllBalls()
    for idx, ball in ipairs(balls) do
        local bg = bESPPool[idx]
        if not bg then
            bg = Instance.new("BillboardGui")
            bg.Size = UDim2.new(0,30,0,20); bg.StudsOffset = Vector3.new(0,2,0)
            bg.AlwaysOnTop = true; bg.Parent = Workspace
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1,0,1,0); lbl.BackgroundTransparency = 1
            lbl.TextColor3 = Color3.fromRGB(255,220,100)
            lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 12; lbl.Parent = bg
            bESPPool[idx] = bg
        end
        bg.Adornee = ball
        local lbl = bg:FindFirstChildOfClass("TextLabel")
        if lbl then lbl.Text = ball.Name end
        bESPActive[#bESPActive+1] = bg
    end
end)

-- Auto Spin
RunService.Heartbeat:Connect(function()
    if not S.AutoSpin then return end
    if not Throttle("autospin", 0.1) then return end
    local cb = GetCueBall(); if not cb then return end
    local h = NearestHole(cb.Position); if not h then return end
    local av = cb:FindFirstChildOfClass("AngularVelocity")
    if not av then
        av = Instance.new("AngularVelocity")
        av.MaxTorque = Vector3.new(1e4,1e4,1e4); av.Parent = cb
    end
    local d = (h.Position-cb.Position).Unit
    av.AngularVelocity = Vector3.new(d.Z,0,-d.X)*(SpinStr/10)
end)

-- Anti AFK
local afkT = 0
RunService.Heartbeat:Connect(function(dt)
    if not S.AntiAFK then return end
    afkT = afkT + dt
    if afkT > 30 then
        afkT = 0
        local c = Workspace:FindFirstChildOfClass("Camera")
        if c then c.CFrame = c.CFrame * CFrame.Angles(0,0.001,0) end
    end
end)

-- Inf Turn
RunService.Heartbeat:Connect(function()
    if not S.InfTurn then return end
    if not Throttle("infturn", 0.5) then return end
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("NumberValue") and v.Name:lower():find("time") then
            if v.Value > 0 and v.Value < 60 then v.Value = 59 end
        end
    end
end)

-- Anti Foul — cue ball too close to hole → push back to centre
RunService.Heartbeat:Connect(function()
    if not S.AntiFoul then return end
    if not Throttle("antifoul", 0.1) then return end
    local cb = GetCueBall(); if not cb then return end
    for _, h in ipairs(GetHoles()) do
        if (cb.Position-h.Position).Magnitude < 1.2 then
            cb.CFrame = CFrame.new(0, cb.Position.Y, 0)
            local bv = cb:FindFirstChildOfClass("BodyVelocity")
            if bv then bv.Velocity = Vector3.zero end
        end
    end
end)

-- Foul Rescue — any non-cue ball that fouled (fell off or in pocket)
-- rescues it to centre table area
local TABLE_CENTRE = Vector3.new(0, 1.5, 0)
RunService.Heartbeat:Connect(function()
    if not S.FoulRescue then return end
    if not Throttle("foulrescue", 0.5) then return end
    local holes = GetHoles()
    for _, ball in ipairs(GetAllBalls()) do
        for _, h in ipairs(holes) do
            if (ball.Position-h.Position).Magnitude < 1.0 then
                -- scatter slightly so they don't stack
                local offset = Vector3.new(
                    math.random(-3,3), 0, math.random(-3,3))
                PushBall(ball, TABLE_CENTRE + offset)
            end
        end
        -- also catch balls that fell below the table
        if ball.Position.Y < -5 then
            PushBall(ball, TABLE_CENTRE)
        end
    end
end)

-- Auto Rejoin — watches for lp leaving, re-teleports
Players.LocalPlayer.OnTeleport:Connect(function(state)
    if state == Enum.TeleportState.Failed and S.AutoRejoin then
        task.wait(2)
        pcall(function()
            TeleportService:Teleport(game.PlaceId, lp)
        end)
    end
end)

game:GetService("Players").PlayerRemoving:Connect(function(p)
    if p == lp and S.AutoRejoin then
        task.wait(1)
        pcall(function()
            TeleportService:Teleport(game.PlaceId, lp)
        end)
    end
end)

-- Auto Join — scan for join/play buttons every 8s
local autoJoinT = 0
RunService.Heartbeat:Connect(function(dt)
    if not S.AutoJoin then return end
    autoJoinT = autoJoinT + dt
    if autoJoinT >= 8 then
        autoJoinT = 0
        task.spawn(TryAutoJoin)
    end
end)

-- ============================================================
--  PRINT FOOTER
-- ============================================================
print("[VIN-X v4.0] >> Tap ikon 8 di kiri layar untuk buka menu")
print("[VIN-X v4.0] >> Anonymous Group | discord.gg/NBbTgaeyds")
-- //============================================================
-- //   Machined by Anonymous Group — discord.gg/NBbTgaeyds
-- //============================================================
