-- //=================================================
-- // Protected by VIN-X Obfuscator v2
-- // Unauthorized redistribution prohibited
-- // Machined by Anonymous Group
-- // discord.gg/NBbTgaeyds
-- //=================================================
local UZPbtUv=6256141;local RgQ1vio=3791974;local Hkzg0Id=4601814;local dTLUFcF=3109318;local jrswKwu=5993333;local zteNomo=1275703;local jOpLzqG=2536208;local xVWIoKT=6219070;local uWMwbGP=365565;local GkvRhws=4765895;local wkvlmJm=2190247;local AB1M1fH=8648268


local Players         = game:GetService("\80\108\97\121\101\114\115")
local RunService      = game:GetService("\82\117\110\83\101\114\118\105\99\101")
local UserInputService= game:GetService("\85\115\101\114\73\110\112\117\116\83\101\114\118\105\99\101")
local TweenService    = game:GetService("\84\119\101\101\110\83\101\114\118\105\99\101")
local Workspace       = game:GetService("\87\111\114\107\115\112\97\99\101")

local fXkLsbsnV   = Players.LocalPlayer
local dOiFsa= fXkLsbsnV:GetMouse()
local myeOFso  = Workspace.CurrentCamera

local S = {
    AutoWin      = false,
    AutoAim      = false,
    SilentAim    = false,
    BallTP       = false,
    MaxPower     = false,
    Snake        = false,
    GhostBall    = false,
    PocketESP    = false,
    BallESP      = false,
    AutoSpin     = false,
    AntiAFK      = false,
    AutoRejoin   = false,
    InfTurn      = false,
    WinStreak    = false,
    AntiFoul     = false,
}
local n1dkS  = 75
local PXr1PXXF    = 50
local OfKzn= 0
local uoEOzzxq= 0

local function gfDJcJPvR()
    local t = {}
    for _, v in ipairs(Workspace:GetDescendants()) do
        local n = v.Name:lower()
        if (n:find("\104\111\108\101") or n:find("\112\111\99\107\101\116")) and v:IsA("\66\97\115\101\80\97\114\116") then
            table.insert(t, v)
        end
    end
    return t
end

local function uubXmhijq()
    for _, v in ipairs(Workspace:GetDescendants()) do
        local n = v.Name:lower()
        if (n == "\99\117\101\98\97\108\108" or n == "\99\117\101\32\98\97\108\108" or n == "\119\104\105\116\101\98\97\108\108"
            or n == "\98\97\108\108\48" or n == "\119\104\105\116\101") and v:IsA("\66\97\115\101\80\97\114\116") then
            return v
        end
    end
end

local function dMDagNDE()
    local t = {}
    for _, v in ipairs(Workspace:GetDescendants()) do
        local n = v.Name:lower()
        if n:find("\98\97\108\108") and v:IsA("\66\97\115\101\80\97\114\116") and not n:find("\99\117\101") then
            table.insert(t, v)
        end
    end
    return t
end

local function pLAJITi(LQKkoJpbY)
    local deQlmSJIQ = gfDJcJPvR()
    if #deQlmSJIQ == 0 then return nil end
    local wtUojY, bd = deQlmSJIQ[1], math.huge
    for _, h in ipairs(deQlmSJIQ) do
        local d = (h.Position - LQKkoJpbY).Magnitude
        if d < bd then wtUojY, bd = h, d end
    end
    return wtUojY
end

local function KElnOWCV(ball, target)
    local MxySORaL = ball:FindFirstChildOfClass("\66\111\100\121\80\111\115\105\116\105\111\110")
    if not MxySORaL then
        MxySORaL = Instance.new("\66\111\100\121\80\111\115\105\116\105\111\110")
        MxySORaL.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        MxySORaL.P        = 2e4
        MxySORaL.D        = 400
        MxySORaL.Parent   = ball
    end
    MxySORaL.Position = target
end

local fydMu = Instance.new("\83\99\114\101\101\110\71\117\105")
fydMu.Name           = "\86\105\110\88\95\67\114\97\122\121\66\97\108\108"
fydMu.ResetOnSpawn   = false
fydMu.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
fydMu.IgnoreGuiInset = true

if syn and syn.protect_gui then
    syn.protect_gui(fydMu)
    fydMu.Parent = game:GetService("\67\111\114\101\71\117\105")
elseif gethui then
    fydMu.Parent = gethui()
else
    pcall(function() fydMu.Parent = game:GetService("\67\111\114\101\71\117\105") end)
    if not fydMu.Parent then fydMu.Parent = fXkLsbsnV:WaitForChild("\80\108\97\121\101\114\71\117\105") end
end

local GPCwekp = Instance.new("\70\114\97\109\101")
GPCwekp.Name                = "\77\97\105\110"
GPCwekp.Size                = UDim2.new(0, 300, 0, 460)
GPCwekp.Position            = UDim2.new(0, 20, 0, 60)
GPCwekp.BackgroundColor3    = Color3.fromRGB(10, 10, 20)
GPCwekp.BorderSizePixel     = 0
GPCwekp.Active              = true
GPCwekp.Draggable           = true
GPCwekp.ClipsDescendants    = true
GPCwekp.Parent              = fydMu

