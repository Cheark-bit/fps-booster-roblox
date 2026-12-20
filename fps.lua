local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

-- ========= Utilidades =========
local function isCharacter(inst)
    local model = inst:FindFirstAncestorOfClass("Model")
    return model and model:FindFirstChildOfClass("Humanoid") ~= nil
end

local function safe(f, ...) pcall(f, ...) end

-- ========= MODO LEVE =========
local function lightMode()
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
        end)
    end
end

-- ========= MODO MEGA PATATA =========
local function potatoOne(v)
    if isCharacter(v) then return end
    if v:IsA("BasePart") then
        v.Material = Enum.Material.SmoothPlastic
        v.Reflectance = 0
        v.CastShadow = false
        if v:IsA("MeshPart") then
            v.RenderFidelity = Enum.RenderFidelity.Performance
        end
    elseif v:IsA("Decal") or v:IsA("Texture") then
        v.Transparency = 1
    elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam")
        or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") then
        v.Enabled = false
    end
end

local function potatoMode()
    lightMode()
    safe(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)
    safe(function()
        Lighting.FogEnd = 9e9
        for _, v in ipairs(Lighting:GetDescendants()) do
            if v:IsA("Atmosphere") then v.Density = 0 end
            if v:IsA("PostEffect") then v.Enabled = false end
        end
    end)
    local t = Workspace:FindFirstChildOfClass("Terrain")
    if t then safe(function() t.Decoration = false end) end

    task.spawn(function()
        local n = 0
        for _, v in ipairs(Workspace:GetDescendants()) do
            safe(potatoOne, v)
            n += 1
            if n % 300 == 0 then task.wait() end
        end
    end)

    Workspace.DescendantAdded:Connect(function(v)
        safe(potatoOne, v)
    end)
end

-- ========= MENÚ =========
local parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "FPSBoosterMenu"
gui.ResetOnSpawn = false
gui.Parent = parent

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 190)
frame.Position = UDim2.new(0.5, -130, 0.5, -95)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "FPS Booster"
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
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function()
        callback()
        gui:Destroy()
    end)
end

makeButton("Leve (sin bajar calidad)", 45, Color3.fromRGB(46, 160, 90), lightMode)
makeButton("Mega patata", 97, Color3.fromRGB(200, 80, 50), potatoMode)

local close = Instance.new("TextButton")
close.Size = UDim2.new(1, -30, 0, 30)
close.Position = UDim2.new(0, 15, 0, 150)
close.BackgroundTransparency = 1
close.Text = "Cancelar"
close.TextColor3 = Color3.fromRGB(170, 170, 170)
close.Font = Enum.Font.Gotham
close.TextSize = 14
close.Parent = frame
close.MouseButton1Click:Connect(function() gui:Destroy() end)
