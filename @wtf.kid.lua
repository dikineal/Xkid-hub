-- @XKID SCRIPT FINAL v3
-- by @WTF.XKID | Roblox Build For Mobile/PC
-- Changelog v3:
-- - Hapus efek bounce, ganti preset Cinematic smooth (video-ready)
-- - Tambah fitur POV (Roblox default & Custom)
-- - Tambah fitur Lock Camera to Character (tracking)
-- - Pindah tombol Drone Engine ke atas hotbar
-- - KEPT: Semua fitur v2

local ERROR_NOTIFY_OK, ERROR_MSG = pcall(function()

repeat task.wait() until game:IsLoaded()

local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = pcall(function() return game:GetService("VirtualUser") end) and game:GetService("VirtualUser") or nil
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local StatsService = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local onMobile = not UserInputService.KeyboardEnabled

-- ============================================================================
-- COMPLETE CLEANUP ENGINE
-- ============================================================================
local function CleanupAll()
    getgenv()._XKID_RUNNING = false
    if getgenv()._XKID_CONNS then
        for _, c in ipairs(getgenv()._XKID_CONNS) do
            pcall(function() if typeof(c) == "RBXScriptConnection" and c.Connected then c:Disconnect() end end)
        end
    end
    getgenv()._XKID_CONNS = {}
    if getgenv()._XKID_THREADS then
        for _, th in ipairs(getgenv()._XKID_THREADS) do pcall(function() task.cancel(th) end) end
    end
    getgenv()._XKID_THREADS = {}
    for _, name in ipairs({"XKIDFreecam", "XKIDFly", "XKIDSpec", "XKIDSelfSpec", "XKIDShiftLock", "XKIDFreecamLock", "XKIDPOV", "XKIDCamLock"}) do
        pcall(function() RunService:UnbindFromRenderStep(name) end)
    end
    if getgenv()._XKID_ESP_CACHE then
        for _, c in pairs(getgenv()._XKID_ESP_CACHE) do
            pcall(function()
                if c.texts then c.texts:Remove() end
                if c.tracer then c.tracer:Remove() end
                if c.boxLines then for _, l in ipairs(c.boxLines) do if l then l:Remove() end end end
                if c.hl then c.hl:Destroy() end
            end)
        end
    end
    getgenv()._XKID_ESP_CACHE = {}
    pcall(function()
        for _, v in ipairs(CoreGui:GetChildren()) do
            if v.Name == "WindUI" or v.Name == "XKID_FreecamUI" then v:Destroy() end
        end
        if getgenv()._XKID_FCUI then getgenv()._XKID_FCUI:Destroy(); getgenv()._XKID_FCUI = nil end
        if LP and LP:FindFirstChild("Backpack") then
            local oldTool = LP.Backpack:FindFirstChild("TP Tool")
            if oldTool then oldTool:Destroy() end
        end
    end)
    pcall(function()
        for _, v in ipairs(Lighting:GetChildren()) do
            if v.Name:find("_XKID_") then v:Destroy() end
        end
    end)
    pcall(function()
        if LP and LP.Character then
            for _, desc in ipairs(LP.Character:GetDescendants()) do
                if desc:IsA("BodyMover") or desc.Name:find("XKID_") then desc:Destroy() end
            end
            local hrp = LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.Anchored = false
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
            local hum = LP.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.PlatformStand = false
                hum.AutoRotate = true
                hum.WalkSpeed = 16
                hum.JumpPower = 50
            end
            if LP.Character:FindFirstChild("TP Tool") then LP.Character["TP Tool"]:Destroy() end
        end
        if Camera then
            Camera.CameraType = Enum.CameraType.Custom
            Camera.FieldOfView = 70
        end
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    end)
    pcall(function()
        local chr = LP and LP.Character
        local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
        if hrp then
            for _, v in ipairs(hrp:GetChildren()) do
                if v.Name == "XKID_FreecamBP" or v.Name == "XKID_FreecamBG" then v:Destroy() end
            end
        end
    end)
    pcall(collectgarbage, "count")
end

if getgenv()._XKID_LOADED then
    CleanupAll()
    task.wait(0.15)
end

getgenv()._XKID_CLEANUP = CleanupAll
getgenv()._XKID_LOADED = true
getgenv()._XKID_RUNNING = true
getgenv()._XKID_CONNS = {}
getgenv()._XKID_THREADS = {}
getgenv()._XKID_ESP_CACHE = {}

local function TrackC(conn)
    if conn then table.insert(getgenv()._XKID_CONNS, conn) end
    return conn
end
local function TrackT(thread)
    if thread then table.insert(getgenv()._XKID_THREADS, thread) end
    return thread
end

-- ============================================================================
-- LOAD WINDUI
-- ============================================================================
local WindUI = (function()
    local s, r = pcall(function() return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))() end)
    if s then return r else error("Failed to load WindUI") end