local function YALA1(r, p) local c=Instance.new("\85\73\67\111\114\110\101\114");c.CornerRadius=UDim.new(0,r);c.Parent=p end
local function nvafZOYZI(c,t,p) local s=Instance.new("\85\73\83\116\114\111\107\101");s.Color=c;s.Thickness=t;s.Parent=p end

YALA1(14, GPCwekp)
nvafZOYZI(Color3.fromRGB(90, 0, 180), 1.4, GPCwekp)

local rA1QKTPVi = Instance.new("\70\114\97\109\101")
rA1QKTPVi.Size             = UDim2.new(1,0,0,46)
rA1QKTPVi.BackgroundColor3 = Color3.fromRGB(14, 0, 30)
rA1QKTPVi.BorderSizePixel  = 0
rA1QKTPVi.Parent           = GPCwekp
YALA1(14, rA1QKTPVi)

local eOUTDuOXi = Instance.new("\84\101\120\116\76\97\98\101\108")
eOUTDuOXi.Size = UDim2.new(0,30,1,0); eOUTDuOXi.Position = UDim2.new(0,8,0,0)
eOUTDuOXi.BackgroundTransparency=1; eOUTDuOXi.Text="\127921"; eOUTDuOXi.TextSize=20; eOUTDuOXi.Parent=rA1QKTPVi

local DRZTG = Instance.new("\84\101\120\116\76\97\98\101\108")
DRZTG.Size=UDim2.new(1,-110,0,24); DRZTG.Position=UDim2.new(0,38,0,6)
DRZTG.BackgroundTransparency=1; DRZTG.Text="\67\82\65\90\89\32\56\32\66\65\76\76\32\32\183\32\32\86\73\78\45\88"
DRZTG.TextColor3=Color3.fromRGB(200,120,255); DRZTG.Font=Enum.Font.GothamBold
DRZTG.TextSize=12; DRZTG.TextXAlignment=Enum.TextXAlignment.Left; DRZTG.Parent=rA1QKTPVi

local TticZHHXD = Instance.new("\84\101\120\116\76\97\98\101\108")
TticZHHXD.Size=UDim2.new(1,-110,0,14); TticZHHXD.Position=UDim2.new(0,38,0,28)
TticZHHXD.BackgroundTransparency=1; TticZHHXD.Text="\118\50\46\48\32\32\183\32\32\65\110\111\110\121\109\111\117\115\32\71\114\111\117\112"
TticZHHXD.TextColor3=Color3.fromRGB(80,40,120); TticZHHXD.Font=Enum.Font.Gotham
TticZHHXD.TextSize=10; TticZHHXD.TextXAlignment=Enum.TextXAlignment.Left; TticZHHXD.Parent=rA1QKTPVi

local function RyUtSO(txt, xOff, uzHLuCEu)
    local b=Instance.new("\84\101\120\116\66\117\116\116\111\110")
    b.Size=UDim2.new(0,22,0,22); b.Position=UDim2.new(1,xOff,0.5,-11)
    b.BackgroundColor3=uzHLuCEu; b.Text=txt; b.TextColor3=Color3.new(1,1,1)
    b.Font=Enum.Font.GothamBold; b.TextSize=11; b.BorderSizePixel=0; b.Parent=rA1QKTPVi
    YALA1(5,b); return b
end
local NoWCO = RyUtSO("\8212", -48, Color3.fromRGB(25,25,50))
local HDqWAtIz = RyUtSO("\10005",  -22, Color3.fromRGB(100,18,18))

local IiJcI = Instance.new("\70\114\97\109\101")
IiJcI.Size=UDim2.new(1,0,0,30); IiJcI.Position=UDim2.new(0,0,0,46)
IiJcI.BackgroundColor3=Color3.fromRGB(8,8,16); IiJcI.BorderSizePixel=0; IiJcI.Parent=GPCwekp

local BSgIjJl0C = {"\127919\32\65\105\109","\128065\32\86\105\115\117\97\108","\9889\32\77\105\115\99","\128202\32\83\116\97\116\115"}
local kOvsY = {}
local xNIXIXlHm   = {}

for i,name in ipairs(BSgIjJl0C) do
    local b=Instance.new("\84\101\120\116\66\117\116\116\111\110")
    b.Size=UDim2.new(0.25,0,1,0); b.Position=UDim2.new(0.25*(i-1),0,0,0)
    b.BackgroundTransparency=1; b.Text=name
    b.TextColor3=Color3.fromRGB(80,55,110); b.Font=Enum.Font.GothamBold
    b.TextSize=10; b.BorderSizePixel=0; b.Parent=IiJcI
    kOvsY[i]=b

    local p=Instance.new("\83\99\114\111\108\108\105\110\103\70\114\97\109\101")
    p.Size=UDim2.new(1,0,1,-76); p.Position=UDim2.new(0,0,0,76)
    p.BackgroundTransparency=1; p.BorderSizePixel=0
    p.ScrollBarThickness=2; p.ScrollBarImageColor3=Color3.fromRGB(100,0,200)
    p.CanvasSize=UDim2.new(0,0,0,0); p.AutomaticCanvasSize=Enum.AutomaticSize.Y
    p.Visible=false; p.Parent=GPCwekp
    local rnBltb=Instance.new("\85\73\76\105\115\116\76\97\121\111\117\116");rnBltb.SortOrder=Enum.SortOrder.LayoutOrder;rnBltb.Padding=UDim.new(0,4);rnBltb.Parent=p
    local QgOTY=Instance.new("\85\73\80\97\100\100\105\110\103");QgOTY.PaddingLeft=UDim.new(0,8);QgOTY.PaddingRight=UDim.new(0,8)
    QgOTY.PaddingTop=UDim.new(0,6);QgOTY.PaddingBottom=UDim.new(0,8);QgOTY.Parent=p
    xNIXIXlHm[i]=p
