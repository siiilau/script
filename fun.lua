local TAG = "[Silau ft. Sathi']"
local __ICEPIPE_LOAD_OK__ = xpcall(function()
local RunService = game:GetService("RunService")
if not RunService:IsClient() then
  warn(TAG .. " GAGAL: harus jalan di CLIENT!")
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
  warn(TAG .. " GAGAL: LocalPlayer belum ada.")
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
_G.__ICEPIPE_TOKEN__ = MY_TOKEN
local CFG = {
  TOGGLE_KEY = Enum.KeyCode.G,
  BHOP_KEY   = Enum.KeyCode.L,
  UI_LEBAR   = 380, UI_TINGGI = 660,
  UI_SCALE_MIN = 0.45, UI_SCALE_MAX = 1.25,
  STEP    = 2.5,
  THICK   = 0.5,
  MAX_SEG = 140,
  MAX_TUBES = 300,
  MAX_LEN = 350,
  CLICK_WINDOW = 0.35,
  SPEED_MULTIPLIER = 1.0,
  SLOW_WALKSPEED  = 5,   -- Slow Motion: speed jalan (mis. 17) dibikin 5
  SLT_SWIM_BONUS   = 1.08,
  BHOP_SPEED_BONUS = 1.05, -- Bhop (L): speed server + 5%
  MOON_TURN_MAX = 12, MOON_SMOOTH = 10,
  SLT_WAKTU = 0.25, SLT_DOT = 7, SLT_DOT_Y = 0.60,
  BHOP_MIN_MOVE = 0.05,
  SLIP_LICIN    = 0.06,
  KODE_DEFAULT  = "es-prjg-j9me",  -- kode utama (kode simpanan 1)
  KODE_SIMPANAN = { "es-prjg-j9me", "es-qj46-f67t" }, -- 2 kode simpanan — auto-dipanggil saat script jalan
  KODE_FILE     = "icepipe_kode.txt",
  SOUND_ON = false,
  TOAST_TABUNG = true,
  TOAST_FITUR = false,
  SND_PING = "rbxasset://sounds/electronicpingshort.wav",
}
local Warna = {
  -- palet premium TERANG: putih bersih + aksen biru-ungu mahal
  Ungu      = Color3.fromRGB(124, 58, 237),
  Ungu2     = Color3.fromRGB(139, 92, 246),
  UnguMuda  = Color3.fromRGB(109, 88, 246),
  Biru      = Color3.fromRGB(37, 99, 235),
  Biru2     = Color3.fromRGB(96, 165, 250),
  BiruMuda  = Color3.fromRGB(37, 99, 235),
  Hitam     = Color3.fromRGB(224, 228, 240),
  Hitam2    = Color3.fromRGB(255, 255, 255),
  Putih     = Color3.fromRGB(255, 255, 255),
  PutihLap  = Color3.fromRGB(246, 247, 252),
  AbuMuda   = Color3.fromRGB(226, 230, 241),
  AbuItem   = Color3.fromRGB(241, 243, 250),
  TeksGelap = Color3.fromRGB(30, 36, 54),
  AbuTeks   = Color3.fromRGB(112, 120, 146),
  AbuGelap  = Color3.fromRGB(170, 177, 198),
  Merah     = Color3.fromRGB(225, 29, 72),
  MerahMuda = Color3.fromRGB(255, 228, 236),
  Hijau     = Color3.fromRGB(22, 163, 74),
  Hijau2    = Color3.fromRGB(5, 150, 105),
  HijauMuda = Color3.fromRGB(209, 250, 229),
  Kuning    = Color3.fromRGB(202, 138, 4),
  Oranye    = Color3.fromRGB(234, 88, 12),
  Gray      = Color3.fromRGB(140, 148, 168),
  Card2     = Color3.fromRGB(226, 231, 242),
}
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
  HideTubeOn = false, -- hide/unhide tabung: tabung tetap ada, cuma tidak kelihatan
  SlowOn = false,     -- Slow Motion: gerakan jadi sangat lambat
  PipeMode = "transparan", -- default tabung: Transparan (Es), bisa diganti di Mode Warna
  SortByDist = false,
  CloudCode = nil, -- kode AKTIF (diisi saat memuat/menyimpan)
  CloudKind = "textdb",
  Kode = nil, -- SIMPANAN kode tunggal (default es-7xtt-e8ug — cukup 1 kode)
  IsSwimming = false,
  TanggaThick = 3, TaliThick = 50, PapanThick = 8, BatuThick = 8,
}
do
  -- Baca kode tunggal dari file executor; kalau belum ada pakai es-7xtt-e8ug.
  local function bacaKodeFile(nama)
    local ok, isi = pcall(function()
      if type(isfile) == "function" and type(readfile) == "function"
      and isfile(nama) then
        return readfile(nama)
      end
    end)
    if ok and type(isi) == "string" then
      local c = isi:gsub("%s+", "")
      c = c:match("[%w%-]+")
      if c and #c >= 4 and c:find("-", 1, true) then
        return c
      end
    end
    return nil
  end
  State.Kode = bacaKodeFile(CFG.KODE_FILE) or CFG.KODE_DEFAULT
end
local Setters, Switches = {}, {}
local setFeature, togglePanel, unloadScript, toast
local syncNotify, unloadExtras, rejoin
local refreshList, deleteAllTubes, saveCloud, importCloud, copyCodeNow, setPipeMode, applyModeAll
local ModeDots = {}
local codeBox, listHolder, countLabel

-- [EMOTE] UI + state
local emoteList, emoteSearch, emoteStatus, emoteLoopBtn
local stopAbsoluteEmote, playEmoteSlot, setEmoteLoop, emoteStatusSet, refreshEmoteList
local EMOTE_TRACK, EMOTE_ANIMATION, EMOTE_STARTING_UNTIL = nil, nil, 0
local EMOTE_LOOP = true
local EMOTE_TRACK_PUBLIK = false -- track dari sistem emote katalog (tidak di-destroy)
local EMOTE_TIP_CACHE = {}       -- id -> AssetTypeId (24 = Animation, 61 = emote katalog UGC)
local EMOTE_ID_DALAM = {}        -- id katalog -> id Animation asli di dalamnya (cache)
local lastEmoteAbsolute = nil
local lastEmoteData = nil -- { nama = , id = } emote terakhir APA PUN (daftar sendiri / bawaan 1-8 / hasil sync) untuk tombol H
-- [SYNC EMOTE — mekanik porting dari CAMERA] 1 emote per sync, 2 arah
local syncStatus, syncDariList, syncKeList, syncKeBtn
local SYNC_TARGET_PLR = nil        -- target SYNC DARI ORANG (emote dia -> aku)
local SYNC_KE_SELECTED = {}        -- [player] = true (SYNC KE ORANG: aku -> mereka)
local SYNC_KE_APPLIED = {}         -- [player] = { track = , anim = } replay aktif
local SYNC_KE_ACTIVE = false       -- apakah mode SYNC KE ORANG sedang ON
local SYNC_KE_LAST_SOURCE = nil    -- { id = , looped = , speed = } emote saat apply terakhir
local EMOTE_BAWAAN_CAPTURE_UNTIL = 0 -- jendela tangkap animasi emote bawaan /e 1..8
local syncRefreshDariList, syncRefreshKeList, syncKeRefreshBtn, syncKeApply
local syncDariOrang, syncKeToggle, syncKeClearOne, syncKeClearAll
-- 34 EMOTE TERPILIH (16 lama + 18 baru dari katalog CAMERA; 5 ID duplikat
-- antar-katalog sudah disatukan) — slot /e 9 sampai /e 34
local EMOTE_TERPILIH = {
  { nama = "Senderan Kalcer V2",      id = 88921491684255 },
  { nama = "Pose Slay Baddie",        id = 118872968335642 },
  { nama = "Gaya Ulat",               id = 119096405600200 },
  { nama = "Ketawa Jahat",            id = 92051324918390 },
  { nama = "Chill Guy Pose",          id = 101634813744727 },
  { nama = "Stylish King Pose",       id = 139518154452057 },
  { nama = "Endless Levitating Aura", id = 78584973519852 },
  { nama = "Floating in Space Spin",  id = 95129498282279 },
  { nama = "Cute Wife Pose",          id = 129100070542534 }, -- animasi "Cute Kawaii Poses >-<"
  { nama = "JoJo Pose",               id = 100899811350505 },
  { nama = "Japanese Sit",            id = 122280209182226 },
  { nama = "Sad Sit",                 id = 97148238061432 },
  { nama = "Laying Down Leg Kicks",   id = 112415605376652 },
  { nama = "Floating Laying Pose",    id = 89315200776620 },
  { nama = "Goofy Orange Cat Dance",  id = 100015044616958 },
  { nama = "Baby's Tantrum",          id = 123263330551608 },
  -- 18 emote baru (diambil dari fitur kamera / EMOTE_CATALOG)
  { nama = "Pele Air Punch",          id = 97163141893512 },
  { nama = "Drop Kick",               id = 84572399075345 },
  { nama = "Push Ups",                id = 70639327819779 },
  { nama = "Tokyo Aura Car Lean",     id = 115719802373108 },
  { nama = "IT Girl Profile Pose",    id = 96639700870222 },
  { nama = "Wish Nle Limited",        id = 78738066022233 },
  { nama = "I Got That Feeling",      id = 124255211130291 },
  { nama = "Shake",                   id = 117001067816633 },
  { nama = "Balenci Balenci",         id = 95117425889132 },
  { nama = "Moon Walk",               id = 124799211495644 },
  { nama = "Da Hood Stomp",           id = 93001614319199 },
  { nama = "Luffy Gear 2 Gomu Gomu",  id = 73942924848209 },
  { nama = "Chilled Lay Down Idle",   id = 131189873868947 },
  { nama = "Car Lean Sit Pose",       id = 119841426447216 },
  { nama = "Spin Around With Friend", id = 80879471830819 },
  { nama = "Hand On Hip Pose",        id = 71307846281220 },
  { nama = "Clingy Leg Hug",          id = 111905350924281 },
  { nama = "Ghost Floating",          id = 112082806790047 },
}
local EMOTE_INDEKS = {}
for i, e in ipairs(EMOTE_TERPILIH) do
  EMOTE_INDEKS[string.lower(e.nama)] = i
  EMOTE_INDEKS[tostring(e.id)] = i