end)()

local executor = { name = "Unknown", has_writefile = false, has_readfile = false, has_listfiles = false, has_isfolder = false, has_makefolder = false }
pcall(function() local e = identifyexecutor and identifyexecutor() or getexecutorname and getexecutorname() or "Unknown"; executor.name = e end)
executor.has_writefile = type(writefile) == "function"
executor.has_readfile = type(readfile) == "function"
executor.has_listfiles = type(listfiles) == "function"
executor.has_isfolder = type(isfolder) == "function"
executor.has_makefolder = type(makefolder) == "function"

local function httpRequest(options)
    local rf = http_request or request or (syn and syn.request) or (fluxus and fluxus.request) or (http and http.request)
    if not rf then
        local hs = game:GetService("HttpService")
        local ok, body = pcall(function() return hs:GetAsync(options.Url, true) end)
        if ok then return { StatusCode = 200, Body = body, Success = true } else return { StatusCode = 0, Body = "", Success = false } end
    end
    return rf(options)
end
getgenv()._XKID_REQUEST = httpRequest
pcall(function() if setfpscap then setfpscap(120) end end)

getgenv()._XKID_UI_LOADING = true

local originalLighting = {
    ClockTime = Lighting.ClockTime, Brightness = Lighting.Brightness, Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient, GlobalShadows = Lighting.GlobalShadows,
    ExposureCompensation = Lighting.ExposureCompensation, FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart, FogColor = Lighting.FogColor,
    EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale, EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
}

local function notify(title, content, duration, icon)
    pcall(function() WindUI:Notify({ Title = title, Content = content, Duration = duration or 2, Icon = icon or "bell" }) end)
end

local State = {
    Move = { ws = 16, jp = 50, ncp = false, infJ = false, flyS = 60 },
    Fly = { active = false, bv = nil, bg = nil, _keys = {} },
    HardFling = { active = false, power = 10000, mode = "Spin", currentPower = 0, rampUpActive = false },
    Security = { afkActive = true, shiftLock = false, shiftLockGyro = nil },
    Freeze = { active = false, conn = nil, anchorBackup = nil, humBackup = nil },
    Cinema = { hideUI = false, cachedGuis = {} },
    Avatar = { isRefreshing = false },
    Utility = { chatLog = false, chatTargets = {}, chatHistory = {} },
    FilterSettings = { saturation = 0, contrast = 0, brightness = 0, exposure = 0, shade = 0, warmth = 0, vignette = 0, bloomI = 0, bloomS = 24, lightB = originalLighting.Brightness, clockTime = originalLighting.ClockTime },
    FilterSliders = {},
    SelfSpec = { active = false, mode = "Cinematic Orbit", dist = 8, height = 3, orbitYaw = 0, orbitPitch = 20, fov = 70, origFov = 70, roll = 0, radius = 8, speed = 1, distanceMult = 1, heightOffset = 0, _crashInit = nil, _crashStartRadius = 8, bpm = 90, _revealInit = nil, _craneInit = nil },
    ESP = { active = false, cache = getgenv()._XKID_ESP_CACHE, maxDrawDistance = 300, highlightMode = false, boxColor_N = Color3.fromRGB(255,0,0), boxColor_S = Color3.fromRGB(220,20,60), boxColor_G = Color3.fromRGB(255,165,0), tracerColor_N = Color3.fromRGB(255,0,0), tracerColor_S = Color3.fromRGB(220,20,60), tracerColor_G = Color3.fromRGB(255,165,0), nameColor = Color3.fromRGB(255,255,255) },
    Spec = { active = false, target = nil, mode = "third", dist = 8, origFov = 70, orbitYaw = 0, orbitPitch = 0, isSelf = false },
    POV = { active = false, mode = "Custom", savedFov = 70, savedOffset = Vector3.new(0, 0.5, 0) },
    CamLock = { active = false, mode = "Orbit", fov = 70 }
}

