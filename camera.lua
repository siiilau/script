--[[
═══════════════════════════════════════════════
CAMERA · v1.0.27  —  ALL-IN-ONE CINEMATIC CAMERA
v1.0.27 — FITUR BARU: SYNC KE AKU (multi-select). Pilih beberapa pemain di
tab EMOTE, tekan tombol, emote yang sedang kamu mainkan di-copy ke mereka
(visual hanya di layarmu — client-side). Ganti/stop emote → mereka ikut.
RESTRUKTURISASI: tab SISTEM dipecah → TAMPILAN (bingkai/cahya/lensa/blur) +
SISTEM (teleport/gerak/auto-emote/reset). Teks info-only dihapus.
v1.0.26 — IZINKAN ORANG LAIN SYNC (relay sentinel, ditarik di v1.0.27).
CINEMATIC DANCE · FREE/PRO + TARGET LOCK
═══════════════════════════════════════════════
1/2/3    = FREE · PRO · CINEMATIC (tekan lagi = mati)
CapsLock = MASTER keybind kamera ON/OFF (G·T·K·P tetap hidup)
G = panel · F = lock target · C = teleport layar
T = cahaya auto · P = lepas kendali/gerak · H = sembunyikan UI
K 2x = hapus script · RMB = lihat sekeliling · Scroll = FOV/zoom
Space tahan = turbo (FREE) · Ctrl = slow cinematic (FREE)
v1.0.16 — FIX BEKU: karakter tidak bisa kontrol WASD/Space,
tapi kamera FREE CAM tetap bisa pakai WASD/Space. Pakai
WalkSpeed=0 + JumpPower=0 (bukan BindActionAtPriority).
Karakter tetap animasi & bisa naik kendaraan. Chat/emot tetap bisa.
v1.0.17 — KURSOR HILANG saat mode kamera aktif · BLUR DOF auto-fokus
kepala target + auto-aktif saat LOCK (F) · PRO DUAL CONTROL: manual (RMB)
<-> AUTO ORBIT 360 saat idle, pitch ikut kondisi karakter (diam/jalan/lompat)
· POV minimum PRO turun 4 -> 2 stud (extreme close-up)
v1.0.18 — EMOTE VIA CHAT /e X.Y: /e 1.1 = emote #1 tab EMOTE (urut abjad,
nomor tampil di daftar emote), /e 0.0 = stop, ketik kode yang sama lagi =
toggle stop. Tidak bentrok emote bawaan Roblox (/e 1 s/d /e 8 tanpa titik).
Emote LOOP aman di mode kamera: WASD/Space kamera tidak lagi dianggap
gerakan karakter, jadi emote tidak mati saat FREE/PRO/CINE aktif.
v1.0.22 — 166 emote pilihan pengguna ditambahkan; duplikat disatukan
(total 190 bersama katalog lama). SYNC menyalin emote target sekali,
menyamakan posisi, lalu loop lokal sampai STOP; ganti emote target perlu SYNC ulang.
Lima shot baru ditambahkan; arah ATAS sekarang didukung pemilih shot otomatis.
v1.0.21 — HAPUS 25 emote dinamis PotatoPaws (Angry Cat, Table Flip, dll):
cek API Roblox 2026-12-01 = asset tipe 61 EmoteAnimation pihak ketiga,
LoadAnimation tidak dijamin di semua game. Dipertahankan 24 emote
terverifikasi (tipe 24 Animation, kreator Roblox — dijamin jalan).
Nomor chat kembali /e 1.1 s/d /e 1.24.
v1.0.20 — kursor titik putih saat kamera aktif · tambah 25 emote dinamis
(dihapus lagi di v1.0.21 karena tidak terjamin).
v1.0.15.2 — BEKU BARU: karakter tetap animasi & bisa naik kendaraan
v1.0.15.1 — MULTI-SELECT SHOT · KLIK SHOT = LANGSUNG MAIN
v1.0.15 — 21 shot cinematic baru · browser emote · total shot dihitung otomatis
═══════════════════════════════════════════════
]]
-- ═══════════════ ANTI DUPLIKAT ═══════════════
if _G.CAMERA_V101_UNLOAD then
pcall(_G.CAMERA_V101_UNLOAD)
end
if _G.SIIILAU_CAM_UNLOAD then
pcall(_G.SIIILAU_CAM_UNLOAD)
end
task.wait(0.05)
local DBGWARN = true
local function dbg(tag)
if DBGWARN then
warn("[CAM v1.0.27] " .. tag)
end
end
dbg("1: script mulai dijalankan")
-- ═══════════════ SERVICES ═══════════════
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local TextChatService = game:GetService("TextChatService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
-- ═══════════════ KONFIG & TEMA NEON ═══════════════
local CFG = {
Speed     = 45,
FOV       = 70,
TeleDist  = 7,
CineTempo = 5.5,
CineSoft  = 14,
DistDekat = 0.8,
DistJauh  = 1.45,
CrowdRadius = 24,
Letterbox = true,
	AutoIdleEmote = true,
FrameColor = Color3.fromRGB(65, 155, 235),
FrameColorName = "Biru",
AntiClip  = true,
CRPass    = true,
CRSmall   = 4,
CRThin    = 1.1,
Smoothness    = 0.12,
FreeLook      = 0.045,
ProVelH       = 0.16,
ProLook       = 0.05,
ProZoom       = 0.14,
ProPos        = 0.08,
ProFinal      = 0.035,
TurboMult     = 3,
SlowMult      = 0.25,
ModeBlend     = 0.5,
ExitBlend     = 0.45,
LensPool      = true,
CineFovMin    = 30,
CineFovMax    = 70,
FarShots      = true,
MouseSens     = 0.25,
SelfFlyDist   = 8,
SelfFlyHeight = 2.4,
AimYDamp      = 1.3,
ProSnap       = 12,
ProVelV       = 0.32,
ProVelYMax    = 42,
ProErr        = 0.30,
ProErrFast    = 0.10,
ProStab       = true,
ProStabAir    = 1.1,
ProOrbitIdleDelay = 1.5,
ProOrbitSpeed     = 0.35,
ProOrbitPitchIdle = -0.10,
ProOrbitPitchMove = 0.12,
ProOrbitPitchAir  = 0.30,
ProMinDist        = 2,
ProMaxDist        = 80,
DofAuto           = true,
DofFarMax         = 0.95,
DofNearMax        = 0.6,
DofRadiusBase     = 2,
DofRadiusBlurScale = 0.02,
DofFocusLerp      = 14,
JamMalamMulai   = 18,
JamMalamAkhir   = 6,
ClockTerangi    = 14,
BrightTerangi   = 2.5,
AmbientTerangi  = Color3.fromRGB(140, 140, 165),
ClockAntiSilau  = 17.5,
BrightAntiSilau = 1.6,
AmbientLembut   = Color3.fromRGB(110, 110, 120),
FogBuka         = 100000,
CineStabG = 4.5,
CineStabA = 1.1,
Neon1   = Color3.fromRGB(0, 255, 240),
Neon2   = Color3.fromRGB(255, 45, 170),
BG      = Color3.fromRGB(12, 12, 24),
BGCard  = Color3.fromRGB(20, 20, 38),
TXT     = Color3.fromRGB(236, 236, 255),
TXT_DIM = Color3.fromRGB(132, 134, 168),
DANGER  = Color3.fromRGB(255, 72, 96),
}
-- ═══════════════ STATE ═══════════════
local S = {
mode = "NONE",
master = false,
gerakMode = nil,
lastMode = "NONE",
panelOpen = true,
uiHidden = false,
rmb = false,
cursorPinned = false,
cursorPos = Vector2.new(0, 0),
ctrlDown = false,
turbo = false,
lastK = 0,
freePos = Vector3.new(0, 0, 0),
freeVel = Vector3.new(0, 0, 0),
aimY = nil,
fly = nil,
yaw = 0,
pitch = -0.14,
yawT = 0,
pitchT = -0.14,
proYaw = 0,
proPitch = 0.24,
proDist = 14,
proPos = nil,
proPivot = nil,
proGlide = nil,
proYawT = 0,
proPitchT = 0.24,
proDistT = 14,
proPivotVel = Vector3.new(0, 0, 0),
proCF = nil,
proOrbit = true,
proOrbitFade = 0,
proLastInput = 0,
locked = false,
lockPlayer = nil,
selected = nil,
lockMode = "TERDEKAT",
cineStabY = nil,
cineStabChar = nil,
fotoFocus = nil,
cine = {
def = nil,
name = "",
P = {},
t = 0,
dur = 5,
lastName = "",
char = nil,
dofK = 0,
focusDist = 10,
smCf = nil,
distK = nil,
manualShots = {},
loopTransition = nil,
},
foto = {
dof = false,
focus = 14,
blur = 65,
},
lightOn = false,
lightPernahAktif = false,
lightConn = nil,
oLight = nil,
savedCam = nil,
trans = nil,
exitGlide = nil,
}
local keys = {}
local unloadDone = false
local CONNS = {}
local boundSpace = false
local UI = {}
UI.tg = {}
local DOF
-- ═══════════════ DEKLARASI MAJU ═══════════════
local notify, flash, setAnchorState, updateChip, applyLetterbox, applyDof
local applyUIVisibility, togglePanel, toggleHideUI
local updateEmoteSyncButton, refreshEmoteSyncPlayerList
local setMode, toggleLock, doTeleport, toggleCahaya, matikanCahaya, goToSelf, resetScript, unloadAll
local getSubjectChar, refreshTargetList, refreshModeUI, updateLockBtn
local findNearestPlayer, lockPick, lockAutoToggle, setMaster, toggleGerak
local toggleManualShot, clearManualShots, isAutoMode, refreshShotList
local startShot
-- v1.0.27: ganti mekanisme relay sentinel (yang ternyata tidak replicate dari
-- client-side executor) dengan SYNC KE AKU multi-select. Efek visual hanya
-- muncul di layar pengguna script (client-side load animasi ke karakter
-- pemain lain). Tidak ada lagi billboard di kepala / sentinel track.
local SYNCAKU_SELECTED = {}        -- [player] = true (yang ingin kita copy-kan emote kita)
local SYNCAKU_APPLIED = {}          -- [player] = { track=..., anim=... } (state replay saat ini)
local SYNCAKU_LAST_SOURCE = nil    -- { name=..., id=..., priority=..., loop=... } emote kita saat apply terakhir
local SYNCAKU_USER_ACTIVE = false  -- apakah multi-select sedang aktif (apply berjalan)
local SYNCAKU_REFRESH_PENDING = false
local syncakuRefreshList, syncakuApplyToSelected, syncakuClearApplied
local syncakuStopAll, refreshSyncakuButton, toggleSyncakuSelect
-- ═══════════════ UTIL ═══════════════
local function flat(v)
return Vector3.new(v.X, 0, v.Z)
end
local function flatUnit(v)
local f = flat(v)
if f.Magnitude < 0.01 then
return Vector3.new(0, 0, 0)
end
return f.Unit
end
local function rotY(v, a)
local c, s = math.cos(a), math.sin(a)
return Vector3.new(v.X * c + v.Z * s, 0, -v.X * s + v.Z * c)
end
local function expLerp(a, b, dt, k)
return a + (b - a) * (1 - math.exp(-k * dt))
end
local function rr(a, b)
return a + math.random() * (b - a)
end
local function getCharOf(p)
if p and p.Parent then
return p.Character
end
return nil
end
local function getRoot(c)
if c then
return c:FindFirstChild("HumanoidRootPart")
end
return nil
end
local function getHum(c)
if c then
return c:FindFirstChildOfClass("Humanoid")
end
return nil
end
local function myChar()
return LP.Character
end
local function closeDof(d, range)
return math.clamp((13 - d) / (range or 4), 0, 1)
end
-- ═══════════════ POST EFFECTS ═══════════════
DOF = Instance.new("DepthOfFieldEffect")
DOF.Name = "CAMERA_DOF"
DOF.Enabled = false
DOF.NearIntensity = 0
DOF.FarIntensity = 0.35
DOF.FocusDistance = 12
DOF.InFocusRadius = 7
DOF.Parent = Lighting
dbg("2: efek lighting siap")
-- ═══════════════ GUI ROOT ═══════════════
local function findGuiParent()
local cands = {}
local okH, hui = pcall(function()
if type(gethui) == "function" then
return gethui()
end
return nil
end)
if okH and hui then
table.insert(cands, hui)
end
local okC, cg = pcall(function()
return game:GetService("CoreGui")
end)
if okC and cg then
table.insert(cands, cg)
end
table.insert(cands, LP:WaitForChild("PlayerGui"))
for _, par in ipairs(cands) do
local probe = Instance.new("Folder")
local ok = pcall(function()
probe.Parent = par
end)
probe:Destroy()
if ok then
return par
end
end
return LP:WaitForChild("PlayerGui")
end
do
local names = { "CAMERA_v1_0_1", "SIIILAU_v1_01", "SIIILAUxCAMERAPRO", "SIIILAU_GALAXY_CAM" }
local cands = {}
local okH, hui = pcall(function()
if type(gethui) == "function" then
return gethui()
end
return nil
end)
if okH and hui then
table.insert(cands, hui)
end
local okC, cg = pcall(function()
return game:GetService("CoreGui")
end)
if okC and cg then
table.insert(cands, cg)
end
local pg = LP:FindFirstChild("PlayerGui")
if pg then
table.insert(cands, pg)
end
for _, par in ipairs(cands) do
for _, n in ipairs(names) do
local old = par:FindFirstChild(n)
if old then
old:Destroy()
end
end
end
end
local gui = Instance.new("ScreenGui")
gui.Name = "CAMERA_v1_0_1"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = findGuiParent()
-- ═══════════════ HELPER UI NEON ═══════════════
local function new(cls, props, parent)
local o = Instance.new(cls)
if props then
for k, v in pairs(props) do
o[k] = v
end
end
if parent then
o.Parent = parent
end
return o
end
local function corner(o, r)
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(0, r or 12)
c.Parent = o
return c
end
local function stroke(o, col, th, tr)
local s = Instance.new("UIStroke")
s.Color = col or CFG.Neon1
s.Thickness = th or 1
s.Transparency = tr or 0.35
s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
s.Parent = o
return s
end
local function grad(o, c1, c2, rot)
local g = Instance.new("UIGradient")
g.Color = ColorSequence.new(c1 or CFG.Neon1, c2 or CFG.Neon2)
g.Rotation = rot or 0
g.Parent = o
return g
end
local function pad(o, t, b, l, r)
local p = Instance.new("UIPadding")
p.PaddingTop = UDim.new(0, t or 0)
p.PaddingBottom = UDim.new(0, b or 0)
p.PaddingLeft = UDim.new(0, l or 0)
p.PaddingRight = UDim.new(0, r or 0)
p.Parent = o
return p
end
-- ═══════════════ OVERLAY DASAR ═══════════════
UI.lbT = new("Frame", {
BackgroundColor3 = Color3.fromRGB(8, 19, 33),
BackgroundTransparency = 0.06,
BorderSizePixel = 0,
ClipsDescendants = true,
Size = UDim2.new(1, 0, 0, 0),
Position = UDim2.new(0, 0, 0, 0),
ZIndex = 3,
}, gui)
UI.lbB = new("Frame", {
AnchorPoint = Vector2.new(0, 1),
BackgroundColor3 = Color3.fromRGB(8, 19, 33),
BackgroundTransparency = 0.06,
BorderSizePixel = 0,
ClipsDescendants = true,
Size = UDim2.new(1, 0, 0, 0),
Position = UDim2.new(0, 0, 1, 0),
ZIndex = 3,
}, gui)
UI.lbTGradient = grad(UI.lbT, Color3.fromRGB(8, 19, 33), Color3.fromRGB(22, 46, 70), 0)
UI.lbBGradient = grad(UI.lbB, Color3.fromRGB(8, 19, 33), Color3.fromRGB(22, 46, 70), 0)
UI.lbTFlakes = new("TextLabel", {
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 1, 0),
Font = Enum.Font.GothamBold,
Text = "",
TextColor3 = Color3.fromRGB(255, 255, 255),
TextTransparency = 0.08,
TextSize = 19,
TextXAlignment = Enum.TextXAlignment.Center,
TextYAlignment = Enum.TextYAlignment.Center,
ZIndex = 4,
}, UI.lbT)
UI.lbBFlakes = new("TextLabel", {
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 1, 0),
Font = Enum.Font.GothamBold,
Text = "",
TextColor3 = Color3.fromRGB(255, 255, 255),
TextTransparency = 0.08,
TextSize = 19,
TextXAlignment = Enum.TextXAlignment.Center,
TextYAlignment = Enum.TextYAlignment.Center,
ZIndex = 4,
}, UI.lbB)
UI.lbTEdge = new("Frame", {
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, 0, 1, 0),
Size = UDim2.new(1, 0, 0, 2),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0.1,
BorderSizePixel = 0,
ZIndex = 5,
}, UI.lbT)
UI.lbBEdge = new("Frame", {
Position = UDim2.new(0, 0, 0, 0),
Size = UDim2.new(1, 0, 0, 2),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0.1,
BorderSizePixel = 0,
ZIndex = 5,
}, UI.lbB)
-- Bingkai sinematik sci-fi: rel metal gelap, garis bevel biru pilihan,
-- dan aksen bintang simetris seperti referensi pengguna.
UI.frameAccents = {}
local function addFrameAccent(parent, xScale, xOffset, y, wScale, wOffset, h, rotation, transparency)
    local part = new("Frame", {
        Position = UDim2.new(xScale, xOffset, 0, y),
        Size = UDim2.new(wScale, wOffset, 0, h),
        Rotation = rotation or 0,
        BackgroundColor3 = CFG.FrameColor,
        BackgroundTransparency = transparency or 0.08,
        BorderSizePixel = 0,
        Active = false,
        ZIndex = 4,
    }, parent)
    UI.frameAccents[#UI.frameAccents + 1] = part
    return part
end
local function addFrameStar(parent, xScale, y, size)
    return new("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(xScale, 0, 0, y),
        Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBlack,
        Text = "★",
        TextColor3 = Color3.fromRGB(220, 232, 244),
        TextStrokeColor3 = Color3.fromRGB(4, 12, 24),
        TextStrokeTransparency = 0.15,
        TextSize = math.floor(size * 0.72),
        ZIndex = 5,
    }, parent)
end
local function decorateFrameRail(parent, bottom)
    local mid = 27
    local edgeY = bottom and 51 or 8
    local seamY = bottom and 41 or 18
    -- Garis luar dan jalur highlight horizontal.
    addFrameAccent(parent, 0, 0, edgeY, 1, 0, 2, 0, 0.02)
    addFrameAccent(parent, 0.08, 0, seamY, 0.84, 0, 1, 0, 0.32)
    -- Bevel geometris berulang di kedua sisi, dengan ruang untuk bintang tengah.
    local groups = { 0.035, 0.13, 0.24, 0.36, 0.64, 0.76, 0.87, 0.965 }
    for i, x in ipairs(groups) do
        local y = (i % 2 == 0) and (bottom and 31 or 20) or (bottom and 22 or 29)
        local rot = (i % 2 == 0) and -27 or 27
        addFrameAccent(parent, x, -14, y, 0, 42, 2, rot, 0.03)
        addFrameAccent(parent, x, 4, y + (bottom and -7 or 7), 0, 29, 1, -rot, 0.28)
    end
    -- Panel kecil di kiri/kanan memberi kesan sambungan rangka metal.
    for _, x in ipairs({ 0.04, 0.11, 0.89, 0.96 }) do
        addFrameAccent(parent, x, -8, bottom and 16 or 34, 0, 16, 3, 0, 0.12)
    end
    addFrameStar(parent, 0.5, mid, 32)
    addFrameStar(parent, 0.245, mid, 18)
    addFrameStar(parent, 0.755, mid, 18)
end
decorateFrameRail(UI.lbT, false)
decorateFrameRail(UI.lbB, true)
UI.flash = new("Frame", {
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
Size = UDim2.new(1, 0, 1, 0),
ZIndex = 60,
}, gui)
-- v1.0.19: kursor kamera berupa titik putih kecil.
-- Ikon mouse bawaan disembunyikan hanya ketika kamera aktif; titik ini
-- tetap terlihat dan mengikuti posisi mouse, kecuali saat RMB sedang ditekan.
UI.cursorDot = new("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromOffset(0, 0),
Size = UDim2.fromOffset(7, 7),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0,
BorderSizePixel = 0,
Visible = false,
Active = false,
ZIndex = 100,
}, gui)
corner(UI.cursorDot, 999)
stroke(UI.cursorDot, Color3.new(1, 1, 1), 1, 0.05)

