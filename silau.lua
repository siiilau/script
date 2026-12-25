-- SILAU FT. SATHI'
local NAMA_SCRIPT = "Silau ft. Sathi'"
local VERSI_TAG = "[" .. NAMA_SCRIPT .. "]"

local __SILAU_SATHI_LOAD_OK__ = xpcall(function()

local RunService = game:GetService("RunService")
if not RunService:IsClient() then
  warn(VERSI_TAG .. " GAGAL: harus jalan di CLIENT!")
  return
end
if not game:IsLoaded() then game.Loaded:Wait() end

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
  warn(VERSI_TAG .. " GAGAL: LocalPlayer belum ada.")
  return
end

local GENVS = _G
pcall(function()
  if type(getgenv) == "function" then
    local g = getgenv()
    if type(g) == "table" then GENVS = g end
  end
end)

local MY_TOKEN = {}
_G.__SILAU_SATHI_TOKEN__ = MY_TOKEN

local CFG = {
  TOGGLE_KEY = Enum.KeyCode.G,
  BHOP_KEY   = Enum.KeyCode.L,
  UI_LEBAR   = 380, UI_TINGGI = 660,
  UI_SCALE_MIN = 0.45, UI_SCALE_MAX = 1.25,
  STEP = 2.5, THICK = 0.5,
  MAX_SEG = 140, MAX_TUBES = 250, MAX_LEN = 350,
  CLICK_WINDOW = 0.35, SLIP_LICIN = 0.06,
  SPEED_MULTIPLIER = 1.0, SWIM_BONUS = 1.025,
  MOON_TURN_MAX = 12, MOON_SMOOTH = 10,
  SLT_WAKTU = 0.25, SLT_DOT = 7, SLT_DOT_Y = 0.60,
  BHOP_MIN_MOVE = 0.05,
  KODE_DEFAULT = "es-prjg-j9me",
  KODE_FILE    = "silau_sathi_kode.txt",
  FUNGSI_FILE  = "silau_sathi_fungsi.txt",
  SOUND_ON = false, TOAST_TABUNG = true, TOAST_FITUR = false,
  SND_PING = "rbxasset://sounds/electronicpingshort.wav",
}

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

local FONT_OK = pcall(function()
  return Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Regular)
end)

local fnt
do
  local cache = {}
  local FP = "rbxasset://fonts/families/Montserrat.json"
  local W = { judul = Enum.FontWeight.Bold, bold = Enum.FontWeight.Bold, semi = Enum.FontWeight.SemiBold, med = Enum.FontWeight.Medium, reg = Enum.FontWeight.Regular }
  local L = { judul = Enum.Font.GothamBold, bold = Enum.Font.GothamBold, semi = Enum.Font.GothamSemibold, med = Enum.Font.GothamMedium, reg = Enum.Font.Gotham }
  fnt = function(k)
    if cache[k] then return cache[k] end
    local v = FONT_OK and Font.new(FP, W[k]) or L[k]
    cache[k] = v
    return v
  end
end
-- HELPER
pcall(function() math.randomseed(os.time() + math.floor((os.clock() % 1) * 100000)) end)

local function buat(class, props, parent)
  local obj = Instance.new(class)
  local isText = (class == "TextLabel" or class == "TextButton" or class == "TextBox")
  for k, v in pairs(props) do
    if k == "FontFace" and isText and not FONT_OK then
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
  return (string.format("%.1f", v):gsub("%.", ","))
end

local function round2(v)
  return math.floor(v * 100 + 0.5) / 100
end

-- STATE & KONEKSI
local semuaKoneksi = {}
local function catat(conn)
  table.insert(semuaKoneksi, conn)
  return conn
end

local State = {
  Removed = false,
  TubeOn = false,
  BhopOn = false,
  BhopDir = nil,
  TeleportOn = false,
  PipeMode = "neon",
  TubeFunc = "pijak",
  SortByDist = false,
  CloudCode = CFG.KODE_DEFAULT,
  CloudKind = "textdb",
  IsSwimming = false,
  TanggaThick = 3, TaliThick = 50, PapanThick = 8, BatuThick = 8,
}

do
  local ok, isi = pcall(function()
    if type(isfile) == "function" and type(readfile) == "function" and isfile(CFG.KODE_FILE) then
      return readfile(CFG.KODE_FILE)
    end
  end)
  if ok and type(isi) == "string" then
    local c = isi:gsub("%s+", ""):match("[%w%-]+")
    if c and #c >= 4 and c:find("-", 1, true) then
      State.CloudCode = c
      State.CloudKind = (c:sub(1, 3) == "jb-") and "jsonblob" or "textdb"
    end
  end
end

do
  local ok, isi = pcall(function()
    if type(isfile) == "function" and type(readfile) == "function" and isfile(CFG.FUNGSI_FILE) then
      return readfile(CFG.FUNGSI_FILE)
    end
  end)
  if ok and isi == "panjat" then
    State.TubeFunc = "panjat"
  end
end

local Setters, Switches = {}, {}
local setFeature, togglePanel, unloadScript, toast
local syncNotify, unloadExtras, rejoin
local refreshList, deleteAllTubes, saveCloud, importCloud, copyCodeNow, setPipeMode, applyModeAll, setTubeFunc
local ModeDots, FuncDots = {}, {}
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

-- UI HELPERS
local function buatDraggable(handle, target, onClickIfClick)
  local dragging, dragStart, startPos, jarak = false, nil, nil, 0
  catat(handle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
      dragging, dragStart, startPos, jarak = true, input.Position, target.Position, 0
    end
  end))
  catat(handle.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
      if dragging and onClickIfClick and jarak < 6 then onClickIfClick() end
      dragging = false
    end
  end))
  catat(UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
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
    Name = "Ripple", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(8, 8),
    BackgroundColor3 = warna or Warna.Putih, BackgroundTransparency = 0.5, BorderSizePixel = 0,
  }, btn)
  buat("UICorner", {CornerRadius = UDim.new(1, 0)}, c)
  local target = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 2.4
  tween(c, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.fromOffset(target, target), BackgroundTransparency = 1})
  task.delay(0.5, function() c:Destroy() end)
end

local function efekTombol(btn, skalaHover)
  local s = buat("UIScale", {Scale = 1}, btn)
  local target = skalaHover or 1.06
  btn.MouseEnter:Connect(function() tween(s, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = target}) end)
  btn.MouseLeave:Connect(function() tween(s, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1}) end)
end

-- SCREENGUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SilauSathiStudio"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 9999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() screenGui.OnTopOfCoreBlur = true end)

local kandidatParent = {}
pcall(function() if gethui then local hui = gethui() if hui then table.insert(kandidatParent, hui) end end end)
pcall(function() table.insert(kandidatParent, game:GetService("CoreGui")) end)
pcall(function() local pg = LocalPlayer:WaitForChild("PlayerGui", 5) if pg then table.insert(kandidatParent, pg) end end)

for _, t in ipairs(kandidatParent) do
  pcall(function()
    local lama = t:FindFirstChild("SilauSathiStudio") or t:FindFirstChild("IcePipeStudio")
    if lama then lama:Destroy() end
  end)
end

local terpasang = false
for _, t in ipairs(kandidatParent) do
  local ok = pcall(function() screenGui.Parent = t end)
  if ok and screenGui.Parent == t then terpasang = true break end
end
if not terpasang then
  warn(VERSI_TAG .. " GAGAL: tidak bisa memasang GUI.")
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

-- ROOT + PANEL + HEADER
local root = buat("Frame", {
  Size = UDim2.fromOffset(CFG.UI_LEBAR, CFG.UI_TINGGI),
  Position = UDim2.new(0.5, 0, 0.10, 0), AnchorPoint = Vector2.new(0.5, 0),
  BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
}, screenGui)

local panelScale = buat("UIScale", {Scale = 1}, root)
local fitScale = buat("UIScale", {Scale = 1}, root)

local function fitPanel()
  local cam = Workspace.CurrentCamera
  local vp = cam and cam.ViewportSize
  if not vp or vp.X <= 0 or vp.Y <= 0 then return end
  fitScale.Scale = math.clamp(math.min((vp.X - 16) / CFG.UI_LEBAR, (vp.Y * 0.90 - 6) / CFG.UI_TINGGI), CFG.UI_SCALE_MIN, CFG.UI_SCALE_MAX)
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

local outer = buat("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Warna.Hitam, BorderSizePixel = 0 }, root)
buat("UICorner", {CornerRadius = UDim.new(0, 16)}, outer)

local borderStroke = buat("UIStroke", {Color = Warna.Ungu, Thickness = 3}, outer)
local borderGrad = buat("UIGradient", {
  Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Warna.Ungu), ColorSequenceKeypoint.new(0.25, Warna.Biru),
    ColorSequenceKeypoint.new(0.50, Warna.Ungu2), ColorSequenceKeypoint.new(0.75, Warna.Biru2),
    ColorSequenceKeypoint.new(1.00, Warna.Ungu),
  }),
}, borderStroke)
tween(borderGrad, TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {Rotation = 360})

local panel = buat("Frame", { Size = UDim2.new(1, -10, 1, -10), Position = UDim2.new(0, 5, 0, 5), BackgroundColor3 = Warna.PutihLap, BorderSizePixel = 0, Active = true }, outer)
buat("UICorner", {CornerRadius = UDim.new(0, 11)}, panel)
buat("UIStroke", {Color = Warna.UnguMuda, Thickness = 1, Transparency = 0.35}, panel)