local function getRoot() return LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") end
local function getHum() return LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") end
local function getHead() local c = LP.Character; if not c then return nil end; return c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart") end
local function getDisplayNames() local t = {}; for _, p in pairs(Players:GetPlayers()) do if p ~= LP then table.insert(t, p.DisplayName) end end; if #t == 0 then table.insert(t, "N/A") end; return t end
local function getDisplayNamesWithSelf() local t = { "[Self]" }; for _, p in pairs(Players:GetPlayers()) do if p ~= LP then table.insert(t, p.DisplayName) end end; if #t == 1 then table.insert(t, "N/A") end; return t end
local function findPlayerByDisplay(str) if str == "[Self]" then return LP end; for _, p in pairs(Players:GetPlayers()) do if p.DisplayName == str or p.Name == str then return p end end; return nil end
local function getCharRoot(char) if not char then return nil end; return char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or char:FindFirstChild("Head") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChildWhichIsA("BasePart") end
local function formatTime(sec) local h = math.floor(sec/3600); local m = math.floor((sec%3600)/60); local s = sec%60; if h > 0 then return string.format("%02d:%02d:%02d", h, m, s) else return string.format("%02d:%02d", m, s) end end
local function getConfigList() local list = {}; if executor.has_isfolder and executor.has_listfiles then pcall(function() if isfolder and isfolder("XKID_HUB") then for _, f in ipairs(listfiles("XKID_HUB")) do if f:match("%.json$") then local n = f:match("([^/\\]+)%.json$"); if n then table.insert(list, n) end end end end end) end; if #list == 0 then table.insert(list, "No config") end; return list end
local function isOnGround() local r = getRoot(); if not r then return false end; local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances = { LP.Character }; return workspace:Raycast(r.Position, Vector3.new(0,-5,0), params) ~= nil end

