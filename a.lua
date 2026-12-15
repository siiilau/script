--========================================================
--  SILAU V1.0 — KLOUD 12 KARAKTER • OFFLINE • FILE • THEME PREMIUM
--          chat server kembali bawaan Roblox (recolor & hide pesan dihapus)
--  Tab: MOVE/VISUAL • SYSTEM • fitur inti ringan
--  Keybind: G=GUI  LShift=Tengah  F=Moon  R=Hide
--           T=Cahaya  X=Tangga  C=Katak  K×2=Rejoin
--  Chat: /e 1..8 bawaan · /e 9..30 custom
--========================================================
-- FIX: VERSI sebelumnya tidak pernah didefinisikan -> ".. VERSI .." error
-- "attempt to concatenate nil" sehingga script mati saat load di executor.
local VERSI = "V1.0"
local VERSI_TAG = "[SILAU " .. tostring(VERSI) .. "]"
print(VERSI_TAG .. " load mulai...")

-- [0b] HELPER HTTP — game:HttpGet utama, fallback request bawaan executor lain
local function httpGet(url)
  local ok, res = pcall(function() return game:HttpGet(url) end)
  if ok and type(res) == "string" and #res > 0 then return res end
  local req = (type(syn) == "table" and syn.request) or http_request or request
    or (type(http) == "table" and http.request)
  if type(req) == "function" then
    local ok2, res2 = pcall(req, {Url = url, Method = "GET"})
    if ok2 and type(res2) == "string" and #res2 > 0 then return res2 end
    if ok2 and type(res2) == "table" and type(res2.Body) == "string" and #res2.Body > 0 then
      return res2.Body
    end
  end
  return nil
end

local __ABSOLUTE_LOAD_OK__ = xpcall(function()

-- [1] PENGAMAN DASAR ------------------------------------
local RunService = game:GetService("RunService")
if not RunService:IsClient() then
  warn("[Absolute] GAGAL: harus jalan di CLIENT!")
  return
end
if not game:IsLoaded() then
  -- diagSet("menunggu game load...")
  game.Loaded:Wait()
end

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")
local TeleportService  = game:GetService("TeleportService")
local Lighting         = game:GetService("Lighting")
local Workspace        = game:GetService("Workspace")

-- FIX: LocalPlayer adalah PROPERTY Players, bukan child —
-- WaitForChild("LocalPlayer") tidak pernah ketemu (nunggu 15 detik sia-sia).
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
  for _ = 1, 150 do
    LocalPlayer = Players.LocalPlayer
    if LocalPlayer then break end
    task.wait(0.1)
  end
end
if not LocalPlayer then
  warn("[Absolute] GAGAL: LocalPlayer belum ada.")
  -- diagSet("GAGAL: LocalPlayer tidak ada", Color3.fromRGB(239, 68, 68))
  return
end

-- diagSet("cek Terrain...")
local Terrain = Workspace:FindFirstChildOfClass("Terrain") or Workspace:WaitForChild("Terrain", 10)
if not Terrain then
  warn("[Absolute] Terrain tidak ketemu — lanjut tanpa Terrain.")
end

local MY_TOKEN = {}
_G.__ABSOLUTE_TOKEN__ = MY_TOKEN
_G.__ABSOLUTE_MAIN__ = true

-- [1b] GLOBAL ENV AMAN — jangan panggil getgenv() langsung,
-- biar script tidak crash di environment tanpa getgenv (fallback _G)
-- FIX: getgenv() dibungkus pcall — kalau executor error saat memanggilnya,
-- fallback ke _G alih-alih crash.
local GENVS = _G
pcall(function()
  if type(getgenv) == "function" then
    local g = getgenv()
    if type(g) == "table" then GENVS = g end
  end
end)

-- [2] KONFIGURASI ---------------------------------------
local CFG = {
  TOGGLE_KEY      = Enum.KeyCode.G,
  LED_TEXT        = "✦ C A H A Y A ✦",
  SOUND_ON        = false,
  FX_LEVEL        = 1,
  SPEED_MULTIPLIER = 1.0, -- bonus hanya saat mode katak aktif dan sedang berenang
  MOON_TURN_MAX = 12, MOON_SMOOTH = 10,
  SLT_WAKTU   = 0.25, SLT_DOT     = 7, SLT_DOT_Y   = 0.60,
  SWIM_BONUS         = 1.025,
  UI_LEBAR     = 360, UI_TINGGI    = 720,
  UI_SCALE_MIN = 0.45, UI_SCALE_MAX = 1.25,
  SND_PING   = "rbxasset://sounds/electronicpingshort.wav",
  SND_SNAP   = "rbxasset://sounds/snap.mp3",
}

-- Tema premium & elegan: onyx pekat + emas champagne + ivory hangat.
-- Kunci Warna tidak diubah (dipakai di seluruh script), hanya nilainya.
local Warna = {
  Ungu      = Color3.fromRGB(212, 175, 55),   -- emas utama
  Ungu2     = Color3.fromRGB(236, 205, 122),  -- emas terang
  UnguMuda  = Color3.fromRGB(247, 238, 213),  -- ivory keemasan
  Biru      = Color3.fromRGB(168, 148, 96),   -- emas tua (aksen sekunder)
  Biru2     = Color3.fromRGB(196, 178, 130),  -- champagne
  BiruMuda  = Color3.fromRGB(243, 238, 226),
  Hitam     = Color3.fromRGB(10, 10, 14),     -- onyx pekat
  Hitam2    = Color3.fromRGB(17, 17, 23),     -- onyx panel
  Putih     = Color3.fromRGB(255, 255, 255),
  PutihLap  = Color3.fromRGB(248, 246, 241),  -- ivory hangat
  AbuMuda   = Color3.fromRGB(243, 241, 236),
  AbuItem   = Color3.fromRGB(244, 242, 236),
  TeksGelap = Color3.fromRGB(26, 24, 20),
  AbuTeks   = Color3.fromRGB(132, 126, 112),
  AbuGelap  = Color3.fromRGB(158, 152, 138),
  Merah     = Color3.fromRGB(239, 68, 68),
  MerahMuda = Color3.fromRGB(254, 202, 202),
  Hijau     = Color3.fromRGB(16, 185, 129),   -- emerald
  Hijau2    = Color3.fromRGB(5, 150, 105),
  HijauMuda = Color3.fromRGB(187, 247, 208),
  Kuning    = Color3.fromRGB(212, 175, 55),   -- aksen emas
  Oranye    = Color3.fromRGB(194, 120, 53),   -- tembaga
  Gray      = Color3.fromRGB(72, 70, 76),
  Card2     = Color3.fromRGB(28, 28, 35),
}

-- [3] FONT KOMPATIBEL -----------------------------------
local FONT_OK = pcall(function()
  return Font.new("rbxasset://fonts/families/Bangers.json", Enum.FontWeight.Regular)
end)

local fnt
do
  local cache = {}
  fnt = function(k)
    if cache[k] then return cache[k] end
    local v
    if FONT_OK then
      local fam = {
        judul = "rbxasset://fonts/families/Bangers.json",
        bold  = "rbxasset://fonts/families/Montserrat.json",
        semi  = "rbxasset://fonts/families/Montserrat.json",
        med   = "rbxasset://fonts/families/Montserrat.json",
        reg   = "rbxasset://fonts/families/Montserrat.json",
      }
      local wts = {
        judul = Enum.FontWeight.Regular, bold  = Enum.FontWeight.Bold,
        semi  = Enum.FontWeight.SemiBold, med   = Enum.FontWeight.Medium,
        reg   = Enum.FontWeight.Regular,
      }
      v = Font.new(fam[k], wts[k])
    else
      local legacy = {
        judul = Enum.Font.Bangers, bold  = Enum.Font.GothamBold,
        semi  = Enum.Font.GothamSemibold, med   = Enum.Font.GothamMedium,
        reg   = Enum.Font.Gotham,
      }
      v = legacy[k]
    end
    cache[k] = v
    return v
  end
end

-- [4] HELPER --------------------------------------------
local rnd = math.random
pcall(function()
  math.randomseed(os.time() + math.floor((os.clock() % 1) * 100000))
end)

local function buat(class, props, parent)
  local obj = Instance.new(class)
  local isTextClass = (class == "TextLabel" or class == "TextButton" or class == "TextBox")
  for k, v in pairs(props) do
    if k == "FontFace" and isTextClass and not FONT_OK then
      obj.Font = v
    else
      obj[k] = v
    end
  end
  obj.Parent = parent
  return obj
end

local function tween(obj, info, props)
  local t = TweenService:Create(obj, info, props)
  t:Play()
  return t
end

local function angkaDari(teks)
  local v = tostring(teks):gsub(",", ".")
  return tonumber((v:gsub("[^%d%.]", "")))
end

local function clamp2(v) return math.floor(v * 100 + 0.5) / 100 end

local function fmtNum(v)
  v = clamp2(v)
  if v % 1 == 0 then return tostring(math.floor(v)) end
  local s = string.format("%.2f", v)
  s = s:gsub("0+$", "")
  s = s:gsub("%.$", "")
  return s
end

-- diagSet("dasar OK — siapkan helper GUI...")

-- [5] REGISTRY KONEKSI ----------------------------------
local semuaKoneksi = {}
local function catat(conn)
  table.insert(semuaKoneksi, conn)
  return conn
end

local State = { Removed = false }
local Original = {}
local Setters, Switches = {}, {}
local effGradients, effTweens = {}, {}
local setFeature, togglePanel, rejoin, unloadScript, RayfieldUI
local RFelems = {}  -- elemen toggle/slider Rayfield per fitur (sinkron status)
local applySpeed
local lightConn
local toast
local tabBtns, kontenTabs, setTab
local kontenMove, scrollMove
local kontenSistem, scrollSistem

setFeature = function(name, v, silent)
  local f = Setters[name]
  if f then f(v, silent) end
end

local function getChar() return LocalPlayer.Character end
local function getHum()
  local c = getChar()
  return c and c:FindFirstChildOfClass("Humanoid")
end

-- cache hum/hrp per karakter: hindari FindFirstChild tiap frame di shiftlock/moonwalk/tengah.
local cachedHum, cachedHrp
local function refreshCharCache()
  local c = getChar()
  cachedHum = c and c:FindFirstChildOfClass("Humanoid")
  cachedHrp = c and c:FindFirstChild("HumanoidRootPart")
end
catat(LocalPlayer.CharacterAdded:Connect(function() task.defer(refreshCharCache) end))
if LocalPlayer.Character then task.defer(refreshCharCache) end

-- [7] EFEK LED & UI HELPER ------------------------------
local function ledSweep(inst, base, bandA, bandB, dur)
  local g = buat("UIGradient", {
    Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0.00, base),
      ColorSequenceKeypoint.new(0.40, base),
      ColorSequenceKeypoint.new(0.47, bandA),
      ColorSequenceKeypoint.new(0.54, bandB),
      ColorSequenceKeypoint.new(0.61, base),
      ColorSequenceKeypoint.new(1.00, base),
    }),
    Offset = Vector2.new(-1, 0),
  }, inst)
  local tw = tween(g, TweenInfo.new(dur or 2.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
    {Offset = Vector2.new(1, 0)})
  table.insert(effGradients, g)
  table.insert(effTweens, tw)
  return g
end

local function cycleColor(obj, prop, colors, interval)
  task.spawn(function()
    local i = 1
    while obj.Parent do
      tween(obj, TweenInfo.new(interval * 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {[prop] = colors[i]})
      task.wait(interval)
      if not obj.Parent then break end
      i = i % #colors + 1
    end
  end)
end

local function buatDraggable(handle, target, onClickIfClick)
  local dragging, dragStart, startPos, jarak = false, nil, nil, 0
  catat(handle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
      dragging, dragStart, startPos, jarak = true, input.Position, target.Position, 0
    end
  end))
  catat(handle.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
      if dragging and onClickIfClick and jarak < 6 then onClickIfClick() end
      dragging = false
    end
  end))
  catat(UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
      local delta = input.Position - dragStart
      jarak = math.abs(delta.X) + math.abs(delta.Y)
      target.Position = UDim2.new(
        startPos.X.Scale, math.round(startPos.X.Offset + delta.X),
        startPos.Y.Scale, math.round(startPos.Y.Offset + delta.Y)
      )
    end
  end))
