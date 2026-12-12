-- @XKID_HUB v2.2 (Delta Safe Scoped Build)
-- by @WTF.XKID | Optimized for Mi Pad 7 & ROG Phone 3

local ERROR_NOTIFY_OK, ERROR_MSG = pcall(function()

repeat task.wait() until game:IsLoaded()

local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local StatsService = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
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
    for _, name in ipairs({"XKIDFreecam", "XKIDFly", "XKIDSpec", "XKIDSelfSpec", "XKIDShiftLock", "XKIDFreecamLock", "XKIDPOV"}) do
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
            if v.Name == "WindUI" or v.Name == "XKID_FreecamUI" or v.Name == "XKID_AutoClickUI" then v:Destroy() end
        end
        if getgenv()._XKID_FCUI then getgenv()._XKID_FCUI:Destroy(); getgenv()._XKID_FCUI = nil end
        if getgenv()._XKID_ACUI then getgenv()._XKID_ACUI:Destroy(); getgenv()._XKID_ACUI = nil end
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
                if desc:IsA("BodyMover") or desc.Name:find("XKID_") then
                    desc:Destroy()
                elseif desc:IsA("Motor6D") and desc:GetAttribute("XKID_OrigC0") ~= nil then
                    desc.C0 = desc:GetAttribute("XKID_OrigC0")
                    desc:SetAttribute("XKID_OrigC0", nil)
                elseif desc:IsA("BasePart") or desc:IsA("Decal") then
                    if desc:GetAttribute("XKID_OrigTrans") ~= nil then
                        desc.LocalTransparencyModifier = desc:GetAttribute("XKID_OrigTrans")
                        desc:SetAttribute("XKID_OrigTrans", nil)
                    end
                end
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
    if s then return r else error("WindUI load failed") end
end)()

local executor = {
    name = "Unknown",
    has_writefile = type(writefile) == "function",
    has_readfile = type(readfile) == "function",
    has_listfiles = type(listfiles) == "function",
    has_isfolder = type(isfolder) == "function",
    has_makefolder = type(makefolder) == "function"
}
pcall(function()
    executor.name = identifyexecutor and identifyexecutor() or getexecutorname and getexecutorname() or "Unknown"
end)

local function httpRequest(options)
    local rf = http_request or request or (syn and syn.request) or (fluxus and fluxus.request) or (http and http.request)
    if not rf then
        local ok, body = pcall(function() return HttpService:GetAsync(options.Url, true) end)
        if ok then return { StatusCode = 200, Body = body, Success = true } else return { StatusCode = 0, Body = "", Success = false } end
    end
    return rf(options)
end
getgenv()._XKID_REQUEST = httpRequest
pcall(function() if setfpscap then setfpscap(120) end end)

getgenv()._XKID_UI_LOADING = true

local originalLighting = {
    ClockTime = Lighting.ClockTime,
    Brightness = Lighting.Brightness,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    GlobalShadows = Lighting.GlobalShadows,
    ExposureCompensation = Lighting.ExposureCompensation,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    FogColor = Lighting.FogColor,
    EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
    EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
}

local function notify(title, content, duration, icon)
    pcall(function() WindUI:Notify({ Title = title, Content = content, Duration = duration or 2, Icon = icon or "bell" }) end)
end

local State = {
    Move = { ws = 16, jp = 50, ncp = false, infJ = nil, flyS = 60, animSpeed = 1 },
    Fly = { active = false, bv = nil, bg = nil, _keys = {} },
    HardFling = { active = false, power = 10000, currentPower = 0, rampUpActive = false },
    Security = { afkActive = true, shiftLock = false, shiftLockGyro = nil, antiVoid = false, voidLimit = -120, lastSafeCF = nil, antiFling = false, promptAura = false, promptRange = 18 },
    Freeze = { active = false, conn = nil, anchorBackup = nil, humBackup = nil },
    Pose = { headX = 0, headY = 0, lArmX = 0, lArmZ = 0, rArmX = 0, rArmZ = 0, lLegX = 0, rLegX = 0 },
    Cinema = { hideUI = false, cachedGuis = {}, deviceLayout = "Auto" },
    POV = { active = false, mode = "First Person", fov = 80, origFov = 70, offsetX = 0, offsetY = 0.15, offsetZ = -0.35, hideHead = true, yaw = 0, pitch = 0, _rotTouch = nil, _rotLast = nil, _conns = {} },
    Avatar = { isRefreshing = false },
    Utility = { chatLog = false, chatTargets = {}, chatHistory = {}, fpsBoost = false },
    FilterSettings = { saturation = 0, contrast = 0, brightness = 0, exposure = 0, shade = 0, warmth = 0, vignette = 0, bloomI = 0, bloomS = 24, lightB = originalLighting.Brightness, clockTime = originalLighting.ClockTime },
    FilterSliders = {},
    SelfSpec = { active = false, mode = "Orbit 360", dist = 8, height = 2.2, orbitYaw = 0, orbitPitch = 15, fov = 70, origFov = 70, roll = 0, radius = 8, speed = 1, distanceMult = 1, heightOffset = 0, damping = 6, fullBodyLock = false, _smoothPos = nil, _revealInit = nil, _craneInit = nil },
    ESP = { active = false, cache = getgenv()._XKID_ESP_CACHE, maxDrawDistance = 300, highlightMode = false, boxColor_N = Color3.fromRGB(255,0,0), boxColor_S = Color3.fromRGB(220,20,60), boxColor_G = Color3.fromRGB(255,165,0), tracerColor_N = Color3.fromRGB(255,0,0), tracerColor_S = Color3.fromRGB(220,20,60), tracerColor_G = Color3.fromRGB(255,165,0), nameColor = Color3.fromRGB(255,255,255) },
    Spec = { active = false, target = nil, mode = "third", dist = 8, origFov = 70, orbitYaw = 0, orbitPitch = 0, isSelf = false },
    AutoClick = { active = false, showCursors = true, lockCursors = false, clickMode = "Hybrid", seqMode = "Sequential", interval = 0.15, holdTime = 0, count = 1, targets = {}, ui = nil, thread = nil },
    Macro = { recording = false, playing = false, loop = true, steps = {}, lastTick = 0, thread = nil },
    FC = { active = false, pos = Vector3.zero, pitchDeg = 0, yawDeg = 0, rollDeg = 0, speed = 3, sens = 0.25, origFov = 70, savedWalkSpeed = 16, savedJumpPower = 50, fovVel = 0, targetLock = false, fullBodyAutoFrame = true, btnMeta = {}, activeHolds = {}, lockBtn = nil, lockStroke = nil, lockInd = nil, resetBtn = nil },
    Stats = { startTime = os.time(), mapName = nil, lastMapCheck = 0, fps = 60, ping = 0 },
    Fn = {}
}

local function getRoot() return LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") end
local function getHum() return LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") end
local function getDisplayNames() local t = {}; for _, p in pairs(Players:GetPlayers()) do if p ~= LP then table.insert(t, p.DisplayName) end end; if #t == 0 then table.insert(t, "N/A") end; return t end
local function getDisplayNamesWithSelf() local t = { "[Self]" }; for _, p in pairs(Players:GetPlayers()) do if p ~= LP then table.insert(t, p.DisplayName) end end; if #t == 1 then table.insert(t, "N/A") end; return t end
local function findPlayerByDisplay(str) if str == "[Self]" then return LP end; for _, p in pairs(Players:GetPlayers()) do if p.DisplayName == str or p.Name == str then return p end end; return nil end
local function getCharRoot(char) if not char then return nil end; return char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or char:FindFirstChild("Head") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChildWhichIsA("BasePart") end
local function formatTime(sec) local h = math.floor(sec/3600); local m = math.floor((sec%3600)/60); local s = sec%60; if h > 0 then return string.format("%02d:%02d:%02d", h, m, s) else return string.format("%02d:%02d", m, s) end end
local function getConfigList() local list = {}; if executor.has_isfolder and executor.has_listfiles then pcall(function() if isfolder and isfolder("XKID_HUB") then for _, f in ipairs(listfiles("XKID_HUB")) do if f:match("%.json$") then local n = f:match("([^/\\]+)%.json$"); if n then table.insert(list, n) end end end end end) end; if #list == 0 then table.insert(list, "Empty") end; return list end
local function isOnGround() local r = getRoot(); if not r then return false end; local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances = { LP.Character }; return workspace:Raycast(r.Position, Vector3.new(0,-5,0), params) ~= nil end

local function getCharacterFullFrame(char)
    if not char then return nil, 5.5 end
    local ok, cf, size = pcall(function() return char:GetBoundingBox() end)
    if ok and cf and size then return cf.Position, math.clamp(size.Y, 3.5, 12) end
    local hrp = getCharRoot(char)
    if hrp then return hrp.Position + Vector3.new(0, 0.5, 0), 5.5 end
    return nil, 5.5
end

local function detectDeviceProfile()
    local chosen = State.Cinema.deviceLayout or "Auto"
    if chosen == "Mi Pad 7" or chosen == "ROG Phone 3" then return chosen end
    local vp = Camera and Camera.ViewportSize or Vector2.new(1280, 800)
    local maxSide = math.max(vp.X, vp.Y)
    local minSide = math.min(vp.X, vp.Y)
    local aspect = (minSide > 0) and (maxSide / minSide) or 1.6
    if aspect < 1.85 and maxSide >= 900 then return "Mi Pad 7" else return "ROG Phone 3" end
end

-- ================================ STATS & TELEMETRY ================================
do
    TrackC(RunService.RenderStepped:Connect(function(dt) if dt > 0 then State.Stats.fps = math.floor(1/dt) end end))
    TrackT(task.spawn(function() while getgenv()._XKID_RUNNING do task.wait(1); pcall(function() local item = StatsService.Network.ServerStatsItem["Data Ping"]; if item then State.Stats.ping = math.floor(item:GetValue()) end end) end end))
    TrackT(task.spawn(function() while getgenv()._XKID_RUNNING do pcall(function() if tick() - State.Stats.lastMapCheck > 30 or not State.Stats.mapName then State.Stats.mapName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name; State.Stats.lastMapCheck = tick() end end); task.wait(5) end end))
    TrackT(task.spawn(function() while getgenv()._XKID_RUNNING do task.wait(300); collectgarbage("step") end end))
end

-- ================================ NOCLIP, POSE LOCK, AVATAR POSE & EMOTES ================================
do
    local Noclip = false
    local NoclipConnection = nil
    local SavedCollision = {}

    local function enableNoclip()
        local Character = LP.Character or LP.CharacterAdded:Wait()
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
    State.Fn.SetNoclip = function(state)
        if state then Noclip = true; enableNoclip() else disableNoclip() end
        State.Move.ncp = state
    end
    TrackC(LP.CharacterAdded:Connect(function() task.wait(1); if Noclip then enableNoclip() end end))

    -- Avatar Pose Editor (R15 & R6 Motor6D)
    local function findJoint(char, names)
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("Motor6D") then
                for _, n in ipairs(names) do
                    if d.Name == n then return d end
                end
            end
        end
        return nil
    end

    State.Fn.applyAvatarPose = function()
        local char = LP.Character
        if not char then return end
        local P = State.Pose
        local joints = {
            { j = findJoint(char, {"Neck"}), rx = P.headX, ry = P.headY, rz = 0 },
            { j = findJoint(char, {"LeftShoulder", "Left Shoulder"}), rx = P.lArmX, ry = 0, rz = P.lArmZ },
            { j = findJoint(char, {"RightShoulder", "Right Shoulder"}), rx = P.rArmX, ry = 0, rz = P.rArmZ },
            { j = findJoint(char, {"LeftHip", "Left Hip"}), rx = P.lLegX, ry = 0, rz = 0 },
            { j = findJoint(char, {"RightHip", "Right Hip"}), rx = P.rLegX, ry = 0, rz = 0 },
        }
        for _, item in ipairs(joints) do
            if item.j then
                if item.j:GetAttribute("XKID_OrigC0") == nil then
                    item.j:SetAttribute("XKID_OrigC0", item.j.C0)
                end
                local orig = item.j:GetAttribute("XKID_OrigC0")
                item.j.C0 = orig * CFrame.Angles(math.rad(item.rx), math.rad(item.ry), math.rad(item.rz))
            end
        end
    end

    State.Fn.resetAvatarPose = function()
        State.Pose = { headX = 0, headY = 0, lArmX = 0, lArmZ = 0, rArmX = 0, rArmZ = 0, lLegX = 0, rLegX = 0 }
        local char = LP.Character
        if not char then return end
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("Motor6D") and d:GetAttribute("XKID_OrigC0") ~= nil then
                d.C0 = d:GetAttribute("XKID_OrigC0")
                d:SetAttribute("XKID_OrigC0", nil)
            end
        end
    end

    State.Fn.enableFreeze = function()
        State.Freeze.active = true
        local hrp = getRoot(); local hum = getHum()
        if not hrp or not hum then return end
        State.Freeze.anchorBackup = hrp.Anchored
        State.Freeze.humBackup = { WalkSpeed = hum.WalkSpeed, JumpPower = hum.JumpPower, AutoRotate = hum.AutoRotate }
        hrp.Anchored = true; hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
        hum.WalkSpeed = 0; hum.JumpPower = 0; hum.AutoRotate = false; hum.PlatformStand = false
        for _, st in pairs({ Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll, Enum.HumanoidStateType.Physics, Enum.HumanoidStateType.PlatformStanding }) do
            pcall(function() hum:SetStateEnabled(st, false) end)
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
        notify("Pose Lock", "Active", 2, "snowflake")
    end
    State.Fn.disableFreeze = function()
        State.Freeze.active = false
        if State.Freeze.conn then State.Freeze.conn:Disconnect(); State.Freeze.conn = nil end
        local hrp = getRoot(); local hum = getHum()
        if hrp and State.Freeze.anchorBackup ~= nil then hrp.Anchored = State.Freeze.anchorBackup end
        if hum and State.Freeze.humBackup then
            hum.WalkSpeed = State.Freeze.humBackup.WalkSpeed
            hum.JumpPower = State.Freeze.humBackup.JumpPower
            hum.AutoRotate = State.Freeze.humBackup.AutoRotate
            for _, st in pairs({ Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll, Enum.HumanoidStateType.Physics, Enum.HumanoidStateType.PlatformStanding }) do
                pcall(function() hum:SetStateEnabled(st, true) end)
            end
        end
        State.Freeze.anchorBackup = nil; State.Freeze.humBackup = nil
        notify("Pose Lock", "Off", 1.5, "snowflake")
    end
    TrackC(LP.CharacterAdded:Connect(function()
        task.wait(1)
        if State.Freeze.active then State.Fn.disableFreeze(); task.wait(0.3); State.Fn.enableFreeze() end
    end))

    -- Emote & Animation Speed
    State.Fn.playEmote = function(cmd)
        pcall(function()
            if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                local ch = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
                if ch then ch:SendAsync(cmd) end
            else
                local say = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
                if say and say:FindFirstChild("SayMessageRequest") then
                    say.SayMessageRequest:FireServer(cmd, "All")
                end
            end
        end)
        notify("Emote", cmd, 1.5, "sparkles")
    end

    TrackC(RunService.Heartbeat:Connect(function()
        local spd = State.Move.animSpeed or 1
        if spd == 1 then return end
        local hum = getHum()
        if hum then
            local anim = hum:FindFirstChildOfClass("Animator")
            if anim then
                for _, track in ipairs(anim:GetPlayingAnimationTracks()) do
                    if track.Speed ~= spd then pcall(function() track:AdjustSpeed(spd) end) end
                end
            end
        end
    end))
end

