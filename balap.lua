--// RaceExecutor_v2.lua (Client-Side / Executor Ready)
--// Fitur: Auto-Save Start/Finis, Checkpoint/Start/Finis Bebas Diatur,
--// Keybind G/M/R, Draggable & Resizable UI, Anti-Curi Start & DNF,
--// Tabel Podium Top 1-3 (Display Name, @Username, Waktu, Selisih).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Bersihkan instance lama jika dijalankan ulang
local oldGui = playerGui:FindFirstChild("ExecutorRaceV2UI")
if oldGui then oldGui:Destroy() end

local oldArena = workspace:FindFirstChild("ExecutorRaceArenaV2")
if oldArena then oldArena:Destroy() end

--// ================= KONFIGURASI =================
local CONFIG = {
    SAVE_FILE = "race_default_coords_v2.json",
    COUNTDOWN_SECONDS = 3, -- Keybind M: 3-2-1-GO
    MAX_RACE_SECONDS = 120, -- Batas waktu sebelum otomatis DNF
    TUBE_RADIUS = 18,
    TUBE_HEIGHT = 20,
    TUBE_SEGMENTS = 18,
    DEFAULT_FINISH_OFFSET = -150,
}

--// ================= SERIALISASI & AUTO-SAVE =================
local function cframeToTable(cf)
    return { cf:GetComponents() }
end

local function tableToCFrame(t)
    if type(t) == "table" and #t == 12 then
        return CFrame.new(unpack(t))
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
local savedCheckpoints = {} -- Array of CFrame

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
local state = "IDLE" -- IDLE | INVITING | COUNTDOWN | RACING | FINISHED
local raceStartTime = 0
local agreedPlayers = {} -- [userId] = Player
local hasFinished = {} -- [userId] = true
local finishRecords = {} -- { {player, displayName, username, time} }
local checkpointProgress = {} -- [userId] = nextIndex

local arenaFolder = Instance.new("Folder")
arenaFolder.Name = "ExecutorRaceArenaV2"
arenaFolder.Parent = workspace

local tubeParts = {}
local markerParts = {}
local connections = {}
local countdownToken = 0

--// ================= UI ROOT & PANEL (G) =================
local gui = Instance.new("ScreenGui")
gui.Name = "ExecutorRaceV2UI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function addCorner(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = inst
end

local function makeBtn(parent, name, text, bgColor)
    local b = Instance.new("TextButton")
    b.Name = name
    b.BackgroundColor3 = bgColor
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Text = text
    b.AutoButtonColor = true
    b.Parent = parent
    addCorner(b, 7)
    return b
end

local mainPanel = Instance.new("Frame")
mainPanel.Name = "MainPanel"
mainPanel.Size = UDim2.fromOffset(310, 390)
mainPanel.Position = UDim2.new(0, 18, 0.5, -195)
mainPanel.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
mainPanel.BackgroundTransparency = 0.06
mainPanel.BorderSizePixel = 0
mainPanel.ClipsDescendants = true
mainPanel.Parent = gui
addCorner(mainPanel, 10)