end

local SsJOXm=1
local function ZgBqV(i)
    SsJOXm=i
    for j,b in ipairs(kOvsY) do
        b.TextColor3 = j==i and Color3.fromRGB(200,120,255) or Color3.fromRGB(80,55,110)
    end
    for j,p in ipairs(xNIXIXlHm) do p.Visible=(j==i) end
end
for i,b in ipairs(kOvsY) do b.MouseButton1Click:Connect(function() ZgBqV(i) end) end
ZgBqV(1)

local function Cb0hr(parent, txt)
    local l=Instance.new("\84\101\120\116\76\97\98\101\108")
    l.Size=UDim2.new(1,0,0,18); l.BackgroundTransparency=1
    l.Text=txt; l.TextColor3=Color3.fromRGB(100,30,160)
    l.Font=Enum.Font.GothamBold; l.TextSize=9
    l.TextXAlignment=Enum.TextXAlignment.Left; l.Parent=parent
end

local function DudArTY(parent, label, sublabel, stateKey)
    local RJqWR=Instance.new("\70\114\97\109\101")
    RJqWR.Size=UDim2.new(1,0,0,42); RJqWR.BackgroundColor3=Color3.fromRGB(14,14,26)
    RJqWR.BorderSizePixel=0; RJqWR.Parent=parent
    YALA1(9,RJqWR)

    local FxRfQbWO=Instance.new("\84\101\120\116\76\97\98\101\108")
    FxRfQbWO.Size=UDim2.new(1,-52,0,20); FxRfQbWO.Position=UDim2.new(0,10,0,5)
    FxRfQbWO.BackgroundTransparency=1; FxRfQbWO.Text=label
    FxRfQbWO.TextColor3=Color3.fromRGB(220,210,245); FxRfQbWO.Font=Enum.Font.GothamBold
    FxRfQbWO.TextSize=12; FxRfQbWO.TextXAlignment=Enum.TextXAlignment.Left; FxRfQbWO.Parent=RJqWR

    local zsPnezXRH=Instance.new("\84\101\120\116\76\97\98\101\108")
    zsPnezXRH.Size=UDim2.new(1,-52,0,14); zsPnezXRH.Position=UDim2.new(0,10,0,24)
    zsPnezXRH.BackgroundTransparency=1; zsPnezXRH.Text=sublabel
    zsPnezXRH.TextColor3=Color3.fromRGB(70,50,100); zsPnezXRH.Font=Enum.Font.Gotham
    zsPnezXRH.TextSize=9; zsPnezXRH.TextXAlignment=Enum.TextXAlignment.Left; zsPnezXRH.Parent=RJqWR

    local oxLbw=Instance.new("\70\114\97\109\101")
    oxLbw.Size=UDim2.new(0,38,0,20); oxLbw.Position=UDim2.new(1,-46,0.5,-10)
    oxLbw.BackgroundColor3=Color3.fromRGB(28,28,45); oxLbw.BorderSizePixel=0; oxLbw.Parent=RJqWR
    YALA1(10,oxLbw)

    local MoOHmsB=Instance.new("\70\114\97\109\101")
    MoOHmsB.Size=UDim2.new(0,14,0,14); MoOHmsB.Position=UDim2.new(0,3,0.5,-7)
    MoOHmsB.BackgroundColor3=Color3.fromRGB(80,70,110); MoOHmsB.BorderSizePixel=0; MoOHmsB.Parent=oxLbw
    YALA1(7,MoOHmsB)

    local function G0oxuo0()
        local iYsR1alH=S[stateKey]
        TweenService:Create(oxLbw,TweenInfo.new(0.14),{BackgroundColor3=iYsR1alH and Color3.fromRGB(120,0,210) or Color3.fromRGB(28,28,45)}):Play()
        TweenService:Create(MoOHmsB,TweenInfo.new(0.14),{
            Position=iYsR1alH and UDim2.new(1,-17,0.5,-7) or UDim2.new(0,3,0.5,-7),
            BackgroundColor3=iYsR1alH and Color3.fromRGB(220,170,255) or Color3.fromRGB(80,70,110)
        }):Play()
    end

    local nNxpoCC=Instance.new("\84\101\120\116\66\117\116\116\111\110")
    nNxpoCC.Size=UDim2.new(1,0,1,0); nNxpoCC.BackgroundTransparency=1; nNxpoCC.Text=""; nNxpoCC.Parent=RJqWR
    nNxpoCC.MouseButton1Click:Connect(function()
        S[stateKey]=not S[stateKey]
        G0oxuo0()
    end)
    G0oxuo0()
