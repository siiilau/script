--========================================================
--  FITUR BALAP v.5 — EXECUTOR (1 file)
--  Alur host dipisah menjadi DUA langkah:
--    [U] UNDANG          -> pop-up undangan ke pengguna script lain +
--                           arena & tabung terbentuk, pendaftaran TERBUKA
--    [M] MULAI HITUNGAN  -> tutup pendaftaran, hitung mundur 3-2-1, GO
--  (di v.3 kedua langkah ini digabung otomatis; kini host memutuskan
--   kapan balapan benar-benar dimulai)
--========================================================

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")
local Workspace        = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TextChatService = nil
pcall(function()
  TextChatService = game:GetService("TextChatService")
end)

if not RunService:IsClient() then
  warn("[BalapV5] GAGAL: script harus dijalankan di CLIENT (executor).")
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
  warn("[BalapV5] GAGAL: LocalPlayer belum tersedia.")
  return
end

local playerGui = localPlayer:WaitForChild("PlayerGui")

--// ================= PEMBERSIHAN EKSEKUSI SEBELUMNYA =================
local env = _G
pcall(function()
  if typeof(getgenv) == "function" then
    env = getgenv()
  end
end)

if env.__FiturBalapCleanup then
  pcall(env.__FiturBalapCleanup)
  env.__FiturBalapCleanup = nil
end

local allConnections = {}
local function track(conn)
  allConnections[#allConnections + 1] = conn
  return conn
end

--// ================= KONFIGURASI =================
local CONFIG = {
  SAVE_FILE         = "F.Balapv3.json",
  COUNTDOWN_SECONDS = 3,
  MAX_RACE_SECONDS  = 180,
  TUBE_RADIUS       = 16,
  TUBE_HEIGHT       = 20,
  TUBE_SEGMENTS     = 20,
  FINISH_HALF_WIDTH = 14,
  CHAT_GAP          = 1.0,
  UI_WIDTH          = 310,
}

local Warna = {
  Emas      = Color3.fromRGB(203, 178, 128),
  EmasGelap = Color3.fromRGB(164, 140, 98),
  Hitam     = Color3.fromRGB(14, 15, 18),
  Hitam2    = Color3.fromRGB(23, 25, 30),
  Panel     = Color3.fromRGB(30, 32, 39),
  Item      = Color3.fromRGB(40, 43, 52),
  Putih     = Color3.fromRGB(240, 241, 244),
  Teks      = Color3.fromRGB(228, 230, 235),
  Redup     = Color3.fromRGB(148, 154, 166),
  Garis     = Color3.fromRGB(72, 76, 88),
  Merah     = Color3.fromRGB(176, 88, 88),
  Hijau     = Color3.fromRGB(88, 142, 104),
  Biru      = Color3.fromRGB(118, 128, 146),
  BiruMuda  = Color3.fromRGB(226, 229, 235),
  Oranye    = Color3.fromRGB(186, 138, 88),
}

--// ================= HELPER UMUM =================
local function buat(class, props, parent)
  local obj = Instance.new(class)
  for k, v in pairs(props) do
    obj[k] = v
  end
  obj.Parent = parent
  return obj
end

local function tween(obj, info, props)
  local t = TweenService:Create(obj, info, props)
  t:Play()
  return t
end

local function teksUntuk(bg)
  local l = 0.2126 * bg.R + 0.7152 * bg.G + 0.0722 * bg.B
  if l > 0.5 then
    return Warna.Hitam
  end
  return Warna.Putih
end

local function formatWaktu(detik)
  if detik >= 60 then
    return string.format("%d:%05.2f", math.floor(detik / 60), detik % 60)
  end
  return string.format("%.2fs", detik)
end

local function splitBy(s, sep)
  local out = {}
  local i = 1
  while true do
    local j = s:find(sep, i, true)
    if not j then
      out[#out + 1] = s:sub(i)
      break
    end
    out[#out + 1] = s:sub(i, j - 1)
    i = j + 1
  end
  return out
end

local function getChar()
  local char = localPlayer.Character
  local hrp = char and char:FindFirstChild("HumanoidRootPart")
  local hum = char and char:FindFirstChildOfClass("Humanoid")
  return char, hrp, hum
end

--// ================= SCREENGUI =================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FiturBalapV5UI"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 9999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() screenGui.OnTopOfCoreBlur = true end)

local kandidatParent = {}
pcall(function()
  if typeof(gethui) == "function" then
    local hui = gethui()
    if hui then table.insert(kandidatParent, hui) end
  end
end)
pcall(function() table.insert(kandidatParent, game:GetService("CoreGui")) end)
table.insert(kandidatParent, playerGui)

for _, wadah in ipairs(kandidatParent) do
  pcall(function()
    for _, nama in ipairs({ "FiturBalapV5UI", "FiturBalapV3UI", "FiturBalapV2UI", "FiturBalapV1UI" }) do
      local lama = wadah:FindFirstChild(nama)
      if lama then lama:Destroy() end
    end
  end)
end
pcall(function()
    for _, nama in ipairs({ "FiturBalapV5Arena", "FiturBalapV3Arena", "FiturBalapV2Arena", "FiturBalapV1Arena" }) do
    local lama = Workspace:FindFirstChild(nama)
    if lama then lama:Destroy() end
  end
end)

local terpasang = false
for _, wadah in ipairs(kandidatParent) do
  local ok = pcall(function() screenGui.Parent = wadah end)
  if ok and screenGui.Parent == wadah then
    terpasang = true
    break
  end
end
if not terpasang then
  warn("[BalapV5] GAGAL: tidak bisa memasang GUI.")
  return
end

local arenaFolder = Instance.new("Folder")
arenaFolder.Name = "FiturBalapV5Arena"
arenaFolder.Parent = Workspace

--// ================= STATE =================
-- state: IDLE | INVITING | COUNTDOWN | RACING | FINISHED
local state = "IDLE"
local race = nil
local participants = {}     -- [userId] = {name=, disp=}
local results = {}          -- { {userId=, name=, disp=, time=} }
local finishedSet = {}      -- [userId] = true
local declinedIds = {}
local pendingInvite = nil
local raceStartClock = 0
local inviteToken = 0
local prevRelMap = {}
local tubeParts = {}

local savedStartPos = nil
local savedFinishPos = nil

--// ================= TOAST =================
local notifHolder = buat("Frame", {
  Name = "NotifHolder",
  AnchorPoint = Vector2.new(0.5, 0),
  Position = UDim2.new(0.5, 0, 0, 10),
  Size = UDim2.fromOffset(340, 300),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  ZIndex = 980,
}, screenGui)
buat("UIListLayout", {
  Padding = UDim.new(0, 6),
  SortOrder = Enum.SortOrder.LayoutOrder,
  HorizontalAlignment = Enum.HorizontalAlignment.Center,
  VerticalAlignment = Enum.VerticalAlignment.Top,
}, notifHolder)

local notifCounter = 0
local function toast(teks, aksen)
  notifCounter += 1
  local warna = aksen or Warna.Emas
  local t = buat("Frame", {
    Size = UDim2.fromOffset(330, 32),
    BackgroundColor3 = Warna.Hitam2,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 981,
    LayoutOrder = notifCounter,
  }, notifHolder)
  buat("UICorner", { CornerRadius = UDim.new(0, 9) }, t)
  local st = buat("UIStroke", { Color = warna, Thickness = 1, Transparency = 1 }, t)
  local lb = buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 10, 0, 0),
    Size = UDim2.new(1, -20, 1, 0),
    Font = Enum.Font.GothamSemibold,
    Text = tostring(teks or ""),
    TextColor3 = Warna.Putih,
    TextSize = 12,
    TextTransparency = 1,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 982,
  }, t)
  local ti = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
  tween(t, ti, { BackgroundTransparency = 0.08 })
  tween(st, ti, { Transparency = 0.4 })
  tween(lb, ti, { TextTransparency = 0 })
  task.delay(3.2, function()
    local to = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    tween(t, to, { BackgroundTransparency = 1 })
    tween(st, to, { Transparency = 1 })
    tween(lb, to, { TextTransparency = 1 })
    task.delay(0.3, function()
      if t then t:Destroy() end
    end)
  end)
  local daftar = {}
  for _, c in ipairs(notifHolder:GetChildren()) do
    if c:IsA("Frame") then table.insert(daftar, c) end
  end
  if #daftar > 5 then
    daftar[1]:Destroy()
  end