-- Top Bar (Drag)
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 34)
topBar.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
topBar.BorderSizePixel = 0
topBar.Parent = mainPanel

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -40, 1, 0)
titleLbl.Position = UDim2.fromOffset(10, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.TextColor3 = Color3.fromRGB(255, 215, 85)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 13
titleLbl.Text = "RACE CONTROL [G] | [M] GO | [R] RESET"
titleLbl.Parent = topBar

local btnClosePanel = Instance.new("TextButton")
btnClosePanel.Size = UDim2.fromOffset(26, 26)
btnClosePanel.Position = UDim2.new(1, -30, 0, 4)
btnClosePanel.BackgroundColor3 = Color3.fromRGB(175, 55, 55)
btnClosePanel.TextColor3 = Color3.new(1, 1, 1)
btnClosePanel.Font = Enum.Font.GothamBold
btnClosePanel.TextSize = 13
btnClosePanel.Text = "X"
btnClosePanel.Parent = topBar
addCorner(btnClosePanel, 6)

-- Resize Handle (Kanan Bawah)
local resizeHandle = Instance.new("TextButton")
resizeHandle.Name = "ResizeHandle"
resizeHandle.Size = UDim2.fromOffset(18, 18)
resizeHandle.Position = UDim2.new(1, -18, 1, -18)
resizeHandle.BackgroundColor3 = Color3.fromRGB(70, 82, 105)
resizeHandle.TextColor3 = Color3.new(1, 1, 1)
resizeHandle.Font = Enum.Font.GothamBold
resizeHandle.TextSize = 10
resizeHandle.Text = "↘"
resizeHandle.Parent = mainPanel
addCorner(resizeHandle, 4)

-- Konten Panel
local contentHolder = Instance.new("ScrollingFrame")
contentHolder.Name = "Content"
contentHolder.Size = UDim2.new(1, -16, 1, -58)
contentHolder.Position = UDim2.fromOffset(8, 40)
contentHolder.BackgroundTransparency = 1
contentHolder.ScrollBarThickness = 4
contentHolder.CanvasSize = UDim2.fromOffset(0, 460)
contentHolder.Parent = mainPanel

local statusInfo = Instance.new("TextLabel")
statusInfo.Size = UDim2.new(1, 0, 0, 44)
statusInfo.BackgroundColor3 = Color3.fromRGB(25, 30, 42)
statusInfo.TextColor3 = Color3.fromRGB(215, 225, 240)
statusInfo.Font = Enum.Font.GothamMedium
statusInfo.TextSize = 12
statusInfo.TextWrapped = true
statusInfo.Text = "Status: IDLE | CP: 0 | Auto-Save: " .. (canUseFileIO() and "ON (File)" or "ON (Session)")
statusInfo.Parent = contentHolder
addCorner(statusInfo, 7)

local function placeGridBtn(btn, y, xHalf, wHalf, h)
    btn.Position = UDim2.new(xHalf, xHalf == 0 and 0 or 4, 0, y)
    btn.Size = UDim2.new(wHalf, xHalf == 0 and -4 or -4, 0, h or 32)
end

-- Tombol Koordinat
local btnSetStart = makeBtn(contentHolder, "SetStart", "SET START (AUTO-SAVE)", Color3.fromRGB(52, 108, 200))
placeGridBtn(btnSetStart, 52, 0, 0.5, 32)

local btnSetFinish = makeBtn(contentHolder, "SetFinish", "SET FINIS (AUTO-SAVE)", Color3.fromRGB(65, 130, 215))
placeGridBtn(btnSetFinish, 52, 0.5, 0.5, 32)

local btnAddCP = makeBtn(contentHolder, "AddCP", "+ TAMBAH CHECKPOINT", Color3.fromRGB(85, 95, 130))
placeGridBtn(btnAddCP, 90, 0, 0.65, 30)

local btnClearCP = makeBtn(contentHolder, "ClearCP", "HAPUS CP", Color3.fromRGB(130, 65, 75))
placeGridBtn(btnClearCP, 90, 0.65, 0.35, 30)

-- Tombol Sesi Balap
local btnBroadcastInvite = makeBtn(contentHolder, "Invite", "BROADCAST UNDANGAN BALAP", Color3.fromRGB(38, 165, 88))
placeGridBtn(btnBroadcastInvite, 128, 0, 1, 34)

local btnStartCountdownM = makeBtn(contentHolder, "StartM", "MULAI COUNTDOWN [M]", Color3.fromRGB(210, 145, 30))
placeGridBtn(btnStartCountdownM, 168, 0, 0.5, 32)

local btnResetR = makeBtn(contentHolder, "ResetR", "RESET SESI [R]", Color3.fromRGB(175, 65, 65))
placeGridBtn(btnResetR, 168, 0.5, 0.5, 32)

local btnTogglePodium = makeBtn(contentHolder, "TogglePodium", "PODIUM TOP 1-3 (HOST)", Color3.fromRGB(115, 70, 190))
placeGridBtn(btnTogglePodium, 206, 0, 1, 32)

--// ================= TABEL PODIUM PREMIUM (TOP 1-3 HOST) =================
local podiumFrame = Instance.new("Frame")
podiumFrame.Name = "PodiumTop3Frame"
podiumFrame.Size = UDim2.fromOffset(640, 225)
podiumFrame.Position = UDim2.new(0.5, -320, 0.5, -112)
podiumFrame.BackgroundColor3 = Color3.fromRGB(15, 18, 28)
podiumFrame.BackgroundTransparency = 0.04
podiumFrame.Visible = false
podiumFrame.ZIndex = 10
podiumFrame.Parent = gui
addCorner(podiumFrame, 12)

local podiumTitle = Instance.new("TextLabel")
podiumTitle.Size = UDim2.new(1, -50, 0, 36)
podiumTitle.Position = UDim2.fromOffset(14, 6)
podiumTitle.BackgroundTransparency = 1
podiumTitle.TextXAlignment = Enum.TextXAlignment.Left
podiumTitle.TextColor3 = Color3.fromRGB(255, 215, 70)
podiumTitle.Font = Enum.Font.GothamBold
podiumTitle.TextSize = 16
podiumTitle.Text = "PODIUM RESMI (TOP 1–3 • HOST VIEW)"
podiumTitle.Parent = podiumFrame

local btnClosePodium = makeBtn(podiumFrame, "ClosePodium", "X", Color3.fromRGB(180, 55, 55))
btnClosePodium.Size = UDim2.fromOffset(30, 30)
btnClosePodium.Position = UDim2.new(1, -40, 0, 9)

local headerRow = Instance.new("Frame")
headerRow.Size = UDim2.new(1, -24, 0, 30)
headerRow.Position = UDim2.fromOffset(12, 46)
headerRow.BackgroundColor3 = Color3.fromRGB(32, 39, 58)
headerRow.Parent = podiumFrame
addCorner(headerRow, 6)

local cols = {
    { text = "Peringkat", x = 0.00, w = 0.16 },
    { text = "Display Name", x = 0.16, w = 0.25 },
    { text = "Username", x = 0.41, w = 0.25 },
    { text = "Waktu Finis", x = 0.66, w = 0.17 },
    { text = "Selisih Waktu", x = 0.83, w = 0.17 },
}

for _, c in ipairs(cols) do
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(c.w, -6, 1, 0)
    lbl.Position = UDim2.new(c.x, 3, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(185, 200, 225)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = c.text
    lbl.Parent = headerRow
end

local podiumRows = {}
for rank = 1, 3 do
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -24, 0, 38)
    row.Position = UDim2.fromOffset(12, 82 + (rank - 1) * 43)
    row.BackgroundColor3 = (rank == 1 and Color3.fromRGB(58, 48, 20))
        or (rank == 2 and Color3.fromRGB(40, 44, 52))
        or Color3.fromRGB(52, 34, 24)
    row.Parent = podiumFrame
    addCorner(row, 6)

    local cells = {}
    for _, c in ipairs(cols) do
        local cell = Instance.new("TextLabel")
        cell.Size = UDim2.new(c.w, -6, 1, 0)
        cell.Position = UDim2.new(c.x, 3, 0, 0)
        cell.BackgroundTransparency = 1
        cell.TextColor3 = Color3.new(1, 1, 1)
        cell.Font = Enum.Font.GothamBold
        cell.TextSize = 12
        cell.TextTruncate = Enum.TextTruncate.AtEnd
        cell.TextXAlignment = Enum.TextXAlignment.Left
        cell.Parent = row
        table.insert(cells, cell)
    end
    podiumRows[rank] = cells
end

--// ================= POP-UP UNDANGAN & COUNTDOWN =================
local invitePopup = Instance.new("Frame")
invitePopup.Name = "InvitePopup"
invitePopup.Size = UDim2.fromOffset(390, 155)
invitePopup.Position = UDim2.new(0.5, -195, 0.34, -77)
invitePopup.BackgroundColor3 = Color3.fromRGB(20, 24, 36)
invitePopup.Visible = false
invitePopup.Parent = gui
addCorner(invitePopup, 12)

local inviteLbl = Instance.new("TextLabel")
inviteLbl.Size = UDim2.new(1, -24, 0, 64)
inviteLbl.Position = UDim2.fromOffset(12, 14)
inviteLbl.BackgroundTransparency = 1
inviteLbl.TextColor3 = Color3.new(1, 1, 1)
inviteLbl.Font = Enum.Font.GothamBold
inviteLbl.TextSize = 17
inviteLbl.TextWrapped = true
inviteLbl.Text = "UNDANGAN BALAP!\nSetuju untuk teleport ke titik Start?"
invitePopup.Parent = gui
inviteLbl.Parent = invitePopup

local btnSetuju = makeBtn(invitePopup, "Setuju", "SETUJU", Color3.fromRGB(36, 172, 86))
btnSetuju.Size = UDim2.fromOffset(160, 42)
btnSetuju.Position = UDim2.fromOffset(22, 92)

local btnTolak = makeBtn(invitePopup, "Tolak", "TOLAK", Color3.fromRGB(185, 62, 62))
btnTolak.Size = UDim2.fromOffset(160, 42)
btnTolak.Position = UDim2.fromOffset(208, 92)

local countdownBox = Instance.new("TextLabel")
countdownBox.Name = "CountdownBox"
countdownBox.Size = UDim2.fromOffset(340, 105)
countdownBox.Position = UDim2.new(0.5, -170, 0.20, 0)
countdownBox.BackgroundColor3 = Color3.fromRGB(14, 17, 26)
countdownBox.BackgroundTransparency = 0.2
countdownBox.TextColor3 = Color3.fromRGB(255, 225, 70)
countdownBox.Font = Enum.Font.GothamBlack
countdownBox.TextSize = 48
countdownBox.Visible = false
countdownBox.Parent = gui
addCorner(countdownBox, 14)

--// ================= DRAG & RESIZE LOGIC =================
do
    local dragging = false
    local dragStart, startPos

    topBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = mainPanel.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            mainPanel.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    local resizing = false
    local resizeStart, initialSize

    resizeHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            resizing = true
            resizeStart = input.Position
            initialSize = mainPanel.Size
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - resizeStart
            local newW = math.clamp(initialSize.X.Offset + delta.X, 260, 560)
            local newH = math.clamp(initialSize.Y.Offset + delta.Y, 240, 620)
            mainPanel.Size = UDim2.fromOffset(newW, newH)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            resizing = false
        end
    end)
