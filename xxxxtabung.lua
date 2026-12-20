--========================================================
--  ICE PIPE STUDIO V1.0 — TABUNG FLEKSIBEL • BUNNY HOP • CLOUD SAVE
--  Tema: ungu • putih • biru es (UI custom, tanpa Rayfield, tanpa internet saat load)
--  Keybind: G=GUI   L=Bunny Hop   Ctrl+Klik tarik=Buat/Geser tabung
--           Klik 2x cepat=Hapus tabung   Esc=Batal draft   W/A/S/D=Stop bhop
--  Tabung: tebal 0,5 stud (terkunci) • bisa diinjak • client-side saja
--  Cloud: kode pendek (mis. es-ab12-cd34) via textdb.dev / jsonblob
--========================================================
local VERSI = "V1.0"
local VERSI_TAG = "[IcePipe " .. tostring(VERSI) .. "]"
print(VERSI_TAG .. " load mulai...")

local __ICEPIPE_LOAD_OK__ = xpcall(function()

-- [1] PENGAMAN DASAR ------------------------------------
local RunService = game:GetService("RunService")
if not RunService:IsClient() then
  warn("[IcePipe] GAGAL: harus jalan di CLIENT!")
  return
end
if not game:IsLoaded() then
  game.Loaded:Wait()
end

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")
local Workspace        = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
  for _ = 1, 150 do
    LocalPlayer = Players.LocalPlayer
    if LocalPlayer then break end
    task.wait(0.1)
  end
end
if not LocalPlayer then
  warn("[IcePipe] GAGAL: LocalPlayer belum ada.")
  return
end

-- Global env aman: getgenv() dibungkus pcall, fallback _G
local GENVS = _G
pcall(function()
  if type(getgenv) == "function" then
    local g = getgenv()
    if type(g) == "table" then GENVS = g end
  end
end)

local MY_TOKEN = {}
_G.__ICEPIPE_TOKEN__ = MY_TOKEN

-- [2] KONFIGURASI ---------------------------------------
local CFG = {
  TOGGLE_KEY = Enum.KeyCode.G,     -- buka/tutup GUI
  BHOP_KEY   = Enum.KeyCode.L,     -- auto bunny hop
  UI_LEBAR   = 380, UI_TINGGI = 660,
  UI_SCALE_MIN = 0.45, UI_SCALE_MAX = 1.25,
  STEP    = 2.5,   -- jarak antar waypoint saat sampling kontur (stud)
  THICK   = 0.5,   -- tebal tabung TERKUNCI (stud) -> radius 0,25
  MAX_SEG = 140,   -- maks waypoint per tabung
  MAX_TUBES = 80,
  MAX_LEN = 350,   -- maks panjang tabung per tarikan (stud)
  CLICK_WINDOW = 0.35, -- jendela double-click hapus (detik)
  SOUND_ON = false,
  SND_PING = "rbxasset://sounds/electronicpingshort.wav",
}

-- Tema es dingin: ungu royal + putih salju + biru es.
local Warna = {
  Ungu      = Color3.fromRGB(124, 58, 237),
  Ungu2     = Color3.fromRGB(167, 139, 250),
  UnguMuda  = Color3.fromRGB(224, 219, 252),
  Biru      = Color3.fromRGB(2, 132, 199),
  Biru2     = Color3.fromRGB(125, 211, 252),
  BiruMuda  = Color3.fromRGB(224, 242, 254),
  Hitam     = Color3.fromRGB(16, 14, 31),
  Hitam2    = Color3.fromRGB(26, 24, 46),
  Putih     = Color3.fromRGB(255, 255, 255),
  PutihLap  = Color3.fromRGB(249, 250, 253),
  AbuMuda   = Color3.fromRGB(240, 242, 248),
  AbuItem   = Color3.fromRGB(243, 245, 250),
  TeksGelap = Color3.fromRGB(30, 29, 48),
  AbuTeks   = Color3.fromRGB(116, 122, 143),
  AbuGelap  = Color3.fromRGB(150, 156, 176),
  Merah     = Color3.fromRGB(239, 68, 68),
  MerahMuda = Color3.fromRGB(254, 202, 202),
  Hijau     = Color3.fromRGB(14, 165, 233),
  Hijau2    = Color3.fromRGB(2, 132, 199),
  HijauMuda = Color3.fromRGB(224, 242, 254),
  Kuning    = Color3.fromRGB(245, 158, 11),
  Oranye    = Color3.fromRGB(194, 120, 53),
  Gray      = Color3.fromRGB(99, 104, 125),
  Card2     = Color3.fromRGB(34, 32, 58),
}

-- [3] FONT KOMPATIBEL -----------------------------------
local FONT_OK = pcall(function()
  return Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Regular)
end)

local fnt
do
  local cache = {}
  fnt = function(k)
    if cache[k] then return cache[k] end
    local v
    if FONT_OK then
      local fam = {
        judul = "rbxasset://fonts/families/Montserrat.json",
        bold  = "rbxasset://fonts/families/Montserrat.json",
        semi  = "rbxasset://fonts/families/Montserrat.json",
        med   = "rbxasset://fonts/families/Montserrat.json",
        reg   = "rbxasset://fonts/families/Montserrat.json",
      }
      local wts = {
        judul = Enum.FontWeight.Bold, bold = Enum.FontWeight.Bold,
        semi = Enum.FontWeight.SemiBold, med = Enum.FontWeight.Medium,
        reg = Enum.FontWeight.Regular,
      }
      v = Font.new(fam[k], wts[k])
    else
      local legacy = {
        judul = Enum.Font.GothamBold, bold = Enum.Font.GothamBold,
        semi = Enum.Font.GothamSemibold, med = Enum.Font.GothamMedium,
        reg = Enum.Font.Gotham,
      }
      v = legacy[k]
    end
    cache[k] = v
    return v
  end
end

-- [4] HELPER --------------------------------------------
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

local function fmt1(v)
  local s = string.format("%.1f", v)
  return (s:gsub("%.", ","))
end

local function round2(v)
  return math.floor(v * 100 + 0.5) / 100
end

-- [5] REGISTRY KONEKSI & STATE --------------------------
local semuaKoneksi = {}
local function catat(conn)
  table.insert(semuaKoneksi, conn)
  return conn
end

local State = {
  Removed = false,
  TubeOn = false,      -- fitur tabung fleksibel aktif?
  BhopOn = false,      -- auto bunny hop aktif?
  PipeMode = "neon",   -- "neon" (Neon Lembut) / "transparan"
  SortByDist = false,  -- daftar tabung diurutkan jarak terdekat?
  CloudCode = nil,     -- kode cloud terakhir (mis. es-ab12-cd34 / jb-123...)
  CloudKind = nil,     -- "textdb" / "jsonblob"
}