end

--// ================= PANEL UTAMA =================
local root = buat("Frame", {
  Name = "Root",
  AnchorPoint = Vector2.new(1, 0),
  Position = UDim2.new(1, -12, 0, 70),
  Size = UDim2.fromOffset(CONFIG.UI_WIDTH, 0),
  AutomaticSize = Enum.AutomaticSize.Y,
  BackgroundColor3 = Warna.Panel,
  BorderSizePixel = 0,
  Active = true,
}, screenGui)
buat("UICorner", { CornerRadius = UDim.new(0, 12) }, root)
buat("UIStroke", { Color = Warna.Garis, Thickness = 1, Transparency = 0.2 }, root)
buat("UIListLayout", {
  SortOrder = Enum.SortOrder.LayoutOrder,
  Padding = UDim.new(0, 0),
}, root)

local header = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 40),
  BackgroundColor3 = Warna.Hitam2,
  BorderSizePixel = 0,
  LayoutOrder = 1,
  Active = true,
}, root)
buat("UICorner", { CornerRadius = UDim.new(0, 12) }, header)

buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 12, 0, 0),
  Size = UDim2.new(1, -60, 1, 0),
  Font = Enum.Font.GothamBold,
  Text = "FITUR BALAP v.5",
  TextColor3 = Warna.Emas,
  TextSize = 16,
  TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local minBtn = buat("TextButton", {
  Size = UDim2.fromOffset(26, 26),
  Position = UDim2.new(1, -36, 0.5, -13),
  BackgroundColor3 = Warna.Hitam,
  BorderSizePixel = 0,
  Font = Enum.Font.GothamBold,
  Text = "–",
  TextColor3 = Warna.Putih,
  TextSize = 18,
  AutoButtonColor = true,
}, header)
buat("UICorner", { CornerRadius = UDim.new(0, 8) }, minBtn)

local body = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 0),
  AutomaticSize = Enum.AutomaticSize.Y,
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  LayoutOrder = 2,
}, root)
buat("UIListLayout", {
  SortOrder = Enum.SortOrder.LayoutOrder,
  Padding = UDim.new(0, 6),
}, body)
buat("UIPadding", {
  PaddingLeft = UDim.new(0, 10),
  PaddingRight = UDim.new(0, 10),
  PaddingTop = UDim.new(0, 10),
  PaddingBottom = UDim.new(0, 10),
}, body)

track(minBtn.MouseButton1Click:Connect(function()
  body.Visible = not body.Visible
  minBtn.Text = body.Visible and "–" or "+"
end))

-- Geser panel lewat header
do
  local dragging = false
  local dragStart = nil
  local startPos = nil
  track(header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
      dragging = true
      dragStart = input.Position
      startPos = root.Position
    end
  end))
  track(UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
      local d = input.Position - dragStart
      root.Position = UDim2.new(
        startPos.X.Scale, startPos.X.Offset + d.X,
        startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
  end))
  track(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
      dragging = false
    end
  end))
end

-- ===== Tab bar =====
local tabBar = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 28),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  LayoutOrder = 1,
}, body)

local tabBtns = {}
local tabPages = {}
local tabLabels = { "BALAPAN", "PESERTA" }

local function setTab(n)
  for i, b in ipairs(tabBtns) do
    local aktif = (i == n)
    b.BackgroundColor3 = aktif and Warna.Emas or Warna.Item
    b.TextColor3 = aktif and Warna.Hitam or Warna.Redup
  end
  for i, p in ipairs(tabPages) do
    p.Visible = (i == n)
  end
end

for i, lbl in ipairs(tabLabels) do
  local b = buat("TextButton", {
    Size = UDim2.new(0.5, -3, 1, 0),
    Position = UDim2.new((i - 1) * 0.5, (i - 1) * 3, 0, 0),
    BackgroundColor3 = Warna.Item,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = lbl,
    TextColor3 = Warna.Redup,
    TextSize = 12,
    AutoButtonColor = false,
  }, tabBar)
  buat("UICorner", { CornerRadius = UDim.new(0, 7) }, b)
  tabBtns[i] = b
  local idx = i
  track(b.MouseButton1Click:Connect(function()
    setTab(idx)
  end))
end

local function buatHalaman(order)
  local f = buat("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    LayoutOrder = order,
    Visible = false,
  }, body)
  buat("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 6),
  }, f)
  table.insert(tabPages, f)
  return f
end

local halaman1 = buatHalaman(2)
local halaman2 = buatHalaman(3)

local orderCounter = 0
local function nextOrder()
  orderCounter += 1
  return orderCounter
end

local function buatKartu(parent, teks)
  local card = buat("TextLabel", {
    BackgroundColor3 = Warna.Item,
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextColor3 = Warna.Teks,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
    Text = teks,
    BorderSizePixel = 0,
    LayoutOrder = nextOrder(),
  }, parent)
  buat("UICorner", { CornerRadius = UDim.new(0, 8) }, card)
  buat("UIPadding", {
    PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8),
    PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
  }, card)
  return card
end

local function buatJudul(parent, teks)
  return buat("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 16),
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = Warna.Emas,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "▎" .. string.upper(teks),
    LayoutOrder = nextOrder(),
  }, parent)
end

local function buatTombol(parent, teks, warna, callback)
  local b = buat("TextButton", {
    BackgroundColor3 = warna,
    Size = UDim2.new(1, 0, 0, 34),
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextColor3 = teksUntuk(warna),
    Text = teks,
    BorderSizePixel = 0,
    AutoButtonColor = true,
    LayoutOrder = nextOrder(),
  }, parent)
  buat("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
  track(b.MouseButton1Click:Connect(function()
    callback()
  end))
  return b
end

-- Forward declaration aksi
local aksiAturStart, aksiAturFinish, aksiUndang, aksiMulai, aksiReset, aksiToggleHasil

-- ===== Halaman 1: BALAPAN =====
local statusKartu = buatKartu(halaman1, "Status: Siaga")
buatJudul(halaman1, "Kontrol Host")
buatTombol(halaman1, "ATUR TITIK START", Warna.Emas, function() aksiAturStart() end)
buatTombol(halaman1, "ATUR TITIK FINISH", Warna.Biru, function() aksiAturFinish() end)
buatTombol(halaman1, "UNDANG BALAPAN (POP-UP)  [U]", Warna.Hijau, function() aksiUndang() end)
buatTombol(halaman1, "MULAI HITUNGAN BALAPAN  [M]", Warna.Oranye, function() aksiMulai() end)
buatTombol(halaman1, "RESET  [R]", Warna.Merah, function() aksiReset() end)
buatJudul(halaman1, "Hasil")
local tombolHasil = buatTombol(halaman1, "TAMPILKAN HASIL  [H]", Warna.Item, function() aksiToggleHasil() end)
buatKartu(halaman1,
  "Cara kerja:\n"
  .. "1. Atur START & FINISH (berdiri di tanah, bukan di kendaraan)\n"
  .. "2. UNDANG → 1 pesan chat dikirim, pop-up SETUJU / TOLAK muncul\n"
  .. "   di pengguna script lain. Pendaftaran TETAP TERBUKA\n"
  .. "3. Saat semua siap, tekan MULAI HITUNGAN → hitung mundur → GO\n"
  .. "   (siapa pun di dalam tabung saat itu = peserta)\n"
  .. "4. Host mendeteksi finish & mengirim hasil ke semua pengguna script\n"
  .. "5. RESET oleh host juga membatalkan sesi di semua pengguna script")

-- ===== Halaman 2: PESERTA =====
buatJudul(halaman2, "Semua peserta yang ikut")
local pesertaScroll = buat("ScrollingFrame", {
  Size = UDim2.new(1, 0, 0, 250),
  BackgroundColor3 = Warna.Hitam2,
  BorderSizePixel = 0,
  ScrollBarThickness = 4,
  ScrollBarImageColor3 = Warna.Emas,
  CanvasSize = UDim2.new(0, 0, 0, 0),
  AutomaticCanvasSize = Enum.AutomaticSize.Y,
  ScrollingDirection = Enum.ScrollingDirection.Y,
  LayoutOrder = nextOrder(),
}, halaman2)
buat("UICorner", { CornerRadius = UDim.new(0, 8) }, pesertaScroll)
buat("UIListLayout", {
  SortOrder = Enum.SortOrder.LayoutOrder,
  Padding = UDim.new(0, 4),
}, pesertaScroll)
buat("UIPadding", {
  PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8),
  PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
}, pesertaScroll)
local pesertaJumlah = buatKartu(halaman2, "Peserta: 0")