-- ================================ SHIELD: ANTI-AFK, ANTI-VOID, ANTI-FLING, PROMPT AURA ================================
local AFKSystem = { active = true, mode = "Standard", idleConn = nil, backupTimer = nil, inputBegan = nil, inputChanged = nil, origTriggers = 0, liteTriggers = 0, _lastInput = nil, _liteJumpCounter = 0 }
do
    local function getVU()
        local ok, vu = pcall(function() return game:GetService("VirtualUser") end)
        return ok and vu or nil
    end
    local function performAntiAFK()
        if not AFKSystem.active then return end
        local vu = getVU()
        if AFKSystem.mode == "Standard" then
            AFKSystem.origTriggers = AFKSystem.origTriggers + 1
            pcall(function() if vu then vu:CaptureController(); vu:ClickButton2(Vector2.new(-9999,-9999)) end end)
        elseif AFKSystem.mode == "Active" then
            AFKSystem.liteTriggers = AFKSystem.liteTriggers + 1
            AFKSystem._liteJumpCounter = (AFKSystem._liteJumpCounter or 0) + 1
            pcall(function() if vu then vu:CaptureController(); vu:ClickButton2(Vector2.new(-9999,-9999)) end end)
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
        local bd = (AFKSystem.mode == "Active") and 5 or 10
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
    State.Fn.setAFKMode = function(mode) AFKSystem.mode = mode; if AFKSystem.active then stopAFKSystem(); startAFKSystem() end end
    State.Fn.toggleAntiAFK = function(v) AFKSystem.active = v; State.Security.afkActive = v; if v then startAFKSystem(); notify("Anti-AFK", "Active", 1.5, "shield") else stopAFKSystem(); notify("Anti-AFK", "Off", 1.5, "shield") end end
    TrackT(task.spawn(function() task.wait(0.5); startAFKSystem() end))

    -- Anti-Void / Fall Save
    TrackC(RunService.Heartbeat:Connect(function()
        if not State.Security.antiVoid then return end
        local hrp = getRoot()
        if not hrp then return end
        if isOnGround() and hrp.Position.Y > (State.Security.voidLimit + 10) then
            State.Security.lastSafeCF = hrp.CFrame
        elseif hrp.Position.Y < State.Security.voidLimit then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            if State.Security.lastSafeCF then
                hrp.CFrame = State.Security.lastSafeCF + Vector3.new(0, 4, 0)
            else
                hrp.CFrame = CFrame.new(hrp.Position.X, 50, hrp.Position.Z)
            end
            notify("Anti-Void", "Saved from fall", 1.5, "shield-alert")
        end
    end))

    -- Anti-Fling Shield (Disable other players' collision)
    TrackC(RunService.Stepped:Connect(function()
        if not State.Security.antiFling then return end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                for _, part in ipairs(p.Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end
    end))

    -- Prompt Aura (Auto Trigger ProximityPrompts in Range)
    TrackT(task.spawn(function()
        while getgenv()._XKID_RUNNING do
            task.wait(0.25)
            if State.Security.promptAura then
                local hrp = getRoot()
                if hrp then
                    local maxR = State.Security.promptRange or 18
                    for _, desc in ipairs(workspace:GetDescendants()) do
                        if desc:IsA("ProximityPrompt") and desc.Enabled then
                            local parentPart = desc.Parent
                            local pos = nil
                            if parentPart and parentPart:IsA("BasePart") then pos = parentPart.Position
                            elseif parentPart and parentPart:IsA("Model") and parentPart.PrimaryPart then pos = parentPart.PrimaryPart.Position
                            elseif parentPart and parentPart:IsA("Attachment") then pos = parentPart.WorldPosition end
                            if pos and (pos - hrp.Position).Magnitude <= maxR then
                                pcall(function()
                                    if fireproximityprompt then
                                        fireproximityprompt(desc)
                                    else
                                        desc:InputHoldBegin()
                                        task.delay(desc.HoldDuration or 0.05, function() pcall(function() desc:InputHoldEnd() end) end)
                                    end
                                end)
                            end
                        end
                    end
                end
            end
        end
    end))

    -- Shift Lock, Respawn, Tap Warp
    State.Fn.toggleShiftLock = function(v)
        State.Security.shiftLock = v
        if v then
            local hrp = getRoot()
            if hrp then if State.Security.shiftLockGyro then State.Security.shiftLockGyro:Destroy() end; State.Security.shiftLockGyro = Instance.new("BodyGyro", hrp); State.Security.shiftLockGyro.Name = "XKID_ShiftGyro"; State.Security.shiftLockGyro.MaxTorque = Vector3.new(9e9,9e9,9e9); State.Security.shiftLockGyro.P = 50000; State.Security.shiftLockGyro.D = 1000 end
            RunService:BindToRenderStep("XKIDShiftLock", Enum.RenderPriority.Camera.Value + 2, function()
                if not State.Security.shiftLock then return end
                local hrp2, gyro = getRoot(), State.Security.shiftLockGyro
                if hrp2 and gyro and gyro.Parent == hrp2 then local fl = Vector3.new(Camera.CFrame.LookVector.X, 0, Camera.CFrame.LookVector.Z); if fl.Magnitude > 0.01 then gyro.CFrame = CFrame.new(hrp2.Position, hrp2.Position + fl) end end
            end)
            notify("Shift Lock", "Active", 1.5, "lock")
        else
            RunService:UnbindFromRenderStep("XKIDShiftLock")
            if State.Security.shiftLockGyro then State.Security.shiftLockGyro:Destroy(); State.Security.shiftLockGyro = nil end
            notify("Shift Lock", "Off", 1.5, "unlock")
        end
    end
    TrackC(LP.CharacterAdded:Connect(function(char)
        task.wait(0.5); local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then if State.Move.ws ~= 16 then hum.WalkSpeed = State.Move.ws end; if State.Move.jp ~= 50 then hum.UseJumpPower = true; hum.JumpPower = State.Move.jp end end
        if State.Security.shiftLock then task.wait(0.2); local hrp = getRoot(); if hrp then if State.Security.shiftLockGyro then State.Security.shiftLockGyro:Destroy() end; State.Security.shiftLockGyro = Instance.new("BodyGyro", hrp); State.Security.shiftLockGyro.Name = "XKID_ShiftGyro"; State.Security.shiftLockGyro.MaxTorque = Vector3.new(9e9,9e9,9e9); State.Security.shiftLockGyro.P = 50000; State.Security.shiftLockGyro.D = 1000 end end
    end))

    local pendingRefreshCF, pendingRefreshWS, pendingRefreshJP, pendingRefreshZoom = nil, 16, 50, 400
    State.Fn.refreshCharacter = function()
        if State.Avatar.isRefreshing then return end
        local char = LP.Character; local hrp = getRoot()
        if not char or not hrp then notify("Respawn", "Avatar not found", 2, "circle-alert"); return end
        State.Avatar.isRefreshing = true; pendingRefreshCF = hrp.CFrame; pendingRefreshWS = State.Move.ws; pendingRefreshJP = State.Move.jp; pendingRefreshZoom = LP.CameraMaxZoomDistance
        notify("Respawn", "Reloading avatar...", 1.5, "refresh-cw")
        pcall(function() char:BreakJoints() end)
        local waited = 0; repeat task.wait(0.1); waited = waited + 0.1 until not LP.Character or waited > 2
        if LP.Character then pcall(function() LP.Character:Destroy() end); task.wait(0.3) end
        if not LP.Character then pcall(function() LP:LoadCharacter() end) end
        task.delay(12, function() if State.Avatar.isRefreshing then State.Avatar.isRefreshing = false; pendingRefreshCF = nil; notify("Respawn", "Timed out", 3, "circle-alert") end end)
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
            notify("Respawn", "Synced", 2, "check-circle")
        end
        State.Avatar.isRefreshing = false; pendingRefreshCF = nil
    end))

    local tpToolActive, tpTool = false, nil
    State.Teleport = { clickConn = nil }
    local function executeTP() local hrp = getRoot(); if not hrp then return end; local m = LP:GetMouse(); if m.Hit then hrp.CFrame = CFrame.new(m.Hit.Position + Vector3.new(0,3.5,0)); hrp.AssemblyLinearVelocity = Vector3.zero end end
    State.Fn.toggleSmartTP = function(v)
        if v then
            pcall(function() local t = Instance.new("Tool"); t.Name = "TP Tool"; t.RequiresHandle = false; t.Parent = LP.Backpack; tpTool = t; tpToolActive = false; t.Activated:Connect(function() tpToolActive = not tpToolActive end) end)
            State.Teleport.clickConn = TrackC(UserInputService.InputBegan:Connect(function(inp,gp) if gp then return end; if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then if tpToolActive then executeTP(); tpToolActive = false end end end))
            notify("Tap Warp", "Active", 2, "map-pin")
        else
            if State.Teleport.clickConn then State.Teleport.clickConn:Disconnect(); State.Teleport.clickConn = nil end
            pcall(function() if tpTool then tpTool:Destroy(); tpTool = nil end end)
            tpToolActive = false
            notify("Tap Warp", "Off", 1.5, "map-pin")
        end
    end
end

-- ================================ MULTI-TARGET AUTO CLICKER & MACRO RECORDER ================================
do
    local AC = State.AutoClick
    local ACUI = Instance.new("ScreenGui")
    ACUI.Name = "XKID_AutoClickUI"
    ACUI.ResetOnSpawn = false
    ACUI.ZIndexBehavior = Enum.ZIndexBehavior.Global
    ACUI.Enabled = false
    ACUI.Parent = CoreGui
    getgenv()._XKID_ACUI = ACUI
    AC.ui = ACUI

    local function performSingleTap(screenPos)
        local x, y = screenPos.X, screenPos.Y
        local mode = AC.clickMode or "Hybrid"
        if mode == "Screen Tap" or mode == "Hybrid" then
            local okVim, vim = pcall(function() return game:GetService("VirtualInputManager") end)
            if okVim and vim then
                pcall(function()
                    vim:SendMouseButtonEvent(x, y, 0, true, game, 1)
                    if (AC.holdTime or 0) > 0 then task.wait(AC.holdTime) end
                    vim:SendMouseButtonEvent(x, y, 0, false, game, 1)
                end)
            else
                local okVu, vu = pcall(function() return game:GetService("VirtualUser") end)
                if okVu and vu then
                    pcall(function()
                        vu:CaptureController()
                        vu:Button1Down(Vector2.new(x, y), Camera.CFrame)
                        if (AC.holdTime or 0) > 0 then task.wait(AC.holdTime) end
                        vu:Button1Up(Vector2.new(x, y), Camera.CFrame)
                    end)
                end
            end
        end
        if mode == "Tool Only" or mode == "Hybrid" then
            pcall(function()
                local char = LP.Character
                if char then
                    local tool = char:FindFirstChildOfClass("Tool")
                    if tool then tool:Activate() end
                end
            end)
        end
    end
    State.Fn.performSingleTap = performSingleTap

    State.Fn.rebuildAutoClickCursors = function()
        for _, t in ipairs(AC.targets) do
            if t.frame then pcall(function() t.frame:Destroy() end) end
        end
        local oldTargets = AC.targets
        AC.targets = {}
        for i = 1, AC.count do
            local savedPos = oldTargets[i] and oldTargets[i].pos or UDim2.new(0.5, (i - 1) * 42 - 40, 0.55, 0)
            local f = Instance.new("Frame", ACUI)
            f.Name = "Target_" .. i
            f.Size = UDim2.new(0, 34, 0, 34)
            f.Position = savedPos
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.BackgroundColor3 = Color3.fromRGB(220, 20, 60)
            f.BackgroundTransparency = 0.35
            Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
            local stroke = Instance.new("UIStroke", f)
            stroke.Color = Color3.fromRGB(255, 255, 255)
            stroke.Thickness = 1.5
            local lbl = Instance.new("TextLabel", f)
            lbl.Size = UDim2.new(1, 0, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = tostring(i)
            lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 13

            local entry = { frame = f, pos = savedPos, dragging = false, dragInput = nil, dragStart = nil, startPos = nil }
            f.InputBegan:Connect(function(inp)
                if AC.lockCursors then return end
                if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    entry.dragging = true
                    entry.dragInput = inp
                    entry.dragStart = inp.Position
                    entry.startPos = f.Position
                end
            end)
            TrackC(UserInputService.InputChanged:Connect(function(inp)
                if entry.dragging and inp == entry.dragInput and entry.dragStart then
                    local delta = inp.Position - entry.dragStart
                    local newPos = UDim2.new(entry.startPos.X.Scale, entry.startPos.X.Offset + delta.X, entry.startPos.Y.Scale, entry.startPos.Y.Offset + delta.Y)
                    f.Position = newPos
                    entry.pos = newPos
                end
            end))
            TrackC(UserInputService.InputEnded:Connect(function(inp)
                if entry.dragging and inp == entry.dragInput then
                    entry.dragging = false
                    entry.dragInput = nil
                end
            end))
            table.insert(AC.targets, entry)
        end
        ACUI.Enabled = AC.showCursors and AC.active
    end
    State.Fn.rebuildAutoClickCursors()

    State.Fn.toggleAutoClicker = function(v)
        AC.active = v
        if AC.thread then pcall(function() task.cancel(AC.thread) end); AC.thread = nil end
        if v then
            ACUI.Enabled = AC.showCursors
            AC.thread = TrackT(task.spawn(function()
                local idx = 1
                while AC.active and getgenv()._XKID_RUNNING do
                    local total = #AC.targets
                    if total > 0 then
                        if AC.seqMode == "Simultaneous" then
                            for _, t in ipairs(AC.targets) do
                                if t.frame then
                                    local abs = t.frame.AbsolutePosition + (t.frame.AbsoluteSize * 0.5)
                                    task.spawn(performSingleTap, abs)
                                end
                            end
                        else
                            if idx > total then idx = 1 end
                            local t = AC.targets[idx]
                            if t and t.frame then
                                local abs = t.frame.AbsolutePosition + (t.frame.AbsoluteSize * 0.5)
                                performSingleTap(abs)
                            end
                            idx = (idx % total) + 1
                        end
                    elseif AC.clickMode == "Tool Only" then
                        performSingleTap(Vector2.new(0, 0))
                    end
                    task.wait(math.max(0.05, AC.interval or 0.15))
                end
            end))
            notify("Auto Clicker", "Active (" .. AC.count .. "x)", 1.5, "mouse-pointer-click")
        else
            if not AC.showCursors then ACUI.Enabled = false end
            notify("Auto Clicker", "Off", 1.5, "mouse-pointer-click")
        end
    end

    -- Macro Recorder (Record screen taps + delays)
    local M = State.Macro
    TrackC(UserInputService.InputBegan:Connect(function(inp, gp)
        if not M.recording or gp then return end
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            local now = tick()
            local delaySec = (M.lastTick > 0) and math.clamp(now - M.lastTick, 0.05, 10) or 0.1
            M.lastTick = now
            table.insert(M.steps, { x = inp.Position.X, y = inp.Position.Y, delay = delaySec })
        end
    end))

    State.Fn.toggleMacroRecord = function(v)
        M.recording = v
        if v then
            M.steps = {}
            M.lastTick = tick()
            notify("Macro", "Recording taps...", 2, "circle-dot")
        else
            notify("Macro", "Saved " .. #M.steps .. " steps", 2, "check-circle")
        end
    end

    State.Fn.toggleMacroPlay = function(v)
        M.playing = v
        if M.thread then pcall(function() task.cancel(M.thread) end); M.thread = nil end
        if v then
            if #M.steps == 0 then
                M.playing = false
                notify("Macro", "No recorded steps", 2, "circle-alert")
                return
            end
            M.thread = TrackT(task.spawn(function()
                repeat
                    for _, st in ipairs(M.steps) do
                        if not M.playing or not getgenv()._XKID_RUNNING then break end
                        task.wait(st.delay)
                        if not M.playing or not getgenv()._XKID_RUNNING then break end
                        performSingleTap(Vector2.new(st.x, st.y))
                    end
                    task.wait(0.1)
                until not M.loop or not M.playing or not getgenv()._XKID_RUNNING
                M.playing = false
            end))
            notify("Macro", "Playing (" .. #M.steps .. " steps)", 1.5, "play")
        else
            notify("Macro", "Stopped", 1.5, "square")
        end
    end
end

-- ================================ PLAYER RADAR (ESP) ================================
do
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
                            if v:IsA("BasePart") and (v.Size.X > 30 or v.Size.Y > 30 or v.Size.Z > 30) then isSus = true; reason = "Map Blocker"; break
                            elseif v:IsA("Accessory") then
                                local h = v:FindFirstChild("Handle")
                                if h and h:IsA("BasePart") then
                                    if h.Size.Magnitude > 20 then isSus = true; reason = "Huge Acc"; break
                                    elseif h.Size.Magnitude > 10 or (h.Transparency < 0.1 and h.Material == Enum.Material.Neon) then isGlitch = true; reason = "Glitch Acc" end
                                end
                            end
                        end
                        if not isSus and not isGlitch then
                            local hum = p.Character:FindFirstChildOfClass("Humanoid")
                            if hum then local bws = hum:FindFirstChild("BodyWidthScale"); local bhs = hum:FindFirstChild("BodyHeightScale"); if (bws and bws.Value > 2) or (bhs and bhs.Value > 2) then isSus = true; reason = "Scaled Avatar" end end
                        end
                        initPlayerCache(p)
                        if State.ESP.cache[p] then State.ESP.cache[p].isSuspect = isSus; State.ESP.cache[p].isGlitch = isGlitch; State.ESP.cache[p].reason = reason end
                        if myHrp then
                            local hrp2 = getCharRoot(p.Character); local hum2 = p.Character:FindFirstChildOfClass("Humanoid")
                            if hrp2 and hum2 and hum2.Health > 0 then
                                local dist = (hrp2.Position - myHrp.Position).Magnitude
                                if dist <= State.ESP.maxDrawDistance then table.insert(tempSorted, { p = p, hrp = hrp2, dist = dist, char = p.Character }) end
                            end
                        end
                    end
                end
                table.sort(tempSorted, function(a,b) return a.dist < b.dist end); espsortedPlayers = tempSorted
            end
            task.wait(1)
        end
    end))

    TrackC(RunService.RenderStepped:Connect(function()
        if not State.ESP.active then return end
        local myHrp = getCharRoot(LP.Character); if not myHrp then return end
        local vp = Camera.ViewportSize
        for _, c in pairs(State.ESP.cache) do pcall(function() if c.texts then c.texts.Visible = false end; if c.tracer then c.tracer.Visible = false end; for _, l in ipairs(c.boxLines) do if l then l.Visible = false end end; if c.hl then c.hl.Enabled = false end end) end
        local hlCount = 0
        for _, data in ipairs(espsortedPlayers) do
            local player, char, hrp, dist = data.p, data.char, data.hrp, data.dist
            local c = State.ESP.cache[player]; if not c then continue end
            local rootPos, onScreen = Camera:WorldToViewportPoint(hrp.Position); if not onScreen then continue end
            local isSus, isGlitch = c.isSuspect, c.isGlitch
            local useHl = isSus or isGlitch or State.ESP.highlightMode
            local txt = string.format("%s\n[%dm]", player.DisplayName, math.floor(dist))
            if isSus or isGlitch then txt = txt .. "\n⚠ " .. c.reason end
            local cColor = isSus and State.ESP.boxColor_S or (isGlitch and State.ESP.boxColor_G or State.ESP.nameColor)
            local tColor = isSus and State.ESP.tracerColor_S or (isGlitch and State.ESP.tracerColor_G or State.ESP.tracerColor_N)
            local bColor = isSus and State.ESP.boxColor_S or (isGlitch and State.ESP.boxColor_G or State.ESP.boxColor_N)
            pcall(function()
                if c.texts then c.texts.Text = txt; c.texts.Color = cColor; c.texts.Position = Vector2.new(rootPos.X, rootPos.Y - 45); c.texts.Visible = true end
                if c.tracer then local origin = Vector2.new(vp.X / 2, vp.Y); c.tracer.From = origin; c.tracer.To = Vector2.new(rootPos.X, rootPos.Y); c.tracer.Color = tColor; c.tracer.Visible = true end
            end)
            if useHl and hlCount < 30 then
                hlCount = hlCount + 1
                pcall(function()
                    local top, tv = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0,3,0))
                    local bot, bv = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0,3.5,0))
                    if tv and bv and #c.boxLines == 4 then
                        local bh = math.abs(top.Y - bot.Y); local bw = bh * 0.6
                        c.boxLines[1].From = Vector2.new(rootPos.X - bw/2, top.Y); c.boxLines[1].To = Vector2.new(rootPos.X + bw/2, top.Y)
                        c.boxLines[2].From = Vector2.new(rootPos.X + bw/2, top.Y); c.boxLines[2].To = Vector2.new(rootPos.X + bw/2, bot.Y)
                        c.boxLines[3].From = Vector2.new(rootPos.X + bw/2, bot.Y); c.boxLines[3].To = Vector2.new(rootPos.X - bw/2, bot.Y)
                        c.boxLines[4].From = Vector2.new(rootPos.X - bw/2, bot.Y); c.boxLines[4].To = Vector2.new(rootPos.X - bw/2, top.Y)
                        for i = 1,4 do c.boxLines[i].Color = bColor; c.boxLines[i].Visible = true end
                    end
                end)
                pcall(function()
                    if c.hl and c.hl.Parent == char then
                        c.hl.FillColor = bColor; c.hl.OutlineColor = Color3.new(1,1,1); c.hl.Enabled = true
                    else
                        if c.hl then c.hl:Destroy() end
                        c.hl = Instance.new("Highlight", char); c.hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        c.hl.FillColor = bColor; c.hl.OutlineColor = Color3.new(1,1,1); c.hl.Enabled = true
                    end
                end)
            end
        end
    end))
end

