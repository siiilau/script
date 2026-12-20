--========================================================
--  FITUR BALAP v.6.0 — HOST EDITION (single file, client executor)
--
--  BARU di v.6.0 — SEMUA NOTIFIKASI LEWAT CHAT SERVER:
--   • Toast layar host DIHAPUS TOTAL — tidak ada notifikasi apa pun di layar.
--   • Semua notifikasi dialihkan ke CHAT SERVER (seperti chat daftar peserta
--     & chat finish): info panel, peringatan, dan pengumuman lomba.
--   • Sebelum race dimulai: DAFTAR PESERTA dikirim ke chat (per 6 nama).
--   • Saat MULAI/GO: chat "MULAI — 1, 2, 3 Lesgooo!" muncul di chat server.
--   • 3 pemain PERTAMA yang mencapai tiap CP diumumkan ke chat (#1/#2/#3).
--   • SELURUH pemain yang mencapai finish diumumkan ke chat satu per satu.
--   • Saat race SELESAI: chat pengumuman selesai + hasil akhir lengkap.
--
--  v.5.1 — PERBAIKAN CHAT SERVER:
--   • Jalur chat ditulis ulang: status kirim dibaca benar, tiap pesan
--     diverifikasi muncul di chat, retry otomatis (flood / pesan hilang),
--     multi-jalur (TextChatService / legacy), pesan panjang dipecah.
--   • Jendela LOG SIARAN (Tab PESERTA) = status tiap pesan; TES CHAT kini
--     menguji tiap jalur dan menunggu pesan benar-benar muncul.
--   • Pesan CP digabung & berprioritas rendah; READY/GO/finish didahulukan.
--   • Setelan "Detail pengumuman chat": ringkas / CP #1 / lengkap.
--   • Deteksi CP berbasis ruas (pembalap sangat cepat tak lagi 'melompati' CP).
--   • Toast di layar host untuk juara tiap CP & tiap finish (walau chat gagal).
--   • Tombol KIRIM ULANG HASIL AKHIR KE CHAT.
--
--  BARU di v.5.0 (di atas v.4.1):
--   • MULTI-LAP: jumlah lap bisa diatur (Tab SETEL). Tiap lap wajib lewat
--     semua CP lalu menyeberang garis finish. Waktu per lap + lap terbaik.
--   • CP WAJIB: finish hanya sah bila semua CP lap itu sudah dilewati
--     (tidak bisa memotong jalan langsung ke finish).
--   • ANTI-TELEPORT: lompatan posisi mendadak ditandai (⚠) dan, bila
--     Auto-DQ aktif, peserta didiskualifikasi (DQ).
--   • REKOR: Top 10 waktu + lap terbaik per lintasan, tersimpan otomatis,
--     rekor baru diumumkan ke chat.
--   • MULTI-LINTASAN (Tab LINTASAN): simpan beberapa lintasan bernama,
--     muat kapan saja.
--   • TAB SETEL: lap, penunggu, hitung mundur, batas waktu, anti-teleport,
--     pengumuman lap, suara. Semua tersimpan otomatis.
--   • Leaderboard sadar-lap (L2/3), tanda ⚠ / DQ, urutan DQ di bawah.
--   • Batas waktu balapan otomatis (sisa peserta = DNF).
--   • Data disimpan di F.Balapv5.json (data v4 lama dimigrasi otomatis).
--
--  Perubahan besar dari v.3 (tetap berlaku):
--   • HANYA untuk HOST (yang menjalankan script). Tidak ada undangan
--     pop-up ke pemain lain; semua kontrol ada di panel host.
--   • SEMUA pengumuman lomba dikirim ke CHAT SERVER agar semua orang tahu:
--     daftar peserta, penunggu 60 detik, READY → "1, 2, 3 Lesgooo",
--     3 tercepat per CP, finish, dan hasil akhir lengkap. Pesan dikirim
--     dengan newline agar isi pesan berdiri sendiri di baris baru.
--   • Editor lintasan dengan kursor:
--       - Ctrl + Klik Kiri di tanah      = pasang titik (raycast ke tanah)
--       - Ctrl + Klik & tahan di titik   = geser titik (ikut permukaan tanah)
--       - Klik Kiri 2x cepat di titik    = hapus titik (CP otomatis rapikan urutan)
--   • Tanpa tulisan melayang di titik — nama titik cukup di panel UI.
--   • Dinding tabung Start tembus-pandang & TIDAK menabrak: host bebas
--     menembusnya kapan saja.
--   • Host bisa IKUT BALAP sebagai peserta (toggle Tab PESERTA).
--   • MULAI BALAPAN = kirim daftar peserta ke chat + penunggu 60 detik
--     (bisa dilewati lewat tombol LEWATI PENUNGGU) → READY → 3, 2, 1 → GO.
--   • Auto-save setiap perubahan ke F.Balapv4.json + muat otomatis saat
--     script dijalankan ulang.
--   • Salin / Muat Kode Lintasan (export-import string) untuk pindah
--     perangkat (PC / laptop / HP).
--   • Tab PESERTA: role HOST / PANITIA / PESERTA, tombol massal, role
--     PESERTA terkunci (hanya Host yang bisa buka dengan konfirmasi,
--     atau otomatis lepas saat pemain keluar server).
--   • Pop-up mengambang: Live Leaderboard (drag + resize + hide),
--     Hasil Akhir, FPS Monitor (drag + resize, FPS realtime per-frame).
--   • Panel utama bisa digeser, DI-RESIZE (grip kanan-bawah) dan diciutkan;
--     daftar titik/pemain ikut memanjang mengisi panel.
--   • HAPUS SCRIPT: unload bersih (putus koneksi, hapus UI, arena, hook).
--
--  Keybind: G = tampil/sembunyi panel utama.
--  CATATAN: script CLIENT. UI & arena hanya terlihat di layar host.
--========================================================

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local HttpService       = game:GetService("HttpService")
local Workspace         = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TextChatService = nil
pcall(function()
  TextChatService = game:GetService("TextChatService")
end)

if not RunService:IsClient() then
  warn("[BalapV4] GAGAL: script harus dijalankan di CLIENT (executor).")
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
  warn("[BalapV4] GAGAL: LocalPlayer belum tersedia.")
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
  SAVE_FILE         = "F.Balapv5.json",
  OLD_SAVE_FILE     = "F.Balapv4.json",
  MAX_CP            = 50,
  PREP_SECONDS      = 60,   -- penunggu setelah MULAI (daftar peserta dikirim di awal)
  COUNTDOWN_SECONDS = 3,
  TUBE_RADIUS       = 16,
  TUBE_HEIGHT       = 20,
  TUBE_SEGMENTS     = 20,
  FINISH_HALF_WIDTH = 14,
  CP_RING_RADIUS    = 9,
  CP_PASS_RADIUS    = 16,
  CP_PASS_HEIGHT    = 30,
  CHAT_GAP          = 1.4,
  UI_WIDTH          = 320,
  UI_HEIGHT         = 665,
  UI_MIN_W          = 300,
  UI_MIN_H          = 645,
  DRAG_REBUILD      = 0.12,
  DBLCLICK_TIME     = 0.35,
  LB_UPDATE         = 0.25,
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
  CPPutih   = Color3.fromRGB(245, 246, 248),
  HijauMuda = Color3.fromRGB(128, 196, 148),
}

-- PENTING: file ini sudah mendekati batas 200 variabel local per chunk Lua.
-- Semua fitur baru v.5 sengaja disimpan sebagai FIELD tabel V5 ini
-- (bukan local baru) agar script tidak gagal dimuat.
local V5 = {
  S = {                 -- pengaturan (tersimpan otomatis)
    laps = 1,           -- jumlah lap
    prep = 60,          -- penunggu sebelum hitung mundur (detik)
    countdown = 3,      -- hitung mundur akhir (detik)
    maxRace = 0,        -- batas waktu balapan (detik), 0 = nonaktif
    autoDQ = false,     -- diskualifikasi otomatis bila terdeteksi teleport
    lompat = 150,       -- lompatan posisi (stud) yang dianggap teleport
    lapChat = true,     -- umumkan tiap lap ke chat
    suara = true,       -- bunyi hitung mundur / lap / finish
  },
  lintasan = {},        -- { {nama=, data=} }
  aktif = nil,          -- nama lintasan aktif
  rekor = {},           -- [kunci] = { top = { {name,disp,time,tgl} }, lap = {...} }
  dq = {},              -- [uid] = true (didiskualifikasi)
  lastPos = {},         -- [uid] = { pos, t, char } (deteksi teleport)
  hapusPending = nil,
  resetPending = nil,
}

V5.clampSetel = function()
  local S = V5.S
  S.laps = math.clamp(math.floor(tonumber(S.laps) or 1), 1, 20)
  S.prep = math.clamp(math.floor(tonumber(S.prep) or 60), 0, 300)
  S.countdown = math.clamp(math.floor(tonumber(S.countdown) or 3), 1, 10)
  S.maxRace = math.clamp(math.floor(tonumber(S.maxRace) or 0), 0, 3600)
  S.lompat = math.clamp(math.floor(tonumber(S.lompat) or 150), 50, 1000)
  S.autoDQ = S.autoDQ and true or false
  S.lapChat = S.lapChat and true or false
  S.suara = S.suara and true or false
end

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

local function getChar()
  local char = localPlayer.Character
  local hrp = char and char:FindFirstChild("HumanoidRootPart")
  local hum = char and char:FindFirstChildOfClass("Humanoid")
  return char, hrp, hum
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

-- Raycast ke tanah (untuk koreksi teleport)
local function raycastTanah(x, fromY, z, depth)
  local params = RaycastParams.new()
  params.FilterType = Enum.RaycastFilterType.Exclude
  local exclude = {}
  for _, p in ipairs(Players:GetPlayers()) do
    if p.Character then
      table.insert(exclude, p.Character)
      local h = p.Character:FindFirstChildOfClass("Humanoid")
      local seat = h and h.SeatPart
      if seat then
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

--// ================= SCREENGUI & FOLDER ARENA =================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FiturBalapV4UI"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 9999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() screenGui.OnTopOfCoreBlur = true end)

-- (dibungkus do..end agar variabel sementara tidak memakan jatah 200 local)
do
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
    for _, nama in ipairs({ "FiturBalapV4UI", "FiturBalapV3UI", "FiturBalapV2UI", "FiturBalapV1UI" }) do
      local lama = wadah:FindFirstChild(nama)
      if lama then lama:Destroy() end
    end
  end)
