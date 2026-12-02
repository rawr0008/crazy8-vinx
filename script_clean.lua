-- //============================================================
-- //   CRAZY 8 BALL VIN-X  v4.2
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
local ReplicatedStorage= game:GetService("ReplicatedStorage")

local lp    = Players.LocalPlayer
local mouse = lp:GetMouse()
local cam   = Workspace.CurrentCamera

print("╔══════════════════════════════════╗")
print("║  🎱  VIN-X  v4.2  BREAK FIX     ║")
print("║  Machined by Anonymous Group     ║")
print("║  discord.gg/NBbTgaeyds           ║")
print("╚══════════════════════════════════╝")

-- ============================================================
--  STATE
-- ============================================================
local S = {
    AutoWin    = false, AutoAim    = false, SilentAim  = false,
    BallTP     = false, MaxPower   = false, Snake      = false,
    GhostBall  = false, PocketESP  = false, BallESP    = false,
    AutoSpin   = false, AntiAFK    = false, AutoRejoin = false,
    InfTurn    = false, AntiFoul   = false, PocketSnap = false,
    AutoJoin   = false, FoulRescue = false, AutoBreak  = false,
}

local ShotForce  = 85
local SpinStr    = 50
local sessBalls  = 0
local sessWins   = 0
local sessStreak = 0
local statLbls   = {}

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
--  REMOTE FINDER — cache semua RemoteEvent & RemoteFunction
--  Scan ReplicatedStorage + Workspace untuk shot/aim remotes
-- ============================================================
local remoteCache = {}
local function FindRemotes()
    if tick() - (remoteCache._t or 0) < 10 then return end
    remoteCache._t = tick()
    local function Scan(root)
        for _, v in ipairs(root:GetDescendants()) do
            if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
                local n = v.Name:lower()
                remoteCache[n] = v
            end
        end
    end
    pcall(function() Scan(ReplicatedStorage) end)
    pcall(function() Scan(Workspace) end)
    -- print semua remote yang ketemu
    local count = 0
    for k,_ in pairs(remoteCache) do
        if k ~= "_t" then
            print("[VIN-X REMOTE] "..k); count=count+1
        end
    end
    print("[VIN-X] Total remotes: "..count)
end

-- Fire remote dengan nama yang mungkin = shoot/aim
local function TryFireShoot(direction, power)
    FindRemotes()
    local keywords = {"shoot","shot","hit","strike","cue","fire","swing","play","turn"}
    for _, kw in ipairs(keywords) do
        for name, remote in pairs(remoteCache) do
            if name:find(kw) and name ~= "_t" then
                pcall(function()
                    if remote:IsA("RemoteEvent") then
                        remote:FireServer(direction, power or ShotForce)
                    elseif remote:IsA("RemoteFunction") then
                        remote:InvokeServer(direction, power or ShotForce)
                    end
                end)
            end
        end
    end
end

-- ============================================================
--  SMART PART SCANNER
--  Deteksi bola & pocket by shape/size, bukan nama
-- ============================================================
local _scan = {balls={}, holes={}, t=0}