local header = buat("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = Warna.Hitam2, BorderSizePixel = 0, Active = true }, panel)
buat("UICorner", {CornerRadius = UDim.new(0, 11)}, header)

local title = buat("TextLabel", {
  BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(1, -104, 1, 0),
  FontFace = fnt("judul"), Text = "SILAU FT. SATHI'", TextColor3 = Warna.Putih, TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local minBtn = buat("TextButton", {
  Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -40, 0.5, -14),
  BackgroundColor3 = Warna.Hitam, BorderSizePixel = 0, FontFace = fnt("bold"),
  Text = "-", TextColor3 = Warna.Putih, TextSize = 18, AutoButtonColor = false,
}, header)
buat("UICorner", {CornerRadius = UDim.new(0, 9)}, minBtn)
buat("UIStroke", {Color = Warna.Ungu, Thickness = 1, Transparency = 0.3}, minBtn)

local accent = buat("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 0, 46), BorderSizePixel = 0 }, panel)
local accentGrad = buat("UIGradient", {
  Color = ColorSequence.new({ ColorSequenceKeypoint.new(0.0, Warna.Ungu), ColorSequenceKeypoint.new(0.5, Warna.Biru2), ColorSequenceKeypoint.new(1.0, Warna.Ungu) }),
}, accent)
tween(accentGrad, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {Rotation = 360})

-- RESIZE HANDLE
local resizeState = nil
local function pasangResizeHandle(nama, anchor, pos, sx, sy)
  local h = buat("TextButton", {
    Name = "Resize_" .. nama, AnchorPoint = anchor, Position = pos,
    Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1, BorderSizePixel = 0,
    Text = "+", TextColor3 = Warna.Ungu2, TextSize = 18, ZIndex = 20, AutoButtonColor = false,
  }, root)
  h.MouseButton1Down:Connect(function()
    resizeState = {start = UserInputService:GetMouseLocation(), size = root.AbsoluteSize, pos = root.Position, sx = sx, sy = sy}
  end)
  h.MouseButton1Up:Connect(function() resizeState = nil end)
  return h
end
pasangResizeHandle("KananBawah", Vector2.new(1, 1), UDim2.new(1, 0, 1, 0), 1, 1)
pasangResizeHandle("KiriBawah", Vector2.new(0, 1), UDim2.new(0, 0, 1, 0), -1, 1)
pasangResizeHandle("KananAtas", Vector2.new(1, 0), UDim2.new(1, 0, 0, 0), 1, -1)
pasangResizeHandle("KiriAtas", Vector2.new(0, 0), UDim2.new(0, 0, 0, 0), -1, -1)

catat(UserInputService.InputChanged:Connect(function(input)
  if not resizeState or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then return end
  local d = UserInputService:GetMouseLocation() - resizeState.start
  local w = math.clamp(resizeState.size.X + d.X * resizeState.sx, 300, 620)
  local h = math.clamp(resizeState.size.Y + d.Y * resizeState.sy, 420, 900)
  local dx = (w - resizeState.size.X) * (resizeState.sx < 0 and -0.5 or 0.5)
  local dy = (h - resizeState.size.Y) * (resizeState.sy < 0 and -0.5 or 0.5)
  root.Size = UDim2.fromOffset(w, h)
  root.Position = UDim2.new(resizeState.pos.X.Scale, resizeState.pos.X.Offset + dx, resizeState.pos.Y.Scale, resizeState.pos.Y.Offset + dy)
end))
catat(UserInputService.InputEnded:Connect(function(input)
  if input.UserInputType == Enum.UserInputType.MouseButton1 then resizeState = nil end
end))

-- TOAST NOTIF
local notifHolder = buat("Frame", {
  Name = "NotifHolder", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10),
  Size = UDim2.fromOffset(300, 400), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 980,
}, screenGui)
buat("UIListLayout", {
  Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
  HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Top,
}, notifHolder)

local notifCounter = 0
toast = function(teks, aksen, kanal)
  if kanal == "fitur" then
    if not CFG.TOAST_FITUR then return end
  elseif not CFG.TOAST_TABUNG then
    return
  end
  notifCounter += 1
  local t = buat("Frame", {
    AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(288, 34),
    BackgroundColor3 = Warna.Putih, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 981, LayoutOrder = notifCounter,
  }, notifHolder)
  buat("UICorner", {CornerRadius = UDim.new(0, 10)}, t)
  local st = buat("UIStroke", {Color = aksen or Warna.Ungu, Thickness = 1, Transparency = 1}, t)
  local dot = buat("Frame", {
    AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0),
    Size = UDim2.fromOffset(6, 6), BackgroundColor3 = aksen or Warna.Ungu, BackgroundTransparency = 1, BorderSizePixel = 0,
  }, t)
  buat("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
  local lb = buat("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.new(0, 22, 0, 0), Size = UDim2.new(1, -28, 1, 0),
    FontFace = fnt("semi"), Text = tostring(teks or ""), TextColor3 = Warna.TeksGelap, TextSize = 12,
    TextTransparency = 1, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left,
  }, t)
  local tScale = buat("UIScale", {Scale = 0.6}, t)
  local ti = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
  tween(t, ti, {BackgroundTransparency = 0.05})
  tween(tScale, ti, {Scale = 1})
  tween(st, ti, {Transparency = 0.15})
  tween(dot, ti, {BackgroundTransparency = 0})
  tween(lb, ti, {TextTransparency = 0})
  task.delay(2.6, function()
    local to = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    tween(t, to, {BackgroundTransparency = 1})
    tween(tScale, to, {Scale = 0.6})
    tween(st, to, {Transparency = 1})
    tween(dot, to, {BackgroundTransparency = 1})
    tween(lb, to, {TextTransparency = 1})
    task.delay(0.3, function() t:Destroy() end)
  end)
  local list = {}
  for _, c in ipairs(notifHolder:GetChildren()) do
    if c:IsA("Frame") then table.insert(list, c) end
  end
  if #list > 6 then list[1]:Destroy() end
end

-- TAB BAR
local tabBtns, kontenTabs, setTab
local kontenTabung, scrollTabung

local function buildUI()
  tabBtns = {}
  kontenTabs = {}
  local tabLabels = {"MOVE + VISUAL", "TABUNG", "SISTEM", "INFO"}
  local tabColors = {Warna.Ungu2, Warna.Biru2, Warna.Ungu, Warna.Biru}

  for i, lbl in ipairs(tabLabels) do
    local tab = buat("TextButton", {
      Size = UDim2.new(1 / #tabLabels, -4, 0, 24), Position = UDim2.new((i - 1) * (1 / #tabLabels), 2, 0, 50),
      BackgroundColor3 = (i == 1) and tabColors[i] or Warna.AbuMuda, BorderSizePixel = 0, FontFace = fnt("bold"),
      Text = lbl, TextWrapped = true, TextColor3 = (i == 1) and Warna.Putih or Warna.AbuTeks, TextScaled = true, AutoButtonColor = false,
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
    for i, k in ipairs(kontenTabs) do k.Visible = (i == n) end
    bunyi(CFG.SND_PING, 0.2, 1.0 + 0.1 * n)
  end

  for i, t in ipairs(tabBtns) do
    local idx = i
    t.MouseButton1Click:Connect(function() ripple(t, Warna.Putih) setTab(idx) end)
  end

  local sOrder = 0
  local function nextOrder() sOrder += 1 return sOrder end

  local function buatHeader(parent, text)
    return buat("TextLabel", {
      BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), FontFace = fnt("bold"),
      TextSize = 12, TextColor3 = Warna.Ungu, TextXAlignment = Enum.TextXAlignment.Left,
      Text = "| " .. string.upper(text), LayoutOrder = nextOrder(),
    }, parent)
  end
  local function buatInfoCard(parent, text)
    local card = buat("TextLabel", {
      BackgroundColor3 = Warna.AbuItem, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
      FontFace = fnt("med"), TextSize = 12, TextColor3 = Warna.TeksGelap,
      TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
      TextWrapped = true, Text = text, LayoutOrder = nextOrder(),
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 8)}, card)
    buat("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6)}, card)
    return card
  end

  local function buatToggleRow(parent, labelText, keyText, featureName)
    local row = buat("Frame", { BackgroundColor3 = Warna.AbuItem, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = nextOrder() }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    local label = buat("TextLabel", {
      BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -110, 1, 0),
      FontFace = fnt("med"), TextSize = 13, TextColor3 = Warna.TeksGelap,
      TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = labelText,
    }, row)
    if keyText then
      local cw = math.max(24, 14 + #keyText * 7)
      local chip = buat("TextLabel", {
        BackgroundColor3 = Warna.Card2, Size = UDim2.new(0, cw, 0, 20), Position = UDim2.new(1, -58 - cw, 0.5, -10),
        FontFace = fnt("bold"), TextSize = 11, TextColor3 = Warna.BiruMuda, Text = keyText,
      }, row)
      buat("UICorner", {CornerRadius = UDim.new(0, 6)}, chip)
    end
    local sw = buat("TextButton", { BackgroundColor3 = Warna.Hitam, Size = UDim2.new(0, 40, 0, 20), Position = UDim2.new(1, -50, 0.5, -10), Text = "", AutoButtonColor = false }, row)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, sw)
    local knob = buat("Frame", { BackgroundColor3 = Color3.fromRGB(235, 235, 240), Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, 3, 0.5, -7) }, sw)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, knob)
    local api = {}
    function api.set(on)
      tween(sw, TweenInfo.new(0.15), {BackgroundColor3 = on and Warna.Hijau or Warna.Hitam})
      tween(knob, TweenInfo.new(0.15), {Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)})
    end
    Switches[featureName] = api
    api.set(State[featureName .. "On"])
    sw.MouseButton1Click:Connect(function() setFeature(featureName, not State[featureName .. "On"]) end)
    return row, label
  end

  local function buatActionRow(parent, text, color, callback)
    local btn = buat("TextButton", {
      BackgroundColor3 = color, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = nextOrder(),
      FontFace = fnt("bold"), TextSize = 13, TextColor3 = Warna.Putih, Text = text, AutoButtonColor = false,
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 8)}, btn)
    btn.MouseButton1Click:Connect(function() ripple(btn, Warna.Putih) callback() end)
    efekTombol(btn, 1.03)
    return btn
  end

  local function buatOptionRow(parent, label, key, registry, onSelect)
    local row = buat("TextButton", { BackgroundColor3 = Warna.AbuItem, Size = UDim2.new(1, 0, 0, 30), Text = "", AutoButtonColor = false, LayoutOrder = nextOrder() }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    local dot = buat("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Warna.AbuTeks, BorderSizePixel = 0 }, row)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
    buat("UIStroke", {Color = Warna.UnguMuda, Thickness = 1}, dot)
    local lb = buat("TextLabel", {
      BackgroundTransparency = 1, Position = UDim2.new(0, 36, 0, 0), Size = UDim2.new(1, -46, 1, 0),
      FontFace = fnt("med"), TextSize = 13, TextColor3 = Warna.TeksGelap, TextXAlignment = Enum.TextXAlignment.Left, Text = label,
    }, row)
    registry[key] = function(active)
      dot.BackgroundColor3 = active and Warna.Ungu or Warna.AbuTeks
      lb.TextColor3 = active and Warna.TeksGelap or Warna.AbuTeks
    end
    row.MouseButton1Click:Connect(function() ripple(row, Warna.Putih) onSelect(key) end)
    return row
  end

  local function buatModeRow(parent, label, modeKey) return buatOptionRow(parent, label, modeKey, ModeDots, setPipeMode) end
  local function buatFuncRow(parent, label, funcKey) return buatOptionRow(parent, label, funcKey, FuncDots, setTubeFunc) end

  local function buatSliderRow(parent, labelText, minVal, maxVal, defaultVal, onChange)
    local row = buat("Frame", { BackgroundColor3 = Warna.AbuItem, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = nextOrder() }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    local label = buat("TextLabel", {
      BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 4), Size = UDim2.new(1, -20, 0, 16),
      FontFace = fnt("med"), TextSize = 12, TextColor3 = Warna.TeksGelap, TextXAlignment = Enum.TextXAlignment.Left, Text = labelText,
    }, row)
    local track = buat("Frame", { BackgroundColor3 = Warna.Card2, Size = UDim2.new(1, -20, 0, 6), Position = UDim2.new(0, 10, 0, 26), BorderSizePixel = 0 }, row)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
    local fill = buat("Frame", { BackgroundColor3 = Warna.Ungu, Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, track)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    local knob = buat("TextButton", {
      BackgroundColor3 = Color3.fromRGB(235, 235, 240), Size = UDim2.new(0, 14, 0, 14),
      AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Text = "", AutoButtonColor = false,
    }, track)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
    local function apply(v)
      v = math.clamp(math.floor(math.clamp(v, minVal, maxVal) * 10 + 0.5) / 10, minVal, maxVal)
      local pct = (maxVal == minVal) and 0 or (v - minVal) / (maxVal - minVal)
      fill.Size = UDim2.new(pct, 0, 1, 0)
      knob.Position = UDim2.new(pct, 0, 0.5, 0)
      label.Text = labelText .. ": " .. (string.format("%.1f", v):gsub("%.", ",")) .. "%"
      onChange(v)
    end

    local dragging = false
    local function setFromInput(input)
      local pct = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
      apply(minVal + pct * (maxVal - minVal))
    end
    local function onBegin(input)
      return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
    end
    knob.InputBegan:Connect(function(input) if onBegin(input) then dragging = true end end)
    track.InputBegan:Connect(function(input) if onBegin(input) then setFromInput(input) dragging = true end end)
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

  local function buatTabPage()
    local frame = buat("Frame", {
      Position = UDim2.new(0, 0, 0, 80), Size = UDim2.new(1, 0, 1, -110),
      BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
    }, panel)
    local scroll = buat("ScrollingFrame", {
      Position = UDim2.new(0, 12, 0, 2), Size = UDim2.new(1, -24, 1, -6),
      BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
      ScrollBarImageColor3 = Warna.Ungu, ScrollingDirection = Enum.ScrollingDirection.Y,
      CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, frame)
    buat("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)
    return frame, scroll
  end

  -- TAB 1: MOVE + VISUAL
  local kontenMoveVis, scrollMoveVis = buatTabPage()

  buatHeader(scrollMoveVis, "Player")
  buatToggleRow(scrollMoveVis, "Mode Katak (Renang Tegak)", "C", "Katak")
  buatToggleRow(scrollMoveVis, "Shiftlock Tengah", "Shift", "Tengah")
  buatToggleRow(scrollMoveVis, "Moonwalk", "F", "Moon")

  buatHeader(scrollMoveVis, "Gerak")
  buatToggleRow(scrollMoveVis, "Auto Bunny Hop (Lurus Map)", "L", "Bhop")

  buatHeader(scrollMoveVis, "Visual")
  buatToggleRow(scrollMoveVis, "Hide Player + Kendaraan", "R", "Hide")
  buatToggleRow(scrollMoveVis, "Hide Cahaya Item", nil, "ItemLight")
  buatToggleRow(scrollMoveVis, "Cahaya Auto (siang/malam)", "T", "Light")
  buatToggleRow(scrollMoveVis, "Tangga/Tali/Papan/Batu", "X", "Tangga")

  buatHeader(scrollMoveVis, "Ukuran Part")
  buatSliderRow(scrollMoveVis, "Tangga & Tali", 0.5, 5, 3, function(pct)
    setFeature("TanggaThick", pct)
    setFeature("TaliThick", pct * 50 / 3)
  end)

  -- TAB 2: TABUNG
  kontenTabung, scrollTabung = buatTabPage()

  buatHeader(scrollTabung, "Tabung Fleksibel")
  buatToggleRow(scrollTabung, "Tabung Fleksibel (Studio)", "Ctrl+Klik", "Tube")

  buatHeader(scrollTabung, "Daftar Tabung")
  local duo = buat("Frame", { BackgroundColor3 = Warna.AbuItem, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = nextOrder() }, scrollTabung)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, duo)
  countLabel = buat("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -130, 1, 0),
    FontFace = fnt("med"), TextSize = 12, TextColor3 = Warna.TeksGelap, TextXAlignment = Enum.TextXAlignment.Left, Text = "0 tabung aktif",
  }, duo)
  local refreshBtn = buat("TextButton", {
    BackgroundColor3 = Warna.Biru, Size = UDim2.fromOffset(112, 22), Position = UDim2.new(1, -120, 0.5, -11),
    FontFace = fnt("bold"), TextSize = 11, TextColor3 = Warna.Putih, Text = "Refresh Jarak", AutoButtonColor = false,
  }, duo)
  buat("UICorner", {CornerRadius = UDim.new(0, 6)}, refreshBtn)
  refreshBtn.MouseButton1Click:Connect(function()
    ripple(refreshBtn, Warna.Putih)
    State.SortByDist = true
    if refreshList then refreshList() end
    toast("Daftar diurutkan dari jarak terdekat", Warna.Biru)
  end)

  buatToggleRow(scrollTabung, "Teleport ke Tabung", "TP", "Teleport")

  listHolder = buat("Frame", {
    BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(),
  }, scrollTabung)
  buat("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, listHolder)

  buatActionRow(scrollTabung, "Hapus Semua Tabung", Warna.Merah, function() deleteAllTubes() end)

  buatHeader(scrollTabung, "Mode Warna")
  buatModeRow(scrollTabung, "Neon Lembut", "neon")
  buatModeRow(scrollTabung, "Transparan (Es)", "transparan")

  buatHeader(scrollTabung, "Pengaturan Fungsi")
  buatFuncRow(scrollTabung, "Pijakan Saja", "pijak")
  buatFuncRow(scrollTabung, "Pijakan + Panjat", "panjat")
  -- TAB 3: SISTEM
  local kontenSistem, scrollSistem = buatTabPage()

  buatHeader(scrollSistem, "Cloud Save / Kode Penyimpanan")
  local codeRow = buat("Frame", { BackgroundColor3 = Warna.AbuItem, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = nextOrder() }, scrollSistem)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, codeRow)
  codeBox = buat("TextBox", {
    BackgroundColor3 = Warna.Hitam2, Size = UDim2.new(1, -16, 0, 22), Position = UDim2.new(0, 8, 0.5, -11),
    FontFace = fnt("reg"), TextSize = 13, TextColor3 = Warna.Putih,
    PlaceholderText = "kode: es-ab12-cd34 / jb-123... / URL", PlaceholderColor3 = Warna.AbuTeks,
    Text = tostring(State.CloudCode or ""), ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true,
  }, codeRow)
  buat("UICorner", {CornerRadius = UDim.new(0, 6)}, codeBox)

  buatActionRow(scrollSistem, "Simpan Cloud + Salin Kode", Warna.Ungu, function() saveCloud() end)
  buatActionRow(scrollSistem, "Salin Kode", Warna.Biru, function() copyCodeNow(false) end)
  buatActionRow(scrollSistem, "Impor Tabung dari Kode", Warna.Hijau2, function() importCloud() end)

  buatHeader(scrollSistem, "Kode Default")
  buatInfoCard(scrollSistem,
    "Kode terpasang: " .. tostring(State.CloudCode or "-") .. " (otomatis dimuat saat script jalan). Simpan Cloud baru otomatis diingat executor.")

  buatHeader(scrollSistem, "Server")
  buatActionRow(scrollSistem, "Rejoin Server", Warna.Biru, function() if rejoin then rejoin() end end)
  buatActionRow(scrollSistem, "Hapus Script", Warna.Merah, function() unloadScript() end)

  -- TAB 4: INFO
  local kontenInfo, scrollInfo = buatTabPage()

  buatHeader(scrollInfo, "Kontrol")
  buatInfoCard(scrollInfo,
    "- Ctrl + Klik kiri & TARIK -> buat/geser tabung\n"
    .. "- Klik 2x cepat pada tabung -> hapus tabung\n"
    .. "- L = Bunny Hop Lurus | C = Katak | F = Moonwalk (S stop)\n"
    .. "- Shift = Tengah | R = Hide Player | T = Cahaya | X = Part\n"
    .. "- G = buka/tutup menu | Esc = batal draft")

  buatHeader(scrollInfo, "Fitur Gerak")
  buatInfoCard(scrollInfo,
    "- C (Katak): renang tegak mengikuti arah kamera.\n"
    .. "- F (Moonwalk): badan menghadap kamera (S untuk stop).\n"
    .. "- Shift (Tengah): shiftlock kursor terkunci di tengah.\n"
    .. "- L (Bunny Hop Lurus): arah jalan dikunci ke arah map saat ditekan. Matikan dulu (L atau WASD) untuk belok.\n"
    .. "- R (Hide Player): sembunyikan pemain lain & kendaraan di layar kamu.")

  buatHeader(scrollInfo, "Visual & Tabung")
  buatInfoCard(scrollInfo,
    "- X (Part): ubah ukuran Tangga, Tali, Papan, Batu (OFF untuk reset).\n"
    .. "- Tabung Licin: friksi dan kemiringan disalin persis dari permukaan tempel (es tetap licin).\n"
    .. "- Teleport Tabung: aktifkan toggle di tab TABUNG lalu klik daftar tabung untuk pindah.\n"
    .. "- Fungsi Tabung: Pijakan Saja (diinjak) atau Pijakan + Panjat (bisa dipanjat seperti tangga).")

  buatHeader(scrollInfo, "Info")
  do
    local userTeks = "User: " .. tostring(LocalPlayer.Name) .. " (" .. tostring(LocalPlayer.DisplayName) .. ")\n"
      .. "Device: " .. (UserInputService.TouchEnabled and not UserInputService.MouseEnabled and "HP" or "PC")
    pcall(function()
      if type(identifyexecutor) == "function" then
        userTeks = userTeks .. "\nExecutor: " .. tostring(identifyexecutor())
      elseif type(getexecutorname) == "function" then
        userTeks = userTeks .. "\nExecutor: " .. tostring(getexecutorname())
      end
    end)
    buatInfoCard(scrollInfo, userTeks)
  end

  table.insert(kontenTabs, kontenMoveVis)
  table.insert(kontenTabs, kontenTabung)
  table.insert(kontenTabs, kontenSistem)
  table.insert(kontenTabs, kontenInfo)
end

buildUI()

-- FOOTER & BRACKET POJOK
local function buildFX()
  local footer = buat("Frame", { Size = UDim2.new(1, 0, 0, 30), Position = UDim2.new(0, 0, 1, -30), BackgroundColor3 = Warna.Hitam2, BorderSizePixel = 0 }, panel)
  buat("UICorner", {CornerRadius = UDim.new(0, 11)}, footer)
  buatDraggable(footer, root)
  buatDraggable(header, root)

  local function bracket(ax, ay, px, py, warna)
    buat("Frame", {AnchorPoint = Vector2.new(ax, ay), Position = UDim2.new(px, ax == 1 and -8 or 8, py, ay == 1 and -8 or 8), Size = UDim2.fromOffset(14, 3), BackgroundColor3 = warna, BorderSizePixel = 0, ZIndex = 3}, outer)
    buat("Frame", {AnchorPoint = Vector2.new(ax, ay), Position = UDim2.new(px, ax == 1 and -3 or 3, py, ay == 1 and -3 or 3), Size = UDim2.fromOffset(3, 14), BackgroundColor3 = warna, BorderSizePixel = 0, ZIndex = 3}, outer)
  end
  bracket(0, 0, 0, 0, Warna.Ungu2)
  bracket(1, 0, 1, 0, Warna.Biru2)
  bracket(0, 1, 0, 1, Warna.Biru2)
  bracket(1, 1, 1, 1, Warna.Ungu2)
end

buildFX()

-- LOGIKA UTAMA
local function initLogic()
  local partToTube = {}

  pcall(function()
    local lama = Workspace:FindFirstChild("SilauSathiStudio_Client") or Workspace:FindFirstChild("IcePipeStudio_Client")
    if lama then lama:Destroy() end
  end)
  tubeFolder = Instance.new("Folder")
  tubeFolder.Name = "SilauSathiStudio_Client"
  pcall(function() tubeFolder.Parent = Workspace end)
  previewFolder = Instance.new("Folder")
  previewFolder.Name = "SilauSathiPreview"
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

  local MODES = {
    neon = { material = Enum.Material.Neon, transparency = 0.12, reflectance = 0, colors = {Color3.fromRGB(150, 205, 255), Color3.fromRGB(187, 167, 255)} },
    transparan = { material = Enum.Material.Glass, transparency = 0.62, reflectance = 0.03, colors = {Color3.fromRGB(214, 236, 255), Color3.fromRGB(205, 196, 255)} },
  }
  local PREVIEW_OK = Color3.fromRGB(150, 230, 255)
  local PREVIEW_BAD = Color3.fromRGB(255, 90, 90)

  local function cursorRay()
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local m = UserInputService:GetMouseLocation()
    local ray = cam:ViewportPointToRay(m.X, m.Y)
    local okRes, res = pcall(function() return Workspace:Raycast(ray.Origin, ray.Direction * 1000, rayCursorParams) end)
    return okRes and res or nil
  end

  local function rayDown(x, y, z)
    local okRes, res = pcall(function() return Workspace:Raycast(Vector3.new(x, y + 80, z), Vector3.new(0, -400, 0), raySnapParams) end)
    return okRes and res or nil
  end

  local function rayAlong(p, n)
    local okRes, res = pcall(function() return Workspace:Raycast(p + n * 1.4, -n * 6, raySnapParams) end)
    return okRes and res or nil
  end

  local function propsDariPermukaan(inst, material)
    if inst and inst:IsA("BasePart") then
      local ok, cp = pcall(function() return inst.CustomPhysicalProperties end)
      if ok and cp then
        return { friction = cp.Friction, fw = cp.FrictionWeight, ela = cp.Elasticity, ew = cp.ElasticityWeight, den = cp.Density, licin = cp.Friction <= CFG.SLIP_LICIN }
      end
    end
    if material then
      local ok, pp = pcall(PhysicalProperties.new, material)
      if ok and pp then
        return { friction = pp.Friction, fw = pp.FrictionWeight, ela = pp.Elasticity, ew = pp.ElasticityWeight, den = pp.Density, licin = pp.Friction <= CFG.SLIP_LICIN }
      end
    end
    return nil
  end

  local LIFT = CFG.THICK * 0.45

  local function snapPoint(p, wallMode, n)
    local hit = (wallMode and n) and rayAlong(p, n) or rayDown(p.X, p.Y, p.Z)
    return hit and (hit.Position + hit.Normal * LIFT) or nil
  end

  local function dedupPts(pts)
    local out = {}
    for _, p in ipairs(pts) do
      local last = out[#out]
      if not last or (p - last).Magnitude > 0.08 then table.insert(out, p) end
    end
    return out
  end

  local function haluskanTitik(points, detail)
    if #points < 3 then return points end
    detail = detail or 3
    local halus = {}
    for i = 1, #points - 1 do
      local p0, p1 = points[math.max(1, i - 1)], points[i]
      local p2, pn = points[i + 1], points[math.min(#points, i + 2)]
      for j = 0, detail - 1 do
        local t = j / detail
        local t2 = t * t
        local t3 = t2 * t
        table.insert(halus, 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - pn) * t2 + (-p0 + 3 * p1 - 3 * p2 + pn) * t3))
      end
    end
    table.insert(halus, points[#points])
    return halus
  end

  local function buildPath(a, an, b)
    local wallMode = an and (math.abs(an.Y) < 0.5)
    local pts = {}
    if wallMode then
      local d = b - a
      local dist = d.Magnitude
      if dist < 0.05 then
        local s = snapPoint(a, true, an)
        if not s then return nil, false end
        return {s}, true
      end
      local steps = math.clamp(math.ceil(dist / CFG.STEP), 1, CFG.MAX_SEG)
      for i = 0, steps do
        local s = snapPoint(a + d.Unit * (dist * (i / steps)), true, an)
        if not s then return nil, false end
        table.insert(pts, s)
      end
    else
      local flat = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
      local dist = flat.Magnitude
      if dist < 0.05 then
        local s = snapPoint(a, false)
        if not s then return nil, false end
        return {s}, true
      end
      local steps = math.clamp(math.ceil(dist / CFG.STEP), 1, CFG.MAX_SEG)
      for i = 0, steps do
        local t = i / steps
        local s = snapPoint(Vector3.new(a.X + flat.X * t, a.Y + (b.Y - a.Y) * t, a.Z + flat.Z * t), false)
        if not s then return nil, false end
        table.insert(pts, s)
      end
    end
    return haluskanTitik(dedupPts(pts), 3), true
  end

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

  -- GEOMETRI & RENDER
  local function pathGeometry(pts)
    local items, n, ci = {}, #pts, 0
    if n < 2 then return items end
    for i = 1, n - 1 do
      local A, B = pts[i], pts[i + 1]
      local d = B - A
      local len = d.Magnitude
      if len > 0.02 then
        ci += 1
        table.insert(items, { kind = "cyl", cf = CFrame.lookAt(A + d * 0.5, B) * CFrame.Angles(0, math.rad(90), 0), len = len, ci = ci })
      end
    end
    for i = 1, n do
      local isEnd = (i == 1 or i == n)
      local corner = false
      if not isEnd then
        local d1, d2 = pts[i] - pts[i - 1], pts[i + 1] - pts[i]
        if d1.Magnitude > 0.05 and d2.Magnitude > 0.05 then
          corner = d1.Unit:Dot(d2.Unit) < math.cos(math.rad(10))
        end
      end
      if isEnd or corner then table.insert(items, {kind = "ball", cf = CFrame.new(pts[i]), ci = ci}) end
    end
    return items
  end

  local function pathLength(pts)
    local total = 0
    for i = 1, #pts - 1 do total += (pts[i + 1] - pts[i]).Magnitude end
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
      p.Name = "SilauSathiPart"
      p.Material = m.material
      p.Transparency = m.transparency
      p.Reflectance = m.reflectance
      p.Color = m.colors[(it.ci % 2) + 1]
      if t.phys then
        pcall(function()
          p.CustomPhysicalProperties = PhysicalProperties.new(t.phys.den or 0.7, t.phys.friction, t.phys.ela or 0.5, t.phys.fw or 1, t.phys.ew or 1)
        end)
      end
      p.Parent = tubeFolder
      table.insert(t.parts, p)
      t.ciList[#t.ciList + 1] = it.ci
      partToTube[p] = t
    end

    if t.func == "panjat" then
      t.climbParts = t.climbParts or {}
      for _, it in ipairs(items) do
        if it.kind == "cyl" then
          local q = Instance.new("TrussPart")
          q.Size = Vector3.new(2, 2 * math.max(1, math.ceil((it.len + 0.3) / 2)), 2)
          q.CFrame = it.cf * CFrame.Angles(0, 0, math.rad(90))
          q.Anchored = true
          q.CanCollide = false
          q.CanTouch = false
          q.CanQuery = false
          q.CastShadow = false
          q.Transparency = 1
          q.Name = "SilauSathiClimb"
          q.Parent = tubeFolder
          table.insert(t.climbParts, q)
        end
      end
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

  setTubeFunc = function(m)
    if m ~= "pijak" and m ~= "panjat" then return end
    State.TubeFunc = m
    for key, fn in pairs(FuncDots) do fn(key == m) end
    pcall(function() if type(writefile) == "function" then writefile(CFG.FUNGSI_FILE, m) end end)
    toast("Mode fungsi: " .. (m == "pijak" and "Pijakan Saja" or "Pijakan + Panjat"), Warna.Biru)
  end

  -- PREVIEW POOL
  local previewPool = {cyl = {}, ball = {}}
  local function poolGet(kind, i)
    local arr = previewPool[kind]
    local p = arr[i]
    if not p then
      p = Instance.new("Part")
      p.Shape = (kind == "cyl") and Enum.PartType.Cylinder or Enum.PartType.Ball
      p.Anchored = true
      p.CanCollide = false
      p.CanTouch = false
      p.CanQuery = false
      p.CastShadow = false
      p.Material = Enum.Material.Neon
      p.Name = "SilauSathiPreview"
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

  -- DRAFT: BUAT / GESER / HAPUS
  draft = nil

  local function updateDraft()
    if not draft then return end
    local now = os.clock()
    if now - (draft.lastBuild or 0) < 0.07 then return end
    draft.lastBuild = now
    local hit = cursorRay()
    local pts, ok = nil, false
    if hit then
      if draft.kind == "create" then
        pts, ok = buildPath(draft.anchorPos, draft.anchorNormal, hit.Position)
      else
        pts, ok = movePathTube(draft.tube, hit.Position, draft.grabOffset)
      end
    end
    draft.points, draft.ok, draft.items = pts, false, {}
    if ok and pts and #pts >= 2 then
      local total = pathLength(pts)
      if total >= 0.5 and total <= CFG.MAX_LEN then
        draft.ok, draft.len, draft.items = true, total, pathGeometry(pts)
      end
    end
    renderPreview(draft.items, draft.ok)
  end

  local function createTubeFromPoints(pts, mode, wallMode, normal, phys, funcMode)
    if #Tubes >= CFG.MAX_TUBES then return nil end
    local t = {
      id = nextTubeId, name = "Tabung #" .. tostring(nextTubeId),
      points = pts, parts = {}, climbParts = {}, ciList = {},
      mode = (mode == "transparan") and "transparan" or "neon",
      func = (funcMode == "panjat") and "panjat" or "pijak",
      wallMode = wallMode and true or false, normal = normal, phys = phys,
    }
    nextTubeId += 1
    renderFinal(t, pathGeometry(pts))
    table.insert(Tubes, t)
    return t
  end

  local function deleteTube(t)
    for _, p in ipairs(t.parts) do partToTube[p] = nil pcall(function() p:Destroy() end) end
    for _, q in ipairs(t.climbParts or {}) do pcall(function() q:Destroy() end) end
    for i, tt in ipairs(Tubes) do if tt == t then table.remove(Tubes, i) break end end
    refreshList()
    toast(t.name .. " dihapus", Warna.Merah)
  end

  deleteAllTubes = function()
    local n = #Tubes
    for _, t in ipairs(Tubes) do
      for _, p in ipairs(t.parts) do partToTube[p] = nil pcall(function() p:Destroy() end) end
      for _, q in ipairs(t.climbParts or {}) do pcall(function() q:Destroy() end) end
    end
    Tubes = {}
    table.clear(partToTube)
    refreshList()
    if n > 0 then toast(n .. " tabung dihapus semua", Warna.Merah) end
  end

  local function finalizeCreate()
    local d = draft
    draft = nil
    clearPreview()
    if not d.ok or not d.points or #d.points < 2 then
      toast("Dibatalkan: permukaan tidak sah", Warna.Merah)
      return
    end
    local t = createTubeFromPoints(d.points, State.PipeMode, d.anchorWall, d.anchorNormal, d.phys, State.TubeFunc)
    if not t then
      toast("Maksimum " .. CFG.MAX_TUBES .. " tabung tercapai", Warna.Merah)
      return
    end
    local licinTeks = (t.phys and t.phys.licin) and " | licin" or ""
    local funcTeks = (t.func == "panjat") and " | panjat" or ""
    toast(t.name .. " - " .. fmt1(d.len or 0) .. " stud" .. licinTeks .. funcTeks, Warna.Hijau)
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
    for _, p in ipairs(t.parts) do partToTube[p] = nil pcall(function() p:Destroy() end) end
    for _, q in ipairs(t.climbParts or {}) do pcall(function() q:Destroy() end) end
    t.parts, t.climbParts, t.ciList, t.points = {}, {}, {}, d.points
    local hitBaru = (t.wallMode and t.normal) and rayAlong(t.points[1], t.normal) or rayDown(t.points[1].X, t.points[1].Y, t.points[1].Z)
    if hitBaru then t.phys = propsDariPermukaan(hitBaru.Instance, hitBaru.Material) end
    renderFinal(t, pathGeometry(d.points))
    refreshList()
    toast(t.name .. " dipindah", Warna.Hijau)
  end
  -- INPUT: Ctrl+Klik buat/geser, klik 2x hapus
  local lastClickT, lastClickTube = 0, nil

  catat(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if State.Removed or gameProcessed or not State.TubeOn or draft then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
    local hit = cursorRay()
    if ctrl then
      if hit and partToTube[hit.Instance] then
        draft = { kind = "move", tube = partToTube[hit.Instance], grabOffset = partToTube[hit.Instance].points[1] - hit.Position, lastBuild = 0 }
      elseif hit and hit.Instance:IsA("BasePart") then
        draft = {
          kind = "create", anchorPos = hit.Position, anchorNormal = hit.Normal,
          anchorWall = math.abs(hit.Normal.Y) < 0.5, anchorPart = hit.Instance, anchorMat = hit.Material,
          phys = propsDariPermukaan(hit.Instance, hit.Material), lastBuild = 0,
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
    if State.Removed or not draft then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
    if draft.kind == "create" then finalizeCreate() else finalizeMove() end
  end))

  catat(UserInputService.InputChanged:Connect(function(input)
    if draft and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
      draft.lastBuild = 0
    end
  end))

  catat(RunService.Heartbeat:Connect(function()
    if not State.Removed and draft and State.TubeOn then pcall(updateDraft) end
  end))

  -- SETTERS: TABUNG & BUNNY HOP
  syncNotify = function(name, v, silent, label)
    local sw = Switches[name]
    if sw then sw.set(v) end
    if not silent then toast(label .. ": " .. (v and "ON" or "OFF"), v and Warna.Hijau or Warna.Merah, "fitur") end
  end

  Setters.Tube = function(v, silent)
    if State.TubeOn == v then return end
    State.TubeOn = v
    if not v then
      draft = nil
      clearPreview()
    else
      updateRayFilters()
      if not silent then toast("Studio AKTIF - Ctrl+Klik tanah lalu tarik", Warna.Hijau) end
    end
    syncNotify("Tube", v, silent, "Tabung Fleksibel")
  end

  local NAMA_ARAH = {"Utara", "Timur Laut", "Timur", "Tenggara", "Selatan", "Barat Daya", "Barat", "Barat Laut"}
  local function arahKompas(v)
    local deg = math.deg(math.atan2(v.X, -v.Z))
    if deg < 0 then deg += 360 end
    return NAMA_ARAH[(math.floor((deg + 22.5) / 45) % 8) + 1] or "?"
  end

  Setters.Bhop = function(v, silent)
    if State.BhopOn == v then return end
    State.BhopOn = v
    State.BhopDir = nil
    pcall(function() RunService:UnbindFromRenderStep("SILAU_BHOP") end)
    local arah = nil
    if v then
      local cam = Workspace.CurrentCamera
      if cam then
        local flat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
        if flat.Magnitude > 0.05 then arah = flat.Unit end
      end
      if not arah and cachedHrp and cachedHrp.Parent then
        local flat = Vector3.new(cachedHrp.CFrame.LookVector.X, 0, cachedHrp.CFrame.LookVector.Z)
        if flat.Magnitude > 0.05 then arah = flat.Unit end
      end
      if not arah and cachedHum and cachedHum.Parent and cachedHum.MoveDirection.Magnitude > CFG.BHOP_MIN_MOVE then
        arah = cachedHum.MoveDirection
      end
      if not arah then
        State.BhopOn = false
        syncNotify("Bhop", false, silent, "Auto Bunny Hop")
        toast("Arah map tidak terbaca - hadapkan kamera lalu tekan L lagi", Warna.Merah, "fitur")
        return
      end
      State.BhopDir = arah
      RunService:BindToRenderStep("SILAU_BHOP", Enum.RenderPriority.Character.Value + 1, function()
        if not State.BhopOn or State.Removed then return end
        local h, hrp = cachedHum, cachedHrp
        if not (h and h.Parent and hrp and hrp.Parent) then refreshCharCache() h, hrp = cachedHum, cachedHrp end
        if not (h and h.Parent) or h.Health <= 0 then
          if State.BhopOn then setFeature("Bhop", false, true) end
          return
        end
        if h.SeatPart or h.Sit then return end
        if State.BhopDir then h:Move(State.BhopDir, false) end
        if h.FloorMaterial ~= Enum.Material.Air then h.Jump = true end
      end)
    end
    if not silent then
      if v then
        toast("Bunny Hop ON - arah terkunci " .. arahKompas(arah) .. " (tekan L/WASD untuk matikan)", Warna.Hijau, "fitur")
      else
        toast("Auto Bunny Hop: OFF", Warna.Merah, "fitur")
      end
    end
    syncNotify("Bhop", v, true, "Auto Bunny Hop")
  end

  Setters.Teleport = function(v, silent)
    if State.TeleportOn == v then return end
    State.TeleportOn = v
    if refreshList then refreshList() end
    syncNotify("Teleport", v, silent, "Teleport ke Tabung")
    if v and not silent then toast("Klik tabung di Daftar Tabung untuk teleport ke sana", Warna.Biru) end
  end

  -- CLOUD SAVE / KODE
  local CLOUD_WRITE = "https://textdb.dev"
  local CLOUD_READS = {"https://textdb.dev", "https://textdb.online"}

  local function httpReq(opts)
    local req = nil
    pcall(function()
      if type(http_request) == "function" then req = http_request
      elseif type(http_request) == "table" and type(http_request.request) == "function" then req = http_request.request
      elseif type(syn) == "table" and type(syn.request) == "function" then req = syn.request
      elseif type(request) == "function" then req = request
      elseif type(http) == "table" and type(http.request) == "function" then req = http.request end
    end)
    if type(req) == "function" then
      local ok, res = pcall(req, opts)
      if ok and type(res) == "table" then return true, res.Body, res.StatusCode, res.Headers
      elseif ok and type(res) == "string" then return true, res, 200, nil end
      return false, "request gagal: " .. tostring(res)
    end
    local ok2, res2 = pcall(function()
      return HttpService:RequestAsync({ Url = opts.Url, Method = opts.Method or "GET", Headers = opts.Headers, Body = opts.Body })
    end)
    if ok2 and type(res2) == "table" then return res2.Success, res2.Body, res2.StatusCode, res2.Headers end
    return false, "HTTP tidak tersedia: " .. tostring(res2)
  end

  local function genCode()
    local chars = "abcdefghjkmnpqrstuvwxyz23456789"
    local function seg(n)
      local r = {}
      for _ = 1, n do local j = math.random(#chars) r[#r + 1] = chars:sub(j, j) end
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
    if not code then toast("Belum ada kode - tekan Simpan Cloud dulu", Warna.Kuning) return end
    if codeBox then codeBox.Text = code end
    local ok = copyToClipboard(code)
    if not diam then
      toast(ok and ("Kode disalin: " .. code) or ("Clipboard tidak tersedia - salin manual: " .. code), ok and Warna.Hijau or Warna.Kuning)
    end
  end
  local function serializeTubes()
    local out = {v = 2, app = "silausathi", tubes = {}}
    for _, t in ipairs(Tubes) do
      local pts = {}
      for _, p in ipairs(t.points) do pts[#pts + 1] = {round2(p.X), round2(p.Y), round2(p.Z)} end
      local n = t.normal and {round2(t.normal.X), round2(t.normal.Y), round2(t.normal.Z)} or nil
      local f = t.phys and { math.floor(t.phys.friction * 1000 + 0.5) / 1000, round2(t.phys.fw or 1), round2(t.phys.ela or 0.5), round2(t.phys.ew or 1) } or nil
      table.insert(out.tubes, {m = t.mode, w = t.wallMode and 1 or 0, n = n, f = f, g = (t.func == "panjat") and 1 or 0, p = pts})
    end
    return HttpService:JSONEncode(out)
  end

  local function normalizeCode(raw)
    local s = tostring(raw or ""):gsub("%s+", "")
    local afterSlash = s:match("/([^/]+)$")
    if afterSlash then s = afterSlash end
    return s:match("[%w%-]+") or ""
  end

  saveCloud = function()
    if #Tubes == 0 then toast("Belum ada tabung untuk disimpan", Warna.Kuning) return end
    toast("Menyimpan " .. #Tubes .. " tabung ke cloud...", Warna.Biru)
    task.spawn(function()
      local payload, code, kind, saved = serializeTubes(), State.CloudCode, State.CloudKind, false
      if kind == "jsonblob" and code and code:sub(1, 3) == "jb-" then
        local ok, _, sc = httpReq({ Url = "https://jsonblob.com/api/jsonBlob/" .. code:sub(4), Method = "PUT", Body = payload, Headers = {["Content-Type"] = "application/json"} })
        if ok and sc and sc >= 200 and sc < 300 then saved = true end
      end
      if not saved and kind ~= "jsonblob" then
        code = code or genCode()
        kind = "textdb"
        local ok, b, sc = httpReq({ Url = CLOUD_WRITE .. code, Method = "POST", Body = payload, Headers = {["Content-Type"] = "text/plain"} })
        if ok and b and #b > 0 and (not sc or (sc >= 200 and sc < 300)) then saved = true end
      end
      if not saved then
        local ok, _, _, hdr = httpReq({ Url = "https://jsonblob.com/api/jsonBlob", Method = "POST", Body = payload, Headers = {["Content-Type"] = "application/json"} })
        local loc = hdr and (hdr.Location or hdr.location)
        local id = loc and tostring(loc):match("/(%d+)%s*$")
        if ok and id then State.CloudCode, State.CloudKind, saved = "jb-" .. id, "jsonblob", true end
      end
      if saved and kind == "textdb" then State.CloudCode, State.CloudKind = code, "textdb" end
      if saved then
        pcall(function() if type(writefile) == "function" then writefile(CFG.KODE_FILE, tostring(State.CloudCode)) end end)
        if codeBox then codeBox.Text = State.CloudCode end
        copyToClipboard(State.CloudCode)
        toast("Tersimpan & kode disalin: " .. State.CloudCode, Warna.Hijau)
      else
        toast("Gagal simpan - executor tidak mengizinkan HTTP POST", Warna.Merah)
      end
    end)
  end

  importCloud = function(codeArg, diam)
    local code = normalizeCode(codeArg or (codeBox and codeBox.Text or ""))
    if #code < 4 or not code:find("-", 1, true) then
      toast("Isi kode dulu di kolom (mis. es-ab12-cd34)", Warna.Kuning)
      return
    end
    if not diam then toast("Mengimpor tabung dari kode " .. code .. "...", Warna.Biru) end
    task.spawn(function()
      local body = nil
      if code:sub(1, 3) == "jb-" then
        local ok, b = httpReq({Url = "https://jsonblob.com/api/jsonBlob/" .. code:sub(4), Method = "GET"})
        if ok and b and #b > 0 then body = b end
      else
        for _, host in ipairs(CLOUD_READS) do
          local ok, b = httpReq({Url = host .. code, Method = "GET"})
          if ok and b and #b > 0 then body = b break end
        end
      end
      if not body then
        toast(diam and "Kode default gagal dimuat - impor manual di tab SISTEM" or "Kode tidak ditemukan / HTTP GET gagal", diam and Warna.Kuning or Warna.Merah)
        return
      end
      local okD, data = pcall(function() return HttpService:JSONDecode(body) end)
      if not okD or type(data) ~= "table" or type(data.tubes) ~= "table" then
        toast(diam and "Data kode default tidak valid" or "Data pada kode tidak valid", Warna.Merah)
        return
      end
      local function ujungKey(p)
        return math.floor(p.X * 100 + 0.5) .. "|" .. math.floor(p.Y * 100 + 0.5) .. "|" .. math.floor(p.Z * 100 + 0.5)
      end
      local sudahAda = {}
      for _, t in ipairs(Tubes) do
        sudahAda[ujungKey(t.points[1]) .. "->" .. ujungKey(t.points[#t.points]) .. (t.wallMode and "|wall" or "|lantai")] = true
      end
      local n, dup = 0, 0
      for _, rt in ipairs(data.tubes) do
        if #Tubes >= CFG.MAX_TUBES then break end
        if type(rt) == "table" and type(rt.p) == "table" and #rt.p >= 2 and #rt.p <= CFG.MAX_SEG * 3 + 10 then
          local pts, valid = {}, true
          for _, q in ipairs(rt.p) do
            if type(q) == "table" and #q >= 3 and type(q[1]) == "number" and type(q[2]) == "number" and type(q[3]) == "number" then
              pts[#pts + 1] = Vector3.new(q[1], q[2], q[3])
            else
              valid = false break
            end
          end
          if valid and #pts >= 2 then
            local nrm = (type(rt.n) == "table" and type(rt.n[1]) == "number" and type(rt.n[2]) == "number" and type(rt.n[3]) == "number") and Vector3.new(rt.n[1], rt.n[2], rt.n[3]) or nil
            local phys = (type(rt.f) == "table" and #rt.f >= 4 and type(rt.f[1]) == "number" and type(rt.f[2]) == "number" and type(rt.f[3]) == "number" and type(rt.f[4]) == "number")
              and { friction = rt.f[1], fw = rt.f[2], ela = rt.f[3], ew = rt.f[4], licin = rt.f[1] <= CFG.SLIP_LICIN } or nil
            local final = dedupPts(pts)
            local key = ujungKey(final[1]) .. "->" .. ujungKey(final[#final]) .. (rt.w == 1 and "|wall" or "|lantai")
            if sudahAda[key] then
              dup += 1
            else
              local t = createTubeFromPoints(final, rt.m, rt.w == 1, nrm, phys, (rt.g == 1) and "panjat" or "pijak")
              if t then sudahAda[key] = true n += 1 end
            end
          end
        end
      end
      if n > 0 then
        refreshList()
        local sisa = dup > 0 and (" - " .. dup .. " duplikat dilewati") or ""
        toast((diam and ("Kode default dimuat: " .. code .. " - ") or "Impor OK - ") .. n .. " tabung baru" .. sisa, Warna.Hijau)
      elseif dup > 0 then
        refreshList()
        toast("Semua " .. dup .. " tabung sudah ada", Warna.Biru)
      else
        toast("Tidak ada tabung valid dalam kode", Warna.Merah)
      end
    end)
  end
  -- DAFTAR TABUNG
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

  local function teleportKeTabung(t)
    local char = getChar()
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not (char and hrp and hrp.Parent) then
      toast("Karakter belum siap untuk teleport", Warna.Merah)
      return
    end
    local best, bd = nil, nil
    for _, p in ipairs(t.points) do
      local d = (p - hrp.Position).Magnitude
      if not bd or d < bd then best, bd = p, d end
    end
    hrp.CFrame = CFrame.new((best or t.points[1]) + Vector3.new(0, 4, 0))
    toast("Teleport ke " .. t.name, Warna.Hijau)
  end

  refreshList = function()
    if not listHolder then return end
    for _, c in ipairs(listHolder:GetChildren()) do
      if c:IsA("Frame") or c:IsA("TextButton") then c:Destroy() end
    end
    local entries = {}
    for _, t in ipairs(Tubes) do entries[#entries + 1] = {t = t, dist = tubeDistance(t)} end
    if State.SortByDist then
      table.sort(entries, function(a, b) return (a.dist or math.huge) < (b.dist or math.huge) end)
    end
    for idx, e in ipairs(entries) do
      local t = e.t
      local row = buat("TextButton", {
        BackgroundColor3 = State.TeleportOn and Warna.HijauMuda or Warna.AbuItem,
        Size = UDim2.new(1, 0, 0, 38), BorderSizePixel = 0, AutoButtonColor = false, Text = "", LayoutOrder = idx,
      }, listHolder)
      buat("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
      row.MouseButton1Click:Connect(function()
        if State.TeleportOn then teleportKeTabung(t) else toast("Nyalakan toggle 'Teleport ke Tabung' dulu", Warna.Kuning) end
      end)
      buat("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 3), Size = UDim2.new(1, -110, 0, 16),
        FontFace = fnt("bold"), TextSize = 12, TextColor3 = Warna.TeksGelap,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = t.name,
      }, row)
      local chip = buat("TextLabel", {
        BackgroundColor3 = Warna.Card2, Position = UDim2.new(1, -98, 0, 4), Size = UDim2.fromOffset(90, 15),
        FontFace = fnt("bold"), TextSize = 10, TextColor3 = Warna.BiruMuda,
        Text = "jarak " .. (e.dist and (fmt1(e.dist) .. " stud") or "-"),
      }, row)
      buat("UICorner", {CornerRadius = UDim.new(0, 6)}, chip)
      local extra = (t.phys and t.phys.licin) and " | licin" or ""
      if t.func == "panjat" then extra = extra .. " | panjat" end
      if State.TeleportOn then extra = extra .. " | klik = TP" end
      buat("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 20), Size = UDim2.new(1, -20, 0, 14),
        FontFace = fnt("reg"), TextSize = 11, TextColor3 = Warna.AbuTeks,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = fmt1(pathLength(t.points)) .. " stud | " .. tostring(#t.points - 1) .. " segmen | "
          .. (t.mode == "neon" and "Neon Lembut" or "Transparan")
          .. (t.wallMode and " | dinding" or " | tanah") .. extra,
      }, row)
    end
    if countLabel then countLabel.Text = tostring(#Tubes) .. " tabung aktif" end
  end

  -- GUI OPEN/CLOSE & KEYBIND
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
  togglePanel = function() if root.Visible then minimizeGui() else bukaGui() end end
  minBtn.MouseButton1Click:Connect(function() ripple(minBtn, Warna.Ungu2) minimizeGui() end)

  catat(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if State.Removed then return end
    local kc = input.KeyCode
    if (kc == Enum.KeyCode.W or kc == Enum.KeyCode.A or kc == Enum.KeyCode.S or kc == Enum.KeyCode.D)
    and not UserInputService:GetFocusedTextBox() and State.BhopOn then
      setFeature("Bhop", false)
      return
    end
    if gameProcessed or UserInputService:GetFocusedTextBox() then return end
    if kc == CFG.TOGGLE_KEY then togglePanel()
    elseif kc == CFG.BHOP_KEY then setFeature("Bhop", not State.BhopOn)
    elseif kc == Enum.KeyCode.Escape and draft then
      draft = nil
      clearPreview()
      toast("Draft dibatalkan", Warna.Kuning)
    end
  end))

  -- UNLOAD & WATCHDOG
  unloadScript = function()
    if State.Removed then return end
    State.Removed = true
    draft = nil
    if unloadExtras then pcall(unloadExtras) end
    pcall(function() RunService:UnbindFromRenderStep("SILAU_BHOP") end)
    pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.Default end)
    for _, c in ipairs(semuaKoneksi) do pcall(function() c:Disconnect() end) end
    table.clear(semuaKoneksi)
    warn(VERSI_TAG .. " Tabung ikut dihapus - pastikan sudah simpan cloud sebelumnya!")
    pcall(function() if tubeFolder then tubeFolder:Destroy() end end)
    tubeFolder, previewFolder = nil, nil
    pcall(function() if screenGui then screenGui:Destroy() end end)
    _G.__SILAU_SATHI_TOKEN__ = nil
    pcall(function() GENVS.SILAU_SATHI_API = nil end)
    pcall(function()
      if script and script.Parent then
        script.Disabled = true
        script:Destroy()
      end
    end)
  end
  task.spawn(function()
    while not State.Removed do
      if _G.__SILAU_SATHI_TOKEN__ ~= MY_TOKEN or not screenGui.Parent then
        local adaPenerus = (_G.__SILAU_SATHI_TOKEN__ ~= MY_TOKEN)
        pcall(function() unloadScript(adaPenerus) end)
        break
      end
      task.wait(0.5)
    end
  end)

  -- INISIALISASI TABUNG
  for key, fn in pairs(ModeDots) do fn(key == State.PipeMode) end
  for key, fn in pairs(FuncDots) do fn(key == State.TubeFunc) end
  refreshList()
  setTab(1)
  if #Tubes == 0 and State.CloudCode and State.CloudCode ~= "" then
    task.delay(1.0, function()
      if not State.Removed and #Tubes == 0 then importCloud(State.CloudCode, true) end
    end)
  end
  task.delay(0.15, function()
    local okG, errG = pcall(bukaGui)
    if not okG then warn(VERSI_TAG .. " bukaGui error: " .. tostring(errG)) end
  end)
  toast("Silau ft. Sathi' siap - kode " .. tostring(State.CloudCode) .. " dimuat", Warna.Ungu)
end

initLogic()

GENVS.SILAU_SATHI_API = {
  Setters = Setters,
  State = State,
  Tubes = Tubes,
  refresh = function() if refreshList then refreshList() end end,
}

-- LOGIKA MOVEMENT & VISUAL
local function initSilau()
  local Lighting = game:GetService("Lighting")
  local TeleportService = game:GetService("TeleportService")
  local Terrain = Workspace:FindFirstChildOfClass("Terrain")

  -- SPEED
  local speedSource, speedApplied, speedOriginalOnUnload = nil, nil, nil
  local function applySpeed()
    local hum = getHum()
    if not hum then return end
    local current = tonumber(hum.WalkSpeed) or 16
    if speedApplied == nil or math.abs(current - speedApplied) > 0.01 then speedSource = current end
    if not speedSource or speedSource <= 0 then speedSource = current end
    speedOriginalOnUnload = speedSource
    local base = (State.KatakOn and State.IsSwimming) and (speedSource * CFG.SWIM_BONUS) or speedSource
    local target = base * CFG.SPEED_MULTIPLIER
    hum.WalkSpeed = target
    speedApplied = target
  end

  local function sedangDuduk(h) return h ~= nil and (h.SeatPart ~= nil or h.Sit == true) end
  local function speedServerAuto()
    if State.Removed then return end
    local h = getHum()
    if h and not sedangDuduk(h) then applySpeed() end
  end
  task.spawn(function() task.wait(0.6) speedServerAuto() end)
  catat(LocalPlayer.CharacterAdded:Connect(function()
    speedSource, speedApplied, speedOriginalOnUnload = nil, nil, nil
    task.wait(0.6)
    speedServerAuto()
  end))
  task.spawn(function() while not State.Removed do task.wait(2) speedServerAuto() end end)

  -- MODE KATAK
  local function katakUnbind()
    pcall(function() RunService:UnbindFromRenderStep("SILAU_KATAK") end)
    local h = getHum()
    if h and h.Parent then h.AutoRotate = true end
  end

  Setters.Katak = function(v, silent)
    if State.KatakOn == v then return end
    State.KatakOn = v
    if v then
      RunService:BindToRenderStep("SILAU_KATAK", Enum.RenderPriority.Character.Value + 1, function()
        local h, hrp = cachedHum, cachedHrp
        if not (h and h.Parent and hrp and hrp.Parent) then refreshCharCache() h, hrp = cachedHum, cachedHrp end
        if h and h.Health > 0 and h:GetState() == Enum.HumanoidStateType.Swimming then
          local cam = Workspace.CurrentCamera
          if cam then
            local flat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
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
    syncNotify("Katak", v, silent, "Mode Katak")
  end

  -- MOONWALK
  Setters.Moon = function(v, silent)
    if State.MoonOn == v then return end
    State.MoonOn = v
    if v then
      if State.TengahOn then setFeature("Tengah", false, true) end
      local hum = getHum()
      if hum then hum.AutoRotate = false end
      pcall(function() RunService:UnbindFromRenderStep("SILAU_MOONWALK") end)
      RunService:BindToRenderStep("SILAU_MOONWALK", Enum.RenderPriority.Character.Value + 1, function(dt)
        local h, hrp = cachedHum, cachedHrp
        if not (h and h.Parent and hrp and hrp.Parent) then refreshCharCache() h, hrp = cachedHum, cachedHrp end
        if h and sedangDuduk(h) then
          if not h.AutoRotate then h.AutoRotate = true end
          return
        end
        if h and h.AutoRotate then h.AutoRotate = false end
        if h and hrp and h.Health > 0 then
          local cam = Workspace.CurrentCamera
          if cam and h.MoveDirection.Magnitude > 0.01 then
            local _, yawCam = cam.CFrame:ToOrientation()
            local _, yawSek = hrp.CFrame:ToOrientation()
            local selisih = (((yawCam + math.pi) - yawSek + math.pi) % (2 * math.pi)) - math.pi
            local langkah = math.clamp(selisih * math.min(dt * CFG.MOON_SMOOTH, 1), -CFG.MOON_TURN_MAX * dt, CFG.MOON_TURN_MAX * dt)
            hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, yawSek + langkah, 0)
          end
        end
      end)
    else
      pcall(function() RunService:UnbindFromRenderStep("SILAU_MOONWALK") end)
      local hum = getHum()
      if hum then hum.AutoRotate = true end
    end
    syncNotify("Moon", v, silent, "Moonwalk")
  end
  -- SHIFTLOCK TENGAH
  local sltTween, sltTweening, sltOffsetAsli = nil, false, nil
  local sltDotGui, sltDot, sltUGS
  pcall(function() sltUGS = UserSettings():GetService("UserGameSettings") end)

  local function sltDotShow()
    if sltDot then sltDot.Visible = true return end
    sltDotGui = buat("ScreenGui", { Name = "SilauSathi_TengahDot", ResetOnSpawn = false, DisplayOrder = 99999, IgnoreGuiInset = true })
    sltDot = buat("Frame", {
      Name = "Lingkaran", AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, CFG.SLT_DOT_Y), Size = UDim2.fromOffset(CFG.SLT_DOT, CFG.SLT_DOT),
      BackgroundColor3 = Warna.Putih, BackgroundTransparency = 0.1, BorderSizePixel = 0,
    }, sltDotGui)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, sltDot)
    buat("UIStroke", {Color = Color3.fromRGB(0, 0, 0), Thickness = 1, Transparency = 0.35}, sltDot)
    local kandidat = {}
    pcall(function() if gethui then local hui = gethui() if hui then table.insert(kandidat, hui) end end end)
    pcall(function() table.insert(kandidat, game:GetService("CoreGui")) end)
    pcall(function() local pg = LocalPlayer:WaitForChild("PlayerGui", 5) if pg then table.insert(kandidat, pg) end end)
    for _, t in ipairs(kandidat) do
      pcall(function()
        local lama = t:FindFirstChild("SilauSathi_TengahDot") or t:FindFirstChild("IcePipe_TengahDot")
        if lama and lama ~= sltDotGui then lama:Destroy() end
      end)
    end
    for _, t in ipairs(kandidat) do
      local ok = pcall(function() sltDotGui.Parent = t end)
      if ok and sltDotGui.Parent == t then break end
    end
  end

  local function sltDotHide() if sltDot then sltDot.Visible = false end end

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
        sltTween = TweenService:Create(hum, TweenInfo.new(CFG.SLT_WAKTU, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {CameraOffset = Vector3.zero})
        sltTween:Play()
        local tweenIni = sltTween
        sltTween.Completed:Connect(function() if sltTween == tweenIni then sltTweening = false end end)
      end
      pcall(function() RunService:UnbindFromRenderStep("SILAU_TENGAH") end)
      RunService:BindToRenderStep("SILAU_TENGAH", Enum.RenderPriority.Camera.Value + 1, function()
        local h = cachedHum
        if not (h and h.Parent) then refreshCharCache() h = cachedHum end
        if h and h.Health > 0 then
          if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter end
          if sltUGS and sltUGS.RotationType ~= Enum.RotationType.CameraRelative then pcall(function() sltUGS.RotationType = Enum.RotationType.CameraRelative end) end
          if not sltTweening and h.CameraOffset ~= Vector3.zero then h.CameraOffset = Vector3.zero end
        end
      end)
      pcall(function() UserInputService.MouseIconEnabled = false end)
      sltDotShow()
    else
      pcall(function() RunService:UnbindFromRenderStep("SILAU_TENGAH") end)
      UserInputService.MouseBehavior = Enum.MouseBehavior.Default
      if sltUGS then pcall(function() sltUGS.RotationType = Enum.RotationType.MovementRelative end) end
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
      or obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") or obj:IsA("SurfaceGui")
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
    for obj, t in pairs(hiddenParts) do pcall(function() if obj.Parent then obj.Transparency = t end end) end
    table.clear(hiddenParts)
    for obj, e in pairs(hiddenBB) do pcall(function() if obj.Parent then obj.Enabled = e end end) end
    table.clear(hiddenBB)
    for obj, e in pairs(hiddenEffects) do pcall(function() if obj.Parent then obj.Enabled = e end end) end
    table.clear(hiddenEffects)
    for hum, d in pairs(hiddenHumans) do pcall(function() if hum.Parent then hum.DisplayDistanceType = d end end) end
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
    return (hum and hum.SeatPart and hum.SeatPart:FindFirstAncestorOfClass("Model") == model) or false
  end

  local function vehicleModelFromPart(part)
    local m = part:FindFirstAncestorOfClass("Model")
    while m do
      if m:FindFirstChildWhichIsA("Humanoid", true) then return nil end
      if m:FindFirstChildWhichIsA("VehicleSeat", true) or m:FindFirstChildWhichIsA("Seat", true) then
        local s = m:GetExtentsSize()
        return (math.max(s.X, s.Y, s.Z) <= 64) and m or nil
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
    for p, t in pairs(set) do pcall(function() if p.Parent then p.Transparency = t end end) end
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
    for m in pairs(vehParts) do if not near[m] then restoreVehicle(m) end end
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
  -- HIDE CAHAYA ITEM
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
    for obj, enabled in pairs(itemLightOriginal) do pcall(function() if obj.Parent then obj.Enabled = enabled end end) end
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
      sapuCahayaItem(char)
      sapuCahayaItem(backpack)
      if char then table.insert(itemLightConns, char.DescendantAdded:Connect(function(o) task.defer(sembunyikanCahayaItem, o) end)) end
      if backpack then table.insert(itemLightConns, backpack.DescendantAdded:Connect(function(o) task.defer(sembunyikanCahayaItem, o) end)) end
      table.insert(itemLightConns, LocalPlayer.CharacterAdded:Connect(function(c)
        if State.ItemLightOn then
          task.wait(0.25)
          sapuCahayaItem(c)
          table.insert(itemLightConns, c.DescendantAdded:Connect(function(o) task.defer(sembunyikanCahayaItem, o) end))
        end
      end))
    else
      pulihkanCahayaItem()
    end
    syncNotify("ItemLight", v, silent, "Hide Cahaya Item")
  end

  -- CAHAYA AUTO
  local LIGHT_CFG = { JAM_MALAM_MULAI = 18, JAM_MALAM_AKHIR = 6, MALAM_AMBIENT = Color3.fromRGB(200, 200, 210), MALAM_OUTDOOR = Color3.fromRGB(200, 200, 210), MALAM_BRIGHTNESS = 3 }
  local cahayaSnap, cahayaIsDay, lightConn = nil, nil, nil

  local function apakahMalam()
    local jam = Lighting.ClockTime
    return jam >= LIGHT_CFG.JAM_MALAM_MULAI or jam < LIGHT_CFG.JAM_MALAM_AKHIR
  end

  local function terapkanMalam()
    if not cahayaSnap then
      cahayaSnap = { Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness, GlobalShadows = Lighting.GlobalShadows }
    end
    Lighting.Ambient = LIGHT_CFG.MALAM_AMBIENT
    Lighting.OutdoorAmbient = LIGHT_CFG.MALAM_OUTDOOR
    Lighting.Brightness = LIGHT_CFG.MALAM_BRIGHTNESS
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
    if malam then terapkanMalam() else pulihkanLighting() end
  end

  local function bersihkanCahayaAuto()
    if lightConn then pcall(function() lightConn:Disconnect() end) lightConn = nil end
    pulihkanLighting()
    cahayaIsDay = nil
  end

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
        if State.LightOn and not State.Removed then pcall(perbaruiCahayaAuto) end
      end)
    else
      bersihkanCahayaAuto()
    end
    syncNotify("Light", v, silent, "Cahaya Auto")
  end
  -- PART RESIZER (TANGGA / TALI / PAPAN / BATU)
  local tanggaOriginal, taliOriginal, papanOriginal, batuOriginal = {}, {}, {}, {}
  local tanggaConn
  local BATU_MAX_AXIS = 40

  local BODY_PARTS = {
    HumanoidRootPart = true, Torso = true, Head = true, UpperTorso = true, LowerTorso = true,
    Waist = true, Root = true, LeftArm = true, RightArm = true, LeftLeg = true, RightLeg = true,
    LeftUpperArm = true, RightUpperArm = true, LeftLowerArm = true, RightLowerArm = true,
    LeftHand = true, RightHand = true, LeftUpperLeg = true, RightUpperLeg = true,
    LeftLowerLeg = true, RightLowerLeg = true, LeftFoot = true, RightFoot = true,
  }

  local function inCharacter(part)
    if BODY_PARTS[part.Name] then return true end
    local node = part.Parent
    while node and node ~= Workspace do
      if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then return true end
      node = node.Parent
    end
    return false
  end

  local function sudahDiklaim(part)
    return tanggaOriginal[part] or taliOriginal[part] or papanOriginal[part] or batuOriginal[part]
  end

  local function namaAtauAncestor(part, kw)
    if string.find(string.lower(part.Name or ""), kw, 1, true) then return true end
    local node = part.Parent
    while node and node ~= Workspace do
      if string.find(string.lower(node.Name or ""), kw, 1, true) then return true end
      node = node.Parent
    end
    return false
  end

  local function tanggaScaleOf(pct) return 1 + (math.clamp(pct, 0.5, 5) / 100) end
  local function tanggaScaledSize(orig, f)
    local xs, ys, zs = orig.X, orig.Y, orig.Z
    local m = math.max(xs, ys, zs)
    return (m == xs and Vector3.new(xs * f, ys, zs)) or (m == ys and Vector3.new(xs, ys * f, zs)) or Vector3.new(xs, ys, zs * f)
  end
  local function isLadderCandidate(part)
    if not part:IsA("BasePart") or part == Terrain or sudahDiklaim(part) or inCharacter(part) then return false end
    return part:IsA("TrussPart") or namaAtauAncestor(part, "ladder")
  end
  local function tanggaApply(part)
    if sudahDiklaim(part) then return end
    tanggaOriginal[part] = part.Size
    pcall(function() part.Size = tanggaScaledSize(part.Size, tanggaScaleOf(State.TanggaThick)) end)
  end
  local function tanggaApplyAll(pct)
    State.TanggaThick = math.clamp(pct, 0.5, 5)
    local f = tanggaScaleOf(State.TanggaThick)
    for part, orig in pairs(tanggaOriginal) do pcall(function() if part.Parent then part.Size = tanggaScaledSize(orig, f) end end) end
  end

  local function taliScaleOf(pct) return 1 + (math.clamp(pct, 1, 84) / 100) end
  local function taliScaledSize(orig, f)
    local xs, ys, zs = orig.X, orig.Y, orig.Z
    local m = math.max(xs, ys, zs)
    return (m == xs and Vector3.new(xs, ys * f, zs * f)) or (m == ys and Vector3.new(xs * f, ys, zs * f)) or Vector3.new(xs * f, ys * f, zs)
  end
  local function isTaliCandidate(part)
    if not part:IsA("BasePart") or part == Terrain or sudahDiklaim(part) or inCharacter(part) then return false end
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
    for part, orig in pairs(taliOriginal) do pcall(function() if part.Parent then part.Size = taliScaledSize(orig, f) end end) end
  end

  local function papanScaleOf(pct) return 1 + (math.clamp(pct, 1, 20) / 100) end
  local function papanScaledSize(orig, f)
    local xs, ys, zs = orig.X, orig.Y, orig.Z
    local ax = {{xs, 1}, {ys, 2}, {zs, 3}}
    table.sort(ax, function(a, b) return a[1] < b[1] end)
    local out = {xs, ys, zs}
    out[ax[2][2]] = ax[2][1] * f
    return Vector3.new(out[1], out[2], out[3])
  end
  local function isPapanCandidate(part)
    if not part:IsA("BasePart") or part == Terrain or sudahDiklaim(part) or inCharacter(part) or namaAtauAncestor(part, "ladder") then return false end
    local nm = string.lower(part.Name or "")
    if nm:find("cardboard", 1, true) then return false end
    if nm:find("plank", 1, true) or nm:find("board", 1, true) or nm:find("dock", 1, true) or namaAtauAncestor(part, "plank") then return true end
    if nm:find("step", 1, true) and namaAtauAncestor(part, "rope") then return true end
    local s = part.Size
    local ax = {s.X, s.Y, s.Z}
    table.sort(ax)
    return ax[1] <= 1 and ax[2] >= 1.5 and ax[2] <= 5 and ax[3] >= 4 and ax[3] <= 30 and ax[3] >= 2 * ax[2]
  end
  local function papanApply(part)
    if sudahDiklaim(part) then return end
    papanOriginal[part] = part.Size
    pcall(function() part.Size = papanScaledSize(part.Size, papanScaleOf(State.PapanThick)) end)
  end
  local function papanApplyAll(pct)
    State.PapanThick = math.clamp(pct, 1, 20)
    local f = papanScaleOf(State.PapanThick)
    for part, orig in pairs(papanOriginal) do pcall(function() if part.Parent then part.Size = papanScaledSize(orig, f) end end) end
  end

  local function batuScaleOf(pct) return 1 + (math.clamp(pct, 1, 20) / 100) end
  local function batuScaledSize(orig, f) return Vector3.new(orig.X * f, orig.Y * f, orig.Z * f) end
  local function isBatuCandidate(part)
    if not part:IsA("BasePart") or part == Terrain or sudahDiklaim(part) or inCharacter(part) then return false end
    if not (namaAtauAncestor(part, "boulder") or namaAtauAncestor(part, "iceberg")) then return false end
    local s = part.Size
    local ax = {s.X, s.Y, s.Z}
    table.sort(ax)
    return ax[3] <= BATU_MAX_AXIS and ax[3] <= 2.5 * ax[1]
  end
  local function batuApply(part)
    if sudahDiklaim(part) then return end
    batuOriginal[part] = part.Size
    pcall(function() part.Size = batuScaledSize(part.Size, batuScaleOf(State.BatuThick)) end)
  end
  local function batuApplyAll(pct)
    State.BatuThick = math.clamp(pct, 1, 20)
    local f = batuScaleOf(State.BatuThick)
    for part, orig in pairs(batuOriginal) do pcall(function() if part.Parent then part.Size = batuScaledSize(orig, f) end end) end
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

  -- REJOIN
  rejoin = function()
    toast("Rejoin dalam 3 detik...", Warna.Biru, "fitur")
    task.delay(3, function()
      local ok = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
      if not ok then pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end) end
    end)
  end

  -- RESTORE SAAT UNLOAD
  unloadExtras = function()
    pcall(setFeature, "Katak", false, true)
    pcall(setFeature, "Moon", false, true)
    pcall(setFeature, "Tengah", false, true)
    pcall(setFeature, "Hide", false, true)
    pcall(setFeature, "Tangga", false, true)
    pcall(setFeature, "Light", false, true)
    pcall(bersihkanCahayaAuto)
    pcall(setFeature, "ItemLight", false, true)
    pcall(function() RunService:UnbindFromRenderStep("SILAU_KATAK") end)
    pcall(function() RunService:UnbindFromRenderStep("SILAU_MOONWALK") end)
    pcall(function() RunService:UnbindFromRenderStep("SILAU_TENGAH") end)
    pcall(function()
      if sltDotGui then sltDotGui:Destroy() end
      sltDotGui, sltDot = nil, nil
    end)
    pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.Default end)
    pcall(function() UserSettings():GetService("UserGameSettings").RotationType = Enum.RotationType.MovementRelative end)
    pcall(function() UserInputService.MouseIconEnabled = true end)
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

  -- KARAKTER & SWIM STATE
  local initedChar
  local function initCharacter(char)
    if State.Removed or initedChar == char then return end
    local hum = char:WaitForChild("Humanoid", 10)
    if not hum then return end
    initedChar = char
    local function matikanGerak()
      local ada = State.MoonOn or State.TengahOn
      if State.MoonOn then setFeature("Moon", false, true) end
      if State.TengahOn then setFeature("Tengah", false, true) end
      if ada and not State.Removed then toast("Tengah/Moonwalk OFF (mati/respawn)", Warna.Kuning, "fitur") end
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
    if not State.Removed then applySpeed() end
  end

  catat(LocalPlayer.CharacterAdded:Connect(initCharacter))
  task.spawn(function()
    local c = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    initCharacter(c)
  end)

  -- HOOK PEMAIN & LOOP KENDARAAN
  catat(Players.PlayerAdded:Connect(playerHideHook))
  for _, plr in ipairs(Players:GetPlayers()) do playerHideHook(plr) end
  catat(Players.PlayerRemoving:Connect(function(plr) if plr.Character then unhideCharacter(plr.Character) end end))

  task.spawn(function()
    while not State.Removed do
      if State.HideOn then pcall(updateVehicles) end
      task.wait(0.8)
    end
  end)

  -- KEYBIND MOVEMENT & VISUAL
  catat(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if State.Removed then return end
    if input.KeyCode == Enum.KeyCode.S and not UserInputService:GetFocusedTextBox() and State.MoonOn then
      setFeature("Moon", false)
      return
    end
    if gameProcessed or UserInputService:GetFocusedTextBox() then return end
    local kc = input.KeyCode
    if kc == Enum.KeyCode.C then setFeature("Katak", not State.KatakOn)
    elseif kc == Enum.KeyCode.F then setFeature("Moon", not State.MoonOn)
    elseif kc == Enum.KeyCode.LeftShift or kc == Enum.KeyCode.RightShift then setFeature("Tengah", not State.TengahOn)
    elseif kc == Enum.KeyCode.R then setFeature("Hide", not State.HideOn)
    elseif kc == Enum.KeyCode.T then setFeature("Light", not State.LightOn)
    elseif kc == Enum.KeyCode.X then setFeature("Tangga", not State.TanggaOn) end
  end))

  -- INISIALISASI AKHIR
  setFeature("ItemLight", true, true)
  setFeature("Tangga", false, true)
end

initSilau()

-- PENUTUP XPCALL
end, function(e)
  print("==================================================")
  print(VERSI_TAG .. " ERROR SAAT LOAD:")
  print(tostring(e))
  pcall(function() print(debug.traceback("", 2)) end)
  print("==================================================")
end)

if not __SILAU_SATHI_LOAD_OK__ then
  warn(VERSI_TAG .. " Script GAGAL load - lihat error di console executor.")
end
