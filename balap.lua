--========================================================
--  SILAU RACE EXECUTOR V3.1 — ELEGANT EDITION
--  Revisi V3.1 (atas laporan: panel kosong + tampilan terlalu norak):
--   • FIX BUG: konten tab tidak muncul (kontenTabs tidak pernah didaftarkan)
--   • TEMA ELEGAN: charcoal gelap + emas champagne — tanpa pink/ungu neon,
--     stroke tipis statis (tanpa gradien berputar), tombol tenang
--   • ARENA NON-NEON: material Glass/Metal/SmoothPlastic, tanpa beam berputar,
--     tanpa orb, tanpa particle — tetap premium: cincin emas, kaca, papan catur
--   • TELEPORT SEKALI: teleport ke dalam tabung start cukup 1x saat SETUJU
--     (dihapus: tarik-balik otomatis berulang saat countdown)
--   • BIAR SEMUA BISA IKUT: undangan di-broadcast ulang otomatis tiap 8 detik
--     selama sesi terbuka, dan host langsung kirim data lintasan setiap ada
--     pemain baru SETUJU
--  Fitur inti V3:
--   • KIRIM UNDANGAN BALAP lewat chat server → semua client yang menjalankan
--     script ini menerima POP-UP undangan + notifikasi toast melayang
--   • SETUJU → otomatis TELEPORT ke titik START yang ditentukan host
--   • Sinkron penuh via protokol chat [SR3]: undangan (INV), keikutsertaan
--     (JOIN), data lintasan (DATA: finish + checkpoint), start serentak (GO),
--     hasil finis (FIN) dan reset sesi (END)
--   • Podium gabungan host: menerima waktu finis semua peserta lewat chat
--  Keybind: G = buka/tutup GUI   M = mulai countdown (host broadcast GO)
--           R = reset sesi (host broadcast END)
--  Catatan penting (client-side executor): teleport & arena dibangun lokal,
--  sinkronisasi antar pemain lewat chat server. Pemain LAIN harus menjalankan
--  script ini juga agar bisa menerima pop-up undangan, notifikasi, dan ikut
--  balapan; pemain tanpa script tetap melihat pesan undangan di chat.
--========================================================

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")
local Workspace        = game:GetService("Workspace")

if not RunService:IsClient() then
  warn("[SilauRace] GAGAL: harus jalan di CLIENT (executor).")
  return
end
if not game:IsLoaded() then
  game.Loaded:Wait()
end

local localPlayer = Players.LocalPlayer
if not localPlayer then
  for _ = 1, 100 do
    localPlayer = Players.LocalPlayer
    if localPlayer then break end
    task.wait(0.1)
  end
end
if not localPlayer then
  warn("[SilauRace] GAGAL: LocalPlayer belum ada.")
  return
end

local playerGui = localPlayer:WaitForChild("PlayerGui")

--// ================= KONFIGURASI =================
local CONFIG = {
  SAVE_FILE            = "silau_race_v3_coords.json",
  COUNTDOWN_SECONDS    = 3,      -- keybind M: 3-2-1-GO
  MAX_RACE_SECONDS     = 120,    -- batas waktu sebelum otomatis DNF
  TUBE_RADIUS          = 18,     -- radius lingkaran start (quarantine)
  TUBE_HEIGHT          = 22,
  TUBE_SEGMENTS        = 18,
  DEFAULT_FINISH_OFFSET = -150,  -- offset finis otomatis dari start
  MAX_CP_SYNC          = 10,     -- maks checkpoint ikut dikirim lewat chat
  INVITE_TTL           = 15,     -- pop-up undangan auto-tutup (detik)
  UI_LEBAR             = 350,
  UI_TINGGI            = 540,
}

-- Tema ELEGAN (revisi V3.1): charcoal gelap + emas champagne + putih lembut.
-- Tidak ada pink/ungu menyala, tidak ada neon — aksen tipis & tenang.
local Warna = {
  Ungu      = Color3.fromRGB(203, 178, 128), -- AKSEN UTAMA: emas champagne
  Ungu2     = Color3.fromRGB(164, 140, 98),  -- emas gelap
  UnguMuda  = Color3.fromRGB(72, 76, 88),    -- stroke netral
  Biru      = Color3.fromRGB(118, 128, 146), -- baja (sekunder)
  Biru2     = Color3.fromRGB(146, 155, 170), -- baja terang
  BiruMuda  = Color3.fromRGB(226, 229, 235), -- teks sekunder terang
  Hitam     = Color3.fromRGB(14, 15, 18),    -- outer panel
  Hitam2    = Color3.fromRGB(23, 25, 30),    -- header/footer/popup
  Putih     = Color3.fromRGB(240, 241, 244), -- teks utama
  PutihLap  = Color3.fromRGB(30, 32, 39),    -- bodi panel (gelap elegan)
  AbuMuda   = Color3.fromRGB(39, 42, 50),    -- item nonaktif
  AbuItem   = Color3.fromRGB(38, 41, 49),    -- kartu/baris
  TeksGelap = Color3.fromRGB(228, 230, 235), -- teks di panel gelap
  AbuTeks   = Color3.fromRGB(148, 154, 166), -- teks redup
  Merah     = Color3.fromRGB(176, 88, 88),   -- merah tembaga (lembut)
  Hijau     = Color3.fromRGB(106, 142, 116), -- hijau sage
  Hijau2    = Color3.fromRGB(92, 128, 104),  -- hijau sage gelap
  Kuning    = Color3.fromRGB(203, 178, 128), -- = emas (countdown/CP)
  Oranye    = Color3.fromRGB(186, 138, 88),  -- perunggu
  Gray      = Color3.fromRGB(128, 134, 146), -- perak
  Card2     = Color3.fromRGB(46, 50, 60),    -- kartu terang
  HijauAsli = Color3.fromRGB(88, 142, 104),  -- tombol SETUJU
}

-- [FONT] Montserrat + fallback legacy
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
      local fam = { judul = "rbxasset://fonts/families/Montserrat.json",
        bold = "rbxasset://fonts/families/Montserrat.json",
        semi = "rbxasset://fonts/families/Montserrat.json",
        med  = "rbxasset://fonts/families/Montserrat.json",
        reg  = "rbxasset://fonts/families/Montserrat.json" }
      local wts = { judul = Enum.FontWeight.Bold, bold = Enum.FontWeight.Bold,
        semi = Enum.FontWeight.SemiBold, med = Enum.FontWeight.Medium,
        reg = Enum.FontWeight.Regular }
      v = Font.new(fam[k], wts[k])
    else
      local legacy = { judul = Enum.Font.GothamBold, bold = Enum.Font.GothamBold,
        semi = Enum.Font.GothamSemibold, med = Enum.Font.GothamMedium,
        reg = Enum.Font.Gotham }
      v = legacy[k]
    end
    cache[k] = v
    return v
  end
end

-- [HELPER INSTANSI] buat(class, props, parent)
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

-- Ripple + hover (halus)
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

-- Stroke statis tipis (elegan, tanpa gradien berputar)
local function strokeAnim(frame, warna, thickness, radius)
  local st = buat("UIStroke", {
    Color = warna or Warna.Ungu,
    Thickness = thickness or 1,
    Transparency = 0.25,
  }, frame)
  return st
end

--// ================= SCREENGUI ROOT =================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SilauRaceV3UI"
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
pcall(function() table.insert(kandidatParent, playerGui) end)

for _, t in ipairs(kandidatParent) do
  pcall(function()
    local lama = t:FindFirstChild("SilauRaceV3UI")
    if lama then lama:Destroy() end
  end)
end
pcall(function()
  local lamaArena = Workspace:FindFirstChild("SilauRaceArenaV3")
  if lamaArena then lamaArena:Destroy() end
end)

local terpasang = false
for _, t in ipairs(kandidatParent) do
  local ok = pcall(function() screenGui.Parent = t end)
  if ok and screenGui.Parent == t then
    terpasang = true
    break
  end
end
if not terpasang then
  warn("[SilauRace] GAGAL: tidak bisa memasang GUI.")
  return
end