local function ScanTable(force)
    if not force and tick() - _scan.t < 1.5 then
        return _scan.balls, _scan.holes
    end
    local balls, holes = {}, {}
    for _, v in ipairs(Workspace:GetDescendants()) do
        if not v:IsA("BasePart") then continue end
        local n   = v.Name:lower()
        local sz  = v.Size
        local vol = sz.X * sz.Y * sz.Z
        local pos = v.Position

        -- HOLE: named OR small flat invisible sensor at table height
        local isHole = n:find("hole") or n:find("pocket") or n:find("corner")
            or n:find("side") or n:find("cup") or n:find("slot")
        if not isHole then
            if vol < 1.5 and sz.Y < 0.8 and not v.CanCollide and pos.Y > 0.5 and pos.Y < 4 then
                isHole = true
            end
            if v:IsA("Part") and v.Shape==Enum.PartType.Cylinder and vol < 3 then
                isHole = true
            end
        end

        -- BALL: sphere shape small + on table, OR named ball
        local isBall = false
        if not isHole then
            if n:find("ball") and not (n:find("cue") or n:find("white")) then
                isBall = true
            elseif v:IsA("Part") and v.Shape==Enum.PartType.Ball then
                if vol > 0.02 and vol < 8 and pos.Y > 0.3 then
                    isBall = true
                end
            elseif n:find("billiard") or n:find("pool") or n:find("eight") or n:find("solid") or n:find("stripe") then
                isBall = true
            end
        end

        if isBall  then balls[#balls+1] = v end
        if isHole  then holes[#holes+1] = v end
    end

    _scan.balls = balls; _scan.holes = holes; _scan.t = tick()
    return balls, holes
end

local function GetAllBalls() local b,_ = ScanTable(); return b end
local function GetHoles()    local _,h = ScanTable(); return h end

local function GetCueBall()
    -- named first
    for _, v in ipairs(Workspace:GetDescendants()) do
        if not v:IsA("BasePart") then continue end
        local n = v.Name:lower()
        if n=="cueball" or n=="cue ball" or n=="whiteball"
           or n=="ball0" or n=="white" or n:find("cue") then
            return v
        end
    end
    -- fallback: brightest sphere on table
    local best, bestB = nil, -1
    local balls, _ = ScanTable()
    for _, v in ipairs(balls) do
        local c = v.Color
        local b = c.R + c.G + c.B
        if b > bestB then bestB=b; best=v end
    end
    -- also check all spheres
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("Part") and v.Shape==Enum.PartType.Ball then
            local sz = v.Size; local vol = sz.X*sz.Y*sz.Z
            if vol > 0.02 and vol < 8 and v.Position.Y > 0.3 then
                local c = v.Color; local b = c.R+c.G+c.B
                if b > bestB then bestB=b; best=v end
            end
        end
    end
    return best
end

local function NearestHole(pos)
    local holes = GetHoles()
    if #holes == 0 then return nil end
    local best, bd = holes[1], math.huge
    for _, h in ipairs(holes) do
        local d = (h.Position - pos).Magnitude
        if d < bd then best,bd = h,d end
    end
    return best
end

-- ============================================================
--  PUSH BALL — multi-method, server-bypass attempts
-- ============================================================
local function PushBall(ball, target)
    if not ball or not ball.Parent then return end
    task.spawn(function()
        -- M1: BodyPosition
        pcall(function()
            local bp = ball:FindFirstChildOfClass("BodyPosition")
                     or ball:FindFirstChildOfClass("AlignPosition")
            if not bp then
                bp = Instance.new("BodyPosition")
                bp.MaxForce = Vector3.new(1e6,1e6,1e6)
                bp.P = 5e4; bp.D = 600; bp.Parent = ball
            end
            bp.Position = target
        end)
        -- M2: direct CFrame (works if unanchored & server-unvalidated)
        task.wait(0.05)
        if (ball.Position - target).Magnitude > 2 then
            pcall(function() ball.CFrame = CFrame.new(target) end)
        end
        -- M3: LinearVelocity toward target
        task.wait(0.05)
        if (ball.Position - target).Magnitude > 2 then
            pcall(function()
                local lv = ball:FindFirstChildOfClass("LinearVelocity")
                if not lv then
                    lv = Instance.new("LinearVelocity")
                    lv.MaxForce = 1e6; lv.Parent = ball
                end
                local dir = (target - ball.Position).Unit
                lv.VectorVelocity = dir * 60
                task.wait(0.3)
                lv.VectorVelocity = Vector3.zero
            end)
        end
    end)
end

-- ============================================================
--  AUTO BREAK — deteksi rack triangle, tembak ke tengah rack
-- ============================================================
local function DetectRack()
    -- rack = cluster bola dekat satu sama lain dalam radius 4 studs
    local balls = GetAllBalls()
    if #balls < 3 then return nil end
    -- find centroid of closest cluster
    local cx,cy,cz,cnt = 0,0,0,0
    for _,b in ipairs(balls) do
        local close = 0
        for _,b2 in ipairs(balls) do
            if b~=b2 and (b.Position-b2.Position).Magnitude < 5 then
                close=close+1
            end
        end
        if close >= 2 then
            cx=cx+b.Position.X; cy=cy+b.Position.Y; cz=cz+b.Position.Z; cnt=cnt+1
        end
    end
    if cnt == 0 then return nil end
    return Vector3.new(cx/cnt, cy/cnt, cz/cnt)
end

local function DoBreak()
    local cb = GetCueBall()
    if not cb then print("[VIN-X] Break: cue ball ga ketemu"); return end
    local rackCenter = DetectRack()
    if not rackCenter then print("[VIN-X] Break: rack ga ketemu"); return end

    local dir = (rackCenter - cb.Position)
    local flat = Vector3.new(dir.X, 0, dir.Z)
    if flat.Magnitude < 0.01 then return end
    flat = flat.Unit

    print("[VIN-X] Break: nembak ke "..tostring(rackCenter))

    -- M1: fire shoot remote
    TryFireShoot(flat, 100)

    -- M2: LinearVelocity on cue ball
    pcall(function()
        local lv = cb:FindFirstChildOfClass("LinearVelocity")
        if not lv then
            lv = Instance.new("LinearVelocity")
            lv.MaxForce = 1e7; lv.Parent = cb
        end
        lv.VectorVelocity = flat * 120
        task.wait(0.4)
        lv.VectorVelocity = Vector3.zero
        lv:Destroy()
    end)

    -- M3: BodyVelocity
    pcall(function()
        if (cb.Position - rackCenter).Magnitude > 1 then
            local bv = cb:FindFirstChildOfClass("BodyVelocity")
            if not bv then
                bv = Instance.new("BodyVelocity")
                bv.MaxForce = Vector3.new(1e7,1e7,1e7); bv.Parent = cb
            end
            bv.Velocity = flat * 120
            task.wait(0.4)
            bv.Velocity = Vector3.zero
            bv:Destroy()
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
    s.Position=UDim2.new(0.5,0,0.5,4); s.Size=UDim2.new(1,20,1,20)
    s.ZIndex=p.ZIndex-1; s.Image="rbxassetid://6014261993"
    s.ImageColor3=Color3.fromRGB(0,0,0); s.ImageTransparency=0.55
    s.SliceCenter=Rect.new(49,49,450,450); s.ScaleType=Enum.ScaleType.Slice
    s.Parent=p
end

-- ============================================================
--  GUI ROOT
-- ============================================================
local gui=Instance.new("ScreenGui")
gui.Name="VinX_CB_v42"; gui.ResetOnSpawn=false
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
--  FLOATING ICON — 46x46, kecil, drag clean
-- ============================================================
local IconBtn=Instance.new("ImageButton")
IconBtn.Name="VinXIcon"; IconBtn.Size=UDim2.new(0,46,0,46)
IconBtn.Position=UDim2.new(0,12,0.5,-23)
IconBtn.BackgroundColor3=Color3.fromRGB(18,0,40)
IconBtn.BorderSizePixel=0; IconBtn.ZIndex=100; IconBtn.Image=""
IconBtn.Parent=gui; Corner(23,IconBtn); Stroke(Color3.fromRGB(140,0,255),2,IconBtn)
Shadow(IconBtn)

local glow=Instance.new("Frame")
glow.Size=UDim2.new(1,8,1,8); glow.Position=UDim2.new(0,-4,0,-4)
glow.BackgroundColor3=Color3.fromRGB(120,0,220); glow.BackgroundTransparency=0.75
glow.BorderSizePixel=0; glow.ZIndex=99; glow.Parent=IconBtn; Corner(26,glow)
TweenService:Create(glow,TweenInfo.new(1.1,Enum.EasingStyle.Sine,
    Enum.EasingDirection.InOut,-1,true),{
    BackgroundTransparency=0.95,
    Size=UDim2.new(1,16,1,16), Position=UDim2.new(0,-8,0,-8)
}):Play()

local iconLbl=Instance.new("TextLabel")
iconLbl.Size=UDim2.new(1,0,1,0); iconLbl.BackgroundTransparency=1
iconLbl.Text="8"; iconLbl.TextColor3=Color3.fromRGB(255,255,255)
iconLbl.Font=Enum.Font.GothamBold; iconLbl.TextSize=22
iconLbl.TextXAlignment=Enum.TextXAlignment.Center
iconLbl.ZIndex=101; iconLbl.Parent=IconBtn

-- drag/tap: separated cleanly
local iconDS,iconSP,iconMoved=nil,nil,false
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
            local nx=math.clamp(iconSP.X.Offset+d.X, 0, vp.X-46)
            local ny=math.clamp(iconSP.Y.Offset+d.Y, 0, vp.Y-46)
            IconBtn.Position=UDim2.new(0,nx,0,ny)
        end
    end
end)

-- ============================================================
--  MAIN WINDOW — 260 wide, compact
-- ============================================================
local WIN=Instance.new("Frame")
WIN.Name="Main"; WIN.Size=UDim2.new(0,260,0,420)
WIN.Position=UDim2.new(0,66,0.5,-210)
WIN.BackgroundColor3=Color3.fromRGB(10,10,20)
WIN.BorderSizePixel=0; WIN.Active=true; WIN.Draggable=true
WIN.ClipsDescendants=true; WIN.Visible=false; WIN.ZIndex=50
WIN.Parent=gui; Corner(12,WIN); Stroke(Color3.fromRGB(90,0,180),1.5,WIN); Shadow(WIN)

IconBtn.InputEnded:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.MouseButton1
       or inp.UserInputType==Enum.UserInputType.Touch then
        if not iconMoved then
            WIN.Visible=not WIN.Visible
            TweenService:Create(WIN,TweenInfo.new(0.2,Enum.EasingStyle.Back,
                Enum.EasingDirection.Out),{
                Size=WIN.Visible and UDim2.new(0,260,0,420) or UDim2.new(0,260,0,0)
            }):Play()
        end
        iconDS=nil; iconSP=nil
    end
end)

-- ============================================================
--  HEADER — compact 38px
-- ============================================================
local HDR=Instance.new("Frame")
HDR.Size=UDim2.new(1,0,0,38); HDR.BackgroundColor3=Color3.fromRGB(14,0,30)
HDR.BorderSizePixel=0; HDR.Parent=WIN; Corner(12,HDR)

do local g=Instance.new("Frame"); g.Size=UDim2.new(1,0,0,2)
   g.Position=UDim2.new(0,0,1,-2); g.BackgroundColor3=Color3.fromRGB(100,0,220)
   g.BorderSizePixel=0; g.Parent=HDR end

local iHdr=Instance.new("TextLabel")
iHdr.Size=UDim2.new(0,24,0,24); iHdr.Position=UDim2.new(0,6,0.5,-12)
iHdr.BackgroundColor3=Color3.fromRGB(100,0,200); iHdr.BorderSizePixel=0
iHdr.Text="8"; iHdr.TextColor3=Color3.new(1,1,1)
iHdr.Font=Enum.Font.GothamBold; iHdr.TextSize=13; iHdr.Parent=HDR; Corner(12,iHdr)

local TITL=Instance.new("TextLabel")
TITL.Size=UDim2.new(1,-80,1,0); TITL.Position=UDim2.new(0,34,0,0)
TITL.BackgroundTransparency=1; TITL.Text="VIN-X  CRAZY 8  v4.2"
TITL.TextColor3=Color3.fromRGB(210,130,255); TITL.Font=Enum.Font.GothamBold
TITL.TextSize=11; TITL.TextXAlignment=Enum.TextXAlignment.Left; TITL.Parent=HDR

local function HBtn(txt,xOff,bg)
    local b=Instance.new("TextButton")
    b.Size=UDim2.new(0,22,0,22); b.Position=UDim2.new(1,xOff,0.5,-11)
    b.BackgroundColor3=bg; b.Text=txt; b.TextColor3=Color3.new(1,1,1)
    b.Font=Enum.Font.GothamBold; b.TextSize=10; b.BorderSizePixel=0; b.Parent=HDR
    Corner(5,b); return b
end
local BMIN=HBtn("-",-46,Color3.fromRGB(30,30,55))
local BCLS=HBtn("X",-22,Color3.fromRGB(100,18,18))

-- ============================================================
--  TAB BAR — 26px
-- ============================================================
local TABBAR=Instance.new("Frame")
TABBAR.Size=UDim2.new(1,0,0,26); TABBAR.Position=UDim2.new(0,0,0,38)
TABBAR.BackgroundColor3=Color3.fromRGB(8,8,16)
TABBAR.BorderSizePixel=0; TABBAR.Parent=WIN

local TABNAMES={"Aim","Visual","Misc","Stats"}
local TABICONS={"▶","★","⚙","#"}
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

    local p=Instance.new("ScrollingFrame")
    p.Size=UDim2.new(1,0,1,-64); p.Position=UDim2.new(0,0,0,64)
    p.BackgroundTransparency=1; p.BorderSizePixel=0
    p.ScrollBarThickness=4
    p.ScrollBarImageColor3=Color3.fromRGB(120,0,220)
    p.CanvasSize=UDim2.new(0,0,0,0)
    p.AutomaticCanvasSize=Enum.AutomaticSize.Y
    p.ScrollingDirection=Enum.ScrollingDirection.Y
    p.ElasticBehavior=Enum.ElasticBehavior.WhenScrollable
    p.Visible=false; p.Parent=WIN

    local ul=Instance.new("UIListLayout")
    ul.SortOrder=Enum.SortOrder.LayoutOrder; ul.Padding=UDim.new(0,4); ul.Parent=p
    local up=Instance.new("UIPadding")
    up.PaddingLeft=UDim.new(0,7); up.PaddingRight=UDim.new(0,7)
    up.PaddingTop=UDim.new(0,6); up.PaddingBottom=UDim.new(0,8)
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

-- swipe horizontal = ganti tab
local swipeStart=nil
WIN.InputBegan:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.Touch then swipeStart=inp.Position end
end)
WIN.InputEnded:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.Touch and swipeStart then
        local dx=inp.Position.X-swipeStart.X
        local dy=math.abs(inp.Position.Y-swipeStart.Y)
        if math.abs(dx)>45 and dy<55 then
            SetTab(math.clamp(activeTab+(dx<0 and 1 or -1),1,#TABNAMES))
        end
        swipeStart=nil
    end
end)
SetTab(1)

-- ============================================================
--  UI BUILDERS — compact rows
-- ============================================================
local function Sec(parent,txt)
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,0,0,16); l.BackgroundTransparency=1
    l.Text=txt; l.TextColor3=Color3.fromRGB(100,30,160)
    l.Font=Enum.Font.GothamBold; l.TextSize=9
    l.TextXAlignment=Enum.TextXAlignment.Left; l.Parent=parent