end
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
  warn(TAG .. " GAGAL: tidak bisa memasang GUI.")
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
  Color = ColorSequence.new(Warna.Ungu, Warna.Biru),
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
  Size = UDim2.new(1, 0, 0, 52),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  Active = true,
}, panel)
local headerBg = buat("Frame", {
  Size = UDim2.new(1, 0, 1, 0),
  BackgroundColor3 = Warna.Hitam2,
  BorderSizePixel = 0,
}, header)
buat("UICorner", {CornerRadius = UDim.new(0, 11)}, headerBg)
buat("UIGradient", {
  Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(238, 243, 255)),
  Rotation = 20,
}, headerBg)
local logoDot = buat("Frame", {
  AnchorPoint = Vector2.new(0, 0.5),
  Position = UDim2.new(0, 14, 0.5, 0),
  Size = UDim2.fromOffset(32, 32),
  BackgroundColor3 = Warna.Ungu,
  BorderSizePixel = 0,
}, header)
buat("UICorner", {CornerRadius = UDim.new(0, 10)}, logoDot)
buat("UIStroke", {Color = Warna.Ungu2, Thickness = 1, Transparency = 0.35}, logoDot)
buat("UIGradient", {
  Color = ColorSequence.new(Warna.Ungu2, Warna.Biru),
  Rotation = 45,
}, logoDot)
buat("TextLabel", {
  BackgroundTransparency = 1,
  Size = UDim2.new(1, 0, 1, 0),
  FontFace = fnt("judul"),
  Text = "❄",
  TextColor3 = Warna.Putih,
  TextSize = 18,
}, logoDot)
local title = buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 56, 0, 7),
  Size = UDim2.new(1, -150, 0, 22),
  FontFace = fnt("judul"),
  Text = "Silau ft. Sathi'",
  TextColor3 = Warna.Putih,
  TextSize = 19,
  TextXAlignment = Enum.TextXAlignment.Left,
}, header)
buat("UIGradient", {
  Color = ColorSequence.new(Warna.Ungu, Warna.Biru),
}, title)
buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 56, 0, 30),
  Size = UDim2.new(1, -150, 0, 12),
  FontFace = fnt("semi"),
  Text = "I C E P I P E  ·  P R E M I U M",
  TextColor3 = Warna.AbuTeks,
  TextSize = 10,
  TextXAlignment = Enum.TextXAlignment.Left,
}, header)
local minBtn = buat("TextButton", {
  Size = UDim2.fromOffset(28, 28),
  Position = UDim2.new(1, -40, 0, 12),
  BackgroundColor3 = Warna.Card2,
  BorderSizePixel = 0,
  FontFace = fnt("bold"),
  Text = "–",
  TextColor3 = Warna.TeksGelap,
  TextSize = 18,
  AutoButtonColor = false,
}, header)
buat("UICorner", {CornerRadius = UDim.new(0, 9)}, minBtn)
buat("UIStroke", {Color = Warna.Ungu, Thickness = 1, Transparency = 0.3}, minBtn)
local accent = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 2),
  Position = UDim2.new(0, 0, 0, 52),
  BorderSizePixel = 0,
}, panel)
local accentGrad = buat("UIGradient", {
  Color = ColorSequence.new(Warna.Ungu, Warna.Biru2),
}, accent)
tween(accentGrad, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {Rotation = 360})
local resizeState = nil
local function pasangResizeHandle(nama, anchor, pos, sx, sy)
  local h = buat("TextButton", {
    Name = "Resize_" .. nama, AnchorPoint = anchor, Position = pos,
    Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1,
    BorderSizePixel = 0, Text = (sx * sy > 0) and "\\" or "/",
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
toast = function(teks, aksen, kanal)
  if kanal == "fitur" then
    if not CFG.TOAST_FITUR then return end
  elseif not CFG.TOAST_TABUNG then
    return
  end
  local msg = tostring(teks or "")
  notifCounter += 1
  local t = buat("Frame", {
    AnchorPoint = Vector2.new(1, 0),
    Size = UDim2.fromOffset(288, 34),
    BackgroundColor3 = Warna.Hitam2,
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
local function buildUI()
  -- UI PREMIUM: TAB SESUAI KATEGORI — satu konten aktif, tidak menumpuk
  local sOrder = 0
  local function nextOrder() sOrder += 1 return sOrder end
  local function buatHeader(parent, text)
    local row = buat("Frame", {
      BackgroundTransparency = 1,
      Size = UDim2.new(1, 0, 0, 22),
      LayoutOrder = nextOrder(),
    }, parent)
    local bar = buat("Frame", {
      AnchorPoint = Vector2.new(0, 0.5),
      Position = UDim2.new(0, 2, 0.5, 0),
      Size = UDim2.fromOffset(3, 14),
      BackgroundColor3 = Warna.Ungu,
      BorderSizePixel = 0,
    }, row)
    buat("UIGradient", {Color = ColorSequence.new(Warna.Ungu2, Warna.Biru), Rotation = 90}, bar)
    buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 14, 0, 0),
      Size = UDim2.new(1, -14, 1, 0),
      FontFace = fnt("bold"),
      TextSize = 12,
      TextColor3 = Warna.Ungu,
      TextXAlignment = Enum.TextXAlignment.Left,
      Text = string.upper(text),
    }, row)
    return row
  end
  local function buatToggleRow(parent, labelText, keyText, featureName)
    local row = buat("Frame", {
      BackgroundColor3 = Warna.AbuItem,
      Size = UDim2.new(1, 0, 0, 34),
      LayoutOrder = nextOrder(),
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, row)
    buat("UIStroke", {Color = Warna.Card2, Thickness = 1, Transparency = 0.25}, row)
    buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 12, 0, 0),
      Size = UDim2.new(1, -118, 1, 0),
      FontFace = fnt("med"),
      TextSize = 13,
      TextColor3 = Warna.TeksGelap,
      TextXAlignment = Enum.TextXAlignment.Left,
      TextTruncate = Enum.TextTruncate.AtEnd,
      Text = labelText,
    }, row)
    if keyText then
      local cw = math.max(26, 14 + #keyText * 7)
      local chip = buat("TextLabel", {
        BackgroundColor3 = Warna.Card2,
        Size = UDim2.new(0, cw, 0, 20),
        Position = UDim2.new(1, -62 - cw, 0.5, -10),
        FontFace = fnt("bold"),
        TextSize = 11,
        TextColor3 = Warna.BiruMuda,
        Text = keyText,
      }, row)
      buat("UICorner", {CornerRadius = UDim.new(0, 7)}, chip)
    end
    local sw = buat("TextButton", {
      BackgroundColor3 = Warna.Hitam,
      Size = UDim2.new(0, 42, 0, 22),
      Position = UDim2.new(1, -52, 0.5, -11),
      Text = "",
      AutoButtonColor = false,
    }, row)
    buat("UICorner", {CornerRadius = UDim.new(0, 11)}, sw)
    buat("UIStroke", {Color = Warna.Ungu, Thickness = 1, Transparency = 0.6}, sw)
    local knob = buat("Frame", {
      BackgroundColor3 = Color3.fromRGB(255, 255, 255),
      Size = UDim2.new(0, 16, 0, 16),
      Position = UDim2.new(0, 3, 0.5, -8),
    }, sw)
    buat("UICorner", {CornerRadius = UDim.new(0, 11)}, knob)
    local api = {}
    function api.set(on)
      tween(sw, TweenInfo.new(0.15), {BackgroundColor3 = on and Warna.Hijau or Warna.Hitam})
      tween(knob, TweenInfo.new(0.15), {
        Position = on and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
      })
    end
    Switches[featureName] = api
    api.set(State[featureName .. "On"])
    sw.MouseButton1Click:Connect(function()
      setFeature(featureName, not State[featureName .. "On"])
    end)
    return row
  end
  local function buatActionRow(parent, text, color, callback)
    local btn = buat("TextButton", {
      BackgroundColor3 = color,
      Size = UDim2.new(1, 0, 0, 32),
      LayoutOrder = nextOrder(),
      FontFace = fnt("bold"),
      TextSize = 13,
      TextColor3 = Warna.Putih,
      Text = text,
      AutoButtonColor = false,
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, btn)
    buat("UIGradient", {
      Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(185, 185, 205)),
      Rotation = 90,
    }, btn)
    efekTombol(btn, 1.02)
    btn.MouseButton1Click:Connect(function()
      ripple(btn, Warna.Putih)
      callback()
    end)
    return btn
  end
  local function buatModeRow(parent, label, modeKey)
    local row = buat("TextButton", {
      BackgroundColor3 = Warna.AbuItem,
      Size = UDim2.new(1, 0, 0, 32),
      Text = "",
      AutoButtonColor = false,
      LayoutOrder = nextOrder(),
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, row)
    buat("UIStroke", {Color = Warna.Card2, Thickness = 1, Transparency = 0.25}, row)
    local dot = buat("Frame", {
      AnchorPoint = Vector2.new(0, 0.5),
      Position = UDim2.new(0, 12, 0.5, 0),
      Size = UDim2.fromOffset(14, 14),
      BackgroundColor3 = Warna.AbuGelap,
      BorderSizePixel = 0,
    }, row)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
    buat("UIStroke", {Color = Warna.Ungu2, Thickness = 1, Transparency = 0.5}, dot)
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
      dot.BackgroundColor3 = active and Warna.Ungu or Warna.AbuGelap
      lb.TextColor3 = active and Warna.Ungu or Warna.AbuTeks
    end
    row.MouseButton1Click:Connect(function()
      ripple(row, Warna.Putih)
      setPipeMode(modeKey)
    end)
    return row
  end
  local function buatSliderRow(parent, labelText, minVal, maxVal, defaultVal, onChange)
    local row = buat("Frame", {
      BackgroundColor3 = Warna.AbuItem,
      Size = UDim2.new(1, 0, 0, 42),
      LayoutOrder = nextOrder(),
    }, parent)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, row)
    buat("UIStroke", {Color = Warna.Card2, Thickness = 1, Transparency = 0.25}, row)
    local label = buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 12, 0, 4),
      Size = UDim2.new(1, -22, 0, 16),
      FontFace = fnt("med"),
      TextSize = 12,
      TextColor3 = Warna.TeksGelap,
      TextXAlignment = Enum.TextXAlignment.Left,
      Text = labelText,
    }, row)
    local track = buat("Frame", {
      BackgroundColor3 = Warna.Card2,
      Size = UDim2.new(1, -24, 0, 6),
      Position = UDim2.new(0, 12, 0, 28),
      BorderSizePixel = 0,
    }, row)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
    local fill = buat("Frame", {
      BackgroundColor3 = Warna.Ungu,
      Size = UDim2.new(0, 0, 1, 0),
      BorderSizePixel = 0,
    }, track)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    buat("UIGradient", {Color = ColorSequence.new(Warna.Ungu2, Warna.Biru)}, fill)
    local knob = buat("TextButton", {
      BackgroundColor3 = Color3.fromRGB(255, 255, 255),
      Size = UDim2.new(0, 15, 0, 15),
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.new(0, 0, 0.5, 0),
      Text = "",
      AutoButtonColor = false,
    }, track)
    buat("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
    buat("UIStroke", {Color = Warna.Ungu, Thickness = 1, Transparency = 0.4}, knob)
    local function apply(v)
      v = math.clamp(v, minVal, maxVal)
      v = math.floor(v * 10 + 0.5) / 10
      v = math.clamp(v, minVal, maxVal)
      local pct = (maxVal == minVal) and 0 or (v - minVal) / (maxVal - minVal)
      fill.Size = UDim2.new(pct, 0, 1, 0)
      knob.Position = UDim2.new(pct, 0, 0.5, 0)
      label.Text = labelText .. ": " .. (string.format("%.1f", v):gsub("%.", ",")) .. "%"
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
      if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1
      or input.UserInputType == Enum.UserInputType.Touch) then
        dragging = false
      end
    end))
    apply(defaultVal)
    return row
  end

  -- ===== BAR TAB (kategori) =====
  local tabDefs = {
    { ikon = "🎮", label = "MOVE" },
    { ikon = "🎭", label = "EMOTE" },
    { ikon = "🔁", label = "SYNC" },
    { ikon = "🧊", label = "TABUNG" },
    { ikon = "☁️", label = "KODE" },
  }
  local tabBar = buat("Frame", {
    Position = UDim2.new(0, 12, 0, 58),
    Size = UDim2.new(1, -24, 0, 30),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
  }, panel)
  buat("UIListLayout", {
    Padding = UDim.new(0, 6),
    FillDirection = Enum.FillDirection.Horizontal,
    SortOrder = Enum.SortOrder.LayoutOrder,
  }, tabBar)
  local kontenHolder = buat("Frame", {
    Position = UDim2.new(0, 0, 0, 92),
    Size = UDim2.new(1, 0, 1, -122),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
  }, panel)
  local tabBtns, kontenTabs = {}, {}
  local setTab
  for i, def in ipairs(tabDefs) do
    local aktif0 = (i == 1)
    local b = buat("TextButton", {
      Size = UDim2.new(1 / #tabDefs, -6, 1, 0),
      BackgroundColor3 = Warna.Ungu,
      BackgroundTransparency = aktif0 and 0 or 1,
      BorderSizePixel = 0,
      FontFace = fnt("bold"),
      Text = def.ikon .. " " .. def.label,
      TextScaled = true,
      AutoButtonColor = false,
      TextColor3 = aktif0 and Warna.Putih or Warna.AbuTeks,
      LayoutOrder = i,
    }, tabBar)
    buat("UITextSizeConstraint", {MaxTextSize = 12}, b)
    buat("UICorner", {CornerRadius = UDim.new(0, 9)}, b)
    buat("UIStroke", {
      Color = aktif0 and Warna.Ungu2 or Warna.Card2,
      Thickness = 1, Transparency = aktif0 and 0.15 or 0.2,
    }, b)
    local grad = buat("UIGradient", {
      Color = ColorSequence.new(Warna.Ungu, Warna.Biru),
      Rotation = 25,
    }, b)
    if not aktif0 then grad.Enabled = false end
    table.insert(tabBtns, b)
    local page = buat("Frame", {
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      Size = UDim2.new(1, 0, 1, 0),
      Visible = aktif0,
    }, kontenHolder)
    local scroll = buat("ScrollingFrame", {
      Position = UDim2.new(0, 12, 0, 4),
      Size = UDim2.new(1, -24, 1, -8),
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      ScrollBarThickness = 3,
      ScrollBarImageColor3 = Warna.Ungu,
      ScrollingDirection = Enum.ScrollingDirection.Y,
      CanvasSize = UDim2.new(0, 0, 0, 0),
      AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, page)
    buat("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)
    table.insert(kontenTabs, {page = page, scroll = scroll})
  end
  setTab = function(n)
    for i, b in ipairs(tabBtns) do
      local aktif = (i == n)
      tween(b, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {BackgroundTransparency = aktif and 0 or 1})
      b.TextColor3 = aktif and Warna.Putih or Warna.AbuTeks
      local st = b:FindFirstChildOfClass("UIStroke")
      if st then
        st.Color = aktif and Warna.Ungu2 or Warna.Card2
        tween(st, TweenInfo.new(0.18), {Transparency = aktif and 0.15 or 0.2})
      end
      local grads = b:FindFirstChildOfClass("UIGradient")
      if grads then grads.Enabled = aktif end
    end
    for i, k in ipairs(kontenTabs) do
      k.page.Visible = (i == n)
    end
    bunyi(CFG.SND_PING, 0.2, 1.0 + 0.08 * n)
  end
  for i, b in ipairs(tabBtns) do
    local idx = i
    b.MouseButton1Click:Connect(function()
      ripple(b, Warna.Putih)
      setTab(idx)
    end)
  end
  local function scrollOf(n) return kontenTabs[n].scroll end

  -- ===== TAB 4: TABUNG =====
  do
    local scroll = scrollOf(4)
    buatHeader(scroll, "Tabung & Studio")
    buatToggleRow(scroll, "Tabung Fleksibel (Studio)", "Ctrl+Klik", "Tube")
    buatToggleRow(scroll, "Hide Tabung (Invis — tetap fungsional)", nil, "HideTube")
    local duo = buat("Frame", {
      BackgroundColor3 = Warna.AbuItem,
      Size = UDim2.new(1, 0, 0, 32),
      LayoutOrder = nextOrder(),
    }, scroll)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, duo)
    buat("UIStroke", {Color = Warna.Card2, Thickness = 1, Transparency = 0.25}, duo)
    countLabel = buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 12, 0, 0),
      Size = UDim2.new(1, -132, 1, 0),
      FontFace = fnt("med"),
      TextSize = 12,
      TextColor3 = Warna.TeksGelap,
      TextXAlignment = Enum.TextXAlignment.Left,
      TextTruncate = Enum.TextTruncate.AtEnd,
      Text = "0 tabung aktif",
    }, duo)
    local refreshBtn = buat("TextButton", {
      BackgroundColor3 = Warna.Biru,
      Size = UDim2.fromOffset(112, 22),
      Position = UDim2.new(1, -122, 0.5, -11),
      FontFace = fnt("bold"),
      TextSize = 11,
      TextColor3 = Warna.Putih,
      Text = "Refresh Jarak",
      AutoButtonColor = false,
    }, duo)
    buat("UICorner", {CornerRadius = UDim.new(0, 7)}, refreshBtn)
    efekTombol(refreshBtn, 1.03)
    refreshBtn.MouseButton1Click:Connect(function()
      ripple(refreshBtn, Warna.Putih)
      State.SortByDist = true
      if refreshList then refreshList(true) end
      toast("Daftar diurutkan dari jarak terdekat", Warna.Biru)
    end)
    buatToggleRow(scroll, "Teleport ke Tabung", "TP", "Teleport")
    listHolder = buat("Frame", {
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      Size = UDim2.new(1, 0, 0, 0),
      AutomaticSize = Enum.AutomaticSize.Y,
      LayoutOrder = nextOrder(),
    }, scroll)
    buat("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, listHolder)
    buatActionRow(scroll, "Hapus Semua Tabung", Warna.Merah, function() deleteAllTubes() end)
    buatHeader(scroll, "Mode Warna")
    buatModeRow(scroll, "Neon Lembut", "neon")
    buatModeRow(scroll, "Transparan (Es)", "transparan")
  end

  -- ===== TAB 2: EMOTE =====
  do
    local scroll = scrollOf(2)
    buatHeader(scroll, "Emote")
    local emoteSearchRow = buat("Frame", {
      BackgroundColor3 = Warna.AbuItem,
      Size = UDim2.new(1, 0, 0, 36),
      LayoutOrder = nextOrder(),
    }, scroll)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, emoteSearchRow)
    buat("UIStroke", {Color = Warna.Card2, Thickness = 1, Transparency = 0.25}, emoteSearchRow)
    buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 10, 0, 0),
      Size = UDim2.new(0, 20, 1, 0),
      FontFace = fnt("reg"),
      TextSize = 13,
      TextColor3 = Warna.AbuTeks,
      Text = "🔍",
    }, emoteSearchRow)
    emoteSearch = buat("TextBox", {
      BackgroundTransparency = 1,
      Size = UDim2.new(1, -40, 0, 24),
      Position = UDim2.new(0, 34, 0.5, -12),
      FontFace = fnt("med"),
      TextSize = 12,
      TextColor3 = Warna.TeksGelap,
      PlaceholderText = "Cari emote (nama / nomor)...",
      PlaceholderColor3 = Warna.AbuGelap,
      Text = "",
      ClearTextOnFocus = false,
      TextXAlignment = Enum.TextXAlignment.Left,
      ClipsDescendants = true,
    }, emoteSearchRow)
    buatActionRow(scroll, "STOP EMOTE", Warna.Merah, function()
      stopAbsoluteEmote("manual")
    end)
    emoteLoopBtn = buat("TextButton", {
      BackgroundColor3 = Warna.Hijau,
      Size = UDim2.new(1, 0, 0, 32),
      LayoutOrder = nextOrder(),
      FontFace = fnt("bold"),
      TextSize = 12,
      TextColor3 = Warna.Putih,
      Text = "AUTO LOOP · ON",
      AutoButtonColor = false,
    }, scroll)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, emoteLoopBtn)
    buat("UIGradient", {
      Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(185, 185, 205)),
      Rotation = 90,
    }, emoteLoopBtn)
    efekTombol(emoteLoopBtn, 1.02)
    emoteStatus = buat("TextLabel", {
      BackgroundTransparency = 1,
      Size = UDim2.new(1, 0, 0, 26),
      FontFace = fnt("med"),
      Text = "Pilih emote untuk mulai",
      TextColor3 = Warna.Ungu,
      TextSize = 11,
      TextWrapped = true,
      TextXAlignment = Enum.TextXAlignment.Left,
      LayoutOrder = nextOrder(),
    }, scroll)
    buatHeader(scroll, "Daftar Emote")
    emoteList = buat("ScrollingFrame", {
      Size = UDim2.new(1, 0, 0, 10 + #EMOTE_TERPILIH * 31),
      BackgroundColor3 = Warna.AbuItem,
      BorderSizePixel = 0,
      ScrollBarThickness = 3,
      ScrollBarImageColor3 = Warna.Ungu,
      ScrollingDirection = Enum.ScrollingDirection.Y,
      CanvasSize = UDim2.new(0, 0, 0, 0),
      AutomaticCanvasSize = Enum.AutomaticSize.Y,
      LayoutOrder = nextOrder(),
    }, scroll)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, emoteList)
    buat("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, emoteList)
    buat("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5),
      PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}, emoteList)
  end

  -- ===== TAB 5: KODE PENYIMPANAN =====
  do
    local scroll = scrollOf(5)
    buatHeader(scroll, "Kode Penyimpanan Tabung")
    local codeRow = buat("Frame", {
      BackgroundColor3 = Warna.AbuItem,
      Size = UDim2.new(1, 0, 0, 36),
      LayoutOrder = nextOrder(),
    }, scroll)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, codeRow)
    buat("UIStroke", {Color = Warna.Card2, Thickness = 1, Transparency = 0.25}, codeRow)
    buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 10, 0, 0),
      Size = UDim2.new(0, 20, 1, 0),
      FontFace = fnt("reg"),
      TextSize = 13,
      TextColor3 = Warna.AbuTeks,
      Text = "🔑",
    }, codeRow)
    codeBox = buat("TextBox", {
      BackgroundColor3 = Warna.Hitam2,
      Size = UDim2.new(1, -42, 0, 24),
      Position = UDim2.new(0, 34, 0.5, -12),
      FontFace = fnt("reg"),
      TextSize = 13,
      TextColor3 = Warna.TeksGelap,
      PlaceholderText = "kode: es-ab12-cd34 / jb-123... / URL",
      PlaceholderColor3 = Warna.AbuGelap,
      Text = tostring(State.Kode or ""),
      ClearTextOnFocus = false,
      TextXAlignment = Enum.TextXAlignment.Left,
      ClipsDescendants = true,
    }, codeRow)
    buat("UICorner", {CornerRadius = UDim.new(0, 7)}, codeBox)
    buatActionRow(scroll, "Simpan Cloud + Salin Kode", Warna.Ungu, function() saveCloud() end)
    buatActionRow(scroll, "Salin Kode", Warna.Biru, function() copyCodeNow(false) end)
    buatActionRow(scroll, "Impor Tabung dari Kode", Warna.Hijau2, function() importCloud() end)
    buatHeader(scroll, "Server")
    buatActionRow(scroll, "Rejoin Server", Warna.Biru, function()
      if rejoin then rejoin() end
    end)
    buatActionRow(scroll, "Hapus Script", Warna.Merah, function() unloadScript() end)
  end

  -- ===== TAB 3: SYNC EMOTE — MEKANIK CAMERA (DARI ORANG & KE ORANG) =====
  do
    local scroll = scrollOf(3)
    buatHeader(scroll, "Sync Dari Orang — Emote Dia → Aku")
    syncStatus = buat("TextLabel", {
      BackgroundTransparency = 1,
      Size = UDim2.new(1, 0, 0, 26),
      FontFace = fnt("med"),
      Text = "Pilih target di daftar, lalu SYNC — cuma 1 emote yang dicopy",
      TextColor3 = Warna.Ungu,
      TextSize = 11,
      TextWrapped = true,
      TextXAlignment = Enum.TextXAlignment.Left,
      LayoutOrder = nextOrder(),
    }, scroll)
    syncDariList = buat("ScrollingFrame", {
      Size = UDim2.new(1, 0, 0, 118),
      BackgroundColor3 = Warna.AbuItem,
      BorderSizePixel = 0,
      ScrollBarThickness = 3,
      ScrollBarImageColor3 = Warna.Ungu,
      ScrollingDirection = Enum.ScrollingDirection.Y,
      CanvasSize = UDim2.new(0, 0, 0, 0),
      AutomaticCanvasSize = Enum.AutomaticSize.Y,
      LayoutOrder = nextOrder(),
    }, scroll)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, syncDariList)
    buat("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, syncDariList)
    buat("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5),
      PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}, syncDariList)
    buatActionRow(scroll, "SYNC EMOTE SEKARANG (1 EMOTE → AKU)", Warna.Hijau2, function()
      if syncDariOrang then syncDariOrang() end
    end)
    buatActionRow(scroll, "REFRESH DAFTAR PEMAIN", Warna.Biru, function()
      if syncRefreshDariList then syncRefreshDariList() end
      if syncRefreshKeList then syncRefreshKeList() end
    end)
    buatHeader(scroll, "Sync Ke Orang — Emote Aku → Mereka (Multi-Select)")
    syncKeList = buat("ScrollingFrame", {
      Size = UDim2.new(1, 0, 0, 118),
      BackgroundColor3 = Warna.AbuItem,
      BorderSizePixel = 0,
      ScrollBarThickness = 3,
      ScrollBarImageColor3 = Warna.Ungu,
      ScrollingDirection = Enum.ScrollingDirection.Y,
      CanvasSize = UDim2.new(0, 0, 0, 0),
      AutomaticCanvasSize = Enum.AutomaticSize.Y,
      LayoutOrder = nextOrder(),
    }, scroll)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, syncKeList)
    buat("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, syncKeList)
    buat("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5),
      PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}, syncKeList)
    syncKeBtn = buat("TextButton", {
      BackgroundColor3 = Warna.AbuGelap,
      Size = UDim2.new(1, 0, 0, 32),
      LayoutOrder = nextOrder(),
      FontFace = fnt("bold"),
      TextSize = 12,
      TextColor3 = Warna.Putih,
      Text = "SYNC KE MEREKA · 0 DIPILIH",
      AutoButtonColor = false,
    }, scroll)
    buat("UICorner", {CornerRadius = UDim.new(0, 10)}, syncKeBtn)
    efekTombol(syncKeBtn, 1.02)
    syncKeBtn.MouseButton1Click:Connect(function()
      ripple(syncKeBtn, Warna.Putih)
      if syncKeToggle then syncKeToggle() end
    end)
    buat("TextLabel", {
      BackgroundTransparency = 1,
      Size = UDim2.new(1, 0, 0, 52),
      FontFace = fnt("med"),
      Text = "Klik nama di daftar untuk pilih/lepas (bisa banyak). Selama ON: emote yang sedang kamu putar di-copy ke animator mereka — 100% visual client, hanya terlihat di layarmu. Bergerak / respawn / STOP = replay dibersihkan otomatis.",
      TextColor3 = Warna.AbuTeks,
      TextSize = 11,
      TextWrapped = true,
      TextXAlignment = Enum.TextXAlignment.Left,
      LayoutOrder = nextOrder(),
    }, scroll)
  end

  -- ===== TAB 1: MOVE + VISUAL =====
  do
    local scroll = scrollOf(1)
    buatHeader(scroll, "Move + Visual")
    buatToggleRow(scroll, "Shiftlock Tengah", "Shift", "Tengah")
    buatToggleRow(scroll, "Moonwalk", "F", "Moon")
    buatToggleRow(scroll, "Auto Bunny Hop (Lurus Map)", "L", "Bhop")
    buatToggleRow(scroll, "Slow Motion (Gerak Pelan 7-10)", nil, "Slow")
    buatToggleRow(scroll, "Hide Player + Kendaraan", "R", "Hide")
    buatToggleRow(scroll, "Hide Cahaya Item", nil, "ItemLight")
    buatToggleRow(scroll, "Cahaya Auto (siang/malam)", "T", "Light")
    buatToggleRow(scroll, "Tangga/Tali/Papan/Batu", "X", "Tangga")
    buatHeader(scroll, "Ukuran Part")
    buatSliderRow(scroll, "Tangga & Tali", 0.5, 5, 3, function(pct)
      setFeature("TanggaThick", pct)
      setFeature("TaliThick", pct * 50 / 3)
    end)
  end
