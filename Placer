local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunS = game:GetService("RunService")
local RepS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer
local GENV = (getgenv and getgenv()) or _G
if GENV.SPRB_PlacerStop then pcall(GENV.SPRB_PlacerStop) end

-- ===== DIL SECIMI (TR / EN / ES) + "bir daha sorma" =====
-- Kayit dosyasi: SPRB_Placer_lang.txt (icinde sadece tr / en / es). "Bir daha sorma" isaretliyse yazilir, sonraki acilista soru sorulmaz.
-- Isaretli degilse dosya yazilmaz -> her calistirmada tekrar sorulur. (Yerel degisken siniri icin her sey GENV altinda.)
GENV.SPRB_LTAB = {
    tab_main = {"BLOKLAR", "BLOCKS", "BLOQUES"},
    tab_drv = {"S\u{00DC}R\u{00DC}\u{015E}", "DRIVE", "CONDUCIR"},
    tab_spd = {"Ayarlar", "Speed", "Ajustes"},
    tab_soon = {"MAP", "MAP", "MAPA"},
    tab_items = {"E\u{015F}yalar", "Items", "Objetos"},
    soon_t = {"Sonraki g\u{00FC}ncellemede eklenecek", "Will be added in the next update", "Se a\u{00F1}adir\u{00E1} en la pr\u{00F3}xima actualizaci\u{00F3}n"},
    lang_rst = {"Dil se\u{00E7}imi s\u{0131}f\u{0131}rland\u{0131}, sonraki a\u{00E7}\u{0131}l\u{0131}\u{015F}ta tekrar sorulur", "Language choice reset, it will ask again next launch", "Idioma restablecido, se preguntar\u{00E1} de nuevo al abrir"},
    row_off = {"SIRA: KAPALI", "ROW: OFF", "FILA: NO"},
    row_on = {"SIRA: x%d", "ROW: x%d", "FILA: x%d"},
    stop = {"DURDUR + TEM\u{0130}ZLE", "STOP + CLEAN", "DETENER + LIMPIAR"},
    m_rot = {"D\u{00F6}nd\u{00FC}r", "Rotate", "Girar"},
    m_clone = {"Klonla", "Clone", "Clonar"},
    m_move = {"Hareket et", "Move", "Mover"},
    step = {"ADIM: %s stud", "STEP: %s studs", "PASO: %s studs"},
    ang = {"A\u{00C7}I: %s derece", "ANGLE: %s deg", "\u{00C1}NGULO: %s grados"},
    cc_cli = {"CC: \u{0130}STEMC\u{0130}", "CC: CLIENT", "CC: CLIENTE"},
    cc_srv = {"CC: SUNUCU", "CC: SERVER", "CC: SERVIDOR"},
    scale = {"Ad\u{0131}m:", "Step:", "Paso:"},
    n_split = {"%s: %d par\u{00E7}aya b\u{00F6}l\u{00FC}nd\u{00FC}", "%s: split into %d parts", "%s: dividido en %d partes"},
    n_noplot = {"arsa yok", "no plot", "no hay parcela"},
    n_block = {"ad 'Block' ile bitmeli", "name must end with 'Block'", "el nombre debe terminar en 'Block'"},
    n_notool = {"alet ya da arsa yok", "no tool or plot", "no hay herramienta o parcela"},
    n_noprod = {"\u{00FC}retim blo\u{011F}u gelmedi", "production block did not arrive", "el bloque de producci\u{00F3}n no lleg\u{00F3}"},
    n_inf1 = {"INF v1 %s: istek %d/%d cevapland\u{0131}", "INF v1 %s: request %d/%d answered", "INF v1 %s: solicitud %d/%d respondida"},
    n_min2 = {"en az 2 tane olmal\u{0131}", "need at least 2", "se necesitan al menos 2"},
    n_inf2 = {"INF v2 %s: %d/%d kopya", "INF v2 %s: %d/%d copies", "INF v2 %s: %d/%d copias"},
    n_nocopy = {"d\u{0131}\u{015F}ar\u{0131}da kopya yok", "no copies outside", "no hay copias fuera"},
    n_moved = {"%s: %d kopya arsaya ta\u{015F}\u{0131}nd\u{0131}", "%s: %d copies moved to plot", "%s: %d copias movidas a la parcela"},
    n_deleted = {"%d kopya silindi", "%d copies deleted", "%d copias eliminadas"},
    n_notgt = {"hedef yok", "no target", "sin objetivo"},
    n_nopl = {"yerle\u{015F}tirilmez: %s", "cannot place: %s", "no se puede colocar: %s"},
    n_rowskip = {"s\u{0131}ra: %d blok izin d\u{0131}\u{015F}\u{0131}, atland\u{0131}", "row: %d blocks not allowed, skipped", "fila: %d bloques no permitidos, omitidos"},
    n_no = {"olmaz: %s", "not allowed: %s", "no permitido: %s"},
    n_group = {"grup boyutu: %d par\u{00E7}a tek blok gibi (%s/%s/%s)", "group size: %d pieces as one block (%s/%s/%s)", "tama\u{00F1}o de grupo: %d piezas como un bloque (%s/%s/%s)"},
    n_clickown = {"kendi blo\u{011F}unu t\u{0131}kla", "click your own block", "haz clic en tu propio bloque"},
    n_gmoved = {"%d blok ta\u{015F}\u{0131}nd\u{0131} (grup)", "%d blocks moved (group)", "%d bloques movidos (grupo)"},
    n_sel = {"se\u{00E7}ili: %d", "selected: %d", "seleccionados: %d"},
    n_box = {"kutu: %d eklendi (toplam %d)", "box: %d added (total %d)", "caja: %d a\u{00F1}adidos (total %d)"},
    n_pgroup = {"par\u{00E7}a grubu se\u{00E7}ildi: %d par\u{00E7}a (tek blok gibi)", "piece group selected: %d pieces (as one block)", "grupo de piezas seleccionado: %d piezas (como un bloque)"},
    n_ready = {"Placer haz\u{0131}r: malzeme se\u{00E7}, SPRB_Placer aletini ele al, t\u{0131}kla", "Placer ready: pick a material, equip the SPRB_Placer tool, click", "Placer listo: elige material, equipa la herramienta SPRB_Placer y haz clic"},
}
GENV.SPRB_LANG = "tr"
GENV.SPRB_LTAB.r_norf = {"rf yok", "no remote", "sin remoto"}
GENV.SPRB_LTAB.r_stop = {"durduruldu", "stopped", "detenido"}
GENV.SPRB_LTAB.r_to = {"4 sn cevap yok (arka planda s\u{00FC}rebilir)", "no answer in 4 s (may continue in background)", "sin respuesta en 4 s (puede seguir en segundo plano)"}
GENV.SPRB_LTAB.pieces = {"%d parça", "%d pieces", "%d piezas"}
GENV.SPRB_LTAB.r_free = {"serbest", "free", "libre"}
GENV.SPRB_LTAB.bt_on = {"TOPLU: %d'li tur", "BATCH: %d / turn", "LOTE: %d por turno"}
GENV.SPRB_LTAB.bt_off = {"TOPLU: KAPALI (tek)", "BATCH: OFF (single)", "LOTE: NO (uno)"}
GENV.SPRB_LTAB.sb_batch = {"TOPLU tur: %d blok | Kuyruk: %d", "BATCH turn: %d blocks | Queue: %d", "Turno lote: %d bloques | Cola: %d"}
GENV.SPRB_LTAB.ang_l = {"A\u{00E7}\u{0131}:", "Angle:", "\u{00C1}ngulo:"}
-- DURUM CUBUGU: metinler + durum (yerel degisken siniri icin GENV altinda)
GENV.SPRB_LTAB.sb_req = {"%d/%d istek", "%d/%d requests", "%d/%d solicitudes"}
GENV.SPRB_LTAB.sb_piece = {"Par\u{00E7}a %d/%d koyuluyor\u{2026} | Kuyruk: %d", "Placing piece %d/%d\u{2026} | Queue: %d", "Colocando pieza %d/%d\u{2026} | Cola: %d"}
GENV.SPRB_LTAB.sb_job = {"Blok koyuluyor\u{2026} | Kuyruk: %d", "Placing block\u{2026} | Queue: %d", "Colocando bloque\u{2026} | Cola: %d"}
GENV.SPRB_LTAB.sb_idle = {"Bo\u{015F}ta | Kuyruk: %d | Bitti %d / Hata %d", "Idle | Queue: %d | Done %d / Failed %d", "Inactivo | Cola: %d | Hechos %d / Errores %d"}
GENV.SPRB_LTAB.sb_err = {"Hata: %s", "Error: %s", "Error: %s"}
GENV.SPRB_ST = {cur = false, idx = 0, n = 0, err = nil, errT = 0}
GENV.SPRB_MAT = {
    Plastic = {"Plastik", "Plastic", "Pl\u{00E1}stico"},
    Wood = {"Ah\u{015F}ap", "Wood", "Madera"},
    SmoothWood = {"D\u{00FC}z Ah\u{015F}ap", "Smooth Wood", "Madera Lisa"},
    Brick = {"Tu\u{011F}la", "Brick", "Ladrillo"},
    Stone = {"Ta\u{015F}", "Stone", "Piedra"},
    Concrete = {"Beton", "Concrete", "Hormig\u{00F3}n"},
    Marble = {"Mermer", "Marble", "M\u{00E1}rmol"},
    Metal = {"Metal", "Metal", "Metal"},
    Gold = {"Alt\u{0131}n", "Gold", "Oro"},
    Titanium = {"Titanyum", "Titanium", "Titanio"},
    Obsidian = {"Obsidyen", "Obsidian", "Obsidiana"},
    Coal = {"K\u{00F6}m\u{00FC}r", "Coal", "Carb\u{00F3}n"},
    Rusted = {"Pasl\u{0131}", "Rusted", "Oxidado"},
    Sand = {"Kum", "Sand", "Arena"},
    Grass = {"\u{00C7}im", "Grass", "Hierba"},
    Fabric = {"Kuma\u{015F}", "Fabric", "Tela"},
    Glass = {"Cam", "Glass", "Vidrio"},
    Ice = {"Buz", "Ice", "Hielo"},
    Neon = {"Neon", "Neon", "Ne\u{00F3}n"},
    Balloon = {"Balon", "Balloon", "Globo"},
    Bouncy = {"Z\u{0131}playan", "Bouncy", "El\u{00E1}stico"},
    Parachute = {"Para\u{015F}\u{00FC}t", "Parachute", "Paraca\u{00ED}das"},
    Toy = {"Oyuncak", "Toy", "Juguete"},
    Display = {"Ekran", "Display", "Pantalla"},
    Sensor = {"Sens\u{00F6}r", "Sensor", "Sensor"},
}
GENV.SPRB_MN = function(m)
    local e = GENV.SPRB_MAT[m]
    if not e then return m end
    local idx = (GENV.SPRB_LANG == "en" and 2) or (GENV.SPRB_LANG == "es" and 3) or 1
    return e[idx] or m
end
-- uc dilli yazi: kaydedilir, dil degisince ekrandakiler cevrilir
GENV.SPRB_LREG = {{"\u{25A0} DURDUR", "\u{25A0} STOP", "\u{25A0} DETENER"}, {"KUTU: A\u{00C7}IK", "BOX: ON", "CAJA: SI"}, {"KUTU: KAPALI", "BOX: OFF", "CAJA: NO"}, {"DEVAM ET", "CONTINUE", "CONTINUAR"}}
GENV.SPRB_LN = 0
do
    local seen = {}
    GENV.SPRB_L = function(tr, en, es)
        if type(tr) == "string" and not seen[tr] and GENV.SPRB_LN < 2500 then seen[tr] = true; GENV.SPRB_LN = GENV.SPRB_LN + 1; GENV.SPRB_LREG[#GENV.SPRB_LREG + 1] = {tr, en, es} end
        return (GENV.SPRB_LANG == "en" and en) or (GENV.SPRB_LANG == "es" and es) or tr
    end
end
for _, e in ipairs({{"site cevabi ", "site reply ", "respuesta del sitio "}, {"baglanti yok", "no connection", "sin conexi\u{00F3}n"}, {"10 sn cevap yok", "no reply for 10 s", "sin respuesta en 10 s"}, {"15 sn cevap yok", "no reply for 15 s", "sin respuesta en 15 s"}, {"dosya eksik ya da yanlis", "file missing or wrong", "archivo incompleto o incorrecto"}, {"placer eski", "placer is outdated", "placer anticuado"}, {"GitHub'daki %s eski", "%s on GitHub is outdated", "%s en GitHub est\u{00E1} anticuado"}, {"dosyada bu yapi yok", "build not in the file", "la construcci\u{00F3}n no est\u{00E1} en el archivo"}, {"cok buyuk", "too big", "demasiado grande"}, {"liste bicimi yanlis", "wrong list format", "formato de lista incorrecto"}, {"liste bos", "list is empty", "lista vac\u{00ED}a"}, {"listede gecerli yapi yok", "no valid build in the list", "sin construcciones v\u{00E1}lidas"}, {"gecerli yapi yok", "no valid build", "sin construcciones v\u{00E1}lidas"}, {"Araclar eksik", "Tools missing", "Faltan herramientas"}, {"Parcalar alinamadi", "Could not take the parts", "No se pudieron tomar las partes"}, {"Tasiyici baglanmadi", "Carrier did not attach", "El portador no se uni\u{00F3}"}, {"Kontrol alinamadi", "Could not get control", "No se obtuvo el control"}, {"tasiyici baglanmadi", "carrier did not attach", "el portador no se uni\u{00F3}"}, {"kontrol alinamadi", "could not get control", "no se obtuvo el control"}, {"arsaya alinamadi", "could not move to the plot", "no se pudo llevar a la parcela"}, {"Arsa yok", "No plot", "Sin parcela"}, {"Hareketli parca yok", "No moving part", "Sin partes m\u{00F3}viles"}, {"Renk s\u{0131}ras\u{0131}", "Color order", "Orden de colores"}, {"I\u{015F}\u{0131}klar\u{0131} yak", "Light them all", "Enciende las luces"}, {"D\u{00F6}nen heykeller", "Turning statues", "Estatuas giratorias"}, {"\u{015E}ifreli kap\u{0131}", "Code door", "Puerta con clave"}, {"A\u{011F}\u{0131}rl\u{0131}k karosu", "Weight tile", "Baldosa de peso"}, {"D\u{00F6}nen duvarlar", "Turning walls", "Muros giratorios"}, {"\u{0130}ki ki\u{015F}ilik kap\u{0131}", "Two-player door", "Puerta para dos"}, {"Bilmece odas\u{0131}", "Riddle room", "Sala de acertijos"}, {"K\u{00DC}\u{00C7}\u{00DC}K", "SMALL", "PEQUE\u{00D1}O"}, {"B\u{00DC}Y\u{00DC}K", "BIG", "GRANDE"}, {"DEVASA", "HUGE", "ENORME"}, {"2 KATLI", "2 FLOORS", "2 PISOS"}, {"KOLAY", "EASY", "F\u{00C1}CIL"}, {"NORMAL", "NORMAL", "NORMAL"}, {"Kule parkuru", "Tower Obby", "Obby de la Torre"}, {"Labirent", "Maze", "Laberinto"}, {"Parkur", "Obby", "Obby"}}) do GENV.SPRB_L(e[1], e[2], e[3]) end
GENV.SPRB_T = function(k, ...)
    local e = GENV.SPRB_LTAB[k]
    local idx = (GENV.SPRB_LANG == "en" and 2) or (GENV.SPRB_LANG == "es" and 3) or 1
    local s = (e and (e[idx] or e[1])) or tostring(k)
    if select("#", ...) > 0 then
        local ok, r = pcall(string.format, s, ...)
        if ok then return r end
    end
    return s
end
-- ===== GIRIS EKRANI: dil + cihaz + gerekenler TEK ekranda. Kayit varsa ve eksik yoksa ~0.5 sn gorunup gecer =====
do
    local FL, FD, FB = "SPRB_Placer_lang.txt", "SPRB_Placer_device.txt", "BYS_dil.json"
    local lang, dev
    local function okL(v) return v == "tr" or v == "en" or v == "es" end
    local function rd(f) local r; pcall(function() if isfile and readfile and isfile(f) then r = tostring(readfile(f)) end end) return r or "" end
    if okL(GENV.SPRB_HOSTLANG) then lang = GENV.SPRB_HOSTLANG end   -- BYS icinde: BYS'nin dili
    if not lang then local v = rd(FL):gsub("%s", ""); if okL(v) then lang = v end end
    if not lang then local v = rd(FB):match('"lang"%s*:%s*"(%a+)"'); if okL(v) then lang = v end end
    do local v = rd(FD):gsub("%s", ""); if v == "mobil" or v == "pc" then dev = v end end
    local first = not (lang and dev)
    if not lang then
        local lc = ""
        pcall(function() lc = tostring(LP.LocaleId):lower() end)
        lang = (lc == "" or lc:find("^tr")) and "tr" or lc:find("^es") and "es" or "en"   -- sadece on secim, degistirilebilir
    end
    if not dev then local t = false; pcall(function() t = game:GetService("UserInputService").TouchEnabled end); dev = t and "mobil" or "pc" end
    GENV.SPRB_LANG = lang
    local function L(tr, en, es) return ({tr = tr, en = en, es = es})[lang] end
    local function hasTool(n)
        for _, c in ipairs({LP.Character or false, LP:FindFirstChild("Backpack") or false}) do if c and c:FindFirstChild(n) then return true end end
        return false
    end
    local NEED = {"BuildingTool", "ScalingTool", "PropertiesTool", "DeleteTool", "PaintingTool", "TrowelTool"}
    local function check()   -- donus: satirlar {tamam, yazi}, eksik sayisi
        local rows, miss = {}, 0
        for _, tn in ipairs(NEED) do local ok = hasTool(tn); if not ok then miss = miss + 1 end rows[#rows + 1] = {ok, tn} end
        local d = LP:FindFirstChild("Data")
        local sv = (d and d:FindFirstChild("Servo") and tonumber(d.Servo.Value)) or 0
        local bk = 0
        if d then for _, v in ipairs(d:GetChildren()) do if v.Name:sub(-5) == "Block" and (tonumber(v.Value) or 0) > 0 then bk = bk + 1 end end end
        local mo = (d and d:FindFirstChild("Motor") and tonumber(d.Motor.Value)) or 0; rows[#rows + 1] = {sv + mo > 0, sv > 0 and "Servo: " .. sv or "Servo: 0, Motor: " .. mo}
        rows[#rows + 1] = {bk > 0, L("Blok t\u{00FC}r\u{00FC}: ", "Block types: ", "Tipos de bloque: ") .. bk}
        if sv + mo <= 0 then miss = miss + 1 end
        if bk <= 0 then miss = miss + 1 end
        return rows, miss
    end
    local g = Instance.new("ScreenGui"); g.Name = "SPRB_PlacerIntro"; g.ResetOnSpawn = false; g.IgnoreGuiInset = true; g.DisplayOrder = 1000001
    local okP = false
    pcall(function() if gethui then g.Parent = gethui(); okP = g.Parent ~= nil end end)
    if not okP then pcall(function() g.Parent = CoreGui; okP = g.Parent ~= nil end) end
    if not okP then pcall(function() g.Parent = LP:FindFirstChildOfClass("PlayerGui") or LP:WaitForChild("PlayerGui", 5); okP = g.Parent ~= nil end) end
    if okP then
        local GRN, RED, BLU, DRK = Color3.fromRGB(40, 130, 80), Color3.fromRGB(255, 120, 110), Color3.fromRGB(60, 110, 190), Color3.fromRGB(42, 44, 54)
        local W = 340
        local f = Instance.new("Frame", g)
        f.Size = UDim2.new(0, W, 0, 316); f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.new(0.5, 0, 0.5, 0)
        f.BackgroundColor3 = Color3.fromRGB(18, 18, 22); f.BackgroundTransparency = 0.04; f.BorderSizePixel = 0; f.Active = true; f.Draggable = true
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
        local function el(cls, x, y, w, h, size, col)
            local o = Instance.new(cls, f); o.Position = UDim2.new(0, x, 0, y); o.Size = UDim2.new(0, w, 0, h); o.BorderSizePixel = 0
            o.Font = Enum.Font.GothamBold; o.TextSize = size; o.TextColor3 = col or Color3.new(1, 1, 1); o.Text = ""
            if cls == "TextLabel" then o.BackgroundTransparency = 1; o.TextXAlignment = Enum.TextXAlignment.Left; o.TextTruncate = Enum.TextTruncate.AtEnd
            else Instance.new("UICorner", o).CornerRadius = UDim.new(0, 6) end
            return o
        end
        local GRY = Color3.fromRGB(165, 170, 185)
        local ttl = el("TextLabel", 16, 10, W - 32, 26, 17); ttl.Text = "SPRB Placer"
        local hL = el("TextLabel", 16, 42, W - 32, 16, 12, GRY)
        local LB, DB, RL = {}, {}, {}
        local sel, go = false, false
        local draw
        for i, d in ipairs({{"tr", "T\u{00FC}rk\u{00E7}e"}, {"en", "English"}, {"es", "Espa\u{00F1}ol"}}) do
            local b = el("TextButton", 16 + (i - 1) * 104, 60, 100, 32, 13); b.Text = d[2]; LB[d[1]] = b
            b.MouseButton1Click:Connect(function() lang = d[1]; GENV.SPRB_LANG = lang; sel = true; draw() end)
        end
        local hD = el("TextLabel", 16, 100, W - 32, 16, 12, GRY)
        for i, d in ipairs({"pc", "mobil"}) do
            local b = el("TextButton", 16 + (i - 1) * 156, 118, 152, 32, 13); DB[d] = b
            b.MouseButton1Click:Connect(function() dev = d; sel = true; draw() end)
        end
        local hN = el("TextLabel", 16, 158, W - 32, 16, 12, GRY)
        for i = 1, 8 do RL[i] = el("TextLabel", 16 + ((i - 1) % 2) * 156, 177 + math.floor((i - 1) / 2) * 20, 152, 18, 12) end
        local bGo = el("TextButton", 16, 268, W - 32, 36, 15)
        bGo.MouseButton1Click:Connect(function() go = true end)
        local miss = 0
        draw = function()
            local rows
            rows, miss = check()
            hL.Text = L("Dil", "Language", "Idioma"); hD.Text = L("Cihaz", "Device", "Dispositivo")
            hN.Text = miss > 0 and string.format(L("Gerekenler \u{2022} %d eksik", "Required \u{2022} %d missing", "Requisitos \u{2022} faltan %d"), miss) or L("Gerekenler \u{2022} tamam", "Required \u{2022} all ready", "Requisitos \u{2022} listo")
            hN.TextColor3 = miss > 0 and RED or GRY
            DB.pc.Text = "\u{1F4BB}  PC"; DB.mobil.Text = "\u{1F4F1}  " .. L("Mobil", "Mobile", "M\u{00F3}vil")
            for k, b in pairs(LB) do b.BackgroundColor3 = k == lang and BLU or DRK end
            for k, b in pairs(DB) do b.BackgroundColor3 = k == dev and BLU or DRK end
            for i, r in ipairs(rows) do RL[i].Text = (r[1] and "\u{2714} " or "\u{2716} ") .. r[2]; RL[i].TextColor3 = r[1] and Color3.fromRGB(150, 220, 150) or RED end
            bGo.Text = miss > 0 and L("Y\u{0130}NE DE A\u{00C7}", "OPEN ANYWAY", "ABRIR IGUAL") or L("BA\u{015E}LA", "START", "EMPEZAR")
            bGo.BackgroundColor3 = miss > 0 and Color3.fromRGB(150, 100, 40) or GRN
        end
        draw()
        local t0, tD = os.clock(), os.clock()
        while not go and g.Parent do
            task.wait(0.05)
            if os.clock() - tD > 0.3 then tD = os.clock(); draw() end   -- arac gec yuklenirse liste kendisi duzelir
            if not first and not sel and miss == 0 and os.clock() - t0 >= 0.5 then break end
        end
        if go or not first then
            pcall(function() writefile(FL, lang) end)
            pcall(function() writefile(FB, '{"lang":"' .. lang .. '"}') end)   -- BYS de bir daha sormasin
            pcall(function() writefile(FD, dev) end)
        end
        pcall(function() g:Destroy() end)
    end
    GENV.SPRB_LANG = lang
    GENV.SPRB_MOB = (dev == "mobil")
end

-- ===== AYAR =====
local blockName = "PlasticBlock"
local snap = true
local outsideOK = true           -- arsa disina (kendi arsanin yaninda) koymaya izin
local verify = false              -- bitince sunucu konumunu dogrula; sahneye donen blok silinir ve is yeniden denenir
local keepServo = false          -- DENEYSEL/BOZUK: sunucuda Servo sahne noktasinda kaliyor, blok Anchored acilinca ona cekiliyor
local rowMode = false             -- tek tikla ROW_N blok yan yana (aralarinda ROW_GAP stud bosluk)
local ROW_N, ROW_GAP, ROW_PER_LINE = 20, 1, 20   -- ROW_N: 20 / 40 / 100; her sirada 20 blok, fazlasi bir sonraki siraya (Z yonunde)
local writeMode = 1                -- hedef konum yazimi: 1=sadece BLOK (eski davranis, varsayilan), 2=sadece SERVO, 3=IKISI
local holdEach = true              -- TUTMA: true = blok serbestken her karede hedefe yaz, false = PLACER gibi sadece birkac yazim
local servoCC = false              -- EN IYI: Servo CC'ye dokunma. SERVO CC: true = Servo parcalarinin CanCollide'ini da kapat, false = Servo'ya dokunma
local ccDelay = true               -- CC GECIKME: true = blok varistan ~1.0 sn sonra kati (PLACER gibi), false = Servo silinir silinmez
local queueWait = 2               -- SABIT 0.8sn (EN IYI). BEKLEME (Queue -> Anchored#2): 1 = 0.4 sn, 2 = 0.8 sn, 3 = PING'e gore (0.4 + 2*ping, en fazla 1.5)
local lockWait = 1                -- SILME ONCESI (Anchored#2 -> Servo silme): 1 = 0.15 sn, 2 = 0.5 sn
local QW_NAMES, LW_NAMES = {"0.4sn", "0.8sn", "PING"}, {"0.15sn", "0.5sn"}
local function pingSec()
    local ok, v = pcall(function() return LP:GetNetworkPing() end)
    return (ok and tonumber(v)) or 0.15
end
local function queueWaitSec()
    if queueWait == 2 then return 0.8 end
    if queueWait == 3 then return math.min(1.5, 0.4 + 2 * pingSec()) end
    return 0.4
end
local ghostStyle, ghostAlpha = 1, 1   -- ONIZLEME: 1 ORIJINAL (blogun kendi malzeme/rengi), 2 MAVI, 3 SARI, 4 YESIL | SAYDAM: 0.5 / 0.3 / 0.7
local GS_NAMES, GA_VALS = {"ORIJINAL", "MAVI", "SARI", "YESIL"}, {0.5, 0.3, 0.7}
local GS_COLS = {nil, Color3.fromRGB(120, 220, 255), Color3.fromRGB(255, 200, 80), Color3.fromRGB(110, 230, 120)}
local clickMode = false           -- TIKLA MODU: tool elde olmadan da tiklayinca koyar (tool birakilsa da bozulmaz)
local ccServer = false            -- CC YONTEM: false = istemcide CanCollide yaz, true = sunucu istegi SetPropertieRF("Collision") (kayittaki diger arac boyle)
local servoHide = true            -- SERVO GIZLI: Servo sadece BIZIM ekranimizda gorunmez (LocalTransparencyModifier), sunucuya bir sey gitmez
local nearMode = false            -- DENEYSEL: Anchored oncesi karakteri hedefe yaklastir (PLACER karakterin 4-46 stud yaninda yaziyor)
local NEAR_DIST = 25
local fast = false                -- HIZLI: sabit beklemeleri kisaltir (hata orani artabilir)
local toolsReady = false          -- arac equip sadece ilk isde (ayni kuyruk icinde tekrar etmez)
local rotY = 0                   -- derece (R ile 90 artar)
local STAGE_Y = 1200
local WAIT_BLOCK, WAIT_STATE = 3.0, 2.5
local MATERIALS = {"Plastic", "Wood", "SmoothWood", "Brick", "Stone", "Concrete", "Marble", "Metal", "Gold", "Titanium", "Obsidian", "Coal", "Rusted", "Sand", "Grass", "Fabric", "Glass", "Ice", "Neon", "Balloon", "Bouncy", "Parachute", "Toy", "Display", "Sensor"}   -- butun normal bloklar (adi Block ile biten)

-- ===== log =====
local T0 = os.clock()
local LOG = {}
GENV.SPRB_LOGW = nil
pcall(function() if isfile("SPRB_placer_log.txt") then writefile("SPRB_placer_log_onceki.txt", readfile("SPRB_placer_log.txt")) end end)   -- onceki acilisin logu silinmesin
local function log(s)
    LOG[#LOG + 1] = string.format("[%7.3f] %s", os.clock() - T0, tostring(s))
    if GENV.SPRB_LOGW then return end   -- dosya en fazla 0.25 sn'de bir yazilir (uzun logda her satir koymayi yavaslatiyordu)
    GENV.SPRB_LOGW = true
    task.delay(0.25, function() GENV.SPRB_LOGW = nil; pcall(function() if writefile then writefile("SPRB_placer_log.txt", table.concat(LOG, "\n")) end end) end)
end
local function notify(t) t = tostring(t); if GENV.SPRB_LANG ~= "tr" and GENV.SPRB_TRX then local ok, x = pcall(GENV.SPRB_TRX, t); if ok and x then t = x end end; pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Placer", Text = tostring(t), Duration = 2}) end) end

-- ===== yardimcilar =====
local conns = {}
local mselHandleClick   -- Shift+tik coklu secme (Tasi); govdesi asagida atanir
local setThrowHidden, bringFront   -- tool elde iken: oyunun Firlat GUI'sini gizle + panel one gel (govdeleri panel kurulduktan sonra atanir)
local queue, busy, doneCount, failCount = {}, false, 0, 0
local tool
local function hum() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function findTool(name)
    for _, cont in ipairs({LP.Character, LP:FindFirstChild("Backpack")}) do
        if cont then local t = cont:FindFirstChild(name); if t and t:IsA("Tool") then return t end end
    end
end
local function equip(name)
    local t, h = findTool(name), hum()
    if t and h then pcall(function() h:EquipTool(t) end) task.wait(0.03) end
    return t
end
local function rfOf(toolName, rfName)
    local t = findTool(toolName)
    return t and t:FindFirstChild(rfName or "RF")
end
local function ownedOf(nm)
    local d = LP:FindFirstChild("Data")
    local e = d and d:FindFirstChild(nm)
    return (e and tonumber(e.Value)) or 0
end
local function myZone()
    -- otobuild gibi: once takim rengi adli arsa ("WhiteZone", "New YellerZone"...), sonra TeamColor degeri eslesen arsa
    local tc = LP.TeamColor
    local zt = tc and WS:FindFirstChild(tc.Name .. "Zone")
    if zt and zt:IsA("BasePart") then return zt end
    for _, z in ipairs(WS:GetChildren()) do
        local v = z:FindFirstChild("TeamColor")
        if v and z:IsA("BasePart") and v.Value == tc then return z end
    end
    -- yedek: en yakin arsa (takim bulunamazsa)
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local pos = hrp and hrp.Position or Vector3.new()
    local best, bestD = nil, math.huge
    for _, z in ipairs(WS:GetChildren()) do
        if z:IsA("BasePart") and string.find(z.Name, "Zone") then
            local d = (z.Position - pos).Magnitude
            if d < bestD then bestD = d; best = z end
        end
    end
    return best
end
local function blocksRoot()
    local b = WS:FindFirstChild("Blocks")
    if not b then return WS end
    return b:FindFirstChild(LP.Name) or b
end
local function pivotPos(m)
    local ok, cf = pcall(function() return m:GetPivot() end)
    return ok and cf.Position or nil
end
local function ppart(m)
    return m and (m:FindFirstChild("PPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"))
end
local function waitBlockAt(name, pos, timeout, skip)
    local t0 = os.clock()
    while os.clock() - t0 < timeout do
        for _, m in ipairs(blocksRoot():GetChildren()) do
            if m.Name == name and m ~= skip then
                local p = pivotPos(m)
                if p and (p - pos).Magnitude < 3 then return m end
            end
        end
        task.wait(0.03)
    end
end
local function waitFor(fn, timeout)
    local t0 = os.clock()
    while os.clock() - t0 < timeout do
        local ok, v = pcall(fn)
        if ok and v then return true end
        task.wait(0.03)
    end
    return false
end
local function blockSize(nm)
    local bp = RepS:FindFirstChild("BuildingParts")
    local tpl = bp and bp:FindFirstChild(nm)
    local pp = tpl and (tpl:FindFirstChild("PPart") or tpl.PrimaryPart)
    return (pp and pp.Size) or Vector3.new(2, 2, 2)
end
-- arsa siniri: TamIzle ile ayni kural (yerel X/Z, zone boyutunun yarisi)
local function insidePlot(zone, worldPos)
    local l = zone.CFrame:PointToObjectSpace(worldPos)
    return math.abs(l.X) <= zone.Size.X / 2 - 1 and math.abs(l.Z) <= zone.Size.Z / 2 - 1
end

local function inFootprint(z, pos, pad)
    local l = z.CFrame:PointToObjectSpace(pos)
    return math.abs(l.X) <= z.Size.X / 2 + pad and math.abs(l.Z) <= z.Size.Z / 2 + pad
end
-- izin: TUM ALAN SINIRLARI KALDIRILDI (120 stud, arsa disi, baska oyuncunun arsasi kontrolu yok) -> her yer serbest
local function allowed(zone, pos)
    return true, GENV.SPRB_T("r_free")
end

-- ===== ghost =====
local ghostFolder = Instance.new("Folder"); ghostFolder.Name = "SPRB_Ghosts"; ghostFolder.Parent = WS
local function ghostLook(g, queued)
    local a = GA_VALS[ghostAlpha]
    if ghostStyle == 1 then
        local bp = RepS:FindFirstChild("BuildingParts")
        local tpl = bp and bp:FindFirstChild(blockName)
        local tp = tpl and (tpl:FindFirstChild("PPart") or tpl.PrimaryPart)
        g.Material = tp and tp.Material or Enum.Material.SmoothPlastic
        g.Color = tp and tp.Color or Color3.fromRGB(200, 200, 200)
    else
        g.Material = Enum.Material.Neon; g.Color = GS_COLS[ghostStyle]
    end
    g.Transparency = queued and math.min(0.85, a + 0.15) or a
end
local function newGhost(cf, size, col, queued)
    local g = Instance.new("Part")
    g.Anchored = true; g.CanCollide = false; g.CanQuery = false; g.CanTouch = false
    ghostLook(g, queued)
    g.Size = size; g.CFrame = cf; g.Parent = ghostFolder
    return g
end

-- ===== ESYA TEMAS KILIDI (sadece adi "Block" ile bitmeyen esyalar; bloklara dokunmaz) =====
-- Esyanin TAM dis kutusu (sablon model, PrimaryPart = PPart) + PPart'a gore kutu merkezi.
GENV.SPRB_ITEMLOCK = (GENV.SPRB_ITEMLOCK == nil) and true or GENV.SPRB_ITEMLOCK
do
    local cache = {}
    GENV.SPRB_ItemBox = function(nm)
        if not nm or nm:sub(-5) == "Block" then return nil end
        if cache[nm] ~= nil then return cache[nm] or nil end
        local res = false
        pcall(function()
            local bp = RepS:FindFirstChild("BuildingParts")
            local tpl = bp and bp:FindFirstChild(nm)
            if not (tpl and tpl:IsA("Model")) then return end
            local cl = tpl:Clone()
            local pp = cl:FindFirstChild("PPart")
            if pp then
                cl.PrimaryPart = pp
                local bcf, bsz = cl:GetBoundingBox()
                res = {size = bsz, off = pp.CFrame:ToObjectSpace(bcf)}
            end
            cl:Destroy()
        end)
        cache[nm] = res
        return res or nil
    end
    -- PPart CFrame'i icin hayalet/kutu merkezi
    GENV.SPRB_GhostCF = function(nm, cf)
        local ib = GENV.SPRB_ItemBox(nm)
        return ib and (cf * ib.off) or cf
    end
    -- kutu baska bir seye giriyorsa en yakin bos yere it; sonra ikili arama ile 0.01 stud temasa yaklastir
    GENV.SPRB_ItemFit = function(boxCF, size, normal, exclude)
        local op = OverlapParams.new()
        op.FilterType = Enum.RaycastFilterType.Exclude
        op.FilterDescendantsInstances = {ghostFolder, LP.Character, exclude, GENV.SPRB_IGHOST}
        local inner = size - Vector3.new(0.04, 0.04, 0.04)
        local function free(cf)
            local ok, parts = pcall(function() return WS:GetPartBoundsInBox(cf, inner, op) end)
            return ok and #parts == 0
        end
        if free(boxCF) then return boxCF, "ok" end
        local dirs = {}
        for _, a in ipairs({boxCF.RightVector, boxCF.UpVector, boxCF.LookVector}) do
            if math.abs(a:Dot(normal)) < 0.7 then dirs[#dirs + 1] = a; dirs[#dirs + 1] = -a end
        end
        dirs[#dirs + 1] = normal
        local maxR = math.min(40, math.max(size.X, size.Y, size.Z) * 1.5)
        local r = 0.25
        while r <= maxR do
            for _, d in ipairs(dirs) do
                if free(boxCF + d * r) then
                    local lo, hi = 0, r
                    for _ = 1, 8 do local mid = (lo + hi) / 2; if free(boxCF + d * mid) then hi = mid else lo = mid end end
                    return boxCF + d * (hi + 0.01), "temas"
                end
            end
            r = r + 0.25
        end
        return boxCF, "dolu"
    end
    GENV.SPRB_ItemFitPP = function(nm, pcf, normal, exclude)
        local ib = GENV.SPRB_ItemBox(nm)
        if not ib or not GENV.SPRB_ITEMLOCK then return pcf, "kapali" end
        local nb, st = GENV.SPRB_ItemFit(pcf * ib.off, ib.size, normal, exclude)
        return nb * ib.off:Inverse(), st
    end
end

-- ===== GERCEK yerlestirme =====
-- PLACER'da RF yolu Workspace.<oyuncu>.<Arac>.RF (Karakter altinda); biz Backpack altindan cagirinca sunucu kabul etmiyordu.
local function ensure(name)
    local t, ch = findTool(name), LP.Character
    if t and ch and t.Parent ~= ch then pcall(function() t.Parent = ch end) end
    return t
end
local TOOLS = {"BuildingTool", "ScalingTool", "PropertiesTool", "DeleteTool", "PaintingTool", "BindTool", "TrowelTool"}
-- ilk seferde tek tek ele alinir; ayni karakterde sonrakiler tek seferde (INF v2'deki birak-al gibi)
GENV.SPRB_TOOLCH = nil
GENV.SPRB_TOOLUP = function()
    local ch = LP.Character
    if ch and GENV.SPRB_TOOLCH == ch then
        equip("BuildingTool")
        for _, tn in ipairs(TOOLS) do ensure(tn) end
        task.wait(0.03)
        local ok = findTool("BuildingTool") ~= nil
        for _, tn in ipairs(TOOLS) do local t = findTool(tn); if t and t.Parent ~= ch then ok = false end end
        if ok then return end
    end
    for _, tn in ipairs(TOOLS) do equip(tn) end
    GENV.SPRB_TOOLCH = ch
end
pcall(function() if setsimulationradius then setsimulationradius(1e6, 1e6) end end)
pcall(function() if sethiddenproperty then sethiddenproperty(LP, "SimulationRadius", 1e6); sethiddenproperty(LP, "MaximumSimulationRadius", 1e6) end end)
local activeHold
local infActive = false   -- INF su an uretiyor: is zaman asimi sayaci bu surede durur/yenilenir (INF v2 gibi)
local infSeeds = {}   -- INF'in biraktigi uretim (seed) bloklari; yerlestirme bozulursa temizlenir
local autoInfEnsure   -- otomatik INF (envanter yetmezse blok uretir); govdesi INF bloklarindan sonra atanir
local infForScale     -- olcek sunucuda reddedilince ZORLA INF uretir (Value gercek kapasite degil); govdesi asagida
-- ===== KONULAN BLOK TAKIBI: is bittikten sonra da izlenir; elle Anchored acilinca donup donmedigi kaydedilir =====
local placed, nPlaced, nStay, nBack, nFall = {}, 0, 0, 0, 0
local trackedBy = {}   -- model -> takip kaydi
local function saveList()
    do return end   -- blok basina dosya yazilmiyor (log cok buyuyordu); yerine MANUEL OZET satiri
    pcall(function()
        if not writefile then return end
        local out = {"no | blok | hedef | durum | ayarlar | mesafe | A2ms | sahne-ping"}
        for i, e in ipairs(placed) do
            out[#out + 1] = string.format("#%d | %s | %.1f/%.1f/%.1f | %s | %s | %s | %s | %s", i, e.name, e.target.X, e.target.Y, e.target.Z,
                e.state, e.set or "?", e.dist and string.format("%.0f", e.dist) or "?", e.a2 and string.format("%.0f", e.a2) or "?",
                e.ping and string.format("%.0f", e.ping) or "?")
        end
        out[#out + 1] = string.format("TOPLAM %d | manuel kontrol: yerinde %d | SAHNEYE DONDU %d | kaydi/dustu %d", nPlaced, nStay, nBack, nFall)
        writefile("SPRB_placer_bloklar.txt", table.concat(out, "\n"))
    end)
end
local function track(model, part, target, job)
    if GENV.SPRB_ONPLACED then pcall(GENV.SPRB_ONPLACED, model, job) end
    local old = trackedBy[model]
    if old then   -- TASI/BOYUT ile yeniden islenen blok: yeni kayit acma, hedefi guncelle, takibe devam
        old.target = target.Position; old.paused = false; old.a2 = job.a2; old.trace = job.trace or old.trace
        if old.mark then pcall(function() old.mark:Destroy() end) old.mark = nil end
        return
    end
    nPlaced = nPlaced + 1
    local e = {name = model.Name, target = target.Position, state = "kondu (sabit)", set = job.set, dist = job.dist, a2 = job.a2, ping = job.ping, back = 0, trace = job.trace or {}}
    placed[#placed + 1] = e
    trackedBy[model] = e
    local no = #placed
    local checking = false
    local c1, c2
    c1 = part:GetPropertyChangedSignal("Anchored"):Connect(function()
        if part.Anchored or checking or e.paused then return end
        checking = true
        task.spawn(function()
            local t0, maxD, maxY = os.clock(), 0, -math.huge
            while os.clock() - t0 < 1.2 and part.Parent do
                local d = (part.Position - e.target).Magnitude
                if d > maxD then maxD = d end
                if part.Position.Y > maxY then maxY = part.Position.Y end
                task.wait(0.03)
            end
            local now
            if maxY > e.target.Y + 100 then now = "SAHNEYE DONDU"; nBack = nBack + 1; e.back = e.back + 1
            elseif maxD > 3 then now = string.format("kaydi/dustu %.1f stud", maxD); nFall = nFall + 1; e.back = e.back + 1
            else now = "yerinde (manuel acildi)"; nStay = nStay + 1 end
            -- bir kez donen blok listede hep isaretli kalir (sonraki acmada yerinde gorunse bile)
            e.state = e.back > 0 and string.format("!!! SORUNLU (%d kez) son: %s", e.back, now) or now
            -- tek ozet satiri: kontroller bitince (1.5 sn sessizlik) yazilir
            if now == "SAHNEYE DONDU" then GENV.SPRB_MDON = (GENV.SPRB_MDON or 0) + 1; local dl = GENV.SPRB_MDONL or {}; GENV.SPRB_MDONL = dl; if #dl < 40 then dl[#dl + 1] = "#" .. no .. " " .. e.name end
            elseif now == "yerinde (manuel acildi)" then GENV.SPRB_MYER = (GENV.SPRB_MYER or 0) + 1
            else GENV.SPRB_MKAY = (GENV.SPRB_MKAY or 0) + 1 end
            GENV.SPRB_MLAST = os.clock()
            if not GENV.SPRB_MPEND then
                GENV.SPRB_MPEND = true
                task.spawn(function()
                    while os.clock() - GENV.SPRB_MLAST < 1.5 do task.wait(0.3) end
                    local d0, y0, k0 = GENV.SPRB_MDON or 0, GENV.SPRB_MYER or 0, GENV.SPRB_MKAY or 0
                    log(string.format("MANUEL OZET | kontrol %d | DONEN (sahneye) %d | KAYAN/DUSEN %d | yerinde %d%s", d0 + y0 + k0, d0, k0, y0,
                        d0 > 0 and (" | donenler: " .. table.concat(GENV.SPRB_MDONL or {}, " ")) or ""))
                    GENV.SPRB_MDON, GENV.SPRB_MYER, GENV.SPRB_MKAY, GENV.SPRB_MDONL, GENV.SPRB_MPEND = 0, 0, 0, {}, nil
                end)
            end
            checking = false
        end)
    end)
    c2 = model.AncestryChanged:Connect(function()
        if not model.Parent then e.state = e.state .. " / silindi"; saveList(); pcall(function() c1:Disconnect() c2:Disconnect() end) end
    end)
    table.insert(conns, c1); table.insert(conns, c2)
    saveList()
end
local function stopHoldAll() if activeHold then pcall(function() activeHold:Disconnect() end) activeHold = nil end end
local function materialize(job)
    local zone, target, nm = job.zone, job.worldCF, job.name
    local stageLocal = CFrame.new(0, STAGE_Y, 0)
    local stagePos = zone.CFrame:ToWorldSpace(stageLocal).Position
    job.trace = {}
    local ch = LP.Character
    local carrier, servo, pp
    local MAXAX = Vector3.new(251.799, 2047.9, 298.999)   -- senin build dosyasindaki tek-blok max boyutu
    if job.newSize then
        job.newSize = Vector3.new(math.min(job.newSize.X, MAXAX.X), math.min(job.newSize.Y, MAXAX.Y), math.min(job.newSize.Z, MAXAX.Z))
    end
    log(string.format("IS BASLADI | %s hedef %.1f/%.1f/%.1f servo_kalsin=%s yazim=%s", nm, target.X, target.Y, target.Z, tostring(job.keepServo), ({"BLOK","SERVO","IKISI"})[writeMode]))
    pcall(function()
        local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if r then local d = r.Position - target.Position; job.dist = math.sqrt(d.X*d.X + d.Z*d.Z); log(string.format("  karakter-hedef yatay mesafe: %.0f stud%s", job.dist, nearMode and " | YAKIN modu ACIK" or "")) end
    end)
    log(string.format("  ayarlar: hiz=%s dogrula=%s tutma=%s servoCC=%s ccGecikme=%s yakin=%s yazim=%s snap=%s",
        fast and "HIZLI" or "NORMAL", tostring(verify), holdEach and "HER KARE" or "TEK", servoCC and "KAPAT" or "DOKUNMA",
        tostring(ccDelay), tostring(nearMode), ({"BLOK", "SERVO", "IKISI"})[writeMode], tostring(snap)))
    log("  ayarlar+: bekleme=" .. QW_NAMES[queueWait] .. " silmeOncesi=" .. LW_NAMES[lockWait])
    job.set = string.format("hiz=%s dogrula=%s tutma=%s scc=%s ccg=%s yakin=%s yazim=%s bekle=%s silme=%s", fast and "H" or "N", verify and "A" or "K",
        holdEach and "HER" or "TEK", servoCC and "K" or "D", ccDelay and "A" or "K", nearMode and "A" or "K", ({"BLOK", "SERVO", "IKISI"})[writeMode],
        QW_NAMES[queueWait], LW_NAMES[lockWait])
    job.ping = pingSec() * 1000
    local okA, whyA = allowed(zone, target.Position)
    if not okA then log("RED | " .. whyA) return false end

    local function cleanup()
        local drf = rfOf("DeleteTool")
        local list = {}
        if servo then list[#list + 1] = servo end
        if carrier and not job.existing then list[#list + 1] = carrier end   -- TASI/BOYUT: kullanicinin blogu asla silinmez
        for _, m in ipairs(list) do
            if m and m.Parent and drf then pcall(function() drf:InvokeServer(m) end) task.wait(0.05) end
        end
    end
    local homeCF
    local function chDist()
        local c = LP.Character; local r = c and c:FindFirstChild("HumanoidRootPart")
        if not r then return nil end
        local d = r.Position - target.Position
        return math.sqrt(d.X * d.X + d.Z * d.Z), r
    end
    local function restoreHome()
        if homeCF then local _, r = chDist(); if r then pcall(function() r.AssemblyLinearVelocity = Vector3.zero; r.CFrame = homeCF end) end homeCF = nil end
    end
    job.restore = restoreHome
    local hold
    local function stopHold() if hold then pcall(function() hold:Disconnect() end) hold = nil end end
    local function fail(msg) stopHold(); restoreHome(); log("HATA: " .. msg); GENV.SPRB_ST.err = msg; GENV.SPRB_ST.errT = os.clock(); cleanup(); if job.existing and trackedBy[job.existing] then trackedBy[job.existing].paused = false end; return false end
    local function call(label, f)
        local ok, a, b = pcall(f)
        log(string.format("  %s -> %s %s", label, ok and "ok" or "HATA", tostring(ok and (a ~= nil and a or "") or a)))
        return ok, a
    end
    -- olcek uygula; sunucu reddederse (blok yetmedi) INF uret ve bir kez daha dene
    local function scaleTo(sRF, obj, pp2, targetSize, cf, label)
        ensure("ScalingTool")
        call(string.format("ScalingTool%s %.2f/%.2f/%.2f", label, targetSize.X, targetSize.Y, targetSize.Z), function() return sRF:InvokeServer(obj, targetSize, cf) end)
        local okS = waitFor(function() return (pp2.Size - targetSize).Magnitude < 0.05 end, WAIT_STATE)
        if not okS and infForScale then
            local bv = blockSize(obj.Name); local bvol = bv.X * bv.Y * bv.Z; if bvol <= 0 then bvol = 8 end
            local needSlots = math.ceil((targetSize.X * targetSize.Y * targetSize.Z) / bvol)
            log(string.format("  olcek tutmadi -> INF (%s icin %d slot) deniyor", obj.Name, needSlots))
            infForScale(obj.Name, needSlots)
            ensure("ScalingTool")
            call(string.format("ScalingTool%s (INF sonrasi) %.2f/%.2f/%.2f", label, targetSize.X, targetSize.Y, targetSize.Z), function() return sRF:InvokeServer(obj, targetSize, cf) end)
            okS = waitFor(function() return (pp2.Size - targetSize).Magnitude < 0.05 end, WAIT_STATE)
        end
        return okS
    end

    local function snapLog(label)
        pcall(function()
            local sp = servo and servo.Parent and ppart(servo)
            local function st(m, q)
                if not (m and m.Parent and q) then return "yok" end
                return string.format("%.1f/%.1f/%.1f anchor=%s cc=%s", q.Position.X, q.Position.Y, q.Position.Z, tostring(q.Anchored), tostring(q.CanCollide))
            end
            local d = (sp and pp) and (sp.Position - pp.Position).Magnitude
            local line = string.format("  [%s] blok %s | servo %s%s", label, st(carrier, pp), st(servo, sp), d and string.format(" | blok-servo %.2f", d) or "")
            log(line)
            job.trace[#job.trace + 1] = line
        end)
    end
    local servoOff = CFrame.new()   -- blok -> servo goreli konum (sahnede olculur)
    local function moveParts()
        local list = {}
        if writeMode ~= 2 then list[#list + 1] = {pp, target} end
        if writeMode ~= 1 and servo and servo.Parent then local sp = ppart(servo); if sp then list[#list + 1] = {sp, target * servoOff} end end
        if #list == 0 then list[1] = {pp, target} end
        return list
    end
    local function applyTarget(quiet)
        for _, e in ipairs(moveParts()) do
            local q, cfq = e[1], e[2]
            pcall(function()
                if quiet then q.AssemblyLinearVelocity = Vector3.zero; q.AssemblyAngularVelocity = Vector3.zero
                else q.Velocity = Vector3.zero; q.AssemblyLinearVelocity = Vector3.zero end
                q.CFrame = cfq
            end)
        end
    end
    local function connLog(label)
        pcall(function()
            local function kids(m)
                local t = {}
                for _, d in ipairs(m:GetDescendants()) do t[#t + 1] = d.ClassName .. ":" .. d.Name end
                return t
            end
            local sp = servo and servo.Parent and ppart(servo)
            log(string.format("  [%s] BAGLANTI | blok icerik %d: %s", label, #carrier:GetDescendants(), table.concat(kids(carrier), ",")))
            if servo and servo.Parent then log(string.format("  [%s] BAGLANTI | servo icerik %d: %s", label, #servo:GetDescendants(), table.concat(kids(servo), ","))) end
            local joints = {}
            for _, m in ipairs({carrier, servo}) do
                if m and m.Parent then
                    for _, d in ipairs(m:GetDescendants()) do
                        if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") or d:IsA("Attachment") then
                            local function side(n)
                                local ok, v = pcall(function() return d["Part" .. n] end)
                                if ok and v then return v.Parent.Name .. "." .. v.Name end
                                ok, v = pcall(function() return d["Attachment" .. n] end)
                                if ok and v and v.Parent then return "att@" .. v.Parent.Parent.Name .. "." .. v.Parent.Name end
                                return "-"
                            end
                            joints[#joints + 1] = string.format("%s %s (%s <-> %s)", d.ClassName, d.Name, side(0), side(1))
                        end
                    end
                end
            end
            log(string.format("  [%s] BAGLANTI | eklemler %d: %s", label, #joints, table.concat(joints, " ; ")))
            local con = pp:GetConnectedParts(true)
            local names = {}
            for _, q in ipairs(con) do names[#names + 1] = (q.Parent and q.Parent.Name or "?") .. "." .. q.Name end
            log(string.format("  [%s] BAGLANTI | birlesik parca %d: %s | blok kok=%s servo kok=%s", label, #con, table.concat(names, ","),
                tostring(pp.AssemblyRootPart == pp), tostring(sp and sp.AssemblyRootPart == pp)))
            local near = 0
            for _, m in ipairs(blocksRoot():GetChildren()) do local pv = pivotPos(m); if pv and (pv - stagePos).Magnitude < 3 then near = near + 1 end end
            log(string.format("  [%s] BAGLANTI | sahne noktasindaki model sayisi %d", label, near))
        end)
    end
    if not toolsReady then GENV.SPRB_TOOLUP(); toolsReady = true end   -- Trowel en sonda elde kalir
    for _, tn in ipairs(TOOLS) do ensure(tn) end  -- hepsi Karakter altina
    do
        local bt = findTool("BuildingTool")
        log("araclar ele alindi (Trowel elde) | BuildingTool ebeveyn: " .. (bt and bt.Parent and bt.Parent.Name or "yok"))
    end

    local bRF, pRF, dRF = rfOf("BuildingTool"), rfOf("PropertiesTool", "SetPropertieRF"), rfOf("DeleteTool")
    log("RF yollari: " .. (bRF and bRF:GetFullName() or "yok"))
    local qrf = RepS:FindFirstChild("InputLocalScript") and RepS.InputLocalScript:FindFirstChild("QueueBlocksRequest")
    if not (bRF and pRF and dRF and qrf) then return fail("arac/remote eksik (Building/Properties/Delete/Queue)") end
    local SCN = "Servo"
    if GENV.SPRB_Avail("Servo") < 1 then local p = GENV.SPRB_POOL({[nm] = true})[1]; if p and p.free > 0 then SCN = p.name end end   -- Servo yetmezse Motor/teker
    local have, haveS = ownedOf(nm), ownedOf(SCN)
    -- NOT: klon/yerlestirmede ON-INF kaldirildi. Olcek reddedilirse scaleTo zaten o an (blok konduktan sonra,
    -- dogru zamanda) ZORLA INF uretip tekrar deniyor; boylece buyuk boyutta INF iki kez calisip sayaci bogmuyor.
    if not job.existing and have < 1 then return fail(nm .. " envanterde yok (" .. have .. ")") end
    if haveS < 1 then return fail("tasiyici (Servo/Motor/teker) envanterde yok") end

    if job.existing then
        -- TASI / BOYUT: kayittaki dongu -> TrowelTool Move ile blogu sahne noktasina (arsa ici) cek,
        -- (BOYUT ise) orada ScalingTool ile olcekle, sonra asagidaki Servo dongusuyle hedefe goturulur.
        carrier = job.existing
        do local te = trackedBy[carrier]; if te then te.paused = true; if te.mark then pcall(function() te.mark:Destroy() end) te.mark = nil end end end
        job.carrier = carrier
        if job._group then pcall(function() carrier:SetAttribute("SPRBPiece", job._group) end) end
        pp = ppart(carrier)
        if not (carrier.Parent and pp) then return fail("secilen blok artik yok") end
        local tRF = rfOf("TrowelTool", "OperationRF")
        if not tRF then return fail("TrowelTool.OperationRF yok") end
        local stageCF = CFrame.new(stagePos)
        log(string.format("  %s: blok %.1f/%.1f/%.1f -> sahneye cekiliyor", job.newSize and "BOYUT" or "TASI", pp.Position.X, pp.Position.Y, pp.Position.Z))
        ensure("TrowelTool")
        call("TrowelTool Move -> sahne", function() return tRF:InvokeServer({carrier}, pp.CFrame, stageCF, "Move") end)
        local atStage = waitFor(function() return (pp.Position - stagePos).Magnitude < 3 end, WAIT_BLOCK)
        if not atStage then return fail("blok sahneye gelmedi (Trowel Move kabul edilmedi)") end
        if job.newSize then
            if autoInfEnsure and not job._inf then autoInfEnsure(carrier.Name, job.newSize, pp.Size) end   -- OTOMATIK: buyutme icin eksik blogu INF uretir
            local sRF = rfOf("ScalingTool")
            if not sRF then return fail("ScalingTool yok") end
            local okS = scaleTo(sRF, carrier, pp, job.newSize, stageCF, "")
            log("  boyut " .. (okS and "UYGULANDI" or string.format("DEGISMEDI (su an %.2f/%.2f/%.2f)", pp.Size.X, pp.Size.Y, pp.Size.Z)))
        end
    else
    -- 1) blok sahne noktasina
    ensure("BuildingTool")
    call("BuildingTool " .. nm, function() return bRF:InvokeServer(nm, have, zone, stageLocal, true) end)
    carrier = waitBlockAt(nm, stagePos, WAIT_BLOCK)
    if not carrier and #infSeeds > 0 then
        -- KURTARMA: INF sonrasi sunucu yeni blok kabul etmiyorsa INF uretim bloklarini sil, bir kez daha dene
        log(string.format("  blok gelmedi -> INF uretim bloklari siliniyor (%d), yerlestirme tekrar denenecek", #infSeeds))
        local drf2 = rfOf("DeleteTool")
        for _, sb in ipairs(infSeeds) do
            if sb and sb.Parent and drf2 then pcall(function() drf2:InvokeServer(sb) end); task.wait(0.05) end
        end
        infSeeds = {}
        task.wait(0.5)
        ensure("BuildingTool")
        call("BuildingTool " .. nm .. " (tekrar)", function() return bRF:InvokeServer(nm, have, zone, stageLocal, true) end)
        carrier = waitBlockAt(nm, stagePos, WAIT_BLOCK)
    end
    job.carrier = carrier
    if not carrier then return fail(nm .. " sahne noktasinda gorunmedi") end
    if not waitFor(function() return carrier:FindFirstChild("PPart") ~= nil end, 2) then return fail(nm .. " geldi ama PPart yuklenmedi") end
    if job._group then pcall(function() carrier:SetAttribute("SPRBPiece", job._group) end) end
    pp = ppart(carrier)
    if job.newSize and (pp.Size - job.newSize).Magnitude > 0.01 then
        local sRF = rfOf("ScalingTool")
        if sRF then
            local okS = scaleTo(sRF, carrier, pp, job.newSize, CFrame.new(stagePos), " (klon)")
            log("  klon boyutu " .. (okS and "UYGULANDI" or "DEGISMEDI"))
            -- boyut INF den sonra da tutmadiysa 2x2x2 kucuk blogu hedefe koyma, iptal et
            if not okS then return fail(string.format("klon boyutu uygulanmadi (%s: INF den sonra da yetmedi, Value %d)", nm, ownedOf(nm))) end
        end
    end
    if job.color and pp.Color ~= job.color then
        local cRF = rfOf("PaintingTool")
        if cRF then ensure("PaintingTool"); call("PaintingTool (klon rengi)", function() return cRF:InvokeServer({{carrier, job.color}}) end) end   -- otobuild bicimi: liste icinde {blok, renk}
    end
    end
    -- 2) ayni noktaya Servo (5. arguman false)
    ensure("BuildingTool")
    call("BuildingTool Servo", function() return bRF:InvokeServer(SCN, haveS, zone, stageLocal, false) end)
    servo = waitBlockAt(SCN, stagePos, WAIT_BLOCK, carrier)
    if not servo then
        -- PLACER de ayni seyi yapiyor: Servo istegi bos donerse (~%9) istegi bir kez daha gonderir
        log("Servo gelmedi, istek tekrarlaniyor (PLACER gibi)")
        ensure("BuildingTool")
        call("BuildingTool Servo (tekrar)", function() return bRF:InvokeServer(SCN, haveS, zone, stageLocal, false) end)
        servo = waitBlockAt(SCN, stagePos, WAIT_BLOCK, carrier)
    end
    if not servo then return fail("Servo sahnede gorunmedi") end
    log("blok + servo sahnede (icice)")
    job.carrier, job.servo = carrier, servo
    GENV.SPRB_HIDECAR({servo}, pRF)
    if servoHide then pcall(function()
        for _, d in ipairs(servo:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = 1 end end
    end) end
    pcall(function()
        local sp = ppart(servo)
        if sp then servoOff = pp.CFrame:ToObjectSpace(sp.CFrame) end
        log(string.format("  blok->servo ofset: %.2f/%.2f/%.2f", servoOff.X, servoOff.Y, servoOff.Z))
    end)
    snapLog("sahne")
    connLog("sahne")
    if nearMode then
        local d1, root = chDist()
        if d1 and d1 > NEAR_DIST and root then
            homeCF = root.CFrame
            local dir = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z).Unit
            local to = Vector3.new(target.X, root.Position.Y, target.Z) - dir * (NEAR_DIST - 5)
            pcall(function() root.AssemblyLinearVelocity = Vector3.zero; root.CFrame = CFrame.new(to, to + dir) end)
            log(string.format("  karakter yaklastirildi: %.0f -> ~%d stud", d1, NEAR_DIST - 5))
            task.wait(0.15)
        end
    end

    -- PLACER sirasi: CanCollide kapat, Anchored degistir, CFrame yaz
    if ccServer then ensure("PropertiesTool"); call("Collision (kapat, sunucu)", function() return pRF:InvokeServer("Collision", {carrier}) end)
    else pcall(function() pp.CanCollide = false end) end
    if servoCC then pcall(function()
        local sp = ppart(servo)
        log("  servo CanCollide (once): " .. tostring(sp and sp.CanCollide))
        for _, d in ipairs(servo:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide = false end end
        if sp then sp.CanCollide = false end
        log("  servo CanCollide (sonra): " .. tostring(sp and sp.CanCollide))
    end) else log("  servo CanCollide: dokunulmadi (" .. tostring(ppart(servo) and ppart(servo).CanCollide) .. ")") end
    local tCollOff, tArrive = os.clock(), nil
    ensure("PropertiesTool")
    call("Anchored #1", function() return pRF:InvokeServer("Anchored", {carrier}) end)
    local freed = waitFor(function() return pp.Anchored == false end, WAIT_STATE)
    log("blok serbest: " .. tostring(freed))
    snapLog("Anchored#1 sonrasi")
    local function writeCF()
        applyTarget(false)
    end
    -- Blok serbestken yercekimiyle dusmesin: her karede hedefe sabitle (onceki surumde ~0.5 stud yere gomuluyor,
    -- sonra Anchored acilinca cakisma cozumu blogu firlatiyordu)
    writeCF()
    tArrive = os.clock()
    log(string.format("  CanCollide=%s (blok tasinirken) | kapatildiktan %.2f sn sonra hedefe yazildi", tostring(pp.CanCollide), tArrive - tCollOff))
    if holdEach then
        hold = RunS.Heartbeat:Connect(function()
            applyTarget(true)
        end)
        activeHold = hold
    end
    snapLog("hedefe yazildi")
    task.wait(fast and 0.05 or 0.1)

    -- 5) QueueBlocksRequest (9 elemanli giris; bos yerler nil)
    -- onceki calisan surum: tek QueueBlocksRequest + bekleme. Ag sahibi sadece LOGLANIR (bloga mudahale etmez).
    do local en = {{[1] = servo, [5] = ch, [6] = true, [7] = false, [8] = true, [9] = false}}; pcall(function() qrf:FireServer(en) end) end
    log("  QueueBlocksRequest gonderildi")
    writeCF()
    do local qw = queueWaitSec(); log(string.format("  bekleme Queue->Anchored#2: %.2f sn (ping %.0f ms)", qw, pingSec() * 1000)); task.wait(qw) end
    writeCF()
    snapLog("Queue sonrasi")
    if isnetworkowner then local ok, v = pcall(isnetworkowner, pp); log("  ag sahibi (bilgi): " .. tostring(ok and v)) end

    -- 6) tekrar Anchored -> sabit
    ensure("PropertiesTool")
    local tA2 = os.clock()
    call("Anchored #2", function() return pRF:InvokeServer("Anchored", {carrier}) end)
    job.a2 = (os.clock() - tA2) * 1000
    job.trace[#job.trace + 1] = string.format("  Anchored #2 cevabi %.0f ms", job.a2)
    log(string.format("  Anchored #2 sunucu cevabi: %.0f ms (ping %.0f ms)%s", (os.clock() - tA2) * 1000, pingSec() * 1000, (os.clock() - tA2) > 0.4 and " <<< YAVAS" or ""))
    local anch = waitFor(function() return pp.Anchored == true end, WAIT_STATE)
    task.wait(lockWait == 2 and 0.5 or 0.15)
    stopHold()
    restoreHome()
    log("blok sabit: " .. tostring(anch))
    snapLog("Anchored#2 sonrasi")
    connLog("Anchored#2 sonrasi")

    -- 7) Servo sil (ya da birak)
    local gone = true
    if job.keepServo then
        log("Servo birakildi (keepServo)")
    else
        ensure("DeleteTool")
        call("DeleteTool Servo", function() return dRF:InvokeServer(servo) end)
        gone = waitFor(function() return not servo.Parent end, 2)
        log("servo silindi: " .. tostring(gone))
        snapLog("servo silindi")
    end
    if ccDelay then local rest = 1.0 - (os.clock() - (tArrive or os.clock())); if rest > 0 then task.wait(rest) end end  -- PLACER gibi: varistan ~1.0 sn sonra kati
    if ccServer then ensure("PropertiesTool"); call("Collision (ac, sunucu)", function() return pRF:InvokeServer("Collision", {carrier}) end)
    else pcall(function() pp.CanCollide = true end) end
    snapLog("CanCollide acildi")
    log(string.format("  CanCollide ACILDI: hedefe varistan %.2f sn sonra (toplam kapali %.2f sn)", os.clock() - (tArrive or tCollOff), os.clock() - tCollOff))

    -- DOGRULAMA: Anchored'i kisaca ac, SUNUCUNUN gercek konumuna bak. Hedef sadece bizde kaldiysa blok sahneye (y~1180) doner.
    if verify and anch and not job.keepServo then
        ensure("PropertiesTool")
        call("Anchored dogrulama (ac)", function() return pRF:InvokeServer("Anchored", {carrier}) end)
        waitFor(function() return pp.Anchored == false end, 1.5)
        local t0, bad, maxDy = os.clock(), false, 0
        while os.clock() - t0 < 0.3 do
            local pc = pivotPos(carrier)
            if pc then
                maxDy = math.max(maxDy, math.abs(pc.Y - target.Position.Y))
                if maxDy > 3 then bad = true break end
            end
            task.wait(0.03)
        end
        if bad then
            log(string.format("DOGRULAMA BASARISIZ: blok sahneye dondu (dy %.1f) -> silinip yeniden denenecek", maxDy))
            if not job.existing then
                ensure("DeleteTool")
                call("DeleteTool blok", function() return dRF:InvokeServer(carrier) end)
            end
            return "retry"
        end
        -- sunucu konumu dogru: hedefe sabitleyip tekrar kilitle
        hold = RunS.Heartbeat:Connect(function()
            applyTarget(true)
        end)
        activeHold = hold
        ensure("PropertiesTool")
        call("Anchored dogrulama (kapat)", function() return pRF:InvokeServer("Anchored", {carrier}) end)
        waitFor(function() return pp.Anchored == true end, WAIT_STATE)
        task.wait(0.15)
        stopHold()
        anch = pp.Anchored == true
        log("dogrulama tamam: sunucu konumu dogru (maks dy " .. string.format("%.2f", maxDy) .. ")")
    end

    if not (carrier.Parent and pp.Parent) then
        log("KAYIP | blok tasinirken silinmis -> yeniden konacak")
        return "retry"
    end
    local pf = pivotPos(carrier)
    local ps = servo.Parent and pivotPos(servo)
    log(string.format("IS BITTI | blok %.1f/%.1f/%.1f (hedefe %.2f)%s", pf.X, pf.Y, pf.Z, (pf - target.Position).Magnitude,
        ps and string.format(" | servo %.2f uzakta", (ps - pf).Magnitude) or ""))
    local okFin = anch and gone and (pf - target.Position).Magnitude < 1.5
    if okFin then pcall(track, carrier, pp, target, job) end
    return okFin
end

local SPLIT_MAX = Vector3.new(250, 2047.9, 250)   -- LOGDAN: sunucu X ekseninde 247 kabul etti, Z ekseninde 269 ve 292 reddetti -> X ve Z ikisi de 250 (Y 2047.9)
-- en az parca: normal / X kenari Y'ye / Z kenari Y'ye. donus: parca sayisi, yon
GENV.SPRB_NPIECE = function(z)
    local function n(x, y, w) return math.max(1, math.ceil(x / SPLIT_MAX.X)) * math.max(1, math.ceil(y / SPLIT_MAX.Y)) * math.max(1, math.ceil(w / SPLIT_MAX.Z)) end
    local a, w = n(z.X, z.Y, z.Z), nil
    if a > 1 and GENV.SPRB_SPD.lay then
        local bx, bz = n(z.Y, z.X, z.Z), n(z.X, z.Z, z.Y)
        -- LAYBAD: sunucunun reddettigi en kucuk genislik; ondan dar yan yatik parca hala kullanilir
        local lim = GENV.SPRB_LAYBAD or 1e9
        local function wd(p, q) return math.max(p / math.ceil(p / SPLIT_MAX.X), q / math.ceil(q / SPLIT_MAX.Z)) end
        if bx < a and wd(z.Y, z.Z) < lim then a, w = bx, "x" end
        if bz < a and wd(z.X, z.Y) < lim then a, w = bz, "z" end
    end
    return a, w
end
local function splitTiles(job)
    local sz = job.newSize
    if not sz then return nil end
    if sz.X <= SPLIT_MAX.X and sz.Y <= SPLIT_MAX.Y and sz.Z <= SPLIT_MAX.Z then return nil end
    local rot, rotW = nil, nil
    if GENV.SPRB_SPD.lay then
        local _, w = GENV.SPRB_NPIECE(sz)
        rotW = w
        -- uzun kenar blogun Y eksenine gelir (sinir 2047.9): dis olcu ayni kalir, blok donmus durur
        if w == "x" then rot = CFrame.Angles(0, 0, math.pi / 2); sz = Vector3.new(sz.Y, sz.X, sz.Z)
        elseif w == "z" then rot = CFrame.Angles(math.pi / 2, 0, 0); sz = Vector3.new(sz.X, sz.Z, sz.Y) end
    end
    local nx = math.max(1, math.ceil(sz.X / SPLIT_MAX.X))
    local ny = math.max(1, math.ceil(sz.Y / SPLIT_MAX.Y))
    local nz = math.max(1, math.ceil(sz.Z / SPLIT_MAX.Z))
    local px, py, pz = sz.X / nx, sz.Y / ny, sz.Z / nz
    local piece = Vector3.new(px, py, pz)
    local base = rot and job.worldCF * rot or job.worldCF
    local col = job.color
    if not col and job.existing and job.existing.Parent then local pp = job.existing:FindFirstChild("PPart"); if pp then col = pp.Color end end
    local gid = "G" .. tostring(math.floor(os.clock() * 1000)) .. "_" .. tostring(math.random(1000, 9999))
    local tiles = {}
    for ix = 0, nx - 1 do
        for iy = 0, ny - 1 do
            for iz = 0, nz - 1 do
                local off = Vector3.new((ix - (nx - 1) / 2) * px, (iy - (ny - 1) / 2) * py, (iz - (nz - 1) / 2) * pz)
                local t = {name = job.name, worldCF = base * CFrame.new(off), zone = job.zone, keepServo = job.keepServo, newSize = piece, _piece = true, _group = gid}
                if #tiles == 0 and job.existing then t.existing = job.existing else t.color = col end
                tiles[#tiles + 1] = t
            end
        end
    end
    for i, t in ipairs(tiles) do t._idx = i; t._n = #tiles; t._unlay = rot and {cf = t.worldCF * rot:Inverse(), sz = rotW == "x" and Vector3.new(piece.Y, piece.X, piece.Z) or Vector3.new(piece.X, piece.Z, piece.Y)} or nil end
    for i, t in ipairs(tiles) do t._inf = job._inf; t._oldR = job._oldR; t._um = job._um; t._ug = job._ug; if i == 1 then t._u0 = job._u0 end end
    if job._oldR then job._oldR.n = job._oldR.n + #tiles - 1 end
    if rot then log("YAN YATIRMA | uzun kenar yukseklik eksenine alindi, parca " .. #tiles) end
    log(string.format("PARCA BOLME | %s: istenen %.0f/%.0f/%.0f (max %.0f/%.0f/%.0f) -> %d parca (%dx%dx%d), her parca %.1f/%.1f/%.1f",
        job.name, sz.X, sz.Y, sz.Z, SPLIT_MAX.X, SPLIT_MAX.Y, SPLIT_MAX.Z, #tiles, nx, ny, nz, px, py, pz))
    notify(GENV.SPRB_T("n_split", job.name, #tiles))
    return tiles
end
GENV.SPRB_IsReg = function(n) return n:sub(-5) == "Block" end
-- ===== HIZ AYARLARI + KALAN SURE =====
;(function()
    local E = {}
    GENV.SPRB_ETA = E
    -- alanlar: batch tur boyu | lim havadaki istek | del kare basina Servo silme | bg carpisma arka planda | tog blok+Servo birlikte | qb+qp Queue bekleme | lw sabitleme sonrasi | mv v2 tasima (1 tek, 2 dortlu, 3 dizili) | gr dama grubu | cc v2 tasimada carpisma kapali | sl servosuz tasima | lay buyuk parcayi yan yatir
    GENV.SPRB_SPDPRE = {
        {batch = 100, lim = 40, del = 1, bg = false, tog = false, qb = 0.8, qp = 0.006, lw = 0.15, mv = 1, gr = 2, cc = true, sl = false, lay = false, gp = 1},
        {batch = 100, lim = 40, del = 10, bg = true, tog = false, qb = 0.8, qp = 0.006, lw = 0.15, mv = 3, gr = 2, cc = true, sl = true, lay = true, gp = 48},
        {batch = 200, lim = 40, del = 10, bg = true, tog = true, qb = 0.8, qp = 0.006, lw = 0.15, mv = 3, gr = 2, cc = true, sl = true, lay = true, gp = 48},
        {batch = 200, lim = 60, del = 20, bg = true, tog = true, qb = 0.6, qp = 0.0045, lw = 0.1, mv = 3, gr = 1, cc = true, sl = true, lay = true, gp = 48},
    }
    GENV.SPRB_SPDN = {"Guvenli", "Dengeli", "Hizli", "Cok hizli", "Ozel"}
    GENV.SPRB_SPDI = 2
    GENV.SPRB_SPD = GENV.SPRB_SPDPRE[2]
    GENV.SPRB_SPDSTAT = {}
    GENV.SPRB_CAR0, GENV.SPRB_CARFIX = nil, nil
    local function pauseSum() return (E.pause or 0) + (E.pauseAt and os.clock() - E.pauseAt or 0) end
    local function now() return os.clock() - pauseSum() end
    local function rem()
        local BG = GENV.SPRB_BOXGEN
        return #queue + (E.turn or 0) + (BG and math.max(0, BG.total - BG.nextI) or 0)
    end
    E.start = function()
        E.t0, E.d0, E.f0, E.pts, E.pause, E.pauseAt, E.turn, E.first, E.v2 = os.clock(), doneCount, failCount, {}, 0, nil, nil, nil, nil
        E.bN, E.bT, E.fl, E.item = 0, 0, 0, nil
    end
    E.wait = function(on)   -- envanter / yeniden dogma beklemesi: sure donar
        if on and not E.pauseAt then E.pauseAt = os.clock()
        elseif not on and E.pauseAt then E.pause = (E.pause or 0) + os.clock() - E.pauseAt; E.pauseAt = nil end
    end
    E.turnStart = function(n, name)
        if not E.pts then E.start() end
        if #E.pts == 0 then E.pts[1] = {now(), doneCount} end
        E.turn = n; E.item = name or E.item
    end
    local function rate()
        local p = E.pts
        if not p or #p < 2 then return nil end
        local dt, dn = p[#p][1] - p[1][1], p[#p][2] - p[1][2]
        return (dt > 0 and dn > 0) and dn / dt or nil
    end
    E.turnEnd = function(nFail, batch)
        if not (E.pts and #E.pts > 0) then return end
        E.turn = nil
        local a = E.pts[#E.pts]
        local b = {now(), doneCount}
        E.pts[#E.pts + 1] = b
        while #E.pts > (batch and 6 or 21) do table.remove(E.pts, 1) end   -- son 5 tur (tek-tek modda son 20 is)
        if batch then E.bN = E.bN + b[2] - a[2]; E.bT = E.bT + b[1] - a[1]; E.fl = E.fl + (nFail or 0) end
        local r = rate()
        if r and not E.first and rem() > 0 then E.first = {el = now() - E.t0, left = rem() / r, n = rem(), pause = pauseSum(), done = doneCount} end
    end
    E.fmt = function(s)
        s = math.max(1, math.floor(s + 0.5))
        if s < 60 then return s .. GENV.SPRB_L(" sn", " s", " s") end
        if s < 3600 then return string.format(GENV.SPRB_L("%d dk %02d sn", "%d min %02d s", "%d min %02d s"), math.floor(s / 60), s % 60) end
        return string.format(GENV.SPRB_L("%d sa %02d dk", "%d h %02d min", "%d h %02d min"), math.floor(s / 3600), math.floor(s % 3600 / 60))
    end
    -- donus: yazi, oran (0..1); tek is ise nil
    E.text = function()
        if not E.pts then return nil end
        local left = rem()
        local done = math.max(0, doneCount - (E.d0 or doneCount))
        local tot = done + left
        if tot <= 1 then return nil end
        if E.pauseAt and not E.v2 then return string.format(GENV.SPRB_L(" %d/%d \u{2022} bekliyor", " %d/%d \u{2022} waiting", " %d/%d \u{2022} esperando"), done, tot), done / tot end
        local r, eta = rate(), nil
        local v = E.v2
        if v then
            local rD = (v.stage == "dup" and v.k >= 1) and v.k / math.max(0.1, os.clock() - v.t0) or E.rDup
            local rM = (v.stage == "move" and v.k >= 1) and v.k / math.max(0.1, os.clock() - v.t0) or E.rMove
            local rest = math.max(0, left - v.n)
            local rr = v.more and rD and rM and 1 / (1 / rD + 1 / rM) or r or E.lastR
            if rD and rM and (rest == 0 or rr) then
                eta = (v.stage == "dup" and (v.n - v.k) / rD + v.n / rM or math.max(0, v.n - v.k) / rM) + (rest > 0 and rest / rr or 0)
            end
            local nm = v.stage == "dup" and GENV.SPRB_L("\u{00E7}o\u{011F}alt", "copying", "copiando") or GENV.SPRB_L("ta\u{015F}\u{0131}", "moving", "moviendo")
            return string.format(" INF v2 %s %d/%d \u{2022} %s", nm, v.k, v.n, eta and string.format(GENV.SPRB_L("kalan %s", "%s left", "faltan %s"), E.fmt(eta)) or GENV.SPRB_L("hesaplan\u{0131}yor", "estimating", "calculando")), v.k / math.max(1, v.n)
        end
        if not r then return string.format(GENV.SPRB_L(" %d/%d \u{2022} hesaplan\u{0131}yor", " %d/%d \u{2022} estimating", " %d/%d \u{2022} calculando"), done, tot), done / tot end
        eta = left / r - (now() - E.pts[#E.pts][1])
        return string.format(GENV.SPRB_L(" %d/%d \u{2022} %s/sn \u{2022} kalan %s", " %d/%d \u{2022} %s/s \u{2022} %s left", " %d/%d \u{2022} %s/s \u{2022} faltan %s"), done, tot, r >= 10 and tostring(math.floor(r + 0.5)) or string.format("%.1f", r), E.fmt(eta)), done / tot
    end
    E.saveStat = function()
        pcall(function() writefile("SPRB_Placer_hiz.txt", game:GetService("HttpService"):JSONEncode({i = GENV.SPRB_SPDI, ozel = GENV.SPRB_SPDPRE[5], stat = GENV.SPRB_SPDSTAT, car = GENV.SPRB_CAR, g48 = true})) end)
    end
    E.finish = function()
        if not E.pts then return end
        E.wait(false)
        local done = doneCount - E.d0
        E.lastR = rate() or E.lastR
        if E.bT > 0 and E.bN >= 20 then
            local k = tostring(GENV.SPRB_SPDI)
            GENV.SPRB_SPDSTAT[k] = {r = math.floor(E.bN / E.bT * 10 + 0.5) / 10, n = E.bN, f = E.fl, item = E.item}
            log(string.format("HIZ OLCUM | ayar %s | %s | %d is, %.1f/sn, dusen %d", GENV.SPRB_SPDN[GENV.SPRB_SPDI], tostring(E.item), E.bN, E.bN / E.bT, E.fl))
            E.saveStat()
            if GENV.SPRB_SPDREF then pcall(GENV.SPRB_SPDREF) end
        end
        if E.first and #queue == 0 and done > 1 and not GENV.SPRB_HALT then
            local real = (os.clock() - E.t0 - (E.pause or 0)) - E.first.el
            log(string.format("SURE | %d is | ilk turdan sonra kalan tahmin %s, gercek %s | bekleme %.0f sn haric | toplam %.1f sn", done, E.fmt(E.first.left), E.fmt(real), E.pause or 0, os.clock() - E.t0))
        end
        E.pts = nil; E.v2 = nil; E.turn = nil
    end
    -- ayar uygula: i = 1..5; tbl verilirse Ozel
    GENV.SPRB_SPDSET = function(i, tbl)
        if tbl then GENV.SPRB_SPDPRE[5] = tbl; i = 5 end
        if i == 5 and not GENV.SPRB_SPDPRE[5] then
            local t = {}; for k, v in pairs(GENV.SPRB_SPD) do t[k] = v end
            GENV.SPRB_SPDPRE[5] = t
        end
        if type(GENV.SPRB_SPDPRE[i]) ~= "table" or type(GENV.SPRB_SPDPRE[i].batch) ~= "number" then log("AYAR HATA | hiz ayari " .. tostring(i) .. " bozuk, degismedi") return end
        GENV.SPRB_SPDI = i; GENV.SPRB_SPD = GENV.SPRB_SPDPRE[i]
        GENV.SPRB_BATCH = GENV.SPRB_SPD.batch; GENV.SPRB_ServoWarned = nil
        E.bN, E.bT, E.fl = 0, 0, 0   -- olcum yeni ayarla bastan
        if GENV.SPRB_BATCHREF then pcall(GENV.SPRB_BATCHREF) end
        if GENV.SPRB_SPDREF then pcall(GENV.SPRB_SPDREF) end
        local C = GENV.SPRB_SPD
        log(string.format("AYAR | hiz: %s | tur %d, istek %d, silme %d, arkaplan %s, birlikte %s, queue %.2f+%.4f, v2 tasima %d, dama %d, servo basina blok %d", GENV.SPRB_SPDN[i], C.batch, C.lim, C.del, tostring(C.bg), tostring(C.tog), C.qb, C.qp, C.mv, C.gr, C.gp or 1))        E.saveStat()
    end
    pcall(function()
        if not (isfile and isfile("SPRB_Placer_hiz.txt")) then return end
        local d = game:GetService("HttpService"):JSONDecode(readfile("SPRB_Placer_hiz.txt"))
        if type(d) ~= "table" then return end
        if type(d.stat) == "table" then GENV.SPRB_SPDSTAT = d.stat end
        if type(d.car) == "string" then GENV.SPRB_CAR0 = d.car; GENV.SPRB_CARFIX = d.cars == nil end   -- eski surumun kaydi (cars) sayilmaz
        if type(d.ozel) == "table" and type(d.ozel.batch) ~= "number" then d.ozel = nil; if d.i == 5 then d.i = 2 end end
        if type(d.ozel) == "table" then local t = {}; for k, v in pairs(GENV.SPRB_SPDPRE[2]) do t[k] = v; if type(d.ozel[k]) == type(v) then t[k] = d.ozel[k] end end; if not d.g48 and t.gp == 1 then t.gp = 48 end; GENV.SPRB_SPDPRE[5] = t end   -- eski kayit: bir kez 48'e gecer, sonra elle 1 yapilabilir
        if GENV.SPRB_SPDPRE[d.i] then GENV.SPRB_SPDI = d.i; GENV.SPRB_SPD = GENV.SPRB_SPDPRE[d.i] end
    end)
end)()
local function worker()
    if GENV.SPRB_UMARK then GENV.SPRB_UMARK() end
    if busy then return end
    busy = true; GENV.SPRB_WRUN = true; GENV.SPRB_WIDLE = nil
    GENV.SPRB_SERVOSTOP = nil
    GENV.SPRB_REQTRY = nil
    GENV.SPRB_HALT = nil
    GENV.SPRB_V2SKIP = {}   -- bu calismada v2 denenip olmayan esyalar (tekrar denenmez)
    GENV.SPRB_ZEROT = nil
    GENV.SPRB_NOTE = nil
    GENV.SPRB_ETA.start()
    local function alive()
        local h = hum()
        return h and h.Health > 0 and findTool("BuildingTool") ~= nil
    end
    -- bitince geri verilecek arac: baslarken elde olan (SPRB araclari disinda)
    do
        local ch = LP.Character
        local skip = {}
        for _, tn in ipairs(TOOLS) do skip[tn] = true end
        GENV.SPRB_HAND = nil
        if ch then for _, t in ipairs(ch:GetChildren()) do if t:IsA("Tool") and not skip[t.Name] then GENV.SPRB_HAND = t break end end end
    end
    task.spawn(function()
        local turNo = 0
        while #queue > 0 do
            if GENV.SPRB_SURLK and not GENV.SPRB_HALT then   -- YAPIYI SUR kontrol aliyor (1-2 sn)
                GENV.SPRB_ETA.wait(true); GENV.SPRB_WIDLE = true
                while GENV.SPRB_SURLK and not GENV.SPRB_HALT do task.wait(0.03) end
                GENV.SPRB_WIDLE = nil; GENV.SPRB_ETA.wait(false)
            end
            if GENV.SPRB_HALT then break end
            if GENV.SPRB_BOXGEN and not GENV.SPRB_BOXGEN.allQueued and #queue < 500 and GENV.SPRB_BoxFill then GENV.SPRB_BoxFill(2000); if GENV.SPRB_UMARK then GENV.SPRB_UMARK() end end
            if GENV.SPRB_SERVOSTOP and (GENV.SPRB_REQTRY or 0) < 4 then   -- sunucu cevap vermedi: bekle, sahneyi temizle, kendisi devam etsin
                GENV.SPRB_REQTRY = (GENV.SPRB_REQTRY or 0) + 1
                local tw = os.clock()
                GENV.SPRB_ETA.wait(true)
                while (os.clock() - tw < 3 or (GENV.SPRB_LAG.on and os.clock() - tw < 20)) and not GENV.SPRB_HALT do
                    GENV.SPRB_NOTE = string.format(GENV.SPRB_L(" Sunucu cevap vermiyor, tekrar denenecek (%d/4)", " Server not answering, retrying (%d/4)", " El servidor no responde, reintentando (%d/4)"), GENV.SPRB_REQTRY)
                    task.wait(0.1)
                end
                GENV.SPRB_NOTE = nil
                GENV.SPRB_ETA.wait(false)
                if GENV.SPRB_HALT then break end
                local okC, kC = pcall(GENV.SPRB_STAGECLEAN)
                log(string.format("DEVAM | sunucu cevap vermemisti, %.1f sn beklendi, sahneden %s artik silindi, tekrar deneniyor (%d/4)", os.clock() - tw, tostring(okC and kC or "?"), GENV.SPRB_REQTRY))
                GENV.SPRB_SERVOSTOP = nil
            end
            if GENV.SPRB_SERVOSTOP then log(string.format("KUYRUK DURDU (blok/Servo gelmiyor) | bekleyen %d is (tekrar tikla / yapiya bas: devam)", #queue)) break end
            if not alive() then
                log(string.format("OLUM / ARAC YOK: bekleniyor (kalan %d is)", #queue))
                local tw = os.clock()
                GENV.SPRB_ETA.wait(true)
                while not alive() and os.clock() - tw < 30 and not GENV.SPRB_HALT do task.wait(0.5) end
                GENV.SPRB_ETA.wait(false)
                if not alive() then log("OLUM: 30 sn'de araclar gelmedi, kuyruk bekletildi (tekrar tikla: devam)") break end
                task.wait(1); toolsReady = false
                for _, tn in ipairs(TOOLS) do pcall(equip, tn) end
                log(string.format("DEVAM: yeniden dogdun, kalan %d is", #queue))
            end
            -- INF v2 EN BASTA (otobuild gibi): esya konmadan once cogalt, kopyalari hedeflere tasi
            if GENV.SPRB_V2First then
                local okV, eV = pcall(GENV.SPRB_V2First, queue)
                if not okV then log("INF v2 HATA: " .. tostring(eV)); GENV.SPRB_NOTE = nil end
                if GENV.SPRB_HALT then break end
                if #queue == 0 and GENV.SPRB_BOXGEN and not GENV.SPRB_BOXGEN.allQueued then GENV.SPRB_BoxFill(2000) end
                if #queue == 0 then break end
                if not alive() then continue end
            end
            local job = table.remove(queue, 1)
            -- ayni blok icin daha yeni bir is siradaysa eskisi yapilmaz (ust uste iki boyut birbirini bozuyordu)
            local function stale()
                if not job.existing then return false end
                for _, q in ipairs(queue) do if q.existing == job.existing then
                    if job.ghost then pcall(function() job.ghost:Destroy() end) end
                    q._oldR = q._oldR or job._oldR
                    log("AYNI BLOK | yeni boyut/konum geldi, eski is atlandi: " .. job.name)
                    return true
                end end
                return false
            end
            if stale() then continue end
            if not job._piece then
                local tiles = splitTiles(job)
                if not job._inf and not job._recSt and job.newSize and GENV.SPRB_IsReg(job.name) and infForScale and (tiles or #queue == 0) then
                    local bv = blockSize(job.name); local v0 = bv.X * bv.Y * bv.Z; if v0 <= 0 then v0 = 8 end
                    local tot = 0
                    for _, t in ipairs(tiles or {job}) do tot = tot + math.ceil(t.newSize.X * t.newSize.Y * t.newSize.Z / v0) end
                    local free = GENV.SPRB_Avail(job.name)
                    if free < tot then
                        -- ONCE araclar, SONRA INF: arac yeniden ele alininca sunucu envanteri bastan sayiyor, cogalan kayboluyor
                        if not toolsReady then GENV.SPRB_TOOLUP(); toolsReady = true end
                        log(string.format("INF TEK SEFER | %s: %d parca toplam %d slot, eldeki bos %d", job.name, tiles and #tiles or 1, tot, free))
                        job._infd = true
                        GENV.SPRB_ETA.wait(true); infForScale(job.name, tot - math.max(0, free)); GENV.SPRB_ETA.wait(false)
                    end
                    job._inf = true
                    for _, t in ipairs(tiles or {}) do t._inf = true; t._infd = job._infd end
                    if GENV.SPRB_HALT then break end
                    if stale() then continue end
                end
                if tiles then
                    if job.ghost then pcall(function() job.ghost:Destroy() end) end
                    for i = #tiles, 2, -1 do table.insert(queue, 1, tiles[i]) end
                    job = tiles[1]
                end
            end
            -- OLDUGU YERDE BOYUT (tek istek); olmazsa asagidaki eski yol
            if job.existing and job.newSize and not job._noinp and GENV.SPRB_SPD.sl and job.existing.Parent and GENV.SPRB_TRW.inside(job) then   -- arsa disinda sunucu reddediyor: hic denenmez
                job._noinp = true
                GENV.SPRB_ETA.turnStart(1, job.name)
                local okI, rI = pcall(GENV.SPRB_TRW.inplace, job)
                if not okI then log("BOYUT YERINDE HATA: " .. tostring(rI)) end
                if okI and rI then
                    doneCount += 1; if job._recSt then job._recSt.done += 1 end
                    if job.ghost then pcall(function() job.ghost:Destroy() end) end
                    if GENV.SPRB_UADD then GENV.SPRB_UADD(job) end
                    GENV.SPRB_OLDOK(job)
                    GENV.SPRB_ETA.turnEnd(0, false)
                    continue
                end
            end
            -- TOPLU MOD: diger arac gibi N blok tek turda (tek Anchored + tek QueueBlocksRequest)
            local bn = GENV.SPRB_BATCH or 0
            if job._recSt and not job.existing then bn = math.max(bn, 100) end   -- hazir yapi: tur en az 100 (tek tek koyma yok)
            local s0 = GENV.SPRB_SRVLESS(job)   -- Servo istemeyen is: tur Servo sayisiyla sinirlanmaz
            if bn > 1 and GENV.SPRB_ServoFree and not s0 then
                local gm = GENV.SPRB_GR.max(job)   -- bir tasiyicinin goturdugu blok
                local free, own, used = GENV.SPRB_ServoFree(job.name)
                if free * gm < math.min(bn, #queue + 1, own * gm) and turNo > 0 then   -- onceki turun Servo silme cevaplari yoldaysa en fazla 1 sn bekle
                    local tf = os.clock()
                    while free * gm < math.min(bn, #queue + 1, own * gm) and os.clock() - tf < 1 and not GENV.SPRB_HALT do task.wait(0.05); free, own, used = GENV.SPRB_ServoFree(job.name) end
                end
                if free * gm < bn then
                    if not GENV.SPRB_ServoWarned then
                        GENV.SPRB_ServoWarned = true
                        log(string.format("TOPLU: tasiyici yetmiyor (sahip %d, kullanimda %d, bos %d) -> tur %d ile sinirlandi. Daha buyuk tur icin daha cok Motor/Servo/teker lazim.", own, used, free, math.max(1, free * gm)))
                        notify(string.format(GENV.SPRB_L("Ta\u{015F}\u{0131}y\u{0131}c\u{0131} %d, tur %d blok", "Carriers %d, round of %d blocks", "Portadores %d, ronda de %d bloques"), free, math.max(1, free * gm)))
                    end
                    bn = math.max(1, free * gm)
                end
            end
            if job._recSt and not s0 and GENV.SPRB_H.calis(job, math.max(GENV.SPRB_BATCH or 0, 100), alive) then turNo = turNo + 1; if GENV.SPRB_HALT then break end continue end
            local bn0 = bn
            if s0 and bn > 1 and job.existing and not job.newSize then bn = math.max(bn, 1000) end   -- arsa ici tasima tasiyici istemez: secim tek turda
            if GENV.SPRB_INVREF and ownedOf(job.name) <= 1 and not job._single and not GENV.SPRB_IsReg(job.name) then job._one = true end   -- 1'lik esya: tur 1 kisilik olur (tek-tek moda dusmez)
            if bn > 1 and GENV.SPRB_Batch and not job._single and (#queue > 0 or (s0 and not job.existing) or job._unlay or ownedOf("Servo") < 1 or GENV.SPRB_CAR ~= "Servo") and not (queue[1] and queue[1]._single) then   -- tek is ise kanitlanmis tek-tek yol
                local list = {job}
                local later = {}
                if job._recSt and not job.existing then list = GENV.SPRB_SEC(queue, job, bn, splitTiles) end
                while not (job._recSt and not job.existing) and #list < bn and #queue > 0 and (#list < bn0 or (queue[1].existing and not queue[1].newSize)) and not queue[1]._single and GENV.SPRB_SRVLESS(queue[1]) == s0 do
                    local nx = table.remove(queue, 1)
                    if nx.existing then   -- ayni blok bu turda zaten var: sonraki tura
                        local dup = false
                        for _, j in ipairs(list) do if j.existing == nx.existing then dup = true break end end
                        if dup then table.insert(queue, 1, nx) break end
                    end
                    if not nx._piece then
                        local t2 = splitTiles(nx)
                        if t2 then
                            if nx.ghost then pcall(function() nx.ghost:Destroy() end) end
                            for i = #t2, 2, -1 do table.insert(queue, 1, t2[i]) end
                            nx = t2[1]
                        end
                    end
                    list[#list + 1] = nx
                end
                for i = #later, 1, -1 do table.insert(queue, 1, later[i]) end
                -- ENVANTER KURALI: kullanilabilir < gereken -> tazele; INF yapilamayan esyada tur eldeki kadar kuculur, kalan sonraki tura
                do
                    local need = {}
                    if not s0 and (GENV.SPRB_ServoFree(job.name)) < 1 then local p1 = GENV.SPRB_POOL({[job.name] = true})[1]; if p1 then need[p1.name] = math.max(need[p1.name] or 0, 1) end end
                    for _, j in ipairs(list) do if not j.existing then need[j.name] = (need[j.name] or 0) + 1 end end
                    local av = GENV.SPRB_InvEnsure(need)
                    local keep, back, cnt = {}, {}, {}
                    for _, j in ipairs(list) do
                        local ok2 = true
                        if not j.existing and not GENV.SPRB_IsReg(j.name) then
                            cnt[j.name] = (cnt[j.name] or 0) + 1
                            if cnt[j.name] > math.max(0, av[j.name] or 0) then ok2 = false end   -- tur eldeki kadar (8'er 8'er); ZORLA deneme yok
                        end
                        if ok2 then keep[#keep + 1] = j else back[#back + 1] = j end
                    end
                    if #back > 0 then
                        for i = #back, 1, -1 do table.insert(queue, 1, back[i]) end
                        log(string.format("  ENVANTER: %d is yetmedigi icin sonraki tura kaldi", #back))
                    end
                    list = keep
                end
                if #list == 0 then
                    GENV.SPRB_ZEROT = GENV.SPRB_ZEROT or os.clock()
                    if os.clock() - GENV.SPRB_ZEROT > 150 then   -- 150 sn (son istek bittikten sonra sayilir) hic envanter yok: tek-tek'e dusme, kuyrugu beklet
                        log(string.format("ENVANTER BITTI | %s: 150 sn'dir kullanilabilir 0 -> kuyruk bekletildi (kalan %d). Envanter gelince tekrar tikla.", tostring(queue[1] and queue[1].name), #queue))
                        notify(GENV.SPRB_L("Envanter bitti: ", "Out of blocks: ", "Inventario agotado: ") .. tostring(queue[1] and queue[1].name))
                        GENV.SPRB_ZEROT = nil
                        break
                    end
                    -- bekleme: arac ac-kapa yapmadan izle; envanter gelince hemen, gelmezse 5 sn'de bir tazele
                    do
                        local qn, tw = queue[1] and queue[1].name, os.clock()
                        GENV.SPRB_ETA.wait(true)
                        repeat
                            GENV.SPRB_NOTE = string.format(GENV.SPRB_L(" Envanter bekleniyor: %d/150 sn", " Waiting for inventory: %d/150 s", " Esperando inventario: %d/150 s"), math.floor(os.clock() - GENV.SPRB_ZEROT))
                            task.wait(0.25)
                        until GENV.SPRB_HALT or not qn or GENV.SPRB_Avail(qn) > 0 or os.clock() - tw > 5
                        GENV.SPRB_NOTE = nil
                        GENV.SPRB_ETA.wait(false)
                    end
                    continue
                end
                GENV.SPRB_ZEROT = nil
                GENV.SPRB_ST.cur = true; GENV.SPRB_ST.batch = #list; GENV.SPRB_ST.idx = 1; GENV.SPRB_ST.n = 1
                turNo = turNo + 1
                GENV.SPRB_ETA.turnStart(#list, list[1].name)
                local okL, failL, finB = {}, {}, false
                GENV.SPRB_LATER = nil
                local thB = task.spawn(function()
                    local okc, a, b = pcall(GENV.SPRB_Batch, list)
                    if okc then okL, failL = a or {}, b or {} else log("TOPLU HATA(pcall): " .. tostring(a)); failL = list; GENV.SPRB_LATER = nil end
                    finB = true
                end)
                GENV.SPRB_CURTH = thB
                local tb = os.clock()
                while not finB and os.clock() - tb < 30 + 3 * #list do
                    if GENV.SPRB_HALT then break end
                    if infActive then tb = os.clock() end
                    task.wait(#list <= 5 and 0.03 or 0.1)
                end
                GENV.SPRB_CURTH = nil
                if GENV.SPRB_HALT then pcall(task.cancel, thB); stopHoldAll(); break end
                if not finB then
                    pcall(task.cancel, thB); stopHoldAll()
                    log("TOPLU ZAMAN ASIMI: tur iptal, isler tek tek tekrar denenecek")
                    local drf = rfOf("DeleteTool")
                    for _, j in ipairs(list) do
                        if j.servo and j.servo.Parent and drf then pcall(function() drf:InvokeServer(j.servo) end) end
                        for _, m in ipairs(j.ex or {}) do if m.Parent and drf then task.spawn(function() pcall(function() drf:InvokeServer(m) end) end) end end
                        if j.carrier and j.carrier.Parent and not j.existing and drf then pcall(function() drf:InvokeServer(j.carrier) end) end
                    end
                    okL, failL = {}, list; GENV.SPRB_LATER = nil
                end
                if #okL > 0 then GENV.SPRB_REQTRY = nil end
                do local lt = GENV.SPRB_LATER or {}; GENV.SPRB_LATER = nil; for i = #lt, 1, -1 do table.insert(queue, 1, lt[i]) end end   -- tasiyici yetmeyenler: dustu sayilmaz
                local okSet = {}
                for _, j in ipairs(okL) do okSet[j] = true; doneCount += 1; if GENV.SPRB_UADD then GENV.SPRB_UADD(j) end GENV.SPRB_OLDOK(j); if j._recSt then j._recSt.done += 1 end; if j.ghost then pcall(function() j.ghost:Destroy() end) end end
                local seen = {}
                local keepBatch = (not alive()) or GENV.SPRB_SERVOSTOP   -- olum / blok gelmiyor: dusenler tek-tek'e gecmez, oldugu gibi basa
                if keepBatch and #failL > 0 then log(string.format("  %d is kuyruga geri kondu (olum / blok gelmiyor), sayilmadi", #failL))
                elseif #failL > 0 then log(string.format("  %d dusen is sonraki TOPLU tura kondu (hazir yapi blogu 4, digeri 2 kez duserse tek-tek)", #failL)) end
                for i = #failL, 1, -1 do
                    local j = failL[i]
                    if not okSet[j] and not seen[j] then
                        seen[j] = true
                        if j._unlay and j._sfail then   -- yan yatik olcek reddedildi: duz haline don, yeniden bol
                            local some = false   -- ayni turda yatik oturan varsa sorun sekil degil, blok sayisi
                            for _, o in ipairs(okL) do if o._unlay then some = true break end end
                            if not some then GENV.SPRB_LAYBAD = math.min(GENV.SPRB_LAYBAD or 1e9, math.max(j.newSize.X, j.newSize.Z)) end
                            log(string.format("YAN YATIRMA | sunucu reddetti -> %.0f ve daha genis parcalar artik yatirilmaz, normal bolme", GENV.SPRB_LAYBAD or 0))
                            j.worldCF, j.newSize, j._unlay, j._piece, j._sfail, j._bfail = j._unlay.cf, j._unlay.sz, nil, nil, nil, nil
                        end
                        if j._notw and not j._twonce then j._twonce = true; j._bfail = nil end   -- Trowel oturtamadi: Servo ile toplu turda bir sans daha
                        if j._renew then j._renew = nil; j._bfail = nil; j._ans = nil; j._single = nil   -- yeni blok olarak bir sonraki toplu tura
                        elseif keepBatch then j._single = nil
                        elseif j._recSt then j._ds = (j._ds or 0) + 1; j._git = nil; j._single = j._ds >= 4 and true or nil   -- hazir yapi: 4 kez toplu dener, sonra tek tek
                        elseif j._bfail then j._single = true   -- ikinci kez dustu: tek-tek
                        else j._bfail = true; j._single = nil end   -- ilk dusus: bir sonraki TOPLU tura
                        j.carrier = nil; j.servo = nil; j.bad = nil
                        table.insert(queue, 1, j)
                    end
                end
                GENV.SPRB_ST.batch = nil
                GENV.SPRB_ETA.turnEnd(keepBatch and 0 or #failL, true)
                if list[1] and list[1]._recSt and #queue > 0 and not GENV.SPRB_HALT and alive() then GENV.SPRB_ToolCycle(); GENV.SPRB_ACK = (GENV.SPRB_ACK or 0) + 1 else task.wait(0.05) end   -- her tasimadan sonra envanter tazelenir
                continue
            end
            GENV.SPRB_ETA.turnStart(1, job.name)
            GENV.SPRB_ST.cur = true; GENV.SPRB_ST.idx = job._idx or 1; GENV.SPRB_ST.n = job._n or 1
            if not job.existing then
                local av = GENV.SPRB_InvEnsure({[job.name] = 1, Servo = 1})
                if job._one then log(string.format("  1'LIK ESYA | %s: kullanilabilir %d", job.name, av[job.name] or 0)) end
            end
            local ok, res, fin = nil, nil, false
            local th = task.spawn(function() ok, res = pcall(materialize, job); fin = true end)
            GENV.SPRB_CURTH = th
            local t0 = os.clock()
            while not fin and os.clock() - t0 < 60 do
                if GENV.SPRB_HALT then pcall(task.cancel, th); stopHoldAll(); break end
                if infActive then t0 = os.clock() end   -- INF calisirken zaman asimi sayaci yenilenir
                task.wait(0.1)
            end
            if not fin then
                pcall(task.cancel, th); stopHoldAll(); ok, res = true, false
                if job.restore then pcall(job.restore) end
                local drf = rfOf("DeleteTool")
                local list = {}
                if job.servo then list[#list + 1] = job.servo end
                if job.carrier and not job.existing then list[#list + 1] = job.carrier end
                for _, m in ipairs(list) do
                    if m and m.Parent and drf then pcall(function() drf:InvokeServer(m) end) task.wait(0.05) end
                end
                log("ZAMAN ASIMI: is 60 sn'de bitmedi, iptal edildi, kalan blok/servo silindi (kuyruk devam eder)")
                GENV.SPRB_ST.err = "zaman asimi (60 sn)"; GENV.SPRB_ST.errT = os.clock()
            end
            GENV.SPRB_CURTH = nil
            if GENV.SPRB_HALT then break end
            if not (ok and res) and not alive() then
                log("  olum sirasinda dustu -> kuyruga geri (sayilmadi)")
                job.carrier = nil; job.servo = nil
                table.insert(queue, 1, job)
                continue
            end
            if ok and res == "retry" then
                job.tries = (job.tries or 0) + 1
                if job.tries <= 3 then
                    log("YENIDEN DENEME " .. job.tries .. "/3")
                    table.insert(queue, 1, job)
                    job.ghost = job.ghost  -- ghost kalsin
                    continue
                end
                failCount += 1; if job._recSt then job._recSt.fail += 1 end; log("3 denemede de sunucu konumu tutmadi, vazgecildi")
            elseif ok and res then doneCount += 1; if GENV.SPRB_UADD then GENV.SPRB_UADD(job) end GENV.SPRB_OLDOK(job); if job._recSt then job._recSt.done += 1; if job.carrier and job.carrier.Parent and GENV.SPRB_CCOff then GENV.SPRB_CCOff({job.carrier}) end end
            else failCount += 1; if job._recSt then job._recSt.fail += 1 end; if not ok then log("HATA(pcall): " .. tostring(res)) end end
            if job.ghost then job.ghost:Destroy() end
            GENV.SPRB_ETA.turnEnd(0, false)
            task.wait(fast and 0.02 or 0.05)
        end
        pcall(GENV.SPRB_ETA.finish)
        GENV.SPRB_FIN = os.clock()
        busy = false; GENV.SPRB_WRUN = nil
        GENV.SPRB_NOTE = nil
        GENV.SPRB_ST.cur = false
        toolsReady = false
        if GENV.SPRB_BOXGEN and GENV.SPRB_BOXGEN.allQueued and #queue == 0 then
            log(string.format("KUTU BITTI | %d blok", GENV.SPRB_BOXGEN.total))
            notify(GENV.SPRB_L("KUTU bitti: ", "BOX done: ", "CAJA lista: ") .. GENV.SPRB_BOXGEN.total)
            GENV.SPRB_BOXGEN = nil
        end
        -- yapi bitti bildirimi
        local rs = GENV.SPRB_RECST
        if rs and not rs.said and (rs.done + rs.fail >= rs.total or #queue == 0) then
            rs.said = true
            local miss = rs.total - rs.done
            log(string.format("YAPI BITTI | %s | %d/%d kuruldu, eksik %d | %.1f sn", rs.name, rs.done, rs.total, miss, os.clock() - rs.t0))
            if GENV.SPRB_TESTEND then pcall(GENV.SPRB_TESTEND, rs) end
            if GENV.SPRB_ENV then pcall(GENV.SPRB_ENV.ozet, rs) end
            if GENV.SPRB_CCOnAll then pcall(GENV.SPRB_CCOnAll, "yapi bitti") end
            notify(string.format(GENV.SPRB_L("Yap\u{0131} bitti: %d/%d, eksik %d", "Build done: %d/%d, missing %d", "Construcci\u{00F3}n lista: %d/%d, faltan %d"), rs.done, rs.total, miss))
        end
        -- bitince: SPRB araclari cantaya, baslarken eldeki arac geri
        pcall(function()
            local ch, bp = LP.Character, LP:FindFirstChild("Backpack")
            if ch and bp then for _, tn in ipairs(TOOLS) do local t = ch:FindFirstChild(tn); if t then t.Parent = bp end end end
            local back = GENV.SPRB_HAND
            if back and back.Parent and hum() then hum():EquipTool(back)
            elseif not clickMode and tool and tool.Parent and hum() then hum():EquipTool(tool) end
        end)
        log("araclar birakildi (canta), eldeki arac geri verildi")
        GENV.SPRB_FIN = nil
    end)
end

-- ===== TOPLU TUR (diger aracin yontemi): bloklar ve servolar tek tek konur, sonra HEPSI tek Anchored + tek QueueBlocksRequest ile hedefe =====
-- Basarisiz olan isler worker tarafindan tek-tek moda (_single) geri konur.
GENV.SPRB_BATCH = GENV.SPRB_SPD.batch
-- ===== TASIYICI HAVUZU: blogu arsa disina goturen esyalar. "@mix" = calisanlarin hepsi ayni turda; ya da tek esya adi =====
GENV.SPRB_CAR = (GENV.SPRB_CAR0 and GENV.SPRB_CAR0:sub(1, 1) ~= "@") and GENV.SPRB_CARFIX and GENV.SPRB_CAR0 or "@mix"
GENV.SPRB_CTR = {}       -- test sonuclari: ad -> {ok, v = konum, tried = {}}
GENV.SPRB_POOLBAD = {}   -- bu oturumda dusuren tasiyicilar
pcall(function()
    if isfile and isfile("SPRB_Placer_tasiyici.json") then
        local d = game:GetService("HttpService"):JSONDecode(readfile("SPRB_Placer_tasiyici.json"))
        if type(d) == "table" then for k, r in pairs(d) do if type(k) == "string" and type(r) == "table" then r.tried = type(r.tried) == "table" and r.tried or {}; GENV.SPRB_CTR[k] = r end end end
    end
end)
GENV.SPRB_VNAME = {orta = "ortada", x90 = "yan (X90)", z90 = "yatik (Z90)", x180 = "ters", kutu = "kutu ortasi", uc = "diger parca ortada", ic = "ic ice (once esya)", ic2 = "ic ice (once blok)", tum = "butun parcalara istek"}
-- tasiyicinin blok merkezine gore konumu
;(function()
    local cache = {}
    GENV.SPRB_COFF = function(nm, v)
        v = v or "orta"
        if v == "x90" then return CFrame.Angles(math.pi / 2, 0, 0) elseif v == "z90" then return CFrame.Angles(0, 0, math.pi / 2) elseif v == "x180" then return CFrame.Angles(math.pi, 0, 0) end
        if v ~= "kutu" and v ~= "uc" then return CFrame.new() end
        local k = nm .. "|" .. v
        if cache[k] then return cache[k] end
        local r = CFrame.new()
        if v == "kutu" then local ib = GENV.SPRB_ItemBox(nm); if ib then r = CFrame.new(-ib.off.Position) end
        else
            pcall(function()
                local tpl = RepS.BuildingParts:FindFirstChild(nm)
                local pp, far, fd = tpl.PPart, nil, 0.05
                for _, q in ipairs(tpl:GetDescendants()) do if q:IsA("BasePart") and q ~= pp then local dd = (q.Position - pp.Position).Magnitude; if dd > fd then far, fd = q, dd end end end
                if far then r = CFrame.new(-pp.CFrame:PointToObjectSpace(far.Position)) end
            end)
        end
        cache[k] = r
        return r
    end
end)()
GENV.SPRB_CARS = {"Servo", "Motor"}   -- once servo; 100'den azsa eksigi motor tamamlar
GENV.SPRB_CARN = function(nm)   -- elde, bos
    local o, u = tonumber(ownedOf(nm)) or 0, GENV.SPRB_UsedOf and tonumber(GENV.SPRB_UsedOf(nm)) or 0
    return o, math.max(0, o - u)
end
-- kullanilabilir tasiyicilar (cok olandan aza). ex: tasinan esyalarin adlari (kendini tasimasin)
GENV.SPRB_POOL = function(ex)
    local out, seen = {}, {}
    local function add(nm, v)
        if seen[nm] or GENV.SPRB_POOLBAD[nm] or (ex and ex[nm]) or v == "ic" or v == "ic2" or v == "tum" then return end
        seen[nm] = true
        local own, bos = GENV.SPRB_CARN(nm); if own < 1 then return end
        local ib = GENV.SPRB_ItemBox(nm)
        local big = ib and math.max(ib.size.X, ib.size.Y, ib.size.Z) or 4
        if big > 14 and GENV.SPRB_CAR == "@mix" then return end   -- cok buyuk esya sahneyi dagitir
        out[#out + 1] = {name = nm, v = v, own = own, free = bos, size = big}
    end
    add(ex and ex.Servo and "Motor" or "Servo")
    if GENV.SPRB_MIXR or (tonumber(ownedOf("Servo")) or 0) < 100 then for _, nm in ipairs(GENV.SPRB_CARS) do add(nm) end end
    if #out == 0 then seen = {}; GENV.SPRB_POOLBAD.Servo = nil; if not (ex and ex.Servo) then local own = ownedOf("Servo"); if own > 0 then out[1] = {name = "Servo", own = own, free = math.max(0, GENV.SPRB_Avail("Servo")), size = 4} end end end
    table.sort(out, function(a, b) if (a.name == "Servo") ~= (b.name == "Servo") then return a.name == "Servo" end if a.own ~= b.own then return a.own > b.own end return a.name < b.name end)
    return out
end
GENV.SPRB_ISCAR = function(nm)
    if nm == "Servo" then return true end
    local r = GENV.SPRB_CTR[nm]
    if r and (r.ok or next(r.tried)) then return r.ok == true and r.v ~= "tum" end
    return nm == "Motor" or nm == "FrontWheel" or nm == "BackWheel" or nm == "BoatMotor" or nm == "BackWheelMint" or nm == "FrontWheelMint"
end
GENV.SPRB_ServoFree = function(jobName)
    local f, o = 0, 0
    for _, p in ipairs(GENV.SPRB_POOL(jobName and {[jobName] = true} or nil)) do f = f + p.free; o = o + p.own end
    return f, o, o - f
end
-- Anchored: istenen duruma gecmeyenlere (kaybolan paket) yeniden istek; gecmis olana dokunulmaz (istek ac/kapa oldugu icin)
GENV.SPRB_ANCHOR = function(items, v, pRF2, wait1)   -- items = {{model, part}, ...}
    ensure("PropertiesTool")
    local function left() local l = {} for _, e in ipairs(items) do if e[1].Parent and e[2] and e[2].Parent and e[2].Anchored ~= v then l[#l + 1] = e[1] end end return l end
    for try = 1, 3 do
        local l = left()
        if #l == 0 then return true end
        if try > 1 then GENV.SPRB_ANCN = (GENV.SPRB_ANCN or 0) + 1; log(string.format("  SABITLEME | cevap geldi ama %d/%d blok %s -> sadece onlara tekrar istek", #l, #items, v and "sabitlenmedi" or "serbest kalmadi")) end
        local pend, t0 = 0, os.clock()
        for s0 = 1, #l, 50 do
            local part = {}
            for k = s0, math.min(s0 + 49, #l) do part[#part + 1] = l[k] end
            pend = pend + 1
            task.spawn(function() pcall(function() pRF2:InvokeServer("Anchored", part) end); pend = pend - 1 end)
            task.wait(0.01)
        end
        -- DUZELTME: istek ac/kapa; cevabi gelmeden ikincisi gonderilirse ikisi de islenir ve blok yine serbest kalir (400 TNT, 40 Mast boyle dustu)
        while #left() > 0 and pend > 0 and os.clock() - t0 < (GENV.SPRB_PIPE and 150 or 25) and not GENV.SPRB_HALT do task.wait(0.03) end
        if os.clock() - t0 > 2.5 then log(string.format("  SABITLEME | sunucu gec cevap verdi, %.1f sn beklendi (tekrar istek gonderilmedi)", os.clock() - t0)) end
        if GENV.SPRB_HALT then return #left() == 0 end
        if pend > 0 and #left() > 0 then log("  SABITLEME | cevap gelmedi") return false end
        if waitFor(function() return #left() == 0 end, math.min(wait1 or 1.5, 1.5)) then return true end
    end
    return #left() == 0
end
-- ===== SERVO BASINA COK BLOK: hedefte birbirine degen ayni bloklar tek grup; gruba 1 tasiyici =====
-- C.gp = grup boyu (1 = kapali). Bagli olup olmadigi sahnede GetConnectedParts ile olculur; bagli olmayan kendi tasiyicisini alir.
;(function()
    local G = {maxX = 230, maxZ = 270, maxY = 60}
    GENV.SPRB_GR = G
    local plain = {}   -- esya tek parca gibi mi (icinde eklem yok)
    local function isPlain(nm)
        if GENV.SPRB_IsReg(nm) then return true end
        if plain[nm] == nil then
            plain[nm] = false
            pcall(function()
                local t = RepS.BuildingParts:FindFirstChild(nm)
                if not t then return end
                for _, d in ipairs(t:GetDescendants()) do if d:IsA("Constraint") or d:IsA("Motor6D") then return end end
                plain[nm] = true
            end)
        end
        return plain[nm]
    end
    G.can = function(j) return not (j.existing or j.newSize or j._nog or j._one or GENV.SPRB_ISCAR(j.name)) and isPlain(j.name) end
    G.max = function(j) local g = GENV.SPRB_SPD.gp or 1; return (g > 1 and G.can(j)) and g or 1 end
    local function size(nm) local ib = GENV.SPRB_ItemBox(nm); return ib and ib.size or blockSize(nm) end
    -- hucre boyu: en az hucre; esitse en toplu sekil
    G.dims = function(ex, ey, ez, sz, g, mx, mz)
        local best, bc, bs
        for a = 1, math.min(ex, g) do
            if a > 1 and a * sz.X > mx then break end
            for c = 1, math.min(ez, math.floor(g / a)) do
                if c > 1 and c * sz.Z > mz then break end
                for b = 1, math.min(ey, math.floor(g / (a * c))) do
                    if b > 1 and b * sz.Y > G.maxY then break end
                    local cells, sp = math.ceil(ex / a) * math.ceil(ey / b) * math.ceil(ez / c), a + b + c
                    if not bc or cells < bc or (cells == bc and sp < bs) then best, bc, bs = {a, b, c}, cells, sp end
                end
            end
        end
        return best
    end
    -- donus: birimler (tek is ya da grup). grup: {list, ext = kutu}; uyelerde j._o = birim merkezine gore yer
    G.split = function(jobs, zone, g)
        local units, sets = {}, {}
        local mx, mz = math.min(G.maxX, zone.Size.X - 22), math.min(G.maxZ, zone.Size.Z - 29)
        for _, j in ipairs(jobs) do
            j.lead, j._o = nil, nil
            if not G.can(j) or GENV.SPRB_SRVLESS(j) then units[#units + 1] = {j}
            else
                local l, u = j.worldCF.LookVector, j.worldCF.UpVector
                local function r(x) return math.floor(x * 1000 + 0.5) + 0 end
                local k = table.concat({j.name, r(l.X), r(l.Y), r(l.Z), r(u.X), r(u.Y), r(u.Z)}, "|")
                local s = sets[k]
                if not s then s = {sz = size(j.name), lat = {}}; sets[k] = s; sets[#sets + 1] = s end
                local sz, put = s.sz, false
                for _, t in ipairs(s.lat) do
                    local o = t.o:PointToObjectSpace(j.worldCF.Position)
                    local x, y, z = o.X / sz.X, o.Y / sz.Y, o.Z / sz.Z
                    local ix, iy, iz = math.floor(x + 0.5), math.floor(y + 0.5), math.floor(z + 0.5)
                    if math.abs(x - ix) < 0.02 and math.abs(y - iy) < 0.02 and math.abs(z - iz) < 0.02 then t[#t + 1] = {j = j, x = ix, y = iy, z = iz}; put = true; break end
                end
                if not put then
                    if #s.lat < 8 then s.lat[#s.lat + 1] = {o = j.worldCF, {j = j, x = 0, y = 0, z = 0}} else units[#units + 1] = {j} end
                end
            end
        end
        for _, s in ipairs(sets) do for _, t in ipairs(s.lat) do
            local a0, a1, b0, b1, c0, c1 = 1e9, -1e9, 1e9, -1e9, 1e9, -1e9
            for _, e in ipairs(t) do a0 = math.min(a0, e.x); a1 = math.max(a1, e.x); b0 = math.min(b0, e.y); b1 = math.max(b1, e.y); c0 = math.min(c0, e.z); c1 = math.max(c1, e.z) end
            local d = G.dims(a1 - a0 + 1, b1 - b0 + 1, c1 - c0 + 1, s.sz, g, mx, mz)
            local cells, order = {}, {}
            for _, e in ipairs(t) do
                local k = math.floor((e.x - a0) / d[1]) .. "," .. math.floor((e.y - b0) / d[2]) .. "," .. math.floor((e.z - c0) / d[3])
                local q = cells[k]; if not q then q = {}; cells[k] = q; order[#order + 1] = q end
                q[#q + 1] = e
            end
            for _, q in ipairs(order) do
                local at = {}   -- ayni yere iki is gelirse ikincisi tek kalir
                for _, e in ipairs(q) do local k = e.x .. "," .. e.y .. "," .. e.z; if at[k] then units[#units + 1] = {e.j}; e.used = true else at[k] = e end end
                for _, e in ipairs(q) do if not e.used then   -- yuzden degen komsularla parca parca
                    local comp, i = {e}, 1
                    e.used = true
                    while comp[i] do
                        local f = comp[i]; i = i + 1
                        for _, v in ipairs({{1, 0, 0}, {-1, 0, 0}, {0, 1, 0}, {0, -1, 0}, {0, 0, 1}, {0, 0, -1}}) do
                            local h = at[(f.x + v[1]) .. "," .. (f.y + v[2]) .. "," .. (f.z + v[3])]
                            if h and not h.used then h.used = true; comp[#comp + 1] = h end
                        end
                    end
                    if #comp == 1 then units[#units + 1] = {e.j}
                    else
                        local x0, x1, y0, y1, z0, z1 = 1e9, -1e9, 1e9, -1e9, 1e9, -1e9
                        for _, f in ipairs(comp) do x0 = math.min(x0, f.x); x1 = math.max(x1, f.x); y0 = math.min(y0, f.y); y1 = math.max(y1, f.y); z0 = math.min(z0, f.z); z1 = math.max(z1, f.z) end
                        local U = {ext = Vector3.new((x1 - x0 + 1) * s.sz.X, (y1 - y0 + 1) * s.sz.Y, (z1 - z0 + 1) * s.sz.Z)}
                        local bd, ld = 1e9, nil
                        for _, f in ipairs(comp) do
                            local o = Vector3.new((f.x - (x0 + x1) / 2) * s.sz.X, (f.y - (y0 + y1) / 2) * s.sz.Y, (f.z - (z0 + z1) / 2) * s.sz.Z)
                            f.j._o = o; U[#U + 1] = f.j
                            if o.Magnitude < bd then bd, ld = o.Magnitude, f.j end   -- tasiyici ortadakine
                        end
                        for _, f in ipairs(comp) do f.j.lead = ld end
                        U.lead = ld; units[#units + 1] = U
                    end
                end end
            end
        end end
        return units
    end
    -- sahnede olc: bagli olanlar ayni tasiyicida kalir, ayri duranlar kendi tasiyicisini alir
    G.verify = function(units)
        local gs = {}
        for _, u in ipairs(units) do if u.ext then gs[#gs + 1] = u end end
        if #gs == 0 then return end
        local function tiedOf(j) local t = {}; pcall(function() for _, q in ipairs(j.pp:GetConnectedParts(true)) do t[q] = true end end); t[j.pp] = true; return t end
        local t0 = os.clock()
        waitFor(function()
            for _, u in ipairs(gs) do if not u.ok then
                local ld = u.lead
                if ld.bad or not ld.pp then u.ok = true
                else
                    local t, all = tiedOf(ld), true
                    for _, j in ipairs(u) do if not j.bad and j.pp and not t[j.pp] then all = false break end end
                    if not all then return false end
                    u.ok = true
                end
            end end
            return true
        end, 0.6)
        local nJ, nG, extra = 0, 0, 0
        for _, u in ipairs(gs) do
            local rem = {}
            for _, j in ipairs(u) do if not j.bad and j.pp then rem[#rem + 1] = j else j.lead = nil end end
            nJ = nJ + #rem
            local first = true
            while #rem > 0 do
                local ld = rem[1]
                if first and not u.lead.bad and u.lead.pp then ld = u.lead end
                local t, k = tiedOf(ld), {}
                for _, j in ipairs(rem) do if t[j.pp] then j.lead = ld else k[#k + 1] = j end end
                rem = k; nG = nG + 1
                if not first then extra = extra + 1 end
                first = false
            end
        end
        log(string.format("  GRUP | %d blok %d grupta, %d tasiyici yeter%s | baglanti kontrolu %.2f sn", nJ, #gs, nG, extra > 0 and string.format(" (%d tanesi bagli cikmadi, kendi tasiyicisini aldi)", extra) or "", os.clock() - t0))
    end
end)()
-- sahnede kalan (gec gelen) bloklar: tekrar denemeden once silinir
GENV.SPRB_STAGECLEAN = function()
    local zone, r, drf = myZone(), blocksRoot(), rfOf("DeleteTool")
    if not (zone and r and r ~= WS and drf) then return 0 end
    local k = 0
    for _, m in ipairs(r:GetChildren()) do
        local pv = not (GENV.SPRB_SURM and GENV.SPRB_SURM[m]) and not m:GetAttribute("SPRBBekle") and not m:GetAttribute("SPRBYapi") and pivotPos(m)   -- yapinin kendi parcasi silinmez
        local l = pv and zone.CFrame:PointToObjectSpace(pv)
        if l and l.Y > STAGE_Y - 10 and math.abs(l.X) < zone.Size.X / 2 + 20 and math.abs(l.Z) < zone.Size.Z / 2 + 20 then
            if k == 0 then ensure("DeleteTool") end
            k = k + 1; task.spawn(function() pcall(function() drf:InvokeServer(m) end) end)
            if k % 20 == 0 then task.wait() end
        end
    end
    return k
end
-- ===== TASIYICI SAYDAMLIK (herkeste) + TEKER CARPISMA =====
-- sadece tasimak icin gecici konan esyalar: tornavida istegi SetPropertieRF("Transparency", {modeller}, "100")
;(function()
    local badT = {}   -- saydamligi 2 kere gorulmeyen turler: istek gider ama beklenmez
    local function clear(m)
        local v = m:GetAttribute("Transparency")
        if v == nil then local k = m:FindFirstChild("TransparencyModifier", true); if k and k:IsA("NumberValue") then v = k.Value end end
        if type(v) == "number" and v > 0 then return v >= 0.99 end
        local pp = m:FindFirstChild("PPart")
        return pp ~= nil and pp.Transparency >= 0.99
    end
    local function solid(m) for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") and q.CanCollide then return true end end return false end
    GENV.SPRB_HIDECAR = function(models, pRF)
        if not pRF or #models == 0 then return end
        ensure("PropertiesTool")
        local closed, whl, wait = {}, 0, {}
        for _, m in ipairs(models) do
            if m.Name:find("Wheel") then
                whl = whl + 1
                local ok, off = pcall(function() local t = RepS.BuildingParts:FindFirstChild(m.Name); return not solid(m) and t and solid(t) end)
                if ok and off then closed[#closed + 1] = m end
            end
            if (badT[m.Name] or 0) < 2 then wait[#wait + 1] = m end
        end
        if #closed > 0 then task.spawn(function() pcall(function() pRF:InvokeServer("Collision", closed) end) end) end   -- teker carpismasi kapali gelmis: ac
        if #wait == 0 then task.spawn(function() pcall(function() pRF:InvokeServer("Transparency", models, "100") end) end) return end   -- olculemeyen turler: istek yine gider, beklenmez
        local already = 0   -- teker gibi PPart'i zaten saydam olan turlerde olcum yaniltmasin
        for _, m in ipairs(wait) do local ok, v = pcall(clear, m); if ok and v then already = already + 1 end end
        local t0, answered = os.clock(), false
        task.spawn(function() pcall(function() pRF:InvokeServer("Transparency", models, "100") end); answered = true end)
        local function count() local k = 0; for _, m in ipairs(wait) do local ok, v = pcall(clear, m); if ok and v then k = k + 1 end end return k end
        waitFor(function() return count() == #wait and (answered or already == 0) end, 0.6)
        local by, no = {}, {}
        for _, m in ipairs(wait) do
            local e = by[m.Name] or {0, 0}; by[m.Name] = e; e[2] = e[2] + 1
            local ok, v = pcall(clear, m); if ok and v then e[1] = e[1] + 1 end
        end
        local k = count()
        for nm, e in pairs(by) do if e[1] == 0 and answered then badT[nm] = (badT[nm] or 0) + 1; no[#no + 1] = nm end end
        table.sort(no)
        log(string.format("  SAYDAMLIK | %d/%d tasiyici herkeste gorunmez%s | %.2f sn%s%s", k, #wait, already > 0 and string.format(" (%d tanesi zaten oyle gorunuyordu)", already) or "", os.clock() - t0, answered and "" or " | cevap gelmedi", #no > 0 and (" | TUTMAYAN: " .. table.concat(no, ", ")) or ""))
        if whl > 0 then log(string.format("  TEKER CARPISMA | acik %d/%d%s", whl - #closed, whl, #closed > 0 and " -> kapali olanlar acildi" or "")) end
    end
end)()
-- ===== SUNUCU TAKILMASI: gecikme ve gelen veri izlenir; takiliyken yeni tur gonderilmez =====
;(function()
    local L = {n = 0}
    GENV.SPRB_LAG = L
    -- sunucu donuyor mu / t anindan beri dondu mu: donarken hicbir ayar ogrenilmez
    GENV.SPRB_DN = function(t) return L.on ~= nil or (t ~= nil and (L.son or -1e9) >= t) end
    local St
    pcall(function() St = game:GetService("Stats") end)
    L.read = function()
        local p, r = 0, -1
        pcall(function() p = LP:GetNetworkPing() * 1000 end)
        pcall(function() r = St.DataReceiveKbps end)
        return p, r
    end
    L.tick = function(dt)   -- yarim saniyede bir
        local p, r = L.read()
        L.p, L.r = p, r
        L.ap = L.ap or p; L.ar = L.ar or math.max(r, 0)
        local slow = p > math.max(350, L.ap * 3)
        local dry = r >= 0 and L.ar > 3 and r < 0.3
        L.bad = (slow or dry) and (L.bad or 0) + dt or 0
        if L.bad >= 1 and not L.on then
            L.son = os.clock(); L.on = slow and 20 or 5; L.t0 = os.clock() - L.bad; L.mp = p; L.lr = r; L.busy = busy
        elseif L.on then
            if slow then L.on = 20 end; L.son = os.clock()
            L.mp = math.max(L.mp, p); L.lr = math.min(L.lr, r)
            if L.bad == 0 then
                L.on = nil; L.n = L.n + 1
                log(string.format("TAKILMA %d | %.1f sn surdu (basladi %.1f sn once) | ping %.0f -> %.0f ms | gelen veri %.1f -> %.1f KB/sn | o sirada: %s", L.n, os.clock() - L.t0, os.clock() - L.t0, L.ap, L.mp, L.ar, L.lr, L.busy and "koyma/test" or "bos"))
            end
        end
        local w = L.bad == 0 and 0.05 or 0.02   -- takiliyken de yavasca alisir: sonsuza kadar takili gorunmesin
        L.ap = L.ap * (1 - w) + p * w; if r >= 0 then L.ar = L.ar * (1 - w) + r * w end
    end
    -- yeni turdan once: takilma bitene kadar bekle (ping yuksekse en fazla 20 sn, sadece veri kesildiyse 5 sn)
    L.hold = function()
        if not L.on then return end
        local t0, old = os.clock(), GENV.SPRB_NOTE
        GENV.SPRB_ETA.wait(true)
        while L.on and os.clock() - t0 < L.on and not GENV.SPRB_HALT do
            GENV.SPRB_NOTE = string.format(GENV.SPRB_L(" Sunucu tak\u{0131}ld\u{0131}, bekleniyor: %d sn", " Server stuck, waiting: %d s", " Servidor atascado, esperando: %d s"), math.floor(os.clock() - t0))
            task.wait(0.1)
        end
        GENV.SPRB_NOTE = old
        GENV.SPRB_ETA.wait(false)
        log(string.format("TAKILMA | yeni tur %.1f sn bekletildi", os.clock() - t0))
    end
end)()
-- YAPI CARPISMASI: SetPropertieRF("Collision") sunucuda DEGISTIR (ac/kapa). Kurulumda kapatilir, yapi bitince toplu acilir.
-- ENVANTER TAZELE: kullanilabilir < gereken ise araclar ms'lik birak-al (INF v2 gibi), yetmezse 0.5 sn sonra bir kez daha
GENV.SPRB_INVREF = (GENV.SPRB_INVREF == nil) and true or GENV.SPRB_INVREF
GENV.SPRB_ToolCycle = function()
    local ch, bp = LP.Character, LP:FindFirstChild("Backpack")
    if not (ch and bp) then return end
    for _, tn in ipairs(TOOLS) do local t = ch:FindFirstChild(tn); if t then pcall(function() t.Parent = bp end) end end
    task.wait()
    for _, tn in ipairs(TOOLS) do local t = bp:FindFirstChild(tn); if t then pcall(function() t.Parent = ch end) end end
    task.wait(0.03); GENV.SPRB_TCT = os.clock()
end
GENV.SPRB_Avail = function(nm)
    local u = GENV.SPRB_UsedOf and tonumber(GENV.SPRB_UsedOf(nm)) or 0
    return ownedOf(nm) - (u or 0)
end
GENV.SPRB_InvEnsure = function(need)   -- need = {ad = adet}; donus: {ad = kullanilabilir}
    local av, short = {}, {}
    local function lack(nm) if GENV.SPRB_IsReg(nm) then return av[nm] < need[nm] end return av[nm] <= 0 end   -- ESYA: sadece envanter 0 ise ac-kapa; blok kurali ayni
    for nm, k in pairs(need) do av[nm] = GENV.SPRB_Avail(nm); if lack(nm) then short[#short + 1] = nm end end
    if #short == 0 or not GENV.SPRB_INVREF then return av end
    for try = 1, 2 do
        if try == 2 then   -- en fazla 0.5 sn; envanter gelirse hemen devam
            local tp = os.clock()
            local function come() for _, nm in ipairs(short) do av[nm] = GENV.SPRB_Avail(nm); if lack(nm) then return false end end return true end
            while os.clock() - tp < 0.5 and not come() do task.wait(0.03) end
            if come() then log("  ENVANTER geldi | " .. table.concat(short, ",") .. string.format(" | %.2f sn", os.clock() - tp)); break end
        end
        local before = {}
        for _, nm in ipairs(short) do before[nm] = av[nm] end
        GENV.SPRB_ToolCycle()
        local still = {}
        for _, nm in ipairs(short) do
            av[nm] = GENV.SPRB_Avail(nm)
            log(string.format("  ENVANTER TAZELE | %s: kullanilabilir %d / gereken %d -> araclar birak-al -> %d", nm, before[nm], need[nm], av[nm]))
            if lack(nm) then still[#still + 1] = nm end
        end
        short = still
        if #short == 0 then break end
    end
    return av
end
-- HAZIR YAPI TUR SECIMI: tur hep dolu gider. Ic ice bloklar AYRI turlara dagilir, adedi az esya eldeki kadar alinir, kalan yeri normal blok doldurur
GENV.SPRB_CEK = function(d)   -- blok yazdigimiz yerden cekilmis mi (kendi dususu sayilmaz)
    return d.Y > (GENV.SPRB_USTP or 0.3) or d.Y < -(GENV.SPRB_ALTP or 0.3) or d.X * d.X + d.Z * d.Z > 0.09
end
GENV.SPRB_SEC = function(queue, job, bn, bol)
    local st = job._recSt
    if not st._bol then   -- ilk tur: cok buyuk parcalar bastan bolunur, ic ice sayisi cikarilir
        st._bol = true
        local i = 1
        while i <= #queue do
            local nx = queue[i]
            if nx._recSt == st and not nx._piece and not nx.existing then
                local t2 = bol(nx)
                if t2 then
                    if nx.ghost then pcall(function() nx.ghost:Destroy() end) end
                    queue[i] = t2[1]; for k = 2, #t2 do table.insert(queue, i + k - 1, t2[k]) end
                    i = i + #t2 - 1
                end
            end
            i = i + 1
        end
        local g = {}
        local function an(p) return math.floor(p.X / 4) .. "," .. math.floor(p.Y / 4) .. "," .. math.floor(p.Z / 4) end
        local hep = {job}; for _, j in ipairs(queue) do if j._recSt == st then hep[#hep + 1] = j end end
        for _, j in ipairs(hep) do local h = an(j.worldCF.Position); g[h] = g[h] or {}; table.insert(g[h], j) end
        for _, j in ipairs(hep) do
            local p, n = j.worldCF.Position, 0
            for a = -1, 1 do for b = -1, 1 do for c = -1, 1 do local h = g[(math.floor(p.X / 4) + a) .. "," .. (math.floor(p.Y / 4) + b) .. "," .. (math.floor(p.Z / 4) + c)]; if h then for _, o in ipairs(h) do if (o.worldCF.Position - p).Magnitude < 3.5 then n = n + 1; if o ~= j then j._km = j._km or {}; table.insert(j._km, o) end end end end end end end
            j._yog = n
        end
    end
    local fr = (GENV.SPRB_ServoFree(job.name)) - 8
    if GENV.SPRB_PIPE then local _, o = GENV.SPRB_ServoFree(job.name); fr = o - (o < 100 and 1 or 8) end
    -- TUR BOYU (gercek oyun olcumu: 100 blok 5.5 sn, 240 blok 9.3 sn). Tur beklenenden cok uzarsa bir sure kucuk turla gider
    local hd = (game:GetService("UserInputService").TouchEnabled and 150 or 300)
    if st._sn and st._sa then
        local dt, bek = os.clock() - st._sa, 3.5 + st._sn * 0.026
        if GENV.SPRB_DN(st._sa) then elseif st._sn >= 60 and dt > bek * 2.2 and not GENV.SPRB_HALT then st._kr = (st._kr or 0) + 1; if st._kr >= 2 then st._kc = 6; st._kr = 0; log(string.format("TUR BOYU | %d blokluk tur %.1f sn surdu (beklenen %.1f): 6 tur 120'lik gidilecek", st._sn, dt, bek)) end else st._kr = 0 end
    end
    if (st._kc or 0) > 0 then st._kc = st._kc - 1; hd = 120 end
    if st.kck then hd = math.min(hd, st.kck) end   -- donmadan sonra 100 -> 200 -> 300
    bn = math.max(math.min(bn, hd), math.min(hd, math.max(1, fr)))
    -- ONCELIK: en az kac tur gerektirdigi (ic ice kume kalabaligi, eldekinden cok malzeme) buyuk olan once gider; sona kucuk turlar kalmaz
    local top = {}
    local function hc(j) return j.newSize and math.ceil(j.newSize.X * j.newSize.Y * j.newSize.Z / 8) or 1 end
    for _, j in ipairs(queue) do if j._recSt == st and not j.existing then top[j.name] = (top[j.name] or 0) + hc(j) end end
    for nm, t in pairs(top) do top[nm] = t / math.max(1, tonumber(ownedOf(nm)) or 1) end
    for _, j in ipairs(queue) do local n = 1; if j._km then for _, o in ipairs(j._km) do if not o._git then n = n + 1 end end end; j._on = n end
    local kal = (#queue + 1) / math.max(1, bn); for _, t in pairs(top) do kal = math.max(kal, t) end   -- en az bu kadar tur kaldi
    for _, j in ipairs(queue) do local m = j._recSt == st and top[j.name] or 0; j._on = (j._on >= kal * 0.45 and j._on > 1) and 1000 + j._on or m end   -- kume artik beklemez
    local list, sv, iz, av, al, rg = {}, 0, {}, {}, {}, {}
    local nyak, yakl = 0, {}
    local agr, agB = {}, true   -- agir blok (eldeki malzemenin %2'sinden cok): bir turda en cok %60'ini yer, kucuklere yer kalir
    local function ek(j)
        local k, kv = 1, 0
        if j.newSize then local z = j.newSize; k = GENV.SPRB_ORTA2 ~= false and (math.max(z.X, z.Y, z.Z) > 35 or z.X * z.Y * z.Z >= 600) and 2 or 1 end
        if #list > 0 and sv + k > fr then return false end
        if not GENV.SPRB_IsReg(j.name) then
            av[j.name] = av[j.name] or GENV.SPRB_Avail(j.name)
            if #list > 0 and av[j.name] < 1 then return false end
        elseif j.newSize then   -- blok: turun toplam malzemesi eldekini gecmesin
            rg[j.name] = rg[j.name] or GENV.SPRB_Avail(j.name) + GENV.SPRB_H.bos(j)
            kv = math.ceil(j.newSize.X * j.newSize.Y * j.newSize.Z / 8); if #list > 0 and rg[j.name] < kv then return false end
            if agB then local e = tonumber(ownedOf(j.name)) or 0; if kv > e * 0.02 then if (agr[j.name] or 0) > 0 and agr[j.name] + kv > e * 0.6 then return false end; j._agk = kv end end
        end
        local p = j.worldCF.Position; local x, y, z = math.floor(p.X / 4), math.floor(p.Y / 4), math.floor(p.Z / 4)
        local yak = false
        if #list > 0 and not GENV.SPRB_ICOK then for a = -1, 1 do for b = -1, 1 do for c = -1, 1 do local h = iz[(x + a) .. "," .. (y + b) .. "," .. (z + c)]; if h then for _, o in ipairs(h) do if (o - p).Magnitude < 3.5 then yak = true end end end end end end end
        if yak then
            if not (GENV.SPRB_PIPE and GENV.SPRB_ICOK == nil and nyak < 30) then return false end
            nyak = nyak + 1; yakl[#yakl + 1] = j   -- DENEME: carpisma sunucuda kapali, ayni turda gitsin
        end
        local h = x .. "," .. y .. "," .. z; iz[h] = iz[h] or {}; table.insert(iz[h], p)
        if av[j.name] then av[j.name] = av[j.name] - 1 end; if rg[j.name] then rg[j.name] = rg[j.name] - kv end
        if j._agk then agr[j.name] = (agr[j.name] or 0) + j._agk; j._agk = nil end
        sv = sv + k; list[#list + 1] = j; al[j] = true
        return true
    end
    local function uygun(j) return j._recSt == st and not j._single and not j.existing and not al[j] end
    -- esya bekleniyorsa ve elde yoksa: araclar az once birakilip alindi, envanter 0.05-0.26 sn'de geliyor
    local bk = nil
    for _, j in ipairs(queue) do if uygun(j) and not GENV.SPRB_IsReg(j.name) and GENV.SPRB_Avail(j.name) < 1 then bk = j.name break end end
    if bk and not (st._yok and st._yok[bk] and st._yok[bk] >= 3) then
        local t0 = os.clock()
        while GENV.SPRB_Avail(bk) < 1 and os.clock() - t0 < 0.35 and not GENV.SPRB_HALT do task.wait(0.03) end
        st._yok = st._yok or {}; st._yok[bk] = GENV.SPRB_Avail(bk) < 1 and (st._yok[bk] or 0) + 1 or 0
    end
    local geri
    if not job.existing and not GENV.SPRB_HALT then   -- ilk isin malzemesi bitmisse malzemesi olan one gecer; hicbiri yoksa ve yolda tur varsa o beklenir
        local function yeter(j) if GENV.SPRB_IsReg(j.name) and j.newSize then return GENV.SPRB_Avail(j.name) + GENV.SPRB_H.bos(j) >= hc(j) end return GENV.SPRB_Avail(j.name) >= 1 end
        if not yeter(job) then
            local ix; for i, j in ipairs(queue) do if uygun(j) and yeter(j) then ix = i break end end
            if ix then local o, ilk = queue[ix], job; queue[ix] = job; job = o; geri = function() queue[ix] = o; job = ilk end   -- tur iptal olursa sira eski haline doner
            elseif GENV.SPRB_PMIN then st._sn = nil return nil end
        end
    end
    ek(job)
    local adn = {}
    for i, j in ipairs(queue) do if uygun(j) then local v = j.newSize and GENV.SPRB_IsReg(j.name) and hc(j) or 0; if v <= (tonumber(ownedOf(j.name)) or 0) * 0.02 then v = 0 end; adn[#adn + 1] = {j, i, not GENV.SPRB_IsReg(j.name) and 1 or 0, v} end end
    local function inc(j) local z = j.newSize or (GENV.SPRB_IsReg(j.name) and Vector3.new(2, 2, 2)); if not z then return false end local v = z.X * z.Y * z.Z; return v < 12 or (v < 40 and math.min(z.X, z.Y, z.Z) < 1) end
    local ji = inc(job); for _, e in ipairs(adn) do e[5] = (e[1]._on or 0) >= 1000 and 2 or inc(e[1]) == ji and 1 or 0 end
    table.sort(adn, function(a, b) if a[3] ~= b[3] then return a[3] > b[3] end if a[5] ~= b[5] then return a[5] > b[5] end if a[1]._on ~= b[1]._on then return a[1]._on > b[1]._on end if a[4] ~= b[4] then return a[4] > b[4] end return a[2] < b[2] end)   -- once adedi az esyalar
    for _, e in ipairs(adn) do if #list >= bn then break end ek(e[1]) end
    agB = false; if #list < bn * 0.5 then for _, e in ipairs(adn) do if #list >= bn then break end if not al[e[1]] then ek(e[1]) end end end
    if GENV.SPRB_PMIN and #list < GENV.SPRB_PMIN then for _, j in ipairs(list) do j._agk = nil end if geri then geri() end st._sn = nil return nil end   -- az cikti: onceki tur bitsin
    for _, j in ipairs(list) do j._git = true; j._agk = nil; j._icd = nil end
    for _, j in ipairs(yakl) do j._icd = true end
    pcall(function()   -- LOG: malzeme durumu; tur kucukse sebebi
        local ad, iste = {}, {}
        for _, j in ipairs(list) do if not iste[j.name] then ad[#ad + 1] = j.name; iste[j.name] = 0 end iste[j.name] = iste[j.name] + hc(j) end
        local t = {}
        for _, nm in ipairs(ad) do local e, u = tonumber(ownedOf(nm)) or 0, tonumber(GENV.SPRB_UsedOf(nm)) or 0
            if e < 1000 or u > e * 0.1 or iste[nm] > e * 0.5 then t[#t + 1] = string.format("%s %d bos/%d (tutulan %d), bu tur %d", nm, e - u, e, u, iste[nm]) end end
        if #t > 0 then log("  MALZEME | " .. table.concat(t, " | ")) end
        if #list < bn * 0.4 and #list < 60 then
            local mal, sv2, ic, bek, enM, enN = {}, 0, 0, 0, nil, 0
            for _, e in ipairs(adn) do local j = e[1]; if not al[j] then
                bek = bek + 1; local z = j.newSize; local k = z and (math.max(z.X, z.Y, z.Z) > 35 or z.X * z.Y * z.Z >= 600) and 2 or 1
                local bos = GENV.SPRB_IsReg(j.name) and (rg[j.name] or GENV.SPRB_Avail(j.name)) or av[j.name] or GENV.SPRB_Avail(j.name)
                if sv + k > fr then sv2 = sv2 + 1 elseif bos < (GENV.SPRB_IsReg(j.name) and hc(j) or 1) then mal[j.name] = (mal[j.name] or 0) + 1 else ic = ic + 1 end
            end end
            local m = {}; for nm, k in pairs(mal) do m[#m + 1] = nm .. " " .. k; if k > enN then enM, enN = nm, k end end
            if bek > 0 then
                log(string.format("  TUR KUCUK | %d/%d blok | bekleyen %d: malzeme yok %s, servo yok %d, ayni noktada %d", #list, bn, bek, #m > 0 and table.concat(m, ", ") or "0", sv2, ic))
                if enM and not (st._uy and st._uy[enM]) and enN > 20 then st._uy = st._uy or {}; st._uy[enM] = true
                    notify(string.format(GENV.SPRB_L("%s az kald\u{0131} (%d bo\u{015F}): turlar k\u{00FC}\u{00E7}\u{00FC}ld\u{00FC}", "%s is low (%d free): smaller rounds", "Queda poco %s (%d)"), enM, math.max(0, GENV.SPRB_Avail(enM)))) end
            end
        end
    end)
    st._sn = #list; st._sa = os.clock()
    local w = 1
    for i = 1, #queue do local j = queue[i]; if not al[j] then queue[w] = j; w = w + 1 end end
    for i = #queue, w, -1 do queue[i] = nil end
    return list
end
GENV.SPRB_CCLIST = GENV.SPRB_CCLIST or {}
GENV.SPRB_CCOff = function(models)
    local pRF2 = rfOf("PropertiesTool", "SetPropertieRF"); if not pRF2 then return end
    ensure("PropertiesTool")
    local part = {}
    local function flush() if #part > 0 then local pk = part; part = {}; task.spawn(function() pcall(function() pRF2:InvokeServer("Collision", pk) end) end) end end
    for _, m in ipairs(models) do
        local pp = m:FindFirstChild("PPart")
        GENV.SPRB_CCLIST[#GENV.SPRB_CCLIST + 1] = m
        part[#part + 1] = m
        if #part >= 50 then flush() end
    end
    flush()
end
GENV.SPRB_CCOnAll = function(why)
    local lst = GENV.SPRB_CCLIST or {}
    GENV.SPRB_CCLIST = {}
    if #lst == 0 then return end
    local pRF2 = rfOf("PropertiesTool", "SetPropertieRF")
    if not pRF2 then log("CARPISMA: PropertiesTool yok, acilamadi") return end
    ensure("PropertiesTool")
    local togg = {}
    for _, m in ipairs(lst) do local pp = m.Parent and m:FindFirstChild("PPart"); if pp and not pp.CanCollide then togg[#togg + 1] = m end end
    local bek = 0
    for s0 = 1, #togg, 2000 do
        local pk = {}
        for k = s0, math.min(s0 + 1999, #togg) do pk[#pk + 1] = togg[k] end
        bek = bek + 1; task.spawn(function() pcall(function() pRF2:InvokeServer("Collision", pk) end); bek = bek - 1 end); task.wait(0.02)
    end
    waitFor(function() return bek == 0 end, 12)
    local open = #togg
    for _ = 1, 2 do   -- acilmayan kalmasin
        if #togg == 0 then break end
        local t0 = os.clock()
        local l; local azN, azZ = 1e9, t0   -- sayi dusuyorsa bekle: erken tekrar, acilani geri kapatabilir
        repeat l = {}; for _, m in ipairs(togg) do local pp = m.Parent and m:FindFirstChild("PPart"); if pp and not pp.CanCollide then l[#l + 1] = m end end; if #l < azN then azN = #l; azZ = os.clock() end; if #l > 0 then task.wait(0.1) end until #l == 0 or (os.clock() - t0 > 0.7 + #togg * 0.0004 and os.clock() - azZ > 0.7) or os.clock() - t0 > 15
        if #l == 0 then break end
        ensure("PropertiesTool"); pRF2 = rfOf("PropertiesTool", "SetPropertieRF") or pRF2
        local b2 = 0
        for s0 = 1, #l, 500 do local pk = {}; for k = s0, math.min(s0 + 499, #l) do pk[#pk + 1] = l[k] end; b2 = b2 + 1; task.spawn(function() pcall(function() pRF2:InvokeServer("Collision", pk) end); b2 = b2 - 1 end) end
        waitFor(function() return b2 == 0 end, 8)
        log("CARPISMA | acilmayan " .. #l .. " blok tekrar istendi"); togg = l
    end
    log(string.format("CARPISMA ACILDI (%s) | %d blok (listede %d)", tostring(why), open, #lst))
end

-- ===== SERVOSUZ TASIMA =====
-- arsa ici : blok dogrudan yerine konur (BuildingTool), sapan Trowel ile duzeltilir
-- arsa disi: sahneden TrowelTool Move ile gider. Yol ilk blokta denenir: "dogrudan", olmazsa "kaydir" (ayni fark, hedef noktasi arsa icinde); ikisi de olmazsa Servo
GENV.SPRB_TRW = {way = false}   -- arsa disina Trowel gitmiyor (loglarda kanitli): denenmez, direkt tasiyici
;(function()
    local T = GENV.SPRB_TRW
    T.ok = function(pp, cf) return pp and pp.Parent and (pp.Position - cf.Position).Magnitude < 0.3 and pp.CFrame.LookVector:Dot(cf.LookVector) > 0.999 and pp.CFrame.UpVector:Dot(cf.UpVector) > 0.999 end
    T.frames = function(zone, from, to, way)
        if way ~= "kaydir" then return from, to end
        local t2 = zone.CFrame * CFrame.new(0, 60, 0)
        return from * to:Inverse() * t2, t2
    end
    T.send = function(zone, models, from, to, way)
        local rf = rfOf("TrowelTool", "OperationRF"); if not rf then return end
        local f, t = T.frames(zone, from, to, way)
        local fin = false
        task.spawn(function() pcall(function() rf:InvokeServer(models, f, t, "Move") end); fin = true end)
        local t0 = os.clock()
        while not fin and os.clock() - t0 < 4 and not GENV.SPRB_HALT do task.wait() end
    end
    -- arsa disina cikan yol: good() dogruysa o yol ogrenilir
    T.learn = function(zone, models, from, to, good)
        if T.way == false then return false end
        ensure("TrowelTool")
        for _, w in ipairs(T.way and {T.way} or {"dogrudan", "kaydir"}) do
            T.send(zone, models, from, to, w)
            if waitFor(good, 0.7) then
                if T.way then return true end
                task.wait(0.35)   -- sunucu geri almiyor mu
                if good() then T.way = w; log("SERVOSUZ | arsa disina Trowel yolu CALISIYOR: " .. w); return true end
            end
            if GENV.SPRB_HALT then return false end
        end
        if not T.way then T.way = false; log("SERVOSUZ | arsa disina Trowel ile gidilmiyor -> arsa disinda Servo kullanilacak") end
        return false
    end
    T.par = function(list, lim, fn)
        local fl = 0
        for _, x in ipairs(list) do
            while fl >= lim and not GENV.SPRB_HALT do task.wait() end
            if GENV.SPRB_HALT then return end
            fl = fl + 1
            local rel = false
            local function r() if not rel then rel = true; fl = fl - 1 end end
            task.delay(4, r)
            task.spawn(function() pcall(fn, x); r() end)
        end
    end
    T.inside = function(j) return insidePlot(j.zone, j.worldCF.Position) end
    -- bu is Servo istemeden gidebilir mi (bilinen yol)
    GENV.SPRB_SRVLESS = function(j)
        if not GENV.SPRB_SPD.sl or j._notw or (j._recSt and not j.existing) then return false end   -- hazir yapi: servosuz deneme yapilmaz
        if T.inside(j) then return T.inBad ~= true end
        return T.way ~= nil and T.way ~= false
    end
    -- OLDUGU YERDE BOYUT: ScalingTool blogu yerinden oynatmadan buyutur (tek istek). true = bitti
    T.inplBad = {0, 0}
    T.inplace = function(job)
        local m, pp = job.existing, ppart(job.existing)
        local side = T.inside(job) and 1 or 2
        if T.inplBad[side] >= 2 or not (m.Parent and pp) then return false end
        local rf = rfOf("ScalingTool"); if not rf then return false end
        local t0 = os.clock()
        if not toolsReady then GENV.SPRB_TOOLUP(); toolsReady = true end
        local te = trackedBy[m]; if te then te.paused = true; if te.mark then pcall(function() te.mark:Destroy() end) te.mark = nil end end
        if autoInfEnsure and not job._inf and GENV.SPRB_IsReg(job.name) then autoInfEnsure(job.name, job.newSize, pp.Size); job._inf = true end
        ensure("ScalingTool")
        local t1 = os.clock()
        task.spawn(function() pcall(function() rf:InvokeServer(m, job.newSize, job.worldCF) end) end)
        local okS = waitFor(function() return (pp.Size - job.newSize).Magnitude < 0.05 end, 1.0)
        local okP = okS and waitFor(function() return T.ok(pp, job.worldCF) end, 0.4)
        if okP then
            T.inplBad[side] = 0
            job.carrier = m; job.set = "YERINDE"
            if job._group then pcall(function() m:SetAttribute("SPRBPiece", job._group) end) end
            pcall(track, m, pp, job.worldCF, job)
            log(string.format("BOYUT YERINDE | %s -> %.1f/%.1f/%.1f | istek %.2f sn, toplam %.2f sn (%s)", job.name, job.newSize.X, job.newSize.Y, job.newSize.Z, os.clock() - t1, os.clock() - t0, side == 1 and "arsa ici" or "arsa disi"))
            return true
        end
        T.inplBad[side] = T.inplBad[side] + (okS and 2 or 1)
        log(string.format("BOYUT YERINDE olmadi | %s | boyut %s, konum sapma %.1f -> eski yol%s", job.name, okS and "tuttu" or "REDDEDILDI", (pp.Position - job.worldCF.Position).Magnitude, T.inplBad[side] >= 2 and " (bu oturumda bir daha denenmez)" or ""))
        return false
    end
    -- cok parcali boyut: eski parcalar ancak yenilerin HEPSI yerine oturunca silinir
    GENV.SPRB_OLDOK = function(j)
        local R = j._oldR; if not R then return end
        j._oldR = nil
        R.ok = R.ok + 1
        if R.ok < R.n then return end
        local drf = rfOf("DeleteTool"); if not drf then return end
        ensure("DeleteTool")
        local k = 0
        for _, m in ipairs(R.list) do if m.Parent then k = k + 1; task.spawn(function() pcall(function() drf:InvokeServer(m) end) end); if k % 10 == 0 then task.wait() end end end
        log(string.format("BOYUT | yeni %d parca yerinde -> eski %d parca silindi", R.n, k))
    end
    -- arsa ici: dogrudan yerine koy. Oturanlar j._done, gelmeyenler j._nodir (sahne yolu dener)
    T.direct = function(jobs, C)
        local list = {}
        for _, j in ipairs(jobs) do
            if not (j.existing or j.newSize or j._nodir or j._notw) and not T.directOff and T.inside(j) and ownedOf(j.name) >= 1 then list[#list + 1] = j end
        end
        if #list == 0 then return end
        local t0 = os.clock()
        local bRF, root = rfOf("BuildingTool"), blocksRoot()
        if not bRF or not root then return end
        ensure("BuildingTool")
        local before, grid = {}, {}
        for _, m in ipairs(root:GetChildren()) do before[m] = true end
        local function k3(p, a, b, c) return (math.floor(p.X / 2) + a) .. "," .. (math.floor(p.Y / 2) + b) .. "," .. (math.floor(p.Z / 2) + c) end
        for _, j in ipairs(list) do local k = k3(j.worldCF.Position, 0, 0, 0); grid[k] = grid[k] or {}; table.insert(grid[k], j) end
        local need = #list
        local allSent = false
        task.spawn(function()
            T.par(list, C.lim, function(j) bRF:InvokeServer(j.name, ownedOf(j.name), j.zone, j.zone.CFrame:ToObjectSpace(j.worldCF), true) end)
            allSent = true
        end)
        local tw = os.clock()
        while need > 0 and os.clock() - tw < 2.5 and not GENV.SPRB_HALT do
            if not allSent then tw = os.clock() end
            for _, m in ipairs(root:GetChildren()) do
                if not before[m] then
                    local pp = m:FindFirstChild("PPart")
                    if pp then
                        local best, bd = nil, 1.9
                        for a = -1, 1 do for b = -1, 1 do for c = -1, 1 do
                            for _, j in ipairs(grid[k3(pp.Position, a, b, c)] or {}) do
                                if not j.carrier and j.name == m.Name then local d = (j.worldCF.Position - pp.Position).Magnitude; if d < bd then best, bd = j, d end end
                            end
                        end end end
                        if best then best.carrier = m; best.pp = pp; before[m] = true; need = need - 1 end
                    end
                end
            end
            if need > 0 then task.wait(0.03) end
        end
        -- tam oturmayan: Trowel ile duzelt
        local fix = {}
        for _, j in ipairs(list) do if j.carrier and not T.ok(j.pp, j.worldCF) then fix[#fix + 1] = j end end
        if #fix > 0 then
            local rf = rfOf("TrowelTool", "OperationRF")
            if rf then
                ensure("TrowelTool")
                T.par(fix, C.lim, function(j) rf:InvokeServer({j.carrier}, j.pp.CFrame, j.worldCF, "Move") end)
                waitFor(function() for _, j in ipairs(fix) do if not T.ok(j.pp, j.worldCF) then return false end end return true end, 1.2)
            end
        end
        local nOk, paint, del = 0, {}, {}
        for _, j in ipairs(list) do
            if j.carrier and T.ok(j.pp, j.worldCF) then
                j._done = true; nOk = nOk + 1; j.set = "DOGRUDAN"
                if j._group then pcall(function() j.carrier:SetAttribute("SPRBPiece", j._group) end) end
                if j.color and j.pp.Color ~= j.color then paint[#paint + 1] = {j.carrier, j.color} end
                pcall(track, j.carrier, j.pp, j.worldCF, j)
            else
                if j.carrier then del[#del + 1] = j.carrier end
                j._nodir = true; j.carrier = nil; j.pp = nil
            end
        end
        if #paint > 0 then local cRF = rfOf("PaintingTool"); if cRF then ensure("PaintingTool"); for s0 = 1, #paint, 2000 do local part = {}; for k = s0, math.min(s0 + 1999, #paint) do part[#part + 1] = paint[k] end pcall(function() cRF:InvokeServer(part) end) end end end
        if #del > 0 then local dRF = rfOf("DeleteTool"); ensure("DeleteTool"); for _, m in ipairs(del) do task.spawn(function() pcall(function() dRF:InvokeServer(m) end) end) end end
        if nOk == 0 and #list >= 3 then T.directOff = true end
        log(string.format("  SERVOSUZ (arsa ici, dogrudan) | %d/%d yerinde, %d Trowel ile duzeltildi | %.2f sn%s", nOk, #list, #fix, os.clock() - t0, T.directOff and " | hic oturmadi -> bu yol kapandi" or ""))
    end
    -- mevcut bloklar arsa icinde kalacaksa: sahneye cikmadan, ayni kaymayi yapan hepsi TEK Trowel istegiyle dogrudan yerine
    T.grpIn = function(jobs, C)
        if T.gOff or T.inBad then return end
        local rf = rfOf("TrowelTool", "OperationRF"); if not rf then return end
        local list, sets = {}, {}
        for _, j in ipairs(jobs) do
            if j.existing and not (j.newSize or j._notw or j._ngrp or j._done) and j.existing.Parent and T.inside(j) then
                j.pp = ppart(j.existing)
                if j.pp then
                    j._from = j.pp.CFrame; list[#list + 1] = j
                    local te = trackedBy[j.existing]; if te then te.paused = true end
                    local put
                    for q = #sets, math.max(1, #sets - 7), -1 do
                        local l = sets[q][1]
                        local w = l.worldCF * l._from:ToObjectSpace(j._from)
                        if #sets[q] < 200 and (w.Position - j.worldCF.Position).Magnitude < 0.05 and w.LookVector:Dot(j.worldCF.LookVector) > 0.9999 and w.UpVector:Dot(j.worldCF.UpVector) > 0.9999 then put = sets[q]; break end
                    end
                    if put then put[#put + 1] = j else sets[#sets + 1] = {j} end
                end
            end
        end
        if #list == 0 then return end
        local t0 = os.clock()
        ensure("TrowelTool")
        T.par(sets, C.lim, function(s)
            local ms = {}
            for _, j in ipairs(s) do ms[#ms + 1] = j.existing end
            rf:InvokeServer(ms, s[1]._from, s[1].worldCF, "Move")
        end)
        waitFor(function() for _, j in ipairs(list) do if not T.ok(j.pp, j.worldCF) then return false end end return true end, 1.5 + #list * 0.003)
        local nOk = 0
        for _, j in ipairs(list) do
            if T.ok(j.pp, j.worldCF) then
                j._done = true; j.carrier = j.existing; j.set = "TROWEL TOPLU"; nOk = nOk + 1
                if j._group then pcall(function() j.carrier:SetAttribute("SPRBPiece", j._group) end) end
                pcall(track, j.carrier, j.pp, j.worldCF, j)
            else j._ngrp = true end   -- eski yol (sahne uzerinden)
        end
        if nOk == 0 and #list >= 3 then T.gOff = true end
        log(string.format("  TASI TOPLU (arsa ici) | %d/%d yerinde, %d istek | %.2f sn%s", nOk, #list, #sets, os.clock() - t0, nOk < #list and " | kalanlar eski yoldan" or ""))
    end
    -- sahnedeki bloklari Trowel ile hedefe gonder (olcek/boya bitmis). Oturanlar j._done
    T.stageMove = function(jobs, zone, C, bad)
        local ins, out = {}, {}
        for _, j in ipairs(jobs) do
            if not j.bad and not j._done and not j._notw and j.pp then
                if T.inside(j) then if not T.inBad then ins[#ins + 1] = j end
                elseif T.way ~= false then out[#out + 1] = j end
            end
        end
        if #ins + #out == 0 then return end
        local t0 = os.clock()
        ensure("TrowelTool")
        if #out > 0 and T.way == nil then
            local j = out[1]
            local home = j.pp.CFrame
            if not T.learn(zone, {j.carrier}, home, j.worldCF, function() return T.ok(j.pp, j.worldCF) end) then
                if not T.ok(j.pp, home) then T.send(zone, {j.carrier}, j.pp.CFrame, home, "dogrudan"); if not waitFor(function() return T.ok(j.pp, home) end, 1) then bad(j, "Trowel denemesinden sonra sahneye donmedi") end end
                out = {}
            end
        end
        local all = {}
        for _, l in ipairs({ins, out}) do for _, j in ipairs(l) do if not T.ok(j.pp, j.worldCF) then all[#all + 1] = j end end end
        local rf = rfOf("TrowelTool", "OperationRF")
        T.par(all, C.lim, function(j)
            local f, t = T.frames(zone, j.pp.CFrame, j.worldCF, (not T.inside(j)) and T.way or nil)
            rf:InvokeServer({j.carrier}, f, t, "Move")
        end)
        waitFor(function() for _, j in ipairs(all) do if not T.ok(j.pp, j.worldCF) then return false end end return true end, 1.5 + #all * 0.005)
        local nOk, inOk = 0, 0
        for _, l in ipairs({ins, out}) do for _, j in ipairs(l) do
            if T.ok(j.pp, j.worldCF) then
                j._done = true; j.set = "TROWEL"; nOk = nOk + 1; if l == ins then inOk = inOk + 1 end
                pcall(track, j.carrier, j.pp, j.worldCF, j)
            elseif not j.bad then j._notw = true; bad(j, "Trowel ile oturmadi (sonraki tur Servo)") end
        end end
        if #ins >= 3 and inOk == 0 then T.inBad = true end
        if #ins + #out > 0 then log(string.format("  SERVOSUZ (Trowel) | %d/%d yerinde (arsa ici %d, disi %d) | %.2f sn", nOk, #ins + #out, #ins, #out, os.clock() - t0)) end
    end
end)()
GENV.SPRB_Batch = function(jobs, P)
    GENV.SPRB_LAG.hold()
    local zone = jobs[1].zone
    local ch = LP.Character
    local n = #jobs
    if not toolsReady then GENV.SPRB_TOOLUP(); toolsReady = true end
    for _, tn in ipairs(TOOLS) do ensure(tn) end
    local bRF, pRF, dRF = rfOf("BuildingTool"), rfOf("PropertiesTool", "SetPropertieRF"), rfOf("DeleteTool")
    local qrf = RepS:FindFirstChild("InputLocalScript") and RepS.InputLocalScript:FindFirstChild("QueueBlocksRequest")
    if not (bRF and pRF and dRF and qrf) then log("TOPLU: arac/remote eksik -> tek tek") return {}, jobs end
    local t0 = os.clock()
    local C = GENV.SPRB_SPD   -- hiz ayari: tur boyunca sabit kopya
    local fails = {}
    local function bad(j, why) if not j.bad then j.bad = true; j._sfail = why:find("olcek") and true or nil; fails[#fails + 1] = j; log("  TOPLU dusen: " .. j.name .. " | " .. why); if GENV.SPRB_ENV then pcall(GENV.SPRB_ENV.dus, j, why) end end end
    local doneT, T = {}, GENV.SPRB_TRW
    local function rest()   -- servosuz oturanlari ayir; kalan varsa tur onlarla surer
        local left = {}
        for _, j in ipairs(jobs) do if j._done then doneT[#doneT + 1] = j elseif not j.bad then left[#left + 1] = j end end
        jobs = left; n = #left
    end
    if C.sl and not (jobs[1]._recSt and not jobs[1].existing) then
        T.direct(jobs, C); T.grpIn(jobs, C); rest()
        if n == 0 then
            log(string.format("TOPLU TUR BITTI | %d/%d hedefte | SERVOSUZ | toplam %.2f sn", #doneT, #doneT, os.clock() - t0))
            return doneT, fails
        end
    end
    -- SAHNE: her blok kendi boyu + 4 stud bosluk ile dizilir (buyuk bloklar birbirine degmesin, kaynak olmasin)
    local GAP = 10   -- buyuk bloklar (8 stud ustu) icin; kucuklerde 3 (asagida)
    local SVm = 4
    local CN = "tasiyici"
    -- SERVO BASINA COK BLOK: birbirine degen bloklar tek birim; tasiyiciyi sadece bastaki (lead) alir
    if jobs[1] and jobs[1]._recSt then
        local fr = GENV.SPRB_ServoFree(jobs[1].name) - 6; if P then local _, o = GENV.SPRB_ServoFree(jobs[1].name); fr = o - (o < 100 and 0 or 6) end
        local keep, later, top = {}, {}, 0
        for _, j in ipairs(jobs) do
            local k = 1
            if j._recSt and j.newSize then local z = j.newSize; local u = math.max(z.X, z.Y, z.Z); k = GENV.SPRB_ORTA2 ~= false and (u > 35 or z.X * z.Y * z.Z >= 600) and 2 or 1 end
            if #keep == 0 or (#later == 0 and top + k <= fr) then keep[#keep + 1] = j; top = top + k else later[#later + 1] = j end
        end
        if #later > 0 then jobs = keep; n = #keep; if P then P.later = later else GENV.SPRB_LATER = later end log(string.format("  SERVO PAYI | bos %d servo -> bu turda %d blok (%d servo), %d blok sonraki tura", fr, n, top, #later)) end
    end
    local GP = P and 1 or C.gp or 1
    local units = {}
    if GP > 1 then
        units = GENV.SPRB_GR.split(jobs, zone, GP)
        local fr = 0
        do local ex = {}; for _, j in ipairs(jobs) do ex[j.name] = true end; for _, p in ipairs(GENV.SPRB_POOL(ex)) do fr = fr + p.free end end
        if #units > math.max(1, fr) then   -- tasiyici yetmiyor: fazla gruplar sonraki tura (dustu sayilmaz)
            table.sort(units, function(a, c) return #a > #c end)
            local later, keep = {}, {}
            for q = 1, #units do for _, j in ipairs(units[q]) do if q <= math.max(1, fr) then keep[#keep + 1] = j else later[#later + 1] = j end end end
            for q = #units, math.max(1, fr) + 1, -1 do units[q] = nil end
            for _, j in ipairs(later) do j.lead, j._o = nil, nil end
            jobs = keep; n = #keep; GENV.SPRB_LATER = later
            log(string.format("  GRUP | %d tasiyici var -> %d blok sonraki tura kaldi", fr, #later))
        end
    else for _, j in ipairs(jobs) do j.lead, j._o = nil, nil; units[#units + 1] = {j} end end
    local function nS(j) return not (j.lead and j.lead ~= j) end   -- tasiyici ister mi
    do   -- her ise bir tasiyici: elde cok olandan baslar, biterse sonraki tur (Motor + Servo + teker birlikte)
        local ex = {}
        for _, j in ipairs(jobs) do ex[j.name] = true end
        local pool = GENV.SPRB_POOL(ex)
        if P then for _, q in ipairs(pool) do q.free = q.own end end   -- servo sirasi gelince takilir
        local pi, left = 1, pool[1] and pool[1].free or 0
        local mixT = {}
        for _, j in ipairs(jobs) do
            while left <= 0 and pi < #pool and nS(j) do pi = pi + 1; left = pool[pi].free end
            local p = pool[pi]
            j.cn = p and p.name or "Servo"; j.coff = GENV.SPRB_COFF(j.cn, p and p.v)
            j._cs = (p and p.size or 4) + 2
            if nS(j) then left = left - 1; mixT[j.cn] = (mixT[j.cn] or 0) + 1 end
        end
        local tx = {}
        for nm, k in pairs(mixT) do tx[#tx + 1] = nm .. " " .. k end
        table.sort(tx); GENV.SPRB_MIXTXT = table.concat(tx, " + ")
    end
    -- DUZELTME: sahne arsa kenarina yayilinca sunucu istegi kenara sikistiriyordu (bloklar ust uste, Servo uzakta)
    -- -> merkezde en fazla 80x80 stud, yer bitince YUKARI kat
    -- DUZELTME: 80x80 + 10 bosluk kucuk bloklarda 8 kat cikiyordu; ust katlarin Servolari asagi (Y 9) dusuyordu
    local W = math.max(40, math.min(120, zone.Size.X - 16))
    local D = math.max(40, math.min(120, zone.Size.Z - 16))
    for _, u in ipairs(units) do if u.ext and math.max(u.ext.X, u.ext.Z) > 50 then W = math.max(W, math.min(230, zone.Size.X - 22)); D = math.max(D, math.min(270, zone.Size.Z - 29)) break end end   -- buyuk gruplar: genis sahne
    local layers = {}
    local cx, cz, rowD, layer = 0, 0, 0, 1
    layers[1] = {h = 0}
    for _, u in ipairs(units) do
        local j = u[1]
        local sz = u.ext or j.newSize or (j.existing and ppart(j.existing) and ppart(j.existing).Size) or blockSize(j.name)
        -- sahnede yon: duz (stageLocal donussuz); olcek hedefte degil sahnede yapilir
        if not u.ext and j.newSize and math.abs(zone.CFrame.RightVector.X) < 0.7 then sz = Vector3.new(sz.Z, sz.Y, sz.X) end
        local gp = (math.max(sz.X, sz.Z) > 8) and GAP or 3
        local fx, fz = math.ceil(math.max(sz.X, j._cs)) + gp, math.ceil(math.max(sz.Z, j._cs)) + gp
        if cx > 0 and cx + fx > W then cx = 0; cz = cz + rowD; rowD = 0 end
        if cz > 0 and cz + fz > D then layer = layer + 1; layers[layer] = {h = 0}; cx, cz, rowD = 0, 0, 0 end
        local ux = (fx >= W) and 0 or math.floor(-W / 2 + cx + fx / 2 + 0.5)
        local uz = (fz >= D) and 0 or math.floor(-D / 2 + cz + fz / 2 + 0.5)
        for _, m in ipairs(u) do
            local o = m._o
            m._sx, m._sz, m._ly = ux + (o and o.X or 0), uz + (o and o.Z or 0), layer
            if u.ext then local z1 = blockSize(m.name); m._half = math.max(z1.X, z1.Y, z1.Z) / 2 end
        end
        if u.ext then layers[layer].g = true end
        layers[layer].h = math.max(layers[layer].h, sz.Y, j._cs)
        if not u.ext then j._half = math.max(sz.X, sz.Y, sz.Z) / 2 end
        cx = cx + fx; rowD = math.max(rowD, fz)
    end
    local ly = {}
    ly[1] = STAGE_Y + (layers[1].g and math.floor(layers[1].h / 2 + 0.5) or 0)   -- grup sahne tabaninin altina inmesin
    for L2 = 2, #layers do ly[L2] = math.floor(ly[L2 - 1] + layers[L2 - 1].h / 2 + GAP + layers[L2].h / 2 + 0.5) end
    -- GENIS BEKLEME (hazir yapi): her blok kendi katinda, katlar arasi 300 studa kadar; ne kadar yukari cikilacagi once OLCULUR
    local genis = nil
    do
        local ok = #units >= 2
        for _, u in ipairs(units) do if #u > 1 or not u[1]._recSt or u[1].existing or GENV.SPRB_SRVLESS(u[1]) then ok = false break end end
        if ok and GENV.SPRB_YUK == nil then   -- oturumda bir kez: tek blok cok yukari konur, gelip gelmedigine ve boyutlandigina bakilir
            GENV.SPRB_YUK = 0
            local nm; for _, u in ipairs(units) do if GENV.SPRB_IsReg(u[1].name) and GENV.SPRB_Avail(u[1].name) > 40 then nm = u[1].name break end end
            local sRF0, tY = rfOf("ScalingTool"), os.clock()
            if nm and sRF0 then
                for _, Y in ipairs({206000, 110000, 50000, 20000}) do
                    if GENV.SPRB_HALT then break end
                    local rb, b4 = blocksRoot(), {}
                    for _, m in ipairs(rb:GetChildren()) do b4[m] = true end
                    local w = zone.CFrame:ToWorldSpace(CFrame.new(0, Y, 0)).Position
                    ensure("BuildingTool")
                    task.spawn(function() pcall(function() bRF:InvokeServer(nm, ownedOf(nm), zone, CFrame.new(0, Y, 0), true) end) end)
                    local mb
                    waitFor(function()
                        for _, m in ipairs(rb:GetChildren()) do if not b4[m] and m.Name == nm then local pp = m:FindFirstChild("PPart"); if pp then mb = m; return true end end end
                        return false
                    end, 2.5)
                    local pp = mb and mb:FindFirstChild("PPart")
                    local uz = pp and (pp.Position - w).Magnitude or nil
                    local by = false
                    if uz and uz < 1 then
                        ensure("ScalingTool")
                        task.spawn(function() pcall(function() sRF0:InvokeServer(mb, Vector3.new(16, 1, 16), CFrame.new(w)) end) end)
                        by = waitFor(function() return (pp.Size - Vector3.new(16, 1, 16)).Magnitude < 0.05 end, 1.5) and (pp.Position - w).Magnitude < 1
                    end
                    local sv, sb = nil, false
                    local KN = select(2, GENV.SPRB_CARN("Servo")) < 1 and select(2, GENV.SPRB_CARN("Motor")) > 0 and "Motor" or "Servo"
                    if by then   -- servo orada bloga yapisiyor mu
                        ensure("BuildingTool")
                        task.spawn(function() pcall(function() bRF:InvokeServer(KN, ownedOf(KN), zone, CFrame.new(0, Y, 0) * GENV.SPRB_COFF(KN), false) end) end)
                        sb = waitFor(function()
                            for _, q in ipairs(pp:GetConnectedParts(true)) do local m = q; while m and m.Parent ~= rb do m = m.Parent end; if m and m ~= mb and m.Name == KN then sv = m return true end end
                            return false
                        end, 2)
                        if sb then task.wait(0.4); sb = (sv:FindFirstChild("PPart") and (sv.PPart.Position - w).Magnitude < 4) == true end
                        if not sv then for _, m in ipairs(rb:GetChildren()) do if not b4[m] and m.Name == KN then sv = m end end end
                        by = sb
                    end
                    log(string.format("  YUKSEKLIK DENEMESI | Y %d | servo %s | blok %s | yerinden sapma %s | boyut %s", Y, sb and "yapisti" or "YAPISMADI", mb and "geldi" or "GELMEDI", uz and string.format("%.2f", uz) or "-", pp and (pp.Size - Vector3.new(16, 1, 16)).Magnitude < 0.05 and "tuttu" or "tutmadi"))
                    if sv then ensure("DeleteTool"); task.spawn(function() pcall(function() dRF:InvokeServer(sv) end) end) end
                    if mb then ensure("DeleteTool"); task.spawn(function() pcall(function() dRF:InvokeServer(mb) end) end); waitFor(function() return not mb.Parent end, 1.5) end
                    if by then GENV.SPRB_YUK = Y break end
                end
                ensure("BuildingTool")
            end
            log(string.format("  YUKSEKLIK DENEMESI | kullanilacak en yuksek yer: %s | %.1f sn", GENV.SPRB_YUK > 0 and tostring(GENV.SPRB_YUK) or "eski duzen", os.clock() - tY))
        end
        if ok and (GENV.SPRB_YUK or 0) > 0 then
            local top = 0; for _, u in ipairs(units) do local j = u[1]; local sz = j.newSize or blockSize(j.name); j._gy = math.max(sz.Y, j._cs or 4); top = top + j._gy end
            local Y0 = 14000   -- 6000-13000 arasi hareketli parcalarin yeri
            local tav = GENV.SPRB_YUK
            if P then local yr = (tav - Y0) / 2; if P.kay == 1 then Y0 = Y0 + yr + 200 else tav = Y0 + yr end end
            if P then pcall(function()
                local bil, d = {}, {}
                for _, c in ipairs({P, P.once or false}) do if c then for _, j in ipairs(c.list or {}) do for _, m in ipairs({j.carrier or false, j.servo or false, unpack(j.ex or {})}) do if m then bil[m] = true end end end end end
                for _, m in ipairs(blocksRoot():GetChildren()) do
                    if not bil[m] and not (GENV.SPRB_SURM and GENV.SPRB_SURM[m]) and not m:GetAttribute("SPRBBekle") and not m:GetAttribute("SPRBYapi") then
                        local pv = pivotPos(m); local l = pv and zone.CFrame:PointToObjectSpace(pv)
                        if l and l.Y > Y0 - 300 and l.Y < tav + 300 and math.abs(l.X) < zone.Size.X / 2 + 20 and math.abs(l.Z) < zone.Size.Z / 2 + 20 then d[#d + 1] = m end
                    end
                end
                if #d > 0 then
                    ensure("DeleteTool"); for _, m in ipairs(d) do task.spawn(function() pcall(function() dRF:InvokeServer(m) end) end) end
                    waitFor(function() for _, m in ipairs(d) do if m.Parent then return false end end return true end, 1.5)
                    local ad = {}; for _, m in ipairs(d) do ad[m.Name] = (ad[m.Name] or 0) + 1 end; local t = {}; for k, v in pairs(ad) do t[#t + 1] = v .. " " .. k end
                    log(string.format("  BEKLEME YERI | onceki turdan kalan %d parca silindi (%s)", #d, table.concat(t, ", ")))
                    ensure("BuildingTool")
                end
            end) end
            local ara = math.min(300, (tav - Y0 - top) / #units)
            if ara >= 15 then
                genis = ara; layers, ly = {}, {}
                local y = Y0
                for i, u in ipairs(units) do
                    local j = u[1]
                    y = y + j._gy / 2; j._sx, j._sz, j._ly = 0, 0, i; ly[i] = math.floor(y + 0.5); layers[i] = {h = j._gy}
                    y = y + j._gy / 2 + ara
                end
                log(string.format("  GENIS BEKLEME | %d blok, aralari %.0f stud, Y %d..%d", #units, ara, ly[1], ly[#units]))
            end
        end
    end
    if P and not genis and P.kay == 1 then for q = 1, #ly do ly[q] = ly[q] + math.floor(ly[#ly] - ly[1] + 400) end end
    -- hizli eslestirme: 4 studluk hucre -> isler
    local CELLS = {}
    local function ck(x, y, z) return x .. "," .. y .. "," .. z end
    for _, j in ipairs(jobs) do
        local gy = ly[j._ly] + (j._o and j._o.Y or 0)
        j.stageLocal = CFrame.new(j._sx, gy, j._sz)
        j.stagePos = zone.CFrame:ToWorldSpace(j.stageLocal).Position
        j.trace = {}
        local k = ck(math.floor(j._sx / 4), math.floor(gy / 4), math.floor(j._sz / 4))
        local t = CELLS[k]; if not t then t = {}; CELLS[k] = t end
        t[#t + 1] = j
    end
    do
        local x0, x1, z0, z1 = 1e9, -1e9, 1e9, -1e9
        for _, j in ipairs(jobs) do x0 = math.min(x0, j._sx); x1 = math.max(x1, j._sx); z0 = math.min(z0, j._sz); z1 = math.max(z1, j._sz) end
        log(string.format("  TOPLU: sahne X %.0f..%.0f Z %.0f..%.0f, %d kat (Y %.0f..%.0f) | arsa %.0fx%.0f", x0, x1, z0, z1, #layers, ly[1], ly[#layers], zone.Size.X, zone.Size.Z))
    end
    do local f, o, u = GENV.SPRB_ServoFree(jobs[1] and jobs[1].name); log(string.format("  Tasiyici: %s | toplam sahip %d, kullanimda %d, bos %d", GENV.SPRB_MIXTXT, o, u, f)) end
    log(string.format("TOPLU TUR BASLADI | %d is (%d yeni, %d mevcut) | kuyrukta kalan %d", n,
        (function() local c = 0 for _, j in ipairs(jobs) do if not j.existing then c = c + 1 end end return c end)(),
        (function() local c = 0 for _, j in ipairs(jobs) do if j.existing then c = c + 1 end end return c end)(), #queue))
    -- otobuild gibi: ayni anda en fazla 40 istek havada (cevap gelince siradaki gider), sabit bekleme yok
    -- TOPLU KOYMA (OtoBuild gibi): cevap beklenmez, turun hepsi birden gider (karede 400). Blok eksik gelirse eski sinira doner
    local TOPK = not GENV.SPRB_SINIR and GENV.SPRB_SPDI ~= 1
    local PLACE_LIM = TOPK and 1e9 or C.lim
    local inflight, ates = 0, 0
    local RES = {}
    local DN = GENV.SPRB_DN
    local function don(k, n) return P ~= nil and n >= 4 and (DN(t0) or (RES[k .. "_cevapsiz"] or 0) + inflight > n * 0.3) end   -- istekler cevapsiz: sunucu donmus
    local function fire(fn, tag)
        while inflight >= PLACE_LIM do task.wait() end
        ates = ates + 1; if TOPK and ates % 400 == 0 then task.wait() end
        inflight = inflight + 1
        local released = false
        local function rel() if not released then released = true; inflight = inflight - 1 end end
        task.delay(4, function() if not released then RES[tag .. "_cevapsiz"] = (RES[tag .. "_cevapsiz"] or 0) + 1; rel() end end)   -- otobuild: 4 sn cevap yoksa birak
        task.spawn(function()
            local ok, r1, r2 = pcall(fn)
            local k = tag .. "_" .. (ok and tostring(r1) or "hata") .. (r2 ~= nil and ("/" .. tostring(r2)) or "")
            if #k > 60 then k = k:sub(1, 60) end
            RES[k] = (RES[k] or 0) + 1
            rel()
        end)
    end
    -- sahnedeki yeni modelleri izgara anahtarina gore islere eslestir (her is icin ayri arama yok)
    local rootB = blocksRoot()
    local function jobAt(m, field)
        local pv = pivotPos(m); if not pv then return nil end
        local l = zone.CFrame:PointToObjectSpace(pv)
        local bx, by, bz = math.floor(l.X / 4), math.floor(l.Y / 4), math.floor(l.Z / 4)
        local R = (field == "servo") and 3 or 1
        local best, bd = nil, (field == "servo") and 1e9 or 3
        for dx = -R, R do for dy = -R, R do for dz = -R, R do
            local t = CELLS[ck(bx + dx, by + dy, bz + dz)]
            if t then for _, j in ipairs(t) do
                if not j.bad and not j[field] and (field ~= "servo" or nS(j)) then
                    local d = (pv - j.stagePos).Magnitude
                    if field == "servo" and d > (j._half or 1) + 6 then d = 1e9 end
                    if d < bd then best, bd = j, d end
                end
            end end
        end end end
        return best
    end
    local function collect(field, nameOf, before, timeout)
        local tw, need = os.clock(), 0
        for _, j in ipairs(jobs) do if not j.bad and not j[field] and (field ~= "servo" or nS(j)) then need = need + 1 end end
        while need > 0 and os.clock() - tw < timeout do
            for _, m in ipairs(rootB:GetChildren()) do
                if not before[m] then
                    local j = jobAt(m, field)
                    if j and m.Name == nameOf(j) and m ~= j.carrier then
                        j[field] = m; before[m] = true; need = need - 1
                    end
                end
            end
            if need > 0 then task.wait(0.05) end
        end
    end
    -- 1) yeni bloklar
    local before = {}
    for _, m in ipairs(rootB:GetChildren()) do before[m] = true end
    ensure("BuildingTool")
    local nNew = 0
    for _, j in ipairs(jobs) do
        if not j.existing then
            local have = ownedOf(j.name)
            if have < 1 then bad(j, "envanterde yok") else
                nNew = nNew + 1
                fire(function() return bRF:InvokeServer(j.name, have, zone, j.stageLocal, true) end, "blok")
            end
        end
    end
    -- BIRLIKTE: olcek / mevcut blok yoksa Servo istekleri bloklarla ayni anda gider (blok cevabi beklenmez)
    local tog = C.tog
    if tog and C.sl then for _, j in ipairs(jobs) do if not j._notw and (GENV.SPRB_SRVLESS(j) or T.way == nil) then tog = false break end end end   -- servosuz gidecekse Servo bosuna konmaz
    if tog then for _, j in ipairs(jobs) do if j.existing or j.newSize or j.name == "Servo" or j.name == j.cn then tog = false break end end end
    if tog then
        for _, j in ipairs(jobs) do if not j.bad and nS(j) then fire(function() return bRF:InvokeServer(j.cn, ownedOf(j.cn), zone, j.stageLocal * j.coff, false) end, "servo") end end
    end
    -- mevcut bloklar: Trowel Move ile kendi sahne noktasina
    local tRF = rfOf("TrowelTool", "OperationRF")
    do
        local ex, ans, t1 = {}, 0, os.clock()
        for _, j in ipairs(jobs) do
            if j.existing then
                local te = trackedBy[j.existing]; if te then te.paused = true end
                j.pp = ppart(j.existing)
                if j.pp and tRF and j.existing.Parent then ex[#ex + 1] = j else bad(j, "mevcut blok yok / Trowel yok") end
            end
        end
        local function renew(j, why)
            local m, pp = j.existing, j.pp
            if j._oldR or (not GENV.SPRB_IsReg(j.name) and GENV.SPRB_Avail(j.name) < 1) then return false end
            j._oldR = {list = {m}, n = 1, ok = 0}; j.existing = nil
            if GENV.SPRB_IsReg(j.name) then j.color = j.color or pp.Color; if not j.newSize and (pp.Size - blockSize(j.name)).Magnitude > 0.01 then j.newSize = pp.Size end end
            j._group = j._group or m:GetAttribute("SPRBPiece"); j._renew = true
            log(string.format("  YENISI KONACAK | %s | %s -> oturunca eskisi silinir (baglari varsa yeniden baglanmali)", j.name, why))
            return true
        end
        do   -- Trowel'in almadigi bilinen esya: hic denenmez, bu turda yeni blok olarak konur
            local e2 = {}
            for _, j in ipairs(ex) do if GENV.SPRB_NOTROW and GENV.SPRB_NOTROW[j.name] and renew(j, "bu esyayi Trowel arsaya almiyor") then bad(j, "sonraki turda yenisi konacak") else e2[#e2 + 1] = j end end
            ex = e2
        end
        if #ex > 0 then   -- hepsi ayni anda (eskiden her biri oncekinin cevabini bekliyordu)
            ensure("TrowelTool")
            T.par(ex, C.lim, function(j) pcall(function() tRF:InvokeServer({j.existing}, j.pp.CFrame, CFrame.new(j.stagePos), "Move") end); j._ans = true; ans = ans + 1 end)
            local function at(j) return j.pp.Parent and (j.pp.Position - j.stagePos).Magnitude < 3 end
            local function all() for _, j in ipairs(ex) do if not at(j) then return false end end return true end
            while not all() and ans < #ex and os.clock() - t1 < 12 and not GENV.SPRB_HALT do task.wait(0.03) end   -- cevap gelene kadar (takilmada 12 sn)
            waitFor(all, WAIT_BLOCK)
            local got = 0
            for _, j in ipairs(ex) do if at(j) then j.carrier = j.existing; got = got + 1 else
                    if j._ans and j.pp.Parent and (j.pp.Position - j.worldCF.Position).Magnitude < 1e5 then renew(j, "Trowel sahneye almadi") end   -- cevap geldi ama kipirdamadi: sunucu reddetti
                    bad(j, "sahneye gelmedi (Trowel)")
                end end
            log(string.format("  TOPLU: mevcut %d/%d blok sahneye alindi, hepsi ayni anda | %.2f sn", got, #ex, os.clock() - t1))
        end
    end
    if nNew > 0 then
        collect("carrier", function(j) return j.name end, before, WAIT_BLOCK + n * 0.01)
        local got = 0
        for _, j in ipairs(jobs) do if j.carrier then got = got + 1 end end
        log(string.format("  KOYMA | %d/%d blok | %s | %.2f sn, %d blok/sn", got, nNew, TOPK and "hepsi birden (OtoBuild gibi)" or ("ayni anda en cok " .. tostring(PLACE_LIM)), os.clock() - t0, got / math.max(0.01, os.clock() - t0)))
        if got < nNew * 0.9 and don("blok", nNew) then P.don = true; log(string.format("  DONMA | %d istekten %d blok geldi, sunucu cevap vermiyor: ayarlar degismedi, sunucu beklenecek", nNew, got))
        elseif TOPK and nNew >= 40 and got > 0 and got < nNew * 0.9 and not GENV.SPRB_HALT then GENV.SPRB_SINIR = true; log("  KOYMA | bloklar eksik geldi: yine sinirli gonderilecek (" .. tostring(C.lim) .. ")") end
        if P and P.don then
        elseif genis and got < nNew * 0.8 then   -- yuksekte gelmiyor: eski duzene don, isler sonraki tura
            GENV.SPRB_YUK = 0; log(string.format("  GENIS BEKLEME | %d/%d blok geldi: eski duzene donuluyor", got, nNew))
        elseif got == 0 then
            GENV.SPRB_SERVOSTOP = true
            local rs = {}
            for k, v in pairs(RES) do rs[#rs + 1] = k .. "=" .. v end
            log(string.format("  !!! BLOK GELMIYOR: %d istekten hic blok yok | arsa %s | cevaplar %s", nNew, zone.Name, table.concat(rs, ", ")))
            notify(GENV.SPRB_L("Sunucu blok koymuyor, tekrar denenecek (", "Server is not placing blocks, retrying (", "El servidor no coloca bloques, reintentando (") .. zone.Name .. ")")
        end
    end
    for _, j in ipairs(jobs) do
        if not j.bad then
            if not j.existing and not j.carrier then bad(j, "sahnede gorunmedi") end
            if j.carrier and not j.existing then
                -- DUZELTME: model kopyalanir ama PPart bir kare sonra gelir -> pp nil kaliyordu (HATA :1072 'Position')
                waitFor(function() return j.carrier:FindFirstChild("PPart") ~= nil end, 2)
                if not j.carrier:FindFirstChild("PPart") then bad(j, "PPart yuklenmedi") end
            end
            if j.carrier and not j.bad then j.pp = ppart(j.carrier); if j._group then pcall(function() j.carrier:SetAttribute("SPRBPiece", j._group) end) end end
        end
    end
    log(string.format("  TOPLU: bloklar sahnede %.2f sn", os.clock() - t0))
    if GP > 1 then GENV.SPRB_GR.verify(units) end   -- bagli mi; bagli olmayan kendi tasiyicisini alir
    -- 2) olcek (istekler arka arkaya), tutmayan icin INF + tekrar
    local sRF = rfOf("ScalingTool")
    ensure("ScalingTool")
    local ns = 0
    do   -- YAN YATIK parca iki adimda: once sadece uzat, sonra genislet
        local lay = {}
        for _, j in ipairs(jobs) do
            if not j.bad and j._unlay and j.newSize and sRF then
                local b = blockSize(j.name)
                local a = Vector3.new(math.min(b.X, j.newSize.X), j.newSize.Y, math.min(b.Z, j.newSize.Z))
                if (a - j.newSize).Magnitude > 0.05 then
                    lay[#lay + 1] = {j = j, a = a}
                    task.spawn(function() pcall(function() sRF:InvokeServer(j.carrier, a, CFrame.new(j.stagePos)) end) end)
                end
            end
        end
        if #lay > 0 then
            local okA = waitFor(function() for _, e in ipairs(lay) do if (e.j.pp.Size - e.a).Magnitude > 0.05 then return false end end return true end, 1.2)
            log(string.format("  YAN YATIRMA | 1. adim (uzatma) %s, simdi genisletiliyor", okA and "tuttu" or "TUTMADI"))
        end
    end
    for _, j in ipairs(jobs) do
        if not j.bad and j.newSize and sRF and (j.pp.Size - j.newSize).Magnitude > 0.01 then
            task.spawn(function() pcall(function() sRF:InvokeServer(j.carrier, j.newSize, CFrame.new(j.stagePos)) end) end)   -- otobuild: olcek istekleri sinirsiz, hepsi ayni anda
            ns = ns + 1; if ns % 100 == 0 then task.wait() end
        end
    end
    local function sOk(j) return j.pp and (j.pp.Size - j.newSize).Magnitude < 0.05 end
    local function pendingS() local l = {} for _, j in ipairs(jobs) do if not j.bad and j.newSize and not sOk(j) then l[#l + 1] = j end end return l end
    local tS = os.clock()
    while #pendingS() > 0 and os.clock() - tS < WAIT_STATE + n * 0.005 do task.wait(0.05) end
    local miss = pendingS()
    do   -- INF'i zaten yapilmis is: tekrar INF yok, hemen dusur (yan yatiksa normal bolmeye gecer)
        local m2 = {}
        for _, j in ipairs(miss) do
            if j._inf and (j._unlay or j._inf2) then bad(j, "olcek tutmadi (INF yapilmisti)")   -- yan yatik: cogalan blok duruyor, normal bolme onu kullanir
            else if j._inf then j._inf2 = true; if j._infd then GENV.SPRB_INFK = 4 end end m2[#m2 + 1] = j end   -- ilk INF yetmedi: bir kere daha, bu sefer istek basina 4 sayilir
        end
        miss = m2
    end
    if #miss > 0 and sRF then
        -- tur basina, blok turu basina TEK INF; sadece envanter gercekten yetmiyorsa
        local need, again = {}, {}
        for _, j in ipairs(miss) do
            if j._inf2 then again[j.name] = true end
            local bv = blockSize(j.name); local vol = bv.X * bv.Y * bv.Z; if vol <= 0 then vol = 8 end
            need[j.name] = (need[j.name] or 0) + math.ceil(j.newSize.X * j.newSize.Y * j.newSize.Z / vol)
        end
        for nm, slots in pairs(need) do
            local used = GENV.SPRB_UsedOf and tonumber(GENV.SPRB_UsedOf(nm)) or 0
            local free = ownedOf(nm) - used
            if (free < slots or again[nm]) and infForScale then
                infForScale(nm, again[nm] and slots or slots - math.max(0, free))
            else
                need[nm] = nil   -- envanter yetiyor: sebep baska -> bu turda beklemeden tek-tek moda
                for _, j in ipairs(miss) do
                    if j.name == nm then
                        local nb = 1e9
                        for _, o in ipairs(jobs) do if o ~= j and o.pp then
                            local hs = (j.newSize + o.pp.Size) / 2
                            local dd = o.pp.Position - j.pp.Position
                            local gap = math.max(math.abs(dd.X) - hs.X, math.abs(dd.Y) - hs.Y, math.abs(dd.Z) - hs.Z)
                            if gap < nb then nb = gap end
                        end end
                        local l = zone.CFrame:PointToObjectSpace(j.pp.Position)
                        bad(j, string.format("olcek tutmadi (envanter yetiyor, bos %d) | sahne %.0f/%.0f/%.0f | simdi %.1fx%.1fx%.1f istenen %.1fx%.1fx%.1f | en yakin komsuya bosluk %.1f",
                            free, l.X, l.Y, l.Z, j.pp.Size.X, j.pp.Size.Y, j.pp.Size.Z, j.newSize.X, j.newSize.Y, j.newSize.Z, nb))
                    end
                end
            end
        end
        miss = pendingS()
        ensure("ScalingTool")
        for _, j in ipairs(miss) do task.spawn(function() pcall(function() sRF:InvokeServer(j.carrier, j.newSize, CFrame.new(j.stagePos)) end) end) end
        local t2 = os.clock()
        while #miss > 0 and #pendingS() > 0 and os.clock() - t2 < WAIT_STATE do task.wait(0.05) end
        if P and #pendingS() > 0 then GENV.SPRB_H.infBozuk(pendingS()) end
        for _, j in ipairs(pendingS()) do bad(j, "olcek tutmadi") end
    end
    log(string.format("  TOPLU: olcek %.2f sn (%d tekrar)", os.clock() - tS, #miss))
    -- 3) boya: tek istek, liste {{blok, renk}, ...} (otobuild bicimi)
    do
        local cRF = rfOf("PaintingTool")
        local pairsL = {}
        for _, j in ipairs(jobs) do if not j.bad and j.color and j.pp.Color ~= j.color then pairsL[#pairsL + 1] = {j.carrier, j.color} end end
        if cRF and #pairsL > 0 then
            ensure("PaintingTool")
            for s0 = 1, #pairsL, 2000 do   -- otobuild: 2000'lik paketler
                local part = {}
                for k = s0, math.min(s0 + 1999, #pairsL) do part[#part + 1] = pairsL[k] end
                pcall(function() cRF:InvokeServer(part) end)
            end
            log(string.format("  TOPLU: %d blok boyandi (%d istek)", #pairsL, math.ceil(#pairsL / 2000)))
        end
    end
    if C.sl and not (jobs[1] and jobs[1]._recSt and not jobs[1].existing) then
        T.stageMove(jobs, zone, C, bad); rest()
        if n == 0 then
            if #fails > 0 then ensure("DeleteTool") end
            for _, j in ipairs(fails) do
                if j.carrier and j.carrier.Parent and not j.existing then task.spawn(function() pcall(function() dRF:InvokeServer(j.carrier) end) end) end
                if j.existing and trackedBy[j.existing] then trackedBy[j.existing].paused = false end
            end
            for _, j in ipairs(doneT) do if j.existing and trackedBy[j.existing] then trackedBy[j.existing].paused = false end end
            log(string.format("TOPLU TUR BITTI | %d/%d hedefte | SERVOSUZ | toplam %.2f sn", #doneT, #doneT + #fails, os.clock() - t0))
            return doneT, fails
        end
    end
    if P then GENV.SPRB_H.servoBekle(P, jobs); if GENV.SPRB_HALT then return doneT, fails end end
    -- 4) servolar: her blogun icine, istekler arka arkaya
    ensure("BuildingTool")
    local beforeS = tog and before or {}   -- birlikte modda Servolar coktan yolda / geldi
    if not tog then for _, m in ipairs(rootB:GetChildren()) do beforeS[m] = true end end
    for _, j in ipairs(jobs) do
        if CN and not j.bad and not tog and nS(j) then fire(function() return bRF:InvokeServer(j.cn, ownedOf(j.cn), zone, j.stageLocal * j.coff, false) end, "servo") end
    end
    if CN then collect("servo", function(j) return j.cn end, beforeS, WAIT_BLOCK + n * 0.01) end
    if CN then
        local nNeed, nGot = 0, 0
        for _, j in ipairs(jobs) do if not j.bad and nS(j) then nNeed = nNeed + 1; if j.servo then nGot = nGot + 1 end end end
        local rs = {}
        for k, v in pairs(RES) do rs[#rs + 1] = k .. "=" .. v end
        table.sort(rs)
        log(string.format("  TOPLU: tasiyici %s | gelen %d/%d | sunucu cevaplari: %s", GENV.SPRB_MIXTXT, nGot, nNeed, table.concat(rs, ", ")))
        if nGot < nNeed * 0.9 and don("servo", nNeed) then P.don = true; log(string.format("  DONMA | servo %d/%d geldi, sunucu cevap vermiyor", nGot, nNeed))
        elseif nNeed > 0 and nGot == 0 then
            GENV.SPRB_SERVOSTOP = true
            log("  !!! SERVO GELMIYOR: hic tasiyici konmadi (envanter/arsa siniri / takilma)")
            notify(GENV.SPRB_L("Ta\u{015F}\u{0131}y\u{0131}c\u{0131} gelmiyor, tekrar denenecek", "Carriers not arriving, retrying", "No llegan portadores, reintentando"))
        end
    end
    if CN then   -- gelmeyen Servolar: hepsine TEK tekrar istegi + tek 1 sn bekleme (eskiden tek tek 3'er sn)
        local missS = {}
        for _, j in ipairs(jobs) do if not j.bad and nS(j) and not j.servo then missS[#missS + 1] = j end end
        if #missS > 0 then
            ensure("BuildingTool")
            local b2 = {}
            for _, m in ipairs(rootB:GetChildren()) do b2[m] = true end
            for _, j in ipairs(missS) do fire(function() return bRF:InvokeServer(j.cn, ownedOf(j.cn), zone, j.stageLocal * j.coff, false) end, "servo2") end
            collect("servo", function(j) return j.cn end, b2, 1.0)
            local still = 0
            for _, j in ipairs(missS) do if not j.servo then still = still + 1 end end
            log(string.format("  TOPLU: Servo tekrar %d -> gelmeyen %d", #missS, still))
        end
    end
    for _, j in ipairs(jobs) do
        if not j.bad then
            if CN and not nS(j) and (j.lead.bad or not j.lead.servo) then j._nog = true; bad(j, "grubun servosu gelmedi")
            elseif CN and nS(j) and not j.servo then bad(j, "servo gelmedi")
            elseif servoHide and j.servo then pcall(function() for _, d in ipairs(j.servo:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = 1 end end end) end
        end
    end
    -- BUYUK BLOGA 2. SERVO (hazir yapi): ikisi de blogun TAM ORTASINDA, ic ice
    do
        local ek, fr = {}, {}
        for _, j in ipairs(jobs) do if CN and not j.bad and j._recSt and nS(j) and j.servo and j.newSize and j.pp then
            j.ex = nil
            local z = j.pp.Size
            local u = math.max(z.X, z.Y, z.Z)
            local k = GENV.SPRB_ORTA2 ~= false and (u > 35 or z.X * z.Y * z.Z >= 600) and 2 or 1
            fr[j.cn] = fr[j.cn] or select(2, GENV.SPRB_CARN(j.cn)) - 2   -- ilk servolar cikmis hali
            for q = 1, k - 1 do if fr[j.cn] > 0 then
                fr[j.cn] = fr[j.cn] - 1
                local l = CFrame.new(zone.CFrame:PointToObjectSpace(j.pp.Position)) * j.coff
                ek[#ek + 1] = {j = j, l = l, p = zone.CFrame:ToWorldSpace(l).Position}
            end end
        end end
        if #ek > 0 then
            ensure("BuildingTool")
            local b3 = {}; for _, m in ipairs(rootB:GetChildren()) do b3[m] = true end
            for _, e in ipairs(ek) do fire(function() return bRF:InvokeServer(e.j.cn, ownedOf(e.j.cn), zone, e.l, false) end, "servoek") end
            local gel, tw = 0, os.clock()
            while gel < #ek and os.clock() - tw < 1.5 + #ek * 0.003 and not GENV.SPRB_HALT do
                for _, m in ipairs(rootB:GetChildren()) do if not b3[m] then
                    local pv = pivotPos(m)
                    if pv then
                        local b, bd = nil, 3
                        for _, e in ipairs(ek) do if not e.m and e.j.cn == m.Name then local d = (e.p - pv).Magnitude; if d < bd then b, bd = e, d end end end
                        if b then b.m = m; b3[m] = true; gel = gel + 1; b.j.ex = b.j.ex or {}; b.j.ex[#b.j.ex + 1] = m end
                    end
                end end
                if gel < #ek then task.wait(0.05) end
            end
            log(string.format("  TASIMA | buyuk bloklara ortaya 2. servo: %d/%d geldi | %.2f sn", gel, #ek, os.clock() - tw))
            if gel < #ek and don("servoek", #ek) then P.don = true; log("  DONMA | 2. servolar gelmedi, sunucu cevap vermiyor: kural degismedi")
            elseif #ek >= 4 and gel < #ek / 2 and not GENV.SPRB_HALT then GENV.SPRB_ORTA2 = false; log("  TASIMA | oyun ortaya 2. servoyu koymuyor: bundan sonra ortada 1 servo") end
        end
    end
    local live, list = {}, {}
    for _, j in ipairs(jobs) do if not j.bad then live[#live + 1] = j; list[#list + 1] = j.carrier; if not j._recSt then pcall(function() j.pp.CanCollide = false end) end end end
    log(string.format("  TOPLU: %d blok+servo hazir, %d dustu | %.2f sn", #live, #fails, os.clock() - t0))
    local function cleanupBad()
        for _, j in ipairs(fails) do
            if j.servo and j.servo.Parent then task.spawn(function() pcall(function() dRF:InvokeServer(j.servo) end) end) end
            for _, m in ipairs(j.ex or {}) do if m.Parent then task.spawn(function() pcall(function() dRF:InvokeServer(m) end) end) end end
            if j.carrier and j.carrier.Parent and not j.existing then task.spawn(function() pcall(function() dRF:InvokeServer(j.carrier) end) end) end
            if j.existing and trackedBy[j.existing] then trackedBy[j.existing].paused = false end
        end
    end
    if #live == 0 then ensure("DeleteTool"); cleanupBad(); return doneT, fails end
    -- 5) TEK Anchored istegi (hepsi serbest) -> hedefe yaz (her kare) -> TEK QueueBlocksRequest -> bekle -> TEK Anchored (hepsi sabit)
    local function allA(v) for _, j in ipairs(live) do if j.pp and j.pp.Anchored ~= v then return false end end return true end
    local ancL = {}
    for _, j in ipairs(live) do ancL[#ancL + 1] = {j.carrier, j.pp} end
    local ccBekle, tHz = nil, os.clock()
    -- yapi kurulumu: bu turdaki bloklarin carpismasi TASIMADAN ONCE sunucuda kapanir (birbirine / eski bloklara takilmasin)
    do
        local cc, ck, in_ = {}, {}, {}
        for _, m in ipairs(GENV.SPRB_CCLIST or {}) do in_[m] = true end
        for _, j in ipairs(live) do if j._recSt and j.carrier then
            j._ccOff = true
            if j.pp.CanCollide then cc[#cc + 1] = j.carrier; if GENV.SPRB_IsReg(j.name) then ck[#ck + 1] = j end
            elseif not in_[j.carrier] then GENV.SPRB_CCLIST[#GENV.SPRB_CCLIST + 1] = j.carrier end   -- zaten kapali: istek ac/kapa, tekrar gitmez
        end end
        if #cc > 0 and GENV.SPRB_CCOff then
            GENV.SPRB_CCOff(cc)
            local function acik() local k = 0; for _, j in ipairs(ck) do if j.pp.CanCollide then k = k + 1 end end return k end
            ccBekle = function()
                waitFor(function() return acik() == 0 end, 2.5)   -- sunucu onaylamadan blok serbest kalmaz
                log(string.format("  TOPLU: carpisma sunucuda kapandi %d/%d blok, tasimadan once", #ck - acik(), #ck))
            end
            if not (live[1] and live[1]._recSt) then ccBekle(); ccBekle = nil end
        end
        if not ccBekle then for _, j in ipairs(live) do pcall(function() j.pp.CanCollide = false end) end end
    end
    local ccBit = true
    if live[1] and live[1]._recSt then
        ccBit = false
        task.spawn(function()
            pcall(function()
                local l = {}
                local function sert(m) for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") and q.CanCollide then return true end end return false end
                for _, j in ipairs(live) do for _, m in ipairs({j.servo, unpack(j.ex or {})}) do if (m.Name == "Servo" or m.Name == j.cn) and m.Parent and sert(m) then l[#l + 1] = m end end end
                if #l == 0 then return end
                ensure("PropertiesTool")
                for s0 = 1, #l, 50 do local p = {}; for k = s0, math.min(s0 + 49, #l) do p[#p + 1] = l[k] end; task.spawn(function() pcall(function() pRF:InvokeServer("Collision", p) end) end) end
                local a = 0
                waitFor(function() a = 0; for _, m in ipairs(l) do if m.Parent and sert(m) then a = a + 1 end end return a == 0 end, 1.5)
                log(string.format("  TASIMA | servo carpismasi sunucuda kapandi %d/%d", #l - a, #l))
                for _, m in ipairs(l) do for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") then pcall(function() q.CanCollide = false end) end end end
            end)
            ccBit = true
        end)
    end
    do local cs = {}; for _, j in ipairs(live) do if j.servo then cs[#cs + 1] = j.servo end for _, m in ipairs(j.ex or {}) do cs[#cs + 1] = m end end; if #live <= 5 or (P and GENV.SPRB_IZIN) then task.spawn(GENV.SPRB_HIDECAR, cs, pRF) else GENV.SPRB_HIDECAR(cs, pRF) end end   -- tasiyicilar herkeste gorunmez
    local izCC = nil   -- yeni bekleme: carpisma ankor acilirken kapanir, blok ATILMADAN once bitmis olur
    if P and GENV.SPRB_IZIN then
        izCC = {}
        task.spawn(function() if ccBekle then pcall(ccBekle) end; for _, j in ipairs(live) do pcall(function() j.pp.CanCollide = false end) end; waitFor(function() return ccBit end, 3); izCC.ok = true end)
    else
    if ccBekle then ccBekle(); for _, j in ipairs(live) do pcall(function() j.pp.CanCollide = false end) end end
    waitFor(function() return ccBit end, 3)
    end
    if live[1] and live[1]._recSt then log(string.format("  HAZIRLIK | carpisma + servo carpismasi + gorunmezlik ayni anda | %.2f sn", os.clock() - tHz)) end
    -- ===== HAZIR YAPI TASIMASI: kucuk gruplar; once bagla + kontrol, bekleme yerinde tut, sonra at, cekilmeyeni kilitle =====
    local yeniYol = #live > 0
    for _, j in ipairs(live) do if not j._recSt or not nS(j) or not j.servo then yeniYol = false break end end
    local hold, anch, a2 = nil, true, 0
    local gec_ = {}   -- servosu yapismayan: bu turda birakilmaz
    if yeniYol then
        do
            local function bagli(j, m)
                for _, q in ipairs(j.pp:GetConnectedParts(true)) do if q:IsDescendantOf(m) then return true end end
                return false
            end
            local kop
            local function bak() kop = {}; for _, j in ipairs(live) do if not (j.servo.Parent and bagli(j, j.servo)) then kop[#kop + 1] = j end end return #kop == 0 end
            waitFor(bak, 1.2); bak()
            local sah, yap = {}, 0
            for _, j in ipairs(live) do sah[j.carrier] = j; sah[j.servo] = j; for _, m in ipairs(j.ex or {}) do sah[m] = j end end
            local ekS, ekT, sil = 0, 0, {}
            for _, j in ipairs(live) do if j.ex then
                local k = {}
                for _, m in ipairs(j.ex) do ekT = ekT + 1; if m.Parent and bagli(j, m) then k[#k + 1] = m elseif m.Parent then sil[#sil + 1] = m; ekS = ekS + 1 end end
                j.ex = k
            end end
            -- baska bloga yapismis olan da birakilmaz: ikisi birbirini ceker
            for _, j in ipairs(live) do
                for _, q in ipairs(j.pp:GetConnectedParts(true)) do
                    local m = q; while m and m.Parent ~= rootB do m = m.Parent end
                    if m and sah[m] ~= j then yap = yap + 1; local v = false; for _, x in ipairs(kop) do if x == j then v = true end end; if not v then kop[#kop + 1] = j end break end
                end
            end
            for _, j in ipairs(kop) do gec_[j] = true; j._gec = (j._gec or 0) + 1; if j.servo.Parent then sil[#sil + 1] = j.servo end for _, m in ipairs(j.ex or {}) do sil[#sil + 1] = m end end
            if #sil > 0 then ensure("DeleteTool"); for _, m in ipairs(sil) do task.spawn(function() pcall(function() dRF:InvokeServer(m) end) end) end end   -- yere dusup kalmasin
            log(string.format("  SERVO KONTROL | %d blok | servosu yapismayan %d, baska bloga yapismis %d (sonraki tura kalir) | ortadaki 2. servo: %d/%d yapisti (yapismayan silindi)", #live, #kop - yap, yap, ekT - ekS, ekT))
            if ekT >= 4 and ekS > ekT / 2 and not DN(t0) then GENV.SPRB_ORTA2 = false; log("  SERVO KONTROL | oyun ortaya 2. servoyu yapistirmiyor: bundan sonra ortada 1 servo") end
            if genis and #kop > #live * 0.15 and not DN(t0) then GENV.SPRB_YUK = 0; log("  GENIS BEKLEME | yuksekte servo yapismiyor: sonraki tur eski duzende") end
        end
        local nSv = 0; for _, j in ipairs(live) do if gec_[j] then continue end nSv = nSv + 1 + #(j.ex or {}) end
        local gb = P and (GENV.SPRB_GB or 300) or 100
        local G = math.max(1, math.ceil(#live / gb), math.ceil(nSv / math.max(180, gb * 1.3)))   -- grup: 300 blok (oyunda olculdu: 80 ile ayni sure); dusen olursa 200 / 100
        local alt = {}; for g = 1, G do alt[g] = {} end
        -- IC ICE bloklar (merkezleri 3.5 studdan yakin): servolari ust uste gelip itisir -> ayri gruplarda; onceki grubun servosu silinmeden sonraki gelmez
        local nIc, izg = 0, {}
        local function hc(p, f) for a = -1, 1 do for b = -1, 1 do for c = -1, 1 do local h = izg[(math.floor(p.X / 4) + a) .. "," .. (math.floor(p.Y / 4) + b) .. "," .. (math.floor(p.Z / 4) + c)]; if h then for _, o in ipairs(h) do f(o) end end end end end end
        for i, j in ipairs(live) do
            j._scf = j.pp.CFrame; j._ph = nil; j._lt = nil; j._kl = nil; j._sil = nil; j._gr = nil; j._ic = nil
            if not gec_[j] then
                local p, dolu = j.worldCF.Position, {}
                hc(p, function(o) if not (GENV.SPRB_ICOK or j._icd or o._icd) and (o.worldCF.Position - p).Magnitude < 3.5 then dolu[o._gr] = true; if not o._ic then o._ic = true; nIc = nIc + 1 end j._ic = true end end)
                if j._ic then nIc = nIc + 1 end
                local g = (i - 1) % G + 1
                if dolu[g] then g = nil; for k = 1, #alt do if not dolu[k] and (not g or #alt[k] < #alt[g]) then g = k end end
                    if not g then g = #alt + 1; alt[g] = {} end end
                j._gr = g; alt[g][#alt[g] + 1] = j
                local h = math.floor(p.X / 4) .. "," .. math.floor(p.Y / 4) .. "," .. math.floor(p.Z / 4); izg[h] = izg[h] or {}; table.insert(izg[h], j)
            end
        end
        if nIc > 0 then log(string.format("  IC ICE | %d blok baska blokla ayni yerde -> %d ayri grupta tasinacak", nIc, #alt)) end
        do   -- BEKLEME YERI KONTROLU: tasinmadan once bloklar birbirine degiyor / yapisiyor mu (sadece olcer, log'a yazar)
            local okK, eK = pcall(function()
                local own_, kut = {}, {}
                for i, j in ipairs(live) do
                    own_[j.carrier] = i; own_[j.servo] = i; for _, m in ipairs(j.ex or {}) do own_[m] = i end
                    if not gec_[j] then for _, m in ipairs({j.carrier, j.servo, unpack(j.ex or {})}) do for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") then
                        local c, z = q.CFrame, q.Size; local r, u, l, p = c.RightVector, c.UpVector, c.LookVector, c.Position
                        kut[#kut + 1] = {i, p.X, p.Y, p.Z, (math.abs(r.X) * z.X + math.abs(u.X) * z.Y + math.abs(l.X) * z.Z) / 2, (math.abs(r.Y) * z.X + math.abs(u.Y) * z.Y + math.abs(l.Y) * z.Z) / 2, (math.abs(r.Z) * z.X + math.abs(u.Z) * z.Y + math.abs(l.Z) * z.Z) / 2, m}
                    end end end end
                end
                table.sort(kut, function(a, b) return a[3] - a[6] < b[3] - b[6] end)   -- alt kenara gore
                local deg, enaz, orn = {}, 1e9, nil
                for a = 1, #kut do local A = kut[a]
                    for b = a + 1, #kut do local B = kut[b]
                        if B[3] - B[6] > A[3] + A[6] + 12 then break end
                        if A[1] ~= B[1] then
                            local g = math.max(math.abs(A[2] - B[2]) - A[5] - B[5], math.abs(A[3] - B[3]) - A[6] - B[6], math.abs(A[4] - B[4]) - A[7] - B[7])
                            if g < enaz then enaz = g; orn = {A, B} end
                            if g <= 0.05 then deg[A[1]] = true; deg[B[1]] = true end
                        end
                    end
                    if a % 400 == 0 then task.wait() end
                end
                local yap, yo = 0, nil
                for i, j in ipairs(live) do
                    for _, q in ipairs(j.pp:GetConnectedParts(true)) do
                        local m = q; while m and m.Parent ~= rootB do m = m.Parent end
                        if m and own_[m] ~= i then yap = yap + 1; if not yo then yo = j.name .. " <-> " .. m.Name end break end
                    end
                end
                local nd = 0; for _ in pairs(deg) do nd = nd + 1 end
                local s = string.format("BEKLEME YERI | %d blok | birbirine degen %d | yapisik %d%s | en yakin aralik %s%s", #live, nd, yap, yo and " (" .. yo .. ")" or "", orn and string.format("%.1f stud", enaz) or "12 studdan fazla", orn and string.format(" (%s <-> %s)", orn[1][8].Name, orn[2][8].Name) or "")
                log("  " .. s); if GENV.SPRB_FIZ then GENV.SPRB_FIZ.add(s) end
            end)
            if not okK then log("  BEKLEME YERI | olculemedi: " .. tostring(eK)) end
        end
        if P then GENV.SPRB_H.tasiBekle(P); if GENV.SPRB_HALT then return doneT, fails end end
        local kdt, kog = 1 / 60, 1 / 60   -- son iki karenin uzunlugu
        GENV.SPRB_TAKN = 0
        hold = RunS.Heartbeat:Connect(function(dt)
            local now = os.clock()
            dt = math.clamp(tonumber(dt) or 1 / 60, 0.001, 0.25); local g = math.max(dt, kog); kog = dt; kdt = g
            -- bir karede yercekimi payi: 60 FPS'te 0.03, 14 FPS'te 0.5 stud. Bu kadari sunucu cekmesi degildir
            GENV.SPRB_ALTP = 0.3 + 98.1 * g * (g + 0.005) * 1.4; GENV.SPRB_USTP = 0.3 + 98.1 * g * g * 0.35
            if g > 0.055 then GENV.SPRB_TAKN = GENV.SPRB_TAKN + 1 end
            local vy = g > 0.05 and Vector3.new(0, 98.1 * dt, 0) or Vector3.zero   -- dusuk FPS: kare sonunda ayni yerde biter
            for _, e in ipairs(alt) do if e.fz and not e.fz.T then pcall(GENV.SPRB_FIZ.bpre, e.fz) end end   -- yazmadan ONCE olc
            for _, j in ipairs(live) do if j._ph then
                local c = j._ph == 1 and j._scf or j.worldCF
                pcall(function()
                    if j._yz == j._ph and GENV.SPRB_CEK(j.pp.Position - c.Position) then j._lt = now; if j._ph == 1 then j._dv = j.pp.Position - c.Position end end   -- biz yazmadan once baska yerde: sunucu cekiyor
                    j.pp.AssemblyLinearVelocity = vy; j.pp.AssemblyAngularVelocity = Vector3.zero; j.pp.CFrame = c; j._yz = j._ph
                end)
            end end
        end); activeHold = hold
        local function iste(l)
            local en = {}
            for _, j in ipairs(l) do
                if j.servo.Parent then en[#en + 1] = {[1] = j.servo, [5] = ch, [6] = true, [7] = false, [8] = true, [9] = false} end
                for _, m in ipairs(j.ex or {}) do if m.Parent then en[#en + 1] = {[1] = m, [5] = ch, [6] = true, [7] = false, [8] = true, [9] = false} end end
            end
            for s0 = 1, #en, 50 do local p = {}; for k = s0, math.min(s0 + 49, #en) do p[#p + 1] = en[k] end; pcall(function() qrf:FireServer(p) end) end
            return #en
        end
        local function cekilen(l) local r, now = {}, os.clock(); for _, j in ipairs(l) do if j._lt and now - j._lt < 0.5 then r[#r + 1] = j end end return r end
        local nTek, YB, YK = 0, {}, 0
        local TKL, TKN = {}, 0
        local function dur(l, mn, mx, sahne)   -- mn kadar bekle; sonra son 0.5 sn hic cekilme olmayana kadar (uzarsa istek bir kez yenilenir)
            local t1 = os.clock()
            task.wait(mn)
            local yin, az, azT = nil, 1e9, t1
            while not GENV.SPRB_HALT and os.clock() - t1 < mx do
                local c = cekilen(l)
                if #c == 0 then break end
                if #c < az then az = #c; azT = os.clock() end
                if sahne and P and GENV.SPRB_BOSB == true then
                    local kanit = (GENV.SPRB_BOSN or 0) >= 2
                    if (kanit and os.clock() - t1 > 0.9 and os.clock() - azT > 0.35) or (yin and os.clock() - yin > 0.6 and os.clock() - azT > 0.9) then
                        for _, j in ipairs(c) do j._tk = true end; TKN = TKN + 1
                        if #TKL < 3 then local j = c[1]; local d, z = j._dv or Vector3.zero, j.pp.Size; local ok, o = pcall(function() return isnetworkowner(j.pp.AssemblyRootPart or j.pp) end)
                            TKL[#TKL + 1] = string.format("%d/%d %s %.1f/%.1f/%.1f sapma %.2f/%.2f/%.2f sahip %s", #c, #l, j.name, z.X, z.Y, z.Z, d.X, d.Y, d.Z, tostring(ok and o)) end
                        break
                    end
                end
                if os.clock() - t1 > 4.5 and os.clock() - azT > 2 then break end   -- azalmiyor: bosuna bekleme
                if (not yin and os.clock() - t1 > 1.3 and os.clock() - azT > 0.45) or (not yin and os.clock() - t1 > 2.5) or (yin and yin ~= 0 and os.clock() - yin > 2 and os.clock() - azT > 1) then if yin then yin = 0 else yin = os.clock() end
                    if #c > 0 then YB[#YB + 1] = string.format("%.1f sn %d/%d", os.clock() - t1, #c, #l); for _, j in ipairs(c) do local z = j.pp.Size; if math.max(z.X, z.Y, z.Z) < 3 then YK = YK + 1 end end end nTek = nTek + #c; iste(c) end   -- en fazla IKI kez: cok istek sunucunun sirasini tikar
                task.wait(0.05)
            end
            return os.clock() - t1
        end
        local bekle, nEn, nLate, w1, w2 = 0, 0, 0, 0, 0
        local function dursun()   -- DURDUR'a basildi: yolda olan blok yanlis yerde kilitlenmez, silinir (DEVAM yeniden koyar)
            if not GENV.SPRB_HALT then return false end
            task.spawn(function()
                ensure("DeleteTool")
                for _, j in ipairs(live) do if not j._kl then
                    for _, m in ipairs({j.carrier, j.servo, unpack(j.ex or {})}) do if m.Parent then task.spawn(function() pcall(function() dRF:InvokeServer(m) end) end) end end
                end end
            end)
            return true
        end
        local IZT = {ilk = {}, gor = {}, git = {}, yok = 0, yokAd = {}, tek = 0, dal = 0}
        local function kilitle(kl, son)   -- hedefte duran bloklar kilitlenir, servolari silinir
            bekle = bekle + 1; IZT.dal = IZT.dal + 1
            local anc = {}; for _, j in ipairs(kl) do j._kl = true; anc[#anc + 1] = {j.carrier, j.pp} end
            task.spawn(function()
                local t1 = os.clock()
                local ok, r = pcall(GENV.SPRB_ANCHOR, anc, true, pRF, WAIT_STATE)
                if not (ok and r) then anch = false end
                a2 = math.max(a2, (os.clock() - t1) * 1000); task.wait(C.lw)
                for _, j in ipairs(kl) do j._ph = nil end
                ensure("DeleteTool"); local bk = 0
                for _, j in ipairs(kl) do if j.pp.Parent and j.pp.Anchored then j._svs = true; for _, m in ipairs({j.servo, unpack(j.ex or {})}) do if m.Parent then bk = bk + 1; task.spawn(function() pcall(function() dRF:InvokeServer(m) end); bk = bk - 1 end) end end end end
                waitFor(function() return bk == 0 end, 1.5)
                bekle = bekle - 1
            end)
        end
        local function izinGrup(l)
            local TB = GENV.SPRB_IZTUR
            for _, j in ipairs(l) do j._ph = 1; j._tk = nil; j._lt = nil; j._iq = nil; j._t2 = nil; j._oz = nil; j._sup = nil; j._rq = 0; j._bt = nil; local z = j.pp.Size; j._hf = z.X * z.Y * z.Z < 12; j._ys = math.min(z.X, z.Y, z.Z) < 1 and z.X * z.Y * z.Z < 40; j._ky = string.format("%s %.1f/%.1f/%.1f", j.name, z.X, z.Y, z.Z) end
            ensure("PropertiesTool")
            for s0 = 1, #l, 50 do
                local pk = {}; for k = s0, math.min(s0 + 49, #l) do pk[#pk + 1] = l[k] end
                task.spawn(function()   -- 50 blogun ankoru acilir acilmaz izni istenir
                    local anc = {}; for _, j in ipairs(pk) do anc[#anc + 1] = {j.carrier, j.pp} end
                    pcall(GENV.SPRB_ANCHOR, anc, false, pRF, WAIT_STATE)
                    if GENV.SPRB_HALT then return end
                    nEn = nEn + iste(pk); local t = os.clock(); for _, j in ipairs(pk) do j._iq = t; j._lt = nil end
                end)
                task.wait(0.01)
            end
            local kalan, t0g, ilkH = #l, nil, nil
            while kalan > 0 and not GENV.SPRB_HALT do
                local now, hz, rq, dd = os.clock(), {}, {}, {}
                for _, j in ipairs(l) do if not j._bt then
                    if j._ph == 1 and j._iq then
                        local e, cek = now - j._iq, j._lt and now - j._lt < 0.3
                        if not j._oz then local ok, o = pcall(function() return isnetworkowner(j.pp.AssemblyRootPart or j.pp) end); if ok and o then j._oz = now end end
                        local git = false
                        if not cek then git = (j._oz ~= nil and now - j._oz >= 0.15 and e >= 0.35) or (e >= 1.2 and (not j._lt or now - j._lt >= 0.5))
                        elseif j._oz ~= nil and now - j._oz >= 1.5 and e > 2.2 and j._dv and j._dv.Magnitude < 3 then git = true; IZT.yas = (IZT.yas or 0) + 1
                        elseif (j._hf or j._ys) and e >= 4.6 and not DN() then git = true; IZT.uz = (IZT.uz or 0) + 1   -- eski yontemin suresi: bu sureyle 6966 blokta 0 kayip olculdu
                        elseif e > 7 and not DN() then dd[#dd + 1] = j
                        elseif e > 2.9 and j._rq == 1 then j._rq = 2; rq[#rq + 1] = j
                        elseif e > 1.3 and j._rq == 0 then j._rq = 1; rq[#rq + 1] = j end
                        if git and izCC.ok then j._ph = 2; j._t2 = now; j._lt = nil; if not j._oz then j._sup = true; if j._rq == 0 then j._rq = 1; rq[#rq + 1] = j end end   -- izni gorulmeyen: izin bir kez daha istenir, hedefte iki kat bekler
                            IZT.git[#IZT.git + 1] = e; w1 = math.max(w1, e)
                            if j._oz then IZT.gor[#IZT.gor + 1] = j._oz - j._iq else IZT.yok = IZT.yok + 1; IZT.yokAd[j._ky] = (IZT.yokAd[j._ky] or 0) + 1 end end
                    elseif j._ph == 2 then
                        local e, cek = now - j._t2, j._lt and now - j._lt < 0.5
                        if e >= (j._sup and 1.2 or 0.6) and not cek then hz[#hz + 1] = j; w2 = math.max(w2, e)
                        elseif cek and e > 5 and not DN() then dd[#dd + 1] = j
                        elseif cek and e > 1.3 and j._rq < 3 then j._rq = 3; rq[#rq + 1] = j end
                    end
                end end
                if #rq > 0 then nTek = nTek + #rq; IZT.tek = IZT.tek + #rq; iste(rq) end
                if not t0g then local h = true; for _, j in ipairs(l) do if not j._iq then h = false break end end; if h then t0g = now end elseif DN() then t0g = now end   -- donarken sure islemez
                if t0g and now - t0g > 30 then for _, j in ipairs(l) do if not j._bt then local v = false; for _, q in ipairs(hz) do if q == j then v = true end end; if not v then dd[#dd + 1] = j end end end end
                if #dd > 0 then
                    ensure("DeleteTool")
                    for _, j in ipairs(dd) do if not j._bt then j._bt = true; kalan = kalan - 1; nLate = nLate + 1; j._gec = (j._gec or 0) + 1; j._ph = nil; TB[j._ky] = -3
                        for _, m in ipairs({j.carrier, j.servo, unpack(j.ex or {})}) do if m.Parent and not j.existing then task.spawn(function() pcall(function() dRF:InvokeServer(m) end) end) end end end end
                end
                if #hz > 0 then
                    ilkH = ilkH or now
                    if #hz >= kalan or #hz >= 100 or now - ilkH > 0.3 then
                        if kdt <= 0.04 or now - ilkH > 0.5 then
                            for _, j in ipairs(hz) do j._bt = true; kalan = kalan - 1 end
                            ilkH = nil; kilitle(hz)
                        end
                    end
                end
                if kalan > 0 then task.wait() end
            end
            if GENV.SPRB_HALT then return end
            local gd = {}; for _, j in ipairs(l) do if j._tk and j._kl then gd[j._ky] = true end end
            for k in pairs(gd) do TB[k] = (TB[k] or 0) + 1 end
        end
        for g, l in ipairs(alt) do
            if dursun() then break end
            if P and g == #alt then P.sonGrup = true end
            if #l == 0 then continue end
            if izCC then
                if nIc > 0 then waitFor(function() return bekle == 0 end, 8) end
                izinGrup(l); if dursun() then break end
                continue
            end
            local anc = {}; for _, j in ipairs(l) do anc[#anc + 1] = {j.carrier, j.pp}; j._ph = 1 end
            ensure("PropertiesTool")
            if not GENV.SPRB_ANCHOR(anc, false, pRF, WAIT_STATE) then log(string.format("  TASIMA | grup %d: serbest kalmayan blok var", g)) end
            local n1 = iste(l); l.n1 = n1; nEn = nEn + n1
            for _, j in ipairs(l) do j._tk = nil end
            w1 = math.max(w1, dur(l, 0.5 + 0.0015 * n1, 9, true))                                       -- kontrol gelene kadar bekleme yerinde
            if dursun() then break end
            if nIc > 0 then waitFor(function() return bekle == 0 end, 8) end   -- onceki grubun servolari gitsin
            for _, j in ipairs(l) do j._lt = nil; j._ph = 2 end                  -- simdi at
            l.fz = GENV.SPRB_FIZ and GENV.SPRB_FIZ.bnew(l)
            w2 = math.max(w2, dur(l, 0.6, 9))
            if dursun() then break end
            do local t1 = os.clock(); while kdt > 0.04 and os.clock() - t1 < 0.5 do task.wait() end end   -- takilan karede kilitleme: sakin kareyi bekle
            local late = {}; for _, j in ipairs(cekilen(l)) do late[j] = true; j._gec = (j._gec or 0) + 1; nLate = nLate + 1 end
            do local n, k = 0, 0; for _, j in ipairs(l) do if j._tk then n = n + 1; if late[j] then k = k + 1 end end end
                if n > 0 then
                    if DN(t0) then elseif k <= n * 0.1 then GENV.SPRB_BOSN = (GENV.SPRB_BOSN or 0) + 1
                    else GENV.SPRB_BOSH = (GENV.SPRB_BOSH or 0) + 1; GENV.SPRB_BOSN = 0; if GENV.SPRB_BOSH >= 2 then GENV.SPRB_BOSB = false end
                        log(string.format("  TAKILAN | beklemeden gonderilen %d bloktan %d'i dustu%s", n, k, GENV.SPRB_BOSB == false and " -> yine uzun beklenecek" or "")) end
                end end
            if l.fz then local ok, e = pcall(GENV.SPRB_FIZ.bend, l.fz); if not ok then log("FIZIK HATASI: " .. tostring(e)) end end
            if next(late) then   -- oturmayan hemen silinir: serbest kalip sonraki gruplari da cektirmesin
                ensure("DeleteTool")
                for j in pairs(late) do j._ph = nil; for _, m in ipairs({j.carrier, j.servo, unpack(j.ex or {})}) do if m.Parent and not j.existing then task.spawn(function() pcall(function() dRF:InvokeServer(m) end) end) end end end
            end
            local kl = {}; for _, j in ipairs(l) do if not late[j] then j._kl = true; kl[#kl + 1] = {j.carrier, j.pp} end end
            bekle = bekle + 1
            task.spawn(function()   -- kilit surerken sonraki grup baslar
                local t1 = os.clock()
                local ok, r = pcall(GENV.SPRB_ANCHOR, kl, true, pRF, WAIT_STATE)
                if not (ok and r) then anch = false end
                a2 = math.max(a2, (os.clock() - t1) * 1000)
                task.wait(C.lw); for _, j in ipairs(l) do if not late[j] then j._ph = nil end end
                if ok and P then   -- oturan grubun servolari hemen silinir: siradaki turun bloklarina takilacak
                    ensure("DeleteTool"); local bk = 0
                    for _, j in ipairs(l) do if not late[j] and j.pp.Parent and j.pp.Anchored then j._svs = true; for _, m in ipairs({j.servo, unpack(j.ex or {})}) do if m.Parent then bk = bk + 1; task.spawn(function() pcall(function() dRF:InvokeServer(m) end); bk = bk - 1 end) end end end end
                    if nIc > 0 or g == #alt then waitFor(function() return bk == 0 end, 1.5) end
                elseif ok and nIc > 0 then   -- ic ice bloklarin servosu hemen silinir, sonraki grup rahat gelir
                    local s = {}
                    for _, j in ipairs(l) do if j._ic and not late[j] and j.pp.Parent and j.pp.Anchored then for _, m in ipairs({j.servo, unpack(j.ex or {})}) do if m.Parent then s[#s + 1] = m end end end end
                    if #s > 0 then ensure("DeleteTool"); for _, m in ipairs(s) do task.spawn(function() pcall(function() dRF:InvokeServer(m) end) end) end
                        waitFor(function() for _, m in ipairs(s) do if m.Parent then return false end end return true end, 1.5) end
                end
                bekle = bekle - 1
            end)
        end
        waitFor(function() return bekle == 0 end, 60)
        log(string.format("  TASIMA | %d blok, %d grup, %d istek | yinelenen istek %d | kilitlenmeyip sonraki tura kalan %d | en uzun bekleme sahnede %.1f, hedefte %.1f | %.2f sn", #live, G, nEn, nTek, nLate, w1, w2, os.clock() - t0))
        if P then P.nl, P.late, P.takn = #live, nLate, GENV.SPRB_TAKN or 0 end
        if izCC then
            local function oz(t) table.sort(t); if #t == 0 then return "-" end return string.format("ilk %.2f, yarisi %.2f, hepsi %.2f", t[1], t[math.ceil(#t / 2)], t[#t]) end
            local ad = {}; for k, v in pairs(IZT.yokAd) do ad[#ad + 1] = v .. " " .. k end
            local r = string.format("izin geldi: %s sn (%d blok) | izni hic gorunmeyen %d%s | atildi: %s sn | %d parti, tekrar istek %d", oz(IZT.gor), #IZT.gor, IZT.yok, #ad > 0 and " (" .. table.concat(ad, ", ", 1, math.min(3, #ad)) .. ")" or "", oz(IZT.git), IZT.dal, IZT.tek) .. (IZT.yas and string.format(" | cekilirken gonderilen %d", IZT.yas) or "") .. (IZT.uz and string.format(" | uzun beklenen %d", IZT.uz) or "")
            log("  IZIN | " .. r)
            if nLate > math.max(3, #live * 0.05) and not DN(t0) then local q = live[1] and live[1]._recSt; if q then q._izy = 4 end; GENV.SPRB_IZIN = nil; log("  IZIN | " .. nLate .. " blok dustu: 4 tur eski bekleme") end
        end
        if TKN > 0 then log(string.format("  TAKILAN | %d grupta sayi azalmadi, beklenmeden gonderildi | %s", TKN, table.concat(TKL, " ; "))) end
        if #YB > 0 then log(string.format("  TEKRAR ISTEK | %s | bunlarin %d'i 3 studdan kucuk blok", table.concat(YB, ", "), YK)) end
        if GENV.SPRB_TAKN > 8 then log(string.format("  FPS DUSUK | bu turda %d kare 55 ms'den uzun surdu", GENV.SPRB_TAKN)) end
    else
    if P then GENV.SPRB_H.tasiBekle(P) end
    local freed = GENV.SPRB_ANCHOR(ancL, false, pRF, WAIT_STATE)
    local all1 = true   -- ilk yazista butun bloklar; sonra gruplarda sadece bastaki (digerleri ona bagli)
    local function apply() for _, j in ipairs(live) do if all1 or nS(j) then pcall(function() j.pp.AssemblyLinearVelocity = Vector3.zero; j.pp.AssemblyAngularVelocity = Vector3.zero; j.pp.CFrame = j.worldCF end) end end all1 = false end
    apply()
    local fzT = GENV.SPRB_FIZ and GENV.SPRB_FIZ.bnew(live)
    hold = RunS.Heartbeat:Connect(function() if fzT and not fzT.T then pcall(GENV.SPRB_FIZ.bpre, fzT) end apply() end); activeHold = hold
    task.wait(0.1)
    local entries = {}
    for _, j in ipairs(live) do if j.servo then entries[#entries + 1] = {[1] = j.servo or j.carrier, [5] = ch, [6] = true, [7] = false, [8] = true, [9] = false} end end
    for s0 = 1, #entries, 50 do
        local part = {}
        for k = s0, math.min(s0 + 49, #entries) do part[#part + 1] = entries[k] end
        pcall(function() qrf:FireServer(part) end)
    end
    log(string.format("  TOPLU: Anchored#1 (%d blok, serbest=%s) + QueueBlocksRequest (%d servo) | %.2f sn", #list, tostring(freed), #entries, os.clock() - t0))
    -- DUZELTME: sunucu Queue isteklerini sirayla isliyor; sabit 0.8 sn'de son ~20 blok yetismiyor, sahnede sabitleniyordu
    local qw = (queueWait == 2 and C.qb or queueWaitSec()) + C.qp * #entries + 0.0005 * (#live - #entries)
    log(string.format("  TOPLU: Queue bekleme %.2f sn (%d servo)", qw, #entries))
    task.wait(qw)
    if fzT then local ok, e = pcall(GENV.SPRB_FIZ.bend, fzT); if not ok then log("FIZIK HATASI: " .. tostring(e)) end end
    ensure("PropertiesTool")
    local tA2 = os.clock()
    anch = GENV.SPRB_ANCHOR(ancL, true, pRF, WAIT_STATE)
    a2 = (os.clock() - tA2) * 1000
    task.wait(lockWait == 2 and 0.5 or C.lw)
    end
    pcall(function() hold:Disconnect() end); activeHold = nil; if P then P.tasindi = true end
    -- 6) servolari sil (istekler arka arkaya), collision ac
    ensure("DeleteTool")
    for i, j in ipairs(live) do
        if j.servo and (not j._svs or j.servo.Parent) then task.spawn(function() pcall(function() dRF:InvokeServer(j.servo) end) end) end
        for _, m in ipairs(j.ex or {}) do if m.Parent then task.spawn(function() pcall(function() dRF:InvokeServer(m) end) end) end end
        if i % C.del == 0 then task.wait(0.01) end   -- kare basina C.del Servo
    end
    cleanupBad(); if P then P.svs = true end
    local function ccOn() for _, j in ipairs(live) do if not j._ccOff then pcall(function() j.pp.CanCollide = true end) end end end
    if C.bg and ccDelay then task.delay(0.9, ccOn); task.wait(#live <= 5 and 0.1 or 0.2) else task.wait(ccDelay and 0.9 or 0.2); ccOn() end   -- yapi bloklari kapali kalir (yapi bitince toplu acilir)
    -- 7) sonuc
    local oks = {}
    for _, j in ipairs(live) do
        local d = (j.pp and j.pp.Parent) and (j.pp.Position - j.worldCF.Position).Magnitude or 1e9
        if j.pp and j.pp.Anchored and d < 1.5 then
            j.a2 = a2; j.set = "TOPLU"; oks[#oks + 1] = j
            pcall(track, j.carrier, j.pp, j.worldCF, j)
        else
            if j.lead then j._nog = true end   -- grupla gitmedi: sonraki sefer kendi tasiyicisiyla
            bad(j, string.format("hedefte degil (sapma %.1f, anchor %s)", d, tostring(j.pp and j.pp.Anchored)))
            if not j.existing and j.carrier and j.carrier.Parent then task.spawn(function() pcall(function() dRF:InvokeServer(j.carrier) end) end) end   -- eskiden tek tek beklenirdi (28 sn)
        end
    end
    -- TUR TEMIZLIGI: bu turda gelen ama kullanilmayan Servo / blok kalmasin (iki hatta otekinin bloklari da orada: en sonda temizlenir)
    if not P then
        local used, usedS, carN = {}, {}, {}
        for _, j in ipairs(jobs) do if j.cn then carN[j.cn] = true end end
        for _, j in ipairs(doneT) do used[j.carrier] = true end
        for _, j in ipairs(jobs) do if j.carrier then used[j.carrier] = true end; if j.servo then usedS[j.servo] = true end for _, m in ipairs(j.ex or {}) do usedS[m] = true end end
        local sv, bl, diag = 0, 0, {}
        for _, m in ipairs(rootB:GetChildren()) do
            if not before[m] and m.Parent and not (GENV.SPRB_SURM and GENV.SPRB_SURM[m]) then
                if carN[m.Name] and not used[m] then
                    if not usedS[m] then
                        sv = sv + 1
                        if #diag < 6 then
                            local pv = pivotPos(m)
                            if pv then
                                local l = zone.CFrame:PointToObjectSpace(pv)
                                local nb, nj = 1e9, nil
                                for _, j in ipairs(jobs) do if j.stagePos then local d = (j.stagePos - pv).Magnitude; if d < nb then nb, nj = d, j end end end
                                diag[#diag + 1] = string.format("%.0f/%.0f/%.0f en yakin is %.1f stud (%s)", l.X, l.Y, l.Z, nb, nj and nj.name or "?")
                            end
                        end
                    end
                    task.spawn(function() pcall(function() dRF:InvokeServer(m) end) end)
                elseif not used[m] then
                    local pv = pivotPos(m)
                    local l = pv and zone.CFrame:PointToObjectSpace(pv)
                    if l and l.Y > STAGE_Y - 10 then bl = bl + 1; task.spawn(function() pcall(function() dRF:InvokeServer(m) end) end) end
                end
            end
        end
        if sv + bl > 0 then log(string.format("  TUR TEMIZLIGI | eslesmeyen Servo %d, sahipsiz sahne blogu %d silindi%s", sv, bl, #diag > 0 and (" | servo yerleri: " .. table.concat(diag, "; ")) or "")) end
    end
    log(string.format("TOPLU TUR BITTI | %d/%d hedefte (ekranda) | %d tek-tek tekrar | Anchored#2 cevabi %.0f ms | sabit=%s | toplam %.2f sn",
        #oks, n, #fails, a2, tostring(anch), os.clock() - t0))
    do   -- dusuren tasiyici turu bu oturumda havuzdan cikar
        local cnt = {}
        for _, j in ipairs(live) do local cn = (j.lead or j).cn; local e = cnt[cn] or {0, 0}; cnt[cn] = e; e[2] = e[2] + 1; if not j.bad then e[1] = e[1] + 1 end end
        for nm, e in pairs(cnt) do if nm ~= "Servo" and nm ~= "Motor" and e[2] >= 3 and e[1] < e[2] * 0.7 then
            GENV.SPRB_POOLBAD[nm] = true
            log(string.format("TASIYICI | %s ile %d/%d oturdu -> bu oturumda kullanilmayacak", nm, e[1], e[2]))
            if GENV.SPRB_SPDREF then pcall(GENV.SPRB_SPDREF) end
        end end
    end
    for _, j in ipairs(doneT) do oks[#oks + 1] = j end
    return oks, fails
end

local infStop = false
local infBusy = false
-- ================= INF v1 + INF v2 (otobuild ile BIREBIR: ayni tool istekleri, sira, bekleme) =================
-- takip ENVANTER sayisina degil ISTEKLERE bakar: v1'de gonderilen/cevaplanan ScalingTool istegi.
-- DUZELTME: Data klasoru yeniden dogunca eski referans bozuluyordu (envanter 0 okunuyor, seed reddediliyordu) -> her seferinde taze oku
local function curData() return LP:FindFirstChild("Data") end
local function getBlockID(nm) local d = curData(); local e = d and d:FindFirstChild(nm); return (e and tonumber(e.Value)) or 0 end
local function isRegularBlock(n) return n:sub(-5) == "Block" end
local function infZone()
    for _, z in pairs(WS:GetChildren()) do
        if z:FindFirstChild("TeamColor") and z.TeamColor.Value == LP.TeamColor then return z end
    end
end
local function UsedOf(nm)
    local ok, u = pcall(function()
        local d0 = curData()
        local e = d0 and d0:FindFirstChild(nm)
        if not e then return nil end
        local uu = e:FindFirstChild("Used"); if uu then return uu.Value end
        return e:GetAttribute("Used")
    end)
    if ok then return u end
end
GENV.SPRB_UsedOf = UsedOf
local function equipAllTools()
    local ch = LP.Character
    if not ch or not LP:FindFirstChild("Backpack") then return end
    local names = {BuildingTool = true, PaintingTool = true, PropertiesTool = true, ScalingTool = true, DeleteTool = true, TrowelTool = true, BindTool = true}
    for _, t in pairs(LP.Backpack:GetChildren()) do if t:IsA("Tool") and names[t.Name] then pcall(function() t.Parent = ch end) end end
    task.wait(0.03)
    if GENV.SPRB_NOACT then return end   -- iki hat: oteki tur calisirken araclara dokunulmaz
    for _, t in pairs(ch:GetChildren()) do if t:IsA("Tool") then pcall(function() t:Activate() end) end end
end
local function infBlocks() local b = WS:FindFirstChild("Blocks"); return b and b:FindFirstChild(LP.Name) end

-- INF v1 canli takip (ISTEK tabanli)
local infV1 = {name = "", sent = 0, done = 0, calls = 0, have0 = 0, now = 0, state = "hazir"}
local lastInf = {name = "", amt = 0}   -- ust satirda gosterilecek: hangi blok, ne kadar dup yapildi
local infRunning = false   -- INF dup su an calisiyor mu (canli takip icin)

-- otobuild SPRB_Inv ile ayni: InvokeServer'i spawn eder, 4 sn cevap gelmezse birakir
local function inv(rf, ...)
    if not rf then return false, GENV.SPRB_T("r_norf") end
    local args = table.pack(...)
    local fin, okc, res = false, nil, nil
    task.spawn(function() okc, res = pcall(function() return rf:InvokeServer(table.unpack(args, 1, args.n)) end); fin = true end)
    local t0 = os.clock()
    while not fin do if infStop then return false, GENV.SPRB_T("r_stop") end if os.clock() - t0 > 4 then return false, GENV.SPRB_T("r_to") end task.wait(0.03) end
    return okc, res
end

local function runInfV1(name, missing)
    local folder = infBlocks()
    if not folder then log("INF v1 | arsa klasoru yok") notify(GENV.SPRB_T("n_noplot")) return end
    if not isRegularBlock(name) then log("INF v1 | " .. name .. " normal blok degil (ad 'Block' ile bitmeli)") notify(GENV.SPRB_T("n_block")) return end
    equipAllTools()
    local ch = LP.Character
    local placeTool, scaleTool = ch and ch:FindFirstChild("BuildingTool"), ch and ch:FindFirstChild("ScalingTool")
    local placeRF, scaleRF = placeTool and placeTool:FindFirstChild("RF"), scaleTool and scaleTool:FindFirstChild("RF")
    local zone = infZone()
    if not (zone and placeRF and scaleRF) then log("INF v1 | zone/BuildingTool/ScalingTool yok") notify(GENV.SPRB_T("n_notool")) return end

    local have0 = tonumber(getBlockID(name)) or 0
    local need = have0 + missing
    local calls = math.max(1, math.ceil(missing / (GENV.SPRB_INFK or 8)) + 1)   -- olculdu: istek basina 8 blok (yetmezse 4'e doner)
    local function cur() return tonumber(getBlockID(name)) or 0 end
    infV1.name, infV1.sent, infV1.done, infV1.calls, infV1.have0, infV1.now, infV1.state = name, 0, 0, calls, have0, have0, "seed bekleniyor"
    lastInf.name, lastInf.amt = name, missing
    local tInf = tick()
    log(string.format("INF v1 | %s: envanter %d, eklenecek %d (hedef %d), ScalingTool istegi %d", name, have0, missing, need, calls))

    local dupeSize = Vector3.new(251.79899597168, 1.1754999560161e-38, 298.99996948242)
    if math.abs(zone.CFrame.LookVector.X) > 0.5 then dupeSize = Vector3.new(298.99996948242, 1.1754999560161e-38, 251.79899597168) end
    local dupeCFrame = CFrame.new(zone.Position.X, -3.0000000054978e38, zone.Position.Z, 1, 0, 0, 0, 1, 0, 0, 0, 1)

    local beforeMap, nBefore = {}, 0
    for _, b in ipairs(folder:GetChildren()) do beforeMap[b] = true; nBefore = nBefore + 1 end
    log(string.format("INF v1 | seed istegi: RF=%s | arsada %d blok (once) | BuildingTool ebeveyn=%s", placeRF:GetFullName(), nBefore, (placeTool and placeTool.Parent and placeTool.Parent.Name) or "yok"))
    local sd = {t0 = tick()}
    task.spawn(function() sd.ok, sd.res = pcall(function() return placeRF:InvokeServer(name, getBlockID(name), zone, CFrame.new(0, -3.0000000054978e38, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1), true) end); sd.fin = true end)
    local dupBlock, tSeed = nil, tick()
    while not dupBlock and tick() - tSeed < 150 and not infStop do
        if not sd.fin and tick() - sd.t0 < 300 then tSeed = tick() end   -- 150 sn, istek cevaplaninca saymaya baslar
        if sd.fin and not sd.said then sd.said = true; log(string.format("INF v1 | seed InvokeServer sonuc: %s (%s) | %.1f sn", tostring(sd.ok), tostring(sd.res), tick() - sd.t0)) end
        for _, b in ipairs(folder:GetChildren()) do
            if not beforeMap[b] and b.Name:gsub("%d+$", "") == name then dupBlock = b break end
        end
        if sd.fin and not sd.finT then sd.finT = tick() end
        if not dupBlock and GENV.SPRB_NOACT and ((sd.finT and tick() - sd.finT > 2) or tick() - sd.t0 > 12) then break end
        if not dupBlock then task.wait(0.1) end
    end
    if not dupBlock then
        infV1.state = "seed gelmedi"; GENV.SPRB_INFYOK = true
        if GENV.SPRB_NOACT then log(string.format("INF v1 | %s: uretim blogu gelmedi (%.1f sn), beklenmeden devam", name, tick() - sd.t0)) return false end
        -- TESHIS: ne degisti? yeni gelen butun bloklarin adlari (ilk 8)
        local news, nNow = {}, 0
        for _, b in ipairs(folder:GetChildren()) do
            nNow = nNow + 1
            if not beforeMap[b] then news[#news + 1] = b.Name end
        end
        log(string.format("INF v1 | %s: uretim blogu 150 sn icinde gelmedi | arsada %d->%d blok | yeni gelenler: %s",
            name, nBefore, nNow, #news > 0 and table.concat(news, ",", 1, math.min(8, #news)) or "YOK (hic yeni blok gelmedi)"))
        notify(GENV.SPRB_T("n_noprod")) return false
    end
    infSeeds[#infSeeds + 1] = dupBlock
    log(string.format("INF v1 | uretim blogu geldi (%.2f sn), %d ScalingTool istegi gonderiliyor", tick() - tSeed, calls))
    infV1.state = "istek gonderiliyor"
    local done, inflight, sent = 0, 0, 0
    local tSend = tick()
    -- DUZELTME (sayac donmasi): hepsini ayni anda firlatma; en fazla MAX_INFLIGHT istek havada kalsin.
    -- Boyle buyuk INF'te (on binlerce istek) oyun thread'i bogulmuyor, sayac canli ilerliyor.
    local MAX_INFLIGHT = GENV.SPRB_INFLIM or 400
    -- en hizli "havadaki istek" sayisi isin icinde bulunur (200-800): her 1500 cevapta hiz olculur
    local TN = {t = tick(), d = 0, best = 0, bl = MAX_INFLIGHT, dir = 1.4}
    local function tune(dn)
        if dn - TN.d < 1500 then return end
        local r = (dn - TN.d) / math.max(0.01, tick() - TN.t)
        TN.t = tick(); TN.d = dn; TN.n = (TN.n or 0) + 1
        if r > TN.best * 1.05 then TN.best = r; TN.bl = MAX_INFLIGHT
        else TN.dir = 1 / TN.dir; TN.best = TN.best * 0.97 end   -- iyilesmedi: ters yone
        MAX_INFLIGHT = math.clamp(math.floor((r >= TN.best and MAX_INFLIGHT or TN.bl) * TN.dir), 200, 800)
        TN.r = r
    end
    local lastProg, lastDone, STALL = tick(), 0, 12
    while sent < calls and not infStop do
        while inflight < MAX_INFLIGHT and sent < calls and not infStop do
            sent = sent + 1
            inflight = inflight + 1
            infV1.sent = sent
            task.spawn(function()
                pcall(function() scaleRF:InvokeServer(dupBlock, dupeSize, dupeCFrame) end)
                inflight = inflight - 1
                done = done + 1
                infV1.done = done
            end)
        end
        -- parti dolunca biraz bosalmasini bekle (UI nefes alir, sayac guncellenir)
        infV1.now = cur(); tune(done)
        if done ~= lastDone then lastDone = done; lastProg = tick() elseif tick() - lastProg >= STALL then break end
        task.wait(0.03)
    end
    local sendT = tick() - tSend
    if TN.n and TN.n >= 3 then GENV.SPRB_INFLIM = TN.bl; log(string.format("INF v1 | hiz: ortalama %.0f istek/sn, en iyi %.0f (havada %d)", done / math.max(0.01, sendT), TN.best, TN.bl)) end
    local tw = tick()
    lastDone, lastProg = done, tick()
    while inflight > 0 and not infStop do
        if done ~= lastDone then lastDone = done lastProg = tick() end
        if tick() - lastProg >= STALL then break end
        infV1.now = cur()
        task.wait(0.05)
    end
    local fin = cur()
    infV1.done, infV1.now, infV1.state = done, fin, (inflight > 0 and "cevapsiz kaldi" or "bitti")
    log(string.format("INF v1 | %s: %d istek (gonderme %.1f sn), CEVAPLANAN %d/%d, cevap bekleme %.1f sn%s | envanter once %d, sonra %d, hedef %d | toplam %.1f sn",
        name, calls, sendT, done, calls, tick() - tw, inflight > 0 and string.format(" (%d cevap gelmedi)", inflight) or "",
        have0, fin, need, tick() - tInf))
    notify(GENV.SPRB_T("n_inf1", name, done, calls))
    task.wait(0.6)   -- sunucu INF kuyrugunu bitirsin, hemen arkasindan yerlestirme gelmesin
    pcall(equipAllTools)
    return true
end

-- ---- INF v2 (otobuild SPRB_InfV2_Ctx / Dup / Place birebir) ----
local function v2Ctx()
    local zone = infZone(); if not zone then return nil end
    local mb = infBlocks(); if not mb then return nil end
    local sz = zone.Size
    local useZ = (sz.Z >= sz.X)
    local depth = useZ and sz.Z or sz.X
    local wide = useZ and sz.X or sz.Z
    local c = {zone = zone, myBlocks = mb, useZ = useZ, depth = depth, wide = wide}
    c.STAGE = -(depth / 2 - 1); c.MIRROR_OFF = 0.8; c.DETECT_MARGIN = 0.4; c.halfWide = wide / 2
    function c.stageLocal(a, y, s) if useZ then return CFrame.new(a, y, s) else return CFrame.new(s, y, a) end end
    function c.depthL(b)
        local ok, p = pcall(function() return b:GetPivot().Position end)
        if not ok or not p then return nil end
        local lp = zone.CFrame:ToObjectSpace(CFrame.new(p))
        return useZ and lp.Z or lp.X
    end
    function c.snap() local m = {} for _, b in ipairs(mb:GetChildren()) do m[b] = true end return m end
    function c.newOf(nm, before) local t = {} for _, b in ipairs(mb:GetChildren()) do if not before[b] and b.Name == nm then t[#t + 1] = b end end return t end
    function c.outsideCopies(nm)
        local t, thr = {}, c.STAGE - c.DETECT_MARGIN
        for _, b in ipairs(mb:GetChildren()) do if b.Name == nm then local d = c.depthL(b); if d and d < thr then t[#t + 1] = b end end end
        return t
    end
    function c.waitCount(fn, target, timeout)
        local tw = os.clock()
        while fn() < target and (os.clock() - tw) < timeout and not infStop do task.wait(0.04) end
        return fn()
    end
    function c.equip(name)
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        local bp = LP:FindFirstChild("Backpack")
        local t = (LP.Character and LP.Character:FindFirstChild(name)) or (bp and bp:FindFirstChild(name))
        if t and h then pcall(function() h:EquipTool(t) end); task.wait(0.02) end
        return LP.Character and LP.Character:FindFirstChild(name)
    end
    function c.toolRF(name, rfName) local t = c.equip(name); return t and t:FindFirstChild(rfName or "RF") end
    function c.toolSwitch() c.equip("BuildingTool") end
    function c.propRF() local pt = c.equip("PropertiesTool"); return pt and pt:FindFirstChild("SetPropertieRF") end
    function c.deleteRF()
        local bp = LP:FindFirstChild("Backpack")
        local dt = (bp and bp:FindFirstChild("DeleteTool")) or (LP.Character and LP.Character:FindFirstChild("DeleteTool"))
        return dt and dt:FindFirstChild("RF")
    end
    return c
end

local function runInfV2Dup(nm, eksik, free)
    local c = v2Ctx()
    if not c then log("INF v2 | baglam kurulamadi (zone/arsa yok)") notify(GENV.SPRB_T("n_noplot")) return end
    local owned = tonumber(getBlockID(nm)) or 0
    if owned < 2 then log(string.format("INF v2 | %s: sahip<2 (%d), dup olamaz", nm, owned)) notify(GENV.SPRB_T("n_min2")) return end
    log(string.format("INF v2 | FAZ 1 | %s: sahip %d, istenen kopya %d | zone %.1f x %.1f useZ=%s STAGE=%.1f", nm, owned, eksik, c.zone.Size.X, c.zone.Size.Z, tostring(c.useZ), c.STAGE))
    local PWAIT, RETRY_WAIT, MIRROR_RETRY = 0.9, 0.3, 3
    local N = math.max(1, math.floor((free or owned) / 2))   -- free: elde GERCEKTEN bos olan (otomatik cagri)
    infV1.name, infV1.calls, infV1.sent, infV1.done, infV1.state = nm, eksik, 0, 0, "v2"
    local maxTur = math.max(20, math.ceil(eksik / N) + 10)
    local guard, bosTur = 0, 0
    local start = #c.outsideCopies(nm)
    local target = start + eksik
    log(string.format("INF v2 | %s: tur siniri %d, tur basi ~%d kopya, disarda zaten %d", nm, maxTur, N, start))
    while #c.outsideCopies(nm) < target and not infStop and guard < maxTur do
        guard += 1
        local placeRF = c.toolRF("BuildingTool", "RF")
        if not placeRF then log("INF v2 | BuildingTool RF yok, duruldu") break end
        local before = c.snap()
        local thisN = math.max(1, math.min(N, target - #c.outsideCopies(nm)))
        for k = 1, thisN do
            local y = 12000 + (((guard * N + k) * 6133) % 80000)
            local a = math.random(-math.floor(c.halfWide) + 6, math.floor(c.halfWide) - 6)
            local lcf = c.stageLocal(a, y, c.STAGE)
            local wcf = c.zone.CFrame:ToWorldSpace(lcf)
            task.spawn(function() pcall(function() placeRF:InvokeServer(nm, owned, c.zone, lcf, true, wcf, false) end) end)
            task.wait(0.005)
        end
        c.waitCount(function() return #c.newOf(nm, before) end, thisN, PWAIT)
        local origs = c.newOf(nm, before)
        if #origs == 0 then
            bosTur += 1
            if bosTur >= 4 then log("INF v2 | staging gelmedi, duruldu") break end
            c.toolSwitch()
        else
            local haveBefore = #c.outsideCopies(nm)
            local tt = c.equip("TrowelTool")
            local trowelRF = tt and tt:FindFirstChild("OperationRF")
            local sx, syy, szz, cn = 0, 0, 0, 0
            for _, m in ipairs(origs) do
                local ok, p = pcall(function() return c.zone.CFrame:ToObjectSpace(m:GetPivot()) end)
                if ok and p then sx += (c.useZ and p.X or p.Z); syy += p.Y; szz += (c.useZ and p.Z or p.X); cn += 1 end
            end
            local aw = cn > 0 and sx / cn or 0
            local by = cn > 0 and syy / cn or 12000
            local dc = cn > 0 and szz / cn or c.STAGE
            local a2 = c.zone.CFrame:ToWorldSpace(c.stageLocal(aw, by, dc))
            local a3 = c.zone.CFrame:ToWorldSpace(c.stageLocal(aw, by, dc - c.MIRROR_OFF) * CFrame.Angles(0, math.pi, 0))
            local tries = 0
            repeat
                if trowelRF then pcall(function() trowelRF:InvokeServer(origs, a2, a3, "Mirror") end) end
                c.waitCount(function() return #c.outsideCopies(nm) end, haveBefore + #origs, RETRY_WAIT)
                tries += 1
            until (#c.outsideCopies(nm) >= haveBefore + #origs) or (tries > MIRROR_RETRY) or infStop
            local drf = c.deleteRF()
            if drf then
                for _, m in ipairs(origs) do
                    local d = m and m.Parent and c.depthL(m)
                    local isOrig = (not d) or (d >= c.STAGE - c.DETECT_MARGIN)
                    if m and m.Parent and isOrig then task.spawn(function() pcall(function() drf:InvokeServer(m) end) end); task.wait(0.005) end
                end
            end
            c.toolSwitch()
            infV1.done = math.min(eksik, #c.outsideCopies(nm) - start)
            log(string.format("INF v2 | %s: tur %d, disarda %d/%d (ayna denemesi %d)", nm, guard, #c.outsideCopies(nm) - start, eksik, tries))
            if #c.outsideCopies(nm) <= haveBefore then
                bosTur += 1
                if bosTur >= 4 then log("INF v2 | 4 tur kopya artmadi, duruldu") break end
            else bosTur = 0 end   -- DUZELTME: sayac sadece kopya ARTINCA sifirlanir (eskiden her tur sifirlaniyor, hic durmuyordu)
        end
    end
    equipAllTools()
    local got = #c.outsideCopies(nm) - start
    log(string.format("INF v2 | FAZ 1 bitti | %s: %d/%d kopya disarida (toplam disarda %d), %d tur", nm, got, eksik, #c.outsideCopies(nm), guard))
    notify(GENV.SPRB_T("n_inf2", nm, got, eksik))
end

local function runInfV2Place(nm)
    local c = v2Ctx()
    if not c then log("INF v2 | FAZ 2 | baglam yok") return end
    local copies = c.outsideCopies(nm)
    if #copies == 0 then log("INF v2 | FAZ 2 | " .. nm .. ": disarida kopya yok") notify(GENV.SPRB_T("n_nocopy")) return end
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local look = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z).Unit
    local right = Vector3.new(-look.Z, 0, look.X)
    local okS, ext = pcall(function() return copies[1]:GetExtentsSize() end)
    local sz = okS and ext or Vector3.new(4, 4, 4)
    local step = math.max(sz.X, sz.Z) + 1
    local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = {LP.Character}
    local function inZone(p) local l = c.zone.CFrame:PointToObjectSpace(p) return math.abs(l.X) <= c.zone.Size.X / 2 - 1 and math.abs(l.Z) <= c.zone.Size.Z / 2 - 1 end
    local tt2 = c.equip("TrowelTool")
    local moveRF = tt2 and tt2:FindFirstChild("OperationRF")
    if not moveRF then log("INF v2 | FAZ 2 | TrowelTool OperationRF yok") return end
    log(string.format("INF v2 | FAZ 2 | %s: %d kopya karakterin onune tasiniyor (adim %.1f)", nm, #copies, step))
    local tasinan, atlanan = 0, 0
    for i, cc in ipairs(copies) do
        if infStop then break end
        local col, row = (i - 1) % 10, math.floor((i - 1) / 10)
        local base = hrp.Position + look * (8 + row * step) + right * ((col - 4.5) * step)
        local hit = WS:Raycast(base + Vector3.new(0, 40, 0), Vector3.new(0, -120, 0), rp)
        local p = hit and (hit.Position + Vector3.new(0, sz.Y / 2, 0)) or base
        if not inZone(p) then atlanan += 1 continue end
        local okc, cur = pcall(function() return cc:GetPivot() end)
        if okc and cur and cc.Parent then
            local dst = CFrame.new(p, p + look)
            pcall(function() moveRF:InvokeServer({cc}, cur, dst, "Move") end)
            rp.FilterDescendantsInstances = {LP.Character, cc}
            tasinan += 1
            task.wait(0.03)
        end
    end
    c.equip("BuildingTool"); task.wait(0.4)
    c.equip("TrowelTool"); task.wait(0.03)
    c.equip("BuildingTool"); task.wait(0.4)
    log(string.format("INF v2 | FAZ 2 | %s: tasinan %d, arsa disi atlanan %d | COMMIT, Used %s | sahip %s", nm, tasinan, atlanan, tostring(UsedOf(nm)), tostring(getBlockID(nm))))
    notify(GENV.SPRB_T("n_moved", nm, tasinan))
end

local function deleteCopies(nm)
    local c = v2Ctx(); if not c then return end
    local drf = c.deleteRF(); if not drf then return end
    local n = 0
    for _, m in ipairs(c.outsideCopies(nm)) do task.spawn(function() pcall(function() drf:InvokeServer(m) end) end); n += 1; task.wait(0.01) end
    log(string.format("INF v2 | %s: disaridaki %d kopya silindi", nm, n))
    notify(GENV.SPRB_T("n_deleted", n))
end


-- ===== OTOMATIK INF: Boyut/Klon/Yerlestirme envanteri yetmezse eksik blogu uretir =====
-- Kural (olculdu): bir blogun tukettigi miktar = hacim / taban_hacmi. Musait = Value - Used.
autoInfEnsure = function(nm, targetSize, oldSize)
    if not isRegularBlock(nm) then return end   -- ozel esya INF v1 ile dolmaz (Servo/Portal vb.)
    local bp = RepS:FindFirstChild("BuildingParts"); local tpl = bp and bp:FindFirstChild(nm)
    local tpp = tpl and (tpl:FindFirstChild("PPart") or tpl.PrimaryPart)
    local bs = (tpp and tpp.Size) or Vector3.new(2, 2, 2)
    local baseVol = bs.X * bs.Y * bs.Z; if baseVol <= 0 then baseVol = 8 end
    local function vv(sz) return sz and (sz.X * sz.Y * sz.Z) or 0 end
    local needExtra = math.ceil((vv(targetSize) - vv(oldSize)) / baseVol)
    if needExtra <= 0 then return end
    local avail = (tonumber(ownedOf(nm)) or 0) - (tonumber(UsedOf(nm)) or 0)
    if avail >= needExtra then return end
    -- otobuild ile ayni: eksik kadar INF uret, tek pass. Sinir/uyari yok.
    -- otobuild ile birebir: eksik = ihtiyac - envanter (otobuild 7206 istek gonderip basariyla kuruyor; sel degil, seed sorunu)
    local missing = needExtra - (tonumber(ownedOf(nm)) or 0)
    if missing < 1 then missing = 1 end
    log(string.format("AUTO-INF | %s: gereken %d slot, envanter %d -> INF eksik %d (otobuild gibi)", nm, needExtra, tonumber(ownedOf(nm)) or 0, missing))
    GENV.SPRB_RunInf(nm, missing, "AUTO-INF")
end
-- OTOMATIK INF CALISTIRICI: ayardaki yonteme gore (v1 / v2 / KAPALI); yedek yontem YOK
GENV.SPRB_RunInf = function(nm, missing, tag)
    local mode = isRegularBlock(nm) and "v1" or "v2"   -- blok: v1 HER ZAMAN acik; esya: cogaltma
    if mode == "off" then log(string.format("%s (KAPALI) | %s: %d eksik, INF kapali -> uretilmedi", tag or "AUTO-INF", nm, missing)) return end
    if mode == "v1" and not isRegularBlock(nm) then log(string.format("%s (v1) | %s: blok degil, v1 calismaz (v2 secilebilir)", tag or "AUTO-INF", nm)) return end
    log(string.format("%s (%s) | %s: %d uretiliyor", tag or "AUTO-INF", mode, nm, missing))
    infRunning = true; infActive = true
    local okI, eI
    if mode == "v2" then okI, eI = pcall(runInfV2Dup, nm, missing) else okI, eI = pcall(runInfV1, nm, missing) end
    if not okI then log("INF HATA: " .. tostring(eI)) end
    infRunning = false; infActive = false
end
-- ===== INF v2 CEKIRDEK: kopyalar disarida hedefteki duzende dizilir, grup halinde tasinir; oturmayan tek tek duzeltilir =====
;(function()
    local E = GENV.SPRB_ETA
    local V = {flip = true}   -- olculdu (oyun): Mirror sirayi ters ceviriyor, dizilim bastan ters kurulur
    GENV.SPRB_V2 = V
    local function stop() return GENV.SPRB_HALT or infStop end
    local function ppOf(m) return m and m.Parent and m:FindFirstChild("PPart") end
    V.delete = function(c, list)
        local drf = c.deleteRF()
        if not drf then return end
        for i, m in ipairs(list) do
            if m.Parent then task.spawn(function() pcall(function() drf:InvokeServer(m) end) end) end
            if i % 10 == 0 then task.wait() end
        end
    end
    V.outNew = function(c, nm, pre)
        local t = {}
        for _, m in ipairs(c.outsideCopies(nm)) do if not pre[m] then t[#t + 1] = m end end
        return t
    end
    -- hedefler -> dilimler (ayni derinlik + ayni dama grubu); her dilim disarida ayri yukseklikte, tek duzlemde
    V.plan = function(c, nm, jobs, gr, noflip)
        local ib = GENV.SPRB_ItemBox(nm)
        local bs = ib and ib.size or blockSize(nm)
        local base = jobs[1].worldCF
        local span = math.max(8, 2 * c.halfWide - 24)
        local x0 = 1e9
        local rel = {}
        for i, j in ipairs(jobs) do
            local r = base:ToObjectSpace(j.worldCF)
            local same = r.LookVector.Z < -0.999 and r.UpVector.Y > 0.999
            rel[i] = {x = r.Position.X, y = r.Position.Y, z = r.Position.Z, same = same}
            if same then x0 = math.min(x0, r.Position.X) end
        end
        local slabs, order = {}, {}
        for i, j in ipairs(jobs) do
            local r = rel[i]
            local key, seg = "s" .. i, 0
            if r.same then
                seg = math.floor((r.x - x0) / span)
                local ix, iy = math.floor((r.x - x0) / math.max(bs.X, 0.1) + 0.5), math.floor(r.y / math.max(bs.Y, 0.1) + 0.5)
                local g = (gr == 2 and (ix + iy) % 2) or (gr == 4 and (ix % 2) + 2 * (iy % 2)) or 0
                key = math.floor(r.z * 20 + 0.5) .. "/" .. seg .. "/" .. g
            end
            local s = slabs[key]
            if not s then s = {jobs = {}, lo = 1e9, hi = -1e9}; slabs[key] = s; order[#order + 1] = s end
            s.jobs[#s.jobs + 1] = {j = j, a = r.same and (r.x - x0 - seg * span - span / 2) * ((V.flip and not noflip) and -1 or 1) or 0, y = r.same and r.y or 0}
            s.lo = math.min(s.lo, r.same and r.y or 0); s.hi = math.max(s.hi, r.same and r.y or 0)
        end
        local y, flat, gap = 12000, {}, math.max(bs.X, bs.Y, bs.Z) + 8
        for _, s in ipairs(order) do
            s.y0 = y - gap / 2; s.y1 = y + (s.hi - s.lo) + gap / 2
            for _, e in ipairs(s.jobs) do e.y = y + e.y - s.lo; flat[#flat + 1] = e end
            y = y + (s.hi - s.lo) + gap
        end
        return order, flat
    end
    -- cogaltma: her tur elde bos olanin yarisi kadar; 4 tur ust uste kopya artmazsa durur
    V.dup = function(c, nm, flat, av)
        V.mir = true
        local pre = {}
        for _, m in ipairs(c.outsideCopies(nm)) do pre[m] = true end
        local N = math.max(1, math.floor(av / 2))
        local idx, zero, round, t0 = 1, 0, 0, os.clock()
        E.v2 = {stage = "dup", k = 0, n = #flat, t0 = t0, more = V.more}
        while idx <= #flat and zero < 4 and not stop() do
            round = round + 1
            local placeRF = c.toolRF("BuildingTool", "RF")
            if not placeRF then log("INF v2 | BuildingTool RF yok, duruldu") break end
            local before, have0 = c.snap(), #V.outNew(c, nm, pre)
            local cnt = math.min(N, #flat - idx + 1)
            local owned = getBlockID(nm)
            for k = idx, idx + cnt - 1 do
                local e = flat[k]
                local lcf = c.stageLocal(e.a, e.y, c.STAGE)
                if not c.useZ then lcf = lcf * CFrame.Angles(0, -math.pi / 2, 0) end
                local wcf = c.zone.CFrame:ToWorldSpace(lcf)
                task.spawn(function() pcall(function() placeRF:InvokeServer(nm, owned, c.zone, lcf, true, wcf, false) end) end)
                if (k - idx) % 20 == 19 then task.wait() end
            end
            c.waitCount(function() return #c.newOf(nm, before) end, cnt, 0.9)
            local origs = c.newOf(nm, before)
            local got = have0
            if #origs > 0 then
                local tt = c.equip("TrowelTool")
                local tRF = tt and tt:FindFirstChild("OperationRF")
                local sy, sd, sa, cn = 0, 0, 0, 0
                for _, m in ipairs(origs) do
                    local p = c.zone.CFrame:ToObjectSpace(m:GetPivot())
                    sy = sy + p.Position.Y; sd = sd + (c.useZ and p.Position.Z or p.Position.X); sa = sa + (c.useZ and p.Position.X or p.Position.Z); cn = cn + 1
                end
                for try = 1, 4 do
                    -- ilk 2 deneme sabit merkez (butun turlar ayni duzende kalsin), sonra parcalarin kendi merkezi
                    local aw = try <= 2 and 0 or sa / cn
                    local a2 = c.zone.CFrame:ToWorldSpace(c.stageLocal(aw, sy / cn, sd / cn))
                    local a3 = c.zone.CFrame:ToWorldSpace(c.stageLocal(aw, sy / cn, sd / cn - c.MIRROR_OFF) * CFrame.Angles(0, math.pi, 0))
                    if tRF then inv(tRF, origs, a2, a3, "Mirror") end
                    got = c.waitCount(function() return #V.outNew(c, nm, pre) end, have0 + #origs, 0.3)
                    if got > have0 or stop() then break end
                end
                local del = {}
                for _, m in ipairs(origs) do
                    local d = m.Parent and c.depthL(m)
                    if d and d >= c.STAGE - c.DETECT_MARGIN then del[#del + 1] = m end
                end
                V.delete(c, del)
            end
            c.toolSwitch()
            if got > have0 then zero = 0; idx = idx + cnt else zero = zero + 1 end
            E.v2.k = math.min(#flat, got)
        end
        local copies = V.outNew(c, nm, pre)
        local dt = os.clock() - t0
        if #copies > 0 then E.rDup = #copies / dt end
        log(string.format("INF v2 | cogaltma: %d/%d kopya, %d tur (turda %d), %.1f sn%s", #copies, #flat, round, N, dt, zero >= 4 and " | 4 tur kopya artmadi, DURDU" or ""))
        return copies, dt
    end
    -- YENI COGALTMA: elde kac varsa hepsi konur -> tek istekle arsa disina -> envanter 0 olunca arac birak-al -> tekrar
    V.cyc = function(c, nm, flat)
        local T = GENV.SPRB_TRW
        if T.way == false then return nil end
        V.mir = false
        local pre = {}
        for _, m in ipairs(c.outsideCopies(nm)) do pre[m] = true end
        local idx, zero, round, t0, tRef = 1, 0, 0, os.clock(), 0
        E.v2 = {stage = "dup", k = 0, n = #flat, t0 = t0, more = V.more}
        local shift = c.stageLocal(0, 0, -(c.depth / 2 + 60))
        while idx <= #flat and zero < 3 and not stop() do
            local av = GENV.SPRB_Avail(nm)
            if av <= 0 then
                local r0 = os.clock()
                av = GENV.SPRB_InvEnsure({[nm] = 1})[nm] or 0
                tRef = tRef + os.clock() - r0
            end
            if av <= 0 then zero = zero + 1
            else
                round = round + 1
                local cnt = math.min(av, #flat - idx + 1, 100)
                local placeRF = c.toolRF("BuildingTool", "RF")
                if not placeRF then break end
                local before, owned, sent = c.snap(), getBlockID(nm), {}
                for k = idx, idx + cnt - 1 do sent[#sent + 1] = flat[k] end
                T.par(sent, GENV.SPRB_SPD.lim, function(e)
                    local lcf = c.stageLocal(e.a, e.y, 0)
                    if not c.useZ then lcf = lcf * CFrame.Angles(0, -math.pi / 2, 0) end
                    placeRF:InvokeServer(nm, owned, c.zone, lcf, true, c.zone.CFrame:ToWorldSpace(lcf), false)
                end)
                c.waitCount(function() return #c.newOf(nm, before) end, cnt, 1.2)
                local new = c.newOf(nm, before)
                if #new == 0 then zero = zero + 1; c.toolSwitch()
                else
                    local function isOut() for _, m in ipairs(new) do local d = m.Parent and c.depthL(m); if d and d > -(c.depth / 2 + 5) then return false end end return true end
                    local from = c.zone.CFrame * c.stageLocal(0, 12000, 0)
                    equipAllTools()
                    if not T.learn(c.zone, new, from, c.zone.CFrame * shift * CFrame.new(0, 12000, 0), isOut) then
                        V.delete(c, new)
                        if T.way == false then log("INF | yeni cogaltma: disari cikarilamadi -> aynalama yontemi"); return nil end
                        zero = zero + 1
                    else zero = 0; idx = idx + cnt end
                end
                E.v2.k = math.min(#flat, idx - 1)
            end
        end
        local copies = V.outNew(c, nm, pre)
        local dt = os.clock() - t0
        if #copies > 0 then E.rDup = #copies / dt end
        log(string.format("INF | cogaltma (elde kac varsa): %d/%d kopya, %d tur, %.1f sn (envanter tazeleme %.1f sn)%s", #copies, #flat, round, dt, tRef, zero >= 3 and " | envanter gelmedi, DURDU" or ""))
        return copies, dt
    end
    -- kopya kumesini hedef kumesine oturtan tek hareketi bulur: {{kopya, is}, ...}, kaynak, hedef
    V.match = function(cps, jobs)
        local grid = {}
        local function key(p, dx, dy, dz) return (math.floor(p.X) + dx) .. "," .. (math.floor(p.Y) + dy) .. "," .. (math.floor(p.Z) + dz) end
        for _, j in ipairs(jobs) do local k = key(j.worldCF.Position, 0, 0, 0); grid[k] = grid[k] or {}; table.insert(grid[k], j) end
        local c1 = ppOf(cps[1])
        if not c1 then return {}, nil, nil end
        local src = c1.CFrame
        -- uzaktaki kopyalar once denenir: yanlis kaydirma hemen elenir
        local rc = {}
        for _, m in ipairs(cps) do local p = ppOf(m); if p then local r = src:ToObjectSpace(p.CFrame); rc[#rc + 1] = {m = m, r = r, d = r.Position.Magnitude} end end
        table.sort(rc, function(x, y) return x.d > y.d end)
        local function try(to, strict)
            local used, pairsL = {}, {}
            for _, e in ipairs(rc) do
                local t, hit = to * e.r, nil
                for dx = -1, 1 do for dy = -1, 1 do for dz = -1, 1 do
                    if not hit then for _, j in ipairs(grid[key(t.Position, dx, dy, dz)] or {}) do
                        if not used[j] and (j.worldCF.Position - t.Position).Magnitude < 0.12 and j.worldCF.LookVector:Dot(t.LookVector) > 0.999 and j.worldCF.UpVector:Dot(t.UpVector) > 0.999 then hit = j break end
                    end end
                end end end
                if hit then used[hit] = true; pairsL[#pairsL + 1] = {e.m, hit} elseif strict then return nil end
            end
            return pairsL
        end
        for _, j in ipairs(jobs) do   -- hepsi birden oturuyor mu
            local p = try(j.worldCF, true)
            if p then return p, src, j.worldCF end
        end
        local best, bestTo = {}, nil   -- hayir: en cok oturan kaydirma
        for q = 1, math.min(#jobs, 20) do
            local p = try(jobs[q].worldCF, false)
            if #p > #best then best, bestTo = p, jobs[q].worldCF end
        end
        return best, src, bestTo
    end
    local function inPlace(m, j) local p = ppOf(m); return p and (p.Position - j.worldCF.Position).Magnitude < 1.5 end
    -- tasima: mode 1 tek tek, 2 dortlu paket, 3 dizili (dilim basina tek istek)
    V.move = function(c, copies, slabs, mode)
        local t0 = os.clock()
        local n = 0
        for _, s in ipairs(slabs) do n = n + #s.jobs end
        E.v2 = {stage = "move", k = 0, n = math.min(n, #copies), t0 = t0, more = V.more}
        local tt = c.equip("TrowelTool")
        local tRF = tt and tt:FindFirstChild("OperationRF")
        if not tRF then log("INF v2 | TrowelTool OperationRF yok") return {}, 0, os.clock() - t0 end
        local out, req, taken, took = {}, 0, {}, {}
        local function single(m, j)
            local p = ppOf(m)
            if p then inv(tRF, {m}, p.CFrame, j.worldCF, "Move"); req = req + 1 end
        end
        local groupOK = mode >= 2 and V.groupBad ~= true
        for _, s in ipairs(slabs) do
            if stop() then break end
            local cps, js = {}, {}
            for _, m in ipairs(copies) do
                if not took[m] and m.Parent then
                    local y = c.zone.CFrame:PointToObjectSpace(m:GetPivot().Position).Y
                    if y >= s.y0 and y < s.y1 then cps[#cps + 1] = m end
                end
            end
            for _, e in ipairs(s.jobs) do js[#js + 1] = e.j end
            while groupOK and #cps > 1 and #js > 1 and not stop() do
                local pr, from, to = V.match(cps, js)
                if V.mir and not V.flipSeen and #cps == #js and #cps > 2 then   -- oyunun aynasi sirayi ters ceviriyorsa sonraki dizilim ters kurulur
                    V.flipSeen = true
                    if #pr < #cps then V.flip = not V.flip; log(string.format("INF v2 | dizilim tek parca oturmadi (%d/%d) -> sonraki sefer ters dizilecek", #pr, #cps)) end
                end
                if #pr < 2 then break end
                local cap = mode == 2 and 4 or 250
                for s0 = 1, #pr, cap do
                    local models = {}
                    for k = s0, math.min(s0 + cap - 1, #pr) do models[#models + 1] = pr[k][1] end
                    inv(tRF, models, from, to, "Move"); req = req + 1
                    if not V.groupSeen then   -- ilk grup: gercekten birlikte ve dogru yere gitti mi
                        V.groupSeen = true
                        local function good() local g = 0 for k = s0, math.min(s0 + cap - 1, #pr) do if inPlace(pr[k][1], pr[k][2]) then g = g + 1 end end return g end
                        waitFor(function() return good() == #models end, 1.0)
                        local g = good()
                        log(string.format("INF v2 | ilk toplu tasima: %d kopya tek istekte -> %d yerinde", #models, g))
                        if g < #models then groupOK = false; V.groupBad = true; log("INF v2 | toplu tasima tutmadi -> tek tek tasimaya gecildi") break end
                    end
                    E.v2.k = math.min(E.v2.n, #out + math.min(s0 + cap - 1, #pr))
                end
                for _, p in ipairs(pr) do took[p[1]] = true; taken[p[2]] = true; out[#out + 1] = p end
                if not groupOK then
                    task.wait(0.2)
                    for _, p in ipairs(pr) do if stop() then break end; if not inPlace(p[1], p[2]) then single(p[1], p[2]) end end
                end
                local c2, j2 = {}, {}
                for _, m in ipairs(cps) do if not took[m] then c2[#c2 + 1] = m end end
                for _, j in ipairs(js) do if not taken[j] then j2[#j2 + 1] = j end end
                cps, js = c2, j2
                if #pr < 2 then break end
            end
            for i = 1, math.min(#cps, #js) do
                if stop() then break end
                single(cps[i], js[i]); took[cps[i]] = true; taken[js[i]] = true; out[#out + 1] = {cps[i], js[i]}
                E.v2.k = math.min(E.v2.n, #out)
            end
        end
        -- dilimi tutmayan kopyalar + bos kalan hedefler
        local lc, lj = {}, {}
        for _, m in ipairs(copies) do if not took[m] and m.Parent then lc[#lc + 1] = m end end
        for _, s in ipairs(slabs) do for _, e in ipairs(s.jobs) do if not taken[e.j] then lj[#lj + 1] = e.j end end end
        for i = 1, math.min(#lc, #lj) do if stop() then break end; single(lc[i], lj[i]); took[lc[i]] = true; out[#out + 1] = {lc[i], lj[i]} end
        waitFor(function() for _, p in ipairs(out) do if not inPlace(p[1], p[2]) then return false end end return true end, 0.6)
        local dt = os.clock() - t0
        if #out > 0 then E.rMove = #out / dt end
        local extra = {}
        for _, m in ipairs(copies) do if not took[m] and m.Parent then extra[#extra + 1] = m end end
        V.delete(c, extra)   -- bu calismada uretilip kullanilmayan kopya disarida kalmasin
        log(string.format("INF v2 | tasima (yol %d): %d kopya, %d istek, %.1f sn", mode, #out, req, dt))
        return out, req, dt
    end
    V.commit = function(c) c.equip("BuildingTool"); task.wait(0.4); c.equip("TrowelTool"); task.wait(0.03); c.equip("BuildingTool"); task.wait(0.4) end
end)()
-- INF v2 EN BASTA: kuyruktaki esya ihtiyaci > elde bos olan ise once hepsi cogaltilir, eldekiler konur, kopyalar hedeflere tasinir
GENV.SPRB_V2First = function(q)
    local skip = GENV.SPRB_V2SKIP or {}
    local need = {}
    for _, j in ipairs(q) do
        if not j.existing and not j.newSize and not j._nov2 and j.name ~= "Servo" and not isRegularBlock(j.name) and not skip[j.name] and insidePlot(j.zone, j.worldCF.Position) then need[j.name] = (need[j.name] or 0) + 1 end
    end
    local BG = GENV.SPRB_BOXGEN
    for nm, k in pairs(need) do
        if GENV.SPRB_HALT or infStop then return end
        local av = GENV.SPRB_Avail(nm)
        if av < k then
            if av < 1 then av = GENV.SPRB_InvEnsure({[nm] = 1})[nm] or 0 end
            local more = BG and BG.name == nm and not BG.allQueued   -- KUTU'nun devami var: eldekiler sonraki cogaltma icin elde kalir
            local cycOn = GENV.SPRB_TRW.way ~= false   -- yeni yol: hepsi disarida birikir, eldekini ayri koymaya gerek kalmaz
            local want = (more or cycOn) and k or (k - math.max(0, av))
            local c = v2Ctx()
            if av < 1 or not c then
                skip[nm] = true
                log(string.format("INF v2 ATLANDI | %s: elde bos %d (sahip %d, kullanimda %s) | elde en az 1 bos olmali%s", nm, av, ownedOf(nm), tostring(UsedOf(nm)), c and "" or " | arsa yok"))
                notify(string.format(GENV.SPRB_L("INF v2: %s elde bo\u{015F} yok (\u{015F}imdi %s)", "INF v2: no free %s (now %s)", "INF v2: sin %s libres (ahora %s)"), nm, tostring(av)))
            elseif want > 0 then
                log(string.format("INF v2 BASTA | %s: kuyrukta %d, elde bos %d -> %d cogaltilacak", nm, k, av, want))
                local V, E, C = GENV.SPRB_V2, GENV.SPRB_ETA, GENV.SPRB_SPD
                E.wait(true)   -- INF suresi koyma hizina karismasin (ayri hesaplanir)
                E.item = nm; V.more = more
                -- hedefler: kuyrugun SONUNDAN (bastakiler eldeki esyalarla konur)
                local jobs = {}
                for i = #q, 1, -1 do
                    local j = q[i]
                    if #jobs >= want then break end
                    if j.name == nm and insidePlot(j.zone, j.worldCF.Position) and not j.existing and not j.newSize and not j._nov2 then jobs[#jobs + 1] = j end
                end
                infActive = true
                local slabs, flat = V.plan(c, nm, jobs, C.gr, true)
                local okD, copies = pcall(V.cyc, c, nm, flat)
                if okD and copies == nil and av >= 2 and not (GENV.SPRB_HALT or infStop) then   -- disari cikarilamiyor: eski aynalama
                    if GENV.SPRB_Avail(nm) < 2 then av = GENV.SPRB_InvEnsure({[nm] = 1})[nm] or 0 end
                    want = more and k or (k - av)
                    while #jobs > want do table.remove(jobs) end
                    slabs, flat = V.plan(c, nm, jobs, C.gr)
                    okD, copies = pcall(V.dup, c, nm, flat, av)
                end
                copies = copies or {}
                infActive = false
                if not okD then log("INF v2 HATA: " .. tostring(copies)); copies = {} end
                E.v2 = nil
                if GENV.SPRB_HALT or infStop then E.wait(false) return end
                -- once eldekiler konur (otobuild FAZ 2 sirasi): kopyalar yerlesince 'kullanimda' sayisi dolabilir
                if not more and av >= 1 and GENV.SPRB_ServoFree then
                    local nOwn = math.min(k - want, C.sl and GENV.SPRB_Avail(nm) or math.min(GENV.SPRB_Avail(nm), (GENV.SPRB_ServoFree())))
                    local own, isT = {}, {}
                    for _, j in ipairs(jobs) do isT[j] = true end
                    for _, j in ipairs(q) do
                        if #own >= nOwn then break end
                        if not isT[j] and j.name == nm and insidePlot(j.zone, j.worldCF.Position) and not j.existing and not j.newSize and not j._nov2 then own[#own + 1] = j end
                    end
                    if #own > 0 then
                        GENV.SPRB_NOTE = string.format(GENV.SPRB_L(" INF v2: eldeki %d konuyor", " INF v2: placing the %d you own", " INF v2: colocando los %d que tienes"), #own)
                        local fin, okL = false, {}
                        local th = task.spawn(function()
                            local okB, a = pcall(GENV.SPRB_Batch, own)
                            if okB then okL = a or {} else log("INF v2 | eldekileri koyma HATA: " .. tostring(a)) end
                            fin = true
                        end)
                        GENV.SPRB_CURTH = th
                        local tb = os.clock()
                        while not fin and not GENV.SPRB_HALT and os.clock() - tb < 30 + 3 * #own do task.wait(0.1) end
                        GENV.SPRB_CURTH = nil
                        if not fin then pcall(task.cancel, th); stopHoldAll() end
                        if GENV.SPRB_HALT or infStop then E.wait(false) return end
                        local done = {}
                        for _, j in ipairs(okL) do
                            done[j] = true; doneCount = doneCount + 1; if GENV.SPRB_UADD then GENV.SPRB_UADD(j) end
                            if j._recSt then j._recSt.done = j._recSt.done + 1 end
                            if j.ghost then pcall(function() j.ghost:Destroy() end) end
                        end
                        for i = #q, 1, -1 do if done[q[i]] then table.remove(q, i) end end
                        for _, j in ipairs(own) do if not done[j] then j._nov2 = true; j.carrier = nil; j.servo = nil; j.bad = nil end end
                    end
                end
                if #copies == 0 then
                    skip[nm] = true
                    log(string.format("INF v2 | %s: kopya cikmadi -> normal koymaya gecildi", nm))
                else
                    local t0 = os.clock()
                    GENV.SPRB_NOTE = nil
                    if C.cc and GENV.SPRB_CCOff then   -- tasirken birbirine takilmasin; yerlesince acilir
                        local cl = {}
                        for _, m in ipairs(copies) do local p = m:FindFirstChild("PPart"); if p and p.CanCollide then cl[#cl + 1] = m end end
                        if #cl > 0 then GENV.SPRB_CCOff(cl); task.wait(0.2) end
                    end
                    infActive = true
                    local okM, pairsM = pcall(V.move, c, copies, slabs, C.mv)
                    infActive = false
                    if not okM then log("INF v2 tasima HATA: " .. tostring(pairsM)); pairsM = {}; V.delete(c, copies) end
                    local sent = #pairsM
                    if GENV.SPRB_HALT or infStop then E.v2 = nil; E.wait(false) return end
                    V.commit(c)
                    if GENV.SPRB_HALT or infStop then E.v2 = nil; E.wait(false) return end
                    -- kontrol: yerine oturan is biter; oturmayan kopya silinir, isi normal yolla konur
                    local okS, okN, paint, del = {}, 0, {}, {}
                    for _, p in ipairs(pairsM) do
                        local m, j = p[1], p[2]
                        local pp = m.Parent and m:FindFirstChild("PPart")
                        if pp and (pp.Position - j.worldCF.Position).Magnitude < 1.5 then
                            okS[j] = true; okN = okN + 1; doneCount = doneCount + 1; if GENV.SPRB_UADD then GENV.SPRB_UADD(j, m) end
                            if GENV.SPRB_ONPLACED then pcall(GENV.SPRB_ONPLACED, m, j) end
                            if j._recSt then j._recSt.done = j._recSt.done + 1 end
                            if j.ghost then pcall(function() j.ghost:Destroy() end) end
                            if j.color and pp.Color ~= j.color then paint[#paint + 1] = {m, j.color} end
                        else
                            j._nov2 = true
                            if pp then del[#del + 1] = m end
                        end
                    end
                    for i = #q, 1, -1 do if okS[q[i]] then table.remove(q, i) end end
                    if #paint > 0 then local cRF = c.toolRF("PaintingTool", "RF"); if cRF then inv(cRF, paint) end end
                    local drf = c.deleteRF()
                    if drf then for _, m in ipairs(del) do task.spawn(function() pcall(function() drf:InvokeServer(m) end) end); task.wait(0.005) end end
                    if okN == 0 then skip[nm] = true end   -- hic oturmadi: bu calismada bir daha deneme; eksik kaldiysa sonraki dongude tamamlanir
                    local rs = GENV.SPRB_RECST
                    if C.cc and GENV.SPRB_CCOnAll and (not rs or rs.said) then pcall(GENV.SPRB_CCOnAll, "INF v2 yerlesti") end
                    log(string.format("INF v2 BITTI | %s: istenen %d, kopya %d, tasinan %d, YERINDE %d, tutmayan %d | %.1f sn | sahip %d, kullanimda %s", nm, want, #copies, sent, okN, sent - okN, os.clock() - t0, ownedOf(nm), tostring(UsedOf(nm))))
                    notify(string.format("INF v2 %s: %d/%d", nm, okN, want))
                end
                GENV.SPRB_NOTE = nil; E.v2 = nil; E.wait(false)
                equipAllTools(); toolsReady = false
            end
        end
    end
end
-- ===== ESYA TASIMA TESTI: eldeki her esya tek / yan yana / ust uste / donuk arsa disina toplu tasinir, sonra kesin kontrol + geri cekme =====
GENV.SPRB_NOTROW = {}   -- Trowel'in dis yerden geri cekmedigi esyalar (testte ya da koyarken gorulen): dogrudan yenisi konur
pcall(function()
    if isfile and isfile("SPRB_Placer_esyatest.json") then
        local d = game:GetService("HttpService"):JSONDecode(readfile("SPRB_Placer_esyatest.json"))
        if type(d) == "table" then
            GENV.SPRB_ITEMRES = d
            for nm, r in pairs(d) do if type(r) == "table" then
                if not r.K36 then r.GERI = nil end   -- eski testin geri cekme sonucu yanilticiydi (esya once dusuruluyordu): sayilmaz
                if r.GERI == false then GENV.SPRB_NOTROW[nm] = true end
            end end
        end
    end
end)
-- ZORLA INF: olcek reddedilince cagrilir (p46'da test bolumuyle birlikte yanlislikla silinmisti)
infForScale = function(nm, needSlots)
    if not isRegularBlock(nm) then return end
    if not needSlots or needSlots < 1 then needSlots = 1 end
    GENV.SPRB_RunInf(nm, needSlots, "SCALE-INF")
end

-- ===== TOOL =====
tool = Instance.new("Tool")
tool.Name = "SPRB_Placer"; tool.RequiresHandle = false; tool.CanBeDropped = false
tool.Parent = LP:FindFirstChild("Backpack") or LP:WaitForChild("Backpack")

local mouse = LP:GetMouse()
local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
local preview, equipped = nil, false

local function aimCF(szOver, skipModel)
    local zone = myZone(); if not zone then return nil end
    do
        local f = {ghostFolder, LP.Character}
        if skipModel then f[#f + 1] = skipModel end
        for _, m in ipairs(GENV.SPRB_SURL or {}) do f[#f + 1] = m end   -- surulen yapinin arkasina nisan al (ona yapismasin)
        rp.FilterDescendantsInstances = f
    end
    local ray = mouse.UnitRay
    local res = WS:Raycast(ray.Origin, ray.Direction * 1000, rp)
    if not res then GENV.SPRB_ITEMAIM = nil return nil end
    -- ESYA: sablonun TAM kutusu ile yuzeye oturur, komsuya girmez (bloklar asagidaki eski yoldan)
    local ib = (not szOver and not skipModel) and GENV.SPRB_ItemBox(blockName) or nil
    if ib then
        local bs = ib.size
        if (rotY % 180) == 90 then bs = Vector3.new(bs.Z, bs.Y, bs.X) end
        local n0 = res.Normal
        local p0 = res.Position + Vector3.new(n0.X * bs.X / 2, n0.Y * bs.Y / 2, n0.Z * bs.Z / 2)
        local l0 = zone.CFrame:PointToObjectSpace(p0)
        local lx0, ly0, lz0 = l0.X, l0.Y, l0.Z
        if snap then lx0 = math.floor(lx0 + 0.5); lz0 = math.floor(lz0 + 0.5) end
        local boxCF = zone.CFrame:ToWorldSpace(CFrame.new(lx0, ly0, lz0)) * CFrame.Angles(0, math.rad(rotY), 0)
        local st = "kapali"
        if GENV.SPRB_ITEMLOCK then
            local key = string.format("%s|%.2f|%.2f|%.2f|%d|%.1f|%.1f|%.1f", blockName, boxCF.X, boxCF.Y, boxCF.Z, rotY, n0.X, n0.Y, n0.Z)
            local C = GENV.SPRB_FITC
            if C and C.key == key then boxCF, st = C.cf, C.st
            else
                boxCF, st = GENV.SPRB_ItemFit(boxCF, ib.size, n0, nil)
                GENV.SPRB_FITC = {key = key, cf = boxCF, st = st}
            end
        end
        GENV.SPRB_ITEMAIM = {box = boxCF, st = st, name = blockName}
        return boxCF * ib.off:Inverse(), zone, ib.size
    end
    GENV.SPRB_ITEMAIM = nil
    local dr = not szOver and GENV.SPRB_DROP; dr = dr and dr.name == blockName and dr.size or nil   -- DAMLALIK boyutu
    local sz = szOver or dr or blockSize(blockName)
    local n = res.Normal
    local p = res.Position + Vector3.new(n.X * sz.X / 2, n.Y * sz.Y / 2, n.Z * sz.Z / 2)
    local l = zone.CFrame:PointToObjectSpace(p)
    local lx, ly, lz = l.X, l.Y, l.Z
    if snap then lx = math.floor(lx + 0.5); lz = math.floor(lz + 0.5); if not dr then ly = math.floor(ly - 0.1 + 0.5) + 0.1 end end
    local cf = zone.CFrame:ToWorldSpace(CFrame.new(lx, ly, lz)) * CFrame.Angles(0, math.rad(rotY), 0)
    return cf, zone, sz
end

tool.Equipped:Connect(function() equipped = true; if bringFront then bringFront() end; if setThrowHidden then setThrowHidden(true) end end)
tool.Unequipped:Connect(function() equipped = false; if preview then preview.Transparency = 1 end; if setThrowHidden then setThrowHidden(false) end end)
local function active() return (equipped or clickMode) and not GENV.SPRB_BINDMODE and not GENV.SPRB_NOCLICK end
table.insert(conns, RunS.RenderStepped:Connect(function()
    local function dropArea()
        local A0 = GENV.SPRB_AREA; if A0 then pcall(function() A0:Destroy() end); GENV.SPRB_AREA = nil end
        local IG0 = GENV.SPRB_IGHOST; if IG0 then pcall(function() IG0:Destroy() end); GENV.SPRB_IGHOST = nil end
    end
    if not active() then if preview then preview.Transparency = 1 end dropArea() return end
    local cf, zone, sz = aimCF()
    if not cf then if preview then preview.Transparency = 1 end dropArea() return end
    if not preview or not preview.Parent then preview = newGhost(cf, sz) end
    preview.Size = sz; preview.CFrame = cf
    ghostLook(preview, false)
    do local dr = GENV.SPRB_DROP; if dr and dr.name == blockName and dr.color then preview.Color = dr.color end end
    -- ESYA: kutu yerine oyundaki modelin kendisi (yari saydam) + temas rengi
    do
        local IA = GENV.SPRB_ITEMAIM
        local IG = GENV.SPRB_IGHOST
        if IA and IA.name == blockName then
            preview.Transparency = 1
            if not (IG and IG.Parent and IG.Name == "SPRB_IG_" .. blockName) then
                if IG then pcall(function() IG:Destroy() end) end
                IG = nil
                pcall(function()
                    local tpl = RepS.BuildingParts:FindFirstChild(blockName)
                    local cl = tpl:Clone()
                    for _, d in ipairs(cl:GetDescendants()) do
                        if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Sound") then d:Destroy()
                        elseif d:IsA("BasePart") then
                            d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false; d.CastShadow = false
                            if d.Transparency < 1 then d.Transparency = math.max(d.Transparency, 0.4) end
                        end
                    end
                    cl.PrimaryPart = cl:FindFirstChild("PPart")
                    cl.Name = "SPRB_IG_" .. blockName
                    local hl = Instance.new("Highlight"); hl.Name = "HL"; hl.FillTransparency = 0.8; hl.OutlineTransparency = 0; hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = cl
                    cl.Parent = ghostFolder
                    IG = cl
                end)
                GENV.SPRB_IGHOST = IG
            end
            if IG and IG.PrimaryPart then
                pcall(function() IG:PivotTo(cf * IG.PrimaryPart.CFrame:ToObjectSpace(IG:GetPivot())) end)
                local hl = IG:FindFirstChild("HL")
                if hl then
                    local c = (IA.st == "temas" and Color3.fromRGB(80, 230, 120)) or (IA.st == "dolu" and Color3.fromRGB(255, 70, 70)) or Color3.fromRGB(220, 230, 255)
                    hl.OutlineColor = c; hl.FillColor = c
                end
            end
        elseif IG then
            pcall(function() IG:Destroy() end); GENV.SPRB_IGHOST = nil
        end
    end
    -- SIRA: tum alan tek cerceve + ustunde adet (ornek "1k")
    local A = GENV.SPRB_AREA
    local BX = GENV.SPRB_BOX
    if rowMode or (BX and BX.on) then
        if not (A and A.Parent) then
            A = Instance.new("Part"); A.Anchored = true; A.CanCollide = false; A.CanQuery = false; A.CanTouch = false
            A.Transparency = 0.85; A.Material = Enum.Material.Neon; A.Color = Color3.fromRGB(120, 200, 255); A.Parent = ghostFolder
            local sb = Instance.new("SelectionBox"); sb.Adornee = A; sb.LineThickness = 0.08; sb.Color3 = Color3.fromRGB(120, 200, 255); sb.Parent = A
            local bb = Instance.new("BillboardGui"); bb.Name = "Lbl"; bb.Size = UDim2.new(0, 120, 0, 40); bb.AlwaysOnTop = true; bb.Adornee = A; bb.Parent = A
            local tl = Instance.new("TextLabel", bb); tl.Name = "T"; tl.Size = UDim2.new(1, 0, 1, 0); tl.BackgroundTransparency = 1
            tl.Font = Enum.Font.GothamBold; tl.TextScaled = true; tl.TextColor3 = Color3.new(1, 1, 1); tl.TextStrokeTransparency = 0.2
            GENV.SPRB_AREA = A
        end
        local bbg = A:FindFirstChild("Lbl")
        if BX and BX.on then
            local g = BX.gap
            local ax, ay, az = BX.w * (sz.X + g) - g, BX.h * (sz.Y + g) - g, BX.d * (sz.Z + g) - g
            A.Size = Vector3.new(ax, ay, az)
            A.CFrame = ((GENV.SPRB_ITEMAIM and GENV.SPRB_ITEMAIM.box) or cf) * CFrame.new((ax - sz.X) / 2, (ay - sz.Y) / 2, (az - sz.Z) / 2)
            local n = BX.w * BX.h * BX.d
            if bbg then bbg.Size = UDim2.new(0, 180, 0, 40); bbg.StudsOffsetWorldSpace = Vector3.new(0, ay / 2 + 4, 0); bbg.T.Text = string.format("%dx%dx%d = %s", BX.w, BX.h, BX.d, n >= 1000 and (string.format("%.1f", n / 1000):gsub("%.0$", "") .. "k") or tostring(n)) end
        else
            local cols = math.min(ROW_N, ROW_PER_LINE)
            local lines = math.ceil(ROW_N / ROW_PER_LINE)
            local ax = cols * (sz.X + ROW_GAP) - ROW_GAP
            local az = lines * (sz.Z + ROW_GAP) - ROW_GAP
            A.Size = Vector3.new(ax, sz.Y, az)
            A.CFrame = ((GENV.SPRB_ITEMAIM and GENV.SPRB_ITEMAIM.box) or cf) * CFrame.new((ax - sz.X) / 2, 0, (az - sz.Z) / 2)
            if bbg then bbg.Size = UDim2.new(0, 120, 0, 40); bbg.StudsOffsetWorldSpace = Vector3.new(0, sz.Y / 2 + 4, 0); bbg.T.Text = (ROW_N >= 1000) and ((ROW_N / 1000) .. "k") or tostring(ROW_N) end
        end
    elseif A and A.Parent then
        A:Destroy(); GENV.SPRB_AREA = nil
    end
    if not allowed(zone, cf.Position) then preview.Color = Color3.fromRGB(255, 60, 60); preview.Material = Enum.Material.Neon end
end))
table.insert(conns, game:GetService("UserInputService").InputBegan:Connect(function(i, gp)
    if gp or not active() then return end
    if i.KeyCode == Enum.KeyCode.R then rotY = (rotY + 90) % 360 end
end))
local TKN = {}
function TKN.no(why) if TKN.w == why and os.clock() - (TKN.t or 0) < 1 then return end TKN.w = why; TKN.t = os.clock(); log("TIK SAYILMADI | " .. tostring(blockName) .. " | " .. why) end
GENV.SPRB_TIKNO = TKN.no
local function doPlace()
    if GENV.SPRB_BINDMODE or GENV.SPRB_NOCLICK then TKN.no(GENV.SPRB_BINDMODE and "bagla modu acik" or "surus secim modu acik"); notify(GENV.SPRB_BINDMODE and GENV.SPRB_L("BA\u{011E}LA a\u{00E7}\u{0131}k: \u{00F6}nce kapat", "BIND mode is on: close it first", "Modo ENLAZAR activo: ci\u{00E9}rralo") or GENV.SPRB_L("Se\u{00E7}im modu a\u{00E7}\u{0131}k: \u{00F6}nce bitir", "Select mode is on: finish it first", "Modo selecci\u{00F3}n activo: term\u{00ED}nalo")) return end   -- BAGLA MODU: tik blok koymaz, secer
    local cf, zone, sz = aimCF()
    if not cf then TKN.no("fare bir yere bakmiyor"); notify(GENV.SPRB_T("n_notgt")) return end
    local okT, whyT = allowed(zone, cf.Position)
    if not okT then TKN.no("burasi yasak: " .. tostring(whyT)); notify(GENV.SPRB_T("n_nopl", tostring(whyT))) return end
    local BX = GENV.SPRB_BOX
    local boxOn = BX and BX.on
    local count = boxOn and (BX.w * BX.h * BX.d) or (rowMode and ROW_N or 1)
    if boxOn then
        if GENV.SPRB_BOXGEN then notify(GENV.SPRB_L("KUTU zaten kuruluyor, bitmesini bekle ya da DURDUR'a bas", "BOX is already building, wait or press STOP", "La CAJA ya se construye, espera o pulsa DETENER")) return end
        if count > 10000 and not (GENV.SPRB_BOXCONF and os.clock() - GENV.SPRB_BOXCONF < 5) then
            GENV.SPRB_BOXCONF = os.clock()
            notify(string.format(GENV.SPRB_L("%d blok! Onay i\u{00E7}in 5 sn i\u{00E7}inde tekrar t\u{0131}kla", "%d blocks! Click again within 5 s to confirm", "\u{00A1}%d bloques! Haz clic otra vez en 5 s"), count))
            return
        end
        GENV.SPRB_BOXCONF = nil
    end
    local added = 0
    local bigRow = count >= 400
    do
        local IA = GENV.SPRB_ITEMAIM
        if IA and IA.name == blockName then
            local ib = GENV.SPRB_ItemBox(blockName)
            log(string.format("TEMAS | %s: kutu %.1fx%.1fx%.1f | durum %s", blockName, ib.size.X, ib.size.Y, ib.size.Z, tostring(IA.st)))
            if IA.st == "dolu" then notify(GENV.SPRB_L("Yer dolu: ", "Spot taken: ", "Lugar ocupado: ") .. blockName) end
        end
    end
    if GENV.SPRB_PREINF then TKN.no("INF suruyor"); notify(GENV.SPRB_L("INF s\u{00FC}r\u{00FC}yor, bekle", "INF is running, wait", "INF en curso, espera")) return end
    if bigRow then
        for _, q in ipairs(queue) do if q._big then notify(GENV.SPRB_L("B\u{00FC}y\u{00FC}k SIRA zaten kuyrukta, bitmesini bekle", "A big ROW is already queued, wait for it", "Ya hay una FILA grande en cola, espera")) return end end
    end
    if count > 1 and isRegularBlock(blockName) then
        local avail = ownedOf(blockName) - (tonumber(UsedOf(blockName)) or 0)
        local needN = boxOn and math.min(count, 2000) or count   -- KUTU: sadece ilk parcanin eksigi (sonrasi envanter kurali + oto INF)
        if avail < needN then
            local miss = needN - avail
            log(string.format("SIRA ON-INF | %s: %d blok gerekli, bos %d -> %d blok INF v1 (tek seferde)", blockName, count, avail, miss))
            GENV.SPRB_PREINF = true
            GENV.SPRB_RunInf(blockName, miss, "SIRA ON-INF")
            GENV.SPRB_PREINF = nil
        end
    end
    local DR = GENV.SPRB_DROP; DR = DR and DR.name == blockName and DR or nil
    if boxOn then
        -- KUTU: kuyruk PARCA PARCA dolar (2000'er); 125 milyon blokta bile hafiza dolmaz
        GENV.SPRB_BOXGEN = {cf = cf, sz = sz, zone = zone, name = blockName, w = BX.w, h = BX.h, d = BX.d, gap = BX.gap + (GENV.SPRB_ItemBox(blockName) and 0.01 or 0), nextI = 0, total = count, big = bigRow, ks = keepServo, ns = DR and DR.size, col = DR and DR.color}
        local n0 = GENV.SPRB_BoxFill(2000)
        log(string.format("KUTU | %s %dx%dx%d = %d blok (aralik %s) | ilk parca %d is kuyrukta", blockName, BX.w, BX.h, BX.d, count, tostring(BX.gap), n0))
        worker()
        return
    end
    for i = 0, count - 1 do
        local cfi
        if boxOn then   -- KUTU: once en alt kat (X, sonra Z), sonra ust kat
            local g = BX.gap + (GENV.SPRB_ItemBox(blockName) and 0.01 or 0)   -- esya: dip dibe ama ic ice degil
            local ix, iz, iy = i % BX.w, math.floor(i / BX.w) % BX.d, math.floor(i / (BX.w * BX.d))
            cfi = cf * CFrame.new(ix * (sz.X + g), iy * (sz.Y + g), iz * (sz.Z + g))
        else
            local col, line = i % ROW_PER_LINE, math.floor(i / ROW_PER_LINE)
            cfi = cf * CFrame.new(col * (sz.X + ROW_GAP), 0, line * (sz.Z + ROW_GAP))
        end
        local okI = allowed(zone, cfi.Position)
        if okI then
            local g = (not bigRow) and newGhost(GENV.SPRB_GhostCF(blockName, cfi), sz, nil, true) or nil   -- 400+: tek tek hayalet yok (kasmasin)
            queue[#queue + 1] = {name = blockName, worldCF = cfi, zone = zone, ghost = g, keepServo = keepServo, _big = bigRow or nil, newSize = DR and DR.size, color = DR and DR.color}
            added = added + 1
        end
    end
    if boxOn then log(string.format("KUTU | %s %dx%dx%d = %d blok (aralik %s) | kuyruga %d", blockName, BX.w, BX.h, BX.d, count, tostring(BX.gap), added)) end
    log(string.format("TIK | %s kuyruga alindi: %d blok%s (kuyruk %d)", blockName, added, boxOn and " (KUTU)" or (rowMode and " (SIRA)" or ""), #queue))
    if added < count then notify(GENV.SPRB_T("n_rowskip", count - added)) end
    worker()
end
-- KUTU parca doldurucu: kuyruga sonraki n blogu ekler (worker kuyruk azalinca cagirir)
GENV.SPRB_BoxFill = function(n)
    local G = GENV.SPRB_BOXGEN
    if not G then return 0 end
    local added = 0
    while added < n and G.nextI < G.total do
        local i = G.nextI
        G.nextI = i + 1
        local ix, iz, iy = i % G.w, math.floor(i / G.w) % G.d, math.floor(i / (G.w * G.d))
        local cfi = G.cf * CFrame.new(ix * (G.sz.X + G.gap), iy * (G.sz.Y + G.gap), iz * (G.sz.Z + G.gap))
        local g = (not G.big) and newGhost(GENV.SPRB_GhostCF(G.name, cfi), G.sz, nil, true) or nil
        queue[#queue + 1] = {name = G.name, worldCF = cfi, zone = G.zone, ghost = g, keepServo = G.ks, _big = G.big or nil, _box = true, newSize = G.ns, color = G.col}
        added = added + 1
    end
    if G.nextI >= G.total then G.allQueued = true end
    return added
end
tool.Activated:Connect(function() task.spawn(doPlace) end)
GENV.SPRB_DoPlace = function() task.spawn(doPlace) end
-- TIKLA MODU: tool elde degilken (oyunun araclari eldeyken bile) sol tik = koy. Panel/arayuz tiklamalari sayilmaz (gp).
table.insert(conns, game:GetService("UserInputService").InputBegan:Connect(function(i, gp)
    if gp or equipped then return end
    if not clickMode then
        if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and GENV.SPRB_SECT and os.clock() - GENV.SPRB_SECT < 20 then
            local el; pcall(function() for _, t in ipairs(LP.Character:GetChildren()) do if t:IsA("Tool") then el = t.Name end end end)
            if not el then TKN.no("placer elde degil"); notify(GENV.SPRB_L("Placer elinde de\u{011F}il: aleti eline al", "Placer is not in your hand: equip it", "No tienes el Placer en la mano: equ\u{00ED}palo")) end
        end
        return
    end
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then task.spawn(doPlace) end
end))

-- ===== UI: malzeme secici =====
local gui = Instance.new("ScreenGui"); gui.Name = "SPRB_PlacerGui"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 1000000
local _pg = LP:FindFirstChildOfClass("PlayerGui") or LP:WaitForChild("PlayerGui", 5)
local _hidden = {}
local function _topContainer(d)
    local x = d
    while x and x.Parent and not x.Parent:IsA("ScreenGui") and not x.Parent:IsA("PlayerGui") do x = x.Parent end
    return x
end
local _TOOLGUIS = {BuildGui = true, PaintGui = true, ScaleToolDisplayGui = true, TabletToolGui = true,
    PropertiesToolDisplayGui = true, TrowelToolDisplayGui = true, BindToolDisplayGui = true, DeleteToolDisplayGui = true}
setThrowHidden = function() end   -- GUI gizleme IPTAL (hicbir oyun GUI'si gizlenmez)
-- SUREKLI GIZLEME: tool elde VEYA blok koyarken/dup sirasinda oyunun alet ekranlarini kapali tut
-- (koyma sirasinda otobuild gibi gecici alet degistirmeleri GUI'leri geri aciyordu; bu dongu onu bastirir)
local _toolMode = {mp = nil, sp = nil}
local _panelCache = setmetatable({}, {__mode = "k"})
local _gameHidden = setmetatable({}, {__mode = "k"})
-- GUI gizleme IPTAL: baslangicta onceki surumun gizlemis olabilecegi oyun alet GUI'lerini geri ac, sonra karismayiz
pcall(function()
    if _pg then
        for _, g in ipairs(_pg:GetChildren()) do
            if g:IsA("ScreenGui") and _TOOLGUIS[g.Name] and not g.Enabled then g.Enabled = true end
        end
    end
end)
bringFront = function() pcall(function() gui.Enabled = true; gui.DisplayOrder = 1000000 end) end
local _p = false
pcall(function() if gethui then gui.Parent = gethui(); _p = gui.Parent ~= nil end end)
if not _p then pcall(function() gui.Parent = CoreGui; _p = gui.Parent ~= nil end) end
if not _p then pcall(function() gui.Parent = LP:FindFirstChildOfClass("PlayerGui") or LP:WaitForChild("PlayerGui", 5) end) end

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 300, 0, 408); frame.Position = UDim2.new(0, 12, 0, 12)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22); frame.BackgroundTransparency = 0.08; frame.Active = true
-- SEKMELER: Ana / Yakinda (+ dil sifirlama dugmesi). Ana sayfa (frame.Page1) eski icerigin hepsini tasir.
-- (Yerel degisken siniri icin do...end icinde.)
do
local page1 = Instance.new("Frame", frame); page1.Name = "Page1"
page1.Size = UDim2.new(1, 0, 1, -28); page1.Position = UDim2.new(0, 0, 0, 28); page1.BackgroundTransparency = 1
local page2 = Instance.new("Frame", frame)
page2.Name = "Page2"; page2.Size = UDim2.new(1, 0, 1, -28); page2.Position = UDim2.new(0, 0, 0, 28); page2.BackgroundTransparency = 1; page2.Visible = false
local soonLbl = Instance.new("TextLabel", page2)
soonLbl.Size = UDim2.new(1, -24, 1, 0); soonLbl.Position = UDim2.new(0, 12, 0, 0); soonLbl.BackgroundTransparency = 1
soonLbl.Visible = false; soonLbl.Font = Enum.Font.GothamBold; soonLbl.TextSize = 16; soonLbl.TextWrapped = true
soonLbl.TextColor3 = Color3.fromRGB(240, 210, 120); soonLbl.Text = GENV.SPRB_T("soon_t") .. "..."; soonLbl.TextXAlignment = Enum.TextXAlignment.Center; soonLbl.TextYAlignment = Enum.TextYAlignment.Center
local page4 = Instance.new("Frame", frame)
page4.Name = "Page4"; page4.Size = UDim2.new(1, 0, 1, -28); page4.Position = UDim2.new(0, 0, 0, 28); page4.BackgroundTransparency = 1; page4.Visible = false
local tabBtns = {}
local curTab, collapsed = 1, false
local function setTab(n)
    curTab = n
    page1.Visible = (n == 1 and not collapsed); page2.Visible = (n == 2 and not collapsed); page4.Visible = (n == 3 and not collapsed);
    for i, b in ipairs(tabBtns) do b.BackgroundColor3 = (i == n) and Color3.fromRGB(60, 130, 90) or Color3.fromRGB(45, 48, 60) end
end
for i, key in ipairs({"tab_main", "tab_soon", "tab_drv"}) do
    local tb = Instance.new("TextButton", frame)
    tb.Size = UDim2.new(0, 61, 0, 22); tb.Position = UDim2.new(0, 4 + (i - 1) * 63, 0, 4); tb.TextScaled = true
    tb.TextColor3 = Color3.new(1, 1, 1); tb.Font = Enum.Font.Code; tb.TextSize = 12; tb.Text = GENV.SPRB_T(key)
    tb.MouseButton1Click:Connect(function() setTab(i) end)
    tabBtns[i] = tb
end
do
local devBtn = Instance.new("TextButton", frame)   -- Mobil / PC degistir (kaydedilir)
devBtn.Size = UDim2.new(0, 26, 0, 22); devBtn.Position = UDim2.new(1, -80, 0, 4)
devBtn.BackgroundColor3 = Color3.fromRGB(50, 70, 110); devBtn.TextColor3 = Color3.new(1, 1, 1); devBtn.Font = Enum.Font.GothamBold; devBtn.TextSize = 14
devBtn.Text = GENV.SPRB_MOB and "\u{1F4F1}" or "\u{1F4BB}"
devBtn.MouseButton1Click:Connect(function()
    GENV.SPRB_MOB = not GENV.SPRB_MOB
    devBtn.Text = GENV.SPRB_MOB and "\u{1F4F1}" or "\u{1F4BB}"
    pcall(function() if writefile then writefile("SPRB_Placer_device.txt", GENV.SPRB_MOB and "mobil" or "pc") end end)
    if GENV.SPRB_MobApply then pcall(GENV.SPRB_MobApply) end
end)
end
local langBtn = Instance.new("TextButton", frame)   -- TR -> EN -> ES, aninda
langBtn.Size = UDim2.new(0, 48, 0, 22); langBtn.Position = UDim2.new(1, -52, 0, 4)
langBtn.BackgroundColor3 = Color3.fromRGB(50, 70, 110); langBtn.TextColor3 = Color3.new(1, 1, 1); langBtn.Font = Enum.Font.Code; langBtn.TextSize = 12
langBtn.Text = string.upper(GENV.SPRB_LANG)
langBtn.MouseButton1Click:Connect(function()
    GENV.SPRB_SETLANG(); langBtn.Text = string.upper(GENV.SPRB_LANG)
end)
setTab(1)
-- KUCULT / BUYUT (telefonda ekran yer kaplamasin diye)
local colBtn = Instance.new("TextButton", frame)
colBtn.Size = UDim2.new(0, 22, 0, 22); colBtn.Position = UDim2.new(0, 194, 0, 4)
colBtn.BackgroundColor3 = Color3.fromRGB(110, 40, 40); colBtn.TextColor3 = Color3.new(1, 1, 1); colBtn.Font = Enum.Font.GothamBold; colBtn.TextSize = 14
colBtn.Text = "-"
colBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    colBtn.Text = collapsed and "+" or "-"
    frame.Size = collapsed and UDim2.new(0, 300, 0, 30) or UDim2.new(0, 300, 0, 408)
    setTab(curTab)
end)
end
local lbl = Instance.new("TextLabel", frame.Page1)
lbl.Size = UDim2.new(1, -8, 0, 24); lbl.Position = UDim2.new(0, 4, 0, 4); lbl.BackgroundTransparency = 1
-- ana sayac cubugu: INF ilerlemesi (yesil) / parca ilerlemesi (mavi) yazinin arkasinda dolar
GENV.SPRB_LBLBG = Instance.new("Frame", frame.Page1)
GENV.SPRB_LBLBG.Size = lbl.Size; GENV.SPRB_LBLBG.Position = lbl.Position; GENV.SPRB_LBLBG.BackgroundColor3 = Color3.fromRGB(40, 42, 52); GENV.SPRB_LBLBG.BorderSizePixel = 0; GENV.SPRB_LBLBG.Visible = false
Instance.new("UICorner", GENV.SPRB_LBLBG).CornerRadius = UDim.new(0, 4)
GENV.SPRB_LBLFILL = Instance.new("Frame", GENV.SPRB_LBLBG)
GENV.SPRB_LBLFILL.Size = UDim2.new(0, 0, 1, 0); GENV.SPRB_LBLFILL.BorderSizePixel = 0
Instance.new("UICorner", GENV.SPRB_LBLFILL).CornerRadius = UDim.new(0, 4)
lbl.ZIndex = 3
lbl.TextColor3 = Color3.fromRGB(150, 220, 150); lbl.Font = Enum.Font.Code; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left
local grid = Instance.new("ScrollingFrame", frame.Page1)
grid.Size = UDim2.new(1, -8, 0, 210); grid.Position = UDim2.new(0, 4, 0, 32); grid.BackgroundTransparency = 1
grid.Visible = false   -- eski malzeme izgarasi: yerine ESYA gorunumu (oyundaki envanter gibi) geldi
grid.CanvasSize = UDim2.new(0, 0, 0, 0); grid.AutomaticCanvasSize = Enum.AutomaticSize.Y; grid.ScrollBarThickness = 4
local gl = Instance.new("UIGridLayout", grid); gl.CellSize = UDim2.new(0, 92, 0, 44); gl.CellPadding = UDim2.new(0, 4, 0, 4)
local btns = {}
local function refreshGrid()
    for m, b in pairs(btns) do
        local nm = m .. "Block"
        local n = ownedOf(nm)
        b.Text = GENV.SPRB_MN(m) .. "\n" .. n
        b.BackgroundColor3 = (blockName == nm) and Color3.fromRGB(60, 130, 90) or (n > 0 and Color3.fromRGB(45, 48, 60) or Color3.fromRGB(70, 40, 40))
    end
end
for _, m in ipairs(MATERIALS) do
    local b = Instance.new("TextButton", grid)
    b.Font = Enum.Font.Code; b.TextSize = 12; b.TextColor3 = Color3.fromRGB(240, 240, 245)
    b.MouseButton1Click:Connect(function() blockName = m .. "Block"; if preview then preview:Destroy(); preview = nil end; refreshGrid() end)
    btns[m] = b
end
local function mkBtn(txt, y, col, cb)
    local b = Instance.new("TextButton", frame.Page1)
    b.Size = UDim2.new(0.5, -6, 0, 26); b.Position = UDim2.new(txt.pos, txt.pos == 0 and 4 or 2, 0, y)
    b.BackgroundColor3 = col; b.TextColor3 = Color3.fromRGB(255, 255, 255); b.Font = Enum.Font.Code; b.TextSize = 12
    b.Text = txt.t; b.MouseButton1Click:Connect(function() cb(b) end)
    return b
end
local B = {}
B.batch = mkBtn({pos = 0.5, t = GENV.SPRB_T("bt_on", 20)}, 248, Color3.fromRGB(60, 110, 80), function(b)
    local v = GENV.SPRB_BATCH or 0
    local seq = {20, 50, 100, 200, 300, 400, 500, 900, 0}
    local nx = 20
    for i, x in ipairs(seq) do if x == v then nx = seq[i % #seq + 1] end end
    local t = {}; for k, x in pairs(GENV.SPRB_SPD) do t[k] = x end
    t.batch = nx; GENV.SPRB_SPDSET(5, t)   -- elle degisen tur boyu = Ozel ayar
end)
GENV.SPRB_BATCHREF = function()
    local v = GENV.SPRB_BATCH or 0
    B.batch.Text = v > 1 and GENV.SPRB_T("bt_on", v) or GENV.SPRB_T("bt_off")
    B.batch.BackgroundColor3 = v > 1 and Color3.fromRGB(60, 110, 80) or Color3.fromRGB(70, 60, 60)
end
GENV.SPRB_BATCHREF()
B.row = mkBtn({pos = 0, t = GENV.SPRB_T("row_off")}, 248, Color3.fromRGB(50, 70, 110), function(b)
    local seqR = {20, 40, 100, 400, 1000, 3000}
    if GENV.SPRB_BOX and GENV.SPRB_BOX.on and GENV.SPRB_BOXREF then GENV.SPRB_BOX.on = false; pcall(GENV.SPRB_BOXREF) end
    if not rowMode then rowMode, ROW_N = true, 20
    else
        local nx
        for i, x in ipairs(seqR) do if x == ROW_N then nx = seqR[i + 1] end end
        if nx then ROW_N = nx else rowMode = false end
    end
    b.Text = rowMode and GENV.SPRB_T("row_on", ROW_N) or GENV.SPRB_T("row_off")
end)
local stopBtn = mkBtn({pos = 0, t = GENV.SPRB_T("stop")}, 282, Color3.fromRGB(110, 40, 40), function() GENV.SPRB_PlacerStop() end)
mkBtn({pos = 0.5, t = "\u{25A0} DURDUR"}, 282, Color3.fromRGB(170, 90, 30), function() if GENV.SPRB_AllStop then GENV.SPRB_AllStop("dugme") end end)
-- ===== KUTU: Genislik x Yukseklik x Derinlik kac blok (ornek 4x1x4 zemin, 5x5x5 kup) =====
do
    GENV.SPRB_BOX = GENV.SPRB_BOX or {on = false, w = 4, h = 1, d = 4, gap = 0}
    local BX = GENV.SPRB_BOX
    local row = Instance.new("Frame", frame.Page1); row.BackgroundTransparency = 1; row.Size = UDim2.new(1, -8, 0, 26); row.Position = UDim2.new(0, 4, 0, 314)
    local on = Instance.new("TextButton", row); on.Size = UDim2.new(0, 70, 1, 0); on.Font = Enum.Font.Code; on.TextSize = 11; on.TextColor3 = Color3.new(1, 1, 1)
    local function box(x, w, key, mn, mx)
        local t = Instance.new("TextBox", row); t.Size = UDim2.new(0, w, 1, 0); t.Position = UDim2.new(0, x, 0, 0)
        t.BackgroundColor3 = Color3.fromRGB(35, 38, 48); t.TextColor3 = Color3.new(1, 1, 1); t.Font = Enum.Font.GothamBold; t.TextSize = 12; t.ClearTextOnFocus = false
        t.Text = tostring(BX[key])
        t.FocusLost:Connect(function()
            local v = tonumber(t.Text)
            if v then BX[key] = math.clamp((key == "gap") and v or math.floor(v), mn, mx) end
            t.Text = tostring(BX[key])
            if GENV.SPRB_BOXREF then GENV.SPRB_BOXREF() end
        end)
        return t
    end
    local function x(px) local l = Instance.new("TextLabel", row); l.BackgroundTransparency = 1; l.Size = UDim2.new(0, 10, 1, 0); l.Position = UDim2.new(0, px, 0, 0); l.Text = "x"; l.TextColor3 = Color3.fromRGB(180, 180, 190); l.Font = Enum.Font.GothamBold; l.TextSize = 12 end
    box(74, 34, "w", 1, 500); x(108); box(118, 34, "h", 1, 500); x(152); box(162, 34, "d", 1, 500)
    local gl = Instance.new("TextLabel", row); gl.BackgroundTransparency = 1; gl.Size = UDim2.new(0, 22, 1, 0); gl.Position = UDim2.new(0, 198, 0, 0); gl.Text = GENV.SPRB_L("ara", "gap", "sep"); gl.TextColor3 = Color3.fromRGB(180, 180, 190); gl.Font = Enum.Font.Code; gl.TextSize = 10
    box(220, 24, "gap", 0, 50)
    local tot = Instance.new("TextLabel", row); tot.BackgroundTransparency = 1; tot.Size = UDim2.new(0, 46, 1, 0); tot.Position = UDim2.new(0, 246, 0, 0)
    tot.Font = Enum.Font.GothamBold; tot.TextSize = 11; tot.TextXAlignment = Enum.TextXAlignment.Right
    GENV.SPRB_BOXREF = function()
        local n = BX.w * BX.h * BX.d
        tot.Text = "=" .. (n >= 1000 and (string.format("%.1f", n / 1000):gsub("%.0$", "") .. "k") or tostring(n))
        tot.TextColor3 = (n > 10000 and Color3.fromRGB(255, 200, 80)) or Color3.fromRGB(150, 220, 150)
        if n >= 1e6 then tot.Text = "=" .. string.format("%.1f", n / 1e6):gsub("%.0$", "") .. "M" end
        on.Text = BX.on and "KUTU: A\u{00C7}IK" or "KUTU: KAPALI"
        on.BackgroundColor3 = BX.on and Color3.fromRGB(60, 110, 80) or Color3.fromRGB(70, 60, 60)
    end
    on.MouseButton1Click:Connect(function()
        BX.on = not BX.on
        if BX.on and rowMode then rowMode = false; pcall(function() B.row.Text = GENV.SPRB_T("row_off") end) end   -- SIRA ile ayni anda olmaz
        GENV.SPRB_BOXREF()
        log(string.format("AYAR | KUTU %s %dx%dx%d aralik %s", BX.on and "ACIK" or "KAPALI", BX.w, BX.h, BX.d, tostring(BX.gap)))
    end)
    GENV.SPRB_BOXREF()
end

-- ===== IKI ARAC: oyundaki Trowel / Olcek paneline benzer =====
-- SPRB_Tasi : mod (Hareket et / Dondur / Klonla) -> bloga tikla -> tutamacla surukle -> BIRAKINCA otomatik uygulanir
-- SPRB_Boyut: bloga tikla -> yuzeylerden surukle ya da boyut kutusuna yaz -> otomatik uygulanir
-- Uygulama: TrowelTool Move ile sahneye (arsa ici), Boyut ise orada olcek, sonra Servo dongusuyle hayaletin yerine.
local function ownBlock(part)
    local root = WS:FindFirstChild("Blocks") and WS.Blocks:FindFirstChild(LP.Name)
    local m = part
    while m and root and m.Parent ~= root do m = m.Parent end
    if m and root and m.Parent == root and m:FindFirstChild("PPart") and m.Name ~= "Servo" and not (GENV.SPRB_SURM and GENV.SPRB_SURM[m]) then return m end
end
local adornRoot = CoreGui
pcall(function() if gethui then adornRoot = gethui() end end)
local bp = LP:FindFirstChild("Backpack") or LP:WaitForChild("Backpack")
local tMove = Instance.new("Tool"); tMove.Name = "SPRB_Tasi"; tMove.RequiresHandle = false; tMove.CanBeDropped = false; tMove.Parent = bp
local tScale = Instance.new("Tool"); tScale.Name = "SPRB_Boyut"; tScale.RequiresHandle = false; tScale.CanBeDropped = false; tScale.Parent = bp
local MOVE_STEPS, ANG_STEPS = {1, 0.5, 2, 4}, {15, 45, 90, 5}
local moveStep, angStep, sizeStepVal = 1, 1, 1
local MODES = {{id = "dondur", ad = GENV.SPRB_T("m_rot"), ic = "\u{21BB}"}, {id = "klon", ad = GENV.SPRB_T("m_clone"), ic = "\u{2750}"}, {id = "hareket", ad = GENV.SPRB_T("m_move"), ic = "\u{2725}"}}
local modeIdx = 3
local edit = {blk = nil, ghost = nil, box = nil, h = nil, dragging = false, startCF = nil, startSize = nil, tool = nil}

-- ---------- panel ortak parcalari ----------
local function corner(o, r) local c = Instance.new("UICorner"); c.CornerRadius = r or UDim.new(0, 6); c.Parent = o end
local function mkCard(parent, y)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(0, 118, 0, 118); card.Position = UDim2.new(0, 0, 0, y); card.BackgroundColor3 = Color3.new(1, 1, 1)
    corner(card, UDim.new(0, 4))
    local vp = Instance.new("ViewportFrame", card)
    vp.Size = UDim2.new(1, -8, 1, -8); vp.Position = UDim2.new(0, 4, 0, 4); vp.BackgroundTransparency = 1
    vp.Ambient = Color3.fromRGB(200, 200, 200); vp.LightColor = Color3.new(1, 1, 1); vp.LightDirection = Vector3.new(-1, -2, -1)
    local cam = Instance.new("Camera", vp); vp.CurrentCamera = cam
    local cnt = Instance.new("TextLabel", card)
    cnt.BackgroundTransparency = 1; cnt.Size = UDim2.new(1, -6, 0, 30); cnt.Position = UDim2.new(0, 6, 1, -32)
    cnt.Font = Enum.Font.Arcade; cnt.TextSize = 28; cnt.TextColor3 = Color3.fromRGB(30, 30, 30)
    cnt.TextStrokeTransparency = 0.4; cnt.TextStrokeColor3 = Color3.new(1, 1, 1); cnt.TextXAlignment = Enum.TextXAlignment.Left; cnt.ZIndex = 3
    local ic = Instance.new("TextLabel", card)
    ic.BackgroundTransparency = 1; ic.Size = UDim2.new(0, 40, 0, 40); ic.Position = UDim2.new(1, -42, 0, 2)
    ic.Font = Enum.Font.GothamBold; ic.TextSize = 30; ic.TextColor3 = Color3.fromRGB(25, 25, 35); ic.Text = ""; ic.ZIndex = 3
    return {card = card, vp = vp, cam = cam, cnt = cnt, ic = ic}
end
local function setCard(c, blockModel, nameFallback)
    pcall(function()
        for _, ch in ipairs(c.vp:GetChildren()) do if ch:IsA("BasePart") or ch:IsA("Model") then ch:Destroy() end end
        local src
        if blockModel and blockModel:FindFirstChild("PPart") then src = blockModel.PPart
        else
            local bpf = RepS:FindFirstChild("BuildingParts"); local tpl = bpf and bpf:FindFirstChild(nameFallback or blockName)
            src = tpl and (tpl:FindFirstChild("PPart") or tpl.PrimaryPart)
        end
        if src then
            local p = src:Clone()
            for _, d in ipairs(p:GetChildren()) do if not d:IsA("DataModelMesh") and not d:IsA("Decal") and not d:IsA("Texture") then d:Destroy() end end
            p.Anchored = true; p.CFrame = CFrame.new(); p.Parent = c.vp
            local m = math.max(p.Size.X, p.Size.Y, p.Size.Z)
            c.cam.CFrame = CFrame.new(Vector3.new(1, 0.85, 1).Unit * m * 1.55, Vector3.zero)
        end
        local nm = blockModel and blockModel.Name or nameFallback or blockName
        c.cnt.Text = tostring(ownedOf(nm))
        if not blockModel then
            for _, ch in ipairs(c.vp:GetChildren()) do if ch:IsA("BasePart") or ch:IsA("Model") then ch:Destroy() end end
            c.cnt.Text = ""
        end
    end)
end
local function mkSmall(parent, txt, x, y, w)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(0, w or 22, 0, 22); b.Position = UDim2.new(0, x, 0, y); b.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
    b.BackgroundTransparency = 0.35; b.TextColor3 = Color3.new(1, 1, 1); b.Font = Enum.Font.GothamBold; b.TextSize = 16; b.Text = txt
    corner(b, UDim.new(0, 3))
    return b
end

-- ---------- SPRB_Tasi paneli ----------
local mp = Instance.new("Frame", gui)
_toolMode.mp = mp
mp.BackgroundTransparency = 1; mp.Size = UDim2.new(0, 140, 0, 220); mp.Position = UDim2.new(0, 22, 0.42, 0); mp.Visible = false
local mPlus = mkSmall(mp, "+", 2, 0)
local mCard = mkCard(mp, 30)
local pill = Instance.new("Frame", mp)
pill.Size = UDim2.new(0, 132, 0, 32); pill.Position = UDim2.new(0, -7, 0, 154); pill.BackgroundColor3 = Color3.fromRGB(150, 150, 150); pill.BackgroundTransparency = 0.3
corner(pill, UDim.new(0.5, 0))
local pl = Instance.new("TextLabel", pill)
pl.BackgroundTransparency = 1; pl.Size = UDim2.new(1, -50, 1, 0); pl.Position = UDim2.new(0, 25, 0, 0)
pl.Font = Enum.Font.Fantasy; pl.TextSize = 20; pl.TextScaled = true; pl.TextColor3 = Color3.fromRGB(70, 70, 70)
local pL = Instance.new("TextButton", pill); pL.BackgroundTransparency = 1; pL.Size = UDim2.new(0, 24, 1, 0); pL.Text = "\u{25C0}"
pL.TextColor3 = Color3.fromRGB(110, 110, 110); pL.Font = Enum.Font.GothamBold; pL.TextSize = 18
local pR = pL:Clone(); pR.Parent = pill; pR.Position = UDim2.new(1, -24, 0, 0); pR.Text = "\u{25B6}"
-- + ayar acilir kutusu
local mSet = Instance.new("Frame", mp)
mSet.Size = UDim2.new(0, 150, 0, 62); mSet.Position = UDim2.new(0, 30, 0, 0); mSet.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
mSet.BackgroundTransparency = 0.15; mSet.Visible = false; corner(mSet)
local function setBtn(t, y, cb)
    local b = Instance.new("TextButton", mSet)
    b.Size = UDim2.new(1, -8, 0, 24); b.Position = UDim2.new(0, 4, 0, y); b.BackgroundColor3 = Color3.fromRGB(60, 70, 95)
    b.TextColor3 = Color3.new(1, 1, 1); b.Font = Enum.Font.Code; b.TextSize = 12; b.Text = t; corner(b, UDim.new(0, 4))
    b.MouseButton1Click:Connect(function() cb(b) end)
    return b
end
setBtn(GENV.SPRB_T("step", 1), 4, function(b) moveStep = moveStep % #MOVE_STEPS + 1; b.Text = GENV.SPRB_T("step", MOVE_STEPS[moveStep]) end)
setBtn(GENV.SPRB_T("ang", 15), 32, function(b) angStep = angStep % #ANG_STEPS + 1; b.Text = GENV.SPRB_T("ang", ANG_STEPS[angStep]) end)
setBtn(GENV.SPRB_T("cc_cli"), 60, function(b) ccServer = not ccServer; b.Text = ccServer and GENV.SPRB_T("cc_srv") or GENV.SPRB_T("cc_cli") end).Visible = false   -- CC ayari gizlendi (varsayilan: istemci)
-- elle yazma kutulari (dugmenin yaninda): yazilan deger listeye ozel satir olarak eklenir, dugme yine hazir degerler arasinda kayar
GENV.SPRB_CMOVE = nil; GENV.SPRB_CANG = nil   -- yeniden calistirmada eski ozel satir indeksi kalmasin
do
    local function typedBox(y, tbl, getIdx, setIdx, btn, key)
        btn.Size = UDim2.new(1, -54, 0, 24)
        local tb = Instance.new("TextBox", mSet)
        tb.Size = UDim2.new(0, 42, 0, 24); tb.Position = UDim2.new(1, -46, 0, y); tb.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
        tb.TextColor3 = Color3.new(1, 1, 1); tb.Font = Enum.Font.Code; tb.TextSize = 12; tb.TextScaled = true; tb.ClearTextOnFocus = true
        tb.PlaceholderText = "..."; tb.Text = ""; corner(tb, UDim.new(0, 4))
        tb.FocusLost:Connect(function()
            local v = tonumber(tb.Text)
            if v and v > 0 then
                local ci = GENV[key]
                if ci and tbl[ci] then tbl[ci] = v else tbl[#tbl + 1] = v; GENV[key] = #tbl end
                setIdx(GENV[key]); btn.Text = GENV.SPRB_T(key == "SPRB_CMOVE" and "step" or "ang", v)
            end
            tb.Text = ""
        end)
    end
    local kids = mSet:GetChildren()
    local bStep, bAng
    for _, k in ipairs(kids) do if k:IsA("TextButton") then if k.Position.Y.Offset == 4 then bStep = k elseif k.Position.Y.Offset == 32 then bAng = k end end end
    if bStep then typedBox(4, MOVE_STEPS, function() return moveStep end, function(i) moveStep = i end, bStep, "SPRB_CMOVE") end
    if bAng then typedBox(32, ANG_STEPS, function() return angStep end, function(i) angStep = i end, bAng, "SPRB_CANG") end
end
mPlus.MouseButton1Click:Connect(function() if GENV.SPRB_MROW then GENV.SPRB_MROW.Visible = not GENV.SPRB_MROW.Visible end end)   -- + : Olcek satirini ac/kapa (oyundaki Trowel gibi)

-- ---------- SPRB_Boyut paneli ----------
local sp = Instance.new("Frame", gui)
_toolMode.sp = sp
sp.BackgroundTransparency = 1; sp.Size = UDim2.new(0, 200, 0, 220); sp.Position = UDim2.new(0, 22, 0.42, 0); sp.Visible = false
local sPlus = mkSmall(sp, "+", 2, 0)
local sLbl = Instance.new("TextLabel", sp)
sLbl.BackgroundColor3 = Color3.fromRGB(150, 150, 150); sLbl.BackgroundTransparency = 0.3; sLbl.Size = UDim2.new(0, 66, 0, 26); sLbl.TextScaled = true; sLbl.Position = UDim2.new(0, 28, 0, -2)
sLbl.Font = Enum.Font.Fantasy; sLbl.TextSize = 20; sLbl.TextColor3 = Color3.new(1, 1, 1); sLbl.Text = GENV.SPRB_T("scale"); corner(sLbl, UDim.new(0, 3))
local sStep = Instance.new("TextBox", sp)
sStep.BackgroundColor3 = Color3.fromRGB(120, 120, 120); sStep.BackgroundTransparency = 0.3; sStep.Size = UDim2.new(0, 62, 0, 26); sStep.Position = UDim2.new(0, 98, 0, -2); sStep.TextScaled = true
sStep.Font = Enum.Font.Fantasy; sStep.TextSize = 20; sStep.TextColor3 = Color3.new(1, 1, 1); sStep.Text = "1"; sStep.ClearTextOnFocus = false; corner(sStep, UDim.new(0, 3))
local sArrow = Instance.new("TextButton", sp)
sArrow.BackgroundTransparency = 1; sArrow.Size = UDim2.new(0, 24, 0, 26); sArrow.Position = UDim2.new(0, 164, 0, -2)
sArrow.Text = "\u{25B6}"; sArrow.TextColor3 = Color3.fromRGB(150, 150, 150); sArrow.Font = Enum.Font.GothamBold; sArrow.TextSize = 20
local SIZE_PRESETS = {1, 0.5, 2, 4, 15}
local function readStep() local v = tonumber((sStep.Text:gsub(",", "."))); if v and v > 0 then sizeStepVal = v else sStep.Text = tostring(sizeStepVal) end end
sStep.FocusLost:Connect(readStep)
sArrow.MouseButton1Click:Connect(function()
    local nxt = SIZE_PRESETS[1]
    for i, v in ipairs(SIZE_PRESETS) do if v == sizeStepVal then nxt = SIZE_PRESETS[i % #SIZE_PRESETS + 1] end end
    sizeStepVal = nxt; sStep.Text = tostring(nxt)
end)
local sCard = mkCard(sp, 30)
local sSize = Instance.new("TextBox", sp)
sSize.BackgroundColor3 = Color3.fromRGB(70, 70, 70); sSize.BackgroundTransparency = 0.25; sSize.Size = UDim2.new(0, 100, 0, 30); sSize.Position = UDim2.new(0, 8, 0, 154)
sSize.Font = Enum.Font.Fantasy; sSize.TextSize = 22; sSize.TextColor3 = Color3.new(1, 1, 1); sSize.Text = ""; sSize.ClearTextOnFocus = false
corner(sSize, UDim.new(0, 2))
do   -- parca sayaci: istenen boyut kac parcaya bolunecek (sunucu limiti SPLIT_MAX)
    local c = Instance.new("TextLabel", sp)
    c.BackgroundColor3 = Color3.fromRGB(60, 90, 60); c.BackgroundTransparency = 0.25
    c.Size = UDim2.new(0, 88, 0, 30); c.Position = UDim2.new(0, 8, 0, 206)
    c.Font = Enum.Font.Fantasy; c.TextSize = 18; c.TextScaled = true; c.TextColor3 = Color3.new(1, 1, 1); c.Text = ""
    corner(c, UDim.new(0, 2))
    GENV.SPRB_CNT = c
    -- GENISLIK / YUKSEKLIK / DERINLIK: yaz + Enter = uygula (0,5 de olur)
    sSize.Visible = false
    local L = GENV.SPRB_L
    local f = Instance.new("Frame", sp); f.BackgroundTransparency = 1; f.Size = UDim2.new(0, 198, 0, 48); f.Position = UDim2.new(0, 8, 0, 154)
    GENV.SPRB_DIMF = f
    GENV.SPRB_DIM = {}
    for i, nm in ipairs({L("Geni\u{015F}lik", "Width", "Ancho"), L("Y\u{00FC}kseklik", "Height", "Alto"), L("Derinlik", "Depth", "Fondo")}) do
        local l = Instance.new("TextLabel", f); l.Size = UDim2.new(0, 62, 0, 14); l.Position = UDim2.new(0, (i - 1) * 66, 0, 0); l.BackgroundTransparency = 1
        l.Font = Enum.Font.GothamBold; l.TextSize = 11; l.TextColor3 = Color3.new(1, 1, 1); l.TextStrokeTransparency = 0.5; l.Text = nm
        local b = Instance.new("TextBox", f); b.Size = UDim2.new(0, 62, 0, 30); b.Position = UDim2.new(0, (i - 1) * 66, 0, 15); b.BackgroundColor3 = Color3.fromRGB(70, 70, 70); b.BackgroundTransparency = 0.25
        b.Font = Enum.Font.GothamBold; b.TextSize = 15; b.TextScaled = false; b.TextColor3 = Color3.new(1, 1, 1); b.Text = ""; b.ClearTextOnFocus = false; corner(b, UDim.new(0, 3))
        b.FocusLost:Connect(function() if GENV.SPRB_DIMSET then GENV.SPRB_DIMSET() end end)
        GENV.SPRB_DIM[i] = b
    end
end
-- + : Olcek satiri + boyut kutusu + parca sayaci ac/kapa (oyundaki Olcek araci gibi)
sPlus.MouseButton1Click:Connect(function()
    local v = not sLbl.Visible
    sLbl.Visible = v; sStep.Visible = v; sArrow.Visible = v; if GENV.SPRB_DIMF then GENV.SPRB_DIMF.Visible = v end
    if GENV.SPRB_CNT then GENV.SPRB_CNT.Visible = v and GENV.SPRB_CNT.Text ~= "" end
    GENV.SPRB_SHOWSZ = v
end)
GENV.SPRB_SHOWSZ = true

local function fmt(v) return (string.format("%.2f", v):gsub("%.?0+$", "")) end
local function refreshPanels()
    local m = MODES[modeIdx]
    pl.Text = m.ad; mCard.ic.Text = edit.blk and m.ic or ""
    setCard(mCard, edit.blk, blockName)
    sCard.ic.Text = edit.blk and "\u{21F2}" or ""
    setCard(sCard, edit.blk, blockName)
    if edit.ghost then
        local z = edit.ghost.Size; sSize.Text = fmt(z.X) .. "," .. fmt(z.Y) .. "," .. fmt(z.Z)
        for i, v in ipairs({z.X, z.Y, z.Z}) do local b = GENV.SPRB_DIM[i]; if not b:IsFocused() then b.Text = fmt(v) end end
        if GENV.SPRB_CNT then
            local n = (GENV.SPRB_NPIECE(z))
            GENV.SPRB_CNT.Text = n > 1 and GENV.SPRB_T("pieces", n) or ""
            GENV.SPRB_CNT.Visible = n > 1 and GENV.SPRB_SHOWSZ ~= false
        end
    else
        sSize.Text = ""
        for i = 1, 3 do GENV.SPRB_DIM[i].Text = "" end
        if GENV.SPRB_CNT then GENV.SPRB_CNT.Text = "" end
    end
end

-- ---------- duzenleme / tutamaclar ----------
local function editClear()
    for _, k in ipairs({"ghost", "box", "h"}) do
        if edit[k] then pcall(function() edit[k]:Destroy() end) edit[k] = nil end
    end
    if edit.arrF then pcall(function() edit.arrF:Destroy() end) edit.arrF = nil end
    edit.arr = nil
    edit.blk = nil; edit.dragging = false; edit.groupId = nil
    refreshPanels()
end
local function ghostColor()
    local g, zone = edit.ghost, myZone()
    if not (g and zone and edit.blk and edit.blk.Parent) then return end
    local pp0 = edit.blk.PPart
    g.Material = pp0.Material; g.Color = pp0.Color; g.Transparency = GA_VALS[ghostAlpha]
    if not allowed(zone, g.Position) then g.Material = Enum.Material.Neon; g.Color = Color3.fromRGB(255, 60, 60) end
end
-- ---------- parca grubu yardimcilari (bolunmus parcalar tek blok gibi) ----------
local function groupPieces(gid)
    local out = {}
    local root = WS:FindFirstChild("Blocks") and WS.Blocks:FindFirstChild(LP.Name)
    if root then for _, m in ipairs(root:GetChildren()) do
        if m:GetAttribute("SPRBPiece") == gid and m:FindFirstChild("PPart") then out[#out + 1] = m end
    end end
    return out
end
local function groupAABB(pieces)
    local mn, mx
    for _, m in ipairs(pieces) do
        local pp = m.PPart; local cf, hz = pp.CFrame, pp.Size / 2
        for _, ax in ipairs({-1, 1}) do for _, ay in ipairs({-1, 1}) do for _, az in ipairs({-1, 1}) do
            local pt = (cf * CFrame.new(ax * hz.X, ay * hz.Y, az * hz.Z)).Position
            if not mn then mn, mx = pt, pt else
                mn = Vector3.new(math.min(mn.X, pt.X), math.min(mn.Y, pt.Y), math.min(mn.Z, pt.Z))
                mx = Vector3.new(math.max(mx.X, pt.X), math.max(mx.Y, pt.Y), math.max(mx.Z, pt.Z))
            end
        end end end
    end
    if not mn then return nil end
    return CFrame.new((mn + mx) / 2), (mx - mn)
end

-- otomatik uygulama: ayni blogun henuz BASLAMAMIS isi kuyruktaysa yenisi eklenmez, o is guncellenir (son konum kazanir)
local function autoApply(kind)
    if not (edit.blk and edit.blk.Parent and edit.ghost) then return end
    local zone = myZone(); if not zone then return end
    local g = edit.ghost
    if kind == "tasi" and not edit.groupId and GENV.SPRB_ItemFitPP and edit.blk.Name:sub(-5) ~= "Block" then   -- ESYA: dip dibe, ic ice degil
        local ncf, st = GENV.SPRB_ItemFitPP(edit.blk.Name, g.CFrame, Vector3.new(0, 1, 0), edit.blk)
        if st == "temas" then g.CFrame = ncf; log("TEMAS | tasi " .. edit.blk.Name .. ": komsuya yapistirildi") end
        if st == "dolu" then notify(GENV.SPRB_L("Yer dolu", "Spot taken", "Lugar ocupado")) end
    end
    local okT, why = allowed(zone, g.Position)
    if not okT then notify(GENV.SPRB_T("n_no", tostring(why))) return end
    local pp0 = edit.blk.PPart
    if kind == "boyut" and edit.groupId then
        local gid = edit.groupId
        local pieces = groupPieces(gid)
        local newSize = g.Size
        local col = pp0.Color
        local nm = edit.blk.Name
        pcall(equipAllTools)
        -- parca boyutunu ve sayisini splitTiles ile ayni hesapla, 1 parca icin gereken sloti x parca sayisi = GRUP TOPLAMI
        local SMAX = SPLIT_MAX
        local nx = math.max(1, math.ceil(newSize.X / SMAX.X))
        local ny = math.max(1, math.ceil(newSize.Y / SMAX.Y))
        local nz = math.max(1, math.ceil(newSize.Z / SMAX.Z))
        local nPieces = nx * ny * nz
        local pieceVol = (newSize.X / nx) * (newSize.Y / ny) * (newSize.Z / nz)
        local bv = blockSize(nm); local baseVol = bv.X * bv.Y * bv.Z; if baseVol <= 0 then baseVol = 8 end
        local pieceSlots = math.ceil(pieceVol / baseVol)
        local total = pieceSlots * nPieces
        log(string.format("GRUP BOYUT | %s -> %s/%s/%s | %d eski parca (yenisi oturunca silinir) | %d parca x %d slot = %d slot gerekli",
            nm, fmt(newSize.X), fmt(newSize.Y), fmt(newSize.Z), #pieces, nPieces, pieceSlots, total))
        -- INF burada YAPILMAZ: worker araclari ele aldiktan sonra yapar (araclar yeniden ele alininca cogalan blok siliniyordu)
        local job = {name = nm, worldCF = g.CFrame, zone = zone, keepServo = false, newSize = newSize, color = col}
        local p1 = #pieces == 1 and pieces[1]:FindFirstChild("PPart")
        if p1 and p1.CFrame.LookVector:Dot(g.CFrame.LookVector) > 0.999 and p1.CFrame.UpVector:Dot(g.CFrame.UpVector) > 0.999 then job.existing = pieces[1]   -- tek parca: ayni blok buyur
        else job._oldR = {list = pieces, n = 1, ok = 0} end   -- eski parcalar, yenilerin hepsi oturunca silinir
        job.ghost = newGhost(g.CFrame, newSize, nil, true)
        queue[#queue + 1] = job
        editClear()
        worker(); return
    end
    if kind == "klon" then
        local tplSize = blockSize(edit.blk.Name)
        local job = {name = edit.blk.Name, worldCF = g.CFrame, zone = zone, keepServo = false,
            newSize = ((g.Size - tplSize).Magnitude > 0.01) and g.Size or nil, color = pp0.Color}
        job.ghost = newGhost(g.CFrame, g.Size, nil, true)
        queue[#queue + 1] = job
        log(string.format("KLON | %s -> %.1f/%.1f/%.1f (envanter %d)", edit.blk.Name, g.Position.X, g.Position.Y, g.Position.Z, ownedOf(edit.blk.Name)))
        worker(); return
    end
    local newSize = (kind == "boyut" and (g.Size - pp0.Size).Magnitude > 0.01) and g.Size or nil
    for _, q in ipairs(queue) do
        if q.existing == edit.blk then
            q.worldCF = g.CFrame
            if kind == "boyut" then q.newSize = newSize or q.newSize end
            if q.ghost then pcall(function() q.ghost.CFrame = g.CFrame; q.ghost.Size = g.Size end) end
            log("  (bekleyen is guncellendi: son konum/boyut)")
            return
        end
    end
    local job = {name = edit.blk.Name, worldCF = g.CFrame, zone = zone, keepServo = false, existing = edit.blk, newSize = newSize}
    job.ghost = newGhost(g.CFrame, g.Size, nil, true)
    queue[#queue + 1] = job
    log(string.format("%s | %s -> %.1f/%.1f/%.1f%s", kind == "boyut" and "BOYUT" or "TASI", edit.blk.Name, g.Position.X, g.Position.Y, g.Position.Z,
        newSize and string.format(" boyut %s,%s,%s", fmt(newSize.X), fmt(newSize.Y), fmt(newSize.Z)) or ""))
    worker()
end
local function dragAccel(d)   -- 30 stud'dan sonra surukleme 4x hizlanir: fare ekran kenarina dayansa da uzak mesafeye ulasilir
    local a = math.abs(d)
    if a <= 30 then return d end
    return (d < 0 and -1 or 1) * (30 + (a - 30) * 4)
end
local function buildHandles()
    if edit.h then pcall(function() edit.h:Destroy() end) edit.h = nil end
    local g = edit.ghost; if not g then return end
    local kind
    local IBX = (edit.tool == "boyut") and edit.blk and not edit.groupId and GENV.SPRB_ItemBox and GENV.SPRB_ItemBox(edit.blk.Name) or nil
    if IBX then
        -- ESYA: buyutulemez -> tutamac surukleyince o yone YAN YANA DIP DIBE kopyalar (ornek: 8 zipkin)
        kind = "boyut"
        local blk = edit.blk
        local nm = blk.Name
        local pcf0 = blk.PPart.CFrame
        edit.arr = edit.arr or {0, 0, 0, 0, 0, 0}   -- +X -X +Y -Y +Z -Z kac kopya
        local AX = {Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, -1, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1)}
        local function unitOf(k) local s3 = IBX.size; return ((k <= 2) and s3.X or (k <= 4) and s3.Y or s3.Z) + 0.01 end
        local function offsets()
            local A = edit.arr
            local xs, ys, zs = {}, {}, {}
            for i = -A[2], A[1] do xs[#xs + 1] = i end
            for i = -A[4], A[3] do ys[#ys + 1] = i end
            for i = -A[6], A[5] do zs[#zs + 1] = i end
            local out = {}
            for _, x in ipairs(xs) do for _, y in ipairs(ys) do for _, z in ipairs(zs) do
                if not (x == 0 and y == 0 and z == 0) then out[#out + 1] = Vector3.new(x * unitOf(1), y * unitOf(3), z * unitOf(5)) end
            end end end
            return out
        end
        local function drawArr()
            if edit.arrF then pcall(function() edit.arrF:Destroy() end) end
            local f = Instance.new("Folder"); f.Name = "SPRB_Arr"; f.Parent = ghostFolder; edit.arrF = f
            local offs = offsets()
            local tpl = RepS.BuildingParts:FindFirstChild(nm)
            for k, o in ipairs(offs) do
                if k > 150 then break end   -- cok fazlaysa ilk 150 gercek model, gerisi sayida
                local cfk = pcf0 * CFrame.new(o)
                if tpl then
                    pcall(function()
                        local cl = tpl:Clone()
                        for _, d in ipairs(cl:GetDescendants()) do
                            if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Sound") then d:Destroy()
                            elseif d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false; d.CastShadow = false; if d.Transparency < 1 then d.Transparency = math.max(d.Transparency, 0.45) end end
                        end
                        local pp = cl:FindFirstChild("PPart"); cl.PrimaryPart = pp
                        cl:PivotTo(cfk * pp.CFrame:ToObjectSpace(cl:GetPivot()))
                        cl.Parent = f
                    end)
                end
            end
            local bb = Instance.new("BillboardGui"); bb.Size = UDim2.new(0, 90, 0, 30); bb.AlwaysOnTop = true; bb.Adornee = g; bb.StudsOffset = Vector3.new(0, IBX.size.Y / 2 + 3, 0); bb.Parent = f
            local tl = Instance.new("TextLabel", bb); tl.Size = UDim2.new(1, 0, 1, 0); tl.BackgroundTransparency = 1; tl.Font = Enum.Font.GothamBold; tl.TextScaled = true
            tl.TextColor3 = Color3.fromRGB(150, 255, 170); tl.TextStrokeTransparency = 0.2; tl.Text = "x" .. (#offs + 1)
        end
        local h = Instance.new("Handles"); h.Style = Enum.HandlesStyle.Resize; h.Adornee = g; h.Color3 = Color3.fromRGB(40, 170, 90); h.Parent = adornRoot
        local base = 0
        h.MouseButton1Down:Connect(function() edit.dragging = true end)
        h.MouseDrag:Connect(function(face, dist)
            local n = Vector3.FromNormalId(face)
            local k = (n.X > 0 and 1) or (n.X < 0 and 2) or (n.Y > 0 and 3) or (n.Y < 0 and 4) or (n.Z > 0 and 5) or 6
            if not edit.arrBase then edit.arrBase = {k = k, v = edit.arr[k]} end
            if edit.arrBase.k ~= k then edit.arrBase = {k = k, v = edit.arr[k]} end
            local c = math.max(0, edit.arrBase.v + math.floor(dragAccel(dist) / unitOf(k) + 0.5))
            if c ~= edit.arr[k] then edit.arr[k] = c; drawArr() end
        end)
        edit.up = function()
            edit.dragging = false; edit.arrBase = nil
            local offs = offsets()
            if #offs == 0 then return end
            local zone = myZone(); if not zone then return end
            for _, o in ipairs(offs) do
                local cfk = pcf0 * CFrame.new(o)
                queue[#queue + 1] = {name = nm, worldCF = cfk, zone = zone, ghost = (#offs < 400) and newGhost(GENV.SPRB_GhostCF(nm, cfk), IBX.size, nil, true) or nil, keepServo = keepServo}
            end
            local A = edit.arr
            log(string.format("COGALT | %s x%d (+X%d -X%d +Y%d -Y%d +Z%d -Z%d) | kutu %.1fx%.1fx%.1f | kuyruk %d", nm, #offs, A[1], A[2], A[3], A[4], A[5], A[6], IBX.size.X, IBX.size.Y, IBX.size.Z, #queue))
            notify(nm .. " x" .. #offs)
            edit.arr = {0, 0, 0, 0, 0, 0}
            if edit.arrF then pcall(function() edit.arrF:Destroy() end) edit.arrF = nil end
            worker()
        end
        h.MouseButton1Up:Connect(edit.up)
        edit.h = h
        return
    end
    if edit.tool == "boyut" then
        kind = "boyut"
        local h = Instance.new("Handles"); h.Style = Enum.HandlesStyle.Resize; h.Adornee = g; h.Color3 = Color3.fromRGB(13, 105, 172); h.Parent = adornRoot
        h.MouseButton1Down:Connect(function()
            readStep()
            if edit.blk and edit.blk.Parent and edit.blk:FindFirstChild("PPart") and not edit.groupId then g.Size = edit.blk.PPart.Size; g.CFrame = edit.blk.PPart.CFrame end
            edit.dragging = true; edit.startCF = g.CFrame; edit.startSize = g.Size
        end)
        h.MouseDrag:Connect(function(face, dist)
            if not (edit.startSize and edit.startCF) then edit.startSize = g.Size; edit.startCF = g.CFrame end
            local st = math.max(0.05, sizeStepVal)
            local d = math.floor(dragAccel(dist) / st + 0.5) * st
            local n = Vector3.FromNormalId(face)
            local an = Vector3.new(math.abs(n.X), math.abs(n.Y), math.abs(n.Z))
            local ns = edit.startSize + an * d
            ns = Vector3.new(math.max(0.1, ns.X), math.max(0.1, ns.Y), math.max(0.1, ns.Z))
            local grow = (ns - edit.startSize):Dot(an)
            g.Size = ns
            g.CFrame = edit.startCF + edit.startCF:VectorToWorldSpace(n * grow / 2)
            ghostColor(); refreshPanels()
        end)
        edit.up = function() edit.dragging = false; autoApply("boyut") end
        h.MouseButton1Up:Connect(edit.up)
        edit.h = h
    else
        kind = MODES[modeIdx].id
        if kind == "dondur" then
            local r = Instance.new("ArcHandles"); r.Adornee = g; r.Parent = adornRoot
            r.MouseButton1Down:Connect(function()
                if edit.blk and edit.blk.Parent and edit.blk:FindFirstChild("PPart") and not edit.groupId then g.CFrame = edit.blk.PPart.CFrame end
                edit.dragging = true; edit.startCF = g.CFrame
            end)
            r.MouseDrag:Connect(function(axis, ang)
                if not edit.startCF then edit.startCF = g.CFrame end
                local st = math.rad(ANG_STEPS[angStep])
                g.CFrame = edit.startCF * CFrame.fromAxisAngle(Vector3.FromAxis(axis), math.floor(ang / st + 0.5) * st)
                ghostColor()
            end)
            edit.up = function() edit.dragging = false; autoApply("tasi") end
            r.MouseButton1Up:Connect(edit.up)
            edit.h = r
        else
            local h = Instance.new("Handles"); h.Style = Enum.HandlesStyle.Movement; h.Adornee = g; h.Parent = adornRoot
            h.Color3 = (kind == "klon") and Color3.fromRGB(0, 210, 160) or Color3.fromRGB(13, 105, 172)
            h.MouseButton1Down:Connect(function()
                if edit.blk and edit.blk.Parent and edit.blk:FindFirstChild("PPart") and not edit.groupId then g.CFrame = edit.blk.PPart.CFrame end
                edit.dragging = true; edit.startCF = g.CFrame
            end)
            h.MouseDrag:Connect(function(face, dist)
                if not edit.startCF then edit.startCF = g.CFrame end
                local st = math.max(0.05, MOVE_STEPS[moveStep])
                g.CFrame = edit.startCF + edit.startCF:VectorToWorldSpace(Vector3.FromNormalId(face)) * (math.floor(dragAccel(dist) / st + 0.5) * st)
                ghostColor()
            end)
            edit.up = function()
                edit.dragging = false
                if kind == "klon" then
                    if (g.Position - edit.startCF.Position).Magnitude > 0.01 then autoApply("klon") end
                    g.CFrame = edit.blk and edit.blk.Parent and edit.blk.PPart.CFrame or g.CFrame   -- klondan sonra hayalet asil bloga doner
                    ghostColor()
                else
                    autoApply("tasi")
                end
            end
            h.MouseButton1Up:Connect(edit.up)
            edit.h = h
        end
    end
end
local function editStart(m, toolKind)
    for _, k in ipairs({"ghost", "box", "h"}) do if edit[k] then pcall(function() edit[k]:Destroy() end) edit[k] = nil end end
    edit.blk, edit.tool, edit.groupId = m, toolKind, nil
    local pp0 = m.PPart
    local g = Instance.new("Part")
    g.Anchored = true; g.CanCollide = false; g.CanQuery = false; g.CanTouch = false
    g.Size = pp0.Size; g.CFrame = pp0.CFrame; g.Parent = ghostFolder
    edit.ghost = g
    ghostColor()
    local sb = Instance.new("SelectionBox"); sb.Adornee = pp0; sb.LineThickness = 0.05; sb.Color3 = Color3.fromRGB(13, 105, 172); sb.Parent = ghostFolder
    edit.box = sb
    buildHandles(); refreshPanels()
end
local function editStartGroup(m, gid)
    for _, k in ipairs({"ghost", "box", "h"}) do if edit[k] then pcall(function() edit[k]:Destroy() end) edit[k] = nil end end
    local pieces = groupPieces(gid)
    local cf, size = groupAABB(pieces)
    if not cf then return editStart(m, "boyut") end
    edit.blk, edit.tool, edit.groupId = m, "boyut", gid
    local g = Instance.new("Part")
    g.Anchored = true; g.CanCollide = false; g.CanQuery = false; g.CanTouch = false
    g.Size = size; g.CFrame = cf; g.Parent = ghostFolder
    g.Material = m.PPart.Material; g.Color = m.PPart.Color; g.Transparency = GA_VALS[ghostAlpha]
    edit.ghost = g
    local sb = Instance.new("SelectionBox"); sb.Adornee = g; sb.LineThickness = 0.06; sb.Color3 = Color3.fromRGB(230, 150, 0); sb.Parent = ghostFolder
    edit.box = sb
    buildHandles(); refreshPanels()
    notify(GENV.SPRB_T("n_group", #pieces, fmt(size.X), fmt(size.Y), fmt(size.Z)))
end
local function stepMode(d)
    modeIdx = (modeIdx - 1 + d) % #MODES + 1
    if edit.blk and edit.tool == "tasi" then
        if edit.ghost and edit.blk.Parent then edit.ghost.CFrame = edit.blk.PPart.CFrame; ghostColor() end
        buildHandles()
    end
    log("TASI | mod " .. MODES[modeIdx].id)
    if GENV.SPRB_GRPMODE then GENV.SPRB_GRPMODE() end
    refreshPanels()
end
pL.MouseButton1Click:Connect(function() stepMode(-1) end)
pR.MouseButton1Click:Connect(function() stepMode(1) end)
sSize.FocusLost:Connect(function()
    if edit.tool ~= "boyut" or not edit.ghost then refreshPanels() return end
    local x, y, z = string.match(sSize.Text, "^%s*([%d%.]+)%s*[,; ]%s*([%d%.]+)%s*[,; ]%s*([%d%.]+)%s*$")
    x, y, z = tonumber(x), tonumber(y), tonumber(z)
    if x and y and z and x > 0 and y > 0 and z > 0 then
        edit.ghost.Size = Vector3.new(x, y, z); ghostColor(); refreshPanels(); autoApply("boyut")
    else refreshPanels() end
end)
GENV.SPRB_DIMSET = function()
    if edit.tool ~= "boyut" or not (edit.ghost and edit.blk and edit.blk.Parent) then refreshPanels() return end
    if edit.blk.Name:sub(-5) ~= "Block" then notify(GENV.SPRB_L("E\u{015F}ya boyutu de\u{011F}i\u{015F}mez; tutamac\u{0131} \u{00E7}ekerek \u{00E7}o\u{011F}alt", "Items can't be resized; drag the handle to copy", "Los objetos no cambian de tama\u{00F1}o; arrastra para copiar")) refreshPanels() return end
    local v = {}
    for i = 1, 3 do v[i] = tonumber((GENV.SPRB_DIM[i].Text:gsub(",", "."))) end
    if not (v[1] and v[2] and v[3] and math.min(v[1], v[2], v[3]) >= 0.05) then notify(GENV.SPRB_L("Say\u{0131} yaz (\u{00F6}rnek 20 ya da 0,5)", "Type a number (e.g. 20 or 0.5)", "Escribe un n\u{00FA}mero (ej. 20 o 0,5)")) refreshPanels() return end
    local ns = Vector3.new(v[1], v[2], v[3])
    if (ns - edit.ghost.Size).Magnitude < 0.01 then return end
    edit.ghost.Size = ns; ghostColor(); refreshPanels(); autoApply("boyut")
end
local function onToolClick(toolKind)
    if edit.dragging then return end
    local m = ownBlock(mouse.Target)
    if m ~= edit.blk or not m then log(string.format("TASI TIK | %s | mod %s | blok %s", toolKind, MODES[modeIdx].id, m and m.Name or "YOK")) end
    if m then
        local gid = (toolKind == "boyut") and m:GetAttribute("SPRBPiece") or nil
        if gid then
            if edit.groupId ~= gid or edit.tool ~= "boyut" then editStartGroup(m, gid) end
        elseif m ~= edit.blk or edit.tool ~= toolKind then editStart(m, toolKind) end
    elseif not edit.blk then notify(GENV.SPRB_T("n_clickown")) end
end
tMove.Activated:Connect(function() end)   -- sol tik UIS MB1 ile islenir (asagida)
tScale.Activated:Connect(function() onToolClick("boyut") end)
tMove.Equipped:Connect(function() edit.dragging = false; if GENV.SPRB_BINDMODE and GENV.SPRB_SETBIND then GENV.SPRB_SETBIND(false) end; mp.Visible = true; sp.Visible = false; refreshPanels(); if bringFront then bringFront() end; if setThrowHidden then setThrowHidden(true) end end)
tMove.Unequipped:Connect(function() mp.Visible = false; mSet.Visible = false; if edit.tool == "tasi" then editClear() end; if setThrowHidden then setThrowHidden(false) end end)
tScale.Equipped:Connect(function() edit.dragging = false; if GENV.SPRB_BINDMODE and GENV.SPRB_SETBIND then GENV.SPRB_SETBIND(false) end; sp.Visible = true; mp.Visible = false; refreshPanels(); if bringFront then bringFront() end; if setThrowHidden then setThrowHidden(true) end end)
tScale.Unequipped:Connect(function() sp.Visible = false; if edit.tool == "boyut" then editClear() end; if setThrowHidden then setThrowHidden(false) end end)
-- olunce/yeniden dogunca araclar cantadan silinir; otomatik geri koy
LP.CharacterAdded:Connect(function()
    task.wait(0.4)
    local bp2 = LP:FindFirstChild("Backpack") or LP:WaitForChild("Backpack", 6)
    if not bp2 then return end
    editClear()
    for _, t in ipairs({tool, tMove, tScale, GENV.SPRB_TBIND}) do
        if t and t.Parent ~= bp2 and not (LP.Character and t.Parent == LP.Character) then pcall(function() t.Parent = bp2 end) end
    end
    toolsReady = false
    log("yeniden dogdun: SPRB araclari cantaya geri kondu")
end)
-- ===== COKLU SECME (Shift+tik ekle/cikar; Sag-tik surukle kutu secme; grup tasima) =====
local UIS_ms = game:GetService("UserInputService")
local CAM = function() return WS.CurrentCamera end
local FAINT = Color3.fromRGB(120, 200, 255)
local msel, mselList = {}, {}
local gH, gAnchor, gGhosts = nil, nil, {}
local function tasiActive() return mp.Visible and not GENV.SPRB_BINDMODE and not GENV.SPRB_NOCLICK end
local function clearGroupMove()
    if gH then pcall(function() gH:Destroy() end) gH = nil end
    if gAnchor then pcall(function() gAnchor:Destroy() end) gAnchor = nil end
    for _, g in ipairs(gGhosts) do pcall(function() g:Destroy() end) end
    gGhosts = {}
end
local function mselClear()
    for _, b in pairs(msel) do pcall(function() b:Destroy() end) end
    msel, mselList = {}, {}
    clearGroupMove()
end
local function glowBox(m)
    local hl = Instance.new("Highlight")
    hl.Adornee = m; hl.FillColor = FAINT; hl.FillTransparency = 0.65; hl.OutlineColor = FAINT; hl.OutlineTransparency = 0.1
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = ghostFolder
    return hl
end
local buildGroupMove
local function mselAdd(m)
    if msel[m] or (GENV.SPRB_SURM and GENV.SPRB_SURM[m]) then return false end
    msel[m] = glowBox(m); mselList[#mselList + 1] = m
    return true
end
local lastTog = {}
local function mselToggle(m)
    local now = os.clock()
    if lastTog[m] and now - lastTog[m] < 0.25 then return end
    lastTog[m] = now
    if msel[m] then
        pcall(function() msel[m]:Destroy() end); msel[m] = nil
        for i, x in ipairs(mselList) do if x == m then table.remove(mselList, i) break end end
    else
        mselAdd(m)
    end
    buildGroupMove()
end
buildGroupMove = function()
    clearGroupMove()
    if #mselList == 0 then return end
    local valid = {}
    for _, m in ipairs(mselList) do if m.Parent and m:FindFirstChild("PPart") then valid[#valid + 1] = m end end
    if #valid == 0 then return end
    local bcf, bsz = groupAABB(valid)
    if not bcf then return end
    -- tutamaclar gorunsun: capa = secimin tamamini saran kutu
    gAnchor = Instance.new("Part")
    gAnchor.Anchored = true; gAnchor.CanCollide = false; gAnchor.CanQuery = false; gAnchor.CanTouch = false; gAnchor.Transparency = 1
    gAnchor.CFrame = bcf; gAnchor.Size = Vector3.new(math.max(2, bsz.X), math.max(2, bsz.Y), math.max(2, bsz.Z)); gAnchor.Parent = ghostFolder
    pcall(function()
        local ob = Instance.new("SelectionBox"); ob.Adornee = gAnchor; ob.LineThickness = 0.08; ob.Color3 = FAINT; ob.SurfaceTransparency = 1; ob.Parent = gAnchor
    end)
    local kind = MODES[modeIdx].id   -- hareket / dondur / klon: coklu secimde de ayni modlar
    local startCF, map
    local function begin()
        startCF = gAnchor.CFrame; map = {}
        for _, g in ipairs(gGhosts) do pcall(function() g:Destroy() end) end gGhosts = {}
        for _, m in ipairs(mselList) do
            local pp = m.Parent and m:FindFirstChild("PPart")
            if pp then
                local e = {m = m, cf = pp.CFrame, size = pp.Size, col = pp.Color}
                map[#map + 1] = e
                if #map <= 500 then   -- cok buyuk secimde ilk 500 hayalet cizilir, hepsi uygulanir
                    local g = Instance.new("Part"); g.Anchored = true; g.CanCollide = false; g.CanQuery = false; g.CanTouch = false
                    g.Material = Enum.Material.Neon; g.Color = kind == "klon" and Color3.fromRGB(0, 210, 160) or FAINT; g.Transparency = 0.55; g.Size = pp.Size; g.CFrame = pp.CFrame; g.Parent = ghostFolder
                    gGhosts[#gGhosts + 1] = g; e.g = g
                end
            end
        end
    end
    local function to(cf)   -- capa nereye giderse secim onunla birlikte gider / doner
        gAnchor.CFrame = cf
        local D = cf * startCF:Inverse()
        for _, e in ipairs(map) do e.to = D * e.cf; if e.g then e.g.CFrame = e.to end end
    end
    local function finish()
        edit.dragging = false
        if not startCF then return end
        local cf, s0, l = gAnchor.CFrame, startCF, map
        for _, g in ipairs(gGhosts) do pcall(function() g:Destroy() end) end gGhosts = {}
        startCF, map = nil, nil
        if (cf.Position - s0.Position).Magnitude < 0.01 and cf.LookVector:Dot(s0.LookVector) > 0.9999 and cf.UpVector:Dot(s0.UpVector) > 0.9999 then return end
        local zone = myZone(); if not zone then return end
        local okc, ids, wait = 0, {}, {}
        for _, q in ipairs(queue) do if q.existing then wait[q.existing] = q end end
        for _, e in ipairs(l) do
            if e.m.Parent and e.to and allowed(zone, e.to.Position) then
                okc = okc + 1
                if kind == "klon" then
                    local j = {name = e.m.Name, worldCF = e.to, zone = zone, keepServo = false, color = e.col}
                    if e.m.Name:sub(-5) == "Block" and (e.size - blockSize(e.m.Name)).Magnitude > 0.01 then j.newSize = e.size end
                    local gid = e.m:GetAttribute("SPRBPiece")
                    if gid then ids[gid] = ids[gid] or (tostring(gid) .. "k" .. math.floor(os.clock() * 1000)); j._group = ids[gid]; j._piece = true end   -- bolunmus blogun kopyasi da tek grup kalir
                    if #l < 400 then j.ghost = newGhost(e.to, e.size, nil, true) end
                    queue[#queue + 1] = j
                elseif wait[e.m] then wait[e.m].worldCF = e.to   -- henuz baslamamis isi varsa guncelle
                else queue[#queue + 1] = {name = e.m.Name, worldCF = e.to, zone = zone, keepServo = false, existing = e.m} end
            end
        end
        log(string.format("TASI GRUP | %s | %d secili, %d is kuyrukta", kind, #l, okc))
        if okc > 0 then worker() end
        notify(kind == "klon" and (GENV.SPRB_T("m_clone") .. ": " .. okc) or GENV.SPRB_T("n_gmoved", okc))
        if kind == "klon" then buildGroupMove()
        else task.delay(1.2, function() for _, m in ipairs(mselList) do if msel[m] and m.Parent then msel[m].Adornee = m end end if not edit.dragging then buildGroupMove() end end) end
    end
    GENV.SPRB_GROT = function(ax, deg)   -- R tusu / mobil dugme
        begin(); to(CFrame.new(startCF.Position) * CFrame.fromAxisAngle(ax, math.rad(deg)) * CFrame.new(-startCF.Position) * startCF); finish()
    end
    local h
    if kind == "dondur" then
        h = Instance.new("ArcHandles"); h.Adornee = gAnchor; h.Parent = adornRoot
        h.MouseDrag:Connect(function(axis, ang)
            if not startCF then return end
            local st = math.rad(ANG_STEPS[angStep])
            to(startCF * CFrame.fromAxisAngle(Vector3.FromAxis(axis), math.floor(ang / st + 0.5) * st))
        end)
    else
        h = Instance.new("Handles"); h.Adornee = gAnchor; h.Style = Enum.HandlesStyle.Movement; h.Color3 = kind == "klon" and Color3.fromRGB(0, 210, 160) or FAINT; h.Parent = adornRoot
        h.MouseDrag:Connect(function(face, dist)
            if not startCF then return end
            local st = math.max(0.05, MOVE_STEPS[moveStep])
            to(startCF + startCF:VectorToWorldSpace(Vector3.FromNormalId(face)) * (math.floor(dist / st + 0.5) * st))
        end)
    end
    h.MouseButton1Down:Connect(function() begin(); edit.dragging = true; edit.up = finish end)
    h.MouseButton1Up:Connect(finish)
    gH = h
end
GENV.SPRB_GRPMODE = function() if #mselList > 0 then buildGroupMove() end end
mselHandleClick = function()
    if not tasiActive() then return false end
    if not (GENV.SPRB_MULTI or UIS_ms:IsKeyDown(Enum.KeyCode.LeftShift) or UIS_ms:IsKeyDown(Enum.KeyCode.RightShift)) then return false end
    local m = ownBlock(mouse.Target)
    if m then mselToggle(m); notify(GENV.SPRB_T("n_sel", #mselList)) end
    return true
end
-- Sag-tik surukle kutu secme
local selFrame
local dragStart
local downPos, mbDown, dragged, downBlk = nil, false, false, nil
local function startBox()
    dragStart = downPos
    -- CANLI KUTU: suruklemeden once secili olanlar kalir; kutuya giren secilir, kutudan cikan (onceden secili degilse) birakilir
    GENV.SPRB_BOXBASE = {}
    for _, m in ipairs(mselList) do GENV.SPRB_BOXBASE[m] = true end
    GENV.SPRB_BOXT = 0
    if selFrame then selFrame:Destroy() end
    selFrame = Instance.new("Frame", gui)
    selFrame.BackgroundColor3 = FAINT; selFrame.BackgroundTransparency = 0.75; selFrame.BorderSizePixel = 0; selFrame.ZIndex = 50
    local st = Instance.new("UIStroke", selFrame); st.Color = FAINT; st.Thickness = 2; st.Transparency = 0.1
end
GENV.SPRB_BoxLive = function()
    if not (dragStart and tasiActive()) then return end
    local x0, y0, x1, y1 = dragStart.X, dragStart.Y, mouse.X, mouse.Y
    local minx, maxx, miny, maxy = math.min(x0, x1), math.max(x0, x1), math.min(y0, y1), math.max(y0, y1)
    local cam = CAM(); local root = WS:FindFirstChild("Blocks") and WS.Blocks:FindFirstChild(LP.Name)
    if not (cam and root) then return end
    local base = GENV.SPRB_BOXBASE or {}
    for _, m in ipairs(root:GetChildren()) do
        if m.Name ~= "Servo" and m:FindFirstChild("PPart") then
            local v, on = cam:WorldToViewportPoint(m.PPart.Position)
            local inside = on and v.X >= minx and v.X <= maxx and v.Y >= miny and v.Y <= maxy
            if inside then mselAdd(m)
            elseif msel[m] and not base[m] then
                pcall(function() msel[m]:Destroy() end); msel[m] = nil
                for i, x in ipairs(mselList) do if x == m then table.remove(mselList, i) break end end
            end
        end
    end
end
local function finishBox()
    if dragStart and GENV.SPRB_BoxLive then pcall(GENV.SPRB_BoxLive) end
    if not dragStart then return end
    local x0, y0 = dragStart.X, dragStart.Y
    local x1, y1 = mouse.X, mouse.Y
    dragStart = nil
    if selFrame then selFrame:Destroy() selFrame = nil end
    if not tasiActive() then return end
    local minx, maxx = math.min(x0, x1), math.max(x0, x1)
    local miny, maxy = math.min(y0, y1), math.max(y0, y1)
    if (maxx - minx) < 4 and (maxy - miny) < 4 then return end
    local cam = CAM(); if not cam then return end
    local root = WS:FindFirstChild("Blocks") and WS.Blocks:FindFirstChild(LP.Name)
    if not root then return end
    local added = 0
    if edit.blk and edit.blk.Parent and not edit.groupId and edit.tool == "tasi" then
        local single = edit.blk
        editClear()
        mselAdd(single)
    end
    for _, m in ipairs(root:GetChildren()) do
        if m.Name ~= "Servo" and m:FindFirstChild("PPart") then
            local sp, on = cam:WorldToViewportPoint(m.PPart.Position)
            if on and sp.X >= minx and sp.X <= maxx and sp.Y >= miny and sp.Y <= maxy then
                if mselAdd(m) then added = added + 1 end
            end
        end
    end
    buildGroupMove()
    notify(GENV.SPRB_T("n_sel", #mselList))
end
-- MOBIL: iki koseye dokunarak kutu secimi (ekran koordinati)
GENV.SPRB_SelRect = function(a, b)
    if not tasiActive() then return 0 end
    local minx, maxx, miny, maxy = math.min(a.X, b.X), math.max(a.X, b.X), math.min(a.Y, b.Y), math.max(a.Y, b.Y)
    local cam = CAM(); local root = WS:FindFirstChild("Blocks") and WS.Blocks:FindFirstChild(LP.Name)
    if not (cam and root) then return 0 end
    local n = 0
    for _, m in ipairs(root:GetChildren()) do
        if m.Name ~= "Servo" and m:FindFirstChild("PPart") then
            local v, on = cam:WorldToViewportPoint(m.PPart.Position)
            if on and v.X >= minx and v.X <= maxx and v.Y >= miny and v.Y <= maxy then if mselAdd(m) then n = n + 1 end end
        end
    end
    buildGroupMove()
    notify(GENV.SPRB_T("n_sel", #mselList))
    return n
end
-- fare tutamacin disinda birakilirsa oyun "birakildi" demeyebilir: surukleme yine de bitirilir (yoksa arac takili kaliyordu)
table.insert(conns, UIS_ms.InputEnded:Connect(function(i)
    if (i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch) or not edit.dragging then return end
    task.delay(0.15, function()
        if edit.dragging and edit.up and not UIS_ms:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then log("TASI | birakma algilanmadi, elle bitirildi"); edit.up() end
        edit.dragging = false
    end)
end))
-- SOL TIK: blok uzerine = tekli (shift ile coklu); bos alandan surukle = kutu secme
local function isShift() return GENV.SPRB_MULTI or UIS_ms:IsKeyDown(Enum.KeyCode.LeftShift) or UIS_ms:IsKeyDown(Enum.KeyCode.RightShift) end
table.insert(conns, UIS_ms.InputBegan:Connect(function(i, gp)
    if gp or not tasiActive() then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        downPos = Vector2.new(mouse.X, mouse.Y); mbDown = true; dragged = false
        downBlk = ownBlock(mouse.Target)
    end
end))
table.insert(conns, UIS_ms.InputChanged:Connect(function(i)
    if not (mbDown and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch)) then return end
    if not dragged and downPos and not downBlk and (Vector2.new(mouse.X, mouse.Y) - downPos).Magnitude > 6 then
        dragged = true; startBox()
    end
    if dragged and selFrame and dragStart and GENV.SPRB_BoxLive and os.clock() - (GENV.SPRB_BOXT or 0) > 0.06 then
        GENV.SPRB_BOXT = os.clock(); pcall(GENV.SPRB_BoxLive)
    end
    if dragged and selFrame and dragStart then
        local x0, y0 = dragStart.X, dragStart.Y
        local x1, y1 = mouse.X, mouse.Y
        selFrame.Position = UDim2.fromOffset(math.min(x0, x1), math.min(y0, y1))
        selFrame.Size = UDim2.fromOffset(math.abs(x1 - x0), math.abs(y1 - y0))
    end
end))
table.insert(conns, UIS_ms.InputEnded:Connect(function(i)
    if (i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch) or not mbDown then return end
    mbDown = false
    if dragged then finishBox()
    elseif downBlk and downBlk.Parent then
        if isShift() then mselToggle(downBlk); notify(GENV.SPRB_T("n_sel", #mselList))
        else
            local gid = downBlk:GetAttribute("SPRBPiece")
            if gid then
                mselClear()
                local root = WS:FindFirstChild("Blocks") and WS.Blocks:FindFirstChild(LP.Name)
                if root then for _, m in ipairs(root:GetChildren()) do if m:GetAttribute("SPRBPiece") == gid then mselAdd(m) end end end
                buildGroupMove(); notify(GENV.SPRB_T("n_pgroup", #mselList))
            else
                onToolClick("tasi")
            end
        end
    end
    dragged = false; downBlk = nil
end))
tMove.Unequipped:Connect(function()
    if selFrame then selFrame:Destroy() selFrame = nil end
    dragStart = nil; mbDown = false; dragged = false; downBlk = nil
end)
-- Tasi birakilinca / Backspace: coklu secimi de temizle
tMove.Unequipped:Connect(function() mselClear() end)
table.insert(conns, UIS_ms.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.Backspace and tasiActive() then mselClear() end
end))
table.insert(conns, game:GetService("UserInputService").InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.R and #mselList > 0 and tasiActive() and not edit.dragging and GENV.SPRB_GROT then GENV.SPRB_GROT(Vector3.new(0, 1, 0), 90) return end
    if gp or not edit.ghost then return end
    if i.KeyCode == Enum.KeyCode.Backspace then editClear()
    elseif i.KeyCode == Enum.KeyCode.R and edit.tool == "tasi" and not edit.dragging then
        edit.ghost.CFrame = edit.ghost.CFrame * CFrame.Angles(0, math.rad(90), 0); ghostColor(); autoApply("tasi")
    end
end))
task.spawn(function()   -- kalan blok sayisi canli
    while gui.Parent do
        if mp.Visible or sp.Visible then pcall(function()
            if edit.blk then
                local nm = edit.blk.Name
                mCard.cnt.Text = tostring(ownedOf(nm)); sCard.cnt.Text = tostring(ownedOf(nm))
            else
                mCard.cnt.Text = ""; sCard.cnt.Text = ""
            end
        end) end
        task.wait(0.5)
    end
end)

GENV.SPRB_LTAB.mob_rot = {"D\u{00D6}ND\u{00DC}R (R)", "ROTATE (R)", "GIRAR (R)"}
GENV.SPRB_LTAB.mob_m_off = {"\u{00C7}OKLU SE\u{00C7}\u{0130}M: KAPALI", "MULTI-SELECT: OFF", "SELECCI\u{00D3}N M\u{00DA}LTIPLE: NO"}
GENV.SPRB_LTAB.mob_m_on = {"\u{00C7}OKLU SE\u{00C7}\u{0130}M: A\u{00C7}IK", "MULTI-SELECT: ON", "SELECCI\u{00D3}N M\u{00DA}LTIPLE: S\u{00CD}"}
GENV.SPRB_LTAB.mob_clr = {"TEM\u{0130}ZLE", "CLEAR", "LIMPIAR"}

-- ===== TELEFON OLCEGI (sagdaki dugmeler ve nisangah kaldirildi; alet elde: tikla / dokun = koy) =====
do
    local scales = {}
    GENV.SPRB_MULTI = false
    GENV.SPRB_MobApply = function()
        local on = GENV.SPRB_MOB
        local vp = (WS.CurrentCamera and WS.CurrentCamera.ViewportSize) or Vector2.new(800, 400)
        local sc = on and math.clamp(vp.Y / 460, 0.7, 1.1) or 1
        for _, o in ipairs({frame, mp, sp}) do
            local u = scales[o]; if not u then u = Instance.new("UIScale", o); scales[o] = u end
            u.Scale = (o == mp or o == sp) and (on and math.clamp(sc * 1.15, 0.85, 1.3) or 1) or sc
        end
        log("CIHAZ | " .. (on and "MOBIL" or "PC") .. string.format(" | olcek %.2f", sc))
    end
    pcall(GENV.SPRB_MobApply)
end


-- ===== TASI: Olcek (adim) satiri, oyundaki Trowel paneli gibi; + ile acilip kapanir =====
;(function()
    mSet.Visible = false
    local row = Instance.new("Frame", mp)
    row.BackgroundTransparency = 1; row.Size = UDim2.new(0, 170, 0, 26); row.Position = UDim2.new(0, 28, 0, -2)
    GENV.SPRB_MROW = row
    local l = Instance.new("TextLabel", row)
    l.BackgroundColor3 = Color3.fromRGB(150, 150, 150); l.BackgroundTransparency = 0.3; l.Size = UDim2.new(0, 66, 0, 26)
    l.Font = Enum.Font.Fantasy; l.TextScaled = true; l.TextColor3 = Color3.new(1, 1, 1); l.Text = GENV.SPRB_T("scale"); corner(l, UDim.new(0, 3))
    local box = Instance.new("TextBox", row)
    box.BackgroundColor3 = Color3.fromRGB(120, 120, 120); box.BackgroundTransparency = 0.3; box.Size = UDim2.new(0, 62, 0, 26); box.Position = UDim2.new(0, 70, 0, 0)
    box.Font = Enum.Font.Fantasy; box.TextScaled = true; box.TextColor3 = Color3.new(1, 1, 1); box.ClearTextOnFocus = false; corner(box, UDim.new(0, 3))
    local ar = Instance.new("TextButton", row)
    ar.BackgroundTransparency = 1; ar.Size = UDim2.new(0, 24, 0, 26); ar.Position = UDim2.new(0, 136, 0, 0)
    ar.Text = "\u{25B6}"; ar.TextColor3 = Color3.fromRGB(150, 150, 150); ar.Font = Enum.Font.GothamBold; ar.TextSize = 20
    local function rot() return MODES[modeIdx].id == "dondur" end
    local function cur() if rot() then return ANG_STEPS[angStep] else return MOVE_STEPS[moveStep] end end
    local function show() if not box:IsFocused() then box.Text = tostring(cur()) end; l.Text = rot() and GENV.SPRB_T("ang_l") or GENV.SPRB_T("scale") end
    ar.MouseButton1Click:Connect(function()
        if rot() then angStep = angStep % #ANG_STEPS + 1 else moveStep = moveStep % #MOVE_STEPS + 1 end
        show()
    end)
    box.FocusLost:Connect(function()
        local v = tonumber((box.Text:gsub(",", ".")))
        if v and v > 0 then
            if rot() then
                local ci = GENV.SPRB_CANG
                if ci and ANG_STEPS[ci] then ANG_STEPS[ci] = v else ANG_STEPS[#ANG_STEPS + 1] = v; GENV.SPRB_CANG = #ANG_STEPS end
                angStep = GENV.SPRB_CANG
            else
                local ci = GENV.SPRB_CMOVE
                if ci and MOVE_STEPS[ci] then MOVE_STEPS[ci] = v else MOVE_STEPS[#MOVE_STEPS + 1] = v; GENV.SPRB_CMOVE = #MOVE_STEPS end
                moveStep = GENV.SPRB_CMOVE
            end
        end
        show()
    end)
    task.spawn(function() while gui.Parent do pcall(show); task.wait(0.25) end end)
    show()
end)()

-- ===== TEST YAPISI: arsa disinda, arsaya gore hep ayni yere kurulan 410 blokluk sabit yapi (hiz karsilastirmasi icin) =====
-- satir: ad, boyut, renk sirasi | konum | (donuklerde 9 sayi)
-- ===== HAZIR YAPILAR sekmesi: secili malzemeyle karakterin onune hazir yapi kurar (her parca normal yerlestirme + olcek) =====
;(function()
    local page = frame:FindFirstChild("Page2")
    if not page then return end
    local L = GENV.SPRB_L
    local V = Vector3.new
    -- her parca: {merkez ofseti (zemin y=0, ileri = -Z), boyut}
    local P = {}
    P[#P + 1] = {L("Zemin 20x20", "Floor 20x20", "Suelo 20x20"), {{V(0, 1, 0), V(20, 2, 20)}}}
    P[#P + 1] = {L("Duvar 20x10", "Wall 20x10", "Muro 20x10"), {{V(0, 5, 0), V(20, 10, 2)}}}
    P[#P + 1] = {L("Oda 16x8", "Room 16x8", "Cuarto 16x8"), {
        {V(0, 1, 0), V(16, 2, 16)}, {V(0, 6, -7), V(16, 8, 2)}, {V(0, 6, 7), V(16, 8, 2)}, {V(-7, 6, 0), V(2, 8, 12)}, {V(7, 6, 0), V(2, 8, 12)}}}
    do
        local st = {}
        for i = 0, 7 do st[#st + 1] = {V(0, i + 1, -(i * 4)), V(6, (i + 1) * 2, 4)} end
        P[#P + 1] = {L("Merdiven 8", "Stairs 8", "Escalera 8"), st}
    end
    P[#P + 1] = {L("Kule 8x30", "Tower 8x30", "Torre 8x30"), {
        {V(0, 15, -3), V(8, 30, 2)}, {V(0, 15, 3), V(8, 30, 2)}, {V(-3, 15, 0), V(2, 30, 4)}, {V(3, 15, 0), V(2, 30, 4)}}}
    P[#P + 1] = {L("K\u{00F6}pr\u{00FC} 40", "Bridge 40", "Puente 40"), {
        {V(0, 11, 0), V(6, 2, 40)}, {V(-2, 5, -18), V(2, 10, 2)}, {V(2, 5, -18), V(2, 10, 2)}, {V(-2, 5, 18), V(2, 10, 2)}, {V(2, 5, 18), V(2, 10, 2)}}}
    P[#P + 1] = {L("Tekne g\u{00F6}vdesi", "Boat hull", "Casco de barco"), {
        {V(0, 1, 0), V(10, 2, 24)}, {V(-6, 4, 0), V(2, 4, 24)}, {V(6, 4, 0), V(2, 4, 24)}, {V(0, 4, 13), V(14, 4, 2)}, {V(0, 4, -13), V(14, 4, 2)}}}
    P[#P + 1] = {L("Dev zemin 600x600", "Giant floor 600x600", "Suelo gigante 600x600"), {{V(0, 1, 0), V(600, 2, 600)}}}
    GENV.SPRB_PRESETS = P

    local info = Instance.new("TextLabel", page)
    info.BackgroundTransparency = 1; info.Size = UDim2.new(1, -8, 0, 20); info.Position = UDim2.new(0, 4, 0, 4)
    info.Font = Enum.Font.Code; info.TextSize = 12; info.TextColor3 = Color3.fromRGB(150, 220, 150); info.TextXAlignment = Enum.TextXAlignment.Left
    local list = Instance.new("ScrollingFrame", page)
    list.Size = UDim2.new(1, -8, 1, -30); list.Position = UDim2.new(0, 4, 0, 28); list.BackgroundTransparency = 1
    list.CanvasSize = UDim2.new(0, 0, 0, 0); list.AutomaticCanvasSize = Enum.AutomaticSize.Y; list.ScrollBarThickness = 4
    local lay = Instance.new("UIListLayout", list); lay.Padding = UDim.new(0, 4); lay.SortOrder = Enum.SortOrder.LayoutOrder

    local function baseCF()
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil end
        local lv = hrp.CFrame.LookVector
        local yaw = math.floor(math.deg(math.atan2(-lv.X, -lv.Z)) / 90 + 0.5) * 90   -- 90 dereceye yuvarla
        local front = hrp.Position + Vector3.new(lv.X, 0, lv.Z).Unit * 16
        local rp2 = RaycastParams.new(); rp2.FilterType = Enum.RaycastFilterType.Exclude
        rp2.FilterDescendantsInstances = {LP.Character, ghostFolder}
        local hit = WS:Raycast(front + Vector3.new(0, 40, 0), Vector3.new(0, -200, 0), rp2)
        local y = hit and hit.Position.Y or (hrp.Position.Y - 3)
        return CFrame.new(math.floor(front.X + 0.5), y, math.floor(front.Z + 0.5)) * CFrame.Angles(0, math.rad(yaw), 0)
    end
    local function build(pr)
        local zone = myZone(); if not zone then notify(GENV.SPRB_T("n_noplot")) return end
        local b = baseCF(); if not b then return end
        local tpl = blockSize(blockName)
        local n = 0
        for _, part in ipairs(pr[2]) do
            local cf = b * CFrame.new(part[1])
            local sz = part[2]
            local job = {name = blockName, worldCF = cf, zone = zone, keepServo = false,
                newSize = ((sz - tpl).Magnitude > 0.01) and sz or nil}
            job.ghost = newGhost(cf, sz, nil, true)
            queue[#queue + 1] = job
            n = n + 1
        end
        log(string.format("HAZIR YAPI | %s | %s | %d parca kuyruga alindi (kuyruk %d)", pr[1], blockName, n, #queue))
        notify(pr[1] .. " +" .. n)
        worker()
    end

    -- ---------- KAYITLI YAPILAR (Yapi Izleyici dosyalari): BIREBIR ayni konum, ayni boyut, ayni renk ----------
    local HS = game:GetService("HttpService")
    local recBox = Instance.new("Frame", list); recBox.BackgroundTransparency = 1; recBox.Size = UDim2.new(1, -6, 0, 0); recBox.AutomaticSize = Enum.AutomaticSize.Y; recBox.LayoutOrder = -10
    local recLay = Instance.new("UIListLayout", recBox); recLay.Padding = UDim.new(0, 4); recLay.SortOrder = Enum.SortOrder.LayoutOrder
    local function mk(parent, txt, col, order)
        local b = Instance.new("TextButton", parent)
        b.Size = UDim2.new(1, 0, 0, 28); b.BackgroundColor3 = col; b.TextColor3 = Color3.new(1, 1, 1); b.LayoutOrder = order or 0
        b.Font = Enum.Font.Code; b.TextSize = 12; b.TextXAlignment = Enum.TextXAlignment.Left; b.Text = txt; b.TextTruncate = Enum.TextTruncate.AtEnd
        corner(b, UDim.new(0, 4))
        return b
    end
    local function recJobs(data, zone, only)
        local jobs = {}
        for i, b in ipairs(data.blocks) do
            if not only or only[i] then
                local cf = zone.CFrame * CFrame.new(unpack(b.lcf))
                local sz = Vector3.new(b.s[1], b.s[2], b.s[3])
                local tpl = blockSize(b.n)
                jobs[#jobs + 1] = {name = b.n, worldCF = cf, zone = zone, keepServo = false,
                    newSize = ((sz - tpl).Magnitude > 0.01) and sz or nil, color = Color3.fromRGB(b.c[1], b.c[2], b.c[3]), _rec = i}
            end
        end
        return jobs
    end
    -- eksik kontrolu: kayittaki her blok icin ayni adli bir blogun merkezi o kutunun icinde mi (bolunmus parcalar da sayilir) + renk/boyut
    local function missingOf(data, zone)
        -- HIZLI: mevcut bloklar ad + 16 studluk hucreye gore gruplanir; her kayitli blok sadece kendi kutusunun hucrelerine bakar
        local r = WS:FindFirstChild("Blocks") and WS.Blocks:FindFirstChild(LP.Name)
        local CELL = 16
        local grid = {}
        local function key(nm, x, y, z) return nm .. "|" .. x .. "|" .. y .. "|" .. z end
        if r then for _, m in ipairs(r:GetChildren()) do
            local pp = m:FindFirstChild("PPart")
            if pp and m.Name ~= "Servo" then
                local p = pp.Position
                local kk = key(m.Name, math.floor(p.X / CELL), math.floor(p.Y / CELL), math.floor(p.Z / CELL))
                local t = grid[kk]; if not t then t = {}; grid[kk] = t end
                t[#t + 1] = pp
            end
        end end
        local miss, wrongCol, nMiss, nCol = {}, {}, 0, 0
        for i, b in ipairs(data.blocks) do
            local cf = zone.CFrame * CFrame.new(unpack(b.lcf))
            local hs = Vector3.new(b.s[1], b.s[2], b.s[3]) / 2 + Vector3.new(0.3, 0.3, 0.3)
            local want = Color3.fromRGB(b.c[1], b.c[2], b.c[3])
            -- kutunun dunya AABB'si (hucre araligi); cok buyukse en fazla 4000 hucre
            local ext = Vector3.new(math.abs(cf.RightVector.X) * hs.X + math.abs(cf.UpVector.X) * hs.Y + math.abs(cf.LookVector.X) * hs.Z,
                math.abs(cf.RightVector.Y) * hs.X + math.abs(cf.UpVector.Y) * hs.Y + math.abs(cf.LookVector.Y) * hs.Z,
                math.abs(cf.RightVector.Z) * hs.X + math.abs(cf.UpVector.Z) * hs.Y + math.abs(cf.LookVector.Z) * hs.Z)
            local lo, hi = cf.Position - ext, cf.Position + ext
            local x0, x1 = math.floor(lo.X / CELL), math.floor(hi.X / CELL)
            local y0, y1 = math.floor(lo.Y / CELL), math.floor(hi.Y / CELL)
            local z0, z1 = math.floor(lo.Z / CELL), math.floor(hi.Z / CELL)
            local found, colOk = false, false
            if (x1 - x0 + 1) * (y1 - y0 + 1) * (z1 - z0 + 1) <= 4000 then
                for x = x0, x1 do for y = y0, y1 do for z = z0, z1 do
                    local t = grid[key(b.n, x, y, z)]
                    if t then for _, pp in ipairs(t) do
                        local l = cf:PointToObjectSpace(pp.Position)
                        if math.abs(l.X) <= hs.X and math.abs(l.Y) <= hs.Y and math.abs(l.Z) <= hs.Z then
                            found = true
                            local c = pp.Color
                            if math.abs(c.R - want.R) + math.abs(c.G - want.G) + math.abs(c.B - want.B) < 0.03 then colOk = true end
                        end
                        if colOk then break end
                    end end
                    if colOk then break end
                end if colOk then break end end if colOk then break end end
            else
                found, colOk = true, true   -- devasa kutu: kontrol edilmedi (bolunmus parcalar)
            end
            if not found then miss[i] = true; nMiss = nMiss + 1
            elseif not colOk then wrongCol[i] = true; nCol = nCol + 1 end
        end
        return miss, nMiss, wrongCol, nCol
    end
    -- TEST YAPISI: sabit yapi; sureler SPRB_Placer_testyapi.txt'e yazilir, sadece testin koydugu bloklar silinir
    local TN, TF = "TEST YAPISI", "SPRB_Placer_testyapi.txt"
    GENV.SPRB_TESTJ = GENV.SPRB_TESTJ or {}
    local TJ, tInfo = GENV.SPRB_TESTJ, nil
    local function testTxt()
        local last, best
        pcall(function() if isfile(TF) then for ln in readfile(TF):gmatch("[^\n]+") do
            local d, n, t = ln:match("^(%d+)/(%d+) | ([%d%.]+) sn")
            if t then last = {d, n, tonumber(t)}; if d == n and (not best or tonumber(t) < best) then best = tonumber(t) end end
        end end end)
        if not last then return L(" s\u{00FC}re yok: bas, kurulunca yazar", " no time yet: build it once", " sin tiempo") end
        return string.format(L(" son %.1f sn (%s/%s)%s", " last %.1f s (%s/%s)%s", " \u{00FA}ltimo %.1f s (%s/%s)%s"), last[3], last[1], last[2], best and string.format(L(" \u{2022} en iyi %.1f", " \u{2022} best %.1f", " \u{2022} mejor %.1f"), best) or "")
    end
    local function testDel()
        local del = {}
        for _, j in ipairs(TJ) do if j.carrier and j.carrier.Parent then del[#del + 1] = j.carrier end end
        if #del == 0 then for k in pairs(TJ) do TJ[k] = nil end; return 0 end
        do
            local drf = rfOf("DeleteTool")
            if not drf then return #del end
            equip("DeleteTool"); ensure("DeleteTool")
            for k, m in ipairs(del) do task.spawn(function() pcall(function() drf:InvokeServer(m) end) end); if k % 20 == 0 then task.wait() end end
            waitFor(function() for _, m in ipairs(del) do if m.Parent then return false end end return true end, 8)
            pcall(function() local t = LP.Character:FindFirstChild("DeleteTool"); if t then t.Parent = LP.Backpack end end)
        end
        local left = {}
        for _, j in ipairs(TJ) do if j.carrier and j.carrier.Parent then left[#left + 1] = j end end
        for k in pairs(TJ) do TJ[k] = nil end
        for k, j in ipairs(left) do TJ[k] = j end
        log(string.format("TEST YAPISI | silindi %d, kalan %d", #del - #left, #left))
        notify(string.format(L("Silindi: %d", "Deleted: %d", "Borrados: %d"), #del - #left))
        return #left
    end
    GENV.SPRB_TESTEND = function(rs)
        if rs.name ~= TN then return end
        local C = GENV.SPRB_SPD
        local ln = string.format("%d/%d | %.1f sn | %s | tur %s, servo basina %s, istek %s | %s", rs.done, rs.total, os.clock() - rs.t0, tostring(GENV.SPRB_SPDN and GENV.SPRB_SPDN[GENV.SPRB_SPDI]), tostring(GENV.SPRB_BATCH), tostring(C.gp or 1), tostring(C.lim), os.date("%d.%m %H:%M"))
        log("TEST YAPISI SONUC | " .. ln)
        pcall(function() writefile(TF, (isfile(TF) and readfile(TF) .. "\n" or "") .. ln) end)
        if tInfo and tInfo.Parent then tInfo.Text = testTxt() end
    end
    local function testRow(par, order)
        local r = Instance.new("Frame", par); r.BackgroundTransparency = 1; r.Size = UDim2.new(1, 0, 0, 22); r.LayoutOrder = order
        tInfo = Instance.new("TextLabel", r); tInfo.Size = UDim2.new(1, -58, 1, 0); tInfo.BackgroundTransparency = 1; tInfo.Font = Enum.Font.Code; tInfo.TextSize = 11
        tInfo.TextColor3 = Color3.fromRGB(240, 210, 120); tInfo.TextXAlignment = Enum.TextXAlignment.Left; tInfo.TextTruncate = Enum.TextTruncate.AtEnd; tInfo.Text = testTxt()
        local d = mk(r, L(" sil", " delete", " borrar"), Color3.fromRGB(120, 55, 50)); d.Size = UDim2.new(0, 52, 1, 0); d.Position = UDim2.new(1, -54, 0, 0)
        d.MouseButton1Click:Connect(function()
            if busy then notify(L("\u{00D6}nce s\u{00FC}ren i\u{015F} bitsin", "Wait for the current job", "Espera a que termine")) return end
            if testDel() == 0 and #TJ == 0 then log("TEST YAPISI | sil: arsada test blogu yok / hepsi silindi") end
        end)
    end
    local function loadRecs()
        for _, c in ipairs(recBox:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
        local hdr = Instance.new("TextLabel", recBox)
        hdr.Size = UDim2.new(1, 0, 0, 18); hdr.BackgroundTransparency = 1; hdr.Font = Enum.Font.GothamBold; hdr.TextSize = 12; hdr.LayoutOrder = -2
        hdr.TextColor3 = Color3.fromRGB(240, 210, 120); hdr.TextXAlignment = Enum.TextXAlignment.Left
        hdr.Text = L(" KAYITLI YAPILAR (Yap\u{0131} \u{0130}zleyici)", " SAVED BUILDS (Build Recorder)", " CONSTRUCCIONES GUARDADAS")
        mk(recBox, L("  \u{21BB} listeyi yenile", "  \u{21BB} refresh list", "  \u{21BB} actualizar"), Color3.fromRGB(50, 70, 110), -1).MouseButton1Click:Connect(function() loadRecs() end)
        mk(recBox, L("  \u{2693} serbestleri sabitle (Anchored kapal\u{0131} bloklar)", "  \u{2693} anchor loose blocks", "  \u{2693} anclar sueltos"), Color3.fromRGB(70, 90, 70), -1).MouseButton1Click:Connect(function()
            local r0 = WS:FindFirstChild("Blocks") and WS.Blocks:FindFirstChild(LP.Name)
            local pRF = rfOf("PropertiesTool", "SetPropertieRF")
            if not (r0 and pRF) then return end
            local loose = {}
            for _, m in ipairs(r0:GetChildren()) do local pp = m:FindFirstChild("PPart"); if pp and m.Name ~= "Servo" and not pp.Anchored then loose[#loose + 1] = m end end
            ensure("PropertiesTool")
            for s0 = 1, #loose, 50 do
                local part = {}
                for k = s0, math.min(s0 + 49, #loose) do part[#part + 1] = loose[k] end
                pcall(function() pRF:InvokeServer("Anchored", part) end)
            end
            log(string.format("SERBEST SABITLE | %d blok Anchored yapildi", #loose))
            notify(string.format(GENV.SPRB_L("%d blok sabitlendi", "%d blocks anchored", "%d bloques fijados"), #loose))
        end)
        local files = {}
        pcall(function() for _, f in ipairs(listfiles("")) do local nm = tostring(f):match("([^/\\]+)$") or tostring(f); if (nm:match("^SPRB_yapi_.+%.json$") or nm:match("%.Build$")) then files[#files + 1] = nm end end end)
        table.sort(files, function(a, b) return a > b end)
        if #files == 0 then
            local e = Instance.new("TextLabel", recBox); e.Size = UDim2.new(1, 0, 0, 30); e.BackgroundTransparency = 1; e.TextWrapped = true
            e.Font = Enum.Font.Code; e.TextSize = 11; e.TextColor3 = Color3.fromRGB(170, 170, 180); e.TextXAlignment = Enum.TextXAlignment.Left
            e.Text = L(" kay\u{0131}t yok: SPRB_YapiIzleyici ile yap\u{0131}y\u{0131} kaydet", " no saves: record a build with SPRB_YapiIzleyici", " sin registros")
        end
        for i, fn in ipairs(files) do
            local isT = false
            local ok, data = pcall(function() if isT then return GENV.SPRB_TESTB() end return HS:JSONDecode(readfile(fn)) end)
            if ok and type(data) == "table" and not data.blocks and type(data.Data) == "table" then
                -- otobuild .Build -> placer bicimi (CFrame zaten arsaya gore, renk hex)
                local blocksB = {}
                for nmB, arr in pairs(data.Data) do
                    if type(arr) == "table" then for _, e in ipairs(arr) do
                        if type(e) == "table" and type(e.CFrame) == "table" and #e.CFrame >= 12 then
                            local sz = (type(e.Size) == "table" and #e.Size >= 3) and e.Size or nil
                            if not sz then local bs = blockSize(nmB); sz = {bs.X, bs.Y, bs.Z} end
                            local hx = tostring(e.Color or "ffffff")
                            local r, g, bb = tonumber(hx:sub(1, 2), 16) or 255, tonumber(hx:sub(3, 4), 16) or 255, tonumber(hx:sub(5, 6), 16) or 255
                            blocksB[#blocksB + 1] = {n = nmB, id = tonumber(e.ID) or #blocksB + 1, lcf = e.CFrame, s = sz, c = {r, g, bb}}
                        end
                    end end
                end
                table.sort(blocksB, function(x, y) return x.id < y.id end)
                data = {blocks = blocksB, zone = "?"}
            end
            if ok and type(data) == "table" and data.blocks then
                local row = Instance.new("Frame", recBox); row.BackgroundTransparency = 1; row.Size = UDim2.new(1, 0, 0, 28); row.LayoutOrder = i * 2
                if isT then testRow(recBox, i * 2 + 1) end
                local bb = mk(row, string.format("  %s (%d)", isT and L("\u{2605} TEST YAPISI", "\u{2605} TEST BUILD", "\u{2605} PRUEBA") or fn:gsub("^SPRB_yapi_", ""):gsub("%.json$", ""), #data.blocks), isT and Color3.fromRGB(150, 110, 40) or Color3.fromRGB(60, 110, 80))
                bb.Size = UDim2.new(1, -170, 1, 0)
                local pv = mk(row, L(" \u{00F6}nizle", " preview", " ver"), Color3.fromRGB(60, 80, 130)); pv.Size = UDim2.new(0, 52, 1, 0); pv.Position = UDim2.new(1, -168, 0, 0)
                local tp = mk(row, L(" \u{0131}\u{015F}\u{0131}nlan", " teleport", " ir"), Color3.fromRGB(110, 70, 130)); tp.Size = UDim2.new(0, 58, 1, 0); tp.Position = UDim2.new(1, -114, 0, 0)
                local ck = mk(row, L(" eksik", " missing", " faltan"), Color3.fromRGB(110, 80, 40)); ck.Size = UDim2.new(0, 52, 1, 0); ck.Position = UDim2.new(1, -54, 0, 0)
                local function bounds(zone)
                    local mn, mx
                    for _, b in ipairs(data.blocks) do
                        local p = (zone.CFrame * CFrame.new(unpack(b.lcf))).Position
                        if not mn then mn, mx = p, p else
                            mn = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z))
                            mx = Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
                        end
                    end
                    return mn, mx
                end
                pv.MouseButton1Click:Connect(function()
                    local zone = myZone(); if not zone then return end
                    local old = ghostFolder:FindFirstChild("SPRB_RecPrev")
                    if old then old:Destroy(); pv.BackgroundColor3 = Color3.fromRGB(60, 80, 130); return end
                    local f = Instance.new("Folder"); f.Name = "SPRB_RecPrev"; f.Parent = ghostFolder
                    for k, b in ipairs(data.blocks) do
                        local g = Instance.new("Part"); g.Anchored = true; g.CanCollide = false; g.CanQuery = false; g.CanTouch = false; g.CastShadow = false
                        g.Size = Vector3.new(b.s[1], b.s[2], b.s[3]); g.CFrame = zone.CFrame * CFrame.new(unpack(b.lcf))
                        g.Color = Color3.fromRGB(b.c[1], b.c[2], b.c[3]); g.Material = Enum.Material.SmoothPlastic; g.Transparency = 0.55; g.Parent = f
                        if k % 300 == 0 then task.wait() end
                    end
                    pv.BackgroundColor3 = Color3.fromRGB(150, 110, 40)
                    log(string.format("ONIZLEME | %s | %d blok gosteriliyor (tekrar bas: kapat)", fn, #data.blocks))
                end)
                tp.MouseButton1Click:Connect(function()
                    local zone = myZone(); local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                    if not (zone and hrp) then return end
                    local mn, mx = bounds(zone); if not mn then return end
                    local c = (mn + mx) / 2
                    -- gorunmez zemin (sadece bizim ekranda; karakter fizigi bizde oldugu icin ustunde durulur)
                    pcall(function() if GENV.SPRB_TPPLAT then GENV.SPRB_TPPLAT:Destroy() end end)
                    local pl = Instance.new("Part"); pl.Name = "SPRB_TpZemin"; pl.Anchored = true; pl.CanCollide = true; pl.Transparency = 1
                    pl.Size = Vector3.new(60, 1, 60); pl.CFrame = CFrame.new(c.X, mx.Y + 4, c.Z); pl.Parent = WS
                    GENV.SPRB_TPPLAT = pl
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.CFrame = CFrame.new(Vector3.new(c.X, mx.Y + 8, c.Z))
                    log(string.format("ISINLAN | %s | arsa %s | yapinin ustune %.0f/%.0f/%.0f + gorunmez zemin 60x60", fn, zone.Name, c.X, mx.Y + 8, c.Z))
                end)
                bb.MouseButton1Click:Connect(function()
                    local zone = myZone(); if not zone then notify(GENV.SPRB_T("n_noplot")) return end
                    if isT then
                        if busy then notify(L("\u{00D6}nce s\u{00FC}ren i\u{015F} bitsin", "Wait for the current job", "Espera a que termine")) return end
                        if testDel() > 0 then notify(L("Eski test bloklar\u{0131} silinemedi", "Old test blocks not deleted", "No se borraron los bloques")) return end   -- onceki testin bloklari kalmissa once onlar silinir
                    end
                    local jobs = recJobs(data, zone)
                    if isT then for _, j in ipairs(jobs) do TJ[#TJ + 1] = j end end
                    local st = {name = fn, total = #jobs, done = 0, fail = 0, t0 = os.clock()}
                    GENV.SPRB_RECST = st
                    -- serbest (Anchored kapali) blok taramasi: yeni bloklar bunlara kaynaklanip kayabilir
                    local r0 = WS:FindFirstChild("Blocks") and WS.Blocks:FindFirstChild(LP.Name)
                    local loose = {}
                    if r0 then for _, m in ipairs(r0:GetChildren()) do local pp = m:FindFirstChild("PPart"); if pp and m.Name ~= "Servo" and not pp.Anchored then loose[#loose + 1] = m end end end
                    if #loose > 0 then
                        local ls = {}
                        for k, m in ipairs(loose) do if k > 15 then break end; local pp = m:FindFirstChild("PPart"); local l = zone.CFrame:PointToObjectSpace(pp.Position); ls[#ls + 1] = string.format("%s %.0f/%.0f/%.0f", m.Name, l.X, l.Y, l.Z) end
                        log(string.format("SERBEST BLOK UYARISI | arsada %d blok Anchored kapali (arsaya gore konum): %s | 'serbestleri sabitle' ile sabitlenebilir", #loose, table.concat(ls, "; ")))
                        notify(string.format(GENV.SPRB_L("Arsada %d serbest blok var", "%d loose blocks on the plot", "%d bloques sueltos en la parcela"), #loose))
                    end
                    local big = #jobs > 400
                    for _, j in ipairs(jobs) do
                        j._recSt = st
                        if not big then j.ghost = newGhost(j.worldCF, j.newSize or blockSize(j.name), nil, true) end
                        queue[#queue + 1] = j
                    end
                    log(string.format("KAYITLI YAPI | %s | %d blok, ayni konum (arsa %s, kayit arsasi %s), boyali | kuyruk %d", fn, #jobs, zone.Name, tostring(data.zone), #queue))
                    notify(fn .. " +" .. #jobs)
                    worker()
                end)
                ck.MouseButton1Click:Connect(function()
                    local zone = myZone(); if not zone then return end
                    local miss, nMiss, wrongCol, nCol = missingOf(data, zone)
                    local names = {}
                    for idx in pairs(miss) do local b = data.blocks[idx]; names[#names + 1] = string.format("#%d %s %s", b.id or idx, b.n, string.format("%.1fx%.1fx%.1f", b.s[1], b.s[2], b.s[3])) end
                    table.sort(names)
                    log(string.format("EKSIK KONTROL | %s | toplam %d | EKSIK %d | RENGI FARKLI %d%s", fn, #data.blocks, nMiss, nCol,
                        #names > 0 and (" | eksikler: " .. table.concat(names, "; ", 1, math.min(#names, 60))) or ""))
                    if nMiss + nCol == 0 then notify(L("eksik yok, renkler tamam", "nothing missing", "no falta nada")) return end
                    -- eksikleri kur, rengi farkli olanlari boya
                    local jobs = recJobs(data, zone, miss)
                    for _, j in ipairs(jobs) do j.ghost = newGhost(j.worldCF, j.newSize or blockSize(j.name), nil, true); queue[#queue + 1] = j end
                    if nCol > 0 then
                        local cRF = rfOf("PaintingTool")
                        local r = WS:FindFirstChild("Blocks") and WS.Blocks:FindFirstChild(LP.Name)
                        local pairsL = {}
                        if r and cRF then
                            for idx in pairs(wrongCol) do
                                local b = data.blocks[idx]
                                local cf = zone.CFrame * CFrame.new(unpack(b.lcf))
                                local hs = Vector3.new(b.s[1], b.s[2], b.s[3]) / 2 + Vector3.new(0.3, 0.3, 0.3)
                                for _, m in ipairs(r:GetChildren()) do
                                    local pp = m:FindFirstChild("PPart")
                                    if pp and m.Name == b.n then
                                        local l = cf:PointToObjectSpace(pp.Position)
                                        if math.abs(l.X) <= hs.X and math.abs(l.Y) <= hs.Y and math.abs(l.Z) <= hs.Z then pairsL[#pairsL + 1] = {m, Color3.fromRGB(b.c[1], b.c[2], b.c[3])} end
                                    end
                                end
                            end
                            ensure("PaintingTool")
                            pcall(function() cRF:InvokeServer(pairsL) end)
                        end
                        log(string.format("  rengi farkli %d blok boyandi (%d istek parcasi)", nCol, #pairsL))
                    end
                    notify(string.format(L("eksik %d kuruluyor, %d boyand\u{0131}", "missing %d queued, %d repainted", "faltan %d, %d pintados"), nMiss, nCol))
                    worker()
                end)
            end
        end
    end
    loadRecs()
    GENV.SPRB_LoadRecs = loadRecs
    -- eski hazir sekiller (Zemin, Duvar, Oda...) kaldirildi
    task.spawn(function()
        while gui.Parent do
            local rs = GENV.SPRB_RECST
            if rs and not rs.said then info.Text = string.format(" %s: %d/%d  %%%d", rs.name, rs.done, rs.total, math.floor(rs.done / math.max(1, rs.total) * 100))
            else info.Text = " " .. L("Kay\u{0131}tl\u{0131} yap\u{0131}lar: ayn\u{0131} yere kurulur", "Saved builds: rebuilt in place", "Construcciones guardadas") end
            task.wait(0.5)
        end
    end)
end)()

-- ===== YAPI IZLEYICI v3 (placer icinde): ANLIK kayit; surekli izleme SADECE "KAYIT" acikken (oyunu yavaslatmasin) =====
-- KAYDET: SPRB_yapi_<tarih>.json (placer) + SPRB_yapi_<tarih>.Build (otobuild bicimi, arsaya gore CFrame) ayni anda yazilir.
;(function()
    local page = frame:FindFirstChild("Page2")
    local list = page and page:FindFirstChildOfClass("ScrollingFrame")
    if not list then return end
    local HS = game:GetService("HttpService")
    local L = GENV.SPRB_L
    local T0r = os.clock()
    local RLOG, dirty = {}, false
    local function rlog(s) RLOG[#RLOG + 1] = string.format("[%8.3f] %s", os.clock() - T0r, tostring(s)); dirty = true end
    local function v3s(v) return string.format("%.2f/%.2f/%.2f", v.X, v.Y, v.Z) end
    local function c3s(c) return string.format("%d,%d,%d", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)) end
    local function hex(c) return string.format("%02x%02x%02x", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)) end
    local function root() local b = WS:FindFirstChild("Blocks"); return b and b:FindFirstChild(LP.Name) end
    local function isTemp(m, pp, z)
        if m.Name == "Servo" or m.Name:find("^_Seed") then return true end
        if not pp then return true end
        local p = pp.Position
        if math.abs(p.X) > 1e6 or math.abs(p.Y) > 1e6 or math.abs(p.Z) > 1e6 then return true end
        if z then
            local l = z.CFrame:PointToObjectSpace(p)
            if math.abs(l.Y - STAGE_Y) < 6 and math.abs(l.X) < z.Size.X / 2 and math.abs(l.Z) < z.Size.Z / 2 then return true end   -- sahne noktalari (tek + toplu izgara)
        end
        return false
    end
    -- KAYIT: dinleme YOK. Baslatinca sadece mevcut blok listesi hafizaya alinir; KAYDET'te tek tarama ile "listede olmayan" = yeni
    local info, nextId, recOn, nNew, tur = {}, 0, false, 0, 0
    local function recStart()
        local r = root(); if not r then return end
        info, nextId, nNew = {}, 0, 0
        local c = 0
        for _, m in ipairs(r:GetChildren()) do info[m] = {id = 0}; c = c + 1 end
        rlog(string.format("KAYIT BASLADI | mevcut %d blok isaretlendi (dinleme yok)", c))
    end
    local function recStop()
        rlog("KAYIT DURDU")
    end
    -- ANLIK KAYIT: o anki arsa (hepsi) ya da kayit sirasinda konanlar; .json + .Build
    local function snapshot(onlyNew)
        local r, z = root(), myZone()
        if not (r and z) then notify(GENV.SPRB_T("n_noplot")) return end
        local t0 = os.clock()
        local items, k = {}, 0
        for _, m in ipairs(r:GetChildren()) do
            local pp = m:FindFirstChild("PPart")
            if pp and not isTemp(m, pp, z) then
                local isNew = recOn and info[m] == nil
                if (not onlyNew) or isNew then
                    k = k + 1
                    items[#items + 1] = {m = m, pp = pp, id = k, tur = 0}
                end
            end
        end
        local blocks, build, byName, colors, big = {}, {}, {}, {}, 0
        local mn, mx
        for i, it in ipairs(items) do
            local pp = it.pp
            local lcf = z.CFrame:ToObjectSpace(pp.CFrame)
            local comps = {lcf:GetComponents()}
            if pp.Size.X > SPLIT_MAX.X or pp.Size.Y > SPLIT_MAX.Y or pp.Size.Z > SPLIT_MAX.Z then big = big + 1 end
            blocks[i] = {n = it.m.Name, id = it.id, tur = it.tur, lcf = comps, s = {pp.Size.X, pp.Size.Y, pp.Size.Z},
                c = {math.floor(pp.Color.R * 255 + 0.5), math.floor(pp.Color.G * 255 + 0.5), math.floor(pp.Color.B * 255 + 0.5)},
                m = pp.Material.Name, tr = pp.Transparency, a = pp.Anchored, cc = pp.CanCollide, g = it.m:GetAttribute("SPRBPiece")}
            build[it.m.Name] = build[it.m.Name] or {}
            table.insert(build[it.m.Name], {ID = i, CFrame = comps, Size = {pp.Size.X, pp.Size.Y, pp.Size.Z}, Color = hex(pp.Color),
                Transparency = pp.Transparency, Anchored = pp.Anchored, CanCollide = pp.CanCollide, CastShadow = pp.CastShadow, MValues = {Health = 1}})
            byName[it.m.Name] = (byName[it.m.Name] or 0) + 1
            colors[hex(pp.Color)] = true
            local p = lcf.Position
            if not mn then mn, mx = p, p else
                mn = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z))
                mx = Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
            end
        end
        if #blocks == 0 then notify(L("kaydedilecek blok yok", "nothing to save", "nada que guardar")) return end
        local base = "SPRB_yapi_" .. os.date("%Y%m%d_%H%M%S")
        local ok1 = pcall(function() writefile(base .. ".json", HS:JSONEncode({format = "SPRB_YAPI_v2", zone = z.Name, count = #blocks, mode = onlyNew and "kayit" or "hepsi", blocks = blocks})) end)
        local ok2 = pcall(function() writefile(base .. ".Build", HS:JSONEncode({Data = build, AutoBuild_Version = "v1"})) end)
        local parts = {}
        for nm, c in pairs(byName) do parts[#parts + 1] = nm .. " " .. c end
        table.sort(parts)
        local nCol = 0 for _ in pairs(colors) do nCol = nCol + 1 end
        rlog(string.format("KAYDEDILDI %s .json=%s .Build=%s | %d blok (%s) | %d renk | %d asiri buyuk | arsaya gore %s .. %s | arsa %s | %.2f sn",
            base, tostring(ok1), tostring(ok2), #blocks, table.concat(parts, ", "), nCol, big, mn and v3s(mn) or "-", mx and v3s(mx) or "-", z.Name, os.clock() - t0))
        notify(base .. ": " .. #blocks)
        if GENV.SPRB_LoadRecs then pcall(GENV.SPRB_LoadRecs) end
    end
    local box = Instance.new("Frame", list); box.BackgroundTransparency = 1; box.Size = UDim2.new(1, -6, 0, 0); box.AutomaticSize = Enum.AutomaticSize.Y; box.LayoutOrder = -100
    local lay = Instance.new("UIListLayout", box); lay.Padding = UDim.new(0, 3); lay.SortOrder = Enum.SortOrder.LayoutOrder
    local hdr = Instance.new("TextLabel", box)
    hdr.Size = UDim2.new(1, 0, 0, 30); hdr.BackgroundTransparency = 1; hdr.Font = Enum.Font.Code; hdr.TextSize = 11; hdr.TextWrapped = true
    hdr.TextColor3 = Color3.fromRGB(240, 210, 120); hdr.TextXAlignment = Enum.TextXAlignment.Left; hdr.LayoutOrder = 1
    local function b(txt, col, order, cb)
        local x = Instance.new("TextButton", box)
        x.Size = UDim2.new(1, 0, 0, 26); x.BackgroundColor3 = col; x.TextColor3 = Color3.new(1, 1, 1); x.LayoutOrder = order
        x.Font = Enum.Font.Code; x.TextSize = 12; x.TextXAlignment = Enum.TextXAlignment.Left; x.Text = txt
        corner(x, UDim.new(0, 4)); x.MouseButton1Click:Connect(function() cb(x) end)
        return x
    end
    b(L("  \u{25CF} KAYIT BA\u{015E}LAT (yeni konanlar)", "  \u{25CF} START RECORDING", "  \u{25CF} GRABAR"), Color3.fromRGB(50, 70, 110), 2, function(x)
        recOn = not recOn
        if recOn then recStart() else recStop() end
        x.Text = recOn and L("  \u{25A0} KAYIT DURDUR", "  \u{25A0} STOP RECORDING", "  \u{25A0} PARAR") or L("  \u{25CF} KAYIT BA\u{015E}LAT (yeni konanlar)", "  \u{25CF} START RECORDING", "  \u{25CF} GRABAR")
        x.BackgroundColor3 = recOn and Color3.fromRGB(150, 60, 60) or Color3.fromRGB(50, 70, 110)
    end)
    b(L("  ANLIK KAYDET: arsadaki HEPS\u{0130} (.json + .Build)", "  SNAPSHOT: everything (.json + .Build)", "  GUARDAR: todo"), Color3.fromRGB(60, 130, 90), 3, function() snapshot(false) end)
    b(L("  ANLIK KAYDET: sadece kay\u{0131}tta konanlar", "  SNAPSHOT: only recorded", "  GUARDAR: solo grabado"), Color3.fromRGB(60, 110, 90), 4, function() snapshot(true) end)
    task.spawn(function()
        while gui.Parent do
            if page.Visible then
                hdr.Text = string.format(L(" YAPI \u{0130}ZLEY\u{0130}C\u{0130} | kay\u{0131}t %s (dinleme yok, KAYDET'te tek tarama)", " RECORDER | rec %s (no listening)", " GRABADOR | %s"),
                    recOn and L("A\u{00C7}IK", "ON", "SI") or L("kapal\u{0131}", "off", "no"))
            end
            if dirty then dirty = false; pcall(function() writefile("SPRB_yapi_izleme.txt", table.concat(RLOG, "\n")) end) end
            task.wait(3)
        end
    end)
end)()

-- ===== ANA SAYFA ESYA GORUNUMU (oyundaki envanter gibi): Bloklar / Etkilesimli / Sus ve Diger / Favoriler =====
;(function()
    local page = frame:FindFirstChild("Page1")
    if not page then return end
    local L = GENV.SPRB_L
    local Bd, I, D = "Building", "Interactable", "Decoration"
    local META = {
        PlasticBlock=Bd, MetalBlock=Bd, TitaniumBlock=Bd, BrickBlock=Bd, ObsidianBlock=Bd, CoalBlock=Bd, ConcreteBlock=Bd, GoldBlock=Bd,
        GlassBlock=Bd, GrassBlock=Bd, SensorBlock=Bd, Balloons=Bd, NeonBlock=Bd, WoodBlock=Bd, IceBlock=Bd, MarbleBlock=Bd,
        SmoothWoodBlock=Bd, SandBlock=Bd, WoodRod=Bd, MetalRod=Bd,
        Harpoon=I, Cannon=I, SpikeTrap=I, MiniGun=I, GoldenHarpoon=I, EggCannon=I, Piston=I, Portal=I, Servo=I, Hinge=I, Camera=I, CameraDome=I,
        Button=I, Switch=I, Gate=I, Lever=I, Delay=I, JetTurbine=I, SonicJetTurbine=I, Thruster=I, UltraThruster=I,
        CarSeat=I, Seat=I, PilotSeat=I, BackWheel=I, FrontWheel=I, HugeBackWheel=I, HugeFrontWheel=I, Motor=I, UltraBoatMotor=I,
        TNT=I, SticksOfTNT=I, Dynamite=I, SoccerBall=I, Shield=I, Door=I, JetPack=I, UltraJetpack=I, JetPackUltra=I, Magnet=I, Light=I, LightBulb=I, MysteryBox=D,
        Sign=D, Throne=D, Trophy1st=D, Trophy2nd=D, Trophy3rd=D, Plushie1=D, Plushie2=D, Plushie3=D, Plushie4=D, Cake=D,
        CandyPurple=D, CandyOrange=D, CandyBlue=D, CandyPink=D,
    }
    local IKW = {"Thruster", "Motor", "Servo", "Piston", "Wheel", "Hinge", "Harpoon", "Cannon", "Magnet", "Switch", "Button", "Delay", "Jet",
        "Rocket", "Spring", "Shield", "Portal", "Camera", "Gun", "Sword", "TNT", "Dynamite", "Bomb", "Seat", "Lever", "Firework", "Laser", "Spike", "Door", "Hatch", "Gate", "Light", "Lamp"}
    -- OYUNDAN GRUP: oyunun envanterinde her esya kutusunun kosesinde isaret var (yildiz = etkilesimli, bayrak = sus).
    -- Kose resmi okunur; ayni resmi tasiyan esyalar ayni gruba girer. Hangi resmin yildiz/bayrak oldugu bilinen esyalarin oyu ile bulunur.
    GENV.SPRB_GAMECAT = GENV.SPRB_GAMECAT or {}
    local STARK = {SticksOfTNT = 1, TNT = 1, Cannon = 1, Harpoon = 1, MiniGun = 1, Thruster = 1, Motor = 1, SpikeTrap = 1, GoldenHarpoon = 1, EggCannon = 1, UltraThruster = 1}
    local FLAGK = {Throne = 1, Cake = 1, Trophy1st = 1, Trophy2nd = 1, Trophy3rd = 1, Plushie1 = 1, Plushie2 = 1, Plushie3 = 1, Plushie4 = 1, Sign = 1}
    local lastRead = 0
    local function readGameCats()
        local pg = LP:FindFirstChildOfClass("PlayerGui")
        local inv = pg and pg:FindFirstChild("BuildGui"); inv = inv and inv:FindFirstChild("InventoryFrame")
        if not inv then return false end
        local d = LP:FindFirstChild("Data")
        if not d then return false end
        local corner = {}   -- esya adi -> kose resmi
        local byImg = {}    -- resim -> {esyalar}
        for _, it in ipairs(inv:GetDescendants()) do
            if it:IsA("GuiButton") and d:FindFirstChild(it.Name) then
                local best, bw = nil, 1e9
                for _, c in ipairs(it:GetDescendants()) do
                    if (c:IsA("ImageLabel") or c:IsA("ImageButton")) and c.Image ~= "" then
                        local w = (c.AbsoluteSize.X > 0) and c.AbsoluteSize.X or (c.Size.X.Offset + c.Size.X.Scale * 100)
                        if w < bw then best, bw = c, w end
                    end
                end
                if best then
                    corner[it.Name] = best.Image
                    local t = byImg[best.Image]; if not t then t = {}; byImg[best.Image] = t end
                    t[#t + 1] = it.Name
                end
            end
        end
        local imgs = {}
        for img, lst in pairs(byImg) do
            local st, fl, bl = 0, 0, 0
            for _, nm in ipairs(lst) do
                if STARK[nm] then st = st + 1 end
                if FLAGK[nm] then fl = fl + 1 end
                if nm:sub(-5) == "Block" then bl = bl + 1 end
            end
            local kind = (st > fl and st > 0) and "star" or ((fl > st and fl > 0) and "flag" or ((bl * 2 > #lst) and "hex" or nil))
            imgs[#imgs + 1] = string.format("%s=%d esya (yildiz oy %d, bayrak oy %d, blok %d) -> %s", tostring(img):match("%d+$") or tostring(img), #lst, st, fl, bl, tostring(kind))
            if kind then for _, nm in ipairs(lst) do GENV.SPRB_GAMECAT[nm] = kind end end
        end
        local nS, nF, nH = 0, 0, 0
        for _, k in pairs(GENV.SPRB_GAMECAT) do if k == "star" then nS = nS + 1 elseif k == "flag" then nF = nF + 1 elseif k == "hex" then nH = nH + 1 end end
        if #imgs > 0 then
            log(string.format("ESYA GRUP | oyundan okundu: yildiz %d, bayrak %d, blok %d | kose resimleri: %s", nS, nF, nH, table.concat(imgs, "; ")))
            return true
        end
        return false
    end
    task.spawn(function()   -- envanter penceresi sonradan acilirsa / esya eklenirse tekrar oku
        local got = false
        while gui.Parent do
            if (not got) or os.clock() - lastRead > 30 then
                local ok, r = pcall(readGameCats)
                lastRead = os.clock()
                if ok and r then
                    if not got then got = true; GENV.SPRB_GRPDIRTY = true end
                end
            end
            task.wait(got and 10 or 3)
        end
    end)
    local function group(nm)
        local m = META[nm]
        if m == Bd then return 1 end   -- BLOKLAR: eski kural aynen (dokunulmadi)
        if nm:find("Block") or nm:find("Rod") or nm:find("Wedge") or nm:find("Truss") then if m == nil then return 1 end end
        local gc = GENV.SPRB_GAMECAT[nm]
        if gc == "star" then return 2 elseif gc == "flag" then return 3 elseif gc == "hex" then return 1 end
        if m == I then return 2 elseif m == D then return 3 end
        for _, k in ipairs(IKW) do if nm:find(k) then return 2 end end
        return 3
    end
    -- favoriler (dosyada)
    local FAV = {}
    pcall(function() if isfile and isfile("SPRB_Placer_fav.txt") then for w in readfile("SPRB_Placer_fav.txt"):gmatch("[^,]+") do FAV[w] = true end end end)
    local function saveFav() local t = {} for k in pairs(FAV) do t[#t + 1] = k end pcall(function() writefile("SPRB_Placer_fav.txt", table.concat(t, ",")) end) end
    local CATS = {
        {L("Bloklar", "Blocks", "Bloques"), function(nm) return group(nm) == 1 end},
        {L("\u{1F6A9} S\u{00FC}s", "\u{1F6A9} Decoration", "\u{1F6A9} Decoraci\u{00F3}n"), function(nm) return group(nm) == 3 end},
        {L("\u{2B50} Etkile\u{015F}imli", "\u{2B50} Interactable", "\u{2B50} Interactivos"), function(nm) return group(nm) == 2 end},
        {L("\u{2764} Favoriler", "\u{2764} Favorites", "\u{2764} Favoritos"), function(nm) return FAV[nm] == true end},
    }
    local cat = 1
    GENV.SPRB_ITEMVIEW = GENV.SPRB_ITEMVIEW or 3
    local VIEWN = {L("G\u{00F6}r\u{00FC}n\u{00FC}m: FOTO", "View: PHOTO", "Vista: FOTO"), L("G\u{00F6}r\u{00FC}n\u{00FC}m: 3D (\u{00FC}st\u{00FC}ne gel)", "View: 3D (hover)", "Vista: 3D"), L("G\u{00F6}r\u{00FC}n\u{00FC}m: FOTO + 3D", "View: PHOTO + 3D", "Vista: FOTO + 3D")}

    local box = Instance.new("Frame", page); box.BackgroundTransparency = 1; box.Size = UDim2.new(1, -8, 0, 212); box.Position = UDim2.new(0, 4, 0, 30)
    local head = Instance.new("Frame", box); head.BackgroundTransparency = 1; head.Size = UDim2.new(1, 0, 0, 24)
    local function hb(t, x, w) local b = Instance.new("TextButton", head); b.Size = UDim2.new(0, w, 1, 0); b.Position = UDim2.new(0, x, 0, 0); b.BackgroundColor3 = Color3.fromRGB(50, 70, 110); b.TextColor3 = Color3.new(1, 1, 1); b.Font = Enum.Font.GothamBold; b.TextSize = 14; b.Text = t; corner(b, UDim.new(0, 4)); return b end
    local lft = hb("\u{25C0}", 0, 28)
    local title = hb("", 31, 192); title.BackgroundColor3 = Color3.fromRGB(45, 48, 60); title.Font = Enum.Font.Code; title.TextSize = 12
    local rgt = hb("\u{25B6}", 226, 28)
    local gear = hb("\u{2699}", 257, 31)
    -- AYARLAR paneli (izgaranin ustune acilir): her ayarin altinda kisa aciklama
    local setRow = Instance.new("ScrollingFrame", box); setRow.BackgroundColor3 = Color3.fromRGB(22, 22, 28); setRow.BackgroundTransparency = 0.02
    setRow.Size = UDim2.new(1, 0, 1, -27); setRow.Position = UDim2.new(0, 0, 0, 27); setRow.Visible = false; setRow.ZIndex = 6
    setRow.CanvasSize = UDim2.new(0, 0, 0, 0); setRow.AutomaticCanvasSize = Enum.AutomaticSize.Y; setRow.ScrollBarThickness = 4; setRow.BorderSizePixel = 0
    local sl = Instance.new("UIListLayout", setRow); sl.Padding = UDim.new(0, 3); sl.SortOrder = Enum.SortOrder.LayoutOrder
    local so = 0
    local function sb()
        so = so + 1
        local b = Instance.new("TextButton", setRow); b.Size = UDim2.new(1, -6, 0, 26); b.LayoutOrder = so; b.BackgroundColor3 = Color3.fromRGB(60, 70, 95); b.TextColor3 = Color3.new(1, 1, 1); b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.ZIndex = 7; corner(b, UDim.new(0, 4))
        so = so + 1
        local d = Instance.new("TextLabel", setRow); d.Size = UDim2.new(1, -6, 0, 0); d.AutomaticSize = Enum.AutomaticSize.Y; d.LayoutOrder = so; d.BackgroundTransparency = 1; d.TextWrapped = true
        d.Font = Enum.Font.Code; d.TextSize = 10; d.TextColor3 = Color3.fromRGB(170, 175, 190); d.TextXAlignment = Enum.TextXAlignment.Left; d.ZIndex = 7
        return b, d
    end
    local ib, ibD = sb()
    local tkB, tkD = sb()
    local vb, vbD = sb()
    local grid3 = Instance.new("ScrollingFrame", box)
    grid3.Size = UDim2.new(1, 0, 1, -27); grid3.Position = UDim2.new(0, 0, 0, 27); grid3.BackgroundTransparency = 1
    grid3.CanvasSize = UDim2.new(0, 0, 0, 0); grid3.AutomaticCanvasSize = Enum.AutomaticSize.Y; grid3.ScrollBarThickness = 4
    local g3 = Instance.new("UIGridLayout", grid3); g3.CellSize = UDim2.new(0, 68, 0, 68); g3.CellPadding = UDim2.new(0, 4, 0, 4); g3.SortOrder = Enum.SortOrder.LayoutOrder

    local pv = Instance.new("ViewportFrame", frame)
    pv.Size = UDim2.new(0, 150, 0, 150); pv.Position = UDim2.new(1, 6, 0, 30); pv.BackgroundColor3 = Color3.fromRGB(24, 24, 28); pv.Visible = false
    pv.Ambient = Color3.fromRGB(200, 200, 200); pv.LightColor = Color3.new(1, 1, 1); corner(pv, UDim.new(0, 6))
    local pvName = Instance.new("TextLabel", pv); pvName.BackgroundTransparency = 1; pvName.Size = UDim2.new(1, 0, 0, 16); pvName.Position = UDim2.new(0, 0, 1, -16)
    pvName.Font = Enum.Font.Code; pvName.TextSize = 11; pvName.TextColor3 = Color3.new(1, 1, 1); pvName.TextStrokeTransparency = 0.3
    local cam = Instance.new("Camera"); cam.FieldOfView = 40; cam.Parent = pv; pv.CurrentCamera = cam
    local spinM, spinA = nil, 0
    local function show3D(nm)
        if not page.Visible or GENV.SPRB_ITEMVIEW == 1 then pv.Visible = false return end
        for _, c in ipairs(pv:GetChildren()) do if c:IsA("Model") or c:IsA("BasePart") then c:Destroy() end end
        spinM = nil
        local bp = RepS:FindFirstChild("BuildingParts")
        local tpl = bp and bp:FindFirstChild(nm)
        if not tpl then pv.Visible = false return end
        local ok, cl = pcall(function() return tpl:Clone() end)
        if not ok or not cl then pv.Visible = false return end
        for _, d in ipairs(cl:GetDescendants()) do if d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end end
        cl.Parent = pv; spinM = cl; pvName.Text = nm; pv.Visible = true
    end
    task.spawn(function()
        while gui.Parent do
            if spinM and spinM.Parent and pv.Visible then
                spinA = spinA + 0.03
                local ok, cf, size = pcall(function() return spinM:GetBoundingBox() end)
                if ok then
                    local r = math.max(size.X, size.Y, size.Z) * 1.6 + 1
                    cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(math.sin(spinA) * r, r * 0.5, math.cos(spinA) * r), cf.Position)
                end
            end
            if not page.Visible then pv.Visible = false end
            task.wait(0.03)
        end
    end)
    local function iconOf(nm)
        local pg = LP:FindFirstChildOfClass("PlayerGui")
        local inv = pg and pg:FindFirstChild("BuildGui"); inv = inv and inv:FindFirstChild("InventoryFrame")
        local t = inv and inv:FindFirstChild(nm, true)
        if t and (t:IsA("ImageButton") or t:IsA("ImageLabel")) and t.Image ~= "" then return t.Image end
        local img = t and t:FindFirstChildWhichIsA("ImageLabel", true)
        return img and img.Image or ""
    end
    local function isJunk(nm)
        local low = nm:lower()
        if low == "gold" or low == "money" or low == "coins" or low == "cash" then return true end
        if nm:find("Tool") then return true end
        for _, sfx in ipairs({"XY", "XZ", "YZ"}) do if nm:sub(-#sfx) == sfx then return true end end
        return false
    end
    local function owned()
        local out = {}
        local d = LP:FindFirstChild("Data")
        if d then for _, ch in ipairs(d:GetChildren()) do
            if ch:IsA("ValueBase") and not isJunk(ch.Name) then
                local c = tonumber(ch.Value) or 0
                if c > 0 then out[#out + 1] = {name = ch.Name, count = c} end   -- olmayan (0) GOSTERILMEZ
            end
        end end
        table.sort(out, function(a, b) return a.count > b.count end)
        return out
    end
    -- grup ici kumeler: ayni tur esyalar yan yana (sekerler, jetler, tekerlekler...)
    local CLUSTER = {
        {"Candy"}, {"Cake", "Bread", "Food", "Pumpkin", "Present"}, {"Trophy"}, {"Plushie"}, {"Egg"}, {"Chest"}, {"Throne", "Seat", "Chair"},
        {"Jet", "Thruster", "Rocket", "Boost", "Turbine"}, {"Wheel", "Motor"}, {"Cannon", "Harpoon", "Gun", "TNT", "Dynamite", "Spike", "Sword", "Bomb", "Firework"},
        {"Servo", "Piston", "Hinge", "Portal", "Camera", "Magnet", "Spring"}, {"Button", "Switch", "Lever", "Delay", "Gate", "Sensor"},
        {"Door", "Hatch", "Window"}, {"Light", "Lamp", "Lantern", "Candle", "Torch"},
    }
    local function clusterOf(nm)
        for i, ks in ipairs(CLUSTER) do for _, k in ipairs(ks) do if nm:find(k) then return i end end end
        return #CLUSTER + 1
    end
    local items, sig = {}, ""
    local function rebuild()
        for _, c in ipairs(grid3:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
        items = {}
        local n = 0
        local lst = {}
        for _, it in ipairs(owned()) do if CATS[cat][2](it.name) then lst[#lst + 1] = it end end
        if cat ~= 1 then table.sort(lst, function(a, b) local ca, cb = clusterOf(a.name), clusterOf(b.name); if ca ~= cb then return ca < cb end return a.name < b.name end) end
        for k, it in ipairs(lst) do
            do
                n = n + 1
                local b = Instance.new("TextButton", grid3); b.Name = it.name; b.LayoutOrder = k; b.Text = ""
                b.BackgroundColor3 = Color3.fromRGB(45, 48, 60); corner(b, UDim.new(0, 6))
                local im = Instance.new("ImageLabel", b); im.BackgroundTransparency = 1; im.Size = UDim2.new(1, -12, 1, -20); im.Position = UDim2.new(0, 6, 0, 2)
                im.ScaleType = Enum.ScaleType.Fit; im.Image = (GENV.SPRB_ITEMVIEW ~= 2) and iconOf(it.name) or ""
                local nmL = Instance.new("TextLabel", b); nmL.BackgroundTransparency = 1; nmL.Size = UDim2.new(1, -4, 0, 12); nmL.Position = UDim2.new(0, 2, 1, -26)
                nmL.Font = Enum.Font.Code; nmL.TextSize = 9; nmL.TextColor3 = Color3.fromRGB(230, 230, 235); nmL.TextTruncate = Enum.TextTruncate.AtEnd
                nmL.Text = (GENV.SPRB_MN and GENV.SPRB_IsReg(it.name)) and GENV.SPRB_MN((it.name:gsub("Block$", ""))) or it.name
                local cL = Instance.new("TextLabel", b); cL.BackgroundTransparency = 1; cL.Size = UDim2.new(1, -4, 0, 12); cL.Position = UDim2.new(0, 2, 1, -13)
                cL.Font = Enum.Font.GothamBold; cL.TextSize = 10; cL.TextColor3 = Color3.fromRGB(150, 220, 150)
                if im.Image == "" then nmL.Position = UDim2.new(0, 2, 0.35, 0); nmL.TextSize = 11 end
                local st = Instance.new("TextButton", b); st.BackgroundTransparency = 1; st.Size = UDim2.new(0, 18, 0, 18); st.Position = UDim2.new(1, -18, 0, 0)
                st.Font = Enum.Font.GothamBold; st.TextSize = 14; st.ZIndex = 3
                local function stShow() st.Text = FAV[it.name] and "\u{2605}" or "\u{2606}"; st.TextColor3 = FAV[it.name] and Color3.fromRGB(255, 210, 60) or Color3.fromRGB(170, 170, 180) end
                stShow()
                st.MouseButton1Click:Connect(function()
                    FAV[it.name] = (not FAV[it.name]) or nil
                    saveFav(); stShow()
                    if cat == #CATS then sig = "" end
                end)
                b.MouseEnter:Connect(function() if GENV.SPRB_ITEMVIEW ~= 1 then show3D(it.name) end end)
                b.MouseLeave:Connect(function() if GENV.SPRB_ITEMVIEW ~= 1 and blockName ~= it.name then pv.Visible = false end end)
                b.MouseButton1Click:Connect(function()
                    blockName = it.name; GENV.SPRB_DROP = nil; if GENV.SPRB_SUR and GENV.SPRB_SUR.pbar then GENV.SPRB_SUR.pbar() end
                    if preview then preview:Destroy(); preview = nil end
                    pcall(refreshGrid)
                    GENV.SPRB_SECT = os.clock()
                    if not clickMode and not equipped and not busy and not GENV.SPRB_SURON and not GENV.SPRB_BINDMODE then pcall(function()
                        for _, t in ipairs(LP.Character:GetChildren()) do if t:IsA("Tool") and not table.find(TOOLS, t.Name) then return end end
                        if tool and tool.Parent and hum() then hum():EquipTool(tool); log("ALET | placer yeniden ele verildi") end
                    end) end
                    if GENV.SPRB_ITEMVIEW ~= 1 then show3D(it.name) end
                    log("ESYA SECILDI | " .. it.name .. " | envanter " .. ownedOf(it.name) .. " | grup " .. CATS[({1, 3, 2})[group(it.name)]][1])
                end)
                items[it.name] = {b = b, c = cL}
            end
        end
        title.Text = string.format("%s (%d)", CATS[cat][1], n)
    end
    local function refresh()
        local s2 = {}
        for _, it in ipairs(owned()) do s2[#s2 + 1] = it.name end
        local ns = table.concat(s2, ",")
        if GENV.SPRB_GRPDIRTY then GENV.SPRB_GRPDIRTY = nil; ns = ns .. "#" end
        if ns ~= sig then sig = ns; rebuild() end
        for nm, e in pairs(items) do
            e.c.Text = tostring(ownedOf(nm))
            e.b.BackgroundColor3 = (blockName == nm) and Color3.fromRGB(60, 130, 90) or Color3.fromRGB(45, 48, 60)
        end
    end
    local function go(d) cat = (cat - 1 + d) % #CATS + 1; sig = ""; refresh() end
    lft.MouseButton1Click:Connect(function() go(-1) end)
    rgt.MouseButton1Click:Connect(function() go(1) end)
    title.MouseButton1Click:Connect(function() go(1) end)
    local function setTxt()
        ib.Text = L("1'lik e\u{015F}ya modu: ", "Single-item mode: ", "Modo objeto \u{00FA}nico: ") .. (GENV.SPRB_INVREF and L("A\u{00C7}IK", "ON", "SI") or L("KAPALI", "OFF", "NO"))
        ibD.Text = L("E\u{015F}yan\u{0131}n envanteri 0 olunca ara\u{00E7}lar b\u{0131}rak\u{0131}l\u{0131}p al\u{0131}n\u{0131}r (envanter tazelenir). Tur eldeki say\u{0131} kadar olur (\u{00F6}r. 8'er 8'er), tek-tek moda d\u{00FC}\u{015F}mez.", "For low-count items the tools are re-equipped before each turn (inventory refresh). Turn size = what you have (e.g. 8 by 8); never falls to one-by-one.", "Con pocos objetos se re-equipan las herramientas antes de cada turno. El turno = lo que tienes (8 en 8).")
        tkB.Text = L("E\u{015F}ya temas kilidi: ", "Item contact lock: ", "Bloqueo de contacto: ") .. (GENV.SPRB_ITEMLOCK and L("A\u{00C7}IK", "ON", "SI") or L("KAPALI", "OFF", "NO"))
        tkD.Text = L("Sadece e\u{015F}yalar (blok de\u{011F}il): \u{00F6}nizleme oyundaki model olur, e\u{015F}ya komsuya dip dibe oturur ama i\u{00E7}ine girmez (0.01 stud). Ye\u{015F}il = temas, k\u{0131}rm\u{0131}z\u{0131} = yer dolu.", "Items only (not blocks): preview shows the real model; the item sits flush against neighbours without overlapping (0.01 stud). Green = contact, red = no room.", "Solo objetos: la vista previa muestra el modelo real; se coloca pegado sin solaparse. Verde = contacto, rojo = sin espacio.")
        vb.Text = VIEWN[GENV.SPRB_ITEMVIEW]
        vbD.Text = L("FOTO: oyunun ikonu. 3D: \u{00FC}st\u{00FC}ne gelince (telefonda dokununca) d\u{00F6}nen 3D g\u{00F6}r\u{00FC}n\u{00FC}m.", "PHOTO: game icon. 3D: spinning 3D view on hover (tap on phone).", "FOTO: icono del juego. 3D: vista 3D al pasar (tocar en m\u{00F3}vil).")
    end
    setTxt()
    tkB.MouseButton1Click:Connect(function() GENV.SPRB_ITEMLOCK = not GENV.SPRB_ITEMLOCK; GENV.SPRB_FITC = nil; setTxt(); log("AYAR | esya temas kilidi " .. tostring(GENV.SPRB_ITEMLOCK)) end)
    gear.MouseButton1Click:Connect(function() setRow.Visible = not setRow.Visible end)
    vb.MouseButton1Click:Connect(function()
        GENV.SPRB_ITEMVIEW = GENV.SPRB_ITEMVIEW % 3 + 1
        if GENV.SPRB_ITEMVIEW == 1 then pv.Visible = false end
        setTxt(); sig = ""; refresh()
    end)
    ib.MouseButton1Click:Connect(function() GENV.SPRB_INVREF = not GENV.SPRB_INVREF; setTxt(); log("AYAR | 1'lik esya modu (envanter tazele) " .. tostring(GENV.SPRB_INVREF)) end)
    task.spawn(function() while gui.Parent do if page.Visible then pcall(refresh) end task.wait(0.6) end end)
end)()

-- ===== PANEL TASIMA: bos olan her yerinden surukle (yer hatirlanir) + yuvarlak ac/kapa dugmesi =====
;(function()
    local UIS, HS = game:GetService("UserInputService"), game:GetService("HttpService")
    local FN, POS = "SPRB_Placer_konum.json", {}
    pcall(function() if isfile(FN) then local d = HS:JSONDecode(readfile(FN)); if type(d) == "table" then POS = d end end end)
    local function save(k, p) POS[k] = {p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset}; pcall(function() writefile(FN, HS:JSONEncode(POS)) end) end
    local function vp() local c = WS.CurrentCamera; return c and c.ViewportSize or Vector2.new(1280, 720) end
    local function press(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
    -- kayitli yer ekranin disinda kalmasin (baska ekran boyu)
    local function load(w, k)
        local p = POS[k]; if type(p) ~= "table" or #p ~= 4 then return end
        for i = 1, 4 do if type(p[i]) ~= "number" or p[i] ~= p[i] then return end end
        local v, s = vp(), w.Size
        local x = math.clamp(p[1] * v.X + p[2], 60 - s.X.Offset, v.X - 60)
        local y = math.clamp(p[3] * v.Y + p[4], 0, v.Y - 40)
        w.Position = UDim2.new(0, x, 0, y)
    end
    local cur   -- su an suruklenen
    local function begin(w, k, i, tap) if not cur then cur = {w = w, k = k, i = i, p = w.Position, s = i.Position, tap = tap} end end
    table.insert(conns, UIS.InputChanged:Connect(function(i)
        local c = cur
        if not c or not (i.UserInputType == Enum.UserInputType.MouseMovement or i == c.i) then return end
        local d = i.Position - c.s
        if not c.mv and math.abs(d.X) + math.abs(d.Y) < 7 then return end
        c.mv = true
        c.w.Position = UDim2.new(c.p.X.Scale, c.p.X.Offset + d.X, c.p.Y.Scale, c.p.Y.Offset + d.Y)
    end))
    table.insert(conns, UIS.InputEnded:Connect(function(i)
        local c = cur
        if not c or not (i == c.i or (press(i) and i.UserInputType == c.i.UserInputType)) then return end
        cur = nil
        if c.mv then save(c.k, c.w.Position) elseif c.tap then c.tap() end
    end))
    GENV.SPRB_DRAG = function(w, k)
        load(w, k)
        local function hook(o)
            if not o:IsA("GuiObject") or o:IsA("GuiButton") or o:IsA("TextBox") then return end
            local scr, a = o:IsA("ScrollingFrame"), o.Parent
            while o ~= w and a and a ~= w do
                if a:IsA("GuiButton") or a:IsA("TextBox") then return end
                scr = scr or a:IsA("ScrollingFrame"); a = a.Parent
            end
            o.InputBegan:Connect(function(i)
                if not press(i) or (scr and i.UserInputType == Enum.UserInputType.Touch) then return end   -- telefonda liste kaydirma bozulmasin
                begin(w, k, i)
            end)
        end
        hook(w)
        for _, o in ipairs(w:GetDescendants()) do hook(o) end
        table.insert(conns, w.DescendantAdded:Connect(function(o) task.defer(function() if o.Parent then pcall(hook, o) end end) end))
    end
    GENV.SPRB_DRAG(frame, "panel")
    local b = Instance.new("TextButton", gui); b.Name = "SPRB_Yuvarlak"; b.Size = UDim2.new(0, 46, 0, 46); b.Position = UDim2.new(0, 14, 0.5, 0); b.BackgroundColor3 = Color3.fromRGB(28, 32, 42); b.BorderSizePixel = 0; b.AutoButtonColor = false
    b.Font = Enum.Font.GothamBold; b.TextSize = 22; b.TextColor3 = Color3.new(1, 1, 1); b.Text = "\u{2630}"; b.ZIndex = 20; corner(b, UDim.new(1, 0))
    local st = Instance.new("UIStroke", b); st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; st.Thickness = 2
    local function draw() st.Color = frame.Visible and Color3.fromRGB(80, 210, 120) or Color3.fromRGB(110, 115, 130) end
    frame:GetPropertyChangedSignal("Visible"):Connect(draw); draw()
    load(b, "yuvarlak")
    b.InputBegan:Connect(function(i) if press(i) then begin(b, "yuvarlak", i, function() frame.Visible = not frame.Visible end) end end)
end)()

-- ===== FIZIK IZLEYICI: her karede bizden ONCE okur; sunucu parcayi cekmis mi, sahip / sabit / bag degismis mi yazar (SPRB_fizik.txt) =====
;(function()
    local F = {rows = {}, t0 = os.clock()}
    GENV.SPRB_FIZ = F
    local FN = "SPRB_fizik.txt"
    local RS = game:GetService("RunService")
    local function v3(p) return string.format("%.1f/%.1f/%.1f", p.X, p.Y, p.Z) end
    local function hid(p, k) local ok, v = pcall(function() return gethiddenproperty(p, k) end); if ok then return v end end
    F.age = function(p) local ok, v = pcall(function() return p.ReceiveAge end); return ok and tonumber(v) or 0 end
    F.own = function(p) local ok, v = pcall(function() return isnetworkowner(p.AssemblyRootPart or p) end); if ok then return v end end
    F.add = function(s) if #F.rows < 3000 then F.rows[#F.rows + 1] = string.format("[%8.3f] %s", os.clock() - F.t0, s) elseif not F.full then F.full = true; F.rows[#F.rows + 1] = "SATIR SINIRI, gerisi yazilmadi" end end
    F.save = function() pcall(function() writefile(FN, "FIZIK IZLEYICI | " .. os.date("%d.%m.%Y %H:%M:%S") .. "\ncekme = bizim yazdigimiz yerden baska yerde bulundu | veri = baska bilgisayardan fizik geldi (ReceiveAge)\n\n" .. table.concat(F.rows, "\n")) end) end
    F.new = function(ad, gs)   -- gs: {{nm, pp, n, cars}}
        local t = {ad = ad, t0 = os.clock(), g = {}, sv = os.clock(), tick = 0}
        F.add("BASLADI | " .. ad)
        for i, e in ipairs(gs) do
            local g = {nm = e.nm, pp = e.pp, n = e.n, cars = e.cars or {}, ck = 0, mx = 0, dy = 0, ra = 0, sf = 0, wm = 0, fr = 0}
            t.g[i] = g
            pcall(function() local r = e.pp.AssemblyRootPart or e.pp; g.nc = #e.pp:GetConnectedParts(true); g.m = r.AssemblyMass end)
            F.add(string.format("  %s | %d blok | tasiyici %d | bagli parca %s | kutle %s | yer %s", g.nm, g.n, #g.cars, tostring(g.nc), g.m and string.format("%.0f", g.m) or "?", v3(e.pp.Position)))
        end
        return t
    end
    -- yazmadan hemen once
    F.pre = function(t)
        local now = os.clock()
        for _, g in ipairs(t.g) do
            local p = g.pp
            if not p.Parent then
                if not g.gone then g.gone = now - t.t0; F.add(string.format("%s | %s | BLOK YOK OLDU, son yer %s", t.ad, g.nm, g.last and v3(g.last) or "?")) end
            else
                g.fr = g.fr + 1
                if g.last then
                    local d = p.Position - g.last
                    local m = d.Magnitude
                    if m > 0.3 then   -- yercekimi bir karede 0.1 studu gecmez
                        g.ck = g.ck + 1; g.lt = now - t.t0; if not g.ft then g.ft = g.lt end
                        if m > g.mx then g.mx = m; g.dy = d.Y end
                        if m > g.wm then g.wm = m; g.wd = d end
                    end
                end
                if F.age(p) > 0 then g.ra = g.ra + 1 end
                local r = p.AssemblyRootPart or p
                if g.root ~= r then if g.root then F.add(string.format("%s | %s | kok parca degisti: %s -> %s", t.ad, g.nm, tostring(g.root.Parent), tostring(r.Parent))) end g.root = r end
                if g.anc ~= r.Anchored then if g.anc ~= nil then F.add(string.format("%s | %s | sabit: %s -> %s (kok %s)", t.ad, g.nm, tostring(g.anc), tostring(r.Anchored), tostring(r.Parent))) end if r.Anchored and g.anc == false then g.san = (g.san or 0) + 1 end g.anc = r.Anchored end
                local o = F.own(p)
                if o == false then g.sf = g.sf + 1 end
                if g.o ~= o then if g.fr > 1 then F.add(string.format("%s | %s | sahip: %s -> %s", t.ad, g.nm, tostring(g.o), tostring(o))) end g.o = o end
            end
        end
    end
    -- yazdiktan hemen sonra
    F.post = function(t)
        local now = os.clock()
        for _, g in ipairs(t.g) do if g.pp.Parent then g.last = g.pp.Position end end
        if now - t.tick >= 0.5 then
            t.tick = now
            for _, g in ipairs(t.g) do if g.pp.Parent then
                local nc; pcall(function() nc = #g.pp:GetConnectedParts(true) end)
                if g.nc and nc and nc ~= g.nc then F.add(string.format("%s | %s | BAG DEGISTI: bagli parca %d -> %d", t.ad, g.nm, g.nc, nc)); if nc < g.nc then g.kop = (g.kop or 0) + g.nc - nc end end
                g.nc = nc or g.nc
                if g.wm > 0 or now - (g.ls or 0) >= 5 then
                    g.ls = now
                    local ow = g.root and hid(g.root, "NetworkOwnerV3")
                    F.add(string.format("%s | %s | yer %s | cekme en cok %.2f%s | veri %d kare | sahip %s%s | sabit %s", t.ad, g.nm, v3(g.pp.Position), g.wm, g.wd and " (" .. v3(g.wd) .. ")" or "", g.ra, tostring(g.o), ow ~= nil and " no " .. tostring(ow) or "", tostring(g.anc)))
                end
                g.wm = 0; g.wd = nil
            end end
        end
        if now - t.sv > 10 then t.sv = now; F.save() end
    end
    F.live = function(t) local c, x = 0, 0; for _, g in ipairs(t.g) do c = c + g.ck + (g.gone and 1 or 0); if g.mx > x then x = g.mx end end return c, x end
    F.stop = function(t, ek)
        if t.end_ then return end t.end_ = true
        local l = {}
        for _, g in ipairs(t.g) do
            local s = string.format("%s: %d blok %d tasiyici, cekme %d/%d kare en cok %.1f (dikey %.1f)%s, veri %d, sahip degil %d kare, sabitlenme %d, kopan %d%s", g.nm, g.n, #g.cars, g.ck, g.fr, g.mx, g.dy, g.ft and string.format(" %.1f-%.1f. sn", g.ft, g.lt) or "", g.ra, g.sf, g.san or 0, g.kop or 0, g.gone and string.format(", YOK OLDU %.1f. sn", g.gone) or "")
            l[#l + 1] = s
        end
        local s = string.format("FIZIK | %s%s | %.0f sn | %s", t.ad, ek and " | " .. ek or "", os.clock() - t.t0, table.concat(l, " || "))
        log(s); F.add("BITTI | " .. s); F.save()
    end
    -- ===== TOPLU TASIMA: her blok icin kilitten onceki son durum =====
    F.bnew = function(live, lead)
        local t = {t0 = os.clock(), l = {}}
        for i, j in ipairs(live) do if j.pp then t.l[#t.l + 1] = {j = j, i = i, ck = 0, mx = 0, ra = 0, w = j.worldCF.Position} end end
        return t
    end
    F.bpre = function(t)
        local now = os.clock() - t.t0
        t.fr = (t.fr or 0) + 1
        if t.fr < 2 then return end
        for _, e in ipairs(t.l) do
            local p = e.j.pp
            if p.Parent then
                local d = p.Position - e.w; local m = d.Magnitude
                if GENV.SPRB_CEK(d) then e.ck = e.ck + 1; e.lt = now; if m > e.mx then e.mx = m end end
                if F.age(p) > 0 then e.ra = e.ra + 1; e.rt = now end
                if not e.ot and F.own(p) == true then e.ot = now end
            end
        end
    end
    F.bend = function(t)   -- kilit isteginden hemen once cagrilir
        local T = os.clock() - t.t0
        t.T = T
        local late, noo, rec, mx = {}, 0, 0, 0
        for _, e in ipairs(t.l) do
            e.late = e.lt and T - e.lt < 0.4 or nil
            if e.late then late[#late + 1] = e end
            if e.j.pp.Parent and F.own(e.j.pp) == false then noo = noo + 1; e.no = true end
            if e.rt and T - e.rt < 0.4 then rec = rec + 1 end
            if e.mx > mx then mx = e.mx end
        end
        log(string.format("  FIZIK TOPLU | %d blok, %.2f sn bekledi | kilit aninda hala cekilen %d | son 0.4 sn veri gelen %d | sahip degil %d | en cok cekme %.1f", #t.l, T, #late, rec, noo, mx))
        local n, d = #t.l, {}
        for q = 0, 4 do   -- siraya gore: kontrol sona kalanlara gec mi geliyor
            local a, b, c, s, k, o = math.floor(n * q / 5) + 1, math.floor(n * (q + 1) / 5), 0, 0, 0, 0
            for i = a, b do local e = t.l[i]; if e.late then c = c + 1 end if e.lt then s = s + e.lt; k = k + 1 end if e.no then o = o + 1 end end
            if b >= a then d[#d + 1] = string.format("%d-%d: cekilen %d, sahipsiz %d, son cekme ort %s", a, b, c, o, k > 0 and string.format("%.2f sn", s / k) or "yok") end
        end
        F.add(string.format("TOPLU | %d blok | bekleme %.2f sn | hala cekilen %d | veri %d | sahip degil %d", n, T, #late, rec, noo))
        F.add("  sira | " .. table.concat(d, " | "))
        table.sort(t.l, function(a, b) return (a.late and 1 or 0) * 1e6 + a.mx > (b.late and 1 or 0) * 1e6 + b.mx end)
        for i = 1, math.min(25, #t.l) do local e = t.l[i]; if e.ck > 0 or e.ra > 0 or e.no then
            local z = e.j.pp.Size
            F.add(string.format("  #%d %s %.1f/%.1f/%.1f | hacim %.0f | %s | cekme %d kare en cok %.1f, son %s | veri %d | sahip %s", e.i, e.j.name, z.X, z.Y, z.Z, z.X * z.Y * z.Z, tostring(e.j.cn), e.ck, e.mx, e.lt and string.format("%.2f sn", e.lt) or "-", e.ra, e.no and "HAYIR" or "evet"))
        end end
        F.save()
    end
end)()
-- ===== YAPIYI SUR: kendi yapini sec -> her bagli parcaya 1 tasiyici -> WASD / fare ile gotur -> DUR / DEVAM. + DAMLALIK + GERI AL =====
;(function()
    local UIS = game:GetService("UserInputService")
    local L = GENV.SPRB_L
    local V0, Y1 = Vector3.zero, Vector3.new(0, 1, 0)
    local FH = "SPRB_Placer_takip.txt"
    local D = {list = {}, sel = {}, fh = 8, pad = {}, yon = false, U = {}}
    GENV.SPRB_SUR = D
    GENV.SPRB_SURLK, GENV.SPRB_SURON, GENV.SPRB_SURM, GENV.SPRB_SURL, GENV.SPRB_NOCLICK, GENV.SPRB_DROP, GENV.SPRB_WIDLE = nil, nil, nil, nil, nil, nil, nil
    pcall(function() local n = isfile(FH) and tonumber(readfile(FH)); if n and n == n then D.fh = math.clamp(n, -10, 300) end end)
    D.setFH = function(n) D.fh = math.clamp(math.floor(n * 10 + 0.5) / 10, -10, 300); pcall(function() writefile(FH, tostring(D.fh)) end) end
    local function draw() if D.draw then pcall(D.draw) end if D.hud then pcall(D.hud) end if D.hook then pcall(D.hook) end end
    local function clk() GENV.SPRB_NOCLICK = (D.pick or D.dropw or D.yer) and true or nil; GENV.SPRB_SURON = D.run end   -- sadece secim modlarinda tik blok koymaz; surerken placer calisir
    D.clk = clk
    local function modelOf(p, root)
        while p and p.Parent ~= root do p = p.Parent end
        return p
    end
    -- secim kutusu
    local function box(cf, sz)
        if not cf then if D.box then pcall(function() D.box:Destroy() end); D.box = nil end return end
        if not (D.box and D.box.Parent) then
            local b = Instance.new("Part"); b.Anchored = true; b.CanCollide = false; b.CanQuery = false; b.CanTouch = false; b.Transparency = 1; b.Parent = ghostFolder
            local s = Instance.new("SelectionBox"); s.Adornee = b; s.LineThickness = 0.12; s.Color3 = Color3.fromRGB(90, 230, 130); s.Parent = b
            D.box = b
        end
        if sz then D.box.Size = sz + Vector3.new(0.4, 0.4, 0.4) end
        D.box.CFrame = cf
    end
    local function alive(l) local r = {}; for _, m in ipairs(l) do if m.Parent and m:FindFirstChild("PPart") then r[#r + 1] = m end end return r end
    local function setSel(l, nb)
        D.list = alive(l); D.sel = {}
        for _, m in ipairs(D.list) do D.sel[m] = true end
        local cf, sz = groupAABB(D.list)
        box(not nb and cf or nil, sz); draw()
    end
    local function par(list, fn)
        local n = 0
        for i, x in ipairs(list) do task.spawn(function() pcall(fn, x); n = n + 1 end); if i % 40 == 0 then waitFor(function() return n >= i - 20 end, 12) end end
        waitFor(function() return n >= #list end, 12)
    end
    local function anch(items, v, S)
        local function left() local l = {}; for _, e in ipairs(items) do if e.m.Parent and e.pp.Parent and e.pp.Anchored ~= v then l[#l + 1] = e.m end end return l end
        for try = 1, 4 do
            local l = left()
            if #l == 0 then return true end
            ensure("PropertiesTool"); S.pRF = rfOf("PropertiesTool", "SetPropertieRF") or S.pRF
            local pend, t0 = 0, os.clock()
            for s0 = 1, #l, 50 do
                local part = {}; for k = s0, math.min(s0 + 49, #l) do part[#part + 1] = l[k] end
                pend = pend + 1
                task.spawn(function() pcall(function() S.pRF:InvokeServer("Anchored", part) end); pend = pend - 1 end)
                task.wait(0.01)
            end
            while #left() > 0 and pend > 0 and os.clock() - t0 < 25 do task.wait(0.03) end   -- istek ac/kapa: cevap gelmeden tekrar yok
            if pend > 0 and #left() > 0 then return false end
            if waitFor(function() return #left() == 0 end, 1.5) then return true end
        end
        return #left() == 0
    end
    local function coll(S, l)
        ensure("PropertiesTool")
        for s0 = 1, #l, 50 do local pk = {}; for k = s0, math.min(s0 + 49, #l) do pk[#pk + 1] = l[k] end; task.spawn(function() pcall(function() S.pRF:InvokeServer("Collision", pk) end) end) end
    end
    -- surulen bloklar + tasiyicilari: placer bunlari silmez, secmez, nisan almaz
    local function guard(S, on)
        local g, l = {}, {}
        for _, X in ipairs({on and S or false, D.mv and D.mv.S or false, D.hz or false}) do if X then
            for _, p in ipairs(X.P) do g[p.m] = true; l[#l + 1] = p.m end
            for _, m in ipairs(X.cars) do g[m] = true; l[#l + 1] = m end
        end end
        if #l == 0 then GENV.SPRB_SURM = nil; GENV.SPRB_SURL = nil return end
        GENV.SPRB_SURM = g; GENV.SPRB_SURL = l
    end
    local function own(p) local r = p.AssemblyRootPart or p; local ok, v = pcall(function() return isnetworkowner(r) end); if ok then return v end end
    -- bagli parca gruplari: oyunun Weld'leri + GetConnectedParts
    local function groups(S)
        local root, adj, start = S.c.myBlocks, {}, {}
        local function link(a, b) if a and b then local t = adj[a]; if not t then t = {}; adj[a] = t end t[#t + 1] = b end end
        local function scan(m)
            for _, q in ipairs(m:GetDescendants()) do
                if q:IsA("JointInstance") or q:IsA("WeldConstraint") then pcall(function() if q.Enabled ~= false then link(q.Part0, q.Part1); link(q.Part1, q.Part0) end end) end
            end
        end
        for _, p in ipairs(S.P) do scan(p.m); start[#start + 1] = p.pp end
        for _, m in ipairs(S.cars) do scan(m) end
        local done, gs, ch = {}, {}, LP.Character
        for _, s in ipairs(start) do if not done[s] and s.Parent then
            local g, q, i = {P = {}, out = {}, cars = {}}, {s}, 1
            done[s] = true
            local function push(x) if not done[x] and not (ch and x:IsDescendantOf(ch)) then done[x] = true; q[#q + 1] = x end end
            pcall(function() for _, x in ipairs(s:GetConnectedParts(true)) do push(x) end end)
            while q[i] do
                local x = q[i]; i = i + 1
                local m = modelOf(x, root)
                if not m then g.map = true
                elseif S.byM[m] then if S.byM[m].pp == x then g.P[#g.P + 1] = S.byM[m] end
                elseif S.isCar[m] then g.car = true; if not g.cs then g.cs = {} end; if not g.cs[m] then g.cs[m] = true; g.cars[#g.cars + 1] = m end   -- Servo birkac parcadan olusur: bir kez sayilir
                else g.out[#g.out + 1] = m end
                for _, y in ipairs(adj[x] or {}) do push(y) end
            end
            gs[#gs + 1] = g
        end end
        return gs
    end
    local function inPlot(S, p)
        local l = S.c.zone.CFrame:PointToObjectSpace(p.pp.Position)
        return math.abs(l.X) < S.c.zone.Size.X / 2 - 3 and math.abs(l.Z) < S.c.zone.Size.Z / 2 - 3 and l.Y > 0 and l.Y < STAGE_Y + (S.mvs and 12000 or 400)
    end
    -- tasiyici kalibi: PPart'a gore butun parcalari
    local TPL = {}
    local function carParts(nm)
        if TPL[nm] then return TPL[nm] end
        local r = {}
        pcall(function()
            local t = RepS.BuildingParts[nm]; local pp = t.PPart
            for _, q in ipairs(t:GetDescendants()) do if q:IsA("BasePart") then r[#r + 1] = {cf = pp.CFrame:ToObjectSpace(q.CFrame), s = q.Size} end end
        end)
        if #r > 0 then TPL[nm] = r end
        return r
    end
    -- tasiyicinin konacagi nokta: butun parcalari yapiya degsin, blok kalin olsun, ortaya yakin olsun; denenmis nokta sona kalir
    local function pick(S, g, e)
        local yer = g.yer or g.P   -- g.yer: servonun konacagi bolum (govdeye birden fazla servo)
        local c = V0; for _, p in ipairs(yer) do c = c + p.pp.Position end c = c * (1 / math.max(1, #yer))
        local l, ms = {}, {}
        for _, p in ipairs(g.P) do ms[#ms + 1] = p.m end
        for _, p in ipairs(yer) do if p.pp.Parent and (S.tried[p] or 0) < (S.mvs and 4 or 2) and inPlot(S, p) then
            l[#l + 1] = {p = p, k = S.tried[p] or 0, d = (p.pp.Position - c).Magnitude + (GENV.SPRB_IsReg(p.m.Name) and 0 or 1e5) + (S.tried[p] or 0) * 1e4}
        end end
        if #l == 0 then return nil end
        local c2 = S.mvs and g.car and GENV.SPRB_ORTA2 ~= false
        table.sort(l, function(a, b) return a.d - (c2 and a.k * 1e4 or 0) < b.d - (c2 and b.k * 1e4 or 0) end)
        local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Include; op.FilterDescendantsInstances = ms
        local mine, oth = {}, {}; for _, m in ipairs(ms) do mine[m] = true end
        for _, p in ipairs(S.P) do if not mine[p.m] then oth[#oth + 1] = p.m end end
        local op2 = OverlapParams.new(); op2.FilterType = Enum.RaycastFilterType.Include; op2.FilterDescendantsInstances = oth
        local kp, off = carParts(e.name), GENV.SPRB_COFF(e.name, e.v)
        local b
        for i = 1, math.min(#l, 60) do
            local h = l[i]
            local z, pc = h.p.pp.Size, h.p.pp.CFrame
            h.pos = pc.Position
            h.c2 = S.mvs and g.car and h.k == 1 and GENV.SPRB_ORTA2 ~= false
            if h.c2 then h.d = h.d - 1e4   -- ikisi de ortada
            elseif h.k == 1 and math.max(z.X, z.Y, z.Z) > 6 then   -- ikinci: ayni blogun uzun kenari boyunca kaymis nokta
                local a = z.X >= z.Y and z.X >= z.Z and pc.RightVector * z.X or z.Y >= z.Z and pc.UpVector * z.Y or pc.LookVector * z.Z
                h.pos = h.pos + a * 0.3
            elseif h.k == 1 then h.pos = h.pos + Vector3.new(0, (math.abs(pc.RightVector.Y) * z.X + math.abs(pc.UpVector.Y) * z.Y + math.abs(pc.LookVector.Y) * z.Z) / 2, 0) end   -- ikinci deneme: blogun ust yuzu
            h.w = S.c.zone.CFrame * CFrame.new(S.c.zone.CFrame:PointToObjectSpace(h.pos)) * off
            h.n = 0
            for _, q in ipairs(kp) do local ok, r = pcall(function() return #WS:GetPartBoundsInBox(h.w * q.cf, q.s, op) end); if not ok or r > 0 then h.n = h.n + 1 end
                if #oth > 0 then local k2, r2 = pcall(function() return #WS:GetPartBoundsInBox(h.w * q.cf, q.s + Vector3.new(0.2, 0.2, 0.2), op2) end); if k2 and r2 > 0 then h.d = h.d + 5000 end end end
            h.of = #kp; h.min = math.min(z.X, z.Y, z.Z)
            h.d = h.d + (#kp - h.n) * 200 + math.max(0, 1.5 - h.min) * 40
            if not b or h.d < b.d then b = h end
        end
        S.tried[b.p] = b.c2 and 1 or b.k + 1
        return b
    end
    local function hrpOf() local h = hum(); return h and h.Health > 0 and LP.Character:FindFirstChild("HumanoidRootPart"), h end
    local function delCars(S)
        local l = {}; for _, m in ipairs(S.cars) do if m.Parent then l[#l + 1] = m end end
        S.cars = {}
        if #l > 0 then ensure("DeleteTool"); GENV.SPRB_V2.delete(S.c, l) end
    end
    -- yerine oturmayan blok: normal tasima yoluyla (kendi tasiyicisiyla) hedefine gonderilir
    local function repair(S, l, cfOf)
        for _, p in ipairs(l) do if p.m.Parent and not (p.pp.Parent and p.pp.Anchored and (p.pp.Position - cfOf(p).Position).Magnitude < 0.3) then D.rep[#D.rep + 1] = {name = p.m.Name, worldCF = cfOf(p), zone = S.c.zone, keepServo = false, existing = p.m, _um = true} end end
    end
    -- need = {{g, h = pick(), e}}: tasiyicilari koyar, her birinin modeli n.m
    local putCars
    function putCars(S, pool, need)
        local c, bRF = S.c, rfOf("BuildingTool")
        for i, n in ipairs(need) do n.e = pool[S.used + i] end
        S.used = (S.used or 0) + #need
        local before, names = c.snap(), {}
        ensure("BuildingTool")
        for _, n in ipairs(need) do names[n.e.name] = true end
        par(need, function(n) bRF:InvokeServer(n.e.name, ownedOf(n.e.name), c.zone, CFrame.new(c.zone.CFrame:PointToObjectSpace(n.h.pos)) * GENV.SPRB_COFF(n.e.name, n.e.v), false) end)
        waitFor(function()
            local got, took = 0, {}
            for _, n in ipairs(need) do n.m = nil end
            for nm in pairs(names) do for _, m in ipairs(c.newOf(nm, before)) do
                local pp = m:FindFirstChild("PPart"); if not pp then return false end
                local b, bd = nil, 12
                for _, n in ipairs(need) do if not n.m and n.e.name == nm then local d = (pp.Position - n.h.pos).Magnitude; if d < bd then b, bd = n, d end end end
                if b and not took[m] then b.m = m; took[m] = true; got = got + 1 end
            end end
            return got >= #need
        end, 2)
        for _, n in ipairs(need) do if n.m and not S.isCar[n.m] then S.isCar[n.m] = true; S.cars[#S.cars + 1] = n.m end end
        if S.mvs then guard(D.S, D.S ~= nil) end   -- konur konmaz koru: temizlik silmesin
        do   -- ortadaki 2. servo yapisti mi; yapismadiysa silinir ve yana konur
            local l, bos = {}, nil
            for _, n in ipairs(need) do if n.h.c2 and n.m then l[#l + 1] = n end end
            if #l > 0 then
                waitFor(function()
                    bos = {}
                    for _, n in ipairs(l) do
                        local v = false
                        pcall(function() for _, q in ipairs(n.h.p.pp:GetConnectedParts(true)) do if q:IsDescendantOf(n.m) then v = true break end end end)
                        if not v then bos[#bos + 1] = n end
                    end
                    return #bos == 0
                end, 0.8)
                log(string.format("  TUZAK SERVO | ortadaki 2. servo: %d/%d yapisti", #l - #bos, #l))
                if #l >= 4 and #bos > #l / 2 then GENV.SPRB_ORTA2 = false end
                if #bos > 0 then
                    local d, dm, y2 = {}, {}, {}
                    for _, n in ipairs(bos) do
                        d[#d + 1] = n.m; dm[n.m] = true; S.isCar[n.m] = nil
                        local h = n.h; local z, pc = h.p.pp.Size, h.p.pp.CFrame
                        local a = z.X >= z.Y and z.X >= z.Z and pc.RightVector * z.X or z.Y >= z.Z and pc.UpVector * z.Y or pc.LookVector * z.Z
                        if pool[S.used + #y2 + 1] then y2[#y2 + 1] = {g = n.g, h = {p = h.p, k = 1, n = h.n, of = h.of, pos = pc.Position + a * 0.3}} end
                    end
                    for i = #S.cars, 1, -1 do if dm[S.cars[i]] then table.remove(S.cars, i) end end
                    ensure("DeleteTool"); GENV.SPRB_V2.delete(c, d)
                    if #y2 > 0 then putCars(S, pool, y2) end
                end
            end
        end
        for i, n in ipairs(need) do if i <= (S.few or 12) then local z = n.h.p.pp.Size
            log(string.format("YAPIYI SUR | tasiyici: %s -> %s %.1f/%.1f/%.1f%s | yapiya degen parcasi %d/%d | geldi %s", n.e.name, n.h.p.m.Name, z.X, z.Y, z.Z, n.h.k == 1 and " (ust yuz)" or "", n.h.n or 0, n.h.of or 0, tostring(n.m ~= nil)))
        end end
    end
    -- elde tutulan arac (placer, Tasi, oyunun araci...) is bitince geri verilir
    local function hand() if busy then return GENV.SPRB_HAND end local c = LP.Character; if c then for _, t in ipairs(c:GetChildren()) do if t:IsA("Tool") then return t end end end end
    local function park(h)
        if busy then return end   -- placer calisiyor: araclar ona lazim
        pcall(function()
            local ch, b2 = LP.Character, LP.Backpack
            for _, tn in ipairs(TOOLS) do local t = ch:FindFirstChild(tn); if t then t.Parent = b2 end end
            toolsReady = false
            if h and h.Parent == b2 and hum() then hum():EquipTool(h) end
        end)
    end
    -- kontrol alinirken placer iki tur arasinda bekler (1-2 sn); sonra ikisi ayni anda calisir
    local function begin()
        if D.run then return false end
        waitFor(function() return not GENV.SPRB_FIN end, 90)   -- yapi bitti: collision aciliyor, aletler onda
        if D.run then return false end
        if busy and not GENV.SPRB_WRUN then notify(L("\u{00D6}nce test bitsin", "Wait for the test", "Espera la prueba")) return false end
        if GENV.SPRB_ROPEDEL then GENV.SPRB_ROPEDEL(true) end
        D.run = true; D.halt = nil; D.cmd = nil; D.rep = {}; D.pick = nil; D.hid = nil; clk(); draw()
        GENV.SPRB_SURLK = true
        if not waitFor(function() return D.halt or not busy or GENV.SPRB_WIDLE end, 90) or D.halt then
            GENV.SPRB_SURLK = nil; D.run = nil; clk(); draw(); notify(L("S\u{00FC}rme ba\u{015F}lamad\u{0131}: placer me\u{015F}gul", "Not started: placer busy", "No iniciado: ocupado")) return false
        end
        return true
    end
    local function finish()
        GENV.SPRB_SURLK = nil; guard(nil, false)
        D.run = nil; D.S = nil; D.cmd = nil; D.boost = nil; D.halt = nil
        pcall(function() setsimulationradius(1e6, 1e6) end)
        clk(); setSel(D.list, D.P ~= nil)
        if D.rep and #D.rep > 0 then for _, j in ipairs(D.rep) do queue[#queue + 1] = j end D.rep = {}; worker() end
    end
    -- ozellik istegi (Collision ac/kapa, Transparency)
    D.props = function(l, key, val)
        ensure("PropertiesTool"); local rf = rfOf("PropertiesTool", "SetPropertieRF"); if not rf then return end
        for s0 = 1, #l, 50 do local pk = {}; for k = s0, math.min(s0 + 49, #l) do pk[#pk + 1] = l[k] end; task.spawn(function() pcall(function() if val then rf:InvokeServer(key, pk, val) else rf:InvokeServer(key, pk) end end) end); task.wait(0.03) end
    end
    -- ===== GERI AL =====
    local function newG() local g = {it = {}}; D.U[#D.U + 1] = g; if #D.U > 30 then table.remove(D.U, 1) end return g end
    GENV.SPRB_UMARK = function()   -- yeni kuyruk isleri: hangi tiklamaya ait, tasinacaksa eski yeri
        local g
        for i = #queue, 1, -1 do
            local q = queue[i]
            if q._um then break end
            q._um = true
            local G
            if q._box and GENV.SPRB_BOXGEN then local B = GENV.SPRB_BOXGEN; B._ug = B._ug or newG(); G = B._ug else g = g or newG(); G = g end
            q._ug = G
            local pp = q.existing and q.existing:FindFirstChild("PPart")
            if pp then q._u0 = {pp.CFrame, pp.Size} end
        end
    end
    GENV.SPRB_UADD = function(j, m)   -- is yerine oturdu
        j._mdl = m or j._mdl   -- INF kopyasi: hangi model
        if not j._ug or j._ud then return end
        j._ud = true
        if j._oldR then j._ug.no = (j._ug.no or 0) + 1 return end   -- eskisi silinip yenisi konan: geri alinamaz
        m = m or j.carrier or j.existing
        if m then table.insert(j._ug.it, {m, j._u0}) end
    end
    D.undo = function()
        if busy then notify(L("\u{00D6}nce i\u{015F} bitsin", "Wait for the job", "Espera a que termine")) return end
        local g
        while #D.U > 0 do
            g = D.U[#D.U]
            if g.to and g.to[1].Parent then break end
            if g.it then
                local n = 0; for _, e in ipairs(g.it) do if e[1].Parent then n = n + 1 end end
                if n > 0 then break end
                if g.no then notify(L("Bu i\u{015F}lem geri al\u{0131}nam\u{0131}yor", "Cannot undo this one", "No se puede deshacer")) end
            end
            table.remove(D.U); g = nil
        end
        if not g then notify(L("Geri al\u{0131}nacak bir \u{015F}ey yok", "Nothing to undo", "Nada que deshacer")) return end
        if g.to and D.run then notify(L("\u{00D6}nce s\u{00FC}rmeyi durdur", "Finish driving first", "Termina de conducir")) return end
        if g.to then table.remove(D.U); if GENV.SPRB_NEED("Surus") then D.surdur(alive(g.l), {to = g.to}) end return end
        local del, mv = {}, {}
        for _, e in ipairs(g.it) do if e[1].Parent then if e[2] then mv[#mv + 1] = e else del[#del + 1] = e[1] end end end
        if #del > 50 and not (D.uc and os.clock() - D.uc < 5) then D.uc = os.clock(); notify(#del .. L(" blok silinecek! Onay i\u{00E7}in tekrar bas", " blocks will be deleted! Press again", " bloques se borrar\u{00E1}n! Pulsa otra vez")) return end
        D.uc = nil; table.remove(D.U)
        if #del > 0 then
            local h = hand()
            busy = true
            pcall(function()
                ensure("DeleteTool")
                GENV.SPRB_V2.delete(v2Ctx(), del)
                waitFor(function() for _, m in ipairs(del) do if m.Parent then return false end end return true end, 5)
            end)
            busy = false; park(h)
        end
        local zone = myZone()
        for _, e in ipairs(mv) do local pp = e[1]:FindFirstChild("PPart"); if pp and zone then queue[#queue + 1] = {name = e[1].Name, worldCF = e[2][1], zone = zone, keepServo = false, existing = e[1], newSize = (pp.Size - e[2][2]).Magnitude > 0.01 and e[2][2] or nil, _um = true} end end
        if #mv > 0 then worker() end
        log(string.format("GERI AL | silinen %d, eski yerine giden %d%s", #del, #mv, g.no and " | geri alinamayan " .. g.no or ""))
        notify(L("Geri al\u{0131}nd\u{0131}", "Undone", "Deshecho"))
    end
    -- ===== DAMLALIK =====
    D.dropper = function()
        if D.dropw then D.dropw = nil
        elseif GENV.SPRB_DROP then GENV.SPRB_DROP = nil; if preview then preview:Destroy(); preview = nil end
        else
            D.dropw = true
            pcall(function() if not equipped then hum():UnequipTools() end end)
            notify(L("Kopyalanacak blo\u{011F}a t\u{0131}kla", "Click a block to copy", "Haz clic en un bloque"))
        end
        clk(); draw()
    end
    local function takeDrop()
        local all = WS:FindFirstChild("Blocks")
        local m = mouse.Target
        while m and not (m.Parent and m.Parent.Parent == all) do m = m.Parent end
        local pp = all and m and m:FindFirstChild("PPart")
        if not pp then return end
        D.dropw = nil
        local nm, tc = m.Name, nil
        pcall(function() tc = RepS.BuildingParts[nm].PPart.Color end)
        blockName = nm; GENV.SPRB_DROP = nil
        if isRegularBlock(nm) then
            local sz = (pp.Size - blockSize(nm)).Magnitude > 0.01 and pp.Size or nil
            local col = pp.Color ~= tc and pp.Color or nil
            if sz or col then GENV.SPRB_DROP = {name = nm, size = sz, color = col} end
        end
        if preview then preview:Destroy(); preview = nil end
        pcall(refreshGrid)
        log(string.format("DAMLALIK | %s | boyut %.1f/%.1f/%.1f | ozel boyut %s, renk %s", nm, pp.Size.X, pp.Size.Y, pp.Size.Z, tostring(GENV.SPRB_DROP and GENV.SPRB_DROP.size ~= nil), tostring(GENV.SPRB_DROP and GENV.SPRB_DROP.color ~= nil)))
        notify(L("Al\u{0131}nd\u{0131}: ", "Copied: ", "Copiado: ") .. nm .. (ownedOf(nm) < 1 and L(" (sende yok)", " (you have none)", " (no tienes)") or ""))
        draw(); task.delay(0.25, clk)
    end
    GENV.SPRB_SURSTOP = function(why)   -- DURDUR sadece koymayi durdurur; kontrol alinirken ya da script kapanirken surme de biter (yapi sabitlenir)
        if why == "script kapandi" and D.mv and D.mv.on and not D.S then pcall(D.mvStop) return end
        if not D.run then return end
        if why == "script kapandi" or not D.S then D.halt = true elseif not busy then notify(L("S\u{00FC}rmeyi durdurmak i\u{00E7}in s\u{00FC}r\u{00FC}\u{015F} penceresinde DUR'a bas", "Press STOP in the drive window", "Pulsa PARAR en la ventana")) end
    end
    table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
        if not gp and i.KeyCode == Enum.KeyCode.Z and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then task.spawn(D.undo) return end
        if gp or not D.dropw or not (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then return end
        takeDrop()
    end))
    local GRN, GRY, BLU = Color3.fromRGB(45, 120, 70), Color3.fromRGB(70, 60, 62), Color3.fromRGB(50, 80, 130)
    -- ana sayfadaki 3 dugme
    local pg = frame:FindFirstChild("Page1")
    if pg then
        local b = {}
        for i, f in ipairs({D.dropper, function() task.spawn(D.undo) end, function() if GENV.SPRB_HIZ then GENV.SPRB_HIZ() end end}) do
            local x = Instance.new("TextButton", pg); x.Size = UDim2.new(1 / 3, -5, 0, 26); x.Position = UDim2.new((i - 1) / 3, 3, 0, 346); x.TextColor3 = Color3.new(1, 1, 1); x.Font = Enum.Font.GothamBold; x.TextSize = 11; x.BorderSizePixel = 0; corner(x, UDim.new(0, 5)); x.MouseButton1Click:Connect(f); b[i] = x
        end
        b[2].BackgroundColor3 = GRY; b[2].Text = L("\u{21B6} GER\u{0130} AL", "\u{21B6} UNDO", "\u{21B6} DESHACER")
        D.pbar = function()
            local d = GENV.SPRB_DROP
            b[1].Text = D.dropw and L("blo\u{011F}a t\u{0131}kla", "click a block", "clic en bloque") or d and ("\u{2715} " .. (d.size and string.format("%.3gx%.3gx%.3g", d.size.X, d.size.Y, d.size.Z) or L("renkli", "colored", "color"))) or L("\u{1F4A7} DAMLALIK", "\u{1F4A7} PICKER", "\u{1F4A7} GOTERO")
            b[1].BackgroundColor3 = (D.dropw or d) and GRN or BLU
        end
        b[3].BackgroundColor3 = Color3.fromRGB(60, 70, 100); GENV.SPRB_HIZB = b[3]
        D.draw = D.pbar; D.pbar()
    end
    -- ===== GITHUB'DAN GELEN PARCALAR: SPRB_Surus.lua (surme), SPRB_Labirent.lua (butun hareketler). Sadece asagidaki adresten =====
    local KOK = "https://raw.githubusercontent.com/lool128/Boat-For-Treasure/refs/heads/main/"
    local X = {D = D, L = L, UIS = UIS, V0 = V0, Y1 = Y1, alive = alive, anch = anch, begin = begin, box = box, clk = clk, coll = coll, delCars = delCars, draw = draw, finish = finish, groups = groups, guard = guard, hand = hand, hrpOf = hrpOf, inPlot = inPlot, modelOf = modelOf, own = own, park = park, pick = pick, putCars = putCars, repair = repair, setSel = setSel}
    local A = setmetatable({api = 1, X = X, GENV = GENV, LP = LP, RepS = RepS, RunS = RunS, STAGE_Y = STAGE_Y, TOOLS = TOOLS, WS = WS, conns = conns, corner = corner, ensure = ensure, error = error, findTool = findTool, groupAABB = groupAABB, gui = gui, hum = hum, infBlocks = infBlocks, log = log, mouse = mouse, notify = notify, rfOf = rfOf, trackedBy = trackedBy, v2Ctx = v2Ctx, waitFor = waitFor}, {
        __index = function(_, k) if k == "blockName" then return blockName elseif k == "busy" then return busy elseif k == "equipped" then return equipped elseif k == "preview" then return preview elseif k == "queue" then return queue elseif k == "toolsReady" then return toolsReady end end,
        __newindex = function(t, k, v) if k == "blockName" then blockName = v elseif k == "busy" then busy = v elseif k == "equipped" then equipped = v elseif k == "preview" then preview = v elseif k == "queue" then queue = v elseif k == "toolsReady" then toolsReady = v else rawset(t, k, v) end end,
    })
    D.get = function(u)   -- metin indirir
        local rq = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (type(syn) == "table" and syn.request)
        u = u .. (u:find("?", 1, true) and "&" or "?") .. "t=" .. tostring(os.time())   -- eski kopya gelmesin
        if rq then
            local ok, r = pcall(rq, {Url = u, Method = "GET"})
            if ok and type(r) == "table" and r.Body then
                if tonumber(r.StatusCode) and tonumber(r.StatusCode) ~= 200 then return nil, "site cevabi " .. tostring(r.StatusCode) end
                return r.Body
            end
        end
        local ok, r = pcall(function() return game:HttpGet(u) end)
        if ok and type(r) == "string" then return r end
        return nil, "baglanti yok"
    end
    local MD = {}   -- ad -> {ok, bekle}
    D.mod = MD
    local function surum(ad, s)   -- basi ve sonu tam mi
        if type(s) ~= "string" or #s < 2000 then return nil end
        local v, a = s:sub(1, 200):match("^%-%- SPRB_" .. ad .. " surum=(%d+) api=(%d+)")
        if not v or not s:find("-- SON " .. ad, #s - 60, true) then return nil end
        return tonumber(v), tonumber(a)
    end
    -- parca hazir degilse indirir (bekler). donus: hazir mi
    local ILK = {}   -- onceden baslatilan indirmeler
    local function yeterli(ad) local pr = GENV.SPRB_PRC and GENV.SPRB_PRC[ad]; local v = 0; if pr then pcall(function() local fn = "SPRB_" .. ad .. ".lua"; if isfile(fn) then v = surum(ad, readfile(fn)) or 0 end end) end return pr, pr and v >= pr.v end
    D.onc = function(ad)   -- beklemeden indirmeye basla (sonra NEED hazir bulur)
        local pr, var = yeterli(ad); if not pr or var or ILK[pr.f] or (MD[ad] and (MD[ad].ok or MD[ad].bekle)) then return end
        local e = {}; ILK[pr.f] = e; task.spawn(function() e.t, e.w = D.get(KOK .. pr.f); e.b = true end)
    end
    local function cek(y) local e = ILK[y]; if e then ILK[y] = nil; waitFor(function() return e.b end, 20); if e.t then return e.t end end return D.get(KOK .. y) end
    GENV.SPRB_HRK = function()   -- hareket sistemi: labirent zaten yukluyse o, degilse kucuk dosya
        if MD.Labirent and MD.Labirent.ok then return true end
        if GENV.SPRB_PRC and GENV.SPRB_PRC.Hareket and GENV.SPRB_NEED("Hareket") then return true end
        return GENV.SPRB_NEED("Labirent")
    end
    GENV.SPRB_NEED = function(ad)
        local m = MD[ad] or {}; MD[ad] = m
        if m.ok then return true end
        if m.bekle then waitFor(function() return not m.bekle end, 40) return m.ok == true end
        m.bekle = true; draw()
        local fn, t0 = "SPRB_" .. ad .. ".lua", os.clock()
        -- GitHub'daki iki isim de olur: "SPRB_Surus surum=1 api=1" ve "SPRB_Surus.lua". Ikisi de varsa icindeki surumu yuksek olan
        local yol, net, fin, why = {"parcalar/" .. fn, "SPRB_" .. ad .. "%20surum%3D1%20api%3D1"}, {}, 0, nil
        local pr = GENV.SPRB_PRC and GENV.SPRB_PRC[ad]   -- listede yazan surum: elde varsa indirme yok, yoksa sadece dogru dosya iner
        if pr then
            yol = {pr.f}; pcall(function() if isfile(fn) and (surum(ad, readfile(fn)) or 0) >= pr.v then yol = {} end end)
        end
        for i, y in ipairs(yol) do task.spawn(function() local t, w = cek(y); net[i] = t; if not t then why = why or w end; fin = fin + 1 end) end
        waitFor(function() return fin >= #yol end, 20)
        if pr and #yol == 1 and not net[1] then   -- listedeki isim yoksa oteki isim
            local dg = pr.f == "parcalar/" .. fn and "SPRB_" .. ad .. "%20surum%3D1%20api%3D1" or "parcalar/" .. fn; local t = D.get(KOK .. dg); net[1] = t
        end
        local l = {}
        local function ekle(s, src) local v, a = surum(ad, s); if v then l[#l + 1] = {s = s, v = v, a = a, src = src, o = #l} elseif s and src == "internet" then why = "dosya eksik ya da yanlis" end end
        for i = 1, #yol do ekle(net[i], "internet") end
        for _, f in ipairs({fn, "SPRB_" .. ad .. "_onceki.lua"}) do pcall(function() if isfile(f) then ekle(readfile(f), f) end end) end
        table.sort(l, function(a, b) if a.v ~= b.v then return a.v > b.v end return a.o < b.o end)
        for _, e in ipairs(l) do
            if e.a ~= A.api then why = (e.a > A.api and "placer eski" or "GitHub'daki " .. fn .. " eski")
            else
                local f, er = loadstring(e.s, "=" .. fn)
                local ok, r
                if f then ok, r = pcall(f, A); er = r end
                if f and ok and r == true then
                    m.ok = true; m.v = e.v
                    if e.src == "internet" then pcall(function()
                        local old = isfile(fn) and readfile(fn)
                        if old ~= e.s then if old and surum(ad, old) then writefile("SPRB_" .. ad .. "_onceki.lua", old) end writefile(fn, e.s) end
                    end) end
                    log(string.format("PARCA | %s hazir | surum %d, %s, %.1f sn", fn, e.v, e.src, os.clock() - t0)) break
                end
                why = "acilmadi: " .. tostring(er); log("PARCA HATASI | " .. fn .. " (" .. e.src .. "): " .. tostring(er))
            end
        end
        m.bekle = nil
        if not m.ok then
            log("PARCA | " .. fn .. " alinamadi: " .. tostring(why))
            notify(fn .. L(" al\u{0131}namad\u{0131}: ", " not loaded: ", " no cargado: ") .. tostring(why))
        end
        draw()
        return m.ok == true
    end
end)()
-- ===== DIL DEGISTIR: TR dugmesi TR -> EN -> ES; butun yazilar aninda cevrilir (script yeniden acilmaz) =====
;(function()
    local IX, NX = {tr = 1, en = 2, es = 3}, {tr = "en", en = "es", es = "tr"}
    local ex, cur, sub, pat, out, nout, built = {}, {}, {}, {}, {}, 0, -1
    local function esc(s) return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")) end
    local function build()
        local t = IX[GENV.SPRB_LANG] or 1
        ex, cur, sub, pat, out, nout, built = {}, {}, {}, {}, {}, 0, GENV.SPRB_LN
        local function add(e, only)
            local d = e[t]
            if type(d) ~= "string" then return end
            cur[d] = true
            for i = 1, 3 do local s = e[i]; if i ~= t and type(s) == "string" and s ~= d and s ~= "" then
                if s:find("%%[%d%.]*[dsfg]") then
                    local p, k = esc(s):gsub("%%%%[%d%%%.]*[dsfg]", "(.-)")
                    pat[#pat + 1] = {"^" .. p .. "$", d, k}
                else
                    if not ex[s] then ex[s] = d end
                    if not only and #s >= 4 then sub[#sub + 1] = {s, d} end
                end
            end end
        end
        for _, e in pairs(GENV.SPRB_LTAB) do add(e) end
        for _, e in ipairs(GENV.SPRB_LREG) do add(e) end
        for _, e in pairs(GENV.SPRB_MAT) do add(e, true) end
        table.sort(sub, function(a, b) if #a[1] ~= #b[1] then return #a[1] > #b[1] end return a[1] < b[1] end)
    end
    local function edge(x, i) local b = x:byte(i); return not b or not (b >= 128 or (b >= 48 and b <= 57) or (b >= 65 and b <= 90) or (b >= 97 and b <= 122)) end
    local function conv(x)
        if cur[x] then return x end
        if ex[x] then return ex[x] end
        for _, p in ipairs(pat) do
            local c = {x:match(p[1])}
            if #c == p[3] and c[1] then
                local i = 0
                return (p[2]:gsub("%%[%d%.]*[dsfg]", function() i = i + 1; return ex[c[i]] or c[i] or "" end):gsub("%%%%", "%%"))
            end
        end
        local keep, n = {}, 0
        for _, e in ipairs(sub) do
            local from = 1
            while true do
                local a, b = x:find(e[1], from, true)
                if not a then break end
                if (edge(e[1], 1) or edge(x, a - 1)) and (edge(e[1], #e[1]) or edge(x, b + 1)) then
                    n = n + 1; keep[n] = e[2]
                    local tag = "\1" .. n .. "\2"
                    x = x:sub(1, a - 1) .. tag .. x:sub(b + 1); from = a + #tag
                else from = b + 1 end
            end
        end
        x = x:gsub("\1(%d+)\2", function(k) return keep[tonumber(k)] end)
        local h, tl = x:match("^(.*: )([^:]-)$")   -- "Hassas: NO" gibi kisa kuyruklar
        if tl and ex[tl] and not cur[tl] then x = h .. ex[tl] end
        return x
    end
    local function tr(x)
        if x == "" then return x end
        if built ~= GENV.SPRB_LN then build() end
        local r = out[x]
        if not r then
            if nout > 3000 then out, nout = {}, 0 end
            r = conv(x); out[x] = r; nout = nout + 1
        end
        return r
    end
    GENV.SPRB_TRX = tr
    local last, hooked, any = setmetatable({}, {__mode = "k"}), setmetatable({}, {__mode = "k"}), false
    local function fix(o)
        local x = o.Text
        if last[o] == x then return end
        local y = tr(x); last[o] = y
        if y ~= x then o.Text = y end
    end
    local function hook(o)
        if hooked[o] or not (o:IsA("TextLabel") or o:IsA("TextButton")) then return end
        hooked[o] = true
        o:GetPropertyChangedSignal("Text"):Connect(function() pcall(fix, o) end)
        pcall(fix, o)
    end
    GENV.SPRB_LHOOK = function()
        if not any then any = true; table.insert(conns, gui.DescendantAdded:Connect(function(o) task.defer(function() pcall(hook, o) end) end)) end
        for _, o in ipairs(gui:GetDescendants()) do if hooked[o] then pcall(fix, o) else pcall(hook, o) end end
    end
    GENV.SPRB_SETLANG = function(l)
        l = l or NX[GENV.SPRB_LANG] or "tr"
        GENV.SPRB_LANG = l
        pcall(function() writefile("SPRB_Placer_lang.txt", l) end)
        pcall(function() writefile("BYS_dil.json", '{"lang":"' .. l .. '"}') end)
        build(); last = setmetatable({}, {__mode = "k"})
        for _, f in ipairs({GENV.SPRB_SUR and GENV.SPRB_SUR.draw or false, GENV.SPRB_SPDREF or false, GENV.SPRB_BATCHREF or false, GENV.SPRB_BOXREF or false}) do if f then pcall(f) end end
        if GENV.SPRB_PKT and GENV.SPRB_PKT.state then pcall(GENV.SPRB_PKT.state) end
        GENV.SPRB_LHOOK()
        log("DIL | " .. l)
        notify(({tr = "Dil: T\u{00FC}rk\u{00E7}e", en = "Language: English", es = "Idioma: Espa\u{00F1}ol"})[l])
    end
end)()

-- ===== HAZIR YAPI PAKETI: SURUS (kur / kur ve sur) + ARSA DISI (yer sec / ayni yere kur). Liste internetten okunur (sadece veri); son liste bilgisayarda saklanir =====
;(function()
    local page, page4 = frame:FindFirstChild("Page2"), frame:FindFirstChild("Page4")
    local list = page and page:FindFirstChildOfClass("ScrollingFrame")
    if not (list and page4) then return end
    local L, HS, UIS = GENV.SPRB_L, game:GetService("HttpService"), game:GetService("UserInputService")
    local URL0 = "https://raw.githubusercontent.com/lool128/Boat-For-Treasure/refs/heads/main/build.%20jon"
    local FC, FU, FY = "SPRB_Placer_yapilar.json", "SPRB_Placer_link.txt", "SPRB_Placer_yapiyer.json"
    local KOK = "https://raw.githubusercontent.com/lool128/Boat-For-Treasure/refs/heads/main/"
    local FL = "SPRB_Placer_liste.json"
    local K = {src = "", yer = {}, live = {}}
    local SR = GENV.SPRB_SUR
    GENV.SPRB_PKT = K
    local FS = "SPRB_Labirent_son.json"
    K.sd = {}   -- uretilen labirent: [ad] = {tohum, {bulmacalar}}
    pcall(function() if isfile(FS) then local d = HS:JSONDecode(readfile(FS)); if type(d) == "table" then K.sd = d end end end)
    local function num(x, a, b) return type(x) == "number" and x == x and x >= a and x <= b end
    local function TX(x) return GENV.SPRB_LANG ~= "tr" and GENV.SPRB_TRX and GENV.SPRB_TRX(x) or x end   -- yapi adi secili dilde (icerde ve logda Turkce kalir)
    local function adKay(d)   -- listedeki yabanci adlar sozluge girer
        for _, y in ipairs(d.yapilar) do if type(y) == "table" and type(y.baslik) == "string" and type(y.en) == "string" and #y.en <= 40 then L(y.baslik:sub(1, 40), y.en, type(y.es) == "string" and #y.es <= 40 and y.es or y.en) end end
    end
    -- gelen veri denetimi: bicimi bozuk ya da asiri buyuk yapi alinmaz
    local function check(txt, tek)   -- tek: tek yapinin dosyasi
        if type(txt) ~= "string" or #txt < 20 then return nil, "bos" end
        if #txt > 8e6 then return nil, "cok buyuk" end
        local ok, d = pcall(function() return HS:JSONDecode(txt) end)
        if not ok or type(d) ~= "table" or d.format ~= "SPRB_PAKET_v1" or type(d.yapilar) ~= "table" then return nil, "liste bicimi yanlis" end
        local out, tot, bad, seen = {}, 0, 0, {}
        do   -- kule parkuru listede yoksa eklenir (GitHub listesini degistirmek gerekmez)
            local v = false; for _, y in ipairs(d.yapilar) do if type(y) == "table" and y.uret == "t6" then v = true end end
            if not v and not tek and #d.yapilar > 0 then for _, e in ipairs({{"t6", "KOLAY"}, {"t10", "NORMAL"}, {"t20", "DEVASA"}}) do d.yapilar[#d.yapilar + 1] = {ad = "kule_" .. e[1], baslik = "Kule parkuru", tip = "disari", grup = "Kule parkuru", hal = e[2], uret = e[1]} end end
        end
        for i, y in ipairs(d.yapilar) do
            local gen = type(y) == "table" and type(y.ad) == "string" and #y.ad <= 40 and y.ad:match("^[%w_%-]+$") and not seen[y.ad] and (y.uret == "b" or y.uret == "d" or y.uret == "k" or y.uret == "t6" or y.uret == "t10" or y.uret == "t20") and y.uret
            if gen then   -- bloklari her kurulumda yeniden uretilir
                seen[y.ad] = true
                for t = 1, 2 do out[#out + 1] = {ad = t == 1 and y.ad or y.ad .. "_t0", baslik = type(y.baslik) == "string" and y.baslik:sub(1, 40) or y.ad, tip = "disari", blocks = {}, gen = gen, har = {}, tuz = t == 1, grup = type(y.grup) == "string" and y.grup:sub(1, 30) or nil, hal = type(y.hal) == "string" and y.hal:sub(1, 20) or nil} end
            else
            local good = i <= 200 and type(y) == "table" and type(y.ad) == "string" and #y.ad <= 40 and y.ad:match("^[%w_%-]+$") and not seen[y.ad] and type(y.blocks) == "table" and #y.blocks > 0 and #y.blocks <= 6000
            if good then
                for _, b in ipairs(y.blocks) do
                    if type(b) == "table" and type(b.lcf) == "table" and #b.lcf == 3 then for k, v in ipairs({1, 0, 0, 0, 1, 0, 0, 0, 1}) do b.lcf[3 + k] = v end end
                    local g = type(b) == "table" and type(b.n) == "string" and #b.n <= 40 and b.n:match("^[%w_]+$") and type(b.lcf) == "table" and #b.lcf == 12 and type(b.s) == "table" and #b.s == 3 and type(b.c) == "table" and #b.c == 3
                    if g then
                        for k = 1, 12 do if not num(b.lcf[k], k <= 3 and -5000 or -1.01, k <= 3 and 5000 or 1.01) then g = false end end
                        for k = 1, 3 do if not num(b.s[k], 0.05, 2048) or not num(b.c[k], 0, 255) then g = false end end
                    end
                    if g then for k = 4, 10, 3 do local n = b.lcf[k] ^ 2 + b.lcf[k + 1] ^ 2 + b.lcf[k + 2] ^ 2; if n < 0.9 or n > 1.1 then g = false end end end
                    if not g then good = false break end
                end
            end
            local kn, gir
            if good and type(y.har) == "table" and #y.har >= 1 and #y.har <= 400 then
                kn = {}
                local function v3(t, m) return type(t) == "table" and #t == 3 and num(t[1], -m, m) and num(t[2], -m, m) and num(t[3], -m, m) end
                for k, h in ipairs(y.har) do
                    local ok = type(h) == "table" and v3(h.p, 5000) and v3(h.a, 1.01) and math.abs(h.a[1]) + math.abs(h.a[2]) + math.abs(h.a[3]) > 0.5 and (h.e == nil or v3(h.e, 500))
                    for _, n in ipairs({"w", "g", "b", "s", "f", "fe", "c", "r", "q"}) do if ok and h[n] ~= nil and not num(h[n], -3000, 3000) then ok = false end end
                    if ok and h.s and h.s < 0.05 then ok = false end
                    if ok and h.k ~= nil then
                        ok = type(h.k) == "table" and #h.k >= 2 and #h.k <= 40
                        for i, q in ipairs(ok and h.k or {}) do if not (type(q) == "table" and #q == 5 and num(q[1], 0, 600) and num(q[2], -900, 900) and num(q[3], -900, 900) and num(q[4], -900, 900) and num(q[5], -7200, 7200)) or (i > 1 and q[1] < h.k[i - 1][1]) then ok = false break end end
                        if ok and h.k[#h.k][1] < 0.1 then ok = false end
                    end
                    if ok and h.z ~= nil then ok = type(h.z) == "table" and #h.z == 6 and h.k ~= nil; for _, q in ipairs(ok and h.z or {}) do if not num(q, -5000, 5000) then ok = false end end end
                    if not ok then kn = nil break end
                    kn[k] = h
                end
            end
            if good and type(y.gir) == "table" and #y.gir == 3 and num(y.gir[1], -5000, 5000) and num(y.gir[2], -5000, 5000) and num(y.gir[3], -5000, 5000) then gir = y.gir end
            tot = tot + (good and #y.blocks or 0)
            if good and tot <= 60000 then
                seen[y.ad] = true
                local yr = type(y.yer) == "table" and #y.yer == 12 and y.yer or nil
                if yr then for k = 1, 12 do if not num(yr[k], -30000, 30000) then yr = nil break end end end
                local tzl, bl = false, y.blocks
                for _, b in ipairs(bl) do if b.tz then tzl = true break end end
                local function put(ad, no, tuz)
                    local l = bl; if no then l = {}; for _, b in ipairs(bl) do if b.tz ~= no then l[#l + 1] = b end end end
                    out[#out + 1] = {ad = ad, baslik = type(y.baslik) == "string" and y.baslik:sub(1, 40) or y.ad, tip = y.tip == "disari" and "disari" or "surus", blocks = l, yer = yr, har = kn, gir = gir, tuz = tuz, grup = type(y.grup) == "string" and y.grup:sub(1, 30) or nil, hal = type(y.hal) == "string" and y.hal:sub(1, 20) or nil}
                end
                if tzl then put(y.ad, 2, true); put(y.ad .. "_t0", 1, false) else put(y.ad) end
            else bad = bad + 1 end
            end
        end
        if #out == 0 then return nil, "gecerli yapi yok" end
        return {l = out, surum = tonumber(d.surum) or 0, bad = bad}
    end
    -- KUCUK LISTE: sadece isimler ve sayilar. Bloklar tiklayinca iner
    local URET = {b = true, d = true, k = true, t6 = true, t10 = true, t20 = true}
    local function checkL(txt)
        if type(txt) ~= "string" or #txt < 20 or #txt > 1e6 then return nil, "liste bos" end
        local ok, d = pcall(function() return HS:JSONDecode(txt) end)
        if not ok or type(d) ~= "table" or d.format ~= "SPRB_LISTE_v1" or type(d.yapilar) ~= "table" then return nil, "liste bicimi yanlis" end
        local out, seen, bad = {}, {}, 0
        if type(d.parca) == "table" then
            local r = {}; for k, e in pairs(d.parca) do if type(k) == "string" and k:match("^%a%w*$") and type(e) == "table" and num(e.v, 1, 1e6) and type(e.f) == "string" and #e.f <= 60 and e.f:match("^parcalar/SPRB_%w+%.lua$") then r[k] = {v = e.v, f = e.f} end end
            GENV.SPRB_PRC = r
        end
        adKay(d)
        for i, y in ipairs(d.yapilar) do
            local iyi = i <= 400 and type(y) == "table" and type(y.ad) == "string" and #y.ad <= 40 and y.ad:match("^[%w_%-]+$") and not seen[y.ad]
            local md = iyi and type(y.mod) == "string" and y.mod:match("^%a%w*$") and #y.mod <= 20 and y.mod or nil
            local gen = iyi and type(y.uret) == "string" and (URET[y.uret] or (md and y.uret:match("^[%w_]+$") and #y.uret <= 20)) and y.uret or nil
            if iyi and (gen or num(y.n, 1, 6000)) then
                seen[y.ad] = true
                local yr = type(y.yer) == "table" and #y.yer == 12 and y.yer or nil
                if yr then for k = 1, 12 do if not num(yr[k], -30000, 30000) then yr = nil break end end end
                local kb, kg = y.k, y.g   -- kutu boyu, giris (alt ortaya gore)
                if not (type(kb) == "table" and #kb == 3 and num(kb[1], 0.1, 5000) and num(kb[2], 0.1, 5000) and num(kb[3], 0.1, 5000)) then kb = nil end
                if not (type(kg) == "table" and #kg == 3 and num(kg[1], -5000, 5000) and num(kg[2], -5000, 5000) and num(kg[3], -5000, 5000)) then kg = nil end
                local function put(ad, tuz)
                    out[#out + 1] = {ad = ad, kok = y.ad, baslik = type(y.baslik) == "string" and y.baslik:sub(1, 40) or y.ad, tip = y.tip == "disari" and "disari" or "surus", blocks = {}, gen = gen, mod = md, uz = not gen or nil, v = num(y.v, 0, 1e6) and y.v or 1, nb = num(y.n, 1, 1e5) and y.n or nil, kb = kb and Vector3.new(kb[1], kb[2], kb[3]), kg = kg and Vector3.new(kg[1], kg[2], kg[3]), har = (gen or num(y.h, 1, 2000)) and {} or nil, yer = yr, tuz = tuz, grup = type(y.grup) == "string" and y.grup:sub(1, 30) or nil, hal = type(y.hal) == "string" and y.hal:sub(1, 20) or nil}
                end
                if y.tuz == true or (gen and not md) then put(y.ad, true); put(y.ad .. "_t0", false) else put(y.ad) end
            else bad = bad + 1 end
        end
        if #out == 0 then return nil, "listede gecerli yapi yok" end
        return {l = out, surum = tonumber(d.surum) or 0, bad = bad}
    end
    -- yapinin bloklarini getir: bilgisayardaki ayni surum varsa o, yoksa internet
    K.indir = function(y)
        if #y.blocks > 0 or not y.uz then return true end
        local fn = "SPRB_hy_" .. y.kok .. ".json"
        local function al(txt, src)
            local p, w = check(txt, true); if not p then return nil, w end
            if src == "dosya" and p.surum ~= y.v then return nil, "eski" end
            for _, o in ipairs(p.l) do if o.ad == y.ad then
                y.blocks, y.har, y.gir, y.yer, y.rel = o.blocks, o.har, o.gir, y.yer or o.yer, nil
                log(string.format("YAPI | %s indi (%s, surum %d) | %d blok", y.ad, src, p.surum, #y.blocks)); return true
            end end
            return nil, "dosyada bu yapi yok"
        end
        local ok; pcall(function() if isfile(fn) then ok = al(readfile(fn), "dosya") end end)
        if ok then return true end
        local t0, txt, why = os.clock(), nil, nil
        for _ = 1, 2 do txt, why = SR.get(KOK .. "yapilar/" .. y.kok .. ".json"); if txt then break end task.wait(0.5) end
        if txt then ok, why = al(txt, "internet") end
        if ok then pcall(function() writefile(fn, txt) end); log(string.format("YAPI | %s %.1f sn", fn, os.clock() - t0)); return true end
        -- internet yok: bilgisayardaki eski surum da olur; o da yoksa eski buyuk liste
        pcall(function() if isfile(fn) then ok = al(readfile(fn), "eski dosya") end end); if ok then return true end
        pcall(function() if isfile(FC) then ok = al(readfile(FC), "eski liste") end end); if ok then return true end
        log("YAPI | " .. y.ad .. " alinamadi: " .. tostring(why)); notify(y.baslik .. L(" indirilemedi: ", " not downloaded: ", " no descargado: ") .. tostring(why))
        return false
    end
    local function link() local u; pcall(function() if isfile(FU) then u = readfile(FU):match("^%s*(https://%S+)") end end) return u or URL0 end
    local get = SR.get
    local draw, parkT, handT
    local function use(p, src)
        for _, o in ipairs(K.p and K.p.l or {}) do if #o.blocks > 0 and (o.gen or K.live[o.ad] or o.uz) then for _, y in ipairs(p.l) do if y.ad == o.ad and y.gen == o.gen and (o.gen or K.live[o.ad] or (y.uz and y.v == o.v)) then for _, k in ipairs({"blocks", "har", "gir", "oyun", "rel", "box", "org", "sd"}) do y[k] = o[k] end end end end end
        K.p = p; K.src = src; if draw then draw() end
    end
    do
        local c; pcall(function() if isfile(FL) and not isfile(FU) then c = checkL(readfile(FL)) end end)
        if not c then pcall(function() if isfile(FC) then c = check(readfile(FC)) end end) end
        use(c or {l = {}, surum = 0, bad = 0}, c and "kay\u{0131}tl\u{0131}" or "bo\u{015F}")
        pcall(function() if isfile(FY) then local d = HS:JSONDecode(readfile(FY)); if type(d) == "table" then for k, v in pairs(d) do if type(v) == "table" and #v == 12 then K.yer[k] = v end end end end end)
    end
    K.refresh = function(quiet)
        if K.busy then return end
        K.busy = true; if draw then draw() end
        local fin, txt, why = false, nil, nil
        local yeni, p, w = false, nil, nil
        local ozel = false; pcall(function() ozel = isfile(FU) end)
        if not ozel then   -- once kucuk liste
            task.spawn(function() txt, why = get(KOK .. "SPRB_liste.json"); fin = true end)
            waitFor(function() return fin end, 10)
            if txt then p, w = checkL(txt) else w = why or "10 sn cevap yok" end
            yeni = p ~= nil
            if not p then log("YAPI LISTESI | kucuk liste alinamadi (" .. tostring(w) .. "), eski listeye bakiliyor"); fin, txt, why = false, nil, nil end
        end
        if not p then
            task.spawn(function() txt, why = get(link()); fin = true end)
            waitFor(function() return fin end, 15)
            w = why or "15 sn cevap yok"
            if txt then p, w = check(txt) end
        end
        K.busy = nil
        if p and p.surum < K.p.surum then
            log(string.format("YAPI LISTESI | internetteki liste eski (surum %d < %d), alinmadi", p.surum, K.p.surum))
            if draw then draw() end
            if not quiet then notify(L("\u{0130}nternetteki liste eski, eldeki kullan\u{0131}l\u{0131}yor", "Online list is older, keeping current", "La lista online es m\u{00E1}s vieja")) end
            return
        end
        if p then
            pcall(function() writefile(yeni and FL or FC, txt) end)
            use(p, "internet")
            log(string.format("YAPI LISTESI | %s internetten %d yapi (surum %d)%s", yeni and "kucuk liste," or "eski liste,", #p.l, p.surum, p.bad > 0 and ", bozuk " .. p.bad .. " yapi alinmadi" or ""))
            if not quiet then notify(L("Liste yenilendi: ", "List updated: ", "Lista: ") .. #p.l) end
        else
            log("YAPI LISTESI | internetten alinamadi: " .. tostring(w) .. " -> " .. K.src .. " liste")
            if draw then draw() end
            if #K.p.l == 0 then notify(L("Yap\u{0131} listesi al\u{0131}namad\u{0131}: ", "Could not get the build list: ", "Sin lista: ") .. tostring(w))
            elseif not quiet then notify(L("Liste yenilenemedi, kay\u{0131}tl\u{0131} liste kullan\u{0131}l\u{0131}yor", "Could not update, using saved list", "Sin conexi\u{00F3}n, lista guardada")) end
        end
    end
    -- yapinin kutusu (kayit eksenlerinde): alt orta nokta kurma noktasi olur
    local function frameOf(y)
        if y.rel then return end
        local a, b = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
        for _, e in ipairs(y.blocks) do
            local m, s = e.lcf, e.s
            local h = Vector3.new((math.abs(m[4]) * s[1] + math.abs(m[5]) * s[2] + math.abs(m[6]) * s[3]) / 2, (math.abs(m[7]) * s[1] + math.abs(m[8]) * s[2] + math.abs(m[9]) * s[3]) / 2, (math.abs(m[10]) * s[1] + math.abs(m[11]) * s[2] + math.abs(m[12]) * s[3]) / 2)
            local p = Vector3.new(m[1], m[2], m[3])
            local u, w = p - h, p + h
            a = Vector3.new(math.min(a.X, u.X), math.min(a.Y, u.Y), math.min(a.Z, u.Z)); b = Vector3.new(math.max(b.X, w.X), math.max(b.Y, w.Y), math.max(b.Z, w.Z))
        end
        y.box = b - a
        y.org = Vector3.new((a.X + b.X) / 2, a.Y, (a.Z + b.Z) / 2)
        y.rel = {}
        for i, e in ipairs(y.blocks) do y.rel[i] = CFrame.new(Vector3.new(0, 0, 0) - y.org) * CFrame.new(unpack(e.lcf)) end
    end
    local function unknown(y)
        local bp = RepS:FindFirstChild("BuildingParts")
        for _, e in ipairs(y.blocks) do if not (bp and bp:FindFirstChild(e.n)) then return e.n end end
    end
    local function col(e) return Color3.fromRGB(e.c[1], e.c[2], e.c[3]) end
    -- kurulan bloklar: live[ad] = {c = {sira -> model}, jobs, base}. Isaret blokta da durur: script yeniden acilinca taninir
    K.lost = function(y)   -- tamirde yenisi konmus bloklari yerinden tani
        local v = K.live[y.ad]; if not (v and v.base) then return end
        local miss, n = {}, 0
        for i in ipairs(y.blocks) do local m = v.c[i]; if not (m and m.Parent) then miss[i] = (v.base * y.rel[i]).Position; n = n + 1 end end
        if n == 0 or n > 600 then return end
        local has = {}; for _, m in pairs(v.c) do has[m] = true end
        for _, m in ipairs(infBlocks():GetChildren()) do if not has[m] and not m:GetAttribute("SPRBYapi") then local pp = m:FindFirstChild("PPart"); if pp then
            for i, p in pairs(miss) do if y.blocks[i].n == m.Name and (pp.Position - p).Magnitude < 0.2 then v.c[i] = m; pcall(function() m:SetAttribute("SPRBYapi", y.ad .. ":" .. i) end); miss[i] = nil break end end
        end end end
    end
    local function mark(y, i, m) K.live[y.ad].c[i] = m; pcall(function() m:SetAttribute("SPRBYapi", y.ad .. ":" .. i) end) end
    local function aliveOf(y)
        local v, l = K.live[y.ad], {}
        if not v then return l, 0 end
        for i, j in pairs(v.jobs or {}) do local m = j.carrier or j._mdl; if j._ud and m then if m.Parent then mark(y, i, m) end v.jobs[i] = nil end end
        for i, m in pairs(v.c) do if m.Parent and m:FindFirstChild("PPart") then l[#l + 1] = m else v.c[i] = nil end end
        if #l == 0 and not (v.jobs and next(v.jobs)) then K.live[y.ad] = nil end
        return l, #l
    end
    local function building(y) local v = K.live[y.ad]; return v and v.st and not v.st.said and GENV.SPRB_RECST == v.st and (busy or #queue > 0) end
    -- surus yapilari secili bloktan kurulur; map'ler kendi malzemesiyle
    local function matOf(y) if y.tip == "surus" and isRegularBlock(blockName) and blockName ~= "BalloonBlock" then return blockName end end
    K.moving = function(y) return SR.mv and SR.mv.ad == y.ad end
    K.motion = function(y)   -- HAREKET: ac / kapa
        if K.hm then return end
        K.hm = true; if K.state then K.state() end
        local okm, em = pcall(function()
            if K.moving(y) then SR.mvPause() return end
            if not GENV.SPRB_HRK() then return end
            local l, n = aliveOf(y); local v = K.live[y.ad]
            if n == 0 or not (v and v.base) then notify(L("\u{00D6}nce map'i kur", "Build the map first", "Construye el mapa primero")) return end
            waitFor(function() return not GENV.SPRB_FIN end, 90)
            if building(y) then notify(L("Kurulum bitsin", "Wait for the build", "Espera")) return end
            if SR.mv then SR.mvStop() end
            frameOf(y); K.lost(y)
            K.fixp(y)
            local its, var = {}, {}
            for _, l in ipairs({v.S and v.its or {}, v.its2 or {}}) do   -- arsada bekleyenler
                for _, it in ipairs(l) do local k = false; for _, m in ipairs(it.ms) do if m.Parent then k = true end end; if k then its[#its + 1] = it; var[it.k] = true end end
            end
            for k in ipairs(y.har) do if not var[k] then local it = K.parca(y, v, k); if #it.ms > 0 then its[#its + 1] = it end end end
            local S0 = v.S; v.S = nil; v.its = nil; v.its2 = nil
            SR.mvStart(y.ad, y.baslik, its, {oyun = y.oyun, W = y.oyun and v.base * CFrame.new(-y.org), S = S0, c = v.c})
        end)
        if not okm then log("HAREKET HATASI: " .. tostring(em)) end
        K.hm = nil; if K.state then K.state() end
    end
    K.fixp = function(y)   -- sahte duvar / zemin: carpisma kapali; gorunmez: saydam
        local v = K.live[y.ad]; if not v then return end
        local c, t = {}, {}
        for i, m in pairs(v.c) do local b = y.blocks[i]; local pp = m.Parent and m:FindFirstChild("PPart"); if b and pp then
            if b.cc == 0 and pp.CanCollide then c[#c + 1] = m end
            if b.tr and pp.Transparency < 0.95 then t[#t + 1] = m end
        end end
        if #c + #t == 0 then return end
        local own = not busy; if own then GENV.SPRB_TOOLUP() end
        if #c > 0 then SR.props(c, "Collision") end
        if #t > 0 then SR.props(t, "Transparency", "100") end
        waitFor(function() for _, m in ipairs(c) do if m.Parent and m.PPart.CanCollide then return false end end return true end, 4)
        local k = 0; for _, m in ipairs(c) do if m.Parent and not m.PPart.CanCollide then k = k + 1 end end
        log(string.format("HAZIR YAPI | %s | icinden gecilen %d/%d, gorunmez istegi %d", y.baslik, k, #c, #t))
    end
    K.after = function(y)
        local v = K.live[y.ad]; local st = v and v.st
        task.wait(0.2)
        while gui.Parent and K.live[y.ad] == v and v.st == st and (building(y) or busy or (GENV.SPRB_FIN and os.clock() - GENV.SPRB_FIN < 120)) do task.wait(0.3) end
        if K.live[y.ad] ~= v or v.st ~= st or not gui.Parent then return end
        task.wait(0.3)
        aliveOf(y); K.lost(y)
        local _, n = aliveOf(y)
        if v.ert and not GENV.SPRB_HALT then   -- duvarlar bitti: simdi hareketli parcalar (malzeme bos)
            v.ert = nil; K.mk = y.ad; if K.state then K.state() end
            local ok, r = pcall(K.sahne, y, v.base); K.mk = nil
            if not ok then log("HAZIR YAPI HATA (gec sahne): " .. tostring(r)); r = nil end
            v = K.live[y.ad] or v
            if r == nil then   -- arsada kurulamadi: kuyrukla
                local o, k = {}, 0
                for i, b in ipairs(y.blocks) do if b.k and not (v.c[i] and v.c[i].Parent) then o[i] = true; k = k + 1 end end
                if k > 0 then v.st = nil; K.kuyruk(y, v.base, o, nil, true) return end
            end
            _, n = aliveOf(y)
        end
        if y.har and (v.S or v.its2) and n < #y.blocks and not GENV.SPRB_HALT then K.mk = y.ad; pcall(K.sahne, y, v.base, true); K.mk = nil; _, n = aliveOf(y) end   -- portalli parcalar
        do local a, b = 0, 0; for i, e in ipairs(y.blocks) do if e.n == "Portal" then b = b + 1; local m = K.live[y.ad] and K.live[y.ad].c[i]; if m and m.Parent then a = a + 1 end end end; if b > 0 then log(string.format("HAZIR YAPI | %s | portal %d/%d", y.baslik, a, b)) end end
        if n < #y.blocks then log(string.format("HAZIR YAPI | %s | %d blok eksik", y.baslik, #y.blocks - n)) end
        if GENV.SPRB_ENV then pcall(GENV.SPRB_ENV.denet, y) end
        if n == 0 then return end
        if GENV.SPRB_HALT and n < #y.blocks then notify(L("Durduruldu. Devam i\u{00E7}in AYNI YERE KUR", "Stopped. Press BUILD AT SAME SPOT to go on", "Detenido. Pulsa MISMO LUGAR")) return end   -- yarim labirentte tuzak calismasin
        if y.har and #y.har > 0 and not K.moving(y) then K.motion(y) else local h = handT(); K.fixp(y); parkT(h) end
    end
    local function unk_(y) local bp = RepS:FindFirstChild("BuildingParts"); for _, e in ipairs(y.blocks) do if not (bp and bp:FindFirstChild(e.n)) then notify(L("Oyunda olmayan blok: ", "Unknown block: ", "Bloque desconocido: ") .. e.n) return true end end end
    K.malz = function(r)   -- MALZEME: oyunda olmayan ya da elinde az olan malzeme titanyuma doner (blok sayisi ve yeri ayni kalir)
            local bp = RepS:FindFirstChild("BuildingParts"); local el, al, deg = {}, {}, 0
            for _, b in ipairs(r.blocks) do if b.n ~= "TitaniumBlock" and b.n ~= "NeonBlock" and b.n ~= "Portal" then
                local n = b.n
                if el[n] == nil then el[n] = bp and bp:FindFirstChild(n) and (tonumber(ownedOf(n)) or 0) or 0; al[n] = {0, 0} end
                local v = math.ceil(b.s[1] * b.s[2] * b.s[3] / 8)
                if v > el[n] * (b.k and 0.01 or 0.2) then b.n = "TitaniumBlock"; al[n][2] = al[n][2] + 1 else al[n][1] = al[n][1] + 1 end
            end end
            do
                local mx, gr = math.max(4, math.floor(#r.blocks / 480)), {}
                for _, b in ipairs(r.blocks) do if el[b.n] and not b.k then gr[b.n] = gr[b.n] or {}; table.insert(gr[b.n], {b, math.ceil(b.s[1] * b.s[2] * b.s[3] / 8)}) end end
                for n, l in pairs(gr) do
                    for i, e in ipairs(l) do e[3] = i end
                    table.sort(l, function(a, b) if a[2] ~= b[2] then return a[2] < b[2] end return a[3] < b[3] end)
                    local top = 0; for _, e in ipairs(l) do top = top + e[2]; if top > el[n] * mx then e[1].n = "TitaniumBlock"; al[n][2] = al[n][2] + 1; al[n][1] = al[n][1] - 1 end end
                end
            end
            local t = {}; for n, e in pairs(al) do t[#t + 1] = string.format("%s elde %d: %d kullanildi, %d titanyum oldu", n, el[n], e[1], e[2]) end
            table.sort(t); if #t > 0 then log("LABIRENT | malzeme: " .. table.concat(t, " | ")) end
        end
    -- uretilen labirent: kod iner; tohum verilmezse yeni yol + bir oncekinden farkli 3 bulmaca
    K.uret = function(y, sd)
        if not y.gen then return K.indir(y) and not unk_(y) end
        if y.mod then SR.onc(y.mod); if not GENV.SPRB_HRK() then return false end elseif not GENV.SPRB_NEED("Labirent") then return false end
        if y.mod then   -- kendi parcasi olan yapi (satranc, lunapark ...)
            if not GENV.SPRB_NEED(y.mod) then return false end
            local f = SR.uretici and SR.uretici[y.gen]; if not f then log("YAPI | uretici yok: " .. y.gen) return false end
            local t0, t = os.clock(), type(sd) == "table" and sd[1] or math.random(1, 1000000000)
            SR.yav = true; local ok, r = pcall(f, t, {tuz = y.tuz ~= false}); SR.yav = nil
            if not ok or not r then log("YAPI | uretilemedi: " .. tostring(r)); notify(L("\u{00DC}retilemedi, tekrar dene", "Could not generate, try again", "No se pudo generar")) return false end
            K.malz(r)
            y.blocks, y.har, y.gir, y.oyun, y.rel, y.sd = r.blocks, r.har, r.gir, r.oyun, nil, {t}
            log(string.format("YAPI | %s | tohum %d | %d blok, %d hareketli parca | %.2f sn", y.ad, t, #y.blocks, #y.har, os.clock() - t0))
            return true
        end
        if not sd then
            local t = math.random(1, 1000000000)
            sd = {t, SR.labSec(K.sd._son, t), (GENV.SPRB_SADE and "S" or "K") .. (GENV.SPRB_TAVSIZ and "A" or "")}
        end
        local t0 = os.clock()
        local ok, r = pcall(SR.labUret, y.gen, y.tuz ~= false, sd[1], sd[2], sd[3])
        if not ok or not r then log("LABIRENT | uretilemedi: " .. tostring(r)); notify(L("Labirent \u{00FC}retilemedi, tekrar dene", "Could not generate, try again", "No se pudo generar")) return false end
        K.malz(r)
        y.blocks, y.har, y.gir, y.oyun, y.rel, y.sd = r.blocks, r.har, r.gir, r.oyun, nil, sd
        log(string.format("LABIRENT | %s | tohum %d | bulmacalar %s | gorunus %s | %d blok, %d hareketli parca | %.2f sn", y.ad, sd[1], table.concat(sd[2], ", "), (sd[3]:sub(1, 1) == "K" and "KALITELI" or "SADE") .. (sd[3]:find("A") and ", tavansiz" or ", tavanli"), #y.blocks, #y.har, os.clock() - t0))
        return true
    end
    -- arsada dogrudan kur (servosuz): l = {{i, n, l, w, s, c}}. donus: gelmeyenler
    K.direct = function(c, l)
        local bRF, sRF, cRF = rfOf("BuildingTool"), rfOf("ScalingTool"), rfOf("PaintingTool")
        if not (bRF and sRF and cRF) then return l end
        local function par(t, fn) local n = 0; for i, x in ipairs(t) do task.spawn(function() pcall(fn, x); n = n + 1 end); if i % (GENV.SPRB_SINIR and 40 or 400) == 0 then task.wait() end end waitFor(function() return n >= #t end, 12) end
        local miss = {}
        for s0 = 1, #l, 240 do
            if GENV.SPRB_HALT then break end
            local P, names, before = {}, {}, c.snap()
            for k = s0, math.min(s0 + 239, #l) do P[#P + 1] = l[k]; names[l[k].n] = true end
            GENV.SPRB_NOTE = string.format(" %d/%d", math.min(s0 + 239, #l), #l)
            local used = {}
            local function left()
                local r = {}
                for nm in pairs(names) do for _, m in ipairs(c.newOf(nm, before)) do local pp = not used[m] and m:FindFirstChild("PPart"); if pp then
                    local b, bd = nil, 0.3
                    for _, p in ipairs(P) do if not p.m and p.n == nm then local d = (pp.Position - p.w.Position).Magnitude; if d < 0.3 then d = d + (1 - pp.CFrame.LookVector:Dot(p.w.LookVector)) + (1 - pp.CFrame.UpVector:Dot(p.w.UpVector)) end; if d < bd then b, bd = p, d end end end
                    if b then b.m = m; b.pp = pp; used[m] = true end
                end end end
                for _, p in ipairs(P) do if not p.m then r[#r + 1] = p end end
                return r
            end
            local r = P
            for _ = 1, 3 do
                if #r == 0 or GENV.SPRB_HALT then break end
                ensure("BuildingTool"); par(r, function(p) bRF:InvokeServer(p.n, ownedOf(p.n), c.zone, p.l, true) end)
                waitFor(function() r = left() return #r == 0 end, 1.5)
            end
            for _, p in ipairs(r) do miss[#miss + 1] = p end
            local function small() local q = {}; for _, p in ipairs(P) do if p.m and isRegularBlock(p.n) and (p.pp.Size - p.s).Magnitude > 0.05 then q[#q + 1] = p end end return q end
            for _ = 1, 3 do
                local q = small(); if #q == 0 or GENV.SPRB_HALT then break end
                ensure("ScalingTool"); par(q, function(p) sRF:InvokeServer(p.m, p.s, p.w) end)
                waitFor(function() return #small() == 0 end, 1.5)
            end
            for _, p in ipairs(small()) do p.sm = true; miss[#miss + 1] = p end
            local pl = {}; for _, p in ipairs(P) do if p.m then pl[#pl + 1] = {p.m, p.c} end end
            if #pl > 0 then ensure("PaintingTool"); pcall(function() cRF:InvokeServer(pl) end) end
        end
        GENV.SPRB_NOTE = nil
        return miss
    end
    -- hareketli parcalar: normal bloklardan ONCE arsada (havada) kurulur, map bitince 2 servoyla dogrudan yerine gider. donus: kurulan gruplar
    K.parca = function(y, v, k)   -- hareketli parca: hareketi, yeri, bloklari
        local h = y.har[k]; local ms, ev = {}, {}
        for i, m in pairs(v.c) do if m.Parent and y.blocks[i] and y.blocks[i].k == k then ms[#ms + 1] = m; ev[m] = v.base * y.rel[i] end end
        return {k = k, e = h, A = v.base * CFrame.new(Vector3.new(h.p[1], h.p[2], h.p[3]) - y.org), ms = ms, ev = ev, Z = h.z and {v.base * CFrame.new(Vector3.new(h.z[1], h.z[2], h.z[3]) - y.org), Vector3.new(h.z[4], h.z[5], h.z[6]) * 0.5} or nil}
    end
    K.sahne = function(y, base, gec)
        if y.tip ~= "disari" or not y.har or #y.har == 0 then return nil end
        frameOf(y)
        local v = K.live[y.ad]; local var, it, l = {}, {}, {}
        for i, b in ipairs(y.blocks) do if b.k and v and v.c[i] and v.c[i].Parent then var[b.k] = true end end
        local need, esya, son = {}, {}, {}
        for _, b in ipairs(y.blocks) do if b.k and not isRegularBlock(b.n) then esya[b.k] = true end end
        for i, b in ipairs(y.blocks) do if b.k and y.har[b.k] and not var[b.k] and not esya[b.k] ~= not gec then son[b.k] = true end end
        for i, b in ipairs(y.blocks) do if b.k and y.har[b.k] and not var[b.k] and not son[b.k] then
            local e = it[b.k]; if not e then e = {k = b.k, b = {}}; it[b.k] = e; l[#l + 1] = e end
            e.b[#e.b + 1] = i
            local z = blockSize(b.n); need[b.n] = (need[b.n] or 0) + (isRegularBlock(b.n) and math.ceil(b.s[1] * b.s[2] * b.s[3] / (z.X * z.Y * z.Z)) or 1)
        end end
        if #l == 0 then return next(son) and son or nil end
        if not GENV.SPRB_HRK() then return nil end
        local eks = {}
        for nm, n in pairs(need) do if isRegularBlock(nm) and GENV.SPRB_Avail(nm) < n and not busy then
            local h0, a0 = handT(), GENV.SPRB_Avail(nm)
            busy = true; GENV.SPRB_NOTE = " " .. nm .. "..."
            pcall(function()
                GENV.SPRB_TOOLUP(); GENV.SPRB_ToolCycle(); waitFor(function() return GENV.SPRB_Avail(nm) >= n end, 0.6)
                local a1 = GENV.SPRB_Avail(nm)
                if a1 < n and ownedOf(nm) > 0 then GENV.SPRB_RunInf(nm, n - math.max(0, a1), "SAHNE-INF"); waitFor(function() return GENV.SPRB_Avail(nm) >= n end, 2) end
            end)
            busy = false; toolsReady = false; GENV.SPRB_NOTE = nil; parkT(h0)
            log(string.format("HAZIR YAPI | %s | %s tamamlandi: %d -> %d (gereken %d)", y.baslik, nm, a0, GENV.SPRB_Avail(nm), n))
        end end
        for nm, n in pairs(need) do local av = GENV.SPRB_Avail(nm); if av < n then
            if isRegularBlock(nm) then log(string.format("HAZIR YAPI | %s | hareketli parca icin %s yetmiyor (%d gerekli, %d var): eski yolla", y.baslik, nm, n, av)) return nil end
            eks[nm] = math.max(0, av); log(string.format("HAZIR YAPI | %s | %s: %d gerekli, %d var", y.baslik, nm, n, av))
        end end
        if not waitFor(function() return (not busy and not GENV.SPRB_FIN and not SR.run) or not gui.Parent end, 120) or not gui.Parent then return nil end
        local c = v2Ctx(); if not c then return nil end
        local h, t0 = handT(), os.clock()
        busy = true; GENV.SPRB_HALT = nil; GENV.SPRB_NOTE = " " .. TX(y.baslik) .. "..."
        local out
        local ok, e = pcall(function()
            GENV.SPRB_TOOLUP(); toolsReady = true
            local Zi = c.zone.CFrame:Inverse()
            for _, g in ipairs(l) do
                local a, b = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
                for _, i in ipairs(g.b) do
                    local w = Zi * base * y.rel[i]; local s = y.blocks[i].s; local r, u, k, p = w.RightVector, w.UpVector, w.LookVector, w.Position
                    local q = Vector3.new((math.abs(r.X) * s[1] + math.abs(u.X) * s[2] + math.abs(k.X) * s[3]) / 2, (math.abs(r.Y) * s[1] + math.abs(u.Y) * s[2] + math.abs(k.Y) * s[3]) / 2, (math.abs(r.Z) * s[1] + math.abs(u.Z) * s[2] + math.abs(k.Z) * s[3]) / 2)
                    a = Vector3.new(math.min(a.X, p.X - q.X), math.min(a.Y, p.Y - q.Y), math.min(a.Z, p.Z - q.Z)); b = Vector3.new(math.max(b.X, p.X + q.X), math.max(b.Y, p.Y + q.Y), math.max(b.Z, p.Z + q.Z))
                end
                g.lo, g.hi = a, b
            end
            SR.mvSlots(c, l, nil, gec and 9000 or 6000)   -- placer'in sahnesinden cok yukarida bekler
            local P = {}
            for _, g in ipairs(l) do for _, i in ipairs(g.b) do
                local b = y.blocks[i]; local w = base * y.rel[i] + g.sh
                P[#P + 1] = {i = i, n = b.n, w = w, l = Zi * w, s = Vector3.new(b.s[1], b.s[2], b.s[3]), c = col(b)}
            end end
            local miss = {}
            do   -- envanteri yetmeyen esya: elde kac varsa o kadar, sonra araclar birak-al, kalani
                local ilk, kal = {}, {}
                for _, p in ipairs(P) do if eks[p.n] then kal[#kal + 1] = p else ilk[#ilk + 1] = p end end
                if #ilk > 0 then for _, p in ipairs(K.direct(c, ilk)) do miss[#miss + 1] = p end end
                local bos, tur = 0, 0
                while #kal > 0 and bos < 4 and not GENV.SPRB_HALT do
                    local nm, k = kal[1].n, 0; for _, p in ipairs(kal) do if p.n == nm then k = k + 1 end end
                    if GENV.SPRB_Avail(nm) < k then GENV.SPRB_ToolCycle(); waitFor(function() return GENV.SPRB_Avail(nm) >= math.min(k, ownedOf(nm)) end, 1.5) end
                    local av, sim, son2 = GENV.SPRB_Avail(nm), {}, {}
                    for _, p in ipairs(kal) do if p.n == nm and #sim < av then sim[#sim + 1] = p else son2[#son2 + 1] = p end end
                    if #sim == 0 then bos = bos + 1 else
                        tur = tur + 1; local g0 = #sim
                        local ms2 = K.direct(c, sim)
                        if #ms2 >= g0 then bos = bos + 1 else bos = 0 end
                        for _, p in ipairs(ms2) do if p.m and p.m.Parent then ensure("DeleteTool"); GENV.SPRB_V2.delete(c, {p.m}) end p.m = nil; p.sm = nil; son2[#son2 + 1] = p end
                    end
                    kal = son2
                end
                for _, p in ipairs(kal) do miss[#miss + 1] = p end
                if next(eks) then log(string.format("HAZIR YAPI | %s | envanteri yetmeyen esya %d turda kondu, eksik %d", y.baslik, tur, #kal)) end
            end
            for _ = 1, 2 do
                if #miss == 0 or GENV.SPRB_HALT then break end
                local n0, d, ih = #miss, {}, {}
                for _, p in ipairs(miss) do if p.m then if p.m.Parent then d[#d + 1] = p.m end p.m = nil; p.pp = nil; p.sm = nil end; ih[p.n] = (ih[p.n] or 0) + (isRegularBlock(p.n) and math.ceil(p.s.X * p.s.Y * p.s.Z / 8) or 1) end
                if #d > 0 then ensure("DeleteTool"); GENV.SPRB_V2.delete(c, d) end
                GENV.SPRB_ToolCycle(); waitFor(function() for nm, k in pairs(ih) do if GENV.SPRB_Avail(nm) < k then return false end end return true end, 0.9)
                for nm, k in pairs(ih) do local a = GENV.SPRB_Avail(nm); if isRegularBlock(nm) and a < k + 8 and a >= 1 then GENV.SPRB_RunInf(nm, k + 8 - a, "SAHNE-INF"); waitFor(function() return GENV.SPRB_Avail(nm) >= k end, 1.5) end end
                miss = K.direct(c, miss)
                local ad = {}; for nm, k in pairs(ih) do ad[#ad + 1] = nm .. " " .. k end
                log(string.format("HAZIR YAPI | %s | gelmeyen %d blok yeniden istendi (%s) -> kalan %d", y.baslik, n0, table.concat(ad, ", "), #miss))
            end
            if GENV.SPRB_HALT or #miss > math.max(4, #P * 0.2) then
                local d = {}; for _, p in ipairs(P) do if p.m and p.m.Parent then d[#d + 1] = p.m end end
                if #d > 0 then ensure("DeleteTool"); GENV.SPRB_V2.delete(c, d) end
                log(string.format("HAZIR YAPI | %s | hareketli parcalar arsada kurulamadi (%d/%d gelmedi): eski yolla", y.baslik, #miss, #P)) return
            end
            v = K.live[y.ad] or {c = {}}; K.live[y.ad] = v; v.base = base; v.sh = v.sh or {}
            local bad = {}; for _, p in ipairs(miss) do if p.sm and p.m then bad[#bad + 1] = p.m; p.m = nil end end
            if #bad > 0 then ensure("DeleteTool"); GENV.SPRB_V2.delete(c, bad) end
            out = son
            for _, g in ipairs(l) do out[g.k] = true end
            for _, p in ipairs(P) do if p.m then mark(y, p.i, p.m) end end
            log(string.format("HAZIR YAPI | %s | %d hareketli parca arsada kuruldu (%d blok, gelmeyen %d) | %.1f sn", y.baslik, #l, #P - #miss, #miss, os.clock() - t0))
            -- servolari simdiden tak: map bitince hepsi birden iner
            local its = {}
            for _, g in ipairs(l) do local it = K.parca(y, v, g.k); it.stg = true; it.sh, it.lo, it.hi = g.sh, g.lo, g.hi; if #it.ms > 0 then its[#its + 1] = it end end
            GENV.SPRB_NOTE = " servo..."
            if gec or (GENV.SPRB_ServoFree()) < #its * 2 + 300 then for _, it in ipairs(its) do for _, m in ipairs(it.ms) do pcall(function() m:SetAttribute("SPRBBekle", true) end) end end end
            if gec then v.its2 = v.its2 or {}; for _, it in ipairs(its) do v.its2[#v.its2 + 1] = it end
            elseif (GENV.SPRB_ServoFree()) < #its * 2 + 300 then v.its2 = v.its2 or {}; for _, it in ipairs(its) do v.its2[#v.its2 + 1] = it end; log(string.format("HAZIR YAPI | %s | servo az (%d): %d hareketli parcanin servosu duvarlar bitince takilacak", y.baslik, (GENV.SPRB_ServoFree()), #its))
            else v.S = SR.mvHazir(c, its); v.its = its end
        end)
        if not ok then log("HAZIR YAPI HATA (sahne): " .. tostring(e)) end
        busy = false; toolsReady = false; GENV.SPRB_NOTE = nil; parkT(h)
        if GENV.SPRB_HALT then return false end
        return out
    end
    -- hareketli parcalar arsada bekler ve malzemeyi TUTAR (disari tasinan blok tutmaz). Duvarlar ayni az malzemeyi istiyorsa parcalar en sona kalir
    local function ertele(y, only)
        if not y.har or #y.har == 0 then return nil end
        local v = K.live[y.ad]; local a, d, nd = {}, {}, 0
        for i, b in ipairs(y.blocks) do if (not only or only[i]) and isRegularBlock(b.n) and not (v and v.c[i] and v.c[i].Parent) then
            local t = b.k and a or d; t[b.n] = (t[b.n] or 0) + math.ceil(b.s[1] * b.s[2] * b.s[3] / 8); if not b.k then nd = nd + 1 end
        end end
        for nm, h in pairs(a) do if h > (tonumber(ownedOf(nm)) or 0) then return nil end end   -- arsaya sigmaz: zaten kuyrukla gidiyor
        for nm, h in pairs(a) do local e = tonumber(ownedOf(nm)) or 0
            if h >= e * 0.2 and (d[nm] or 0) / math.max(1, e - h) > math.max(1, nd / 240 * 0.7) then log(string.format("HAZIR YAPI | %s | %s: elde %d, hareketli parca %d, duvarlar %d istiyor -> hareketli parcalar en son kurulacak", y.baslik, nm, e, h, d[nm])) return true end
        end
    end
    -- normal yol: kuyruk (yetmeyen blok INF ile tamamlanir)
    local function tasiVar(y)   -- arsa disi yapi icin en az 1 Servo ya da Motor gerekir
        if y.tip ~= "disari" or (tonumber(ownedOf("Servo")) or 0) + (tonumber(ownedOf("Motor")) or 0) > 0 then return true end
        log("HAZIR YAPI | " .. y.baslik .. " | Servo ve Motor yok: baslamadi")
        notify(L("Servo veya Motor yok, haz\u{0131}r yap\u{0131} kurulamaz. En az 1 tane al.", "No Servo or Motor: builds cannot be placed. Get at least 1.", "Sin Servo ni Motor: no se puede construir. Consigue al menos 1."))
        return false
    end
    local function queueAt(y, base, only, mat, duz)
        if not tasiVar(y) then return end
        local zone, jobs, n = myZone(), {}, 0
        local sk
        if y.tip == "disari" then
            K.mk = y.ad; if K.state then K.state() end
            frameOf(y); local v0 = K.live[y.ad]
            if duz then sk = nil
            elseif ertele(y, only) and GENV.SPRB_HRK() then sk = {}; for k in ipairs(y.har) do sk[k] = true end
                v0 = v0 or {c = {}}; K.live[y.ad] = v0; v0.ert = true
            else if v0 then v0.ert = nil end sk = K.sahne(y, base) end
            K.mk = nil
            if sk == false then notify(L("Durduruldu", "Stopped", "Detenido")) return end
            sk = sk or {}
        end
        local v = K.live[y.ad] or {c = {}}; K.live[y.ad] = v
        if y.gen and y.sd then K.sd[y.ad] = y.sd; if not y.mod then K.sd._son = y.sd[2] end; pcall(function() writefile(FS, HS:JSONEncode(K.sd)) end) end
        local st = {name = y.baslik, total = 0, done = 0, fail = 0, t0 = os.clock()}
        local sira, say, ic = {}, {}, {}   -- ic: arsanin icine denk gelen (baska yolla konur), en sona
        for i, e in ipairs(y.blocks) do sira[i] = i; say[e.n] = (say[e.n] or 0) + 1; ic[i] = insidePlot(zone, (base * y.rel[i]).Position) end
        if y.tip == "disari" then table.sort(sira, function(a, b) if ic[a] ~= ic[b] then return ic[b] end local x, z = y.blocks[a].n, y.blocks[b].n; if x ~= z then local p, r = isRegularBlock(x), isRegularBlock(z); if p ~= r then return r end if say[x] ~= say[z] then return say[x] > say[z] end return x < z end return a < b end) end
        for _, i in ipairs(sira) do local e = y.blocks[i]; if (not only or only[i]) and not (sk and e.k and sk[e.k]) and not (v.c[i] and v.c[i].Parent) then
            local nm = mat or e.n
            local sz, tp = Vector3.new(e.s[1], e.s[2], e.s[3]), blockSize(nm)
            local cf = base * y.rel[i]
            local j = {name = nm, worldCF = cf, zone = zone, keepServo = false, newSize = isRegularBlock(nm) and (sz - tp).Magnitude > 0.01 and sz or nil, color = col(e), _recSt = st}
            if #y.blocks <= 400 then j.ghost = newGhost(cf, sz, nil, true) end
            jobs[i] = j; n = n + 1; queue[#queue + 1] = j
        end end
        st.total = n; GENV.SPRB_RECST = st
        v.jobs = jobs; v.base = base; v.st = st
        log(string.format("HAZIR YAPI | %s | %d blok kuyrukta%s | %.0f/%.0f/%.0f", y.baslik, n, mat and " (" .. mat .. ")" or "", base.Position.X, base.Position.Y, base.Position.Z))
        notify(y.baslik .. " +" .. n)
        worker()
        if y.tip == "disari" then task.spawn(K.after, y) end
        return st
    end
    K.kuyruk = queueAt
    -- surus yapisi arsada nereye: kendi bloklarina degmeyen ilk yukseklik
    local function spot(y, zone, blocks)
        local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Include; op.FilterDescendantsInstances = {blocks}
        for k = 0, 40 do
            local l = CFrame.new(0, 10 + k * 12, 0)
            if #WS:GetPartBoundsInBox(zone.CFrame * l * CFrame.new(0, y.box.Y / 2, 0), y.box + Vector3.new(3, 3, 3), op) == 0 then return l end
        end
        return CFrame.new(0, 10, 0)
    end
    -- hizli yol (arsa ici): dogrudan yerine koy + boyutla + boya. Tutmazsa nil: konanlar silinir, normal yol dener
    local function quick(y, zl, mat)
        local c = v2Ctx(); if not c then return nil end
        local need = {}
        for _, e in ipairs(y.blocks) do
            local nm = mat or e.n
            if not isRegularBlock(nm) then return nil end
            local b = blockSize(nm); need[nm] = (need[nm] or 0) + math.ceil(e.s[1] * e.s[2] * e.s[3] / (b.X * b.Y * b.Z))
        end
        for nm, n in pairs(need) do local av = GENV.SPRB_Avail(nm); if av < n then
            log(string.format("HAZIR YAPI | %s | %s: %d gerekli, bos %d -> INF ile tamamlanacak", y.baslik, nm, n, av))
            notify(string.format(L("%s yetmiyor: %d laz\u{0131}m, sende %d. INF ile tamamlan\u{0131}yor", "%s: need %d, have %d. Filling with INF", "%s: faltan (%d, tienes %d). INF"), nm, n, math.max(0, av)))
            return nil
        end end
        local t0 = os.clock()
        GENV.SPRB_TOOLUP(); toolsReady = true
        local bRF, sRF, cRF = rfOf("BuildingTool"), rfOf("ScalingTool"), rfOf("PaintingTool")
        if not (bRF and sRF and cRF) then return nil end
        local function par(l, fn) local n = 0; for i, x in ipairs(l) do task.spawn(function() pcall(fn, x); n = n + 1 end); if i % 40 == 0 then task.wait() end end waitFor(function() return n >= #l end, 12) end
        local P, before = {}, c.snap()
        for i, e in ipairs(y.blocks) do local l = zl * y.rel[i]; P[i] = {n = mat or e.n, l = l, w = c.zone.CFrame * l, s = Vector3.new(e.s[1], e.s[2], e.s[3]), c = col(e)} end
        local names, mine = {}, {}
        for nm in pairs(need) do names[#names + 1] = nm end
        local function match()
            local usedM, miss = {}, {}
            for _, p in ipairs(P) do if p.m then usedM[p.m] = true end end
            for _, nm in ipairs(names) do for _, m in ipairs(c.newOf(nm, before)) do
                local pp = m:FindFirstChild("PPart")
                if pp and not usedM[m] then
                    local b, bd = nil, 0.25
                    for _, p in ipairs(P) do if not p.m and p.n == nm then
                        local d = (pp.Position - p.w.Position).Magnitude + (1 - pp.CFrame.LookVector:Dot(p.w.LookVector)) + (1 - pp.CFrame.UpVector:Dot(p.w.UpVector))   -- ayni noktadakiler yonune gore ayrilir
                        if d < bd then b, bd = p, d end
                    end end
                    if b then b.m = m; b.pp = pp; usedM[m] = true; mine[m] = true end
                end
            end end
            for _, p in ipairs(P) do if not p.m then miss[#miss + 1] = p end end
            return miss
        end
        local miss = P
        for _ = 1, 2 do
            if #miss == 0 or GENV.SPRB_HALT then break end
            ensure("BuildingTool"); par(miss, function(p) bRF:InvokeServer(p.n, ownedOf(p.n), c.zone, p.l, true) end)
            waitFor(function() miss = match() return #miss == 0 end, 1.5)
        end
        local function small() local l = {}; for _, p in ipairs(P) do if p.m and (p.pp.Size - p.s).Magnitude > 0.05 then l[#l + 1] = p end end return l end
        if #miss == 0 then for _ = 1, 2 do
            local l = small(); if #l == 0 or GENV.SPRB_HALT then break end
            ensure("ScalingTool"); par(l, function(p) sRF:InvokeServer(p.m, p.s, p.w) end)
            waitFor(function() return #small() == 0 end, 1.5)
        end end
        local left = #miss == 0 and #small() or 0
        if #miss > 0 or left > 0 or GENV.SPRB_HALT then
            local d = {}; for m in pairs(mine) do if m.Parent then d[#d + 1] = m end end
            ensure("DeleteTool"); GENV.SPRB_V2.delete(c, d)
            waitFor(function() for _, m in ipairs(d) do if m.Parent then return false end end return true end, 5)
            log(string.format("HAZIR YAPI | %s | hizli kurma olmadi: %d gelmedi, %d boyutlanmadi", y.baslik, #miss, left))
            return nil
        end
        local pl, ms, it = {}, {}, {}
        for i, p in ipairs(P) do pl[i] = {p.m, p.c}; ms[i] = p.m; it[i] = {p.m} end
        ensure("PaintingTool"); pcall(function() cRF:InvokeServer(pl) end)
        K.live[y.ad] = {c = {}, base = c.zone.CFrame * zl}; for i, m in ipairs(ms) do mark(y, i, m) end
        local U = GENV.SPRB_SUR.U; U[#U + 1] = {it = it}   -- GERI AL siler
        log(string.format("HAZIR YAPI | %s | hizli kuruldu: %d blok, %.2f sn", y.baslik, #ms, os.clock() - t0))
        return ms
    end
    function parkT(h)
        if busy then return end
        pcall(function()
            local ch, b2 = LP.Character, LP.Backpack
            for _, tn in ipairs(TOOLS) do local t = ch:FindFirstChild(tn); if t then t.Parent = b2 end end
            toolsReady = false
            if h and h.Parent == b2 and hum() then hum():EquipTool(h) end
        end)
    end
    function handT() local c = LP.Character; for _, t in ipairs(c and c:GetChildren() or {}) do if t:IsA("Tool") then return t end end end
    local function unk(y) local un = unknown(y); if un then notify(L("Oyunda olmayan blok: ", "Unknown block: ", "Bloque desconocido: ") .. un) return true end end
    -- kanatli yapi: hangi model hangi kanatta, omuz dunyada nerede (duran bloklardan bulunur)
    K.wing = function(y)
        local v = K.live[y.ad]
        if not (y.har and v) then return nil end
        frameOf(y)
        local of, base = {}, nil
        for i, m in pairs(v.c) do if m.Parent and y.blocks[i] then
            local k = y.blocks[i].k
            if k and y.har[k] then of[m] = k elseif not base then base = m.PPart.CFrame * y.rel[i]:Inverse() end
        end end
        if not base or not next(of) then return nil end
        local h = {}
        for k, w in ipairs(y.har) do h[k] = {cf = base * CFrame.new(Vector3.new(w.p[1], w.p[2], w.p[3]) - y.org), e = w} end
        return {of = of, h = h}
    end
    -- SURUS karti: kur + sur | surulen = birak (sabitlenir) | sabit duran = kaldigi yerden devam
    K.tap = function(y)
        if K.on then return end
        if not SR.go then
            K.on = true; K.mk = y.ad; if K.state then K.state() end
            local ok = GENV.SPRB_NEED("Surus"); K.on = nil; K.mk = nil; if K.state then K.state() end
            if not ok then return end
        end
        if y.har and not GENV.SPRB_MOT then K.on = true; GENV.SPRB_HRK(); K.on = nil end   -- kanat, pervane...
        if SR.run then
            local same = K.cur == y.ad
            K.on = true; local ok = SR.stop(); K.on = nil
            if same or not ok then return end
        end
        if y.uz and #y.blocks == 0 then K.on = true; K.mk = y.ad; if K.state then K.state() end; local ok = K.indir(y); K.on = nil; K.mk = nil; if K.state then K.state() end; if not ok then return end end
        local ms = aliveOf(y)
        if #ms == 0 then
            local zone, root = myZone(), infBlocks()
            if not (zone and root) then notify(GENV.SPRB_T("n_noplot")) return end
            if unk(y) then return end
            if busy or GENV.SPRB_PREINF then notify(L("\u{00D6}nce koyma bitsin ya da DURDUR", "Wait or press STOP", "Espera o DETENER")) return end
            K.on = true; K.mk = y.ad; if K.state then K.state() end
            local ok, e = pcall(function()
                frameOf(y)
                local mat = matOf(y)
                local zl, h = spot(y, zone, root), handT()
                busy = true; GENV.SPRB_HALT = nil; GENV.SPRB_NOTE = " " .. TX(y.baslik) .. "..."
                local okQ, r = pcall(quick, y, zl, mat)
                if not okQ then log("HAZIR YAPI HATA: " .. tostring(r)) end
                busy = false; toolsReady = false; GENV.SPRB_NOTE = nil; parkT(h)
                if GENV.SPRB_HALT then return end
                if not (okQ and r) then
                    local st = queueAt(y, zone.CFrame * zl, nil, mat)
                    while building(y) do task.wait(0.1) end
                    if GENV.SPRB_HALT then return end
                    local _, n = aliveOf(y)
                    if n < st.total then notify(string.format(L("%d blok eksik kald\u{0131}", "%d blocks missing", "Faltan %d bloques"), st.total - n)) end
                end
                ms = aliveOf(y)
            end)
            if not ok then log("HAZIR YAPI HATA: " .. tostring(e)) end
            K.on = nil; K.mk = nil
        end
        if #ms > 0 then K.cur = y.ad; SR.go(ms, {name = y.baslik, follow = K.fol, fl = GENV.SPRB_MOT and K.wing(y) or nil}); if K.cur == y.ad then K.cur = nil end end
        if K.state then K.state() end
    end
    SR.cont = function(l)   -- penceredeki DEVAM: karttaki yapinin aynisi
        local ad = tostring(l[1]:GetAttribute("SPRBYapi") or ""):match("^([%w_%-]+):")
        for _, y in ipairs(K.p.l) do if y.ad == ad and y.tip == "surus" then K.tap(y) return true end end
    end
    -- silme: tip ya da tek yapi
    K.del = function(ys)
        local l = {}
        for _, y in ipairs(ys) do if building(y) then notify(L("\u{00D6}nce kurulum bitsin ya da DURDUR", "Wait or press STOP", "Espera o DETENER")) return end for _, m in ipairs((aliveOf(y))) do l[#l + 1] = m end end
        if #l == 0 then notify(L("Silinecek yap\u{0131} yok", "Nothing to delete", "Nada que borrar")) return end
        if busy then notify(L("\u{00D6}nce koyma bitsin ya da DURDUR", "Wait or press STOP", "Espera o DETENER")) return end
        if #l > 50 and not (K.cf and os.clock() - K.cf < 5) then K.cf = os.clock(); notify(#l .. L(" blok silinecek! Onay i\u{00E7}in tekrar bas", " blocks will be deleted! Press again", " bloques se borrar\u{00E1}n! Pulsa otra vez")) return end
        K.cf = nil
        if SR.run then for _, y in ipairs(ys) do if K.cur == y.ad then if not SR.stop() then return end break end end end
        for _, y in ipairs(ys) do local v = K.live[y.ad]; if v and v.S then for _, m in ipairs(v.S.cars) do if m.Parent then l[#l + 1] = m end end; if SR.hz == v.S then SR.hz = nil end; v.S = nil; v.its = nil; v.its2 = nil end end
        for _, y in ipairs(ys) do if K.moving(y) then if not SR.mvStop(true) then return end end end
        local h = handT()
        busy = true
        local ok = false
        pcall(function() ensure("DeleteTool"); GENV.SPRB_V2.delete(v2Ctx(), l); ok = waitFor(function() for _, m in ipairs(l) do if m.Parent then return false end end return true end, 6 + #l * 0.02) end)
        busy = false; parkT(h)
        if #queue > 0 then worker() end   -- silerken eklenen is varsa devam
        for _, y in ipairs(ys) do aliveOf(y) end
        log(string.format("HAZIR YAPI | silinen %d blok, tamam %s", #l, tostring(ok)))
        notify(ok and L("Silindi", "Deleted", "Borrado") or L("Bir k\u{0131}sm\u{0131} silinemedi", "Some were not deleted", "Algunos no se borraron"))
        if K.state then K.state() end
    end
    -- ===== ARSA DISI: onizleme fareyi takip eder =====
    local PV
    local function stopPV()
        if not PV then return end
        local p = PV; PV = nil
        for _, c in ipairs(p.cn) do pcall(function() c:Disconnect() end) end
        pcall(function() p.f:Destroy() end)
        GENV.SPRB_TBAR()
        task.delay(0.25, function() if not PV then GENV.SPRB_SUR.yer = nil; GENV.SPRB_SUR.clk() end end)   -- ayni tik blok koymasin
    end
    K.stop = stopPV
    local function saveYer() pcall(function() writefile(FY, HS:JSONEncode(K.yer)) end) end
    local function commit()
        local p = PV; if not p or not p.base then return end
        local y, base = p.y, p.base
        if not p.hazir then
            if not p.kur then p.kur = true; notify(L("Yer se\u{00E7}ildi. \u{0130}ndirme bitince kurulacak", "Spot chosen. It builds when the download ends", "Lugar elegido. Se construye al terminar")) end
            return
        end
        stopPV()
        K.yer[y.ad] = {base:GetComponents()}; saveYer(); if draw then draw() end
        queueAt(y, base)
    end
    K.place = function(y)
        if PV then local same = PV.y == y; stopPV(); if same then return end end
        if unk(y) then return end
        if building(y) or #aliveOf(y) > 0 then notify(L("Zaten kurulu. Ta\u{015F}\u{0131}mak i\u{00E7}in \u{00F6}nce S\u{0130}L", "Already built. DELETE it first", "Ya est\u{00E1}. BORRAR primero")) return end
        if K.mk then notify(L("\u{00D6}nce di\u{011F}er yap\u{0131} haz\u{0131}rlans\u{0131}n, biraz bekle", "Another build is being prepared, wait a bit", "Otra construcci\u{00F3}n se prepara, espera")) return end
        local iner = y.gen or (y.uz and #y.blocks == 0)
        local function getir()
            local t1 = os.clock(); K.yk = K.yk or {}
            if K.yk[y.ad] then waitFor(function() return not K.yk[y.ad] end, 60) return #y.blocks > 0 end
            K.yk[y.ad] = true; if K.state then K.state() end; task.wait(); local pk, ok = pcall(K.uret, y); K.yk[y.ad] = nil; if K.state then K.state() end
            log(string.format("YER SEC | %s hazirlik %.1f sn | %s", y.ad, os.clock() - t1, pk and tostring(ok) or "HATA " .. tostring(ok)))
            if not pk then notify(L("Haz\u{0131}rlanamad\u{0131}, logu at", "Could not load, send the log", "No se pudo cargar")) end
            return pk and ok
        end
        if iner and not y.kb then if not getir() or PV then return end; iner = nil end
        if not iner then frameOf(y) end
        local f = Instance.new("Folder"); f.Name = "SPRB_YerSec"; f.Parent = ghostFolder
        local p = {y = y, f = f, cn = {}, dy = 0, rot = 0, tilt = 0, t0 = os.clock(), parts = {}, dist = 60, hazir = not iner, box = iner and y.kb or y.box}
        p.rel = {}
        local function hay(sz, c, tr, rel, mt)
            local g = Instance.new("Part"); g.Anchored = true; g.CanCollide = false; g.CanQuery = false; g.CanTouch = false; g.CastShadow = false
            g.Size = sz; g.Color = c; g.Material = mt or Enum.Material.SmoothPlastic; g.Transparency = tr; p.parts[#p.parts + 1] = g; p.rel[#p.rel + 1] = rel
        end
        local function ciz()
        for _, g in ipairs(p.parts) do g:Destroy() end; p.parts, p.rel, p.lr = {}, {}, nil; p.no = (p.no or 0) + 1; local no = p.no
        local sonra = {}
        local nb, cok, gizli = #y.blocks, UIS.TouchEnabled and 350 or 900, y.ad:match("^gizli") ~= nil or not p.hazir   -- inmediyse ya da gizli yapi: sadece kutusu gorunur
        do
            if not gizli and nb <= cok then for i in ipairs(y.blocks) do sonra[i] = i end   -- hepsi sigiyor
            elseif not gizli then
                local l = {}; for i, e in ipairs(y.blocks) do if not e.tr then local a, b, c = e.s[1], e.s[2], e.s[3]; l[#l + 1] = {i, math.max(a * b, b * c, a * c)} end end
                table.sort(l, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
                local yr, q = math.floor(cok * 0.75), {}
                for i = 1, math.min(yr, #l) do q[#q + 1] = l[i][1] end
                local kal = #l - yr; if kal > 0 then local ad = math.max(1, kal / (cok - yr)); for i = 0, cok - yr - 1 do local e = l[yr + 1 + math.floor(i * ad)]; if e and i * ad < kal then q[#q + 1] = e[1] end end end
                sonra = q
            end
            local z, w, c = p.box, math.clamp(math.max(p.box.X, p.box.Z) / 220, 0.6, 3), Color3.fromRGB(90, 230, 255)
            for _, a in ipairs({-0.5, 0.5}) do for _, b in ipairs({0, 1}) do hay(Vector3.new(z.X, w, w), c, 0.2, CFrame.new(0, b * z.Y, a * z.Z), Enum.Material.Neon); hay(Vector3.new(w, w, z.Z), c, 0.2, CFrame.new(a * z.X, b * z.Y, 0), Enum.Material.Neon); hay(Vector3.new(w, z.Y, w), c, 0.2, CFrame.new(a * z.X, z.Y / 2, (b - 0.5) * z.Z), Enum.Material.Neon) end end
            hay(Vector3.new(z.X, 0.4, z.Z), c, p.hazir and not gizli and 0.92 or 0.7, CFrame.new(0, 0.2, 0))
            local g0 = p.hazir and y.gir and Vector3.new(y.gir[1], y.gir[2], y.gir[3]) - y.org or not p.hazir and y.kg; if g0 then hay(Vector3.new(8, 24, 8), Color3.fromRGB(90, 255, 120), 0.35, CFrame.new(g0.X, g0.Y + 10, g0.Z), Enum.Material.Neon) end   -- giris: yesil direk
        end
        p.nk = #p.parts   -- ilk nk parca: kutu ve giris; gerisi taslak
        for _, g in ipairs(p.parts) do if p.base then g.CFrame = p.base * p.rel[_] end; g.Parent = f end
        if #sonra > 0 then task.spawn(function()
            for n, i in ipairs(sonra) do
                if PV ~= p or p.no ~= no or not f.Parent then return end
                local e = y.blocks[i]; hay(Vector3.new(e.s[1], e.s[2], e.s[3]), col(e), e.tr or 0, y.rel[i], e.n == "NeonBlock" and Enum.Material.Neon or nil); local g = p.parts[#p.parts]; if p.tb or p.base then g.CFrame = (p.tb or p.base) * y.rel[i] end; g.Parent = f
                if n % 40 == 0 then task.wait() end
            end
            p.gec = true
        end) end
        log(string.format("YER SEC | %s | %d blok, onizleme %d parca%s", y.ad, nb, #p.parts + #sonra, p.hazir and "" or " (kutu, dosya iniyor)"))
        end
        PV = p
        ciz()
        -- yazi: ne oluyor, ne yapacaksin
        local et, yz1, yz2; pcall(function()
            et = Instance.new("Part"); et.Anchored = true; et.CanCollide = false; et.CanQuery = false; et.CanTouch = false; et.Transparency = 1; et.Size = Vector3.new(1, 1, 1); et.Parent = f
            local bg = Instance.new("BillboardGui"); bg.Adornee = et; bg.AlwaysOnTop = true; bg.LightInfluence = 0; bg.MaxDistance = 5000; bg.Size = UDim2.new(0, 330, 0, 58); bg.Parent = et
            local fr = Instance.new("Frame", bg); fr.Size = UDim2.new(1, 0, 1, 0); fr.BackgroundColor3 = Color3.fromRGB(18, 20, 28); fr.BackgroundTransparency = 0.2; fr.BorderSizePixel = 0; corner(fr, UDim.new(0, 8))
            local function yaz(yy, h, sz, c) local t = Instance.new("TextLabel", fr); t.BackgroundTransparency = 1; t.Position = UDim2.new(0, 6, 0, yy); t.Size = UDim2.new(1, -12, 0, h); t.Font = Enum.Font.GothamBold; t.TextSize = sz; t.TextColor3 = c; t.TextTruncate = Enum.TextTruncate.AtEnd; t.Text = "" return t end
            yz1 = yaz(5, 22, 16, Color3.new(1, 1, 1)); yz2 = yaz(30, 20, 13, Color3.fromRGB(255, 220, 110))
        end)
        local function durum()
            if not yz2 then return end
            local n = #y.blocks > 0 and #y.blocks or y.nb or 0
            yz1.Text = string.format(L("%s  |  %.0f x %.0f stud  |  %d blok", "%s  |  %.0f x %.0f studs  |  %d blocks", "%s  |  %.0f x %.0f studs  |  %d bloques"), TX(y.baslik), p.box.X, p.box.Z, n)
            yz2.Text = p.kur and L("Yer se\u{00E7}ildi, dosya inince kurulacak", "Spot chosen, builds when the file arrives", "Lugar elegido, se construye al terminar") or not p.hazir and L("Dosya iniyor... yerini \u{015F}imdiden se\u{00E7}ebilirsin", "Downloading... you can pick the spot now", "Descargando... ya puedes elegir") or L("HAZIR: t\u{0131}kla, buraya kurulsun", "READY: click to build here", "LISTO: haz clic para construir")
            yz2.TextColor3 = (p.hazir and not p.kur) and Color3.fromRGB(110, 255, 140) or Color3.fromRGB(255, 220, 110)
        end
        durum()
        GENV.SPRB_SUR.pick = nil; GENV.SPRB_SUR.yer = true; GENV.SPRB_SUR.clk()
        pcall(function() hum():UnequipTools() end)
        local rp2 = RaycastParams.new(); rp2.FilterType = Enum.RaycastFilterType.Exclude
        local function up(s) return function() p.dy = p.dy + s end end
        local bl
        local tt = y.baslik .. L(": R d\u{00F6}nd\u{00FC}r, T yat\u{0131}r, Q/E y\u{00FC}kseklik (Shift h\u{0131}zl\u{0131}), t\u{0131}kla", ": R rotate, T tilt, Q/E height (Shift fast), click", ": R girar, T inclinar, Q/E altura (Shift), clic")
        bl = {
            {"\u{21BB}", Color3.fromRGB(50, 70, 110), function() p.rot = (p.rot + 90) % 360 end}, {"\u{2934}", Color3.fromRGB(83, 74, 183), function() p.tilt = (p.tilt + 90) % 360 end}, {"\u{25B2}", Color3.fromRGB(50, 70, 110), up(5)}, {"\u{25BC}", Color3.fromRGB(50, 70, 110), up(-5)},
            {L("KUR", "BUILD", "PONER"), Color3.fromRGB(45, 120, 70), commit}, {"X", Color3.fromRGB(150, 55, 55), stopPV}}
        if not UIS.TouchEnabled then table.remove(bl, 5) end   -- bilgisayarda tik kurar (KUR dugmesine giderken onizleme kayardi)
        GENV.SPRB_TBAR(tt, bl)
        local function key(n) return not UIS:GetFocusedTextBox() and not GENV.SPRB_SUR.S and UIS:IsKeyDown(Enum.KeyCode[n]) end
        p.cn[1] = RunS.Heartbeat:Connect(function(dt)
            if not f.Parent then return end
            local dk = (p.hazir and 1 or 0) + (p.kur and 2 or 0); if p.dk ~= dk then p.dk = dk; durum() end
            if p.kur then return end   -- yer secildi, dosya bekleniyor
            local cam = WS.CurrentCamera; if not cam then return end
            local sp = (key("LeftShift") and 300 or 30) * dt
            if key("E") then p.dy = p.dy + sp elseif key("Q") then p.dy = p.dy - sp end
            local ex = {ghostFolder, LP.Character}
            for _, m in ipairs(GENV.SPRB_SURL or {}) do ex[#ex + 1] = m end
            rp2.FilterDescendantsInstances = ex
            local ray = mouse.UnitRay
            if p.tx then ray = cam:ScreenPointToRay(p.tx, p.ty) end   -- telefon: son dokunulan yer (KUR'a basinca kaymaz)
            local h = WS:Raycast(ray.Origin, ray.Direction * 3000, rp2)
            local pos
            if h then pos = h.Position; p.y0 = pos.Y
            else   -- bosluga bakiyor: son yukseklikteki duzlem, o da yoksa 300 stud ileri
                if not p.y0 then local hr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); p.y0 = hr and hr.Position.Y - 3 or 0 end
                local t = math.abs(ray.Direction.Y) > 0.02 and (p.y0 - ray.Origin.Y) / ray.Direction.Y or -1
                if t > 0 and t < 1500 then pos = ray.Origin + ray.Direction * t
                else local d = Vector3.new(ray.Direction.X, 0, ray.Direction.Z); d = d.Magnitude > 0.01 and d.Unit or Vector3.new(0, 0, -1); pos = Vector3.new(ray.Origin.X, p.y0, ray.Origin.Z) + d * 300 end   -- gokyuzune bakiyor: havaya kacmaz
            end
            local uz = Vector3.new(pos.X - ray.Origin.X, 0, pos.Z - ray.Origin.Z); uz = uz.Magnitude > 1 and uz.Unit or Vector3.new(0, 0, -1)
            if not p.don then   -- ilk acilis: giris oyuncuya baksin
                p.don = true; local g = p.hazir and y.gir and Vector3.new(y.gir[1], y.gir[2], y.gir[3]) - y.org or y.kg
                if g and Vector3.new(g.X, 0, g.Z).Magnitude > 5 then local en; for k = 0, 270, 90 do local v = CFrame.Angles(0, math.rad(k), 0) * Vector3.new(g.X, 0, g.Z); local q = v.X * uz.X + v.Z * uz.Z; if not en or q < en - 0.01 then en = q; p.rot = k end end end
            end
            p.nk0 = pos
            if math.max(p.box.X, p.box.Z) > 60 and p.tilt == 0 then   -- buyuk yapi: on kenari farenin oldugu yere gelir, sen icinde kalmazsin
                local r = CFrame.Angles(0, math.rad(p.rot), 0); local a, b = r.RightVector, r.LookVector
                pos = pos + uz * (math.abs(a.X * uz.X + a.Z * uz.Z) * p.box.X / 2 + math.abs(b.X * uz.X + b.Z * uz.Z) * p.box.Z / 2)
            end
            local b = CFrame.new(math.floor(pos.X + 0.5), math.floor((pos.Y + p.dy) * 10 + 0.5) / 10, math.floor(pos.Z + 0.5)) * CFrame.Angles(0, math.rad(p.rot), 0)
            if p.tilt ~= 0 then   -- yatik: yine alt orta noktasi fareye gelir
                local r, z = CFrame.Angles(-math.rad(p.tilt), 0, 0), p.box
                local c = r * Vector3.new(0, z.Y / 2, 0)
                local hy = (math.abs(r.RightVector.Y) * z.X + math.abs(r.UpVector.Y) * z.Y + math.abs(r.LookVector.Y) * z.Z) / 2
                b = b * CFrame.new(-c.X, hy - c.Y, -c.Z) * r
            end
            local ayni = p.base and (b.Position - p.base.Position).Magnitude < 0.01 and p.lr == p.rot and p.lt == p.tilt
            if not ayni then   -- kutu her karede
                p.base = b; p.lr = p.rot; p.lt = p.tilt; p.gec = true
                local pr, cf = {}, {}; for i = 1, p.nk or 0 do pr[i] = p.parts[i]; cf[i] = b * p.rel[i] end
                if #pr > 0 then WS:BulkMoveTo(pr, cf, Enum.BulkMoveMode.FireCFrameChanged) end
                if et then et.CFrame = CFrame.new(p.nk0 + Vector3.new(0, 9, 0)) end
            end
            if p.gec and os.clock() - (p.tz or 0) > (#p.parts > 300 and 0.05 or 0) then   -- taslak saniyede 20 kez: takilma olmaz
                p.gec = nil; p.tz = os.clock(); p.tb = p.base
                local pr, cf = {}, {}; for i = (p.nk or 0) + 1, #p.parts do pr[#pr + 1] = p.parts[i]; cf[#cf + 1] = p.base * p.rel[i] end
                if #pr > 0 then WS:BulkMoveTo(pr, cf, Enum.BulkMoveMode.FireCFrameChanged) end
            end
        end)
        p.cn[2] = UIS.InputBegan:Connect(function(i, gp)
            if gp or os.clock() - p.t0 < 0.3 then return end
            if i.UserInputType == Enum.UserInputType.MouseButton1 then commit()
            elseif i.UserInputType == Enum.UserInputType.Touch then p.tx, p.ty = i.Position.X, i.Position.Y
            elseif i.KeyCode == Enum.KeyCode.R then p.rot = (p.rot + 90) % 360
            elseif i.KeyCode == Enum.KeyCode.T then p.tilt = (p.tilt + 90) % 360
            elseif i.KeyCode == Enum.KeyCode.X then stopPV() end
        end)
        table.insert(conns, p.cn[1]); table.insert(conns, p.cn[2])
        if iner then task.spawn(function()
            local ok = getir()
            if PV ~= p then return end
            if not ok then stopPV() return end
            frameOf(y); p.hazir = true; p.box = y.box
            if p.kur then commit() else ciz() end
        end) end
    end
    do   -- YER SEC'te hata olursa sessiz kalmaz: kapanir, ekrana ve loga yazar
        local asil = K.place
        K.place = function(y)
            if y and not tasiVar(y) then return end
            local ok, e = pcall(asil, y); if ok then return end
            log("YER SEC HATASI | " .. tostring(y and y.ad) .. " | " .. tostring(e)); pcall(stopPV)
            notify(L("Yer se\u{00E7} hata verdi, logu at", "Spot tool failed, send the log", "Fall\u{00F3}, env\u{00ED}a el log"))
        end
    end
    K.again = function(y)
        if unk(y) or not tasiVar(y) then return end
        if building(y) then notify(L("Zaten kuruluyor", "Already building", "Ya se construye")) return end
        local _, n = aliveOf(y)
        if K.mk then return end
        if (y.gen or (y.uz and #y.blocks == 0)) and n == 0 then
            if not (K.yer[y.ad] or y.yer) then notify(L("\u{00D6}nce YER SE\u{00C7} ile bir kez kur", "Use CHOOSE SPOT first", "Primero ELEGIR LUGAR")) return end
            K.mk = y.ad; if K.state then K.state() end; local ok = K.uret(y); K.mk = nil; if not ok then return end
        end
        frameOf(y)
        if n >= #y.blocks then notify(L("Zaten kurulu", "Already built", "Ya est\u{00E1}")) return end
        local v = K.live[y.ad]
        if v and v.base then   -- yarim kalmis: sadece eksikler
            local miss = {}; for i in ipairs(y.blocks) do if not v.c[i] then miss[i] = true end end
            stopPV(); queueAt(y, v.base, miss) return
        end
        local p = K.yer[y.ad] or y.yer
        if not p then notify(L("\u{00D6}nce YER SE\u{00C7} ile bir kez kur", "Use CHOOSE SPOT first", "Primero ELEGIR LUGAR")) return end
        stopPV(); queueAt(y, CFrame.new(unpack(p)))
    end
    -- ISINLAN: ortaya en yakin, ustunde 7 stud bosluk olan zemin (cati varsa altindaki zemin)
    K.tp = function(y)
        local v = K.live[y.ad]
        if #aliveOf(y) == 0 or not (v and v.base) then notify(L("\u{00D6}nce map'i kur", "Build the map first", "Construye el mapa primero")) return end
        if SR.run and SR.S and SR.S.drive then notify(L("\u{00D6}nce s\u{00FC}rmeyi durdur", "Finish driving first", "Termina de conducir")) return end
        local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if not r then return end
        frameOf(y)
        local B, W = {}, v.base
        local yatik = W.UpVector.Y < 0.99
        if yatik then W = CFrame.new(W.Position) end
        for i, e in ipairs(y.blocks) do
            local c, s = yatik and W:Inverse() * v.base * y.rel[i] or y.rel[i], e.s
            local a, u, k = c.RightVector, c.UpVector, c.LookVector
            B[i] = {p = c.Position, h = Vector3.new((math.abs(a.X) * s[1] + math.abs(u.X) * s[2] + math.abs(k.X) * s[3]) / 2, (math.abs(a.Y) * s[1] + math.abs(u.Y) * s[2] + math.abs(k.Y) * s[3]) / 2, (math.abs(a.Z) * s[1] + math.abs(u.Z) * s[2] + math.abs(k.Z) * s[3]) / 2)}
        end
        local best, bs
        for i, b in ipairs(B) do if b.h.X >= 1.9 and b.h.Z >= 1.9 and v.c[i] then
            for _, o in ipairs({{0, 0}, {0.5, 0}, {-0.5, 0}, {0, 0.5}, {0, -0.5}, {0.6, 0.6}, {-0.6, 0.6}, {0.6, -0.6}, {-0.6, -0.6}}) do
                local x, t, z = b.p.X + o[1] * b.h.X, b.p.Y + b.h.Y, b.p.Z + o[2] * b.h.Z
                local sc = math.sqrt(x * x + z * z) + t * 0.5
                if not bs or sc < bs then
                    local free = true
                    for _, q in ipairs(B) do if math.abs(q.p.X - x) < q.h.X + 1.2 and math.abs(q.p.Z - z) < q.h.Z + 1.2 and q.p.Y + q.h.Y > t + 0.3 and q.p.Y - q.h.Y < t + 7 then free = false break end end
                    if free then best, bs = Vector3.new(x, t, z), sc end
                end
            end
        end end
        if y.gir and not yatik then best = Vector3.new(y.gir[1], y.gir[2], y.gir[3]) - y.org end   -- pist / labirent: girise
        best = best or Vector3.new(0, y.box.Y, 0)
        r.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        r.CFrame = CFrame.new((W * best) + Vector3.new(0, 4, 0))
        log(string.format("ISINLAN | %s | %.0f/%.0f/%.0f", y.baslik, r.Position.X, r.Position.Y, r.Position.Z))
    end
    -- ===== ARAYUZ: 3'lu kutular =====
    local GRN, BLU, DRK, RED = Color3.fromRGB(45, 120, 70), Color3.fromRGB(50, 80, 130), Color3.fromRGB(45, 48, 60), Color3.fromRGB(130, 50, 50)
    local LITE = Color3.fromRGB(120, 255, 160)
    local function mkBox(par, o) local b = Instance.new("Frame", par); b.BackgroundTransparency = 1; b.Size = UDim2.new(1, -6, 0, 0); b.AutomaticSize = Enum.AutomaticSize.Y; b.LayoutOrder = o; local l = Instance.new("UIListLayout", b); l.Padding = UDim.new(0, 5); l.SortOrder = Enum.SortOrder.LayoutOrder return b end
    local function row(par, o, h) local r = Instance.new("Frame", par); r.BackgroundTransparency = 1; r.Size = UDim2.new(1, 0, 0, h or 28); r.LayoutOrder = o return r end
    local function bt(par, x, wd, txt, c, fn)
        local b = Instance.new("TextButton", par); b.Position = UDim2.new(x, 1, 0, 0); b.Size = UDim2.new(wd, -4, 1, 0); b.BackgroundColor3 = c; b.BorderSizePixel = 0; b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.TextColor3 = Color3.new(1, 1, 1); b.Text = txt; b.TextTruncate = Enum.TextTruncate.AtEnd
        corner(b, UDim.new(0, 6)); b.MouseButton1Click:Connect(function() task.spawn(fn) end)
        return b
    end
    local function lab(par, x, wd, size) local t = Instance.new("TextLabel", par); t.Position = UDim2.new(x, 2, 0, 0); t.Size = UDim2.new(wd, -4, 1, 0); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBold; t.TextSize = size; t.TextColor3 = Color3.fromRGB(190, 195, 205); t.TextXAlignment = Enum.TextXAlignment.Left; t.TextTruncate = Enum.TextTruncate.AtEnd; t.Text = "" return t end
    local function grid(par, o) local g = Instance.new("Frame", par); g.BackgroundTransparency = 1; g.Size = UDim2.new(1, 0, 0, 0); g.AutomaticSize = Enum.AutomaticSize.Y; g.LayoutOrder = o; local l = Instance.new("UIGridLayout", g); l.CellSize = UDim2.new(1 / 3, -5, 0, 50); l.CellPadding = UDim2.new(0, 5, 0, 5); l.SortOrder = Enum.SortOrder.LayoutOrder return g end
    -- MAP sayfasi
    local mBox = mkBox(list, -200)
    local mr = row(mBox, 1, 24)
    local mT = lab(mr, 0, 0.86, 12)
    local R1 = bt(mr, 0.88, 0.12, "\u{21BB}", BLU, function() K.refresh() end)
    local mG = grid(mBox, 2)
    local r1, r2 = row(mBox, 3, 32), row(mBox, 4, 30)
    local GS = {}   -- grup -> {hal, tuz}
    local function pickG(gr)
        local st = GS[gr] or {tuz = true}; GS[gr] = st
        local f, any
        for _, y in ipairs(K.p.l) do if y.grup == gr then
            any = any or y; st.hal = st.hal or y.hal
            if y.hal == st.hal and (y.tuz == nil or y.tuz == st.tuz) then f = y end
        end end
        return f or any, st
    end
    local rH, rT = row(mBox, 2, 0), row(mBox, 2, 28); rH.Visible = false; rT.Visible = false; rH.Size = UDim2.new(1, 0, 0, 28)
    mG.LayoutOrder = 1; mr.LayoutOrder = 0; r1.LayoutOrder = 4; r2.LayoutOrder = 5
    local hB = {}
    for i = 1, 4 do hB[i] = bt(rH, (i - 1) / 4, 1 / 4, "", DRK, function() for _, y in ipairs(K.p.l) do if y.ad == K.sel and y.grup then local st = GS[y.grup]; st.hal = hB[i]:GetAttribute("h") or st.hal; K.sel = pickG(y.grup).ad break end end K.state() end) end
    pcall(function() if isfile and isfile("SPRB_Labirent_sade.txt") then GENV.SPRB_SADE = readfile("SPRB_Labirent_sade.txt") == "1" end end)
    local kB = bt(rT, 0.33, 0.33, "", DRK, function() GENV.SPRB_SADE = not GENV.SPRB_SADE; pcall(function() writefile("SPRB_Labirent_sade.txt", GENV.SPRB_SADE and "1" or "0") end); K.state() end)
    pcall(function() if isfile and isfile("SPRB_Labirent_tavan.txt") then GENV.SPRB_TAVSIZ = readfile("SPRB_Labirent_tavan.txt") == "0" end end)
    local vB = bt(rT, 0.25, 0.25, "", DRK, function() GENV.SPRB_TAVSIZ = not GENV.SPRB_TAVSIZ; pcall(function() writefile("SPRB_Labirent_tavan.txt", GENV.SPRB_TAVSIZ and "0" or "1") end); K.state() end)
    local tB = bt(rT, 0, 0.5, "", DRK, function() for _, y in ipairs(K.p.l) do if y.ad == K.sel and y.grup and y.tuz ~= nil then local st = GS[y.grup]; st.tuz = not st.tuz; K.sel = pickG(y.grup).ad break end end K.state() end)
    local mB = bt(rT, 0.5, 0.5, "", DRK, function() for _, y in ipairs(K.p.l) do if y.ad == K.sel and y.har then K.motion(y) return end end end)
    local function selY() for _, y in ipairs(K.p.l) do if y.tip == "disari" and y.ad == K.sel then return y end end notify(L("\u{00D6}nce bir map se\u{00E7}", "Pick a map first", "Elige un mapa")) end
    local function act(fn) return function() local y = selY(); if y then fn(y) end end end
    bt(r1, 0, 0.5, L("YER SE\u{00C7}", "CHOOSE SPOT", "ELEGIR LUGAR"), GRN, act(function(y) K.place(y) end))
    bt(r1, 0.5, 0.5, L("AYNI YERE KUR", "BUILD AT SAME SPOT", "MISMO LUGAR"), BLU, act(function(y) K.again(y) end))
    bt(r2, 0, 0.34, L("I\u{015E}INLAN", "TELEPORT", "IR"), DRK, act(function(y) K.tp(y) end))
    bt(r2, 0.34, 0.33, L("S\u{0130}L", "DELETE", "BORRAR"), RED, act(function(y) K.del({y}) end))
    local function ofTip(t) local l = {}; for _, y in ipairs(K.p.l) do if y.tip == t then l[#l + 1] = y end end return l end
    bt(r2, 0.67, 0.33, L("HEPS\u{0130}N\u{0130} S\u{0130}L", "DELETE ALL", "BORRAR TODO"), Color3.fromRGB(80, 30, 34), function() K.del(ofTip("disari")) end)
    local r3 = row(mBox, 6, 28); r3.LayoutOrder = 6
    bt(r3, 0.34, 0.33, L("ENVANTER TEST\u{0130}", "INVENTORY TEST", "PRUEBA INVENTARIO"), Color3.fromRGB(120, 80, 170), function() GENV.SPRB_ENV.test() end)
    bt(r3, 0, 0.34, L("BLOK TEST\u{0130}", "BLOCK TEST", "PRUEBA BLOQUES"), Color3.fromRGB(40, 120, 150), function() GENV.SPRB_ENV.blokTest() end)
    bt(r3, 0.67, 0.33, L("YAPIYI DENETLE", "CHECK BUILD", "REVISAR"), DRK, act(function(y) GENV.SPRB_ENV.denet(y, true) end))
    local r4 = row(mBox, 7, 28); r4.LayoutOrder = 7
    pcall(function() if isfile and isfile("SPRB_Placer_gizle.txt") then GENV.SPRB_GIZLE = readfile("SPRB_Placer_gizle.txt") ~= "0" end end)
    if GENV.SPRB_GIZLE == nil then GENV.SPRB_GIZLE = true end
    local gB; local function gY() gB.Text = L("KURARKEN G\u{0130}ZLE: ", "HIDE WHILE BUILDING: ", "OCULTAR AL CONSTRUIR: ") .. (GENV.SPRB_GIZLE and L("A\u{00C7}IK", "ON", "S\u{00CD}") or L("KAPALI", "OFF", "NO")) end
    gB = bt(r4, 0, 1, "", DRK, function() GENV.SPRB_GIZLE = not GENV.SPRB_GIZLE; pcall(function() writefile("SPRB_Placer_gizle.txt", GENV.SPRB_GIZLE and "1" or "0") end); if not GENV.SPRB_GIZLE then task.spawn(GENV.SPRB_H.goster) end gY() end); gY()
    -- SURUS sayfasi
    local sf = Instance.new("ScrollingFrame", page4); sf.Size = UDim2.new(1, -8, 1, -8); sf.Position = UDim2.new(0, 4, 0, 4); sf.BackgroundTransparency = 1; sf.BorderSizePixel = 0; sf.CanvasSize = UDim2.new(0, 0, 0, 0); sf.AutomaticCanvasSize = Enum.AutomaticSize.Y; sf.ScrollBarThickness = 4
    local sBox = mkBox(sf, 1)
    local sm = row(sBox, 1, 30)
    local function setMode(f) K.fol = f or nil; if SR.mode then SR.mode(f) end; if K.state then K.state() end end
    local bA = bt(sm, 0, 0.42, L("S\u{00DC}R", "DRIVE", "CONDUCIR"), GRN, function() setMode(false) end)
    local bB = bt(sm, 0.42, 0.46, L("BEN\u{0130} TAK\u{0130}P ET", "FOLLOW ME", "S\u{00CD}GUEME"), DRK, function() setMode(true) end)
    local R2 = bt(sm, 0.88, 0.12, "\u{21BB}", BLU, function() K.refresh() end)
    local sT = lab(row(sBox, 2, 18), 0, 1, 11)
    -- takip yuksekligi: sayi yazilir
    local fr = row(sBox, 3, 28); fr.Visible = false
    local fl = lab(fr, 0, 0.56, 11); fl.Text = L("Kafamdan y\u{00FC}kseklik (stud):", "Height above my head (studs):", "Altura sobre m\u{00ED} (studs):")
    local fb = Instance.new("TextBox", fr); fb.Position = UDim2.new(0.7, 0, 0, 0); fb.Size = UDim2.new(0.14, 0, 1, 0); fb.BackgroundColor3 = Color3.fromRGB(35, 38, 48); fb.TextColor3 = Color3.new(1, 1, 1); fb.Font = Enum.Font.GothamBold; fb.TextSize = 13; fb.Text = tostring(SR.fh); fb.ClearTextOnFocus = false; corner(fb, UDim.new(0, 5))
    bt(fr, 0.57, 0.13, "-", BLU, function() SR.setFH(SR.fh - 1); K.state() end); bt(fr, 0.85, 0.13, "+", BLU, function() SR.setFH(SR.fh + 1); K.state() end)
    fb.FocusLost:Connect(function() local n = tonumber((fb.Text:gsub(",", "."))); if n and n == n then SR.setFH(n) end fb.Text = tostring(SR.fh) end)
    local wr = row(sBox, 4, 28); wr.Visible = false
    bt(wr, 0, 1, L("PENCEREY\u{0130} A\u{00C7}", "SHOW DRIVE WINDOW", "ABRIR VENTANA"), GRN, function() SR.hid = nil; if SR.hud then SR.hud() end; K.state() end)
    local sG = grid(sBox, 5)
    bt(row(sBox, 6, 30), 0, 1, L("KURDUKLARIMI S\u{0130}L", "DELETE MY DRIVE BUILDS", "BORRAR MIS CONSTRUCCIONES"), RED, function() K.del(ofTip("surus")) end)
    SR.yuklendi = function() SR.yuklendi = nil; SR.embed(sBox, 7); K.state() end   -- surus parcasi inince
    local cards = {}
    local function card(par, y, o)
        local b = Instance.new("TextButton", par); b.LayoutOrder = o; b.BackgroundColor3 = DRK; b.BorderSizePixel = 0; b.Text = ""; b.AutoButtonColor = true; corner(b, UDim.new(0, 8))
        local sk = Instance.new("UIStroke", b); sk.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; sk.Thickness = 2; sk.Color = LITE; sk.Transparency = 1
        local function tx(yy, h, size) local t = Instance.new("TextLabel", b); t.BackgroundTransparency = 1; t.Position = UDim2.new(0, 3, 0, yy); t.Size = UDim2.new(1, -6, 0, h); t.Font = Enum.Font.GothamBold; t.TextSize = size; t.TextColor3 = Color3.new(1, 1, 1); t.TextStrokeColor3 = Color3.new(0, 0, 0); t.TextStrokeTransparency = 1; t.TextTruncate = Enum.TextTruncate.AtEnd return t end
        local a, c = tx(8, 18, 11), tx(27, 14, 10); a.Text = TX(y.grup or y.baslik); c.TextColor3 = Color3.fromRGB(200, 205, 215)
        b.MouseButton1Click:Connect(function() if y.tip == "disari" then K.sel = y.grup and pickG(y.grup).ad or y.ad; K.state() else task.spawn(K.tap, y) end end)
        cards[#cards + 1] = {y = y, b = b, sk = sk, a = a, c = c}
    end
    K.state = function()
        local cur = SR.run and K.cur
        for _, e in ipairs(cards) do
            local y = e.y
            if y.grup then y = pickG(y.grup) end
            local _, n = aliveOf(y)
            e.a.Text = TX(e.y.grup or e.y.baslik)
            local mk, tot = building(y) or K.mk == y.ad or (K.yk and K.yk[y.ad]) or false, #y.blocks > 0 and #y.blocks or y.nb or 0
            local drv
            local c, t, on = DRK, tot .. L(" blok", " blocks", " bloques"), false
            if mk then c, t = Color3.fromRGB(150, 105, 35), (tot == 0 or #y.blocks == 0) and L("haz\u{0131}rlan\u{0131}yor...", "preparing...", "preparando...") or n .. "/" .. tot
            elseif y.tip == "surus" and cur == y.ad then c, t, drv = DRK, L("DUR: t\u{0131}kla", "click to STOP", "clic: PARAR"), true
            elseif n > 0 and y.tip == "surus" then c, t = Color3.fromRGB(45, 95, 170), L("DEVAM: t\u{0131}kla", "click to RESUME", "clic: SEGUIR")
            elseif y.gen and not y.mod and tot == 0 then t = L("her sefer yeni", "new every time", "siempre nuevo")
            elseif n > 0 and n >= tot then c, t, on = Color3.fromRGB(35, 140, 75), L("kurulu", "built", "construido"), true
            elseif y.gen and not y.mod and n == 0 then t = L("her sefer yeni", "new every time", "siempre nuevo")
            elseif n > 0 then c, t = Color3.fromRGB(150, 105, 35), n .. "/" .. tot .. L(" eksik", " missing", " faltan") end
            e.b.BackgroundColor3 = c; e.c.Text = t; e.on = on
            e.a.TextStrokeTransparency = on and 0.45 or 1; e.c.TextStrokeTransparency = on and 0.6 or 1
            local sel = y.tip == "disari" and K.sel == y.ad
            e.sk.Color = on and LITE or drv and Color3.new(1, 1, 1) or Color3.fromRGB(90, 160, 240)
            if not on then e.sk.Transparency = (sel or drv) and 0 or 1 end
            e.sk.Thickness = drv and 1 or sel and 3 or 2
        end
        local ys; for _, y in ipairs(K.p.l) do if y.ad == K.sel then ys = y end end
        do
            local vs, sn = {}, {}
            if ys and ys.grup then pickG(ys.grup); for _, y in ipairs(K.p.l) do if y.grup == ys.grup and y.hal and not sn[y.hal] then sn[y.hal] = true; vs[#vs + 1] = y.hal end end end
            rH.Visible = #vs > 1
            for i = 1, 4 do hB[i].Visible = vs[i] ~= nil; hB[i].Size = UDim2.new(1 / math.max(1, #vs), -4, 1, 0); hB[i].Position = UDim2.new((i - 1) / math.max(1, #vs), 1, 0, 0); if vs[i] then hB[i]:SetAttribute("h", vs[i]); hB[i].Text = TX(vs[i]); hB[i].BackgroundColor3 = ys.hal == vs[i] and GRN or DRK end end
            rT.Visible = ys ~= nil and (ys.tuz ~= nil or ys.har ~= nil)
            local gn = ys ~= nil and ys.gen ~= nil and ys.tuz ~= false and #ys.gen == 1; kB.Visible = gn
            kB.Text = GENV.SPRB_SADE and L("SADE (hızlı)", "SIMPLE (fast)", "SIMPLE") or L("KALİTELİ", "DETAILED", "DETALLADO"); kB.BackgroundColor3 = GENV.SPRB_SADE and DRK or Color3.fromRGB(120, 80, 170)
            vB.Visible = gn; vB.Text = GENV.SPRB_TAVSIZ and L("TAVAN KAPALI", "ROOF OFF", "SIN TECHO") or L("TAVAN A\u{00C7}IK", "ROOF ON", "CON TECHO"); vB.BackgroundColor3 = GENV.SPRB_TAVSIZ and DRK or Color3.fromRGB(50, 110, 150)
            local g4 = gn and 0.25 or 0.5; tB.Size = UDim2.new(g4, -4, 1, 0); kB.Size = UDim2.new(0.25, -4, 1, 0); kB.Position = UDim2.new(0.5, 1, 0, 0); mB.Size = UDim2.new(g4, -4, 1, 0); mB.Position = UDim2.new(gn and 0.75 or 0.5, 1, 0, 0)
            tB.Visible = ys ~= nil and ys.tuz ~= nil; mB.Visible = ys ~= nil and ys.har ~= nil
            if ys then
                tB.Text = ys.tuz and L("TUZAK A\u{00C7}IK", "TRAPS ON", "TRAMPAS S\u{00CD}") or L("TUZAK KAPALI", "TRAPS OFF", "TRAMPAS NO"); tB.BackgroundColor3 = ys.tuz and Color3.fromRGB(150, 70, 30) or DRK
                local on = K.moving(ys) and not SR.mv.pau
                mB.Text = K.hm and "..." or on and L("HAREKET\u{0130} DURDUR", "STOP MOTION", "PARAR MOVIMIENTO") or L("HAREKET\u{0130} BA\u{015E}LAT", "START MOTION", "MOVIMIENTO"); mB.BackgroundColor3 = on and RED or GRN
            end
        end
        mT.Text = ys and L("Se\u{00E7}ili: ", "Selected: ", "Elegido: ") .. TX(ys.baslik) or L("Bir map se\u{00E7}", "Pick a map", "Elige un mapa")
        if ys and ys.hal then mT.Text = mT.Text .. " " .. TX(ys.hal) .. ((#ys.blocks > 0 or ys.nb) and " | " .. (#ys.blocks > 0 and #ys.blocks or ys.nb) .. L(" blok", " blocks", " bloques") or "") end
        if #K.p.l == 0 then mT.Text = K.busy and L("Liste indiriliyor...", "Downloading list...", "Descargando...") or L("Liste yok, \u{21BB} bas", "No list, press \u{21BB}", "Sin lista, pulsa \u{21BB}") end
        if SR.labPanel and not K.pan then K.pan = SR.labPanel(mBox, 7) end
        if K.pan then K.pan.Visible = ys ~= nil and ys.gen ~= nil and ys.tuz ~= false and #ys.gen == 1 end
        bA.BackgroundColor3 = K.fol and DRK or GRN; bB.BackgroundColor3 = K.fol and GRN or DRK
        fr.Visible = K.fol == true; if not fb:IsFocused() then fb.Text = tostring(math.floor(SR.fh * 10 + 0.5) / 10) end
        wr.Visible = (SR.P and SR.hid) and true or false
        local mt = matOf({tip = "surus"})
        local sm_ = SR.mod and SR.mod.Surus
        sT.Text = not SR.go and (sm_ and sm_.bekle and L("S\u{00FC}r\u{00FC}\u{015F} indiriliyor...", "Downloading drive part...", "Descargando...") or L("S\u{00FC}r\u{00FC}\u{015F} hen\u{00FC}z inmedi", "Drive part not loaded yet", "A\u{00FA}n sin cargar")) or mt and L("Malzeme: ", "Material: ", "Material: ") .. mt or L("Malzeme: yap\u{0131}n\u{0131}n kendisi", "Material: original", "Material: original")
        R1.Text = K.busy and "..." or "\u{21BB}"; R2.Text = R1.Text
    end
    draw = function()
        for _, e in ipairs(cards) do pcall(function() e.b:Destroy() end) end
        cards = {}
        local sn = {}
        for i, y in ipairs(K.p.l) do if not (y.grup and sn[y.grup]) and (y.grup or y.tuz ~= false) then if y.grup then sn[y.grup] = true end card(y.tip == "surus" and sG or mG, y, i) end end
        K.state()
    end
    -- onceki acilistan kalan bloklari tani
    K.tani = function()
        local by, r, g = {}, infBlocks(), {}; for _, y in ipairs(K.p.l) do by[y.ad] = y end
        for _, m in ipairs(r and r:GetChildren() or {}) do
            local ad, i = tostring(m:GetAttribute("SPRBYapi") or ""):match("^([%w_%-]+):(%d+)$")
            local y = ad and by[ad]; i = tonumber(i)
            if y and not K.live[ad] and m:FindFirstChild("PPart") then g[ad] = g[ad] or {}; g[ad][i] = m end
        end
        for ad, l in pairs(g) do
            local y = by[ad]
            if y.gen and #y.blocks == 0 and type(K.sd[ad]) == "table" then K.uret(y, K.sd[ad]) elseif y.uz and #y.blocks == 0 then K.indir(y) end
            if #y.blocks > 0 and not K.live[ad] then
                frameOf(y)
                local v = {c = {}}
                for i, m in pairs(l) do if y.blocks[i] and y.blocks[i].n == m.Name or (y.blocks[i] and y.tip == "surus") then v.c[i] = m; if not v.base and not y.blocks[i].k then v.base = m.PPart.CFrame * y.rel[i]:Inverse() end end end
                if v.base then K.live[ad] = v end
            end
        end
        if K.state then K.state() end
    end
    draw()
    task.spawn(function() pcall(K.tani) end)
    SR.hook = function() if K.state then K.state() end end
    log(string.format("YAPI LISTESI | %d yapi (surum %d)", #K.p.l, K.p.surum))
    task.spawn(function() if #K.p.l > 0 then task.wait(2) end; local n = #K.p.l; K.refresh(true); if n == 0 and #K.p.l > 0 then pcall(K.tani) end end)   -- acilista bir kez
    task.spawn(function()   -- durum + yesil parlama
        local t = 0
        while gui.Parent do
            task.wait(0.07); t = t + 0.07
            if not page4.Visible then if SR.leave then SR.leave() end
            elseif frame.Visible and not SR.go and not K.sq then K.sq = true; task.spawn(GENV.SPRB_NEED, "Surus") end   -- sekme acilinca iner
            if frame.Visible and (page.Visible or page4.Visible) then
                if t > 0.7 then t = 0; pcall(K.state) end
                local v = 0.35 + 0.35 * math.sin(os.clock() * 4)
                for _, e in ipairs(cards) do if e.on then e.sk.Transparency = v end end
            end
        end
    end)
end)()

-- ===== HIZ DUGMESI (BLOKLAR sayfasi) + alttaki soru cubugu =====
;(function()
    local L = GENV.SPRB_L
    -- ekranin altindaki soru cubugu: yazi + dugmeler; bos cagri kapatir
    local tbar
    GENV.SPRB_TBAR = function(txt, btns)
        if tbar then pcall(function() tbar:Destroy() end); tbar = nil end
        if not txt then return end
        tbar = Instance.new("Frame", gui); tbar.AnchorPoint = Vector2.new(0.5, 1); tbar.Position = UDim2.new(0.5, 0, 1, -110); tbar.Size = UDim2.new(0, 320, 0, 74); tbar.BackgroundColor3 = Color3.fromRGB(25, 25, 33); tbar.BorderSizePixel = 0; tbar.Active = true; tbar.ZIndex = 50; corner(tbar, UDim.new(0, 8))
        local t = Instance.new("TextLabel", tbar); t.Size = UDim2.new(1, -12, 0, 26); t.Position = UDim2.new(0, 6, 0, 3); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBold; t.TextSize = 13; t.TextColor3 = Color3.new(1, 1, 1); t.TextWrapped = true; t.Text = txt; t.ZIndex = 51
        for i, e in ipairs(btns) do
            local b = Instance.new("TextButton", tbar); b.Size = UDim2.new(1 / #btns, -10, 0, 36); b.Position = UDim2.new((i - 1) / #btns, 5, 0, 32); b.BackgroundColor3 = e[2]; b.BorderSizePixel = 0; b.Font = Enum.Font.GothamBold; b.TextSize = 14; b.TextColor3 = Color3.new(1, 1, 1); b.Text = e[1]; b.ZIndex = 51; corner(b, UDim.new(0, 6))
            b.MouseButton1Click:Connect(function() task.spawn(e[3]) end)
        end
    end
    GENV.SPRB_HIZ = function()   -- 1..5 sirayla; Ozel yoksa atlanir
        local i = (GENV.SPRB_SPDI or 2) % 5 + 1
        if i == 5 and not GENV.SPRB_SPDPRE[5] then i = 1 end
        GENV.SPRB_SPDSET(i); GENV.SPRB_ETA.saveStat()
    end
    GENV.SPRB_SPDREF = function()
        local N = {L("G\u{00DC}VENL\u{0130}", "SAFE", "SEGURO"), L("DENGEL\u{0130}", "BALANCED", "EQUILIBRADO"), L("HIZLI", "FAST", "R\u{00C1}PIDO"), L("\u{00C7}OK HIZLI (deneme)", "VERY FAST (trial)", "MUY R\u{00C1}PIDO (prueba)"), L("\u{00D6}ZEL (alttan ayarla)", "CUSTOM (set below)", "PERSONAL (abajo)")}
        local b = GENV.SPRB_HIZB; if b then b.Text = L("HIZ: ", "SPEED: ", "VEL: ") .. tostring(N[GENV.SPRB_SPDI] or "?"):gsub(" %(.-%)", "") end
    end
    GENV.SPRB_SPDREF()
end)()

-- ===== OTOMATIK BAGLAMA: kontrol (dugme/salter/kol/koltuk) sec -> isaretli turdeki BUTUN esyalar ona baglanir =====
-- Oyunun bicimi (otobuild'den): BindTool.RF({Islem = {hedefin Bind IntValue'lari}}, {kontrol}, {} , false, false)
;(function()
    local L = GENV.SPRB_L
    local B = {ctl = nil, hl = nil, sel = {}, items = {}, tmp = setmetatable({}, {__mode = "k"}), boxes = {}, chunk = true, auto = false, pend = {}, conf = 0}
    GENV.SPRB_BIND = B
    pcall(function()
        local ev = WS:FindFirstChild("UpdateControllerBindingInfo")
        if ev and ev:IsA("RemoteEvent") then table.insert(conns, ev.OnClientEvent:Connect(function() B.conf = B.conf + 1 end)) end
    end)
    local function root() return WS:FindFirstChild("Blocks") and WS.Blocks:FindFirstChild(LP.Name) end
    local function bindVals(m)
        local out = {}
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("IntValue") and d.Name:sub(1, 4) == "Bind" and d.Name ~= "Bind" then out[#out + 1] = d end
        end
        return out
    end
    -- YON: "iki" hepsi | "duz" ileri/sag | "ters" geri/sol (tek islemli esyada fark etmez)
    B.dir = "iki"
    local function dirVals(m)
        local l = bindVals(m)
        if B.dir == "iki" then return l end
        local by = {}
        for _, v in ipairs(l) do by[v.Name] = v end
        local v
        for _, n in ipairs(B.dir == "duz" and {"BindUp", "BindForward", "BindRight"} or {"BindDown", "BindBackward", "BindLeft"}) do v = v or by[n] end
        return v and {v} or l
    end
    local function actOf(bindName, tname)
        local pis = tname:find("Piston") ~= nil
        if bindName == "BindUp" then return pis and "Push" or "Forward" end
        if bindName == "BindDown" then return pis and "Pull" or "Backward" end
        if bindName == "BindFire" or bindName == "BindActivate" then return "Activate" end
        return (bindName:gsub("^Bind", ""))
    end
    -- koyma sirasinda gelen gecici Servo (placer tasiyicisi) baglanmaz
    local function isTmp(m)
        if not GENV.SPRB_ISCAR(m.Name) then return false end
        if (busy or GENV.SPRB_SURON) and B.tmp[m] then return true end
        local z, pv = myZone(), pivotPos(m)
        return (z and pv and z.CFrame:PointToObjectSpace(pv).Y > STAGE_Y - 10) and true or false
    end
    local function bindable(m) return m ~= B.ctl and m:FindFirstChild("PPart") ~= nil and not isTmp(m) and #bindVals(m) > 0 end
    -- arsadaki baglanabilir turler: ad -> {esyalar}
    local function scanTypes()
        local r = root(); local t, no = {}, {}
        if not r then return t end
        for _, m in ipairs(r:GetChildren()) do
            -- malzeme bloklari tek tek taranmaz: ayni addan ilki baglanamiyorsa o ad atlanir (binlerce blokta kasmasin)
            if not no[m.Name] then
                if m.Name:sub(-5) == "Block" and #bindVals(m) == 0 then no[m.Name] = true
                elseif bindable(m) then t[m.Name] = t[m.Name] or {}; table.insert(t[m.Name], m) end
            end
        end
        return t
    end
    -- baglama istegi gonder (tur basina; 250'lik paket ya da TEK istekte hepsi)
    local sendBind
    sendBind = function(models, tname, again)
        local ctl = B.ctl
        if not (ctl and ctl.Parent) then notify(L("\u{00D6}nce kontrol se\u{00E7}", "Pick a controller first", "Elige control")) return 0 end
        local bt = findTool("BindTool")
        if not bt then log("BAGLA | BindTool yok") notify(GENV.SPRB_L("BindTool yok", "No BindTool", "Falta BindTool")) return 0 end
        ensure("BindTool"); task.wait(0.05)   -- SPRB_Bagla elde kalir
        local rf = bt:FindFirstChild("RF")
        if not rf then log("BAGLA | BindTool.RF yok") return 0 end
        local size = B.chunk and 250 or #models
        local okN, reqN, c0 = 0, 0, B.conf
        local lost = {}
        local t0 = os.clock()
        for s0 = 1, #models, size do
            local a1 = {}
            local cnt = 0
            for k = s0, math.min(s0 + size - 1, #models) do
                local m = models[k]
                if m.Parent then
                    for _, v in ipairs(dirVals(m)) do
                        local an = actOf(v.Name, tname)
                        a1[an] = a1[an] or {}
                        table.insert(a1[an], v)
                    end
                    cnt = cnt + 1
                end
            end
            if cnt > 0 then
                reqN = reqN + 1
                local done, ok, res, err = false
                task.spawn(function() ok, err = pcall(function() res = rf:InvokeServer(a1, {ctl}, {}, false, false) end); done = true end)
                local tw = os.clock()
                while not done and os.clock() - tw < 25 and not GENV.SPRB_HALT do task.wait(0.03) end   -- cevap gelmeden siradaki paket gitmez
                if ok then okN = okN + cnt end
                local acts = {}
                for an, l in pairs(a1) do acts[#acts + 1] = an .. " x" .. #l end
                table.sort(acts)
                log(string.format("  BAGLA istek %d | %s -> %s: %s | %s", reqN, ctl.Name, tname, table.concat(acts, ", "), done and (ok and ("cevap " .. tostring(res)) or ("HATA " .. tostring(err))) or "25 sn cevapsiz"))
                if not done then for k = s0, math.min(s0 + size - 1, #models) do lost[#lost + 1] = models[k] end end
            end
        end
        task.wait(0.3)
        if #lost > 0 and not again and B.linked then   -- cevap gelmeyenler: okunabiliyorsa sadece bagli olmayanlar bir kere daha
            local okL, ln = pcall(B.linked)
            local seen, rest = 0, {}
            for _, m in ipairs(models) do if okL and ln[m] then seen = seen + 1 end end
            for _, m in ipairs(lost) do if m.Parent and okL and not ln[m] then rest[#rest + 1] = m end end
            log(string.format("BAGLA | cevapsiz %d | okunan bagli %d, bagli olmayan %d -> %s", #lost, seen, #rest, seen == 0 and "baglar okunamiyor, tekrar gonderilmedi" or #rest == 0 and "hepsi baglanmis" or "tekrar gonderiliyor"))
            if seen > 0 then okN = okN + #lost - #rest; if #rest > 0 then okN = okN + sendBind(rest, tname, true) end end
        end
        log(string.format("BAGLA | %s -> %s: %d/%d (%d istek, %s) | sunucu onayi %d | %.1f sn", ctl.Name, tname, okN, #models, reqN, B.chunk and "250'lik paket" or "TEK istek", B.conf - c0, os.clock() - t0))
        return okN
    end
    -- secilenler: ad -> {esyalar} (isaretli turler + tek tek secilenler)
    local function chosen(types)
        local by, nT, nE = {}, 0, 0
        for tn, l in pairs(types or scanTypes()) do
            local o = {}
            for _, m in ipairs(l) do if B.sel[tn] or B.items[m] then o[#o + 1] = m end end
            if #o > 0 then by[tn] = o; nT = nT + 1; nE = nE + #o end
        end
        return by, nT, nE
    end
    -- BAGLA MODU acikken is bitince BindTool elde kalmasin (tiklar oyunun aracina gitmesin)
    local function dropTool() if not busy then pcall(function() local t = LP.Character:FindFirstChild("BindTool"); if t then t.Parent = LP.Backpack end end) end end
    local function bindSelected()
        if B.run then notify(L("Ba\u{011F}lama s\u{00FC}r\u{00FC}yor, bekle", "Binding in progress", "Enlace en curso")) return end
        if not (B.ctl and B.ctl.Parent) then notify(L("\u{00D6}nce kontrol se\u{00E7}", "Pick a controller first", "Elige control")) return end
        local by, nT = chosen()
        if nT == 0 then notify(L("\u{00D6}nce e\u{015F}ya se\u{00E7}", "Pick items first", "Elige objetos")) return end
        B.run = true
        local tot = 0
        local ok, err = pcall(function() for tn, l in pairs(by) do tot = tot + sendBind(l, tn) end end)
        B.run = nil
        dropTool()
        task.delay(1, function() if gui.Parent then pcall(function() B.showLinks() end) end end)
        if not ok then log("BAGLA HATA: " .. tostring(err)) end
        notify(L("Ba\u{011F}land\u{0131}: ", "Bound: ", "Enlazado: ") .. tot)
    end
    -- PANEL
    local bf = Instance.new("Frame", gui); bf.Name = "SPRB_Bind"
    bf.Size = UDim2.new(0, 250, 0, 432); bf.Position = UDim2.new(0, 320, 0, 12); bf.BackgroundColor3 = Color3.fromRGB(18, 18, 22); bf.BackgroundTransparency = 0.08
    bf.Active = true; bf.Draggable = true; bf.Visible = false
    corner(bf, UDim.new(0, 8))
    local function label(y, h, size, col)
        local l = Instance.new("TextLabel", bf); l.Size = UDim2.new(1, -16, 0, h); l.Position = UDim2.new(0, 8, 0, y); l.BackgroundTransparency = 1
        l.Font = Enum.Font.GothamBold; l.TextSize = size; l.TextColor3 = col; l.TextXAlignment = Enum.TextXAlignment.Left; l.TextTruncate = Enum.TextTruncate.AtEnd
        return l
    end
    local ttl = label(4, 24, 13, Color3.fromRGB(150, 220, 150)); ttl.Text = L("\u{1F517} SPRB BA\u{011E}LA", "\u{1F517} SPRB BIND", "\u{1F517} SPRB ENLACE")
    local x = Instance.new("TextButton", bf); x.Size = UDim2.new(0, 24, 0, 22); x.Position = UDim2.new(1, -28, 0, 4); x.Text = "X"; x.BackgroundColor3 = Color3.fromRGB(110, 40, 40); x.TextColor3 = Color3.new(1, 1, 1); x.Font = Enum.Font.GothamBold; corner(x, UDim.new(0, 4))
    local function btn(y, txt, col, half)
        local b = Instance.new("TextButton", bf); b.BackgroundColor3 = col
        b.Size = half and UDim2.new(0.5, -10, 0, 26) or UDim2.new(1, -16, 0, 26)
        b.Position = UDim2.new(half == 2 and 0.5 or 0, half == 2 and 2 or 8, 0, y)
        b.TextColor3 = Color3.new(1, 1, 1); b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.Text = txt; corner(b, UDim.new(0, 5)); return b
    end
    local function scroll(y, h)
        local f = Instance.new("ScrollingFrame", bf); f.Size = UDim2.new(1, -16, 0, h); f.Position = UDim2.new(0, 8, 0, y); f.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
        f.CanvasSize = UDim2.new(0, 0, 0, 0); f.AutomaticCanvasSize = Enum.AutomaticSize.Y; f.ScrollBarThickness = 4; f.BorderSizePixel = 0
        local ll = Instance.new("UIListLayout", f); ll.Padding = UDim.new(0, 2); ll.SortOrder = Enum.SortOrder.Name
        return f
    end
    local ctlL = label(30, 16, 11, Color3.fromRGB(150, 255, 170))
    local pick = btn(48, L("ba\u{015F}ka blo\u{011F}u kontrol yap", "use another block as controller", "otro bloque como control"), Color3.fromRGB(50, 70, 110)); pick.Size = UDim2.new(1, -16, 0, 20); pick.TextSize = 11
    local linkT = label(72, 16, 11, Color3.fromRGB(255, 190, 110))
    local linkF = scroll(88, 48)
    local selL = label(140, 16, 11, Color3.fromRGB(140, 190, 255))
    local selF = scroll(158, 62)
    local dirB = {}
    for i, d in ipairs({{"ters", "\u{25C0} " .. L("ters", "back", "atr\u{00E1}s")}, {"iki", L("ikisi", "both", "ambos")}, {"duz", L("d\u{00FC}z \u{25B6}", "fwd \u{25B6}", "adel. \u{25B6}")}}) do
        local b = btn(225, d[2], Color3.fromRGB(45, 48, 60)); b.Size = UDim2.new(1 / 3, -8, 0, 24); b.Position = UDim2.new((i - 1) / 3, 6, 0, 225); dirB[d[1]] = b
    end
    local allL = label(253, 16, 11, Color3.fromRGB(190, 190, 200)); allL.Text = L("Arsadaki t\u{00FC}rler (t\u{0131}kla: hepsini ekle)", "Types on plot (click: add all)", "Tipos (clic: agregar todo)")
    local list = scroll(270, 62)
    local unB = btn(337, L("ba\u{011F}l\u{0131} olmayanlar\u{0131} se\u{00E7}", "select unbound items", "elegir no enlazados"), Color3.fromRGB(120, 80, 30)); unB.Size = UDim2.new(1, -16, 0, 22); unB.TextSize = 11
    local tkB = btn(364, "", Color3.fromRGB(60, 62, 74)); tkB.Size = UDim2.new(1, -16, 0, 26); tkB.TextTruncate = Enum.TextTruncate.AtEnd
    local goB = btn(396, L("\u{1F517} BA\u{011E}LA", "\u{1F517} BIND", "\u{1F517} ENLAZAR"), Color3.fromRGB(40, 120, 70), 1)
    local clrB = btn(396, L("TEM\u{0130}ZLE", "CLEAR", "LIMPIAR"), Color3.fromRGB(110, 60, 40), 2)
    local function setTxt()
        ctlL.Text = (B.ctl and B.ctl.Parent) and (L("Kontrol: ", "Controller: ", "Control: ") .. B.ctl.Name) or L("Kontrol se\u{00E7}ilmedi (d\u{00FC}\u{011F}me/\u{015F}alter/koltu\u{011F}a t\u{0131}kla)", "No controller (click a button/switch/seat)", "Sin control (haz clic en uno)")
        pick.BackgroundColor3 = GENV.SPRB_BINDPICK and Color3.fromRGB(150, 110, 40) or Color3.fromRGB(50, 70, 110)
        for k, b in pairs(dirB) do b.BackgroundColor3 = k == B.dir and Color3.fromRGB(60, 110, 190) or Color3.fromRGB(45, 48, 60) end
    end
    local function row(par, nm, txt, col)
        local b = Instance.new("TextButton", par); b.Name = nm; b.Size = UDim2.new(1, -6, 0, 20); b.Font = Enum.Font.Code; b.TextSize = 11
        b.TextXAlignment = Enum.TextXAlignment.Left; b.TextColor3 = Color3.new(1, 1, 1); b.TextTruncate = Enum.TextTruncate.AtEnd; b.BackgroundColor3 = col; b.BorderSizePixel = 0; b.Text = txt
        return b
    end
    local refresh
    local function dropType(tn)
        B.sel[tn] = nil
        for m in pairs(B.items) do if m.Name == tn then B.items[m] = nil end end
    end
    refresh = function()
        for m in pairs(B.items) do if not m.Parent then B.items[m] = nil end end
        for _, f in ipairs({selF, list}) do for _, c in ipairs(f:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end end
        for _, s in ipairs(B.boxes) do pcall(function() s:Destroy() end) end
        B.boxes = {}
        local types = scanTypes()
        for tn in pairs(B.sel) do types[tn] = types[tn] or {} end   -- isaretli ama arsada henuz yok (oto-bagla icin kalir)
        local by, nT, nE = chosen(types)
        selL.Text = string.format(L("BA\u{011E}LANACAKLAR: %d t\u{00FC}r, %d e\u{015F}ya", "TO BIND: %d types, %d items", "A ENLAZAR: %d tipos, %d objetos"), nT, nE)
        for tn, l in pairs(types) do
            local n = by[tn] and #by[tn] or 0
            if B.sel[tn] or n > 0 then
                local b = row(selF, tn, " \u{2715} " .. tn .. "  " .. n .. "/" .. #l, Color3.fromRGB(45, 65, 100))
                b.MouseButton1Click:Connect(function() dropType(tn); refresh() end)
            else
                local b = row(list, tn, " + " .. tn .. " (" .. #l .. ")", Color3.fromRGB(40, 40, 48))
                b.MouseButton1Click:Connect(function() B.sel[tn] = true; refresh() end)
            end
            for _, m in ipairs(by[tn] or {}) do   -- mavi cerceve (en fazla 150, kasmasin)
                if #B.boxes >= 150 then break end
                local s = Instance.new("SelectionBox"); s.Adornee = m; s.LineThickness = 0.04; s.Color3 = Color3.fromRGB(90, 160, 255); s.Transparency = 0.3; s.Parent = ghostFolder
                B.boxes[#B.boxes + 1] = s
            end
        end
    end
    -- GERCEK BAGLANTI: kontrol ile esya arasindaki ObjectValue (iki yonde de) okunur; elle baglananlar da cikar
    local function hardCtl(m) local n = m.Name:lower(); return n:find("button") or n:find("lever") or n:find("switch") or (n:find("seat") and (m:FindFirstChildWhichIsA("VehicleSeat", true) or n ~= "seat")) or n:find("remotecontrol") end
    local function softCtl(m) local n = m.Name:lower(); return n:find("sensor") or n:find("gate") or n:find("delay") end   -- hem kontrol hem hedef olabilir
    local function links(only)   -- only: tek kontrol; yoksa butun kontroller. donus: {esya = true}
        local r, out, ov = root(), {}, 0
        if not r then return out, 0 end
        local function top(v) while v and v.Parent and v.Parent ~= r do v = v.Parent end return v and v.Parent == r and v or nil end
        local function isC(m) if only then return m == only end return m == B.ctl or hardCtl(m) or softCtl(m) end
        local no = {}
        for _, m in ipairs(r:GetChildren()) do
            if not no[m.Name] then
                local c0, bv = isC(m), #bindVals(m) > 0
                if not c0 and not bv and m.Name:sub(-5) == "Block" then no[m.Name] = true
                elseif c0 or bv then
                    for _, d in ipairs(m:GetDescendants()) do
                        if d:IsA("ObjectValue") and d.Value then
                            local t = top(d.Value)
                            if t and t ~= m then
                                if c0 then ov = ov + 1; if #bindVals(t) > 0 then out[t] = true end end
                                if bv and isC(t) then out[m] = true end
                            end
                        end
                    end
                end
            end
        end
        return out, ov
    end
    local function clearLinks() for _, s in ipairs(B.lboxes or {}) do pcall(function() s:Destroy() end) end B.lboxes = {} end
    local function showLinks()
        clearLinks()
        for _, c in ipairs(linkF:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
        if not (B.ctl and B.ctl.Parent) then linkT.Text = L("BA\u{011E}LI: \u{00F6}nce kontrol se\u{00E7}", "BOUND: pick a controller", "ENLAZADO: elige control") return end
        local ln, ov = links(B.ctl)
        local cnt, tot = {}, 0
        for m in pairs(ln) do
            cnt[m.Name] = (cnt[m.Name] or 0) + 1; tot = tot + 1
            if GENV.SPRB_BINDMODE and #B.lboxes < 150 then
                local s = Instance.new("SelectionBox"); s.Adornee = m; s.LineThickness = 0.03; s.Color3 = Color3.fromRGB(255, 150, 40); s.Transparency = 0.35; s.Parent = ghostFolder
                B.lboxes[#B.lboxes + 1] = s
            end
        end
        linkT.Text = string.format(L("%s'e BA\u{011E}LI: %d", "BOUND to %s: %d", "ENLAZADO a %s: %d"), B.ctl.Name, tot)
        local names = {}
        for tn, k in pairs(cnt) do row(linkF, tn, " " .. tn .. "  " .. k, Color3.fromRGB(95, 65, 30)); names[#names + 1] = tn .. " " .. k end
        table.sort(names)
        log(string.format("BAGLI LISTE | %s -> %s | kontroldeki ObjectValue %d", B.ctl.Name, #names > 0 and table.concat(names, ", ") or "YOK", ov))
        if tot == 0 and not B.dumped then   -- teshis: bir kez kontrolun icindekileri yaz (oyun bilgiyi baska yerde tutuyorsa gorelim)
            B.dumped = true
            local t = {}
            for _, d in ipairs(B.ctl:GetDescendants()) do if d:IsA("ValueBase") and #t < 25 then t[#t + 1] = d.ClassName .. ":" .. d.Name .. "=" .. tostring(d.Value) end end
            log("BAGLI LISTE teshis | " .. B.ctl.Name .. " | " .. table.concat(t, ", "))
        end
    end
    local function setCtl(m)
        if B.hl then pcall(function() B.hl:Destroy() end) B.hl = nil end
        B.ctl = m
        if m then
            B.items[m] = nil
            local hl = Instance.new("Highlight"); hl.Adornee = m; hl.FillColor = Color3.fromRGB(90, 255, 120); hl.OutlineColor = Color3.fromRGB(90, 255, 120)
            hl.FillTransparency = 0.82; hl.OutlineTransparency = 0.55; hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = ghostFolder   -- cok hafif yesil, sadece bizim ekranda
            B.hl = hl
            log("BAGLA | kontrol secildi: " .. m.Name)
        end
        setTxt(); refresh(); showLinks()
    end
    local function setMode(on)
        on = on and true or nil
        if on == GENV.SPRB_BINDMODE then return end
        GENV.SPRB_BINDMODE = on
        GENV.SPRB_BINDPICK = nil
        bf.Visible = on == true
        if on then
            notify(L("\u{00D6}nce d\u{00FC}\u{011F}meye, sonra e\u{015F}yalara t\u{0131}kla. \u{00C7}ift t\u{0131}k: hepsi, s\u{00FC}r\u{00FC}kle: kutu", "Bind mode: click = 1 item, double = all of type", "Clic = 1, doble = todo el tipo"))
        else
            for _, s in ipairs(B.boxes) do pcall(function() s:Destroy() end) end
            B.boxes = {}; clearLinks()
        end
        log("SPRB_BAGLA | " .. (on and "ACIK" or "KAPALI"))
        setTxt(); if on then refresh(); showLinks() end
    end
    -- Sensor / Gate / Delay: kontrol secili degilse kontrol olur, seciliyse baglanacak esya sayilir
    local function isCtl(m) return hardCtl(m) or (softCtl(m) and (not (B.ctl and B.ctl.Parent) or #bindVals(m) == 0)) end
    local function modelAt()
        local r, m = root(), nil
        -- kendi isini: hayalet / onizleme / karakter araya girmesin
        local ur = mouse.UnitRay
        local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = {ghostFolder, preview or ghostFolder, LP.Character or ghostFolder}
        local hit = ur and WS:Raycast(ur.Origin, ur.Direction * 3000, rp)
        m = hit and hit.Instance or mouse.Target
        while m and r and m.Parent ~= r do m = m.Parent end
        if m and r and m.Parent == r and m:FindFirstChild("PPart") and not isTmp(m) then return m end
    end
    local last = {}
    local function onClick(m)
        if not m then return end
        if GENV.SPRB_BINDPICK then GENV.SPRB_BINDPICK = nil; setCtl(m); if GENV.SPRB_OBOX then GENV.SPRB_OBOX.picked() end return end
        if isCtl(m) then setCtl(m) return end
        if m == B.ctl then return end
        if #bindVals(m) == 0 then notify(m.Name .. L(": ba\u{011F}lanamaz", ": not bindable", ": no enlazable")) return end
        local tn, now = m.Name, os.clock()
        if last.m == m and now - last.t < 0.4 then   -- CIFT TIK: butun tur ekle / cikar
            local had = last.full
            last = {}
            dropType(tn)
            if not had then B.sel[tn] = true end
            log(string.format("BAGLA | cift tik: %s hepsi %s", tn, had and "CIKARILDI" or "EKLENDI"))
        else   -- TEK TIK: bu esya ekle / cikar
            last = {m = m, t = now, full = B.sel[tn]}
            if B.sel[tn] then
                B.sel[tn] = nil
                for _, o in ipairs(scanTypes()[tn] or {}) do B.items[o] = (o ~= m) or nil end
            else B.items[m] = (not B.items[m]) or nil end
        end
        refresh()
    end
    -- tik = basip ayni yerde birakmak (kamera cevirmek / kaydirmak secmez)
    local UIS, dn = game:GetService("UserInputService"), nil
    local function isTap(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
    table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
        if gp or not GENV.SPRB_BINDMODE or not isTap(i) then return end
        dn = {p = i.Position, t = os.clock(), m = modelAt(), a = Vector2.new(mouse.X, mouse.Y)}
    end))
    local sf
    local function boxSel(a, z)
        local cam, r = WS.CurrentCamera, root()
        if not (cam and r) then return end
        local x0, x1, y0, y1 = math.min(a.X, z.X), math.max(a.X, z.X), math.min(a.Y, z.Y), math.max(a.Y, z.Y)
        local n, no = 0, {}
        for _, m in ipairs(r:GetChildren()) do
            if not no[m.Name] and m:FindFirstChild("PPart") then
                local v, on = cam:WorldToViewportPoint(m.PPart.Position)
                if on and v.X >= x0 and v.X <= x1 and v.Y >= y0 and v.Y <= y1 then
                    if hardCtl(m) then elseif bindable(m) then if not B.sel[m.Name] then B.items[m] = true end n = n + 1
                    elseif #bindVals(m) == 0 then no[m.Name] = true end
                end
            end
        end
        refresh(); log("SPRB_BAGLA | kutu: " .. n .. " esya secildi"); notify(L("Se\u{00E7}ildi: ", "Selected: ", "Elegidos: ") .. n)
    end
    table.insert(conns, UIS.InputChanged:Connect(function(i)
        if not dn or GENV.SPRB_MOB or i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local z = Vector2.new(mouse.X, mouse.Y)
        if not sf and (z - dn.a).Magnitude > 14 then sf = Instance.new("Frame", gui); sf.BackgroundColor3 = Color3.fromRGB(90, 160, 255); sf.BackgroundTransparency = 0.75; sf.BorderSizePixel = 0; sf.ZIndex = 50 end
        if sf then sf.Position = UDim2.fromOffset(math.min(dn.a.X, z.X), math.min(dn.a.Y, z.Y)); sf.Size = UDim2.fromOffset(math.abs(z.X - dn.a.X), math.abs(z.Y - dn.a.Y)) end
    end))
    table.insert(conns, UIS.InputEnded:Connect(function(i)
        if not dn or not isTap(i) then return end
        local d = dn; dn = nil
        if sf then sf:Destroy(); sf = nil; if GENV.SPRB_BINDMODE then boxSel(d.a, Vector2.new(mouse.X, mouse.Y)) end return end
        if GENV.SPRB_BINDMODE and (i.Position - d.p).Magnitude < 12 and os.clock() - d.t < 0.7 then onClick(d.m) end
    end))
    -- ===== KUCUK OTO-BAGLA KUTUSU: placer'in koydugu kontrol otomatik secilir, sonra (ve once) konan baglanabilir esyalar ona baglanir =====
    ;(function()
        local FN = "SPRB_Placer_otobagla.txt"
        local O = {on = false, q = {}, wait = {}, n = 0, no = {}}
        GENV.SPRB_OBOX = O
        pcall(function() if isfile and isfile(FN) then O.on = readfile(FN) == "1" end end)
        local function show()   -- SPRB_Bagla panelindeki tik
            local has = B.ctl and B.ctl.Parent
            tkB.Text = " " .. (O.on and "\u{2611} " or "\u{2610} ") .. L("Koyunca ba\u{011F}la", "Bind when placed", "Enlazar al colocar") .. (not O.on and "" or O.run and " \u{2022} ..." or has and (" \u{2022} " .. O.n) or (" \u{2022} " .. L("kontrol bekliyor", "waiting", "esperando")))
            tkB.BackgroundColor3 = O.on and Color3.fromRGB(40, 130, 80) or Color3.fromRGB(60, 62, 74)
        end
        O.show = show
        tkB.MouseButton1Click:Connect(function()
            O.on = not O.on; O.q = {}; O.wait = {}
            pcall(function() writefile(FN, O.on and "1" or "0") end)
            log("AYAR | koyunca bagla " .. (O.on and "ACIK" or "KAPALI")); show()
        end)
        O.picked = function() O.n = 0; show() end
        -- placer bir seyi yerine oturtunca cagrilir (elle konan / yuklenen yapi sayilmaz)
        GENV.SPRB_ONPLACED = function(m, job)
            if O.on and m and not (job and (job.existing or job._recSt)) and not O.no[m.Name] then O.q[#O.q + 1] = m end
        end
        local function setLight(m)   -- kontrolu sec, listeleri taramadan
            if B.hl then pcall(function() B.hl:Destroy() end) B.hl = nil end
            if B.ctl ~= m then O.n = 0 end
            B.ctl = m; B.items[m] = nil
            pcall(function()
                local hl = Instance.new("Highlight"); hl.Adornee = m; hl.FillColor = Color3.fromRGB(90, 255, 120); hl.OutlineColor = Color3.fromRGB(90, 255, 120)
                hl.FillTransparency = 0.82; hl.OutlineTransparency = 0.55; hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = ghostFolder
                B.hl = hl
            end)
            log("KOYUNCA BAGLA | kontrol: " .. m.Name)
        end
        O.step = function()   -- koyma bitince: yeni konanlari ayir, kontrole bagla
            if not O.on or busy or B.run then return end
            if #O.q > 0 then
                task.wait(0.6)   -- Bind degerleri yuklensin
                if busy then return end
                local q = O.q; O.q = {}
                local ctl
                for _, m in ipairs(q) do if m.Parent then
                    if hardCtl(m) then ctl = m
                    elseif #bindVals(m) > 0 then O.wait[#O.wait + 1] = m
                    elseif softCtl(m) then if not (B.ctl and B.ctl.Parent) then ctl = ctl or m end
                    else O.no[m.Name] = true end
                end end
                if ctl then setLight(ctl); setTxt() end
            end
            if #O.wait == 0 or not (B.ctl and B.ctl.Parent) then return end
            local by, w = {}, O.wait
            O.wait = {}
            for _, m in ipairs(w) do if m.Parent and m ~= B.ctl then by[m.Name] = by[m.Name] or {}; table.insert(by[m.Name], m) end end
            B.run = true; O.run = true; show()
            local hand
            pcall(function() for _, t in ipairs(LP.Character:GetChildren()) do if t:IsA("Tool") and t.Name ~= "BindTool" and not table.find(TOOLS, t.Name) then hand = t end end end)
            if not hand and GENV.SPRB_HAND and GENV.SPRB_HAND.Parent then hand = GENV.SPRB_HAND end
            local ok, err = pcall(function() for tn, l in pairs(by) do O.n = O.n + sendBind(l, tn) end end)
            B.run = nil; O.run = nil
            if not ok then log("KOYUNCA BAGLA HATA: " .. tostring(err)) end
            if not busy then pcall(function()   -- eldeki arac geri
                local bt = LP.Character:FindFirstChild("BindTool"); if bt then bt.Parent = LP.Backpack end
                if hand and hand.Parent and hand.Parent ~= LP.Character then hum():EquipTool(hand) end
            end) end
            show()
        end
        task.spawn(function() while gui.Parent do pcall(show); local ok, e = pcall(O.step); if not ok then log("KOYUNCA BAGLA HATA: " .. tostring(e)); B.run = nil; O.run = nil end; task.wait(0.5) end end)
        show()
    end)()
    GENV.SPRB_SETBIND = setMode
    B.showLinks = showLinks
    B.linked = function() return links(nil) end
    unB.MouseButton1Click:Connect(function()
        local ln = links(nil)
        local n = 0
        B.sel = {}; B.items = {}
        for _, l in pairs(scanTypes()) do for _, m in ipairs(l) do if not ln[m] and not hardCtl(m) and not softCtl(m) then B.items[m] = true; n = n + 1 end end end
        refresh()
        log("BAGLA | bagli olmayan secildi: " .. n)
        notify(L("Ba\u{011F}l\u{0131} olmayan: ", "Unbound: ", "No enlazados: ") .. n)
    end)
    pick.MouseButton1Click:Connect(function() setMode(true); GENV.SPRB_BINDPICK = true; setTxt(); notify(L("Kontrol blo\u{011F}una t\u{0131}kla", "Click the controller block", "Haz clic en el control")) end)
    for k, b in pairs(dirB) do b.MouseButton1Click:Connect(function() B.dir = k; setTxt(); log("AYAR | baglama yonu " .. k) end) end
    goB.MouseButton1Click:Connect(function() task.spawn(bindSelected) end)
    clrB.MouseButton1Click:Connect(function() B.sel = {}; B.items = {}; refresh() end)
    -- ALET: ele alininca panel acilir, birakilinca kapanir (secim durur)
    local tb = Instance.new("Tool"); tb.Name = "SPRB_Bagla"; tb.RequiresHandle = false; tb.CanBeDropped = false; tb.ToolTip = "SPRB Bagla"
    tb.Parent = LP:FindFirstChild("Backpack") or LP:WaitForChild("Backpack", 5)
    GENV.SPRB_TBIND = tb
    tb.Equipped:Connect(function() setMode(true) end)
    tb.Unequipped:Connect(function() dn = nil; if sf then sf:Destroy(); sf = nil end; setMode(false) end)
    x.MouseButton1Click:Connect(function() if hum() then hum():UnequipTools() end; setMode(false) end)
    -- oto-bagla: yeni konan isaretli tur esyalar 2 sn'de bir toplu baglanir
    task.spawn(function()
        local r
        while gui.Parent do
            local r2 = root()
            if r2 and r2 ~= r then
                r = r2
                table.insert(conns, r.ChildAdded:Connect(function(m)
                    if (busy or GENV.SPRB_SURON) and GENV.SPRB_ISCAR(m.Name) then B.tmp[m] = true end
                    if B.auto and B.ctl and B.sel[m.Name] then B.pend[#B.pend + 1] = m end
                end))
            end
            if B.auto and B.ctl and B.ctl.Parent and #B.pend > 0 and not B.run then
                B.run = true
                task.wait(1)   -- Bind parcalari yuklensin
                local p0 = B.pend; B.pend = {}
                local by = {}
                for _, m in ipairs(p0) do
                    if m.Parent then
                        if (busy or GENV.SPRB_SURON) and GENV.SPRB_ISCAR(m.Name) then B.pend[#B.pend + 1] = m   -- koyma bitmeden Servo baglanmaz (gecici olabilir)
                        elseif bindable(m) then by[m.Name] = by[m.Name] or {}; table.insert(by[m.Name], m) end
                    end
                end
                local okA, eA = pcall(function() for tn, l in pairs(by) do sendBind(l, tn) end end)
                if not okA then log("OTO-BAGLA HATA: " .. tostring(eA)) end
                B.run = nil; dropTool()
            end
            task.wait(2)
        end
    end)
    GENV.SPRB_BINDMODE = nil; GENV.SPRB_BINDPICK = nil
    setTxt()
end)()


-- ===== IKI HAT (hazir yapi): bir tur tasinirken siradakinin bloklari yukarida hazirlanir; servolar bosaldikca siradakine takilir. Once INF. =====
GENV.SPRB_HATON = GENV.SPRB_HATON ~= false
;(function()
    local H = {}; GENV.SPRB_H = H
    local function hc(j) return j.newSize and math.ceil(j.newSize.X * j.newSize.Y * j.newSize.Z / 8) or 1 end
    local function nSv(l) local k = 0; for _, j in ipairs(l) do if not j.bad then local z = j.newSize; k = k + (GENV.SPRB_ORTA2 ~= false and z and (math.max(z.X, z.Y, z.Z) > 35 or z.X * z.Y * z.Z >= 600) and 2 or 1) end end return k end
    -- Batch icinden: bloklar hazir, servolar icin sira bekle
    H.servoBekle = function(P, jobs)
        P.faz = "hazir"; P.tHazir = os.clock()
        local o = P.once; if not o or o.bitti then return end
        local need = {}; for _, j in ipairs(jobs) do local cn = j.cn or "Servo"; need[cn] = (need[cn] or 0) + nSv({j}) end
        local function hazir() for cn, k in pairs(need) do local e, b = GENV.SPRB_CARN(cn); if b < math.min(k + 2, e) then return false end end return true end
        while not o.bitti and not (o.sonGrup and hazir()) and not GENV.SPRB_HALT do task.wait(0.03) end
        P.tServo = os.clock()
    end
    -- tasima baslamadan: onceki turun bloklari kilitlenmis ve servolari silinmis olmali; sonra araclar birak-al (envanter tazelenir)
    H.tasiBekle = function(P)
        local o = P.once
        if o then while not (o.bitti or (o.tasindi and o.svs)) and not GENV.SPRB_HALT do task.wait(0.02) end end
        if GENV.SPRB_HALT then return end
        if o and GENV.SPRB_IZIN and P.st then
            local need, yet = {}, true
            for _, j in ipairs(queue) do if j._recSt == P.st and not j.existing then need[j.name] = (need[j.name] or 0) + (GENV.SPRB_IsReg(j.name) and hc(j) or 1) end end
            for nm, k in pairs(need) do if GENV.SPRB_Avail(nm) < k * (P.st.arsaIci and 1 or 1.1) then yet = false end end
            if yet then o = nil; end
        end
        if o then GENV.SPRB_ToolCycle(); GENV.SPRB_ACK = (GENV.SPRB_ACK or 0) + 1; if P.st then P.st.inf = nil end end
        P.faz = "tasima"; P.tTasi = os.clock()
    end
    -- INF ONCE: siradaki isler icin az malzemeyi bastan uret (sayac gostermiyorsa bile fazlasi st.inf'te tutulur)
    H.az = function(st)   -- kalan islerden malzemesi yetmeyen var mi
        local need = {}; for _, j in ipairs(queue) do if j._recSt == st and not j.existing then need[j.name] = (need[j.name] or 0) + (GENV.SPRB_IsReg(j.name) and hc(j) or 1) end end
        for nm, k in pairs(need) do if GENV.SPRB_Avail(nm) < k then return true end end
        return false
    end
    H.kit = function(st)   -- siradaki islerin hicbirine malzeme yok mu
        local v = false
        for _, j in ipairs(queue) do if j._recSt == st and not j.existing and not j._single then v = true
            if GENV.SPRB_Avail(j.name) + H.bos(j) >= (GENV.SPRB_IsReg(j.name) and hc(j) or 1) then return false end end end
        return v
    end
    H.inf = function(st, tek)
        if GENV.SPRB_HALT then return end
        local need, say, ici = {}, 0, {}
        for _, j in ipairs(queue) do if j._recSt == st and not j.existing and GENV.SPRB_IsReg(j.name) then need[j.name] = (need[j.name] or 0) + hc(j); say = say + 1; if insidePlot(j.zone, j.worldCF.Position) then ici[j.name] = (ici[j.name] or 0) + hc(j); st.arsaIci = true end end end
        for nm, n in pairs(need) do
            local e = ownedOf(nm); local bos = GENV.SPRB_Avail(nm) + (st.inf and st.inf[nm] or 0)
            if e > 0 and (e < 20000 or (ici[nm] or 0) > bos) and not (st.infk and st.infk[nm]) and not GENV.SPRB_HALT then
                -- hedef: siradaki iki turun payi (en cok 12000 birim = 1500 istek, yaklasik 1 sn)
                local hedef = math.min(n, math.max(e, math.ceil(n / math.max(1, say / 240) * 2)), 12000)
                if ici[nm] then hedef = math.max(hedef, math.min(math.max(0, bos) + 80000, math.ceil(n * 1.12) + 16)) end   -- arsa icinde bosalmaz: tamami bastan
                local dolu = false
                local esik = ici[nm] and 0.99 or 0.6
                if bos < hedef * esik and GENV.SPRB_Avail(nm) < 1 then
                    if tek then for _ = 1, 4 do if GENV.SPRB_Avail(nm) >= 1 or GENV.SPRB_HALT then break end GENV.SPRB_ToolCycle(); local t1 = os.clock(); while GENV.SPRB_Avail(nm) < 1 and os.clock() - t1 < 0.9 and not GENV.SPRB_HALT do task.wait(0.05) end end; bos = GENV.SPRB_Avail(nm) + (st.inf and st.inf[nm] or 0) end
                    dolu = GENV.SPRB_Avail(nm) < 1
                    if dolu then log(string.format("ONCE INF | %s | hepsi kullanimda (bos %d): %s", nm, GENV.SPRB_Avail(nm), tek and "bosalmadi" or "yoldaki tur bitince")) end
                end
                if dolu and tek then   -- hic bosalmiyor: kalan bloklar eldeki bol malzemeyle ayni renkte konur (yarim kalmasin)
                    st.infk = st.infk or {}; st.infk[nm] = true
                    local alt, en = nil, 0
                    for _, a in ipairs({"TitaniumBlock", "PlasticBlock", "ObsidianBlock", "BrickBlock", "MetalBlock", "SandBlock", "ConcreteBlock", "StoneBlock", "WoodBlock"}) do local v = a ~= nm and GENV.SPRB_Avail(a) - (need[a] or 0) or 0; if v >= n then alt = a break elseif v > en then alt, en = a, v end end
                    if alt then
                        local k, col = 0, nil; pcall(function() col = RepS.BuildingParts[nm].PPart.Color end)
                        for _, j in ipairs(queue) do if j._recSt == st and not j.existing and j.name == nm then j.color = j.color or col; j.newSize = j.newSize or blockSize(nm); j.name = alt; k = k + 1 end end
                        log(string.format("MALZEME DEGISTI | %s bosalmiyor (%d bos): kalan %d blok %s ile konacak", nm, GENV.SPRB_Avail(nm), k, alt))
                        notify(string.format(GENV.SPRB_L("%s bitti, kalan %d blok %s ile kuruluyor", "Out of %s: last %d blocks use %s", "Sin %s: %d bloques con %s"), GENV.SPRB_MN((nm:gsub("Block$", ""))), k, GENV.SPRB_MN((alt:gsub("Block$", "")))))
                    end
                elseif bos < hedef * esik and not dolu then
                    local ek, t0, a0 = math.ceil(hedef - math.max(0, bos)), os.clock(), GENV.SPRB_Avail(nm)
                    GENV.SPRB_ETA.wait(true); GENV.SPRB_NOACT = true
                    GENV.SPRB_INFYOK = nil
                    pcall(GENV.SPRB_RunInf, nm, ek, "ONCE-INF")
                    if GENV.SPRB_INFYOK and tek and not GENV.SPRB_HALT then   -- yolda baska tur yok: araclar birak-al, bir kere daha
                        GENV.SPRB_INFYOK = nil; GENV.SPRB_ToolCycle(); task.wait(0.8); log("ONCE INF | " .. nm .. " | araclar birakilip alindi, tekrar deneniyor")
                        pcall(GENV.SPRB_RunInf, nm, ek, "ONCE-INF")
                    end
                    GENV.SPRB_NOACT = nil; GENV.SPRB_ETA.wait(false)
                    if GENV.SPRB_INFYOK then GENV.SPRB_INFYOK = nil; ek = 0; if tek then st.infk = st.infk or {}; st.infk[nm] = true end end
                    local a1 = GENV.SPRB_Avail(nm)
                    st.inf = st.inf or {}; if ek > 0 then st.inf[nm] = (st.inf[nm] or 0) + (ek - math.max(0, a1 - a0)) end
                    log(string.format("ONCE INF | %s | kalan is %d birim, bos %d -> %d eklendi | sayac %d -> %d | %.1f sn", nm, n, bos, ek, a0, a1, os.clock() - t0))
                end
            end
        end
    end
    -- INF'e ragmen boyut tutmadi: o malzemede INF'e guvenilmez
    H.infBozuk = function(jobs)
        for _, j in ipairs(jobs) do local st = j._recSt; if st and st.inf and (st.inf[j.name] or 0) > 0 then st.infk = st.infk or {}; if not st.infk[j.name] then st.infk[j.name] = true; st.inf[j.name] = 0; log("ONCE INF | " .. j.name .. " | uretilen malzeme tutmadi: bu yapida bir daha guvenilmeyecek") end end end
    end
    H.bos = function(j) local st = j._recSt; return st and st.inf and st.inf[j.name] or 0 end

    local GZ = {}
    pcall(function() if isfile and isfile("SPRB_Placer_gizle.txt") then GENV.SPRB_GIZLE = readfile("SPRB_Placer_gizle.txt") ~= "0" end end)
    if GENV.SPRB_GIZLE == nil then GENV.SPRB_GIZLE = true end
    local function gz(m, v) if m and m.Parent then for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") then q.LocalTransparencyModifier = v end end end end
    H.goster = function()
        local l = GZ; GZ = {}
        if #l == 0 then return end
        for i, m in ipairs(l) do pcall(gz, m, 0); if i % 400 == 0 then task.wait() end end
        log(string.format("GIZLE | yapi bitti / durdu: %d blok yeniden gorunur", #l))
    end
    H.calis = function(...)
        local r = H.calis0(...); GENV.SPRB_MIXR = nil
        if GENV.SPRB_HALT then task.delay(1, function() if GENV.SPRB_HALT and not GENV.SPRB_PIPE and not busy then pcall(GENV.SPRB_STAGECLEAN) end end) end   -- durdurunca yolda olan bloklar temizlikten sonra gelir
        task.spawn(H.goster) return r
    end
    H.calis0 = function(job, bn, alive)
        local st = job._recSt; if not st or st.hatYok or not GENV.SPRB_HATON or job.existing or job._single then return false end
        local say = 0; for _, j in ipairs(queue) do if j._recSt == st and not j.existing and not j._single then say = say + 1 end end
        local sv = GENV.SPRB_CARN("Servo"); GENV.SPRB_MIXR = sv < 100
        local _, top = GENV.SPRB_ServoFree()
        if say < 60 or top < 8 then return false end
        if GENV.SPRB_MIXR then log(string.format("AZ SERVO | servo %d, eksigi motor tamamliyor: toplam %d tasiyici", sv, top)) end
        GENV.SPRB_GB = 300; GENV.SPRB_IZTUR = {}; GENV.SPRB_IZIN = true; st._izy = 0; st.don = nil; st.donN = nil; st.kck = nil
        table.insert(queue, 1, job)
        local act, n0, t00, tur, ust = {}, doneCount, os.clock(), 0, 0
        GENV.SPRB_PIPE = true
        if GENV.SPRB_ICOK == false then GENV.SPRB_ICOK = nil; log("IKI HAT | ayni nokta kurali sifirlandi, yeniden denenecek") end
        GENV.SPRB_BOSB, GENV.SPRB_BOSH, GENV.SPRB_SINIR = nil, nil, nil
        log(string.format("IKI HAT | basladi | %s | %d blok", st.name, say + 1))
        local function iade(c, l)   -- dusenler basa doner
            for i = #l, 1, -1 do local j = l[i]
                if not c.ok[j] and not c.gor[j] then
                    c.gor[j] = true
                    if not c.koru then j._ds = (j._ds or 0) + 1 end
                    j._git = nil; j._single = (j._ds or 0) >= 4 and true or nil; j.carrier = nil; j.servo = nil; j.ex = nil; j.bad = nil; j.pp = nil; j._svs = nil
                    table.insert(queue, 1, j)
                end
            end
        end
        local function reap(c)
            c.ok, c.gor = {}, {}
            for _, j in ipairs(c.okL or {}) do c.ok[j] = true; doneCount += 1; if GENV.SPRB_UADD then GENV.SPRB_UADD(j) end GENV.SPRB_OLDOK(j); st.done += 1; if GENV.SPRB_GIZLE and j.carrier then GZ[#GZ + 1] = j.carrier; pcall(gz, j.carrier, 1) end; if j.ghost then pcall(function() j.ghost:Destroy() end) end end
            if #(c.okL or {}) > 0 then GENV.SPRB_REQTRY = nil end
            c.koru = (not alive()) or GENV.SPRB_SERVOSTOP
            if c.don or GENV.SPRB_DN(c.t) then c.koru = true; if #(c.failL or {}) > 0 or c.don then st.don = true; st.donN = #(c.okL or {}) > 0 and 1 or (st.donN or 0) + 1 end
            elseif st.kck and #(c.okL or {}) >= #c.list * 0.9 then st.kck = st.kck < 300 and st.kck + 100 or nil; log(string.format("  DONMA SONRASI | tur boyu %s", st.kck and tostring(st.kck) or "yine tam")) end
            do   -- ayni nokta denemesi / takibi
                local n, k, m, mt, d2 = 0, 0, 0, 0, 0
                for _, j in ipairs(c.list) do local kt = not c.ok[j] and (j._gec or 0) > 0; if j._icd then n = n + 1; if kt or not c.ok[j] then k = k + 1 end end if j._km then mt = mt + 1; if kt then m = m + 1 end elseif kt then d2 = d2 + 1 end end
                local dg = d2 / math.max(1, #c.list - mt)   -- ayni noktada OLMAYANLARIN dusme orani
                if GENV.SPRB_ICOK == nil and n >= 4 and not c.koru then GENV.SPRB_ICOK = k <= n * 0.1; log(string.format("AYNI NOKTA DENEMESI | %d blok digerleriyle ayni yere ayni turda gitti, %d dustu -> %s", n, k, GENV.SPRB_ICOK and "bundan sonra beklemeden gider" or "eskisi gibi ayri turlarda"))
                elseif GENV.SPRB_ICOK and m >= 6 and m > mt * 0.1 and m / math.max(1, mt) > dg * 2 + 0.05 then GENV.SPRB_ICOK = false; log(string.format("AYNI NOKTA | %d blok oturmadi -> ayri turlara donuldu", m)) end
            end
            if c.nl and c.nl >= 60 and not c.koru then   -- grup boyu: dusen cok ya da FPS cok kotu -> kucul; 3 temiz tur -> buyu
                local g, y = GENV.SPRB_GB or 300, nil
                if c.late > math.max(4, c.nl * 0.05) then y = g > 200 and 200 or 100; c.sb = c.late .. " blok dustu"
                elseif c.takn > 60 and g > 200 then y = 200; c.sb = "FPS dustu (" .. c.takn .. " kare)" end
                if y and y < g then GENV.SPRB_GB = y; st._gi = 0; log(string.format("  GRUP BOYU | %d -> %d | %s", g, y, c.sb))
                elseif not y and c.takn <= 60 then st._gi = (st._gi or 0) + 1; if st._gi >= 3 and g < 300 then st._gi = 0; GENV.SPRB_GB = g + 100; log(string.format("  GRUP BOYU | %d -> %d | 3 tur temiz", g, g + 100)) end end
            end
            if #(c.failL or {}) > 0 then log(string.format("  %d dusen is yeniden kuyruga kondu", #c.failL)) end
            if not c.dur then iade(c, c.failL or {}) end   -- durdurulduysa kuyruga donmez: DEVAM eksikleri kendisi bulur
            GENV.SPRB_ETA.turnEnd(c.koru and 0 or #(c.failL or {}), true)
            if c.tTasi and c.tHazir then
                local bek = math.max(0, (c.tServo or c.tHazir) - c.tHazir)
                log(string.format("  IKI HAT | tur %d | %d blok | hazirlik %.1f sn, servo bekleme %.1f, tasima %.1f | %s", c.no, #c.list, c.tHazir - c.t, bek, (c.tBit or os.clock()) - c.tTasi, c.ust and "onceki tasinirken hazirlandi" or "tek basina"))
            end
        end
        local function kes(neden)   -- hepsini durdur
            for _, c in ipairs(act) do pcall(task.cancel, c.th) end
            stopHoldAll(); if neden then log("IKI HAT | " .. neden) end
        end
        local function basla(list)
            local o = act[#act]; tur = tur + 1
            local c = {list = list, ust = o ~= nil, once = o, st = st, kay = o and 1 - o.kay or 0, t = os.clock(), no = tur, faz = "blok"}
            if o then ust = ust + 1; o.once = nil end   -- zincir uzamasin
            for _, j in ipairs(list) do j._svs = nil end
            if (st._izy or 0) > 0 then st._izy = st._izy - 1; GENV.SPRB_IZIN = nil else GENV.SPRB_IZIN = true end
            act[#act + 1] = c
            GENV.SPRB_ETA.turnStart(#list, list[1].name); GENV.SPRB_ST.cur = true; GENV.SPRB_ST.batch = #list; GENV.SPRB_ST.idx = 1; GENV.SPRB_ST.n = 1
            c.th = task.spawn(function()
                local ok, a, b = pcall(GENV.SPRB_Batch, list, c)
                if ok then c.okL, c.failL = a or {}, b or {}; if not GENV.SPRB_HALT then for _, j in ipairs(c.later or {}) do table.insert(queue, 1, j) end end
                else log("TOPLU HATA(pcall): " .. tostring(a)); c.okL, c.failL = {}, list; c.hata = true end
                c.sonGrup = true; c.tasindi = true; c.svs = true; c.faz = "tasima"; c.tBit = os.clock(); c.bitti = true
            end)
        end
        -- SUNUCU DONDU: yeni blok gonderilmez; deneme blogu gelene kadar beklenir, sahnedeki gec gelenler silinir, 100 blokla devam
        local function donBekle()
            local t1, nt, ok = os.clock(), GENV.SPRB_NOTE, false
            if not st.don then   -- sadece gecici takilma: bitene kadar bekle, tur kuculmez
                while GENV.SPRB_DN() and os.clock() - t1 < 20 and not GENV.SPRB_HALT do task.wait(0.05) end
                if GENV.SPRB_LAG.on then GENV.SPRB_LAG.on = nil end
                return true
            end
            GENV.SPRB_ETA.wait(true)
            if (st.donN or 0) >= 8 then GENV.SPRB_SERVOSTOP = true; GENV.SPRB_ETA.wait(false); log("DONMA | 8 kere ust uste cevap yok: eski bekleme yoluna geciliyor"); return false end
            log("DONMA | sunucu bekleniyor, yeni blok gonderilmiyor")
            while not GENV.SPRB_HALT and os.clock() - t1 < 600 and alive() do
                local function yaz() GENV.SPRB_NOTE = string.format(GENV.SPRB_L(" Sunucu dondu, bekleniyor: %d sn", " Server froze, waiting: %d s", " Servidor congelado, esperando: %d s"), math.floor(os.clock() - t1)) end
                yaz()
                while GENV.SPRB_DN() and os.clock() - t1 < 600 and not GENV.SPRB_HALT do yaz(); task.wait(0.1) end
                if GENV.SPRB_HALT then break end
                local nm; for _, j in ipairs(queue) do if GENV.SPRB_IsReg(j.name) and GENV.SPRB_Avail(j.name) > 0 then nm = j.name break end end
                local rb, zn, bRF = blocksRoot(), myZone(), rfOf("BuildingTool")
                if not (nm and rb and zn and bRF) then GENV.SPRB_ToolCycle(); bRF = rfOf("BuildingTool"); if not (nm and rb and zn and bRF) then ok = true break end end
                ensure("BuildingTool")
                local cv, y = false, 7000 + math.random(0, 900); local w = zn.CFrame:ToWorldSpace(CFrame.new(0, y, 0)).Position
                task.spawn(function() pcall(function() bRF:InvokeServer(nm, ownedOf(nm), zn, CFrame.new(0, y, 0), true) end); cv = true end)
                local t2 = os.clock(); local mb
                while not GENV.SPRB_HALT and os.clock() - t2 < 30 do
                    yaz()
                    for _, m in ipairs(rb:GetChildren()) do if m.Name == nm then local v = pivotPos(m); if v and (v - w).Magnitude < 3 then mb = m break end end end
                    if mb or (cv and os.clock() - t2 > 2) then break end
                    task.wait(0.1)
                end
                if mb then ensure("DeleteTool"); local d = rfOf("DeleteTool"); if d then pcall(function() d:InvokeServer(mb) end) end end
                if cv then ok = true break end
            end
            GENV.SPRB_NOTE = nt; GENV.SPRB_ETA.wait(false)
            if GENV.SPRB_HALT then return true end
            st.don = nil; st.kck = 100; GENV.SPRB_ToolCycle(); st.inf = nil
            local k = GENV.SPRB_STAGECLEAN(); st._sn = nil
            log(string.format("DONMA | %s, %.1f sn beklendi, sahneden %d artik silindi | 100 blokla devam", ok and "sunucu cevap verdi" or "sure doldu", os.clock() - t1, k or 0))
            if not ok then GENV.SPRB_SERVOSTOP = true end
            return true
        end
        local bekleHep, son, hata = false, false, 0
        while true do
            for _ = 1, #act do if act[1] and act[1].bitti then local c = table.remove(act, 1); c.dur = GENV.SPRB_HALT; if c.hata then hata = hata + 1 end reap(c); bekleHep = bekleHep and #act > 0 else break end end
            if GENV.SPRB_HALT then
                task.wait(0.4)   -- yoldaki kilit cevaplari gelsin
                local k = 0
                for _, c in ipairs(act) do c.dur = true; if c.bitti then reap(c) else for _, j in ipairs(c.list) do   -- yerine oturmus olan sayilir: DEVAM ayni yere ikinciyi koymaz
                    if j._kl and not j._ud and j.carrier and j.carrier.Parent and j.pp and j.pp.Parent and j.pp.Anchored and (j.pp.Position - j.worldCF.Position).Magnitude < 1 then
                        k = k + 1; doneCount += 1; st.done += 1; if GENV.SPRB_UADD then GENV.SPRB_UADD(j) end
                    end
                end end end
                kes(k > 0 and string.format("durduruldu: yerine oturmus %d blok kayda gecti", k) or nil); GENV.SPRB_PIPE = nil return true
            end
            local dur = hata >= 2 or GENV.SPRB_SERVOSTOP or not alive() or GENV.SPRB_SURLK
            local ix; if not dur then for i, j in ipairs(queue) do if j._recSt == st and not j.existing and not j._single then ix = i break end end end
            if #act == 0 and not ix then break end
            if ix and (st.don or GENV.SPRB_DN()) then if #act == 0 then if not donBekle() then break end else ix = nil end end
            local s = act[#act]
            if ix and not bekleHep and (#act == 0 or (#act <= 2 and s.faz == "tasima" and not (act[1] ~= s and not act[1].tasindi))) then
                if #act == 0 then if tur > 0 and not (st.arsaIci and not H.az(st)) then GENV.SPRB_ToolCycle(); st.inf = nil end if not toolsReady then GENV.SPRB_TOOLUP(); toolsReady = true end end
                if tur > 0 and GENV.SPRB_TCT and os.clock() - GENV.SPRB_TCT < 1.2 then   -- sayac duruluncaya kadar (en az 0.6, en cok 1.2 sn)
                    local ad, son2, tz = {}, nil, os.clock()
                    for _, j in ipairs(queue) do if j._recSt == st and not j.existing then ad[j.name] = true end end
                    while not GENV.SPRB_HALT and os.clock() - GENV.SPRB_TCT < 1.2 do
                        local t = 0; for nm in pairs(ad) do t = t + GENV.SPRB_Avail(nm) end
                        if t ~= son2 then son2 = t; tz = os.clock() end
                        if os.clock() - GENV.SPRB_TCT >= 0.6 and os.clock() - tz >= 0.3 then break end
                        task.wait(0.05)
                    end
                end
                if tur == 0 or (#act == 0 and H.kit(st)) then H.inf(st, #act == 0) end   -- OtoBuild gibi: once INF, sonra kurulum
                if not GENV.SPRB_HALT then
                    ix = nil; for i, j in ipairs(queue) do if j._recSt == st and not j.existing and not j._single then ix = i break end end
                    local jb = ix and table.remove(queue, ix)
                    if jb then
                        local kal = 1; for _, j in ipairs(queue) do if j._recSt == st and not j.existing and not j._single then kal = kal + 1 end end
                        GENV.SPRB_PMIN = #act > 0 and math.min(100, math.ceil(kal * 0.5), math.max(1, math.floor(top * 0.5))) or nil
                        local pm = GENV.SPRB_PMIN; local list = GENV.SPRB_SEC(queue, jb, bn, splitTiles)
                        if not list then   -- malzeme az: INF ile cogalt, bir daha sec
                            table.insert(queue, 1, jb); GENV.SPRB_PMIN = nil; H.inf(st, #act == 0)
                            jb = table.remove(queue, 1); GENV.SPRB_PMIN = pm
                            list = jb and GENV.SPRB_SEC(queue, jb, bn, splitTiles)
                        end
                        GENV.SPRB_PMIN = nil
                        if not list then if jb then table.insert(queue, 1, jb) end bekleHep = true   -- malzeme oncekinde: o bitsin
                        else
                            local need = {}; for _, j in ipairs(list) do if not GENV.SPRB_IsReg(j.name) then need[j.name] = (need[j.name] or 0) + 1 end end
                            if next(need) and #act == 0 then GENV.SPRB_InvEnsure(need) end
                            local keep, cnt = {}, {}
                            for _, j in ipairs(list) do local t = true
                                if not GENV.SPRB_IsReg(j.name) then cnt[j.name] = (cnt[j.name] or 0) + 1; if cnt[j.name] > math.max(0, GENV.SPRB_Avail(j.name)) then t = false end end
                                if t then keep[#keep + 1] = j else j._git = nil; queue[#queue + 1] = j end
                            end
                            if #keep > 0 then GENV.SPRB_ZEROT = nil; basla(keep)
                            elseif #act > 0 then bekleHep = true
                            else hata = 9; log("IKI HAT | esya envanteri bitti: eski yola donuluyor") end
                        end
                    end
                end
            end
            for _, c in ipairs(act) do
                if not c.bitti and os.clock() - c.t > 90 + 5 * #c.list + (infActive and 60 or 0) then
                    kes("zaman asimi: eski yola donuluyor")
                    for i = #act, 1, -1 do local q = act[i]; q.ok, q.gor, q.koru = q.ok or {}, q.gor or {}, true
                        if q.bitti then reap(q) else
                            local d = {}; for _, j in ipairs(q.list) do for _, m in ipairs({j.servo or false, j.carrier or false, unpack(j.ex or {})}) do if m and m.Parent then d[#d + 1] = m end end end
                            local drf = rfOf("DeleteTool"); if drf then ensure("DeleteTool"); for k, m in ipairs(d) do task.spawn(function() pcall(function() drf:InvokeServer(m) end) end); if k % 20 == 0 then task.wait() end end end
                            iade(q, q.list)
                        end
                    end
                    act = {}; hata = 9 break
                end
            end
            if #act == 0 and (dur or hata >= 2) then break end
            task.wait(0.03)
        end
        GENV.SPRB_PIPE = nil; GENV.SPRB_ST.batch = nil
        if hata >= 2 then st.hatYok = true end
        if tur > 1 then pcall(GENV.SPRB_STAGECLEAN) end
        if #infSeeds > 0 and not GENV.SPRB_HALT then   -- INF'in uretim bloklari kalmasin
            local drf = rfOf("DeleteTool"); if drf then ensure("DeleteTool"); for _, m in ipairs(infSeeds) do if m.Parent then task.spawn(function() pcall(function() drf:InvokeServer(m) end) end) end end end
            infSeeds = {}
        end
        log(string.format("IKI HAT | bitti | %d tur, %d'i onceki tasinirken hazirlandi | %d blok, %.1f sn%s", tur, ust, doneCount - n0, os.clock() - t00, st.hatYok and " | ESKI YOLA DONULDU" or ""))
        return true
    end
end)()

-- ===== ENVANTER TESTI + DENETIM: hangi blok / esya envanterde tutuluyor, servo dogru sayiliyor mu, neler dustu =====
;(function()
    local K = GENV.SPRB_PKT; local L = GENV.SPRB_L
    local E = {}; GENV.SPRB_ENV = E
    local FN = "SPRB_envanter_testi.txt"
    local function oku(nm) return ownedOf(nm), tonumber(GENV.SPRB_UsedOf(nm)) end
    local function yaz(nm) local v, u = oku(nm); return string.format("%d elde, %s kullanimda, %d bos", v, u and tostring(u) or "?", v - (u or 0)) end
    local rows
    local function sat(s) rows[#rows + 1] = s; log("ENVANTER TESTI | " .. s) end
    -- sayac duruluncaya kadar bekle (en cok sn), son degeri ver
    local function durul(nm, sn)
        local t0, son, ts = os.clock(), select(2, oku(nm)), os.clock()
        while os.clock() - t0 < sn do task.wait(0.05); local u = select(2, oku(nm)); if u ~= son then son = u; ts = os.clock() end if os.clock() - ts > 0.8 then break end end
        return son or 0
    end
    local function sil(l)
        local d = {}; for _, m in ipairs(l) do if m and m.Parent then d[#d + 1] = m end end
        if #d == 0 then return end
        local c = v2Ctx(); ensure("DeleteTool"); if c then GENV.SPRB_V2.delete(c, d) end
        waitFor(function() for _, m in ipairs(d) do if m.Parent then return false end end return true end, 6)
    end
    local function birak() pcall(function() local ch, bp = LP.Character, LP:FindFirstChild("Backpack"); for _, tn in ipairs(TOOLS) do local t = ch:FindFirstChild(tn); if t then t.Parent = bp end end end); toolsReady = false end
    -- bir tur: arsada koy -> birak-al -> sil -> disari tasi -> birak-al -> sil
    local function dene(nm, dis)
        local reg = isRegularBlock(nm); local v0 = ownedOf(nm)
        local n = math.min(reg and 4 or 3, v0); if n < 1 then sat(nm .. ": elinde yok, atlandi") return end
        local sz = reg and Vector3.new(4, 4, 4) or nil   -- 8 birim
        local bek = reg and n * 8 or n
        local r = {nm = nm}; E.son[#E.son + 1] = r
        sat(string.format("--- %s | %d adet%s, %d birim tutmali | baslangic: %s", nm, n, reg and " 4x4x4" or "", bek, yaz(nm)))
        local c = v2Ctx(); if not c then return end
        busy = true; GENV.SPRB_NOTE = " test..."; GENV.SPRB_TOOLUP(); toolsReady = true
        local b0 = durul(nm, 1.5)
        local P = {}
        for i = 1, n do local lc = CFrame.new((i - (n + 1) / 2) * 14, 160, 0); P[i] = {n = nm, l = lc, w = c.zone.CFrame * lc, s = sz or blockSize(nm), c = Color3.fromRGB(90, 200, 255)} end
        local mis = K.direct(c, P); local ms = {}; for _, p in ipairs(P) do if p.m then ms[#ms + 1] = p.m end end
        local a = durul(nm, 3); r.ars = a - b0
        sat(string.format("1) ARSADA duruyor (%d/%d geldi): %s -> %d birim TUTUYOR", #ms, n, yaz(nm), r.ars))
        GENV.SPRB_ToolCycle(); a = durul(nm, 2); r.arsC = a - b0
        sat(string.format("2) arac birak-al sonrasi, blok hala arsada: %d birim tutuyor", r.arsC))
        sil(ms); a = durul(nm, 3); r.sil = a - b0
        sat(string.format("3) silindi: %d birim tutuyor", r.sil))
        birak(); busy = false; GENV.SPRB_NOTE = nil
        if not dis then return end
        -- disari: gercek tasima yolu
        local zone = myZone(); b0 = select(2, oku(nm)) or 0
        local st = {name = "Envanter testi", total = n, done = 0, fail = 0, t0 = os.clock(), test = true}; local js = {}
        for i = 1, n do
            local w = zone.CFrame * CFrame.new(zone.Size.X / 2 + 260, 160, (i - (n + 1) / 2) * 14)
            js[i] = {name = nm, worldCF = w, zone = zone, keepServo = false, newSize = sz, color = Color3.fromRGB(90, 200, 255), _recSt = st}
            queue[#queue + 1] = js[i]
        end
        GENV.SPRB_HALT = nil; GENV.SPRB_RECST = st
        local _, so, su = GENV.SPRB_ServoFree(); local enU, enS = 0, 0
        worker()
        local t0 = os.clock()
        while (not st.said or busy) and os.clock() - t0 < 90 and not GENV.SPRB_HALT do
            local u = (select(2, oku(nm)) or 0) - b0; if u > enU then enU = u end
            local s = select(2, oku("Servo")); if s and s - su > enS then enS = s - su end
            task.wait(0.03)
        end
        local dm = {}; for _, j in ipairs(js) do local m = j.carrier or j._mdl; if m and m.Parent then dm[#dm + 1] = m end end
        a = durul(nm, 2); r.dis = a - b0; r.en = enU; r.servo = enS
        sat(string.format("4) DISARI tasindi (%d/%d oturdu, %.1f sn): yolda en cok %d birim tuttu, yerine oturunca %d birim tutuyor", st.done, n, os.clock() - st.t0, enU, r.dis))
        sat(string.format("   servo: tasirken en cok %d kullanimda, bitince %d kullanimda (%d elde)", enS, (select(2, oku("Servo")) or 0) - su, so))
        r.servoSon = (select(2, oku("Servo")) or 0) - su
        busy = true; GENV.SPRB_TOOLUP(); toolsReady = true; GENV.SPRB_ToolCycle(); a = durul(nm, 2); r.disC = a - b0
        sat(string.format("5) arac birak-al sonrasi: %d birim tutuyor", r.disC))
        sil(dm); a = durul(nm, 3); r.disS = a - b0; sat(string.format("6) silindi: %d birim tutuyor", r.disS))
        birak(); busy = false
    end
    E.test = function()
        if E.on then return end
        if busy or #queue > 0 or (GENV.SPRB_SUR and GENV.SPRB_SUR.run) then notify(L("\u{00D6}nce kurulum bitsin", "Wait for the build", "Espera a que termine")) return end
        E.on = true; E.son = {}; rows = {"ENVANTER TESTI | " .. os.date("%d.%m.%Y %H:%M:%S")}
        notify(L("Envanter testi ba\u{015F}lad\u{0131}, 1 dakika kadar s\u{00FC}rer", "Inventory test started, about 1 minute", "Prueba iniciada, 1 minuto"))
        local ok, e = pcall(function()
            local _, u = oku("NeonBlock"); if not u then sat("DIKKAT: oyunun KULLANIMDA sayaci okunamadi; bos sayisi hep eldeki kadar gorunur") end
            dene("NeonBlock", true); if not GENV.SPRB_HALT then dene("TitaniumBlock", true) end
            local es; for _, nm in ipairs({"Portal", "Seat", "LightBulb", "Lamp", "Switch", "Piston", "Motor"}) do if ownedOf(nm) >= 2 then es = nm break end end
            if es and not GENV.SPRB_HALT then dene(es, true) end
            if not GENV.SPRB_HALT then dene("Servo", false) end
        end)
        busy = false; GENV.SPRB_NOTE = nil
        if not ok then sat("HATA: " .. tostring(e)) end
        sat("=== SONUC ===")
        for _, r in ipairs(E.son) do if r.ars and select(2, oku(r.nm)) == nil then sat(r.nm .. " | oyunun sayaci OKUNAMADI, sonuc yok") elseif r.ars then
            sat(string.format("%s | arsadaki: %s | birak-al: %s%s", r.nm, r.ars > 0 and "TUTULUYOR" or "tutulmuyor", r.arsC > 0 and "arsadakini bosaltmiyor" or "arsadakini de bosaltiyor",
                r.dis and string.format(" | disaridaki: %s, birak-al sonrasi %s | servo iade: %s", r.dis > 0 and "tutuluyor" or "serbest", r.disC > 0 and "tutuluyor" or "serbest", r.servoSon == 0 and "TAM" or r.servoSon .. " EKSIK") or ""))
        end end
        pcall(function() writefile(FN, table.concat(rows, "\n")) end)
        notify(L("Envanter testi bitti: ", "Test done: ", "Prueba lista: ") .. FN)
        E.on = nil
    end
    -- ===== neler dustu =====
    E.dus = function(j, why)
        local st = j._recSt; if not st then return end
        st.dl = st.dl or {}
        local sb = why:find("Trowel") and "Trowel oturtamadi" or why:find("olcek") and "boyut tutmadi" or why:find("hedefte degil") and ((GENV.SPRB_TAKN or 0) > 8 and "oyun takilirken cekildi" or "yerine oturmadi") or why:sub(1, 30)
        st.dl[#st.dl + 1] = {j = j, s = sb}
    end
    E.ozet = function(st)
        if not st.dl or #st.dl == 0 then log("DUSENLER | " .. st.name .. " | hic blok dusmedi") return end
        local sb, tu, ince, cok = {}, {}, 0, 0; local gor = {}
        for _, d in ipairs(st.dl) do
            sb[d.s] = (sb[d.s] or 0) + 1; tu[d.j.name] = (tu[d.j.name] or 0) + 1
            local z = d.j.newSize; if z and math.min(z.X, z.Y, z.Z) < 0.5 then ince = ince + 1 end
            gor[d.j] = (gor[d.j] or 0) + 1; if gor[d.j] == 2 then cok = cok + 1 end
        end
        local function dz(t) local l = {}; for k, v in pairs(t) do l[#l + 1] = {k, v} end table.sort(l, function(a, b) return a[2] > b[2] end); local o = {}; for i = 1, math.min(6, #l) do o[i] = l[i][1] .. " " .. l[i][2] end return table.concat(o, ", ") end
        log(string.format("DUSENLER | %s | %d dusme, yeniden kondu | sebep: %s | tur: %s | ince parca %d | birden cok dusen blok %d", st.name, #st.dl, dz(sb), dz(tu), ince, cok))
        local n = 0
        for j, k in pairs(gor) do if k > 1 and n < 12 then n = n + 1; local p, z = j.worldCF.Position, j.newSize; log(string.format("  %d kez dustu: %s %s | %.0f/%.0f/%.0f", k, j.name, z and string.format("%.1f/%.1f/%.1f", z.X, z.Y, z.Z) or "esya", p.X, p.Y, p.Z)) end end
    end
    -- ===== yapi bitince blok blok kontrol (hareketli parcalar haric) =====
    E.denet = function(y, soyle)
        local v = K.live[y.ad]; if not (v and v.base and y.rel) then if soyle then notify(L("Bu yap\u{0131} kurulu de\u{011F}il", "Not built", "No construido")) end return end
        local ek, ka, bo, se, ok, hr = 0, 0, 0, 0, 0, 0; local or_ = {}
        for i, b in ipairs(y.blocks) do
            if b.k then hr = hr + 1; local m = v.c[i]; if not (m and m.Parent) then ek = ek + 1 end
            else
                local m = v.c[i]; local pp = m and m.Parent and m:FindFirstChild("PPart"); local w, neden = v.base * y.rel[i], nil
                if not pp then ek = ek + 1; neden = "YOK"
                elseif (pp.Position - w.Position).Magnitude > 0.6 then ka = ka + 1; neden = string.format("%.1f stud kaymis", (pp.Position - w.Position).Magnitude)
                elseif isRegularBlock(b.n) and (pp.Size - Vector3.new(b.s[1], b.s[2], b.s[3])).Magnitude > 0.1 then bo = bo + 1; neden = string.format("boyutu %.1f/%.1f/%.1f olmus", pp.Size.X, pp.Size.Y, pp.Size.Z)
                elseif not pp.Anchored then se = se + 1; neden = "sabit degil"
                else ok = ok + 1 end
                if neden and #or_ < 25 then local p = w.Position; or_[#or_ + 1] = string.format("  #%d %s %.1f/%.1f/%.1f | %s | %.0f/%.0f/%.0f", i, b.n, b.s[1], b.s[2], b.s[3], neden, p.X, p.Y, p.Z) end
            end
            if i % 1500 == 0 then task.wait() end
        end
        log(string.format("DENETIM | %s | %d blok: yerinde %d, hareketli %d, EKSIK %d, kaymis %d, boyutu farkli %d, sabit olmayan %d", y.baslik, #y.blocks, ok, hr, ek, ka, bo, se))
        for _, s in ipairs(or_) do log(s) end
        if soyle or ek + ka + bo + se > 0 then notify(string.format(L("%s: %d yerinde, %d eksik, %d hatal\u{0131}", "%s: %d ok, %d missing, %d wrong", "%s: %d bien, %d faltan, %d mal"), y.baslik, ok + hr, ek, ka + bo + se)) end
        return ek, ka + bo + se
    end
end)()


-- ===== BLOK TESTI: her boydan 30 blok gercek yoldan tasinir; sonra sabitligi acilip SUNUCUDA gercekten yerinde mi bakilir =====
;(function()
    local E, L = GENV.SPRB_ENV, GENV.SPRB_L
    local FN = "SPRB_blok_testi.txt"
    local rows
    local function sat(s) rows[#rows + 1] = s; log("BLOK TESTI | " .. s) end
    local V = Vector3.new
    local TUR = {
        {"INCE CUBUK", "TitaniumBlock", V(0.3, 0.3, 12)}, {"KUCUK", "NeonBlock", V(0.8, 0.6, 0.8)}, {"YAZI PARCASI", "NeonBlock", V(1.7, 0.4, 0.3)},
        {"INCE UZUN", "PlasticBlock", V(1.8, 0.4, 6.8)}, {"YASSI TABAN", "NeonBlock", V(4.9, 0.6, 4.9)}, {"ORTA", "TitaniumBlock", V(4, 4, 4)},
        {"BUYUK YASSI", "TitaniumBlock", V(36, 0.5, 36)}, {"KALIN BUYUK", "TitaniumBlock", V(30, 10, 30)}, {"UZUN KALIN", "TitaniumBlock", V(100, 4, 6)}}
    local function sil(l)
        local d = {}; for _, m in ipairs(l) do if m and m.Parent then d[#d + 1] = m end end
        if #d == 0 then return end
        local c = v2Ctx(); ensure("DeleteTool"); if c then GENV.SPRB_V2.delete(c, d) end
        waitFor(function() for _, m in ipairs(d) do if m.Parent then return false end end return true end, 8 + #d * 0.01)
    end
    -- l = {{tur, adet}}: hepsi tek kurulum. donus: satirlar icin sayilar
    local function dene(ad, l)
        local zone = myZone(); if not zone then sat("arsa bulunamadi") return end
        local need = {}; for _, t in ipairs(l) do need[t[2]] = (need[t[2]] or 0) + 30 * math.ceil(t[3].X * t[3].Y * t[3].Z / 8) end
        for nm, k in pairs(need) do if GENV.SPRB_Avail(nm) < k then sat(string.format("%-14s| atlandi: %s yetmiyor (%d lazim, %d bos)", ad, nm, k, GENV.SPRB_Avail(nm))) return end end
        local st = {name = "Blok testi: " .. ad, total = 30 * #l, done = 0, fail = 0, t0 = os.clock()}; local js, y = {}, 160
        for a, t in ipairs(l) do
            local sx, sz = t[3].X + 8, t[3].Z + 8
            for i = 0, 29 do
                local w = zone.CFrame * CFrame.new(zone.Size.X / 2 + 260 + (i % 6) * sx, y, (math.floor(i / 6) - 2) * sz)
                js[#js + 1] = {name = t[2], worldCF = w, zone = zone, keepServo = false, newSize = t[3], color = Color3.fromHSV((a - 1) / 9, 0.7, 1), _recSt = st, _bt = nil, _tur = a}
                queue[#queue + 1] = js[#js]
            end
            y = y + t[3].Y + 14
        end
        GENV.SPRB_NOTE = " " .. ad; GENV.SPRB_RECST = st
        local T0 = os.clock(); worker()
        while (not st.said or busy) and os.clock() - T0 < 180 and not GENV.SPRB_HALT do task.wait(0.05) end
        local sn = os.clock() - T0
        if GENV.SPRB_HALT then return "dur" end
        if not st.said then sat(ad .. " | sure doldu"); GENV.SPRB_AllStop("blok testi: sure doldu"); waitFor(function() return not busy end, 5); GENV.SPRB_HALT = nil end
        -- ekranda yerinde olanlar -> sabitlik acilir: sunucuda yukarida kalan blok yukari ziplar
        busy = true; GENV.SPRB_TOOLUP(); toolsReady = true
        local s, it = {}, {}; for a = 1, #l do s[a] = {yer = 0, yuk = 0, yok = 0} end
        for _, j in ipairs(js) do
            local m = j.carrier or j._mdl; local q = m and m.Parent and m:FindFirstChild("PPart")
            if q and (q.Position - j.worldCF.Position).Magnitude < 1.5 then s[j._tur].yer = s[j._tur].yer + 1; it[#it + 1] = {m, q, j}; local te = trackedBy[m]; if te then te.paused = true end end
        end
        local bak = RunS.Heartbeat:Connect(function() for _, e in ipairs(it) do if e[1].Parent and e[2].Parent then local d = e[2].Position.Y - e[3].worldCF.Position.Y; if d > 100 then e[4] = math.max(e[4] or 0, d) end else e[5] = true end end end)
        local ac = GENV.SPRB_ANCHOR(it, false, rfOf("PropertiesTool", "SetPropertieRF"), 2)
        task.wait(1.3); bak:Disconnect()
        for _, e in ipairs(it) do local r = s[e[3]._tur]; if e[4] then r.yuk = r.yuk + 1 elseif e[5] then r.yok = r.yok + 1 end end
        if not ac then sat(ad .. " | bazi bloklarin sabitligi acilmadi: sunucu kontrolu eksik olabilir") end
        local dus = {}; for _, d in ipairs(st.dl or {}) do dus[d.j._tur] = (dus[d.j._tur] or 0) + 1 end
        local dm = {}; for _, j in ipairs(js) do dm[#dm + 1] = j.carrier or j._mdl end
        sil(dm); GENV.SPRB_STAGECLEAN(); GENV.SPRB_ToolCycle(); busy = false; toolsReady = false; GENV.SPRB_NOTE = nil; task.wait(0.8)
        return s, dus, sn
    end
    local function yaz(ad, t, r, d, sn)
        sat(string.format("%-14s| %-13s %5.1f x %4.1f x %5.1f | ekranda yerinde %2d/30 | SUNUCUDA YUKARIDA KALAN %d | dusup yeniden konan %d%s%s", ad, t[2], t[3].X, t[3].Y, t[3].Z, r.yer, r.yuk, d or 0, r.yok > 0 and " | kaybolan " .. r.yok or "", sn and string.format(" | %.1f sn", sn) or ""))
        return (30 - r.yer) + r.yuk + r.yok
    end
    E.blokTest = function()
        if E.on then return end
        if busy or #queue > 0 or (GENV.SPRB_SUR and GENV.SPRB_SUR.run) then notify(L("\u{00D6}nce kurulum bitsin", "Wait for the build", "Espera a que termine")) return end
        E.on = true; rows = {"BLOK TESTI (her boydan 30 blok) | " .. os.date("%d.%m.%Y %H:%M:%S")}; GENV.SPRB_HALT = nil
        notify(L("Blok testi ba\u{015F}lad\u{0131}, 2-3 dakika s\u{00FC}rer", "Block test started, 2-3 minutes", "Prueba de bloques iniciada, 2-3 minutos"))
        local kot, ok, e = {}, nil, nil
        ok, e = pcall(function()
            sat("--- A) TEK TEK BOYLAR")
            for _, t in ipairs(TUR) do
                if GENV.SPRB_HALT then break end
                local r, d, sn = dene(t[1], {t}); if r == "dur" then break end
                if r then local k = yaz(t[1], t, r[1], d[1], sn); if k > 0 then kot[#kot + 1] = t[1] .. " " .. k end end
            end
            if not GENV.SPRB_HALT then
                sat("--- B) HEPSI KARISIK (270 blok birlikte)")
                local r, d, sn = dene("KARISIK", TUR)
                if r and r ~= "dur" then for a, t in ipairs(TUR) do local k = yaz(t[1], t, r[a], d[a]); if k > 0 then kot[#kot + 1] = "karisik " .. t[1] .. " " .. k end end sat(string.format("karisik toplam %.1f sn", sn)) end
            end
        end)
        if GENV.SPRB_HALT then waitFor(function() return not busy end, 5); sat("durduruldu") end
        busy = false; toolsReady = false; GENV.SPRB_NOTE = nil
        if not ok then sat("HATA: " .. tostring(e)) end
        sat("=== SONUC: " .. (#kot == 0 and (ok and not GENV.SPRB_HALT and "butun bloklar sunucuda da yerinde" or "tamamlanmadi") or "SORUNLU: " .. table.concat(kot, ", ")) .. " ===")
        pcall(function() writefile(FN, table.concat(rows, "\n")) end)
        notify((#kot == 0 and L("Blok testi: hepsi yerinde. ", "Block test: all in place. ", "Prueba: todos en su sitio. ") or L("Blok testi: sorunlu boy var. ", "Block test: some sizes failed. ", "Prueba: algunos fallaron. ")) .. FN)
        E.on = nil
    end
end)()

GENV.SPRB_AllStop = function(why)
    if GENV.SPRB_SURSTOP then pcall(GENV.SPRB_SURSTOP, why) end   -- surme devam eder (SABITLE bitirir)
    local SM = GENV.SPRB_SURM or {}
    GENV.SPRB_HALT = true
    infStop = true
    local nq = #queue
    for _, j in ipairs(queue) do if j.ghost then pcall(function() j.ghost:Destroy() end) end end
    queue = {}
    if GENV.SPRB_CURTH then pcall(task.cancel, GENV.SPRB_CURTH); GENV.SPRB_CURTH = nil end
    if GENV.SPRB_H and GENV.SPRB_H.goster then task.spawn(GENV.SPRB_H.goster) end
    GENV.SPRB_FIN = nil
    stopHoldAll()
    if GENV.SPRB_RECST then GENV.SPRB_RECST.said = true end
    if GENV.SPRB_BOXGEN then log(string.format("KUTU IPTAL | %d / %d kuyruga alinmisti", GENV.SPRB_BOXGEN.nextI, GENV.SPRB_BOXGEN.total)); GENV.SPRB_BOXGEN = nil end
    if GENV.SPRB_CCOnAll then pcall(GENV.SPRB_CCOnAll, "durdur") end
    -- artik temizligi: sahne katmanindaki bloklar + oradaki Servolar + INF tohumlari (|koord| > 1e6)
    local zone, r = myZone(), blocksRoot()
    local drf = rfOf("DeleteTool")
    local del = {}
    if zone and r and r ~= WS then
        for _, m in ipairs(r:GetChildren()) do
            local pv = pivotPos(m)
            if pv then
                local far = math.abs(pv.X) > 1e6 or math.abs(pv.Y) > 1e6 or math.abs(pv.Z) > 1e6
                local l = zone.CFrame:PointToObjectSpace(pv)
                local stage = not m:GetAttribute("SPRBBekle") and l.Y > STAGE_Y - 10 and math.abs(l.X) < zone.Size.X / 2 + 20 and math.abs(l.Z) < zone.Size.Z / 2 + 20
                if (far or stage) and not SM[m] then del[#del + 1] = m end
            end
        end
    end
    if drf and #del > 0 then
        ensure("DeleteTool")
        for _, m in ipairs(del) do task.spawn(function() pcall(function() drf:InvokeServer(m) end) end); task.wait(0.005) end
    end
    pcall(function()
        local ch, bp = LP.Character, LP:FindFirstChild("Backpack")
        if ch and bp then for _, tn in ipairs(TOOLS) do local t = ch:FindFirstChild(tn); if t then t.Parent = bp end end end
    end)
    log(string.format("DURDURULDU (%s) | kuyruktan silinen %d is | sahne/tohum artigi silinen %d", tostring(why), nq, #del))
    notify(string.format(GENV.SPRB_L("Durduruldu: %d i\u{015F} iptal, %d art\u{0131}k silindi", "Stopped: %d jobs cancelled, %d leftovers deleted", "Parado: %d tareas canceladas, %d restos borrados"), nq, #del))
    task.delay(1.5, function() infStop = false end)
end

function GENV.SPRB_PlacerStop()
    if gui:GetAttribute("SPRBKapan") then return end
    pcall(function() gui:SetAttribute("SPRBKapan", true); gui.Enabled = false end)
    pcall(function() GENV.SPRB_PKT.stop() end)
    pcall(GENV.SPRB_AllStop, "script kapandi")
    pcall(function() if GENV.SPRB_TPPLAT then GENV.SPRB_TPPLAT:Destroy() end end)
    infStop = true
    pcall(function() tMove:Destroy() tScale:Destroy() end)
    pcall(function() GENV.SPRB_TBIND:Destroy() end); GENV.SPRB_TBIND = nil
    editClear()
    queue = {}
    stopHoldAll()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() ghostFolder:Destroy() end)
    pcall(function() gui:Destroy() end)
    pcall(function() tool:Destroy() end)
    GENV.SPRB_PlacerStop = nil
end

task.spawn(function()
    while gui.Parent do
        refreshGrid()
        local bg, fill, st = GENV.SPRB_LBLBG, GENV.SPRB_LBLFILL, GENV.SPRB_ST
        local matName = GENV.SPRB_MN((blockName:gsub("Block$", "")))
        local et, ep
        if busy then local okE, a, b = pcall(GENV.SPRB_ETA.text); if okE then et, ep = a, b end end
        if GENV.SPRB_NOTE then
            bg.Visible = true; fill.BackgroundColor3 = Color3.fromRGB(150, 110, 40); fill.Size = UDim2.new(1, 0, 1, 0)
            lbl.TextColor3 = Color3.fromRGB(255, 240, 210); lbl.Text = GENV.SPRB_NOTE
        elseif infRunning and infV1.name ~= "" then
            local pct = infV1.calls > 0 and infV1.done / infV1.calls or 0
            bg.Visible = true; fill.BackgroundColor3 = Color3.fromRGB(60, 160, 90); fill.Size = UDim2.new(math.clamp(pct, 0, 1), 0, 1, 0)
            lbl.TextColor3 = Color3.fromRGB(235, 255, 235)
            lbl.Text = string.format(" INF %s  %%%d  (%d/%d)", GENV.SPRB_MN((infV1.name:gsub("Block$", ""))), math.floor(pct * 100), infV1.done, infV1.calls)
        elseif et then
            bg.Visible = true; fill.BackgroundColor3 = Color3.fromRGB(50, 100, 170); fill.Size = UDim2.new(math.clamp(ep, 0, 1), 0, 1, 0)
            lbl.TextColor3 = Color3.fromRGB(230, 240, 255); lbl.Text = et
        elseif st and st.cur then
            bg.Visible = true; fill.BackgroundColor3 = Color3.fromRGB(50, 100, 170)
            fill.Size = UDim2.new(math.clamp((st.idx - 1) / math.max(1, st.n), 0, 1), 0, 1, 0)
            lbl.TextColor3 = Color3.fromRGB(230, 240, 255)
            local rs = GENV.SPRB_RECST
            local KG = GENV.SPRB_BOXGEN
            if KG then
                local done = math.max(0, KG.nextI - #queue)
                fill.BackgroundColor3 = Color3.fromRGB(110, 80, 160)
                fill.Size = UDim2.new(math.clamp(done / math.max(1, KG.total), 0, 1), 0, 1, 0)
                lbl.Text = string.format(GENV.SPRB_L(" KUTU: %d / %d  %%%.1f | tur %d", " BOX: %d / %d  %.1f%% | round %d", " CAJA: %d / %d  %.1f%% | ronda %d"), done, KG.total, done / math.max(1, KG.total) * 100, st.batch or 1)
            elseif rs and not rs.said then
                fill.BackgroundColor3 = Color3.fromRGB(150, 110, 40)
                fill.Size = UDim2.new(math.clamp(rs.done / math.max(1, rs.total), 0, 1), 0, 1, 0)
                lbl.Text = string.format(GENV.SPRB_L(" Yap\u{0131}: %d/%d  %%%d | tur %d", " Build: %d/%d  %d%% | round %d", " Obra: %d/%d  %d%% | ronda %d"), rs.done, rs.total, math.floor(rs.done / math.max(1, rs.total) * 100), st.batch or 1)
            elseif st.batch then lbl.Text = " " .. GENV.SPRB_T("sb_batch", st.batch, #queue)
            elseif st.n > 1 then lbl.Text = " " .. GENV.SPRB_T("sb_piece", st.idx, st.n, #queue)
            else lbl.Text = string.format(" %s . %d  ", matName, ownedOf(blockName)) .. GENV.SPRB_T("sb_job", #queue) end
        else
            bg.Visible = false; lbl.TextColor3 = Color3.fromRGB(150, 220, 150)
            local dupTxt = (lastInf.name == blockName and lastInf.amt > 0) and ("  -> +" .. lastInf.amt .. " dup") or ""
            lbl.Text = string.format(" %s . %d%s", matName, ownedOf(blockName), dupTxt)
        end
        task.wait((infRunning or busy or (GENV.SPRB_ST and GENV.SPRB_ST.cur)) and 0.15 or 0.4)
    end
end)
refreshGrid()
task.spawn(function() while gui.Parent do pcall(GENV.SPRB_LAG.tick, 0.5); task.wait(0.5) end end)
if GENV.SPRB_LANG ~= "tr" then pcall(GENV.SPRB_LHOOK) end
log("Placer v7b hazir (v7 + TASIMA 60 (tur hep dolu, ic ice bloklar ayri tura, her turda arac birak-al) + IC ICE BLOK DUZELTME (servo carpismasi kapali, ayri grup) + TIK NEDENI + GENIS BEKLEME (300 stud) + SADECE SERVO TASIR + SERVO YAPISMA KONTROLU + ORTADA 2 SERVO (buyuk blok, tuzak) + OTURMAYAN TEK TEK + ONCE BAGLA SONRA AT + EKSIK PORTAL DUZELTME + FIZIK IZLEYICI (SPRB_fizik.txt) + GOVDEYE 4 SERVO + SERVO CARPISMASI KAPALI + GITHUB PARCALARI (surus, labirent ve butun hareketler, yapi listesi) + CANAVARLAR + 41 TUZAK TURU + DENGELI DAGILIM + DONUS ODASI (portallar) + ONCEDEN SERVO + HER SEFER YENI LABIRENT (8 bulmaca, kure, el, odul) + TUZAKLAR TEK SEFERDE YERINE + AYARLAR SEKMESI KALKTI + HAREKET DUZELTME (sirayla tek istek, parca basina 2 tasiyici, bekci, anchor kontrolu) + 2 KATLI LABIRENT + 12 TUZAK + PORTAL + KOLTUK + HAREKETLI HARITALAR (yaklasinca) + DEVASA LABIRENT PARKUR + 14 YENI YAPI + KUCUK SURUS PENCERESI + YATIRMA (R T) + CIRPAN KANAT + LABIRENT PIST EJDERHA + DUR DEVAM + TASIYICI YERI SECIMI (olmazsa baska blok) + YAZILI YON TUSLARI + SAGDAKI DUGMELER KALKTI + SURUS TEK SEKMEDE + MAP / SURUS SEKMELERI + SURUS PENCERESI + BENI TAKIP ET + PANEL HER YERDEN TASINIR + HAZIR YAPI PAKETI (surus / arsa disi, internetten liste) + SURERKEN PLACER VE DIGER ALETLER CALISIR + DIL ANINDA DEGISIR + ALINAMAYAN ESYAYI SIL + YAPIYI SUR (kendi yapin, WASD, dur devam) + DAMLALIK + GERI AL + 1 TASIYICIYA 48 BLOK + SURME TESTI (12 parca 1 tasiyici, WASD, otomatik karsilastirma) + ESYA TESTI DUZELTME (geri cekme once, karsilastirma blogu) + ESKI LOG SAKLANIR + SPRB_BAGLA ALETI (placer bagla tuslari kalkti, yon, kutu secme) + ESYA TASIMA TESTI + BLOK IZLE + HESAPLAMA DUZELTME (once arac sonra INF, istek basina 8, tek tur) + SABITLEME DUZELTME (cevapsiz istege ikinci istek yok) + AYNI BLOK tek is + TROWEL ALMAZSA YENISI + TEK GIRIS EKRANI + BAGLA TIKI (solda) + TEST YAPISI (410 blok, sabit) + HIZ PAKETI (hizli arac alma, arsa ici toplu tasima, sahneye ayni anda, arsa disinda yerinde boyut denemesi yok, seyrek log yazma) + SUNUCU ISARETI olcumu + TASI: coklu dondur/klon + bagla modu kendisi kapanir + KOYUNCA BAGLA kutusu + SERVO BASINA COK BLOK (gruplar) + takilinca kendisi devam + kaybolan blok yeniden + baglama tekrari + ONCE SERVO, yetmezse Motor/teker + TASIYICILAR HERKESTE GORUNMEZ (saydamlik 100) + teker carpismasi acik + TAKILMA izleme/bekleme + SERVO BASINA BLOK TESTI (silmez) + arsa disi Trowel denemesi yok + SET SET TEST (DEVAM ET) + KARISIK TASIYICI (Motor+Servo+teker) + BUTUN ESYALAR testi (konumlar, ic ice, devam eder) + SABITLEME tekrari + TASIYICI TESTI (piston/teker/hinge) + YERINDE BOYUT + eski parca en son silinir + INF tek sefer + yan yatirma iki adim + tur 500/900/elle + SERVOSUZ tasima (arsa ici dogrudan, disi Trowel, olmazsa Servo) + YENI COGALTMA (elde kac varsa hepsi, envanter 0 olunca birak-al) + YAN YATIRMA + G/Y/D kutulari + INF blokta hep acik + HAZIR AYARLAR sekmesi (Guvenli/Dengeli/Hizli/Cok hizli/Ozel, olculen hiz) + KALAN SURE + HIZ TESTI + INF v2 dizili toplu tasima + BAGLI LISTE + BAGLA MODU (tek tik esya, cift tik butun tur, baglanacaklar kutusu, koyma kapali) + INF v2 EN BASTA (cogalt + hedefe tasi) + envanter bekleme 150 sn + OTOMATIK BAGLAMA (kontrol sec, turler, 250lik / TEK istek, oto-bagla) + BUYUTUCU ile ESYA COGALTMA (dip dibe kopya) + ESYA: gercek model onizleme + temas kilidi (dip dibe, ic ice degil) + CIHAZ sorusu (Mobil/PC) + MOBIL mod (nisangah, KOY/DONDUR/COKLU/KUTU SEC/TEMIZLE/DURDUR/PANEL) + AYARLAR: otomatik INF v1/v2/KAPALI + 1lik esya modu (aciklamali) + COKLU KOYMA hep surer (tur eldeki kadar, dusenler sonraki tura, sahne 120x120 kucukte bosluk 3) + KUTU eksen basina 500 (parca parca kuyruk, 10000 ustu onay) + dil sonrasi GEREKENLER ekrani (3 dil) + KUTU GxYxD + dil tek sefer (BYS ile ortak) + ESYA GRUPLARI oyundan (kose isareti: yildiz/bayrak) + sahne merkez 80x80 + yukari kat + carpisma TASIMADAN ONCE kapanir + eslesmeyen Servo teshisi + ENVANTER TAZELE kurali (kullanilabilir<gereken: arac birak-al) + 1lik esya tek-tek + ESYA gorunumu ANA sayfada (Bloklar/Etkilesimli/Sus ve Diger/Favoriler) + sahne araligi max(blok,Servo)+10 + Servo genis eslesme + toplu tek Servo tekrari + TUR TEMIZLIGI (artik Servo) + olcek tutmazsa beklemeden tek-tek + YAPI CARPISMASI sunucuda kapali, bitince acilir + ESYALAR oyundaki gibi (sahip olunan, ikon, 3D) + ARSA takim rengiyle (isinlaninca kaymaz) + DURDUR dugmesi + kapanista artik temizligi + isinlan gorunmez zemin + olumde bekle/kaldigi yerden + envanter AZALINCA arac birak-al + blok gelmezse kuyruk durur + ESYALAR sayfasi (kategoriler) + DUZELTME: Queue bekleme blok sayisina gore (son 20 blok sahneye donuyordu) + sahne blok boyuna gore 4 stud aralik/kat + olcek hep birlikte beklenir, INF sadece gerekirse + istek 4 sn kurali + Servo gelmezse kuyruk durur + turlar arasi arac birak-al + bitince araclar cantaya + SIRA kilidi + MANUEL OZET tek satir + yapi ONIZLE/ISINLAN/ilerleme/bitti + serbest blok sabitle + TOPLU 400 + SIRA 400/1k/3k (tek cerceve onizleme + ustunde adet, once tek seferde INF v1) + otobuild koyma (40 istek havada, olcek paralel, boya 2000lik) + IZLEYICI dinlemesiz (KAYDET tek tarama) + TOPLU 20/50/100/200/300 (izgara sahne, Anchored+Queue 50lik paket, Servo siniri, PPart bekleme) + IZLEYICI v3 anlik kayit .json+.Build (surekli izleme sadece KAYIT acikken) + .Build yukleme + HIZLI eksik + TOPLU TUR (20li: tek Anchored + tek QueueBlocksRequest, dusenler tek tek) + YAPI IZLEYICI birlesik v2 (tur, weld, sira) + KAYITLI YAPI birebir kur (ayni konum+renk) + EKSIK kontrol + BOYAMA duzeltildi {{blok,renk}} + TASI/BOYUT + tusu olcek satirini ac/kapa (oyun gibi) + HAZIR YAPILAR sekmesi + ANA PANEL SAYACI (INF cubugu, parca i/n, kuyruk) + COKLU SECME tutamac gorunur + CANLI KUTU SECME + tutamac yon duzeltme + parca grubu tek blok gibi tasi/buyut + olcek reddedilince dogru anda ZORLA INF (klon ON-INF kaldirildi, cift INF yok) + INF partili gonderim (sayac donmaz) + INF sirasinda is zaman asimi durur (INF v2 gibi) + respawn sonrasi envanter okuma duzeltildi + PARCA MAX X/Z=250 (Z ekseni 252 ustunu reddediyordu) + GRUP BOYUT INF bastan tek seferde (parca x slot, eski parcalar silinmeden ONCE) + INF sonrasi blok gelmezse seed temizle+tekrar dene + scaleTo isRegularBlock hatasi giderildi + olunce araclar geri gelir) | senin surum + v6h (GUI gizleme iptal) | v6g (v5s + OTOMATIK INF: boyut/klon/yerlestirmede envanter yetmezse blok uretir) | v5s (v5r + INF v1/v2 paneli, otobuild ile birebir, her blok ve her esya icin) | v5r (v5q + oyun benzeri Tasi/Boyut paneli, modlu tutamaclar, birakinca otomatik uygulama, Klonla) | v5q (v5p + Trowel gibi ok/halka/boyut tutamaclari, BOYUT sonrasi yanlis kirmizi isaret duzeltildi) | v5p (v5o + SPRB_Tasi + SPRB_Boyut araclari + CC YONTEM) | v5o (v5n + ONIZLEME stil/saydamlik + TIKLA MODU) | v5n (v5m + SERVO GIZLI + donen blok kirmizi isaret ve asama dokumu) | v5m (v5l + SIRA x20/x40/x100 + hazir ayar 10 EN IYI 0.8sn) | v5l (v5k + konulan blok takibi: elle Anchored acilinca donus kontrolu, SPRB_placer_bloklar.txt)")
notify(GENV.SPRB_T("n_ready"))