end

--// ================= LOGIKA LINTASAN & ANTI-CURI START =================
local function disconnectAll()
    for _, conn in ipairs(connections) do
        conn:Disconnect()
    end
    table.clear(connections)
end

local function clearTrackObjects()
    disconnectAll()
    for _, p in ipairs(tubeParts) do
        if p and p.Parent then p:Destroy() end
    end
    table.clear(tubeParts)
    for _, p in ipairs(markerParts) do
        if p and p.Parent then p:Destroy() end
    end
    table.clear(markerParts)
end

local function ensureStartAndFinish()
    if not savedStartCF then
        local char = localPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        savedStartCF = root and root.CFrame or CFrame.new(0, 5, 0)
    end
    if not savedFinishCF then
        savedFinishCF = savedStartCF * CFrame.new(0, 0, CONFIG.DEFAULT_FINISH_OFFSET)
    end
    saveCoordinatesPersistent()
end

local function buildQuarantineTube(centerCF)
    for _, p in ipairs(tubeParts) do
        if p and p.Parent then p:Destroy() end
    end
    table.clear(tubeParts)

    local radius = CONFIG.TUBE_RADIUS
    local height = CONFIG.TUBE_HEIGHT
    local segs = CONFIG.TUBE_SEGMENTS
    local segW = (2 * math.pi * radius / segs) + 0.7

    for i = 1, segs do
        local ang = (i - 1) * (2 * math.pi / segs)
        local wall = Instance.new("Part")
        wall.Name = "StartTube_" .. i
        wall.Size = Vector3.new(segW, height, 1.4)
        wall.Anchored = true
        wall.CanCollide = true
        wall.Transparency = 0.7
        wall.Material = Enum.Material.ForceField
        wall.Color = Color3.fromRGB(0, 180, 255)
        wall.CFrame = centerCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, height / 2 - 2, -radius)
        wall.Parent = arenaFolder
        table.insert(tubeParts, wall)
    end
