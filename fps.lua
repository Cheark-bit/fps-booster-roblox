--[[ FPS Booster v3 - Leve / Mega patata / ULTRA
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

local function inCharacter(inst)
    local m = inst:FindFirstAncestorWhichIsA("Model")
    while m do
        if m:FindFirstChildOfClass("Humanoid") then return true end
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
        or v:IsA("Decal") or