end
buildUI()

-- [16b] EMOTE CUSTOM — 34 emote (16 lama + 18 baru dari katalog CAMERA)
--  • Halaman EMOTE: daftar 34 emote · pencarian (nama / nomor) ·
--    AUTO LOOP · STOP EMOTE.
--  • Emote katalog UGC (AssetTypeId 61) otomatis diputar via ekstraksi
--    animation asli ATAU jalur resmi SetEmotes + Humanoid:PlayEmote.
--  • CHAT: /e 9..34 emote custom; /e 1..8 tetap bawaan Roblox (animasinya
--    ditangkap singkat supaya bisa diulang H); /e stop, /e loop,
--    /e last (atau /e ulang), /e list, /e <nama atau id>.
--  • H = putar ulang emote terakhir APA PUN sumbernya (daftar sendiri,
--    chat /e, bawaan 1-8, atau hasil sync) · auto-stop saat gerak/respawn.
-- [SYNC] tab SYNC — mekanik CAMERA: SYNC DARI ORANG (1 emote target → aku,
--  sekali sync, loop lokal sampai stop) & SYNC KE ORANG (multi-select,
--  emote aku → mereka, 100% visual client), H tetap mengulang hasil sync.
emoteStatusSet = function(s)
  if emoteStatus and emoteStatus.Parent then emoteStatus.Text = s end
end
stopAbsoluteEmote = function(reason)
  local tr, an, publik = EMOTE_TRACK, EMOTE_ANIMATION, EMOTE_TRACK_PUBLIK
  EMOTE_TRACK, EMOTE_ANIMATION, EMOTE_STARTING_UNTIL, EMOTE_TRACK_PUBLIK = nil, nil, 0, false
  if tr then pcall(function() tr:Stop(0.12) end) end
  if tr and not publik then pcall(function() tr:Destroy() end) end
  if an then pcall(function() an:Destroy() end) end
  if reason then emoteStatusSet("Emote dihentikan: " .. tostring(reason)) end
end
local function emoteBergerak(h)
  if not h then return true end
  local st = h:GetState()
  if h.MoveDirection.Magnitude > 0.05 or st == Enum.HumanoidStateType.Jumping
    or st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.FallingDown
    or st == Enum.HumanoidStateType.Climbing or st == Enum.HumanoidStateType.Swimming then return true end
  local root = h.Parent and h.Parent:FindFirstChild("HumanoidRootPart")
  if root then local v = root.AssemblyLinearVelocity; return (v.X * v.X + v.Z * v.Z) > 2.25 end
  return false
end
-- [EMOTE KATALOG] Emote UGC di katalog Roblox (AssetTypeId 61, contoh:
-- "Sukuna Aura Farming" dari VeD_DeV's UGC) BUKAN asset Animation (24),
-- jadi Animator:LoadAnimation GAGAL kalau dipakai langsung. Solusi 2 lapis:
--  1) ekstrak Animation asli yang ada DI DALAM asset emote (kalau executor
--     mendukung GetObjects), lalu putar seperti emote biasa, atau
--  2) jalur resmi Roblox: HumanoidDescription:SetEmotes({nama = {id}})
--     + Humanoid:PlayEmote(nama) — cara bawaan Roblox memutar emote katalog.
local function cekTipeEmote(id)
  if EMOTE_TIP_CACHE[id] ~= nil then return EMOTE_TIP_CACHE[id] end
  local t = nil
  local url = "https://economy.roblox.com/v2/assets/" .. tostring(id) .. "/details"
  local ok, res = pcall(function() return game:HttpGet(url, true) end)
  if not ok and type(HttpGet) == "function" then
    ok, res = pcall(function() return HttpGet(url, true) end)
  end
  if ok and type(res) == "string" then
    local m = string.match(res, '"AssetTypeId"%s*:%s*(%d+)')
    if m then t = tonumber(m) end
  end
  EMOTE_TIP_CACHE[id] = t
  return t