end

local function removeQuarantineTube()
    for _, p in ipairs(tubeParts) do
        if p and p.Parent then p:Destroy() end
    end
    table.clear(tubeParts)
end

-- Anti-curi start: tarik kembali peserta jika keluar dari tabung saat COUNTDOWN
local function bindAntiJumpStart()
    local hb = RunService.Heartbeat:Connect(function()
        if state ~= "COUNTDOWN" or not savedStartCF then return end
        local char = localPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            local flatDist = (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(savedStartCF.Position.X, 0, savedStartCF.Position.Z)).Magnitude
            if flatDist > (CONFIG.TUBE_RADIUS - 1.5) then
                char:PivotTo(savedStartCF + Vector3.new(0, 2, 0))
            end
        end
    end)
    table.insert(connections, hb)
end

local function refreshStatusText()
    statusInfo.Text = string.format(
        "Status: %s | CP: %d | Start: %s | Finis: %s",
        state,
        #savedCheckpoints,
        savedStartCF and "SET" or "AUTO",
        savedFinishCF and "SET" or "AUTO"
    )
end

local function renderPodiumTop3()
    local medals = { "🥇 1", "🥈 2", "🥉 3" }
    local firstTime = finishRecords[1] and finishRecords[1].time or nil

    for rank = 1, 3 do
        local cells = podiumRows[rank]
        local rec = finishRecords[rank]
        cells[1].Text = medals[rank]

        if rec then
            cells[2].Text = rec.displayName
            cells[3].Text = "@" .. rec.username
            cells[4].Text = string.format("%.2fd", rec.time)
            if rank == 1 or not firstTime then
                cells[5].Text = "—"
            else
                cells[5].Text = string.format("+%.2fd", rec.time - firstTime)
            end
        else
            cells[2].Text = "-"
            cells[3].Text = "-"
            cells[4].Text = "DNF"
            cells[5].Text = "—"
        end
    end