local function updateCameraCursor()
if not UI.cursorDot or not UI.cursorDot.Parent then return end
local cameraActive = S.mode ~= "NONE"
local textFocused = UserInputService:GetFocusedTextBox() ~= nil
-- Saat mengetik chat/TextBox, biarkan kursor bawaan tampil agar input UI normal.
UI.cursorDot.Visible = cameraActive and not textFocused
if cameraActive and not textFocused then
if not S.cursorPinned then
local p = UserInputService:GetMouseLocation()
S.cursorPos = Vector2.new(p.X, p.Y)
UI.cursorDot.Position = UDim2.fromOffset(S.cursorPos.X, S.cursorPos.Y)
else
UI.cursorDot.Position = UDim2.fromOffset(S.cursorPos.X, S.cursorPos.Y)
end
end
pcall(function()
UserInputService.MouseIconEnabled = (not cameraActive) or textFocused
end)
end
UI.notifBox = new("Frame", {
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -14, 0, 14),
Size = UDim2.new(0, 236, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
BorderSizePixel = 0,
ZIndex = 11,
}, gui)
new("UIListLayout", {
Padding = UDim.new(0, 6),
SortOrder = Enum.SortOrder.LayoutOrder,
VerticalAlignment = Enum.VerticalAlignment.Top,
}, UI.notifBox)
-- ═══════════════ PANEL UTAMA ═══════════════
UI.panel = new("Frame", {
Position = UDim2.new(0, 16, 0.5, -215),
Size = UDim2.new(0, 340, 0, 430),
BackgroundColor3 = CFG.BG,
BackgroundTransparency = 0.16,
BorderSizePixel = 0,
Active = true,
ZIndex = 5,
}, gui)
corner(UI.panel, 18)
UI.panelStroke = stroke(UI.panel, CFG.Neon1, 1.4, 0.22)
do
local g = grad(UI.panelStroke, CFG.Neon1, CFG.Neon2, 35)
g.Enabled = true
end
UI.head = new("Frame", {
Position = UDim2.new(0, 0, 0, 0),
Size = UDim2.new(1, 0, 0, 54),
BackgroundTransparency = 1,
Active = true,
ZIndex = 6,
}, UI.panel)
UI.title = new("TextLabel", {
BackgroundTransparency = 1,
Position = UDim2.new(0, 16, 0, 8),
Size = UDim2.new(1, -60, 0, 22),
Font = Enum.Font.GothamBlack,
Text = "CAMERA<font color=\"#FF2DAA\"> v1.0.27</font>",
RichText = true,
TextColor3 = CFG.TXT,
TextSize = 16,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 6,
}, UI.head)
UI.sub = new("TextLabel", {
BackgroundTransparency = 1,
Position = UDim2.new(0, 16, 0, 31),
Size = UDim2.new(1, -60, 0, 14),
Font = Enum.Font.GothamMedium,
Text = "v1.0.27 · CAPSLOCK OFF — keybind kamera terkunci",
TextColor3 = CFG.TXT_DIM,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 6,
}, UI.head)
UI.minBtn = new("TextButton", {
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -12, 0, 12),
Size = UDim2.new(0, 30, 0, 30),
BackgroundColor3 = CFG.BGCard,
BackgroundTransparency = 0.2,
BorderSizePixel = 0,
Font = Enum.Font.GothamBold,
Text = "–",
TextColor3 = CFG.TXT,
TextSize = 16,
ZIndex = 7,
}, UI.head)
corner(UI.minBtn, 999)
stroke(UI.minBtn, CFG.Neon2, 1, 0.4)
UI.tabs = new("Frame", {
Position = UDim2.new(0, 12, 0, 56),
Size = UDim2.new(1, -24, 0, 28),
BackgroundTransparency = 1,
ZIndex = 6,
}, UI.panel)
new("UIListLayout", {
Padding = UDim.new(0, 3),
FillDirection = Enum.FillDirection.Horizontal,
SortOrder = Enum.SortOrder.LayoutOrder,
}, UI.tabs)
UI.body = new("ScrollingFrame", {
Position = UDim2.new(0, 0, 0, 92),
Size = UDim2.new(1, 0, 1, -92),
BackgroundTransparency = 1,
BorderSizePixel = 0,
CanvasSize = UDim2.new(0, 0, 0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = CFG.Neon1,
ZIndex = 6,
}, UI.panel)
UI.foot = new("TextLabel", {
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, 0, 1, -6),
Size = UDim2.new(1, 0, 0, 14),
BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium,
Text = "G panel · H sembunyikan · K 2x hapus",
TextColor3 = CFG.TXT_DIM,
TextSize = 9,
TextTransparency = 0.15,
ZIndex = 6,
}, UI.panel)
UI.tabCAM = new("Frame", {
Size = UDim2.new(1, -20, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
LayoutOrder = 1,
ZIndex = 6,
}, UI.body)
UI.tabTARGET = new("Frame", {
Size = UDim2.new(1, -20, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = 2,
ZIndex = 6,
}, UI.body)
UI.tabSISTEM = new("Frame", {
Size = UDim2.new(1, -20, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = 3,
ZIndex = 6,
}, UI.body)
UI.tabTAMPILAN = new("Frame", {
Size = UDim2.new(1, -20, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = 4,
ZIndex = 6,
}, UI.body)
UI.tabEMOTE = new("Frame", {
Size = UDim2.new(1, -20, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = 5,
ZIndex = 6,
}, UI.body)
-- ═══════════════ WIDGET UI ═══════════════
local function secLabel(parent, txt, order)
return new("TextLabel", {
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 16),
Font = Enum.Font.GothamBold,
Text = "— " .. string.upper(txt),
TextColor3 = CFG.TXT_DIM,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
LayoutOrder = order or 1,
ZIndex = 6,
}, parent)
end
local function makePill(parent, txt, h, order, onTap)
local b = new("TextButton", {
Size = UDim2.new(1, 0, 0, h or 32),
BackgroundColor3 = CFG.BGCard,
BackgroundTransparency = 0.15,
BorderSizePixel = 0,
Font = Enum.Font.GothamBold,
Text = txt,
TextColor3 = CFG.TXT,
TextSize = 12,
AutoButtonColor = true,
LayoutOrder = order or 1,
ZIndex = 6,
}, parent)
corner(b, 999)
stroke(b, CFG.Neon1, 1, 0.55)
if onTap then
b.MouseButton1Click:Connect(onTap)
end
return b
end
local function makeToggle(parent, label, default, onSet, order)
local b = makePill(parent, label .. "   ·   " .. (default and "ON" or "OFF"), 32, order, nil)
local st = b:FindFirstChildOfClass("UIStroke")
local state = default and true or false
local function render()
b.Text = label .. "   ·   " .. (state and "ON" or "OFF")
b.TextColor3 = state and CFG.TXT or CFG.TXT_DIM
st.Color = state and CFG.Neon1 or CFG.TXT_DIM
end
if not state then
render()
end
b.MouseButton1Click:Connect(function()
state = not state
render()
onSet(state)
end)
return {
Get = function()
return state
end,
Set = function(v, silent)
state = v and true or false
render()
if not silent then
onSet(state)
end
end,
}
end
local function makeSlider(parent, label, minv, maxv, default, fmt, onSet, order)
local box = new("Frame", {
Size = UDim2.new(1, 0, 0, 44),
BackgroundTransparency = 1,
LayoutOrder = order or 1,
ZIndex = 6,
}, parent)
new("TextLabel", {
BackgroundTransparency = 1,
Size = UDim2.new(0.62, 0, 0, 14),
Position = UDim2.new(0, 2, 0, 0),
Font = Enum.Font.GothamBold,
Text = label,
TextColor3 = CFG.TXT,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 6,
}, box)
local val = new("TextLabel", {
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -2, 0, 0),
Size = UDim2.new(0.36, 0, 0, 14),
Font = Enum.Font.GothamBold,
Text = fmt(default),
TextColor3 = CFG.Neon1,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Right,
ZIndex = 6,
}, box)
local track = new("Frame", {
Position = UDim2.new(0, 0, 0, 26),
Size = UDim2.new(1, 0, 0, 6),
BackgroundColor3 = Color3.fromRGB(32, 32, 56),
BackgroundTransparency = 0.1,
BorderSizePixel = 0,
Active = true,
ZIndex = 6,
}, box)
corner(track, 999)
local fill = new("Frame", {
Size = UDim2.new((default - minv) / (maxv - minv), 0, 1, 0),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
ZIndex = 6,
}, track)
corner(fill, 999)
grad(fill, CFG.Neon1, CFG.Neon2, 0)
local knob = new("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new((default - minv) / (maxv - minv), 0, 0.5, 0),
Size = UDim2.new(0, 14, 0, 14),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
ZIndex = 7,
}, track)
corner(knob, 999)
stroke(knob, CFG.Neon1, 1.5, 0.1)
local handle
local function setFromX(x)
local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
handle.Set(minv + (maxv - minv) * a)
end
handle = {
Set = function(v, silent)
v = math.clamp(v, minv, maxv)
local a = (v - minv) / (maxv - minv)
fill.Size = UDim2.new(a, 0, 1, 0)
knob.Position = UDim2.new(a, 0, 0.5, 0)
val.Text = fmt(v)
if not silent then
onSet(v)
end
end,
}
local dragging = false
track.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
dragging = true
setFromX(i.Position.X)
end
end)
table.insert(CONNS, UserInputService.InputChanged:Connect(function(i)
if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
setFromX(i.Position.X)
end
end))
table.insert(CONNS, UserInputService.InputEnded:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
dragging = false
end
end))
return handle
end
-- ═══════════════ ISI TAB CAM ═══════════════
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, UI.tabCAM)
pad(UI.tabCAM, 2, 8, 0, 0)
secLabel(UI.tabCAM, "Mode Kamera", 1)
UI.modeBtns = {}
local modeDefs = {
{ id = "FREE", label = "1 · FREE CAM" },
{ id = "PRO",  label = "2 · PRO CAM" },
{ id = "CINE", label = "3 · CINEMATIC" },
}
for i, m in ipairs(modeDefs) do
local b = new("TextButton", {
Size = UDim2.new(1, 0, 0, 34),
BackgroundColor3 = CFG.BGCard,
BackgroundTransparency = 0.2,
BorderSizePixel = 0,
Font = Enum.Font.GothamBold,
Text = "",
TextSize = 12,
AutoButtonColor = true,
LayoutOrder = 1 + i,
ZIndex = 6,
}, UI.tabCAM)
corner(b, 12)
local st = stroke(b, CFG.Neon1, 1, 0.55)
local g = grad(b, CFG.Neon1, CFG.Neon2, 0)
g.Enabled = false
local t = new("TextLabel", {
BackgroundTransparency = 1,
Size = UDim2.new(1, -24, 1, 0),
Position = UDim2.new(0, 12, 0, 0),
Font = Enum.Font.GothamBold,
Text = m.label,
TextColor3 = CFG.TXT,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 7,
}, b)
b.MouseButton1Click:Connect(function()
setMode(m.id)
end)
UI.modeBtns[m.id] = { btn = b, grad = g, st = st, txt = t }
end
UI.selfBtn = makePill(UI.tabCAM, "◉  KE KARAKTER UTAMA", 32, 5, function()
goToSelf()
end)
secLabel(UI.tabCAM, "Pengaturan", 6)
UI.speedSlider = makeSlider(UI.tabCAM, "KECEPATAN", 8, 90, CFG.Speed, function(v)
return math.floor(v) .. " stud/s"
end, function(v)
CFG.Speed = v
end, 7)
UI.fovSlider = makeSlider(UI.tabCAM, "FOV", 30, 105, CFG.FOV, function(v)
return math.floor(v) .. "°"
end, function(v)
CFG.FOV = v
end, 8)
UI.tempoSlider = makeSlider(UI.tabCAM, "CINE TEMPO", 3, 10, CFG.CineTempo, function(v)
return string.format("%.1f s", v)
end, function(v)
CFG.CineTempo = v
end, 9)
UI.fovMinSlider = makeSlider(UI.tabCAM, "LENSA CINE MIN (FOV)", 30, 100, CFG.CineFovMin, function(v)
return math.floor(v) .. "°"
end, function(v)
CFG.CineFovMin = v
if CFG.CineFovMax < v then
CFG.CineFovMax = v
UI.fovMaxSlider.Set(v, true)
end
end, 10)
UI.fovMaxSlider = makeSlider(UI.tabCAM, "LENSA CINE MAX (FOV)", 30, 100, CFG.CineFovMax, function(v)
return math.floor(v) .. "°"
end, function(v)
CFG.CineFovMax = v
if CFG.CineFovMin > v then
CFG.CineFovMin = v
UI.fovMinSlider.Set(v, true)
end
end, 11)
UI.tg.Stab = makeToggle(UI.tabCAM, "STABILIZER LOMPAT/JATUH (PRO·CINE)", CFG.ProStab, function(state)
CFG.ProStab = state
end, 12)
UI.tg.ProOrbit = makeToggle(UI.tabCAM, "PRO · AUTO ORBIT 360 (idle)", S.proOrbit, function(state)
S.proOrbit = state and true or false
end, 12)
-- ═══════════════ PILIH SHOT CINE (Multi-Select v1.0.15.1) ═══════════════
secLabel(UI.tabCAM, "Pilih Shot CINE (Multi-Select)", 13)
UI.shotList = new("ScrollingFrame", {
Size = UDim2.new(1, 0, 0, 240),
BackgroundColor3 = CFG.BGCard,
BackgroundTransparency = 0.4,
BorderSizePixel = 0,
CanvasSize = UDim2.new(0, 0, 0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = CFG.Neon1,
LayoutOrder = 15,
ZIndex = 6,
}, UI.tabCAM)
corner(UI.shotList, 12)
stroke(UI.shotList, CFG.Neon1, 1, 0.6)
new("UIListLayout", {
Padding = UDim.new(0, 3),
SortOrder = Enum.SortOrder.LayoutOrder,
}, UI.shotList)
pad(UI.shotList, 6, 6, 6, 6)
-- ═══════════════ ISI TAB TARGET ═══════════════
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, UI.tabTARGET)
pad(UI.tabTARGET, 2, 8, 0, 0)
UI.lockBtn = makePill(UI.tabTARGET, "T · LOCK TERDEKAT DARI KAMERA / UNLOCK", 34, 1, function()
toggleLock()
end)
UI.autoBtn = makePill(UI.tabTARGET, "AUTO LOCK · OFF", 32, 2, function()
lockAutoToggle()
end)
UI.selfLockBtn = makePill(UI.tabTARGET, "◉ LOCK KARAKTER SENDIRI", 32, 3, function()
lockPick(LP)
end)
UI.refreshBtn = makePill(UI.tabTARGET, "SEGARKAN DAFTAR", 28, 4, function()
refreshTargetList()
end)
secLabel(UI.tabTARGET, "Pilih Sendiri (klik pemain)", 5)
UI.tList = new("ScrollingFrame", {
Size = UDim2.new(1, 0, 0, 170),
BackgroundColor3 = CFG.BGCard,
BackgroundTransparency = 0.45,
BorderSizePixel = 0,
CanvasSize = UDim2.new(0, 0, 0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = CFG.Neon2,
LayoutOrder = 6,
ZIndex = 6,
}, UI.tabTARGET)
corner(UI.tList, 12)
stroke(UI.tList, CFG.Neon2, 1, 0.7)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, UI.tList)
pad(UI.tList, 6, 6, 6, 6)
new("TextLabel", {
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 40),
Font = Enum.Font.GothamMedium,
Text = "PRO & SINEMATIK ikut: lock > pilihan > terdekat (dari KAMERA) > diri sendiri.",
TextColor3 = CFG.TXT_DIM,
TextSize = 10,
TextWrapped = true,
LayoutOrder = 7,
ZIndex = 6,
}, UI.tabTARGET)
-- ═══════════════ ISI TAB SISTEM ═══════════════
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, UI.tabSISTEM)
pad(UI.tabSISTEM, 2, 8, 0, 0)
secLabel(UI.tabSISTEM, "Teleport", 1)
makePill(UI.tabSISTEM, "C · TELEPORT KE BELAKANG LAYAR", 32, 2, function()
doTeleport()
end)
UI.teleSlider = makeSlider(UI.tabSISTEM, "JARAK TELEPORT", 0, 30, CFG.TeleDist, function(v)
return math.floor(v + 0.5) .. " langkah"
end, function(v)
CFG.TeleDist = v
end, 3)
secLabel(UI.tabSISTEM, "Utilitas", 4)
UI.gerakBtn = makePill(UI.tabSISTEM, "P · GERAK ⇄ LEPAS KENDALI", 32, 5, function()
toggleGerak()
end)
UI.tg.AutoIdleEmote = makeToggle(UI.tabSISTEM, "AUTO-EMOTE SAAT DIAM · 8 PERTAMA", CFG.AutoIdleEmote, function(state)
CFG.AutoIdleEmote = state
end, 6)
secLabel(UI.tabSISTEM, "Script", 7)
makePill(UI.tabSISTEM, "↻  RESET SCRIPT (BALIK KE DEFAULT)", 32, 8, function()
resetScript()
end)
local dangerBtn = makePill(UI.tabSISTEM, "K 2x · HAPUS SCRIPT", 32, 9, function()
unloadAll()
end)
dangerBtn.TextColor3 = CFG.DANGER
dangerBtn:FindFirstChildOfClass("UIStroke").Color = CFG.DANGER
-- ═══════════════ ISI TAB TAMPILAN ═══════════════
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, UI.tabTAMPILAN)
pad(UI.tabTAMPILAN, 2, 8, 0, 0)
secLabel(UI.tabTAMPILAN, "Bingkai & Cahaya", 1)
UI.tg.Letterbox = makeToggle(UI.tabTAMPILAN, "BINGKAI SCI-FI ATAS/BAWAH (SEMUA MODE)", CFG.Letterbox, function(state)
CFG.Letterbox = state
applyLetterbox()
end, 2)
local FRAME_COLOR_OPTIONS = {
    { name = "Merah", short = "Merah", color = Color3.fromRGB(235, 55, 65) },
    { name = "Kuning", short = "Kuning", color = Color3.fromRGB(245, 205, 45) },
    { name = "Biru", short = "Biru", color = Color3.fromRGB(65, 155, 235) },
    { name = "Jingga", short = "Jingga", color = Color3.fromRGB(245, 135, 35) },
    { name = "Hijau", short = "Hijau", color = Color3.fromRGB(45, 185, 95) },
    { name = "Ungu", short = "Ungu", color = Color3.fromRGB(145, 85, 220) },
    { name = "Merah-Jingga", short = "M-J", color = Color3.fromRGB(245, 90, 45) },
    { name = "Kuning-Jingga", short = "K-J", color = Color3.fromRGB(245, 170, 40) },
    { name = "Kuning-Hijau", short = "K-H", color = Color3.fromRGB(165, 195, 40) },
    { name = "Biru-Hijau", short = "B-H", color = Color3.fromRGB(35, 175, 165) },
    { name = "Biru-Ungu", short = "B-U", color = Color3.fromRGB(85, 105, 210) },
    { name = "Merah-Ungu", short = "M-U", color = Color3.fromRGB(195, 65, 145) },
}
UI.frameColorLabel = new("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 22),
    Font = Enum.Font.GothamMedium,
    Text = "BINGKAI SCI-FI · " .. CFG.FrameColorName,
    TextColor3 = CFG.TXT,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 3,
    ZIndex = 6,
}, UI.tabTAMPILAN)
UI.frameColorGrid = new("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 70),
    LayoutOrder = 4,
    ZIndex = 6,
}, UI.tabTAMPILAN)
secLabel(UI.tabTAMPILAN, "Kamera & Lensa", 5)
UI.waktuBtn = makePill(UI.tabTAMPILAN, "T · CAHAYA AUTO (2 ARAH) · OFF", 32, 6, function()
toggleCahaya()
end)
UI.tg.AntiClip = makeToggle(UI.tabTAMPILAN, "KAMERA ANTI-TEMBOSS", CFG.AntiClip, function(state)
CFG.AntiClip = state
end, 7)
UI.tg.LensPool = makeToggle(UI.tabTAMPILAN, "CINE · VARIASI LENSA (BOBOT CERDAS)", CFG.LensPool, function(state)
CFG.LensPool = state
end, 8)
UI.tg.FarShots = makeToggle(UI.tabTAMPILAN, "CINE · SHOT JAUH 30-120 STUD (DRONE/TELE)", CFG.FarShots, function(state)
CFG.FarShots = state
end, 9)
secLabel(UI.tabTAMPILAN, "Blur DOF", 10)
UI.tg.BlurFoto = makeToggle(UI.tabTAMPILAN, "BLUR OTOMATIS · ON/OFF", false, function(state)
S.foto.dof = state
end, 11)
UI.tg.DofAutoLock = makeToggle(UI.tabTAMPILAN, "AUTO BLUR SAAT LOCK (F)", CFG.DofAuto, function(state)
CFG.DofAuto = state and true or false
end, 12)
UI.fokusSlider = makeSlider(UI.tabTAMPILAN, "FALLBACK FOKUS (TANPA TARGET)", 2, 100, S.foto.focus, function(v)
return math.floor(v) .. " stud"
end, function(v)
S.foto.focus = v
end, 13)
UI.blurSlider = makeSlider(UI.tabTAMPILAN, "KEKUATAN BLUR", 0, 100, S.foto.blur, function(v)
return math.floor(v) .. "%"
end, function(v)
S.foto.blur = v
end, 14)
local FRAME_COLOR_BUTTONS = {}
local function refreshFrameColorButtons()
    for _, item in ipairs(FRAME_COLOR_BUTTONS) do
        local selected = item.option.name == CFG.FrameColorName
        item.button.TextColor3 = selected and Color3.fromRGB(14, 18, 28) or CFG.TXT
        item.stroke.Color = selected and Color3.new(1, 1, 1) or item.option.color
        item.stroke.Thickness = selected and 2 or 1
    end
end
local function chooseFrameColor(option)
    CFG.FrameColor = option.color
    CFG.FrameColorName = option.name
    UI.frameColorLabel.Text = "BINGKAI SCI-FI · " .. option.name
    if UI.lbT then
        local railDark = Color3.fromRGB(8, 19, 33)
        local railLight = Color3.fromRGB(22, 46, 70)
        UI.lbT.BackgroundColor3 = railDark
        UI.lbB.BackgroundColor3 = railDark
        if UI.lbTGradient then UI.lbTGradient.Color = ColorSequence.new(railDark, railLight) end
        if UI.lbBGradient then UI.lbBGradient.Color = ColorSequence.new(railDark, railLight) end
        for _, accent in ipairs(UI.frameAccents or {}) do
            if accent and accent.Parent then accent.BackgroundColor3 = option.color end
        end
    end
    if UI.lbTEdge then UI.lbTEdge.BackgroundColor3 = option.color:Lerp(Color3.new(1, 1, 1), 0.72) end
    if UI.lbBEdge then UI.lbBEdge.BackgroundColor3 = option.color:Lerp(Color3.new(1, 1, 1), 0.72) end
    refreshFrameColorButtons()
end
for index, option in ipairs(FRAME_COLOR_OPTIONS) do
    local button = new("TextButton", {
        BackgroundColor3 = option.color,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        Text = option.short,
        TextColor3 = CFG.TXT,
        TextSize = 8,
        TextTruncate = Enum.TextTruncate.AtEnd,
        AutoButtonColor = true,
        LayoutOrder = index,
        ZIndex = 6,
    }, UI.frameColorGrid)
    corner(button, 7)
    local buttonStroke = stroke(button, option.color, 1, 0.1)
    FRAME_COLOR_BUTTONS[#FRAME_COLOR_BUTTONS + 1] = { button = button, stroke = buttonStroke, option = option }
    button.MouseButton1Click:Connect(function() chooseFrameColor(option) end)
end
refreshFrameColorButtons()
-- v1.0.18: BEKU dideklarasikan maju di sini (tabelnya diisi di bagian
-- KARAKTER LEPAS KENDALI) supaya pengecekan gerakan emote bisa membaca
-- status "karakter beku / mode kamera" dari bagian emote.
local BEKU
-- ═══════════════ TAB EMOTE / SINGLE EMOTE CATALOG ═══════════════
    local EMOTE_CATALOG = {
        ["Pelé’s Air Punch - Pelé"] = 97163141893512,
        ["Drop Kick"] = 84572399075345,
        ["Car Pose Tokyo Lean V2"] = 88921491684255,
        ["Push Ups"] = 70639327819779,
        ["Tokyo Aura Car Lean"] = 115719802373108,
        ["♡': IT Girl Profile Pose"] = 96639700870222,
        ["Cute Kawaii Posing >-<"] = 129100070542534,
        ["Cute Baddie"] = 118872968335642,
        ["[⌛Limited] Wish Nle"] = 78738066022233,
        ["I Got That Feeling"] = 124255211130291,
        ["Shake"] = 117001067816633,
        ["BALENCI BALENCI BALENCI"] = 95117425889132,
        ["inchworm"] = 119096405600200,
        ["Laugh of Power (Heyyeyaaeyaaaeyaeyaa)"] = 92051324918390,
        ["Moon Walk"] = 124799211495644,
        ["Da Hood Stomp"] = 93001614319199,
        ["⚓ Luffy 2nd Gear 🌴🏴☠️ Gomu Gomu no Mi"] = 73942924848209,
        ["Chilled Lay down Idle Pose"] = 131189873868947,
        ["Car Lean / Sit Pose"] = 119841426447216,
        ["Spin Around with a Friend Matching"] = 80879471830819,
        ["Hand on Hip Pose"] = 71307846281220,
        ["🥺 Clingy Leg Hug"] = 111905350924281,
        ["Ghost Floating"] = 112082806790047,
    }
-- v1.0.18: urutan STABIL untuk emote via chat — urut abjad, sama dengan
-- urutan daftar di tab EMOTE. /e 1.1 = entri pertama ("Baby Dance"),
-- /e 1.2 = kedua, dst. Nomor ini juga ditampilkan di daftar emote UI.
local EMOTE_URUTAN = {
    "Pelé’s Air Punch - Pelé",
    "Drop Kick",
    "Car Pose Tokyo Lean V2",
    "Push Ups",
    "Tokyo Aura Car Lean",
    "♡': IT Girl Profile Pose",
    "Cute Kawaii Posing >-<",
    "Cute Baddie",
    "[⌛Limited] Wish Nle",
    "I Got That Feeling",
    "Shake",
    "BALENCI BALENCI BALENCI",
    "inchworm",
    "Laugh of Power (Heyyeyaaeyaaaeyaeyaa)",
    "Moon Walk",
    "Da Hood Stomp",
    "⚓ Luffy 2nd Gear 🌴🏴☠️ Gomu Gomu no Mi",
    "Chilled Lay down Idle Pose",
    "Car Lean / Sit Pose",
    "Spin Around with a Friend Matching",
    "Hand on Hip Pose",
    "🥺 Clingy Leg Hug",
    "Ghost Floating",
}
local EMOTE_ID_TO_NAME = {}
local EMOTE_CHAT_KODE = nil
for name, assetId in pairs(EMOTE_CATALOG) do
    EMOTE_ID_TO_NAME[tostring(assetId)] = name
end
local EMOTE_ACTIVE_TRACK = nil
local EMOTE_ACTIVE_ANIMATION = nil
local EMOTE_ACTIVE_SYNC = false
local EMOTE_ACTIVE_SOURCE = nil
local EMOTE_SYNC_TARGET = nil
local EMOTE_SYNC_ENABLED = false
local EMOTE_SYNC_LAST_NAME = nil
local EMOTE_SYNC_NEXT_CHECK = 0
local EMOTE_SYNC_CHECK_INTERVAL = 0.25
local EMOTE_AUTO_INDEX = 0
local EMOTE_AUTO_IDLE_SECONDS = 10
local EMOTE_AUTO_RETRY_AT = 0
local EMOTE_MANUAL_OVERRIDE = false
-- State fitur SYNC KE AKU multi-select (v1.0.27) dideklarasikan di blok
-- forward-declaration atas (SYNCAKU_SELECTED / SYNCAKU_APPLIED / dll).
local EMOTE_LAST_ROOT_POS = nil
local EMOTE_LAST_ROOT_CHECK = 0
local EMOTE_LAST_MOVE_AT = os.clock()
-- Beri waktu asset/track melakukan load sebelum dianggap gagal.
local EMOTE_STARTING_UNTIL = 0
local EMOTE_LOOP = false
local EMOTE_PAGE = 1
local EMOTE_PAGE_SIZE = 32
local function normalizeAnimationAssetId(value)
    local text = tostring(value or "")
    return text:match("[?&]id=(%d+)")
        or text:match("rbxassetid://(%d+)")
        or text:match("(%d+)$")
end
local function currentRigName()
    local hum = getHum(myChar())
    if not hum then return "MENUNGGU KARAKTER" end
    if hum.RigType == Enum.HumanoidRigType.R6 then return "R6" end
    if hum.RigType == Enum.HumanoidRigType.R15 then return "R15" end
    return "RIG LAIN"
end
local function emoteIsMovementState(hum)
    if not hum then return true end
    -- Saat kamera aktif, WASD/Space adalah input kamera. Jangan jadikan
    -- MoveDirection sebagai alasan untuk menolak atau menghentikan emote.
    if S.mode ~= "NONE" then
        return false
    end
    -- Mode BEKU juga mengabaikan MoveDirection kamera, tetapi tetap bisa
    -- menangkap gerakan badan nyata dari kendaraan/physics.
    if BEKU and BEKU.on then
        local root = hum.Parent and hum.Parent:FindFirstChild("HumanoidRootPart")
        if root then
            local v = root.AssemblyLinearVelocity
            if (v.X * v.X + v.Z * v.Z) > 2.25 then return true end
        end
        return false
    end
    local state = hum:GetState()
    if hum.MoveDirection.Magnitude > 0.05
        or state == Enum.HumanoidStateType.Jumping
        or state == Enum.HumanoidStateType.Freefall
        or state == Enum.HumanoidStateType.FallingDown
        or state == Enum.HumanoidStateType.Climbing
        or state == Enum.HumanoidStateType.Swimming then
        return true
    end
    local root = hum.Parent and hum.Parent:FindFirstChild("HumanoidRootPart")
    if root then
        local v = root.AssemblyLinearVelocity
        if (v.X * v.X + v.Z * v.Z) > 2.25 then return true end
    end
    return false
end

local function setEmoteStatus(text)
    if UI.emoteNow and UI.emoteNow.Parent then UI.emoteNow.Text = text end
end
local function stopSingleEmote(reason)
    local track = EMOTE_ACTIVE_TRACK
    local animation = EMOTE_ACTIVE_ANIMATION
    EMOTE_ACTIVE_TRACK = nil
    EMOTE_ACTIVE_ANIMATION = nil
    EMOTE_ACTIVE_SYNC = false
    EMOTE_ACTIVE_SOURCE = nil
    EMOTE_STARTING_UNTIL = 0
    EMOTE_CHAT_KODE = nil
    if track then
        pcall(function() track:Stop(0.12) end)
        pcall(function() track:Destroy() end)
    end
    if animation then pcall(function() animation:Destroy() end) end
    if reason and reason ~= "selesai" and reason ~= "unload" then
        setEmoteStatus("Emote dihentikan: " .. tostring(reason))
    elseif reason == "selesai" then
        setEmoteStatus("Emote selesai")
    elseif reason == "unload" then
        setEmoteStatus("Emote dihentikan")
    end
end
local function playSingleEmote(name, syncData, source)
    local isSync = type(syncData) == "table"
    source = source or (isSync and "sync" or "manual")
    local assetId = EMOTE_CATALOG[name]
    if isSync and syncData.animationId then
        assetId = normalizeAnimationAssetId(syncData.animationId) or assetId
    end
    if not assetId then
        setEmoteStatus("Emote tidak ditemukan")
        return false
    end
    local char = myChar()
    local hum = getHum(char)
    if not hum or hum.Health <= 0 then
        setEmoteStatus("Karakter belum siap")
        return false
    end
    -- Jangan menolak emote hanya karena input gerak kamera terbaca humanoid.
    -- Di mode kamera, emote memang harus tetap bisa dimainkan sambil bergerak.
    if S.mode == "NONE" and emoteIsMovementState(hum) and not isSync then
        setEmoteStatus("Berhenti bergerak dulu untuk memainkan emote")
        return false
    end
    if source == "manual" then
        EMOTE_SYNC_ENABLED = false
        EMOTE_SYNC_LAST_NAME = nil
        EMOTE_MANUAL_OVERRIDE = true
        if updateEmoteSyncButton then updateEmoteSyncButton() end
    elseif source == "sync" then
        EMOTE_SYNC_ENABLED = true
        EMOTE_SYNC_LAST_NAME = name
        EMOTE_MANUAL_OVERRIDE = true
    end
    stopSingleEmote("ganti emote")
    local animation = Instance.new("Animation")
    animation.Name = "CAMERA_EMOTE_" .. tostring(assetId)
    animation.AnimationId = "rbxassetid://" .. tostring(assetId)

    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = hum
    end

    local ok, track = pcall(function()
        return animator:LoadAnimation(animation)
    end)
    -- Fallback untuk beberapa game/rig yang masih hanya mengekspos loader Humanoid.
    if (not ok or not track) then
        ok, track = pcall(function()
            return hum:LoadAnimation(animation)
        end)
    end
    if not ok or not track then
        pcall(function() animation:Destroy() end)
        setEmoteStatus("Emote gagal dimuat untuk " .. currentRigName() .. "; asset/izin game menolak")
        return false
    end

    EMOTE_ACTIVE_TRACK = track
    EMOTE_ACTIVE_ANIMATION = animation
    EMOTE_ACTIVE_SYNC = isSync
    EMOTE_ACTIVE_SOURCE = source
    EMOTE_STARTING_UNTIL = os.clock() + 1.75
    local playbackSpeed = 1
    if isSync then
        local requestedSpeed = tonumber(syncData.speed)
        if requestedSpeed and requestedSpeed > 0 then
            playbackSpeed = math.clamp(requestedSpeed, 0.1, 3)
        end
    end
    local okPlay = pcall(function()
        -- Action4 mengalahkan track idle/walk bawaan tanpa mematikan rig R6/R15.
        track.Priority = Enum.AnimationPriority.Action4
        -- Sync menjadi loop lokal independen dari stop/ganti emote target.
        track.Looped = isSync or (source ~= "auto" and EMOTE_LOOP)
        track:Play(0.12, 1, playbackSpeed)
    end)
    if not okPlay then
        stopSingleEmote("tidak bisa diputar")
        return false
    end
    if isSync then
        task.spawn(function()
            local deadline = os.clock() + 1.25
            local trackLength = 0
            repeat
                if EMOTE_ACTIVE_TRACK ~= track then return end
                local okLength, length = pcall(function() return track.Length end)
                if okLength and tonumber(length) then trackLength = length end
                if trackLength > 0 then break end
                task.wait(0.05)
            until os.clock() >= deadline
            if EMOTE_ACTIVE_TRACK ~= track then return end
            local capturedAt = tonumber(syncData.capturedAt) or os.clock()
            local elapsed = math.max(0, os.clock() - capturedAt)
            local targetPosition = math.max(0, (tonumber(syncData.timePosition) or 0) + elapsed * playbackSpeed)
            if trackLength > 0 then targetPosition = targetPosition % trackLength end
            pcall(function() track.TimePosition = targetPosition end)
            pcall(function() track:AdjustSpeed(playbackSpeed) end)
            pcall(function() track.Looped = true end)
        end)
    end
    if source == "manual" then
        EMOTE_MANUAL_OVERRIDE = true
    elseif source == "auto" then
        EMOTE_MANUAL_OVERRIDE = false
    elseif source == "sync" then
        EMOTE_SYNC_ENABLED = true
        EMOTE_SYNC_LAST_NAME = name
        if updateEmoteSyncButton then updateEmoteSyncButton() end
    end
    setEmoteStatus((source == "auto" and "Auto emote: " or (source == "sync" and "Sync emote: " or "Memutar: ")) .. name .. " · " .. currentRigName())

    task.delay(1.8, function()
        if EMOTE_ACTIVE_TRACK ~= track then return end
        local okPlaying, playing = pcall(function() return track.IsPlaying end)
        if not okPlaying or not playing then
            stopSingleEmote("asset tidak kompatibel/ditolak oleh game untuk " .. currentRigName())
        end
    end)
    return true
end

local function playNextIdleEmote()
    if not CFG.AutoIdleEmote then return false end
    if EMOTE_ACTIVE_TRACK or EMOTE_MANUAL_OVERRIDE or EMOTE_SYNC_ENABLED then return false end
    if os.clock() - EMOTE_LAST_MOVE_AT < EMOTE_AUTO_IDLE_SECONDS then return false end
    local total = math.min(8, #EMOTE_URUTAN)
    if total == 0 then return false end
    for _ = 1, total do
        EMOTE_AUTO_INDEX = (EMOTE_AUTO_INDEX % total) + 1
        local name = EMOTE_URUTAN[EMOTE_AUTO_INDEX]
        if name and playSingleEmote(name, nil, "auto") then
            return true
        end
    end
    EMOTE_AUTO_RETRY_AT = os.clock() + 4
    return false
end

-- UI tab emote: pencarian dan paginasi agar semua entri bisa dibuka tanpa
-- membangun ratusan baris sekaligus.
new("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, UI.tabEMOTE)
pad(UI.tabEMOTE, 2, 8, 0, 0)
secLabel(UI.tabEMOTE, "Browser Animasi / Emote", 1)
UI.emoteRig = new("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 28),
    Font = Enum.Font.GothamMedium,
    Text = "Rig: mendeteksi... · beberapa emote mungkin khusus R15",
    TextColor3 = CFG.TXT_DIM,
    TextSize = 9,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 2,
    ZIndex = 6,
}, UI.tabEMOTE)
UI.emoteSearch = new("TextBox", {
    BackgroundColor3 = CFG.BGCard,
    BackgroundTransparency = 0.1,
    Size = UDim2.new(1, 0, 0, 30),
    BorderSizePixel = 0,
    Font = Enum.Font.GothamMedium,
    PlaceholderText = "Cari nama emote...",
    PlaceholderColor3 = CFG.TXT_DIM,
    Text = "",
    TextColor3 = CFG.TXT,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
    LayoutOrder = 3,
    ZIndex = 6,
}, UI.tabEMOTE)
corner(UI.emoteSearch, 8)
pad(UI.emoteSearch, 0, 0, 9, 9)
UI.emoteControls = new("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 30),
    LayoutOrder = 4,
    ZIndex = 6,
}, UI.tabEMOTE)
UI.emoteLoopBtn = new("TextButton", {
    Size = UDim2.new(0.5, -3, 1, 0),
    BackgroundColor3 = CFG.BGCard,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "LOOP PILIHAN · OFF",
    TextColor3 = CFG.TXT,
    TextSize = 10,
    ZIndex = 6,
}, UI.emoteControls)
corner(UI.emoteLoopBtn, 8)
UI.emoteStopBtn = new("TextButton", {
    Position = UDim2.new(0.5, 3, 0, 0),
    Size = UDim2.new(0.5, -3, 1, 0),
    BackgroundColor3 = CFG.BGCard,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "STOP EMOTE",
    TextColor3 = CFG.TXT,
    TextSize = 10,
    ZIndex = 6,
}, UI.emoteControls)
corner(UI.emoteStopBtn, 8)
UI.emoteSyncControls = new("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 30),
    LayoutOrder = 5,
    ZIndex = 6,
}, UI.tabEMOTE)
UI.emoteSyncPickBtn = new("TextButton", {
    Size = UDim2.new(0.62, -3, 1, 0),
    BackgroundColor3 = CFG.BGCard,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "TARGET SYNC: PILIH",
    TextColor3 = CFG.TXT,
    TextSize = 9,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 6,
}, UI.emoteSyncControls)
corner(UI.emoteSyncPickBtn, 8)
UI.emoteSyncBtn = new("TextButton", {
    Position = UDim2.new(0.62, 3, 0, 0),
    Size = UDim2.new(0.38, -3, 1, 0),
    BackgroundColor3 = CFG.Neon1,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "SYNC EMOTE",
    TextColor3 = Color3.fromRGB(12, 12, 20),
    TextSize = 9,
    ZIndex = 6,
}, UI.emoteSyncControls)
corner(UI.emoteSyncBtn, 8)
UI.emotePlayerList = new("ScrollingFrame", {
    BackgroundColor3 = CFG.BGCard,
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 96),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = CFG.Neon2,
    LayoutOrder = 6,
    ZIndex = 6,
}, UI.tabEMOTE)
corner(UI.emotePlayerList, 8)
stroke(UI.emotePlayerList, CFG.Neon2, 1, 0.7)
pad(UI.emotePlayerList, 4, 4, 4, 4)
new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, UI.emotePlayerList)
UI.emoteNow = new("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 22),
    Font = Enum.Font.GothamMedium,
    Text = "Pilih emote untuk mulai",
    TextColor3 = CFG.Neon1,
    TextSize = 9,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 8,
    ZIndex = 6,
}, UI.tabEMOTE)
-- v1.0.27: SYNC KE AKU (multi-select) — pilih beberapa pemain, tekan tombol,
-- emote yang sedang kamu mainkan akan di-copy ke mereka (visual di layarmu).
secLabel(UI.tabEMOTE, "SYNC KE AKU (Multi-Select)", 81)
UI.syncakuList = new("ScrollingFrame", {
    BackgroundColor3 = CFG.BGCard,
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 110),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = CFG.Neon2,
    LayoutOrder = 82,
    ZIndex = 6,
}, UI.tabEMOTE)
corner(UI.syncakuList, 8)
stroke(UI.syncakuList, CFG.Neon2, 1, 0.7)
pad(UI.syncakuList, 4, 4, 4, 4)
new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, UI.syncakuList)
UI.syncakuApplyBtn = makePill(UI.tabEMOTE, "SYNC KE AKU  ·  0 TERPILIH", 34, 83, function()
    if UI_syncakuApplyToggle then UI_syncakuApplyToggle() end
end)
syncakuRefreshList = function()
    if not UI.syncakuList or not UI.syncakuList.Parent then return end
    for _, child in ipairs(UI.syncakuList:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
    end
    local players = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP then table.insert(players, pl) end
    end
    if #players == 0 then
        new("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -4, 0, 26),
            Font = Enum.Font.GothamMedium,
            Text = "Tidak ada pemain lain di server",
            TextColor3 = CFG.TXT_DIM,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 1,
            ZIndex = 7,
        }, UI.syncakuList)
        return
    end
    table.sort(players, function(a, b) return a.Name:lower() < b.Name:lower() end)
    local myRoot = getRoot(myChar())
    local origin = myRoot and myRoot.Position or workspace.CurrentCamera.CFrame.Position
    local rows = {}
    for _, pl in ipairs(players) do
        local r = getRoot(pl.Character)
        local d = r and math.floor((r.Position - origin).Magnitude) or -1
        table.insert(rows, { pl = pl, d = d })
    end
    table.sort(rows, function(a, b)
        if a.d < 0 then return false end
        if b.d < 0 then return true end
        return a.d < b.d
    end)
    for index, row in ipairs(rows) do
        local pl = row.pl
        local sel = SYNCAKU_SELECTED[pl] == true
        local distTxt = row.d >= 0 and (row.d .. "m") or "-"
        local b = new("TextButton", {
            Size = UDim2.new(1, -4, 0, 24),
            BackgroundColor3 = sel and CFG.Neon2 or CFG.BGCard,
            BackgroundTransparency = sel and 0.05 or 0.2,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamMedium,
            Text = "",
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = true,
            LayoutOrder = index,
            ZIndex = 7,
        }, UI.syncakuList)
        corner(b, 6)
        new("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0.66, 0, 1, 0),
            Position = UDim2.new(0, 8, 0, 0),
            Font = Enum.Font.GothamMedium,
            Text = (sel and "✓ " or "  ") .. tostring(pl.DisplayName) .. " (@" .. pl.Name .. ")",
            TextColor3 = sel and Color3.fromRGB(16, 12, 24) or CFG.TXT,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
        }, b)
        new("TextLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0),
            Size = UDim2.new(0.3, 0, 1, 0),
            Position = UDim2.new(1, -8, 0, 0),
            Font = Enum.Font.GothamMedium,
            Text = distTxt,
            TextColor3 = sel and Color3.fromRGB(16, 12, 24) or CFG.TXT_DIM,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 7,
        }, b)
        b.MouseButton1Click:Connect(function()
            toggleSyncakuSelect(pl)
        end)
    end