setTab(1)

--// ================= POP-UP UNDANGAN =================
local invitePopup = buat("Frame", {
  Name = "InvitePopup",
  AnchorPoint = Vector2.new(0.5, 0.5),
  Position = UDim2.new(0.5, 0, 0.4, 0),
  Size = UDim2.fromOffset(380, 180),
  BackgroundColor3 = Warna.Hitam,
  BorderSizePixel = 0,
  Visible = false,
  ZIndex = 900,
}, screenGui)
buat("UICorner", { CornerRadius = UDim.new(0, 14) }, invitePopup)
buat("UIStroke", { Color = Warna.Emas, Thickness = 1.5, Transparency = 0.2 }, invitePopup)
local popupScale = buat("UIScale", { Scale = 1 }, invitePopup)

buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 16, 0, 10),
  Size = UDim2.new(1, -32, 0, 26),
  Font = Enum.Font.GothamBold,
  Text = "🏁 UNDANGAN BALAPAN",
  TextColor3 = Warna.Emas,
  TextSize = 17,
  TextXAlignment = Enum.TextXAlignment.Left,
  ZIndex = 901,
}, invitePopup)

local inviteInfoLbl = buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 16, 0, 42),
  Size = UDim2.new(1, -32, 0, 56),
  Font = Enum.Font.GothamMedium,
  Text = "",
  TextColor3 = Warna.Teks,
  TextSize = 15,
  TextWrapped = true,
  TextXAlignment = Enum.TextXAlignment.Left,
  TextYAlignment = Enum.TextYAlignment.Top,
  ZIndex = 901,
}, invitePopup)

local inviteTimerLbl = buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 16, 0, 98),
  Size = UDim2.new(1, -32, 0, 16),
  Font = Enum.Font.GothamSemibold,
  Text = "",
  TextColor3 = Warna.Redup,
  TextSize = 11,
  TextXAlignment = Enum.TextXAlignment.Left,
  ZIndex = 901,
}, invitePopup)

local btnSetuju = buat("TextButton", {
  Size = UDim2.new(0.5, -22, 0, 40),
  Position = UDim2.new(0, 16, 1, -54),
  BackgroundColor3 = Warna.Hijau,
  Font = Enum.Font.GothamBold,
  Text = "SETUJU",
  TextColor3 = Warna.Putih,
  TextSize = 15,
  BorderSizePixel = 0,
  AutoButtonColor = true,
  ZIndex = 902,
}, invitePopup)
buat("UICorner", { CornerRadius = UDim.new(0, 10) }, btnSetuju)

local btnTolak = buat("TextButton", {
  Size = UDim2.new(0.5, -22, 0, 40),
  Position = UDim2.new(0.5, 6, 1, -54),
  BackgroundColor3 = Warna.Merah,
  Font = Enum.Font.GothamBold,
  Text = "TOLAK",
  TextColor3 = Warna.Putih,
  TextSize = 15,
  BorderSizePixel = 0,
  AutoButtonColor = true,
  ZIndex = 902,
}, invitePopup)
buat("UICorner", { CornerRadius = UDim.new(0, 10) }, btnTolak)

--// ================= KOTAK COUNTDOWN =================
local countdownBox = buat("TextLabel", {
  Name = "CountdownBox",
  AnchorPoint = Vector2.new(0.5, 0.5),
  Position = UDim2.new(0.5, 0, 0.27, 0),
  Size = UDim2.fromOffset(240, 110),
  BackgroundColor3 = Warna.Hitam,
  BackgroundTransparency = 0.1,
  BorderSizePixel = 0,
  TextColor3 = Warna.Emas,
  Font = Enum.Font.GothamBold,
  TextSize = 64,
  Text = "",
  Visible = false,
  ZIndex = 910,
}, screenGui)
buat("UICorner", { CornerRadius = UDim.new(0, 16) }, countdownBox)
buat("UIStroke", { Color = Warna.Emas, Thickness = 1, Transparency = 0.3 }, countdownBox)

--// ================= JENDELA HASIL (bisa ditampilkan / ditutup) =================
local resultsFrame = buat("Frame", {
  Name = "HasilBalapan",
  Position = UDim2.new(0, 12, 0.3, 0),
  Size = UDim2.fromOffset(290, 0),
  AutomaticSize = Enum.AutomaticSize.Y,
  BackgroundColor3 = Warna.Panel,
  BorderSizePixel = 0,
  Visible = false,
  Active = true,
  ZIndex = 50,
}, screenGui)
buat("UICorner", { CornerRadius = UDim.new(0, 12) }, resultsFrame)
buat("UIStroke", { Color = Warna.Garis, Thickness = 1, Transparency = 0.2 }, resultsFrame)
buat("UIListLayout", {
  SortOrder = Enum.SortOrder.LayoutOrder,
  Padding = UDim.new(0, 5),
}, resultsFrame)
buat("UIPadding", {
  PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
  PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
}, resultsFrame)

local hasilJudul = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 22),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  LayoutOrder = 1,
  ZIndex = 51,
  Active = true,
}, resultsFrame)
buat("TextLabel", {
  BackgroundTransparency = 1,
  Size = UDim2.new(1, -30, 1, 0),
  Font = Enum.Font.GothamBold,
  Text = "🏆 HASIL BALAPAN",
  TextColor3 = Warna.Emas,
  TextSize = 14,
  TextXAlignment = Enum.TextXAlignment.Left,
  ZIndex = 52,
}, hasilJudul)
local hasilTutup = buat("TextButton", {
  Size = UDim2.fromOffset(22, 22),
  Position = UDim2.new(1, -22, 0, 0),
  BackgroundColor3 = Warna.Hitam,
  BorderSizePixel = 0,
  Font = Enum.Font.GothamBold,
  Text = "X",
  TextColor3 = Warna.Putih,
  TextSize = 12,
  AutoButtonColor = true,
  ZIndex = 53,
}, hasilJudul)
buat("UICorner", { CornerRadius = UDim.new(0, 6) }, hasilTutup)

-- Geser jendela hasil
do
  local dragging = false
  local dragStart = nil
  local startPos = nil
  track(hasilJudul.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
      dragging = true
      dragStart = input.Position
      startPos = resultsFrame.Position
    end
  end))
  track(UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
      local d = input.Position - dragStart
      resultsFrame.Position = UDim2.new(
        startPos.X.Scale, startPos.X.Offset + d.X,
        startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
  end))
  track(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
      dragging = false
    end
  end))
end

local kolomHasil = {
  { x = 0.00, w = 0.16 },
  { x = 0.16, w = 0.46 },
  { x = 0.62, w = 0.38 },
}

local headerHasil = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 22),
  BackgroundColor3 = Warna.Hitam2,
  BorderSizePixel = 0,
  LayoutOrder = 2,
  ZIndex = 51,
}, resultsFrame)
buat("UICorner", { CornerRadius = UDim.new(0, 6) }, headerHasil)
for i, teks in ipairs({ "Juara", "Nama", "Waktu" }) do
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(kolomHasil[i].x, 6, 0, 0),
    Size = UDim2.new(kolomHasil[i].w, -6, 1, 0),
    Font = Enum.Font.GothamBold,
    Text = teks,
    TextColor3 = Warna.BiruMuda,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 52,
  }, headerHasil)
end