end

local function Toggle(parent,label,sub,key)
    local row=Instance.new("Frame")
    row.Size=UDim2.new(1,0,0,42); row.BackgroundColor3=Color3.fromRGB(14,14,26)
    row.BorderSizePixel=0; row.Parent=parent; Corner(8,row)
    Stroke(Color3.fromRGB(30,20,50),1,row)

    local nm=Instance.new("TextLabel")
    nm.Size=UDim2.new(1,-50,0,18); nm.Position=UDim2.new(0,8,0,5)
    nm.BackgroundTransparency=1; nm.Text=label
    nm.TextColor3=Color3.fromRGB(220,210,245); nm.Font=Enum.Font.GothamBold
    nm.TextSize=11; nm.TextXAlignment=Enum.TextXAlignment.Left; nm.Parent=row

    local sb=Instance.new("TextLabel")
    sb.Size=UDim2.new(1,-50,0,13); sb.Position=UDim2.new(0,8,0,24)
    sb.BackgroundTransparency=1; sb.Text=sub
    sb.TextColor3=Color3.fromRGB(70,50,100); sb.Font=Enum.Font.Gotham
    sb.TextSize=9; sb.TextXAlignment=Enum.TextXAlignment.Left; sb.Parent=row

    local pill=Instance.new("Frame")
    pill.Size=UDim2.new(0,38,0,20); pill.Position=UDim2.new(1,-44,0.5,-10)
    pill.BackgroundColor3=Color3.fromRGB(28,28,45); pill.BorderSizePixel=0
    pill.Parent=row; Corner(10,pill)

    local knob=Instance.new("Frame")
    knob.Size=UDim2.new(0,16,0,16); knob.Position=UDim2.new(0,2,0.5,-8)
    knob.BackgroundColor3=Color3.fromRGB(70,60,100)
    knob.BorderSizePixel=0; knob.Parent=pill; Corner(8,knob)

    local function Refresh()
        local on=S[key]
        TweenService:Create(pill,TweenInfo.new(0.13),{
            BackgroundColor3=on and Color3.fromRGB(120,0,210) or Color3.fromRGB(28,28,45)
        }):Play()
        TweenService:Create(knob,TweenInfo.new(0.13),{
            Position=on and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8),
            BackgroundColor3=on and Color3.fromRGB(220,170,255) or Color3.fromRGB(70,60,100)
        }):Play()
        TweenService:Create(row,TweenInfo.new(0.13),{
            BackgroundColor3=on and Color3.fromRGB(18,8,34) or Color3.fromRGB(14,14,26)
        }):Play()
    end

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
    row.Size=UDim2.new(1,0,0,50); row.BackgroundColor3=Color3.fromRGB(14,14,26)
    row.BorderSizePixel=0; row.Parent=parent; Corner(8,row)
    Stroke(Color3.fromRGB(30,20,50),1,row)

    local nm=Instance.new("TextLabel")
    nm.Size=UDim2.new(0.6,0,0,16); nm.Position=UDim2.new(0,8,0,6)
    nm.BackgroundTransparency=1; nm.Text=label
    nm.TextColor3=Color3.fromRGB(220,210,245); nm.Font=Enum.Font.GothamBold
    nm.TextSize=11; nm.TextXAlignment=Enum.TextXAlignment.Left; nm.Parent=row

    local vl=Instance.new("TextLabel")
    vl.Size=UDim2.new(0.35,0,0,16); vl.Position=UDim2.new(0.65,0,0,6)
    vl.BackgroundTransparency=1; vl.Text=tostring(initVal).."%"
    vl.TextColor3=Color3.fromRGB(180,100,255); vl.Font=Enum.Font.GothamBold
    vl.TextSize=11; vl.TextXAlignment=Enum.TextXAlignment.Right; vl.Parent=row

    local track=Instance.new("Frame")
    track.Size=UDim2.new(1,-16,0,8); track.Position=UDim2.new(0,8,0,32)
    track.BackgroundColor3=Color3.fromRGB(28,28,45)
    track.BorderSizePixel=0; track.Parent=row; Corner(4,track)

    local fill=Instance.new("Frame")
    fill.Size=UDim2.new((initVal-minV)/(maxV-minV),0,1,0)
    fill.BackgroundColor3=Color3.fromRGB(120,0,210)
    fill.BorderSizePixel=0; fill.Parent=track; Corner(4,fill)

    local thumb=Instance.new("TextButton")
    thumb.Size=UDim2.new(0,22,0,22); thumb.AnchorPoint=Vector2.new(0.5,0.5)
    thumb.Position=UDim2.new((initVal-minV)/(maxV-minV),0,0.5,0)
    thumb.BackgroundColor3=Color3.fromRGB(200,140,255)
    thumb.Text=""; thumb.BorderSizePixel=0; thumb.Parent=track; Corner(11,thumb)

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

