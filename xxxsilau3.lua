--========================================================
--  SILAU V1.0 — KLOUD 12 KARAKTER • OFFLINE • FILE • THEME PREMIUM
--  UPDATE: titik kamuflase (warna & transparansi ikut permukaan tempel)
--          chat server kembali bawaan Roblox (recolor & hide pesan dihapus)
--  Tab: MOVE/VISUAL • EMOTE • TITIK • SYSTEM
--  Keybind: G=GUI  LShift=Tengah  F=Moon  R=Hide
--           T=Cahaya  X=Tangga  B=Kabut  L tidak digunakan  K×2=Rejoin
--  Chat: /e 1..8 bawaan · /e 9..30 custom
--========================================================
print("[SILAU V1.0] load mulai...")

-- [0] DIAGNOSTIK -----------------------------------------
local diagSet, diagHapus
do
  local __dGui, __dLbl
  pcall(function()
    __dGui = Instance.new("ScreenGui")
    __dGui.Name = "ABSOLUTE_DIAG"
    __dGui.ResetOnSpawn = false
    __dGui.DisplayOrder = 1000000
    __dLbl = Instance.new("TextLabel")
    __dLbl.Size = UDim2.new(0, 480, 0, 70)
    __dLbl.Position = UDim2.new(0, 8, 0, 120)
    __dLbl.BackgroundColor3 = Color3.fromRGB(30, 30, 46)
    __dLbl.BackgroundTransparency = 0.1
    __dLbl.BorderSizePixel = 0
    __dLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    __dLbl.Font = Enum.Font.GothamBold
    __dLbl.TextSize = 14
    __dLbl.TextWrapped = true
    __dLbl.ClipsDescendants = true
    __dLbl.Text = "SILAU: memulai..."
    __dLbl.Parent = __dGui
    local cr = Instance.new("UICorner")
    cr.CornerRadius = UDim.new(0, 8)
    cr.Parent = __dLbl
    local dipasang = false
    pcall(function() if gethui then __dGui.Parent = gethui(); dipasang = true end end)
    if not dipasang then
      pcall(function() __dGui.Parent = game:GetService("CoreGui"); dipasang = true end)
    end
    if not dipasang then
      pcall(function()
        __dGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui", 5)
        dipasang = true
      end)
    end
  end)
  diagSet = function(teks, warna)
    print("[SILAU-DIAG] " .. tostring(teks))
    pcall(function()
      if __dGui and __dGui.Parent and __dLbl then
        __dLbl.Text = tostring(teks)
        if warna then __dLbl.BackgroundColor3 = warna end
      end
    end)
  end
  diagHapus = function()
    pcall(function() if __dGui then __dGui:Destroy() end end)
  end
end