local hasilCells = {}
local medali = { "🥇 1", "🥈 2", "🥉 3" }
local warnaJuara = { Warna.Emas, Warna.Redup, Warna.Oranye }
for rank = 1, 3 do
  local row = buat("Frame", {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundColor3 = Warna.Item,
    BorderSizePixel = 0,
    LayoutOrder = 2 + rank,
    ZIndex = 51,
  }, resultsFrame)
  buat("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
  buat("UIStroke", { Color = warnaJuara[rank], Thickness = 1, Transparency = 0.45 }, row)
  local cells = {}
  for i = 1, 3 do
    cells[i] = buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(kolomHasil[i].x, 6, 0, 0),
      Size = UDim2.new(kolomHasil[i].w, -6, 1, 0),
      Font = Enum.Font.GothamSemibold,
      Text = (i == 1) and medali[rank] or "-",
      TextColor3 = Warna.Teks,
      TextSize = 12,
      TextTruncate = Enum.TextTruncate.AtEnd,
      TextXAlignment = Enum.TextXAlignment.Left,
      ZIndex = 52,
    }, row)
  end
  hasilCells[rank] = cells
end

local hasilFooter = buat("TextLabel", {
  BackgroundTransparency = 1,
  Size = UDim2.new(1, 0, 0, 16),
  Font = Enum.Font.GothamMedium,
  Text = "",
  TextColor3 = Warna.Redup,
  TextSize = 11,
  TextXAlignment = Enum.TextXAlignment.Left,
  LayoutOrder = 10,
  ZIndex = 51,
}, resultsFrame)

local function setHasilVisible(v)
  resultsFrame.Visible = v
  tombolHasil.Text = v and "SEMBUNYIKAN HASIL  [H]" or "TAMPILKAN HASIL  [H]"
end

track(hasilTutup.MouseButton1Click:Connect(function()
  setHasilVisible(false)
end))

aksiToggleHasil = function()
  setHasilVisible(not resultsFrame.Visible)
end

--// ================= SIMPAN / MUAT TITIK =================
local function bisaFile()
  return typeof(writefile) == "function"
    and typeof(readfile) == "function"
    and typeof(isfile) == "function"
end

local function simpanTitik()
  if not bisaFile() then return end
  local payload = {}
  if savedStartPos then
    payload.start = { savedStartPos.X, savedStartPos.Y, savedStartPos.Z }
  end
  if savedFinishPos then
    payload.finish = { savedFinishPos.X, savedFinishPos.Y, savedFinishPos.Z }
  end
  pcall(function()
    writefile(CONFIG.SAVE_FILE, HttpService:JSONEncode(payload))
  end)
end

local function muatTitik()
  if not bisaFile() then return end
  local ok, raw = pcall(function()
    if isfile(CONFIG.SAVE_FILE) then
      return readfile(CONFIG.SAVE_FILE)
    end
    return nil
  end)
  if not (ok and raw and raw ~= "") then return end
  local okDec, data = pcall(function()
    return HttpService:JSONDecode(raw)
  end)
  if not (okDec and type(data) == "table") then return end
  if type(data.start) == "table" and #data.start == 3 then
    savedStartPos = Vector3.new(data.start[1], data.start[2], data.start[3])
  end
  if type(data.finish) == "table" and #data.finish == 3 then
    savedFinishPos = Vector3.new(data.finish[1], data.finish[2], data.finish[3])
  end
end

muatTitik()

--// ================= RAYCAST TANAH & OFFSET KAKI =================
local function raycastGround(x, fromY, z, depth)
  local params = RaycastParams.new()
  params.FilterType = Enum.RaycastFilterType.Exclude
  local exclude = { arenaFolder }
  for _, p in ipairs(Players:GetPlayers()) do
    if p.Character then
      table.insert(exclude, p.Character)
      local h = p.Character:FindFirstChildOfClass("Humanoid")
      local seat = h and h.SeatPart
      if seat then
        -- kendaraan yang dinaiki ikut diabaikan agar ray menembus ke tanah
        local model = seat:FindFirstAncestorOfClass("Model")
        table.insert(exclude, model or seat)
      end
    end
  end
  params.FilterDescendantsInstances = exclude
  pcall(function() params.RespectCanCollide = true end)
  local hasil = Workspace:Raycast(
    Vector3.new(x, fromY, z),
    Vector3.new(0, -depth, 0),
    params)
  if hasil then
    return hasil.Position.Y
  end
  return nil
end

-- Jarak dari pusat HumanoidRootPart ke telapak kaki
local function feetOffset(char)
  local hum = char and char:FindFirstChildOfClass("Humanoid")
  local hrp = char and char:FindFirstChild("HumanoidRootPart")
  if not (hum and hrp) then return 3 end
  if hum.RigType == Enum.HumanoidRigType.R15 then
    return hum.HipHeight + hrp.Size.Y / 2
  end
  local kaki = char:FindFirstChild("Left Leg")
  local tinggiKaki = kaki and kaki.Size.Y or 2
  return tinggiKaki + hrp.Size.Y / 2
end

local function ambilTitikSekarang()
  local char, hrp = getChar()
  if not hrp then return nil end
  local gy = raycastGround(hrp.Position.X, hrp.Position.Y + 2, hrp.Position.Z, 300)
  if not gy then
    gy = hrp.Position.Y - feetOffset(char)
  end
  return Vector3.new(hrp.Position.X, gy, hrp.Position.Z)
end

--// ================= BUILDER ARENA (tanpa neon) =================
local function destroyList(list)
  for _, p in ipairs(list) do
    if p and p.Parent then p:Destroy() end
  end
  table.clear(list)
end

local function bangunLabelBillboard(cf, teks, lebar)
  local anchor = buat("Part", {
    Name = "LabelAnchor",
    Size = Vector3.new(0.5, 0.5, 0.5),
    Anchored = true,
    CanCollide = false,
    CanQuery = false,
    Transparency = 1,
    CFrame = cf,
  }, arenaFolder)
  local bb = buat("BillboardGui", {
    Size = UDim2.fromOffset(lebar or 160, 40),
    AlwaysOnTop = true,
    MaxDistance = 400,
  }, anchor)
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Font = Enum.Font.GothamBold,
    Text = teks,
    TextColor3 = Warna.Emas,
    TextStrokeColor3 = Warna.Hitam,
    TextStrokeTransparency = 0.3,
    TextScaled = true,
  }, bb)
  return anchor
end

local function hapusTabung()
  destroyList(tubeParts)
end

local function bangunStart(startCF)
  local radius = CONFIG.TUBE_RADIUS
  local tinggi = CONFIG.TUBE_HEIGHT
  local segs = CONFIG.TUBE_SEGMENTS

  local disc = buat("Part", {
    Name = "StartDisc",
    Shape = Enum.PartType.Cylinder,
    Size = Vector3.new(0.3, radius * 2, radius * 2),
    Anchored = true,
    CanCollide = false,
    CanQuery = false,
    Material = Enum.Material.SmoothPlastic,
    Color = Warna.Hitam2,
    Transparency = 0.35,
    CFrame = startCF * CFrame.new(0, 0.15, 0) * CFrame.Angles(0, 0, math.rad(90)),
  }, arenaFolder)
  table.insert(tubeParts, disc)

  local segW = (2 * math.pi * radius / segs) + 0.7
  for i = 1, segs do
    local ang = (i - 1) * (2 * math.pi / segs)
    local wall = buat("Part", {
      Name = "StartTube_" .. i,
      Size = Vector3.new(segW, tinggi, 1.2),
      Anchored = true,
      CanCollide = true,
      Transparency = 0.6,
      Material = Enum.Material.Glass,
      Color = Warna.BiruMuda,
      Reflectance = 0.05,
      CFrame = startCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, tinggi / 2, -radius),
    }, arenaFolder)
    table.insert(tubeParts, wall)
  end

  local ringSegs = 24
  local rr = radius + 0.4
  local ringW = (2 * math.pi * rr / ringSegs) + 0.3
  for _, h in ipairs({ 0.3, tinggi - 0.3 }) do
    for i = 1, ringSegs do
      local ang = (i - 1) * (2 * math.pi / ringSegs)
      local blk = buat("Part", {
        Name = "TubeRing_" .. i,
        Size = Vector3.new(ringW, 0.5, 0.8),
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        Material = Enum.Material.Metal,
        Color = Warna.Emas,
        Reflectance = 0.12,
        CFrame = startCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, h, -rr),
      }, arenaFolder)
      table.insert(tubeParts, blk)
    end
  end

  local lineCF = startCF * CFrame.new(0, 0.1, -(radius + 3))
  local cols, rows, cellW, cellD = 12, 2, 2, 1.5
  for row = 1, rows do
    for col = 1, cols do
      local putih = ((row + col) % 2 == 0)
      local blk = buat("Part", {
        Name = "StartChecker",
        Size = Vector3.new(cellW, 0.2, cellD),
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        Material = Enum.Material.SmoothPlastic,
        Color = putih and Warna.BiruMuda or Warna.Hitam,
        CFrame = lineCF * CFrame.new((col - (cols + 1) / 2) * cellW, 0, (row - 1.5) * cellD),
      }, arenaFolder)
      table.insert(tubeParts, blk)
    end
  end

  local label = bangunLabelBillboard(startCF * CFrame.new(0, tinggi + 4, 0), "START", 140)
  table.insert(tubeParts, label)