end
pcall(function()
  for _, nama in ipairs({ "FiturBalapV4Arena", "FiturBalapV4Handles", "FiturBalapV3Arena", "FiturBalapV2Arena", "FiturBalapV1Arena" }) do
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
end -- do (pemasangan GUI)

local visFolder = Instance.new("Folder")
visFolder.Name = "FiturBalapV4Arena"
visFolder.Parent = Workspace

-- handleFolder HARUS sibling (bukan child) visFolder: ray editor mengecualikan
-- visFolder (visual tembus pandang) tapi handle tetap bisa terkena klik.
local handleFolder = Instance.new("Folder")
handleFolder.Name = "FiturBalapV4Handles"
handleFolder.Parent = Workspace

--// ================= NOTIFIKASI (v.6: LEWAT CHAT SERVER) =================
-- Toast layar DIHAPUS TOTAL: tidak ada lagi frame NotifHolder / fungsi
-- notif(). Fungsi penggantinya, notif(), didefinisikan SETELAH deklarasi
-- kirimChat di bawah — semua pemanggilan toast lama diganti jadi notif(),
-- yang mengirim pesan ke CHAT SERVER.

--// ================= STATE =================
-- state: IDLE | COUNTDOWN | RACING | FINISHED
local state = "IDLE"

local titik = {
  start  = nil,  -- { pos = Vector3, name = nil|"custom" }
  finish = nil,  -- { pos = Vector3, name = nil|"custom" }
  cps    = {},   -- { { pos = Vector3, uid = n, name = nil|"custom" } }
}
local modeTitik = "START"     -- START | CP | FINISH
local titikTampil = true      -- visibilitas objek fisik di map
local nextCpUid = 1
local startDindingTerbuka = false  -- dinding tabung dibuka saat GO

local race = nil              -- snapshot sesi balapan
local results = {}            -- { {uid, name, disp, time, rank} }
local dnfSet = {}             -- [uid] = true
local prevRelMap = {}         -- [uid] = relZ terakhir (deteksi finish)

local roles = {}              -- [userId] = "PANITIA" | "PESERTA"
local konfirmasiUbah = {}     -- [userId] = { target = role, t = os.clock() }
local hostIkutPeserta = false -- host ikut balapan sebagai peserta juga

-- Forward declaration (diisi di bagian bawah file)
local refreshUI, renderTitikList, renderRoster, renderLeaderboard, renderHasil
local aksiMulai, aksiSelesai, aksiReset, aksiHapusScript
local rebuildSemua, setTitikTampil
local kirimDaftarPeserta, dapatRacers, kirimChat, tesChatDiagnostik

--// ================= NOTIFIKASI → CHAT SERVER (v.6) =================
-- Pengganti toast: TIDAK ada lagi notifikasi di layar host. Semua info
-- (panel, editor titik, peringatan, lomba) dikirim ke CHAT SERVER.
-- kirimChat dideklarasikan di atas & diisi di bagian bawah file — notif()
-- baru dipanggil saat runtime (lewat tombol/event), jadi isinya sudah ada.
-- Argumen kedua (warna aksen lama) diterima tapi diabaikan.
local function notif(teks, _aksen)
  if kirimChat then
    kirimChat(tostring(teks), { prio = 2, gabung = true })
  else
    print("[BalapV6] " .. tostring(teks))
  end
end

local function namaStateSesi()
  if state == "IDLE" then return "Siaga" end
  if state == "COUNTDOWN" then return "Hitung Mundur" end
  if state == "RACING" then return "BALAPAN!" end
  if state == "FINISHED" then return "Selesai" end
  return state
end

local function namaCPDefault(cp, idx)
  if cp.name and cp.name ~= "" then return cp.name end
  return "CP " .. idx
end

local function namaTitikLabel(idKey, obj, idx)
  if idKey == "start" then
    return (obj.name and obj.name ~= "") and obj.name or "START"
  elseif idKey == "finish" then
    return (obj.name and obj.name ~= "") and obj.name or "FINISH"
  end
  return namaCPDefault(obj, idx)
end

--// ================= SIMPAN / MUAT / EXPORT / IMPORT =================
local function bisaFile()
  return typeof(writefile) == "function"
    and typeof(readfile) == "function"
    and typeof(isfile) == "function"
end

local function round1(v)
  return math.floor(v * 100 + 0.5) / 100
end

local function vektorKeArr(v)
  return { round1(v.X), round1(v.Y), round1(v.Z) }
end

local function dataTitikTabel()
  local d = { v = 4 }
  if titik.start then
    d.s = vektorKeArr(titik.start.pos)
    if titik.start.name and titik.start.name ~= "" then d.sn = titik.start.name end
  end
  if titik.finish then
    d.f = vektorKeArr(titik.finish.pos)
    if titik.finish.name and titik.finish.name ~= "" then d.fn = titik.finish.name end
  end
  d.c = {}
  for i, cp in ipairs(titik.cps) do
    local arr = vektorKeArr(cp.pos)
    if cp.name and cp.name ~= "" then arr[4] = cp.name end
    d.c[i] = arr
  end
  return d
end

local function simpanTitik()
  if not bisaFile() then return end
  pcall(function()
    writefile(CONFIG.SAVE_FILE, HttpService:JSONEncode({
      v = 5,
      titik = dataTitikTabel(),
      lintasan = V5.lintasan,
      aktif = V5.aktif,
      rekor = V5.rekor,
      setel = V5.S,
    }))
  end)
end

-- Validasi satu koordinat dari array { x, y, z, [4]=nama }
local function vektorDariArr(arr)
  if type(arr) ~= "table" or #arr < 3 then return nil end
  local x, y, z = tonumber(arr[1]), tonumber(arr[2]), tonumber(arr[3])
  if not (x and y and z) then return nil end
  if x ~= x or y ~= y or z ~= z then return nil end
  if math.abs(x) > 1000000 or math.abs(y) > 1000000 or math.abs(z) > 1000000 then return nil end
  return Vector3.new(x, y, z)
end

local function terapkanData(d)
  if type(d) ~= "table" then return false end
  local newStart, newFinish, newCps = nil, nil, {}
  if d.s ~= nil then
    local p = vektorDariArr(d.s)
    if not p then return false end
    newStart = { pos = p, name = (type(d.sn) == "string" and d.sn ~= "") and d.sn or nil }
  end
  if d.f ~= nil then
    local p = vektorDariArr(d.f)
    if not p then return false end
    newFinish = { pos = p, name = (type(d.fn) == "string" and d.fn ~= "") and d.fn or nil }
  end
  if type(d.c) == "table" then
    for i, arr in ipairs(d.c) do
      if i > CONFIG.MAX_CP then break end
      local p = vektorDariArr(arr)
      if p then
        local nm = nil
        if type(arr[4]) == "string" and arr[4] ~= "" then nm = arr[4] end
        newCps[#newCps + 1] = { pos = p, uid = nextCpUid, name = nm }
        nextCpUid += 1
      end
    end
  end
  if newCps and #newCps > CONFIG.MAX_CP then
    for i = CONFIG.MAX_CP + 1, #newCps do newCps[i] = nil end
  end
  titik.start = newStart
  titik.finish = newFinish
  titik.cps = newCps
  return true
end

V5.bacaJSON = function(nama)
  local ok, raw = pcall(function()
    if isfile(nama) then
      return readfile(nama)
    end
    return nil
  end)
  if not (ok and raw and raw ~= "") then return nil end
  local okDec, data = pcall(function()
    return HttpService:JSONDecode(raw)
  end)
  if okDec and type(data) == "table" then return data end
  return nil
end

local function muatTitik()
  if not bisaFile() then return end
  local data = V5.bacaJSON(CONFIG.SAVE_FILE)
  if data and data.v == 5 then
    if type(data.titik) == "table" then terapkanData(data.titik) end
    if type(data.lintasan) == "table" then
      for _, l in ipairs(data.lintasan) do
        if type(l) == "table" and type(l.nama) == "string" and type(l.data) == "table" then
          V5.lintasan[#V5.lintasan + 1] = { nama = l.nama, data = l.data }
        end
      end
    end
    if type(data.aktif) == "string" then V5.aktif = data.aktif end
    if type(data.rekor) == "table" then V5.rekor = data.rekor end
    if type(data.setel) == "table" then
      for k, v in pairs(V5.S) do
        local nv = data.setel[k]
        if type(nv) == type(v) then V5.S[k] = nv end
      end
    end
  else
    -- Migrasi dari v.4 (F.Balapv4.json berisi data titik langsung)
    local lama = data or V5.bacaJSON(CONFIG.OLD_SAVE_FILE)
    if lama then terapkanData(lama) end
  end
  V5.clampSetel()
  print("[BalapV5] Data dimuat dari " .. CONFIG.SAVE_FILE
    .. " — Start: " .. (titik.start and "ada" or "-")
    .. " • CP: " .. #titik.cps
    .. " • Finish: " .. (titik.finish and "ada" or "-")
    .. " • Lintasan tersimpan: " .. #V5.lintasan)
end

local function kodeExport()
  local ok, json = pcall(function()
    return HttpService:JSONEncode(dataTitikTabel())
  end)
  if ok and json then return json end
  return nil
end

local function imporKode(str)
  if type(str) ~= "string" or str == "" then
    return false, "Kode kosong"
  end
  str = str:gsub("^%s+", ""):gsub("%s+$", "")
  local okDec, data = pcall(function()
    return HttpService:JSONDecode(str)
  end)
  if not (okDec and type(data) == "table") then
    return false, "Kode tidak valid (bukan data lintasan)"
  end
  local salinan = {}
  for k, v in pairs(data) do salinan[k] = v end
  local okTerapkan = terapkanData(salinan)
  if not okTerapkan then
    return false, "Struktur data tidak dikenali"
  end
  if rebuildSemua then rebuildSemua() end
  simpanTitik()
  if renderTitikList then renderTitikList() end
  if refreshUI then refreshUI() end
  return true, ""
end

--// ================= KUNCI LINTASAN & REKOR =================
-- Kunci rekor = hash koordinat (dibulatkan) start + CP + finish + jumlah lap.
-- Mengubah titik / jumlah lap = lintasan berbeda = rekor berbeda.
V5.kunciDari = function(startPos, cps, finishPos, laps)
  if not (startPos and finishPos) then return nil end
  local function p(v)
    return string.format("%d,%d,%d",
      math.floor(v.X + 0.5), math.floor(v.Y + 0.5), math.floor(v.Z + 0.5))
  end
  local parts = { p(startPos) }
  for _, cp in ipairs(cps or {}) do parts[#parts + 1] = p(cp.pos) end
  parts[#parts + 1] = p(finishPos)
  local s = table.concat(parts, "|") .. "#" .. tostring(laps)
  local h = 5381
  for i = 1, #s do
    h = (h * 33 + s:byte(i)) % 4294967296
  end
  return "T" .. h
end

V5.kunciAktif = function()
  if not (titik.start and titik.finish) then return nil end
  return V5.kunciDari(titik.start.pos, titik.cps, titik.finish.pos, V5.S.laps)
end

--// ================= BUILDER VISUAL TITIK =================
local handleMap = {}   -- [idKey("start"|"finish"|"cp:<uid>")] = handlePart
local visualMap = {}   -- [idKey] = Model

local function yawMenuju(dari, ke)
  local d = Vector3.new(ke.X - dari.X, 0, ke.Z - dari.Z)
  if d.Magnitude < 0.01 then return 0 end
  return math.atan2(-d.X, -d.Z)
end

-- Yaw start = menghadap CP pertama (atau Finish bila tanpa CP)
local function hitungYawStart()
  if not titik.start then return 0 end
  if #titik.cps > 0 then
    return yawMenuju(titik.start.pos, titik.cps[1].pos)
  end
  if titik.finish then
    return yawMenuju(titik.start.pos, titik.finish.pos)
  end
  return 0
end

-- Yaw finish = menghadap arah datang dari CP terakhir (atau Start)
local function hitungYawFinish()
  if not titik.finish then return 0 end
  if #titik.cps > 0 then
    return yawMenuju(titik.cps[#titik.cps].pos, titik.finish.pos)
  end
  if titik.start then
    return yawMenuju(titik.start.pos, titik.finish.pos)
  end
  return 0
end

-- START: tabung kaca + ring emas + lantai gelap + garis kotak-kotak (v.3)
-- (tanpa tulisan melayang — nama titik cukup dilihat di panel UI host)
local function bangunStartVisual(model, pos, yaw)
  local radius = CONFIG.TUBE_RADIUS
  local tinggi = CONFIG.TUBE_HEIGHT
  local segs = CONFIG.TUBE_SEGMENTS
  local startCF = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)

  buat("Part", {
    Name = "StartDisc",
    Shape = Enum.PartType.Cylinder,
    Size = Vector3.new(0.3, radius * 2, radius * 2),
    Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
    Material = Enum.Material.SmoothPlastic,
    Color = Warna.Hitam2,
    Transparency = 0.35,
    CFrame = startCF * CFrame.new(0, 0.15, 0) * CFrame.Angles(0, 0, math.rad(90)),
  }, model)

  -- Dinding kaca (VISUAL saja, CanCollide=false sehingga HOST bisa menembus;
  -- dihancurkan saat GO = "membuka dinding tabung")
  local dinding = Instance.new("Folder")
  dinding.Name = "Dinding"
  dinding.Parent = model
  local segW = (2 * math.pi * radius / segs) + 0.7
  for i = 1, segs do
    local ang = (i - 1) * (2 * math.pi / segs)
    buat("Part", {
      Name = "Dinding_" .. i,
      Size = Vector3.new(segW, tinggi, 1.2),
      Anchored = true,
      CanCollide = false,
      CanQuery = false,
      CanTouch = false,
      Transparency = 0.6,
      Material = Enum.Material.Glass,
      Color = Warna.BiruMuda,
      Reflectance = 0.05,
      CFrame = startCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, tinggi / 2, -radius),
    }, dinding)
  end

  local ringSegs = 24
  local rr = radius + 0.4
  local ringW = (2 * math.pi * rr / ringSegs) + 0.3
  for _, h in ipairs({ 0.3, tinggi - 0.3 }) do
    for i = 1, ringSegs do
      local ang = (i - 1) * (2 * math.pi / ringSegs)
      buat("Part", {
        Name = "Ring_" .. i,
        Size = Vector3.new(ringW, 0.5, 0.8),
        Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
        Material = Enum.Material.Metal,
        Color = Warna.Emas,
        Reflectance = 0.12,
        CFrame = startCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, h, -rr),
      }, model)
    end
  end

  local lineCF = startCF * CFrame.new(0, 0.1, -(radius + 3))
  local cols, rows, cellW, cellD = 12, 2, 2, 1.5
  for row = 1, rows do
    for col = 1, cols do
      local putih = ((row + col) % 2 == 0)
      buat("Part", {
        Name = "Checker",
        Size = Vector3.new(cellW, 0.2, cellD),
        Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
        Material = Enum.Material.SmoothPlastic,
        Color = putih and Warna.BiruMuda or Warna.Hitam,
        CFrame = lineCF * CFrame.new((col - (cols + 1) / 2) * cellW, 0, (row - 1.5) * cellD),
      }, model)
    end
  end
end

-- CP: cincin datar putih transparan menapak tanah (tanpa tulisan melayang)
local function bangunCPVisual(model, cp, idx)
  local pos = cp.pos
  local radius = CONFIG.CP_RING_RADIUS
  local segs = 24
  local pusatCF = CFrame.new(pos.X, pos.Y + 0.15, pos.Z)
  local segW = (2 * math.pi * radius / segs) + 0.4
  for i = 1, segs do
    local ang = (i - 1) * (2 * math.pi / segs)
    buat("Part", {
      Name = "CPRing_" .. i,
      Size = Vector3.new(segW, 0.25, 0.7),
      Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
      Material = Enum.Material.SmoothPlastic,
      Color = Warna.CPPutih,
      Transparency = 0.35,
      CFrame = pusatCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -radius),
    }, model)
  end
end

-- FINISH: gerbang tiang emas + garis kotak-kotak (tanpa tulisan melayang)
local function bangunFinishVisual(model, pos, yaw)
  local base = CFrame.new(pos.X, pos.Y, pos.Z) * CFrame.Angles(0, yaw, 0)

  local cols, rows, cellW, cellD = 14, 2, 2, 1.5
  for row = 1, rows do
    for col = 1, cols do
      local putih = ((row + col) % 2 == 0)
      buat("Part", {
        Name = "Checker",
        Size = Vector3.new(cellW, 0.2, cellD),
        Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
        Material = Enum.Material.SmoothPlastic,
        Color = putih and Warna.BiruMuda or Warna.Hitam,
        CFrame = base * CFrame.new((col - (cols + 1) / 2) * cellW, 0.1, (row - 1.5) * cellD),
      }, model)
    end
  end

  local sisi = cols * cellW / 2 + 1
  for s = -1, 1, 2 do
    buat("Part", {
      Name = "Pilar",
      Size = Vector3.new(1.4, 18, 1.4),
      Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
      Material = Enum.Material.Metal,
      Color = Warna.Emas,
      Reflectance = 0.15,
      CFrame = base * CFrame.new(s * sisi, 9, 0),
    }, model)
  end
  buat("Part", {
    Name = "BalokAtas",
    Size = Vector3.new(sisi * 2 + 1.4, 1.6, 1.2),
    Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
    Material = Enum.Material.Metal,
    Color = Warna.EmasGelap,
    Reflectance = 0.15,
    CFrame = base * CFrame.new(0, 18.4, 0),
  }, model)
end

--// ================= HANDLE TITIK (target klik editor, tak terlihat) =================
local function buatHandle(idKey, pos, halfW, halfH)
  local lama = handleMap[idKey]
  if lama and lama.Parent then lama:Destroy() end
  local h = buat("Part", {
    Name = "Handle_" .. idKey,
    Size = Vector3.new(halfW * 2, halfH * 2, halfW * 2),
    Anchored = true,
    CanCollide = false,
    CanQuery = true,
    CanTouch = false,
    Transparency = 1,
    CFrame = CFrame.new(pos.X, pos.Y + halfH, pos.Z),
  }, handleFolder)
  h:SetAttribute("TitikId", idKey)
  handleMap[idKey] = h
  return h
end

local function posisiTitik(idKey)
  if idKey == "start" and titik.start then
    return { pos = titik.start.pos, obj = titik.start, idx = nil }
  end
  if idKey == "finish" and titik.finish then
    return { pos = titik.finish.pos, obj = titik.finish, idx = nil }
  end
  if idKey:sub(1, 3) == "cp:" then
    local uid = tonumber(idKey:sub(4))
    for i, cp in ipairs(titik.cps) do
      if cp.uid == uid then
        return { pos = cp.pos, obj = cp, idx = i }
      end
    end
  end
  return nil
end

local function hapusVisual(idKey)
  local m = visualMap[idKey]
  if m and m.Parent then m:Destroy() end
  visualMap[idKey] = nil
end

-- Bangun ulang visual SATU titik (dipakai saat geser / rename)
local function rebuildVisual(idKey)
  local data = posisiTitik(idKey)
  if not data then
    hapusVisual(idKey)
    return
  end
  local pos, obj, idx = data.pos, data.obj, data.idx
  hapusVisual(idKey)
  if not titikTampil then return end
  local model = Instance.new("Model")
  model.Name = "Titik_" .. idKey
  if idKey == "start" then
    bangunStartVisual(model, pos, hitungYawStart())
    if startDindingTerbuka then
      local dinding = model:FindFirstChild("Dinding")
      if dinding then dinding:Destroy() end
    end
  elseif idKey == "finish" then
    bangunFinishVisual(model, pos, hitungYawFinish())
  else
    bangunCPVisual(model, obj, idx)
  end
  model.Parent = visFolder
  visualMap[idKey] = model
end

local function pindahkanHandle(idKey)
  local data = posisiTitik(idKey)
  local h = handleMap[idKey]
  if not (data and h and h.Parent) then return end
  local pos = data.pos
  local halfH = h.Size.Y / 2
  h.CFrame = CFrame.new(pos.X, pos.Y + halfH, pos.Z)
end

-- Bangun ulang SEMUA visual + handle (dipakai saat pasang / hapus / import)
rebuildSemua = function()
  for idKey in pairs(visualMap) do
    hapusVisual(idKey)
  end
  for idKey, h in pairs(handleMap) do
    if h and h.Parent then h:Destroy() end
    handleMap[idKey] = nil
  end

  if titik.start then
    buatHandle("start", titik.start.pos, 12, 14)
    rebuildVisual("start")
  end
  for i, cp in ipairs(titik.cps) do
    local idKey = "cp:" .. cp.uid
    buatHandle(idKey, cp.pos, 10, 12)
    rebuildVisual(idKey)
  end
  if titik.finish then
    buatHandle("finish", titik.finish.pos, 15, 13)
    rebuildVisual("finish")
  end
end

setTitikTampil = function(v)
  titikTampil = v
  if v then
    rebuildSemua()
  else
    for idKey in pairs(visualMap) do
      hapusVisual(idKey)
    end
  end
end

-- Buka dinding tabung Start (saat GO) — dinding hancur, sisa visual tetap
local function bukaDindingStart()
  startDindingTerbuka = true
  local m = visualMap["start"]
  if m and m.Parent then
    local dinding = m:FindFirstChild("Dinding")
    if dinding then dinding:Destroy() end
  end
end

--// ================= EDITOR MOUSE (Ctrl+Klik pasang, drag, double-klik hapus) =================
local mouse = localPlayer:GetMouse()
local sedangDrag = nil            -- idKey titik yang digeser
local dragUbah = false
local dragRebuildAkhir = 0
local klikTerakhir = { idKey = nil, t = 0 }

-- Raycast dari kursor; abaikan karakter/kendaraan & visual arena
local function rayKursor(excludeHandle)
  local ray = mouse.UnitRay
  local params = RaycastParams.new()
  params.FilterType = Enum.RaycastFilterType.Exclude
  local ex = { visFolder }
  if excludeHandle then table.insert(ex, handleFolder) end
  for _, p in ipairs(Players:GetPlayers()) do
    local ch = p.Character
    if ch then
      table.insert(ex, ch)
      local hum = ch:FindFirstChildOfClass("Humanoid")
      local seat = hum and hum.SeatPart
      if seat then
        local model = seat:FindFirstAncestorOfClass("Model")
        table.insert(ex, model or seat)
      end
    end
  end
  params.FilterDescendantsInstances = ex
  pcall(function() params.RespectCanCollide = false end)
  local ok, hasil = pcall(function()
    return Workspace:Raycast(ray.Origin, ray.Direction * 3000, params)
  end)
  if ok then return hasil end
  return nil
end

local function idKeyDariHit(hit)
  if not hit or not hit.Instance then return nil end
  local inst = hit.Instance
  while inst and inst ~= Workspace do
    local attr = inst:GetAttribute("TitikId")
    if attr then return attr end
    inst = inst.Parent
  end
  return nil
end

local function pindahkanTitikKe(idKey, pos)
  local data = posisiTitik(idKey)
  if not data then return end
  data.obj.pos = pos
  pindahkanHandle(idKey)
end

local function tempatkanTitik(pos)
  if modeTitik == "START" then
    local namaLama = titik.start and titik.start.name or nil
    titik.start = { pos = pos, name = namaLama }
    rebuildSemua()
    simpanTitik()
    if renderTitikList then renderTitikList() end
    if refreshUI then refreshUI() end
    notif("Titik START dipasang (menimpa posisi lama) • tersimpan ✓", Warna.Emas)
  elseif modeTitik == "FINISH" then
    local namaLama = titik.finish and titik.finish.name or nil
    titik.finish = { pos = pos, name = namaLama }
    rebuildSemua()
    simpanTitik()
    if renderTitikList then renderTitikList() end
    if refreshUI then refreshUI() end
    notif("Titik FINISH dipasang (menimpa posisi lama) • tersimpan ✓", Warna.Emas)
  else
    if #titik.cps >= CONFIG.MAX_CP then
      notif("Maksimal " .. CONFIG.MAX_CP .. " CP — hapus salah satu dulu", Warna.Merah)
      return
    end
    titik.cps[#titik.cps + 1] = { pos = pos, uid = nextCpUid, name = nil }
    nextCpUid += 1
    rebuildSemua()
    simpanTitik()
    if renderTitikList then renderTitikList() end
    if refreshUI then refreshUI() end
    notif("CP " .. #titik.cps .. " dipasang • tersimpan ✓", Warna.HijauMuda)
  end
end

local function hapusTitikById(idKey)
  if idKey == "start" then
    if not titik.start then return end
    titik.start = nil
    notif("Titik START dihapus • tersimpan ✓", Warna.Merah)
  elseif idKey == "finish" then
    if not titik.finish then return end
    titik.finish = nil
    notif("Titik FINISH dihapus • tersimpan ✓", Warna.Merah)
  elseif idKey:sub(1, 3) == "cp:" then
    local uid = tonumber(idKey:sub(4))
    local idxHapus = nil
    for i, cp in ipairs(titik.cps) do
      if cp.uid == uid then idxHapus = i break end
    end
    if not idxHapus then return end
    local nama = namaCPDefault(titik.cps[idxHapus], idxHapus)
    table.remove(titik.cps, idxHapus)  -- CP di belakang otomatis rapikan urutan
    notif(nama .. " dihapus — urutan CP dirapikan • tersimpan ✓", Warna.Merah)
  else
    return
  end
  rebuildSemua()
  simpanTitik()
  if renderTitikList then renderTitikList() end
  if refreshUI then refreshUI() end
end

track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
  if gameProcessed then return end
  if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
  if input.KeyCode ~= Enum.KeyCode.Unknown then return end

  local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
    or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
  local hit = rayKursor(false)
  if not hit then
    klikTerakhir.idKey = nil
    return
  end
  local idKey = idKeyDariHit(hit)

  if ctrl then
    -- Ctrl + Klik: di atas titik = mulai geser; di tanah = pasang titik
    if idKey and posisiTitik(idKey) then
      sedangDrag = idKey
      dragUbah = false
      dragRebuildAkhir = 0
    else
      tempatkanTitik(hit.Position)
    end
  else
    -- Klik biasa: deteksi double-klik untuk hapus
    if idKey then
      local now = os.clock()
      if klikTerakhir.idKey == idKey and (now - klikTerakhir.t) <= CONFIG.DBLCLICK_TIME then
        klikTerakhir.idKey = nil
        hapusTitikById(idKey)
      else
        klikTerakhir.idKey = idKey
        klikTerakhir.t = now
      end
    else
      klikTerakhir.idKey = nil
    end
  end
end))

track(UserInputService.InputChanged:Connect(function(input)
  if not sedangDrag then return end
  if input.UserInputType ~= Enum.UserInputType.MouseMovement
    and input.UserInputType ~= Enum.UserInputType.Touch then
    return
  end
  local hit = rayKursor(true)  -- saat geser, handle ikut diabaikan agar ray tembus ke tanah
  if hit then
    pindahkanTitikKe(sedangDrag, hit.Position)
    dragUbah = true
    local now = os.clock()
    if now - dragRebuildAkhir >= CONFIG.DRAG_REBUILD then
      dragRebuildAkhir = now
      rebuildVisual(sedangDrag)
    end
  end
end))

track(UserInputService.InputEnded:Connect(function(input)
  if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
  if not sedangDrag then return end
  local idKey = sedangDrag
  sedangDrag = nil
  rebuildVisual(idKey)
  if dragUbah then
    dragUbah = false
    simpanTitik()
    if renderTitikList then renderTitikList() end
    if refreshUI then refreshUI() end
    notif("Titik digeser mengikuti tanah • tersimpan ✓", Warna.HijauMuda)
  end
end))

--// ================= PANEL UTAMA (bisa digeser, di-resize & diciutkan) =================
local root = buat("Frame", {
  Name = "Root",
  AnchorPoint = Vector2.new(1, 0),
  Position = UDim2.new(1, -12, 0, 70),
  Size = UDim2.fromOffset(CONFIG.UI_WIDTH, CONFIG.UI_HEIGHT),
  BackgroundColor3 = Warna.Panel,
  BorderSizePixel = 0,
  Active = true,
  ZIndex = 100,
}, screenGui)
buat("UICorner", { CornerRadius = UDim.new(0, 12) }, root)
buat("UIStroke", { Color = Warna.Garis, Thickness = 1, Transparency = 0.2 }, root)

local header = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 40),
  BackgroundColor3 = Warna.Hitam2,
  BorderSizePixel = 0,
  Active = true,
  ZIndex = 101,
}, root)
buat("UICorner", { CornerRadius = UDim.new(0, 12) }, header)

buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 12, 0, 0),
  Size = UDim2.new(1, -60, 1, 0),
  Font = Enum.Font.GothamBold,
  Text = "FITUR BALAP v.6 — HOST",
  TextColor3 = Warna.Emas,
  TextSize = 15,
  TextXAlignment = Enum.TextXAlignment.Left,
  ZIndex = 102,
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
  ZIndex = 102,
}, header)
buat("UICorner", { CornerRadius = UDim.new(0, 8) }, minBtn)

-- Grip resize panel (pojok kanan-bawah)
local gripRoot = buat("TextButton", {
  Size = UDim2.fromOffset(16, 16),
  Position = UDim2.new(1, -18, 1, -18),
  BackgroundColor3 = Warna.Item,
  BorderSizePixel = 0,
  Font = Enum.Font.GothamBold,
  Text = "◢",
  TextColor3 = Warna.Redup,
  TextSize = 11,
  AutoButtonColor = true,
  ZIndex = 110,
}, root)
buat("UICorner", { CornerRadius = UDim.new(0, 5) }, gripRoot)