end
if refreshSyncakuButton then refreshSyncakuButton() end
if syncakuRefreshList then syncakuRefreshList() end
UI.emotePager = new("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 26),
    LayoutOrder = 9,
    ZIndex = 6,
}, UI.tabEMOTE)
UI.emotePrev = new("TextButton", {
    Size = UDim2.new(0, 60, 1, 0),
    BackgroundColor3 = CFG.BGCard,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "‹ LALU",
    TextColor3 = CFG.TXT,
    TextSize = 9,
    ZIndex = 6,
}, UI.emotePager)
corner(UI.emotePrev, 7)
UI.emotePageLabel = new("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 62, 0, 0),
    Size = UDim2.new(1, -124, 1, 0),
    Font = Enum.Font.GothamMedium,
    Text = "",
    TextColor3 = CFG.TXT_DIM,
    TextSize = 9,
    ZIndex = 6,
}, UI.emotePager)
UI.emoteNext = new("TextButton", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 0),
    Size = UDim2.new(0, 60, 1, 0),
    BackgroundColor3 = CFG.BGCard,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "LANJUT ›",
    TextColor3 = CFG.TXT,
    TextSize = 9,
    ZIndex = 6,
}, UI.emotePager)
corner(UI.emoteNext, 7)
UI.emoteList = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 220),
    BackgroundColor3 = CFG.BGCard,
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = CFG.Neon2,
    LayoutOrder = 10,
    ZIndex = 6,
}, UI.tabEMOTE)
corner(UI.emoteList, 10)
stroke(UI.emoteList, CFG.Neon1, 1, 0.65)
pad(UI.emoteList, 5, 5, 5, 5)
new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, UI.emoteList)
local function refreshEmoteList(resetPage)
    if not UI.emoteList or not UI.emoteList.Parent then return end
    if resetPage then EMOTE_PAGE = 1 end
    local query = string.lower(tostring(UI.emoteSearch.Text or ""))
    local names = {}
    for _, name in ipairs(EMOTE_URUTAN) do
        if query == "" or string.find(string.lower(name), query, 1, true) then
            table.insert(names, name)
        end
    end
    local totalPages = math.max(1, math.ceil(#names / EMOTE_PAGE_SIZE))
    EMOTE_PAGE = math.clamp(EMOTE_PAGE, 1, totalPages)
    local first = (EMOTE_PAGE - 1) * EMOTE_PAGE_SIZE + 1
    local last = math.min(first + EMOTE_PAGE_SIZE - 1, #names)
    for _, child in ipairs(UI.emoteList:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
    end
    if #names == 0 then
        local empty = new("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -8, 0, 34),
            Font = Enum.Font.GothamMedium,
            Text = "Tidak ada emote yang cocok",
            TextColor3 = CFG.TXT_DIM,
            TextSize = 10,
            LayoutOrder = 1,
            ZIndex = 7,
        }, UI.emoteList)
    else
        local order = 0
        for index = first, last do
            order = order + 1
            local emoteName = names[index]
            local assetId = EMOTE_CATALOG[emoteName]
            local noUrut = table.find(EMOTE_URUTAN, emoteName) or index
            local button = new("TextButton", {
                Size = UDim2.new(1, -4, 0, 28),
                BackgroundColor3 = CFG.BGCard,
                BackgroundTransparency = 0.15,
                BorderSizePixel = 0,
                Font = Enum.Font.GothamMedium,
                Text = "▶ " .. noUrut .. ". " .. emoteName,
                TextColor3 = CFG.TXT,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutoButtonColor = true,
                LayoutOrder = order,
                ZIndex = 7,
            }, UI.emoteList)
            corner(button, 7)
            stroke(button, CFG.Neon1, 1, 0.78)
            button.MouseButton1Click:Connect(function()
                playSingleEmote(emoteName)
            end)
        end
    end
    UI.emotePageLabel.Text = string.format("%d emote · %d/%d", #names, EMOTE_PAGE, totalPages)
    UI.emotePrev.AutoButtonColor = EMOTE_PAGE > 1
    UI.emoteNext.AutoButtonColor = EMOTE_PAGE < totalPages
    local rig = currentRigName()
    UI.emoteRig.Text = "Rig: " .. rig .. " · emote yang khusus rig lain bisa gagal/tidak sempurna"
end
local function getEmoteSyncPlayers()
    local players = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then players[#players + 1] = player end
    end
    table.sort(players, function(a, b)
        local ak = string.lower(tostring(a.DisplayName) .. "@" .. a.Name)
        local bk = string.lower(tostring(b.DisplayName) .. "@" .. b.Name)
        return ak < bk
    end)
    return players
end
local function updateEmoteSyncTargetButton()
    if not UI.emoteSyncPickBtn then return end
    if EMOTE_SYNC_TARGET and EMOTE_SYNC_TARGET.Parent == Players then
        UI.emoteSyncPickBtn.Text = "TARGET: @" .. EMOTE_SYNC_TARGET.Name
    else
        EMOTE_SYNC_TARGET = nil
        UI.emoteSyncPickBtn.Text = "TARGET SYNC: PILIH"
    end
end
updateEmoteSyncButton = function()
    if UI.emoteSyncBtn then
        UI.emoteSyncBtn.Text = EMOTE_SYNC_ENABLED and "SYNC: ON" or "SYNC EMOTE"
        UI.emoteSyncBtn.BackgroundColor3 = EMOTE_SYNC_ENABLED and CFG.Neon2 or CFG.Neon1
    end
end
refreshEmoteSyncPlayerList = function()
    if not UI.emotePlayerList or not UI.emotePlayerList.Parent then return end
    for _, child in ipairs(UI.emotePlayerList:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
    end
    local players = getEmoteSyncPlayers()
    if #players == 0 then
        new("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -4, 0, 26),
            Font = Enum.Font.GothamMedium,
            Text = "Tidak ada pemain lain di server",
            TextColor3 = CFG.TXT_DIM,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 1,
            ZIndex = 7,
        }, UI.emotePlayerList)
        return
    end
    for index, player in ipairs(players) do
        local selected = player == EMOTE_SYNC_TARGET
        local button = new("TextButton", {
            Size = UDim2.new(1, -4, 0, 26),
            BackgroundColor3 = selected and CFG.Neon2 or CFG.BGCard,
            BackgroundTransparency = selected and 0.05 or 0.2,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamMedium,
            Text = (selected and "✓  " or "") .. tostring(player.DisplayName) .. "  (@" .. player.Name .. ")",
            TextColor3 = selected and Color3.fromRGB(16, 12, 24) or CFG.TXT,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = true,
            LayoutOrder = index,
            ZIndex = 7,
        }, UI.emotePlayerList)
        corner(button, 6)
        button.MouseButton1Click:Connect(function()
            EMOTE_SYNC_TARGET = player
            EMOTE_SYNC_LAST_NAME = nil
            updateEmoteSyncTargetButton()
            refreshEmoteSyncPlayerList()
            setEmoteStatus("Target sync dipilih: @" .. player.Name .. " · tekan SYNC EMOTE")
        end)
    end
end
local function cycleEmoteSyncTarget()
    local players = getEmoteSyncPlayers()
    if #players == 0 then
        EMOTE_SYNC_TARGET = nil
        updateEmoteSyncTargetButton()
        setEmoteStatus("Tidak ada pemain lain untuk dijadikan target sync")
        return
    end
    local currentIndex = table.find(players, EMOTE_SYNC_TARGET) or 0
    EMOTE_SYNC_TARGET = players[(currentIndex % #players) + 1]
    EMOTE_SYNC_LAST_NAME = nil
    updateEmoteSyncTargetButton()
    if refreshEmoteSyncPlayerList then refreshEmoteSyncPlayerList() end
    setEmoteStatus("Target sync dipilih: @" .. EMOTE_SYNC_TARGET.Name .. " · tekan SYNC")
end
local function findPlayingCatalogEmote(player)
    local character = player and player.Character
    local humanoid = getHum(character)
    if not humanoid or humanoid.Health <= 0 then return nil, nil, nil end
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then return nil, nil, nil end
    local okTracks, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
    if not okTracks or type(tracks) ~= "table" then return nil, nil, nil end
    local bestName, bestTrack, bestAnimationId, bestScore = nil, nil, nil, -math.huge
    for _, candidate in ipairs(tracks) do
        local okPlaying, playing = pcall(function() return candidate.IsPlaying end)
        if okPlaying and playing then
            local okAnimation, animation = pcall(function() return candidate.Animation end)
            if okAnimation and animation then
                local id = normalizeAnimationAssetId(animation.AnimationId)
                local catalogName = id and EMOTE_ID_TO_NAME[tostring(tonumber(id) or id)]
                local priority, weight = 0, 0
                pcall(function() priority = candidate.Priority.Value end)
                pcall(function() weight = candidate.WeightCurrent end)
                -- Emote/action tracks usually use Action or higher. Known catalog IDs
                -- remain eligible at any priority to preserve compatibility.
                if id and (catalogName or priority >= Enum.AnimationPriority.Action.Value) then
                    local score = priority * 10 + weight
                    if catalogName then score = score + 10000 end
                    if score > bestScore then
                        bestName = catalogName or ("Animasi target #" .. tostring(id))
                        bestTrack = candidate
                        bestAnimationId = id
                        bestScore = score
                    end
                end
            end
        end
    end
    return bestName, bestTrack, bestAnimationId
end
-- ═══════════════ SYNC KE AKU (MULTI-SELECT) — IMPLEMENTASI v1.0.27 ═══════════════
-- Fitur ini menggantikan mekanisme relay sentinel v1.0.26 yang ternyata tidak
-- replicate dari client-side executor. Sekarang: pengguna memilih beberapa
-- pemain lain, lalu menekan tombol SYNC KE AKU. Script me-load animasi yang
-- sedang dimainkan pengguna ke Animator karakter pemain lain DI CLIENT INI.
-- Efeknya hanya muncul di layar pengguna script (client-side), tidak terlihat
-- oleh server / pemain lain yang tidak memakai script — sesuai kesepakatan.
-- Saat pengguna berganti emote, semua yang terpilih otomatis ikut berganti.
-- Saat pengguna STOP / bergerak / karakter reset, replay di semua target
-- otomatis berhenti dan dibersihkan.

-- Ambil emote "utama" yang sedang dimainkan pengguna (bukan sentinel, bukan
-- idle/walk bawaan). Mengembalikan { name, id, track } atau nil.
local function syncakuGetMyActiveEmote()
    local char = myChar()
    local hum = getHum(char)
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
                if id then
                    local catalogName = EMOTE_ID_TO_NAME[tostring(tonumber(id) or id)]
                    local priority = 0
                    pcall(function() priority = tr.Priority.Value end)
                    -- Hanya emote katalog dikenal atau animasi Action+ (bukan idle/walk)
                    if catalogName or priority >= Enum.AnimationPriority.Action.Value then
                        local score = priority * 10
                        if catalogName then score = score + 10000 end
                        if score > bestScore then
                            bestScore = score
                            best = { name = catalogName or ("Animasi #" .. tostring(id)), id = id, track = tr }
                        end
                    end
                end
            end
        end
    end
    return best
end

-- Hapus replay pada satu pemain (stop track lokal yang kita load ke mereka).
local function syncakuClearOne(player)
    local st = SYNCAKU_APPLIED[player]
    if st then
        pcall(function() st.track:Stop(0.1) end)
        pcall(function() st.track:Destroy() end)
        pcall(function() st.anim:Destroy() end)
    end
    SYNCAKU_APPLIED[player] = nil
end

syncakuClearApplied = function()
    for player in pairs(SYNCAKU_APPLIED) do
        syncakuClearOne(player)
    end
    SYNCAKU_APPLIED = {}
    SYNCAKU_LAST_SOURCE = nil
end

syncakuStopAll = function()
    syncakuClearApplied()
    SYNCAKU_USER_ACTIVE = false
    if refreshSyncakuButton then refreshSyncakuButton() end
end

-- Load satu animasi ke karakter pemain lain (client-side). Return track atau nil.
local function syncakuLoadToTarget(player, animId, looped)
    local character = player and player.Character
    local hum = getHum(character)
    if not hum or hum.Health <= 0 then return nil, nil end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = hum
    end
    local animation = Instance.new("Animation")
    animation.Name = "CAMERA_SYNCAKU_REPLAY"
    animation.AnimationId = "rbxassetid://" .. tostring(animId)
    local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
    if (not ok or not track) then
        ok, track = pcall(function() return hum:LoadAnimation(animation) end)
    end
    if not ok or not track then
        pcall(function() animation:Destroy() end)
        return nil, nil
    end
    return track, animation
end

-- Apply emote kita saat ini ke SEMUA pemain terpilih. Jika emote kita sama
-- dengan yang sudah di-apply ke seseorang, lewati (hindari restart). Jika
-- berbeda, stop yang lama lalu play yang baru.
syncakuApplyToSelected = function()
    local my = syncakuGetMyActiveEmote()
    if not my then
        -- Tidak ada emote aktif -> berhenti semua replay
        syncakuClearApplied()
        SYNCAKU_LAST_SOURCE = nil
        return
    end
    local looped = false
    pcall(function() looped = my.track.Looped end)
    local source = { name = my.name, id = my.id, loop = looped }
    local changed = (not SYNCAKU_LAST_SOURCE)
        or (SYNCAKU_LAST_SOURCE.id ~= source.id)
        or (SYNCAKU_LAST_SOURCE.loop ~= source.loop)
    if not changed then
        -- Mungkin pemain terpilih bertambah/berkurang -> apply hanya yang baru
        for player in pairs(SYNCAKU_SELECTED) do
            if not SYNCAKU_APPLIED[player] and player.Parent == Players and player ~= LP then
                local track, anim = syncakuLoadToTarget(player, my.id, looped)
                if track then
                    pcall(function() track.Priority = Enum.AnimationPriority.Action4 end)
                    pcall(function() track.Looped = looped end)
                    local ok = pcall(function() track:Play(0.12, 1, 1) end)
                    if ok then
                        SYNCAKU_APPLIED[player] = { track = track, anim = anim }
                    else
                        pcall(function() track:Destroy() end)
                        pcall(function() anim:Destroy() end)
                    end
                end
            end
        end
        return
    end
    -- Emote berganti: stop semua lama, lalu play baru ke semua terpilih
    syncakuClearApplied()
    SYNCAKU_LAST_SOURCE = source
    for player in pairs(SYNCAKU_SELECTED) do
        if player.Parent == Players and player ~= LP then
            local track, anim = syncakuLoadToTarget(player, my.id, looped)
            if track then
                pcall(function() track.Priority = Enum.AnimationPriority.Action4 end)
                pcall(function() track.Looped = looped end)
                local ok = pcall(function() track:Play(0.12, 1, 1) end)
                if ok then
                    SYNCAKU_APPLIED[player] = { track = track, anim = anim }
                else
                    pcall(function() track:Destroy() end)
                    pcall(function() anim:Destroy() end)
                end
            end
        end
    end
end

-- Toggle pilihan pemain (klik nama di daftar). Tidak langsung apply; apply
-- terjadi saat user tekan tombol SYNC KE AKU (atau saat emote kita berganti).
toggleSyncakuSelect = function(player)
    if not player or player == LP or player.Parent ~= Players then return end
    if SYNCAKU_SELECTED[player] then
        SYNCAKU_SELECTED[player] = nil
        syncakuClearOne(player)
        setEmoteStatus("SYNC KE AKU · lepas @" .. player.Name)
    else
        SYNCAKU_SELECTED[player] = true
        setEmoteStatus("SYNC KE AKU · pilih @" .. player.Name .. " · tekan SYNC KE AKU untuk mulai")
    end
    if syncakuRefreshList then syncakuRefreshList() end
    if refreshSyncakuButton then refreshSyncakuButton() end
end

refreshSyncakuButton = function()
    if UI.syncakuApplyBtn then
        local n = 0
        for _ in pairs(SYNCAKU_SELECTED) do n = n + 1 end
        if SYNCAKU_USER_ACTIVE then
            UI.syncakuApplyBtn.Text = "STOP SYNC KE AKU  ·  " .. n .. " TERPILIH"
            UI.syncakuApplyBtn.TextColor3 = CFG.Neon1
            local st = UI.syncakuApplyBtn:FindFirstChildOfClass("UIStroke")
            if st then st.Color = CFG.Neon1; st.Transparency = 0.1 end
        else
            UI.syncakuApplyBtn.Text = "SYNC KE AKU  ·  " .. n .. " TERPILIH"
            UI.syncakuApplyBtn.TextColor3 = n > 0 and CFG.TXT or CFG.TXT_DIM
            local st = UI.syncakuApplyBtn:FindFirstChildOfClass("UIStroke")
            if st then st.Color = n > 0 and CFG.Neon2 or CFG.TXT_DIM; st.Transparency = n > 0 and 0.2 or 0.65 end
        end
    end
end

-- Tombol utama: aktifkan/nonaktifkan mode apply.
-- Saat ON, apply berjalan tiap Heartbeat (di blok sync berkelanjutan) untuk
-- mengikuti perubahan emote pengguna secara real-time.
local function syncakuApplyToggle()
    if SYNCAKU_USER_ACTIVE then
        syncakuStopAll()
        setEmoteStatus("SYNC KE AKU · OFF — replay dihentikan")
        return
    end
    local n = 0
    for _ in pairs(SYNCAKU_SELECTED) do n = n + 1 end
    if n == 0 then
        setEmoteStatus("Pilih minimal 1 pemain di daftar SYNC KE AKU")
        return
    end
    SYNCAKU_USER_ACTIVE = true
    syncakuApplyToSelected()
    refreshSyncakuButton()
    setEmoteStatus("SYNC KE AKU · ON — " .. n .. " pemain mengikuti emote-mu (visual hanya di layarmu)")
end
UI_syncakuApplyToggle = syncakuApplyToggle

local function syncEmoteFromSelectedPlayer()
    if EMOTE_SYNC_ENABLED then
        EMOTE_SYNC_ENABLED = false
        EMOTE_SYNC_LAST_NAME = nil
        if updateEmoteSyncButton then updateEmoteSyncButton() end
        setEmoteStatus("Sync otomatis OFF; emote lokal tetap berjalan sampai STOP atau bergerak")
        return
    end
    local target = EMOTE_SYNC_TARGET
    if not target or target.Parent ~= Players then
        setEmoteStatus("Pilih pemain target terlebih dahulu")
        return
    end
    local name, targetTrack, animationId = findPlayingCatalogEmote(target)
    if not name or not targetTrack or not animationId then
        setEmoteStatus("@" .. target.Name .. " belum memainkan emote/animasi aksi yang bisa disinkronkan")
        return
    end
    local syncData = { timePosition = 0, speed = 1, capturedAt = os.clock(), animationId = animationId }
    pcall(function() syncData.timePosition = targetTrack.TimePosition end)
    pcall(function() syncData.speed = targetTrack.Speed end)
    EMOTE_SYNC_ENABLED = true
    EMOTE_SYNC_LAST_NAME = name
    if playSingleEmote(name, syncData, "sync") then
        setEmoteStatus("SYNC LIVE @" .. target.Name .. " · mengikuti emote baru; jika target berhenti, emote lokal tetap loop sampai Anda bergerak atau STOP")
    else
        EMOTE_SYNC_ENABLED = false
        EMOTE_SYNC_LAST_NAME = nil
        if updateEmoteSyncButton then updateEmoteSyncButton() end
    end
end
UI.emoteSyncPickBtn.MouseButton1Click:Connect(cycleEmoteSyncTarget)
UI.emoteSyncBtn.MouseButton1Click:Connect(syncEmoteFromSelectedPlayer)
if updateEmoteSyncButton then updateEmoteSyncButton() end
if refreshEmoteSyncPlayerList then refreshEmoteSyncPlayerList() end
updateEmoteSyncTargetButton()
UI.emoteSearch:GetPropertyChangedSignal("Text"):Connect(function()
    refreshEmoteList(true)
end)
UI.emoteLoopBtn.MouseButton1Click:Connect(function()
    EMOTE_LOOP = not EMOTE_LOOP
    UI.emoteLoopBtn.Text = EMOTE_LOOP and "LOOP PILIHAN · ON" or "LOOP PILIHAN · OFF"
    UI.emoteLoopBtn.BackgroundColor3 = EMOTE_LOOP and CFG.Neon1 or CFG.BGCard
    UI.emoteLoopBtn.TextColor3 = EMOTE_LOOP and Color3.fromRGB(12, 12, 20) or CFG.TXT
    if EMOTE_ACTIVE_TRACK then
        pcall(function() EMOTE_ACTIVE_TRACK.Looped = EMOTE_ACTIVE_SYNC or (EMOTE_ACTIVE_SOURCE ~= "auto" and EMOTE_LOOP) end)
    end
end)
UI.emoteStopBtn.MouseButton1Click:Connect(function()
    EMOTE_SYNC_ENABLED = false
    EMOTE_SYNC_LAST_NAME = nil
    EMOTE_MANUAL_OVERRIDE = true
    if updateEmoteSyncButton then updateEmoteSyncButton() end
    stopSingleEmote("dihentikan manual")
end)
UI.emotePrev.MouseButton1Click:Connect(function()
    EMOTE_PAGE = math.max(1, EMOTE_PAGE - 1)
    refreshEmoteList(false)
end)
UI.emoteNext.MouseButton1Click:Connect(function()
    EMOTE_PAGE = EMOTE_PAGE + 1
    refreshEmoteList(false)
end)
refreshEmoteList(true)

-- ═══════════════ TAB BAR + LOGIKA TAB ═══════════════
UI.tabBtns = {}
local tabDefs = {
{ id = "CAM",      f = UI.tabCAM },
{ id = "TARGET",   f = UI.tabTARGET },
{ id = "EMOTE",    f = UI.tabEMOTE },
{ id = "TAMPILAN", f = UI.tabTAMPILAN },
{ id = "SISTEM",   f = UI.tabSISTEM },
}
local activeTab = "CAM"
local function switchTab(id)
activeTab = id
for _, td in ipairs(tabDefs) do
td.f.Visible = (td.id == id)
local tb = UI.tabBtns[td.id]
if tb then
tb.grad.Enabled = (td.id == id)
tb.txt.TextColor3 = (td.id == id) and Color3.fromRGB(12, 12, 20) or CFG.TXT_DIM
tb.st.Transparency = (td.id == id) and 0.15 or 0.65
end
end
if id == "TARGET" then
refreshTargetList()
elseif id == "EMOTE" then
refreshEmoteList(false)
end
end
for i, td in ipairs(tabDefs) do
local shortLabel = ({
    CAM = "CAM",
    TARGET = "TARGET",
    EMOTE = "EMOTE",
    TAMPILAN = "TAMPIL",
    SISTEM = "SISTEM",
})[td.id] or td.id
local b = new("TextButton", {
Size = UDim2.new(0, 60, 0, 28),
BackgroundColor3 = CFG.BGCard,
BackgroundTransparency = 0.2,
BorderSizePixel = 0,
Font = Enum.Font.GothamBold,
Text = shortLabel,
TextColor3 = CFG.TXT_DIM,
TextSize = 8,
AutoButtonColor = true,
LayoutOrder = i,
ZIndex = 6,
}, UI.tabs)
corner(b, 999)
local st = stroke(b, CFG.Neon1, 1, 0.65)
local g = grad(b, CFG.Neon1, CFG.Neon2, 0)
g.Enabled = false
UI.tabBtns[td.id] = { btn = b, grad = g, st = st, txt = b }
b.MouseButton1Click:Connect(function()
switchTab(td.id)
end)
end
switchTab("CAM")
-- ═══════════════ REFRESH UI MODE ═══════════════
function refreshModeUI()
for id, mb in pairs(UI.modeBtns) do
local active = (S.mode == id)
mb.grad.Enabled = active
mb.txt.TextColor3 = active and Color3.fromRGB(12, 12, 20) or CFG.TXT
mb.st.Transparency = active and 0.1 or 0.55
end
end
-- ═══════════════ TOMBOL LIPAT PANEL ═══════════════
do
local minimized = false
UI.minBtn.MouseButton1Click:Connect(function()
minimized = not minimized
UI.body.Visible = not minimized
UI.tabs.Visible = not minimized
UI.foot.Visible = not minimized
UI.panel.Size = minimized and UDim2.new(0, 340, 0, 58) or UDim2.new(0, 340, 0, 430)
UI.minBtn.Text = minimized and "+" or "–"
end)
end
-- ═══════════════ DRAG PANEL (HEADER) ═══════════════
do
local dragging = false
local dragStart, startPos
UI.head.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = true
dragStart = input.Position
startPos = UI.panel.Position
end
end)
table.insert(CONNS, UserInputService.InputChanged:Connect(function(input)
if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
local d = input.Position - dragStart
UI.panel.Position = UDim2.new(
startPos.X.Scale, startPos.X.Offset + d.X,
startPos.Y.Scale, startPos.Y.Offset + d.Y
)
end
end))
table.insert(CONNS, UserInputService.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = false
end
end))
end
-- ═══════════════ NOTIFIKASI ═══════════════
function notify(text, dur)
end
-- ═══════════════ VISIBILITAS UI ═══════════════
function applyUIVisibility()
local vis = not S.uiHidden
UI.panel.Visible = vis and S.panelOpen
UI.notifBox.Visible = vis
end
function togglePanel()
S.panelOpen = not S.panelOpen
UI.panel.Visible = S.panelOpen and not S.uiHidden
end
function toggleHideUI()
S.uiHidden = not S.uiHidden
applyUIVisibility()
end
-- ═══════════════ FLASH & LETTERBOX ═══════════════
function flash()
UI.flash.BackgroundTransparency = 0.9
TweenService:Create(UI.flash, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
end
function applyLetterbox()
local modeOn = (S.mode ~= "NONE")
local on = modeOn and CFG.Letterbox
local target = on and 58 or 0
local color = CFG.FrameColor or Color3.fromRGB(65, 155, 235)
local light = color:Lerp(Color3.new(1, 1, 1), 0.48)
local railDark = Color3.fromRGB(8, 19, 33)
local railLight = Color3.fromRGB(22, 46, 70)
UI.lbT.BackgroundColor3 = railDark
UI.lbB.BackgroundColor3 = railDark
if UI.lbTGradient then UI.lbTGradient.Color = ColorSequence.new(railDark, railLight) end
if UI.lbBGradient then UI.lbBGradient.Color = ColorSequence.new(railDark, railLight) end
for _, accent in ipairs(UI.frameAccents or {}) do
    if accent and accent.Parent then accent.BackgroundColor3 = color end
end
if UI.lbTEdge then UI.lbTEdge.BackgroundColor3 = color:Lerp(Color3.new(1, 1, 1), 0.72) end
if UI.lbBEdge then UI.lbBEdge.BackgroundColor3 = color:Lerp(Color3.new(1, 1, 1), 0.72) end
local tw = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
TweenService:Create(UI.lbT, tw, { Size = UDim2.new(1, 0, 0, target) }):Play()
TweenService:Create(UI.lbB, tw, { Size = UDim2.new(1, 0, 0, target) }):Play()
end
-- ═══════════════ CHIP STATUS ═══════════════
function updateChip()
return
end
-- ═══════════════ KARAKTER LEPAS KENDALI v1.0.16 (FIX) ═══════════════
-- v1.0.16: karakter tidak bisa kontrol WASD/Space, tapi kamera FREE CAM tetap bisa
-- Solusi: set WalkSpeed=0 + JumpPower=0 (bukan BindActionAtPriority)
BEKU = {
on = false,
char = nil,
saved = nil,
}

local function bekukanKarakter()
local c = myChar()
if not (c and c.Parent) then return end
if BEKU.on and BEKU.char == c then return end
if BEKU.on then
BEKU.on = false
end

local hrp = getRoot(c)
if not hrp then return end
local hum = getHum(c)

BEKU.on = true
BEKU.char = c

-- Simpan nilai asli
if hum then
BEKU.saved = {
Walk = hum.WalkSpeed,
Jump = hum.UseJumpPower and hum.JumpPower or hum.JumpHeight,
UseJP = hum.UseJumpPower,
Rot = hum.AutoRotate,
}
-- Set ke 0: karakter tidak bisa jalan/lompat
hum.WalkSpeed = 0
hum.AutoRotate = false
if hum.UseJumpPower then
hum.JumpPower = 0
else
hum.JumpHeight = 0
end
end

-- TIDAK anchor karakter (bisa naik kendaraan)
-- TIDAK disable animasi (animasi tetap jalan)
-- TIDAK freeze tracks (animasi tetap normal)
-- TIDAK pakai BindActionAtPriority (kamera FREE CAM tetap bisa WASD/Space)
end

local function lebaskanKarakter()
if not BEKU.on then return end
BEKU.on = false

local c = myChar()
local hrp = getRoot(c)
local hum = getHum(c)

if BEKU.char == c and hum and BEKU.saved then
pcall(function()
hum.WalkSpeed = BEKU.saved.Walk
hum.AutoRotate = BEKU.saved.Rot
if BEKU.saved.UseJP then
hum.JumpPower = BEKU.saved.Jump
else
hum.JumpHeight = BEKU.saved.Jump
end
end)
end

BEKU.saved = nil
BEKU.char = nil
end

local function hitungBeku()
if S.gerakMode == "GERAK" then
return false
end
if S.gerakMode == "BEKU" then
return true
end
return false
end

function setAnchorState()
if unloadDone then return end
local want = hitungBeku()
if want then
bekukanKarakter()
elseif BEKU.on then
lebaskanKarakter()
end

if UI.gerakBtn then
UI.gerakBtn.Text = BEKU.on and "P · GERAK ⇄ LEPAS KENDALI · KARAKTER: LEPAS KENDALI" or "P · GERAK ⇄ LEPAS KENDALI · KARAKTER: GERAK"
end
end

function toggleGerak()
S.gerakMode = (BEKU.on or hitungBeku()) and "GERAK" or "BEKU"
setAnchorState()
end
-- ═══════════════ SUBJEK (TARGET) ═══════════════
function findNearestPlayer()
local origin = workspace.CurrentCamera.CFrame.Position
local best, bd
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= LP then
local c = pl.Character
local r = getRoot(c)
local h = c and getHum(c) or nil
if r and h and h.Health > 0 then
local d = (r.Position - origin).Magnitude
if not bd or d < bd then
best, bd = pl, d
end
end
end
end
return best, bd
end
local function aliveCharOf(pl)
if pl and pl.Parent then
local c = pl.Character
local h = c and getHum(c) or nil
if c and c.Parent and h and h.Health > 0 then
return c
end
end
return nil
end
function getSubjectChar()
if S.locked and S.lockPlayer == LP then
return aliveCharOf(LP) or myChar()
end
if S.locked then
local c = aliveCharOf(S.lockPlayer)
if c then
return c
end
end
local c = aliveCharOf(S.selected)
if c then
return c
end
local best = findNearestPlayer()
if best then
return best.Character
end
return myChar()
end
function toggleLock()
if not S.master then return end
if S.locked then
S.locked = false
S.lockPlayer = nil
updateChip()
refreshTargetList()
if UI.updateLockBtn then UI.updateLockBtn() end
return
end
local best, bd = findNearestPlayer()
if not best then return end
S.locked = true
S.lockMode = "TERDEKAT"
S.lockPlayer = best
S.selected = best
updateChip()
refreshTargetList()
if UI.updateLockBtn then UI.updateLockBtn() end
end
function lockAutoToggle()
if not S.master then return end
if S.locked and S.lockMode == "AUTO" then
S.locked = false
S.lockPlayer = nil
updateChip()
refreshTargetList()
if UI.updateLockBtn then UI.updateLockBtn() end
return
end
local best = findNearestPlayer()
if not best then return end
S.locked = true
S.lockMode = "AUTO"
S.lockPlayer = best
S.selected = best
updateChip()
refreshTargetList()
if UI.updateLockBtn then UI.updateLockBtn() end
end
function lockPick(pl)
if not pl or (pl == LP and S.locked and S.lockPlayer == LP) then
S.locked = false
S.lockPlayer = nil
if S.selected == LP then S.selected = nil end
elseif pl == LP then
S.locked = true
S.lockMode = "SENDIRI"
S.lockPlayer = LP
S.selected = LP
else
S.locked = true
S.lockMode = "PILIH"
S.lockPlayer = pl
S.selected = pl
end
updateChip()
refreshTargetList()
if UI.updateLockBtn then UI.updateLockBtn() end
end
function updateLockBtn()
if UI.lockBtn then
if S.locked and S.lockPlayer then
UI.lockBtn.Text = "T · UNLOCK (" .. (S.lockPlayer == LP and "KARAKTER SENDIRI" or S.lockPlayer.Name) .. ")"
UI.lockBtn.TextColor3 = CFG.Neon2
else
UI.lockBtn.Text = "T · LOCK TERDEKAT DARI KAMERA / UNLOCK"
UI.lockBtn.TextColor3 = CFG.TXT
end
end
if UI.autoBtn then
local on = S.locked and S.lockMode == "AUTO"
local nm = (on and S.lockPlayer) and S.lockPlayer.Name or ""
UI.autoBtn.Text = on and ("AUTO LOCK · ON → " .. nm) or "AUTO LOCK · OFF"
UI.autoBtn.TextColor3 = on and CFG.Neon1 or CFG.TXT
local st = UI.autoBtn:FindFirstChildOfClass("UIStroke")
if st then st.Transparency = on and 0.1 or 0.55 end
end
if UI.selfLockBtn then
local on = S.locked and S.lockPlayer == LP
UI.selfLockBtn.Text = on and "◉ LOCK KARAKTER SENDIRI · ON" or "◉ LOCK KARAKTER SENDIRI"
UI.selfLockBtn.TextColor3 = on and CFG.Neon1 or CFG.TXT
local st2 = UI.selfLockBtn:FindFirstChildOfClass("UIStroke")
if st2 then st2.Transparency = on and 0.1 or 0.55 end
end
end
UI.updateLockBtn = updateLockBtn
function refreshTargetList()
if not UI.tList then return end
for _, ch in ipairs(UI.tList:GetChildren()) do
if ch:IsA("TextButton") then ch:Destroy() end
end
local myRoot = getRoot(myChar())
local origin = myRoot and myRoot.Position or workspace.CurrentCamera.CFrame.Position
local rows = {}
for _, pl in ipairs(Players:GetPlayers()) do
local r = getRoot(pl.Character)
local d = r and math.floor((r.Position - origin).Magnitude) or -1
table.insert(rows, { pl = pl, d = d })
end
table.sort(rows, function(a, b)
if a.pl == LP then return false end
if b.pl == LP then return true end
if a.d < 0 then return false end
if b.d < 0 then return true end
return a.d < b.d
end)
for i, row in ipairs(rows) do
local isLock = (S.locked and S.lockPlayer == row.pl)
local isSel = isLock or (S.selected == row.pl)
local label = row.pl == LP and (row.pl.Name .. "  (kamu)") or row.pl.Name
if isLock then label = "● " .. label end
local distTxt = row.d >= 0 and (row.d .. "m") or "-"
local b = new("TextButton", {
Size = UDim2.new(1, 0, 0, 26),
BackgroundColor3 = isSel and CFG.BG or CFG.BGCard,
BackgroundTransparency = isSel and 0.05 or 0.3,
BorderSizePixel = 0,
Font = Enum.Font.GothamBold,
Text = "",
TextSize = 11,
AutoButtonColor = true,
LayoutOrder = i,
ZIndex = 7,
}, UI.tList)
corner(b, 8)
local st = stroke(b, isSel and CFG.Neon1 or CFG.Neon2, 1, isSel and 0.15 or 0.8)
new("TextLabel", {
BackgroundTransparency = 1,
Size = UDim2.new(0.62, 0, 1, 0),
Position = UDim2.new(0, 10, 0, 0),
Font = Enum.Font.GothamBold,
Text = label,
TextColor3 = isSel and CFG.Neon1 or CFG.TXT,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 7,
}, b)
new("TextLabel", {
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(1, 0),
Size = UDim2.new(0.3, 0, 1, 0),
Position = UDim2.new(1, -10, 0, 0),
Font = Enum.Font.GothamBold,
Text = distTxt,
TextColor3 = CFG.TXT_DIM,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Right,
ZIndex = 7,
}, b)
b.MouseButton1Click:Connect(function()
lockPick(row.pl)
end)
end
end
-- ═══════════════ TELEPORT (C) ═══════════════
function doTeleport()
if not S.master then return end
local char = myChar()
local hum, hrp = getHum(char), getRoot(char)
if not (hum and hrp) then return end
local cam = workspace.CurrentCamera
local d = math.clamp(CFG.TeleDist, 0, 30)
local pos = (cam.CFrame * CFrame.new(0, 0, d)).Position
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local exclude = {}
for _, pl in ipairs(Players:GetPlayers()) do
if pl.Character then table.insert(exclude, pl.Character) end
end
params.FilterDescendantsInstances = exclude
local ray = workspace:Raycast(pos + Vector3.new(0, 40, 0), Vector3.new(0, -240, 0), params)
local y
if ray then
local lift
if hum.RigType == Enum.HumanoidRigType.R6 then
lift = 3.1
else
lift = (hum.HipHeight or 2) + hrp.Size.Y * 0.5 + 0.1
end
y = ray.Position.Y + lift
else
y = pos.Y
end
local look = cam.CFrame.LookVector
local yaw = math.deg(math.atan2(-look.X, -look.Z))
flash()
char:PivotTo(CFrame.new(pos.X, y, pos.Z) * CFrame.fromOrientation(0, math.rad(yaw), 0))
task.delay(0.15, function()
setAnchorState()
end)
end
-- ═══════════════ CAHAYA AUTO (TANPA MENGUBAH WAKTU SERVER) ═══════════════
-- Siang: apa adanya (tanpa efek). Malam: FLOOD-FILL cahaya via Lighting.Ambient /
-- OutdoorAmbient / Brightness + GlobalShadows=false -> terang kayak siang, ga ada
-- gelap/hitam, TAPI BUKAN putih (post-process tak diangkat -> ga wash/bleach).
-- ClockTime tak diubah = tetap malam. Snapshot nilai asli Lighting dipulihkan pas siang/off.
local AUTO_LIGHT_SNAP = nil
local AUTO_LIGHT_IS_DAY = nil
local MALAM_AMBIENT = Color3.fromRGB(200, 200, 210)
local MALAM_OUTDOOR = Color3.fromRGB(200, 200, 210)
local MALAM_BRIGHTNESS = 3
local function waktuSiang()
local t = Lighting.ClockTime
-- [06:00, 18:00) dianggap pagi/siang/sore; tidak mengubah pencahayaan.
return t >= 6 and t < 18
end
local function terapkanMalam()
if not AUTO_LIGHT_SNAP then
AUTO_LIGHT_SNAP = {
Ambient = Lighting.Ambient,
OutdoorAmbient = Lighting.OutdoorAmbient,
Brightness = Lighting.Brightness,
GlobalShadows = Lighting.GlobalShadows,
}
end
Lighting.Ambient = MALAM_AMBIENT
Lighting.OutdoorAmbient = MALAM_OUTDOOR
Lighting.Brightness = MALAM_BRIGHTNESS
Lighting.GlobalShadows = false
end
local function pulihkanLighting()
if AUTO_LIGHT_SNAP then
Lighting.Ambient = AUTO_LIGHT_SNAP.Ambient
Lighting.OutdoorAmbient = AUTO_LIGHT_SNAP.OutdoorAmbient
Lighting.Brightness = AUTO_LIGHT_SNAP.Brightness
Lighting.GlobalShadows = AUTO_LIGHT_SNAP.GlobalShadows
AUTO_LIGHT_SNAP = nil
end
end
local function updateAutoLight()
if not S.lightOn then return end
local isDay = waktuSiang()
if AUTO_LIGHT_IS_DAY == isDay then return end
AUTO_LIGHT_IS_DAY = isDay
if isDay then
pulihkanLighting()
else
terapkanMalam()
end
end
function matikanCahaya(silent)
if not S.lightOn and not S.lightConn and not AUTO_LIGHT_SNAP then return end
S.lightOn = false
if S.lightConn then
pcall(function() S.lightConn:Disconnect() end)
S.lightConn = nil
end
pulihkanLighting()
AUTO_LIGHT_IS_DAY = nil
if UI.waktuBtn then UI.waktuBtn.Text = "T · CAHAYA AUTO · OFF" end
if not silent then updateChip() end
end
function toggleCahaya()
if S.lightOn then
matikanCahaya(false)
return
end
S.lightOn = true
S.lightPernahAktif = true
local stale = Lighting:FindFirstChild("CAMERA_AUTO_LIGHT")
if stale then pcall(function() stale:Destroy() end) end
AUTO_LIGHT_IS_DAY = nil
updateAutoLight()
S.lightConn = Lighting:GetPropertyChangedSignal("ClockTime"):Connect(updateAutoLight)
if UI.waktuBtn then UI.waktuBtn.Text = "T · CAHAYA AUTO · ON" end
updateChip()
end
-- ═══════════════ KE KARAKTER UTAMA ═══════════════
function goToSelf()
if S.mode ~= "FREE" and S.mode ~= "PRO" then return end
local root = getRoot(myChar())
if not root then return end
local head = root.Position + Vector3.new(0, 1.5, 0)
if S.mode == "FREE" then
local look = CFrame.fromOrientation(S.pitch, S.yaw, 0).LookVector
local f = Vector3.new(look.X, 0, look.Z)
if f.Magnitude > 0.05 then
f = f.Unit
else
f = Vector3.new(0, 0, -1)
end
local destPos = head - f * CFG.SelfFlyDist + Vector3.new(0, CFG.SelfFlyHeight, 0)
local dir = head - destPos
local toYaw = math.atan2(-dir.X, -dir.Z)
local toPitch = math.clamp(math.asin(math.clamp(dir.Unit.Y, -1, 1)), -1.45, 1.45)
local dist = (destPos - S.freePos).Magnitude
S.fly = {
t = 0,
dur = math.clamp(0.6 + dist / 150, 0.6, 2.4),
fromPos = S.freePos,
toPos = destPos,
fromYaw = S.yaw,
toYaw = toYaw,
fromPitch = S.pitch,
toPitch = toPitch,
}
S.freeVel = Vector3.new(0, 0, 0)
S.aimY = nil
else
local dist = (head - (S.proPivot or head)).Magnitude
S.proGlide = {
t = 0,
dur = math.clamp(0.5 + dist / 120, 0.5, 2.0),
fromPivot = S.proPivot or head,
}
end
flash()
end
-- ═══════════════ RESET SCRIPT ═══════════════
function resetScript()
S.gerakMode = nil
if S.mode ~= "NONE" then setMode("NONE") end
setAnchorState()
matikanCahaya(true)
S.locked = false
S.lockPlayer = nil
S.selected = nil
S.cine.manualShots = {}
CFG.Speed = 45
CFG.FOV = 70
CFG.TeleDist = 7
if UI.speedSlider then UI.speedSlider.Set(45) end
if UI.fovSlider then UI.fovSlider.Set(70) end
if UI.teleSlider then UI.teleSlider.Set(7) end
CFG.CineFovMin = 30
CFG.CineFovMax = 70
if UI.fovMinSlider then UI.fovMinSlider.Set(30) end
if UI.fovMaxSlider then UI.fovMaxSlider.Set(70) end
CFG.CineTempo = 5.5
if UI.tempoSlider then UI.tempoSlider.Set(5.5) end
if UI.tg.Stab then UI.tg.Stab.Set(true) end
if UI.tg.Letterbox then UI.tg.Letterbox.Set(true) end
if UI.tg.AutoIdleEmote then UI.tg.AutoIdleEmote.Set(true) end
if UI.tg.AntiClip then UI.tg.AntiClip.Set(true) end
if UI.tg.LensPool then UI.tg.LensPool.Set(true) end
if UI.tg.FarShots then UI.tg.FarShots.Set(true) end
if UI.tg.BlurFoto then UI.tg.BlurFoto.Set(false) end
S.foto.focus = 14
S.foto.blur = 65
if UI.fokusSlider then UI.fokusSlider.Set(14) end
if UI.blurSlider then UI.blurSlider.Set(65) end
-- v1.0.27: matikan SYNC KE AKU saat reset.
if syncakuStopAll then syncakuStopAll() end
SYNCAKU_SELECTED = {}
if syncakuRefreshList then syncakuRefreshList() end
updateChip()
refreshTargetList()
if UI.updateLockBtn then UI.updateLockBtn() end
if refreshShotList then refreshShotList() end
flash()
end
-- ═══════════════ BLUR DOF ═══════════════
function applyDof(dt)
-- v1.0.17: auto-aktifkan blur DOF saat ada LOCK (F) atau toggle manual
local wantDof = S.foto.dof or (CFG.DofAuto and S.locked and S.lockPlayer ~= nil and S.mode ~= "NONE")
if wantDof then
DOF.Enabled = true
local want = S.foto.focus
-- Fokus ke kepala target bila ada; fallback UpperTorso -> root -> slider
local subj = getSubjectChar()
local focusPart = subj and (subj:FindFirstChild("Head") or subj:FindFirstChild("UpperTorso") or getRoot(subj)) or nil
if focusPart then
want = (Camera.CFrame.Position - focusPart.Position).Magnitude
end
if not S.fotoFocus then S.fotoFocus = want end
S.fotoFocus = S.fotoFocus + (want - S.fotoFocus) * (1 - math.exp(-(dt or 0.016) * (CFG.DofFocusLerp or 14)))
DOF.FocusDistance = S.fotoFocus
DOF.InFocusRadius = (CFG.DofRadiusBase or 2) + S.foto.blur * (CFG.DofRadiusBlurScale or 0.02)
DOF.FarIntensity  = 0.15 + (S.foto.blur / 100) * (CFG.DofFarMax or 0.95)
DOF.NearIntensity = (S.foto.blur / 100) * (CFG.DofNearMax or 0.6)
elseif S.mode == "CINE" and (S.cine.dofK or 0) > 0.02 then
DOF.Enabled = true
DOF.FocusDistance = S.cine.focusDist or 10
DOF.InFocusRadius = 7
DOF.FarIntensity = 0.22 + 0.25 * S.cine.dofK
DOF.NearIntensity = 0
else
DOF.Enabled = false
end
end
-- ═══════════════ KAMERA ANTI-TEMBOSS ═══════════════
local camRay = RaycastParams.new()
camRay.FilterType = Enum.RaycastFilterType.Exclude
camRay.FilterDescendantsInstances = { workspace.CurrentCamera }
camRay.IgnoreWater = true
local CLIP_SAFE = 0.4
local lastFreePos = nil
function refreshCamFilter()
if unloadDone then return end
local list = { workspace.CurrentCamera }
for _, pl in ipairs(Players:GetPlayers()) do
if pl.Character then table.insert(list, pl.Character) end
end
local myc = myChar()
if myc then
table.insert(list, myc)
local hum = myc:FindFirstChildOfClass("Humanoid")
local seat = hum and hum.SeatPart or nil
if seat then
local veh = seat:FindFirstAncestorOfClass("Model")
if veh then table.insert(list, veh) end
end
end
local subj = getSubjectChar()
if subj and subj.Parent then
table.insert(list, subj)
local shum = subj:FindFirstChildOfClass("Humanoid")
local sseat = shum and shum.SeatPart or nil
if sseat then
local sveh = sseat:FindFirstAncestorOfClass("Model")
if sveh then table.insert(list, sveh) end
end
end
camRay.FilterDescendantsInstances = list
end
local siTembusCache = setmetatable({}, { __mode = "k" })
local function siTembus(inst)
local c = siTembusCache[inst]
if c ~= nil then return c end
local ok = false
if inst and inst:IsA("BasePart") then
local m = inst:FindFirstAncestorOfClass("Model")
local hop = 0
while m and hop < 4 do
if m:FindFirstChildOfClass("Humanoid") or m:FindFirstChildOfClass("VehicleSeat") then
ok = true
break
end
hop = hop + 1
m = m:FindFirstAncestorOfClass("Model")
end
if not ok then
local s = inst.Size
local a, b, cc = s.X, s.Y, s.Z
if a > b then a, b = b, a end
if b > cc then b, cc = cc, b end
if a > b then a, b = b, a end
ok = cc < CFG.CRSmall or b < CFG.CRThin
end
end
siTembusCache[inst] = ok
return ok
end
local function castClear(from, dirUnit, dist)
local origin, remaining = from, dist
for _ = 1, 12 do
local hit = workspace:Raycast(origin, dirUnit * remaining, camRay)
if not hit then return nil end
if hit.Instance.CanCollide and not (CFG.CRPass and siTembus(hit.Instance)) then
return hit
end
local step = (hit.Position - origin).Magnitude + 0.15
origin = hit.Position + dirUnit * 0.15
remaining = remaining - step
if remaining <= 0.2 then return nil end
end
return nil
end
local function castGround(from, dirUnit, dist)
local origin, remaining = from, dist
for _ = 1, 4 do
local hit = workspace:Raycast(origin, dirUnit * remaining, camRay)
if not hit then return nil end
if hit.Instance.CanCollide and hit.Normal.Y > 0.55 then return hit end
local step = (hit.Position - origin).Magnitude + 0.15
origin = hit.Position + dirUnit * 0.15
remaining = remaining - step
if remaining <= 0.2 then return nil end
end
return nil
end
local function groundOnly(prevPos, pos)
if not CFG.AntiClip or not prevPos then return pos end
local v = pos - prevPos
local d = v.Magnitude
if d > 0.05 then
local hit = castGround(prevPos, v.Unit, d)
if hit then
local nd = math.max((hit.Position - prevPos).Magnitude - 0.15, 0.05)
pos = prevPos + v.Unit * nd
end
end
return pos
end
local function floorGuard(pos)
if not CFG.AntiClip then return pos end
local clr = 0.3
local hit = workspace:Raycast(pos, Vector3.new(0, -2.5, 0), camRay)
if hit and hit.Instance.CanCollide and hit.Normal.Y > 0.55 then
if pos.Y - hit.Position.Y < clr then
pos = Vector3.new(pos.X, hit.Position.Y + clr, pos.Z)
end
return pos
end
hit = workspace:Raycast(pos, Vector3.new(0, 3, 0), camRay)
if hit and hit.Instance.CanCollide and hit.Normal.Y < -0.55 then
pos = Vector3.new(pos.X, hit.Position.Y - clr, pos.Z)
end
return pos
end
local function safeOrbit(focusPos, wantPos)
if not CFG.AntiClip then return wantPos end
local v = wantPos - focusPos
local d = v.Magnitude
if d > 1 then
local hit = castClear(focusPos, v.Unit, d)
if hit then
local nd = math.max((hit.Position - focusPos).Magnitude - CLIP_SAFE, 1)
return focusPos + v.Unit * nd
end
end
return wantPos
end
local function freeClip(pos)
local out = groundOnly(lastFreePos, pos)
lastFreePos = out
return out
end
-- ═══════════════ FREE CAM ═══════════════
local function lerpAngle(a, b, t)
local diff = (b - a) % (2 * math.pi)
if diff > math.pi then diff = diff - 2 * math.pi end
return a + diff * t
end
local function freeUpdate(dt)
local alpha = 1 - math.exp(-dt / CFG.Smoothness)
local la = 1 - math.exp(-dt / CFG.FreeLook)
S.yaw = lerpAngle(S.yaw, S.yawT, la)
S.pitch = S.pitch + (S.pitchT - S.pitch) * la
if S.fly then
local f = S.fly
f.t = math.min(f.t + dt, f.dur)
local k0 = math.clamp(f.t / f.dur, 0, 1)
local k = k0 * k0 * (3 - 2 * k0)
S.freePos = f.fromPos:Lerp(f.toPos, k)
lastFreePos = S.freePos
S.yaw = lerpAngle(f.fromYaw, f.toYaw, k)
S.pitch = f.fromPitch + (f.toPitch - f.fromPitch) * k
S.yawT = S.yaw
S.pitchT = S.pitch
Camera.CFrame = CFrame.fromOrientation(S.pitch, S.yaw, 0) + S.freePos
if f.t >= f.dur then S.fly = nil end
else
local cf = CFrame.fromOrientation(S.pitch, S.yaw, 0)
local f, r = cf.LookVector, cf.RightVector
local move = Vector3.new(0, 0, 0)
if keys[Enum.KeyCode.W] then move = move + f end
if keys[Enum.KeyCode.S] then move = move - f end
if keys[Enum.KeyCode.A] then move = move - r end
if keys[Enum.KeyCode.D] then move = move + r end
if keys[Enum.KeyCode.E] then move = move + Vector3.new(0, 1, 0) end
if keys[Enum.KeyCode.Q] then move = move - Vector3.new(0, 1, 0) end
local spd = CFG.Speed * (S.turbo and CFG.TurboMult or 1) * (S.ctrlDown and CFG.SlowMult or 1)
if move.Magnitude > 0.001 then move = move.Unit * spd end
S.freeVel = S.freeVel:Lerp(move, alpha)
S.freePos = floorGuard(freeClip(S.freePos + S.freeVel * dt))
if S.locked and S.lockPlayer then
local c = S.lockPlayer.Character
local h = c and getHum(c) or nil
local tr = (c and c.Parent and h and h.Health > 0) and c:FindFirstChild("HumanoidRootPart") or nil
if tr then
local tp = tr.Position + Vector3.new(0, 1.5, 0)
if not S.aimY then S.aimY = tp.Y end
local ay = 1 - math.exp(-dt / CFG.AimYDamp)
S.aimY = S.aimY + (tp.Y - S.aimY) * ay
local dir = Vector3.new(tp.X, S.aimY, tp.Z) - S.freePos
if dir.Magnitude > 0.1 then
local lv = dir.Unit
local ty = math.atan2(-lv.X, -lv.Z)
local tpi = math.clamp(math.asin(math.clamp(lv.Y, -1, 1)), -1.45, 1.45)
S.yawT = lerpAngle(S.yawT, ty, alpha * 0.55)
S.pitchT = S.pitchT + (tpi - S.pitchT) * alpha * 0.55
end
end
else
S.aimY = nil
end
Camera.CFrame = CFrame.fromOrientation(S.pitch, S.yaw, 0) + S.freePos
end
Camera.FieldOfView = Camera.FieldOfView + (CFG.FOV - Camera.FieldOfView) * alpha
end
-- ═══════════════ PRO CAM ═══════════════
local function proUpdate(dt)
local char = getSubjectChar()
local root = getRoot(char)
if not root then return end
-- v1.0.17 PRO DUAL CONTROL: manual (RMB) <-> auto-orbit 360 saat idle
if S.proOrbit then
local wantAuto = (not S.rmb) and ((os.clock() - (S.proLastInput or 0)) > (CFG.ProOrbitIdleDelay or 1.5))
local target = wantAuto and 1 or 0
S.proOrbitFade = (S.proOrbitFade or 0) + (target - (S.proOrbitFade or 0)) * (1 - math.exp(-dt * 2.5))
local fade = S.proOrbitFade or 0
if fade > 0.01 then
-- yaw 360 derajat kontinu
S.proYawT = S.proYawT + (CFG.ProOrbitSpeed or 0.35) * dt * fade
-- pitch ikut kondisi karakter: diam / jalan / lompat-jatuh
local hum = getHum(char)
local vel = root.AssemblyLinearVelocity
local moving = (hum and hum.MoveDirection.Magnitude > 0.05) or (vel.X*vel.X + vel.Z*vel.Z) > 4
local airborne = hum and hum.FloorMaterial == Enum.Material.Air
local tPitch
if airborne then
tPitch = (CFG.ProOrbitPitchAir or 0.30) + math.clamp(vel.Y / 40, -0.2, 0.2)
elseif moving then
tPitch = (CFG.ProOrbitPitchMove or 0.12)
else
tPitch = (CFG.ProOrbitPitchIdle or -0.10)
end
S.proPitchT = S.proPitchT + (tPitch - S.proPitchT) * (1 - math.exp(-dt * 1.5)) * fade
end
end
local la = 1 - math.exp(-dt / CFG.ProLook)
S.proYaw = lerpAngle(S.proYaw, S.proYawT, la)
S.proPitch = S.proPitch + (S.proPitchT - S.proPitch) * la
local za = 1 - math.exp(-dt / CFG.ProZoom)
S.proDist = S.proDist + (S.proDistT - S.proDist) * za
local vel = root.AssemblyLinearVelocity
local targetPivot = root.Position + Vector3.new(0, 1.5, 0)
if S.proGlide then
local g = S.proGlide
g.t = math.min(g.t + dt, g.dur)
local k0 = math.clamp(g.t / g.dur, 0, 1)
local k = k0 * k0 * (3 - 2 * k0)
S.proPivot = g.fromPivot:Lerp(targetPivot, k)
S.proPivotVel = Vector3.new(0, 0, 0)
if g.t >= g.dur then S.proGlide = nil end
else
if not S.proPivot then
S.proPivot = targetPivot
S.proPivotVel = Vector3.new(0, 0, 0)
end
local hum = getHum(char)
local grounded = (hum == nil) or (hum.FloorMaterial ~= Enum.Material.Air)
local stabY = CFG.ProStab and not grounded
local gapH = Vector3.new(targetPivot.X - S.proPivot.X, 0, targetPivot.Z - S.proPivot.Z).Magnitude
local gap
if CFG.ProStab then
gap = gapH
else
gap = (targetPivot - S.proPivot).Magnitude
end
if gap > 40 then
S.proPivot = targetPivot
S.proPivotVel = Vector3.new(0, 0, 0)
S.proPos = nil
S.proCF = nil
end
local aH = 1 - math.exp(-dt / CFG.ProVelH)
local aV = 1 - math.exp(-dt / CFG.ProVelV)
local vy = math.clamp(vel.Y, -CFG.ProVelYMax, CFG.ProVelYMax)
if stabY then vy = 0 end
local pv = S.proPivotVel or Vector3.new(0, 0, 0)
S.proPivotVel = Vector3.new(
pv.X + (vel.X - pv.X) * aH,
pv.Y + (vy - pv.Y) * aV,
pv.Z + (vel.Z - pv.Z) * aH
)
S.proPivot = S.proPivot + S.proPivotVel * dt
local err = targetPivot - S.proPivot
local eH = math.sqrt(err.X * err.X + err.Z * err.Z)
local kH = math.clamp(eH / CFG.ProSnap, 0, 1)
local kV = math.clamp(math.abs(err.Y) / CFG.ProSnap, 0, 1)
local tauH = CFG.ProErr * (1 - (1 - CFG.ProErrFast / CFG.ProErr) * kH)
local softY = stabY or (CFG.ProStab and math.abs(err.Y) > 10)
local tauV = softY and CFG.ProStabAir or CFG.ProErr * (1.7 - 1.3 * kV)
local aEH = 1 - math.exp(-dt / tauH)
local aEV = 1 - math.exp(-dt / tauV)
S.proPivot = Vector3.new(
S.proPivot.X + err.X * aEH,
S.proPivot.Y + err.Y * aEV,
S.proPivot.Z + err.Z * aEH
)
end
local rot = CFrame.fromOrientation(S.proPitch, S.proYaw, 0)
local desiredPos = S.proPivot + rot:VectorToWorldSpace(Vector3.new(0, 0, S.proDist))
desiredPos = groundOnly(S.proPos or desiredPos, desiredPos)
desiredPos = floorGuard(desiredPos)
if S.proPos then
S.proPos = expLerp(S.proPos, desiredPos, dt, 1 / CFG.ProPos)
S.proPos = floorGuard(S.proPos)
else
S.proPos = desiredPos
end
local wantCF = CFrame.lookAt(S.proPos, S.proPivot)
if S.proCF then
Camera.CFrame = S.proCF:Lerp(wantCF, 1 - math.exp(-dt / CFG.ProFinal))
else
Camera.CFrame = wantCF
end
S.proCF = Camera.CFrame
Camera.FieldOfView = Camera.FieldOfView + (CFG.FOV - Camera.FieldOfView) * (1 - math.exp(-dt / 0.25))
end
-- ═══════════════ SHOT DIRECTOR (CINEMATIC) ═══════════════
local function seedSway(P, f)
P.swf = f or 1.1
P.swp1 = rr(0, math.pi * 2)
P.swp2 = rr(0, math.pi * 2)
end
local function sway(P, t, amp)
return Vector3.new(
math.sin(t * P.swf + P.swp1) * amp,
math.sin(t * P.swf * 0.77 + P.swp2) * amp * 0.6,
math.sin(t * P.swf * 0.53 + P.swp1 * 1.7) * amp * 0.4
)
end
local function smoothstep(k)
k = math.clamp(k, 0, 1)
return k * k * (3 - 2 * k)
end
local function smoothDir(P, ctx, dt, k)
local cur = (P.dirMode == "look") and ctx.look or ctx.moveDir
if P.dir then
local alpha = 1 - math.exp(-(k or 2.5) * dt)
P.dir = P.dir + (cur - P.dir) * alpha
if P.dir.Magnitude < 0.05 then
P.dir = cur
end
if P.dir.Magnitude > 0.001 then
P.dir = P.dir.Unit
end
else
P.dir = cur
end
return P.dir
end
local function cineCtx(dt)
local char = getSubjectChar()
local root = getRoot(char)
local hum = getHum(char)
local pos = workspace.CurrentCamera.CFrame.Position
local speed = 0
local moveDir = Vector3.new(0, 0, -1)
local look = Vector3.new(0, 0, -1)
if root then
pos = root.Position
local vel = root.AssemblyLinearVelocity
speed = flat(vel).Magnitude
look = flatUnit(root.CFrame.LookVector)
local md = flatUnit(hum and hum.MoveDirection or Vector3.new(0, 0, 0))
if speed > 2 then
moveDir = flatUnit(vel)
elseif md.Magnitude > 0.05 then
moveDir = md
else
moveDir = look
end
if S.cineStabChar ~= root then
S.cineStabChar = root
S.cineStabY = pos.Y
end
if dt then
local grounded = (hum == nil) or (hum.FloorMaterial ~= Enum.Material.Air)
local kY = grounded and CFG.CineStabG or (CFG.ProStab and CFG.CineStabA or CFG.CineStabG)
S.cineStabY = expLerp(S.cineStabY, pos.Y, dt, kY)
else
S.cineStabY = pos.Y
end
pos = Vector3.new(pos.X, S.cineStabY, pos.Z)
end
local seated = (hum ~= nil) and (hum.SeatPart ~= nil)
local context
if seated then
context = "vehicle"
elseif speed < 2.2 then
context = "idle"
elseif speed < 15 then
context = "walk"
else
context = "run"
end
local wantK = CFG.DistDekat + (CFG.DistJauh - CFG.DistDekat) * math.clamp(speed / 26, 0, 1)
if dt then
if not S.cine.distK then
S.cine.distK = wantK
end
S.cine.distK = expLerp(S.cine.distK, wantK, dt, 0.8)
end
return {
char = char,
root = root,
hum = hum,
pos = pos,
speed = speed,
moveDir = moveDir,
look = look,
seated = seated,
context = context,
distK = S.cine.distK or wantK,
head = pos + Vector3.new(0, 1.6, 0),
}
end
-- ═══════════════ LIBRARY SHOT CINEMATIC (21 INTI) ═══════════════
local SHOTS = {}
SHOTS["REVEAL SHOT"] = {
cat = "BOTH",
face = "BELAKANG",
weights = { idle = 4, walk = 3, run = 2.5, vehicle = 2.5 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.d0 = rr(16, 22) * P.dm
P.d1 = P.d0 + rr(12, 18) * P.dm
P.h0 = rr(1, 1.6)
P.h1 = rr(3.5, 6)
P.fov = rr(50, 58)
seedSway(P, 0.7)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 1.6)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local d = P.d0 + (P.d1 - P.d0) * k
local h = P.h0 + (P.h1 - P.h0) * k
local p = ctx.pos - dir * d + Vector3.new(0, h, 0) + sway(P, t, 0.14)
return CFrame.lookAt(p, ctx.head + dir * 4), P.fov - 6 * k, 0
end,
}
SHOTS["WIDE GROUND-LEVEL SHOT"] = {
cat = "WIDE",
face = "BELAKANG",
weights = { idle = 4.5, walk = 3.5, run = 3, vehicle = 3 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.d = rr(30, 42) * P.dm
P.h = rr(0.7, 1.4)
P.fov = rr(55, 64)
seedSway(P, 0.6)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 1.4)
local d = math.max(P.d - t * 0.6, 22 * P.dm)
local p = ctx.pos - dir * d + Vector3.new(0, P.h, 0) + sway(P, t, 0.12)
return CFrame.lookAt(p, ctx.head + dir * 8), P.fov, 0
end,
}
SHOTS["SIDE TRACK"] = {
cat = "BOTH",
face = "SAMPING",
weights = { idle = 1, walk = 4, run = 4, vehicle = 3 },
enter = function(ctx, P)
P.absd = rr(14, 20) * P.dm
P.side = (math.random() < 0.5 and -1 or 1) * P.absd
P.h = rr(1.5, 2.8)
P.fov = rr(58, 66)
P.dir = ctx.moveDir
seedSway(P, 1.1)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 2)
local perp = Vector3.new(-dir.Z, 0, dir.X) * P.side
local p = ctx.pos + perp + Vector3.new(0, P.h, 0) + sway(P, t, 0.15)
return CFrame.lookAt(p, ctx.head), P.fov, closeDof(P.absd, 5)
end,
}
SHOTS["EYE-LEVEL TRACK"] = {
cat = "CLOSE",
face = "DEPAN",
weights = { idle = 1.5, walk = 3.5, run = 3, vehicle = 2.5 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.d = rr(10, 14) * P.dm
P.side = rr(-2.2, 2.2)
P.h = 1.55
P.fov = rr(48, 56)
seedSway(P, 1)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 2.2)
local perp = Vector3.new(-dir.Z, 0, dir.X)
local p = ctx.pos + dir * P.d + perp * P.side + Vector3.new(0, P.h, 0) + sway(P, t, 0.1)
return CFrame.lookAt(p, ctx.head), P.fov, closeDof(P.d, 5)
end,
}
SHOTS["LOW ANGLE HERO"] = {
cat = "CLOSE",
face = "DEPAN",
weights = { idle = 2.5, walk = 2.5, run = 2, vehicle = 1.5 },
enter = function(ctx, P)
P.dirMode = "look"
P.d0 = rr(13, 17) * P.dm
P.d1 = rr(8, 11) * P.dm
P.h = rr(0.5, 1.1)
P.fov = rr(50, 60)
P.dir = ctx.look
seedSway(P, 0.9)
end,
update = function(P, t, dt, ctx)
local face = smoothDir(P, ctx, dt, 2.2)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local d = P.d0 + (P.d1 - P.d0) * k
local p = ctx.pos + face * d + Vector3.new(0, P.h, 0) + sway(P, t, 0.08)
return CFrame.lookAt(p, ctx.head + Vector3.new(0, 0.4, 0)), P.fov, closeDof(d, 4)
end,
}
SHOTS["LEAD AHEAD"] = {
cat = "BOTH",
face = "DEPAN",
weights = { idle = 1, walk = 3.5, run = 4, vehicle = 3.5 },
enter = function(ctx, P)
P.d = rr(18, 26) * P.dm
P.h = rr(2, 4)
P.fov = rr(55, 63)
P.dir = ctx.moveDir
seedSway(P, 1)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 2.4)
local p = ctx.pos + dir * P.d + Vector3.new(0, P.h, 0) + sway(P, t, 0.15)
return CFrame.lookAt(p, ctx.head), P.fov, 0
end,
}
SHOTS["SLOW ORBIT 180"] = {
cat = "BOTH",
face = "SAMPING",
weights = { idle = 3.5, walk = 2, run = 1.5, vehicle = 2 },
enter = function(ctx, P)
P.r = rr(13, 19) * P.dm
P.h = rr(1.6, 3.2)
P.ang = rr(0, math.pi * 2)
P.spd = (math.random() < 0.5 and -1 or 1) * math.rad(rr(22, 38))
P.fov = rr(52, 62)
seedSway(P, 0.9)
end,
update = function(P, t, dt, ctx)
P.ang = P.ang + P.spd * dt
local p = ctx.pos + Vector3.new(math.cos(P.ang) * P.r, P.h, math.sin(P.ang) * P.r) + sway(P, t, 0.12)
return CFrame.lookAt(p, ctx.head), P.fov, closeDof(P.r, 5)
end,
}
SHOTS["FRONT THREE-QUARTER PUSH-IN"] = {
cat = "CLOSE",
face = "DEPAN",
weights = { idle = 3, walk = 2, run = 1.2, vehicle = 1 },
enter = function(ctx, P)
P.dirMode = "look"
P.dir = ctx.look
P.ang = rr(0.5, 0.95)
P.side = (math.random() < 0.5 and -1 or 1)
P.d0 = rr(15, 19) * P.dm
P.d1 = rr(9, 12) * P.dm
P.h = rr(1.1, 2)
P.fov = rr(42, 52)
seedSway(P, 0.7)
end,
update = function(P, t, dt, ctx)
local face = smoothDir(P, ctx, dt, 2)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local d = P.d0 + (P.d1 - P.d0) * k
local dir3q = rotY(face, P.ang * P.side)
local p = ctx.pos + dir3q * d + Vector3.new(0, P.h, 0) + sway(P, t, 0.08)
return CFrame.lookAt(p, ctx.head), P.fov, closeDof(d, 4)
end,
}
SHOTS["REAR CHASE LOW"] = {
cat = "CLOSE",
face = "BELAKANG",
weights = { idle = 0.6, walk = 3, run = 4, vehicle = 4 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.d = rr(11, 15) * P.dm
P.h = rr(1, 1.8)
P.fov = rr(56, 64)
seedSway(P, 1.3)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 2.6)
local p = ctx.pos - dir * P.d + Vector3.new(0, P.h, 0) + sway(P, t, 0.16)
return CFrame.lookAt(p, ctx.head + dir * 4), P.fov, closeDof(P.d, 4)
end,
}
SHOTS["RACK FOCUS CLOSE-UP"] = {
cat = "CLOSE",
face = "DEPAN",
weights = { idle = 2.5, walk = 1, run = 0.2, vehicle = 0.2 },
dmK = 0.45,
enter = function(ctx, P)
P.dirMode = "look"
P.d = rr(5, 7) * P.dm
P.hOff = rr(0.5, 1.2)
P.side = rr(-1.6, 1.6)
P.fov = rr(30, 38)
seedSway(P, 0.7)
end,
update = function(P, t, dt, ctx)
local face = smoothDir(P, ctx, dt, 3)
local perp = Vector3.new(-face.Z, 0, face.X)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local p = ctx.pos + face * P.d + perp * P.side * (k - 0.5) + Vector3.new(0, P.hOff, 0) + sway(P, t, 0.05)
return CFrame.lookAt(p, ctx.head), P.fov, 1
end,
}
SHOTS["FOREGROUND WIPE"] = {
cat = "BOTH",
face = "DEPAN",
weights = { idle = 2.5, walk = 2, run = 1.5, vehicle = 1.5 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.dF = rr(7, 10) * P.dm
P.xs = rr(7, 11) * P.dm
P.sign = (math.random() < 0.5 and -1 or 1)
P.h = rr(1.2, 2)
P.fov = rr(50, 60)
P.cut = false
seedSway(P, 0.8)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 2)
local perp = Vector3.new(-dir.Z, 0, dir.X)
local k = math.clamp(t / math.max(S.cine.dur, 0.1), 0, 1)
local lateral = (k * 2 - 1) * P.xs * P.sign
if not P.cut and math.abs(lateral) > P.xs * 0.92 then
P.cut = true
S.cine.dur = math.min(S.cine.dur, S.cine.t + 0.15)
end
local p = ctx.pos + dir * P.dF + perp * lateral + Vector3.new(0, P.h, 0) + sway(P, t, 0.06)
return CFrame.lookAt(p, ctx.head), P.fov, 0.85
end,
}
SHOTS["DOLLY PULL-OUT"] = {
cat = "BOTH",
face = "BELAKANG",
weights = { idle = 3, walk = 2.5, run = 2, vehicle = 2.5 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.d0 = rr(9, 13) * P.dm
P.d1 = P.d0 + rr(16, 26) * P.dm
P.h0 = 1.4
P.h1 = rr(2.5, 4.5)
P.fov0 = rr(44, 52)
P.fov1 = P.fov0 + rr(8, 14)
seedSway(P, 0.6)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 1.8)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local d = P.d0 + (P.d1 - P.d0) * k
local h = P.h0 + (P.h1 - P.h0) * k
local p = ctx.pos - dir * d + Vector3.new(0, h, 0) + sway(P, t, 0.1)
return CFrame.lookAt(p, ctx.head), P.fov0 + (P.fov1 - P.fov0) * k, closeDof(d, 5)
end,
}
SHOTS["CRANE DOWN FRONT"] = {
cat = "BOTH",
face = "DEPAN",
weights = { idle = 2.5, walk = 2.5, run = 1.5, vehicle = 2 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.d0 = rr(16, 20) * P.dm
P.d1 = rr(11, 14) * P.dm
P.h0 = rr(6, 9)
P.h1 = rr(1.4, 2)
P.fov = rr(48, 56)
seedSway(P, 0.7)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 1.8)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local d = P.d0 + (P.d1 - P.d0) * k
local h = P.h0 + (P.h1 - P.h0) * k
local p = ctx.pos + dir * d + Vector3.new(0, h, 0) + sway(P, t, 0.08)
return CFrame.lookAt(p, ctx.head), P.fov, closeDof(d, 5)
end,
}
SHOTS["CRASH ZOOM PUSH"] = {
cat = "CLOSE",
face = "DEPAN",
weights = { idle = 2, walk = 2.5, run = 1.5, vehicle = 1.5 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.side = rr(-2.5, 2.5)
P.d0 = rr(19, 24) * P.dm
P.d1 = rr(6.5, 8.5) * P.dm
P.fov0 = rr(58, 64)
P.fov1 = rr(42, 48)
P.h = rr(1.2, 2)
seedSway(P, 0.9)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 2.4)
local k = smoothstep(t / math.max(S.cine.dur * 0.55, 0.1))
local kF = smoothstep(t / math.max(S.cine.dur * 0.8, 0.1))
local d = P.d0 + (P.d1 - P.d0) * k
local fov = P.fov0 + (P.fov1 - P.fov0) * kF
local perp = Vector3.new(-dir.Z, 0, dir.X)
local p = ctx.pos + dir * d + perp * P.side * (1 - k) + Vector3.new(0, P.h, 0) + sway(P, t, 0.07)
return CFrame.lookAt(p, ctx.head), fov, closeDof(d, 4)
end,
}
SHOTS["WHIP ARC PASS"] = {
cat = "BOTH",
face = "SAMPING",
weights = { idle = 1.5, walk = 2.5, run = 3, vehicle = 2.5 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.sign = (math.random() < 0.5 and -1 or 1)
P.sideA = rr(8.5, 12) * P.dm
P.bulge = rr(2, 4)
P.a0 = rr(-9, -6)
P.a1 = rr(10, 14)
P.h = rr(1.4, 2.4)
P.fov = rr(54, 62)
seedSway(P, 0.8)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 2.6)
local perp = Vector3.new(-dir.Z, 0, dir.X)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local along = P.a0 + (P.a1 - P.a0) * k
local side = P.sign * (P.sideA + math.sin(k * math.pi) * P.bulge)
local p = ctx.pos + dir * along + perp * side + Vector3.new(0, P.h, 0) + sway(P, t, 0.08)
return CFrame.lookAt(p, ctx.head), P.fov, closeDof(math.abs(side), 6)
end,
}
SHOTS["FOLLOW CRANE RISE"] = {
cat = "BOTH",
face = "BELAKANG",
weights = { idle = 1.5, walk = 3, run = 3.5, vehicle = 3 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.d0 = rr(10, 14) * P.dm
P.d1 = P.d0 + rr(4, 8) * P.dm
P.h0 = rr(1.4, 2)
P.h1 = rr(4.5, 7)
P.fov = rr(52, 60)
seedSway(P, 0.8)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 2)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local d = P.d0 + (P.d1 - P.d0) * k
local h = P.h0 + (P.h1 - P.h0) * k
local p = ctx.pos - dir * d + Vector3.new(0, h, 0) + sway(P, t, 0.1)
return CFrame.lookAt(p, ctx.head + dir * 5), P.fov, 0
end,
}
SHOTS["DOLLY ZOOM VERTIGO"] = {
cat = "CLOSE",
face = "DEPAN",
weights = { idle = 2.5, walk = 1.5, run = 0.8, vehicle = 0.8 },
enter = function(ctx, P)
P.dirMode = "look"
P.dir = ctx.look
P.fov0 = rr(32, 36)
P.fov1 = rr(56, 62)
P.kSize = 5.2
P.hOff = rr(0.8, 1.6)
P.side = rr(-1.5, 1.5)
seedSway(P, 0.6)
end,
update = function(P, t, dt, ctx)
local face = smoothDir(P, ctx, dt, 2)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local fov = P.fov0 + (P.fov1 - P.fov0) * k
local d = P.kSize / math.tan(math.rad(fov * 0.5))
local perp = Vector3.new(-face.Z, 0, face.X)
local p = ctx.pos + face * d + perp * P.side + Vector3.new(0, P.hOff, 0) + sway(P, t, 0.05)
return CFrame.lookAt(p, ctx.head), fov, closeDof(d, 4)
end,
}
SHOTS["SPIRAL ASCEND ORBIT"] = {
cat = "BOTH",
face = "SAMPING",
weights = { idle = 2.5, walk = 2, run = 1.5, vehicle = 1.5 },
enter = function(ctx, P)
P.r0 = rr(14, 18) * P.dm
P.r1 = rr(9, 12) * P.dm
P.h0 = rr(1, 1.8)
P.h1 = rr(5, 7.5)
P.ang = rr(0, math.pi * 2)
P.spd = (math.random() < 0.5 and -1 or 1) * math.rad(rr(42, 56))
P.fov = rr(50, 58)
seedSway(P, 0.8)
end,
update = function(P, t, dt, ctx)
P.ang = P.ang + P.spd * dt
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local r = P.r0 + (P.r1 - P.r0) * k
local h = P.h0 + (P.h1 - P.h0) * k
local p = ctx.pos + Vector3.new(math.cos(P.ang) * r, h, math.sin(P.ang) * r) + sway(P, t, 0.09)
return CFrame.lookAt(p, ctx.head), P.fov - 4 * k, closeDof(r, 5)
end,
}
SHOTS["ORBIT 360 TURBO"] = {
cat = "BOTH",
face = "SAMPING",
weights = { idle = 3, walk = 2, run = 1.5, vehicle = 1.5 },
enter = function(ctx, P)
P.r = rr(12, 17) * P.dm
P.h = rr(1.6, 3)
P.wav = rr(0.6, 1.2)
P.ang = rr(0, math.pi * 2)
P.spd = (math.random() < 0.5 and -1 or 1) * math.rad(rr(52, 68))
P.fov = rr(52, 60)
seedSway(P, 0.9)
end,
update = function(P, t, dt, ctx)
P.ang = P.ang + P.spd * dt
local h = P.h + math.sin(t * 1.3) * P.wav
local p = ctx.pos + Vector3.new(math.cos(P.ang) * P.r, h, math.sin(P.ang) * P.r) + sway(P, t, 0.1)
return CFrame.lookAt(p, ctx.head), P.fov, closeDof(P.r, 5)
end,
}
SHOTS["DUTCH TILT REVEAL"] = {
cat = "BOTH",
face = "BELAKANG",
weights = { idle = 2, walk = 2.5, run = 2.5, vehicle = 2 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.d0 = rr(13, 17) * P.dm
P.d1 = rr(8.5, 11) * P.dm
P.h0 = rr(1.2, 1.8)
P.h1 = rr(2.8, 4.2)
P.roll0 = math.rad(rr(7, 10)) * (math.random() < 0.5 and -1 or 1)
P.fov = rr(50, 58)
seedSway(P, 0.8)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 2)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local d = P.d0 + (P.d1 - P.d0) * k
local h = P.h0 + (P.h1 - P.h0) * k
local p = ctx.pos - dir * d + Vector3.new(0, h, 0) + sway(P, t, 0.09)
local cf = CFrame.lookAt(p, ctx.head + dir * 3) * CFrame.Angles(0, 0, P.roll0 * (1 - k))
return cf, P.fov, 0
end,
}
SHOTS["S-CURVE FLYBY"] = {
cat = "BOTH",
face = "BELAKANG",
weights = { idle = 0.8, walk = 2, run = 3, vehicle = 3 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.sign = (math.random() < 0.5 and -1 or 1)
P.a0 = rr(14, 18) * P.dm
P.a1 = -rr(10, 14) * P.dm
P.sideA = rr(9, 13) * P.dm
P.bulge = rr(3, 5)
P.h0 = rr(1.4, 2)
P.h1 = rr(2.2, 3.2)
P.fov = rr(54, 62)
seedSway(P, 0.9)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 2.4)
local perp = Vector3.new(-dir.Z, 0, dir.X)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local along = P.a0 + (P.a1 - P.a0) * k
local side = P.sign * (P.sideA - math.sin(k * math.pi) * P.bulge)
local h = P.h0 + (P.h1 - P.h0) * k
local p = ctx.pos + dir * along + perp * side + Vector3.new(0, h, 0) + sway(P, t, 0.09)
return CFrame.lookAt(p, ctx.head), P.fov, closeDof(math.abs(side), 6)
end,
}
-- ═══════════════ 8 SHOT BARU v1.0.15 ═══════════════
SHOTS["OVER THE SHOULDER"] = {
cat = "CLOSE",
face = "BELAKANG",
weights = { idle = 4, walk = 2.5, run = 1.2, vehicle = 1.5 },
dmK = 0.55,
enter = function(ctx, P)
P.dirMode = "look"
P.dir = ctx.look
P.d = rr(4.5, 6.5) * P.dm
P.side = (math.random() < 0.5 and -1 or 1) * rr(1.2, 2)
P.h = rr(1.8, 2.3)
P.fov = rr(42, 52)
P.tilt = math.rad(rr(-3, 3))
seedSway(P, 0.5)
end,
update = function(P, t, dt, ctx)
local face = smoothDir(P, ctx, dt, 2)
local perp = Vector3.new(-face.Z, 0, face.X)
local p = ctx.pos - face * (P.d * 0.3) + perp * P.side + Vector3.new(0, P.h, 0) + sway(P, t, 0.04)
local cf = CFrame.lookAt(p, ctx.head + face * 3) * CFrame.Angles(0, 0, P.tilt)
return cf, P.fov, closeDof(P.d * 0.5, 3)
end,
}
SHOTS["POV FIRST PERSON"] = {
cat = "CLOSE",
face = "DEPAN",
weights = { idle = 3, walk = 4, run = 3.5, vehicle = 2 },
dmK = 0.3,
enter = function(ctx, P)
P.dirMode = "look"
P.dir = ctx.look
P.d = rr(0.6, 1.2)
P.h = 1.65
P.side = rr(-0.15, 0.15)
P.fov = rr(68, 82)
P.headBob = rr(0.8, 1.4)
P.bobAmp = rr(0.04, 0.09)
seedSway(P, 0.4)
end,
update = function(P, t, dt, ctx)
local face = smoothDir(P, ctx, dt, 3)
local bob = math.sin(t * math.pi * 2 * P.headBob) * P.bobAmp * (ctx.speed / 15)
local p = ctx.pos + face * P.d + Vector3.new(0, P.h + bob, 0) + sway(P, t, 0.02)
return CFrame.lookAt(p, ctx.head + face * 5), P.fov, 0
end,
}
SHOTS["VERTICAL TILT REVEAL"] = {
cat = "CLOSE",
face = "SAMPING",
weights = { idle = 4.5, walk = 2, run = 1, vehicle = 1.5 },
dmK = 0.6,
enter = function(ctx, P)
P.dir = ctx.moveDir
P.d = rr(8, 12) * P.dm
P.side = (math.random() < 0.5 and -1 or 1) * rr(1.5, 2.5)
P.hStart = rr(0.3, 0.8)
P.hEnd = rr(2.2, 2.8)
P.reverse = (math.random() < 0.5)
P.fov = rr(48, 58)
seedSway(P, 0.6)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 1.8)
local perp = Vector3.new(-dir.Z, 0, dir.X)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local kH = P.reverse and (1 - k) or k
local h = P.hStart + (P.hEnd - P.hStart) * kH
local p = ctx.pos + dir * P.d + perp * P.side + Vector3.new(0, h, 0) + sway(P, t, 0.06)
local target = ctx.pos + Vector3.new(0, h, 0)
return CFrame.lookAt(p, target), P.fov, closeDof(P.d, 5)
end,
}
SHOTS["DIVE BOMB DRONE"] = {
cat = "BOTH",
face = "ATAS",
far = true,
weights = { idle = 2, walk = 2.5, run = 3.5, vehicle = 4 },
dmK = 0.4,
enter = function(ctx, P)
P.dir = ctx.moveDir
P.hStart = rr(28, 45)
P.hEnd = rr(3, 5)
P.dStart = rr(20, 35)
P.dEnd = rr(6, 10)
P.side = rr(-1, 1) * rr(2, 5)
P.fov0 = rr(55, 65)
P.fov1 = rr(42, 52)
seedSway(P, 0.7)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 1.6)
local perp = Vector3.new(-dir.Z, 0, dir.X)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local d = P.dStart + (P.dEnd - P.dStart) * k
local h = P.hStart + (P.hEnd - P.hStart) * k
local side = P.side * (1 - k * 0.6)
local p = ctx.pos + dir * d + perp * side + Vector3.new(0, h, 0) + sway(P, t, 0.08 * (1 - k))
local fov = P.fov0 + (P.fov1 - P.fov0) * k
return CFrame.lookAt(p, ctx.head), fov, closeDof(d, 6)
end,
}
SHOTS["STEDICAM FOLLOW"] = {
cat = "BOTH",
face = "BELAKANG",
weights = { idle = 1.5, walk = 4.5, run = 4, vehicle = 2 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.d = rr(5, 7) * P.dm
P.h = rr(1.5, 1.8)
P.side = rr(-0.8, 0.8)
P.fov = rr(52, 60)
P.bobFreq = rr(1.2, 1.8)
P.bobAmp = rr(0.08, 0.15)
seedSway(P, 1.1)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 2.8)
local bob = math.sin(t * math.pi * 2 * P.bobFreq) * P.bobAmp * (ctx.speed / 12)
local p = ctx.pos - dir * P.d + Vector3.new(0, P.h + bob, 0) + sway(P, t, 0.12)
return CFrame.lookAt(p, ctx.head + dir * 3), P.fov, closeDof(P.d, 4)
end,
}
SHOTS["PARALLAX SLIDE"] = {
cat = "BOTH",
face = "SAMPING",
weights = { idle = 3, walk = 3.5, run = 2.5, vehicle = 3 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.sign = (math.random() < 0.5 and -1 or 1)
P.slideStart = rr(-12, -8) * P.dm
P.slideEnd = rr(8, 12) * P.dm
P.depth = rr(6, 10) * P.dm
P.h = rr(1.4, 2.2)
P.fov = rr(54, 64)
seedSway(P, 0.7)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 2)
local perp = Vector3.new(-dir.Z, 0, dir.X)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local slide = P.slideStart + (P.slideEnd - P.slideStart) * k
local p = ctx.pos + perp * slide * P.sign + dir * P.depth + Vector3.new(0, P.h, 0) + sway(P, t, 0.08)
return CFrame.lookAt(p, ctx.head), P.fov, closeDof(P.depth, 5)
end,
}
SHOTS["DOLLY IN RACK FOCUS"] = {
cat = "CLOSE",
face = "DEPAN",
weights = { idle = 4, walk = 2.5, run = 1.5, vehicle = 1.5 },
dmK = 0.5,
enter = function(ctx, P)
P.dirMode = "look"
P.dir = ctx.look
P.d0 = rr(16, 22) * P.dm
P.d1 = rr(6, 8) * P.dm
P.h = rr(1.4, 2)
P.side = rr(-1, 1)
P.fov = rr(44, 54)
P.focusShift = (math.random() < 0.5)
seedSway(P, 0.6)
end,
update = function(P, t, dt, ctx)
local face = smoothDir(P, ctx, dt, 2.2)
local perp = Vector3.new(-face.Z, 0, face.X)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local d = P.d0 + (P.d1 - P.d0) * k
local p = ctx.pos + face * d + perp * P.side + Vector3.new(0, P.h, 0) + sway(P, t, 0.05)
local dofK = P.focusShift and k or (1 - k)
return CFrame.lookAt(p, ctx.head), P.fov, dofK
end,
}
SHOTS["SILHOUETTE BACKLIGHT"] = {
cat = "BOTH",
face = "BELAKANG",
weights = { idle = 3.5, walk = 3, run = 2.5, vehicle = 2 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.d0 = rr(10, 14) * P.dm
P.d1 = rr(14, 18) * P.dm
P.h = rr(1.2, 1.8)
P.fov = rr(58, 68)
P.sunOffset = rr(-0.3, 0.3)
seedSway(P, 0.5)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 1.6)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local d = P.d0 + (P.d1 - P.d0) * k
local p = ctx.pos - dir * d + Vector3.new(0, P.h, 0) + sway(P, t, 0.08)
local lookTarget = ctx.head + dir * 20 + Vector3.new(P.sunOffset * 5, 2, 0)
return CFrame.lookAt(p, lookTarget), P.fov, 0.7
end,
}
-- ═══════════════ LIBRARY SHOT DANSA v1.0.14 ═══════════════
SHOTS["DANCE ORBIT CLOSE"] = {
cat = "CLOSE",
face = "SAMPING",
weights = { idle = 5, walk = 1.2, run = 0.6, vehicle = 0.5 },
dmK = 0.5,
enter = function(ctx, P)
P.r = rr(7.5, 10.5) * P.dm
P.h = rr(1.4, 2.2)
P.ang = rr(0, math.pi * 2)
P.spd = (math.random() < 0.5 and -1 or 1) * math.rad(rr(55, 75))
P.hz = rr(1.5, 2)
P.fov = rr(44, 52)
seedSway(P, 0.8)
end,
update = function(P, t, dt, ctx)
P.ang = P.ang + P.spd * dt
local h = P.h + math.abs(math.sin(t * math.pi * P.hz)) * 0.35
local p = ctx.pos + Vector3.new(math.cos(P.ang) * P.r, h, math.sin(P.ang) * P.r) + sway(P, t, 0.06)
return CFrame.lookAt(p, ctx.head), P.fov, closeDof(P.r, 6)
end,
}
SHOTS["BOUNCE PUSH-IN"] = {
cat = "CLOSE",
face = "DEPAN",
weights = { idle = 4.5, walk = 1, run = 0.5, vehicle = 0.4 },
dmK = 0.5,
enter = function(ctx, P)
P.dirMode = "look"
P.dir = ctx.look
P.d0 = rr(12, 15) * P.dm
P.d1 = rr(6.5, 8.5) * P.dm
P.h = rr(1.3, 1.9)
P.hz = rr(1.6, 2.1)
P.fov = rr(46, 54)
seedSway(P, 0.7)
end,
update = function(P, t, dt, ctx)
local face = smoothDir(P, ctx, dt, 2.2)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local d = P.d0 + (P.d1 - P.d0) * k
local bounce = math.abs(math.sin(t * math.pi * P.hz))
local p = ctx.pos + face * d + Vector3.new(0, P.h + bounce * 0.5, 0) + sway(P, t, 0.05)
return CFrame.lookAt(p, ctx.head), P.fov - 4 * bounce, closeDof(d, 5)
end,
}
SHOTS["360 SPIN BASS DROP"] = {
cat = "BOTH",
face = "SAMPING",
weights = { idle = 3.5, walk = 1.5, run = 1, vehicle = 1 },
dmK = 0.55,
enter = function(ctx, P)
P.r0 = rr(13, 16) * P.dm
P.r1 = rr(8, 10) * P.dm
P.h0 = rr(2.2, 3)
P.h1 = rr(1.4, 1.9)
P.ang = rr(0, math.pi * 2)
P.spd = (math.random() < 0.5 and -1 or 1) * math.rad(rr(65, 85))
P.fov0 = rr(56, 62)
P.fov1 = rr(40, 46)
seedSway(P, 0.7)
end,
update = function(P, t, dt, ctx)
P.ang = P.ang + P.spd * dt
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local r = P.r0 + (P.r1 - P.r0) * k
local h = P.h0 + (P.h1 - P.h0) * k
local fov = P.fov0 + (P.fov1 - P.fov0) * k
local p = ctx.pos + Vector3.new(math.cos(P.ang) * r, h, math.sin(P.ang) * r) + sway(P, t, 0.07)
return CFrame.lookAt(p, ctx.head), fov, closeDof(r, 5)
end,
}
SHOTS["LOW HERO BOB"] = {
cat = "CLOSE",
face = "DEPAN",
weights = { idle = 4, walk = 1.2, run = 0.6, vehicle = 0.5 },
dmK = 0.5,
enter = function(ctx, P)
P.dirMode = "look"
P.dir = ctx.look
P.d = rr(9, 12) * P.dm
P.h = rr(0.35, 0.7)
P.hz = rr(1.5, 2)
P.roll = math.rad(rr(1.5, 3))
P.fov = rr(48, 56)
seedSway(P, 0.6)
end,
update = function(P, t, dt, ctx)
local face = smoothDir(P, ctx, dt, 2.2)
local bounce = math.abs(math.sin(t * math.pi * P.hz))
local p = ctx.pos + face * P.d + Vector3.new(0, P.h + bounce * 0.45, 0) + sway(P, t, 0.04)
local cf = CFrame.lookAt(p, ctx.head + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.sin(t * math.pi * P.hz) * P.roll)
return cf, P.fov, closeDof(P.d, 4)
end,
}
SHOTS["WHIP SPIN ORBIT"] = {
cat = "BOTH",
face = "SAMPING",
weights = { idle = 3, walk = 2, run = 1.2, vehicle = 1 },
dmK = 0.6,
enter = function(ctx, P)
P.r = rr(10, 13) * P.dm
P.h = rr(1.5, 2.4)
P.ang0 = rr(0, math.pi * 2)
P.swing = (math.random() < 0.5 and -1 or 1) * math.rad(rr(95, 130))
P.fov = rr(50, 58)
seedSway(P, 0.8)
end,
update = function(P, t, dt, ctx)
local k = math.clamp(t / math.max(S.cine.dur, 0.1), 0, 1)
local ang = P.ang0 + math.sin(k * math.pi) * P.swing
local p = ctx.pos + Vector3.new(math.cos(ang) * P.r, P.h, math.sin(ang) * P.r) + sway(P, t, 0.06)
return CFrame.lookAt(p, ctx.head), P.fov, closeDof(P.r, 5)
end,
}
SHOTS["DUTCH DANCE SPIN"] = {
cat = "CLOSE",
face = "SAMPING",
weights = { idle = 3.2, walk = 1.4, run = 0.8, vehicle = 0.6 },
dmK = 0.55,
enter = function(ctx, P)
P.r = rr(9, 12) * P.dm
P.h = rr(1.6, 2.6)
P.ang = rr(0, math.pi * 2)
P.spd = (math.random() < 0.5 and -1 or 1) * math.rad(rr(40, 55))
P.rollAmp = math.rad(rr(5, 8))
P.rollHz = rr(0.5, 0.8)
P.fov = rr(48, 56)
seedSway(P, 0.8)
end,
update = function(P, t, dt, ctx)
P.ang = P.ang + P.spd * dt
local roll = math.sin(t * math.pi * P.rollHz * 2) * P.rollAmp
local p = ctx.pos + Vector3.new(math.cos(P.ang) * P.r, P.h, math.sin(P.ang) * P.r) + sway(P, t, 0.06)
return CFrame.lookAt(p, ctx.head) * CFrame.Angles(0, 0, roll), P.fov, closeDof(P.r, 5)
end,
}
SHOTS["PULSE DOLLY LOOP"] = {
cat = "CLOSE",
face = "DEPAN",
weights = { idle = 4.2, walk = 1, run = 0.5, vehicle = 0.4 },
dmK = 0.5,
enter = function(ctx, P)
P.dirMode = "look"
P.dir = ctx.look
P.dMid = rr(9.5, 12) * P.dm
P.dAmp = rr(2.2, 3.2)
P.hz = rr(0.55, 0.75)
P.h = rr(1.4, 2)
P.fov = rr(46, 52)
seedSway(P, 0.6)
end,
update = function(P, t, dt, ctx)
local face = smoothDir(P, ctx, dt, 2)
local w = math.sin(t * math.pi * 2 * P.hz)
local d = P.dMid + w * P.dAmp
local p = ctx.pos + face * d + Vector3.new(0, P.h, 0) + sway(P, t, 0.05)
return CFrame.lookAt(p, ctx.head), P.fov - w * 5, closeDof(d, 5)
end,
}
SHOTS["CRANE GROOVE RISE"] = {
cat = "BOTH",
face = "SAMPING",
weights = { idle = 2.8, walk = 1.8, run = 1, vehicle = 1 },
dmK = 0.65,
enter = function(ctx, P)
P.r = rr(11, 14) * P.dm
P.hLow = rr(1.2, 1.7)
P.hHigh = rr(3.8, 5)
P.hz = rr(0.35, 0.5)
P.ang = rr(0, math.pi * 2)
P.spd = (math.random() < 0.5 and -1 or 1) * math.rad(rr(28, 40))
P.fov = rr(50, 58)
seedSway(P, 0.7)
end,
update = function(P, t, dt, ctx)
P.ang = P.ang + P.spd * dt
local hMid = (P.hLow + P.hHigh) * 0.5
local hAmp = (P.hHigh - P.hLow) * 0.5
local h = hMid + math.sin(t * math.pi * 2 * P.hz) * hAmp
local p = ctx.pos + Vector3.new(math.cos(P.ang) * P.r, h, math.sin(P.ang) * P.r) + sway(P, t, 0.07)
return CFrame.lookAt(p, ctx.head), P.fov, closeDof(P.r, 5)
end,
}
-- ═══════════════ SHOT JARAK JAUH ═══════════════
SHOTS["ESTABLISHING DRONE"] = {
cat = "BOTH",
face = "DEPAN",
far = true,
weights = { idle = 2.2, walk = 1.2, run = 1.6, vehicle = 2.4 },
dmK = 0.3,
enter = function(ctx, P)
P.dir = ctx.look
P.d = math.clamp(rr(40, 120) * math.max(math.min(P.dm, 1.4), 1), 35, 120)
P.h = math.clamp(P.d * rr(0.22, 0.42), 12, 55)
P.side = rr(-1, 1) * math.max(P.d * 0.22, 8)
P.fov = rr(65, 85)
P.noLens = true
seedSway(P, 0.5)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 1.2)
local perp = Vector3.new(-dir.Z, 0, dir.X)
local k = t / math.max(S.cine.dur, 0.1)
local side = P.side * (0.55 + 0.45 * math.sin(k * math.pi))
local p = ctx.pos + dir * P.d + perp * side + Vector3.new(0, P.h, 0) + sway(P, t, 0.14)
return CFrame.lookAt(p, ctx.head), P.fov, 0
end,
}
SHOTS["AERIAL PULL REVEAL"] = {
cat = "BOTH",
face = "BELAKANG",
far = true,
weights = { idle = 1.6, walk = 1, run = 1.2, vehicle = 2 },
dmK = 0.3,
enter = function(ctx, P)
P.dir = ctx.moveDir
P.d0 = math.clamp(rr(25, 40) * math.max(math.min(P.dm, 1.3), 1), 22, 48)
P.d1 = math.clamp(P.d0 * rr(2.4, 3.2), 70, 120)
P.h0 = rr(5, 9)
P.h1 = math.clamp(P.h0 * rr(3, 5), 24, 60)
P.fov = rr(58, 72)
P.noLens = true
seedSway(P, 0.6)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, 1.5)
local k = smoothstep(t / math.max(S.cine.dur, 0.1))
local d = P.d0 + (P.d1 - P.d0) * k
local h = P.h0 + (P.h1 - P.h0) * k
local p = ctx.pos - dir * d + Vector3.new(0, h, 0) + sway(P, t, 0.1)
return CFrame.lookAt(p, ctx.head + dir * 4), P.fov, 0
end,
}
SHOTS["TELE SNIPER"] = {
cat = "CLOSE",
face = "DEPAN",
far = true,
weights = { idle = 2, walk = 1.2, run = 0.8, vehicle = 1.4 },
dmK = 0.3,
enter = function(ctx, P)
P.dir = ctx.look
P.d = math.clamp(rr(30, 90) * math.max(math.min(P.dm, 1.2), 1), 30, 90)
P.h = rr(-0.5, 3)
P.side = rr(-2.5, 2.5)
P.fov = rr(26, 34)
P.noLens = true
seedSway(P, 0.4)
end,
update = function(P, t, dt, ctx)
local face = smoothDir(P, ctx, dt, 1.8)
local perp = Vector3.new(-face.Z, 0, face.X)
local p = ctx.pos + face * P.d + perp * P.side + Vector3.new(0, P.h, 0) + sway(P, t, 0.05)
return CFrame.lookAt(p, ctx.head), P.fov, 0
end,
}
-- ═══════════════ SHOT TAMBAHAN: BALAP / WEDDING / SANTAI / ESTETIK / DANCE / SPIN / SMOOTH ═══════════════
local function makeStyleShot(spec)
return {
cat = spec.cat or "BOTH",
style = spec.style,
face = spec.face or "SAMPING",
weights = spec.weights or { idle = 2.5, walk = 3, run = 3.5, vehicle = 3.5 },
enter = function(ctx, P)
P.dir = ctx.moveDir
P.phase = rr(-math.pi, math.pi)
P.side = rr(-spec.sideRange, spec.sideRange)
P.distance = rr(spec.distance[1], spec.distance[2]) * math.clamp(P.dm or 1, 0.75, 2.5)
P.height = rr(spec.height[1], spec.height[2])
P.fov = rr(spec.fov[1], spec.fov[2])
seedSway(P, spec.swaySpeed or 0.55)
end,
update = function(P, t, dt, ctx)
local dir = smoothDir(P, ctx, dt, spec.turnRate or 1.35)
if dir.Magnitude < 0.05 then dir = Vector3.new(0, 0, -1) end
local right = Vector3.new(-dir.Z, 0, dir.X)
local u = math.clamp(t / math.max(S.cine.dur, 0.1), 0, 1)
local e = smoothstep(u)
local distance = P.distance * (1 + (spec.dolly or 0) * (e - 0.5))
local pos
if spec.path == "front" then
pos = ctx.pos + dir * distance + right * P.side
elseif spec.path == "side" then
pos = ctx.pos + right * distance + dir * P.side
elseif spec.path == "orbit" then
local angle = P.phase + (spec.turns or 0.12) * math.pi * 2 * e
local radial = Vector3.new(math.cos(angle), 0, math.sin(angle))
pos = ctx.pos + radial * distance + dir * P.side
elseif spec.path == "crane" then
local angle = P.phase + (spec.turns or 0.12) * math.pi * 2 * e
local radial = Vector3.new(math.cos(angle), 0, math.sin(angle))
pos = ctx.pos + radial * distance + right * P.side
else
pos = ctx.pos - dir * distance + right * P.side
end
local rise = (spec.rise or 0) * (e - 0.5)
pos = pos + Vector3.new(0, P.height + rise, 0) + sway(P, t, spec.swayAmp or 0.08)
local lookAt = ctx.head + dir * (spec.lookForward or 0)
local fov = math.clamp(P.fov + math.sin(e * math.pi) * (spec.fovBreath or 1.5), 26, 100)
local cf = CFrame.lookAt(pos, lookAt) * CFrame.Angles(0, 0, math.rad(spec.roll or 0) * math.sin(e * math.pi))
return cf, fov, closeDof(distance, spec.dofRange or 6)
end,
}
end
local STYLE_SHOTS = {
{ name = "RACE · LOW CHASE", style = "BALAP", path = "chase", distance = { 7, 10 }, height = { 0.3, 0.8 }, fov = { 48, 55 }, sideRange = 2, dolly = -0.08, swayAmp = 0.04, turnRate = 2.2, fovBreath = 1.2 },
{ name = "RACE · FRONT TRACK", style = "BALAP", path = "front", distance = { 9, 13 }, height = { 1, 2 }, fov = { 42, 50 }, sideRange = 2, dolly = 0.05, swayAmp = 0.04, turnRate = 2.4, fovBreath = 1 },
{ name = "RACE · SIDE SLIDER", style = "BALAP", path = "side", distance = { 8, 11 }, height = { 0.8, 1.8 }, fov = { 48, 56 }, sideRange = 6, dolly = -0.04, swayAmp = 0.035, turnRate = 2.5, fovBreath = 1 },
{ name = "WEDDING · SOFT AISLE DOLLY", style = "WEDDING", path = "dolly", distance = { 13, 18 }, height = { 2, 3 }, fov = { 52, 60 }, sideRange = 1.5, dolly = -0.28, swayAmp = 0.025, turnRate = 0.8, fovBreath = 0.7, lookForward = 0.2 },
{ name = "WEDDING · SLOW PORTRAIT ORBIT", style = "WEDDING", path = "orbit", distance = { 8, 11 }, height = { 2, 2.8 }, fov = { 48, 55 }, sideRange = 0.8, turns = 0.12, swayAmp = 0.025, turnRate = 0.9, fovBreath = 0.8, dofRange = 8 },
{ name = "WEDDING · GENTLE CRANE", style = "WEDDING", path = "crane", distance = { 14, 19 }, height = { 2, 3 }, fov = { 54, 62 }, sideRange = 1.2, turns = 0.08, rise = 3, swayAmp = 0.03, turnRate = 0.75, fovBreath = 0.8 },
{ name = "SANTAI · LAZY ORBIT", style = "SANTAI", path = "orbit", distance = { 9, 13 }, height = { 1.4, 2.4 }, fov = { 52, 62 }, sideRange = 1, turns = 0.09, swayAmp = 0.07, turnRate = 0.8, fovBreath = 1.1 },
{ name = "SANTAI · SHOULDER GLIDE", style = "SANTAI", path = "side", distance = { 7, 10 }, height = { 1.1, 2 }, fov = { 56, 64 }, sideRange = 3.2, dolly = 0.06, swayAmp = 0.06, turnRate = 1.05, fovBreath = 1 },
{ name = "SANTAI · EASY PULLBACK", style = "SANTAI", path = "dolly", distance = { 9, 12 }, height = { 1.3, 2.2 }, fov = { 50, 58 }, sideRange = 1.2, dolly = 0.24, swayAmp = 0.05, turnRate = 0.85, fovBreath = 0.8 },
{ name = "ESTETIK · GOLDEN REVEAL", style = "ESTETIK", path = "chase", distance = { 16, 22 }, height = { 2, 4 }, fov = { 46, 56 }, sideRange = 1.5, dolly = -0.22, rise = 1.2, swayAmp = 0.035, turnRate = 0.9, fovBreath = 1, roll = 1.5 },
{ name = "ESTETIK · DUTCH DREAM ORBIT", style = "ESTETIK", path = "orbit", distance = { 8, 11 }, height = { 1.8, 2.7 }, fov = { 44, 52 }, sideRange = 0.8, turns = -0.16, swayAmp = 0.035, turnRate = 1, fovBreath = 1.2, roll = 3, dofRange = 8 },
{ name = "ESTETIK · FLOATING CLOSE-UP", style = "ESTETIK", path = "front", distance = { 6, 8 }, height = { 1.3, 2.2 }, fov = { 34, 42 }, sideRange = 0.7, dolly = -0.12, swayAmp = 0.025, turnRate = 0.9, fovBreath = 0.5, dofRange = 9 },
{ name = "DANCE · RHYTHM SIDE ARC", style = "DANSA", path = "orbit", distance = { 8, 11 }, height = { 1, 2.2 }, fov = { 44, 54 }, sideRange = 1.5, turns = 0.22, swayAmp = 0.07, turnRate = 1.7, fovBreath = 2 },
{ name = "DANCE · GROOVE PUSH-IN", style = "DANSA", path = "dolly", distance = { 8, 12 }, height = { 0.8, 1.8 }, fov = { 40, 50 }, sideRange = 1, dolly = -0.22, swayAmp = 0.065, turnRate = 1.5, fovBreath = 2 },
{ name = "DANCE · LOW ORBIT SWEEP", style = "DANSA", path = "orbit", distance = { 7, 10 }, height = { 0.4, 1.1 }, fov = { 46, 56 }, sideRange = 1.2, turns = 0.28, rise = 0.8, swayAmp = 0.07, turnRate = 1.7, fovBreath = 1.8 },
{ name = "SPIN · SILK 360 ORBIT", style = "BERPUTAR", path = "orbit", distance = { 10, 13 }, height = { 1.5, 2.4 }, fov = { 48, 58 }, sideRange = 0.8, turns = 0.72, swayAmp = 0.025, turnRate = 1.15, fovBreath = 1, dofRange = 8 },
{ name = "SPIN · HALF-SPIN REVEAL", style = "BERPUTAR", path = "orbit", distance = { 12, 16 }, height = { 2, 3 }, fov = { 48, 56 }, sideRange = 1, turns = 0.5, dolly = -0.12, rise = 1.2, swayAmp = 0.03, turnRate = 0.9, fovBreath = 1 },
{ name = "SPIN · SPIRAL CRANE", style = "BERPUTAR", path = "crane", distance = { 12, 17 }, height = { 1, 2 }, fov = { 52, 62 }, sideRange = 1, turns = 0.36, rise = 4, swayAmp = 0.025, turnRate = 1, fovBreath = 1 },
{ name = "SMOOTH · ULTRA DOLLY IN", style = "SMOOTH", path = "dolly", distance = { 13, 18 }, height = { 1.6, 2.5 }, fov = { 48, 58 }, sideRange = 0.7, dolly = -0.3, swayAmp = 0.018, turnRate = 0.65, fovBreath = 0.6, dofRange = 8 },
{ name = "SMOOTH · FLOATING CRANE", style = "SMOOTH", path = "crane", distance = { 16, 22 }, height = { 1.5, 2.5 }, fov = { 54, 64 }, sideRange = 1, turns = 0.05, rise = 3.5, swayAmp = 0.02, turnRate = 0.55, fovBreath = 0.7 },
{ name = "SMOOTH · PARALLAX TRACK", style = "SMOOTH", path = "side", distance = { 9, 13 }, height = { 1.4, 2.4 }, fov = { 50, 60 }, sideRange = 4, dolly = -0.08, swayAmp = 0.02, turnRate = 0.65, fovBreath = 0.8 },
}
for _, spec in ipairs(STYLE_SHOTS) do
SHOTS[spec.name] = makeStyleShot(spec)
end