end

local function ripple(btn, warna)
  btn.ClipsDescendants = true
  local c = buat("Frame", {
    Name = "NoFade",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.fromOffset(8, 8),
    BackgroundColor3 = warna or Warna.Putih,
    BackgroundTransparency = 0.5,
    BorderSizePixel = 0,
  }, btn)
  buat("UICorner", {CornerRadius = UDim.new(1, 0)}, c)
  local target = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 2.4
  tween(c, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    {Size = UDim2.fromOffset(target, target), BackgroundTransparency = 1})
  task.delay(0.5, function() c:Destroy() end)
end

local function efekTombol(btn, skalaHover)
  local s = buat("UIScale", {Scale = 1}, btn)
  local target = skalaHover or 1.06
  btn.MouseEnter:Connect(function()
    tween(s, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = target})
  end)
  btn.MouseLeave:Connect(function()
    tween(s, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1})
  end)
  btn.MouseButton1Down:Connect(function()
    tween(s, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = target * 0.9})
  end)
  btn.MouseButton1Up:Connect(function()
    tween(s, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = target})
  end)
end

-- [8] SCREENGUI -----------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AbsoluteMain"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 9999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() screenGui.OnTopOfCoreBlur = true end)

local kandidatParent = {}
pcall(function()
  if gethui then
    local hui = gethui()
    if hui then table.insert(kandidatParent, hui) end
  end
end)
pcall(function() table.insert(kandidatParent, game:GetService("CoreGui")) end)
pcall(function()
  local pg = LocalPlayer:WaitForChild("PlayerGui", 5)
  if pg then table.insert(kandidatParent, pg) end
end)

for _, t in ipairs(kandidatParent) do
  pcall(function()
    local lama = t:FindFirstChild("AbsoluteMain")
    if lama then lama:Destroy() end
  end)
end

local terpasang = false
for _, t in ipairs(kandidatParent) do
  local ok = pcall(function() screenGui.Parent = t end)
  if ok and screenGui.Parent == t then
    terpasang = true
    break
  end
end

if not terpasang then
  warn("[Absolute] GAGAL: tidak bisa memasang GUI.")
  return
end

local function bunyi(id, vol, pitch)
  if not CFG.SOUND_ON then return end
  local s = Instance.new("Sound")
  s.SoundId = id
  s.Volume = vol or 0.35
  s.PlaybackSpeed = pitch or 1
  s.Parent = screenGui
  s:Play()
  task.delay(3, function() s:Destroy() end)
end

-- [9] BANGUN UI: ROOT + OUTER + PANEL -------------------
local root = buat("Frame", {
  Size = UDim2.fromOffset(CFG.UI_LEBAR, CFG.UI_TINGGI),
  Position = UDim2.new(0.5, 0, 0.10, 0),
  AnchorPoint = Vector2.new(0.5, 0),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  Visible = false,
}, screenGui)

local panelScale = buat("UIScale", {Scale = 1}, root)
local fitScale = buat("UIScale", {Scale = 1}, root)

local function fitPanel()
  local cam = Workspace.CurrentCamera
  local vp = cam and cam.ViewportSize
  if not vp or vp.X <= 0 or vp.Y <= 0 then return end
  local s = math.min(
    (vp.X - 16) / CFG.UI_LEBAR,
    (vp.Y * 0.90 - 6) / CFG.UI_TINGGI
  )
  fitScale.Scale = math.clamp(s, CFG.UI_SCALE_MIN, CFG.UI_SCALE_MAX)
end

local camConn
local function ikatKamera()
  if camConn then camConn:Disconnect() camConn = nil end
  local cam = Workspace.CurrentCamera
  if cam then
    camConn = catat(cam:GetPropertyChangedSignal("ViewportSize"):Connect(fitPanel))
    fitPanel()
  end
end

catat(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(ikatKamera))
ikatKamera()

local outer = buat("Frame", {
  Size = UDim2.new(1, 0, 1, 0),
  BackgroundColor3 = Warna.Hitam,
  BorderSizePixel = 0,
}, root)
buat("UICorner", {CornerRadius = UDim.new(0, 16)}, outer)

local borderStroke = buat("UIStroke", {Color = Warna.Ungu, Thickness = 3}, outer)
local borderGrad = buat("UIGradient", {
  Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Warna.Ungu),
    ColorSequenceKeypoint.new(0.25, Warna.Biru),
    ColorSequenceKeypoint.new(0.50, Warna.Ungu2),
    ColorSequenceKeypoint.new(0.75, Warna.Biru2),
    ColorSequenceKeypoint.new(1.00, Warna.Ungu),
  }),
}, borderStroke)
table.insert(effTweens, tween(borderGrad, TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {Rotation = 360}))

local ring2Stroke = buat("UIStroke", {Color = Warna.Putih, Thickness = 1, Transparency = 0.45}, outer)
local ring2Grad = buat("UIGradient", {Color = ColorSequence.new(Warna.Ungu2, Warna.Biru2)}, ring2Stroke)
table.insert(effTweens, tween(ring2Grad, TweenInfo.new(3.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {Rotation = -360}))

local panel = buat("Frame", {
  Size = UDim2.new(1, -10, 1, -10),
  Position = UDim2.new(0, 5, 0, 5),
  BackgroundColor3 = Warna.PutihLap,
  BorderSizePixel = 0,
  Active = true,
}, outer)
buat("UICorner", {CornerRadius = UDim.new(0, 11)}, panel)
buat("UIStroke", {Color = Warna.UnguMuda, Thickness = 1, Transparency = 0.35}, panel)
ledSweep(panel, Warna.PutihLap, Warna.Putih, Warna.BiruMuda, 5)

local partBox = buat("Frame", {
  Name = "NoFade",
  Position = UDim2.new(0, 4, 0, 50),
  Size = UDim2.new(1, -8, 1, -84),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  ClipsDescendants = true,
}, panel)

local header = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 46),
  BackgroundColor3 = Warna.Hitam2,
  BorderSizePixel = 0,
  Active = true,
}, panel)
buat("UICorner", {CornerRadius = UDim.new(0, 11)}, header)

-- Move frame: klik kiri tahan pada header. Resize: tahan sudut dengan panah diagonal.
local resizeState = nil
local function pasangResizeHandle(nama, anchor, pos, sx, sy)
  local h = buat("TextButton", {
    Name = "Resize_" .. nama, AnchorPoint = anchor, Position = pos,
    Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1,
    BorderSizePixel = 0, Text = (sx * sy > 0) and "⤢" or "⤡",
    TextColor3 = Warna.Ungu2, TextSize = 18, ZIndex = 20, AutoButtonColor = false,
  }, root)
  h.MouseButton1Down:Connect(function()
    local pos0 = root.Position
    local size0 = root.AbsoluteSize
    resizeState = {start = UserInputService:GetMouseLocation(), size = size0, pos = pos0, sx = sx, sy = sy}
  end)
  h.MouseButton1Up:Connect(function() resizeState = nil end)
  return h
end
pasangResizeHandle("KananBawah", Vector2.new(1, 1), UDim2.new(1, 0, 1, 0), 1, 1)
pasangResizeHandle("KiriBawah", Vector2.new(0, 1), UDim2.new(0, 0, 1, 0), -1, 1)
pasangResizeHandle("KananAtas", Vector2.new(1, 0), UDim2.new(1, 0, 0, 0), 1, -1)
pasangResizeHandle("KiriAtas", Vector2.new(0, 0), UDim2.new(0, 0, 0, 0), -1, -1)
catat(UserInputService.InputChanged:Connect(function(input)
  -- FIX: dukung Touch supaya resize jalan juga di HP (executor mobile)
  if not resizeState or (input.UserInputType ~= Enum.UserInputType.MouseMovement
  and input.UserInputType ~= Enum.UserInputType.Touch) then return end
  local d = UserInputService:GetMouseLocation() - resizeState.start
  local w = math.clamp(resizeState.size.X + d.X * resizeState.sx, 280, 620)
  local h = math.clamp(resizeState.size.Y + d.Y * resizeState.sy, 400, 900)
  local dx = (w - resizeState.size.X) * (resizeState.sx < 0 and -0.5 or 0.5)
  local dy = (h - resizeState.size.Y) * (resizeState.sy < 0 and -0.5 or 0.5)
  root.Size = UDim2.fromOffset(w, h)
  root.Position = UDim2.new(resizeState.pos.X.Scale, resizeState.pos.X.Offset + dx,
    resizeState.pos.Y.Scale, resizeState.pos.Y.Offset + dy)
end))
catat(UserInputService.InputEnded:Connect(function(input)
  if input.UserInputType == Enum.UserInputType.MouseButton1 then resizeState = nil end
end))
buat("Frame", {
  Size = UDim2.new(1, 0, 0, 11),
  Position = UDim2.new(0, 0, 0, 35),
  BackgroundColor3 = Warna.Hitam2,
  BorderSizePixel = 0,
}, panel)

local title = buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 12, 0, 0),
  Size = UDim2.new(1, -104, 1, 0),
  FontFace = fnt("judul"),
  Text = "✦ SILAU " .. VERSI .. " ✦",
  TextColor3 = Warna.Putih,
  TextSize = 22,
  TextXAlignment = Enum.TextXAlignment.Left,
}, header)
ledSweep(title, Warna.Putih, Warna.Ungu2, Warna.Biru2, 2.2)

local titleGlow = buat("UIStroke", {Name = "NoFade", Color = Warna.Ungu2, Thickness = 1, Transparency = 0.5}, title)

local minBtn = buat("TextButton", {
  Size = UDim2.fromOffset(28, 28),
  Position = UDim2.new(1, -40, 0.5, -14),
  BackgroundColor3 = Warna.Hitam,
  BorderSizePixel = 0,
  FontFace = fnt("bold"),
  Text = "–",
  TextColor3 = Warna.Putih,
  TextSize = 18,
  AutoButtonColor = false,
}, header)
buat("UICorner", {CornerRadius = UDim.new(0, 9)}, minBtn)
buat("UIStroke", {Color = Warna.Ungu, Thickness = 1, Transparency = 0.3}, minBtn)

local accent = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 2),
  Position = UDim2.new(0, 0, 0, 46),
  BorderSizePixel = 0,
}, panel)
ledSweep(accent, Warna.Biru, Warna.Putih, Warna.Ungu2, 2.6)