local function ActionBtn(parent, label, color, fn)
    local b=Instance.new("TextButton")
    b.Size=UDim2.new(1,0,0,34); b.BackgroundColor3=color
    b.Text=label; b.TextColor3=Color3.new(1,1,1)
    b.Font=Enum.Font.GothamBold; b.TextSize=11; b.BorderSizePixel=0
    b.Parent=parent; Corner(8,b); Stroke(Color3.fromRGB(80,0,150),1,b)
    b.MouseButton1Click:Connect(fn)
    return b
end

local function StatGrid(parent,pairs_)
    local grid=Instance.new("Frame")
    grid.Size=UDim2.new(1,0,0,88); grid.BackgroundTransparency=1; grid.Parent=parent
    local gl=Instance.new("UIGridLayout")
    gl.CellSize=UDim2.new(0.5,-4,1,0); gl.CellPadding=UDim2.new(0,6,0,6); gl.Parent=grid
    for _,pr in ipairs(pairs_) do
        local card=Instance.new("Frame")
        card.BackgroundColor3=Color3.fromRGB(14,14,26)
        card.BorderSizePixel=0; card.Parent=grid; Corner(8,card)
        Stroke(Color3.fromRGB(40,0,80),1,card)
        local lbl=Instance.new("TextLabel")
        lbl.Size=UDim2.new(1,0,0,14); lbl.Position=UDim2.new(0,0,0,6)
        lbl.BackgroundTransparency=1; lbl.Text=pr[1]
        lbl.TextColor3=Color3.fromRGB(80,50,120); lbl.Font=Enum.Font.Gotham
        lbl.TextSize=9; lbl.TextXAlignment=Enum.TextXAlignment.Center; lbl.Parent=card
        local val=Instance.new("TextLabel")
        val.Size=UDim2.new(1,0,0,30); val.Position=UDim2.new(0,0,0,20)
        val.BackgroundTransparency=1; val.Text="0"
        val.TextColor3=Color3.fromRGB(200,120,255); val.Font=Enum.Font.GothamBold
        val.TextSize=22; val.TextXAlignment=Enum.TextXAlignment.Center; val.Parent=card
        statLbls[pr[2]]=val
    end
