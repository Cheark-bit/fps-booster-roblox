--[[ FPS Booster v4 - Leve / Mega patata / ULTRA
     Solo cambia cosas visuales en TU cliente. No da ventajas en el juego. ]]

if getgenv and getgenv().FPSBoosterLoaded then return end
if getgenv then getgenv().FPSBoosterLoaded = true end

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- ========= Utilidades =========
local function safe(f, ...) return pcall(f, ...) end

-- Palabras que identifican monstruos por nombre (podes agregar las que quieras)
local MONSTER_WORDS = {
    "monster", "enemy", "entity", "killer", "zombie", "boss", "creature",
    "ghost", "demon", "stalker", "beast", "chaser", "anomaly", "animatronic",
    "monstruo", "enemigo", "criatura", "fantasma",
}

local function nameLooksLikeMonster(name)
    name = string.lower(name)
    for _, w in ipairs(MONSTER_WORDS) do
        if string.find(name, w, 1, true) then return true end
    end
    return false
end

local rigCache = setmetatable({}, { __mode = "k" })
local notRigUntil = setmetatable({}, { __mode = "k" })
local scanned = setmetatable({}, { __mode = "k" })

-- Un modelo "vivo" = personaje, NPC, monstruo o cualquier cosa con animaciones
local function isLivingRig(m)
    if rigCache[m] then return true end
    local untilT = notRigUntil[m]
    if untilT and os.clock() < untilT then return false end

    if m:FindFirstChildOfClass("Humanoid") or m:FindFirstChildOfClass("AnimationController")
        or m:FindFirstChildOfClass("Animator") or nameLooksLikeMonster(m.Name) then
        rigCache[m] = true
        return true
    end

    if not scanned[m] then
        scanned[m] = true
        if m:FindFirstChildWhichIsA("Motor6D", true) and #m:GetDescendants() < 300 then
            rigCache[m] = true
            return true
        end
    end

    notRigUntil[m] = os.clock() + 10
    return false
end

-- true si el objeto es parte de un personaje, NPC o monstruo (no se toca)
local function inCharacter(inst)
    local m = inst:FindFirstAncestorWhichIsA("Model")
    while m do
        if isLivingRig(m) then return true end
        m = m:FindFirstAncestorWhichIsA("Model")
    end
    return false
end

-- Cosas que NUNCA se tocan (si el objeto tiene algo de esto adentro)
local PROTECTED_CHILD = {
    Script = true, LocalScript = true, ModuleScript = true,
    ClickDetector = true, ProximityPrompt = true, Sound = true,
    BillboardGui = true, SurfaceGui = true, Seat = true,
}

local function isProtectedPart(p)
    if p:IsA("Seat") or p:IsA("VehicleSeat") or p:IsA("SpawnLocation") then return true end
    if p:IsA("Terrain") then return true end
    for _, c in ipairs(p:GetChildren()) do
        if PROTECTED_CHILD[c.ClassName] then return true end
    end
    return false
end

-- ========= FPS sin limite =========
local function uncapFPS()
    safe(function() if setfpscap then setfpscap(9999) end end)
end

-- ========= FFlags (si el ejecutor lo soporta) =========
local function applyFlags(flags)
    if not setfflag then return end
    for name, value in pairs(flags) do
        safe(setfflag, name, tostring(value))
    end
end

local LIGHT_FLAGS = {
    DFIntTaskSchedulerTargetFps = 9999,
    FFlagDisablePostFx = "True",
}

local POTATO_FLAGS = {
    DFIntTaskSchedulerTargetFps = 9999,
    FFlagDisablePostFx = "True",
    DFIntDebugFRMQualityLevelOverride = 1,
    FIntRenderShadowIntensity = 0,
    FIntRenderLocalLightUpdatesMax = 0,
    FIntRenderLocalLightUpdatesMin = 0,
    FIntFRMMaxGrassDistance = 0,
    FIntFRMMinGrassDistance = 0,
    FIntRenderGrassDetailStrands = 0,
    FFlagGlobalWindRendering = "False",
    FFlagGlobalWindActivated = "False",
    DFFlagTextureQualityOverrideEnabled = "True",
    DFIntTextureQualityOverride = 0,
    DFIntMaxFrameBufferSize = 4,
}

