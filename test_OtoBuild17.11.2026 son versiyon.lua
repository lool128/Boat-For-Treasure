--[[
================================================================================
  SPRB // OTO BUILD
--------------------------------------------------------------------------------
  Arayüz, şekil oluşturucu ve tool mekanizması : SoPeRa2
  Oto build + INF blok                        : Lexushub (değiştirilmeden)

  Tek değişiklik: tool eline alma. Lexushub aleti ele almadan Backpack'teki
  RF'yi kullanıyordu; artık SoPeRa2'nin yöntemi kullanılıyor (equipAllTools).
  Pahalı olduğu için tembel çağrılır: alet zaten elimizdeyse bedava geçer.

  Sekmeler : BUILD / SHAPE / SETTINGS
  Dosyalar : executor'ın ana workspace klasöründen okunur
  SHAPE    : şekli dosyaya kaydetmez, doğrudan kurar

  Bu dosya hiçbir ağ isteği yapmaz.
================================================================================
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local R = { highlights = {}, hlContainer = nil }
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local bit = bit32

local LocalPlayer = Players.LocalPlayer or Players:WaitForChild("LocalPlayer", 30)
local function safeWaitChild(parent, childName, timeout)
    local started = tick()
    timeout = timeout or 30
    while parent and (tick() - started) < timeout do
        local ok, child = pcall(function()
            return parent:FindFirstChild(childName)
        end)
        if ok and child then return child end
        task.wait(0.05)
    end
    local ok, child = pcall(function()
        return parent and parent:FindFirstChild(childName)
    end)
    if ok then return child end
    return nil
end
local Character = LocalPlayer.Character
while not Character do
    Character = LocalPlayer.Character
    task.wait(0.05)
end
local function getHumanoid(model)
    if not model then return nil end
    local h = model:FindFirstChildOfClass("Humanoid") or model:FindFirstChild("Humanoid")
    if h then return h end
    return safeWaitChild(model, "Humanoid", 10)
end
local Humanoid = getHumanoid(Character)
local BlocksFolder = safeWaitChild(Workspace, "Blocks", 30) or safeWaitChild(Workspace, "Block", 30)
local BlockData = safeWaitChild(LocalPlayer, "Data", 30)
local BuildingParts = safeWaitChild(ReplicatedStorage, "BuildingParts", 30)

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local FOLDER_PATH = "SOPERA_WORKSPACE"
local FOLDER_PREFIX = FOLDER_PATH .. "/"
local SETTINGS_PATH = "SoPeRa2_Settings.json"
local CUSTOM_SCRIPTS_PATH = "SoPeRa2_CustomScripts.json"
local BUILD_SEARCH_PATHS = {
    FOLDER_PREFIX,
    "BABFT/",
    "BABFT/Build/",
    "Build/",
}

local PreviewFolder = Workspace:FindFirstChild("SPRB_Preview") or Instance.new("Folder")
PreviewFolder.Name = "SPRB_Preview"
PreviewFolder.Parent = Workspace

local Settings = {
    previewTransparency = 0.5,
    guiTransparency = 0.15,
    autoPreview = true,
    showBlockCounts = true,
    uiScale = isMobile and 0.72 or 1.0,
    mobileMode = isMobile,
    buildScale = 1.0,
    buildOffsetX = 0,
    buildOffsetY = 3,
    buildOffsetZ = 0,
    infBlockEnabled = false,
    infBlockSlot1 = 2,
    infBlockSlot2 = 3,
    skyHeight = 3000,
    skyMigrated5000 = false,
    speedV2 = false,
    buildEngine = "sopera",
    toolMode = "lexus",
    optGrid = true,
    optYield = true,
    optCount = true,
    optFastPiston = true,
    pistonPlace = "inplace",
    pistonWait = 3,
    pistonBulk = false,
    pistonBatch = 10,
    pistonBatchGap = 0.5,
    pistonCool = 8,
    pistonFast = 0,
    pistonFastGap = 0.3,
    pistonDirect = false,
    optPistonWeld = true,
    optPlaceLimit = true,
    optVerify = false,
    optHideBuild = false,
    zoneMode = "push",
    showRate = 3000,
    chunkSize = 2000,
    settleMax = 150,
    placeLimit = 40,
    pistonFastMax = 20,
    pistonNoWait = false,
    primaryColor = Color3.fromRGB(90, 60, 200),
    secondaryColor = Color3.fromRGB(180, 140, 255),
    uiMinimized = false,
    windowPosX = -1,
    windowPosY = -1,
    windowWidth = -1,
    windowHeight = -1,
    replacePosX = -1,
    replacePosY = -1,
    replaceW = -1,
    replaceH = -1,
    paintPosX = -1,
    paintPosY = -1,
    paintW = -1,
    paintH = -1,

    excludedBlocks = {},
    buildSpeed = 0,
    bgMode = "default",
    bgAnim = "grid",
    bgAnimEnabled = true,
    bgAnimAutoColor = true,
    bgAnimColor = Color3.fromRGB(90, 60, 200),
    bgAnimCount = 12,
    bgAnimSpeed = 1.0,
    bgAnimSize = 1.0,
    bgCustomColor = Color3.fromRGB(12, 8, 24),
    blockReplacements = {},
    lang = "en",
}

local Settings_DEFAULTS = {}
for _k, _v in pairs(Settings) do
    Settings_DEFAULTS[_k] = _v
end

local selectedPlayer = nil
local currentBuild = {}
local isBuilding = false
local stopBuild = false
local shareBlocksOriginal = false
local previewActive = false
local selectedObjectName = nil
local previewParts = {}
local selectionBoxes = {}

local updatePreviewButtonGlobal = nil
local updateBlocksDisplayGlobal = nil
local StatusLabelRef = nil
local MiscStatusLabelRef = nil
local InfProgressLabelRef = nil
local InfProgressFillRef = nil
local ProgressBarFillRef = nil
local DupeInfoLabelRef = nil
local DupePercentLabelRef = nil

local Colors = {
    BG = Color3.fromRGB(8, 8, 8),
    Panel = Color3.fromRGB(18, 18, 18),
    PanelSoft = Color3.fromRGB(14, 14, 14),
    PanelElevated = Color3.fromRGB(24, 24, 24),
    Border = Color3.fromRGB(255, 255, 255),
    Text = Color3.fromRGB(255, 255, 255),
    Muted = Color3.fromRGB(140, 140, 140),
    ActiveBG = Color3.fromRGB(255, 255, 255),
    ActiveText = Color3.fromRGB(0, 0, 0),
    Green = Color3.fromRGB(80, 200, 80),
    Red = Color3.fromRGB(200, 80, 80),
    AccentSoft = Color3.fromRGB(180, 180, 180),
    AccentGlow = Color3.fromRGB(235, 235, 235),
}

local UISoundConfig = {
    volume = 2,
    click = "rbxassetid://139719503904449",
    open = "rbxassetid://136108770017536",
    close = "rbxassetid://119354387183704",
    hover = "rbxassetid://7218169592",
    success = "rbxassetid://90420386076500",
    error = "rbxassetid://131661013076677",
    explode = "rbxassetid://139771888058836",
}

local function showFormatWarning(parentFrame)
    pcall(function()
        local overlay = Instance.new("Frame")
        overlay.Size = UDim2.new(1, 0, 1, 0)
        overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        overlay.BackgroundTransparency = 0.4
        overlay.ZIndex = 500
        overlay.Parent = parentFrame
        local oCr = Instance.new("UICorner"); oCr.CornerRadius = UDim.new(0, 8); oCr.Parent = overlay

        local card = Instance.new("Frame")
        card.Size = UDim2.new(0, 280, 0, 120)
        card.Position = UDim2.new(0.5, -140, 0.5, -60)
        card.BackgroundColor3 = Color3.fromRGB(30, 20, 20)
        card.BorderSizePixel = 0
        card.ZIndex = 501
        card.Parent = parentFrame
        local cCr = Instance.new("UICorner"); cCr.CornerRadius = UDim.new(0, 10); cCr.Parent = card
        local cSt = Instance.new("UIStroke"); cSt.Color = Color3.fromRGB(255, 80, 80); cSt.Thickness = 2; cSt.Parent = card

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -20, 0, 28)
        title.Position = UDim2.new(0, 10, 0, 8)
        title.BackgroundTransparency = 1
        title.Text = "⚠ Dosya biçimi tanınmadı"
        title.TextColor3 = Color3.fromRGB(255, 100, 100)
        title.TextSize = 14
        title.Font = Enum.Font.GothamBold
        title.ZIndex = 502
        title.Parent = card

        local body = Instance.new("TextLabel")
        body.Size = UDim2.new(1, -20, 0, 36)
        body.Position = UDim2.new(0, 10, 0, 38)
        body.BackgroundTransparency = 1
        body.Text = "Build dosyalarini executor workspace klasorune koy."
        body.TextColor3 = Color3.fromRGB(200, 200, 200)
        body.TextSize = 11
        body.Font = Enum.Font.Gotham
        body.TextWrapped = true
        body.ZIndex = 502
        body.Parent = card

        local tgBtn = Instance.new("TextButton")
        tgBtn.Size = UDim2.new(0, 140, 0, 28)
        tgBtn.Position = UDim2.new(0.5, -70, 0, 78)
        tgBtn.BackgroundColor3 = Color3.fromRGB(40, 100, 200)
        tgBtn.BorderSizePixel = 0
        tgBtn.Text = "@babft"
        tgBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        tgBtn.TextSize = 13
        tgBtn.Font = Enum.Font.GothamBold
        tgBtn.AutoButtonColor = false
        tgBtn.ZIndex = 502
        tgBtn.Parent = card
        tgBtn.Visible = false   -- SPRB 46: Telegram dugmesi yok
        local bCr = Instance.new("UICorner"); bCr.CornerRadius = UDim.new(0, 6); bCr.Parent = tgBtn

        local copiedLabel = Instance.new("TextLabel")
        copiedLabel.Size = UDim2.new(0, 100, 0, 18)
        copiedLabel.Position = UDim2.new(0.5, -50, 1, -18)
        copiedLabel.BackgroundTransparency = 1
        copiedLabel.Text = ""
        copiedLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
        copiedLabel.TextSize = 10
        copiedLabel.Font = Enum.Font.GothamBold
        copiedLabel.ZIndex = 502
        copiedLabel.Parent = card

        tgBtn.MouseButton1Click:Connect(function()
            playUISound(UISoundConfig.click)
            pcall(function() setclipboard("@babft") end)
            copiedLabel.Text = "Copied!"
            task.delay(1.5, function() if copiedLabel and copiedLabel.Parent then copiedLabel.Text = "" end end)
        end)


        overlay.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                pcall(function() overlay:Destroy() end)
                pcall(function() card:Destroy() end)
            end
        end)


        task.delay(8, function()
            pcall(function() overlay:Destroy() end)
            pcall(function() card:Destroy() end)
        end)
    end)
end

local function syncColors()
    Colors.Border = Settings.secondaryColor

    local textLum = (0.299 * Settings.secondaryColor.R) + (0.587 * Settings.secondaryColor.G) + (0.114 * Settings.secondaryColor.B)
    if textLum < 0.55 then
        Colors.Text = Settings.secondaryColor:Lerp(Color3.fromRGB(255, 255, 255), math.max(0.55 - textLum, 0.2))
    else
        Colors.Text = Settings.secondaryColor
    end
    Colors.ActiveBG = Settings.primaryColor
    local bg = Settings.primaryColor
    local lum = (0.299 * bg.R) + (0.587 * bg.G) + (0.114 * bg.B)
    if lum > 0.5 then
        Colors.ActiveText = Color3.fromRGB(20, 20, 20)
        Colors.Muted = Color3.fromRGB(60, 60, 60)
    else
        Colors.ActiveText = Color3.fromRGB(255, 255, 255)
        Colors.Muted = Settings.secondaryColor:Lerp(Color3.fromRGB(255, 255, 255), 0.18)
    end
    Colors.AccentSoft = Settings.secondaryColor:Lerp(Settings.primaryColor, 0.4)
    Colors.AccentGlow = Settings.primaryColor:Lerp(Color3.fromRGB(255, 255, 255), 0.28)

    Colors.BG = Color3.fromRGB(8, 8, 8):Lerp(Settings.primaryColor, 0.15)
    Colors.Panel = Color3.fromRGB(18, 18, 18):Lerp(Settings.primaryColor, 0.18)
    Colors.PanelSoft = Color3.fromRGB(14, 14, 14):Lerp(Settings.primaryColor, 0.16)
    Colors.PanelElevated = Color3.fromRGB(24, 24, 24):Lerp(Settings.primaryColor, 0.2)
end

local _bgAnimConns = {}
local function applyWindowBackground(MainFrame_ref)
    if not MainFrame_ref then return end

    for _, c in pairs(MainFrame_ref:GetChildren()) do
        if c.Name:find("^SPRB_") then
            c:Destroy()
        end
    end
    for _, conn in ipairs(_bgAnimConns) do
        pcall(function() conn:Disconnect() end)
    end
    _bgAnimConns = {}

    local mode = Settings.bgMode or "default"
    local gt = Settings.guiTransparency or 0.15

    local function applySolidBg(col)
        TweenService:Create(MainFrame_ref, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
            BackgroundTransparency = gt,
            BackgroundColor3 = col
        }):Play()
    end

    if mode == "color" then
        applySolidBg(Settings.bgCustomColor)
    else
        applySolidBg(Colors.BG)
    end

    if Settings.bgAnimEnabled then
        local anim = Settings.bgAnim or "lava"
        local animColor = Settings.bgAnimColor or Color3.fromRGB(90, 60, 200)
        local count = math.floor(Settings.bgAnimCount or 8)
        local speed = Settings.bgAnimSpeed or 1.0
        local container = Instance.new("Frame")
        container.Name = "SPRB_BgAnim"
        container.Size = UDim2.new(1, 0, 1, 0)
        container.BackgroundTransparency = 1
        container.ClipsDescendants = true
        container.ZIndex = 0
        container.Parent = MainFrame_ref


        if anim == "grid" then
            local animSize = Settings.bgAnimSize or 1.0
            local cellSize = math.clamp(math.floor(20 * animSize), 6, 80)
            local gap = 1
            local stride = cellSize + gap
            local cells = {}
            local randomCenter = {x = 0.5, y = 0.5, vx = 0.12, vy = 0.09}
            local autoColor = Settings.bgAnimAutoColor
            local h, s, v0 = Color3.toHSV(animColor)

            local colIdx = 0
            for gy = 0, 800, stride do
                colIdx = 0
                for gx = 0, 1200, stride do
                    local sq = Instance.new("Frame")
                    sq.Name = "SPRB_Grid_" .. gy .. "_" .. colIdx
                    sq.Size = UDim2.new(0, cellSize, 0, cellSize)
                    sq.Position = UDim2.new(0, gx, 0, gy)
                    sq.BackgroundColor3 = animColor
                    sq.BackgroundTransparency = 0.6
                    sq.BorderSizePixel = 0
                    sq.ZIndex = 0
                    sq.Parent = container
                    cells[#cells + 1] = {frame = sq, gx = gx, gy = gy}
                    colIdx = colIdx + 1
                end
            end



            local conn
            conn = RunService.RenderStepped:Connect(function(dt)
                if not container or not container.Parent then
                    pcall(function() conn:Disconnect() end)
                    return
                end
                local absW = container.AbsoluteSize.X
                local absH = container.AbsoluteSize.Y
                if absW < 1 or absH < 1 then return end


                randomCenter.x = randomCenter.x + randomCenter.vx * dt * speed
                randomCenter.y = randomCenter.y + randomCenter.vy * dt * speed
                if randomCenter.x < 0.1 or randomCenter.x > 0.9 then randomCenter.vx = -randomCenter.vx end
                if randomCenter.y < 0.1 or randomCenter.y > 0.9 then randomCenter.vy = -randomCenter.vy end
                local cx = randomCenter.x * absW
                local cy = randomCenter.y * absH

                local t = tick()


                local curH = h
                if autoColor then



                    local phase = (t * 0.04) % 1

                    local shift = math.sin(phase * math.pi * 2) * 0.08
                    local compShift = math.sin(phase * math.pi * 2 + math.pi) * 0.04
                    curH = (h + shift + compShift) % 1
                end
                for _, sq in ipairs(cells) do
                    local px = sq.gx + cellSize * 0.5
                    local py = sq.gy + cellSize * 0.5
                    local dx = px - cx
                    local dy = py - cy
                    local dist = math.sqrt(dx * dx + dy * dy)


                    local wave = (math.sin(dist * 0.02 - t * speed * 2.0) + 1) / 2

                    local hueShift = wave * 0.06

                    local lightness = 0.08 + wave * 0.18
                    local sat = s * (0.3 + wave * 0.5)
                    sq.frame.BackgroundColor3 = Color3.fromHSV((curH + hueShift) % 1, sat, lightness)

                    sq.frame.BackgroundTransparency = 0.25 + (1 - wave) * 0.45
                end
            end)
            table.insert(_bgAnimConns, conn)


        elseif anim == "constellation" then
            local particles = {}
            local pCount = math.clamp(count * 4, 12, 60)
            local linkDist = 0.18
            local autoColor = Settings.bgAnimAutoColor
            local h, s, v0 = Color3.toHSV(animColor)
            for i = 1, pCount do
                local p = Instance.new("Frame")
                p.Name = "SPRB_ConstP_" .. i
                p.Size = UDim2.new(0, 4, 0, 4)
                p.Position = UDim2.new(math.random(), 0, math.random(), 0)
                p.BackgroundColor3 = animColor
                p.BackgroundTransparency = 0.1
                p.BorderSizePixel = 0
                p.ZIndex = 0
                p.Parent = container
                local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(1, 0); cr.Parent = p
                particles[i] = {
                    frame = p,
                    vx = (math.random() - 0.5) * 0.06 * speed,
                    vy = (math.random() - 0.5) * 0.06 * speed,
                }
            end

            local linePool = {}
            local maxLines = pCount * 3
            for i = 1, maxLines do
                local ln = Instance.new("Frame")
                ln.Name = "SPRB_ConstL_" .. i
                ln.Size = UDim2.new(0, 1, 0, 1)
                ln.BackgroundColor3 = animColor
                ln.BackgroundTransparency = 1
                ln.BorderSizePixel = 0
                ln.ZIndex = 0
                ln.Parent = container
                linePool[i] = {frame = ln, active = false}
            end

            local conn
            conn = RunService.RenderStepped:Connect(function(dt)
                if not container or not container.Parent then
                    pcall(function() conn:Disconnect() end)
                    return
                end
                local absW = container.AbsoluteSize.X
                local absH = container.AbsoluteSize.Y
                if absW < 1 or absH < 1 then return end


                local curH = h
                if autoColor then
                    local phase = (tick() * 0.04) % 1
                    local shift = math.sin(phase * math.pi * 2) * 0.08
                    local compShift = math.sin(phase * math.pi * 2 + math.pi) * 0.04
                    curH = (h + shift + compShift) % 1
                end

                local curColor = Color3.fromHSV(curH, s, v0)
                for _, pt in ipairs(particles) do
                    local f = pt.frame
                    local px = f.Position.X.Scale + pt.vx * dt
                    local py = f.Position.Y.Scale + pt.vy * dt
                    if px < 0 or px > 1 then pt.vx = -pt.vx; px = math.clamp(px, 0, 1) end
                    if py < 0 or py > 1 then pt.vy = -pt.vy; py = math.clamp(py, 0, 1) end
                    f.Position = UDim2.new(px, 0, py, 0)
                    if autoColor then
                        f.BackgroundColor3 = curColor
                    end
                end

                local linkPx = linkDist * absW
                local lineIdx = 1
                for i = 1, #particles do
                    local a = particles[i].frame
                    local ax, ay = a.Position.X.Scale * absW, a.Position.Y.Scale * absH
                    for j = i + 1, #particles do
                        local b = particles[j].frame
                        local bx, by = b.Position.X.Scale * absW, b.Position.Y.Scale * absH
                        local dx = ax - bx
                        local dy = ay - by
                        local dist = math.sqrt(dx * dx + dy * dy)
                        if dist < linkPx and lineIdx <= maxLines then
                            local ln = linePool[lineIdx]
                            ln.active = true
                            local midX = (ax + bx) / 2
                            local midY = (ay + by) / 2
                            local len = math.sqrt(dx * dx + dy * dy)
                            local angle = math.atan2(dy, dx)
                            local alpha = 1 - dist / linkPx
                            ln.frame.Size = UDim2.new(0, len, 0, 1.5)
                            ln.frame.Position = UDim2.new(0, midX - len / 2, 0, midY - 0.75)
                            ln.frame.Rotation = math.deg(angle)
                            ln.frame.BackgroundTransparency = 1 - alpha * 0.5
                            if autoColor then
                                ln.frame.BackgroundColor3 = curColor
                            end
                            lineIdx = lineIdx + 1
                        end
                    end
                end
                for i = lineIdx, maxLines do
                    if linePool[i].active then
                        linePool[i].frame.BackgroundTransparency = 1
                        linePool[i].active = false
                    end
                end
            end)
            table.insert(_bgAnimConns, conn)


        elseif anim == "waves" then
            local layers = math.clamp(count, 3, 8)
            local autoColor = Settings.bgAnimAutoColor
            local waveDots = {}
            local dotsPerLayer = 30
            local h, s, v0 = Color3.toHSV(animColor)
            for l = 1, layers do
                local layerDots = {}
                for d = 0, dotsPerLayer do
                    local dot = Instance.new("Frame")
                    dot.Name = "SPRB_Wave_" .. l .. "_" .. d
                    local dotSz = 8
                    dot.Size = UDim2.new(0, dotSz, 0, dotSz)
                    dot.BackgroundColor3 = Color3.fromHSV((h + l * 0.04) % 1, s, v0 * (0.5 + l * 0.08))
                    dot.BackgroundTransparency = 0.2 + (l - 1) * 0.06
                    dot.BorderSizePixel = 0
                    dot.ZIndex = 0
                    dot.Parent = container
                    local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(1, 0); cr.Parent = dot
                    layerDots[#layerDots + 1] = {frame = dot, idx = d}
                end
                waveDots[l] = {dots = layerDots, layer = l}
            end

            local conn
            conn = RunService.RenderStepped:Connect(function(dt)
                if not container or not container.Parent then
                    pcall(function() conn:Disconnect() end)
                    return
                end
                local absW = container.AbsoluteSize.X
                local absH = container.AbsoluteSize.Y
                if absW < 1 or absH < 1 then return end

                local t = tick()

                local dotSize = math.clamp((Settings.bgAnimSize or 1.0) * 8, 3, 60)

                local curH = h
                if autoColor then
                    local phase = (t * 0.04) % 1
                    local shift = math.sin(phase * math.pi * 2) * 0.08
                    local compShift = math.sin(phase * math.pi * 2 + math.pi) * 0.04
                    curH = (h + shift + compShift) % 1
                end

                for _, wl in ipairs(waveDots) do
                    local l = wl.layer
                    local amp = (28 + l * 14) * (absH / 400)
                    local waveSpeed = 0.4 + l * 0.15
                    local yBase = absH * 0.5 + l * absH * 0.08 - layers * absH * 0.04
                    for _, dot in ipairs(wl.dots) do
                        local xFrac = dot.idx / dotsPerLayer
                        local px = xFrac * absW
                        local waveY = math.sin(xFrac * 6.28 + t * waveSpeed * speed + l) * amp
                        local py = yBase + waveY

                        dot.frame.Size = UDim2.new(0, dotSize, 0, dotSize)
                        dot.frame.Position = UDim2.new(0, px - dotSize * 0.5, 0, py - dotSize * 0.5)
                        if autoColor then
                            dot.frame.BackgroundColor3 = Color3.fromHSV((curH + l * 0.04) % 1, s, v0 * (0.5 + l * 0.08))
                        end
                    end
                end
            end)
            table.insert(_bgAnimConns, conn)


        elseif anim == "smoke" then
            local smokeParts = {}
            local sCount = math.clamp(count * 3, 8, 90)
            local animSize = Settings.bgAnimSize or 1.0
            local autoColor = Settings.bgAnimAutoColor
            local h, s, v0 = Color3.toHSV(animColor)

            for i = 1, sCount do
                local isSpark = math.random() < 0.3
                local p = Instance.new("Frame")
                p.Name = "SPRB_SmokeP_" .. i
                if isSpark then
                    local sz = math.random(2, 5) * animSize
                    p.Size = UDim2.new(0, sz, 0, sz)
                else
                    local sz = math.random(15, 50) * animSize
                    p.Size = UDim2.new(0, sz, 0, sz)
                end
                p.Position = UDim2.new(math.random() * 0.6 + 0.2, 0, 1, 0)
                p.BackgroundColor3 = animColor
                p.BackgroundTransparency = 0.6
                p.BorderSizePixel = 0
                p.ZIndex = 0
                p.Parent = container
                local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(1, 0); cr.Parent = p
                smokeParts[i] = {
                    frame = p,
                    isSpark = isSpark,
                    vy = isSpark and -(math.random() * 120 + 40) / 350 or -(math.random() * 30 + 10) / 350,
                    vx = (math.random() - 0.5) * 0.03,
                    life = math.random(),
                    maxLife = isSpark and (math.random() * 1.0 + 0.3) or (math.random() * 4 + 3),
                    baseSize = isSpark and math.random(2, 5) * animSize or math.random(15, 50) * animSize,
                    wobble = math.random() * 10,
                    growRate = isSpark and 0 or (math.random() * 0.3 + 0.4),
                }
            end

            local conn
            conn = RunService.RenderStepped:Connect(function(dt)
                if not container or not container.Parent then
                    pcall(function() conn:Disconnect() end)
                    return
                end
                local absW = container.AbsoluteSize.X
                local absH = container.AbsoluteSize.Y
                if absW < 1 or absH < 1 then return end


                local curH = h
                if autoColor then
                    local phase = (tick() * 0.04) % 1
                    local shift = math.sin(phase * math.pi * 2) * 0.08
                    local compShift = math.sin(phase * math.pi * 2 + math.pi) * 0.04
                    curH = (h + shift + compShift) % 1
                end

                for _, sp in ipairs(smokeParts) do
                    sp.life = sp.life + dt * speed * 1.0
                    local t = sp.life / sp.maxLife
                    if t > 1 then
                        sp.life = 0
                        t = 0
                        sp.frame.Position = UDim2.new(math.random() * 0.6 + 0.2, 0, 1, 0)
                        sp.vy = sp.isSpark and -(math.random() * 120 + 40) / 350 or -(math.random() * 30 + 10) / 350
                        sp.vx = (math.random() - 0.5) * 0.03
                        sp.isSpark = math.random() < 0.3
                    end

                    local px = sp.frame.Position.X.Scale + sp.vx * dt * speed
                    local py = sp.frame.Position.Y.Scale + sp.vy * dt * speed

                    px = px + math.sin(tick() * 1.5 + sp.wobble) * 0.004 * speed
                    sp.frame.Position = UDim2.new(px, 0, py, 0)

                    if sp.isSpark then

                        local scale = 1 - t * 0.8
                        local sz = math.max(2, sp.baseSize * scale * 0.6)
                        sp.frame.Size = UDim2.new(0, sz, 0, sz)

                        local sat = s * (1 - t * 0.9)
                        local val = v0 + (1 - v0) * t * 0.95
                        sp.frame.BackgroundColor3 = Color3.fromHSV(curH, sat, val)
                        local alpha = math.sin(math.clamp(t, 0, 1) * math.pi)
                        sp.frame.BackgroundTransparency = 1 - alpha * 0.7
                    else

                        local growFactor = 0.6 + t * sp.growRate
                        local sz = math.max(6, sp.baseSize * growFactor)
                        sp.frame.Size = UDim2.new(0, sz, 0, sz)

                        local sat = s * (1 - t * 0.7)
                        local val = v0 + (1 - v0) * t * 0.6
                        sp.frame.BackgroundColor3 = Color3.fromHSV(curH, sat * 0.5, val)

                        local alpha = math.sin(math.clamp(t, 0, 1) * math.pi)
                        sp.frame.BackgroundTransparency = 1 - alpha * 0.3
                    end
                end
            end)
            table.insert(_bgAnimConns, conn)


        elseif anim == "balls" then
            local balls = {}
            local bCount = math.clamp(count, 4, 30)
            local animSize = Settings.bgAnimSize or 1.0
            local autoColor = Settings.bgAnimAutoColor
            local h, s, v0 = Color3.toHSV(animColor)
            for i = 1, bCount do
                local sz = math.clamp(math.random(10, 30) * animSize, 6, 120)
                local b = Instance.new("Frame")
                b.Name = "SPRB_Ball_" .. i
                b.Size = UDim2.new(0, sz, 0, sz)
                b.Position = UDim2.new(math.random() * 0.8 + 0.1, 0, math.random() * 0.8 + 0.1, 0)
                b.BackgroundColor3 = animColor
                b.BackgroundTransparency = 0.35
                b.BorderSizePixel = 0
                b.ZIndex = 0
                b.Parent = container
                local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(1, 0); cr.Parent = b

                local ballHueOff = (i / bCount) * 0.15
                balls[i] = {
                    frame = b,
                    vx = (math.random() - 0.5) * 0.3 * speed,
                    vy = (math.random() - 0.5) * 0.3 * speed,
                    size = sz,
                    hueOff = ballHueOff,
                }
            end

            local conn
            conn = RunService.RenderStepped:Connect(function(dt)
                if not container or not container.Parent then
                    pcall(function() conn:Disconnect() end)
                    return
                end
                local absW = container.AbsoluteSize.X
                local absH = container.AbsoluteSize.Y
                if absW < 1 or absH < 1 then return end


                local curH = h
                if autoColor then
                    local phase = (tick() * 0.04) % 1
                    local shift = math.sin(phase * math.pi * 2) * 0.08
                    local compShift = math.sin(phase * math.pi * 2 + math.pi) * 0.04
                    curH = (h + shift + compShift) % 1
                end

                for _, bl in ipairs(balls) do
                    local f = bl.frame
                    local px = f.Position.X.Scale + bl.vx * dt
                    local py = f.Position.Y.Scale + bl.vy * dt
                    local szX = bl.size / absW
                    local szY = bl.size / absH
                    if px - szX / 2 < 0 then bl.vx = math.abs(bl.vx); px = szX / 2
                    elseif px + szX / 2 > 1 then bl.vx = -math.abs(bl.vx); px = 1 - szX / 2 end
                    if py - szY / 2 < 0 then bl.vy = math.abs(bl.vy); py = szY / 2
                    elseif py + szY / 2 > 1 then bl.vy = -math.abs(bl.vy); py = 1 - szY / 2 end
                    f.Position = UDim2.new(px, 0, py, 0)

                    if autoColor then
                        f.BackgroundColor3 = Color3.fromHSV((curH + bl.hueOff) % 1, s, v0)
                    end
                end
            end)
            table.insert(_bgAnimConns, conn)
        end
    end

    for _, c in pairs(MainFrame_ref:GetChildren()) do
        if c:IsA("GuiObject") and c.ZIndex < 1 and not c.Name:find("^SPRB_") then
            c.ZIndex = 1
        end
    end
end

local function playUISound(soundId)
    if not soundId or soundId == "" then return end
    task.spawn(function()
        local s = Instance.new("Sound")
        s.SoundId = soundId
        s.Volume = UISoundConfig.volume
        s.Parent = SoundService
        s.Ended:Connect(function()
            s:Destroy()
        end)
        pcall(function() s:Play() end)
        task.delay(2, function()
            if s and s.Parent then s:Destroy() end
        end)
    end)
end

local function ensureFolder()
    if isfolder(FOLDER_PATH) then
        return
    end

    makefolder(FOLDER_PATH)
end

local _cachedSearchPaths = nil

local function scanAllFolders(maxDepth)
    local paths, seen = {}, {}
    local function scanRecursive(basePath, depth)
        if depth <= 0 then return end
        local ok, items = pcall(listfiles, basePath)
        if not ok or type(items) ~= "table" then return end
        for _, fp in ipairs(items) do
            if type(fp) == "string" and isfolder(fp) and not seen[fp] then
                seen[fp] = true
                paths[#paths + 1] = fp
                scanRecursive(fp, depth - 1)
            end
        end
    end
    scanRecursive(".", maxDepth or 2)
    return paths
end

local function getBuildSearchPaths()
    if _cachedSearchPaths then return _cachedSearchPaths end
    local paths, seen = {}, {}
    for _, path in ipairs(BUILD_SEARCH_PATHS) do
        if not seen[path] then
            paths[#paths + 1] = path
            seen[path] = true
        end
    end
    if not seen[FOLDER_PREFIX] then
        paths[#paths + 1] = FOLDER_PREFIX
    end

    local allFolders = scanAllFolders(2)
    for _, fp in ipairs(allFolders) do
        if not seen[fp] then
            paths[#paths + 1] = fp
            seen[fp] = true
        end
    end
    _cachedSearchPaths = paths
    return paths
end

local function invalidateSearchCache()
    _cachedSearchPaths = nil
end

local function loadSettings()
    if not isfile(SETTINGS_PATH) then return end
    local raw = ""
    local ok1, err1 = pcall(function() raw = readfile(SETTINGS_PATH) end)
    if not ok1 or type(raw) ~= "string" or #raw == 0 then
        pcall(function() delfile(SETTINGS_PATH) end)
        return
    end
    local data
    local ok2, err2 = pcall(function() data = HttpService:JSONDecode(raw) end)
    if not ok2 or type(data) ~= "table" then
        pcall(function() delfile(SETTINGS_PATH) end)
        return
    end

    for k, v in pairs(data) do
        pcall(function()
            if Settings[k] == nil then return end
            if typeof(Settings[k]) == "Color3" then
                if type(v) == "table" then
                    local r = tonumber(v.R or v.r or v[1]) or 0
                    local g = tonumber(v.G or v.g or v[2]) or 0
                    local b = tonumber(v.B or v.b or v[3]) or 0
                    if r > 1 or g > 1 or b > 1 then
                        r = r / 255; g = g / 255; b = b / 255
                    end
                    r = math.clamp(r, 0, 1)
                    g = math.clamp(g, 0, 1)
                    b = math.clamp(b, 0, 1)
                    Settings[k] = Color3.new(r, g, b)
                end
            elseif type(v) ~= "table" then
                local tv = type(v)
                local sk = type(Settings[k])
                if (sk == "number" and tv == "number") or (sk == "string" and tv == "string") or (sk == "boolean" and tv == "boolean") then
                    Settings[k] = v
                end
            elseif type(Settings[k]) == "table" then
                Settings[k] = v
            end
        end)
    end
    Settings.blockReplacements = {}

    for k, v in pairs(Settings) do
        pcall(function()
            if typeof(Settings_DEFAULTS[k]) == "Color3" and typeof(v) ~= "Color3" then
                Settings[k] = Settings_DEFAULTS[k]
            end
        end)
    end

    if Settings.bgMode == "image" then Settings.bgMode = "default" end
    if type(Settings.guiTransparency) == "number" then
        Settings.guiTransparency = math.clamp(Settings.guiTransparency, 0, 0.95)
    end
    if type(Settings.uiScale) == "number" then
        Settings.uiScale = math.clamp(Settings.uiScale, 0.4, 2.0)
    end
    if type(Settings.buildScale) == "number" then
        Settings.buildScale = math.clamp(Settings.buildScale, 0.1, 10)
    end
    -- SPRB: kayitli dusuk gokyuzu yuksekligi bir kez 5000'e cekilir (sonra kaydiricidan degistirilebilir)
    -- karar dosyadaki bayraga gore verilir (loadSettings birden fazla kez cagriliyor)
    if not data.speedV2 then
        -- SPRB 47: YAPI HIZI artik "saniyede en fazla blok"; eski 0-10 bekleme degeri sinirsiza cevrilir
        Settings.buildSpeed = 0
        Settings.speedV2 = true
    end
    if not data.skyMigrated5000 then
        if (tonumber(Settings.skyHeight) or 0) < 2000 then Settings.skyHeight = 5000 end
        Settings.skyMigrated5000 = true
    end
end

local _saveQueued = false

local function saveSettings()

    if _saveQueued then return end
    _saveQueued = true
    task.delay(0.5, function()
        _saveQueued = false

        local d = {}
        for k, v in pairs(Settings) do
            if k == "blockReplacements" then continue end
            if typeof(v) == "Color3" then
                local r = math.clamp(v.R, 0, 1)
                local g = math.clamp(v.G, 0, 1)
                local b = math.clamp(v.B, 0, 1)
                d[k] = {r, g, b}
            elseif type(v) == "table" then
                local safe = true
                local clean = {}
                for tk, tv in pairs(v) do
                    local tvt = type(tv)
                    if tvt == "string" or tvt == "number" or tvt == "boolean" then
                        clean[tk] = tv
                    else
                        safe = false; break
                    end
                end
                if safe then d[k] = clean end
            elseif type(v) == "string" or type(v) == "number" or type(v) == "boolean" then
                d[k] = v
            end
        end
        local ok, json = pcall(function() return HttpService:JSONEncode(d) end)
        if ok and type(json) == "string" and #json > 0 then
            pcall(function() writefile(SETTINGS_PATH, json) end)
        else
        end
    end)
end

local function loadCustomScripts()
    if not isfile(CUSTOM_SCRIPTS_PATH) then return {windows={}} end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CUSTOM_SCRIPTS_PATH)) end)
    return (ok and data and data.windows) and data or {windows={}}
end

local function saveCustomScripts(data)
    writefile(CUSTOM_SCRIPTS_PATH, HttpService:JSONEncode(data or {windows={}}))
end

local function getBlockID(blockName)
    local c = BlockData:FindFirstChild(blockName)
    return c and c.Value or 0
end

local function getRealBlockCount(blockName)
    pcall(function()
        local bg = LocalPlayer.PlayerGui:FindFirstChild("BuildGui")
        if bg then
            local inv = bg:FindFirstChild("InventoryFrame")
            if inv then
                local sf = inv:FindFirstChild("ScrollingFrame")
                if sf then
                    local bf = sf:FindFirstChild(blockName)
                    if bf then
                        local at = bf:FindFirstChild("AmountText")
                        if at and at.Text then
                            return tonumber(at.Text) or 0
                        end
                    end
                end
            end
        end
    end)
    return getBlockID(blockName)
end

local function getPlayerZone(player)
    for _, zone in pairs(Workspace:GetChildren()) do
        if zone:FindFirstChild("TeamColor") and zone.TeamColor.Value == player.TeamColor then
            return zone
        end
    end
end

local function getPlayerList()
    local list = {}
    for _, p in pairs(Players:GetPlayers()) do
        local d = p.Name
        if p.DisplayName ~= p.Name then d = p.DisplayName .. " (" .. p.Name .. ")" end
        if p == LocalPlayer then d = d .. " [ME]" end
        table.insert(list, {name=p.Name, display=d})
    end
    return list
end

local function cfStr(cf)
    return string.format("%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f", cf:GetComponents())
end

local function parseNums(s)
    if type(s) ~= "string" then return {} end
    local r = {}
    for p in s:gmatch("[^,%s]+") do
        local n = tonumber(p)
        if n then table.insert(r, n) end
    end
    return r
end

local function strV3(s)
    if type(s) == "string" then
        local c = {}
        for v in s:gmatch("[^,]+") do table.insert(c, tonumber(v:match("^%s*(.-)%s*$")) or 0) end
        return #c >= 3 and Vector3.new(c[1],c[2],c[3]) or Vector3.new(0,0,0)
    elseif type(s) == "table" then

        local x = tonumber(s[1] or s.X) or 0
        local y = tonumber(s[2] or s.Y) or 0
        local z = tonumber(s[3] or s.Z) or 0
        return Vector3.new(x, y, z)
    end
    return Vector3.new(0,0,0)
end

local function v3Str(v) return string.format("%.4f,%.4f,%.4f", v.X, v.Y, v.Z) end

local function strCF(s)
    if type(s) ~= "string" then return nil end
    local c = {}
    for v in s:gmatch("[^,]+") do
        local n = tonumber(v:match("^%s*(.-)%s*$"))
        if n then table.insert(c, n) end
    end
    if #c >= 12 then return CFrame.new(table.unpack(c)) end
    return nil
end

local function colStr(c) return string.format("%.4f,%.4f,%.4f", c.R, c.G, c.B) end
local function strCol(s)
    if type(s) ~= "string" then return Color3.new(1,1,1) end
    local c = {}
    for v in s:gmatch("[^,]+") do table.insert(c, tonumber(v) or 1) end
    if #c >= 3 then
        local r,g,b = c[1],c[2],c[3]

        if r > 1 or g > 1 or b > 1 then
            r = r/255; g = g/255; b = b/255
        end
        return Color3.new(math.clamp(r,0,1), math.clamp(g,0,1), math.clamp(b,0,1))
    end
    return Color3.new(1,1,1)
end

local function getBlockCF(bi)

    if bi.CFrame then
        if type(bi.CFrame) == "string" then
            local cf = strCF(bi.CFrame)
            if cf then return cf end
        elseif type(bi.CFrame) == "table" and #bi.CFrame >= 12 then

            return CFrame.new(table.unpack(bi.CFrame))
        end
    end

    local posRaw = bi.Position or bi.position or bi.Pos or bi.pos
    local rotRaw = bi.Rotation or bi.rotation or bi.Rot or bi.rot
    if posRaw then
        local pos = strV3(posRaw)
        if rotRaw then
            local r = {}
            if type(rotRaw) == "string" then
                for v in rotRaw:gmatch("[^,]+") do
                    local n = tonumber(v:match("^%s*(.-)%s*$"))
                    if n then table.insert(r, math.rad(n)) end
                end
            elseif type(rotRaw) == "table" then
                for i = 1, 3 do
                    local v = rotRaw[i] or rotRaw[("XYZ"):sub(i,i)]
                    table.insert(r, math.rad(tonumber(v) or 0))
                end
            end
            if #r >= 3 then
                return CFrame.new(pos) * CFrame.Angles(r[1], r[2], r[3])
            end
        end
        return CFrame.new(pos)
    end

    return CFrame.new(0, 0, 0)
end

local function parseColorRGBA(rgba)
    if type(rgba) ~= "table" then return "1.000000, 1.000000, 1.000000" end
    local r = (tonumber(rgba[1]) or 255) / 255
    local g = (tonumber(rgba[2]) or 255) / 255
    local b = (tonumber(rgba[3]) or 255) / 255
    return string.format("%.6f, %.6f, %.6f", math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
end

local function geomGetAABB(shape)
    if type(shape) ~= "table" then return nil end
    local t = tonumber(shape.type) or -1
    local d = shape.data
    if type(d) ~= "table" then return nil end
    local function min(a, b) return (a < b) and a or b end
    local function max(a, b) return (a > b) and a or b end
    if (t == 0 or t == 2) and #d >= 4 then
        local x0, y0, x1, y1 = d[1], d[2], d[3], d[4]
        return {min(x0, x1), min(y0, y1), max(x0, x1), max(y0, y1)}
    elseif t == 1 and #d >= 5 then
        local x0, y0, x1, y1, ang = d[1], d[2], d[3], d[4], d[5]
        local cx = (x0 + x1) / 2
        local cy = (y0 + y1) / 2
        local rx = math.abs(x1 - x0) / 2
        local ry = math.abs(y1 - y0) / 2
        local rad = math.rad(ang)
        local hw = math.sqrt((rx * math.cos(rad)) ^ 2 + (ry * math.sin(rad)) ^ 2)
        local hh = math.sqrt((rx * math.sin(rad)) ^ 2 + (ry * math.cos(rad)) ^ 2)
        return {cx - hw, cy - hh, cx + hw, cy + hh}
    elseif t == 3 and #d >= 3 then
        local cx, cy, r = d[1], d[2], d[3]
        return {cx - r, cy - r, cx + r, cy + r}
    elseif t == 4 and #d >= 6 then
        local xs = {d[1], d[3], d[5]}
        local ys = {d[2], d[4], d[6]}
        local xMin, xMax = xs[1], xs[1]
        local yMin, yMax = ys[1], ys[1]
        for i = 2, 3 do
            xMin = min(xMin, xs[i]); xMax = max(xMax, xs[i])
            yMin = min(yMin, ys[i]); yMax = max(yMax, ys[i])
        end
        return {xMin, yMin, xMax, yMax}
    elseif t == 5 and #d >= 4 then
        local x0, y0, x1, y1 = d[1], d[2], d[3], d[4]
        local lw = tonumber(d[5]) or 1
        local half = lw / 2
        return {min(x0, x1) - half, min(y0, y1) - half, max(x0, x1) + half, max(y0, y1) + half}
    end
    return nil
end

local function geomAABBIntersects(a, b)
    return not (a[3] <= b[1] or b[3] <= a[1] or a[4] <= b[2] or b[4] <= a[2])
end

local function geomComputeZPositions(shapes, thickness)
    local step = thickness
    local placed = {}
    local results = {}
    for i, shape in ipairs(shapes) do
        local aabb = geomGetAABB(shape)
        if not aabb then
            results[i] = 0
        else
            local maxZ = -step
            for _, prev in ipairs(placed) do
                local prevAABB, prevZ = prev[1], prev[2]
                if geomAABBIntersects(aabb, prevAABB) then
                    if prevZ > maxZ then maxZ = prevZ end
                end
            end
            local z = maxZ + step
            results[i] = z
            placed[#placed + 1] = {aabb, z}
        end
    end
    return results
end

local function geomMakeBlock(cx, cy, zPos, w, h, thickness, rotZ, colorStr, transparency, blockId)




    return {
        ShowShadow = true,
        CanCollide = true,
        Color = colorStr,
        Anchored = true,
        BoolValues = {},
        Rotation = string.format("0.000, 0.000, %.3f", -rotZ),
        Transparency = transparency,
        Position = string.format("%.6f, %.6f, %.6f", cx, -cy, zPos + thickness / 2),
        ID = blockId,
        NumberValues = {},
        Size = string.format("%.6f, %.6f, %.6f", w, h, thickness),
    }
end

local function geomGetBounds(shapes)
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local function addPoint(x, y)
        x, y = tonumber(x), tonumber(y)
        if not x or not y then return end
        minX = math.min(minX, x)
        minY = math.min(minY, y)
        maxX = math.max(maxX, x)
        maxY = math.max(maxY, y)
    end

    for _, shape in ipairs(shapes) do
        if type(shape) == "table" and type(shape.data) == "table" then
            local stype = tonumber(shape.type) or -1
            local data = shape.data
            if (stype == 0 or stype == 1 or stype == 2) and #data >= 4 then
                addPoint(data[1], data[2])
                addPoint(data[3], data[4])
            elseif stype == 3 and #data >= 3 then
                local x, y, r = tonumber(data[1]), tonumber(data[2]), tonumber(data[3]) or 0
                if x and y then
                    addPoint(x - r, y - r)
                    addPoint(x + r, y + r)
                end
            elseif stype == 4 and #data >= 6 then
                addPoint(data[1], data[2])
                addPoint(data[3], data[4])
                addPoint(data[5], data[6])
            elseif stype == 5 and #data >= 4 then
                addPoint(data[1], data[2])
                addPoint(data[3], data[4])
            end
        end
    end

    if minX == math.huge then return nil end
    return minX, minY, maxX, maxY
end


local compactBlockToJSON
local writeBuildJSON

local function convertGeometrizeJsonToBlocks(jsonText, scale, thickness, material, targetWidth, targetLength)
    local decodeOk, rawData = pcall(function()
        return HttpService:JSONDecode(jsonText)
    end)
    if not decodeOk or type(rawData) ~= "table" then
        return nil, nil, "Invalid JSON: " .. tostring(rawData)
    end

    local shapes = rawData.shapes or rawData
    if type(shapes) ~= "table" or #shapes == 0 then
        return nil, nil, "No shapes found in JSON"
    end
    scale = tonumber(scale) or 0.035
    thickness = tonumber(thickness) or 0.001
    if scale <= 0 or thickness <= 0 then return nil, nil, "Scale/thickness must be > 0" end
    material = tostring(material or "PlasticBlock")
    targetWidth = tonumber(targetWidth) or 0
    targetLength = tonumber(targetLength) or 0

    local scaleX, scaleY = scale, scale
    if targetWidth > 0 or targetLength > 0 then
        local minX, minY, maxX, maxY = geomGetBounds(shapes)
        if minX then
            local rawW = math.max(0.001, maxX - minX)
            local rawH = math.max(0.001, maxY - minY)
            if targetWidth > 0 then scaleX = targetWidth / rawW end
            if targetLength > 0 then scaleY = targetLength / rawH end
        end
    end

    local zPositions = geomComputeZPositions(shapes, thickness)
    local blocks = {}
    local currentId = 1

    for i, shape in ipairs(shapes) do
        if type(shape) ~= "table" then continue end
        local stype = tonumber(shape.type) or -1
        local data = shape.data
        local color = shape.color
        if type(data) ~= "table" then continue end

        local transparency = 0
        local colorStr = parseColorRGBA(color)
        local layerZ = zPositions[i] or 0

        if stype == 1 and #data >= 5 then
            local x0, y0, x1, y1, angle = data[1], data[2], data[3], data[4], data[5]
            local cx = (x0 + x1) / 2 * scaleX
            local cy = (y0 + y1) / 2 * scaleY
            local w = math.abs(x1 - x0) * scaleX
            local h = math.abs(y1 - y0) * scaleY
            blocks[#blocks + 1] = geomMakeBlock(cx, cy, layerZ, w, h, thickness, tonumber(angle) or 0, colorStr, transparency, currentId)
            currentId = currentId + 1
        elseif (stype == 0 or stype == 2) and #data >= 4 then
            local x0, y0, x1, y1 = data[1], data[2], data[3], data[4]
            local cx = (x0 + x1) / 2 * scaleX
            local cy = (y0 + y1) / 2 * scaleY
            local w = math.abs(x1 - x0) * scaleX
            local h = math.abs(y1 - y0) * scaleY
            blocks[#blocks + 1] = geomMakeBlock(cx, cy, layerZ, w, h, thickness, 0, colorStr, transparency, currentId)
            currentId = currentId + 1
        elseif stype == 3 and #data >= 3 then
            local cxRaw, cyRaw, r = data[1], data[2], data[3]
            local w = r * 2 * scaleX
            local h = r * 2 * scaleY
            blocks[#blocks + 1] = geomMakeBlock(cxRaw * scaleX, cyRaw * scaleY, layerZ, w, h, thickness, 0, colorStr, transparency, currentId)
            currentId = currentId + 1
        elseif stype == 4 and #data >= 6 then
            local ptsX = {data[1], data[3], data[5]}
            local ptsY = {data[2], data[4], data[6]}
            local cx = (ptsX[1] + ptsX[2] + ptsX[3]) / 3 * scaleX
            local cy = (ptsY[1] + ptsY[2] + ptsY[3]) / 3 * scaleY
            local xMin, xMax = math.min(ptsX[1], ptsX[2], ptsX[3]), math.max(ptsX[1], ptsX[2], ptsX[3])
            local yMin, yMax = math.min(ptsY[1], ptsY[2], ptsY[3]), math.max(ptsY[1], ptsY[2], ptsY[3])
            local w = (xMax - xMin) * scaleX
            local h = (yMax - yMin) * scaleY
            blocks[#blocks + 1] = geomMakeBlock(cx, cy, layerZ, w, h, thickness, 0, colorStr, transparency, currentId)
            currentId = currentId + 1
        elseif stype == 5 and #data >= 4 then
            local x0, y0, x1, y1 = data[1], data[2], data[3], data[4]
            local lw = tonumber(data[5]) or 1
            local dx = (x1 - x0) * scaleX
            local dy = (y1 - y0) * scaleY
            local cx = (x0 + x1) / 2 * scaleX
            local cy = (y0 + y1) / 2 * scaleY
            local length = math.sqrt(dx ^ 2 + dy ^ 2)
            local angleZ = math.deg(math.atan2(-dy, dx))
            blocks[#blocks + 1] = geomMakeBlock(cx, cy, layerZ, length, lw * math.min(scaleX, scaleY), thickness, -angleZ, colorStr, transparency, currentId)
            currentId = currentId + 1
        end
    end

    if #blocks == 0 then
        return nil, nil, "Image produced no blocks"
    end


    local minY = math.huge
    for _, blk in ipairs(blocks) do
        if blk.Position then
            local nums = parseNums(blk.Position)
            if #nums >= 3 and nums[2] < minY then
                minY = nums[2]
            end
        end
    end
    if minY < 4 then
        local yShift = 4 - minY
        for _, blk in ipairs(blocks) do
            if blk.Position then
                local nums = parseNums(blk.Position)
                if #nums >= 3 then
                    nums[2] = nums[2] + yShift
                    blk.Position = string.format("%.6f, %.6f, %.6f", nums[1], nums[2], nums[3])
                end
            end
        end
    end

    return material, blocks, nil
end

local function convertGeometrizeJsonToBuild(jsonText, buildName, scale, thickness, material, targetWidth, targetLength)
    local outMaterial, blocks, err = convertGeometrizeJsonToBlocks(jsonText, scale, thickness, material, targetWidth, targetLength)
    if not outMaterial then
        return nil, err
    end
    local safeName = tostring(buildName or ""):gsub("^%s*(.-)%s*$", "%1")
    if safeName == "" then
        return nil, "Output name is empty"
    end
    ensureFolder()
    local outPath = FOLDER_PREFIX .. safeName .. ".Build"
    writeBuildJSON(outPath, outMaterial, blocks)
    return outPath, nil
end

local function trimStr(s)
    return tostring(s or ""):gsub("^%s*(.-)%s*$", "%1")
end

local function startsWithDrivePath(s)
    return s:match("^%a:[/\\]") ~= nil or s:sub(1, 2) == "\\\\"
end

local function isAbsolutePath(s)
    s = trimStr(s)
    return s:sub(1, 1) == "/" or startsWithDrivePath(s)
end

local function getFileStem(path)
    local name = tostring(path or ""):match("([^/\\]+)$") or tostring(path or "")
    return (name:gsub("%.[^%.]+$", ""))
end

local function joinPath(dir, name)
    if dir == "" then return name end
    local sep = dir:match("[/\\]$") and "" or "/"
    return dir .. sep .. name
end

local function resolveConverterPath(rawPath)
    local candidate = trimStr(rawPath)
    if candidate == "" then
        return nil, "Select a converter file"
    end
    candidate = candidate:gsub('^"(.*)"$', "%1")
    if isfile(candidate) then
        return candidate
    end
    local probes = {}
    if isAbsolutePath(candidate) then
        probes[#probes + 1] = candidate
    else
        probes[#probes + 1] = FOLDER_PREFIX .. candidate
        probes[#probes + 1] = candidate
    end
    for _, probe in ipairs(probes) do
        if isfile(probe) then
            return probe
        end
    end
    return nil, "File not found: " .. candidate
end

local function getParentDir(path)
    local cleaned = trimStr(path)
    if cleaned == "" then
        return nil
    end
    if isfolder(cleaned) then
        return cleaned
    end
    return cleaned:match("^(.*)[/\\][^/\\]+$")
end

local function rgbStr(r, g, b)
    if r > 1 or g > 1 or b > 1 then
        r, g, b = r / 255, g / 255, b / 255
    end
    return string.format("%.4f,%.4f,%.4f", math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
end

local function cfToAsuBlock(cf, sizeVec, colorStr, blockId, transparency)
    local rx, ry, rz = cf:ToEulerAnglesXYZ()
    local pos = cf.Position
    return {
        ShowShadow = true,
        CanCollide = true,
        Color = colorStr or rgbStr(1, 1, 1),
        Anchored = true,
        BoolValues = {},
        Rotation = string.format("%.6f, %.6f, %.6f", math.deg(rx), math.deg(ry), math.deg(rz)),
        Transparency = transparency or 0,
        Position = string.format("%.6f, %.6f, %.6f", pos.X, pos.Y, pos.Z),
        ID = blockId or 0,
        NumberValues = {},
        Size = string.format("%.6f, %.6f, %.6f", sizeVec.X, sizeVec.Y, sizeVec.Z),
    }
end

local function cloneJsonValue(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for k, v in pairs(value) do
        out[k] = cloneJsonValue(v)
    end
    return out
end

local ASU_MAPPED_KEYS = {

    Position = true, position = true, Pos = true, pos = true,
    Rotation = true, rotation = true, Rot = true, rot = true,
    CFrame = true, cframe = true,

    Size = true, size = true,
    Color = true, color = true, Col = true, col = true,
    Transparency = true, transparency = true,
    ShowShadow = true, showShadow = true,
    Material = true, material = true,
    Text = true, text = true,

    Anchored = true, anchored = true,
    CanCollide = true, canCollide = true,

    BoolValues = true, boolValues = true,
    NumberValues = true, numberValues = true,
    BindTable = true, bindTable = true,
    ID = true, id = true,

    SecondaryPartPosition = true, secondaryPartPosition = true,
    SecondaryPartRotation = true, secondaryPartRotation = true,
    SecCFrame = true, secCFrame = true,
    Stiffness = true, stiffness = true,
    Damping = true, damping = true,
    TargetLength = true, targetLength = true,
    MaxLength = true, maxLength = true,
    MinLength = true, minLength = true,
    Length = true, length = true,
    AngleLimit = true, angleLimit = true,
    MatchRotation = true, matchRotation = true,
    ShowConstraint = true, showConstraint = true,
    ServoTorque = true, servoTorque = true,
    ServoSpeed = true, servoSpeed = true,
    BarLength = true, barLength = true,
    WheelTorque = true, wheelTorque = true,
    MaxForce = true, maxForce = true,
    Speed = true, speed = true,
    WaitDuration = true, waitDuration = true,
    Health = true, health = true,
    ExtendLength = true, extendLength = true,
    LastDirrection = true, lastDirrection = true,
}

local function collectAsuExtras(block)
    local extras = {}
    for k, v in pairs(block) do
        if not ASU_MAPPED_KEYS[k] then
            extras[k] = cloneJsonValue(v)
        end
    end
    if next(extras) then
        return extras
    end
    return nil
end

local function mergePropertyMaps(boolValues, numberValues, extras)
    local outBool = {}
    local outNum = {}

    if type(boolValues) == "table" then
        for k, v in pairs(boolValues) do
            outBool[k] = v
        end
    end
    if type(numberValues) == "table" then
        for k, v in pairs(numberValues) do
            outNum[k] = v
        end
    end
    if type(extras) == "table" then
        for k, v in pairs(extras) do
            local vt = type(v)
            if vt == "boolean" then
                if outBool[k] == nil then
                    outBool[k] = v
                end
            elseif vt == "number" then
                if outNum[k] == nil then
                    outNum[k] = v
                end
            elseif vt == "string" then
                local lower = string.lower(v)
                if outBool[k] == nil and (lower == "true" or lower == "false") then
                    outBool[k] = lower == "true"
                elseif outNum[k] == nil then
                    local n = tonumber(v)
                    if n ~= nil then
                        outNum[k] = n
                    end
                end
            end
        end
    end

    return outBool, outNum
end

local function currentExecutorName()
    local ok, name = pcall(function()
        if identifyexecutor then
            return identifyexecutor()
        end
        if getexecutorname then
            return getexecutorname()
        end
        return ""
    end)
    if ok and name then
        return tostring(name)
    end
    return ""
end

local function pointInsideAnyButton(container, x, y)
    for _, child in pairs(container:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("ImageButton") then
            local pos = child.AbsolutePosition
            local size = child.AbsoluteSize
            if x >= pos.X and x <= pos.X + size.X and y >= pos.Y and y <= pos.Y + size.Y then
                return true
            end
        end
    end
    return false
end

compactBlockToJSON = function(b)

    local parts = {}
    parts[#parts+1] = '{"ShowShadow":'
    parts[#parts+1] = b.ShowShadow and "true" or "false"
    parts[#parts+1] = ',"CanCollide":'
    parts[#parts+1] = b.CanCollide and "true" or "false"
    parts[#parts+1] = ',"Color":"'
    parts[#parts+1] = tostring(b.Color or "1,1,1")
    parts[#parts+1] = '","Anchored":'
    parts[#parts+1] = b.Anchored and "true" or "false"
    parts[#parts+1] = ',"BoolValues":{}'
    parts[#parts+1] = ',"Rotation":"'
    parts[#parts+1] = tostring(b.Rotation or "0,0,0")
    parts[#parts+1] = '","Transparency":'
    parts[#parts+1] = tostring(b.Transparency or 0)
    parts[#parts+1] = ',"Position":"'
    parts[#parts+1] = tostring(b.Position or "0,0,0")
    parts[#parts+1] = '","ID":'
    parts[#parts+1] = tostring(b.ID or 0)
    parts[#parts+1] = ',"NumberValues":{}'
    parts[#parts+1] = ',"Size":"'
    parts[#parts+1] = tostring(b.Size or "1,1,1")
    parts[#parts+1] = '"}'
    return table.concat(parts)
end

writeBuildJSON = function(outPath, materialName, cleanBlocks)

    local parts = {}
    parts[#parts+1] = '[["'
    parts[#parts+1] = materialName
    parts[#parts+1] = '"],{"'
    parts[#parts+1] = materialName
    parts[#parts+1] = '":['
    for i, block in ipairs(cleanBlocks) do
        if i > 1 then parts[#parts+1] = ',' end
        parts[#parts+1] = compactBlockToJSON(block)
    end
    parts[#parts+1] = ']}]'
    writefile(outPath, table.concat(parts))
end

local function writeConvertedBuild(buildName, material, blocks)
    local safeName = trimStr(buildName)
    if safeName == "" then
        return nil, "Output name is empty"
    end
    if type(blocks) ~= "table" or #blocks == 0 then
        return nil, "Nothing to convert"
    end
    local cleanBlocks = {}
    local seen = {}
    for _, block in ipairs(blocks) do
        if type(block) == "table" then
            local key = table.concat({
                tostring(block.Position or ""),
                tostring(block.Rotation or ""),
                tostring(block.Size or ""),
                tostring(block.Color or ""),
                tostring(block.Transparency or 0),
                tostring(block.Material or material or ""),
            }, "|")
            if not seen[key] then
                seen[key] = true
                cleanBlocks[#cleanBlocks + 1] = block
            end
        end
    end
    if #cleanBlocks == 0 then
        return nil, "Nothing to convert"
    end
    ensureFolder()
    local outPath = FOLDER_PREFIX .. safeName .. ".Build"
    local materialName = tostring(material or "PlasticBlock")
    if materialName == "Auto" then
        local materials = {}
        local groups = {}
        for _, block in ipairs(cleanBlocks) do
            local blockMaterial = tostring(block.Material or "PlasticBlock")
            if not groups[blockMaterial] then
                groups[blockMaterial] = {}
                materials[#materials + 1] = blockMaterial
            end
            block.Material = nil
            groups[blockMaterial][#groups[blockMaterial] + 1] = block
        end
        table.sort(materials, function(a, b) return a:lower() < b:lower() end)

        local mParts = {}
        mParts[#mParts+1] = '['

        mParts[#mParts+1] = '['
        for mi, m in ipairs(materials) do
            if mi > 1 then mParts[#mParts+1] = ',' end
            mParts[#mParts+1] = '"' .. m .. '"'
        end
        mParts[#mParts+1] = '],'

        mParts[#mParts+1] = '{'
        for gi, m in ipairs(materials) do
            if gi > 1 then mParts[#mParts+1] = ',' end
            mParts[#mParts+1] = '"' .. m .. '":['
            local gBlocks = groups[m]
            for bi, block in ipairs(gBlocks) do
                if bi > 1 then mParts[#mParts+1] = ',' end
                mParts[#mParts+1] = compactBlockToJSON(block)
            end
            mParts[#mParts+1] = ']'
        end
        mParts[#mParts+1] = '}]'
        writefile(outPath, table.concat(mParts))
    else
        for _, block in ipairs(cleanBlocks) do block.Material = nil end
        writeBuildJSON(outPath, materialName, cleanBlocks)
    end
    return outPath, nil
end

local convertMinecraftSchematicToBlocks
local convertMinecraftSchematicToBuild
local convertObjToBlocks
local convertObjToBuild
do
local function bytesToString(bytes)
    local chunks = {}
    for i = 1, #bytes, 4096 do
        local chars = {}
        for j = i, math.min(i + 4095, #bytes) do
            chars[#chars + 1] = string.char(bytes[j])
        end
        chunks[#chunks + 1] = table.concat(chars)
    end
    return table.concat(chunks)
end

local function gzNoEof(value)
    if value == nil then
        error("Unexpected end of gzip stream", 0)
    end
    return value
end

local function gzHasBit(bits, mask)
    return bits % (mask + mask) >= mask
end

local function gzMakeOutputState(writer)
    return {
        outbs = writer,
        window = {},
        windowPos = 1,
    }
end

local function gzOutput(outState, byte)
    outState.outbs(byte)
    outState.window[outState.windowPos] = byte
    outState.windowPos = outState.windowPos % 32768 + 1
end

local function gzBitstreamFromString(data)
    local index = 1
    local bufByte = 0
    local bufBits = 0
    local stream = {}

    function stream:nbitsLeftInByte()
        return bufBits
    end

    function stream:read(nbits)
        nbits = nbits or 1
        while bufBits < nbits do
            if index > #data then
                return nil
            end
            local byte = string.byte(data, index)
            index = index + 1
            bufByte = bufByte + bit.lshift(byte, bufBits)
            bufBits = bufBits + 8
        end
        local bitsOut
        if nbits == 0 then
            bitsOut = 0
        elseif nbits == 32 then
            bitsOut = bufByte
            bufByte = 0
        else
            bitsOut = bit.band(bufByte, bit.rshift(0xffffffff, 32 - nbits))
            bufByte = bit.rshift(bufByte, nbits)
        end
        bufBits = bufBits - nbits
        return bitsOut
    end

    return stream
end

local function gzHuffmanTable(init, isFull)
    local entries = {}
    if isFull then
        for value, nbits in pairs(init) do
            if nbits and nbits ~= 0 then
                entries[#entries + 1] = {value = value, nbits = nbits}
            end
        end
    else
        for i = 1, #init - 2, 2 do
            local firstVal, nbits, nextVal = init[i], init[i + 1], init[i + 2]
            if nbits and nbits ~= 0 then
                for value = firstVal, nextVal - 1 do
                    entries[#entries + 1] = {value = value, nbits = nbits}
                end
            end
        end
    end
    table.sort(entries, function(a, b)
        return a.nbits == b.nbits and a.value < b.value or a.nbits < b.nbits
    end)

    local code = 1
    local currentBits = 0
    for _, entry in ipairs(entries) do
        if entry.nbits ~= currentBits then
            code = code * 2^(entry.nbits - currentBits)
            currentBits = entry.nbits
        end
        entry.code = code
        code = code + 1
    end

    local minBits = math.huge
    local lookup = {}
    for _, entry in ipairs(entries) do
        minBits = math.min(minBits, entry.nbits)
        lookup[entry.code] = entry.value
    end
    if minBits == math.huge then
        error("Invalid Huffman table", 0)
    end

    local firstCodeCache = {}
    local function msb(bitsValue, nbits)
        local result = 0
        for _ = 1, nbits do
            result = bit.lshift(result, 1) + bit.band(bitsValue, 1)
            bitsValue = bit.rshift(bitsValue, 1)
        end
        return result
    end

    local function firstCode(bitsValue)
        local cached = firstCodeCache[bitsValue]
        if cached == nil then
            cached = 2^minBits + msb(bitsValue, minBits)
            firstCodeCache[bitsValue] = cached
        end
        return cached
    end

    local tableObj = {}
    function tableObj:read(stream)
        local curCode = 1
        local nbits = 0
        while true do
            if nbits == 0 then
                curCode = firstCode(gzNoEof(stream:read(minBits)))
                nbits = minBits
            else
                local nextBit = gzNoEof(stream:read(1))
                nbits = nbits + 1
                curCode = curCode * 2 + nextBit
            end
            local value = lookup[curCode]
            if value ~= nil then
                return value
            end
        end
    end

    return tableObj
end

local function gzParseHeader(stream)
    local FLG_FHCRC = 2^1
    local FLG_FEXTRA = 2^2
    local FLG_FNAME = 2^3
    local FLG_FCOMMENT = 2^4

    local id1 = stream:read(8)
    local id2 = stream:read(8)
    if id1 ~= 31 or id2 ~= 139 then
        error("Not a gzip stream", 0)
    end
    local method = gzNoEof(stream:read(8))
    local flags = gzNoEof(stream:read(8))
    gzNoEof(stream:read(32))
    gzNoEof(stream:read(8))
    gzNoEof(stream:read(8))

    if method ~= 8 then
        error("Unsupported gzip method", 0)
    end

    if gzHasBit(flags, FLG_FEXTRA) then
        local xlen = gzNoEof(stream:read(16))
        for _ = 1, xlen do
            gzNoEof(stream:read(8))
        end
    end

    local function skipZString()
        repeat
            local byte = gzNoEof(stream:read(8))
        until byte == 0
    end

    if gzHasBit(flags, FLG_FNAME) then
        skipZString()
    end
    if gzHasBit(flags, FLG_FCOMMENT) then
        skipZString()
    end
    if gzHasBit(flags, FLG_FHCRC) then
        gzNoEof(stream:read(16))
    end
end

local function gzParseHuffmanTables(stream)
    local hlit = stream:read(5)
    local hdist = stream:read(5)
    local hclen = gzNoEof(stream:read(4))

    local codeLenInit = {}
    local codeLenOrder = {16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15}
    for i = 1, hclen + 4 do
        codeLenInit[codeLenOrder[i]] = stream:read(3)
    end
    local codeLenTable = gzHuffmanTable(codeLenInit, true)

    local function decode(count)
        local init = {}
        local nbits = 0
        local value = 0
        while value < count do
            local codeLen = codeLenTable:read(stream)
            local repeatCount
            if codeLen <= 15 then
                repeatCount = 1
                nbits = codeLen
            elseif codeLen == 16 then
                repeatCount = 3 + gzNoEof(stream:read(2))
            elseif codeLen == 17 then
                repeatCount = 3 + gzNoEof(stream:read(3))
                nbits = 0
            elseif codeLen == 18 then
                repeatCount = 11 + gzNoEof(stream:read(7))
                nbits = 0
            else
                error("Broken dynamic Huffman table", 0)
            end
            for _ = 1, repeatCount do
                init[value] = nbits
                value = value + 1
            end
        end
        return gzHuffmanTable(init, true)
    end

    return decode(hlit + 257), decode(hdist + 1)
end

local gzLenBase, gzLenExtra, gzDistBase, gzDistExtra
local function gzParseCompressedItem(stream, outState, litTable, distTable)
    local value = litTable:read(stream)
    if value < 256 then
        gzOutput(outState, value)
        return false
    end
    if value == 256 then
        return true
    end

    if not gzLenBase then
        gzLenBase = {[257] = 3}
        local step = 1
        for i = 258, 285, 4 do
            for j = i, i + 3 do
                gzLenBase[j] = gzLenBase[j - 1] + step
            end
            if i ~= 258 then
                step = step * 2
            end
        end
        gzLenBase[285] = 258
    end
    if not gzLenExtra then
        gzLenExtra = {}
        for i = 257, 285 do
            local delta = math.max(i - 261, 0)
            gzLenExtra[i] = bit.rshift(delta, 2)
        end
        gzLenExtra[285] = 0
    end

    local runLength = gzLenBase[value] + (stream:read(gzLenExtra[value]) or 0)

    if not gzDistBase then
        gzDistBase = {[0] = 1}
        local step = 1
        for i = 1, 29, 2 do
            for j = i, i + 1 do
                gzDistBase[j] = gzDistBase[j - 1] + step
            end
            if i ~= 1 then
                step = step * 2
            end
        end
    end
    if not gzDistExtra then
        gzDistExtra = {}
        for i = 0, 29 do
            local delta = math.max(i - 2, 0)
            gzDistExtra[i] = bit.rshift(delta, 1)
        end
    end

    local distValue = distTable:read(stream)
    local distance = gzDistBase[distValue] + (stream:read(gzDistExtra[distValue]) or 0)
    for _ = 1, runLength do
        local pos = (outState.windowPos - 1 - distance) % 32768 + 1
        local prev = outState.window[pos]
        if prev == nil then
            error("Invalid distance in gzip stream", 0)
        end
        gzOutput(outState, prev)
    end
    return false
end

local function gzParseBlock(stream, outState)
    local isFinal = stream:read(1)
    local blockType = stream:read(2)
    if isFinal == nil or blockType == nil then
        error("Unexpected end of deflate stream", 0)
    end

    if blockType == 0 then
        stream:read(stream:nbitsLeftInByte())
        local length = gzNoEof(stream:read(16))
        local nlen = gzNoEof(stream:read(16))
        if bit.band(bit.bnot(length), 0xFFFF) ~= nlen then
            error("Stored block length mismatch", 0)
        end
        for _ = 1, length do
            gzOutput(outState, gzNoEof(stream:read(8)))
        end
    elseif blockType == 1 or blockType == 2 then
        local litTable, distTable
        if blockType == 2 then
            litTable, distTable = gzParseHuffmanTables(stream)
        else
            litTable = gzHuffmanTable({0, 8, 144, 9, 256, 7, 280, 8, 288, nil}, false)
            distTable = gzHuffmanTable({0, 5, 32, nil}, false)
        end
        repeat
        until gzParseCompressedItem(stream, outState, litTable, distTable)
    else
        error("Unsupported deflate block type", 0)
    end

    return isFinal ~= 0
end

local function gunzipString(data)
    if type(data) ~= "string" or #data < 18 then
        return nil, "Gzip file is too small"
    end
    if string.byte(data, 1) ~= 0x1F or string.byte(data, 2) ~= 0x8B then
        return nil, "Not a gzip stream"
    end
    local outputBytes = {}
    local ok, err = pcall(function()
        local stream = gzBitstreamFromString(data)
        gzParseHeader(stream)
        local outState = gzMakeOutputState(function(byte)
            outputBytes[#outputBytes + 1] = byte
        end)
        repeat
        until gzParseBlock(stream, outState)
    end)
    if not ok then
        return nil, tostring(err)
    end
    return bytesToString(outputBytes), nil
end

local function decodeMaybeGzip(data)
    if type(data) ~= "string" then
        return nil, "Expected binary string"
    end
    if #data >= 2 and string.byte(data, 1) == 0x1F and string.byte(data, 2) == 0x8B then
        return gunzipString(data)
    end
    return data, nil
end

local function makeNbtReader(data)
    local r = {data = data, pos = 1}

    function r:u8()
        local b = string.byte(self.data, self.pos)
        self.pos = self.pos + 1
        return b or 0
    end

    function r:s8()
        local v = self:u8()
        return v >= 128 and (v - 256) or v
    end

    function r:u16()
        local b1 = self:u8()
        local b2 = self:u8()
        return b1 * 256 + b2
    end

    function r:s16()
        local v = self:u16()
        return v >= 32768 and (v - 65536) or v
    end

    function r:u32()
        local b1 = self:u8()
        local b2 = self:u8()
        local b3 = self:u8()
        local b4 = self:u8()
        return (((b1 * 256) + b2) * 256 + b3) * 256 + b4
    end

    function r:s32()
        local v = self:u32()
        return v >= 2147483648 and (v - 4294967296) or v
    end

    function r:float32()
        local v = self:u32()
        if v == 0 then return 0 end
        local sign = bit.band(v, 0x80000000) ~= 0 and -1 or 1
        local exp = bit.band(bit.rshift(v, 23), 0xFF)
        local mant = bit.band(v, 0x7FFFFF)
        if exp == 0 then
            return sign * (mant / 8388608) * 2^-126
        end
        if exp == 255 then
            return sign * math.huge
        end
        return sign * (1 + mant / 8388608) * 2^(exp - 127)
    end

    function r:float64()
        local hi = self:u32()
        local lo = self:u32()
        local sign = bit.band(hi, 0x80000000) ~= 0 and -1 or 1
        local exp = bit.band(bit.rshift(hi, 20), 0x7FF)
        local mantHi = bit.band(hi, 0xFFFFF)
        local mant = mantHi * 4294967296 + lo
        if exp == 0 then
            return sign * (mant / 4503599627370496) * 2^-1022
        end
        if exp == 2047 then
            return sign * math.huge
        end
        return sign * (1 + mant / 4503599627370496) * 2^(exp - 1023)
    end

    function r:str()
        local len = self:u16()
        local s = self.data:sub(self.pos, self.pos + len - 1)
        self.pos = self.pos + len
        return s
    end

    return r
end

local function parseNbtPayload(reader, tagType)
    if tagType == 1 then
        return reader:s8()
    elseif tagType == 2 then
        return reader:s16()
    elseif tagType == 3 then
        return reader:s32()
    elseif tagType == 4 then
        local hi = reader:u32()
        local lo = reader:u32()
        return {hi = hi, lo = lo}
    elseif tagType == 5 then
        return reader:float32()
    elseif tagType == 6 then
        return reader:float64()
    elseif tagType == 7 then
        local len = reader:s32()
        local arr = {}
        for i = 1, len do
            arr[i] = reader:u8()
        end
        return arr
    elseif tagType == 8 then
        return reader:str()
    elseif tagType == 9 then
        local childType = reader:u8()
        local len = reader:s32()
        local arr = {}
        for i = 1, len do
            arr[i] = parseNbtPayload(reader, childType)
        end
        return arr
    elseif tagType == 10 then
        local out = {}
        while true do
            local childType = reader:u8()
            if childType == 0 then
                break
            end
            local name = reader:str()
            out[name] = parseNbtPayload(reader, childType)
        end
        return out
    elseif tagType == 11 then
        local len = reader:s32()
        local arr = {}
        for i = 1, len do
            arr[i] = reader:s32()
        end
        return arr
    elseif tagType == 12 then
        local len = reader:s32()
        local arr = {}
        for i = 1, len do
            arr[i] = {hi = reader:u32(), lo = reader:u32()}
        end
        return arr
    end
    return nil
end

local function parseNbt(data)
    local reader = makeNbtReader(data)
    local rootType = reader:u8()
    if rootType ~= 10 then
        return nil, "NBT root is not a compound"
    end
    local _ = reader:str()
    return parseNbtPayload(reader, 10), nil
end

local MC_DYE_COLORS = {
    white = rgbStr(249, 255, 254),
    orange = rgbStr(249, 128, 29),
    magenta = rgbStr(199, 78, 189),
    light_blue = rgbStr(58, 179, 218),
    yellow = rgbStr(254, 216, 61),
    lime = rgbStr(128, 199, 31),
    pink = rgbStr(243, 139, 170),
    gray = rgbStr(71, 79, 82),
    light_gray = rgbStr(157, 157, 151),
    cyan = rgbStr(22, 156, 156),
    purple = rgbStr(137, 50, 184),
    blue = rgbStr(60, 68, 170),
    brown = rgbStr(131, 84, 50),
    green = rgbStr(94, 124, 22),
    red = rgbStr(176, 46, 38),
    black = rgbStr(29, 29, 33),
}

local DYE_ORDER = {
    "light_blue", "light_gray", "magenta", "orange", "yellow", "purple", "brown",
    "white", "black", "gray", "lime", "cyan", "blue", "green", "pink", "red"
}

local function mcBlockStateToColor(blockState)
    local state = tostring(blockState or ""):lower()
    local base = state:match("^[^%[]+") or state
    if base == "" then return rgbStr(190, 190, 190) end
    if base == "minecraft:air" or base:find("cave_air", 1, true) or base:find("void_air", 1, true) then
        return nil
    end
    for _, dye in ipairs(DYE_ORDER) do
        if base:find(dye, 1, true) then
            return MC_DYE_COLORS[dye]
        end
    end
    if base:find("water", 1, true) or base:find("ice", 1, true) then return rgbStr(64, 120, 255) end
    if base:find("lava", 1, true) or base:find("magma", 1, true) then return rgbStr(255, 111, 0) end
    if base:find("grass", 1, true) or base:find("fern", 1, true) or base:find("leaf", 1, true) or base:find("vine", 1, true)
        or base:find("moss", 1, true) or base:find("bush", 1, true) or base:find("crop", 1, true)
        or base:find("beetroot", 1, true) or base:find("bamboo", 1, true) then
        return rgbStr(88, 148, 74)
    end
    if base:find("sand", 1, true) or base:find("end_stone", 1, true) then return rgbStr(219, 211, 160) end
    if base:find("dirt", 1, true) or base:find("mud", 1, true) or base:find("farmland", 1, true) or base:find("root", 1, true) then
        return rgbStr(134, 96, 67)
    end
    if base:find("log", 1, true) or base:find("plank", 1, true) or base:find("wood", 1, true) or base:find("slab", 1, true)
        or base:find("fence", 1, true) or base:find("trapdoor", 1, true) or base:find("ladder", 1, true)
        or base:find("campfire", 1, true) or base:find("barrel", 1, true) then
        return rgbStr(151, 109, 77)
    end
    if base:find("brick", 1, true) or base:find("nether", 1, true) or base:find("terracotta", 1, true) then
        return rgbStr(153, 84, 72)
    end
    if base:find("glass", 1, true) then return rgbStr(190, 220, 235) end
    if base:find("gold", 1, true) then return rgbStr(249, 236, 78) end
    if base:find("diamond", 1, true) or base:find("prismarine", 1, true) then return rgbStr(92, 219, 213) end
    if base:find("emerald", 1, true) then return rgbStr(72, 186, 88) end
    if base:find("copper", 1, true) then return rgbStr(193, 108, 74) end
    if base:find("quartz", 1, true) or base:find("snow", 1, true) then return rgbStr(238, 238, 238) end
    if base:find("obsidian", 1, true) or base:find("deepslate", 1, true) or base:find("blackstone", 1, true) then
        return rgbStr(55, 52, 66)
    end
    if base:find("stone", 1, true) or base:find("cobble", 1, true) or base:find("andesite", 1, true)
        or base:find("diorite", 1, true) or base:find("granite", 1, true) or base:find("ore", 1, true)
        or base:find("iron", 1, true) then
        return rgbStr(137, 137, 137)
    end
    return rgbStr(185, 185, 185)
end

local LEGACY_WOOL_BY_DATA = {
    [0] = "minecraft:white_wool", [1] = "minecraft:orange_wool", [2] = "minecraft:magenta_wool", [3] = "minecraft:light_blue_wool",
    [4] = "minecraft:yellow_wool", [5] = "minecraft:lime_wool", [6] = "minecraft:pink_wool", [7] = "minecraft:gray_wool",
    [8] = "minecraft:light_gray_wool", [9] = "minecraft:cyan_wool", [10] = "minecraft:purple_wool", [11] = "minecraft:blue_wool",
    [12] = "minecraft:brown_wool", [13] = "minecraft:green_wool", [14] = "minecraft:red_wool", [15] = "minecraft:black_wool",
}

local LEGACY_GLASS_BY_DATA = {
    [0] = "minecraft:white_stained_glass", [1] = "minecraft:orange_stained_glass", [2] = "minecraft:magenta_stained_glass", [3] = "minecraft:light_blue_stained_glass",
    [4] = "minecraft:yellow_stained_glass", [5] = "minecraft:lime_stained_glass", [6] = "minecraft:pink_stained_glass", [7] = "minecraft:gray_stained_glass",
    [8] = "minecraft:light_gray_stained_glass", [9] = "minecraft:cyan_stained_glass", [10] = "minecraft:purple_stained_glass", [11] = "minecraft:blue_stained_glass",
    [12] = "minecraft:brown_stained_glass", [13] = "minecraft:green_stained_glass", [14] = "minecraft:red_stained_glass", [15] = "minecraft:black_stained_glass",
}

local LEGACY_CONCRETE_BY_DATA = {
    [0] = "minecraft:white_concrete", [1] = "minecraft:orange_concrete", [2] = "minecraft:magenta_concrete", [3] = "minecraft:light_blue_concrete",
    [4] = "minecraft:yellow_concrete", [5] = "minecraft:lime_concrete", [6] = "minecraft:pink_concrete", [7] = "minecraft:gray_concrete",
    [8] = "minecraft:light_gray_concrete", [9] = "minecraft:cyan_concrete", [10] = "minecraft:purple_concrete", [11] = "minecraft:blue_concrete",
    [12] = "minecraft:brown_concrete", [13] = "minecraft:green_concrete", [14] = "minecraft:red_concrete", [15] = "minecraft:black_concrete",
}

local function legacyIdToState(blockId, dataValue)
    local dv = tonumber(dataValue) or 0
    local simple = {
        [0] = "minecraft:air",
        [1] = "minecraft:stone",
        [2] = "minecraft:grass_block",
        [3] = "minecraft:dirt",
        [4] = "minecraft:cobblestone",
        [12] = "minecraft:sand",
        [13] = "minecraft:gravel",
        [17] = "minecraft:oak_log",
        [18] = "minecraft:oak_leaves",
        [20] = "minecraft:glass",
        [24] = "minecraft:sandstone",
        [41] = "minecraft:gold_block",
        [42] = "minecraft:iron_block",
        [45] = "minecraft:bricks",
        [48] = "minecraft:mossy_cobblestone",
        [49] = "minecraft:obsidian",
        [57] = "minecraft:diamond_block",
        [79] = "minecraft:ice",
        [80] = "minecraft:snow_block",
        [82] = "minecraft:clay",
        [87] = "minecraft:netherrack",
        [89] = "minecraft:glowstone",
        [98] = "minecraft:stone_bricks",
        [112] = "minecraft:nether_bricks",
        [121] = "minecraft:end_stone",
        [133] = "minecraft:emerald_block",
        [155] = "minecraft:quartz_block",
        [159] = "minecraft:orange_terracotta",
        [168] = "minecraft:prismarine",
        [172] = "minecraft:terracotta",
        [173] = "minecraft:coal_block",
        [174] = "minecraft:packed_ice",
        [179] = "minecraft:red_sandstone",
    }
    if blockId == 5 then
        local kinds = {"oak_planks", "spruce_planks", "birch_planks", "jungle_planks", "acacia_planks", "dark_oak_planks"}
        return "minecraft:" .. (kinds[(dv % #kinds) + 1] or "oak_planks")
    end
    if blockId == 35 then return LEGACY_WOOL_BY_DATA[dv] or "minecraft:white_wool" end
    if blockId == 95 or blockId == 160 then return LEGACY_GLASS_BY_DATA[dv] or "minecraft:white_stained_glass" end
    if blockId == 251 or blockId == 252 then return LEGACY_CONCRETE_BY_DATA[dv] or "minecraft:white_concrete" end
    return simple[blockId] or "minecraft:stone"
end

local function greedyMergeVoxels(voxels)
    if #voxels == 0 then return {} end
    table.sort(voxels, function(a, b)
        if a.y ~= b.y then return a.y < b.y end
        if a.z ~= b.z then return a.z < b.z end
        return a.x < b.x
    end)

    local cellMap = {}
    local used = {}
    for _, v in ipairs(voxels) do
        cellMap[v.x .. "," .. v.y .. "," .. v.z] = v
    end

    local function sameColor(x, y, z, color)
        local key = x .. "," .. y .. "," .. z
        local v = cellMap[key]
        return v and not used[key] and v.color == color
    end

    local boxes = {}
    for _, v in ipairs(voxels) do
        local key = v.x .. "," .. v.y .. "," .. v.z
        if not used[key] then
            local color = v.color
            local x2, y2, z2 = v.x, v.y, v.z
            while sameColor(x2 + 1, v.y, v.z, color) do
                x2 = x2 + 1
            end
            local canGrowY = true
            while canGrowY do
                for x = v.x, x2 do
                    if not sameColor(x, y2 + 1, v.z, color) then
                        canGrowY = false
                        break
                    end
                end
                if canGrowY then
                    y2 = y2 + 1
                end
            end
            local canGrowZ = true
            while canGrowZ do
                for y = v.y, y2 do
                    for x = v.x, x2 do
                        if not sameColor(x, y, z2 + 1, color) then
                            canGrowZ = false
                            break
                        end
                    end
                    if not canGrowZ then break end
                end
                if canGrowZ then
                    z2 = z2 + 1
                end
            end
            for z = v.z, z2 do
                for y = v.y, y2 do
                    for x = v.x, x2 do
                        used[x .. "," .. y .. "," .. z] = true
                    end
                end
            end
            boxes[#boxes + 1] = {x1 = v.x, y1 = v.y, z1 = v.z, x2 = x2, y2 = y2, z2 = z2, color = color}
        end
    end
    return boxes
end

local function decodePaletteVarInts(bytes, expectedCount)
    local values = {}
    local value = 0
    local shift = 0
    for _, b in ipairs(bytes or {}) do
        value = value + bit.lshift(bit.band(b, 0x7F), shift)
        if bit.band(b, 0x80) == 0 then
            values[#values + 1] = value
            value = 0
            shift = 0
            if expectedCount and #values >= expectedCount then
                break
            end
        else
            shift = shift + 7
        end
    end
    return values
end

local function buildSchemVoxels(root)
    local width = tonumber(root.Width) or 0
    local height = tonumber(root.Height) or 0
    local length = tonumber(root.Length) or 0
    local palette = root.Palette
    local rawData = root.BlockData or root.Blocks
    if width <= 0 or height <= 0 or length <= 0 then
        return nil, "Bad schematic size"
    end
    if type(palette) ~= "table" or type(rawData) ~= "table" then
        return nil, "Palette or block data missing"
    end
    local reversePalette = {}
    for state, id in pairs(palette) do
        reversePalette[tonumber(id) or 0] = state
    end
    local total = width * height * length
    local ids = decodePaletteVarInts(rawData, total)
    if #ids < total then
        return nil, "Schematic block data is truncated"
    end
    local voxels = {}
    local idx = 1
    for y = 0, height - 1 do
        for z = 0, length - 1 do
            for x = 0, width - 1 do
                local state = reversePalette[ids[idx] or 0] or "minecraft:air"
                idx = idx + 1
                local color = mcBlockStateToColor(state)
                if color then
                    voxels[#voxels + 1] = {x = x, y = y, z = z, color = color}
                end
            end
        end
    end
    return {width = width, height = height, length = length, voxels = voxels}
end

local function buildLegacySchematicVoxels(root)
    local width = tonumber(root.Width) or 0
    local height = tonumber(root.Height) or 0
    local length = tonumber(root.Length) or 0
    local blocks = root.Blocks
    local data = root.Data
    local addBlocks = root.AddBlocks
    if width <= 0 or height <= 0 or length <= 0 then
        return nil, "Bad legacy schematic size"
    end
    if type(blocks) ~= "table" or type(data) ~= "table" then
        return nil, "Legacy block arrays missing"
    end
    local total = width * height * length
    local voxels = {}
    for i = 0, total - 1 do
        local baseId = blocks[i + 1] or 0
        local blockId = baseId
        if type(addBlocks) == "table" then
            local packed = addBlocks[math.floor(i / 2) + 1] or 0
            local high = (i % 2 == 0) and bit.band(packed, 0x0F) or bit.rshift(packed, 4)
            blockId = baseId + high * 256
        end
        local dv = data[i + 1] or 0
        local state = legacyIdToState(blockId, dv)
        local color = mcBlockStateToColor(state)
        if color then
            local x = i % width
            local z = math.floor(i / width) % length
            local y = math.floor(i / (width * length))
            voxels[#voxels + 1] = {x = x, y = y, z = z, color = color}
        end
    end
    return {width = width, height = height, length = length, voxels = voxels}
end

convertMinecraftSchematicToBlocks = function(filePath, scale, material)
    local raw = readfile(filePath)
    local nbtRaw, zipErr = decodeMaybeGzip(raw)
    if not nbtRaw then
        return nil, nil, zipErr
    end
    local root, nbtErr = parseNbt(nbtRaw)
    if not root then
        return nil, nil, nbtErr
    end
    if type(root.Schematic) == "table" then
        root = root.Schematic
    end
    scale = tonumber(scale) or 1
    material = tostring(material or "PlasticBlock")
    if scale <= 0 then
        return nil, nil, "Scale must be > 0"
    end

    local data, err
    if type(root.Palette) == "table" then
        data, err = buildSchemVoxels(root)
    else
        data, err = buildLegacySchematicVoxels(root)
    end
    if not data then
        return nil, nil, err
    end

    local boxes = greedyMergeVoxels(data.voxels)
    local blocks = {}
    for i, box in ipairs(boxes) do
        local sizeVec = Vector3.new(
            (box.x2 - box.x1 + 1) * scale,
            (box.y2 - box.y1 + 1) * scale,
            (box.z2 - box.z1 + 1) * scale
        )
        local center = Vector3.new(
            ((box.x1 + box.x2 + 1) / 2 - data.width / 2) * scale,
            ((box.y1 + box.y2 + 1) / 2) * scale,
            ((box.z1 + box.z2 + 1) / 2 - data.length / 2) * scale
        )
        blocks[#blocks + 1] = cfToAsuBlock(CFrame.new(center), sizeVec, box.color, i, 0)
    end
    if #blocks == 0 then
        return nil, nil, "Schematic produced no blocks"
    end
    return material, blocks, nil
end

convertMinecraftSchematicToBuild = function(filePath, buildName, scale, material)
    local outMaterial, blocks, err = convertMinecraftSchematicToBlocks(filePath, scale, material)
    if not outMaterial then
        return nil, err
    end
    return writeConvertedBuild(buildName, outMaterial, blocks)
end

local function parseObjData(text, filePath)
    local materialColors = {}
    local vertices = {}
    local faces = {}
    for line in text:gmatch("[^\r\n]+") do
        local tag, rest = line:match("^%s*(%S+)%s*(.-)%s*$")
        if tag == "v" then
            local nums = parseNums(rest)
            if #nums >= 3 then
                local entry = {pos = Vector3.new(nums[1], nums[2], nums[3])}
                if #nums >= 6 then
                    entry.color = {nums[4], nums[5], nums[6]}
                end
                vertices[#vertices + 1] = entry
            end
        elseif tag == "f" then
            local face = {}
            for token in rest:gmatch("%S+") do
                local idxToken = token:match("([^/]+)")
                local idx = tonumber(idxToken)
                if idx then
                    if idx < 0 then
                        idx = #vertices + idx + 1
                    end
                    if vertices[idx] then
                        face[#face + 1] = idx
                    end
                end
            end
            if #face >= 3 then
                faces[#faces + 1] = {indices = face}
            end
        end
    end
    return {vertices = vertices, faces = faces, materialColors = materialColors}
end

local function chooseFaceColor(face, vertices, faceMaterial, materialColors)
    if faceMaterial and materialColors[faceMaterial] then
        return materialColors[faceMaterial]
    end
    local rs, gs, bs, count = 0, 0, 0, 0
    for _, idx in ipairs(face) do
        local v = vertices[idx]
        if v and v.color then
            rs = rs + v.color[1]
            gs = gs + v.color[2]
            bs = bs + v.color[3]
            count = count + 1
        end
    end
    if count > 0 then
        return rgbStr(rs / count, gs / count, bs / count)
    end
    return rgbStr(220, 220, 220)
end

local function centerPoints(points)
    local minV = Vector3.new(math.huge, math.huge, math.huge)
    local maxV = Vector3.new(-math.huge, -math.huge, -math.huge)
    for _, p in ipairs(points) do
        minV = Vector3.new(math.min(minV.X, p.X), math.min(minV.Y, p.Y), math.min(minV.Z, p.Z))
        maxV = Vector3.new(math.max(maxV.X, p.X), math.max(maxV.Y, p.Y), math.max(maxV.Z, p.Z))
    end
    local center = (minV + maxV) * 0.5
    local shifted = {}
    for i, p in ipairs(points) do
        shifted[i] = p - center
    end
    return shifted, center
end

local function makeFacePanel(points, scale, thickness, colorStr, blockId)
    if #points < 3 then
        return nil
    end
    local centered, baseCenter = centerPoints(points)
    local scaled = {}
    for i, p in ipairs(centered) do
        scaled[i] = Vector3.new(p.X * scale, p.Y * scale, p.Z * scale)
    end

    local normal = nil
    for i = 2, #scaled - 1 do
        local cross = (scaled[i] - scaled[1]):Cross(scaled[i + 1] - scaled[1])
        if cross.Magnitude > 1e-9 then
            normal = cross.Unit
            break
        end
    end
    if not normal then
        return nil
    end

    local longest = nil
    local bestDist = 0
    for i = 1, #scaled do
        for j = i + 1, #scaled do
            local d = (scaled[j] - scaled[i]).Magnitude
            if d > bestDist then
                bestDist = d
                longest = scaled[j] - scaled[i]
            end
        end
    end
    if not longest or longest.Magnitude < 1e-5 then
        return nil
    end

    local axisX = longest - normal * longest:Dot(normal)
    if axisX.Magnitude < 1e-5 then
        axisX = normal:Cross(Vector3.new(0, 1, 0))
        if axisX.Magnitude < 1e-5 then
            axisX = normal:Cross(Vector3.new(1, 0, 0))
        end
    end
    axisX = axisX.Unit
    local axisY = normal:Cross(axisX)
    if axisY.Magnitude < 1e-5 then
        return nil
    end
    axisY = axisY.Unit

    local minU, minV = math.huge, math.huge
    local maxU, maxV = -math.huge, -math.huge
    local center = Vector3.zero
    for _, p in ipairs(scaled) do
        center = center + p
    end
    center = center / #scaled
    for _, p in ipairs(scaled) do
        local rel = p - center
        local u = rel:Dot(axisX)
        local v = rel:Dot(axisY)
        minU = math.min(minU, u)
        maxU = math.max(maxU, u)
        minV = math.min(minV, v)
        maxV = math.max(maxV, v)
    end

    local width = math.max(0.02, maxU - minU)
    local height = math.max(0.02, maxV - minV)
    local faceCenter = (baseCenter * scale) + center + axisX * ((minU + maxU) * 0.5) + axisY * ((minV + maxV) * 0.5)
    local cf = CFrame.fromMatrix(faceCenter, axisX, axisY, normal)
    local rx, ry, rz = cf:ToEulerAnglesXYZ()
    rx = math.rad(snapAngle90(math.deg(rx)))
    ry = math.rad(snapAngle90(math.deg(ry)))
    rz = math.rad(snapAngle90(math.deg(rz)))
    cf = CFrame.new(faceCenter) * CFrame.Angles(rx, ry, rz)
    return cfToAsuBlock(cf, Vector3.new(width, height, thickness), colorStr, blockId, 0)
end

local function makeFacePanelCentered(points, thickness, colorStr, blockId)

    if #points < 3 then
        return nil
    end

    local normal = nil
    for i = 2, #points - 1 do
        local cross = (points[i] - points[1]):Cross(points[i + 1] - points[1])
        if cross.Magnitude > 1e-9 then
            normal = cross.Unit
            break
        end
    end
    if not normal then
        return nil
    end

    local longest = nil
    local bestDist = 0
    for i = 1, #points do
        for j = i + 1, #points do
            local d = (points[j] - points[i]).Magnitude
            if d > bestDist then
                bestDist = d
                longest = points[j] - points[i]
            end
        end
    end
    if not longest or longest.Magnitude < 1e-5 then
        return nil
    end

    local axisX = longest - normal * longest:Dot(normal)
    if axisX.Magnitude < 1e-5 then
        axisX = normal:Cross(Vector3.new(0, 1, 0))
        if axisX.Magnitude < 1e-5 then
            axisX = normal:Cross(Vector3.new(1, 0, 0))
        end
    end
    axisX = axisX.Unit
    local axisY = normal:Cross(axisX)
    if axisY.Magnitude < 1e-5 then
        return nil
    end
    axisY = axisY.Unit

    local minU, minV = math.huge, math.huge
    local maxU, maxV = -math.huge, -math.huge
    local centroid = Vector3.zero
    for _, p in ipairs(points) do
        centroid = centroid + p
    end
    centroid = centroid / #points
    for _, p in ipairs(points) do
        local rel = p - centroid
        local u = rel:Dot(axisX)
        local v = rel:Dot(axisY)
        minU = math.min(minU, u)
        maxU = math.max(maxU, u)
        minV = math.min(minV, v)
        maxV = math.max(maxV, v)
    end

    local width = math.max(0.02, maxU - minU)
    local height = math.max(0.02, maxV - minV)
    local faceCenter = centroid + axisX * ((minU + maxU) * 0.5) + axisY * ((minV + maxV) * 0.5)
    local cf = CFrame.fromMatrix(faceCenter, axisX, axisY, normal)
    local rx, ry, rz = cf:ToEulerAnglesXYZ()
    rx = math.rad(snapAngle90(math.deg(rx)))
    ry = math.rad(snapAngle90(math.deg(ry)))
    rz = math.rad(snapAngle90(math.deg(rz)))
    cf = CFrame.new(faceCenter) * CFrame.Angles(rx, ry, rz)
    return cfToAsuBlock(cf, Vector3.new(width, height, thickness), colorStr, blockId, 0)
end

local function makeEdgeBlock(p0, p1, scale, thickness, colorStr, blockId)
    local center = (p0 + p1) * 0.5 * scale
    local delta = (p1 - p0) * scale
    if delta.Magnitude < 1e-5 then
        return nil
    end
    local axisX = delta.Unit
    local up = math.abs(axisX:Dot(Vector3.new(0, 1, 0))) > 0.98 and Vector3.new(1, 0, 0) or Vector3.new(0, 1, 0)
    local axisZ = axisX:Cross(up)
    if axisZ.Magnitude < 1e-5 then
        axisZ = axisX:Cross(Vector3.new(0, 0, 1))
    end
    axisZ = axisZ.Unit
    local axisY = axisZ:Cross(axisX).Unit
    local cf = CFrame.fromMatrix(center, axisX, axisY, axisZ)
    return cfToAsuBlock(cf, Vector3.new(delta.Magnitude, thickness, thickness), colorStr, blockId, 0)
end

local function snapAngle90(deg)
    return math.floor(deg / 90 + 0.5) * 90
end

local function makeEdgeBlockFromRef(pA, pB, thickness, color, blockId, faceNormal)
    local delta = pB - pA
    local dist = delta.Magnitude
    if dist < 0.01 then return nil end
    local dir = delta.Unit

    local maxEdgeLen = 50
    if dist > maxEdgeLen then dist = maxEdgeLen end

    local shrink = math.min(dist * 0.06, thickness * 0.5)
    local effectiveDist = dist - shrink
    if effectiveDist < 0.01 then effectiveDist = dist end
    local shrinkHalf = (dist - effectiveDist) / 2
    local eA = pA + dir * shrinkHalf
    local eB = pB - dir * shrinkHalf
    local mid = (eA + eB) / 2

    local maxPos = 300
    mid = Vector3.new(
        math.clamp(mid.X, -maxPos, maxPos),
        math.clamp(mid.Y, -maxPos, maxPos),
        math.clamp(mid.Z, -maxPos, maxPos)
    )

    local absDir = Vector3.new(math.abs(dir.X), math.abs(dir.Y), math.abs(dir.Z))
    local isDiagonal = not (absDir.X > 0.95 or absDir.Y > 0.95 or absDir.Z > 0.95)

    local upHint
    if faceNormal and faceNormal.Magnitude > 0.0001 then
        local projN = faceNormal - dir * faceNormal:Dot(dir)
        if projN.Magnitude > 0.0001 then
            upHint = projN.Unit
        else
            upHint = Vector3.new(0, 1, 0)
        end
    else
        local absX, absY, absZ = math.abs(dir.X), math.abs(dir.Y), math.abs(dir.Z)
        if absY <= absX and absY <= absZ then
            upHint = Vector3.new(0, 1, 0)
        elseif absX <= absY and absX <= absZ then
            upHint = Vector3.new(1, 0, 0)
        else
            upHint = Vector3.new(0, 0, 1)
        end
    end
    local right = dir:Cross(upHint)
    if right.Magnitude < 0.0001 then
        local alternatives = {Vector3.new(0, 1, 0), Vector3.new(1, 0, 0), Vector3.new(0, 0, 1)}
        for _, alt in ipairs(alternatives) do
            right = dir:Cross(alt)
            if right.Magnitude > 0.0001 then
                upHint = alt
                break
            end
        end
        if right.Magnitude < 0.0001 then return nil end
    end
    right = right.Unit
    local upFixed = right:Cross(dir).Unit

    local cf = CFrame.fromMatrix(mid, right, upFixed, dir)

    if not isDiagonal then
        local rx, ry, rz = cf:ToEulerAnglesXYZ()
        rx = math.rad(snapAngle90(math.deg(rx)))
        ry = math.rad(snapAngle90(math.deg(ry)))
        rz = math.rad(snapAngle90(math.deg(rz)))
        cf = CFrame.new(mid) * CFrame.Angles(rx, ry, rz)
    end

    local effThick = math.clamp(thickness, 0.05, 4)
    local effLen = math.clamp(effectiveDist, 0.01, maxEdgeLen)

    local colorStr = nil
    if type(color) == "string" and color ~= "" then
        colorStr = color
    elseif typeof(color) == "Color3" then
        colorStr = string.format("%.3f,%.3f,%.3f", color.R, color.G, color.B)
    end
    return cfToAsuBlock(cf, Vector3.new(effThick, effThick, effLen), colorStr, blockId, 0)
end

local function createTriangleStrips(p1, p2, p3, stripSize, color, detailMul, blockIdStart)
    local parts = {}
    local v1 = p2 - p1
    local normal = v1:Cross(p3 - p1)
    if normal.Magnitude < 0.0001 then return parts end
    normal = normal.Unit

    local e1Len = (p2 - p1).Magnitude
    local e2Len = (p3 - p2).Magnitude
    local e3Len = (p3 - p1).Magnitude
    local longestDir
    if e1Len >= e2Len and e1Len >= e3Len then
        longestDir = (p2 - p1).Unit
    elseif e2Len >= e1Len and e2Len >= e3Len then
        longestDir = (p3 - p2).Unit
    else
        longestDir = (p3 - p1).Unit
    end

    local projDir = longestDir - normal * (normal.X * longestDir.X + normal.Y * longestDir.Y + normal.Z * longestDir.Z)
    if projDir.Magnitude < 0.0001 then return {} end
    projDir = projDir.Unit

    local localY = projDir:Cross(normal)
    if localY.Magnitude < 0.0001 then return {} end
    localY = localY.Unit

    local localX = localY:Cross(normal)
    if localX.Magnitude < 0.0001 then return {} end
    localX = localX.Unit

    local h1 = p1:Dot(localY)
    local h2 = p2:Dot(localY)
    local h3 = p3:Dot(localY)
    local minH = math.min(h1, h2, h3)
    local maxH = math.max(h1, h2, h3)
    local span = maxH - minH
    if span < 0.0001 then return {} end

    local numStrips = math.max(1, math.ceil(span / stripSize * detailMul))

    local edgeData = {
        {p1, p2, h1, h2},
        {p2, p3, h2, h3},
        {p3, p1, h3, h1}
    }

    for stripIdx = 0, numStrips - 1 do
        local stripH = minH + (stripIdx + 0.5) * span / numStrips
        local intersections = {}

        for _, edge in ipairs(edgeData) do
            local eA, eB, eHA, eHB = edge[1], edge[2], edge[3], edge[4]
            if stripH >= math.min(eHA, eHB) - 1e-5 and stripH <= math.max(eHA, eHB) + 1e-5 then
                local spanH = eHB - eHA
                local t = 0.5
                if math.abs(spanH) > 1e-5 then
                    t = math.clamp((stripH - eHA) / spanH, 0, 1)
                end
                local pt = eA + (eB - eA) * t
                intersections[#intersections + 1] = pt
            end
        end

        if #intersections >= 2 then

            local bestDist = 0
            local iP1 = intersections[1]
            local iP2 = intersections[2]
            for i = 1, #intersections do
                for j = i + 1, #intersections do
                    local d = (intersections[j] - intersections[i]).Magnitude
                    if d > bestDist then
                        bestDist = d
                        iP1 = intersections[i]
                        iP2 = intersections[j]
                    end
                end
            end

            if bestDist > 0.0001 then
                local stripCenter = (iP1 + iP2) / 2
                local stripDir = (iP2 - iP1).Unit

                local orientNormal = normal - stripDir * (stripDir.X * normal.X + stripDir.Y * normal.Y + stripDir.Z * normal.Z)
                if orientNormal.Magnitude < 0.0001 then
                    orientNormal = Vector3.new(0, 1, 0)
                end
                orientNormal = -orientNormal

                local cf = CFrame.fromMatrix(stripCenter, stripDir:Cross(orientNormal).Unit, orientNormal, stripDir)
                local colorStr = nil
                if type(color) == "string" and color ~= "" then
                    colorStr = color
                elseif typeof(color) == "Color3" then
                    colorStr = string.format("%.3f,%.3f,%.3f", color.R, color.G, color.B)
                end
                parts[#parts + 1] = cfToAsuBlock(cf, Vector3.new(stripSize, stripSize, bestDist), colorStr, blockIdStart + #parts, 0)
            end
        end
    end

    return parts
end

local function triangulateFace(faceIndices)
    local tris = {}
    if #faceIndices < 3 then
        return tris
    end
    for i = 2, #faceIndices - 1 do
        tris[#tris + 1] = {faceIndices[1], faceIndices[i], faceIndices[i + 1]}
    end
    return tris
end

local function addVoxelCell(cellMap, x, y, z, color)
    local key = x .. "," .. y .. "," .. z
    if not cellMap[key] then
        cellMap[key] = {x = x, y = y, z = z, color = color}
    end
end

local function rasterizeTriangleToVoxels(cellMap, p1, p2, p3, voxelSize, color)
    local e1 = p2 - p1
    local e2 = p3 - p1
    local e3 = p3 - p2
    local longest = math.max(e1.Magnitude, e2.Magnitude, e3.Magnitude)
    local steps = math.max(1, math.ceil(longest / math.max(voxelSize * 0.7, 0.05)))
    for i = 0, steps do
        for j = 0, steps - i do
            local a = i / steps
            local b = j / steps
            local c = 1 - a - b
            local p = p1 * c + p2 * a + p3 * b
            addVoxelCell(
                cellMap,
                math.floor(p.X / voxelSize + 0.5),
                math.floor(p.Y / voxelSize + 0.5),
                math.floor(p.Z / voxelSize + 0.5),
                color
            )
        end
    end
end

local function voxelCellsToBlocks(cellMap, voxelSize, blockIdStart)
    local voxels = {}
    local minX, minY, minZ = math.huge, math.huge, math.huge
    local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
    for _, v in pairs(cellMap) do
        voxels[#voxels + 1] = v
        minX = math.min(minX, v.x)
        minY = math.min(minY, v.y)
        minZ = math.min(minZ, v.z)
        maxX = math.max(maxX, v.x)
        maxY = math.max(maxY, v.y)
        maxZ = math.max(maxZ, v.z)
    end
    local boxes = greedyMergeVoxels(voxels)
    local blocks = {}
    local cx = (minX + maxX + 1) * 0.5
    local cy = (minY + maxY + 1) * 0.5
    local cz = (minZ + maxZ + 1) * 0.5
    for i, box in ipairs(boxes) do
        local sizeVec = Vector3.new(
            (box.x2 - box.x1 + 1) * voxelSize,
            (box.y2 - box.y1 + 1) * voxelSize,
            (box.z2 - box.z1 + 1) * voxelSize
        )
        local center = Vector3.new(
            ((box.x1 + box.x2 + 1) * 0.5 - cx) * voxelSize,
            ((box.y1 + box.y2 + 1) * 0.5 - cy) * voxelSize,
            ((box.z1 + box.z2 + 1) * 0.5 - cz) * voxelSize
        )
        blocks[#blocks + 1] = cfToAsuBlock(CFrame.new(center), sizeVec, box.color, (blockIdStart or 1) + i - 1, 0)
    end
    return blocks
end

local function buildObjBlocks(parsedObj, scale, thickness, mode, colorOpts)
    mode = tostring(mode or "solid"):lower()
    local vertices = parsedObj.vertices or {}
    local faces = parsedObj.faces or {}
    local materialColors = parsedObj.materialColors or {}
    local blocks = {}
    local blockId = 1
    local stripSize = tonumber(thickness) or 0.5
    local opts = colorOpts or {}
    local colorMode = opts.colorMode or "mesh"
    local solidDetail = tonumber(opts.detail) or 1
    local totalFaces = #faces
    local faceIndex = 0
    local gradDir = opts.gradDir or "y_asc"

    local gradMin, gradMax

    local function resolveColor(meshColor, pos)
        if colorMode == "custom" then
            return string.format("%.3f,%.3f,%.3f", opts.customR or 0.4, opts.customG or 0.6, opts.customB or 1.0)
        elseif colorMode == "random" then
            return string.format("%.3f,%.3f,%.3f", math.random(), math.random(), math.random())
        elseif colorMode == "gradient" then
            local t = 0
            if gradDir == "index" then
                t = totalFaces > 1 and (faceIndex / (totalFaces - 1)) or 0
            elseif pos and gradMin and gradMax then
                if gradDir == "y_asc" then
                    t = (pos.Y - gradMin.Y) / math.max(0.0001, gradMax.Y - gradMin.Y)
                elseif gradDir == "y_desc" then
                    t = 1 - (pos.Y - gradMin.Y) / math.max(0.0001, gradMax.Y - gradMin.Y)
                elseif gradDir == "x_asc" then
                    t = (pos.X - gradMin.X) / math.max(0.0001, gradMax.X - gradMin.X)
                elseif gradDir == "x_desc" then
                    t = 1 - (pos.X - gradMin.X) / math.max(0.0001, gradMax.X - gradMin.X)
                elseif gradDir == "z_asc" then
                    t = (pos.Z - gradMin.Z) / math.max(0.0001, gradMax.Z - gradMin.Z)
                elseif gradDir == "z_desc" then
                    t = 1 - (pos.Z - gradMin.Z) / math.max(0.0001, gradMax.Z - gradMin.Z)
                elseif gradDir == "radial_out" then
                    local gc = (gradMin + gradMax) / 2
                    t = (pos - gc).Magnitude / math.max(0.0001, (gradMax - gradMin).Magnitude / 2)
                elseif gradDir == "radial_in" then
                    local gc = (gradMin + gradMax) / 2
                    t = 1 - (pos - gc).Magnitude / math.max(0.0001, (gradMax - gradMin).Magnitude / 2)
                else
                    t = totalFaces > 1 and (faceIndex / (totalFaces - 1)) or 0
                end
            else
                t = totalFaces > 1 and (faceIndex / (totalFaces - 1)) or 0
            end
            t = math.clamp(t, 0, 1)
            local g1R, g1G, g1B = opts.grad1R or 1, opts.grad1G or 0.3, opts.grad1B or 0.1
            local g2R, g2G, g2B = opts.grad2R or 0.1, opts.grad2G or 0.3, opts.grad2B or 1
            local cr = g1R + (g2R - g1R) * t
            local cg = g1G + (g2G - g1G) * t
            local cb = g1B + (g2B - g1B) * t
            return string.format("%.3f,%.3f,%.3f", cr, cg, cb)
        else
            return meshColor
        end
    end

    local verts = {}
    for _, v in ipairs(vertices) do
        verts[#verts + 1] = v.pos * scale
    end

    local faceIndices = {}
    for _, f in ipairs(faces) do
        faceIndices[#faceIndices + 1] = f.indices
    end

    if #faceIndices > 0 then
    end

    if #verts == 0 then return blocks end

    local bMin = verts[1]
    local bMax = verts[1]
    for _, v in ipairs(verts) do
        bMin = Vector3.new(math.min(bMin.X, v.X), math.min(bMin.Y, v.Y), math.min(bMin.Z, v.Z))
        bMax = Vector3.new(math.max(bMax.X, v.X), math.max(bMax.Y, v.Y), math.max(bMax.Z, v.Z))
    end
    local center = (bMin + bMax) / 2
    local localMin = bMin - center
    local localMax = bMax - center

    local yShift = -(localMin.Y) + 4
    center = center + Vector3.new(0, yShift, 0)
    localMin = bMin - center
    localMax = bMax - center

    gradMin = localMin
    gradMax = localMax

    local centeredVerts = {}
    for _, v in ipairs(verts) do
        centeredVerts[#centeredVerts + 1] = v - center
    end

    local edgeCount = {}
    local edgeOrder = {}
    local edgeMap = {}
    local edgeFaces = {}
    local allEdges = {}
    for _, face in ipairs(faceIndices) do
        local seenInFace = {}
        for i = 1, #face do
            local a = face[i]
            local b = face[(i % #face) + 1]
            if a >= 1 and a <= #centeredVerts and b >= 1 and b <= #centeredVerts and a ~= b then
                local k1, k2 = math.min(a, b), math.max(a, b)
                local key = k1 .. "_" .. k2
                if not seenInFace[key] then
                    seenInFace[key] = true
                    edgeCount[key] = (edgeCount[key] or 0) + 1
                    if not edgeMap[key] then
                        edgeMap[key] = {centeredVerts[a], centeredVerts[b], a, b}
                        edgeOrder[#edgeOrder + 1] = key
                        edgeFaces[key] = {}
                    end
                    edgeFaces[key][#edgeFaces[key] + 1] = face
                end
            end
        end
    end
    local edges = {}
    for _, key in ipairs(edgeOrder) do
        local count = edgeCount[key]
        local keep = true
        if count >= 2 then
            local fs = edgeFaces[key]
            local e = edgeMap[key]
            local va, vb = e[3], e[4]
            local pa, pb = centeredVerts[va], centeredVerts[vb]
            if pa and pb then
                local normals = {}
                for fi = 1, #fs do
                    local face = fs[fi]
                    local oppVerts = {}
                    for _, idx in ipairs(face) do
                        if idx ~= va and idx ~= vb then
                            oppVerts[#oppVerts + 1] = centeredVerts[idx]
                        end
                    end
                    if #oppVerts >= 1 then
                        local bestN = nil
                        local bestMag = 0
                        for _, ov in ipairs(oppVerts) do
                            if ov then
                                local n = (pb - pa):Cross(ov - pa)
                                if n.Magnitude > bestMag then
                                    bestN = n
                                    bestMag = n.Magnitude
                                end
                            end
                        end
                        if bestN and bestMag > 0.0001 then
                            normals[#normals + 1] = bestN.Unit
                        end
                    end
                end
                if #normals >= 2 then
                    local allCoplanar = true
                    for i = 2, #normals do
                        if math.abs(normals[1]:Dot(normals[i])) > 0.995 then
                        else
                            allCoplanar = false
                            break
                        end
                    end
                    if allCoplanar then
                        keep = false
                    end
                end
            end
        end
        if keep then
            local eNormal = nil
            local efs = edgeFaces[key]
            if efs and #efs >= 1 then
                local sumN = Vector3.zero
                local nCount = 0
                for _, face in ipairs(efs) do
                    if #face >= 3 then
                        local fp1 = centeredVerts[face[1]]
                        local fp2 = centeredVerts[face[2]]
                        local fp3 = centeredVerts[face[3]]
                        if fp1 and fp2 and fp3 then
                            local fn = (fp2 - fp1):Cross(fp3 - fp1)
                            if fn.Magnitude > 0.0001 then
                                sumN = sumN + fn.Unit
                                nCount = nCount + 1
                            end
                        end
                    end
                end
                if nCount > 0 and sumN.Magnitude > 0.0001 then
                    eNormal = sumN.Unit
                end
            end
            edges[#edges + 1] = {edgeMap[key][1], edgeMap[key][2], eNormal}
        end

        do
            local eNormal2 = nil
            local efs2 = edgeFaces[key]
            if efs2 and #efs2 >= 1 then
                local sumN2 = Vector3.zero
                local nC2 = 0
                for _, face in ipairs(efs2) do
                    if #face >= 3 then
                        local fp1 = centeredVerts[face[1]]
                        local fp2 = centeredVerts[face[2]]
                        local fp3 = centeredVerts[face[3]]
                        if fp1 and fp2 and fp3 then
                            local fn = (fp2 - fp1):Cross(fp3 - fp1)
                            if fn.Magnitude > 0.0001 then
                                sumN2 = sumN2 + fn.Unit
                                nC2 = nC2 + 1
                            end
                        end
                    end
                end
                if nC2 > 0 and sumN2.Magnitude > 0.0001 then
                    eNormal2 = sumN2.Unit
                end
            end
            allEdges[#allEdges + 1] = {edgeMap[key][1], edgeMap[key][2], eNormal2}
        end
    end

    local function getColor(pos)
        for _, f in ipairs(faces) do
            local color = chooseFaceColor(f, vertices, f.material, materialColors)
            if color then return color end
        end
        return nil
    end

    local function getColorForPos(pos)

        local bestDist = math.huge
        local bestColor = nil
        for _, f in ipairs(faces) do
            local indices = f.indices
            if #indices >= 3 then
                for i = 2, #indices - 1 do
                    local p1 = centeredVerts[indices[1]]
                    local p2 = centeredVerts[indices[i]]
                    local p3 = centeredVerts[indices[i+1]]
                    if p1 and p2 and p3 then
                        local centroid = (p1 + p2 + p3) / 3
                        local dist = (pos - centroid).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            bestColor = chooseFaceColor(indices, vertices, f.material, materialColors)
                        end
                    end
                end
            end
        end
        return bestColor
    end

    if mode == "face" then
        for fi, f in ipairs(faces) do
            faceIndex = fi
            local points = {}
            for _, idx in ipairs(f.indices) do
                points[#points + 1] = centeredVerts[idx] or vertices[idx].pos
            end
            local meshColor = chooseFaceColor(f.indices, vertices, f.material, materialColors)
            local cx, cy, cz = 0, 0, 0
            for _, p in ipairs(points) do cx = cx + p.x; cy = cy + p.y; cz = cz + p.z end
            local n = #points
            local faceCentroid = Vector3.new(cx/n, cy/n, cz/n)
            local color = resolveColor(meshColor, faceCentroid)
            local block = makeFacePanelCentered(points, thickness, color, blockId)
            if block then
                blocks[#blocks + 1] = block
                blockId = blockId + 1
            end
        end
    elseif mode == "wireframe" then
        for ei, edge in ipairs(allEdges) do
            faceIndex = math.ceil(ei / 3)
            local pA, pB, eNormal = edge[1], edge[2], edge[3]
            if not pA or not pB then continue end
            local mid = (pA + pB) / 2
            local meshColor = getColorForPos(mid)

            local color = resolveColor(meshColor, mid)
            if not color or color == "" then
                color = resolveColor(nil, mid)
            end
            if not color or color == "" then
                color = string.format("%.3f,%.3f,%.3f", opts.customR or 0.4, opts.customG or 0.6, opts.customB or 1.0)
            end

            local wfThick = math.max(stripSize, 0.25)
            local block = makeEdgeBlockFromRef(pA, pB, wfThick, color, blockId, eNormal)
            if block then
                blocks[#blocks + 1] = block
                blockId = blockId + 1
            end
        end
    elseif mode == "solid" then
        local function pointInTriangle2D(px, py, ax, ay, bx, by, cx, cy)
            local d1 = (px - bx) * (ay - by) - (ax - bx) * (py - by)
            local d2 = (px - cx) * (by - cy) - (bx - cx) * (py - cy)
            local d3 = (px - ax) * (cy - ay) - (cx - ax) * (py - ay)
            local hasNeg = (d1 < 0) or (d2 < 0) or (d3 < 0)
            local hasPos = (d1 > 0) or (d2 > 0) or (d3 > 0)
            return not (hasNeg and hasPos)
        end
        local function largestRectInGrid(grid, rows, cols)
            local heights = {}
            for c = 0, cols - 1 do heights[c] = 0 end
            local best = nil
            for r = 0, rows - 1 do
                for c = 0, cols - 1 do
                    heights[c] = grid[r][c] and (heights[c] + 1) or 0
                end
                local stack = {}
                for c = 0, cols do
                    local h = (c < cols) and heights[c] or 0
                    while #stack > 0 and heights[stack[#stack]] >= h do
                        local top = table.remove(stack)
                        local height = heights[top]
                        local left = (#stack > 0) and (stack[#stack] + 1) or 0
                        local width = c - left
                        local area = height * width
                        if height > 0 and (not best or area > best.area) then
                            best = {area = area, r0 = r + 1 - height, r1 = r, c0 = left, c1 = c - 1}
                        end
                    end
                    stack[#stack + 1] = c
                end
            end
            return best
        end
        local function decomposeFaceMosaic(p1, p2, p3, cellSize, color, blockIdStart)
            local minP = Vector3.new(math.min(p1.X, p2.X, p3.X), math.min(p1.Y, p2.Y, p3.Y), math.min(p1.Z, p2.Z, p3.Z))
            local maxP = Vector3.new(math.max(p1.X, p2.X, p3.X), math.max(p1.Y, p2.Y, p3.Y), math.max(p1.Z, p2.Z, p3.Z))
            local v1 = p2 - p1; local normal = v1:Cross(p3 - p1)
            if normal.Magnitude < 0.0001 then return {} end
            normal = normal.Unit
            local e1Len = (p2 - p1).Magnitude; local e2Len = (p3 - p2).Magnitude; local e3Len = (p3 - p1).Magnitude
            local longestDir
            if e1Len >= e2Len and e1Len >= e3Len then longestDir = (p2 - p1).Unit
            elseif e2Len >= e1Len and e2Len >= e3Len then longestDir = (p3 - p2).Unit
            else longestDir = (p3 - p1).Unit end
            local projDir = longestDir - normal * (normal:Dot(longestDir))
            if projDir.Magnitude < 0.0001 then return {} end
            projDir = projDir.Unit
            local localY = projDir:Cross(normal)
            if localY.Magnitude < 0.0001 then return {} end
            localY = localY.Unit
            local localX = localY:Cross(normal)
            if localX.Magnitude < 0.0001 then return {} end
            localX = localX.Unit
            local h1 = p1:Dot(localY); local h2 = p2:Dot(localY); local h3 = p3:Dot(localY)
            local w1 = p1:Dot(localX); local w2 = p2:Dot(localX); local w3 = p3:Dot(localX)
            local minH, maxH = math.min(h1, h2, h3), math.max(h1, h2, h3)
            local minW, maxW = math.min(w1, w2, w3), math.max(w1, w2, w3)
            local spanH = maxH - minH; local spanW = maxW - minW
            if spanH < 0.01 or spanW < 0.01 then return {} end
            local rows = math.max(1, math.ceil(spanH / cellSize))
            local cols = math.max(1, math.ceil(spanW / cellSize))
            local grid = {}
            local aW, aH = p1:Dot(localX), p1:Dot(localY)
            local bW, bH = p2:Dot(localX), p2:Dot(localY)
            local cW, cH = p3:Dot(localX), p3:Dot(localY)
            for r = 0, rows - 1 do
                grid[r] = {}
                local cy = minH + (r + 0.5) * (spanH / rows)
                for c = 0, cols - 1 do
                    local cx = minW + (c + 0.5) * (spanW / cols)
                    grid[r][c] = pointInTriangle2D(cx, cy, aW, aH, bW, bH, cW, cH)
                end
            end
            local result = {}
            local cellW = spanW / cols; local cellH = spanH / rows
            while true do
                local rect = largestRectInGrid(grid, rows, cols)
                if not rect then break end
                local cx0 = minW + rect.c0 * cellW
                local cx1 = minW + (rect.c1 + 1) * cellW
                local cy0 = minH + rect.r0 * cellH
                local cy1 = minH + (rect.r1 + 1) * cellH
                local ccx = (cx0 + cx1) / 2; local ccy = (cy0 + cy1) / 2
                local center3 = p1 + localX * (ccx - aW) + localY * (ccy - aH)
                local sizeW = cx1 - cx0; local sizeH = cy1 - cy0
                local cf = CFrame.fromMatrix(center3, localX, localY, normal)
                local colorStr = nil
                if type(color) == "string" and color ~= "" then colorStr = color
                elseif typeof(color) == "Color3" then colorStr = string.format("%.3f,%.3f,%.3f", color.R, color.G, color.B) end
                result[#result + 1] = cfToAsuBlock(cf, Vector3.new(sizeW, sizeH, thickness), colorStr, blockIdStart + #result, 0)
                for r = rect.r0, rect.r1 do
                    for c = rect.c0, rect.c1 do grid[r][c] = false end
                end
                if #result > 2000 then break end
            end
            return result
        end
        for fi, face in ipairs(faceIndices) do
            faceIndex = fi
            if not face or #face < 3 then
                continue
            end
            for i = 2, #face - 1 do
                local p1 = centeredVerts[face[1]]
                local p2 = centeredVerts[face[i]]
                local p3 = centeredVerts[face[i + 1]]
                if p1 and p2 and p3 then
                    local centroid = (p1 + p2 + p3) / 3
                    local meshColor = getColorForPos(centroid)
                    local color = resolveColor(meshColor, centroid)
                    local triBlocks = decomposeFaceMosaic(p1, p2, p3, stripSize * solidDetail, color, blockId)
                    if #triBlocks == 0 then
                        local dist = (p2 - p1).Magnitude
                        if dist < stripSize * solidDetail then
                            triBlocks = decomposeFaceMosaic(p1, p2, p3, dist * 0.5, color, blockId)
                        end
                    end
                    if #triBlocks == 0 then
                        local triN = (p2 - p1):Cross(p3 - p1)
                        if triN.Magnitude > 0.0001 then triN = triN.Unit else triN = nil end
                        local block = makeEdgeBlockFromRef(p1, p2, stripSize, color, blockId, triN)
                        if block then triBlocks = {block} end
                    end
                    for _, blk in ipairs(triBlocks) do
                        blocks[#blocks + 1] = blk
                        blockId = blockId + 1
                    end
                end
            end
        end
        local wfThickness = math.max(0.03, stripSize)
        for ei, edge in ipairs(edges) do
            faceIndex = math.ceil(ei / 3)
            local pA, pB, eNormal = edge[1], edge[2], edge[3]
            local mid = (pA + pB) / 2
            local meshColor = getColorForPos(mid)
            local color = resolveColor(meshColor, mid)
            local block = makeEdgeBlockFromRef(pA, pB, wfThickness, color, blockId, eNormal)
            if block then
                blocks[#blocks + 1] = block
                blockId = blockId + 1
            end
        end
    elseif mode == "voxel" then
        local cellMap = {}
        local voxelSize = math.max(0.05, stripSize)
        for fi, f in ipairs(faces) do
            faceIndex = fi
            local meshColor = chooseFaceColor(f.indices, vertices, f.material, materialColors)
            local fcx, fcy, fcz = 0, 0, 0
            for _, idx in ipairs(f.indices) do local p = centeredVerts[idx] or vertices[idx].pos; fcx = fcx + p.x; fcy = fcy + p.y; fcz = fcz + p.z end
            local fn = #f.indices
            local voxCentroid = Vector3.new(fcx/fn, fcy/fn, fcz/fn)
            local color = resolveColor(meshColor, voxCentroid)
            for _, tri in ipairs(triangulateFace(f.indices)) do
                local vp1 = centeredVerts[tri[1]] or vertices[tri[1]].pos
                local vp2 = centeredVerts[tri[2]] or vertices[tri[2]].pos
                local vp3 = centeredVerts[tri[3]] or vertices[tri[3]].pos
                rasterizeTriangleToVoxels(cellMap, vp1, vp2, vp3, voxelSize / math.max(scale, 0.001), color)
            end
        end
        blocks = voxelCellsToBlocks(cellMap, voxelSize, blockId)
    end
    return blocks
end

convertObjToBlocks = function(filePath, scale, thickness, mode, material, colorOpts)
    scale = tonumber(scale) or 1
    thickness = tonumber(thickness) or 0.2
    material = tostring(material or "PlasticBlock")
    if scale <= 0 or thickness <= 0 then
        return nil, nil, "Scale/thickness must be > 0"
    end
    local readFileOk, text = pcall(readfile, filePath)
    if not readFileOk then
        return nil, nil, "Failed to read file: " .. tostring(text)
    end
    local parsed = parseObjData(text, filePath)
    if #(parsed.vertices or {}) == 0 then
        return nil, nil, "No vertices found in OBJ file"
    end
    local blocks = buildObjBlocks(parsed, scale, thickness, mode, colorOpts)
    if #blocks == 0 then
        return nil, nil, "No blocks produced"
    end
    local minY = math.huge
    for _, blk in ipairs(blocks) do
        if blk.Position then
            local nums = parseNums(blk.Position)
            if #nums >= 3 and nums[2] < minY then
                minY = nums[2]
            end
        end
    end
    if minY < 4 then
        local yShift = 4 - minY
        for _, blk in ipairs(blocks) do
            if blk.Position then
                local nums = parseNums(blk.Position)
                if #nums >= 3 then
                    nums[2] = nums[2] + yShift
                    blk.Position = string.format("%.6f, %.6f, %.6f", nums[1], nums[2], nums[3])
                end
            end
        end
    end
    return material, blocks, nil
end

convertObjToBuild = function(filePath, buildName, scale, thickness, material, mode, colorOpts)
    local outMaterial, blocks, err = convertObjToBlocks(filePath, scale, thickness, mode, material, colorOpts)
    if not outMaterial then
        return nil, err
    end
    return writeConvertedBuild(buildName, outMaterial, blocks)
end
end

local function bytesToFloatLE(b1, b2, b3, b4)
    local v = (((b4 * 256) + b3) * 256 + b2) * 256 + b1
    if v == 0 then return 0 end
    local sign = bit.band(v, 0x80000000) ~= 0 and -1 or 1
    local exp = bit.band(bit.rshift(v, 23), 0xFF)
    local mant = bit.band(v, 0x7FFFFF)
    if exp == 0 then
        return sign * (mant / 8388608) * 2^-126
    end
    if exp == 255 then
        return sign * math.huge
    end
    return sign * (1 + mant / 8388608) * 2^(exp - 127)
end

local function asuToCF(pos, rot)
    local p = {0,0,0}
    if type(pos) == "string" then
        local v = parseNums(pos)
        if #v >= 3 then p = {v[1],v[2],v[3]} end
    elseif type(pos) == "table" then p = pos end
    local r = {0,0,0}
    if type(rot) == "string" then
        local v = parseNums(rot)
        if #v >= 3 then r = {math.rad(v[1]),math.rad(v[2]),math.rad(v[3])} end
    elseif type(rot) == "table" then
        for i,v in ipairs(rot) do r[i] = math.rad(tonumber(v) or 0) end
    end
    return CFrame.new(p[1] or 0, p[2] or 0, p[3] or 0) * CFrame.Angles(r[1] or 0, r[2] or 0, r[3] or 0)
end

local function convertAsuToPRS(asuData)
    if type(asuData) ~= "table" then return nil end
    local prs = {}
    local entriesById = {}
    local pendingBindTables = {}
    local globalIdCounter = 1
    for blockName, blocks in pairs(asuData) do
        if type(blocks) == "table" then
            prs[blockName] = prs[blockName] or {}
            for _, block in ipairs(blocks) do
                if type(block) == "table" then
                    local pos = block.Position or block.position or block.Pos or block.pos
                    local rot = block.Rotation or block.rotation or block.Rot or block.rot
                    if not pos then continue end
                    local cf
                    if type(pos) == "string" or type(rot) == "string" then
                        cf = asuToCF(tostring(pos), rot and tostring(rot) or "0,0,0")
                    else
                        cf = CFrame.new(
                            (type(pos)=="table") and (pos[1] or pos.X or 0) or 0,
                            (type(pos)=="table") and (pos[2] or pos.Y or 0) or 0,
                            (type(pos)=="table") and (pos[3] or pos.Z or 0) or 0
                        ) * CFrame.Angles(
                            math.rad((type(rot)=="table") and (rot[1] or rot.X or 0) or 0),
                            math.rad((type(rot)=="table") and (rot[2] or rot.Y or 0) or 0),
                            math.rad((type(rot)=="table") and (rot[3] or rot.Z or 0) or 0)
                        )
                    end
                    local sz = block.Size or block.size
                    local col = block.Color or block.color or block.Col or block.col
                    local sizeStr = nil
                    if sz then
                        local sizeVec = Vector3.new(1,1,1)
                        if type(sz) == "string" then
                            local v = parseNums(sz)
                            if #v >= 3 then sizeVec = Vector3.new(v[1],v[2],v[3]) end
                        elseif type(sz) == "table" then
                            sizeVec = Vector3.new(sz[1] or sz.X or 1, sz[2] or sz.Y or 1, sz[3] or sz.Z or 1)
                        elseif type(sz) == "number" then
                            sizeVec = Vector3.new(sz,sz,sz)
                        end
                        sizeStr = v3Str(sizeVec)
                    end
                    local colStr2 = nil
                    if col and type(col) == "string" then
                        local cv = parseNums(col)
                        if #cv >= 3 then
                            local r2,g2,b2 = cv[1],cv[2],cv[3]
                            if r2>1 or g2>1 or b2>1 then r2=r2/255; g2=g2/255; b2=b2/255 end
                            colStr2 = string.format("%.4f,%.4f,%.4f", math.clamp(r2,0,1), math.clamp(g2,0,1), math.clamp(b2,0,1))
                        end
                    end
                    local extras = collectAsuExtras(block)
                    local mergedBoolValues, mergedNumberValues = mergePropertyMaps(block.BoolValues, block.NumberValues, extras)
                    if mergedNumberValues then
                        if mergedNumberValues.LastDirrection ~= nil and mergedNumberValues.LastDirection == nil then
                            mergedNumberValues.LastDirection = mergedNumberValues.LastDirrection
                            mergedNumberValues.LastDirrection = nil
                        end
                    end
                    local assignedId = block.ID or globalIdCounter
                    globalIdCounter = globalIdCounter + 1
                    local entry = {
                        CFrame = cfStr(cf),
                        ID = assignedId,
                        Size = sizeStr,
                        Col = colStr2,
                        Transparency = block.Transparency,
                        Anchored = block.Anchored,
                        CanCollide = block.CanCollide,
                        ShowShadow = block.ShowShadow,
                        ASUExtra = extras,
                        BoolValues = mergedBoolValues,
                        NumberValues = mergedNumberValues,
                    }

                    if block.SecondaryPartPosition then entry.SecondaryPartPosition = tostring(block.SecondaryPartPosition) end
                    if block.SecondaryPartRotation then entry.SecondaryPartRotation = tostring(block.SecondaryPartRotation) end
                    if block.Stiffness ~= nil then entry.Stiffness = block.Stiffness end
                    if block.Damping ~= nil then entry.Damping = block.Damping end
                    if block.TargetLength ~= nil then entry.TargetLength = block.TargetLength end
                    if block.MaxLength ~= nil then entry.MaxLength = block.MaxLength end
                    if block.MinLength ~= nil then entry.MinLength = block.MinLength end
                    if block.Length ~= nil then entry.Length = block.Length end
                    if block.AngleLimit ~= nil then entry.AngleLimit = block.AngleLimit end
                    if block.MatchRotation ~= nil then entry.MatchRotation = block.MatchRotation end
                    if block.ShowConstraint ~= nil then entry.ShowConstraint = block.ShowConstraint end
                    if block.ServoTorque ~= nil then entry.ServoTorque = block.ServoTorque end
                    if block.ServoSpeed ~= nil then entry.ServoSpeed = block.ServoSpeed end
                    if block.BarLength ~= nil then entry.BarLength = block.BarLength end
                    if block.WheelTorque ~= nil then entry.WheelTorque = block.WheelTorque end
                    if block.Text then entry.Text = block.Text end
                    if type(block.BindTable) == "table" then
                        entry.BindTable = cloneJsonValue(block.BindTable)
                        pendingBindTables[#pendingBindTables + 1] = entry.BindTable
                    end
                    if entry.ID ~= nil then
                        entriesById[entry.ID] = entry
                        entriesById[tostring(entry.ID)] = entry
                    end
                    table.insert(prs[blockName], entry)
                end
            end
        end
    end
    for _, bindTable in ipairs(pendingBindTables) do
        for _, row in ipairs(bindTable) do
            if type(row) == "table" then
                local target = entriesById[row[1]] or entriesById[tostring(row[1])]
                local bindName = row[2]
                if target and bindName then
                    target.NumberValues = target.NumberValues or {}
                    target.NumberValues[bindName] = tonumber(row[3]) or row[3]
                end
            end
        end
    end
    return prs
end

local function convertedBlocksToPRS(material, blocks)
    if type(blocks) ~= "table" or #blocks == 0 then
        return nil
    end
    local materialName = tostring(material or "PlasticBlock")
    if materialName ~= "Auto" then
        return convertAsuToPRS({[materialName] = blocks})
    end
    local groups = {}
    for _, block in ipairs(blocks) do
        local blockMaterial = tostring(block.Material or "PlasticBlock")
        groups[blockMaterial] = groups[blockMaterial] or {}
        groups[blockMaterial][#groups[blockMaterial] + 1] = block
    end
    return convertAsuToPRS(groups)
end

local function convertRobloxAssetToBlocks(assetId, scale)
    local id = tostring(assetId or ""):match("%d+")
    if not id then return nil, "Enter a valid Roblox asset ID" end
    scale = math.clamp(tonumber(scale) or 1, 0.05, 10)
    local ok, loaded = pcall(function()
        return game:GetObjects("rbxassetid://" .. id)
    end)
    if not ok or type(loaded) ~= "table" or not loaded[1] then
        return nil, "Roblox could not load this asset ID"
    end
    local root = loaded[1]
    local parts = {}
    for _, obj in ipairs(root:GetDescendants()) do
        if obj:IsA("BasePart") then parts[#parts + 1] = obj end
    end
    if root:IsA("BasePart") then parts[#parts + 1] = root end
    if #parts == 0 then return nil, "The asset has no BasePart or MeshPart" end
    local function mapRobloxMaterial(mat)
        local n = tostring(mat and mat.Name or ""):lower()
        if n:find("wood") then return "WoodBlock" end
        if n:find("metal") or n:find("diamond") or n:find("foil") then return "MetalBlock" end
        if n:find("glass") then return "GlassBlock" end
        if n:find("neon") then return "NeonBlock" end
        if n:find("fabric") then return "FabricBlock" end
        if n:find("granite") then return "GraniteBlock" end
        if n:find("marble") then return "MarbleBlock" end
        if n:find("slate") then return "SlateBlock" end
        if n:find("brick") then return "BrickBlock" end
        if n:find("cobble") then return "CobblestoneBlock" end
        if n:find("grass") then return "GrassBlock" end
        if n:find("ice") then return "IceBlock" end
        if n:find("sand") then return "SandBlock" end
        if n:find("concrete") then return "ConcreteBlock" end
        if n:find("corroded") then return "CorrodedMetalBlock" end
        if n:find("pebble") then return "PebbleBlock" end
        return "PlasticBlock"
    end
    local center = Vector3.zero
    for _, part in ipairs(parts) do center = center + part.Position end
    center = center / #parts
    local blocks = {}
    for index, part in ipairs(parts) do
        local rx, ry, rz = part.CFrame:ToOrientation()
        blocks[#blocks + 1] = {
            Position = {(part.Position.X - center.X) * scale, (part.Position.Y - center.Y) * scale, (part.Position.Z - center.Z) * scale},
            Rotation = {math.deg(rx), math.deg(ry), math.deg(rz)},
            Size = {math.max(0.05, part.Size.X * scale), math.max(0.05, part.Size.Y * scale), math.max(0.05, part.Size.Z * scale)},
            Color = colStr(part.Color),
            Transparency = part.Transparency,
            Anchored = true,
            CanCollide = part.CanCollide,
            Material = mapRobloxMaterial(part.Material),
            ID = index,
        }
    end
    pcall(function() root:Destroy() end)
    return blocks, nil
end

local function convertPRStoBH(prsData)
    if type(prsData) ~= "table" then return nil end
    local data = {}
    for blockName, blocks in pairs(prsData) do
        if type(blocks) == "table" and #blocks > 0 then
            local arr = {}
            for idx, bi in ipairs(blocks) do
                local entry = {}
                entry.ID = bi.ID or idx
                entry.Anchored = bi.Anchored ~= false
                entry.CanCollide = bi.CanCollide ~= false
                entry.Transparency = bi.Transparency or 0
                entry.CastShadow = bi.ShowShadow ~= false
                if bi.CFrame then
                    if type(bi.CFrame) == "string" then
                        local nums = {}
                        for v in bi.CFrame:gmatch("[^,]+") do
                            local n = tonumber(v:match("^%s*(.-)%s*$"))
                            if n then table.insert(nums, n) end
                        end
                        entry.CFrame = nums
                    elseif type(bi.CFrame) == "table" then
                        entry.CFrame = bi.CFrame
                    end
                end
                if bi.Size then
                    if type(bi.Size) == "string" then
                        local nums = {}
                        for v in bi.Size:gmatch("[^,]+") do
                            local n = tonumber(v:match("^%s*(.-)%s*$"))
                            if n then table.insert(nums, n) end
                        end
                        entry.Size = nums
                    elseif type(bi.Size) == "table" then
                        entry.Size = bi.Size
                    end
                end
                if bi.Col then
                    local cv = {}
                    for v in bi.Col:gmatch("[^,]+") do
                        local n = tonumber(v:match("^%s*(.-)%s*$"))
                        if n then table.insert(cv, n) end
                    end
                    if #cv >= 3 then
                        local r = math.floor((cv[1] or 1) * 255 + 0.5)
                        local g = math.floor((cv[2] or 1) * 255 + 0.5)
                        local b = math.floor((cv[3] or 1) * 255 + 0.5)
                        entry.Color = string.format("%02x%02x%02x", r, g, b)
                    end
                end
                local mVals = {}
                if bi.NumberValues and type(bi.NumberValues) == "table" then
                    for k, v in pairs(bi.NumberValues) do mVals[k] = v end
                end
                if bi.BoolValues and type(bi.BoolValues) == "table" then
                    for k, v in pairs(bi.BoolValues) do mVals[k] = v end
                end
                if next(mVals) then entry.MValues = mVals end
                if bi.SecCFrame then
                    if type(bi.SecCFrame) == "string" then
                        local nums = {}
                        for v in bi.SecCFrame:gmatch("[^,]+") do
                            local n = tonumber(v:match("^%s*(.-)%s*$"))
                            if n then table.insert(nums, n) end
                        end
                        entry.SecCFrame = nums
                    elseif type(bi.SecCFrame) == "table" then
                        entry.SecCFrame = bi.SecCFrame
                    end
                end
                if bi.BindTable and type(bi.BindTable) == "table" then
                    local idToBlock = {}
                    for bName, bList in pairs(prsData) do
                        if type(bList) == "table" then
                            for _, bEntry in ipairs(bList) do
                                if bEntry.ID then idToBlock[bEntry.ID] = bName end
                            end
                        end
                    end
                    for _, bindRow in ipairs(bi.BindTable) do
                        if type(bindRow) == "table" and bindRow[1] then
                            local targetID = bindRow[1]
                            local bindName = bindRow[2]
                            local bindValue = bindRow[3]
                            local targetName = idToBlock[targetID]
                            if not entry.Binds then entry.Binds = {} end
                            table.insert(entry.Binds, {targetID, bindName, bindValue})
                        end
                    end
                end
                table.insert(arr, entry)
            end
            data[blockName] = arr
        end
    end
    return {Data = data, AutoBuild_Version = "v1"}
end

local function saveBuildToFile(fileName, buildData)
    ensureFolder()
    local bhData = convertPRStoBH(buildData)
    if bhData then

        local function jsonEncode(val)
            if val == nil then return "null" end
            if type(val) == "boolean" then return val and "true" or "false" end
            if type(val) == "number" then return tostring(val) end
            if type(val) == "string" then return '"' .. val:gsub('\\','\\\\'):gsub('"','\\"'):gsub('\n','\\n'):gsub('\r','\\r'):gsub('\t','\\t') .. '"' end
            if type(val) ~= "table" then return "null" end

            local isArray = true
            local maxIdx = 0
            for k in pairs(val) do
                if type(k) == "number" and k == math.floor(k) and k >= 1 then
                    if k > maxIdx then maxIdx = k end
                else
                    isArray = false; break
                end
            end
            if isArray and maxIdx == #val then

                local parts = {}
                parts[#parts+1] = '['
                for i = 1, #val do
                    if i > 1 then parts[#parts+1] = ',' end
                    parts[#parts+1] = jsonEncode(val[i])
                end
                parts[#parts+1] = ']'
                return table.concat(parts)
            else

                local parts = {}
                parts[#parts+1] = '{'
                local sortedKeys = {}
                for k in pairs(val) do sortedKeys[#sortedKeys+1] = k end
                table.sort(sortedKeys, function(a, b) return tostring(a) < tostring(b) end)
                local first = true
                for _, k in ipairs(sortedKeys) do
                    if not first then parts[#parts+1] = ',' end
                    first = false
                    parts[#parts+1] = '"' .. tostring(k) .. '":'
                    parts[#parts+1] = jsonEncode(val[k])
                end
                parts[#parts+1] = '}'
                return table.concat(parts)
            end
        end
        local ok, result = pcall(function()
            return jsonEncode(bhData)
        end)
        if ok and result then
            writefile(FOLDER_PREFIX .. fileName .. ".Build", result)
            return true, "BH"
        end
    end
    return false
end

local function convertMcLaren(rawData)

    local converted = {}
    local invertedBinds = {}
    SPRB_rawBinds = {}
    local idToKey = {}

    for blockName, blocks in pairs(rawData) do
        if type(blocks) == "table" and #blocks > 0 then
            local arr = {}
            for idx, bi in ipairs(blocks) do
                local entry = {}
                entry.ID = bi.ID
                entry.Transparency = bi.Transparency
                entry.Anchored = bi.Anchored
                entry.CanCollide = bi.CanCollide
                entry.CFrame = bi.CFrame
                entry.Size = bi.Size

                if bi.Color then
                    local hex = tostring(bi.Color):gsub("^#","")
                    local r = tonumber(hex:sub(1,2), 16) or 255
                    local g = tonumber(hex:sub(3,4), 16) or 255
                    local b = tonumber(hex:sub(5,6), 16) or 255
                    entry.Col = string.format("%.6f,%.6f,%.6f", r/255, g/255, b/255)
                end

                if bi.CastShadow ~= nil then
                    entry.ShowShadow = bi.CastShadow
                end

                if bi.MValues and type(bi.MValues) == "table" then
                    local numV, boolV = {}, {}
                    for k, v in pairs(bi.MValues) do
                        if type(v) == "number" then
                            numV[k] = v
                        elseif type(v) == "boolean" then
                            boolV[k] = v
                        else
                            numV[k] = v
                        end
                    end
                    if next(numV) then entry.NumberValues = numV end
                    if next(boolV) then entry.BoolValues = boolV end
                end

                if bi.SecCFrame then
                    entry.SecCFrame = bi.SecCFrame
                end

                local knownKeys = {ID=true, Transparency=true, Anchored=true, CanCollide=true,
                    CFrame=true, Size=true, Color=true, CastShadow=true, Binds=true, MValues=true, SecCFrame=true}
                local extra = {}
                for k, v in pairs(bi) do
                    if not knownKeys[k] then extra[k] = v end
                end
                if next(extra) then entry.ASUExtra = extra end
                arr[#arr+1] = entry

                if bi.ID then
                    idToKey[bi.ID] = {blockName = blockName, idx = idx}
                end

                if bi.Binds and type(bi.Binds) == "table" then
                    SPRB_rawBinds[#SPRB_rawBinds + 1] = {holder = bi.ID, holderName = blockName, rows = bi.Binds}
                end
            end
            converted[blockName] = arr
        end
    end

    -- SPRB: baglanti bicimini bul. Saf kumanda (switch/kol/dugme/koltuk) Binds tutuyorsa dosya "kumanda tutar" bicimindedir.
    local SPRB_pureCtl = { Switch = true, SwitchBig = true, Lever = true, Button = true, ButtonBig = true,
        CarSeat = true, Seat = true, PilotSeat = true, VehicleSeat = true, Chair = true, Throne = true }
    local SPRB_ctlHeld = false
    for _, hb in ipairs(SPRB_rawBinds) do
        if SPRB_pureCtl[hb.holderName] then SPRB_ctlHeld = true break end
    end
    local SPRB_nRows = 0
    for _, hb in ipairs(SPRB_rawBinds) do
        for _, bindRow in ipairs(hb.rows) do
            if type(bindRow) == "table" and bindRow[1] then
                SPRB_nRows = SPRB_nRows + 1
                local refID, bindName, bindValue = bindRow[1], bindRow[2], bindRow[3]
                local refKey = idToKey[refID]
                local refName = refKey and refKey.blockName
                local ctlHeldRow
                if SPRB_pureCtl[hb.holderName] then ctlHeldRow = true
                elseif refName and SPRB_pureCtl[refName] then ctlHeldRow = false
                else ctlHeldRow = SPRB_ctlHeld end
                if ctlHeldRow then
                    -- tutan = kumanda, satir = hedef
                    invertedBinds[hb.holder] = invertedBinds[hb.holder] or {}
                    table.insert(invertedBinds[hb.holder], {refID, bindName, bindValue})
                else
                    -- tutan = hedef, satir = kumanda (SoPeRa2'nin bildigi bicim)
                    invertedBinds[refID] = invertedBinds[refID] or {}
                    table.insert(invertedBinds[refID], {hb.holder, bindName, bindValue})
                end
            end
        end
    end
    SPRB_LastBindFormat = (SPRB_ctlHeld and "kumanda tutar" or "hedef tutar") .. " (" .. SPRB_nRows .. " satir)"
    SPRB_LastBindRows = SPRB_nRows

    for sourceID, bindList in pairs(invertedBinds) do
        local key = idToKey[sourceID]
        if key then
            local arr = converted[key.blockName]
            if arr and arr[key.idx] then
                arr[key.idx].BindTable = bindList
            end
        end
    end

    return converted
end

local function loadBuildFromFile(fileName)
    ensureFolder()
    local json
    local searchPaths = {FOLDER_PREFIX, FOLDER_PATH .. "/", "", "Build/", "BABFT/", "BABFT/Build/", "LxBuildStorage/"}
    -- SPRB: listede gorunen dosyanin tam yolu (alt klasorler dahil)
    local mapped = SPRB_BuildPaths and SPRB_BuildPaths[tostring(fileName):lower()]
    if mapped then pcall(function() if isfile(mapped) then json = readfile(mapped) end end) end
    for _, root in ipairs(json and {} or searchPaths) do
        local paths = {
            root .. fileName .. ".Build",
            root .. fileName .. ".build",
            root .. fileName .. ".json",
            root .. fileName .. ".bh",
            root .. fileName .. ".BH",
            root .. fileName .. ".txt",
            root .. fileName,
        }
        for _, p in ipairs(paths) do
            if isfile(p) then json = readfile(p) ; break end
        end
        if json then break end
    end
    if not json then return nil, nil end

    json = json:match("^%s*(.-)%s*$") or json
    if json:byte(1) == 0xEF and json:byte(2) == 0xBB and json:byte(3) == 0xBF then
        json = json:sub(4)
    end
    -- SPRB 52: luau.pro (Asu) LP bicimi: LP_META / LP_LIST / LP_BUILD
    if json:find("LP_BUILD", 1, true) then
        local body = json:match("LP_BUILD%s*(%b{})")
        local okL, decL = false, nil
        if body then okL, decL = pcall(function() return HttpService:JSONDecode(body) end) end
        if okL and type(decL) == "table" then
            local dataObj = (type(decL.b) == "table") and decL.b or decL
            local function s3(t)
                if type(t) == "table" and #t >= 3 then
                    return string.format("%.6f, %.6f, %.6f", tonumber(t[1]) or 0, tonumber(t[2]) or 0, tonumber(t[3]) or 0)
                end
                return t
            end
            local nB, nLeg = 0, 0
            for _, blist in pairs(dataObj) do
                if type(blist) == "table" then
                    for _, b in ipairs(blist) do
                        if type(b) == "table" then
                            nB = nB + 1
                            b.Position = s3(b.Position)
                            b.Rotation = s3(b.Rotation)
                            b.Size = s3(b.Size)
                            b.Color = s3(b.Color)
                            b.SecondaryPartPosition = s3(b.SecondaryPartPosition)
                            b.SecondaryPartRotation = s3(b.SecondaryPartRotation)
                            if b.Legacy == true then
                                if type(b.BoolValues) ~= "table" then b.BoolValues = {} end
                                b.BoolValues.Legacy = true
                                nLeg = nLeg + 1
                            end
                            b.Legacy = nil
                            b.Massless = nil
                        end
                    end
                end
            end
            SPRB_LastConvert = "LP (luau.pro) bicimi okundu: " .. nB .. " blok, Legacy " .. nLeg
            return dataObj, "Asu"
        end
        SPRB_LastConvert = "LP (luau.pro) bicimi COZULEMEDI"
        return nil, nil
    end

    if json:find("BuilderHub") or json:find("%[Build%]") then
        local buildLine = json:match("Build%s*=%s*(%b{})") or json:match("BBH_ENCODED:VA:%s*(%b{})")
        if buildLine then
            local okB, decB = pcall(function() return HttpService:JSONDecode(buildLine) end)
            if okB and decB and decB.b and type(decB.b) == "table" then
                local dataObj = decB.b
                for bn, blist in pairs(dataObj) do
                    if type(blist) == "table" then
                        for _, b in ipairs(blist) do
                            if type(b) == "table" then
                                if b.p then b.Position = b.p end
                                if b.r then b.Rotation = b.r end
                                if b.cl then b.Color = b.cl end
                                if b.sz then b.Size = b.sz end
                                if b.a ~= nil then b.Anchored = b.a end
                                if b.cc ~= nil then b.CanCollide = b.cc end
                                if b.ss ~= nil then b.ShowShadow = b.ss end
                                if b.i then b.ID = b.i end
                                if b.tr ~= nil and b.Transparency == nil then b.Transparency = b.tr end
                                b.p, b.r, b.cl, b.sz, b.a, b.cc, b.ss, b.i, b.tr = nil, nil, nil, nil, nil, nil, nil, nil, nil
                                if b.nv then b.NumberValues = b.nv end
                                if b.bd then b.BindTable = b.bd end
                            end
                        end
                    end
                end
                return dataObj, "Asu"
            end
        end
    end

    local ok, dec = pcall(function() return HttpService:JSONDecode(json) end)
    if not ok or not dec then
        local compacted = json:gsub("\r\n", " "):gsub("\n", " "):gsub("\r", " "):gsub("%s+", " ")
        ok, dec = pcall(function() return HttpService:JSONDecode(compacted) end)
    end
    if not ok or not dec then return nil, nil end

    if type(dec) == "table" and dec.Data and type(dec.Data) == "table" and not dec.format then
        local inner = dec.Data
        for _, v in pairs(inner) do
            if type(v) == "table" and #v > 0 and type(v[1]) == "table" then
                local fb = v[1]
                if fb.CFrame and (type(fb.CFrame) == "table" or type(fb.CFrame) == "string") then
                    return convertMcLaren(inner), "BH"
                end
            end
        end
    end
    if type(dec) == "table" and #dec >= 2 then
        local cats, dataObj = dec[1], dec[2]
        if type(cats) == "table" and type(dataObj) == "table" then
            for _, blocks in pairs(dataObj) do
                if type(blocks) == "table" and #blocks > 0 then
                    local fb = blocks[1]
                    if type(fb) == "table" and (fb.Position or fb.position) then
                        return dataObj, "Asu"
                    end
                end
            end
        end
    end
    if dec.format and dec.data then
        if dec.format == "Asu" then
            return dec.data, "Asu"
        end
        return dec.data, dec.format
    end

    if type(dec) == "table" and dec.b and type(dec.b) == "table" and dec.t then
        local dataObj = dec.b
        for _, blocks in pairs(dataObj) do
            if type(blocks) == "table" and #blocks > 0 then
                local fb = blocks[1]
                if type(fb) == "table" and (fb.p or fb.cl or fb.i) then
                    for bn, blist in pairs(dataObj) do
                        if type(blist) == "table" then
                            for _, b in ipairs(blist) do
                                if type(b) == "table" then
                                    if b.p then b.Position = b.p end
                                    if b.r then b.Rotation = b.r end
                                    if b.cl then b.Color = b.cl end
                                    if b.sz then b.Size = b.sz end
                                    if b.a ~= nil then b.Anchored = b.a end
                                    if b.cc ~= nil then b.CanCollide = b.cc end
                                    if b.ss ~= nil then b.ShowShadow = b.ss end
                                    if b.i then b.ID = b.i end
                                if b.tr ~= nil and b.Transparency == nil then b.Transparency = b.tr end
                                b.p, b.r, b.cl, b.sz, b.a, b.cc, b.ss, b.i, b.tr = nil, nil, nil, nil, nil, nil, nil, nil, nil
                                    if b.nv then b.NumberValues = b.nv end
                                    if b.sv then
                                        b.StringValues = b.sv
                                        if b.sv.ActionName then
                                            b.NumberValues = b.NumberValues or {}
                                        end
                                    end
                                    if b.bd then b.BindTable = b.bd end
                                end
                            end
                        end
                    end
                    return dataObj, "Asu"
                end
            end
        end
    end
    if type(dec) == "table" and not dec.format and #dec == 0 then
        local hasBlockData = false
        for _, v in pairs(dec) do
            if type(v) == "table" and #v > 0 and type(v[1]) == "table" then
                hasBlockData = true
                local fb = v[1]

                if fb.CFrame and type(fb.CFrame) == "string" then
                    return dec, "PRS"
                end

                if fb.CFrame and type(fb.CFrame) == "table" then
                    for _, blocks in pairs(dec) do
                        if type(blocks) == "table" then
                            for _, b in ipairs(blocks) do
                                if type(b) == "table" then
                                    if type(b.Size) == "table" then
                                        b.Size = table.concat({b.Size[1], b.Size[2], b.Size[3]}, ", ")
                                    end
                                    if b.MValues and type(b.MValues) == "table" then
                                        local mv_num, mv_bool = {}, {}
                                        for mk, mv in pairs(b.MValues) do
                                            if type(mv) == "boolean" then
                                                mv_bool[mk] = mv
                                            else
                                                mv_num[mk] = mv
                                            end
                                        end
                                        if next(mv_num) then b.NumberValues = mv_num end
                                        if next(mv_bool) then b.BoolValues = mv_bool end
                                    end
                                    if b.Binds then b.BindTable = b.Binds end
                                    if b.CastShadow ~= nil then b.ShowShadow = b.CastShadow end
                                end
                            end
                        end
                    end
                    return dec, "PRS"
                end

                if fb.Position or fb.position or fb.Pos or fb.pos then
                    return dec, "Asu"
                end
            end
        end
        if hasBlockData then
            return dec, "Asu"
        end
    end
    return dec, "PRS"
end

local _buildFilesCache = nil
local _buildFilesCacheTime = 0
-- ======================================================================
--  SPRB: Lexushub duz bicimi -> SoPeRa2 bicimi
-- ======================================================================
local SPRB_LX_BASE = { ID = true, CFrame = true, Size = true, Color = true, Col = true,
    Transparency = true, Anchored = true, CanCollide = true, CastShadow = true, ShowShadow = true,
    ControllerRef = true, ControllerRefs = true, ControllerRefIDs = true, BindTable = true,
    NumberValues = true, BoolValues = true, ASUExtra = true,
    SecondaryPartPosition = true, SecondaryPartRotation = true }

-- Lexushub alan adi -> v1 (SoPeRa2'nin dogru isledigi) alan adi, blok turune gore
local SPRB_LX_RENAME = {
    Piston = { Speed = "Speed", ExtendLength = "ExtendLength" },
    Motor = { MaxSpeed = "MaxSpeed", MotorTorque = "WheelTorque", ReverseSpin = "ReverseSpin" },
    Servo = { TargetAngle = "TargetAngle", ReverseRotation = "ReverseRotation",
        Servospeed = "ServoSpeed", ServoSpeed = "ServoSpeed", Torque = "ServoTorque", ServoTorque = "ServoTorque" },
}
-- bir turde anlamli, digerinde sifir olarak duran ayarlar
local SPRB_LX_FOREIGN = { MotorTorque = true, Torque = true, Servospeed = true, ServoSpeed = true,
    ServoTorque = true, MaxSpeed = true, TargetAngle = true, ReverseRotation = true,
    Speed = true, ExtendLength = true, PistonOn = true, ReverseSpin = true }
-- Lexushub'in yon kurallari: hedef turu -> baglanacak Bind adlari
local SPRB_LX_BINDS = {
    Piston = { "BindUp", "BindDown" },
    Motor = { "BindUp", "BindDown" }, FrontWheel = { "BindUp", "BindDown" }, BackWheel = { "BindUp", "BindDown" },
    Servo = { "BindLeft", "BindRight" },
    LightBulb = { "BindFire" },
}

local function SPRB_LxNum(x)
    if type(x) == "number" then return x end
    local str = tostring(x or "")
    local m, e = str:match("^%s*([%d%.%-]+):([%-]?%d+)%s*$")
    if m and e then return tonumber(m) * 10 ^ tonumber(e) end
    return tonumber(str)
end

local function SPRB_LxDecodeCF(cf)
    if type(cf) == "table" then return cf end
    if type(cf) ~= "string" then return nil end
    if cf:sub(1, 3) == "cf1" and LxBase64Decode and string.unpack then
        local ok, raw = pcall(LxBase64Decode, cf:sub(4))
        if ok and raw then
            local res = { pcall(string.unpack, ">dddddddddddd", raw) }
            if res[1] then
                local out = {}
                for i = 2, 13 do out[#out + 1] = res[i] end
                return out
            end
        end
        return nil
    end
    local out = {}
    for v in cf:gmatch("[^,]+") do local n = SPRB_LxNum(v) if n then out[#out + 1] = n end end
    if #out >= 12 then return out end
    return nil
end

function SPRB_IsLexusFlat(data)
    if type(data) ~= "table" then return false end
    for _, list in pairs(data) do
        if type(list) == "table" then
            for _, r in ipairs(list) do
                if type(r) == "table" then
                    if type(r.CFrame) == "string" and r.CFrame:sub(1, 3) == "cf1" then return true end
                    if r.ControllerRefIDs ~= nil then return true end
                    if r.Color ~= nil and r.Col == nil and type(r.Color) == "string" and r.Color:match("^#?%x%x%x%x%x%x$") then return true end
                end
            end
        end
    end
    return false
end

function SPRB_ConvertLexusFlat(data)
    local byId, stats = {}, { cf = 0, col = 0, set = 0, bind = 0 }
    for name, list in pairs(data) do
        if type(list) == "table" then
            local bare = tostring(name):gsub("%d+$", "")
            local rename = SPRB_LX_RENAME[bare] or {}
            for _, r in ipairs(list) do
                if type(r) == "table" then
                    if r.ID ~= nil then byId[tostring(r.ID)] = r end
                    -- konum
                    local cf = SPRB_LxDecodeCF(r.CFrame)
                    if cf and type(r.CFrame) == "string" then r.CFrame = cf stats.cf = stats.cf + 1 end
                    -- boyut (mantis:us bicimini duzelt)
                    if type(r.Size) == "string" then
                        local v = {}
                        for c in r.Size:gmatch("[^,]+") do v[#v + 1] = SPRB_LxNum(c) end
                        if #v == 3 and v[1] and v[2] and v[3] then
                            r.Size = string.format("%.6f,%.6f,%.6f", v[1], v[2], v[3])
                        end
                    end
                    -- renk
                    if r.Col == nil and type(r.Color) == "string" then
                        local hex = r.Color:gsub("^#", "")
                        if #hex == 6 then
                            r.Col = string.format("%.6f,%.6f,%.6f",
                                (tonumber(hex:sub(1, 2), 16) or 255) / 255,
                                (tonumber(hex:sub(3, 4), 16) or 255) / 255,
                                (tonumber(hex:sub(5, 6), 16) or 255) / 255)
                            stats.col = stats.col + 1
                        end
                    end
                    if r.ShowShadow == nil and r.CastShadow ~= nil then r.ShowShadow = r.CastShadow end
                    -- piston / motor / servo ayarlari -> v1 adlari
                    local nv, bv, extra = r.NumberValues or {}, r.BoolValues or {}, r.ASUExtra or {}
                    for k, v in pairs(r) do
                        if not SPRB_LX_BASE[k] then
                            local key = rename[k]
                            if bare == "Piston" and k == "PistonOn" then
                                nv.LastDirection = (v == true or v == 1) and 1 or 0
                                stats.set = stats.set + 1
                            elseif key then
                                if type(v) == "boolean" then bv[key] = v else nv[key] = SPRB_LxNum(v) or v end
                                stats.set = stats.set + 1
                            elseif SPRB_LX_FOREIGN[k] then
                                -- baska blok turune ait ayar (motordaki Torque vb.): gonderilmez
                            else
                                extra[k] = v
                            end
                        end
                    end
                    if next(nv) then r.NumberValues = nv end
                    if next(bv) then r.BoolValues = bv end
                    if next(extra) then r.ASUExtra = extra end
                end
            end
        end
    end
    -- baglantilar: ControllerRefIDs -> kontrolcunun BindTable'i
    for name, list in pairs(data) do
        local binds = SPRB_LX_BINDS[(tostring(name):gsub("%d+$", ""))]
        if binds and type(list) == "table" then
            for _, r in ipairs(list) do
                if type(r) == "table" and r.ID ~= nil and type(r.ControllerRefIDs) == "table" then
                    for _, cid in ipairs(r.ControllerRefIDs) do
                        local ctl = byId[tostring(cid)]
                        if ctl then
                            ctl.BindTable = ctl.BindTable or {}
                            for _, bn in ipairs(binds) do
                                local dup = false
                                for _, row in ipairs(ctl.BindTable) do
                                    if tostring(row[1]) == tostring(r.ID) and row[2] == bn then dup = true break end
                                end
                                if not dup then
                                    table.insert(ctl.BindTable, { r.ID, bn, -1 })
                                    stats.bind = stats.bind + 1
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return stats
end

do
    local _sprbRawLoad = loadBuildFromFile
    loadBuildFromFile = function(fileName)
        local lb, lf = _sprbRawLoad(fileName)
        if lb and lf ~= "Asu" and lf ~= "BH" and SPRB_IsLexusFlat(lb) then
            local ok, st = pcall(SPRB_ConvertLexusFlat, lb)
            if ok and st then
                SPRB_LastConvert = string.format("Lexushub bicimi cevrildi: konum %d, renk %d, ayar %d, baglanti %d",
                    st.cf, st.col, st.set, st.bind)
                print("[SPRB] " .. SPRB_LastConvert)
            end
        end
        return lb, lf
    end
end

-- SPRB C: dosyanin boyutu (degisti mi diye bakmak icin; cozmeden sadece okur)
function SPRB_FileLen(name)
    local n = nil
    pcall(function()
        local key = tostring(name):lower()
        local p = SPRB_BuildPaths and SPRB_BuildPaths[key]
        local cands = {}
        if p then cands[#cands + 1] = p end
        for _, root in ipairs({"", "Build/", "BABFT/", "BABFT/Build/", "LxBuildStorage/"}) do
            cands[#cands + 1] = root .. tostring(name)
            cands[#cands + 1] = root .. tostring(name) .. ".Build"
        end
        for _, c in ipairs(cands) do
            if isfile(c) then n = #readfile(c) break end
        end
    end)
    return n
end

local function getSavedBuilds()
    if _buildFilesCache and (tick() - _buildFilesCacheTime) < 300 then
        return _buildFilesCache
    end
    ensureFolder()
    local builds, seen = {}, {}
    local function scanDir(dir, depth)
        if depth > 3 then return end
        local ok, items = pcall(listfiles, dir)
        if not ok or type(items) ~= "table" then return end
        for _, fp in ipairs(items) do
            if isfolder(fp) then
                scanDir(fp, depth + 1)
            else
                local n = fp:match("([^/\\]+)%.Build$") or fp:match("([^/\\]+)%.build$")
                if n and not seen[n:lower()] then
                    table.insert(builds, n)
                    seen[n:lower()] = true
                    SPRB_BuildPaths = SPRB_BuildPaths or {}
                    SPRB_BuildPaths[n:lower()] = fp
                end
            end
        end
        task.wait()
    end
    scanDir("", 0)   -- SPRB: executor ana workspace klasorunden oku
    table.sort(builds, function(a, b) return a:lower() < b:lower() end)
    _buildFilesCache = builds
    _buildFilesCacheTime = tick()
    return builds
end

local function teleportCharacterTo(pos)
    local hrp = Character and Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    hrp.CFrame = CFrame.new(pos)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    return true
end

local function touchPart(part)
    local hrp = Character and Character:FindFirstChild("HumanoidRootPart")
    if not hrp or not part then return false end
    if firetouchinterest then
        pcall(function()
            firetouchinterest(hrp, part, 0)
            task.wait()
    firetouchinterest(hrp, part, 1)
        end)
        return true
    end
    return false
end

local function equipAllTools()
    local ch = Character or LocalPlayer.Character
    if not ch or not LocalPlayer:FindFirstChild("Backpack") then return end
    local buildToolNames = {"BuildingTool", "PaintingTool", "PropertiesTool", "ScalingTool", "DeleteTool", "TrowelTool", "BindTool"}
    for _, tool in pairs(LocalPlayer.Backpack:GetChildren()) do
        if tool:IsA("Tool") then
            local isBuild = false
            for _, bn in ipairs(buildToolNames) do
                if tool.Name == bn then isBuild = true; break end
            end
            if isBuild then
                pcall(function() tool.Parent = ch end)
            end
        end
    end
    task.wait(0.03)
    for _, tool in pairs(ch:GetChildren()) do
        if tool:IsA("Tool") then
            pcall(function() tool:Activate() end)
        end
    end
end

local function setStatus(text)
    if StatusLabelRef then StatusLabelRef.Text = text end
    if MiscStatusLabelRef then MiscStatusLabelRef.Text = text end
end

-- SPRB: Lexushub oto build'i bu iki fonksiyona global olarak ulasir
SPRB_EquipAllTools = equipAllTools
SPRB_SetStatus = setStatus

local function placeBlock(blockName, cframe, relativeTo)
    equipAllTools()
    local ch = Character or LocalPlayer.Character
    local tool = ch and ch:FindFirstChild("BuildingTool")
    if not tool then return false end
    relativeTo = relativeTo or getPlayerZone(LocalPlayer)
    if not relativeTo then return false end
    tool.RF:InvokeServer(
        blockName,
        getBlockID(blockName),
        relativeTo,
        relativeTo.CFrame:ToObjectSpace(cframe),
        true
    )
    return true
end

local function rescaleBlock(block, cf, sz)
    if not block or not block:FindFirstChild("PPart") then return false end
    equipAllTools()
    local ch = Character or LocalPlayer.Character
    local tool = ch and ch:FindFirstChild("ScalingTool")
    if not tool then return false end
    local ok = pcall(function()
        tool.RF:InvokeServer(block, sz, cf)
    end)
    if not ok then
        pcall(function() block.PPart.CFrame = cf end)
        return false
    end
    return true
end

local function paintBlock(block, color)
    if not block or not block:FindFirstChild("PPart") then return false end
    if block.PPart.Color == color then return true end
    equipAllTools()
    local ch = Character or LocalPlayer.Character
    local tool = ch and ch:FindFirstChild("PaintingTool")
    if not tool then return false end
    local ok = pcall(function()
        tool.RF:InvokeServer({block, color})
    end)
    return ok
end

local function moveBlock(block, cf)
    if not block or not block:FindFirstChild("PPart") then return false end
    equipAllTools()
    local ch = Character or LocalPlayer.Character
    local tool = ch and ch:FindFirstChild("ScalingTool")
    if not tool then
        pcall(function() block.PPart.CFrame = cf end)
        return true
    end
    local ok = pcall(function()
        tool.RF:InvokeServer(block, block.PPart.Size, cf)
    end)
    if not ok then
        pcall(function() block.PPart.CFrame = cf end)
    end
    return true
end


-- ======================================================================
--  KOPRU: Lexushub oto build'in bekledigi tek dis fonksiyon
-- ======================================================================
showNotification = function(opts)
    if type(opts) ~= "table" then return end
    local title = tostring(opts.Title or "")
    local body = tostring(opts.Content or opts.Text or "")
    local line = "  " .. title
    if body ~= "" then line = line .. " - " .. body end
    -- genel "Build Error" mesaji asil sebebin ustune yazmasin
    if title == "Build Error" and SPRB_LastBuildError and SPRB_LastBuildErrorAt
        and (tick() - SPRB_LastBuildErrorAt) < 3 then
        line = "  Build Error: " .. SPRB_LastBuildError
    end
    line = line:gsub("[\r\n]+", " ")
    if #line > 110 then line = line:sub(1, 107) .. "..." end
    if SPRB_SetStatus then pcall(SPRB_SetStatus, line) end
end

-- oto build hatalarinin asil sebebi normalde sadece konsola gider;
-- durum satirinda da gorunsun ki sorun olunca okunabilsin
do
    local _realWarn = warn
    warn = function(...)
        pcall(_realWarn, ...)
        local parts = {}
        for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
        local msg = table.concat(parts, " ")
        if msg:find("LoadBlocksToWorkspace failed", 1, true) and SPRB_SetStatus then
            local short = msg:gsub("^.-LoadBlocksToWorkspace failed:%s*", "")
            short = short:gsub("^[^:]*:%d+:%s*", "")
            if #short > 90 then short = short:sub(1, 87) .. "..." end
            SPRB_LastBuildError = short
            SPRB_LastBuildErrorAt = tick()
            pcall(SPRB_SetStatus, "  Build Error: " .. short)
        end
    end
end

-- ==========================================================================
--  LEXUSHUB OTO BUILD + INF BLOK
--  57 fonksiyon, Lexushub kaynagindan DEGISTIRILMEDEN alindi.
--  Tek istisna: asagidaki 3 tool fonksiyonunun govdesi SoPeRa2 yontemine
--  cevrildi (equipAllTools). Isimler ve imzalar ayni kaldi, bu yuzden
--  oto build kodunun geri kalani degisikligi gormez.
--  Hicbir ag erisimi yoktur.
-- ==========================================================================

-- oto build fonksiyonunun okudugu sabitler
INF_BLOCKS_ENABLED = false
ZERO_LAG_V1_ENABLED = false
AUTO_BUILDER_SPEED = AUTO_BUILDER_SPEED or 1000
BUILD_COMPRESSION_SILENT = true
ACTIVE_WORKSPACE_BUILD = false
BParts = ReplicatedStorage:WaitForChild("BuildingParts")
CONFIG = { FontFace = Enum.Font.Gotham }

-- oto build motorunun ust seviye degiskenleri (Lexushub)
Backpack = LocalPlayer and (LocalPlayer:FindFirstChild("Backpack") or LocalPlayer.Backpack)
Data = LocalPlayer and (LocalPlayer:FindFirstChild("Data") or LocalPlayer:WaitForChild("Data", 3))
TeamColorName = (LocalPlayer and LocalPlayer.TeamColor and LocalPlayer.TeamColor.Name) or "white"
Zone = Workspace and Workspace:FindFirstChild(TeamColorName .. "Zone")
Blocks = (Workspace and Workspace:FindFirstChild("Blocks")) or Workspace
selectedFolder = "All"
FILE_TIME_MANIFEST = "LxBuildStorage/.file_times.json"
saveBuilderSelection = nil
player = game.Players.LocalPlayer

local existingBP = Workspace:FindFirstChild("BuildPreview")
if existingBP and not existingBP:IsA("Model") then
	pcall(function() existingBP:Destroy() end)
	existingBP = nil
end
BuildPreview = existingBP or Instance.new("Model")
PreviewLoadSerial = 0
BuildPreview.Name = "BuildPreview"
BuildPreview.Parent = Workspace
PreviewPart = BuildPreview:FindFirstChild("PreviewPart") or Instance.new("Part")
PreviewPart.Name = "PreviewPart"
PreviewPart.Transparency = 1
PreviewPart.Anchored = true
PreviewPart.CanCollide = false
PreviewPart.Size = Vector3.new(5, 5, 5)
PreviewPart.CFrame = Zone and Zone.CFrame or CFrame.new(0, 10, 0)
PreviewPart.Parent = BuildPreview
RADIANS_TO_DEGREES = 57.295779513082323
DEFAULT_BLOCK_SIZE = Vector3.new(2, 2, 2)
BLOCK_MAGNITUDE = 0.1
AUTO_BUILDER_TARGET_BLOCKS_PER_SECOND = 813
AUTO_BUILDER_TARGET_REMOTES_PER_SECOND = 1205
AUTO_BUILDER_BLOCKS_PER_MS = AUTO_BUILDER_TARGET_BLOCKS_PER_SECOND
blocksPerBatch = AUTO_BUILDER_BLOCKS_PER_MS
Color3new = Color3.new
Vector3new = Vector3.new
CFramenew = CFrame.new
CFrameAng = CFrame.Angles
floor = math.floor
rad = math.rad
split = string.split
gsub = string.gsub
find = string.find
insert = table.insert
SetPrimaryPartCFrame = Instance.new("Model").SetPrimaryPartCFrame
FindFirstChild = Workspace.FindFirstChild
GetDescendants = Workspace.GetDescendants
GetChildren = Workspace.GetChildren
Clone = Workspace.Clone
ToEulerAnglesXYZ = CFrame.new().ToEulerAnglesXYZ
ToObjectSpace = CFrame.new().ToObjectSpace
selectedFile = nil
selectedPlayerName = LocalPlayer.Name
fileNameInput = ""
jsonInput = ""
paragraphs = {}
movementMultiplier = 1
sizeScale = 1
rotationAngles = { X = 0, Y = 0, Z = 0 }
selectedBlockType = nil
selectedInventoryBlock = nil

goldBuyable = {
	Sign = { price = 45, per = 1 },
	ParachuteBlock = { price = 45, per = 3 },
	SticksOfTNT = { price = 20, per = 1 },
	ShieldGenerator = { price = 150, per = 1 },
	Harpoon = { price = 200, per = 1 },
	BalloonBlock = { price = 45, per = 3 },
	Jetpack = { price = 350, per = 1 },
	Switch = { price = 50, per = 1 },
	Button = { price = 50, per = 1 },
	LightBulb = { price = 60, per = 3 },
	Camera = { price = 85, per = 1 },
	CameraDome = { price = 85, per = 1 },
	LockedDoor = { price = 30, per = 1 },
	MusicNote = { price = 40, per = 2 },
	Hinge = { price = 45, per = 3 },
	Delay = { price = 50, per = 2 },
	DelayBlock = { price = 50, per = 2 },
	Piston = { price = 65, per = 1 },
	Magnet = { price = 125, per = 1 },
	Rope = { price = 60, per = 3 },
	Bar = { price = 60, per = 3 },
	Suspension = { price = 60, per = 3 },
	Dynamite = { price = 20, per = 1 },
	SpikeTrap = { price = 25, per = 1 },
	Cannon = { price = 80, per = 1 },
	MiniGun = { price = 150, per = 1 },
	BigCannon = { price = 250, per = 1 },
	MountedSword = { price = 50, per = 1 },
	MountedFlintlocks = { price = 50, per = 1 },
	MountedCannon = { price = 50, per = 1 },
	WoodBlock = { price = 250, per = 50 },
	SmoothWoodBlock = { price = 250, per = 50 },
	GlassBlock = { price = 250, per = 25 },
	StoneBlock = { price = 275, per = 50 },
	FabricBlock = { price = 300, per = 50 },
	PlasticBlock = { price = 300, per = 50 },
	GrassBlock = { price = 300, per = 50 },
	SandBlock = { price = 300, per = 50 },
	RustedBlock = { price = 300, per = 50 },
	BouncyBlock = { price = 300, per = 50 },
	MetalBlock = { price = 325, per = 50 },
	ConcreteBlock = { price = 350, per = 50 },
	IceBlock = { price = 350, per = 50 },
	CoalBlock = { price = 375, per = 50 },
	BrickBlock = { price = 375, per = 50 },
	MarbleBlock = { price = 375, per = 50 },
	TitaniumBlock = { price = 400, per = 50 },
	ObsidianBlock = { price = 425, per = 50 },
	Seat = { price = 10, per = 1 },
	Throne = { price = 100, per = 1 },
	Helm = { price = 45, per = 1 },
	Window = { price = 25, per = 1 },
	Glue = { price = 15, per = 1 },
	Truss = { price = 125, per = 20 },
	["Steel I-Beam"] = { price = 325, per = 50 },
	Lamp = { price = 20, per = 1 },
	Wedge = { price = 10, per = 1 },
	CornerWedge = { price = 10, per = 1 },
	Torch = { price = 10, per = 1 },
	Mast = { price = 35, per = 1 },
	Chair = { price = 35, per = 1 },
	Flag = { price = 40, per = 1 },
	Step = { price = 50, per = 10 },
}

robuxOnly = {
	GoldenHarpoon = true,
	Portal = true,
	SonicJetTurbine = true,
	UltraJetpack = true,
	MegaThruster = true,
	NeonBlock = true,
}

volumeBasedBlocks = {}

for k, v2 in pairs(goldBuyable) do
	if v2.per and v2.per >= 10 then
		volumeBasedBlocks[k] = true
	end
end

blockDecals = {
	BalloonBlock = "rbxassetid://1916437856",
	BalloonStarBlock = "rbxassetid://1973706944",
	BrickBlock = "rbxassetid://1608273751",
	Button = "rbxassetid://1678033905",
	CaneBlock = "rbxassetid://1298643792",
	CaneRod = "rbxassetid://1298644378",
	Cannon = "rbxassetid://845567732",
	CarSeat = "rbxassetid://1863051164",
	Chair = "rbxassetid://924419491",
	ConcreteBlock = "rbxassetid://845565990",
	ConcreteRod = "rbxassetid://845564596",
	CornerWedge = "rbxassetid://845567909",
	FabricBlock = "rbxassetid://1608274294",
	FireworkD = "rbxassetid://7036614604",
	Flag = "rbxassetid://845563550",
	GlassBlock = "rbxassetid://1335289047",
	Glue = "rbxassetid://1887147909",
	GoldBlock = "rbxassetid://1678364253",
	Harpoon = "rbxassetid://2062877865",
	HugeMotor = "rbxassetid://1865438463",
	IceBlock = "rbxassetid://1608273971",
	Lever = "rbxassetid://1608273289",
	LifePreserver = "rbxassetid://958894042",
	MarbleBlock = "rbxassetid://845566206",
	MarbleRod = "rbxassetid://845564866",
	Mast = "rbxassetid://845566917",
	MegaThruster = "rbxassetid://1358894694",
	MetalBlock = "rbxassetid://845565844",
	MetalRod = "rbxassetid://845564481",
	Motor = "rbxassetid://9236142098",
	MysteryBox = "rbxassetid://2035087825",
	ObsidianBlock = "rbxassetid://1335288552",
	PlasticBlock = "rbxassetid://1609332225",
	Pumpkin = "rbxassetid://1105248393",
	RustedBlock = "rbxassetid://845565648",
	RustedRod = "rbxassetid://845564347",
	Seat = "rbxassetid://845567578",
	Servo = "rbxassetid://1863050474",
	Spring = "rbxassetid://1863049770",
	Star = "rbxassetid://1916677740",
	["Steel I-Beam"] = "rbxassetid://845566665",
	Step = "rbxassetid://845568429",
	StoneBlock = "rbxassetid://845565497",
	StoneRod = "rbxassetid://845564162",
	TNT = "rbxassetid://932196135",
	Throne = "rbxassetid://845567243",
	Thruster = "rbxassetid://1317812037",
	TitaniumBlock = "rbxassetid://845566458",
	TitaniumRod = "rbxassetid://845565080",
	Torch = "rbxassetid://5717267458",
	Truss = "rbxassetid://845568199",
	Wedge = "rbxassetid://845568062",
	Helm = "rbxassetid://845567402",
	Window = "rbxassetid://845563704",
	WinterThruster = "rbxassetid://1298650848",
	WoodBlock = "rbxassetid://845568340",
	WoodDoor = "rbxassetid://1191997076",
	WoodRod = "rbxassetid://845563975",
	WoodTrapDoor = "rbxassetid://1191997319",
	YellowChest = "rbxassetid://976448763",
	BouncyBlock = "rbxassetid://2293816241",
	Bread = "rbxassetid://2102742548",
	CandyBlue = "rbxassetid://7781285156",
	Plushie2 = "rbxassetid://2214257779",
	Plushie1 = "rbxassetid://2223411329",
	GrassBlock = "rbxassetid://2417963634",
	Lamp = "rbxassetid://2413603467",
	Candle = "rbxassetid://2413603938",
	ChestLegendary = "rbxassetid://4717828937",
	ChestRare = "rbxassetid://4717827311",
	ChestCommon = "rbxassetid://4717826099",
	ChestUncommon = "rbxassetid://4717826702",
	Cake = "rbxassetid://2103921305",
	CandyOrange = "rbxassetid://7781288646",
	CandyPurple = "rbxassetid://7781287748",
	ChestEpic = "rbxassetid://4717828261",
	SandBlock = "rbxassetid://2418018500",
	HalloweenThruster = "rbxassetid://2501530509",
	JetTurbineWinter = "rbxassetid://2690396507",
	NeonBlock = "rbxassetid://2690438936",
	JetTurbine = "rbxassetid://2592852037",
	PilotSeat = "rbxassetid://2592852717",
	SonicJetTurbine = "rbxassetid://2592851747",
	DualCaneHarpoon = "rbxassetid://2690396999",
	Firework = "rbxassetid://2042685042",
	FireworkB = "rbxassetid://7036612976",
	FireworkC = "rbxassetid://7036613636",
	SoccerBall = "rbxassetid://2732318916",
	BoxingGlove = "rbxassetid://2783557827",
	Heart = "rbxassetid://2855511869",
	CandyPink = "rbxassetid://7781284023",
	JetPack = "rbxassetid://3230273281",
	JetPackEaster = "rbxassetid://3230273718",
	Magnet = "rbxassetid://2910074282",
	CannonMount = "rbxassetid://7130971602",
	Gameboard = "rbxassetid://3162472457",
	GunMount = "rbxassetid://7130971085",
	SwordMount = "rbxassetid://7130969623",
	LockedDoor = "rbxassetid://3162472006",
	UltraThruster = "rbxassetid://3164908588",
	ShieldGenerator = "rbxassetid://3162472660",
	Piston = "rbxassetid://3162469425",
	SticksOfTNT = "rbxassetid://2511283148",
	CannonTurret = "rbxassetid://3162469847",
	Hinge = "rbxassetid://3162470626",
	TreasureSmall = "rbxassetid://5176251125",
	JetPackStar = "rbxassetid://3268106680",
	JetPackUltra = "rbxassetid://3268107303",
	Potions = "rbxassetid://3500449318",
	TreasureMedium = "rbxassetid://5176250512",
	HarpoonGold = "rbxassetid://3583968049",
	TreasureLarge = "rbxassetid://5176249676",
	Plushie3 = "rbxassetid://3591541892",
	Portal = "rbxassetid://3744399826",
	JetPackSteampunk = "rbxassetid://3838566130",
	BowMount = "rbxassetid://7131030442",
	KnightSwordMount = "rbxassetid://7131029546",
	LightningStaffMount = "rbxassetid://7131031163",
	JackOLantern = "rbxassetid://4079113414",
	PineTree = "rbxassetid://4210890467",
	CoalBlock = "rbxassetid://4539749508",
	Sign = "rbxassetid://4539749166",
	BoatMotorUltra = "rbxassetid://4539748713",
	BoatMotor = "rbxassetid://4539748155",
	BoatMotorWinter = "rbxassetid://4539748452",
	DragonEgg = "rbxassetid://4742940542",
	FrontWheel = "rbxassetid://4736855340",
	BackWheel = "rbxassetid://4736853414",
	FrontWheelCookie = "rbxassetid://4803870316",
	HugeBackWheel = "rbxassetid://4742770672",
	BackWheelCookie = "rbxassetid://4803870924",
	HugeFrontWheel = "rbxassetid://4742773097",
	Plushie4 = "rbxassetid://4918988544",
	Trophy1st = "rbxassetid://5299317467",
	Trophy2nd = "rbxassetid://5299318083",
	Trophy3rd = "rbxassetid://5299319293",
	HarpoonDragon = "rbxassetid://5740994229",
	BackWheelMint = "rbxassetid://6228838828",
	FrontWheelMint = "rbxassetid://6228838214",
	CameraDome = "rbxassetid://6218312957",
	Camera = "rbxassetid://6218312341",
	ToyBlock = "rbxassetid://5578285243",
	Switch = "rbxassetid://6361970614",
	LightBulb = "rbxassetid://6635725107",
	ParachuteBlock = "rbxassetid://6635488100",
	SwitchBig = "rbxassetid://6828907824",
	CannonEgg = "rbxassetid://6568169777",
	TrophyMaster = "rbxassetid://6876313983",
	FireworkA = "rbxassetid://7036591081",
	Delay = "rbxassetid://7743806268",
	CandyRed = "rbxassetid://7781250539",
	SnowballTurret = "rbxassetid://8452611946",
	CandyCaneSwordMount = "rbxassetid://8452610423",
	Note = "rbxassetid://8452606673",
	SmoothWoodBlock = "rbxassetid://8142306398",
	DomeCamera = "rbxassetid://6218312957",
	MusicNote = "rbxassetid://8452606673",
	BigCannon = "rbxassetid://845567732",
	Minigun = "rbxassetid://13899223441",
	SpikeTrap = "rbxassetid://13899223441",
	Dynamite = "rbxassetid://13899223441",
	Rope = "rbxassetid://13899223441",
	Bar = "rbxassetid://13899223441",
	Suspension = "rbxassetid://13899223441",
}

TeamPlots = {
	magenta = Workspace.MagentaZone,
	yellow = Workspace["New YellerZone"],
	black = Workspace.BlackZone,
	white = Workspace.WhiteZone,
	green = Workspace.CamoZone,
	blue = Workspace["Really blueZone"],
	red = Workspace["Really redZone"],
}

COMPACT_FIELD_CODES = {
	ID = "i",
	CFrame = "f",
	Rotation = "r",
	Position = "p",
	Size = "s",
	Color = "c",
	Transparency = "t",
	CanCollide = "cc",
	Anchored = "a",
	ShowShadow = "sh",
	CastShadow = "cs",
	PistonOn = "po",
	MaxSpeed = "ms",
	MaxForce = "mf",
	ExtendLength = "el",
	TargetAngle = "ta",
	ReverseRotation = "rr",
	ReverseSpin = "rs",
	WaitDuration = "wd",
	StringInput = "si",
}

-- ---------------------------------------------------------------------
--  DEGISTIRILEN KISIM: tool eline alma
--  Aletler SoPeRa2 yontemiyle (equipAllTools) ele alinir, ama SINIRLI:
--    * ayni anda tek bir equip calisir (paralel yerlestirme dongusu
--      yuzlerce kez ayni anda tetikleyemez)
--    * en fazla 1.5 saniyede bir tekrar edilir
--  Neden: Lexushub build sirasinda hotbar'i gizler; Roblox o anda eldeki
--  aletleri cantaya geri koyar. Sinirsiz olsaydi her blokta 7 alet tasinip
--  7 kez Activate edilirdi ve build kilitlenirdi.
--  RF her zaman beklemeden alinir: elde ise oradan, degilse cantadan
--  (Lexushub'in orijinal yolu). RF nesnesi aletin icinde oldugu icin
--  aletin nerede durdugu remote'u etkilemez.
-- ---------------------------------------------------------------------

SPRB_EquipBusy = false
SPRB_LastEquip = -1e9
SPRB_EQUIP_COOLDOWN = 1.5

SPRB_TryEquip = function(force)
	if SPRB_EquipBusy then return false end
	if not force and (tick() - SPRB_LastEquip) < SPRB_EQUIP_COOLDOWN then return false end
	if type(SPRB_EquipAllTools) ~= "function" then return false end
	SPRB_EquipBusy = true
	SPRB_LastEquip = tick()
	pcall(SPRB_EquipAllTools)
	SPRB_EquipBusy = false
	return true
end

local function SPRB_FindTool(name)
	local lp = game:GetService("Players").LocalPlayer
	if not lp then return nil, nil end
	local ch = lp.Character
	local held = ch and ch:FindFirstChild(name)
	if held and held:IsA("Tool") then return held, "char" end
	local bp = lp:FindFirstChildOfClass("Backpack") or lp:FindFirstChild("Backpack")
	local spare = bp and bp:FindFirstChild(name)
	if spare and spare:IsA("Tool") then return spare, "pack" end
	return nil, nil
end

SPRB_Sopera_EquipToolByName = function(arg)
	local tool, where = SPRB_FindTool(arg)
	if where == "char" then return tool end

	-- elde degil: SoPeRa2 yontemiyle ele almayi dene (sinirli)
	SPRB_TryEquip(tool == nil)

	local tool2, where2 = SPRB_FindTool(arg)
	return tool2 or tool
end

local function SPRB_RfOf(tool, propTool)
	if not tool then return nil end
	if propTool then
		return tool:FindFirstChild("SetPropertieRF")
			or tool:FindFirstChildWhichIsA("RemoteFunction")
			or tool:FindFirstChild("RF")
	end
	return tool:FindFirstChild("RF") or tool:FindFirstChildWhichIsA("RemoteFunction")
end

SPRB_Sopera_GetFreshToolRF = function(arg)
	-- RF beklemeden alinir: elde ise oradan, degilse cantadan (yield yok)
	local tool = SPRB_FindTool(arg)
	if not tool then tool = SPRB_Sopera_EquipToolByName(arg) end
	return SPRB_RfOf(tool, false)
end

SPRB_Sopera_GetFreshPropRF = function()
	local tool = SPRB_FindTool("PropertiesTool")
	if not tool then tool = SPRB_Sopera_EquipToolByName("PropertiesTool") end
	return SPRB_RfOf(tool, true)
end

-- ---------------------------------------------------------------------
--  Lexushub ORIJINAL tool fonksiyonlari (degistirilmeden). Varsayilan budur:
--  aleti ele almadan Backpack RF kullanir, BindTool icin Humanoid:EquipTool.
-- ---------------------------------------------------------------------
SPRB_Lexus_EquipToolByName = function(arg)
	local localPlayer = game:GetService("Players").LocalPlayer
	if not localPlayer then return nil end
	local character_ = localPlayer.Character
	if character_ then
		local v2 = character_:FindFirstChild(arg)
		if v2 and v2:IsA("Tool") then
			return v2
		end
	end
	local backpack_ = localPlayer:FindFirstChildOfClass("Backpack") or localPlayer:FindFirstChild("Backpack")
	local tool = backpack_ and backpack_:FindFirstChild(arg)
	if tool and tool:IsA("Tool") then
		if character_ then
			local humanoid_ = character_:FindFirstChildOfClass("Humanoid")
			if humanoid_ then
				pcall(function() humanoid_:EquipTool(tool) end)
			end
		end
		return (character_ and character_:FindFirstChild(arg)) or tool
	end
	return nil
end

SPRB_Lexus_GetFreshToolRF = function(arg)
	local localPlayer = game:GetService("Players").LocalPlayer
	if not localPlayer then return nil end
	local backpack_ = localPlayer:FindFirstChildOfClass("Backpack") or localPlayer:FindFirstChild("Backpack")
	local tool = backpack_ and backpack_:FindFirstChild(arg)
	if tool then
		local rf = tool:FindFirstChild("RF") or tool:FindFirstChildWhichIsA("RemoteFunction")
		if rf then return rf end
	end
	local character_ = localPlayer.Character
	tool = character_ and character_:FindFirstChild(arg)
	if tool then
		local rf = tool:FindFirstChild("RF") or tool:FindFirstChildWhichIsA("RemoteFunction")
		if rf then return rf end
	end
	tool = SPRB_Lexus_EquipToolByName(arg)
	if tool then
		return tool:FindFirstChild("RF") or tool:FindFirstChildWhichIsA("RemoteFunction")
	end
	return nil
end

SPRB_Lexus_GetFreshPropRF = function()
	local localPlayer = game:GetService("Players").LocalPlayer
	if not localPlayer then return nil end
	local character_ = localPlayer.Character
	local propertiesTool = (character_ and character_:FindFirstChild("PropertiesTool")) or (localPlayer:FindFirstChild("Backpack") and localPlayer.Backpack:FindFirstChild("PropertiesTool"))
	if propertiesTool then
		return propertiesTool:FindFirstChild("SetPropertieRF") or propertiesTool:FindFirstChildWhichIsA("RemoteFunction") or propertiesTool:FindFirstChild("RF")
	end
	propertiesTool = SPRB_Lexus_EquipToolByName("PropertiesTool")
	if propertiesTool then
		return propertiesTool:FindFirstChild("SetPropertieRF") or propertiesTool:FindFirstChildWhichIsA("RemoteFunction") or propertiesTool:FindFirstChild("RF")
	end
	return nil
end

-- secici: SETTINGS/BUILD'teki "Alet modu" dugmesi SPRB_TOOL_MODE'u degistirir
SPRB_TOOL_MODE = SPRB_TOOL_MODE or "lexus"

EquipToolByName = function(arg)
	if SPRB_TOOL_MODE == "sopera" then return SPRB_Sopera_EquipToolByName(arg) end
	return SPRB_Lexus_EquipToolByName(arg)
end

GetFreshToolRF = function(arg)
	if SPRB_TOOL_MODE == "sopera" then return SPRB_Sopera_GetFreshToolRF(arg) end
	return SPRB_Lexus_GetFreshToolRF(arg)
end

GetFreshPropRF = function()
	if SPRB_TOOL_MODE == "sopera" then return SPRB_Sopera_GetFreshPropRF() end
	return SPRB_Lexus_GetFreshPropRF()
end

-- --------------------------------------------------------------------
--  Buradan asagisi Lexushub kaynagindan oldugu gibi alinmistir.
-- --------------------------------------------------------------------

AlphabetDecode = function(arg)
	if type(arg) ~= "string" or arg:sub(1, 2) ~= "lx" or arg:sub(1, 3) == "lx2" or (#arg - 2) % 2 ~= 0 then
		return nil
	end
	local v2 = table.create(math.floor((#arg - 2) / 2))
	local n = 0

	for i = 3, #arg, 2 do
		local pos = ("abcdefghijklmnopqrstuvwxyz"):find(arg:sub(i, i), 1, true)
		local pos2 = ("abcdefghijklmnopqrstuvwxyz"):find(arg:sub(i + 1, i + 1), 1, true)
		if not pos or not pos2 or pos > 16 or pos2 > 16 then
			return nil
		end
		n += 1
		v2[n] = string.char((pos - 1) * 16 + pos2 - 1)
	end

	local ok2, result_2 = pcall(HttpService.JSONDecode, HttpService, table.concat(v2))
	return ok2 and result_2 or nil
end

BuildCompressionNotify = function(arg, arg2, arg3, arg4)
	if BUILD_COMPRESSION_SILENT then
		return
	end

	pcall(function()
		showNotification({ Title = arg, Content = arg2, Icon = arg3 or "loader", Duration = arg4 or 3 })
	end)
end

BuildCompressionRatio = function(arg, arg2)
	local n = math.max(1, tonumber(arg) or 0)
	local n2 = math.max(0, tonumber(arg2) or 0)
	local n3 = math.floor(n2 / n * 100 + 0.5)
	return string.format("%d KB -> %d KB (%d%% of source)", math.floor(n / 1024 + 0.5), math.floor(n2 / 1024 + 0.5), n3)
end

Color3ToHexString = function(arg)
	if typeof(arg) ~= "Color3" then
		return nil
	end
	local floor_ = math.floor
	local n = arg.B * 255 + 0.5
	return string.format("%02X%02X%02X", math.floor(arg.R * 255 + 0.5), math.floor(arg.G * 255 + 0.5), floor_(n))
end

ColorParse = function(arg, arg2)
	if typeof(arg) == "Color3" then
		return arg
	end

	if type(arg) ~= "string" then
		return arg2
	end

	if arg:sub(1, 1) == "#" then
		local str = arg:gsub("#", "")
		if #str == 6 then
			return Color3.new(tonumber(str:sub(1, 2), 16) / 255 or 0, tonumber(str:sub(3, 4), 16) / 255 or 0, tonumber(str:sub(5, 6), 16) / 255 or 0)
		end
	end

	local match, v2, v3 = arg:match("([^,]+),([^,]+),([^,]+)")

	if match and v2 and v3 then
		local num = tonumber(match)
		local num2 = tonumber(v2)
		local num3 = tonumber(v3)

		if num and num2 and num3 then
			if math.max(num, num2, num3) > 1 then
				num /= 255
				num2 /= 255
				num3 /= 255
			end

			local clamp = math.clamp
			return Color3.new(math.clamp(num, 0, 1), math.clamp(num2, 0, 1), clamp(num3, 0, 1))
		end
	end

	return arg2
end

CompactCopy = function(arg, arg2)
	if type(arg) == "number" then
		return CompactNumber(arg)
	end

	if type(arg) ~= "table" then
		return arg
	end
	local tbl = {}

	for k, v2 in pairs(arg) do
		tbl[arg2 and arg2[k] or k] = CompactCopy(v2, arg2)
	end

	return tbl
end

CompactLetters = function(arg)
	local n = math.max(0, math.floor(tonumber(arg) or 0))
	local str = ""

	repeat
		local n2 = n % 26
		str = ("abcdefghijklmnopqrstuvwxyz"):sub(n2 + 1, n2 + 1) .. str
		n = math.floor(n / 26) - 1
	until n < 0

	return str
end

CompactNumber = function(arg)
	local num = tonumber(arg)
	if not num then
		return num
	end
	return tonumber(string.format("%.12g", num)) or num
end

Create = function(arg, arg2)
	local instance = Instance.new(arg)

	for k, v2 in pairs(arg2) do
		instance[k] = v2
	end

	return instance
end

CreateLiveProgressNotification = function(arg, arg2)
	local frame = Instance.new("Frame")
	frame.Name = "ProgressNotification"
	frame.Size = UDim2.fromOffset(470, 330)
	frame.Position = UDim2.new(1, 30, 0, 84)
	frame.AnchorPoint = Vector2.new(1, 0)
	frame.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = true
	frame.Active = true
	frame.Parent = ScreenGui
	animateGuiIn(frame, 0.32)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 13)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Color3.fromRGB(255, 255, 255)
	uiStroke.Thickness = 2
	uiStroke.Transparency = 0.08
	uiStroke.Parent = frame
	local frame2 = Instance.new("Frame")
	frame2.Size = UDim2.new(1, -28, 0, 70)
	frame2.Position = UDim2.fromOffset(14, 9)
	frame2.BackgroundTransparency = 1
	frame2.Parent = frame
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "Title"
	textLabel.Size = UDim2.new(0, 165, 0, 26)
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = CONFIG.FontFace
	textLabel.TextSize = 18
	textLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.Text = "Progress"
	textLabel.Parent = frame2
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "ActiveBlockImage"
	imageLabel.Size = UDim2.fromOffset(22, 22)
	imageLabel.Position = UDim2.fromOffset(176, 2)
	imageLabel.BackgroundTransparency = 1
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Visible = false
	imageLabel.Parent = frame2
	local textLabel2 = Instance.new("TextLabel")
	textLabel2.Name = "ActiveBlockName"
	textLabel2.Size = UDim2.new(0, 120, 0, 22)
	textLabel2.Position = UDim2.fromOffset(202, 2)
	textLabel2.BackgroundTransparency = 1
	textLabel2.FontFace = CONFIG.FontFace
	textLabel2.TextSize = 11
	textLabel2.TextColor3 = Color3.fromRGB(220, 220, 220)
	textLabel2.TextXAlignment = Enum.TextXAlignment.Left
	textLabel2.TextTruncate = Enum.TextTruncate.AtEnd
	textLabel2.Visible = false
	textLabel2.Parent = frame2
	local textLabel3 = Instance.new("TextLabel")
	textLabel3.Name = "Subtitle"
	textLabel3.Size = UDim2.new(1, -45, 0, 23)
	textLabel3.Position = UDim2.fromOffset(0, 29)
	textLabel3.BackgroundTransparency = 1
	textLabel3.FontFace = CONFIG.FontFace
	textLabel3.TextSize = 12
	textLabel3.TextColor3 = Color3.fromRGB(190, 190, 190)
	textLabel3.TextXAlignment = Enum.TextXAlignment.Left
	textLabel3.TextTruncate = Enum.TextTruncate.AtEnd
	textLabel3.Text = "Preparing build..."
	textLabel3.Parent = frame2
	local textButton = Instance.new("TextButton")
	textButton.Name = "SizeButton"
	textButton.Size = UDim2.fromOffset(112, 24)
	textButton.Position = UDim2.new(1, -154, 0, 1)
	textButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	textButton.BorderSizePixel = 0
	textButton.Text = "Size: default ▼"
	textButton.TextColor3 = Color3.fromRGB(225, 225, 225)
	textButton.FontFace = CONFIG.FontFace
	textButton.TextSize = 10
	textButton.ZIndex = 20
	textButton.Parent = frame2
	Instance.new("UICorner", textButton).CornerRadius = UDim.new(0, 5)
	local frame3 = Instance.new("Frame")
	frame3.Name = "SizeMenu"
	frame3.Visible = false
	frame3.Size = UDim2.fromOffset(112, 124)
	frame3.Position = UDim2.new(1, -154, 0, 27)
	frame3.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
	frame3.BorderSizePixel = 0
	frame3.ZIndex = 30
	frame3.Parent = frame2
	Instance.new("UICorner", frame3).CornerRadius = UDim.new(0, 5)
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = frame3
	local textButton2 = Instance.new("TextButton")
	textButton2.Name = "MinimizeButton"
	textButton2.Size = UDim2.fromOffset(32, 26)
	textButton2.Position = UDim2.new(1, -32, 0, 0)
	textButton2.BackgroundTransparency = 1
	textButton2.Text = "—"
	textButton2.TextColor3 = Color3.fromRGB(225, 225, 225)
	textButton2.FontFace = CONFIG.FontFace
	textButton2.TextSize = 20
	textButton2.AutoButtonColor = false
	textButton2.Parent = frame2
	local textButton3 = Instance.new("TextButton")
	textButton3.Name = "DragHandle"
	textButton3.Size = UDim2.fromOffset(34, 26)
	textButton3.Position = UDim2.fromOffset(154, 0)
	textButton3.BackgroundTransparency = 1
	textButton3.Text = ""
	textButton3.TextColor3 = Color3.fromRGB(210, 210, 210)
	textButton3.FontFace = CONFIG.FontFace
	textButton3.TextSize = 19
	textButton3.AutoButtonColor = false
	textButton3.Active = true
	textButton3.ZIndex = 12
	textButton3.Parent = frame2
	local imageLabel2 = Instance.new("ImageLabel")
	imageLabel2.Name = "LucideFingerIcon"
	imageLabel2.BackgroundTransparency = 1
	imageLabel2.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel2.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel2.Size = UDim2.fromOffset(20, 20)
	imageLabel2.ScaleType = Enum.ScaleType.Fit
	imageLabel2.Image = "rbxassetid://92615117311099"
	imageLabel2.ImageColor3 = Color3.fromRGB(255, 255, 255)
	imageLabel2.Parent = textButton3
	local frame4 = Instance.new("Frame")
	frame4.Name = "Body"
	frame4.Size = UDim2.new(1, -28, 1, -88)
	frame4.Position = UDim2.fromOffset(14, 78)
	frame4.BackgroundTransparency = 1
	frame4.Parent = frame
	local textLabel4 = Instance.new("TextLabel")
	textLabel4.Name = "Notification"
	textLabel4.Size = UDim2.new(1, -112, 0, 22)
	textLabel4.Position = UDim2.fromOffset(0, 0)
	textLabel4.BackgroundTransparency = 1
	textLabel4.FontFace = CONFIG.FontFace
	textLabel4.TextSize = 12
	textLabel4.TextColor3 = Color3.fromRGB(210, 210, 210)
	textLabel4.TextXAlignment = Enum.TextXAlignment.Left
	textLabel4.TextTruncate = Enum.TextTruncate.AtEnd
	textLabel4.Text = "Waiting..."
	textLabel4.Parent = frame4
	local textLabel5 = Instance.new("TextLabel")
	textLabel5.Name = "EstimatedTime"
	textLabel5.Size = UDim2.fromOffset(150, 18)
	textLabel5.Position = UDim2.new(1, -220, 0, 29)
	textLabel5.BackgroundTransparency = 1
	textLabel5.FontFace = CONFIG.FontFace
	textLabel5.TextSize = 10
	textLabel5.TextColor3 = Color3.fromRGB(170, 170, 170)
	textLabel5.TextXAlignment = Enum.TextXAlignment.Right
	textLabel5.Text = "ETA: calculating..."
	textLabel5.Parent = frame4
	local textLabel6 = Instance.new("TextLabel")
	textLabel6.Size = UDim2.fromOffset(58, 22)
	textLabel6.Position = UDim2.new(1, -58, 0, 0)
	textLabel6.BackgroundTransparency = 1
	textLabel6.FontFace = CONFIG.FontFace
	textLabel6.TextSize = 13
	textLabel6.TextColor3 = Color3.fromRGB(245, 245, 245)
	textLabel6.TextXAlignment = Enum.TextXAlignment.Right
	textLabel6.Text = "0%"
	textLabel6.Parent = frame4
	local frame5 = Instance.new("Frame")
	frame5.Name = "MainTrack"
	frame5.Size = UDim2.new(1, 0, 0, 14)
	frame5.Position = UDim2.fromOffset(0, 27)
	frame5.BackgroundColor3 = Color3.fromRGB(3, 3, 3)
	frame5.BorderSizePixel = 0
	frame5.Parent = frame4
	Instance.new("UICorner", frame5).CornerRadius = UDim.new(0, 5)
	local frame6 = Instance.new("Frame")
	frame6.Name = "MainFill"
	frame6.Size = UDim2.new(0, 0, 1, 0)
	frame6.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	frame6.BorderSizePixel = 0
	frame6.Parent = frame5
	Instance.new("UICorner", frame6).CornerRadius = UDim.new(0, 5)
	local viewportFrame = Instance.new("ViewportFrame")
	viewportFrame.Name = "BuildPreview"
	viewportFrame.Size = UDim2.new(1, 0, 0, 145)
	viewportFrame.Position = UDim2.fromOffset(0, 51)
	viewportFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
	viewportFrame.BorderSizePixel = 0
	viewportFrame.Ambient = Color3.fromRGB(190, 190, 190)
	viewportFrame.LightColor = Color3.fromRGB(255, 255, 255)
	viewportFrame.LightDirection = Vector3.new(-1, -1, -1)
	viewportFrame.Parent = frame4
	Instance.new("UICorner", viewportFrame).CornerRadius = UDim.new(0, 7)
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Color = Color3.fromRGB(255, 255, 255)
	uiStroke2.Thickness = 1
	uiStroke2.Transparency = 0.35
	uiStroke2.Parent = viewportFrame
	local worldModel = Instance.new("WorldModel")
	worldModel.Parent = viewportFrame
	local camera = Instance.new("Camera")
	camera.FieldOfView = 35
	camera.Parent = viewportFrame
	viewportFrame.CurrentCamera = camera
	local scrollingFrame = Instance.new("ScrollingFrame")
	scrollingFrame.Name = "BlockList"
	scrollingFrame.Size = UDim2.new(1, 0, 1, -214)
	scrollingFrame.Position = UDim2.fromOffset(0, 211)
	scrollingFrame.BackgroundTransparency = 1
	scrollingFrame.BorderSizePixel = 0
	scrollingFrame.ScrollBarThickness = 5
	scrollingFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
	scrollingFrame.ScrollBarImageTransparency = 0.2
	scrollingFrame.ScrollingDirection = Enum.ScrollingDirection.Y
	scrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	scrollingFrame.Parent = frame4
	local uiListLayout2 = Instance.new("UIListLayout")
	uiListLayout2.Padding = UDim.new(0, 6)
	uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout2.Parent = scrollingFrame
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingRight = UDim.new(0, 8)
	uiPadding.Parent = scrollingFrame
	local tbl = {}
	local layoutOrder = 0

	local tbl2 = {
		BalloonBlock = "rbxassetid://1916437856",
		BalloonStarBlock = "rbxassetid://1973706944",
		BrickBlock = "rbxassetid://1608273751",
		Button = "rbxassetid://1678033905",
		CaneBlock = "rbxassetid://1298643792",
		CaneRod = "rbxassetid://1298644378",
		Cannon = "rbxassetid://845567732",
		CarSeat = "rbxassetid://1863051164",
		Chair = "rbxassetid://924419491",
		ConcreteBlock = "rbxassetid://845565990",
		ConcreteRod = "rbxassetid://845564596",
		CornerWedge = "rbxassetid://845567909",
		FabricBlock = "rbxassetid://1608274294",
		FireworkD = "rbxassetid://7036614604",
		Flag = "rbxassetid://845563550",
		GlassBlock = "rbxassetid://1335289047",
		Glue = "rbxassetid://1887147909",
		GoldBlock = "rbxassetid://1678364253",
		Harpoon = "rbxassetid://2062877865",
		HugeMotor = "rbxassetid://1865438463",
		IceBlock = "rbxassetid://1608273971",
		Lever = "rbxassetid://1608273289",
		LifePreserver = "rbxassetid://958894042",
		MarbleBlock = "rbxassetid://845566206",
		MarbleRod = "rbxassetid://845564866",
		Mast = "rbxassetid://845566917",
		MegaThruster = "rbxassetid://1358894694",
		MetalBlock = "rbxassetid://845565844",
		MetalRod = "rbxassetid://845564481",
		Motor = "rbxassetid://9236142098",
		MysteryBox = "rbxassetid://2035087825",
		ObsidianBlock = "rbxassetid://1335288552",
		PlasticBlock = "rbxassetid://1609332225",
		Pumpkin = "rbxassetid://1105248393",
		RustedBlock = "rbxassetid://845565648",
		RustedRod = "rbxassetid://845564347",
		Seat = "rbxassetid://845567578",
		Servo = "rbxassetid://1863050474",
		Spring = "rbxassetid://1863049770",
		Star = "rbxassetid://1916677740",
		["Steel I-Beam"] = "rbxassetid://845566665",
		Step = "rbxassetid://845568429",
		StoneBlock = "rbxassetid://845565497",
		StoneRod = "rbxassetid://845564162",
		TNT = "rbxassetid://932196135",
		Throne = "rbxassetid://845567243",
		Thruster = "rbxassetid://1317812037",
		TitaniumBlock = "rbxassetid://845566458",
		TitaniumRod = "rbxassetid://845565080",
		Torch = "rbxassetid://5717267458",
		Truss = "rbxassetid://845568199",
		Wedge = "rbxassetid://845568062",
		Helm = "rbxassetid://845567402",
		Window = "rbxassetid://845563704",
		WinterThruster = "rbxassetid://1298650848",
		WoodBlock = "rbxassetid://845568340",
		WoodDoor = "rbxassetid://1191997076",
		WoodRod = "rbxassetid://845563975",
		WoodTrapDoor = "rbxassetid://1191997319",
		YellowChest = "rbxassetid://976448763",
		BouncyBlock = "rbxassetid://2293816241",
		Bread = "rbxassetid://2102742548",
		CandyBlue = "rbxassetid://7781285156",
		Plushie2 = "rbxassetid://2214257779",
		Plushie1 = "rbxassetid://2223411329",
		GrassBlock = "rbxassetid://2417963634",
		Lamp = "rbxassetid://2413603467",
		Candle = "rbxassetid://2413603938",
		ChestLegendary = "rbxassetid://4717828937",
		ChestRare = "rbxassetid://4717827311",
		ChestCommon = "rbxassetid://4717826099",
		ChestUncommon = "rbxassetid://4717826702",
		Cake = "rbxassetid://2103921305",
		CandyOrange = "rbxassetid://7781288646",
		CandyPurple = "rbxassetid://7781287748",
		ChestEpic = "rbxassetid://4717828261",
		SandBlock = "rbxassetid://2418018500",
		HalloweenThruster = "rbxassetid://2501530509",
		JetTurbineWinter = "rbxassetid://2690396507",
		NeonBlock = "rbxassetid://2690438936",
		JetTurbine = "rbxassetid://2592852037",
		PilotSeat = "rbxassetid://2592852717",
		SonicJetTurbine = "rbxassetid://2592851747",
		DualCaneHarpoon = "rbxassetid://2690396999",
		Firework = "rbxassetid://2042685042",
		FireworkB = "rbxassetid://7036612976",
		FireworkC = "rbxassetid://7036613636",
		SoccerBall = "rbxassetid://2732318916",
		BoxingGlove = "rbxassetid://2783557827",
		Heart = "rbxassetid://2855511869",
		CandyPink = "rbxassetid://7781284023",
		JetPack = "rbxassetid://3230273281",
		JetPackEaster = "rbxassetid://3230273718",
		Magnet = "rbxassetid://2910074282",
		CannonMount = "rbxassetid://7130971602",
		Gameboard = "rbxassetid://3162472457",
		GunMount = "rbxassetid://7130971085",
		SwordMount = "rbxassetid://7130969623",
		LockedDoor = "rbxassetid://3162472006",
		UltraThruster = "rbxassetid://3164908588",
		ShieldGenerator = "rbxassetid://3162472660",
		Piston = "rbxassetid://3162469425",
		SticksOfTNT = "rbxassetid://2511283148",
		CannonTurret = "rbxassetid://3162469847",
		Hinge = "rbxassetid://3162470626",
		TreasureSmall = "rbxassetid://5176251125",
		JetPackStar = "rbxassetid://3268106680",
		JetPackUltra = "rbxassetid://3268107303",
		Potions = "rbxassetid://3500449318",
		TreasureMedium = "rbxassetid://5176250512",
		HarpoonGold = "rbxassetid://3583968049",
		TreasureLarge = "rbxassetid://5176249676",
		Plushie3 = "rbxassetid://3591541892",
		Portal = "rbxassetid://3744399826",
		JetPackSteampunk = "rbxassetid://3838566130",
		BowMount = "rbxassetid://7131030442",
		KnightSwordMount = "rbxassetid://7131029546",
		LightningStaffMount = "rbxassetid://7131031163",
		JackOLantern = "rbxassetid://4079113414",
		PineTree = "rbxassetid://4210890467",
		CoalBlock = "rbxassetid://4539749508",
		Sign = "rbxassetid://4539749166",
		BoatMotorUltra = "rbxassetid://4539748713",
		BoatMotor = "rbxassetid://4539748155",
		BoatMotorWinter = "rbxassetid://4539748452",
		DragonEgg = "rbxassetid://4742940542",
		FrontWheel = "rbxassetid://4736855340",
		BackWheel = "rbxassetid://4736853414",
		FrontWheelCookie = "rbxassetid://4803870316",
		HugeBackWheel = "rbxassetid://4742770672",
		BackWheelCookie = "rbxassetid://4803870924",
		HugeFrontWheel = "rbxassetid://4742773097",
		Plushie4 = "rbxassetid://4918988544",
		Trophy1st = "rbxassetid://5299317467",
		Trophy2nd = "rbxassetid://5299318083",
		Trophy3rd = "rbxassetid://5299319293",
		HarpoonDragon = "rbxassetid://5740994229",
		BackWheelMint = "rbxassetid://6228838828",
		FrontWheelMint = "rbxassetid://6228838214",
		CameraDome = "rbxassetid://6218312957",
		Camera = "rbxassetid://6218312341",
		ToyBlock = "rbxassetid://5578285243",
		Switch = "rbxassetid://6361970614",
		LightBulb = "rbxassetid://6635725107",
		ParachuteBlock = "rbxassetid://6635488100",
		SwitchBig = "rbxassetid://6828907824",
		CannonEgg = "rbxassetid://6568169777",
		TrophyMaster = "rbxassetid://6876313983",
		FireworkA = "rbxassetid://7036591081",
		Delay = "rbxassetid://7743806268",
		CandyRed = "rbxassetid://7781250539",
		SnowballTurret = "rbxassetid://8452611946",
		CandyCaneSwordMount = "rbxassetid://8452610423",
		Note = "rbxassetid://8452606673",
		SmoothWoodBlock = "rbxassetid://8142306398",
		DomeCamera = "rbxassetid://6218312957",
		MusicNote = "rbxassetid://8452606673",
		BigCannon = "rbxassetid://845567732",
		Minigun = "rbxassetid://13899223441",
		SpikeTrap = "rbxassetid://13899223441",
		Dynamite = "rbxassetid://13899223441",
		Rope = "rbxassetid://13899223441",
		Bar = "rbxassetid://13899223441",
		Suspension = "rbxassetid://13899223441",
	}

	ensureRow = function(arg3)
		local text = tostring(arg3 or "Unknown")
		if tbl[text] then
			return tbl[text]
		end
		layoutOrder += 1
		local frame7 = Instance.new("Frame")
		frame7.Name = text .. "Row"
		frame7.LayoutOrder = layoutOrder
		frame7.Size = UDim2.new(1, -8, 0, 64)
		frame7.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		frame7.BackgroundTransparency = 0.05
		frame7.BorderSizePixel = 0
		frame7.Parent = scrollingFrame
		Instance.new("UICorner", frame7).CornerRadius = UDim.new(0, 6)
		local imageLabel3 = Instance.new("ImageLabel")
		imageLabel3.Size = UDim2.fromOffset(36, 36)
		imageLabel3.Position = UDim2.fromOffset(10, 10)
		imageLabel3.BackgroundTransparency = 1
		imageLabel3.Image = tbl2[text] or tbl2[text:gsub("%d+$", "")] or ""
		imageLabel3.ImageColor3 = Color3.fromRGB(255, 255, 255)
		imageLabel3.ImageTransparency = 0
		imageLabel3.ScaleType = Enum.ScaleType.Fit
		imageLabel3.Parent = frame7
		local textLabel7 = Instance.new("TextLabel")
		textLabel7.Size = UDim2.new(0.55, 0, 0, 20)
		textLabel7.Position = UDim2.fromOffset(58, 7)
		textLabel7.BackgroundTransparency = 1
		textLabel7.FontFace = CONFIG.FontFace
		textLabel7.TextSize = 13
		textLabel7.TextColor3 = Color3.fromRGB(240, 240, 240)
		textLabel7.TextXAlignment = Enum.TextXAlignment.Left
		textLabel7.Text = text
		textLabel7.Parent = frame7
		local textLabel8 = Instance.new("TextLabel")
		textLabel8.Size = UDim2.new(0, 135, 0, 20)
		textLabel8.Position = UDim2.new(1, -145, 0, 7)
		textLabel8.BackgroundTransparency = 1
		textLabel8.FontFace = CONFIG.FontFace
		textLabel8.TextSize = 12
		textLabel8.TextColor3 = Color3.fromRGB(225, 225, 225)
		textLabel8.TextXAlignment = Enum.TextXAlignment.Right
		textLabel8.Text = "— / —"
		textLabel8.Parent = frame7
		local frame8 = Instance.new("Frame")
		frame8.Size = UDim2.new(1, -68, 0, 6)
		frame8.Position = UDim2.fromOffset(58, 33)
		frame8.BackgroundColor3 = Color3.fromRGB(2, 2, 2)
		frame8.BorderSizePixel = 0
		frame8.Parent = frame7
		Instance.new("UICorner", frame8).CornerRadius = UDim.new(0, 3)
		local frame9 = Instance.new("Frame")
		frame9.Size = UDim2.new(0, 0, 1, 0)
		frame9.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		frame9.BorderSizePixel = 0
		frame9.Parent = frame8
		Instance.new("UICorner", frame9).CornerRadius = UDim.new(0, 3)
		local textLabel9 = Instance.new("TextLabel")
		textLabel9.Size = UDim2.new(1, -68, 0, 17)
		textLabel9.Position = UDim2.fromOffset(58, 42)
		textLabel9.BackgroundTransparency = 1
		textLabel9.FontFace = CONFIG.FontFace
		textLabel9.TextSize = 10
		textLabel9.TextColor3 = Color3.fromRGB(155, 155, 155)
		textLabel9.TextXAlignment = Enum.TextXAlignment.Left
		textLabel9.Text = "Waiting for progress..."
		textLabel9.Parent = frame7
		tbl[text] = { Row = frame7, Count = textLabel8, Fill = frame9, Percent = textLabel9 }
		return tbl[text]
	end

	local textButton4 = Instance.new("TextButton")
	textButton4.Name = "AbortButton"
	textButton4.Size = UDim2.fromOffset(94, 30)
	textButton4.Position = UDim2.new(1, -94, 1, -30)
	textButton4.BackgroundColor3 = Color3.fromRGB(238, 238, 238)
	textButton4.BorderSizePixel = 0
	textButton4.Text = "Abort"
	textButton4.TextColor3 = Color3.fromRGB(15, 15, 15)
	textButton4.FontFace = CONFIG.FontFace
	textButton4.TextSize = 12
	textButton4.Parent = frame
	Instance.new("UICorner", textButton4).CornerRadius = UDim.new(0, 7)
	local flag = false
	local flag2 = false
	local n = 0
	local n2 = 0
	local tween_ = nil
	local str = "default"

	local tbl3 = {
		small = UDim2.fromOffset(360, 400),
		medium = UDim2.fromOffset(430, 500),
		large = UDim2.fromOffset(540, 680),
	}

	local udim2 = UDim2.fromOffset(470, 330)

	fitWindowToContent = function()
		if str ~= "default" or flag then
			return
		end
		local n3 = 0

		for _, v2 in pairs(tbl) do
			if v2.Row and v2.Row.Visible then
				n3 += 1
			end
		end

		udim2 = UDim2.fromOffset(470, math.clamp(300 + n3 * 70, 300, 600))
		frame.Size = udim2
	end

	applyWindowSize = function(arg3)
		str = arg3
		textButton.Text = "Size: " .. arg3 .. " ▼"
		frame3.Visible = false

		if arg3 == "default" then
			fitWindowToContent()
		else
			udim2 = tbl3[arg3]

			if not flag then
				frame.Size = udim2
			end
		end
	end

	for _, v2 in ipairs({ "large", "medium", "small", "default" }) do
		local textButton5 = Instance.new("TextButton")
		textButton5.Size = UDim2.new(1, 0, 0, 31)
		textButton5.BackgroundTransparency = 1
		textButton5.Text = v2
		textButton5.TextColor3 = Color3.fromRGB(235, 235, 235)
		textButton5.FontFace = CONFIG.FontFace
		textButton5.TextSize = 11
		textButton5.ZIndex = 31
		textButton5.Parent = frame3

		textButton5.Activated:Connect(function()
			applyWindowSize(v2)
		end)
	end

	textButton.Activated:Connect(function()
		frame3.Visible = not frame3.Visible
	end)

	local UserInputService_ = game:GetService("UserInputService")
	local flag3 = false
	local position_ = nil
	local position_2 = nil

	textButton3.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			flag3 = true
			position_ = input.Position
			position_2 = frame.Position
		end
	end)

	textButton3.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			flag3 = false
		end
	end)

	UserInputService_.InputChanged:Connect(function(input)
		if not flag3 then
			return
		end

		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local n3 = input.Position - position_
		frame.Position = UDim2.new(position_2.X.Scale, position_2.X.Offset + n3.X, position_2.Y.Scale, position_2.Y.Offset + n3.Y)
	end)

	textButton2.Activated:Connect(function()
		flag = not flag
		textButton2.Text = flag and "+" or "—"

		if flag then
			frame4.Visible = false
			textButton4.Visible = false
			TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(470, 55) }):Play()
		else
			if str == "default" then
				fitWindowToContent()
			end

			local tbl4 = { Size = udim2 }
			TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), tbl4):Play()

			task.delay(0.24, function()
				if frame.Parent and not flag then
					frame4.Visible = true
					textButton4.Visible = true
				end
			end)
		end
	end)

	abort = function()
		if flag2 then
			return
		end
		flag2 = true
		textButton4.Active = false
		textButton4.Text = "Stopping..."
		textButton4.BackgroundColor3 = Color3.fromRGB(255, 150, 120)

		if arg2 then
			pcall(arg2)
		end
	end

	textButton4.Activated:Connect(abort)
	-- SPRB: Stop Build butonunun ulasabilmesi icin disa aciliyor
	SPRB_LastAbort = abort

	progressObj = {
		Frame = frame,
		Title = textLabel,
		Message = textLabel3,
		Update = function(arg3, arg4)
			if arg3.Message and arg3.Message.Parent then
				arg3.Message.Text = tostring(arg4)
			end

			if textLabel4 and textLabel4.Parent then
				textLabel4.Text = tostring(arg4)
				textLabel4.TextTransparency = 0.2
				TweenService:Create(textLabel4, TweenInfo.new(0.18), { TextTransparency = 0 }):Play()
			end
		end,
		Notify = function(arg3, arg4)
			arg3:Update(arg4)
		end,
		SetState = function(arg3, arg4, arg5)
			if arg5 then
				arg3:Update(arg5)
			end
		end,
		SetPreview = function(arg3, arg4, arg5)
			for _, child in ipairs(worldModel:GetChildren()) do
				child:Destroy()
			end

			if not arg4 or #arg4 == 0 then
				camera.CFrame = CFrame.lookAt(Vector3.new(0, 4, 12), Vector3.zero)
				return
			end
			local n3 = math.min(#arg4, 350)
			local vector = Vector3.new(math.huge, math.huge, math.huge)
			local vector2 = Vector3.new(-math.huge, -math.huge, -math.huge)

			for i = 1, n3 do
				local v2 = arg4[i]
				local position_3 = v2.CFrame.Position
				local n4 = (v2.Size or Vector3.one) * 0.5
				vector = Vector3.new(math.min(vector.X, position_3.X - n4.X), math.min(vector.Y, position_3.Y - n4.Y), math.min(vector.Z, position_3.Z - n4.Z))
				vector2 = Vector3.new(math.max(vector2.X, position_3.X + n4.X), math.max(vector2.Y, position_3.Y + n4.Y), math.max(vector2.Z, position_3.Z + n4.Z))
			end

			local n4 = (vector + vector2) / 2
			local n5 = math.max((vector2 - vector).Magnitude, 4)
			local model = Instance.new("Model")
			model.Name = "BuildPreviewModel"
			model.Parent = worldModel

			for i = 1, n3 do
				local v2 = arg4[i]
				local cFrame = v2.CFrame
				local part = Instance.new("Part")
				part.Name = "PreviewPart"
				part.Anchored = true
				part.CanCollide = false
				part.CastShadow = false
				part.Size = v2.Size or Vector3.one
				local cframe = CFrame.fromMatrix(Vector3.zero, cFrame.XVector, cFrame.YVector, cFrame.ZVector)
				part.CFrame = CFrame.new(cFrame.Position - n4) * cframe
				part.Color = arg5 and arg5[i] or Color3.fromRGB(180, 180, 180)
				part.Transparency = math.clamp(tonumber(v2.Transparency) or 0, 0, 0.85)
				part.Parent = model

				if i % 50 == 0 then
					task.wait()
				end
			end

			model.PrimaryPart = model:FindFirstChildWhichIsA("BasePart")
			local n6 = 0
			local n7 = 1
			local flag4 = false
			local n8 = 0

			updateCamera = function()
				local n9 = math.max(n5 * 0.92, 5) / n7
				camera.CFrame = CFrame.lookAt(Vector3.new(n9 * 0.95, n9 * 0.58, n9), Vector3.zero)
				camera.FieldOfView = 38
			end

			viewportFrame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					flag4 = true
					n8 = input.Position.X
				end
			end)

			viewportFrame.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					flag4 = false
				end
			end)

			viewportFrame.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseWheel then
					n7 = math.clamp(n7 * (1 - input.Position.Z * 0.14), 0.5, 5)
					updateCamera()
				elseif flag4 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					local n9 = input.Position.X - n8
					n8 = input.Position.X
					n6 -= n9 * 0.012
					model:PivotTo(CFrame.Angles(0, n6, 0))
				end
			end)

			game:GetService("UserInputService").TouchPinch:Connect(function(arg6, arg7)
				if viewportFrame.Visible then
					n7 = math.clamp(n7 * arg7, 0.5, 5)
					updateCamera()
				end
			end)

			updateCamera()
		end,
		SetBlockTotals = function(arg3, arg4, arg5)
			local v2 = pairs
			arg4 = arg4 or {}

			for k, v3 in v2(arg4) do
				local v4 = ensureRow(k)
				local n3 = math.max(tonumber(v3) or 0, 0)
				local n4 = math.max(tonumber(arg5 and arg5[k]) or 0, 0)
				v4.Count.Text = string.format("Have %d / Need %d", n4, n3)
				v4.Percent.Text = string.format("Inventory: %.0f%%", n3 > 0 and math.clamp(n4 / n3, 0, 1) * 100 or 100)
				v4.Fill.Size = UDim2.new(n3 > 0 and math.clamp(n4 / n3, 0, 1) or 1, 0, 1, 0)
			end

			fitWindowToContent()
		end,
		SetBlockProgress = function(arg3, arg4, arg5, arg6, arg7)
			local now = os.clock()
			local n3 = math.max(0, tonumber(arg5) or 0)
			local n4 = math.max(tonumber(arg6) or 1, 1)
			if n3 < n4 and now - n < 0.08 then
				return
			end
			n = now
			local v2 = ensureRow(arg4)
			imageLabel.Image = type(GetBlockImage) == "function" and GetBlockImage(arg4) or ""
			imageLabel.Visible = imageLabel.Image ~= ""
			textLabel2.Text = ":" .. tostring(arg4)
			textLabel2.Visible = true
			local n5 = math.clamp(n3 / n4, 0, 1)
			v2.Count.Text = string.format("Placed %d / %d", n3, n4)
			v2.Percent.Text = string.format("Build: %.0f%%%s", n5 * 100, arg7 and " • " .. tostring(arg7) or "")
			TweenService:Create(v2.Fill, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(n5, 0, 1, 0) }):Play()
		end,
		SetProgress = function(arg3, arg4, arg5, arg6)
			local n3 = math.max(0, tonumber(arg4) or 0)
			local n4 = math.max(tonumber(arg5) or 1, 1)
			local n5 = math.clamp(n3 / n4, 0, 1)
			TweenService:Create(frame6, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(n5, 0, 1, 0) }):Play()
			textLabel6.Text = string.format("%.0f%%", n5 * 100)
			arg3:Update(string.format("%s: %d/%d", arg6 or "Working", n3, n4))
		end,
		SetBulkProgress = function(arg3, arg4, arg5, arg6)
			local n3 = math.max(0, tonumber(arg4) or 0)
			local n4 = math.max(tonumber(arg5) or 1, 1)
			local now = os.clock()
			if n3 < n4 and now - n2 < 0.04 then
				return
			end
			n2 = now
			local n5 = math.clamp(n3 / n4, 0, 1)

			if tween_ then
				pcall(function()
					tween_:Cancel()
				end)
			end

			tween_ = TweenService:Create(frame6, TweenInfo.new(n3 >= n4 and 0.28 or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(n5, 0, 1, 0) })
			tween_:Play()
			textLabel6.Text = string.format("%.0f%%", n5 * 100)
			arg3:Update(string.format("%s: %.0f%% (%d/%d)", arg6 or "Bulk work", n5 * 100, n3, n4))
		end,
		SetError = function(arg3, arg4)
			arg3:SetState("Error", "ERROR: " .. tostring(arg4))
		end,
		Destroy = function(arg3)
			if not arg3.Frame or not arg3.Frame.Parent then
				return
			end

			if tween_ then
				pcall(function()
					tween_:Cancel()
				end)
			end

			local frame7 = arg3.Frame
			TweenService:Create(frame7, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), { Position = UDim2.new(1, 30, 0, 84) }):Play()

			fadeGuiOut(frame7, 0.26, function()
				if frame7 and frame7.Parent then
					frame7:Destroy()
				end
			end)
		end,
	}

	TweenService:Create(frame, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(1, -20, 0, 84) }):Play()
	return progressObj
end

DecodeCompactBuildData = function(arg)
	if type(arg) == "string" then
		local v2

		if arg:sub(1, 3) == "lxz" then
			BuildCompressionNotify("Decoding build", "Reading native Zstandard payload...", "loader", 3)
			v2 = ZstdDecompress(arg)
			if not v2 then
				return nil
			end
		elseif arg:sub(1, 3) == "lxc" or arg:sub(1, 4) == "lxb2" then
			BuildCompressionNotify("Decoding build", "Reading internal binary compressed payload...", "loader", 3)
			v2 = LxDecompress(arg)
			if not v2 then
				return nil
			end
		else
			if arg:sub(1, 3) == "lxm" then
				BuildCompressionNotify("Decoding build", "Reading minified payload...", "loader", 3)
				local ok2, result_2 = pcall(HttpService.JSONDecode, HttpService, arg:sub(4))
				if not ok2 then
					return nil
				end
				return ExpandBuildData(result_2)
			end

			if arg:sub(1, 3) == "lx2" or arg:sub(1, 3) == "lx3" then
				v2 = XorDecode(arg)
				if not v2 then
					return nil
				end
			else
				local ok2, result_2 = pcall(HttpService.JSONDecode, HttpService, arg)
				if ok2 and type(result_2) == "table" then
					return ExpandBuildData(result_2)
				end
				v2 = AlphabetDecode(arg)
				if not v2 then
					return nil
				end
			end
		end

		local ok2
		ok2, arg = pcall(HttpService.JSONDecode, HttpService, v2)
		if not ok2 then
			return nil
		end
	end

	return ExpandBuildData(arg)
end

DecodeLuauproBuildData = function(arg)
	if type(arg) ~= "string" then
		return nil
	end

	if not arg:find("LP_BUILD", 1, true) then
		return nil
	end
	local match = arg:match("LP_BUILD%s*(%b{})")
	if not match then
		return nil
	end
	local ok2, result_2 = pcall(HttpService.JSONDecode, HttpService, match)
	if not ok2 or typeof(result_2) ~= "table" then
		return nil
	end
	return result_2.b or result_2
end

Encode = function(arg, arg2, arg3, arg4)
	local tbl = {}
	local tbl2 = {}

	if type(arg4) == "function" then
		pcall(arg4, 0, #arg, "Preparing")
	end

	for i, v2 in ipairs(arg) do
		tbl2[v2] = i
	end

	local v2 = GetPlot(arg2)
	if not v2 then
		warn("Encode: Player plot not found!")
		return "{}"
	end

	for i, v3 in ipairs(arg) do
		if i % 100 == 0 then
			task.wait()

			if type(arg4) == "function" then
				pcall(arg4, i, #arg, "Reading blocks")
			end
		end

		local pPart = v3:FindFirstChild("PPart")

		if pPart and pPart:IsA("BasePart") then
			local name = v3.Name
			tbl[name] = tbl[name] or {}
			local v4 = v2.CFrame:ToObjectSpace(pPart.CFrame)
			local color_ = BParts[name] and BParts[name]:FindFirstChild("PPart") and BParts[name].PPart.Color or Color3.new(1, 1, 1)
			local tbl3 = { ID = tbl2[v3] or i, CFrame = PackCFrameData(v4), Size = VecShort(pPart.Size) }
			local flag = name == "Suspension" or name == "Bar" or name == "Rope"
			local secondaryPart = nil

			if flag then
				secondaryPart = v3:FindFirstChild("SecondaryPart", true)
			end

			local primaryPart = nil

			if secondaryPart then
				if secondaryPart:IsA("BasePart") then
					primaryPart = secondaryPart
				else
					primaryPart = nil

					if secondaryPart:IsA("Model") then
						primaryPart = secondaryPart.PrimaryPart or secondaryPart:FindFirstChildWhichIsA("BasePart", true)
					end
				end
			end

			if primaryPart then
				local v5 = v2.CFrame:ToObjectSpace(primaryPart.CFrame)
				tbl3.SecondaryPartPosition = VecShort(v5.Position)
				tbl3.SecondaryPartRotation = GetStringAngles(v5)
			end

			if pPart.Color ~= color_ then
				tbl3.Color = Color3ToHexString(pPart.Color)
			end

			if pPart.CastShadow ~= nil then
				tbl3.CastShadow = pPart.CastShadow
			end

			if pPart.CanCollide ~= nil then
				tbl3.CanCollide = pPart.CanCollide
			end

			if pPart.Anchored ~= nil then
				tbl3.Anchored = pPart.Anchored
			end

			local controllerRefs = {}
			local controllerRefIDs = {}

			for _, descendant in ipairs(v3:GetDescendants()) do
				if descendant.Name == "ControllerRef" and (descendant:IsA("ObjectValue") or descendant:IsA("StringValue")) then
					local value_ = descendant.Value

					if typeof(value_) == "Instance" then
						local v5 = tbl2[value_]

						if v5 then
							table.insert(controllerRefIDs, v5)
						end

						value_ = value_.Name
					end

					local str = tostring(value_ or "")

					if str ~= "" then
						local flag2 = false

						for _, controllerRef in ipairs(controllerRefs) do
							if controllerRef == str then
								flag2 = true
								break
							end
						end

						if not flag2 then
							table.insert(controllerRefs, str)
						end
					end
				end
			end

			if #controllerRefs == 1 then
				tbl3.ControllerRef = controllerRefs[1]
			elseif #controllerRefs > 1 then
				tbl3.ControllerRefs = controllerRefs
			end

			if #controllerRefIDs > 0 then
				tbl3.ControllerRefIDs = controllerRefIDs
			end

			local v5 = EncodeCustomProperties(v3)

			if v5 then
				for k, v6 in pairs(v5) do
					tbl3[k] = v6
				end
			end

			table.insert(tbl[name], tbl3)
		end
	end

	local ok2, result_2 = pcall(function()
		if type(arg4) == "function" then
			pcall(arg4, #arg, #arg, arg3 and "Minifying" or "Encoding JSON")
		end

		if arg3 then
			BuildCompressionNotify("Minifying build", "Shortening build keys and numbers...", "loader", 3)
		end

		local json = HttpService:JSONEncode(arg3 and MinifyBuildData(tbl) or tbl)

		if type(arg4) == "function" then
			pcall(arg4, #arg, #arg, arg3 and "Compressing" or "Encoding complete")
		end

		if not arg3 then
			return json
		end
		BuildCompressionNotify("Compressing build", "Trying native Zstandard...", "loader", 3)
		local v3, v4 = ZstdCompress(json)
		if v3 then
			BuildCompressionNotify("Compression complete", "Native Zstandard: " .. BuildCompressionRatio(#json, #v3), "check", 4)
			return v3
		end
		BuildCompressionNotify("Compressing failed", "Native Zstd: " .. tostring(v4 or "unknown reason") .. ". Trying internal compressor...", "triangle-alert", 4)
		local v5, v6 = LxCompress(json)
		if v5 then
			BuildCompressionNotify("Compression complete", "Internal codec: " .. BuildCompressionRatio(#json, #v5), "check", 4)
			return v5
		end
		local str = "lxm" .. json
		BuildCompressionNotify("Compressing failed", "Internal codec: " .. tostring(v6 or "unknown reason") .. ". Minified fallback: " .. BuildCompressionRatio(#json, #str), "triangle-alert", 5)
		return str
	end)

	if ok2 then
		return result_2
	end
	warn("Encode: Failed to JSONEncode -", result_2)
	return "{}"
end

EncodeCustomProperties = function(arg)
	local tbl = {}

	local function fn(arg2)
		local v2 = arg:FindFirstChild(arg2)

		if v2 then
			local v3 = GetCustomValue(v2)
			if v3 ~= nil then
				return v3
			end
		end

		for _, v3 in ipairs({ "NumberValues", "BoolValues", "StringValues" }) do
			local v4 = arg:FindFirstChild(v3)
			v4 = v4 and v4:FindFirstChild(arg2)

			if v4 then
				local v5 = GetCustomValue(v4)
				if v5 ~= nil then
					return v5
				end
			end
		end

		return nil
	end

	for _, v2 in ipairs({
		"MaxSpeed",
		"MaxForce",
		"Speed",
		"ExtendLength",
		"LastDirrection",
		"LastDirection",
		"TargetAngle",
		"ReverseRotation",
		"ReverseSpin",
		"WaitDuration",
		"StringInput",
		"ServoTorque",
		"WheelTorque",
		"Damping",
		"Stiffness",
		"MinLength",
		"MaxLength",
		"TargetLength",
	}) do
		local v3 = fn(v2)

		if v3 ~= nil then
			tbl[v2] = v3
		end
	end

	local ReverseRotation = fn("ReverseRotation")
	local ReverseSpin = fn("ReverseSpin")

	if ReverseRotation ~= nil then
		tbl.ReverseRotation = ReverseRotation
	end

	if ReverseSpin ~= nil then
		tbl.ReverseSpin = ReverseSpin
	end

	local pPart = arg:FindFirstChild("PPart")

	if pPart then
		local hingeConstraint = pPart:FindFirstChild("HingeConstraint")

		if hingeConstraint and hingeConstraint:IsA("HingeConstraint") then
			local v2 = SafeNumber(hingeConstraint.ServoMaxTorque)
			local v3 = SafeNumber(hingeConstraint.MotorMaxTorque)
			local v4 = SafeNumber(hingeConstraint.AngularSpeed)

			if v2 then
				tbl.Torque = v2
			end

			if v3 then
				tbl.MotorTorque = v3
			end

			if v4 then
				tbl.Servospeed = v4
			end
		end
	end

	local name = arg.Name
	transMod = arg:FindFirstChild("TransparencyModifier", true)

	blockNames = {
		Switch = true,
		Piston = true,
		Button = true,
		Note = true,
		Magnet = true,
		Hinge = true,
		ShieldGenerator = true,
		Portal = true,
		BoatMotor = true,
		Delay = true,
		JetPack = true,
		Seat = true,
		GlassBlock = true,
	}

	normalizeTransparency = function(arg2)
		if arg2 == nil then
			return 0
		end

		if typeof(arg2) == "string" then
			local v2 = string.gsub(string.gsub(arg2, "%%", ""), "^%s*(.-)%s*$", "%1")
			arg2 = tonumber(v2)
		end

		if typeof(arg2) ~= "number" then
			return 0
		end

		if arg2 > 1 then
			arg2 /= 100
		end

		return math.clamp(SafeNumber(arg2), 0, 1)
	end

	findTransparencyAttribute = function(arg2)
		if not arg2 then
			return nil
		end
		local parent = arg2

		while parent do
			local attribute = parent:GetAttribute("Transparency")
			if attribute ~= nil then
				return attribute
			end
			parent = parent.Parent
		end

		for _, descendant in ipairs(arg2:GetDescendants()) do
			local attribute = descendant:GetAttribute("Transparency")
			if attribute ~= nil then
				return attribute
			end
		end

		return nil
	end

	transparency = nil

	if blockNames[name] then
		transparency = findTransparencyAttribute(arg)
	end

	if transparency == nil then
		transparency = findTransparencyAttribute(arg)
	end

	if transparency == nil and transMod and transMod:IsA("NumberValue") then
		transparency = transMod.Value
	end

	if transparency == nil and pPart then
		transparency = pPart.Transparency
	end

	tbl.Transparency = normalizeTransparency(transparency)

	if arg.Name == "Piston" then
		local topPart = arg:FindFirstChild("TopPart")
		local blackPart = arg:FindFirstChild("BlackPart")

		if topPart and blackPart then
			tbl.PistonOn = (topPart.Position - blackPart.Position).Magnitude > 0.26
		end
	end

	return next(tbl) and tbl or nil
end

ExpandBuildData = function(arg)
	if type(arg) ~= "table" or arg._ ~= "lx" then
		return arg
	end
	local tbl = {}
	local tbl2 = arg.n or {}
	local tbl3 = {}
	local v2 = pairs
	local tbl4 = COMPACT_FIELD_CODES or {}

	for k, v3 in v2(tbl4) do
		tbl3[v3] = k
	end

	local v3 = pairs
	local k = arg.k or {}

	for k2, v4 in v3(k) do
		tbl3[k2] = v4
	end

	local v4 = pairs
	local b = arg.b or {}

	for k2, v5 in v4(b) do
		local v6 = tbl2[k2] or k2
		local fn = nil

		fn = function(arg2)
			if type(arg2) == "string" then
				return ExpandCompactNumber(arg2)
			end

			if type(arg2) ~= "table" then
				return arg2
			end
			local tbl5 = {}

			for k3, v7 in pairs(arg2) do
				tbl5[tbl3[k3] or k3] = fn(v7)
			end

			return tbl5
		end

		tbl[v6] = fn(v5)
	end

	return tbl
end

ExpandCompactNumber = function(arg)
	if type(arg) ~= "string" then
		return arg
	end
	local match, v2 = arg:match("^([%-%+]?[%d%.]+)x([%-%+]?%d+)$")
	if match and v2 then
		return (tonumber(match) or 0) * 10 ^ (tonumber(v2) or 0)
	end
	return arg
end

GetBlockImage = function(arg)
	if blockDecals[arg] then
		return blockDecals[arg]
	end
	local tbl = {}
	local str = arg:gsub(" ", "")
	local str2 = arg:gsub("Block$", "")
	local str3 = arg:gsub(" ", ""):gsub("Block%( ", "")
	local str4 = arg:gsub("Block %)", "") .. "Block"
	local str5 = arg:gsub("Rod%( ", "")
	local str6 = arg:gsub(" ", ""):gsub("Rod %)", "")
	local str7 = arg:gsub(" I%-Beam", "Steel I-Beam")
	tbl[1] = arg
	tbl[2] = str
	tbl[3] = str2
	tbl[4] = str3
	tbl[5] = str4
	tbl[6] = str5
	tbl[7] = str6
	tbl[8] = str7
	tbl[9] = "CameraDome"
	tbl[10] = "DomeCamera"
	tbl[11] = "SmoothWoodBlock"
	tbl[12] = "MusicNote"
	tbl[13] = "DelayBlock"

	for _, v2 in ipairs(tbl) do
		if blockDecals[v2] then
			return blockDecals[v2]
		end
	end

	return "rbxassetid://13899223441"
end

GetBlockUnits = function(arg, arg2)
	if not volumeBasedBlocks[arg] then
		return 1
	end

	if not arg2 or arg2 == "" then
		return 1
	end
	local tbl = {}

	if typeof(arg2) == "table" then
		tbl[1] = tonumber(arg2[1]) or 0
		tbl[2] = tonumber(arg2[2]) or 0
		tbl[3] = tonumber(arg2[3]) or 0
	else
		for match in string.gmatch(tostring(arg2), "[%d%.]+") do
			table.insert(tbl, tonumber(match) or 0)
		end
	end

	local n = 1

	if #tbl >= 1 then
		n = tbl[1]
	end

	local n2 = 1

	if #tbl >= 2 then
		n2 = tbl[2]
	end

	local n3 = 1

	if #tbl >= 3 then
		n3 = tbl[3]
	end

	local n4 = n * n2 * n3
	local n5 = DEFAULT_BLOCK_SIZE.X * DEFAULT_BLOCK_SIZE.Y * DEFAULT_BLOCK_SIZE.Z
	return n5 > 0 and math.max(1, math.floor(n4 / n5 + 0.5)) or 1
end

GetCustomValue = function(arg)
	if arg:IsA("NumberValue") then
		return SafeNumber(arg.Value)
	end

	if arg:IsA("BoolValue") then
		return arg.Value
	end

	if arg:IsA("StringValue") then
		return arg.Value
	end
end

GetPlot = function(arg)
	if not arg then
		return nil
	end
	local name = arg.TeamColor and arg.TeamColor.Name
	name = name and Workspace:FindFirstChild(name .. "Zone")
	if name then
		return name
	end
	return TeamPlots[tostring(arg.Team)]
end

GetStringAngles = function(arg)
	local v2, v3, v4 = arg:ToEulerAnglesXYZ()
	local deg = math.deg
	return string.format("%.8f,%.8f,%.8f", math.deg(v2), math.deg(v3), deg(v4))
end

GetZstdCryptApi = function()
	if type(crypt) == "table" then
		return crypt
	end

	if type(syn) == "table" and type(syn.crypt) == "table" then
		return syn.crypt
	end
	return nil
end

LoadBlocksToWorkspace = function(arg, arg2, arg3)
	if ACTIVE_WORKSPACE_BUILD and not arg2 then
		showNotification({
			Title = "Build Already Loading",
			Content = "Please wait for the current build to clear or abort it before loading another.",
			Icon = "info",
			Duration = 6,
		})

		return
	end

	if not arg2 then
		ACTIVE_WORKSPACE_BUILD = true
	end

	local flag = arg3 == nil and INF_BLOCKS_ENABLED == true or arg3 == true
	local flag2 = false

	local function fn()
		if flag2 then
			return
		end
		flag2 = true
		ACTIVE_WORKSPACE_BUILD = false
	end

	local v2 = nil
	local v3 = nil
	local flag3 = false

	if typeof(arg) == "string" then
		task.spawn(function()
			local v4, v5 = ReadBuildDataFromPath(arg)
			v2 = v4
			v3 = v5
			flag3 = true
		end)
	else
		flag3 = true
	end

	local tbl2 = {
		BuildingTool = GetFreshToolRF("BuildingTool") ~= nil,
		ScalingTool = GetFreshToolRF("ScalingTool") ~= nil,
		PaintingTool = GetFreshToolRF("PaintingTool") ~= nil,
	}

	if not tbl2.BuildingTool then
		local v4 = CreateLiveProgressNotification("Build Progress")
		v4:SetState("MissingTools", "BuildingTool missing — cannot build")
		task.wait(2)

		if v4.Frame and v4.Frame.Parent then
			v4:Destroy()
		end

		showNotification({
			Title = "Error",
			Content = "CANNOT Build: BuildingTool was not found in Backpack or Character!",
			Icon = "triangle-alert",
			Duration = 7,
		})

		fn()
		return
	end

	local flag4 = GetFreshPropRF() ~= nil

	if not flag4 then
		showNotification({
			Title = "Warning",
			Content = "PropertiesTool missing — transparency/collision may fail.",
			Icon = "info",
			Duration = 5,
		})
	end

	local flag5 = false
	local flag6 = false
	local tbl3 = {}
	local thread = nil
	local v4 = nil
	local v5 = nil
	local flag7 = false
	local flag8 = false

	HideBuildToolsUI = function()
		if flag7 then
			return
		end
		local StarterGui = game:GetService("StarterGui")

		local ok2, result_2 = pcall(function()
			return StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack)
		end)

		if ok2 then
			v5 = result_2
		end

		-- SPRB: hotbar gizleme KAPALI (aletler envanterde ve gorunur kalir)
		flag7 = false
	end

	RestoreBuildToolsUI = function()
		if not flag7 then
			return
		end
		local StarterGui = game:GetService("StarterGui")

		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, v5 ~= false)
		end)

		flag7 = false
		v5 = nil
	end

	FinishBuildSession = function()
		if flag8 then
			return
		end
		flag8 = true
		RestoreBuildToolsUI()
		fn()
	end

	local v6 = workspace:FindFirstChild(LocalPlayer.Name)
	local blocks = v6 and v6:FindFirstChild("Blocks") or workspace:FindFirstChild("Blocks")
	local v7 = ResolveCurrentTeamZone()
	local v8 = UpdateTeamOwner()

	GetOwnerBlocksFolder = function()
		if not blocks then
			return nil
		end
		return blocks:FindFirstChild(v8) or blocks
	end

	local tbl4 = {}
	local tbl5 = {}
	local tbl6 = {}
	local tbl7 = { Transparency = {}, Collision = {}, Generic = {} }
	local flag9 = false
	local tbl8 = {}
	local tbl9 = {}

	if not (blocks and v7) then
		showNotification({
			Title = "Error",
			Content = "Blocks or TeamZone not found!",
			Icon = "triangle-alert",
			Duration = 5,
		})

		fn()
		return
	end

	local cFrame = nil
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

	if ZERO_LAG_V1_ENABLED and humanoidRootPart then
		cFrame = humanoidRootPart.CFrame
		humanoidRootPart.CFrame = CFrame.new(0, 30000, 0)
		showNotification({ Title = "0LAGV1", Content = "Teleported far away to reduce lag", Duration = 4 })
	end

	local n2 = 0
	local n3 = math.clamp(tonumber(AUTO_BUILDER_SPEED) or 24, 1, 1000)

	FastAsync = function(arg4, ...)
		if flag6 then
			return nil
		end

		while n2 >= n3 and not flag6 and not flag5 do
			task.wait()
		end

		if flag6 or flag5 then
			return nil
		end
		n2 += 1

		local thread2 = task.spawn(function(...)
			local flag10 = not flag6 and not flag5
			local result_2 = nil
			local flag11 = true

			if flag10 then
				flag11, result_2 = pcall(arg4, ...)
			end

			n2 = math.max(0, n2 - 1)

			if not flag11 and not flag6 then
				warn(result_2)

				if v4 and v4.SetError then
					v4:SetError(result_2)
				end

				flag5 = true
			end
		end, ...)

		table.insert(tbl3, thread2)
		return thread2
	end

	DispatchFastAsync = function(arg4, ...)
		if flag6 or flag5 then
			return nil
		end
		local v9 = table.pack(...)

		local thread2 = task.spawn(function()
			if flag6 or flag5 then
				return
			end
			FastAsync(arg4, table.unpack(v9, 1, v9.n))
		end)

		table.insert(tbl3, thread2)
		return thread2
	end

	CollectParts = function(arg4)
		tbl4 = {}
		tbl5 = {}
		if flag5 then
			return
		end

		if not arg4 then
			showNotification({ Title = "Error", Content = "No data provided!", Icon = "triangle-alert", Duration = 5 })
			flag5 = true
			return
		end

		if typeof(arg4) == "string" then
			if not flag3 then
				while not flag3 and not flag5 do
					task.wait()
				end
			end

			local v9
			v9 = v2 or v9

			if v3 and not v9 then
				showNotification({ Title = "Error", Content = v3, Icon = "triangle-alert", Duration = 5 })
				flag5 = true
				return
			end

			if v9 then
				arg4 = v9
			else
				local ok2, result_2 = pcall(readfile, arg4)

				if not ok2 then
					showNotification({
						Title = "Error",
						Content = "Failed to read file: " .. tostring(result_2),
						Icon = "triangle-alert",
						Duration = 5,
					})

					flag5 = true
					return
				end

				local v10 = DecodeLuauproBuildData and DecodeLuauproBuildData(result_2)
				local flag10 = false

				if v10 then
					flag10 = true
				else
					v10 = v9
				end

				arg4 = SafeDecodeBuildData(result_2)

				if not flag10 and arg4 then
					flag10 = true
				else
					arg4 = v10
				end

				if not flag10 and string.find(result_2, "BBH_ENCODED:VA:", 1, true) then
					local v11 = string.match(result_2, "BBH_ENCODED:VA:(.*)")

					if v11 then
						local ok3, result_3 = pcall(HttpService.JSONDecode, HttpService, v11:match("^%s*(.-)%s*$") or v11)

						if ok3 then
							arg4 = typeof(result_3) == "table" and result_3.b and result_3.b or result_3
							flag10 = true
						end
					end
				end

				if not flag10 and (result_2:find("BH2", 1, true) or result_2:find("[Build]", 1, true) or result_2:find("Build=", 1, true)) then
					local match = result_2:match("%[Build%]%s*Build%s*=%s*(%b{})") or result_2:match("Build%s*=%s*(%b{})")

					if match then
						local ok3, result_3 = pcall(HttpService.JSONDecode, HttpService, match)

						if ok3 and typeof(result_3) == "table" then
							arg4 = result_3.b or result_3.Build or result_3
							flag10 = typeof(arg4) == "table"
						end
					end
				end

				if not flag10 then
					local ok3, result_3 = pcall(HttpService.JSONDecode, HttpService, result_2)

					if ok3 then
						flag10 = true
						arg4 = result_3
					end
				end

				if not flag10 then
					if result_2:find("/") and result_2:find(":") then
						arg4 = {}

						for match in result_2:gmatch("[^/]+") do
							local tbl10 = {}

							for match2 in match:gmatch("[^:]+") do
								table.insert(tbl10, match2:match("^%s*(.-)%s*$"))
							end

							if #tbl10 >= 5 then
								local v11 = tbl10[1]
								local v12 = tbl10[2]
								local v13 = tbl10[3]
								local v14 = tbl10[4]
								local v15 = tbl10[5]

								if not arg4[v15] then
									arg4[v15] = {}
								end

								table.insert(arg4[v15], {
									p = v11,
									r = v12,
									sz = v14,
									cl = v13,
									tr = 0,
									cc = true,
									ss = true,
									a = true,
								})
							end
						end

						flag10 = true
					end
				end

				if not flag10 then
					showNotification({
						Title = "Error",
						Content = "invalid JSON file.",
						Icon = "triangle-alert",
						Duration = 5,
					})

					flag5 = true
					return
				end
			end
		end

		local n4 = os.clock() + 0.008

		local function fn2()
			if n4 <= os.clock() then
				task.wait()
				n4 = os.clock() + 0.008
			end
		end

		local flag10 = typeof(arg4) == "table" and #arg4 == 2
		local v9 = nil

		if flag10 then
			v9 = arg4[1]
			local v10 = arg4[2]
			local flag11 = typeof(v9) == "table" and typeof(v10) == "table" and #v9 > 0 and typeof(v9[1]) == "string"
			local v11 = nil

			if flag11 then
				arg4 = v10
			else
				v9 = v11
			end
		end

		if typeof(arg4) == "table" and typeof(arg4.Data) == "table" then
			arg4 = arg4.Data
		end

		if typeof(arg4) == "table" and typeof(arg4.Build) == "table" then
			arg4 = arg4.Build
		end

		if typeof(arg4) == "table" and typeof(arg4.b) == "table" and (arg4.v == 2 or arg4.lg ~= nil) then
			arg4 = arg4.b
		end

		local v10 = SafeDecodeBuildData(arg4)

		if v9 and typeof(v10) == "table" then
			local exportID = 0

			for _, v11 in ipairs(v9) do
				local v12 = v10[v11]

				if typeof(v12) == "table" then
					for _, v13 in ipairs(v12) do
						fn2()
						exportID += 1

						if v13.ID == nil and v13.Id == nil and v13.i == nil then
							v13.__ExportID = exportID
						end
					end
				end
			end
		end

		ParseNum = function(arg5)
			if type(arg5) == "number" then
				return arg5
			end
			local str = tostring(arg5 or "0")
			local match, v11 = str:match("([%d%.%-]+):([%-]?%d+)")
			if match and v11 then
				return tonumber(match) * 10 ^ tonumber(v11)
			end
			return tonumber(str) or 0
		end

		VecParse = function(arg5)
			if typeof(arg5) == "Vector3" then
				return arg5
			end

			if typeof(arg5) == "table" then
				return Vector3.new(ParseNum(arg5[1] or arg5.x or arg5.X), ParseNum(arg5[2] or arg5.y or arg5.Y), ParseNum(arg5[3] or arg5.z or arg5.Z))
			end

			if not arg5 or arg5 == "DB" then
				return nil
			end
			local match, v11, v12 = arg5:match("([^,]+),([^,]+),([^,]+)")
			return Vector3.new(ParseNum(match or 0), ParseNum(v11 or 0), ParseNum(v12 or 0))
		end

		CFrameParse = function(arg5)
			if typeof(arg5) == "CFrame" then
				return arg5
			end

			if type(arg5) == "string" then
				if arg5:sub(1, 3) == "cf1" and type(string.unpack) == "function" then
					local ok2, result_2 = pcall(LxBase64Decode, arg5:sub(4))

					if ok2 and result_2 then
						local ok3, result_3, result_4, result_5, result_6, result_7, result_8, result_9, result_10, result_11, result_12, result_13, result_14 = pcall(string.unpack, ">dddddddddddd", result_2)
						if ok3 then
							return CFrame.new(result_3, result_4, result_5, result_6, result_7, result_8, result_9, result_10, result_11, result_12, result_13, result_14)
						end
					end
				end

				local tbl10 = {}

				for match in arg5:gmatch("[^,%s]+") do
					tbl10[#tbl10 + 1] = ParseNum(match)
				end

				if #tbl10 >= 12 then
					return CFrame.new(tbl10[1], tbl10[2], tbl10[3], tbl10[4], tbl10[5], tbl10[6], tbl10[7], tbl10[8], tbl10[9], tbl10[10], tbl10[11], tbl10[12])
				end
			end

			if typeof(arg5) == "table" and #arg5 >= 12 then
				local tbl10 = {}

				for i = 1, 12 do
					tbl10[i] = ParseNum(arg5[i])
				end

				return CFrame.new(tbl10[1], tbl10[2], tbl10[3], tbl10[4], tbl10[5], tbl10[6], tbl10[7], tbl10[8], tbl10[9], tbl10[10], tbl10[11], tbl10[12])
			end

			return nil
		end

		ColorParse = function(arg5, arg6)
			if typeof(arg5) == "Color3" then
				return arg5
			end

			if typeof(arg5) == "table" then
				local n5 = tonumber(arg5[1] or arg5.r or arg5.R) or 1
				local n6 = tonumber(arg5[2] or arg5.g or arg5.G) or 1
				local n7 = tonumber(arg5[3] or arg5.b or arg5.B) or 1

				if math.max(n5, n6, n7) > 1 then
					n5 /= 255
					n6 /= 255
					n7 /= 255
				end

				local clamp = math.clamp
				return Color3.new(math.clamp(n5, 0, 1), math.clamp(n6, 0, 1), clamp(n7, 0, 1))
			end

			if type(arg5) ~= "string" then
				return arg6
			end
			local match = arg5:match("^%s*(.-)%s*$")
			local tbl10 = { match:match("rgb%(([^,]+),([^,]+),([^%)]+)%)") }

			if #tbl10 == 3 then
				local num = tonumber(tbl10[1])
				local num2 = tonumber(tbl10[2])
				local num3 = tonumber(tbl10[3])
				if num and num2 and num3 then
					return Color3.new(math.clamp(num / 255, 0, 1), math.clamp(num2 / 255, 0, 1), math.clamp(num3 / 255, 0, 1))
				end
			end

			local match2 = match:sub(1, 1) == "#" and match:sub(2) or match:match("^[%x]+$") and match or nil
			if match2 and #match2 == 6 then
				return Color3.new(tonumber("0x" .. match2:sub(1, 2)) / 255, tonumber("0x" .. match2:sub(3, 4)) / 255, tonumber("0x" .. match2:sub(5, 6)) / 255)
			end
			local match3, v11, v12 = match:match("([^,]+),([^,]+),([^,]+)")

			if match3 and v11 and v12 then
				local num = tonumber(match3)
				local num2 = tonumber(v11)
				local num3 = tonumber(v12)

				if num and num2 and num3 then
					local n5, n6, n7

					if math.max(num, num2, num3) > 1 then
						n5 = math.clamp(num / 255, 0, 1)
						n6 = math.clamp(num2 / 255, 0, 1)
						n7 = math.clamp(num3 / 255, 0, 1)
					else
						n5 = math.clamp(num, 0, 1)
						n6 = math.clamp(num2, 0, 1)
						n7 = math.clamp(num3, 0, 1)
					end

					return Color3.new(n5, n6, n7)
				end
			end

			return arg6
		end

		if v10.Piston then
			local piston = v10.Piston
			BuildingParts = BuildingParts or (ReplicatedStorage and (ReplicatedStorage:FindFirstChild("BuildingParts") or ReplicatedStorage:WaitForChild("BuildingParts", 3)))
			local piston2 = BuildingParts and BuildingParts:FindFirstChild("Piston")

			if piston2 then
				for _, v11 in ipairs(piston) do
					fn2()

					if typeof(v11.MValues) == "table" then
						for k, mValue in pairs(v11.MValues) do
							if v11[k] == nil then
								v11[k] = mValue
							end
						end
					end

					for _, v12 in ipairs({ v11.NumberValues, v11.StringValues, v11.BoolValues, v11.nv, v11.sv, v11.bv }) do
						if typeof(v12) == "table" then
							for k, v13 in pairs(v12) do
								if v11[k] == nil then
									v11[k] = v13
								end
							end
						end
					end

					local v12 = CFrameParse(v11.CFrame)
					local p_ = v11.p or v11.P or v11.Position
					p_ = p_ and VecParse(p_) or Vector3.zero
					local r = v11.r or v11.R or v11.Rotation
					r = r and stringToRotationCFrame(r) or CFrame.new()
					local position_ = v12 and v12.Position or p_

					if v12 then
						r = CFrame.fromMatrix(Vector3.zero, v12.XVector, v12.YVector, v12.ZVector)
					end

					local n5 = v7.CFrame * CFrame.new(position_) * r
					local secondaryPartPosition = v11.SecondaryPartPosition
					local secondaryPartRotation = v11.SecondaryPartRotation
					local n6 = nil

					if secondaryPartPosition then
						local vector = VecParse(secondaryPartPosition) or Vector3.zero
						secondaryPartRotation = secondaryPartRotation and stringToRotationCFrame(secondaryPartRotation) or CFrame.new()
						n6 = v7.CFrame * CFrame.new(vector) * secondaryPartRotation
					end

					local sz = v11.sz or v11.z or v11.s or v11.Size
					local size_ = (sz == "DB" or not sz) and piston2.PPart.Size or VecParse(sz) or piston2.PPart.Size
					local v13 = ColorParse(v11.cl or v11.x or v11.C or v11.Color, piston2.PPart.Color)
					local cc = v11.cc

					if cc == nil then
						cc = v11.c
					end

					if cc == nil then
						cc = v11.CC
					end

					if cc == nil then
						cc = v11.CanCollide
					end

					local flag11 = true

					if cc ~= nil then
						if typeof(cc) == "boolean" then
							flag11 = cc
						elseif typeof(cc) == "string" then
							flag11 = cc:lower() == "on" or cc:lower() == "true"
						end
					end

					local ss = v11.ss

					if ss == nil then
						ss = v11.s
					end

					if ss == nil then
						ss = v11.Sws
					end

					if ss == nil then
						ss = v11.CastShadow
					end

					local flag12 = true

					if ss ~= nil then
						if typeof(ss) == "boolean" then
							flag12 = ss
						elseif typeof(ss) == "string" then
							flag12 = ss:lower() == "on" or ss:lower() == "true"
						end
					end

					local a = v11.a

					if a == nil then
						a = v11.Anchored
					end

					local flag13 = true

					if a ~= nil then
						if typeof(a) == "boolean" then
							flag13 = a
						elseif typeof(a) == "string" then
							flag13 = a:lower() == "on" or a:lower() == "true"
						end
					end

					local flag14 = v11.tr ~= nil or v11.t ~= nil or v11.T ~= nil or v11.Transparency ~= nil
					local tr = v11.tr

					if tr == nil then
						tr = v11.t
					end

					if tr == nil then
						tr = v11.T
					end

					if tr == nil then
						tr = v11.Transparency
					end

					if tr == nil then
						tr = 0
					end

					local tbl10 = {}

					for k, v14 in pairs(v11) do
						local str = k:lower()

						if not (str == "p" or str == "position" or str == "r" or str == "rotation" or str == "z" or str == "size" or str == "sz" or str == "cframe" or str == "mvalues" or str == "x" or str == "cl" or str == "color" or str == "t" or str == "tr" or str == "transparency" or str == "c" or str == "cc" or str == "cancollide" or str == "s" or str == "showshadow" or str == "sws" or str == "castshadow" or str == "ss" or str == "a" or str == "anchored" or str == "controllerref" or str == "controllerrefs" or str == "bindtable" or str == "binds" or str == "bindings" or str == "bd" or str == "id" or str == "i" or str == "bv" or str == "nv" or str == "secondarypartposition" or str == "secondarypartrotation") then
							tbl10[k] = v14
						end
					end

					table.insert(tbl4, {
						ParentName = "Piston",
						CFrame = n5,
						Size = size_,
						Transparency = tr,
						HasTransparency = flag14,
						HasCanCollide = cc ~= nil,
						HasCastShadow = ss ~= nil,
						HasAnchored = a ~= nil,
						CanCollide = flag11,
						CastShadow = flag12,
						Anchored = flag13,
						NumberValues = v11.NumberValues,
						StringValues = v11.StringValues,
						BoolValues = v11.BoolValues,
						LastDirection = v11.LastDirection or v11.lastDirection,
						LastDirrection = v11.LastDirrection or v11.lastDirrection,
						ExtendLength = tonumber(v11.ExtendLength or v11.extendLength),
						Speed = tonumber(v11.Speed or v11.speed),
						PistonOn = v11.PistonOn or v11.pistonOn,
						SourceID = v11.ID or v11.Id or v11.i or v11.__ExportID,
						Binds = v11.Binds or v11.Bindings or v11.bd,
						BindTable = v11.BindTable,
						ControllerRef = v11.ControllerRef,
						ControllerRefs = v11.ControllerRefs,
						ControllerRefIDs = v11.ControllerRefIDs,
						SecondaryPartCFrame = n6,
						ExtraProps = tbl10,
					})

					table.insert(tbl5, v13)
				end
			end
		end

		for k, v11 in pairs(v10) do
			if k ~= "Piston" then
				BuildingParts = BuildingParts or (ReplicatedStorage and (ReplicatedStorage:FindFirstChild("BuildingParts") or ReplicatedStorage:WaitForChild("BuildingParts", 3)))
				local v12 = BuildingParts and BuildingParts:FindFirstChild(k)

				if v12 then
					for _, v13 in ipairs(v11) do
						fn2()

						if typeof(v13.MValues) == "table" then
							for k2, mValue in pairs(v13.MValues) do
								if v13[k2] == nil then
									v13[k2] = mValue
								end
							end
						end

						for _, v14 in ipairs({ v13.NumberValues, v13.StringValues, v13.BoolValues, v13.nv, v13.sv, v13.bv }) do
							if typeof(v14) == "table" then
								for k2, v15 in pairs(v14) do
									if v13[k2] == nil then
										v13[k2] = v15
									end
								end
							end
						end

						local v14 = CFrameParse(v13.CFrame)
						local p_ = v13.p or v13.P or v13.Position
						p_ = p_ and VecParse(p_) or v14 and v14.Position or Vector3.zero
						local r = v13.r or v13.R or v13.Rotation
						r = r and stringToRotationCFrame(r) or CFrame.new()

						if v14 then
							r = CFrame.fromMatrix(Vector3.zero, v14.XVector, v14.YVector, v14.ZVector)
						end

						local n5 = v7.CFrame * CFrame.new(p_) * r
						local secondaryPartPosition = v13.SecondaryPartPosition
						local secondaryPartRotation = v13.SecondaryPartRotation
						local n6 = nil

						if secondaryPartPosition then
							local vector = VecParse(secondaryPartPosition) or Vector3.zero
							secondaryPartRotation = secondaryPartRotation and stringToRotationCFrame(secondaryPartRotation) or CFrame.new()
							n6 = v7.CFrame * CFrame.new(vector) * secondaryPartRotation
						end

						local sz = v13.sz or v13.z or v13.s or v13.Size
						local size_ = (sz == "DB" or not sz) and v12.PPart.Size or VecParse(sz)
						local v15 = ColorParse(v13.cl or v13.x or v13.C or v13.Color, v12.PPart.Color)
						local cc = v13.cc

						if cc == nil then
							cc = v13.c
						end

						if cc == nil then
							cc = v13.CC
						end

						if cc == nil then
							cc = v13.CanCollide
						end

						local flag11 = true

						if cc ~= nil then
							if typeof(cc) == "boolean" then
								flag11 = cc
							elseif typeof(cc) == "string" then
								flag11 = cc:lower() == "on" or cc:lower() == "true"
							end
						end

						local ss = v13.ss

						if ss == nil then
							ss = v13.s
						end

						if ss == nil then
							ss = v13.Sws
						end

						if ss == nil then
							ss = v13.CastShadow
						end

						local flag12 = true

						if ss ~= nil then
							if typeof(ss) == "boolean" then
								flag12 = ss
							elseif typeof(ss) == "string" then
								flag12 = ss:lower() == "on" or ss:lower() == "true"
							end
						end

						local a = v13.a

						if a == nil then
							a = v13.Anchored
						end

						local flag13 = true

						if a ~= nil then
							if typeof(a) == "boolean" then
								flag13 = a
							elseif typeof(a) == "string" then
								flag13 = a:lower() == "on" or a:lower() == "true"
							end
						end

						local flag14 = v13.tr ~= nil or v13.t ~= nil or v13.T ~= nil or v13.Transparency ~= nil
						local tr = v13.tr

						if tr == nil then
							tr = v13.t
						end

						if tr == nil then
							tr = v13.T
						end

						if tr == nil then
							tr = v13.Transparency
						end

						if tr == nil then
							tr = 0
						end

						local tbl10 = {}

						for k2, v16 in pairs(v13) do
							local str = k2:lower()

							if not (str == "p" or str == "position" or str == "r" or str == "rotation" or str == "z" or str == "size" or str == "sz" or str == "cframe" or str == "mvalues" or str == "x" or str == "cl" or str == "color" or str == "t" or str == "tr" or str == "transparency" or str == "c" or str == "cc" or str == "cancollide" or str == "s" or str == "showshadow" or str == "sws" or str == "castshadow" or str == "ss" or str == "a" or str == "anchored" or str == "controllerref" or str == "controllerrefs" or str == "bindtable" or str == "binds" or str == "bindings" or str == "bd" or str == "id" or str == "i" or str == "bv" or str == "nv" or str == "secondarypartposition" or str == "secondarypartrotation") then
								tbl10[k2] = v16
							end
						end

						table.insert(tbl4, {
							ParentName = k,
							CFrame = n5,
							Size = size_,
							Transparency = tr,
							HasTransparency = flag14,
							HasCanCollide = cc ~= nil,
							HasCastShadow = ss ~= nil,
							HasAnchored = a ~= nil,
							CanCollide = flag11,
							CastShadow = flag12,
							Anchored = flag13,
							NumberValues = v13.NumberValues,
							StringValues = v13.StringValues,
							BoolValues = v13.BoolValues,
							SourceID = v13.ID or v13.Id or v13.i or v13.__ExportID,
							Binds = v13.Binds or v13.Bindings or v13.bd,
							BindTable = v13.BindTable,
							ControllerRef = v13.ControllerRef,
							ControllerRefs = v13.ControllerRefs,
							ControllerRefIDs = v13.ControllerRefIDs,
							SecondaryPartCFrame = n6,
							ExtraProps = tbl10,
						})

						table.insert(tbl5, v15)
					end
				end
			end
		end

		if #tbl4 == 0 then
			showNotification({ Title = "Error", Content = "file has no blocks.", Icon = "triangle-alert", Duration = 5 })
			flag5 = true
			return
		end
	end

	local flag10 = false

	QueueBatchedProperty = function(arg4, arg5, arg6)
		if flag6 or flag5 then
			return false
		end

		if not arg5 or not arg5.Parent then
			return false
		end

		if arg4 == "Transparency" then
			local n4 = tonumber(arg6) or 0
			local str = tostring(math.clamp(math.floor((n4 <= 1 and n4 * 100 or n4) + 0.5), 0, 100))
			tbl7.Transparency[str] = tbl7.Transparency[str] or {}
			table.insert(tbl7.Transparency[str], arg5)
			return true
		end

		if arg4 == "Collision" then
			table.insert(tbl7.Collision, arg5)
			return true
		end
		local str = tostring(arg6)
		tbl7.Generic[arg4] = tbl7.Generic[arg4] or {}
		local tbl10 = tbl7.Generic[arg4][str]

		if not tbl10 then
			tbl10 = { value = arg6, instances = {} }
			tbl7.Generic[arg4][str] = tbl10
		end

		table.insert(tbl10.instances, arg5)
		return true
	end

	FlushPropertyQueue = function()
		if flag6 or flag5 then
			return false
		end
		local v9 = GetFreshPropRF()
		if not v9 then
			return false
		end
		local tbl10 = {}

		local function fn2(arg4)
			tbl10[#tbl10 + 1] = arg4
		end

		for k, v10 in pairs(tbl7.Transparency) do
			for i = 1, #v10, 1000 do
				local tbl11 = {}

				for i2 = i, math.min(i + 999, #v10) do
					tbl11[#tbl11 + 1] = v10[i2]
				end

				fn2(function()
					v9:InvokeServer("Transparency", tbl11, k)
				end)
			end
		end

		local collision = tbl7.Collision

		for i = 1, #collision, 1000 do
			local tbl11 = {}

			for i2 = i, math.min(i + 999, #collision) do
				tbl11[#tbl11 + 1] = collision[i2]
			end

			fn2(function()
				v9:InvokeServer("Collision", tbl11)
			end)
		end

		for k, v10 in pairs(tbl7.Generic) do
			for _, v11 in pairs(v10) do
				for i = 1, #v11.instances, 1000 do
					local tbl11 = {}

					for i2 = i, math.min(i + 999, #v11.instances) do
						tbl11[#tbl11 + 1] = v11.instances[i2]
					end

					fn2(function()
						if v11.value == nil then
							v9:InvokeServer(k, tbl11)
						else
							v9:InvokeServer(k, tbl11, tostring(v11.value))
						end
					end)
				end
			end
		end

		local n4 = #tbl10

		for _, v10 in ipairs(tbl10) do
			task.spawn(function()
				pcall(v10)
				n4 = math.max(0, n4 - 1)
			end)
		end

		while n4 > 0 and not flag6 and not flag5 do
			task.wait()
		end

		table.clear(tbl7.Generic)
		table.clear(tbl7.Collision)
		table.clear(tbl7.Transparency)
		return not flag6 and not flag5
	end

	SetSpecificProperty = function(arg4, arg5, arg6)
		if flag6 or flag5 then
			return false
		end

		if arg4 == "Transparency" or arg4 == "Collision" then
			return QueueBatchedProperty(arg4, arg5, arg6)
		end

		if not arg5 or not arg5.Parent then
			return false
		end

		while flag10 do
			if flag6 or flag5 then
				return false
			end
			task.wait()
		end

		flag10 = true
		local v9 = GetFreshPropRF()
		local flag11 = false

		if v9 then
			if arg4 == "Transparency" then
				local n4 = tonumber(arg6) or 0
				local str = tostring(math.clamp(math.floor((n4 <= 1 and n4 * 100 or n4) + 0.5), 0, 100))

				flag11 = pcall(function()
					v9:InvokeServer("Transparency", { arg5 }, str)
				end)
			elseif arg4 == "Collision" then
				flag11 = pcall(function()
					v9:InvokeServer("Collision", { arg5 })
				end)
			elseif arg6 ~= nil then
				flag11 = pcall(function()
					v9:InvokeServer(arg4, { arg5 }, tostring(arg6))
				end)
			else
				flag11 = pcall(function()
					v9:InvokeServer(arg4, { arg5 })
				end)
			end
		end

		local localPlayer = game:GetService("Players").LocalPlayer
		localPlayer = localPlayer and localPlayer.Character
		localPlayer = localPlayer and localPlayer:FindFirstChildOfClass("Humanoid")

		if localPlayer then
			localPlayer:UnequipTools()
		end

		task.wait(0.01)
		flag10 = false
		return flag11
	end

	local function fn2(arg4)
		if type(arg4) == "number" then
			return arg4
		end

		if arg4 == nil then
			return nil
		end
		local str = tostring(arg4):lower():gsub(",", ""):gsub("%s+", "")
		local str2 = str:sub(-1)
		local n4

		if str2 == "k" then
			str = str:sub(1, -2)
			n4 = 1000
		elseif str2 == "m" then
			str = str:sub(1, -2)
			n4 = 1000000
		else
			n4 = 1

			if str2 == "b" then
				str = str:sub(1, -2)
				n4 = 1e9
			end
		end

		local num = tonumber(str)
		return num and num * n4 or nil
	end

	local function fn3(arg4, arg5)
		local v9 = fn2(arg4)
		local v10 = fn2(arg5)
		if not v9 or not v10 then
			return false
		end
		local max = math.max
		return math.abs(v9 - v10) <= max(1e-06, math.abs(v10) * 1e-06)
	end

	local function fn4(arg4, arg5)
		local v9 = fn2(arg4)
		if not v9 then
			return nil
		end

		for i, v10 in ipairs(arg5) do
			if fn3(v9, v10) then
				return i
			end
		end

		return nil
	end

	local function fn5(arg4, arg5, arg6, arg7, arg8)
		local v9 = fn4(arg6, arg7)
		local v10 = fn4(arg8, arg7)
		if not v9 or not v10 then
			return false
		end

		for i = 1, math.abs(v9 - v10) do
			QueueBatchedProperty(arg4, arg5)
		end

		return true
	end

	local function fn6(arg4, arg5, arg6)
		local tbl10 = { 1000000, 10000000, 100000000, 1e9, 1e10 }
		local v9 = fn2(arg6)
		if not v9 then
			return false
		end
		local v10 = nil
		local v11 = nil

		for i, v12 in ipairs(tbl10) do
			local n4 = math.abs(math.log(math.max(v9, 1)) - math.log(v12))

			if not v10 or n4 < v10 then
				v10 = n4
				v11 = i
			end
		end

		for i = 1, math.max(0, v11 - 1) do
			QueueBatchedProperty(arg4, arg5)
		end

		return true
	end

	ApplyExtraProperties = function(arg4, arg5, arg6)
		for k, v9 in pairs(arg5) do
			if flag6 or flag5 then
				return false
			end
			local str = tostring(k):lower():gsub("[%s_%-]", "")
			local str2, flag11, flag12

			if arg6 == "Piston" then
				str2 = nil
				flag11 = false
				flag12 = false

				if str == "speed" then
					str2 = "Piston speed"
					flag11 = true
				end
			elseif arg6 == "Servo" then
				if str == "targetangle" then
					fn5("Servo angle", arg4, v9, { 90, 45, 20, 5 }, 5)
					str2 = nil
					flag11 = false
					flag12 = false
				elseif str == "servospeed" or str == "angularspeed" then
					fn5("Servo speed", arg4, v9, { 50, 40, 30, 20, 10, 5, 4, 3, 2, 1, 0.5 }, 5)
					str2 = nil
					flag11 = false
					flag12 = false
				elseif str == "reverserotation" then
					str2 = "Reverse rotation"
					flag11 = false
					flag12 = true
				else
					local flag13 = str == "torque" or str == "servotorque"
					str2 = nil
					flag11 = false
					flag12 = false

					if flag13 then
						fn6("Servo torque", arg4, v9)
						str2 = nil
					end
				end
			elseif arg6 == "BackWheel" or arg6 == "FrontWheel" or arg6 == "Motor" then
				if str == "maxspeed" or str == "angularspeed" then
					fn5("Wheel speed", arg4, v9, { 50, 40, 30, 20, 10, 5, 4, 3, 2, 1, 0.5 }, 50)
					str2 = nil
					flag11 = false
					flag12 = false
				elseif str == "reversespin" then
					str2 = "Reverse spin"
					flag11 = false
					flag12 = true
				else
					local flag13 = str == "motortorque" or str == "wheeltorque" or str == "torque"
					str2 = nil
					flag11 = false
					flag12 = false

					if flag13 then
						fn6("Wheel torque", arg4, v9)
						str2 = nil
					end
				end
			elseif arg6 == "Delay" then
				str2 = nil
				flag11 = false
				flag12 = false

				if str == "waitduration" then
					str2 = "Delay"
					flag11 = true
				end
			elseif arg6 == "JetTurbine" then
				if str == "maxspeed" then
					str2 = "Jet speed"
					flag11 = true
					flag12 = false
				else
					str2 = nil
					flag11 = false
					flag12 = false

					if str == "maxforce" then
						str2 = "Max force"
						flag11 = true
					end
				end
			elseif arg6 == "Rope" then
				str2 = nil
				flag11 = false
				flag12 = false

				if str == "length" then
					str2 = "Length"
					flag11 = true
				end
			elseif arg6 == "Bar" then
				if str == "length" then
					str2 = "Length"
					flag11 = true
					flag12 = false
				else
					str2 = nil
					flag11 = false
					flag12 = false

					if str == "anglelimit" then
						str2 = "Angle limit"
						flag11 = true
					end
				end
			else
				str2 = nil
				flag11 = false
				flag12 = false

				if arg6 == "Spring" then
					str2 = ({
						stiffness = "Stiffness",
						damping = "Damping",
						minlength = "Min length",
						targetlength = "Target length",
						maxlength = "Max length",
					})[str]

					flag11 = true
				end
			end

			if str2 then
				if flag11 then
					QueueBatchedProperty(str2, arg4, v9)
				else
					if flag12 then
						flag12 = v9 == true

						if not flag12 then
							flag12 = tostring(v9):lower() == "true"
						end

						flag12 = flag12 or tostring(v9) == "1"
					end

					if flag12 then
						QueueBatchedProperty(str2, arg4)
					end
				end
			end
		end
	end

	GetPistonProperty = function(arg4, arg5)
		if not arg4 then
			return nil
		end
		local str = tostring(arg5):lower():gsub("[%s_%-]", "")

		for k, v9 in pairs(arg4) do
			if tostring(k):lower():gsub("[%s_%-]", "") == str then
				return v9
			end
		end

		for _, v9 in ipairs({ arg4.ExtraProps, arg4.NumberValues, arg4.StringValues, arg4.BoolValues }) do
			if type(v9) ~= "table" then
				continue
			end

			for k, v10 in pairs(v9) do
				if tostring(k):lower():gsub("[%s_%-]", "") == str then
					return v10
				end
			end
		end

		return nil
	end

	GetPistonTargetLength = function(arg4)
		return math.max(0, tonumber(GetPistonProperty(arg4, "ExtendLength")) or 5)
	end

	GetPistonLastDirection = function(arg4)
		return GetPistonProperty(arg4, "LastDirection") or GetPistonProperty(arg4, "LastDirrection")
	end

	GetPistonSpeed = function(arg4)
		return math.max(0, tonumber(GetPistonProperty(arg4, "Speed")) or 0)
	end

	SetPistonLengthBeforePush = function(arg4, arg5)
		if not arg4 or not arg4.Parent then
			return false
		end
		return SetSpecificProperty("Piston length", arg4, GetPistonTargetLength(arg5))
	end

	SetPistonLastDirectionBeforePush = function(arg4)
		return arg4 ~= nil and arg4.Parent ~= nil
	end

	InvokeBuildingTool = function(arg4, arg5, arg6, arg7)
		if flag6 or flag5 then
			return false
		end
		local BuildingTool = GetFreshToolRF("BuildingTool")
		if not BuildingTool then
			return false
		end

		return pcall(function()
			if arg7 then
				BuildingTool:InvokeServer(arg4, arg5, v7, arg6, true, arg6, arg7, true)
			else
				BuildingTool:InvokeServer(arg4, arg5, nil, nil, true, arg6, false)
			end
		end)
	end

	InvokeScalingTool = function(arg4, arg5, arg6)
		if flag6 or flag5 then
			return false
		end
		local ScalingTool = GetFreshToolRF("ScalingTool")
		if not ScalingTool then
			return false
		end

		return pcall(function()
			ScalingTool:InvokeServer(arg4, arg5, arg6)
		end)
	end

	InvokePistonTool = function(arg4)
		if flag6 or flag5 then
			return false
		end
		local inputLocalScript = game:GetService("ReplicatedStorage"):FindFirstChild("InputLocalScript")
		inputLocalScript = inputLocalScript and inputLocalScript:FindFirstChild("QueueBlocksRequest")
		local localPlayer = game:GetService("Players").LocalPlayer
		localPlayer = localPlayer and localPlayer.Character
		if not inputLocalScript or not arg4 or not localPlayer then
			return false
		end

		return pcall(function()
			inputLocalScript:FireServer({ { arg4, true, false, false, localPlayer, true, false, true, true, false } })
		end)
	end

	local flag11 = false

	IsPistonExtended = function(arg4, arg5)
		if not arg4 or not arg4.Parent then
			return false
		end
		local topPart = arg4:FindFirstChild("TopPart")
		local blackPart = arg4:FindFirstChild("BlackPart")
		if not topPart or not blackPart then
			return false
		end
		return (topPart.Position - blackPart.Position).Magnitude >= (tonumber(arg5) or 5) - 0.25
	end

	PushPistonWhenClose = function(arg4, arg5)
		if flag6 or flag5 or not arg4 then
			return false
		end

		while flag11 do
			if flag6 or flag5 then
				return false
			end
			task.wait()
		end

		flag11 = true
		local localPlayer = game:GetService("Players").LocalPlayer
		local character_ = localPlayer and localPlayer.Character
		local humanoidRootPart2 = character_ and character_:FindFirstChild("HumanoidRootPart")
		local pPart = arg4:FindFirstChild("PPart") or arg4:WaitForChild("PPart", 5)
		if not character_ or not humanoidRootPart2 or not pPart then
			flag11 = false
			return false
		end
		local cFrame2 = humanoidRootPart2.CFrame
		local assemblyLinearVelocity = humanoidRootPart2.AssemblyLinearVelocity
		local assemblyAngularVelocity = humanoidRootPart2.AssemblyAngularVelocity
		local anchored_ = humanoidRootPart2.Anchored
		local humanoid_ = character_:FindFirstChildOfClass("Humanoid")
		local autoRotate = humanoid_ and humanoid_.AutoRotate
		local platformStand = humanoid_ and humanoid_.PlatformStand
		local cframe = CFrame.new(pPart.Position + pPart.CFrame.LookVector * 3 + Vector3.new(0, 2, 0), pPart.Position)
		local n4 = math.clamp(4.8 / math.max(1, tonumber(AUTO_BUILDER_SPEED) or 24), 0.03, 0.2)

		local function fn7()
			if not character_ or not character_.Parent then
				return
			end
			local humanoidRootPart3 = character_:FindFirstChild("HumanoidRootPart")

			if humanoidRootPart3 then
				pcall(function()
					character_:PivotTo(cFrame2)
				end)

				pcall(function()
					humanoidRootPart3.CFrame = cFrame2
				end)

				pcall(function()
					humanoidRootPart3.AssemblyLinearVelocity = assemblyLinearVelocity
				end)

				pcall(function()
					humanoidRootPart3.AssemblyAngularVelocity = assemblyAngularVelocity
				end)

				pcall(function()
					humanoidRootPart3.Anchored = anchored_ == true
				end)
			end

			if humanoid_ and humanoid_.Parent then
				pcall(function()
					humanoid_.PlatformStand = platformStand == true

					if autoRotate ~= nil then
						humanoid_.AutoRotate = autoRotate
					end

					humanoid_:ChangeState(Enum.HumanoidStateType.GettingUp)
				end)
			end
		end

		local flag12 = false

		for i = 1, 3 do
			if flag6 or flag5 then
				flag12 = false
				break
			elseif not flag12 then
				pcall(function()
					character_:PivotTo(cframe)
				end)

				humanoidRootPart2.CFrame = cframe

				pcall(function()
					humanoidRootPart2.Anchored = true
				end)

				task.wait(n4)
				local n5 = tick() + math.max(0.12, n4 * 3)

				while (humanoidRootPart2.Position - pPart.Position).Magnitude > 10 and tick() < n5 do
					pcall(function()
						character_:PivotTo(cframe)
					end)

					humanoidRootPart2.CFrame = cframe
					task.wait()
				end

				InvokePistonTool(arg4)
				task.wait(n4)
				flag12 = IsPistonExtended(arg4, arg5)
				continue
			end

			break
		end

		fn7()
		flag11 = false
		return flag12
	end

	IsPistonEnabled = function(arg4)
		local v9 = GetPistonProperty(arg4, "PistonOn")

		if v9 ~= nil then
			if typeof(v9) == "boolean" then
				return v9
			end
			local flag12 = tonumber(v9) == 1

			if not flag12 then
				flag12 = tostring(v9):lower() == "on"
			end

			if not flag12 then
				flag12 = tostring(v9):lower() == "true"
			end

			return flag12 or tostring(v9) == "1"
		end

		local v10 = GetPistonLastDirection(arg4)
		if tonumber(v10) ~= nil then
			return tonumber(v10) == 1
		end
		local str = tostring(v10 or ""):lower()
		if str ~= "" then
			return str == "push" or str == "extend" or str == "forward" or str == "on" or str == "true"
		end
		return true
	end

	InvokePaintingTool = function(arg4, arg5)
		if flag6 or flag5 then
			return false
		end

		if arg4 and arg5 then
			table.insert(tbl6, { arg4, arg5 })
		end

		return true
	end

	FlushPaintQueue = function()
		if flag6 or flag5 then
			return false
		end
		local n4 = #tbl6
		local PaintingTool = GetFreshToolRF("PaintingTool")
		if not PaintingTool then
			return false
		end

		for i = 1, n4, 10000 do
			if flag6 or flag5 then
				return false
			end
			local tbl10 = {}
			local n5 = math.min(i + 9999, n4)

			for i2 = i, n5 do
				table.insert(tbl10, tbl6[i2])
			end

			pcall(function()
				PaintingTool:InvokeServer(tbl10)
			end)

			if n5 < n4 then
				task.wait()
			end
		end

		table.clear(tbl6)
		return true
	end

	RenameBlock = function(arg4, name)
		if arg4 then
			arg4.Name = name
		end
	end

	ProcessPart = function(arg4, arg5)
		local parentName = arg4.ParentName

		if flag9 then
			local v9 = tbl8[parentName]
			if not v9 or #v9 == 0 then
				return nil
			end

			if parentName == "Piston" and arg4.CFrame then
				local position_ = arg4.CFrame.Position
				local v10 = nil
				local v11 = nil

				for i, v12 in ipairs(v9) do
					local pPart = v12:FindFirstChild("PPart")
					pPart = pPart and pPart.Position

					if pPart then
						local magnitude = (pPart - position_).Magnitude

						if not v10 or magnitude < v10 then
							v10 = magnitude
							v11 = i
						end
					end
				end

				if v11 then
					return table.remove(v9, v11)
				end
			end

			return table.remove(v9, 1)
		end

		Data = Data or (LocalPlayer and LocalPlayer:FindFirstChild("Data")) or (game:GetService("Players").LocalPlayer and game:GetService("Players").LocalPlayer:FindFirstChild("Data"))
		local value_ = (Data and Data:FindFirstChild(parentName) and tonumber(Data[parentName].Value)) or 1
		local n4 = 1000 + arg5
		InvokeBuildingTool(parentName, value_, arg4.CFrame, arg4.SecondaryPartCFrame)
	end

	local n4 = 0
	local flag12 = false

	ProcessAllParts = function()
		local now = tick()
		if flag6 or flag5 then
			return
		end
		local BuildingTool = GetFreshToolRF("BuildingTool")
		if not BuildingTool then
			return
		end
		local ScalingTool = GetFreshToolRF("ScalingTool")
		local PaintingTool = GetFreshToolRF("PaintingTool")
		local PaintingTool2 = PaintingTool
		local tbl10 = {}
		local tbl11 = {}
		local tbl12 = {}
		local tbl13 = {}

		for i = 1, #tbl4 do
			local v9 = tbl4[i]
			local v10 = tbl5[i]

			if v9.ParentName == "Piston" then
				table.insert(tbl10, v9)
				table.insert(tbl12, v10)
			else
				table.insert(tbl11, v9)
				table.insert(tbl13, v10)
			end
		end

		n4 = #tbl10 + #tbl11
		local n5 = 0
		local n6 = 0
		local n7 = 0
		local tbl14 = {}
		local n8 = 0
		local tbl15 = {}
		local n9 = os.clock() + 0.024

		local function fn7()
			if n9 <= os.clock() then
				task.wait()
				n9 = os.clock() + 0.024
			end
		end

		local function fn8(arg4, arg5, arg6)
			if not arg4 or not arg5 then
				return
			end
			tbl15[#tbl15 + 1] = { block = arg4, data = arg5, color = arg6 }
		end

		local function fn9()
			local PaintingTool3 = EquipToolByName("PaintingTool")
			local remoteFunction = PaintingTool3 and PaintingTool3:FindFirstChildWhichIsA("RemoteFunction") or PaintingTool2
			if not remoteFunction then
				return false
			end
			local tbl16 = {}

			for i = 1, #tbl15, 10000 do
				local tbl17 = {}

				for i2 = i, math.min(i + 9999, #tbl15) do
					local v9 = tbl15[i2]

					if v9.block and v9.block.Parent and v9.color then
						tbl17[#tbl17 + 1] = { v9.block, v9.color }
					end
				end

				if #tbl17 > 0 then
					tbl16[#tbl16 + 1] = tbl17
				end
			end

			local n10 = #tbl16

			for _, v9 in ipairs(tbl16) do
				task.spawn(function()
					pcall(function()
						remoteFunction:InvokeServer(v9)
					end)

					n10 = math.max(0, n10 - 1)
				end)
			end

			while n10 > 0 and not flag6 and not flag5 do
				task.wait()
			end

			return not flag6 and not flag5
		end

		local function fn10()
			local ScalingTool2 = EquipToolByName("ScalingTool")
			local remoteFunction = ScalingTool2 and ScalingTool2:FindFirstChildWhichIsA("RemoteFunction") or ScalingTool
			if not remoteFunction then
				return false
			end
			local n10 = math.clamp(tonumber(AUTO_BUILDER_SPEED) or 24, 1, 1000)
			local n11 = 1
			local n12 = 0
			local n13 = 0
			local n14 = #tbl15
			local n15 = 0

			local function fn11()
				while true do
					if not flag6 and not flag5 then
						local v9 = n11
						n11 += 1

						if not (n14 < v9) then
							local v10 = tbl15[v9]

							if v10 and v10.block and v10.block.Parent then
								local size_ = v10.data.Size

								pcall(function()
									remoteFunction:InvokeServer(v10.block, size_, v10.data.CFrame)
								end)
							end

							n13 += 1
							local now2 = tick()

							if n13 == n14 or now2 - n15 >= 0.08 then
								n15 = now2

								if v4 and v4.Frame and v4.Frame.Parent then
									v4:SetProgress(n13, math.max(n14, 1), "Scaling")
									v4:Update(string.format("Scaling blocks: %d/%d remote operations complete", n13, n14))
								end
							end

							if n13 % 8 == 0 then
								task.wait()
							end

							continue
						end
					end

					break
				end

				n12 -= 1
			end

			for i = 1, math.min(n10, n14) do
				n12 += 1
				task.spawn(fn11)
			end

			while n12 > 0 and not flag6 and not flag5 do
				task.wait()
			end

			return not flag6 and not flag5
		end

		local thread2 = nil

		v4 = CreateLiveProgressNotification("Build Progress", function()
			flag6 = true
			flag5 = true
			flag10 = false
			flag11 = false
			table.clear(tbl6)
			table.clear(tbl4)
			table.clear(tbl5)
			table.clear(tbl7.Generic)
			table.clear(tbl7.Collision)
			table.clear(tbl7.Transparency)

			if thread2 then
				task.cancel(thread2)
			end

			for _, v9 in ipairs(tbl3) do
				pcall(task.cancel, v9)
			end

			if thread then
				pcall(task.cancel, thread)
			end

			table.clear(tbl3)

			if v4 and v4.Frame and v4.Frame.Parent then
				v4:Notify("Cancelled — queued operations cleared")

				task.delay(0.35, function()
					if v4 and v4.Frame and v4.Frame.Parent then
						v4:Destroy()
					end

					v4 = nil
				end)
			end

			FinishBuildSession()

			showNotification({
				Title = "Cancelled",
				Content = "Build stopped and all queued operations were cleared",
				Icon = "info",
				Duration = 5,
			})
		end)

		local tbl16 = {}
		local tbl17 = {}
		local n10 = 0

		for _, v9 in ipairs(tbl4) do
			fn7()
			local str = tostring(v9.ParentName or "Unknown")
			local v10 = GetBlockUnits(str, v9.Size)
			tbl16[str] = (tbl16[str] or 0) + v10
			n10 += v10
		end

		for k in pairs(tbl16) do
			local v9 = Data and Data:FindFirstChild(k)
			tbl17[k] = v9 and tonumber(v9.Value) or 0
		end

		v4:SetBlockTotals(tbl16, tbl17)
		v4:SetPreview(tbl4, tbl5)

		if not flag4 then
			v4:SetState("MissingTools", "PropertiesTool missing — property updates may fail")
		end

		v4:SetState("Working", "Large build can take 1min to 10mins, please be patient (depends on your phone).")

		ProgressNotify = function(arg4)
			if v4 and v4.Frame and v4.Frame.Parent then
				v4:Notify(arg4)
			end
		end

		local n11 = 0

		for _, v9 in ipairs(tbl4) do
			fn7()
			local v10 = Data and Data:FindFirstChild(v9.ParentName)

			if not (v10 and v10.Value ~= nil and v10.Value ~= "") then
				n11 += 1
			end
		end

		if n11 > 0 then
			local str = string.format("%d part(s) are unavailable and will be skipped", n11)
			v4:SetState("Partial", str)
			ProgressNotify(str)
			showNotification({ Title = "Partial build", Content = str, Icon = "triangle-alert", Duration = 7 })
		end

		thread2 = task.spawn(function()
			while v4.Frame and v4.Frame.Parent and not flag5 do
				task.wait(0.12)
			end
		end)

		local n12 = 0
		local v9 = nil

		UpdatePhase = function(arg4, arg5, arg6, arg7)
			if flag6 then
				return
			end

			if v4 and v4.Frame and v4.Frame.Parent then
				local now2 = tick()
				if now2 - n12 < 0.08 and arg5 < arg6 then
					return
				end
				n12 = now2

				if arg4 ~= v9 then
					v9 = arg4
					v4:SetState(arg7 or "Working")
				end

				if arg4 == "Scaling" then
					v4:SetProgress(n7, math.max(n10, 1), "Scaling")
					v4:Update(string.format("Scaling Blocks from Y (%d)/%d units scaled", n7, n10))
				else
					v4:SetProgress(n7, math.max(n10, 1), arg4)
				end
			end
		end

		local n13 = 0
		local n14 = 0
		local tbl18 = {}
		local n15 = n4 * 0.03
		local n16 = n4 * 0.1
		local n17 = 0.03
		local n18 = 0
		local n19 = 0
		local n20 = 0

		for _, v10 in ipairs(tbl4) do
			fn7()

			if v10.HasTransparency then
				n18 += 1
			end

			if v10.HasCanCollide and not v10.CanCollide then
				n18 += 1
			end

			if v10.HasCastShadow and not v10.CastShadow then
				n18 += 1
			end

			if v10.HasAnchored and not v10.Anchored then
				n18 += 1
			end

			if v10.ExtraProps then
				for k in pairs(v10.ExtraProps) do
					n18 += 1
				end
			end

			n19 = n18 * n17

			if v10.ParentName == "Piston" then
				local v11, v12, v13 = ipairs({ v10.ExtraProps, v10.NumberValues, v10.StringValues, v10.BoolValues })
				local flag13 = false

				for _, v14 in v11, v12, v13 do
					local v15 = pairs
					v14 = v14 or {}

					for k, v16 in v15(v14) do
						local str = tostring(k):lower()

						if str == "pistonon" or str == "lastdirection" or str == "lastdirrection" then
							flag13 = typeof(v16) == "boolean" and v16 or tonumber(v16) == 1

							if not flag13 then
								flag13 = tostring(v16):lower() == "on"
							end

							if not flag13 then
								flag13 = tostring(v16):lower() == "true"
							end

							if not flag13 then
								continue
							end
						else
							continue
						end

						break
					end

					if not flag13 then
						continue
					end
					break
				end

				if flag13 then
					n20 += 15
				end
			end
		end

		FormatEstimatedTime = function(arg4)
			if arg4 < 60 then
				return string.format("%.1fs", arg4)
			end
			local floor_ = math.floor
			return string.format("%dm %02ds", math.floor(arg4 / 60), floor_(arg4 % 60))
		end

		v4.SetEstimate = function(arg4, arg5)
			local n21 = math.clamp(tonumber(arg5) or 0, 0, math.max(n18, 1))
			local text = string.format("ETA: %s | property %d/%d", FormatEstimatedTime(math.max(0, n18 - n21) * n17), n21, n18)

			if etaLabel and etaLabel.Parent then
				etaLabel.Text = text
			end
		end

		v4:SetEstimate(n8)
		local v10 = GetOwnerBlocksFolder()
		local tbl19 = {}

		if v10 then
			for _, child in ipairs(v10:GetChildren()) do
				tbl19[child] = true
			end
		end

		local n21 = 0
		local tbl20 = {}
		local v11 = n4
		local n22 = 0

		GetAvailableBlockCount = function(arg4)
			local v12 = Data and Data:FindFirstChild(arg4)
			return v12 and tonumber(v12.Value) or 0
		end

		GetPlacedBlockCount = function()
			local n23 = 0

			if v10 then
				for _, child in ipairs(v10:GetChildren()) do
					if not tbl19[child] then
						n23 += 1
					end
				end
			end

			return n23
		end

		UpdatePlacementProgress = function(arg4)
			if not v4 or not v4.Frame or not v4.Frame.Parent then
				return
			end
			local n23 = math.clamp(tonumber(n21) or 0, 0, v11)
			local n24 = math.max(0, tonumber(GetAvailableBlockCount(arg4)) or 0)
			v4:SetState("Setting", string.format("Placing blocks (%s) • placed %d/%d • inventory %d", tostring(arg4), n23, v11, n24))
		end

		PrepareInfiniteBlocks = function()
			if not flag or flag6 or flag5 then
				return true
			end

			if not v10 or not v7 then
				return false
			end
			local tbl21 = {}

			for _, v12 in ipairs(tbl4) do
				local str = tostring(v12.ParentName or "")

				if str:lower():find("block", 1, true) then
					local n23 = 1

					if type(GetBlockUnits) == "function" then
						n23 = math.max(1, tonumber(GetBlockUnits(str, v12.Size)) or 1)
					end

					tbl21[str] = (tbl21[str] or 0) + n23
				end
			end

			local vector = Vector3.new(251.799, 1.1755e-38, 298.99997)

			if math.abs(v7.CFrame.LookVector.X) > 0.5 then
				vector = Vector3.new(298.99997, 1.1755e-38, 251.799)
			end

			local cframe = CFrame.new(v7.Position.X, -3.0000000054978e+38, v7.Position.Z)
			local tbl22 = {}
			local n23 = 0

			for k, v12 in pairs(tbl21) do
				local n24 = math.max(0, v12 - GetAvailableBlockCount(k))

				if n24 > 0 then
					local n25 = math.max(1, math.ceil(n24 / 4) + 1)
					tbl22[k] = { missing = n24, calls = n25 }
					n23 += n25
				end
			end

			if n23 == 0 then
				if v4 then
					v4:Update("INF Blocks: inventory already sufficient")
				end

				return true
			end

			local n24 = 0
			local n25 = 0

			if v4 then
				v4:SetBulkProgress(0, math.max(n23, 1), "INF Blocks")
				v4:Update(string.format("INF Blocks: 0/%d dispatched instantly", n23))
			end

			local n26 = 0

			for k, v12 in pairs(tbl22) do
				if flag6 or flag5 then
					return false
				end
				local value_ = Data and Data:FindFirstChild(k) and Data[k].Value or nil
				local localPlayer = game:GetService("Players").LocalPlayer
				local character_

				if localPlayer then
					character_ = localPlayer.Character or localPlayer.CharacterAdded:Wait()
				else
					character_ = localPlayer
				end

				localPlayer = localPlayer and localPlayer:FindFirstChildOfClass("Backpack")

				for _, v13 in ipairs({ "BuildingTool", "ScalingTool" }) do
					local v14 = character_ and character_:FindFirstChild(v13)

					if not v14 and localPlayer then
						v14 = localPlayer:FindFirstChild(v13)
					end

					if v14 and v14.Parent ~= character_ then
						pcall(function()
							v14.Parent = character_
						end)
					end
				end

				task.wait(0.05)
				local buildingTool = character_ and character_:FindFirstChild("BuildingTool")
				local scalingTool = character_ and character_:FindFirstChild("ScalingTool")
				local rf_ = buildingTool and buildingTool:FindFirstChild("RF")
				local rf_2 = scalingTool and scalingTool:FindFirstChild("RF")

				if not value_ or not rf_ or not rf_2 then
					showNotification({
						Title = "INF Blocks",
						Content = "Missing BuildingTool/ScalingTool RF for " .. k,
						Icon = "triangle-alert",
						Duration = 6,
					})

					continue
				end

				local tbl23 = {}

				for _, child in ipairs(v10:GetChildren()) do
					tbl23[child] = true
				end

				if not pcall(function()
					rf_:InvokeServer(k, value_, v7, CFrame.new(0, -3.0000000054978e+38, 0), true)
				end) then
					showNotification({
						Title = "INF Blocks",
						Content = "Seed placement request failed for " .. k,
						Icon = "triangle-alert",
						Duration = 6,
					})

					continue
				end

				local v13 = nil
				local n27 = tick() + 8

				while true do
					for _, child in ipairs(v10:GetChildren()) do
						if not tbl23[child] and child.Name:gsub("%d+$", "") == k then
							v13 = child

							pcall(function()
								child:SetAttribute("LexusHubInfSeed", true)
							end)

							break
						end
					end

					if not v13 then
						task.wait(0.1)
					end

					if not (v13 or tick() >= n27 or flag6 or flag5) then
						continue
					end
					break
				end

				if v13 then
					for i = 1, v12.calls do
						if flag6 or flag5 then
							return false
						end
						n25 += 1

						task.spawn(function()
							pcall(function()
								rf_2:InvokeServer(v13, vector, cframe)
							end)

							n25 = math.max(0, n25 - 1)
							n24 += 1
						end)

						n26 += 1
					end

					if v4 then
						v4:SetBulkProgress(n26, math.max(n23, 1), "INF Blocks")
						v4:Update(string.format("INF Blocks: %d/%d dispatched instantly", n26, n23))
					end
				else
					showNotification({
						Title = "INF Blocks",
						Content = "Seed was not replicated for " .. k,
						Icon = "triangle-alert",
						Duration = 6,
					})
				end
			end

			while n25 > 0 and not flag6 and not flag5 do
				task.wait()
			end

			if flag6 or flag5 then
				return false
			end

			if v4 then
				v4:SetBulkProgress(n23, math.max(n23, 1), "INF Blocks")
				v4:Update(string.format("INF Blocks: %d/%d dispatched instantly — placing build", n23, n23))
			end

			return true
		end

		local connection = nil

		if v10 then
			connection = v10.ChildAdded:Connect(function(child)
				if tbl19[child] then
					return
				end
				n21 = math.min(n21 + 1, v11)
				local str = child.Name:gsub("%d+$", "")
				tbl20[str] = (tbl20[str] or 0) + 1

				if v4 and v4.Frame and v4.Frame.Parent and (n21 == v11 or tick() - n22 >= 0.08) then
					n22 = tick()
					v4:SetState("Setting", string.format("Placing blocks (%s) • placed %d/%d", str, n21, v11))
				end
			end)
		end

		local tbl21 = {}

		for i, v12 in ipairs(tbl10) do
			local v13 = Data and Data:FindFirstChild(v12.ParentName)

			if v13 and v13.Value ~= nil and v13.Value ~= "" then
				table.insert(tbl21, { data = v12, index = i })
			end
		end

		local n23 = 0

		for _, v12 in ipairs(tbl21) do
			DispatchFastAsync(function()
				local data = v12.data
				local parentName = data.ParentName
				local value_ = Data and Data:FindFirstChild(parentName) and Data[parentName].Value or nil

				if value_ then
					UpdatePlacementProgress(parentName, v12.index)
					local n24 = 1000 + v12.index
					InvokeBuildingTool(parentName, value_, data.CFrame, data.SecondaryPartCFrame)
				end

				n23 += 1
			end)
		end

		while true do
			if flag6 then
				return
			else
				task.wait()
				if n23 >= #tbl21 or flag5 then
					break
				end
			end
		end

		if flag6 then
			return
		end
		local max = math.max
		local min = math.min
		local n24 = tick() + max(2, min(12, math.max(1, #tbl10) * 0.02))

		while true do
			if flag6 then
				return
			else
				local n25 = 0

				if v10 then
					for _, child in ipairs(v10:GetChildren()) do
						if not tbl19[child] then
							n25 += 1
						end
					end
				end

				if n25 < #tbl10 then
					task.wait(0.1)
				end

				if n25 >= #tbl10 or tick() >= n24 or flag5 then
					break
				end
			end
		end

		if v10 then
			for _, child in ipairs(v10:GetChildren()) do
				if not tbl19[child] then
					local str = child.Name:gsub("%d+$", "")
					tbl8[str] = tbl8[str] or {}
					table.insert(tbl8[str], child)
					tbl9[child] = true
				end
			end
		end

		flag9 = true

		for i, v12 in ipairs(tbl10) do
			if not flag5 then
				DispatchFastAsync(function()
					local v13 = ProcessPart(v12, i)
					local parentName = v12.ParentName
					if not GetOwnerBlocksFolder() then
						return
					end

					if v13 then
						v12.LiveBlock = v13
						RenameBlock(v13, parentName .. tostring(i))
						local v14 = IsPistonEnabled(v12)

						if v14 then
							SetPistonLengthBeforePush(v13, v12)
							task.wait(0.35)
							PushPistonWhenClose(v13, GetPistonTargetLength(v12))
						end

						fn8(v13, v12, tbl12[i])
						n6 += 1
						local v15 = GetBlockUnits(v12.ParentName, v12.Size)
						n7 += v15
						tbl14[v12.ParentName] = (tbl14[v12.ParentName] or 0) + v15
						v4:SetBlockProgress(v12.ParentName, tbl14[v12.ParentName], tbl16[v12.ParentName] or v15)
						UpdatePhase("Building", n5, n4, "Building")
						local n25 = tonumber(v12.Transparency) or 0

						if v12.HasTransparency then
							QueueBatchedProperty("Transparency", v13, n25)
						end

						if v12.HasCanCollide and not v12.CanCollide then
							QueueBatchedProperty("Collision", v13, nil)
						end

						if v12.HasCastShadow and not v12.CastShadow then
							QueueBatchedProperty("Cast shadow", v13, nil)
						end

						if v12.HasAnchored then
							local pPart = v13:FindFirstChild("PPart", true) or v13:FindFirstChildWhichIsA("BasePart", true)
							pPart = pPart and pPart.Anchored

							if pPart ~= nil and pPart ~= v12.Anchored then
								QueueBatchedProperty("Anchored", v13, nil)
							end
						end

						if v12.ExtraProps and next(v12.ExtraProps) then
							ApplyExtraProperties(v13, v12.ExtraProps, parentName)
						end

						n8 += 1

						if v4.SetEstimate then
							v4:SetEstimate(n8)
						end

						UpdatePhase("Set property", n8, n4, "Setting")

						if v14 then
							table.insert(tbl18, { block = v13, targetLength = GetPistonTargetLength(v12) })
						end

						n5 += 1

						task.defer(function()
							if not flag6 and not flag5 and v13 and v13.Parent then
								RenameBlock(v13, parentName)
							end
						end)
					elseif not flag12 then
						v4:SetState("Partial", "Using placed blocks; missing " .. parentName .. " blocks are skipped")
						ProgressNotify("Warning: not enough " .. parentName .. " blocks; continuing with placed blocks.")

						showNotification({
							Title = "Warning",
							Content = "Not enough " .. parentName .. " blocks; continuing with the blocks that were placed.",
							Icon = "info",
							Duration = 7,
						})

						flag12 = true
					end

					n13 += 1
				end)

				continue
			end

			break
		end

		while true do
			if flag6 then
				return
			else
				task.wait()
				if n13 == #tbl10 or flag5 then
					break
				end
			end
		end

		if flag6 then
			return
		end

		if flag6 then
			return
		end

		if #tbl18 > 0 then
			ProgressNotify("Pistons: waiting for all pistons to reach target length...")

			showNotification({
				Title = "Pistons",
				Content = "Waiting for all pistons to reach target length....",
				Icon = "info",
				Duration = 10,
			})

			WaitForPistonsExtension = function()
				local n25 = tick() + 25
				local n26 = 0

				while tick() < n25 and not flag5 and not flag6 do
					local tbl22 = {}

					for _, v12 in ipairs(tbl18) do
						if not IsPistonExtended(v12.block, v12.targetLength) then
							table.insert(tbl22, v12)
						end
					end

					if #tbl22 == 0 then
						ProgressNotify("Pistons: all fully extended")
						showNotification({ Title = "Pistons", Content = "All pistons fully extended!", Icon = "check", Duration = 3 })
						return
					end

					n26 += 1

					for _, v12 in ipairs(tbl22) do
						if not (tick() >= n25 or flag5) then
							PushPistonWhenClose(v12.block, v12.targetLength)
							continue
						end
						break
					end

					if #tbl22 > 0 then
						task.wait(math.clamp(12 / math.max(1, tonumber(AUTO_BUILDER_SPEED) or 24), 0.05, 0.5))
					end
				end

				local n27 = 0

				for _, v12 in ipairs(tbl18) do
					if not IsPistonExtended(v12.block, v12.targetLength) then
						n27 += 1
					end
				end

				if n27 == 0 then
					showNotification({ Title = "Pistons", Content = "All pistons fully extended!", Icon = "check", Duration = 3 })
				else
					ProgressNotify(tostring(n27) .. " piston(s) failed verification; continuing")

					showNotification({
						Title = "Pistons",
						Content = tostring(n27) .. " piston(s) still failed verification; continuing with other blocks.",
						Icon = "triangle-alert",
						Duration = 5,
					})
				end
			end

			WaitForPistonsExtension()
		end

		if flag then
			ProgressNotify("INF Blocks: preparing inventory after piston phase...")

			if not PrepareInfiniteBlocks() then
				ProgressNotify("INF Blocks could not be prepared; continuing with available inventory.")
			end

			if flag6 or flag5 then
				FinishBuildSession()
				return
			end
		end

		local n25 = 0

		for i, v12 in ipairs(tbl11) do
			DispatchFastAsync(function()
				local parentName = v12.ParentName
				Data = Data or (LocalPlayer and LocalPlayer:FindFirstChild("Data")) or (game:GetService("Players").LocalPlayer and game:GetService("Players").LocalPlayer:FindFirstChild("Data"))
				local v13 = Data and Data:FindFirstChild(parentName)
				local value_ = (v13 and tonumber(v13.Value)) or 1

				UpdatePlacementProgress(parentName, #tbl10 + i)
				InvokeBuildingTool(parentName, value_, v12.CFrame, v12.SecondaryPartCFrame)

				n25 += 1
			end)
		end

		while true do
			task.wait()
			if not (n25 >= #tbl11 or flag5) then
				continue
			end
			break
		end

		local max2 = math.max
		local min2 = math.min
		local n26 = tick() + max2(2, min2(12, math.max(1, #tbl11) * 0.02))

		while true do
			local n27 = 0

			if v10 then
				for _, child in ipairs(v10:GetChildren()) do
					if not tbl19[child] then
						n27 += 1
					end
				end
			end

			if n27 < n4 then
				task.wait(0.1)
			end

			if not (n27 >= n4 or tick() >= n26 or flag5) then
				continue
			end
			break
		end

		if v10 then
			for _, child in ipairs(v10:GetChildren()) do
				if not tbl19[child] then
					if not (tbl9[child] == true) and child:GetAttribute("LexusHubInfSeed") ~= true then
						local str = child.Name:gsub("%d+$", "")
						tbl8[str] = tbl8[str] or {}
						table.insert(tbl8[str], child)
						tbl9[child] = true
					end
				end
			end
		end

		for i, v12 in ipairs(tbl11) do
			if not flag5 then
				DispatchFastAsync(function()
					local v13 = ProcessPart(v12, i)
					local parentName = v12.ParentName
					if not GetOwnerBlocksFolder() then
						return
					end

					if v13 then
						v12.LiveBlock = v13
						RenameBlock(v13, parentName .. tostring(i))
						fn8(v13, v12, tbl13[i])
						n6 += 1
						local v14 = GetBlockUnits(v12.ParentName, v12.Size)
						n7 += v14
						tbl14[v12.ParentName] = (tbl14[v12.ParentName] or 0) + v14
						v4:SetBlockProgress(v12.ParentName, tbl14[v12.ParentName], tbl16[v12.ParentName] or v14)
						UpdatePhase("Building", n5, n4, "Building")
						local n27 = tonumber(v12.Transparency) or 0

						if v12.HasTransparency then
							QueueBatchedProperty("Transparency", v13, n27)
						end

						if v12.HasCanCollide and not v12.CanCollide then
							QueueBatchedProperty("Collision", v13, nil)
						end

						if v12.HasCastShadow and not v12.CastShadow then
							QueueBatchedProperty("Cast shadow", v13, nil)
						end

						if v12.HasAnchored and not v12.Anchored then
							QueueBatchedProperty("Anchored", v13, nil)
						end

						if v12.ExtraProps and next(v12.ExtraProps) then
							ApplyExtraProperties(v13, v12.ExtraProps, parentName)
						end

						n8 += 1

						if v4.SetEstimate then
							v4:SetEstimate(n8)
						end

						UpdatePhase("Set property", n8, n4, "Setting")
						n5 += 1

						task.defer(function()
							if not flag6 and not flag5 and v13 and v13.Parent then
								RenameBlock(v13, parentName)
							end
						end)
					elseif not flag12 then
						v4:SetState("Partial", "Using placed blocks; missing " .. parentName .. " blocks are skipped")
						ProgressNotify("Warning: not enough " .. parentName .. " blocks; continuing with placed blocks.")

						showNotification({
							Title = "Warning",
							Content = "Not enough " .. parentName .. " blocks; continuing with the blocks that were placed.",
							Icon = "info",
							Duration = 7,
						})

						flag12 = true
					end

					n14 += 1
				end)

				continue
			end

			break
		end

		while true do
			task.wait()
			if not (n14 == #tbl11 or flag5) then
				continue
			end
			break
		end

		UpdatePhase("Painting", 0, math.max(n4, 1), "Painting")
		fn9()
		UpdatePhase("Painting", n5, math.max(n4, 1), "Painting")
		UpdatePhase("Set property", n8, n4, "Setting")
		task.wait()
		FlushPropertyQueue()
		UpdatePhase("Scaling", 0, math.max(n10, 1), "Scaling")
		fn10()
		n6 = #tbl15
		n7 = n10
		UpdatePhase("Scaling", n7, math.max(n10, 1), "Scaling")

		local function fn11()
			local BindTool = EquipToolByName("BindTool")
			local character_ = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
			local rf_

			if BindTool then
				rf_ = BindTool:FindFirstChild("RF") or BindTool:WaitForChild("RF", 2)
			else
				rf_ = BindTool
			end

			if not rf_ then
				showNotification({
					Title = "Bindings",
					Content = "BindTool/RF was not found; blocks were loaded without bindings.",
					Icon = "triangle-alert",
					Duration = 6,
				})

				return
			end

			local blocks2 = workspace:FindFirstChild("Blocks")

			if blocks2 then
				blocks2 = blocks2:FindFirstChild(LocalPlayer.Name) or blocks2:FindFirstChild(v8)
			end

			blocks2 = blocks2 or GetOwnerBlocksFolder()
			if not blocks2 then
				return
			end
			local tbl22 = {}
			local tbl23 = {}
			local flag13 = false

			for _, v12 in ipairs(tbl4) do
				local num = tonumber(v12.SourceID)

				if num and v12.LiveBlock then
					tbl23[num] = v12.LiveBlock
					flag13 = true
				end

				local liveBlock = v12.LiveBlock

				if liveBlock then
					local str = liveBlock.Name:gsub("%d+$", "")
					local flag14 = str == "Switch" or str == "CarSeat" or str == "VehicleSeat" or str == "Gate" or str == "Button" or str == "Delay" or str == "SwitchBig" or str == "Lever"

					if v12.BindTable and type(v12.BindTable) == "table" or v12.Binds and type(v12.Binds) == "table" or flag14 then
						tbl22[#tbl22 + 1] = { block = liveBlock, table = v12.BindTable or v12.Binds or {}, sourceID = num }
					end
				end
			end

			local tbl24 = {}
			local tbl25 = {}

			for _, v12 in ipairs(tbl4) do
				if v12.LiveBlock then
					local tbl26 = {}

					if v12.ControllerRef ~= nil then
						table.insert(tbl26, tostring(v12.ControllerRef))
					end

					if type(v12.ControllerRefs) == "table" then
						for _, controllerRef in ipairs(v12.ControllerRefs) do
							table.insert(tbl26, tostring(controllerRef))
						end
					end

					if #tbl26 > 0 then
						tbl24[v12.LiveBlock] = tbl26
					end

					local tbl27 = {}

					if type(v12.ControllerRefIDs) == "table" then
						for _, controllerRefID in ipairs(v12.ControllerRefIDs) do
							local num = tonumber(controllerRefID)

							if num then
								table.insert(tbl27, num)
							end
						end
					end

					if #tbl27 > 0 then
						tbl25[v12.LiveBlock] = tbl27
					end
				end
			end

			local tbl26 = { piston = {}, motor = {}, servo = {}, lightbulb = {} }

			for _, v12 in ipairs(tbl4) do
				local liveBlock = v12.LiveBlock
				local str = tostring(v12.ParentName or ""):gsub("%d+$", ""):lower()

				if str == "frontwheel" or str == "backwheel" then
					str = "motor"
				end

				if liveBlock and tbl26[str] then
					table.insert(tbl26[str], liveBlock)
				end
			end

			local tbl27 = { piston = {}, motor = {}, servo = {}, lightbulb = {} }
			local tbl28 = { piston = {}, motor = {}, servo = {}, lightbulb = {} }

			for _, v12 in ipairs(tbl22) do
				local str = v12.block.Name:gsub("%d+$", "")
				local v13 = ipairs
				local table_ = v12.table or {}

				for _, v14 in v13(table_) do
					if type(v14) == "table" then
						local num = tonumber(v14[1])
						local str2 = tostring(v14[2] or "")

						if num then
							local str3 = str2 == "BindFire" and "lightbulb" or (str2 == "BindLeft" or str2 == "BindRight") and "servo" or (str == "CarSeat" or str == "VehicleSeat") and "motor" or "piston"

							if not tbl28[str3][num] then
								tbl28[str3][num] = true
								table.insert(tbl27[str3], num)
							end
						end
					end
				end
			end

			local tbl29 = { piston = {}, motor = {}, servo = {}, lightbulb = {} }

			for k, v12 in pairs(tbl27) do
				table.sort(v12)

				for i, v13 in ipairs(v12) do
					tbl29[k][v13] = tbl26[k][i]
				end
			end

			local n27 = 0

			for _, v12 in ipairs(tbl22) do
				local block = v12.block
				local tbl30 = {}

				local function fn12(arg4, arg5, arg6, arg7)
					local str = tostring(arg4 or ""):gsub("%d+$", ""):lower()
					local str2 = tostring(arg7 or ""):gsub("%d+$", ""):lower()

					if str ~= "motor" and str ~= "frontwheel" and str ~= "backwheel" and str ~= "piston" and str ~= "servo" and str ~= "lightbulb" then
						if arg5 == "BindFire" then
							str = "lightbulb"
						elseif arg5 == "BindLeft" or arg5 == "BindRight" then
							str = "servo"
						elseif str2 == "carseat" or str2 == "vehicleseat" then
							str = "motor"
						else
							str = "piston"
						end
					end

					if not arg6 then
						return
					end

					if arg5 == "BindWait" then
						return
					end

					if arg5 == "BindFire" then
						tbl30.Activate = tbl30.Activate or {}
						table.insert(tbl30.Activate, arg6)
					elseif arg5 == "BindLeft" then
						tbl30.Left = tbl30.Left or {}
						table.insert(tbl30.Left, arg6)
					elseif arg5 == "BindRight" then
						tbl30.Right = tbl30.Right or {}
						table.insert(tbl30.Right, arg6)
					elseif arg5 == "BindDown" and (str == "motor" or str == "frontwheel" or str == "backwheel") then
						tbl30.Backward = tbl30.Backward or {}
						table.insert(tbl30.Backward, arg6)
					elseif arg5 == "BindUp" and (str == "motor" or str == "frontwheel" or str == "backwheel") then
						tbl30.Forward = tbl30.Forward or {}
						table.insert(tbl30.Forward, arg6)
					elseif str == "piston" then
						local str3 = arg5 == "BindDown" and "Pull" or arg5 == "BindUp" and "Push"

						if str3 then
							tbl30[str3] = tbl30[str3] or {}
							table.insert(tbl30[str3], arg6)
						end
					end
				end

				local function fn13(arg4, arg5)
					if not arg4 then
						return nil
					end
					return arg4:FindFirstChild(arg5, true)
				end

				local flag14 = false
				local flag15 = false

				if v12.sourceID then
					for _, v13 in ipairs(tbl4) do
						local liveBlock = v13.LiveBlock

						if liveBlock and type(v13.Binds) == "table" then
							for _, bind in ipairs(v13.Binds) do
								if type(bind) == "table" then
									local num = tonumber(bind[1] or bind.ControllerID or bind.ControllerId)
									local str = tostring(bind[2] or bind.Direction or "")

									if num == v12.sourceID then
										fn12(liveBlock.Name:gsub("%d+$", ""):lower(), str, fn13(liveBlock, str), block.Name:gsub("%d+$", ""))
										flag15 = true
										flag14 = true
									end
								end
							end
						end
					end
				end

				local flag16 = not flag15

				if flag16 then
					for _, child in ipairs(blocks2:GetChildren()) do
						local controllerRef = child:FindFirstChild("ControllerRef")
						local value_ = nil

						if controllerRef then
							if controllerRef:IsA("ObjectValue") then
								value_ = controllerRef.Value
							else
								local str = tostring(controllerRef.Value or "")
								value_ = nil

								for _, child2 in ipairs(blocks2:GetChildren()) do
									if child2.Name == str or child2.Name:gsub("%d+$", "") == str then
										value_ = child2
										break
									else
										value_ = nil
									end
								end
							end
						end

						local tbl31 = tbl24[child] or {}
						local tbl32 = tbl25[child] or {}
						local flag17 = false

						if v12.sourceID then
							for _, v13 in ipairs(tbl32) do
								if v13 == v12.sourceID then
									flag17 = true
									break
								end
							end
						end

						local str = block.Name:gsub("%d+$", "")
						local flag18 = false

						if #tbl32 == 0 then
							for _, v13 in ipairs(tbl31) do
								if v13 == str or v13 == block.Name then
									flag18 = true
									break
								end
							end
						end

						if value_ == block or flag17 or flag18 then
							local str2 = child.Name:gsub("%d+$", ""):lower()

							for _, v13 in ipairs({ "BindDown", "BindUp", "BindLeft", "BindRight", "BindFire" }) do
								local name = block.Name
								local gsub_ = name.gsub
								fn12(str2, v13, fn13(child, v13), gsub_(name, "%d+$", ""))
							end

							flag14 = true
						end
					end
				end

				if flag16 and not flag14 and type(v12.table) == "table" then
					if flag13 then
						for _, v13 in ipairs(v12.table) do
							if type(v13) == "table" then
								local num = tonumber(v13[1])
								local str = tostring(v13[2] or "")
								num = num and tbl23[num] or nil

								if num then
									local str2 = num.Name:gsub("%d+$", "")
									local name = block.Name
									local gsub_ = name.gsub
									fn12(str2:lower(), str, fn13(num, str), gsub_(name, "%d+$", ""))
								end
							end
						end
					else
						local str = block.Name:gsub("%d+$", "")

						for _, v13 in ipairs(v12.table) do
							if type(v13) == "table" then
								local num = tonumber(v13[1])
								local str2 = tostring(v13[2] or "")

								if num then
									local str3 = str2 == "BindFire" and "lightbulb" or (str2 == "BindLeft" or str2 == "BindRight") and "servo" or (str == "CarSeat" or str == "VehicleSeat") and "motor" or "piston"
									local v14 = tbl29[str3][num]

									if v14 then
										local name = block.Name
										local gsub_ = name.gsub
										fn12(str3, str2, fn13(v14, str2), gsub_(name, "%d+$", ""))
									end
								end
							end
						end
					end
				end

				if next(tbl30) then
					if pcall(function()
						rf_:InvokeServer(tbl30, { block }, {}, false, false)
					end) then
						n27 += 1
						local inputLocalScript = game:GetService("ReplicatedStorage"):FindFirstChild("InputLocalScript")
						local queueBlocksRequest = inputLocalScript and inputLocalScript:FindFirstChild("QueueBlocksRequest")

						if queueBlocksRequest and queueBlocksRequest:IsA("RemoteEvent") then
							pcall(function()
								queueBlocksRequest:FireServer({ { block, true, false, false, character_, true, false, true, false } })
							end)
						end
					end
				end
			end

			if n27 > 0 then
				showNotification({
					Title = "Bindings",
					Content = string.format("Restored %d controller binding set(s).", n27),
					Icon = "check",
					Duration = 4,
				})
			end
		end

		if not flag6 and not flag5 then
			fn11()
		end

		UpdatePhase("Build complete", n4, n4, "Complete")

		if thread2 then
			task.cancel(thread2)
		end

		if ZERO_LAG_V1_ENABLED and cFrame then
			local humanoidRootPart2 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

			if humanoidRootPart2 then
				humanoidRootPart2.CFrame = cFrame
				showNotification({ Title = "0LAGV1", Content = "Teleported back to original position", Duration = 4 })
			end
		end

		if connection then
			connection:Disconnect()
		end

		local v12 = GetPlacedBlockCount()
		local n27 = math.max(0, n4 - n5)
		local n28 = math.max(0, n4 - v12)

		-- SPRB OLCUM: dosya vs canli blok
		pcall(function()
			local tot, aOk, aBad, tOk, tBad, cOk, cBad, noLive = 0, 0, 0, 0, 0, 0, 0, 0
			for _, rec in ipairs(tbl4) do
				local lb = rec.LiveBlock
				local pp = lb and (lb:FindFirstChild("PPart") or lb:FindFirstChildWhichIsA("BasePart", true))
				if not pp then
					noLive = noLive + 1
				else
					tot = tot + 1
					if rec.HasAnchored then
						if pp.Anchored == rec.Anchored then aOk = aOk + 1 else aBad = aBad + 1 end
					end
					if rec.HasTransparency then
						local want = tonumber(rec.Transparency) or 0
						if want > 1 then want = want / 100 end
						if math.abs((pp.Transparency or 0) - want) < 0.05 then tOk = tOk + 1 else tBad = tBad + 1 end
					end
					if rec.HasCanCollide then
						if pp.CanCollide == rec.CanCollide then cOk = cOk + 1 else cBad = cBad + 1 end
					end
				end
			end
			SPRB_LastAudit = string.format("anchor %d/%d  saydam %d/%d  carpisma %d/%d  canliyok %d",
				aOk, aOk + aBad, tOk, tOk + tBad, cOk, cOk + cBad, noLive)
			if SPRB_SetStatus then SPRB_SetStatus("  OLCUM: " .. SPRB_LastAudit) end
			print("[SPRB OLCUM] " .. SPRB_LastAudit)
		end)
		local n29 = math.max(0, tick() - (now or tick()))

		if n27 == 0 and n28 == 0 and v12 >= n4 and not flag5 then
			v4:SetState("Complete", "Build complete!")
			v4:Notify("Build complete!")
			task.wait(1.3)
			FinishBuildSession()

			if v4.Frame and v4.Frame.Parent then
				v4:Destroy()
			end
		else
			ProgressNotify(string.format("Build info: failed %d | missing %d | took %.2fs", n27, n28, n29))
			task.wait(0.4)
			FinishBuildSession()

			if v4.Frame and v4.Frame.Parent then
				v4:Destroy()
			end

			showNotification({
				Title = "Partial Success",
				Content = string.format("%d block(s) failed to place.", n28),
				Icon = "triangle-alert",
				Duration = 6,
			})
		end
	end

	StartProcess = function()
		thread = task.spawn(function()
			local ok2, result_2 = pcall(function()
				CollectParts(arg)
				if flag5 then
					fn()
					return
				end
				HideBuildToolsUI()
				ProcessAllParts()
			end)

			if not ok2 then
				fn()
				warn("LoadBlocksToWorkspace failed: " .. tostring(result_2))

				showNotification({
					Title = "Build Error",
					Content = "The build stopped unexpectedly. You can try loading another build now.",
					Icon = "triangle-alert",
					Duration = 6,
				})
			end
		end)
	end

	StartProcess()
end

LxBase64Decode = function(arg)
	local tbl = {}

	local function fn(arg2)
		if arg2 == "=" then
			return nil
		end
		return ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"):find(arg2, 1, true) and ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"):find(arg2, 1, true) - 1
	end

	for i = 1, #arg, 4 do
		local v2 = fn(arg:sub(i, i))
		local v3 = fn(arg:sub(i + 1, i + 1))
		local v4 = fn(arg:sub(i + 2, i + 2))
		local v5 = fn(arg:sub(i + 3, i + 3))
		if v2 == nil or v3 == nil then
			return nil
		end
		local n = v2 * 262144 + v3 * 4096 + (v4 or 0) * 64 + (v5 or 0)
		tbl[#tbl + 1] = string.char(math.floor(n / 65536) % 256)

		if v4 ~= nil then
			tbl[#tbl + 1] = string.char(math.floor(n / 256) % 256)
		end

		if v5 ~= nil then
			tbl[#tbl + 1] = string.char(n % 256)
		end
	end

	return table.concat(tbl)
end

LxBase64Encode = function(arg)
	local tbl = {}
	local n = 1

	while n <= #arg do
		local n2 = string.byte(arg, n) or 0
		local v2 = string.byte(arg, n + 1)
		local v3 = string.byte(arg, n + 2)
		local n3 = n2 * 65536 + (v2 or 0) * 256 + (v3 or 0)
		tbl[#tbl + 1] = ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"):sub(math.floor(n3 / 262144) % 64 + 1, math.floor(n3 / 262144) % 64 + 1)
		tbl[#tbl + 1] = ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"):sub(math.floor(n3 / 4096) % 64 + 1, math.floor(n3 / 4096) % 64 + 1)
		tbl[#tbl + 1] = v2 and ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"):sub(math.floor(n3 / 64) % 64 + 1, math.floor(n3 / 64) % 64 + 1) or "="
		tbl[#tbl + 1] = v3 and ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"):sub(n3 % 64 + 1, n3 % 64 + 1) or "="
		n += 3
	end

	return table.concat(tbl)
end

LxCompress = function(arg)
	local tbl = {}
	local n = #arg
	local tbl2 = {}
	local n2 = 1

	while n2 <= n do
		local n3 = #tbl + 1
		tbl[n3] = "\0"
		local n4 = 0

		for i = 0, 7 do
			if not (n < n2) then
				local n5 = 0
				local n6 = 0

				if n2 + 2 <= n then
					local v2 = tbl2[arg:sub(n2, n2 + 2)]

					if v2 and n2 - v2 <= 65535 then
						n6 = 3

						while n6 < 65538 and n2 + n6 <= n and arg:sub(v2 + n6, v2 + n6) == arg:sub(n2 + n6, n2 + n6) do
							n6 += 1
						end

						n5 = n2 - v2
					end
				end

				local n7

				if n6 >= 3 then
					n4 += 2 ^ i
					local n8 = n5 - 1
					local n9 = n6 - 3
					tbl[#tbl + 1] = string.char(n8 % 256, math.floor(n8 / 256) % 256, n9 % 256, math.floor(n9 / 256) % 256)
					n7 = n2 + n6
				else
					tbl[#tbl + 1] = string.char(string.byte(arg, n2))
					n7 = n2 + 1
				end

				for i2 = n2, n7 - 1 do
					if i2 + 2 <= n then
						tbl2[arg:sub(i2, i2 + 2)] = i2
					end
				end

				if n7 % 2048 ~= 0 then
					n2 = n7
				else
					task.wait()
					n2 = n7
				end

				continue
			end

			break
		end

		tbl[n3] = string.char(n4)
	end

	local str = "lxb2" .. table.concat(tbl)
	if #arg <= #str then
		return nil, "internal compressed data was not smaller than minified JSON"
	end
	return str
end

LxDecompress = function(arg)
	if arg:sub(1, 4) == "lxc2" or arg:sub(1, 4) == "lxb2" then
		return LxDecompressV2(arg)
	end
	local v2 = LxBase64Decode(arg:sub(4))
	if not v2 then
		return nil
	end
	local tbl = {}
	local n = 1
	local n2 = 0

	while n <= #v2 do
		local v3 = string.byte(v2, n)
		n += 1

		for i = 0, 7 do
			if #v2 < n then
				break
			end

			if math.floor(v3 / 2 ^ i) % 2 == 1 then
				local v4 = string.byte(v2, n)
				local v5 = string.byte(v2, n + 1)
				if not v5 then
					return nil
				end
				n += 2
				local n3 = v5 % 16 + 3
				local n4 = n2 - (v5 - v5 % 16) / 16 * 256 + v4 + 1 + 1
				if n4 < 1 then
					return nil
				end

				for i2 = 0, n3 - 1 do
					local n5 = n4 + i2
					if not tbl[n5] then
						return nil
					end
					n2 += 1
					tbl[n2] = tbl[n5]
				end
			else
				n2 += 1
				tbl[n2] = string.char(string.byte(v2, n))
				n += 1
			end

			if n2 % 4096 == 0 then
				task.wait()
			end
		end
	end

	return table.concat(tbl)
end

LxDecompressV2 = function(arg)
	local str

	if arg:sub(1, 4) == "lxb2" then
		str = arg:sub(5)
	else
		str = LxBase64Decode(arg:sub(5))
	end

	if not str then
		return nil
	end
	local tbl = {}
	local n = 1
	local n2 = 0

	while n <= #str do
		local v2 = string.byte(str, n)
		n += 1

		for i = 0, 7 do
			if n > #str then
				break
			end

			if math.floor(v2 / 2 ^ i) % 2 == 1 then
				local v3 = string.byte(str, n)
				local v4 = string.byte(str, n + 1)
				local v5 = string.byte(str, n + 2)
				local v6 = string.byte(str, n + 3)
				if not v6 then
					return nil
				end
				n += 4
				local n3 = v3 + v4 * 256 + 1
				local n4 = v5 + v6 * 256 + 3
				local n5 = n2 - n3 + 1
				if n5 < 1 then
					return nil
				end

				for i2 = 0, n4 - 1 do
					local n6 = n5 + i2
					if not tbl[n6] then
						return nil
					end
					n2 += 1
					tbl[n2] = tbl[n6]
				end
			else
				n2 += 1
				tbl[n2] = string.char(string.byte(str, n))
				n += 1
			end

			if n2 % 16384 == 0 then
				task.wait()
			end
		end
	end

	return table.concat(tbl)
end

MinifyBuildData = function(arg)
	local tbl = {}
	local tbl2 = {}

	for k in pairs(arg) do
		table.insert(tbl, tostring(k))
	end

	table.sort(tbl)

	for i, v2 in ipairs(tbl) do
		tbl2[v2] = v2 == "PlasticBlock" and "psb" or CompactLetters(i - 1)
	end

	local tbl3 = { _ = "lx", n = {}, b = {} }

	for i, v2 in ipairs(tbl) do
		if i % 100 == 0 then
			task.wait()
		end

		local v3 = tbl2[v2]
		tbl3.n[v3] = v2
		tbl3.b[v3] = CompactCopy(arg[v2], COMPACT_FIELD_CODES)
	end

	return tbl3
end

NumShort = function(arg)
	local n = math.abs(arg)
	if n >= 1000 or n > 0 and n < 0.001 then
		local n2 = math.floor(math.log10(n))
		return string.format("%.12g:%d", arg / 10 ^ n2, n2)
	end
	return string.format("%.12g", arg)
end

PackCFrameData = function(arg)
	local components, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12 = arg:GetComponents()

	if type(string.pack) == "function" then
		local ok2, result_2 = pcall(string.pack, ">dddddddddddd", components, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12)
		if ok2 and result_2 then
			return "cf1" .. LxBase64Encode(result_2)
		end
	end

	return { components, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12 }
end

ParseBuildFile = function(arg)
	if type(arg) ~= "string" then
		return nil
	end
	local match = arg:match("%[Build%]%s*Build%s*=%s*(%b{})") or arg:match("Build%s*=%s*(%b{})")

	if match then
		local ok2, result_2 = pcall(HttpService.JSONDecode, HttpService, match)
		if ok2 and type(result_2) == "table" then
			return DecodeCompactBuildData(result_2.b or result_2.Build or result_2) or result_2.b or result_2.Build or result_2
		end
	end

	local v2 = DecodeCompactBuildData and DecodeCompactBuildData(arg)
	if v2 then
		return v2
	end
	local ok2, result_2 = pcall(HttpService.JSONDecode, HttpService, arg)
	if not ok2 then
		return nil
	end
	return DecodeCompactBuildData and DecodeCompactBuildData(result_2) or result_2
end

ReadBuildDataFromPath = function(arg)
	if type(arg) ~= "string" or arg == "" then
		return nil, "No build file path was provided."
	end
	local candidatePaths = {
		arg,
		"LxBuildStorage/" .. arg,
		"LxBuildStorage/" .. (arg:gsub("^LxBuildStorage/", "")),
	}
	if not arg:match("%.Build$") then
		table.insert(candidatePaths, arg .. ".Build")
		table.insert(candidatePaths, "LxBuildStorage/" .. arg .. ".Build")
	end
	local fileContent = nil
	local lastErr = nil
	for _, path in ipairs(candidatePaths) do
		local ok, res = pcall(readfile, path)
		if ok and type(res) == "string" and #res > 0 then
			fileContent = res
			break
		else
			lastErr = res
		end
	end
	if not fileContent then
		return nil, "Failed to read file: " .. tostring(lastErr or "file not found")
	end
	local ok3, result_3 = pcall(parseBuildContent, fileContent)
	if not ok3 then
		return nil, "Failed to parse build: " .. tostring(result_3)
	end

	if typeof(result_3) ~= "table" then
		return nil, "File format broken or no block data found."
	end
	return result_3
end

ResolveCurrentTeamZone = function()
	local localPlayer = (Players and Players.LocalPlayer) or game:GetService("Players").LocalPlayer
	if not localPlayer then return nil end
	local name = localPlayer.TeamColor and localPlayer.TeamColor.Name
	local zone = name and (Workspace:FindFirstChild(name .. "Zone") or workspace:FindFirstChild(name .. "Zone"))
	if zone then return zone end

	local teamStr = localPlayer.Team and tostring(localPlayer.Team):lower() or ""
	local plots = {
		magenta = Workspace:FindFirstChild("MagentaZone") or workspace:FindFirstChild("MagentaZone"),
		yellow = Workspace:FindFirstChild("New YellerZone") or Workspace:FindFirstChild("YellowZone") or workspace:FindFirstChild("New YellerZone"),
		black = Workspace:FindFirstChild("BlackZone") or workspace:FindFirstChild("BlackZone"),
		white = Workspace:FindFirstChild("WhiteZone") or workspace:FindFirstChild("WhiteZone"),
		green = Workspace:FindFirstChild("CamoZone") or Workspace:FindFirstChild("GreenZone") or workspace:FindFirstChild("CamoZone"),
		blue = Workspace:FindFirstChild("Really blueZone") or Workspace:FindFirstChild("BlueZone") or workspace:FindFirstChild("Really blueZone"),
		red = Workspace:FindFirstChild("Really redZone") or Workspace:FindFirstChild("RedZone") or workspace:FindFirstChild("Really redZone"),
	}
	for teamKey, z in pairs(plots) do
		if teamStr:find(teamKey) and z then
			return z
		end
	end

	for _, zoneName in ipairs({ "WhiteZone", "Really blueZone", "CamoZone", "New YellerZone", "BlackZone", "MagentaZone", "Really redZone" }) do
		local z = Workspace:FindFirstChild(zoneName) or workspace:FindFirstChild(zoneName)
		if z then return z end
	end
	return nil
end

SafeDecodeBuildData = function(arg)
	if type(DecodeCompactBuildData) ~= "function" then
		return arg
	end
	local ok2, result_2 = pcall(DecodeCompactBuildData, arg)
	if ok2 and typeof(result_2) == "table" then
		return result_2
	end
	return arg
end

SafeNumber = function(arg)
	if typeof(arg) ~= "number" then
		return nil
	end

	if arg ~= arg then
		return nil
	end

	if arg == math.huge or arg == -math.huge then
		return nil
	end
	return arg
end

UpdateTeamOwner = function()
	local name = LocalPlayer.Team and LocalPlayer.Team.TeamColor.Name or "No Team"
	local settings = LocalPlayer:FindFirstChild("Settings")
	local flag = false

	if settings then
		flag = settings:FindFirstChild("ShareBlocks")
		flag = flag and flag.Value or false
	end

	local name2 = LocalPlayer.Name
	local v2

	if flag then
		local ok2, result_2 = pcall(function()
			return LocalPlayer.PlayerGui:WaitForChild("PlayerListGui"):WaitForChild("Frame"):WaitForChild("ScrollingFrame")
		end)

		if ok2 and result_2 then
			for _, child in ipairs(result_2:GetChildren()) do
				local playerName = child:FindFirstChild("PlayerName")
				local playerRank = child:FindFirstChild("PlayerRank")

				if playerName and playerRank then
					local v3 = Players:FindFirstChild(playerName.Text)

					if v3 and playerRank.Image == "rbxassetid://1912631373" then
						if (v3.Team and v3.Team.TeamColor.Name or "No Team") == name then
							name2 = v3.Name
							break
						end
					end
				end
			end

			v2 = name2
		else
			v2 = name2
		end
	else
		v2 = name2
	end

	return v2
end

VecShort = function(arg)
	return NumShort(arg.X) .. "," .. NumShort(arg.Y) .. "," .. NumShort(arg.Z)
end

XorDecode = function(arg)
	if type(arg) ~= "string" or type(bit32) ~= "table" then
		return nil
	end

	if arg:sub(1, 3) == "lx2" then
		local v2 = table.create(#arg - 2)

		for i = 4, #arg do
			v2[i - 3] = string.char(bit32.bxor(string.byte(arg, i), 173))
		end

		return table.concat(v2)
	end

	if arg:sub(1, 3) ~= "lx3" or (#arg - 3) % 2 ~= 0 then
		return nil
	end
	local v2 = table.create(math.floor((#arg - 3) / 2))
	local n = 0

	for i = 4, #arg, 2 do
		local pos = ("0123456789abcdef"):find(arg:sub(i, i), 1, true)
		local pos2 = ("0123456789abcdef"):find(arg:sub(i + 1, i + 1), 1, true)
		if not pos or not pos2 then
			return nil
		end
		n += 1
		v2[n] = string.char(bit32.bxor((pos - 1) * 16 + pos2 - 1, 173))
	end

	return table.concat(v2)
end

ZstdBase64Decode = function(arg)
	local v2 = GetZstdCryptApi()
	local tbl = {}

	if v2 and type(v2.base64decode) == "function" then
		table.insert(tbl, v2.base64decode)
	end

	if v2 and type(v2.base64_decode) == "function" then
		table.insert(tbl, v2.base64_decode)
	end

	if v2 and type(v2.base64) == "table" and type(v2.base64.decode) == "function" then
		table.insert(tbl, v2.base64.decode)
	end

	for _, v3 in ipairs(tbl) do
		if type(v3) ~= "function" then
			continue
		end
		local ok2, result_2 = pcall(v3, arg)
		if ok2 and type(result_2) == "string" then
			return result_2
		end
	end

	return nil
end

ZstdBase64Encode = function(arg)
	local v2 = GetZstdCryptApi()
	local tbl = {}

	if v2 and type(v2.base64encode) == "function" then
		table.insert(tbl, v2.base64encode)
	end

	if v2 and type(v2.base64_encode) == "function" then
		table.insert(tbl, v2.base64_encode)
	end

	if v2 and type(v2.base64) == "table" and type(v2.base64.encode) == "function" then
		table.insert(tbl, v2.base64.encode)
	end

	for _, v3 in ipairs(tbl) do
		if type(v3) ~= "function" then
			continue
		end
		local ok2, result_2 = pcall(v3, arg)
		if ok2 and type(result_2) == "string" then
			return result_2
		end
	end

	return nil
end

ZstdCompress = function(arg)
	local v2 = GetZstdCryptApi()
	if not v2 then
		return nil, "native Zstd API is not available"
	end
	local tbl = {}

	if type(v2.compress) == "function" then
		table.insert(tbl, v2.compress)
	end

	if type(v2.compressZstd) == "function" then
		table.insert(tbl, v2.compressZstd)
	end

	if type(v2.zstd_compress) == "function" then
		table.insert(tbl, v2.zstd_compress)
	end

	local tbl2 = { "zstd", "ZSTD", "Zstandard" }

	for _, v3 in ipairs(tbl) do
		if type(v3) ~= "function" then
			continue
		end

		for _, v4 in ipairs(tbl2) do
			local ok2, result_2 = pcall(v3, arg, v4)

			if ok2 and type(result_2) == "string" then
				local v5 = ZstdBase64Encode(result_2)
				if v5 then
					return "lxz" .. v5
				end
			end
		end

		local ok2, result_2 = pcall(v3, arg)

		if ok2 and type(result_2) == "string" then
			local v4 = ZstdBase64Encode(result_2)
			if v4 then
				return "lxz" .. v4
			end
		end
	end

	if #tbl == 0 then
		return nil, "no compatible Zstd compressor function was found"
	end
	return nil, "Zstd compression or Base64 encoding failed"
end

ZstdDecompress = function(arg)
	local v2 = GetZstdCryptApi()
	if not v2 then
		return nil
	end
	local v3 = ZstdBase64Decode(arg:sub(4))
	if not v3 then
		return nil
	end
	local tbl = {}

	if type(v2.decompress) == "function" then
		table.insert(tbl, v2.decompress)
	end

	if type(v2.decompressZstd) == "function" then
		table.insert(tbl, v2.decompressZstd)
	end

	if type(v2.zstd_decompress) == "function" then
		table.insert(tbl, v2.zstd_decompress)
	end

	local tbl2 = { "zstd", "ZSTD", "Zstandard" }

	for _, v4 in ipairs(tbl) do
		if type(v4) == "function" then
			for _, v5 in ipairs(tbl2) do
				local ok2, result_2 = pcall(v4, v3, v5)
				if ok2 and type(result_2) == "string" then
					return result_2
				end
			end

			local ok2, result_2 = pcall(v4, v3)
			if ok2 and type(result_2) == "string" then
				return result_2
			end
		end
	end

	return nil
end

animateGuiIn = function(parent, arg)
	if not parent then
		return
	end
	local entranceScale = parent:FindFirstChild("EntranceScale") or Instance.new("UIScale")
	entranceScale.Name = "EntranceScale"
	entranceScale.Scale = 0.94
	entranceScale.Parent = parent
	tween(entranceScale, arg or 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
end

fadeGuiOut = function(arg, arg2, arg3)
	if not arg or not arg.Parent then
		return
	end
	local tweenInfo = TweenInfo.new(arg2 or 0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local n = 0

	local function fn(arg4, arg5, arg6)
		n += 1
		local tween_ = TweenService:Create(arg4, tweenInfo, { [arg5] = arg6 })

		tween_.Completed:Connect(function()
			n -= 1

			if n <= 0 and arg3 then
				arg3()
			end
		end)

		tween_:Play()
	end

	for _, descendant in ipairs(arg:GetDescendants()) do
		if descendant:IsA("Frame") or descendant:IsA("ScrollingFrame") or descendant:IsA("ViewportFrame") then
			fn(descendant, "BackgroundTransparency", 1)
		elseif descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
			fn(descendant, "TextTransparency", 1)
		elseif descendant:IsA("ImageLabel") or descendant:IsA("ImageButton") then
			fn(descendant, "ImageTransparency", 1)
		elseif descendant:IsA("UIStroke") then
			fn(descendant, "Transparency", 1)
		end
	end

	if n == 0 and arg3 then
		arg3()
	end
end

fn12 = function()
	return saveBuilderSelection and fn10(saveBuilderSelection.key)
end

fn13 = function(arg, arg2, arg3, arg4)
	if savingInProgress then
		showNotification({
			Title = "Save in progress",
			Content = "Please wait for the current build to finish saving.",
			Icon = "info",
			Duration = 3,
		})

		return false
	end

	if not arg2 then
		showNotification({
			Title = "Missing",
			Content = "Select a player or team first.",
			Icon = "alert-circle",
			Duration = 4,
		})

		return false
	end

	local members = arg2.kind == "team" and arg2.members or { arg2.player }
	local v9 = members[1]

	if not v9 or #members == 0 then
		showNotification({
			Title = "Offline",
			Content = "The selected player/team is no longer available.",
			Icon = "user-x",
			Duration = 4,
		})

		return false
	end

	local str = tostring(arg or ""):gsub("[\\/:*?\"<>|]", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%.[Bb][Uu][Ii][Ll][Dd]$", "")

	if str == "" then
		showNotification({
			Title = "Missing",
			Content = "Enter a valid file name first.",
			Icon = "alert-circle",
			Duration = 4,
		})

		return false
	end

	local str2 = tostring(selectedFolder or ""):gsub("\\", "/")

	if str2 == "All" then
		str2 = "LxBuildStorage"
	end

	while #str2 > 1 and str2:sub(-1) == "/" do
		str2 = str2:sub(1, -2)
	end

	local tbl = {}

	for _, member in ipairs(members) do
		for _, v10 in ipairs(fn5(member)) do
			table.insert(tbl, v10)
		end
	end

	if #tbl == 0 then
		showNotification({
			Title = "Empty",
			Content = "No blocks found for " .. arg2.title,
			Icon = "triangle-alert",
			Duration = 4,
		})

		return false
	end

	savingInProgress = true
	fn16(0, #tbl, "Starting save")

	task.spawn(function()
		local ok3, result_3, result_4, result_5 = xpcall(function()
			local v10 = Encode(tbl, v9, arg3 == true, function(arg5, arg6, arg7)
				fn16(arg5, arg6, arg7)
			end)

			fn16(#tbl, #tbl, "Writing file")

			if str2 ~= "" and str2 ~= "." then
				local flag3 = false

				if type(isfolder) == "function" then
					local result_3
					flag3, result_3 = pcall(isfolder, str2)
					flag3 = flag3 and result_3 == true
				end

				if not flag3 and type(makefolder) == "function" then
					pcall(makefolder, str2)
				end
			end

			local str3 = str2 ~= "" and str2 ~= "." and str2 or ""

			if str3 ~= "" and str3:sub(-1) ~= "/" then
				str3 ..= "/"
			end

			local str4 = str3 .. str .. ".Build"
			local ok3, result_3 = pcall(writefile, str4, v10)

			if not ok3 then
				error(result_3)
			end

			rememberFileTimestamp(str4)
			fn16(#tbl, #tbl, "Save complete")
			return true, str4, #v10
		end, debug.traceback)

		savingInProgress = false

		if not ok3 then
			showNotification({
				Title = "Error",
				Content = "Failed to save build: " .. tostring(result_3),
				Icon = "triangle-alert",
				Duration = 5,
			})
		elseif result_3 then
			showNotification({
				Title = "Success",
				Content = arg2.title .. "'s Build (" .. (result_5 >= 1048576 and string.format("%.2f MB", result_5 / 1048576) or string.format("%.2f KB", result_5 / 1024)) .. ") saved to " .. result_4,
				Icon = "check",
				Duration = 5,
			})
		end

		if arg4 then
			arg4(ok3 and result_3 == true, result_4, result_5)
		end
	end)

	return true
end

loadFileTimeManifest = function()
	if fileTimeManifest then
		return fileTimeManifest
	end
	fileTimeManifest = {}

	if isfile and isfile(FILE_TIME_MANIFEST) then
		local ok3, result_3 = pcall(readfile, FILE_TIME_MANIFEST)

		if ok3 and result_3 and result_3 ~= "" then
			local ok4, result_4 = pcall(HttpService.JSONDecode, HttpService, result_3)

			if ok4 and type(result_4) == "table" then
				fileTimeManifest = result_4
			end
		end
	end

	return fileTimeManifest
end

new = function(arg, arg2, parent)
	local instance = Instance.new(arg)
	local v = pairs
	local tbl = arg2 or {}

	for k, v2 in v(tbl) do
		instance[k] = v2
	end

	instance.Parent = parent
	return instance
end

parseBuildContent = function(arg)
	if type(arg) ~= "string" or arg == "" then
		return nil
	end
	local v2 = DecodeLuauproBuildData(arg)
	if v2 then
		return v2
	end
	local result_2 = nil

	if type(ParseBuildFile) == "function" then
		local ok2
		ok2, result_2 = pcall(ParseBuildFile, arg)
		ok2 = ok2 and result_2
		local v3 = nil

		if not ok2 then
			result_2 = v3
		end
	end

	if not result_2 and type(loadstring) == "function" then
		local ok2, result_3 = pcall(function()
			local chunk = loadstring("return " .. arg)
			return chunk and chunk()
		end)

		if ok2 and result_3 then
			result_2 = result_3
		end
	end

	if not result_2 and type(loadstring) == "function" then
		local ok2, result_3 = pcall(function()
			local chunk = loadstring(arg)
			return chunk and chunk()
		end)

		if ok2 and result_3 then
			result_2 = result_3
		end
	end

	if not result_2 then
		local b = nil
		local flag = false

		if string.find(arg, "BBH_ENCODED:VA:", 1, true) then
			local v3 = string.match(arg, "BBH_ENCODED:VA:(.*)")
			b = nil

			if v3 then
				local ok2, result_3 = pcall(HttpService.JSONDecode, HttpService, v3:match("^%s*(.-)%s*$") or v3)
				b = nil

				if ok2 then
					b = typeof(result_3) == "table" and result_3.b and result_3.b or result_3
					flag = true
				end
			end
		end

		if not flag then
			local ok2, result_3 = pcall(HttpService.JSONDecode, HttpService, arg)

			if ok2 then
				flag = true
				b = result_3
			end
		end

		if not flag and arg:find("/") and arg:find(":") then
			result_2 = {}

			for match in arg:gmatch("[^/]+") do
				local tbl = {}

				for match2 in match:gmatch("[^:]+") do
					table.insert(tbl, match2:match("^%s*(.-)%s*$"))
				end

				if #tbl >= 5 then
					local v3 = tbl[1]
					local v4 = tbl[2]
					local v5 = tbl[3]
					local v6 = tbl[4]
					local v7 = tbl[5]

					if not result_2[v7] then
						result_2[v7] = {}
					end

					table.insert(result_2[v7], { p = v3, r = v4, sz = v6, cl = v5, tr = 0, cc = true, ss = true, a = true })
				end
			end
		elseif flag then
			result_2 = b
		end
	end

	if not result_2 or typeof(result_2) ~= "table" then
		return nil
	end
	return unwrapBuildData(DecodeCompactBuildData and DecodeCompactBuildData(result_2) or result_2)
end

rememberFileTimestamp = function(arg)
	local v2 = loadFileTimeManifest()
	v2[arg] = os.time()
	pcall(writefile, FILE_TIME_MANIFEST, HttpService:JSONEncode(v2))
end

stringToRotationCFrame = function(arg)
	if typeof(arg) == "CFrame" then
		return arg
	end
	local x, y, z

	if type(arg) == "table" then
		x = arg[1] or arg.x or arg.X
		y = arg[2] or arg.y or arg.Y
		z = arg[3] or arg.z or arg.Z
	else
		z = nil
		y = nil
		x = nil

		if type(arg) == "string" then
			x, y, z = arg:match("([%d+%-%.eE]+),%s*([%d+%-%.eE]+),%s*([%d+%-%.eE]+)")
		end
	end

	return CFrame.Angles(math.rad(tonumber(x) or 0), math.rad(tonumber(y) or 0), math.rad(tonumber(z) or 0))
end

tween = function(arg, arg2, arg3, arg4, arg5)
	if not arg then
		return
	end
	TweenService:Create(arg, TweenInfo.new(arg2, arg4 or Enum.EasingStyle.Quart, arg5 or Enum.EasingDirection.Out), arg3):Play()
end

unwrapBuildData = function(arg)
	if typeof(arg) ~= "table" then
		return nil
	end
	local tbl = { "b", "Data", "Blocks", "Build", "BuildData", "Objects" }
	local flag = true

	while flag do
		flag = false

		for _, v2 in ipairs(tbl) do
			if typeof(arg[v2]) == "table" then
				arg = arg[v2]
				flag = true
				break
			end
		end
	end

	if #arg == 2 and typeof(arg[1]) == "table" and typeof(arg[2]) == "table" and #arg[1] > 0 and typeof(arg[1][1]) == "string" then
		arg = arg[2]
	end

	return arg
end

local function copyBuild()
    if not selectedPlayer then return nil end
    local playerBlocks = BlocksFolder:FindFirstChild(selectedPlayer.Name)
    if not playerBlocks then return nil end
    local playerZone = getPlayerZone(selectedPlayer)
    if not playerZone then return nil end
    local buildData = {}
    local idCounter = 1
    local idToBlock = {}
    for _, block in pairs(playerBlocks:GetChildren()) do
        if block:FindFirstChild("PPart") then
            local ppart = block.PPart
            local relCF = playerZone.CFrame:ToObjectSpace(ppart.CFrame)
            local isBlock = block.Name:sub(-5) == "Block"
            local realTransp = ppart.Transparency
            if not isBlock then
                for _, desc in pairs(block:GetChildren()) do
                    if (desc:IsA("BasePart") or desc:IsA("UnionOperation")) and desc ~= ppart and desc.Transparency < 1 then
                        realTransp = desc.Transparency
                        break
                    end
                end
            end
            buildData[block.Name] = buildData[block.Name] or {}
            local entry = {
                CFrame = cfStr(relCF),
                Size = v3Str(ppart.Size),
                Col = colStr(ppart.Color),
                Transparency = realTransp,
                Anchored = ppart.Anchored,
                CanCollide = ppart.CanCollide,
                ShowShadow = ppart.CastShadow ~= false,
                ID = idCounter,
            }
            idCounter = idCounter + 1
            local boolVals = {}
            local numVals = {}
            for _, child in pairs(block:GetChildren()) do
                if child:IsA("BoolValue") then
                    boolVals[child.Name] = child.Value
                elseif (child:IsA("NumberValue") or child:IsA("IntValue")) and not child.Name:find("^Bind") then
                    numVals[child.Name] = child.Value
                end
            end
            for _, child in pairs(ppart:GetChildren()) do
                if child:IsA("BoolValue") then
                    boolVals[child.Name] = child.Value
                elseif (child:IsA("NumberValue") or child:IsA("IntValue")) and not child.Name:find("^Bind") then
                    numVals[child.Name] = child.Value
                end
            end
            if block.Name:find("Piston") then
                local fwd = block:GetAttribute("Forward")
                numVals.LastDirection = (fwd == true) and 1 or 0
            end
            if next(boolVals) then entry.BoolValues = boolVals end
            if next(numVals) then entry.NumberValues = numVals end
            table.insert(buildData[block.Name], entry)
            idToBlock[idCounter - 1] = block
        end
    end
    do
        local BKEYS = {"BindFire","BindActivate","BindUp","BindLeft","BindDown","BindRight"}
        local CONTROLLER_NAMES = {
            SwitchBig = true, Button = true, CarSeat = true, Switch = true,
            SensorBlock = true, RemoteController = true, PilotSeat = true,
            Lever = true, Gate = true, Delay = true,
        }
        local tBinds = {}
        for _, blk in pairs(playerBlocks:GetChildren()) do
            if blk:FindFirstChild("PPart") then
                for _, bk in ipairs(BKEYS) do
                    local bv = blk:FindFirstChild(bk)
                    if bv then
                        local keyCode = nil
                        local kc = bv:FindFirstChild("DefaultInputKeyCode")
                        if kc and (kc:IsA("IntValue") or kc:IsA("NumberValue")) then
                            keyCode = kc.Value
                        end
                        local tid = nil
                        if bv:IsA("ObjectValue") and bv.Value then
                            for id2, b2 in pairs(idToBlock) do
                                if b2 == bv.Value then tid = id2 break end
                            end
                        elseif bv:IsA("IntValue") or bv:IsA("NumberValue") then
                            for id2, b2 in pairs(idToBlock) do
                                if b2 == blk then tid = id2 break end
                            end
                        end
                        if tid then
                            tBinds[tid] = tBinds[tid] or {}
                            table.insert(tBinds[tid], {bk, keyCode or bv.Value or -1})
                        end
                    end
                end
            end
        end
        for _, blk in pairs(playerBlocks:GetChildren()) do
            if not blk:FindFirstChild("PPart") then continue end
            if not CONTROLLER_NAMES[blk.Name] then continue end
            local bid = nil
            for id2, b2 in pairs(idToBlock) do if b2 == blk then bid = id2 break end end
            if not bid then continue end
            local bEntry = nil
            for _, ent in ipairs(buildData[blk.Name] or {}) do
                if ent.ID == bid then bEntry = ent break end
            end
            if not bEntry then continue end
            local bSet = {}
            for _, ch in pairs(blk:GetChildren()) do
                if ch:IsA("ObjectValue") and ch.Value then
                    for id2, b2 in pairs(idToBlock) do if b2 == ch.Value then bSet[id2] = true break end end
                end
            end
            local pp2 = blk:FindFirstChild("PPart")
            if pp2 then
                for _, ch in pairs(pp2:GetChildren()) do
                    if ch:IsA("ObjectValue") and ch.Value then
                        for id2, b2 in pairs(idToBlock) do if b2 == ch.Value then bSet[id2] = true break end end
                    end
                end
            end
            local bt = {}
            for tid, bds in pairs(tBinds) do
                if bSet[tid] then
                    for _, bd in ipairs(bds) do table.insert(bt, {tid, bd[1], bd[2]}) end
                end
            end
            local hasT = false
            for _ in pairs(tBinds) do hasT = true break end
            if #bt == 0 and hasT then
                local asgn = {}
                for bn2, _ in pairs(buildData) do
                    for _, e2 in ipairs(buildData[bn2]) do
                        if e2.BindTable then
                            for _, r in ipairs(e2.BindTable) do if r[1] then asgn[r[1]] = true end end
                        end
                    end
                end
                for tid, bds in pairs(tBinds) do
                    if not asgn[tid] then
                        for _, bd in ipairs(bds) do table.insert(bt, {tid, bd[1], bd[2]}) end
                    end
                end
            end
            if #bt > 0 then bEntry.BindTable = bt end
        end
    end
    return buildData
end

local function getBlock(expected, list, used)
    local best, bestDist = nil, math.huge
    local tpos = expected.skyWorldCF.Position
    for _, b in ipairs(list) do
        if b and b.Parent and b:FindFirstChild("PPart") and b.Name == expected.Name and not used[b] then
            local d = (b.PPart.Position - tpos).Magnitude
            if d < bestDist then bestDist = d ; best = b end
        end
    end
    if best then used[best] = true end
    return best
end

local function calcSlots(sz)
    if not sz then return 1 end
    local vol = sz.X * sz.Y * sz.Z
    return math.max(1, math.ceil(vol / 8))
end

local function isRegularBlock(blockName)
    return blockName:sub(-5) == "Block"
end

local function buildDataToFlat(buildData, myZone)
    local SPRB_ft = os.clock()
    local function SPRB_fy()
        -- SPRB 48: ~8 ms is, sonra bir kare (cagiran yer bekleyebiliyorsa)
        if os.clock() - SPRB_ft > 0.008 then
            if coroutine.isyieldable() then task.wait() end
            SPRB_ft = os.clock()
        end
    end
    local regularFlat = {}
    local funcFlat = {}
    local sc = Settings.buildScale
    local off = Vector3.new(Settings.buildOffsetX, Settings.buildOffsetY, Settings.buildOffsetZ)
    local BASE_SKY = Settings.skyHeight or 500

    for blockName, blocks in pairs(buildData) do

        if Settings.excludedBlocks[blockName] then continue end

        local effectiveName = blockName
        if Settings.blockReplacements and Settings.blockReplacements[blockName] then
            effectiveName = Settings.blockReplacements[blockName]
        end
        local regular = isRegularBlock(effectiveName)
        for _, bi in pairs(blocks) do
            SPRB_fy()
            local relCF = getBlockCF(bi)
            local pos = (relCF.Position * sc) + off
            local scaledCF = CFrame.new(pos) * (relCF - relCF.Position)
            local worldCF = myZone.CFrame:ToWorldSpace(scaledCF)
            local hasSz = bi.Size ~= nil and bi.Size ~= ""
            local sz = hasSz and (strV3(bi.Size) * sc) or nil
            local hasCo = bi.Col ~= nil and bi.Col ~= ""
            local col = hasCo and strCol(bi.Col) or nil
            local mergedBoolValues, mergedNumberValues = mergePropertyMaps(bi.BoolValues, bi.NumberValues, bi.ASUExtra)
            local entry = {
                Name = effectiveName,
                ID = bi.ID,
                worldCF = worldCF,
                skyWorldCF = nil,
                Relative = myZone,
                Size = sz,
                Col = col,
                hasSz = hasSz,
                hasCo = hasCo,
                isRegular = regular,
                slotCount = regular and calcSlots(sz) or 1,
                Transparency = bi.Transparency,
                Anchored = bi.Anchored,
                CanCollide = bi.CanCollide,
                ShowShadow = bi.ShowShadow,
                BoolValues = mergedBoolValues,
                NumberValues = mergedNumberValues,
                BindTable = bi.BindTable,
                ASUExtra = bi.ASUExtra,
                IsTwoPart = (bi.SecondaryPartPosition ~= nil
                    or (bi.ASUExtra and bi.ASUExtra.SecondaryPartPosition ~= nil)
                    or (bi.SecCFrame ~= nil)
                    or (bi.ASUExtra and bi.ASUExtra.SecCFrame ~= nil)),
                SecondaryWorldCF = nil,
            }
            if entry.IsTwoPart then

                local rawSecCF = bi.SecCFrame or (bi.ASUExtra and bi.ASUExtra.SecCFrame)
                if rawSecCF and type(rawSecCF) == "table" and #rawSecCF >= 12 then

                    local secRelCF = CFrame.new(table.unpack(rawSecCF))
                    local secPos = secRelCF.Position
                    local scaledSecPos = Vector3.new(secPos.X * sc, secPos.Y * sc, secPos.Z * sc) + off
                    local secRotCF = secRelCF - secRelCF.Position
                    local secWorldCF = CFrame.new(scaledSecPos) * secRotCF
                    entry.SecondaryWorldCF = myZone.CFrame:ToWorldSpace(secWorldCF)
                else

                    local rawSecPos = bi.SecondaryPartPosition or (bi.ASUExtra and bi.ASUExtra.SecondaryPartPosition)
                    local secPos = parseNums(rawSecPos)
                    local secPosV = #secPos >= 3 and Vector3.new(secPos[1]*sc, secPos[2]*sc, secPos[3]*sc) + off or Vector3.zero
                    local ppRotCF = relCF - relCF.Position
                    local secCF = CFrame.new(secPosV) * ppRotCF
                    entry.SecondaryWorldCF = myZone.CFrame:ToWorldSpace(secCF)
                end
                entry.SpringProps = {}

                local extra = bi.ASUExtra or {}
                local numV = bi.NumberValues or {}
                local function getProp(k)
                    if bi[k] ~= nil then return bi[k] end
                    if numV[k] ~= nil then return numV[k] end
                    if extra[k] ~= nil then return extra[k] end
                    return nil
                end
                local stiff = getProp("Stiffness")
                if stiff then entry.SpringProps.Stiffness = tostring(stiff) end
                local damp = getProp("Damping")
                if damp then entry.SpringProps.Damping = tostring(damp) end
                local tl = getProp("TargetLength")
                if tl then entry.SpringProps.TargetLength = tostring(tl) end
                local mxl = getProp("MaxLength")
                if mxl then entry.SpringProps.MaxLength = tostring(mxl) end
                local mnl = getProp("MinLength")
                if mnl then entry.SpringProps.MinLength = tostring(mnl) end
                local ln = getProp("Length")
                if ln then entry.SpringProps.Length = tostring(ln) end
                local al = getProp("AngleLimit")
                if al then entry.SpringProps.AngleLimit = tostring(al) end
                local mr = getProp("MatchRotation")
                if mr ~= nil then entry.SpringProps.MatchRotation = mr end
                local sc2 = getProp("ShowConstraint")
                if sc2 ~= nil then entry.SpringProps.ShowConstraint = sc2 end
            end
            if regular then
                regularFlat[#regularFlat+1] = entry
            else
                entry.skyWorldCF = worldCF
                funcFlat[#funcFlat+1] = entry
            end
        end
    end

    local AREA = 25
    local HALF = AREA / 2
    local SPACING = 3
    local COLS = math.floor(AREA / SPACING)
    local PER_LAYER = COLS * COLS
    local cx = myZone.Position.X
    local cz = myZone.Position.Z
    local startY = SPRB_UNDER and (myZone.Position.Y - 150000) or (myZone.Position.Y + 20)   -- SPRB 50: yer alti secenegi
    local SPRB_xz = SPRB_UNDER_MODE == "rand"   -- SPRB 52: arsanin ortasindan +-50 stud, Y -150000..-200000 rastgele
    local SPRB_occ = {}
    for i, v in ipairs(regularFlat) do
        local idx = i - 1
        local layer = math.floor(idx / PER_LAYER)
        local inLayer = idx % PER_LAYER
        local col = inLayer % COLS
        local row = math.floor(inLayer / COLS)
        local x = cx - HALF + col * SPACING + math.random(0, 1)
        local z = cz - HALF + row * SPACING + math.random(0, 1)
        local y = startY + layer * SPACING
        v.skyWorldCF = CFrame.new(x, y, z) * (v.worldCF - v.worldCF.Position)
        if SPRB_xz then
            local wp = v.worldCF.Position
            local rx, ry, rz, k
            repeat
                rx, ry, rz = math.random(-50, 50), math.random(0, 50000), math.random(-50, 50)
                k = rx .. "|" .. ry .. "|" .. rz
            until not SPRB_occ[k]   -- tam sayi noktalar: iki blok 1 stud'dan yakin dusmez
            SPRB_occ[k] = true
            v.skyWorldCF = CFrame.new(cx + rx, myZone.Position.Y - 150000 - ry, cz + rz) * (v.worldCF - wp)
        end
    end

    local flat = {}
    for _, v in ipairs(regularFlat) do flat[#flat+1] = v end
    for _, v in ipairs(funcFlat) do flat[#flat+1] = v end
    pcall(SPRB_ZoneApply, flat, myZone)
    return flat
end

local function saveToSlot(slot)
    local Event = workspace:FindFirstChild("SaveBoatData")
    if not Event then setStatus("SaveBoatData not found!") ; return false end
    local ok = pcall(function()
        Event:InvokeServer(slot)
    end)
    task.wait(2)
    return ok
end

local function loadFromSlot(slot)
    local Event = workspace:FindFirstChild("LoadBoatData")
    if not Event then setStatus("LoadBoatData not found!") ; return false end
    pcall(function()
        Event:FireServer(slot, 0)
    end)
    task.wait(3)
    return true
end

local function tryInfMerge(slot1, slot2, expectedMinCount, statusCb)
    local folder = BlocksFolder:FindFirstChild(LocalPlayer.Name)
    local beforeCount = folder and #folder:GetChildren() or 0
    local function waitForMergeLoad(minCount, timeoutSec)
        local deadline = tick() + (timeoutSec or 8)
        local lastCount = beforeCount
        local stableFor = 0
        while tick() < deadline and not stopBuild do
            task.wait(0.15)
            local nowCount = folder and #folder:GetChildren() or 0
            if nowCount ~= lastCount then
                lastCount = nowCount
                stableFor = 0
            else
                stableFor = stableFor + 0.15
            end
            if nowCount >= minCount and stableFor >= 0.45 then
                return nowCount
            end
        end
        return folder and #folder:GetChildren() or 0
    end
    for attempt = 1, 5 do
        if stopBuild then return false, "stopped" end
        if statusCb then
            statusCb("INF merge try " .. attempt .. "/5")
        end
        pcall(function() workspace.LoadBoatData:FireServer(slot1, 0) end)
        local slot1Count = waitForMergeLoad(math.max(1, math.floor((expectedMinCount or beforeCount) * 0.35)), 5 + attempt)
        if statusCb then
            statusCb("INF base loaded " .. slot1Count)
        end
        task.wait(0.35 + attempt * 0.1)
        pcall(function() workspace.LoadBoatData:FireServer(slot2, 0) end)
        local loadedCount = waitForMergeLoad(math.max(beforeCount + 1, math.floor((expectedMinCount or 0) * 0.75)), 8 + attempt)
        if statusCb then
            statusCb("INF loaded " .. loadedCount .. " blocks, saving merge")
        end
        pcall(function()
            workspace.SaveBoatData:InvokeServer(slot1)
        end)
        task.wait(1)
        local nowCount = folder and #folder:GetChildren() or 0
        if nowCount >= math.max(beforeCount + 1, math.floor((expectedMinCount or 0) * 0.7)) then
            return true, attempt
        end
    end
    return false, "high ping or merge failed"
end

local BLOCKED_PROPS = {Health=true, LastGlobalTick=true, Anchored=true}

local function applyNumberValues(b, numVals, propRF)
    if not numVals or not b or type(numVals) ~= "table" then return end
    for propName, propVal in pairs(numVals) do
        if BLOCKED_PROPS[propName] then continue end
        local remotePropName = propName
        if b.Name == "Piston" and propName == "ExtendLength" then
            remotePropName = "Piston length"
        elseif b.Name == "Piston" and propName == "Speed" then
            remotePropName = "Piston speed"
        elseif b.Name == "Piston" and propName == "LastDirection" then
            remotePropName = "Piston direction"
        elseif b.Name == "Servo" and propName == "Angle" then
            remotePropName = "Servo angle"
        elseif b.Name == "Servo" and propName == "Speed" then
            remotePropName = "Servo speed"
        elseif b.Name == "JetTurbine" and propName == "Speed" then
            remotePropName = "Jet speed"
        elseif b.Name == "JetTurbine" and (propName == "Force" or propName == "JetForce" or propName == "MaxForce") then
            remotePropName = "Jet force"
        elseif b.Name == "Motor" and propName == "MaxSpeed" then
            remotePropName = "Max speed"
        elseif b.Name == "Motor" and propName == "WheelTorque" then
            remotePropName = "Wheel torque"
        elseif b.Name == "Motor" and propName == "ReverseSpin" then
            remotePropName = "Reverse spin"
        end
        local numericVal = tonumber(propVal)
        if numericVal == nil and type(propVal) == "boolean" then
            numericVal = propVal and 1 or 0
        end
        if numericVal == nil then numericVal = 0 end
        pcall(function()
            for _, target in ipairs({b, b.PPart}) do
                if target then
                    local pv = target:FindFirstChild(propName) or target:FindFirstChild(propName, true)
                    if not pv and remotePropName ~= propName then
                        pv = target:FindFirstChild(remotePropName) or target:FindFirstChild(remotePropName, true)
                    end
                    if pv then
                        if pv:IsA("NumberValue") or pv:IsA("IntValue") then
                            pv.Value = numericVal
                        elseif pv:IsA("BoolValue") then
                            pv.Value = numericVal ~= 0
                        end
                    end
                end
            end
        end)
        if propRF then
            SPRB_PropPend = (SPRB_PropPend or 0) + 1
            SPRB_PropN = (SPRB_PropN or 0) + 1
            task.spawn(function()
                pcall(function() propRF:InvokeServer(remotePropName, {b}, tostring(numericVal)) end)
                SPRB_PropPend = math.max(0, (SPRB_PropPend or 1) - 1)
            end)
        end
    end
end

local PROP_TIMEOUT = 0.5
local function invokeWithTimeout(rf, args, timeout)
    if not rf then return false end
    local done = false
    local ok = false
    task.spawn(function()
        ok = pcall(function() rf:InvokeServer(unpack(args)) end)
        done = true
    end)
    local t0 = tick()
    while not done and tick() - t0 < (timeout or PROP_TIMEOUT) do
        task.wait(0.05)
        if stopBuild or SPRB_StopRequested then return false end
    end
    if not done then
        SPRB_LogStats.timeouts = SPRB_LogStats.timeouts + 1
        SPRB_Log("CEVAPSIZ (" .. tostring(timeout or PROP_TIMEOUT) .. " sn) " .. SPRB_ArgDesc(rf, args[1], args[2]))
    end
    return ok
end

-- SPRB: hata kaydi. Sadece senin bilgisayarina (executor workspace) yazar, ag kullanmaz.
SPRB_LogBuf = {}
SPRB_LogStats = {timeouts = 0, errors = 0}
SPRB_LogT0 = tick()
SPRB_INV_TIMEOUT = 4
SPRB_OPT = SPRB_OPT or {grid = true, yield = true, count = true, fastPiston = true}
function SPRB_Log(msg)
    local line = string.format("[%7.2f] %s", tick() - (SPRB_LogT0 or 0), tostring(msg))
    local buf = SPRB_LogBuf
    buf[#buf + 1] = line
    if #buf > 4000 then table.remove(buf, 2) end
    SPRB_LogDirty = true
end
function SPRB_LogFlush()
    if not SPRB_LogDirty then return end
    SPRB_LogDirty = false
    if type(writefile) == "function" then
        pcall(writefile, "SPRB_log.txt", table.concat(SPRB_LogBuf, "\n") .. "\n")
    end
end
function SPRB_Rec(key, dt, desc)
    local c = SPRB_StepCur
    if c then c.n = c.n + 1 c.sum = c.sum + dt if dt > c.max then c.max = dt end end
    local s = SPRB_ReqStats
    if not s then return end
    local r = s[key]
    if not r then r = {n = 0, sum = 0, max = 0} s[key] = r end
    r.n = r.n + 1
    r.sum = r.sum + dt
    if dt > r.max then r.max = dt end
    local sl = SPRB_Slowest
    if dt >= 0.3 and (#sl < 10 or dt > sl[#sl].dt) then
        sl[#sl + 1] = {dt = dt, desc = desc or key}
        table.sort(sl, function(a, b) return a.dt > b.dt end)
        if #sl > 10 then sl[#sl] = nil end
    end
end
function SPRB_ReqKey(rf, args)
    local name = "?"
    pcall(function() name = rf.Parent.Name end)
    local op = nil
    if type(args[1]) == "string" then op = args[1]
    elseif args.n and type(args[args.n]) == "string" then op = args[args.n] end
    return op and (name .. ":" .. op) or name
end
-- SPRB 53: Mr.Luk dongulerinin is suresi (FPS dususunde yazilir) + sureye gore bekleme
SPRB_WorkAcc = 0
function SPRB_WorkYield(c0)
    SPRB_WorkAcc = (SPRB_WorkAcc or 0) + (os.clock() - (c0 or os.clock())) * 1000
    task.wait()
    return os.clock()
end
function SPRB_Gecis(from, to, why)
    local t = tick()
    local d = SPRB_GecisT and (t - SPRB_GecisT) or 0
    SPRB_GecisT = t
    SPRB_Log(string.format("GECIS %s -> %s | onceki asama %.1f sn | %s", tostring(from), tostring(to), d, tostring(why or "")))
end
function SPRB_PhaseMark(ph)
    local pl = SPRB_Phases
    if not pl then return end
    pl[#pl + 1] = {name = ph, t = tick()}
end
function SPRB_LogSummary()
    local now = tick()
    local pl = SPRB_Phases or {}
    local agg, order = {}, {}
    for i, p in ipairs(pl) do
        local d = ((pl[i + 1] and pl[i + 1].t) or now) - p.t
        local nm = p.name:gsub("^Finishing: ", "")
        if not agg[nm] then agg[nm] = 0 order[#order + 1] = nm end
        agg[nm] = agg[nm] + d
        if p.fn then
            SPRB_fAgg = SPRB_fAgg or {}
            local fa = SPRB_fAgg[nm] or {n = 0, s = 0}
            SPRB_fAgg[nm] = fa
            fa.n = fa.n + p.fn fa.s = fa.s + p.fs
            if not fa.m or p.fm < fa.m then fa.m = p.fm end
        end
    end
    SPRB_FpsLogOn = false
    SPRB_FpsReset = true
    if SPRB_FpsDips and next(SPRB_FpsDips) then
        local l = {}
        for k, r in pairs(SPRB_FpsDips) do l[#l + 1] = {k = k, r = r} end
        table.sort(l, function(a, b) return a.r.sum > b.r.sum end)
        SPRB_Log("----- FPS DUSUSLERI (asama basina, en uzundan) -----")
        for i = 1, math.min(12, #l) do
            local r = l[i].r
            SPRB_Log(string.format("  %3d kez, toplam %.1f sn, en dusuk %d FPS  %s", r.n, r.sum, math.floor(r.min + 0.5), l[i].k:gsub("^Finishing: ", "")))
        end
        if (SPRB_FpsDipN or 0) > 25 then SPRB_Log("  (ilk 25 dusus tek tek yazildi, toplam " .. SPRB_FpsDipN .. ")") end
    end
    do
        local n, s, m = 0, 0, nil
        for _, fa in pairs(SPRB_fAgg or {}) do n = n + fa.n s = s + fa.s if not m or fa.m < m then m = fa.m end end
        if n > 0 then SPRB_Log(string.format("FPS (butun yapi): ort %d, en dusuk %d", math.floor(s / n + 0.5), math.floor(m + 0.5))) end
    end
    local total = now - (SPRB_LogT0 or now)
    table.sort(order, function(a, b) return agg[a] > agg[b] end)
    SPRB_Log("----- ASAMA SURELERI (en uzundan) -----")
    for i = 1, math.min(#order, 15) do
        local nm = order[i]
        local fa = SPRB_fAgg and SPRB_fAgg[nm]
        SPRB_Log(string.format("  %6.1f sn  %3d%%  %s%s", agg[nm], total > 0 and math.floor(agg[nm] / total * 100 + 0.5) or 0, nm,
            (fa and fa.n > 0) and string.format("  | FPS ort %d, en dusuk %d", math.floor(fa.s / fa.n + 0.5), math.floor(fa.m + 0.5)) or ""))
    end
    SPRB_Log("----- ISTEKLER (alet:islem  adet  ort  en uzun) -----")
    local keys = {}
    for k in pairs(SPRB_ReqStats or {}) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return SPRB_ReqStats[a].sum > SPRB_ReqStats[b].sum end)
    for _, k in ipairs(keys) do
        local r = SPRB_ReqStats[k]
        SPRB_Log(string.format("  %-34s %5d  %5.2f sn  %5.2f sn", k, r.n, r.sum / math.max(r.n, 1), r.max))
    end
    if SPRB_Slowest and #SPRB_Slowest > 0 then
        SPRB_Log("----- EN YAVAS 10 ISTEK -----")
        for _, e in ipairs(SPRB_Slowest) do SPRB_Log(string.format("  %5.2f sn  %s", e.dt, e.desc)) end
    end
    if (SPRB_BindMiss or 0) > 0 or (SPRB_BindObjMiss or 0) > 0 then
        SPRB_Log(string.format("baglanti sorunu: hedef blok bulunamadi %d, baglanti parcasi bulunamadi %d", SPRB_BindMiss or 0, SPRB_BindObjMiss or 0))
    end
end
function SPRB_LogBuildSummary(buildData)
    if type(buildData) ~= "table" then return end
    local names, total, inv, semi, binds = {}, 0, 0, 0, 0
    for bn, list in pairs(buildData) do
        if type(list) == "table" then
            local c = 0
            for _, b in pairs(list) do
                if type(b) == "table" then
                    c = c + 1
                    local t = tonumber(b.Transparency)
                    if t and t >= 0.99 then inv = inv + 1 elseif t and t > 0.004 then semi = semi + 1 end
                    if type(b.BindTable) == "table" then for _ in pairs(b.BindTable) do binds = binds + 1 end end
                end
            end
            if c > 0 then names[#names + 1] = {bn, c} total = total + c end
        end
    end
    table.sort(names, function(a, b) return a[2] > b[2] end)
    local parts = {}
    for i = 1, math.min(#names, 25) do parts[#parts + 1] = names[i][1] .. "=" .. names[i][2] end
    SPRB_Log(string.format("dosya: %d blok, %d tur | gorunmez %d, yari saydam %d | baglanti satiri %d", total, #names, inv, semi, binds))
    SPRB_FileBindRows = binds
    SPRB_Log("turler: " .. table.concat(parts, " ") .. (#names > 25 and " ..." or ""))
end
function SPRB_LogBegin(title)
    pcall(function()
        if type(isfile) == "function" and isfile("SPRB_log.txt") and type(readfile) == "function" then
            writefile("SPRB_log_prev.txt", readfile("SPRB_log.txt"))
        end
    end)
    SPRB_LogBuf = {}
    SPRB_LogStats = {timeouts = 0, errors = 0}
    SPRB_ReqStats = {}
    SPRB_Slowest = {}
    SPRB_Phases = {}
    SPRB_BindMiss, SPRB_BindObjMiss, SPRB_BindLines = 0, 0, 0
    SPRB_LogT0 = tick()
    SPRB_ProgMax, SPRB_PropN, SPRB_PropPend = 0, 0, 0
    SPRB_StepCur = nil
    pcall(SPRB_PlaceReset)
    SPRB_ReqSt = setmetatable({}, {__mode = "k"})
    SPRB_SetT = 0
    SPRB_fAgg = {}
    SPRB_FpsDips, SPRB_FpsDipN = {}, 0
    SPRB_FpsLogOn = true
    SPRB_FpsReset = true   -- SPRB 53: onceki yapidan kalan kare sayilmasin
    SPRB_GecisT = tick()
    SPRB_WorkAcc = 0
    pcall(SPRB_Overlay)
    pcall(SPRB_FpsStart)
    local d = ""
    pcall(function() d = os.date("%Y-%m-%d %H:%M:%S") end)
    SPRB_Log("=== SPRB yapi kaydi  " .. tostring(d) .. " ===")
    SPRB_Log(title)
    local ping, ex = "?", "?"
    pcall(function() ping = string.format("%d ms", math.floor(LocalPlayer:GetNetworkPing() * 1000 + 0.5)) end)
    pcall(function()
        local it = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]
        ping = ping .. " (Data Ping " .. it:GetValueString() .. ")"
    end)
    pcall(function() if identifyexecutor then ex = tostring((identifyexecutor())) end end)
    SPRB_Log("ping: " .. ping .. " | executor: " .. ex)
    pcall(function()
        SPRB_Log(string.format("optimizasyon: hizli eslestirme=%s | donmayi onle=%s | hafif sayim=%s",
            tostring(SPRB_OPT.grid), tostring(SPRB_OPT.yield), tostring(SPRB_OPT.count)))
        SPRB_Log(string.format("ayarlar: ofsetY=%s olcek=%s hiz=%s INF=%s | saydamlik=%s | weld fix=%s | piston weld=%s | olcekleme=%s",
            tostring(Settings.buildOffsetY), tostring(Settings.buildScale), tostring(Settings.buildSpeed),
            tostring(Settings.infBlockEnabled), tostring(SPRB_TRANSP_MODE), "kaldirildi",
            tostring(SPRB_WELDP_MODE), tostring(SPRB_SCALE_MODE)))
        -- SPRB 49: butun dugmeler
        local o = SPRB_OPT or {}
        local function ab(x) return x and "acik" or "kapali" end
        SPRB_Log(string.format("dugmeler: gercek dogrulama=%s | yapida gizle=%s | diger oyunculari gizle=%s | arsa tasmasi=%s | olusturma yeri=%s",
            ab(o.verify), ab(o.hideBuild), ab(o.hideOthers), tostring(SPRB_ZONE_MODE or "push"),
            (SPRB_UNDER_MODE == "rand") and "yer alti, rastgele dagit (dunya CFrame, deneme)" or (SPRB_UNDER and "yer alti, sutun (Y -150000)" or "gokyuzu (yedek)")))
        SPRB_Log("sabit ayarlar: toplu sira, hizli eslestirme, donmayi onle, hafif sayim, hizli piston (dogrudan tam hizli), istek parcasi 2000, yapi hizi sinirsiz, weld fix yok")
        SPRB_Log(string.format("kutular: oturma en fazla=%s sn | gorunme hizi=%s | piston aralik=%s sn, en fazla %s sn",
            tostring(SPRB_SettleMax), tostring(SPRB_ShowRate), tostring(SPRB_PFASTGAP), tostring(SPRB_PFASTMAX)))
        local w = {}
        if not o.hideBuild then w[#w + 1] = "Yapi sirasinda gizle KAPALI (FPS duser)" end
        if not o.yield then w[#w + 1] = "Donmayi onle KAPALI (donmalar olur)" end
        if SPRB_ZONE_MODE == "off" then w[#w + 1] = "Arsa tasmasi KAPALI (kenar bloklari konmayabilir)" end
        if #w > 0 then
            SPRB_Log("UYARI: " .. table.concat(w, " ; "))
            local trw = {}
            if not o.hideBuild then trw[#trw + 1] = "Gizleme kapalı" end
            if not o.yield then trw[#trw + 1] = "Donmayı önle kapalı" end
            if SPRB_ZONE_MODE == "off" then trw[#trw + 1] = "Arsa taşması kapalı" end
            pcall(function()
                game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Mr.Luk uyarı", Text = table.concat(trw, ", "), Duration = 8})
            end)
            SPRB_WarnText = "UYARI: " .. table.concat(trw, ", ")
        else
            SPRB_WarnText = nil
        end
    end)
    if SPRB_LastConvert then SPRB_Log("cevirme: " .. tostring(SPRB_LastConvert)) end
    SPRB_LogFlush()
end
function SPRB_ArgDesc(rf, a, b)   -- global: daha once tanimlanan invokeWithTimeout da kullaniyor
    local name = "?"
    pcall(function() name = rf.Parent.Name .. "." .. rf.Name end)
    local function one(x)
        local tx = typeof and typeof(x) or type(x)
        if tx == "string" or tx == "number" or tx == "boolean" then return tostring(x) end
        if tx == "Instance" then local n = "?" pcall(function() n = x.Name end) return n end
        if tx == "table" then local c = 0 for _ in pairs(x) do c = c + 1 end return "{" .. c .. "}" end
        return tx
    end
    return name .. "(" .. one(a) .. (b ~= nil and (", " .. one(b)) or "") .. ")"
end
-- InvokeServer, ama sunucu cevap vermezse yapi orada sonsuza kadar beklemez
function SPRB_Inv(rf, ...)
    if not rf then return nil end
    local args = table.pack(...)
    local done, ok, r1, r2 = false, false, nil, nil
    local ts = tick()
    task.spawn(function()
        ok, r1, r2 = pcall(function() return rf:InvokeServer(table.unpack(args, 1, args.n)) end)
        done = true
        SPRB_Rec(SPRB_ReqKey(rf, args), tick() - ts, SPRB_ArgDesc(rf, args[1], args[2]))
        if not ok then
            SPRB_LogStats.errors = SPRB_LogStats.errors + 1
            SPRB_Log("HATA " .. SPRB_ArgDesc(rf, args[1], args[2]) .. ": " .. tostring(r1))
        end
    end)
    if not done then
        local t0 = tick()
        local lim = SPRB_INV_TIMEOUT or 4
        while not done do
            if stopBuild or SPRB_StopRequested then return nil end
            if tick() - t0 > lim then
                SPRB_LogStats.timeouts = SPRB_LogStats.timeouts + 1
                SPRB_Log("CEVAPSIZ (" .. lim .. " sn) " .. SPRB_ArgDesc(rf, args[1], args[2]))
                return nil
            end
            task.wait(0.03)
        end
    end
    if ok then return r1, r2 end
    return nil
end
-- SPRB 39: koyma sonucu + uyarlanir sinir
function SPRB_PlaceReset()
    SPRB_PlaceBase = math.clamp(math.floor(tonumber(SPRB_PlaceBase) or 40), 5, 5000)
    SPRB_PlaceIn, SPRB_PlaceSent, SPRB_PlaceWaited = 0, 0, 0
    SPRB_PlaceLive = {}
    SPRB_PlaceLim, SPRB_PlaceLimMin = SPRB_PlaceBase, SPRB_PlaceBase
    SPRB_PlaceEma, SPRB_PlaceAdj = nil, 0
    SPRB_PlaceStat = {ok = 0, err = 0, ret = {}, errMsg = {}, errType = {}}
end
function SPRB_PlaceResult(v, ok, res, dt)
    local s = SPRB_PlaceStat
    if not s then return end
    if ok then
        s.ok = s.ok + 1
        local t = (typeof and typeof(res)) or type(res)
        if t == "boolean" or t == "string" then t = t .. ":" .. tostring(res):sub(1, 30) end
        s.ret[t] = (s.ret[t] or 0) + 1
        if res == nil then local n = tostring(v and v.Name) s.nilType = s.nilType or {} s.nilType[n] = (s.nilType[n] or 0) + 1 end
    else
        s.err = s.err + 1
        local n = tostring(v and v.Name)
        s.errType[n] = (s.errType[n] or 0) + 1
        if #s.errMsg < 5 then s.errMsg[#s.errMsg + 1] = n .. ": " .. tostring(res):sub(1, 120) end
    end
    -- uyarlanir sinir: yavaslarsa dus, hizlanirsa tabana geri cik
    SPRB_PlaceTLast = tick()
    SPRB_PlaceEma = SPRB_PlaceEma and (SPRB_PlaceEma * 0.9 + dt * 0.1) or dt
    SPRB_PlaceAdj = (SPRB_PlaceAdj or 0) + 1
    if SPRB_PlaceAdj >= 20 then
        SPRB_PlaceAdj = 0
        local lim, base = SPRB_PlaceLim or 40, SPRB_PlaceBase or 40
        if SPRB_PlaceEma > 1.0 and lim > 10 then
            lim = math.max(10, math.floor(lim * 0.85))
        elseif SPRB_PlaceEma < 0.6 and lim < base then
            lim = math.min(base, lim + math.max(2, math.floor(base * 0.05)))
        end
        SPRB_PlaceLim = lim
        if lim < (SPRB_PlaceLimMin or lim) then SPRB_PlaceLimMin = lim end
    end
end
function SPRB_PlaceSummary(label, subset)
    local s = SPRB_PlaceStat
    if not s or type(subset) ~= "table" then return end
    local ok, err, pend, none = 0, 0, 0, 0
    for _, v in ipairs(subset) do
        local st = v.SPRB_placeSt
        if st == "ok" then ok = ok + 1 elseif st == "err" then err = err + 1 elseif st == "pending" then pend = pend + 1 else none = none + 1 end
    end
    local ret = {}
    for k, c in pairs(s.ret) do ret[#ret + 1] = k .. "=" .. c end
    table.sort(ret)
    SPRB_Log(string.format("koyma sonucu (%s): %d blok | tamam %d, hata %d, cevap bekleyen %d, istek gitmeyen %d | sinir %s (en dusuk %s), ort cevap %.2f sn, sira bekleme %d | donus: %s",
        tostring(label), #subset, ok, err, pend, none,
        ((SPRB_OPT and SPRB_OPT.placeLimit == false) or SPRB_ORDER == "toplu") and "kapali" or tostring(SPRB_PlaceLim),
        tostring(SPRB_PlaceLimMin), SPRB_PlaceEma or 0, SPRB_PlaceWaited or 0, table.concat(ret, " ") .. " (oyunda nil normal)"))
    if SPRB_PlaceT0 and SPRB_PlaceTLast and SPRB_PlaceTLast > SPRB_PlaceT0 then
        SPRB_Log(string.format("koyma hizi (%s): %.0f blok/sn (%d blok, %.1f sn)", tostring(label), ok / (SPRB_PlaceTLast - SPRB_PlaceT0), ok, SPRB_PlaceTLast - SPRB_PlaceT0))
    end
    if err > 0 then
        local et = {}
        for k, c in pairs(s.errType) do et[#et + 1] = k .. "=" .. c end
        table.sort(et)
        SPRB_Log("koyma HATA turleri: " .. table.concat(et, " "))
        for _, m in ipairs(s.errMsg) do SPRB_Log("  koyma HATA: " .. m) end
    end
end
-- SPRB 40: gercek dogrulama modu
function SPRB_NoLocal() return SPRB_OPT ~= nil and SPRB_OPT.verify == true end
SPRB_ReqSt = setmetatable({}, {__mode = "k"})
function SPRB_VMeasure(e)
    local b, v, t = e.block, e.v, e.worldCF
    if not (b and v and t) or v.IsTwoPart then return nil end
    do
        -- dosyada konumu bozuk (bolgeden cok uzak) bloklar ayri sayilir
        local tp = t.Position
        if math.abs(tp.X) > 50000 or math.abs(tp.Y) > 50000 or math.abs(tp.Z) > 50000 then return "badfile" end
    end
    if v.SPRB_outZone then return "zone" end
    local pp = b.Parent and b:FindFirstChild("PPart")
    if not pp then return "nopart" end
    local cf = pp.CFrame
    local dp = (cf.Position - t.Position).Magnitude
    local isBlock = b.Name:sub(-5) == "Block"
    local how = "PPart"
    if not isBlock and dp > 0.05 then
        -- cok parcali esyalarda hedef, modelin pivot'una gore olabilir: yanlis alarm vermesin
        pcall(function()
            local pv = b:GetPivot()
            local d2 = (pv.Position - t.Position).Magnitude
            if d2 < dp then dp = d2 cf = pv how = "pivot" end
        end)
    end
    local dr = 0
    local okr = pcall(function()
        local d1 = math.clamp(cf.LookVector:Dot(t.LookVector), -1, 1)
        local d2 = math.clamp(cf.UpVector:Dot(t.UpVector), -1, 1)
        dr = math.deg(math.max(math.acos(d1), math.acos(d2)))
    end)
    local ds, sz = 0, pp.Size
    if isBlock and typeof(v.Size) == "Vector3" then
        ds = math.max(math.abs(sz.X - v.Size.X), math.abs(sz.Y - v.Size.Y), math.abs(sz.Z - v.Size.Z))
    end
    local wP, wR, wS = dp > 0.05, dr > 0.5, ds > 0.02
    -- SPRB 47: saydamlik ve renk
    local wT, wC, dt, dc = false, false, 0, 0
    local colT, colA, colDef = nil, nil, nil
    pcall(function()
        local want = tonumber(v.Transparency)
        if want then
            local cur = b:GetAttribute("Transparency")
            if cur == nil then
                local mm = b:FindFirstChild("TransparencyModifier", true)
                if mm and mm:IsA("NumberValue") then cur = mm.Value end
            end
            if cur == nil and isBlock then cur = pp.Transparency end
            if type(cur) == "number" then dt = math.abs(cur - math.clamp(want, 0, 1)) wT = dt > 0.02 end
        end
        if isBlock and v.hasCo and typeof(v.Col) == "Color3" then
            local c = pp.Color
            dc = math.max(math.abs(c.R - v.Col.R), math.abs(c.G - v.Col.G), math.abs(c.B - v.Col.B))
            wC = dc > 0.02
            if wC then
                colT, colA = v.Col, c
                local tm = BuildingParts and BuildingParts:FindFirstChild(b.Name)
                local tp = tm and tm:FindFirstChild("PPart")
                if tp then
                    local d0 = math.max(math.abs(c.R - tp.Color.R), math.abs(c.G - tp.Color.G), math.abs(c.B - tp.Color.B))
                    colDef = d0 <= 0.02
                end
            end
        end
    end)
    local cause = nil
    if wT and not (wP or wR or wS) then cause = "saydamlik yanlis" end
    if wC and not (wP or wR or wS) and not wT then cause = "renk yanlis" end
    if wP or wR or wS then
        local sky = v.skyWorldCF and (cf.Position - v.skyWorldCF.Position).Magnitude
        if dp > 2 and sky and sky < 2 then cause = "gokyuzunde kalmis"
        elseif dp > 0.5 then cause = "uzakta"
        elseif wS then cause = "boyut yanlis"
        elseif wR then cause = "donus yanlis"
        else cause = "az kaymis" end
    end
    return {colT = colT, colA = colA, colDef = colDef, dp = dp, dr = dr, ds = ds, dt = dt, dc = dc, wT = wT, wC = wC, wP = wP, wR = wR, wS = wS, cause = cause, cf = cf, sz = sz, how = how, rotOk = okr}
end
function SPRB_VerifyBuild(list, fileTotal, say)
    local n, ok, nopart, skipped = 0, 0, 0, 0
    local badfile, badList, zoneN = 0, {}, 0
    local buck = {0, 0, 0, 0}
    local bad = {}
    local rotOk = true
    local SPRB_v0 = os.clock()
    for i, e in ipairs(list) do
        if os.clock() - SPRB_v0 > 0.008 then SPRB_v0 = SPRB_WorkYield(SPRB_v0) end   -- SPRB 53
        local m = SPRB_VMeasure(e)
        if m == nil then skipped = skipped + 1
        elseif m == "badfile" then
            badfile = badfile + 1
            if #badList < 20 then
                local tp = e.worldCF.Position
                badList[#badList + 1] = string.format("#%s %s %.0f/%.0f/%.0f", tostring(e.v.ID), e.block.Name, tp.X, tp.Y, tp.Z)
            end
        elseif m == "zone" then zoneN = zoneN + 1
        elseif m == "nopart" then nopart = nopart + 1
        else
            n = n + 1
            if not m.rotOk then rotOk = false end
            local dp = m.dp
            if dp < 0.05 then buck[1] = buck[1] + 1 elseif dp < 0.5 then buck[2] = buck[2] + 1 elseif dp < 2 then buck[3] = buck[3] + 1 else buck[4] = buck[4] + 1 end
            if m.cause then bad[#bad + 1] = {e = e, m = m} else ok = ok + 1 end
        end
    end
    SPRB_Log(string.format("DOGRULAMA 1. kontrol: %d blok olculdu | dogru %d | yanlis %d | parcasi gorunmeyen %d | olculmeyen (iki parcali vb.) %d | dosyada olup eslesmeyen %d%s",
        n, ok, #bad, nopart, skipped, math.max(0, (tonumber(fileTotal) or 0) - #list), rotOk and "" or " | donus olculemedi"))
    SPRB_Log(string.format("DOGRULAMA konum sapmasi: <0.05 stud %d | 0.05-0.5 %d | 0.5-2 %d | >2 %d", buck[1], buck[2], buck[3], buck[4]))
    if zoneN > 0 then SPRB_Log("DOGRULAMA arsa disinda kalan " .. zoneN .. " blok (yanlis sayilmadi, sunucu arsa disina koymaz)") end
    if badfile > 0 then
        SPRB_Log("DOGRULAMA dosyada konumu bozuk blok " .. badfile .. " (yanlis sayilmadi, 50000 stud'dan uzak): " .. table.concat(badList, " ; ") .. (badfile > #badList and " ..." or ""))
    end
    -- ikinci kontrol: 10 sn sonra sadece yanlislara tekrar bak (sadece gecikme mi?)
    if #bad > 0 then
        local first = #bad
        if say then pcall(say, "Verify: rechecking " .. first .. " blocks in 10s...") end
        local tw = tick()
        while tick() - tw < 10 and not stopBuild do task.wait(0.5) end
        local still = {}
        local SPRB_v1 = os.clock()
        for i, x in ipairs(bad) do
            if os.clock() - SPRB_v1 > 0.008 then SPRB_v1 = SPRB_WorkYield(SPRB_v1) end   -- SPRB 53
            local m = SPRB_VMeasure(x.e)
            if type(m) == "table" and m.cause then still[#still + 1] = {e = x.e, m = m, m1 = x.m}
            elseif m == "nopart" then still[#still + 1] = {e = x.e, m = x.m, m1 = x.m, gone = true} end
        end
        SPRB_Log(string.format("DOGRULAMA 2. kontrol (10 sn sonra): %d yanlistan %d kendiliginden duzeldi (gecikme), %d hala yanlis", first, first - #still, #still))
        bad = still
    end
    local lines = {}
    if #bad > 0 then
        local cP, cR, cS, mP, mR, mS = 0, 0, 0, 0, 0, 0
        local byCause, byReq, byType, cross = {}, {}, {}, {}
        for _, x in ipairs(bad) do
            local m, b = x.m, x.e.block
            if m.wP then cP = cP + 1 if m.dp > mP then mP = m.dp end end
            if m.wR then cR = cR + 1 if m.dr > mR then mR = m.dr end end
            if m.wS then cS = cS + 1 if m.ds > mS then mS = m.ds end end
            local c = x.gone and "parca kayboldu" or m.cause
            byCause[c] = (byCause[c] or 0) + 1
            local rs = SPRB_ReqSt[b] or "istek kaydi yok"
            x.rs, x.c = rs, c
            byReq[rs] = (byReq[rs] or 0) + 1
            cross[c .. " + istek " .. rs] = (cross[c .. " + istek " .. rs] or 0) + 1
            local bt = byType[b.Name] or {p = 0, r = 0, s = 0}
            byType[b.Name] = bt
            if m.wP then bt.p = bt.p + 1 end
            if m.wR then bt.r = bt.r + 1 end
            if m.wS then bt.s = bt.s + 1 end
        end
        local function join(t, fmt)
            local l = {}
            for k, c in pairs(t) do l[#l + 1] = fmt and fmt(k, c) or (k .. "=" .. c) end
            table.sort(l)
            return table.concat(l, " | ")
        end
        SPRB_Log(string.format("DOGRULAMA yanlislar: konum %d (en cok %.2f stud) | donus %d (en cok %.1f derece) | boyut %d (en cok %.2f)", cP, mP, cR, mR, cS, mS))
        do
            local nT, nC = 0, 0
            for _, x in ipairs(bad) do if x.m.wT then nT = nT + 1 end if x.m.wC then nC = nC + 1 end end
            local nDef = 0
            for _, x in ipairs(bad) do if x.m.wC and x.m.colDef then nDef = nDef + 1 end end
            SPRB_Log(string.format("DOGRULAMA saydamligi yanlis %d | rengi yanlis %d (bunlarin %d tanesi blogun varsayilan renginde = boya hic uygulanmamis)", nT, nC, nDef))
        end
        SPRB_Log("DOGRULAMA sebep: " .. join(byCause))
        SPRB_Log("DOGRULAMA istek durumu (yanlis bloklarin son boyut/tasima istegi): " .. join(byReq))
        SPRB_Log("DOGRULAMA sebep x istek: " .. join(cross))
        SPRB_Log("DOGRULAMA turler: " .. join(byType, function(nm, c) return string.format("%s: konum %d, donus %d, boyut %d", nm, c.p, c.r, c.s) end))
        table.sort(bad, function(x, y) return (x.m.dp + x.m.dr / 10 + x.m.ds) > (y.m.dp + y.m.dr / 10 + y.m.ds) end)
        local function v3(p) return string.format("%.2f/%.2f/%.2f", p.X, p.Y, p.Z) end
        for k, x in ipairs(bad) do
            if k > 20000 then lines[#lines + 1] = "... (" .. (#bad - 20000) .. " blok daha)" break end
            local m, e = x.m, x.e
            local t = e.worldCF.Position
            lines[#lines + 1] = string.format("#%s %s | %s | istek: %s | konum sapma %.2f (hedef %s, gercek %s, olcum %s) | donus sapma %.1f | boyut sapma %.2f (hedef %s, gercek %s) | saydamlik farki %.2f | renk farki %.2f",
                tostring(e.v.ID), e.block.Name, x.c, x.rs, m.dp, v3(t), v3(m.cf.Position), m.how, m.dr, m.ds,
                typeof(e.v.Size) == "Vector3" and v3(e.v.Size) or "-", v3(m.sz), m.dt or 0, m.dc or 0)
                .. (m.colT and string.format(" (renk hedef %d/%d/%d, gercek %d/%d/%d%s)",
                    math.floor(m.colT.R * 255 + 0.5), math.floor(m.colT.G * 255 + 0.5), math.floor(m.colT.B * 255 + 0.5),
                    math.floor(m.colA.R * 255 + 0.5), math.floor(m.colA.G * 255 + 0.5), math.floor(m.colA.B * 255 + 0.5),
                    m.colDef and ", varsayilan renk" or "") or "")
        end
        local es = {}
        for k = 1, math.min(15, #lines) do es[#es + 1] = lines[k] end
        SPRB_Log("DOGRULAMA en kotu " .. #es .. ":")
        for _, l in ipairs(es) do SPRB_Log("  " .. l) end
    else
        SPRB_Log("DOGRULAMA SONUC: butun olculen bloklar yerinde (konum 0.05 stud, donus 0.5 derece, boyut 0.02 icinde)")
    end
    pcall(function()
        local d = ""
        pcall(function() d = os.date("%Y-%m-%d %H:%M:%S") end)
        local head = string.format("=== SPRB dogrulama ayrintisi  %s ===\nolculen %d | dogru %d | hala yanlis %d | parcasi gorunmeyen %d\nesikler: konum 0.05 stud, donus 0.5 derece, boyut 0.02\n",
            d, n, n - #bad, #bad, nopart)
        writefile("SPRB_dogrulama.txt", head .. (#lines > 0 and table.concat(lines, "\n") or "yanlis blok yok") .. "\n")
        SPRB_Log("DOGRULAMA ayrinti dosyasi: SPRB_dogrulama.txt (" .. #lines .. " satir)")
    end)
end
-- SPRB 42: kucuk ust katman (FPS yazisi + INF penceresi)
function SPRB_Overlay()
    if SPRB_Ov and SPRB_Ov.gui and SPRB_Ov.gui.Parent then return SPRB_Ov end
    local ov = {}
    local ok = pcall(function()
        local g = Instance.new("ScreenGui")
        g.Name = "SPRBOverlay" g.ResetOnSpawn = false g.IgnoreGuiInset = true
        pcall(function() g.Parent = game:GetService("CoreGui") end)
        if not g.Parent then g.Parent = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui") end
        local f = Instance.new("TextLabel")
        f.Name = "Fps" f.Size = UDim2.new(0, 90, 0, 22) f.Position = UDim2.new(1, -100, 0, 8)
        f.BackgroundColor3 = Color3.fromRGB(20, 20, 24) f.BackgroundTransparency = 0.3 f.BorderSizePixel = 0
        f.TextColor3 = Color3.fromRGB(120, 255, 140) f.TextSize = 14 f.Font = Enum.Font.Code f.Text = "FPS -" f.Parent = g
        local p = Instance.new("Frame")
        p.Name = "Inf" p.Size = UDim2.new(0, 300, 0, 40) p.Position = UDim2.new(0.5, -150, 0, 60)
        p.BackgroundColor3 = Color3.fromRGB(20, 20, 24) p.BackgroundTransparency = 0.15 p.BorderSizePixel = 0 p.Visible = false p.Parent = g
        local t = Instance.new("TextLabel")
        t.Name = "Title" t.Size = UDim2.new(1, -12, 0, 22) t.Position = UDim2.new(0, 6, 0, 4) t.BackgroundTransparency = 1
        t.TextColor3 = Color3.new(1, 1, 1) t.TextSize = 14 t.Font = Enum.Font.GothamBold t.TextXAlignment = Enum.TextXAlignment.Left
        t.Text = "INF blok uretiliyor" t.Parent = p
        ov.gui, ov.fps, ov.inf, ov.rows = g, f, p, {}
    end)
    if not ok then return nil end
    SPRB_Ov = ov
    return ov
end
-- SPRB 44: INF penceresi (kart, toplam cubuk, tur satirlari, durum, sure)
local SPRB_INF_BLUE = Color3.fromRGB(90, 170, 255)
function SPRB_InfPanelBegin(list)
    pcall(function()
        local ov = SPRB_Overlay()
        if not ov then return end
        if ov.card then pcall(function() ov.card:Destroy() end) end
        if ov.inf then ov.inf.Visible = false end
        local TS = game:GetService("TweenService")
        local n = #list
        local okc, card = pcall(Instance.new, "CanvasGroup")
        if not okc or not card then card = Instance.new("Frame") end
        card.Name = "SPRBInfCard"
        card.Size = UDim2.new(0, 360, 0, 66 + n * 46)
        card.Position = UDim2.new(0.5, -180, 0, 54)
        card.BackgroundColor3 = Colors.Panel
        card.BorderSizePixel = 0
        pcall(function() card.GroupTransparency = 1 end)
        card.Parent = ov.gui
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
        local st = Instance.new("UIStroke", card)
        st.Color = Colors.Border st.Transparency = 0.85 st.Thickness = 1
        local function lbl(txt, x, y, w, h, font, size, col, align)
            local l = Instance.new("TextLabel")
            l.BackgroundTransparency = 1 l.Position = UDim2.new(0, x, 0, y) l.Size = UDim2.new(0, w, 0, h)
            l.Font = font l.TextSize = size l.TextColor3 = col l.Text = txt
            l.TextXAlignment = align or Enum.TextXAlignment.Left l.TextTruncate = Enum.TextTruncate.AtEnd
            l.Parent = card
            return l
        end
        local function bar(y, h, col)
            local bg = Instance.new("Frame")
            bg.Position = UDim2.new(0, 14, 0, y) bg.Size = UDim2.new(1, -28, 0, h)
            bg.BackgroundColor3 = Colors.PanelElevated bg.BorderSizePixel = 0 bg.Parent = card
            Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)
            local f = Instance.new("Frame")
            f.Size = UDim2.new(0, 0, 1, 0) f.BackgroundColor3 = col f.BorderSizePixel = 0 f.Parent = bg
            Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
            return f
        end
        local P = {card = card, rows = {}, total = 0, t0 = tick(), TS = TS}
        P.title = lbl("INF Blok Üretimi", 14, 10, 200, 20, Enum.Font.GothamBold, 15, Colors.Text)
        P.head = lbl("%0  |  0.0 sn", 180, 10, 166, 20, Enum.Font.Gotham, 13, Colors.Muted, Enum.TextXAlignment.Right)
        P.tfill = bar(36, 6, Colors.AccentGlow)
        for i, m in ipairs(list) do
            local y = 54 + (i - 1) * 46
            local need = m.ScaleCalls or math.max(1, math.ceil((m.Missing or 0) / 4) + 1)
            P.total = P.total + need
            local r = {need = need, done = 0}
            r.name = lbl(tostring(m.Name), 14, y, 170, 18, Enum.Font.GothamMedium, 13, Colors.Text)
            r.cnt = lbl("0 / " .. need .. " istek", 170, y, 176, 18, Enum.Font.Code, 12, Colors.Muted, Enum.TextXAlignment.Right)
            r.st = lbl("sırada  (+" .. tostring(m.Missing or 0) .. " blok)", 14, y + 18, 332, 14, Enum.Font.Gotham, 11, Colors.Muted)
            r.fill = bar(y + 34, 5, SPRB_INF_BLUE)
            P.rows[i] = r
        end
        ov.card, ov.panel = card, P
        pcall(function() TS:Create(card, TweenInfo.new(0.2), {GroupTransparency = 0}):Play() end)
    end)
end
function SPRB_InfPanelSet(idx, name, cur, need, state)
    pcall(function()
        local ov = SPRB_Ov
        local P = ov and ov.panel
        if not P or not P.card.Parent then return end
        local r = P.rows[idx]
        if not r then return end
        r.done = math.max(0, tonumber(cur) or 0)
        local nd = math.max(1, tonumber(need) or r.need)
        local pct = math.clamp(r.done / nd, 0, 1)
        r.cnt.Text = string.format("%d / %d istek  %%%d", r.done, nd, math.floor(pct * 100 + 0.5))
        local col, stt = SPRB_INF_BLUE, nil
        if state == "" or state == nil then stt = "seed bekleniyor..."
        elseif state == "gonderiliyor" then stt = "istekler gönderiliyor..."
        elseif state == "tamam" then stt = "tamam" col = Colors.Green pct = 1
        elseif state == "seed gelmedi" then stt = "üretim bloğu gelmedi" col = Colors.Red
        elseif state == "EKSIK" then stt = "60 sn doldu, bazı cevaplar gelmedi" col = Colors.Red
        else stt = "cevap bekleniyor..." end
        r.st.Text = stt
        r.st.TextColor3 = (col == SPRB_INF_BLUE) and Colors.Muted or col
        r.fill.BackgroundColor3 = col
        P.TS:Create(r.fill, TweenInfo.new(0.15), {Size = UDim2.new(pct, 0, 1, 0)}):Play()
        local sum = 0
        for _, x in ipairs(P.rows) do sum = sum + math.min(x.done, x.need) end
        local tp = P.total > 0 and math.clamp(sum / P.total, 0, 1) or 1
        P.TS:Create(P.tfill, TweenInfo.new(0.15), {Size = UDim2.new(tp, 0, 1, 0)}):Play()
        P.head.Text = string.format("%%%d  |  %.1f sn", math.floor(tp * 100 + 0.5), tick() - P.t0)
    end)
end
function SPRB_InfPanelHide(delaySec)
    task.spawn(function()
        pcall(function()
            local ov = SPRB_Ov
            local P = ov and ov.panel
            if not P then return end
            local bad = false
            for _, x in ipairs(P.rows) do if x.fill.BackgroundColor3 == Colors.Red then bad = true end end
            P.title.Text = bad and "INF Blok Üretimi - sorun var" or "INF Blok Üretimi - tamamlandı"
            P.title.TextColor3 = bad and Colors.Red or Colors.Green
            P.head.Text = string.format("%.1f sn", tick() - P.t0)
            task.wait(delaySec or 2)
            if ov.panel ~= P then return end
            pcall(function() P.TS:Create(P.card, TweenInfo.new(0.3), {GroupTransparency = 1}):Play() end)
            task.wait(0.35)
            if ov.panel == P then pcall(function() P.card:Destroy() end) ov.panel = nil ov.card = nil end
        end)
    end)
end
-- SPRB 44: kendi bloklarini sadece kendi ekraninda gizle / goster (sunucuya istek gitmez)
SPRB_Hidden = false
function SPRB_MyBlocks()
    local bf = workspace:FindFirstChild("Blocks") or workspace:FindFirstChild("Block")
    return bf and bf:FindFirstChild(game:GetService("Players").LocalPlayer.Name), bf
end
function SPRB_SetHidden(on)
    SPRB_Hidden = on
    if SPRB_HideConn then pcall(function() SPRB_HideConn:Disconnect() end) SPRB_HideConn = nil end
    if SPRB_HideConn2 then pcall(function() SPRB_HideConn2:Disconnect() end) SPRB_HideConn2 = nil end
    if SPRB_HideWait then pcall(function() SPRB_HideWait:Disconnect() end) SPRB_HideWait = nil end
    local f, bf = SPRB_MyBlocks()
    if not f then
        -- klasor henuz yoksa (ilk blok konunca olusur) gelince uygula
        if on and bf then
            SPRB_HideWait = bf.ChildAdded:Connect(function(c)
                if c.Name == game:GetService("Players").LocalPlayer.Name and SPRB_Hidden then SPRB_SetHidden(true) end
            end)
        end
        return
    end
    if on then
        SPRB_HidSet = SPRB_HidSet or {}
        local HS = SPRB_HidSet
        local function hideTree(c)
            pcall(function()
                if c:IsA("BasePart") then c.LocalTransparencyModifier = 1 HS[c] = true end
                for _, d in ipairs(c:GetDescendants()) do
                    if d:IsA("BasePart") then d.LocalTransparencyModifier = 1 HS[d] = true end
                end
            end)
        end
        SPRB_HideConn = f.DescendantAdded:Connect(function(d)
            if SPRB_Hidden and d:IsA("BasePart") then pcall(function() d.LocalTransparencyModifier = 1 end) HS[d] = true end
        end)
        SPRB_HideConn2 = f.ChildAdded:Connect(function(c)
            if not SPRB_Hidden then return end
            hideTree(c)   -- SPRB 53: sonradan gelen parcalar DescendantAdded ile gizlenir (ikinci tarama yok)
        end)
    end
    SPRB_RevealBusy = (SPRB_RevealBusy or 0) + 1
    task.spawn(function()
        local v = on and 1 or 0
        local n = 0
        local ts, c0 = tick(), os.clock()
        local rate = on and 3000 or math.max(100, tonumber(SPRB_ShowRate) or 3000)
        local nList, nExtra = 0, 0
        local ok = pcall(function()
            if on then
                local HS = SPRB_HidSet or {}
                for _, d in ipairs(f:GetDescendants()) do
                    if SPRB_Hidden ~= on then return end
                    if d:IsA("BasePart") then
                        pcall(function() d.LocalTransparencyModifier = v end)
                        HS[d] = true
                        n = n + 1
                        if n % rate == 0 or os.clock() - c0 > 0.004 then c0 = SPRB_WorkYield(c0) end
                    end
                end
            else
                -- SPRB 54: once gizlenen parca listesi (klasor bastan taranmaz -> tek karede buyuk is yok)
                local HS = SPRB_HidSet or {}
                SPRB_HidSet = {}
                local arr = {}
                for d in pairs(HS) do
                    arr[#arr + 1] = d
                    if #arr % 20000 == 0 and os.clock() - c0 > 0.004 then c0 = SPRB_WorkYield(c0) end
                end
                HS = nil
                for _, d in ipairs(arr) do
                    if SPRB_Hidden ~= on then return end
                    if d.Parent then
                        pcall(function() d.LocalTransparencyModifier = 0 end)
                        n = n + 1
                        nList = nList + 1
                        if n % rate == 0 or os.clock() - c0 > 0.004 then c0 = SPRB_WorkYield(c0) end
                    end
                end
                arr = nil
                -- listede olmayan gizli parca kaldiysa: blok blok, sure sinirli kontrol
                local kids = f:GetChildren()
                for i, b in ipairs(kids) do
                    if SPRB_Hidden ~= on then return end
                    if os.clock() - c0 > 0.004 then c0 = SPRB_WorkYield(c0) end
                    pcall(function()
                        if b:IsA("BasePart") then
                            if b.LocalTransparencyModifier ~= 0 then b.LocalTransparencyModifier = 0 n = n + 1 nExtra = nExtra + 1 end
                        end
                        for _, d in ipairs(b:GetDescendants()) do
                            if d:IsA("BasePart") and d.LocalTransparencyModifier ~= 0 then
                                d.LocalTransparencyModifier = 0
                                n = n + 1
                                nExtra = nExtra + 1
                            end
                        end
                    end)
                end
            end
        end)
        SPRB_RevealBusy = math.max(0, (SPRB_RevealBusy or 1) - 1)
        if not on and SPRB_FpsLogOn then SPRB_Log(string.format("kendi bloklarin gorunur yapildi: %d parca (listeden %d, ek kontrolde bulunan %d), %.1f sn", n, nList, nExtra, tick() - ts)) end
    end)
    pcall(function() if SPRB_HideBtnRefresh then SPRB_HideBtnRefresh() end end)
end
-- SPRB 53: diger oyuncularin bloklarini sadece kendi ekraninda gizle / goster
SPRB_OthersHidden = false
function SPRB_SetOthersHidden(on)
    SPRB_OthersHidden = on
    for _, c in ipairs(SPRB_OthConns or {}) do pcall(function() c:Disconnect() end) end
    SPRB_OthConns = {}
    local _, bf = SPRB_MyBlocks()
    if not bf then return end
    local me = game:GetService("Players").LocalPlayer.Name
    local Pl = game:GetService("Players")
    local myTeam = nil
    pcall(function() myTeam = Pl.LocalPlayer.Team end)
    local function isOther(f)
        if not f or f.Name == me then return false end
        -- takim arkadasinin (ortak yapi) klasoru gizlenmez
        local ok, same = pcall(function()
            local p = Pl:FindFirstChild(f.Name)
            return p ~= nil and myTeam ~= nil and p.Team == myTeam and #myTeam:GetPlayers() > 1
        end)
        if ok and same then return false end
        return true
    end
    local function watch(f)
        SPRB_OthConns[#SPRB_OthConns + 1] = f.DescendantAdded:Connect(function(d)
            if SPRB_OthersHidden and d:IsA("BasePart") then pcall(function() d.LocalTransparencyModifier = 1 end) end
        end)
    end
    local folders = {}
    for _, f in ipairs(bf:GetChildren()) do if isOther(f) then folders[#folders + 1] = f end end
    if on then
        for _, f in ipairs(folders) do watch(f) end
        SPRB_OthConns[#SPRB_OthConns + 1] = bf.ChildAdded:Connect(function(f)
            if not SPRB_OthersHidden or not isOther(f) then return end
            watch(f)
            pcall(function() for _, d in ipairs(f:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = 1 end end end)
        end)
    end
    SPRB_RevealBusy = (SPRB_RevealBusy or 0) + 1
    task.spawn(function()
        local v = on and 1 or 0
        local n, ts, c0 = 0, tick(), os.clock()
        pcall(function()
            for _, f in ipairs(folders) do
                for _, d in ipairs(f:GetDescendants()) do
                    if SPRB_OthersHidden ~= on then return end
                    if d:IsA("BasePart") then
                        pcall(function() d.LocalTransparencyModifier = v end)
                        n = n + 1
                        if os.clock() - c0 > 0.004 then c0 = SPRB_WorkYield(c0) end
                    end
                end
            end
        end)
        SPRB_RevealBusy = math.max(0, (SPRB_RevealBusy or 1) - 1)
        if SPRB_FpsLogOn then
            SPRB_Log(string.format("diger oyuncularin bloklari %s: %d oyuncu, %d parca, %.1f sn", on and "gizlendi" or "gorunur yapildi", #folders, n, tick() - ts))
        end
    end)
    pcall(function() if SPRB_OthersBtnRefresh then SPRB_OthersBtnRefresh() end end)
end
SPRB_ToolHid = nil
function SPRB_ToolsHide(on)
    pcall(function()
        local lp = game:GetService("Players").LocalPlayer
        local pg = lp:FindFirstChild("PlayerGui")
        if on then
            if SPRB_ToolHid then return end
            local H = {guis = {}, conns = {}, names = {}}
            SPRB_ToolHid = H
            local KEYS = {"tool", "build", "paint", "scal", "bind", "propert", "trowel", "delet"}
            local function isOurs(g) local n = g.Name return n:sub(1, 4) == "SPRB" or n == "BlockLimitWarning" end
            local function hideGui(g)
                if not g:IsA("ScreenGui") or isOurs(g) or H.guis[g] ~= nil then return end
                H.guis[g] = g.Enabled
                if g.Enabled then H.names[#H.names + 1] = g.Name end
                g.Enabled = false
                pcall(function()
                    H.conns[#H.conns + 1] = g:GetPropertyChangedSignal("Enabled"):Connect(function()
                        if SPRB_ToolHid == H and g.Enabled then g.Enabled = false end
                    end)
                end)
            end
            if pg then
                for _, g in ipairs(pg:GetChildren()) do
                    if g:IsA("ScreenGui") then
                        local n = g.Name:lower()
                        for _, k in ipairs(KEYS) do if n:find(k, 1, true) then hideGui(g) break end end
                    end
                end
                -- yapi sirasinda eklenen (alet ele alininca gelen) ekranlar
                H.conns[#H.conns + 1] = pg.ChildAdded:Connect(function(g) pcall(hideGui, g) end)
            end
            local function hideTool(t)
                pcall(function()
                    if not t:IsA("Tool") then return end
                    for _, d in ipairs(t:GetDescendants()) do
                        if d:IsA("BasePart") then d.LocalTransparencyModifier = 1 end
                    end
                end)
            end
            local function watchChar(ch)
                if not ch then return end
                for _, t in ipairs(ch:GetChildren()) do hideTool(t) end
                H.conns[#H.conns + 1] = ch.ChildAdded:Connect(function(t) task.wait() if SPRB_ToolHid == H then hideTool(t) end end)
            end
            watchChar(lp.Character)
            task.delay(1, function()
                if SPRB_ToolHid == H then SPRB_Log("gizlenen alet ekranlari: " .. (#H.names > 0 and table.concat(H.names, ", ") or "(yok)")) end
            end)
        else
            local H = SPRB_ToolHid
            SPRB_ToolHid = nil
            if not H then return end
            for _, c in ipairs(H.conns) do pcall(function() c:Disconnect() end) end
            for g, was in pairs(H.guis) do pcall(function() if g.Parent then g.Enabled = was end end) end
            local function showIn(parent)
                if not parent then return end
                for _, t in ipairs(parent:GetChildren()) do
                    if t:IsA("Tool") then
                        for _, d in ipairs(t:GetDescendants()) do
                            if d:IsA("BasePart") then pcall(function() d.LocalTransparencyModifier = 0 end) end
                        end
                    end
                end
            end
            showIn(lp.Character)
            showIn(lp:FindFirstChild("Backpack"))
        end
    end)
end
function SPRB_AutoShow()
    pcall(SPRB_ToolsHide, false)
    if SPRB_AutoHid then
        SPRB_AutoHid = false
        pcall(SPRB_SetHidden, false)
    end
    if SPRB_OthersAuto then
        SPRB_OthersAuto = false
        pcall(SPRB_SetOthersHidden, false)
    end
end
-- SPRB 42: FPS takibi (canli yazi + asama basina ort / en dusuk + dusus uyarisi)
function SPRB_FpsStart()
    if SPRB_FpsConn then return end
    pcall(function()
        local RS = game:GetService("RunService")
        local frames, t0, low = 0, tick(), 0
        local sig = RS.RenderStepped or RS.Heartbeat
        local dipT0, dipMin, dipPh = nil, nil, nil
        local dipWork, dipWorkMax = 0, 0
        SPRB_FpsConn = sig:Connect(function(dt)
            frames = frames + 1
            local now = tick()
            local wk = SPRB_WorkAcc or 0
            SPRB_WorkAcc = 0
            if SPRB_FpsReset then
                SPRB_FpsReset = false
                dipT0, dipWork, dipWorkMax, low = nil, 0, 0, 0
                frames, t0 = 0, now
                return
            end
            -- SPRB 47: kare kare takilma (0.5 sn'den uzun dusus ya da tek uzun kare)
            if SPRB_FpsLogOn then
                dt = tonumber(dt) or 0
                local f = dt > 0 and 1 / dt or 60
                local pl = SPRB_Phases
                local ph = pl and pl[#pl] and pl[#pl].name or "?"
                if f < 20 then
                    if not dipT0 then dipT0, dipMin, dipPh, dipWork, dipWorkMax = now - dt, f, ph, 0, 0 end
                    if f < dipMin then dipMin = f end
                    dipWork = dipWork + wk
                    if wk > dipWorkMax then dipWorkMax = wk end
                elseif dipT0 and f > 30 then
                    local dur = now - dipT0
                    if dur > 60 then dipT0 = nil dur = 0 end   -- SPRB 53: gecersiz (bekleme arasi)
                    if dipT0 and (dur >= 0.5 or (dipMin or 60) < 8) then
                        SPRB_FpsDips = SPRB_FpsDips or {}
                        local k = tostring(dipPh)
                        local r = SPRB_FpsDips[k] or {n = 0, min = 999, sum = 0}
                        SPRB_FpsDips[k] = r
                        r.n = r.n + 1 r.sum = r.sum + dur
                        if dipMin < r.min then r.min = dipMin end
                        SPRB_FpsDipN = (SPRB_FpsDipN or 0) + 1
                        if SPRB_FpsDipN <= 40 then
                            SPRB_Log(string.format("FPS %d (%.2f sn) - %s | Mr.Luk dongu isi %.0f ms (en uzun kare %.0f ms)%s",
                                math.floor(dipMin + 0.5), dur, k, dipWork, dipWorkMax,
                                (dipWork < dur * 300) and " -> takilma buyuk olcude oyun/sunucu kaynakli" or " -> takilma Mr.Luk kaynakli"))
                        end
                    end
                    dipT0 = nil
                end
            end
            if now - t0 < 0.5 then return end
            local fps = frames / (now - t0)
            frames, t0 = 0, now
            SPRB_FPS = fps
            local ov = SPRB_Ov
            if ov and ov.fps then
                ov.fps.Text = string.format("FPS %d", math.floor(fps + 0.5))
                ov.fps.TextColor3 = fps < 15 and Color3.fromRGB(255, 90, 90) or (fps < 30 and Color3.fromRGB(255, 210, 90) or Color3.fromRGB(120, 255, 140))
            end
            if SPRB_FpsLogOn then
                local pl = SPRB_Phases
                local p = pl and pl[#pl]
                if p then
                    p.fn = (p.fn or 0) + 1
                    p.fs = (p.fs or 0) + fps
                    if not p.fm or fps < p.fm then p.fm = fps end
                end
                if fps < 15 then
                    low = low + 1
                    if low == 4 then SPRB_Log(string.format("FPS DUSTU: %d (%s)", math.floor(fps + 0.5), tostring(p and p.name or "?"))) end
                elseif fps > 25 then
                    low = 0
                end
            end
        end)
    end)
end
-- SPRB 45: bolge (arsa) kontrolu: bloklar yatayda arsa sinirini asiyor mu
function SPRB_ZoneHalf(myZone)
    -- arsa olculeri: INF'in de kullandigi sabit BABFT arsa boyutu (251.8 x 299), yone gore
    local hx, hz = 251.79899597168 / 2, 298.99996948242 / 2
    pcall(function()
        -- SPRB 46: arsa donuk olsa da kendi ekseninde olculer ayni (X 251.8, Z 299); yer degistirme yok
    end)
    return hx, hz
end
function SPRB_ZoneOverflow(myZone, worldCF, size, hx, hz)
    -- donus: x tasmasi, z tasmasi (arsa yerel ekseninde; 0 = icinde), merkez yerel konum
    local lc = myZone.CFrame:ToObjectSpace(worldCF)
    local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = lc:GetComponents()
    local s = size or Vector3.new(0, 0, 0)
    local ex = math.abs(r00) * s.X / 2 + math.abs(r01) * s.Y / 2 + math.abs(r02) * s.Z / 2
    local ez = math.abs(r20) * s.X / 2 + math.abs(r21) * s.Y / 2 + math.abs(r22) * s.Z / 2
    local p = lc.Position
    local ox = math.max(0, math.abs(p.X) + ex - hx)
    local oz = math.max(0, math.abs(p.Z) + ez - hz)
    return ox, oz, p, ex, ez
end
function SPRB_ZoneApply(flat, myZone)
    if not myZone or type(flat) ~= "table" then return end
    local mode = SPRB_ZONE_MODE or "push"
    local hx, hz = SPRB_ZoneHalf(myZone)
    -- 1. tur: sadece olc
    local outs, maxO = {}, 0
    local SPRB_zt = os.clock()
    for _, v in ipairs(flat) do
        if os.clock() - SPRB_zt > 0.008 then
            if coroutine.isyieldable() then task.wait() end
            SPRB_zt = os.clock()
        end
        if v.worldCF and not v.IsTwoPart then
            local okz, ox, oz, p = pcall(SPRB_ZoneOverflow, myZone, v.worldCF, v.isRegular and v.Size or nil, hx, hz)
            if okz and (ox > 0.01 or oz > 0.01) then
                local o = math.max(ox, oz)
                if o > maxO then maxO = o end
                outs[#outs + 1] = {v = v, ox = ox, oz = oz, p = p, o = o}
            end
        end
    end
    if #outs == 0 then
        SPRB_Log(string.format("bolge: butun bloklar arsanin icinde (arsa %.0f x %.0f)", hx * 2, hz * 2))
        return
    end
    if #outs > math.max(20, #flat * 0.2) then
        -- cok fazla blok tasiyor gorunuyorsa arsa olcusu/yonu yanlis olabilir: hicbir seye dokunma
        SPRB_Log(string.format("BOLGE: %d / %d blok tasiyor gorunuyor (en cok %.1f stud); arsa olcusu yanlis olabilir, hicbir blok itilmedi ya da cikarilmadi", #outs, #flat, maxO))
        return
    end
    -- 2. tur: uygula
    local nPush, nSkip, ex, drop = 0, 0, {}, {}
    for _, x in ipairs(outs) do
        local v, o, p = x.v, x.o, x.p
        local act = "birakildi"
        if mode == "push" and o <= 3 then
            local dx = x.ox > 0 and (p.X > 0 and -(x.ox + 0.01) or (x.ox + 0.01)) or 0
            local dz = x.oz > 0 and (p.Z > 0 and -(x.oz + 0.01) or (x.oz + 0.01)) or 0
            local shift = myZone.CFrame:VectorToWorldSpace(Vector3.new(dx, 0, dz))
            v.worldCF = v.worldCF + shift
            if v.skyWorldCF then v.skyWorldCF = v.skyWorldCF + shift end
            v.SPRB_pushed = o
            nPush = nPush + 1
            act = "iceri itildi"
        elseif mode ~= "off" then
            drop[v] = true
            nSkip = nSkip + 1
            act = "konmadi"
        else
            v.SPRB_outZone = o
        end
        if #ex < 25 then ex[#ex + 1] = string.format("#%s %s %.2f stud (%s)", tostring(v.ID), tostring(v.Name), o, act) end
    end
    SPRB_Log(string.format("BOLGE DISI %d blok (arsa %.0f x %.0f, en cok %.2f stud tasiyor) | mod %s | iceri itilen %d, konmayan %d | %s%s",
        #outs, hx * 2, hz * 2, maxO, mode, nPush, nSkip, table.concat(ex, " ; "), #outs > #ex and " ..." or ""))
    if nSkip > 0 then
        local keep = {}
        for _, v in ipairs(flat) do if not drop[v] then keep[#keep + 1] = v end end
        for i = #flat, 1, -1 do flat[i] = nil end
        for i, v in ipairs(keep) do flat[i] = v end
    end
end
SPRB_TRMAP = {
    ["PLAYER"] = "OYUNCU",
    ["BUILD FILES"] = "YAPI DOSYALARI",
    ["FILE NAME"] = "DOSYA ADI",
    ["OBJECTS"] = "NESNELER",
    ["ACTIONS"] = "İŞLEMLER",
    ["BUILD SCALE / OFFSET"] = "ÖLÇEK / KAYDIRMA",
    ["BUILD SPEED"] = "YAPI HIZI",
    ["EXCLUDED BLOCKS (click to toggle)"] = "HARİÇ BLOKLAR (tıkla: aç/kapat)",
    ["INF BLOCK"] = "INF BLOK",
    ["SHAPE BUILDER"] = "ŞEKİL OLUŞTURUCU",
    ["Cone Sections (d x h)"] = "Koni bölümleri (çap x yükseklik)",
    ["COLORS"] = "RENKLER",
    ["BACKGROUND"] = "ARKA PLAN",
    ["INTERFACE"] = "ARAYÜZ",
    ["BG ANIMATION"] = "ARKA PLAN ANİMASYONU",
    ["DANGER ZONE"] = "TEHLİKELİ BÖLGE",
    ["SAVE FORMAT"] = "KAYIT BİÇİMİ",
    ["TOGGLES"] = "AÇ / KAPAT",
    ["KOYMA SINIRI (ayni anda istek, 5 - 5000)"] = "KOYMA SINIRI (aynı anda istek, 5 - 5000)",
    ["ILK TUR GRUP: KAC PISTON / MOLA (sn)"] = "İLK TUR GRUP: KAÇ PİSTON / MOLA (sn)",
    ["TAM HIZLI BASMA ARALIGI (sn, ayni piston)"] = "TAM HIZLI BASMA ARALIĞI (sn, aynı piston)",
    ["TAM HIZLI EN FAZLA SURE (sn, 3 - 120)"] = "TAM HIZLI EN FAZLA SÜRE (sn, 3 - 120)",
    ["Thickness:"] = "Kalınlık:",
    ["Segments:"] = "Bölüm sayısı:",
    ["Radius:"] = "Yarıçap:",
    ["Layers:"] = "Kat:",
    ["Block Size:"] = "Blok boyutu:",
    ["Width:"] = "Genişlik:",
    ["Height:"] = "Yükseklik:",
    ["Depth:"] = "Derinlik:",
    ["W overlap:"] = "Gen. bindirme:",
    ["Tooth Len Mul:"] = "Diş uzunluk çarpanı:",
    ["Tooth H Mul:"] = "Diş yükseklik çarpanı:",
    ["Tip reduc%:"] = "Uç daralma %:",
    ["Sub dens:"] = "Alt yoğunluk:",
    ["Size:"] = "Boyut:",
    ["Sections:"] = "Bölüm:",
    ["Overlap%:"] = "Bindirme %:",
    ["Minor Segs:"] = "Küçük bölüm:",
    ["Minor Radius:"] = "Küçük yarıçap:",
    ["Major Segs:"] = "Büyük bölüm:",
    ["Major Radius:"] = "Büyük yarıçap:",
    ["Height Offset:"] = "Yükseklik kayması:",
    ["Gap:"] = "Boşluk:",
    ["Floor H:"] = "Kat yüksekliği:",
    ["Cube Size:"] = "Küp boyutu:",
    ["Bg Anim Speed:"] = "Animasyon hızı:",
    ["Bg Anim Size:"] = "Animasyon boyutu:",
    ["Bg Anim Count:"] = "Animasyon sayısı:",
    ["Base:"] = "Taban:",
    ["BUILD"] = "YAPI",
    ["SHAPE"] = "ŞEKİL",
    ["SETTINGS"] = "AYARLAR",
    ["SAVER"] = "KAYDET",
    ["UI Scale"] = "Arayüz ölçeği",
    ["GUI Transparency"] = "Arayüz saydamlığı",
    ["Preview Transparency"] = "Ön izleme saydamlığı",
    ["Sky Base Height"] = "Gökyüzü taban yüksekliği",
    ["Auto Preview"] = "Otomatik ön izleme",
    ["Show Block Counts"] = "Blok sayılarını göster",
    ["Build"] = "Kur",
    ["Stop Build"] = "Durdur",
    ["Save Build"] = "Yapıyı kaydet",
    ["Refresh File List"] = "Dosya listesini yenile",
    ["Preview"] = "Ön izleme",
    ["BUILD SHAPE"] = "ŞEKLİ KUR",
    ["Save All Settings"] = "Bütün ayarları kaydet",
    ["TERMINATE SCRIPT"] = "SCRIPT'İ KAPAT",
    ["Enter file name..."] = "Dosya adı yaz...",
    ["0 = sınırsız, saniyede blok (en fazla 3000)"] = "0=anında, 1-10=gecikme",
    ["Scale (default 1.0)"] = "Ölçek (varsayılan 1.0)",
}
function SPRB_T(s) if type(s) ~= "string" then return s end return SPRB_TRMAP[s] or s end
function SPRB_InvS(rf, ...)
    if not rf then return "error" end
    local args = table.pack(...)
    local done, ok, r1 = false, false, nil
    local ts = tick()
    task.spawn(function()
        ok, r1 = pcall(function() return rf:InvokeServer(table.unpack(args, 1, args.n)) end)
        done = true
        SPRB_Rec(SPRB_ReqKey(rf, args), tick() - ts, SPRB_ArgDesc(rf, args[1], args[2]))
        if not ok then
            SPRB_LogStats.errors = SPRB_LogStats.errors + 1
            SPRB_Log("HATA " .. SPRB_ArgDesc(rf, args[1], args[2]) .. ": " .. tostring(r1))
        end
    end)
    local t0 = tick()
    local lim = SPRB_INV_TIMEOUT or 4
    while not done do
        if stopBuild or SPRB_StopRequested then return "stop" end
        if tick() - t0 > lim then
            SPRB_LogStats.timeouts = SPRB_LogStats.timeouts + 1
            SPRB_Log("CEVAPSIZ (" .. lim .. " sn) " .. SPRB_ArgDesc(rf, args[1], args[2]))
            return "timeout"
        end
        task.wait(0.03)
    end
    return ok and "ok" or "error"
end
-- SPRB 38: son asamalarin (%95+) adim adim kaydi
function SPRB_StepEnd()
    local c = SPRB_StepCur
    SPRB_StepCur = nil
    if not c then return end
    local to = (SPRB_LogStats and SPRB_LogStats.timeouts or 0) - c.to0
    if c.n == 0 and to == 0 and tick() - c.t < 0.1 then return end   -- bos adimlari yazma
    SPRB_Log(string.format("  [adim] %s: %.1f sn | istek %d, ort %.2f sn, en uzun %.2f sn | cevapsiz %d",
        c.name, tick() - c.t, c.n, c.n > 0 and c.sum / c.n or 0, c.max, to))
end
function SPRB_StepStart(name)
    SPRB_StepEnd()
    SPRB_StepCur = {name = name, t = tick(), n = 0, sum = 0, max = 0, to0 = SPRB_LogStats and SPRB_LogStats.timeouts or 0}
end
-- SPRB: piston acildi mi? Ust parcanin pistona gore yeri degisirse acilmistir
function SPRB_PistonRel(b)
    local rel = nil
    pcall(function()
        local top = b:FindFirstChild("TopPart") or b:FindFirstChild("BlackPart")
        local pp = b:FindFirstChild("PPart")
        if top and pp then rel = pp.CFrame:PointToObjectSpace(top.Position) end
    end)
    return rel
end
SPRB_PWait = {acildi = 0, sure = 0, olculemedi = 0, sabit = 0}
-- en az 0.5 sn, piston uzamaya baslayinca devam, en fazla 3 sn (kapaliysa orijinal 3 sn)
function SPRB_WaitPiston(b, rel0)
    local lim = tonumber(SPRB_PWAIT_S) or 3
    if not (SPRB_OPT and SPRB_OPT.fastPiston) then
        task.wait(lim) SPRB_PWait.sabit = SPRB_PWait.sabit + 1 return
    end
    local t0 = tick()
    task.wait(math.min(0.5, lim))
    if SPRB_PNOWAIT then
        -- SPRB: acilmayani bekleme kapali: en az bekleme sonrasi bir kez bakilir, gerisini tekrar turu toplar
        local o = SPRB_PistonOpened(b, rel0)
        if o then SPRB_PWait.acildi = SPRB_PWait.acildi + 1 return true end
        if rel0 then SPRB_PWait.sure = SPRB_PWait.sure + 1 else SPRB_PWait.olculemedi = SPRB_PWait.olculemedi + 1 end
        return false
    end
    while tick() - t0 < lim and not stopBuild do
        if SPRB_PistonOpened(b, rel0) then SPRB_PWait.acildi = SPRB_PWait.acildi + 1 return true end
        task.wait(0.1)
    end
    if rel0 then SPRB_PWait.sure = SPRB_PWait.sure + 1 else SPRB_PWait.olculemedi = SPRB_PWait.olculemedi + 1 end
    return false
end
-- SPRB: sunucunun tuttugu acik/kapali bilgisi (SoPeRa2'nin kaydedicisi de bunu okuyor)
function SPRB_PistonForward(b)
    local f = nil
    pcall(function()
        f = b:GetAttribute("Forward")
        if f == nil and b:FindFirstChild("PPart") then f = b.PPart:GetAttribute("Forward") end
    end)
    if type(f) == "boolean" then return f end
    return nil
end
SPRB_PMethod = {forward = 0, hareket = 0, yok = 0}
SPRB_PLat = {}
-- SPRB 37: acilma gecikmesi (son basmadan kipirdamaya kadar), sadece tam hizli dongude olculur
function SPRB_PMarkOpen(pd)
    if pd and pd.SPRB_lastPress and not pd.SPRB_latDone then
        pd.SPRB_latDone = true
        SPRB_PLat[#SPRB_PLat + 1] = tick() - pd.SPRB_lastPress
    end
end
-- acildi mi? once Forward, yoksa ilk konumuna gore hareket. nil = olculemiyor
function SPRB_PistonOpened(b, rel0)
    local f = SPRB_PistonForward(b)
    if f ~= nil then SPRB_PMethod.forward = SPRB_PMethod.forward + 1 return f end
    if not rel0 then SPRB_PMethod.yok = SPRB_PMethod.yok + 1 return nil end
    local r = SPRB_PistonRel(b)
    if not r then SPRB_PMethod.yok = SPRB_PMethod.yok + 1 return nil end
    SPRB_PMethod.hareket = SPRB_PMethod.hareket + 1
    return (r - rel0).Magnitude > 0.2
end

-- E) saydamligi zaten istenen degerde olan bloga istek gitmesin
function SPRB_NeedTransp(b, t)
    if not b then return false end
    local cur
    pcall(function()
        cur = b:GetAttribute("Transparency")
        if cur == nil then
            local m = b:FindFirstChild("TransparencyModifier", true)
            if m and m:IsA("NumberValue") then cur = m.Value end
        end
        if cur == nil and b.Name:sub(-5) == "Block" and b:FindFirstChild("PPart") then
            cur = b.PPart.Transparency
        end
    end)
    if type(cur) == "number" then return math.abs(cur - t) > 0.004 end
    return t > 0.004   -- yeni konan blok zaten opak gelir
end

local function firePropertyRF(propRF, ...)
    if not propRF then return false end
    local args = {...}
    local SPRB_cn = math.clamp(math.floor(tonumber(SPRB_ChunkN) or 2000), 200, 50000)
    if type(args[2]) == "table" and #args[2] > SPRB_cn and args[1] ~= "Transparency" then   -- SPRB 49: saydamlik bolunmez (eski surum)
        -- SPRB 47: buyuk listeler 2000'erlik isteklere bolunur (sunucudan toplu degisiklik gelip donmasin)
        local big = args[2]
        task.spawn(function()
            for s = 1, #big, SPRB_cn do
                local part = {}
                for k = s, math.min(s + SPRB_cn - 1, #big) do part[#part + 1] = big[k] end
                local a2 = {}
                for k, x in ipairs(args) do a2[k] = x end
                a2[2] = part
                firePropertyRF(propRF, table.unpack(a2))
                task.wait(0.1)
            end
        end)
        return true
    end
    task.spawn(function()
        local ts = tick()
        local ok, e = pcall(function() propRF:InvokeServer(unpack(args)) end)
        args.n = #args
        SPRB_Rec(SPRB_ReqKey(propRF, args), tick() - ts, SPRB_ArgDesc(propRF, args[1], args[2]))
        if not ok then
            SPRB_LogStats.errors = SPRB_LogStats.errors + 1
            SPRB_Log("HATA " .. SPRB_ArgDesc(propRF, args[1]) .. ": " .. tostring(e))
        end
    end)
    return true
end

local function activateButtonBlock(buttonBlock, pistonBlock)
    if not buttonBlock then return false end
    local inputLocalScript = ReplicatedStorage:FindFirstChild("InputLocalScript")
    if not inputLocalScript then return false end
    local queueRF = inputLocalScript:FindFirstChild("QueueBlocksRequest")
    if not queueRF then return false end
    local currentChar = LocalPlayer.Character or Character
    if not currentChar then return false end
    local args = {
        {
            pistonBlock or buttonBlock,
            true,
            false,
            buttonBlock,
            currentChar,
            true,
            false,
            true,
            true,
            false
        }
    }
    return pcall(function()
        queueRF:FireServer(args)
    end)
end

local function activatePistonViaQueue(pistonBlock, buttonBlock)
    if not pistonBlock then return false end
    local currentChar = LocalPlayer.Character or Character
    if not currentChar then return false end
    local inputLocalScript = ReplicatedStorage:FindFirstChild("InputLocalScript")
    if not inputLocalScript then return false end
    local queueRF = inputLocalScript:FindFirstChild("QueueBlocksRequest")
    if not queueRF then return false end
    local args = {
        {
            pistonBlock,
            true,
            false,
            buttonBlock or false,
            currentChar,
            true,
            false,
            true,
            true,
            false
        }
    }
    return pcall(function()
        queueRF:FireServer(args)
    end)
end

local function getPropertiesRF()
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local propTool = (Character and Character:FindFirstChild("PropertiesTool")) or (backpack and backpack:FindFirstChild("PropertiesTool"))
    if not propTool then
        equipAllTools()
        propTool = (Character and Character:FindFirstChild("PropertiesTool")) or (backpack and backpack:FindFirstChild("PropertiesTool"))
    end
    return propTool and propTool:FindFirstChild("SetPropertieRF")
end

local function getEntrySizeVector(v)
    if not v then return nil end
    local raw = v.Size or v.size
    if typeof(raw) == "Vector3" then return raw end
    if type(raw) == "table" then
        return Vector3.new(tonumber(raw[1]) or 0, tonumber(raw[2]) or 0, tonumber(raw[3]) or 0)
    end
    if type(raw) == "string" then
        local nums = parseNums(raw)
        if #nums >= 3 then return Vector3.new(nums[1], nums[2], nums[3]) end
    end
    return nil
end

local function shouldLegacySwitch(entry)
    if not entry or not entry.block or not entry.v or entry.block.Name ~= "Switch" then return false end
    local bv = entry.v.BoolValues
    if bv and bv.Legacy == false then return false end
    return true
end

local function applyLegacySwitches(styledList, propRF)
    propRF = propRF or getPropertiesRF()
    if not propRF then return 0 end
    local targets = {}
    for _, entry in ipairs(styledList or {}) do
        if shouldLegacySwitch(entry) then
            targets[#targets + 1] = entry.block
        end
    end
    if #targets == 0 then return 0 end
    for i = 1, #targets, 40 do
        local chunk = {}
        for j = i, math.min(i + 39, #targets) do chunk[#chunk + 1] = targets[j] end
        pcall(function() propRF:InvokeServer("Legacy", chunk) end)
        task.wait(0.05)
    end
    return #targets
end

local function applyBoolValues(b, boolVals, propRF)
    if not boolVals or not b or type(boolVals) ~= "table" then return end
    for propName, propVal in pairs(boolVals) do
        if BLOCKED_PROPS[propName] then continue end
        local desired = propVal == true
        local currentValue = nil
        pcall(function()
            for _, target in ipairs({b, b.PPart}) do
                if target then
                    local pv = target:FindFirstChild(propName) or target:FindFirstChild(propName, true)
                    if pv and pv:IsA("BoolValue") then
                        if currentValue == nil then currentValue = pv.Value end
                    end
                end
            end
        end)
        local needToggle = false
        if currentValue == nil then
            needToggle = desired
        else
            needToggle = currentValue ~= desired
        end
        if propRF and needToggle then
            firePropertyRF(propRF, propName, {b})
        end
    end
end

local TRANSPARENCY_STEPS = {0, 0.25, 0.5, 0.75, 1}

local function getTransparencyStepIndex(value)
    local bestIndex = 1
    local bestDiff = math.huge
    for i, stepValue in ipairs(TRANSPARENCY_STEPS) do
        local diff = math.abs((tonumber(value) or 0) - stepValue)
        if diff < bestDiff then
            bestDiff = diff
            bestIndex = i
        end
    end
    return bestIndex
end

local function setBlockProperties(b, v, propRF, skipTransp)
    if not b or not b:FindFirstChild("PPart") then return end
    if not propRF then
        equipAllTools()
        local propTool = Character:FindFirstChild("PropertiesTool")
        propRF = propTool and propTool:FindFirstChild("SetPropertieRF")
        if not propRF then return end
    end
    if v.Transparency ~= nil and not skipTransp then
        local transparency = tonumber(v.Transparency)
        if transparency then
            transparency = math.clamp(transparency, 0, 1)
            if propRF then
                firePropertyRF(propRF, "Transparency", {b}, tostring(math.floor(transparency * 100 + 0.5)))
            end
        end
    end
    if v.CanCollide ~= nil and not isSpecialPropBlock(b.Name) then
        if propRF and b.PPart.CanCollide ~= (v.CanCollide == true) then firePropertyRF(propRF, "Collision", {b}) end
    end

    if v.ShowShadow ~= nil then
        if propRF and b.PPart.CastShadow ~= (v.ShowShadow == true) then firePropertyRF(propRF, "Cast shadow", {b}) end
    end
    applyBoolValues(b, v.BoolValues, propRF)
    applyNumberValues(b, v.NumberValues, propRF)
end


local function isSpecialPropBlock(name)
    return name == "Piston" or name == "Hinge" or name == "Bar" or name == "Rope" or name == "Spring"
end


local function isMoveWeldBlock(name)
    return name == "Piston" or name == "Hinge"
end


local function isRotateConstraintBlock(name)
    return name == "Bar" or name == "Rope" or name == "Spring"
end

local function pasteBuild(buildData, statusCb)
    if not buildData or isBuilding then return false end
    isBuilding = true
    stopBuild = false
    if SPRB_StopRequested then stopBuild = true end

    local teamLeaderName = nil
    local isTeamLeader = false
    pcall(function()
        local myTeam = LocalPlayer.Team
        if myTeam then
            local tlObj = myTeam:FindFirstChild("TeamLeader")
            if tlObj then
                teamLeaderName = tlObj.Value and tostring(tlObj.Value) or tostring(tlObj.Value)
                if not teamLeaderName or teamLeaderName == "" then
                    pcall(function()
                        teamLeaderName = tlObj.Value.Name
                    end)
                end
                isTeamLeader = (teamLeaderName == LocalPlayer.Name)
            end
        end
    end)
    shareBlocksOriginal = false
    pcall(function()
        local settingsFolder = LocalPlayer:FindFirstChild("Settings")
        if settingsFolder then
            local sbVal = settingsFolder:FindFirstChild("ShareBlocks")
            if sbVal then
                shareBlocksOriginal = (sbVal.Value == true)
            end
        end
    end)
    local shareBlocks = shareBlocksOriginal
    pcall(function()
        local settingsFolder = LocalPlayer:FindFirstChild("Settings")
        if settingsFolder then
            local sbVal = settingsFolder:FindFirstChild("ShareBlocks")
            if sbVal then
                shareBlocks = (sbVal.Value == true)
            end
        end
    end)
    if isTeamLeader and not shareBlocks then
        shareBlocks = true
        pcall(function()
            local settingsFolder = LocalPlayer:FindFirstChild("Settings")
            if not settingsFolder then
                settingsFolder = Instance.new("Folder")
                settingsFolder.Name = "Settings"
                settingsFolder.Parent = LocalPlayer
            end
            local sbVal = settingsFolder:FindFirstChild("ShareBlocks")
            if not sbVal then
                sbVal = Instance.new("BoolValue")
                sbVal.Name = "ShareBlocks"
                sbVal.Parent = settingsFolder
            end
            sbVal.Value = true
        end)
    end
    local buildTargetName = LocalPlayer.Name
    if not isTeamLeader and shareBlocks and teamLeaderName then
        buildTargetName = teamLeaderName
    end

    buildStartTime = tick()

    local myZone = getPlayerZone(LocalPlayer)
    if not myZone then isBuilding = false ; return false end

    local flat = buildDataToFlat(buildData, myZone)
    local total = #flat
    buildTotalBlocks = total
    if total == 0 then isBuilding = false ; return false end

    local folder = BlocksFolder:FindFirstChild(buildTargetName)
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = buildTargetName
        folder.Parent = BlocksFolder
    end

    if SPRB_VerifyOnly then
        -- SPRB 50: arsadaki yapiyi dosyayla karsilastir (hicbir istek gonderilmez)
        local tsv = tick()
        local say = function(m, p) pcall(statusCb, m, p) end
        say("Arsa doğrulama: eşleştiriliyor...", 10)
        local kids = folder:GetChildren()
        local function posOf(b)
            local pp = b:FindFirstChild("PPart")
            if pp then return pp.Position end
            local ok, pv = pcall(function() return b:GetPivot().Position end)
            return ok and pv or nil
        end
        local grid, yc = {}, os.clock()
        for _, b in ipairs(kids) do
            local p = posOf(b)
            if p then
                local k = b.Name .. "|" .. math.floor(p.X / 4) .. "|" .. math.floor(p.Y / 4) .. "|" .. math.floor(p.Z / 4)
                grid[k] = grid[k] or {}
                local pp = b:FindFirstChild("PPart")
                table.insert(grid[k], {b = b, p = p, cf = pp and pp.CFrame, sz = pp and pp.Size})
            end
            if os.clock() - yc > 0.008 then task.wait() yc = os.clock() end
        end
        local used, list, rest = {}, {}, {}
        local badF, outZ = 0, 0
        -- ayni yerde ust uste bloklar olabilir: konum + boyut + donus birlikte puanlanir
        local function cands(v, tp, fn)
            local wcf = v.worldCF
            local wsz = (typeof(v.Size) == "Vector3") and v.Size or nil
            local cx, cy, cz = math.floor(tp.X / 4), math.floor(tp.Y / 4), math.floor(tp.Z / 4)
            for dx = -1, 1 do for dy = -1, 1 do for dz = -1, 1 do
                local cell = grid[v.Name .. "|" .. (cx + dx) .. "|" .. (cy + dy) .. "|" .. (cz + dz)]
                if cell then
                    for _, c in ipairs(cell) do
                        if not used[c.b] then
                            local d = (c.p - tp).Magnitude
                            if d < 3 then
                                local sc = d
                                if wsz and c.sz then sc = sc + (c.sz - wsz).Magnitude end
                                if c.cf then sc = sc + (1 - c.cf.LookVector:Dot(wcf.LookVector)) + (1 - c.cf.UpVector:Dot(wcf.UpVector)) end
                                fn(c, sc)
                            end
                        end
                    end
                end
            end end end
        end
        -- 1. tur: tam oturan bloklar (puan < 0.05) dogrudan eslesir
        local restA = {}
        for _, v in ipairs(flat) do
            local tp = v.worldCF and v.worldCF.Position
            if not tp then
            elseif math.abs(tp.X) > 50000 or math.abs(tp.Y) > 50000 or math.abs(tp.Z) > 50000 then
                badF = badF + 1
            else
                local best, bd = nil, 0.05
                cands(v, tp, function(c, sc) if sc < bd then best, bd = c, sc end end)
                if best then
                    used[best.b] = true
                    list[#list + 1] = {block = best.b, v = v, worldCF = v.worldCF}
                else
                    restA[#restA + 1] = v
                end
            end
            if os.clock() - yc > 0.008 then task.wait() yc = os.clock() end
        end
        -- 2. tur: kalanlar, en iyi puandan baslayarak (3 stud icinde)
        local pairsL = {}
        for i, v in ipairs(restA) do
            cands(v, v.worldCF.Position, function(c, sc) pairsL[#pairsL + 1] = {i, c, sc} end)
            if os.clock() - yc > 0.008 then task.wait() yc = os.clock() end
        end
        table.sort(pairsL, function(a, b) return a[3] < b[3] end)
        local doneA = {}
        for _, pr in ipairs(pairsL) do
            if not doneA[pr[1]] and not used[pr[2].b] then
                doneA[pr[1]] = true
                used[pr[2].b] = true
                local v = restA[pr[1]]
                list[#list + 1] = {block = pr[2].b, v = v, worldCF = v.worldCF}
            end
        end
        for i, v in ipairs(restA) do if not doneA[i] then rest[#rest + 1] = v end end
        -- ikinci tur: kalanlar 30 stud'a kadar ayni turden en yakin bosta blokla (pivot dahil)
        local far = 0
        if #rest > 0 and #rest <= 5000 then
            local byName = {}
            for _, b in ipairs(kids) do
                if not used[b] then byName[b.Name] = byName[b.Name] or {} table.insert(byName[b.Name], b) end
            end
            local rest2 = {}
            for _, v in ipairs(rest) do
                local tp = v.worldCF.Position
                local best, bd = nil, 30
                for _, b in ipairs(byName[v.Name] or {}) do
                    if not used[b] then
                        local p = posOf(b)
                        local d = p and (p - tp).Magnitude or math.huge
                        pcall(function() local d2 = (b:GetPivot().Position - tp).Magnitude if d2 < d then d = d2 end end)
                        if d < bd then best, bd = b, d end
                    end
                end
                if best then
                    used[best] = true
                    far = far + 1
                    list[#list + 1] = {block = best, v = v, worldCF = v.worldCF}
                else
                    rest2[#rest2 + 1] = v
                end
                if os.clock() - yc > 0.008 then task.wait() yc = os.clock() end
            end
            rest = rest2
        end
        local missBy, missL = {}, {}
        for _, v in ipairs(rest) do
            if v.SPRB_outZone then outZ = outZ + 1 end
            missBy[v.Name] = (missBy[v.Name] or 0) + 1
            if #missL < 25 then
                local tp = v.worldCF.Position
                missL[#missL + 1] = string.format("#%s %s %.1f/%.1f/%.1f%s", tostring(v.ID), v.Name, tp.X, tp.Y, tp.Z, v.SPRB_outZone and " (arsa disi)" or "")
            end
        end
        local extraBy, extra = {}, 0
        for _, b in ipairs(kids) do
            if not used[b] then extra = extra + 1 extraBy[b.Name] = (extraBy[b.Name] or 0) + 1 end
        end
        local function fmtBy(t)
            local a = {}
            for k, n in pairs(t) do a[#a + 1] = {k, n} end
            table.sort(a, function(x, y) return x[2] > y[2] end)
            local s = {}
            for i = 1, math.min(#a, 15) do s[#s + 1] = a[i][1] .. "=" .. a[i][2] end
            return table.concat(s, " ")
        end
        SPRB_Log(string.format("ARSA DOGRULAMA: dosya %d blok | arsada %d blok | eslesen %d (%d tanesi 3-30 stud uzakta bulundu) | eksik %d (%d arsa disi) | dosyada konumu bozuk %d | dosyada olmayan fazla blok %d",
            total, #kids, #list, far, #rest, outZ, badF, extra))
        if #rest > 0 then
            SPRB_Log("ARSA DOGRULAMA eksik (ture gore): " .. fmtBy(missBy))
            SPRB_Log("ARSA DOGRULAMA eksik ilk " .. #missL .. ": " .. table.concat(missL, " ; "))
        end
        if extra > 0 then SPRB_Log("ARSA DOGRULAMA fazla (ture gore): " .. fmtBy(extraBy)) end
        say("Arsa doğrulama: " .. #list .. " blok ölçülüyor...", 50)
        local okv, ev = pcall(SPRB_VerifyBuild, list, total, function(m) say(m, 80) end)
        if not okv then SPRB_Log("DOGRULAMA HATASI: " .. tostring(ev)) end
        SPRB_Log(string.format("ARSA DOGRULAMA bitti: %.1f sn", tick() - tsv))
        say(string.format("Arsa doğrulama bitti: eşleşen %d, eksik %d, fazla %d (SPRB_log.txt)", #list, #rest, extra), 100)
        isBuilding = false
        return true, nil
    end

    equipAllTools()
    local placeTool = Character:FindFirstChild("BuildingTool")
    local scaleTool = Character:FindFirstChild("ScalingTool")
    local paintTool = Character:FindFirstChild("PaintingTool")
    local deleteTool = Character:FindFirstChild("DeleteTool") or Character:FindFirstChild("DeletingTool")
    local bindTool = Character:FindFirstChild("BindTool")

    local SPRB_lastPhase = nil
    SPRB_DeferPaint, SPRB_PaintLive = nil, 0
    SPRB_TDone = setmetatable({}, {__mode = "k"})
    SPRB_Pending = 0
    SPRB_PWait = {acildi = 0, sure = 0, olculemedi = 0, sabit = 0}
    -- SPRB G: blok sayaci (her 0.15 sn'de butun listeyi cikarmak yerine)
    if SPRB_FolderConns then for _, c in ipairs(SPRB_FolderConns) do pcall(function() c:Disconnect() end) end end
    SPRB_FolderConns, SPRB_FolderN = {}, nil
    pcall(function()
        SPRB_FolderN = #folder:GetChildren()
        SPRB_FolderConns[1] = folder.ChildAdded:Connect(function() SPRB_FolderN = (SPRB_FolderN or 0) + 1 end)
        SPRB_FolderConns[2] = folder.ChildRemoved:Connect(function() SPRB_FolderN = math.max(0, (SPRB_FolderN or 1) - 1) end)
    end)
    local function updProg(msg, pct, quiet)
        if tonumber(pct) and tonumber(pct) < 100 then
            -- SPRB 37: ilerleme geri gitmez
            if tonumber(pct) < (SPRB_ProgMax or 0) then pct = SPRB_ProgMax else SPRB_ProgMax = tonumber(pct) end
        end
        if tonumber(pct) and tonumber(pct) >= 95 and tonumber(pct) < 100 and type(msg) == "string" then
            msg = "Finishing: " .. msg
        end
        local ph = tostring(msg or ""):gsub("%d+", "#")
        if not quiet and ph ~= SPRB_lastPhase then
            SPRB_lastPhase = ph
            SPRB_PhaseMark(ph)
            if tonumber(pct) and tonumber(pct) >= 95 and tonumber(pct) < 100 then
                SPRB_StepStart(tostring(ph):gsub("^Finishing: ", ""))
            else
                SPRB_StepEnd()
            end
            SPRB_Log(string.format("%3d%%  %s", math.floor(tonumber(pct) or 0), tostring(msg)))
            SPRB_LogFlush()
        end
        if statusCb then statusCb(msg, pct) end
        local safePct = math.clamp(tonumber(pct) or 0, 0, 100)
        local pctInt = math.floor(safePct + 0.5)
        if StatusLabelRef then
            StatusLabelRef.Text = "  " .. tostring(msg or "")
        end
        if ProgressBarFillRef then
            TweenService:Create(ProgressBarFillRef, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(safePct / 100, 0, 1, 0)}):Play()
        end
        if DupePercentLabelRef then
            DupePercentLabelRef.Text = pctInt .. "%"
        end
        if DupeInfoLabelRef then
            local remaining = math.max(0, math.floor(buildTotalBlocks * (100 - safePct) / 100))
            local elapsed = buildStartTime > 0 and (tick() - buildStartTime) or 0
            local etaStr = ""
            if safePct > 2 and elapsed > 1 then
                local totalEst = elapsed / (safePct / 100)
                local eta = math.max(0, totalEst - elapsed)
                if eta >= 60 then
                    etaStr = string.format(" | ETA %dm %ds", math.floor(eta/60), math.floor(eta % 60))
                else
                    etaStr = string.format(" | ETA %ds", math.floor(eta))
                end
            end
            DupeInfoLabelRef.Text = "  " .. tostring(msg or "") .. "  |  " .. remaining .. " left" .. etaStr
        end
        if InfProgressLabelRef and InfProgressFillRef then
            local isInf = tostring(msg or ""):sub(1, 3) == "INF"
            InfProgressLabelRef.Visible = isInf
            InfProgressFillRef.Parent.Visible = isInf
            if isInf then
                InfProgressLabelRef.Text = string.format("INF %d%%", pctInt)
                TweenService:Create(InfProgressFillRef, TweenInfo.new(0.08), {Size = UDim2.new(safePct / 100, 0, 1, 0)}):Play()
            end
        end
    end

    local function waitForN(minN, maxWait)
        local t0 = tick()
        local lastN, sameFor = 0, 0
        local stableNeed = minN > 200 and 0.4 or 0.6
        repeat
            task.wait(0.15)
            local n
            if SPRB_OPT.count and SPRB_FolderN then n = SPRB_FolderN else n = #folder:GetChildren() end
            if n == lastN then sameFor = sameFor + 0.15 else sameFor = 0 end
            lastN = n
            if tick() - (SPRB_wfnShow or 0) > 0.5 then
                SPRB_wfnShow = tick()
                if StatusLabelRef then StatusLabelRef.Text = "  Waiting for blocks... " .. n .. " / " .. minN end
            end
        until (lastN >= minN and sameFor >= stableNeed) or tick()-t0 > maxWait or stopBuild
        return lastN
    end

    local function findNearest(name, skyPos, list, used)
        local best, bestD = nil, math.huge
        for _, b in ipairs(list) do
            if b and b.Parent and not used[b] and b.Name == name then
                local ppart = b:FindFirstChild("PPart")
                if ppart and ppart.Parent then
                    local d = (ppart.Position - skyPos).Magnitude
                    if d < bestD then bestD = d ; best = b end
                end
            end
        end
        if best then used[best] = true end
        return best
    end

    local placeRF = placeTool and placeTool:FindFirstChild("RF")
    local scaleRF = scaleTool and scaleTool:FindFirstChild("RF")

    local function forceAnchorBlocks(baseList)
        if not propertiesRF then return end
        local needAnchor = {}
        for _, b in ipairs(baseList) do
            if b and b:FindFirstChild("PPart") and not b.PPart.Anchored then
                needAnchor[#needAnchor+1] = b
            end
        end
        if #needAnchor > 0 then
            local batchSize = 50
            for i = 1, #needAnchor, batchSize do
                local batch = {}
                for j = i, math.min(i + batchSize - 1, #needAnchor) do
                    batch[#batch+1] = needAnchor[j]
                end
                pcall(function() SPRB_Inv(propertiesRF, "Anchored", batch) end)
                if i + batchSize <= #needAnchor then task.wait(0.03) end
            end
        end
    end
    local paintRF = (paintTool and paintTool:FindFirstChild("RF"))
        or (LocalPlayer.Backpack:FindFirstChild("PaintingTool") and LocalPlayer.Backpack.PaintingTool:FindFirstChild("RF"))
    local deleteRF = deleteTool and deleteTool:FindFirstChild("RF")
    local propertiesTool = Character:FindFirstChild("PropertiesTool")
    local propertiesRF = propertiesTool and propertiesTool:FindFirstChild("SetPropertieRF")
    local bindRF = bindTool and bindTool:FindFirstChild("RF")
    local placedById = {}
    SPRB_FileBindRows = nil
    pcall(SPRB_LogBuildSummary, buildData)
    if (SPRB_FileBindRows or 0) == 0 then
        SPRB_Log("baglanti bicimi: baglanti yok")
    elseif SPRB_LastBindFormat and SPRB_LastBindRows == SPRB_FileBindRows then
        SPRB_Log("baglanti bicimi: " .. tostring(SPRB_LastBindFormat))
    else
        SPRB_Log("baglanti bicimi: " .. tostring(SPRB_FileBindRows) .. " satir (dosya zaten SoPeRa bicimi)")
    end
    SPRB_Log(string.format("aletler: place=%s scale=%s paint=%s prop=%s bind=%s delete=%s | blok %d",
        tostring(placeRF ~= nil), tostring(scaleRF ~= nil), tostring(paintRF ~= nil),
        tostring(propertiesRF ~= nil), tostring(bindRF ~= nil), tostring(deleteRF ~= nil), tonumber(total) or -1))

    local function fireScale(b, sz, cf)
        if not scaleRF or not b then return end
        SPRB_Pending = SPRB_Pending + 1
        SPRB_ReqSt[b] = "cevap bekliyor"
        task.spawn(function()
            local ts = tick()
            local okq = pcall(function() scaleRF:InvokeServer(b, sz, cf) end)
            SPRB_ReqSt[b] = okq and "tamam" or "hata"
            SPRB_Pending = SPRB_Pending - 1
            SPRB_Rec("ScalingTool", tick() - ts, "ScalingTool(" .. tostring(b and b.Name) .. ")")
        end)
    end

    local function fastPlace(v)
        if not placeRF then return end
        -- SPRB 39: ayni anda en fazla SPRB_PlaceLim koyma istegi (10 sn'den eski istek yer tutmaz)
        if SPRB_OPT and SPRB_OPT.placeLimit ~= false and SPRB_ORDER ~= "toplu" then   -- SPRB 50: toplu sirada sinir yok
            local tw = tick()
            while (SPRB_PlaceIn or 0) >= (SPRB_PlaceLim or 40) and not stopBuild do
                SPRB_PlaceWaited = (SPRB_PlaceWaited or 0) + 1
                task.wait(0.03)
                if tick() - tw > 0.5 then
                    tw = tick()
                    -- 10 sn'den eski cevapsiz istekler yer tutmasin
                    for tok in pairs(SPRB_PlaceLive or {}) do
                        if tick() - tok.t > 10 then tok.rel() end
                    end
                end
            end
        end
        SPRB_PlaceIn = (SPRB_PlaceIn or 0) + 1
        SPRB_PlaceSent = (SPRB_PlaceSent or 0) + 1
        v.SPRB_placeSt = "pending"
        SPRB_PlaceLive = SPRB_PlaceLive or {}
        local tok = {t = tick()}
        local released = false
        local function release()
            if released then return end
            released = true
            SPRB_PlaceLive[tok] = nil
            SPRB_PlaceIn = math.max(0, (SPRB_PlaceIn or 1) - 1)
        end
        tok.rel = release
        SPRB_PlaceLive[tok] = true
        task.spawn(function()
            local ts = tick()
            local SPRB_res
            local SPRB_okp, SPRB_err = pcall(function()
                if v.IsTwoPart and v.SecondaryWorldCF then
                    SPRB_res = placeRF:InvokeServer(
                        v.Name, getBlockID(v.Name), v.Relative,
                        v.Relative.CFrame:ToObjectSpace(v.skyWorldCF),
                        true,
                        v.SecondaryWorldCF,
                        v.skyWorldCF
                    )
                elseif SPRB_UNDER_MODE == "rand" and v.isRegular then
                    -- SPRB 51: diger oto build bicimi: goreli parca yok, dunya CFrame'i 6. arguman
                    SPRB_res = placeRF:InvokeServer(v.Name, getBlockID(v.Name), nil, nil, true, v.skyWorldCF, nil, false)
                else
                    SPRB_res = placeRF:InvokeServer(
                        v.Name, getBlockID(v.Name), v.Relative,
                        v.Relative.CFrame:ToObjectSpace(v.skyWorldCF),
                        true
                    )
                end
            end)
            local dt = tick() - ts
            release()
            v.SPRB_placeSt = SPRB_okp and "ok" or "err"
            pcall(SPRB_PlaceResult, v, SPRB_okp, SPRB_okp and SPRB_res or SPRB_err, dt)
            SPRB_Rec("BuildingTool", dt, "BuildingTool(" .. tostring(v.Name) .. ")")
        end)
    end

    local function fastRescale(b, cf, sz)
        if not b or not b:FindFirstChild("PPart") then return false end
        pcall(function()
            if not SPRB_NoLocal() then b.PPart.Size = sz end
            if not SPRB_NoLocal() then b.PPart.CFrame = cf end
        end)
        if scaleRF then
            fireScale(b, sz, cf)
            return true
        end
        return false
    end

    local function batchPaintSync(pairs_list, SPRB_cnO, SPRB_gap)
        if not paintRF or #pairs_list == 0 then return end
        local SPRB_cnX = SPRB_cnO or math.clamp(math.floor(tonumber(SPRB_ChunkN) or 2000), 200, 50000)
        SPRB_PaintLive = (SPRB_PaintLive or 0) + math.ceil(#pairs_list / SPRB_cnX)
        task.spawn(function()
            -- SPRB 47: 2000'erlik parcalar, aralarinda kisa bekleme (SPRB 51: toplu sirada tek istek)
            local SPRB_cn = SPRB_cnX
            for s = 1, #pairs_list, SPRB_cn do
                local part = {}
                for k = s, math.min(s + SPRB_cn - 1, #pairs_list) do part[#part + 1] = pairs_list[k] end
                task.spawn(function()
                    local ts = tick()
                    pcall(function() paintRF:InvokeServer(part) end)
                    SPRB_PaintLive = math.max(0, (SPRB_PaintLive or 1) - 1)
                    SPRB_Rec("PaintingTool", tick() - ts, "PaintingTool({" .. #part .. "})")
                end)
                task.wait(SPRB_gap or 0.1)
            end
            task.wait(0.5)
            for _, pair in ipairs(pairs_list) do
                local b = pair[1]
                local col = pair[2]
                if b and b.Parent and col then
                    local c3 = strCol(tostring(col))
                    pcall(function()
                        for _, desc in ipairs(b:GetDescendants()) do
                            if desc:IsA("Decal") then
                                desc.Color3 = c3
                            end
                        end
                    end)
                end
            end
        end)
    end

    -- SPRB: blok olmayan parcalarin boyasi (bloklarin boyasini etkilemesin diye ayri istek)
    local function SPRB_PaintParts(list, label)
        if not paintRF or #list == 0 then return end
        local cnt = {}
        for _, p in ipairs(list) do local n = p[1].Name cnt[n] = (cnt[n] or 0) + 1 end
        local tl = {}
        for n, c in pairs(cnt) do tl[#tl + 1] = n .. "=" .. c end
        table.sort(tl)
        SPRB_Log("boya (" .. label .. "): " .. #list .. " parca  " .. table.concat(tl, " "))
        task.spawn(function()
            local ts = tick()
            local ok, e = pcall(function() paintRF:InvokeServer(list) end)
            SPRB_Rec("PaintingTool:parca", tick() - ts, "PaintingTool(parca {" .. #list .. "})")
            if ok then return end
            SPRB_Log("boya (parca) hata, ture gore tekrar: " .. tostring(e))
            local byType = {}
            for _, p in ipairs(list) do
                local n = p[1].Name
                byType[n] = byType[n] or {}
                table.insert(byType[n], p)
            end
            for n, l in pairs(byType) do
                local ok2, e2 = pcall(function() paintRF:InvokeServer(l) end)
                if not ok2 then
                    SPRB_LogStats.errors = SPRB_LogStats.errors + 1
                    SPRB_Log("BOYANAMADI: " .. n .. " x" .. #l .. ": " .. tostring(e2))
                end
            end
        end)
    end

    local function fastMove(b, cf)
        if not b or not b:FindFirstChild("PPart") then return end
        pcall(function() if not SPRB_NoLocal() then b.PPart.CFrame = cf end end)
        if scaleRF then
            fireScale(b, b.PPart.Size, cf)
        end
    end

        local PLACE_BATCH = 60
    local STYLE_BATCH = 90
    local MOVE_BATCH = 90

    local function runPlacePhase(subset, label, p0, p1)
            local BATCH = 60
            SPRB_PlaceT0, SPRB_PlaceTLast = tick(), nil
            local SPRB_rate = math.clamp(tonumber(Settings.buildSpeed) or 0, 0, 3000)
            local SPRB_rt0 = tick()
            local SPRB_tp = tick()
            for i = 1, #subset do
                    if stopBuild then break end
                    fastPlace(subset[i])
                    if tick() - SPRB_tp >= 0.25 then
                        SPRB_tp = tick()
                        updProg(label .. i .. "/" .. #subset, p0 + (p1 - p0) * i / #subset, true)
                    end

                    if SPRB_rate > 0 then
                        -- saniyede en fazla SPRB_rate blok
                        while i > SPRB_rate * (tick() - SPRB_rt0) and not stopBuild do task.wait() end
                    elseif i % ((SPRB_ORDER == "toplu") and 400 or BATCH) == 0 then
                        task.wait()   -- SPRB: Stop tiklamasi islenebilsin (60 blokta 1 kare)
                    end
            end
            updProg(label .. #subset .. " placed", p1)
    end

    local function runStylePhase(subset, baseList, used, p0, p1)
                local regularStyled = {}
                local funcStyled = {}
                local paintQueue = {}
                local unmatched = {}

                local nameGroups = {}
                for _, blk in ipairs(baseList) do
                        if blk and blk.Parent and blk.Name then
                                nameGroups[blk.Name] = nameGroups[blk.Name] or {}
                                table.insert(nameGroups[blk.Name], blk)
                        end
                end
                local nameIdx = {}
                -- SPRB 47: aninda (konuma gore) eslesen bloklar bu dosya bloguna ayrilir
                local SPRB_ib, SPRB_nIb = {}, 0
                if SPRB_InstB then
                        local SPRB_ry = os.clock()
                        for _, v in ipairs(subset) do
                                if os.clock() - SPRB_ry > 0.008 then task.wait() SPRB_ry = os.clock() end
                                local ib = SPRB_InstB[v]
                                if ib and ib.Parent and not used[ib] and ib:FindFirstChild("PPart") then
                                        used[ib] = true
                                        SPRB_ib[v] = ib
                                        SPRB_nIb = SPRB_nIb + 1
                                end
                        end
                        if SPRB_nIb > 0 then SPRB_Log("eslestirme: " .. SPRB_nIb .. " / " .. #subset .. " blok konumuna gore (anindan)") end
                end
                do
                        -- konum izgarasi: gelen bloklar kendi gokyuzu konumundaki dosya bloguna baglanir
                        local grid, nPos = {}, 0
                        local function key(n, p) return n .. "|" .. math.floor(p.X / 4) .. "|" .. math.floor(p.Y / 4) .. "|" .. math.floor(p.Z / 4) end
                        for _, blk in ipairs(baseList) do
                                if blk and blk.Parent and not used[blk] then
                                        local pp = blk:FindFirstChild("PPart")
                                        if pp then
                                                local k = key(blk.Name, pp.Position)
                                                grid[k] = grid[k] or {}
                                                table.insert(grid[k], blk)
                                        end
                                end
                        end
                        for _, v in ipairs(subset) do
                                if not SPRB_ib[v] and v.skyWorldCF then
                                        local p = v.skyWorldCF.Position
                                        local cx, cy, cz = math.floor(p.X / 4), math.floor(p.Y / 4), math.floor(p.Z / 4)
                                        local best, bd = nil, 1.0
                                        for dx = -1, 1 do for dy = -1, 1 do for dz = -1, 1 do
                                                local cell = grid[v.Name .. "|" .. (cx + dx) .. "|" .. (cy + dy) .. "|" .. (cz + dz)]
                                                if cell then
                                                        for _, c in ipairs(cell) do
                                                                if not used[c] and c.Parent then
                                                                        local d = (c.PPart.Position - p).Magnitude
                                                                        if d < bd then best, bd = c, d end
                                                                end
                                                        end
                                                end
                                        end end end
                                        if best then
                                                used[best] = true
                                                SPRB_ib[v] = best
                                                nPos = nPos + 1
                                        end
                                end
                        end
                        if nPos > 0 then SPRB_Log("eslestirme: " .. nPos .. " / " .. #subset .. " blok konumuna gore") end
                end

                -- SPRB 51: istekler sureye gore bolunur: karede en fazla ~8 ms calisilir, sonra bir kare beklenir
                local SPRB_sc0, SPRB_scT0, SPRB_scF, SPRB_scMax = os.clock(), tick(), 0, 0
                for i = 1, #subset do
                        if stopBuild then break end
                        local SPRB_el = os.clock() - SPRB_sc0
                        if SPRB_el > 0.008 then
                                if SPRB_el > SPRB_scMax then SPRB_scMax = SPRB_el end
                                updProg("Styling " .. i .. "/" .. #subset, p0 + (p1 - p0) * 0.5 * i / #subset, true)
                                SPRB_sc0 = SPRB_WorkYield(SPRB_sc0)
                                SPRB_scF = SPRB_scF + 1
                        end
                        local v = subset[i]
                        local b = SPRB_ib[v]

                        if not b then nameIdx[v.Name] = (nameIdx[v.Name] or 0) + 1 end
                        local group = (not b) and nameGroups[v.Name] or nil
                        if group then
                                for j = nameIdx[v.Name], #group do
                                        local candidate = group[j]
                                        if candidate and candidate.Parent and not used[candidate] and candidate:FindFirstChild("PPart") then
                                                b = candidate
                                                used[b] = true
                                                nameIdx[v.Name] = j
                                                break
                                        end
                                end
                        end

                        if not b then
                                b = findNearest(v.Name, v.skyWorldCF.Position, baseList, used)
                        end
                        if b and b:FindFirstChild("PPart") then
                                if v.ID ~= nil then
                                        placedById[v.ID] = b
                                        placedById[tostring(v.ID)] = b
                                end
                                if v.isRegular then
                                        if v.hasCo and v.Col and not (SPRB_PaintDone and SPRB_PaintDone[b]) then
                                                paintQueue[#paintQueue+1] = {b, v.Col}
                                        end
                                        if v.hasSz and v.Size then
                                                -- SPRB: tek olcekleme: tek istekte boyutlanir ve asil yerine konur
                                                fastRescale(b, v.worldCF, v.Size)
                                                regularStyled[#regularStyled+1] = {block=b, worldCF=v.worldCF, v=v, SPRB_scaled=true}
                                        else
                                                pcall(function() if not SPRB_NoLocal() then b.PPart.CFrame = v.skyWorldCF end end)
                                                regularStyled[#regularStyled+1] = {block=b, worldCF=v.worldCF, v=v}
                                        end
                                else
                                        funcStyled[#funcStyled+1] = {block=b, worldCF=v.worldCF, v=v}
                                end
                        else
                                unmatched[#unmatched+1] = v
                        end
                end

                if #unmatched > 0 then
                        updProg("Retrying " .. #unmatched .. " unmatched blocks...", p0 + (p1 - p0) * 0.6)
                        task.wait(1.5)
                        local refreshedBase = folder:GetChildren()
                        local refreshedGroups = {}
                        for _, blk in ipairs(refreshedBase) do
                                if blk and blk.Parent and blk.Name and not used[blk] then
                                        refreshedGroups[blk.Name] = refreshedGroups[blk.Name] or {}
                                        table.insert(refreshedGroups[blk.Name], blk)
                                end
                        end
                        for _, v in ipairs(unmatched) do
                                if stopBuild then break end
                                local b = nil
                                local grp = refreshedGroups[v.Name]
                                if grp then
                                        for j = 1, #grp do
                                                local candidate = grp[j]
                                                if candidate and candidate.Parent and not used[candidate] and candidate:FindFirstChild("PPart") then
                                                        b = candidate
                                                        used[b] = true
                                                        break
                                                end
                                        end
                                end
                                if not b then
                                        b = findNearest(v.Name, v.skyWorldCF and v.skyWorldCF.Position or v.worldCF.Position, refreshedBase, used)
                                end
                                if b and b:FindFirstChild("PPart") then
                                        used[b] = true
                                        if v.ID ~= nil then
                                                placedById[v.ID] = b
                                                placedById[tostring(v.ID)] = b
                                        end
                                        if v.isRegular then
                                                if v.hasCo and v.Col then
                                                        paintQueue[#paintQueue+1] = {b, v.Col}
                                                end
                                                if v.hasSz and v.Size then
                                                        fastRescale(b, v.worldCF, v.Size)
                                                        regularStyled[#regularStyled+1] = {block=b, worldCF=v.worldCF, v=v, SPRB_scaled=true}
                                                else
                                                        pcall(function() if not SPRB_NoLocal() then b.PPart.CFrame = v.skyWorldCF end end)
                                                        regularStyled[#regularStyled+1] = {block=b, worldCF=v.worldCF, v=v}
                                                end
                                        else
                                                funcStyled[#funcStyled+1] = {block=b, worldCF=v.worldCF, v=v}
                                        end
                                end
                        end
                end

                if #subset > 500 then
                        SPRB_Log(string.format("olcek/eslestirme gonderme: %d blok, %d karede, %.1f sn | kare basina ort %.0f blok | en uzun kare %.0f ms",
                                #subset, SPRB_scF + 1, tick() - SPRB_scT0, #subset / (SPRB_scF + 1), math.max(SPRB_scMax, os.clock() - SPRB_sc0) * 1000))
                end
                updProg("Painting " .. #paintQueue .. " blocks...", p0 + (p1 - p0) * 0.9)
                if #paintQueue > 0 then
                        if SPRB_ORDER == "toplu" then
                                -- SPRB 50: toplu sira: boya, olcekler oturduktan sonra gider
                                SPRB_DeferPaint = SPRB_DeferPaint or {}
                                for _, q in ipairs(paintQueue) do SPRB_DeferPaint[#SPRB_DeferPaint + 1] = q end
                                SPRB_Log("toplu sira: " .. #paintQueue .. " blok boyasi oturmadan sonraya ertelendi")
                        else
                                batchPaintSync(paintQueue)
                        end
                end
                do
                        local partPaint = {}
                        for _, e in ipairs(funcStyled) do
                                local v = e.v
                                if e.block and v and v.hasCo and v.Col and e.block.Name ~= "Piston" then
                                        partPaint[#partPaint + 1] = {e.block, v.Col}
                                end
                        end
                        if #partPaint > 0 then SPRB_PaintParts(partPaint, "parcalar") end
                end
                if propertiesRF and not stopBuild then
                        local tg, tn = {}, 0
                        local SPRB_all = SPRB_TRANSP_MODE == "first" or SPRB_TRANSP_MODE == "instant"
                        local SPRB_list = regularStyled
                        if SPRB_all then
                                SPRB_list = {}
                                for _, e in ipairs(regularStyled) do SPRB_list[#SPRB_list + 1] = e end
                                for _, e in ipairs(funcStyled) do
                                        -- pistonlar acilmadan once saydam yapilmaz (acildiktan sonra ayrica yapiliyor)
                                        if e.block and e.block.Name ~= "Piston" then SPRB_list[#SPRB_list + 1] = e end
                                end
                        end
                        for _, e in ipairs(SPRB_list) do
                                local t = e.v and tonumber(e.v.Transparency)
                                if t and e.block and (SPRB_all or not isSpecialPropBlock(e.block.Name)) then
                                        t = math.clamp(t, 0, 1)
                                        if not SPRB_TDone[e.block] and SPRB_NeedTransp(e.block, t) then
                                                SPRB_TDone[e.block] = true
                                                local key = tostring(math.floor(t * 100 + 0.5))
                                                tg[key] = tg[key] or {}
                                                table.insert(tg[key], e.block)
                                                tn = tn + 1
                                        end
                                end
                        end
                        for key, list in pairs(tg) do firePropertyRF(propertiesRF, "Transparency", list, key) end
                        if tn > 0 then SPRB_Log("erken saydamlik: " .. tn .. (SPRB_all and " blok/parca" or " normal blok")) end
                end

                local allStyled = {}
                for _, e in ipairs(regularStyled) do allStyled[#allStyled+1] = e end
                for _, e in ipairs(funcStyled) do allStyled[#allStyled+1] = e end
                pcall(SPRB_PlaceSummary, (subset[1] and subset[1].Name == "Piston" and "pistonlar") or "bloklar", subset)
                if #allStyled < #subset then
                        -- SPRB 39: eksik blok denetimi: hangi bloklar, nerede, istekleri ne oldu
                        -- bloklar ture gore sirayla eslestigi icin eksik konumlar = bos kalan yerler (hangi istegin kaybolduguyla birebir degil)
                        local have = {}
                        for _, e in ipairs(allStyled) do if e.v then have[e.v] = true end end
                        local lst, byType = {}, {}
                        for _, v in ipairs(subset) do
                                if not have[v] then
                                        byType[v.Name] = (byType[v.Name] or 0) + 1
                                        if #lst < 50 then
                                                local p = v.worldCF and v.worldCF.Position
                                                lst[#lst + 1] = string.format("#%s %s%s", tostring(v.ID), tostring(v.Name),
                                                        p and string.format(" %.0f/%.0f/%.0f", p.X, p.Y, p.Z) or "")
                                        end
                                end
                        end
                        local ps = SPRB_PlaceStat or {}
                        local tl = {}
                        for n, c in pairs(byType) do
                                tl[#tl + 1] = string.format("%s: eksik %d (istek hatasi %d)", n, c,
                                        (ps.errType and ps.errType[n]) or 0)
                        end
                        table.sort(tl)
                        SPRB_Log("EKSIK BLOK (ture gore): " .. table.concat(tl, " | "))
                        SPRB_Log("EKSIK BLOK bos kalan yerler: " .. table.concat(lst, " ") .. ((#subset - #allStyled) > #lst and " ..." or ""))
                        local want, got = {}, {}
                        for _, v in ipairs(subset) do want[v.Name] = (want[v.Name] or 0) + 1 end
                        for _, e in ipairs(allStyled) do if e.v then got[e.v.Name] = (got[e.v.Name] or 0) + 1 end end
                        local miss = {}
                        for n, c in pairs(want) do if c > (got[n] or 0) then miss[#miss + 1] = n .. "=" .. (c - (got[n] or 0)) end end
                        table.sort(miss)
                        SPRB_Log("ESLESMEYEN/YERLESMEYEN blok " .. (#subset - #allStyled) .. ": " .. table.concat(miss, " "))
                end

                return allStyled
        end

    local function applyBindTables(styledList, p0, p1)

        if not bindTool or not bindTool.Parent then
            bindTool = Character:FindFirstChild("BindTool") or LocalPlayer.Backpack:FindFirstChild("BindTool")
            if bindTool and bindTool.Parent ~= Character then bindTool.Parent = Character ; task.wait(0.05) end
            bindRF = bindTool and bindTool:FindFirstChild("RF")
        end
        if not bindRF then updProg("No BindTool RF, skipping binds", p0) return end
        local unbindRF = bindTool and bindTool:FindFirstChild("UnbindRF")
        local hasAnyBinds = false
        for _, e in ipairs(styledList) do
            if e.v and type(e.v.BindTable) == "table" then
                local bt = e.v.BindTable
                local cnt = 0
                for _ in pairs(bt) do cnt = cnt + 1 end
                if cnt > 0 then hasAnyBinds = true break end
            end
        end
        if not hasAnyBinds then return end
        if SPRB_SKIP_UNBIND ~= false then
            SPRB_Log("eski bag silme (UnbindRF) atlandi: bloklar yeni kondu")
        else
            local unbound = {}
            for _, entry in ipairs(styledList) do
                if stopBuild then break end
                local bt = entry.v and entry.v.BindTable
                if type(bt) == "table" then
                    local sb = entry.block
                    if sb and unbindRF and not unbound[sb] then
                        unbound[sb] = true
                        invokeWithTimeout(unbindRF, {{sb}})
                    end
                end
            end
        end
        local done = 0
        local total = 0
        for _, entry in ipairs(styledList) do
            local bt = entry.v and entry.v.BindTable
            if type(bt) == "table" then
                for _ in pairs(bt) do total = total + 1 end
            end
        end
        for i, entry in ipairs(styledList) do
            if stopBuild then break end
            local bindTable = entry.v and entry.v.BindTable
            if type(bindTable) ~= "table" then continue end
            local seatBlock = entry.block
            if not seatBlock then continue end

            local isSwitchType = seatBlock.Name:find("Switch") ~= nil
                or seatBlock.Name:find("Delay") ~= nil
                or seatBlock.Name:find("Sensor") ~= nil
            local actionMap = {}
            for _, bindRow in pairs(bindTable) do
                if type(bindRow) ~= "table" then continue end
                local targetBlock = placedById[bindRow[1]] or placedById[tostring(bindRow[1])]
                local bindName = bindRow[2]
                local bindValue = tonumber(bindRow[3]) or bindRow[3]
                if not targetBlock or not bindName then SPRB_BindMiss = (SPRB_BindMiss or 0) + 1 continue end
                local bindObject = targetBlock:FindFirstChild(bindName) or targetBlock:FindFirstChild(bindName, true)
                if not bindObject then

                    pcall(function() bindObject = targetBlock:WaitForChild(bindName, 3) end)
                    if not bindObject then
                        pcall(function() bindObject = targetBlock:FindFirstChild(bindName, true) end)
                    end
                end
                if not bindObject then
                    SPRB_BindObjMiss = (SPRB_BindObjMiss or 0) + 1
                    if SPRB_BindObjMiss <= 30 then
                        SPRB_Log(string.format("baglanti parcasi yok: %s -> %s #%s icinde '%s'", tostring(seatBlock.Name),
                            tostring(targetBlock.Name), tostring(bindRow[1]), tostring(bindName)))
                    end
                    continue
                end

                local actionName
                if bindName == "BindUp" then
                    actionName = "Push"
                elseif bindName == "BindDown" then
                    actionName = "Pull"
                elseif bindName == "BindFire" or bindName == "BindActivate" then
                    actionName = "Activate"
                else
                    actionName = bindName:gsub("^Bind", "")
                end
                if not actionMap[actionName] then
                    actionMap[actionName] = {objs = {}, keys = {}}
                end
                table.insert(actionMap[actionName].objs, bindObject)
                table.insert(actionMap[actionName].keys, bindValue)
                done = done + 1
            end
            for actName, group in pairs(actionMap) do
                SPRB_BindLines = (SPRB_BindLines or 0) + 1
                if SPRB_BindLines <= 150 then
                    local tn = {}
                    for _, o in ipairs(group.objs) do
                        local p = o.Parent and o.Parent.Name or "?"
                        tn[p] = (tn[p] or 0) + 1
                    end
                    local tl = {}
                    for n, c in pairs(tn) do tl[#tl + 1] = n .. "x" .. c end
                    table.sort(tl)
                    SPRB_Log(string.format("bag: %s -> %s %s", seatBlock.Name, actName, table.concat(tl, " ")))
                end
                local firstArg = {[actName] = group.objs}
                local keyVal = #group.keys == 1 and group.keys[1] or group.keys

                local thirdArg = isSwitchType and {} or {[actName] = keyVal}
                if isSwitchType then

                    task.spawn(function()
                        pcall(function() bindRF:InvokeServer(firstArg, seatBlock, thirdArg, false) end)
                    end)
                else
                    invokeWithTimeout(bindRF, {firstArg, seatBlock, thirdArg, false})
                end
            end
            if i % 5 == 0 then task.wait() end
        end
        if done > 0 then updProg("Bound " .. done .. " controls", p1) end
    end

    local function applyPropertiesPhase(styledList, p0, p1, skipTransp)
        if not propertiesRF then updProg("No PropertiesTool RF, skipping props", p0) return end

        task.wait(0.05)

        local pbTotal = 0
        for _, entry in ipairs(styledList) do
            if not entry.block or not entry.v then continue end
            local v = entry.v
            local isSwitch = entry.block.Name == "Switch"
            if isSwitch or (v.NumberValues and next(v.NumberValues)) or (v.BoolValues and next(v.BoolValues)) or (v.SpringProps and next(v.SpringProps)) then
                pbTotal = pbTotal + 1
            end
        end
        local pbDone = 0
        local numValBatch = {}
        for _, entry in ipairs(styledList) do
            if stopBuild then break end
            if not entry.block or not entry.v then continue end
            local v = entry.v
            local b = entry.block
            if b.Name == "Switch" and shouldLegacySwitch(entry) then
                v.BoolValues = v.BoolValues or {}
                if v.BoolValues.Legacy == nil then
                    v.BoolValues.Legacy = true
                end
            end

            if not ((v.NumberValues and next(v.NumberValues)) or (v.BoolValues and next(v.BoolValues)) or (v.SpringProps and next(v.SpringProps))) then continue end
            applyBoolValues(b, v.BoolValues, propertiesRF)
            applyNumberValues(b, v.NumberValues, propertiesRF)
            if v.SpringProps and next(v.SpringProps) then
                local sp = v.SpringProps
                if sp.Stiffness then firePropertyRF(propertiesRF, "Stiffness", {b}, sp.Stiffness) end
                if sp.Damping then firePropertyRF(propertiesRF, "Damping", {b}, sp.Damping) end
                if sp.TargetLength then firePropertyRF(propertiesRF, "Target length", {b}, sp.TargetLength) end
                if sp.MaxLength then firePropertyRF(propertiesRF, "Max length", {b}, sp.MaxLength) end
                if sp.MinLength then firePropertyRF(propertiesRF, "Min length", {b}, sp.MinLength) end
                if sp.Length then firePropertyRF(propertiesRF, "Length", {b}, sp.Length) end
                if sp.AngleLimit then firePropertyRF(propertiesRF, "Angle limit", {b}, sp.AngleLimit) end
                if sp.MatchRotation then firePropertyRF(propertiesRF, "Match rotation", {b}) end
                if sp.ShowConstraint then firePropertyRF(propertiesRF, "Show constraint", {b}) end
            end
            pbDone = pbDone + 1
            if pbDone % 30 == 0 then task.wait() end
        end
        updProg("Properties done", p1)
    end

    local function runMovePhase(styledList, p0, p1)
            local moveOpRF = nil
            local trowelTool = Character:FindFirstChild("TrowelTool") or LocalPlayer.Backpack:FindFirstChild("TrowelTool")
            if trowelTool then
                    moveOpRF = trowelTool:FindFirstChild("OperationRF")
                    if trowelTool.Parent ~= Character then trowelTool.Parent = Character ; task.wait(0.05) end
            end
            local SPRB_mc = os.clock()
            for i, entry in ipairs(styledList) do
                    if stopBuild then break end
                    -- SPRB 49: Donmayi onle kapali olsa da kare kare (8 ms)
                    if os.clock() - SPRB_mc > 0.008 then
                            updProg("Moving " .. i .. "/" .. #styledList, p0 + (p1 - p0) * i / #styledList, true)
                            task.wait()
                            SPRB_mc = os.clock()
                    end
                    local b = entry.block
                    if b and b:FindFirstChild("PPart") then
                            local cf = entry.worldCF
                            local isBlock = b.Name:sub(-5) == "Block"
                            pcall(function() if not SPRB_NoLocal() then b.PPart.CFrame = cf end end)
                            if isBlock and scaleRF and entry.SPRB_scaled then
                                    -- SPRB: zaten asil yerine boyutlandi, ikinci tasima istegi gitmez
                            elseif isBlock and scaleRF then
                                    SPRB_Pending = SPRB_Pending + 1
                                    SPRB_ReqSt[b] = "cevap bekliyor"
                                    task.spawn(function()
                                            local okq = pcall(function() scaleRF:InvokeServer(b, b.PPart.Size, cf) end)
                                            SPRB_ReqSt[b] = okq and "tamam" or "hata"
                                            SPRB_Pending = SPRB_Pending - 1
                                    end)
                            elseif not isBlock and moveOpRF then
                                    SPRB_Pending = SPRB_Pending + 1
                                    SPRB_ReqSt[b] = "cevap bekliyor"
                                    task.spawn(function()
                                            local okq = pcall(function() moveOpRF:InvokeServer({b}, cf, cf, "Move") end)
                                            SPRB_ReqSt[b] = okq and "tamam" or "hata"
                                            SPRB_Pending = SPRB_Pending - 1
                                    end)
                            end
                    end
            end
            updProg("Moved " .. #styledList .. " blocks", p1)
    end

    local function deleteBlock(b)
        if not b or not b.Parent then return false end
        local ok = false
        if deleteRF then
            ok = pcall(function() SPRB_Inv(deleteRF, b) end) or ok
            ok = pcall(function() SPRB_Inv(deleteRF, {b}) end) or ok
            ok = pcall(function() SPRB_Inv(deleteRF, {{b}}) end) or ok
        end
        if not ok then
            pcall(function() b:Destroy() end)
        end
        return true
    end

    local function deletePlacedEntries(entries, p0, p1)
        local baseList = folder:GetChildren()
        local used = {}
        local deleted = 0
        for i, v in ipairs(entries) do
            if stopBuild then break end
            local b = findNearest(v.Name, v.skyWorldCF.Position, baseList, used)
            if b and deleteBlock(b) then
                deleted = deleted + 1
            end
            if i % PLACE_BATCH == 0 then
                task.wait()
                updProg("INF deleting saved blocks " .. i .. "/" .. #entries, p0 + math.floor(i / #entries * (p1 - p0)))
            end
        end
        task.wait(0.15)
        return deleted
    end

    if Settings.infBlockEnabled then
        equipAllTools()
        placeTool = Character:FindFirstChild("BuildingTool")
        scaleTool = Character:FindFirstChild("ScalingTool")
        placeRF = placeTool and placeTool:FindFirstChild("RF")
        scaleRF = scaleTool and scaleTool:FindFirstChild("RF")

        local needed = {}
        for _, v in ipairs(flat) do
            if v.isRegular and isRegularBlock(v.Name) then
                needed[v.Name] = (needed[v.Name] or 0) + (v.slotCount or 1)
            end
        end

        local missingList = {}
        for name, need in pairs(needed) do
            local have = getBlockID(name)
            if have < need then
                local missing = need - have
                missingList[#missingList+1] = {
                    Name = name,
                    Need = need,
                    Missing = missing,
                    ScaleCalls = math.max(1, math.ceil(missing / 4) + 1)
                }
            end
        end
        local totalInfCalls = 0
        for _, miss in ipairs(missingList) do
            totalInfCalls = totalInfCalls + (miss.ScaleCalls or 0)
        end
        local doneInfCalls = 0

        local function waitForBlockByName(name, beforeMap, maxWait)
            for _, b in ipairs(folder:GetChildren()) do
                if b.Name == name and not beforeMap[b] then
                    return b
                end
            end
            RunService.Heartbeat:Wait()
            for _, b in ipairs(folder:GetChildren()) do
                if b.Name == name and not beforeMap[b] then
                    return b
                end
            end
            return folder:FindFirstChild(name)
        end

        local myZone = getPlayerZone(LocalPlayer)
        local dupeSize = Vector3.new(251.79899597168, 1.1754999560161e-38, 298.99996948242)
        if myZone and math.abs(myZone.CFrame.LookVector.X) > 0.5 then
            dupeSize = Vector3.new(298.99996948242, 1.1754999560161e-38, 251.79899597168)
        end
        local dupeCFrame = myZone and CFrame.new(myZone.Position.X, -3.0000000054978e38, myZone.Position.Z, 1, 0, 0, 0, 1, 0, 0, 0, 1)
        if #missingList == 0 then SPRB_Log("INF: eksik blok yok, uretim gerekmiyor") end
        if #missingList > 0 then SPRB_InfPanelBegin(missingList) end
        local SPRB_infWarn = false
        for mi, miss in ipairs(missingList) do
            if stopBuild then break end
            if myZone and placeRF and scaleRF then
                local function cur() return tonumber(getBlockID(miss.Name)) or 0 end
                local have0, tInf = cur(), tick()
                local nTypes = math.max(#missingList, 1)
                local pBase = math.floor((mi - 1) / nTypes * 34)
                local calls = miss.ScaleCalls or math.max(1, math.ceil(miss.Missing / 4) + 1)
                updProg("INF filling " .. miss.Name .. " +" .. miss.Missing, pBase)
                SPRB_InfPanelSet(mi, miss.Name, 0, calls, "")
                local beforeMap = {}
                for _, b in ipairs(folder:GetChildren()) do beforeMap[b] = true end
                pcall(function()
                    SPRB_Inv(placeRF,
                        miss.Name,
                        getBlockID(miss.Name),
                        myZone,
                        CFrame.new(0, -3.0000000054978e38, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
                        true
                    )
                end)
                -- uretim blogu (seed) gelene kadar en fazla 8 sn (Lexushub gibi)
                local dupBlock, tSeed = nil, tick()
                while not dupBlock and tick() - tSeed < 8 and not stopBuild do
                    for _, b in ipairs(folder:GetChildren()) do
                        if not beforeMap[b] and b.Name:gsub("%d+$", "") == miss.Name then dupBlock = b break end
                    end
                    if not dupBlock then task.wait(0.1) end
                end
                if not dupBlock then
                    SPRB_infWarn = true
                    SPRB_Log(string.format("INF %s: uretim blogu 8 sn icinde gelmedi, bu tur atlandi (sayi %d, gereken %d)", miss.Name, have0, miss.Need))
                    SPRB_InfPanelSet(mi, miss.Name, 0, calls, "seed gelmedi")
                else
                    local done, inflight = 0, 0
                    local tSend = tick()
                    local SPRB_i0 = os.clock()
                    SPRB_InfPanelSet(mi, miss.Name, 0, calls, "gonderiliyor")
                    for n = 1, calls do
                        if stopBuild then break end
                        inflight = inflight + 1
                        task.spawn(function()
                            pcall(function() scaleRF:InvokeServer(dupBlock, dupeSize, dupeCFrame) end)
                            inflight = inflight - 1
                            done = done + 1
                        end)
                        if os.clock() - SPRB_i0 > 0.008 then SPRB_i0 = SPRB_WorkYield(SPRB_i0) end   -- SPRB 53
                    end
                    local sendT = tick() - tSend
                    -- butun cevaplar gelene kadar bekle (en fazla 60 sn); ilerleme = cevaplanan istek
                    local tw, lastUi = tick(), 0
                    while inflight > 0 and tick() - tw < 60 and not stopBuild do
                        if tick() - lastUi >= 0.1 then
                            lastUi = tick()
                            local pct = done / calls
                            SPRB_InfPanelSet(mi, miss.Name, done, calls, string.format("%%%d", math.floor(pct * 100)))
                            updProg(string.format("INF %s: %%%d (%d/%d)", miss.Name, math.floor(pct * 100), done, calls),
                                pBase + math.floor(pct * 34 / nTypes))
                        end
                        task.wait(0.05)
                    end
                    local fin = cur()
                    local timeout = inflight > 0
                    if timeout or fin < miss.Need then SPRB_infWarn = true end
                    SPRB_InfPanelSet(mi, miss.Name, done, calls, timeout and "EKSIK" or "tamam")
                    updProg(string.format("INF %s: %%%d (%d/%d)", miss.Name, math.floor(done / calls * 100), done, calls), pBase + math.floor(34 / nTypes))
                    SPRB_Log(string.format("INF %s: %d istek (gonderme %.1f sn), cevaplanan %d, cevap bekleme %.1f sn%s | sayi once %d, sonra %d, gereken %d%s | toplam %.1f sn",
                        miss.Name, calls, sendT, done, tick() - tw,
                        timeout and string.format(" (60 sn doldu, %d cevap gelmedi)", inflight) or "",
                        have0, fin, miss.Need,
                        fin >= miss.Need and "" or string.format(" (UYARI: %d az, sayi gecikmeli guncellenebilir)", miss.Need - fin),
                        tick() - tInf))
                end
            end
        end
        if #missingList > 0 then SPRB_InfPanelHide(SPRB_infWarn and 6 or 2) end

        updProg("INF ready, building", 35)
    end

    equipAllTools()
    placeTool = Character:FindFirstChild("BuildingTool")
    scaleTool = Character:FindFirstChild("ScalingTool")
    paintTool = Character:FindFirstChild("PaintingTool")
    deleteTool = Character:FindFirstChild("DeleteTool") or Character:FindFirstChild("DeletingTool")
    propertiesTool = Character:FindFirstChild("PropertiesTool")
    bindTool = Character:FindFirstChild("BindTool")
    placeRF = placeTool and placeTool:FindFirstChild("RF")
    scaleRF = scaleTool and scaleTool:FindFirstChild("RF")
    paintRF = (paintTool and paintTool:FindFirstChild("RF"))
        or (LocalPlayer.Backpack:FindFirstChild("PaintingTool") and LocalPlayer.Backpack.PaintingTool:FindFirstChild("RF"))
    deleteRF = deleteTool and deleteTool:FindFirstChild("RF")
    propertiesRF = propertiesTool and propertiesTool:FindFirstChild("SetPropertieRF")
    bindRF = bindTool and bindTool:FindFirstChild("RF")
    local pistonFlat, restFlat = {}, {}
    for _, v in ipairs(flat) do
        if v.Name == "Piston" then
            pistonFlat[#pistonFlat + 1] = v
        else
            restFlat[#restFlat + 1] = v
        end
    end

    local allStyled, styledPistons = {}, {}
    if #pistonFlat > 0 and not stopBuild then
        updProg("Placing " .. #pistonFlat .. " pistons...", 0)
        runPlacePhase(pistonFlat, "Pistons ", 0, 15)
        if stopBuild then isBuilding = false ; setStatus("Stopped") ; return false end
        updProg("Waiting for pistons...", 16)
        waitForN(math.floor(#pistonFlat * 0.95), math.max(5, #pistonFlat * 0.08))
        styledPistons = runStylePhase(pistonFlat, folder:GetChildren(), {}, 18, 30)
        if stopBuild then isBuilding = false ; setStatus("Stopped") ; return false end
        updProg("Moving " .. #styledPistons .. " pistons...", 30)
        runMovePhase(styledPistons, 30, 40)
        if stopBuild then isBuilding = false ; setStatus("Stopped") ; return false end
        updProg("Piston properties (no transparency)...", 40)
        applyPropertiesPhase(styledPistons, 40, 50, true)

        local pistonsToActivate = {}
        for _, entry in ipairs(styledPistons) do
            local ld = entry.v and entry.v.NumberValues and entry.v.NumberValues.LastDirection
            if entry.block and entry.block:FindFirstChild("PPart") and ld == 1 then
                pistonsToActivate[#pistonsToActivate + 1] = {block = entry.block, worldCF = entry.worldCF, v = entry.v}
            end
        end



        SPRB_PAlready, SPRB_PSent = 0, 0
        SPRB_PMethod = {forward = 0, hareket = 0, yok = 0}
        SPRB_PLat, SPRB_PT, SPRB_PSkipMove = {}, {}, 0
        SPRB_PList = pistonsToActivate
        if #pistonsToActivate > 0 and not stopBuild then
            -- SPRB 36: uzunluk/hiz/yon istekleri bitmeden basma
            local tp = tick()
            local n0 = SPRB_PropN or 0
            while (SPRB_PropPend or 0) > 0 and tick() - tp < 10 and not stopBuild do
                updProg("Waiting piston settings (" .. tostring(SPRB_PropPend) .. " left)...", 50)
                task.wait(0.1)
            end
            SPRB_Log(string.format("piston ayarlari: %d istek, %.1f sn, kalan %d", n0, tick() - tp, SPRB_PropPend or 0))
            SPRB_PT.a, SPRB_PT.b = tp, tick()
            task.wait(1.5)   -- SPRB 36: sunucu hazir olsun
            SPRB_PT.c = tick()
        end
        SPRB_Log("piston acma yeri: " .. tostring(SPRB_PPLACE) .. " | bicim " .. (SPRB_PBULK and ("gruplu " .. tostring(SPRB_PBATCH) .. "'erli") or "sirayla")
            .. " | baslangic " .. (SPRB_PDIRECT and "dogrudan tam hizli" or "ilk tur + tam hizli")
            .. string.format(" | aralik %.2f sn, en fazla %s sn", tonumber(SPRB_PFASTGAP) or 0.3, tostring(SPRB_PFASTMAX or 20)) .. " | " .. #pistonsToActivate .. " piston")
        if #pistonsToActivate >= 2 and not stopBuild and SPRB_PPLACE ~= "inplace" then
            updProg("Pre-positioning pistons (moving up 10k studs)...", 48)
            local trowelTool = Character:FindFirstChild("TrowelTool") or LocalPlayer.Backpack:FindFirstChild("TrowelTool")
            if trowelTool then
                if trowelTool.Parent ~= Character then trowelTool.Parent = Character ; task.wait(0.05) end
                local moveOpRF = trowelTool:FindFirstChild("OperationRF")
                if moveOpRF then

                    for _, pd in ipairs(pistonsToActivate) do
                        local b = pd.block
                        if b and b:FindFirstChild("PPart") then
                            local currentCF = b:GetPivot()
                            local highCF = currentCF * CFrame.new(0, 10000, 0)
                            pcall(function() if not SPRB_NoLocal() then b.PPart.CFrame = highCF end end)
                            task.spawn(function()
                                pcall(function() moveOpRF:InvokeServer({b}, currentCF, highCF, "Move") end)
                            end)
                            task.wait(0.1)
                        end
                    end
                    task.wait(0.5)



                    local pistonSet = {}
                    for _, pd in ipairs(pistonsToActivate) do pistonSet[pd.block] = true end
                    local otherPositions = {}
                    for _, b in ipairs(folder:GetChildren()) do
                        if not pistonSet[b] and b:FindFirstChild("PPart") then
                            otherPositions[#otherPositions + 1] = b.PPart.Position
                        end
                    end


                    local baseX = pistonsToActivate[1].block:FindFirstChild("PPart") and pistonsToActivate[1].block.PPart.Position.X or 0
                    local baseZ = pistonsToActivate[1].block:FindFirstChild("PPart") and pistonsToActivate[1].block.PPart.Position.Z or 0
                    local highY = pistonsToActivate[1].block:FindFirstChild("PPart") and pistonsToActivate[1].block.PPart.Position.Y or 10000

                    for idx, pd in ipairs(pistonsToActivate) do
                        local b = pd.block
                        if b and b:FindFirstChild("PPart") then

                            local targetX = baseX + (idx - 1) * 5
                            local targetZ = baseZ
                            local targetY = highY


                            local needsAdjust = true
                            local adjustOffset = 0
                            while needsAdjust and adjustOffset < 50 do
                                needsAdjust = false
                                local testPos = Vector3.new(targetX + adjustOffset, targetY, targetZ)
                                for _, op in ipairs(otherPositions) do
                                    if (testPos - op).Magnitude < 5 then
                                        needsAdjust = true
                                        adjustOffset = adjustOffset + 5
                                        break
                                    end
                                end

                                for prevIdx = 1, idx - 1 do
                                    local prevB = pistonsToActivate[prevIdx].block
                                    if prevB and prevB:FindFirstChild("PPart") then
                                        if (testPos - prevB.PPart.Position).Magnitude < 5 then
                                            needsAdjust = true
                                            adjustOffset = adjustOffset + 5
                                            break
                                        end
                                    end
                                end
                            end

                            targetX = targetX + adjustOffset
                            local currentCF = b:GetPivot()

                            local worldCF = pd.worldCF
                            local spacedCF = CFrame.new(targetX, targetY, targetZ) * (worldCF - worldCF.Position)
                            pcall(function() if not SPRB_NoLocal() then b.PPart.CFrame = spacedCF end end)
                            task.spawn(function()
                                pcall(function() moveOpRF:InvokeServer({b}, currentCF, spacedCF, "Move") end)
                            end)
                            task.wait(0.1)
                        end
                    end
                    task.wait(0.5)
                end
            end
        end
        if #pistonsToActivate > 0 and not stopBuild and placeRF and myZone then
            updProg("Activating " .. #pistonsToActivate .. " pistons via button...", 50)
            local inputLocalScript = ReplicatedStorage:FindFirstChild("InputLocalScript")
            local queueBlocksRF = inputLocalScript and inputLocalScript:FindFirstChild("QueueBlocksRequest")
            if queueBlocksRF then
                for _, pd in ipairs(pistonsToActivate) do
                    if stopBuild then break end
                    local pistonBlock = pd.block
                    if pistonBlock and pistonBlock.Parent and pistonBlock:FindFirstChild("PPart") then
                        local foundBtn = nil
                        local bt = pd.v and pd.v.BindTable
                        if type(bt) == "table" then
                            for _, bindRow in pairs(bt) do
                                if type(bindRow) == "table" then
                                    local targetBlock = placedById[bindRow[1]] or placedById[tostring(bindRow[1])]
                                    if targetBlock and (targetBlock.Name == "Button" or targetBlock.Name == "Switch" or targetBlock.Name == "Sensor" or targetBlock.Name == "Delay") then
                                        foundBtn = targetBlock
                                        break
                                    end
                                end
                            end
                        end
                        local SPRB_rel0 = SPRB_PistonRel(pistonBlock)
                        pd.SPRB_rel0, pd.SPRB_btn = SPRB_rel0, foundBtn
                        if SPRB_PistonForward(pistonBlock) == true then
                            -- SPRB: zaten acik: istek gonderilmez (basmak kapatabilir)
                            pd.SPRB_open = true
                            SPRB_PAlready = (SPRB_PAlready or 0) + 1
                        elseif SPRB_PDIRECT then
                            -- SPRB 37: dogrudan tam hizli: burada basilmaz, tam hizli dongu basar
                        else
                            activatePistonViaQueue(pistonBlock, foundBtn)
                            pd.SPRB_lastPress, pd.SPRB_np = tick(), 1
                            if SPRB_PBULK then
                                SPRB_PSent = (SPRB_PSent or 0) + 1
                                if SPRB_PSent % (tonumber(SPRB_PBATCH) or 10) == 0 then
                                    task.wait(tonumber(SPRB_PBATCH_GAP) or 0.5)   -- SPRB: grup molasi
                                else
                                    task.wait(0.03)
                                end
                            else
                                pd.SPRB_open = SPRB_WaitPiston(pistonBlock, SPRB_rel0)
                            end
                        end
                    end
                end
                SPRB_PT.d = tick()
                if SPRB_PBULK and not SPRB_PDIRECT and not stopBuild then
                    -- SPRB: hepsi gonderildi; hepsi acilana ya da sure dolana kadar bekle
                    local tw = tick()
                    local lim = (SPRB_PNOWAIT and 0) or (tonumber(SPRB_PWAIT_S) or 3)
                    repeat
                        task.wait(0.2)
                        local kalan = 0
                        for _, pd in ipairs(pistonsToActivate) do
                            if not pd.SPRB_open then
                                if SPRB_PistonOpened(pd.block, pd.SPRB_rel0) then pd.SPRB_open = true else kalan = kalan + 1 end
                            end
                        end
                    until kalan == 0 or tick() - tw >= lim or stopBuild
                    local ac = 0
                    for _, pd in ipairs(pistonsToActivate) do if pd.SPRB_open then ac = ac + 1 end end
                    SPRB_Log(string.format("piston acma (gruplu %s'erli, mola %s sn): %d piston, %d acildi, %.1f sn bekledi",
                        tostring(SPRB_PBATCH), tostring(SPRB_PBATCH_GAP), #pistonsToActivate, ac, tick() - tw))
                end
                -- SPRB 36: tamamlama (her zaman acik). Acik pistona asla basilmaz.
                if not stopBuild then
                    local cool = tonumber(SPRB_PCOOL) or 8
                    local LIM = tonumber(SPRB_PFASTMAX) or 20
                    SPRB_PT.e = tick()
                    local tBas = tick()
                    local diag = {}
                    local function mov(pd)
                        local r = SPRB_PistonRel(pd.block)
                        if r and pd.SPRB_rel0 then return (r - pd.SPRB_rel0).Magnitude end
                        return nil
                    end
                    local function note(pd, tag)
                        local m = mov(pd)
                        diag[pd] = diag[pd] or {}
                        local d = diag[pd]
                        if #d < 12 then d[#d + 1] = tag .. " " .. (m and string.format("%.2f", m) or "?") end
                    end
                    local function isOpen(pd)
                        if pd.SPRB_open then return true end
                        local o = SPRB_PistonOpened(pd.block, pd.SPRB_rel0)
                        if o then pd.SPRB_open = true SPRB_PMarkOpen(pd) end
                        return o
                    end
                    local function closedList()
                        local k = {}
                        for _, pd in ipairs(pistonsToActivate) do
                            if pd.block and pd.block.Parent and not pd.SPRB_open and isOpen(pd) == false then k[#k + 1] = pd end
                        end
                        return k
                    end
                    local watch = {}
                    local function press(pd)
                        if isOpen(pd) ~= false then return false end
                        local m = mov(pd)
                        if m and m > 0.05 then SPRB_PSkipMove = (SPRB_PSkipMove or 0) + 1 return false end   -- kipirdiyor: acilmaya basladi, basma
                        activatePistonViaQueue(pd.block, pd.SPRB_btn)
                        pd.SPRB_lastPress, pd.SPRB_np = tick(), (pd.SPRB_np or 0) + 1
                        watch[#watch + 1] = pd
                        return true
                    end
                    local toplamBas = 0
                    local tEgri = 0
                    local function egri(force)
                        if force or tick() - tEgri >= 1 then
                            tEgri = tick()
                            local ac = 0
                            for _, pd in ipairs(pistonsToActivate) do if pd.SPRB_open then ac = ac + 1 end end
                            SPRB_Log(string.format("  t=%4.1f sn: %d/%d acik, %d basma", tick() - tBas, ac, #pistonsToActivate, toplamBas))
                        end
                    end
                    local function pollWatch()
                        -- son basilanlar acildi mi? (gecikme olcumu icin tur bitmeden bakilir)
                        local w2 = {}
                        for _, pd in ipairs(watch) do
                            if not pd.SPRB_open and tick() - (pd.SPRB_lastPress or 0) < 5 then
                                if not isOpen(pd) then w2[#w2 + 1] = pd end
                            end
                        end
                        watch = w2
                        egri(false)
                    end
                    local fm = tonumber(SPRB_PFAST) or 0
                    if fm > 0 then
                        local gap = tonumber(SPRB_PFASTGAP) or (fm == 2 and 0.3 or 2)
                        local adi = (fm == 2) and "tam hizli" or "guvenli"
                        local dongu = 0
                        SPRB_Log(string.format("  tam hizli basliyor: %d/%d acik", #pistonsToActivate - #closedList(), #pistonsToActivate))
                        while tick() - tBas < LIM and not stopBuild do
                            local k = closedList()
                            egri(false)
                            if #k == 0 then break end
                            dongu = dongu + 1
                            updProg("Fast retry (" .. adi .. "): " .. #k .. " closed, " .. string.format("%.0f", tick() - tBas) .. "s", 52)
                            local s = 0
                            for _, pd in ipairs(k) do
                                if stopBuild then break end
                                if tick() - (pd.SPRB_lastPress or 0) >= gap and press(pd) then
                                    note(pd, "b" .. pd.SPRB_np)
                                    s = s + 1
                                    toplamBas = toplamBas + 1
                                    if s % 10 == 0 then task.wait(0.03) pollWatch() end
                                    if tick() - tBas >= LIM or stopBuild then break end
                                end
                            end
                            task.wait(0.15)
                            pollWatch()
                        end
                        local kal = #closedList()
                        egri(true)
                        SPRB_Log(string.format("piston hizli mod (%s, aralik %.2f sn): %d dongu, %d basma, %.1f sn, kalan %d",
                            adi, gap, dongu, toplamBas, tick() - tBas, kal))
                    else
                        local lim = (SPRB_PNOWAIT and 0) or (tonumber(SPRB_PWAIT_S) or 3)
                        for tur = 1, 6 do
                            if stopBuild or tick() - tBas >= LIM then break end
                            local k = closedList()
                            if #k == 0 then break end
                            -- soguma: en erken basilabilecek ana kadar bekle (bu arada acilanlari say)
                            local enErken = math.huge
                            for _, pd in ipairs(k) do enErken = math.min(enErken, (pd.SPRB_lastPress or 0) + cool) end
                            local bek = math.min(enErken - tick(), LIM - (tick() - tBas))
                            if bek > 0 then
                                local t1 = tick()
                                while tick() - t1 < bek and not stopBuild do
                                    updProg(string.format("Piston cooldown %.1fs before retry %d...", bek - (tick() - t1), tur), 52)
                                    task.wait(0.2)
                                    for _, pd in ipairs(k) do isOpen(pd) end
                                end
                                k = closedList()
                                if #k == 0 then
                                    SPRB_Log("piston tekrar " .. tur .. ": beklerken hepsi acildi")
                                    break
                                end
                            end
                            if tick() - tBas >= LIM then break end
                            updProg("Retrying " .. #k .. " pistons (" .. tur .. "/6)...", 52)
                            local den, atl = {}, 0
                            for _, pd in ipairs(k) do
                                if stopBuild then break end
                                if tick() - (pd.SPRB_lastPress or 0) >= cool then
                                    if press(pd) then
                                        den[#den + 1] = pd
                                        toplamBas = toplamBas + 1
                                        if #den % (tonumber(SPRB_PBATCH) or 10) == 0 then task.wait(SPRB_PBULK and (tonumber(SPRB_PBATCH_GAP) or 0.5) or 0.03) else task.wait(0.03) end
                                    end
                                else
                                    atl = atl + 1
                                end
                            end
                            local tw = tick()
                            repeat
                                task.wait(0.2)
                                local kk = 0
                                for _, pd in ipairs(den) do if not isOpen(pd) then kk = kk + 1 end end
                            until kk == 0 or tick() - tw >= lim or stopBuild
                            local acilan = 0
                            for _, pd in ipairs(den) do
                                note(pd, "t" .. tur)
                                if pd.SPRB_open then acilan = acilan + 1 end
                            end
                            SPRB_Log(string.format("piston tekrar %d: %d denendi, %d acildi, %d acilmadi%s", tur, #den, acilan, #den - acilan,
                                atl > 0 and (" | sogumadigi icin bekleyen " .. atl) or ""))
                        end
                    end
                    task.wait(0.5)
                    local liste, n = {}, 0
                    local hist = {}
                    for _, pd in ipairs(pistonsToActivate) do
                        if pd.block and pd.block.Parent then
                            if not pd.SPRB_open and SPRB_PistonOpened(pd.block, pd.SPRB_rel0) == true then pd.SPRB_open = true end
                            if pd.SPRB_open then
                                local np = pd.SPRB_np or 0
                                hist[np] = (hist[np] or 0) + 1
                            else
                                n = n + 1
                                if #liste < 40 then
                                    local nv = pd.v and pd.v.NumberValues or {}
                                    local p = pd.block.PPart and pd.block.PPart.Position
                                    local m = mov(pd)
                                    liste[#liste + 1] = string.format("#%s(uzunluk %s, hiz %s%s, %d basma, simdi %s | %s)", tostring(pd.v and pd.v.ID),
                                        tostring(nv.ExtendLength), tostring(nv.Speed),
                                        p and string.format(", %.0f/%.0f/%.0f", p.X, p.Y, p.Z) or "",
                                        pd.SPRB_np or 0, m and string.format("%.2f", m) or "?",
                                        diag[pd] and table.concat(diag[pd], ", ") or "-")
                                end
                            end
                        end
                    end
                    local hs = {}
                    for np = 0, 30 do if hist[np] then hs[#hs + 1] = np .. " basmada " .. hist[np] end end
                    SPRB_Log("acilan pistonlar (kac basmada): " .. (#hs > 0 and table.concat(hs, ", ") or "-"))
                    if n > 0 then
                        SPRB_Log("ACILMAYAN PISTON " .. n .. ": " .. table.concat(liste, " ") .. (n > #liste and " ..." or ""))
                    else
                        SPRB_Log("butun pistonlar acildi (" .. #pistonsToActivate .. ")")
                    end
                    SPRB_Log(string.format("piston tamamlama: %.1f sn, %d basma | olcum: Forward %d, hareket %d, olculemedi %d | zaten acik oldugu icin istek gitmeyen %d | kipirdadigi icin basilmayan %d",
                        tick() - tBas, toplamBas, SPRB_PMethod.forward, SPRB_PMethod.hareket, SPRB_PMethod.yok, SPRB_PAlready or 0, SPRB_PSkipMove or 0))
                    do
                        local L = SPRB_PLat or {}
                        if #L > 0 then
                            table.sort(L)
                            local sum, uzun = 0, 0
                            local gap = tonumber(SPRB_PFASTGAP) or 0.3
                            for _, x in ipairs(L) do sum = sum + x if x > gap then uzun = uzun + 1 end end
                            SPRB_Log(string.format("acilma gecikmesi (%d piston): ort %.2f sn, orta %.2f sn, en kisa %.2f, en uzun %.2f sn | aralik (%.2f sn) uzerinde %d piston | olcum hassasiyeti ~0.2-0.5 sn",
                                #L, sum / #L, L[math.ceil(#L / 2)], L[1], L[#L], gap, uzun))
                        else
                            SPRB_Log("acilma gecikmesi: olculen yok (tam hizli dongude acilan piston olmadi)")
                        end
                        local T = SPRB_PT or {}
                        local f = tick()
                        local function d(x, y) if x and y then return string.format("%.1f", math.max(0, y - x)) end return "-" end
                        SPRB_Log(string.format("PISTON SURELERI: ayar bekleme %s | hazir bekleme %s | ilk basma %s | ilk bekleme %s | tam hizli %s | TOPLAM %s sn",
                            d(T.a, T.b), d(T.b, T.c), SPRB_PDIRECT and "-" or d(T.c, T.d), SPRB_PDIRECT and "-" or d(T.d, T.e), d(T.e, f), d(T.a or T.e, f)))
                    end
                end
                updProg("Pistons activated via QueueBlocksRequest", 55)
            else
                local buttonBlockID = getBlockID("Button")
                local activationBindTool = Character:FindFirstChild("BindTool") or LocalPlayer.Backpack:FindFirstChild("BindTool")
                local activationBindRF = activationBindTool and activationBindTool:FindFirstChild("RF")
                local activationUnbindRF = activationBindTool and activationBindTool:FindFirstChild("UnbindRF")
                if buttonBlockID > 0 and activationBindRF then
                    local beforeSet = {}
                    for _, b in ipairs(folder:GetChildren()) do beforeSet[b] = true end
                    local hrp = Character:FindFirstChild("HumanoidRootPart") or myZone
                    pcall(function() SPRB_Inv(placeRF, "Button", buttonBlockID, myZone, myZone.CFrame:ToObjectSpace(CFrame.new(hrp.Position + Vector3.new(0, 5, 0))), true) end)
                    task.wait(0.5)
                    local placedBtn
                    for _, b in ipairs(folder:GetChildren()) do
                        if not beforeSet[b] and b.Name == "Button" and b:FindFirstChild("PPart") then placedBtn = b ; break end
                    end
                    if placedBtn then
                        local pushParts, pullParts = {}, {}
                        for _, pd in ipairs(pistonsToActivate) do
                            local bUp = pd.block:FindFirstChild("BindUp") or pd.block:FindFirstChild("BindUp", true)
                            local bDn = pd.block:FindFirstChild("BindDown") or pd.block:FindFirstChild("BindDown", true)
                            if bUp then pullParts[#pullParts + 1] = bUp end
                            if bDn then pushParts[#pushParts + 1] = bDn end
                        end
                        local bindFirstArg = {}
                        if #pushParts > 0 then bindFirstArg.Push = pushParts end
                        if #pullParts > 0 then bindFirstArg.Pull = pullParts end
                        if next(bindFirstArg) then
                            invokeWithTimeout(activationBindRF, {bindFirstArg, placedBtn, {}, false})
                            task.wait(0.3)
                            for _, pd in ipairs(pistonsToActivate) do
                                if stopBuild then break end
                                activatePistonViaQueue(pd.block, placedBtn)
                                task.wait(3)
                            end
                        end
                        pcall(function() deleteBlock(placedBtn) end)
                        updProg("Pistons activated", 55)
                    else
                        updProg("Piston activation: button not found", 55)
                    end
                end
            end
        end
        if propertiesRF and not stopBuild and (SPRB_TRANSP_MODE == "first" or SPRB_TRANSP_MODE == "instant") then
            local tg, tn = {}, 0
            for _, e in ipairs(styledPistons) do
                local t = e.v and tonumber(e.v.Transparency)
                if t and t > 0.004 and e.block then
                    local key = tostring(math.floor(math.clamp(t, 0, 1) * 100 + 0.5))
                    tg[key] = tg[key] or {}
                    table.insert(tg[key], e.block)
                    tn = tn + 1
                end
            end
            for key, list in pairs(tg) do firePropertyRF(propertiesRF, "Transparency", list, key) end
            if tn > 0 then SPRB_Log("erken saydamlik: " .. tn .. " piston (acildiktan sonra)") end
        end
        do
            local pp = {}
            for _, e in ipairs(styledPistons) do
                if e.block and e.v and e.v.hasCo and e.v.Col then pp[#pp + 1] = {e.block, e.v.Col} end
            end
            if #pp > 0 and not stopBuild then SPRB_PaintParts(pp, "pistonlar, acildiktan sonra") end
        end
        for _, entry in ipairs(styledPistons) do allStyled[#allStyled + 1] = entry end
        task.wait(0.2)
    end

    local restP0 = #pistonFlat > 0 and 60 or 0
    local function rp(k) return restP0 + k * (94 - restP0) / 60 end   -- SPRB: 94'u gecmesin
    local SPRB_tN = 0
    local function SPRB_isInvis(v)
        local t = tonumber(v.Transparency)
        if not (t and t > 0.004) then return false end
        return true   -- Once koy / Aninda: blok olmayan parcalar da
    end
    -- SPRB 51: toplu sira: blok olmayan ozel parcalar (ampul, lamba, kol, kamera...) once konur ve hemen boyanir
    if SPRB_ORDER == "toplu" and #restFlat > 0 and not stopBuild then
        local sp, rg = {}, {}
        for _, v in ipairs(restFlat) do if v.isRegular then rg[#rg + 1] = v else sp[#sp + 1] = v end end
        if #sp > 0 and #rg > 0 then
            local ts = tick()
            SPRB_Gecis("hazirlik/INF", "ozel parcalar", #sp .. " parca, son yerlerine")
            updProg("Special parts: " .. #sp .. "...", rp(0))
            runPlacePhase(sp, "Special ", rp(0), rp(1))
            waitForN(math.floor((#pistonFlat + #sp) * 0.95), 10)
            local sUsed = {}
            for _, entry in ipairs(allStyled) do if entry.block then sUsed[entry.block] = true end end
            local styledS = runStylePhase(sp, folder:GetChildren(), sUsed, rp(1), rp(2))
            if not stopBuild then
                runMovePhase(styledS, rp(2), rp(2))
                applyPropertiesPhase(styledS, rp(2), rp(2))
            end
            for _, entry in ipairs(styledS) do allStyled[#allStyled + 1] = entry end
            SPRB_Log(string.format("ozel parcalar once: %d / %d parca konuldu ve boyandi, %.1f sn", #styledS, #sp, tick() - ts))
            SPRB_tN = SPRB_tN + #sp
            restFlat = rg
            SPRB_Gecis("ozel parcalar", "bloklar", #rg .. " blok")
        end
    end
    -- C) her blok belirdigi anda: ad + konumdan eslestir, gruplu ve arka planda gonder
    local SPRB_instConn = nil
    if SPRB_TRANSP_MODE == "instant" and propertiesRF and #restFlat > 0 then
        local pend, pendN = {}, 0
        local pendGrid = {}
        SPRB_InstB = setmetatable({}, {__mode = "k"})
        SPRB_PaintDone = setmetatable({}, {__mode = "k"})
        local SPRB_tHit, SPRB_pHit, SPRB_pQ = 0, 0, {}
        local SPRB_pFlushing = false
        local function SPRB_pFlush()
            SPRB_pFlushing = false
            if #SPRB_pQ == 0 or not paintRF then return end
            local q = SPRB_pQ
            SPRB_pQ = {}
            for s = 1, #q, 2000 do
                local part = {}
                for k = s, math.min(s + 1999, #q) do part[#part + 1] = q[k] end
                task.spawn(function()
                    local ts = tick()
                    pcall(function() paintRF:InvokeServer(part) end)
                    SPRB_Rec("PaintingTool:aninda", tick() - ts, "PaintingTool(aninda {" .. #part .. "})")
                end)
            end
        end
        SPRB_InstPaintFlush = SPRB_pFlush
        for _, v in ipairs(restFlat) do
            if v.skyWorldCF then
                pend[v.Name] = pend[v.Name] or {}
                table.insert(pend[v.Name], v)
                pendN = pendN + 1
                if SPRB_OPT.grid then
                    local p = v.skyWorldCF.Position
                    local k = v.Name .. "|" .. math.floor(p.X / 4) .. "|" .. math.floor(p.Y / 4) .. "|" .. math.floor(p.Z / 4)
                    pendGrid[k] = pendGrid[k] or {}
                    table.insert(pendGrid[k], v)
                end
            end
        end
        if pendN > 0 then
            local queue, hit, flushing = {}, 0, false
            local function flush()
                flushing = false
                local g = {}
                for _, q in ipairs(queue) do
                    g[q[2]] = g[q[2]] or {}
                    table.insert(g[q[2]], q[1])
                end
                queue = {}
                for key, list in pairs(g) do firePropertyRF(propertiesRF, "Transparency", list, key) end
            end
            SPRB_instConn = folder.ChildAdded:Connect(function(b)
                local list = pend[b.Name]
                if not list or #list == 0 then return end
                task.spawn(function()
                    local pp = b:FindFirstChild("PPart") or b:WaitForChild("PPart", 2)
                    if not pp then return end
                    local pos = pp.Position
                    local v
                    if SPRB_OPT.grid then
                        -- SPRB: sadece kendi kutusu ve komsu kutular (4 stud) taranir
                        local cx, cy, cz = math.floor(pos.X / 4), math.floor(pos.Y / 4), math.floor(pos.Z / 4)
                        local bl, bi, bd = nil, nil, 1
                        for dx = -1, 1 do for dy = -1, 1 do for dz = -1, 1 do
                            local cell = pendGrid[b.Name .. "|" .. (cx + dx) .. "|" .. (cy + dy) .. "|" .. (cz + dz)]
                            if cell then
                                for i, c in ipairs(cell) do
                                    local d = (c.skyWorldCF.Position - pos).Magnitude
                                    if d < bd then bl, bi, bd = cell, i, d end
                                end
                            end
                        end end end
                        if not bi then return end
                        v = table.remove(bl, bi)
                        table.remove(list)   -- sadece sayac: tur listesinde bir eksilir
                    else
                        local bi, bd = nil, 1
                        for i, c in ipairs(list) do
                            local d = (c.skyWorldCF.Position - pos).Magnitude
                            if d < bd then bi, bd = i, d end
                        end
                        if not bi then return end
                        v = table.remove(list, bi)
                    end
                    hit = hit + 1
                    SPRB_InstB[v] = b
                    if SPRB_isInvis(v) then
                        local t = math.clamp(tonumber(v.Transparency), 0, 1)
                        SPRB_TDone[b] = true
                        SPRB_tHit = SPRB_tHit + 1
                        queue[#queue + 1] = {b, tostring(math.floor(t * 100 + 0.5))}
                        if not flushing then
                            flushing = true
                            task.delay(0.1, flush)
                        end
                    end
                    -- SPRB 48: aninda boya kaldirildi (boya olceklemeden sonra Styling'de gider)
                end)
            end)
            SPRB_instFinish = function()
                if SPRB_instConn then SPRB_instConn:Disconnect() SPRB_instConn = nil end
                if #queue > 0 then flush() end
                SPRB_pFlush()
                SPRB_Log(string.format("aninda eslesme: %d / %d blok | aninda saydamlik %d", hit, pendN, SPRB_tHit))
            end
        end
    end
    if #restFlat > 0 and not stopBuild then
        updProg("Placing " .. #restFlat .. " blocks...", rp(0))
        runPlacePhase(restFlat, "Placing ", rp(0), rp(20))
        if stopBuild then isBuilding = false ; setStatus("Stopped") ; return false end
        updProg("Waiting for blocks...", rp(21))
        waitForN(math.floor((#pistonFlat + #restFlat + SPRB_tN) * 0.95), math.max(10, (#pistonFlat + #restFlat + SPRB_tN) * 0.04))
        if SPRB_instFinish then pcall(SPRB_instFinish) SPRB_instFinish = nil end
        SPRB_Gecis("koyma", "olcek/eslestirme", "arsada " .. tostring(SPRB_FolderN or "?") .. " blok")
        local rUsed = {}
        for _, entry in ipairs(allStyled) do if entry.block then rUsed[entry.block] = true end end
        local styledRest = runStylePhase(restFlat, folder:GetChildren(), rUsed, rp(23), rp(50))
        if stopBuild then isBuilding = false ; setStatus("Stopped") ; return false end
        updProg("Moving " .. #styledRest .. " blocks...", rp(50))
        runMovePhase(styledRest, rp(50), rp(55))
        if stopBuild then isBuilding = false ; setStatus("Stopped") ; return false end
        applyPropertiesPhase(styledRest, rp(55), rp(60))
        for _, entry in ipairs(styledRest) do allStyled[#allStyled + 1] = entry end
    end

    local legacyCount = applyLegacySwitches(allStyled, propertiesRF)
    if legacyCount > 0 then
        updProg("Legacy switches: " .. legacyCount, 94)
        task.wait(0.25)
    end

    applyBindTables(allStyled, 95, 99)
    if stopBuild then isBuilding = false ; setStatus("Stopped") ; return false end

    if #styledPistons > 0 and SPRB_PISTON_END_ACT ~= true then
        SPRB_Log("sondaki ikinci piston acma atlandi (pistonlar basta acildi)")
    end
    if #styledPistons > 0 and not stopBuild and SPRB_PISTON_END_ACT == true then
        updProg("Activating pistons via QueueBlocksRequest...", 99)
        local SPRB_pk, SPRB_pn = 0, 0
        SPRB_PWait = {acildi = 0, sure = 0, olculemedi = 0, sabit = 0}
        for _, e in ipairs(styledPistons) do
            local nv = e.v and e.v.NumberValues
            if nv and nv.LastDirection == 1 then SPRB_pn = SPRB_pn + 1 end
        end
        for _, entry in ipairs(styledPistons) do
            if stopBuild then break end
            if entry.block and entry.block.Parent and entry.block.Name == "Piston" and entry.block:FindFirstChild("PPart") then
                local ld = entry.v and entry.v.NumberValues and entry.v.NumberValues.LastDirection
                if ld == 1 then
                    local foundBtn = nil
                    local bt = entry.v and entry.v.BindTable
                    if type(bt) == "table" then
                        for _, bindRow in pairs(bt) do
                            if type(bindRow) == "table" then
                                local targetBlock = placedById[bindRow[1]] or placedById[tostring(bindRow[1])]
                                if targetBlock and (targetBlock.Name == "Button" or targetBlock.Name == "Switch" or targetBlock.Name == "Sensor" or targetBlock.Name == "Delay") then
                                    foundBtn = targetBlock
                                    break
                                end
                            end
                        end
                    end
                    if not foundBtn then
                        for _, otherEntry in ipairs(allStyled) do
                            if otherEntry.block and otherEntry.block.Name == "Button" and otherEntry.v and type(otherEntry.v.BindTable) == "table" then
                                local obBt = otherEntry.v.BindTable
                                for _, bindRow in pairs(obBt) do
                                    if type(bindRow) == "table" and (bindRow[1] == entry.v.ID or bindRow[1] == tostring(entry.v.ID)) then
                                        foundBtn = otherEntry.block
                                        break
                                    end
                                end
                                if foundBtn then break end
                            end
                        end
                    end
                    SPRB_pk = SPRB_pk + 1
                    updProg("Activating pistons " .. SPRB_pk .. "/" .. SPRB_pn, 99)
                    local SPRB_rel0 = SPRB_PistonRel(entry.block)
                    local ok, err = activatePistonViaQueue(entry.block, foundBtn)
                    if not ok then
                        pcall(function()
                            activatePistonViaQueue(entry.block, foundBtn)
                        end)
                    end
                    SPRB_WaitPiston(entry.block, SPRB_rel0)
                end
            end
        end
    end

    if not stopBuild and #allStyled > 0 then
        updProg("Waiting for blocks to settle...", 97)
        local totalCount = #allStyled
        local maxWait = 12
        local startT = tick()
        -- SPRB 51: oturan blok listeden cikar; her turda sadece oturmamislara bakilir (PPart onceden tutulur)
        local SPRB_uns, SPRB_setN = nil, 0
        local function countSettled()
            local src0 = SPRB_uns or allStyled
            local keep = {}
            local c0 = os.clock()
            for _, entry in ipairs(src0) do
                if os.clock() - c0 > 0.006 then c0 = SPRB_WorkYield(c0) end
                local b = entry.block
                local pp = entry.SPRB_pp
                if not (pp and pp.Parent) then
                    pp = b and b.Parent and b:FindFirstChild("PPart") or nil
                    entry.SPRB_pp = pp
                end
                if pp then
                    local target = entry.worldCF
                    if target and (pp.Position - target.Position).Magnitude < 1.5 then
                        SPRB_setN = SPRB_setN + 1
                    else
                        keep[#keep + 1] = entry
                    end
                else
                    SPRB_setN = SPRB_setN + 1
                end
            end
            SPRB_uns = keep
            return SPRB_setN
        end
        -- SPRB: sunucunun cevap vermesini ve bloklarin oturmasini bekle (en fazla 90 sn)
        local lastS, lastP = -1, math.huge
        local sinceS, sinceAny = tick(), tick()
        local why = "?"
        local s = countSettled()
        while true do
            if stopBuild then why = "stop" break end
            local p = SPRB_Pending or 0
            if s > lastS then lastS = s sinceS = tick() sinceAny = tick() end
            if p < lastP then lastP = p sinceAny = tick() end
            if p <= 0 and s >= totalCount * 0.99 then why = "hepsi oturdu" break end
            if p <= 0 and tick() - sinceS >= 3 then why = "istek kalmadi, 3 sn ilerleme yok" break end
            if p > 0 and tick() - sinceAny >= 10 then why = "sunucu 10 sn ilerlemedi" break end
            local SPRB_smax = math.clamp(tonumber(SPRB_SettleMax) or 150, 10, 300)
            if tick() - startT >= SPRB_smax then why = math.floor(SPRB_smax) .. " sn siniri" break end
            updProg(string.format("Waiting for blocks to settle... %d/%d, %d pending", s, totalCount, p), 97 + 1.9 * math.clamp(s / math.max(totalCount, 1), 0, 1))
            if SPRB_NoLocal() and tick() - (SPRB_SetT or 0) >= 5 then
                SPRB_SetT = tick()
                SPRB_Log(string.format("  oturma t=%5.1f sn: %d/%d gercekten yerinde (1.5 stud icinde), bekleyen istek %d", tick() - startT, s, totalCount, p))
            end
            task.wait(1)
            s = countSettled()
        end
        SPRB_Log(string.format("oturma: yerine oturan %d / %d | bekleyen istek %d | %.1f sn | %s",
            s, totalCount, SPRB_Pending or 0, tick() - startT, why))
        if SPRB_DeferPaint and #SPRB_DeferPaint > 0 and not stopBuild then
            -- SPRB 50: toplu sira: boya simdi (sunucu olcekleri bitirdi, boya hizli cevaplanir)
            local dpl = SPRB_DeferPaint
            SPRB_DeferPaint = nil
            updProg("Painting " .. #dpl .. " blocks (after settle)...", 97)
            local tsp = tick()
            SPRB_Gecis("olcek", "boya", "bekleyen olcek " .. tostring(SPRB_Pending or 0) .. " | yerine oturan " .. tostring(s) .. "/" .. tostring(totalCount) .. " | sebep: " .. tostring(why))
            batchPaintSync(dpl, 5000, 0.3)   -- SPRB 54: 5000'erli parcalar, aralarinda 0.3 sn
            task.wait(0.2)
            while (SPRB_PaintLive or 0) > 0 and tick() - tsp < 30 and not stopBuild do task.wait(0.1) end
            SPRB_Log(string.format("toplu sira: boya oturmadan sonra gitti (5000'erli %d parca, 0.3 sn ara): %d blok, %.1f sn%s", math.ceil(#dpl / 5000), #dpl, tick() - tsp,
                (SPRB_PaintLive or 0) > 0 and (" | cevap bekleyen " .. SPRB_PaintLive) or " | cevaplandi"))
            SPRB_Gecis("boya", "son ayarlar", "boya cevaplandi")
        end
        -- SPRB 51: weld fix kaldirildi (son ayarlar: sabitleme/carpisma/golge asagida ayrica yapilir)
        SPRB_Log("weld fix: kaldirildi (atlandi)")
    end

    if not stopBuild and propertiesRF then
        updProg("Applying all properties post-weld-fix...", 99)
        local postAnchorOn, postAnchorOff = {}, {}
        local postCcOn, postCcOff = {}, {}
        local SPRB_pa0 = os.clock()
        for _, entry in ipairs(allStyled) do
            if os.clock() - SPRB_pa0 > 0.008 then SPRB_pa0 = SPRB_WorkYield(SPRB_pa0) end   -- SPRB 53
            if not entry.block or not entry.block.Parent or not entry.v or not entry.block:FindFirstChild("PPart") then continue end
            local v = entry.v
            local b = entry.block
            local pp = b.PPart
            local isBlock = b.Name:sub(-5) == "Block"

            local wantAnchor
            if v.Anchored ~= nil then
                wantAnchor = v.Anchored == true
            elseif not isBlock then
                wantAnchor = true
            end
            if wantAnchor ~= nil and pp.Anchored ~= wantAnchor then
                if wantAnchor then postAnchorOn[#postAnchorOn+1] = b else postAnchorOff[#postAnchorOff+1] = b end
            end

            if not isSpecialPropBlock(b.Name) then
                if v.CanCollide == false and pp.CanCollide then
                    postCcOff[#postCcOff+1] = b
                elseif v.CanCollide ~= false and not pp.CanCollide then
                    postCcOn[#postCcOn+1] = b
                end
            end
        end
        if #postAnchorOn > 0 then pcall(function() SPRB_Inv(propertiesRF, "Anchored", postAnchorOn) end) end
        task.wait(0.05)
        if #postAnchorOff > 0 then pcall(function() SPRB_Inv(propertiesRF, "Anchored", postAnchorOff) end) end
        task.wait(0.05)
        if #postCcOn > 0 then pcall(function() SPRB_Inv(propertiesRF, "Collision", postCcOn) end) end
        task.wait(0.05)

        local postTranspGroups = {}
        local postShadowGroups = {}
        local SPRB_shAll, SPRB_shNeed = 0, 0
        local SPRB_pb0 = os.clock()
        for _, entry in ipairs(allStyled) do
            if os.clock() - SPRB_pb0 > 0.008 then SPRB_pb0 = SPRB_WorkYield(SPRB_pb0) end   -- SPRB 53
            if not entry.block or not entry.block.Parent or not entry.v or not entry.block:FindFirstChild("PPart") then continue end
            local v = entry.v
            local b = entry.block
            if v.Transparency ~= nil and not isSpecialPropBlock(b.Name) then
                local t = tonumber(v.Transparency)
                if t then t = math.clamp(t, 0, 1) end
                if t and SPRB_NeedTransp(b, t) then
                    local tStr = tostring(math.floor(t * 100 + 0.5))
                    postTranspGroups[tStr] = postTranspGroups[tStr] or {}
                    table.insert(postTranspGroups[tStr], b)
                end
            end
            if v.ShowShadow ~= nil then
                local val = v.ShowShadow == true
                SPRB_shAll = SPRB_shAll + 1
                -- SPRB 50: golgesi zaten dogru olan blok gonderilmez
                local cur = nil
                pcall(function() cur = b.PPart.CastShadow end)
                if cur ~= val then
                    SPRB_shNeed = SPRB_shNeed + 1
                    local key = val and "1" or "0"
                    postShadowGroups[key] = postShadowGroups[key] or {}
                    table.insert(postShadowGroups[key], b)
                end
            end
        end
        for valKey, blocks in pairs(postTranspGroups) do
            if #blocks > 0 then pcall(function() SPRB_Inv(propertiesRF, "Transparency", blocks, valKey) end) end
            task.wait(0.05)
        end
        SPRB_Log(string.format("golge: degismesi gereken %d / %d blok (digerleri zaten dogru, gonderilmedi)", SPRB_shNeed, SPRB_shAll))
        -- SPRB 49: golge istegi parcalara bolunur (sunucudan 50 bin degisiklik bir anda gelip donmasin)
        do
            local cn = math.clamp(math.floor(tonumber(SPRB_ChunkN) or 2000), 200, 50000)
            local live, nP, ts = 0, 0, tick()
            for valKey, blocks in pairs(postShadowGroups) do
                for s = 1, #blocks, cn do
                    if stopBuild then break end
                    local part = {}
                    for k = s, math.min(s + cn - 1, #blocks) do part[#part + 1] = blocks[k] end
                    live = live + 1
                    nP = nP + 1
                    task.spawn(function()
                        pcall(function() SPRB_Inv(propertiesRF, "Cast shadow", part, valKey) end)
                        live = live - 1
                    end)
                    task.wait(0.15)
                end
            end
            local tw = tick()
            while live > 0 and tick() - tw < 6 and not stopBuild do task.wait(0.05) end
            if nP > 0 then SPRB_Log(string.format("golge: %d parca (%d'erli), %.1f sn%s", nP, cn, tick() - ts, live > 0 and (" | cevap bekleyen " .. live) or "")) end
        end
        if #postCcOff > 0 then
            for i = 1, #postCcOff, 50 do
                local chunk = {}
                for j = i, math.min(i + 49, #postCcOff) do chunk[#chunk+1] = postCcOff[j] end
                pcall(function() SPRB_Inv(propertiesRF, "Collision", chunk) end)
            end
            task.wait(0.1)
        end
        updProg("Properties applied", 99)
    end

    if #styledPistons > 0 and propertiesRF and not stopBuild then
        updProg("Piston transparency...", 99)
        local pDone = 0
        for _, entry in ipairs(styledPistons) do
            if stopBuild then break end
            if entry.block and entry.v and entry.v.Transparency ~= nil and entry.block.Name == "Piston" and entry.block:FindFirstChild("PPart") then
                local transparency = tonumber(entry.v.Transparency)
                if transparency then transparency = math.clamp(transparency, 0, 1) end
                if transparency and SPRB_NeedTransp(entry.block, transparency) then
                    pcall(function()
                        firePropertyRF(propertiesRF, "Transparency", {entry.block}, tostring(math.floor(transparency * 100 + 0.5)))
                    end)
                    pDone = pDone + 1
                end
            end
            if pDone > 0 and pDone % 30 == 0 then task.wait() end
        end
        if pDone > 0 then
            task.wait(0.3)
            updProg("Piston transparency done (" .. pDone .. ")", 99)
        end
    end


    if not stopBuild and propertiesRF then
        local hingeTranspDone = 0
        for _, entry in ipairs(allStyled) do
            if stopBuild then break end
            if entry.block and entry.v and entry.v.Transparency ~= nil and entry.block.Name == "Hinge" and entry.block:FindFirstChild("PPart") then
                local transparency = tonumber(entry.v.Transparency)
                if transparency then transparency = math.clamp(transparency, 0, 1) end
                if transparency and SPRB_NeedTransp(entry.block, transparency) then
                    pcall(function()
                        firePropertyRF(propertiesRF, "Transparency", {entry.block}, tostring(math.floor(transparency * 100 + 0.5)))
                    end)
                    hingeTranspDone = hingeTranspDone + 1
                end
            end
            if hingeTranspDone > 0 and hingeTranspDone % 30 == 0 then task.wait() end
        end
        if hingeTranspDone > 0 then
            task.wait(0.3)
            updProg("Hinge transparency done (" .. hingeTranspDone .. ")", 99)
        end
    end


    if not stopBuild and propertiesRF then
        local brsTranspDone = 0
        for _, entry in ipairs(allStyled) do
            if stopBuild then break end
            if entry.block and entry.v and entry.v.Transparency ~= nil and isRotateConstraintBlock(entry.block.Name) and entry.block:FindFirstChild("PPart") then
                local transparency = tonumber(entry.v.Transparency)
                if transparency then transparency = math.clamp(transparency, 0, 1) end
                if transparency and SPRB_NeedTransp(entry.block, transparency) then
                    pcall(function()
                        firePropertyRF(propertiesRF, "Transparency", {entry.block}, tostring(math.floor(transparency * 100 + 0.5)))
                    end)
                    brsTranspDone = brsTranspDone + 1
                end
            end
            if brsTranspDone > 0 and brsTranspDone % 30 == 0 then task.wait() end
        end
        if brsTranspDone > 0 then
            task.wait(0.3)
            updProg("Bar/Rope/Spring transparency done (" .. brsTranspDone .. ")", 99)
        end
    end


    if not stopBuild and propertiesRF then
        local ccOffConstraint = {}
        for _, entry in ipairs(allStyled) do
            if entry.block and entry.block.Parent and entry.block:FindFirstChild("PPart") then
                local b = entry.block
                local v = entry.v
                if isSpecialPropBlock(b.Name) and v and v.CanCollide == false then
                    if b.PPart.CanCollide then
                        ccOffConstraint[#ccOffConstraint+1] = b
                    end
                end
            end
        end
        if #ccOffConstraint > 0 then
            updProg("Disabling collision on " .. #ccOffConstraint .. " constraint blocks...", 99)
            for i = 1, #ccOffConstraint, 50 do
                local chunk = {}
                for j = i, math.min(i + 49, #ccOffConstraint) do
                    chunk[#chunk+1] = ccOffConstraint[j]
                end
                pcall(function() SPRB_Inv(propertiesRF, "Collision", chunk) end)
            end
            task.wait(0.1)
        end
    end

    if not stopBuild and SPRB_PList and #SPRB_PList > 0 and SPRB_OPT and SPRB_OPT.fastPiston then
        updProg("Final piston check...", 99)
        task.wait(0.5)
        local acik, kapali, olcmez, duzeltilen = 0, 0, 0, 0
        local kapaliList = {}
        for _, pd in ipairs(SPRB_PList) do
            if pd.block and pd.block.Parent then
                local f = SPRB_PistonForward(pd.block)
                if f == true then acik = acik + 1
                elseif f == false then kapali = kapali + 1 kapaliList[#kapaliList + 1] = pd
                else olcmez = olcmez + 1 end
            end
        end
        -- sadece Forward kesin false olanlar yeniden acilir (olculemeyene dokunulmaz)
        for _, pd in ipairs(kapaliList) do
            if stopBuild then break end
            activatePistonViaQueue(pd.block, pd.SPRB_btn)
            if SPRB_WaitPiston(pd.block, pd.SPRB_rel0) then duzeltilen = duzeltilen + 1 end
        end
        SPRB_Log(string.format("son piston kontrolu: %d acik, %d kapali (%d yeniden acildi), %d olculemedi", acik, kapali, duzeltilen, olcmez))
    end
    if not stopBuild and SPRB_NoLocal() and #allStyled > 0 then
        updProg("Verifying blocks (waiting server)...", 99)
        local tw = tick()
        while (SPRB_Pending or 0) > 0 and tick() - tw < 30 and not stopBuild do task.wait(0.5) end
        task.wait(2)   -- sunucudan son konumlar gelsin
        updProg("Verifying " .. #allStyled .. " blocks...", 99)
        local okv, ev = pcall(SPRB_VerifyBuild, allStyled, total, function(msg) updProg(msg, 99) end)
        if not okv then SPRB_Log("DOGRULAMA HATASI: " .. tostring(ev)) end
    end
    SPRB_PList = nil
    updProg(stopBuild and "Stopped" or "Done! " .. total .. " blocks", 100)
    isBuilding = false
    pcall(function()
        local settingsFolder = LocalPlayer:FindFirstChild("Settings")
        if settingsFolder then
            local sbVal = settingsFolder:FindFirstChild("ShareBlocks")
            if sbVal then
                sbVal.Value = shareBlocksOriginal
            end
        end
    end)
    return true, placedById
end



local recentlyPlacedBlocks = {}

local function clearPreview()
    SPRB_PrevTok = (SPRB_PrevTok or 0) + 1
    do
        -- SPRB 45: cok parca varsa parca parca sil (donmasin)
        local list = PreviewFolder:GetChildren()
        if #list > 3000 then
            for _, o in ipairs(list) do o.Parent = nil end
            task.spawn(function()
                for i, o in ipairs(list) do
                    pcall(function() o:Destroy() end)
                    if i % 3000 == 0 then task.wait() end
                end
            end)
        else
            for _, o in ipairs(list) do o:Destroy() end
        end
    end
    for _, b in pairs(selectionBoxes) do if b then pcall(function() b:Destroy() end) end end
    previewParts = {}
    selectionBoxes = {}
    previewActive = false
    selectedObjectName = nil
    if updatePreviewButtonGlobal then updatePreviewButtonGlobal() end
end

local function createPreview(buildData, selBlock)
    clearPreview()
    local myZone = getPlayerZone(LocalPlayer)
    if not myZone then return false end
    SPRB_PrevTok = (SPRB_PrevTok or 0) + 1
    local tok = SPRB_PrevTok
    local sc = Settings.buildScale
    local off = Vector3.new(Settings.buildOffsetX, Settings.buildOffsetY, Settings.buildOffsetZ)
    local targetT = Settings.previewTransparency
    -- SPRB 45: once butun bloklar listelenir, asagidan yukari siralanir
    local items = {}
    for blockName, blocks in pairs(buildData) do
        local tmpl = BuildingParts:FindFirstChild(blockName)
        if tmpl and tmpl:FindFirstChild("PPart") then
            for _, bi in pairs(blocks) do
                local okc, relCF = pcall(getBlockCF, bi)
                if okc and relCF then
                    local pos = (relCF.Position * sc) + off
                    items[#items + 1] = {n = blockName, t = tmpl, bi = bi, cf = myZone.CFrame:ToWorldSpace(CFrame.new(pos) * (relCF - relCF.Position)), y = pos.Y}
                end
            end
        end
    end
    table.sort(items, function(a, b) return a.y < b.y end)
    previewActive = true   -- yuklenirken Preview'e basmak iptal eder
    if updatePreviewButtonGlobal then updatePreviewButtonGlobal() end
    local offs = {}   -- tur basina bir kez: parcalarin PPart'a gore yeri (GetDescendants sirasiyla)
    local created, tFrame, tStat = 0, os.clock(), 0
    for _, it in ipairs(items) do
        if SPRB_PrevTok ~= tok or not previewActive then return false end
        local pb = it.t:Clone()
        local pp = pb:FindFirstChild("PPart")
        if pp then
            local desc = pb:GetDescendants()
            local o = offs[it.n]
            if not o then
                o = {}
                for i, d in ipairs(desc) do
                    if (d:IsA("BasePart") or d:IsA("UnionOperation")) and d ~= pp then o[i] = pp.CFrame:ToObjectSpace(d.CFrame) end
                end
                offs[it.n] = o
            end
            local worldCF = it.cf
            pp.CFrame = worldCF
            for i, d in ipairs(desc) do
                if d:IsA("BasePart") or d:IsA("UnionOperation") then
                    if d ~= pp and o[i] then pcall(function() d.CFrame = worldCF * o[i] end) end
                    d.Transparency = targetT
                    d.CanCollide = false
                    d.Anchored = true
                    pcall(function() d.CastShadow = false end)
                end
            end
            local bi = it.bi
            local rawSize = bi.Size or bi.size
            if rawSize and rawSize ~= "" then pcall(function() pp.Size = strV3(rawSize) * sc end) end
            local rawCol = bi.Col or bi.Color or bi.color or bi.col
            if rawCol and rawCol ~= "" then pcall(function() pp.Color = strCol(tostring(rawCol)) end) end
            pp.Transparency = targetT
            pp.CanCollide = false
            pp.Anchored = true
            pcall(function() pp.CastShadow = false end)
            pb.Name = it.n
            pb.Parent = PreviewFolder
            if selBlock and it.n == selBlock then
                local hl = Instance.new("Highlight")
                hl.Adornee = pp
                hl.FillColor = Color3.fromRGB(255,255,255)
                hl.OutlineColor = Color3.fromRGB(255,255,255)
                hl.FillTransparency = 0.7
                hl.OutlineTransparency = 0.3
                hl.Parent = pp
                selectionBoxes[it.n] = hl
            end
            table.insert(previewParts, pb)
            created = created + 1
        else
            pb:Destroy()
        end
        -- kare butcesi: ~6 ms is, sonra bir kare bekle (FPS sabit kalsin)
        if os.clock() - tFrame > 0.006 then
            if os.clock() - tStat > 0.25 then
                tStat = os.clock()
                pcall(setStatus, string.format("  Preview %d / %d", created, #items))
            end
            task.wait()
            tFrame = os.clock()
        end
    end
    pcall(setStatus, string.format("  Preview %d blocks", created))
    if updatePreviewButtonGlobal then updatePreviewButtonGlobal() end
    if updateBlocksDisplayGlobal then updateBlocksDisplayGlobal() end
    return true
end

local function updateSelectionHighlight(blockName)
    for _, b in pairs(selectionBoxes) do if b then pcall(function() b:Destroy() end) end end
    selectionBoxes = {}
    if blockName then
        for _, p in pairs(previewParts) do
            if p.Name == blockName and p:FindFirstChild("PPart") then
                local hl = Instance.new("Highlight")
                hl.Adornee = p.PPart
                hl.FillColor = Color3.fromRGB(255,255,255)
                hl.OutlineColor = Color3.fromRGB(255,255,255)
                hl.FillTransparency = 0.7
                hl.OutlineTransparency = 0.3
                hl.Parent = p.PPart
                selectionBoxes[blockName] = hl
                break
            end
        end
    end
end

local preTerminateCallbacks = {}

local function terminateScript(screenGui)
    for _, fn in ipairs(preTerminateCallbacks) do pcall(fn) end
    stopBuild = true

    pcall(function()
        local sf = LocalPlayer:FindFirstChild("Settings")
        if sf then
            local sb = sf:FindFirstChild("ShareBlocks")
            if sb then sb.Value = shareBlocksOriginal end
        end
    end)
    pcall(function()
        workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
        LocalPlayer.CameraMaxZoomDistance = 400
        LocalPlayer.CameraMinZoomDistance = 0.5
    end)
    clearPreview()

    pcall(function()
        local shpf = workspace:FindFirstChild("ShapePreview")
        if shpf then shpf:Destroy() end
    end)

    pcall(function()
        local explSound = Instance.new("Sound")
        explSound.SoundId = UISoundConfig.explode
        explSound.Volume = 2
        explSound.Parent = SoundService
        explSound:Play()
        task.delay(3, function() pcall(function() explSound:Destroy() end) end)
    end)

    local mf = screenGui and screenGui:FindFirstChild("MainFrame")
    if mf then
        task.spawn(function()

            local t = TweenService:Create(mf, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(255,40,20)})
            t:Play() ; task.wait(0.1)

            local origPos = mf.Position
            for shakeStep = 1, 8 do
                local offsetX = math.random(-6, 6)
                local offsetY = math.random(-6, 6)
                mf.Position = UDim2.new(origPos.X.Scale, origPos.X.Offset + offsetX, origPos.Y.Scale, origPos.Y.Offset + offsetY)
                task.wait(0.03)
            end
            mf.Position = origPos

            local explRing = Instance.new("Frame")
            explRing.Size = UDim2.new(0, 20, 0, 20)
            explRing.Position = UDim2.new(0.5, -10, 0.5, -10)
            explRing.BackgroundColor3 = Color3.fromRGB(255, 120, 30)
            explRing.BackgroundTransparency = 0.3
            explRing.BorderSizePixel = 0
            explRing.ZIndex = 999
            local ringCorner = Instance.new("UICorner"); ringCorner.CornerRadius = UDim.new(1, 0); ringCorner.Parent = explRing
            explRing.Parent = mf
            TweenService:Create(explRing, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.new(2, 0, 2, 0),
                Position = UDim2.new(-0.5, 0, -0.5, 0),
                BackgroundTransparency = 1,
            }):Play()
            task.wait(0.35)
            pcall(function() explRing:Destroy() end)

            TweenService:Create(mf, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
                Size = UDim2.new(0, 8, 0, 8),
                Position = UDim2.new(0.5, -4, 0.5, -4),
                BackgroundTransparency = 1,
            }):Play()
            task.wait(0.3)
            pcall(function() screenGui:Destroy() end)
        end)
        task.wait(0.7)
    else
        pcall(function() if screenGui then screenGui:Destroy() end end)
    end
    pcall(function()
        local cg = game:GetService("CoreGui")
        for _, o in pairs(cg:GetChildren()) do
            if o.Name:find("SPRB") or o.Name:find("CScript_") or o.Name:find("KnifeHUD_SPRB") then
                pcall(function() o:Destroy() end)
            end
        end
    end)
    pcall(function()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then
            for _, o in pairs(pg:GetChildren()) do
                if o.Name:find("SPRB") or o.Name:find("CScript_") or o.Name:find("KnifeHUD_SPRB") then
                    pcall(function() o:Destroy() end)
                end
            end
        end
    end)
    stopBuild = false
    isBuilding = false
    setStatus = function() end
end

local UI = nil
local rebuildUI = nil

local function addResizeGripLine(parent, i, color)
    local line = Instance.new("Frame")
    line.Size = UDim2.new(0, 10 - (i * 2), 0, 1)
    line.Position = UDim2.new(1, -12 + (i * 3), 1, -3 - (i * 4))
    line.Rotation = -45
    line.BackgroundColor3 = color
    line.BackgroundTransparency = 0.35
    line.BorderSizePixel = 0
    line.ZIndex = 119
    line.Parent = parent
end

local function createOpenButton(screenGui, textColor)
    local openBtn = Instance.new("TextButton")
    openBtn.Name = "OpenBtn"
    openBtn.Size = UDim2.new(0, 48, 0, 48)
    openBtn.Position = UDim2.new(0, 8, 1, -64)
    openBtn.BackgroundColor3 = Colors.Panel
    openBtn.BackgroundTransparency = 0.2
    openBtn.BorderSizePixel = 0
    openBtn.Text = "Mr.Luk"
    openBtn.TextColor3 = textColor
    openBtn.TextSize = 13
    openBtn.Font = Enum.Font.GothamBold
    openBtn.ZIndex = 100
    openBtn.Visible = false
    openBtn.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 3)
    corner.Parent = openBtn

    local stroke = Instance.new("UIStroke")
    stroke.Color = Colors.Border
    stroke.Thickness = 2
    stroke.Parent = openBtn

    return openBtn
end

local function createResizeGrip(mainFrame, color)
    local grip = Instance.new("Frame")
    grip.Name = "ResizeGrip"
    grip.Size = UDim2.new(0, 16, 0, 16)
    grip.Position = UDim2.new(1, -18, 1, -18)
    grip.BackgroundTransparency = 1
    grip.ZIndex = 119
    grip.Parent = mainFrame

    for i = 1, 3 do
        addResizeGripLine(grip, i, color)
    end
end

local function bindWindowButtons(closeBtn, openBtn, showGUI, hideGUI)
    closeBtn.MouseButton1Click:Connect(function()
        task.spawn(hideGUI)
    end)

    openBtn.MouseButton1Click:Connect(function()
        openBtn.Visible = false
        showGUI()
    end)
end

local farmState = {
    active = false, runs = 0, earned = 0, startTime = 0, totalTime = 0,
    positions = {
        Vector3.new(-61.26, 69.78, 1273.84),
        Vector3.new(-48.86, 85.36, 1441.15),
        Vector3.new(-46.04, 72.56, 2211.08),
        Vector3.new(-67.08, 72.74, 3726.19),
        Vector3.new(-55.31, 82.60, 4523.01),
        Vector3.new(-52.80, 116.90, 5937.94),
        Vector3.new(-62.71, 82.72, 6709.27),
        Vector3.new(-53.46, 94.83, 8241.62),
        Vector3.new(-56.53, -362.03, 9486.16),
    }
}
local function getGold()
    local dv = LocalPlayer:FindFirstChild("Data")
    if dv then local g = dv:FindFirstChild("Gold") if g then return g.Value end end
    return 0
end
local function fmtTime(s)
    s = math.floor(s)
    local h = math.floor(s / 3600) local m = math.floor((s % 3600) / 60)
    if h > 0 then return string.format("%d:%02d:%02d", h, m, s % 60) end
    return string.format("%d:%02d", m, s % 60)
end
local function getFarmStats()
    local elapsed = farmState.active and (tick() - farmState.startTime + farmState.totalTime) or farmState.totalTime
    local hrs = elapsed / 3600
    return { active = farmState.active, runs = farmState.runs, earned = farmState.earned, time = fmtTime(elapsed), rate = hrs > 0.01 and math.floor(farmState.earned / hrs) or 0 }
end

local _toggleTGFarm = nil
local _farmTgBtnRef = nil
local Lang = {
    en = {
        Build = "Build", Convert = "Convert", Schematic = "Schematic",
        Misc = "Misc", Settings = "Settings",
        Import = "Import", Export = "Export", Clear = "Clear",
        BuildIt = "Build", Stop = "Stop", Preview = "Preview",
        AutoPreview = "Auto Preview", ShowCounts = "Show Counts",
        ReplaceTool = "Give Change Tool", PaintPlus = "Give Paint+",
        DragonH = "Dragon Harpoon", CookieW = "Cookie Wheels",
        PineT = "Buy Pine Tree",
        EasterTP = "Easter Event Place", ChristmasTP = "Christmas Event Place",
        TestTP = "Test Place",
        PaintPlusTitle = "Paint+", ResetSel = "Reset",
        SelectedBlock = "SELECTED BLOCK", Colors = "COLORS",
        FromColor = "FROM Color", ToColor = "TO Color",
        Transparency = "Transparency",
        Actions = "ACTIONS",
        SwapColor = "Color Swap", PaintMat = "Paint Material",
        PaintAll = "Paint ALL", RandColors = "Random Colors",
        RandPerMat = "Random per Mat", SetTransp = "Set Transparency",
        PaintSingle = "Paint Single", InvertColors = "Invert FROM/TO",
        CopyToFrom = "TO = FROM", RandSaturated = "Random Saturated",
        ClickToSelect = "Click a block to select",
        None = "None", BackpackTools = "BACKPACK TOOLS",
        ShopPurchases = "SHOP PURCHASES", Teleports = "TELEPORTS",
        CombatUtils = "COMBAT UTILS",
        AddRemove = "Add / Remove Selected Player",
        ClearSel = "Clear Selected Players",
        NoFolder = "No folder!", NoBlocks = "No blocks!",
        NeedPaint = "Need Paint tool!", NeedProps = "Need Properties!",
        SelectBlock = "Select a block!", NoMatching = "No matching!",
        SelectionCleared = "Selection cleared",
        Selected = "Selected: ",
        Done = "Done: ",
        Painting = "Painting ", Swapping = "Swapping ",
        Randomizing = "Randomizing ", ColoringByMat = "Coloring by mat...",
        SettingTransp = "Setting transparency...",
        Saturating = "Saturating ",
        ColorsInverted = "Colors inverted",
        TOCopied = "TO copied from FROM",
    },

}





local function createUI()

    tween = nil; bump = nil; stylizeCard = nil; makeTab = nil
    makeBtn = nil; makeInput = nil; makeLabel = nil; makeSlider = nil
    makeColorPicker = nil; makeNumInput = nil; makeDropdown = nil
    makeExSub = nil; makeBuildSub = nil

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "SPRBBuilder"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.IgnoreGuiInset = true

    local DropdownLayer = Instance.new("Frame")
    DropdownLayer.Name = "DropdownLayer"
    DropdownLayer.Size = UDim2.new(1, 0, 1, 0)
    DropdownLayer.BackgroundTransparency = 1
    DropdownLayer.BorderSizePixel = 0
    DropdownLayer.ZIndex = 500
    DropdownLayer.Parent = ScreenGui
    local activeDropdownClose = nil

    local baseW = 640
    local baseH = 360

    local isMobileMode = Settings.mobileMode
    if isMobileMode then Settings.uiScale = math.min(Settings.uiScale, 0.78) end
    syncColors()

    function tween(obj, ti, props)
        return TweenService:Create(obj, ti, props)
    end

    function bump(btn, scale)
        local uiScale = btn:FindFirstChild("HoverScale")
        if not uiScale then
            uiScale = Instance.new("UIScale")
            uiScale.Name = "HoverScale"
            uiScale.Scale = 1
            uiScale.Parent = btn
        end
        tween(uiScale, TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale = scale}):Play()
    end

    function stylizeCard(obj, bgColor, strokeColor, corner)
        obj.BackgroundColor3 = bgColor or Colors.Panel
        obj.BorderSizePixel = 0
        local c = obj:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, corner or 3)
        c.Parent = obj
        local s = obj:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
        s.Color = strokeColor or Colors.Border
        s.Transparency = 0.82
        s.Thickness = 1
        s.Parent = obj
        return c, s
    end

    local OpenBtn = nil
    local MinBtn = nil
    local TabsBar = nil
    local ContentArea = nil
    local updateTabSizes = nil
    local refreshContentCanvases = nil
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, baseW * Settings.uiScale, 0, baseH * Settings.uiScale)
    MainFrame.Position = UDim2.new(0.5, -(baseW*Settings.uiScale)/2, 0.5, -(baseH*Settings.uiScale)/2)
    MainFrame.BackgroundColor3 = Colors.BG
    MainFrame.BackgroundTransparency = Settings.guiTransparency
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.ClipsDescendants = true
    MainFrame.Visible = false
    MainFrame.Parent = ScreenGui
    local minimized = Settings.uiMinimized == true
    local MIN_WINDOW_W = isMobileMode and 300 or 380
    local MIN_WINDOW_H = isMobileMode and 280 or 300

    local function clampFramePosition(x, y, width, height)
        local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local maxX = math.max(0, viewport.X - width)
        local maxY = math.max(0, viewport.Y - height)
        return math.clamp(x, 0, maxX), math.clamp(y, 0, maxY)
    end

    local function clampFrameSize(width, height)
        local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local maxW = math.max(MIN_WINDOW_W, viewport.X - 12)
        local maxH = math.max(MIN_WINDOW_H, viewport.Y - 12)
        return math.clamp(width, MIN_WINDOW_W, maxW), math.clamp(height, MIN_WINDOW_H, maxH)
    end

    local function getTargetSize()
        local width = tonumber(Settings.windowWidth)
        local height = tonumber(Settings.windowHeight)
        if not width or width < 0 then width = baseW * Settings.uiScale end
        if not height or height < 0 then height = baseH * Settings.uiScale end
        width, height = clampFrameSize(width, height)
        if minimized then height = 44 end
        return width, height
    end

    local function getStoredPosition(width, height)
        local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local x = tonumber(Settings.windowPosX)
        local y = tonumber(Settings.windowPosY)
        if x == nil or y == nil or x < 0 or y < 0 then
            x = (viewport.X - width) / 2
            y = (viewport.Y - height) / 2
        end
        return clampFramePosition(x, y, width, height)
    end

    local function saveFramePosition(x, y)
        Settings.windowPosX = math.floor(x + 0.5)
        Settings.windowPosY = math.floor(y + 0.5)
    end

    local function saveFrameSize(width, height)
        if minimized then return end
        width, height = clampFrameSize(width, height)
        Settings.windowWidth = math.floor(width + 0.5)
        Settings.windowHeight = math.floor(height + 0.5)
    end
    local MFCorner = Instance.new("UICorner")
    MFCorner.CornerRadius = UDim.new(0, 6)
    MFCorner.Parent = MainFrame

    local MFStroke = Instance.new("UIStroke")
    MFStroke.Color = Colors.Border
    MFStroke.Transparency = 0.78
    MFStroke.Thickness = 1
    MFStroke.Parent = MainFrame

    local function showGUI()
        playUISound(UISoundConfig.open)
        MainFrame.Visible = true
        local targetW, targetH = getTargetSize()
        local targetX, targetY = getStoredPosition(targetW, targetH)
        local startW = targetW * 0.24
        local startH = 44
        local startX = 0
        local startY = 0
        local startXO = targetX + (targetW / 2) - (startW / 2)
        local startYO = targetY + (targetH / 2) - (startH / 2)
        if OpenBtn and OpenBtn.Parent then
            local ap = OpenBtn.AbsolutePosition
            local as = OpenBtn.AbsoluteSize
            startXO = ap.X + (as.X / 2) - (startW / 2)
            startYO = ap.Y + (as.Y / 2) - (startH / 2)
        end
        MainFrame.Size = UDim2.new(0, startW, 0, startH)
        MainFrame.Position = UDim2.new(startX, startXO, startY, startYO)
        MainFrame.BackgroundTransparency = 1
        MainFrame.Rotation = 0
        if TabsBar then TabsBar.Visible = false end
        if ContentArea then ContentArea.Visible = false end
        if MinBtn then MinBtn.Text = minimized and "+" or "-" end
        local openTween = tween(MainFrame, TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, targetW, 0, targetH),
            Position = UDim2.new(0, targetX, 0, targetY),
            BackgroundTransparency = Settings.guiTransparency,
            Rotation = 0
        })
        openTween:Play()
        openTween.Completed:Connect(function()
            if not MainFrame.Visible then return end
            if TabsBar then TabsBar.Visible = not minimized end
            if ContentArea then ContentArea.Visible = not minimized end
            if updateTabSizes then updateTabSizes() end
            if refreshContentCanvases then refreshContentCanvases() end
            MainFrame.Rotation = 0
            applyWindowBackground(MainFrame)
        end)
        local boot = Instance.new("Frame")
        boot.Size = UDim2.new(1, 0, 1, 0)
        boot.BackgroundColor3 = Colors.BG
        boot.BorderSizePixel = 0
        boot.ZIndex = 40
        boot.Parent = MainFrame
        tween(boot, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
        task.delay(0.2, function()
            if boot and boot.Parent then boot:Destroy() end
        end)
    end

    local function hideGUI()
        playUISound(UISoundConfig.close)
        local endW = 44
        local endH = 44
        local currentPos = MainFrame.AbsolutePosition
        local currentSize = MainFrame.AbsoluteSize
        local pos = UDim2.new(0, currentPos.X + (currentSize.X / 2) - 22, 0, currentPos.Y + (currentSize.Y / 2) - 22)
        if OpenBtn and OpenBtn.Parent then
            OpenBtn.Visible = true
            OpenBtn.TextTransparency = 1
            OpenBtn.BackgroundTransparency = 1
            OpenBtn.Position = UDim2.new(0, 8, 1, -64)
            local ap = OpenBtn.AbsolutePosition
            local as = OpenBtn.AbsoluteSize
            pos = UDim2.new(0, ap.X + (as.X / 2) - (endW / 2), 0, ap.Y + (as.Y / 2) - (endH / 2))
        end
        tween(MainFrame, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            Size = UDim2.new(0, endW, 0, endH),
            Position = pos,
            BackgroundTransparency = 1,
            Rotation = 0
        }):Play()
        if OpenBtn then
            tween(OpenBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundTransparency = 0.2,
                TextTransparency = 0
            }):Play()
        end
        task.wait(0.23)
        MainFrame.Visible = false
    end

    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 44)
    Header.BackgroundColor3 = Colors.PanelElevated
    Header.BackgroundTransparency = 0.02
    Header.BorderSizePixel = 0
    Header.ZIndex = 2
    Header.Parent = MainFrame

    local HCorner = Instance.new("UICorner")
    HCorner.CornerRadius = UDim.new(0, 6)
    HCorner.Parent = Header

    local HeaderStroke = Instance.new("UIStroke")
    HeaderStroke.Color = Colors.Border
    HeaderStroke.Transparency = 0.88
    HeaderStroke.Thickness = 1
    HeaderStroke.Parent = Header

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(0.68, 0, 0, 32)
    Title.Position = UDim2.new(0, 12, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "Mr.Luk // V5.1"
    Title.TextColor3 = Colors.Text
    Title.TextSize = 24
    Title.Font = Enum.Font.GothamBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.ZIndex = 3
    Title.Parent = Header

    local headerGrad = Instance.new("UIGradient")
    headerGrad.Name = "SPRB_HeaderGrad"
    headerGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Settings.primaryColor),
        ColorSequenceKeypoint.new(1.0, Settings.secondaryColor)
    })
    headerGrad.Rotation = 90
    headerGrad.Parent = Header

    local function makeHeaderBtn(txt, xOff)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 30, 0, 30)
        b.Position = UDim2.new(1, xOff, 0.5, -15)
        b.BackgroundColor3 = Colors.Panel
        b.BackgroundTransparency = 0
        b.BorderSizePixel = 0
        b.Text = txt
        b.TextColor3 = Colors.Text
        b.TextSize = 15
        b.Font = Enum.Font.GothamBold
        b.ZIndex = 4
        b.Parent = Header
        stylizeCard(b, Colors.Panel, Colors.Border, 6)
        local hScale = Instance.new("UIScale"); hScale.Scale = 1; hScale.Parent = b
        b.MouseEnter:Connect(function()
            tween(b, TweenInfo.new(0.12), {BackgroundColor3 = Colors.PanelElevated}):Play()
            tween(hScale, TweenInfo.new(0.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale = 1.1}):Play()
        end)
        b.MouseLeave:Connect(function()
            tween(b, TweenInfo.new(0.12), {BackgroundColor3 = Colors.Panel}):Play()
            tween(hScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1}):Play()
        end)
        b.MouseButton1Click:Connect(function()
            playUISound(UISoundConfig.click)
            tween(hScale, TweenInfo.new(0.06, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale = 0.9}):Play()
            task.wait(0.06)
            tween(hScale, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1.1}):Play()
        end)
        return b
    end

    MinBtn = makeHeaderBtn("-", -66)
    local CloseBtn = makeHeaderBtn("X", -34)

    TabsBar = Instance.new("Frame")
    TabsBar.Size = UDim2.new(0, 82, 1, -60)
    TabsBar.Position = UDim2.new(0, 10, 0, 52)
    TabsBar.BackgroundColor3 = Colors.PanelSoft
    TabsBar.BackgroundTransparency = Settings.guiTransparency or 0.15
    TabsBar.BorderSizePixel = 0
    TabsBar.ClipsDescendants = true
    TabsBar.Parent = MainFrame
    stylizeCard(TabsBar, Colors.PanelSoft, Colors.Border, 4)

    local TBLayout = Instance.new("UIListLayout")
    TBLayout.FillDirection = Enum.FillDirection.Vertical
    TBLayout.Padding = UDim.new(0, 4)
    TBLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    TBLayout.Parent = TabsBar

    local TBPad = Instance.new("UIPadding")
    TBPad.PaddingLeft = UDim.new(0,6)
    TBPad.PaddingRight = UDim.new(0,6)
    TBPad.PaddingTop = UDim.new(0,6)
    TBPad.PaddingBottom = UDim.new(0,6)
    TBPad.Parent = TabsBar

    ContentArea = Instance.new("Frame")
    ContentArea.Size = UDim2.new(1, -100, 1, -60)
    ContentArea.Position = UDim2.new(0, 96, 0, 52)
    ContentArea.BackgroundTransparency = 1
    ContentArea.ClipsDescendants = true
    ContentArea.Parent = MainFrame
    TabsBar.Visible = not minimized
    ContentArea.Visible = not minimized
    MinBtn.Text = minimized and "+" or "-"

    local function setScrollCanvas(scrollFrame, contentHeight, pad)
        local h = math.max(0, math.floor((contentHeight or 0) + (pad or 0)))
        scrollFrame.ScrollingDirection = Enum.ScrollingDirection.Y
        pcall(function() scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.None end)
        pcall(function() scrollFrame.ElasticBehavior = Enum.ElasticBehavior.Never end)
        scrollFrame.CanvasSize = UDim2.new(0, 0, 0, h)
        local maxScroll = math.max(0, h - scrollFrame.AbsoluteSize.Y)
        if scrollFrame.CanvasPosition.Y > maxScroll then
            scrollFrame.CanvasPosition = Vector2.new(0, maxScroll)
        end
    end

    local tabOrder = 0
    local tabButtons = {}
    updateTabSizes = function()
        if not TabsBar then return end
        local count = #tabButtons
        if count == 0 then return end
        local available = math.max(30, TabsBar.AbsoluteSize.Y - 16 - ((count - 1) * 6))
        local tabH = math.floor(math.max(30, available / count))
        for _, btn in ipairs(tabButtons) do
            if btn and btn.Parent then
                btn.Size = UDim2.new(1, 0, 0, tabH)
                btn.TextSize = math.clamp(math.floor(tabH / 4), 13, 18)
            end
        end
    end

    function makeTab(name, label)
        label = SPRB_T(label)
        tabOrder += 1
        local btn = Instance.new("TextButton")
        btn.Name = name .. "Tab"
        btn.LayoutOrder = tabOrder
        btn.Size = UDim2.new(1, 0, 0, 34)
        btn.BackgroundColor3 = Colors.PanelElevated
        btn.BackgroundTransparency = Settings.guiTransparency or 0.15
        btn.BorderSizePixel = 0
        btn.Text = label
        btn.TextColor3 = Colors.Muted
        btn.TextSize = 14
        btn.Font = Enum.Font.GothamMedium
        btn.TextXAlignment = Enum.TextXAlignment.Center
        btn.TextTruncate = Enum.TextTruncate.AtEnd
        btn.Parent = TabsBar
        tabButtons[#tabButtons + 1] = btn
        stylizeCard(btn, Colors.PanelElevated, Colors.Border, 4)
        local tScale = Instance.new("UIScale"); tScale.Scale = 1; tScale.Parent = btn
        btn.MouseEnter:Connect(function()
            if btn.TextColor3 ~= Colors.ActiveText then
                tween(btn, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = math.max(0, (Settings.guiTransparency or 0.15) - 0.1)}):Play()
                tween(tScale, TweenInfo.new(0.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale = 1.03}):Play()
            end
        end)
        btn.MouseLeave:Connect(function()
            if btn.TextColor3 ~= Colors.ActiveText then
                tween(btn, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = Settings.guiTransparency or 0.15}):Play()
                tween(tScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1}):Play()
            else
                tween(tScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1}):Play()
            end
        end)
        btn.MouseButton1Click:Connect(function()
            playUISound(UISoundConfig.click)
        end)

        local frame = Instance.new("ScrollingFrame")
        frame.Name = name .. "Frame"
        frame.Size = UDim2.new(1, -14, 1, -12)
        frame.Position = UDim2.new(0, 7, 0, 6)
        frame.BackgroundTransparency = 1
        frame.ClipsDescendants = true
        frame.ScrollBarThickness = 0
        frame.ScrollBarImageColor3 = Colors.Muted
        frame.CanvasSize = UDim2.new(0, 0, 0, 0)
        pcall(function() frame.ElasticBehavior = Enum.ElasticBehavior.Never end)
        frame.Visible = false
        frame.Parent = ContentArea

        local fl = Instance.new("UIListLayout")
        fl.Padding = UDim.new(0, 6)
        fl.SortOrder = Enum.SortOrder.LayoutOrder
        fl.Parent = frame

        local _tabResizeGuard = false
        fl:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if _tabResizeGuard then return end
            _tabResizeGuard = true
            setScrollCanvas(frame, fl.AbsoluteContentSize.Y, 16)
            task.defer(function() _tabResizeGuard = false end)
        end)

        return btn, frame
    end

    refreshContentCanvases = function()
        if not ContentArea then return end
        for _, f in pairs(ContentArea:GetChildren()) do
            if f:IsA("ScrollingFrame") then
                local layout = f:FindFirstChildOfClass("UIListLayout")
                if layout then
                    setScrollCanvas(f, layout.AbsoluteContentSize.Y, 16)
                end
            end
        end
    end

    local activeContentFrame = nil
    local tabFrameOrder = {}
    local function switchTab(frame)
        local previousFrame = activeContentFrame
        if previousFrame == frame then return end
        activeContentFrame = frame

        local prevIdx = 0
        local newIdx = 0
        for i, t in ipairs(tabFrameOrder) do
            if t == previousFrame then prevIdx = i end
            if t == frame then newIdx = i end
        end
        local goingDown = newIdx > prevIdx
        if previousFrame and previousFrame.Parent then
            local exitY = goingDown and -12 or (ContentArea.AbsoluteSize.Y + 12)
            tween(previousFrame, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 7, 0, exitY)
            }):Play()
            task.delay(0.14, function()
                if previousFrame ~= activeContentFrame and previousFrame and previousFrame.Parent then
                    previousFrame.Visible = false
                    previousFrame.Position = UDim2.new(0, 7, 0, 6)
                end
            end)
        end
        for _, f in pairs(ContentArea:GetChildren()) do
            if f:IsA("ScrollingFrame") and f ~= frame and f ~= previousFrame then
                f.Visible = false
                f.Position = UDim2.new(0, 7, 0, 6)
            end
        end
        for _, b in pairs(TabsBar:GetChildren()) do
            if b:IsA("TextButton") then
                local oldTG = b:FindFirstChild("SPRB_TabGrad")
                if oldTG then oldTG:Destroy() end
                tween(b, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    BackgroundColor3 = Colors.PanelElevated,
                    BackgroundTransparency = 0.06,
                    TextColor3 = Colors.Muted
                }):Play()
            end
        end
        frame.Visible = true
        frame.CanvasPosition = Vector2.new(0, 0)
        local enterY = goingDown and (ContentArea.AbsoluteSize.Y + 12) or -12
        frame.Position = UDim2.new(0, 7, 0, enterY)
        tween(frame, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 7, 0, 6)
        }):Play()
        local tb = TabsBar:FindFirstChild(frame.Name:gsub("Frame", "Tab"))
        if tb then

            local oldTG = tb:FindFirstChild("SPRB_TabGrad")
            if oldTG then oldTG:Destroy() end

            local tabGrad = Instance.new("UIGradient")
            tabGrad.Name = "SPRB_TabGrad"
            tabGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.0, Settings.primaryColor),
                ColorSequenceKeypoint.new(1.0, Settings.secondaryColor)
            })
            tabGrad.Rotation = 90
            tabGrad.Parent = tb
            tween(tb, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundTransparency = 0,
                TextColor3 = Colors.ActiveText
            }):Play()
        end
    end

    task.wait()
    function makeBtn(name, txt, parent, cb)
        txt = SPRB_T(txt)
        local b = Instance.new("TextButton")
        b.Name = name
        b.Size = UDim2.new(1, 0, 0, 32)
        b.BackgroundColor3 = Colors.PanelElevated
        b.BackgroundTransparency = 0
        b.BorderSizePixel = 0
        b.Text = txt
        b.TextColor3 = Colors.Text
        b.TextSize = 12
        b.Font = Enum.Font.GothamMedium
        b.Parent = parent
        local _, bs = stylizeCard(b, Colors.PanelElevated, Colors.Border, 3)
        if bs then bs.Transparency = 0.92 end
        local bScale = Instance.new("UIScale"); bScale.Scale = 1; bScale.Parent = b
        b.MouseEnter:Connect(function()
            playUISound(UISoundConfig.hover)
            tween(bs, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Transparency = 0.6, Color = Colors.ActiveBG}):Play()
            tween(bScale, TweenInfo.new(0.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale = 1.02}):Play()
        end)
        b.MouseLeave:Connect(function()
            tween(bs, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Transparency = 0.92, Color = Colors.Border}):Play()
            tween(bScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1}):Play()
        end)
        b.MouseButton1Click:Connect(function()
            playUISound(UISoundConfig.click)
            tween(b, TweenInfo.new(0.06), {BackgroundTransparency = 0.3}):Play()
            tween(bScale, TweenInfo.new(0.06, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale = 0.97}):Play()
            task.wait(0.06)
            tween(b, TweenInfo.new(0.1), {BackgroundTransparency = 0}):Play()
            tween(bScale, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1.02}):Play()
            if cb then task.spawn(cb) end
        end)
        return b
    end

    function makeInput(name, ph, parent)
        ph = SPRB_T(ph)
        local f = Instance.new("Frame")
        f.Name = name .. "Frame"
        f.Size = UDim2.new(1, 0, 0, 30)
        f.BackgroundColor3 = Colors.PanelSoft
        f.BackgroundTransparency = 0
        f.BorderSizePixel = 0
        f.Parent = parent
        local _, fs = stylizeCard(f, Colors.PanelSoft, Colors.Border, 3)
        fs.Transparency = 0.78
        local inp = Instance.new("TextBox")
        inp.Name = name
        inp.Size = UDim2.new(1, -14, 1, 0)
        inp.Position = UDim2.new(0, 7, 0, 0)
        inp.BackgroundTransparency = 1
        inp.PlaceholderText = ph
        inp.PlaceholderColor3 = Colors.Muted
        inp.Text = ""
        inp.TextColor3 = Colors.Text
        inp.TextSize = 12
        inp.Font = Enum.Font.Gotham
        inp.TextXAlignment = Enum.TextXAlignment.Left
        inp.ClearTextOnFocus = false
        inp.Parent = f
        inp.Focused:Connect(function() tween(fs, TweenInfo.new(0.12), {Color = Colors.ActiveBG, Transparency = 0.25}):Play() end)
        inp.FocusLost:Connect(function() tween(fs, TweenInfo.new(0.12), {Color = Colors.Border, Transparency = 0.78}):Play() end)
        return inp
    end

    function makeLabel(txt, parent)
        txt = SPRB_T(txt)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 20)
        l.BackgroundTransparency = 1
        l.Text = "  " .. txt
        l.TextColor3 = Colors.Muted
        l.TextSize = 11
        l.Font = Enum.Font.GothamBold
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = parent
        return l
    end

    function makeSlider(name, minV, maxV, curV, parent, lblTxt, fmtFn, onChange)
        lblTxt = SPRB_T(lblTxt)
        local cont = Instance.new("Frame")
        cont.Name = name .. "Cont"
        cont.Size = UDim2.new(1, 0, 0, 34)
        cont.Active = true
        cont.BackgroundColor3 = Colors.PanelSoft
        cont.BackgroundTransparency = 0
        cont.BorderSizePixel = 0
        cont.Parent = parent
        stylizeCard(cont, Colors.PanelSoft, Colors.Border, 3)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.42, -8, 1, 0)
        lbl.Position = UDim2.new(0, 8, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = lblTxt
        lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
        lbl.TextSize = 12
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = cont

        local valLbl = Instance.new("TextBox")
        valLbl.Name = name .. "Val"
        valLbl.Size = UDim2.new(0.28, 0, 1, 0)
        valLbl.Position = UDim2.new(0.42, 0, 0, 0)
        valLbl.BackgroundTransparency = 1
        valLbl.Text = fmtFn and fmtFn(curV) or tostring(curV)
        valLbl.TextColor3 = Colors.Text
        valLbl.TextSize = 12
        valLbl.Font = Enum.Font.GothamMedium
        valLbl.TextXAlignment = Enum.TextXAlignment.Center
        valLbl.ClearTextOnFocus = false
        valLbl.MultiLine = false
        valLbl.Parent = cont

        local currentVal = curV
        local step = (maxV - minV) <= 1 and 0.01 or (((maxV - minV) <= 10) and 0.05 or 1)

        local function applyVal(v, fire)
            currentVal = math.clamp(v, minV, maxV)
            if step >= 1 then currentVal = math.floor(currentVal + 0.5) end
            valLbl.Text = fmtFn and fmtFn(currentVal) or tostring(currentVal)
            if fire and onChange then onChange(currentVal) end
        end

        local function stepBtn(txt, xPos, delta)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0.15, -4, 0, 24)
            b.Position = UDim2.new(xPos, 0, 0.5, -12)
            b.BackgroundColor3 = Colors.PanelElevated
            b.BorderSizePixel = 0
            b.Text = txt
            b.TextColor3 = Colors.Text
            b.TextSize = 13
            b.Font = Enum.Font.GothamMedium
            b.Parent = cont
            stylizeCard(b, Colors.PanelElevated, Colors.Border, 3)
            b.MouseButton1Click:Connect(function()
                applyVal(currentVal + delta, true)
            end)
            return b
        end

        stepBtn("-", 0.70, -step)
        stepBtn("+", 0.85, step)
        valLbl.FocusLost:Connect(function()

            local raw = valLbl.Text:gsub("[^%d%.%-]", "")
            local n = tonumber(raw)
            if n then
                applyVal(n, true)
            else
                valLbl.Text = fmtFn and fmtFn(currentVal) or tostring(currentVal)
            end
        end)

        local function setVal(v)
            applyVal(v, false)
        end

        return cont, setVal, function() return currentVal end
    end

    function makeColorPicker(name, currentColor, parent, onChange)
        local cont = Instance.new("Frame")
        cont.Name = name .. "ColorPicker"
        cont.Size = UDim2.new(1, 0, 0, 24)
        cont.BackgroundTransparency = 1
        cont.Parent = parent
        cont.ClipsDescendants = true

        local mainRow = Instance.new("Frame")
        mainRow.Size = UDim2.new(1, 0, 0, 24)
        mainRow.BackgroundTransparency = 1
        mainRow.Name = "MainRow"
        mainRow.Parent = cont
        local mrl = Instance.new("UIListLayout")
        mrl.FillDirection = Enum.FillDirection.Horizontal
        mrl.Padding = UDim.new(0, 4)
        mrl.VerticalAlignment = Enum.VerticalAlignment.Center
        mrl.Parent = mainRow

        local previewBtn = Instance.new("TextButton")
        previewBtn.Name = name .. "Preview"
        previewBtn.Size = UDim2.new(0, 22, 0, 22)
        previewBtn.BackgroundColor3 = currentColor
        previewBtn.BorderSizePixel = 0
        previewBtn.Text = ""
        previewBtn.AutoButtonColor = false
        previewBtn.Parent = mainRow
        local pvCr = Instance.new("UICorner"); pvCr.CornerRadius = UDim.new(0, 4); pvCr.Parent = previewBtn
        local pvSt = Instance.new("UIStroke"); pvSt.Color = Color3.fromRGB(80,80,80); pvSt.Thickness = 1; pvSt.Parent = previewBtn

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, -52, 0, 22)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = name
        nameLabel.TextColor3 = Colors.Text
        nameLabel.TextSize = 11
        nameLabel.Font = Enum.Font.GothamSemibold
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.Parent = mainRow

        local editBtn = Instance.new("TextButton")
        editBtn.Name = name .. "EditBtn"
        editBtn.Size = UDim2.new(0, 22, 0, 22)
        editBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        editBtn.BorderSizePixel = 0
        editBtn.Text = "v"
        editBtn.TextColor3 = Colors.Muted
        editBtn.TextSize = 10
        editBtn.Font = Enum.Font.GothamBold
        editBtn.AutoButtonColor = false
        editBtn.Parent = mainRow
        local ebCr = Instance.new("UICorner"); ebCr.CornerRadius = UDim.new(0, 4); ebCr.Parent = editBtn

        local expandPanel = Instance.new("Frame")
        expandPanel.Name = "ExpandPanel"
        expandPanel.Size = UDim2.new(1, 0, 0, 0)
        expandPanel.AutomaticSize = Enum.AutomaticSize.Y
        expandPanel.Position = UDim2.new(0, 0, 0, 24)
        expandPanel.BackgroundTransparency = 1
        expandPanel.Visible = false
        expandPanel.ClipsDescendants = true
        expandPanel.Parent = cont
        local panelLayout = Instance.new("UIListLayout")
        panelLayout.Padding = UDim.new(0, 4)
        panelLayout.Parent = expandPanel

        local curR = math.floor(currentColor.R * 255)
        local curG = math.floor(currentColor.G * 255)
        local curB = math.floor(currentColor.B * 255)
        local sliderRefs = {}

        local function makeChannelSlider(labelText, initialVal, barColor)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 18)
            row.BackgroundTransparency = 1
            row.Parent = expandPanel

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(0, 14, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = labelText
            lbl.TextColor3 = Color3.fromRGB(180, 180, 180)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.GothamBold
            lbl.Parent = row

            local track = Instance.new("Frame")
            track.Name = labelText .. "Track"
            track.Size = UDim2.new(1, -42, 0, 10)
            track.Position = UDim2.new(0, 18, 0.5, -5)
            track.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            track.BorderSizePixel = 0
            track.Parent = row
            local trCr = Instance.new("UICorner"); trCr.CornerRadius = UDim.new(0, 5); trCr.Parent = track

            local fill = Instance.new("Frame")
            fill.Name = "Fill"
            fill.Size = UDim2.new(initialVal / 255, 0, 1, 0)
            fill.BackgroundColor3 = barColor
            fill.BorderSizePixel = 0
            fill.Parent = track
            local flCr = Instance.new("UICorner"); flCr.CornerRadius = UDim.new(0, 5); flCr.Parent = fill

            local thumb = Instance.new("Frame")
            thumb.Name = "Thumb"
            thumb.Size = UDim2.new(0, 14, 0, 14)
            thumb.Position = UDim2.new(initialVal / 255, -7, 0.5, -7)
            thumb.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
            thumb.BorderSizePixel = 0
            thumb.Parent = track
            local thCr = Instance.new("UICorner"); thCr.CornerRadius = UDim.new(0, 7); thCr.Parent = thumb

            local valLbl = Instance.new("TextLabel")
            valLbl.Size = UDim2.new(0, 24, 1, 0)
            valLbl.Position = UDim2.new(1, -24, 0, 0)
            valLbl.BackgroundTransparency = 1
            valLbl.Text = tostring(initialVal)
            valLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
            valLbl.TextSize = 11
            valLbl.Font = Enum.Font.GothamBold
            valLbl.TextXAlignment = Enum.TextXAlignment.Right
            valLbl.Parent = row

            local dragging = false
            local function updateFromX(xPos)
                local relX = math.clamp((xPos - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                local val = math.floor(relX * 255 + 0.5)
                val = math.clamp(val, 0, 255)
                fill.Size = UDim2.new(relX, 0, 1, 0)
                thumb.Position = UDim2.new(relX, -7, 0.5, -7)
                valLbl.Text = tostring(val)
                return val
            end

            local function fireChange()
                local c = Color3.fromRGB(curR, curG, curB)
                TweenService:Create(previewBtn, TweenInfo.new(0.15), {BackgroundColor3 = c}):Play()
                if onChange then onChange(c) end
            end

            thumb.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                end
            end)
            track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    local val = updateFromX(input.Position.X)
                    if labelText == "R" then curR = val
                    elseif labelText == "G" then curG = val
                    else curB = val end
                    fireChange()
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    local val = updateFromX(input.Position.X)
                    if labelText == "R" then curR = val
                    elseif labelText == "G" then curG = val
                    else curB = val end
                    fireChange()
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                    dragging = false
                end
            end)

            sliderRefs[labelText] = { fill = fill, thumb = thumb, valLbl = valLbl }
            return row
        end

        makeChannelSlider("R", curR, Color3.fromRGB(220, 60, 60))
        makeChannelSlider("G", curG, Color3.fromRGB(60, 200, 60))
        makeChannelSlider("B", curB, Color3.fromRGB(60, 100, 220))

        local hexRow = Instance.new("Frame"); hexRow.Size = UDim2.new(1, 0, 0, 18); hexRow.BackgroundTransparency = 1; hexRow.Parent = expandPanel
        local hexLbl = Instance.new("TextLabel"); hexLbl.Size = UDim2.new(0, 28, 1, 0); hexLbl.BackgroundTransparency = 1
        hexLbl.Text = "HEX"; hexLbl.TextColor3 = Color3.fromRGB(180,180,180); hexLbl.TextSize = 11
        hexLbl.Font = Enum.Font.GothamBold; hexLbl.Parent = hexRow
        local hexInp = Instance.new("TextBox"); hexInp.Size = UDim2.new(1, -42, 1, 0); hexInp.Position = UDim2.new(0, 30, 0, 0)
        hexInp.BackgroundColor3 = Color3.fromRGB(30,30,30); hexInp.BackgroundTransparency = 0; hexInp.BorderSizePixel = 0
        hexInp.Text = string.format("#%02X%02X%02X", curR, curG, curB)
        hexInp.TextColor3 = Color3.fromRGB(200,200,200); hexInp.TextSize = 11; hexInp.Font = Enum.Font.GothamBold
        hexInp.PlaceholderText = "#FF0000"; hexInp.PlaceholderColor3 = Color3.fromRGB(100,100,100)
        hexInp.TextXAlignment = Enum.TextXAlignment.Left; hexInp.ClearTextOnFocus = false; hexInp.Parent = hexRow
        local hxCr2 = Instance.new("UICorner"); hxCr2.CornerRadius = UDim.new(0, 4); hxCr2.Parent = hexInp
        local function updateHexDisp()
            hexInp.Text = string.format("#%02X%02X%02X", curR, curG, curB)
        end
        hexInp.FocusLost:Connect(function()
            local txt = hexInp.Text:gsub("^#", "")
            if #txt == 6 then
                local hr = tonumber(txt:sub(1,2), 16) or 0
                local hg = tonumber(txt:sub(3,4), 16) or 0
                local hb = tonumber(txt:sub(5,6), 16) or 0
                curR = math.clamp(hr,0,255); curG = math.clamp(hg,0,255); curB = math.clamp(hb,0,255)
                for ch, val in pairs({R=curR, G=curG, B=curB}) do
                    local sr = sliderRefs[ch]
                    if sr then local rel = val/255; sr.fill.Size = UDim2.new(rel,0,1,0); sr.thumb.Position = UDim2.new(rel,-7,0.5,-7); sr.valLbl.Text = tostring(val) end
                end
                local c = Color3.fromRGB(curR, curG, curB)
                TweenService:Create(previewBtn, TweenInfo.new(0.15), {BackgroundColor3 = c}):Play()
                if onChange then onChange(c) end
            end
            updateHexDisp()
        end)

        local isOpen = false
        editBtn.MouseButton1Click:Connect(function()
            isOpen = not isOpen
            expandPanel.Visible = isOpen
            if isOpen then
                TweenService:Create(cont, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 108)}):Play()
                editBtn.Text = "^"
                updateHexDisp()
            else
                TweenService:Create(cont, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 24)}):Play()
                editBtn.Text = "v"
            end
        end)

        return {
            getColor = function() return Color3.fromRGB(curR, curG, curB) end,
            setColor = function(c)
                curR = math.floor(c.R * 255 + 0.5); curG = math.floor(c.G * 255 + 0.5); curB = math.floor(c.B * 255 + 0.5)
                TweenService:Create(previewBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(curR, curG, curB)}):Play()
                for ch, val in pairs({R=curR, G=curG, B=curB}) do
                    local sr = sliderRefs[ch]
                    if sr then local rel = val/255; sr.fill.Size = UDim2.new(rel,0,1,0); sr.thumb.Position = UDim2.new(rel,-7,0.5,-7); sr.valLbl.Text = tostring(val) end
                end
                updateHexDisp()
            end,
            preview = previewBtn,
            container = cont,
        }
    end

    function makeNumInput(label, default, minV, maxV, stepV, parent, onChange)
        label = SPRB_T(label)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 22)
        row.BackgroundTransparency = 1
        row.Parent = parent
        local fmt = (stepV >= 1 and math.floor(default) == default) and "%d" or "%.1f"
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.36, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = label
        lbl.TextColor3 = Colors.Muted
        lbl.TextSize = 10
        lbl.Font = Enum.Font.GothamBold
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row
        local val = default
        local mBtn = Instance.new("TextButton")
        mBtn.Size = UDim2.new(0.12, 0, 1, 0)
        mBtn.Position = UDim2.new(0.36, 0, 0, 0)
        mBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        mBtn.BorderSizePixel = 0
        mBtn.Text = "-"
        mBtn.TextColor3 = Colors.Text
        mBtn.TextSize = 12
        mBtn.Font = Enum.Font.GothamBold
        mBtn.Parent = row
        local mC = Instance.new("UICorner"); mC.CornerRadius = UDim.new(0, 3); mC.Parent = mBtn
        local tbox = Instance.new("TextBox")
        tbox.Size = UDim2.new(0.34, 0, 1, 0)
        tbox.Position = UDim2.new(0.48, 0, 0, 0)
        tbox.BackgroundColor3 = Colors.PanelElevated
        tbox.BorderSizePixel = 0
        tbox.Text = string.format(fmt, default)
        tbox.TextColor3 = Colors.Text
        tbox.TextSize = 11
        tbox.Font = Enum.Font.GothamBold
        tbox.ClearTextOnFocus = false
        tbox.Parent = row
        local tC = Instance.new("UICorner"); tC.CornerRadius = UDim.new(0, 3); tC.Parent = tbox
        local pBtn = Instance.new("TextButton")
        pBtn.Size = UDim2.new(0.12, 0, 1, 0)
        pBtn.Position = UDim2.new(0.82, 0, 0, 0)
        pBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        pBtn.BorderSizePixel = 0
        pBtn.Text = "+"
        pBtn.TextColor3 = Colors.Text
        pBtn.TextSize = 12
        pBtn.Font = Enum.Font.GothamBold
        pBtn.Parent = row
        local pC = Instance.new("UICorner"); pC.CornerRadius = UDim.new(0, 3); pC.Parent = pBtn
        local function upd() tbox.Text = string.format(fmt, val); if onChange then onChange(val) end end
        mBtn.MouseButton1Click:Connect(function()
            val = math.max(minV or -9999, val - stepV) upd()
        end)
        pBtn.MouseButton1Click:Connect(function()
            val = math.min(maxV or 9999, val + stepV) upd()
        end)
        tbox.FocusLost:Connect(function()
            local n = tonumber(tbox.Text)
            if n then val = math.max(minV or -9999, math.min(maxV or 9999, n)) end
            upd()
        end)
        return function() return val end, function(v) val = v; upd() end
    end

    function makeDropdown(name, getOpts, parent, cb)
        local closedH = 34
        local df = Instance.new("Frame")
        df.Name = name .. "DF"
        df.Size = UDim2.new(1, 0, 0, closedH)
        df.BackgroundColor3 = Colors.PanelSoft
        df.BackgroundTransparency = 0
        df.BorderSizePixel = 0
        df.ZIndex = 10
        df.Parent = parent
        local _, dfs = stylizeCard(df, Colors.PanelSoft, Colors.Border, 3)
        dfs.Transparency = 0.68

        local dbtn = Instance.new("TextButton")
        dbtn.Name = name
        dbtn.Size = UDim2.new(1, -30, 1, 0)
        dbtn.Position = UDim2.new(0, 8, 0, 0)
        dbtn.BackgroundTransparency = 1
        dbtn.Text = "Seç..."
        dbtn.TextColor3 = Colors.Muted
        dbtn.TextSize = 12
        dbtn.Font = Enum.Font.Gotham
        dbtn.TextXAlignment = Enum.TextXAlignment.Left
        dbtn.ZIndex = 203
        dbtn.Parent = df

        local arrow = Instance.new("TextLabel")
        arrow.Size = UDim2.new(0, 20, 1, 0)
        arrow.Position = UDim2.new(1, -24, 0, 0)
        arrow.BackgroundTransparency = 1
        arrow.Text = "v"
        arrow.TextColor3 = Colors.Muted
        arrow.TextSize = 12
        arrow.Font = Enum.Font.GothamBold
        arrow.ZIndex = 203
        arrow.Parent = df


        local container = Instance.new("Frame")
        container.Name = name .. "Popup"
        container.BackgroundColor3 = Colors.Panel
        container.BackgroundTransparency = 0
        container.BorderSizePixel = 0
        container.ZIndex = 210
        container.Visible = false
        container.ClipsDescendants = true
        container.Parent = DropdownLayer
        local contC = Instance.new("UICorner"); contC.CornerRadius = UDim.new(0, 6); contC.Parent = container
        local contS = Instance.new("UIStroke"); contS.Color = Colors.Border; contS.Thickness = 1; contS.Parent = container


        local searchBox = Instance.new("TextBox")
        searchBox.Name = "SearchBox"
        searchBox.Size = UDim2.new(1, -12, 0, 26)
        searchBox.Position = UDim2.new(0, 6, 0, 6)
        searchBox.BackgroundColor3 = Colors.PanelSoft
        searchBox.BackgroundTransparency = 0
        searchBox.BorderSizePixel = 0
        searchBox.Text = ""
        searchBox.PlaceholderText = "Ara..."
        searchBox.PlaceholderColor3 = Colors.Muted
        searchBox.TextColor3 = Colors.Text
        searchBox.TextSize = 12
        searchBox.Font = Enum.Font.Gotham
        searchBox.ZIndex = 212
        searchBox.ClearTextOnFocus = false
        searchBox.Parent = container
        local sbC = Instance.new("UICorner"); sbC.CornerRadius = UDim.new(0, 4); sbC.Parent = searchBox
        local sbP = Instance.new("UIPadding"); sbP.PaddingLeft = UDim.new(0, 6); sbP.Parent = searchBox


        local listFrame = Instance.new("Frame")
        listFrame.Name = "ListFrame"
        listFrame.BackgroundTransparency = 1
        listFrame.ClipsDescendants = true
        listFrame.ZIndex = 211
        listFrame.Parent = container

        local scroll = Instance.new("ScrollingFrame")
        scroll.Name = "Scroll"
        scroll.Size = UDim2.new(1, 0, 1, 0)
        scroll.BackgroundTransparency = 1
        scroll.ScrollBarThickness = 4
        scroll.ScrollBarImageColor3 = Colors.Muted
        scroll.ZIndex = 211
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        scroll.Parent = listFrame
        local sL = Instance.new("UIListLayout"); sL.Padding = UDim.new(0, 1); sL.Parent = scroll
        local sP = Instance.new("UIPadding"); sP.PaddingTop = UDim.new(0, 2); sP.PaddingBottom = UDim.new(0, 4); sP.Parent = scroll

        local optionBtns = {}
        local currentOpts = {}
        local isOpen = false
        local closeTween = nil

        local function closeList()
            if not isOpen then return end
            isOpen = false
            if closeTween then closeTween:Cancel() end
            closeTween = TweenService:Create(container, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, container.AbsoluteSize.X, 0, 4)})
            closeTween:Play()
            task.delay(0.15, function()
                container.Visible = false
                container.Size = UDim2.new(0, 0, 0, 0)
            end)
            df.ZIndex = 10
            arrow.Text = "v"
        end

        local function populateList(filter)
            for _, ob in ipairs(optionBtns) do pcall(function() ob:Destroy() end) end
            optionBtns = {}
            local fl = tostring(filter or ""):lower():gsub("^%s*(.-)%s*$", "%1")
            local filtered = {}
            for _, opt in pairs(currentOpts) do
                local optName = type(opt) == "table" and (opt.name or opt.display or tostring(opt)) or tostring(opt)
                local label = type(opt) == "table" and (opt.display or opt.name or tostring(opt)) or tostring(opt)
                if fl == "" or tostring(label):lower():find(fl, 1, true) or tostring(optName):lower():find(fl, 1, true) then
                    filtered[#filtered+1] = {optName = optName, label = label, opt = opt}
                end
            end
            for _, item in ipairs(filtered) do
                local ob = Instance.new("TextButton")
                ob.Name = item.optName
                ob.Size = UDim2.new(1, -12, 0, 24)
                ob.BackgroundColor3 = Colors.PanelElevated
                ob.BackgroundTransparency = 0
                ob.BorderSizePixel = 0
                ob.Text = "  " .. item.label
                ob.TextColor3 = Colors.Text
                ob.TextSize = 11
                ob.Font = Enum.Font.Gotham
                ob.TextXAlignment = Enum.TextXAlignment.Left
                ob.ZIndex = 212
                ob.Parent = scroll
                local obc = Instance.new("UICorner"); obc.CornerRadius = UDim.new(0, 3); obc.Parent = ob
                ob.MouseEnter:Connect(function()
                    TweenService:Create(ob, TweenInfo.new(0.1), {BackgroundColor3 = Colors.ActiveBG:Lerp(Colors.PanelElevated, 0.6)}):Play()
                end)
                ob.MouseLeave:Connect(function()
                    TweenService:Create(ob, TweenInfo.new(0.1), {BackgroundColor3 = Colors.PanelElevated}):Play()
                end)
                ob.MouseButton1Click:Connect(function()
                    dbtn.Text = item.label
                    dbtn.TextColor3 = Colors.Text
                    closeList()
                    if cb then cb(item.optName) end
                end)
                optionBtns[#optionBtns+1] = ob
            end
            scroll.CanvasSize = UDim2.new(0, 0, 0, math.max(30, #filtered * 25 + 6))
        end

        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            populateList(searchBox.Text)
        end)

        local function refresh()
            searchBox.Text = ""
            for _, ob in ipairs(optionBtns) do pcall(function() ob:Destroy() end) end
            optionBtns = {}
            local opts = getOpts()
            if type(opts) ~= "table" then opts = {} end
            currentOpts = opts
            populateList("")
        end

        dbtn.MouseButton1Click:Connect(function()
            if isOpen then
                closeList()
                if activeDropdownClose == closeList then activeDropdownClose = nil end
                return
            end

            if activeDropdownClose then pcall(activeDropdownClose) end
            activeDropdownClose = closeList

            refresh()
            df.ZIndex = 200

            local ap = df.AbsolutePosition
            local as = df.AbsoluteSize
            local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
            local cw = math.max(160, as.X)
            local opts = currentOpts
            local numOpts = 0
            for _ in pairs(opts) do numOpts = numOpts + 1 end

            local showSearch = numOpts >= 8
            local searchH = showSearch and 36 or 0
            local ch = math.min(290, math.max(80, numOpts * 25 + searchH + 10))
            local x = ap.X
            local yBelow = ap.Y + as.Y + 3
            local y = yBelow
            if yBelow + ch > viewport.Y - 6 then
                y = ap.Y - ch - 3
            end
            x = math.clamp(x, 6, math.max(6, viewport.X - cw - 6))
            y = math.clamp(y, 6, math.max(6, viewport.Y - ch - 6))

            searchBox.Visible = showSearch

            container.Position = UDim2.new(0, x, 0, y)
            container.Size = UDim2.new(0, cw, 0, 4)
            listFrame.Position = UDim2.new(0, 0, 0, searchH)
            listFrame.Size = UDim2.new(1, 0, 1, -(searchH + 4))

            container.Visible = true
            isOpen = true
            TweenService:Create(container, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, cw, 0, ch)}):Play()
            arrow.Text = "^"
            if showSearch then
                task.defer(function() searchBox:CaptureFocus() end)
            end
        end)

        DropdownLayer.InputBegan:Connect(function(inp)
            if not isOpen then return end
            if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
            local mx, my = inp.Position.X, inp.Position.Y
            local dfp, dfsz = df.AbsolutePosition, df.AbsoluteSize
            local cp = container.AbsolutePosition
            local cs = container.AbsoluteSize
            local inDf = (mx >= dfp.X and mx <= dfp.X + dfsz.X and my >= dfp.Y and my <= dfp.Y + dfsz.Y)
            local inPopup = (mx >= cp.X and mx <= cp.X + cs.X and my >= cp.Y and my <= cp.Y + cs.Y)
            if (not inDf) and (not inPopup) then
                closeList()
                if activeDropdownClose == closeList then activeDropdownClose = nil end
            end
        end)

        return dbtn, refresh
    end

    task.wait()
    local refreshColors = function()

        applyWindowBackground(MainFrame)
        MFStroke.Color = Colors.Border

        Header.BackgroundColor3 = Colors.PanelElevated
        HeaderStroke.Color = Colors.Border
        Title.TextColor3 = Colors.Text

        local hg = Header:FindFirstChild("SPRB_HeaderGrad")
        if hg then
            hg.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.0, Settings.primaryColor),
                ColorSequenceKeypoint.new(1.0, Settings.secondaryColor)
            })
        end
        local rg = Header:FindFirstChild("SPRB_ReplaceGrad")
        if rg then
            rg.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.0, Settings.primaryColor),
                ColorSequenceKeypoint.new(1.0, Settings.secondaryColor)
            })
        end
        local pg = Header:FindFirstChild("SPRB_PaintGrad")
        if pg then
            pg.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.0, Settings.primaryColor),
                ColorSequenceKeypoint.new(1.0, Settings.secondaryColor)
            })
        end

        for _, child in pairs(Header:GetChildren()) do
            if child:IsA("TextButton") then
                child.BackgroundColor3 = Colors.Panel
                child.TextColor3 = Colors.Text
                local s = child:FindFirstChildOfClass("UIStroke")
                if s then s.Color = Colors.Border end
            end
        end

        TabsBar.BackgroundColor3 = Colors.PanelSoft
        local tbStroke = TabsBar:FindFirstChildOfClass("UIStroke")
        if tbStroke then tbStroke.Color = Colors.Border end

        for _, btn in ipairs(tabButtons) do
            local isActive = btn:FindFirstChild("SPRB_TabGrad") ~= nil
            if isActive then
                local tg = btn:FindFirstChild("SPRB_TabGrad")
                if tg then
                    tg.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0.0, Settings.primaryColor),
                        ColorSequenceKeypoint.new(1.0, Settings.secondaryColor)
                    })
                end
            end
            btn.TextColor3 = isActive and Colors.ActiveText or Colors.Muted
            local s = btn:FindFirstChildOfClass("UIStroke")
            if s then s.Color = Colors.Border end
        end

        for _, name in pairs({"buildSubBar", "exSubBar", "stSubBar"}) do
            local bar = MainFrame:FindFirstChild(name, true)
            if bar and bar:IsA("Frame") then
                bar.BackgroundColor3 = Colors.PanelSoft

                for _, b in pairs(bar:GetChildren()) do
                    if b:IsA("TextButton") then
                        local sg = b:FindFirstChild("SPRB_SubGrad")
                        local isActive = sg ~= nil
                        if isActive then
                            sg.Color = ColorSequence.new({
                                ColorSequenceKeypoint.new(0.0, Settings.primaryColor),
                                ColorSequenceKeypoint.new(1.0, Settings.secondaryColor)
                            })
                        end
                        b.TextColor3 = isActive and Colors.ActiveText or Colors.Muted
                    end
                end
            end
        end

        if StatusLabelRef and StatusLabelRef.Parent then
            StatusLabelRef.TextColor3 = Colors.Text
            StatusLabelRef.BackgroundColor3 = Colors.PanelSoft
            local s = StatusLabelRef:FindFirstChildOfClass("UIStroke")
            if s then s.Color = Colors.Border end
        end

        if ProgressBarFillRef and ProgressBarFillRef.Parent then
            ProgressBarFillRef.BackgroundColor3 = Colors.ActiveBG
        end
        if InfProgressFillRef and InfProgressFillRef.Parent then
            InfProgressFillRef.BackgroundColor3 = Colors.ActiveBG
        end

        if DupeInfoLabelRef and DupeInfoLabelRef.Parent then
            DupeInfoLabelRef.TextColor3 = Colors.Muted
            DupeInfoLabelRef.BackgroundColor3 = Colors.Panel
        end
        if DupePercentLabelRef and DupePercentLabelRef.Parent then
            DupePercentLabelRef.TextColor3 = Colors.Text
        end
        if MiscStatusLabelRef and MiscStatusLabelRef.Parent then
            MiscStatusLabelRef.TextColor3 = Colors.Text
        end

        for _, tabFrame in pairs(ContentArea:GetChildren()) do
            if tabFrame:IsA("ScrollingFrame") then
                for _, subFrame in pairs(tabFrame:GetChildren()) do
                    if subFrame:IsA("ScrollingFrame") then
                        for _, child in pairs(subFrame:GetChildren()) do
                            if child:IsA("TextButton") and child.BackgroundColor3 ~= Colors.ActiveBG then

                                if not child:FindFirstChild("SPRB_SubGrad") and not child:FindFirstChild("SPRB_TabGrad") then

                                    local r, g, b = child.BackgroundColor3.R * 255, child.BackgroundColor3.G * 255, child.BackgroundColor3.B * 255
                                    if not (r < 30 and g > 20 and b < 30) then
                                        child.BackgroundColor3 = Colors.PanelElevated
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    -- SPRB: 3 sekme -- BUILD / SHAPE / SETTINGS
    local T1btn, T1frame = makeTab("Build", "BUILD")
    local T2btn, T2frame = makeTab("Shape", "SHAPE")
    local T4btn, T4frame = makeTab("Settings", "SETTINGS")
    tabFrameOrder = {T1frame, T2frame, T4frame}
    task.wait()

    local StatusLabel = Instance.new("TextLabel")
    StatusLabel.Name = "StatusLabel"
    StatusLabel.Size = UDim2.new(1, 0, 0, 26)
    StatusLabel.BackgroundColor3 = Colors.PanelSoft
    StatusLabel.BackgroundTransparency = 0
    StatusLabel.BorderSizePixel = 0
    StatusLabel.Text = "  Hazır"
    StatusLabel.TextColor3 = Colors.Text
    StatusLabel.TextSize = 12
    StatusLabel.Font = Enum.Font.GothamSemibold
    StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
    StatusLabel.Parent = T1frame
    stylizeCard(StatusLabel, Colors.PanelSoft, Colors.Border, 3)
    StatusLabelRef = StatusLabel

    local DupeInfoFrame = Instance.new("Frame")
    DupeInfoFrame.Name = "DupeInfoFrame"
    DupeInfoFrame.Size = UDim2.new(1, 0, 0, 36)
    DupeInfoFrame.BackgroundTransparency = 1
    DupeInfoFrame.Parent = T1frame
    local difl = Instance.new("UIListLayout")
    difl.Padding = UDim.new(0, 2)
    difl.Parent = DupeInfoFrame

    local ProgressBarBG = Instance.new("Frame")
    ProgressBarBG.Name = "ProgressBarBG"
    ProgressBarBG.Size = UDim2.new(1, 0, 0, 14)
    ProgressBarBG.BackgroundColor3 = Colors.PanelElevated
    ProgressBarBG.BackgroundTransparency = 0
    ProgressBarBG.BorderSizePixel = 0
    ProgressBarBG.Parent = DupeInfoFrame
    local pbc = Instance.new("UICorner") ; pbc.CornerRadius = UDim.new(1,0) ; pbc.Parent = ProgressBarBG
    local ProgressBarFill = Instance.new("Frame")
    ProgressBarFill.Name = "ProgressBarFill"
    ProgressBarFill.Size = UDim2.new(0, 0, 1, 0)
    ProgressBarFill.BackgroundColor3 = Colors.ActiveBG
    ProgressBarFill.BackgroundTransparency = 0
    ProgressBarFill.BorderSizePixel = 0
    ProgressBarFill.Parent = ProgressBarBG
    local pbfc = Instance.new("UICorner") ; pbfc.CornerRadius = UDim.new(1,0) ; pbfc.Parent = ProgressBarFill
    ProgressBarFillRef = ProgressBarFill

    local DupePercentLabel = Instance.new("TextLabel")
    DupePercentLabel.Name = "DupePercentLabel"
    DupePercentLabel.Size = UDim2.new(0, 40, 0, 14)
    DupePercentLabel.Position = UDim2.new(0.5, -20, 0, 0)
    DupePercentLabel.BackgroundTransparency = 1
    DupePercentLabel.Text = "0%"
    DupePercentLabel.TextColor3 = Color3.fromRGB(255,255,255)
    DupePercentLabel.TextSize = 9
    DupePercentLabel.Font = Enum.Font.GothamBold
    DupePercentLabel.ZIndex = 5
    DupePercentLabel.Parent = ProgressBarBG

    local DupeInfoLabel = Instance.new("TextLabel")
    DupeInfoLabel.Name = "DupeInfoLabel"
    DupeInfoLabel.Size = UDim2.new(1, 0, 0, 18)
    DupeInfoLabel.BackgroundColor3 = Colors.Panel
    DupeInfoLabel.BackgroundTransparency = 0
    DupeInfoLabel.BorderSizePixel = 0
    DupeInfoLabel.Text = "  Kurmaya hazır"
    DupeInfoLabel.TextColor3 = Colors.Muted
    DupeInfoLabel.TextSize = 10
    DupeInfoLabel.Font = Enum.Font.GothamSemibold
    DupeInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    DupeInfoLabel.Parent = DupeInfoFrame
    local dilc = Instance.new("UICorner") ; dilc.CornerRadius = UDim.new(0,3) ; dilc.Parent = DupeInfoLabel
    DupeInfoLabelRef = DupeInfoLabel
    DupePercentLabelRef = DupePercentLabel

    local InfProgressWrap = Instance.new("Frame")
    InfProgressWrap.Name = "InfProgressWrap"
    InfProgressWrap.Size = UDim2.new(1, 0, 0, 14)
    InfProgressWrap.BackgroundTransparency = 1
    InfProgressWrap.Visible = false
    InfProgressWrap.Parent = T1frame

    local InfProgressBG = Instance.new("Frame")
    InfProgressBG.Name = "InfProgressBG"
    InfProgressBG.Size = UDim2.new(1, 0, 0, 5)
    InfProgressBG.Position = UDim2.new(0, 0, 1, -6)
    InfProgressBG.BackgroundColor3 = Colors.PanelElevated
    InfProgressBG.BackgroundTransparency = 0
    InfProgressBG.BorderSizePixel = 0
    InfProgressBG.Parent = InfProgressWrap
    local ipbc = Instance.new("UICorner") ; ipbc.CornerRadius = UDim.new(1,0) ; ipbc.Parent = InfProgressBG

    local InfProgressFill = Instance.new("Frame")
    InfProgressFill.Name = "InfProgressFill"
    InfProgressFill.Size = UDim2.new(0, 0, 1, 0)
    InfProgressFill.BackgroundColor3 = Colors.ActiveBG
    InfProgressFill.BorderSizePixel = 0
    InfProgressFill.Parent = InfProgressBG
    local ipfc = Instance.new("UICorner") ; ipfc.CornerRadius = UDim.new(1,0) ; ipfc.Parent = InfProgressFill

    local InfProgressLabel = Instance.new("TextLabel")
    InfProgressLabel.Name = "InfProgressLabel"
    InfProgressLabel.Size = UDim2.new(1, 0, 0, 10)
    InfProgressLabel.Position = UDim2.new(0, 0, 0, 0)
    InfProgressLabel.BackgroundTransparency = 1
    InfProgressLabel.Text = "INF 0%"
    InfProgressLabel.TextColor3 = Colors.Muted
    InfProgressLabel.TextSize = 9
    InfProgressLabel.Font = Enum.Font.GothamBold
    InfProgressLabel.TextXAlignment = Enum.TextXAlignment.Center
    InfProgressLabel.Parent = InfProgressWrap
    InfProgressLabelRef = InfProgressLabel
    InfProgressFillRef = InfProgressFill

    local updateBlocksDisplay, updateObjectsList

    -- SPRB: EXPLOIT sekmesi ve alt sekmeleri cikarildi.
    -- SHAPE artik kendi ust seviye sekmesinde, INF anahtari BUILD sekmesinde.
    local rainFr = T2frame
    local infFr = T1frame
    local objFr, movFr, miscFr = nil, nil, nil
    local function makeExSub() return nil, nil end

    local buildSubBar = Instance.new("Frame")
    buildSubBar.Size = UDim2.new(1, -6, 0, 24)
    buildSubBar.BackgroundColor3 = Colors.PanelSoft
    buildSubBar.BackgroundTransparency = 0
    buildSubBar.BorderSizePixel = 0
    buildSubBar.Parent = T1frame
    local bSubLayout = Instance.new("UIListLayout")
    bSubLayout.FillDirection = Enum.FillDirection.Horizontal
    bSubLayout.Padding = UDim.new(0, 2)
    bSubLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    bSubLayout.Parent = buildSubBar
    local bSubPad = Instance.new("UIPadding")
    bSubPad.PaddingTop = UDim.new(0, 2)
    bSubPad.PaddingBottom = UDim.new(0, 2)
    bSubPad.PaddingLeft = UDim.new(0, 2)
    bSubPad.PaddingRight = UDim.new(0, 2)
    bSubPad.Parent = buildSubBar

    local buildContent = Instance.new("Frame")
    buildContent.Size = UDim2.new(1, -4, 1, -30)
    buildContent.Position = UDim2.new(0, 0, 0, 26)
    buildContent.BackgroundTransparency = 1
    buildContent.Parent = T1frame

    function makeBuildSub(name, label)
        label = SPRB_T(label)
        local btn = Instance.new("TextButton")
        btn.Name = name .. "BSubBtn"
        btn.Size = UDim2.new(0.5, -1, 1, 0)
        btn.BackgroundColor3 = Colors.PanelElevated
        btn.BackgroundTransparency = 0
        btn.BorderSizePixel = 0
        btn.Text = label
        btn.TextColor3 = Colors.Muted
        btn.TextSize = 9
        btn.Font = Enum.Font.GothamSemibold
        btn.Parent = buildSubBar
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 3); bc.Parent = btn
        local fr = Instance.new("ScrollingFrame")
        fr.Name = name .. "BSubFrame"
        fr.Size = UDim2.new(1, 0, 1, 0)
        fr.BackgroundTransparency = 1
        fr.ScrollBarThickness = 0
        fr.ScrollBarImageColor3 = Colors.Muted
        fr.CanvasSize = UDim2.new(0,0,0,0)
        pcall(function() fr.ElasticBehavior = Enum.ElasticBehavior.Never end)
        fr.Visible = false
        fr.Parent = buildContent
        local fl = Instance.new("UIListLayout")
        fl.Padding = UDim.new(0, 5)
        fl.SortOrder = Enum.SortOrder.LayoutOrder
        fl.Parent = fr
        local _buildResizeGuard = false
        fl:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if _buildResizeGuard then return end
            _buildResizeGuard = true
            setScrollCanvas(fr, fl.AbsoluteContentSize.Y, 10)
            task.defer(function() _buildResizeGuard = false end)
        end)
        btn.MouseButton1Click:Connect(function()
            for _, f in pairs(buildContent:GetChildren()) do if f:IsA("ScrollingFrame") then f.Visible = false end end
            for _, b in pairs(buildSubBar:GetChildren()) do
                if b:IsA("TextButton") then
                    b.BackgroundColor3 = Colors.PanelElevated
                    b.TextColor3 = Colors.Muted
                    local og = b:FindFirstChild("SPRB_SubGrad")
                    if og then og:Destroy() end
                end
            end
            fr.Visible = true
            btn.BackgroundColor3 = Colors.ActiveBG
            btn.TextColor3 = Colors.ActiveText
            local sg = Instance.new("UIGradient")
            sg.Name = "SPRB_SubGrad"
            sg.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.0, Settings.primaryColor),
                ColorSequenceKeypoint.new(1.0, Settings.secondaryColor)
            })
            sg.Rotation = 90
            sg.Parent = btn
        end)
        return btn, fr
    end

    local farmWin = nil
    local farmSettings = { step = 2, tgToken = "", tgChatID = "", tgInterval = 0, renderEnabled = true, autoHop = false, autoFarm = false, autoFarmFile = "", autoBuild = false, autoBuildFile = "" }
    local saveFarmSettings = nil
    customTools = nil
    _openReplaceGUI = nil
    _openPaintGUI = nil
    local stealerDropFrame


    local buildBuildBtn, buildBuildFrame = makeBuildSub("Build", "BUILD")
    local buildStealBtn, buildStealFrame = makeBuildSub("Saver", "SAVER")
    buildBuildFrame.Visible = true
    buildBuildBtn.BackgroundColor3 = Colors.ActiveBG
    buildBuildBtn.TextColor3 = Colors.ActiveText
    do
        local ig = Instance.new("UIGradient")
        ig.Name = "SPRB_SubGrad"
        ig.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Settings.primaryColor),
            ColorSequenceKeypoint.new(1.0, Settings.secondaryColor)
        })
        ig.Rotation = 90
        ig.Parent = buildBuildBtn
    end

    local function createBuildContent()
    makeLabel("PLAYER", buildStealFrame)
    local playerDD, refreshPlayers = makeDropdown("PlayerDD", getPlayerList, buildStealFrame, function(pName)
        selectedPlayer = Players:FindFirstChild(pName)
    end)

    makeLabel("BUILD FILES", buildBuildFrame)
    local fileDD, refreshFiles = makeDropdown("FileDD", getSavedBuilds, buildBuildFrame, function(fName)
        local finp = buildStealFrame:FindFirstChild("FileInputFrame") and buildStealFrame.FileInputFrame:FindFirstChild("FileInput")
        if finp then finp.Text = fName end
        task.spawn(function()
            setStatus("  Loading " .. tostring(fName) .. " ...")
            task.wait()
            local ok, err = pcall(function()
                local lb, lf = loadBuildFromFile(fName)
                if lb then
                    if lf == "Asu" then currentBuild = convertAsuToPRS(lb) else currentBuild = lb end
                    SPRB_SelName, SPRB_SelBuild, SPRB_SelLen = tostring(fName), currentBuild, SPRB_FileLen(fName)
                    if currentBuild then
                        if previewActive then pcall(clearPreview) end
                        if Settings.autoPreview then createPreview(currentBuild) end
                        if updateBlocksDisplayGlobal then updateBlocksDisplayGlobal() end
                        if updateObjectsList then pcall(updateObjectsList) end
                        local cnt = 0
                        for _, l in pairs(currentBuild) do if type(l) == "table" then cnt = cnt + #l end end
                        setStatus("  Loaded " .. tostring(fName) .. " (" .. cnt .. " blocks)")
                    end
                else
                    setStatus("  File not found: " .. tostring(fName))
                end
            end)
            if not ok then setStatus("  Load error: " .. tostring(err)) end
        end)
    end)

    makeBtn("RefreshFilesBtn", "Refresh File List", buildBuildFrame, function()
        invalidateSearchCache()
        _buildFilesCache = nil
        refreshFiles()
    end)

    makeLabel("FILE NAME", buildStealFrame)
    local fileInput = makeInput("FileInput", "Enter file name...", buildStealFrame)

    makeLabel("OBJECTS", buildBuildFrame)
    local objListFrame = Instance.new("ScrollingFrame")
    objListFrame.Name = "ObjList"
    objListFrame.Size = UDim2.new(1, 0, 0, 120)
    objListFrame.BackgroundColor3 = Colors.Panel
    objListFrame.BackgroundTransparency = 0
    objListFrame.BorderSizePixel = 0
    objListFrame.ScrollBarThickness = 0
    objListFrame.ScrollBarImageColor3 = Colors.Muted
    objListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    objListFrame.Parent = buildBuildFrame
    local olfc = Instance.new("UICorner")
    olfc.CornerRadius = UDim.new(0, 5)
    olfc.Parent = objListFrame
    local oll = Instance.new("UIListLayout")
    oll.Padding = UDim.new(0, 2)
    oll.SortOrder = Enum.SortOrder.LayoutOrder
    oll.Parent = objListFrame
    local olp = Instance.new("UIPadding")
    olp.PaddingTop = UDim.new(0, 3)
    olp.PaddingBottom = UDim.new(0, 3)
    olp.PaddingLeft = UDim.new(0, 3)
    olp.PaddingRight = UDim.new(0, 3)
    olp.Parent = objListFrame
    oll:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        setScrollCanvas(objListFrame, oll.AbsoluteContentSize.Y, 8)
    end)

    updateObjectsList = function()
        for _, c in pairs(objListFrame:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        if not currentBuild or not next(currentBuild) then return end
        for blockName, blocks in pairs(currentBuild) do
            local cnt = type(blocks) == "table" and #blocks or 0
            local ob = Instance.new("TextButton")
            ob.Size = UDim2.new(1, -4, 0, 26)
            ob.BackgroundColor3 = Colors.PanelElevated
            ob.BackgroundTransparency = 0
            ob.BorderSizePixel = 0
            ob.Text = "  " .. blockName .. " (" .. cnt .. ")"
            ob.TextColor3 = Colors.Text
            ob.TextSize = 11
            ob.Font = Enum.Font.Gotham
            ob.TextXAlignment = Enum.TextXAlignment.Left
            ob.Parent = objListFrame
            local obc = Instance.new("UICorner")
            obc.CornerRadius = UDim.new(0, 4)
            obc.Parent = ob
            ob.MouseButton1Click:Connect(function()
                for _, b in pairs(objListFrame:GetChildren()) do
                    if b:IsA("TextButton") then
                        b.BackgroundColor3 = Colors.PanelElevated
                        b.TextColor3 = Colors.Text
                    end
                end
                ob.BackgroundColor3 = Colors.ActiveBG
                ob.TextColor3 = Colors.ActiveText
                selectedObjectName = blockName
                updateSelectionHighlight(blockName)
            end)
        end
    end

    makeLabel("ACTIONS", buildBuildFrame)

    local function getCurrentBuildCount()
        if currentBuild and SPRB_CntBuild == currentBuild and SPRB_CntScale == (Settings.buildScale or 1) and SPRB_CntVal then
            return SPRB_CntVal
        end
        local SPRB_forBuild, SPRB_forScale = currentBuild, (Settings.buildScale or 1)
        local total = 0
        if currentBuild then
            for blockName, bs in pairs(currentBuild) do
                if type(bs) == "table" then
                    local regular = isRegularBlock(blockName)
                    for _, bi in pairs(bs) do
                        local sz = nil
                        if regular and bi and bi.Size and bi.Size ~= "" then
                            sz = strV3(bi.Size) * (Settings.buildScale or 1)
                        end
                        total = total + (regular and calcSlots(sz) or 1)
                    end
                end
            end
        end
        SPRB_CntBuild, SPRB_CntScale, SPRB_CntVal = SPRB_forBuild, SPRB_forScale, total
        return total
    end

    task.wait()
    local function refreshMiniCounter(label)
        if not label then return end
        local total = getCurrentBuildCount()
        local placed = 0
        local myBlocks = BlocksFolder:FindFirstChild(LocalPlayer.Name)
        if myBlocks then
            -- SPRB: her seferinde liste cikarmak yerine ekle/sil sayaci
            if SPRB_PlacedFolder ~= myBlocks then
                if SPRB_PlacedConns then for _, c in ipairs(SPRB_PlacedConns) do pcall(function() c:Disconnect() end) end end
                SPRB_PlacedFolder = myBlocks
                SPRB_PlacedN = #myBlocks:GetChildren()
                SPRB_PlacedConns = {
                    myBlocks.ChildAdded:Connect(function() SPRB_PlacedN = SPRB_PlacedN + 1 end),
                    myBlocks.ChildRemoved:Connect(function() SPRB_PlacedN = math.max(0, SPRB_PlacedN - 1) end),
                }
            end
            placed = SPRB_PlacedN or 0
        end
        label.Text = "Blok: " .. total .. " | Konan: " .. placed
    end

    local function runBuildFromFile(progBar, counterLabel, preData)
        if isBuilding then setStatus("  Already building!") ; return end
        if preData then
            currentBuild = preData
        else
        local fn = fileInput.Text
        if fn == "" then setStatus("  Enter a file name") ; return end
        if SPRB_SelBuild and SPRB_SelName == fn and SPRB_SelLen and SPRB_FileLen(fn) == SPRB_SelLen then
            -- SPRB C: secerken cozulen veri kullanilir, dosya ikinci kez cozulmez
            currentBuild = SPRB_SelBuild
            SPRB_Log("dosya onbellekten: " .. fn .. " (" .. tostring(SPRB_SelLen) .. " bayt)")
        else
        setStatus("  Loading " .. fn .. "...")
        task.wait()
        local lb, lf = loadBuildFromFile(fn)
        if SPRB_LastConvert then SPRB_Log("cevirme: " .. tostring(SPRB_LastConvert)) end   -- SPRB 52
        if not lb then setStatus("  File not found: " .. fn) ; return end
        if lf == "Asu" then currentBuild = convertAsuToPRS(lb) else currentBuild = lb end
        SPRB_SelName, SPRB_SelBuild, SPRB_SelLen = fn, currentBuild, SPRB_FileLen(fn)
        end
        end
        if not currentBuild or not next(currentBuild) then setStatus("  Build empty") ; return end
        if getCurrentBuildCount() == 0 then setStatus("  No blocks found") ; return end


        if not Settings.infBlockEnabled and not SPRB_VerifyOnly then
            local totalNeeded = 0
            local totalHave = 0
            for blockName, blocks in pairs(currentBuild) do
                if type(blocks) == "table" then
                    local regular = isRegularBlock(blockName)
                    local needed = 0
                    for _, bi in pairs(blocks) do
                        local sz = nil
                        if regular and bi and bi.Size and bi.Size ~= "" then
                            sz = strV3(bi.Size) * (Settings.buildScale or 1)
                        end
                        needed = needed + (regular and calcSlots(sz) or 1)
                    end
                    local have = getRealBlockCount(blockName)
                    totalNeeded = totalNeeded + needed
                    totalHave = totalHave + math.min(have, needed)
                end
            end
            if totalNeeded > totalHave and totalHave > 0 then
                local pct = math.floor(totalHave / totalNeeded * 100)
                local warnGui = Instance.new("ScreenGui")
                warnGui.Name = "BlockLimitWarning"; warnGui.ResetOnSpawn = false
                warnGui.IgnoreGuiInset = true
                pcall(function() warnGui.Parent = LocalPlayer.PlayerGui end)
                local bg = Instance.new("Frame"); bg.Size = UDim2.new(1,0,1,0); bg.BackgroundColor3 = Color3.new(0,0,0); bg.BackgroundTransparency = 0.5; bg.Parent = warnGui
                local card = Instance.new("Frame"); card.Size = UDim2.new(0,320,0,150); card.Position = UDim2.new(0.5,-160,0.5,-75); card.BackgroundColor3 = Colors.BG; card.BorderSizePixel = 0; card.Parent = warnGui
                Instance.new("UICorner", card).CornerRadius = UDim.new(0,8)
                local cSt = Instance.new("UIStroke"); cSt.Color = Colors.Red; cSt.Thickness = 1.5; cSt.Transparency = 0.3; cSt.Parent = card
                local title = Instance.new("TextLabel"); title.Size = UDim2.new(1,-16,0,24); title.Position = UDim2.new(0,8,0,10); title.BackgroundTransparency = 1; title.Text = "YETERLİ BLOK YOK"; title.TextColor3 = Colors.Red; title.TextSize = 15; title.Font = Enum.Font.GothamBold; title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = card
                local msg = Instance.new("TextLabel"); msg.Size = UDim2.new(1,-16,0,36); msg.Position = UDim2.new(0,8,0,36); msg.BackgroundTransparency = 1; msg.Text = "Need: " .. totalNeeded .. " | Have: " .. totalHave .. " (" .. pct .. "%)"; msg.TextColor3 = Colors.Muted; msg.TextSize = 13; msg.Font = Enum.Font.GothamMedium; msg.TextXAlignment = Enum.TextXAlignment.Left; msg.TextWrapped = true; msg.Parent = card
                local okBtn = Instance.new("TextButton"); okBtn.Size = UDim2.new(0,100,0,32); okBtn.Position = UDim2.new(0,12,0,86); okBtn.BackgroundColor3 = Color3.fromRGB(180,50,20); okBtn.TextColor3 = Color3.fromRGB(255,220,220); okBtn.Text = "OK"; okBtn.TextSize = 13; okBtn.Font = Enum.Font.GothamBold; okBtn.BorderSizePixel = 0; okBtn.AutoButtonColor = true; okBtn.Parent = card
                Instance.new("UICorner", okBtn).CornerRadius = UDim.new(0,6)
                local infHint = Instance.new("TextLabel"); infHint.Size = UDim2.new(1,-16,0,16); infHint.Position = UDim2.new(0,8,0,120); infHint.BackgroundTransparency = 1; infHint.Text = "Sınırsız koymak için INF BLOK'u aç"; infHint.TextColor3 = Color3.fromRGB(255,180,80); infHint.TextSize = 10; infHint.Font = Enum.Font.GothamBold; infHint.TextXAlignment = Enum.TextXAlignment.Left; infHint.Parent = card
                local enBtn = Instance.new("TextButton"); enBtn.Size = UDim2.new(0,140,0,32); enBtn.Position = UDim2.new(1,-152,0,86); enBtn.BackgroundColor3 = Color3.fromRGB(30,80,30); enBtn.TextColor3 = Color3.fromRGB(140,255,140); enBtn.Text = "ENABLE"; enBtn.TextSize = 13; enBtn.Font = Enum.Font.GothamBold; enBtn.BorderSizePixel = 0; enBtn.AutoButtonColor = true; enBtn.Parent = card
                Instance.new("UICorner", enBtn).CornerRadius = UDim.new(0,6)
                local warned = false
                local cancelled = false
                local function closeWarn(cancel) cancelled = cancel or false; warned = true; pcall(function() warnGui:Destroy() end) end
                okBtn.MouseButton1Click:Connect(function() closeWarn(false) end)
                enBtn.MouseButton1Click:Connect(function()
                    Settings.infBlockEnabled = true
                    pcall(function()
                        local b = infFr and infFr:FindFirstChild("InfBlockToggle")
                        if b then b.Text = "INF Blok: Açık"; b.BackgroundColor3 = Color3.fromRGB(16,32,16) end
                    end)
                    saveSettings()
                    closeWarn(false)
                end)
                bg.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then closeWarn(false) end end)
                local t0 = tick()
                while not warned and tick() - t0 < 30 and not SPRB_StopRequested do task.wait(0.1) end
                closeWarn(SPRB_StopRequested and true or false)
                if cancelled then setStatus("  Build cancelled"); return end
            end
        end
        updateObjectsList()
        refreshMiniCounter(counterLabel)
        if updateBlocksDisplayGlobal then updateBlocksDisplayGlobal() end
        if progBar then progBar.Size = UDim2.new(0, 0, 1, 0) end
        setStatus("  Keep all tools equipped until build finishes")
        task.wait(0.8)
        local buildOk, placedIds
        buildOk, buildErr = pcall(function()
            local ok, ids = pasteBuild(currentBuild, function(msg, pct)
                setStatus("  " .. msg)
                refreshMiniCounter(counterLabel)
                if progBar then
                    TweenService:Create(progBar, TweenInfo.new(0.12), {Size = UDim2.new(math.clamp(pct/100,0,1), 0, 1, 0)}):Play()
                end
            end)
            placedIds = ids
            return ok
        end)
        if not buildOk then
            SPRB_LogStats.errors = SPRB_LogStats.errors + 1
            SPRB_Log("LUA HATASI (yapi): " .. tostring(buildErr))
            setStatus("  Build error: " .. tostring(buildErr))
            playUISound(UISoundConfig.error)
        elseif stopBuild then
            setStatus("  Build stopped")
        else
            playUISound(UISoundConfig.success)

            if placedIds then
                recentlyPlacedBlocks = {}
                local cnt = 0
                for _, blk in pairs(placedIds) do
                    if type(blk) == "userdata" and blk:FindFirstChild("PPart") then
                        recentlyPlacedBlocks[blk] = true
                        cnt = cnt + 1
                    end
                end
                if _RG then _RG.recentlyPlacedBlocks = recentlyPlacedBlocks end
            end
        end

        stopBuild = false
        isBuilding = false
        pcall(function()
            local sf = LocalPlayer:FindFirstChild("Settings")
            if sf then
                local sb = sf:FindFirstChild("ShareBlocks")
                if sb then sb.Value = shareBlocksOriginal end
            end
        end)
        refreshMiniCounter(counterLabel)
    end

    -- SPRB: Stop hazirlik asamasinda da calissin diye sarmalayici
    SPRB_BuildToken = 0
    -- takilan bir yapiyi zorla bitir: is parcacigi iptal, bayraklar sifir
    SPRB_ForceEnd = function(why)
        pcall(SPRB_AutoShow)
        local th = SPRB_BuildThread
        SPRB_BuildThread = nil
        SPRB_BuildToken = SPRB_BuildToken + 1
        if th and th ~= coroutine.running() then pcall(task.cancel, th) end
        isBuilding = false
        SPRB_BuildPending = false
        SPRB_StopRequested = false
        stopBuild = false
        pcall(function()
            local sf = LocalPlayer:FindFirstChild("Settings")
            local sb = sf and sf:FindFirstChild("ShareBlocks")
            if sb then sb.Value = shareBlocksOriginal end
        end)
        if SPRB_OnForceEnd then pcall(SPRB_OnForceEnd) SPRB_OnForceEnd = nil end
        if SPRB_instFinish then pcall(SPRB_instFinish) SPRB_instFinish = nil end
        SPRB_Log(tostring(why))
        SPRB_LogFlush()
        setStatus("  Build stopped")
    end
    SPRB_RunBuild = function(progBar, counterLabel, preData)
        if isBuilding or SPRB_BuildPending then
            setStatus("  Already building! (Stop Build ile durdur)")
            return
        end
        SPRB_BuildToken = SPRB_BuildToken + 1
        local tok = SPRB_BuildToken
        SPRB_BuildThread = coroutine.running()
        SPRB_StopRequested = false
        SPRB_BuildPending = true
        local label = preData and "SHAPE" or tostring(fileInput and fileInput.Text or "?")
        SPRB_LogBegin((SPRB_VerifyOnly and "ARSA DOGRULAMA (kurmadan): " or "yapi: ") .. label .. " | motor otobuild | alet modu " .. (SPRB_TOOL_MODE == "sopera" and "ele al" or "standart"))
        if SPRB_PendingLog then SPRB_Log(SPRB_PendingLog) SPRB_PendingLog = nil end
        if SPRB_WarnText then pcall(setStatus, "  " .. SPRB_WarnText) end
        pcall(SPRB_ToolsHide, true)
        if SPRB_OPT and SPRB_OPT.hideOthers and not SPRB_OthersHidden and not SPRB_VerifyOnly then
            SPRB_OthersAuto = true
            pcall(SPRB_SetOthersHidden, true)
        end
        if SPRB_OPT and SPRB_OPT.hideBuild and not SPRB_Hidden and not SPRB_VerifyOnly then
            SPRB_AutoHid = true
            pcall(SPRB_SetHidden, true)
            SPRB_Log("bloklar yapi sirasinda gizli (sadece senin ekraninda)")
        end
        local t0 = tick()
        local ok, err = pcall(runBuildFromFile, progBar, counterLabel, preData)
        if tok ~= SPRB_BuildToken then return end   -- bu sirada zorla bitirildi
        SPRB_BuildThread = nil
        local wasStop = SPRB_StopRequested or stopBuild
        SPRB_BuildPending = false
        SPRB_StopRequested = false
        isBuilding = false   -- hata olsa bile bayrak kapanir, yeni yapi baslayabilir
        stopBuild = false
        if not ok then
            SPRB_LogStats.errors = SPRB_LogStats.errors + 1
            SPRB_Log("LUA HATASI: " .. tostring(err))
            setStatus("  Build error: " .. tostring(err))
        end
        if SPRB_instFinish then pcall(SPRB_instFinish) SPRB_instFinish = nil end
        pcall(SPRB_AutoShow)
        -- SPRB 53: gorunur yapma bitene kadar FPS kaydi surer (en fazla 30 sn)
        pcall(function() SPRB_PhaseMark("Bloklar gorunur yapiliyor") end)
        do local tw = tick() while (SPRB_RevealBusy or 0) > 0 and tick() - tw < 30 do task.wait(0.1) end end
        pcall(SPRB_LogSummary)
        SPRB_Log(string.format("%s  %.1f sn | cevapsiz istek %d | hata %d",
            wasStop and "DURDURULDU" or "BITTI", tick() - t0, SPRB_LogStats.timeouts, SPRB_LogStats.errors))
        SPRB_LogFlush()
    end
    makeBtn("StealBuildBtn", "Save Build", buildStealFrame, function()
        if not selectedPlayer then setStatus("  Select a player first!") ; return end
        local fn = fileInput.Text
        if fn == "" then setStatus("  Enter a file name!") ; return end
        fn = fn:match("^%s*(.-)%s*$")
        setStatus("  Copying build from " .. selectedPlayer.Name .. "...")
        task.spawn(function()
            local buildData = copyBuild()
            if not buildData or not next(buildData) then
                setStatus("  No blocks found for " .. selectedPlayer.Name)
                return
            end
            local ok, fmt = saveBuildToFile(fn, buildData)
            if ok then
                _buildFilesCache = nil
                if refreshFiles then refreshFiles() end
                local count = 0
                for _, bl in pairs(buildData) do if type(bl) == "table" then count = count + #bl end end
                setStatus("  Saved " .. count .. " blocks to " .. fn .. " (" .. (fmt or "?") .. ")")
            else
                setStatus("  Save failed!")
            end
        end)
    end)

    -- SPRB: kurma isini Lexushub'in oto build'i yapar.
    -- Dosya okuma / arama / Asu cevirisi SoPeRa2'de kalir.
    -- SPRB: dosyayi Lexushub'in KENDI okuyucusu okur (ReadBuildDataFromPath):
    -- duz, Data-sarmal v1, BoatBuilderHub (BBH_ENCODED), lxm/lxc/lxz sikistirma.
    -- SoPeRa2'nin convertMcLaren donusumu devrede degil.
    local function SPRB_FindBuildPath(fn)
        local roots = { "", FOLDER_PREFIX, FOLDER_PATH .. "/", "Build/", "BABFT/", "BABFT/Build/", "LxBuildStorage/" }
        local exts = { ".Build", ".build", ".json", ".bh", ".BH", ".txt", "" }
        for _, r in ipairs(roots) do
            for _, e in ipairs(exts) do
                local p = r .. fn .. e
                if isfile(p) then return p end
            end
        end
        return nil
    end
    -- SPRB: build motoru secimi. Varsayilan SoPeRa2 (kendi pasteBuild'i).
    SPRB_BUILD_ENGINE = "sopera"   -- SPRB 46: tek motor (otobuild)
    makeBtn("BuildBtn", "Build", buildBuildFrame, function()
        if SPRB_BUILD_ENGINE == "lexus" then
            local fn = fileInput.Text
            if fn == "" then setStatus("  Enter a file name") return end
            local path = SPRB_FindBuildPath(fn)
            if not path then setStatus("  File not found: " .. fn) return end
            INF_BLOCKS_ENABLED = Settings.infBlockEnabled and true or false
            setStatus("  Building " .. fn .. " ...")
            LoadBlocksToWorkspace(path, nil, INF_BLOCKS_ENABLED)
            return
        end
        local dupeInfo = buildBuildFrame:FindFirstChild("DupeInfoFrame")
        local progBG = dupeInfo and dupeInfo:FindFirstChild("ProgressBarBG")
        local progBar = progBG and progBG:FindFirstChild("ProgressBarFill")
        task.spawn(function() SPRB_RunBuild(progBar) end)
    end)

    makeBtn("StopBuildBtn", "Stop Build", buildBuildFrame, function()
        if isBuilding or SPRB_BuildPending then
            stopBuild = true
            SPRB_StopRequested = true
            setStatus("  Stopping...")
            SPRB_Log("STOP istendi")
            SPRB_LogFlush()
            local tok = SPRB_BuildToken
            task.delay(5, function()
                if SPRB_BuildToken == tok and (isBuilding or SPRB_BuildPending) and SPRB_ForceEnd then
                    SPRB_ForceEnd("STOP: 5 sn icinde durmadi, zorla durduruldu")
                end
            end)
        elseif SPRB_LastAbort and ACTIVE_WORKSPACE_BUILD then
            pcall(SPRB_LastAbort)
            setStatus("  Stopping...")
        else
            setStatus("  Not building")
        end
    end)

    -- SPRB: denemelerde en iyi bulunan ayarlar sabit
    SPRB_TRANSP_MODE = "instant"
    SPRB_WELD_MODE = "fast"
    SPRB_WELDP_MODE = "par"
    SPRB_SCALE_MODE = "single"

    -- SPRB: optimizasyon dugmeleri (varsayilan acik). Sunucuya giden istekleri degistirmezler.
    SPRB_OPT = SPRB_OPT or {}
    local function SPRB_optBtn(key, label, settingKey)
        SPRB_OPT[key] = Settings[settingKey] ~= false
        local function txt() return label .. ": " .. (SPRB_OPT[key] and "Açık" or "Kapalı") end
        makeBtn("SPRB_Opt_" .. key .. "Toggle", txt(), buildBuildFrame, function()
            SPRB_OPT[key] = not SPRB_OPT[key]
            Settings[settingKey] = SPRB_OPT[key]
            local b = buildBuildFrame:FindFirstChild("SPRB_Opt_" .. key .. "Toggle")
            if b then b.Text = txt() end
            setStatus("  " .. txt())
            saveSettings()
        end)
    end
    -- SPRB 52: sabit ayarlar (dugmeleri kaldirildi)
    SPRB_OPT.grid, SPRB_OPT.yield, SPRB_OPT.count, SPRB_OPT.fastPiston = true, true, true, true
    SPRB_OPT.pweld, SPRB_OPT.placeLimit = false, true
    SPRB_optBtn("verify", "Gerçek doğrulama", "optVerify")
    SPRB_optBtn("hideBuild", "Yapı sırasında bloklarımı gizle", "optHideBuild")
    SPRB_optBtn("hideOthers", "Yapı sırasında diğer oyuncuların bloklarını gizle", "optHideOthers")
    SPRB_ZONE_MODE = (Settings.zoneMode == "off" or Settings.zoneMode == "skip") and Settings.zoneMode or "push"
    local zoneNames = {push = "İçeri it (3 stud'a kadar)", skip = "Taşanı koyma", off = "Kapalı"}
    local function zoneText() return "Arsa taşması: " .. zoneNames[SPRB_ZONE_MODE] end
    makeBtn("SPRB_ZoneToggle", zoneText(), buildBuildFrame, function()
        SPRB_ZONE_MODE = (SPRB_ZONE_MODE == "push" and "skip") or (SPRB_ZONE_MODE == "skip" and "off") or "push"
        Settings.zoneMode = SPRB_ZONE_MODE
        local b = buildBuildFrame:FindFirstChild("SPRB_ZoneToggle")
        if b then b.Text = zoneText() end
        setStatus("  " .. zoneText())
        saveSettings()
    end)
    -- SPRB 52: varsayilan yer alti (sutun); sira: sutun -> rastgele (deneme) -> gokyuzu (yedek)
    SPRB_UNDER_MODE = Settings.underMode2 or "column"
    if SPRB_UNDER_MODE ~= "rand" and SPRB_UNDER_MODE ~= "sky" then SPRB_UNDER_MODE = "column" end
    SPRB_UNDER = SPRB_UNDER_MODE ~= "sky"
    local underNames = {sky = "Gökyüzü (yedek)", column = "Yer altı (sütun)", rand = "Yer altı (rastgele dağıt, deneme)"}
    local function underText() return "Oluşturma yeri: " .. underNames[SPRB_UNDER_MODE] end
    makeBtn("SPRB_UnderToggle", underText(), buildBuildFrame, function()
        SPRB_UNDER_MODE = (SPRB_UNDER_MODE == "column" and "rand") or (SPRB_UNDER_MODE == "rand" and "sky") or "column"
        SPRB_UNDER = SPRB_UNDER_MODE ~= "sky"
        Settings.underMode2 = SPRB_UNDER_MODE
        Settings.underground = SPRB_UNDER
        local b = buildBuildFrame:FindFirstChild("SPRB_UnderToggle")
        if b then b.Text = underText() end
        setStatus("  " .. underText())
        saveSettings()
    end)
    SPRB_ORDER = "toplu"   -- SPRB 52: sabit
    makeBtn("SPRB_VerifyPlotBtn", "Arsadaki yapıyı doğrula (kurmadan)", buildBuildFrame, function()
        if isBuilding or SPRB_BuildPending then setStatus("  Önce yapı bitsin") return end
        local dupeInfo = buildBuildFrame:FindFirstChild("DupeInfoFrame")
        local progBG = dupeInfo and dupeInfo:FindFirstChild("ProgressBarBG")
        local progBar = progBG and progBG:FindFirstChild("ProgressBarFill")
        task.spawn(function()
            SPRB_VerifyOnly = true
            local ok, e = pcall(SPRB_RunBuild, progBar)
            SPRB_VerifyOnly = false
            if not ok then setStatus("  Doğrulama hatası: " .. tostring(e)) end
        end)
    end)
    local function othText() return "Diğer oyuncuların blokları: " .. (SPRB_OthersHidden and "Gizli (göster)" or "Görünür (gizle)") end
    makeBtn("SPRB_HideOthersToggle", othText(), buildBuildFrame, function()
        SPRB_OthersAuto = false
        SPRB_SetOthersHidden(not SPRB_OthersHidden)
        setStatus("  " .. othText())
    end)
    SPRB_OthersBtnRefresh = function()
        local b = buildBuildFrame:FindFirstChild("SPRB_HideOthersToggle")
        if b then b.Text = othText() end
    end
    local function hideText() return "Bloklarım: " .. (SPRB_Hidden and "Gizli (göster)" or "Görünür (gizle)") end
    makeBtn("SPRB_HideMineToggle", hideText(), buildBuildFrame, function()
        SPRB_AutoHid = false
        SPRB_SetHidden(not SPRB_Hidden)
        setStatus("  " .. hideText())
    end)
    SPRB_ShowRate = math.clamp(math.floor(tonumber(Settings.showRate) or 3000), 100, 50000)
    makeLabel("GÖSTERME HIZI (parça/kare, 100 - 50000)", buildBuildFrame)
    local srInp = makeInput("ShowRateInput", "örnek: 3000", buildBuildFrame)
    srInp.Text = tostring(SPRB_ShowRate)
    srInp.FocusLost:Connect(function()
        local v = tonumber(srInp.Text)
        if v then SPRB_ShowRate = math.clamp(math.floor(v), 100, 50000) Settings.showRate = SPRB_ShowRate saveSettings() end
        srInp.Text = tostring(SPRB_ShowRate)
        setStatus("  Gösterme hızı: " .. SPRB_ShowRate .. " parça/kare")
    end)
    SPRB_ChunkN = 2000   -- SPRB 52: sabit
    SPRB_SettleMax = math.clamp(math.floor(tonumber(Settings.settleMax) or 150), 10, 300)
    makeLabel("OTURMA EN FAZLA BEKLEME (sn, 10 - 300)", buildBuildFrame)
    local smInp = makeInput("SettleMaxInput", "örnek: 150", buildBuildFrame)
    smInp.Text = tostring(SPRB_SettleMax)
    smInp.FocusLost:Connect(function()
        local v = tonumber(smInp.Text)
        if v then SPRB_SettleMax = math.clamp(math.floor(v), 10, 300) Settings.settleMax = SPRB_SettleMax saveSettings() end
        smInp.Text = tostring(SPRB_SettleMax)
        setStatus("  Oturma en fazla: " .. SPRB_SettleMax .. " sn")
    end)
    SPRB_HideBtnRefresh = function()
        local b = buildBuildFrame:FindFirstChild("SPRB_HideMineToggle")
        if b then b.Text = hideText() end
    end
    SPRB_PlaceBase = 40   -- SPRB 52: toplu sirada kullanilmaz

    -- SPRB 37: pistonlar her zaman yerinde, gruplu; tekrar her zaman tam hizli
    SPRB_PPLACE = "inplace"
    SPRB_PBULK = true
    SPRB_PNOWAIT = true
    SPRB_PFAST = 2
    SPRB_PDIRECT = true   -- SPRB 52: sabit (dogrudan tam hizli)
    SPRB_PBATCH, SPRB_PBATCH_GAP = 10, 0.5
    -- tam hizli: ayni pistona basma araligi ve en fazla sure
    SPRB_PFASTGAP = math.clamp(tonumber(Settings.pistonFastGap) or 0.3, 0.1, 10)
    makeLabel("TAM HIZLI BASMA ARALIGI (sn, ayni piston)", buildBuildFrame)
    local pfgInp = makeInput("PistonFastGapInput", "örnek: 0.3", buildBuildFrame)
    pfgInp.Text = tostring(SPRB_PFASTGAP)
    pfgInp.FocusLost:Connect(function()
        local v = tonumber((pfgInp.Text or ""):gsub(",", "."))
        if v then SPRB_PFASTGAP = math.clamp(v, 0.1, 10) Settings.pistonFastGap = SPRB_PFASTGAP saveSettings() end
        pfgInp.Text = tostring(SPRB_PFASTGAP)
        setStatus("  Basma araligi: " .. SPRB_PFASTGAP .. " sn")
    end)
    SPRB_PFASTMAX = math.clamp(tonumber(Settings.pistonFastMax) or 20, 3, 120)
    makeLabel("TAM HIZLI EN FAZLA SURE (sn, 3 - 120)", buildBuildFrame)
    local pfmInp = makeInput("PistonFastMaxInput", "örnek: 20", buildBuildFrame)
    pfmInp.Text = tostring(SPRB_PFASTMAX)
    pfmInp.FocusLost:Connect(function()
        local v = tonumber((pfmInp.Text or ""):gsub(",", "."))
        if v then SPRB_PFASTMAX = math.clamp(v, 3, 120) Settings.pistonFastMax = SPRB_PFASTMAX saveSettings() end
        pfmInp.Text = tostring(SPRB_PFASTMAX)
        setStatus("  Tam hizli en fazla: " .. SPRB_PFASTMAX .. " sn")
    end)


    local PreviewBtn = makeBtn("PreviewBtn", "Preview", buildBuildFrame, function()
        if not currentBuild or not next(currentBuild) then setStatus("  No build loaded") ; return end
        if previewActive then
            clearPreview()
            updateObjectsList()
            setStatus("  Preview cleared")
        else
            createPreview(currentBuild)
            updateObjectsList()
            setStatus("  Preview created")
        end
    end)
    updatePreviewButtonGlobal = function()
        if PreviewBtn then PreviewBtn.Text = previewActive and "Ön izlemeyi temizle" or "Ön izleme" end
    end
    local DockCounter = Instance.new("TextLabel")
    DockCounter.Name = "AutoBuildCounter"
    DockCounter.Size = UDim2.new(1, 0, 0, 26)
    DockCounter.BackgroundColor3 = Colors.PanelSoft
    DockCounter.BackgroundTransparency = 0
    DockCounter.BorderSizePixel = 0
    DockCounter.Text = "  Blok: 0 | Konan: 0"
    DockCounter.TextColor3 = Colors.Text
    DockCounter.TextSize = 11
    DockCounter.Font = Enum.Font.GothamSemibold
    DockCounter.TextXAlignment = Enum.TextXAlignment.Left
    DockCounter.Parent = T1frame
    stylizeCard(DockCounter, Colors.PanelSoft, Colors.Border, 3)

    RunService.Heartbeat:Connect(function()
        if tick() - (SPRB_DockT or 0) < 0.5 then return end   -- SPRB: saniyede 2 kez yeter
        SPRB_DockT = tick()
        if DockCounter and DockCounter.Parent and T1frame.Visible then
            refreshMiniCounter(DockCounter)
            DockCounter.Text = "  " .. DockCounter.Text
        end
    end)

    makeLabel("BUILD SCALE / OFFSET", buildBuildFrame)
    local bsInput = makeInput("BuildScale", "Scale (default 1.0)", buildBuildFrame)
    bsInput.Text = tostring(Settings.buildScale)
    bsInput.FocusLost:Connect(function()
        local v = tonumber(bsInput.Text)
        if v and v >= 0.01 and v <= 20 then
            Settings.buildScale = v
            if previewActive and currentBuild then createPreview(currentBuild, selectedObjectName) end
        else bsInput.Text = tostring(Settings.buildScale) end
    end)

    local function makeOffsetInput(axis, key)
        local inp = makeInput(axis.."Off", axis .. " Offset", buildBuildFrame)
        inp.Text = tostring(Settings[key])
        inp.FocusLost:Connect(function()
            local v = tonumber(inp.Text)
            if v then
                Settings[key] = v
                if previewActive and currentBuild then createPreview(currentBuild, selectedObjectName) end
            else inp.Text = tostring(Settings[key]) end
        end)
    end
    makeOffsetInput("X", "buildOffsetX")
    makeOffsetInput("Y", "buildOffsetY")
    makeOffsetInput("Z", "buildOffsetZ")

    Settings.buildSpeed = 0   -- SPRB 52: sabit (sinirsiz; sunucu zaten sinirliyor)

    makeLabel("EXCLUDED BLOCKS (click to toggle)", buildBuildFrame)
    local exclScroll = Instance.new("ScrollingFrame")
    exclScroll.Name = "ExclScroll"
    exclScroll.Size = UDim2.new(1, 0, 0, 100)
    exclScroll.BackgroundColor3 = Colors.Panel
    exclScroll.BackgroundTransparency = 0
    exclScroll.BorderSizePixel = 0
    exclScroll.ScrollBarThickness = 0
    exclScroll.ScrollBarImageColor3 = Colors.Muted
    exclScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    exclScroll.Parent = buildBuildFrame
    local esc = Instance.new("UICorner")
    esc.CornerRadius = UDim.new(0, 5)
    esc.Parent = exclScroll
    local esl = Instance.new("UIListLayout")
    esl.Padding = UDim.new(0, 2)
    esl.SortOrder = Enum.SortOrder.LayoutOrder
    esl.Parent = exclScroll
    local esp = Instance.new("UIPadding")
    esp.PaddingTop = UDim.new(0, 3)
    esp.PaddingBottom = UDim.new(0, 3)
    esp.PaddingLeft = UDim.new(0, 3)
    esp.PaddingRight = UDim.new(0, 3)
    esp.Parent = exclScroll
    esl:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        setScrollCanvas(exclScroll, esl.AbsoluteContentSize.Y, 8)
    end)

    local function refreshExclusionList()
        for _, c in pairs(exclScroll:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        if not currentBuild or not next(currentBuild) then return end
        for blockName, blocks in pairs(currentBuild) do
            local cnt = type(blocks) == "table" and #blocks or 0
            local isExcl = Settings.excludedBlocks[blockName] or false
            local ob = Instance.new("TextButton")
            ob.Size = UDim2.new(1, -4, 0, 22)
            ob.BackgroundColor3 = isExcl and Color3.fromRGB(60, 16, 16) or Colors.PanelElevated
            ob.BackgroundTransparency = 0
            ob.BorderSizePixel = 0
            ob.Text = "  " .. (isExcl and "[X] " or "[ ] ") .. blockName .. " (" .. cnt .. ")"
            ob.TextColor3 = isExcl and Color3.fromRGB(255, 120, 120) or Colors.Text
            ob.TextSize = 10
            ob.Font = Enum.Font.Gotham
            ob.TextXAlignment = Enum.TextXAlignment.Left
            ob.Parent = exclScroll
            local obc = Instance.new("UICorner")
            obc.CornerRadius = UDim.new(0, 4)
            obc.Parent = ob
            ob.MouseButton1Click:Connect(function()
                if Settings.excludedBlocks[blockName] then
                    Settings.excludedBlocks[blockName] = nil
                else
                    Settings.excludedBlocks[blockName] = true
                end
                refreshExclusionList()
            end)
        end
    end

    function updateBlocksDisplay()
        for _, c in pairs(T2frame:GetChildren()) do
            if c.Name == "BlocksScrollFrame" or c.Name == "BlocksInfoLabel" then
                c:Destroy()
            end
        end
        if not currentBuild or not next(currentBuild) then return end

        local totalNeeded = 0
        local totalHave = 0
        local blockStats = {}
        for blockName, blocks in pairs(currentBuild) do
            if type(blocks) == "table" then
                local regular = isRegularBlock(blockName)
                local needed = 0
                for _, bi in pairs(blocks) do
                    local sz = nil
                    if regular and bi and bi.Size and bi.Size ~= "" then
                        sz = strV3(bi.Size) * (Settings.buildScale or 1)
                    end
                    needed = needed + (regular and calcSlots(sz) or 1)
                end
                local have = getRealBlockCount(blockName)
                totalNeeded = totalNeeded + needed
                totalHave = totalHave + math.min(have, needed)
                blockStats[blockName] = {needed=needed, have=have, count=#blocks, regular=regular}
            end
        end

        local infLabel = Instance.new("TextLabel")
        infLabel.Name = "BlocksInfoLabel"
        infLabel.Size = UDim2.new(1, 0, 0, 22)
        infLabel.BackgroundColor3 = Color3.fromRGB(14,14,14)
        infLabel.BackgroundTransparency = 0
        infLabel.BorderSizePixel = 0
        infLabel.TextColor3 = Colors.Muted
        infLabel.TextSize = 10
        infLabel.Font = Enum.Font.GothamSemibold
        infLabel.TextXAlignment = Enum.TextXAlignment.Left
        local maxInvSlot = 0
        for blockName, stat in pairs(blockStats) do
            if stat.have > maxInvSlot then maxInvSlot = stat.have end
        end
        local partsNeeded = maxInvSlot > 0 and math.ceil(totalNeeded / maxInvSlot) or "?"
        if Settings.infBlockEnabled then
            infLabel.Text = "  INF: ~" .. partsNeeded .. " parts | Total blocks: " .. totalNeeded
            infLabel.TextColor3 = Color3.fromRGB(180, 140, 50)
        else
            local pct = totalNeeded > 0 and math.floor(math.min(totalHave,totalNeeded)/totalNeeded*100) or 0
            infLabel.Text = "  Total: " .. totalNeeded .. " blocks  |  Have: " .. pct .. "%"
            infLabel.TextColor3 = pct >= 100 and Colors.Green or Colors.Muted
        end
        local ilc = Instance.new("UICorner") ; ilc.CornerRadius = UDim.new(0,4) ; ilc.Parent = infLabel
        infLabel.Parent = T2frame

        local bscroll = Instance.new("ScrollingFrame")
        bscroll.Name = "BlocksScrollFrame"
        bscroll.Size = UDim2.new(1, 0, 1, -30)
        bscroll.Position = UDim2.new(0, 0, 0, 28)
        bscroll.BackgroundTransparency = 1
        bscroll.ScrollBarThickness = 0
        bscroll.ScrollBarImageColor3 = Color3.fromRGB(70,70,70)
        bscroll.CanvasSize = UDim2.new(0,0,0,0)
        bscroll.Parent = T2frame

        local bgl = Instance.new("UIGridLayout")
        bgl.CellSize = UDim2.new(0, 90, 0, 115)
        bgl.CellPadding = UDim2.new(0, 4, 0, 4)
        bgl.SortOrder = Enum.SortOrder.LayoutOrder
        bgl.Parent = bscroll
        local bgp = Instance.new("UIPadding")
        bgp.PaddingTop = UDim.new(0, 4) ; bgp.PaddingBottom = UDim.new(0, 4)
        bgp.PaddingLeft = UDim.new(0, 4) ; bgp.PaddingRight = UDim.new(0, 4)
        bgp.Parent = bscroll
        bgl:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            setScrollCanvas(bscroll, bgl.AbsoluteContentSize.Y, 10)
        end)

        for blockName, stat in pairs(blockStats) do
            local needed = stat.needed
            local have = stat.have
            local enough = have >= needed

            local bf = Instance.new("Frame")
            bf.BackgroundColor3 = Color3.fromRGB(16,16,16)
            bf.BackgroundTransparency = 0
            bf.BorderSizePixel = 0
            bf.Parent = bscroll
            local bfc = Instance.new("UICorner") ; bfc.CornerRadius = UDim.new(0,5) ; bfc.Parent = bf
            local bfs = Instance.new("UIStroke")
            bfs.Color = enough and Color3.fromRGB(40,90,40) or Color3.fromRGB(90,40,40)
            bfs.Thickness = 1 ; bfs.Parent = bf

            local img = Instance.new("ImageLabel")
            img.Size = UDim2.new(1,-8,0,60)
            img.Position = UDim2.new(0,4,0,4)
            img.BackgroundTransparency = 1
            img.ScaleType = Enum.ScaleType.Fit
            img.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
            img.Parent = bf
            pcall(function()
                local bg = LocalPlayer.PlayerGui:FindFirstChild("BuildGui")
                local inv = bg and bg:FindFirstChild("InventoryFrame")
                local sf = inv and inv:FindFirstChild("ScrollingFrame")
                local bframe = sf and sf:FindFirstChild("BlocksFrame")
                local bb = bframe and bframe:FindFirstChild(blockName)
                local ti = bb and bb:FindFirstChild("TypeIcon")
                if ti and ti.Image ~= "" then img.Image = ti.Image end
            end)

            local nl = Instance.new("TextLabel")
            nl.Size = UDim2.new(1,0,0,14)
            nl.Position = UDim2.new(0,0,0,66)
            nl.BackgroundTransparency = 1
            nl.Text = blockName:gsub("Block",""):gsub("([A-Z])"," %1"):match("^%s*(.-)%s*$")
            nl.TextColor3 = Colors.Text
            nl.TextSize = 9 ; nl.Font = Enum.Font.GothamSemibold
            nl.TextScaled = true ; nl.Parent = bf

            local cl = Instance.new("TextLabel")
            cl.Size = UDim2.new(1,0,0,13)
            cl.Position = UDim2.new(0,0,0,81)
            cl.BackgroundTransparency = 1
            cl.Text = needed .. " need / " .. have .. " have"
            cl.TextColor3 = enough and Colors.Green or Colors.Red
            cl.TextSize = 10 ; cl.Font = Enum.Font.GothamSemibold
            cl.TextScaled = true ; cl.Parent = bf

            local bc = Instance.new("TextLabel")
            bc.Size = UDim2.new(1,0,0,11)
            bc.Position = UDim2.new(0,0,0,95)
            bc.BackgroundTransparency = 1
            bc.Text = stat.count .. " part" .. (stat.count~=1 and "s" or "")
            bc.TextColor3 = Colors.Muted
            bc.TextSize = 9 ; bc.Font = Enum.Font.GothamMedium
            bc.TextScaled = true ; bc.Parent = bf

            local pbar = Instance.new("Frame")
            pbar.Size = UDim2.new(1,-8,0,3)
            pbar.Position = UDim2.new(0,4,1,-5)
            pbar.BackgroundColor3 = Color3.fromRGB(35,35,35)
            pbar.BorderSizePixel = 0 ; pbar.Parent = bf
            local pbc = Instance.new("UICorner") ; pbc.CornerRadius = UDim.new(1,0) ; pbc.Parent = pbar
            local pfill = Instance.new("Frame")
            pfill.Size = UDim2.new(math.clamp(have/math.max(needed,1),0,1),0,1,0)
            pfill.BackgroundColor3 = enough and Colors.Green or Colors.Red
            pfill.BorderSizePixel = 0 ; pfill.Parent = pbar
            local pfillc = Instance.new("UICorner") ; pfillc.CornerRadius = UDim.new(1,0) ; pfillc.Parent = pfill

            local isExcl = Settings.excludedBlocks[blockName] or false
            local hasRepl = Settings.blockReplacements and Settings.blockReplacements[blockName] or nil
            local isBlockType = blockName:sub(-5) == "Block"

            local mBtn = Instance.new("TextButton")
            mBtn.Name = "MatRepl_" .. blockName
            mBtn.Size = UDim2.new(0, 16, 0, 16)
            mBtn.Position = UDim2.new(1, -36, 0, 2)
            mBtn.BackgroundColor3 = hasRepl and Color3.fromRGB(30, 80, 140) or Color3.fromRGB(40, 40, 40)
            mBtn.BackgroundTransparency = 0
            mBtn.BorderSizePixel = 0
            mBtn.Text = "M"
            mBtn.TextColor3 = hasRepl and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 120, 120)
            mBtn.TextSize = 10
            mBtn.Font = Enum.Font.GothamBold
            mBtn.ZIndex = 10
            mBtn.Parent = bf
            local mBtnC = Instance.new("UICorner") ; mBtnC.CornerRadius = UDim.new(0, 3) ; mBtnC.Parent = mBtn
            mBtn.MouseButton1Click:Connect(function()
                if activeDropdownClose then pcall(activeDropdownClose) end

                local allOpts = {}
                for _, bp in ipairs(BuildingParts:GetChildren()) do
                    local bn = bp.Name
                    local endsBlock = bn:sub(-5) == "Block"
                    if isBlockType and endsBlock then
                        allOpts[#allOpts+1] = bn
                    elseif not isBlockType and not endsBlock then
                        allOpts[#allOpts+1] = bn
                    end
                end
                table.sort(allOpts, function(a, b) return a:lower() < b:lower() end)

                local container = Instance.new("Frame")
                container.Name = "MatPopup_" .. blockName
                container.BackgroundColor3 = Colors.Panel
                container.BackgroundTransparency = 0
                container.BorderSizePixel = 0
                container.ZIndex = 210
                container.Visible = false
                container.ClipsDescendants = true
                container.Parent = DropdownLayer
                local contC = Instance.new("UICorner") ; contC.CornerRadius = UDim.new(0, 6) ; contC.Parent = container
                local contS = Instance.new("UIStroke") ; contS.Color = Colors.Border ; contS.Thickness = 1 ; contS.Parent = container

                local searchBox = Instance.new("TextBox")
                searchBox.Name = "SearchBox"
                searchBox.Size = UDim2.new(1, -12, 0, 26)
                searchBox.Position = UDim2.new(0, 6, 0, 6)
                searchBox.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
                searchBox.BackgroundTransparency = 0
                searchBox.BorderSizePixel = 0
                searchBox.Text = ""
                searchBox.PlaceholderText = "Ara..."
                searchBox.PlaceholderColor3 = Color3.fromRGB(90, 90, 90)
                searchBox.TextColor3 = Color3.fromRGB(220, 220, 220)
                searchBox.TextSize = 12
                searchBox.Font = Enum.Font.Gotham
                searchBox.ZIndex = 212
                searchBox.ClearTextOnFocus = false
                searchBox.Parent = container
                local sbC = Instance.new("UICorner") ; sbC.CornerRadius = UDim.new(0, 4) ; sbC.Parent = searchBox
                local sbP = Instance.new("UIPadding") ; sbP.PaddingLeft = UDim.new(0, 6) ; sbP.Parent = searchBox

                local listFrame = Instance.new("Frame")
                listFrame.Name = "ListFrame"
                listFrame.BackgroundTransparency = 1
                listFrame.ClipsDescendants = true
                listFrame.ZIndex = 211
                listFrame.Parent = container

                local scroll = Instance.new("ScrollingFrame")
                scroll.Name = "Scroll"
                scroll.Size = UDim2.new(1, 0, 1, 0)
                scroll.BackgroundTransparency = 1
                scroll.ScrollBarThickness = 4
                scroll.ScrollBarImageColor3 = Colors.Muted
                scroll.ZIndex = 211
                scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
                scroll.Parent = listFrame
                local sL = Instance.new("UIListLayout") ; sL.Padding = UDim.new(0, 1) ; sL.Parent = scroll
                local sP = Instance.new("UIPadding") ; sP.PaddingTop = UDim.new(0, 2) ; sP.PaddingBottom = UDim.new(0, 4) ; sP.Parent = scroll

                local optionBtns = {}
                local function populateList(filter)
                    for _, ob in ipairs(optionBtns) do pcall(function() ob:Destroy() end) end
                    optionBtns = {}
                    local filtered = {}
                    local fl = filter:lower():gsub("^%s*(.-)%s*$", "%1")
                    for _, opt in ipairs(allOpts) do
                        if fl == "" or opt:lower():find(fl, 1, true) then
                            filtered[#filtered+1] = opt
                        end
                    end
                    for _, opt in ipairs(filtered) do
                        local ob = Instance.new("TextButton")
                        ob.Size = UDim2.new(1, -12, 0, 24)
                        ob.BackgroundColor3 = (hasRepl == opt) and Color3.fromRGB(30, 60, 100) or Colors.PanelElevated
                        ob.BackgroundTransparency = 0
                        ob.BorderSizePixel = 0
                        ob.Text = "  " .. opt
                        ob.TextColor3 = (hasRepl == opt) and Color3.fromRGB(255, 255, 255) or Colors.Text
                        ob.TextSize = 11
                        ob.Font = Enum.Font.Gotham
                        ob.TextXAlignment = Enum.TextXAlignment.Left
                        ob.ZIndex = 212
                        ob.Parent = scroll
                        local obc = Instance.new("UICorner") ; obc.CornerRadius = UDim.new(0, 3) ; obc.Parent = ob
                        ob.MouseEnter:Connect(function()
                            TweenService:Create(ob, TweenInfo.new(0.1), {BackgroundColor3 = (hasRepl == opt) and Color3.fromRGB(40, 75, 120) or Colors.ActiveBG:Lerp(Colors.PanelElevated, 0.6)}):Play()
                        end)
                        ob.MouseLeave:Connect(function()
                            TweenService:Create(ob, TweenInfo.new(0.1), {BackgroundColor3 = (hasRepl == opt) and Color3.fromRGB(30, 60, 100) or Colors.PanelElevated}):Play()
                        end)
                        ob.MouseButton1Click:Connect(function()
                            Settings.blockReplacements = Settings.blockReplacements or {}
                            if hasRepl == opt then
                                Settings.blockReplacements[blockName] = nil
                                mBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
                                mBtn.TextColor3 = Color3.fromRGB(120, 120, 120)
                                nl.Text = blockName:gsub("Block",""):gsub("([A-Z])"," %1"):match("^%s*(.-)%s*$")
                                nl.TextColor3 = Colors.Text
                            else
                                Settings.blockReplacements[blockName] = opt
                                mBtn.BackgroundColor3 = Color3.fromRGB(30, 80, 140)
                                mBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                                nl.Text = opt:gsub("Block",""):gsub("([A-Z])"," %1"):match("^%s*(.-)%s*$")
                                nl.TextColor3 = Color3.fromRGB(100, 180, 255)
                            end
                            saveSettings()
                            closeMatPopup()
                            pcall(updateBlocksDisplay)
                        end)
                        optionBtns[#optionBtns+1] = ob
                    end
                    scroll.CanvasSize = UDim2.new(0, 0, 0, math.max(30, #filtered * 25 + 6))
                end

                searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                    populateList(searchBox.Text)
                end)

                local ap = mBtn.AbsolutePosition
                local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
                local cw = 220
                local ch = 260
                local px = math.clamp(ap.X - cw + 16, 6, vp.X - cw - 6)
                local py = ap.Y + 18
                if py + ch > vp.Y - 6 then py = ap.Y - ch - 4 end
                container.Position = UDim2.new(0, px, 0, py)
                container.Size = UDim2.new(0, cw, 0, ch)
                listFrame.Position = UDim2.new(0, 0, 0, 36)
                listFrame.Size = UDim2.new(1, 0, 1, -40)

                populateList("")
                container.Visible = true
                container.Size = UDim2.new(0, cw, 0, 4)
                TweenService:Create(container, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, cw, 0, ch)}):Play()
                task.defer(function() searchBox:CaptureFocus() end)

                local function closeMatPopup()
                    TweenService:Create(container, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, cw, 0, 4)}):Play()
                    task.delay(0.12, function()
                        pcall(function() container:Destroy() end)
                    end)
                    if activeDropdownClose == closeMatPopup then activeDropdownClose = nil end
                end
                activeDropdownClose = closeMatPopup
                DropdownLayer.InputBegan:Connect(function(inp)
                    if not container.Visible then return end
                    if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
                    local mx, my = inp.Position.X, inp.Position.Y
                    local cp = container.AbsolutePosition
                    local cs = container.AbsoluteSize
                    if mx < cp.X or mx > cp.X + cs.X or my < cp.Y or my > cp.Y + cs.Y then
                        closeMatPopup()
                    end
                end)
            end)

            local xBtn = Instance.new("TextButton")
            xBtn.Name = "ExclX_" .. blockName
            xBtn.Size = UDim2.new(0, 16, 0, 16)
            xBtn.Position = UDim2.new(1, -18, 0, 2)
            xBtn.BackgroundColor3 = isExcl and Color3.fromRGB(180, 40, 40) or Color3.fromRGB(40, 40, 40)
            xBtn.BackgroundTransparency = 0
            xBtn.BorderSizePixel = 0
            xBtn.Text = "X"
            xBtn.TextColor3 = isExcl and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 120, 120)
            xBtn.TextSize = 10
            xBtn.Font = Enum.Font.GothamBold
            xBtn.ZIndex = 10
            xBtn.Parent = bf
            local xBtnC = Instance.new("UICorner") ; xBtnC.CornerRadius = UDim.new(0, 3) ; xBtnC.Parent = xBtn
            xBtn.MouseButton1Click:Connect(function()
                if Settings.excludedBlocks[blockName] then
                    Settings.excludedBlocks[blockName] = nil
                else
                    Settings.excludedBlocks[blockName] = true
                end

                local nowExcl = Settings.excludedBlocks[blockName] or false
                xBtn.BackgroundColor3 = nowExcl and Color3.fromRGB(180, 40, 40) or Color3.fromRGB(40, 40, 40)
                xBtn.TextColor3 = nowExcl and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 120, 120)
                bfs.Color = nowExcl and Color3.fromRGB(120, 40, 40) or (enough and Color3.fromRGB(40,90,40) or Color3.fromRGB(90,40,40))

                pcall(refreshExclusionList)
            end)
        end
    end
    updateBlocksDisplayGlobal = updateBlocksDisplay
    end

    task.wait()
    -- SPRB: BLOCKS sekmesi cikarildi, gerekli-bloklar gorunumu devre disi
    updateBlocksDisplay = function() end
    updateBlocksDisplayGlobal = updateBlocksDisplay

    createBuildContent()



    local function createInfBlockContent()
    makeLabel("INF BLOCK", infFr)
    local infToggle = makeBtn("InfBlockToggle", "INF Blok: " .. (Settings.infBlockEnabled and "Açık" or "Kapalı"), infFr, function()
        Settings.infBlockEnabled = not Settings.infBlockEnabled
        local b = infFr:FindFirstChild("InfBlockToggle")
        if b then
            b.Text = "INF Blok: " .. (Settings.infBlockEnabled and "Açık" or "Kapalı")
            b.BackgroundColor3 = Settings.infBlockEnabled and Color3.fromRGB(16,32,16) or Colors.PanelElevated
        end
        saveSettings()
    end)

    -- SPRB: alet modu. Lexushub = orijinal (cantadan RF, varsayilan).
    -- SoPeRa2 = equipAllTools ile aletleri ele alir.
    SPRB_TOOL_MODE = (Settings.toolMode == "sopera") and "sopera" or "lexus"
    local function toolModeText()
        return "Alet modu: " .. (SPRB_TOOL_MODE == "sopera" and "Ele al" or "Standart")
    end
    makeBtn("ToolModeToggle", toolModeText(), infFr, function()
        SPRB_TOOL_MODE = (SPRB_TOOL_MODE == "sopera") and "lexus" or "sopera"
        Settings.toolMode = SPRB_TOOL_MODE
        local b = infFr:FindFirstChild("ToolModeToggle")
        if b then b.Text = toolModeText() end
        setStatus("  " .. toolModeText())
        saveSettings()
    end)

    end
    createInfBlockContent()
    local _SG = {}
    function createShapeGUI_Part1A(_SG)
    makeLabel("SHAPE BUILDER", rainFr)
    local shapeBlockName = "WoodBlock"
    local function getBlockOpts()
        local opts = {}
        for _, bp in ipairs(BuildingParts:GetChildren()) do
            if bp.Name:sub(-5) == "Block" then
                table.insert(opts, bp.Name)
            end
        end
        table.sort(opts, function(a, b) return a:lower() < b:lower() end)
        return opts
    end
    local shapeBlockDD, _ = makeDropdown("ShapeBlockDD", getBlockOpts, rainFr, function(nm)
        shapeBlockName = nm
        _SG.shapeBlockName = nm
    end)
    shapeBlockDD.Text = shapeBlockName
    shapeBlockDD.TextColor3 = Colors.Text

    local shapeFrameNames = {"sphere", "donut", "cube", "pyramid", "cylinder", "cone", "floors", "gear"}
    local shapeFrames = {}

    local shapeTypes = {{name = "sphere", display = "küre"}, {name = "donut", display = "simit"}, {name = "cube", display = "küp"}, {name = "pyramid", display = "piramit"}, {name = "cylinder", display = "silindir"}, {name = "cone", display = "koni"}, {name = "floors", display = "katlar"}, {name = "gear", display = "dişli"}}
    local shapeType = "sphere"
    local shapeFileInput = nil
    local sDD, _ = makeDropdown("ShapeTypeDD", function() return shapeTypes end, rainFr, function(nm)
        shapeType = nm
        _SG.shapeType = nm
        for _, sn in ipairs(shapeFrameNames) do
            local f = shapeFrames[sn]
            if f then f.Visible = (sn == nm) end
        end

        if shapeFileInput then shapeFileInput.Text = nm end
    end)
    sDD.Text = "küre"
    sDD.TextColor3 = Colors.Text

    do
        local fr = Instance.new("Frame")
        fr.Size = UDim2.new(1, 0, 0, 0)
        fr.BackgroundTransparency = 1
        fr.AutomaticSize = Enum.AutomaticSize.Y
        fr.Parent = rainFr
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 3)
        lay.Parent = fr
        local getR = makeNumInput("Radius:", 10, 0.01, 999999, 1, fr)
        local getSeg = makeNumInput("Segments:", 12, 3, 9999, 1, fr)
        local getThick = makeNumInput("Thickness:", 0.2, 0.01, 999999, 0.1, fr)
        shapeFrames.sphere = fr
        shapeFrames._sph = {getR, getSeg, getThick}
    end

    do
        local fr = Instance.new("Frame")
        fr.Size = UDim2.new(1, 0, 0, 0)
        fr.BackgroundTransparency = 1
        fr.AutomaticSize = Enum.AutomaticSize.Y
        fr.Parent = rainFr
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 3)
        lay.Parent = fr
        local getMR = makeNumInput("Major Radius:", 10, 0.01, 999999, 1, fr)
        local getmr = makeNumInput("Minor Radius:", 3, 0.01, 999999, 0.5, fr)
        local getMS = makeNumInput("Major Segs:", 24, 3, 9999, 2, fr)
        local getms = makeNumInput("Minor Segs:", 12, 3, 9999, 2, fr)
        local getThick = makeNumInput("Thickness:", 0.2, 0.01, 999999, 0.1, fr)
        shapeFrames.donut = fr
        shapeFrames._don = {getMR, getmr, getMS, getms, getThick}
    end

    do
        local fr = Instance.new("Frame")
        fr.Size = UDim2.new(1, 0, 0, 0)
        fr.BackgroundTransparency = 1
        fr.AutomaticSize = Enum.AutomaticSize.Y
        fr.Parent = rainFr
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 3)
        lay.Parent = fr
        local getSz = makeNumInput("Size:", 5, 0.01, 999999, 1, fr)
        local getLy = makeNumInput("Layers:", 1, 1, 999999, 1, fr)
        local getBSz = makeNumInput("Block Size:", 4, 0.01, 999999, 1, fr)
        shapeFrames.cube = fr
        shapeFrames._cub = {getSz, getLy, getBSz}
    end

    do
        local fr = Instance.new("Frame")
        fr.Size = UDim2.new(1, 0, 0, 0)
        fr.BackgroundTransparency = 1
        fr.AutomaticSize = Enum.AutomaticSize.Y
        fr.Parent = rainFr
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 3)
        lay.Parent = fr
        local getBase = makeNumInput("Base:", 8, 0.01, 999999, 1, fr)
        local getLy = makeNumInput("Layers:", 6, 1, 999999, 1, fr)
        local getBSz = makeNumInput("Block Size:", 4, 0.01, 999999, 1, fr)
        shapeFrames.pyramid = fr
        shapeFrames._pyr = {getBase, getLy, getBSz}
    end

    do
        local fr = Instance.new("Frame")
        fr.Size = UDim2.new(1, 0, 0, 0)
        fr.BackgroundTransparency = 1
        fr.AutomaticSize = Enum.AutomaticSize.Y
        fr.Parent = rainFr
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 3)
        lay.Parent = fr
        local getR = makeNumInput("Radius:", 6, 0.01, 999999, 1, fr)
        local getH = makeNumInput("Height:", 10, 0.01, 999999, 1, fr)
        local getSeg = makeNumInput("Segments:", 12, 3, 9999, 1, fr)
        local getThick = makeNumInput("Thickness:", 0.2, 0.01, 999999, 0.1, fr)
        shapeFrames.cylinder = fr
        shapeFrames._cyl = {getR, getH, getSeg, getThick}
    end

    do
        local fr = Instance.new("Frame")
        fr.Size = UDim2.new(1, 0, 0, 0)
        fr.BackgroundTransparency = 1
        fr.AutomaticSize = Enum.AutomaticSize.Y
        fr.Parent = rainFr
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 3)
        lay.Parent = fr
        local getSeg = makeNumInput("Segments:", 36, 3, 9999, 1, fr)
        local getThick = makeNumInput("Thickness:", 0.2, 0.01, 999999, 0.1, fr)
        local getSubDens = makeNumInput("Sub dens:", 1.2, 0.1, 10, 0.1, fr)
        local getTipReduc = makeNumInput("Tip reduc%:", 50, 0, 100, 1, fr)
        local getWOverlap = makeNumInput("W overlap:", 1.08, 1.0, 2.0, 0.01, fr)

        makeLabel("Cone Sections (d x h)", fr)

        local secContainer = Instance.new("Frame")
        secContainer.Size = UDim2.new(1, 0, 0, 0)
        secContainer.BackgroundTransparency = 1
        secContainer.AutomaticSize = Enum.AutomaticSize.Y
        secContainer.Parent = fr
        local secLay = Instance.new("UIListLayout")
        secLay.Padding = UDim.new(0, 2)
        secLay.SortOrder = Enum.SortOrder.LayoutOrder
        secLay.Parent = secContainer

        local coneSections = {}
        local function rebuildSections(count)
            for _, s in ipairs(coneSections) do
                if s.row and s.row.Parent then s.row:Destroy() end
            end
            for k in pairs(coneSections) do coneSections[k] = nil end
            local defaultsD = {20, 16, 10, 5, 0}
            local defaultsH = {4, 4, 4, 4, 4}
            for i = 1, count do
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 22)
                row.BackgroundColor3 = Colors.PanelSoft
                row.BackgroundTransparency = 0.3
                row.BorderSizePixel = 0
                row.LayoutOrder = i
                row.Parent = secContainer
                local rC = Instance.new("UICorner"); rC.CornerRadius = UDim.new(0, 3); rC.Parent = row

                local numLbl = Instance.new("TextLabel")
                numLbl.Size = UDim2.new(0, 18, 0, 14)
                numLbl.Position = UDim2.new(0, 4, 0.5, -7)
                numLbl.BackgroundColor3 = Colors.PanelElevated
                numLbl.BorderSizePixel = 0
                numLbl.Text = tostring(i)
                numLbl.TextColor3 = Colors.Muted
                numLbl.TextSize = 9
                numLbl.Font = Enum.Font.GothamBold
                numLbl.Parent = row
                local nC = Instance.new("UICorner"); nC.CornerRadius = UDim.new(0, 3); nC.Parent = numLbl

                local dLbl = Instance.new("TextLabel")
                dLbl.Size = UDim2.new(0, 44, 1, 0)
                dLbl.Position = UDim2.new(0, 22, 0, 0)
                dLbl.BackgroundTransparency = 1
                dLbl.Text = "Çap"
                dLbl.TextColor3 = Colors.Muted
                dLbl.TextSize = 9
                dLbl.Font = Enum.Font.GothamBold
                dLbl.Parent = row

                local dIn = Instance.new("TextBox")
                dIn.Size = UDim2.new(0, 44, 0, 16)
                dIn.Position = UDim2.new(0, 66, 0.5, -8)
                dIn.BackgroundColor3 = Colors.PanelElevated
                dIn.BorderSizePixel = 0
                dIn.Text = tostring(defaultsD[i] or math.max(0, 24 - (i-1)*6))
                dIn.TextColor3 = Colors.Text
                dIn.TextSize = 10
                dIn.Font = Enum.Font.GothamBold
                dIn.ClearTextOnFocus = false
                dIn.Parent = row
                local dC = Instance.new("UICorner"); dC.CornerRadius = UDim.new(0, 3); dC.Parent = dIn

                local hLbl = Instance.new("TextLabel")
                hLbl.Size = UDim2.new(0, 38, 1, 0)
                hLbl.Position = UDim2.new(0, 112, 0, 0)
                hLbl.BackgroundTransparency = 1
                hLbl.Text = "Yükseklik"
                hLbl.TextColor3 = Colors.Muted
                hLbl.TextSize = 9
                hLbl.Font = Enum.Font.GothamBold
                hLbl.Parent = row

                local hIn = Instance.new("TextBox")
                hIn.Size = UDim2.new(0, 44, 0, 16)
                hIn.Position = UDim2.new(0, 150, 0.5, -8)
                hIn.BackgroundColor3 = Colors.PanelElevated
                hIn.BorderSizePixel = 0
                hIn.Text = tostring(defaultsH[i] or 6)
                hIn.TextColor3 = Colors.Text
                hIn.TextSize = 10
                hIn.Font = Enum.Font.GothamBold
                hIn.ClearTextOnFocus = false
                hIn.Parent = row
                local hC = Instance.new("UICorner"); hC.CornerRadius = UDim.new(0, 3); hC.Parent = hIn

                local dVal = defaultsD[i] or math.max(0, 24 - (i-1)*6)
                local hVal = defaultsH[i] or 6
                dIn.FocusLost:Connect(function()
                    local n = tonumber(dIn.Text)
                    if n then dVal = math.max(0, n) end
                    dIn.Text = tostring(dVal)
                end)
                hIn.FocusLost:Connect(function()
                    local n = tonumber(hIn.Text)
                    if n then hVal = math.max(0.5, n) end
                    hIn.Text = tostring(hVal)
                end)

                coneSections[#coneSections+1] = {
                    row = row,
                    getD = function() return dVal end,
                    getH = function() return hVal end,
                }
            end
        end

        local getSecCount = makeNumInput("Sections:", 4, 1, 20, 1, fr, function(v)
            rebuildSections(math.floor(v))
        end)
        rebuildSections(4)

        shapeFrames.cone = fr
        shapeFrames._cone = {getSecCount, getSeg, getThick, coneSections, getSubDens, getTipReduc, getWOverlap}
    end

    do
        local fr = Instance.new("Frame")
        fr.Size = UDim2.new(1, 0, 0, 0)
        fr.BackgroundTransparency = 1
        fr.AutomaticSize = Enum.AutomaticSize.Y
        fr.Parent = rainFr
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 3)
        lay.Parent = fr
        local getLy = makeNumInput("Layers:", 5, 1, 999999, 1, fr)
        local getW = makeNumInput("Width:", 20, 0.01, 999999, 5, fr)
        local getD = makeNumInput("Depth:", 20, 0.01, 999999, 5, fr)
        local getBH = makeNumInput("Floor H:", 4, 0.01, 999999, 1, fr)
        local getGap = makeNumInput("Gap:", 8, 0, 999999, 1, fr)
        shapeFrames.floors = fr
        shapeFrames._flr = {getLy, getW, getD, getBH, getGap}
    end

    do
        local fr = Instance.new("Frame")
        fr.Size = UDim2.new(1, 0, 0, 0)
        fr.BackgroundTransparency = 1
        fr.AutomaticSize = Enum.AutomaticSize.Y
        fr.Parent = rainFr
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 3)
        lay.Parent = fr
        local getGR = makeNumInput("Radius:", 10, 0.05, 5000, 1, fr)
        local getGCube = makeNumInput("Cube Size:", 1, 0.1, 999999, 0.5, fr)
        local getGToothLen = makeNumInput("Tooth Len Mul:", 2, 0.1, 999999, 0.1, fr)
        local getGToothH = makeNumInput("Tooth H Mul:", 1.5, 0.1, 999999, 0.1, fr)
        shapeFrames.gear = fr
        shapeFrames._gear = {getGR, getGCube, getGToothLen, getGToothH}
    end

    for _, sn in ipairs(shapeFrameNames) do
        local f = shapeFrames[sn]
        if f then f.Visible = (sn == shapeType) end
    end

    local getHOff = makeNumInput("Height Offset:", 15, 0, 100, 1, rainFr)

    makeLabel("FILE NAME", rainFr)

    do
        local fr = Instance.new("Frame")
        fr.Size = UDim2.new(1, 0, 0, 0)
        fr.BackgroundTransparency = 1
        fr.AutomaticSize = Enum.AutomaticSize.Y
        fr.Parent = rainFr
        local lay = Instance.new("UIListLayout")
        lay.Parent = fr
        local getSolidW = makeNumInput("Width:", 8, 0.01, 999999, 1, fr)
        local getSolidH = makeNumInput("Height:", 3, 0.01, 999999, 1, fr)
        local getSolidD = makeNumInput("Depth:", 8, 0.01, 999999, 1, fr)
        local getSolidBSz = makeNumInput("Block Size:", 4, 0.01, 999999, 0.5, fr)
        local getSolidOverlap = makeNumInput("Overlap%:", 5, 0, 50, 1, fr)
        shapeFrames.solid = fr
        fr.Visible = false
        shapeFrames._sol = {getSolidW, getSolidH, getSolidD, getSolidBSz, getSolidOverlap}
    end

    shapeFileInput = makeInput("ShapeFileInput", shapeType, rainFr)
    shapeFileInput.Text = shapeType
    _SG.shapeBlockName = shapeBlockName; _SG.shapeFrames = shapeFrames
    _SG.shapeType = shapeType; _SG.shapeFileInput = shapeFileInput
    _SG.getHOff = getHOff
    end

    function createShapeGUI_Part1B(_SG)
    local shapeBlockName = _SG.shapeBlockName; local shapeFrames = _SG.shapeFrames
    local shapeType = _SG.shapeType; local shapeFileInput = _SG.shapeFileInput
    local getHOff = _SG.getHOff
    local function genSphere()
        local entries = {}
        local R = shapeFrames._sph[1]()
        local seg = math.floor(shapeFrames._sph[2]())
        local thick = shapeFrames._sph[3]()
        local latStep = math.pi / seg

        for i = 1, seg - 1 do
            local lat = i * latStep
            local sinLat = math.sin(lat)
            local cosLat = math.cos(lat)
            local Rring = R * sinLat


            local ringN = math.max(3, math.floor(seg * 2 * sinLat))
            local lonStep = 2 * math.pi / ringN
            local bandH = 2 * R * math.sin(latStep / 2) * 1.05
            local bandW = 2 * Rring * math.sin(lonStep / 2) * 1.05

            for j = 0, ringN - 1 do
                local lon = j * lonStep
                local pos = Vector3.new(Rring * math.cos(lon), R * cosLat, Rring * math.sin(lon))


                local cf = CFrame.lookAt(pos, Vector3.zero) * CFrame.Angles(0, math.pi, 0)

                table.insert(entries, {
                    CFrame = cfStr(cf),
                    Size = v3Str(Vector3.new(bandW, bandH, thick)),
                    Anchored = true,
                    CanCollide = false,
                    Transparency = 0,
                    ShowShadow = true,
                })
            end
        end


        local poleSize = v3Str(Vector3.new(R * latStep * 1.1, R * latStep * 1.1, thick))
        table.insert(entries, {
            CFrame = cfStr(CFrame.new(0, R, 0) * CFrame.Angles(math.pi/2, 0, 0)),
            Size = poleSize, Anchored = true, CanCollide = false, Transparency = 0, ShowShadow = true
        })
        table.insert(entries, {
            CFrame = cfStr(CFrame.new(0, -R, 0) * CFrame.Angles(-math.pi/2, 0, 0)),
            Size = poleSize, Anchored = true, CanCollide = false, Transparency = 0, ShowShadow = true
        })

        return entries
    end

    local function genDonut()
        local entries = {}
        local Rm = shapeFrames._don[1]()
        local rm = shapeFrames._don[2]()
        local Nm = math.floor(shapeFrames._don[3]())
        local nm = math.floor(shapeFrames._don[4]())
        local thick = shapeFrames._don[5]()
        local majorArc = 2 * Rm * math.sin(math.pi / Nm) * 1.08
        local minorArc = 2 * rm * math.sin(math.pi / nm) * 1.08
        for i = 1, Nm do
            local u = (i * 2 * math.pi) / Nm
            local cosU, sinU = math.cos(u), math.sin(u)
            local dirM = Vector3.new(cosU, 0, sinU)
            local tanM = Vector3.new(-sinU, 0, cosU)
            local center = dirM * Rm
            for j = 1, nm do
                local v = (j * 2 * math.pi) / nm
                local norm = dirM * math.cos(v) + Vector3.new(0, math.sin(v), 0)
                local pos = center + norm * rm
                local rightV = tanM:Cross(norm).Unit
                local cf = CFrame.fromMatrix(pos, rightV, tanM, norm)
                table.insert(entries, {
                    CFrame = cfStr(cf),
                    Size = v3Str(Vector3.new(minorArc, majorArc, thick)),
                    Anchored = true,
                    CanCollide = false,
                    Transparency = 0,
                    ShowShadow = true,
                })
            end
        end
        return entries
    end

    local function genCube()
        local entries = {}
        local sz = math.floor(shapeFrames._cub[1]())
        local layers = math.floor(shapeFrames._cub[2]())
        local bsz = shapeFrames._cub[3]()
        local half = (sz + 1) / 2
        for x = 1, sz do for y = 1, layers do for z = 1, sz do
            if x==1 or x==sz or y==1 or y==layers or z==1 or z==sz then
                local pos = Vector3.new((x - half) * bsz, (y - 1) * bsz, (z - half) * bsz)
                local cf = CFrame.new(pos)
                table.insert(entries, {
                    CFrame = cfStr(cf),
                    Size = v3Str(Vector3.new(bsz, bsz, bsz)),
                    Anchored = true,
                    CanCollide = true,
                    Transparency = 0,
                    ShowShadow = true,
                })
            end
        end end end
        return entries
    end

    local function genPyramid()
        local entries = {}
        local base = math.floor(shapeFrames._pyr[1]())
        local layers = math.floor(shapeFrames._pyr[2]())
        local bsz = shapeFrames._pyr[3]()
        for layer = 1, layers do
            local s = math.max(1, math.ceil(base * (1 - (layer-1)/layers)))
            local half = (s + 1) / 2
            for x = 1, s do for z = 1, s do
                if x==1 or x==s or z==1 or z==s or layer==layers then
                    local pos = Vector3.new((x - half) * bsz, (layer-1)*bsz, (z - half) * bsz)
                    table.insert(entries, {
                        CFrame = cfStr(CFrame.new(pos)),
                        Size = v3Str(Vector3.new(bsz, bsz, bsz)),
                        Anchored = true,
                        CanCollide = true,
                        Transparency = 0,
                        ShowShadow = true,
                    })
                end
            end end
        end
        return entries
    end

    local function genCylinder()
        local entries = {}
        local R = shapeFrames._cyl[1]()
        local H = shapeFrames._cyl[2]()
        local seg = math.floor(shapeFrames._cyl[3]())
        local thick = shapeFrames._cyl[4]()
        local stp = 2 * math.pi / seg
        local pw = 2 * R * math.sin(stp / 2) * 1.08
        local ph = H
        for j = 1, seg do
            local angle = (j * 2 * math.pi) / seg
            local x = R * math.cos(angle)
            local z = R * math.sin(angle)
            local pos = Vector3.new(x, 0, z)
            local norm = Vector3.new(math.cos(angle), 0, math.sin(angle))
            local up = Vector3.new(0, 1, 0)
            local right = up:Cross(norm).Unit
            local cf = CFrame.fromMatrix(pos, right, up, norm)
            table.insert(entries, {
                CFrame = cfStr(cf),
                Size = v3Str(Vector3.new(pw, ph, thick)),
                Anchored = true,
                CanCollide = false,
                Transparency = 0,
                ShowShadow = true,
            })
        end
        return entries
    end

    local function genCone()
        local entries = {}
        local sections = shapeFrames._cone[4]
        local globalSeg = math.floor(shapeFrames._cone[2]())
        local thick = shapeFrames._cone[3]()
        local subDens = shapeFrames._cone[5]()
        local tipReducPct = shapeFrames._cone[6]()
        local wOverlap = shapeFrames._cone[7]()
        local ringSettings = {}

        for s = 1, #sections do
            local rBot = sections[s].getD() / 2
            local rTop = (s < #sections) and (sections[s+1].getD() / 2) or 0
            local secH = sections[s].getH()
            ringSettings[#ringSettings+1] = {
                RadiusBottom = rBot,
                RadiusTop = rTop,
                Height = secH,
                Thickness = thick,
            }
        end

        local totalH = 0
        for _, ring in ipairs(ringSettings) do
            totalH = totalH + ring.Height
        end

        local currentYOffset = -totalH / 2

        for ringIndex, config in ipairs(ringSettings) do
            local rBottom = config.RadiusBottom
            local rTop = config.RadiusTop
            local sectionHeight = config.Height
            local thickness = config.Thickness

            if sectionHeight <= 0 then continue end
            local maxRadius = math.max(rBottom, rTop)
            if maxRadius < 0.01 then currentYOffset = currentYOffset + sectionHeight; continue end

            local numSubSteps = math.max(6, math.ceil(sectionHeight * subDens))
            local subH = sectionHeight / numSubSteps

            for step = 1, numSubSteps do
                local fracBot = (step - 1) / numSubSteps
                local fracTop = step / numSubSteps
                local subRBot = rBottom + (rTop - rBottom) * fracBot
                local subRTop = rBottom + (rTop - rBottom) * fracTop
                local subDeltaR = subRBot - subRTop
                local subSlantAngle = math.atan2(subDeltaR, subH)


                local subSlantLength = math.sqrt(subH^2 + subDeltaR^2) * 1.05
                local subAvgR = (subRBot + subRTop) / 2



                local ratio = subAvgR / maxRadius
                local exponent = tipReducPct / 100
                local currentSeg = math.max(3, math.floor(globalSeg * (ratio ^ exponent)))
                if subAvgR < 0.05 then continue end

                local partWidth = 2 * subAvgR * math.sin(math.pi / currentSeg) * wOverlap
                local subCenterY = currentYOffset + (step - 0.5) * subH

                for i = 1, currentSeg do
                    local angle = (i * 2 * math.pi) / currentSeg
                    local cosAngle = math.cos(angle)
                    local sinAngle = math.sin(angle)
                    local normal = Vector3.new(cosAngle, 0, sinAngle)
                    local upVector = Vector3.new(0, 1, 0)
                    local rightVector = upVector:Cross(normal).Unit
                    local partPos = Vector3.new(0, subCenterY, 0) + (normal * subAvgR)
                    local baseCFrame = CFrame.fromMatrix(partPos, rightVector, upVector, normal)
                    local cf = baseCFrame * CFrame.Angles(-subSlantAngle, 0, 0)

                    table.insert(entries, {
                        CFrame = cfStr(cf),
                        Size = v3Str(Vector3.new(partWidth, subSlantLength, thickness)),
                        Anchored = true,
                        CanCollide = false,
                        Transparency = 0,
                        ShowShadow = true,
                    })
                end
            end

            currentYOffset = currentYOffset + sectionHeight
        end
        return entries
    end

    local function genFloors()
        local entries = {}
        local nLy = math.floor(shapeFrames._flr[1]())
        local fW = shapeFrames._flr[2]()
        local fD = shapeFrames._flr[3]()
        local fH = shapeFrames._flr[4]()
        local fGap = shapeFrames._flr[5]()
        for layer = 1, nLy do
            local yy = (layer - 1) * (fH + fGap)
            local pos = Vector3.new(0, yy, 0)
            table.insert(entries, {
                CFrame = cfStr(CFrame.new(pos)),
                Size = v3Str(Vector3.new(fW, fH, fD)),
                Anchored = true,
                CanCollide = true,
                Transparency = 0,
                ShowShadow = true,
            })
        end
        return entries
    end

    local function genGear()
        local entries = {}
        local Radius = shapeFrames._gear[1]()
        local CubeSize = shapeFrames._gear[2]()
        local ToothLengthMultiplier = shapeFrames._gear[3]()
        local ToothHeightMultiplier = shapeFrames._gear[4]()


        table.insert(entries, {
            CFrame = cfStr(CFrame.new(0, 0, 0)),
            Size = v3Str(Vector3.new(CubeSize, CubeSize, CubeSize)),
            Anchored = true,
            CanCollide = false,
            Transparency = 0,
            ShowShadow = true,
        })

        local Circumference = 2 * math.pi * Radius
        local calculatedN = math.floor(Circumference / CubeSize)
        local N = calculatedN - (calculatedN % 2)
        if N < 4 then N = 4 end

        local PerfectRadius = CubeSize / (2 * math.sin(math.pi / N))
        for i = 1, N do
            local angle = (i * 2 * math.pi) / N
            local cosAngle = math.cos(angle)
            local sinAngle = math.sin(angle)
            local normal = Vector3.new(cosAngle, 0, sinAngle)
            local upVector = Vector3.new(0, 1, 0)
            local rightVector = normal:Cross(upVector).Unit
            local partPos = normal * PerfectRadius
            local entrySize
            if i % 2 == 0 then

                local toothLength = CubeSize * ToothLengthMultiplier
                local toothHeight = CubeSize * ToothHeightMultiplier
                local shift = (toothLength - CubeSize) / 2
                partPos = partPos + normal * shift
                entrySize = Vector3.new(CubeSize, toothHeight, toothLength)
            else

                entrySize = Vector3.new(CubeSize, CubeSize, CubeSize)
            end
            local cf = CFrame.fromMatrix(partPos, rightVector, upVector, normal)
            table.insert(entries, {
                CFrame = cfStr(cf),
                Size = v3Str(entrySize),
                Anchored = true,
                CanCollide = false,
                Transparency = 0,
                ShowShadow = true,
            })
        end
        return entries
    end

    local function genSolid()
        local entries = {}


        local W = shapeFrames._sol[1]()
        local H = shapeFrames._sol[2]()
        local D = shapeFrames._sol[3]()
        local bsz = shapeFrames._sol[4]()
        local overlapPct = shapeFrames._sol[5]() / 100
        local overlap = bsz * overlapPct
        local effBsz = bsz - overlap
        local wCount = math.ceil(W / effBsz)
        local hCount = math.ceil(H / effBsz)
        local dCount = math.ceil(D / effBsz)
        local halfW = (wCount - 1) * effBsz / 2
        local halfD = (dCount - 1) * effBsz / 2
        for ix = 1, wCount do
            for iy = 1, hCount do
                for iz = 1, dCount do

                    if ix == 1 or ix == wCount or iy == 1 or iy == hCount or iz == 1 or iz == dCount then
                        local px = (ix - 1) * effBsz - halfW
                        local py = (iy - 1) * effBsz
                        local pz = (iz - 1) * effBsz - halfD
                        local cf = CFrame.new(px, py, pz)
                        table.insert(entries, {
                            CFrame = cfStr(cf),
                            Size = v3Str(Vector3.new(bsz, bsz, bsz)),
                            Anchored = true,
                            CanCollide = true,
                            Transparency = 0,
                            ShowShadow = true,
                        })
                    end
                end
            end
        end
        return entries
    end

    local function genEntries()
        local st = _SG.shapeType or shapeType
        local entries
        if st == "sphere" then entries = genSphere()
        elseif st == "donut" then entries = genDonut()
        elseif st == "cube" then entries = genCube()
        elseif st == "pyramid" then entries = genPyramid()
        elseif st == "cylinder" then entries = genCylinder()
        elseif st == "cone" then entries = genCone()
        elseif st == "floors" then entries = genFloors()
        elseif st == "gear" then entries = genGear()
        elseif st == "solid" then entries = genSolid()
        end
        entries = entries or {}
        return entries
    end
    _SG.shapeBlockName = shapeBlockName; _SG.shapeFrames = shapeFrames
    _SG.shapeType = shapeType; _SG.shapeFileInput = shapeFileInput
    _SG.getHOff = getHOff; _SG.genEntries = genEntries
    end

    function createShapeGUI_Part1(_SG)
        createShapeGUI_Part1A(_SG)
        createShapeGUI_Part1B(_SG)
    end

    function createShapeGUI_Part2(_SG)
    local shapeFrames = _SG.shapeFrames
    local shapeType = _SG.shapeType; local shapeFileInput = _SG.shapeFileInput
    local getHOff = _SG.getHOff; local genEntries = _SG.genEntries
    task.wait()
    local shPrevFolder = Instance.new("Folder")
    shPrevFolder.Name = "ShapePreview"
    shPrevFolder.Parent = workspace
    local function clearShPrev()
        for _, p in pairs(shPrevFolder:GetChildren()) do p:Destroy() end
    end
    local shPrevActive = false

    local shPreviewBtn = makeBtn("ShPreviewBtn", "Preview", rainFr, function()
        if shPrevActive then
            clearShPrev()
            shPrevActive = false
            local _spBtn = shPreviewBtn or rainFr:FindFirstChild("ShPreviewBtn"); if _spBtn then _spBtn.Text = "Ön izleme" end
            return
        end
        local curBlockName = _SG.shapeBlockName or shapeBlockName or "WoodBlock"
        local entries = genEntries()
        if #entries == 0 then setStatus("  Empty shape") return end
        local hrp = Character and Character:FindFirstChild("HumanoidRootPart")
        local origin = hrp and (hrp.CFrame + Vector3.new(0, getHOff(), 0)) or CFrame.new(0, getHOff(), 0)
        local targetT = Settings.previewTransparency or 0.5
        local tmpl = BuildingParts:FindFirstChild(curBlockName)
        local allFadeParts = {}
        for _, ent in ipairs(entries) do
            local cf = strCF(ent.CFrame)
            local sz = ent.Size and strV3(ent.Size) or Vector3.new(4, 4, 4)
            local worldCF = origin * cf
            if tmpl and tmpl:FindFirstChild("PPart") then
                local pb = tmpl:Clone()
                if pb:FindFirstChild("PPart") then
                    local partOffsets = {}
                    for _, d in pairs(pb:GetDescendants()) do
                        if (d:IsA("BasePart") or d:IsA("UnionOperation")) and d ~= pb.PPart then
                            partOffsets[d] = pb.PPart.CFrame:ToObjectSpace(d.CFrame)
                        end
                    end
                    pb.PPart.CFrame = worldCF
                    for d, offsetCF in pairs(partOffsets) do
                        pcall(function() d.CFrame = worldCF * offsetCF end)
                    end
                    pcall(function() pb.PPart.Size = sz end)
                    pb.PPart.Transparency = 1
                    pb.PPart.CanCollide = false
                    pb.PPart.Anchored = true
                    allFadeParts[#allFadeParts+1] = pb.PPart
                    for _, d in pairs(pb:GetDescendants()) do
                        if d:IsA("BasePart") or d:IsA("UnionOperation") then
                            d.Transparency = 1
                            d.CanCollide = false
                            d.Anchored = true
                            allFadeParts[#allFadeParts+1] = d
                        end
                    end
                    pb.Name = curBlockName
                    pb.Parent = shPrevFolder
                end
            else

                local c = Instance.new("Part")
                c.Size = sz
                c.CFrame = worldCF
                c.Transparency = targetT
                c.Color = Color3.fromRGB(100, 200, 255)
                c.Anchored = true
                c.CanCollide = false
                c.Material = Enum.Material.ForceField
                c.Parent = shPrevFolder
            end
        end
        if #allFadeParts > 0 then
            task.spawn(function()
                local startT = tick()
                local dur = 0.45
                while true do
                    local el = tick() - startT
                    local a = math.clamp(el / dur, 0, 1)
                    local tVal = 1 + (targetT - 1) * a
                    for _, p in ipairs(allFadeParts) do
                        if p and p.Parent then p.Transparency = tVal end
                    end
                    if a >= 1 then break end
                    task.wait(0.03)
                end
            end)
        end
        shPrevActive = true
        local _spBtn = shPreviewBtn or rainFr:FindFirstChild("ShPreviewBtn"); if _spBtn then _spBtn.Text = "Ön izlemeyi temizle" end
        setStatus("  Preview: " .. #entries .. " blocks")
    end)

    makeBtn("ShSaveBtn", "BUILD SHAPE", rainFr, function()
        clearShPrev()
        local curBlockName = _SG.shapeBlockName or shapeBlockName or "WoodBlock"
        local entries = genEntries()
        if #entries == 0 then setStatus("  Empty (0 blocks!)"); return end
        local fileName = (shapeFileInput and shapeFileInput.Text ~= "" and shapeFileInput.Text:match("^%s*(.-)%s*$")) or "my_shape"
        if fileName == "" then fileName = "my_shape" end
        local myZone = getPlayerZone(LocalPlayer)
        local cx, cy, cz = 0, 0, 0
        if myZone and Character then
            local hrp = Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local rp = myZone.CFrame:ToObjectSpace(hrp.CFrame).Position
                cx, cy, cz = rp.X, rp.Y, rp.Z
            end
        end
        local hOff = getHOff()
        local blockList = {}
        -- SPRB 45: sekil arsadan tasiyorsa once kaydir, sigmiyorsa kucult
        local fitS, fitDX, fitDZ = 1, 0, 0
        if myZone and SPRB_ZONE_MODE ~= "off" then
            pcall(function()
                local hx, hz = SPRB_ZoneHalf(myZone)
                local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
                for _, ent in ipairs(entries) do
                    local bcf = strCF(ent.CFrame)
                    local sz = ent.Size and strV3(ent.Size) or Vector3.new(4, 4, 4)
                    local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = bcf:GetComponents()
                    local exx = math.abs(r00) * sz.X / 2 + math.abs(r01) * sz.Y / 2 + math.abs(r02) * sz.Z / 2
                    local ezz = math.abs(r20) * sz.X / 2 + math.abs(r21) * sz.Y / 2 + math.abs(r22) * sz.Z / 2
                    local px, pz = bcf.Position.X + cx, bcf.Position.Z + cz
                    minX = math.min(minX, px - exx) maxX = math.max(maxX, px + exx)
                    minZ = math.min(minZ, pz - ezz) maxZ = math.max(maxZ, pz + ezz)
                end
                local w, d = maxX - minX, maxZ - minZ
                local s = math.min(1, (hx * 2 - 0.5) / math.max(w, 0.01), (hz * 2 - 0.5) / math.max(d, 0.01))
                if s < 1 then fitS = s end
                local ccx, ccz = (minX + maxX) / 2, (minZ + maxZ) / 2
                local hw, hd = w * fitS / 2, d * fitS / 2
                -- olceklenmis seklin merkezi arsaya sigacak sekilde kaydirilir
                local nx = math.clamp(ccx, -hx + hw + 0.25, hx - hw - 0.25)
                local nz = math.clamp(ccz, -hz + hd + 0.25, hz - hd - 0.25)
                fitDX, fitDZ = nx - ccx, nz - ccz
                SPRB_ShapeFit = {s = fitS, cx = ccx, cz = ccz}
                if fitS < 1 or math.abs(fitDX) > 0.01 or math.abs(fitDZ) > 0.01 then
                    setStatus(string.format("  Sekil arsaya sigdirildi: olcek %.2f, kayma %.1f / %.1f", fitS, fitDX, fitDZ))
                    SPRB_ShapeFitMsg = string.format("SHAPE arsaya sigdirildi: olcek %.2f, kayma X %.1f Z %.1f stud (sekil %.0f x %.0f, arsa %.0f x %.0f)", fitS, fitDX, fitDZ, w, d, hx * 2, hz * 2)
                else
                    SPRB_ShapeFitMsg = nil
                end
            end)
        end
        for _, ent in ipairs(entries) do
            local baseCF = strCF(ent.CFrame)
            if fitS < 1 or fitDX ~= 0 or fitDZ ~= 0 then
                local f = SPRB_ShapeFit
                local bp = baseCF.Position
                local px = (bp.X + cx - f.cx) * fitS + f.cx + fitDX - cx
                local pz = (bp.Z + cz - f.cz) * fitS + f.cz + fitDZ - cz
                baseCF = CFrame.new(px, bp.Y * fitS, pz) * (baseCF - baseCF.Position)
                if ent.Size and fitS < 1 then
                    local s0 = strV3(ent.Size)
                    ent = setmetatable({Size = string.format("%.4f,%.4f,%.4f", s0.X * fitS, s0.Y * fitS, s0.Z * fitS)}, {__index = ent})
                end
            end
            local newPos = baseCF.Position + Vector3.new(cx, cy + hOff, cz)
            local newCF = CFrame.new(newPos) * (baseCF - baseCF.Position)
            local e2 = {CFrame = cfStr(newCF), Anchored = true}
            if ent.Size then e2.Size = ent.Size end
            if ent.CanCollide ~= nil then e2.CanCollide = ent.CanCollide end
            if ent.Transparency ~= nil then e2.Transparency = ent.Transparency end
            if ent.ShowShadow ~= nil then e2.ShowShadow = ent.ShowShadow end
            table.insert(blockList, e2)
        end
        local buildData = {[curBlockName] = blockList}
        if SPRB_ShapeFitMsg then SPRB_PendingLog = SPRB_ShapeFitMsg SPRB_ShapeFitMsg = nil end
        -- SPRB: sekil dosyaya kaydedilmiyor, dogrudan kuruluyor
        setStatus("  Building shape (" .. #entries .. " blocks)...")
        if SPRB_BUILD_ENGINE == "lexus" then
            INF_BLOCKS_ENABLED = Settings.infBlockEnabled and true or false
            LoadBlocksToWorkspace(buildData, nil, INF_BLOCKS_ENABLED)
        elseif SPRB_RunBuild then
            task.spawn(function()
                local prevBuild = currentBuild
                SPRB_OnForceEnd = function() currentBuild = prevBuild end
                SPRB_RunBuild(nil, nil, buildData)
                SPRB_OnForceEnd = nil
                currentBuild = prevBuild   -- BUILD sekmesinin yapisi geri gelsin
                if updateObjectsList then pcall(updateObjectsList) end
            end)
        else
            setStatus("  Build function not ready")
        end
    end)
    end

    function createShapeContent()
        createShapeGUI_Part1(_SG)
        createShapeGUI_Part2(_SG)
    end
    createShapeContent()

    function createSettingsContent()
    local stSubBar = Instance.new("Frame")
    stSubBar.Size = UDim2.new(1, -6, 0, 24)
    stSubBar.BackgroundColor3 = Colors.PanelSoft
    stSubBar.BackgroundTransparency = 0
    stSubBar.BorderSizePixel = 0
    stSubBar.Parent = T4frame
    local stSubLayout = Instance.new("UIListLayout")
    stSubLayout.FillDirection = Enum.FillDirection.Horizontal
    stSubLayout.Padding = UDim.new(0, 2)
    stSubLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    stSubLayout.Parent = stSubBar
    local stSubPad = Instance.new("UIPadding")
    stSubPad.PaddingTop = UDim.new(0, 2)
    stSubPad.PaddingBottom = UDim.new(0, 2)
    stSubPad.PaddingLeft = UDim.new(0, 2)
    stSubPad.PaddingRight = UDim.new(0, 2)
    stSubPad.Parent = stSubBar

    local stContent = Instance.new("Frame")
    stContent.Size = UDim2.new(1, -4, 1, -30)
    stContent.Position = UDim2.new(0, 0, 0, 26)
    stContent.BackgroundTransparency = 1
    stContent.Parent = T4frame

    local function makeStSub(name, label)
        label = SPRB_T(label)
        local btn = Instance.new("TextButton")
        btn.Name = name .. "StSubBtn"
        btn.Size = UDim2.new(0.333, -2, 1, 0)
        btn.BackgroundColor3 = Colors.PanelElevated
        btn.BackgroundTransparency = 0
        btn.BorderSizePixel = 0
        btn.Text = label
        btn.TextColor3 = Colors.Muted
        btn.TextSize = 10
        btn.Font = Enum.Font.GothamSemibold
        btn.Parent = stSubBar
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 3); bc.Parent = btn
        local fr = Instance.new("ScrollingFrame")
        fr.Name = name .. "StSubFrame"
        fr.Size = UDim2.new(1, 0, 1, 0)
        fr.BackgroundTransparency = 1
        fr.ScrollBarThickness = 0
        fr.ScrollBarImageColor3 = Colors.Muted
        fr.CanvasSize = UDim2.new(0,0,0,0)
        pcall(function() fr.ElasticBehavior = Enum.ElasticBehavior.Never end)
        fr.Visible = false
        fr.Parent = stContent
        local fl = Instance.new("UIListLayout")
        fl.Padding = UDim.new(0, 5)
        fl.SortOrder = Enum.SortOrder.LayoutOrder
        fl.Parent = fr
        local _stResizeGuard = false
        fl:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if _stResizeGuard then return end
            _stResizeGuard = true
            setScrollCanvas(fr, fl.AbsoluteContentSize.Y, 10)
            task.defer(function() _stResizeGuard = false end)
        end)
        btn.MouseButton1Click:Connect(function()
            for _, f in pairs(stContent:GetChildren()) do if f:IsA("ScrollingFrame") then f.Visible = false end end
            for _, b in pairs(stSubBar:GetChildren()) do
                if b:IsA("TextButton") then
                    b.BackgroundColor3 = Colors.PanelElevated
                    b.TextColor3 = Colors.Muted
                    local og = b:FindFirstChild("SPRB_SubGrad")
                    if og then og:Destroy() end
                end
            end
            fr.Visible = true
            btn.BackgroundColor3 = Colors.ActiveBG
            btn.TextColor3 = Colors.ActiveText
            local sg = Instance.new("UIGradient")
            sg.Name = "SPRB_SubGrad"
            sg.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.0, Settings.primaryColor),
                ColorSequenceKeypoint.new(1.0, Settings.secondaryColor)
            })
            sg.Rotation = 90
            sg.Parent = btn
        end)
        return btn, fr
    end

    local guiSubBtn, guiSubFr = makeStSub("GUI", "GUI")
    local buildSubBtn, buildSubFr = makeStSub("Build", "BUILD")
    -- SPRB: FARM alt sekmesi cikarildi
    local farmSubFr = nil
    guiSubFr.Visible = true
    guiSubBtn.BackgroundColor3 = Colors.ActiveBG
    guiSubBtn.TextColor3 = Colors.ActiveText
    do
        local ig = Instance.new("UIGradient")
        ig.Name = "SPRB_SubGrad"
        ig.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Settings.primaryColor),
            ColorSequenceKeypoint.new(1.0, Settings.secondaryColor)
        })
        ig.Rotation = 90
        ig.Parent = guiSubBtn
    end

    makeLabel("COLORS", guiSubFr)

    makeColorPicker("Primary", Settings.primaryColor, guiSubFr, function(c)
        Settings.primaryColor = c
        syncColors()
        applyWindowBackground(MainFrame)
        saveSettings()
        if refreshColors then refreshColors() end
    end)

    makeColorPicker("Secondary", Settings.secondaryColor, guiSubFr, function(c)
        Settings.secondaryColor = c
        syncColors()
        applyWindowBackground(MainFrame)
        saveSettings()
        if refreshColors then refreshColors() end
    end)

    task.wait()

    makeLabel("BACKGROUND", guiSubFr)
    local bgModes = {"default", "color"}
    local bgModeLabels = {default = "Default", color = "Custom Color"}
    local bgRowF = Instance.new("Frame")
    bgRowF.Size = UDim2.new(1, 0, 0, 28)
    bgRowF.BackgroundTransparency = 1
    bgRowF.Parent = guiSubFr
    local bgRowL = Instance.new("UIListLayout")
    bgRowL.FillDirection = Enum.FillDirection.Horizontal
    bgRowL.Padding = UDim.new(0, 3)
    bgRowL.Parent = bgRowF
    local bgModeBtns = {}
    for _, mode in ipairs(bgModes) do
        local mb = Instance.new("TextButton")
        mb.Size = UDim2.new(0.5, -2, 1, 0)
        mb.BackgroundColor3 = (Settings.bgMode == mode) and Colors.ActiveBG or Colors.PanelElevated
        mb.BackgroundTransparency = 0
        mb.BorderSizePixel = 0
        mb.Text = bgModeLabels[mode]
        mb.TextColor3 = (Settings.bgMode == mode) and Colors.ActiveText or Colors.Text
        mb.TextSize = 11
        mb.Font = Enum.Font.GothamSemibold
        mb.Parent = bgRowF
        local mbc = Instance.new("UICorner"); mbc.CornerRadius = UDim.new(0, 4); mbc.Parent = mb
        bgModeBtns[mode] = mb
        mb.MouseButton1Click:Connect(function()
            Settings.bgMode = mode
            for _, b in pairs(bgModeBtns) do
                b.BackgroundColor3 = Colors.PanelElevated
                b.TextColor3 = Colors.Text
            end
            mb.BackgroundColor3 = Colors.ActiveBG
            mb.TextColor3 = Colors.ActiveText
            applyWindowBackground(MainFrame)
            saveSettings()
        end)
    end

    makeColorPicker("Custom BG", Settings.bgCustomColor, guiSubFr, function(c)
        Settings.bgCustomColor = c
        if Settings.bgMode == "color" then applyWindowBackground(MainFrame) end
        saveSettings()
    end)

    makeLabel("INTERFACE", guiSubFr)
    makeSlider("UIScale", 0.5, 2.0, Settings.uiScale, guiSubFr, "UI Scale",
        function(v) return math.floor(v*100) .. "%" end,
        function(v)
            Settings.uiScale = math.clamp(v, 0.5, 2.0)
            Settings.windowWidth = math.floor(baseW * Settings.uiScale + 0.5)
            Settings.windowHeight = math.floor(baseH * Settings.uiScale + 0.5)
            local nW, nH = getTargetSize()
            local cx, cy = clampFramePosition(tonumber(Settings.windowPosX) or MainFrame.Position.X.Offset, tonumber(Settings.windowPosY) or MainFrame.Position.Y.Offset, nW, nH)
            saveFramePosition(cx, cy)
            MainFrame.Size = UDim2.new(0, nW, 0, nH)
            MainFrame.Position = UDim2.new(0, cx, 0, cy)
            updateTabSizes()
            if refreshContentCanvases then refreshContentCanvases() end
            saveSettings()
        end
    )

    makeSlider("GUITrans", 0, 95, math.min(math.floor(Settings.guiTransparency * 100 + 0.5), 95), guiSubFr, "GUI Transparency",
        function(v) return math.floor(v + 0.5) .. "%" end,
        function(v)
            Settings.guiTransparency = v / 100
            applyWindowBackground(MainFrame)
            saveSettings()
        end
    )

    makeSlider("PrevTrans", 0, 100, math.floor(Settings.previewTransparency * 100 + 0.5), guiSubFr, "Preview Transparency",
        function(v) return math.floor(v + 0.5) .. "%" end,
        function(v)
            Settings.previewTransparency = v / 100
            saveSettings()
        end
    )

    makeBtn("MobileModeBtn", "Mobil mod: " .. (Settings.mobileMode and "Açık" or "Kapalı"), guiSubFr, function()
        Settings.mobileMode = not Settings.mobileMode
        local b = guiSubFr:FindFirstChild("MobileModeBtn")
        if b then b.Text = "Mobil mod: " .. (Settings.mobileMode and "Açık" or "Kapalı") end
        if Settings.mobileMode then
            Settings.uiScale = math.min(Settings.uiScale, 0.78)
            Settings.windowWidth = math.floor(baseW * Settings.uiScale + 0.5)
            Settings.windowHeight = math.floor(baseH * Settings.uiScale + 0.5)
            local nW, nH = getTargetSize()
            local cx, cy = clampFramePosition(tonumber(Settings.windowPosX) or MainFrame.Position.X.Offset, tonumber(Settings.windowPosY) or MainFrame.Position.Y.Offset, nW, nH)
            saveFramePosition(cx, cy)
            MainFrame.Size = UDim2.new(0, nW, 0, nH)
            MainFrame.Position = UDim2.new(0, cx, 0, cy)
            updateTabSizes()
            if refreshContentCanvases then refreshContentCanvases() end
        end
        saveSettings()
    end)

    makeLabel("BG ANIMATION", guiSubFr)

    do
        local bgAnimDD, _ = makeDropdown("BgAnimDD", function()
            return {
                {name = "grid", display = "Grid"},
                {name = "constellation", display = "Constellation"},
                {name = "waves", display = "Waves"},
                {name = "smoke", display = "Smoke"},
                {name = "balls", display = "Bouncing Balls"},
            }
        end, guiSubFr, function(nm)
            Settings.bgAnim = nm
            saveSettings()
            applyWindowBackground(MainFrame)
        end)
        bgAnimDD.Text = Settings.bgAnim or "grid"
        bgAnimDD.TextColor3 = Colors.Text
    end
    makeBtn("BgAnimToggleBtn", "Arka plan animasyonu: " .. (Settings.bgAnimEnabled and "Açık" or "Kapalı"), guiSubFr, function()
        Settings.bgAnimEnabled = not Settings.bgAnimEnabled
        local b = guiSubFr:FindFirstChild("BgAnimToggleBtn")
        if b then b.Text = "Arka plan animasyonu: " .. (Settings.bgAnimEnabled and "Açık" or "Kapalı") end
        applyWindowBackground(MainFrame)
        saveSettings()
    end)
    makeBtn("BgAnimAutoColorBtn", "Otomatik renk: " .. (Settings.bgAnimAutoColor and "Açık" or "Kapalı"), guiSubFr, function()
        Settings.bgAnimAutoColor = not Settings.bgAnimAutoColor
        local b = guiSubFr:FindFirstChild("BgAnimAutoColorBtn")
        if b then b.Text = "Otomatik renk: " .. (Settings.bgAnimAutoColor and "Açık" or "Kapalı") end
        applyWindowBackground(MainFrame)
        saveSettings()
    end)
    makeColorPicker("BgAnimColor", Settings.bgAnimColor or Color3.fromRGB(90, 60, 200), guiSubFr, function(c)
        Settings.bgAnimColor = c
        applyWindowBackground(MainFrame)
        saveSettings()
    end)
    local bgAnimCountIn
    bgAnimCountIn = makeNumInput("Bg Anim Count:", Settings.bgAnimCount or 12, 1, 350, 1, guiSubFr, function(v)
        Settings.bgAnimCount = v
        applyWindowBackground(MainFrame)
        saveSettings()
    end)
    local bgAnimSpeedIn
    bgAnimSpeedIn = makeNumInput("Bg Anim Speed:", Settings.bgAnimSpeed or 1.0, 0.1, 5.0, 0.1, guiSubFr, function(v)
        Settings.bgAnimSpeed = v
        applyWindowBackground(MainFrame)
        saveSettings()
    end)
    local bgAnimSizeIn
    bgAnimSizeIn = makeNumInput("Bg Anim Size:", Settings.bgAnimSize or 1.0, 0.2, 10.0, 0.1, guiSubFr, function(v)
        Settings.bgAnimSize = v
        applyWindowBackground(MainFrame)
        saveSettings()
    end)

        makeBtn("SaveAllBtn", "Save All Settings", guiSubFr, function()
        saveSettings()
        setStatus("  Settings saved")
    end)

    makeLabel("DANGER ZONE", guiSubFr)
    local termBtn = makeBtn("TerminateBtn", "TERMINATE SCRIPT", guiSubFr, function()
        terminateScript(ScreenGui)
    end)
    termBtn.BackgroundColor3 = Color3.fromRGB(50, 10, 10)
    local termStroke = Instance.new("UIStroke")
    termStroke.Color = Color3.fromRGB(180, 30, 30)
    termStroke.Thickness = 1
    termStroke.Parent = termBtn

    makeLabel("SAVE FORMAT", buildSubFr)
    local asuNote = Instance.new("TextLabel")
    asuNote.Size = UDim2.new(1, 0, 0, 20)
    asuNote.BackgroundTransparency = 1
    asuNote.Text = "Sadece BH | ASU yüklenir ama güncellenmez"
    asuNote.TextColor3 = Color3.fromRGB(160, 160, 160)
    asuNote.TextSize = 11
    asuNote.Font = Enum.Font.GothamBold
    asuNote.TextXAlignment = Enum.TextXAlignment.Left
    asuNote.Parent = buildSubFr

    -- SPRB 52: Sky Base Height kaldirildi (kullanilmiyordu)

    makeLabel("TOGGLES", buildSubFr)
    local function makeStToggleBtn(key, label, parent)
        label = SPRB_T(label)
        local b = makeBtn(key .. "StToggleBtn", label .. ": " .. (Settings[key] and "Açık" or "Kapalı"), parent, function()
            Settings[key] = not Settings[key]
            local btn = parent:FindFirstChild(key .. "StToggleBtn")
            if btn then
                btn.Text = label .. ": " .. (Settings[key] and "Açık" or "Kapalı")
                btn.BackgroundColor3 = Settings[key] and Color3.fromRGB(16,32,16) or Colors.PanelElevated
            end
            saveSettings()
        end)
        b.BackgroundColor3 = Settings[key] and Color3.fromRGB(16,32,16) or Colors.PanelElevated
        return b
    end

    makeStToggleBtn("autoPreview", "Auto Preview", buildSubFr)
    makeStToggleBtn("showBlockCounts", "Show Block Counts", buildSubFr)


    do
        local asuBtn = Instance.new("TextButton")
        asuBtn.Name = "AsuHeartBtn"
        asuBtn.Size = UDim2.new(1, 0, 0, 52)
        asuBtn.BackgroundColor3 = Color3.fromRGB(80, 20, 30)
        asuBtn.BackgroundTransparency = 0
        asuBtn.BorderSizePixel = 0
        asuBtn.Text = "asu \226\153\161"
        asuBtn.TextColor3 = Color3.fromRGB(255, 150, 170)
        asuBtn.TextSize = 24
        asuBtn.Font = Enum.Font.GothamBold
        asuBtn.AutoButtonColor = false
        asuBtn.Parent = buildSubFr
        local asuCr = Instance.new("UICorner"); asuCr.CornerRadius = UDim.new(0, 8); asuCr.Parent = asuBtn
        local asuScale = Instance.new("UIScale"); asuScale.Scale = 1; asuScale.Parent = asuBtn
        asuBtn.MouseButton1Click:Connect(function()
            playUISound(UISoundConfig.click)
            tween(asuScale, TweenInfo.new(0.08), {Scale = 0.92}):Play()
            task.delay(0.08, function() tween(asuScale, TweenInfo.new(0.15, Enum.EasingStyle.Back), {Scale = 1}):Play() end)

            task.spawn(function()
                local gui = ScreenGui
                if not gui then return end
                local btnAbsPos = asuBtn.AbsolutePosition
                local btnAbsSize = asuBtn.AbsoluteSize
                local centerX = btnAbsPos.X + btnAbsSize.X / 2
                local centerY = btnAbsPos.Y + btnAbsSize.Y / 2
                local hearts = {}
                for h = 1, 8 do
                    local heart = Instance.new("TextLabel")
                    heart.Size = UDim2.new(0, 36, 0, 36)
                    heart.BackgroundTransparency = 1
                    heart.Text = "\226\153\161"
                    heart.TextColor3 = Color3.fromRGB(255, math.random(80, 180), math.random(120, 200))
                    heart.TextSize = 28
                    heart.Font = Enum.Font.GothamBold
                    heart.ZIndex = 999
                    heart.Parent = gui
                    local startX = centerX + math.random(-40, 40)
                    local startY = centerY + math.random(-10, 10)
                    heart.Position = UDim2.new(0, startX, 0, startY)
                    hearts[#hearts+1] = heart
                    local targetY = startY - math.random(60, 160)
                    local targetX = startX + math.random(-50, 50)
                    tween(heart, TweenInfo.new(math.random(12, 20)/10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Position = UDim2.new(0, targetX, 0, targetY),
                        TextTransparency = 1,
                    }):Play()
                end
                task.wait(2)
                for _, h in ipairs(hearts) do
                    pcall(function() h:Destroy() end)
                end
            end)
        end)
    end
    end

    createSettingsContent()
    switchTab(T1frame)
    updateTabSizes()
    TabsBar:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateTabSizes)
    ContentArea:GetPropertyChangedSignal("AbsoluteSize"):Connect(refreshContentCanvases)
    T1btn.MouseButton1Click:Connect(function() switchTab(T1frame) end)
    T2btn.MouseButton1Click:Connect(function() switchTab(T2frame) end)
    T4btn.MouseButton1Click:Connect(function() switchTab(T4frame) end)

    do
    local dragging = false
    local resizing = false
    local resizeMode = nil
    local dragStart, dragStartPos
    local resizeStartPos, resizeStartSize
    local frameMotionTween = nil

    local function tweenFrame(props, dur, style, dir)
        if frameMotionTween then pcall(function() frameMotionTween:Cancel() end) end
        frameMotionTween = TweenService:Create(MainFrame, TweenInfo.new(dur or 0.08, style or Enum.EasingStyle.Back, dir or Enum.EasingDirection.Out), props)
        frameMotionTween:Play()
        return frameMotionTween
    end

    local function makeResizeHandle(name, pos, size, mode)
        local h = Instance.new("TextButton")
        h.Name = name
        h.Position = pos
        h.Size = size
        h.BackgroundTransparency = 1
        h.BorderSizePixel = 0
        h.Text = ""
        h.AutoButtonColor = false
        h.Active = true
        h.ZIndex = 120
        h.Parent = MainFrame
        h.InputBegan:Connect(function(inp)
            if minimized then return end
            if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
            resizing = true
            resizeMode = mode
            dragStart = Vector2.new(inp.Position.X, inp.Position.Y)
            resizeStartPos = MainFrame.AbsolutePosition
            resizeStartSize = MainFrame.AbsoluteSize
            if frameMotionTween then
                pcall(function() frameMotionTween:Cancel() end)
                frameMotionTween = nil
            end
        end)
        return h
    end

    makeResizeHandle("ResizeRight", UDim2.new(1, -9, 0, 8), UDim2.new(0, 18, 1, -16), "right")
    makeResizeHandle("ResizeLeft", UDim2.new(0, -9, 0, 8), UDim2.new(0, 18, 1, -16), "left")
    makeResizeHandle("ResizeBottom", UDim2.new(0, 8, 1, -9), UDim2.new(1, -16, 0, 18), "bottom")
    makeResizeHandle("ResizeTop", UDim2.new(0, 8, 0, -9), UDim2.new(1, -16, 0, 18), "top")
    makeResizeHandle("ResizeBR", UDim2.new(1, -18, 1, -18), UDim2.new(0, 26, 0, 26), "bottomright")
    makeResizeHandle("ResizeBL", UDim2.new(0, -8, 1, -18), UDim2.new(0, 26, 0, 26), "bottomleft")
    makeResizeHandle("ResizeTR", UDim2.new(1, -18, 0, -8), UDim2.new(0, 26, 0, 26), "topright")
    makeResizeHandle("ResizeTL", UDim2.new(0, -8, 0, -8), UDim2.new(0, 26, 0, 26), "topleft")

    createResizeGrip(MainFrame, Colors.Muted)

    Header.InputBegan:Connect(function(inp)
        if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
        if pointInsideAnyButton(Header, inp.Position.X, inp.Position.Y) then return end
        dragging = true
        dragStart = Vector2.new(inp.Position.X, inp.Position.Y)
        dragStartPos = MainFrame.Position
        if frameMotionTween then
            pcall(function() frameMotionTween:Cancel() end)
            frameMotionTween = nil
        end
    end)

    UserInputService.InputChanged:Connect(function(inp)
        if inp.UserInputType ~= Enum.UserInputType.MouseMovement and inp.UserInputType ~= Enum.UserInputType.Touch then return end
        if resizing and resizeStartPos and resizeStartSize then
            local dx = inp.Position.X - dragStart.X
            local dy = inp.Position.Y - dragStart.Y
            local x, y = resizeStartPos.X, resizeStartPos.Y
            local w, h = resizeStartSize.X, resizeStartSize.Y
            if resizeMode:find("right") then w = resizeStartSize.X + dx end
            if resizeMode:find("bottom") then h = resizeStartSize.Y + dy end
            if resizeMode:find("left") then
                w = resizeStartSize.X - dx
                x = resizeStartPos.X + dx
            end
            if resizeMode:find("top") then
                h = resizeStartSize.Y - dy
                y = resizeStartPos.Y + dy
            end
            local cw, ch = clampFrameSize(w, h)
            if resizeMode:find("left") then x = resizeStartPos.X + (resizeStartSize.X - cw) end
            if resizeMode:find("top") then y = resizeStartPos.Y + (resizeStartSize.Y - ch) end
            x, y = clampFramePosition(x, y, cw, ch)
            MainFrame.Size = UDim2.new(0, cw, 0, ch)
            MainFrame.Position = UDim2.new(0, x, 0, y)
            MainFrame.Rotation = 0
            updateTabSizes()
            if refreshContentCanvases then refreshContentCanvases() end
            saveFramePosition(x, y)
            saveFrameSize(cw, ch)
            return
        end
        if not dragging then return end
        local dx = inp.Position.X - dragStart.X
        local dy = inp.Position.Y - dragStart.Y
        local nX, nY = clampFramePosition(dragStartPos.X.Offset + dx, dragStartPos.Y.Offset + dy, MainFrame.AbsoluteSize.X, MainFrame.AbsoluteSize.Y)
        if frameMotionTween then
            pcall(function() frameMotionTween:Cancel() end)
            frameMotionTween = nil
        end
        tweenFrame({
            Position = UDim2.new(0, nX, 0, nY),
            Rotation = 0
        }, 0.045, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        saveFramePosition(nX, nY)
    end)

    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            local wasDragging = dragging
            dragging = false
            resizing = false
            resizeMode = nil
            if MainFrame.Visible then
                local props = {Rotation = 0}
                if wasDragging then
                    props.Position = UDim2.new(0, tonumber(Settings.windowPosX) or MainFrame.Position.X.Offset, 0, tonumber(Settings.windowPosY) or MainFrame.Position.Y.Offset)
                end
                local t = tweenFrame(props, 0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                t.Completed:Connect(function()
                    if MainFrame and MainFrame.Parent then MainFrame.Rotation = 0 end
                end)
            end
            saveSettings()
        end
    end)

    MinBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        Settings.uiMinimized = minimized
        local targetW, targetH = getTargetSize()
        local currentPos = MainFrame.AbsolutePosition
        local targetX, targetY = clampFramePosition(currentPos.X, currentPos.Y, targetW, targetH)
        saveFramePosition(targetX, targetY)
        TabsBar.Visible = false
        ContentArea.Visible = false
        MinBtn.Text = minimized and "+" or "-"
        local foldTween = TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, targetW, 0, targetH),
            Position = UDim2.new(0, targetX, 0, targetY)
        })
        foldTween:Play()
        foldTween.Completed:Connect(function()
            if not MainFrame.Visible then return end
            TabsBar.Visible = not minimized
            ContentArea.Visible = not minimized
            updateTabSizes()
            if refreshContentCanvases then refreshContentCanvases() end
            MainFrame.Rotation = 0
        end)
        saveSettings()
    end)
    end

    OpenBtn = createOpenButton(ScreenGui, Colors.Text)
    bindWindowButtons(CloseBtn, OpenBtn, showGUI, hideGUI)

    pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
    if not ScreenGui.Parent then ScreenGui.Parent = safeWaitChild(LocalPlayer, "PlayerGui", 10) end

    showGUI()
    task.delay(0.35, function() applyWindowBackground(MainFrame) end)

    return ScreenGui
end

ensureFolder()
loadSettings()
syncColors()

saveSettings()

rebuildUI = function()
    if UI then pcall(function() UI:Destroy() end) end
    UI = createUI()

    if _G._afterCreateUI then
        for _, cb in ipairs(_G._afterCreateUI) do
            pcall(cb)
        end
    end
end

do
local function dbg(msg)
end

local function makeLoadingGui()
    local pgui = safeWaitChild(LocalPlayer, "PlayerGui", 10)
    local sg = Instance.new("ScreenGui")
    sg.Name = "SPRB_Loader"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Global
    sg.DisplayOrder = 999999
    pcall(function() sg.Parent = pgui end)
    pcall(function()
        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
    end)
    local hiddenGuis = {}
    for _, gui in ipairs(pgui:GetChildren()) do
        if gui:IsA("ScreenGui") and gui ~= sg and gui.Enabled then
            hiddenGuis[#hiddenGuis + 1] = gui
            gui.Enabled = false
        end
    end
    local blur = Instance.new("BlurEffect")
    blur.Name = "SPRB_LoadBlur"
    blur.Size = 22
    blur.Parent = Lighting

    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 1, 0); bg.BackgroundColor3 = Color3.fromRGB(235, 235, 235)
    bg.BackgroundTransparency = 0.42
    bg.BorderSizePixel = 0; bg.ZIndex = 1; bg.Parent = sg
    local bgGrad = Instance.new("UIGradient")
    bgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(160, 160, 160)),
    })
    bgGrad.Rotation = 90; bgGrad.Parent = bg

    local glow = Instance.new("Frame")
    glow.Size = UDim2.new(0, 600, 0, 600); glow.Position = UDim2.new(0.5, -300, 0.5, -300)
    glow.BackgroundColor3 = Color3.fromRGB(255, 255, 255); glow.BackgroundTransparency = 0.82
    glow.BorderSizePixel = 0; glow.ZIndex = 2; glow.Parent = bg
    local glowCr = Instance.new("UICorner"); glowCr.CornerRadius = UDim.new(1, 0); glowCr.Parent = glow

    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 460, 0, 230); card.Position = UDim2.new(0.5, -230, 0.5, -115)
    card.BackgroundColor3 = Color3.fromRGB(12, 12, 12); card.BorderSizePixel = 0; card.ZIndex = 3; card.Parent = bg
    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 12); cc.Parent = card
    local cs = Instance.new("UIStroke"); cs.Color = Color3.fromRGB(245, 245, 245); cs.Transparency = 0.35; cs.Thickness = 1.5; cs.Parent = card
    local cGrad = Instance.new("UIGradient")
    cGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 28, 28)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 8, 8)),
    })
    cGrad.Rotation = 90; cGrad.Parent = card

    local spinner = Instance.new("Frame")
    spinner.Size = UDim2.new(0, 44, 0, 44); spinner.Position = UDim2.new(0, 20, 0, 22)
    spinner.BackgroundTransparency = 1; spinner.ZIndex = 4; spinner.Parent = card
    local spArc = Instance.new("TextLabel"); spArc.Size = UDim2.new(1, 0, 1, 0)
    spArc.BackgroundTransparency = 1; spArc.Text = "\xe2\x97\x90"
    spArc.TextColor3 = Color3.fromRGB(245, 245, 245); spArc.TextSize = 34
    spArc.Font = Enum.Font.GothamBold; spArc.Parent = spinner

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -84, 0, 28); title.Position = UDim2.new(0, 76, 0, 20)
    title.BackgroundTransparency = 1; title.Text = "Mr.Luk"; title.TextColor3 = Color3.fromRGB(245, 245, 245)
    title.TextSize = 24; title.Font = Enum.Font.GothamBold; title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 4; title.Parent = card

    local verL = Instance.new("TextLabel")
    verL.Size = UDim2.new(1, -84, 0, 16); verL.Position = UDim2.new(0, 76, 0, 48)
    verL.BackgroundTransparency = 1; verL.Text = "Sistem yükleniyor..."; verL.TextColor3 = Color3.fromRGB(170, 170, 170)
    verL.TextSize = 11; verL.Font = Enum.Font.GothamMedium; verL.TextXAlignment = Enum.TextXAlignment.Left
    verL.ZIndex = 4; verL.Parent = card

    local statusL = Instance.new("TextLabel")
    statusL.Name = "Status"; statusL.Size = UDim2.new(1, -32, 0, 18); statusL.Position = UDim2.new(0, 16, 0, 86)
    statusL.BackgroundTransparency = 1; statusL.Text = "Başlatılıyor..."; statusL.TextColor3 = Color3.fromRGB(230, 230, 230)
    statusL.TextSize = 13; statusL.Font = Enum.Font.GothamSemibold; statusL.TextXAlignment = Enum.TextXAlignment.Left
    statusL.ZIndex = 4; statusL.Parent = card

    local subL = Instance.new("TextLabel")
    subL.Name = "Sub"; subL.Size = UDim2.new(1, -32, 0, 14); subL.Position = UDim2.new(0, 16, 0, 108)
    subL.BackgroundTransparency = 1; subL.Text = "Ortam hazırlanıyor"; subL.TextColor3 = Color3.fromRGB(150, 150, 150)
    subL.TextSize = 10; subL.Font = Enum.Font.GothamMedium; subL.TextXAlignment = Enum.TextXAlignment.Left
    subL.ZIndex = 4; subL.Parent = card

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -32, 0, 10); barBg.Position = UDim2.new(0, 16, 0, 138)
    barBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40); barBg.BorderSizePixel = 0; barBg.ZIndex = 4; barBg.Parent = card
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = barBg
    local bStroke = Instance.new("UIStroke"); bStroke.Color = Color3.fromRGB(110, 110, 110); bStroke.Transparency = 0.55; bStroke.Thickness = 1; bStroke.Parent = barBg

    local barFill = Instance.new("Frame")
    barFill.Name = "Fill"; barFill.Size = UDim2.new(0, 0, 1, 0); barFill.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
    barFill.BorderSizePixel = 0; barFill.ZIndex = 5; barFill.Parent = barBg
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = barFill
    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 150, 150)),
    })
    fillGrad.Parent = barFill

    local shimmer = Instance.new("Frame")
    shimmer.Name = "Shimmer"; shimmer.Size = UDim2.new(0.3, 0, 1, 0)
    shimmer.BackgroundColor3 = Color3.fromRGB(255, 255, 255); shimmer.BackgroundTransparency = 0.75
    shimmer.BorderSizePixel = 0; shimmer.ZIndex = 6; shimmer.Parent = barFill
    local shCr = Instance.new("UICorner"); shCr.CornerRadius = UDim.new(1, 0); shCr.Parent = shimmer

    local pctL = Instance.new("TextLabel")
    pctL.Name = "Pct"; pctL.Size = UDim2.new(1, -32, 0, 16); pctL.Position = UDim2.new(0, 16, 0, 154)
    pctL.BackgroundTransparency = 1; pctL.Text = "0%"; pctL.TextColor3 = Color3.fromRGB(170, 170, 170)
    pctL.TextSize = 11; pctL.Font = Enum.Font.GothamBold; pctL.TextXAlignment = Enum.TextXAlignment.Right
    pctL.ZIndex = 4; pctL.Parent = card

    local errL = Instance.new("TextLabel")
    errL.Name = "Err"; errL.Size = UDim2.new(1, -32, 0, 44); errL.Position = UDim2.new(0, 16, 0, 178)
    errL.BackgroundTransparency = 1; errL.Text = ""; errL.TextColor3 = Color3.fromRGB(255, 120, 120)
    errL.TextSize = 10; errL.Font = Enum.Font.GothamMedium; errL.TextWrapped = true
    errL.TextXAlignment = Enum.TextXAlignment.Left; errL.TextYAlignment = Enum.TextYAlignment.Top
    errL.ZIndex = 4; errL.Parent = card

    local currentPct = 0
    local targetPct = 0
    local function setProgress(pct, status, sub)
        targetPct = math.clamp(pct, 0, 1)
        pcall(function()
            if status then statusL.Text = status end
            if sub then subL.Text = sub end
        end)
    end
    local function setError(msg)
        pcall(function()
            errL.Text = tostring(msg or "Unknown error")
            statusL.Text = "Yükleme başarısız"
            subL.Text = "Yükleme durdu"
            targetPct = 1
        end)
    end

    local animActive = true
    local shimmerPos = -0.3
    local glowPhase = 0
    task.spawn(function()
        local conn
        conn = RunService.RenderStepped:Connect(function()
            if not animActive then pcall(function() conn:Disconnect() end) return end
            pcall(function()
                currentPct = currentPct + (targetPct - currentPct) * 0.10
                barFill.Size = UDim2.new(currentPct, 0, 1, 0)
                pctL.Text = tostring(math.floor(currentPct * 100 + 0.5)) .. "%"
                spinner.Rotation = spinner.Rotation + 7
                shimmerPos = shimmerPos + 0.018
                if shimmerPos > 1 then shimmerPos = -0.3 end
                shimmer.Position = UDim2.new(shimmerPos, 0, 0, 0)
                glowPhase = glowPhase + 0.035
                local p = 0.88 + 0.08 * math.sin(glowPhase)
                glow.BackgroundTransparency = p
                local gs = 560 + 50 * math.sin(glowPhase)
                glow.Size = UDim2.new(0, gs, 0, gs)
                glow.Position = UDim2.new(0.5, -gs/2, 0.5, -gs/2)
            end)
        end)
    end)

    local function fadeOut()
        animActive = false
        pcall(function()
            local t = TweenService:Create(bg, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
            local t2 = TweenService:Create(card, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
            local t3 = TweenService:Create(glow, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
            t:Play(); t2:Play(); t3:Play()
            task.wait(0.55)
            sg:Destroy()
            pcall(function() blur:Destroy() end)
            pcall(function()
                StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
            end)
            for _, gui in ipairs(hiddenGuis) do
                if gui and gui.Parent then pcall(function() gui.Enabled = true end) end
            end
        end)
    end

    return { gui = sg, setProgress = setProgress, setError = setError, fadeOut = fadeOut }
end

local function runLoader()
    local loader = makeLoadingGui()
    dbg("Loader started")

    loader.setProgress(0.05, "Hazırlanıyor...", "Başlangıç beklemesi")
    task.wait(0.3)

    loader.setProgress(0.15, "Ayarlar yükleniyor...", "Ayar dosyası okunuyor")
    dbg("Stage 1: settings")
    pcall(ensureFolder)
    pcall(loadSettings)
    pcall(syncColors)
    pcall(saveSettings)
    task.wait(0.1)

    loader.setProgress(0.30, "Arayüz kuruluyor...", "Pencereler oluşturuluyor")
    dbg("Stage 2: createUI start")
    task.wait(0.1)

    local uiOk, uiErr = xpcall(function()
        UI = createUI()
    end, function(err)
        local tb = debug.traceback(tostring(err), 2)
        return tb
    end)
    if not uiOk then
        dbg("createUI ERROR:\n" .. tostring(uiErr))
        loader.setError(uiErr)
        task.wait(5)
        loader.fadeOut()
        return
    end
    dbg("Stage 2: createUI done")

    if _G._afterCreateUI then
        for _, cb in ipairs(_G._afterCreateUI) do
            cb()
        end
        _G._afterCreateUI = nil
    end
    loader.setProgress(0.88, "Son işlemler...", "Servisler başlatılıyor")
    task.wait(0.45)

    loader.setProgress(1.0, "Hazır!", "Mr.Luk yüklendi")
    dbg("Loader complete")
    task.wait(0.8)
    loader.fadeOut()

    local tutorialSeen = nil
    pcall(function()
        if isfile("SOPERA_tutorial.txt") then tutorialSeen = readfile("SOPERA_tutorial.txt") end
    end)
    if tutorialSeen ~= "1" then
        task.wait(0.5)
        local tutSg = Instance.new("ScreenGui")
        tutSg.Name = "SPRB_Tutorial"; tutSg.ResetOnSpawn = false; tutSg.IgnoreGuiInset = true
        tutSg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        pcall(function() tutSg.Parent = safeWaitChild(LocalPlayer, "PlayerGui", 10) end)

        local tutBg = Instance.new("Frame")
        tutBg.Size = UDim2.new(1, 0, 1, 0); tutBg.BackgroundColor3 = Color3.fromRGB(235, 235, 235)
        tutBg.BackgroundTransparency = 0.42; tutBg.BorderSizePixel = 0; tutBg.Parent = tutSg
        local bgGrad = Instance.new("UIGradient")
        bgGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 150, 150)),
        })
        bgGrad.Rotation = 90; bgGrad.Parent = tutBg

        local tutCard = Instance.new("Frame")
        tutCard.Size = UDim2.new(0, 480, 0, 284); tutCard.Position = UDim2.new(0.5, -240, 0.5, -142)
        tutCard.BackgroundColor3 = Color3.fromRGB(12, 12, 12); tutCard.BorderSizePixel = 0; tutCard.Parent = tutBg
        local tcCr = Instance.new("UICorner"); tcCr.CornerRadius = UDim.new(0, 14); tcCr.Parent = tutCard
        local tcSt = Instance.new("UIStroke"); tcSt.Color = Color3.fromRGB(245, 245, 245); tcSt.Transparency = 0.35; tcSt.Thickness = 2; tcSt.Parent = tutCard
        local tcGrad = Instance.new("UIGradient")
        tcGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 28, 28)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 8, 8)),
        })
        tcGrad.Rotation = 90; tcGrad.Parent = tutCard

        local tutGlow = Instance.new("Frame")
        tutGlow.Size = UDim2.new(0, 560, 0, 560); tutGlow.Position = UDim2.new(0.5, -280, 0.5, -280)
        tutGlow.BackgroundColor3 = Color3.fromRGB(255, 255, 255); tutGlow.BackgroundTransparency = 0.84
        tutGlow.BorderSizePixel = 0; tutGlow.ZIndex = 0; tutGlow.Parent = tutBg
        local tgCr = Instance.new("UICorner"); tgCr.CornerRadius = UDim.new(1, 0); tgCr.Parent = tutGlow

        local tutTitle = Instance.new("TextLabel")
        tutTitle.Size = UDim2.new(1, -28, 0, 36); tutTitle.Position = UDim2.new(0, 14, 0, 20)
        tutTitle.BackgroundTransparency = 1; tutTitle.Text = "Mr.Luk // V5"; tutTitle.TextColor3 = Color3.fromRGB(245, 245, 245)
        tutTitle.TextSize = 26; tutTitle.Font = Enum.Font.GothamBold; tutTitle.TextXAlignment = Enum.TextXAlignment.Left
        tutTitle.Parent = tutCard

        local tutSub = Instance.new("TextLabel")
        tutSub.Size = UDim2.new(1, -28, 0, 18); tutSub.Position = UDim2.new(0, 14, 0, 58)
        tutSub.BackgroundTransparency = 1; tutSub.Text = "Build A Boat For Treasure için yapı aracı"; tutSub.TextColor3 = Color3.fromRGB(170, 170, 170)
        tutSub.TextSize = 12; tutSub.Font = Enum.Font.GothamMedium; tutSub.TextXAlignment = Enum.TextXAlignment.Left
        tutSub.Parent = tutCard

        local divider = Instance.new("Frame")
        divider.Size = UDim2.new(1, -28, 0, 1); divider.Position = UDim2.new(0, 14, 0, 84)
        divider.BackgroundColor3 = Color3.fromRGB(120, 120, 120); divider.BackgroundTransparency = 0.5; divider.BorderSizePixel = 0; divider.Parent = tutCard

        local tutBody = Instance.new("TextLabel")
        tutBody.Size = UDim2.new(1, -28, 0, 80); tutBody.Position = UDim2.new(0, 14, 0, 94)
        tutBody.BackgroundTransparency = 1
        tutBody.Text = "Build dosyalarini (.Build / .json) dogrudan executor\nworkspace klasorune koy, alt klasorler de taranir.\n\nBUILD sekmesi: dosya sec -> Build. SHAPE sekmesi: sekli\ndosyaya kaydetmez, dogrudan kurar."
        tutBody.TextColor3 = Color3.fromRGB(215, 215, 215); tutBody.TextSize = 13; tutBody.Font = Enum.Font.GothamMedium
        tutBody.TextWrapped = true; tutBody.TextXAlignment = Enum.TextXAlignment.Left; tutBody.TextYAlignment = Enum.TextYAlignment.Top
        tutBody.Parent = tutCard

        local tutClose = Instance.new("TextButton")
        tutClose.Size = UDim2.new(1, -28, 0, 44); tutClose.Position = UDim2.new(0, 14, 0, 184)
        tutClose.BackgroundColor3 = Color3.fromRGB(28, 28, 28); tutClose.BorderSizePixel = 0
        tutClose.Text = "Tamam"; tutClose.TextColor3 = Color3.fromRGB(245, 245, 245)
        tutClose.TextSize = 16; tutClose.Font = Enum.Font.GothamBold; tutClose.Parent = tutCard
        local tccCr = Instance.new("UICorner"); tccCr.CornerRadius = UDim.new(0, 8); tccCr.Parent = tutClose
        local tccSt = Instance.new("UIStroke"); tccSt.Color = Color3.fromRGB(110, 110, 110); tccSt.Transparency = 0.55; tccSt.Thickness = 1; tccSt.Parent = tutClose
        local tcScale = Instance.new("UIScale"); tcScale.Scale = 1; tcScale.Parent = tutClose
        tutClose.MouseEnter:Connect(function()
            TweenService:Create(tcScale, TweenInfo.new(0.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale = 1.02}):Play()
        end)
        tutClose.MouseLeave:Connect(function()
            TweenService:Create(tcScale, TweenInfo.new(0.12), {Scale = 1}):Play()
        end)
        tutClose.MouseButton1Click:Connect(function()
            pcall(function() writefile("SOPERA_tutorial.txt", "1") end)
            TweenService:Create(tcScale, TweenInfo.new(0.08), {Scale = 0.95}):Play()
            task.wait(0.1)
            local t = TweenService:Create(tutBg, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
            local t2 = TweenService:Create(tutCard, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
            local t3 = TweenService:Create(tutGlow, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
            t:Play(); t2:Play(); t3:Play()
            task.wait(0.45)
            tutSg:Destroy()
        end)
    end
end

runLoader()
end

LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = getHumanoid(newChar)
end)

-- SPRB: auto-hop / auto-farm / auto-build-on-join bloklari cikarildi
-- (orijinalde de bozuktu: farmSettings bu kapsamda nil)