-- [13] TAB BAR ------------------------------------------
local function buildUI()
  tabBtns = {}
  local tabLabels = {"MOVE / VISUAL", "SYSTEM"}
  local tabColors = {Warna.Ungu2, Warna.Hijau2}
  kontenTabs = {}
  for i, lbl in ipairs(tabLabels) do
    local tab = buat("TextButton", {
      Size = UDim2.new(1 / #tabLabels, -4, 0, 24),
      Position = UDim2.new((i - 1) * (1 / #tabLabels), 2, 0, 50),
      BackgroundColor3 = (i == 1) and tabColors[i] or Warna.AbuMuda,
      BorderSizePixel = 0,
      FontFace = fnt("bold"),
      Text = lbl,
      TextWrapped = true,
      TextColor3 = (i == 1) and Warna.Putih or Warna.AbuTeks,
      TextScaled = true,
      AutoButtonColor = false,
    }, panel)
    buat("UICorner", {CornerRadius = UDim.new(0, 6)}, tab)
    buat("UITextSizeConstraint", {MaxTextSize = 11}, tab)
    efekTombol(tab, 1.04)
    table.insert(tabBtns, tab)
  end

  setTab = function(n)
    for i, t in ipairs(tabBtns) do
      local aktif = (i == n)
      t.BackgroundColor3 = aktif and tabColors[i] or Warna.AbuMuda
      t.TextColor3 = aktif and Warna.Putih or Warna.AbuTeks
    end
    for i, k in ipairs(kontenTabs) do
      k.Visible = (i == n)
    end
    bunyi(CFG.SND_PING, 0.2, 1.0 + 0.1 * n)
  end

  for i, t in ipairs(tabBtns) do
    local idx = i
    t.MouseButton1Click:Connect(function()
      ripple(t, Warna.Putih)
      setTab(idx)
    end)
  end

  -- [14] TAB 1: MOVEMENT & VISUAL ---------------------
  kontenMove = buat("Frame", {
    Position = UDim2.new(0, 0, 0, 80),
    Size = UDim2.new(1, 0, 1, -110),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
  }, panel)
  table.insert(kontenTabs, kontenMove)

  scrollMove = buat("ScrollingFrame", {
    Position = UDim2.new(0, 12, 0, 2),
    Size = UDim2.new(1, -24, 1, -6),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Warna.Ungu,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
  }, kontenMove)
  buat("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, scrollMove)

  local sOrder = 0
  local function nextOrder() sOrder += 1 return sOrder end

  local function buatHeader(parent, text)
    return buat("TextLabel", {
      BackgroundTransparency = 1,
      Size = UDim2.new(1, 0, 0, 18),
      FontFace = fnt("bold"),
      TextSize = 12,
      TextColor3 = Warna.Ungu,
      TextXAlignment = Enum.TextXAlignment.Left,
      Text = "▎" .. string.upper(text),
      LayoutOrder = nextOrder(),
    }, parent)
  end

  local function buatToggleRow(parent, labelText, keyText, featureName)
    local row = buat("Frame", {
      BackgroundColor3 = Warna.AbuItem,
      Size = UDim2.new(1, 0, 0, 32),
      LayoutOrder = nextOrder(),
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    local label = buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 10, 0, 0),
      Size = UDim2.new(1, -110, 1, 0),
      FontFace = fnt("med"),
      TextSize = 13,
      TextColor3 = Warna.TeksGelap,
      TextXAlignment = Enum.TextXAlignment.Left,
      TextTruncate = Enum.TextTruncate.AtEnd,
      Text = labelText,
    }, row)
    if keyText then
      local cw = math.max(24, 14 + #keyText * 8)
      local chip = buat("TextLabel", {
        BackgroundColor3 = Warna.Card2,
        Size = UDim2.new(0, cw, 0, 20),
        Position = UDim2.new(1, -58 - cw, 0.5, -10),
        FontFace = fnt("bold"),
        TextSize = 12,
        TextColor3 = Warna.AbuGelap,
        Text = keyText,
      }, row)
      buat("UICorner", {CornerRadius = UDim.new(0, 6)}, chip)
    end
    local sw = buat("TextButton", {
      BackgroundColor3 = Warna.Hitam,
      Size = UDim2.new(0, 40, 0, 20),
      Position = UDim2.new(1, -50, 0.5, -10),
      Text = "",
      AutoButtonColor = false,
    }, row)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, sw)
    local knob = buat("Frame", {
      BackgroundColor3 = Color3.fromRGB(235, 235, 240),
      Size = UDim2.new(0, 14, 0, 14),
      Position = UDim2.new(0, 3, 0.5, -7),
    }, sw)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, knob)
    local api = {}
    function api.set(on)
      tween(sw, TweenInfo.new(0.15), {BackgroundColor3 = on and Warna.Hijau or Warna.Hitam})
      tween(knob, TweenInfo.new(0.15), {
        Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
      })
    end
    Switches[featureName] = api
    api.set(State[featureName .. "On"])
    sw.MouseButton1Click:Connect(function()
      setFeature(featureName, not State[featureName .. "On"])
    end)
    return row, label
  end

  local function buatSliderRow(parent, labelText, minVal, maxVal, defaultVal, onChange)
    local row = buat("Frame", {
      BackgroundColor3 = Warna.AbuItem,
      Size = UDim2.new(1, 0, 0, 40),
      LayoutOrder = nextOrder(),
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    local label = buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 10, 0, 4),
      Size = UDim2.new(1, -20, 0, 16),
      FontFace = fnt("med"),
      TextSize = 12,
      TextColor3 = Warna.TeksGelap,
      TextXAlignment = Enum.TextXAlignment.Left,
      Text = labelText,
    }, row)
    local track = buat("Frame", {
      BackgroundColor3 = Warna.Card2,
      Size = UDim2.new(1, -20, 0, 6),
      Position = UDim2.new(0, 10, 0, 26),
      BorderSizePixel = 0,
    }, row)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
    local fill = buat("Frame", {
      BackgroundColor3 = Warna.Ungu,
      Size = UDim2.new(0, 0, 1, 0),
      BorderSizePixel = 0,
    }, track)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    local knob = buat("TextButton", {
      BackgroundColor3 = Color3.fromRGB(235, 235, 240),
      Size = UDim2.new(0, 14, 0, 14),
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.new(0, 0, 0.5, 0),
      Text = "",
      AutoButtonColor = false,
    }, track)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

    local function apply(v)
      v = math.clamp(v, minVal, maxVal)
      v = math.floor(v * 10 + 0.5) / 10
      v = math.clamp(v, minVal, maxVal)
      local pct = (maxVal == minVal) and 0 or (v - minVal) / (maxVal - minVal)
      fill.Size = UDim2.new(pct, 0, 1, 0)
      knob.Position = UDim2.new(pct, 0, 0.5, 0)
      label.Text = labelText .. ": " .. string.format("%.1f", v):gsub("%.", ",") .. "%"
      onChange(v)
    end

    local dragging = false
    local function setFromInput(input)
      local x = input.Position.X - track.AbsolutePosition.X
      local w = track.AbsoluteSize.X
      local pct = math.clamp(x / math.max(w, 1), 0, 1)
      apply(minVal + pct * (maxVal - minVal))
    end
    local function onBegin(input)
      if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        return true
      end
      return false
    end
    knob.InputBegan:Connect(function(input)
      if onBegin(input) then dragging = true end
    end)
    track.InputBegan:Connect(function(input)
      if onBegin(input) then setFromInput(input); dragging = true end
    end)
    catat(UserInputService.InputChanged:Connect(function(input)
      if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        setFromInput(input)
      end
    end))
    catat(UserInputService.InputEnded:Connect(function(input)
      if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        dragging = false
      end
    end))

    apply(defaultVal)
    return row
  end

  local function buatToggleSliderRow(parent, labelText, featureName, keyText, minVal, maxVal, defaultVal, onChange)
    local row = buat("Frame", {
      BackgroundColor3 = Warna.AbuItem,
      Size = UDim2.new(1, 0, 0, 44),
      LayoutOrder = nextOrder(),
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 8)}, row)

    local function fmtPct(v)
      local s = string.format("%.1f", math.abs(v)):gsub("%.", ",")
      if minVal < 0 then
        if v > 0.0001 then return "+" .. s .. "%"
        elseif v < -0.0001 then return "-" .. s .. "%"
        else return s .. "%" end
      else
        return s .. "%"
      end
    end

    local label = buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 10, 0, 3),
      Size = UDim2.new(1, -20, 0, 15),
      FontFace = fnt("med"),
      TextSize = 12,
      TextColor3 = Warna.TeksGelap,
      TextXAlignment = Enum.TextXAlignment.Left,
      Text = labelText,
    }, row)

    if keyText then
      local cw = math.max(24, 14 + #keyText * 8)
      local chip = buat("TextLabel", {
        BackgroundColor3 = Warna.Card2,
        Size = UDim2.new(0, cw, 0, 14),
        Position = UDim2.new(1, -10 - cw, 0, 3),
        FontFace = fnt("bold"),
        TextSize = 11,
        TextColor3 = Warna.AbuGelap,
        Text = keyText,
      }, row)
      buat("UICorner", {CornerRadius = UDim.new(0, 6)}, chip)
    end

    local track = buat("Frame", {
      BackgroundColor3 = Warna.Card2,
      Size = UDim2.new(1, -70, 0, 8),
      Position = UDim2.new(0, 10, 0, 28),
      BorderSizePixel = 0,
    }, row)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
    local fill = buat("Frame", {
      BackgroundColor3 = Warna.Ungu,
      Size = UDim2.new(0, 0, 1, 0),
      BorderSizePixel = 0,
    }, track)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    local knob = buat("TextButton", {
      BackgroundColor3 = Color3.fromRGB(235, 235, 240),
      Size = UDim2.new(0, 14, 0, 14),
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.new(0.5, 0, 0.5, 0),
      Text = "",
      AutoButtonColor = false,
    }, track)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

    local sw = buat("TextButton", {
      BackgroundColor3 = Warna.Gray,
      Size = UDim2.new(0, 40, 0, 20),
      Position = UDim2.new(1, -50, 0, 22),
      Text = "",
      AutoButtonColor = false,
    }, row)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, sw)
    local sknob = buat("Frame", {
      BackgroundColor3 = Color3.fromRGB(235, 235, 240),
      Size = UDim2.new(0, 14, 0, 14),
      Position = UDim2.new(0, 3, 0.5, -7),
    }, sw)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, sknob)

    local val = defaultVal
    local function valText()
      return labelText .. ": " .. fmtPct(val)
    end

    local function applyValue(v)
      v = math.clamp(v, minVal, maxVal)
      v = math.floor(v * 10 + 0.5) / 10
      v = math.clamp(v, minVal, maxVal)
      val = v
      local pct = (maxVal == minVal) and 0 or (v - minVal) / (maxVal - minVal)
      fill.Size = UDim2.new(pct, 0, 1, 0)
      knob.Position = UDim2.new(pct, 0, 0.5, 0)
      if State[featureName .. "On"] then
        label.Text = valText()
      end
      onChange(v)
    end

    local api = {}
    function api.set(on)
      tween(sw, TweenInfo.new(0.15), {BackgroundColor3 = on and Warna.Hijau or Warna.Gray})
      tween(sknob, TweenInfo.new(0.15), {
        Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
      })
      fill.BackgroundColor3 = on and Warna.Ungu or Warna.Gray
      label.Text = on and valText() or (labelText .. ": OFF")
    end
    Switches[featureName] = api

    local dragging = false
    local function setFromInput(input)
      local x = input.Position.X - track.AbsolutePosition.X
      local w = track.AbsoluteSize.X
      local pct = math.clamp(x / math.max(w, 1), 0, 1)
      applyValue(minVal + pct * (maxVal - minVal))
    end
    local function onBegin(input)
      return input.UserInputType == Enum.UserInputType.MouseButton1
          or input.UserInputType == Enum.UserInputType.Touch
    end
    knob.InputBegan:Connect(function(input)
      if onBegin(input) then dragging = true end
    end)
    track.InputBegan:Connect(function(input)
      if onBegin(input) then setFromInput(input); dragging = true end
    end)
    catat(UserInputService.InputChanged:Connect(function(input)
      if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
          or input.UserInputType == Enum.UserInputType.Touch) then
        setFromInput(input)
      end
    end))
    catat(UserInputService.InputEnded:Connect(function(input)
      if dragging and onBegin(input) then dragging = false end
    end))
    sw.MouseButton1Click:Connect(function()
      setFeature(featureName, not State[featureName .. "On"])
    end)

    applyValue(defaultVal)
    api.set(State[featureName .. "On"])
    return row
  end

  local function buatStepperRow(parent, labelText, getV, setV)
    local row = buat("Frame", {
      BackgroundColor3 = Warna.AbuItem,
      Size = UDim2.new(1, 0, 0, 30),
      LayoutOrder = nextOrder(),
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    if labelText then
      buat("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(0, 100, 1, 0),
        FontFace = fnt("med"),
        TextSize = 12,
        TextColor3 = Warna.TeksGelap,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = labelText,
      }, row)
    end
    local minus = buat("TextButton", {
      BackgroundColor3 = Warna.Card2,
      Size = UDim2.new(0, 32, 0, 22),
      Position = UDim2.new(0, labelText and 110 or 8, 0.5, -11),
      FontFace = fnt("bold"),
      TextSize = 16,
      TextColor3 = Warna.Putih,
      Text = "-",
      AutoButtonColor = false,
    }, row)
    buat("UICorner", {CornerRadius = UDim.new(0, 6)}, minus)
    local box = buat("TextBox", {
      BackgroundColor3 = Warna.Hitam2,
      Size = UDim2.new(1, labelText and -192 or -92, 0, 22),
      Position = UDim2.new(0, labelText and 148 or 46, 0.5, -11),
      FontFace = fnt("reg"),
      TextSize = 14,
      TextColor3 = Warna.Putih,
      Text = fmtNum(getV()),
      ClearTextOnFocus = false,
    }, row)
    buat("UICorner", {CornerRadius = UDim.new(0, 6)}, box)
    local plus = buat("TextButton", {
      BackgroundColor3 = Warna.Card2,
      Size = UDim2.new(0, 32, 0, 22),
      Position = UDim2.new(1, -40, 0.5, -11),
      FontFace = fnt("bold"),
      TextSize = 16,
      TextColor3 = Warna.Putih,
      Text = "+",
      AutoButtonColor = false,
    }, row)
    buat("UICorner", {CornerRadius = UDim.new(0, 6)}, plus)
    local function refresh() box.Text = fmtNum(getV()) end
    local function notifChange()
      if labelText then
        toast(labelText .. ": " .. fmtNum(getV()), Warna.Biru)
      end
    end
    minus.MouseButton1Click:Connect(function() setV(clamp2(getV() - 0.25)); refresh(); notifChange() end)
    plus.MouseButton1Click:Connect(function() setV(clamp2(getV() + 0.25)); refresh(); notifChange() end)
    box.FocusLost:Connect(function()
      local n = angkaDari(box.Text)
      if n then setV(clamp2(math.clamp(n, 0, 1000))) end
      refresh()
      notifChange()
    end)
    return refresh
  end

  local function buatActionRow(parent, text, color, callback)
    local btn = buat("TextButton", {
      BackgroundColor3 = color,
      Size = UDim2.new(1, 0, 0, 30),
      LayoutOrder = nextOrder(),
      FontFace = fnt("bold"),
      TextSize = 13,
      TextColor3 = Warna.Putih,
      Text = text,
      AutoButtonColor = false,
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 8)}, btn)
    btn.MouseButton1Click:Connect(callback)
    efekTombol(btn, 1.03)
    return btn
  end

  -- init State
  State.KatakOn = false
  State.IsSwimming = false
  State.ItemLightOn = false
  State.HideOn  = false
  State.LightOn = false
  State.MoonOn  = false
  State.TengahOn = false
  State.TanggaOn    = false
  State.TanggaThick = 3
  State.TaliThick   = 50       -- ikut slider gabungan: 3% tangga = 50% tali
  State.PapanThick  = 5
  State.BatuThick   = 5

  lightConn = nil

  buatHeader(scrollMove, "Player")
  buatToggleRow(scrollMove, "Mode Katak (Renang Tegak)", "C", "Katak")
  buatToggleRow(scrollMove, "Shiftlock Tengah", "Shift", "Tengah")
  buatToggleRow(scrollMove, "Moonwalk", "F", "Moon")
  buatHeader(scrollMove, "Visual")
  buatToggleRow(scrollMove, "Hide Player + Kendaraan", "R", "Hide")
  buatToggleRow(scrollMove, "Hide Cahaya Item", nil, "ItemLight")
  buatToggleRow(scrollMove, "Cahaya Auto (siang/malam)", "T", "Light")
  buatToggleRow(scrollMove, "Tangga/Tali/Papan/Batu", "X", "Tangga")
  -- 1 slider gabungan Tangga + Tali: nilai = % tangga, tali otomatis x 50/3
  -- (0,5%->8,33%, 1%->16,67%, 2%->33,33%, 3%->50%, 5%->83,33%).
  -- Papan & Batu tanpa slider, pakai nilai tetap (State.PapanThick / State.BatuThick).
  buatSliderRow(scrollMove, "Tangga & Tali", 0.5, 5, 3, function(pct)
    setFeature("TanggaThick", pct)
    setFeature("TaliThick", pct * 50 / 3)
  end)
  -- [15] TAB SYSTEM ----------------------------------
  kontenSistem = buat("Frame", {
    Position = UDim2.new(0, 0, 0, 80),
    Size = UDim2.new(1, 0, 1, -110),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
  }, panel)
  scrollSistem = buat("ScrollingFrame", {
    Position = UDim2.new(0, 12, 0, 2),
    Size = UDim2.new(1, -24, 1, -6),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Warna.Ungu,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
  }, kontenSistem)
  buat("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, scrollSistem)

  -- SYSTEM tab content
  buatHeader(scrollSistem, "Info")
  local infoUser = buat("TextLabel", {
    BackgroundColor3 = Warna.AbuItem,
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    FontFace = fnt("med"),
    TextSize = 12,
    TextColor3 = Warna.TeksGelap,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
    Text = "✦ SILAU " .. VERSI .. "\n"
      .. "👤 User: " .. tostring(LocalPlayer.Name) .. " (" .. tostring(LocalPlayer.DisplayName) .. ")\n"
      .. "💻 Device: " .. (UserInputService.TouchEnabled and not UserInputService.MouseEnabled
      and "HP" or "PC"),
    LayoutOrder = nextOrder(),
  }, scrollSistem)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, infoUser)
  buat("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingRight = UDim.new(0, 8)}, infoUser)

  do
    local executorTeks = "tidak dikenal"
    pcall(function()
      if type(identifyexecutor) == "function" then
        executorTeks = tostring(identifyexecutor())
      elseif type(getexecutorname) == "function" then
        executorTeks = tostring(getexecutorname())
      end
    end)
    infoUser.Text = infoUser.Text .. "\n🔧 Executor: " .. executorTeks
  end

  table.insert(kontenTabs, kontenSistem)
end -- akhir buildUI()

buildUI()

-- [17] FOOTER + LED (ringan, tanpa marquee loop) --------
local function buildFX()
  local footer = buat("Frame", {
    Size = UDim2.new(1, 0, 0, 30),
    Position = UDim2.new(0, 0, 1, -30),
    BackgroundColor3 = Warna.Hitam2,
    BorderSizePixel = 0,
  }, panel)
  buat("UICorner", {CornerRadius = UDim.new(0, 11)}, footer)
  buat("Frame", {
    Size = UDim2.new(1, 0, 0, 11),
    Position = UDim2.new(0, 0, 1, -41),
    BackgroundColor3 = Warna.Hitam2,
    BorderSizePixel = 0,
  }, panel)
  ledSweep(footer, Warna.Hitam2, Warna.Ungu, Warna.Biru, 3.2)
  buatDraggable(footer, root) -- Move hanya dari frame bawah

  -- bracket pojok STATIS
  local function bracket(ax, ay, px, py, warna)
    local bar1 = buat("Frame", {Name = "NoFade", AnchorPoint = Vector2.new(ax, ay),
      Position = UDim2.new(px, ax == 1 and -8 or 8, py, ay == 1 and -8 or 8),
      Size = UDim2.fromOffset(14, 3), BackgroundColor3 = warna, BorderSizePixel = 0, ZIndex = 3}, outer)
    local bar2 = buat("Frame", {Name = "NoFade", AnchorPoint = Vector2.new(ax, ay),
      Position = UDim2.new(px, ax == 1 and -3 or 3, py, ay == 1 and -3 or 3),
      Size = UDim2.fromOffset(3, 14), BackgroundColor3 = warna, BorderSizePixel = 0, ZIndex = 3}, outer)
    return {bar1, bar2}
  end
  bracket(0, 0, 0, 0, Warna.Ungu2)
  bracket(1, 0, 1, 0, Warna.Biru2)
  bracket(0, 1, 0, 1, Warna.Biru2)
  bracket(1, 1, 1, 1, Warna.Ungu2)
end

buildFX()
-- diagSet("efek OK — pasang logika fitur...")

-- [20] TOAST --------------------------------------------
local notifHolder = buat("Frame", {
  Name = "NotifHolder",
  AnchorPoint = Vector2.new(1, 0),
  Position = UDim2.new(1, -10, 0, 10),
  Size = UDim2.fromOffset(280, 400),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  ZIndex = 980,
}, screenGui)
buat("UIListLayout", {
  Padding = UDim.new(0, 6),
  SortOrder = Enum.SortOrder.LayoutOrder,
  HorizontalAlignment = Enum.HorizontalAlignment.Right,
  VerticalAlignment = Enum.VerticalAlignment.Top,
}, notifHolder)

local notifCounter = 0
toast = function(teks, aksen)
  local msg = tostring(teks or "")
  -- FIX: filter lama (hanya pesan berisi "kode/impor/simpan/file" yang lolos)
  -- membuat SEMUA notifikasi fitur & prompt Rejoin (K×2) tidak pernah muncul.
  notifCounter += 1
  local t = buat("Frame", {
    Name = "NoFade",
    AnchorPoint = Vector2.new(1, 0),
    Size = UDim2.fromOffset(270, 32),
    BackgroundColor3 = Warna.Putih,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 981,
    LayoutOrder = notifCounter,
  }, notifHolder)
  buat("UICorner", {CornerRadius = UDim.new(0, 10)}, t)
  local st = buat("UIStroke", {Color = aksen or Warna.Ungu, Thickness = 1, Transparency = 1}, t)
  local dot = buat("Frame", {
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 8, 0.5, 0),
    Size = UDim2.fromOffset(6, 6),
    BackgroundColor3 = aksen or Warna.Ungu,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
  }, t)
  buat("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
  local lb = buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 22, 0, 0),
    Size = UDim2.new(1, -28, 1, 0),
    FontFace = fnt("semi"),
    Text = msg, -- FIX: pakai msg (sudah tostring) supaya aman dari nil
    TextColor3 = Warna.TeksGelap,
    TextSize = 13,
    TextTransparency = 1,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Left,
  }, t)
  -- FIX: posisi toast dikontrol UIListLayout, jadi tween Position tidak ber efek.
  -- Animasi masuk/keluar pakai UIScale + fade.
  local tScale = buat("UIScale", {Scale = 0.6}, t)
  local ti = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
  tween(t,      ti, {BackgroundTransparency = 0.05})
  tween(tScale, ti, {Scale = 1})
  tween(st,  ti, {Transparency = 0.15})
  tween(dot, ti, {BackgroundTransparency = 0})
  tween(lb,  ti, {TextTransparency = 0})
  task.delay(1.6, function()
    local to = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    tween(t,      to, {BackgroundTransparency = 1})
    tween(tScale, to, {Scale = 0.6})
    tween(st,  to, {Transparency = 1})
    tween(dot, to, {BackgroundTransparency = 1})
    tween(lb,  to, {TextTransparency = 1})
    task.delay(0.3, function() t:Destroy() end)
  end)
  local list = {}
  for _, c in ipairs(notifHolder:GetChildren()) do
    if c:IsA("Frame") and c.Name == "NoFade" then table.insert(list, c) end
  end
  if #list > 5 then
    list[1]:Destroy()
  end