-- ═══════════════ 5 SHOT TAMBAHAN (ACTION / ANIME / CINEMA / DANCE) ═══════════════
SHOTS["ACTION · IMPACT SHAKE ZOOM"] = {
	cat = "CLOSE",
	style = "BALAP",
	face = "DEPAN",
	weights = { idle = 3.5, walk = 2.5, run = 2, vehicle = 1.5 },
	enter = function(ctx, P)
		P.dirMode = "look"
		P.dir = ctx.look
		P.d0 = rr(16, 20) * P.dm
		P.d1 = rr(6.5, 8.5) * P.dm
		P.h = rr(1.1, 1.7)
		P.fov0 = rr(64, 72)
		P.fov1 = rr(36, 44)
		P.shakeAmp = rr(0.35, 0.55)
		seedSway(P, 1.2)
	end,
	update = function(P, t, dt, ctx)
		local face = smoothDir(P, ctx, dt, 2.5)
		local k = smoothstep(t / math.max(S.cine.dur * 0.45, 0.1))
		local decay = math.exp(-t * 3.2)
		local shake = Vector3.new(
			math.sin(t * 48) * P.shakeAmp * decay,
			math.cos(t * 53) * P.shakeAmp * decay,
			math.sin(t * 41) * P.shakeAmp * 0.5 * decay
		)
		local d = P.d0 + (P.d1 - P.d0) * k
		local fov = P.fov0 + (P.fov1 - P.fov0) * k
		local p = ctx.pos + face * d + Vector3.new(0, P.h, 0) + shake
		return CFrame.lookAt(p, ctx.head), fov, closeDof(d, 4)
	end,
}