end

local function uKbTmB(parent, label, valRef, minV, maxV, onChange)
    local RJqWR=Instance.new("\70\114\97\109\101")
    RJqWR.Size=UDim2.new(1,0,0,52); RJqWR.BackgroundColor3=Color3.fromRGB(14,14,26)
    RJqWR.BorderSizePixel=0; RJqWR.Parent=parent
    YALA1(9,RJqWR)

    local FxRfQbWO=Instance.new("\84\101\120\116\76\97\98\101\108")
    FxRfQbWO.Size=UDim2.new(0.6,0,0,18); FxRfQbWO.Position=UDim2.new(0,10,0,6)
    FxRfQbWO.BackgroundTransparency=1; FxRfQbWO.Text=label
    FxRfQbWO.TextColor3=Color3.fromRGB(220,210,245); FxRfQbWO.Font=Enum.Font.GothamBold
    FxRfQbWO.TextSize=12; FxRfQbWO.TextXAlignment=Enum.TextXAlignment.Left; FxRfQbWO.Parent=RJqWR

    local mcOIDT=Instance.new("\84\101\120\116\76\97\98\101\108")
    mcOIDT.Size=UDim2.new(0.35,0,0,18); mcOIDT.Position=UDim2.new(0.65,0,0,6)
    mcOIDT.BackgroundTransparency=1; mcOIDT.Text=tostring(valRef).."\37"
    mcOIDT.TextColor3=Color3.fromRGB(180,100,255); mcOIDT.Font=Enum.Font.GothamBold
    mcOIDT.TextSize=12; mcOIDT.TextXAlignment=Enum.TextXAlignment.Right; mcOIDT.Parent=RJqWR

    
    local dSOFeVV=Instance.new("\70\114\97\109\101")
    dSOFeVV.Size=UDim2.new(1,-20,0,4); dSOFeVV.Position=UDim2.new(0,10,0,34)
    dSOFeVV.BackgroundColor3=Color3.fromRGB(28,28,45); dSOFeVV.BorderSizePixel=0; dSOFeVV.Parent=RJqWR
    YALA1(2,dSOFeVV)

    local SqfWrCY=Instance.new("\70\114\97\109\101")
    SqfWrCY.Size=UDim2.new((valRef-minV)/(maxV-minV),0,1,0)
    SqfWrCY.BackgroundColor3=Color3.fromRGB(120,0,210); SqfWrCY.BorderSizePixel=0; SqfWrCY.Parent=dSOFeVV
    YALA1(2,SqfWrCY)

    local AqOYdIf=Instance.new("\84\101\120\116\66\117\116\116\111\110")
    AqOYdIf.Size=UDim2.new(0,14,0,14); AqOYdIf.AnchorPoint=Vector2.new(0.5,0.5)
    AqOYdIf.Position=UDim2.new((valRef-minV)/(maxV-minV),0,0.5,0)
    AqOYdIf.BackgroundColor3=Color3.fromRGB(200,140,255); AqOYdIf.Text=""
    AqOYdIf.BorderSizePixel=0; AqOYdIf.Parent=dSOFeVV
    YALA1(7,AqOYdIf)

    local kkleX0w=false
    AqOYdIf.MouseButton1Down:Connect(function() kkleX0w=true end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then kkleX0w=false end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if kkleX0w and i.UserInputType==Enum.UserInputType.MouseMovement then
            local nFlIE=dSOFeVV.AbsolutePosition
            local eYLRFO=dSOFeVV.AbsoluteSize.X
            local UVw0R=math.clamp((i.Position.X-nFlIE.X)/eYLRFO,0,1)
            local kZBjfh=math.floor(minV+UVw0R*(maxV-minV))
            mcOIDT.Text=tostring(kZBjfh).."\37"
            SqfWrCY.Size=UDim2.new(UVw0R,0,1,0)
            AqOYdIf.Position=UDim2.new(UVw0R,0,0.5,0)
            onChange(kZBjfh)
        end
    end)
end