end

local function buildMarkersAndSensors()
    clearTrackObjects()
    ensureStartAndFinish()
    buildQuarantineTube(savedStartCF)

    -- Marker Garis Start
    local startMarker = Instance.new("Part")
    startMarker.Name = "StartLineMarker"
    startMarker.Size = Vector3.new(CONFIG.TUBE_RADIUS * 2.2, 0.5, 3)
    startMarker.Anchored = true
    startMarker.CanCollide = false
    startMarker.Material = Enum.Material.Neon
    startMarker.Color = Color3.fromRGB(255, 255, 255)
    startMarker.CFrame = savedStartCF * CFrame.new(0, -2.5, -(CONFIG.TUBE_RADIUS + 2))
    startMarker.Parent = arenaFolder
    table.insert(markerParts, startMarker)

    -- Marker & Sensor Checkpoints
    for idx, cpCF in ipairs(savedCheckpoints) do
        local cpPart = Instance.new("Part")
        cpPart.Name = "Checkpoint_" .. idx
        cpPart.Size = Vector3.new(16, 12, 4)
        cpPart.Anchored = true
        cpPart.CanCollide = false
        cpPart.Transparency = 0.65
        cpPart.Material = Enum.Material.Neon
        cpPart.Color = Color3.fromRGB(255, 190, 40)
        cpPart.CFrame = cpCF
        cpPart.Parent = arenaFolder
        table.insert(markerParts, cpPart)

        local cpConn = cpPart.Touched:Connect(function(hit)
            if state ~= "RACING" then return end
            local plr = Players:GetPlayerFromCharacter(hit.Parent)
            if not plr then return end
            local expected = checkpointProgress[plr.UserId] or 1
            if idx == expected then
                checkpointProgress[plr.UserId] = expected + 1
            end
        end)
        table.insert(connections, cpConn)
    end

    -- Marker & Sensor Finis
    local finPart = Instance.new("Part")
    finPart.Name = "FinishLineSensor"
    finPart.Size = Vector3.new(22, 14, 4)
    finPart.Anchored = true
    finPart.CanCollide = false
    finPart.Transparency = 0.45
    finPart.Material = Enum.Material.Neon
    finPart.Color = Color3.fromRGB(45, 255, 125)
    finPart.CFrame = savedFinishCF
    finPart.Parent = arenaFolder
    table.insert(markerParts, finPart)

    local finConn = finPart.Touched:Connect(function(hit)
        if state ~= "RACING" then return end
        local plr = Players:GetPlayerFromCharacter(hit.Parent)
        if not plr or hasFinished[plr.UserId] then return end

        local requiredCP = #savedCheckpoints
        local passedCP = (checkpointProgress[plr.UserId] or 1) - 1
        if passedCP < requiredCP then
            return
        end

        hasFinished[plr.UserId] = true
        local elapsed = os.clock() - raceStartTime
        table.insert(finishRecords, {
            player = plr,
            displayName = plr.DisplayName,
            username = plr.Name,
            time = elapsed,
        })
        renderPodiumTop3()
    end)
    table.insert(connections, finConn)
end

