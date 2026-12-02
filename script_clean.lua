-- //============================================================
-- //   CRAZY 8 BALL VIN-X  v4.1  — HOTFIX BUILD
-- //   Machined by Anonymous Group
-- //   discord.gg/NBbTgaeyds
-- //============================================================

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

print("╔══════════════════════════════════════════╗")
print("║  🎱  CRAZY 8 BALL — VIN-X  v4.1 HOTFIX  ║")
print("║  Machined by Anonymous Group              ║")
print("║  discord.gg/NBbTgaeyds                    ║")
print("╚══════════════════════════════════════════╝")

-- ============================================================
--  STATE
-- ============================================================
local S = {
    AutoWin    = false, AutoAim    = false, SilentAim  = false,
    BallTP     = false, MaxPower   = false, Snake      = false,
    GhostBall  = false, PocketESP  = false, BallESP    = false,
    AutoSpin   = false, AntiAFK    = false, AutoRejoin = false,
    InfTurn    = false, AntiFoul   = false, PocketSnap = false,
    AutoJoin   = false, FoulRescue = false,
}

local ShotForce = 75
local SpinStr   = 50
local sessBalls = 0
local sessWins  = 0
local statLbls  = {}

-- ============================================================
--  THROTTLE
-- ============================================================
local _cd = {}
local function Throttle(key, interval)
    local now = tick()
    if (now - (_cd[key] or 0)) >= interval then
        _cd[key] = now; return true
    end
    return false
end

-- ============================================================
--  SMART PART SCANNER
--  Scans ALL BasePart in Workspace, classifies by size/shape
--  No name dependency — works on any 8-ball game naming
-- ============================================================
local _scanCache = {balls={}, holes={}, t=0}