end

-- ============================================================
--  PANE CONTENT
-- ============================================================
Sec(panes[1],"─ POOL CHEATS ─")
Toggle(panes[1],"Auto Win",     "Bot masukin semua bola",    "AutoWin")
Toggle(panes[1],"Auto Break",   "Auto tembak rack di awal",  "AutoBreak")
Toggle(panes[1],"Auto Aim",     "Lock aim ke pocket",        "AutoAim")
Toggle(panes[1],"Silent Aim",   "Aim diam tanpa gerak cam",  "SilentAim")
Toggle(panes[1],"Ball Teleport","TP bola ke pocket",         "BallTP")
Toggle(panes[1],"Pocket Snap",  "Tarik bola jika jauh",      "PocketSnap")
Sec(panes[1],"─ POWER ─")
Slider(panes[1],"Shot Force",ShotForce,0,100,function(v) ShotForce=v end)
Toggle(panes[1],"Max Power",    "Force max tiap tembakan",   "MaxPower")
Sec(panes[1],"─ ACTIONS ─")
ActionBtn(panes[1],"▶ MANUAL BREAK SEKARANG",Color3.fromRGB(80,0,160), function()
    print("[VIN-X] Manual Break fired")
    DoBreak()
end)
ActionBtn(panes[1],"🔍 DEBUG SCAN",Color3.fromRGB(20,0,45), function()
    _scan.t=0; FindRemotes(); ScanTable(true)
    local b=GetAllBalls(); local h=GetHoles(); local cb=GetCueBall()
    print("[VIN-X DBG] Bola: "..#b.." | Pocket: "..#h.." | CueBall: "..(cb and cb.Name or "nil"))
end)

Sec(panes[2],"─ TRAJECTORY ─")
Toggle(panes[2],"Snake Mode", "5-rail pantul berwarna",    "Snake")
Toggle(panes[2],"Ghost Ball",  "Preview impact cueball",    "GhostBall")
Toggle(panes[2],"Pocket ESP",  "Highlight semua pocket",    "PocketESP")
Toggle(panes[2],"Ball ESP",    "Label nama tiap bola",      "BallESP")
Sec(panes[2],"─ SPIN ─")
Toggle(panes[2],"Auto Spin",   "Spin optimal ke pocket",    "AutoSpin")
Slider(panes[2],"Spin Strength",SpinStr,0,100,function(v) SpinStr=v end)

Sec(panes[3],"─ GAME MISC ─")
Toggle(panes[3],"Anti AFK",    "Gerak tiap 30 detik",       "AntiAFK")
Toggle(panes[3],"Auto Rejoin", "Rejoin jika kick/dc",       "AutoRejoin")
Toggle(panes[3],"Auto Join",   "Join match otomatis",       "AutoJoin")
Toggle(panes[3],"Inf Turn",    "Freeze timer giliran",      "InfTurn")
Toggle(panes[3],"Anti Foul",   "Cegah scratch",             "AntiFoul")
Toggle(panes[3],"Foul Rescue", "Pindah bola foul ke tengah","FoulRescue")

Sec(panes[4],"─ SESSION ─")
StatGrid(panes[4],{
    {"Wins","wins"},{"Balls Potted","balls"},{"Streak","streak"},{"Win Rate","wr"}
})

-- ============================================================
--  WINDOW CONTROLS
-- ============================================================
local minimized=false
BMIN.MouseButton1Click:Connect(function()
    minimized=not minimized
    for _,p in ipairs(panes) do if minimized then p.Visible=false end end
    TABBAR.Visible=not minimized
    TweenService:Create(WIN,TweenInfo.new(0.18),{
        Size=minimized and UDim2.new(0,260,0,38) or UDim2.new(0,260,0,420)
    }):Play()
    BMIN.Text=minimized and "^" or "-"
    if not minimized then SetTab(activeTab) end
end)
BCLS.MouseButton1Click:Connect(function() WIN.Visible=false end)

-- ============================================================
--  TOAST
-- ============================================================
local toast=Instance.new("Frame")
toast.Size=UDim2.new(0,260,0,38); toast.Position=UDim2.new(0.5,-130,0,10)
toast.BackgroundColor3=Color3.fromRGB(14,0,30)
toast.BorderSizePixel=0; toast.ZIndex=200; toast.Parent=gui
Corner(8,toast); Stroke(Color3.fromRGB(100,0,200),1,toast)

local ti=Instance.new("TextLabel")
ti.Size=UDim2.new(0,26,1,0); ti.BackgroundTransparency=1
ti.Text="8"; ti.TextColor3=Color3.fromRGB(180,80,255)
ti.Font=Enum.Font.GothamBold; ti.TextSize=16; ti.ZIndex=201; ti.Parent=toast

local tt=Instance.new("TextLabel")
tt.Size=UDim2.new(1,-30,1,0); tt.Position=UDim2.new(0,28,0,0)
tt.BackgroundTransparency=1; tt.Text="VIN-X v4.2 | Tap 8 | Swipe ganti tab"
tt.TextColor3=Color3.fromRGB(200,160,255); tt.Font=Enum.Font.GothamBold; tt.TextSize=10
tt.TextXAlignment=Enum.TextXAlignment.Left; tt.ZIndex=201; tt.Parent=toast

task.delay(4,function()
    TweenService:Create(toast,TweenInfo.new(0.5),{
        BackgroundTransparency=1,Position=UDim2.new(0.5,-130,0,-50)
    }):Play()
    for _,v in ipairs(toast:GetChildren()) do
        if v:IsA("TextLabel") then
            TweenService:Create(v,TweenInfo.new(0.5),{TextTransparency=1}):Play()
        end
    end
    task.delay(0.6,function() toast:Destroy() end)
end)

-- ============================================================
--  LOGIC LOOPS
-- ============================================================

-- Auto Aim
RunService.RenderStepped:Connect(function()
    if not S.AutoAim or not Throttle("autoaim",0.05) then return end
    local cb=GetCueBall(); if not cb then return end
    local h=NearestHole(cb.Position); if not h then return end
    cam.CFrame=CFrame.lookAt(cam.CFrame.Position,h.Position)
end)

-- Silent Aim
RunService.RenderStepped:Connect(function()
    if not S.SilentAim or not Throttle("silentaim",0.05) then return end
    local cb=GetCueBall(); if not cb then return end
    local h=NearestHole(cb.Position); if not h then return end
    cam.CFrame=CFrame.new(cam.CFrame.Position,
        Vector3.new(h.Position.X,cb.Position.Y,h.Position.Z))
end)

-- Auto Win
RunService.Heartbeat:Connect(function()
    if not S.AutoWin or not Throttle("autowin",0.08) then return end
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

-- Ball TP
RunService.Heartbeat:Connect(function()
    if not S.BallTP or not Throttle("balltp",0.1) then return end
    for _,ball in ipairs(GetAllBalls()) do
        local h=NearestHole(ball.Position)
        if h then PushBall(ball,h.Position) end
    end
end)

-- Pocket Snap
RunService.Heartbeat:Connect(function()
    if not S.PocketSnap or not Throttle("pocketsnap",0.12) then return end
    local holes=GetHoles(); if #holes==0 then return end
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

-- Max Power
RunService.Heartbeat:Connect(function()
    if not S.MaxPower or not Throttle("maxpower",0.1) then return end
    local cb=GetCueBall(); if not cb then return end
    local lv=cb:FindFirstChildOfClass("LinearVelocity")
    if lv then lv.MaxForce=1e7 end
end)

-- Auto Break — deteksi rack, tembak saat bola masih rapi
local breakFired=false
RunService.Heartbeat:Connect(function()
    if not S.AutoBreak then breakFired=false; return end
    if not Throttle("autobreak",2) then return end
    local balls=GetAllBalls()
    if #balls < 5 then breakFired=false; return end   -- reset jika bola udah berserakan
    local rackCenter=DetectRack()
    if not rackCenter then return end
    -- cek apakah bola masih rapat (rack belum di-break)
    local close=0
    for _,b in ipairs(balls) do
        if (b.Position-rackCenter).Magnitude<4 then close=close+1 end
    end
    if close >= 5 and not breakFired then
        breakFired=true
        task.spawn(DoBreak)
    elseif close < 3 then
        breakFired=false
    end
end)

-- Snake (pool)
local snakePool,snakeActive={},{}
local snakeCols={
    Color3.fromRGB(80,120,255),Color3.fromRGB(80,255,160),
    Color3.fromRGB(255,200,80),Color3.fromRGB(255,100,80),
    Color3.fromRGB(220,80,255),
}
local function GetPoolPart()
    if #snakePool>0 then local p=table.remove(snakePool); p.Transparency=0.3; return p end
    local p=Instance.new("Part"); p.Anchored=true; p.CanCollide=false
    p.CastShadow=false; p.Material=Enum.Material.Neon; p.Parent=Workspace; return p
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

-- Ghost Ball
local ghost=nil
RunService.RenderStepped:Connect(function()
    if not S.GhostBall then if ghost then ghost.Transparency=1 end; return end
    local cb=GetCueBall(); if not cb then return end
    if not ghost then
        ghost=Instance.new("Part"); ghost.Anchored=true; ghost.CanCollide=false
        ghost.CastShadow=false; ghost.Shape=Enum.PartType.Ball
        ghost.Material=Enum.Material.Neon; ghost.Color=Color3.new(1,1,1)
        ghost.Size=Vector3.new(0.5,0.5,0.5); ghost.Parent=Workspace
    end
    local raw=mouse.Hit.Position-cb.Position
    local dir=Vector3.new(raw.X,0,raw.Z)
    if dir.Magnitude<0.01 then return end; dir=dir.Unit
    local ray=Ray.new(cb.Position,dir*80)
    local _,hitPos=Workspace:FindPartOnRayWithIgnoreList(
        ray,{lp.Character or Instance.new("Model"),cb,ghost})
    ghost.CFrame=CFrame.new(hitPos or cb.Position+dir*80); ghost.Transparency=0.4
end)

-- Pocket ESP (pool)
local pESPPool,pESPActive={},{}
RunService.RenderStepped:Connect(function()
    for _,b in ipairs(pESPActive) do b.Adornee=nil end; pESPActive={}
    if not S.PocketESP or not Throttle("pesp",0.2) then return end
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

-- Ball ESP (pool)
local bESPPool,bESPActive={},{}
RunService.RenderStepped:Connect(function()
    for _,bg in ipairs(bESPActive) do bg.Adornee=nil end; bESPActive={}
    if not S.BallESP or not Throttle("besp",0.12) then return end
    for idx,ball in ipairs(GetAllBalls()) do
        local bg=bESPPool[idx]
        if not bg then
            bg=Instance.new("BillboardGui"); bg.Size=UDim2.new(0,28,0,18)
            bg.StudsOffset=Vector3.new(0,2,0); bg.AlwaysOnTop=true; bg.Parent=Workspace
            local lbl=Instance.new("TextLabel"); lbl.Size=UDim2.new(1,0,1,0)
            lbl.BackgroundTransparency=1; lbl.TextColor3=Color3.fromRGB(255,220,100)
            lbl.Font=Enum.Font.GothamBold; lbl.TextSize=11; lbl.Parent=bg
            bESPPool[idx]=bg
        end
        bg.Adornee=ball
        local lbl=bg:FindFirstChildOfClass("TextLabel")
        if lbl then lbl.Text=ball.Name end
        bESPActive[#bESPActive+1]=bg
    end
end)

-- Auto Spin
RunService.Heartbeat:Connect(function()
    if not S.AutoSpin or not Throttle("autospin",0.1) then return end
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

-- Anti AFK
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

-- Inf Turn
RunService.Heartbeat:Connect(function()
    if not S.InfTurn or not Throttle("infturn",0.5) then return end
    for _,v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("NumberValue") and v.Name:lower():find("time") then
            if v.Value>0 and v.Value<60 then v.Value=59 end
        end
    end
end)

-- Anti Foul
RunService.Heartbeat:Connect(function()
    if not S.AntiFoul or not Throttle("antifoul",0.1) then return end
    local cb=GetCueBall(); if not cb then return end
    for _,h in ipairs(GetHoles()) do
        if (cb.Position-h.Position).Magnitude<1.2 then
            pcall(function() cb.CFrame=CFrame.new(0,cb.Position.Y,0) end)
            local bv=cb:FindFirstChildOfClass("BodyVelocity")
            if bv then bv.Velocity=Vector3.zero end
        end
    end
end)

-- Foul Rescue
local TABLE_CENTRE=Vector3.new(0,1.5,0)
RunService.Heartbeat:Connect(function()
    if not S.FoulRescue or not Throttle("foulrescue",0.5) then return end
    local holes=GetHoles()
    for _,ball in ipairs(GetAllBalls()) do
        local fouled=false
        for _,h in ipairs(holes) do
            if (ball.Position-h.Position).Magnitude<1.0 then fouled=true; break end
        end
        if fouled or ball.Position.Y<-5 then
            PushBall(ball,TABLE_CENTRE+Vector3.new(math.random(-3,3),0,math.random(-3,3)))
        end
    end
end)

-- Auto Join
local autoJoinT=0
RunService.Heartbeat:Connect(function(dt)
    if not S.AutoJoin then return end
    autoJoinT=autoJoinT+dt
    if autoJoinT>=8 then autoJoinT=0; task.spawn(TryAutoJoin) end
end)

-- Auto Rejoin
Players.LocalPlayer.OnTeleport:Connect(function(state)
    if state==Enum.TeleportState.Failed and S.AutoRejoin then
        task.wait(2); pcall(function() TeleportService:Teleport(game.PlaceId,lp) end)
    end
end)

-- Scan remotes on load
task.spawn(FindRemotes)

print("[VIN-X v4.2] Loaded. Tap ikon 8 untuk menu.")
print("[VIN-X v4.2] Jika Auto Win masih ga jalan → tekan DEBUG SCAN di tab Aim")
print("[VIN-X v4.2] Anonymous Group | discord.gg/NBbTgaeyds")
-- //============================================================
-- //   Machined by Anonymous Group — discord.gg/NBbTgaeyds
-- //============================================================