local MxOUeS={}
local function RqlaeLcg(parent, pairs_)
    local BIVWJ=Instance.new("\70\114\97\109\101")
    BIVWJ.Size=UDim2.new(1,0,0,80); BIVWJ.BackgroundTransparency=1; BIVWJ.Parent=parent
    local NKefON1SF=Instance.new("\85\73\71\114\105\100\76\97\121\111\117\116");NKefON1SF.CellSize=UDim2.new(0.5,-4,1,0)
    NKefON1SF.CellPadding=UDim2.new(0,6,0,6);NKefON1SF.Parent=BIVWJ
    for _,pr in ipairs(pairs_) do
        local nEIoEnXPo=Instance.new("\70\114\97\109\101")
        nEIoEnXPo.BackgroundColor3=Color3.fromRGB(14,14,26); nEIoEnXPo.BorderSizePixel=0; nEIoEnXPo.Parent=BIVWJ
        YALA1(9,nEIoEnXPo)
        local XbAf0C=Instance.new("\84\101\120\116\76\97\98\101\108")
        XbAf0C.Size=UDim2.new(1,0,0,16); XbAf0C.Position=UDim2.new(0,0,0,8)
        XbAf0C.BackgroundTransparency=1; XbAf0C.Text=pr[1]
        XbAf0C.TextColor3=Color3.fromRGB(70,50,100); XbAf0C.Font=Enum.Font.Gotham
        XbAf0C.TextSize=9; XbAf0C.TextXAlignment=Enum.TextXAlignment.Center; XbAf0C.Parent=nEIoEnXPo
        local kZBjfh=Instance.new("\84\101\120\116\76\97\98\101\108")
        kZBjfh.Size=UDim2.new(1,0,0,30); kZBjfh.Position=UDim2.new(0,0,0,22)
        kZBjfh.BackgroundTransparency=1; kZBjfh.Text="\48"
        kZBjfh.TextColor3=Color3.fromRGB(190,110,255); kZBjfh.Font=Enum.Font.GothamBold
        kZBjfh.TextSize=22; kZBjfh.TextXAlignment=Enum.TextXAlignment.Center; kZBjfh.Parent=nEIoEnXPo
        MxOUeS[pr[2]]=kZBjfh
    end
    return BIVWJ
end

Cb0hr(xNIXIXlHm[1], "\9472\9472\32\80\79\79\76\32\67\72\69\65\84\83\32\9472\9472")
DudArTY(xNIXIXlHm[1], "\65\117\116\111\32\87\105\110\32\32\129302",    "\66\111\116\32\107\101\110\100\97\108\105\105\110\32\115\101\109\117\97\32\98\111\108\97\32\107\101\32\112\111\99\107\101\116", "\65\117\116\111\87\105\110")
DudArTY(xNIXIXlHm[1], "\65\117\116\111\32\65\105\109",        "\76\111\99\107\32\97\105\109\32\107\101\32\112\111\99\107\101\116\44\32\107\97\109\117\32\121\97\110\103\32\110\97\114\105\107", "\65\117\116\111\65\105\109")
DudArTY(xNIXIXlHm[1], "\83\105\108\101\110\116\32\65\105\109\32\32\128293",  "\65\105\109\32\107\101\32\112\111\99\107\101\116\32\116\97\110\112\97\32\103\101\114\97\107\32\107\97\109\101\114\97",   "\83\105\108\101\110\116\65\105\109")
DudArTY(xNIXIXlHm[1], "\66\97\108\108\32\84\101\108\101\112\111\114\116",   "\84\80\32\98\111\108\97\32\107\101\32\112\111\99\107\101\116\32\116\101\114\100\101\107\97\116",          "\66\97\108\108\84\80")
Cb0hr(xNIXIXlHm[1], "\9472\9472\32\83\72\79\84\32\80\79\87\69\82\32\9472\9472")
uKbTmB(xNIXIXlHm[1], "\83\104\111\116\32\70\111\114\99\101", n1dkS, 0, 100, function(v) n1dkS=v end)
DudArTY(xNIXIXlHm[1], "\77\97\120\32\80\111\119\101\114\32\76\111\99\107",  "\70\111\114\99\101\32\115\101\108\97\108\117\32\109\97\120\32\116\105\97\112\32\116\101\109\98\97\107\97\110",      "\77\97\120\80\111\119\101\114")

Cb0hr(xNIXIXlHm[2], "\9472\9472\32\84\82\65\74\69\67\84\79\82\89\32\9472\9472")
DudArTY(xNIXIXlHm[2], "\83\110\97\107\101\32\77\111\100\101\32\32\128013",  "\80\114\101\100\105\107\115\105\32\112\97\110\116\117\108\32\53\32\114\97\105\108\32\98\101\114\119\97\114\110\97",     "\83\110\97\107\101")
DudArTY(xNIXIXlHm[2], "\71\104\111\115\116\32\66\97\108\108",      "\80\114\101\118\105\101\119\32\105\109\112\97\99\116\32\112\111\115\105\116\105\111\110\32\99\117\101\98\97\108\108",     "\71\104\111\115\116\66\97\108\108")
DudArTY(xNIXIXlHm[2], "\80\111\99\107\101\116\32\69\83\80\32\32\128065",  "\72\105\103\104\108\105\103\104\116\32\115\101\109\117\97\32\112\111\99\107\101\116\32\100\105\32\108\97\121\97\114",     "\80\111\99\107\101\116\69\83\80")
DudArTY(xNIXIXlHm[2], "\66\97\108\108\32\69\83\80",        "\76\97\98\101\108\32\110\111\109\111\114\32\98\111\108\97\32\100\105\32\97\116\97\115\32\116\105\97\112\32\98\111\108\97",  "\66\97\108\108\69\83\80")
Cb0hr(xNIXIXlHm[2], "\9472\9472\32\83\80\73\78\32\9472\9472")
DudArTY(xNIXIXlHm[2], "\65\117\116\111\32\83\112\105\110\32\32\127744",   "\65\73\32\112\105\108\105\104\32\115\112\105\110\32\111\112\116\105\109\97\108\32\111\116\111\109\97\116\105\115",      "\65\117\116\111\83\112\105\110")
uKbTmB(xNIXIXlHm[2], "\83\112\105\110\32\83\116\114\101\110\103\116\104", PXr1PXXF, 0, 100, function(v) PXr1PXXF=v end)