-- Body mengisi sisa tinggi panel (karena itu daftar titik bisa memanjang
-- saat panel di-resize lebih tinggi)
local body = buat("Frame", {
  Position = UDim2.new(0, 10, 0, 50),
  Size = UDim2.new(1, -20, 1, -60),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  ZIndex = 101,
}, root)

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

-- Resize panel lewat grip
do
  local resizing = false
  local mulaiPos = nil
  local mulaiUkuran = nil
  track(gripRoot.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
      resizing = true
      mulaiPos = input.Position
      mulaiUkuran = root.Size
    end
  end))
  track(UserInputService.InputChanged:Connect(function(input)
    if not resizing then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
      local d = input.Position - mulaiPos
      local vp = screenGui.AbsoluteSize
      local maksW = math.max(CONFIG.UI_MIN_W + 60, vp.X - 40)
      local maksH = math.max(CONFIG.UI_MIN_H + 40, vp.Y - 120)
      local w = math.clamp(mulaiUkuran.X.Offset + d.X, CONFIG.UI_MIN_W, maksW)
      local h = math.clamp(mulaiUkuran.Y.Offset + d.Y, CONFIG.UI_MIN_H, maksH)
      root.Size = UDim2.fromOffset(w, h)
    end
  end))
  track(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
      resizing = false
    end
  end))
end

-- Ciutkan / buka panel (tinggi tersimpan saat diciutkan)
local panelTinggiTersimpan = CONFIG.UI_HEIGHT
track(minBtn.MouseButton1Click:Connect(function()
  body.Visible = not body.Visible
  gripRoot.Visible = body.Visible
  minBtn.Text = body.Visible and "–" or "+"
  if body.Visible then
    root.Size = UDim2.fromOffset(root.Size.X.Offset, panelTinggiTersimpan)
  else
    panelTinggiTersimpan = root.Size.Y.Offset
    root.Size = UDim2.fromOffset(root.Size.X.Offset, 44)
  end
end))

-- ===== Tab bar =====
local tabBar = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 28),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  ZIndex = 101,
}, body)

local tabBtns = {}
local tabPages = {}
local tabLabels = { "BALAPAN", "TITIK", "PESERTA", "LINTASAN", "SETEL" }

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
    Size = UDim2.new(1 / #tabLabels, -3, 1, 0),
    Position = UDim2.new((i - 1) / #tabLabels, (i - 1) * 3, 0, 0),
    BackgroundColor3 = Warna.Item,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = lbl,
    TextColor3 = Warna.Redup,
    TextSize = 12,
    TextScaled = true,
    AutoButtonColor = false,
    ZIndex = 102,
  }, tabBar)
  buat("UICorner", { CornerRadius = UDim.new(0, 7) }, b)
  buat("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 7 }, b)
  tabBtns[i] = b
  local idx = i
  track(b.MouseButton1Click:Connect(function()
    setTab(idx)
  end))
end

-- Halaman mengisi area di bawah tab bar; hanya satu yang terlihat
local function buatHalaman()
  local f = buat("Frame", {
    Position = UDim2.new(0, 0, 0, 34),
    Size = UDim2.new(1, 0, 1, -34),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 101,
  }, body)
  buat("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 6),
  }, f)
  table.insert(tabPages, f)
  return f
end

local halaman1 = buatHalaman()
local halaman2 = buatHalaman()
local halaman3 = buatHalaman()
V5.h4 = buatHalaman()   -- LINTASAN & REKOR
V5.h5 = buatHalaman()   -- SETEL

-- WAJIB SEGERA: tampilkan tab pertama. Semua halaman dibuat tersembunyi,
-- jadi tanpa ini panel tampak kosong & semua tombol tak berfungsi.
setTab(1)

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
    ZIndex = 102,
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
    ZIndex = 102,
  }, parent)
end

local function buatTombol(parent, teks, warna, callback, tinggi)
  local b = buat("TextButton", {
    BackgroundColor3 = warna,
    Size = UDim2.new(1, 0, 0, tinggi or 34),
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextColor3 = teksUntuk(warna),
    Text = teks,
    BorderSizePixel = 0,
    AutoButtonColor = true,
    LayoutOrder = nextOrder(),
    ZIndex = 102,
  }, parent)
  buat("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
  track(b.MouseButton1Click:Connect(function()
    callback()
  end))
  return b
end

-- ScrollingFrame daftar titik/pemain. Tingginya DIHITUNG MANUAL dari tinggi
-- panel (lihat sesuaikanTinggiDaftar di akhir file) sehingga daftar ikut
-- memanjang saat panel di-resize. Sengaja TIDAK memakai UIFlexItem: kelas
-- itu bisa tidak tersedia di sebagian client dan error-nya mematikan
-- seluruh script (itulah sebabnya versi sebelumnya tampak kosong).
local function buatScrollFlex(parent, tinggiDefault, isiMin)
  local s = buat("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, tinggiDefault),
    BackgroundColor3 = Warna.Hitam2,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Warna.Emas,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    LayoutOrder = nextOrder(),
    ZIndex = 102,
  }, parent)
  buat("UICorner", { CornerRadius = UDim.new(0, 8) }, s)
  s:SetAttribute("TinggiMin", isiMin or 100)
  return s
end

-- ===== Halaman 1: BALAPAN =====
local statusKartu = buatKartu(halaman1, "Status: Siaga")
buatJudul(halaman1, "Kontrol Lomba")
buatTombol(halaman1, "MULAI BALAPAN", Warna.Hijau, function() aksiMulai() end)
buatTombol(halaman1, "LEWATI PENUNGGU (LANGSUNG 3-2-1)", Warna.Item, function()
  if race and state == "COUNTDOWN" then
    race.skipPrep = true
    notif("Penunggu dilewati — hitung mundur akhir segera", Warna.Biru)
  else
    notif("Tidak ada penunggu yang berjalan (klik MULAI dulu)", Warna.Merah)
  end
end)
buatTombol(halaman1, "RACE SUDAH SELESAI!", Warna.Oranye, function() aksiSelesai() end)
buatTombol(halaman1, "RESET SESI", Warna.Merah, function() aksiReset() end)
buatTombol(halaman1, "KIRIM DAFTAR PESERTA KE CHAT", Warna.Biru, function()
  local racers = dapatRacers()
  if #racers == 0 then
    notif("Belum ada PESERTA untuk dikirim", Warna.Merah)
    return
  end
  kirimDaftarPeserta(racers)
end)

buatJudul(halaman1, "Pop-up Tambahan")
local btnToggleLB = buatTombol(halaman1, "LIVE LEADERBOARD: SEMBUNYI", Warna.Item, function() end)
local btnToggleHasil = buatTombol(halaman1, "HASIL AKHIR: SEMBUNYI", Warna.Item, function() end)
local btnToggleFPS = buatTombol(halaman1, "FPS MONITOR: SEMBUNYI", Warna.Item, function() end)

buatJudul(halaman1, "Sistem")
local btnHapus = buatTombol(halaman1, "HAPUS SCRIPT (UNLOAD)", Warna.Merah, function() aksiHapusScript() end)
buatKartu(halaman1,
  "v.6: TIDAK ADA notifikasi layar. Semua notifikasi dikirim ke CHAT "
  .. "SERVER: daftar peserta, MULAI (Lesgooo), 3 tercepat tiap CP, semua "
  .. "finish, pengumuman selesai + hasil akhir, plus info & peringatan panel.")

-- ===== Halaman 2: TITIK =====
buatJudul(halaman2, "Selector Mode Titik")
local selectorRow = buat("Frame", {
  Size = UDim2.new(1, 0, 0, 30),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  LayoutOrder = nextOrder(),
  ZIndex = 102,
}, halaman2)

local selectorBtns = {}
local selectorMode = { "START", "CP", "FINISH" }
local function setModeTitik(m)
  modeTitik = m
  for i, mm in ipairs(selectorMode) do
    local b = selectorBtns[i]
    local aktif = (mm == m)
    b.BackgroundColor3 = aktif and Warna.Emas or Warna.Item
    b.TextColor3 = aktif and Warna.Hitam or Warna.Redup
  end
end

for i, mm in ipairs(selectorMode) do
  local b = buat("TextButton", {
    Size = UDim2.new(1 / 3, -3, 1, 0),
    Position = UDim2.new((i - 1) / 3, (i - 1) * 3, 0, 0),
    BackgroundColor3 = Warna.Item,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = mm,
    TextColor3 = Warna.Redup,
    TextSize = 12,
    AutoButtonColor = false,
    ZIndex = 103,
  }, selectorRow)
  buat("UICorner", { CornerRadius = UDim.new(0, 7) }, b)
  selectorBtns[i] = b
  local modeLokal = mm
  track(b.MouseButton1Click:Connect(function()
    setModeTitik(modeLokal)
    notif("Mode selector: " .. modeLokal, Warna.Biru)
  end))
end
setModeTitik("START")

local btnVisibilitas = buatTombol(halaman2, "TITIK DI MAP: TAMPIL", Warna.Item, function() end)

buatKartu(halaman2,
  "PC: Ctrl+Klik di tanah = pasang • Ctrl+Klik tahan di titik = geser • "
  .. "Klik 2x di titik = hapus • START & FINISH timpa • CP nambah (maks 50). "
  .. "HP: pakai Salin / Muat Data Titik di bawah.")

buatJudul(halaman2, "Transfer Lintas Perangkat")
local tombolSalin = buatTombol(halaman2, "SALIN DATA TITIK (EXPORT)", Warna.Biru, function() end)
local kotakKode = buat("TextBox", {
  Size = UDim2.new(1, 0, 0, 44),
  BackgroundColor3 = Warna.Hitam2,
  BorderSizePixel = 0,
  Font = Enum.Font.GothamMedium,
  TextSize = 11,
  TextColor3 = Warna.Teks,
  PlaceholderText = "Tempel kode lintasan di sini untuk import…",
  PlaceholderColor3 = Warna.Redup,
  Text = "",
  TextWrapped = true,
  ClearTextOnFocus = false,
  TextXAlignment = Enum.TextXAlignment.Left,
  TextYAlignment = Enum.TextYAlignment.Top,
  LayoutOrder = nextOrder(),
  ZIndex = 102,
}, halaman2)
buat("UICorner", { CornerRadius = UDim.new(0, 8) }, kotakKode)
buat("UIPadding", {
  PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
  PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
}, kotakKode)
buatTombol(halaman2, "MUAT DATA TITIK (IMPORT)", Warna.Hijau, function()
  local ok, pesan = imporKode(kotakKode.Text)
  if ok then
    notif("Data titik berhasil dimuat — Start/CP/Finish dimuat ulang", Warna.Hijau)
    kotakKode.Text = ""
  else
    notif("Gagal muat: " .. pesan, Warna.Merah)
  end
end)

buatJudul(halaman2, "Daftar Titik (Auto-Saved ✓) — area ini membesar")
local titikScroll = buatScrollFlex(halaman2, 180, 100)

-- ===== Halaman 3: PESERTA =====
buatTombol(halaman3, "TES CHAT — CEK PENGUMUMAN KE SERVER", Warna.Item, function()
  if tesChatDiagnostik then
    tesChatDiagnostik()
  end
end)
buatTombol(halaman3, "LOG SIARAN CHAT (STATUS TIAP PESAN)", Warna.Biru, function()
  V5.chat.tampil(not (V5.chat.frame and V5.chat.frame.Visible))
end)
buatTombol(halaman3, "KIRIM ULANG HASIL AKHIR KE CHAT", Warna.Item, function()
  if race and #results > 0 then
    V5.kirimHasil()
    notif("Hasil akhir dikirim ulang ke chat", Warna.Hijau)
  else
    notif("Belum ada hasil untuk dikirim", Warna.Merah)
  end
end)

buatTombol(halaman3, "PILIH SEMUA JADI PESERTA", Warna.Hijau, function()
  local n = 0
  for _, p in ipairs(Players:GetPlayers()) do
    if p ~= localPlayer then
      roles[p.UserId] = "PESERTA"
      konfirmasiUbah[p.UserId] = nil
      n += 1
    end
  end
  if renderRoster then renderRoster() end
  if refreshUI then refreshUI() end
  notif(n .. " pemain ditetapkan jadi PESERTA", Warna.Hijau)
end)

local btnHostIkut = buatTombol(halaman3,
  "IKUT BALAP SEBAGAI PESERTA (HOST): TIDAK", Warna.Item, function() end)

buatJudul(halaman3, "Daftar Pemain & Role — area ini membesar")
local rosterScroll = buatScrollFlex(halaman3, 160, 90)

buatJudul(halaman3, "Aturan Role")
buatKartu(halaman3,
  "HOST = kamu (penjalan script), boleh ikut balap via tombol di atas. "
  .. "PANITIA = tim host, tidak dihitung pembalap. PESERTA = pembalap resmi. "
  .. "Role PESERTA TERKUNCI: hanya bisa dibuka dengan klik role 2x cepat "
  .. "(konfirmasi Host), atau otomatis lepas saat pemain keluar server.")