end

-- diagSet("efek OK — pasang logika fitur...")

-- [21] LOGIKA UTAMA -------------------------------------
local function initLogic()

  local speedSource = nil
  local speedApplied = nil
  local speedOriginalOnUnload = nil
  applySpeed = function()
    local hum = getHum()
    if not hum then return end
    local current = tonumber(hum.WalkSpeed) or 16
    -- Jika nilai sekarang bukan nilai yang terakhir dipasang script, berarti
    -- server/item telah mengubah speed dan nilai itu menjadi dasar baru.
    if speedApplied == nil or math.abs(current - speedApplied) > 0.01 then
      speedSource = current
    end
    if not speedSource or speedSource <= 0 then speedSource = current end
    speedOriginalOnUnload = speedSource
    local base = speedSource
    if State.KatakOn and State.IsSwimming then base = base * CFG.SWIM_BONUS end
    -- Bonus hanya ketika C aktif dan karakter benar-benar sedang berenang.
    local target = base * CFG.SPEED_MULTIPLIER
    hum.WalkSpeed = target
    speedApplied = target
  end

  local function syncNotify(name, v, silent, label)
    local sw = Switches[name]
    if sw then sw.set(v) end
    -- FIX: sinkronkan juga toggle di UI Rayfield biar status konsisten saat pake keybind
    local rf = RFelems[name]
    if rf and type(rf.Set) == "function" then
      pcall(function() rf:Set(v) end)
    end
    if not silent then
      toast(label .. ": " .. (v and "ON" or "OFF"), v and Warna.Hijau or Warna.Merah)
    end
  end

  local function sedangDuduk(h)
    return h ~= nil and (h.SeatPart ~= nil or h.Sit == true)
  end

  -- Speed mengikuti speed aktual server dan bonus item, lalu mendapat +0,89%.
  local function speedServerAuto()
    if State.Removed then return end
    local h = getHum()
    if h and not sedangDuduk(h) then applySpeed() end
  end
  task.spawn(function()
    task.wait(0.6)
    speedServerAuto()
  end)
  catat(LocalPlayer.CharacterAdded:Connect(function()
    speedSource, speedApplied, speedOriginalOnUnload = nil, nil, nil
    task.wait(0.6)
    speedServerAuto()
  end))
  task.spawn(function()
    while not State.Removed do
      task.wait(2)
      speedServerAuto()
    end
  end)

  -- MODE KATAK: gaya renang tegak mengikuti arah kamera hanya saat Swimming.
  local function katakUnbind()
    pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_KATAK") end)
    local h = getHum()
    if h and h.Parent then h.AutoRotate = true end
  end
  Setters.Katak = function(v, silent)
    if State.KatakOn == v then return end
    State.KatakOn = v
    if v then
      RunService:BindToRenderStep("ABSOLUTE_KATAK", Enum.RenderPriority.Character.Value + 1, function()
        local h, hrp = cachedHum, cachedHrp
        if not (h and h.Parent and hrp and hrp.Parent) then refreshCharCache(); h, hrp = cachedHum, cachedHrp end
        if h and h.Health > 0 and h:GetState() == Enum.HumanoidStateType.Swimming then
          local cam = Workspace.CurrentCamera
          if cam then
            local look = cam.CFrame.LookVector
            local flat = Vector3.new(look.X, 0, look.Z)
            if flat.Magnitude > 0.01 then
              h.AutoRotate = false
              hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat.Unit)
            end
          end
        elseif h and h.Parent then
          h.AutoRotate = true
        end
      end)
    else
      katakUnbind()
    end
    applySpeed()
    -- FIX: sinkronkan switch GUI + notifikasi (fitur lain sudah sync, Katak belum)
    syncNotify("Katak", v, silent, "Mode Katak")
  end


  Setters.Moon = function(v, silent)
    if State.MoonOn == v then return end
    State.MoonOn = v
    if v then
      if State.TengahOn then setFeature("Tengah", false, true) end
      local hum = getHum()
      if hum then hum.AutoRotate = false end
      pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_MOONWALK") end)
      RunService:BindToRenderStep("ABSOLUTE_MOONWALK", Enum.RenderPriority.Character.Value + 1, function(dt)
        local h, hrp = cachedHum, cachedHrp
        if not (h and h.Parent and hrp and hrp.Parent) then refreshCharCache(); h, hrp = cachedHum, cachedHrp end
        if h and sedangDuduk(h) then
          if not h.AutoRotate then h.AutoRotate = true end
          return
        end
        if h and h.AutoRotate then h.AutoRotate = false end
        if h and hrp and h.Health > 0 then
          local cam = Workspace.CurrentCamera
          if cam and h.MoveDirection.Magnitude > 0.01 then
            local _, yawCam = cam.CFrame:ToOrientation()
            local target = yawCam + math.pi
            local _, yawSek = hrp.CFrame:ToOrientation()
            local selisih = ((target - yawSek + math.pi) % (2 * math.pi)) - math.pi
            local langkah = selisih * math.min(dt * CFG.MOON_SMOOTH, 1)
            local maks = CFG.MOON_TURN_MAX * dt
            if langkah > maks then langkah = maks elseif langkah < -maks then langkah = -maks end
            hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, yawSek + langkah, 0)
          end
        end
      end)
    else
      RunService:UnbindFromRenderStep("ABSOLUTE_MOONWALK")
      local hum = getHum()
      if hum then hum.AutoRotate = true end
    end
    syncNotify("Moon", v, silent, "Moonwalk")
  end

  local sltTween, sltTweening, sltOffsetAsli = nil, false, nil
  local sltDotGui, sltDot
  local sltUGS
  pcall(function() sltUGS = UserSettings():GetService("UserGameSettings") end)

  local function sltDotShow()
    if sltDot then sltDot.Visible = true return end
    sltDotGui = buat("ScreenGui", {
      Name = "ABSOLUTE_TengahDot",
      ResetOnSpawn = false,
      DisplayOrder = 99999,
      IgnoreGuiInset = true,
    })
    sltDot = buat("Frame", {
      Name = "Lingkaran",
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, CFG.SLT_DOT_Y),
      Size = UDim2.fromOffset(CFG.SLT_DOT, CFG.SLT_DOT),
      BackgroundColor3 = Warna.Putih,
      BackgroundTransparency = 0.1,
      BorderSizePixel = 0,
    }, sltDotGui)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, sltDot)
    buat("UIStroke", {Color = Color3.fromRGB(0, 0, 0), Thickness = 1,
      Transparency = 0.35}, sltDot)
    local kandidat = {}
    pcall(function()
      if gethui then
        local hui = gethui()
        if hui then table.insert(kandidat, hui) end
      end
    end)
    pcall(function() table.insert(kandidat, game:GetService("CoreGui")) end)
    pcall(function()
      local pg = LocalPlayer:WaitForChild("PlayerGui", 5)
      if pg then table.insert(kandidat, pg) end
    end)
    for _, t in ipairs(kandidat) do
      pcall(function()
        local lama = t:FindFirstChild("ABSOLUTE_TengahDot")
        if lama and lama ~= sltDotGui then lama:Destroy() end
      end)
    end
    for _, t in ipairs(kandidat) do
      local ok = pcall(function() sltDotGui.Parent = t end)
      if ok and sltDotGui.Parent == t then break end
    end
  end

  local function sltDotHide()
    if sltDot then sltDot.Visible = false end
  end

  Setters.Tengah = function(v, silent)
    if State.TengahOn == v then return end
    State.TengahOn = v
    if v then
      if State.MoonOn then setFeature("Moon", false, true) end
      local hum = getHum()
      if hum then
        sltOffsetAsli = hum.CameraOffset
        sltTweening = true
        if sltTween then sltTween:Cancel() end
        sltTween = TweenService:Create(hum,
          TweenInfo.new(CFG.SLT_WAKTU, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
          {CameraOffset = Vector3.zero})
        sltTween:Play()
        local tweenIni = sltTween -- guard: Completed tween lama tidak boleh ganggu tween baru
        sltTween.Completed:Connect(function()
          if sltTween == tweenIni then sltTweening = false end
        end)
      end
      pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_TENGAH") end)
      RunService:BindToRenderStep("ABSOLUTE_TENGAH", Enum.RenderPriority.Camera.Value + 1, function()
        local h = cachedHum
        if not (h and h.Parent) then refreshCharCache(); h = cachedHum end
        if h and h.Health > 0 then
          if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
            UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
          end
          if sltUGS and sltUGS.RotationType ~= Enum.RotationType.CameraRelative then
            pcall(function() sltUGS.RotationType = Enum.RotationType.CameraRelative end)
          end
          if not sltTweening and h.CameraOffset ~= Vector3.zero then
            h.CameraOffset = Vector3.zero
          end
        end
      end)
      pcall(function() UserInputService.MouseIconEnabled = false end)
      sltDotShow()
    else
      pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_TENGAH") end)
      UserInputService.MouseBehavior = Enum.MouseBehavior.Default
      if sltUGS then
        pcall(function() sltUGS.RotationType = Enum.RotationType.MovementRelative end)
      end
      if sltTween then sltTween:Cancel() end
      local hum = getHum()
      if hum and sltOffsetAsli then hum.CameraOffset = sltOffsetAsli end
      sltOffsetAsli = nil
      pcall(function() UserInputService.MouseIconEnabled = true end)
      sltDotHide()
    end
    applySpeed()
    syncNotify("Tengah", v, silent, "Shiftlock Tengah")
  end

  -- HIDE PLAYER + KENDARAAN
  local hiddenParts, hiddenBB, hiddenEffects, hiddenHumans, hiddenCharConns = {}, {}, {}, {}, {}
  local function hideApplyTo(obj)
    local effect = obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
      or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("Highlight")
      or obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight")
      or obj:IsA("SurfaceGui")
    if effect and hiddenEffects[obj] == nil then
      hiddenEffects[obj] = obj.Enabled
      obj.Enabled = false
    elseif (obj:IsA("BasePart") or obj:IsA("Decal")) and hiddenParts[obj] == nil then
      hiddenParts[obj] = obj.Transparency
      obj.Transparency = 1
    elseif obj:IsA("BillboardGui") and hiddenBB[obj] == nil then
      hiddenBB[obj] = obj.Enabled
      obj.Enabled = false
    end
  end

  local function hideCharacter(char)
    if hiddenCharConns[char] then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
      hiddenHumans[hum] = hum.DisplayDistanceType
      hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    end
    for _, obj in ipairs(char:GetDescendants()) do hideApplyTo(obj) end
    hiddenCharConns[char] = char.DescendantAdded:Connect(hideApplyTo)
  end

  local function unhideCharacter(char)
    local conn = hiddenCharConns[char]
    if conn then conn:Disconnect() hiddenCharConns[char] = nil end
  end

  local function unhideAll()
    for obj, t in pairs(hiddenParts) do
      pcall(function() if obj.Parent then obj.Transparency = t end end)
    end
    table.clear(hiddenParts)
    for obj, e in pairs(hiddenBB) do
      pcall(function() if obj.Parent then obj.Enabled = e end end)
    end
    table.clear(hiddenBB)
    for obj, e in pairs(hiddenEffects) do
      pcall(function() if obj.Parent then obj.Enabled = e end end)
    end
    table.clear(hiddenEffects)
    for hum, d in pairs(hiddenHumans) do
      pcall(function() if hum.Parent then hum.DisplayDistanceType = d end end)
    end
    table.clear(hiddenHumans)
    for char in pairs(hiddenCharConns) do unhideCharacter(char) end
  end

  local vehParts = {}
  local overlapParams = OverlapParams.new()
  local function isMyStuff(model)
    local char = getChar()
    if not char then return false end
    if model == char or char:IsDescendantOf(model) then return true end
    local hum = getHum()
    if hum and hum.SeatPart then
      if hum.SeatPart:FindFirstAncestorOfClass("Model") == model then return true end
    end
    return false
  end

  local function vehicleModelFromPart(part)
    local m = part:FindFirstAncestorOfClass("Model")
    while m do
      if m:FindFirstChildWhichIsA("Humanoid", true) then return nil end
      if m:FindFirstChildWhichIsA("VehicleSeat", true) or m:FindFirstChildWhichIsA("Seat", true) then
        local s = m:GetExtentsSize()
        if math.max(s.X, s.Y, s.Z) <= 64 then return m end
        return nil
      end
      m = m:FindFirstAncestorOfClass("Model")
    end
    return nil
  end

  local function applyVehicleHide(model)
    local set = vehParts[model]
    if not set then set = {} vehParts[model] = set end
    for _, p in ipairs(model:GetDescendants()) do
      if p:IsA("BasePart") and set[p] == nil then
        set[p] = p.Transparency
        p.Transparency = math.max(p.Transparency, 0.8)
      end
    end
  end

  local function restoreVehicle(model)
    local set = vehParts[model]
    if not set then return end
    vehParts[model] = nil
    for p, t in pairs(set) do
      pcall(function() if p.Parent then p.Transparency = t end end)
    end
  end

  local function updateVehicles()
    local char = getChar()
    local r = char and char:FindFirstChild("HumanoidRootPart")
    if not r then return end
    overlapParams.FilterType = Enum.RaycastFilterType.Exclude
    overlapParams.FilterDescendantsInstances = char and {char} or {}
    local near = {}
    for _, part in ipairs(Workspace:GetPartBoundsInRadius(r.Position, 12, overlapParams)) do
      local m = vehicleModelFromPart(part)
      if m and not isMyStuff(m) then near[m] = true end
    end
    for m in pairs(near) do applyVehicleHide(m) end
    for m in pairs(vehParts) do
      if not near[m] then restoreVehicle(m) end
    end
  end

  local function restoreAllVehicles()
    for m in pairs(vehParts) do restoreVehicle(m) end
  end

  local function playerHideHook(plr)
    if plr == LocalPlayer then return end
    catat(plr.CharacterAdded:Connect(function(char)
      task.wait(0.4)
      if State.HideOn and not State.Removed then hideCharacter(char) end
    end))
    if plr.Character and State.HideOn then hideCharacter(plr.Character) end
  end

  Setters.Hide = function(v, silent)
    if State.HideOn == v then return end
    State.HideOn = v
    if v then
      for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then hideCharacter(plr.Character) end
      end
    else
      unhideAll()
      restoreAllVehicles()
    end
    syncNotify("Hide", v, silent, "Hide Player + Kendaraan")
  end

  -- HIDE CAHAYA ITEM: hanya cahaya dari Tool/item milik pemain lokal.
  local itemLightOriginal, itemLightConns = {}, {}
  local function sembunyikanCahayaItem(obj)
    if not State.ItemLightOn or State.Removed then return end
    if (obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight")) and itemLightOriginal[obj] == nil then
      itemLightOriginal[obj] = obj.Enabled
      obj.Enabled = false
    end
  end
  local function sapuCahayaItem(container)
    if not container then return end
    for _, obj in ipairs(container:GetDescendants()) do sembunyikanCahayaItem(obj) end
  end
  local function pulihkanCahayaItem()
    for obj, enabled in pairs(itemLightOriginal) do
      pcall(function() if obj.Parent then obj.Enabled = enabled end end)
    end
    table.clear(itemLightOriginal)
    for _, c in ipairs(itemLightConns) do pcall(function() c:Disconnect() end) end
    table.clear(itemLightConns)
  end
  Setters.ItemLight = function(v, silent)
    if State.ItemLightOn == v then return end
    State.ItemLightOn = v
    if v then
      local char = getChar()
      local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
      sapuCahayaItem(char); sapuCahayaItem(backpack)
      if char then table.insert(itemLightConns, char.DescendantAdded:Connect(function(o) task.defer(sembunyikanCahayaItem, o) end)) end
      if backpack then table.insert(itemLightConns, backpack.DescendantAdded:Connect(function(o) task.defer(sembunyikanCahayaItem, o) end)) end
      table.insert(itemLightConns, LocalPlayer.CharacterAdded:Connect(function(c)
        if State.ItemLightOn then
          task.wait(0.25); sapuCahayaItem(c)
          table.insert(itemLightConns, c.DescendantAdded:Connect(function(o) task.defer(sembunyikanCahayaItem, o) end))
        end
      end))
    else
      pulihkanCahayaItem()
    end
    -- Sinkronkan warna switch: ON hijau, OFF hitam.
    syncNotify("ItemLight", v, silent, "Hide Cahaya Item")
  end

  -- [Auto Light] fitur "Cahaya Auto" — tidak pernah mengubah ClockTime. Siang: apa adanya.
  -- Malam: FLOOD-FILL cahaya via Lighting.Ambient/OutdoorAmbient/Brightness +
  -- GlobalShadows=false -> terang kayak siang, ga ada gelap/hitam, BUKAN putih
  -- (post-process tak diangkat). Snapshot nilai asli Lighting dipulihkan pas siang/off.
  local SILAU = {
    JAM_MALAM_MULAI = 18,
    JAM_MALAM_AKHIR = 6,
    MALAM_AMBIENT = Color3.fromRGB(200, 200, 210),
    MALAM_OUTDOOR = Color3.fromRGB(200, 200, 210),
    MALAM_BRIGHTNESS = 3,
  }
  local cahayaSnap = nil
  local cahayaIsDay = nil

  local function apakahMalam()
    local jam = Lighting.ClockTime
    return jam >= SILAU.JAM_MALAM_MULAI or jam < SILAU.JAM_MALAM_AKHIR
  end

  local function terapkanMalam()
    if not cahayaSnap then
      cahayaSnap = {
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Brightness = Lighting.Brightness,
        GlobalShadows = Lighting.GlobalShadows,
      }
    end
    Lighting.Ambient = SILAU.MALAM_AMBIENT
    Lighting.OutdoorAmbient = SILAU.MALAM_OUTDOOR
    Lighting.Brightness = SILAU.MALAM_BRIGHTNESS
    Lighting.GlobalShadows = false
  end

  local function pulihkanLighting()
    if cahayaSnap then
      Lighting.Ambient = cahayaSnap.Ambient
      Lighting.OutdoorAmbient = cahayaSnap.OutdoorAmbient
      Lighting.Brightness = cahayaSnap.Brightness
      Lighting.GlobalShadows = cahayaSnap.GlobalShadows
      cahayaSnap = nil
    end
  end

  local function perbaruiCahayaAuto()
    if not State.LightOn or State.Removed then return end
    local malam = apakahMalam()
    if cahayaIsDay == (not malam) then return end
    cahayaIsDay = not malam
    if malam then
      terapkanMalam()
    else
      pulihkanLighting()
    end
  end

  local function bersihkanCahayaAuto()
    if lightConn then
      pcall(function() lightConn:Disconnect() end)
      lightConn = nil
    end
    pulihkanLighting()
    cahayaIsDay = nil
  end

  -- TANGGA / TALI / PAPAN / BATU (PART RESIZER) — deteksi NAME/ANCESTOR
  -- (data asli Expedition Antarctica via InspectExpedition.lua)
  -- satu toggle X, 4 nilai terpisah. Eksklusi karakter + body-part. Anti-tabrakan.
  local tanggaOriginal, taliOriginal, papanOriginal, batuOriginal = {}, {}, {}, {}
  local tanggaConn
  local BATU_MAX_AXIS = 40  -- data asli: Iceberg_01 terbesar (24.76, 36.64, 17.09) -> cap lama 30 bikin iceberg besar terlewat

  -- nama body-part R6/R15 (anti salah tangkap tubuh avatar/NPC)
  local BODY_PARTS = {
    HumanoidRootPart=true, Torso=true, Head=true, UpperTorso=true, LowerTorso=true,
    Waist=true, Root=true, LeftArm=true, RightArm=true, LeftLeg=true, RightLeg=true,
    LeftUpperArm=true, RightUpperArm=true, LeftLowerArm=true, RightLowerArm=true,
    LeftHand=true, RightHand=true, LeftUpperLeg=true, RightUpperLeg=true,
    LeftLowerLeg=true, RightLowerLeg=true, LeftFoot=true, RightFoot=true,
  }

  -- skip karakter (pemain lokal + NPC/hewan) + body-part lepas
  local function inCharacter(part)
    if BODY_PARTS[part.Name] then return true end
    local node = part.Parent
    while node and node ~= Workspace do
      if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then return true end
      node = node.Parent
    end
    return false
  end

  -- guard: satu part hanya di-claim satu fitur (anti double-resize)
  local function sudahDiklaim(part)
    return tanggaOriginal[part] or taliOriginal[part]
        or papanOriginal[part] or batuOriginal[part]
  end

  -- cek name atau ancestor mengandung keyword (case-insensitive)
  local function namaAtauAncestor(part, kw)
    if string.find(string.lower(part.Name or ""), kw, 1, true) then return true end
    local node = part.Parent
    while node and node ~= Workspace do
      if string.find(string.lower(node.Name or ""), kw, 1, true) then return true end
      node = node.Parent
    end
    return false
  end

  -- TANGGA: panjangkan sumbu terpanjang. Deteksi: name/ancestor "ladder".
  local function tanggaScaleOf(pct)
    return 1 + (math.clamp(pct, 0.5, 5) / 100)
  end
  local function tanggaScaledSize(orig, f)
    local xs, ys, zs = orig.X, orig.Y, orig.Z
    local m = math.max(xs, ys, zs)
    if m == xs then return Vector3.new(xs * f, ys, zs)
    elseif m == ys then return Vector3.new(xs, ys * f, zs)
    else return Vector3.new(xs, ys, zs * f) end
  end
  local function isLadderCandidate(part)
    if not part:IsA("BasePart") or part == Terrain then return false end
    if sudahDiklaim(part) or inCharacter(part) then return false end
    -- data asli: TrussPart "Truss" (2, 14.5, 2) = tangga yang bisa dipanjat;
    -- panjangkan sumbu terpanjang saja, ukuran TrussPart tetap valid
    if part:IsA("TrussPart") then return true end
    return namaAtauAncestor(part, "ladder")
  end
  local function tanggaApply(part)
    if sudahDiklaim(part) then return end
    tanggaOriginal[part] = part.Size
    pcall(function() part.Size = tanggaScaledSize(part.Size, tanggaScaleOf(State.TanggaThick)) end)
  end
  local function tanggaApplyAll(pct)
    State.TanggaThick = math.clamp(pct, 0.5, 5)
    local f = tanggaScaleOf(State.TanggaThick)
    for part, orig in pairs(tanggaOriginal) do
      pcall(function() if part.Parent then part.Size = tanggaScaledSize(orig, f) end end)
    end
  end

  -- TALI: lebarkan cross-section (dua sumbu terkecil). Data asli: tali = part "Rope"
  -- (cross 0.05-0.20), tali tenda "Part" di bawah model "Rope" (0.05), tightrope
  -- "Tight_Rope1-7" (0.45-0.53) -> cukup keyword "rope" di nama/ancestor (menutup
  -- tight_rope & rope_fence sekaligus). Nilai ikut slider gabungan:
  -- tali = tangga x 50/3 (3% -> 50%, maks slider 5% -> 83,33%).
  local function taliScaleOf(pct)
    return 1 + (math.clamp(pct, 1, 84) / 100)
  end
  local function taliScaledSize(orig, f)
    local xs, ys, zs = orig.X, orig.Y, orig.Z
    local m = math.max(xs, ys, zs)
    if m == xs then return Vector3.new(xs, ys * f, zs * f)
    elseif m == ys then return Vector3.new(xs * f, ys, zs * f)
    else return Vector3.new(xs * f, ys * f, zs) end
  end
  local function isTaliCandidate(part)
    if not part:IsA("BasePart") or part == Terrain then return false end
    if sudahDiklaim(part) or inCharacter(part) then return false end
    -- FIX data asli: dulu cek "tight_rope"/"rope_fence" saja, tali tenda "Part"
    -- di bawah model "Rope" lolos. "rope" di nama/ancestor menangkap semuanya.
    return namaAtauAncestor(part, "rope")
  end
  local function taliApply(part)
    if sudahDiklaim(part) then return end
    taliOriginal[part] = part.Size
    pcall(function() part.Size = taliScaledSize(part.Size, taliScaleOf(State.TaliThick)) end)
  end
  local function taliApplyAll(pct)
    State.TaliThick = math.clamp(pct, 1, 84)
    local f = taliScaleOf(State.TaliThick)
    for part, orig in pairs(taliOriginal) do
      pcall(function() if part.Parent then part.Size = taliScaledSize(orig, f) end end)
    end
  end

  -- PAPAN: lebarkan sumbu tengah (lebar permukaan). Data asli: Plank1-11
  -- (model "WobblingPlanks"), MeshPart kayu 5-9 x 0.5 x 2.25 (model "160"/"170"/"230"),
  -- Board/BoardIce/BoardNonIcy/VerticalSoundBoard, Step slate Deathwall_Steps_Hard%.
  local function papanScaleOf(pct)
    return 1 + (math.clamp(pct, 1, 20) / 100)
  end
  local function papanScaledSize(orig, f)
    local xs, ys, zs = orig.X, orig.Y, orig.Z
    local ax = {{xs, 1}, {ys, 2}, {zs, 3}}
    table.sort(ax, function(a, b) return a[1] < b[1] end)
    local out = {xs, ys, zs}
    out[ax[2][2]] = ax[2][1] * f  -- sumbu tengah (lebar)
    return Vector3.new(out[1], out[2], out[3])
  end
  local function isPapanCandidate(part)
    if not part:IsA("BasePart") or part == Terrain then return false end
    if sudahDiklaim(part) or inCharacter(part) then return false end
    if namaAtauAncestor(part, "ladder") then return false end  -- milik tangga
    local nm = string.lower(part.Name or "")
    -- FIX data asli: "Cardboard_Box_Closed/Open" ikut ke-keyword "board" -> prop kotak
    -- kartu di camp ikut melebar. Kecualikan.
    if nm:find("cardboard", 1, true) then return false end
    if nm:find("plank", 1, true) or nm:find("board", 1, true) or nm:find("dock", 1, true) then
      return true
    end
    -- FIX data asli: papan di model "WobblingPlanks" sebagian bernama generik "MeshPart"
    if namaAtauAncestor(part, "plank") then return true end
    if nm:find("step", 1, true) and namaAtauAncestor(part, "rope") then return true end
    local s = part.Size
    local ax = {s.X, s.Y, s.Z}
    table.sort(ax)
    local tipis, lebar, panjang = ax[1], ax[2], ax[3]
    -- data asli: papan sungguhan tipis 0.25-1.0, lebar 1.5-5.0, panjang 4-30
    -- (cap lebar 4 -> 5 biar Step Deathwall (4.50, 1.00, 18.11) ikut)
    if tipis <= 1 and lebar >= 1.5 and lebar <= 5 and panjang >= 4
       and panjang <= 30 and panjang >= 2 * lebar then
      return true
    end
    return false
  end
  local function papanApply(part)
    if sudahDiklaim(part) then return end
    papanOriginal[part] = part.Size
    pcall(function() part.Size = papanScaledSize(part.Size, papanScaleOf(State.PapanThick)) end)
  end
  local function papanApplyAll(pct)
    State.PapanThick = math.clamp(pct, 1, 20)
    local f = papanScaleOf(State.PapanThick)
    for part, orig in pairs(papanOriginal) do
      pcall(function() if part.Parent then part.Size = papanScaledSize(orig, f) end end)
    end
  end

  -- BATU: membesar seragam. Deteksi: name/ancestor "boulder"/"iceberg", chunky
  -- (data asli: Ice_Boulder di "Ice_Boulders%", Iceberg_01/02/03 di model "440").
  local function batuScaleOf(pct)
    return 1 + (math.clamp(pct, 1, 20) / 100)
  end
  local function batuScaledSize(orig, f)
    return Vector3.new(orig.X * f, orig.Y * f, orig.Z * f)
  end
  local function isBatuCandidate(part)
    if not part:IsA("BasePart") or part == Terrain then return false end
    if sudahDiklaim(part) or inCharacter(part) then return false end
    if not (namaAtauAncestor(part, "boulder") or namaAtauAncestor(part, "iceberg")) then
      return false
    end
    local s = part.Size
    local ax = {s.X, s.Y, s.Z}
    table.sort(ax)
    local shortest, longest = ax[1], ax[3]
    if longest > BATU_MAX_AXIS then return false end          -- skip es raksasa
    if longest > 2.5 * shortest then return false end         -- skip memanjang (icicle)
    return true
  end
  local function batuApply(part)
    if sudahDiklaim(part) then return end
    batuOriginal[part] = part.Size
    pcall(function() part.Size = batuScaledSize(part.Size, batuScaleOf(State.BatuThick)) end)
  end
  local function batuApplyAll(pct)
    State.BatuThick = math.clamp(pct, 1, 20)
    local f = batuScaleOf(State.BatuThick)
    for part, orig in pairs(batuOriginal) do
      pcall(function() if part.Parent then part.Size = batuScaledSize(orig, f) end end)
    end
  end

  Setters.Tangga = function(v, silent)
    if State.TanggaOn == v then return end
    State.TanggaOn = v
    if v then
      tanggaConn = Workspace.DescendantAdded:Connect(function(obj)
        task.defer(function()
          if State.TanggaOn then
            if isLadderCandidate(obj) then tanggaApply(obj) end
            if isTaliCandidate(obj) then taliApply(obj) end
            if isPapanCandidate(obj) then papanApply(obj) end
            if isBatuCandidate(obj) then batuApply(obj) end
          end
        end)
      end)
      -- FIX: sapuan awal dipindah ke task.spawn supaya klik toggle tidak freeze 1 frame,
      -- dan berhenti kalau toggle dimatikan/di-unload di tengah jalan
      task.spawn(function()
        if not State.TanggaOn or State.Removed then return end
        for _, obj in ipairs(Workspace:GetDescendants()) do
          if not State.TanggaOn or State.Removed then return end
          if isLadderCandidate(obj) then tanggaApply(obj) end
          if isTaliCandidate(obj) then taliApply(obj) end
          if isPapanCandidate(obj) then papanApply(obj) end
          if isBatuCandidate(obj) then batuApply(obj) end
        end
      end)
    else
      if tanggaConn then tanggaConn:Disconnect() tanggaConn = nil end
      for part, orig in pairs(tanggaOriginal) do pcall(function() if part.Parent then part.Size = orig end end) end
      table.clear(tanggaOriginal)
      for part, orig in pairs(taliOriginal) do pcall(function() if part.Parent then part.Size = orig end end) end
      table.clear(taliOriginal)
      for part, orig in pairs(papanOriginal) do pcall(function() if part.Parent then part.Size = orig end end) end
      table.clear(papanOriginal)
      for part, orig in pairs(batuOriginal) do pcall(function() if part.Parent then part.Size = orig end end) end
      table.clear(batuOriginal)
    end
    syncNotify("Tangga", v, silent, "Tangga/Tali/Papan/Batu")
  end

  Setters.TanggaThick = function(pct) tanggaApplyAll(pct) end
  Setters.TaliThick   = function(pct) taliApplyAll(pct) end
  Setters.PapanThick  = function(pct) papanApplyAll(pct) end
  Setters.BatuThick   = function(pct) batuApplyAll(pct) end

  Setters.Light = function(v, silent)
    if State.LightOn == v then
      if not v then bersihkanCahayaAuto() end
      return
    end
    State.LightOn = v
    if v then
      perbaruiCahayaAuto()
      if lightConn then pcall(function() lightConn:Disconnect() end) end
      lightConn = Lighting:GetPropertyChangedSignal("ClockTime"):Connect(function()
        if State.LightOn and not State.Removed then
          pcall(perbaruiCahayaAuto)
        end
      end)
    else
      -- Pulihkan Lighting asli saat itu juga (snapshot di-restore, ClockTime tak diubah).
      bersihkanCahayaAuto()
    end
    syncNotify("Light", v, silent, "Cahaya Auto")
  end

  rejoin = function()
    toast("🔁 Rejoin dalam 3 detik...", Warna.Biru)
    task.delay(3, function()
      local ok = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
      end)
      if not ok then
        pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
      end
    end)
  end

  unloadScript = function(tenang)
    if State.Removed then return end
    State.Removed = true
    pcall(setFeature, "Katak", false, true)
    pcall(setFeature, "Moon", false, true)
    pcall(setFeature, "Tengah", false, true)
    pcall(setFeature, "Hide", false, true)
    pcall(setFeature, "Tangga", false, true) -- FIX: restore ukuran part tangga/tali/papan/batu
    pcall(setFeature, "Light", false, true)
    pcall(bersihkanCahayaAuto)
    pcall(setFeature, "ItemLight", false, true)
    pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_KATAK") end)
    pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_SHIFTLOCK") end)
    pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_MOONWALK") end)
    pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_TENGAH") end)
    -- FIX: UI Rayfield ikut dihancurkan saat "Hapus Script"
    pcall(function()
      if RayfieldUI and type(RayfieldUI.Destroy) == "function" then RayfieldUI:Destroy() end
      RayfieldUI = nil
    end)
    pcall(function()
      if sltDotGui then sltDotGui:Destroy() end
      sltDotGui, sltDot = nil, nil
    end)
    if not tenang then
      pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.Default end)
      pcall(function()
        UserSettings():GetService("UserGameSettings").RotationType = Enum.RotationType.MovementRelative
      end)
      pcall(function() UserInputService.MouseIconEnabled = true end)
    end
    for _, c in ipairs(semuaKoneksi) do
      pcall(function() c:Disconnect() end)
    end
    table.clear(semuaKoneksi)
    pcall(function()
      if Original then
        if Original.GlobalShadows ~= nil then Lighting.GlobalShadows = Original.GlobalShadows end
        if Original.WaterWaveSize ~= nil then Terrain.WaterWaveSize = Original.WaterWaveSize end
        if Original.WaterWaveSpeed ~= nil then Terrain.WaterWaveSpeed = Original.WaterWaveSpeed end
      end
    end)
    if not tenang then
      pcall(function()
        local char = LocalPlayer.Character
        if char then
          local h = char:FindFirstChildOfClass("Humanoid")
          if h then
            h.WalkSpeed = speedOriginalOnUnload or h.WalkSpeed
            h.AutoRotate = true
          end
        end
      end)
    end
    pcall(function() if screenGui then screenGui:Destroy() end end)
    _G.__ABSOLUTE_MAIN__ = nil
    _G.__ABSOLUTE_DELETE_ARMED__ = nil
    pcall(function() GENVS.ABSOLUTE_API = nil end)
    pcall(function()
      if script and script.Parent then
        script.Disabled = true
        script:Destroy()
      end
    end)
    print("[Absolute] Script dihapus total ✔")
  end

  task.spawn(function()
    while not State.Removed do
      if _G.__ABSOLUTE_TOKEN__ ~= MY_TOKEN or not screenGui.Parent then
        local adaPenerus = (_G.__ABSOLUTE_TOKEN__ ~= MY_TOKEN)
        pcall(function() unloadScript(adaPenerus) end)
        break
      end
      task.wait(0.5)
    end
  end)

  local initedChar
  local function initCharacter(char)
    if State.Removed then return end
    if initedChar == char then return end
    local hum = char:WaitForChild("Humanoid", 10)
    if not hum then return end
    initedChar = char
    local function matikanGerak()
      local ada = State.MoonOn or State.TengahOn
      if State.MoonOn then setFeature("Moon", false, true) end
      if State.TengahOn then setFeature("Tengah", false, true) end
      if ada and not State.Removed then
        toast("Tengah/Moonwalk OFF (mati/respawn)", Warna.Kuning)
      end
    end
    matikanGerak()
    catat(hum.Died:Connect(matikanGerak))
    catat(hum.StateChanged:Connect(function(_, newState)
      local swimming = (newState == Enum.HumanoidStateType.Swimming)
      if swimming ~= State.IsSwimming then
        State.IsSwimming = swimming
        applySpeed()
      end
    end))
    task.wait(0.25)
    if State.Removed then return end
    applySpeed() -- speed server auto +0,89% ikut terpasang di karakter baru
  end

  catat(LocalPlayer.CharacterAdded:Connect(initCharacter))
  task.spawn(function()
    local c = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    initCharacter(c)
  end)

  catat(Players.PlayerAdded:Connect(playerHideHook))
  for _, plr in ipairs(Players:GetPlayers()) do playerHideHook(plr) end
  catat(Players.PlayerRemoving:Connect(function(plr)
    if plr.Character then unhideCharacter(plr.Character) end
  end))

  task.spawn(function()
    while not State.Removed do
      if State.HideOn then pcall(updateVehicles) end
      task.wait(0.8)
    end
  end)

  local function minimizeGui()
    if not root.Visible then return end
    bunyi(CFG.SND_PING, 0.3, 0.75)
    root.Visible = false
    root.Rotation = 0
    panelScale.Scale = 1
  end

  local function bukaGui()
    fitPanel()
    bunyi(CFG.SND_PING, 0.35, 1.15)
    root.Visible = true
    root.Rotation = 0
    panelScale.Scale = 1
  end

  togglePanel = function()
    -- FIX: kalau Rayfield aktif (GUI lama disabled), G dibiarkan milik Rayfield
    if not screenGui.Enabled then return end
    if root.Visible then minimizeGui() else bukaGui() end
  end

  minBtn.MouseButton1Click:Connect(function()
    ripple(minBtn, Warna.Ungu2)
    minimizeGui()
  end)

  buatDraggable(header, root)

  local lastK = 0
  catat(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.S
    and not UserInputService:GetFocusedTextBox()
    and not State.Removed and State.MoonOn then
      setFeature("Moon", false)
      return
    end
    if gameProcessed then return end
    if State.Removed then return end
    if UserInputService:GetFocusedTextBox() then return end
    if input.KeyCode == CFG.TOGGLE_KEY then
      togglePanel()
    elseif input.KeyCode == Enum.KeyCode.C then
      setFeature("Katak", not State.KatakOn)
    elseif input.KeyCode == Enum.KeyCode.F then
      setFeature("Moon", not State.MoonOn)
    elseif input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
      setFeature("Tengah", not State.TengahOn)
    elseif input.KeyCode == Enum.KeyCode.R then
      setFeature("Hide", not State.HideOn)
    elseif input.KeyCode == Enum.KeyCode.T then
      setFeature("Light", not State.LightOn)
    elseif input.KeyCode == Enum.KeyCode.X then
      setFeature("Tangga", not State.TanggaOn)
    elseif input.KeyCode == Enum.KeyCode.K then
      local now = os.clock()
      if now - lastK < 0.45 then
        lastK = 0
        rejoin()
      else
        lastK = now
        toast("Tekan K sekali lagi untuk Rejoin", Warna.Biru)
      end
    end
  end))

  setFeature("ItemLight", true, true)
  setFeature("Tangga", false, true)
  -- diagSet("keybind OK — finalisasi...")

  setTab(1)
  task.delay(0.15, function()
    local okG, errG = pcall(bukaGui)
    if not okG then
      -- diagSet("GUI gagal terbuka: " .. tostring(errG), Color3.fromRGB(239, 68, 68))
      warn("[SILAU] bukaGui error: " .. tostring(errG))
    end
  end)

  print("[SILAU " .. VERSI .. "] SIAP ✔ — G = GUI | C = Katak | K×2 = rejoin")
  -- diagHapus()