Cb0hr(xNIXIXlHm[3], "\9472\9472\32\71\65\77\69\32\77\73\83\67\32\9472\9472")
DudArTY(xNIXIXlHm[3], "\65\110\116\105\32\65\70\75",        "\71\101\114\97\107\32\107\101\99\105\108\32\116\105\97\112\32\51\48\32\100\101\116\105\107",           "\65\110\116\105\65\70\75")
DudArTY(xNIXIXlHm[3], "\65\117\116\111\32\82\101\106\111\105\110\32\32\128260", "\82\101\106\111\105\110\32\111\116\111\109\97\116\105\115\32\106\105\107\97\32\107\105\99\107\47\100\99",        "\65\117\116\111\82\101\106\111\105\110")
DudArTY(xNIXIXlHm[3], "\73\110\102\32\84\117\114\110\32\84\105\109\101\32\9201", "\70\114\101\101\122\101\32\116\105\109\101\114\32\103\105\108\105\114\97\110\32\107\97\109\117",           "\73\110\102\84\117\114\110")
DudArTY(xNIXIXlHm[3], "\87\105\110\32\83\116\114\101\97\107\32\76\111\99\107", "\66\111\116\32\106\97\103\97\32\115\116\114\101\97\107\32\98\105\97\114\32\103\97\32\107\97\108\97\104",       "\87\105\110\83\116\114\101\97\107")
DudArTY(xNIXIXlHm[3], "\65\110\116\105\32\70\111\117\108",       "\67\101\103\97\104\32\115\99\114\97\116\99\104\32\47\32\99\117\101\32\111\102\102\32\116\97\98\108\101",       "\65\110\116\105\70\111\117\108")

Cb0hr(xNIXIXlHm[4], "\9472\9472\32\83\69\83\83\73\79\78\32\9472\9472")
RqlaeLcg(xNIXIXlHm[4], {
    {"\87\105\110\115",       "\119\105\110\115"},
    {"\66\97\108\108\115\32\80\111\116\116\101\100","\98\97\108\108\115"},
    {"\83\116\114\101\97\107",     "\115\116\114\101\97\107"},
    {"\87\105\110\32\82\97\116\101",   "\119\114"},
})

local bPqMwD=false
NoWCO.MouseButton1Click:Connect(function()
    bPqMwD=not bPqMwD
    for _,p in ipairs(xNIXIXlHm) do p.Visible=not bPqMwD and p.Visible end
    IiJcI.Visible=not bPqMwD
    TweenService:Create(GPCwekp,TweenInfo.new(0.18),{
        Size=bPqMwD and UDim2.new(0,300,0,46) or UDim2.new(0,300,0,460)
    }):Play()
    NoWCO.Text=bPqMwD and "\9650" or "\8212"
    if not bPqMwD then ZgBqV(SsJOXm) end
end)

HDqWAtIz.MouseButton1Click:Connect(function()
    TweenService:Create(GPCwekp,TweenInfo.new(0.18),{BackgroundTransparency=1,Size=UDim2.new(0,0,0,0)}):Play()
    task.delay(0.22,function() fydMu:Destroy() end)
end)

RunService.RenderStepped:Connect(function()
    if not S.AutoAim then return end
    local izNlVj=uubXmhijq(); if not izNlVj then return end
    local h=pLAJITi(izNlVj.Position); if not h then return end
    myeOFso.CFrame=CFrame.lookAt(myeOFso.CFrame.Position, h.Position)
end)

RunService.RenderStepped:Connect(function()
    if not S.SilentAim then return end
    local izNlVj=uubXmhijq(); if not izNlVj then return end
    local h=pLAJITi(izNlVj.Position); if not h then return end
    
    local AmWNJcoki=Vector3.new(h.Position.X, izNlVj.Position.Y, h.Position.Z)
    myeOFso.CFrame=CFrame.new(myeOFso.CFrame.Position, AmWNJcoki)
end)

RunService.Heartbeat:Connect(function()
    if not S.AutoWin then return end
    local jIelsQqI=dMDagNDE()
    for _,ball in ipairs(jIelsQqI) do
        local h=pLAJITi(ball.Position)
        if h and (ball.Position-h.Position).Magnitude>1.5 then
            KElnOWCV(ball, h.Position)
            uoEOzzxq=uoEOzzxq+1
            if MxOUeS["\98\97\108\108\115"] then MxOUeS["\98\97\108\108\115"].Text=tostring(uoEOzzxq) end
        end
    end
end)

RunService.Heartbeat:Connect(function()
    if not S.BallTP then return end
    local jIelsQqI=dMDagNDE()
    for _,ball in ipairs(jIelsQqI) do
        local h=pLAJITi(ball.Position)
        if h then KElnOWCV(ball, h.Position) end
    end
end)