local Setters, Switches = {}, {}
local setFeature, togglePanel, unloadScript, toast
local refreshList, deleteAllTubes, saveCloud, importCloud, copyCodeNow, setPipeMode, applyModeAll
local ModeDots = {}
local codeBox, listHolder, countLabel
local Tubes = {}
local draft, tubeFolder, previewFolder, nextTubeId
local rayCursorParams, raySnapParams
local cachedHum, cachedHrp

setFeature = function(name, v, silent)
  local f = Setters[name]
  if f then f(v, silent) end
end

local function getChar() return LocalPlayer.Character end
local function getHum()
  local c = getChar()
  return c and c:FindFirstChildOfClass("Humanoid")
end
local function refreshCharCache()
  local c = getChar()
  cachedHum = c and c:FindFirstChildOfClass("Humanoid")
  cachedHrp = c and c:FindFirstChild("HumanoidRootPart")
end
catat(LocalPlayer.CharacterAdded:Connect(function() task.defer(refreshCharCache) end))
if LocalPlayer.Character then task.defer(refreshCharCache) end

-- [7] UI HELPERS ----------------------------------------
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
    Name = "Ripple",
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
end

-- [8] SCREENGUI -----------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "IcePipeStudio"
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
    local lama = t:FindFirstChild("IcePipeStudio")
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
  warn("[IcePipe] GAGAL: tidak bisa memasang GUI.")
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

-- [9] ROOT + PANEL + HEADER -----------------------------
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
tween(borderGrad, TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {Rotation = 360})

local panel = buat("Frame", {
  Size = UDim2.new(1, -10, 1, -10),
  Position = UDim2.new(0, 5, 0, 5),
  BackgroundColor3 = Warna.PutihLap,
  BorderSizePixel = 0,
  Active = true,
}, outer)
buat("UICorner", {CornerRadius = UDim.new(0, 11)}, panel)
buat("UIStroke", {Color = Warna.UnguMuda, Thickness = 1, Transparency = 0.35}, panel)

local header = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 46),
  BackgroundColor3 = Warna.Hitam2,
  BorderSizePixel = 0,
  Active = true,
}, panel)
buat("UICorner", {CornerRadius = UDim.new(0, 11)}, header)

local title = buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 12, 0, 0),
  Size = UDim2.new(1, -104, 1, 0),
  FontFace = fnt("judul"),
  Text = "✦ ICE PIPE STUDIO ✦",
  TextColor3 = Warna.Putih,
  TextSize = 19,
  TextXAlignment = Enum.TextXAlignment.Left,
}, header)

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

local accentGrad = buat("UIGradient", {
  Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Warna.Ungu),
    ColorSequenceKeypoint.new(0.5, Warna.Biru2),
    ColorSequenceKeypoint.new(1.0, Warna.Ungu),
  }),
}, accent)
tween(accentGrad, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {Rotation = 360})

-- Resize: tahan sudut dengan panah diagonal (mouse + touch)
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
  if not resizeState or (input.UserInputType ~= Enum.UserInputType.MouseMovement
  and input.UserInputType ~= Enum.UserInputType.Touch) then return end
  local d = UserInputService:GetMouseLocation() - resizeState.start
  local w = math.clamp(resizeState.size.X + d.X * resizeState.sx, 300, 620)
  local h = math.clamp(resizeState.size.Y + d.Y * resizeState.sy, 420, 900)
  local dx = (w - resizeState.size.X) * (resizeState.sx < 0 and -0.5 or 0.5)
  local dy = (h - resizeState.size.Y) * (resizeState.sy < 0 and -0.5 or 0.5)
  root.Size = UDim2.fromOffset(w, h)
  root.Position = UDim2.new(resizeState.pos.X.Scale, resizeState.pos.X.Offset + dx,
    resizeState.pos.Y.Scale, resizeState.pos.Y.Offset + dy)
end))
catat(UserInputService.InputEnded:Connect(function(input)
  if input.UserInputType == Enum.UserInputType.MouseButton1 then resizeState = nil end
end))