-- ================================ NOCLIP ================================
local Noclip = false
local NoclipConnection = nil
local SavedCollision = {}
local function getCharacter() return LP.Character or LP.CharacterAdded:Wait() end
local function enableNoclip()
    local Character = getCharacter()
    SavedCollision = {}
    for _, v in ipairs(Character:GetDescendants()) do
        if v:IsA("BasePart") then SavedCollision[v] = v.CanCollide; v.CanCollide = false end
    end
    if NoclipConnection then NoclipConnection:Disconnect() end
    NoclipConnection = TrackC(RunService.Stepped:Connect(function()
        local Char = LP.Character
        if not Char or not Noclip then return end
        for _, v in ipairs(Char:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end
    end))
end
local function disableNoclip()
    Noclip = false
    if NoclipConnection then NoclipConnection:Disconnect(); NoclipConnection = nil end
    local Character = LP.Character
    if not Character then return end
    for _, v in ipairs(Character:GetDescendants()) do
        if v:IsA("BasePart") and SavedCollision[v] ~= nil then v.CanCollide = SavedCollision[v] end
    end
    SavedCollision = {}
end
local function SetNoclip(state)
    if state then Noclip = true; enableNoclip() else disableNoclip() end
    State.Move.ncp = state
end
TrackC(LP.CharacterAdded:Connect(function() task.wait(1); if Noclip then enableNoclip() end end))

-- ================================ FREEZE MODE ================================
local function enableFreeze()
    State.Freeze.active = true
    local hrp = getRoot(); local hum = getHum()
    if not hrp or not hum then return end
    State.Freeze.anchorBackup = hrp.Anchored
    State.Freeze.humBackup = { WalkSpeed = hum.WalkSpeed, JumpPower = hum.JumpPower, AutoRotate = hum.AutoRotate }
    hrp.Anchored = true; hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
    hum.WalkSpeed = 0; hum.JumpPower = 0; hum.AutoRotate = false; hum.PlatformStand = false
    for _, state in pairs({ Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll, Enum.HumanoidStateType.Physics, Enum.HumanoidStateType.PlatformStanding }) do
        pcall(function() hum:SetStateEnabled(state, false) end)
    end
    if State.Freeze.conn then State.Freeze.conn:Disconnect() end
    State.Freeze.conn = TrackC(RunService.Heartbeat:Connect(function()
        if not State.Freeze.active then return end
        local h = getHum(); local r = getRoot()
        if not h or not r then return end
        if not r.Anchored then r.Anchored = true end
        if r.AssemblyLinearVelocity.Magnitude > 0.1 then r.AssemblyLinearVelocity = Vector3.zero; r.AssemblyAngularVelocity = Vector3.zero end
        if h.WalkSpeed ~= 0 then h.WalkSpeed = 0 end
        if h.JumpPower ~= 0 then h.JumpPower = 0 end
        if h.PlatformStand then h.PlatformStand = false end
        local cs = h:GetState()
        if cs == Enum.HumanoidStateType.FallingDown or cs == Enum.HumanoidStateType.Ragdoll or cs == Enum.HumanoidStateType.Physics then
            pcall(function() h:ChangeState(Enum.HumanoidStateType.Running) end)
        end
    end))
    notify("Freeze Mode", "ON", 2, "snowflake")
end
local function disableFreeze()
    State.Freeze.active = false
    if State.Freeze.conn then State.Freeze.conn:Disconnect(); State.Freeze.conn = nil end
    local hrp = getRoot(); local hum = getHum()
    if hrp and State.Freeze.anchorBackup ~= nil then hrp.Anchored = State.Freeze.anchorBackup end
    if hum and State.Freeze.humBackup then
        hum.WalkSpeed = State.Freeze.humBackup.WalkSpeed; hum.JumpPower = State.Freeze.humBackup.JumpPower; hum.AutoRotate = State.Freeze.humBackup.AutoRotate
        for _, state in pairs({ Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll, Enum.HumanoidStateType.Physics, Enum.HumanoidStateType.PlatformStanding }) do
            pcall(function() hum:SetStateEnabled(state, true) end)
        end
    end
    State.Freeze.anchorBackup = nil; State.Freeze.humBackup = nil
    notify("Freeze Mode", "OFF", 1.5, "snowflake")
end
TrackC(LP.CharacterAdded:Connect(function() task.wait(1); if State.Freeze.active then disableFreeze(); task.wait(0.3); enableFreeze() end end))

local START_TIME = os.time()
local cachedMapName = nil
local lastMapCheck = 0
local sharedFPS = 60
local sharedPing = 0

TrackC(RunService.RenderStepped:Connect(function(dt) if dt > 0 then sharedFPS = math.floor(1/dt) end end))
TrackT(task.spawn(function() while getgenv()._XKID_RUNNING do task.wait(1); pcall(function() local item = StatsService.Network.ServerStatsItem["Data Ping"]; if item then sharedPing = math.floor(item:GetValue()) end end) end end))
TrackT(task.spawn(function() while getgenv()._XKID_RUNNING do pcall(function() if tick() - lastMapCheck > 30 or not cachedMapName then cachedMapName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name; lastMapCheck = tick() end end); task.wait(5) end end))
TrackT(task.spawn(function() while getgenv()._XKID_RUNNING do task.wait(300); collectgarbage("step") end end))

-- ================================ ANTI AFK ================================
local AFKSystem = { active = true, mode = "Original", idleConn = nil, backupTimer = nil, inputBegan = nil, inputChanged = nil, origTriggers = 0, liteTriggers = 0, _lastInput = nil, _liteJumpCounter = 0 }
local function performAntiAFK()
    if not AFKSystem.active then return end
    if AFKSystem.mode == "Original" then
        AFKSystem.origTriggers = AFKSystem.origTriggers + 1
        pcall(function() if VirtualUser then VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new(-9999,-9999)) end end)
    elseif AFKSystem.mode == "Lite" then
        AFKSystem.liteTriggers = AFKSystem.liteTriggers + 1
        AFKSystem._liteJumpCounter = (AFKSystem._liteJumpCounter or 0) + 1
        pcall(function() if VirtualUser then VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new(-9999,-9999)) end end)
        task.spawn(function()
            local hrp = getRoot(); local hum = getHum()
            local inputAge = AFKSystem._lastInput and (tick() - AFKSystem._lastInput) or 999
            local isMoving = hum and hum.MoveDirection.Magnitude > 1
            if inputAge > 5 and not isMoving then
                pcall(function()
                    if hrp and hum and hum.Health > 0 then
                        local originalPos = hrp.Position
                        hrp.CFrame = hrp.CFrame + Vector3.new(math.random(-1,1), 0, math.random(-1,1))
                        task.wait(0.3)
                        pcall(function() hrp.CFrame = CFrame.new(originalPos) end)
                        if AFKSystem._liteJumpCounter % 4 == 0 then hum.Jump = true end
                    end
                end)
            end
        end)
    end