RunService.Heartbeat:Connect(function()
    if not S.MaxPower then return end
    local izNlVj=uubXmhijq(); if not izNlVj then return end
    local RkiW0=izNlVj:FindFirstChildOfClass("\76\105\110\101\97\114\86\101\108\111\99\105\116\121")
    if RkiW0 then RkiW0.MaxForce=1e7 end
end)

local FaGiaOiQ1={}
local function awTeFWVig()
    for _,l in ipairs(FaGiaOiQ1) do pcall(function() l:Destroy() end) end
    FaGiaOiQ1={}
end
local SjzWf0lz={
    Color3.fromRGB(80,120,255),
    Color3.fromRGB(80,255,160),
    Color3.fromRGB(255,200,80),
    Color3.fromRGB(255,100,80),
    Color3.fromRGB(220,80,255),
}
local function WgNkFF(from,to,col)
    local d=(to-from).Magnitude
    if d<0.1 then return end
    local p=Instance.new("\80\97\114\116")
    p.Anchored=true;p.CanCollide=false;p.CastShadow=false
    p.Size=Vector3.new(0.06,0.06,d)
    p.CFrame=CFrame.lookAt(from,to)*CFrame.new(0,0,-d/2)
    p.Color=col;p.Material=Enum.Material.Neon;p.Transparency=0.3
    p.Parent=Workspace
    table.insert(FaGiaOiQ1,p)
end
RunService.RenderStepped:Connect(function()
    awTeFWVig()
    if not S.Snake then return end
    local izNlVj=uubXmhijq(); if not izNlVj then return end
    local lZlyftQPN=izNlVj.Position
    local CFfBZwMUZ=(dOiFsa.Hit.Position-lZlyftQPN)
    local VGgGJQCH=Vector3.new(CFfBZwMUZ.X,0,CFfBZwMUZ.Z)
    if VGgGJQCH.Magnitude<0.01 then return end
    VGgGJQCH=VGgGJQCH.Unit
    local LQKkoJpbY=lZlyftQPN
    for i=1,5 do
        local FHSAPzaO1=Ray.new(LQKkoJpbY,VGgGJQCH*50)
        local BIanUM,hitPos,normal=Workspace:FindPartOnRayWithIgnoreList(FHSAPzaO1,{fXkLsbsnV.Character or Instance.new("\77\111\100\101\108"),izNlVj})
        local ISSSOG=hitPos or (LQKkoJpbY+VGgGJQCH*50)
        WgNkFF(LQKkoJpbY,ISSSOG,SjzWf0lz[i])
        if not BIanUM then break end
        VGgGJQCH=VGgGJQCH-2*VGgGJQCH:Dot(normal)*normal
        LQKkoJpbY=ISSSOG+VGgGJQCH*0.05
    end
end)

local iBoqDf=nil
RunService.RenderStepped:Connect(function()
    if not S.GhostBall then
        if iBoqDf then iBoqDf.Transparency=1 end
        return
    end
    local izNlVj=uubXmhijq(); if not izNlVj then return end
    if not iBoqDf then
        iBoqDf=Instance.new("\80\97\114\116")
        iBoqDf.Anchored=true;iBoqDf.CanCollide=false;iBoqDf.CastShadow=false
        iBoqDf.Shape=Enum.PartType.Ball;iBoqDf.Material=Enum.Material.Neon
        iBoqDf.Color=Color3.new(1,1,1);iBoqDf.Size=izNlVj.Size;iBoqDf.Parent=Workspace
    end
    local CFfBZwMUZ=dOiFsa.Hit.Position-izNlVj.Position
    local VGgGJQCH=Vector3.new(CFfBZwMUZ.X,0,CFfBZwMUZ.Z)
    if VGgGJQCH.Magnitude<0.01 then return end
    VGgGJQCH=VGgGJQCH.Unit
    local FHSAPzaO1=Ray.new(izNlVj.Position,VGgGJQCH*80)
    local _,hitPos=Workspace:FindPartOnRayWithIgnoreList(FHSAPzaO1,{fXkLsbsnV.Character or Instance.new("\77\111\100\101\108"),izNlVj,iBoqDf})
    iBoqDf.CFrame=CFrame.new(hitPos or izNlVj.Position+VGgGJQCH*80)
    iBoqDf.Transparency=0.45
end)

local vvWzaY={}
RunService.RenderStepped:Connect(function()
    for _,b in ipairs(vvWzaY) do pcall(function() b:Destroy() end) end
    vvWzaY={}
    if not S.PocketESP then return end
    local deQlmSJIQ=gfDJcJPvR()
    for _,h in ipairs(deQlmSJIQ) do
        local rdQwJOEiX=Instance.new("\83\101\108\101\99\116\105\111\110\66\111\120")
        rdQwJOEiX.Adornee=h; rdQwJOEiX.Color3=Color3.fromRGB(0,200,255)
        rdQwJOEiX.LineThickness=0.04; rdQwJOEiX.SurfaceTransparency=0.8
        rdQwJOEiX.SurfaceColor3=Color3.fromRGB(0,200,255); rdQwJOEiX.Parent=Workspace
        table.insert(vvWzaY,rdQwJOEiX)
    end
end)