--// ================= TOAST NOTIFIKASI (elegan, kartu gelap) =================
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
local function toast(teks, aksen)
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
    TextColor3 = Warna.Putih,
    TextSize = 12,
    TextTransparency = 1,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Left,
  }, t)
  local tScale = buat("UIScale", {Scale = 0.6}, t)
  local ti = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
  tween(t,      ti, {BackgroundTransparency = 0.08})
  tween(tScale, ti, {Scale = 1})
  tween(st,  ti, {Transparency = 0.45})
  tween(dot, ti, {BackgroundTransparency = 0})
  tween(lb,  ti, {TextTransparency = 0})
  task.delay(2.8, function()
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

--// ================= SERIALISASI & AUTO-SAVE KOORDINAT =================
local function cframeToTable(cf)
  return { cf:GetComponents() }
end

local function tableToCFrame(t)
  if type(t) == "table" and #t == 12 then
    return CFrame.new(table.unpack(t))
  end
  return nil
end

local function canUseFileIO()
  return (typeof(writefile) == "function")
      and (typeof(readfile) == "function")
      and (typeof(isfile) == "function")
end

local savedStartCF = nil
local savedFinishCF = nil
local savedCheckpoints = {} -- array of CFrame

local function saveCoordinatesPersistent()
  local payload = {
    start = savedStartCF and cframeToTable(savedStartCF) or nil,
    finish = savedFinishCF and cframeToTable(savedFinishCF) or nil,
    checkpoints = {},
  }
  for _, cpCF in ipairs(savedCheckpoints) do
    table.insert(payload.checkpoints, cframeToTable(cpCF))
  end
  if canUseFileIO() then
    pcall(function()
      writefile(CONFIG.SAVE_FILE, HttpService:JSONEncode(payload))
    end)
  end
end

local function loadCoordinatesPersistent()
  if not canUseFileIO() then return end
  local ok, raw = pcall(function()
    if isfile(CONFIG.SAVE_FILE) then
      return readfile(CONFIG.SAVE_FILE)
    end
    return nil
  end)
  if ok and raw and raw ~= "" then
    local decOk, data = pcall(function()
      return HttpService:JSONDecode(raw)
    end)
    if decOk and type(data) == "table" then
      savedStartCF = tableToCFrame(data.start)
      savedFinishCF = tableToCFrame(data.finish)
      table.clear(savedCheckpoints)
      if type(data.checkpoints) == "table" then
        for _, item in ipairs(data.checkpoints) do
          local cp = tableToCFrame(item)
          if cp then table.insert(savedCheckpoints, cp) end
        end
      end
    end
  end
end

loadCoordinatesPersistent()

--// ================= STATE =================
local state = "IDLE"          -- IDLE | INVITING | COUNTDOWN | RACING | FINISHED
local raceStartTime = 0
local countdownToken = 0

local myRaceId = nil          -- id race yang KITA HOST (kirim undangan)
local inviteData = nil        -- undangan aktif yang diterima {id,user,disp,start}
local currentRaceId = nil     -- konteks race (host atau ikutan)
local raceTrack = { start = nil, finish = nil, checkpoints = {} }

local agreedPlayers = {}      -- [username] = displayName
local hasFinished = {}        -- [userId] = true
local finishUsers = {}        -- [username] = true (dedupe FIN chat)
local finishRecords = {}      -- { {displayName, username, time} }
local checkpointProgress = {} -- [userId] = nextIndex

local arenaFolder = Instance.new("Folder")
arenaFolder.Name = "SilauRaceArenaV3"
arenaFolder.Parent = Workspace

local startParts = {}    -- lingkaran start premium (non-dinding)
local tubeParts = {}     -- dinding quarantine
local markerParts = {}   -- garis start, CP, finish
local connections = {}
local spinConn = nil

local dataBuf = {}       -- chunk DATA chat
local dataTotal = nil

-- Forward declarations (diisi di bagian bawah file)
local buildStartZone, hapusStartZone, buildQuarantineTube, removeQuarantineTube
local buildMarkersAndSensors, clearTrackObjects
local refreshStatusText, updatePesertaLabel, renderPodium
local showInvitePopup, hideInvitePopup
local jalankanCountdown, resetLokal
local kirimUndangan, kirimData, mulaiBalapan, resetSesi
local setTabFn
local statusInfo, pesertaCard, countdownBox, countdownBoxStroke
local btnSetuju, btnTolak, invitePopup, inviteInfoLbl, inviteTimerLbl
local podiumCells

--// ================= CHAT: KIRIM (TextChatService + legacy fallback) =================
local function kirimChat(teks)
  local terkirim = false
  pcall(function()
    local tcs = game:GetService("TextChatService")
    local chans = tcs:FindFirstChild("TextChannels")
    local gen = chans and chans:FindFirstChild("RBXGeneral")
    if gen and gen:IsA("TextChannel") then
      task.spawn(function()
        pcall(function() gen:SendAsync(teks) end)
      end)
      terkirim = true
    end
  end)
  if not terkirim then
    pcall(function()
      local rs = game:GetService("ReplicatedStorage")
      local ev = rs:FindFirstChild("DefaultChatSystemChatEvents")
      local say = ev and ev:FindFirstChild("SayMessageRequest")
      if say then
        say:FireServer(teks, "All")
        terkirim = true
      end
    end)
  end
  return terkirim
end

local function kirimProtokol(teks)
  local ok = kirimChat(teks)
  if not ok then
    toast("Chat tidak tersedia — sinkron gagal", Warna.Merah)
  end
  return ok
end

-- Dedupe pesan (MessageReceived + Chatted bisa dobel)
local seenMsg = {}
local function seenRecently(key)
  local now = os.clock()
  local t = seenMsg[key]
  if t and (now - t) < 3 then return true end
  seenMsg[key] = now
  if math.random(1, 20) == 1 then
    for k, v in pairs(seenMsg) do
      if (now - v) > 10 then seenMsg[k] = nil end
    end
  end
  return false
end

--// ================= UI: ROOT + PANEL + HEADER (elegan) =================
local root = buat("Frame", {
  Name = "Root",
  Size = UDim2.fromOffset(CONFIG.UI_LEBAR, CONFIG.UI_TINGGI),
  Position = UDim2.new(0.5, 0, 0.10, 0),
  AnchorPoint = Vector2.new(0.5, 0),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  Visible = true,
}, screenGui)

local fitScale = buat("UIScale", {Scale = 1}, root)
local function fitPanel()
  local cam = Workspace.CurrentCamera
  local vp = cam and cam.ViewportSize
  if not vp or vp.X <= 0 or vp.Y <= 0 then return end
  local s = math.min(
    (vp.X - 16) / CONFIG.UI_LEBAR,
    (vp.Y * 0.90 - 6) / CONFIG.UI_TINGGI
  )
  fitScale.Scale = math.clamp(s, 0.45, 1.15)
end
do
  local camConn
  local function ikatKamera()
    if camConn then camConn:Disconnect() camConn = nil end
    local cam = Workspace.CurrentCamera
    if cam then
      camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(fitPanel)
      fitPanel()
    end
  end
  Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(ikatKamera)
  ikatKamera()
end

local outer = buat("Frame", {
  Size = UDim2.new(1, 0, 1, 0),
  BackgroundColor3 = Warna.Hitam,
  BorderSizePixel = 0,
}, root)
buat("UICorner", {CornerRadius = UDim.new(0, 16)}, outer)
strokeAnim(outer, Warna.UnguMuda, 1)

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

buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 12, 0, 0),
  Size = UDim2.new(1, -104, 1, 0),
  FontFace = fnt("judul"),
  Text = "SILAU RACE V3",
  TextColor3 = Warna.Ungu,
  TextSize = 18,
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
minBtn.MouseButton1Click:Connect(function()
  ripple(minBtn, Warna.Putih)
  root.Visible = not root.Visible
end)

local accent = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 1),
  Position = UDim2.new(0, 0, 0, 46),
  BorderSizePixel = 0,
  BackgroundColor3 = Warna.Ungu,
  BackgroundTransparency = 0.35,
}, panel)

-- Resize (tahan sudut kanan bawah)
do
  local resizeState = nil
  local h = buat("TextButton", {
    Name = "Resize_KananBawah", AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, 0, 1, 0),
    Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1,
    BorderSizePixel = 0, Text = "⤢",
    TextColor3 = Warna.Ungu2, TextSize = 18, ZIndex = 20, AutoButtonColor = false,
  }, root)
  h.MouseButton1Down:Connect(function()
    resizeState = { start = UserInputService:GetMouseLocation(), size = root.AbsoluteSize, pos = root.Position }
  end)
  h.MouseButton1Up:Connect(function() resizeState = nil end)
  UserInputService.InputChanged:Connect(function(input)
    if not resizeState or (input.UserInputType ~= Enum.UserInputType.MouseMovement
    and input.UserInputType ~= Enum.UserInputType.Touch) then return end
    local d = UserInputService:GetMouseLocation() - resizeState.start
    local w = math.clamp(resizeState.size.X + d.X, 300, 620)
    local hh = math.clamp(resizeState.size.Y + d.Y, 420, 900)
    local dx = (w - resizeState.size.X) * 0.5
    local dy = (hh - resizeState.size.Y) * 0.5
    root.Size = UDim2.fromOffset(w, hh)
    root.Position = UDim2.new(resizeState.pos.X.Scale, resizeState.pos.X.Offset + dx,
      resizeState.pos.Y.Scale, resizeState.pos.Y.Offset + dy)
  end)
  UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then resizeState = nil end
  end)
end

--// ================= TAB BAR (BALAPAN | PODIUM | INFO) =================
local tabBtns = {}
local kontenTabs = {}
local tabLabels = { "BALAPAN", "PODIUM", "INFO" }

setTabFn = function(n)
  for i, t in ipairs(tabBtns) do
    local aktif = (i == n)
    t.BackgroundColor3 = aktif and Warna.Ungu or Warna.AbuMuda
    t.TextColor3 = aktif and Warna.Hitam or Warna.AbuTeks
  end
  for i, k in ipairs(kontenTabs) do
    k.Visible = (i == n)
  end
end