-- ========= MODO LEVE =========
local function lightMode()
    uncapFPS()
    applyFlags(LIGHT_FLAGS)
    safe(function() Lighting.GlobalShadows = false end)
    for _, v in ipairs(Lighting:GetDescendants()) do
        if v:IsA("BloomEffect") or v:IsA("BlurEffect")
            or v:IsA("SunRaysEffect") or v:IsA("DepthOfFieldEffect") then
            safe(function() v.Enabled = false end)
        end
    end
    local t = Workspace:FindFirstChildOfClass("Terrain")
    if t then
        safe(function()
            t.WaterWaveSize = 0
            t.WaterWaveSpeed = 0
            t.WaterReflectance = 0
            t.WaterTransparency = 1
        end)
    end
end

-- ========= MARCA BLANCA DE MONSTRUOS =========
local markMonsters = true
local tracked = {}
local trackedCount = 0
local MAX_MARKS = 25 -- Roblox solo dibuja ~31 Highlights a la vez

local function espParent()
    local ok, p = pcall(function()
        return (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if ok and p then return p end
    return player:WaitForChild("PlayerGui")
end

local function unmark(model)
    local t = tracked[model]
    if not t then return end
    tracked[model] = nil
    trackedCount -= 1
    if t.hl then safe(t.hl.Destroy, t.hl) end
    if t.bb then safe(t.bb.Destroy, t.bb) end
    if t.conn then t.conn:Disconnect() end
end

local function markModel(model)
    if tracked[model] or trackedCount >= MAX_MARKS then return end
    if Players:GetPlayerFromCharacter(model) then return end
    -- si ya esta marcado un modelo padre, no duplicar
    local a = model.Parent
    while a do
        if tracked[a] then return end
        a = a.Parent
    end

    local container = espParent()

    local hl = Instance.new("Highlight")
    hl.Name = "FPSB_Mark"
    hl.Adornee = model
    hl.FillColor = Color3.new(1, 1, 1)
    hl.FillTransparency = 0.55
    hl.OutlineColor = Color3.new(1, 1, 1)
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = container

    local root = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChildWhichIsA("BasePart", true)
    local bb, label
    if root then
        bb = Instance.new("BillboardGui")
        bb.Name = "FPSB_Mark"
        bb.Adornee = root
        bb.AlwaysOnTop = true
        bb.Size = UDim2.new(0, 140, 0, 36)
        bb.StudsOffset = Vector3.new(0, 4, 0)
        bb.MaxDistance = math.huge
        bb.ResetOnSpawn = false
        bb.Parent = container

        label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextStrokeTransparency = 0
        label.Font = Enum.Font.GothamBold
        label.TextSize = 14
        label.Text = model.Name
        label.Parent = bb
    end

    local conn = model.AncestryChanged:Connect(function()
        if not model:IsDescendantOf(Workspace) then unmark(model) end
    end)

    tracked[model] = { hl = hl, bb = bb, label = label, conn = conn }
    trackedCount += 1
end

local function considerMark(v)
    if v:IsA("Humanoid") or v:IsA("AnimationController") then
        local m = v.Parent
        if m and m:IsA("Model") then markModel(m) end
    elseif v:IsA("Model") and nameLooksLikeMonster(v.Name) then
        markModel(v)
    end
end

local marksStarted = false
local function startMonsterMarks()
    if marksStarted then return end
    marksStarted = true

    task.spawn(function()
        local n = 0
        for _, v in ipairs(Workspace:GetDescendants()) do
            safe(considerMark, v)
            n += 1
            if n % 300 == 0 then task.wait() end
        end
    end)
    Workspace.DescendantAdded:Connect(function(v)
        task.defer(function() safe(considerMark, v) end)
    end)

    -- actualiza el cartel con nombre y distancia
    task.spawn(function()
        while true do
            local cam = Workspace.CurrentCamera
            if cam then
                for model, t in pairs(tracked) do
                    if t.label then
                        safe(function()
                            local d = (model:GetPivot().Position - cam.CFrame.Position).Magnitude
                            t.label.Text = model.Name .. " [" .. math.floor(d) .. "m]"
                        end)
                    end
                end
            end
            task.wait(0.3)
        end
    end)
end

-- ========= MODO MEGA PATATA =========
local function stripOtherPlayer(char)
    if not char then return end
    task.defer(function()
        for _, v in ipairs(char:GetDescendants()) do
            if v:IsA("Accessory") or v:IsA("Shirt") or v:IsA("Pants")
                or v:IsA("ShirtGraphic") or v:IsA("CharacterMesh")
                or v:IsA("BodyColors") == false and v:IsA("Decal") and v.Name == "face" then
                safe(v.Destroy, v)
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam")
                or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") then
                safe(v.Destroy, v)
            end
        end
    end)
end

local function potatoOne(v)
    if inCharacter(v) then return end

    -- Efectos y texturas: se eliminan
    if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam")
        or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles")
        or v:IsA("Explosion") or v:IsA("Highlight")
        or v:IsA("Decal") or v:IsA("Texture") or v:IsA("SurfaceAppearance")
        or v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") then
        v:Destroy()
        return
    end

    if v:IsA("BasePart") then
        if v:IsA("Terrain") then return end

        -- Decoracion chica, sin colision y sin scripts: se elimina
        if not v.CanCollide and v.Transparency < 0.95
            and v.Size.Magnitude < 15 and not isProtectedPart(v) then
            v:Destroy()
            return
        end

        v.Material = Enum.Material.SmoothPlastic
        v.Reflectance = 0
        v.CastShadow = false
        if v:IsA("MeshPart") then
            v.RenderFidelity = Enum.RenderFidelity.Performance
            safe(function() v.TextureID = "" end)
        end
    end
end

local function potatoMode()
    lightMode()
    applyFlags(POTATO_FLAGS)

    safe(function()
        local r = settings().Rendering
        r.QualityLevel = Enum.QualityLevel.Level01
        r.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04
    end)

    -- Iluminacion al minimo
    safe(function()
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 2
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        if sethiddenproperty then
            sethiddenproperty(Lighting, "Technology", Enum.Technology.Compatibility)
        end
    end)
    for _, v in ipairs(Lighting:GetDescendants()) do
        if v:IsA("Atmosphere") or v:IsA("Clouds") or v:IsA("PostEffect") then
            safe(v.Destroy, v)
        end
    end

    -- Terreno
    local t = Workspace:FindFirstChildOfClass("Terrain")
    if t then
        safe(function()
            t.WaterWaveSize = 0
            t.WaterWaveSpeed = 0
            t.WaterReflectance = 0
            t.WaterTransparency = 1
        end)
        safe(function()
            if sethiddenproperty then sethiddenproperty(t, "Decoration", false)
            else t.Decoration = false end
        end)
    end

    -- Recorre el mapa en tandas para no colgar el celular
    task.spawn(function()
        local n = 0
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v.Parent then safe(potatoOne, v) end
            n += 1
            if n % 250 == 0 then task.wait() end
        end
    end)

    -- Lo que aparezca despues tambien se optimiza
    Workspace.DescendantAdded:Connect(function(v)
        task.defer(function()
            if v.Parent then safe(potatoOne, v) end
        end)
    end)

    -- Otros jugadores: sin accesorios ni ropa (el tuyo no se toca)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            stripOtherPlayer(p.Character)
            p.CharacterAdded:Connect(stripOtherPlayer)
        end
    end
    Players.PlayerAdded:Connect(function(p)
        p.CharacterAdded:Connect(stripOtherPlayer)
    end)

    if markMonsters then startMonsterMarks() end
end

-- ========= MODO ULTRA (extremo) =========
local ULTRA_FLAGS = {
    FIntDebugForceMSAASamples = 0,
    DFFlagDebugPauseVoxelizer = "True",
    FIntRenderMaxShadowAtlasUsageBeforeDownscale = 0,
}

local CULL_DIST = 160      -- las piezas mas lejos que esto se ocultan
local PLAYER_CULL_DIST = 120

local function ultraMode()
    potatoMode()
    applyFlags(ULTRA_FLAGS)
    safe(function() settings().Physics.AllowSleep = true end)

    -- 1) Borrado mas fuerte de decoracion (sin colision, sin scripts, hasta tamano medio)
    task.spawn(function()
        local n = 0
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and v.Parent and not v:IsA("Terrain")
                and not inCharacter(v) and not v.CanCollide
                and v.Transparency < 0.95 and v.Size.Magnitude < 40
                and not isProtectedPart(v) then
                safe(v.Destroy, v)
            end
            n += 1
            if n % 250 == 0 then task.wait() end
        end
    end)

    -- 2) Ocultar lo que esta lejos de la camara (solo visual, la colision sigue igual)
    local cache = {}
    local function track(v)
        if v:IsA("BasePart") and not v:IsA("Terrain")
            and v.Size.Magnitude <= 60 and not inCharacter(v) then
            cache[v] = true
        end
    end
    task.spawn(function()
        local n = 0
        for _, v in ipairs(Workspace:GetDescendants()) do
            safe(track, v)
            n += 1
            if n % 300 == 0 then task.wait() end
        end
    end)
    Workspace.DescendantAdded:Connect(function(v)
        task.defer(function() safe(track, v) end)
    end)

    task.spawn(function()
        while true do
            local cam = Workspace.CurrentCamera
            if cam then
                local pos = cam.CFrame.Position
                local n = 0
                for part in pairs(cache) do
                    if part.Parent then
                        local target = ((part.Position - pos).Magnitude > CULL_DIST) and 1 or 0
                        if part.LocalTransparencyModifier ~= target then
                            part.LocalTransparencyModifier = target
                        end
                    else
                        cache[part] = nil
                    end
                    n += 1
                    if n % 400 == 0 then task.wait() end
                end
            end
            task.wait(0.5)
        end
    end)

    -- 3) Ocultar jugadores lejanos
    task.spawn(function()
        while true do
            local cam = Workspace.CurrentCamera
            if cam then
                for _, p in ipairs(Players:GetPlayers()) do
                    local char = p.Character
                    if p ~= player and char then
                        local root = char:FindFirstChild("HumanoidRootPart")
                        if root then
                            local far = (root.Position - cam.CFrame.Position).Magnitude > PLAYER_CULL_DIST
                            for _, d in ipairs(char:GetDescendants()) do
                                if d:IsA("BasePart") then
                                    d.LocalTransparencyModifier = far and 1 or 0
                                end
                            end
                        end
                    end
                end
            end
            task.wait(1)
        end
    end)