--// ================= AKSI SESI: [M] COUNTDOWN & [R] RESET =================
local function startCountdownM()
    if state == "COUNTDOWN" or state == "RACING" then return end
    countdownToken += 1
    local myToken = countdownToken

    state = "COUNTDOWN"
    refreshStatusText()
    buildMarkersAndSensors()
    bindAntiJumpStart()

    countdownBox.Visible = true
    task.spawn(function()
        for t = CONFIG.COUNTDOWN_SECONDS, 1, -1 do
            if myToken ~= countdownToken or state ~= "COUNTDOWN" then return end
            countdownBox.Text = tostring(t)
            task.wait(1)
        end

        if myToken ~= countdownToken or state ~= "COUNTDOWN" then return end
        countdownBox.Text = "GO!"
        removeQuarantineTube()
        raceStartTime = os.clock()
        state = "RACING"
        refreshStatusText()

        task.delay(1.2, function()
            if myToken == countdownToken and state == "RACING" then
                countdownBox.Visible = false
            end
        end)

        -- Batas waktu balapan -> otomatis DNF untuk yang belum finis
        task.delay(CONFIG.MAX_RACE_SECONDS, function()
            if myToken == countdownToken and state == "RACING" then
                state = "FINISHED"
                refreshStatusText()
                renderPodiumTop3()
                podiumFrame.Visible = true
            end
        end)
    end)
end

local function resetActiveSessionR()
    countdownToken += 1
    state = "IDLE"
    raceStartTime = 0
    table.clear(agreedPlayers)
    table.clear(hasFinished)
    table.clear(finishRecords)
    table.clear(checkpointProgress)

    countdownBox.Visible = false
    invitePopup.Visible = false
    clearTrackObjects()
    renderPodiumTop3()
    refreshStatusText()
end

--// ================= EVENT TOMBOL =================
btnSetStart.MouseButton1Click:Connect(function()
    local char = localPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then
        savedStartCF = root.CFrame
        if not savedFinishCF then
            savedFinishCF = savedStartCF * CFrame.new(0, 0, CONFIG.DEFAULT_FINISH_OFFSET)
        end
        saveCoordinatesPersistent()
        refreshStatusText()
    end
end)

btnSetFinish.MouseButton1Click:Connect(function()
    local char = localPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then
        savedFinishCF = root.CFrame
        if not savedStartCF then
            savedStartCF = root.CFrame * CFrame.new(0, 0, -CONFIG.DEFAULT_FINISH_OFFSET)
        end
        saveCoordinatesPersistent()
        refreshStatusText()
    end
end)

btnAddCP.MouseButton1Click:Connect(function()
    local char = localPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then
        table.insert(savedCheckpoints, root.CFrame)
        saveCoordinatesPersistent()
        refreshStatusText()
    end
end)

btnClearCP.MouseButton1Click:Connect(function()
    table.clear(savedCheckpoints)
    saveCoordinatesPersistent()
    refreshStatusText()
end)

btnBroadcastInvite.MouseButton1Click:Connect(function()
    ensureStartAndFinish()
    buildMarkersAndSensors()
    state = "INVITING"
    refreshStatusText()
    invitePopup.Visible = true
end)

btnSetuju.MouseButton1Click:Connect(function()
    invitePopup.Visible = false
    agreedPlayers[localPlayer.UserId] = localPlayer
    checkpointProgress[localPlayer.UserId] = 1
    if savedStartCF then
        buildQuarantineTube(savedStartCF)
        local char = localPlayer.Character
        if char then
            char:PivotTo(savedStartCF + Vector3.new(0, 2, 0))
        end
    end
end)

btnTolak.MouseButton1Click:Connect(function()
    invitePopup.Visible = false
end)

btnStartCountdownM.MouseButton1Click:Connect(startCountdownM)
btnResetR.MouseButton1Click:Connect(resetActiveSessionR)

btnTogglePodium.MouseButton1Click:Connect(function()
    renderPodiumTop3()
    podiumFrame.Visible = not podiumFrame.Visible
end)

btnClosePodium.MouseButton1Click:Connect(function()
    podiumFrame.Visible = false
end)

btnClosePanel.MouseButton1Click:Connect(function()
    mainPanel.Visible = false
end)

--// ================= KEYBINDS (G, M, R) =================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.G then
        mainPanel.Visible = not mainPanel.Visible
    elseif input.KeyCode == Enum.KeyCode.M then
        startCountdownM()
    elseif input.KeyCode == Enum.KeyCode.R then
        resetActiveSessionR()
    end
end)

renderPodiumTop3()
refreshStatusText()