for i, lbl in ipairs(tabLabels) do
  local tab = buat("TextButton", {
    Size = UDim2.new(1 / #tabLabels, -4, 0, 24),
    Position = UDim2.new((i - 1) * (1 / #tabLabels), 2, 0, 50),
    BackgroundColor3 = (i == 1) and Warna.Ungu or Warna.AbuMuda,
    BorderSizePixel = 0,
    FontFace = fnt("bold"),
    Text = lbl,
    TextWrapped = true,
    TextColor3 = (i == 1) and Warna.Hitam or Warna.AbuTeks,
    TextScaled = true,
    AutoButtonColor = false,
  }, panel)
  buat("UICorner", {CornerRadius = UDim.new(0, 6)}, tab)
  buat("UITextSizeConstraint", {MaxTextSize = 11}, tab)
  efekTombol(tab, 1.04)
  table.insert(tabBtns, tab)
end
for i, t in ipairs(tabBtns) do
  local idx = i
  t.MouseButton1Click:Connect(function()
    ripple(t, Warna.Putih)
    setTabFn(idx)
  end)
end

-- Helper konten tab
local orderCounter = 0
local function nextOrder()
  orderCounter += 1
  return orderCounter
end

local function buatKontenTab()
  local konten = buat("Frame", {
    Position = UDim2.new(0, 0, 0, 80),
    Size = UDim2.new(1, 0, 1, -110),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
  }, panel)
  -- PENTING: daftarkan konten agar setTabFn bisa menampilkannya (bug V3.0)
  table.insert(kontenTabs, konten)
  local scroll = buat("ScrollingFrame", {
    Position = UDim2.new(0, 12, 0, 2),
    Size = UDim2.new(1, -24, 1, -6),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Warna.Ungu,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
  }, konten)
  buat("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)
  return konten, scroll
end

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

-- Teks gelap di atas tombol terang (emas), teks putih di atas tombol gelap
local function teksUntukLatar(bg)
  local l = 0.2126 * bg.R + 0.7152 * bg.G + 0.0722 * bg.B
  return (l > 0.55) and Warna.Hitam or Warna.Putih
end

local function buatActionRow(parent, text, color, callback)
  local btn = buat("TextButton", {
    BackgroundColor3 = color,
    Size = UDim2.new(1, 0, 0, 30),
    LayoutOrder = nextOrder(),
    FontFace = fnt("bold"),
    TextSize = 13,
    TextColor3 = teksUntukLatar(color),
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

-- Grid 2 tombol sejajar
local function buatGrid2(parent, teksL, warnaL, cbL, teksR, warnaR, cbR)
  local holder = buat("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 30),
    LayoutOrder = nextOrder(),
  }, parent)
  local bl = buat("TextButton", {
    BackgroundColor3 = warnaL,
    Size = UDim2.new(0.5, -3, 1, 0),
    FontFace = fnt("bold"),
    TextSize = 12,
    TextColor3 = teksUntukLatar(warnaL),
    Text = teksL,
    AutoButtonColor = false,
  }, holder)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, bl)
  bl.MouseButton1Click:Connect(function()
    ripple(bl, Warna.Putih)
    cbL()
  end)
  efekTombol(bl, 1.03)
  local br = buat("TextButton", {
    BackgroundColor3 = warnaR,
    Size = UDim2.new(0.5, -3, 1, 0),
    Position = UDim2.new(0.5, 3, 0, 0),
    FontFace = fnt("bold"),
    TextSize = 12,
    TextColor3 = teksUntukLatar(warnaR),
    Text = teksR,
    AutoButtonColor = false,
  }, holder)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, br)
  br.MouseButton1Click:Connect(function()
    ripple(br, Warna.Putih)
    cbR()
  end)
  efekTombol(br, 1.03)
end

-- ===== TAB 1: BALAPAN =====
local kontenBalapan, scrollBalapan = buatKontenTab()
statusInfo = buatInfoCard(scrollBalapan, "Status: IDLE • Start: AUTO • Finis: AUTO • CP: 0 • Save: " .. (canUseFileIO() and "FILE" or "SESSION"))

buatHeader(scrollBalapan, "Lintasan")
buatGrid2(scrollBalapan,
  "SET START", Warna.Ungu, function()
    local char = localPlayer.Character
    local rootPart = char and char:FindFirstChild("HumanoidRootPart")
    if rootPart then
      savedStartCF = rootPart.CFrame
      if not savedFinishCF then
        savedFinishCF = savedStartCF * CFrame.new(0, 0, CONFIG.DEFAULT_FINISH_OFFSET)
      end
      saveCoordinatesPersistent()
      refreshStatusText()
      toast("Titik start disimpan (auto-save)", Warna.Ungu)
    else
      toast("Karakter belum siap", Warna.Merah)
    end
  end,
  "SET FINIS", Warna.Biru, function()
    local char = localPlayer.Character
    local rootPart = char and char:FindFirstChild("HumanoidRootPart")
    if rootPart then
      savedFinishCF = rootPart.CFrame
      if not savedStartCF then
        savedStartCF = rootPart.CFrame * CFrame.new(0, 0, -CONFIG.DEFAULT_FINISH_OFFSET)
      end
      saveCoordinatesPersistent()
      refreshStatusText()
      toast("Titik finis disimpan (auto-save)", Warna.Biru)
    else
      toast("Karakter belum siap", Warna.Merah)
    end
  end)
buatGrid2(scrollBalapan,
  "+ CHECKPOINT", Warna.Hijau2, function()
    local char = localPlayer.Character
    local rootPart = char and char:FindFirstChild("HumanoidRootPart")
    if rootPart then
      table.insert(savedCheckpoints, rootPart.CFrame)
      saveCoordinatesPersistent()
      refreshStatusText()
      toast("Checkpoint #" .. #savedCheckpoints .. " ditambahkan", Warna.Hijau2)
    else
      toast("Karakter belum siap", Warna.Merah)
    end
  end,
  "HAPUS CP", Warna.Merah, function()
    table.clear(savedCheckpoints)
    saveCoordinatesPersistent()
    refreshStatusText()
    toast("Semua checkpoint dihapus", Warna.Merah)
  end)

buatHeader(scrollBalapan, "Sesi Balapan (Undangan + Teleport)")
buatActionRow(scrollBalapan, "BROADCAST UNDANGAN BALAP", Warna.Ungu, function()
  if kirimUndangan then kirimUndangan() end
end)
buatGrid2(scrollBalapan,
  "COUNTDOWN [M]", Warna.Oranye, function()
    if mulaiBalapan then mulaiBalapan() end
  end,
  "RESET [R]", Warna.Merah, function()
    if resetSesi then resetSesi() end
  end)

buatHeader(scrollBalapan, "Peserta")
pesertaCard = buatInfoCard(scrollBalapan, "Peserta (1): " .. localPlayer.DisplayName)

-- ===== TAB 2: PODIUM =====
local kontenPodium, scrollPodium = buatKontenTab()
buatHeader(scrollPodium, "Podium Resmi (Top 1-3)")

local podiumCols = {
  { text = "Rank", x = 0.00, w = 0.14 },
  { text = "Nama", x = 0.14, w = 0.28 },
  { text = "Username", x = 0.42, w = 0.24 },
  { text = "Waktu", x = 0.66, w = 0.17 },
  { text = "Selisih", x = 0.83, w = 0.17 },
}

local headerRow = buat("Frame", {
  BackgroundColor3 = Warna.Hitam2,
  Size = UDim2.new(1, 0, 0, 28),
  LayoutOrder = nextOrder(),
}, scrollPodium)
buat("UICorner", {CornerRadius = UDim.new(0, 8)}, headerRow)
for _, c in ipairs(podiumCols) do
  buat("TextLabel", {
    Size = UDim2.new(c.w, -6, 1, 0),
    Position = UDim2.new(c.x, 3, 0, 0),
    BackgroundTransparency = 1,
    TextColor3 = Warna.BiruMuda,
    FontFace = fnt("bold"),
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = c.text,
  }, headerRow)
end

podiumCells = {}
local rankStyles = {
  { stroke = Warna.Kuning, medal = "🥇 1" },
  { stroke = Warna.Gray,   medal = "🥈 2" },
  { stroke = Warna.Oranye, medal = "🥉 3" },
}
for rank = 1, 3 do
  local row = buat("Frame", {
    BackgroundColor3 = Warna.AbuItem,
    Size = UDim2.new(1, 0, 0, 36),
    LayoutOrder = nextOrder(),
  }, scrollPodium)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
  buat("UIStroke", {Color = rankStyles[rank].stroke, Thickness = 1, Transparency = 0.3}, row)
  local cells = {}
  for ci, c in ipairs(podiumCols) do
    local cell = buat("TextLabel", {
      Size = UDim2.new(c.w, -6, 1, 0),
      Position = UDim2.new(c.x, 3, 0, 0),
      BackgroundTransparency = 1,
      TextColor3 = (ci == 1) and Warna.TeksGelap or Warna.TeksGelap,
      FontFace = fnt("semi"),
      TextSize = 12,
      TextTruncate = Enum.TextTruncate.AtEnd,
      TextXAlignment = Enum.TextXAlignment.Left,
      Text = (ci == 1) and rankStyles[rank].medal or "-",
    }, row)
    cells[ci] = cell
  end
  podiumCells[rank] = cells
end

-- ===== TAB 3: INFO =====
local kontenInfo, scrollInfo = buatKontenTab()
buatHeader(scrollInfo, "Kontrol")
buatInfoCard(scrollInfo,
  "• G = buka/tutup menu • M = mulai countdown (host broadcast GO)\n"
  .. "• R = reset sesi (host broadcast END ke semua peserta)\n"
  .. "• SET START / SET FINIS / + CHECKPOINT — otomatis tersimpan (writefile)\n"
  .. "• BROADCAST UNDANGAN — kirim undangan balap ke SEMUA pemain di server\n"
  .. "• Undangan diulang otomatis tiap 8 detik selama sesi terbuka, jadi\n"
  .. "  pemain yang baru buka script tetap dapat popup")

buatHeader(scrollInfo, "Cara Kerja Undangan + Teleport")
buatInfoCard(scrollInfo,
  "1. Host tekan BROADCAST UNDANGAN → posisi start dikirim lewat chat\n"
  .. "2. Pemain lain (yang menjalankan script ini) menerima POP-UP undangan\n"
  .. "     + notifikasi toast di kanan atas\n"
  .. "3. Pemain tekan SETUJU → TELEPORT SEKALI ke dalam tabung start host\n"
  .. "4. Host tekan M → semua peserta countdown 3-2-1-GO bersamaan\n"
  .. "5. Finis tercatat otomatis & dikirim ke host → podium gabungan top 3\n"
  .. "Catatan: pemain tanpa script hanya melihat pesan undangan di chat")

buatHeader(scrollInfo, "Visual Elegan")
buatInfoCard(scrollInfo,
  "• Lingkaran start: dinding kaca transparan + cincin emas lantai & atas\n"
  .. "     + disc kaca halus + tulisan START di lantai (tanpa neon)\n"
  .. "• Garis start: papan catur hitam-putih + rel emas tipis + billboard START\n"
  .. "• Finish: papan catur + 2 pilar emas metalik + banner FINISH kaca\n"
  .. "• Checkpoint: gerbang baja + palang emas + billboard nomor CP")

--// ================= FOOTER DRAG + BRACKET POJOK =================
do
  local footer = buat("Frame", {
    Size = UDim2.new(1, 0, 0, 30),
    Position = UDim2.new(0, 0, 1, -30),
    BackgroundColor3 = Warna.Hitam2,
    BorderSizePixel = 0,
  }, panel)
  buat("UICorner", {CornerRadius = UDim.new(0, 11)}, footer)
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -20, 1, 0),
    Position = UDim2.new(0, 10, 0, 0),
    FontFace = fnt("semi"),
    TextSize = 11,
    TextColor3 = Warna.AbuTeks,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Elegant Edition • [G] menu • [M] GO • [R] reset",
  }, footer)

  -- Drag dari header & footer
  local function buatDraggable(handle)
    local dragging, dragStart, startPos = false, nil, nil
    handle.InputBegan:Connect(function(input)
      if input.UserInputType == Enum.UserInputType.MouseButton1
      or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, input.Position, root.Position
      end
    end)
    handle.InputEnded:Connect(function(input)
      if input.UserInputType == Enum.UserInputType.MouseButton1
      or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
      end
    end)
    UserInputService.InputChanged:Connect(function(input)
      if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
      or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        root.Position = UDim2.new(
          startPos.X.Scale, math.round(startPos.X.Offset + delta.X),
          startPos.Y.Scale, math.round(startPos.Y.Offset + delta.Y)
        )
      end
    end)
  end
  buatDraggable(header)
  buatDraggable(footer)

  -- Bracket pojok tipis
  local function bracket(ax, ay, px, py, warna)
    buat("Frame", {AnchorPoint = Vector2.new(ax, ay),
      Position = UDim2.new(px, ax == 1 and -8 or 8, py, ay == 1 and -8 or 8),
      Size = UDim2.fromOffset(14, 3), BackgroundColor3 = warna, BorderSizePixel = 0, ZIndex = 3}, outer)
    buat("Frame", {AnchorPoint = Vector2.new(ax, ay),
      Position = UDim2.new(px, ax == 1 and -3 or 3, py, ay == 1 and -3 or 3),
      Size = UDim2.fromOffset(3, 14), BackgroundColor3 = warna, BorderSizePixel = 0, ZIndex = 3}, outer)
  end
  bracket(0, 0, 0, 0, Warna.Ungu2)
  bracket(1, 0, 1, 0, Warna.Biru2)
  bracket(0, 1, 0, 1, Warna.Biru2)
  bracket(1, 1, 1, 1, Warna.Ungu2)
end

--// ================= POP-UP UNDANGAN (elegan) =================
invitePopup = buat("Frame", {
  Name = "InvitePopup",
  AnchorPoint = Vector2.new(0.5, 0.5),
  Position = UDim2.new(0.5, 0, 0.35, 0),
  Size = UDim2.fromOffset(420, 190),
  BackgroundColor3 = Warna.Hitam,
  BorderSizePixel = 0,
  Visible = false,
  ZIndex = 900,
}, screenGui)
buat("UICorner", {CornerRadius = UDim.new(0, 16)}, invitePopup)
strokeAnim(invitePopup, Warna.Ungu, 1)

local popupInner = buat("Frame", {
  Size = UDim2.new(1, -10, 1, -10),
  Position = UDim2.new(0, 5, 0, 5),
  BackgroundColor3 = Warna.PutihLap,
  BorderSizePixel = 0,
  ZIndex = 901,
}, invitePopup)
buat("UICorner", {CornerRadius = UDim.new(0, 11)}, popupInner)

buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 14, 0, 8),
  Size = UDim2.new(1, -28, 0, 28),
  FontFace = fnt("judul"),
  Text = "UNDANGAN BALAP",
  TextColor3 = Warna.Ungu,
  TextSize = 18,
  TextXAlignment = Enum.TextXAlignment.Left,
  ZIndex = 902,
}, popupInner)