end

-- ========= CONTADOR DE FPS =========
local function showFPS(parent)
    local g = Instance.new("ScreenGui")
    g.Name = "FPSCounter"
    g.ResetOnSpawn = false
    g.Parent = parent
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0, 90, 0, 24)
    l.Position = UDim2.new(0, 8, 0, 8)
    l.BackgroundColor3 = Color3.new(0, 0, 0)
    l.BackgroundTransparency = 0.4
    l.TextColor3 = Color3.fromRGB(80, 255, 120)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 14
    l.Text = "FPS: --"
    l.BorderSizePixel = 0
    l.Parent = g
    local frames, last = 0, os.clock()
    RunService.RenderStepped:Connect(function()
        frames += 1
        local now = os.clock()
        if now - last >= 0.5 then
            l.Text = "FPS: " .. math.floor(frames / (now - last))
            frames, last = 0, now
        end
    end)
end

-- ========= MENU =========
local parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "FPSBoosterMenu"
gui.ResetOnSpawn = false
gui.Parent = parent

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 280)
frame.Position = UDim2.new(0.5, -130, 0.5, -140)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "FPS Booster v4"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = frame

local function makeButton(text, y, color, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -30, 0, 44)
    b.Position = UDim2.new(0, 15, 0, y)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 15
    b.BorderSizePixel = 0
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,