local eNLlpLIp={}
RunService.RenderStepped:Connect(function()
    for _,b in ipairs(eNLlpLIp) do pcall(function() b:Destroy() end) end
    eNLlpLIp={}
    if not S.BallESP then return end
    for _,ball in ipairs(dMDagNDE()) do
        local uzHLuCEu=Instance.new("\66\105\108\108\98\111\97\114\100\71\117\105")
        uzHLuCEu.Adornee=ball; uzHLuCEu.Size=UDim2.new(0,30,0,20); uzHLuCEu.StudsOffset=Vector3.new(0,2,0)
        uzHLuCEu.AlwaysOnTop=true; uzHLuCEu.Parent=Workspace
        local XbAf0C=Instance.new("\84\101\120\116\76\97\98\101\108")
        XbAf0C.Size=UDim2.new(1,0,1,0); XbAf0C.BackgroundTransparency=1
        XbAf0C.Text=ball.Name; XbAf0C.TextColor3=Color3.fromRGB(255,220,100)
        XbAf0C.Font=Enum.Font.GothamBold; XbAf0C.TextSize=12; XbAf0C.Parent=uzHLuCEu
        table.insert(eNLlpLIp,uzHLuCEu)
    end
end)

RunService.Heartbeat:Connect(function()
    if not S.AutoSpin then return end
    local izNlVj=uubXmhijq(); if not izNlVj then return end
    local h=pLAJITi(izNlVj.Position); if not h then return end
    local UHmlDxnrW=izNlVj:FindFirstChildOfClass("\65\110\103\117\108\97\114\86\101\108\111\99\105\116\121")
    if not UHmlDxnrW then
        UHmlDxnrW=Instance.new("\65\110\103\117\108\97\114\86\101\108\111\99\105\116\121")
        UHmlDxnrW.MaxTorque=Vector3.new(1e4,1e4,1e4); UHmlDxnrW.Parent=izNlVj
    end
    local d=(h.Position-izNlVj.Position).Unit
    UHmlDxnrW.AngularVelocity=Vector3.new(d.Z,0,-d.X)*(PXr1PXXF/10)
end)

local pjmSU0A=0
RunService.Heartbeat:Connect(function(dBixYyvN)
    if not S.AntiAFK then return end
    pjmSU0A=pjmSU0A+dBixYyvN
    if pjmSU0A>30 then
        pjmSU0A=0
        local YEUVoMCH=Workspace:FindFirstChildOfClass("\67\97\109\101\114\97")
        if YEUVoMCH then YEUVoMCH.CFrame=YEUVoMCH.CFrame*CFrame.Angles(0,0.001,0) end
    end
end)

RunService.Heartbeat:Connect(function()
    if not S.InfTurn then return end
    for _,v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("\78\117\109\98\101\114\86\97\108\117\101") and v.Name:lower():find("\116\105\109\101") then
            if v.Value > 0 and v.Value < 60 then v.Value=59 end
        end
    end
end)

RunService.Heartbeat:Connect(function()
    if not S.AntiFoul then return end
    local izNlVj=uubXmhijq(); if not izNlVj then return end
    local deQlmSJIQ=gfDJcJPvR()
    for _,h in ipairs(deQlmSJIQ) do
        if (izNlVj.Position-h.Position).Magnitude < 1.2 then
            izNlVj.CFrame=CFrame.new(0, izNlVj.Position.Y, 0)
            local mLZdu1HxY=izNlVj:FindFirstChildOfClass("\66\111\100\121\86\101\108\111\99\105\116\121")
            if mLZdu1HxY then mLZdu1HxY.Velocity=Vector3.zero end
        end
    end
end)

local lnugyfdT=Instance.new("\84\101\120\116\76\97\98\101\108")
lnugyfdT.Size=UDim2.new(0,280,0,34); lnugyfdT.Position=UDim2.new(0.5,-140,1,-55)
lnugyfdT.BackgroundColor3=Color3.fromRGB(14,0,30); lnugyfdT.TextColor3=Color3.fromRGB(190,120,255)
lnugyfdT.Font=Enum.Font.GothamBold; lnugyfdT.TextSize=12
lnugyfdT.Text="\127921\32\32\86\73\78\45\88\32\118\50\46\48\32\76\111\97\100\101\100\32\32\183\32\32\65\110\111\110\121\109\111\117\115\32\71\114\111\117\112"
lnugyfdT.BorderSizePixel=0; lnugyfdT.Parent=fydMu
YALA1(10,lnugyfdT); nvafZOYZI(Color3.fromRGB(90,0,180),1,lnugyfdT)
task.delay(4,function()
    TweenService:Create(lnugyfdT,TweenInfo.new(0.5),{BackgroundTransparency=1,TextTransparency=1}):Play()
    task.delay(0.6,function() lnugyfdT:Destroy() end)
end)

print("\91\86\73\78\45\88\93\32\67\114\97\122\121\32\56\32\66\97\108\108\32\118\50\46\48\32\108\111\97\100\101\100\32\8212\32\65\110\111\110\121\109\111\117\115\32\71\114\111\117\112\32\124\32\100\105\115\99\111\114\100\46\103\103\47\78\66\98\84\103\97\101\121\100\115")