inviteInfoLbl = buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 14, 0, 40),
  Size = UDim2.new(1, -28, 0, 70),
  FontFace = fnt("med"),
  Text = "Host: -\nSetuju untuk TELEPORT otomatis ke titik Start?",
  TextColor3 = Warna.TeksGelap,
  TextSize = 14,
  TextWrapped = true,
  TextXAlignment = Enum.TextXAlignment.Left,
  TextYAlignment = Enum.TextYAlignment.Top,
  ZIndex = 902,
}, popupInner)

inviteTimerLbl = buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 14, 0, 110),
  Size = UDim2.new(1, -28, 0, 16),
  FontFace = fnt("semi"),
  Text = "",
  TextColor3 = Warna.AbuTeks,
  TextSize = 11,
  TextXAlignment = Enum.TextXAlignment.Left,
  ZIndex = 902,
}, popupInner)

btnSetuju = buat("TextButton", {
  Size = UDim2.fromOffset(170, 40),
  Position = UDim2.new(0, 18, 1, -52),
  BackgroundColor3 = Warna.HijauAsli,
  FontFace = fnt("bold"),
  TextSize = 15,
  TextColor3 = Warna.Putih,
  Text = "SETUJU",
  AutoButtonColor = false,
  ZIndex = 902,
}, popupInner)
buat("UICorner", {CornerRadius = UDim.new(0, 10)}, btnSetuju)
buat("UIStroke", {Color = Warna.HijauAsli, Thickness = 1, Transparency = 0.4}, btnSetuju)
efekTombol(btnSetuju, 1.04)

btnTolak = buat("TextButton", {
  Size = UDim2.fromOffset(170, 40),
  Position = UDim2.new(1, -188, 1, -52),
  BackgroundColor3 = Warna.Merah,
  FontFace = fnt("bold"),
  TextSize = 15,
  TextColor3 = Warna.Putih,
  Text = "TOLAK",
  AutoButtonColor = false,
  ZIndex = 902,
}, popupInner)
buat("UICorner", {CornerRadius = UDim.new(0, 10)}, btnTolak)
buat("UIStroke", {Color = Warna.Merah, Thickness = 1, Transparency = 0.4}, btnTolak)
efekTombol(btnTolak, 1.04)

local invitePopupScale = buat("UIScale", {Scale = 1}, invitePopup)

--// ================= KOTAK COUNTDOWN (elegan) =================
countdownBox = buat("TextLabel", {
  Name = "CountdownBox",
  AnchorPoint = Vector2.new(0.5, 0.5),
  Position = UDim2.new(0.5, 0, 0.22, 0),
  Size = UDim2.fromOffset(300, 120),
  BackgroundColor3 = Warna.Hitam,
  BackgroundTransparency = 0.08,
  BorderSizePixel = 0,
  TextColor3 = Warna.Kuning,
  FontFace = fnt("judul"),
  TextSize = 64,
  Text = "",
  Visible = false,
  ZIndex = 910,
}, screenGui)
buat("UICorner", {CornerRadius = UDim.new(0, 16)}, countdownBox)
countdownBoxStroke = strokeAnim(countdownBox, Warna.Ungu, 1)

--// ================= PROTOKOL CHAT [SR3] =================
local TAG = "[SR3]"