local function ScanTable()
    if tick() - _scanCache.t < 2 then
        return _scanCache.balls, _scanCache.holes
    end

    local balls = {}
    local holes = {}

    -- Debug dump — first run prints what it finds
    local debugRun = (_scanCache.t == 0)

    for _, v in ipairs(Workspace:GetDescendants()) do
        if not v:IsA("BasePart") then continue end
        local n   = v.Name:lower()
        local sz  = v.Size
        local vol = sz.X * sz.Y * sz.Z

        -- HOLE / POCKET detection:
        -- small flat cylinder OR named pocket/hole/corner/side
        local isHole = false
        if n:find("hole") or n:find("pocket") or n:find("corner")
           or n:find("side") or n:find("cup") or n:find("slot") then
            isHole = true
        elseif v.Shape == Enum.PartType.Cylinder and vol < 2 and sz.Y < 0.5 then
            isHole = true
        elseif vol < 0.5 and v.Position.Y < 2 and not v.CanCollide then
            -- tiny invisible sensor at table level
            isHole = true
        end

        -- BALL detection:
        -- sphere shape, small volume, on/near table
        local isBall = false
        if not isHole then
            if n:find("ball") and not n:find("cue") then
                isBall = true
            elseif v.Shape == Enum.PartType.Ball
                   and vol > 0.05 and vol < 5
                   and v.Position.Y > 0 then
                isBall = true
            end
        end

        if isBall  then balls[#balls+1] = v end
        if isHole  then holes[#holes+1] = v end
    end

    if debugRun then
        print("[VIN-X] Scan: "..#balls.." bola, "..#holes.." pocket")
        for i,b in ipairs(balls) do
            print("  BALL["..i.."] = "..b.Name.." vol="..
                  string.format("%.2f", b.Size.X*b.Size.Y*b.Size.Z))
        end
        for i,h in ipairs(holes) do
            print("  HOLE["..i.."] = "..h.Name)
        end
    end

    _scanCache.balls = balls
    _scanCache.holes = holes
    _scanCache.t     = tick()
    return balls, holes
end

local function GetAllBalls()
    local b, _ = ScanTable(); return b
end
local function GetHoles()
    local _, h = ScanTable(); return h
end

local function GetCueBall()
    for _, v in ipairs(Workspace:GetDescendants()) do
        local n = v.Name:lower()
        if (n=="cueball" or n=="cue ball" or n=="whiteball"
            or n=="ball0" or n=="white" or n:find("cue"))
           and v:IsA("BasePart") then
            return v
        end
    end
    -- fallback: lightest-coloured sphere
    local best, bestBright = nil, -1
    for _, v in ipairs(GetAllBalls()) do
        local c = v.Color
        local bright = c.R + c.G + c.B
        if bright > bestBright then bestBright = bright; best = v end
    end
    return best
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

-- ============================================================
--  PUSH BALL — tries BodyPosition first, falls back to CFrame
--  Uses task.spawn so it never yields the calling loop
-- ============================================================
local function PushBall(ball, target)
    if not ball or not ball.Parent then return end
    task.spawn(function()
        -- Method 1: BodyPosition (physics-based, smoother)
        local ok1 = pcall(function()
            local bp = ball:FindFirstChildOfClass("BodyPosition")
            if not bp then
                bp = Instance.new("BodyPosition")
                bp.MaxForce = Vector3.new(1e6,1e6,1e6)
                bp.P = 3e4; bp.D = 500
                bp.Parent = ball
            end
            bp.Position = target
        end)
        -- Method 2: direct CFrame if BodyPosition fails or ball too far
        if not ok1 or (ball.Position - target).Magnitude > 8 then
            pcall(function()
                ball.CFrame = CFrame.new(target)
            end)
        end
    end)
end

-- ============================================================
--  AUTO JOIN
-- ============================================================
local function TryAutoJoin()
    local function Scan(root)
        if not root then return false end
        for _, v in ipairs(root:GetDescendants()) do
            if v:IsA("TextButton") or v:IsA("ImageButton") then
                local t  = v.Name:lower()
                local tx = (v:IsA("TextButton") and v.Text:lower()) or ""
                if t:find("play") or t:find("join") or t:find("queue")
                   or tx:find("play") or tx:find("join") or tx:find("queue") then
                    pcall(function() v.MouseButton1Click:Fire() end)
                    return true
                end
            end
        end
        return false
    end
    if Scan(lp:FindFirstChild("PlayerGui")) then return end
    if Scan(CoreGui) then return end
    pcall(function() TeleportService:Teleport(game.PlaceId, lp) end)
end

-- ============================================================
--  UI HELPERS
-- ============================================================
local function Corner(r,p)
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r); c.Parent=p
end
local function Stroke(col,t,p)
    local s=Instance.new("UIStroke"); s.Color=col; s.Thickness=t; s.Parent=p
end
local function Shadow(p)
    local s=Instance.new("ImageLabel"); s.Name="Shadow"
    s.AnchorPoint=Vector2.new(0.5,0.5); s.BackgroundTransparency=1
    s.Position=UDim2.new(0.5,0,0.5,4); s.Size=UDim2.new(1,24,1,24)
    s.ZIndex=p.ZIndex-1; s.Image="rbxassetid://6014261993"
    s.ImageColor3=Color3.fromRGB(0,0,0); s.ImageTransparency=0.5
    s.SliceCenter=Rect.new(49,49,450,450); s.ScaleType=Enum.ScaleType.Slice
    s.Parent=p
end

-- ============================================================
--  GUI ROOT
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name="VinX_CB_v41"; gui.ResetOnSpawn=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset=true; gui.DisplayOrder=999

local ok=false
if not ok then pcall(function()
    if syn and syn.protect_gui then syn.protect_gui(gui) end
    gui.Parent=CoreGui; ok=true
end) end
if not ok then pcall(function() gui.Parent=gethui(); ok=true end) end
if not ok then gui.Parent=lp:WaitForChild("PlayerGui") end

-- ============================================================
--  FLOATING ICON — fixed touch drag (no sticky-flag bug)
-- ============================================================
local IconBtn = Instance.new("ImageButton")
IconBtn.Name="VinXIcon"; IconBtn.Size=UDim2.new(0,56,0,56)
IconBtn.Position=UDim2.new(0,16,0.5,-28)
IconBtn.BackgroundColor3=Color3.fromRGB(18,0,40)
IconBtn.BorderSizePixel=0; IconBtn.ZIndex=100; IconBtn.Image=""
IconBtn.Parent=gui; Corner(28,IconBtn); Stroke(Color3.fromRGB(140,0,255),2,IconBtn)
Shadow(IconBtn)

local glow=Instance.new("Frame")
glow.Size=UDim2.new(1,10,1,10); glow.Position=UDim2.new(0,-5,0,-5)
glow.BackgroundColor3=Color3.fromRGB(120,0,220); glow.BackgroundTransparency=0.7
glow.BorderSizePixel=0; glow.ZIndex=99; glow.Parent=IconBtn; Corner(32,glow)

TweenService:Create(glow,TweenInfo.new(1.1,Enum.EasingStyle.Sine,
    Enum.EasingDirection.InOut,-1,true),{
    BackgroundTransparency=0.95,
    Size=UDim2.new(1,18,1,18), Position=UDim2.new(0,-9,0,-9)
}):Play()

local iconLbl=Instance.new("TextLabel")
iconLbl.Size=UDim2.new(1,0,1,0); iconLbl.BackgroundTransparency=1
iconLbl.Text="8"; iconLbl.TextColor3=Color3.fromRGB(255,255,255)
iconLbl.Font=Enum.Font.GothamBold; iconLbl.TextSize=26
iconLbl.TextXAlignment=Enum.TextXAlignment.Center
iconLbl.ZIndex=101; iconLbl.Parent=IconBtn

-- DRAG: separate drag vs tap detection by move distance
local iconDS, iconSP, iconMoved = nil, nil, false
IconBtn.InputBegan:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.MouseButton1
       or inp.UserInputType==Enum.UserInputType.Touch then
        iconDS=inp.Position; iconSP=IconBtn.Position; iconMoved=false
    end
end)
UserInputService.InputChanged:Connect(function(inp)
    if not iconDS then return end
    if inp.UserInputType==Enum.UserInputType.MouseMovement
       or inp.UserInputType==Enum.UserInputType.Touch then
        local d=inp.Position-iconDS
        if d.Magnitude>8 then
            iconMoved=true
            local vp=cam.ViewportSize
            local nx=math.clamp(iconSP.X.Offset+d.X, 0, vp.X-56)
            local ny=math.clamp(iconSP.Y.Offset+d.Y, 0, vp.Y-56)
            IconBtn.Position=UDim2.new(0,nx,0,ny)
        end
    end
end)
UserInputService.InputEnded:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.MouseButton1
       or inp.UserInputType==Enum.UserInputType.Touch then
        iconDS=nil; iconSP=nil
    end
end)

-- ============================================================
--  MAIN WINDOW
-- ============================================================
local WIN=Instance.new("Frame")
WIN.Name="Main"; WIN.Size=UDim2.new(0,320,0,500)
WIN.Position=UDim2.new(0,80,0.5,-250)
WIN.BackgroundColor3=Color3.fromRGB(10,10,20)
WIN.BorderSizePixel=0; WIN.Active=true; WIN.Draggable=true
WIN.ClipsDescendants=true; WIN.Visible=false; WIN.ZIndex=50
WIN.Parent=gui; Corner(14,WIN); Stroke(Color3.fromRGB(90,0,180),1.5,WIN); Shadow(WIN)