-- ===== Halaman 4: LINTASAN & REKOR =====
V5.kartuAktif = buatKartu(V5.h4, "Lintasan aktif: —")
V5.namaBox = buat("TextBox", {
  Size = UDim2.new(1, 0, 0, 30),
  BackgroundColor3 = Warna.Hitam2,
  BorderSizePixel = 0,
  Font = Enum.Font.GothamMedium,
  TextSize = 12,
  TextColor3 = Warna.Teks,
  PlaceholderText = "Nama lintasan (maks. 24 huruf)…",
  PlaceholderColor3 = Warna.Redup,
  Text = "",
  ClearTextOnFocus = false,
  TextXAlignment = Enum.TextXAlignment.Left,
  LayoutOrder = nextOrder(),
  ZIndex = 102,
}, V5.h4)
buat("UICorner", { CornerRadius = UDim.new(0, 8) }, V5.namaBox)
buat("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, V5.namaBox)
buatTombol(V5.h4, "SIMPAN LINTASAN INI", Warna.Hijau, function() V5.simpanLintasan(V5.namaBox.Text) end)
buatJudul(V5.h4, "Lintasan Tersimpan — area ini membesar")
V5.lintasanScroll = buatScrollFlex(V5.h4, 140, 80)
buat("UIListLayout", {
  SortOrder = Enum.SortOrder.LayoutOrder,
  Padding = UDim.new(0, 4),
}, V5.lintasanScroll)
buatJudul(V5.h4, "Rekor Lintasan Aktif")
V5.rekorKartu = buatKartu(V5.h4, "Belum ada rekor.")
buatTombol(V5.h4, "RESET REKOR LINTASAN INI", Warna.Merah, function() V5.resetRekor() end, 30)

V5.cariLintasan = function(nama)
  for i, l in ipairs(V5.lintasan) do
    if l.nama == nama then return i end
  end
  return nil
end

V5.simpanLintasan = function(nama)
  nama = tostring(nama or ""):gsub("^%s+", ""):gsub("%s+$", "")
  nama = nama:sub(1, 24)
  if nama == "" then nama = V5.aktif or "" end
  if nama == "" then
    notif("Isi nama lintasan dulu", Warna.Merah)
    return
  end
  if not (titik.start and titik.finish) then
    notif("Pasang START dan FINISH dulu sebelum menyimpan lintasan", Warna.Merah)
    return
  end
  local idx = V5.cariLintasan(nama)
  if not idx and #V5.lintasan >= 30 then
    notif("Maksimal 30 lintasan tersimpan — hapus salah satu dulu", Warna.Merah)
    return
  end
  local entri = { nama = nama, data = dataTitikTabel() }
  if idx then
    V5.lintasan[idx] = entri
  else
    V5.lintasan[#V5.lintasan + 1] = entri
  end
  V5.aktif = nama
  V5.namaBox.Text = ""
  simpanTitik()
  V5.renderLintasan()
  V5.renderRekor()
  refreshUI()
  notif((idx and "Lintasan diperbarui: " or "Lintasan disimpan: ") .. nama, Warna.Hijau)
end

V5.muatLintasan = function(nama)
  if state ~= "IDLE" then
    notif("Reset sesi dulu sebelum mengganti lintasan", Warna.Merah)
    return
  end
  local idx = V5.cariLintasan(nama)
  if not idx then return end
  if not terapkanData(V5.lintasan[idx].data) then
    notif("Data lintasan rusak — tidak bisa dimuat", Warna.Merah)
    return
  end
  V5.aktif = nama
  rebuildSemua()
  renderTitikList()
  simpanTitik()
  V5.renderLintasan()
  V5.renderRekor()
  refreshUI()
  notif("Lintasan dimuat: " .. nama, Warna.Hijau)
end

V5.hapusLintasan = function(nama)
  local idx = V5.cariLintasan(nama)
  if not idx then return end
  local p = V5.hapusPending
  if p and p.nama == nama and os.clock() - p.t < 3 then
    table.remove(V5.lintasan, idx)
    V5.hapusPending = nil
    if V5.aktif == nama then V5.aktif = nil end
    simpanTitik()
    V5.renderLintasan()
    refreshUI()
    notif("Lintasan dihapus: " .. nama, Warna.Biru)
  else
    V5.hapusPending = { nama = nama, t = os.clock() }
    notif("Klik HAPUS sekali lagi (3 detik) untuk menghapus " .. nama, Warna.Oranye)
  end
end

V5.resetRekor = function()
  local key = V5.kunciAktif()
  if not key then
    notif("Pasang START dan FINISH dulu", Warna.Merah)
    return
  end
  if not V5.rekor[key] then
    notif("Lintasan ini belum punya rekor", Warna.Redup)
    return
  end
  if V5.resetPending and os.clock() - V5.resetPending < 3 then
    V5.resetPending = nil
    V5.rekor[key] = nil
    simpanTitik()
    V5.renderRekor()
    notif("Rekor lintasan ini direset", Warna.Biru)
  else
    V5.resetPending = os.clock()
    notif("Klik RESET REKOR sekali lagi (3 detik) untuk konfirmasi", Warna.Oranye)
  end
end

V5.renderLintasan = function()
  for _, c in ipairs(V5.lintasanScroll:GetChildren()) do
    if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end
  end
  V5.kartuAktif.Text = string.format("Lintasan aktif: %s\nCP: %d • Lap: %d",
    V5.aktif or "(belum diberi nama)", #titik.cps, V5.S.laps)

  if #V5.lintasan == 0 then
    local row = buat("TextLabel", {
      Size = UDim2.new(1, 0, 0, 24),
      BackgroundColor3 = Warna.Item,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamMedium,
      Text = "Belum ada lintasan tersimpan",
      TextColor3 = Warna.Redup,
      TextSize = 11,
      TextXAlignment = Enum.TextXAlignment.Left,
      LayoutOrder = 1,
      ZIndex = 103,
    }, V5.lintasanScroll)
    buat("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
    buat("UIPadding", { PaddingLeft = UDim.new(0, 8) }, row)
    return
  end

  for i, l in ipairs(V5.lintasan) do
    local aktif = (l.nama == V5.aktif)
    local row = buat("Frame", {
      Size = UDim2.new(1, -6, 0, 30),
      BackgroundColor3 = Warna.Item,
      BorderSizePixel = 0,
      LayoutOrder = i,
      ZIndex = 103,
    }, V5.lintasanScroll)
    buat("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
    if aktif then
      buat("UIStroke", { Color = Warna.Emas, Thickness = 1, Transparency = 0.3 }, row)
    end
    local jumlahCp = (type(l.data.c) == "table") and #l.data.c or 0
    buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 8, 0, 0),
      Size = UDim2.new(1, -130, 1, 0),
      Font = Enum.Font.GothamSemibold,
      Text = (aktif and "● " or "") .. l.nama .. "  (" .. jumlahCp .. " CP)",
      TextColor3 = aktif and Warna.Emas or Warna.Teks,
      TextSize = 11,
      TextTruncate = Enum.TextTruncate.AtEnd,
      TextXAlignment = Enum.TextXAlignment.Left,
      ZIndex = 104,
    }, row)
    local namaLokal = l.nama
    local bMuat = buat("TextButton", {
      Size = UDim2.fromOffset(56, 22),
      Position = UDim2.new(1, -118, 0.5, -11),
      BackgroundColor3 = Warna.Hijau,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamBold,
      Text = "MUAT",
      TextColor3 = Warna.Putih,
      TextSize = 11,
      ZIndex = 104,
    }, row)
    buat("UICorner", { CornerRadius = UDim.new(0, 6) }, bMuat)
    track(bMuat.MouseButton1Click:Connect(function() V5.muatLintasan(namaLokal) end))
    local bHapus = buat("TextButton", {
      Size = UDim2.fromOffset(56, 22),
      Position = UDim2.new(1, -58, 0.5, -11),
      BackgroundColor3 = Warna.Merah,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamBold,
      Text = "HAPUS",
      TextColor3 = Warna.Putih,
      TextSize = 11,
      ZIndex = 104,
    }, row)
    buat("UICorner", { CornerRadius = UDim.new(0, 6) }, bHapus)
    track(bHapus.MouseButton1Click:Connect(function() V5.hapusLintasan(namaLokal) end))
  end
end

V5.renderRekor = function()
  local key = V5.kunciAktif()
  if not key then
    V5.rekorKartu.Text = "Pasang START dan FINISH dulu untuk melihat rekor."
    return
  end
  local rk = V5.rekor[key]
  if not rk or #rk.top == 0 then
    V5.rekorKartu.Text = string.format("Lintasan %d lap: belum ada rekor — selesaikan satu balapan.", V5.S.laps)
    return
  end
  local baris = { string.format("🏆 TOP %d • lintasan %d lap", math.min(5, #rk.top), V5.S.laps) }
  for i = 1, math.min(5, #rk.top) do
    local e = rk.top[i]
    baris[#baris + 1] = string.format("%d. %s — %s (%s)", i, e.disp, formatWaktu(e.time), e.tgl or "-")
  end
  if rk.lap then
    baris[#baris + 1] = string.format("⚡ Lap terbaik: %s — %s", rk.lap.disp, formatWaktu(rk.lap.time))
  end
  V5.rekorKartu.Text = table.concat(baris, "\n")
end

-- ===== Halaman 5: SETEL =====
V5.stepper = function(parent, label, kunci, minV, maxV, langkah, fmt)
  local row = buat("Frame", {
    Size = UDim2.new(1, 0, 0, 30),
    BackgroundColor3 = Warna.Item,
    BorderSizePixel = 0,
    LayoutOrder = nextOrder(),
    ZIndex = 102,
  }, parent)
  buat("UICorner", { CornerRadius = UDim.new(0, 8) }, row)
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 10, 0, 0),
    Size = UDim2.new(1, -130, 1, 0),
    Font = Enum.Font.GothamMedium,
    Text = label,
    TextColor3 = Warna.Teks,
    TextSize = 12,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 103,
  }, row)
  local function tombolKecil(teks, posX)
    local b = buat("TextButton", {
      Size = UDim2.fromOffset(26, 22),
      Position = UDim2.new(1, posX, 0.5, -11),
      BackgroundColor3 = Warna.Hitam,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamBold,
      Text = teks,
      TextColor3 = Warna.Putih,
      TextSize = 16,
      ZIndex = 103,
    }, row)
    buat("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
    return b
  end
  local minus = tombolKecil("–", -112)
  local nilai = buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -84, 0, 0),
    Size = UDim2.fromOffset(52, 30),
    Font = Enum.Font.GothamBold,
    Text = fmt and fmt(V5.S[kunci]) or tostring(V5.S[kunci]),
    TextColor3 = Warna.Emas,
    TextSize = 13,
    TextScaled = true,
    ZIndex = 103,
  }, row)
  buat("UITextSizeConstraint", { MaxTextSize = 13, MinTextSize = 7 }, nilai)
  local plus = tombolKecil("+", -30)
  local function ubah(delta)
    V5.S[kunci] = math.clamp(V5.S[kunci] + delta, minV, maxV)
    nilai.Text = fmt and fmt(V5.S[kunci]) or tostring(V5.S[kunci])
    simpanTitik()
    V5.renderLintasan()
    V5.renderRekor()
    refreshUI()
  end
  track(minus.MouseButton1Click:Connect(function() ubah(-langkah) end))
  track(plus.MouseButton1Click:Connect(function() ubah(langkah) end))
  return nilai
end

V5.toggle = function(parent, label, kunci)
  local b
  local function tampil()
    local on = V5.S[kunci]
    b.Text = label .. ": " .. (on and "AKTIF" or "MATI")
    b.BackgroundColor3 = on and Warna.Hijau or Warna.Item
    b.TextColor3 = on and Warna.Putih or teksUntuk(Warna.Item)
  end
  b = buatTombol(parent, label, Warna.Item, function()
    V5.S[kunci] = not V5.S[kunci]
    tampil()
    simpanTitik()
  end, 30)
  b.TextSize = 12
  tampil()
  return b
end

buatJudul(V5.h5, "Aturan Lomba (berlaku di balapan berikutnya)")
V5.stepper(V5.h5, "Jumlah lap", "laps", 1, 20, 1)
V5.stepper(V5.h5, "Penunggu start (detik)", "prep", 0, 300, 5)
V5.stepper(V5.h5, "Hitung mundur (detik)", "countdown", 1, 10, 1)
V5.stepper(V5.h5, "Batas waktu (detik, 0=mati)", "maxRace", 0, 3600, 30)
buatJudul(V5.h5, "Anti-Curang")
V5.toggle(V5.h5, "Auto-DQ teleport", "autoDQ")
V5.stepper(V5.h5, "Batas lompatan (stud)", "lompat", 50, 1000, 25)
buatKartu(V5.h5,
  "Lompatan posisi sebesar batas ini dalam satu frame dianggap curiga teleport. "
  .. "Auto-DQ MATI = hanya peringatan ⚠ di chat server (disarankan; lag berat "
  .. "bisa memicu deteksi palsu). Respawn tidak dihitung.")
buatJudul(V5.h5, "Lainnya")
V5.toggle(V5.h5, "Umumkan tiap lap ke chat", "lapChat")
V5.toggle(V5.h5, "Suara hitung mundur & finish", "suara")
buatKartu(V5.h5,
  "Tersimpan otomatis. Ubah lap/titik = rekor lintasan terpisah. "
  .. "Urutan pengumuman chat: daftar peserta → hitung mundur → MULAI "
  .. "(Lesgooo) → 3 tercepat tiap CP → semua finish → hasil akhir.")

-- ===== Penyetel tinggi daftar (menggantikan UIFlexItem) =====
-- Saat panel di-resize, daftar titik & pemain ikut memanjang mengisi sisa
-- tinggi halaman: tinggi = tinggi halaman - jumlah tinggi elemen lain.
local function tinggiElemenLain(halaman, kecuali)
  local total = 0
  for _, c in ipairs(halaman:GetChildren()) do
    if c ~= kecuali and (c:IsA("Frame") or c:IsA("TextLabel")
      or c:IsA("TextBox") or c:IsA("TextButton")) then
      total += c.AbsoluteSize.Y + 6  -- 6 = padding UIListLayout
    end
  end
  return total
end

local function sesuaikanTinggiDaftar()
  if not body.Visible then return end
  for _, pasangan in ipairs({ { halaman2, titikScroll }, { halaman3, rosterScroll }, { V5.h4, V5.lintasanScroll } }) do
    local halaman, daftar = pasangan[1], pasangan[2]
    local tersisa = halaman.AbsoluteSize.Y - tinggiElemenLain(halaman, daftar)
    local minimal = daftar:GetAttribute("TinggiMin") or 100
    if tersisa > 0 then
      daftar.Size = UDim2.new(1, 0, 0, math.max(minimal, tersisa))
    end
  end
end

-- Pantau perubahan ukuran panel (drag/resize/collapse) lalu terapkan
local lastW, lastH = -1, -1
track(RunService.Heartbeat:Connect(function()
  local a = root.AbsoluteSize
  if a.X ~= lastW or a.Y ~= lastH then
    lastW, lastH = a.X, a.Y
    pcall(sesuaikanTinggiDaftar)
  end
end))
pcall(sesuaikanTinggiDaftar)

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

--// ================= FACTORY JENDELA POP-UP (drag + resize + close) =================
local function buatJendelaPopup(nama, judulTeks, posisi, ukuran, minW, minH)
  local f = buat("Frame", {
    Name = nama,
    Position = posisi,
    Size = ukuran,
    BackgroundColor3 = Warna.Panel,
    BorderSizePixel = 0,
    Visible = false,
    Active = true,
    ZIndex = 200,
  }, screenGui)
  buat("UICorner", { CornerRadius = UDim.new(0, 12) }, f)
  buat("UIStroke", { Color = Warna.Garis, Thickness = 1, Transparency = 0.2 }, f)

  local judul = buat("Frame", {
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundColor3 = Warna.Hitam2,
    BorderSizePixel = 0,
    ZIndex = 201,
    Active = true,
  }, f)
  buat("UICorner", { CornerRadius = UDim.new(0, 12) }, judul)
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 10, 0, 0),
    Size = UDim2.new(1, -46, 1, 0),
    Font = Enum.Font.GothamBold,
    Text = judulTeks,
    TextColor3 = Warna.Emas,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 202,
  }, judul)
  local tutup = buat("TextButton", {
    Size = UDim2.fromOffset(22, 22),
    Position = UDim2.new(1, -26, 0.5, -11),
    BackgroundColor3 = Warna.Hitam,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "X",
    TextColor3 = Warna.Putih,
    TextSize = 12,
    AutoButtonColor = true,
    ZIndex = 203,
  }, judul)
  buat("UICorner", { CornerRadius = UDim.new(0, 6) }, tutup)

  local grip = buat("TextButton", {
    Size = UDim2.fromOffset(16, 16),
    Position = UDim2.new(1, -18, 1, -18),
    BackgroundColor3 = Warna.Item,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "◢",
    TextColor3 = Warna.Redup,
    TextSize = 11,
    AutoButtonColor = true,
    ZIndex = 204,
  }, f)
  buat("UICorner", { CornerRadius = UDim.new(0, 5) }, grip)

  -- Geser jendela lewat header
  do
    local dragging = false
    local dragStart = nil
    local startPos = nil
    track(judul.InputBegan:Connect(function(input)
      if input.UserInputType == Enum.UserInputType.MouseButton1
      or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = f.Position
      end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
      if not dragging then return end
      if input.UserInputType == Enum.UserInputType.MouseMovement
      or input.UserInputType == Enum.UserInputType.Touch then
        local d = input.Position - dragStart
        f.Position = UDim2.new(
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

  -- Ubah ukuran lewat grip kanan-bawah
  do
    local resizing = false
    local mulaiPos = nil
    local mulaiUkuran = nil
    track(grip.InputBegan:Connect(function(input)
      if input.UserInputType == Enum.UserInputType.MouseButton1
      or input.UserInputType == Enum.UserInputType.Touch then
        resizing = true
        mulaiPos = input.Position
        mulaiUkuran = f.Size
      end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
      if not resizing then return end
      if input.UserInputType == Enum.UserInputType.MouseMovement
      or input.UserInputType == Enum.UserInputType.Touch then
        local d = input.Position - mulaiPos
        local w = math.clamp(mulaiUkuran.X.Offset + d.X, minW, 900)
        local h = math.clamp(mulaiUkuran.Y.Offset + d.Y, minH, 900)
        f.Size = UDim2.fromOffset(w, h)
      end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
      if input.UserInputType == Enum.UserInputType.MouseButton1
      or input.UserInputType == Enum.UserInputType.Touch then
        resizing = false
      end
    end))
  end

  return f, tutup
end

--// ================= JENDELA: LIVE LEADERBOARD =================
local lbFrame, lbTutup = buatJendelaPopup(
  "LiveLeaderboard", "🏆 LIVE LEADERBOARD",
  UDim2.new(0, 12, 0.32, 0), UDim2.fromOffset(300, 210), 230, 130)

local lbScroll = buat("ScrollingFrame", {
  Position = UDim2.new(0, 8, 0, 30),
  Size = UDim2.new(1, -16, 1, -40),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  ScrollBarThickness = 4,
  ScrollBarImageColor3 = Warna.Emas,
  CanvasSize = UDim2.new(0, 0, 0, 0),
  AutomaticCanvasSize = Enum.AutomaticSize.Y,
  ScrollingDirection = Enum.ScrollingDirection.Y,
  ZIndex = 202,
}, lbFrame)
buat("UIListLayout", {
  SortOrder = Enum.SortOrder.LayoutOrder,
  Padding = UDim.new(0, 3),
}, lbScroll)

--// ================= JENDELA: HASIL AKHIR =================
local hasilFrame, hasilTutup = buatJendelaPopup(
  "HasilAkhir", "🏆 HASIL AKHIR BALAPAN",
  UDim2.new(0, 12, 0.28, 0), UDim2.fromOffset(300, 300), 240, 200)

local hasilPodium = buat("Frame", {
  Position = UDim2.new(0, 8, 0, 30),
  Size = UDim2.new(1, -16, 0, 78),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  ZIndex = 202,
}, hasilFrame)

local medali = { "🥇 #1", "🥈 #2", "🥉 #3" }
local warnaJuara = { Warna.Emas, Warna.Redup, Warna.Oranye }
local hasilPodiumCells = {}
for rank = 1, 3 do
  local row = buat("Frame", {
    Size = UDim2.new(1, 0, 0, 24),
    Position = UDim2.new(0, 0, 0, (rank - 1) * 26),
    BackgroundColor3 = Warna.Item,
    BorderSizePixel = 0,
    ZIndex = 202,
  }, hasilPodium)
  buat("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
  buat("UIStroke", { Color = warnaJuara[rank], Thickness = 1, Transparency = 0.45 }, row)
  local nama = buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 6, 0, 0),
    Size = UDim2.new(0.62, -6, 1, 0),
    Font = Enum.Font.GothamSemibold,
    Text = medali[rank] .. "  —",
    TextColor3 = Warna.Teks,
    TextSize = 12,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 203,
  }, row)
  local waktu = buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0.62, 0, 0, 0),
    Size = UDim2.new(0.38, -6, 1, 0),
    Font = Enum.Font.GothamSemibold,
    Text = "-",
    TextColor3 = Warna.Redup,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 203,
  }, row)
  hasilPodiumCells[rank] = { nama = nama, waktu = waktu }
end

local hasilListJudul = buat("TextLabel", {
  Position = UDim2.new(0, 8, 0, 110),
  Size = UDim2.new(1, -16, 0, 14),
  BackgroundTransparency = 1,
  Font = Enum.Font.GothamBold,
  Text = "CATATAN WAKTU LENGKAP",
  TextColor3 = Warna.Emas,
  TextSize = 10,
  TextXAlignment = Enum.TextXAlignment.Left,
  ZIndex = 202,
}, hasilFrame)

local hasilScroll = buat("ScrollingFrame", {
  Position = UDim2.new(0, 8, 0, 126),
  Size = UDim2.new(1, -16, 1, -134),
  BackgroundTransparency = 1,
  BorderSizePixel = 0,
  ScrollBarThickness = 4,
  ScrollBarImageColor3 = Warna.Emas,
  CanvasSize = UDim2.new(0, 0, 0, 0),
  AutomaticCanvasSize = Enum.AutomaticSize.Y,
  ScrollingDirection = Enum.ScrollingDirection.Y,
  ZIndex = 202,
}, hasilFrame)
buat("UIListLayout", {
  SortOrder = Enum.SortOrder.LayoutOrder,
  Padding = UDim.new(0, 3),
}, hasilScroll)

--// ================= JENDELA: FPS MONITOR (real-time, gaya FPS Counter ID) =================
-- Angka FPS sesaat per frame (dihaluskan rata-rata bergerak) + statistik
-- Min / Maks / Rata-rata dari 60 detik terakhir + tombol reset & minimize.
local fpsFrame, fpsTutup = buatJendelaPopup(
  "FpsMonitor", "📊 FPS Monitor",
  UDim2.new(0, 12, 0.75, 0), UDim2.fromOffset(190, 132), 150, 90)

local fpsLabel = buat("TextLabel", {
  Name = "LabelFps",
  Position = UDim2.new(0, 10, 0, 30),
  Size = UDim2.new(1, -20, 0, 36),
  BackgroundTransparency = 1,
  Font = Enum.Font.GothamBlack,
  Text = "FPS: --",
  TextColor3 = Warna.Putih,
  TextSize = 26,
  TextXAlignment = Enum.TextXAlignment.Left,
  ZIndex = 202,
}, fpsFrame)

local fpsStatLabel = buat("TextLabel", {
  Name = "LabelStatistik",
  Position = UDim2.new(0, 10, 0, 68),
  Size = UDim2.new(1, -20, 0, 44),
  BackgroundTransparency = 1,
  Font = Enum.Font.Gotham,
  Text = "Mengumpulkan data...",
  TextColor3 = Color3.fromRGB(200, 200, 215),
  TextSize = 13,
  TextXAlignment = Enum.TextXAlignment.Left,
  ZIndex = 202,
}, fpsFrame)

-- Angka = apa yang benar-benar dirender Roblox. Kalau mentok 30/60, itu
-- batas setelan Roblox atau HP — bukan salah script.
local fpsHint = buat("TextLabel", {
  Name = "LabelPetunjuk",
  Position = UDim2.new(0, 10, 1, -16),
  Size = UDim2.new(1, -20, 0, 12),
  BackgroundTransparency = 1,
  Font = Enum.Font.Gotham,
  Text = "Mentok 30/60? Esc → Settings → Max Frame Rate",
  TextColor3 = Warna.Redup,
  TextSize = 9,
  TextXAlignment = Enum.TextXAlignment.Left,
  ZIndex = 202,
}, fpsFrame)

-- Tombol di header: 🔄 reset statistik & ➖/➕ minimize panel
local btnFpsReset = buat("TextButton", {
  Size = UDim2.fromOffset(22, 22),
  Position = UDim2.new(1, -52, 0.5, -11),
  BackgroundColor3 = Warna.Hitam,
  BorderSizePixel = 0,
  Font = Enum.Font.GothamBold,
  Text = "🔄",
  TextColor3 = Warna.Putih,
  TextSize = 11,
  AutoButtonColor = true,
  ZIndex = 203,
}, fpsFrame)
buat("UICorner", { CornerRadius = UDim.new(1, 0) }, btnFpsReset)

local btnFpsMinim = buat("TextButton", {
  Size = UDim2.fromOffset(22, 22),
  Position = UDim2.new(1, -78, 0.5, -11),
  BackgroundColor3 = Warna.Hitam,
  BorderSizePixel = 0,
  Font = Enum.Font.GothamBold,
  Text = "➖",
  TextColor3 = Warna.Putih,
  TextSize = 11,
  AutoButtonColor = true,
  ZIndex = 203,
}, fpsFrame)
buat("UICorner", { CornerRadius = UDim.new(1, 0) }, btnFpsMinim)

--// ================= DIALOG RENAME TITIK =================
local renameTarget = nil  -- idKey titik yang sedang di-rename
local renameFrame = buat("Frame", {
  Name = "RenameDialog",
  AnchorPoint = Vector2.new(0.5, 0.5),
  Position = UDim2.new(0.5, 0, 0.45, 0),
  Size = UDim2.fromOffset(320, 160),
  BackgroundColor3 = Warna.Hitam,
  BorderSizePixel = 0,
  Visible = false,
  ZIndex = 900,
}, screenGui)
buat("UICorner", { CornerRadius = UDim.new(0, 12) }, renameFrame)
buat("UIStroke", { Color = Warna.Emas, Thickness = 1.5, Transparency = 0.2 }, renameFrame)

buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 14, 0, 10),
  Size = UDim2.new(1, -28, 0, 20),
  Font = Enum.Font.GothamBold,
  Text = "✏️ RENAME TITIK",
  TextColor3 = Warna.Emas,
  TextSize = 15,
  TextXAlignment = Enum.TextXAlignment.Left,
  ZIndex = 901,
}, renameFrame)

local renameInput = buat("TextBox", {
  Position = UDim2.new(0, 14, 0, 38),
  Size = UDim2.new(1, -28, 0, 36),
  BackgroundColor3 = Warna.Panel,
  BorderSizePixel = 0,
  Font = Enum.Font.GothamMedium,
  TextSize = 14,
  TextColor3 = Warna.Putih,
  PlaceholderText = "Tulis nama titik…",
  PlaceholderColor3 = Warna.Redup,
  Text = "",
  ClearTextOnFocus = false,
  ZIndex = 901,
}, renameFrame)
buat("UICorner", { CornerRadius = UDim.new(0, 8) }, renameInput)
buat("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, renameInput)

local renameInfo = buat("TextLabel", {
  BackgroundTransparency = 1,
  Position = UDim2.new(0, 14, 0, 78),
  Size = UDim2.new(1, -28, 0, 14),
  Font = Enum.Font.GothamMedium,
  Text = "Kosongkan untuk kembali ke nama default.",
  TextColor3 = Warna.Redup,
  TextSize = 11,
  TextXAlignment = Enum.TextXAlignment.Left,
  ZIndex = 901,
}, renameFrame)

local renameOk = buat("TextButton", {
  Size = UDim2.new(0.5, -22, 0, 34),
  Position = UDim2.new(0, 14, 1, -46),
  BackgroundColor3 = Warna.Hijau,
  Font = Enum.Font.GothamBold,
  Text = "SIMPAN",
  TextColor3 = Warna.Putih,
  TextSize = 13,
  BorderSizePixel = 0,
  AutoButtonColor = true,
  ZIndex = 902,
}, renameFrame)
buat("UICorner", { CornerRadius = UDim.new(0, 8) }, renameOk)

local renameBatal = buat("TextButton", {
  Size = UDim2.new(0.5, -22, 0, 34),
  Position = UDim2.new(0.5, 8, 1, -46),
  BackgroundColor3 = Warna.Merah,
  Font = Enum.Font.GothamBold,
  Text = "BATAL",
  TextColor3 = Warna.Putih,
  TextSize = 13,
  BorderSizePixel = 0,
  AutoButtonColor = true,
  ZIndex = 902,
}, renameFrame)
buat("UICorner", { CornerRadius = UDim.new(0, 8) }, renameBatal)

local function bukaRename(idKey)
  local data = posisiTitik(idKey)
  if not data then return end
  renameTarget = idKey
  local namaSekarang = ""
  if idKey == "start" then
    namaSekarang = titik.start.name or ""
  elseif idKey == "finish" then
    namaSekarang = titik.finish.name or ""
  else
    namaSekarang = data.obj.name or ""
  end
  renameInput.Text = namaSekarang
  renameFrame.Visible = true
end

local function terapkanRename()
  if not renameTarget then renameFrame.Visible = false return end
  local idKey = renameTarget
  local data = posisiTitik(idKey)
  if not data then renameFrame.Visible = false return end
  local namaBaru = renameInput.Text:gsub("[\r\n]", " "):gsub("^%s+", ""):gsub("%s+$", "")
  if #namaBaru > 20 then namaBaru = namaBaru:sub(1, 20) end
  if namaBaru == "" then namaBaru = nil end
  if idKey == "start" then
    titik.start.name = namaBaru
  elseif idKey == "finish" then
    titik.finish.name = namaBaru
  else
    data.obj.name = namaBaru
  end
  renameTarget = nil
  renameFrame.Visible = false
  rebuildVisual(idKey)
  simpanTitik()
  if renderTitikList then renderTitikList() end
  notif("Nama titik diganti → " .. (namaBaru or "default") .. " • tersimpan ✓", Warna.Biru)
end

track(renameOk.MouseButton1Click:Connect(terapkanRename))
track(renameBatal.MouseButton1Click:Connect(function()
  renameTarget = nil
  renameFrame.Visible = false
end))

--// ================= TELEPORT PRIBADI (karakter host sendiri) =================
local function teleportKeTitik(idKey)
  task.spawn(function()
    local data = posisiTitik(idKey)
    if not data then return end
    local pos = data.pos
    pcall(function()
      localPlayer:RequestStreamAroundAsync(pos, 3)
    end)
    local char, hrp, hum
    for _ = 1, 40 do
      char, hrp, hum = getChar()
      if char and hrp and hum and hum.Health > 0 then break end
      task.wait(0.25)
    end
    if not (char and hrp and hum) then
      notif("Teleport gagal: karakter belum siap", Warna.Merah)
      return
    end
    local gy = raycastTanah(pos.X, pos.Y + 10, pos.Z, 80) or pos.Y
    local off = feetOffset(char)
    pcall(function() hum.Sit = false end)
    char:PivotTo(CFrame.new(pos.X, gy + off + 0.1, pos.Z))
    pcall(function()
      hrp.AssemblyLinearVelocity = Vector3.zero
      hrp.AssemblyAngularVelocity = Vector3.zero
    end)
    task.wait(0.3)
    -- Koreksi supaya telapak kaki pas di permukaan
    for _ = 1, 3 do
      char, hrp = getChar()
      if not (char and hrp) then break end
      local fy = raycastTanah(hrp.Position.X, hrp.Position.Y + 1, hrp.Position.Z, 12)
      if not fy then break end
      local kaki = hrp.Position.Y - feetOffset(char)
      if math.abs(kaki - fy) > 0.6 then
        char:PivotTo(CFrame.new(hrp.Position.X, fy + feetOffset(char) + 0.1, hrp.Position.Z) * hrp.CFrame.Rotation)
        task.wait(0.2)
      else
        break
      end
    end
    notif("Teleport ke titik selesai", Warna.Biru)
  end)
end

--// ================= RENDER: DAFTAR TITIK (TAB TITIK) =================
local function buatRowTitik(scroll, order, judul, warnaAksen, idKey, bisaRename)
  local row = buat("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = Warna.Item,
    BorderSizePixel = 0,
    LayoutOrder = order,
    ZIndex = 103,
  }, scroll)
  buat("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
  buat("UIStroke", { Color = warnaAksen, Thickness = 1, Transparency = 0.6 }, row)

  buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 8, 0, 2),
    Size = UDim2.new(1, -70, 0, 16),
    Font = Enum.Font.GothamBold,
    Text = judul,
    TextColor3 = warnaAksen,
    TextSize = 12,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 104,
  }, row)
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -60, 0, 2),
    Size = UDim2.new(0, 54, 0, 16),
    Font = Enum.Font.GothamMedium,
    Text = "✓ Auto-Saved",
    TextColor3 = Warna.HijauMuda,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 104,
  }, row)
  buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 8, 0, 16),
    Size = UDim2.new(1, -16, 0, 12),
    Font = Enum.Font.GothamMedium,
    Text = string.format("Posisi: %.0f, %.0f, %.0f",
      math.floor(posisiTitik(idKey).pos.X), math.floor(posisiTitik(idKey).pos.Y), math.floor(posisiTitik(idKey).pos.Z)),
    TextColor3 = Warna.Redup,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 104,
  }, row)

  local btnRow = buat("Frame", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 6, 0, 27),
    Size = UDim2.new(1, -12, 0, 15),
    BorderSizePixel = 0,
    ZIndex = 104,
  }, row)
  buat("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
  }, btnRow)

  local function tombolKecil(teks, warna, cb, order2, lebar)
    local b = buat("TextButton", {
      Size = UDim2.new(0, lebar, 1, 0),
      BackgroundColor3 = warna,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamBold,
      Text = teks,
      TextColor3 = teksUntuk(warna),
      TextSize = 10,
      AutoButtonColor = true,
      LayoutOrder = order2,
      ZIndex = 105,
    }, btnRow)
    buat("UICorner", { CornerRadius = UDim.new(0, 5) }, b)
    track(b.MouseButton1Click:Connect(cb))
    return b
  end

  if bisaRename then
    tombolKecil("✏️ Rename", Warna.Biru, function()
      bukaRename(idKey)
    end, 1, 66)
  else
    local spacer = buat("Frame", {
      Size = UDim2.new(0, 66, 1, 0),
      BackgroundTransparency = 1,
      LayoutOrder = 1,
    }, btnRow)
    spacer.Name = "Spacer"
  end
  tombolKecil("Teleport", Warna.Emas, function()
    teleportKeTitik(idKey)
  end, 2, 58)
  tombolKecil("Hapus", Warna.Merah, function()
    hapusTitikById(idKey)
  end, 3, 48)
end

renderTitikList = function()
  for _, c in ipairs(titikScroll:GetChildren()) do
    if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end
  end
  local order = 0
  if titik.start then
    order += 1
    local label = namaTitikLabel("start", titik.start)
    buatRowTitik(titikScroll, order, "🏁 START — " .. label, Warna.Emas, "start", true)
  else
    order += 1
    local row = buat("TextLabel", {
      Size = UDim2.new(1, 0, 0, 24),
      BackgroundColor3 = Warna.Item,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamMedium,
      Text = "🏁 START — belum ada (pilih mode START lalu Ctrl+Klik)",
      TextColor3 = Warna.Redup,
      TextSize = 11,
      TextXAlignment = Enum.TextXAlignment.Left,
      LayoutOrder = order,
      ZIndex = 103,
    }, titikScroll)
    buat("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
    buat("UIPadding", { PaddingLeft = UDim.new(0, 8) }, row)
  end
  for i, cp in ipairs(titik.cps) do
    order += 1
    local idKey = "cp:" .. cp.uid
    local label = namaTitikLabel(idKey, cp, i)
    buatRowTitik(titikScroll, order, "⭕ CP " .. i .. " — " .. label, Warna.CPPutih, idKey, true)
  end
  if #titik.cps == 0 then
    order += 1
    local row = buat("TextLabel", {
      Size = UDim2.new(1, 0, 0, 24),
      BackgroundColor3 = Warna.Item,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamMedium,
      Text = "⭕ CP — belum ada (pilih mode CP lalu Ctrl+Klik, maks 50)",
      TextColor3 = Warna.Redup,
      TextSize = 11,
      TextXAlignment = Enum.TextXAlignment.Left,
      LayoutOrder = order,
      ZIndex = 103,
    }, titikScroll)
    buat("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
    buat("UIPadding", { PaddingLeft = UDim.new(0, 8) }, row)
  end
  if titik.finish then
    order += 1
    local label = namaTitikLabel("finish", titik.finish)
    buatRowTitik(titikScroll, order, "🏆 FINISH — " .. label, Warna.BiruMuda, "finish", true)
  else
    order += 1
    local row = buat("TextLabel", {
      Size = UDim2.new(1, 0, 0, 24),
      BackgroundColor3 = Warna.Item,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamMedium,
      Text = "🏆 FINISH — belum ada (pilih mode FINISH lalu Ctrl+Klik)",
      TextColor3 = Warna.Redup,
      TextSize = 11,
      TextXAlignment = Enum.TextXAlignment.Left,
      LayoutOrder = order,
      ZIndex = 103,
    }, titikScroll)
    buat("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
    buat("UIPadding", { PaddingLeft = UDim.new(0, 8) }, row)
  end
end

--// ================= RENDER: ROSTER ROLE (TAB PESERTA) =================
local function jumlahRole()
  local peserta, panitia = 0, 0
  for _, p in ipairs(Players:GetPlayers()) do
    if p ~= localPlayer then
      if roles[p.UserId] == "PESERTA" then
        peserta += 1
      else
        panitia += 1
      end
    end
  end
  return peserta, panitia
end

renderRoster = function()
  for _, c in ipairs(rosterScroll:GetChildren()) do
    if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end
  end

  local daftar = {}
  for _, p in ipairs(Players:GetPlayers()) do
    table.insert(daftar, p)
  end
  table.sort(daftar, function(a, b)
    if (a == localPlayer) ~= (b == localPlayer) then
      return a == localPlayer
    end
    return a.DisplayName:lower() < b.DisplayName:lower()
  end)

  for i, p in ipairs(daftar) do
    local row = buat("Frame", {
      Size = UDim2.new(1, 0, 0, 38),
      BackgroundColor3 = Warna.Item,
      BorderSizePixel = 0,
      LayoutOrder = i,
      ZIndex = 103,
    }, rosterScroll)
    buat("UICorner", { CornerRadius = UDim.new(0, 6) }, row)

    local role = (p == localPlayer) and "HOST" or (roles[p.UserId] or "PANITIA")
    local warnaRole = Warna.Emas
    if role == "PESERTA" then warnaRole = Warna.HijauMuda end
    if role == "PANITIA" then warnaRole = Warna.BiruMuda end

    buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 8, 0, 3),
      Size = UDim2.new(1, -140, 0, 16),
      Font = Enum.Font.GothamSemibold,
      Text = p.DisplayName .. " (@" .. p.Name .. ")",
      TextColor3 = Warna.Teks,
      TextSize = 11,
      TextTruncate = Enum.TextTruncate.AtEnd,
      TextXAlignment = Enum.TextXAlignment.Left,
      ZIndex = 104,
    }, row)
    buat("TextLabel", {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 8, 0, 18),
      Size = UDim2.new(1, -140, 0, 14),
      Font = Enum.Font.GothamBold,
      Text = (role == "PESERTA") and ("🏷️ " .. role .. " 🔒") or ("🏷️ " .. role),
      TextColor3 = warnaRole,
      TextSize = 10,
      TextXAlignment = Enum.TextXAlignment.Left,
      ZIndex = 104,
    }, row)

    local btnRow = buat("Frame", {
      BackgroundTransparency = 1,
      AnchorPoint = Vector2.new(1, 0.5),
      Position = UDim2.new(1, -6, 0.5, 0),
      Size = UDim2.new(0, 128, 0, 24),
      BorderSizePixel = 0,
      ZIndex = 104,
    }, row)
    buat("UIListLayout", {
      FillDirection = Enum.FillDirection.Horizontal,
      Padding = UDim.new(0, 3),
      SortOrder = Enum.SortOrder.LayoutOrder,
    }, btnRow)

    if p == localPlayer then
      local badge = buat("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Warna.Hitam2,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        Text = hostIkutPeserta and "👑 HOST (kamu) 🤝 ikut balap" or "👑 HOST (kamu)",
        TextColor3 = hostIkutPeserta and Warna.HijauMuda or Warna.Emas,
        TextSize = 10,
        ZIndex = 105,
      }, btnRow)
      buat("UICorner", { CornerRadius = UDim.new(0, 5) }, badge)
    else
      local function tombolRole(teks, target)
        return buat("TextButton", {
          Size = UDim2.new(0.5, -2, 1, 0),
          BackgroundColor3 = (role == target) and Warna.Hitam2 or Warna.Item,
          BorderSizePixel = 0,
          Font = Enum.Font.GothamBold,
          Text = teks,
          TextColor3 = (role == target) and warnaRole or Warna.Redup,
          TextSize = 10,
          AutoButtonColor = true,
          ZIndex = 105,
        }, btnRow)
      end
      local bPanitia = tombolRole("PANITIA", "PANITIA")
      buat("UICorner", { CornerRadius = UDim.new(0, 5) }, bPanitia)
      local bPeserta = tombolRole("PESERTA", "PESERTA")
      buat("UICorner", { CornerRadius = UDim.new(0, 5) }, bPeserta)

      local function cobaUbahRole(target)
        local uid = p.UserId
        if role == target then return end
        -- Role lock: PESERTA hanya bisa diubah lewat konfirmasi Host 2x klik
        if role == "PESERTA" then
          local k = konfirmasiUbah[uid]
          if k and k.target == target and (os.clock() - k.t) <= 3 then
            konfirmasiUbah[uid] = nil
            roles[uid] = target
            notif(p.DisplayName .. " dibuka kuncinya (konfirmasi Host) → " .. target, Warna.Oranye)
            renderRoster()
            if refreshUI then refreshUI() end
            return
          end
          konfirmasiUbah[uid] = { target = target, t = os.clock() }
          notif("🔒 " .. p.DisplayName .. " PESERTA terkunci — klik sekali lagi (≤3 detik) untuk konfirmasi Host", Warna.Merah)
          return
        end
        konfirmasiUbah[uid] = nil
        roles[uid] = target
        renderRoster()
        if refreshUI then refreshUI() end
        notif(p.DisplayName .. " → " .. target, Warna.Biru)
      end

      track(bPanitia.MouseButton1Click:Connect(function()
        cobaUbahRole("PANITIA")
      end))
      track(bPeserta.MouseButton1Click:Connect(function()
        cobaUbahRole("PESERTA")
      end))
    end
  end

  if #daftar == 0 then
    local row = buat("TextLabel", {
      Size = UDim2.new(1, 0, 0, 24),
      BackgroundTransparency = 1,
      Font = Enum.Font.GothamMedium,
      Text = "Belum ada pemain di server…",
      TextColor3 = Warna.Redup,
      TextSize = 11,
      LayoutOrder = 1,
      ZIndex = 103,
    }, rosterScroll)
    row.Name = "Kosong"
  end
end

--// ================= RENDER: STATUS (TAB BALAPAN) =================
refreshUI = function()
  local waktu = "—"
  if race and race.t0 > 0 and (state == "RACING" or state == "FINISHED") then
    waktu = formatWaktu((race.waktuAkhir or os.clock()) - race.t0)
  end
  local peserta, panitia = jumlahRole()
  statusKartu.Text = table.concat({
    "Status: " .. namaStateSesi(),
    "Waktu: " .. waktu,
    string.format("Titik: START %s • CP %d/%d • FINISH %s",
      titik.start and "✓" or "✗",
      #titik.cps, CONFIG.MAX_CP,
      titik.finish and "✓" or "✗"),
    string.format("Peserta: %d%s • Panitia: %d",
      peserta, hostIkutPeserta and " (+host ikut)" or "", panitia),
    string.format("Lap: %d • Lintasan: %s",
      (race and race.laps) or V5.S.laps, V5.aktif or "(belum diberi nama)"),
  }, "\n")
end