end
local function startAFKSystem()
    if AFKSystem.idleConn then AFKSystem.idleConn:Disconnect() end
    if AFKSystem.backupTimer then pcall(function() task.cancel(AFKSystem.backupTimer) end) end
    if AFKSystem.inputBegan then AFKSystem.inputBegan:Disconnect() end
    if AFKSystem.inputChanged then AFKSystem.inputChanged:Disconnect() end
    AFKSystem.idleConn = TrackC(LP.Idled:Connect(performAntiAFK))
    local function resetInput() AFKSystem._lastInput = tick() end
    AFKSystem.inputBegan = TrackC(UserInputService.InputBegan:Connect(resetInput))
    AFKSystem.inputChanged = TrackC(UserInputService.InputChanged:Connect(resetInput))
    AFKSystem._lastInput = tick()
    local bd = (AFKSystem.mode == "Lite") and 5 or 10
    AFKSystem.backupTimer = TrackT(task.spawn(function()
        while AFKSystem.active and getgenv()._XKID_RUNNING do
            task.wait(bd)
            if not AFKSystem.active or not getgenv()._XKID_RUNNING then break end
            if AFKSystem._lastInput and tick() - AFKSystem._lastInput > bd then performAntiAFK(); AFKSystem._lastInput = tick() end
        end
    end))
end
local function stopAFKSystem()
    if AFKSystem.idleConn then AFKSystem.idleConn:Disconnect(); AFKSystem.idleConn = nil end
    if AFKSystem.backupTimer then pcall(function() task.cancel(AFKSystem.backupTimer) end); AFKSystem.backupTimer = nil end
    if AFKSystem.inputBegan then AFKSystem.inputBegan:Disconnect(); AFKSystem.inputBegan = nil end
    if AFKSystem.inputChanged then AFKSystem.inputChanged:Disconnect(); AFKSystem.inputChanged = nil end
    AFKSystem._lastInput = nil
end
local function setAFKMode(mode) AFKSystem.mode = mode; if AFKSystem.active then stopAFKSystem(); startAFKSystem() end end
local function toggleAntiAFK(v) AFKSystem.active = v; State.Security.afkActive = v; if v then startAFKSystem(); notify("Anti AFK", "ON", 1.5, "shield") else stopAFKSystem(); notify("Anti AFK", "OFF", 1.5, "shield") end end
TrackT(task.spawn(function() task.wait(0.5); startAFKSystem() end))