-- ================================ FREE FLIGHT & SPIN FLING ================================
do
    local flyMoveTouch, flyMoveSt, flyJoy, flyConns, flyVel = nil, nil, Vector2.zero, {}, Vector3.zero
    local function startFlyCapture()
        local keysHeld = {}
        table.insert(flyConns, TrackC(UserInputService.InputBegan:Connect(function(inp,gp) if gp then return end; local k = inp.KeyCode; if k == Enum.KeyCode.W or k == Enum.KeyCode.A or k == Enum.KeyCode.S or k == Enum.KeyCode.D or k == Enum.KeyCode.E or k == Enum.KeyCode.Q then keysHeld[k] = true end end)))
        table.insert(flyConns, TrackC(UserInputService.InputEnded:Connect(function(inp) keysHeld[inp.KeyCode] = nil end)))
        table.insert(flyConns, TrackC(UserInputService.InputBegan:Connect(function(inp,gp) if gp or inp.UserInputType ~= Enum.UserInputType.Touch then return end; if inp.Position.X <= Camera.ViewportSize.X / 2 then if not flyMoveTouch then flyMoveTouch = inp; flyMoveSt = inp.Position end end end)))
        table.insert(flyConns, TrackC(UserInputService.TouchMoved:Connect(function(inp)
            if inp == flyMoveTouch and flyMoveSt then
                local dx = inp.Position.X - flyMoveSt.X; local dy = inp.Position.Y - flyMoveSt.Y
                local function ad(v,d,m) if math.abs(v) < d then return 0 end; return math.clamp((v - math.sign(v)*d)/(m-d), -1, 1) end
                flyJoy = Vector2.new(ad(dx,25,80), ad(dy,20,80))
            end
        end)))
        table.insert(flyConns, TrackC(UserInputService.InputEnded:Connect(function(inp) if inp.UserInputType ~= Enum.UserInputType.Touch then return end; if inp == flyMoveTouch then flyMoveTouch = nil; flyMoveSt = nil; flyJoy = Vector2.zero end end)))
        State.Fly._keys = keysHeld
    end
    local function stopFlyCapture() for _, c in ipairs(flyConns) do c:Disconnect() end; flyConns = {}; flyMoveTouch = nil; flyMoveSt = nil; flyJoy = Vector2.zero; State.Fly._keys = {} end
    State.Fn.toggleFly = function(v)
        if not v then
            State.Fly.active = false; stopFlyCapture(); RunService:UnbindFromRenderStep("XKIDFly")
            pcall(function() if State.Fly.bv then State.Fly.bv:Destroy() end end); pcall(function() if State.Fly.bg then State.Fly.bg:Destroy() end end)
            State.Fly.bv = nil; State.Fly.bg = nil; flyVel = Vector3.zero
            local hum = getHum()
            if hum then hum.PlatformStand = false; hum:ChangeState(Enum.HumanoidStateType.GettingUp); hum.WalkSpeed = State.Move.ws; hum.UseJumpPower = true; hum.JumpPower = State.Move.jp; hum.AutoRotate = true end
            notify("Free Flight", "Off", 1.5, "bird"); return
        end
        local hrp, hum = getRoot(), getHum(); if not hrp or not hum then return end
        State.Fly.active = true; hum.PlatformStand = true; flyVel = Vector3.zero; hum.AutoRotate = false
        State.Fly.bv = Instance.new("BodyVelocity", hrp); State.Fly.bv.MaxForce = Vector3.new(9e9,9e9,9e9); State.Fly.bv.Name = "XKID_FlyBV"
        State.Fly.bg = Instance.new("BodyGyro", hrp); State.Fly.bg.MaxTorque = Vector3.new(9e9,9e9,9e9); State.Fly.bg.P = 50000; State.Fly.bg.Name = "XKID_FlyBG"
        startFlyCapture(); notify("Free Flight", "Active", 2, "bird")
        RunService:BindToRenderStep("XKIDFly", Enum.RenderPriority.Camera.Value + 1, function()
            if not State.Fly.active then return end
            local r = getRoot(); if not r then return end
            local camCF = Camera.CFrame; local spd = State.Move.flyS; local move = Vector3.zero; local keys = State.Fly._keys or {}
            if onMobile then move = camCF.LookVector * (-flyJoy.Y) + camCF.RightVector * flyJoy.X
            else
                if keys[Enum.KeyCode.W] then move = move + camCF.LookVector end
                if keys[Enum.KeyCode.S] then move = move - camCF.LookVector end
                if keys[Enum.KeyCode.D] then move = move + camCF.RightVector end
                if keys[Enum.KeyCode.A] then move = move - camCF.RightVector end
                if keys[Enum.KeyCode.E] then move = move + Vector3.new(0,1,0) end
                if keys[Enum.KeyCode.Q] then move = move - Vector3.new(0,1,0) end
            end
            if move.Magnitude > 0 then flyVel = flyVel:Lerp(move.Unit * spd, 0.15) else flyVel = flyVel:Lerp(isOnGround() and Vector3.zero or Vector3.new(0,-0.8,0), 0.08) end
            if State.Fly.bv and State.Fly.bv.Parent then State.Fly.bv.Velocity = flyVel end
            if State.Fly.bg and State.Fly.bg.Parent then State.Fly.bg.CFrame = CFrame.new(r.Position, r.Position + camCF.LookVector) end
        end)
    end

    local hardFlingConn, hardFlingRampConn, hardFlingBAV = nil, nil, nil
    local function stopHardFlingInternal()
        if hardFlingConn then hardFlingConn:Disconnect(); hardFlingConn = nil end
        if hardFlingRampConn then hardFlingRampConn:Disconnect(); hardFlingRampConn = nil end
        if hardFlingBAV then hardFlingBAV:Destroy(); hardFlingBAV = nil end
        local r = getRoot(); if r then pcall(function() r.AssemblyAngularVelocity = Vector3.zero; r.AssemblyLinearVelocity = Vector3.zero end) end
        if not State.Move.ncp and LP.Character then for _, p in pairs(LP.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end end
        State.HardFling.active = false; State.HardFling.rampUpActive = false; State.HardFling.currentPower = 0
    end
    State.Fn.startHardFling = function()
        if State.HardFling.active then return end
        State.HardFling.active = true; State.HardFling.currentPower = 0; State.HardFling.rampUpActive = true
        local hrp = getRoot(); if hrp then hardFlingBAV = Instance.new("BodyAngularVelocity", hrp); hardFlingBAV.Name = "XKID_FlingBAV"; hardFlingBAV.MaxTorque = Vector3.new(9e9,9e9,9e9); hardFlingBAV.P = 100000 end
        local rampStart = tick()
        hardFlingRampConn = TrackC(RunService.Heartbeat:Connect(function()
            if not State.HardFling.rampUpActive then return end
            local t = math.clamp((tick() - rampStart) / 2, 0, 1); State.HardFling.currentPower = State.HardFling.power * t
            if t >= 1 then State.HardFling.currentPower = State.HardFling.power; State.HardFling.rampUpActive = false end
        end))
        hardFlingConn = TrackC(RunService.Heartbeat:Connect(function()
            if not State.HardFling.active then return end
            local r = getRoot(); if not r then stopHardFlingInternal(); return end
            if hardFlingBAV and hardFlingBAV.Parent then hardFlingBAV.AngularVelocity = Vector3.new(0, State.HardFling.currentPower, 0) end
            if LP.Character then for _, p in pairs(LP.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
        end))
        notify("Spin Fling", "Active", 2, "rotate-cw")
    end
    State.Fn.stopHardFling = function() stopHardFlingInternal(); notify("Spin Fling", "Off", 1.5, "rotate-cw") end
    TrackC(LP.CharacterAdded:Connect(function() if State.HardFling.active then stopHardFlingInternal() end end))
end

-- ================================ POV MODE & SPECTATE ================================
do
    State.Fn.setLocalHeadVisibility = function(hide)
        local char = LP.Character
        if not char then return end
        for _, inst in ipairs(char:GetDescendants()) do
            if inst:IsA("BasePart") or inst:IsA("Decal") then
                local isHeadPart = (inst.Name == "Head") or (inst.Parent and (inst.Parent.Name == "Head" or inst.Parent:IsA("Accessory")))
                if isHeadPart then
                    if hide then
                        if inst:GetAttribute("XKID_OrigTrans") == nil then inst:SetAttribute("XKID_OrigTrans", inst.LocalTransparencyModifier) end
                        inst.LocalTransparencyModifier = 1
                    else
                        if inst:GetAttribute("XKID_OrigTrans") ~= nil then
                            inst.LocalTransparencyModifier = inst:GetAttribute("XKID_OrigTrans")
                            inst:SetAttribute("XKID_OrigTrans", nil)
                        else
                            inst.LocalTransparencyModifier = 0
                        end
                    end
                end
            end
        end
    end

    State.Fn.togglePOV = function(v)
        if v then
            if State.SelfSpec.active and State.Fn.toggleSelfSpec then State.Fn.toggleSelfSpec(false) end
            if State.Spec.active then State.Spec.active = false; if State.Fn.stopSpecLoop then State.Fn.stopSpecLoop() end; if State.Fn.stopSpecCapture then State.Fn.stopSpecCapture() end end
            if State.Fn.toggleFreecam then pcall(function() State.Fn.toggleFreecam(false) end) end
            State.POV.active = true
            State.POV.origFov = Camera.FieldOfView
            local hrp = getRoot()
            if hrp then
                local _, ry, _ = hrp.CFrame:ToEulerAnglesYXZ()
                State.POV.yaw = math.deg(ry)
            else
                State.POV.yaw = 0
            end
            State.POV.pitch = 0
            State.POV._conns = {
                TrackC(UserInputService.InputBegan:Connect(function(inp, gp)
                    if gp or not State.POV.active then return end
                    if inp.UserInputType == Enum.UserInputType.Touch and inp.Position.X > Camera.ViewportSize.X * 0.45 then
                        if not State.POV._rotTouch then State.POV._rotTouch = inp; State.POV._rotLast = inp.Position end
                    end
                end)),
                TrackC(UserInputService.TouchMoved:Connect(function(inp)
                    if not State.POV.active or inp ~= State.POV._rotTouch or not State.POV._rotLast then return end
                    local dx = inp.Position.X - State.POV._rotLast.X
                    local dy = inp.Position.Y - State.POV._rotLast.Y
                    State.POV._rotLast = inp.Position
                    State.POV.yaw = State.POV.yaw - dx * 0.28
                    State.POV.pitch = math.clamp(State.POV.pitch - dy * 0.25, -80, 80)
                end)),
                TrackC(UserInputService.InputEnded:Connect(function(inp)
                    if inp == State.POV._rotTouch then State.POV._rotTouch = nil; State.POV._rotLast = nil end
                end))
            }
            RunService:UnbindFromRenderStep("XKIDPOV")
            RunService:BindToRenderStep("XKIDPOV", Enum.RenderPriority.Camera.Value + 2, function(dt)
                if not State.POV.active then return end
                local char = LP.Character
                local anchorPart = (char and char:FindFirstChild("Head")) or getRoot()
                if not anchorPart then return end
                local m = State.POV.mode
                State.Fn.setLocalHeadVisibility(State.POV.hideHead and m == "First Person")
                Camera.CameraType = Enum.CameraType.Scriptable
                Camera.FieldOfView = State.POV.fov or 80
                local baseOffset = Vector3.new(State.POV.offsetX, State.POV.offsetY, State.POV.offsetZ)
                if m == "Over Shoulder" then
                    baseOffset = Vector3.new(1.8 + State.POV.offsetX, 0.6 + State.POV.offsetY, 4.2 + State.POV.offsetZ)
                elseif m == "Eye Level" then
                    baseOffset = Vector3.new(State.POV.offsetX, 0.2 + State.POV.offsetY, 2.2 + State.POV.offsetZ)
                end
                local rotCF = CFrame.Angles(0, math.rad(State.POV.yaw), 0) * CFrame.Angles(math.rad(State.POV.pitch), 0, 0)
                local targetCF = CFrame.new(anchorPart.Position + rotCF:VectorToWorldSpace(baseOffset)) * rotCF
                Camera.CFrame = Camera.CFrame:Lerp(targetCF, math.clamp((dt or 0.016) * 18, 0.15, 1))
            end)
            notify("POV Mode", State.POV.mode, 2, "eye")
        else
            State.POV.active = false
            RunService:UnbindFromRenderStep("XKIDPOV")
            for _, c in ipairs(State.POV._conns or {}) do pcall(function() c:Disconnect() end) end
            State.POV._conns = {}; State.POV._rotTouch = nil; State.POV._rotLast = nil
            State.Fn.setLocalHeadVisibility(false)
            Camera.CameraType = Enum.CameraType.Custom
            Camera.FieldOfView = State.POV.origFov or 70
            notify("POV Mode", "Off", 1.5, "eye")
        end
    end

    local specTM, specPinch, specPinchD, specPan, specConns = nil, {}, nil, Vector2.zero, {}
    State.Fn.startSpecCapture = function()
        table.insert(specConns, TrackC(UserInputService.InputBegan:Connect(function(inp,gp) if gp or not State.Spec.active or inp.UserInputType ~= Enum.UserInputType.Touch then return end table.insert(specPinch, inp) specTM = #specPinch == 1 and inp or nil end)))
        table.insert(specConns, TrackC(UserInputService.InputChanged:Connect(function(inp)
            if not State.Spec.active or inp.UserInputType ~= Enum.UserInputType.Touch then return end
            if #specPinch == 1 and inp == specTM then specPan = specPan + Vector2.new(inp.Delta.X, inp.Delta.Y)
            elseif #specPinch >= 2 then
                local d = (specPinch[1].Position - specPinch[2].Position).Magnitude
                if specPinchD then local diff = d - specPinchD; Camera.FieldOfView = math.clamp(Camera.FieldOfView - diff * 0.15, 10, 120); if State.Spec.mode == "third" then State.Spec.dist = math.clamp(State.Spec.dist - diff * 0.03, 3, 30) end end
                specPinchD = d
            end
        end)))
        table.insert(specConns, TrackC(UserInputService.InputEnded:Connect(function(inp) if inp.UserInputType ~= Enum.UserInputType.Touch then return end for i, v in ipairs(specPinch) do if v == inp then table.remove(specPinch, i) break end end specPinchD = nil; specTM = #specPinch == 1 and specPinch[1] or nil end)))
    end
    State.Fn.stopSpecCapture = function() for _, c in ipairs(specConns) do c:Disconnect() end; specConns = {}; specTM = nil; specPinch = {}; specPinchD = nil; specPan = Vector2.zero end
    State.Fn.startSpecLoop = function()
        RunService:BindToRenderStep("XKIDSpec", Enum.RenderPriority.Camera.Value + 1, function()
            if not State.Spec.active then return end
            pcall(function()
                local targetChar, targetHrp
                if State.Spec.isSelf then targetChar = LP.Character; targetHrp = getCharRoot(targetChar)
                else
                    if not State.Spec.target or not State.Spec.target.Character then State.Spec.active = false; State.Fn.stopSpecLoop(); State.Fn.stopSpecCapture(); Camera.CameraType = Enum.CameraType.Custom; Camera.FieldOfView = State.Spec.origFov; return end
                    targetChar = State.Spec.target.Character; targetHrp = targetChar:FindFirstChild("HumanoidRootPart")
                end
                if not targetHrp then
                    if not State.Spec.isSelf then State.Spec.active = false; State.Fn.stopSpecLoop(); State.Fn.stopSpecCapture(); Camera.CameraType = Enum.CameraType.Custom; Camera.FieldOfView = State.Spec.origFov end
                    return
                end
                Camera.CameraType = Enum.CameraType.Scriptable
                local pan, sens = specPan, 0.3; specPan = Vector2.zero
                State.Spec.orbitYaw = State.Spec.orbitYaw + pan.X * sens; State.Spec.orbitPitch = math.clamp(State.Spec.orbitPitch + pan.Y * sens, -75, 75)
                Camera.CFrame = CFrame.new((CFrame.new(targetHrp.Position) * CFrame.Angles(0, math.rad(-State.Spec.orbitYaw), 0) * CFrame.Angles(math.rad(-State.Spec.orbitPitch), 0, 0) * CFrame.new(0, 0, State.Spec.dist)).Position, targetHrp.Position + Vector3.new(0, 1, 0))
            end)
        end)
    end
    State.Fn.stopSpecLoop = function() RunService:UnbindFromRenderStep("XKIDSpec") end
end

-- ================================ DRONE CAM & CINEMATIC CAM ================================
do
    local FC = State.FC
    local I_CamVel, I_YawVel, I_PitchVel, I_RollVel, heightVelocity = Vector3.zero, 0, 0, 0, 0
    local fcMoveTouch, fcMoveSt, fcJoy, fcRotTouch, fcRotLast, fcKeysHeld, fcConns = nil, nil, Vector2.zero, nil, nil, {}, {}
    local FC_UI_Btns = { up = false, down = false, rollLeft = false, rollRight = false, zoomIn = false, zoomOut = false }
    local FC_UI_Hidden = false
    local fcButtons = {}
    local freecamLockBP, freecamLockBG, lockedPos, lockedCF, lockRenderStepConnected = nil, nil, nil, nil, false

    local FCUI = Instance.new("ScreenGui")
    FCUI.Name = "XKID_FreecamUI"
    FCUI.ResetOnSpawn = false
    FCUI.ZIndexBehavior = Enum.ZIndexBehavior.Global
    FCUI.Enabled = false
    FCUI.Parent = CoreGui
    getgenv()._XKID_FCUI = FCUI
    FC.ui = FCUI

    local function makeFCBtn(name, txt, colIdx, rowIdx, actionKey, isToggle)
        local b = Instance.new("TextButton", FCUI)
        b.Name = name
        b.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
        b.BackgroundTransparency = 0.55
        b.Text = txt
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.TextTransparency = 0.15
        b.Font = Enum.Font.GothamMedium
        b.AutoButtonColor = false
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        local uis = Instance.new("UIStroke", b)
        uis.Color = Color3.fromRGB(220, 20, 60)
        uis.Thickness = 1.2
        uis.Transparency = 0.5
        local ind = Instance.new("Frame", b)
        ind.Size = UDim2.new(0, 4, 0, 4)
        ind.Position = UDim2.new(0, 3, 0, 3)
        ind.BackgroundColor3 = Color3.fromRGB(70, 70, 75)
        ind.BackgroundTransparency = 0.25
        Instance.new("UICorner", ind).CornerRadius = UDim.new(1, 0)

        if not isToggle and actionKey then
            local function setHold(down, inpObj)
                FC_UI_Btns[actionKey] = down
                FC.activeHolds[actionKey] = down and inpObj or nil
                b.BackgroundTransparency = down and 0.2 or 0.55
                ind.BackgroundColor3 = down and Color3.fromRGB(255, 60, 80) or Color3.fromRGB(70, 70, 75)
            end
            b.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    setHold(true, inp)
                end
            end)
            b.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    setHold(false, nil)
                end
            end)
            TrackC(UserInputService.InputEnded:Connect(function(inp)
                if FC.activeHolds[actionKey] == inp then
                    setHold(false, nil)
                end
            end))
        end

        table.insert(fcButtons, b)
        table.insert(FC.btnMeta, { btn = b, stroke = uis, ind = ind, col = colIdx, row = rowIdx })
        return b, uis, ind
    end

    local eyeBtn = makeFCBtn("BtnEye", "👁", 2, 0, nil, true)
    FC.lockBtn, FC.lockStroke, FC.lockInd = makeFCBtn("BtnLockChar", "🎯", 1, 0, nil, true)
    FC.resetBtn = makeFCBtn("BtnReset", "⟲", 0, 0, nil, true)

    makeFCBtn("BtnRollL", "L", 2, 1, "rollLeft", false)
    makeFCBtn("BtnUp", "↑", 1, 1, "up", false)
    makeFCBtn("BtnRollR", "R", 0, 1, "rollRight", false)

    makeFCBtn("BtnZIn", "+", 2, 2, "zoomIn", false)
    makeFCBtn("BtnDown", "↓", 1, 2, "down", false)
    makeFCBtn("BtnZOut", "-", 0, 2, "zoomOut", false)

    local cinFloatBtn = Instance.new("TextButton", FCUI)
    cinFloatBtn.Name = "XKID_CinFloatBtn"
    cinFloatBtn.Size = UDim2.new(0, 34, 0, 34)
    cinFloatBtn.Position = UDim2.new(0, 12, 0.5, -17)
    cinFloatBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
    cinFloatBtn.BackgroundTransparency = 0.5
    cinFloatBtn.Text = "🎬"
    cinFloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    cinFloatBtn.TextTransparency = 0.1
    cinFloatBtn.TextSize = 16
    cinFloatBtn.Font = Enum.Font.Gotham
    cinFloatBtn.AutoButtonColor = false
    cinFloatBtn.Visible = false
    Instance.new("UICorner", cinFloatBtn).CornerRadius = UDim.new(0, 9)
    local cinStroke = Instance.new("UIStroke", cinFloatBtn)
    cinStroke.Color = Color3.fromRGB(255, 70, 120)
    cinStroke.Thickness = 1.3
    cinStroke.Transparency = 0.35

    State.Fn.applyDeviceButtonLayout = function()
        local isPad = (detectDeviceProfile() == "Mi Pad 7")
        local sz = isPad and 32 or 26
        local gap = isPad and 36 or 30
        local baseY = isPad and 54 or 36
        local rPad = isPad and 16 or 12
        local tSz = isPad and 14 or 12
        local fSz = isPad and 36 or 30

        for _, item in ipairs(FC.btnMeta) do
            local xOff = -(rPad + sz + (item.col * gap))
            local yOff = baseY + (item.row * gap)
            item.btn.Size = UDim2.new(0, sz, 0, sz)
            item.btn.Position = UDim2.new(1, xOff, 0.5, yOff)
            item.btn.TextSize = tSz
        end
        cinFloatBtn.Size = UDim2.new(0, fSz, 0, fSz)
        cinFloatBtn.TextSize = tSz + 3
    end
    State.Fn.applyDeviceButtonLayout()
    TrackC(Camera:GetPropertyChangedSignal("ViewportSize"):Connect(State.Fn.applyDeviceButtonLayout))

    local function bindSingleTap(btn, fn)
        local lastTap = 0
        local function trigger()
            if tick() - lastTap < 0.22 then return end
            lastTap = tick()
            fn()
        end
        btn.MouseButton1Click:Connect(trigger)
        btn.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Touch then trigger() end
        end)
    end

    State.Fn.setFreecamTargetLock = function(st)
        FC.targetLock = st
        if FC.lockBtn and FC.lockStroke and FC.lockInd then
            if st then
                FC.lockBtn.BackgroundTransparency = 0.15
                FC.lockStroke.Color = Color3.fromRGB(0, 230, 140)
                FC.lockInd.BackgroundColor3 = Color3.fromRGB(0, 230, 140)
            else
                FC.lockBtn.BackgroundTransparency = 0.55
                FC.lockStroke.Color = Color3.fromRGB(220, 20, 60)
                FC.lockInd.BackgroundColor3 = Color3.fromRGB(70, 70, 75)
            end
        end
        if st then
            local centerPos = getCharacterFullFrame(LP.Character)
            if centerPos then
                local lookCF = CFrame.new(FC.pos, centerPos)
                local rx, ry, _ = lookCF:ToEulerAnglesYXZ()
                FC.pitchDeg = math.clamp(math.deg(rx), -80, 80)
                FC.yawDeg = math.deg(ry)
                I_YawVel = 0; I_PitchVel = 0
            end
            notify("Target Lock", "Locked", 2, "crosshair")
        else
            notify("Target Lock", "Released", 1.5, "crosshair")
        end
    end

    bindSingleTap(FC.lockBtn, function() State.Fn.setFreecamTargetLock(not FC.targetLock) end)

    bindSingleTap(FC.resetBtn, function()
        FC.pitchDeg = 0; FC.yawDeg = 0; FC.rollDeg = 0
        I_CamVel = Vector3.zero; I_YawVel = 0; I_PitchVel = 0; I_RollVel = 0; heightVelocity = 0; FC.fovVel = 0
        for k in pairs(FC_UI_Btns) do FC_UI_Btns[k] = false end
        FC.activeHolds = {}
        Camera.FieldOfView = FC.origFov or 70
        local hrp = getRoot()
        if hrp then
            FC.pos = (hrp.CFrame * CFrame.new(0, 2.5, 9)).Position
            if FC.targetLock then
                local centerPos = getCharacterFullFrame(LP.Character)
                if centerPos then
                    local lookCF = CFrame.new(FC.pos, centerPos)
                    local rx, ry, _ = lookCF:ToEulerAnglesYXZ()
                    FC.pitchDeg = math.clamp(math.deg(rx), -80, 80)
                    FC.yawDeg = math.deg(ry)
                end
            end
        else
            FC.pos = Camera.CFrame.Position
        end
        notify("Drone Cam", "View Reset", 1.2, "rotate-ccw")
    end)

    bindSingleTap(eyeBtn, function()
        FC_UI_Hidden = not FC_UI_Hidden
        eyeBtn.Text = FC_UI_Hidden and "👁‍🗨" or "👁"
        for _, b in ipairs(fcButtons) do
            if b ~= eyeBtn then b.Visible = not FC_UI_Hidden end
        end
    end)

    local dragStart, dragStartPos, dragging = nil, nil, false
    cinFloatBtn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; FC._didDrag = false; dragStart = inp.Position; dragStartPos = cinFloatBtn.Position
        end
    end)
    TrackC(UserInputService.InputChanged:Connect(function(inp)
        if dragging and dragStart and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = inp.Position - dragStart
            if delta.Magnitude > 6 then FC._didDrag = true end
            cinFloatBtn.Position = UDim2.new(dragStartPos.X.Scale, dragStartPos.X.Offset + delta.X, dragStartPos.Y.Scale, dragStartPos.Y.Offset + delta.Y)
        end
    end))
    TrackC(UserInputService.InputEnded:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            if not FC._didDrag and State.Fn.toggleSelfSpec then
                State.Fn.toggleSelfSpec(not State.SelfSpec.active)
            end
        end
    end))

    local function startFreecamCapture()
        fcKeysHeld = {}
        table.insert(fcConns, TrackC(UserInputService.InputBegan:Connect(function(inp,gp) if gp then return end; fcKeysHeld[inp.KeyCode] = true; if inp.UserInputType == Enum.UserInputType.MouseButton2 then FC._mr = true; UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition end end)))
        table.insert(fcConns, TrackC(UserInputService.InputEnded:Connect(function(inp) fcKeysHeld[inp.KeyCode] = false; if inp.UserInputType == Enum.UserInputType.MouseButton2 then FC._mr = false; UserInputService.MouseBehavior = Enum.MouseBehavior.Default end end)))
        table.insert(fcConns, TrackC(UserInputService.InputChanged:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseMovement and FC._mr and not FC.targetLock then I_YawVel = I_YawVel - inp.Delta.X * FC.sens * 120; I_PitchVel = I_PitchVel - inp.Delta.Y * FC.sens * 120 end end)))
        table.insert(fcConns, TrackC(UserInputService.InputBegan:Connect(function(inp,gp) if gp or inp.UserInputType ~= Enum.UserInputType.Touch then return end; if inp.Position.X > Camera.ViewportSize.X / 2 then if not fcRotTouch then fcRotTouch = inp; fcRotLast = inp.Position end else if not fcMoveTouch then fcMoveTouch = inp; fcMoveSt = inp.Position; fcJoy = Vector2.zero end end end)))
        table.insert(fcConns, TrackC(UserInputService.TouchMoved:Connect(function(inp)
            if inp == fcRotTouch and fcRotLast then
                local dx = inp.Position.X - fcRotLast.X; local dy = inp.Position.Y - fcRotLast.Y; fcRotLast = inp.Position
                if not FC.targetLock then I_YawVel = I_YawVel - dx * FC.sens * 80; I_PitchVel = I_PitchVel - dy * FC.sens * 80 end
            end
            if inp == fcMoveTouch and fcMoveSt then
                local dx = inp.Position.X - fcMoveSt.X; local dy = inp.Position.Y - fcMoveSt.Y
                local function ad(v,d,m) if math.abs(v) < d then return 0 end; return math.clamp((v - math.sign(v)*d)/(m-d), -1, 1) end
                fcJoy = Vector2.new(ad(dx,15,70), ad(dy,15,70))
            end
        end)))
        table.insert(fcConns, TrackC(UserInputService.InputEnded:Connect(function(inp) if inp.UserInputType ~= Enum.UserInputType.Touch then return end; if inp == fcRotTouch then fcRotTouch = nil; fcRotLast = nil end; if inp == fcMoveTouch then fcMoveTouch = nil; fcMoveSt = nil; fcJoy = Vector2.zero end end)))
    end
    local function stopFreecamCapture() for _, c in ipairs(fcConns) do c:Disconnect() end; fcConns = {}; fcKeysHeld = {}; FC._mr = false; UserInputService.MouseBehavior = Enum.MouseBehavior.Default end

    local function lockCharacterPosition(lock)
        local hrp = getRoot(); local hum = getHum()
        if lock then
            if hrp then
                lockedPos = hrp.Position; lockedCF = hrp.CFrame
                freecamLockBP = Instance.new("BodyPosition", hrp); freecamLockBP.Name = "XKID_FreecamBP"; freecamLockBP.MaxForce = Vector3.new(9e9,9e9,9e9); freecamLockBP.P = 50000; freecamLockBP.D = 5000; freecamLockBP.Position = lockedPos
                freecamLockBG = Instance.new("BodyGyro", hrp); freecamLockBG.Name = "XKID_FreecamBG"; freecamLockBG.MaxTorque = Vector3.new(9e9,9e9,9e9); freecamLockBG.P = 50000; freecamLockBG.CFrame = lockedCF
                hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
            end
            if hum then FC.savedWalkSpeed = hum.WalkSpeed; FC.savedJumpPower = hum.JumpPower; hum.WalkSpeed = 0; hum.JumpPower = 0 end
            if not lockRenderStepConnected then
                RunService:BindToRenderStep("XKIDFreecamLock", Enum.RenderPriority.Last.Value, function()
                    if not FC.active then return end
                    local cHrp = getRoot()
                    if cHrp and lockedPos then
                        if freecamLockBP then freecamLockBP.Position = lockedPos end
                        if freecamLockBG and lockedCF then freecamLockBG.CFrame = lockedCF end
                        cHrp.AssemblyLinearVelocity = Vector3.zero; cHrp.AssemblyAngularVelocity = Vector3.zero
                        if math.abs(cHrp.Position.Y - lockedPos.Y) > 0.05 then cHrp.CFrame = CFrame.new(lockedPos.X, lockedPos.Y, lockedPos.Z) * CFrame.Angles(0, cHrp.Orientation.Y, 0) end
                    end
                end)
                lockRenderStepConnected = true
            end
        else
            if freecamLockBP then freecamLockBP:Destroy(); freecamLockBP = nil end
            if freecamLockBG then freecamLockBG:Destroy(); freecamLockBG = nil end
            if lockRenderStepConnected then RunService:UnbindFromRenderStep("XKIDFreecamLock"); lockRenderStepConnected = false end
            local cHum = getHum(); if cHum then cHum.WalkSpeed = FC.savedWalkSpeed; cHum.JumpPower = FC.savedJumpPower end
            if getRoot() then getRoot().AssemblyLinearVelocity = Vector3.zero; getRoot().AssemblyAngularVelocity = Vector3.zero end
            lockedPos = nil; lockedCF = nil
        end
    end

    local function startFreecamLoop()
        RunService:BindToRenderStep("XKIDFreecam", Enum.RenderPriority.Camera.Value + 1, function(dt)
            if not FC.active then return end
            Camera.CameraType = Enum.CameraType.Scriptable
            local safeDt = math.clamp(dt, 0.001, 0.05)

            local rollTarget = 0
            if FC_UI_Btns.rollLeft and not FC_UI_Btns.rollRight then
                rollTarget = -45
            elseif FC_UI_Btns.rollRight and not FC_UI_Btns.rollLeft then
                rollTarget = 45
            end
            if rollTarget == 0 then
                I_RollVel = I_RollVel * math.max(0, 1 - safeDt * 18)
            else
                I_RollVel = I_RollVel + (rollTarget - I_RollVel) * math.clamp(safeDt * 10, 0, 1)
            end
            FC.rollDeg = (FC.rollDeg + I_RollVel * safeDt) % 360

            local baseRotCF = CFrame.Angles(0, math.rad(FC.yawDeg), 0) * CFrame.Angles(math.rad(FC.pitchDeg), 0, 0)
            local moveBasisCF = CFrame.new(FC.pos) * baseRotCF

            local joyX, joyY = fcJoy.X, fcJoy.Y
            if not onMobile then
                if fcKeysHeld[Enum.KeyCode.W] then joyY = joyY - 1 end
                if fcKeysHeld[Enum.KeyCode.S] then joyY = joyY + 1 end
                if fcKeysHeld[Enum.KeyCode.D] then joyX = joyX + 1 end
                if fcKeysHeld[Enum.KeyCode.A] then joyX = joyX - 1 end
            end
            local rawMove = Vector2.new(joyX, joyY); if rawMove.Magnitude > 1 then rawMove = rawMove.Unit end
            I_CamVel = I_CamVel:Lerp((moveBasisCF.LookVector * (-rawMove.Y) + moveBasisCF.RightVector * rawMove.X) * (FC.speed * 60), math.clamp(safeDt * 4, 0, 1))

            local heightTarget = 0
            if fcKeysHeld[Enum.KeyCode.E] or FC_UI_Btns.up then heightTarget = FC.speed * 60 end
            if fcKeysHeld[Enum.KeyCode.Q] or FC_UI_Btns.down then heightTarget = -FC.speed * 60 end
            heightVelocity = (heightTarget == 0) and heightVelocity * math.max(0, 1 - safeDt * 10) or heightVelocity + (heightTarget - heightVelocity) * math.clamp(safeDt * 3.5, 0, 1)

            FC.pos = FC.pos + (I_CamVel + Vector3.new(0, heightVelocity, 0)) * safeDt

            local finalCF
            if FC.targetLock then
                local centerPos, charHeight = getCharacterFullFrame(LP.Character)
                if centerPos then
                    local lookCF = CFrame.new(FC.pos, centerPos)
                    finalCF = Camera.CFrame:Lerp(lookCF, math.clamp(safeDt * 10, 0, 1))
                    if FC.fullBodyAutoFrame and not FC_UI_Btns.zoomIn and not FC_UI_Btns.zoomOut then
                        local dist = (centerPos - FC.pos).Magnitude
                        if dist > 0.5 then
                            local desiredFov = math.clamp(math.deg(2 * math.atan((charHeight * 0.72) / dist)), 25, 105)
                            Camera.FieldOfView = Camera.FieldOfView + (desiredFov - Camera.FieldOfView) * math.clamp(safeDt * 5, 0, 1)
                        end
                    else
                        local zoomTarget = 0
                        if FC_UI_Btns.zoomIn then zoomTarget = -1.5 end
                        if FC_UI_Btns.zoomOut then zoomTarget = 1.5 end
                        FC.fovVel = (FC.fovVel or 0) + (zoomTarget - (FC.fovVel or 0)) * math.clamp(safeDt * 8, 0, 1)
                        Camera.FieldOfView = math.clamp(Camera.FieldOfView + FC.fovVel * safeDt * 60, 10, 120)
                    end
                else
                    finalCF = CFrame.new(FC.pos) * baseRotCF
                end
            else
                I_YawVel = I_YawVel * math.max(0, 1 - safeDt * 14)
                I_PitchVel = I_PitchVel * math.max(0, 1 - safeDt * 14)
                FC.yawDeg = FC.yawDeg + I_YawVel * safeDt
                FC.pitchDeg = math.clamp(FC.pitchDeg + I_PitchVel * safeDt, -80, 80)
                local zoomTarget = 0
                if FC_UI_Btns.zoomIn then zoomTarget = -1.5 end
                if FC_UI_Btns.zoomOut then zoomTarget = 1.5 end
                FC.fovVel = (FC.fovVel or 0) + (zoomTarget - (FC.fovVel or 0)) * math.clamp(safeDt * 8, 0, 1)
                Camera.FieldOfView = math.clamp(Camera.FieldOfView + FC.fovVel * safeDt * 60, 10, 120)
                finalCF = CFrame.new(FC.pos) * CFrame.Angles(0, math.rad(FC.yawDeg), 0) * CFrame.Angles(math.rad(FC.pitchDeg), 0, 0)
            end

            Camera.CFrame = finalCF * CFrame.Angles(0, 0, math.rad(FC.rollDeg))
        end)
    end
    local function fullCleanupFreecam()
        RunService:UnbindFromRenderStep("XKIDFreecam")
        stopFreecamCapture(); lockCharacterPosition(false)
        local hum = getHum(); if hum then hum.WalkSpeed = FC.savedWalkSpeed; hum.UseJumpPower = true; hum.JumpPower = FC.savedJumpPower; hum.AutoRotate = true end
        Camera.CameraType = Enum.CameraType.Custom; Camera.FieldOfView = FC.origFov
        if FCUI then FCUI.Enabled = false end
        for k in pairs(FC_UI_Btns) do FC_UI_Btns[k] = false end
        FC.activeHolds = {}
        FC_UI_Hidden = false; eyeBtn.Text = "👁"
        FC.rollDeg = 0; FC.pitchDeg = 0; FC.yawDeg = 0; FC.fovVel = 0; I_RollVel = 0
        for _, b in ipairs(fcButtons) do b.Visible = true end
    end

    State.Fn.toggleFreecam = function(v)
        if v then
            if State.Fly.active and State.Fn.toggleFly then State.Fn.toggleFly(false) end
            if State.Security.shiftLock and State.Fn.toggleShiftLock then State.Fn.toggleShiftLock(false) end
            if State.POV.active and State.Fn.togglePOV then State.Fn.togglePOV(false) end
            if State.SelfSpec.active and State.Fn.toggleSelfSpec then State.Fn.toggleSelfSpec(false) end
            if State.Spec.active then State.Spec.active = false; if State.Fn.stopSpecLoop then State.Fn.stopSpecLoop() end; if State.Fn.stopSpecCapture then State.Fn.stopSpecCapture() end end
            if State.Teleport and State.Teleport.clickConn then State.Teleport.clickConn:Disconnect(); State.Teleport.clickConn = nil end
            State.Fn.applyDeviceButtonLayout()
            FC.active = true; local cf = Camera.CFrame; FC.pos = cf.Position; FC.pitchDeg = 0; FC.yawDeg = 0; FC.rollDeg = 0
            I_CamVel = Vector3.zero; I_YawVel = 0; I_PitchVel = 0; I_RollVel = 0; heightVelocity = 0; fcJoy = Vector2.zero; FC.fovVel = 0
            lockCharacterPosition(true); FC.origFov = Camera.FieldOfView; startFreecamCapture(); startFreecamLoop()
            if FCUI then FCUI.Enabled = true end
            FC_UI_Hidden = false; eyeBtn.Text = "👁"
            for _, b in ipairs(fcButtons) do b.Visible = true end
            if cinFloatBtn then cinFloatBtn.Visible = true end
            if State.Cinema.hideUI then FCUI.Enabled = false end
            notify("Free Cam", "Active • " .. detectDeviceProfile(), 2, "video")
        else
            FC.active = false; fullCleanupFreecam()
            if cinFloatBtn then cinFloatBtn.Visible = false end
            notify("Free Cam", "Off", 1.5, "video")
        end
    end

    local SS = State.SelfSpec
    local ssTM, ssPinch, ssPinchD, ssPan, ssConns = nil, {}, nil, Vector2.zero, {}
    local function startSSGesture()
        ssConns = {}
        table.insert(ssConns, TrackC(UserInputService.InputBegan:Connect(function(inp,gp) if gp or not SS.active or inp.UserInputType ~= Enum.UserInputType.Touch then return end table.insert(ssPinch, inp) ssTM = #ssPinch == 1 and inp or nil end)))
        table.insert(ssConns, TrackC(UserInputService.InputChanged:Connect(function(inp)
            if not SS.active or inp.UserInputType ~= Enum.UserInputType.Touch then return end
            if #ssPinch == 1 and inp == ssTM then ssPan = ssPan + Vector2.new(inp.Delta.X, inp.Delta.Y)
            elseif #ssPinch >= 2 then local d = (ssPinch[1].Position - ssPinch[2].Position).Magnitude; if ssPinchD then local diff = d - ssPinchD; Camera.FieldOfView = math.clamp(Camera.FieldOfView - diff * 0.15, 15, 115); SS.radius = math.clamp(SS.radius - diff * 0.03, 3, 30) end; ssPinchD = d end
        end)))
        table.insert(ssConns, TrackC(UserInputService.InputEnded:Connect(function(inp) if inp.UserInputType ~= Enum.UserInputType.Touch then return end for i, v in ipairs(ssPinch) do if v == inp then table.remove(ssPinch, i) break end end ssPinchD = nil; ssTM = #ssPinch == 1 and ssPinch[1] or nil end)))
    end
    local function stopSSGesture() for _, c in ipairs(ssConns) do c:Disconnect() end; ssConns = {}; ssTM = nil; ssPinch = {}; ssPinchD = nil; ssPan = Vector2.zero end

    local function startSelfSpecLoop()
        RunService:UnbindFromRenderStep("XKIDSelfSpec")
        SS._smoothPos = nil
        RunService:BindToRenderStep("XKIDSelfSpec", Enum.RenderPriority.Camera.Value + 1, function(dt)
            if not SS.active then return end
            pcall(function()
                local targetChar = LP.Character; local targetHrp = getCharRoot(targetChar); if not targetHrp then return end
                Camera.CameraType = Enum.CameraType.Scriptable
                local safeDt = math.clamp(dt, 0.001, 0.05)
                local pan, sens = ssPan, onMobile and 0.2 or 0.3; ssPan = Vector2.zero
                local distMult = SS.distanceMult or 1
                local heightOff = SS.heightOffset or 0
                local radius = (SS.radius or 8) * distMult
                local height = (SS.height or 2.2) + heightOff
                local speed = SS.speed or 1
                local mode = SS.mode or "Orbit 360"
                local t = tick()

                if #ssPinch == 0 and pan.Magnitude < 0.01 then
                    if mode == "Orbit 360" then
                        SS.orbitYaw = SS.orbitYaw + safeDt * 35 * speed
                        SS.orbitPitch = SS.orbitPitch + (14 - SS.orbitPitch) * safeDt * 2
                    elseif mode == "Slow Parallax" then
                        SS.orbitYaw = SS.orbitYaw + safeDt * 12 * speed
                        SS.orbitPitch = SS.orbitPitch + (10 + math.sin(t * 0.35 * speed) * 4 - SS.orbitPitch) * safeDt * 2
                        radius = radius + math.sin(t * 0.3 * speed) * 1.2
                    elseif mode == "Cinematic Drift" then
                        SS.orbitYaw = SS.orbitYaw + safeDt * 16 * speed
                        SS.orbitPitch = SS.orbitPitch + (16 + math.sin(t * 0.45 * speed) * 10 - SS.orbitPitch) * safeDt * 2
                    elseif mode == "Smooth Dolly" then
                        SS.orbitYaw = SS.orbitYaw + safeDt * 8 * speed
                        SS.orbitPitch = SS.orbitPitch + (8 - SS.orbitPitch) * safeDt * 2
                        local dolly = math.sin(t * 0.45 * speed)
                        radius = (6 + dolly * 2.5) * distMult
                        Camera.FieldOfView = math.clamp(70 - dolly * 7, 50, 85)
                    elseif mode == "Crane Shot" then
                        if SS._craneInit == nil then SS._craneInit = t; SS.orbitPitch = -12 end
                        local progress = math.clamp((t - SS._craneInit) / 6, 0, 1)
                        local ease = 1 - math.pow(1 - progress, 3)
                        height = height + ease * 5.5
                        SS.orbitPitch = SS.orbitPitch + (12 - SS.orbitPitch) * safeDt * 1.5
                        SS.orbitYaw = SS.orbitYaw + safeDt * 14 * speed
                        radius = (9 - ease * 2) * distMult
                    elseif mode == "Hero Low-Angle" then
                        SS.orbitYaw = SS.orbitYaw + safeDt * 14 * speed
                        SS.orbitPitch = SS.orbitPitch + (-18 - SS.orbitPitch) * safeDt * 2
                        height = math.max(-1.2, height - 1.5)
                        radius = 5.5 * distMult
                        Camera.FieldOfView = 76
                    elseif mode == "Talent Close-Up" then
                        SS.orbitYaw = SS.orbitYaw + safeDt * 12 * speed
                        SS.orbitPitch = SS.orbitPitch + (18 - SS.orbitPitch) * safeDt * 2
                        radius = 4.2 * distMult
                        height = height + 0.8
                    elseif mode == "TikTok Reveal" then
                        if SS._revealInit == nil then SS._revealInit = t; SS.orbitPitch = 28 end
                        local progress = math.clamp((t - SS._revealInit) / 3, 0, 1)
                        local ease = 1 - math.pow(1 - progress, 3)
                        radius = (13 - ease * 7) * distMult
                        SS.orbitPitch = SS.orbitPitch + (8 - SS.orbitPitch) * safeDt * 2.5
                        SS.orbitYaw = SS.orbitYaw + safeDt * 18 * speed
                        Camera.FieldOfView = 68 + ease * 6
                    elseif mode == "Epic Wide Pan" then
                        SS.orbitYaw = SS.orbitYaw + safeDt * 20 * speed
                        SS.orbitPitch = SS.orbitPitch + (22 - SS.orbitPitch) * safeDt * 2
                        radius = 12 * distMult
                        Camera.FieldOfView = 82
                    elseif mode == "FPV Drone" then
                        SS.orbitYaw = SS.orbitYaw + safeDt * 45 * speed
                        SS.orbitPitch = SS.orbitPitch + (6 + math.sin(t * 0.7 * speed) * 8 - SS.orbitPitch) * safeDt * 2.5
                        radius = 5 * distMult
                        SS.roll = math.sin(t * 0.6 * speed) * 7
                    elseif mode == "Spiral Ascent" then
                        SS.orbitYaw = SS.orbitYaw + safeDt * 32 * speed
                        local wave = (math.sin(t * 0.4 * speed) + 1) * 0.5
                        height = height + wave * 4
                        SS.orbitPitch = SS.orbitPitch + ((5 + wave * 25) - SS.orbitPitch) * safeDt * 2
                        radius = (7 + (1 - wave) * 2) * distMult
                    elseif mode == "Dutch Tilt Drift" then
                        SS.orbitYaw = SS.orbitYaw + safeDt * 18 * speed
                        SS.orbitPitch = SS.orbitPitch + (10 - SS.orbitPitch) * safeDt * 2
                        SS.roll = 10 + math.sin(t * 0.4 * speed) * 4
                    elseif mode == "Anamorphic Sweep" then
                        SS.orbitYaw = SS.orbitYaw + safeDt * 24 * speed
                        SS.orbitPitch = SS.orbitPitch + (4 - SS.orbitPitch) * safeDt * 2
                        radius = 7.5 * distMult
                        Camera.FieldOfView = 62
                    elseif mode == "Steady Follow" then
                        local _, ry, _ = targetHrp.CFrame:ToEulerAnglesYXZ()
                        local targetYaw = -math.deg(ry)
                        SS.orbitYaw = SS.orbitYaw + (targetYaw - SS.orbitYaw) * math.clamp(safeDt * 3 * speed, 0, 1)
                        SS.orbitPitch = SS.orbitPitch + (12 - SS.orbitPitch) * safeDt * 2
                    elseif mode == "360 Showcase" then
                        SS.orbitYaw = SS.orbitYaw + safeDt * 28 * speed
                        SS.orbitPitch = SS.orbitPitch + (8 - SS.orbitPitch) * safeDt * 2
                        radius = 7.2 * distMult
                    end
                else
                    SS._revealInit = nil; SS._craneInit = nil
                end

                SS.orbitYaw = SS.orbitYaw + pan.X * sens
                SS.orbitPitch = math.clamp(SS.orbitPitch + pan.Y * sens, -80, 80)

                local centerPos, charHeight = getCharacterFullFrame(targetChar)
                local rawTarget = (SS.fullBodyLock and centerPos) or (targetHrp.Position + Vector3.new(0, height * 0.45, 0))
                if not SS._smoothPos then SS._smoothPos = rawTarget end
                SS._smoothPos = SS._smoothPos:Lerp(rawTarget, math.clamp(safeDt * (SS.damping or 6), 0.05, 1))

                if SS.fullBodyLock and charHeight then
                    radius = math.max(radius, charHeight * 1.35)
                end

                local desiredPos = (CFrame.new(SS._smoothPos) * CFrame.Angles(0, math.rad(-SS.orbitYaw), 0) * CFrame.Angles(math.rad(-SS.orbitPitch), 0, 0) * CFrame.new(0, 0, radius)).Position
                local desiredCF = CFrame.new(desiredPos, SS._smoothPos)
                if SS.roll and (mode == "FPV Drone" or mode == "Dutch Tilt Drift") then
                    desiredCF = desiredCF * CFrame.Angles(0, 0, math.rad(SS.roll))
                end
                Camera.CFrame = Camera.CFrame:Lerp(desiredCF, math.clamp(safeDt * 12, 0.1, 1))
            end)
        end)
    end

    local function stopSelfSpecLoop()
        RunService:UnbindFromRenderStep("XKIDSelfSpec")
        Camera.CameraType = Enum.CameraType.Custom
        Camera.FieldOfView = SS.origFov
        SS.active = false; SS.orbitYaw = 0; SS.orbitPitch = 15; SS.radius = 8; SS.height = 2.2
        ssPan = Vector2.zero; SS._smoothPos = nil; SS._revealInit = nil; SS._craneInit = nil; SS.roll = 0
    end

    State.Fn.toggleSelfSpec = function(v)
        if v then
            if FC.active then State.Fn.toggleFreecam(false) end
            if State.Fly.active and State.Fn.toggleFly then State.Fn.toggleFly(false) end
            if State.POV.active and State.Fn.togglePOV then State.Fn.togglePOV(false) end
            if State.Spec.active then State.Spec.active = false; if State.Fn.stopSpecLoop then State.Fn.stopSpecLoop() end; if State.Fn.stopSpecCapture then State.Fn.stopSpecCapture() end end
            if State.Teleport and State.Teleport.clickConn then State.Teleport.clickConn:Disconnect(); State.Teleport.clickConn = nil end
            SS.active = true; SS.origFov = Camera.FieldOfView; SS.orbitYaw = 0; SS.orbitPitch = 15
            SS.radius = SS.radius or 8; SS.height = SS.height or 2.2; SS.roll = 0; SS._revealInit = nil; SS._craneInit = nil
            startSSGesture(); startSelfSpecLoop()
            if cinFloatBtn then cinFloatBtn.Visible = true; cinFloatBtn.Text = "⏹"; cinStroke.Color = Color3.fromRGB(255,60,60) end
            notify("Cinematic Cam", SS.mode, 2, "clapperboard")
        else
            SS.active = false; stopSSGesture(); stopSelfSpecLoop()
            if not FC.active and cinFloatBtn then cinFloatBtn.Visible = false; cinFloatBtn.Text = "🎬"; cinStroke.Color = Color3.fromRGB(255,70,120) end
            notify("Cinematic Cam", "Off", 1.5, "clapperboard")
        end
    end
end

-- ================================ COLOR GRADING & FPS BOOST ================================
do
    local FILTER_PRESETS = {
        Mendung_HD = { tint = Color3.fromRGB(180,185,200), sat = -0.3, con = 0.1, bri = -0.15, bloomI = 0.05, bloomS = 24, time = 10, lightB = 0.7 },
        Cool_Blue_HD = { tint = Color3.fromRGB(180,200,255), sat = 0.1, con = 0.15, bri = 0.05, bloomI = 0.2, bloomS = 24, time = 12, lightB = 1.2 },
        Soft_Fade_HD = { tint = Color3.fromRGB(255,240,235), sat = -0.1, con = -0.05, bri = 0.1, bloomI = 0.4, bloomS = 35, time = 15, lightB = 1.3 },
        Adaptif_Langit_HD = { tint = Color3.new(1,1,1), sat = 0.15, con = 0.2, bri = 0.05, bloomI = 0.15, bloomS = 24, time = 13, lightB = 1.5 },
        Edgy_HD = { tint = Color3.fromRGB(200,195,210), sat = -0.5, con = 0.4, bri = -0.1, bloomI = 0.3, bloomS = 20, time = 8, lightB = 0.8 },
        Full_Bright_HD = { tint = Color3.new(1,1,1), sat = 0, con = 0, bri = 0, bloomI = 0, bloomS = 24, time = 12, lightB = 3, shadow = false, ambient = Color3.new(1,1,1), outdoor = Color3.new(1,1,1) },
        Soft_Pastel_HD = { tint = Color3.fromRGB(255,240,245), sat = -0.05, con = 0.05, bri = 0, bloomI = 0.3, bloomS = 24, time = 8, lightB = 1 },
        Cinematic_Soft = { tint = Color3.new(1,1,1), sat = 0.1, con = 0.15, bri = 0.05, bloomI = 0.2, bloomS = 24, time = 17, lightB = 1 },
        Ultra_HD = { tint = Color3.new(1,1,1), sat = 0.2, con = 0.3, bri = 0, bloomI = 0.2, bloomS = 24, time = 14, lightB = 1 },
        Realistic = { tint = Color3.new(1,1,1), sat = 0.1, con = 0.2, bri = 0, bloomI = 0.15, bloomS = 24, time = 15, lightB = 1 },
        Night_HD = { tint = Color3.fromRGB(200,200,255), sat = 0.1, con = 0.2, bri = 0, bloomI = 0.15, bloomS = 24, time = 1, lightB = 1 },
        Senja = { tint = Color3.fromRGB(255,180,120), sat = 0.2, con = 0.1, bri = 0.05, bloomI = 0.5, bloomS = 40, time = 17.5, lightB = 1 },
        Cinematic_Film = { tint = Color3.fromRGB(200,210,230), sat = -0.15, con = 0.25, bri = -0.05, bloomI = 0.15, bloomS = 20, time = 16, lightB = 1 },
        Golden_Hour = { tint = Color3.fromRGB(255,200,100), sat = 0.1, con = 0.15, bri = 0.1, bloomI = 0.4, bloomS = 35, time = 17.5, lightB = 1 },
        Moody_Blue = { tint = Color3.fromRGB(150,170,255), sat = 0.05, con = 0.2, bri = -0.1, bloomI = 0.1, bloomS = 24, time = 2, lightB = 1 },
        Vintage = { tint = Color3.fromRGB(210,180,140), sat = -0.2, con = 0.15, bri = -0.05, bloomI = 0.1, bloomS = 20, time = 16, lightB = 1.1 },
        Cyberpunk = { tint = Color3.fromRGB(255,80,200), sat = 0.4, con = 0.3, bri = 0.05, bloomI = 0.8, bloomS = 40, time = 2, lightB = 1.5 },
        Sunset = { tint = Color3.fromRGB(255,150,80), sat = 0.3, con = 0.1, bri = 0.05, bloomI = 0.6, bloomS = 35, time = 18, lightB = 1.2 },
        Pastel = { tint = Color3.fromRGB(255,220,240), sat = -0.1, con = 0.05, bri = 0.05, bloomI = 0.3, bloomS = 30, time = 13, lightB = 1.2 },
        Noir = { tint = Color3.fromRGB(200,200,200), sat = -0.5, con = 0.4, bri = -0.1, bloomI = 0, bloomS = 24, time = 10, lightB = 0.8 },
        Shade_Soft = { tint = Color3.fromRGB(180,190,210), sat = -0.1, con = 0.1, bri = -0.05, bloomI = 0.1, bloomS = 24, time = 12, lightB = 0.9 },
        Shade_HD = { tint = Color3.fromRGB(200,205,220), sat = -0.25, con = 0.25, bri = -0.08, bloomI = 0.15, bloomS = 24, time = 14, lightB = 1.2, shadow = true },
        Reshade_Lite = { tint = Color3.fromRGB(220,225,240), sat = 0.1, con = 0.15, bri = 0.02, bloomI = 0.2, bloomS = 24, time = 14, lightB = 1.5 },
        Reshade_Ultra = { tint = Color3.fromRGB(215,220,235), sat = 0.2, con = 0.3, bri = 0.05, bloomI = 0.5, bloomS = 32, time = 14, lightB = 1.8, shadow = true, envSpecular = 0.8, envDiffuse = 0.6, atmosphere = true },
        Reshade_RTX = { tint = Color3.fromRGB(210,215,235), sat = 0.25, con = 0.35, bri = 0.06, bloomI = 0.7, bloomS = 36, time = 14, lightB = 2.0, shadow = true, envSpecular = 1, envDiffuse = 1, atmosphere = true, sunRays = true },
    }

    State.suppressFilterSettings = false

    State.Fn.syncSlidersFromSettings = function()
        local S = State.FilterSliders
        if S.saturation then pcall(function() S.saturation:SetValue(State.FilterSettings.saturation) end) end
        if S.contrast then pcall(function() S.contrast:SetValue(State.FilterSettings.contrast) end) end
        if S.brightness then pcall(function() S.brightness:SetValue(State.FilterSettings.brightness) end) end
        if S.exposure then pcall(function() S.exposure:SetValue(State.FilterSettings.exposure) end) end
        if S.shade then pcall(function() S.shade:SetValue(State.FilterSettings.shade) end) end
        if S.warmth then pcall(function() S.warmth:SetValue(State.FilterSettings.warmth) end) end
        if S.vignette then pcall(function() S.vignette:SetValue(State.FilterSettings.vignette) end) end
        if S.bloomI then pcall(function() S.bloomI:SetValue(State.FilterSettings.bloomI) end) end
        if S.bloomS then pcall(function() S.bloomS:SetValue(State.FilterSettings.bloomS) end) end
        if S.lightB then pcall(function() S.lightB:SetValue(State.FilterSettings.lightB) end) end
        if S.clockTime then pcall(function() S.clockTime:SetValue(State.FilterSettings.clockTime) end) end
    end

    local function resetFilterOnly()
        for _, v in pairs(Lighting:GetChildren()) do
            if v.Name == "_XKID_FILTER" or v.Name == "_XKID_SHADE" or v.Name == "_XKID_WARMTH" or v.Name == "_XKID_VIGNETTE" or v.Name == "_XKID_ATMO" or v.Name == "_XKID_RAYS" then v:Destroy() end
        end
        pcall(function() Lighting.EnvironmentSpecularScale = originalLighting.EnvironmentSpecularScale end)
        pcall(function() Lighting.EnvironmentDiffuseScale = originalLighting.EnvironmentDiffuseScale end)
    end

    local function resetToDefaultRoblox()
        resetFilterOnly()
        Lighting.ClockTime = originalLighting.ClockTime
        Lighting.Brightness = originalLighting.Brightness
        Lighting.Ambient = originalLighting.Ambient
        Lighting.OutdoorAmbient = originalLighting.OutdoorAmbient
        Lighting.GlobalShadows = originalLighting.GlobalShadows
        Lighting.ExposureCompensation = originalLighting.ExposureCompensation
        Lighting.FogEnd = originalLighting.FogEnd
        pcall(function() Lighting.FogStart = originalLighting.FogStart end)
        pcall(function() Lighting.FogColor = originalLighting.FogColor end)
        notify("Color Grading", "Default", 1.5, "palette")
    end

    State.Fn.applyFilterSettings = function()
        resetFilterOnly()
        local fs = State.FilterSettings
        Lighting.Brightness = fs.lightB
        Lighting.ClockTime = fs.clockTime
        local cc = Instance.new("ColorCorrectionEffect", Lighting)
        cc.Name = "_XKID_FILTER"
        cc.TintColor = Color3.fromRGB(255, 255, 255)
        cc.Saturation = fs.saturation / 10
        cc.Contrast = fs.contrast / 10
        cc.Brightness = fs.brightness / 10
        Lighting.ExposureCompensation = fs.exposure / 10
        if fs.shade > 0 then
            local s = Instance.new("ColorCorrectionEffect", Lighting)
            s.Name = "_XKID_SHADE"
            local sv = 1 - (fs.shade / 10)
            s.TintColor = Color3.fromRGB(sv*255,sv*255,sv*255)
            s.Brightness = -fs.shade / 30
            s.Contrast = fs.shade / 50
        end
        if fs.warmth ~= 0 then
            local w = Instance.new("ColorCorrectionEffect", Lighting)
            w.Name = "_XKID_WARMTH"
            local wv = math.clamp(fs.warmth / 10, -1, 1)
            if wv > 0 then w.TintColor = Color3.fromRGB(255, 255 - wv*150, 255 - wv*200)
            else local w2 = -wv; w.TintColor = Color3.fromRGB(255 - w2*150, 255 - w2*50, 255) end
        end
        if fs.vignette > 0 then
            local v = Instance.new("BloomEffect", Lighting)
            v.Name = "_XKID_VIGNETTE"
            v.Intensity = fs.vignette / 20
            v.Size = 10
            v.Threshold = 0.5
        end
        if fs.bloomI > 0 then
            local b = Instance.new("BloomEffect", Lighting)
            b.Name = "_XKID_FILTER"
            b.Intensity = fs.bloomI / 5
            b.Size = fs.bloomS
        end
    end

    State.Fn.applyFilter = function(filterName)
        resetFilterOnly()
        Lighting.ClockTime = originalLighting.ClockTime
        Lighting.Brightness = originalLighting.Brightness
        Lighting.Ambient = originalLighting.Ambient
        Lighting.OutdoorAmbient = originalLighting.OutdoorAmbient
        Lighting.GlobalShadows = originalLighting.GlobalShadows
        Lighting.FogEnd = originalLighting.FogEnd
        Lighting.ExposureCompensation = originalLighting.ExposureCompensation
        pcall(function() Lighting.FogStart = originalLighting.FogStart end)
        pcall(function() Lighting.FogColor = originalLighting.FogColor end)
        if filterName == "Default" then
            State.FilterSettings.saturation = 0; State.FilterSettings.contrast = 0; State.FilterSettings.brightness = 0
            State.FilterSettings.exposure = 0; State.FilterSettings.shade = 0; State.FilterSettings.warmth = 0
            State.FilterSettings.vignette = 0; State.FilterSettings.bloomI = 0; State.FilterSettings.bloomS = 24
            State.FilterSettings.lightB = originalLighting.Brightness or 2
            State.FilterSettings.clockTime = originalLighting.ClockTime or 14
            State.suppressFilterSettings = true; State.Fn.syncSlidersFromSettings(); State.suppressFilterSettings = false
            resetToDefaultRoblox()
            return
        end
        local preset = FILTER_PRESETS[filterName:gsub(" ", "_")]
        if preset then
            Lighting.ClockTime = preset.time or 14
            Lighting.Brightness = preset.lightB or 1
            Lighting.ExposureCompensation = preset.exp or 0
            Lighting.GlobalShadows = preset.shadow ~= false
            if preset.ambient then Lighting.Ambient = preset.ambient end
            if preset.outdoor then Lighting.OutdoorAmbient = preset.outdoor end
            if preset.envSpecular then pcall(function() Lighting.EnvironmentSpecularScale = preset.envSpecular end) end
            if preset.envDiffuse then pcall(function() Lighting.EnvironmentDiffuseScale = preset.envDiffuse end) end
            if preset.atmosphere then pcall(function() local atmo = Instance.new("Atmosphere", Lighting); atmo.Name = "_XKID_ATMO"; atmo.Density = 0.3; atmo.Haze = 0.5; atmo.Glare = 0.1 end) end
            if preset.sunRays then pcall(function() local sr = Instance.new("SunRaysEffect", Lighting); sr.Name = "_XKID_RAYS"; sr.Intensity = 0.15; sr.Spread = 0.5 end) end
            local cc = Instance.new("ColorCorrectionEffect", Lighting)
            cc.Name = "_XKID_FILTER"
            cc.TintColor = preset.tint
            cc.Saturation = preset.sat or 0
            cc.Contrast = preset.con or 0
            cc.Brightness = preset.bri or 0
            if preset.bloomI and preset.bloomI > 0 then
                local b = Instance.new("BloomEffect", Lighting)
                b.Name = "_XKID_FILTER"
                b.Intensity = preset.bloomI
                b.Size = preset.bloomS or 24
            end
            State.FilterSettings.saturation = (preset.sat or 0) * 10
            State.FilterSettings.contrast = (preset.con or 0) * 10
            State.FilterSettings.brightness = (preset.bri or 0) * 10
            State.FilterSettings.exposure = (preset.exp or 0) * 10
            State.FilterSettings.shade = 0; State.FilterSettings.warmth = 0; State.FilterSettings.vignette = 0
            State.FilterSettings.bloomI = (preset.bloomI or 0) * 5
            State.FilterSettings.bloomS = preset.bloomS or 24
            State.FilterSettings.lightB = preset.lightB or 2
            State.FilterSettings.clockTime = preset.time or 14
            State.suppressFilterSettings = true; State.Fn.syncSlidersFromSettings(); State.suppressFilterSettings = false
            notify("Color Grading", filterName, 2, "palette")
        end
    end

    -- FPS Boost / Potato Mode
    State.Fn.applyFPSBoost = function()
        State.Utility.fpsBoost = true
        pcall(function()
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 9e9
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") and not v.Name:find("_XKID_") then
                pcall(function() v.Enabled = false end)
            end
        end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                pcall(function()
                    obj.Material = Enum.Material.Plastic
                    obj.Reflectance = 0
                    obj.CastShadow = false
                end)
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                pcall(function() obj.Transparency = 1 end)
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
                pcall(function() obj.Enabled = false end)
            end
        end
        notify("FPS Boost", "Potato Mode Applied", 2, "zap")
    end
end

-- ================================ UI WINDOW & TABS ================================
local Window = WindUI:CreateWindow({
    Title = "XKID_HUB v2.2", Icon = "bluetooth", Author = "@WTF.XKID", Folder = "XKIDHub",
    Size = UDim2.fromOffset(360, 320), Transparent = true, Theme = "Crimson", SideBarWidth = 155,
    User = { Enabled = true, Anonymous = false }, Topbar = { Height = 40, ButtonsType = "Default" },
})
pcall(function() WindUI:SetFont("rbxassetid://127896232205472") end)
pcall(function() WindUI:SetNotificationLower(true) end)
pcall(function() Window.User:SetDisplayName(LP.DisplayName); Window.User:SetUsername("@" .. LP.Name) end)
Window:EditOpenButton({ Title = "WTF.XKID", Icon = "github", CornerRadius = UDim.new(1,0), StrokeThickness = 2, StrokeColor = Color3.fromRGB(255,70,120), Enabled = true, Draggable = true, Scale = 0.72 })

do
    local FpsTag = Window:Tag({ Title = "FPS: -- | Ping: --", Color = Color3.fromRGB(255,215,0), Icon = "activity" })
    Window:Tag({ Title = "v2.2", Color = Color3.fromRGB(255,215,0), Icon = "tag" })
    TrackT(task.spawn(function()
        while getgenv()._XKID_RUNNING do
            task.wait(1)
            if not FpsTag then break end
            if FpsTag.SetTitle then pcall(function() FpsTag:SetTitle("FPS: " .. State.Stats.fps .. " | Ping: " .. State.Stats.ping .. "ms") end) end
        end
    end))
end

-- TAB: OVERVIEW
do
    local TabInfo = Window:Tab({ Title = "Overview", Icon = "activity" })
    local execName = executor.name; local accountAge = LP.AccountAge .. "d"
    local avatarImage = "rbxthumb://type=AvatarHeadShot&id=" .. LP.UserId .. "&w=420&h=420"
    local afkStatusParagraph = TabInfo:Paragraph({ Title = "Yo, " .. LP.DisplayName, Desc = "Executor: " .. execName .. "\nAccount Age: " .. accountAge .. "\nUserID: " .. LP.UserId .. "\nFPS: " .. State.Stats.fps, Image = avatarImage, ImageSize = 80 })
    TrackT(task.spawn(function() while getgenv()._XKID_RUNNING do task.wait(1); pcall(function() afkStatusParagraph:SetDesc("Executor: " .. execName .. "\nAccount Age: " .. accountAge .. "\nUserID: " .. LP.UserId .. "\nFPS: " .. State.Stats.fps) end) end end))
    local infoParagraph = TabInfo:Paragraph({ Title = "💀 " .. LP.DisplayName, Desc = "Syncing..." })
    TrackT(task.spawn(function()
        while getgenv()._XKID_RUNNING do
            task.wait(1)
            pcall(function()
                local uptime = formatTime(os.difftime(os.time(), State.Stats.startTime))
                local afkStatus = AFKSystem.active and ("✅ " .. AFKSystem.mode) or "❌ Off"
                local triggerCount = (AFKSystem.mode == "Standard") and AFKSystem.origTriggers or AFKSystem.liteTriggers
                local triggerMod = triggerCount % 100
                local fill = math.floor(triggerMod / 5)
                local bar = string.rep("█", fill) .. string.rep("░", 20 - fill)
                infoParagraph:SetTitle("💀 " .. LP.DisplayName)
                infoParagraph:SetDesc(string.format("⏳ Anti-AFK [%s]\n%s %d%%\nPulses: %d | State: %s\n\n⏱ Session: %s\n📱 %s (%s) | 🚀 %s\n🎮 %s\n👥 %d/%d Players", AFKSystem.mode, bar, triggerMod, triggerCount, afkStatus, uptime, (onMobile and "Mobile" or "PC"), detectDeviceProfile(), execName, (State.Stats.mapName or "Loading..."), #Players:GetPlayers(), Players.MaxPlayers))
            end)
        end
    end))
    TabInfo:Section({ Title = "Community", Icon = "message-circle", Box = true }):Button({ Title = "Copy Invite", Desc = "discord.gg/bzumc2u96", Callback = function() pcall(function() setclipboard("https://discord.gg/bzumc2u96") end); notify("Community", "Invite Copied", 2, "copy") end })
end

-- TAB: MOVEMENT
do
    local TabChar = Window:Tab({ Title = "Movement", Icon = "fingerprint" })
    TabChar:Button({ Title = "Respawn / Refresh", Desc = "Reset avatar without losing spot", Callback = State.Fn.refreshCharacter })
    local secMov = TabChar:Section({ Title = "Locomotion", Icon = "activity", Box = true })
    secMov:Slider({ Title = "Walk Speed", Step = 1, Value = { Min = 16, Max = 500, Default = 16 }, Callback = function(v) State.Move.ws = v; if getHum() then getHum().WalkSpeed = v end end })
    secMov:Slider({ Title = "Jump Power", Step = 1, Value = { Min = 50, Max = 500, Default = 50 }, Callback = function(v) State.Move.jp = v; local h = getHum(); if h then h.UseJumpPower = true; h.JumpPower = v end end })
    secMov:Toggle({ Title = "Air Jump", Default = false, Callback = function(v) if v then State.Move.infJ = TrackC(UserInputService.JumpRequest:Connect(function() if getHum() then getHum():ChangeState(Enum.HumanoidStateType.Jumping) end end)) else if State.Move.infJ then State.Move.infJ:Disconnect(); State.Move.infJ = nil end end; notify("Air Jump", v and "Active" or "Off", 1.5, "arrow-big-up") end })
    local secAbi = TabChar:Section({ Title = "Mobility", Icon = "zap", Box = true })
    secAbi:Toggle({ Title = "Free Flight", Default = false, Callback = function(v) State.Fn.toggleFly(v) end })
    secAbi:Slider({ Title = "Flight Speed", Step = 1, Value = { Min = 10, Max = 300, Default = 60 }, Callback = function(v) State.Move.flyS = v end })
    secAbi:Toggle({ Title = "Phase / NoClip", Default = false, Callback = function(v) State.Fn.SetNoclip(v); notify("Phase", v and "Active" or "Off", 1.5, "ghost") end })

    local secEmote = TabChar:Section({ Title = "Emotes & Anim", Icon = "sparkles", Box = true })
    secEmote:Dropdown({ Title = "Play Emote", Values = { "/e dance", "/e dance2", "/e dance3", "/e wave", "/e point", "/e cheer", "/e laugh" }, Default = "/e dance", Callback = function(v) State.Fn.playEmote(v) end })
    secEmote:Slider({ Title = "Anim Speed", Step = 0.1, Value = { Min = 0.1, Max = 3.0, Default = 1.0 }, Callback = function(v) State.Move.animSpeed = v end })

    local secFreeze = TabChar:Section({ Title = "Pose Lock & Editor", Icon = "snowflake", Box = true })
    secFreeze:Toggle({ Title = "Freeze Avatar", Desc = "Lock character in place", Default = false, Callback = function(v) if v then State.Fn.enableFreeze() else State.Fn.disableFreeze() end end })
    secFreeze:Slider({ Title = "Head Pitch", Step = 5, Value = { Min = -60, Max = 60, Default = 0 }, Callback = function(v) State.Pose.headX = v; State.Fn.applyAvatarPose() end })
    secFreeze:Slider({ Title = "Head Yaw", Step = 5, Value = { Min = -70, Max = 70, Default = 0 }, Callback = function(v) State.Pose.headY = v; State.Fn.applyAvatarPose() end })
    secFreeze:Slider({ Title = "Left Arm Raise", Step = 5, Value = { Min = -160, Max = 160, Default = 0 }, Callback = function(v) State.Pose.lArmX = v; State.Fn.applyAvatarPose() end })
    secFreeze:Slider({ Title = "Right Arm Raise", Step = 5, Value = { Min = -160, Max = 160, Default = 0 }, Callback = function(v) State.Pose.rArmX = v; State.Fn.applyAvatarPose() end })
    secFreeze:Slider({ Title = "Left Leg Pose", Step = 5, Value = { Min = -90, Max = 90, Default = 0 }, Callback = function(v) State.Pose.lLegX = v; State.Fn.applyAvatarPose() end })
    secFreeze:Slider({ Title = "Right Leg Pose", Step = 5, Value = { Min = -90, Max = 90, Default = 0 }, Callback = function(v) State.Pose.rLegX = v; State.Fn.applyAvatarPose() end })
    secFreeze:Button({ Title = "Reset Pose", Callback = function() State.Fn.resetAvatarPose(); notify("Avatar Pose", "Reset", 1.5, "rotate-ccw") end })

    local secCamLock = TabChar:Section({ Title = "View Lock", Icon = "lock", Box = true })
    secCamLock:Toggle({ Title = "Shift Lock", Default = false, Callback = function(v) State.Fn.toggleShiftLock(v) end })
    local secFling = TabChar:Section({ Title = "Spin Fling", Icon = "rotate-cw", Box = true })
    secFling:Toggle({ Title = "Spin Fling", Default = false, Callback = function(v) if v then State.Fn.startHardFling() else State.Fn.stopHardFling() end end })
    secFling:Slider({ Title = "Fling Force", Step = 500, Value = { Min = 1000, Max = 50000, Default = 10000 }, Callback = function(v) State.HardFling.power = v end })

    local secAC = TabChar:Section({ Title = "Auto Clicker", Icon = "mouse-pointer-click", Box = true })
    secAC:Toggle({ Title = "Auto Clicker", Desc = "Multi-target screen & tool tapper", Default = false, Callback = function(v) State.Fn.toggleAutoClicker(v) end })
    secAC:Toggle({ Title = "Show Target Cursors", Default = true, Callback = function(v)
        State.AutoClick.showCursors = v
        if State.AutoClick.ui then State.AutoClick.ui.Enabled = v end
    end })
    secAC:Toggle({ Title = "Lock Cursor Positions", Default = false, Callback = function(v)
        State.AutoClick.lockCursors = v
        notify("Auto Clicker", v and "Cursors Locked" or "Cursors Unlocked", 1.5, "lock")
    end })
    secAC:Slider({ Title = "Target Count", Step = 1, Value = { Min = 1, Max = 5, Default = 1 }, Callback = function(v)
        State.AutoClick.count = v
        State.Fn.rebuildAutoClickCursors()
        notify("Auto Clicker", "Targets: " .. v, 1.2, "crosshair")
    end })
    secAC:Dropdown({ Title = "Click Engine", Values = { "Hybrid", "Screen Tap", "Tool Only" }, Default = "Hybrid", Callback = function(v) State.AutoClick.clickMode = v end })
    secAC:Dropdown({ Title = "Tap Order", Values = { "Sequential", "Simultaneous" }, Default = "Sequential", Callback = function(v) State.AutoClick.seqMode = v end })
    secAC:Slider({ Title = "Interval (sec)", Step = 0.05, Value = { Min = 0.05, Max = 5.0, Default = 0.15 }, Callback = function(v) State.AutoClick.interval = v end })
    secAC:Slider({ Title = "Hold Duration (sec)", Step = 0.05, Value = { Min = 0, Max = 3.0, Default = 0 }, Callback = function(v) State.AutoClick.holdTime = v end })

    local secMacro = TabChar:Section({ Title = "Macro Recorder", Icon = "circle-dot", Box = true })
    secMacro:Toggle({ Title = "Record Taps", Desc = "Record screen tap positions & timing", Default = false, Callback = function(v) State.Fn.toggleMacroRecord(v) end })
    secMacro:Toggle({ Title = "Play Macro", Default = false, Callback = function(v) State.Fn.toggleMacroPlay(v) end })
    secMacro:Toggle({ Title = "Loop Playback", Default = true, Callback = function(v) State.Macro.loop = v end })
    secMacro:Button({ Title = "Clear Macro", Callback = function() State.Macro.steps = {}; notify("Macro", "Cleared", 1.5, "trash-2") end })
end

-- TAB: TELEPORT
do
    local TabTP = Window:Tab({ Title = "Teleport", Icon = "map-pin-x-inside" })
    TabTP:Section({ Title = "Quick Warp", Icon = "map-pin", Box = true }):Toggle({ Title = "Tap Warp", Desc = "Equip TP Tool, tap to warp", Default = false, Callback = State.Fn.toggleSmartTP })
    local secTargetTP = TabTP:Section({ Title = "Player Warp", Icon = "crosshair", Box = true })
    local tpTarget = ""
    secTargetTP:Input({ Title = "Find Player", Placeholder = "Enter name...", Callback = function(v) tpTarget = v end })
    secTargetTP:Button({ Title = "Warp Now", Desc = "Teleport to selected player", Callback = function() pcall(function()
        if tpTarget == "" then notify("Player Warp", "Enter target name", 2, "circle-alert"); return end
        local t = nil
        for _, p in pairs(Players:GetPlayers()) do if p ~= LP and (string.find(string.lower(p.Name), string.lower(tpTarget)) or string.find(string.lower(p.DisplayName), string.lower(tpTarget))) then t = p; break end end
        if not t or not t.Parent or not t.Character then notify("Player Warp", "Target unavailable", 2, "circle-alert"); return end
        local thr = getCharRoot(t.Character); local mhr = getRoot(); if not thr or not mhr then return end
        mhr.CFrame = thr.CFrame * CFrame.new(0,0,3) + Vector3.new(0,2,0); notify("Warped", t.DisplayName, 2, "crosshair")
    end) end })
    local tpDropdown = secTargetTP:Dropdown({ Title = "Online Players", Values = getDisplayNames(), Callback = function(v) tpTarget = tostring(v) end })
    secTargetTP:Button({ Title = "Refresh Players", Callback = function() pcall(function() tpDropdown:Refresh(getDisplayNames()) end); notify("Player Warp", "List Updated", 1.5, "map-pin") end })
    local secCache = TabTP:Section({ Title = "Saved Spots", Icon = "save", Box = true })
    local SavedLocs = {}
    for i = 1,3 do local idx = i; local hc = secCache:HStack({ Columns = 2 })
        hc:Button({ Title = "💾 Save " .. idx, Callback = function() local r = getRoot(); if not r then return end; SavedLocs[idx] = r.CFrame; notify("Spot " .. idx, "Saved", 1.5, "save") end })
        hc:Button({ Title = "📍 Load " .. idx, Callback = function() if not SavedLocs[idx] then notify("Spot " .. idx, "Empty", 1.5, "save"); return end; local r = getRoot(); if not r then return end; r.CFrame = SavedLocs[idx]; notify("Spot " .. idx, "Loaded", 1.5, "map-pin") end })
    end
end

-- TAB: SPECTATE
do
    local TabSpec = Window:Tab({ Title = "Spectate", Icon = "cctv" })
    TabSpec:Section({ Title = "Camera Range", Icon = "zoom-in", Box = true }):Toggle({ Title = "Uncap Zoom", Default = false, Callback = function(v) pcall(function() LP.CameraMaxZoomDistance = v and 100000 or 400 end); notify("Zoom Range", v and "Uncapped" or "Default", 1.5, "zoom-in") end })
    local secSP = TabSpec:Section({ Title = "View Player", Icon = "eye", Box = true })
    local specDropdown = secSP:Dropdown({ Title = "Pick Target", Values = getDisplayNamesWithSelf(), Callback = function(v)
        local s = tostring(v)
        if s == "[Self]" then State.Spec.target = LP; State.Spec.isSelf = true; State.Spec.orbitYaw = 0; State.Spec.orbitPitch = 20; notify("Spectate", "Self", 1.5, "eye")
        else local p = findPlayerByDisplay(s); if p then State.Spec.target = p; State.Spec.isSelf = false; if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then local _, ry, _ = p.Character.HumanoidRootPart.CFrame:ToEulerAnglesYXZ(); State.Spec.orbitYaw = math.deg(ry); State.Spec.orbitPitch = 20 end; notify("Spectate", p.DisplayName, 1.5, "eye") end end
    end })
    secSP:Button({ Title = "Refresh Targets", Callback = function() pcall(function() specDropdown:Refresh(getDisplayNamesWithSelf()) end); notify("Spectate", "List Updated", 1.5, "eye") end })
    secSP:Toggle({ Title = "Spectate", Default = false, Callback = function(v)
        if State.SelfSpec.active then State.Fn.toggleSelfSpec(false) end
        if State.POV.active then State.Fn.togglePOV(false) end
        State.Spec.active = v
        if v then
            if not State.Spec.target or not State.Spec.target.Character then
                if State.Spec.isSelf and LP.Character then else State.Spec.active = false; notify("Spectate", "Select target first", 2, "circle-alert"); return end
            end
            State.Spec.origFov = Camera.FieldOfView; State.Fn.startSpecCapture(); State.Fn.startSpecLoop(); notify("Spectate", "Active", 2, "eye")
        else State.Fn.stopSpecLoop(); State.Fn.stopSpecCapture(); Camera.CameraType = Enum.CameraType.Custom; Camera.FieldOfView = State.Spec.origFov; notify("Spectate", "Off", 1.5, "eye") end
    end })
    secSP:Slider({ Title = "Cam Distance", Step = 1, Value = { Min = 3, Max = 30, Default = 8 }, Callback = function(v) State.Spec.dist = v end })
end

-- TAB: STUDIO
do
    local TabCamVis = Window:Tab({ Title = "Studio", Icon = "aperture" })

    local secPOV = TabCamVis:Section({ Title = "POV Camera", Icon = "eye", Box = true })
    secPOV:Toggle({ Title = "POV Mode", Desc = "First-person & over-shoulder view", Default = false, Callback = function(v) State.Fn.togglePOV(v) end })
    secPOV:Dropdown({ Title = "Camera Angle", Values = { "First Person", "Over Shoulder", "Eye Level" }, Default = "First Person", Callback = function(v)
        State.POV.mode = v
        if State.POV.active then State.Fn.setLocalHeadVisibility(State.POV.hideHead and v == "First Person") end
        notify("POV Mode", v, 1.5, "eye")
    end })
    secPOV:Toggle({ Title = "Hide Head & Acc (1st Person)", Default = true, Callback = function(v)
        State.POV.hideHead = v
        if State.POV.active then State.Fn.setLocalHeadVisibility(v and State.POV.mode == "First Person") end
    end })
    secPOV:Slider({ Title = "POV FOV", Step = 1, Value = { Min = 50, Max = 110, Default = 80 }, Callback = function(v) State.POV.fov = v end })
    secPOV:Slider({ Title = "Eye Height", Step = 0.05, Value = { Min = -1, Max = 2, Default = 0.15 }, Callback = function(v) State.POV.offsetY = v end })

    local secSelfSpec = TabCamVis:Section({ Title = "Cinematic Cam", Icon = "clapperboard", Box = true })
    secSelfSpec:Toggle({ Title = "Cinematic Cam", Default = false, Callback = function(v) State.Fn.toggleSelfSpec(v) end })
    secSelfSpec:Dropdown({ Title = "Shot Preset", Values = {
        "Orbit 360", "Slow Parallax", "Cinematic Drift", "Smooth Dolly", "Crane Shot",
        "Hero Low-Angle", "Talent Close-Up", "TikTok Reveal", "Epic Wide Pan", "FPV Drone",
        "Spiral Ascent", "Dutch Tilt Drift", "Anamorphic Sweep", "Steady Follow", "360 Showcase"
    }, Default = "Orbit 360", Callback = function(v)
        State.SelfSpec.mode = v; State.SelfSpec._revealInit = nil; State.SelfSpec._craneInit = nil
        notify("Shot Preset", v, 1.5, "clapperboard")
    end })
    secSelfSpec:Toggle({ Title = "Full-Body Frame", Desc = "Keep full avatar in shot", Default = false, Callback = function(v)
        State.SelfSpec.fullBodyLock = v
        notify("Full-Body Frame", v and "Active" or "Off", 1.5, "eye")
    end })
    secSelfSpec:Slider({ Title = "Motion Speed", Step = 0.1, Value = { Min = 0.1, Max = 4, Default = 1 }, Callback = function(v) State.SelfSpec.speed = v end })
    secSelfSpec:Slider({ Title = "Zoom Scale", Step = 0.1, Value = { Min = 0.5, Max = 3, Default = 1 }, Callback = function(v) State.SelfSpec.distanceMult = v end })
    secSelfSpec:Slider({ Title = "Vertical Offset", Step = 0.5, Value = { Min = -5, Max = 10, Default = 0 }, Callback = function(v) State.SelfSpec.heightOffset = v end })
    secSelfSpec:Slider({ Title = "Cam Smoothness", Step = 1, Value = { Min = 1, Max = 15, Default = 6 }, Callback = function(v) State.SelfSpec.damping = v end })

    local secFC = TabCamVis:Section({ Title = "Drone Cam", Icon = "video", Box = true })
    secFC:Toggle({ Title = "Free Cam", Desc = "Lock char & control drone cam", Default = false, Callback = State.Fn.toggleFreecam })
    secFC:Toggle({ Title = "Target Lock", Desc = "Lock lens to avatar center", Default = false, Callback = function(v) State.Fn.setFreecamTargetLock(v) end })
    secFC:Toggle({ Title = "Auto Framing", Desc = "Auto-adjust zoom for full body", Default = true, Callback = function(v) State.FC.fullBodyAutoFrame = v end })
    secFC:Dropdown({ Title = "UI Scale", Values = { "Auto", "Mi Pad 7", "ROG Phone 3" }, Default = "Auto", Callback = function(v)
        State.Cinema.deviceLayout = v
        State.Fn.applyDeviceButtonLayout()
        notify("UI Scale", detectDeviceProfile(), 1.5, "smartphone")
    end })
    secFC:Slider({ Title = "Drone Speed", Step = 0.5, Value = { Min = 1, Max = 20, Default = 3 }, Callback = function(v) State.FC.speed = v end })
    secFC:Slider({ Title = "Look Sens", Step = 0.05, Value = { Min = 0.1, Max = 1.0, Default = 0.25 }, Callback = function(v) State.FC.sens = v end })
    secFC:Toggle({ Title = "Clean Screen", Desc = "Hide all HUD & overlays", Default = false, Callback = function(v)
        if getgenv()._XKID_UI_LOADING then return end
        if v then
            State.Cinema.hideUI = true; State.Cinema.cachedGuis = {}
            for _, gui in pairs(LP.PlayerGui:GetChildren()) do if gui:IsA("ScreenGui") and gui.Enabled then table.insert(State.Cinema.cachedGuis, gui); gui.Enabled = false end end
            pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
            if State.FC.ui then State.FC.ui.Enabled = false end
            if State.AutoClick.ui then State.AutoClick.ui.Enabled = false end
        else
            State.Cinema.hideUI = false
            for _, gui in pairs(State.Cinema.cachedGuis) do if gui and gui.Parent then gui.Enabled = true end end
            State.Cinema.cachedGuis = {}
            pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end)
            if State.FC.active and State.FC.ui then State.FC.ui.Enabled = true end
            if State.AutoClick.showCursors and State.AutoClick.ui then State.AutoClick.ui.Enabled = true end
        end
        notify("Clean Screen", v and "Active" or "Off", 1.5, "clapperboard")
    end })

    local secPresets = TabCamVis:Section({ Title = "Color Grading", Icon = "palette", Box = true })
    secPresets:Dropdown({ Title = "Color Preset", Values = { "Default", "Mendung HD", "Cool Blue HD", "Soft Fade HD", "Adaptif Langit HD", "Edgy HD", "Full Bright HD", "Soft Pastel HD", "Cinematic Soft", "Ultra HD", "Realistic", "Night HD", "Senja", "Cinematic Film", "Golden Hour", "Moody Blue", "Vintage", "Cyberpunk", "Sunset", "Pastel", "Noir", "Shade Soft", "Shade HD", "Reshade Lite", "Reshade Ultra", "Reshade RTX" }, Default = "Default", Callback = State.Fn.applyFilter })

    local secFS = TabCamVis:Section({ Title = "Tone Adjust", Icon = "sliders", Box = true })
    local function updateFilterSetting(key, value)
        State.FilterSettings[key] = value
        if not State.suppressFilterSettings then State.Fn.applyFilterSettings() end
    end
    State.FilterSliders.saturation = secFS:Slider({ Title = "Saturation", Step = 0.5, Value = { Min = -10, Max = 10, Default = 0 }, Callback = function(v) updateFilterSetting("saturation", v) end })
    State.FilterSliders.contrast = secFS:Slider({ Title = "Contrast", Step = 0.5, Value = { Min = -10, Max = 10, Default = 0 }, Callback = function(v) updateFilterSetting("contrast", v) end })
    State.FilterSliders.brightness = secFS:Slider({ Title = "Brightness", Step = 0.5, Value = { Min = -10, Max = 10, Default = 0 }, Callback = function(v) updateFilterSetting("brightness", v) end })
    State.FilterSliders.exposure = secFS:Slider({ Title = "Exposure", Step = 0.5, Value = { Min = -10, Max = 10, Default = 0 }, Callback = function(v) updateFilterSetting("exposure", v) end })
    State.FilterSliders.shade = secFS:Slider({ Title = "Shadow Depth", Step = 0.5, Value = { Min = 0, Max = 10, Default = 0 }, Callback = function(v) updateFilterSetting("shade", v) end })
    State.FilterSliders.warmth = secFS:Slider({ Title = "Color Temp", Step = 0.5, Value = { Min = -10, Max = 10, Default = 0 }, Callback = function(v) updateFilterSetting("warmth", v) end })
    State.FilterSliders.vignette = secFS:Slider({ Title = "Vignette", Step = 0.5, Value = { Min = 0, Max = 10, Default = 0 }, Callback = function(v) updateFilterSetting("vignette", v) end })
    State.FilterSliders.bloomI = secFS:Slider({ Title = "Bloom Glow", Step = 0.5, Value = { Min = 0, Max = 10, Default = 0 }, Callback = function(v) updateFilterSetting("bloomI", v) end })
    State.FilterSliders.bloomS = secFS:Slider({ Title = "Bloom Radius", Step = 1, Value = { Min = 0, Max = 56, Default = 24 }, Callback = function(v) updateFilterSetting("bloomS", v) end })
    State.FilterSliders.lightB = secFS:Slider({ Title = "World Brightness", Step = 0.5, Value = { Min = 0, Max = 10, Default = originalLighting.Brightness }, Callback = function(v) updateFilterSetting("lightB", v) end })
    State.FilterSliders.clockTime = secFS:Slider({ Title = "Time of Day", Step = 0.5, Value = { Min = 0, Max = 24, Default = originalLighting.ClockTime }, Callback = function(v) updateFilterSetting("clockTime", v) end })
    secFS:Button({ Title = "Reset Grading", Callback = function()
        for k, v in pairs({ saturation = 0, contrast = 0, brightness = 0, exposure = 0, shade = 0, warmth = 0, vignette = 0, bloomI = 0, bloomS = 24, lightB = originalLighting.Brightness or 2, clockTime = originalLighting.ClockTime or 14 }) do State.FilterSettings[k] = v end
        State.suppressFilterSettings = true; State.Fn.syncSlidersFromSettings(); State.suppressFilterSettings = false
        State.Fn.applyFilterSettings(); notify("Tone Adjust", "Reset", 1.5, "rotate-ccw")
    end })
end

-- TAB: RADAR
do
    local TabESP = Window:Tab({ Title = "Radar", Icon = "scan-search" })
    local secDetect = TabESP:Section({ Title = "Entity Scanner", Icon = "radar", Box = true })
    secDetect:Toggle({ Title = "Player Radar", Default = false, Callback = function(v)
        State.ESP.active = v
        if not v and State.ESP.cache then for _, c in pairs(State.ESP.cache) do pcall(function() if c.texts then c.texts.Visible = false end; if c.tracer then c.tracer.Visible = false end; for _, l in ipairs(c.boxLines) do if l then l.Visible = false end end; if c.hl then c.hl.Enabled = false end end) end end
        notify("Player Radar", v and "Active" or "Off", 1.5, "scan-eye")
    end })
    secDetect:Toggle({ Title = "Body Highlight", Default = false, Callback = function(v) State.ESP.highlightMode = v; notify("Body Highlight", v and "Active" or "Off", 1.5, "scan-eye") end })
    secDetect:Slider({ Title = "Render Range", Step = 10, Value = { Min = 50, Max = 2000, Default = 300 }, Callback = function(v) State.ESP.maxDrawDistance = v end })
    local secESPCol = TabESP:Section({ Title = "Radar Palette", Icon = "palette", Box = true })
    secESPCol:Colorpicker({ Title = "Default Color", Default = State.ESP.tracerColor_N, Callback = function(color) State.ESP.tracerColor_N = color; State.ESP.boxColor_N = color end })
    secESPCol:Colorpicker({ Title = "Flagged Color", Default = State.ESP.tracerColor_S, Callback = function(color) State.ESP.tracerColor_S = color; State.ESP.boxColor_S = color end })
    secESPCol:Colorpicker({ Title = "Glitch Acc Color", Default = State.ESP.tracerColor_G, Callback = function(color) State.ESP.tracerColor_G = color; State.ESP.boxColor_G = color end })
end

-- TAB: CHAT LOG
do
    local TabLog = Window:Tab({ Title = "Chat Log", Icon = "square-terminal" })
    local secChat = TabLog:Section({ Title = "Live Chat Log", Icon = "message-square", Box = true })
    local chatLogPanel = nil
    secChat:Toggle({ Title = "Capture Chat", Default = false, Callback = function(v) State.Utility.chatLog = v; if not v and chatLogPanel then pcall(function() chatLogPanel:SetDesc("Capture paused") end) end; notify("Chat Log", v and "Active" or "Off", 1.5, "message-square") end })
    local chatTargetLabel = secChat:Paragraph({ Title = "Watchlist", Desc = "Empty" })
    local chatTargetDrop = secChat:Dropdown({ Title = "Select Players", Multi = true, AllowNone = true, Values = getDisplayNames(), Callback = function(selected)
        State.Utility.chatTargets = {}
        if selected and typeof(selected) == "table" then for _, name in ipairs(selected) do table.insert(State.Utility.chatTargets, tostring(name)) end end
        if #State.Utility.chatTargets > 0 then pcall(function() chatTargetLabel:SetDesc("Watching: " .. table.concat(State.Utility.chatTargets, ", ")) end) else pcall(function() chatTargetLabel:SetDesc("Empty") end) end
    end })
    secChat:Button({ Title = "Clear Watchlist", Callback = function() State.Utility.chatTargets = {}; pcall(function() chatTargetLabel:SetDesc("Empty") end); pcall(function() chatTargetDrop:Refresh(getDisplayNames()) end); notify("Watchlist", "Cleared", 1.5, "message-square") end })
    secChat:Button({ Title = "Refresh Players", Callback = function() pcall(function() chatTargetDrop:Refresh(getDisplayNames()) end); notify("Chat Log", "List Updated", 1.5, "message-square") end })
    chatLogPanel = secChat:Paragraph({ Title = "Feed", Desc = "No messages yet..." })
    secChat:Button({ Title = "Clear Feed", Callback = function() State.Utility.chatHistory = {}; pcall(function() chatLogPanel:SetDesc("No messages yet...") end); notify("Chat Feed", "Cleared", 1.5, "message-square") end })

    TrackT(task.spawn(function()
        local lastMsgCache = {}
        local function onChat(senderName, senderDisplay, message)
            if not State.Utility.chatLog then return end
            if #State.Utility.chatTargets == 0 then return end
            local key = senderName .. ":" .. tostring(message)
            if lastMsgCache[key] and (tick() - lastMsgCache[key]) < 0.5 then return end
            lastMsgCache[key] = tick()
            local count = 0
            for _ in pairs(lastMsgCache) do count = count + 1 end
            if count > 100 then
                for k, v in pairs(lastMsgCache) do if tick() - v > 60 then lastMsgCache[k] = nil end end
            end
            local csN = senderName:lower():match("^%s*(.-)%s*$")
            local csD = senderDisplay and senderDisplay:lower():match("^%s*(.-)%s*$") or ""
            for _, target in ipairs(State.Utility.chatTargets) do
                local ct = target:lower():match("^%s*(.-)%s*$")
                if csN == ct or csD == ct then
                    local entry = string.format("[%s] %s: %s", os.date("%H:%M:%S"), senderDisplay or senderName, message)
                    table.insert(State.Utility.chatHistory, entry)
                    if #State.Utility.chatHistory > 50 then table.remove(State.Utility.chatHistory, 1) end
                    notify(senderDisplay or senderName, message, 2, "message-square")
                    break
                end
            end
        end
        if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            pcall(function()
                TrackC(TextChatService.MessageReceived:Connect(function(msg)
                    if msg.TextSource then
                        local player = Players:GetPlayerByUserId(msg.TextSource.UserId)
                        if player then onChat(player.Name, player.DisplayName, msg.Text) end
                    end
                end))
            end)
        else
            local function connectLegacyChat(player)
                pcall(function() TrackC(player.Chatted:Connect(function(msg) onChat(player.Name, player.DisplayName, msg) end)) end)
            end
            for _, p in pairs(Players:GetPlayers()) do if p ~= LP then connectLegacyChat(p) end end
            TrackC(Players.PlayerAdded:Connect(function(p) if p ~= LP then connectLegacyChat(p) end end))
        end
    end))

    TrackT(task.spawn(function()
        while getgenv()._XKID_RUNNING do
            task.wait(0.5)
            if chatLogPanel and State.Utility.chatLog then
                pcall(function()
                    local t = table.concat(State.Utility.chatHistory, "\n")
                    if #t > 2000 then t = t:sub(-2000) end
                    if #t == 0 then t = "No messages yet..." end
                    chatLogPanel:SetDesc(t)
                end)
            end
        end
    end))
end

-- TAB: SHIELD
do
    local TabProt = Window:Tab({ Title = "Shield", Icon = "shield-half" })
    local secProt = TabProt:Section({ Title = "Anti-Kick & Protection", Icon = "shield-check", Box = true })
    local afkMainToggle, origToggle, liteToggle
    afkMainToggle = secProt:Toggle({ Title = "Anti-AFK", Default = true, Callback = function(v) State.Fn.toggleAntiAFK(v); task.wait(0.2); pcall(function() afkMainToggle:SetState(v) end); pcall(function() afkMainToggle:SetValue(v) end) end })
    TrackT(task.spawn(function() task.wait(1); pcall(function() afkMainToggle:SetState(true) end); pcall(function() afkMainToggle:SetValue(true) end) end))
    origToggle = secProt:Toggle({ Title = "Mode: Standard", Default = true, Callback = function(v) if v then State.Fn.setAFKMode("Standard"); pcall(function() liteToggle:SetState(false) end); pcall(function() liteToggle:SetValue(false) end) end; notify("Anti-AFK", v and "Standard" or "Active", 1.5, "shield") end })
    liteToggle = secProt:Toggle({ Title = "Mode: Active", Default = false, Callback = function(v) if v then State.Fn.setAFKMode("Active"); pcall(function() origToggle:SetState(false) end); pcall(function() origToggle:SetValue(false) end) end; notify("Anti-AFK", v and "Active" or "Standard", 1.5, "shield") end })
    TrackT(task.spawn(function() task.wait(1.2); pcall(function() origToggle:SetState(true) end); pcall(function() origToggle:SetValue(true) end); pcall(function() liteToggle:SetState(false) end); pcall(function() liteToggle:SetValue(false) end) end))

    secProt:Toggle({ Title = "Anti-Void (Fall Save)", Desc = "Teleport back if falling into void", Default = false, Callback = function(v) State.Security.antiVoid = v; notify("Anti-Void", v and "Active" or "Off", 1.5, "shield-alert") end })
    secProt:Toggle({ Title = "Anti-Fling Shield", Desc = "Block collision from other players", Default = false, Callback = function(v) State.Security.antiFling = v; notify("Anti-Fling", v and "Active" or "Off", 1.5, "shield") end })
    secProt:Button({ Title = "Unstuck", Desc = "Fix stuck position", Callback = function() local r, h = getRoot(), getHum(); if r then r.Anchored = false; r.CFrame = r.CFrame + Vector3.new(0,3,0) end; if h then h.Sit = false; h:ChangeState(Enum.HumanoidStateType.Jumping) end; notify("Unstuck", "Applied", 2, "wrench") end })

    local secAura = TabProt:Section({ Title = "Prompt Aura", Icon = "radio", Box = true })
    secAura:Toggle({ Title = "Auto Interact Aura", Desc = "Auto-trigger nearby ProximityPrompts", Default = false, Callback = function(v) State.Security.promptAura = v; notify("Prompt Aura", v and "Active" or "Off", 1.5, "radio") end })
    secAura:Slider({ Title = "Aura Radius", Step = 2, Value = { Min = 6, Max = 50, Default = 18 }, Callback = function(v) State.Security.promptRange = v end })

    local secSrv = TabProt:Section({ Title = "Session", Icon = "server", Box = true })
    secSrv:Button({ Title = "Rejoin Server", Desc = "Reconnect to current instance", Callback = function() pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end); notify("Session", "Rejoining...", 2, "server") end })
    secSrv:Button({ Title = "Server Hop", Desc = "Switch to another server", Callback = function()
        pcall(function()
            local req = getgenv()._XKID_REQUEST or httpRequest
            if not req then notify("Server Hop", "HTTP unsupported", 2, "circle-alert"); return end
            local ok, res = pcall(function() return req({ Url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100", Method = "GET" }) end)
            if not ok or not res then notify("Server Hop", "Request failed", 2, "circle-alert"); return end
            local body = nil
            if type(res) == "table" then if res.StatusCode and res.StatusCode ~= 200 then notify("Server Hop", "HTTP " .. tostring(res.StatusCode), 2, "circle-alert"); return end; body = res.Body
            elseif type(res) == "string" then body = res end
            if not body or body == "" then notify("Server Hop", "Empty response", 2, "circle-alert"); return end
            local decodeOk, data = pcall(HttpService.JSONDecode, HttpService, body)
            if not decodeOk or not data or not data.data then notify("Server Hop", "Decode failed", 2, "circle-alert"); return end
            local candidates = {}
            for _, v in ipairs(data.data) do if v.playing and v.playing < v.maxPlayers and v.id ~= game.JobId then table.insert(candidates, v) end end
            if #candidates == 0 then notify("Server Hop", "No open servers", 2, "circle-alert"); return end
            local picked = candidates[math.random(1, #candidates)]
            TeleportService:TeleportToPlaceInstance(game.PlaceId, picked.id, LP)
            notify("Session", "Hopping...", 2, "shuffle")
        end)
    end })
end

-- TAB: SYSTEM
do
    local TabSet = Window:Tab({ Title = "System", Icon = "panels-top-left" })
    local secPerf = TabSet:Section({ Title = "Performance", Icon = "zap", Box = true })
    secPerf:Button({ Title = "FPS Boost (Potato Mode)", Desc = "Strip shadows, decals & particles for 60-120 FPS", Callback = State.Fn.applyFPSBoost })

    TabSet:Section({ Title = "Appearance", Icon = "palette", Box = true }):Dropdown({ Title = "Hub Theme", Values = { "Dark", "Light", "Rose", "Sky", "Emerald", "Violet", "Red", "Amber", "Indigo", "Midnight", "Crimson" }, Default = "Crimson", Callback = function(v) WindUI:SetTheme(v) end })
    local secFile = TabSet:Section({ Title = "Profiles", Icon = "folder", Box = true })
    local cfgName = "XKID_Profile_V22"; local currentConfig = "Empty"
    secFile:Input({ Title = "Profile Name", Value = "XKID_Profile_V22", Callback = function(v) cfgName = v end })
    local function saveConfig() if executor.has_writefile then pcall(function() if not isfolder("XKID_HUB") then makefolder("XKID_HUB") end; local d = { Move = { ws = State.Move.ws, jp = State.Move.jp, flyS = State.Move.flyS, animSpeed = State.Move.animSpeed }, ESP = { maxDrawDistance = State.ESP.maxDrawDistance, highlightMode = State.ESP.highlightMode }, Security = { shiftLock = State.Security.shiftLock, antiVoid = State.Security.antiVoid, antiFling = State.Security.antiFling, promptAura = State.Security.promptAura, promptRange = State.Security.promptRange }, HardFling = { power = State.HardFling.power }, Cinema = { deviceLayout = State.Cinema.deviceLayout, mode = State.SelfSpec.mode, speed = State.SelfSpec.speed, distanceMult = State.SelfSpec.distanceMult, heightOffset = State.SelfSpec.heightOffset, damping = State.SelfSpec.damping, fullBodyLock = State.SelfSpec.fullBodyLock }, Freecam = { speed = State.FC.speed, sens = State.FC.sens, fullBodyAutoFrame = State.FC.fullBodyAutoFrame }, POV = { mode = State.POV.mode, fov = State.POV.fov, offsetY = State.POV.offsetY, hideHead = State.POV.hideHead }, AutoClick = { count = State.AutoClick.count, interval = State.AutoClick.interval, holdTime = State.AutoClick.holdTime, clickMode = State.AutoClick.clickMode, seqMode = State.AutoClick.seqMode }, FilterSettings = State.FilterSettings }; writefile("XKID_HUB/" .. cfgName .. ".json", HttpService:JSONEncode(d)); notify("Profile", "Saved • " .. cfgName, 2, "save") end) else notify("Profile", "Writefile unsupported", 2, "circle-alert") end end
    local function loadConfig(selected) if selected == "Empty" then return end; pcall(function() if executor.has_readfile and isfile and isfile("XKID_HUB/" .. selected .. ".json") then local d = HttpService:JSONDecode(readfile("XKID_HUB/" .. selected .. ".json")); if d then if d.Move then State.Move.ws = d.Move.ws or 16; State.Move.jp = d.Move.jp or 50; State.Move.flyS = d.Move.flyS or 60; State.Move.animSpeed = d.Move.animSpeed or 1; local h = getHum(); if h then h.WalkSpeed = State.Move.ws; h.UseJumpPower = true; h.JumpPower = State.Move.jp end end; if d.ESP then State.ESP.maxDrawDistance = d.ESP.maxDrawDistance or 300; State.ESP.highlightMode = d.ESP.highlightMode or false end; if d.Security then State.Security.antiVoid = d.Security.antiVoid or false; State.Security.antiFling = d.Security.antiFling or false; State.Security.promptAura = d.Security.promptAura or false; State.Security.promptRange = d.Security.promptRange or 18 end; if d.HardFling then State.HardFling.power = d.HardFling.power or 10000 end; if d.Cinema then State.Cinema.deviceLayout = d.Cinema.deviceLayout or "Auto"; State.SelfSpec.mode = d.Cinema.mode or "Orbit 360"; State.SelfSpec.speed = d.Cinema.speed or 1; State.SelfSpec.distanceMult = d.Cinema.distanceMult or 1; State.SelfSpec.heightOffset = d.Cinema.heightOffset or 0; State.SelfSpec.damping = d.Cinema.damping or 6; State.SelfSpec.fullBodyLock = d.Cinema.fullBodyLock or false; State.Fn.applyDeviceButtonLayout() end; if d.Freecam then State.FC.speed = d.Freecam.speed or 3; State.FC.sens = d.Freecam.sens or 0.25; State.FC.fullBodyAutoFrame = (d.Freecam.fullBodyAutoFrame ~= false) end; if d.POV then State.POV.mode = d.POV.mode or "First Person"; State.POV.fov = d.POV.fov or 80; State.POV.offsetY = d.POV.offsetY or 0.15; State.POV.hideHead = (d.POV.hideHead ~= false) end; if d.AutoClick then State.AutoClick.count = d.AutoClick.count or 1; State.AutoClick.interval = d.AutoClick.interval or 0.15; State.AutoClick.holdTime = d.AutoClick.holdTime or 0; State.AutoClick.clickMode = d.AutoClick.clickMode or "Hybrid"; State.AutoClick.seqMode = d.AutoClick.seqMode or "Sequential"; State.Fn.rebuildAutoClickCursors() end; if d.FilterSettings then for k, v in pairs(d.FilterSettings) do State.FilterSettings[k] = v end; State.Fn.syncSlidersFromSettings(); State.Fn.applyFilterSettings() end; notify("Profile", "Loaded • " .. selected, 2, "folder-open") end end end) end
    secFile:Button({ Title = "Save Profile", Callback = saveConfig })
    local configDrop = secFile:Dropdown({ Title = "Load Profile", Values = getConfigList(), Callback = function(selected) currentConfig = selected; loadConfig(selected) end })
    secFile:Button({ Title = "Delete Profile", Callback = function() if currentConfig ~= "Empty" and currentConfig ~= "" and executor.has_listfiles then pcall(function() if isfile and delfile and isfile("XKID_HUB/" .. currentConfig .. ".json") then delfile("XKID_HUB/" .. currentConfig .. ".json"); pcall(function() configDrop:Refresh(getConfigList()) end); currentConfig = "Empty"; notify("Profile", "Deleted", 2, "trash-2") end end) end end })
    secFile:Button({ Title = "Refresh Profiles", Callback = function() pcall(function() configDrop:Refresh(getConfigList()) end); notify("Profiles", "List Updated", 1.5, "folder-open") end })
end

-- ================================ INIT ================================
getgenv()._XKID_UI_LOADING = false
notify("XKID_HUB v2.2", "Ready • " .. detectDeviceProfile(), 3, "rocket")

end)

if not ERROR_NOTIFY_OK and ERROR_MSG then
    warn("[XKID v2.2 Error] " .. tostring(ERROR_MSG))
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "XKID v2.2 Error",
            Text = tostring(ERROR_MSG):sub(1, 300),
            Duration = 15
        })
    end)
end