end
local function emoteIdDalam(id)
  if EMOTE_ID_DALAM[id] ~= nil then
    return EMOTE_ID_DALAM[id] or nil
  end
  local hasil = nil
  pcall(function() hasil = game:GetObjects("rbxassetid://" .. tostring(id)) end)
  if (type(hasil) ~= "table" or #hasil == 0)
    and type(GetObjects) == "function" then
    pcall(function() hasil = GetObjects("rbxassetid://" .. tostring(id)) end)
  end
  local ketemu = nil
  if type(hasil) == "table" then
    for _, o in ipairs(hasil) do
      if o:IsA("Animation") and o.AnimationId and o.AnimationId ~= "" then
        ketemu = o.AnimationId
        break
      end
    end
    if not ketemu then
      for _, o in ipairs(hasil) do
        local a = o:FindFirstChildWhichIsA("Animation", true)
        if a and a.AnimationId and a.AnimationId ~= "" then
          ketemu = a.AnimationId
          break
        end
      end
    end
  end
  local num = ketemu and tonumber(string.match(ketemu, "%d+")) or nil
  if num and num ~= id then
    EMOTE_ID_DALAM[id] = num
    return num
  end
  EMOTE_ID_DALAM[id] = false -- sudah dicoba: tidak ada / sama saja
  return nil
end
local function playEmoteKatalog(nama, id, slot)
  local h = getHum()
  if not id or not h or h.Health <= 0 then emoteStatusSet("Emote/karakter tidak siap") return false end
  if emoteBergerak(h) then emoteStatusSet("Berhenti bergerak dulu") return false end
  stopAbsoluteEmote("ganti emote")
  local animator = h:FindFirstChildOfClass("Animator") or Instance.new("Animator")
  if not animator.Parent then animator.Parent = h end
  local desc = h:FindFirstChildOfClass("HumanoidDescription")
  if not desc then
    local okDesc, descBaru = pcall(function()
      local d = Instance.new("HumanoidDescription")
      h.HumanoidDescription = d
      return d
    end)
    if okDesc then desc = descBaru end
  end
  if not desc then emoteStatusSet("HumanoidDescription tidak tersedia") return false end
  -- simpan daftar emote pemain dulu supaya emote menu/wheel tidak berubah
  local emotesLama, equippedLama = nil, nil
  pcall(function()
    local l = desc:GetEmotes()
    if type(l) == "table" then emotesLama = l end
  end)
  pcall(function()
    local l = desc:GetEquippedEmotes()
    if type(l) == "table" then equippedLama = l end
  end)
  local gabungan = {}
  if emotesLama then
    for k, v in pairs(emotesLama) do gabungan[k] = v end
  end
  gabungan["IcePipeEmote"] = { id }
  local okSet = pcall(function() desc:SetEmotes(gabungan) end)
  if not okSet then emoteStatusSet("Gagal daftar emote katalog (SetEmotes)") return false end
  pcall(function()
    if equippedLama then desc:SetEquippedEmotes(equippedLama) end
  end)
  -- tangkap track yang diputar sistem emote lewat animator
  local captured, conn = nil, nil
  conn = catat(animator.AnimationPlayed:Connect(function(track)
    if not captured then captured = track end
  end))
  local okPlay = pcall(function() return h:PlayEmote("IcePipeEmote") end)
  local t0 = os.clock()
  while not captured and os.clock() - t0 < 2.5 do task.wait(0.05) end
  pcall(function() if conn then conn:Disconnect() end end)
  if not okPlay or not captured then
    emoteStatusSet("Gagal: emote katalog tidak bisa diputar (coba lagi / perlu dimiliki dulu)")
    return false
  end
  EMOTE_TRACK, EMOTE_ANIMATION, EMOTE_STARTING_UNTIL = captured, nil, os.clock() + 1.5
  EMOTE_TRACK_PUBLIK = true
  if not EMOTE_LOOP then pcall(function() captured.Looped = false end) end
  lastEmoteAbsolute = slot
  lastEmoteData = { nama = nama, id = id }
  emoteStatusSet("🎭 Memutar: " .. (slot and (slot .. ". ") or "") .. nama .. (EMOTE_LOOP and " · loop" or ""))
  return true
end
local function playAbsoluteEmote(nama, id, slot)
  local h = getHum()
  if not id or not h or h.Health <= 0 then emoteStatusSet("Emote/karakter tidak siap") return false end
  if emoteBergerak(h) then emoteStatusSet("Berhenti bergerak dulu") return false end
  local tipe = cekTipeEmote(id)
  local idPakai = id
  if tipe == nil or tipe == 61 then
    local idDalam = emoteIdDalam(id)
    if idDalam then
      idPakai = idDalam
      tipe = cekTipeEmote(idPakai)
    end
  end
  if tipe == 61 or (tipe ~= nil and tipe ~= 24) then
    return playEmoteKatalog(nama, id, slot)
  end
  stopAbsoluteEmote("ganti emote")
  local an = Instance.new("Animation")
  an.Name = "CAHAYA_EMOTE_" .. tostring(idPakai)
  an.AnimationId = "rbxassetid://" .. tostring(idPakai)
  local animator = h:FindFirstChildOfClass("Animator") or Instance.new("Animator")
  if not animator.Parent then animator.Parent = h end
  local ok, tr = pcall(function() return animator:LoadAnimation(an) end)
  if not ok or not tr then
    an:Destroy()
    if tipe == nil then return playEmoteKatalog(nama, id, slot) end
    emoteStatusSet("Gagal dimuat: asset/izin/rig") return false
  end
  EMOTE_TRACK, EMOTE_ANIMATION, EMOTE_STARTING_UNTIL = tr, an, os.clock() + 1.5
  EMOTE_TRACK_PUBLIK = false
  local okPlay = pcall(function()
    tr.Priority = Enum.AnimationPriority.Action4
    tr.Looped = EMOTE_LOOP
    tr:Play(0.12, 1, 1)
  end)
  if not okPlay then stopAbsoluteEmote("gagal diputar") return false end
  lastEmoteAbsolute = slot
  lastEmoteData = { nama = nama, id = idPakai }
  emoteStatusSet("🎭 Memutar: " .. (slot and (slot .. ". ") or "") .. nama .. (EMOTE_LOOP and " · loop" or ""))
  if tipe == nil then
    -- tipe asset tidak ketahuan (cek online gagal): kalau track tidak jalan,
    -- coba jalur sistem emote katalog
    task.spawn(function()
      task.wait(1.2)
      if State.Removed or EMOTE_TRACK ~= tr then return end
      local len = 0
      pcall(function() len = tr.Length end)
      if len > 0 then return end -- animation asli jalan, tidak perlu fallback
      playEmoteKatalog(nama, id, slot)
    end)
  end
  return true
end
playEmoteSlot = function(slot)
  local i = tonumber(slot) and (tonumber(slot) - 8) or nil
  local e = i and EMOTE_TERPILIH[i]
  if not e then return false end
  return playAbsoluteEmote(e.nama, e.id, tonumber(slot))
end
setEmoteLoop = function(v)
  EMOTE_LOOP = v and true or false
  if emoteLoopBtn and emoteLoopBtn.Parent then
    emoteLoopBtn.Text = EMOTE_LOOP and "AUTO LOOP · ON" or "AUTO LOOP · OFF"
    emoteLoopBtn.BackgroundColor3 = EMOTE_LOOP and Warna.Hijau or Warna.AbuGelap
  end
  if EMOTE_TRACK then pcall(function() EMOTE_TRACK.Looped = EMOTE_LOOP end) end
end
refreshEmoteList = function()
  if not emoteList or not emoteList.Parent then return end
  local q = string.lower(tostring(emoteSearch and emoteSearch.Text or ""))
  for _, ch in ipairs(emoteList:GetChildren()) do
    if ch:IsA("TextButton") then ch:Destroy() end
  end
  local nomor = 0
  for i, e in ipairs(EMOTE_TERPILIH) do
    local teksCari = string.lower(e.nama) .. " " .. tostring(i + 8)
      .. " " .. string.lower(tostring(e.cat or ""))
    if q == "" or string.find(teksCari, q, 1, true) then
      nomor = nomor + 1
      local row = buat("TextButton", {
        Size = UDim2.new(1, -4, 0, 28),
        BackgroundColor3 = Warna.AbuItem,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        FontFace = fnt("med"),
        Text = "▶ " .. (i + 8) .. ".  " .. e.nama
          .. (e.cat and ("  [" .. e.cat .. "]") or ""),
        TextColor3 = Warna.TeksGelap,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        AutoButtonColor = false,
        LayoutOrder = nomor,
      }, emoteList)
      buat("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
      buat("UIPadding", {PaddingLeft = UDim.new(0, 7)}, row)
      efekTombol(row, 1.02)
      row.MouseButton1Click:Connect(function()
        ripple(row, Warna.Putih)
        playEmoteSlot(i + 8)
      end)
    end
  end
end
refreshEmoteList()
setEmoteLoop(true)
if emoteSearch and emoteSearch.Parent then
  emoteSearch:GetPropertyChangedSignal("Text"):Connect(function() refreshEmoteList() end)
end
if emoteLoopBtn and emoteLoopBtn.Parent then
  emoteLoopBtn.MouseButton1Click:Connect(function()
    ripple(emoteLoopBtn, Warna.Putih)
    setEmoteLoop(not EMOTE_LOOP)
  end)
end
catat(RunService.Heartbeat:Connect(function()
  local tr = EMOTE_TRACK
  if not tr then return end
  local h = getHum()
  if not h or h.Health <= 0 then stopAbsoluteEmote("karakter hilang") return end
  if emoteBergerak(h) then stopAbsoluteEmote("karakter bergerak") return end
  local ok, playing = pcall(function() return tr.IsPlaying end)
  if (not ok or not playing) and os.clock() >= EMOTE_STARTING_UNTIL then
    stopAbsoluteEmote("selesai")
  end
end))
catat(LocalPlayer.CharacterAdded:Connect(function() stopAbsoluteEmote("respawn") end))

-- CHAT SERVER: tidak diubah sama sekali (tanpa recolor / filter / markup)
-- supaya tampilan chat tetap normal persis seperti bawaan Roblox.

-- (blok aksesoris lama sudah dihapus)

-- ANIMASI INTI BAWAAN Roblox (R6 + R15) — dikecualikan dari deteksi emote
local ANIMASI_BAWAAN = {
  [125750702] = true, [180426354] = true, [180435571] = true, [180435792] = true,
  [180436148] = true, [180436334] = true, [178130996] = true, [182393478] = true,
  [507766666] = true, [507766951] = true, [507766388] = true, [507767714] = true,
  [507765000] = true, [507769652] = true, [507765644] = true, [507764529] = true,
  [507764045] = true, [2506281703] = true,
}

-- CHAT COMMAND — /e 1..8 bawaan Roblox (animasinya ditangkap agar bisa
--  diulang tombol H) · /e 9..34 custom (34 emote) · /e stop · /e loop ·
--  /e last (atau /e ulang) · /e list · /e <nama atau id>
local function handleEmoteChat(msg)
  local body = string.match(string.lower(msg), "^/e%s+(.+)%s*$")
  if not body then return end
  local nomor = string.match(body, "^(%d+)$")
  if nomor then
    local n = tonumber(nomor)
    if n and n >= 1 and n <= 8 then
      -- Emote bawaan tetap diputar sistem Roblox. Animasi yang baru diputar
      -- ditangkap singkat supaya tombol H bisa mengulangnya juga.
      EMOTE_BAWAAN_CAPTURE_UNTIL = os.clock() + 2
      local kode = n
      task.spawn(function()
        local h = getHum()
        local an = h and h:FindFirstChildOfClass("Animator")
        if not an then return end
        local conn
        conn = an.AnimationPlayed:Connect(function(track)
          local aid = (track and track.Animation and track.Animation.AnimationId) or ""
          local num = tonumber(string.match(aid, "%d+") or "")
          if num and not ANIMASI_BAWAAN[num] then
            pcall(function() conn:Disconnect() end)
            if os.clock() <= EMOTE_BAWAAN_CAPTURE_UNTIL then
              lastEmoteData = { nama = "Bawaan /e " .. tostring(kode), id = num }
              lastEmoteAbsolute = nil
              emoteStatusSet("H siap mengulang emote bawaan /e " .. tostring(kode))
            end
          end
        end)
        task.delay(2.4, function()
          pcall(function() if conn then conn:Disconnect() end end)
        end)
      end)
      return
    end
    if n and n >= 9 and n <= 8 + #EMOTE_TERPILIH then
      local e = EMOTE_TERPILIH[n - 8]
      if e then
        playEmoteSlot(n)
        emoteStatusSet("🎭 Emote ada kok: " .. n .. ". " .. e.nama)
      end
    end
    return
  end
  if body == "stop" then stopAbsoluteEmote("chat /e stop") return end
  if body == "loop" then
    setEmoteLoop(not EMOTE_LOOP)
    emoteStatusSet("Auto loop: " .. (EMOTE_LOOP and "ON" or "OFF"))
    return
  end
  if body == "last" or body == "ulang" then
    if lastEmoteData then playAbsoluteEmote(lastEmoteData.nama, lastEmoteData.id, lastEmoteAbsolute)
    else emoteStatusSet("Belum ada emote terakhir") end
    return
  end
  if body == "list" then
    for i, e in ipairs(EMOTE_TERPILIH) do
      print(TAG .. " /e " .. (i + 8) .. " = " .. e.nama .. " [" .. e.id .. "]")
    end
    emoteStatusSet(#EMOTE_TERPILIH .. " emote — daftar lengkap di console (F9)")
    return
  end
  local i = EMOTE_INDEKS[body]
  if i then
    emoteStatusSet("/e " .. body .. " = " .. (i + 8) .. ". " .. EMOTE_TERPILIH[i].nama)
    playEmoteSlot(i + 8)
    return
  end
  emoteStatusSet("Perintah tidak dikenal: /e " .. body .. " — contoh: /e 9, /e stop, /e loop, /e last, /e list")
end
catat(LocalPlayer.Chatted:Connect(handleEmoteChat))

-- ═══════════════ [SYNC EMOTE — mekanik porting dari CAMERA] ═══════════════
--  • SYNC DARI ORANG: pilih 1 target di daftar → tekan SYNC EMOTE SEKARANG.
--    Emote/animasi aksi yang sedang diputar target di-copy ke aku SEKALI
--    (1 emote / 1 gerakan saja, posisi waktu ikut disamakan). Loop lokal
--    sampai STOP/gerak. Target ganti emote → tekan SYNC lagi. Hasil sync
--    otomatis jadi "emote terakhir" → tombol H bisa mengulangnya.
--  • SYNC KE ORANG: pilih beberapa pemain → tekan SYNC KE MEREKA. Selama ON,
--    emote yang sedang AKU putar di-copy ke animator mereka (100% visual
--    client, hanya terlihat di layarku). Ganti emote → semua ikut berganti.
--    Aku bergerak / respawn / keluar server → replay otomatis dibersihkan.
local function normalizeAnimationAssetId(value)
  local text = tostring(value or "")
  return text:match("[?&]id=(%d+)")
    or text:match("rbxassetid://(%d+)")
    or text:match("(%d+)$")
end

local function findEmotePemain(plr)
  local char = plr and plr.Character
  local hum = char and char:FindFirstChildOfClass("Humanoid")
  if not hum or hum.Health <= 0 then return nil end
  local animator = hum:FindFirstChildOfClass("Animator")
  if not animator then return nil end
  local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
  if not ok or type(tracks) ~= "table" then return nil end
  local best, bestScore = nil, -math.huge
  for _, tr in ipairs(tracks) do
    local okP, playing = pcall(function() return tr.IsPlaying end)
    if okP and playing then
      local okA, anim = pcall(function() return tr.Animation end)
      if okA and anim then
        local id = normalizeAnimationAssetId(anim.AnimationId)
        local num = id and tonumber(id) or nil
        if num and not ANIMASI_BAWAAN[num] then
          local prio, weight = 0, 0
          pcall(function() prio = tr.Priority.Value end)
          pcall(function() weight = tr.WeightCurrent end)
          local marked = false
          pcall(function()
            marked = string.sub(tostring(anim.Name or ""), 1, 13) == "CAHAYA_EMOTE_"
          end)
          if marked or prio >= Enum.AnimationPriority.Action.Value then
            local score = prio * 100 + weight
            if marked then score = score + 100000 end
            if score > bestScore then
              local pos, spd = 0, 1
              pcall(function() pos = tr.TimePosition end)
              pcall(function() spd = tr.Speed end)
              bestScore = score
              local slot = EMOTE_INDEKS[tostring(num)]
              best = {
                id = num,
                nama = (slot and EMOTE_TERPILIH[slot].nama) or ("Animasi #" .. tostring(num)),
                timePosition = pos,
                speed = spd,
              }
            end
          end
        end
      end
    end
  end
  return best
end

syncDariOrang = function()
  if State.Removed then return end
  if not SYNC_TARGET_PLR or SYNC_TARGET_PLR.Parent ~= Players then
    if syncStatus and syncStatus.Parent then
      syncStatus.Text = "Pilih target dulu — klik nama pemain di daftar atas"
    end
    toast("Pilih target sync dulu di daftar", Warna.Kuning)
    return
  end
  local target = SYNC_TARGET_PLR
  local cap = findEmotePemain(target)
  if not cap then
    if syncStatus and syncStatus.Parent then
      syncStatus.Text = "@" .. tostring(target.Name)
        .. " tidak sedang memutar emote — sync lagi saat dia mulai emote"
    end
    toast("Tidak ada emote aktif dari @" .. tostring(target.Name), Warna.Kuning)
    return
  end
  local ok = playAbsoluteEmote(cap.nama, cap.id, nil)
  if ok then
    -- samakan posisi waktu seperti mekanik SYNC CAMERA (posisi tengah animasi)
    task.defer(function()
      local tr = EMOTE_TRACK
      if tr and (cap.timePosition or 0) > 0 then
        pcall(function()
          local len = tonumber(tr.Length) or 0
          if len > 0 then tr.TimePosition = cap.timePosition % len end
        end)
      end
    end)
    if syncStatus and syncStatus.Parent then
      syncStatus.Text = "SYNC 1 emote: " .. cap.nama .. " ← @" .. tostring(target.Name)
        .. " · H = ulang"
    end
    toast("Sync \"" .. cap.nama .. "\" dari @" .. tostring(target.Name)
      .. " — H untuk ulang", Warna.Hijau)
  end
end

local function syncKeGetMyEmote()
  local h = getHum()
  if not h or h.Health <= 0 then return nil end
  local animator = h:FindFirstChildOfClass("Animator")
  if not animator then return nil end
  local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
  if not ok or type(tracks) ~= "table" then return nil end
  local best, bestScore = nil, -math.huge
  for _, tr in ipairs(tracks) do
    local okP, playing = pcall(function() return tr.IsPlaying end)
    if okP and playing then
      local okA, anim = pcall(function() return tr.Animation end)
      if okA and anim then
        local id = normalizeAnimationAssetId(anim.AnimationId)
        local num = id and tonumber(id) or nil
        if num then
          local prio, weight = 0, 0
          pcall(function() prio = tr.Priority.Value end)
          pcall(function() weight = tr.WeightCurrent end)
          local aktif = (tr == EMOTE_TRACK)
          local marked = false
          pcall(function()
            marked = string.sub(tostring(anim.Name or ""), 1, 13) == "CAHAYA_EMOTE_"
          end)
          if aktif or marked or prio >= Enum.AnimationPriority.Action.Value then
            local score = prio * 100 + weight
            if aktif then score = score + 100000 end
            if marked then score = score + 50000 end
            if score > bestScore then
              local pos, spd, loop = 0, 1, false
              pcall(function() pos = tr.TimePosition end)
              pcall(function() spd = tr.Speed end)
              pcall(function() loop = tr.Looped end)
              bestScore = score
              local slot = EMOTE_INDEKS[tostring(num)]
              best = {
                id = num,
                nama = (slot and EMOTE_TERPILIH[slot].nama) or ("Animasi #" .. tostring(num)),
                timePosition = pos,
                speed = spd,
                looped = loop,
              }
            end
          end
        end
      end
    end
  end
  return best
end

local function syncKeLoadTo(plr, animId, looped)
  local char = plr and plr.Character
  local hum = char and char:FindFirstChildOfClass("Humanoid")
  if not hum or hum.Health <= 0 then return nil, nil end
  local animator = hum:FindFirstChildOfClass("Animator")
  if not animator then
    animator = Instance.new("Animator")
    animator.Parent = hum
  end
  local an = Instance.new("Animation")
  an.Name = "CAHAYA_EMOTE_SYNC"
  an.AnimationId = "rbxassetid://" .. tostring(animId)
  local ok, track = pcall(function() return animator:LoadAnimation(an) end)
  if not ok or not track then
    ok, track = pcall(function() return hum:LoadAnimation(an) end)
  end
  if not ok or not track then
    pcall(function() an:Destroy() end)
    return nil, nil
  end
  return track, an
end

local function syncKePlayTo(plr, my)
  local track, an = syncKeLoadTo(plr, my.id, my.looped)
  if not track then return false end
  pcall(function() track.Priority = Enum.AnimationPriority.Action4 end)
  pcall(function() track.Looped = my.looped end)
  local ok = pcall(function()
    track:Play(0.12, 1, my.speed or 1)
    local len = tonumber(track.Length) or 0
    local pos = (my.timePosition or 0)
    if len > 0 then pos = pos % len end
    track.TimePosition = pos
    track:AdjustSpeed(my.speed or 1)
  end)
  if ok then
    SYNC_KE_APPLIED[plr] = { track = track, anim = an }
    return true
  end
  pcall(function() track:Destroy() end)
  pcall(function() if an then an:Destroy() end end)
  return false
end

syncKeClearOne = function(plr)
  local st = SYNC_KE_APPLIED[plr]
  if st then
    pcall(function() st.track:Stop(0.1) end)
    pcall(function() st.track:Destroy() end)
    pcall(function() st.anim:Destroy() end)
  end
  SYNC_KE_APPLIED[plr] = nil
end

syncKeClearAll = function()
  for plr in pairs(SYNC_KE_APPLIED) do
    syncKeClearOne(plr)
  end
  table.clear(SYNC_KE_APPLIED)
  SYNC_KE_LAST_SOURCE = nil
end

syncKeRefreshBtn = function()
  if not syncKeBtn or not syncKeBtn.Parent then return end
  local n = 0
  for _ in pairs(SYNC_KE_SELECTED) do n = n + 1 end
  if SYNC_KE_ACTIVE then
    syncKeBtn.Text = "STOP SYNC KE MEREKA · " .. tostring(n) .. " DIPILIH"
    syncKeBtn.BackgroundColor3 = Warna.Merah
  else
    syncKeBtn.Text = "SYNC KE MEREKA · " .. tostring(n) .. " DIPILIH"
    syncKeBtn.BackgroundColor3 = (n > 0) and Warna.Hijau2 or Warna.AbuGelap
  end
end

syncKeApply = function()
  if State.Removed then return end
  local my = syncKeGetMyEmote()
  if not my then
    syncKeClearAll()
    return
  end
  local changed = (not SYNC_KE_LAST_SOURCE)
    or (SYNC_KE_LAST_SOURCE.id ~= my.id)
    or (SYNC_KE_LAST_SOURCE.looped ~= my.looped)
    or (math.abs((SYNC_KE_LAST_SOURCE.speed or 1) - (my.speed or 1)) > 0.03)
  if changed then
    syncKeClearAll()
    SYNC_KE_LAST_SOURCE = { id = my.id, looped = my.looped, speed = my.speed or 1 }
  end
  for plr in pairs(SYNC_KE_SELECTED) do
    if plr ~= LocalPlayer and plr.Parent == Players
    and not SYNC_KE_APPLIED[plr] then
      syncKePlayTo(plr, my)
    end
  end
end

syncKeToggle = function()
  if State.Removed then return end
  if SYNC_KE_ACTIVE then
    SYNC_KE_ACTIVE = false
    syncKeClearAll()
    syncKeRefreshBtn()
    if syncStatus and syncStatus.Parent then
      syncStatus.Text = "SYNC KE MEREKA: OFF — semua replay dihentikan"
    end
    toast("Sync ke mereka OFF", Warna.Merah)
    return
  end
  local n = 0
  for _ in pairs(SYNC_KE_SELECTED) do n = n + 1 end
  if n == 0 then
    if syncStatus and syncStatus.Parent then
      syncStatus.Text = "Pilih minimal 1 pemain di daftar bawah (klik namanya)"
    end
    toast("Pilih minimal 1 pemain dulu", Warna.Kuning)
    return
  end
  SYNC_KE_ACTIVE = true
  syncKeApply()
  syncKeRefreshBtn()
  if syncStatus and syncStatus.Parent then
    syncStatus.Text = "SYNC KE MEREKA: ON — " .. tostring(n)
      .. " pemain ikut emote-mu (visual client) · bergerak = berhenti"
  end
  toast("Sync ke mereka ON — " .. tostring(n) .. " pemain", Warna.Hijau)
end

local function syncKeToggleSelect(plr)
  if not plr or plr == LocalPlayer or plr.Parent ~= Players then return end
  if SYNC_KE_SELECTED[plr] then
    SYNC_KE_SELECTED[plr] = nil
    syncKeClearOne(plr)
  else
    SYNC_KE_SELECTED[plr] = true
  end
  syncKeRefreshBtn()
  if syncRefreshKeList then syncRefreshKeList() end
end

syncRefreshDariList = function()
  if State.Removed or not syncDariList or not syncDariList.Parent then return end
  for _, ch in ipairs(syncDariList:GetChildren()) do
    if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
  end
  local c = getChar()
  local myRoot = c and c:FindFirstChild("HumanoidRootPart")
  local rows = {}
  for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer then
      local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
      local d = (hrp and myRoot) and math.floor((hrp.Position - myRoot.Position).Magnitude) or -1
      rows[#rows + 1] = { plr = plr, d = d }
    end
  end
  if #rows == 0 then
    buat("TextLabel", {
      BackgroundTransparency = 1,
      Size = UDim2.new(1, -8, 0, 26),
      FontFace = fnt("med"),
      Text = "Tidak ada pemain lain di server",
      TextColor3 = Warna.AbuTeks,
      TextSize = 11,
      TextXAlignment = Enum.TextXAlignment.Left,
      LayoutOrder = 1,
    }, syncDariList)
    return
  end
  table.sort(rows, function(a, b)
    if a.d < 0 then return false end
    if b.d < 0 then return true end
    return a.d < b.d
  end)
  for i, row in ipairs(rows) do
    local plr = row.plr
    local dipilih = (SYNC_TARGET_PLR == plr)
    local b = buat("TextButton", {
      Size = UDim2.new(1, -4, 0, 26),
      BackgroundColor3 = dipilih and Warna.Ungu or Warna.Card2,
      BorderSizePixel = 0,
      Text = "",
      TextSize = 11,
      AutoButtonColor = false,
      LayoutOrder = i,
    }, syncDariList)
    buat("UICorner", {CornerRadius = UDim.new(0, 6)}, b)
    buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 8, 0, 0),
      Size = UDim2.new(1, -62, 1, 0),
      FontFace = fnt("med"),
      TextSize = 11,
      TextColor3 = dipilih and Warna.Putih or Warna.TeksGelap,
      TextXAlignment = Enum.TextXAlignment.Left,
      TextTruncate = Enum.TextTruncate.AtEnd,
      Text = (dipilih and "● " or "") .. tostring(plr.DisplayName)
        .. " (@" .. tostring(plr.Name) .. ")",
    }, b)
    buat("TextLabel", {
      BackgroundTransparency = 1,
      AnchorPoint = Vector2.new(1, 0),
      Position = UDim2.new(1, -8, 0, 0),
      Size = UDim2.new(0, 46, 1, 0),
      FontFace = fnt("bold"),
      TextSize = 10,
      TextColor3 = dipilih and Warna.Putih or Warna.AbuTeks,
      TextXAlignment = Enum.TextXAlignment.Right,
      Text = (row.d >= 0) and (tostring(row.d) .. " m") or "-",
    }, b)
    b.MouseButton1Click:Connect(function()
      SYNC_TARGET_PLR = plr
      if syncRefreshDariList then syncRefreshDariList() end
      if syncStatus and syncStatus.Parent then
        syncStatus.Text = "Target sync: @" .. tostring(plr.Name)
          .. " — tekan SYNC EMOTE SEKARANG"
      end
    end)
  end
end

syncRefreshKeList = function()
  if State.Removed or not syncKeList or not syncKeList.Parent then return end
  for _, ch in ipairs(syncKeList:GetChildren()) do
    if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
  end
  local c = getChar()
  local myRoot = c and c:FindFirstChild("HumanoidRootPart")
  local rows = {}
  for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer then
      local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
      local d = (hrp and myRoot) and math.floor((hrp.Position - myRoot.Position).Magnitude) or -1
      rows[#rows + 1] = { plr = plr, d = d }
    end
  end
  if #rows == 0 then
    buat("TextLabel", {
      BackgroundTransparency = 1,
      Size = UDim2.new(1, -8, 0, 26),
      FontFace = fnt("med"),
      Text = "Tidak ada pemain lain di server",
      TextColor3 = Warna.AbuTeks,
      TextSize = 11,
      TextXAlignment = Enum.TextXAlignment.Left,
      LayoutOrder = 1,
    }, syncKeList)
    return
  end
  table.sort(rows, function(a, b)
    if a.d < 0 then return false end
    if b.d < 0 then return true end
    return a.d < b.d
  end)
  for i, row in ipairs(rows) do
    local plr = row.plr
    local dipilih = (SYNC_KE_SELECTED[plr] == true)
    local b = buat("TextButton", {
      Size = UDim2.new(1, -4, 0, 26),
      BackgroundColor3 = dipilih and Warna.Hijau2 or Warna.Card2,
      BorderSizePixel = 0,
      Text = "",
      TextSize = 11,
      AutoButtonColor = false,
      LayoutOrder = i,
    }, syncKeList)
    buat("UICorner", {CornerRadius = UDim.new(0, 6)}, b)
    buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 8, 0, 0),
      Size = UDim2.new(1, -62, 1, 0),
      FontFace = fnt("med"),
      TextSize = 11,
      TextColor3 = dipilih and Warna.Putih or Warna.TeksGelap,
      TextXAlignment = Enum.TextXAlignment.Left,
      TextTruncate = Enum.TextTruncate.AtEnd,
      Text = (dipilih and "✓ " or "") .. tostring(plr.DisplayName)
        .. " (@" .. tostring(plr.Name) .. ")",
    }, b)
    buat("TextLabel", {
      BackgroundTransparency = 1,
      AnchorPoint = Vector2.new(1, 0),
      Position = UDim2.new(1, -8, 0, 0),
      Size = UDim2.new(0, 46, 1, 0),
      FontFace = fnt("bold"),
      TextSize = 10,
      TextColor3 = dipilih and Warna.Putih or Warna.AbuTeks,
      TextXAlignment = Enum.TextXAlignment.Right,
      Text = (row.d >= 0) and (tostring(row.d) .. " m") or "-",
    }, b)
    b.MouseButton1Click:Connect(function()
      syncKeToggleSelect(plr)
    end)
  end
