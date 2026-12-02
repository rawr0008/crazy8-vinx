-- //============================================================
-- //   VIN-X DIAGNOSE TOOL
-- //   Machined by Anonymous Group — discord.gg/NBbTgaeyds
-- //   JALANIN DULU sebelum script utama
-- //   Copy SEMUA output console, kirim ke Anonymous Group
-- //============================================================

local Workspace         = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players           = game:GetService("Players")
local lp = Players.LocalPlayer

-- separator
local function Sep(s) print("\n"..string.rep("=",40)); print("  "..s); print(string.rep("=",40)) end

-- ============================================================
--  1. SEMUA BasePart di Workspace — nama, shape, size, pos, cancollide
-- ============================================================
Sep("1. ALL BASEPARTS IN WORKSPACE")
local partCount = 0
for _, v in ipairs(Workspace:GetDescendants()) do
    if v:IsA("BasePart") then
        partCount = partCount + 1
        local sz = v.Size
        local vol = sz.X * sz.Y * sz.Z
        local shp = "Part"
        pcall(function()
            if v:IsA("Part") then shp = tostring(v.Shape) end
        end)
        print(string.format(
            "[PART] %-30s | Shape:%-10s | Vol:%.3f | Y:%.2f | CC:%s | Anch:%s",
            v.Name, shp,
            vol, v.Position.Y,
            tostring(v.CanCollide), tostring(v.Anchored)
        ))
    end
end
print("Total parts: "..partCount)

-- ============================================================
--  2. SEMUA RemoteEvent & RemoteFunction di ReplicatedStorage + Workspace
-- ============================================================
Sep("2. ALL REMOTES")
local remCount = 0
local function ScanRemotes(root, label)
    for _, v in ipairs(root:GetDescendants()) do
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            print(string.format("[REMOTE] %-12s | %-40s | path: %s",
                v.ClassName, v.Name, v:GetFullName()))
            remCount = remCount + 1
        end
    end
end
pcall(function() ScanRemotes(ReplicatedStorage, "RS") end)
pcall(function() ScanRemotes(Workspace, "WS") end)
print("Total remotes: "..remCount)

-- ============================================================
--  3. SEMUA BindableEvent & BindableFunction
-- ============================================================
Sep("3. ALL BINDABLES")
local function ScanBindables(root)
    for _, v in ipairs(root:GetDescendants()) do
        if v:IsA("BindableEvent") or v:IsA("BindableFunction") then
            print("[BIND] "..v.ClassName.." | "..v:GetFullName())
        end
    end
end
pcall(function() ScanBindables(ReplicatedStorage) end)
pcall(function() ScanBindables(Workspace) end)

-- ============================================================
--  4. CHARACTER & TOOL — cue stick, animasi, humanoid
-- ============================================================
Sep("4. CHARACTER + TOOLS")
local char = lp.Character or lp.CharacterAdded:Wait()
for _, v in ipairs(char:GetDescendants()) do
    print("[CHAR] "..v.ClassName.." | "..v.Name.." | parent: "..v.Parent.Name)
end

-- ============================================================
--  5. PlayerGui — semua Frame/TextButton/ImageButton yang visible
-- ============================================================
Sep("5. PLAYERGUI BUTTONS")
local pg = lp:FindFirstChild("PlayerGui")
if pg then
    for _, v in ipairs(pg:GetDescendants()) do
        if v:IsA("TextButton") or v:IsA("ImageButton") then
            print(string.format("[BTN] %-20s | text:'%s' | vis:%s | abs:%s",
                v.Name,
                (v:IsA("TextButton") and v.Text or "(img)"),
                tostring(v.Visible),
                tostring(v.AbsoluteSize)
            ))
        end
    end
end

-- ============================================================
--  6. WORKSPACE TOP-LEVEL children
-- ============================================================
Sep("6. WORKSPACE TOP-LEVEL")
for _, v in ipairs(Workspace:GetChildren()) do
    print("[WS-TOP] "..v.ClassName.." | "..v.Name)
end

-- ============================================================
--  7. ReplicatedStorage TOP-LEVEL
-- ============================================================
Sep("7. REPLICATED STORAGE TOP-LEVEL")
for _, v in ipairs(ReplicatedStorage:GetChildren()) do
    print("[RS-TOP] "..v.ClassName.." | "..v.Name)
end

-- ============================================================
--  8. LocalScripts yang jalan (cari nama berkaitan pool/ball/cue)
-- ============================================================
Sep("8. LOCALSCRIPTS IN PLAYERGUI")
if pg then
    for _, v in ipairs(pg:GetDescendants()) do
        if v:IsA("LocalScript") or v:IsA("ModuleScript") then
            print("[SCRIPT] "..v.ClassName.." | "..v:GetFullName())
        end
    end
end

Sep("DIAGNOSE SELESAI — copy semua ini kirim ke Anonymous Group")
print("discord.gg/NBbTgaeyds")
-- //============================================================
-- //   Machined by Anonymous Group — discord.gg/NBbTgaeyds
-- //============================================================