SHOTS["ACTION · BULLET TIME MATRIX"] = {
	cat = "BOTH",
	style = "BERPUTAR",
	face = "SAMPING",
	weights = { idle = 3.5, walk = 2, run = 1.5, vehicle = 1 },
	enter = function(ctx, P)
		P.r = rr(9, 13) * P.dm
		P.h0 = rr(0.4, 0.8)
		P.h1 = rr(2.4, 3.2)
		P.ang0 = rr(0, math.pi * 2)
		P.swing = (math.random() < 0.5 and -1 or 1) * math.rad(rr(140, 175))
		P.fov0 = rr(58, 66)
		P.fov1 = rr(34, 42)
		seedSway(P, 0.6)
	end,
	update = function(P, t, dt, ctx)
		local k = smoothstep(t / math.max(S.cine.dur, 0.1))
		local ang = P.ang0 + P.swing * k
		local h = P.h0 + (P.h1 - P.h0) * k
		local fov = P.fov0 + (P.fov1 - P.fov0) * k
		local p = ctx.pos + Vector3.new(math.cos(ang) * P.r, h, math.sin(ang) * P.r) + sway(P, t, 0.05)
		return CFrame.lookAt(p, ctx.head), fov, closeDof(P.r, 5)
	end,
}

SHOTS["ANIME · SPEED LINE DASH"] = {
	cat = "CLOSE",
	style = "ESTETIK",
	face = "DEPAN",
	weights = { idle = 3.5, walk = 2.5, run = 2, vehicle = 1.5 },
	enter = function(ctx, P)
		P.dirMode = "look"
		P.dir = ctx.look
		P.side = (math.random() < 0.5 and -1 or 1)
		P.ang0 = math.rad(135) * P.side
		P.ang1 = math.rad(15) * P.side
		P.r0 = rr(18, 24) * P.dm
		P.r1 = rr(5.5, 7.5) * P.dm
		P.h = rr(1.3, 1.9)
		P.fov0 = rr(75, 85)
		P.fov1 = rr(32, 38)
		seedSway(P, 0.5)
	end,
	update = function(P, t, dt, ctx)
		local face = smoothDir(P, ctx, dt, 2.2)
		local k = smoothstep(t / math.max(S.cine.dur * 0.65, 0.1))
		local ang = P.ang0 + (P.ang1 - P.ang0) * k
		local r = P.r0 + (P.r1 - P.r0) * k
		local dashDir = rotY(face, ang)
		local p = ctx.pos + dashDir * r + Vector3.new(0, P.h, 0) + sway(P, t, 0.04)
		local fov = P.fov0 + (P.fov1 - P.fov0) * k
		return CFrame.lookAt(p, ctx.head), fov, closeDof(r, 4)
	end,
}