end

catat(RunService.Heartbeat:Connect(function()
  if State.Removed then return end
  if not SYNC_KE_ACTIVE then return end
  local h = getHum()
  if not h or h.Health <= 0 then
    syncKeClearAll()
    return
  end
  if emoteBergerak(h) then
    if next(SYNC_KE_APPLIED) ~= nil then syncKeClearAll() end
    return
  end
  syncKeApply()
end))
catat(LocalPlayer.CharacterAdded:Connect(function()
  syncKeClearAll()
end))
catat(Players.PlayerAdded:Connect(function()
  task.defer(function()
    if not State.Removed then
      if syncRefreshDariList then syncRefreshDariList() end
      if syncRefreshKeList then syncRefreshKeList() end
    end
  end)
end))
catat(Players.PlayerRemoving:Connect(function(plr)
  SYNC_KE_SELECTED[plr] = nil
  if SYNC_TARGET_PLR == plr then SYNC_TARGET_PLR = nil end
  syncKeClearOne(plr)
  task.defer(function()
    if not State.Removed then
      if syncRefreshDariList then syncRefreshDariList() end
      if syncRefreshKeList then syncRefreshKeList() end
      if syncKeRefreshBtn then syncKeRefreshBtn() end
    end
  end)
end))
syncRefreshDariList()
syncRefreshKeList()
syncKeRefreshBtn()