IconBtn.InputEnded:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.MouseButton1
       or inp.UserInputType==Enum.UserInputType.Touch then
        if not iconMoved then
            WIN.Visible=not WIN.Visible
            TweenService:Create(WIN,TweenInfo.new(0.2,Enum.EasingStyle.Back,
                Enum.EasingDirection.Out),{
                Size=WIN.Visible and UDim2.new(0,320,0,500) or UDim2.new(0,320,0,0)
            }):Play()
            TweenService:Create(iconLbl,TweenInfo.new(0.25),{
                TextColor3=WIN.Visible
                    and Color3.fromRGB(180,100,255)
                    or  Color3.fromRGB(255,255,255)
            }):Play()
        end
    end
end)

-- ============================================================
--  HEADER
-- ============================================================
local HDR=Instance.new("Frame")
HDR.Size=UDim2.new(1,0,0,46); HDR.BackgroundColor3=Color3.fromRGB(14,0,30)
HDR.BorderSizePixel=0; HDR.Parent=WIN; Corner(14,HDR)

local grad=Instance.new("Frame")
grad.Size=UDim2.new(1,0,0,2); grad.Position=UDim2.new(0,0,1,-2)
grad.BackgroundColor3=Color3.fromRGB(100,0,220); grad.BorderSizePixel=0; grad.Parent=HDR

local iHdr=Instance.new("TextLabel")
iHdr.Size=UDim2.new(0,30,0,30); iHdr.Position=UDim2.new(0,6,0.5,-15)
iHdr.BackgroundColor3=Color3.fromRGB(100,0,200); iHdr.BorderSizePixel=0
iHdr.Text="8"; iHdr.TextColor3=Color3.new(1,1,1)
iHdr.Font=Enum.Font.GothamBold; iHdr.TextSize=16; iHdr.Parent=HDR; Corner(15,iHdr)

local TITL=Instance.new("TextLabel")
TITL.Size=UDim2.new(1,-90,0,24); TITL.Position=UDim2.new(0,38,0,5)
TITL.BackgroundTransparency=1; TITL.Text="CRAZY 8 BALL  *  VIN-X"
TITL.TextColor3=Color3.fromRGB(210,130,255); TITL.Font=Enum.Font.GothamBold
TITL.TextSize=12; TITL.TextXAlignment=Enum.TextXAlignment.Left; TITL.Parent=HDR

local SUBT=Instance.new("TextLabel")
SUBT.Size=UDim2.new(1,-90,0,14); SUBT.Position=UDim2.new(0,38,0,27)
SUBT.BackgroundTransparency=1; SUBT.Text="v4.1  |  Anonymous Group"
SUBT.TextColor3=Color3.fromRGB(80,40,120); SUBT.Font=Enum.Font.Gotham
SUBT.TextSize=9; SUBT.TextXAlignment=Enum.TextXAlignment.Left; SUBT.Parent=HDR

local function HBtn(txt,xOff,bg)
    local b=Instance.new("TextButton")
    b.Size=UDim2.new(0,24,0,24); b.Position=UDim2.new(1,xOff,0.5,-12)
    b.BackgroundColor3=bg; b.Text=txt; b.TextColor3=Color3.new(1,1,1)
    b.Font=Enum.Font.GothamBold; b.TextSize=11; b.BorderSizePixel=0; b.Parent=HDR
    Corner(5,b); return b
end
local BMIN=HBtn("-",-52,Color3.fromRGB(30,30,55))
local BCLS=HBtn("X",-24,Color3.fromRGB(100,18,18))

-- ============================================================
--  TAB BAR + SCROLLING PANES
--  ScrollingDirection.Y only — menu scroll up/down
--  Horizontal swipe switches TABS (mobile-friendly)
-- ============================================================
local TABBAR=Instance.new("Frame")
TABBAR.Size=UDim2.new(1,0,0,30); TABBAR.Position=UDim2.new(0,0,0,46)
TABBAR.BackgroundColor3=Color3.fromRGB(8,8,16)
TABBAR.BorderSizePixel=0; TABBAR.Parent=WIN

local TABNAMES={"Aim","Visual","Misc","Stats"}
local TABICONS={"[>]","[*]","[~]","[#]"}
local tabBtns={}; local panes={}

for i,name in ipairs(TABNAMES) do
    local b=Instance.new("TextButton")
    b.Size=UDim2.new(0.25,0,1,0); b.Position=UDim2.new(0.25*(i-1),0,0,0)
    b.BackgroundTransparency=1; b.Text=TABICONS[i].." "..name
    b.TextColor3=Color3.fromRGB(80,55,110); b.Font=Enum.Font.GothamBold
    b.TextSize=10; b.BorderSizePixel=0; b.Parent=TABBAR; tabBtns[i]=b

    local line=Instance.new("Frame"); line.Name="Line"
    line.Size=UDim2.new(0.8,0,0,2); line.Position=UDim2.new(0.1,0,1,-2)
    line.BackgroundColor3=Color3.fromRGB(120,0,220)
    line.BorderSizePixel=0; line.Visible=false; line.Parent=b; Corner(1,line)

    -- Scrolling pane — vertical only, elastic bounce, thick bar for mobile
    local p=Instance.new("ScrollingFrame")
    p.Size=UDim2.new(1,0,1,-76); p.Position=UDim2.new(0,0,0,76)
    p.BackgroundTransparency=1; p.BorderSizePixel=0
    p.ScrollBarThickness=5
    p.ScrollBarImageColor3=Color3.fromRGB(120,0,220)
    p.CanvasSize=UDim2.new(0,0,0,0)
    p.AutomaticCanvasSize=Enum.AutomaticSize.Y
    p.ScrollingDirection=Enum.ScrollingDirection.Y
    p.ElasticBehavior=Enum.ElasticBehavior.WhenScrollable
    p.Visible=false; p.Parent=WIN

    local ul=Instance.new("UIListLayout")
    ul.SortOrder=Enum.SortOrder.LayoutOrder; ul.Padding=UDim.new(0,5); ul.Parent=p
    local up=Instance.new("UIPadding")
    up.PaddingLeft=UDim.new(0,8); up.PaddingRight=UDim.new(0,8)
    up.PaddingTop=UDim.new(0,8); up.PaddingBottom=UDim.new(0,10)
    up.Parent=p; panes[i]=p