end

local function bangunFinish(finCF)
  local gy = raycastGround(finCF.Position.X, finCF.Position.Y + 30, finCF.Position.Z, 200)
    or finCF.Position.Y
  local base = CFrame.new(finCF.Position.X, gy, finCF.Position.Z) * finCF.Rotation

  local cols, rows, cellW, cellD = 14, 2, 2, 1.5
  for row = 1, rows do
    for col = 1, cols do
      local putih = ((row + col) % 2 == 0)
      buat("Part", {
        Name = "FinishChecker",
        Size = Vector3.new(cellW, 0.2, cellD),
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        Material = Enum.Material.SmoothPlastic,
        Color = putih and Warna.BiruMuda or Warna.Hitam,
        CFrame = base * CFrame.new((col - (cols + 1) / 2) * cellW, 0.1, (row - 1.5) * cellD),
      }, arenaFolder)
    end
  end

  local sisi = cols * cellW / 2 + 1
  for s = -1, 1, 2 do
    buat("Part", {
      Name = "FinishPilar",
      Size = Vector3.new(1.4, 18, 1.4),
      Anchored = true,
      CanCollide = false,
      Material = Enum.Material.Metal,
      Color = Warna.Emas,
      Reflectance = 0.15,
      CFrame = base * CFrame.new(s * sisi, 9, 0),
    }, arenaFolder)
  end
  buat("Part", {
    Name = "FinishBalok",
    Size = Vector3.new(sisi * 2 + 1.4, 1.6, 1.2),
    Anchored = true,
    CanCollide = false,
    Material = Enum.Material.Metal,
    Color = Warna.EmasGelap,
    Reflectance = 0.15,
    CFrame = base * CFrame.new(0, 18.4, 0),
  }, arenaFolder)
  bangunLabelBillboard(base * CFrame.new(0, 22, 0), "FINISH", 140)
end

local function bersihkanArena()
  for _, c in ipairs(arenaFolder:GetChildren()) do
    c:Destroy()
  end
  table.clear(tubeParts)
end

--// ================= UI: STATUS, PESERTA, HASIL =================
local namaState = {
  IDLE = "Siaga",
  INVITING = "Pendaftaran peserta",
  COUNTDOWN = "Hitung mundur",
  RACING = "BALAPAN!",
  FINISHED = "Selesai",
}

local function jumlahPeserta()
  local n = 0
  for _ in pairs(participants) do n += 1 end
  return n
end