end

initLogic()

-- [RAYFIELD UI] Tema emas-champagne + onyx, menggantikan tampilan custom lama.
-- Loader resmi Rayfield: https://sirius.menu/rayfield
local function buatRayfieldUI()
  local ok, err = pcall(function()
    -- FIX: HttpGet dengan fallback request — executor tanpa game:HttpGet
    -- sekarang tetap bisa memuat Rayfield, dan kalau gagal fallback ke GUI bawaan.
    local src = httpGet("https://sirius.menu/rayfield")
    if type(src) ~= "string" or #src == 0 then
      error("sumber Rayfield tidak bisa diunduh (HttpGet/request gagal)")
    end
    local Rayfield = loadstring(src)()
    RayfieldUI = Rayfield
    local temaSilau = {
      TextColor = Color3.fromRGB(248, 246, 241),
      Background = Color3.fromRGB(10, 10, 14),
      Topbar = Color3.fromRGB(17, 17, 23),
      Shadow = Color3.fromRGB(5, 5, 8),
      NotificationBackground = Color3.fromRGB(17, 17, 23),
      NotificationActionsBackground = Color3.fromRGB(28, 28, 35),
      TabBackground = Color3.fromRGB(28, 28, 35),
      TabStroke = Color3.fromRGB(72, 70, 76),
      TabBackgroundSelected = Color3.fromRGB(212, 175, 55),
      TabTextColor = Color3.fromRGB(158, 152, 138),
      SelectedTabTextColor = Color3.fromRGB(26, 24, 20),
      ElementBackground = Color3.fromRGB(28, 28, 35),
      ElementBackgroundHover = Color3.fromRGB(40, 38, 42),
      SecondaryElementBackground = Color3.fromRGB(17, 17, 23),
      ElementStroke = Color3.fromRGB(72, 70, 76),
      SecondaryElementStroke = Color3.fromRGB(50, 48, 54),
      SliderBackground = Color3.fromRGB(168, 148, 96),
      SliderProgress = Color3.fromRGB(212, 175, 55),
      SliderStroke = Color3.fromRGB(236, 205, 122),
      ToggleBackground = Color3.fromRGB(17, 17, 23),
      ToggleEnabled = Color3.fromRGB(212, 175, 55),
      ToggleDisabled = Color3.fromRGB(72, 70, 76),
      ToggleEnabledStroke = Color3.fromRGB(236, 205, 122),
      ToggleDisabledStroke = Color3.fromRGB(100, 96, 84),
      ToggleEnabledOuterStroke = Color3.fromRGB(168, 148, 96),
      ToggleDisabledOuterStroke = Color3.fromRGB(50, 48, 54),
      DropdownSelected = Color3.fromRGB(40, 38, 42),
      DropdownUnselected = Color3.fromRGB(17, 17, 23),
      InputBackground = Color3.fromRGB(17, 17, 23),
      InputStroke = Color3.fromRGB(72, 70, 76),
      PlaceholderColor = Color3.fromRGB(158, 152, 138),
    }
    local Window = Rayfield:CreateWindow({
      Name = "SILAU V1.0",
      Icon = "sparkles",
      LoadingTitle = "SILAU",
      LoadingSubtitle = "Onyx • Champagne Gold",
      ShowText = "SILAU",
      Theme = temaSilau,
      ToggleUIKeybind = "G",
      DisableRayfieldPrompts = true,
      DisableBuildWarnings = true,
      ConfigurationSaving = {Enabled = false},
      Discord = {Enabled = false},
      KeySystem = false,
    })

    local Move = Window:CreateTab("MOVE / VISUAL", "footprints")
    Move:CreateSection("Player")
    RFelems.Katak = Move:CreateToggle({Name="Mode Katak (Renang Tegak)", CurrentValue=State.KatakOn, Flag="RF_Katak", Callback=function(v) setFeature("Katak", v) end})
    RFelems.Tengah = Move:CreateToggle({Name="Shiftlock Tengah", CurrentValue=State.TengahOn, Flag="RF_Tengah", Callback=function(v) setFeature("Tengah", v) end})
    RFelems.Moon = Move:CreateToggle({Name="Moonwalk", CurrentValue=State.MoonOn, Flag="RF_Moon", Callback=function(v) setFeature("Moon", v) end})
    Move:CreateSection("Visual")
    RFelems.Hide = Move:CreateToggle({Name="Hide Player + Kendaraan", CurrentValue=State.HideOn, Flag="RF_Hide", Callback=function(v) setFeature("Hide", v) end})
    RFelems.ItemLight = Move:CreateToggle({Name="Hide Cahaya Item", CurrentValue=State.ItemLightOn, Flag="RF_ItemLight", Callback=function(v) setFeature("ItemLight", v) end})
    RFelems.Light = Move:CreateToggle({Name="Cahaya Auto (siang/malam)", CurrentValue=State.LightOn, Flag="RF_Light", Callback=function(v) setFeature("Light", v) end})
    RFelems.Tangga = Move:CreateToggle({Name="Tangga/Tali/Papan/Batu", CurrentValue=State.TanggaOn, Flag="RF_Tangga", Callback=function(v) setFeature("Tangga", v) end})
    RFelems.TanggaThick = Move:CreateSlider({Name="Tangga & Tali", Range={0.5, 5}, Increment=0.5, Suffix="%", CurrentValue=State.TanggaThick, Flag="RF_TanggaThick", Callback=function(v) setFeature("TanggaThick", v); setFeature("TaliThick", v * 50 / 3) end})

    local System = Window:CreateTab("SYSTEM", "settings")
    System:CreateSection("SILAU")
    System:CreateParagraph({Title="Tema aktif", Content="Onyx pekat dengan aksen emas-champagne. GUI lama disembunyikan; fitur inti tetap memakai logika SILAU."})
    System:CreateButton({Name="Rejoin Server", Callback=function() rejoin() end})
    System:CreateButton({Name="Hapus Script", Callback=function() unloadScript() end})
    Rayfield:Notify({Title="SILAU", Content="Rayfield UI aktif — tekan G untuk tampil/sembunyikan", Duration=4})
    pcall(function() screenGui.Enabled = false end)
  end)
  if not ok then
    warn("[SILAU] Rayfield gagal dimuat: " .. tostring(err))
  end
end

buatRayfieldUI()
GENVS.ABSOLUTE_API = { Setters = Setters, State = State }

end, function(e)
  local teks = tostring(e)
  print("==================================================")
  print(VERSI_TAG .. " ERROR SAAT LOAD:")
  print(teks)
  pcall(function() print(debug.traceback("", 2)) end)
  print("==================================================")
  pcall(function()
    -- diagSet("ERROR LOAD: " .. teks:sub(1, 260), Color3.fromRGB(239, 68, 68))
  end)
end)

if not __ABSOLUTE_LOAD_OK__ then
  warn(VERSI_TAG .. " Script GAGAL load — lihat error di console executor (di atas).")
end