end

local activeTab=1
local function SetTab(i)
    activeTab=i
    for j,b in ipairs(tabBtns) do
        local on=(j==i)
        b.TextColor3=on and Color3.fromRGB(210,130,255) or Color3.fromRGB(80,55,110)
        b:FindFirstChild("Line").Visible=on
    end
    for j,p in ipairs(panes) do p.Visible=(j==i) end
end
for i,b in ipairs(tabBtns) do
    b.MouseButton1Click:Connect(function() SetTab(i) end)
end

-- Horizontal swipe on WIN body switches tabs
local swipeStart=nil
WIN.InputBegan:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.Touch then
        swipeStart=inp.Position
    end
end)
WIN.InputEnded:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.Touch and swipeStart then
        local dx=inp.Position.X - swipeStart.X
        local dy=math.abs(inp.Position.Y - swipeStart.Y)
        if math.abs(dx) > 50 and dy < 60 then
            -- horizontal swipe → switch tab
            local next=activeTab + (dx<0 and 1 or -1)
            next=math.clamp(next,1,#TABNAMES)
            SetTab(next)
        end
        swipeStart=nil
    end
end)

SetTab(1)

-- ============================================================
--  SECTION / TOGGLE / SLIDER builders
-- ============================================================
local function Sec(parent,txt)
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,0,0,18); l.BackgroundTransparency=1
    l.Text=txt; l.TextColor3=Color3.fromRGB(100,30,160)
    l.Font=Enum.Font.GothamBold; l.TextSize=9
    l.TextXAlignment=Enum.TextXAlignment.Left; l.Parent=parent
end

local function Toggle(parent,label,sub,key)
    local row=Instance.new("Frame")
    row.Size=UDim2.new(1,0,0,48); row.BackgroundColor3=Color3.fromRGB(14,14,26)
    row.BorderSizePixel=0; row.Parent=parent; Corner(9,row)
    Stroke(Color3.fromRGB(30,20,50),1,row)

    local nm=Instance.new("TextLabel")
    nm.Size=UDim2.new(1,-54,0,20); nm.Position=UDim2.new(0,10,0,6)
    nm.BackgroundTransparency=1; nm.Text=label
    nm.TextColor3=Color3.fromRGB(220,210,245); nm.Font=Enum.Font.GothamBold
    nm.TextSize=12; nm.TextXAlignment=Enum.TextXAlignment.Left; nm.Parent=row

    local sb=Instance.new("TextLabel")
    sb.Size=UDim2.new(1,-54,0,14); sb.Position=UDim2.new(0,10,0,28)
    sb.BackgroundTransparency=1; sb.Text=sub
    sb.TextColor3=Color3.fromRGB(70,50,100); sb.Font=Enum.Font.Gotham
    sb.TextSize=9; sb.TextXAlignment=Enum.TextXAlignment.Left; sb.Parent=row

    local pill=Instance.new("Frame")
    pill.Size=UDim2.new(0,42,0,24); pill.Position=UDim2.new(1,-50,0.5,-12)
    pill.BackgroundColor3=Color3.fromRGB(28,28,45); pill.BorderSizePixel=0
    pill.Parent=row; Corner(12,pill)

    local knob=Instance.new("Frame")
    knob.Size=UDim2.new(0,18,0,18); knob.Position=UDim2.new(0,3,0.5,-9)
    knob.BackgroundColor3=Color3.fromRGB(70,60,100)
    knob.BorderSizePixel=0; knob.Parent=pill; Corner(9,knob)

    local function Refresh()
        local on=S[key]
        TweenService:Create(pill,TweenInfo.new(0.14),{
            BackgroundColor3=on and Color3.fromRGB(120,0,210) or Color3.fromRGB(28,28,45)
        }):Play()
        TweenService:Create(knob,TweenInfo.new(0.14),{
            Position=on and UDim2.new(1,-21,0.5,-9) or UDim2.new(0,3,0.5,-9),
            BackgroundColor3=on and Color3.fromRGB(220,170,255) or Color3.fromRGB(70,60,100)
        }):Play()
        TweenService:Create(row,TweenInfo.new(0.14),{
            BackgroundColor3=on and Color3.fromRGB(20,10,38) or Color3.fromRGB(14,14,26)
        }):Play()
    end

    -- BIG tap area including pill — easier to hit on mobile
    local btn=Instance.new("TextButton")
    btn.Size=UDim2.new(1,0,1,0); btn.BackgroundTransparency=1
    btn.Text=""; btn.Parent=row
    btn.MouseButton1Click:Connect(function()
        S[key]=not S[key]; Refresh()
        print("[VIN-X] "..label.." >> "..(S[key] and "ON" or "OFF"))
    end)
    Refresh()
