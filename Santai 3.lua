--========================================================
--  ABSOLUTE V1.2.1 — LOCAL ONLY (GABUNGAN EMOTE ENGINE V2)
--  Tab: MOVE/VISUAL • EMOTE • TITIK • SYSTEM
--  Keybind: G=GUI  Q=Speed  C=Shift  LShift=Tengah  H=Ulang emote
--           F=Moon  R=Hide  T=Cahaya  X=Resize  K×2=Rejoin
--  Chat: /e K.N = favorit · /e list · /e stop · /e loop · /e last
--========================================================
print("[Absolute V1.1] load mulai...")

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
    __dLbl.Text = "Absolute: memulai..."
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
    print("[Absolute-DIAG] " .. tostring(teks))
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

local VERSI = "V1.2.1"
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
  LED_TEXT        = "⚡ A B S O L U T E ⚡",
  SOUND_ON        = true,
  FX_LEVEL        = 1,
  SPEED_OFF   = 17.125, SPEED_ON_1  = 17.25, SPEED_ON_2  = 40,
  MOON_TURN_MAX = 12, MOON_SMOOTH = 10,
  SLT_WAKTU   = 0.25, SLT_DOT     = 7, SLT_DOT_Y   = 0.60,
  SWIM_BONUS         = 1.025,
  UI_LEBAR     = 360, UI_TINGGI    = 720,
  UI_SCALE_MIN = 0.45, UI_SCALE_MAX = 1.25,
  SND_PING   = "rbxasset://sounds/electronicpingshort.wav",
  SND_SNAP   = "rbxasset://sounds/snap.mp3",
}