local function splitPipes(s)
  local out = {}
  local i = 1
  while true do
    local j = s:find("|", i, true)
    if not j then
      out[#out + 1] = s:sub(i)
      break
    end
    out[#out + 1] = s:sub(i, j - 1)
    i = j + 1
  end
  return out
end

-- CFrame <-> teks ringkas "x,y,z,yaw"
local function cfToData(cf)
  local p = cf.Position
  local lv = cf.LookVector
  local yaw = math.deg(math.atan2(-lv.X, -lv.Z))
  return string.format("%.1f,%.1f,%.1f,%.1f", p.X, p.Y, p.Z, yaw)
end

local function dataToCF(s)
  local x, y, z, yaw = s:match("^([%-%d%.]+),([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)$")
  local nx, ny, nz, nyaw = tonumber(x), tonumber(y), tonumber(z), tonumber(yaw)
  if not (nx and ny and nz and nyaw) then return nil end
  return CFrame.new(nx, ny, nz) * CFrame.Angles(0, math.rad(nyaw), 0)
end

--// ================= ARENA PREMIUM =================
local function destroyList(list)
  for _, p in ipairs(list) do
    if p and p.Parent then p:Destroy() end
  end
  table.clear(list)
end

local function ensureStartAndFinish()
  if not savedStartCF then
    local char = localPlayer.Character
    local rootPart = char and char:FindFirstChild("HumanoidRootPart")
    savedStartCF = rootPart and rootPart.CFrame or CFrame.new(0, 5, 0)
  end
  if not savedFinishCF then
    savedFinishCF = savedStartCF * CFrame.new(0, 0, CONFIG.DEFAULT_FINISH_OFFSET)
  end
  saveCoordinatesPersistent()
end

local function dapatkanCPLintasan()
  if raceTrack.start then return raceTrack.checkpoints end
  return savedCheckpoints
end

-- Dinding quarantine elegan: kaca bening + garis emas tipis di atas
buildQuarantineTube = function(centerCF)
  destroyList(tubeParts)
  local radius = CONFIG.TUBE_RADIUS
  local height = CONFIG.TUBE_HEIGHT
  local segs = CONFIG.TUBE_SEGMENTS
  local segW = (2 * math.pi * radius / segs) + 0.7
  for i = 1, segs do
    local ang = (i - 1) * (2 * math.pi / segs)
    local wall = buat("Part", {
      Name = "StartTube_" .. i,
      Size = Vector3.new(segW, height, 1.2),
      Anchored = true,
      CanCollide = true,
      Transparency = 0.55,
      Material = Enum.Material.Glass,
      Color = Warna.BiruMuda,
      Reflectance = 0.08,
      CFrame = centerCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, height / 2 - 2, -radius),
    }, arenaFolder)
    table.insert(tubeParts, wall)
  end
  -- Rel emas tipis atas & bawah (metal, bukan neon)
  local ringSegs = 24
  local rTop = radius + 0.4
  local ringW = (2 * math.pi * rTop / ringSegs) + 0.3
  for _, tinggi in ipairs({ 0.4, height - 2.4 }) do
    for i = 1, ringSegs do
      local ang = (i - 1) * (2 * math.pi / ringSegs)
      local blk = buat("Part", {
        Name = "TubeRing_" .. i,
        Size = Vector3.new(ringW, 0.45, 0.8),
        Anchored = true,
        CanCollide = false,
        Material = Enum.Material.Metal,
        Color = Warna.Kuning,
        Reflectance = 0.12,
        CFrame = centerCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, tinggi, -rTop),
      }, arenaFolder)
      table.insert(tubeParts, blk)
    end
  end
end

removeQuarantineTube = function()
  destroyList(tubeParts)
end

-- Lingkaran start ELEGAN: disc kaca halus + cincin emas metal + tiang tengah
-- tipis + tulisan START di lantai — tanpa neon, tanpa animasi berlebihan
buildStartZone = function(centerCF)
  hapusStartZone()
  local radius = CONFIG.TUBE_RADIUS

  -- Disc kaca halus di lantai
  local disc = buat("Part", {
    Name = "StartGlassDisc",
    Shape = Enum.PartType.Cylinder,
    Size = Vector3.new(0.4, radius * 2 + 8, radius * 2 + 8),
    Anchored = true,
    CanCollide = false,
    Material = Enum.Material.Glass,
    Color = Warna.BiruMuda,
    Transparency = 0.78,
    Reflectance = 0.05,
    CFrame = centerCF * CFrame.new(0, 0.15, 0) * CFrame.Angles(0, 0, math.rad(90)),
  }, arenaFolder)
  table.insert(startParts, disc)

  -- Cincin emas metal di tepi lantai
  local ringSegs = 28
  local rRing = radius + 1.6
  local ringSegW = (2 * math.pi * rRing / ringSegs) + 0.4
  for i = 1, ringSegs do
    local ang = (i - 1) * (2 * math.pi / ringSegs)
    local blk = buat("Part", {
      Name = "StartFloorRing_" .. i,
      Size = Vector3.new(ringSegW, 0.3, 1.1),
      Anchored = true,
      CanCollide = false,
      Material = Enum.Material.Metal,
      Color = (i % 2 == 0) and Warna.Kuning or Warna.Ungu2,
      Reflectance = 0.12,
      CFrame = centerCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0.4, -rRing),
    }, arenaFolder)
    table.insert(startParts, blk)
  end

  -- Tiang tengah tipis dengan penanda emas (statis, elegan)
  local tiang = buat("Part", {
    Name = "StartPole",
    Shape = Enum.PartType.Cylinder,
    Size = Vector3.new(CONFIG.TUBE_HEIGHT - 4, 0.7, 0.7),
    Anchored = true,
    CanCollide = false,
    Material = Enum.Material.Metal,
    Color = Warna.Ungu2,
    Reflectance = 0.15,
    CFrame = centerCF * CFrame.new(0, (CONFIG.TUBE_HEIGHT - 4) / 2, 0) * CFrame.Angles(0, 0, math.rad(90)),
  }, arenaFolder)
  table.insert(startParts, tiang)
  local penanda = buat("Part", {
    Name = "StartMark",
    Size = Vector3.new(1.6, 1.6, 1.6),
    Anchored = true,
    CanCollide = false,
    Material = Enum.Material.Metal,
    Color = Warna.Kuning,
    Reflectance = 0.2,
    CFrame = centerCF * CFrame.new(0, CONFIG.TUBE_HEIGHT - 3, 0) * CFrame.Angles(0, math.rad(45), 0),
  }, arenaFolder)
  table.insert(startParts, penanda)

  -- Tulisan START di lantai (SurfaceGui, putih lembut)
  local teksPlate = buat("Part", {
    Name = "StartFloorText",
    Size = Vector3.new(radius * 1.4, 0.2, 10),
    Anchored = true,
    CanCollide = false,
    Transparency = 1,
    CFrame = centerCF * CFrame.Angles(0, math.rad(180), 0) * CFrame.new(0, 0.6, 6),
  }, arenaFolder)
  table.insert(startParts, teksPlate)
  local sg = buat("SurfaceGui", {
    Face = Enum.NormalId.Top,
    SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
    PixelsPerStud = 40,
    LightInfluence = 0,
    Brightness = 1.2,
  }, teksPlate)
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    FontFace = fnt("judul"),
    Text = "START",
    TextColor3 = Warna.Putih,
    TextTransparency = 0.25,
    TextScaled = true,
  }, sg)
end

hapusStartZone = function()
  if spinConn then spinConn:Disconnect() spinConn = nil end
  destroyList(startParts)
end

-- Garis start ELEGAN: papan catur + rel emas tipis + billboard START
local function buildStartLine(startCF)
  local lineCF = startCF * CFrame.new(0, 0, -(CONFIG.TUBE_RADIUS + 2))
  local baseY = -2.65
  local cols = 13
  local cellW = 3

  for row = 1, 2 do
    for col = 1, cols do
      local putih = ((row + col) % 2 == 0)
      local blk = buat("Part", {
        Name = "StartChecker_" .. row .. "_" .. col,
        Size = Vector3.new(cellW, 0.25, 2.2),
        Anchored = true,
        CanCollide = false,
        Material = Enum.Material.SmoothPlastic,
        Color = putih and Warna.BiruMuda or Warna.Hitam,
        CFrame = lineCF * CFrame.new((col - (cols + 1) / 2) * cellW, baseY, (row - 1.5) * 2.2),
      }, arenaFolder)
      table.insert(markerParts, blk)
    end
  end

  -- Rel emas tipis di kedua sisi garis
  for side = -1, 1, 2 do
    local rail = buat("Part", {
      Name = "StartRail" .. (side < 0 and "Kiri" or "Kanan"),
      Size = Vector3.new(0.6, 0.35, 6),
      Anchored = true,
      CanCollide = false,
      Material = Enum.Material.Metal,
      Color = Warna.Kuning,
      Reflectance = 0.15,
      CFrame = lineCF * CFrame.new(side * (cols * cellW / 2 + 1.2), baseY + 0.2, 0),
    }, arenaFolder)
    table.insert(markerParts, rail)
  end

  local anchor = buat("Part", {
    Name = "StartBillboardAnchor",
    Size = Vector3.new(0.5, 0.5, 0.5),
    Anchored = true,
    CanCollide = false,
    Transparency = 1,
    CFrame = lineCF * CFrame.new(0, baseY + 6, 0),
  }, arenaFolder)
  table.insert(markerParts, anchor)
  local bb = buat("BillboardGui", {
    Size = UDim2.fromOffset(220, 52),
    AlwaysOnTop = true,
    MaxDistance = 300,
  }, anchor)
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    FontFace = fnt("judul"),
    Text = "START",
    TextColor3 = Warna.Putih,
    TextScaled = true,
    TextStrokeColor3 = Warna.Hitam,
    TextStrokeTransparency = 0.45,
  }, bb)
end