end

local function Slider(parent,label,initVal,minV,maxV,onChange)
    local row=Instance.new("Frame")
    row.Size=UDim2.new(1,0,0,56); row.BackgroundColor3=Color3.fromRGB(14,14,26)
    row.BorderSizePixel=0; row.Parent=parent; Corner(9,row)
    Stroke(Color3.fromRGB(30,20,50),1,row)

    local nm=Instance.new("TextLabel")
    nm.Size=UDim2.new(0.6,0,0,18); nm.Position=UDim2.new(0,10,0,8)
    nm.BackgroundTransparency=1; nm.Text=label
    nm.TextColor3=Color3.fromRGB(220,210,245); nm.Font=Enum.Font.GothamBold
    nm.TextSize=12; nm.TextXAlignment=Enum.TextXAlignment.Left; nm.Parent=row

    local vl=Instance.new("TextLabel")
    vl.Size=UDim2.new(0.35,0,0,18); vl.Position=UDim2.new(0.65,0,0,8)
    vl.BackgroundTransparency=1; vl.Text=tostring(initVal).."%"
    vl.TextColor3=Color3.fromRGB(180,100,255); vl.Font=Enum.Font.GothamBold
    vl.TextSize=12; vl.TextXAlignment=Enum.TextXAlignment.Right; vl.Parent=row

    local track=Instance.new("Frame")
    track.Size=UDim2.new(1,-20,0,8); track.Position=UDim2.new(0,10,0,38)
    track.BackgroundColor3=Color3.fromRGB(28,28,45)
    track.BorderSizePixel=0; track.Parent=row; Corner(4,track)

    local fill=Instance.new("Frame")
    fill.Size=UDim2.new((initVal-minV)/(maxV-minV),0,1,0)
    fill.BackgroundColor3=Color3.fromRGB(120,0,210)
    fill.BorderSizePixel=0; fill.Parent=track; Corner(4,fill)

    -- BIG thumb for fat finger
    local thumb=Instance.new("TextButton")
    thumb.Size=UDim2.new(0,24,0,24); thumb.AnchorPoint=Vector2.new(0.5,0.5)
    thumb.Position=UDim2.new((initVal-minV)/(maxV-minV),0,0.5,0)
    thumb.BackgroundColor3=Color3.fromRGB(200,140,255)
    thumb.Text=""; thumb.BorderSizePixel=0; thumb.Parent=track; Corner(12,thumb)

    local dragging=false
    thumb.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1
           or i.UserInputType==Enum.UserInputType.Touch then dragging=true end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1
           or i.UserInputType==Enum.UserInputType.Touch then dragging=false end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement
                        or i.UserInputType==Enum.UserInputType.Touch) then
            local rel=math.clamp(
                (i.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
            local val=math.floor(minV+rel*(maxV-minV))
            vl.Text=tostring(val).."%"; fill.Size=UDim2.new(rel,0,1,0)
            thumb.Position=UDim2.new(rel,0,0.5,0); onChange(val)
        end
    end)
end

local function StatGrid(parent,pairs_)
    local grid=Instance.new("Frame")
    grid.Size=UDim2.new(1,0,0,96); grid.BackgroundTransparency=1; grid.Parent=parent
    local gl=Instance.new("UIGridLayout")
    gl.CellSize=UDim2.new(0.5,-4,1,0); gl.CellPadding=UDim2.new(0,6,0,6); gl.Parent=grid
    for _,pr in ipairs(pairs_) do
        local card=Instance.new("Frame")
        card.BackgroundColor3=Color3.fromRGB(14,14,26)
        card.BorderSizePixel=0; card.Parent=grid; Corner(9,card)
        Stroke(Color3.fromRGB(40,0,80),1,card)
        local lbl=Instance.new("TextLabel")
        lbl.Size=UDim2.new(1,0,0,16); lbl.Position=UDim2.new(0,0,0,8)
        lbl.BackgroundTransparency=1; lbl.Text=pr[1]
        lbl.TextColor3=Color3.fromRGB(80,50,120); lbl.Font=Enum.Font.Gotham
        lbl.TextSize=9; lbl.TextXAlignment=Enum.TextXAlignment.Center; lbl.Parent=card
        local val=Instance.new("TextLabel")
        val.Size=UDim2.new(1,0,0,32); val.Position=UDim2.new(0,0,0,24)
        val.BackgroundTransparency=1; val.Text="0"
        val.TextColor3=Color3.fromRGB(200,120,255); val.Font=Enum.Font.GothamBold
        val.TextSize=24; val.TextXAlignment=Enum.TextXAlignment.Center; val.Parent=card
        statLbls[pr[2]]=val
    end
end

-- ============================================================
--  PANE CONTENT
-- ============================================================
Sec(panes[1],"── POOL CHEATS ──")
Toggle(panes[1],"Auto Win",      "Bot masukin semua bola ke pocket",          "AutoWin")
Toggle(panes[1],"Auto Aim",      "Lock aim ke pocket, kamu yang narik",       "AutoAim")
Toggle(panes[1],"Silent Aim",    "Aim ke pocket tanpa gerak kamera",          "SilentAim")
Toggle(panes[1],"Ball Teleport", "TP bola ke pocket terdekat",                "BallTP")
Toggle(panes[1],"Pocket Snap",   "Tarik bola ke pocket saat di luar jangkau","PocketSnap")
Sec(panes[1],"── SHOT POWER ──")
Slider(panes[1],"Shot Force",ShotForce,0,100,function(v) ShotForce=v end)
Toggle(panes[1],"Max Power Lock","Force max tiap tembakan",                   "MaxPower")

Sec(panes[2],"── TRAJECTORY ──")
Toggle(panes[2],"Snake Mode",  "Prediksi pantul 5 rail berwarna",             "Snake")
Toggle(panes[2],"Ghost Ball",  "Preview impact cueball",                      "GhostBall")
Toggle(panes[2],"Pocket ESP",  "Highlight semua pocket",                      "PocketESP")
Toggle(panes[2],"Ball ESP",    "Label nama di atas tiap bola",                "BallESP")
Sec(panes[2],"── SPIN ──")
Toggle(panes[2],"Auto Spin",   "AI pilih spin optimal ke pocket",             "AutoSpin")
Slider(panes[2],"Spin Strength",SpinStr,0,100,function(v) SpinStr=v end)

Sec(panes[3],"── GAME MISC ──")
Toggle(panes[3],"Anti AFK",    "Gerak kecil tiap 30 detik",                   "AntiAFK")
Toggle(panes[3],"Auto Rejoin", "Rejoin otomatis jika kick/dc",                "AutoRejoin")
Toggle(panes[3],"Auto Join",   "Otomatis join match baru",                    "AutoJoin")
Toggle(panes[3],"Inf Turn",    "Freeze timer giliran kamu",                   "InfTurn")
Toggle(panes[3],"Anti Foul",   "Cegah scratch / cue off table",               "AntiFoul")
Toggle(panes[3],"Foul Rescue", "Pindahin bola foul ke tengah meja",           "FoulRescue")

Sec(panes[4],"── SESSION STATS ──")
StatGrid(panes[4],{
    {"Wins","wins"},{"Balls Potted","balls"},{"Streak","streak"},{"Win Rate","wr"}
})
local sn=Instance.new("TextLabel")
sn.Size=UDim2.new(1,0,0,30); sn.BackgroundTransparency=1
sn.Text="Stats update tiap Auto Win aktif"
sn.TextColor3=Color3.fromRGB(60,40,90); sn.Font=Enum.Font.Gotham; sn.TextSize=10
sn.TextXAlignment=Enum.TextXAlignment.Center; sn.Parent=panes[4]

-- DEBUG button di Stats pane — cetak nama semua part yang ditemukan
local dbgBtn=Instance.new("TextButton")
dbgBtn.Size=UDim2.new(1,0,0,36); dbgBtn.BackgroundColor3=Color3.fromRGB(20,0,45)
dbgBtn.Text="🔍 Debug Scan (cek output)"; dbgBtn.TextColor3=Color3.fromRGB(180,100,255)
dbgBtn.Font=Enum.Font.GothamBold; dbgBtn.TextSize=11; dbgBtn.BorderSizePixel=0
dbgBtn.Parent=panes[4]; Corner(8,dbgBtn); Stroke(Color3.fromRGB(80,0,150),1,dbgBtn)
dbgBtn.MouseButton1Click:Connect(function()
    _scanCache.t=0  -- force rescan
    ScanTable()
    print("[VIN-X DEBUG] Scan selesai — cek output di console executor kamu")
end)

-- ============================================================
--  WINDOW CONTROLS
-- ============================================================
local minimized=false
BMIN.MouseButton1Click:Connect(function()
    minimized=not minimized
    for _,p in ipairs(panes) do if minimized then p.Visible=false end end
    TABBAR.Visible=not minimized
    TweenService:Create(WIN,TweenInfo.new(0.18),{
        Size=minimized and UDim2.new(0,320,0,46) or UDim2.new(0,320,0,500)
    }):Play()
    BMIN.Text=minimized and "^" or "-"
    if not minimized then SetTab(activeTab) end
end)
BCLS.MouseButton1Click:Connect(function() WIN.Visible=false end)

-- ============================================================
--  TOAST
-- ============================================================
local toast=Instance.new("Frame")
toast.Size=UDim2.new(0,290,0,42); toast.Position=UDim2.new(0.5,-145,0,12)
toast.BackgroundColor3=Color3.fromRGB(14,0,30)
toast.BorderSizePixel=0; toast.ZIndex=200; toast.Parent=gui
Corner(10,toast); Stroke(Color3.fromRGB(100,0,200),1,toast)

local ti=Instance.new("TextLabel")
ti.Size=UDim2.new(0,30,1,0); ti.BackgroundTransparency=1
ti.Text="8"; ti.TextColor3=Color3.fromRGB(180,80,255)
ti.Font=Enum.Font.GothamBold; ti.TextSize=18; ti.ZIndex=201; ti.Parent=toast

local tt=Instance.new("TextLabel")
tt.Size=UDim2.new(1,-36,1,0); tt.Position=UDim2.new(0,32,0,0)
tt.BackgroundTransparency=1; tt.Text="VIN-X v4.1 | Tap 8 buka menu | Swipe ganti tab"
tt.TextColor3=Color3.fromRGB(200,160,255); tt.Font=Enum.Font.GothamBold; tt.TextSize=10
tt.TextXAlignment=Enum.TextXAlignment.Left; tt.ZIndex=201; tt.Parent=toast

task.delay(4,function()
    TweenService:Create(toast,TweenInfo.new(0.5),{
        BackgroundTransparency=1, Position=UDim2.new(0.5,-145,0,-55)
    }):Play()
    for _,v in ipairs(toast:GetChildren()) do
        if v:IsA("TextLabel") then
            TweenService:Create(v,TweenInfo.new(0.5),{TextTransparency=1}):Play()
        end
    end
    task.delay(0.6,function() toast:Destroy() end)
end)

-- ============================================================
--  LOGIC LOOPS — throttled, smart scan
-- ============================================================

RunService.RenderStepped:Connect(function()
    if not S.AutoAim then return end
    if not Throttle("autoaim",0.05) then return end
    local cb=GetCueBall(); if not cb then return end
    local h=NearestHole(cb.Position); if not h then return end
    cam.CFrame=CFrame.lookAt(cam.CFrame.Position,h.Position)
end)

RunService.RenderStepped:Connect(function()
    if not S.SilentAim then return end
    if not Throttle("silentaim",0.05) then return end
    local cb=GetCueBall(); if not cb then return end
    local h=NearestHole(cb.Position); if not h then return end
    local flat=Vector3.new(h.Position.X,cb.Position.Y,h.Position.Z)
    cam.CFrame=CFrame.new(cam.CFrame.Position,flat)
end)

RunService.Heartbeat:Connect(function()
    if not S.AutoWin then return end
    if not Throttle("autowin",0.08) then return end
    local changed=false
    for _,ball in ipairs(GetAllBalls()) do
        local h=NearestHole(ball.Position)
        if h and (ball.Position-h.Position).Magnitude>1.2 then
            PushBall(ball,h.Position); sessBalls=sessBalls+1; changed=true
        end
    end
    if changed and statLbls["balls"] then
        statLbls["balls"].Text=tostring(sessBalls)
    end
end)

RunService.Heartbeat:Connect(function()
    if not S.BallTP then return end
    if not Throttle("balltp",0.1) then return end
    for _,ball in ipairs(GetAllBalls()) do
        local h=NearestHole(ball.Position)
        if h then PushBall(ball,h.Position) end
    end
end)

RunService.Heartbeat:Connect(function()
    if not S.PocketSnap then return end
    if not Throttle("pocketsnap",0.12) then return end
    local holes=GetHoles()
    if #holes==0 then return end
    for _,ball in ipairs(GetAllBalls()) do
        local inRange=false
        for _,h in ipairs(holes) do
            if (ball.Position-h.Position).Magnitude<12 then inRange=true; break end
        end
        if not inRange then
            local h=NearestHole(ball.Position)
            if h then PushBall(ball,h.Position) end
        end
    end
end)

RunService.Heartbeat:Connect(function()
    if not S.MaxPower then return end
    if not Throttle("maxpower",0.1) then return end
    local cb=GetCueBall(); if not cb then return end
    local lv=cb:FindFirstChildOfClass("LinearVelocity")
    if lv then lv.MaxForce=1e7 end
end)

-- Snake (part pool)
local snakePool,snakeActive={},{}
local snakeCols={
    Color3.fromRGB(80,120,255), Color3.fromRGB(80,255,160),
    Color3.fromRGB(255,200,80), Color3.fromRGB(255,100,80),
    Color3.fromRGB(220,80,255),
}
local function GetPoolPart()
    if #snakePool>0 then
        local p=table.remove(snakePool); p.Transparency=0.3; return p
    end
    local p=Instance.new("Part")
    p.Anchored=true; p.CanCollide=false; p.CastShadow=false
    p.Material=Enum.Material.Neon; p.Parent=Workspace; return p
end
RunService.RenderStepped:Connect(function()
    for _,p in ipairs(snakeActive) do p.Transparency=1; snakePool[#snakePool+1]=p end
    snakeActive={}
    if not S.Snake then return end
    local cb=GetCueBall(); if not cb then return end
    local raw=mouse.Hit.Position-cb.Position
    local dir=Vector3.new(raw.X,0,raw.Z)
    if dir.Magnitude<0.01 then return end
    dir=dir.Unit; local pos=cb.Position
    for i=1,5 do
        local ray=Ray.new(pos,dir*55)
        local hit,hitPos,normal=Workspace:FindPartOnRayWithIgnoreList(
            ray,{lp.Character or Instance.new("Model"),cb})
        local endP=hitPos or (pos+dir*55)
        local d=(endP-pos).Magnitude
        if d>0.1 then
            local p=GetPoolPart()
            p.Size=Vector3.new(0.07,0.07,d)
            p.CFrame=CFrame.lookAt(pos,endP)*CFrame.new(0,0,-d/2)
            p.Color=snakeCols[i]; snakeActive[#snakeActive+1]=p
        end
        if not hit then break end
        dir=dir-2*dir:Dot(normal)*normal; pos=endP+dir*0.05
    end
end)

local ghost=nil
RunService.RenderStepped:Connect(function()
    if not S.GhostBall then if ghost then ghost.Transparency=1 end; return end
    local cb=GetCueBall(); if not cb then return end
    if not ghost then
        ghost=Instance.new("Part"); ghost.Anchored=true; ghost.CanCollide=false
        ghost.CastShadow=false; ghost.Shape=Enum.PartType.Ball
        ghost.Material=Enum.Material.Neon; ghost.Color=Color3.new(1,1,1)
        ghost.Size=cb.Size; ghost.Parent=Workspace
    end
    local raw=mouse.Hit.Position-cb.Position
    local dir=Vector3.new(raw.X,0,raw.Z)
    if dir.Magnitude<0.01 then return end; dir=dir.Unit
    local ray=Ray.new(cb.Position,dir*80)
    local _,hitPos=Workspace:FindPartOnRayWithIgnoreList(
        ray,{lp.Character or Instance.new("Model"),cb,ghost})
    ghost.CFrame=CFrame.new(hitPos or cb.Position+dir*80); ghost.Transparency=0.4
end)

local pESPPool,pESPActive={},{}
RunService.RenderStepped:Connect(function()
    for _,b in ipairs(pESPActive) do b.Adornee=nil end; pESPActive={}
    if not S.PocketESP then return end
    if not Throttle("pesp",0.2) then return end
    for idx,h in ipairs(GetHoles()) do
        local sb=pESPPool[idx]
        if not sb then
            sb=Instance.new("SelectionBox"); sb.Color3=Color3.fromRGB(0,200,255)
            sb.LineThickness=0.04; sb.SurfaceTransparency=0.8
            sb.SurfaceColor3=Color3.fromRGB(0,200,255); sb.Parent=Workspace
            pESPPool[idx]=sb
        end
        sb.Adornee=h; pESPActive[#pESPActive+1]=sb
    end
end)

local bESPPool,bESPActive={},{}
RunService.RenderStepped:Connect(function()
    for _,bg in ipairs(bESPActive) do bg.Adornee=nil end; bESPActive={}
    if not S.BallESP then return end
    if not Throttle("besp",0.12) then return end
    for idx,ball in ipairs(GetAllBalls()) do
        local bg=bESPPool[idx]
        if not bg then
            bg=Instance.new("BillboardGui"); bg.Size=UDim2.new(0,30,0,20)
            bg.StudsOffset=Vector3.new(0,2,0); bg.AlwaysOnTop=true; bg.Parent=Workspace
            local lbl=Instance.new("TextLabel"); lbl.Size=UDim2.new(1,0,1,0)
            lbl.BackgroundTransparency=1; lbl.TextColor3=Color3.fromRGB(255,220,100)
            lbl.Font=Enum.Font.GothamBold; lbl.TextSize=12; lbl.Parent=bg
            bESPPool[idx]=bg
        end
        bg.Adornee=ball
        local lbl=bg:FindFirstChildOfClass("TextLabel")
        if lbl then lbl.Text=ball.Name end
        bESPActive[#bESPActive+1]=bg
    end
end)

RunService.Heartbeat:Connect(function()
    if not S.AutoSpin then return end
    if not Throttle("autospin",0.1) then return end
    local cb=GetCueBall(); if not cb then return end
    local h=NearestHole(cb.Position); if not h then return end
    local av=cb:FindFirstChildOfClass("AngularVelocity")
    if not av then
        av=Instance.new("AngularVelocity")
        av.MaxTorque=Vector3.new(1e4,1e4,1e4); av.Parent=cb
    end
    local d=(h.Position-cb.Position).Unit
    av.AngularVelocity=Vector3.new(d.Z,0,-d.X)*(SpinStr/10)
end)

local afkT=0
RunService.Heartbeat:Connect(function(dt)
    if not S.AntiAFK then return end
    afkT=afkT+dt
    if afkT>30 then
        afkT=0
        local c=Workspace:FindFirstChildOfClass("Camera")
        if c then c.CFrame=c.CFrame*CFrame.Angles(0,0.001,0) end
    end
end)

RunService.Heartbeat:Connect(function()
    if not S.InfTurn then return end
    if not Throttle("infturn",0.5) then return end
    for _,v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("NumberValue") and v.Name:lower():find("time") then
            if v.Value>0 and v.Value<60 then v.Value=59 end
        end
    end
end)

RunService.Heartbeat:Connect(function()
    if not S.AntiFoul then return end
    if not Throttle("antifoul",0.1) then return end
    local cb=GetCueBall(); if not cb then return end
    for _,h in ipairs(GetHoles()) do
        if (cb.Position-h.Position).Magnitude<1.2 then
            pcall(function() cb.CFrame=CFrame.new(0,cb.Position.Y,0) end)
            local bv=cb:FindFirstChildOfClass("BodyVelocity")
            if bv then bv.Velocity=Vector3.zero end
        end
    end
end)

local TABLE_CENTRE=Vector3.new(0,1.5,0)
RunService.Heartbeat:Connect(function()
    if not S.FoulRescue then return end
    if not Throttle("foulrescue",0.5) then return end
    local holes=GetHoles()
    for _,ball in ipairs(GetAllBalls()) do
        local fouled=false
        for _,h in ipairs(holes) do
            if (ball.Position-h.Position).Magnitude<1.0 then fouled=true; break end
        end
        if fouled or ball.Position.Y<-5 then
            local off=Vector3.new(math.random(-3,3),0,math.random(-3,3))
            PushBall(ball,TABLE_CENTRE+off)
        end
    end
end)

local autoJoinT=0
RunService.Heartbeat:Connect(function(dt)
    if not S.AutoJoin then return end
    autoJoinT=autoJoinT+dt
    if autoJoinT>=8 then autoJoinT=0; task.spawn(TryAutoJoin) end
end)

Players.LocalPlayer.OnTeleport:Connect(function(state)
    if state==Enum.TeleportState.Failed and S.AutoRejoin then
        task.wait(2)
        pcall(function() TeleportService:Teleport(game.PlaceId,lp) end)
    end
end)

print("[VIN-X v4.1] Tap ikon 8 untuk buka menu | Swipe kiri/kanan ganti tab")
print("[VIN-X v4.1] Jika Auto Win ga kerja → buka Stats tab → tekan Debug Scan")
print("[VIN-X v4.1] Anonymous Group | discord.gg/NBbTgaeyds")
-- //============================================================
-- //   Machined by Anonymous Group — discord.gg/NBbTgaeyds
-- //============================================================