local Warna = {
  Ungu      = Color3.fromRGB(124, 58, 237),
  Ungu2     = Color3.fromRGB(167, 139, 250),
  UnguMuda  = Color3.fromRGB(237, 233, 254),
  Biru      = Color3.fromRGB(37, 99, 235),
  Biru2     = Color3.fromRGB(59, 130, 246),
  BiruMuda  = Color3.fromRGB(219, 234, 254),
  Hitam     = Color3.fromRGB(12, 10, 20),
  Hitam2    = Color3.fromRGB(22, 18, 38),
  Putih     = Color3.fromRGB(255, 255, 255),
  PutihLap  = Color3.fromRGB(250, 250, 255),
  AbuMuda   = Color3.fromRGB(243, 242, 250),
  AbuItem   = Color3.fromRGB(246, 245, 252),
  TeksGelap = Color3.fromRGB(28, 24, 46),
  AbuTeks   = Color3.fromRGB(130, 125, 155),
  AbuGelap  = Color3.fromRGB(160, 155, 185),
  Merah     = Color3.fromRGB(239, 68, 68),
  MerahMuda = Color3.fromRGB(254, 202, 202),
  Hijau     = Color3.fromRGB(34, 197, 94),
  Hijau2    = Color3.fromRGB(16, 185, 129),
  HijauMuda = Color3.fromRGB(187, 247, 208),
  Kuning    = Color3.fromRGB(250, 204, 21),
  Oranye    = Color3.fromRGB(249, 115, 22),
  Gray      = Color3.fromRGB(72, 72, 94),
  Card2     = Color3.fromRGB(40, 40, 62),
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
local applySpeed, RefreshSpeed, SpeedLabel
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
local TITIK = { poin = {}, hapus = {}, aktif = false, tampilTitik = true, folder = nil }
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

local function titikSimpan()
  local data = {}
  for _, p in ipairs(TITIK.poin) do
    local normal = p.normal or Vector3.new(0, 1, 0)
    data[#data + 1] = {id = p.id, name = p.name, x = p.pos.X, y = p.pos.Y, z = p.pos.Z, nx = normal.X, ny = normal.Y, nz = normal.Z}
  end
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
        TITIK.poin[#TITIK.poin + 1] = {
          id = tostring(v.id or ("legacy-" .. (#TITIK.poin + 1) .. "-" .. math.random(1000, 9999))),
          name = tostring(v.name or ("Titik " .. (#TITIK.poin + 1))),
          defaultName = namaDefaultTitik(v.name or ("Titik " .. (#TITIK.poin + 1))),
          pos = Vector3.new(x, y, z),
          normal = Vector3.new(nx, ny, nz),
        }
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
  local dot = Instance.new("Part")
  dot.Name = "Titik_" .. tostring(nomor)
  dot:SetAttribute("id", tostring(p.id or nomor))
  dot.Shape = Enum.PartType.Ball; dot.Anchored = true
  dot.CanCollide = true; dot.CanTouch = false; dot.CanQuery = true; dot.CastShadow = false
  dot.Material = Enum.Material.Neon; dot.Color = Warna.Ungu2; dot.Size = Vector3.new(0.44, 0.44, 0.44)
  dot.CFrame = CFrame.new(p.pos + normal * 0.02) -- 0.02: cegah z-fighting di permukaan
  dot.Parent = folder
  return dot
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
-- Supaya bisa kebawa saat pindah HP/PC, titik dijadiin KODE ultra-pendek
-- (format T2, ~34 karakter/titik) yang dibelah otomatis jadi potongan
-- <= ~360 karakter -> aman di-copy walaupun clipboard cuma kuat 400-an.
-- Alternatif tanpa limit karakter: simpan/load lewat FILE.
-- (Kode lama format T1 base64-JSON TETAP bisa diimpor.)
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
local TITIK_FILE_EXPORT = "ABSOLUTE_TITIK_EXPORT.txt"

local function titikSimpanFile()
  if type(writefile) ~= "function" then
    titikStatusUI("writefile tidak didukung executor ini")
    pcall(function() if type(toast) == "function" then toast("writefile tidak didukung — pakai Ekspor potongan", Warna.Kuning) end end)
    return false
  end
  local kode = titikKodeT2()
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
  local ok, info, ditambah, diperbarui = titikImporT2(kode)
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

-- Akses cadangan dari CONSOLE executor (tanpa klik UI):
--   _G.ABSOLUTE_TitikKode()            -> cetak & return kode T2 penuh
--   _G.ABSOLUTE_TitikImpor("KODE...")  -> impor (T2 penuh/potongan, atau T1 lama)
pcall(function()
  _G.ABSOLUTE_TitikKode = function()
    local kode = titikKodeT2()
    print("[Absolute] KODE TITIK T2 (" .. #TITIK.poin .. " titik, " .. #kode .. " karakter):")
    print(kode)
    return kode
  end
  _G.ABSOLUTE_TitikImpor = function(teks)
    local ok, info, a, b = titikImporT2(teks)
    if ok and a then
      print(("[Absolute] IMPOR T2 OK: +%d baru, %d diperbarui"):format(a, b))
      return a, b, nil
    elseif ok then
      print("[Absolute] " .. tostring(info))
      return 0, 0, nil
    end
    local a1, b1, err = titikImporKode(teks)
    if err then warn("[Absolute] IMPOR GAGAL: " .. tostring(err))
    else print(("[Absolute] IMPOR OK: +%d baru, %d diperbarui"):format(a1, b1)) end
    return a1, b1, err
  end
end)

-- [6c] GESER & HAPUS TITIK LANGSUNG DI DUNIA --------------
-- Semua interaksi butuh MODE CTRL+KLIK ON (TITIK.aktif):
--  - CTRL + klik kiri pada permukaan    -> pasang titik baru
--  - CTRL + tahan pada titik lalu geser -> titik ikut mouse (jadi transparan);
--    klik dilepas: kena permukaan = nempel di situ, TIDAK kena permukaan =
--    balik ke posisi semula (anti melayang)
--  - klik kiri 2x pada titik            -> hapus titik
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
  if (obj.Name or ""):match("^Titik_%d+$") == nil then return nil end
  id = tostring(id)
  for _, p in ipairs(TITIK.poin) do
    if tostring(p.id) == id then return p end
  end
  return nil
end

local function titikDragMulai(point, part)
  titikDrag = {
    point = point,
    part = part,
    posAwal = point.pos,
    normalAwal = point.normal or Vector3.new(0, 1, 0),
    hitTerakhir = nil,
  }
  -- selama digeser: transparan + tembus, biar gak menghalangi ray & pandangan
  part.Transparency = 0.5
  part.CanCollide = false
  part.CanQuery = false
  titikStatusUI("Geser titik: " .. tostring(point.name) .. " — lepas klik untuk menempel")
end

local function titikDragGerak()
  if not titikDrag then return end
  local ray = titikMouseRay()
  if not ray then return end
  local hit = titikRaycast(ray.Origin, ray.Direction * 2000)
  if hit then
    titikDrag.hitTerakhir = hit
    local normal = hit.Normal.Unit
    titikDrag.part.CFrame = CFrame.new(hit.Position + normal * 0.02)
  end
end

local function titikDragSelesai()
  if not titikDrag then return end
  local drag = titikDrag
  titikDrag = nil
  local point = drag.point
  local hit = drag.hitTerakhir
  if hit then
    local normal = hit.Normal.Unit
    point.pos = hit.Position
    point.normal = normal
    titikSimpan()
    titikRefreshDot()
    titikRenderUI()
    titikStatusUI("Titik dipindah: " .. tostring(point.name))
    pcall(function() if type(toast) == "function" then toast("✓ Titik digeser: " .. tostring(point.name), Warna.Hijau) end end)
  else
    -- tidak pernah kena permukaan selama digeser -> posisi data tidak berubah
    titikRefreshDot()
    titikStatusUI("Tidak ada permukaan — titik balik ke posisi semula")
    pcall(function() if type(toast) == "function" then toast("Tidak ada permukaan — titik tidak jadi dipindah", Warna.Kuning) end end)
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
    if ctrl then
      if point then
        -- CTRL + klik pada titik = MULAI GESER titik itu
        titikDragMulai(point, hit.Instance)
      else
        -- CTRL + klik pada permukaan = pasang titik baru
        titikKlikDunia()
      end
      return
    end
    -- klik polos (tanpa CTRL): dobel klik pada titik = HAPUS
    local now = os.clock()
    if point and titikLastDot == point and (now - titikLastKlik) <= 0.35 then
      local index = titikCariIndex(point)
      if index then titikHapus(index) end
      titikLastDot, titikLastKlik = nil, 0
      return
    end
    titikLastDot, titikLastKlik = point, now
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
  Text = "⚡ Absolute " .. VERSI .. " ⚡",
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
    Text = "EMOTE / ANIMATION · 166 ID · 12 KATEGORI", TextXAlignment = Enum.TextXAlignment.Left,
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
      BackgroundColor3 = Warna.Gray,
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
      tween(sw, TweenInfo.new(0.15), {BackgroundColor3 = on and Warna.Hijau or Warna.Gray})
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
  State.SpeedOn = false
  State.SpeedValue = CFG.SPEED_ON_1
  State.ShiftOn = false
  State.IsSwimming = false
  State.HideOn  = false
  State.LWOn    = false
  State.LightOn = false
  State.MoonOn  = false
  State.TengahOn = false
  State.CuacaOn    = false
  State.TanggaOn    = false
  State.TanggaThick = 1
  State.TaliThick   = 50 / 3  -- ikut slider gabungan: 1% tangga = 16,67% tali
  State.PapanThick  = 5
  State.BatuThick   = 5

  lightConn = nil

  -- Baris TAB 1
  buatHeader(scrollMove, "Player")
  local _, speedLbl = buatToggleRow(scrollMove, "Speed (Q): OFF (" .. fmtNum(CFG.SPEED_OFF) .. ")", "Q", "Speed")
  SpeedLabel = speedLbl
  RefreshSpeed = buatStepperRow(scrollMove, "Speed",
    function() return State.SpeedValue end,
    function(v)
      State.SpeedValue = math.clamp(v, CFG.SPEED_ON_1, CFG.SPEED_ON_2)
      if State.SpeedOn then applySpeed() end
      if SpeedLabel and SpeedLabel.Parent then
        SpeedLabel.Text = "Speed (Q): " .. (State.SpeedOn and fmtNum(State.SpeedValue) or ("OFF (" .. fmtNum(CFG.SPEED_OFF) .. ")"))
      end
    end)
  buatToggleRow(scrollMove, "Shiftlock Mobile", "C", "Shift")
  buatToggleRow(scrollMove, "Shiftlock Tengah", "Shift", "Tengah")
  buatToggleRow(scrollMove, "Moonwalk", "F", "Moon")
  buatHeader(scrollMove, "Visual")
  buatToggleRow(scrollMove, "Hide Player + Kendaraan", "R", "Hide")
  buatToggleRow(scrollMove, "Cahaya Auto (siang/malam)", "T", "Light")
  buatToggleRow(scrollMove, "Tangga/Tali/Papan/Batu", "X", "Tangga")
  -- 1 slider gabungan Tangga + Tali: nilai = % tangga, tali otomatis x 50/3
  -- (0,5%->8,33%, 1%->16,67%, 2%->33,33%, 3%->50%, 5%->83,33%).
  -- Papan & Batu tanpa slider, pakai nilai tetap (State.PapanThick / State.BatuThick).
  buatSliderRow(scrollMove, "Tangga & Tali", 0.5, 5, 1, function(pct)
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

  buatActionRow(scrollTitik, "● TITIK: TAMPIL / SEMBUNYI", Warna.Ungu2, function()
    TITIK.tampilTitik = not TITIK.tampilTitik; titikRefreshDot()
    titikStatusUI(TITIK.tampilTitik and "Titik ditampilkan" or "Titik disembunyikan")
  end).LayoutOrder = titikNext()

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

  -- ===== PINDAH DEVICE: EKSPOR / IMPOR TITIK =====
  local ketTransfer = buat("TextLabel", {
    BackgroundColor3 = Warna.AbuItem,
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    FontFace = fnt("reg"), TextSize = 10, TextColor3 = Warna.AbuTeks,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "PINDAH DEVICE: Ekspor menghasilkan KODE PENDEK yang dibelah otomatis jadi potongan ≤ ~360 karakter (limit salin aman). Klik Ekspor berulang = potongan berikutnya; salin satu per satu ke Notes/Discord. Di device lain: paste tiap potongan ke kotak → Impor (urutan bebas, terkumpul otomatis, lengkap = langsung masuk). Alternatif TANPA limit: SIMPAN KE FILE → kirim file-nya (WA/Discord) → IMPOR DARI FILE. Kode lama format T1 (base64) tetap bisa diimpor.",
    LayoutOrder = titikNext(),
  }, scrollTitik)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, ketTransfer)
  buat("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 5), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 5)}, ketTransfer)

  local kodeBox = buat("TextBox", {
    BackgroundColor3 = Warna.Hitam2,
    Size = UDim2.new(1, 0, 0, 90),
    FontFace = fnt("reg"), TextSize = 10, TextColor3 = Warna.Putih,
    PlaceholderText = "Ekspor: potongan kode muncul di sini. Impor: paste potongan/kode satu per satu di sini.",
    PlaceholderColor3 = Warna.AbuGelap,
    Text = "", ClearTextOnFocus = false,
    MultiLine = true, TextWrapped = true,
    LayoutOrder = titikNext(),
  }, scrollTitik)
  buat("UICorner", {CornerRadius = UDim.new(0, 8)}, kodeBox)
  buat("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 4), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 4)}, kodeBox)

  local t2Siklus = 0
  buatActionRow(scrollTitik, "📤 EKSPOR TITIK → KODE", Warna.Biru, function()
    if #TITIK.poin == 0 then
      titikStatusUI("Belum ada titik untuk diekspor")
      pcall(function() if type(toast) == "function" then toast("Belum ada titik untuk diekspor", Warna.Kuning) end end)
      return
    end
    local potongan = titikPotonganT2()
    if #potongan <= 1 then
      t2Siklus = 0
      kodeBox.Text = potongan[1] or T2_PREFIX
      titikStatusUI("Kode " .. #TITIK.poin .. " titik (" .. #kodeBox.Text .. " karakter) — copy lalu bawa ke device lain")
      pcall(function() if type(toast) == "function" then toast("✓ Kode " .. #TITIK.poin .. " titik dibuat — copy lalu pindah device", Warna.Hijau) end end)
    else
      t2Siklus = (t2Siklus % #potongan) + 1
      kodeBox.Text = potongan[t2Siklus]
      titikStatusUI("Potongan " .. t2Siklus .. "/" .. #potongan .. " (" .. #kodeBox.Text .. " karakter) — copy, lalu klik Ekspor lagi untuk potongan berikutnya")
      pcall(function() if type(toast) == "function" then toast("Potongan " .. t2Siklus .. "/" .. #potongan .. " — copy ini, klik Ekspor lagi buat berikutnya", Warna.Hijau) end end)
    end
  end).LayoutOrder = titikNext()

  buatActionRow(scrollTitik, "📋 COPY KODE KE CLIPBOARD", Warna.Ungu2, function()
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
  end).LayoutOrder = titikNext()

  buatActionRow(scrollTitik, "📥 IMPOR TITIK DARI KODE", Warna.Hijau2, function()
    local teks = kodeBox.Text or ""
    if teks == "" then
      pcall(function() if type(toast) == "function" then toast("Paste kode dulu di kotak atas", Warna.Kuning) end end)
      return
    end
    -- coba format T2 (kode penuh atau potongan) dulu
    local ok, info, ditambah, diperbarui = titikImporT2(teks)
    if ok then
      if ditambah then
        titikStatusUI("Impor: +" .. ditambah .. " baru • " .. diperbarui .. " diperbarui" ..
          (info ~= "selesai" and (" — " .. info) or ""))
        pcall(function() if type(toast) == "function" then toast("✓ Impor: +" .. ditambah .. " baru • " .. diperbarui .. " diperbarui", Warna.Hijau) end end)
      else
        titikStatusUI(info) -- potongan diterima, tunggu potongan lain
        pcall(function() if type(toast) == "function" then toast("✓ " .. info, Warna.Hijau) end end)
      end
      return
    end
    -- bukan T2 -> coba format lama T1 (base64)
    local a, b, err = titikImporKode(teks)
    if err then
      titikStatusUI("Impor gagal: " .. err)
      pcall(function() if type(toast) == "function" then toast("Impor gagal: " .. err, Warna.Merah) end end)
    else
      titikStatusUI("Impor: +" .. a .. " baru • " .. b .. " diperbarui")
      pcall(function() if type(toast) == "function" then toast("✓ Impor: +" .. a .. " baru • " .. b .. " diperbarui", Warna.Hijau) end end)
    end
  end).LayoutOrder = titikNext()

  buatActionRow(scrollTitik, "💾 SIMPAN TITIK KE FILE (tanpa limit)", Warna.Ungu2, function()
    if #TITIK.poin == 0 then
      titikStatusUI("Belum ada titik untuk disimpan")
      pcall(function() if type(toast) == "function" then toast("Belum ada titik untuk disimpan", Warna.Kuning) end end)
      return
    end
    titikSimpanFile()
  end).LayoutOrder = titikNext()

  buatActionRow(scrollTitik, "📂 IMPOR TITIK DARI FILE", Warna.Hijau2, function()
    titikImporFile()
  end).LayoutOrder = titikNext()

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

  buat("TextLabel", {
    BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    FontFace = fnt("reg"), TextSize = 10, TextColor3 = Warna.AbuTeks,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "MODE CTRL + KLIK ON dulu, lalu:\n• CTRL + klik kiri pada tanah/dinding → pasang titik (dome solid, bisa diinjak)\n• CTRL + tahan pada titik lalu geser → pindahkan; lepas = nempel di permukaan, kalau tanpa permukaan balik ke posisi awal\n• Klik kiri 2× pada titik → hapus",
    LayoutOrder = titikNext(),
  }, scrollTitik)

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
    Text = "⚡ Absolute " .. VERSI .. "\n"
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
-- [16b] EMOTE ENGINE V2 — 166 emote · 12 kategori · favorit urut ====
--  • Masuk tab EMOTE di GUI (G): kategori ‹ › · pencarian · ★ favorit.
--  • Slot panggil /e K.N — K = nomor kategori (1-12), N = urutan bintang.
--  • CHAT: /e 1.2 · /e 3 · /e stop · /e loop · /e last · /e list · /e fav 1.1
--  • H = putar ulang emote terakhir · auto-stop saat gerak · loop default ON.
--  • Favorit + urutan slot tersimpan ke ABSOLUTE_EMOTE_FAVORIT.json.
local EMOTE_CATALOG = {
  [". [104540261528097]"] = 104540261528097,
  ["/e fly Admin Troll [76657362701392]"] = 76657362701392,
  ["[BEST] Big Guy - Ice Spice [DYNAMIC FACE] [118380993272935]"] = 118380993272935,
  ["[BEST] Dropkick [82682919594269]"] = 82682919594269,
  ["[NEW] She Bugging (Whatchu Gonna Do) [109202991923389]"] = 109202991923389,
  ["[⌛Limited] Electro Swing [120541378315342]"] = 120541378315342,
  ["[⌛Limited] Gangnam Style [88953933142848]"] = 88953933142848,
  ["[⌛Limited] Sturdy Dance [82070509946461]"] = 82070509946461,
  ["[⌛Limited] Wish Nle [78738066022233]"] = 78738066022233,
  ["[🤣] CHICKEN WALK MEME FUNNY EMOTE [115038458430746]"] = 115038458430746,
  ["Adorable Doll Pose [92678643553980]"] = 92678643553980,
  ["AI Jiren Dancing/It's like I'm not even here [140676483893909]"] = 140676483893909,
  ["Anime Jumping [88369277176822]"] = 88369277176822,
  ["Anime Jumping Edit [76240118616345]"] = 76240118616345,
  ["Asian Squat [131053870055600]"] = 131053870055600,
  ["Asriel Dreemurr - Idle Hyper (BUNDLE) [119591557985438]"] = 119591557985438,
  ["Aura [78651392031170]"] = 78651392031170,
  ["Aura Anime Lean Back Pose [126951018771033]"] = 126951018771033,
  ["Aura Farm Wall Pose [125895305017227]"] = 125895305017227,
  ["Aura Farming Wall Lean (1.0) Hands in pockets [116203444254891]"] = 116203444254891,
  ["Aura Float [133277145590234]"] = 133277145590234,
  ["Back To Back Duo Pose [Right] [74985625414639]"] = 74985625414639,
  ["BALENCI BALENCI BALENCI [95117425889132]"] = 95117425889132,
  ["Based Wide Stance Aura [134124062985935]"] = 134124062985935,
  ["Black Beatles - Rae Sremmurd [132498857587307]"] = 132498857587307,
  ["Bored Emo [132342479060556]"] = 132342479060556,
  ["Car Lean / Sit Pose [119841426447216]"] = 119841426447216,
  ["Car Pose Tokyo Lean V2 [88921491684255]"] = 88921491684255,
  ["Car Pose: Casual Lean (1.0) [91401947299511]"] = 91401947299511,
  ["Caramell Dansen Groove Dance [118062750839349]"] = 118062750839349,
  ["Chicken Wings Dance [97782023954697]"] = 97782023954697,
  ["Chilled Lay down Idle Pose [131189873868947]"] = 131189873868947,
  ["Chinese Dog [76315390333592]"] = 76315390333592,
  ["Cjute Peachy Groove [110273857486872]"] = 110273857486872,
  ["Clown Dance [121966230676144]"] = 121966230676144,
  ["Cooking Eggs / Pancakes [125623262069870]"] = 125623262069870,
  ["Country Blow Groove [119048086225634]"] = 119048086225634,
  ["Crossed Arms Pose [126385421115895]"] = 126385421115895,
  ["Cute [83136857925412]"] = 83136857925412,
  ["Cute Baddie [118872968335642]"] = 118872968335642,
  ["cute dancy dance [129115715729473]"] = 129115715729473,
  ["Cute Feet Kicking [124287251935400]"] = 124287251935400,
  ["Cute joy Sit [88098849069353]"] = 88098849069353,
  ["Cute Kawaii Posing >-< [129100070542534]"] = 129100070542534,
  ["Cute Kitty Profile Pose [90841867328769]"] = 90841867328769,
  ["Cutesy Model Profile Pose [97590439025193]"] = 97590439025193,
  ["Cutesy StarGazing Profile Pose [140358565677729]"] = 140358565677729,
  ["Da Hood Stomp [93001614319199]"] = 93001614319199,
  ["Dai Dai - Shakira, Burna Boy [BEST] [118023340568096]"] = 118023340568096,
  ["Dance All Night [102998462448180]"] = 102998462448180,
  ["DARE - Gorillaz [96359600530360]"] = 96359600530360,
  ["Denji Dance [139062443836718]"] = 139062443836718,
  ["Diva Float Aura [110801460703244]"] = 110801460703244,
  ["Drop Kick [84572399075345]"] = 84572399075345,
  ["effortless aura [93519896381357]"] = 93519896381357,
  ["Endless Aura Farming [81947360034005]"] = 81947360034005,
  ["Endless Aura Floating [123349905320515]"] = 123349905320515,
  ["Endless Aura Pose [104869893214178]"] = 104869893214178,
  ["EVIL J0RDAN - Carti [138328150588453]"] = 138328150588453,
  ["Fake Cry Funny [139299668562774]"] = 139299668562774,
  ["Fake Lag Disconnected [123586414695743]"] = 123586414695743,
  ["feelin myself sway [77780134372141]"] = 77780134372141,
  ["Fierce Iconic Supermodel Stretch Idle Pose [128436335892775]"] = 128436335892775,
  ["Flexy [76749625435217]"] = 76749625435217,
  ["Floating [73980801925168]"] = 73980801925168,
  ["Front Flipper 🤸꩜ [113214180861820]"] = 113214180861820,
  ["Fusion Pose Right [137101950693645]"] = 137101950693645,
  ["Ghost Floating [112082806790047]"] = 112082806790047,
  ["Goofy Dory Dance Emote [123428013394365]"] = 123428013394365,
  ["Goofy Mini 😂😆🤣 [95002611452083]"] = 95002611452083,
  ["Hand Hold Duo Pose [Right] [103957026132869]"] = 103957026132869,
  ["Hand on Hip Pose [71307846281220]"] = 71307846281220,
  ["Handstand Splits [86555010698054]"] = 86555010698054,
  ["Hang Loose Celebration (Neymar Celebration) [111505665806312]"] = 111505665806312,
  ["Happy Jump Profile Pose [98706493899364]"] = 98706493899364,
  ["Hip Sway [90093573597029]"] = 90093573597029,
  ["Hopping Dance [95654072779255]"] = 95654072779255,
  ["I Got That Feeling [124255211130291]"] = 124255211130291,
  ["I SAID NO! [119741934834886]"] = 119741934834886,
  ["Ice Spice - Get Sturdy Emote [95148674474338]"] = 95148674474338,
  ["inchworm [119096405600200]"] = 119096405600200,
  ["It's Me - ILLIT [DYNAMIC FACE] [125375550821003]"] = 125375550821003,
  ["Jump - BLACKPINK [BEST] [OG] [117722192552703]"] = 117722192552703,
  ["Jump Glitcher [138341323933735]"] = 138341323933735,
  ["Jumpstyle Dance [81289709125085]"] = 81289709125085,
  ["Kangaroo Dance [104126989157460]"] = 104126989157460,
  ["kawaii thumbnail pose [73053697314762]"] = 73053697314762,
  ["Kawaii Wave Pose [76167683097846]"] = 76167683097846,
  ["Knee Sit [135115982865895]"] = 135115982865895,
  ["Lancer - Idle pose (BUNDLE) [111561584497530]"] = 111561584497530,
  ["Lanino Idle (BUNDLE) [108163142333050]"] = 108163142333050,
  ["Laser Scan [122457526405174]"] = 122457526405174,
  ["Laugh of Power (Heyyeyaaeyaaaeyaeyaa) [92051324918390]"] = 92051324918390,
  ["Laying Face Down [97438569361582]"] = 97438569361582,
  ["LE SSERAFIM - Celebration [113593543920532]"] = 113593543920532,
  ["Left Right Dance [78139080581827]"] = 78139080581827,
  ["Mad Mew Mew - Idle (BUNDLE) [122505440603139]"] = 122505440603139,
  ["Mind Reader - Mimi Webb, Meghan Trainor [121125605696573]"] = 121125605696573,
  ["Moon Walk [124799211495644]"] = 124799211495644,
  ["Nervy Dance 🔥 [133587280116168]"] = 133587280116168,
  ["Nightrave [131557175422251]"] = 131557175422251,
  ["No Money - Galantis [107783679831311]"] = 107783679831311,
  ["One Arm Pushups [101045100649927]"] = 101045100649927,
  ["Pelé’s Air Punch - Pelé [97163141893512]"] = 97163141893512,
  ["Push Ups [70639327819779]"] = 70639327819779,
  ["Push ups [FAST] 💪 [116314387236873]"] = 116314387236873,
  ["Queen - Idle (BUNDLE) [139588750744032]"] = 139588750744032,
  ["Rebellious (Paint The Town Red) - Doja Cat [79230927190550]"] = 79230927190550,
  ["RISKY - PureSnow [137128681430516]"] = 137128681430516,
  ["Rouxls Kaard Hip Shop (BUNDLE) [98710783119738]"] = 98710783119738,
  ["Russian Kick Dance [133036484235462]"] = 133036484235462,
  ["Sad / Depressed [75424054488490]"] = 75424054488490,
  ["Sad Sit (╥﹏╥) [98705014014964]"] = 98705014014964,
  ["Scuba Nick Wilde [132061918342402]"] = 132061918342402,
  ["Sea Lion Dance [109186442038049]"] = 109186442038049,
  ["Shake [117001067816633]"] = 117001067816633,
  ["Shy Girl Pose [123866477215851]"] = 123866477215851,
  ["Sidekicks - George [127626015651428]"] = 127626015651428,
  ["Sitting Nonchalant [85866249158904]"] = 85866249158904,
  ["Ska-stra-terrestrial [105510919646688]"] = 105510919646688,
  ["Slash the Ground [79775346797632]"] = 79775346797632,
  ["Soar Above - (FLY) Quavo, Lenny Kravitz [131047776603398]"] = 131047776603398,
  ["Speed Glitcher [78451422935843]"] = 78451422935843,
  ["Speed Hacker (WORKS) [79251215296821]"] = 79251215296821,
  ["Spin Around with a Friend Matching [80879471830819]"] = 80879471830819,
  ["Strudy Smeeze [94259198919436]"] = 94259198919436,
  ["Sukuna [77210074719272]"] = 77210074719272,
  ["Sweet Sit Pose (Ledge sitting) [75141049180386]"] = 75141049180386,
  ["São Paulo Intro - The Weeknd [OG] [117364680341082]"] = 117364680341082,
  ["that girl (pharah walk) [76998363500233]"] = 76998363500233,
  ["The Bus Stop - South Prk [140394544774124]"] = 140394544774124,
  ["Therian Walk In Circle [125106309992359]"] = 125106309992359,
  ["Throw That Mfa [115913329891598]"] = 115913329891598,
  ["Tokyo Aura Car Lean [115719802373108]"] = 115719802373108,
  ["Tokyo Car Lean Pose [124749594508955]"] = 124749594508955,
  ["Trackmaker [85514254116256]"] = 85514254116256,
  ["Ultra Instinct Goku Levitating Fly Floating Pose [137090697980434]"] = 137090697980434,
  ["V Pose - Tommy [108363182190553]"] = 108363182190553,
  ["Vacation Dance [88170412640144]"] = 88170412640144,
  ["Vecna's Power Draw - Stranger Things [136653428598552]"] = 136653428598552,
  ["Wall Aura Farm Pose [136069698592286]"] = 136069698592286,
  ["Wall Lean Aura Farm [76523374039485]"] = 76523374039485,
  ["WISH NLE [113907552084372]"] = 113907552084372,
  ["Yung Blud Happier Jump [104070066030082]"] = 104070066030082,
  ["Zahide Downtown Dance [108024595311796]"] = 108024595311796,
  ["Zapper - Jump Idle (BUNDLE) [98419809870368]"] = 98419809870368,
  ["ʚ ︵ adorable princess sitting pose [76681550906006]"] = 76681550906006,
  ["•⩊• Caramelldansen (Caramell) Kawaii Dance Trend [138236864047346]"] = 138236864047346,
  ["♡ Cutesy pose [109268477786862]"] = 109268477786862,
  ["♡': Cute Celebration Profile Pose [72316480111505]"] = 72316480111505,
  ["♡': Cutest Kitten Profile Pose [136423509448859]"] = 136423509448859,
  ["♡': Darling Girl Profile Pose [135413693145639]"] = 135413693145639,
  ["♡': IT Girl Profile Pose [96639700870222]"] = 96639700870222,
  ["⚓ Luffy 2nd Gear 🌴🏴☠️ Gomu Gomu no Mi [73942924848209]"] = 73942924848209,
  ["✅ Dab [124562197841731]"] = 124562197841731,
  ["✅ Push Up [80326183054599]"] = 80326183054599,
  ["❤️ Hugging Emote [116868248398819]"] = 116868248398819,
  ["👃 Smelly Wave [139362596300481]"] = 139362596300481,
  ["💕 Hug [Player 2] [95247520541805]"] = 95247520541805,
  ["🔥 Crossed Arms Aura [104412148235163]"] = 104412148235163,
  ["🔥 FAST PUSH UP ⚡ FUNNY MEME EMOTE [114619841039119]"] = 114619841039119,
  ["🕷️Jumping Spider Emote [124143859085851]"] = 124143859085851,
  ["😂 GOOFY CHICKEN WALK! 🐔 BIRD WALK [76433377751610]"] = 76433377751610,
  ["🤠 Cowboy Tipping Hat #2 [81056232223392]"] = 81056232223392,
  ["🤣 GOOFY FLAP FLY ANIME - FUNNY MEME [73170891114271]"] = 73170891114271,
  ["🥺 Clingy Leg Hug [111905350924281]"] = 111905350924281,
}
local EMOTE_CATEGORY = {
  [". [104540261528097]"] = "EMOTION & LAINNYA",
  ["/e fly Admin Troll [76657362701392]"] = "MM2 / TROLL / HIDE / GLITCH",
  ["[BEST] Big Guy - Ice Spice [DYNAMIC FACE] [118380993272935]"] = "EMOTION & LAINNYA",
  ["[BEST] Dropkick [82682919594269]"] = "SPORT, ACTION & WORK",
  ["[NEW] She Bugging (Whatchu Gonna Do) [109202991923389]"] = "EMOTION & LAINNYA",
  ["[⌛Limited] Electro Swing [120541378315342]"] = "EMOTION & LAINNYA",
  ["[⌛Limited] Gangnam Style [88953933142848]"] = "EMOTION & LAINNYA",
  ["[⌛Limited] Sturdy Dance [82070509946461]"] = "DANCE & GROOVE",
  ["[⌛Limited] Wish Nle [78738066022233]"] = "EMOTION & LAINNYA",
  ["[🤣] CHICKEN WALK MEME FUNNY EMOTE [115038458430746]"] = "ANIMAL & FURRY",
  ["Adorable Doll Pose [92678643553980]"] = "POSE & AURA",
  ["AI Jiren Dancing/It's like I'm not even here [140676483893909]"] = "EMOTION & LAINNYA",
  ["Anime Jumping [88369277176822]"] = "SPORT, ACTION & WORK",
  ["Anime Jumping Edit [76240118616345]"] = "SPORT, ACTION & WORK",
  ["Asian Squat [131053870055600]"] = "SIT, LAY & KNEEL",
  ["Asriel Dreemurr - Idle Hyper (BUNDLE) [119591557985438]"] = "POSE & AURA",
  ["Aura [78651392031170]"] = "POSE & AURA",
  ["Aura Anime Lean Back Pose [126951018771033]"] = "POSE & AURA",
  ["Aura Farm Wall Pose [125895305017227]"] = "POSE & AURA",
  ["Aura Farming Wall Lean (1.0) Hands in pockets [116203444254891]"] = "HUG, DUO & SOCIAL",
  ["Aura Float [133277145590234]"] = "FLY & FLOAT",
  ["Back To Back Duo Pose [Right] [74985625414639]"] = "HUG, DUO & SOCIAL",
  ["BALENCI BALENCI BALENCI [95117425889132]"] = "EMOTION & LAINNYA",
  ["Based Wide Stance Aura [134124062985935]"] = "POSE & AURA",
  ["Black Beatles - Rae Sremmurd [132498857587307]"] = "EMOTION & LAINNYA",
  ["Bored Emo [132342479060556]"] = "EMOTION & LAINNYA",
  ["Car Lean / Sit Pose [119841426447216]"] = "SIT, LAY & KNEEL",
  ["Car Pose Tokyo Lean V2 [88921491684255]"] = "SPORT, ACTION & WORK",
  ["Car Pose: Casual Lean (1.0) [91401947299511]"] = "SPORT, ACTION & WORK",
  ["Caramell Dansen Groove Dance [118062750839349]"] = "SPORT, ACTION & WORK",
  ["Chicken Wings Dance [97782023954697]"] = "ANIMAL & FURRY",
  ["Chilled Lay down Idle Pose [131189873868947]"] = "SIT, LAY & KNEEL",
  ["Chinese Dog [76315390333592]"] = "ANIMAL & FURRY",
  ["Cjute Peachy Groove [110273857486872]"] = "DANCE & GROOVE",
  ["Clown Dance [121966230676144]"] = "DANCE & GROOVE",
  ["Cooking Eggs / Pancakes [125623262069870]"] = "SPORT, ACTION & WORK",
  ["Country Blow Groove [119048086225634]"] = "DANCE & GROOVE",
  ["Crossed Arms Pose [126385421115895]"] = "POSE & AURA",
  ["Cute [83136857925412]"] = "POSE & AURA",
  ["Cute Baddie [118872968335642]"] = "POSE & AURA",
  ["cute dancy dance [129115715729473]"] = "DANCE & GROOVE",
  ["Cute Feet Kicking [124287251935400]"] = "SPORT, ACTION & WORK",
  ["Cute joy Sit [88098849069353]"] = "SIT, LAY & KNEEL",
  ["Cute Kawaii Posing >-< [129100070542534]"] = "POSE & AURA",
  ["Cute Kitty Profile Pose [90841867328769]"] = "ANIMAL & FURRY",
  ["Cutesy Model Profile Pose [97590439025193]"] = "POSE & AURA",
  ["Cutesy StarGazing Profile Pose [140358565677729]"] = "POSE & AURA",
  ["Da Hood Stomp [93001614319199]"] = "EMOTION & LAINNYA",
  ["Dai Dai - Shakira, Burna Boy [BEST] [118023340568096]"] = "EMOTION & LAINNYA",
  ["Dance All Night [102998462448180]"] = "DANCE & GROOVE",
  ["DARE - Gorillaz [96359600530360]"] = "ANIMAL & FURRY",
  ["Denji Dance [139062443836718]"] = "DANCE & GROOVE",
  ["Diva Float Aura [110801460703244]"] = "FLY & FLOAT",
  ["Drop Kick [84572399075345]"] = "SPORT, ACTION & WORK",
  ["effortless aura [93519896381357]"] = "POSE & AURA",
  ["Endless Aura Farming [81947360034005]"] = "POSE & AURA",
  ["Endless Aura Floating [123349905320515]"] = "FLY & FLOAT",
  ["Endless Aura Pose [104869893214178]"] = "POSE & AURA",
  ["EVIL J0RDAN - Carti [138328150588453]"] = "SPORT, ACTION & WORK",
  ["Fake Cry Funny [139299668562774]"] = "EMOTION & LAINNYA",
  ["Fake Lag Disconnected [123586414695743]"] = "MM2 / TROLL / HIDE / GLITCH",
  ["feelin myself sway [77780134372141]"] = "DANCE & GROOVE",
  ["Fierce Iconic Supermodel Stretch Idle Pose [128436335892775]"] = "POSE & AURA",
  ["Flexy [76749625435217]"] = "POSE & AURA",
  ["Floating [73980801925168]"] = "FLY & FLOAT",
  ["Front Flipper 🤸꩜ [113214180861820]"] = "SPORT, ACTION & WORK",
  ["Fusion Pose Right [137101950693645]"] = "POSE & AURA",
  ["Ghost Floating [112082806790047]"] = "FLY & FLOAT",
  ["Goofy Dory Dance Emote [123428013394365]"] = "MM2 / TROLL / HIDE / GLITCH",
  ["Goofy Mini 😂😆🤣 [95002611452083]"] = "MM2 / TROLL / HIDE / GLITCH",
  ["Hand Hold Duo Pose [Right] [103957026132869]"] = "HUG, DUO & SOCIAL",
  ["Hand on Hip Pose [71307846281220]"] = "HUG, DUO & SOCIAL",
  ["Handstand Splits [86555010698054]"] = "HUG, DUO & SOCIAL",
  ["Hang Loose Celebration (Neymar Celebration) [111505665806312]"] = "ANIMAL & FURRY",
  ["Happy Jump Profile Pose [98706493899364]"] = "SPORT, ACTION & WORK",
  ["Hip Sway [90093573597029]"] = "DANCE & GROOVE",
  ["Hopping Dance [95654072779255]"] = "DANCE & GROOVE",
  ["I Got That Feeling [124255211130291]"] = "EMOTION & LAINNYA",
  ["I SAID NO! [119741934834886]"] = "EMOTION & LAINNYA",
  ["Ice Spice - Get Sturdy Emote [95148674474338]"] = "DANCE & GROOVE",
  ["inchworm [119096405600200]"] = "EMOTION & LAINNYA",
  ["It's Me - ILLIT [DYNAMIC FACE] [125375550821003]"] = "K-POP & POP MUSIC",
  ["Jump - BLACKPINK [BEST] [OG] [117722192552703]"] = "K-POP & POP MUSIC",
  ["Jump Glitcher [138341323933735]"] = "MM2 / TROLL / HIDE / GLITCH",
  ["Jumpstyle Dance [81289709125085]"] = "SPORT, ACTION & WORK",
  ["Kangaroo Dance [104126989157460]"] = "DANCE & GROOVE",
  ["kawaii thumbnail pose [73053697314762]"] = "POSE & AURA",
  ["Kawaii Wave Pose [76167683097846]"] = "HUG, DUO & SOCIAL",
  ["Knee Sit [135115982865895]"] = "SIT, LAY & KNEEL",
  ["Lancer - Idle pose (BUNDLE) [111561584497530]"] = "POSE & AURA",
  ["Lanino Idle (BUNDLE) [108163142333050]"] = "POSE & AURA",
  ["Laser Scan [122457526405174]"] = "EMOTION & LAINNYA",
  ["Laugh of Power (Heyyeyaaeyaaaeyaeyaa) [92051324918390]"] = "EMOTION & LAINNYA",
  ["Laying Face Down [97438569361582]"] = "SIT, LAY & KNEEL",
  ["LE SSERAFIM - Celebration [113593543920532]"] = "K-POP & POP MUSIC",
  ["Left Right Dance [78139080581827]"] = "DANCE & GROOVE",
  ["Mad Mew Mew - Idle (BUNDLE) [122505440603139]"] = "POSE & AURA",
  ["Mind Reader - Mimi Webb, Meghan Trainor [121125605696573]"] = "EMOTION & LAINNYA",
  ["Moon Walk [124799211495644]"] = "EMOTION & LAINNYA",
  ["Nervy Dance 🔥 [133587280116168]"] = "DANCE & GROOVE",
  ["Nightrave [131557175422251]"] = "EMOTION & LAINNYA",
  ["No Money - Galantis [107783679831311]"] = "EMOTION & LAINNYA",
  ["One Arm Pushups [101045100649927]"] = "SPORT, ACTION & WORK",
  ["Pelé’s Air Punch - Pelé [97163141893512]"] = "SPORT, ACTION & WORK",
  ["Push Ups [70639327819779]"] = "SPORT, ACTION & WORK",
  ["Push ups [FAST] 💪 [116314387236873]"] = "SPORT, ACTION & WORK",
  ["Queen - Idle (BUNDLE) [139588750744032]"] = "POSE & AURA",
  ["Rebellious (Paint The Town Red) - Doja Cat [79230927190550]"] = "ANIMAL & FURRY",
  ["RISKY - PureSnow [137128681430516]"] = "EMOTION & LAINNYA",
  ["Rouxls Kaard Hip Shop (BUNDLE) [98710783119738]"] = "EMOTION & LAINNYA",
  ["Russian Kick Dance [133036484235462]"] = "SPORT, ACTION & WORK",
  ["Sad / Depressed [75424054488490]"] = "EMOTION & LAINNYA",
  ["Sad Sit (╥﹏╥) [98705014014964]"] = "SIT, LAY & KNEEL",
  ["Scuba Nick Wilde [132061918342402]"] = "EMOTION & LAINNYA",
  ["Sea Lion Dance [109186442038049]"] = "ANIMAL & FURRY",
  ["Shake [117001067816633]"] = "EMOTION & LAINNYA",
  ["Shy Girl Pose [123866477215851]"] = "POSE & AURA",
  ["Sidekicks - George [127626015651428]"] = "SPORT, ACTION & WORK",
  ["Sitting Nonchalant [85866249158904]"] = "SIT, LAY & KNEEL",
  ["Ska-stra-terrestrial [105510919646688]"] = "EMOTION & LAINNYA",
  ["Slash the Ground [79775346797632]"] = "EMOTION & LAINNYA",
  ["Soar Above - (FLY) Quavo, Lenny Kravitz [131047776603398]"] = "FLY & FLOAT",
  ["Speed Glitcher [78451422935843]"] = "MM2 / TROLL / HIDE / GLITCH",
  ["Speed Hacker (WORKS) [79251215296821]"] = "EMOTION & LAINNYA",
  ["Spin Around with a Friend Matching [80879471830819]"] = "HUG, DUO & SOCIAL",
  ["Strudy Smeeze [94259198919436]"] = "EMOTION & LAINNYA",
  ["Sukuna [77210074719272]"] = "ANIME & GAME",
  ["Sweet Sit Pose (Ledge sitting) [75141049180386]"] = "SIT, LAY & KNEEL",
  ["São Paulo Intro - The Weeknd [OG] [117364680341082]"] = "K-POP & POP MUSIC",
  ["that girl (pharah walk) [76998363500233]"] = "EMOTION & LAINNYA",
  ["The Bus Stop - South Prk [140394544774124]"] = "EMOTION & LAINNYA",
  ["Therian Walk In Circle [125106309992359]"] = "ANIMAL & FURRY",
  ["Throw That Mfa [115913329891598]"] = "EMOTION & LAINNYA",
  ["Tokyo Aura Car Lean [115719802373108]"] = "SPORT, ACTION & WORK",
  ["Tokyo Car Lean Pose [124749594508955]"] = "SPORT, ACTION & WORK",
  ["Trackmaker [85514254116256]"] = "EMOTION & LAINNYA",
  ["Ultra Instinct Goku Levitating Fly Floating Pose [137090697980434]"] = "ANIME & GAME",
  ["V Pose - Tommy [108363182190553]"] = "POSE & AURA",
  ["Vacation Dance [88170412640144]"] = "ANIMAL & FURRY",
  ["Vecna's Power Draw - Stranger Things [136653428598552]"] = "EMOTION & LAINNYA",
  ["Wall Aura Farm Pose [136069698592286]"] = "POSE & AURA",
  ["Wall Lean Aura Farm [76523374039485]"] = "POSE & AURA",
  ["WISH NLE [113907552084372]"] = "EMOTION & LAINNYA",
  ["Yung Blud Happier Jump [104070066030082]"] = "SPORT, ACTION & WORK",
  ["Zahide Downtown Dance [108024595311796]"] = "MM2 / TROLL / HIDE / GLITCH",
  ["Zapper - Jump Idle (BUNDLE) [98419809870368]"] = "SPORT, ACTION & WORK",
  ["ʚ ︵ adorable princess sitting pose [76681550906006]"] = "SIT, LAY & KNEEL",
  ["•⩊• Caramelldansen (Caramell) Kawaii Dance Trend [138236864047346]"] = "SPORT, ACTION & WORK",
  ["♡ Cutesy pose [109268477786862]"] = "POSE & AURA",
  ["♡': Cute Celebration Profile Pose [72316480111505]"] = "ANIMAL & FURRY",
  ["♡': Cutest Kitten Profile Pose [136423509448859]"] = "ANIMAL & FURRY",
  ["♡': Darling Girl Profile Pose [135413693145639]"] = "POSE & AURA",
  ["♡': IT Girl Profile Pose [96639700870222]"] = "POSE & AURA",
  ["⚓ Luffy 2nd Gear 🌴🏴☠️ Gomu Gomu no Mi [73942924848209]"] = "ANIME & GAME",
  ["✅ Dab [124562197841731]"] = "EMOTION & LAINNYA",
  ["✅ Push Up [80326183054599]"] = "SPORT, ACTION & WORK",
  ["❤️ Hugging Emote [116868248398819]"] = "HUG, DUO & SOCIAL",
  ["👃 Smelly Wave [139362596300481]"] = "HUG, DUO & SOCIAL",
  ["💕 Hug [Player 2] [95247520541805]"] = "HUG, DUO & SOCIAL",
  ["🔥 Crossed Arms Aura [104412148235163]"] = "POSE & AURA",
  ["🔥 FAST PUSH UP ⚡ FUNNY MEME EMOTE [114619841039119]"] = "SPORT, ACTION & WORK",
  ["🕷️Jumping Spider Emote [124143859085851]"] = "ANIMAL & FURRY",
  ["😂 GOOFY CHICKEN WALK! 🐔 BIRD WALK [76433377751610]"] = "MM2 / TROLL / HIDE / GLITCH",
  ["🤠 Cowboy Tipping Hat #2 [81056232223392]"] = "EMOTION & LAINNYA",
  ["🤣 GOOFY FLAP FLY ANIME - FUNNY MEME [73170891114271]"] = "MM2 / TROLL / HIDE / GLITCH",
  ["🥺 Clingy Leg Hug [111905350924281]"] = "HUG, DUO & SOCIAL",
}
local EMOTE_KAT_DAFTAR = {
  "DANCE & GROOVE",
  "K-POP & POP MUSIC",
  "ANIME & GAME",
  "POSE & AURA",
  "FLY & FLOAT",
  "SIT, LAY & KNEEL",
  "MM2 / TROLL / HIDE / GLITCH",
  "HUG, DUO & SOCIAL",
  "HORROR & MONSTER",
  "ANIMAL & FURRY",
  "SPORT, ACTION & WORK",
  "EMOTION & LAINNYA",
}
local EMOTE_ORDER = {}
for name in pairs(EMOTE_CATALOG) do EMOTE_ORDER[#EMOTE_ORDER + 1] = name end
table.sort(EMOTE_ORDER, function(a,b) return string.lower(a) < string.lower(b) end)
local EMOTE_CATEGORY_ORDER, EMOTE_CATEGORY_PAGE = {}, 1
do
  local catSet = { ["★ FAVORIT"] = true }
  for _, name in ipairs(EMOTE_ORDER) do catSet[EMOTE_CATEGORY[name] or "LAINNYA"] = true end
  for category in pairs(catSet) do EMOTE_CATEGORY_ORDER[#EMOTE_CATEGORY_ORDER + 1] = category end
  table.sort(EMOTE_CATEGORY_ORDER, function(a,b) if a == "★ FAVORIT" then return false elseif b == "★ FAVORIT" then return true end return string.lower(a) < string.lower(b) end)
end

-- FAVORIT: set + daftar urut (urutan bintang = urutan slot /e K.N)
local EMOTE_FAVORITES, EMOTE_FAV_LIST, EMOTE_FAV_FILE = {}, {}, "ABSOLUTE_EMOTE_FAVORIT.json"
do
  local sudah = {}
  local ok = pcall(function()
    if type(readfile) == "function" and type(isfile) == "function" and isfile(EMOTE_FAV_FILE) then
      local data = HttpService:JSONDecode(readfile(EMOTE_FAV_FILE))
      if type(data) == "table" then
        for _, nm in ipairs(data) do
          if EMOTE_CATALOG[nm] and not sudah[nm] then
            sudah[nm] = true
            EMOTE_FAVORITES[nm] = true
            EMOTE_FAV_LIST[#EMOTE_FAV_LIST + 1] = nm
          end
        end
      end
    end
  end)
  -- favorit versi lama (GENVS) — kuncinya kadang berawalan "/e "
  local lama = (type(GENVS.ABSOLUTE_EMOTE_FAVORITES) == "table") and GENVS.ABSOLUTE_EMOTE_FAVORITES or {}
  for nm in pairs(lama) do
    local bersih = string.match(nm, "^/e%s+(.+)$") or nm
    if EMOTE_CATALOG[bersih] and not sudah[bersih] then
      sudah[bersih] = true
      EMOTE_FAVORITES[bersih] = true
      EMOTE_FAV_LIST[#EMOTE_FAV_LIST + 1] = bersih
    end
  end
end
GENVS.ABSOLUTE_EMOTE_FAVORITES = EMOTE_FAVORITES
local function emoteSaveFav()
  GENVS.ABSOLUTE_EMOTE_FAVORITES = EMOTE_FAVORITES
  if type(writefile) == "function" then
    pcall(function() writefile(EMOTE_FAV_FILE, HttpService:JSONEncode(EMOTE_FAV_LIST)) end)
  end
end
local EMOTE_KAT_INDEX = {}
for i, kat in ipairs(EMOTE_KAT_DAFTAR) do EMOTE_KAT_INDEX[kat] = i end
local function rebuildEmoteSlot()
  local per = {}
  for _, nm in ipairs(EMOTE_FAV_LIST) do
    local k = EMOTE_KAT_INDEX[EMOTE_CATEGORY[nm]]
    if k then
      per[k] = per[k] or {}
      per[k][#per[k] + 1] = nm
    end
  end
  local slot = {}
  for k, lst in pairs(per) do
    for i, nm in ipairs(lst) do slot[nm] = k .. "." .. i end
  end
  return slot
end
local EMOTE_SLOT = rebuildEmoteSlot()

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
local function playAbsoluteEmote(name)
  local id = EMOTE_CATALOG[name]; local c = getChar(); local h = c and c:FindFirstChildOfClass("Humanoid")
  if not id or not h or h.Health <= 0 then emoteStatusSet("Emote/karakter tidak siap"); return false end
  if emoteBergerak(h) then emoteStatusSet("Berhenti bergerak dulu"); return false end
  stopAbsoluteEmote("ganti emote")
  local an = Instance.new("Animation"); an.Name = "ABSOLUTE_EMOTE_" .. tostring(id); an.AnimationId = "rbxassetid://" .. tostring(id)
  local animator = h:FindFirstChildOfClass("Animator") or Instance.new("Animator")
  if not animator.Parent then animator.Parent = h end
  local ok, tr = pcall(function() return animator:LoadAnimation(an) end)
  if not ok or not tr then an:Destroy(); emoteStatusSet("Gagal dimuat: asset/izin/rig"); return false end
  EMOTE_TRACK, EMOTE_ANIMATION, EMOTE_STARTING_UNTIL = tr, an, os.clock() + 1.5
  local okPlay = pcall(function() tr.Priority = Enum.AnimationPriority.Action4; tr.Looped = EMOTE_LOOP; tr:Play(0.12, 1, 1) end)
  if not okPlay then stopAbsoluteEmote("gagal diputar"); return false end
  lastEmoteAbsolute = name
  local kode = EMOTE_SLOT[name]
  emoteStatusSet("Memutar: " .. (kode and ("[" .. kode .. "] ") or "") .. name .. (EMOTE_LOOP and " · loop" or ""))
  return true
end
local function setEmoteLoop(v)
  EMOTE_LOOP = v and true or false
  if emoteLoopButton and emoteLoopButton.Parent then
    emoteLoopButton.Text = EMOTE_LOOP and "AUTO LOOP · ON" or "AUTO LOOP · OFF"
    emoteLoopButton.BackgroundColor3 = EMOTE_LOOP and Warna.Hijau or Warna.AbuGelap
  end
  if EMOTE_TRACK then pcall(function() EMOTE_TRACK.Looped = EMOTE_LOOP end) end
end
local function toggleFavorite(name)
  if EMOTE_FAVORITES[name] then
    EMOTE_FAVORITES[name] = nil
    for i, v in ipairs(EMOTE_FAV_LIST) do
      if v == name then table.remove(EMOTE_FAV_LIST, i) break end
    end
  else
    EMOTE_FAVORITES[name] = true
    EMOTE_FAV_LIST[#EMOTE_FAV_LIST + 1] = name
  end
  EMOTE_SLOT = rebuildEmoteSlot()
  emoteSaveFav()
  refreshAbsoluteEmotes(false)
  emoteStatusSet(EMOTE_FAVORITES[name] and ("★ [" .. (EMOTE_SLOT[name] or "?") .. "] " .. name) or ("Dihapus dari Favorit: " .. name))
end
function refreshAbsoluteEmotes(reset)
  if not emoteList or not emoteList.Parent then return end
  if reset then EMOTE_CATEGORY_PAGE = 1 end
  local category = EMOTE_CATEGORY_ORDER[EMOTE_CATEGORY_PAGE] or "★ FAVORIT"
  local q = string.lower(tostring(emoteSearch and emoteSearch.Text or "")); local names = {}
  if category == "★ FAVORIT" then
    -- urut tampil = urutan bintang (= urutan slot /e)
    for _, n in ipairs(EMOTE_FAV_LIST) do
      if EMOTE_FAVORITES[n] and EMOTE_CATALOG[n] and (q == "" or string.find(string.lower(n), q, 1, true)) then names[#names+1] = n end
    end
  else
    for _, n in ipairs(EMOTE_ORDER) do
      if EMOTE_CATEGORY[n] == category and (q == "" or string.find(string.lower(n), q, 1, true)) then names[#names+1] = n end
    end
  end
  for _, ch in ipairs(emoteList:GetChildren()) do if ch:IsA("Frame") or ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end end
  for i,n in ipairs(names) do
    local kode = EMOTE_SLOT[n]
    local row = buat("Frame", {Size=UDim2.new(1,-4,0,28), BackgroundTransparency=1, LayoutOrder=i}, emoteList)
    local play = buat("TextButton", {Size=UDim2.new(1,-32,1,0), BackgroundColor3=Warna.Putih, BackgroundTransparency=0.12,
      BorderSizePixel=0, FontFace=fnt("med"), Text="▶ "..(kode and ("["..kode.."]  ") or "")..n, TextColor3=Warna.TeksGelap, TextSize=9,
      TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd}, row)
    buat("UICorner", {CornerRadius=UDim.new(0,6)}, play); buat("UIPadding", {PaddingLeft=UDim.new(0,7)}, play)
    play.MouseButton1Click:Connect(function() playAbsoluteEmote(n) end)
    local fav = buat("TextButton", {AnchorPoint=Vector2.new(1,0), Position=UDim2.new(1,0,0,0), Size=UDim2.new(0,28,1,0),
      BackgroundColor3=EMOTE_FAVORITES[n] and Warna.Kuning or Warna.AbuItem, BorderSizePixel=0, FontFace=fnt("bold"),
      Text=EMOTE_FAVORITES[n] and "★" or "☆", TextColor3=Warna.TeksGelap, TextSize=15}, row)
    buat("UICorner", {CornerRadius=UDim.new(0,6)}, fav); fav.MouseButton1Click:Connect(function() toggleFavorite(n) end)
  end
  local total = #names
  emotePageLabel.Text = string.format("%s · %d emote", category, total)
  emotePrev.AutoButtonColor = EMOTE_CATEGORY_PAGE > 1
  emoteNext.AutoButtonColor = EMOTE_CATEGORY_PAGE < #EMOTE_CATEGORY_ORDER
end
refreshAbsoluteEmotes(true)
emoteSearch:GetPropertyChangedSignal("Text"):Connect(function() refreshAbsoluteEmotes(false) end)
emotePrev.MouseButton1Click:Connect(function() EMOTE_CATEGORY_PAGE=math.max(1,EMOTE_CATEGORY_PAGE-1); refreshAbsoluteEmotes(false) end)
emoteNext.MouseButton1Click:Connect(function() EMOTE_CATEGORY_PAGE=math.min(#EMOTE_CATEGORY_ORDER,EMOTE_CATEGORY_PAGE+1); refreshAbsoluteEmotes(false) end)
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

-- CHAT COMMAND — /e K.N · /e K · /e stop · /e loop · /e last · /e list · /e fav K.N
local function emoteChatSay(s)
  emoteStatusSet(s)
  pcall(function()
    local tcs = game:GetService("TextChatService")
    local tc = tcs:FindFirstChild("TextChannels")
    local general = tc and tc:FindFirstChild("RBXGeneral")
    if general then general:DisplaySystemMessage("<font color=\"#a78bfa\">[EMOTE]</font> " .. s) end
  end)
end
local function emoteFavSlotList(k)
  local kat = EMOTE_KAT_DAFTAR[k]
  if not kat then return nil, nil end
  local lst = {}
  for _, nm in ipairs(EMOTE_FAV_LIST) do
    if EMOTE_CATEGORY[nm] == kat then lst[#lst + 1] = nm end
  end
  return lst, kat
end
local function emotePlaySlot(k, n)
  local lst, kat = emoteFavSlotList(k)
  if not kat then
    emoteChatSay("Kategori " .. k .. " tidak ada (nomor 1-" .. #EMOTE_KAT_DAFTAR .. ")")
    return
  end
  if lst[n] then
    emoteChatSay("/e " .. k .. "." .. n .. " = " .. lst[n])
    playAbsoluteEmote(lst[n])
    return
  end
  if #lst == 0 then
    -- kategori belum punya favorit sama sekali -> pakai urutan alfabetis kategori
    for _, nm in ipairs(EMOTE_ORDER) do
      if EMOTE_CATEGORY[nm] == kat then
        local idx = 0
        for _, m in ipairs(EMOTE_ORDER) do
          if EMOTE_CATEGORY[m] == kat then
            idx = idx + 1
            if idx == n then
              emoteChatSay("/e " .. k .. "." .. n .. " = " .. m .. "  (bukan favorit)")
              playAbsoluteEmote(m)
              return
            end
          end
        end
      end
    end
    emoteChatSay("Slot " .. k .. "." .. n .. " di luar daftar (kategori kosong)")
    return
  end
  emoteChatSay("Slot " .. k .. "." .. n .. " kosong — \"" .. kat .. "\" punya " .. #lst .. " favorit")
end
local function handleEmoteChat(msg)
  local body = string.match(string.lower(msg), "^/e%s+(.+)%s*$")
  if not body then return end
  local k, n = string.match(body, "^(%d+)%.(%d+)$")
  if k and n then emotePlaySlot(tonumber(k), tonumber(n)) return end
  local k1 = string.match(body, "^(%d+)$")
  if k1 then emotePlaySlot(tonumber(k1), 1) return end
  if body == "stop" then stopAbsoluteEmote("chat /e stop") return end
  if body == "loop" then setEmoteLoop(not EMOTE_LOOP) emoteChatSay("Auto loop: " .. (EMOTE_LOOP and "ON" or "OFF")) return end
  if body == "last" or body == "ulang" then
    if lastEmoteAbsolute then playAbsoluteEmote(lastEmoteAbsolute)
    else emoteChatSay("Belum ada emote terakhir") end
    return
  end
  if body == "list" then
    local tot = 0
    for i = 1, #EMOTE_KAT_DAFTAR do
      local lst = emoteFavSlotList(i)
      for j, nm in ipairs(lst) do
        tot = tot + 1
        print("[EMOTE] /e " .. i .. "." .. j .. " = " .. nm)
      end
    end
    emoteChatSay(tot == 0 and "Belum ada favorit — klik ☆ dulu" or (tot .. " favorit — daftar lengkap di console (F9)"))
    return
  end
  local fk, fn = string.match(body, "^fav%s+(%d+)%.(%d+)$")
  if fk and fn then
    local lst = emoteFavSlotList(tonumber(fk))
    local nm = lst and lst[tonumber(fn)]
    if not nm then
      emoteChatSay("Slot favorit " .. fk .. "." .. fn .. " tidak ada")
      return
    end
    toggleFavorite(nm)
    return
  end
  -- fallback: /e <nama> — cari emote bernama itu (mendukung nama lama "/e dead" dst)
  local target = string.lower(body)
  for _, nm in ipairs(EMOTE_ORDER) do
    local ln = string.lower(nm)
    if ln == target or ln == "/e " .. target or ln == "/e" .. target then
      emoteChatSay("/e " .. body .. " = " .. nm)
      playAbsoluteEmote(nm)
      return
    end
  end
  emoteChatSay("Perintah tidak dikenal: /e " .. body .. " — contoh: /e 1.2, /e stop, /e loop, /e last, /e list")
end
catat(LocalPlayer.Chatted:Connect(handleEmoteChat))

-- KEYBIND H = putar ulang emote terakhir
catat(UserInputService.InputBegan:Connect(function(input, gameProcessed)
  if gameProcessed then return end
  if UserInputService:GetFocusedTextBox() then return end
  if input.KeyCode == Enum.KeyCode.H then
    if lastEmoteAbsolute then playAbsoluteEmote(lastEmoteAbsolute)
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

  local ledLabel = buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 0, 0, 0),
    Size = UDim2.new(1, 0, 0, 17),
    FontFace = fnt("judul"),
    Text = CFG.LED_TEXT,
    TextColor3 = Warna.Putih,
    TextSize = 15,
  }, footer)
  local ledGlow = buat("UIStroke", {Name = "NoFade", Color = Warna.Ungu2, Thickness = 1, Transparency = 0.4}, ledLabel)
  cycleColor(ledLabel, "TextColor3", {Warna.Putih, Warna.Ungu2, Warna.Biru2, Warna.Ungu2}, 0.4)

  -- marquee STATIS (tanpa loop tween)
  local marqueeClip = buat("Frame", {
    Position = UDim2.new(0, 6, 0, 17),
    Size = UDim2.new(1, -12, 0, 13),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
  }, footer)
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    FontFace = fnt("med"),
    Text = "G=GUI • Q=Speed • C=Shift • F=Moon • R=Hide • T=Cahaya • X=Resize • K×2=Rejoin",
    TextColor3 = Warna.AbuGelap,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Center,
  }, marqueeClip)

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

  applySpeed = function()
    local hum = getHum()
    if not hum then return end
    local base = State.SpeedOn and State.SpeedValue or CFG.SPEED_OFF
    if State.TengahOn and State.IsSwimming then
      base = base * CFG.SWIM_BONUS
    end
    hum.WalkSpeed = base
  end

  local function updateSpeedLabel()
    if SpeedLabel and SpeedLabel.Parent then
      SpeedLabel.Text = "Speed (Q): "
        .. (State.SpeedOn and fmtNum(State.SpeedValue) or ("OFF (" .. fmtNum(CFG.SPEED_OFF) .. ")"))
    end
  end

  local function syncNotify(name, v, silent, label)
    local sw = Switches[name]
    if sw then sw.set(v) end
    if not silent then
      toast(label .. ": " .. (v and "ON" or "OFF"), v and Warna.Hijau or Warna.Merah)
    end
  end

  Setters.Speed = function(v, silent)
    if State.SpeedOn == v then return end
    State.SpeedOn = v
    applySpeed()
    updateSpeedLabel()
    if not v then
      task.spawn(function()
        for _ = 1, 8 do
          task.wait(0.25)
          if State.SpeedOn or State.Removed then return end
          local h = getHum()
          if h and h.WalkSpeed ~= CFG.SPEED_OFF then
            h.WalkSpeed = CFG.SPEED_OFF
          end
        end
      end)
    end
    syncNotify("Speed", v, silent, "Speed")
  end

  local function sedangDuduk(h)
    return h ~= nil and (h.SeatPart ~= nil or h.Sit == true)
  end

  Setters.Shift = function(v, silent)
    if State.ShiftOn == v then return end
    State.ShiftOn = v
    if v then
      if State.TengahOn then setFeature("Tengah", false, true) end
      local hum = getHum()
      if hum then hum.AutoRotate = false end
      pcall(function() RunService:UnbindFromRenderStep("ABSOLUTE_SHIFTLOCK") end)
      RunService:BindToRenderStep("ABSOLUTE_SHIFTLOCK", Enum.RenderPriority.Character.Value + 1, function()
        local h, r = cachedHum, cachedHrp
        if not (h and h.Parent and r and r.Parent) then refreshCharCache(); h, r = cachedHum, cachedHrp end
        if h and sedangDuduk(h) then
          if not h.AutoRotate then h.AutoRotate = true end
          return
        end
        if h and h.AutoRotate then h.AutoRotate = false end
        if h and r and h.Health > 0 then
          local cam = Workspace.CurrentCamera
          if cam then -- guard: kamera bisa sempat nil saat respawn
            local _, yaw = cam.CFrame:ToOrientation()
            r.CFrame = CFrame.new(r.Position) * CFrame.Angles(0, yaw, 0)
          end
        end
      end)
    else
      RunService:UnbindFromRenderStep("ABSOLUTE_SHIFTLOCK")
      local hum = getHum()
      if hum then hum.AutoRotate = true end
      applySpeed()
    end
    syncNotify("Shift", v, silent, "Shiftlock Mobile")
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
      if State.ShiftOn then setFeature("Shift", false, true) end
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

  -- CAHAYA AUTO — tidak pernah mengubah ClockTime. Siang: apa adanya.
  -- Malam: FLOOD-FILL cahaya via Lighting.Ambient/OutdoorAmbient/Brightness +
  -- GlobalShadows=false -> terang kayak siang, ga ada gelap/hitam, BUKAN putih
  -- (post-process tak diangkat). Snapshot nilai asli Lighting dipulihkan pas siang/off.
  local CAHAYA = {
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
    return jam >= CAHAYA.JAM_MALAM_MULAI or jam < CAHAYA.JAM_MALAM_AKHIR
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
    Lighting.Ambient = CAHAYA.MALAM_AMBIENT
    Lighting.OutdoorAmbient = CAHAYA.MALAM_OUTDOOR
    Lighting.Brightness = CAHAYA.MALAM_BRIGHTNESS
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
    pcall(setFeature, "Speed", false, true)
    pcall(setFeature, "Shift", false, true)
    pcall(setFeature, "Moon", false, true)
    pcall(setFeature, "Tengah", false, true)
    pcall(setFeature, "Hide", false, true)
    pcall(setFeature, "Tangga", false, true) -- FIX: restore ukuran part tangga/tali/papan/batu
    pcall(setFeature, "LW", false, true)
    pcall(setFeature, "Light", false, true)
    pcall(bersihkanCahayaAuto)
    pcall(setFeature, "Cuaca", false, true)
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
            h.WalkSpeed = CFG.SPEED_OFF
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
      local ada = State.ShiftOn or State.MoonOn or State.TengahOn
      if State.ShiftOn then setFeature("Shift", false, true) end
      if State.MoonOn then setFeature("Moon", false, true) end
      if State.TengahOn then setFeature("Tengah", false, true) end
      if ada and not State.Removed then
        toast("Shiftlock/Moonwalk OFF (mati/respawn)", Warna.Kuning)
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
    if State.SpeedOn then applySpeed() end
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
    elseif input.KeyCode == Enum.KeyCode.Q then
      setFeature("Speed", not State.SpeedOn)
    elseif input.KeyCode == Enum.KeyCode.C then
      setFeature("Shift", not State.ShiftOn)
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

  diagSet("keybind OK — finalisasi...")

  updateSpeedLabel()
  setTab(1)
  task.delay(0.15, function()
    local okG, errG = pcall(bukaGui)
    if not okG then
      diagSet("GUI gagal terbuka: " .. tostring(errG), Color3.fromRGB(239, 68, 68))
      warn("[Absolute] bukaGui error: " .. tostring(errG))
    end
  end)

  print("[Absolute " .. VERSI .. "] SIAP ✔ — G = GUI | K×2 = rejoin")
  diagHapus()
end

initLogic()
GENVS.ABSOLUTE_API = { Setters = Setters, State = State }

end, function(e)
  local teks = tostring(e)
  print("==================================================")
  print("[Absolute " .. VERSI .. "] ERROR SAAT LOAD:")
  print(teks)
  pcall(function() print(debug.traceback("", 2)) end)
  print("==================================================")
  pcall(function()
    diagSet("ERROR LOAD: " .. teks:sub(1, 260), Color3.fromRGB(239, 68, 68))
  end)
end)

if not __ABSOLUTE_LOAD_OK__ then
  warn("[Absolute " .. VERSI .. "] Script GAGAL load — banner MERAH di layar berisi errornya.")
end