-- [11] TOAST (notifikasi melayang) ----------------------
local notifHolder = buat("Frame", {
  Name = "NotifHolder",
  AnchorPoint = Vector2.new(1, 0),
  Position = UDim2.new(1, -10, 0, 10),
  Size = UDim2.fromOffset(300, 400),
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
  notifCounter += 1
  local t = buat("Frame", {
    AnchorPoint = Vector2.new(1, 0),
    Size = UDim2.fromOffset(288, 34),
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
    Text = msg,
    TextColor3 = Warna.TeksGelap,
    TextSize = 12,
    TextTransparency = 1,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Left,
  }, t)
  local tScale = buat("UIScale", {Scale = 0.6}, t)
  local ti = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
  tween(t,      ti, {BackgroundTransparency = 0.05})
  tween(tScale, ti, {Scale = 1})
  tween(st,  ti, {Transparency = 0.15})
  tween(dot, ti, {BackgroundTransparency = 0})
  tween(lb,  ti, {TextTransparency = 0})
  task.delay(2.6, function()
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
    if c:IsA("Frame") then table.insert(list, c) end
  end
  if #list > 6 then
    list[1]:Destroy()
  end
end


-- [13] TAB BAR ------------------------------------------
local tabBtns, kontenTabs, setTab
local kontenSystem, scrollSystem
local kontenTabung, scrollTabung

local function buildUI()
  tabBtns = {}
  kontenTabs = {}
  local tabLabels = {"SYSTEM", "TABUNG"}
  local tabColors = {Warna.Ungu2, Warna.Biru2}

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

  local function buatInfoCard(parent, text)
    local card = buat("TextLabel", {
      BackgroundColor3 = Warna.AbuItem,
      Size = UDim2.new(1, 0, 0, 0),
      AutomaticSize = Enum.AutomaticSize.Y,
      FontFace = fnt("med"),
      TextSize = 12,
      TextColor3 = Warna.TeksGelap,
      TextXAlignment = Enum.TextXAlignment.Left,
      TextYAlignment = Enum.TextYAlignment.Top,
      TextWrapped = true,
      Text = text,
      LayoutOrder = nextOrder(),
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 8)}, card)
    buat("UIPadding", {
      PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 6),
      PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6),
    }, card)
    return card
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
      local cw = math.max(24, 14 + #keyText * 7)
      local chip = buat("TextLabel", {
        BackgroundColor3 = Warna.Card2,
        Size = UDim2.new(0, cw, 0, 20),
        Position = UDim2.new(1, -58 - cw, 0.5, -10),
        FontFace = fnt("bold"),
        TextSize = 11,
        TextColor3 = Warna.BiruMuda,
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
    btn.MouseButton1Click:Connect(function()
      ripple(btn, Warna.Putih)
      callback()
    end)
    efekTombol(btn, 1.03)
    return btn
  end

  local function buatModeRow(parent, label, modeKey)
    local row = buat("TextButton", {
      BackgroundColor3 = Warna.AbuItem,
      Size = UDim2.new(1, 0, 0, 30),
      Text = "",
      AutoButtonColor = false,
      LayoutOrder = nextOrder(),
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    local dot = buat("Frame", {
      AnchorPoint = Vector2.new(0, 0.5),
      Position = UDim2.new(0, 12, 0.5, 0),
      Size = UDim2.fromOffset(14, 14),
      BackgroundColor3 = Warna.AbuTeks,
      BorderSizePixel = 0,
    }, row)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
    buat("UIStroke", {Color = Warna.UnguMuda, Thickness = 1}, dot)
    local lb = buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 36, 0, 0),
      Size = UDim2.new(1, -46, 1, 0),
      FontFace = fnt("med"),
      TextSize = 13,
      TextColor3 = Warna.TeksGelap,
      TextXAlignment = Enum.TextXAlignment.Left,
      Text = label,
    }, row)
    ModeDots[modeKey] = function(active)
      dot.BackgroundColor3 = active and Warna.Ungu or Warna.AbuTeks
      lb.TextColor3 = active and Warna.TeksGelap or Warna.AbuTeks
    end
    row.MouseButton1Click:Connect(function()
      ripple(row, Warna.Putih)
      setPipeMode(modeKey)
    end)
    return row
  end

  -- ===== TAB SYSTEM =====================================
  kontenSystem = buat("Frame", {
    Position = UDim2.new(0, 0, 0, 80),
    Size = UDim2.new(1, 0, 1, -110),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
  }, panel)
  table.insert(kontenTabs, kontenSystem)

  scrollSystem = buat("ScrollingFrame", {
    Position = UDim2.new(0, 12, 0, 2),
    Size = UDim2.new(1, -24, 1, -6),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Warna.Ungu,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
  }, kontenSystem)
  buat("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, scrollSystem)

  buatHeader(scrollSystem, "Studio Tabung")
  buatToggleRow(scrollSystem, "Tabung Fleksibel (Studio)", "Ctrl+Klik", "Tube")
  buatToggleRow(scrollSystem, "Auto Bunny Hop", "L", "Bhop")

  buatHeader(scrollSystem, "Kontrol")
  buatInfoCard(scrollSystem,
    "🖱 Ctrl + Klik kiri di tanah/dinding lalu TARIK → buat tabung\n"
    .. "🖱 Ctrl + Klik pada tabung lalu TARIK → geser tabung\n"
    .. "🖱🖱 Klik 2× cepat pada tabung → hapus tabung\n"
    .. "⌨️ L = Bunny Hop ON/OFF (tekan W/A/S/D untuk stop)\n"
    .. "⌨️ G = buka/tutup menu   Esc = batal draft")

  buatHeader(scrollSystem, "Info")
  do
    local userTeks = "👤 User: " .. tostring(LocalPlayer.Name) .. " (" .. tostring(LocalPlayer.DisplayName) .. ")\n"
      .. "💻 Device: " .. (UserInputService.TouchEnabled and not UserInputService.MouseEnabled and "HP" or "PC")
    pcall(function()
      if type(identifyexecutor) == "function" then
        userTeks = userTeks .. "\n🔧 Executor: " .. tostring(identifyexecutor())
      elseif type(getexecutorname) == "function" then
        userTeks = userTeks .. "\n🔧 Executor: " .. tostring(getexecutorname())
      end
    end)
    buatInfoCard(scrollSystem, userTeks)
  end

  buatActionRow(scrollSystem, "🗑 Hapus Script", Warna.Merah, function() unloadScript() end)

  -- ===== TAB TABUNG =====================================
  kontenTabung = buat("Frame", {
    Position = UDim2.new(0, 0, 0, 80),
    Size = UDim2.new(1, 0, 1, -110),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
  }, panel)

  scrollTabung = buat("ScrollingFrame", {
    Position = UDim2.new(0, 12, 0, 2),
    Size = UDim2.new(1, -24, 1, -6),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Warna.Ungu,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
  }, kontenTabung)
  buat("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, scrollTabung)

  buatHeader(scrollTabung, "Daftar Tabung")
  local duo = buat("Frame", {
    BackgroundColor3 = Warna.AbuItem,
    Size = UDim2.new(1, 0, 0, 30),
    LayoutOrder = nextOrder(),
  }, scrollTabung)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, duo)
  countLabel = buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 10, 0, 0),
    Size = UDim2.new(1, -130, 1, 0),
    FontFace = fnt("med"),
    TextSize = 12,
    TextColor3 = Warna.TeksGelap,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "0 tabung aktif",
  }, duo)
  local refreshBtn = buat("TextButton", {
    BackgroundColor3 = Warna.Biru,
    Size = UDim2.fromOffset(112, 22),
    Position = UDim2.new(1, -120, 0.5, -11),
    FontFace = fnt("bold"),
    TextSize = 11,
    TextColor3 = Warna.Putih,
    Text = "🔄 Refresh Jarak",
    AutoButtonColor = false,
  }, duo)
  buat("UICorner", {CornerRadius = UDim.new(0, 6)}, refreshBtn)
  refreshBtn.MouseButton1Click:Connect(function()
    ripple(refreshBtn, Warna.Putih)
    State.SortByDist = true
    if refreshList then refreshList() end
    toast("Daftar diurutkan dari jarak terdekat", Warna.Biru)
  end)

  listHolder = buat("Frame", {
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    LayoutOrder = nextOrder(),
  }, scrollTabung)
  buat("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, listHolder)

  buatHeader(scrollTabung, "Mode Warna")
  buatModeRow(scrollTabung, "✨ Neon Lembut", "neon")
  buatModeRow(scrollTabung, "🧊 Transparan (Es)", "transparan")

  buatHeader(scrollTabung, "Cloud Save / Kode Penyimpanan")
  local codeRow = buat("Frame", {
    BackgroundColor3 = Warna.AbuItem,
    Size = UDim2.new(1, 0, 0, 34),
    LayoutOrder = nextOrder(),
  }, scrollTabung)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, codeRow)
  codeBox = buat("TextBox", {
    BackgroundColor3 = Warna.Hitam2,
    Size = UDim2.new(1, -16, 0, 22),
    Position = UDim2.new(0, 8, 0.5, -11),
    FontFace = fnt("reg"),
    TextSize = 13,
    TextColor3 = Warna.Putih,
    PlaceholderText = "kode: es-ab12-cd34 / jb-123... / URL",
    PlaceholderColor3 = Warna.AbuTeks,
    Text = "",
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClipsDescendants = true,
  }, codeRow)
  buat("UICorner", {CornerRadius = UDim.new(0, 6)}, codeBox)

  buatActionRow(scrollTabung, "☁️ Simpan Cloud + Salin Kode", Warna.Ungu, function() saveCloud() end)
  buatActionRow(scrollTabung, "📋 Salin Kode", Warna.Biru, function() copyCodeNow(false) end)
  buatActionRow(scrollTabung, "⬇️ Impor Tabung dari Kode", Warna.Hijau2, function() importCloud() end)
  buatActionRow(scrollTabung, "🗑 Hapus Semua Tabung", Warna.Merah, function() deleteAllTubes() end)

  table.insert(kontenTabs, kontenTabung)