--// ================= CHAT SERVER v.5 (terverifikasi • anti-flood • multi-jalur) =================
-- PERBAIKAN dibanding v.4 (penyebab pengumuman tidak muncul):
--  • Status kirim dulu dibandingkan lewat tostring(EnumItem) ("Enum.TextChat
--    MessageStatus.Success") sehingga hasil kirim salah dibaca. Sekarang
--    memakai .Name dan SEMUA status ditampilkan apa adanya di LOG SIARAN.
--  • SendAsync yang ditolak (Floodchecked, TextFilterFailed, privasi akun,
--    dll.) dulu dianggap "terkirim" dan tak pernah dicoba ulang.
--  • Tiap pesan DICEK apakah benar muncul di chat (echo pesan milik host).
--    Pesan yang hilang diam-diam dikirim ulang lewat jalur lain.
--  • Batas kecepatan chat: jeda naik otomatis + kirim ulang. Pesan CP
--    digabung jadi satu dan READY/GO/finish didahulukan.
--  • Pesan > 190 karakter dipecah rapi. Bila semua jalur gagal, pengumuman
--    tetap tampil LOKAL di chat host + jendela LOG SIARAN (v.6 tanpa toast).
local suppressBubbleUntil = 0
local bubbleSudahDitutup = false

V5.chat = {
  antrian = {}, aktif = false, mati = false,
  gap = CONFIG.CHAT_GAP, rute = nil,
  echoOk = false, lastEcho = 0, kalibrasi = 0,
  gagalBeruntun = 0, sukses = 0, laporT = -99, bukaOtomatis = false,
  log = {}, frame = nil, scroll = nil, ringkas = nil,
  tesFrame = nil, tesTeks = nil,
}

-- Daftar jalur kirim yang tersedia di game ini (urutan prioritas)
V5.chat.daftarRute = function()
  local rute = {}
  local legacy = false
  pcall(function()
    if TextChatService and TextChatService.ChatVersion == Enum.ChatVersion.LegacyChatService then
      legacy = true
    end
  end)

  local function tambahLegacy()
    local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
    local say = ev and ev:FindFirstChild("SayMessageRequest")
    if say then
      rute[#rute + 1] = {
        nama = "Legacy:SayMessageRequest",
        fn = function(t) say:FireServer(t, "All") end,
      }
    end
  end
  if legacy then pcall(tambahLegacy) end

  pcall(function()
    local channels = TextChatService and TextChatService:FindFirstChild("TextChannels")
    if not channels then return end
    local sudah = {}
    local function tambah(ch)
      if ch and typeof(ch) == "Instance" and ch:IsA("TextChannel") and not sudah[ch] then
        sudah[ch] = true
        rute[#rute + 1] = {
          nama = "TCS:" .. ch.Name,
          fn = function(t) return ch:SendAsync(t) end,
        }
      end
    end
    tambah(channels:FindFirstChild("RBXGeneral"))
    pcall(function()
      local cib = TextChatService:FindFirstChild("ChatInputBarConfiguration")
      if cib then tambah(cib.TargetTextChannel) end
    end)
    for _, ch in ipairs(channels:GetChildren()) do
      local n = ch.Name
      if ch:IsA("TextChannel")
        and not n:find("^RBXSystem") and not n:find("^RBXWhisper") and not n:find("^RBXTeam")
        and ch:FindFirstChild(localPlayer.Name) then
        tambah(ch)
      end
    end
  end)

  if not legacy then pcall(tambahLegacy) end
  rute[#rute + 1] = { nama = "Players:Chat", fn = function(t) Players:Chat(t) end }
  return rute
end

-- Jalur yang terakhir berhasil didahulukan; jalur yang 'hilang diam-diam' dibelakangkan
V5.chat.urut = function(daftar, hindari)
  local C = V5.chat
  local hasil = {}
  if C.rute then
    for _, r in ipairs(daftar) do
      if r.nama == C.rute then hasil[#hasil + 1] = r end
    end
  end
  for _, r in ipairs(daftar) do
    if r.nama ~= C.rute then hasil[#hasil + 1] = r end
  end
  if hindari then
    local depan, belakang = {}, {}
    for _, r in ipairs(hasil) do
      if r.nama == hindari then belakang[#belakang + 1] = r else depan[#depan + 1] = r end
    end
    for _, r in ipairs(belakang) do depan[#depan + 1] = r end
    hasil = depan
  end
  return hasil
end

-- Jalankan satu jalur dengan batas waktu 6 dtk (SendAsync bisa macet selamanya).
-- Mengembalikan nama status: Success / Floodchecked / TextFilterFailed /
-- InvalidPrivacySettings / ... / OK (tanpa status) / Timeout / Error
V5.chat.jalankan = function(rute, teks)
  local h = { selesai = false }
  task.spawn(function()
    local ok, res = pcall(rute.fn, teks)
    h.ok = ok
    h.res = res
    h.selesai = true
  end)
  local t0 = os.clock()
  while not h.selesai and os.clock() - t0 < 6 do
    task.wait(0.05)
  end
  if not h.selesai then return "Timeout" end
  if not h.ok then return "Error" end
  local st = "OK"
  if h.res ~= nil then
    pcall(function() st = h.res.Status.Name end)
  end
  return st
end

V5.chat.berhasil = function(st)
  return st == "Success" or st == "Sending" or st == "OK" or st == "Unknown"
end

V5.chat.catat = function(teks, rute, st, detil)
  local C = V5.chat
  local e = { teks = teks, rute = rute, st = st, detil = detil, t = os.clock() }
  C.log[#C.log + 1] = e
  while #C.log > 60 do table.remove(C.log, 1) end
  return e
end

-- Pecah pesan panjang (batas Roblox 200 karakter) di batas kata / karakter UTF-8
V5.chat.pecah = function(teks)
  local out = {}
  teks = tostring(teks)
  while #teks > 190 do
    local potong = teks:sub(1, 190):match("^.*()%s")
    if not potong or potong < 40 then
      potong = 190
      while potong > 1 and teks:byte(potong + 1)
        and teks:byte(potong + 1) >= 128 and teks:byte(potong + 1) < 192 do
        potong -= 1
      end
    end
    out[#out + 1] = teks:sub(1, potong)
    teks = teks:sub(potong + 1):gsub("^%s+", "")
  end
  if #teks > 0 then out[#out + 1] = teks end
  return out
end

-- Antrian berprioritas: 1 = mendesak (READY/GO/hitung mundur), 2 = normal, 3 = rendah (CP)
V5.chat.masuk = function(item)
  local q = V5.chat.antrian
  local pos = #q + 1
  for i = 1, #q do
    if q[i].prio > item.prio then pos = i break end
  end
  table.insert(q, pos, item)
end

-- Ambil pesan berikut; pesan 'gabung' yang berurutan dijadikan satu (hemat kuota chat)
V5.chat.ambil = function()
  local C = V5.chat
  local item = table.remove(C.antrian, 1)
  if item.gabung then
    while C.antrian[1] and C.antrian[1].gabung
      and #item.teks + 5 + #C.antrian[1].teks <= 190 do
      item.teks = item.teks .. " • " .. table.remove(C.antrian, 1).teks
    end
  end
  return item
end

-- Tampilkan pesan hanya di chat host (cadangan bila server menolak)
V5.chat.lokal = function(teks)
  pcall(function()
    local channels = TextChatService and TextChatService:FindFirstChild("TextChannels")
    local ch = channels and channels:FindFirstChild("RBXGeneral")
    if ch then
      ch:DisplaySystemMessage("📣 [hanya terlihat kamu] " .. teks)
    end
  end)
end

V5.chat.laporGagal = function(detil)
  local C = V5.chat
  local now = os.clock()
  if now - C.laporT < 20 then return end
  C.laporT = now
  C.lokal("⚠ Pengumuman chat bermasalah (" .. tostring(detil or "?")
    .. ") — lihat LOG SIARAN")
  if not C.bukaOtomatis then
    C.bukaOtomatis = true
    C.tampil(true)
  end
end

-- Echo: pesan milik host diterima kembali oleh chat = BUKTI pesan muncul
V5.chat.echo = function()
  local C = V5.chat
  local now = os.clock()
  if now - C.lastEcho < 0.2 then return end
  C.lastEcho = now
  C.echoOk = true
  for _, e in ipairs(C.log) do
    if e.st == "tunggu" and now - e.t < 20 then
      e.st = "ok"
      C.gagalBeruntun = 0
      C.render()
      return
    end
  end
end

V5.chat.pasangEcho = function()
  local function dariPesan(msg)
    local uid = nil
    pcall(function()
      if msg.TextSource then uid = msg.TextSource.UserId end
    end)
    if uid == localPlayer.UserId then V5.chat.echo() end
  end
  pcall(function()
    if TextChatService then
      track(TextChatService.MessageReceived:Connect(dariPesan))
    end
  end)
  pcall(function()
    track(localPlayer.Chatted:Connect(function() V5.chat.echo() end))
  end)
end

-- Dipanggil 4,5 dtk setelah kirim: belum ada echo?
V5.chat.cekEcho = function(e, item)
  local C = V5.chat
  if C.mati or e.st ~= "tunggu" then return end
  local kirimUlang = false
  if C.echoOk then
    e.st = "hilang"                 -- jalur terbukti berfungsi, tapi pesan ini tak muncul
    e.detil = "tidak muncul di chat"
    C.gagalBeruntun += 1
    kirimUlang = (item.coba or 0) < 2
  else
    e.st = "belum"                  -- konfirmasi belum pernah terlihat sama sekali
    e.detil = "belum ada konfirmasi (mungkin chat ini tak menampilkan pesanmu)"
    if C.kalibrasi < 2 then
      C.kalibrasi += 1
      kirimUlang = true
    end
  end
  if kirimUlang then
    e.detil = (e.detil or "") .. " → kirim ulang via jalur lain"
    C.masuk({
      teks = item.teks, prio = 1, gabung = false,
      coba = (item.coba or 0) + 1, hindari = e.rute,
    })
    C.mulai()
  end
  if C.gagalBeruntun >= 2 then
    C.laporGagal("pesan tidak muncul di chat server")
  elseif not C.echoOk and C.kalibrasi >= 2 then
    C.laporGagal("belum ada konfirmasi pesan")
  end
  C.render()
end

-- Kirim satu item lewat jalur-jalur yang ada. e = entri log (sudah 'tunggu'
-- SEBELUM kirim, karena echo bisa tiba sebelum SendAsync selesai).
V5.chat.kirimDenganRute = function(item, e)
  local C = V5.chat
  local daftar = C.urut(C.daftarRute(), item.hindari)
  if #daftar == 0 then return "tolak", "tidak ada jalur chat yang tersedia" end
  local detilAkhir = "?"
  for _, rute in ipairs(daftar) do
    e.rute = rute.nama
    local st = C.jalankan(rute, item.teks)
    if C.berhasil(st) then
      if st ~= "Success" and st ~= "OK" and st ~= "Sending" then e.detil = st end
      return "ok", st
    end
    if st == "Floodchecked" then
      return "flood", st
    end
    if st == "TextFilterFailed" then
      local bersih = item.teks:gsub("[\128-\255]", "")
      bersih = bersih:gsub("^%s+", "")
      if bersih ~= "" and bersih ~= item.teks then
        local st2 = C.jalankan(rute, bersih)
        if C.berhasil(st2) then
          e.teks = bersih
          e.detil = "difilter → dikirim tanpa emoji"
          return "ok", st2
        end
        st = st2
      end
    end
    detilAkhir = st
  end
  return "tolak", detilAkhir
end

V5.chat.kirimItem = function()
  local C = V5.chat
  local item = C.ambil()
  local e = C.catat(item.teks, "-", "tunggu")
  C.render()
  local hasil, detil = C.kirimDenganRute(item, e)
  if hasil == "ok" then
    C.rute = e.rute
    C.sukses += 1
    if C.sukses >= 8 and C.gap > CONFIG.CHAT_GAP then
      C.gap = math.max(CONFIG.CHAT_GAP, C.gap - 0.2)
      C.sukses = 0
    end
    task.delay(4.5, function() C.cekEcho(e, item) end)
  elseif hasil == "flood" then
    C.gap = math.min(C.gap * 1.4, 4)
    C.sukses = 0
    item.coba = (item.coba or 0) + 1
    e.st = "tolak"
    e.detil = string.format("Floodchecked (terlalu cepat) — jeda jadi %.1fs, kirim ulang", C.gap)
    if item.coba <= 5 then
      table.insert(C.antrian, 1, item)
    else
      e.detil = "Floodchecked berulang — dibuang"
      C.lokal(item.teks)
    end
    task.wait(3)
  else
    e.st = "tolak"
    e.detil = tostring(detil)
    C.gagalBeruntun += 1
    C.lokal(item.teks)
    C.laporGagal(detil)
  end
  C.render()
end

V5.chat.worker = function()
  local C = V5.chat
  while #C.antrian > 0 and not C.mati do
    local ok, err = pcall(C.kirimItem)
    if not ok then warn("[BalapV5] chat error: " .. tostring(err)) end
    task.wait(C.gap)
  end
  C.aktif = false
end

V5.chat.mulai = function()
  local C = V5.chat
  if C.aktif or C.mati then return end
  C.aktif = true
  task.spawn(C.worker)
end

-- ===== Jendela LOG SIARAN =====
V5.chat.bangunJendela = function()
  local C = V5.chat
  if C.frame and C.frame.Parent then return end
  local f, tutup = buatJendelaPopup(
    "SiaranChat", "📣 LOG SIARAN CHAT",
    UDim2.new(0, 12, 0.5, -60), UDim2.fromOffset(340, 270), 260, 150)
  C.frame = f
  track(tutup.MouseButton1Click:Connect(function() f.Visible = false end))
  C.ringkas = buat("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 8, 0, 28),
    Size = UDim2.new(1, -16, 0, 28),
    Font = Enum.Font.GothamMedium,
    Text = "",
    TextColor3 = Warna.Redup,
    TextSize = 11,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    ZIndex = 202,
  }, f)
  C.scroll = buat("ScrollingFrame", {
    Position = UDim2.new(0, 8, 0, 58),
    Size = UDim2.new(1, -16, 1, -68),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Warna.Emas,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ZIndex = 202,
  }, f)
  buat("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 3),
  }, C.scroll)
end

V5.chat.tampil = function(v)
  local C = V5.chat
  C.bangunJendela()
  C.frame.Visible = v
  if v then C.render() end
end

V5.chat.render = function()
  local C = V5.chat
  if not (C.frame and C.frame.Visible and C.scroll and C.scroll.Parent) then return end
  for _, c in ipairs(C.scroll:GetChildren()) do
    if c:IsA("TextLabel") then c:Destroy() end
  end
  C.ringkas.Text = string.format(
    "Jalur: %s • Konfirmasi chat: %s • Antrian: %d • Jeda: %.1fs\n✓ muncul • ⏳ menunggu • ❔ belum terlihat • ✗ hilang • ⚠ ditolak",
    C.rute or "—", C.echoOk and "AKTIF" or "belum teruji", #C.antrian, C.gap)
  local ikon = { tunggu = "⏳", ok = "✓", belum = "❔", hilang = "✗", tolak = "⚠" }
  local warna = {
    tunggu = Warna.Redup, ok = Warna.HijauMuda, belum = Warna.Oranye,
    hilang = Warna.Merah, tolak = Warna.Merah,
  }
  local ket = {
    tunggu = "menunggu konfirmasi…", ok = "muncul di chat server",
    belum = "terkirim, belum terlihat di chat", hilang = "tidak muncul",
    tolak = "ditolak",
  }
  local n = #C.log
  for i = n, math.max(1, n - 39), -1 do
    local e = C.log[i]
    local row = buat("TextLabel", {
      Size = UDim2.new(1, -4, 0, 0),
      AutomaticSize = Enum.AutomaticSize.Y,
      BackgroundColor3 = Warna.Item,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamMedium,
      Text = string.format("%s %s\n    via %s • %s%s",
        ikon[e.st] or "?", e.teks, e.rute or "-", ket[e.st] or e.st,
        e.detil and (" — " .. e.detil) or ""),
      TextColor3 = warna[e.st] or Warna.Teks,
      TextSize = 11,
      TextWrapped = true,
      TextXAlignment = Enum.TextXAlignment.Left,
      TextYAlignment = Enum.TextYAlignment.Top,
      LayoutOrder = n - i,
      ZIndex = 203,
    }, C.scroll)
    buat("UICorner", { CornerRadius = UDim.new(0, 5) }, row)
    buat("UIPadding", {
      PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 4),
      PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3),
    }, row)
  end
end

-- Antarmuka kirim: teks, opsi { prio = 1..3, gabung = bool }
kirimChat = function(teks, opsi)
  opsi = opsi or {}
  local C = V5.chat
  if C.mati then return end
  suppressBubbleUntil = os.clock() + C.gap + 2.0
  for _, bagian in ipairs(C.pecah(teks)) do
    C.masuk({
      teks = bagian, prio = opsi.prio or 2,
      gabung = opsi.gabung and true or false, coba = 0,
    })
  end
  C.mulai()
  C.render()
end

-- ================= TES CHAT (diagnostik terverifikasi) =================
-- Menguji tiap jalur satu per satu dan MENUNGGU pesannya benar-benar muncul
-- di chat (echo). Jalur pertama yang terbukti jadi jalur utama pengumuman.
tesChatDiagnostik = function()
  task.spawn(function()
    local C = V5.chat
    C.tampil(true)
    local laporan = {}
    local versi = "?"
    pcall(function() versi = TextChatService.ChatVersion.Name end)
    laporan[#laporan + 1] = "Versi chat game: " .. versi
    local nama = {}
    pcall(function()
      local channels = TextChatService:FindFirstChild("TextChannels")
      if channels then
        for _, ch in ipairs(channels:GetChildren()) do
          if ch:IsA("TextChannel") then nama[#nama + 1] = ch.Name end
        end
      end
    end)
    laporan[#laporan + 1] = "Channel: " .. (#nama > 0 and table.concat(nama, ", ") or "tidak ada")
    C.lokal("TES 0 — tampilan lokal (kalau ini muncul, jendela chat-mu normal)")

    local daftar = C.urut(C.daftarRute(), nil)
    laporan[#laporan + 1] = "Jalur tersedia: " .. #daftar
    local terbukti = nil
    for _, rute in ipairs(daftar) do
      local e = C.catat("✅ TES CHAT — jalur " .. rute.nama, rute.nama, "tunggu")
      C.render()
      local st = C.jalankan(rute, "✅ TES CHAT — jalur " .. rute.nama)
      if not C.berhasil(st) then
        e.st = "tolak"
        e.detil = st
        laporan[#laporan + 1] = rute.nama .. " → DITOLAK (" .. st .. ")"
      else
        local t0 = os.clock()
        while e.st == "tunggu" and os.clock() - t0 < 4.5 do task.wait(0.1) end
        if e.st == "ok" then
          laporan[#laporan + 1] = rute.nama .. " → MUNCUL di chat ✓"
          C.rute = rute.nama
          terbukti = rute.nama
        else
          e.st = "belum"
          laporan[#laporan + 1] = rute.nama .. " → terkirim (status " .. st .. ") tapi TIDAK terlihat"
        end
      end
      C.render()
      if terbukti then break end
      task.wait(1.6)
    end

    if terbukti then
      laporan[#laporan + 1] = "KESIMPULAN: jalur " .. terbukti .. " dipakai untuk semua pengumuman."
    else
      laporan[#laporan + 1] = "KESIMPULAN: tidak ada jalur yang terbukti. Kemungkinan:"
      laporan[#laporan + 1] = "• chat dimatikan game / akun (pengaturan privasi)"
      laporan[#laporan + 1] = "• game memblokir pesan dari script"
      laporan[#laporan + 1] = "• chat custom yang tak memantulkan pesanmu"
      laporan[#laporan + 1] = "Coba ketik manual di chat; kalau itu pun tak muncul, chat game ini mati."
      laporan[#laporan + 1] = "Pengumuman tetap tampil LOKAL di chat-mu + LOG SIARAN."
    end
    local teksLaporan = table.concat(laporan, "\n")
    warn("[BalapV5] TES CHAT →\n" .. teksLaporan)

    if not (C.tesFrame and C.tesFrame.Parent) then
      local f, tutup = buatJendelaPopup(
        "TesChatReport", "🔍 HASIL TES CHAT",
        UDim2.new(1, -370, 0, 60), UDim2.fromOffset(350, 300), 260, 140)
      C.tesFrame = f
      track(tutup.MouseButton1Click:Connect(function() f.Visible = false end))
      C.tesTeks = buat("TextLabel", {
        Position = UDim2.new(0, 10, 0, 32),
        Size = UDim2.new(1, -20, 1, -42),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "",
        TextColor3 = Warna.Putih,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 202,
      }, f)
    end
    C.tesTeks.Text = teksLaporan
    C.tesFrame.Visible = true
    C.lokal(terbukti and ("✅ Chat OK lewat " .. terbukti
      .. " — dipakai untuk semua pengumuman")
      or "⚠ Chat TIDAK terbukti — cek jendela HASIL TES CHAT & LOG SIARAN")
  end)
end

V5.chat.pasangEcho()

-- Cegah bubble chat muncul di atas kepala host saat pengumuman terkirim
track(RunService.Heartbeat:Connect(function()
  local char = localPlayer.Character
  local hum = char and char:FindFirstChildOfClass("Humanoid")
  if not hum then
    bubbleSudahDitutup = false
    return
  end
  local inginTutup = os.clock() < suppressBubbleUntil
  if inginTutup ~= bubbleSudahDitutup then
    bubbleSudahDitutup = inginTutup
    pcall(function()
      hum.DisplayDistanceType = inginTutup
        and Enum.HumanoidDisplayDistanceType.None
        or Enum.HumanoidDisplayDistanceType.Viewer
    end)
  end
end))

pcall(function()
  if TextChatService then
    TextChatService.OnBubbleAdded = function(message, targetTextbox)
      local uid = -1
      pcall(function()
        if message and message.TextSource then
          uid = message.TextSource.UserId
        end
      end)
      if os.clock() < suppressBubbleUntil and uid == localPlayer.UserId then
        local props = Instance.new("TextChatMessageProperties")
        props.Text = ""
        return props
      end
      return nil
    end
  end
end)

--// ================= LOGIKA SESI BALAPAN =================
-- (dapatRacers forward-declared di p1: dipakai juga tombol UI di p3)
dapatRacers = function()
  local out = {}
  for _, p in ipairs(Players:GetPlayers()) do
    if p ~= localPlayer and roles[p.UserId] == "PESERTA" then
      out[#out + 1] = { uid = p.UserId, name = p.Name, disp = p.DisplayName, host = false }
    end
  end
  -- Host bisa ikut balapan sebagai peserta juga (toggle di Tab PESERTA)
  if hostIkutPeserta then
    out[#out + 1] = {
      uid = localPlayer.UserId, name = localPlayer.Name,
      disp = localPlayer.DisplayName, host = true,
    }
  end
  table.sort(out, function(a, b)
    return a.disp:lower() < b.disp:lower()
  end)
  return out
end

-- Kirim daftar peserta ke chat server (dipecah per 6 nama agar tak kepanjangan)
kirimDaftarPeserta = function(racers)
  if type(racers) ~= "table" or #racers == 0 then return end
  kirimChat("📋 DAFTAR PESERTA BALAPAN — total " .. #racers .. " orang:")
  local nama = {}
  for _, r in ipairs(racers) do
    nama[#nama + 1] = r.disp .. (r.host and " (host)" or "")
  end
  local perChunk = 6
  local total = math.ceil(#nama / perChunk)
  local idx = 0
  for i = 1, #nama, perChunk do
    idx += 1
    kirimChat(string.format("📋 (%d/%d): %s", idx, total,
      table.concat(nama, ", ", i, math.min(i + perChunk - 1, #nama))))
  end
end

local function jumlahFinish()
  local n = 0
  for _ in pairs(race and race.selesai or {}) do n += 1 end
  return n
end

-- Progres satu pembalap: CP terakhir + fraksi jarak lurus ke target berikutnya
local function infoProgres(r)
  if not race then return nil end
  local p = Players:GetPlayerByUserId(r.uid)
  local hrp = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if not hrp then return nil end
  local passed = race.cpCount[r.uid] or 0
  local lapNow = race.lap[r.uid] or 1
  -- lap > 1: segmen pertama dimulai dari garis finish, bukan dari start
  local asalAwal = (lapNow > 1) and race.finishPos or race.startPos
  local cps = race.cps
  local target, segAsal
  if passed >= #cps then
    target = race.finishPos
    if passed > 0 then
      segAsal = cps[#cps].pos
    else
      segAsal = asalAwal
    end
  else
    target = cps[passed + 1].pos
    if passed == 0 then
      segAsal = asalAwal
    else
      segAsal = cps[passed].pos
    end
  end
  local dx1 = hrp.Position.X - target.X
  local dz1 = hrp.Position.Z - target.Z
  local dist = math.sqrt(dx1 * dx1 + dz1 * dz1)
  local dx2 = segAsal.X - target.X
  local dz2 = segAsal.Z - target.Z
  local seg = math.sqrt(dx2 * dx2 + dz2 * dz2)
  local frac = 1
  if seg > 1 then
    frac = math.clamp(1 - dist / seg, 0, 1)
  end
  return {
    cp = passed,
    total = #cps,
    dist = dist,
    lap = lapNow,
    progres = (lapNow - 1) * (#cps + 1) + passed + frac,
  }
end

-- Hasil akhir lengkap dikirim ke chat server (3 baris per pesan)
local function kirimHasilChat()
  if not race then return end
  local baris = {}
  for i, rec in ipairs(results) do
    baris[#baris + 1] = string.format("#%d %s (%s)", i, rec.disp, formatWaktu(rec.time))
  end
  for _, r in ipairs(race.racers) do
    if dnfSet[r.uid] and not race.selesai[r.uid] then
      baris[#baris + 1] = (V5.dq[r.uid] and "DQ " or "DNF ") .. r.disp
    end
  end
  if #baris == 0 then return end
  kirimChat("🏆 BALAPAN SELESAI — HASIL AKHIR:")
  local perChunk = 3
  local total = math.ceil(#baris / perChunk)
  local idx = 0
  for i = 1, #baris, perChunk do
    idx += 1
    kirimChat(string.format("🏆 (%d/%d): %s", idx, total,
      table.concat(baris, " • ", i, math.min(i + perChunk - 1, #baris))))
  end
end

V5.kirimHasil = kirimHasilChat

local function akhiriBalapan(pesanChat)
  if not race then return end
  race.waktuAkhir = os.clock()
  state = "FINISHED"
  refreshUI()
  renderLeaderboard()
  renderHasil()
  V5.catatRekor()   -- Top 10 + lap terbaik per lintasan (+ umumkan rekor baru)
  kirimHasilChat()  -- pengumuman hasil ke chat server agar semua orang tahu
  if V5.renderRekor then V5.renderRekor() end
  hasilFrame.Visible = true
  if btnToggleHasil then
    btnToggleHasil.Text = "HASIL AKHIR: TAMPIL"
  end
  if pesanChat then
    notif(pesanChat)   -- v.6: pengumuman "race selesai" lewat chat server
  end
end

local function cekSemuaSelesai()
  if not (race and state == "RACING" and #race.racers > 0) then return end
  local beres = 0
  for _, r in ipairs(race.racers) do
    if race.selesai[r.uid] or V5.dq[r.uid] then beres += 1 end
  end
  if beres >= #race.racers then
    akhiriBalapan("Semua peserta sudah finish / selesai! 🏁")
  end
end

local function selesaikanRacer(r, elapsed)
  if not race or race.selesai[r.uid] then return end
  local rank = jumlahFinish() + 1
  race.selesai[r.uid] = { time = elapsed, rank = rank }
  results[#results + 1] = {
    uid = r.uid, name = r.name, disp = r.disp,
    time = elapsed, rank = rank,
  }
  local infoLap = ""
  if race.laps > 1 and race.bestLap[r.uid] then
    infoLap = " • lap terbaik " .. formatWaktu(race.bestLap[r.uid])
  end
  kirimChat(string.format("🏁 %s FINISH! #%d — %s%s", r.disp, rank, formatWaktu(elapsed), infoLap))
  V5.bunyi("finish")
  renderLeaderboard()
  renderHasil()
  refreshUI()
  cekSemuaSelesai()
end

-- Jarak titik p ke ruas a→b pada bidang XZ (+ selisih tinggi di titik terdekat).
-- Dipakai agar pembalap SANGAT CEPAT tidak 'melompati' lingkaran CP di antara dua frame.
V5.jarakSegmen = function(a, b, p)
  local abx, abz = b.X - a.X, b.Z - a.Z
  local l2 = abx * abx + abz * abz
  local t = 0
  if l2 > 1e-6 then
    t = math.clamp(((p.X - a.X) * abx + (p.Z - a.Z) * abz) / l2, 0, 1)
  end
  local nx, nz = a.X + abx * t, a.Z + abz * t
  local ny = a.Y + (b.Y - a.Y) * t
  local dx, dz = p.X - nx, p.Z - nz
  return math.sqrt(dx * dx + dz * dz), math.abs(p.Y - ny)
end

-- Deteksi lewat CP (berurutan, per lap). v.6: 3 pemain PERTAMA yang mencapai
-- tiap CP SELALU diumumkan ke chat server (#1 / #2 / #3).
local function deteksiCP()
  if not race then return end
  if #race.cps == 0 then return end
  for _, r in ipairs(race.racers) do
    if not race.selesai[r.uid] and not V5.dq[r.uid] then
      local p = Players:GetPlayerByUserId(r.uid)
      local hrp = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
      if hrp then
        local pos = hrp.Position
        local prev = race.cpPrev[r.uid]
        race.cpPrev[r.uid] = pos
        local idx = (race.cpCount[r.uid] or 0) + 1
        if idx <= #race.cps then
          local tp = race.cps[idx].pos
          local jarak, dy
          if prev and (pos - prev).Magnitude < V5.S.lompat then
            jarak, dy = V5.jarakSegmen(prev, pos, tp)
          else
            local dx, dz = pos.X - tp.X, pos.Z - tp.Z
            jarak, dy = math.sqrt(dx * dx + dz * dz), math.abs(pos.Y - tp.Y)
          end
          if jarak <= CONFIG.CP_PASS_RADIUS and dy <= CONFIG.CP_PASS_HEIGHT then
            race.cpCount[r.uid] = idx
            local lapNow = race.lap[r.uid] or 1
            local kunci = lapNow .. ":" .. idx
            local n = (race.first3[kunci] or 0) + 1
            race.first3[kunci] = n
            local namaCP = race.cps[idx].name and race.cps[idx].name ~= ""
              and race.cps[idx].name or ("CP " .. idx)
            local sufiks = (race.laps > 1) and (" (Lap " .. lapNow .. ")") or ""
            local opsiCP = { prio = 3, gabung = true }
            -- v.6: 3 pemain pertama di tiap CP selalu masuk chat server
            if n == 1 then
              kirimChat("🚩 Posisi Terdepan Menuju " .. namaCP .. sufiks
                .. " — #1 " .. r.disp, opsiCP)
            elseif n == 2 then
              kirimChat("🥈 #2 " .. r.disp .. " (" .. namaCP .. sufiks .. ")", opsiCP)
            elseif n == 3 then
              kirimChat("🥉 #3 " .. r.disp .. " (" .. namaCP .. sufiks .. ")", opsiCP)
            end
            renderLeaderboard()
          end
        end
      end
    end
  end
end

-- Deteksi finish: menyeberang bidang gerbang finish (orientasi arah datang).
-- v.5: sah HANYA bila semua CP lap itu sudah dilewati. Multi-lap: menyeberang
-- sebelum lap terakhir = lap selesai (CP direset, lap berikutnya).
local function deteksiFinish(now)
  if not race or race.t0 <= 0 then return end
  for _, r in ipairs(race.racers) do
    if not race.selesai[r.uid] and not V5.dq[r.uid] then
      local p = Players:GetPlayerByUserId(r.uid)
      local hrp = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
      if hrp then
        local rel = race.finishCF:PointToObjectSpace(hrp.Position)
        local prev = prevRelMap[r.uid]

        -- Setelah menyelesaikan lap, "persenjataan" gerbang baru aktif lagi
        -- bila pembalap sudah menjauh (cegah bolak-balik garis = lap palsu).
        if race.armed[r.uid] == false then
          if (hrp.Position - race.finishPos).Magnitude >= 60 then
            race.armed[r.uid] = true
          end
        end

        if prev
          and race.armed[r.uid] ~= false
          and (race.cpCount[r.uid] or 0) >= #race.cps
          and math.abs(rel.X) <= race.halfW + 2
          and rel.Y > -12 and rel.Y < 45
          and (prev * race.side) > 0 and (rel.Z * race.side) <= 0 then
          local elapsed = now - race.t0
          local lapNow = race.lap[r.uid] or 1
          local durasi = elapsed - (race.lapStart[r.uid] or 0)
          race.lapTimes[r.uid] = race.lapTimes[r.uid] or {}
          table.insert(race.lapTimes[r.uid], durasi)
          if not race.bestLap[r.uid] or durasi < race.bestLap[r.uid] then
            race.bestLap[r.uid] = durasi
          end
          if lapNow >= race.laps then
            selesaikanRacer(r, elapsed)
          else
            race.lap[r.uid] = lapNow + 1
            race.lapStart[r.uid] = elapsed
            race.cpCount[r.uid] = 0
            race.armed[r.uid] = false
            if V5.S.lapChat then
              kirimChat(string.format("🔁 %s selesai Lap %d/%d — %s",
                r.disp, lapNow, race.laps, formatWaktu(durasi)))
            end
            V5.bunyi("lap")
            renderLeaderboard()
            refreshUI()
          end
        end
        prevRelMap[r.uid] = rel.Z
      end
    end
  end
end

-- Diskualifikasi (otomatis oleh anti-teleport)
V5.diskualifikasi = function(r, alasan)
  if not race or V5.dq[r.uid] or race.selesai[r.uid] then return end
  V5.dq[r.uid] = true
  dnfSet[r.uid] = true
  kirimChat("🚫 " .. r.disp .. " didiskualifikasi — " .. alasan)
  renderLeaderboard()
  renderHasil()
  refreshUI()
  cekSemuaSelesai()
end

-- Anti-teleport: lompatan posisi mendadak antar-frame. Respawn / ganti
-- karakter / mati tidak dihitung. Ini HEURISTIK (lag berat bisa memicunya),
-- karena itu default-nya hanya memberi peringatan ke host (Auto-DQ mati).
V5.cekTeleport = function(now)
  if not race then return end
  for _, r in ipairs(race.racers) do
    if not race.selesai[r.uid] and not V5.dq[r.uid] then
      local p = Players:GetPlayerByUserId(r.uid)
      local char = p and p.Character
      local hrp = char and char:FindFirstChild("HumanoidRootPart")
      local hum = char and char:FindFirstChildOfClass("Humanoid")
      if hrp and hum then
        local pos = hrp.Position
        local last = V5.lastPos[r.uid]
        if last and last.char == char and hum.Health > 0 and (now - last.t) < 0.5 then
          local jarak = (pos - last.pos).Magnitude
          if jarak >= V5.S.lompat then
            race.curiga[r.uid] = (race.curiga[r.uid] or 0) + 1
            if V5.S.autoDQ then
              V5.diskualifikasi(r, "indikasi teleport (" .. math.floor(jarak) .. " stud)")
            elseif now - (race.curigaT[r.uid] or -99) > 5 then
              race.curigaT[r.uid] = now
              notif("⚠ " .. r.disp .. " melompat " .. math.floor(jarak)
                .. " stud — curiga teleport", Warna.Oranye)
            end
          end
        end
        V5.lastPos[r.uid] = { pos = pos, t = now, char = char }
      end
    end
  end
end

-- Batas waktu balapan: sisa peserta DNF
V5.cekBatasWaktu = function(now)
  if not (race and state == "RACING" and race.maxRace and race.maxRace > 0 and race.t0 > 0) then
    return
  end
  if now - race.t0 < race.maxRace then return end
  for _, r in ipairs(race.racers) do
    if not race.selesai[r.uid] then dnfSet[r.uid] = true end
  end
  kirimChat("⏱ Batas waktu balapan habis — sisa peserta dinyatakan DNF")
  akhiriBalapan("Batas waktu habis — sisa peserta DNF")
end

-- Catat rekor: Top 10 (waktu terbaik per pemain) + lap terbaik lintasan
V5.catatRekor = function()
  if not race or race.rekorDicatat then return end
  race.rekorDicatat = true
  if #results == 0 then return end
  local key = V5.kunciDari(race.startPos, race.cps, race.finishPos, race.laps)
  if not key then return end
  local rk = V5.rekor[key]
  if not rk then
    rk = { top = {} }
    V5.rekor[key] = rk
  end
  local lamaTerbaik = rk.top[1] and rk.top[1].time or nil
  local tgl = os.date("%d/%m/%y")
  for _, rec in ipairs(results) do
    local ada = nil
    for i, e in ipairs(rk.top) do
      if e.name == rec.name then ada = i break end
    end
    local entri = { name = rec.name, disp = rec.disp, time = rec.time, tgl = tgl }
    if ada then
      if rec.time < rk.top[ada].time then rk.top[ada] = entri end
    else
      rk.top[#rk.top + 1] = entri
    end
  end
  table.sort(rk.top, function(a, b) return a.time < b.time end)
  while #rk.top > 10 do table.remove(rk.top) end

  local lapBaru = nil
  if race.laps > 1 then
    for _, r in ipairs(race.racers) do
      local bl = race.bestLap[r.uid]
      if bl and (not rk.lap or bl < rk.lap.time) then
        rk.lap = { name = r.name, disp = r.disp, time = bl, tgl = tgl }
        lapBaru = rk.lap
      end
    end
  end
  simpanTitik()

  local juara = rk.top[1]
  if juara and lamaTerbaik == nil then
    kirimChat(string.format("📌 REKOR PERTAMA lintasan ini: %s — %s",
      juara.disp, formatWaktu(juara.time)))
  elseif juara and juara.time < lamaTerbaik then
    kirimChat(string.format("🔥 REKOR BARU! %s — %s (rekor lama %s)",
      juara.disp, formatWaktu(juara.time), formatWaktu(lamaTerbaik)))
  end
  if lapBaru then
    kirimChat(string.format("⚡ REKOR LAP BARU! %s — %s",
      lapBaru.disp, formatWaktu(lapBaru.time)))
  end
end

-- Bunyi sederhana (aset bawaan client Roblox; diam bila tak tersedia)
V5.bunyi = function(jenis)
  if not V5.S.suara then return end
  pcall(function()
    local s = Instance.new("Sound")
    s.SoundId = "rbxasset://sounds/electronicpingshort.wav"
    s.Volume = 0.6
    s.PlaybackSpeed = (jenis == "go" and 1.7) or (jenis == "finish" and 1.35)
      or (jenis == "lap" and 1.15) or 1
    s.Parent = game:GetService("SoundService")
    s:Play()
    task.delay(3, function() s:Destroy() end)
  end)
end

aksiMulai = function()
  if state ~= "IDLE" then
    notif("Sesi masih berjalan — tekan RESET SESI dulu", Warna.Merah)
    return
  end
  if not (titik.start and titik.finish) then
    notif("Pasang titik START dan FINISH dulu (Tab TITIK)", Warna.Merah)
    return
  end
  local racers = dapatRacers()
  if #racers == 0 then
    notif("Belum ada PESERTA — atur role di Tab PESERTA dulu", Warna.Merah)
    return
  end

  local cpsCopy = {}
  for i, cp in ipairs(titik.cps) do
    cpsCopy[i] = { pos = cp.pos, name = cp.name }
  end
  local finishCF = CFrame.new(titik.finish.pos) * CFrame.Angles(0, hitungYawFinish(), 0)
  local asal = (#cpsCopy > 0) and cpsCopy[#cpsCopy].pos or titik.start.pos
  local relAsal = finishCF:PointToObjectSpace(asal)

  race = {
    racers = racers,
    cps = cpsCopy,
    startPos = titik.start.pos,
    finishPos = titik.finish.pos,
    finishCF = finishCF,
    halfW = CONFIG.FINISH_HALF_WIDTH,
    side = (relAsal.Z >= 0) and 1 or -1,
    t0 = 0,
    cpCount = {},
    first3 = {},
    selesai = {},
    waktuAkhir = nil,
    skipPrep = false,
    -- v.5
    laps = V5.S.laps,
    maxRace = V5.S.maxRace,
    lap = {}, lapStart = {}, lapTimes = {}, bestLap = {}, armed = {},
    curiga = {}, curigaT = {}, cpPrev = {},
    rekorDicatat = false,
  }

  table.clear(results)
  table.clear(dnfSet)
  table.clear(prevRelMap)
  table.clear(V5.dq)
  table.clear(V5.lastPos)
  state = "COUNTDOWN"
  refreshUI()
  renderLeaderboard()
  renderHasil()
  notif("Balapan disiapkan — daftar peserta dikirim ke chat (penunggu "
    .. V5.S.prep .. " detik, bisa dilewati)", Warna.Emas)

  local sesi = race
  task.spawn(function()
    -- 1) Daftar peserta langsung dikirim ke chat (jauh di bawah 60 detik)
    kirimDaftarPeserta(sesi.racers)
    kirimChat("⏱ Persiapan " .. V5.S.prep
      .. " detik — segera menuju garis start!")
    if sesi.laps > 1 then
      kirimChat("🔁 Lintasan " .. sesi.laps .. " LAP — lewati semua CP lalu garis finish di tiap lap!")
    end
    countdownBox.Visible = true
    countdownBox.TextColor3 = Warna.Emas

    -- 2) Penunggu 60 detik (bisa dilewati: klik MULAI BALAPAN sekali lagi)
    local sisa = V5.S.prep
    while sisa > 0 do
      if race ~= sesi then countdownBox.Visible = false return end
      if sesi.skipPrep then break end
      countdownBox.Text = tostring(sisa)
      if sisa == 30 then
        kirimChat("⏱ 30 detik lagi — siapkan posisi!", { prio = 1 })
      elseif sisa == 10 then
        kirimChat("⏱ 10 detik lagi — ke garis start!", { prio = 1 })
      end
      task.wait(1)
      sisa -= 1
    end
    if race ~= sesi then countdownBox.Visible = false return end

    -- 3) Hitung mundur akhir: READY → 3, 2, 1 → GO
    kirimChat("READY", { prio = 1 })
    for t = V5.S.countdown, 1, -1 do
      if race ~= sesi then countdownBox.Visible = false return end
      countdownBox.Text = tostring(t)
      V5.bunyi("tick")
      task.wait(1)
    end
    if race ~= sesi then countdownBox.Visible = false return end

    -- GO: chat "1, 2, 3 Lesgooo" + buka dinding tabung + timer jalan
    kirimChat("🚦 MULAI — 1, 2, 3 Lesgooo!", { prio = 1 })
    bukaDindingStart()
    sesi.t0 = os.clock()
    table.clear(prevRelMap)
    table.clear(V5.lastPos)
    state = "RACING"
    countdownBox.Text = "GO!"
    V5.bunyi("go")
    countdownBox.TextColor3 = Warna.Hijau
    refreshUI()
    renderLeaderboard()
    task.delay(1.2, function()
      if race == sesi then
        countdownBox.Visible = false
      end
    end)
  end)
end

aksiSelesai = function()
  if state ~= "RACING" or not race then
    notif("Tidak ada balapan yang sedang berjalan", Warna.Merah)
    return
  end
  -- Sisa peserta yang belum finish ditandai DNF
  for _, r in ipairs(race.racers) do
    if not race.selesai[r.uid] then
      dnfSet[r.uid] = true
    end
  end
  akhiriBalapan("Balapan diakhiri manual — sisa peserta ditandai DNF")
end

aksiReset = function()
  race = nil
  state = "IDLE"
  table.clear(results)
  table.clear(dnfSet)
  table.clear(prevRelMap)
  table.clear(V5.dq)
  table.clear(V5.lastPos)
  table.clear(V5.chat.antrian)
  countdownBox.Visible = false
  startDindingTerbuka = false
  rebuildSemua()  -- dinding tabung Start kembali tertutup
  refreshUI()
  renderLeaderboard()
  renderHasil()
  notif("Sesi direset — koordinat titik lintasan tetap tersimpan", Warna.Biru)
end

local hapusSiap = false
aksiHapusScript = function()
  -- Konfirmasi 2x klik agar tidak terhapus tanpa sengaja
  if not hapusSiap then
    hapusSiap = true
    btnHapus.Text = "YAKIN? KLIK SEKALI LAGI"
    task.delay(3, function()
      if hapusSiap and btnHapus and btnHapus.Parent then
        hapusSiap = false
        btnHapus.Text = "HAPUS SCRIPT (UNLOAD)"
      end
    end)
    return
  end
  hapusSiap = false
  pcall(function()
    if env.__FiturBalapCleanup then
      env.__FiturBalapCleanup()
      env.__FiturBalapCleanup = nil
    end
  end)
end

--// ================= RENDER: LIVE LEADERBOARD =================
local lbUpdateAkhir = 0

renderLeaderboard = function()
  for _, c in ipairs(lbScroll:GetChildren()) do
    if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end
  end

  local function barisTeks(teks, warna, order)
    local row = buat("TextLabel", {
      Size = UDim2.new(1, 0, 0, 22),
      BackgroundColor3 = Warna.Item,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamSemibold,
      Text = teks,
      TextColor3 = warna or Warna.Teks,
      TextSize = 12,
      TextTruncate = Enum.TextTruncate.AtEnd,
      TextXAlignment = Enum.TextXAlignment.Left,
      LayoutOrder = order,
      ZIndex = 203,
    }, lbScroll)
    buat("UICorner", { CornerRadius = UDim.new(0, 5) }, row)
    buat("UIPadding", { PaddingLeft = UDim.new(0, 7) }, row)
  end

  if not race or state == "IDLE" or #race.racers == 0 then
    if state == "IDLE" then
      barisTeks("Menunggu balapan dimulai…", Warna.Redup, 1)
      barisTeks("PESERTA: " .. jumlahRole() .. " • tekan MULAI BALAPAN", Warna.Redup, 2)
    else
      barisTeks("Belum ada PESERTA di sesi ini", Warna.Redup, 1)
    end
    return
  end

  local baris = {}
  for _, r in ipairs(race.racers) do
    local s = race.selesai[r.uid]
    if s then
      baris[#baris + 1] = { uid = r.uid, disp = r.disp, finis = true, waktu = s.time, rank = s.rank }
    else
      local inf = infoProgres(r)
      baris[#baris + 1] = {
        uid = r.uid,
        disp = r.disp,
        finis = false,
        dq = V5.dq[r.uid],
        lap = inf and inf.lap or 1,
        t = inf and inf.progres or -1,
        d = inf and inf.dist or 1e9,
        cp = inf and inf.cp or 0,
        total = inf and inf.total or 0,
      }
    end
  end
  table.sort(baris, function(a, b)
    if a.finis and b.finis then return a.waktu < b.waktu end
    if a.finis then return true end
    if b.finis then return false end
    if (a.dq and true or false) ~= (b.dq and true or false) then return not a.dq end
    if a.t ~= b.t then return a.t > b.t end
    return a.d < b.d
  end)

  for i, b in ipairs(baris) do
    local warna = Warna.Teks
    if i == 1 then warna = Warna.Emas end
    if i == 2 then warna = Warna.BiruMuda end
    if i == 3 then warna = Warna.Oranye end
    local info
    local lapTxt = (race.laps > 1 and not b.finis)
      and string.format("L%d/%d • ", b.lap or 1, race.laps) or ""
    if b.finis then
      info = "🏁 FINISH — " .. formatWaktu(b.waktu)
    elseif b.dq then
      info = "🚫 DQ"
      warna = Warna.Merah
    elseif state == "FINISHED" then
      info = "DNF"
    elseif b.total > 0 then
      info = lapTxt .. string.format("CP %d/%d • %.0fm ke target", b.cp, b.total, b.d)
    else
      info = lapTxt .. string.format("%.0fm ke FINISH", b.d)
    end
    local curiga = (race.curiga[b.uid] and not b.dq) and " ⚠" or ""
    barisTeks(string.format("%s %d. %s%s — %s",
      (i == 1 and "🥇") or (i == 2 and "🥈") or (i == 3 and "🥉") or "·",
      i, b.disp, curiga, info), warna, i)
  end
end

--// ================= RENDER: HASIL AKHIR =================
renderHasil = function()
  -- Podium 3 besar
  for rank = 1, 3 do
    local cells = hasilPodiumCells[rank]
    local rec = results[rank]
    if rec then
      cells.nama.Text = medali[rank] .. "  " .. rec.disp
      cells.waktu.Text = formatWaktu(rec.time)
    else
      cells.nama.Text = medali[rank] .. "  —"
      cells.waktu.Text = "-"
    end
  end

  for _, c in ipairs(hasilScroll:GetChildren()) do
    if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end
  end

  if #results == 0 and next(dnfSet) == nil then
    local row = buat("TextLabel", {
      Size = UDim2.new(1, 0, 0, 22),
      BackgroundTransparency = 1,
      Font = Enum.Font.GothamMedium,
      Text = "Belum ada hasil — mulai balapan dulu.",
      TextColor3 = Warna.Redup,
      TextSize = 12,
      TextXAlignment = Enum.TextXAlignment.Left,
      LayoutOrder = 1,
      ZIndex = 203,
    }, hasilScroll)
    row.Name = "Kosong"
    return
  end

  local order = 0
  local waktuPertama = results[1] and results[1].time or nil
  for i, rec in ipairs(results) do
    order += 1
    local diff = ""
    if i > 1 and waktuPertama then
      diff = string.format(" (+%.2f)", rec.time - waktuPertama)
    end
    local row = buat("TextLabel", {
      Size = UDim2.new(1, 0, 0, 22),
      BackgroundColor3 = Warna.Item,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamSemibold,
      Text = string.format("%d. %s — %s%s%s", i, rec.disp, formatWaktu(rec.time), diff,
        (race and race.laps > 1 and race.bestLap[rec.uid])
          and ("  ⚡" .. formatWaktu(race.bestLap[rec.uid])) or ""),
      TextColor3 = Warna.Teks,
      TextSize = 12,
      TextTruncate = Enum.TextTruncate.AtEnd,
      TextXAlignment = Enum.TextXAlignment.Left,
      LayoutOrder = order,
      ZIndex = 203,
    }, hasilScroll)
    buat("UICorner", { CornerRadius = UDim.new(0, 5) }, row)
    buat("UIPadding", { PaddingLeft = UDim.new(0, 7) }, row)
  end
  -- DNF
  for _, r in ipairs(race and race.racers or {}) do
    if dnfSet[r.uid] and not race.selesai[r.uid] then
      order += 1
      local row = buat("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundColor3 = Warna.Item,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium,
        Text = (V5.dq[r.uid] and "DQ — " or "DNF — ") .. r.disp,
        TextColor3 = Warna.Redup,
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = order,
        ZIndex = 203,
      }, hasilScroll)
      buat("UICorner", { CornerRadius = UDim.new(0, 5) }, row)
      buat("UIPadding", { PaddingLeft = UDim.new(0, 7) }, row)
    end
  end
end

--// ================= TOGGLE POP-UP (TAB BALAPAN) =================
local function setLbVisible(v)
  lbFrame.Visible = v
  btnToggleLB.Text = v and "LIVE LEADERBOARD: TAMPIL" or "LIVE LEADERBOARD: SEMBUNYI"
end
local function setHasilVisible(v)
  hasilFrame.Visible = v
  btnToggleHasil.Text = v and "HASIL AKHIR: TAMPIL" or "HASIL AKHIR: SEMBUNYI"
end
local function setFpsVisible(v)
  fpsFrame.Visible = v
  btnToggleFPS.Text = v and "FPS MONITOR: TAMPIL" or "FPS MONITOR: SEMBUNYI"
end

track(btnToggleLB.MouseButton1Click:Connect(function()
  setLbVisible(not lbFrame.Visible)
end))
track(btnToggleHasil.MouseButton1Click:Connect(function()
  setHasilVisible(not hasilFrame.Visible)
end))
track(btnToggleFPS.MouseButton1Click:Connect(function()
  setFpsVisible(not fpsFrame.Visible)
end))
track(lbTutup.MouseButton1Click:Connect(function()
  setLbVisible(false)
end))
track(hasilTutup.MouseButton1Click:Connect(function()
  setHasilVisible(false)
end))
track(fpsTutup.MouseButton1Click:Connect(function()
  setFpsVisible(false)
end))

-- Toggle visibilitas titik (Tab TITIK)
track(btnVisibilitas.MouseButton1Click:Connect(function()
  setTitikTampil(not titikTampil)
  btnVisibilitas.Text = titikTampil and "TITIK DI MAP: TAMPIL" or "TITIK DI MAP: SEMBUNYI"
  notif(titikTampil and "Titik ditampilkan di map" or "Titik disembunyikan dari map", Warna.Biru)
end))

-- Toggle host ikut balap sebagai peserta (Tab PESERTA)
track(btnHostIkut.MouseButton1Click:Connect(function()
  hostIkutPeserta = not hostIkutPeserta
  btnHostIkut.Text = hostIkutPeserta
    and "IKUT BALAP SEBAGAI PESERTA (HOST): YA"
    or "IKUT BALAP SEBAGAI PESERTA (HOST): TIDAK"
  btnHostIkut.BackgroundColor3 = hostIkutPeserta and Warna.Hijau or Warna.Item
  btnHostIkut.TextColor3 = hostIkutPeserta and Warna.Putih or teksUntuk(Warna.Item)
  if renderRoster then renderRoster() end
  if refreshUI then refreshUI() end
  notif(hostIkutPeserta
    and "Kamu ikut balapan sebagai peserta (masuk daftar & klasemen)"
    or "Kamu kembali menjadi panitia penuh (tidak dihitung pembalap)",
    hostIkutPeserta and Warna.Hijau or Warna.Biru)
end))

-- Salin data titik (export)
track(tombolSalin.MouseButton1Click:Connect(function()
  local kode = kodeExport()
  if not kode then
    notif("Gagal membuat kode lintasan", Warna.Merah)
    return
  end
  kotakKode.Text = kode
  local tersalin = false
  pcall(function()
    if typeof(setclipboard) == "function" then
      setclipboard(kode)
      tersalin = true
    elseif typeof(toclipboard) == "function" then
      toclipboard(kode)
      tersalin = true
    end
  end)
  if tersalin then
    notif("Kode lintasan tersalin ke clipboard — tempel di perangkat lain", Warna.Hijau)
  else
    notif("Clipboard tidak tersedia — salin manual teks di kotak", Warna.Oranye)
  end
end))

--// ================= FPS MONITOR LOOP (gaya FPS Counter ID) =================
-- FPS sesaat per frame = 1/dt, dihaluskan rata-rata bergerak (α 0.15) agar
-- tidak berkedip. Tiap 1 detik dicatat satu sampel untuk statistik
-- Min / Maks / Rata-rata dari 60 detik terakhir (data tetap dikumpulkan
-- walau jendela disembunyikan).
local FPS_JENDELA_STATISTIK = 60
local fpsMulus, fpsSampel = 0, {}
local fpsDetikBerjalan, fpsFrameSejakDetik = 0, 0

local function fpsWarna(fps)
  if fps >= 100 then
    return Color3.fromRGB(80, 220, 130)   -- hijau: lancar
  elseif fps >= 55 then
    return Color3.fromRGB(240, 200, 70)   -- kuning: sedang
  else
    return Color3.fromRGB(245, 92, 92)    -- merah: berat
  end
end

track(RunService.RenderStepped:Connect(function(dt)
  local fpsInstan = math.min(1 / math.max(dt, 0.000001), 1000)
  if fpsMulus == 0 then
    fpsMulus = fpsInstan
  else
    fpsMulus = fpsMulus + (fpsInstan - fpsMulus) * 0.15
  end

  if fpsFrame.Visible then
    fpsLabel.Text = string.format("FPS: %.0f", fpsMulus)
    fpsLabel.TextColor3 = fpsWarna(fpsMulus)
  end

  fpsDetikBerjalan += dt
  fpsFrameSejakDetik += 1
  if fpsDetikBerjalan >= 1 then
    local fpsPerDetik = fpsFrameSejakDetik / fpsDetikBerjalan
    fpsSampel[#fpsSampel + 1] = fpsPerDetik
    while #fpsSampel > FPS_JENDELA_STATISTIK do
      table.remove(fpsSampel, 1)
    end
    if fpsFrame.Visible and #fpsSampel > 0 then
      local jumlah, minimum, maksimum = 0, math.huge, 0
      for _, v in ipairs(fpsSampel) do
        jumlah += v
        if v < minimum then minimum = v end
        if v > maksimum then maksimum = v end
      end
      fpsStatLabel.Text = string.format(
        "Min: %.0f    Maks: %.0f\nRata-rata: %.0f",
        minimum, maksimum, jumlah / #fpsSampel)
    end
    fpsDetikBerjalan = 0
    fpsFrameSejakDetik = 0
  end
end))

-- Tombol FPS: 🔄 reset statistik & ➖/➕ minimize panel
track(btnFpsReset.MouseButton1Click:Connect(function()
  fpsSampel = {}
  fpsStatLabel.Text = "Mengumpulkan data..."
end))
track(btnFpsMinim.MouseButton1Click:Connect(function()
  local minim = not fpsLabel.Visible
  fpsLabel.Visible = not minim
  fpsStatLabel.Visible = not minim
  fpsHint.Visible = not minim
  btnFpsMinim.Text = minim and "➕" or "➖"
  fpsFrame.Size = minim and UDim2.fromOffset(190, 34) or UDim2.fromOffset(190, 132)
end))

--// ================= HEARTBEAT UTAMA (deteksi CP, finish, timer) =================
local hbAkhir = 0
track(RunService.Heartbeat:Connect(function()
  if state == "RACING" and race then
    local now = os.clock()
    deteksiCP()
    deteksiFinish(now)
    V5.cekTeleport(now)
    V5.cekBatasWaktu(now)
    if now - hbAkhir > 0.15 then
      hbAkhir = now
      refreshUI()
    end
    if now - lbUpdateAkhir > CONFIG.LB_UPDATE then
      lbUpdateAkhir = now
      if lbFrame.Visible then
        renderLeaderboard()
      end
    end
  elseif state == "COUNTDOWN" and race then
    local now = os.clock()
    if now - hbAkhir > 0.15 then
      hbAkhir = now
      refreshUI()
    end
  end
end))

--// ================= EVENT PEMAIN =================
track(Players.PlayerAdded:Connect(function(p)
  if p ~= localPlayer and roles[p.UserId] == nil then
    roles[p.UserId] = "PANITIA"
  end
  renderRoster()
  refreshUI()
end))

track(Players.PlayerRemoving:Connect(function(p)
  local uid = p.UserId
  roles[uid] = nil
  konfirmasiUbah[uid] = nil
  dnfSet[uid] = nil
  prevRelMap[uid] = nil
  if race then
    for i, r in ipairs(race.racers) do
      if r.uid == uid then
        table.remove(race.racers, i)
        break
      end
    end
  end
  renderRoster()
  refreshUI()
  renderLeaderboard()
  renderHasil()
  cekSemuaSelesai()
end))

--// ================= KEYBIND =================
track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
  if gameProcessed then return end
  if input.KeyCode == Enum.KeyCode.G then
    root.Visible = not root.Visible
  end
end))

--// ================= PEMBERSIHAN SAAT EKSEKUSI ULANG / UNLOAD =================
env.__FiturBalapCleanup = function()
  V5.chat.mati = true
  for _, c in ipairs(allConnections) do
    pcall(function() c:Disconnect() end)
  end
  allConnections = {}
  pcall(function()
    local char = localPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
      hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
    end
  end)
  pcall(function()
    if TextChatService then
      TextChatService.OnBubbleAdded = nil
    end
  end)
  pcall(function() screenGui:Destroy() end)
  pcall(function() visFolder:Destroy() end)
  pcall(function() handleFolder:Destroy() end)
end

--// ================= INIT (tahan gagal: error satu bagian tidak mematikan lainnya) =================
local function aman(nama, fn)
  local ok, err = pcall(fn)
  if not ok then
    warn("[FITUR BALAP] init '" .. nama .. "' gagal: " .. tostring(err))
  end
end
aman("muatTitik", muatTitik)
aman("rebuildSemua", rebuildSemua)
aman("renderTitikList", renderTitikList)
aman("renderRoster", renderRoster)
aman("renderLeaderboard", renderLeaderboard)
aman("renderHasil", renderHasil)
aman("renderLintasan", V5.renderLintasan)
aman("renderRekor", V5.renderRekor)
aman("refreshUI", refreshUI)
setTab(1)
notif("FITUR BALAP v.6.0 (HOST) siap — semua notifikasi lewat chat • [G] panel • Auto-save ON")
task.delay(2.5, function()
  if not (titik.start and titik.finish) then
    notif("Tab TITIK: pilih mode START lalu Ctrl + Klik Kiri di tanah")
  end
end)