local VERSI = "V1.0"
local __ABSOLUTE_LOAD_OK__ = xpcall(function()

-- [1] PENGAMAN DASAR ------------------------------------
local RunService = game:GetService("RunService")
if not RunService:IsClient() then
  warn("[Absolute] GAGAL: harus jalan di CLIENT!")
  return
end
if not game:IsLoaded() then
  diagSet("menunggu game load...")
  game.Loaded:Wait()
end

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")
local TeleportService  = game:GetService("TeleportService")
local Lighting         = game:GetService("Lighting")
local Workspace        = game:GetService("Workspace")

diagSet("menunggu LocalPlayer...")
local LocalPlayer = Players.LocalPlayer or Players:WaitForChild("LocalPlayer", 15)
if not LocalPlayer then
  warn("[Absolute] GAGAL: LocalPlayer belum ada.")
  diagSet("GAGAL: LocalPlayer tidak ada", Color3.fromRGB(239, 68, 68))
  return
end

diagSet("cek Terrain...")
local Terrain = Workspace:FindFirstChildOfClass("Terrain") or Workspace:WaitForChild("Terrain", 10)
if not Terrain then
  warn("[Absolute] Terrain tidak ketemu — lanjut tanpa Terrain.")
end

local MY_TOKEN = {}
_G.__ABSOLUTE_TOKEN__ = MY_TOKEN
_G.__ABSOLUTE_MAIN__ = true

-- [1b] GLOBAL ENV AMAN — jangan panggil getgenv() langsung,
-- biar script tidak crash di environment tanpa getgenv (fallback _G)
local GENVS = (type(getgenv) == "function") and getgenv() or _G

-- [2] KONFIGURASI ---------------------------------------
local CFG = {
  TOGGLE_KEY      = Enum.KeyCode.G,
  LED_TEXT        = "✦ C A H A Y A ✦",
  SOUND_ON        = false,
  FX_LEVEL        = 1,
  SPEED_MULTIPLIER = 1.0, -- bonus hanya saat mode katak aktif dan sedang berenang
  MOON_TURN_MAX = 12, MOON_SMOOTH = 10,
  TITIK_MAX_LEN   = 2,     -- kompatibilitas data titik lama; tidak dipakai untuk drag
  TITIK_JARAK     = 3,     -- jarak antar titik dalam garis (stud)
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

diagSet("dasar OK — siapkan helper GUI...")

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
local setFeature, togglePanel, rejoin, unloadScript
local applySpeed
local lightConn
local toast
local tabBtns, kontenTabs, setTab
local kontenMove, scrollMove
local kontenTitik, scrollTitik
local kontenSistem, scrollSistem
local kontenEmote, scrollEmote, emoteList, emoteSearch, emoteStatus, emotePageLabel, emotePrev, emoteNext, emoteLoopButton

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

-- [6] TITIK LOKAL ---------------------------------------
local TITIK_FILE = "ABSOLUTE_TITIK.json"
local TITIK = { poin = {}, hapus = {}, aktif = false, tampilTitik = true, folder = nil, mode = "Transparan" }
local titikRenderUI = function() end
local titikStatusUI = function() end

local function namaDefaultTitik(nama)
  return tostring(nama or ""):match("^Titik %d+$") ~= nil
end

local function namaTitikDipakai(nama, kecuali)
  local target = tostring(nama or ""):lower()
  for _, point in ipairs(TITIK.poin) do
    if point ~= kecuali and tostring(point.name or ""):lower() == target then return true end
  end
  return false
end

local function rapikanNomorTitik()
  local dipakai = {}
  for _, point in ipairs(TITIK.poin) do
    if not point.defaultName then dipakai[tostring(point.name or ""):lower()] = true end
  end
  local nomor = 1
  for _, point in ipairs(TITIK.poin) do
    if point.defaultName then
      local nama
      repeat
        nama = "Titik " .. nomor
        nomor += 1
      until not dipakai[nama:lower()]
      point.name = nama
      dipakai[nama:lower()] = true
    end
  end
end

local function namaDefaultBerikutnya()
  local nomor = 1
  while namaTitikDipakai("Titik " .. nomor) do nomor += 1 end
  return "Titik " .. nomor
end

local function titikFolder()
  if TITIK.folder and TITIK.folder.Parent then return TITIK.folder end
  local f = Instance.new("Folder")
  f.Name = "ABSOLUTE_TITIK_MARKERS"
  f.Parent = Workspace
  TITIK.folder = f
  return f
end

-- [6a] KAMUFLASE TITIK --------------------------------------
-- Titik TIDAK lagi Neon/emas. Warna & transparansi dot diambil dari
-- permukaan tempat dia menempel: permukaan transparan -> dot ikut
-- transparan (setransparan itu). Kalau dot menyentuh 2 warna (di
-- perbatasan dua part), warna dot = campuran proporsional sesuai
-- porsi jejak dot di masing-masing warna (bisa 50/50, bisa kurang
-- atau lebih, tergantung letak dot). Badan fungsi dipasang setelah
-- titikRaycast terdefinisi di bawah.
local titikWarnaPermukaan -- (pos, normal) -> warna(Color3), transparansi(0..1)
local TITIK_WARNA_GAGAL = Color3.fromRGB(140, 140, 140) -- fallback abu: permukaan tak terbaca
local TITIK_NEON_UNGU = Color3.fromRGB(132, 72, 180) -- ungu redup, tidak menyilaukan

-- Bentuk baris data 1 titik (dipakai file simpanan & gudang kloud):
-- posisi, normal, dan garis (arah + isi) kalau titik dipanjangkan.
local function titikBarisData()
  local data = {}
  for _, p in ipairs(TITIK.poin) do
    local normal = p.normal or Vector3.new(0, 1, 0)
    local baris = {id = p.id, name = p.name, x = p.pos.X, y = p.pos.Y, z = p.pos.Z, nx = normal.X, ny = normal.Y, nz = normal.Z}
    if p.garis and p.garis.arah and p.garis.isi and p.garis.isi > 0 then
      baris.ax, baris.ay, baris.az = p.garis.arah.X, p.garis.arah.Y, p.garis.arah.Z
      baris.glen = p.garis.isi
    end
    data[#data + 1] = baris
  end
  return data
end

local function titikSimpan()
  local data = titikBarisData()
  GENVS.ABSOLUTE_TITIK_DATA = data
  if type(writefile) == "function" then
    pcall(function() writefile(TITIK_FILE, HttpService:JSONEncode(data)) end)
  end
end

local function titikMuat()
  local data
  if type(readfile) == "function" and type(isfile) == "function" then
    pcall(function()
      if isfile(TITIK_FILE) then data = HttpService:JSONDecode(readfile(TITIK_FILE)) end
    end)
  end
  if type(data) ~= "table" then data = rawget(GENVS, "ABSOLUTE_TITIK_DATA") end
  if type(data) == "table" then
    for _, v in ipairs(data) do
      local x, y, z = tonumber(v.x), tonumber(v.y), tonumber(v.z)
      local nx, ny, nz = tonumber(v.nx) or 0, tonumber(v.ny) or 1, tonumber(v.nz) or 0
      if x and y and z then
        local poin = {
          id = tostring(v.id or ("legacy-" .. (#TITIK.poin + 1) .. "-" .. math.random(1000, 9999))),
          name = tostring(v.name or ("Titik " .. (#TITIK.poin + 1))),
          defaultName = namaDefaultTitik(v.name or ("Titik " .. (#TITIK.poin + 1))),
          pos = Vector3.new(x, y, z),
          normal = Vector3.new(nx, ny, nz),
        }
        local ax, ay, az = tonumber(v.ax), tonumber(v.ay), tonumber(v.az)
        local glen = tonumber(v.glen) or 0
        if ax and ay and az and glen > 0 then
          local arah = Vector3.new(ax, ay, az)
          if arah.Magnitude > 0.01 then
            poin.garis = { arah = arah.Unit, isi = math.clamp(math.floor(glen + 0.5), 1, CFG.TITIK_MAX_LEN) }
          end
        end
        TITIK.poin[#TITIK.poin + 1] = poin
      end
    end
  end
end

local function titikBersihkanDot()
  if TITIK.folder then
    for _, obj in ipairs(TITIK.folder:GetChildren()) do obj:Destroy() end
  end
end

local function titikBuatDot(p, nomor)
  local folder = titikFolder()
  local normal = p.normal or Vector3.new(0, 1, 0)
  if normal.Magnitude < 0.01 then normal = Vector3.new(0, 1, 0) end
  normal = normal.Unit
  -- DOME 0.44 STUD TANPA TIANG: bola diameter 0.44 stud ditancapkan 50% ke
  -- permukaan (pusat bola tepat di permukaan) -> yang terlihat cuma
  -- setengah lingkaran, tanpa tiang. CanCollide ON -> bisa diinjak,
  -- tidak tembus. Arah dome mengikuti permukaan tempat dia menempel.
  -- titik bisa "dipanjangkan" jadi garis: base dot + dot tambahan berjejer
  -- sebanyak p.garis.isi (maksimum 3 titik total)
  local arah, isi = nil, 0
  if p.garis and p.garis.arah and p.garis.isi then
    arah = p.garis.arah
    isi = math.clamp(math.floor(p.garis.isi + 0.5), 1, CFG.TITIK_MAX_LEN)
  end
  for i = 0, isi do
    local dot = Instance.new("Part")
    dot.Name = "Titik_" .. tostring(nomor) .. (i > 0 and ("_" .. i) or "")
    dot:SetAttribute("id", tostring(p.id or nomor))
    dot.Shape = Enum.PartType.Ball; dot.Anchored = true
    dot.CanCollide = true; dot.CanTouch = false; dot.CanQuery = true; dot.CastShadow = false
    -- KAMUFLASE: bukan Neon lagi. Warna & transparansi mengikuti
    -- permukaan di titik tempat dot ini menempel (dot garis di-sample
    -- di posisinya sendiri, bukan di posisi dot utama).
    local posSample = (i > 0 and arah) and (p.pos + arah * (i * CFG.TITIK_JARAK)) or p.pos
    if TITIK.mode == "Neon Ungu" then
      dot.Material = Enum.Material.Neon
      dot.Color = TITIK_NEON_UNGU
      dot.Transparency = 0.18
    else
      -- Mode default: benar-benar tidak terlihat, tetapi tetap dapat diinjak.
      dot.Material = Enum.Material.SmoothPlastic
      dot.Color = Color3.fromRGB(255, 255, 255)
      dot.Transparency = 1
    end
    dot.Size = Vector3.new(0.44, 0.44, 0.44)
    local ofset = normal * 0.02 -- 0.02: cegah z-fighting di permukaan
    if i > 0 then ofset = ofset + arah * (i * CFG.TITIK_JARAK) end
    dot.CFrame = CFrame.new(p.pos + ofset)
    dot.Parent = folder
  end
  return folder
end

local function titikUrutkanTerdekat()
  if #TITIK.poin < 2 then return end
  local char=getChar(); local hrp=char and char:FindFirstChild("HumanoidRootPart")
  local current=hrp and hrp.Position or TITIK.poin[1].pos
  local belum={}; for _,p in ipairs(TITIK.poin) do belum[#belum+1]=p end
  local urut={}
  while #belum>0 do
    local bestIndex,bestDist=1,math.huge
    for i,p in ipairs(belum) do
      local d=(p.pos-current).Magnitude
      if d<bestDist then bestIndex,bestDist=i,d end
    end
    local nextPoint=table.remove(belum,bestIndex)
    urut[#urut+1]=nextPoint; current=nextPoint.pos
  end
  table.clear(TITIK.poin); for _,p in ipairs(urut) do TITIK.poin[#TITIK.poin+1]=p end
end

local function titikRefreshDot()
  titikBersihkanDot()
  if not TITIK.tampilTitik then return end
  for i, p in ipairs(TITIK.poin) do titikBuatDot(p, i) end
end

local function titikTambah(name, pos, normal)
  if typeof(pos) ~= "Vector3" then return false end
  normal = (typeof(normal) == "Vector3" and normal.Magnitude > 0.01) and normal.Unit or Vector3.new(0, 1, 0)
  name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
  local defaultName = name == ""
  if defaultName then name = namaDefaultBerikutnya() end
  if namaTitikDipakai(name) then
    titikStatusUI("Nama titik sudah dipakai: " .. name)
    return false
  end
  local id = tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999))
  TITIK.poin[#TITIK.poin + 1] = {id = id, name = name, defaultName = defaultName or namaDefaultTitik(name), pos = pos, normal = normal}
  titikSimpan()
  pcall(function() if type(toast) == "function" then toast("✓ Titik disimpan: " .. name, Warna.Hijau) end end)
  titikRefreshDot()
  titikRenderUI()
  titikStatusUI("Titik ditambahkan: " .. name)
  return true
end

local function titikHapus(nomor)
  if TITIK.poin[nomor] then
    local nama = TITIK.poin[nomor].name
    local id = TITIK.poin[nomor].id or nama
    table.remove(TITIK.poin, nomor)
    TITIK.hapus[#TITIK.hapus + 1] = tostring(id)
    titikSimpan(); pcall(function() if type(toast) == "function" then toast("✓ Titik dihapus", Warna.Hijau) end end); titikRefreshDot(); titikRenderUI()
    titikStatusUI("Titik dihapus: " .. nama)
  end
end

local function titikCariIndex(point)
  for i, p in ipairs(TITIK.poin) do
    if p == point or (point.id and p.id == point.id) then return i end
  end
  return nil
end

local function titikTeleport(nomor)
  local p = TITIK.poin[nomor]
  local char = getChar()
  local hrp = char and char:FindFirstChild("HumanoidRootPart")
  local hum = char and char:FindFirstChildOfClass("Humanoid")
  if not p or not hrp or (hum and hum.Health <= 0) then
    titikStatusUI("Karakter belum siap")
    return
  end
  hrp.CFrame = CFrame.new(p.pos + Vector3.new(0, 3, 0))
  titikStatusUI("Pindah ke: " .. p.name)
end

local function titikRaycast(origin, direction)
  local params = RaycastParams.new()
  params.FilterType = Enum.RaycastFilterType.Exclude
  local filter = {}
  local char = getChar()
  if char then filter[#filter + 1] = char end
  if TITIK.folder then filter[#filter + 1] = TITIK.folder end
  params.FilterDescendantsInstances = filter
  return Workspace:Raycast(origin, direction, params)
end

-- [6a'] Badan KAMUFLASE TITIK --------------------------------
-- 9 sampel ray di jejak dot di permukaan: 1 di pusat + 8 di keliling
-- lingkar radius 0.16 stud (diameter dot 0.44 stud). Part yang kena
-- tiap sampel bisa beda di perbatasan; warna & transparansi dot =
-- rata-rata berbobot sesuai porsi sampel -> rasio campuran mengikuti
-- letak dot (mis. sampel 5 lawan 4 = 56%/44%, mendekati 50/50 kalau
-- dot tepat di batas dua warna).
titikWarnaPermukaan = function(pos, normal)
  normal = (normal and normal.Magnitude > 0.01) and normal.Unit or Vector3.new(0, 1, 0)
  -- dua sumbu tangent di bidang permukaan (segiempat jejak sampel)
  local refer = (math.abs(normal.Y) > 0.95) and Vector3.new(0, 0, 1) or Vector3.new(0, 1, 0)
  local t1 = refer:Cross(normal).Unit
  local t2 = normal:Cross(t1).Unit
  local R, naik = 0.16, normal * 0.2
  local totW, r, g, b, tr = 0, 0, 0, 0, 0
  for k = 0, 8 do
    local off
    if k == 0 then
      off = Vector3.new(0, 0, 0)
    else
      local ang = (k - 1) * (math.pi / 4)
      off = t1 * (math.cos(ang) * R) + t2 * (math.sin(ang) * R)
    end
    local hit = titikRaycast(pos + off + naik, -normal * 2)
    if hit and hit.Instance and hit.Instance:IsA("BasePart") then
      local w = 1
      totW += w
      r += hit.Instance.Color.R * w
      g += hit.Instance.Color.G * w
      b += hit.Instance.Color.B * w
      tr += math.clamp(hit.Instance.Transparency, 0, 1) * w
    end
  end
  if totW <= 0 then
    return TITIK_WARNA_GAGAL, 0.25, false
  end
  return Color3.new(r / totW, g / totW, b / totW), tr / totW, true
end

local function titikKlikDunia()
  local mouse = LocalPlayer:GetMouse()
  if not mouse or not mouse.UnitRay then return end
  local ray = mouse.UnitRay
  local hit = titikRaycast(ray.Origin, ray.Direction * 2000)
  if hit then titikTambah(nil, hit.Position, hit.Normal) end
end

local function titikPosisiKarakter()
  local char = getChar()
  local hrp = char and char:FindFirstChild("HumanoidRootPart")
  if not hrp then return nil end
  local hit = titikRaycast(hrp.Position + Vector3.new(0, 3, 0), Vector3.new(0, -30, 0))
  if hit then return hit.Position, hit.Normal end
  return hrp.Position, Vector3.new(0, 1, 0)
end

-- [6b] TITIK TRANSFER ANTAR DEVICE -----------------------
-- Titik disimpan ke file lokal (writefile) yang sifatnya PER-DEVICE.
-- Supaya bisa kebawa saat pindah HP/PC, SELURUH titik dipadatkan jadi SATU
-- KODE SILAU pendek (contoh: silau-2ttx-j654-mk7h) — TANPA potongan:
-- 1 kode langsung menyimpan & mengambil semua titik. Makin banyak titik,
-- kodenya otomatis jadi lebih panjang (tetap satu kode utuh).
-- Alternatif tanpa limit karakter: simpan/load lewat FILE.
-- (Kode lama ABSOLUTE-T2 penuh/potongan & T1 base64 TETAP bisa diimpor.)
local TITIK_KODE_PREFIX = "ABSOLUTE-T1:"
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64REV = {}
for i = 1, #B64 do B64REV[B64:sub(i, i)] = i - 1 end

local function b64enc(src)
  src = tostring(src or "")
  local out, len = {}, #src
  local i = 1
  while i + 2 <= len do
    local a, b, c = src:byte(i, i + 2)
    local n = a * 65536 + b * 256 + c
    out[#out + 1] = B64:sub(math.floor(n / 262144) % 64 + 1, math.floor(n / 262144) % 64 + 1)
    out[#out + 1] = B64:sub(math.floor(n / 4096) % 64 + 1, math.floor(n / 4096) % 64 + 1)
    out[#out + 1] = B64:sub(math.floor(n / 64) % 64 + 1, math.floor(n / 64) % 64 + 1)
    out[#out + 1] = B64:sub(n % 64 + 1, n % 64 + 1)
    i = i + 3
  end
  local rem = len - i + 1
  if rem == 1 then
    local a = src:byte(i)
    local n = a * 65536
    out[#out + 1] = B64:sub(math.floor(n / 262144) % 64 + 1, math.floor(n / 262144) % 64 + 1)
    out[#out + 1] = B64:sub(math.floor(n / 4096) % 64 + 1, math.floor(n / 4096) % 64 + 1)
    out[#out + 1] = "="
    out[#out + 1] = "="
  elseif rem == 2 then
    local a, b = src:byte(i, i + 1)
    local n = a * 65536 + b * 256
    out[#out + 1] = B64:sub(math.floor(n / 262144) % 64 + 1, math.floor(n / 262144) % 64 + 1)
    out[#out + 1] = B64:sub(math.floor(n / 4096) % 64 + 1, math.floor(n / 4096) % 64 + 1)
    out[#out + 1] = B64:sub(math.floor(n / 64) % 64 + 1, math.floor(n / 64) % 64 + 1)
    out[#out + 1] = "="
  end
  return table.concat(out)
end

local function b64dec(src)
  src = tostring(src or "")
  src = src:gsub("%s", ""):gsub("[^A-Za-z0-9%+%/%=]", "")
  local out, len = {}, #src
  if len < 4 then return nil end
  local i = 1
  while i + 3 <= len do
    local c1 = B64REV[src:sub(i, i)]
    local c2 = B64REV[src:sub(i + 1, i + 1)]
    if c1 == nil or c2 == nil then return nil end
    local c3ch = src:sub(i + 2, i + 2)
    local c4ch = src:sub(i + 3, i + 3)
    local c3 = B64REV[c3ch]
    local c4 = B64REV[c4ch]
    local n = c1 * 262144 + c2 * 4096 + (c3 or 0) * 64 + (c4 or 0)
    out[#out + 1] = string.char(math.floor(n / 65536) % 256)
    if c3ch ~= "=" then
      out[#out + 1] = string.char(math.floor(n / 256) % 256)
      if c4ch ~= "=" then
        out[#out + 1] = string.char(n % 256)
      end
    end
    i = i + 4
  end
  return table.concat(out)
end

-- Format T2 (ultra-pendek): 1 titik = "x,y,z;nx,ny,nz;NAMA"
-- (posisi 1 desimal, normal dibulatkan ke persen), antar titik dipisah "|".
-- Contoh: "5488.7,580.2,57.1;56,48,-67;Tali" -> ~34 karakter per titik.
local T2_PREFIX = "ABSOLUTE-T2:"
local T2_MAX = 340 -- isi data per potongan; header "ABSOLUTE-T2:i/n#" +-20 -> total <= ~360

local function t2Angka(v) -- 1 desimal, buang ".0" biar pendek
  local s = string.format("%.1f", v)
  if s:sub(-2) == ".0" then s = s:sub(1, -3) end
  if s == "-0" then s = "0" end
  return s
end

-- Bangun kode T2 PENUH (tanpa potongan) dari titik yang tersimpan.
local function titikKodeT2()
  local bagian = {}
  for _, p in ipairs(TITIK.poin) do
    local n = p.normal or Vector3.new(0, 1, 0)
    local nama = tostring(p.name or ""):gsub("[;|#%c]", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s", "~")
    bagian[#bagian + 1] = t2Angka(p.pos.X) .. "," .. t2Angka(p.pos.Y) .. "," .. t2Angka(p.pos.Z)
      .. ";" .. math.floor(n.X * 100 + 0.5) .. "," .. math.floor(n.Y * 100 + 0.5) .. "," .. math.floor(n.Z * 100 + 0.5)
      .. ";" .. nama
  end
  return T2_PREFIX .. table.concat(bagian, "|")
end

-- Belah kode T2 jadi potongan <= ~360 karakter, dipotong di batas antar
-- titik (tidak pernah membelah data 1 titik jadi 2 potongan).
-- return: list potongan "ABSOLUTE-T2:3/14#..."
local function titikPotonganT2()
  local isi = titikKodeT2():sub(#T2_PREFIX + 1)
  local entri = {}
  for e in isi:gmatch("[^|]+") do entri[#entri + 1] = e end
  local kelompok, sekarang = {}, nil
  for _, e in ipairs(entri) do
    if sekarang == nil or #sekarang + 1 + #e > T2_MAX then
      sekarang = e
      kelompok[#kelompok + 1] = e
    else
      sekarang = sekarang .. "|" .. e
      kelompok[#kelompok] = sekarang
    end
  end
  local n = #kelompok
  local out = {}
  for i, k in ipairs(kelompok) do
    out[i] = T2_PREFIX .. i .. "/" .. n .. "#" .. k
  end
  return out
end

-- Terjemahkan isi T2 (tanpa prefix/header) jadi list entry titik.
-- return: entries (table), gagal (number)
local function t2ParseIsi(isi)
  local entries, gagal = {}, 0
  for entri in isi:gmatch("[^|]+") do
    local pos, nor, nama = entri:match("^([^;]*);([^;]*);(.*)$")
    if pos then
      local x, y, z = pos:match("^([^,]+),([^,]+),([^,]+)$")
      local a, b, c = nor:match("^([^,]+),([^,]+),([^,]+)$")
      x, y, z = tonumber(x), tonumber(y), tonumber(z)
      a, b, c = tonumber(a), tonumber(b), tonumber(c)
      if x and y and z and a and b and c then
        entries[#entries + 1] = {
          nama = tostring(nama or ""):gsub("~", " "), -- spasi dikodekan jadi "~"
          pos = Vector3.new(x, y, z),
          normal = Vector3.new(a / 100, b / 100, c / 100),
        }
      else
        gagal = gagal + 1
      end
    else
      gagal = gagal + 1
    end
  end
  return entries, gagal
end

-- Masukkan list entry ke TITIK.poin.
-- Nama yang sudah ada -> posisi & normal DIPERBARUI (tidak jadi dobel).
-- return: ditambah, diperbarui
local function titikImporData(entries)
  local ditambah, diperbarui = 0, 0
  for _, e in ipairs(entries) do
    local nama = tostring(e.nama or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local target = nil
    if nama ~= "" then
      for _, p in ipairs(TITIK.poin) do
        if tostring(p.name or ""):lower() == nama:lower() then target = p; break end
      end
    end
    if target then
      target.pos = e.pos
      target.normal = e.normal
      if e.garis ~= nil then
        target.garis = (e.garis ~= false) and e.garis or nil
      end
      diperbarui = diperbarui + 1
    else
      local defaultName = nama == ""
      if defaultName then nama = namaDefaultBerikutnya() end
      TITIK.poin[#TITIK.poin + 1] = {
        id = tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(#TITIK.poin + 1),
        name = nama,
        defaultName = defaultName or namaDefaultTitik(nama),
        pos = e.pos,
        normal = e.normal,
        garis = (e.garis and e.garis ~= false) and e.garis or nil,
      }
      ditambah = ditambah + 1
    end
  end
  if ditambah > 0 or diperbarui > 0 then
    titikSimpan()
    titikRefreshDot()
    titikRenderUI()
  end
  return ditambah, diperbarui
end

-- [6b'] FORMAT SILAU — SATU KODE PENDEK = SEMUA TITIK ---------------------
-- Bentuk: "silau-2ttx-j654-mk7h-..." (huruf kecil, group 4 karakter).
-- Isi bit-packed lalu di-encode base32 (alfabet tanpa i, o, 0, 1):
--   posisi = delta antar titik (0,1 studs, zigzag varint) -> pendek karena
--            titik biasanya berdekatan; normal vertikal (0,1,0) & garis
--            tidak ditulis (jadi default); nama ditulis utuh (boleh spasi).
--   mode   = jumlah dot tambahan garis (bit 0-1; total dot = isi + 1)
--            + normal eksplisit (bit 2) + arah garis (bit 3).
-- Struktur: [versi 1 byte][panjang 2 byte LE][payload...][checksum 1 byte].
local SILAU_PREFIX = "silau"
local SILAU_ALPHA = "abcdefghjklmnpqrstuvwxyz23456789"
local SILAU_REV = {}
for i = 1, #SILAU_ALPHA do SILAU_REV[SILAU_ALPHA:sub(i, i)] = i - 1 end

local function silauZig(v)
  if v >= 0 then return v * 2 end
  return -v * 2 - 1
end

local function silauUnzig(v)
  if v % 2 == 0 then return v / 2 end
  return -(v + 1) / 2
end

local function silauVarint(v) -- v >= 0 -> list byte
  local out = {}
  repeat
    local b = v % 128
    v = math.floor(v / 128)
    if v > 0 then b = b + 128 end
    out[#out + 1] = b
  until v == 0
  return out
end

local function silauUnvarint(p, idx) -- return nilai, idxBaru (atau nil)
  local v, shift = 0, 1
  while true do
    local b = p[idx]
    if not b then return nil end
    idx = idx + 1
    v = v + (b % 128) * shift
    if b < 128 then return v, idx end
    shift = shift * 128
    if shift > 2 ^ 49 then return nil end
  end
end

-- Byte list -> "silau-xxxx-xxxx-..." (group 4 karakter, lowercase)
local function silauB32Encode(bytes)
  local chars = {}
  local i = 1
  while i <= #bytes do
    local b0 = bytes[i] or 0
    local b1 = bytes[i + 1] or 0
    local b2 = bytes[i + 2] or 0
    local b3 = bytes[i + 3] or 0
    local b4 = bytes[i + 4] or 0
    local v = b0 * 2 ^ 32 + b1 * 2 ^ 24 + b2 * 2 ^ 16 + b3 * 2 ^ 8 + b4
    local g = {}
    for k = 8, 1, -1 do
      g[k] = SILAU_ALPHA:sub(v % 32 + 1, v % 32 + 1)
      v = math.floor(v / 32)
    end
    for k = 1, 8 do chars[#chars + 1] = g[k] end
    i = i + 5
  end
  local s = table.concat(chars)
  local grup = {}
  for j = 1, #s, 4 do grup[#grup + 1] = s:sub(j, j + 3) end
  return SILAU_PREFIX .. "-" .. table.concat(grup, "-")
end

-- Kode (dengan/tanpa "-", prefix "silau" dibuang pemanggil) -> byte list / nil
local function silauB32Decode(teks)
  local bersih = tostring(teks or ""):lower():gsub("[^" .. SILAU_ALPHA .. "]", "")
  if #bersih < 4 then return nil end
  local bytes, n, bitCount = {}, 0, 0
  for i = 1, #bersih do
    local v = SILAU_REV[bersih:sub(i, i)]
    if v == nil then return nil end
    n = n * 32 + v
    bitCount = bitCount + 5
    while bitCount >= 8 do
      local shift = bitCount - 8
      bytes[#bytes + 1] = math.floor(n / 2 ^ shift) % 256
      n = n % 2 ^ shift
      bitCount = shift
    end
  end
  return bytes
end

-- Bangun KODE SILAU dari SELURUH titik yang tersimpan (1 kode, tanpa potongan).
local function titikKodeSilau()
  local payload = {}
  local px, py, pz = 0, 0, 0
  for _, p in ipairs(TITIK.poin) do
    local qx = math.floor(p.pos.X * 10 + 0.5)
    local qy = math.floor(p.pos.Y * 10 + 0.5)
    local qz = math.floor(p.pos.Z * 10 + 0.5)
    for _, v in ipairs(silauVarint(silauZig(qx - px))) do payload[#payload + 1] = v end
    for _, v in ipairs(silauVarint(silauZig(qy - py))) do payload[#payload + 1] = v end
    for _, v in ipairs(silauVarint(silauZig(qz - pz))) do payload[#payload + 1] = v end
    px, py, pz = qx, qy, qz
    local n = p.normal or Vector3.new(0, 1, 0)
    local nx = math.floor(n.X * 100 + 0.5)
    local ny = math.floor(n.Y * 100 + 0.5)
    local nz = math.floor(n.Z * 100 + 0.5)
    local isi, arahV = 1, nil
    local g = p.garis
    if type(g) == "table" and g.arah and tonumber(g.isi) then
      isi = math.clamp(math.floor(g.isi + 0.5), 1, CFG.TITIK_MAX_LEN)
      arahV = g.arah -- isi = jumlah dot TAMBAHAN (total dot = isi + 1)
    end
    local mode = isi - 1
    if nx ~= 0 or ny ~= 100 or nz ~= 0 then mode = mode + 4 end
    if arahV then mode = mode + 8 end
    payload[#payload + 1] = mode
    if nx ~= 0 or ny ~= 100 or nz ~= 0 then
      for _, v in ipairs(silauVarint(silauZig(nx))) do payload[#payload + 1] = v end
      for _, v in ipairs(silauVarint(silauZig(ny))) do payload[#payload + 1] = v end
      for _, v in ipairs(silauVarint(silauZig(nz))) do payload[#payload + 1] = v end
    end
    if arahV then
      local ax = math.floor(arahV.X * 1000 + 0.5)
      local ay = math.floor(arahV.Y * 1000 + 0.5)
      local az = math.floor(arahV.Z * 1000 + 0.5)
      for _, v in ipairs(silauVarint(silauZig(ax))) do payload[#payload + 1] = v end
      for _, v in ipairs(silauVarint(silauZig(ay))) do payload[#payload + 1] = v end
      for _, v in ipairs(silauVarint(silauZig(az))) do payload[#payload + 1] = v end
    end
    local nama = tostring(p.name or ""):gsub("[%c]", "")
    if #nama > 60 then nama = nama:sub(1, 60) end
    payload[#payload + 1] = #nama
    for i = 1, #nama do payload[#payload + 1] = string.byte(nama, i) end
  end
  if #payload > 65535 then return nil, "terlalu banyak titik (maks kode ~65535 byte)" end
  local bytes = { 1, #payload % 256, math.floor(#payload / 256) } -- versi + panjang (LE)
  for _, v in ipairs(payload) do bytes[#bytes + 1] = v end
  local sum = 0
  for i = 1, #bytes do sum = (sum + bytes[i]) % 256 end
  bytes[#bytes + 1] = sum
  return silauB32Encode(bytes)
end

-- Impor kode SILAU -> entries -> titikImporData.
-- return: ok (bool), info (string), ditambah, diperbarui
local function titikImporSilau(teks)
  local bersih = tostring(teks or ""):gsub("%s", "")
  local lower = bersih:lower()
  local awal = lower:find(SILAU_PREFIX, 1, true)
  local payloadStr = awal and bersih:sub(awal + #SILAU_PREFIX) or bersih
  payloadStr = payloadStr:gsub("[^" .. SILAU_ALPHA .. "]", "")
  local bytes = silauB32Decode(payloadStr)
  if not bytes then
    return false, "kode SILAU tidak terbaca (karakter tidak dikenal)"
  end
  local ver, lenLo, lenHi = bytes[1] or 0, bytes[2] or 0, bytes[3] or 0
  local plen = lenLo + lenHi * 256
  if ver ~= 1 then
    return false, "versi kode SILAU tidak dikenal (" .. tostring(ver) .. ")"
  end
  if plen < 1 or #bytes < 4 + plen then
    return false, "kode SILAU terpotong / rusak"
  end
  local sum = 0
  for i = 1, 3 + plen do sum = (sum + bytes[i]) % 256 end
  if sum ~= bytes[4 + plen] then
    return false, "checksum kode SILAU salah (kode rusak / salah ketik)"
  end
  local p = {}
  for i = 4, 3 + plen do p[#p + 1] = bytes[i] end
  local entries, gagal = {}, 0
  local idx, px, py, pz = 1, 0, 0, 0
  while idx <= #p do
    local dx; dx, idx = silauUnvarint(p, idx)
    local dy; dy, idx = silauUnvarint(p, idx)
    local dz; dz, idx = silauUnvarint(p, idx)
    local mode = idx and p[idx]
    if not (dx and dy and dz and mode and mode >= 0 and mode <= 15) then
      gagal = gagal + 1
      break
    end
    idx = idx + 1
    local isi = mode % 4 + 1
    local adaNormal = (mode % 8) >= 4 -- bit 2
    local adaArah = mode >= 8 -- bit 3
    local nx, ny, nz = 0, 100, 0
    if adaNormal then
      local ax; ax, idx = silauUnvarint(p, idx)
      local ay; ay, idx = silauUnvarint(p, idx)
      local az; az, idx = silauUnvarint(p, idx)
      if not (ax and ay and az) then break end
      nx, ny, nz = silauUnzig(ax), silauUnzig(ay), silauUnzig(az)
    end
    local arahVec = nil
    if adaArah then
      local ax; ax, idx = silauUnvarint(p, idx)
      local ay; ay, idx = silauUnvarint(p, idx)
      local az; az, idx = silauUnvarint(p, idx)
      if not (ax and ay and az) then break end
      ax, ay, az = silauUnzig(ax), silauUnzig(ay), silauUnzig(az)
      local m = math.sqrt(ax * ax + ay * ay + az * az)
      if m >= 100 then arahVec = Vector3.new(ax / m, ay / m, az / m) end
    end
    local lenNama = p[idx]
    idx = idx + 1
    if not lenNama or lenNama > 60 or idx + lenNama - 1 > #p then break end
    local buf = {}
    for i = 1, lenNama do buf[i] = string.char(p[idx + i - 1]) end
    idx = idx + lenNama
    px = px + silauUnzig(dx)
    py = py + silauUnzig(dy)
    pz = pz + silauUnzig(dz)
    isi = math.clamp(isi, 1, CFG.TITIK_MAX_LEN)
    entries[#entries + 1] = {
      nama = table.concat(buf),
      pos = Vector3.new(px / 10, py / 10, pz / 10),
      normal = Vector3.new(nx / 100, ny / 100, nz / 100),
      garis = arahVec and { arah = arahVec, isi = isi } or false,
    }
  end
  if #entries == 0 then
    return false, "Tidak ada titik terbaca dari kode SILAU."
  end
  local ditambah, diperbarui = titikImporData(entries)
  return true, gagal > 0 and "selesai (sisa data rusak dilewati)" or "selesai", ditambah, diperbarui
end

-- [6b''] KLOUD — KODE PENDEK TETAP (tidak membesar walau 300+ titik) ------
-- Gudang: textdb.dev — penyimpanan teks publik gratis, TANPA akun.
-- Kode cuma ALAMAT: kata + 2 group acak, mis. "balap-2ttx-j654" (12-16
-- karakter, SELALU sama panjangnya). Seluruh titik (JSON, presisi penuh,
-- termasuk garis) disimpan di gudang di bawah kunci "silau-v2-<kode>".
-- Simpan ulang = kode sama, isinya yang diperbarui.
-- Butuh internet + HTTP executor aktif. Kode offline & FILE tetap ada.
local KLOUD_URL = "https://textdb.dev/api/data/"
local KLOUD_NS = "silau-v2-"
local KLOUD_KATA = {"balap","lari","jago","sigap","cepat","siap","aman","pagi","siang","lupa","lama","baru","ramai","mantap","gesit","kilat"}
local KLOUD_ACS = "abcdefghjkmnpqrstuvwxyz23456789" -- tanpa i, l, o, 0, 1

local function silauKodeBaru()
  local g1, g2 = {}, {}
  for _ = 1, 4 do
    local i1 = math.random(1, #KLOUD_ACS)
    local i2 = math.random(1, #KLOUD_ACS)
    g1[#g1 + 1] = KLOUD_ACS:sub(i1, i1)
    g2[#g2 + 1] = KLOUD_ACS:sub(i2, i2)
  end
  return KLOUD_KATA[math.random(1, #KLOUD_KATA)] .. "-" .. table.concat(g1) .. "-" .. table.concat(g2)
end

-- HTTP serba-bisa: coba semua jalur HTTP yang dikenal executor.
-- return: ok (bool), status (number), body (string), err (string|nil)
local function silauHttp(metode, url, isi)
  local req = { Url = url, Method = metode, Headers = { ["content-type"] = "text/plain" } }
  if isi ~= nil then req.Body = isi end
  local kandidat = {}
  if type(http_request) == "function" then kandidat[#kandidat + 1] = http_request end
  if type(request) == "function" then kandidat[#kandidat + 1] = request end
  if type(syn) == "table" and type(syn.request) == "function" then kandidat[#kandidat + 1] = syn.request end
  pcall(function()
    if HttpService and type(HttpService.RequestAsync) == "function" then
      kandidat[#kandidat + 1] = function(r) return HttpService:RequestAsync(r) end
    end
  end)
  for _, fn in ipairs(kandidat) do
    local ok, res = pcall(fn, req)
    if ok and type(res) == "table" then
      local status = tonumber(res.StatusCode or res.code or res.status or 0) or 0
      return true, status, tostring(res.Body or res.body or "")
    end
  end
  return false, 0, "", "HTTP tidak tersedia (aktifkan HTTP / izin HTTP di executor)"
end

-- Simpan SELURUH titik ke gudang. return: kode (string|nil), err (string|nil)
-- Setelah POST selalu DIVERIFIKASI dengan GET (beberapa executor memalsukan
-- balasan HTTP: kode muncul padahal data tidak pernah sampai di gudang).
local function titikKloudSimpan()
  if #TITIK.poin == 0 then
    return nil, "Belum ada titik untuk disimpan"
  end
  local isi = HttpService:JSONEncode({ v = 1, app = "SILAU", n = #TITIK.poin, poin = titikBarisData() })
  local kode = TITIK.kloudKode or silauKodeBaru()
  local url = KLOUD_URL .. KLOUD_NS .. kode
  local errHttp
  for _ = 1, 2 do
    local ok, status, body, err = silauHttp("POST", url, isi)
    errHttp = err
    if ok and status == 200 and body ~= "" then
      local okG, statusG, bodyG = silauHttp("GET", url)
      if okG and statusG == 200 and bodyG ~= "" then
        local cocok = (bodyG == isi)
        if not cocok then
          local okD, data = pcall(function() return HttpService:JSONDecode(bodyG) end)
          cocok = okD and type(data) == "table" and data.n == #TITIK.poin
            and type(data.poin) == "table" and #data.poin == #TITIK.poin
        end
        if cocok then
          TITIK.kloudKode = kode
          return kode
        end
      end
    end
  end
  if errHttp then
    return nil, tostring(errHttp)
  end
  return nil, "data tidak terverifikasi di gudang (HTTP executor tidak meneruskan POST) — coba lagi / pakai Kode Offline"
end

-- Ambil titik dari gudang pakai kode. return: ok, info, ditambah, diperbarui
local function titikKloudAmbil(teks)
  local kode = tostring(teks or ""):gsub("%s", ""):lower()
  kode = kode:gsub("^silau%-", ""):gsub("%-+", "-")
  if not kode:match("^[%a%d%-]+$") or #kode > 24 or not kode:find("%-") then
    return false, "bukan bentuk kode kloud"
  end
  local ok, status, body, err = silauHttp("GET", KLOUD_URL .. KLOUD_NS .. kode)
  if not ok then
    return false, tostring(err)
  end
  if status ~= 200 then
    return false, "gudang balas " .. tostring(status)
  end
  if body == "" then
    return false, "kode tidak ada di gudang (salah ketik / sudah terhapus)"
  end
  local okJ, data = pcall(function() return HttpService:JSONDecode(body) end)
  if not okJ or type(data) ~= "table" or type(data.poin) ~= "table" then
    return false, "data di gudang rusak / bukan format SILAU"
  end
  local entries = {}
  for _, v in ipairs(data.poin) do
    local x, y, z = tonumber(v.x), tonumber(v.y), tonumber(v.z)
    if x and y and z then
      local e = {
        nama = tostring(v.name or ""),
        pos = Vector3.new(x, y, z),
        normal = Vector3.new(tonumber(v.nx) or 0, tonumber(v.ny) or 1, tonumber(v.nz) or 0),
        garis = false,
      }
      local ax, ay, az, glen = tonumber(v.ax), tonumber(v.ay), tonumber(v.az), tonumber(v.glen)
      if ax and ay and az and glen and glen > 0 then
        local m = math.sqrt(ax * ax + ay * ay + az * az)
        if m > 0.01 then
          e.garis = { arah = Vector3.new(ax / m, ay / m, az / m), isi = math.clamp(math.floor(glen + 0.5), 1, CFG.TITIK_MAX_LEN) }
        end
      end
      entries[#entries + 1] = e
    end
  end
  if #entries == 0 then
    return false, "gudang berisi 0 titik"
  end
  local ditambah, diperbarui = titikImporData(entries)
  return true, "kloud: " .. tostring(tonumber(data.n) or #entries) .. " titik diambil", ditambah, diperbarui
end

-- (deklarasi awal: isi fungsi dipasang setelah titikImporKode di bawah)
local titikImporSerba

-- Impor T2: terima kode PENUH atau SATU POTONGAN "ABSOLUTE-T2:i/n#...".
-- Potongan dikumpulkan di TITIK.chunkT2; begitu i/n lengkap semua,
-- langsung disusun & diimpor otomatis.
-- return: ok (bool), info (string), ditambah (number|nil), diperbarui (number|nil)
local function titikImporT2(teks)
  teks = tostring(teks or ""):gsub("%s", "")
  local awal = teks:find(T2_PREFIX, 1, true)
  if not awal then return false, "bukan kode T2" end
  local isi = teks:sub(awal + #T2_PREFIX)
  local iStr, nStr, data = isi:match("^(%d+)/(%d+)#(.+)$")
  if iStr then
    local potKe, potDari = tonumber(iStr), tonumber(nStr)
    if not potKe or not potDari or potKe < 1 or potDari < 1 or potKe > potDari then
      return false, "nomor potongan rusak"
    end
    TITIK.chunkT2 = TITIK.chunkT2 or {}
    TITIK.chunkT2[potDari] = TITIK.chunkT2[potDari] or {}
    TITIK.chunkT2[potDari][potKe] = data
    local terkumpul = 0
    for _ in pairs(TITIK.chunkT2[potDari]) do terkumpul = terkumpul + 1 end
    if terkumpul < potDari then
      return true, "potongan " .. potKe .. "/" .. potDari .. " diterima (terkumpul " .. terkumpul .. "/" .. potDari .. ")"
    end
    local susun = {}
    for i = 1, potDari do susun[i] = TITIK.chunkT2[potDari][i] end
    isi = table.concat(susun, "|")
    TITIK.chunkT2[potDari] = nil
  end
  local entries, gagal = t2ParseIsi(isi)
  if #entries == 0 then
    return false, "Tidak ada titik terbaca dari kode T2."
  end
  local ditambah, diperbarui = titikImporData(entries)
  return true, gagal > 0 and ("selesai, " .. gagal .. " entri rusak dilewati") or "selesai", ditambah, diperbarui
end

-- Transfer lewat FILE: kirim 1 file kecil, tanpa limit karakter sama sekali.
-- Isi file = kode SILAU (semua titik); file lama berisi T2 tetap bisa diimpor.
local TITIK_FILE_EXPORT = "ABSOLUTE_TITIK_EXPORT.txt"

local function titikSimpanFile()
  if type(writefile) ~= "function" then
    titikStatusUI("writefile tidak didukung executor ini")
    pcall(function() if type(toast) == "function" then toast("writefile tidak didukung — pakai Ekspor kode", Warna.Kuning) end end)
    return false
  end
  local kode = titikKodeSilau()
  local ok = pcall(function() writefile(TITIK_FILE_EXPORT, kode) end)
  if ok then
    titikStatusUI("Tersimpan: " .. TITIK_FILE_EXPORT .. " (" .. #TITIK.poin .. " titik)")
    pcall(function() if type(toast) == "function" then toast("✓ File dibuat: " .. TITIK_FILE_EXPORT .. " — kirim file-nya ke device lain", Warna.Hijau) end end)
  else
    titikStatusUI("Gagal menulis file " .. TITIK_FILE_EXPORT)
    pcall(function() if type(toast) == "function" then toast("Gagal menulis file", Warna.Merah) end end)
  end
  return ok
end

local function titikImporFile()
  if type(readfile) ~= "function" or type(isfile) ~= "function" then
    pcall(function() if type(toast) == "function" then toast("readfile/isfile tidak didukung executor ini", Warna.Kuning) end end)
    return false
  end
  if not isfile(TITIK_FILE_EXPORT) then
    titikStatusUI("File tidak ada: " .. TITIK_FILE_EXPORT)
    pcall(function() if type(toast) == "function" then toast("File tidak ada — taruh " .. TITIK_FILE_EXPORT .. " di folder executor dulu", Warna.Kuning) end end)
    return false
  end
  local kode = ""
  pcall(function() kode = readfile(TITIK_FILE_EXPORT) end)
  local ok, info, ditambah, diperbarui = titikImporSerba(kode)
  if ok and ditambah then
    titikStatusUI("Impor file: +" .. ditambah .. " baru • " .. diperbarui .. " diperbarui")
    pcall(function() if type(toast) == "function" then toast("✓ Impor file: +" .. ditambah .. " baru • " .. diperbarui .. " diperbarui", Warna.Hijau) end end)
  else
    titikStatusUI("Impor file gagal: " .. tostring(info))
    pcall(function() if type(toast) == "function" then toast("Impor file gagal: " .. tostring(info), Warna.Merah) end end)
  end
  return ok
end

-- Terjemahkan kode transfer jadi titik.
-- Titik dengan id yang sudah ada -> DIPERBARUI (posisi & normal).
-- Titik dengan nama yang sudah dipakai -> diberi suffix " (2)", " (3)", dst.
-- return: ditambah (number), diperbarui (number), err (string|nil)
local function titikImporKode(kode)
  kode = tostring(kode or "")
  local awal = kode:find(TITIK_KODE_PREFIX, 1, true)
  if not awal then
    return 0, 0, "Kode tidak dikenali (tidak ada penanda ABSOLUTE)."
  end
  local b64 = kode:sub(awal + #TITIK_KODE_PREFIX)
  local capture = b64:match("([A-Za-z0-9%+%/%=]+)")
  if not capture or #capture < 8 then
    return 0, 0, "Isi kode kosong / rusak."
  end
  local json = b64dec(capture)
  if not json then
    return 0, 0, "Gagal decode kode (base64 rusak)."
  end
  local ok, data = pcall(function() return HttpService:JSONDecode(json) end)
  if not ok or type(data) ~= "table" then
    return 0, 0, "Gagal decode kode (JSON rusak)."
  end

  local sudahAda = {}
  for _, p in ipairs(TITIK.poin) do sudahAda[tostring(p.id)] = p end

  local ditambah, diperbarui = 0, 0
  for _, v in ipairs(data) do
    local x, y, z = tonumber(v.x), tonumber(v.y), tonumber(v.z)
    if x and y and z then
      local idLama = tostring(v.id or "")
      local normal = Vector3.new(tonumber(v.nx) or 0, tonumber(v.ny) or 1, tonumber(v.nz) or 0)
      if idLama ~= "" and sudahAda[idLama] then
        -- titik dengan id sama -> perbarui posisi & normal (jangan timpuk nama)
        local p = sudahAda[idLama]
        p.pos = Vector3.new(x, y, z)
        p.normal = normal
        diperbarui = diperbarui + 1
      else
        local nama = tostring(v.name or ""):gsub("^%s+", ""):gsub("%s+$", "")
        local defaultName = nama == ""
        if defaultName then
          nama = namaDefaultBerikutnya()
        elseif namaTitikDipakai(nama) then
          local base, n = nama, 1
          while namaTitikDipakai(nama) do n = n + 1; nama = base .. " (" .. n .. ")" end
          defaultName = namaDefaultTitik(nama)
        end
        local idBaru = (idLama ~= "") and idLama
          or (tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)))
        local pBaru = {
          id = idBaru, name = nama, defaultName = defaultName,
          pos = Vector3.new(x, y, z),
          normal = normal,
        }
        TITIK.poin[#TITIK.poin + 1] = pBaru
        sudahAda[idBaru] = pBaru
        ditambah = ditambah + 1
      end
    end
  end

  if ditambah > 0 or diperbarui > 0 then
    titikSimpan()
    titikRefreshDot()
    titikRenderUI()
  end
  return ditambah, diperbarui, nil
end

-- Impor serba-bisa: KLOUD (kode pendek) -> SILAU offline (1 kode semua titik)
-- -> T2 penuh/potongan -> T1 base64.
-- return: ok (bool), info (string), ditambah, diperbarui
function titikImporSerba(teks)
  local lower = tostring(teks or ""):lower():gsub("%s", "")
  if lower:find("absolute-t2:", 1, true) then
    return titikImporT2(teks)
  elseif lower:find("absolute:", 1, true) then
    local a, b, err = titikImporKode(teks)
    if err then return false, err, nil, nil end
    return true, "selesai", a, b
  end
  -- kode kloud: pendek (<= 24 kar) & hanya huruf/angka/hyphen.
  -- (kode offline SILAU SELALU lebih panjang dari 24 — tidak bentrok.)
  local kandidat = lower:gsub("^silau%-", ""):gsub("%-+", "-")
  if #kandidat <= 24 and kandidat:match("^[%a%d%-]+$") and kandidat:find("%-") then
    local ok, info, a, b = titikKloudAmbil(kandidat)
    if ok then return true, info, a, b end
    return false, info, nil, nil -- HTTP mati / kode tidak ada: pesan kloud jelas
  end
  return titikImporSilau(teks) -- kode offline (dengan/tanpa prefix silau)
end

-- Akses cadangan dari CONSOLE executor (tanpa klik UI):
--   _G.ABSOLUTE_TitikKloud()           -> simpan semua titik ke gudang, print kode pendek
--   _G.ABSOLUTE_TitikAmbil("KODE")     -> ambil dari kode (kloud / offline / T2 / T1 lama)
--   _G.ABSOLUTE_TitikKode()            -> cetak & return kode OFFLINE (semua titik)
--   _G.ABSOLUTE_TitikImpor("KODE...")  -> impor (kloud / offline / T2 penuh-potongan / T1)
pcall(function()
  _G.ABSOLUTE_TitikKloud = function()
    local kode, err = titikKloudSimpan()
    if kode then
      print("[Absolute] KODE KLOUD (" .. #TITIK.poin .. " titik): " .. kode)
      return kode
    end
    warn("[Absolute] KLOUD GAGAL: " .. tostring(err))
    return nil, err
  end
  _G.ABSOLUTE_TitikAmbil = function(kode)
    local ok, info, a, b = titikImporSerba(kode)
    if ok and a then
      print(("[Absolute] AMBIL OK: +%d baru, %d diperbarui"):format(a, b))
    elseif ok then
      print("[Absolute] " .. tostring(info))
    else
      warn("[Absolute] AMBIL GAGAL: " .. tostring(info))
    end
    return ok, info, a, b
  end
  _G.ABSOLUTE_TitikKode = function()
    local kode = titikKodeSilau()
    print("[Absolute] KODE TITIK SILAU (" .. #TITIK.poin .. " titik, " .. #kode .. " karakter):")
    print(kode)
    return kode
  end
  _G.ABSOLUTE_TitikImpor = function(teks)
    local ok, info, a, b = titikImporSerba(teks)
    if ok and a then
      print(("[Absolute] IMPOR OK: +%d baru, %d diperbarui"):format(a, b))
      return a, b, nil
    elseif ok then
      print("[Absolute] " .. tostring(info))
      return 0, 0, nil
    end
    warn("[Absolute] IMPOR GAGAL: " .. tostring(info))
    return 0, 0, tostring(info)
  end
end)

-- [6c] GESER TITIK LANGSUNG DI DUNIA -------------------------------------
-- Semua interaksi butuh MODE CTRL+KLIK ON (TITIK.aktif):
--  - CTRL + klik kiri pada permukaan     -> pasang titik baru
--  - CTRL + tahan pada titik lalu geser  -> GESER titik; lepas untuk menempel
--    kena permukaan = nempel, tidak kena = balik ke posisi semula
--  - klik kiri 2x pada titik             -> hapus titik (titik terkait ikut terhapus)
local titikDrag = nil
local titikLastDot, titikLastKlik = nil, 0

local function titikMouseRay()
  local mouse = LocalPlayer:GetMouse()
  if not mouse or not mouse.UnitRay then return nil end
  return mouse.UnitRay
end

-- Ray yang TIDAK mengecualikan folder titik, supaya ray bisa mengenai
-- dot buat dipindah/dihapus (titikRaycast biasa mengecualikan folder).
local function titikRaycastDot(origin, direction)
  local params = RaycastParams.new()
  params.FilterType = Enum.RaycastFilterType.Exclude
  local filter = {}
  local char = getChar()
  if char then filter[#filter + 1] = char end
  params.FilterDescendantsInstances = filter
  return Workspace:Raycast(origin, direction, params)
end

-- Kenali titik dari hasil ray (part dome punya Attribute "id").
local function titikDariHit(hit)
  if not hit or not hit.Instance then return nil end
  local obj = hit.Instance
  local id = obj:GetAttribute("id")
  if id == nil then return nil end
  if (obj.Name or ""):match("^Titik_%d+") == nil then return nil end
  id = tostring(id)
  for _, p in ipairs(TITIK.poin) do
    if tostring(p.id) == id then return p end
  end
  return nil
end

local function titikPreviewHapus()
  if TITIK.folder then
    for _, obj in ipairs(TITIK.folder:GetChildren()) do
      if obj.Name == "Titik_prev" then obj:Destroy() end
    end
  end
end

-- dot pratinjau garis saat menarik (transparan, tembus, tidak bisa diinjak)
local function titikPreviewBuat(poin, arah, isi)
  titikPreviewHapus()
  local folder = titikFolder()
  local normal = (poin.normal and poin.normal.Magnitude > 0.01) and poin.normal.Unit or Vector3.new(0, 1, 0)
  for i = 1, isi do
    local dot = Instance.new("Part")
    dot.Name = "Titik_prev"
    dot:SetAttribute("id", tostring(poin.id or ""))
    dot.Shape = Enum.PartType.Ball; dot.Anchored = true
    dot.CanCollide = false; dot.CanTouch = false; dot.CanQuery = false; dot.CastShadow = false
    if TITIK.mode == "Neon Ungu" then
      dot.Material = Enum.Material.Neon
      dot.Color = TITIK_NEON_UNGU
      dot.Transparency = 0.18
    else
      dot.Material = Enum.Material.SmoothPlastic
      dot.Color = Color3.fromRGB(255, 255, 255)
      dot.Transparency = 1
    end
    dot.Size = Vector3.new(0.44, 0.44, 0.44)
    dot.CFrame = CFrame.new(poin.pos + normal * 0.02 + arah * (i * CFG.TITIK_JARAK))
    dot.Parent = folder
  end
end

local function titikDragMulai(point, part)
  titikDrag = {
    point = point,
    part = part,
    posAwal = point.pos,
    normalAwal = (point.normal and point.normal.Magnitude > 0.01) and point.normal.Unit or Vector3.new(0, 1, 0),
    hitTerakhir = nil,
  }
  part.Transparency = 0.5
  part.CanCollide = false
  part.CanQuery = false
  titikStatusUI("Memindahkan: " .. tostring(point.name))
end

local function titikDragGerak()
  if not titikDrag then return end
  local ray = titikMouseRay()
  if not ray then return end
  local hit = titikRaycast(ray.Origin, ray.Direction * 2000)
  if not hit then return end
  local drag = titikDrag
  drag.hitTerakhir = hit
  local normal = hit.Normal.Unit
  drag.part.CFrame = CFrame.new(hit.Position + normal * 0.02)
  -- Tampilan titik saat dipindahkan langsung mengikuti mode aktif.
  if TITIK.mode == "Neon Ungu" then
    drag.part.Material = Enum.Material.Neon
    drag.part.Color = TITIK_NEON_UNGU
    drag.part.Transparency = 0.18
  else
    drag.part.Material = Enum.Material.SmoothPlastic
    drag.part.Color = Color3.fromRGB(255, 255, 255)
    drag.part.Transparency = 1
  end
end

local function titikDragSelesai()
  if not titikDrag then return end
  local drag = titikDrag
  titikDrag = nil
  local point = drag.point
  local hit = drag.hitTerakhir
  if hit then
    point.pos = hit.Position
    point.normal = hit.Normal.Unit
    titikSimpan()
    titikRefreshDot()
    titikRenderUI()
    titikStatusUI("Titik dipindah: " .. tostring(point.name))
    pcall(function() if type(toast) == "function" then toast("✓ Titik dipindah: " .. tostring(point.name), Warna.Hijau) end end)
  else
    titikRefreshDot()
  end
end

local function titikWireInput()
  catat(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or State.Removed or not TITIK.aktif then return end
    if UserInputService:GetFocusedTextBox() then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    local ray = titikMouseRay()
    if not ray then return end
    local hit = titikRaycastDot(ray.Origin, ray.Direction * 2000)
    local point = hit and titikDariHit(hit) or nil
    local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
      or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
    if point then
      -- Ctrl + klik kiri tahan = memindahkan titik.
      if ctrl then
        titikLastDot, titikLastKlik = nil, 0
        titikDragMulai(point, hit.Instance)
      else
        -- Klik kiri dua kali cepat = menghapus titik.
        local now = os.clock()
        if titikLastDot == point and (now - titikLastKlik) <= 0.35 then
          local index = titikCariIndex(point)
          if index then titikHapus(index) end
          titikLastDot, titikLastKlik = nil, 0
        else
          titikLastDot, titikLastKlik = point, now
        end
      end
      return
    end
    if ctrl then
      -- Ctrl + klik pada permukaan = pasang titik baru.
      titikKlikDunia()
    end
  end))
  catat(UserInputService.InputChanged:Connect(function(input)
    if titikDrag and input.UserInputType == Enum.UserInputType.MouseMovement then
      titikDragGerak()
    end
  end))
  catat(UserInputService.InputEnded:Connect(function(input)
    if titikDrag and input.UserInputType == Enum.UserInputType.MouseButton1 then
      titikDragSelesai()
    end
  end))
end
titikWireInput()

titikMuat()
titikSimpan()
titikRefreshDot()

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
pcall(function() if gethui then table.insert(kandidatParent, gethui()) end end)
pcall(function() table.insert(kandidatParent, game:GetService("CoreGui")) end)
pcall(function() table.insert(kandidatParent, LocalPlayer:WaitForChild("PlayerGui", 5)) end)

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
  if not resizeState or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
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
  local tabLabels = {"MOVE / VISUAL", "EMOTE", "TITIK", "SYSTEM"}
  local tabColors = {Warna.Ungu2, Warna.Biru2, Warna.Oranye, Warna.Hijau2}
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

  -- [14b] TAB EMOTE: katalog Animation tipe 24 dari file Studio.
  kontenEmote = buat("Frame", {
    Position = UDim2.new(0, 0, 0, 80), Size = UDim2.new(1, 0, 1, -110),
    BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
  }, panel)
  scrollEmote = buat("ScrollingFrame", {
    Position = UDim2.new(0, 12, 0, 2), Size = UDim2.new(1, -24, 1, -6),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
    ScrollBarImageColor3 = Warna.Oranye, ScrollingDirection = Enum.ScrollingDirection.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
  }, kontenEmote)
  buat("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, scrollEmote)
  buat("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28),
    FontFace = fnt("bold"), TextSize = 11, TextColor3 = Warna.Oranye,
    Text = "EMOTE CUSTOM · 22 SLOT (/e 9..30)", TextXAlignment = Enum.TextXAlignment.Left,
    TextWrapped = true, LayoutOrder = 1}, scrollEmote)
  buat("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34),
    FontFace = fnt("reg"), TextSize = 9, TextColor3 = Warna.AbuTeks,
    Text = "Sumber: daftar Studio. Emote berhenti otomatis saat karakter bergerak. Beberapa animasi khusus R15.",
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2}, scrollEmote)
  emoteSearch = buat("TextBox", {BackgroundColor3 = Warna.AbuItem, Size = UDim2.new(1, 0, 0, 30),
    BorderSizePixel = 0, FontFace = fnt("med"), PlaceholderText = "Cari emote...",
    PlaceholderColor3 = Warna.AbuTeks, Text = "", TextColor3 = Warna.TeksGelap,
    TextSize = 10, ClearTextOnFocus = false, LayoutOrder = 3}, scrollEmote)
  buat("UICorner", {CornerRadius = UDim.new(0, 7)}, emoteSearch)
  buat("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, emoteSearch)
  local emoteCtl = buat("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 4}, scrollEmote)
  emotePrev = buat("TextButton", {Size = UDim2.new(0.25, -3, 1, 0), BackgroundColor3 = Warna.AbuItem,
    BorderSizePixel = 0, FontFace = fnt("bold"), Text = "‹", TextColor3 = Warna.TeksGelap, TextSize = 16}, emoteCtl)
  buat("UICorner", {CornerRadius = UDim.new(0, 7)}, emotePrev)
  emotePageLabel = buat("TextLabel", {Position = UDim2.new(0.25, 2, 0, 0), Size = UDim2.new(0.5, -4, 1, 0),
    BackgroundTransparency = 1, FontFace = fnt("med"), Text = "", TextColor3 = Warna.AbuTeks, TextSize = 9}, emoteCtl)
  emoteNext = buat("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0),
    Size = UDim2.new(0.25, -3, 1, 0), BackgroundColor3 = Warna.AbuItem, BorderSizePixel = 0,
    FontFace = fnt("bold"), Text = "›", TextColor3 = Warna.TeksGelap, TextSize = 16}, emoteCtl)
  buat("UICorner", {CornerRadius = UDim.new(0, 7)}, emoteNext)
  local emoteStop = buat("TextButton", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = Warna.Merah,
    BorderSizePixel = 0, FontFace = fnt("bold"), Text = "STOP EMOTE", TextColor3 = Warna.Putih, TextSize = 10,
    LayoutOrder = 5}, scrollEmote)
  buat("UICorner", {CornerRadius = UDim.new(0, 7)}, emoteStop)
  emoteLoopButton = buat("TextButton", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = Warna.Hijau,
    BorderSizePixel = 0, FontFace = fnt("bold"), Text = "AUTO LOOP · ON", TextColor3 = Warna.Putih, TextSize = 10,
    LayoutOrder = 6}, scrollEmote)
  buat("UICorner", {CornerRadius = UDim.new(0, 7)}, emoteLoopButton)
  emoteStatus = buat("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28),
    FontFace = fnt("med"), Text = "Pilih emote untuk mulai", TextColor3 = Warna.Ungu,
    TextSize = 9, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 7}, scrollEmote)
  emoteList = buat("ScrollingFrame", {Size = UDim2.new(1, 0, 0, 370), BackgroundColor3 = Warna.AbuItem,
    BackgroundTransparency = 0.25, BorderSizePixel = 0, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
    ScrollBarThickness = 3, ScrollBarImageColor3 = Warna.Oranye, LayoutOrder = 8}, scrollEmote)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, emoteList)
  buat("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, emoteList)
  buat("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}, emoteList)
  table.insert(kontenTabs, kontenEmote)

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
  State.IsSwimming = false
  State.TitikTransparanOn = true
  State.TitikNeonOn = false
  State.KatakOn = false
  State.AutoLurusOn = false
  State.AutoLompatOn = false
  State.ItemLightOn = false
  State.HideOn  = false
  State.LWOn    = false
  State.LightOn = false
  State.MoonOn  = false
  State.TengahOn = false
  State.CuacaOn    = false
  State.TanggaOn    = false
  State.TanggaThick = 3
  State.TaliThick   = 50       -- ikut slider gabungan: 3% tangga = 50% tali
  State.PapanThick  = 5
  State.BatuThick   = 5

  lightConn = nil

  -- Baris TAB 1
  buatHeader(scrollMove, "Player")
  buatToggleRow(scrollMove, "Mode Katak (Renang Tegak)", "C", "Katak")
  buatToggleRow(scrollMove, "Auto Jalan Lurus", "L", "AutoLurus")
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
  buatToggleRow(scrollMove, "Remove Cuaca (kabut/awan)", nil, "Cuaca")
  buatHeader(scrollMove, "Lightweight")
  buatToggleRow(scrollMove, "Partikel / Bayangan / Efek", nil, "LW")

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

  -- TAB TITIK
  kontenTitik = buat("Frame", {
    Position = UDim2.new(0, 0, 0, 80), Size = UDim2.new(1, 0, 1, -110),
    BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
  }, panel)
  scrollTitik = buat("ScrollingFrame", {
    Position = UDim2.new(0, 12, 0, 2), Size = UDim2.new(1, -24, 1, -6),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
    ScrollBarImageColor3 = Warna.Hijau2, ScrollingDirection = Enum.ScrollingDirection.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
  }, kontenTitik)
  buat("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, scrollTitik)

  local titikOrder = 0
  local function titikNext() titikOrder += 1; return titikOrder end

  local titikStatus = buat("TextLabel", {
    BackgroundColor3 = Warna.AbuItem, Size = UDim2.new(1, 0, 0, 30),
    FontFace = fnt("med"), TextSize = 11, TextColor3 = Warna.TeksGelap,
    TextWrapped = true, Text = "Titik tersimpan: " .. #TITIK.poin,
    LayoutOrder = titikNext(),
  }, scrollTitik)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, titikStatus)
  buat("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, titikStatus)

  titikStatusUI = function(teks)
    if titikStatus and titikStatus.Parent then titikStatus.Text = teks .. " • Total: " .. #TITIK.poin end
  end

  local namaTitikBox = buat("TextBox", {
    BackgroundColor3 = Warna.Hitam2, Size = UDim2.new(1, 0, 0, 30),
    FontFace = fnt("reg"), TextSize = 12, TextColor3 = Warna.Putih,
    PlaceholderText = "Nama titik baru (opsional)", PlaceholderColor3 = Warna.AbuGelap,
    Text = "", ClearTextOnFocus = false, LayoutOrder = titikNext(),
  }, scrollTitik)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, namaTitikBox)

  local modeTitikBtn = buatActionRow(scrollTitik, "📍 MODE CTRL + KLIK: OFF", Warna.Hijau2, function() end)
  modeTitikBtn.LayoutOrder = titikNext()
  local function refreshModeTitik()
    modeTitikBtn.Text = TITIK.aktif and "📍 MODE CTRL + KLIK: ON" or "📍 MODE CTRL + KLIK: OFF"
    modeTitikBtn.BackgroundColor3 = TITIK.aktif and Warna.Hijau2 or Warna.Card2
  end
  modeTitikBtn.MouseButton1Click:Connect(function()
    TITIK.aktif = not TITIK.aktif; refreshModeTitik()
    titikStatusUI(TITIK.aktif and "Aktif: CTRL+klik pasang • CTRL+tahan pada titik geser • dobel klik hapus" or "Mode penempatan dimatikan")
  end)
  refreshModeTitik() -- sinkronkan tampilan tombol dengan status awal (OFF)

  buatActionRow(scrollTitik, "➕ TAMBAH DARI POSISI SAYA", Warna.Biru, function()
    local pos, normal = titikPosisiKarakter()
    if pos then titikTambah(namaTitikBox.Text, pos, normal) else titikStatusUI("Karakter belum siap") end
    namaTitikBox.Text = ""
  end).LayoutOrder = titikNext()

  buatToggleRow(scrollTitik, "Titik Transparan", nil, "TitikTransparan")
  buatToggleRow(scrollTitik, "Titik Neon Ungu", nil, "TitikNeon")

  buatActionRow(scrollTitik, "🗑 HAPUS SEMUA TITIK", Warna.Merah, function()
    for _, p in ipairs(TITIK.poin) do TITIK.hapus[#TITIK.hapus + 1] = tostring(p.id or p.name) end
    table.clear(TITIK.poin)
    titikSimpan()
    pcall(function() if type(toast) == "function" then toast("✓ Semua titik dihapus", Warna.Hijau) end end)
    titikRefreshDot()
    titikRenderUI()
    titikStatusUI("Semua titik dihapus")
  end).LayoutOrder = titikNext()

  buatActionRow(scrollTitik,"↻ URUTKAN TITIK TERDEKAT",Warna.Biru,function()
    titikUrutkanTerdekat()
    rapikanNomorTitik()
    titikRefreshDot()
    titikSimpan()
    titikRenderUI()
    if type(toast)=="function" then toast("✓ Titik diurutkan",Warna.Hijau) end
  end).LayoutOrder=titikNext()

  local titikList = buat("Frame", {
    BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = titikNext(),
  }, scrollTitik)
  buat("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, titikList)

  titikRenderUI = function()
    for _, obj in ipairs(titikList:GetChildren()) do
      if obj:IsA("Frame") then obj:Destroy() end
    end
    local daftar = {}
    for i, point in ipairs(TITIK.poin) do
      daftar[#daftar + 1] = {point = point, index = i}
    end
    for urutan, entry in ipairs(daftar) do
      local point = entry.point
      local row = buat("Frame", {
        BackgroundColor3 = Warna.AbuItem, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = urutan,
      }, titikList)
      buat("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
      local box = buat("TextBox", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 8, 0, 2),
        Size = UDim2.new(1, -120, 0, 24), FontFace = fnt("med"), TextSize = 11,
        TextColor3 = Warna.TeksGelap, TextXAlignment = Enum.TextXAlignment.Left,
        Text = point.name, ClearTextOnFocus = false,
      }, row)
      box.FocusLost:Connect(function()
        local nama = box.Text:gsub("^%s+", ""):gsub("%s+$", "")
        if nama == "" then
          box.Text = point.name
        elseif namaTitikDipakai(nama, point) then
          box.Text = point.name
          titikStatusUI("Nama titik sudah dipakai: " .. nama)
        else
          point.name = nama
          point.defaultName = namaDefaultTitik(nama)
          titikSimpan(); pcall(function() if type(toast) == "function" then toast("✓ Nama disimpan", Warna.Hijau) end end); titikRefreshDot(); titikStatusUI("Nama diubah")
        end
      end)
      local go = buat("TextButton", {
        BackgroundColor3 = Warna.Biru, Position = UDim2.new(1, -108, 0, 6),
        Size = UDim2.fromOffset(50, 28), FontFace = fnt("bold"), TextSize = 10,
        TextColor3 = Warna.Putih, Text = "KE SANA", AutoButtonColor = false,
      }, row)
      buat("UICorner", {CornerRadius = UDim.new(0, 6)}, go)
      go.MouseButton1Click:Connect(function()
        local index = titikCariIndex(point)
        if index then titikTeleport(index) end
      end)
      local del = buat("TextButton", {
        BackgroundColor3 = Warna.Merah, Position = UDim2.new(1, -53, 0, 6),
        Size = UDim2.fromOffset(45, 28), FontFace = fnt("bold"), TextSize = 10,
        TextColor3 = Warna.Putih, Text = "HAPUS", AutoButtonColor = false,
      }, row)
      buat("UICorner", {CornerRadius = UDim.new(0, 6)}, del)
      del.MouseButton1Click:Connect(function()
        local index = titikCariIndex(point)
        if index then titikHapus(index) end
      end)
    end
    titikStatusUI("Titik tersimpan: " .. #TITIK.poin)
  end
  titikRenderUI()

  -- urutan kontenTabs
  table.insert(kontenTabs, kontenTitik)
  table.insert(kontenTabs, kontenSistem)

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

  task.spawn(function()
    local namaMap = tostring(game.Name)
    pcall(function()
      local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
      if info and info.Name and #info.Name > 0 then namaMap = info.Name end
    end)
    if infoUser and infoUser.Parent then
      infoUser.Text = infoUser.Text
        .. "\n🗺️ Map: " .. namaMap .. " (" .. tostring(game.PlaceId) .. ")"
    end
  end)

  local infoFps = buat("TextLabel", {
    BackgroundColor3 = Warna.AbuItem,
    Size = UDim2.new(1, 0, 0, 26),
    FontFace = fnt("med"),
    TextSize = 12,
    TextColor3 = Warna.TeksGelap,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "📊 FPS: mengukur...",
    LayoutOrder = nextOrder(),
  }, scrollSistem)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, infoFps)
  buat("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingRight = UDim.new(0, 8)}, infoFps)

  do
    local frames, cekTerakhir = 0, os.clock()
    catat(RunService.RenderStepped:Connect(function()
      frames += 1
      local now = os.clock()
      if now - cekTerakhir >= 0.5 then
        local fps = math.floor(frames / (now - cekTerakhir) + 0.5)
        frames = 0
        cekTerakhir = now
        if infoFps and infoFps.Parent then
          infoFps.Text = "📊 FPS: " .. fps
        end
      end
    end))
  end

  -- ===== PINDAH DEVICE: EKSPOR / IMPOR TITIK (tab SYSTEM) =====
  buatHeader(scrollSistem, "Pindah Device")

  local kodeBox = buat("TextBox", {
    BackgroundColor3 = Warna.Hitam2,
    Size = UDim2.new(1, 0, 0, 90),
    FontFace = fnt("reg"), TextSize = 10, TextColor3 = Warna.Putih,
    PlaceholderText = "Kloud: kode pendek (mis. balap-2ttx-j654) muncul di sini. Impor: paste kode apa saja di sini.",
    PlaceholderColor3 = Warna.AbuGelap,
    Text = "", ClearTextOnFocus = false,
    MultiLine = true, TextWrapped = true,
    LayoutOrder = nextOrder(),
  }, scrollSistem)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, kodeBox)
  buat("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 4), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 4)}, kodeBox)

  buatActionRow(scrollSistem, "☁️ SIMPAN KE KLOUD → KODE PENDEK", Warna.Hijau2, function()
    if #TITIK.poin == 0 then
      titikStatusUI("Belum ada titik untuk disimpan ke kloud")
      pcall(function() if type(toast) == "function" then toast("Belum ada titik untuk disimpan", Warna.Kuning) end end)
      return
    end
    local kode, err = titikKloudSimpan()
    if kode then
      kodeBox.Text = kode
      titikStatusUI("Kode kloud " .. #TITIK.poin .. " titik: " .. kode .. " — pendek TETAP walau 300+ titik; paste di device lain lalu IMPOR")
      pcall(function() if type(toast) == "function" then toast("✓ Kode kloud " .. #TITIK.poin .. " titik: " .. kode, Warna.Hijau) end end)
    else
      titikStatusUI("Kloud gagal: " .. tostring(err) .. " — pakai Kode Offline / FILE")
      pcall(function() if type(toast) == "function" then toast("Kloud gagal: " .. tostring(err), Warna.Merah) end end)
    end
  end)

  buatActionRow(scrollSistem, "📤 KODE OFFLINE (semua titik, tanpa internet)", Warna.Biru, function()
    if #TITIK.poin == 0 then
      titikStatusUI("Belum ada titik untuk diekspor")
      pcall(function() if type(toast) == "function" then toast("Belum ada titik untuk diekspor", Warna.Kuning) end end)
      return
    end
    local kode = titikKodeSilau()
    kodeBox.Text = kode or ""
    if not kode then
      titikStatusUI("Gagal membuat kode SILAU (terlalu banyak titik)")
      pcall(function() if type(toast) == "function" then toast("Gagal membuat kode — pakai SIMPAN KE FILE", Warna.Merah) end end)
      return
    end
    titikStatusUI("Kode SILAU " .. #TITIK.poin .. " titik (" .. #kode .. " karakter) — 1 kode = semua titik; copy lalu bawa ke device lain")
    pcall(function() if type(toast) == "function" then toast("✓ Kode SILAU " .. #TITIK.poin .. " titik dibuat — copy lalu pindah device", Warna.Hijau) end end)
  end)

  buatActionRow(scrollSistem, "📋 COPY KODE KE CLIPBOARD", Warna.Ungu2, function()
    local teks = kodeBox.Text or ""
    if teks == "" then
      pcall(function() if type(toast) == "function" then toast("Kotak kode kosong — klik Ekspor dulu", Warna.Kuning) end end)
      return
    end
    local ok = false
    pcall(function()
      if type(setclipboard) == "function" then setclipboard(teks); ok = true
      elseif type(toclipboard) == "function" then toclipboard(teks); ok = true end
    end)
    if ok then
      pcall(function() if type(toast) == "function" then toast("✓ Kode tersalin ke clipboard", Warna.Hijau) end end)
    else
      pcall(function() if type(toast) == "function" then toast("Clipboard tidak didukung — pilih manual di kotak kode", Warna.Kuning) end end)
    end
  end)

  buatActionRow(scrollSistem, "📥 IMPOR TITIK DARI KODE", Warna.Hijau2, function()
    local teks = kodeBox.Text or ""
    if teks == "" then
      pcall(function() if type(toast) == "function" then toast("Paste kode dulu di kotak kode (tab SYSTEM)", Warna.Kuning) end end)
      return
    end
    -- KLOUD (kode pendek) / SILAU offline / T2 lama penuh-potongan / T1 base64
    local ok, info, ditambah, diperbarui = titikImporSerba(teks)
    if ok then
      if ditambah then
        titikStatusUI("Impor: +" .. ditambah .. " baru • " .. diperbarui .. " diperbarui" ..
          (info and info ~= "selesai" and (" — " .. info) or ""))
        pcall(function() if type(toast) == "function" then toast("✓ Impor: +" .. ditambah .. " baru • " .. diperbarui .. " diperbarui", Warna.Hijau) end end)
      else
        titikStatusUI(tostring(info))
        pcall(function() if type(toast) == "function" then toast("✓ " .. tostring(info), Warna.Hijau) end end)
      end
      return
    end
    titikStatusUI("Impor gagal: " .. tostring(info))
    pcall(function() if type(toast) == "function" then toast("Impor gagal: " .. tostring(info), Warna.Merah) end end)
  end)

  buatActionRow(scrollSistem, "💾 SIMPAN TITIK KE FILE (tanpa limit)", Warna.Ungu2, function()
    if #TITIK.poin == 0 then
      titikStatusUI("Belum ada titik untuk disimpan")
      pcall(function() if type(toast) == "function" then toast("Belum ada titik untuk disimpan", Warna.Kuning) end end)
      return
    end
    titikSimpanFile()
  end)

  buatActionRow(scrollSistem, "📂 IMPOR TITIK DARI FILE", Warna.Hijau2, function()
    titikImporFile()
  end)

  buatHeader(scrollSistem, "Aksi")
  buatActionRow(scrollSistem, "🔁 REJOIN SERVER  [K×2]", Warna.Biru, function() rejoin() end)
  buatActionRow(scrollSistem, "🗑️ HAPUS SCRIPT", Warna.Merah, function()
    if not _G.__ABSOLUTE_DELETE_ARMED__ then
      _G.__ABSOLUTE_DELETE_ARMED__ = true
      bunyi(CFG.SND_SNAP, 0.3, 0.8)
      toast("Tekan HAPUS sekali lagi", Warna.Merah)
      task.delay(3, function() _G.__ABSOLUTE_DELETE_ARMED__ = nil end)
    else
      _G.__ABSOLUTE_DELETE_ARMED__ = nil
      unloadScript()
    end
  end)
end -- akhir buildUI()

buildUI()
-- [16b] EMOTE CUSTOM — slot /e 9..30 =================
--  • GUI tab EMOTE: daftar bernomor 1-22 · pencarian · AUTO LOOP · STOP.
--  • CHAT: /e 9 sampai /e 30 menjalankan emote custom; /e 1 sampai /e 8 tetap bawaan
--  • H = putar ulang emote terakhir · auto-stop saat gerak · loop default ON.
local EMOTE_TERPILIH = {
  { nama = "Tinju Selebrasi Pele", id = 97163141893512 },
  { nama = "Tendangan Maut", id = 84572399075345 },
  { nama = "Senderan Kalcer V2", id = 88921491684255 },
  { nama = "Push Up Dulu", id = 70639327819779 },
  { nama = "Pose Cewek Kue", id = 96639700870222 },
  { nama = "Pose Gemoy >-<", id = 129100070542534 },
  { nama = "Pose Slay Baddie", id = 118872968335642 },
  { nama = "Joget Wish NLE", id = 78738066022233 },
  { nama = "Goyang Asik", id = 124255211130291 },
  { nama = "Goyang Santuy", id = 117001067816633 },
  { nama = "Joget Balenci", id = 95117425889132 },
  { nama = "Gaya Ulat", id = 119096405600200 },
  { nama = "Ketawa Jahat", id = 92051324918390 },
  { nama = "Jalan Mundur", id = 124799211495644 },
  { nama = "Injak-injak", id = 93001614319199 },
  { nama = "Luffy Gear 2", id = 73942924848209 },
  { nama = "Rebahan Santuy", id = 131189873868947 },
  { nama = "Duduk Nyender", id = 119841426447216 },
  { nama = "Muter Bareng Bestie", id = 80879471830819 },
  { nama = "Tangan di Pinggang", id = 71307846281220 },
  { nama = "Gelendotan Manja", id = 111905350924281 },
  { nama = "Melayang Hantu", id = 112082806790047 },
}
local EMOTE_INDEKS = {}
for i, e in ipairs(EMOTE_TERPILIH) do
  EMOTE_INDEKS[string.lower(e.nama)] = i
  EMOTE_INDEKS[tostring(e.id)] = i
end

local EMOTE_TRACK, EMOTE_ANIMATION, EMOTE_STARTING_UNTIL = nil, nil, 0
local EMOTE_LOOP = true
local lastEmoteAbsolute = nil
local function emoteStatusSet(s) if emoteStatus and emoteStatus.Parent then emoteStatus.Text = s end end
local function stopAbsoluteEmote(reason)
  local tr, an = EMOTE_TRACK, EMOTE_ANIMATION
  EMOTE_TRACK, EMOTE_ANIMATION, EMOTE_STARTING_UNTIL = nil, nil, 0
  if tr then pcall(function() tr:Stop(0.12) end); pcall(function() tr:Destroy() end) end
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
  if root then local v = root.AssemblyLinearVelocity; return (v.X*v.X + v.Z*v.Z) > 2.25 end
  return false
end
local function playAbsoluteEmote(nama, id, slot)
  local c = getChar(); local h = c and c:FindFirstChildOfClass("Humanoid")
  if not id or not h or h.Health <= 0 then emoteStatusSet("Emote/karakter tidak siap"); return false end
  if emoteBergerak(h) then emoteStatusSet("Berhenti bergerak dulu"); return false end
  stopAbsoluteEmote("ganti emote")
  local an = Instance.new("Animation"); an.Name = "SILAU_EMOTE_" .. tostring(id); an.AnimationId = "rbxassetid://" .. tostring(id)
  local animator = h:FindFirstChildOfClass("Animator") or Instance.new("Animator")
  if not animator.Parent then animator.Parent = h end
  local ok, tr = pcall(function() return animator:LoadAnimation(an) end)
  if not ok or not tr then an:Destroy(); emoteStatusSet("Gagal dimuat: asset/izin/rig"); return false end
  EMOTE_TRACK, EMOTE_ANIMATION, EMOTE_STARTING_UNTIL = tr, an, os.clock() + 1.5
  local okPlay = pcall(function() tr.Priority = Enum.AnimationPriority.Action4; tr.Looped = EMOTE_LOOP; tr:Play(0.12, 1, 1) end)
  if not okPlay then stopAbsoluteEmote("gagal diputar"); return false end
  lastEmoteAbsolute = slot
  emoteStatusSet("🎭 Memutar: " .. (slot and (slot .. ". ") or "") .. nama .. (EMOTE_LOOP and " · loop" or ""))
  return true
end
local function playEmoteSlot(slot)
  local i = tonumber(slot) and (tonumber(slot) - 8) or nil
  local e = i and EMOTE_TERPILIH[i]
  if not e then return false end
  return playAbsoluteEmote(e.nama, e.id, tonumber(slot))
end
local function setEmoteLoop(v)
  EMOTE_LOOP = v and true or false
  if emoteLoopButton and emoteLoopButton.Parent then
    emoteLoopButton.Text = EMOTE_LOOP and "AUTO LOOP · ON" or "AUTO LOOP · OFF"
    emoteLoopButton.BackgroundColor3 = EMOTE_LOOP and Warna.Hijau or Warna.AbuGelap
  end
  if EMOTE_TRACK then pcall(function() EMOTE_TRACK.Looped = EMOTE_LOOP end) end
end
function refreshAbsoluteEmotes(reset)
  if not emoteList or not emoteList.Parent then return end
  local q = string.lower(tostring(emoteSearch and emoteSearch.Text or "")); local nomor = 0
  for _, ch in ipairs(emoteList:GetChildren()) do if ch:IsA("Frame") or ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end end
  for i, e in ipairs(EMOTE_TERPILIH) do
    if q == "" or string.find(string.lower(e.nama), q, 1, true) or string.find(tostring(i + 8), q, 1, true) then
      nomor += 1
      local row = buat("Frame", {Size=UDim2.new(1,-4,0,28), BackgroundTransparency=1, LayoutOrder=nomor}, emoteList)
      local play = buat("TextButton", {Size=UDim2.new(1,0,1,0), BackgroundColor3=Warna.Putih, BackgroundTransparency=0.12,
        BorderSizePixel=0, FontFace=fnt("med"), Text="▶ "..(i + 8)..".  "..e.nama, TextColor3=Warna.TeksGelap, TextSize=10,
        TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd}, row)
      buat("UICorner", {CornerRadius=UDim.new(0,6)}, play); buat("UIPadding", {PaddingLeft=UDim.new(0,7)}, play)
      play.MouseButton1Click:Connect(function() playEmoteSlot(i + 8) end)
    end
  end
  emotePageLabel.Text = "Emote Custom · 9–30"
  if emotePrev and emotePrev.Parent then emotePrev.Visible = false end
  if emoteNext and emoteNext.Parent then emoteNext.Visible = false end
end
refreshAbsoluteEmotes(true)
emoteSearch:GetPropertyChangedSignal("Text"):Connect(function() refreshAbsoluteEmotes(false) end)
emoteLoopButton.MouseButton1Click:Connect(function() setEmoteLoop(not EMOTE_LOOP) end)
for _, child in ipairs(scrollEmote:GetChildren()) do if child:IsA("TextButton") and child.Text == "STOP EMOTE" then child.MouseButton1Click:Connect(function() stopAbsoluteEmote("manual") end) end end
catat(RunService.Heartbeat:Connect(function()
  local tr = EMOTE_TRACK; if not tr then return end
  local h = getHum(); if not h or h.Health <= 0 then stopAbsoluteEmote("karakter hilang"); return end
  if emoteBergerak(h) then stopAbsoluteEmote("karakter bergerak"); return end
  local ok, playing = pcall(function() return tr.IsPlaying end)
  if (not ok or not playing) and os.clock() >= EMOTE_STARTING_UNTIL then stopAbsoluteEmote("selesai") end
end))
catat(LocalPlayer.CharacterAdded:Connect(function() stopAbsoluteEmote("respawn") end))

-- CHAT COMMAND — /e 1..8 bawaan · /e 9..30 custom
local function emoteChatSay(s)
  emoteStatusSet(s)
end
local function handleEmoteChat(msg)
  local body = string.match(string.lower(msg), "^/e%s+(.+)%s*$")
  if not body then return end
  local nomor = string.match(body, "^(%d+)$")
  if nomor then
    local n = tonumber(nomor)
    if n >= 9 and n <= 30 then
      local e = EMOTE_TERPILIH[n - 8]
      if e then
        playEmoteSlot(n)
        emoteStatusSet("🎭 Emote ada kok: " .. n .. ". " .. e.nama)
      end
    end
    return
  end
  if body == "stop" then stopAbsoluteEmote("chat /e stop") return end
  if body == "loop" then setEmoteLoop(not EMOTE_LOOP) emoteChatSay("Auto loop: " .. (EMOTE_LOOP and "ON" or "OFF")) return end
  if body == "last" or body == "ulang" then
    if lastEmoteAbsolute then playEmoteSlot(lastEmoteAbsolute)
    else emoteChatSay("Belum ada emote terakhir") end
    return
  end
  if body == "list" then
    for i, e in ipairs(EMOTE_TERPILIH) do
      print("[SILAU] /e " .. (i + 8) .. " = " .. e.nama .. " [" .. e.id .. "]")
    end
    emoteChatSay(#EMOTE_TERPILIH .. " emote — daftar lengkap di console (F9)")
    return
  end
  -- /e <nama atau id> langsung
  local i = EMOTE_INDEKS[body] or EMOTE_INDEKS[string.gsub(body, "^/e%s*", "")]
  if i then
    emoteChatSay("/e " .. body .. " = " .. (i + 8) .. ". " .. EMOTE_TERPILIH[i].nama)
    playEmoteSlot(i + 8)
    return
  end
  emoteChatSay("Perintah tidak dikenal: /e " .. body .. " — contoh: /e 5, /e stop, /e loop, /e last, /e list")
end
catat(LocalPlayer.Chatted:Connect(handleEmoteChat))

-- KEYBIND H = putar ulang emote terakhir
catat(UserInputService.InputBegan:Connect(function(input, gameProcessed)
  if gameProcessed then return end
  if UserInputService:GetFocusedTextBox() then return end
  if input.KeyCode == Enum.KeyCode.H then
    if lastEmoteAbsolute then playEmoteSlot(lastEmoteAbsolute)
    else emoteStatusSet("H: belum ada emote terakhir — putar satu dulu") end
  end
end))

diagSet("GUI utama OK — bikin efek & notif...")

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
diagSet("efek OK — pasang logika fitur...")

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
  -- Pemakaian normal tanpa toast. Hanya operasi simpan/ekspor/impor kode titik.
  if not (msg:lower():find("kode", 1, true) or msg:lower():find("impor", 1, true)
    or msg:lower():find("simpan", 1, true) or msg:lower():find("file", 1, true)) then return end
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
    Text = teks,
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

diagSet("efek OK — pasang logika fitur...")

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
    -- Bonus hanya ketika C aktif dan karakter benar-benar sedang berenang.
    if State.KatakOn and State.IsSwimming then base = base * 1.08 end
    local target = base * CFG.SPEED_MULTIPLIER
    hum.WalkSpeed = target
    speedApplied = target
  end

  local function syncNotify(name, v, silent, label)
    local sw = Switches[name]
    if sw then sw.set(v) end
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

  Setters.TitikTransparan = function(v, silent)
    if v then
      State.TitikTransparanOn, State.TitikNeonOn = true, false
      TITIK.mode = "Transparan"
      if Switches.TitikNeon then Switches.TitikNeon.set(false) end
      if Switches.TitikTransparan then Switches.TitikTransparan.set(true) end
      titikRefreshDot()
    else
      State.TitikTransparanOn = true
      if Switches.TitikTransparan then Switches.TitikTransparan.set(true) end
    end
  end
  Setters.TitikNeon = function(v, silent)
    if v then
      State.TitikTransparanOn, State.TitikNeonOn = false, true
      TITIK.mode = "Neon Ungu"
      if Switches.TitikTransparan then Switches.TitikTransparan.set(false) end
      if Switches.TitikNeon then Switches.TitikNeon.set(true) end
      titikRefreshDot()
    else
      State.TitikNeonOn = false
      if Switches.TitikNeon then Switches.TitikNeon.set(false) end
      if not State.TitikTransparanOn then
        State.TitikTransparanOn = true
        TITIK.mode = "Transparan"
        if Switches.TitikTransparan then Switches.TitikTransparan.set(true) end
        titikRefreshDot()
      end
    end
  end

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
  end

  -- AUTO JALAN LURUS: arah dikunci saat L ditekan, input gerak membatalkan.
  -- Saat aktif, karakter juga spam lompat sampai Space ditekan manual.
  local autoLurusArah
  local function hentikanAutoLurus()
    if not State.AutoLurusOn then return end
    State.AutoLurusOn = false
    State.AutoLompatOn = false
    autoLurusArah = nil
    pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_AUTOLURUS") end)
    local h = getHum()
    if h and h.Parent then h.AutoRotate = true; h:Move(Vector3.zero, false) end
  end
  Setters.AutoLurus = function(v, silent)
    if v then
      local h, hrp = getHum(), cachedHrp
      if not (h and hrp and h.Health > 0 and not h.Sit and h:GetState() ~= Enum.HumanoidStateType.Swimming) then return end
      local look = hrp.CFrame.LookVector
      autoLurusArah = Vector3.new(look.X, 0, look.Z)
      if autoLurusArah.Magnitude < 0.01 then return end
      autoLurusArah = autoLurusArah.Unit
      State.AutoLurusOn = true
      State.AutoLompatOn = true
      h.AutoRotate = false
      -- Spam lompat berbasis pendaratan: tidak memakai timer tetap,
      -- sehingga menyesuaikan JumpPower/JumpHeight dan kondisi karakter.
      local autoLompatDiUdara = true
      local autoLompatMenunggu = false
      RunService:BindToRenderStep("ABSOLUTE_AUTOLURUS", Enum.RenderPriority.Character.Value + 1, function(dt)
        local hum, rootPart = cachedHum, cachedHrp
        if not (hum and rootPart and hum.Parent and rootPart.Parent and hum.Health > 0) then hentikanAutoLurus(); return end
        local st = hum:GetState()
        if hum.Sit or st == Enum.HumanoidStateType.Swimming then
          hentikanAutoLurus(); return
        end
        rootPart.CFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + autoLurusArah)
        hum:Move(autoLurusArah, false)
        if State.AutoLompatOn then
          local diUdara = st == Enum.HumanoidStateType.Jumping
            or st == Enum.HumanoidStateType.Freefall
            or st == Enum.HumanoidStateType.FallingDown
          if diUdara then
            autoLompatDiUdara = true
          elseif autoLompatDiUdara and not autoLompatMenunggu
            and (st == Enum.HumanoidStateType.Landed or hum.FloorMaterial ~= Enum.Material.Air) then
            autoLompatMenunggu = true
            task.delay(0.05, function()
              if State.AutoLompatOn and not State.Removed
                and hum.Parent and hum.Health > 0 and cachedHum == hum then
                hum.Jump = true
              end
              autoLompatDiUdara = false
              autoLompatMenunggu = false
            end)
          end
        else
          autoLompatDiUdara = false
          autoLompatMenunggu = false
        end
      end)
    else
      hentikanAutoLurus()
    end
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
    pcall(function() if gethui then table.insert(kandidat, gethui()) end end)
    pcall(function() table.insert(kandidat, game:GetService("CoreGui")) end)
    pcall(function() table.insert(kandidat, LocalPlayer:WaitForChild("PlayerGui", 5)) end)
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

  -- REMOVE CUACA (Atmosphere & Clouds) — Toggle 100% lokal · OFF = REALTIME
  -- OFF TIDAK memulihkan snapshot cuaca saat fitur dinyalakan, tapi sinkron
  -- ke cuaca TERKINI game: game bisa saja ganti cuaca selama fitur ON, jadi
  -- saat OFF yang disimpan hanya objek yang PALING BARU (versi basi dibuang).
  local weatherHidden = {}
  local weatherFolder = Instance.new("Folder")
  weatherFolder.Name = "__ABSOLUTE_CUACA_HIDDEN__"
  weatherFolder.Parent = Lighting
  local weatherConns = {}
  local CUACA_CONTAINERS = { Lighting, Workspace, Terrain }

  local function sembunyikanCuaca(obj)
    if not State.CuacaOn or State.Removed then return end
    if obj:IsA("Atmosphere") or obj:IsA("Clouds") then
      task.defer(function()
        if not State.CuacaOn or State.Removed then return end
        if obj.Parent and obj.Parent ~= weatherFolder then
          weatherHidden[obj] = { asli = obj.Parent, t = os.clock() }
          obj.Parent = weatherFolder
        end
      end)
    end
  end

  local function sapuCuaca()
    for _, container in ipairs(CUACA_CONTAINERS) do
      for _, obj in ipairs(container:GetChildren()) do
        if (obj:IsA("Atmosphere") or obj:IsA("Clouds")) and obj.Parent ~= weatherFolder then
          weatherHidden[obj] = { asli = obj.Parent, t = os.clock() }
          obj.Parent = weatherFolder
        end
      end
    end
  end

  local function kembalikanCuaca()
    local hidup = {}
    for obj, info in pairs(weatherHidden) do
      pcall(function()
        if obj.Parent and info and info.asli then
          obj.Parent = info.asli
          local daftar = hidup[obj.ClassName] or {}
          daftar[#daftar + 1] = { obj = obj, t = info.t }
          hidup[obj.ClassName] = daftar
        end
      end)
    end
    table.clear(weatherHidden)
    -- realtime: kalau game mengganti objek cuaca saat fitur ON (ada lebih
    -- dari satu per kelas), pertahankan yang paling baru = cuaca sekarang
    for _, daftar in pairs(hidup) do
      if #daftar > 1 then
        table.sort(daftar, function(a, b) return a.t < b.t end)
        for i = 1, #daftar - 1 do
          pcall(function() daftar[i].obj:Destroy() end)
        end
      end
    end
  end

  Setters.Cuaca = function(v, silent)
    if State.CuacaOn == v then return end
    State.CuacaOn = v
    if v then
      sapuCuaca()
      -- pantau SEMUA container: game sering spawn Clouds di Terrain, bukan Lighting
      for _, container in ipairs(CUACA_CONTAINERS) do
        table.insert(weatherConns, container.DescendantAdded:Connect(sembunyikanCuaca))
      end
      task.delay(55, function()
        if State.CuacaOn and not State.Removed then setFeature("Cuaca", false, true) end
      end)
    else
      for _, c in ipairs(weatherConns) do c:Disconnect() end
      table.clear(weatherConns)
      kembalikanCuaca()
    end
    syncNotify("Cuaca", v, silent, "Remove Cuaca")
  end

  -- LIGHTWEIGHT
  local lwEffects, lwConns = {}, {}
  local function lwDisable(obj)
    local dis = obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
      or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("PostEffect")
    if dis and lwEffects[obj] == nil then
      lwEffects[obj] = obj.Enabled
      obj.Enabled = false
    end
  end

  Setters.LW = function(v, silent)
    if State.LWOn == v then return end
    State.LWOn = v
    if v then
      Original.GlobalShadows = Lighting.GlobalShadows
      Lighting.GlobalShadows = false
      if Terrain then -- guard: script tetap jalan walau Terrain tidak ada
        Original.WaterWaveSize = Terrain.WaterWaveSize
        Original.WaterWaveSpeed = Terrain.WaterWaveSpeed
        Terrain.WaterWaveSize = 0
        Terrain.WaterWaveSpeed = 0
      end
      for _, obj in ipairs(Workspace:GetDescendants()) do lwDisable(obj) end
      for _, obj in ipairs(Lighting:GetDescendants()) do lwDisable(obj) end
      table.insert(lwConns, Workspace.DescendantAdded:Connect(function(obj) task.defer(lwDisable, obj) end))
      table.insert(lwConns, Lighting.DescendantAdded:Connect(function(obj) task.defer(lwDisable, obj) end))
    else
      if Original.GlobalShadows ~= nil then Lighting.GlobalShadows = Original.GlobalShadows end
      if Original.WaterWaveSize ~= nil then Terrain.WaterWaveSize = Original.WaterWaveSize end
      if Original.WaterWaveSpeed ~= nil then Terrain.WaterWaveSpeed = Original.WaterWaveSpeed end
      for obj, e in pairs(lwEffects) do
        pcall(function() if obj.Parent then obj.Enabled = e end end)
      end
      table.clear(lwEffects)
      for _, c in ipairs(lwConns) do c:Disconnect() end
      table.clear(lwConns)
    end
    syncNotify("LW", v, silent, "Lightweight")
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
    pcall(function() stopAbsoluteEmote("unload") end)
    State.Removed = true
    pcall(setFeature, "Moon", false, true)
    pcall(setFeature, "Tengah", false, true)
    pcall(setFeature, "Hide", false, true)
    pcall(setFeature, "Tangga", false, true) -- FIX: restore ukuran part tangga/tali/papan/batu
    pcall(setFeature, "LW", false, true)
    pcall(setFeature, "Light", false, true)
    pcall(bersihkanCahayaAuto)
    pcall(setFeature, "Cuaca", false, true)
    pcall(setFeature, "ItemLight", false, true)
    pcall(setFeature, "Katak", false, true)
    pcall(setFeature, "AutoLurus", false, true)
    pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_SHIFTLOCK") end)
    pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_MOONWALK") end)
    pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_TENGAH") end)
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
    pcall(function() if TITIK.folder then TITIK.folder:Destroy(); TITIK.folder = nil end end)
    pcall(function() if State.CuacaOn then kembalikanCuaca() end end)
    pcall(function()
      for _, c in ipairs(weatherConns) do c:Disconnect() end
      table.clear(weatherConns)
    end)
    pcall(function() if weatherFolder then weatherFolder:Destroy() weatherFolder = nil end end)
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
    if root.Visible then minimizeGui() else bukaGui() end
  end

  minBtn.MouseButton1Click:Connect(function()
    ripple(minBtn, Warna.Ungu2)
    minimizeGui()
  end)

  buatDraggable(header, root)

  -- Penempatan / geser / hapus titik kini ditangani di [6c] (dibangun bareng
  -- logika TITIK supaya akses state titik & raycast-nya langsung).

  local lastK = 0
  catat(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not UserInputService:GetFocusedTextBox() and State.AutoLurusOn
      and input.KeyCode == Enum.KeyCode.Space then
      State.AutoLompatOn = false
    end
    if not UserInputService:GetFocusedTextBox() and State.AutoLurusOn and
      (input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.S
      or input.KeyCode == Enum.KeyCode.D) then
      setFeature("AutoLurus", false, true)
      return
    end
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
    elseif input.KeyCode == Enum.KeyCode.L then
      setFeature("AutoLurus", not State.AutoLurusOn)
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
    elseif input.KeyCode == Enum.KeyCode.B then
      setFeature("Cuaca", not State.CuacaOn)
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
  diagSet("keybind OK — finalisasi...")

  setTab(1)
  task.delay(0.15, function()
    local okG, errG = pcall(bukaGui)
    if not okG then
      diagSet("GUI gagal terbuka: " .. tostring(errG), Color3.fromRGB(239, 68, 68))
      warn("[SILAU] bukaGui error: " .. tostring(errG))
    end
  end)

  print("[SILAU " .. VERSI .. "] SIAP ✔ — G = GUI | C = Katak | B = Kabut (55s) | K×2 = rejoin")
  diagHapus()
end

initLogic()
GENVS.ABSOLUTE_API = { Setters = Setters, State = State }

end, function(e)
  local teks = tostring(e)
  print("==================================================")
  print("[SILAU " .. VERSI .. "] ERROR SAAT LOAD:")
  print(teks)
  pcall(function() print(debug.traceback("", 2)) end)
  print("==================================================")
  pcall(function()
    diagSet("ERROR LOAD: " .. teks:sub(1, 260), Color3.fromRGB(239, 68, 68))
  end)
end)

if not __ABSOLUTE_LOAD_OK__ then
  warn("[SILAU " .. VERSI .. "] Script GAGAL load — banner MERAH di layar berisi errornya.")
end