local function toggleShiftLock(v)
    State.Security.shiftLock = v
    if v then
        local hrp = getRoot()
        if hrp then if State.Security.shiftLockGyro then State.Security.shiftLockGyro:Destroy() end; State.Security.shiftLockGyro = Instance.new("BodyGyro", hrp); State.Security.shiftLockGyro.Name = "XKID_ShiftGyro"; State.Security.shiftLockGyro.MaxTorque = Vector3.new(9e9,9e9,9e9); State.Security.shiftLockGyro.P = 50000; State.Security.shiftLockGyro.D = 1000 end
        RunService:BindToRenderStep("XKIDShiftLock", Enum.RenderPriority.Camera.Value + 2, function()
            if not State.Security.shiftLock then return end
            local hrp2, gyro = getRoot(), State.Security.shiftLockGyro
            if hrp2 and gyro and gyro.Parent == hrp2 then local fl = Vector3.new(Camera.CFrame.LookVector.X, 0, Camera.CFrame.LookVector.Z); if fl.Magnitude > 0.01 then gyro.CFrame = CFrame.new(hrp2.Position, hrp2.Position + fl) end end
        end)
        notify("Shift Lock", "ON", 1.5, "lock")
    else
        RunService:UnbindFromRenderStep("XKIDShiftLock")
        if State.Security.shiftLockGyro then State.Security.shiftLockGyro:Destroy(); State.Security.shiftLockGyro = nil end
        notify("Shift Lock", "OFF", 1.5, "unlock")
    end
end
TrackC(LP.CharacterAdded:Connect(function(char)
    task.wait(0.5); local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then if State.Move.ws ~= 16 then hum.WalkSpeed = State.Move.ws end; if State.Move.jp ~= 50 then hum.UseJumpPower = true; hum.JumpPower = State.Move.jp end end
    if State.Security.shiftLock then task.wait(0.2); local hrp = getRoot(); if hrp then if State.Security.shiftLockGyro then State.Security.shiftLockGyro:Destroy() end; State.Security.shiftLockGyro = Instance.new("BodyGyro", hrp); State.Security.shiftLockGyro.Name = "XKID_ShiftGyro"; State.Security.shiftLockGyro.MaxTorque = Vector3.new(9e9,9e9,9e9); State.Security.shiftLockGyro.P = 50000; State.Security.shiftLockGyro.D = 1000 end end
end))

local pendingRefreshCF, pendingRefreshWS, pendingRefreshJP, pendingRefreshZoom = nil, 16, 50, 400
local function refreshCharacter()
    if State.Avatar.isRefreshing then return end
    local char = LP.Character; local hrp = getRoot()
    if not char or not hrp then notify("Error", "Character not found", 2, "circle-alert"); return end
    State.Avatar.isRefreshing = true; pendingRefreshCF = hrp.CFrame; pendingRefreshWS = State.Move.ws; pendingRefreshJP = State.Move.jp; pendingRefreshZoom = LP.CameraMaxZoomDistance
    notify("Refresh", "Reloading...", 1.5, "refresh-cw")
    pcall(function() char:BreakJoints() end)
    local waited = 0; repeat task.wait(0.1); waited = waited + 0.1 until not LP.Character or waited > 2
    if LP.Character then pcall(function() LP.Character:Destroy() end); task.wait(0.3) end
    if not LP.Character then pcall(function() LP:LoadCharacter() end) end
    task.delay(12, function() if State.Avatar.isRefreshing then State.Avatar.isRefreshing = false; pendingRefreshCF = nil; notify("Error", "Refresh timeout", 3, "circle-alert") end end)