local function buildFX()
  local footer = buat("Frame", {
    Size = UDim2.new(1, 0, 0, 30),
    Position = UDim2.new(0, 0, 1, -30),
    BackgroundColor3 = Warna.Hitam2,
    BorderSizePixel = 0,
  }, panel)
  buat("UICorner", {CornerRadius = UDim.new(0, 11)}, footer)
  buat("UIStroke", {Color = Warna.Card2, Thickness = 1, Transparency = 0.4}, footer)
  buatDraggable(footer, root)
  buatDraggable(header, root)
  local footDot = buat("Frame", {
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 12, 0.5, 0),
    Size = UDim2.fromOffset(7, 7),
    BackgroundColor3 = Warna.Hijau,
    BorderSizePixel = 0,
  }, footer)
  buat("UICorner", {CornerRadius = UDim.new(1, 0)}, footDot)
  local footGlow = buat("UIStroke", {Color = Warna.Hijau, Thickness = 2, Transparency = 0.5}, footDot)
  tween(footGlow, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
    {Transparency = 1, Thickness = 4})
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 26, 0, 0),
    Size = UDim2.new(1, -36, 1, 0),
    FontFace = fnt("semi"),
    TextSize = 11,
    TextColor3 = Warna.AbuTeks,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "ICEPIPE PREMIUM",
  }, footer)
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
local function initLogic()
  local partToTube = {}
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
  local rayBacaTabung = false
  pcall(function()
    rayCursorParams.RespectCanCollide = true
    rayBacaTabung = (rayCursorParams.RespectCanCollide == true)
    raySnapParams.RespectCanCollide = true
  end)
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
  local function propsDariPermukaan(inst, material)
    if inst and inst:IsA("BasePart") then
      local ok, cp = pcall(function() return inst.CustomPhysicalProperties end)
      if ok and cp then
        return {
          friction = cp.Friction, fw = cp.FrictionWeight,
          ela = cp.Elasticity, ew = cp.ElasticityWeight, den = cp.Density,
          licin = cp.Friction <= CFG.SLIP_LICIN,
        }
      end
    end
    if material then
      local ok, pp = pcall(PhysicalProperties.new, material)
      if ok and pp then
        return {
          friction = pp.Friction, fw = pp.FrictionWeight,
          ela = pp.Elasticity, ew = pp.ElasticityWeight, den = pp.Density,
          licin = pp.Friction <= CFG.SLIP_LICIN,
        }
      end
    end
    return nil
  end
  local LIFT = CFG.THICK * 0.45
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
  local function haluskanTitik(points, detail)
    if #points < 3 then return points end
    detail = detail or 3
    local halus = {}
    for i = 1, #points - 1 do
      local p0 = points[math.max(1, i - 1)]
      local p1 = points[i]
      local p2 = points[i + 1]
      local pn = points[math.min(#points, i + 2)]
      for j = 0, detail - 1 do
        local t = j / detail
        local t2 = t * t
        local t3 = t2 * t
        local pos = 0.5 * (
          (2 * p1) +
          (-p0 + p2) * t +
          (2 * p0 - 5 * p1 + 4 * p2 - pn) * t2 +
          (-p0 + 3 * p1 - 3 * p2 + pn) * t3
        )
        table.insert(halus, pos)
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
    local kasar = dedupPts(pts)
    local halus = haluskanTitik(kasar, 3)
    return halus, true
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
      p.CanQuery = not rayBacaTabung
      p.CastShadow = false
      p.TopSurface = Enum.SurfaceType.Smooth
      p.BottomSurface = Enum.SurfaceType.Smooth
      p.Name = "IcePipePart"
      p.Material = m.material
      p.Transparency = State.HideTubeOn and 1 or m.transparency
      p.Reflectance = m.reflectance
      p.Color = m.colors[(it.ci % 2) + 1]
      if t.phys then
        pcall(function()
          p.CustomPhysicalProperties = PhysicalProperties.new(
            t.phys.den or 0.7, t.phys.friction, t.phys.ela or 0.5,
            t.phys.fw or 1, t.phys.ew or 1)
        end)
      end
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
        p.Transparency = State.HideTubeOn and 1 or m.transparency
        p.Reflectance = m.reflectance
        p.Color = m.colors[((t.ciList[i] or 0) % 2) + 1]
      end
    end
  end
  -- Hide/Unhide Tabung: tabung TETAP ADA & tetap dipakai, cuma tidak kelihatan
  Setters.HideTube = function(v, silent)
    if State.HideTubeOn == v then return end
    State.HideTubeOn = v
    applyModeAll() -- ON = semua part jadi transparan 1; OFF = balik sesuai mode warna
    syncNotify("HideTube", v, silent, "Hide Tabung")
  end
  setPipeMode = function(m)
    if m ~= "neon" and m ~= "transparan" then return end
    State.PipeMode = m
    for key, fn in pairs(ModeDots) do fn(key == m) end
    applyModeAll()
    toast("Mode warna: " .. (m == "neon" and "Neon Lembut" or "Transparan (Es)"), Warna.Ungu)
  end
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
  local function createTubeFromPoints(pts, mode, wallMode, normal, phys)
    if #Tubes >= CFG.MAX_TUBES then return nil end
    local t = {
      id = nextTubeId,
      name = "Tabung #" .. tostring(nextTubeId),
      customName = nil, -- nama manual (Rename); identitas asli tetap id + referensi objek
      points = pts,
      parts = {},
      ciList = {},
      mode = (mode == "neon") and "neon" or "transparan", -- default: Transparan (Es)
      wallMode = wallMode and true or false,
      normal = normal,
      phys = phys,
    }
    nextTubeId += 1
    renderFinal(t, pathGeometry(pts))
    -- Mode penambahan: tabung terbaru langsung paling atas (pengecualian: sedang
    -- menyisip lewat tombol Sisip -> memakai posisi yang dipilih, sekali pakai).
    local pos = State.InsertAtPos
    State.InsertAtPos = nil
    if type(pos) ~= "number" or pos < 1 then pos = 1 end
    if pos > #Tubes + 1 then pos = #Tubes + 1 end
    table.insert(Tubes, pos, t)
    return t
  end
  -- Nama tampil = nama manual (jika ada) > nomor urut otomatis berdasarkan
  -- posisi daftar SAAT INI. Nomor urut bukan identitas; identitas = id + objek.
  local function tubeNamaTampil(t)
    if t.customName and t.customName ~= "" then
      return t.customName
    end
    local pos = table.find(Tubes, t) or 0
    return "Tabung " .. tostring(pos)
  end
  local function deleteTube(t)
    local namaTampil = tubeNamaTampil(t)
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
    refreshList() -- penomoran otomatis menyusun ulang, tidak ada nomor kosong
    toast(namaTampil .. " dihapus", Warna.Merah)
  end
  deleteAllTubes = function()
    local n = #Tubes
    for _, t in ipairs(Tubes) do
      for _, p in ipairs(t.parts) do
        partToTube[p] = nil
        pcall(function() p:Destroy() end)
      end
    end
    table.clear(Tubes)
    table.clear(partToTube)
    State.InsertAtPos = nil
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
    local t = createTubeFromPoints(d.points, State.PipeMode, d.anchorWall, d.anchorNormal, d.phys)
    if not t then
      toast("Maksimum " .. CFG.MAX_TUBES .. " tabung tercapai", Warna.Merah)
      return
    end
    local extraTeks = ""
    if t.phys and t.phys.licin then extraTeks = extraTeks .. " · licin ikut permukaan" end
    toast(tubeNamaTampil(t) .. " — " .. fmt1(d.len or 0) .. " stud" .. extraTeks, Warna.Hijau)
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
    local hitBaru
    if t.wallMode and t.normal then
      hitBaru = rayAlong(t.points[1], t.normal)
    else
      hitBaru = rayDown(t.points[1].X, t.points[1].Y, t.points[1].Z)
    end
    if hitBaru then
      t.phys = propsDariPermukaan(hitBaru.Instance, hitBaru.Material)
    end
    renderFinal(t, pathGeometry(d.points))
    refreshList()
    toast(tubeNamaTampil(t) .. " dipindah", Warna.Hijau)
  end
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
          anchorPart = hit.Instance,
          anchorMat = hit.Material,
          phys = propsDariPermukaan(hit.Instance, hit.Material),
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
  syncNotify = function(name, v, silent, label)
    local sw = Switches[name]
    if sw then sw.set(v) end
    if not silent then
      toast(label .. ": " .. (v and "ON" or "OFF"), v and Warna.Hijau or Warna.Merah, "fitur")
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
  local NAMA_ARAH = {"Utara", "Timur Laut", "Timur", "Tenggara", "Selatan", "Barat Daya", "Barat", "Barat Laut"}
  local function arahKompas(v)
    local deg = math.deg(math.atan2(v.X, -v.Z))
    if deg < 0 then deg += 360 end
    local idx = math.floor((deg + 22.5) / 45) % 8
    return NAMA_ARAH[idx + 1] or "?"
  end
  Setters.Bhop = function(v, silent)
    if State.BhopOn == v then return end
    State.BhopOn = v
    State.BhopDir = nil
    pcall(function() RunService:UnbindFromRenderStep("ICE_BHOP") end)
    local arah = nil
    if v then
      local cam = Workspace.CurrentCamera
      if cam then
        local look = cam.CFrame.LookVector
        local flat = Vector3.new(look.X, 0, look.Z)
        if flat.Magnitude > 0.05 then arah = flat.Unit end
      end
      if not arah then
        local hrp = cachedHrp
        if hrp and hrp.Parent then
          local look = hrp.CFrame.LookVector
          local flat = Vector3.new(look.X, 0, look.Z)
          if flat.Magnitude > 0.05 then arah = flat.Unit end
        end
      end
      if not arah then
        local h = cachedHum
        if h and h.Parent and h.MoveDirection.Magnitude > CFG.BHOP_MIN_MOVE then
          arah = h.MoveDirection
        end
      end
      if not arah then
        State.BhopOn = false
        syncNotify("Bhop", false, silent, "Auto Bunny Hop")
        toast("Arah map tidak terbaca — hadapkan kamera lalu tekan L lagi", Warna.Merah, "fitur")
        return
      end
      State.BhopDir = arah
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
        if State.BhopDir then
          h:Move(State.BhopDir, false)
        end
        if h.FloorMaterial ~= Enum.Material.Air then
          h.Jump = true
        end
      end)
    end
    if not silent then
      if v then
        toast("Bunny Hop ON — arah terkunci " .. arahKompas(arah)
          .. " · tekan L/W/A/S/D untuk matikan", Warna.Hijau, "fitur")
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
    if v and not silent then
      toast("Klik tabung di Daftar Tabung untuk teleport ke sana", Warna.Biru)
    end
  end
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
    local out = {v = 3, app = "icepipe", tubes = {}}
    for _, t in ipairs(Tubes) do
      local pts = {}
      for _, p in ipairs(t.points) do
        pts[#pts + 1] = {round2(p.X), round2(p.Y), round2(p.Z)}
      end
      local n = nil
      if t.normal then
        n = {round2(t.normal.X), round2(t.normal.Y), round2(t.normal.Z)}
      end
      local f = nil
      if t.phys then
        f = {
          math.floor(t.phys.friction * 1000 + 0.5) / 1000,
          round2(t.phys.fw or 1),
          round2(t.phys.ela or 0.5),
          round2(t.phys.ew or 1),
        }
      end
      local ent = {m = t.mode, w = t.wallMode and 1 or 0, n = n, f = f, p = pts}
      if t.customName and t.customName ~= "" then
        ent.cn = t.customName -- nama manual ikut tersimpan di cloud
      end
      table.insert(out.tubes, ent)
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
    -- tabung kosong: buat KODE BARU (kode lama tidak ditimpa, isinya tetap aman)
    State.CloudCode = nil
    State.CloudKind = "textdb"
    toast("Tabung kosong — membuat KODE BARU untuk simpanan...", Warna.Kuning)
  else
    -- masih ada tabung (lama / baru ditambah): simpan ke KODE LAMA
    toast("Menyimpan " .. #Tubes .. " tabung ke kode lama...", Warna.Biru)
  end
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
      State.Kode = State.CloudCode
      pcall(function()
        if type(writefile) == "function" then
          writefile(CFG.KODE_FILE, tostring(State.CloudCode))
        end
      end)
      if codeBox then codeBox.Text = State.CloudCode end
      copyToClipboard(State.CloudCode)
      toast("Tersimpan & kode disalin: " .. State.CloudCode, Warna.Hijau)
    else
      toast("Gagal simpan — executor tidak mengizinkan HTTP POST", Warna.Merah)
    end
  end)
end
  importCloud = function(codeArg, diam)
    local code = normalizeCode(codeArg or (codeBox and codeBox.Text or ""))
    if #code < 4 or not code:find("-", 1, true) then
      toast("Isi kode dulu di kolom (mis. es-ab12-cd34)", Warna.Kuning)
      return
    end
    if not diam then
      toast("Mengimpor tabung dari kode " .. code .. "...", Warna.Biru)
    end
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
        if diam then
          toast("Kode gagal dimuat (HTTP offline?) — isi kode lalu tekan Impor Tabung dari Kode", Warna.Kuning)
        else
          toast("Kode tidak ditemukan / HTTP GET tidak tersedia", Warna.Merah)
        end
        return
      end
      local okD, data = pcall(function() return HttpService:JSONDecode(body) end)
      if not okD or type(data) ~= "table" or type(data.tubes) ~= "table" then
        toast(diam and "Data kode default tidak valid" or "Data pada kode tidak valid", Warna.Merah)
        return
      end
      local function ujungKey(p)
        return math.floor(p.X * 100 + 0.5)
          .. "|" .. math.floor(p.Y * 100 + 0.5)
          .. "|" .. math.floor(p.Z * 100 + 0.5)
      end
      local sudahAda = {}
      -- kunci arah-bebas: tabung A->B dan B->A dianggap tabung yang sama
      local function pasanganKey(a, b, modeStr)
        local ka, kb = ujungKey(a), ujungKey(b)
        if ka <= kb then
          return ka .. "->" .. kb .. modeStr
        end
        return kb .. "->" .. ka .. modeStr
      end
      for _, t in ipairs(Tubes) do
        sudahAda[pasanganKey(t.points[1], t.points[#t.points],
          t.wallMode and "|wall" or "|lantai")] = true
      end
      local n, dup = 0, 0
      for _, rt in ipairs(data.tubes) do
        if #Tubes >= CFG.MAX_TUBES then break end
        if type(rt) == "table" and type(rt.p) == "table" and #rt.p >= 2 and #rt.p <= CFG.MAX_SEG * 3 + 10 then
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
            local phys = nil
            if type(rt.f) == "table" and #rt.f >= 4
            and type(rt.f[1]) == "number" and type(rt.f[2]) == "number"
            and type(rt.f[3]) == "number" and type(rt.f[4]) == "number" then
              phys = {
                friction = rt.f[1], fw = rt.f[2], ela = rt.f[3], ew = rt.f[4],
                licin = rt.f[1] <= CFG.SLIP_LICIN,
              }
            end
            local final = dedupPts(pts)
            local key = pasanganKey(final[1], final[#final],
              rt.w == 1 and "|wall" or "|lantai")
            if sudahAda[key] then
              dup += 1
            else
              local t = createTubeFromPoints(final, rt.m, rt.w == 1, nrm, phys)
              if t then
                if type(rt.cn) == "string" then
                  local cn = rt.cn:gsub("[\r\n]+", " "):gsub("^%s+", ""):gsub("%s+$", "")
                  if #cn > 0 and #cn <= 60 then
                    t.customName = cn -- nama manual tetap terikat objek ini
                  end
                end
                sudahAda[key] = true
                n += 1
              end
            end
          end
        end
      end
      if n > 0 then
        refreshList()
        local sisa = dup > 0 and (" — " .. dup .. " duplikat dilewati") or ""
        if diam then
          toast("Kode dimuat: " .. code .. " — " .. n .. " tabung baru" .. sisa, Warna.Hijau)
        else
          toast("Impor OK — " .. n .. " tabung baru ditambahkan" .. sisa, Warna.Hijau)
        end
      elseif dup > 0 then
        refreshList()
        toast(diam and ("Kode: semua " .. dup .. " tabung sudah ada — tidak ada yang ditambah")
            or ("Semua " .. dup .. " tabung sudah ada — tidak ada yang ditambah"), Warna.Biru)
      else
        toast(diam and "Tidak ada tabung valid dalam kode" or "Tidak ada tabung valid dalam kode itu", Warna.Merah)
      end
    end)
  end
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
  -- MODE REFRESH: urutkan daftar berdasarkan jarak pemain saat ini
  -- (terdekat -> terjauh). Hanya mengubah URUTAN: identitas, referensi objek,
  -- dan nama manual tidak disentuh, tidak ada tabung yang hilang/ganda.
  local function sortTubesByDistance()
    local c = getChar()
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local entries = {}
    for _, t in ipairs(Tubes) do
      entries[#entries + 1] = {t = t, d = tubeDistance(t)}
    end
    table.sort(entries, function(a, b)
      local da = a.d or math.huge
      local db = b.d or math.huge
      if da == db then return (a.t.id or 0) < (b.t.id or 0) end
      return da < db
    end)
    local urutanBaru = {}
    for _, e in ipairs(entries) do
      urutanBaru[#urutanBaru + 1] = e.t
    end
    if #urutanBaru ~= #Tubes then return false end
    table.clear(Tubes)
    for _, t in ipairs(urutanBaru) do
      Tubes[#Tubes + 1] = t
    end
    return true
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
    best = best or t.points[1]
    hrp.CFrame = CFrame.new(best + Vector3.new(0, 4, 0))
    toast("Teleport ke " .. tubeNamaTampil(t), Warna.Hijau)
  end
  refreshList = function(sortByDist)
    -- sortByDist = true HANYA dari tombol "Refresh Jarak": urutkan ulang
    -- berdasarkan jarak pemain terbaru (mode refresh). Pemanggilan lain
    -- (tambah / sisip / hapus / pindah / rename / impor) hanya membangun
    -- ulang baris: penomoran otomatis mengikuti posisi daftar terbaru,
    -- urutan relatif tabung lama dipertahankan, tidak ada yang dicampur.
    if sortByDist then
      State.InsertAtPos = nil -- jangan campur mode sisip dengan mode jarak
      if not sortTubesByDistance() then
        toast("Posisi karakter belum siap — urutan tidak berubah", Warna.Kuning)
      end
    end
    if not listHolder then return end
    for _, c in ipairs(listHolder:GetChildren()) do
      if c:IsA("Frame") or c:IsA("TextButton") then c:Destroy() end
    end
    local entries = {}
    for _, t in ipairs(Tubes) do
      entries[#entries + 1] = {t = t, dist = tubeDistance(t)}
    end
    for idx, e in ipairs(entries) do
      local t = e.t
      -- Prioritas nama: nama manual > nama otomatis "Tabung <nomor urut>".
      -- Nomor urut selalu 1..N tanpa duplikat/terlewat karena = posisi baris.
      local tampil = (t.customName and t.customName ~= "")
        and t.customName or ("Tabung " .. tostring(idx))
      local item = buat("Frame", {
        BackgroundColor3 = State.TeleportOn and Warna.Card2 or Warna.AbuItem,
        Size = UDim2.new(1, 0, 0, 64),
        BorderSizePixel = 0,
        LayoutOrder = idx,
      }, listHolder)
      buat("UICorner", {CornerRadius = UDim.new(0, 8)}, item)
      local rowTop = buat("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
      }, item)
      rowTop.MouseButton1Click:Connect(function()
        if State.TeleportOn then
          teleportKeTabung(t) -- memakai referensi objek tabung, bukan nomor urut
        else
          toast("Nyalakan toggle 'Teleport ke Tabung' dulu", Warna.Kuning)
        end
      end)
      buat("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 3),
        Size = UDim2.new(1, -110, 0, 16),
        FontFace = fnt("bold"),
        TextSize = 12,
        TextColor3 = Warna.TeksGelap,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = tampil,
      }, rowTop)
      local distTeks = e.dist and (fmt1(e.dist) .. " stud") or "—"
      local chip = buat("TextLabel", {
        BackgroundColor3 = Warna.Card2,
        Position = UDim2.new(1, -98, 0, 4),
        Size = UDim2.fromOffset(90, 15),
        FontFace = fnt("bold"),
        TextSize = 10,
        TextColor3 = Warna.BiruMuda,
        Text = "jarak " .. distTeks,
      }, rowTop)
      buat("UICorner", {CornerRadius = UDim.new(0, 6)}, chip)
      local extra = (t.phys and t.phys.licin) and " · licin" or ""
      if State.TeleportOn then
        extra = extra .. " · klik = TP"
      end
      buat("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 20),
        Size = UDim2.new(1, -20, 0, 14),
        FontFace = fnt("reg"),
        TextSize = 11,
        TextColor3 = Warna.AbuTeks,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "#" .. tostring(idx) .. " · " .. fmt1(pathLength(t.points)) .. " stud · "
          .. tostring(#t.points - 1) .. " segmen · "
          .. (t.mode == "neon" and "Neon Lembut" or "Transparan")
          .. (t.wallMode and " · dinding" or " · tanah") .. extra,
      }, rowTop)
      local strip = buat("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 40),
        Size = UDim2.new(1, 0, 0, 22),
        BorderSizePixel = 0,
      }, item)
      local function tombolKecil(teks, x, lebar, warna, cb)
        local b = buat("TextButton", {
          Position = UDim2.new(0, x, 0, 1),
          Size = UDim2.new(0, lebar, 1, -2),
          BackgroundColor3 = warna,
          BorderSizePixel = 0,
          FontFace = fnt("bold"),
          TextSize = 11,
          TextColor3 = Warna.Putih,
          Text = teks,
          AutoButtonColor = false,
        }, strip)
        buat("UICorner", {CornerRadius = UDim.new(0, 6)}, b)
        b.MouseButton1Click:Connect(function()
          ripple(b, Warna.Putih)
          cb()
        end)
        return b
      end
      -- A. RENAME: nama manual disimpan di objek tabung (bukan di nomor urut),
      --    jadi tetap menempel pada tabung yang benar walau daftar berubah.
      tombolKecil("Rename", 6, 62, Warna.Biru, function()
        if rowTop:FindFirstChild("NamaEdit") then return end
        local box = buat("TextBox", {
          Name = "NamaEdit",
          Position = UDim2.new(0, 10, 0, 3),
          Size = UDim2.new(1, -200, 0, 16),
          BackgroundColor3 = Warna.Card2,
          BorderSizePixel = 0,
          FontFace = fnt("bold"),
          TextSize = 12,
          TextColor3 = Warna.TeksGelap,
          Text = tampil,
          ClearTextOnFocus = false,
          TextTruncate = Enum.TextTruncate.AtEnd,
          TextXAlignment = Enum.TextXAlignment.Left,
        }, rowTop)
        buat("UICorner", {CornerRadius = UDim.new(0, 4)}, box)
        box:CaptureFocus()
        box.FocusLost:Connect(function()
          local teks = tostring(box.Text or "")
          teks = teks:gsub("[\r\n]+", " "):gsub("^%s+", ""):gsub("%s+$", "")
          if teks == "" then
            if t.customName then
              t.customName = nil
              toast("Nama manual dihapus — kembali ke nama otomatis", Warna.Kuning)
            end
          elseif #teks > 60 then
            toast("Nama terlalu panjang (maks 60 karakter)", Warna.Merah)
          elseif teks ~= tampil then
            t.customName = teks
            toast("Nama tabung diubah: " .. teks, Warna.Hijau)
          end
          if refreshList then refreshList() end
        end)
      end)
      -- B. TP: langsung ke tabung ini; target = referensi objek, tetap benar
      --    meski urutan daftar berubah (refresh / tambah / hapus).
      tombolKecil("TP", 72, 40, Warna.Hijau, function()
        teleportKeTabung(t)
      end)
      -- C. SISIP: tabung berikutnya masuk tepat setelah baris ini (sekali pakai);
      --    tabung lama di posisi tersebut otomatis bergeser satu nomor ke bawah.
      tombolKecil("Sisip", 116, 54, Warna.Ungu, function()
        State.InsertAtPos = idx + 1
        if refreshList then refreshList() end
        toast("Tabung baru berikutnya disisipkan di posisi " .. tostring(idx + 1)
          .. " (setelah " .. tampil .. ")", Warna.Ungu)
      end)
      -- D. DELETE: hanya tabung ini yang dihapus; nomor setelahnya menyusun
      --    ulang otomatis, tabung lain tidak tersentuh.
      tombolKecil("Hapus", 174, 60, Warna.Merah, function()
        deleteTube(t)
      end)
    end
    if countLabel then
      countLabel.Text = tostring(#Tubes) .. " tabung aktif"
        .. (State.InsertAtPos
            and (" · sisip berikutnya di pos " .. tostring(State.InsertAtPos))
            or "")
    end
  end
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
  unloadScript = function(tenang)
    if State.Removed then return end
    State.Removed = true
    draft = nil
    if unloadExtras then pcall(unloadExtras) end
    pcall(function() RunService:UnbindFromRenderStep("ICE_BHOP") end)
    pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.Default end)
    for _, c in ipairs(semuaKoneksi) do
      pcall(function() c:Disconnect() end)
    end
    table.clear(semuaKoneksi)
    warn(TAG .. " Tabung ikut dihapus — pastikan sudah simpan cloud sebelumnya!")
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
  for key, fn in pairs(ModeDots) do fn(key == State.PipeMode) end
  refreshList()
  -- 2 kode simpanan: langsung dimuat saat script jalan — tabung dari kode otomatis "dipanggil"
  State.CloudCode = State.Kode
  State.CloudKind = (State.Kode:sub(1, 3) == "jb-") and "jsonblob" or "textdb"
  if codeBox then codeBox.Text = tostring(State.Kode or "") end
  task.delay(1.0, function()
    if State.Removed then return end
    for _, kd in ipairs(CFG.KODE_SIMPANAN) do
      if State.Removed then return end
      pcall(function() importCloud(kd, true) end)
      task.wait(0.8)
    end
    if State.Kode and State.Kode ~= "" then
      local sudah = false
      for _, kd in ipairs(CFG.KODE_SIMPANAN) do
        if kd == State.Kode then sudah = true end
      end
      if not sudah then pcall(function() importCloud(State.Kode, true) end) end
    end
    toast("Kode simpanan dipanggil: " .. CFG.KODE_SIMPANAN[1] .. " + " .. CFG.KODE_SIMPANAN[2], Warna.Ungu)
  end)
  task.delay(0.15, function()
    local okG, errG = pcall(bukaGui)
    if not okG then
      warn(TAG .. " bukaGui error: " .. tostring(errG))
    end
  end)
  toast("Silau ft. Sathi' siap — 2 kode simpanan · 34 emote · tab SYNC (dari/ke orang)", Warna.Ungu)
end
initLogic()
GENVS.ICEPIPE_API = {
  Setters = Setters,
  State = State,
  Tubes = Tubes,
  refresh = function() if refreshList then refreshList() end end,
}
local function initSilau()
  local Lighting        = game:GetService("Lighting")
  local TeleportService = game:GetService("TeleportService")
  local Terrain = Workspace:FindFirstChildOfClass("Terrain")
  local speedSource, speedApplied, speedOriginalOnUnload = nil, nil, nil
  local applySpeed
  applySpeed = function()
    local hum = getHum()
    if not hum then return end
    local current = tonumber(hum.WalkSpeed) or 16
    if speedApplied == nil or math.abs(current - speedApplied) > 0.01 then
      speedSource = current
    end
    if not speedSource or speedSource <= 0 then speedSource = current end
    speedOriginalOnUnload = speedSource
    local base = speedSource
    -- Bonus 8% HANYA saat Shiftlock Tengah aktif DAN sedang berenang:
    --   speed akhir = (speed dasar server, termasuk bonus item/boost yang
    --   sudah dihitung server di dalamnya) × 1,08
    -- Selalu dihitung ulang DARI speedSource (bukan dari hasil sebelumnya)
    -- supaya multiplier tidak menumpuk setiap frame, dan otomatis kembali
    -- normal saat salah satu kondisi lepas.
    if State.TengahOn and State.IsSwimming then base = base * CFG.SLT_SWIM_BONUS end
    -- Boost +5% saat Bunny Hop (L) aktif: speed server (termasuk bonus
    -- item/boost yang sudah dihitung server) × 1,05 — selalu dihitung
    -- ulang dari speedSource, tidak menumpuk, balik normal saat L OFF.
    if State.BhopOn then base = base * CFG.BHOP_SPEED_BONUS end
    local target = base * CFG.SPEED_MULTIPLIER
    -- Slow Motion: gerakan sangat lambat — speed jalan (mis. 17) dibikin 5
    if State.SlowOn then target = math.min(target, CFG.SLOW_WALKSPEED) end
    hum.WalkSpeed = target
    speedApplied = target
  end
  local function sedangDuduk(h)
    return h ~= nil and (h.SeatPart ~= nil or h.Sit == true)
  end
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
  -- Bhop (L): +5% speed langsung menyala/mati bareng fiturnya
  local bhopSetterLama = Setters.Bhop
  Setters.Bhop = function(v, silent)
    bhopSetterLama(v, silent)
    if State.BhopOn == v then applySpeed() end
  end
  Setters.Slow = function(v, silent)
    if State.SlowOn == v then return end
    State.SlowOn = v
    applySpeed() -- ON: speed dipaksa ke CFG.SLOW_WALKSPEED; OFF: balik speed normal
    syncNotify("Slow", v, silent, "Slow Motion")
  end
  Setters.Moon = function(v, silent)
    if State.MoonOn == v then return end
    State.MoonOn = v
    if v then
      if State.TengahOn then setFeature("Tengah", false, true) end
      local hum = getHum()
      if hum then hum.AutoRotate = false end
      pcall(function() RunService:UnbindFromRenderStep("ICE_MOONWALK") end)
      RunService:BindToRenderStep("ICE_MOONWALK", Enum.RenderPriority.Character.Value + 1, function(dt)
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
      pcall(function() RunService:UnbindFromRenderStep("ICE_MOONWALK") end)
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
      Name = "IcePipe_TengahDot",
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
        local lama = t:FindFirstChild("IcePipe_TengahDot")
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
        local tweenIni = sltTween
        sltTween.Completed:Connect(function()
          if sltTween == tweenIni then sltTweening = false end
        end)
      end
      pcall(function() RunService:UnbindFromRenderStep("ICE_TENGAH") end)
      RunService:BindToRenderStep("ICE_TENGAH", Enum.RenderPriority.Camera.Value + 1, function()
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
      pcall(function() RunService:UnbindFromRenderStep("ICE_TENGAH") end)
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
    syncNotify("ItemLight", v, silent, "Hide Cahaya Item")
  end
  local LIGHT_CFG = {
    JAM_MALAM_MULAI = 18,
    JAM_MALAM_AKHIR = 6,
    MALAM_AMBIENT = Color3.fromRGB(200, 200, 210),
    MALAM_OUTDOOR = Color3.fromRGB(200, 200, 210),
    MALAM_BRIGHTNESS = 3,
  }
  local cahayaSnap = nil
  local cahayaIsDay = nil
  local lightConn = nil
  local function apakahMalam()
    local jam = Lighting.ClockTime
    return jam >= LIGHT_CFG.JAM_MALAM_MULAI or jam < LIGHT_CFG.JAM_MALAM_AKHIR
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
      bersihkanCahayaAuto()
    end
    syncNotify("Light", v, silent, "Cahaya Auto")
  end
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
    return tanggaOriginal[part] or taliOriginal[part]
        or papanOriginal[part] or batuOriginal[part]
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
  local function papanScaleOf(pct)
    return 1 + (math.clamp(pct, 1, 20) / 100)
  end
  local function papanScaledSize(orig, f)
    local xs, ys, zs = orig.X, orig.Y, orig.Z
    local ax = {{xs, 1}, {ys, 2}, {zs, 3}}
    table.sort(ax, function(a, b) return a[1] < b[1] end)
    local out = {xs, ys, zs}
    out[ax[2][2]] = ax[2][1] * f
    return Vector3.new(out[1], out[2], out[3])
  end
  local function isPapanCandidate(part)
    if not part:IsA("BasePart") or part == Terrain then return false end
    if sudahDiklaim(part) or inCharacter(part) then return false end
    if namaAtauAncestor(part, "ladder") then return false end
    local nm = string.lower(part.Name or "")
    if nm:find("cardboard", 1, true) then return false end
    if nm:find("plank", 1, true) or nm:find("board", 1, true) or nm:find("dock", 1, true) then
      return true
    end
    if namaAtauAncestor(part, "plank") then return true end
    if nm:find("step", 1, true) and namaAtauAncestor(part, "rope") then return true end
    local s = part.Size
    local ax = {s.X, s.Y, s.Z}
    table.sort(ax)
    local tipis, lebar, panjang = ax[1], ax[2], ax[3]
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
    if longest > BATU_MAX_AXIS then return false end
    if longest > 2.5 * shortest then return false end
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
  rejoin = function()
    toast("Rejoin dalam 3 detik...", Warna.Biru, "fitur")
    task.delay(3, function()
      local ok = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
      end)
      if not ok then
        pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
      end
    end)
  end
  unloadExtras = function()
    pcall(function() stopAbsoluteEmote("script dihapus") end)
    pcall(function()
      SYNC_KE_ACTIVE = false
      if syncKeClearAll then syncKeClearAll() end
    end)
    pcall(setFeature, "Moon", false, true)
    pcall(setFeature, "Tengah", false, true)
    pcall(setFeature, "Hide", false, true)
    pcall(setFeature, "Tangga", false, true)
    pcall(setFeature, "Light", false, true)
    pcall(bersihkanCahayaAuto)
    pcall(setFeature, "ItemLight", false, true)
    pcall(function() RunService:UnbindFromRenderStep("ICE_MOONWALK") end)
    pcall(function() RunService:UnbindFromRenderStep("ICE_TENGAH") end)
    pcall(function()
      if sltDotGui then sltDotGui:Destroy() end
      sltDotGui, sltDot = nil, nil
    end)
    pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.Default end)
    pcall(function()
      UserSettings():GetService("UserGameSettings").RotationType = Enum.RotationType.MovementRelative
    end)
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
        toast("Tengah/Moonwalk OFF (mati/respawn)", Warna.Kuning, "fitur")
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
    applySpeed()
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
  local lastK = 0
  catat(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if State.Removed then return end
    if input.KeyCode == Enum.KeyCode.S
    and not UserInputService:GetFocusedTextBox() and State.MoonOn then
      setFeature("Moon", false)
      return
    end
    if gameProcessed then return end
    if UserInputService:GetFocusedTextBox() then return end
    local kc = input.KeyCode
    if kc == Enum.KeyCode.F then
      setFeature("Moon", not State.MoonOn)
    elseif kc == Enum.KeyCode.LeftShift or kc == Enum.KeyCode.RightShift then
      setFeature("Tengah", not State.TengahOn)
    elseif kc == Enum.KeyCode.R then
      setFeature("Hide", not State.HideOn)
    elseif kc == Enum.KeyCode.T then
      setFeature("Light", not State.LightOn)
    elseif kc == Enum.KeyCode.X then
      setFeature("Tangga", not State.TanggaOn)
    elseif kc == Enum.KeyCode.H then
      if lastEmoteData then playAbsoluteEmote(lastEmoteData.nama, lastEmoteData.id, lastEmoteAbsolute)
      else emoteStatusSet("H: belum ada emote terakhir — putar satu dulu") end
    end
  end))
  setFeature("ItemLight", true, true)
  setFeature("Light", true, true) -- Cahaya Auto langsung ON saat script aktif
  setFeature("Tangga", false, true)
end
initSilau()
end, function(e)
  local teks = tostring(e)
  print("==================================================")
  print(TAG .. " ERROR SAAT LOAD:")
  print(teks)
  pcall(function() print(debug.traceback("", 2)) end)
  print("==================================================")
  -- tampilkan error di layar (bukan cuma console) biar kelihatan langsung
  pcall(function()
    local errGui = Instance.new("ScreenGui")
    errGui.Name = "IcePipe_LoadError"
    errGui.ResetOnSpawn = false
    errGui.DisplayOrder = 9999999
    errGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local holder = nil
    pcall(function()
      if type(gethui) == "function" then holder = gethui() end
    end)
    if not holder then
      pcall(function() holder = game:GetService("CoreGui") end)
    end
    if not holder then
      pcall(function()
        local lp = game:GetService("Players").LocalPlayer
        if lp then holder = lp:FindFirstChildOfClass("PlayerGui") end
      end)
    end
    if holder then
      errGui.Parent = holder
      local kotak = Instance.new("Frame")
      kotak.Size = UDim2.new(0, 420, 0, 0)
      kotak.AutomaticSize = Enum.AutomaticSize.Y
      kotak.Position = UDim2.new(0.5, -210, 0, 8)
      kotak.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
      kotak.BorderSizePixel = 0
      kotak.Parent = errGui
      local sudut = Instance.new("UICorner")
      sudut.CornerRadius = UDim.new(0, 10)
      sudut.Parent = kotak
      local garis = Instance.new("UIStroke")
      garis.Color = Color3.fromRGB(244, 63, 94)
      garis.Thickness = 2
      garis.Parent = kotak
      local pesan = Instance.new("TextLabel")
      pesan.Size = UDim2.new(1, -20, 0, 0)
      pesan.AutomaticSize = Enum.AutomaticSize.Y
      pesan.Position = UDim2.new(0, 10, 0, 8)
      pesan.BackgroundTransparency = 1
      pesan.Font = Enum.Font.GothamBold
      pesan.TextSize = 13
      pesan.TextWrapped = true
      pesan.TextXAlignment = Enum.TextXAlignment.Left
      pesan.TextYAlignment = Enum.TextYAlignment.Top
      pesan.TextColor3 = Color3.fromRGB(255, 190, 200)
      pesan.Text = "ICEPIPE — SCRIPT GAGAL LOAD\n" .. teks .. "\n(Screenshot pesan ini lalu kirim ke asisten)"
      pesan.Parent = kotak
      task.delay(20, function()
        pcall(function() errGui:Destroy() end)
      end)
    end
  end)
end)
if not __ICEPIPE_LOAD_OK__ then
  warn(TAG .. " Script GAGAL load — lihat error di console executor (di atas).")
end