-- Gerbang checkpoint ELEGAN: sensor kaca emas + post baja + palang emas
local function buildCheckpointGate(cpCF, idx)
  local sensor = buat("Part", {
    Name = "CheckpointSensor_" .. idx,
    Size = Vector3.new(16, 12, 4),
    Anchored = true,
    CanCollide = false,
    Transparency = 0.82,
    Material = Enum.Material.Glass,
    Color = Warna.Kuning,
    CFrame = cpCF,
  }, arenaFolder)
  table.insert(markerParts, sensor)

  for side = -1, 1, 2 do
    local post = buat("Part", {
      Name = "CheckpointPost_" .. idx .. "_" .. (side < 0 and "L" or "R"),
      Size = Vector3.new(1.1, 12, 1.1),
      Anchored = true,
      CanCollide = false,
      Material = Enum.Material.Metal,
      Color = Warna.Biru,
      Reflectance = 0.12,
      CFrame = cpCF * CFrame.new(side * 8, 0, 0),
    }, arenaFolder)
    table.insert(markerParts, post)
  end

  local top = buat("Part", {
    Name = "CheckpointTop_" .. idx,
    Size = Vector3.new(17.2, 0.9, 1.0),
    Anchored = true,
    CanCollide = false,
    Material = Enum.Material.Metal,
    Color = Warna.Kuning,
    Reflectance = 0.15,
    CFrame = cpCF * CFrame.new(0, 6, 0),
  }, arenaFolder)
  table.insert(markerParts, top)

  local anchor = buat("Part", {
    Name = "CheckpointBillboardAnchor_" .. idx,
    Size = Vector3.new(0.5, 0.5, 0.5),
    Anchored = true,
    CanCollide = false,
    Transparency = 1,
    CFrame = cpCF * CFrame.new(0, 8.5, 0),
  }, arenaFolder)
  table.insert(markerParts, anchor)
  local bb = buat("BillboardGui", {
    Size = UDim2.fromOffset(120, 36),
    AlwaysOnTop = true,
    MaxDistance = 250,
  }, anchor)
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    FontFace = fnt("bold"),
    Text = "CP " .. idx,
    TextColor3 = Warna.Putih,
    TextScaled = true,
    TextStrokeColor3 = Warna.Hitam,
    TextStrokeTransparency = 0.45,
  }, bb)

  local cpConn = sensor.Touched:Connect(function(hit)
    if state ~= "RACING" then return end
    local plr = Players:GetPlayerFromCharacter(hit.Parent)
    if plr ~= localPlayer then return end
    local expected = checkpointProgress[plr.UserId] or 1
    if idx == expected then
      checkpointProgress[plr.UserId] = expected + 1
      toast("Checkpoint " .. idx .. " terlewati", Warna.Kuning)
    end
  end)
  table.insert(connections, cpConn)
end

-- Finish ELEGAN: sensor + papan catur + pilar emas metalik + banner kaca
local function buildFinishZone(finCF)
  local cols = 10
  local cellW = 3
  local baseY = -2.65

  local sensor = buat("Part", {
    Name = "FinishSensor",
    Size = Vector3.new(cols * cellW + 6, 14, 4),
    Anchored = true,
    CanCollide = false,
    Transparency = 1,
    CFrame = finCF,
  }, arenaFolder)
  table.insert(markerParts, sensor)

  for row = 1, 2 do
    for col = 1, cols do
      local putih = ((row + col) % 2 == 0)
      local blk = buat("Part", {
        Name = "FinishChecker_" .. row .. "_" .. col,
        Size = Vector3.new(cellW, 0.25, 2.2),
        Anchored = true,
        CanCollide = false,
        Material = Enum.Material.SmoothPlastic,
        Color = putih and Warna.BiruMuda or Warna.Hitam,
        CFrame = finCF * CFrame.new((col - (cols + 1) / 2) * cellW, baseY, (row - 1.5) * 2.2),
      }, arenaFolder)
      table.insert(markerParts, blk)
    end
  end

  -- Alas kaca halus di bawah finis
  local disc = buat("Part", {
    Name = "FinishGlassPad",
    Size = Vector3.new(cols * cellW + 8, 0.3, 12),
    Anchored = true,
    CanCollide = false,
    Material = Enum.Material.Glass,
    Color = Warna.BiruMuda,
    Transparency = 0.8,
    Reflectance = 0.05,
    CFrame = finCF * CFrame.new(0, 0.35, 0),
  }, arenaFolder)
  table.insert(markerParts, disc)

  -- Dua pilar emas metalik (statis, tanpa sparkles)
  for side = -1, 1, 2 do
    local pillar = buat("Part", {
      Name = "FinishPillar" .. (side < 0 and "Kiri" or "Kanan"),
      Size = Vector3.new(1.6, 16, 1.6),
      Anchored = true,
      CanCollide = false,
      Material = Enum.Material.Metal,
      Color = Warna.Kuning,
      Reflectance = 0.18,
      CFrame = finCF * CFrame.new(side * (cols * cellW / 2 + 2), baseY + 8, 0),
    }, arenaFolder)
    table.insert(markerParts, pillar)
    -- puncak pilar: kubus emas kecil
    local cap = buat("Part", {
      Name = "FinishPillarCap" .. (side < 0 and "Kiri" or "Kanan"),
      Size = Vector3.new(2.1, 2.1, 2.1),
      Anchored = true,
      CanCollide = false,
      Material = Enum.Material.Metal,
      Color = Warna.Ungu2,
      Reflectance = 0.2,
      CFrame = finCF * CFrame.new(side * (cols * cellW / 2 + 2), baseY + 16.8, 0) * CFrame.Angles(0, math.rad(45), 0),
    }, arenaFolder)
    table.insert(markerParts, cap)
  end

  -- Banner FINISH kaca (bukan neon)
  local banner = buat("Part", {
    Name = "FinishBanner",
    Size = Vector3.new(cols * cellW + 8, 2.4, 1),
    Anchored = true,
    CanCollide = false,
    Material = Enum.Material.Glass,
    Color = Warna.Kuning,
    Transparency = 0.35,
    Reflectance = 0.1,
    CFrame = finCF * CFrame.new(0, baseY + 17, 0),
  }, arenaFolder)
  table.insert(markerParts, banner)
  local bb = buat("BillboardGui", {
    Size = UDim2.fromOffset(300, 58),
    AlwaysOnTop = true,
    MaxDistance = 400,
  }, banner)
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    FontFace = fnt("judul"),
    Text = "FINISH",
    TextColor3 = Warna.Putih,
    TextScaled = true,
    TextStrokeColor3 = Warna.Hitam,
    TextStrokeTransparency = 0.4,
  }, bb)

  local finConn = sensor.Touched:Connect(function(hit)
    if state ~= "RACING" then return end
    local plr = Players:GetPlayerFromCharacter(hit.Parent)
    if plr ~= localPlayer or hasFinished[plr.UserId] then return end
    local requiredCP = #dapatkanCPLintasan()
    local passedCP = (checkpointProgress[plr.UserId] or 1) - 1
    if passedCP < requiredCP then return end

    hasFinished[plr.UserId] = true
    finishUsers[localPlayer.Name] = true
    local elapsed = os.clock() - raceStartTime
    table.insert(finishRecords, {
      displayName = localPlayer.DisplayName,
      username = localPlayer.Name,
      time = elapsed,
    })
    renderPodium()
    toast("KAMU FINISH! " .. string.format("%.2f", elapsed) .. "s", Warna.Biru)
    if currentRaceId then
      local ms = math.floor(elapsed * 1000 + 0.5)
      kirimProtokol(string.format("%sFIN|%s|%s|%s|%d",
        TAG, currentRaceId, localPlayer.Name, localPlayer.DisplayName, ms))
      task.delay(0.3, function()
        kirimChat("🏁 " .. localPlayer.DisplayName .. " FINISH! Waktu " .. string.format("%.2f", elapsed) .. "s")
      end)
    end
  end)
  table.insert(connections, finConn)
end

-- Tampilkan finish + CP saja (dipanggil saat data lintasan diterima)
local function buildLintasanTanpaStart()
  destroyList(markerParts)
  for _, conn in ipairs(connections) do conn:Disconnect() end
  table.clear(connections)
  local fin = raceTrack.finish or (raceTrack.start and raceTrack.start * CFrame.new(0, 0, CONFIG.DEFAULT_FINISH_OFFSET))
  raceTrack.finish = fin
  if fin then
    for idx, cpCF in ipairs(raceTrack.checkpoints) do
      buildCheckpointGate(cpCF, idx)
    end
    buildFinishZone(fin)
  end
end

--// ================= LOGIKA LINTASAN & ANTI-CURI START =================
clearTrackObjects = function()
  if spinConn then spinConn:Disconnect() spinConn = nil end
  destroyList(startParts)
  destroyList(tubeParts)
  destroyList(markerParts)
  for _, conn in ipairs(connections) do
    conn:Disconnect()
  end
  table.clear(connections)
end

local function dapatkanLintasanAktif()
  if raceTrack.start then
    local fin = raceTrack.finish
    if not fin then
      fin = raceTrack.start * CFrame.new(0, 0, CONFIG.DEFAULT_FINISH_OFFSET)
      raceTrack.finish = fin
    end
    return raceTrack.start, fin, raceTrack.checkpoints
  end
  ensureStartAndFinish()
  return savedStartCF, savedFinishCF, savedCheckpoints
end