end
TrackC(LP.CharacterAdded:Connect(function(newChar)
    if not State.Avatar.isRefreshing or not pendingRefreshCF then return end
    task.wait(0.3)
    local newHrp = newChar:FindFirstChild("HumanoidRootPart") or newChar:WaitForChild("HumanoidRootPart", 8)
    local newHum = newChar:FindFirstChildOfClass("Humanoid") or newChar:WaitForChild("Humanoid", 8)
    if newHrp and newHum then
        repeat task.wait() until newHum.Health > 0 and newHrp:IsDescendantOf(workspace)
        newHrp.CFrame = pendingRefreshCF + Vector3.new(0,4,0); newHrp.AssemblyLinearVelocity = Vector3.zero; newHrp.AssemblyAngularVelocity = Vector3.zero
        newHum.WalkSpeed = pendingRefreshWS; newHum.UseJumpPower = true; newHum.JumpPower = pendingRefreshJP
        Camera.CameraSubject = newHum; Camera.CameraType = Enum.CameraType.Custom
        pcall(function() LP.CameraMaxZoomDistance = pendingRefreshZoom end)
        notify("Refresh", "Done", 2, "check-circle")
    end
    State.Avatar.isRefreshing = false; pendingRefreshCF = nil
end))

local Teleport = { clickConn = nil, clickActive = false, toolActive = false, tool = nil }
local function executeTP() local hrp = getRoot(); if not hrp then return end; local m = LP:GetMouse(); if m.Hit then hrp.CFrame = CFrame.new(m.Hit.Position + Vector3.new(0,3.5,0)); hrp.AssemblyLinearVelocity = Vector3.zero end end
local function toggleSmartTP(v)
    Teleport.clickActive = v
    if v then
        pcall(function() local t = Instance.new("Tool"); t.Name = "TP Tool"; t.RequiresHandle = false; t.Parent = LP.Backpack; Teleport.tool = t; Teleport.toolActive = false; t.Activated:Connect(function() Teleport.toolActive = not Teleport.toolActive end) end)
        Teleport.clickConn = TrackC(UserInputService.InputBegan:Connect(function(inp,gp) if gp then return end; if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then if Teleport.toolActive then executeTP(); Teleport.toolActive = false end end end))
        notify("Smart TP", "ON", 2, "map-pin")
    else
        if Teleport.clickConn then Teleport.clickConn:Disconnect(); Teleport.clickConn = nil end
        pcall(function() if Teleport.tool then Teleport.tool:Destroy(); Teleport.tool = nil end end)
        Teleport.toolActive = false
        notify("Smart TP", "OFF", 1.5, "map-pin")
    end
end

-- ================================ ESP ================================
local function initPlayerCache(player)
    if State.ESP.cache[player] then return end
    local cache = { texts = nil, tracer = nil, boxLines = {}, hl = nil, isSuspect = false, isGlitch = false, reason = "" }
    pcall(function()
        if Drawing then
            cache.texts = Drawing.new("Text"); if cache.texts then cache.texts.Center = true; cache.texts.Outline = true; cache.texts.Font = 2; cache.texts.Size = 13; cache.texts.ZIndex = 2 end
            cache.tracer = Drawing.new("Line"); if cache.tracer then cache.tracer.Thickness = 1.5; cache.tracer.ZIndex = 1 end
            for i = 1,4 do local l = Drawing.new("Line"); if l then l.Thickness = 1.5; l.ZIndex = 1; cache.boxLines[i] = l end end
        end
    end)
    State.ESP.cache[player] = cache
end
local function clearPlayerCache(player)
    local c = State.ESP.cache[player]; if not c then return end
    pcall(function() if c.texts then c.texts:Remove() end end); pcall(function() if c.tracer then c.tracer:Remove() end end)
    for _, l in ipairs(c.boxLines) do pcall(function() if l then l:Remove() end end) end
    pcall(function() if c.hl then c.hl:Destroy() end end); State.ESP.cache[player] = nil
end
TrackC(Players.PlayerRemoving:Connect(clearPlayerCache))

local espsortedPlayers = {}
TrackT(task.spawn(function()
    while getgenv()._XKID_RUNNING do
        if State.ESP.active then
            local tempSorted = {}; local myHrp = getCharRoot(LP.Character)
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local isSus, isGlitch, reason = false, false, ""
                    for _, v in pairs(p.Character:GetChildren()) do
                        if v:IsA("BasePart") and (v.Size.X > 30 or v.Size.Y > 30 or v.Size.Z > 30) then is