SHOTS["CINEMA · TOP-DOWN SPIRAL"] = {
	cat = "BOTH",
	style = "BERPUTAR",
	face = "ATAS",
	weights = { idle = 3, walk = 2, run = 1.5, vehicle = 1.5 },
	enter = function(ctx, P)
		P.r0 = rr(4, 6) * P.dm
		P.r1 = rr(1.5, 2.5) * P.dm
		P.h0 = rr(16, 22)
		P.h1 = rr(6, 9)
		P.ang = rr(0, math.pi * 2)
		P.spd = (math.random() < 0.5 and -1 or 1) * math.rad(rr(45, 65))
		P.fov = rr(50, 60)
		seedSway(P, 0.5)
	end,
	update = function(P, t, dt, ctx)
		P.ang = P.ang + P.spd * dt
		local k = smoothstep(t / math.max(S.cine.dur, 0.1))
		local r = P.r0 + (P.r1 - P.r0) * k
		local h = P.h0 + (P.h1 - P.h0) * k
		local p = ctx.pos + Vector3.new(math.cos(P.ang) * r, h, math.sin(P.ang) * r)
		return CFrame.lookAt(p, ctx.head), P.fov, closeDof(h, 6)
	end,
}

SHOTS["DANCE · FIGURE-8 LOOP"] = {
	cat = "CLOSE",
	style = "DANSA",
	face = "DEPAN",
	weights = { idle = 4.5, walk = 1.5, run = 0.8, vehicle = 0.5 },
	dmK = 0.55,
	enter = function(ctx, P)
		P.dirMode = "look"
		P.dir = ctx.look
		P.dMid = rr(8.5, 11) * P.dm
		P.dAmp = rr(1.8, 2.6)
		P.wAmp = rr(3.5, 5) * P.dm
		P.hMid = rr(1.5, 2.1)
		P.hAmp = rr(0.4, 0.7)
		P.hz = rr(0.45, 0.65)
		P.fov = rr(44, 52)
		seedSway(P, 0.6)
	end,
	update = function(P, t, dt, ctx)
		local face = smoothDir(P, ctx, dt, 2)
		local perp = Vector3.new(-face.Z, 0, face.X)
		local ph = t * math.pi * 2 * P.hz
		local lateral = math.sin(ph) * P.wAmp
		local depth = P.dMid + math.sin(ph * 2) * P.dAmp
		local h = P.hMid + math.cos(ph * 2) * P.hAmp
		local p = ctx.pos + face * depth + perp * lateral + Vector3.new(0, h, 0) + sway(P, t, 0.05)
		return CFrame.lookAt(p, ctx.head), P.fov, closeDof(depth, 5)
	end,
}