end

buildUI()

-- [17] FOOTER (drag area) + BRACKET POJOK ---------------
local function buildFX()
  local footer = buat("Frame", {
    Size = UDim2.new(1, 0, 0, 30),
    Position = UDim2.new(0, 0, 1, -30),
    BackgroundColor3 = Warna.Hitam2,
    BorderSizePixel = 0,
  }, panel)
  buat("UICorner", {CornerRadius = UDim.new(0, 11)}, footer)
  buatDraggable(footer, root)
  buatDraggable(header, root)

  local function bracket(ax, ay, px, py, warna)
    local bar1 = buat("Frame", {AnchorPoint = Vector2.new(ax, ay),
      Position = UDim2.new(px, ax == 1 and -8 or 8, py, ay == 1 and -8 or 8),
      Size = UDim2.fromOffset(14, 3), BackgroundColor3 = warna, BorderSizePixel = 0, ZIndex = 3}, outer)
    local bar2 = buat("Frame", {AnchorPoint = Vector2.new(ax, ay),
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


-- [20] LOGIKA UTAMA -------------------------------------
local function initLogic()

  local partToTube = {}

  -- [A] KONTAINER TABUNG (client-side saja) --------------
  pcall(function()
    local lama = Workspace:FindFirstChild("IcePipeStudio_Client")
    if lama then lama:Destroy() end
  end)
  tubeFolder = Instance.new("Folder")
  tubeFolder.Name = "IcePipeStudio_Client"
  pcall(function() tubeFolder.Parent = Workspace end)
  previewFolder = Instance.new("Folder")
  previewFolder.Name = "IcePipePreview"
  previewFolder.Parent = tubeFolder
  nextTubeId = 1

  rayCursorParams = RaycastParams.new()
  rayCursorParams.FilterType = Enum.RaycastFilterType.Exclude
  rayCursorParams.IgnoreWater = true
  raySnapParams = RaycastParams.new()
  raySnapParams.FilterType = Enum.RaycastFilterType.Exclude
  raySnapParams.IgnoreWater = true

  local function updateRayFilters()
    local c = getChar()
    if c then
      rayCursorParams.FilterDescendantsInstances = {c, previewFolder}
      raySnapParams.FilterDescendantsInstances = {c, tubeFolder}
    else
      rayCursorParams.FilterDescendantsInstances = {previewFolder}
      raySnapParams.FilterDescendantsInstances = {tubeFolder}
    end
  end
  updateRayFilters()
  catat(LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if not State.Removed then updateRayFilters() end
  end))

  -- [B] MODE WARNA ---------------------------------------
  local MODES = {
    neon = {
      material = Enum.Material.Neon, transparency = 0.12, reflectance = 0,
      colors = {Color3.fromRGB(150, 205, 255), Color3.fromRGB(187, 167, 255)},
    },
    transparan = {
      material = Enum.Material.Glass, transparency = 0.62, reflectance = 0.03,
      colors = {Color3.fromRGB(214, 236, 255), Color3.fromRGB(205, 196, 255)},
    },
  }
  local PREVIEW_OK = Color3.fromRGB(150, 230, 255)
  local PREVIEW_BAD = Color3.fromRGB(255, 90, 90)

  -- [C] RAYCAST ENGINE -----------------------------------
  local function cursorRay()
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local m = UserInputService:GetMouseLocation()
    local ray = cam:ViewportPointToRay(m.X, m.Y)
    local okRes, res = pcall(function()
      return Workspace:Raycast(ray.Origin, ray.Direction * 1000, rayCursorParams)
    end)
    if okRes then return res end
    return nil
  end

  local function rayDown(x, y, z)
    local okRes, res = pcall(function()
      return Workspace:Raycast(Vector3.new(x, y + 80, z), Vector3.new(0, -400, 0), raySnapParams)
    end)
    if okRes then return res end
    return nil
  end

  local function rayAlong(p, n)
    local okRes, res = pcall(function()
      return Workspace:Raycast(p + n * 1.4, -n * 6, raySnapParams)
    end)
    if okRes then return res end
    return nil
  end

  local LIFT = CFG.THICK * 0.45 -- tabung menempel setengah badan di permukaan

  local function snapPoint(p, wallMode, n)
    local hit
    if wallMode and n then
      hit = rayAlong(p, n)
    else
      hit = rayDown(p.X, p.Y, p.Z)
    end
    if not hit then return nil end
    return hit.Position + hit.Normal * LIFT
  end

  local function dedupPts(pts)
    local out = {}
    for _, p in ipairs(pts) do
      local last = out[#out]
      if not last or (p - last).Magnitude > 0.08 then
        table.insert(out, p)
      end
    end
    return out
  end

  -- Bentuk jalur fleksibel: sampling kontur permukaan (tanah: turun ke bawah;
  -- dinding: ray sepanjang normal permukaan awal).
  local function buildPath(a, an, b)
    local wallMode = an and (math.abs(an.Y) < 0.5)
    local pts = {}
    if wallMode then
      local d = b - a
      local dist = d.Magnitude
      if dist < 0.05 then
        local s = snapPoint(a, true, an)
        if not s then return nil, false end
        table.insert(pts, s)
        return pts, true
      end
      local steps = math.clamp(math.ceil(dist / CFG.STEP), 1, CFG.MAX_SEG)
      for i = 0, steps do
        local t = i / steps
        local p = a + d.Unit * (dist * t)
        local s = snapPoint(p, true, an)
        if not s then return nil, false end
        table.insert(pts, s)
      end
    else
      local flat = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
      local dist = flat.Magnitude
      if dist < 0.05 then
        local s = snapPoint(a, false)
        if not s then return nil, false end
        table.insert(pts, s)
        return pts, true
      end
      local steps = math.clamp(math.ceil(dist / CFG.STEP), 1, CFG.MAX_SEG)
      for i = 0, steps do
        local t = i / steps
        local x = a.X + flat.X * t
        local z = a.Z + flat.Z * t
        local y = a.Y + (b.Y - a.Y) * t
        local s = snapPoint(Vector3.new(x, y, z), false)
        if not s then return nil, false end
        table.insert(pts, s)
      end
    end
    return dedupPts(pts), true
  end

  -- Untuk geser tabung: geser semua titik lalu snap ulang ke permukaan baru.
  local function movePathTube(t, grabPos, grabOffset)
    local delta = (grabPos + grabOffset) - t.points[1]
    local raw = {}
    for _, p in ipairs(t.points) do
      local s = snapPoint(p + delta, t.wallMode, t.normal)
      if not s then return nil, false end
      table.insert(raw, s)
    end
    local pts = dedupPts(raw)
    if #pts < 2 then return nil, false end
    return pts, true
  end

  -- [D] GEOMETRI + RENDER --------------------------------
  local function pathGeometry(pts)
    local items = {}
    local n = #pts
    if n < 2 then return items end
    local ci = 0
    for i = 1, n - 1 do
      local A, B = pts[i], pts[i + 1]
      local d = B - A
      local len = d.Magnitude
      if len > 0.02 then
        ci += 1
        table.insert(items, {
          kind = "cyl",
          cf = CFrame.lookAt(A + d * 0.5, B) * CFrame.Angles(0, math.rad(90), 0),
          len = len, ci = ci,
        })
      end
    end
    -- sambungan siku: bola di ujung + di setiap belokan (corner vertex)
    for i = 1, n do
      local isEnd = (i == 1 or i == n)
      local corner = false
      if not isEnd then
        local d1 = pts[i] - pts[i - 1]
        local d2 = pts[i + 1] - pts[i]
        if d1.Magnitude > 0.05 and d2.Magnitude > 0.05 then
          corner = d1.Unit:Dot(d2.Unit) < math.cos(math.rad(10))
        end
      end
      if isEnd or corner then
        table.insert(items, {kind = "ball", cf = CFrame.new(pts[i]), ci = ci})
      end
    end
    return items
  end

  local function pathLength(pts)
    local total = 0
    for i = 1, #pts - 1 do
      total += (pts[i + 1] - pts[i]).Magnitude
    end
    return total
  end

  local function renderFinal(t, items)
    local m = MODES[t.mode] or MODES.neon
    for _, it in ipairs(items) do
      local p = Instance.new("Part")
      if it.kind == "cyl" then
        p.Shape = Enum.PartType.Cylinder
        p.Size = Vector3.new(it.len + 0.3, CFG.THICK, CFG.THICK)
      else
        p.Shape = Enum.PartType.Ball
        p.Size = Vector3.new(CFG.THICK, CFG.THICK, CFG.THICK)
      end
      p.CFrame = it.cf
      p.Anchored = true
      p.CanCollide = true
      p.CanTouch = false
      p.CanQuery = true
      p.CastShadow = false
      p.TopSurface = Enum.SurfaceType.Smooth
      p.BottomSurface = Enum.SurfaceType.Smooth
      p.Name = "IcePipePart"
      p.Material = m.material
      p.Transparency = m.transparency
      p.Reflectance = m.reflectance
      p.Color = m.colors[(it.ci % 2) + 1]
      p.Parent = tubeFolder
      table.insert(t.parts, p)
      t.ciList[#t.ciList + 1] = it.ci
      partToTube[p] = t
    end
  end

  applyModeAll = function()
    for _, t in ipairs(Tubes) do
      local m = MODES[t.mode] or MODES.neon
      for i, p in ipairs(t.parts) do
        p.Material = m.material
        p.Transparency = m.transparency
        p.Reflectance = m.reflectance
        p.Color = m.colors[((t.ciList[i] or 0) % 2) + 1]
      end
    end
  end

  setPipeMode = function(m)
    if m ~= "neon" and m ~= "transparan" then return end
    State.PipeMode = m
    for key, fn in pairs(ModeDots) do fn(key == m) end
    applyModeAll()
    toast("Mode warna: " .. (m == "neon" and "Neon Lembut" or "Transparan (Es)"), Warna.Ungu)
  end

  -- [E] PREVIEW (pool biar hemat instance) ----------------
  local previewPool = {cyl = {}, ball = {}}
  local function poolGet(kind, i)
    local arr = previewPool[kind]
    local p = arr[i]
    if not p then
      p = Instance.new("Part")
      if kind == "cyl" then
        p.Shape = Enum.PartType.Cylinder
      else
        p.Shape = Enum.PartType.Ball
      end
      p.Anchored = true
      p.CanCollide = false
      p.CanTouch = false
      p.CanQuery = false
      p.CastShadow = false
      p.Material = Enum.Material.Neon
      p.Name = "IcePipePreview"
      p.Parent = previewFolder
      arr[i] = p
    end
    return p
  end

  local function renderPreview(items, valid)
    local warna = valid and PREVIEW_OK or PREVIEW_BAD
    local usedCyl, usedBall = 0, 0
    for _, it in ipairs(items) do
      local p
      if it.kind == "cyl" then
        usedCyl += 1
        p = poolGet("cyl", usedCyl)
        p.Size = Vector3.new(it.len + 0.3, CFG.THICK, CFG.THICK)
      else
        usedBall += 1
        p = poolGet("ball", usedBall)
        p.Size = Vector3.new(CFG.THICK, CFG.THICK, CFG.THICK)
      end
      p.CFrame = it.cf
      p.Color = warna
      p.Transparency = 0.25
    end
    for i = usedCyl + 1, #previewPool.cyl do previewPool.cyl[i].Transparency = 1 end
    for i = usedBall + 1, #previewPool.ball do previewPool.ball[i].Transparency = 1 end
  end

  local function clearPreview()
    for _, arr in pairs(previewPool) do
      for _, p in ipairs(arr) do p.Transparency = 1 end
    end
  end

  -- [F] DRAFT: BUAT / GESER / HAPUS -----------------------
  draft = nil

  local function updateDraft()
    if not draft then return end
    local now = os.clock()
    if now - (draft.lastBuild or 0) < 0.07 then return end
    draft.lastBuild = now
    local hit = cursorRay()
    local pts, ok
    if draft.kind == "create" then
      if hit then
        pts, ok = buildPath(draft.anchorPos, draft.anchorNormal, hit.Position)
      else
        pts, ok = nil, false
      end
    else
      if hit then
        pts, ok = movePathTube(draft.tube, hit.Position, draft.grabOffset)
      else
        pts, ok = nil, false
      end
    end
    draft.points = pts
    draft.ok = false
    draft.items = {}
    if ok and pts and #pts >= 2 then
      local total = pathLength(pts)
      if total >= 0.5 and total <= CFG.MAX_LEN then
        draft.ok = true
        draft.len = total
        draft.items = pathGeometry(pts)
      end
    end
    renderPreview(draft.items, draft.ok)
  end

  local function createTubeFromPoints(pts, mode, wallMode, normal)
    if #Tubes >= CFG.MAX_TUBES then return nil end
    local t = {
      id = nextTubeId,
      name = "Tabung #" .. tostring(nextTubeId),
      points = pts,
      parts = {},
      ciList = {},
      mode = (mode == "transparan") and "transparan" or "neon",
      wallMode = wallMode and true or false,
      normal = normal,
    }
    nextTubeId += 1
    renderFinal(t, pathGeometry(pts))
    table.insert(Tubes, t)
    return t
  end

  local function deleteTube(t)
    for _, p in ipairs(t.parts) do
      partToTube[p] = nil
      pcall(function() p:Destroy() end)
    end
    for i, tt in ipairs(Tubes) do
      if tt == t then
        table.remove(Tubes, i)
        break
      end
    end
    refreshList()
    toast(t.name .. " dihapus", Warna.Merah)
  end

  deleteAllTubes = function()
    local n = #Tubes
    for _, t in ipairs(Tubes) do
      for _, p in ipairs(t.parts) do
        partToTube[p] = nil
        pcall(function() p:Destroy() end)
      end
    end
    Tubes = {}
    table.clear(partToTube)
    refreshList()
    if n > 0 then
      toast(n .. " tabung dihapus semua", Warna.Merah)
    end
  end

  local function finalizeCreate()
    local d = draft
    draft = nil
    clearPreview()
    if not d.ok or not d.points or #d.points < 2 then
      toast("Dibatalkan: permukaan tidak sah (tidak boleh melayang)", Warna.Merah)
      return
    end
    local t = createTubeFromPoints(d.points, State.PipeMode, d.anchorWall, d.anchorNormal)
    if not t then
      toast("Maksimum " .. CFG.MAX_TUBES .. " tabung tercapai", Warna.Merah)
      return
    end
    toast("✓ " .. t.name .. " — " .. fmt1(d.len or 0) .. " stud", Warna.Hijau)
    refreshList()
  end

  local function finalizeMove()
    local d = draft
    draft = nil
    clearPreview()
    if not d.ok or not d.points or #d.points < 2 then
      toast("Pindah dibatalkan: permukaan tidak sah", Warna.Merah)
      return
    end
    local t = d.tube
    for _, p in ipairs(t.parts) do
      partToTube[p] = nil
      pcall(function() p:Destroy() end)
    end
    t.parts = {}
    t.ciList = {}
    t.points = d.points
    renderFinal(t, pathGeometry(d.points))
    refreshList()
    toast("✓ " .. t.name .. " dipindah", Warna.Hijau)
  end

  -- [G] INPUT: Ctrl+Klik buat/geser, klik 2x hapus --------
  local lastClickT, lastClickTube = 0, nil

  catat(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if State.Removed then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
    and input.UserInputType ~= Enum.UserInputType.Touch then return end
    if gameProcessed then return end
    if not State.TubeOn then return end
    if draft then return end
    local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
      or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
    local hit = cursorRay()
    if ctrl then
      if hit and partToTube[hit.Instance] then
        draft = {
          kind = "move",
          tube = partToTube[hit.Instance],
          grabOffset = partToTube[hit.Instance].points[1] - hit.Position,
          lastBuild = 0,
        }
      elseif hit and hit.Instance:IsA("BasePart") then
        draft = {
          kind = "create",
          anchorPos = hit.Position,
          anchorNormal = hit.Normal,
          anchorWall = math.abs(hit.Normal.Y) < 0.5,
          lastBuild = 0,
        }
        toast("Mode buat: tarik ke tujuan lalu lepas klik", Warna.Biru)
      end
    else
      local now = os.clock()
      local t = hit and partToTube[hit.Instance] or nil
      if t and lastClickTube == t and (now - lastClickT) < CFG.CLICK_WINDOW then
        lastClickT, lastClickTube = 0, nil
        deleteTube(t)
      else
        lastClickT, lastClickTube = now, t
      end
    end
  end))

  catat(UserInputService.InputEnded:Connect(function(input)
    if State.Removed then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
    and input.UserInputType ~= Enum.UserInputType.Touch then return end
    if not draft then return end
    if draft.kind == "create" then
      finalizeCreate()
    else
      finalizeMove()
    end
  end))

  catat(UserInputService.InputChanged:Connect(function(input)
    if not draft then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
      draft.lastBuild = 0
    end
  end))

  catat(RunService.Heartbeat:Connect(function()
    if State.Removed then return end
    if draft and State.TubeOn then
      pcall(updateDraft)
    end
  end))

  -- [H] SETTERS: TABUNG & BUNNY HOP -----------------------
  local function syncNotify(name, v, silent, label)
    local sw = Switches[name]
    if sw then sw.set(v) end
    if not silent then
      toast(label .. ": " .. (v and "ON" or "OFF"), v and Warna.Hijau or Warna.Merah)
    end
  end

  Setters.Tube = function(v, silent)
    if State.TubeOn == v then return end
    State.TubeOn = v
    if not v then
      draft = nil
      clearPreview()
    else
      updateRayFilters()
      if not silent then
        toast("Studio AKTIF — Ctrl+Klik tanah lalu tarik", Warna.Hijau)
      end
    end
    syncNotify("Tube", v, silent, "Tabung Fleksibel")
  end

  Setters.Bhop = function(v, silent)
    if State.BhopOn == v then return end
    State.BhopOn = v
    pcall(function() RunService:UnbindFromRenderStep("ICE_BHOP") end)
    if v then
      RunService:BindToRenderStep("ICE_BHOP", Enum.RenderPriority.Character.Value + 1, function()
        if not State.BhopOn or State.Removed then return end
        local h, hrp = cachedHum, cachedHrp
        if not (h and h.Parent and hrp and hrp.Parent) then
          refreshCharCache()
          h, hrp = cachedHum, cachedHrp
        end
        if not (h and h.Parent) or h.Health <= 0 then
          if State.BhopOn then setFeature("Bhop", false, true) end
          return
        end
        if h.SeatPart or h.Sit then return end
        local cam = Workspace.CurrentCamera
        if cam then
          local look = cam.CFrame.LookVector
          local flat = Vector3.new(look.X, 0, look.Z)
          if flat.Magnitude > 0.01 then
            h:Move(flat.Unit, false)
          end
        end
        if h.FloorMaterial ~= Enum.Material.Air then
          h.Jump = true
        end
      end)
    end
    syncNotify("Bhop", v, silent, "Auto Bunny Hop")
  end

  -- [I] CLOUD SAVE / KODE ---------------------------------
  local CLOUD_WRITE = "https://textdb.dev/api/data/"
  local CLOUD_READS = {"https://textdb.dev/api/data/", "https://textdb.online/"}

  local function httpReq(opts)
    local req = nil
    pcall(function()
      if type(http_request) == "function" then
        req = http_request
      elseif type(http_request) == "table" and type(http_request.request) == "function" then
        req = http_request.request
      elseif type(syn) == "table" and type(syn.request) == "function" then
        req = syn.request
      elseif type(request) == "function" then
        req = request
      elseif type(http) == "table" and type(http.request) == "function" then
        req = http.request
      end
    end)
    if type(req) == "function" then
      local ok, res = pcall(req, opts)
      if ok and type(res) == "table" then
        return true, res.Body, res.StatusCode, res.Headers
      elseif ok and type(res) == "string" then
        return true, res, 200, nil
      end
      return false, "request gagal: " .. tostring(res)
    end
    local ok2, res2 = pcall(function()
      return HttpService:RequestAsync({
        Url = opts.Url, Method = opts.Method or "GET",
        Headers = opts.Headers, Body = opts.Body,
      })
    end)
    if ok2 and type(res2) == "table" then
      return res2.Success, res2.Body, res2.StatusCode, res2.Headers
    end
    return false, "HTTP tidak tersedia: " .. tostring(res2)
  end

  local function genCode()
    local chars = "abcdefghjkmnpqrstuvwxyz23456789"
    local function seg(n)
      local r = {}
      for _ = 1, n do
        local j = math.random(#chars)
        r[#r + 1] = chars:sub(j, j)
      end
      return table.concat(r)
    end
    return "es-" .. seg(4) .. "-" .. seg(4)
  end

  local function copyToClipboard(teks)
    local ok = false
    pcall(function() setclipboard(teks) ok = true end)
    if not ok then pcall(function() toclipboard(teks) ok = true end) end
    if not ok then pcall(function() syn.set_clipboard(teks) ok = true end) end
    return ok
  end

  copyCodeNow = function(diam)
    local code = State.CloudCode
    if not code then
      toast("Belum ada kode — tekan Simpan Cloud dulu", Warna.Kuning)
      return
    end
    if codeBox then codeBox.Text = code end
    local ok = copyToClipboard(code)
    if not diam then
      if ok then
        toast("Kode disalin: " .. code, Warna.Hijau)
      else
        toast("Clipboard tidak tersedia — salin manual: " .. code, Warna.Kuning)
      end
    end
  end

  local function serializeTubes()
    local out = {v = 1, app = "icepipe", tubes = {}}
    for _, t in ipairs(Tubes) do
      local pts = {}
      for _, p in ipairs(t.points) do
        pts[#pts + 1] = {round2(p.X), round2(p.Y), round2(p.Z)}
      end
      local n = nil
      if t.normal then
        n = {round2(t.normal.X), round2(t.normal.Y), round2(t.normal.Z)}
      end
      table.insert(out.tubes, {m = t.mode, w = t.wallMode and 1 or 0, n = n, p = pts})
    end
    return HttpService:JSONEncode(out)
  end

  local function normalizeCode(raw)
    local s = tostring(raw or "")
    s = s:gsub("%s+", "")
    local afterSlash = s:match("/([^/]+)$")
    if afterSlash then s = afterSlash end
    return s:match("[%w%-]+") or ""
  end

  saveCloud = function()
    if #Tubes == 0 then
      toast("Belum ada tabung untuk disimpan", Warna.Kuning)
      return
    end
    toast("Menyimpan " .. #Tubes .. " tabung ke cloud...", Warna.Biru)
    task.spawn(function()
      local payload = serializeTubes()
      local code = State.CloudCode
      local kind = State.CloudKind
      local saved = false
      if kind == "jsonblob" and code and code:sub(1, 3) == "jb-" then
        local ok, b, sc = httpReq({
          Url = "https://jsonblob.com/api/jsonBlob/" .. code:sub(4),
          Method = "PUT", Body = payload,
          Headers = {["Content-Type"] = "application/json"},
        })
        if ok and sc and sc >= 200 and sc < 300 then saved = true end
      end
      if not saved and kind ~= "jsonblob" then
        code = code or genCode()
        kind = "textdb"
        local ok, b, sc = httpReq({
          Url = CLOUD_WRITE .. code, Method = "POST",
          Body = payload, Headers = {["Content-Type"] = "text/plain"},
        })
        if ok and b and #b > 0 and (not sc or (sc >= 200 and sc < 300)) then
          saved = true
        end
      end
      if not saved then
        local ok, b, sc, hdr = httpReq({
          Url = "https://jsonblob.com/api/jsonBlob", Method = "POST",
          Body = payload, Headers = {["Content-Type"] = "application/json"},
        })
        local loc = nil
        if hdr then loc = hdr.Location or hdr.location end
        local id = loc and tostring(loc):match("/(%d+)%s*$")
        if ok and id then
          State.CloudCode = "jb-" .. id
          State.CloudKind = "jsonblob"
          saved = true
        end
      end
      if saved and kind == "textdb" then
        State.CloudCode = code
        State.CloudKind = "textdb"
      end
      if saved then
        if codeBox then codeBox.Text = State.CloudCode end
        copyToClipboard(State.CloudCode)
        toast("✓ Tersimpan & kode disalin: " .. State.CloudCode, Warna.Hijau)
      else
        toast("Gagal simpan — executor tidak mengizinkan HTTP POST", Warna.Merah)
      end
    end)
  end

  importCloud = function()
    local code = normalizeCode(codeBox and codeBox.Text or "")
    if #code < 4 or not code:find("-") then
      toast("Isi kode dulu di kolom (mis. es-ab12-cd34)", Warna.Kuning)
      return
    end
    toast("Mengimpor tabung dari kode " .. code .. "...", Warna.Biru)
    task.spawn(function()
      local body = nil
      if code:sub(1, 3) == "jb-" then
        local ok, b = httpReq({Url = "https://jsonblob.com/api/jsonBlob/" .. code:sub(4), Method = "GET"})
        if ok and b and #b > 0 then body = b end
      else
        for _, host in ipairs(CLOUD_READS) do
          local ok, b = httpReq({Url = host .. code, Method = "GET"})
          if ok and b and #b > 0 then
            body = b
            break
          end
        end
      end
      if not body then
        toast("Kode tidak ditemukan / HTTP GET tidak tersedia", Warna.Merah)
        return
      end
      local okD, data = pcall(function() return HttpService:JSONDecode(body) end)
      if not okD or type(data) ~= "table" or type(data.tubes) ~= "table" then
        toast("Data pada kode tidak valid", Warna.Merah)
        return
      end
      local n = 0
      for _, rt in ipairs(data.tubes) do
        if #Tubes >= CFG.MAX_TUBES then break end
        if type(rt) == "table" and type(rt.p) == "table" and #rt.p >= 2 and #rt.p <= CFG.MAX_SEG + 10 then
          local pts = {}
          local valid = true
          for _, q in ipairs(rt.p) do
            if type(q) == "table" and #q >= 3
            and type(q[1]) == "number" and type(q[2]) == "number" and type(q[3]) == "number" then
              pts[#pts + 1] = Vector3.new(q[1], q[2], q[3])
            else
              valid = false
              break
            end
          end
          if valid and #pts >= 2 then
            local nrm = nil
            if type(rt.n) == "table" and type(rt.n[1]) == "number"
            and type(rt.n[2]) == "number" and type(rt.n[3]) == "number" then
              nrm = Vector3.new(rt.n[1], rt.n[2], rt.n[3])
            end
            local t = createTubeFromPoints(dedupPts(pts), rt.m, rt.w == 1, nrm)
            if t then n += 1 end
          end
        end
      end
      if n > 0 then
        refreshList()
        toast("✓ Impor OK — " .. n .. " tabung dimuat", Warna.Hijau)
      else
        toast("Tidak ada tabung valid dalam kode itu", Warna.Merah)
      end
    end)
  end

  -- [J] DAFTAR TABUNG -------------------------------------
  local function tubeDistance(t)
    local c = getChar()
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local best = nil
    for i = 1, #t.points, 2 do
      local d = (t.points[i] - hrp.Position).Magnitude
      if not best or d < best then best = d end
    end
    return best
  end

  refreshList = function()
    if not listHolder then return end
    for _, c in ipairs(listHolder:GetChildren()) do
      if c:IsA("Frame") then c:Destroy() end
    end
    local entries = {}
    for _, t in ipairs(Tubes) do
      entries[#entries + 1] = {t = t, dist = tubeDistance(t)}
    end
    if State.SortByDist then
      table.sort(entries, function(a, b)
        local da = a.dist or math.huge
        local db = b.dist or math.huge
        return da < db
      end)
    end
    for idx, e in ipairs(entries) do
      local t = e.t
      local row = buat("Frame", {
        BackgroundColor3 = Warna.AbuItem,
        Size = UDim2.new(1, 0, 0, 38),
        BorderSizePixel = 0,
        LayoutOrder = idx,
      }, listHolder)
      buat("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
      buat("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 3),
        Size = UDim2.new(1, -110, 0, 16),
        FontFace = fnt("bold"),
        TextSize = 12,
        TextColor3 = Warna.TeksGelap,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = t.name,
      }, row)
      local distTeks = e.dist and (fmt1(e.dist) .. " stud") or "—"
      local chip = buat("TextLabel", {
        BackgroundColor3 = Warna.Card2,
        Position = UDim2.new(1, -98, 0, 4),
        Size = UDim2.fromOffset(90, 15),
        FontFace = fnt("bold"),
        TextSize = 10,
        TextColor3 = Warna.BiruMuda,
        Text = "jarak " .. distTeks,
      }, row)
      buat("UICorner", {CornerRadius = UDim.new(0, 6)}, chip)
      buat("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 20),
        Size = UDim2.new(1, -20, 0, 14),
        FontFace = fnt("reg"),
        TextSize = 11,
        TextColor3 = Warna.AbuTeks,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = fmt1(pathLength(t.points)) .. " stud · " .. tostring(#t.points - 1) .. " segmen · "
          .. (t.mode == "neon" and "Neon Lembut" or "Transparan")
          .. (t.wallMode and " · dinding" or " · tanah"),
      }, row)
    end
    if countLabel then
      countLabel.Text = tostring(#Tubes) .. " tabung aktif"
    end
  end

  -- [K] GUI OPEN/CLOSE + KEYBIND --------------------------
  local function minimizeGui()
    if not root.Visible then return end
    bunyi(CFG.SND_PING, 0.3, 0.75)
    root.Visible = false
  end
  local function bukaGui()
    fitPanel()
    bunyi(CFG.SND_PING, 0.35, 1.15)
    root.Visible = true
  end
  togglePanel = function()
    if root.Visible then minimizeGui() else bukaGui() end
  end
  minBtn.MouseButton1Click:Connect(function()
    ripple(minBtn, Warna.Ungu2)
    minimizeGui()
  end)

  catat(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if State.Removed then return end
    local kc = input.KeyCode
    if (kc == Enum.KeyCode.W or kc == Enum.KeyCode.A or kc == Enum.KeyCode.S or kc == Enum.KeyCode.D)
    and not UserInputService:GetFocusedTextBox() and State.BhopOn then
      setFeature("Bhop", false)
      return
    end
    if gameProcessed then return end
    if UserInputService:GetFocusedTextBox() then return end
    if kc == CFG.TOGGLE_KEY then
      togglePanel()
    elseif kc == CFG.BHOP_KEY then
      setFeature("Bhop", not State.BhopOn)
    elseif kc == Enum.KeyCode.Escape then
      if draft then
        draft = nil
        clearPreview()
        toast("Draft dibatalkan", Warna.Kuning)
      end
    end
  end))

  -- [L] UNLOAD + WATCHDOG ---------------------------------
  unloadScript = function(tenang)
    if State.Removed then return end
    State.Removed = true
    draft = nil
    pcall(function() RunService:UnbindFromRenderStep("ICE_BHOP") end)
    pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.Default end)
    for _, c in ipairs(semuaKoneksi) do
      pcall(function() c:Disconnect() end)
    end
    table.clear(semuaKoneksi)
    warn("[IcePipe] Tabung ikut dihapus — pastikan sudah simpan cloud sebelumnya!")
    pcall(function() if tubeFolder then tubeFolder:Destroy() end end)
    tubeFolder, previewFolder = nil, nil
    pcall(function() if screenGui then screenGui:Destroy() end end)
    _G.__ICEPIPE_TOKEN__ = nil
    pcall(function() GENVS.ICEPIPE_API = nil end)
    pcall(function()
      if script and script.Parent then
        script.Disabled = true
        script:Destroy()
      end
    end)
    print("[IcePipe] Script dihapus total ✔")
  end

  task.spawn(function()
    while not State.Removed do
      if _G.__ICEPIPE_TOKEN__ ~= MY_TOKEN or not screenGui.Parent then
        local adaPenerus = (_G.__ICEPIPE_TOKEN__ ~= MY_TOKEN)
        pcall(function() unloadScript(adaPenerus) end)
        break
      end
      task.wait(0.5)
    end
  end)

  -- [M] INISIALISASI --------------------------------------
  for key, fn in pairs(ModeDots) do fn(key == State.PipeMode) end
  refreshList()
  setTab(1)
  task.delay(0.15, function()
    local okG, errG = pcall(bukaGui)
    if not okG then
      warn("[IcePipe] bukaGui error: " .. tostring(errG))
    end
  end)
  toast("Ice Pipe Studio siap — aktifkan Tabung di tab SYSTEM", Warna.Ungu)
  print(VERSI_TAG .. " SIAP ✔ — G=GUI | L=BunnyHop | Ctrl+Klik=Tabung")
end

initLogic()

GENVS.ICEPIPE_API = {
  Setters = Setters,
  State = State,
  Tubes = Tubes,
  refresh = function() if refreshList then refreshList() end end,
}

end, function(e)
  local teks = tostring(e)
  print("==================================================")
  print(VERSI_TAG .. " ERROR SAAT LOAD:")
  print(teks)
  pcall(function() print(debug.traceback("", 2)) end)
  print("==================================================")
end)

if not __ICEPIPE_LOAD_OK__ then
  warn(VERSI_TAG .. " Script GAGAL load — lihat error di console executor (di atas).")
end