buildMarkersAndSensors = function()
  clearTrackObjects()
  local startCF, finCF, cps = dapatkanLintasanAktif()
  buildStartZone(startCF)
  buildQuarantineTube(startCF)
  buildStartLine(startCF)
  for idx, cpCF in ipairs(cps) do
    buildCheckpointGate(cpCF, idx)
  end
  buildFinishZone(finCF)
end

-- Teleport cukup SEKALI: tidak ada tarik-balik otomatis berulang.
-- Peserta diteleport 1x saat menekan SETUJU (masuk ke dalam tabung start),
-- dan dinding tabung baru ditutup saat countdown — bebas bergerak sebelum GO.

--// ================= STATUS, PESERTA, PODIUM =================
refreshStatusText = function()
  statusInfo.Text = string.format(
    "Status: %s • Start: %s • Finis: %s • CP: %d • Save: %s",
    state,
    savedStartCF and "SET" or "AUTO",
    savedFinishCF and "SET" or "AUTO",
    #savedCheckpoints,
    canUseFileIO() and "FILE" or "SESSION"
  )
end

updatePesertaLabel = function()
  local names = {}
  for _, disp in pairs(agreedPlayers) do
    table.insert(names, disp)
  end
  table.sort(names)
  pesertaCard.Text = string.format("Peserta (%d): %s", #names, table.concat(names, ", "))
end

renderPodium = function()
  table.sort(finishRecords, function(a, b)
    return a.time < b.time
  end)
  local firstTime = finishRecords[1] and finishRecords[1].time or nil
  local medals = { "🥇 1", "🥈 2", "🥉 3" }
  for rank = 1, 3 do
    local cells = podiumCells[rank]
    local rec = finishRecords[rank]
    cells[1].Text = medals[rank]
    if rec then
      cells[2].Text = rec.displayName
      cells[3].Text = "@" .. rec.username
      cells[4].Text = string.format("%.2fs", rec.time)
      if rank == 1 or not firstTime then
        cells[5].Text = "—"
      else
        cells[5].Text = string.format("+%.2fs", rec.time - firstTime)
      end
    else
      cells[2].Text = "-"
      cells[3].Text = "-"
      cells[4].Text = "DNF"
      cells[5].Text = "—"
    end
  end
end

--// ================= POP-UP UNDANGAN =================
local inviteToken = 0

showInvitePopup = function()
  if not inviteData then return end
  inviteToken += 1
  local myToken = inviteToken

  inviteInfoLbl.Text = string.format(
    "Host: %s (@%s)\nSetuju untuk TELEPORT otomatis ke titik Start?",
    tostring(inviteData.disp), tostring(inviteData.user))
  invitePopup.Visible = true
  invitePopupScale.Scale = 0.6
  pcall(function()
    local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize
    if vp and vp.X > 0 then
      invitePopupScale.Scale = math.clamp(math.min(vp.X / 440, vp.Y / 220), 0.6, 1)
    end
  end)
  tween(invitePopupScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = invitePopupScale.Scale})

  task.spawn(function()
    for sisa = CONFIG.INVITE_TTL, 1, -1 do
      if myToken ~= inviteToken then return end
      inviteTimerLbl.Text = string.format("Auto-tutup dalam %d detik", sisa)
      task.wait(1)
    end
    if myToken == inviteToken then
      hideInvitePopup()
    end
  end)
end

hideInvitePopup = function()
  inviteToken += 1
  invitePopup.Visible = false
end

--// ================= SESI: HOST & PESERTA =================
resetLokal = function(bersihKonteks)
  countdownToken += 1
  state = "IDLE"
  raceStartTime = 0
  table.clear(agreedPlayers)
  table.clear(hasFinished)
  table.clear(finishUsers)
  table.clear(finishRecords)
  table.clear(checkpointProgress)
  table.clear(dataBuf)
  dataTotal = nil
  countdownBox.Visible = false
  invitePopup.Visible = false
  clearTrackObjects()
  renderPodium()
  refreshStatusText()
  if bersihKonteks then
    myRaceId = nil
    inviteData = nil
    currentRaceId = nil
    raceTrack = { start = nil, finish = nil, checkpoints = {} }
  end
  agreedPlayers[localPlayer.Name] = localPlayer.DisplayName
  updatePesertaLabel()
end