local function renderPeserta()
  for _, c in ipairs(pesertaScroll:GetChildren()) do
    if c:IsA("TextLabel") then c:Destroy() end
  end

  -- Urutan: yang sudah finish (berdasar waktu), lalu sisanya (berdasar nama)
  local peringkat = {}
  for i, rec in ipairs(results) do
    peringkat[rec.userId] = i
  end
  local daftar = {}
  for uid, info in pairs(participants) do
    table.insert(daftar, { uid = uid, name = info.name, disp = info.disp })
  end
  table.sort(daftar, function(a, b)
    local ra, rb = peringkat[a.uid], peringkat[b.uid]
    if ra and rb then return ra < rb end
    if ra then return true end
    if rb then return false end
    return a.disp:lower() < b.disp:lower()
  end)

  for i, d in ipairs(daftar) do
    local rank = peringkat[d.uid]
    local status
    if rank then
      status = string.format("🏁 Finish #%d — %s", rank, formatWaktu(results[rank].time))
    elseif state == "RACING" then
      status = "🏎️ Sedang balapan"
    elseif state == "FINISHED" then
      status = "DNF"
    else
      status = "✅ Siap di tabung Start"
    end
    local row = buat("TextLabel", {
      Size = UDim2.new(1, 0, 0, 40),
      BackgroundColor3 = Warna.Item,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamMedium,
      Text = string.format("%d. %s (@%s)\n%s", i, d.disp, d.name, status),
      TextColor3 = Warna.Teks,
      TextSize = 12,
      TextXAlignment = Enum.TextXAlignment.Left,
      TextTruncate = Enum.TextTruncate.AtEnd,
      LayoutOrder = i,
    }, pesertaScroll)
    buat("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
    buat("UIPadding", { PaddingLeft = UDim.new(0, 8) }, row)
  end

  pesertaJumlah.Text = string.format("Peserta: %d • Finish: %d", #daftar, #results)
end

local function renderHasil()
  table.sort(results, function(a, b) return a.time < b.time end)
  local pertama = results[1] and results[1].time or nil
  for rank = 1, 3 do
    local cells = hasilCells[rank]
    local rec = results[rank]
    cells[1].Text = medali[rank]
    if rec then
      cells[2].Text = rec.disp
      if rank == 1 or not pertama then
        cells[3].Text = formatWaktu(rec.time)
      else
        cells[3].Text = string.format("%s (+%.2f)", formatWaktu(rec.time), rec.time - pertama)
      end
    else
      cells[2].Text = "-"
      cells[3].Text = "-"
    end
  end
  hasilFooter.Text = string.format("Finish: %d / %d peserta", #results, jumlahPeserta())
end

local function refreshUI()
  local ekstra = ""
  if state == "INVITING" then
    if race and race.isHost then
      ekstra = "\nPendaftaran terbuka — tekan MULAI HITUNGAN saat siap"
    else
      ekstra = "\nPendaftaran terbuka — menunggu host memulai"
    end
  end
  statusKartu.Text = string.format(
    "Status: %s%s\nStart: %s • Finish: %s%s",
    namaState[state] or state,
    ekstra,
    savedStartPos and "SET" or "BELUM",
    savedFinishPos and "SET" or "BELUM",
    (race and race.isHost) and "\nKamu adalah HOST" or ""
  )
  renderPeserta()
end

--// ================= TELEPORT KE TABUNG START =================
local function teleportKeStart()
  task.spawn(function()
    if not race then return end
    local currentRace = race
    local startCF = currentRace.start
    local uid = localPlayer.UserId

    -- Tiap pemain mendapat slot berbeda di dalam tabung
    local sudut = ((uid % 12) / 12) * math.pi * 2
    local jari = 4 + (uid % 3) * 3
    local slot = startCF * CFrame.new(math.sin(sudut) * jari, 0, math.cos(sudut) * jari)
    local wp = slot.Position

    pcall(function()
      localPlayer:RequestStreamAroundAsync(wp, 3)
    end)

    local char, hrp, hum
    for _ = 1, 40 do
      char, hrp, hum = getChar()
      if char and hrp and hum and hum.Health > 0 then break end
      task.wait(0.25)
    end
    if not (char and hrp and hum) then
      toast("Teleport gagal: karakter belum siap", Warna.Merah)
      return
    end
    if race ~= currentRace then return end

    -- RAYCAST ke bawah dari atas titik start agar menapak permukaan
    local gy = raycastGround(wp.X, startCF.Position.Y + 10, wp.Z, 80)
      or startCF.Position.Y
    local off = feetOffset(char)

    pcall(function() hum.Sit = false end)
    char:PivotTo(CFrame.new(wp.X, gy + off + 0.1, wp.Z) * CFrame.Angles(0, currentRace.yaw, 0))
    pcall(function()
      hrp.AssemblyLinearVelocity = Vector3.zero
      hrp.AssemblyAngularVelocity = Vector3.zero
    end)
    task.wait(0.35)

    -- Koreksi: pastikan telapak kaki pas di permukaan (tidak tenggelam / melayang)
    for _ = 1, 3 do
      char, hrp, hum = getChar()
      if not (char and hrp) then break end
      local fy = raycastGround(hrp.Position.X, hrp.Position.Y + 1, hrp.Position.Z, 12)
      if not fy then break end
      local kaki = hrp.Position.Y - feetOffset(char)
      if math.abs(kaki - fy) > 0.6 then
        char:PivotTo(CFrame.new(hrp.Position.X, fy + feetOffset(char) + 0.1, hrp.Position.Z) * hrp.CFrame.Rotation)
        task.wait(0.2)
      else
        break
      end
    end

    toast("Kamu masuk tabung Start — tunggu hitung mundur!", Warna.Hijau)
  end)
end

--// ================= KODE HURUF (tahan filter chat) =================
-- Angka di chat bisa diubah Roblox menjadi ####. Data penting dikirim sebagai
-- huruf A-P (basis 16, 5 huruf per angka) sehingga tidak ikut terfilter.
local HURUF = "ABCDEFGHIJKLMNOP"

local function encInt(n)
  n = math.max(0, math.floor(n + 0.5))
  local out = ""
  for _ = 1, 5 do
    local d = n % 16
    out = HURUF:sub(d + 1, d + 1) .. out
    n = math.floor(n / 16)
  end
  return out
end

local function decInt(str)
  if type(str) ~= "string" or #str ~= 5 then return nil end
  local n = 0
  for i = 1, 5 do
    local idx = HURUF:find(str:sub(i, i), 1, true)
    if not idx then return nil end
    n = n * 16 + (idx - 1)
  end
  return n
end

local function encKoord(v)
  return encInt(v * 2 + 400000)
end

local function decKoord(str)
  local n = decInt(str)
  if not n then return nil end
  return (n - 400000) / 2
end

local function idAcak()
  local out = ""
  for _ = 1, 6 do
    local d = math.random(1, 16)
    out = out .. HURUF:sub(d, d)
  end
  return out
end

--// ================= CHAT: KIRIM (antrean) =================
local chatQueue = {}
local chatWorkerAktif = false

local function kirimMentah(teks)
  local ok = false
  -- Jalur 1: TextChatService
  pcall(function()
    local channels = TextChatService and TextChatService:FindFirstChild("TextChannels")
    local ch = channels and (channels:FindFirstChild("RBXGeneral")
      or channels:FindFirstChildWhichIsA("TextChannel"))
    if ch then
      ch:SendAsync(teks)
      ok = true
    end
  end)
  if ok then return true end
  -- Jalur 2: Legacy Chat
  pcall(function()
    local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
    local say = ev and ev:FindFirstChild("SayMessageRequest")
    if say then
      say:FireServer(teks, "All")
      ok = true
    end
  end)
  return ok
end

local function kirimChat(teks)
  chatQueue[#chatQueue + 1] = teks
  if chatWorkerAktif then return end
  chatWorkerAktif = true
  task.spawn(function()
    while #chatQueue > 0 do
      local pesan = table.remove(chatQueue, 1)
      local ok = kirimMentah(pesan)
      if not ok then
        toast("Chat tidak tersedia — sinkronisasi gagal", Warna.Merah)
      end
      task.wait(CONFIG.CHAT_GAP)
    end
    chatWorkerAktif = false
  end)
end

-- CHAT #1: satu pesan saat host mengundang (pop-up + data lintasan).
-- Pendaftaran terbuka sampai host menekan MULAI HITUNGAN.
local function kirimStart(sesi)
  local sp, fp = sesi.start.Position, sesi.finish.Position
  kirimChat("[RACE_START] 🏁 " .. localPlayer.DisplayName
    .. " mengundang semua pemain balapan! Masuk tabung Start. Kode: " .. sesi.id .. " "
    .. encKoord(sp.X) .. encKoord(sp.Y) .. encKoord(sp.Z)
    .. encKoord(fp.X) .. encKoord(fp.Y) .. encKoord(fp.Z))
end

-- CHAT #2: host menekan MULAI HITUNGAN -> semua client memulai hitung mundur
local function kirimBegin(sesi)
  kirimChat("[RACE_BEGIN] 🏁 Hitungan mundur dimulai! Kode: " .. sesi.id)
end

-- CHAT #3: host menekan RESET -> sesi dibatalkan di semua client
local function kirimAbort(sesi)
  kirimChat("[RACE_ABORT] Balapan dibatalkan oleh host. Kode: " .. sesi.id)
end

-- CHAT #4: satu pesan tiap ada yang finish (dikirim host)
local function kirimFinish(sesi, plr, detik)
  kirimChat(string.format("[RACE_FIN] 🏁 %s finish dengan waktu %s  # %s %s %s",
    plr.DisplayName, formatWaktu(detik), sesi.id, plr.Name,
    encInt(math.floor(detik * 1000 + 0.5))))
end

--// ================= LOGIKA SESI =================
local resetAll

local function buatSesi(id, hostPlayer, isHost, sp, fp)
  local d = Vector3.new(fp.X - sp.X, 0, fp.Z - sp.Z)
  if d.Magnitude < 5 then
    return nil
  end
  local yaw = math.atan2(-d.X, -d.Z)
  local startCF = CFrame.new(sp) * CFrame.Angles(0, yaw, 0)
  local finishCF = CFrame.new(fp) * CFrame.Angles(0, yaw, 0)
  local relZ = finishCF:PointToObjectSpace(sp).Z
  return {
    id = id,
    hostId = hostPlayer.UserId,
    hostName = hostPlayer.Name,
    hostDisp = hostPlayer.DisplayName,
    isHost = isHost,
    start = startCF,
    finish = finishCF,
    yaw = yaw,
    startSide = (relZ >= 0) and 1 or -1,
  }
end

-- Peserta = semua pemain yang berada di dalam tabung Start (posisi
-- karakter terreplikasi, jadi semua client menghitung daftar yang sama)
local function scanPeserta()
  if not race then return end
  local sp = race.start.Position
  local batas = CONFIG.TUBE_RADIUS + 2
  table.clear(participants)
  for _, p in ipairs(Players:GetPlayers()) do
    local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
      local dx = hrp.Position.X - sp.X
      local dz = hrp.Position.Z - sp.Z
      if math.sqrt(dx * dx + dz * dz) <= batas and math.abs(hrp.Position.Y - sp.Y) < 30 then
        participants[p.UserId] = { name = p.Name, disp = p.DisplayName }
      end
    end
  end
end

local function cekSemuaSelesai()
  local total = jumlahPeserta()
  if total > 0 and #results >= total and state == "RACING" then
    state = "FINISHED"
    refreshUI()
    toast("Semua peserta sudah finish!", Warna.Hijau)
  end
end

-- Pendaftaran terbuka sampai host menekan MULAI (tidak ada auto-close)
local function jalankanDaftar(sesi)
  task.spawn(function()
    while race == sesi and state == "INVITING" do
      scanPeserta()
      renderHasil()
      refreshUI()
      task.wait(0.5)
    end
  end)
end

-- Hitung mundur -> GO. Dipanggil host lewat tombol MULAI HITUNGAN, atau
-- dipanggil client peserta saat menerima pesan chat [RACE_BEGIN] dari host.
local function mulaiHitungan(sesi)
  if race ~= sesi or state ~= "INVITING" then return end

  scanPeserta()   -- kunci daftar peserta terakhir sebelum hitungan

  state = "COUNTDOWN"
  table.clear(results)
  table.clear(finishedSet)
  prevRelMap = {}
  renderHasil()
  refreshUI()
  countdownBox.Visible = true
  countdownBox.TextColor3 = Warna.Emas

  task.spawn(function()
    for t = CONFIG.COUNTDOWN_SECONDS, 1, -1 do
      if race ~= sesi then return end
      countdownBox.Text = tostring(t)
      task.wait(1)
    end
    if race ~= sesi then return end

    -- GO
    countdownBox.Text = "GO!"
    countdownBox.TextColor3 = Warna.Hijau
    hapusTabung()
    raceStartClock = os.clock()
    prevRelMap = {}
    state = "RACING"
    refreshUI()

    task.delay(1.2, function()
      if race == sesi then
        countdownBox.Visible = false
      end
    end)

    task.delay(CONFIG.MAX_RACE_SECONDS, function()
      if race == sesi and state == "RACING" then
        state = "FINISHED"
        refreshUI()
        toast("Waktu habis — yang belum finish dianggap DNF", Warna.Merah)
      end
    end)
  end)
end

local function pasangSesi(sesi)
  race = sesi
  state = "INVITING"
  table.clear(participants)
  table.clear(results)
  table.clear(finishedSet)
  prevRelMap = {}
  bersihkanArena()
  bangunStart(race.start)
  bangunFinish(race.finish)
  renderHasil()
  refreshUI()
  teleportKeStart()
  jalankanDaftar(sesi)
end

resetAll = function(pesan)
  inviteToken += 1
  state = "IDLE"
  race = nil
  pendingInvite = nil
  prevRelMap = {}
  table.clear(participants)
  table.clear(results)
  table.clear(finishedSet)
  countdownBox.Visible = false
  invitePopup.Visible = false
  bersihkanArena()
  renderHasil()
  refreshUI()
  if pesan then
    toast(pesan, Warna.Merah)
  end
end

--// ================= UNDANGAN: TAMPIL / TUTUP =================
local function tutupPopup()
  inviteToken += 1
  invitePopup.Visible = false
  pendingInvite = nil
end

local function tampilkanUndangan(inv)
  pendingInvite = inv
  inviteToken += 1

  inviteInfoLbl.Text = string.format(
    "Akan ada balapan yang diundang oleh %s\n(@%s)",
    tostring(inv.host.DisplayName), tostring(inv.host.Name))
  invitePopup.Visible = true
  popupScale.Scale = 0.6
  tween(popupScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
  toast("Undangan balapan dari " .. tostring(inv.host.DisplayName) .. "!", Warna.Emas)

  -- Pendaftaran terbuka sampai host menekan MULAI: pop-up tidak auto-close
  inviteTimerLbl.Text = "Pendaftaran terbuka — menunggu host memulai balapan"
end

track(btnSetuju.MouseButton1Click:Connect(function()
  local inv = pendingInvite
  if not inv then
    tutupPopup()
    return
  end
  tutupPopup()
  if race then return end

  local sesi = buatSesi(inv.id, inv.host, false, inv.sp, inv.fp)
  if not sesi then
    toast("Data undangan tidak valid (start & finish terlalu dekat)", Warna.Merah)
    return
  end
  pasangSesi(sesi)   -- bangun arena + TELEPORT ke tabung + pendaftaran terbuka
  toast("Kamu ikut balapan — masuk tabung Start", Warna.Hijau)
end))

track(btnTolak.MouseButton1Click:Connect(function()
  local inv = pendingInvite
  if inv then
    declinedIds[inv.id] = true
  end
  tutupPopup()
  toast("Undangan ditolak", Warna.Merah)
end))

--// ================= CHAT: TERIMA & PROSES (4 jenis pesan) =================
local seenMsg = {}
local function sudahDilihat(kunci)
  local now = os.clock()
  local t = seenMsg[kunci]
  if t and (now - t) < 2 then return true end
  seenMsg[kunci] = now
  if math.random(1, 20) == 1 then
    for k, v in pairs(seenMsg) do
      if (now - v) > 15 then seenMsg[k] = nil end
    end
  end
  return false
end

local function prosesProtokol(teks, plr)
  if type(teks) ~= "string" then return end
  if not plr or plr == localPlayer then return end
  local cmd, payload = teks:match("^%s*%[RACE_(%u+)%]%s*(.-)%s*$")
  if not cmd then return end
  if sudahDilihat(plr.UserId .. ":" .. teks) then return end

  if cmd == "START" then
    local id, kode = payload:match("(%a+)%s+(%a+)%s*$")
    local sx, sy, sz, fx, fy, fz
    if id and kode and #kode == 30 then
      sx, sy, sz = decKoord(kode:sub(1, 5)), decKoord(kode:sub(6, 10)), decKoord(kode:sub(11, 15))
      fx, fy, fz = decKoord(kode:sub(16, 20)), decKoord(kode:sub(21, 25)), decKoord(kode:sub(26, 30))
    end
    if not (id and sx and sy and sz and fx and fy and fz) then
      toast("Undangan dari " .. plr.DisplayName .. " tidak terbaca (terfilter chat)", Warna.Merah)
      return
    end
    if race then return end
    if declinedIds[id] then return end
    if pendingInvite and pendingInvite.id == id then return end
    tampilkanUndangan({
      id = id,
      host = plr,
      sp = Vector3.new(sx, sy, sz),
      fp = Vector3.new(fx, fy, fz),
    })

  elseif cmd == "BEGIN" then
    -- Host menekan MULAI HITUNGAN: tutup pendaftaran & mulai hitung mundur
    local id = payload:match("(%a+)%s*$")
    if not id then return end
    if pendingInvite and pendingInvite.id == id then
      -- Pemain yang tidak sempat setuju: balapan sudah lewat
      tutupPopup()
      toast("Balapan sudah dimulai tanpa kamu", Warna.Redup)
      return
    end
    if not (race and race.id == id and plr.UserId == race.hostId) then return end
    if state ~= "INVITING" then return end
    tutupPopup()
    mulaiHitungan(race)
    toast("Host memulai balapan — siap-siap!", Warna.Emas)

  elseif cmd == "ABORT" then
    -- Host menekan RESET: ikut membatalkan sesi di semua client
    local id = payload:match("(%a+)%s*$")
    if not id then return end
    if pendingInvite and pendingInvite.id == id then
      tutupPopup()
      toast("Undangan dibatalkan oleh host", Warna.Redup)
      return
    end
    if race and race.id == id and plr.UserId == race.hostId and not race.isHost then
      resetAll("Host membatalkan balapan")
    end

  elseif cmd == "FIN" then
    -- Hasil finish HANYA dari host (jam tunggal -> adil untuk semua pemain)
    local id, nama, kode = payload:match("#%s*(%a+)%s+([%w_]+)%s+(%a+)%s*$")
    local ms = decInt(kode)
    if not (race and id and race.id == id and plr.UserId == race.hostId and nama and ms) then return end
    local pf = Players:FindFirstChild(nama)
    if not (pf and pf:IsA("Player")) then return end
    if finishedSet[pf.UserId] then return end
    finishedSet[pf.UserId] = true
    if not participants[pf.UserId] then
      participants[pf.UserId] = { name = pf.Name, disp = pf.DisplayName }
    end
    table.insert(results, {
      userId = pf.UserId,
      name = pf.Name,
      disp = pf.DisplayName,
      time = ms / 1000,
    })
    renderHasil()
    refreshUI()
    toast(pf.DisplayName .. " FINISH! " .. formatWaktu(ms / 1000), Warna.Biru)
    cekSemuaSelesai()
  end
end

-- TextChatService (baru)
local function dariTextChat(msg)
  local teks = ""
  pcall(function() teks = tostring(msg.Text) end)
  if teks:sub(1, 6) ~= "[RACE_" then return end
  local plr = nil
  pcall(function()
    if msg.TextSource then
      plr = Players:GetPlayerByUserId(msg.TextSource.UserId)
    end
  end)
  task.spawn(prosesProtokol, teks, plr)
end

pcall(function()
  if TextChatService then
    track(TextChatService.MessageReceived:Connect(dariTextChat))
  end
end)

pcall(function()
  local channels = TextChatService and TextChatService:FindFirstChild("TextChannels")
  if not channels then return end
  local function pasangChannel(ch)
    if ch:IsA("TextChannel") then
      track(ch.MessageReceived:Connect(dariTextChat))
    end
  end
  for _, ch in ipairs(channels:GetChildren()) do
    pasangChannel(ch)
  end
  track(channels.ChildAdded:Connect(pasangChannel))
end)

-- Legacy Chat (Player.Chatted)
local function pasangChatted(plr)
  pcall(function()
    track(plr.Chatted:Connect(function(msg)
      if type(msg) == "string" and msg:sub(1, 6) == "[RACE_" then
        task.spawn(prosesProtokol, msg, plr)
      end
    end))
  end)
end
for _, p in ipairs(Players:GetPlayers()) do
  pasangChatted(p)
end
track(Players.PlayerAdded:Connect(pasangChatted))

track(Players.PlayerRemoving:Connect(function(plr)
  if race and plr.UserId == race.hostId and not race.isHost then
    resetAll("Host keluar — balapan dibatalkan")
    return
  end
  if participants[plr.UserId] then
    participants[plr.UserId] = nil
    refreshUI()
    renderHasil()
  end
end))

-- Rapikan tampilan chat untuk pengguna script (TextChatService):
-- kode data di ekor pesan disembunyikan.
pcall(function()
  if not TextChatService then return end
  TextChatService.OnIncomingMessage = function(message)
    local teks = ""
    pcall(function() teks = tostring(message.Text) end)
    if teks:sub(1, 6) ~= "[RACE_" then
      return nil
    end
    local props = Instance.new("TextChatMessageProperties")
    if teks:match("^%[RACE_START%]") then
      props.Text = "🏁 mengundang semua pemain ke balapan! Masuk ke tabung Start."
    elseif teks:match("^%[RACE_BEGIN%]") then
      props.Text = "🏁 balapan dimulai — hitungan mundur berjalan!"
    elseif teks:match("^%[RACE_ABORT%]") then
      props.Text = "🏁 balapan dibatalkan oleh host"
    elseif teks:match("^%[RACE_FIN%]") then
      local bersih = teks:gsub("^%[RACE_FIN%]%s*", "")
      bersih = bersih:gsub("%s*#.*$", "")
      props.Text = bersih
    else
      props.Text = ""
    end
    return props
  end
end)

--// ================= AKSI TOMBOL HOST =================
local function bolehUbahTitik()
  if state ~= "IDLE" then
    toast("Reset sesi dulu sebelum mengubah titik", Warna.Merah)
    return false
  end
  return true
end

aksiAturStart = function()
  if not bolehUbahTitik() then return end
  local titik = ambilTitikSekarang()
  if not titik then
    toast("Karakter belum siap", Warna.Merah)
    return
  end
  savedStartPos = titik
  simpanTitik()
  refreshUI()
  toast("Titik START disimpan", Warna.Emas)
end

aksiAturFinish = function()
  if not bolehUbahTitik() then return end
  local titik = ambilTitikSekarang()
  if not titik then
    toast("Karakter belum siap", Warna.Merah)
    return
  end
  savedFinishPos = titik
  simpanTitik()
  refreshUI()
  toast("Titik FINISH disimpan", Warna.Biru)
end

-- UNDANG: kirim pop-up undangan ke pengguna script lain (pendaftaran
-- terbuka, TANPA memulai hitungan mundur)
aksiUndang = function()
  if state ~= "IDLE" then
    toast("Sesi sedang berjalan — tekan RESET dulu", Warna.Merah)
    return
  end
  if not (savedStartPos and savedFinishPos) then
    toast("Atur titik START dan FINISH dulu", Warna.Merah)
    return
  end
  local sesi = buatSesi(idAcak(), localPlayer, true, savedStartPos, savedFinishPos)
  if not sesi then
    toast("Start dan finish terlalu dekat (min. 5 stud)", Warna.Merah)
    return
  end
  pasangSesi(sesi)
  kirimStart(sesi)
  toast("Undangan terkirim — tekan MULAI HITUNGAN saat semua siap", Warna.Emas)
end

-- MULAI HITUNGAN: host menutup pendaftaran & memulai hitung mundur.
-- Terpisah dari UNDANG: peserta bebas masuk tabung selama pendaftaran buka.
aksiMulai = function()
  if not (race and race.isHost) then
    toast("Tekan UNDANG dulu — belum ada sesi yang kamu host", Warna.Merah)
    return
  end
  if state ~= "INVITING" then
    toast("Hitungan mundur sudah berjalan / balapan sudah selesai", Warna.Merah)
    return
  end
  scanPeserta()
  if jumlahPeserta() == 0 then
    toast("Tidak ada peserta di tabung — batalkan (R) atau tunggu peserta", Warna.Merah)
    return
  end
  kirimBegin(race)
  mulaiHitungan(race)
  toast("Hitungan mundur dimulai!", Warna.Hijau)
end

aksiReset = function()
  if race then
    if race.isHost then
      kirimAbort(race)   -- CHAT #3: batalkan sesi di semua client
    end
    resetAll(race.isHost and "Sesi balapan direset" or "Kamu keluar dari sesi balapan")
  else
    resetAll(nil)
    toast("Tidak ada sesi aktif", Warna.Redup)
  end
end

--// ================= DETEKSI FINISH (oleh HOST, jam tunggal) =================
local function catatFinish(plr, elapsed)
  if finishedSet[plr.UserId] then return end
  finishedSet[plr.UserId] = true
  table.insert(results, {
    userId = plr.UserId,
    name = plr.Name,
    disp = plr.DisplayName,
    time = elapsed,
  })
  renderHasil()
  refreshUI()
  toast(plr.DisplayName .. " FINISH! " .. formatWaktu(elapsed), Warna.Hijau)
  if race then
    kirimFinish(race, plr, elapsed)   -- CHAT #2
  end
  cekSemuaSelesai()
end

local timerAkhir = 0
track(RunService.Heartbeat:Connect(function()
  if state ~= "RACING" or not race then
    if next(prevRelMap) then prevRelMap = {} end
    return
  end

  local now = os.clock()
  if now - timerAkhir > 0.15 then
    timerAkhir = now
    statusKartu.Text = string.format(
      "Status: %s\nWaktu: %s", namaState[state], formatWaktu(now - raceStartClock))
  end

  if not race.isHost then return end

  for uid in pairs(participants) do
    if not finishedSet[uid] then
      local p = Players:GetPlayerByUserId(uid)
      local char = p and p.Character
      local hrp = char and char:FindFirstChild("HumanoidRootPart")
      if hrp then
        local rel = race.finish:PointToObjectSpace(hrp.Position)
        local prev = prevRelMap[uid]
        if prev and math.abs(rel.X) <= CONFIG.FINISH_HALF_WIDTH + 2
        and rel.Y > -12 and rel.Y < 45
        and (prev * race.startSide) > 0 and (rel.Z * race.startSide) <= 0 then
          catatFinish(p, now - raceStartClock)
        end
        prevRelMap[uid] = rel.Z
      end
    end
  end
end))

--// ================= KEYBIND =================
track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
  if gameProcessed then return end
  if input.KeyCode == Enum.KeyCode.G then
    root.Visible = not root.Visible
  elseif input.KeyCode == Enum.KeyCode.U then
    aksiUndang()
  elseif input.KeyCode == Enum.KeyCode.M then
    aksiMulai()
  elseif input.KeyCode == Enum.KeyCode.R then
    aksiReset()
  elseif input.KeyCode == Enum.KeyCode.H then
    aksiToggleHasil()
  end
end))

--// ================= PEMBERSIHAN SAAT EKSEKUSI ULANG =================
env.__FiturBalapCleanup = function()
  for _, c in ipairs(allConnections) do
    pcall(function() c:Disconnect() end)
  end
  pcall(function() screenGui:Destroy() end)
  pcall(function() arenaFolder:Destroy() end)
  pcall(function()
    if TextChatService then
      TextChatService.OnIncomingMessage = nil
    end
  end)
end

--// ================= INIT =================
renderHasil()
refreshUI()
toast("FITUR BALAP v.5 siap — [G] menu • [U] undang • [M] mulai hitungan • [R] reset • [H] hasil", Warna.Emas)
task.delay(2, function()
  if not (savedStartPos and savedFinishPos) then
    toast("Berdiri di titik awal lalu tekan ATUR TITIK START", Warna.Biru)
  end
end)