-- ═══════════════ DETEKSI KERUMUNAN & PEMILIH SHOT ═══════════════
local function crowdCount(root)
if not root then
return 0
end
local origin = root.Position
local n = 0
local seen = {}
for _, pl in ipairs(Players:GetPlayers()) do
local c = pl.Character
if c then
seen[c] = true
if pl ~= LP then
local r = getRoot(c)
if r and (r.Position - origin).Magnitude <= CFG.CrowdRadius then
n = n + 1
end
end
end
end
for _, obj in ipairs(workspace:GetChildren()) do
if obj:IsA("Model") and not seen[obj] then
local hum = obj:FindFirstChildOfClass("Humanoid")
local r = getRoot(obj)
if hum and hum.Health > 0 and r and (r.Position - origin).Magnitude <= CFG.CrowdRadius then
n = n + 1
end
end
end
return n
end
local FACE_W = { DEPAN = 0.55, SAMPING = 0.2, BELAKANG = 0.2, ATAS = 0.05 }
local FACE_ORDER = { "DEPAN", "SAMPING", "BELAKANG", "ATAS" }
local function pickFaceShot(lib, bobotFn, last, W, ORDER)
W = W or FACE_W
ORDER = ORDER or FACE_ORDER
local groups, gtot = {}, {}
for _, g in ipairs(ORDER) do
groups[g] = {}
gtot[g] = 0
end
for name, def in pairs(lib) do
local w = bobotFn(name, def) or 0
if w > 0 and name ~= last then
local g = def.face or ORDER[1]
if not groups[g] then
g = ORDER[1]
end
table.insert(groups[g], { name = name, w = w })
gtot[g] = gtot[g] + w
end
end
local avail, atot = {}, 0
for _, g in ipairs(ORDER) do
if gtot[g] > 0 then
avail[g] = W[g]
atot = atot + W[g]
end
end
if atot <= 0 then
return nil
end
local roll = math.random() * atot
local chosen = nil
for _, g in ipairs(ORDER) do
if avail[g] then
roll = roll - avail[g]
if roll <= 0 then
chosen = g
break
end
end
end
chosen = chosen or ORDER[1]
local pool, total = groups[chosen], gtot[chosen]
if #pool == 0 or total <= 0 then
return nil
end
local r2 = math.random() * total
for _, it in ipairs(pool) do
r2 = r2 - it.w
if r2 <= 0 then
return it.name
end
end
return pool[1].name
end
local function pickShot(cat)
local ctx = cineCtx()
local name = pickFaceShot(SHOTS, function(n, def)
if not (def.cat == cat or def.cat == "BOTH") then
return 0
end
if def.far and not CFG.FarShots then
return 0
end
return def.weights[ctx.context] or 0
end, S.cine.lastName, FACE_W, FACE_ORDER)
if name then
return name
end
local pool, total = {}, 0
for name2, def in pairs(SHOTS) do
local w = (def.cat == cat or def.cat == "BOTH") and (def.weights[ctx.context] or 0) or 0
if def.far and not CFG.FarShots then
w = 0
end
if w > 0 then
table.insert(pool, { name = name2, w = w })
total = total + w
end
end
if #pool == 0 then
return "SLOW ORBIT 180"
end
local roll = math.random() * total
for _, it in ipairs(pool) do
roll = roll - it.w
if roll <= 0 then
return it.name
end
end
return pool[1].name
end
-- ═══════════════ PILIH SHOT MANUAL MULTI-SELECT (v1.0.15.1) ═══════════════
local SHOT_CATEGORIES = {
{ id = "BALAP", label = "🏁 BALAP" },
{ id = "WEDDING", label = "💍 WEDDING" },
{ id = "SANTAI", label = "☁ SANTAI" },
{ id = "ESTETIK", label = "✦ ESTETIK" },
{ id = "SMOOTH", label = "〰 SMOOTH" },
{ id = "CLOSE", label = "🎯 CLOSE (DEKAT)" },
{ id = "BOTH",  label = "🎬 BOTH (FLEKSIBEL)" },
{ id = "WIDE",  label = "🌄 WIDE (JAUH)" },
{ id = "FAR",   label = "🛰️ FAR (DRONE/TELE)" },
}
local function isDanceShot(name)
return name and (
name == "DANCE ORBIT CLOSE" or name == "BOUNCE PUSH-IN" or
name == "360 SPIN BASS DROP" or name == "LOW HERO BOB" or
name == "WHIP SPIN ORBIT" or name == "DUTCH DANCE SPIN" or
name == "PULSE DOLLY LOOP" or name == "CRANE GROOVE RISE"
)
end
local function getShotCategory(name, def)
if def.style then return def.style end
if isDanceShot(name) then return "DANSA" end
if def.far then return "FAR" end
if def.cat == "WIDE" then return "WIDE" end
return def.cat or "BOTH"
end
-- Buang 12 shot kategori Dance dan 5 shot kategori Berputar dari
-- auto-pool, pemilih manual, serta hitungan jumlah shot.
for name, def in pairs(SHOTS) do
local category = getShotCategory(name, def)
if category == "DANSA" or category == "BERPUTAR" then
SHOTS[name] = nil
end
end
function toggleManualShot(name)
if not name or not SHOTS[name] then return end
local list = S.cine.manualShots
local idx = nil
for i, n in ipairs(list) do
if n == name then idx = i break end
end
local added = false
if idx then
table.remove(list, idx)
else
table.insert(list, name)
added = true
end
if refreshShotList then refreshShotList() end
if added and S.mode == "CINE" then
startShot()
end
end
function clearManualShots()
S.cine.manualShots = {}
S.cine.loopTransition = nil
if refreshShotList then refreshShotList() end
end
function isAutoMode()
return #S.cine.manualShots == 0
end
function refreshShotList()
if not UI.shotList then return end
for _, ch in ipairs(UI.shotList:GetChildren()) do
if ch:IsA("TextButton") or ch:IsA("TextLabel") then
ch:Destroy()
end
end
local auto = isAutoMode()
local count = #S.cine.manualShots
local autoBtn = new("TextButton", {
Size = UDim2.new(1, 0, 0, 32),
BackgroundColor3 = auto and CFG.Neon1 or CFG.BGCard,
BackgroundTransparency = auto and 0.15 or 0.2,
BorderSizePixel = 0,
Font = Enum.Font.GothamBold,
Text = "🎲  AUTO (SEMUA " .. tostring((function() local n = 0 for _ in pairs(SHOTS) do n = n + 1 end return n end)()) .. " SHOT) — " .. (auto and "AKTIF ✓" or ("pilihan: " .. count)),
TextColor3 = auto and Color3.fromRGB(12, 12, 20) or CFG.TXT,
TextSize = 11,
AutoButtonColor = true,
LayoutOrder = 0,
ZIndex = 7,
}, UI.shotList)
corner(autoBtn, 10)
stroke(autoBtn, auto and CFG.Neon1 or CFG.Neon2, 1, 0.4)
autoBtn.MouseButton1Click:Connect(function()
clearManualShots()
end)
if not auto then
local clearBtn = new("TextButton", {
Size = UDim2.new(1, 0, 0, 26),
BackgroundColor3 = CFG.DANGER,
BackgroundTransparency = 0.25,
BorderSizePixel = 0,
Font = Enum.Font.GothamBold,
Text = "✕  CLEAR SEMUA PILIHAN (" .. count .. " shot)",
TextColor3 = Color3.fromRGB(255, 220, 220),
TextSize = 10,
AutoButtonColor = true,
LayoutOrder = 0,
ZIndex = 7,
}, UI.shotList)
corner(clearBtn, 8)
stroke(clearBtn, CFG.DANGER, 1, 0.3)
clearBtn.MouseButton1Click:Connect(function()
clearManualShots()
end)
end
local grouped = {}
for _, cat in ipairs(SHOT_CATEGORIES) do
grouped[cat.id] = {}
end
for name, def in pairs(SHOTS) do
local cat = getShotCategory(name, def)
if grouped[cat] then
table.insert(grouped[cat], name)
end
end
local order = 1
for _, cat in ipairs(SHOT_CATEGORIES) do
local shots = grouped[cat.id]
if #shots > 0 then
table.sort(shots)
local lbl = new("TextLabel", {
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 18),
Font = Enum.Font.GothamBold,
Text = cat.label .. " (" .. #shots .. ")",
TextColor3 = CFG.Neon2,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
LayoutOrder = order,
ZIndex = 7,
}, UI.shotList)
order = order + 1
for _, name in ipairs(shots) do
local isSel = false
for _, sel in ipairs(S.cine.manualShots) do
if sel == name then isSel = true break end
end
local b = new("TextButton", {
Size = UDim2.new(1, 0, 0, 26),
BackgroundColor3 = isSel and CFG.Neon1 or CFG.BGCard,
BackgroundTransparency = isSel and 0.2 or 0.3,
BorderSizePixel = 0,
Font = Enum.Font.GothamMedium,
Text = (isSel and "✓ " or "   ") .. name,
TextColor3 = isSel and Color3.fromRGB(12, 12, 20) or CFG.TXT,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
AutoButtonColor = true,
LayoutOrder = order,
ZIndex = 7,
}, UI.shotList)
corner(b, 8)
stroke(b, isSel and CFG.Neon1 or CFG.Neon2, 1, isSel and 0.2 or 0.75)
local shotName = name
b.MouseButton1Click:Connect(function()
toggleManualShot(shotName)
end)
order = order + 1
end
end
end
end
-- ═══════════════ START SHOT (v1.0.15.1 — multi-select + langsung main) ═══════════════
function startShot()
S.cine.loopTransition = nil
local ctx = cineCtx()
local name
if #S.cine.manualShots > 0 then
local list = S.cine.manualShots
local pool = {}
for _, n in ipairs(list) do
if SHOTS[n] and n ~= S.cine.lastName then
table.insert(pool, n)
end
end
if #pool == 0 then pool = list end
name = pool[math.random(1, #pool)]
else
local crowd = crowdCount(ctx.root)
local cat = (crowd >= 2) and "WIDE" or "CLOSE"
name = pickShot(cat)
end
local def = SHOTS[name]
S.cine.name = name
S.cine.lastName = name
S.cine.def = def
S.cine.t = 0
S.cine.dur = math.clamp(CFG.CineTempo + rr(-1.2, 1.2), 2.5, 10)
S.cine.char = ctx.char
S.cine.crowd = crowdCount(ctx.root)
local raw = math.min((ctx.distK or 1) * (1 + math.min(S.cine.crowd, 6) * 0.12), 2.1)
S.cine.P = { crowd = S.cine.crowd, dm = 1 + (raw - 1) * (def.dmK or 1), wide = false }
S.cine.lens = nil
if CFG.LensPool and #S.cine.manualShots == 0 then
local roll = math.random() * 100
local lens
if roll < 20 then
lens = { fov = rr(28, 40), dm = 0.85 }
elseif roll < 60 then
lens = { fov = rr(45, 60), dm = 1 }
elseif roll < 90 then
lens = { fov = rr(75, 95), dm = 1.5 }
else
lens = { fov = rr(105, 120), dm = 2.1 }
end
S.cine.lens = lens
S.cine.P.dm = math.clamp(S.cine.P.dm * lens.dm, 0.5, 3.2)
end
S.cine.smCf = nil
S.cine.bankYaw = nil
if def and def.enter then
def.enter(ctx, S.cine.P)
end
local L = S.cine.lens
if L and S.cine.P and not (S.cine.P.fov0 and S.cine.P.fov1) and not S.cine.P.noLens then
local f = S.cine.P.fov
if f then
S.cine.P.fov = math.clamp(f + (L.fov - f) * 0.8, 26, 120)
end
end
end
local function cineUpdate(dt)
if not S.cine.def then
startShot()
if not S.cine.def then
return
end
end
local ctx = cineCtx(dt)
if not ctx.root then
return
end
S.cine.t = S.cine.t + dt
if ctx.char ~= S.cine.char or S.cine.t >= S.cine.dur then
local blendSingleLoop = ctx.char == S.cine.char and S.cine.t >= S.cine.dur and #S.cine.manualShots == 1
local previousCFrame = Camera.CFrame
local previousFov = Camera.FieldOfView
startShot()
if blendSingleLoop and S.cine.def then
S.cine.loopTransition = {
from = previousCFrame,
fromFov = previousFov,
t = 0,
dur = math.clamp(S.cine.dur * 0.38, 1.35, 2.5),
}
end
end
local cf, fov, dofK = S.cine.def.update(S.cine.P, S.cine.t, dt, ctx)
fov = fov + math.sin(os.clock() * 1.2) * 1.2
local p = safeOrbit(ctx.head, cf.Position)
p = floorGuard(p)
if p ~= cf.Position then
cf = CFrame.new(p) * cf.Rotation
end
if S.cine.smCf then
cf = S.cine.smCf:Lerp(cf, 1 - math.exp(-CFG.CineSoft * dt))
end
local loopTransition = S.cine.loopTransition
if loopTransition then
loopTransition.t = loopTransition.t + dt
local a = math.clamp(loopTransition.t / loopTransition.dur, 0, 1)
local eased = a * a * (3 - 2 * a)
cf = loopTransition.from:Lerp(cf, eased)
fov = loopTransition.fromFov + (fov - loopTransition.fromFov) * eased
if a >= 1 then S.cine.loopTransition = nil end
end
S.cine.smCf = cf
Camera.CFrame = cf
local yawNow = math.atan2(-cf.LookVector.X, -cf.LookVector.Z)
local dYaw = yawNow - (S.cine.bankYaw or yawNow)
if dYaw > math.pi then
dYaw = dYaw - 2 * math.pi
elseif dYaw < -math.pi then
dYaw = dYaw + 2 * math.pi
end
S.cine.bankYaw = yawNow
local bankT = math.clamp((dYaw / math.max(dt, 0.001)) * 5, -7, 7)
S.cine.bank = (S.cine.bank or 0) + (bankT - (S.cine.bank or 0)) * math.min(1, dt * 5)
local nafas = math.sin(os.clock() * 0.7) * 1.6
Camera.CFrame = Camera.CFrame * CFrame.Angles(0, 0, math.rad((S.cine.bank or 0) + nafas))
Camera.FieldOfView = math.clamp(fov, CFG.CineFovMin, CFG.CineFovMax)
S.cine.dofK = dofK or 0
S.cine.focusDist = (Camera.CFrame.Position - ctx.head).Magnitude
end
-- ═══════════════ SPACE (TAHAN) = TURBO ═══════════════
local function bindSpace()
if boundSpace then return end
boundSpace = true
ContextActionService:BindAction("CAMERA_TURBO", function(_, state)
if state == Enum.UserInputState.Begin then
if S.mode == "FREE" and not UserInputService:GetFocusedTextBox() then
S.turbo = true
updateChip()
return Enum.ContextActionResult.Sink
end
elseif state == Enum.UserInputState.End then
if S.turbo then
S.turbo = false
updateChip()
end
end
return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.Space)
end
local function unbindSpace()
if not boundSpace then return end
boundSpace = false
S.turbo = false
pcall(function()
ContextActionService:UnbindAction("CAMERA_TURBO")
end)
end
-- ═══════════════ GANTI MODE KAMERA ═══════════════
local function mulaiTransisi()
if (CFG.ModeBlend or 0) > 0 then
S.trans = {
from = Camera.CFrame,
fromFov = Camera.FieldOfView,
t = 0,
dur = math.max(CFG.ModeBlend, 0.05),
}
end
end
function setMode(m)
if m ~= "NONE" and not S.master then return end
if m ~= "NONE" and S.mode == m then m = "NONE" end
if m ~= "NONE" then S.lastMode = m end
if S.mode == "NONE" and m ~= "NONE" then
S.savedCam = { CFrame = workspace.CurrentCamera.CFrame }
end
if S.mode == "FREE" or S.mode == "PRO" then unbindSpace() end
S.mode = m
S.cursorPinned = false
-- v1.0.19: ikon bawaan disembunyikan saat kamera aktif; custom dot tetap terlihat
pcall(function()
UserInputService.MouseIconEnabled = (m ~= "NONE")
end)
S.cine.loopTransition = nil
lastFreePos = nil
S.exitGlide = nil
refreshCamFilter()
if m == "NONE" then
S.fly = nil
S.proGlide = nil
S.turbo = false
setAnchorState()
S.cine.def = nil
S.cine.dofK = 0
if S.savedCam then
local sc = S.savedCam
S.savedCam = nil
local hrpX = getRoot(myChar())
if hrpX and (CFG.ExitBlend or 0) > 0 then
Camera.CameraType = Enum.CameraType.Scriptable
S.exitGlide = {
from = Camera.CFrame,
fromFov = Camera.FieldOfView,
rot = sc.CFrame - sc.CFrame.Position,
rel = sc.CFrame.Position - hrpX.Position,
cf = sc.CFrame,
t = 0,
dur = math.max(CFG.ExitBlend, 0.05),
}
else
Camera.CameraType = Enum.CameraType.Scriptable
Camera.CFrame = sc.CFrame
task.defer(function()
Camera.CameraType = Enum.CameraType.Custom
local hum = getHum(myChar())
if hum then Camera.CameraSubject = hum end
Camera.FieldOfView = CFG.FOV
end)
end
else
Camera.CameraType = Enum.CameraType.Custom
local hum = getHum(myChar())
if hum then Camera.CameraSubject = hum end
Camera.FieldOfView = CFG.FOV
end
elseif m == "FREE" then
local camCF = workspace.CurrentCamera.CFrame
local look = camCF.LookVector
S.freePos = camCF.Position
S.yaw = math.atan2(-look.X, -look.Z)
S.pitch = math.asin(math.clamp(look.Y, -1, 1))
S.yawT = S.yaw
S.pitchT = S.pitch
S.freeVel = Vector3.new(0, 0, 0)
S.aimY = nil
S.fly = nil
S.turbo = false
Camera.CameraType = Enum.CameraType.Scriptable
mulaiTransisi()
setAnchorState()
bindSpace()
elseif m == "PRO" then
local camCF = workspace.CurrentCamera.CFrame
local look = camCF.LookVector
S.proYaw = math.atan2(-look.X, -look.Z)
S.proPitch = math.clamp(math.asin(math.clamp(look.Y, -1, 1)), -1.35, 1.35)
S.proYawT = S.proYaw
S.proPitchT = S.proPitch
local subjRoot = getRoot(getSubjectChar())
if subjRoot then
S.proPivot = subjRoot.Position + Vector3.new(0, 1.5, 0)
S.proDist = math.clamp((camCF.Position - S.proPivot).Magnitude, (CFG.ProMinDist or 2), (CFG.ProMaxDist or 80))
else
S.proPivot = nil
S.proDist = 14
end
S.proDistT = S.proDist
S.proPos = camCF.Position
S.proCF = nil
S.proPivotVel = Vector3.new(0, 0, 0)
S.proGlide = nil
S.proOrbitFade = 0
S.proLastInput = os.clock()
Camera.CameraType = Enum.CameraType.Scriptable
mulaiTransisi()
setAnchorState()
bindSpace()
elseif m == "CINE" then
Camera.CameraType = Enum.CameraType.Scriptable
mulaiTransisi()
S.cine.def = nil
S.cine.smCf = nil
setAnchorState()
end
refreshModeUI()
updateChip()
applyLetterbox()
applyUIVisibility()
end
-- ═══════════════ CAPSLOCK = MASTER ═══════════════
function setMaster(on)
S.master = on and true or false
S.uiHidden = false
if UI.sub then
UI.sub.Text = S.master and "v1.0.27 · MASTER ON · 1/2/3 = MODE" or "v1.0.27 · CAPSLOCK OFF — keybind kamera terkunci"
end
if S.master then
S.gerakMode = nil
setAnchorState()
applyUIVisibility()
else
if S.mode ~= "NONE" then setMode("NONE") end
if UI.tg.BlurFoto then
UI.tg.BlurFoto.Set(false)
else
S.foto.dof = false
end
if S.locked then
S.locked = false
S.lockPlayer = nil
refreshTargetList()
if UI.updateLockBtn then UI.updateLockBtn() end
end
S.rmb = false
S.cursorPinned = false
S.turbo = false
S.ctrlDown = false
S.gerakMode = nil
setAnchorState()
applyUIVisibility()
pcall(function()
UserInputService.MouseBehavior = Enum.MouseBehavior.Default
UserInputService.MouseIconEnabled = true
end)
end
end
-- ═══════════════ INPUT KEYBIND ═══════════════
table.insert(CONNS, UserInputService.InputBegan:Connect(function(input, gp)
if input.UserInputType == Enum.UserInputType.MouseButton2 then
if S.mode == "FREE" or S.mode == "PRO" then
S.rmb = true
S.cursorPinned = true
local p = input.Position
S.cursorPos = Vector2.new(p.X, p.Y)
if UI.cursorDot then
UI.cursorDot.Position = UDim2.fromOffset(S.cursorPos.X, S.cursorPos.Y)
UI.cursorDot.Visible = true
end
pcall(function()
UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
end)
end
return
end
if gp then return end
local kc = input.KeyCode
if input.UserInputType == Enum.UserInputType.Keyboard and kc then
keys[kc] = true
if kc == Enum.KeyCode.W or kc == Enum.KeyCode.S or kc == Enum.KeyCode.A
or kc == Enum.KeyCode.D or kc == Enum.KeyCode.Q or kc == Enum.KeyCode.E then
S.fly = nil
end
end
if kc == Enum.KeyCode.CapsLock then
setMaster(not S.master)
return
end
if kc == Enum.KeyCode.T then toggleCahaya() return end
if kc == Enum.KeyCode.G then togglePanel() return end
if kc == Enum.KeyCode.P then toggleGerak() return end
if kc == Enum.KeyCode.K then
local now = os.clock()
if now - S.lastK < 2 then
unloadAll()
else
S.lastK = now
end
return
end
if not S.master then return end
if kc == Enum.KeyCode.One then setMode("FREE")
elseif kc == Enum.KeyCode.Two then setMode("PRO")
elseif kc == Enum.KeyCode.Three then setMode("CINE")
elseif kc == Enum.KeyCode.F then toggleLock()
elseif kc == Enum.KeyCode.C then doTeleport()
elseif kc == Enum.KeyCode.H then toggleHideUI()
elseif kc == Enum.KeyCode.LeftControl then S.ctrlDown = true
end
end))
table.insert(CONNS, UserInputService.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton2 then
S.rmb = false
S.cursorPinned = false
pcall(function()
UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end)
updateCameraCursor()
end
if input.KeyCode then
keys[input.KeyCode] = nil
if input.KeyCode == Enum.KeyCode.LeftControl then S.ctrlDown = false end
end
end))
table.insert(CONNS, UserInputService.WindowFocusReleased:Connect(function()
table.clear(keys)
S.rmb = false
S.cursorPinned = false
S.turbo = false
S.ctrlDown = false
pcall(function()
UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end)
end))
table.insert(CONNS, UserInputService.InputChanged:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseMovement then
if S.rmb and (S.mode == "FREE" or S.mode == "PRO") then
local dx, dy = input.Delta.X, input.Delta.Y
local sens = CFG.MouseSens * 0.02
if S.mode == "FREE" then
S.fly = nil
S.yawT = S.yawT - dx * sens
S.pitchT = math.clamp(S.pitchT - dy * sens, -1.45, 1.45)
else
S.proYawT = S.proYawT - dx * sens
S.proPitchT = math.clamp(S.proPitchT - dy * sens, -1.35, 1.35)
S.proLastInput = os.clock()
end
end
elseif input.UserInputType == Enum.UserInputType.MouseWheel then
local z = input.Position.Z
if S.mode == "FREE" then
CFG.FOV = math.clamp(CFG.FOV - z * 3, 30, 105)
if UI.fovSlider then UI.fovSlider.Set(CFG.FOV) end
elseif S.mode == "PRO" then
S.proDistT = math.clamp(S.proDistT - z * 2.5, (CFG.ProMinDist or 2), (CFG.ProMaxDist or 80))
end
end
end))
-- ═══════════════ LOOP RENDER ═══════════════
local lockCheck = 0
local camFilterCheck = 0
table.insert(CONNS, RunService.RenderStepped:Connect(function(dt)
dt = math.min(dt, 0.066)
Camera = workspace.CurrentCamera
updateCameraCursor()
if S.mode ~= "NONE" and Camera.CameraType ~= Enum.CameraType.Scriptable then
Camera.CameraType = Enum.CameraType.Scriptable
end
if os.clock() - camFilterCheck > 0.5 then
camFilterCheck = os.clock()
refreshCamFilter()
end
if S.locked and S.lockMode ~= "SENDIRI" and os.clock() - lockCheck > 0.5 then
lockCheck = os.clock()
local c = S.lockPlayer and S.lockPlayer.Parent and S.lockPlayer.Character or nil
local h = c and getHum(c) or nil
if not (c and h and h.Health > 0) then
if S.lockMode == "AUTO" then
local best = findNearestPlayer()
if best then
S.lockPlayer = best
S.selected = best
updateChip()
refreshTargetList()
if UI.updateLockBtn then UI.updateLockBtn() end
end
else
S.locked = false
S.lockPlayer = nil
updateChip()
refreshTargetList()
if UI.updateLockBtn then UI.updateLockBtn() end
end
end
end
if S.mode == "FREE" then freeUpdate(dt)
elseif S.mode == "PRO" then proUpdate(dt)
elseif S.mode == "CINE" then cineUpdate(dt)
end
if S.trans then
local tr = S.trans
tr.t = tr.t + dt
local a = math.min(tr.t / tr.dur, 1)
local e = a * a * (3 - 2 * a)
Camera.CFrame = tr.from:Lerp(Camera.CFrame, e)
Camera.FieldOfView = tr.fromFov + (Camera.FieldOfView - tr.fromFov) * e
if a >= 1 then S.trans = nil end
end
if S.exitGlide then
local g = S.exitGlide
g.t = g.t + dt
local a = math.min(g.t / g.dur, 1)
local e = a * a * (3 - 2 * a)
local hrpE = getRoot(myChar())
if hrpE then
g.cf = CFrame.new(hrpE.Position + g.rel) * g.rot
end
Camera.CFrame = g.from:Lerp(g.cf, e)
Camera.FieldOfView = g.fromFov + (CFG.FOV - g.fromFov) * e
if a >= 1 then
S.exitGlide = nil
Camera.CameraType = Enum.CameraType.Custom
local humE = getHum(myChar())
if humE then Camera.CameraSubject = humE end
Camera.FieldOfView = CFG.FOV
end
end
applyDof(dt)
end))
table.insert(CONNS, RunService.Heartbeat:Connect(function()
local now = os.clock()
local hum = getHum(myChar())
local root = getRoot(myChar())
local moved = false
if root then
    local position = root.Position
    if not EMOTE_LAST_ROOT_POS then
        EMOTE_LAST_ROOT_POS = position
        EMOTE_LAST_ROOT_CHECK = now
    elseif now - EMOTE_LAST_ROOT_CHECK >= 0.15 then
        local delta = position - EMOTE_LAST_ROOT_POS
        moved = Vector3.new(delta.X, 0, delta.Z).Magnitude >= 0.14 or math.abs(delta.Y) >= 0.28
        EMOTE_LAST_ROOT_POS = position
        EMOTE_LAST_ROOT_CHECK = now
    end
else
    EMOTE_LAST_ROOT_POS = nil
    EMOTE_LAST_ROOT_CHECK = now
end
if moved then
    EMOTE_LAST_MOVE_AT = now
    EMOTE_AUTO_INDEX = 0
    EMOTE_AUTO_RETRY_AT = 0
    EMOTE_MANUAL_OVERRIDE = false
    EMOTE_SYNC_ENABLED = false
    EMOTE_SYNC_LAST_NAME = nil
    if updateEmoteSyncButton then updateEmoteSyncButton() end
    if EMOTE_ACTIVE_TRACK then stopSingleEmote("karakter bergerak") end
    -- v1.0.27: hentikan replay SYNC KE AKU saat karakter bergerak (emote
    -- sumber hilang, tidak ada yang bisa di-copy).
    if SYNCAKU_USER_ACTIVE then
        syncakuClearApplied()
    end
end

-- Sync berkelanjutan: target boleh berganti emote; jika target berhenti,
-- track lokal yang sedang berjalan tidak dihentikan.
if EMOTE_SYNC_ENABLED and now >= EMOTE_SYNC_NEXT_CHECK then
    EMOTE_SYNC_NEXT_CHECK = now + EMOTE_SYNC_CHECK_INTERVAL
    local target = EMOTE_SYNC_TARGET
    if not target or target.Parent ~= Players then
        EMOTE_SYNC_ENABLED = false
        EMOTE_SYNC_LAST_NAME = nil
        if updateEmoteSyncButton then updateEmoteSyncButton() end
    else
        local targetName, targetTrack, animationId = findPlayingCatalogEmote(target)
        if targetName and targetTrack and animationId and targetName ~= EMOTE_SYNC_LAST_NAME then
            local syncData = { timePosition = 0, speed = 1, capturedAt = os.clock(), animationId = animationId }
            pcall(function() syncData.timePosition = targetTrack.TimePosition end)
            pcall(function() syncData.speed = targetTrack.Speed end)
            if playSingleEmote(targetName, syncData, "sync") then
                EMOTE_SYNC_LAST_NAME = targetName
                setEmoteStatus("SYNC LIVE @" .. target.Name .. " · " .. targetName)
            end
        end
    end
end

-- v1.0.27: SYNC KE AKU multi-select — bila aktif, ikuti perubahan emote kita
-- secara real-time ke semua pemain terpilih (visual di layar kita).
if SYNCAKU_USER_ACTIVE then
    syncakuApplyToSelected()
end

if not CFG.AutoIdleEmote then
    EMOTE_AUTO_INDEX = 0
    if EMOTE_ACTIVE_TRACK and EMOTE_ACTIVE_SOURCE == "auto" then
        stopSingleEmote("auto-emote dimatikan")
    end
end

local track = EMOTE_ACTIVE_TRACK
if track then
    if not hum or hum.Health <= 0 then
        stopSingleEmote("karakter hilang")
    elseif not moved then
        local ok, playing = pcall(function() return track.IsPlaying end)
        if (not ok or not playing) and now >= EMOTE_STARTING_UNTIL then
            local source = EMOTE_ACTIVE_SOURCE
            stopSingleEmote("selesai")
            if source == "auto" and not EMOTE_MANUAL_OVERRIDE and not EMOTE_SYNC_ENABLED then
                task.defer(function()
                    if not EMOTE_ACTIVE_TRACK and not EMOTE_MANUAL_OVERRIDE and not EMOTE_SYNC_ENABLED then
                        playNextIdleEmote()
                    end
                end)
            end
        end
    end
end

-- Mulai urutan otomatis sesudah karakter benar-benar diam 10 detik.
if CFG.AutoIdleEmote and hum and hum.Health > 0 and not moved and not EMOTE_ACTIVE_TRACK
    and not EMOTE_MANUAL_OVERRIDE and not EMOTE_SYNC_ENABLED
    and now - EMOTE_LAST_MOVE_AT >= EMOTE_AUTO_IDLE_SECONDS
    and now >= EMOTE_AUTO_RETRY_AT then
    playNextIdleEmote()
end
end))
-- ═══════════════ EMOTE VIA CHAT v1.0.25 (/e X.Y) ═══════════════
-- Format: /e 1.1 s/d /e 1.23 = emote urutan ke Y dari daftar kiriman.
-- Nomor mengikuti urutan daftar yang tampil. Angka depan X bebas — hanya
-- penanda supaya TIDAK bentrok dengan emote bawaan Roblox (/e 1 s/d /e 8
-- tanpa titik tetap jalan normal). /e 0.0 = hentikan emote script.
-- Ketik kode yang sama lagi = toggle stop. Emote manual tidak diganti auto
-- sequence sampai karakter bergerak; input kamera tidak dianggap gerak badan.
-- ═══════════════ EMOTE SYNC TARGET INDEPENDEN ═══════════════
local function handleEmoteChat(msg)
    local teks = tostring(msg or "")
    local x, y = teks:match("^%s*/e%s*(%d+)%.(%d+)%s*$")
    if not x then return end
    x, y = tonumber(x), tonumber(y)
    if y == 0 then
        EMOTE_SYNC_ENABLED = false
        EMOTE_SYNC_LAST_NAME = nil
        EMOTE_MANUAL_OVERRIDE = true
        if updateEmoteSyncButton then updateEmoteSyncButton() end
        stopSingleEmote("via chat /e 0.0")
        notify("Emote script dihentikan (/e 0.0)")
        return
    end
    local namaEmoteChat = EMOTE_URUTAN[y]
    if not namaEmoteChat then
        notify("/e " .. x .. "." .. y .. " tidak ada — daftar 1 s/d " .. #EMOTE_URUTAN)
        return
    end
    if EMOTE_ACTIVE_TRACK and EMOTE_CHAT_KODE == y then
        EMOTE_SYNC_ENABLED = false
        EMOTE_SYNC_LAST_NAME = nil
        EMOTE_MANUAL_OVERRIDE = true
        if updateEmoteSyncButton then updateEmoteSyncButton() end
        stopSingleEmote("via chat (toggle)")
        notify("Emote dihentikan: " .. namaEmoteChat)
        return
    end
    if playSingleEmote(namaEmoteChat) then
        EMOTE_CHAT_KODE = y
        notify("Emote via chat: /e " .. x .. "." .. y .. " = " .. namaEmoteChat .. (EMOTE_LOOP and " · loop" or ""))
    end
end
-- Dukungan chat lama.
table.insert(CONNS, LP.Chatted:Connect(handleEmoteChat))
-- Dukungan TextChatService modern Roblox. pcall menjaga script tetap jalan
-- pada executor/game yang tidak mengekspos event MessageReceived.
pcall(function()
    if TextChatService and TextChatService.MessageReceived then
        table.insert(CONNS, TextChatService.MessageReceived:Connect(function(message)
            if message and message.TextSource and message.TextSource.UserId == LP.UserId then
                handleEmoteChat(message.Text)
            end
        end))
    end
end)

-- ═══════════════ RESPAWN & PEMAIN KELUAR ═══════════════
table.insert(CONNS, Players.PlayerAdded:Connect(function()
    task.defer(function()
        if refreshEmoteSyncPlayerList then refreshEmoteSyncPlayerList() end
    end)
end))
table.insert(CONNS, LP.CharacterAdded:Connect(function(c)
stopSingleEmote("respawn")
task.wait(0.5)
setAnchorState()
if UI.emoteRig then refreshEmoteList(false) end
if S.mode == "NONE" then
local hum = getHum(c)
if hum and workspace.CurrentCamera.CameraSubject ~= hum then
workspace.CurrentCamera.CameraSubject = hum
end
end
-- v1.0.27: setelah respawn, replay SYNC KE AKU otomatis di-reapply oleh
-- Heartbeat (syncakuApplyToSelected) bila masih aktif. Bersihkan track
-- lama yang mungkin menempel di karakter lama.
if SYNCAKU_USER_ACTIVE then
    pcall(function() syncakuClearApplied() end)
end
end))
table.insert(CONNS, Players.PlayerRemoving:Connect(function(pl)
if EMOTE_SYNC_TARGET == pl then
EMOTE_SYNC_TARGET = nil
EMOTE_SYNC_ENABLED = false
EMOTE_SYNC_LAST_NAME = nil
updateEmoteSyncTargetButton()
if updateEmoteSyncButton then updateEmoteSyncButton() end
if EMOTE_ACTIVE_SYNC then setEmoteStatus("Target keluar; emote lokal tetap berjalan sampai STOP atau bergerak") end
end
if refreshEmoteSyncPlayerList then refreshEmoteSyncPlayerList() end
if S.lockPlayer == pl then
if S.lockMode == "AUTO" then
local best = findNearestPlayer()
if best then
S.lockPlayer = best
S.selected = best
else
S.locked = false
S.lockPlayer = nil
end
else
S.locked = false
S.lockPlayer = nil
end
updateChip()
if UI.updateLockBtn then UI.updateLockBtn() end
end
if S.selected == pl then S.selected = nil end
refreshTargetList()
-- v1.0.27: lepas pilihan & replay SYNC KE AKU untuk pemain yang keluar.
SYNCAKU_SELECTED[pl] = nil
syncakuClearOne(pl)
if syncakuRefreshList then syncakuRefreshList() end
if refreshSyncakuButton then refreshSyncakuButton() end
end))
local vpConnCam = workspace.CurrentCamera
table.insert(CONNS, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
Camera = workspace.CurrentCamera
if Camera and Camera ~= vpConnCam then vpConnCam = Camera end
end))
-- ═══════════════ UNLOAD ═══════════════
function unloadAll()
unloadDone = true
pcall(function() stopSingleEmote("unload") end)
-- v1.0.27: matikan SYNC KE AKU dan bersihkan semua replay yang kita buat.
pcall(function() syncakuClearApplied() end)
SYNCAKU_USER_ACTIVE = false
SYNCAKU_SELECTED = {}
for _, c in ipairs(CONNS) do
pcall(function() c:Disconnect() end)
end
table.clear(CONNS)
unbindSpace()
pcall(function()
ContextActionService:UnbindAction("CAMERA_TURBO")
ContextActionService:UnbindAction("CAMERA_SPACE")
ContextActionService:UnbindAction("SIIILAU_TURBO")
end)
pcall(function()
matikanCahaya(true)
end)
pcall(function() DOF:Destroy() end)
pcall(function()
Camera.CameraType = Enum.CameraType.Custom
local hum = getHum(myChar())
if hum then Camera.CameraSubject = hum end
Camera.FieldOfView = 70
UserInputService.MouseBehavior = Enum.MouseBehavior.Default
UserInputService.MouseIconEnabled = true
end)
pcall(function()
lebaskanKarakter()
S.trans = nil
S.exitGlide = nil
end)
pcall(function()
local hrp = getRoot(myChar())
if hrp then
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.Anchored = false
end
end)
pcall(function()
gui:Destroy()
end)
_G.CAMERA_V101_UNLOAD = nil
_G.SIIILAU_CAM_UNLOAD = nil
print("[CAMERA v1.0.27] script dihapus — sampai jumpa!")
end
_G.CAMERA_V101_UNLOAD = unloadAll
-- ═══════════════ INISIALISASI ═══════════════
setAnchorState()
updateChip()
refreshTargetList()
refreshModeUI()
applyLetterbox()
applyUIVisibility()
task.defer(function()
if refreshShotList then refreshShotList() end
if refreshEmoteList then refreshEmoteList(true) end
end)
dbg("3: SEMUA SIAP — tekan G untuk buka panel")