-- Kirim data lintasan (finish + checkpoint) sebagai chunk chat [SR3]DATA
kirimData = function(id)
  if not myRaceId or myRaceId ~= id then return end
  task.spawn(function()
    local entries = {}
    if savedFinishCF then
      entries[#entries + 1] = "F:" .. cfToData(savedFinishCF)
    end
    for i, cp in ipairs(savedCheckpoints) do
      if i > CONFIG.MAX_CP_SYNC then break end
      entries[#entries + 1] = "C" .. i .. ":" .. cfToData(cp)
    end
    local buf = table.concat(entries, ";")
    local chunks = {}
    while #buf > 150 do
      local cut = -1
      for k = 150, 60, -1 do
        if buf:sub(k, k) == ";" then
          cut = k
          break
        end
      end
      if cut < 0 then cut = 150 end
      chunks[#chunks + 1] = buf:sub(1, cut - 1)
      buf = buf:sub(cut + 1)
    end
    if #buf > 0 then chunks[#chunks + 1] = buf end
    local n = #chunks
    for i, c in ipairs(chunks) do
      if myRaceId ~= id then return end
      kirimProtokol(string.format("%sDATA|%s|%d|%d|%s", TAG, id, i, n, c))
      task.wait(0.15)
    end
  end)
end

-- HOST: broadcast undangan ke semua pemain (+ ulang otomatis tiap 8 detik
-- selama sesi terbuka, supaya pemain yang baru buka script tetap dapat popup)
local reinvToken = 0

kirimUndangan = function()
  ensureStartAndFinish()
  resetLokal(true)
  countdownToken += 1

  myRaceId = tostring(localPlayer.UserId) .. "_" .. tostring(math.floor(os.clock() * 1000) % 1000000)
  currentRaceId = myRaceId
  inviteData = nil

  state = "INVITING"
  refreshStatusText()
  buildMarkersAndSensors()

  local p = savedStartCF.Position
  local lv = savedStartCF.LookVector
  local yaw = math.deg(math.atan2(-lv.X, -lv.Z))
  kirimProtokol(string.format("%sINV|%s|%s|%s|%.1f|%.1f|%.1f|%.1f",
    TAG, myRaceId, localPlayer.Name, localPlayer.DisplayName, p.X, p.Y, p.Z, yaw))

  task.delay(0.35, function()
    kirimChat("🏁 " .. localPlayer.DisplayName .. " mengundang semua pemain BALAPAN! Jalankan script SILAU RACE V3 untuk mendapat popup undangan!")
  end)
  task.spawn(function()
    task.wait(0.6)
    kirimData(myRaceId)
  end)

  -- Auto re-broadcast (hanya pesan machine; popup pemain lain tetap hidup)
  reinvToken += 1
  local myReinv = reinvToken
  task.spawn(function()
    while myReinv == reinvToken and myRaceId
    and state == "INVITING" do
      task.wait(8)
      if myReinv ~= reinvToken or myRaceId == nil
      or state ~= "INVITING" then break end
      local pp = savedStartCF and savedStartCF.Position
      local pl = savedStartCF and savedStartCF.LookVector
      if pp and pl then
        local py = math.deg(math.atan2(-pl.X, -pl.Z))
        kirimProtokol(string.format("%sINV|%s|%s|%s|%.1f|%.1f|%.1f|%.1f",
          TAG, myRaceId, localPlayer.Name, localPlayer.DisplayName, pp.X, pp.Y, pp.Z, py))
      end
    end
  end)

  toast("Undangan balap dikirim ke semua pemain!", Warna.Ungu)
end

-- HOST: mulai countdown + broadcast GO
mulaiBalapan = function()
  if state == "COUNTDOWN" or state == "RACING" then return end
  if not savedStartCF then
    ensureStartAndFinish()
  end
  if myRaceId then
    kirimProtokol(TAG .. "GO|" .. myRaceId)
    kirimChat("🚦 Race dimulai — 3..2..1..GO!")
    kirimData(myRaceId) -- refresh lintasan untuk peserta yang bergabung terlambat
  end
  jalankanCountdown()
end

-- HOST: reset sesi + broadcast END
resetSesi = function()
  if myRaceId then
    kirimProtokol(TAG .. "END|" .. myRaceId)
    kirimChat("🔄 Sesi balapan direset oleh host.")
  end
  resetLokal(true)
end

-- Countdown serentak (dipanggil host lewat M, peserta lewat GO)
jalankanCountdown = function()
  if state == "COUNTDOWN" or state == "RACING" then return end
  countdownToken += 1
  local myToken = countdownToken

  table.clear(hasFinished)
  table.clear(finishRecords)
  table.clear(finishUsers)
  table.clear(checkpointProgress)

  state = "COUNTDOWN"
  refreshStatusText()
  buildMarkersAndSensors()
  renderPodium()

  countdownBox.Visible = true
  countdownBox.TextColor3 = Warna.Kuning
  task.spawn(function()
    for t = CONFIG.COUNTDOWN_SECONDS, 1, -1 do
      if myToken ~= countdownToken or state ~= "COUNTDOWN" then return end
      countdownBox.Text = tostring(t)
      task.wait(1)
    end

    if myToken ~= countdownToken or state ~= "COUNTDOWN" then return end
    countdownBox.Text = "GO!"
    countdownBox.TextColor3 = Warna.Hijau2
    removeQuarantineTube()
    raceStartTime = os.clock()
    state = "RACING"
    refreshStatusText()

    task.delay(1.2, function()
      if myToken == countdownToken and state == "RACING" then
        countdownBox.Visible = false
      end
    end)

    -- Batas waktu balapan -> DNF untuk yang belum finis
    task.delay(CONFIG.MAX_RACE_SECONDS, function()
      if myToken == countdownToken and state == "RACING" then
        state = "FINISHED"
        refreshStatusText()
        renderPodium()
        toast("Waktu habis — DNF untuk yang belum finis", Warna.Merah)
        if #finishRecords > 0 and setTabFn then
          setTabFn(2)
        end
      end
    end)
  end)
end

--// ================= TERIMA & PROSES PESAN [SR3] =================
local function terimaDataLintasan(payload)
  local finCF = nil
  local cps = {}
  for ent in payload:gmatch("[^;]+") do
    local kind = ent:sub(1, 1)
    if kind == "F" then
      finCF = dataToCF(ent:sub(3))
    elseif kind == "C" then
      local idxStr = ent:match("^C(%d+):")
      if idxStr then
        local idx = tonumber(idxStr)
        local cf = dataToCF(ent:sub(#idxStr + 3))
        if idx and cf then
          cps[idx] = cf
        end
      end
    end
  end
  raceTrack.finish = finCF
  local arr = {}
  for i = 1, CONFIG.MAX_CP_SYNC do
    if cps[i] then
      arr[#arr + 1] = cps[i]
    end
  end
  raceTrack.checkpoints = arr
end

local function prosesPesan(teks)
  if type(teks) ~= "string" then return end
  local clean = teks:gsub("^%s+", ""):gsub("%s+$", "")
  if #clean < 6 then return end
  if clean:sub(1, #TAG) ~= TAG then return end
  if seenRecently(clean) then return end

  local body = clean:sub(#TAG + 1)
  local parts = splitPipes(body)
  local tag = parts[1]

  if tag == "INV" and #parts >= 8 then
    -- Undangan balap dari host lain
    local id = parts[2]
    local user = parts[3]
    local disp = parts[4]
    local x = tonumber(parts[5])
    local y = tonumber(parts[6])
    local z = tonumber(parts[7])
    local yaw = tonumber(parts[8])
    if not (x and y and z and yaw) then return end
    if user == localPlayer.Name then return end
    if state == "COUNTDOWN" or state == "RACING" then return end

    -- Re-broadcast undangan yang sama: cukup perbarui popup (tanpa toast ulang)
    if inviteData and inviteData.id == id then
      inviteData.start = CFrame.new(x, y + 2, z) * CFrame.Angles(0, math.rad(yaw), 0)
      raceTrack.start = inviteData.start
      showInvitePopup()
      return
    end

    resetLokal(true)
    local startCF = CFrame.new(x, y + 2, z) * CFrame.Angles(0, math.rad(yaw), 0)
    inviteData = { id = id, user = user, disp = disp, start = startCF }
    raceTrack = { start = startCF, finish = nil, checkpoints = {} }
    currentRaceId = id
    table.clear(agreedPlayers)
    updatePesertaLabel()

    showInvitePopup()
    toast("Undangan balap dari " .. tostring(disp) .. "!", Warna.Ungu)

  elseif tag == "JOIN" and #parts >= 4 then
    -- Pemain lain setuju ikut
    local id = parts[2]
    local user = parts[3]
    local disp = parts[4]
    if not currentRaceId or id ~= currentRaceId then return end
    if user == localPlayer.Name then return end
    if not agreedPlayers[user] then
      agreedPlayers[user] = disp
      updatePesertaLabel()
      if myRaceId == id then
        toast(disp .. " SETUJU ikut balapan!", Warna.HijauAsli)
        -- Kirim data lintasan terbaru ke peserta baru agar langsung siap balapan
        kirimData(id)
      else
        toast(disp .. " ikut balapan", Warna.Biru2)
      end
    end

  elseif tag == "DATA" and #parts >= 5 then
    -- Data lintasan (chunk)
    local id = parts[2]
    local idx = tonumber(parts[3])
    local tot = tonumber(parts[4])
    if not (idx and tot and tot >= 1) then return end
    if not currentRaceId or id ~= currentRaceId or myRaceId == id then return end

    dataBuf[idx] = parts[5]
    dataTotal = tot
    local count = 0
    for k = 1, tot do
      if dataBuf[k] then count += 1 end
    end
    if count >= tot then
      local segs = {}
      for k = 1, tot do
        segs[#segs + 1] = dataBuf[k]
      end
      terimaDataLintasan(table.concat(segs, ""))
      table.clear(dataBuf)
      dataTotal = nil
      toast("Data lintasan diterima (finis + " .. #raceTrack.checkpoints .. " CP)", Warna.Hijau2)
      if state == "INVITING" and raceTrack.start then
        buildLintasanTanpaStart()
      end
    end

  elseif tag == "GO" and #parts >= 2 then
    -- Host memulai countdown serentak
    local id = parts[2]
    if myRaceId == id then return end
    if inviteData and id == inviteData.id and state ~= "COUNTDOWN" and state ~= "RACING" then
      if raceTrack.start then
        jalankanCountdown()
        toast("Host memulai race — countdown!", Warna.Kuning)
      end
    end

  elseif tag == "FIN" and #parts >= 5 then
    -- Hasil finis peserta lain
    local id = parts[2]
    local user = parts[3]
    local disp = parts[4]
    local ms = tonumber(parts[5])
    if not currentRaceId or id ~= currentRaceId then return end
    if user == localPlayer.Name then return end
    if ms and not finishUsers[user] then
      finishUsers[user] = true
      table.insert(finishRecords, {
        displayName = disp,
        username = user,
        time = ms / 1000,
      })
      renderPodium()
      toast(disp .. " FINISH! " .. string.format("%.2f", ms / 1000) .. "s", Warna.Biru)
    end

  elseif tag == "END" and #parts >= 2 then
    -- Host mereset sesi
    local id = parts[2]
    if myRaceId == id then return end
    if currentRaceId == id then
      resetLokal(true)
      toast("Sesi balapan direset host", Warna.Merah)
    end
  end
end

-- Listener chat: TextChatService (baru) + Player.Chatted (legacy)
pcall(function()
  local tcs = game:GetService("TextChatService")
  tcs.MessageReceived:Connect(function(msg)
    local txt = ""
    pcall(function() txt = tostring(msg.Text) end)
    if txt ~= "" then
      task.spawn(prosesPesan, txt)
    end
  end)
end)

local function hookChat(plr)
  pcall(function()
    plr.Chatted:Connect(function(msg)
      task.spawn(prosesPesan, msg)
    end)
  end)
end
for _, p in ipairs(Players:GetPlayers()) do
  hookChat(p)
end
Players.PlayerAdded:Connect(hookChat)

Players.PlayerRemoving:Connect(function(plr)
  if agreedPlayers[plr.Name] then
    agreedPlayers[plr.Name] = nil
    updatePesertaLabel()
    toast(tostring(plr.Name) .. " keluar dari sesi", Warna.AbuTeks)
  end
end)

--// ================= TOMBOL POP-UP UNDANGAN =================
btnSetuju.MouseButton1Click:Connect(function()
  ripple(btnSetuju, Warna.Putih)
  if not inviteData then
    hideInvitePopup()
    return
  end
  hideInvitePopup()
  local undangan = inviteData

  raceTrack.start = undangan.start
  raceTrack.finish = nil
  table.clear(raceTrack.checkpoints)
  currentRaceId = undangan.id
  myRaceId = nil
  state = "INVITING"
  refreshStatusText()

  -- Bangun lingkaran start premium + TELEPORT ke titik start host
  buildStartZone(raceTrack.start)
  local char = localPlayer.Character
  if char then
    char:PivotTo(undangan.start + Vector3.new(0, 3, 0))
  end

  toast("Setuju! Teleport sekali ke dalam tabung start", Warna.HijauAsli)
  kirimProtokol(string.format("%sJOIN|%s|%s|%s", TAG, undangan.id, localPlayer.Name, localPlayer.DisplayName))
  task.delay(0.3, function()
    kirimChat("✅ " .. localPlayer.DisplayName .. " setuju & teleport ke titik start balapan!")
  end)
end)

btnTolak.MouseButton1Click:Connect(function()
  ripple(btnTolak, Warna.Putih)
  hideInvitePopup()
  toast("Undangan ditolak", Warna.Merah)
end)

--// ================= KEYBINDS (G, M, R) =================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
  if gameProcessed then return end
  if input.KeyCode == Enum.KeyCode.G then
    root.Visible = not root.Visible
  elseif input.KeyCode == Enum.KeyCode.M then
    if mulaiBalapan then mulaiBalapan() end
  elseif input.KeyCode == Enum.KeyCode.R then
    if resetSesi then resetSesi() end
  end
end)

--// ================= INIT =================
renderPodium()
refreshStatusText()
updatePesertaLabel()
setTabFn(1)
toast("SILAU RACE V3 siap — [G] menu • [M] GO • [R] reset", Warna.Ungu)
task.delay(2, function()
  if not savedStartCF then
    toast("Tekan SET START di tab BALAPAN untuk menandai titik awal", Warna.Biru2)
  end
end)




