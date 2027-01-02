-- MRLUK_Izleyici v4.5  |  Mr.Luk Izleyici: butun izleyiciler TEK pencerede, sekmeli
-- SADECE IZLER: sunucuya istek gondermez, hicbir seyi degistirmez / engellemez, agdan kod indirmez.
-- HER SEY KAPALI BASLAR: Ayarlar sekmesinden tek tek acilir, yesil = kaydediliyor. Script ozellikleri sadece elle acilir.
-- Sekmeler: Ayarlar, Canli, Nesne, Istek, Analiz, Harpun, Alet, Envanter, Ekstra, Karakter, Kontrol, Trafik, Zaman, Kiyas, Script, Ek arac, Kayit. Gonderilecek dosya: workspace/MRLUK_Izleyici/0_RAPOR.txt
local IZ = {}
-- onceki acilistan kalan script ortuleri geri alinsin; izleyici kendi isini hep ASIL fonksiyonlarla yapar (kendi yazdigi dosya scriptin sayilmasin)
do local g = (getgenv and getgenv()) or _G; local s = g.MRLUK_SCRIPT; if type(s) == "table" and s.geri then pcall(s.geri) end end
local Instance, writefile, readfile, appendfile, isfile, makefolder, isfolder = Instance, writefile, readfile, appendfile, isfile, makefolder, isfolder
local setclipboard, hookfunction, hookmetamethod, getconnections, isnetworkowner, gethiddenproperty, getrawmetatable, setreadonly = setclipboard, hookfunction, hookmetamethod, getconnections, isnetworkowner, gethiddenproperty, getrawmetatable, setreadonly
-- butun araclar cekirdekteki TEK KORUMALI KANCAYI dinler; hicbiri kendi istek kancasini kurmaz
local function KANCA() return ((getgenv and getgenv()) or _G).MRLUK_TAKIP_HOOK6 end

-- ################ TAM ################
IZ.tam = function(...)
--[[ MRLUK_TamIzle_v4.7.lua -- Full Build Analyzer (bagimsiz, SADECE GOZLEM) | v3.8 + v3.9..v4.6 TEK DOSYADA BIRLESIK
  v4.7: HYDROXIDE OZU (salt okuma): buffer arguman cozumu, cagiran fonksiyon kaynak:satir, remote dinleyici haritasi (getconnections),
        arac script sabit/upvalue dokumu, istege bagli Bindable izleme. Engelleme/tekrar gonderme/deger degistirme ALINMADI.
  v4.6: ERKEN KAYIT (kancalar yuklenince acilir, BASLA oncesi istekler on kayda girer) + ARSA DISI TAHMIN (istek gitmeden once tahmin, sonra gercekle karsilastirma)
  v4.5: karakter temas/tutma/efekt izleyici (yalniz kendi karakterin) | v4.4: tasima analizi (kim kimle gitti, collision zaman cizelgesi, arsa disi)
  v4.3: defter + DeleteTool/servo omru + arsa siniri yorungesi | v4.2: Scale izleyici | v4.1: collision/anchor/ozellik izleyici (tum bloklar)
  v4.0: klasor (MRLUK_Analiz/), 1sn efekt/durum/ic-ice serileri, arsa disi analizi, RF okuma (OKUMA/ARG ANLAMI) | v3.9: ortak saat, JSONL, istek eslestirme, tasima etkisi
  Cikti klasoru: workspace/MRLUK_Analiz/ (arsa disi dosyalari ArsaDisi/ altinda)
  v3.8: YAZIM kancasi artik VARSAYILAN KAPALI (YAZIM dugmesi); namecall kancasi v3.6 ile ayni davranir.
  v3.7: vector tipi, ping (ham kayitta), KIM koydu (nc/fn), IZLEME (12 sn blok durumu: ag sahibi/kok/hiz), YAZIM kancasi onceki kanca varsa da kurulur.
  v3.6: HAM ISTEK KAYDI (MRLUK_istekler_v3.txt: her giden istegin argumanlari replay edilebilir bicimde, nil bosluklari dahil),
        BLOK KARTI (MRLUK_blok_kartlari_v3.txt: anchor/collision/yogunluk/efekt/servo guc/ayar/kuvvet), MOVER izleme (BodyPosition vb. olusma anini ve degerlerini yazar),
        ISLEM DETAY (her arac isleminin hangi blokta neyi degistirdigi eski->yeni).

  v1'in tum ozellikleri + plandaki v3 ozellikleri tek dosyada:
   CORE      : Logger (sirali #no, tekrar birlestirme, hiz siniri, parcali dosya), olay zaman cizelgesi,
               ObjectRegistry (her bloga benzersiz ID + degisiklik gecmisi, silinen blogun son bilgisi korunur)
   MONITORS  : RemoteMonitor (giden namecall + cache'li fonksiyon kancasi, gelen OnClientEvent, istatistik,
               arguman tipleri, cagri araligi, hangi tool elde, yapi islemi IS#no ile blok olaylarina baglanir)
               BlockMonitor (tam dunya/yerel konum, boyut G/Y/D, rotasyon, tam CFrame, anchor, collision,
               saydamlik, materyal, renk, efekt; olusma/silinme/tasinma/donme/boyut; ARSA DISI)
               MechanismMonitor (Servo/Motor/Piston/Switch/Hinge/Rotor/Wheel/Seat: MValues, Attribute,
               Hinge+Prismatic hedef/mevcut aci, hiz, tork, acik/kapali, hareket gecmisi)
               ToolMonitor, PlayerMonitor (SADECE kendi karakterin), MapMonitor (ilk tarama + canli takip + indeks)
   ANALYZERS : konum/rotasyon, olcu (toplam genislik/yukseklik/derinlik), baglanti (blok<->mekanizma),
               yapi gruplama, tur sayaci, yapi malzeme/olcu listesi, goruntu A/B farki
   PERF      : FPS, ping, bellek, izleme maliyeti
   EXPORT    : MRLUK_tamizle_v3.txt (tam log) | MRLUK_bloklar_v3.txt (blok gecmisi) | MRLUK_ozet_v3.txt | MRLUK_harita_v3.txt

  KURALLAR: sadece kendi client'inda gozlem. Istek DEGISTIRMEZ / ENGELLEMEZ / TEKRAR GONDERMEZ, kod cikarmaz,
  korumayi atlatmaz, kick engellemez. Baska oyuncularin bloklari/konumlari kaydedilmez.
  NOT: istemcide blok gorunmesi, sunucunun istegi kabul ettiginin tek basina kaniti degildir; sunucu yaniti,
  istemci gozlemi ve gercek sonuc ayri kayitlardir.
  Kullanim: calistir -> BASLA -> (oyna/insa et) -> DURDUR VE KAYDET -> dosyalari workspace klasorunden al.
]]--

pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "TamIzle", Text = "v4.7 yukleniyor...", Duration = 4}) end)
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local Stats = game:GetService("Stats")
local RepStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local LP = Players.LocalPlayer
local GENV = (getgenv and getgenv()) or _G

-- onceki surumu temizle (v1/v2/v3)
if GENV.MRLUK3_Cleanup then pcall(GENV.MRLUK3_Cleanup) end
pcall(function()
    for _, n in ipairs({"MRLUK_TamIzleGui", "MRLUK_TamIzleV3Gui"}) do
        local o = CoreGui:FindFirstChild(n); if o then o:Destroy() end
        if gethui then local o2 = gethui():FindFirstChild(n); if o2 then o2:Destroy() end end
    end
end)

-- ===================================================================== AYARLAR
local CFG = {
    OUT_LOG = "MRLUK_tamizle_v3.txt", OUT_BLOCKS = "MRLUK_bloklar_v3.txt",
    OUT_SUM = "MRLUK_ozet_v3.txt", OUT_MAP = "MRLUK_harita_v3.txt", OUT_CAT = "MRLUK_katalog_v3.txt",
    OUT_RAW = "MRLUK_istekler_v3.txt", OUT_CARDS = "MRLUK_blok_kartlari_v3.txt",
    RAW_HEADER = "-- HAM ISTEK KAYDI (v3.8). I(yol,id) = Instance; CFrame.new(12 deger); [i]=nil bosluklari acik yazilir. Replay: rf:InvokeServer(table.unpack(ARGS,1,ARGS.n))\n",
    PART_LINES = 6000,      -- log dosyasi bu satirda parcalanir (_p2, _p3...)
    FLUSH_EVERY = 3,        -- sn
    MOVE_EPS = 0.05, ROT_EPS = 0.9999, MOVE_COOLDOWN = 1.0,
    BATCH = 40,             -- poll basina blok
    MAX_HIST = 200,         -- blok basina gecmis satiri
    RATE_CAT = 150,          -- kategori basina satir/sn
    REMOTE_RATE = 10,       -- remote basina satir/sn
    MAX_IDX = 80000, CELL = 64,
}
local OPT = {scopeAll = true, rfResult = false, trackPos = false, liveMap = true, writeHook = (GENV and GENV.MRLUK_TZ_YAZIM == true) or false}

local S = {}
local function resetS()
    S = {tracking = S.tracking or false, runId = S.runId or 0, t0 = os.clock(), seq = 0, merged = 0, suppressed = 0,
        req = 0, reqSup = 0, inc = 0, opSeq = 0, blkPlaced = 0, blkRemoved = 0, blkMoved = 0, blkRot = 0,
        blkSize = 0, blkProp = 0, blkOutside = 0, mapObjs = 0, clicks = 0, mechEv = 0, toolUse = 0, tps = 0,
        nListen = 0, fxEv = 0, ayarEv = 0, forceEv = 0, contactEv = 0, impulseEv = 0, fps = 0, ping = 0, mem = 0, plot = nil,
        raw = {lines = {}, n = 0, dirty = false}}
end
resetS()

-- ===================================================================== BAGLANTI YONETIMI
local groups = {}
local function bind(g, c) local t = groups[g]; if not t then t = {}; groups[g] = t end; t[#t + 1] = c; return c end
local function unbind(g)
    local t = groups[g]
    if t then for _, c in ipairs(t) do pcall(function() c:Disconnect() end) end groups[g] = {} end
end
local function unbindAll() for g in pairs(groups) do unbind(g) end end

-- ===================================================================== LOGGER / ZAMAN CIZELGESI
local UI = {push = function() end}
local lines, partIdx, dirty = {}, 1, false
local lastKey, lastCnt = nil, 0
local rate = {}

local function stampStr()
    local ok, ms = pcall(function() return DateTime.now().UnixTimestampMillis end)
    if not ok or not ms then ms = os.time() * 1000 end
    return os.date("!%H:%M:%S", math.floor(ms / 1000)) .. string.format(".%03d +%.3f", ms % 1000, os.clock() - S.t0)
end
local function partName(i)
    if i == 1 then return CFG.OUT_LOG end
    return (CFG.OUT_LOG:gsub("%.txt$", "_p" .. i .. ".txt"))
end
local function writeOut(name, text)
    if not writefile then return false end
    local ok = pcall(writefile, name, text)
    return ok
end
local function flushLog()
    local rw = S.raw
    if rw and rw.dirty then
        rw.dirty = false
        writeOut(CFG.OUT_RAW, CFG.RAW_HEADER .. table.concat(rw.lines, "\n"))
    end
    if not dirty then return end
    dirty = false
    writeOut(partName(partIdx), table.concat(lines, "\n"))
end
local function pushLine(s)
    lines[#lines + 1] = s; dirty = true
    if #lines >= CFG.PART_LINES then
        writeOut(partName(partIdx), table.concat(lines, "\n"))
        partIdx += 1; lines = {}; dirty = false
    end
end
local function pendingRepeat()
    if lastCnt > 1 then pushLine("                       ^ ayni satir x" .. lastCnt) end
    lastKey, lastCnt = nil, 0
end
local function emit(cat, msg)
    local key = cat .. "|" .. msg
    if key == lastKey then lastCnt += 1; S.merged += 1; return end
    pendingRepeat()
    lastKey, lastCnt = key, 1
    S.seq += 1
    local line = string.format("[%s] #%06d %-8s| %s", stampStr(), S.seq, cat, msg)
    pushLine(line)
    local hk39 = GENV.MRLUK3_OnLine; if hk39 then pcall(hk39, cat, line) end
    UI.push(cat, line)
end
local function allow(cat)
    local sec = math.floor(os.clock())
    local r = rate[cat]
    if not r then r = {sec = sec, n = 0, drop = 0}; rate[cat] = r end
    if r.sec ~= sec then
        if r.drop > 0 then emit("SISTEM", r.drop .. " satir hiz siniri nedeniyle bastirildi (" .. cat .. ")") end
        r.sec = sec; r.n = 0; r.drop = 0
    end
    r.n += 1
    if r.n > CFG.RATE_CAT then r.drop += 1; S.suppressed += 1; return false end
    return true
end
local function L(cat, msg) if allow(cat) then emit(cat, msg) end end   -- hiz sinirli
local LF = emit                                                        -- zorunlu
local function notify(t)
    pcall(function() StarterGui:SetCore("SendNotification", {Title = "TamIzle v3", Text = tostring(t), Duration = 3}) end)
end

-- ===================================================================== YARDIMCILAR (konum/rotasyon/olcu analizi)
local function n2(x)
    if x ~= x then return "NaN" end
    if math.abs(x) > 1e7 then return string.format("%.2e", x) end
    return string.format("%.2f", x)
end
local function v3(v) return n2(v.X) .. "/" .. n2(v.Y) .. "/" .. n2(v.Z) end
local function finiteV(v) return math.abs(v.X) < 1e7 and math.abs(v.Y) < 1e7 and math.abs(v.Z) < 1e7 and v.X == v.X and v.Y == v.Y and v.Z == v.Z end
local function rotDeg(cf)
    local rx, ry, rz = cf:ToOrientation()
    return string.format("%.0f/%.0f/%.0f", math.deg(rx), math.deg(ry), math.deg(rz))
end
local function cfFull(cf)
    local c = {cf:GetComponents()}
    for i, x in ipairs(c) do c[i] = string.format("%.3f", x) end
    return table.concat(c, ",")
end
local function rgb(c) return string.format("%d,%d,%d", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)) end
local function num(n)
    if n ~= n or n == math.huge or n == -math.huge then return tostring(n) end
    if n == math.floor(n) then return tostring(n) end
    return string.format("%.3f", n)
end

local zonePart, blocksRoot = nil, nil
local function toLocal(pos)
    if not zonePart then return nil end
    local ok, lp = pcall(function() return zonePart.CFrame:PointToObjectSpace(pos) end)
    return ok and lp or nil
end
local function locStr(pos) local lp = toLocal(pos); return lp and v3(lp) or "?" end
local function isOutside(pp)
    local lp = toLocal(pp.Position)
    if not lp then return false end
    local hx, hz = zonePart.Size.X / 2, zonePart.Size.Z / 2
    return (math.abs(lp.X) > hx + 1) or (math.abs(lp.Z) > hz + 1)
end
local function aabb(pp)
    local cf, sz = pp.CFrame, pp.Size
    local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
    local hx = (math.abs(r00) * sz.X + math.abs(r01) * sz.Y + math.abs(r02) * sz.Z) / 2
    local hy = (math.abs(r10) * sz.X + math.abs(r11) * sz.Y + math.abs(r12) * sz.Z) / 2
    local hz = (math.abs(r20) * sz.X + math.abs(r21) * sz.Y + math.abs(r22) * sz.Z) / 2
    return Vector3.new(x - hx, y - hy, z - hz), Vector3.new(x + hx, y + hy, z + hz)
end
local function vmin(a, b) return Vector3.new(math.min(a.X, b.X), math.min(a.Y, b.Y), math.min(a.Z, b.Z)) end
local function vmax(a, b) return Vector3.new(math.max(a.X, b.X), math.max(a.Y, b.Y), math.max(a.Z, b.Z)) end

local idOf = function() return nil end   -- Reg tanimlaninca guncellenir
-- ===================================================================== ARGUMAN OZETLEYICI
local function summ(v, depth, deep)
    depth = depth or 0
    local t = typeof(v)
    if t == "Instance" then local id = idOf(v); return v.ClassName .. ":" .. v.Name .. (id and ("#" .. id) or "")
    elseif t == "CFrame" then
        local s = "CFrame@" .. v3(v.Position)
        if deep then s = s .. "[rot " .. rotDeg(v) .. "]" end
        return s
    elseif t == "Vector3" then return "Vec@" .. v3(v)
    elseif t == "Color3" then return "RGB(" .. rgb(v) .. ")"
    elseif t == "string" then return '"' .. (#v > 28 and v:sub(1, 28) .. "..." or v) .. '"'
    elseif t == "number" then return num(v)
    elseif t == "boolean" or t == "EnumItem" or t == "nil" then return tostring(v)
    elseif t == "table" then
        if depth > (deep and 3 or 1) then return "{...}" end
        local n = #v
        if n > 6 then   -- uzun liste: tur sayimi + blok ID'leri (log sismesin)
            local cnt, order, ids = {}, {}, {}
            for i = 1, n do
                local e, key = v[i], nil
                if typeof(e) == "Instance" then
                    key = e.Name
                    local id = idOf(e); if id and #ids < 12 then ids[#ids + 1] = id end
                elseif type(e) == "table" then
                    local f = e[1]
                    key = "{" .. (typeof(f) == "Instance" and f.Name or typeof(f)) .. (typeof(e[2]) == "Color3" and ("," .. rgb(e[2])) or ",...") .. "}"
                    if typeof(f) == "Instance" then local id = idOf(f); if id and #ids < 12 then ids[#ids + 1] = id end end
                else key = typeof(e) end
                if not cnt[key] then cnt[key] = 0; order[#order + 1] = key end
                cnt[key] += 1
            end
            local parts = {}
            for i, k in ipairs(order) do
                if i > 6 then parts[#parts + 1] = "..."; break end
                parts[#parts + 1] = k .. " x" .. cnt[k]
            end
            return "[" .. n .. " oge: " .. table.concat(parts, ", ") .. (#ids > 0 and (" | id " .. table.concat(ids, ",") .. (n > #ids and ",..." or "")) or "") .. "]"
        end
        local parts, cn = {}, 0
        local isArr = n > 0
        for k, vv in pairs(v) do
            cn += 1
            if cn > (deep and 14 or 6) then parts[#parts + 1] = "..."; break end
            if isArr and type(k) == "number" then parts[#parts + 1] = summ(vv, depth + 1, deep)
            else parts[#parts + 1] = tostring(k) .. "=" .. summ(vv, depth + 1, deep) end
        end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    return t
end
local function safeSumm(v, deep) local ok, s = pcall(summ, v, 0, deep); return ok and s or "?" end
local function typeSig(args)
    local t = {}
    for i = 1, math.min(args.n or #args, 10) do t[#t + 1] = typeof(args[i]) end
    return table.concat(t, ",")
end
local function summArgs(args, deep)
    local parts, n = {}, args.n or #args
    for i = 1, math.min(n, 10) do parts[#parts + 1] = "a" .. i .. "=" .. safeSumm(args[i], deep) end
    if n > 10 then parts[#parts + 1] = "...(+" .. (n - 10) .. ")" end
    return table.concat(parts, " | ")
end

-- ===================================================================== OBJECT REGISTRY (blok kimligi + gecmis)
local Reg
idOf = function(inst)
    if not Reg then return nil end
    local r = Reg.byModel[inst] or Reg.partMap[inst]
    return r and r.id or nil
end
local function resetReg()
    Reg = {all = {}, live = {}, mechs = {}, byModel = {}, partMap = setmetatable({}, {__mode = "k"}),
        seq = 0, edgeSet = {}, nEdges = 0, fxRecs = {}, forceRecs = {}}
end
resetReg()

local curOp = nil         -- son yapi islemi (remote -> blok olay eslestirme)
local placeQ = {}         -- BuildingTool.RF ile istenen yerlestirmeler
-- v3.2 kancalari (ust duzey yerel degisken limiti icin tek tabloda; gercek tanimlar "v3.2" bolumunde)
local HK = {winEvent = function() end, winOpen = function() end, ttEquip = function() end, ttUnequip = function() end, ttUse = function() end,
    servoSweepFn = function() end, addForceFn = function() end, contactNewFn = function() end, weightNewFn = function() end, servoFxFn = function() end}
local activeTool = "?"
-- v3.6: HAM ISTEK serilestirici (replay edilebilir; nil bosluklari dahil)
local function rawNum(x)
    if x ~= x then return "(0/0)" end
    if x == math.huge then return "math.huge" elseif x == -math.huge then return "-math.huge" end
    return string.format("%.9g", x)
end
HK.rawSer = function(v, depth)
    depth = depth or 0
    local t = typeof(v)
    if t == "nil" then return "nil"
    elseif t == "boolean" then return tostring(v)
    elseif t == "number" then return rawNum(v)
    elseif t == "string" then return string.format("%q", v)
    elseif t == "Vector3" then return "Vector3.new(" .. rawNum(v.X) .. "," .. rawNum(v.Y) .. "," .. rawNum(v.Z) .. ")"
    elseif t == "Vector2" then return "Vector2.new(" .. rawNum(v.X) .. "," .. rawNum(v.Y) .. ")"
    elseif t == "vector" then return "vector.create(" .. rawNum(v.x) .. "," .. rawNum(v.y) .. "," .. rawNum(v.z) .. ")"
    elseif t == "CFrame" then
        local c = {v:GetComponents()}
        for i, x in ipairs(c) do c[i] = rawNum(x) end
        return "CFrame.new(" .. table.concat(c, ",") .. ")"
    elseif t == "Color3" then return "Color3.new(" .. rawNum(v.R) .. "," .. rawNum(v.G) .. "," .. rawNum(v.B) .. ")"
    elseif t == "EnumItem" then return tostring(v)
    elseif t == "Instance" then
        local full = ""
        pcall(function() full = v:GetFullName() end)
        local id = idOf(v)
        return "I(" .. string.format("%q", full) .. (id and (',"' .. id .. '"') or "") .. ")"
    elseif t == "table" then
        if depth > 5 then return "{...}" end
        local maxn = 0
        for k in pairs(v) do if type(k) == "number" and k > maxn and k <= 64 then maxn = k end end
        local parts, seen = {}, {}
        for i = 1, maxn do parts[#parts + 1] = "[" .. i .. "]=" .. HK.rawSer(v[i], depth + 1); seen[i] = true end
        local extra = 0
        for k, vv in pairs(v) do
            if not seen[k] then
                extra += 1
                if extra > 24 then parts[#parts + 1] = "..."; break end
                parts[#parts + 1] = "[" .. (type(k) == "string" and string.format("%q", k) or tostring(k)) .. "]=" .. HK.rawSer(vv, depth + 1)
            end
        end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    return "<" .. t .. ">"
end
HK.lastBuild = {}
HK.ping = function()
    local ok, v = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
    return (ok and type(v) == "number") and v or -1
end
HK.rawEmit = function(method, src, args, who, full, opId)
    local rw = S.raw
    if not rw or #rw.lines >= 40000 then return end
    rw.n += 1
    local n = args.n or #args
    local parts = {}
    for i = 1, math.min(n, 12) do parts[#parts + 1] = "[" .. i .. "]=" .. HK.rawSer(args[i], 0) end
    rw.lines[#rw.lines + 1] = string.format("[%s] RAW#%05d %s(%s) | elde=%s | kaynak=%s | %s | %s | ping=%d | ARGS={n=%d,%s}",
        stampStr(), rw.n, method, src, activeTool, who, opId, full, math.floor(HK.ping() + 0.5), n, table.concat(parts, ","))
    rw.dirty = true
end
local function opTag(now)
    if curOp and now - curOp.t < 2 then return " | " .. curOp.id end
    return ""
end
local function histAdd(rec, text)
    local h = rec.hist
    if #h >= CFG.MAX_HIST then table.remove(h, 2) end
    h[#h + 1] = string.format("[%s] %s", stampStr(), text)
end

local MEKANIZMA = {Servo = true, Piston = true, Motor = true, BoatMotor = true, Switch = true, CarSeat = true, Seat = true,
    Wheel = true, Rotor = true, Hinge = true}
local MEK_KEYS = {"Servo", "Piston", "Motor", "Switch", "Hinge", "Rotor", "Wheel", "Engine", "Thruster", "Propeller", "Seat"}
local function isMechName(nm)
    if MEKANIZMA[nm] then return true end
    for _, k in ipairs(MEK_KEYS) do if string.find(nm, k, 1, true) then return true end end
    return false
end
local function getPP(inst)
    if inst:IsA("BasePart") then return inst end
    if inst:IsA("Model") then
        return inst:FindFirstChild("PPart") or inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end
local function blockEffects(model)
    local fx = {}
    for _, c in ipairs(model:GetDescendants()) do
        if c:IsA("ParticleEmitter") then fx[#fx + 1] = "partikul"
        elseif c:IsA("Sound") then fx[#fx + 1] = "ses:" .. ((c.SoundId or ""):match("%d+") or "?")
        elseif c:IsA("PointLight") or c:IsA("SpotLight") or c:IsA("SurfaceLight") then fx[#fx + 1] = "isik"
        elseif c:IsA("Beam") then fx[#fx + 1] = "beam"
        elseif c:IsA("Trail") then fx[#fx + 1] = "trail"
        elseif c:IsA("Fire") or c:IsA("Smoke") or c:IsA("Sparkles") then fx[#fx + 1] = string.lower(c.ClassName)
        end
    end
    return fx
end
local function mvalStr(model)
    local extra = {}
    local mv = model:FindFirstChild("MValues") or model:FindFirstChild("Configuration")
    if mv then
        local parts = {}
        for _, v in ipairs(mv:GetChildren()) do if v:IsA("ValueBase") then parts[#parts + 1] = v.Name .. "=" .. tostring(v.Value) end end
        if #parts > 0 then extra[#extra + 1] = "MValues{" .. table.concat(parts, ",") .. "}" end
    end
    local binds = model:FindFirstChild("Binds")
    if binds then extra[#extra + 1] = "Binds=" .. #binds:GetChildren() end
    return table.concat(extra, " ")
end
local function blockDesc(rec)
    local pp = rec.pp
    local cf, sz = pp.CFrame, pp.Size
    return string.format("dunya %s | yerel %s | boyut %s (G%.2f Y%.2f D%.2f) | rot %s | CF[%s] | anchor %s | collision %s | saydam %.2f | %s | RGB %s",
        v3(cf.Position), locStr(cf.Position), v3(sz), sz.X, sz.Y, sz.Z, rotDeg(cf), cfFull(cf),
        tostring(pp.Anchored), tostring(pp.CanCollide), pp.Transparency, pp.Material.Name, rgb(pp.Color))
end
local function snapOf(pp)
    return {cf = pp.CFrame, size = pp.Size, color = pp.Color, anch = pp.Anchored, coll = pp.CanCollide,
        trans = pp.Transparency, mat = pp.Material}
end

-- ===================================================================== BAGLANTI ANALIZI
local function ownerOf(part) return part and Reg.partMap[part] or nil end
local function addEdge(a, b, how)
    if not a or not b or a == b then return end
    local k = a.id < b.id and (a.id .. ">" .. b.id) or (b.id .. ">" .. a.id)
    if Reg.edgeSet[k] then return end
    Reg.edgeSet[k] = true
    Reg.nEdges += 1
    a.links[b.id] = b; b.links[a.id] = a
    if a.mech or b.mech then   -- genel kaynak tum bloklari degil, mekanizma baglarini loglar
        local txt = string.format("%s %s <-> %s %s (%s)", a.name, a.id, b.name, b.id, how)
        L("BAGLANTI", "KURULDU | " .. txt)
        histAdd(a, "BAGLANTI | " .. txt); histAdd(b, "BAGLANTI | " .. txt)
    end
end
local function scanLinks(rec)
    if not rec.alive then return end
    pcall(function()
        for _, d in ipairs(rec.model:GetDescendants()) do
            if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
                addEdge(ownerOf(d.Part0), ownerOf(d.Part1), d.ClassName)
            elseif d:IsA("Constraint") then
                local a0, a1 = d.Attachment0, d.Attachment1
                addEdge(ownerOf(a0 and a0.Parent), ownerOf(a1 and a1.Parent), d.ClassName)
            elseif d:IsA("ObjectValue") and d.Parent and d.Parent.Name == "Binds" then
                local tgt = d.Value
                if tgt then addEdge(rec, Reg.byModel[tgt] or ownerOf(tgt), "Bind:" .. d.Name) end
            end
        end
    end)
end
local function rescanLinks()
    for _, rec in ipairs(Reg.all) do scanLinks(rec) end
end

-- ===================================================================== MEKANIZMA MONITORU
local HINGE_PROPS = {"Enabled", "ActuatorType", "CurrentAngle", "TargetAngle", "AngularVelocity", "AngularSpeed",
    "MotorMaxTorque", "ServoMaxTorque", "LimitsEnabled", "LowerAngle", "UpperAngle"}
local PRISM_PROPS = {"Enabled", "ActuatorType", "CurrentPosition", "TargetPosition", "Speed", "Velocity",
    "MotorMaxForce", "ServoMaxForce", "LowerLimit", "UpperLimit"}
local FAST = {CurrentAngle = 5, CurrentPosition = 0.5}   -- surekli degisen degerler: bu kadar fark olunca logla

local function readProps(inst, list)
    local out = {}
    for _, p in ipairs(list) do
        local ok, v = pcall(function() return inst[p] end)
        if ok then out[p] = v end
    end
    return out
end
local FXPROPS = {
    ParticleEmitter = {"Enabled", "Rate", "LightEmission", "Texture"}, Sound = {"Playing", "Volume", "PlaybackSpeed", "SoundId", "Looped"},
    PointLight = {"Enabled", "Brightness", "Range", "Color"}, SpotLight = {"Enabled", "Brightness", "Range", "Angle", "Color"},
    SurfaceLight = {"Enabled", "Brightness", "Range", "Angle", "Color"}, Beam = {"Enabled", "Width0", "Width1", "Segments"},
    Trail = {"Enabled"}, Fire = {"Enabled", "Heat", "Size"}, Smoke = {"Enabled", "Size", "Opacity", "RiseVelocity"},
    Sparkles = {"Enabled"}, Highlight = {"Enabled"}, Explosion = {"BlastRadius", "BlastPressure", "Visible"},
}
local FXEXTRA = {
    ParticleEmitter = {"Lifetime", "Speed", "Size", "Color", "Rate", "Acceleration", "Rotation", "SpreadAngle", "Drag", "Transparency", "TimeScale", "VelocityInheritance", "EmissionDirection"},
    Beam = {"Color", "Transparency", "Width0", "Width1", "LightEmission", "CurveSize0", "CurveSize1"}, Trail = {"Lifetime", "Color", "MinLength", "Transparency", "LightEmission"},
    Sound = {"Volume", "PlaybackSpeed", "RollOffMaxDistance", "RollOffMinDistance", "SoundGroup"},
    PointLight = {"Brightness", "Range", "Color", "Shadows"}, SpotLight = {"Brightness", "Range", "Angle", "Color"}, SurfaceLight = {"Brightness", "Range", "Angle", "Color"},
    Fire = {"Heat", "Size", "Color", "SecondaryColor"}, Smoke = {"Opacity", "Size", "RiseVelocity", "Color"}, Explosion = {"BlastRadius", "BlastPressure", "DestroyJointRadiusPercent", "ExplosionType"},
}
local function pv(v)
    local t = typeof(v)
    if t == "number" then return num(v) elseif t == "Color3" then return "RGB(" .. rgb(v) .. ")" end
    return tostring(v)
end
local function fxDesc(d, extra)
    local props = readProps(d, FXPROPS[d.ClassName] or {})
    local parts = {}
    for _, p in ipairs(FXPROPS[d.ClassName] or {}) do if props[p] ~= nil then parts[#parts + 1] = p .. "=" .. pv(props[p]) end end
    if extra then
        for _, p in ipairs(FXEXTRA[d.ClassName] or {}) do
            local ok, v = pcall(function() return d[p] end)
            if ok and v ~= nil then parts[#parts + 1] = p .. "=" .. tostring(v) end
        end
    end
    return table.concat(parts, " ")
end
local FORCECLS = {BodyForce = true, BodyThrust = true, BodyVelocity = true, BodyAngularVelocity = true, BodyGyro = true, BodyPosition = true,
    VectorForce = true, LinearVelocity = true, AngularVelocity = true, Torque = true, LineForce = true, AlignPosition = true, AlignOrientation = true, Explosion = true}
local function forceInfo(d)
    local c = d.ClassName
    local function g(p) local ok, v = pcall(function() return d[p] end); if ok then return v end return nil end
    local function mag(v) if typeof(v) == "Vector3" then return v.Magnitude elseif type(v) == "number" then return math.abs(v) end return 0 end
    local main, extra
    if c == "BodyForce" or c == "BodyThrust" or c == "VectorForce" then main = g("Force"); extra = (c == "VectorForce") and ("goreli=" .. tostring(g("RelativeTo"))) or ""
    elseif c == "BodyVelocity" then main = g("Velocity"); extra = "MaxForce=" .. tostring(g("MaxForce"))
    elseif c == "BodyAngularVelocity" then main = g("AngularVelocity"); extra = "MaxTorque=" .. tostring(g("MaxTorque"))
    elseif c == "BodyGyro" then main = g("MaxTorque"); extra = "P=" .. tostring(g("P")) .. " D=" .. tostring(g("D"))
    elseif c == "BodyPosition" then main = g("MaxForce"); extra = "hedef=" .. tostring(g("Position")) .. " P=" .. tostring(g("P"))
    elseif c == "LinearVelocity" then main = g("VectorVelocity"); extra = "MaxForce=" .. tostring(g("MaxForce"))
    elseif c == "AngularVelocity" then main = g("AngularVelocity"); extra = "MaxTorque=" .. tostring(g("MaxTorque"))
    elseif c == "Torque" then main = g("Torque")
    elseif c == "LineForce" then main = g("Magnitude"); extra = "ters-kare=" .. tostring(g("InverseSquareLaw"))
    elseif c == "AlignPosition" then main = g("MaxForce"); extra = "tepki=" .. tostring(g("Responsiveness"))
    elseif c == "AlignOrientation" then main = g("MaxTorque"); extra = "tepki=" .. tostring(g("Responsiveness"))
    elseif c == "Explosion" then main = g("BlastPressure"); extra = "yaricap=" .. tostring(g("BlastRadius")) .. " gorunur=" .. tostring(g("Visible"))
    end
    local en = g("Enabled"); if en == nil then en = true end
    return {type = c, mag = mag(main), dir = typeof(main) == "Vector3" and main or Vector3.zero, extra = extra or "", enabled = en}
end
local function addCon(rec, d)
    if rec.conSet[d] then return end
    rec.conSet[d] = true
    rec.cons[#rec.cons + 1] = d
    if not rec.mech then rec.mech = true; Reg.mechs[#Reg.mechs + 1] = rec end
end
local function addFx(rec, d)
    if rec.fxState[d] then return end
    rec.fxState[d] = readProps(d, FXPROPS[d.ClassName])
    if #rec.fx == 0 then Reg.fxRecs[#Reg.fxRecs + 1] = rec end
    rec.fx[#rec.fx + 1] = d
end
local function bindVB(rec, d)
    if rec.vb[d] then return end
    rec.vb[d] = true
    bind("plot", d.Changed:Connect(function(v)
        if not S.tracking then return end
        S.ayarEv += 1
        local txt = string.format("DEGER | %s %s | %s.%s = %s%s", rec.name, rec.id, d.Parent and d.Parent.Name or "?", d.Name, safeSumm(v), opTag(os.clock()))
        histAdd(rec, "AYAR " .. txt); L("AYAR", txt)
    end))
end
local CONTENT_SKIP = {Weld = true, WeldConstraint = true, Motor6D = true, Attachment = true, SpecialMesh = true, BlockMesh = true, Decal = true, Texture = true, SurfaceAppearance = true, TouchTransmitter = true}
local function classifyAdd(rec, d)
    if d:IsA("BasePart") then Reg.partMap[d] = rec; return end
    if FXPROPS[d.ClassName] then addFx(rec, d)
    elseif d:IsA("HingeConstraint") or d:IsA("PrismaticConstraint") then addCon(rec, d)
    elseif d:IsA("ValueBase") then bindVB(rec, d)
    elseif FORCECLS[d.ClassName] then HK.addForceFn(rec, d) end
end
local function servoGeometry(rec, initial)
    if not rec.alive then return end
    scanLinks(rec)
    local out, pp = {}, rec.pp
    for _, d in ipairs(rec.model:GetDescendants()) do
        if d:IsA("BasePart") then
            local rel = pp.CFrame:ToObjectSpace(d.CFrame)
            out[#out + 1] = string.format("PARCA %s | boyut %s | PPart-yerel konum %s rot %s", d.Name, v3(d.Size), v3(rel.Position), rotDeg(rel))
        elseif d:IsA("HingeConstraint") then
            local a0, a1 = d.Attachment0, d.Attachment1
            out[#out + 1] = string.format("MENTESE %s | Att0 %s yerel %s rot %s | Att1 %s yerel %s rot %s | dunya eksen %s | limit %s [%s..%s] | tur %s",
                d.Name, a0 and a0.Parent and a0.Parent.Name or "?", a0 and v3(a0.CFrame.Position) or "?", a0 and rotDeg(a0.CFrame) or "?",
                a1 and a1.Parent and a1.Parent.Name or "?", a1 and v3(a1.CFrame.Position) or "?", a1 and rotDeg(a1.CFrame) or "?",
                a0 and v3(a0.WorldAxis) or "?", tostring(d.LimitsEnabled), num(d.LowerAngle), num(d.UpperAngle), tostring(d.ActuatorType))
        elseif d:IsA("JointInstance") then
            local p0, p1 = d.Part0, d.Part1
            if p0 and p1 then
                local rel = p1.CFrame:ToObjectSpace(p0.CFrame)
                out[#out + 1] = string.format("KAYNAK %s | %s <-> %s | C0 %s C1 %s | Part0'in Part1'e gore yerel konum %s rot %s", d.ClassName, p0.Name, p1.Name,
                    v3(d.C0.Position), v3(d.C1.Position), v3(rel.Position), rotDeg(rel))
            end
        elseif d:IsA("WeldConstraint") and d.Part0 and d.Part1 then
            local rel = d.Part1.CFrame:ToObjectSpace(d.Part0.CFrame)
            out[#out + 1] = string.format("KAYNAK WeldConstraint | %s <-> %s | yerel konum %s rot %s", d.Part0.Name, d.Part1.Name, v3(rel.Position), rotDeg(rel))
        end
    end
    for oid, o in pairs(rec.links) do
        if o.alive and o.pp.Parent and not o.mech then
            local l = o.pp.CFrame:PointToObjectSpace(pp.Position)
            local h = o.pp.Size / 2
            local inside = math.abs(l.X) <= h.X and math.abs(l.Y) <= h.Y and math.abs(l.Z) <= h.Z
            out[#out + 1] = string.format("PARTNER %s %s | servo PPart merkezi blok-yerel %s | blok boyutu %s | merkez blok ICINDE: %s | TAM ORTADA: %s | yuzeye kalan %s",
                o.name, oid, v3(l), v3(o.pp.Size), inside and "EVET" or "HAYIR", l.Magnitude < 0.05 and "EVET" or "HAYIR",
                v3(Vector3.new(h.X - math.abs(l.X), h.Y - math.abs(l.Y), h.Z - math.abs(l.Z))))
        end
    end
    rec.geo = out
    for _, l in ipairs(out) do
        local t = string.format("%s %s | %s", rec.name, rec.id, l)
        histAdd(rec, "SERVO " .. l)
        if not initial then LF("SERVO", t) end
    end
end
local function watchContent(rec, initial)
    task.delay(0.8, function()
        if not rec.alive then return end
        local cls, fxl, vals = {}, {}, {}
        pcall(function()
            for _, d in ipairs(rec.model:GetDescendants()) do
                classifyAdd(rec, d)
                if not d:IsA("BasePart") and not CONTENT_SKIP[d.ClassName] then cls[d.ClassName] = (cls[d.ClassName] or 0) + 1 end
                if FXPROPS[d.ClassName] then fxl[#fxl + 1] = "[" .. d.ClassName .. " " .. d.Name .. ": " .. fxDesc(d, true) .. "]" end
                if d:IsA("ValueBase") then vals[#vals + 1] = (d.Parent and d.Parent.Name .. "." or "") .. d.Name .. "=" .. safeSumm(d.Value) end
                for ak, av in pairs(d:GetAttributes()) do vals[#vals + 1] = "ATTR " .. d.Name .. "." .. ak .. "=" .. safeSumm(av) end
            end
            for ak, av in pairs(rec.model:GetAttributes()) do vals[#vals + 1] = "ATTR model." .. ak .. "=" .. safeSumm(av) end
        end)
        local cp = {}
        for k, v in pairs(cls) do cp[#cp + 1] = k .. "=" .. v end
        table.sort(cp)
        local txt = string.format("ICERIK | %s %s | %s%s%s", rec.name, rec.id, table.concat(cp, " "),
            #fxl > 0 and (" | EFEKT " .. table.concat(fxl, " ")) or "", #vals > 0 and (" | AYAR " .. table.concat(vals, ",")) or "")
        histAdd(rec, txt)
        if not initial then L("ICERIK", txt) end
        if rec.mech then task.delay(0.5, function() pcall(servoGeometry, rec, initial); pcall(HK.servoSweepFn, rec, initial) end) end
        bind("plot", rec.model.DescendantAdded:Connect(function(d)
            if not S.tracking or not rec.alive then return end
            classifyAdd(rec, d)
            if d:IsA("BasePart") or CONTENT_SKIP[d.ClassName] then return end
            local t2 = string.format("ICERIK + | %s %s | %s %s%s", rec.name, rec.id, d.ClassName, d.Name, FXPROPS[d.ClassName] and (" | " .. fxDesc(d)) or "")
            histAdd(rec, t2); L("ICERIK", t2)
        end))
        bind("plot", rec.model.DescendantRemoving:Connect(function(d)
            if not S.tracking or not rec.alive or d:IsA("BasePart") or CONTENT_SKIP[d.ClassName] then return end
            local t2 = string.format("ICERIK - | %s %s | %s %s", rec.name, rec.id, d.ClassName, d.Name)
            histAdd(rec, t2); L("ICERIK", t2)
        end))
        if not rec.mech then
            bind("plot", rec.model.AttributeChanged:Connect(function(a)
                if not S.tracking then return end
                S.ayarEv += 1
                local t3 = string.format("ATTRIBUTE | %s %s | %s = %s", rec.name, rec.id, a, safeSumm(rec.model:GetAttribute(a)))
                histAdd(rec, "AYAR " .. t3); L("AYAR", t3)
            end))
        end
    end)
end

local function setupMech(rec)
    task.delay(0.5, function()
        if not rec.alive then return end
        pcall(function()
            for _, d in ipairs(rec.model:GetDescendants()) do
                if d:IsA("HingeConstraint") or d:IsA("PrismaticConstraint") then addCon(rec, d) end
            end
            bind("plot", rec.model.AttributeChanged:Connect(function(a)
                if not S.tracking then return end
                S.mechEv += 1
                local txt = string.format("ATTRIBUTE | %s %s | %s = %s", rec.name, rec.id, a, safeSumm(rec.model:GetAttribute(a)))
                histAdd(rec, "MEKANIZMA " .. txt); L("MEKANIZ", txt)
            end))
            local binds = rec.model:FindFirstChild("Binds")
            if binds then
                bind("plot", binds.ChildAdded:Connect(function(c) if S.tracking then L("BAGLANTI", "BIND EKLENDI | " .. rec.name .. " " .. rec.id .. " | " .. c.Name) end; scanLinks(rec) end))
                bind("plot", binds.ChildRemoved:Connect(function(c) if S.tracking then L("BAGLANTI", "BIND KALDIRILDI | " .. rec.name .. " " .. rec.id .. " | " .. c.Name) end end))
            end
        end)
        local mv = mvalStr(rec.model)
        if mv ~= "" then L("MEKANIZ", string.format("BASLANGIC | %s %s | %s", rec.name, rec.id, mv)) end
    end)
end
local function mechLoop(run)
    while S.tracking and S.runId == run do
        for _, rec in ipairs(Reg.mechs) do
            if rec.alive and rec.cons then
                for ci, c in ipairs(rec.cons) do
                    if c.Parent then
                        local props = c:IsA("HingeConstraint") and HINGE_PROPS or PRISM_PROPS
                        local cur = readProps(c, props)
                        local st = rec.mstate[ci]
                        local first = false
                        if not st then st = {}; rec.mstate[ci] = st; first = true end
                        local base, chg = {}, {}
                        for _, p in ipairs(props) do
                            local v = cur[p]
                            if v ~= nil then
                                local old = st[p]
                                if first then
                                    st[p] = v
                                    base[#base + 1] = p .. "=" .. (type(v) == "number" and num(v) or tostring(v))
                                else
                                    local changed
                                    if type(v) == "number" then
                                        local step = FAST[p]
                                        changed = step and math.abs(v - old) >= step or (not step and math.abs(v - old) > 0.001)
                                    else changed = (old ~= v) end
                                    if changed then
                                        st[p] = v
                                        local note = ""
                                        if p == "AngularVelocity" then note = (v ~= 0 and old == 0) and " (CALISIYOR)" or ((v == 0 and old ~= 0) and " (DURDU)" or "") end
                                        if p == "Enabled" then note = v and " (ACIK)" or " (KAPALI)" end
                                        chg[#chg + 1] = p .. " " .. (type(old) == "number" and num(old) or tostring(old)) .. " -> " .. (type(v) == "number" and num(v) or tostring(v)) .. note
                                    end
                                end
                            end
                        end
                        if first then
                            local txt = string.format("BASLANGIC | %s %s | %s | %s", rec.name, rec.id, c.ClassName, table.concat(base, " "))
                            histAdd(rec, "MEKANIZMA " .. txt); L("MEKANIZ", txt)
                        elseif #chg > 0 then
                            S.mechEv += 1
                            local txt = string.format("HAREKET | %s %s | %s | %s%s", rec.name, rec.id, c.ClassName, table.concat(chg, "; "), opTag(os.clock()))
                            histAdd(rec, "MEKANIZMA " .. txt); L("MEKANIZ", txt)
                        end
                    end
                end
            end
        end
        for _, rec in ipairs(Reg.fxRecs) do
            if rec.alive then
                for _, d in ipairs(rec.fx) do
                    if d.Parent then
                        local cur, st, chg = readProps(d, FXPROPS[d.ClassName]), rec.fxState[d], {}
                        for _, p in ipairs(FXPROPS[d.ClassName]) do
                            local v, o = cur[p], st[p]
                            if v ~= nil then
                                local diff
                                if type(v) == "number" and type(o) == "number" then diff = math.abs(v - o) > 0.001 else diff = (v ~= o) end
                                if diff then st[p] = v; chg[#chg + 1] = p .. " " .. pv(o) .. " -> " .. pv(v) end
                            end
                        end
                        if #chg > 0 then
                            S.fxEv += 1
                            local txt = string.format("DEGISTI | %s %s | %s %s | %s%s", rec.name, rec.id, d.ClassName, d.Name, table.concat(chg, "; "), opTag(os.clock()))
                            histAdd(rec, "EFEKT " .. txt); L("EFEKT", txt)
                        end
                    end
                end
            end
        end
        task.wait(0.2)
    end
end

-- ===================================================================== BLOK MONITORU
local function registerBlock(inst, pp, initial)
    if Reg.byModel[inst] then return end
    Reg.seq += 1
    local rec = {id = string.format("B%04d", Reg.seq), name = inst.Name, model = inst, pp = pp, born = os.clock(),
        alive = true, hist = {}, snap = snapOf(pp), lastMove = 0, mech = isMechName(inst.Name), links = {}, nchg = 0, forces = {}, fstate = {}, cons = {}, mstate = {}, conSet = {}, fx = {}, fxState = {}, vb = {}, first = pp.CFrame, pathLen = 0, geo = {}}
    Reg.byModel[inst] = rec
    Reg.all[#Reg.all + 1] = rec
    Reg.live[#Reg.live + 1] = rec
    if inst:IsA("BasePart") then Reg.partMap[inst] = rec end
    for _, d in ipairs(inst:GetDescendants()) do if d:IsA("BasePart") then Reg.partMap[d] = rec end end
    local out = isOutside(pp)
    rec.outside = out
    if not initial then S.blkPlaced += 1 end
    if out then S.blkOutside += 1 end
    local desc = blockDesc(rec)
    histAdd(rec, (initial and "BASLANGIC (mevcut)" or "OLUSTURULDU") .. " | " .. desc)
    if not initial then
        local fx = blockEffects(inst)
        local mv = mvalStr(inst)
        L("BLOK", string.format("KONDU | %s %s%s | %s%s%s%s%s", inst.Name, rec.id, rec.mech and " [MEKANIZMA]" or "", desc,
            out and "  <<< ARSA DISI" or "",
            (#fx > 0) and (" | efekt: " .. table.concat(fx, ",")) or "",
            (mv ~= "") and (" | " .. mv) or "", opTag(os.clock())))
        local lb = HK.lastBuild[inst.Name]
        if lb and os.clock() - lb.t < 4 then
            rec.placedBy = tostring(lb.src) .. (lb.exec and "/exec" or "/oyun")
            L("BLOK", string.format("KIM | %s %s | istek kaynagi %s (nc=namecall, fn=fonksiyon kancasi) cagiran %s | %.2fs once", inst.Name, rec.id, rec.placedBy, tostring(lb.who), os.clock() - lb.t))
        end
        for qi, q in ipairs(placeQ) do
            if q.name == inst.Name and os.clock() - q.t < 3 then
                L("BLOK", string.format("YERLESTIRME KONTROL | %s %s | istenen dunya %s rot %s | gerceklesen dunya %s rot %s | fark %.2f | %s",
                    inst.Name, rec.id, v3(q.cf.Position), rotDeg(q.cf), v3(pp.Position), rotDeg(pp.CFrame), (pp.Position - q.cf.Position).Magnitude, q.id or "?"))
                table.remove(placeQ, qi)
                break
            end
        end
        if curOp and os.clock() - curOp.t < 2 then
            L("SONUC", string.format("%s | istemcide gozlem: blok algilandi %s %s (sunucu kabulunun tek basina kaniti degil)", curOp.id, inst.Name, rec.id))
        end
    end
    if not initial then HK.winEvent("KONDU", rec); HK.contactNewFn(rec) end
    HK.weightNewFn(rec, initial)
    if rec.mech then Reg.mechs[#Reg.mechs + 1] = rec; setupMech(rec) end
    watchContent(rec, initial)
    if not initial then   -- v3.6: mover/kuvvet nesnelerini OLUSTUGU ANDA yakala (0.8 sn beklemeden)
        bind("plot", inst.DescendantAdded:Connect(function(d)
            if S.tracking and rec.alive and FORCECLS[d.ClassName] then pcall(HK.moverNew, rec, d) end
        end))
        for _, d in ipairs(inst:GetDescendants()) do if FORCECLS[d.ClassName] then pcall(HK.moverNew, rec, d) end end
        pcall(HK.cardNew, rec)
        pcall(HK.probe, rec)
    end
    if not initial then task.delay(0.6, function() scanLinks(rec) end) end
end

local function onBlockRemoved(inst)
    if not S.tracking then return end
    local rec = Reg.byModel[inst]
    if not rec or not rec.alive then return end
    rec.alive = false
    rec.died = os.clock()
    S.blkRemoved += 1
    local pos, size = "?", "?"
    pcall(function() pos = v3(rec.pp.Position); size = v3(rec.pp.Size) end)
    if pos == "?" then pos = v3(rec.snap.cf.Position); size = v3(rec.snap.size) end
    local lastCF = rec.snap.cf
    pcall(function() lastCF = rec.pp.CFrame end)
    local txt = string.format("SILINDI | %s %s | ILK konum %s (yerel %s) rot %s -> SON konum %s (yerel %s) rot %s | toplam yol %.1f | son boyut %s | omur %.1fs | degisiklik %d%s",
        rec.name, rec.id, v3(rec.first.Position), locStr(rec.first.Position), rotDeg(rec.first), pos, finiteV(lastCF.Position) and locStr(lastCF.Position) or "?", rotDeg(lastCF),
        rec.pathLen, size, os.clock() - rec.born, rec.nchg, opTag(os.clock()))
    histAdd(rec, txt); L("BLOK", txt)
    HK.winEvent("SILINDI", rec)
    pcall(HK.cardDie, rec)
    for oid, other in pairs(rec.links) do
        if other.alive and (other.mech or rec.mech) then
            L("BAGLANTI", string.format("KOPTU | silinen %s %s -> bagli %s %s", rec.name, rec.id, other.name, oid))
            histAdd(other, string.format("BAGLANTI KOPTU | silinen %s %s", rec.name, rec.id))
        end
    end
end

local function change(rec, kind, detail, now)
    rec.nchg += 1
    local txt = string.format("%s | %s %s | %s | yerel %s%s", kind, rec.name, rec.id, detail, locStr(rec.pp.Position), opTag(now))
    histAdd(rec, txt)
    L("BLOK", txt)
    HK.winEvent(kind, rec, detail)
end
local function diffRec(rec, now)
    local pp, s = rec.pp, rec.snap
    local cf, sz = pp.CFrame, pp.Size
    if (sz - s.size).Magnitude > 0.001 then
        S.blkSize += 1
        change(rec, "BOYUT", string.format("%s -> %s (G%+.2f Y%+.2f D%+.2f)", v3(s.size), v3(sz), sz.X - s.size.X, sz.Y - s.size.Y, sz.Z - s.size.Z), now)
        s.size = sz
    end
    if now - rec.lastMove >= CFG.MOVE_COOLDOWN then
        local moved = (cf.Position - s.cf.Position).Magnitude > CFG.MOVE_EPS
        local rotd = s.cf.LookVector:Dot(cf.LookVector) < CFG.ROT_EPS or s.cf.UpVector:Dot(cf.UpVector) < CFG.ROT_EPS
        if moved or rotd then
            rec.lastMove = now
            local out = isOutside(pp)
            local flag = ""
            if out then flag = "  <<< ARSA DISI"; if not rec.outside then S.blkOutside += 1 end end
            rec.outside = out
            if moved then
                S.blkMoved += 1
                local d = cf.Position - s.cf.Position
                if finiteV(cf.Position) and finiteV(s.cf.Position) then rec.pathLen += d.Magnitude end
                change(rec, "TASINDI", string.format("%s -> %s (delta %+.2f/%+.2f/%+.2f, mesafe %.2f)%s", v3(s.cf.Position), v3(cf.Position), d.X, d.Y, d.Z, d.Magnitude, flag), now)
            end
            if rotd then
                S.blkRot += 1
                change(rec, "DONDURULDU", string.format("rot %s -> %s%s", rotDeg(s.cf), rotDeg(cf), moved and "" or flag), now)
            end
            s.cf = cf
        end
    end
    if pp.Anchored ~= s.anch then S.blkProp += 1; change(rec, "ANCHOR", tostring(s.anch) .. " -> " .. tostring(pp.Anchored), now); s.anch = pp.Anchored end
    if pp.CanCollide ~= s.coll then S.blkProp += 1; change(rec, "COLLISION", tostring(s.coll) .. " -> " .. tostring(pp.CanCollide), now); s.coll = pp.CanCollide end
    if math.abs(pp.Transparency - s.trans) > 0.001 then S.blkProp += 1; change(rec, "SAYDAMLIK", string.format("%.2f -> %.2f", s.trans, pp.Transparency), now); s.trans = pp.Transparency end
    if pp.Material ~= s.mat then S.blkProp += 1; change(rec, "MATERYAL", s.mat.Name .. " -> " .. pp.Material.Name, now); s.mat = pp.Material end
    if pp.Color ~= s.color then S.blkProp += 1; change(rec, "RENK", rgb(s.color) .. " -> " .. rgb(pp.Color), now); s.color = pp.Color end
end
local function pollBlocks(run)   -- MERKEZI degisiklik takipcisi: parca parca tarar, degismeyeni loglamaz
    local i = 1
    while S.tracking and S.runId == run do
        local live = Reg.live
        local n = 0
        while n < CFG.BATCH do
            local rec = live[i]
            if not rec then i = 1; break end
            if not rec.alive then
                live[i] = live[#live]; live[#live] = nil
            else
                if rec.pp.Parent then pcall(diffRec, rec, os.clock()) end
                i += 1
            end
            n += 1
        end
        task.wait(0.06)
    end
end

local function findPlot()
    local root = workspace:FindFirstChild("Blocks")
    blocksRoot = root
    if not root then return nil end
    local names = {LP.Name, LP.DisplayName}
    if LP.Team then names[#names + 1] = LP.Team.Name end
    for _, nm in ipairs(names) do
        local f = root:FindFirstChild(nm)
        if f then return f end
    end
    return nil
end
local function findZone(plot)
    local ref, n = Vector3.zero, 0
    for _, c in ipairs(plot:GetChildren()) do
        local pp = getPP(c)
        if pp then ref += pp.Position; n += 1; if n >= 30 then break end end
    end
    if n > 0 then ref /= n else
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        ref = hrp and hrp.Position or Vector3.zero
    end
    local best, bestD, cnt = nil, math.huge, 0
    local k = 0
    for _, z in ipairs(workspace:GetDescendants()) do
        k += 1; if k % 2000 == 0 then task.wait() end
        if z:IsA("BasePart") and string.find(z.Name, "Zone", 1, true) and not (blocksRoot and z:IsDescendantOf(blocksRoot)) then
            cnt += 1
            local d = (z.Position - ref).Magnitude
            if cnt <= 20 then LF("HARITA", string.format("ZONE %s | konum %s | boyut %s | uzaklik %.0f", z.Name, v3(z.Position), v3(z.Size), d)) end
            if d < bestD then best, bestD = z, d end
        end
    end
    zonePart = best
    LF("HARITA", string.format("%d zone bulundu | en yakin (senin arsan kabul): %s", cnt, best and best.Name or "yok"))
end
local function setupPlot(run)
    local function alive() return S.tracking and S.runId == run end
    local plot
    for i = 1, 60 do
        plot = findPlot()
        if plot or not alive() then break end
        if i == 1 then L("BLOK", "UYARI | arsa klasoru henuz yok (Workspace.Blocks." .. LP.Name .. "), bekleniyor...") end
        task.wait(0.5)
    end
    if not alive() then return end
    if not plot then
        LF("BLOK", "UYARI | arsa klasoru bulunamadi; blok izleme kapali (harita/oyuncu/remote calisir)")
        return
    end
    S.plot = plot
    findZone(plot)
    local kids = plot:GetChildren()
    LF("BLOK", string.format("arsa: %s | mevcut nesne %d | zone: %s", plot:GetFullName(), #kids, zonePart and zonePart.Name or "yok"))
    for i, c in ipairs(kids) do
        if not alive() then return end
        local pp = getPP(c)
        if pp then pcall(registerBlock, c, pp, true) end
        if i % 25 == 0 then task.wait() end
    end
    LF("BLOK", string.format("mevcut %d blok kaydedildi (BASLANGIC); mekanizma %d", #Reg.all, #Reg.mechs))
    rescanLinks()
    bind("plot", plot.ChildAdded:Connect(function(c)
        task.spawn(function()
            local pp, tries = getPP(c), 0
            while not pp and tries < 20 do task.wait(0.05); pp = getPP(c); tries += 1 end
            if pp and alive() then pcall(registerBlock, c, pp, false) end
        end)
    end))
    bind("plot", plot.ChildRemoved:Connect(onBlockRemoved))
    task.spawn(pollBlocks, run)
    task.spawn(mechLoop, run)
end

-- ===================================================================== TOOL MONITORU
local ToolStat, toolWatched = {}, setmetatable({}, {__mode = "k"})
local function watchTool(tool)
    if toolWatched[tool] then return end
    toolWatched[tool] = true
    local nm = tool.Name
    local ts = ToolStat[nm]
    if not ts then ts = {equip = 0, use = 0, first = nil, last = nil}; ToolStat[nm] = ts end
    bind("char", tool.Equipped:Connect(function()
        activeTool = nm; ts.equip += 1
        if S.tracking then L("TOOL", "ELE ALINDI | " .. nm); HK.ttEquip(nm) end
    end))
    bind("char", tool.Unequipped:Connect(function()
        if activeTool == nm then activeTool = "?" end
        if S.tracking then L("TOOL", "BIRAKILDI | " .. nm); HK.ttUnequip(nm) end
    end))
    bind("char", tool.Activated:Connect(function()
        if not S.tracking then return end
        S.toolUse += 1; ts.use += 1
        local now = os.clock()
        ts.first = ts.first or now; ts.last = now
        HK.ttUse(nm)
        local mouse = LP:GetMouse()
        local tgt = mouse.Target
        local rec = tgt and Reg.partMap[tgt]
        L("TOOL", string.format("KULLANILDI | %s | #%d | hedef %s%s | dunya %s", nm, ts.use, tgt and tgt.Name or "yok", rec and (" (" .. rec.id .. ")") or "", mouse.Hit and v3(mouse.Hit.Position) or "?"))
    end))
end

-- ===================================================================== OYUNCU MONITORU (yalnizca kendi karakterin)
local function posDesc(hrp)
    local _, ry = hrp.CFrame:ToOrientation()
    return string.format("dunya %s | arsa %s | yukseklik %.1f | yon %.0fdeg", v3(hrp.Position), locStr(hrp.Position), hrp.Position.Y, math.deg(ry))
end
local NOTABLE_STATE = {Freefall = true, Jumping = true, Landed = true, Seated = true, Swimming = true, Climbing = true,
    Dead = true, FallingDown = true, Ragdoll = true, PlatformStanding = true, GettingUp = true}
local function hookCharacter(char)
    unbind("char")
    if not char then return end
    local hum = char:WaitForChild("Humanoid", 5)
    if hum then
        bind("char", hum.StateChanged:Connect(function(old, new)
            if S.tracking and NOTABLE_STATE[new.Name] then L("OYUNCU", "DURUM | " .. old.Name .. " -> " .. new.Name) end
        end))
        bind("char", hum:GetPropertyChangedSignal("SeatPart"):Connect(function()
            if not S.tracking then return end
            local sp = hum.SeatPart
            if sp then
                local rec = Reg.partMap[sp]
                L("OYUNCU", string.format("KOLTUK | oturdu: %s (%s)%s", sp.Name, sp.ClassName, rec and (" " .. rec.id) or ""))
            else L("OYUNCU", "KOLTUK | kalkti") end
        end))
        bind("char", hum.Died:Connect(function() if S.tracking then LF("OYUNCU", "OLUM") end end))
    end
    for _, c in ipairs(char:GetChildren()) do if c:IsA("Tool") then watchTool(c) end end
    bind("char", char.ChildAdded:Connect(function(c) if c:IsA("Tool") then watchTool(c) end end))
    local bp = LP:FindFirstChildOfClass("Backpack")
    if bp then
        for _, c in ipairs(bp:GetChildren()) do if c:IsA("Tool") then watchTool(c) end end
        bind("char", bp.ChildAdded:Connect(function(c) if c:IsA("Tool") then watchTool(c) end end))
    end
end
local function playerLoop(run)
    local lastPos, lastT, total = nil, os.clock(), 0
    while S.tracking and S.runId == run do
        if OPT.trackPos then
            local char = LP.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local now, pos = os.clock(), hrp.Position
                if not lastPos then
                    L("KONUM", "BASLANGIC | " .. posDesc(hrp))
                    lastPos, lastT = pos, now
                else
                    local d = (pos - lastPos).Magnitude
                    if d > 2 then
                        local spd = d / math.max(0.001, now - lastT)
                        if d > 120 and spd > 250 then
                            S.tps += 1
                            L("OYUNCU", string.format("ISINLANMA | %s -> %s | %.0f stud", v3(lastPos), v3(pos), d))
                        else
                            total += d
                            L("KONUM", string.format("%s | hiz %.1f stud/sn | adim %.1f | toplam yol %.0f", posDesc(hrp), spd, d, total))
                        end
                        lastPos, lastT = pos, now
                    end
                end
            end
        end
        task.wait(0.5)
    end
end
local function installInput()
    local mouse = LP:GetMouse()
    bind("run", UIS.InputBegan:Connect(function(inp, gpe)
        if not S.tracking then return end
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            S.clicks += 1
            local hit, tgt = mouse.Hit and mouse.Hit.Position, mouse.Target
            local rec = tgt and Reg.partMap[tgt]
            L("TIK", string.format("sol | dunya %s | yerel %s | nesne %s%s%s", hit and v3(hit) or "?", hit and locStr(hit) or "?", tgt and tgt.Name or "yok", rec and (" (" .. rec.id .. ")") or "", gpe and " (UI uzeri)" or ""))
        end
    end))
end

-- ===================================================================== HARITA MONITORU (ilk tarama + canli + indeks)
local Map
local function newMap() return {idx = {}, cells = {}, nIdx = 0, addQ = {}, rmQ = {}, cats = {}, remotes = {}} end
Map = newMap()
local function cellKey(p) return math.floor(p.X / CFG.CELL) .. "," .. math.floor(p.Z / CFG.CELL) end
local function indexPart(p)
    if Map.idx[p] or Map.nIdx >= CFG.MAX_IDX then return end
    local k = cellKey(p.Position)
    Map.idx[p] = k
    local c = Map.cells[k]
    if not c then c = {}; Map.cells[k] = c end
    c[p] = true; Map.nIdx += 1
end
local function unindexPart(p)
    local k = Map.idx[p]
    if k then
        local c = Map.cells[k]; if c then c[p] = nil end
        Map.idx[p] = nil; Map.nIdx -= 1
    end
end
local function mapNear(pos, radius, limit)
    local res = {}
    local c = math.ceil(radius / CFG.CELL)
    local cx, cz = math.floor(pos.X / CFG.CELL), math.floor(pos.Z / CFG.CELL)
    for ix = cx - c, cx + c do
        for iz = cz - c, cz + c do
            local cell = Map.cells[ix .. "," .. iz]
            if cell then
                for p in pairs(cell) do
                    if p.Parent then
                        local d = (p.Position - pos).Magnitude
                        if d <= radius then res[#res + 1] = {p = p, d = d} end
                    end
                end
            end
        end
    end
    table.sort(res, function(a, b) return a.d < b.d end)
    local out = {}
    for i = 1, math.min(#res, limit or 50) do
        local p = res[i].p
        out[#out + 1] = string.format("%6.1f | %s | konum %s | boyut %s", res[i].d, p:GetFullName(), v3(p.Position), v3(p.Size))
    end
    return out
end
local function inSkip(d)
    local p = d
    while p and p ~= workspace do
        if p == blocksRoot then return true end
        if p:IsA("Model") and Players:GetPlayerFromCharacter(p) then return true end
        p = p.Parent
    end
    return false
end
local function notableKind(d)
    if d:IsA("BasePart") then
        if string.find(d.Name, "Zone", 1, true) then return "zone" end
        if d:IsA("Seat") or d:IsA("VehicleSeat") then return "koltuk" end
        if d:IsA("SpawnLocation") then return "spawn" end
        return nil
    end
    if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then return "etkilesim" end
    if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then return "remote" end
    if d:IsA("Model") and isMechName(d.Name) then return "mekanizma" end
    return nil
end
local listenRemote   -- ileri bildirim (remote bolumunde tanimlanir)

local function mapInitialScan(run)
    local function alive() return S.tracking and S.runId == run end
    local t1 = os.clock()
    blocksRoot = workspace:FindFirstChild("Blocks")
    Map = newMap()
    local all = workspace:GetDescendants()
    local classCount, topCount, topBox, nParts, n = {}, {}, {}, 0, 0
    for i, d in ipairs(all) do
        if not alive() then return end
        if not inSkip(d) then
            n += 1
            classCount[d.ClassName] = (classCount[d.ClassName] or 0) + 1
            local root = d
            while root.Parent and root.Parent ~= workspace do root = root.Parent end
            topCount[root] = (topCount[root] or 0) + 1
            if d:IsA("BasePart") then
                nParts += 1
                indexPart(d)
                local p, h = d.Position, d.Size / 2
                local box = topBox[root]
                if not box then topBox[root] = {min = p - h, max = p + h}
                else box.min = vmin(box.min, p - h); box.max = vmax(box.max, p + h) end
            end
            local k = notableKind(d)
            if k then
                local list = Map.cats[k]
                if not list then list = {}; Map.cats[k] = list end
                list[#list + 1] = d
            end
        end
        if i % 400 == 0 then task.wait() end
    end
    S.mapObjs = n
    -- remote envanteri (ReplicatedStorage)
    for _, d in ipairs(RepStorage:GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then Map.remotes[#Map.remotes + 1] = d end
    end
    -- rapor dosyasi
    local out = {"===== MRLUK HARITA ENVANTERI (v3) =====",
        string.format("nesne %d | parca %d | indekslenen %d | oyuncu arsalari/karakterler haric", n, nParts, Map.nIdx), ""}
    local cc = {}
    for k, v in pairs(classCount) do cc[#cc + 1] = {k, v} end
    table.sort(cc, function(a, b) return a[2] > b[2] end)
    out[#out + 1] = "--- sinif dagilimi (ilk 40) ---"
    for i = 1, math.min(#cc, 40) do out[#out + 1] = string.format("  %-28s %d", cc[i][1], cc[i][2]) end
    out[#out + 1] = ""; out[#out + 1] = "--- ust duzey nesneler (Workspace cocuklari) ---"
    local tops = {}
    for root, cnt in pairs(topCount) do tops[#tops + 1] = {root, cnt} end
    table.sort(tops, function(a, b) return a[2] > b[2] end)
    for i = 1, math.min(#tops, 120) do
        local root, cnt = tops[i][1], tops[i][2]
        local box = topBox[root]
        out[#out + 1] = string.format("  %-26s %-14s nesne %-6d %s", root.Name, root.ClassName, cnt,
            box and string.format("sinir %s .. %s (G%.0f Y%.0f D%.0f)", v3(box.min), v3(box.max), box.max.X - box.min.X, box.max.Y - box.min.Y, box.max.Z - box.min.Z) or "")
    end
    for kind, list in pairs(Map.cats) do
        out[#out + 1] = ""; out[#out + 1] = string.format("--- %s (%d) ---", kind, #list)
        for i = 1, math.min(#list, 80) do
            local d = list[i]
            local pos = "?"
            pcall(function() pos = v3(d:IsA("BasePart") and d.Position or (d:IsA("Model") and d:GetPivot().Position or d.Parent.Position)) end)
            out[#out + 1] = "  " .. d:GetFullName() .. " @ " .. pos
        end
    end
    out[#out + 1] = ""; out[#out + 1] = string.format("--- remote envanteri (ReplicatedStorage, %d) ---", #Map.remotes)
    for i = 1, math.min(#Map.remotes, 300) do out[#out + 1] = "  " .. Map.remotes[i].ClassName .. " " .. Map.remotes[i]:GetFullName() end
    writeOut(CFG.OUT_MAP, table.concat(out, "\n"))
    LF("HARITA", string.format("TARAMA BITTI | nesne %d | parca %d | remote %d | sure %.1fs | rapor -> %s", n, nParts, #Map.remotes, os.clock() - t1, CFG.OUT_MAP))
end
local function dumpAllParts()
    local out, fileNo, total = {}, 1, 0
    local function flushPart()
        if #out == 0 then return end
        local nm = fileNo == 1 and "MRLUK_harita_parcalar_v3.txt" or ("MRLUK_harita_parcalar_v3_p" .. fileNo .. ".txt")
        writeOut(nm, table.concat(out, "\n")); out = {}; fileNo += 1
    end
    local i = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        i += 1; if i % 500 == 0 then task.wait() end
        if d:IsA("BasePart") and not inSkip(d) then
            total += 1
            out[#out + 1] = string.format("%s | konum %s | boyut %s | rot %s", d:GetFullName(), v3(d.Position), v3(d.Size), rotDeg(d.CFrame))
            if #out >= 20000 then flushPart() end
        end
    end
    flushPart()
    LF("HARITA", string.format("TUM PARCALAR DOKULDU | %d parca | %d dosya (MRLUK_harita_parcalar_v3*.txt)", total, fileNo - 1))
end
local function mapLiveLoop(run)
    while S.tracking and S.runId == run do
        task.wait(2)
        if OPT.liveMap and (#Map.addQ > 0 or #Map.rmQ > 0) then
            local addQ, rmQ = Map.addQ, Map.rmQ
            Map.addQ, Map.rmQ = {}, {}
            local cnt, notes = {}, 0
            for _, d in ipairs(addQ) do
                if d.Parent then
                    cnt[d.ClassName] = (cnt[d.ClassName] or 0) + 1
                    if d:IsA("BasePart") then indexPart(d) end
                    local k = notableKind(d)
                    if k and notes < 10 then
                        notes += 1
                        local pos = "?"
                        pcall(function() pos = v3(d:IsA("BasePart") and d.Position or (d:IsA("Model") and d:GetPivot().Position or d.Parent.Position)) end)
                        L("HARITA", string.format("YENI %s | %s | %s", k, d:GetFullName(), pos))
                    end
                end
            end
            local rc = {}
            for _, r in ipairs(rmQ) do
                rc[r.cls] = (rc[r.cls] or 0) + 1
                if r.kind and notes < 10 then notes += 1; L("HARITA", string.format("SILINDI %s | %s", r.kind, r.name)) end
            end
            local function fmt(t) local p = {}; for k, v in pairs(t) do p[#p + 1] = k .. "=" .. v end; table.sort(p); return table.concat(p, " ") end
            S.mapObjs = math.max(0, S.mapObjs + #addQ - #rmQ)
            L("HARITA", string.format("CANLI | +%d -%d | + {%s} | - {%s}", #addQ, #rmQ, fmt(cnt), fmt(rc)))
        end
    end
end
local function installMapLive()
    bind("map", workspace.DescendantAdded:Connect(function(d)
        if not S.tracking then return end
        if listenRemote then listenRemote(d) end
        if OPT.liveMap and #Map.addQ < 5000 and not inSkip(d) then Map.addQ[#Map.addQ + 1] = d end
    end))
    bind("map", workspace.DescendantRemoving:Connect(function(d)
        if not S.tracking then return end
        if d:IsA("BasePart") then unindexPart(d) end
        if OPT.liveMap and #Map.rmQ < 5000 and not inSkip(d) then
            Map.rmQ[#Map.rmQ + 1] = {cls = d.ClassName, kind = notableKind(d), name = d.Name}
        end
    end))
end

-- ===================================================================== PERFORMANS
local Perf = {fpsMin = 1e9, fpsMax = 0, fpsSum = 0, n = 0, pingMax = 0, pingSum = 0, memMax = 0}
local frames = 0
local function perfLoop(run)
    local last = os.clock()
    while S.tracking and S.runId == run do
        task.wait(5)
        local now = os.clock()
        local fps = frames / math.max(0.001, now - last); frames = 0; last = now
        local ping, mem, inst = 0, 0, 0
        pcall(function() ping = LP:GetNetworkPing() * 1000 end)
        pcall(function() mem = Stats:GetTotalMemoryUsageMb() end)
        pcall(function() inst = Stats.InstanceCount end)
        S.fps, S.ping, S.mem = fps, ping, mem
        Perf.n += 1; Perf.fpsSum += fps; Perf.fpsMin = math.min(Perf.fpsMin, fps); Perf.fpsMax = math.max(Perf.fpsMax, fps)
        Perf.pingSum += ping; Perf.pingMax = math.max(Perf.pingMax, ping); Perf.memMax = math.max(Perf.memMax, mem)
        L("PERF", string.format("fps %.0f | ping %.0f ms | bellek %.0f MB | instance %d | log satir %d (birlestirilen %d, bastirilan %d) | izlenen blok %d",
            fps, ping, mem, inst, S.seq, S.merged, S.suppressed, #Reg.live))
    end
end

-- ===================================================================== REMOTE MONITORU
local RStat, IStat, rlim = {}, {}, {}
local REL_KEYS = {"BuildingTool", "TrowelTool", "ScalingTool", "PropertiesTool", "DeleteTool", "BindTool", "PaintingTool",
    "OperationRF", "SetPropertieRF", "Harpoon", "Spear", "QueueBlocksRequest", "KickRE", "Zipkin", "RF", "Thrust",
    "Activate", "Control", "Drive", "Push", "Pull", "Pop", "Turret", "Jet", "Rotate", "Fire", "Kick", "Remote"}
local BUILD_TOOLS = {"BuildingTool", "TrowelTool", "ScalingTool", "PropertiesTool", "DeleteTool", "BindTool", "PaintingTool"}
local BUILD_NAMES = {"OperationRF", "SetPropertieRF", "QueueBlocksRequest"}
local function hasAny(s, list) for _, k in ipairs(list) do if string.find(s, k, 1, true) then return true end end return false end
local function isBuild(full, nm) return hasAny(full, BUILD_TOOLS) or hasAny(nm, BUILD_NAMES) or hasAny(full, BUILD_NAMES) end
local function isRelevant(full, nm) return hasAny(full, REL_KEYS) or hasAny(nm, REL_KEYS) end
local function remoteAllow(key)
    local sec = math.floor(os.clock())
    local r = rlim[key]
    if not r then r = {sec = sec, n = 0}; rlim[key] = r end
    if r.sec ~= sec then r.sec = sec; r.n = 0 end
    r.n += 1
    return r.n <= CFG.REMOTE_RATE
end
local function fullName(inst)
    local full = ""
    pcall(function() full = inst:GetFullName() end)
    if full == "" then full = inst.Name end
    return full
end

-- ===== YAPI ISTEKLERINI COZ (arguman -> insan okunur; blok ID ve eski/yeni degerlerle)
local function recOf(inst) return inst and (Reg.byModel[inst] or Reg.partMap[inst]) or nil end
local function worldCF(part, cf)
    if typeof(part) == "Instance" and part:IsA("BasePart") then return part.CFrame * cf end
    return cf
end
local function idList(t)
    local ids, n = {}, 0
    for _, m in ipairs(t) do
        local e = type(m) == "table" and m[1] or m
        if typeof(e) == "Instance" then
            n += 1
            if #ids < 10 then local r = recOf(e); ids[#ids + 1] = (r and r.id or "?") .. ":" .. e.Name end
        end
    end
    return n, table.concat(ids, ",") .. (n > #ids and ",..." or "")
end
local function decodeBuild(full, args)
    local a1, a2, a3, a4, a5 = args[1], args[2], args[3], args[4], args[5]
    local has = function(k) return string.find(full, k, 1, true) ~= nil end
    if has("BuildingTool.RF") and type(a1) == "string" and typeof(a4) == "CFrame" then
        local w = worldCF(a3, a4)
        return string.format("YERLESTIR %s | kod/sayi %s | zone %s | zone-yerel %s -> dunya %s | rot %s | bayrak %s", a1, tostring(a2),
            typeof(a3) == "Instance" and a3.Name or "?", v3(a4.Position), v3(w.Position), rotDeg(w), tostring(a5)), {kind = "place", name = a1, cf = w}
    elseif has("OperationRF") and type(a1) == "table" and typeof(a2) == "CFrame" then
        local n, ids = idList(a1)
        local cur = ""
        local r = typeof(a1[1]) == "Instance" and recOf(a1[1]) or nil
        if r and r.pp.Parent then cur = " | ilk blok simdi " .. v3(r.pp.Position) .. " -> fark " .. v3(a2.Position - r.pp.Position) end
        return string.format("ISLEM '%s' | %d blok [%s] | hedef CF %s rot %s | referans %s%s", tostring(a4), n, ids, v3(a2.Position), rotDeg(a2),
            typeof(a3) == "CFrame" and v3(a3.Position) or "?", cur)
    elseif has("ScalingTool.RF") and typeof(a1) == "Instance" and typeof(a2) == "Vector3" then
        local r = recOf(a1)
        local old = r and r.pp.Parent and r.pp.Size
        return string.format("BOYUTLANDIR %s %s | boyut %s -> %s%s | CF %s rot %s", r and r.id or "?", a1.Name, old and v3(old) or "?", v3(a2),
            old and string.format(" (G%+.2f Y%+.2f D%+.2f)", a2.X - old.X, a2.Y - old.Y, a2.Z - old.Z) or "",
            typeof(a3) == "CFrame" and v3(a3.Position) or "?", typeof(a3) == "CFrame" and rotDeg(a3) or "?")
    elseif has("DeleteTool.RF") and typeof(a1) == "Instance" then
        local r = recOf(a1)
        return string.format("SIL %s %s | son konum %s", r and r.id or "?", a1.Name, (r and r.pp.Parent) and v3(r.pp.Position) or "?")
    elseif has("PaintingTool.RF") and type(a1) == "table" then
        return "BOYA " .. safeSumm(a1, true)
    elseif has("SetPropertieRF") and type(a1) == "string" and type(a2) == "table" then
        local n, ids = idList(a2)
        local extra = {}
        for i = 3, math.min(args.n or 0, 8) do extra[#extra + 1] = "a" .. i .. "=" .. safeSumm(args[i], true) end
        return string.format("OZELLIK '%s' | %d blok [%s]%s (deger args'ta yoksa sunucu belirler; gercek sonuc BLOK satirlarinda)", a1, n, ids,
            #extra > 0 and (" | " .. table.concat(extra, " ")) or "")
    elseif has("QueueBlocksRequest") and type(a1) == "table" then
        local f = type(a1[1]) == "table" and a1[1] or nil
        return string.format("KUYRUK %d giris | ilk: %s", #a1, f and safeSumm(f, true) or "?")
    elseif has("BindTool") then
        return (has("Unbind") and "BAGLAMA KALDIR " or "BAGLA ") .. summArgs(args, true)
    end
    return nil
end

local Seq, seqCur, seqLastT = {}, {}, 0
local function flushSeq()
    if #seqCur > 0 then local k = table.concat(seqCur, " > "); Seq[k] = (Seq[k] or 0) + 1; seqCur = {} end
end
local lastReq = {remote = nil, method = "", t = 0, src = ""}
local function onRequest(method, remote, args, src, fromExec, cs)
    if not S.tracking then
        if HK.preReq then pcall(HK.preReq, method, remote, args, src, fromExec, cs) end
        return
    end
    if typeof(remote) ~= "Instance" then return end
    local now = os.clock()
    -- ayni cagri hem namecall hem fn kancasina dusebilir (cok kisa pencere, farkli kaynak)
    if lastReq.remote == remote and lastReq.method == method and now - lastReq.t < 0.004 and lastReq.src ~= src then return end
    lastReq.remote, lastReq.method, lastReq.t, lastReq.src = remote, method, now, src
    local full = fullName(remote)
    local build = isBuild(full, remote.Name)
    if not build then   -- v3.6: build disi remotelar da HAM kayda girer (hedef konum baska remote ile gidiyor olabilir); sik cagrilar kisilir
        local rk = rlim["raw:" .. full]
        if not rk or now - rk.t0 > 1 then rk = {t0 = now, n = 0}; rlim["raw:" .. full] = rk end
        rk.n += 1
        if rk.n <= 4 then
            local who0 = "yok(exec?)"
            if typeof(cs) == "Instance" then who0 = fullName(cs):match("([^.]+%.[^.]+)$") or cs.Name end
            pcall(HK.rawEmit, method, src, args, who0, full, "DIGER")
        end
    end
    if not OPT.scopeAll and not build then return end
    local st = RStat[full]
    if not st then st = {n = 0, first = now, last = now, minI = math.huge, sumI = 0, methods = {}, sig = typeSig(args), build = build, callers = {}, ex = {}, eq = {}}; RStat[full] = st end
    if st.n > 0 then
        local iv = now - st.last
        st.sumI += iv
        if iv < st.minI then st.minI = iv end
    end
    st.n += 1; st.last = now
    st.methods[method] = (st.methods[method] or 0) + 1
    local who = "yok(exec?)"
    if typeof(cs) == "Instance" then who = fullName(cs):match("([^.]+%.[^.]+)$") or cs.Name end
    st.callers[who] = (st.callers[who] or 0) + 1
    st.eq[activeTool] = (st.eq[activeTool] or 0) + 1
    if build and string.find(full, "BuildingTool", 1, true) and type(args[1]) == "string" then
        HK.lastBuild[args[1]] = {src = src, exec = fromExec, who = who, t = now}
    end
    S.req += 1
    if build then   -- cagri dizisi: hangi islemden sonra hangisi geliyor
        local tok = full:match("([^.]+%.[^.]+)$") or full
        if string.find(full, "SetPropertieRF", 1, true) and type(args[1]) == "string" then tok = tok .. "(" .. args[1] .. ")" end
        if string.find(tok, "ScalingTool", 1, true) then tok = "ScalingTool.RF" end
        if now - seqLastT > 1.5 then flushSeq() end
        if seqCur[#seqCur] ~= tok then seqCur[#seqCur + 1] = tok end
        seqLastT = now
    end
    local opId = ""
    if build then
        S.opSeq += 1
        curOp = {id = string.format("IS#%04d", S.opSeq), t = now, tool = activeTool, remote = full}
        opId = curOp.id .. " | "
    end
    if build or isRelevant(full, remote.Name) then pcall(HK.rawEmit, method, src, args, who, full, (build and curOp) and curOp.id or "-") end
    if build then pcall(HK.winOpen, full, args, now, who) end
    if not remoteAllow(full) then   -- hiz siniri: satir yazma, TOPLU ozet icin sakla
        S.reqSup += 1
        st.supN = (st.supN or 0) + 1; st.lastArgs = args; st.path = full
        return
    end
    local okD, dec, info = pcall(decodeBuild, full, args)
    if not okD then dec, info = nil, nil end
    if dec and #st.ex < 3 then st.ex[#st.ex + 1] = dec end
    if info and info.kind == "place" then
        placeQ[#placeQ + 1] = {name = info.name, cf = info.cf, t = now, id = curOp and curOp.id}
        if #placeQ > 60 then table.remove(placeQ, 1) end
    end
    local okS, argS = false, nil
    if not dec then okS, argS = pcall(summArgs, args, build) end
    L("ISTEK", string.format("%s(%s) | kaynak %s | %s[elde %s] | %s | %s%s", method, src, who, opId,
        activeTool, full, dec and ("COZUM: " .. dec) or ((okS and argS or "?") .. " | imza " .. st.sig),
        isRelevant(full, remote.Name) and "  *" or ""))
end
local function remoteFlushLoop(run)   -- hiz siniri nedeniyle yazilmayan cagrilari saniyede bir ozetle
    while S.tracking and S.runId == run do
        task.wait(1)
        for _, st in pairs(RStat) do
            if st.supN and st.supN > 0 then
                local okD, dec = pcall(decodeBuild, st.path, st.lastArgs)
                local txt = okD and dec or select(2, pcall(summArgs, st.lastArgs, st.build))
                LF("ISTEK", string.format("TOPLU | %s | +%d cagri (son 1sn) | SON: %s", st.path, st.supN, tostring(txt)))
                st.supN = 0
            end
        end
    end
end
local function onResult(remote, pack)
    if not S.tracking then return end
    local full = fullName(remote)
    if not OPT.scopeAll and not isBuild(full, remote.Name) then return end
    local parts = {}
    for i = 1, math.min(pack.n or 0, 6) do parts[#parts + 1] = "r" .. i .. "=" .. safeSumm(pack[i]) end
    L("SONUC", string.format("%s | %s | %s%s", remote.Name, full, #parts > 0 and table.concat(parts, " | ") or "(donus yok)", opTag(os.clock())))
end

local listened = setmetatable({}, {__mode = "k"})
listenRemote = function(d)
    if listened[d] or not S.tracking then return end
    if not (d:IsA("RemoteEvent") or d:IsA("UnreliableRemoteEvent")) then return end
    listened[d] = true
    S.nListen += 1
    bind("rem", d.OnClientEvent:Connect(function(...)
        if not S.tracking then return end
        local full = fullName(d)
        if not OPT.scopeAll and not (isBuild(full, d.Name) or hasAny(d.Name, {"Harpoon", "KickRE", "Fire", "Kick"})) then return end
        S.inc += 1
        local st = IStat[full]
        if not st then st = {n = 0, first = os.clock()}; IStat[full] = st end
        st.n += 1
        if not remoteAllow("in:" .. full) then return end
        L("GELEN", string.format("%s | %s | %s", d.Name, full, summArgs(table.pack(...))))
    end))
end
local function installIncoming()
    listened = setmetatable({}, {__mode = "k"})
    for _, r in ipairs({RepStorage, workspace, LP}) do
        task.spawn(function()
            local k = 0
            for _, d in ipairs(r:GetDescendants()) do
                listenRemote(d); k += 1
                if k % 500 == 0 then task.wait() end
            end
        end)
    end
    bind("rem", RepStorage.DescendantAdded:Connect(function(d) listenRemote(d) end))
    bind("rem", LP.DescendantAdded:Connect(function(d) listenRemote(d) end))
end

-- v3.7: yeni blok icin 12 sn boyunca 0.1 sn aralikla durum izleme (sadece degisince yazar): ag sahibi, fizik koku, hiz, anchored, collide, konum
HK.probe = function(rec)
    local run = S.runId
    task.spawn(function()
        local t0, last = os.clock(), ""
        while S.tracking and S.runId == run and rec.alive and os.clock() - t0 < 12 do
            local pp = rec.pp
            if pp and pp.Parent then
                local own = "?"
                pcall(function() if isnetworkowner then own = tostring(isnetworkowner(pp)) end end)
                local root = "?"
                pcall(function() local r = pp.AssemblyRootPart; root = r and ((r == pp) and "kendi" or r.Name) or "yok" end)
                local mass = -1
                pcall(function() mass = pp.AssemblyMass end)
                local p = pp.Position
                local spd = 0
                pcall(function() spd = pp.AssemblyLinearVelocity.Magnitude end)
                local st = string.format("anch=%s col=%s mless=%s ag=%s kok=%s kutle=%s hiz=%.1f konum=%.1f/%.1f/%.1f",
                    tostring(pp.Anchored), tostring(pp.CanCollide), tostring(pp.Massless), own, root, tostring(math.floor(mass * 100) / 100), spd, p.X, p.Y, p.Z)
                if st ~= last then
                    last = st
                    L("IZLEME", string.format("+%.2fs | %s %s [%s] | %s | elde %s", os.clock() - t0, rec.name, rec.id, tostring(rec.placedBy or "?"), st, activeTool))
                end
            end
            task.wait(0.1)
        end
    end)
end
local wlim = {}
local function onWrite(self, key, value, fromExec)
    if not S.tracking or typeof(self) ~= "Instance" then return end
    local ok, isPart = pcall(function() return self:IsA("BasePart") end)
    if not ok or not isPart then return end
    local rec = Reg.partMap[self]
    if not rec then return end
    local now = os.clock()
    local k = self
    local w = wlim[k]
    if not w then w = {}; wlim[k] = w end
    local lt = w[key]
    if lt and now - lt < 0.05 and key ~= "Anchored" and key ~= "Parent" then return end   -- kare basina tekrar yazimi kisitla
    w[key] = now
    local vs
    local t = typeof(value)
    if t == "CFrame" then vs = "CFrame@" .. v3(value.Position) elseif t == "Vector3" then vs = v3(value) else vs = tostring(value) end
    local prev = ""
    pcall(function()
        if key == "CFrame" then prev = " | onceki " .. v3(self.Position)
        elseif key == "Position" then prev = " | onceki " .. v3(self.Position) end
    end)
    local own = "?"
    pcall(function() if isnetworkowner then own = tostring(isnetworkowner(self)) end end)
    local cs = nil
    if getcallingscript then pcall(function() cs = getcallingscript() end) end
    local who = (typeof(cs) == "Instance") and (cs.Name) or (fromExec and "executor" or "oyun/diger")
    L("YAZIM", string.format("%s %s | %s.%s = %s%s | yazan %s%s | ag sahibi %s | elde %s | son istek %s", rec.name, rec.id, self.Name, key, vs, prev,
        who, fromExec and " (executor)" or "", own, activeTool, curOp and (curOp.id .. string.format(" (%.3fs once)", now - curOp.t)) or "-"))
end

HK.installWriteHook = function()
    GENV.MRLUK3_OnWrite = onWrite
    if GENV.MRLUK3_NewIdxHooked == nil then
        local ok3 = pcall(function()
            local mt = getrawmetatable(game)
            local oldNI = mt.__newindex
            if setreadonly then setreadonly(mt, false) elseif make_writeable then make_writeable(mt) end
            mt.__newindex = newcclosure(function(self, key, value)
                local cb = GENV.MRLUK3_OnWrite
                if cb and (key == "CFrame" or key == "Position" or key == "Anchored" or key == "CanCollide" or key == "Size"
                    or key == "AssemblyLinearVelocity" or key == "Velocity" or key == "Massless" or key == "Parent") then
                    pcall(cb, self, key, value, checkcaller and checkcaller() or false)
                end
                return oldNI(self, key, value)
            end)
            if setreadonly then setreadonly(mt, true) elseif make_readonly then make_readonly(mt) end
        end)
        GENV.MRLUK3_NewIdxHooked = ok3
        LF("SISTEM", ok3 and "yazim kancasi kuruldu (YAZIM satirlari: executor kodunun blok ozelligi yazimlari; degistirmez)" or "yazim kancasi KURULAMADI (YAZIM satiri gelmez)")
    end
end
-- kancalar: TEK SEFER global kurulur (yeniden calistirmada sadece geri-cagri guncellenir -> cakisma/donma yok)
local function installHooks()
    GENV.MRLUK3_OnReq = onRequest
    GENV.MRLUK3_OnResult = onResult
    GENV.MRLUK3_RFResult = OPT.rfResult
    if GENV.MRLUK3_Hooked ~= nil then
        LF("SISTEM", "namecall/fonksiyon kancalari zaten kurulu (tekrar kurulmadi)")
        if OPT.writeHook then HK.installWriteHook() end
        if GENV.MRLUK3_NewIdxHooked then LF("SISTEM", "YAZIM kancasi AKTIF (onceki oturumdan; geri-cagri guncellendi)") end
        return
    end
    local ok = pcall(function()
        KANCA().din.tam = {
            istek = function(m, self, a, via, exec, cs) local cb = GENV.MRLUK3_OnReq; if cb then cb(m, self, a, via, exec, cs) end end,
            cevap = function(self, p) local cb = GENV.MRLUK3_RFResult and GENV.MRLUK3_OnResult; if cb then cb(self, p) end end,
        }
    end)
    GENV.MRLUK3_Hooked = ok
    LF("SISTEM", ok and "namecall kancasi kuruldu (TEK SEFER, istekleri degistirmez)" or "namecall kancasi KURULAMADI (executor destegi yok); giden istekler gorunmeyebilir")
    local ok2 = ok and (KANCA().nf or 0) > 0
    GENV.MRLUK3_FnHooked = ok2
    -- v3.6: YEREL YAZIM izleme (sadece GOZLEM): executor kodunun blok parcalarina yaptigi CFrame/Position/Anchored/... yazimlari.
    -- Hedef konum remote ile gitmiyorsa, tasimanin istemcide yapilip yapilmadigini bu satirlar gosterir.
    if OPT.writeHook then HK.installWriteHook() else LF("SISTEM", "YAZIM kancasi KAPALI (varsayilan; oyun/el ile yerlestirme etkilenmesin). Acmak icin YAZIM dugmesi veya getgenv().MRLUK_TZ_YAZIM=true, sonra BASLA") end
    LF("SISTEM", ok2 and "fonksiyon kancasi kuruldu (cache'li cagrilar da yakalanir, (fn) etiketli)" or "fonksiyon kancasi kurulamadi (hookfunction yok); cache'li istekler gorunmeyebilir")
end

-- ===================================================================== BLOK KATALOGU (ReplicatedStorage.BuildingParts: efekt / servo / ayar sablonlari)
local function relPath(root, d)
    local f, rf = d:GetFullName(), root:GetFullName()
    if f:sub(1, #rf) == rf then return f:sub(#rf + 2) end
    return f
end
local function dumpCatalog()
    local root = RepStorage:FindFirstChild("BuildingParts")
    if not root then LF("HARITA", "KATALOG | ReplicatedStorage.BuildingParts bulunamadi"); return end
    local out = {"===== BLOK KATALOGU (ReplicatedStorage.BuildingParts) =====",
        "her blok sablonu: boyut, efektler (partikul/ses/isik/beam...), servo/piston ayarlari, MValues/ayar degerleri, attribute, remote, script adlari (kaynak OKUNMAZ)", ""}
    local kids = root:GetChildren()
    table.sort(kids, function(a, b) return a.Name < b.Name end)
    local k = 0
    for _, c in ipairs(kids) do
        local pp = (c:IsA("Model") or c:IsA("BasePart")) and getPP(c) or nil
        out[#out + 1] = string.format("=== %s (%s)%s", c.Name, c.ClassName, pp and (" | PPart boyut " .. v3(pp.Size) .. " | " .. pp.Material.Name .. " | RGB " .. rgb(pp.Color)) or "")
        local at = c:GetAttributes()
        for an, av in pairs(at) do out[#out + 1] = "  [ATTR] " .. an .. " = " .. safeSumm(av) end
        local nparts = 0
        for _, d in ipairs(c:GetDescendants()) do
            k += 1; if k % 300 == 0 then task.wait() end
            local rp = relPath(root, d)
            if d:IsA("BasePart") then nparts += 1
            elseif FXPROPS[d.ClassName] then out[#out + 1] = string.format("  [EFEKT] %s | %s | %s", rp, d.ClassName, fxDesc(d, true))
            elseif d:IsA("HingeConstraint") then
                local pr = readProps(d, HINGE_PROPS); local t = {}
                for _, p in ipairs(HINGE_PROPS) do if pr[p] ~= nil then t[#t + 1] = p .. "=" .. pv(pr[p]) end end
                out[#out + 1] = string.format("  [SERVO/MENTESE] %s | HingeConstraint | %s", rp, table.concat(t, " "))
            elseif d:IsA("PrismaticConstraint") then
                local pr = readProps(d, PRISM_PROPS); local t = {}
                for _, p in ipairs(PRISM_PROPS) do if pr[p] ~= nil then t[#t + 1] = p .. "=" .. pv(pr[p]) end end
                out[#out + 1] = string.format("  [PISTON] %s | PrismaticConstraint | %s", rp, table.concat(t, " "))
            elseif d:IsA("Constraint") then out[#out + 1] = string.format("  [KISIT] %s | %s", rp, d.ClassName)
            elseif d:IsA("ValueBase") then out[#out + 1] = string.format("  [AYAR] %s = %s (%s)", rp, safeSumm(d.Value), d.ClassName)
            elseif d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then out[#out + 1] = string.format("  [REMOTE] %s (%s)", rp, d.ClassName)
            elseif d:IsA("LuaSourceContainer") then out[#out + 1] = string.format("  [SCRIPT] %s (%s)", rp, d.ClassName)
            end
        end
        out[#out + 1] = string.format("  parca sayisi %d", nparts)
        out[#out + 1] = ""
    end
    writeOut(CFG.OUT_CAT, table.concat(out, "\n"))
    LF("HARITA", string.format("KATALOG BITTI | %d sablon | dosya %s", #kids, CFG.OUT_CAT))
end

-- ===================================================================== YAPI / OLCU / BAGLANTI ANALIZORLERI
local function aliveRecs()
    local t = {}
    for _, rec in ipairs(Reg.all) do if rec.alive and rec.pp and rec.pp.Parent then t[#t + 1] = rec end end
    return t
end
local function mechStateStr(rec)
    local parts = {}
    for ci, st in ipairs(rec.mstate or {}) do
        local keys = {}
        for k in pairs(st) do keys[#keys + 1] = k end
        table.sort(keys)
        local kv = {}
        for _, k in ipairs(keys) do local v = st[k]; kv[#kv + 1] = k .. "=" .. (type(v) == "number" and num(v) or tostring(v)) end
        parts[#parts + 1] = "[" .. ci .. "] " .. table.concat(kv, " ")
    end
    return table.concat(parts, " ")
end
local function structureReport()
    rescanLinks()
    local recs = aliveRecs()
    local out = {"===== YAPI RAPORU ====="}
    out[#out + 1] = string.format("toplam blok %d | mekanizma %d | baglanti %d | arsa %s | zone %s", #recs, #Reg.mechs, Reg.nEdges,
        S.plot and S.plot.Name or "?", zonePart and zonePart.Name or "?")
    if #recs == 0 then out[#out + 1] = "(izlenen blok yok)"; return out end
    local counts = {}
    local mn, mx, skipped = nil, nil, 0
    for _, rec in ipairs(recs) do
        counts[rec.name] = (counts[rec.name] or 0) + 1
        if finiteV(rec.pp.Position) and finiteV(rec.pp.Size) and not string.find(rec.name, "^_Seed") then
            local a, b = aabb(rec.pp)
            mn = mn and vmin(mn, a) or a; mx = mx and vmax(mx, b) or b
        else skipped += 1 end
    end
    if not mn then out[#out + 1] = "(olcu hesaplanacak gecerli blok yok)"; return out end
    if skipped > 0 then out[#out + 1] = skipped .. " blok (_Seed / gecersiz-devasa deger) olcuye dahil edilmedi" end
    local size = mx - mn
    out[#out + 1] = string.format("YAPI OLCUSU | genislik(X) %.2f | yukseklik(Y) %.2f | derinlik(Z) %.2f | sinir %s .. %s", size.X, size.Y, size.Z, v3(mn), v3(mx))
    local lmn = toLocal(mn); if lmn then out[#out + 1] = "arsa icinde yerel sinir (yaklasik) | " .. v3(toLocal(mn)) .. " .. " .. v3(toLocal(mx)) end
    local tc = {}
    for k, v in pairs(counts) do tc[#tc + 1] = {k, v} end
    table.sort(tc, function(a, b) return a[2] > b[2] end)
    out[#out + 1] = "--- tur dagilimi ---"
    for _, e in ipairs(tc) do out[#out + 1] = string.format("  %-22s %d", e[1], e[2]) end
    -- malzeme / olcu listesi (ad + boyut)
    local bom = {}
    for _, rec in ipairs(recs) do
        local k = string.format("%s  %.2f x %.2f x %.2f", rec.name, rec.pp.Size.X, rec.pp.Size.Y, rec.pp.Size.Z)
        bom[k] = (bom[k] or 0) + 1
    end
    local bl = {}
    for k, v in pairs(bom) do bl[#bl + 1] = {k, v} end
    table.sort(bl, function(a, b) return a[2] > b[2] end)
    out[#out + 1] = "--- malzeme/olcu listesi (ad  G x Y x D : adet; ilk 60) ---"
    for i = 1, math.min(#bl, 60) do out[#out + 1] = string.format("  %4d x  %s", bl[i][2], bl[i][1]) end
    -- gruplar (union-find yerine BFS)
    local seen, groupsL = {}, {}
    for _, rec in ipairs(recs) do
        if not seen[rec] then
            local q, qi, g = {rec}, 1, {}
            seen[rec] = true
            while q[qi] do
                local cur = q[qi]; qi += 1; g[#g + 1] = cur
                for _, o in pairs(cur.links) do if o.alive and not seen[o] then seen[o] = true; q[#q + 1] = o end end
            end
            groupsL[#groupsL + 1] = g
        end
    end
    table.sort(groupsL, function(a, b) return #a > #b end)
    out[#out + 1] = string.format("--- bagli yapi gruplari: %d grup (ilk 10) ---", #groupsL)
    for i = 1, math.min(#groupsL, 10) do
        local g, mc = groupsL[i], 0
        for _, r in ipairs(g) do if r.mech then mc += 1 end end
        out[#out + 1] = string.format("  grup %d | %d blok | %d mekanizma | ornek %s %s", i, #g, mc, g[1].name, g[1].id)
    end
    out[#out + 1] = "--- mekanizmalar ---"
    for _, rec in ipairs(Reg.mechs) do
        if rec.alive then
            local lc = 0; for _ in pairs(rec.links) do lc += 1 end
            local pos = rec.pp.Position
            out[#out + 1] = string.format("  %s %s | dunya %s | yerel %s | bagli %d | %s", rec.name, rec.id, v3(pos), locStr(pos), lc, mechStateStr(rec))
            for gi, g in ipairs(rec.geo) do if gi <= 12 then out[#out + 1] = "      " .. g end end
        end
    end
    return out
end

local Snaps = {}
local function takeSnap(name)
    local m, n = {}, 0
    for _, rec in ipairs(aliveRecs()) do
        local pp = rec.pp
        m[rec.id] = {name = rec.name, pos = pp.Position, size = pp.Size, look = pp.CFrame.LookVector, up = pp.CFrame.UpVector,
            anch = pp.Anchored, coll = pp.CanCollide, color = pp.Color, mat = pp.Material}
        n += 1
    end
    Snaps[name] = m
    return n
end
local function diffSnaps(a, b)
    local A, B = Snaps[a], Snaps[b]
    if not A or not B then return {"Once iki goruntu al (GORUNTU A ve GORUNTU B)."} end
    local ls, added, removed, changed = {}, 0, 0, 0
    for id, s in pairs(B) do
        local o = A[id]
        if not o then
            added += 1; ls[#ls + 1] = string.format("+ %s %s @%s boyut %s", id, s.name, v3(s.pos), v3(s.size))
        else
            local ch = {}
            if (s.pos - o.pos).Magnitude > 0.05 then ch[#ch + 1] = "konum " .. v3(o.pos) .. "->" .. v3(s.pos) end
            if (s.size - o.size).Magnitude > 0.001 then ch[#ch + 1] = "boyut " .. v3(o.size) .. "->" .. v3(s.size) end
            if o.look:Dot(s.look) < CFG.ROT_EPS or o.up:Dot(s.up) < CFG.ROT_EPS then ch[#ch + 1] = "rotasyon" end
            if o.anch ~= s.anch then ch[#ch + 1] = "anchor " .. tostring(o.anch) .. "->" .. tostring(s.anch) end
            if o.coll ~= s.coll then ch[#ch + 1] = "collision " .. tostring(o.coll) .. "->" .. tostring(s.coll) end
            if o.color ~= s.color then ch[#ch + 1] = "renk " .. rgb(o.color) .. "->" .. rgb(s.color) end
            if o.mat ~= s.mat then ch[#ch + 1] = "materyal " .. o.mat.Name .. "->" .. s.mat.Name end
            if #ch > 0 then changed += 1; ls[#ls + 1] = string.format("~ %s %s : %s", id, s.name, table.concat(ch, "; ")) end
        end
    end
    for id, o in pairs(A) do
        if not B[id] then removed += 1; ls[#ls + 1] = string.format("- %s %s @%s", id, o.name, v3(o.pos)) end
    end
    table.sort(ls)
    table.insert(ls, 1, string.format("FARK %s -> %s | eklenen %d | silinen %d | degisen %d", a, b, added, removed, changed))
    return ls
end

-- ===================================================================== EXPORT (FullLog / BlockHistory / Summary)
local function exportBlocks()
    local out = {"===== MRLUK BLOK GECMISI (v3) =====", string.format("blok %d | olusturma anindan itibaren tum degisiklikler", #Reg.all), ""}
    for _, rec in ipairs(Reg.all) do
        out[#out + 1] = string.format("=== %s %s | dogdu %.3fs | durum %s | degisiklik %d | baglanti %d%s", rec.id, rec.name, rec.born - S.t0,
            rec.alive and "AKTIF" or "SILINDI", rec.nchg, (function() local c = 0; for _ in pairs(rec.links) do c += 1 end; return c end)(),
            rec.mech and " | MEKANIZMA" or "")
        for _, h in ipairs(rec.hist) do out[#out + 1] = "  " .. h end
        out[#out + 1] = ""
    end
    writeOut(CFG.OUT_BLOCKS, table.concat(out, "\n"))
end
local function buildSummary()
    local dur = os.clock() - S.t0
    local out = {"========== OZET (MRLUK TamIzle v3) =========="}
    out[#out + 1] = string.format("sure %.1f sn | log satiri %d (birlestirilen %d, hiz siniri bastirilan %d) | dosya parcasi %d", dur, S.seq, S.merged, S.suppressed, partIdx)
    out[#out + 1] = string.format("istek %d (bastirilan %d) | gelen %d (%d remote dinleniyor) | yapi islemi %d | tik %d | tool kullanimi %d | isinlanma %d",
        S.req, S.reqSup, S.inc, S.nListen, S.opSeq, S.clicks, S.toolUse, S.tps)
    out[#out + 1] = string.format("blok: konan %d, silinen %d, tasinan %d, donen %d, boyut degisen %d, ozellik degisen %d, ARSA DISI %d | mekanizma olayi %d | efekt olayi %d | ayar olayi %d | kayitli blok %d",
        S.blkPlaced, S.blkRemoved, S.blkMoved, S.blkRot, S.blkSize, S.blkProp, S.blkOutside, S.mechEv, S.fxEv, S.ayarEv, #Reg.all)
    if Perf.n > 0 then
        out[#out + 1] = string.format("performans: fps ort %.0f (min %.0f, max %.0f) | ping ort %.0f ms (max %.0f) | bellek max %.0f MB",
            Perf.fpsSum / Perf.n, Perf.fpsMin, Perf.fpsMax, Perf.pingSum / Perf.n, Perf.pingMax, Perf.memMax)
    end
    local rl = {}
    for k, v in pairs(RStat) do rl[#rl + 1] = {k, v} end
    table.sort(rl, function(a, b) return a[2].n > b[2].n end)
    out[#out + 1] = "----- GIDEN remote istatistigi (ilk 30) -----"
    for i = 1, math.min(#rl, 30) do
        local k, st = rl[i][1], rl[i][2]
        local ms = {}
        for m, c in pairs(st.methods) do ms[#ms + 1] = m .. "=" .. c end
        local cl = {}
        for c, n in pairs(st.callers) do cl[#cl + 1] = c .. "=" .. n end
        table.sort(cl)
        out[#out + 1] = string.format("  %5d x %s%s | %s | ort aralik %.3fs min %.3fs | kaynak {%s} | imza %s", st.n, k, st.build and " [YAPI]" or "",
            table.concat(ms, ","), st.n > 1 and st.sumI / (st.n - 1) or 0, st.minI == math.huge and 0 or st.minI, table.concat(cl, ", "), st.sig)
        for _, e in ipairs(st.ex) do out[#out + 1] = "         ornek: " .. e end
    end
    flushSeq()
    local sl = {}
    for k2, v2 in pairs(Seq) do sl[#sl + 1] = {k2, v2} end
    table.sort(sl, function(a, b) return a[2] > b[2] end)
    out[#out + 1] = "----- YAPI CAGRI DIZILERI (1.5sn icindeki ardisik cagrilar; ilk 15) -----"
    for i = 1, math.min(#sl, 15) do out[#out + 1] = string.format("  %3d x %s", sl[i][2], sl[i][1]) end
    local il = {}
    for k, v in pairs(IStat) do il[#il + 1] = {k, v} end
    table.sort(il, function(a, b) return a[2].n > b[2].n end)
    out[#out + 1] = "----- GELEN remote istatistigi (ilk 15) -----"
    for i = 1, math.min(#il, 15) do out[#out + 1] = string.format("  %5d x %s", il[i][2].n, il[i][1]) end
    out[#out + 1] = "----- TOOL kullanimi -----"
    for nm, ts in pairs(ToolStat) do
        local freq = (ts.first and ts.last and ts.last > ts.first) and string.format("%.1f/dk", ts.use / ((ts.last - ts.first) / 60)) or "-"
        out[#out + 1] = string.format("  %-18s ele alma %d | kullanim %d | siklik %s", nm, ts.equip, ts.use, freq)
    end
    for _, l in ipairs(structureReport()) do out[#out + 1] = l end
    out[#out + 1] = "========== OZET SONU =========="
    return out
end
local function exportAll()
    pendingRepeat()
    for cat, r in pairs(rate) do
        if r.drop > 0 then emit("SISTEM", r.drop .. " satir hiz siniri nedeniyle bastirildi (" .. cat .. ")"); r.drop = 0 end
    end
    flushSeq()
    local sum = buildSummary()
    for _, l in ipairs(sum) do emit("OZET", l) end
    pendingRepeat()
    flushLog()
    writeOut(CFG.OUT_SUM, table.concat(sum, "\n"))
    exportBlocks()
end

local V32 = (function()   -- kendi fonksiyon kapsami (ust duzey yerel degisken limiti icin)
local function readProp(inst, p) local ok, v = pcall(function() return inst[p] end); if ok then return v end return nil end
-- ===================================================================== v3.2: ARAC SOZLUGU / ARAC GECISLERI / TEMAS / ICICE / KUVVET
-- (yapistirilan v4-v6 fikirlerinin duzeltilmis, birlestirilmis hali + yeni analizler)
CFG.OUT_TOOLS = "MRLUK_arac_katalogu_v3.txt"
CFG.OUT_DICT = "MRLUK_arac_sozlugu_v3.txt"

local TT, Dict, Win, lastKey32, Contact
local function reset32()
    TT = {trans = {}, after = {}, dur = {}, use = {}, cur = "yok", curT = os.clock(), lastUsed = nil, lastUsedT = -1e9, seq = {}}
    Dict, Win, lastKey32 = {}, nil, nil
    Contact = {pairs = {}, ground = 0, floating = 0, scanned = 0}
end
reset32()

-- ---------- ARAC GECISLERI: hangi tool kullanildiktan sonra hangisi ele aliniyor
HK.ttEquip = function(nm)
    local t = os.clock()
    local prev = TT.cur
    local k = prev .. " > " .. nm
    TT.trans[k] = (TT.trans[k] or 0) + 1
    local extra = ""
    if TT.lastUsed and t - TT.lastUsedT < 20 then
        local k2 = TT.lastUsed .. " (kullanildi) > " .. nm .. " (ele alindi)"
        TT.after[k2] = (TT.after[k2] or 0) + 1
        extra = string.format(" | son kullanilan %s (%.1fs once)", TT.lastUsed, t - TT.lastUsedT)
    end
    L("TOOL", string.format("GECIS | %s -> %s | onceki arac %.1fs elde kaldi%s", prev, nm, t - TT.curT, extra))
    TT.cur, TT.curT = nm, t
    if #TT.seq < 400 then TT.seq[#TT.seq + 1] = nm end
end
HK.ttUnequip = function(nm)
    if TT.cur == nm then
        TT.dur[nm] = (TT.dur[nm] or 0) + os.clock() - TT.curT
        TT.cur, TT.curT = "yok", os.clock()
    end
end
HK.ttUse = function(nm) TT.use[nm] = (TT.use[nm] or 0) + 1; TT.lastUsed = nm; TT.lastUsedT = os.clock() end

-- ---------- ARAC SOZLUGU: her arac/operasyon icin kimlik, arguman sekli, sonuc istatistigi
local function dictOf(key)
    local d = Dict[key]
    if not d then
        d = {n = 0, wins = 0, placed = 0, removed = 0, moved = 0, rotated = 0, resized = 0, mechRemoved = 0, edges = 0, props = {}, eq = {},
            callers = {}, prev = {}, nxt = {}, kinds = {}, rel = {}, ex = {}, sig = ""}
        Dict[key] = d
    end
    return d
end
local function keyOf(full, args)
    local has = function(k) return string.find(full, k, 1, true) ~= nil end
    if has("OperationRF") then return "TrowelTool.OperationRF:" .. tostring(args[4]) end
    if has("SetPropertieRF") then return "PropertiesTool.SetPropertieRF:" .. tostring(args[1]) end
    return full:match("([^.]+%.[^.]+)$") or full
end
local function relateText(w)
    local srcs, news = w.src, w.newRecs
    local out, cat = nil, nil
    if #srcs > 0 and #news > 0 then
        local n = math.min(#srcs, #news)
        local ds = {}
        for i = 1, n do ds[i] = news[i].pp.Position - srcs[i].pos end
        local same = true
        for i = 2, n do if (ds[i] - ds[1]).Magnitude > 0.1 then same = false; break end end
        local rot = srcs[1].cf:ToObjectSpace(news[1].pp.CFrame)
        if same then
            cat = "OTELEME(clone)"
            out = string.format("YENI bloklar kaynaga gore sabit oteleme %s | rot farki %s (n=%d, eslesme olusturma sirasina gore)", v3(ds[1]), rotDeg(rot), n)
        elseif ds[1].Magnitude > 0.01 then
            local n1, ok = ds[1].Unit, true
            local c0 = ((news[1].pp.Position + srcs[1].pos) / 2):Dot(n1)
            for i = 2, n do
                local m = (news[i].pp.Position + srcs[i].pos) / 2
                if ds[i]:Cross(n1).Magnitude > 0.05 + 0.02 * ds[i].Magnitude or math.abs(m:Dot(n1) - c0) > 0.15 then ok = false; break end
            end
            if ok then
                cat = "YANSIMA(mirror)"
                out = string.format("YENI bloklar kaynagin yansimasi gibi | duzlem normali %s | duzlem konumu %.2f | rot farki %s (n=%d)", v3(n1), c0, rotDeg(rot), n)
            end
        end
    end
    if not out and #srcs > 0 and w.moved > 0 and #news == 0 then
        local ds, n = {}, 0
        for _, s2 in ipairs(srcs) do
            if s2.rec.alive and s2.rec.pp.Parent then n += 1; ds[n] = s2.rec.pp.Position - s2.pos end
        end
        if n > 0 then
            local same = true
            for i = 2, n do if (ds[i] - ds[1]).Magnitude > 0.1 then same = false; break end end
            cat = same and "TASIMA(sabit oteleme)" or "TASIMA(degisken)"
            out = string.format("MEVCUT bloklar %s | ilk blok ofseti %s (n=%d)", same and "ayni ofsetle tasindi" or "farkli ofsetlerle tasindi", v3(ds[1]), n)
        end
    end
    return out, cat
end
local function winClose()
    local w = Win
    if not w then return end
    Win = nil
    local d = dictOf(w.key)
    d.wins += 1
    d.placed += w.placed; d.removed += w.removed; d.moved += w.moved; d.rotated += w.rotated; d.resized += w.resized; d.mechRemoved += w.mechRemoved
    for k, c in pairs(w.props) do d.props[k] = (d.props[k] or 0) + c end
    local edgeDelta = Reg.nEdges - w.edges0
    d.edges += edgeDelta
    local relTxt, relCat = relateText(w)
    if relCat then d.rel[relCat] = (d.rel[relCat] or 0) + 1 end
    local pr = {}
    for k, c in pairs(w.props) do pr[#pr + 1] = k .. "=" .. c end
    table.sort(pr)
    local line = string.format("ARAC SONUC | %s | %s | %d cagri | kaynak blok %d | yeni %d | silinen %d (mekanizma %d) | tasinan %d | donen %d | boyut %d | ozellik {%s} | baglanti %+d | %s%s",
        w.id, w.key, w.n, #w.src, w.placed, w.removed, w.mechRemoved, w.moved, w.rotated, w.resized, table.concat(pr, " "), edgeDelta,
        w.info ~= "" and ("istek: " .. w.info .. " | ") or "", relTxt and ("iliski: " .. relTxt) or "iliski: -")
    if w.det and #w.det > 0 then line = line .. " | DETAY: " .. table.concat(w.det, " ; ") end
    L("ISLEM", line)
    if #d.ex < 3 then d.ex[#d.ex + 1] = line end
end
HK.winOpen = function(full, args, now_, who)
    local key = keyOf(full, args)
    if Win and Win.key == key and string.find(key, "ScalingTool", 1, true) and now_ - Win.t0 < 1.0 then Win.n += 1; return end
    if Win then winClose() end
    local d = dictOf(key)
    d.n += 1
    if d.sig == "" then d.sig = typeSig(args) end
    d.eq[activeTool] = (d.eq[activeTool] or 0) + 1
    d.callers[who] = (d.callers[who] or 0) + 1
    if lastKey32 then
        local pd = dictOf(lastKey32)
        pd.nxt[key] = (pd.nxt[key] or 0) + 1
        d.prev[lastKey32] = (d.prev[lastKey32] or 0) + 1
    end
    lastKey32 = key
    local w = {key = key, t0 = now_, n = 1, id = curOp and curOp.id or "?", placed = 0, removed = 0, moved = 0, rotated = 0, resized = 0,
        mechRemoved = 0, props = {}, newRecs = {}, src = {}, info = "", edges0 = Reg.nEdges}
    local function addSrc(m)
        local e = type(m) == "table" and m[1] or m
        if typeof(e) == "Instance" then
            local r = recOf(e)
            d.kinds[e.Name] = (d.kinds[e.Name] or 0) + 1
            if r and r.pp.Parent then w.src[#w.src + 1] = {rec = r, pos = r.pp.Position, cf = r.pp.CFrame} end
        end
    end
    if type(args[1]) == "table" then for _, m in ipairs(args[1]) do addSrc(m) end
    elseif type(args[2]) == "table" then for _, m in ipairs(args[2]) do addSrc(m) end
    elseif typeof(args[1]) == "Instance" then addSrc(args[1]) end
    if string.find(full, "BuildingTool", 1, true) and type(args[1]) == "string" then d.kinds[args[1]] = (d.kinds[args[1]] or 0) + 1 end
    if string.find(full, "OperationRF", 1, true) and typeof(args[2]) == "CFrame" and typeof(args[3]) == "CFrame" then
        local rel = args[3]:ToObjectSpace(args[2])
        local rx, ry, rz = rel:ToOrientation()
        w.info = string.format("a2, a3'e gore ofset %s rot %.0f/%.0f/%.0f", v3(rel.Position), math.deg(rx), math.deg(ry), math.deg(rz))
    end
    Win = w
end
HK.winEvent = function(kind, rec, detail)
    local w = Win
    if not w then return end
    if os.clock() - w.t0 > 2.5 then winClose(); return end
    w.det = w.det or {}
    if #w.det < 14 then w.det[#w.det + 1] = kind .. " " .. rec.id .. " " .. rec.name .. (detail and (": " .. detail) or "") end
    if kind == "KONDU" then w.placed += 1; w.newRecs[#w.newRecs + 1] = rec
    elseif kind == "SILINDI" then w.removed += 1; if rec.mech then w.mechRemoved += 1 end
    elseif kind == "TASINDI" then w.moved += 1
    elseif kind == "DONDURULDU" then w.rotated += 1
    elseif kind == "BOYUT" then w.resized += 1
    else w.props[kind] = (w.props[kind] or 0) + 1 end
end
local function winLoop(run)
    while S.tracking and S.runId == run do
        task.wait(0.3)
        if Win and os.clock() - Win.t0 > 1.6 then winClose() end
    end
end

-- ---------- ARAC KATALOGU (tool nesnelerinin ici; script KAYNAGI okunmaz, sadece adlar)
local function dumpToolCatalog()
    local out = {"===== ARAC KATALOGU =====", "kaynak: Karakter, Backpack, StarterPack | script ICERIGI okunmaz, sadece adlari | 'oyun araci' ayrimi ad listesine gore tahmindir", ""}
    local seen = {}
    local function describe(tool, where)
        if seen[tool] then return end
        seen[tool] = true
        local kids, attrs = {}, {}
        for _, c in ipairs(tool:GetChildren()) do kids[#kids + 1] = c.ClassName .. ":" .. c.Name end
        for k, v in pairs(tool:GetAttributes()) do attrs[#attrs + 1] = k .. "=" .. safeSumm(v) end
        local function g(p) local ok, v = pcall(function() return tool[p] end); return ok and tostring(v) or "?" end
        local game_tool = hasAny(tool.Name, BUILD_TOOLS)
        out[#out + 1] = string.format("=== %s | konum %s | %s | RequiresHandle=%s CanBeDropped=%s Enabled=%s ToolTip=%q", tool.Name, where,
            game_tool and "oyun araci (ad listesine gore)" or "BASKA/OZEL arac (ad listede yok)", g("RequiresHandle"), g("CanBeDropped"), g("Enabled"), g("ToolTip"))
        out[#out + 1] = "  cocuklar: " .. table.concat(kids, ", ")
        if #attrs > 0 then out[#out + 1] = "  attribute: " .. table.concat(attrs, ", ") end
        local rootName = tool:GetFullName()
        for _, d in ipairs(tool:GetDescendants()) do
            local rp = d:GetFullName():sub(#rootName + 2)
            if d:IsA("RemoteFunction") or d:IsA("RemoteEvent") or d:IsA("UnreliableRemoteEvent") then out[#out + 1] = string.format("  [REMOTE] %s (%s)", rp, d.ClassName)
            elseif d:IsA("LuaSourceContainer") then
                local en, rc = "?", "?"
                pcall(function() en = tostring(d.Enabled) end); pcall(function() rc = tostring(d.RunContext) end)
                out[#out + 1] = string.format("  [SCRIPT] %s (%s) Enabled=%s RunContext=%s", rp, d.ClassName, en, rc)
            end
        end
        out[#out + 1] = ""
    end
    local function scan(container, where)
        if not container then return end
        for _, c in ipairs(container:GetChildren()) do if c:IsA("Tool") then describe(c, where) end end
    end
    scan(LP.Character, "Karakter"); scan(LP:FindFirstChildOfClass("Backpack"), "Backpack"); scan(game:GetService("StarterPack"), "StarterPack")
    writeOut(CFG.OUT_TOOLS, table.concat(out, "\n"))
    LF("ARAC", string.format("ARAC KATALOGU yazildi | %d arac | dosya %s", (function() local n = 0; for _ in pairs(seen) do n += 1 end; return n end)(), CFG.OUT_TOOLS))
end

-- ---------- TEMAS: yere / komsu bloklara temas + ICICE derinligi (SAT ile)
local function obbDepth(cfA, sA, cfB, sB)
    local axes = {cfA.RightVector, cfA.UpVector, cfA.LookVector, cfB.RightVector, cfB.UpVector, cfB.LookVector}
    for i = 1, 3 do
        for j = 4, 6 do
            local c = axes[i]:Cross(axes[j])
            if c.Magnitude > 1e-4 then axes[#axes + 1] = c.Unit end
        end
    end
    local d = cfB.Position - cfA.Position
    local function radius(cf, s, ax)
        return math.abs(ax:Dot(cf.RightVector)) * s.X / 2 + math.abs(ax:Dot(cf.UpVector)) * s.Y / 2 + math.abs(ax:Dot(cf.LookVector)) * s.Z / 2
    end
    local minOv = math.huge
    for _, ax in ipairs(axes) do
        local ov = radius(cfA, sA, ax) + radius(cfB, sB, ax) - math.abs(d:Dot(ax))
        if ov < minOv then minOv = ov end
    end
    return minOv   -- >0: ic ice (en kucuk ortusme), ~0: temas, <0: aralik (alt sinir)
end
local function lowestFace(cf)
    local c = {{"Right(+X)", cf.RightVector}, {"Left(-X)", -cf.RightVector}, {"Top(+Y)", cf.UpVector}, {"Bottom(-Y)", -cf.UpVector}, {"Back(+Z)", -cf.LookVector}, {"Front(-Z)", cf.LookVector}}
    local best, bd = "?", -2
    for _, e in ipairs(c) do
        local dd = -e[2].Y
        if dd > bd then best, bd = e[1], dd end
    end
    return best, bd
end
local function scanBlock(rec, announce)
    local pp = rec.pp
    if not S.plot or not pp or not pp.Parent then return end
    if not finiteV(pp.Position) or not finiteV(pp.Size) or string.find(rec.name, "^_Seed") then return end
    local lo, hi = aabb(pp)
    local halfY = (hi.Y - lo.Y) / 2
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    local ex = {S.plot}
    if LP.Character then ex[2] = LP.Character end
    rp.FilterDescendantsInstances = ex
    local res = workspace:Raycast(pp.Position, Vector3.new(0, -(halfY + 80), 0), rp)
    local gdist = res and (res.Distance - halfY) or math.huge
    local face, tilt = lowestFace(pp.CFrame)
    local gstate = (gdist <= 0.15) and "DEGIYOR" or (gdist == math.huge and "YOK(>80)" or "HAVADA")
    local op = OverlapParams.new()
    op.FilterType = Enum.RaycastFilterType.Include
    op.FilterDescendantsInstances = {S.plot}
    op.MaxParts = 80
    local found = workspace:GetPartBoundsInBox(pp.CFrame, pp.Size + Vector3.new(0.4, 0.4, 0.4), op)
    local best = {}
    for _, part in ipairs(found) do
        local o = Reg.partMap[part]
        if o and o ~= rec then
            local depth = obbDepth(pp.CFrame, pp.Size, part.CFrame, part.Size)
            if not best[o] or depth > best[o] then best[o] = depth end
        end
    end
    local nb, ov, keyp = {}, {}, {}
    for o, depth in pairs(best) do
        if depth > 0.05 then ov[#ov + 1] = {o = o, depth = depth}; keyp[#keyp + 1] = "I" .. o.id
        elseif depth >= -0.1 then nb[#nb + 1] = o; keyp[#keyp + 1] = "T" .. o.id end
    end
    table.sort(keyp)
    local key = gstate .. "|" .. face .. "|" .. table.concat(keyp, ",")
    -- icice cift kaydi
    local newSet = {}
    for _, e in ipairs(ov) do
        local k = rec.id < e.o.id and (rec.id .. "~" .. e.o.id) or (e.o.id .. "~" .. rec.id)
        newSet[k] = true
        local prevP = Contact.pairs[k]
        Contact.pairs[k] = {a = rec, b = e.o, depth = e.depth}
        if not prevP then
            S.contactEv += 1
            L("TEMAS", string.format("ICICE | %s %s <-> %s %s | derinlik %.2f", rec.name, rec.id, e.o.name, e.o.id, e.depth))
        end
    end
    if rec.ovSet then
        for k in pairs(rec.ovSet) do if not newSet[k] then Contact.pairs[k] = nil end end
    end
    rec.ovSet = newSet
    if gstate == "DEGIYOR" then rec.onGround = true else rec.onGround = false end
    rec.ct = {ground = gstate, gdist = gdist, mat = res and res.Material.Name or "-", face = face, tilt = tilt, nb = #nb, ov = #ov}
    if announce or key ~= rec.ctKey then
        rec.ctKey = key
        S.contactEv += 1
        local nl, ol = {}, {}
        for i, o in ipairs(nb) do if i <= 6 then nl[#nl + 1] = o.id end end
        for i, e in ipairs(ov) do if i <= 6 then ol[#ol + 1] = string.format("%s(%.2f)", e.o.id, e.depth) end end
        local txt = string.format("%s | %s %s | yer: %s (mesafe %s, zemin %s %s) | en alcak yuz %s egim %.2f | komsu(temas) %d [%s] | ICICE %d [%s]",
            announce and "KURULUM" or "DEGISTI", rec.name, rec.id, gstate, gdist == math.huge and "-" or string.format("%.2f", gdist),
            res and res.Instance.ClassName or "-", res and res.Material.Name or "-", face, tilt, #nb, table.concat(nl, ","), #ov, table.concat(ol, ","))
        histAdd(rec, "TEMAS " .. txt)
        L("TEMAS", txt)
    end
end
HK.contactNewFn = function(rec) task.delay(0.8, function() if rec.alive then pcall(scanBlock, rec, true) end end) end
local function contactLoop(run)
    local i = 1
    while S.tracking and S.runId == run do
        local live = Reg.live
        local n = 0
        while n < 20 and #live > 0 do
            local rec = live[i]
            if not rec then i = 1; break end
            if rec.alive and rec.pp.Parent then pcall(scanBlock, rec, false); Contact.scanned += 1 end
            i += 1; n += 1
        end
        task.wait(0.3)
    end
end

-- ---------- SERVO KOL SUPURME ALANI: kol donerken hangi bloklarin alanina giriyor
HK.servoSweepFn = function(rec, initial)
    if not rec.alive or not S.plot then return end
    local hinge
    for _, c in ipairs(rec.cons) do if c.Parent and c:IsA("HingeConstraint") then hinge = c; break end end
    if not hinge then return end
    local a0, a1 = hinge.Attachment0, hinge.Attachment1
    if not (a0 and a1 and a1.Parent and a1.Parent:IsA("BasePart")) then return end
    local arm = a1.Parent
    local pivot, axis = a0.WorldPosition, a0.WorldAxis
    local r, amin, amax = 0, math.huge, -math.huge
    for sx = -1, 1, 2 do for sy = -1, 1, 2 do for sz = -1, 1, 2 do
        local pt = (arm.CFrame * CFrame.new(sx * arm.Size.X / 2, sy * arm.Size.Y / 2, sz * arm.Size.Z / 2)).Position
        local rel = pt - pivot
        local along = rel:Dot(axis)
        r = math.max(r, (rel - axis * along).Magnitude); amin = math.min(amin, along); amax = math.max(amax, along)
    end end end
    local op = OverlapParams.new()
    op.FilterType = Enum.RaycastFilterType.Include
    op.FilterDescendantsInstances = {S.plot}
    local ids, seen = {}, {}
    for _, p in ipairs(workspace:GetPartBoundsInRadius(pivot, r + (amax - amin) + 4, op)) do
        local o = Reg.partMap[p]
        if o and o ~= rec and not seen[o] then
            local rel = p.Position - pivot
            local along = rel:Dot(axis)
            local radial = (rel - axis * along).Magnitude
            local half = p.Size.Magnitude / 2
            if radial <= r + half and along + half >= amin and along - half <= amax then
                seen[o] = true
                ids[#ids + 1] = o.id .. ":" .. o.name .. (rec.links[o.id] and "*" or "")
            end
        end
    end
    local lo, up = readProp(hinge, "LowerAngle"), readProp(hinge, "UpperAngle")
    local txt = string.format("SUPURME | %s %s | pivot %s | eksen %s | kol yaricap %.2f | eksen araligi %.2f..%.2f | limit %s..%s (aktif=%s) hedef %s | kol alaninda %d blok [%s] (*=bagli)",
        rec.name, rec.id, v3(pivot), v3(axis), r, amin, amax, tostring(lo), tostring(up), tostring(readProp(hinge, "LimitsEnabled")), tostring(readProp(hinge, "TargetAngle")), #ids, table.concat(ids, ","))
    histAdd(rec, "SERVO " .. txt)
    if not initial then LF("SERVO", txt) end
end

-- ---------- KUVVET / ITME / DUSME (tum bloklar)
HK.addForceFn = function(rec, d)
    if rec.fstate[d] ~= nil then return end
    rec.fstate[d] = false   -- ilk okumayi dongu yapar
    if #rec.forces == 0 then Reg.forceRecs[#Reg.forceRecs + 1] = rec end
    rec.forces[#rec.forces + 1] = d
end
local function forceLoop(run)
    local vi = 1
    while S.tracking and S.runId == run do
        for _, rec in ipairs(Reg.forceRecs) do
            if rec.alive then
                for _, d in ipairs(rec.forces) do
                    if d.Parent then
                        local info = forceInfo(d)
                        local st = rec.fstate[d]
                        local function line(tag)
                            return string.format("%s | %s %s | %s %s | buyukluk %s | yon %s | etkin %s%s | %s", tag, rec.name, rec.id, info.type, d.Name,
                                num(info.mag), v3(info.dir), tostring(info.enabled), info.extra ~= "" and (" | " .. info.extra) or "", opTag(os.clock()))
                        end
                        if not st then
                            rec.fstate[d] = info; S.forceEv += 1
                            histAdd(rec, "KUVVET " .. line("YENI")); L("KUVVET", line("YENI"))
                        elseif math.abs(info.mag - st.mag) > 0.01 or info.enabled ~= st.enabled or (info.dir - st.dir).Magnitude > 0.01 then
                            local old = string.format("eski buyukluk %s etkin %s", num(st.mag), tostring(st.enabled))
                            rec.fstate[d] = info; S.forceEv += 1
                            histAdd(rec, "KUVVET " .. line("DEGISTI") .. " | " .. old); L("KUVVET", line("DEGISTI") .. " | " .. old)
                        end
                    end
                end
            end
        end
        -- itme / dusme: sadece sabitlenmemis (unanchored) bloklar, halka tarama
        local live, n = Reg.live, 0
        while n < 60 and #live > 0 do
            local rec = live[vi]
            if not rec then vi = 1; break end
            local pp = rec.pp
            if rec.alive and pp.Parent and not pp.Anchored then
                local vel = pp.AssemblyLinearVelocity
                local last = rec.lastVel or Vector3.zero
                if (vel - last).Magnitude > 12 and last.Magnitude < 2 then
                    S.impulseEv += 1
                    L("KUVVET", string.format("ITME | %s %s | hiz degisimi %.1f | yon %s | yeni hiz %.1f stud/sn | (dis kuvvet, carpma veya fizik baslangici olabilir)", rec.name, rec.id, (vel - last).Magnitude, v3((vel - last).Unit), vel.Magnitude))
                end
                if vel.Y < -8 and not rec.falling then
                    rec.falling = true; S.impulseEv += 1
                    L("KUVVET", string.format("DUSME | %s %s | dikey hiz %.1f | konum %s", rec.name, rec.id, vel.Y, v3(pp.Position)))
                elseif vel.Y > -2 then rec.falling = false end
                rec.lastVel = vel
            end
            vi += 1; n += 1
        end
        task.wait(0.25)
    end
end
-- efekt GUC degerleri (hiz, oran, yaricap...): tostring karsilastirmasi ile
local fxPower = setmetatable({}, {__mode = "k"})
local function fxPowerLoop(run)
    while S.tracking and S.runId == run do
        for _, rec in ipairs(Reg.fxRecs) do
            if rec.alive then
                for _, d in ipairs(rec.fx) do
                    if d.Parent then
                        local list = FXEXTRA[d.ClassName]
                        if list then
                            local st = fxPower[d]
                            if not st then st = {}; fxPower[d] = st end
                            local chg = {}
                            for _, p in ipairs(list) do
                                local ok, v = pcall(function() return d[p] end)
                                if ok and v ~= nil then
                                    local sv = tostring(v)
                                    if st[p] ~= nil and st[p] ~= sv then chg[#chg + 1] = p .. " " .. st[p] .. " -> " .. sv end
                                    st[p] = sv
                                end
                            end
                            if #chg > 0 then
                                S.fxEv += 1
                                local txt = string.format("GUC | %s %s | %s %s | %s%s", rec.name, rec.id, d.ClassName, d.Name, table.concat(chg, "; "), opTag(os.clock()))
                                histAdd(rec, "EFEKT " .. txt); L("EFEKT", txt)
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.3)
    end
end

-- ---------- SERVO TAKILMA: hedefe ulasamiyor mu (engel / yetersiz tork gostergesi)
local function stuckLoop(run)
    while S.tracking and S.runId == run do
        local t = os.clock()
        for _, rec in ipairs(Reg.mechs) do
            if rec.alive then
                for _, c in ipairs(rec.cons) do
                    if c.Parent and c:IsA("HingeConstraint") and readProp(c, "ActuatorType") == Enum.ActuatorType.Servo then
                        local cur, tgt = readProp(c, "CurrentAngle"), readProp(c, "TargetAngle")
                        if type(cur) == "number" and type(tgt) == "number" then
                            local diff = math.abs(cur - tgt)
                            if tgt ~= rec.stuckTgt then rec.stuckTgt = tgt; rec.stuckT = nil; rec.stuckLogged = false end
                            if diff > 2 then
                                rec.stuckT = rec.stuckT or t
                                if t - rec.stuckT > 0.8 and not rec.stuckLogged then
                                    rec.stuckLogged = true
                                    local txt = string.format("TAKILMA | %s %s | hedef %.1f mevcut %.1f fark %.1f | %.1fs'dir hedefe ulasamiyor | tork %s hiz %s | olasi: engel veya yetersiz tork (SUPURME satirina bak)",
                                        rec.name, rec.id, tgt, cur, diff, t - rec.stuckT, tostring(readProp(c, "ServoMaxTorque")), tostring(readProp(c, "AngularSpeed")))
                                    histAdd(rec, "SERVO " .. txt); LF("SERVO", txt)
                                end
                            else
                                if rec.stuckLogged then LF("SERVO", string.format("ULASTI | %s %s | hedef %.1f mevcut %.1f", rec.name, rec.id, tgt, cur)) end
                                rec.stuckT = nil; rec.stuckLogged = false
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.2)
    end
end

-- ---------- RAPORLAR
local function sortedPairs(t, limit)
    local a = {}
    for k, v in pairs(t) do a[#a + 1] = {k, v} end
    table.sort(a, function(x, y) return x[2] > y[2] end)
    local out = {}
    for i = 1, math.min(#a, limit or #a) do out[#out + 1] = a[i][1] .. "=" .. a[i][2] end
    return table.concat(out, ", ")
end
local function ttLines()
    local out = {"--- ARAC GECIS MATRISI (hangi arac > hangisi ele alindi) ---"}
    local t = {}
    for k, v in pairs(TT.trans) do t[#t + 1] = {k, v} end
    table.sort(t, function(a, b) return a[2] > b[2] end)
    for i = 1, math.min(#t, 20) do out[#out + 1] = string.format("  %4d x %s", t[i][2], t[i][1]) end
    out[#out + 1] = "--- KULLANILDIKTAN SONRA ELE ALINAN (20 sn icinde) ---"
    local a = {}
    for k, v in pairs(TT.after) do a[#a + 1] = {k, v} end
    table.sort(a, function(x, y) return x[2] > y[2] end)
    for i = 1, math.min(#a, 20) do out[#out + 1] = string.format("  %4d x %s", a[i][2], a[i][1]) end
    out[#out + 1] = "--- ARAC SURELERI / KULLANIM ---"
    for nm, dsec in pairs(TT.dur) do out[#out + 1] = string.format("  %-18s toplam elde %.1fs | kullanim %d", nm, dsec, TT.use[nm] or 0) end
    local seqTxt = {}
    for i = math.max(1, #TT.seq - 24), #TT.seq do seqTxt[#seqTxt + 1] = TT.seq[i] end
    out[#out + 1] = "son 25 arac sirasi: " .. table.concat(seqTxt, " > ")
    return out
end
local function dictLines()
    local out = {"===== ARAC SOZLUGU (v3.2) =====",
        "her satir grubu bir arac/operasyon; sonuclar ZAMAN PENCERESINE gore (arac cagrisindan ~1.6sn) olusan blok olaylaridir; kesin neden-sonuc degil, guclu gosterge.", ""}
    local keys = {}
    for k, d in pairs(Dict) do keys[#keys + 1] = {k, d.n} end
    table.sort(keys, function(a, b) return a[2] > b[2] end)
    for _, e in ipairs(keys) do
        local k, d = e[1], Dict[e[1]]
        local w = math.max(1, d.wins)
        out[#out + 1] = string.format("=== %s | cagri %d | pencere %d | imza %s", k, d.n, d.wins, d.sig)
        out[#out + 1] = string.format("  ortalama sonuc / pencere: yeni %.2f | silinen %.2f (mekanizma %.2f) | tasinan %.2f | donen %.2f | boyut %.2f | baglanti %+.2f",
            d.placed / w, d.removed / w, d.mechRemoved / w, d.moved / w, d.rotated / w, d.resized / w, d.edges / w)
        if next(d.props) then out[#out + 1] = "  ozellik degisimleri (toplam): " .. sortedPairs(d.props) end
        if next(d.rel) then out[#out + 1] = "  yeni blok iliskisi: " .. sortedPairs(d.rel) end
        out[#out + 1] = "  blok/tur: " .. (next(d.kinds) and sortedPairs(d.kinds, 8) or "-")
        out[#out + 1] = "  cagri sirasinda ELDE: " .. sortedPairs(d.eq, 6) .. " | cagiran: " .. sortedPairs(d.callers, 4)
        out[#out + 1] = "  ONCESINDE: " .. (next(d.prev) and sortedPairs(d.prev, 5) or "-") .. " | SONRASINDA: " .. (next(d.nxt) and sortedPairs(d.nxt, 5) or "-")
        for _, ex in ipairs(d.ex) do out[#out + 1] = "  ornek: " .. ex end
        out[#out + 1] = ""
    end
    return out
end
local function contactReport()
    local out = {"===== TEMAS / ICICE RAPORU ====="}
    local ng, nf, nov, tot = 0, 0, 0, 0
    for _, rec in ipairs(Reg.all) do
        if rec.alive and rec.ct then
            tot += 1
            if rec.ct.ground == "DEGIYOR" then ng += 1 end
            if rec.ct.ground ~= "DEGIYOR" and rec.ct.nb == 0 and rec.ct.ov == 0 then nf += 1 end
            if rec.ct.ov > 0 then nov += 1 end
        end
    end
    out[#out + 1] = string.format("taranan canli blok %d | yere degen %d | tamamen bosta (yer ve komsu yok) %d | ic ice gecen blok %d", tot, ng, nf, nov)
    local pairsL = {}
    for k, v in pairs(Contact.pairs) do if v.a.alive and v.b.alive then pairsL[#pairsL + 1] = {k, v} end end
    table.sort(pairsL, function(a, b) return a[2].depth > b[2].depth end)
    out[#out + 1] = string.format("ic ice gecen blok cifti %d (en derin 25):", #pairsL)
    for i = 1, math.min(#pairsL, 25) do
        local v = pairsL[i][2]
        out[#out + 1] = string.format("  %s %s <-> %s %s | derinlik %.2f", v.a.name, v.a.id, v.b.name, v.b.id, v.depth)
    end
    return out
end
local function extra32Lines()
    local out = {"===== v3.2 EK ANALIZ ====="}
    for _, l in ipairs(ttLines()) do out[#out + 1] = l end
    out[#out + 1] = "--- UYUMSUZ CAGRI KONTROLU (cagrilan aracin remote'u / o sirada elde olan tool) ---"
    for k, st in pairs(RStat) do
        if st.build then
            local tool = k:match("(%a+Tool)")
            local match = tool and (st.eq[tool] or 0) or 0
            out[#out + 1] = string.format("  %-60s cagri %d | kendi araci elde iken %d | elde: %s", k, st.n, match, sortedPairs(st.eq, 4))
        end
    end
    for _, l in ipairs(dictLines()) do out[#out + 1] = l end
    for _, l in ipairs(contactReport()) do out[#out + 1] = l end
    -- kuvvet / omur istatistigi
    local nf, types = 0, {}
    for _, rec in ipairs(Reg.all) do
        for _, d in ipairs(rec.forces) do nf += 1; types[d.ClassName] = (types[d.ClassName] or 0) + 1 end
    end
    out[#out + 1] = string.format("--- KUVVET: %d kuvvet nesnesi {%s} | kuvvet olayi %d | itme/dusme olayi %d ---", nf, sortedPairs(types), S.forceEv, S.impulseEv)
    local lt = {}
    for _, rec in ipairs(Reg.all) do
        if rec.died then
            local life = rec.died - rec.born
            local b = life < 1 and "<1sn" or (life < 10 and "1-10sn" or ">10sn")
            lt[rec.name] = lt[rec.name] or {}
            lt[rec.name][b] = (lt[rec.name][b] or 0) + 1
        end
    end
    out[#out + 1] = "--- SILINEN BLOKLARIN OMUR DAGILIMI (tur: omur kumesi) ---"
    for nm, t in pairs(lt) do out[#out + 1] = "  " .. nm .. ": " .. sortedPairs(t) end
    return out
end
local _bs32 = buildSummary
buildSummary = function()
    local out = _bs32()
    for _, l in ipairs(extra32Lines()) do out[#out + 1] = l end
    return out
end
local _exportAll32 = exportAll
exportAll = function()
    winClose()
    _exportAll32()
    writeOut(CFG.OUT_DICT, table.concat(dictLines(), "\n"))
end

return {reset32 = reset32, dictLines = dictLines, ttLines = ttLines, contactReport = contactReport, dumpToolCatalog = dumpToolCatalog,
    winLoop = winLoop, contactLoop = contactLoop, forceLoop = forceLoop, fxPowerLoop = fxPowerLoop, stuckLoop = stuckLoop}
end)()

-- ===================================================================== v3.3: AGIRLIK / YOGUNLUK IZLEYICI
-- Her bloğun kütlesini, yoğunluğunu ve fiziksel özelliklerini İLK anda değil SÜREKLİ izler.
-- Roblox: PhysicalProperties.Density belgelenen aralığı 0.0001-100'dür; bunun dışı ŞÜPHELİ olarak işaretlenir,
-- otomatik düzeltilmez -- ham değer ve bu uyarı ayrı satırlarda tutulur (gerçek ölçüm vs. yorum ayrımı).
local V33 = (function()
CFG.OUT_WEIGHT = "MRLUK_agirlik_v3.txt"
local DENS_MIN, DENS_MAX = 0.0001, 100
local Recs = {}   -- tum izlenen kayitlarin listesi (rapor icin)

local function num6(x)
    if x ~= x then return "NaN" end
    if x == math.huge then return "+inf" end
    if x == -math.huge then return "-inf" end
    if math.abs(x) > 1e6 or (x ~= 0 and math.abs(x) < 1e-4) then return string.format("%.4e", x) end
    return string.format("%.4f", x)
end
local function partsOf(model)
    if model:IsA("BasePart") then return {model} end
    local t = {}
    for _, d in ipairs(model:GetDescendants()) do if d:IsA("BasePart") then t[#t + 1] = d end end
    return t
end
local function densityOf(pp)
    local cpp = pp.CustomPhysicalProperties
    if cpp then return cpp.Density, "ozel (CustomPhysicalProperties)" end
    return nil, "varsayilan (Material=" .. pp.Material.Name .. "; API'den dogrudan okunamaz)"
end
local function flags(mass, density, assemblyMass)
    local f = {}
    if mass ~= mass or mass == math.huge or mass == -math.huge then f[#f + 1] = "SUPHELI(Mass sonlu degil)"
    elseif mass < 0 then f[#f + 1] = "SUPHELI(Mass negatif)"
    elseif mass == 0 then f[#f + 1] = "DIKKAT(Mass 0)" end
    if density then
        if density < DENS_MIN or density > DENS_MAX then f[#f + 1] = string.format("SUPHELI(Density %.6f, belgelenen aralik %.4f-%.0f disinda)", density, DENS_MIN, DENS_MAX) end
    end
    if assemblyMass ~= assemblyMass or assemblyMass == math.huge then f[#f + 1] = "DIKKAT(AssemblyMass sonsuz/NaN -- anchored veya massless grup olabilir)" end
    return f
end
local function partSnap(pp)
    local density, densSrc = densityOf(pp)
    local vol = pp.Size.X * pp.Size.Y * pp.Size.Z
    local ok1, mass = pcall(function() return pp.Mass end)
    local ok2, amass = pcall(function() return pp.AssemblyMass end)
    local ok3, com = pcall(function() return pp.AssemblyCenterOfMass end)
    local ok4, avel = pcall(function() return pp.AssemblyLinearVelocity end)
    local ok5, aang = pcall(function() return pp.AssemblyAngularVelocity end)
    return {
        mass = ok1 and mass or nil, assemblyMass = ok2 and amass or nil, com = ok3 and com or nil,
        vel = ok4 and avel or nil, ang = ok5 and aang or nil, massless = pp.Massless, anchored = pp.Anchored,
        density = density, densSrc = densSrc, size = pp.Size, vol = vol,
    }
end
local function snapLine(s)
    local parts = {}
    parts[#parts + 1] = "Mass=" .. (s.mass and num6(s.mass) or "?")
    parts[#parts + 1] = "AssemblyMass=" .. (s.assemblyMass and num6(s.assemblyMass) or "?")
    parts[#parts + 1] = "Yogunluk=" .. (s.density and num6(s.density) or "?") .. " [" .. s.densSrc .. "]"
    parts[#parts + 1] = "Hacim=" .. num6(s.vol)
    parts[#parts + 1] = "Massless=" .. tostring(s.massless)
    parts[#parts + 1] = "Anchored=" .. tostring(s.anchored)
    if s.com then parts[#parts + 1] = "AgirlikMerkezi=" .. v3(s.com) end
    if s.vel then parts[#parts + 1] = "DogrusalHiz=" .. v3(s.vel) .. " (" .. num6(s.vel.Magnitude) .. ")" end
    if s.ang then parts[#parts + 1] = "AcisalHiz=" .. v3(s.ang) .. " (" .. num6(s.ang.Magnitude) .. ")" end
    local fl = flags(s.mass or 0, s.density, s.assemblyMass or 0)
    if #fl > 0 then parts[#parts + 1] = table.concat(fl, " ") end
    return table.concat(parts, " | ")
end
local function changed(a, b)
    if (a.mass or 0) ~= (b.mass or 0) and math.abs((a.mass or 0) - (b.mass or 0)) > 0.0005 then return true end
    if (a.assemblyMass or 0) ~= (b.assemblyMass or 0) and math.abs((a.assemblyMass or 0) - (b.assemblyMass or 0)) > 0.0005 then return true end
    if a.massless ~= b.massless or a.anchored ~= b.anchored then return true end
    if (a.density or -1) ~= (b.density or -1) then return true end
    if a.com and b.com and (a.com - b.com).Magnitude > 0.05 then return true end
    return false
end

local function weightNewFn(rec, initial)
    rec.wparts = rec.wparts or {}
    task.delay(0.5, function()
        if not rec.alive then return end
        local parts = partsOf(rec.model)
        local lines, massSum = {}, 0
        for _, p in ipairs(parts) do
            local s = partSnap(p)
            rec.wparts[p] = s
            lines[#lines + 1] = (p == rec.pp and "[PPart] " or ("[" .. p.Name .. "] ")) .. snapLine(s)
            if s.mass then massSum += s.mass end
        end
        -- parcalar arasi kutle farki (ornegin servo kolu hafif, tabani agir gibi)
        if #parts > 1 then
            local mn, mx, mnN, mxN = math.huge, -math.huge, "?", "?"
            for p, s in pairs(rec.wparts) do
                if s.mass then
                    if s.mass < mn then mn, mnN = s.mass, p.Name end
                    if s.mass > mx then mx, mxN = s.mass, p.Name end
                end
            end
            if mn < mx then
                lines[#lines + 1] = string.format("PARCA FARKI | en hafif %s (%s) <-> en agir %s (%s) | fark %s", mnN, num6(mn), mxN, num6(mx), num6(mx - mn))
            end
        end
        local txt = string.format("BASLANGIC | %s %s | toplam kutle(parca Mass toplami) ~%s | %d parca", rec.name, rec.id, num6(massSum), #parts)
            .. "\n  " .. table.concat(lines, "\n  ")
        histAdd(rec, "AGIRLIK " .. txt:gsub("\n", " / "))
        if initial then L("AGIRLIK", txt) else LF("AGIRLIK", txt) end
        Recs[#Recs + 1] = rec
    end)
end
local function weightLoop(run)
    local i = 1
    while S.tracking and S.runId == run do
        for _, rec in ipairs(Reg.live) do
            if rec.alive and rec.pp.Parent and rec.wparts and next(rec.wparts) then
                for p, old in pairs(rec.wparts) do
                    if p.Parent then
                        local ok, cur = pcall(partSnap, p)
                        if ok and changed(old, cur) then
                            rec.wparts[p] = cur
                            local tag = (p == rec.pp and "PPart" or p.Name)
                            local txt = string.format("DEGISTI | %s %s | %s | %s%s", rec.name, rec.id, tag, snapLine(cur), opTag(os.clock()))
                            histAdd(rec, "AGIRLIK " .. txt); L("AGIRLIK", txt)
                        end
                    end
                end
            end
        end
        task.wait(1.0)
    end
end

local function weightReport()
    local out = {"===== AGIRLIK / YOGUNLUK RAPORU (v3.3) =====",
        "Mass: parcanin kendi kutlesi. AssemblyMass: baglandigi fizik grubunun toplami (Anchored parca varsa bu grup icin anlam degisir).",
        "Yogunluk ozel ayarlanmamissa (CustomPhysicalProperties yok) dogrudan API'den okunamaz; sadece materyal adi yazilir.",
        "Roblox'un belgeledigi yogunluk araligi 0.0001-100'dur; disindaki bir deger SUPHELI olarak isaretlenir, otomatik duzeltilmez.", ""}
    local susp, neg, zero = 0, 0, 0
    for _, rec in ipairs(Recs) do
        if rec.wparts then
            local lines = {}
            for p, s in pairs(rec.wparts) do
                local fl = flags(s.mass or 0, s.density, s.assemblyMass or 0)
                if #fl > 0 then
                    susp += 1
                    for _, f in ipairs(fl) do
                        if f:find("negatif", 1, true) then neg += 1 end
                        if f:find("Mass 0", 1, true) then zero += 1 end
                    end
                end
                lines[#lines + 1] = string.format("  %s: %s", p == rec.pp and "PPart" or p.Name, snapLine(s))
            end
            out[#out + 1] = string.format("=== %s %s%s", rec.name, rec.id, rec.alive and "" or (" (SILINDI, omur " .. num6((rec.died or os.clock()) - rec.born) .. "s)"))
            for _, l in ipairs(lines) do out[#out + 1] = l end
            out[#out + 1] = ""
        end
    end
    table.insert(out, 5, string.format("izlenen %d blok | supheli deger iceren olcum %d | negatif kutle %d | sifir kutle %d", #Recs, susp, neg, zero))
    return out
end

local _bsW = buildSummary
buildSummary = function()
    local out = _bsW()
    for _, l in ipairs(weightReport()) do out[#out + 1] = l end
    return out
end
local _exW = exportAll
exportAll = function()
    _exW()
    writeOut(CFG.OUT_WEIGHT, table.concat(weightReport(), "\n"))
end
local function reset33() Recs = {} end

HK.weightNewFn = weightNewFn
return {weightNewFn = weightNewFn, weightLoop = weightLoop, weightReport = weightReport, reset33 = reset33}
end)()


-- ===================================================================== v3.5: SERVO PARCA/EFEKT BIRLESTIRME
-- Servo'lar 2 parcadan olusur: ALT (taban/sabit, HingeConstraint.Attachment0) ve UST (kol/hareketli, Attachment1).
-- Bu modul her parcadaki efektleri ayri ayri izler, hangi parcada oldugunu etiketler,
-- birlesim noktasina uzakligi hesaplar ve birlestirilmis rapor uretir.

local V35 = (function()
CFG.OUT_SERVO_FX = "MRLUK_servo_efekt_v3.txt"

local ServoRecs = {}
local FxEvents = {}

local function reset35()
    ServoRecs = {}
    FxEvents = {}
end

local FX_CLASSES = {
    ParticleEmitter = true, Sound = true, Beam = true, Trail = true,
    Fire = true, Smoke = true, Sparkles = true, Highlight = true,
    Explosion = true, PointLight = true, SpotLight = true, SurfaceLight = true
}

local function analyzeServoParts(rec)
    if ServoRecs[rec] then return ServoRecs[rec] end
    local info = {rec = rec, basePart = nil, armPart = nil, hinge = nil,
        allFx = {}, partCount = 0, baseName = "?", armName = "?",
        pivotPos = nil, partLabel = {}, analyzed = false}
    local parts = {}
    for _, d in ipairs(rec.model:GetDescendants()) do
        if d:IsA("BasePart") then parts[#parts + 1] = d end
    end
    if rec.model:IsA("BasePart") then parts[#parts + 1] = rec.model end
    info.partCount = #parts
    for _, d in ipairs(rec.model:GetDescendants()) do
        if d:IsA("HingeConstraint") then
            info.hinge = d
            local a0, a1 = d.Attachment0, d.Attachment1
            if a0 and a0.Parent and a0.Parent:IsA("BasePart") then info.basePart = a0.Parent end
            if a1 and a1.Parent and a1.Parent:IsA("BasePart") then info.armPart = a1.Parent end
            break
        end
    end
    if not info.basePart and #parts >= 2 then
        local heaviest, hMass = parts[1], -1
        for _, p in ipairs(parts) do
            local ok, m = pcall(function() return p.Mass end)
            if ok and m > hMass then heaviest, hMass = p, m end
        end
        info.basePart = heaviest
        for _, p in ipairs(parts) do
            if p ~= heaviest then info.armPart = p; break end
        end
    elseif not info.basePart and #parts == 1 then
        info.basePart = parts[1]; info.armPart = parts[1]
    end
    if info.basePart then info.baseName = info.basePart.Name end
    if info.armPart then info.armName = info.armPart.Name end
    if info.hinge and info.hinge.Attachment0 then
        info.pivotPos = info.hinge.Attachment0.WorldPosition
    elseif info.basePart and info.armPart then
        info.pivotPos = (info.basePart.Position + info.armPart.Position) / 2
    end
    if info.basePart then info.partLabel[info.basePart] = "ALT" end
    if info.armPart and info.armPart ~= info.basePart then info.partLabel[info.armPart] = "UST" end
    for _, p in ipairs(parts) do
        if not info.partLabel[p] then info.partLabel[p] = "EK" end
    end
    info.analyzed = true
    ServoRecs[rec] = info
    return info
end

local function classifyFx(info, fxInst)
    local hostPart = fxInst.Parent
    if not hostPart then return nil end
    local label = info.partLabel[hostPart]
    if not label then
        local p = hostPart
        while p and p ~= info.rec.model do
            if info.partLabel[p] then label = info.partLabel[p]; break end
            p = p.Parent
        end
    end
    if not label then label = "?" end
    local dist = nil
    if info.pivotPos then
        local ok, hp = pcall(function() return hostPart.Position end)
        if ok and hp then dist = (hp - info.pivotPos).Magnitude end
    end
    return {label = label, hostPart = hostPart, dist = dist}
end

local function fxSnapshot(fxInst)
    local snap = {}
    local cls = fxInst.ClassName
    for _, p in ipairs(FXPROPS[cls] or {}) do
        local ok, v = pcall(function() return fxInst[p] end)
        if ok and v ~= nil then snap[p] = tostring(v) end
    end
    for _, p in ipairs(FXEXTRA[cls] or {}) do
        local ok, v = pcall(function() return fxInst[p] end)
        if ok and v ~= nil then snap[p] = tostring(v) end
    end
    return snap
end

local function diffSnap(a, b)
    local chg = {}
    for k, v in pairs(b) do
        if a[k] ~= v then chg[#chg + 1] = k .. " " .. tostring(a[k]) .. " -> " .. tostring(v) end
    end
    return chg
end

local function servoFxLoop(run)
    task.wait(1)
    while S.tracking and S.runId == run do
        for _, rec in ipairs(Reg.mechs) do
            if rec.alive and rec.pp and rec.pp.Parent then
                local info = analyzeServoParts(rec)
                if info.analyzed then
                    for _, d in ipairs(rec.model:GetDescendants()) do
                        if FX_CLASSES[d.ClassName] and d.Parent then
                            if not info.allFx[d] then
                                info.allFx[d] = fxSnapshot(d)
                                local c = classifyFx(info, d)
                                if c then
                                    local distStr = c.dist and string.format("%.1f", c.dist) or "?"
                                    local line = string.format("YENI | %s %s | parca=%s(%s) | birlesime=%s | %s %s",
                                        rec.name, rec.id, c.label, c.hostPart.Name, distStr, d.ClassName, d.Name)
                                    S.fxEv += 1
                                    histAdd(rec, "SERVO-EFEKT " .. line)
                                    L("EFEKT", line)
                                    FxEvents[#FxEvents + 1] = {t = os.clock(), rec = rec, line = line}
                                end
                            else
                                local cur = fxSnapshot(d)
                                local chg = diffSnap(info.allFx[d], cur)
                                if #chg > 0 then
                                    info.allFx[d] = cur
                                    local c = classifyFx(info, d)
                                    if c then
                                        local distStr = c.dist and string.format("%.1f", c.dist) or "?"
                                        local line = string.format("DEGISTI | %s %s | parca=%s(%s) | birlesime=%s | %s %s | %s",
                                            rec.name, rec.id, c.label, c.hostPart.Name, distStr, d.ClassName, d.Name, table.concat(chg, "; "))
                                        S.fxEv += 1
                                        histAdd(rec, "SERVO-EFEKT " .. line)
                                        L("EFEKT", line)
                                        FxEvents[#FxEvents + 1] = {t = os.clock(), rec = rec, line = line}
                                    end
                                end
                            end
                        end
                    end
                    for d, _ in pairs(info.allFx) do
                        if not d.Parent then
                            info.allFx[d] = nil
                            local line = string.format("KALDIRILDI | %s %s | %s %s", rec.name, rec.id, d.ClassName, d.Name)
                            histAdd(rec, "SERVO-EFEKT " .. line)
                            L("EFEKT", line)
                        end
                    end
                end
            end
        end
        task.wait(0.3)
    end
end

local function servoFxReport()
    local out = {"===== SERVO PARCA / EFEKT RAPORU (v3.5) =====",
        "Her servo 2 parcadan olusur: ALT (taban, HingeConstraint.Attachment0) ve UST (kol, Attachment1).",
        "Efektler hangi parcada oldugu etiketlenir; birlesim noktasina uzaklik hesaplanir.", ""}
    local anyServo = false
    for rec, info in pairs(ServoRecs) do
        anyServo = true
        local status = rec.alive and "AKTIF" or "SILINDI"
        out[#out + 1] = string.format("=== %s %s | %s | parca sayisi %d", rec.name, rec.id, status, info.partCount)
        out[#out + 1] = string.format("  ALT (taban): %s | UST (kol): %s", info.baseName, info.armName)
        if info.hinge and info.hinge.Parent then
            local ok1, cur = pcall(function() return info.hinge.CurrentAngle end)
            local ok2, tgt = pcall(function() return info.hinge.TargetAngle end)
            if ok1 and ok2 then out[#out + 1] = string.format("  Menteşe: mevcut %.1f | hedef %.1f", cur or 0, tgt or 0) end
        end
        local baseFx, armFx, otherFx = {}, {}, {}
        for d, _ in pairs(info.allFx) do
            if d.Parent then
                local c = classifyFx(info, d)
                if c then
                    local entry = string.format("  [%s] %s %s | %s", c.label, d.ClassName, d.Name, c.hostPart.Name)
                    if c.dist then entry = entry .. string.format(" | birlesime %.1f", c.dist) end
                    if c.label == "ALT" then baseFx[#baseFx + 1] = entry
                    elseif c.label == "UST" then armFx[#armFx + 1] = entry
                    else otherFx[#otherFx + 1] = entry end
                end
            end
        end
        if #baseFx > 0 then out[#out + 1] = "  --- ALT PARCA (taban) efektleri ---"; for _, l in ipairs(baseFx) do out[#out + 1] = l end end
        if #armFx > 0 then out[#out + 1] = "  --- UST PARCA (kol) efektleri ---"; for _, l in ipairs(armFx) do out[#out + 1] = l end end
        if #otherFx > 0 then out[#out + 1] = "  --- DIGER ---"; for _, l in ipairs(otherFx) do out[#out + 1] = l end end
        if #baseFx + #armFx + #otherFx == 0 then out[#out + 1] = "  (efekt yok)" end
        out[#out + 1] = ""
    end
    if not anyServo then out[#out + 1] = "(izlenen servo/mekanizma yok)" end
    if #FxEvents > 0 then
        out[#out + 1] = "--- EFEKT OLAY KRONOLOJISI (son 50) ---"
        for i = math.max(1, #FxEvents - 49), #FxEvents do
            out[#out + 1] = string.format("  [%.1fs] %s", FxEvents[i].t - S.t0, FxEvents[i].line)
        end
    end
    return out
end

local _bs35 = buildSummary
buildSummary = function()
    local out = _bs35()
    for _, l in ipairs(servoFxReport()) do out[#out + 1] = l end
    return out
end
local _ex35 = exportAll
exportAll = function()
    _ex35()
    writeOut(CFG.OUT_SERVO_FX, table.concat(servoFxReport(), "\n"))
end

return {reset35 = reset35, servoFxLoop = servoFxLoop, servoFxReport = servoFxReport, analyzeServoParts = analyzeServoParts}
end)()

-- ===================================================================== v3.6: BLOK KARTI + MOVER IZLEME + HAM ISTEK DOSYASI
-- Sadece gozlem. Mover (BodyPosition vb.) OLUSTUGU an ve degerleri yazilir; kim olusturdugu ayrica
-- "OLUSTU ... son istekten X sn" ve "ag sahibi" bilgisiyle yorumlanir (istemci mi sunucu mu: ISTEK satirlariyla karsilastir).
local V36 = (function()
local cards = {}
local MOVER_PROPS = {
    BodyPosition = {"Position", "MaxForce", "P", "D"}, BodyGyro = {"CFrame", "MaxTorque", "P", "D"},
    BodyAngularVelocity = {"AngularVelocity", "MaxTorque", "P"}, BodyVelocity = {"Velocity", "MaxForce", "P"},
    BodyForce = {"Force"}, BodyThrust = {"Force", "Location"}, VectorForce = {"Force", "RelativeTo", "ApplyAtCenterOfMass"},
    LinearVelocity = {"VectorVelocity", "MaxForce"}, AngularVelocity = {"AngularVelocity", "MaxTorque"},
    AlignPosition = {"Position", "MaxForce", "Responsiveness"}, AlignOrientation = {"CFrame", "MaxTorque", "Responsiveness"},
}
local function rd(inst, p) local ok, v = pcall(function() return inst[p] end); if ok then return v end return nil end
local function pstr(v)
    local t = typeof(v)
    if t == "Vector3" then return v3(v) elseif t == "CFrame" then return "CFrame@" .. v3(v.Position) .. "[rot " .. rotDeg(v) .. "]"
    elseif t == "number" then return num(v) elseif t == "Color3" then return "RGB(" .. rgb(v) .. ")" end
    return tostring(v)
end
local function moverProps(d)
    local parts = {}
    for _, p in ipairs(MOVER_PROPS[d.ClassName] or {}) do
        local v = rd(d, p)
        if v ~= nil then parts[#parts + 1] = p .. "=" .. pstr(v) end
    end
    return table.concat(parts, " ")
end

HK.moverNew = function(rec, d)
    if not S.tracking then return end
    rec.moverSeen = rec.moverSeen or {}
    if rec.moverSeen[d] then return end
    local born = os.clock()
    rec.moverSeen[d] = born
    local own = "?"
    pcall(function() if isnetworkowner and rec.pp then own = tostring(isnetworkowner(rec.pp)) end end)
    local since = curOp and string.format("%.3f", born - curOp.t) or "?"
    local txt = string.format("OLUSTU | %s %s | %s %s (ebeveyn %s) | %s | son istekten %ss (%s) | ag sahibi(bu istemci) %s | blok anchor %s konum %s",
        rec.name, rec.id, d.ClassName, d.Name, d.Parent and d.Parent.Name or "?", moverProps(d), since, curOp and curOp.id or "-", own,
        tostring(rec.pp and rec.pp.Anchored), rec.pp and v3(rec.pp.Position) or "?")
    histAdd(rec, "MOVER " .. txt); LF("MOVER", txt)
    bind("plot", d.AncestryChanged:Connect(function(_, par)
        if par == nil and S.tracking then
            local t2 = string.format("KALDIRILDI | %s %s | %s %s | omur %.3fs | blok anchor %s konum %s", rec.name, rec.id, d.ClassName, d.Name,
                os.clock() - born, tostring(rec.pp and rec.pp.Anchored), rec.pp and v3(rec.pp.Position) or "?")
            histAdd(rec, "MOVER " .. t2); LF("MOVER", t2)
        end
    end))
end

local function partFizik(p)
    local cpp = rd(p, "CustomPhysicalProperties")
    local mat = rd(p, "Material")
    local col = rd(p, "Color")
    local sz = rd(p, "Size")
    local mass, am = rd(p, "Mass"), rd(p, "AssemblyMass")
    return string.format("%s: Anchored=%s CanCollide=%s CanTouch=%s CanQuery=%s Massless=%s Mass=%s AssemblyMass=%s Yogunluk=%s Surtunme=%s Esneklik=%s Saydamlik=%s Materyal=%s Renk=%s Boyut=%s Golge=%s",
        p.Name, tostring(rd(p, "Anchored")), tostring(rd(p, "CanCollide")), tostring(rd(p, "CanTouch")), tostring(rd(p, "CanQuery")), tostring(rd(p, "Massless")),
        mass and num(mass) or "?", am and num(am) or "?", cpp and num(cpp.Density) or "varsayilan", cpp and num(cpp.Friction) or "-", cpp and num(cpp.Elasticity) or "-",
        tostring(rd(p, "Transparency")), mat and mat.Name or "?", col and rgb(col) or "?", sz and v3(sz) or "?", tostring(rd(p, "CastShadow")))
end
local function buildCard(rec, tag)
    local out = {}
    local life = ((rec.alive and os.clock()) or rec.died or os.clock()) - rec.born
    local nl = 0
    for _ in pairs(rec.links) do nl += 1 end
    out[#out + 1] = string.format("KART %s | %s %s | omur %.1fs | %s | arsa %s | bagli %d%s", tag, rec.name, rec.id, life, rec.alive and "AKTIF" or "SILINDI",
        rec.outside and "DISI" or "ICI", nl, rec.mech and " | MEKANIZMA" or "")
    pcall(function()
        local m = rec.model
        local parts = {}
        if m:IsA("BasePart") then parts[1] = m end
        for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then parts[#parts + 1] = d end end
        for _, p in ipairs(parts) do out[#out + 1] = "  FIZIK " .. partFizik(p) end
        for _, d in ipairs(m:GetDescendants()) do
            local cn = d.ClassName
            if FXPROPS[cn] then out[#out + 1] = string.format("  EFEKT %s %s (%s): %s", cn, d.Name, d.Parent and d.Parent.Name or "?", fxDesc(d, true))
            elseif d:IsA("HingeConstraint") then
                local pr, t = readProps(d, HINGE_PROPS), {}
                for _, k in ipairs(HINGE_PROPS) do if pr[k] ~= nil then t[#t + 1] = k .. "=" .. pv(pr[k]) end end
                out[#out + 1] = "  SERVO/MENTESE " .. d.Name .. ": " .. table.concat(t, " ")
            elseif d:IsA("PrismaticConstraint") then
                local pr, t = readProps(d, PRISM_PROPS), {}
                for _, k in ipairs(PRISM_PROPS) do if pr[k] ~= nil then t[#t + 1] = k .. "=" .. pv(pr[k]) end end
                out[#out + 1] = "  PISTON " .. d.Name .. ": " .. table.concat(t, " ")
            elseif MOVER_PROPS[cn] then out[#out + 1] = string.format("  KUVVET %s %s: %s", cn, d.Name, moverProps(d))
            elseif d:IsA("ValueBase") then out[#out + 1] = string.format("  AYAR %s.%s = %s", d.Parent and d.Parent.Name or "?", d.Name, safeSumm(d.Value))
            end
            for ak, av in pairs(d:GetAttributes()) do out[#out + 1] = string.format("  ATTR %s.%s = %s", d.Name, ak, safeSumm(av)) end
        end
        for ak, av in pairs(m:GetAttributes()) do out[#out + 1] = string.format("  ATTR model.%s = %s", ak, safeSumm(av)) end
    end)
    for oid, o in pairs(rec.links) do out[#out + 1] = "  BAGLI " .. oid .. " " .. o.name .. (o.alive and "" or " (silindi)") end
    if rec.geo then for gi, g in ipairs(rec.geo) do if gi <= 8 then out[#out + 1] = "  GEOMETRI " .. g end end end
    return out
end
local nLogged = 0
local function logCard(lines, rec)
    if nLogged < 60 or rec.mech then
        nLogged += 1
        for _, l in ipairs(lines) do L("KART", l) end
    end
end
HK.cardNew = function(rec)
    task.delay(1.2, function()
        if not rec.alive then return end
        local c = cards[rec] or {}
        cards[rec] = c
        c.first = buildCard(rec, "ILK")
        logCard(c.first, rec)
    end)
end
HK.cardDie = function(rec)
    local c = cards[rec] or {}
    cards[rec] = c
    c.last = buildCard(rec, "SON")
end
local function cardLines()
    local out = {"===== MRLUK BLOK KARTLARI (v3.8) =====",
        "her blok: ILK (dogduktan ~1.2sn sonra) ve SON (silinirken / kayit aninda) ozellik karti: fizik, efekt, servo/piston guc, ayar, kuvvet, baglanti", ""}
    for _, rec in ipairs(Reg.all) do
        local c = cards[rec]
        if c then
            if rec.alive and not c.last then c.last = buildCard(rec, "SON") end
            if rec.alive then c.last = buildCard(rec, "SON") end
            for _, l in ipairs(c.first or {}) do out[#out + 1] = l end
            if c.last then for _, l in ipairs(c.last) do out[#out + 1] = l end end
            out[#out + 1] = ""
        end
    end
    return out
end
local function reset36() cards = {}; nLogged = 0 end
local _ex36 = exportAll
exportAll = function()
    _ex36()
    local rw = S.raw
    if rw then writeOut(CFG.OUT_RAW, CFG.RAW_HEADER .. table.concat(rw.lines, "\n")) end
    writeOut(CFG.OUT_CARDS, table.concat(cardLines(), "\n"))
end
return {reset36 = reset36, cardLines = cardLines}
end)()

-- ===================================================================== v3.9 MODULU (adim [5a])
HK.V39 = setmetatable({}, {__index = function() return function() return {} end end})
do local okM, errM = pcall(function()
HK.V39 = (function()
local HttpService = game:GetService("HttpService")
CFG.OUT_JSONL = "MRLUK_tamizle_v3.jsonl"
CFG.OUT_REQDICT = "MRLUK_istek_sozlugu_v3.txt"
CFG.OUT_SESSION = "MRLUK_oturum_raporu_v3.txt"
CFG.OUT_MOVE = "MRLUK_etki_analizi_v3.txt"
CFG.ANOM_FMT = "MRLUK_anomali_%02d_v3.txt"
CFG.JL_MAX = 60000

local M = {}
local env, jl, jlN, jlDirty, ring, rh, reqs, rstat, rdict, marks, ops, moveOut, nAnom, recentReq, rmBurst
local function fresh()
    env = {ping = 0, jit = 0, dt = 0, dtMax = 0, pingN = 0, pingSum = 0, hist = {}, spikes = 0, freezes = 0}
    jl, jlN, jlDirty = {}, 0, false
    ring, rh = {}, 1
    reqs, rstat, rdict = {}, {}, {}
    marks = {cur = nil, list = {}}
    ops = {lastT = -1e9, n = 0, skipped = 0}
    moveOut = {}
    nAnom, recentReq, rmBurst = 0, {}, {}
end
fresh()

-- ---------------------------------------------------------------- saat / json
local function wallMs()
    local ok, ms = pcall(function() return DateTime.now().UnixTimestampMillis end)
    if ok and ms then return ms end
    return os.time() * 1000
end
local function wallStr()
    local ms = wallMs()
    return os.date("!%H:%M:%S", math.floor(ms / 1000)) .. string.format(".%03d", ms % 1000)
end
local function jev(kind, t)   -- yapisal kayit (analiz scripti icin)
    if jlN >= CFG.JL_MAX then return end
    t.ev = kind; t.t = wallMs(); t.rel = math.floor((os.clock() - S.t0) * 1000) / 1000; t.ping = math.floor(env.ping)
    local ok, s = pcall(HttpService.JSONEncode, HttpService, t)
    if ok then jl[#jl + 1] = s; jlN += 1; jlDirty = true end
end
local function tbl2s(t, limit)
    local a = {}
    for k, v in pairs(t) do a[#a + 1] = {tostring(k), v} end
    table.sort(a, function(x, y) return x[2] > y[2] end)
    local out = {}
    for i = 1, math.min(#a, limit or #a) do out[#out + 1] = a[i][1] .. "=" .. tostring(a[i][2]) end
    return table.concat(out, ", ")
end
local function pctl(t, p)
    if #t == 0 then return 0 end
    local c = {}
    for i, v in ipairs(t) do c[i] = v end
    table.sort(c)
    return c[math.max(1, math.min(#c, math.ceil(#c * p)))]
end
local function avg(t)
    if #t == 0 then return 0 end
    local s = 0
    for _, v in ipairs(t) do s += v end
    return s / #t
end

-- ---------------------------------------------------------------- her log satiri: 20sn halka tampon + JSONL
function M.onLine(cat, line)
    if not S.tracking then return end
    local now = os.clock()
    ring[#ring + 1] = {now, line}
    while ring[rh] and now - ring[rh][1] > 20 do ring[rh] = false; rh += 1 end
    if rh > 3000 then
        local n = {}
        for i = rh, #ring do if ring[i] then n[#n + 1] = ring[i] end end
        ring, rh = n, 1
    end
    if jlN < CFG.JL_MAX then
        local msg = line:match("| (.*)$") or line
        local r = {t = wallMs(), rel = math.floor((now - S.t0) * 1000) / 1000, seq = S.seq, cat = cat, ping = math.floor(env.ping), dt = math.floor(env.dt * 1000), msg = msg}
        local b = msg:match("B%d%d%d%d"); if b then r.blk = b end
        local o = msg:match("IS#%d+"); if o then r.op = o end
        local ok, s = pcall(HttpService.JSONEncode, HttpService, r)
        if ok then jl[#jl + 1] = s; jlN += 1; jlDirty = true end
    end
end

-- ---------------------------------------------------------------- anomali dokumu (olaydan ~17sn once + 3sn sonra)
local function dumpAnomaly(reason, rec)
    if nAnom >= 25 or not S.tracking then return end
    nAnom += 1
    local no, t0 = nAnom, os.clock()
    LF("ANOMALI", string.format("#%d | %s | blok %s | dosya %s", no, reason, rec and rec.id or "-", string.format(CFG.ANOM_FMT, no)))
    jev("anomali", {no = no, reason = reason, id = rec and rec.id or "-"})
    task.delay(3, function()
        local out = {string.format("===== ANOMALI #%d | %s | blok %s | olay ani %s | pencere: olaydan ~17sn once .. 3sn sonra =====", no, reason,
            rec and (rec.name .. " " .. rec.id) or "-", wallStr())}
        if rec then
            out[#out + 1] = "--- blok gecmisi (son 40) ---"
            local h = rec.hist
            for i = math.max(1, #h - 40), #h do out[#out + 1] = "  " .. h[i] end
            if rec.tl then out[#out + 1] = "--- zaman cizelgesi ---"; for _, l in ipairs(rec.tl) do out[#out + 1] = "  " .. l end end
        end
        out[#out + 1] = "--- log penceresi ---"
        for i = rh, #ring do local e = ring[i]; if e and e[1] >= t0 - 17 then out[#out + 1] = e[2] end end
        writeOut(string.format(CFG.ANOM_FMT, no), table.concat(out, "\n"))
    end)
end

-- ---------------------------------------------------------------- ISTEK SOZLUGU (arguman sekilleri)
local function reqKey(full, args)
    if string.find(full, "OperationRF", 1, true) then return "TrowelTool.OperationRF:" .. tostring(args[4]) end
    if string.find(full, "SetPropertieRF", 1, true) then return "PropertiesTool.SetPropertieRF:" .. tostring(args[1]) end
    return full:match("([^.]+%.[^.]+)$") or full
end
local function dictAdd(key, args, who)
    local d = rdict[key]
    if not d then d = {n = 0, args = {}, samples = {}, who = {}}; rdict[key] = d end
    d.n += 1
    d.who[who] = (d.who[who] or 0) + 1
    local n = args.n or #args
    if #d.samples < 3 then
        local parts = {}
        for i = 1, math.min(n, 12) do parts[#parts + 1] = "[" .. i .. "]=" .. HK.rawSer(args[i], 0) end
        d.samples[#d.samples + 1] = "{n=" .. n .. "," .. table.concat(parts, ",") .. "}"
    end
    for i = 1, math.min(n, 12) do
        local a = d.args[i]
        if not a then a = {types = {}, strs = {}, nstr = 0, cls = {}, rot = {}, nrot = 0, et = {}}; d.args[i] = a end
        local v = args[i]
        local t = typeof(v)
        a.types[t] = (a.types[t] or 0) + 1
        if t == "number" then
            a.nmin = math.min(a.nmin or v, v); a.nmax = math.max(a.nmax or v, v)
        elseif t == "string" then
            if a.strs[v] or a.nstr < 14 then
                if not a.strs[v] then a.nstr += 1 end
                a.strs[v] = (a.strs[v] or 0) + 1
            end
        elseif t == "Vector3" then
            a.vmin = a.vmin and vmin(a.vmin, v) or v; a.vmax = a.vmax and vmax(a.vmax, v) or v
        elseif t == "CFrame" then
            local p = v.Position
            a.vmin = a.vmin and vmin(a.vmin, p) or p; a.vmax = a.vmax and vmax(a.vmax, p) or p
            local rd = rotDeg(v)
            if a.rot[rd] or a.nrot < 8 then if not a.rot[rd] then a.nrot += 1 end; a.rot[rd] = (a.rot[rd] or 0) + 1 end
        elseif t == "table" then
            local ln = #v
            a.tmin = math.min(a.tmin or ln, ln); a.tmax = math.max(a.tmax or ln, ln)
            local f = v[1]
            local ft = typeof(f)
            if ft == "table" then ft = "table[" .. #f .. "]:" .. typeof(f[1]) end
            a.et[ft] = (a.et[ft] or 0) + 1
        elseif t == "Instance" then
            a.cls[v.ClassName] = (a.cls[v.ClassName] or 0) + 1
        end
    end
end
local function dictLines()
    local out = {"===== ISTEK SOZLUGU (v3.9) =====",
        "her istek turu: arguman tipleri, deger araliklari, string degerleri, ornek HAM istekler (sablon olarak kullanilabilir)", ""}
    local keys = {}
    for k, d in pairs(rdict) do keys[#keys + 1] = {k, d.n} end
    table.sort(keys, function(a, b) return a[2] > b[2] end)
    for _, e in ipairs(keys) do
        local d = rdict[e[1]]
        out[#out + 1] = string.format("=== %s | cagri %d | cagiranlar {%s}", e[1], d.n, tbl2s(d.who, 4))
        for i = 1, 12 do
            local a = d.args[i]
            if a then
                local ex = {}
                if a.nmin then ex[#ex + 1] = string.format("sayi %s..%s", num(a.nmin), num(a.nmax)) end
                if a.nstr > 0 then ex[#ex + 1] = "degerler {" .. tbl2s(a.strs, 14) .. "}" end
                if a.vmin then ex[#ex + 1] = "konum/vektor " .. v3(a.vmin) .. " .. " .. v3(a.vmax) end
                if a.nrot > 0 then ex[#ex + 1] = "rotasyonlar {" .. tbl2s(a.rot, 8) .. "}" end
                if a.tmin then ex[#ex + 1] = string.format("tablo uzunluk %d..%d oge {%s}", a.tmin, a.tmax, tbl2s(a.et, 5)) end
                if next(a.cls) then ex[#ex + 1] = "sinif {" .. tbl2s(a.cls, 5) .. "}" end
                out[#out + 1] = string.format("  a%d: tip {%s} | %s", i, tbl2s(a.types, 5), table.concat(ex, " | "))
            end
        end
        for _, s in ipairs(d.samples) do out[#out + 1] = "  ornek ARGS=" .. s end
        out[#out + 1] = ""
    end
    return out
end

-- ---------------------------------------------------------------- ISTEK -> BLOK ESLESTIRME (kabul / zaman asimi / sonradan silinme)
local function getStat(who)
    local st = rstat[who]
    if not st then st = {req = 0, ok = 0, timeout = 0, later = 0, kept = 0, late = 0, lat = {}, ping = {}, iv = {}, last = nil, pingBad = {}}; rstat[who] = st end
    return st
end
local function totals()
    local t = {req = 0, ok = 0, timeout = 0, later = 0, kept = 0}
    for _, st in pairs(rstat) do t.req += st.req; t.ok += st.ok; t.timeout += st.timeout; t.later += st.later; t.kept += st.kept end
    return t
end
function M.onRaw(method, src, args, who, full, opId)
    if not S.tracking then return end
    local now = os.clock()
    local key = reqKey(full, args)
    dictAdd(key, args, who)
    recentReq[#recentReq + 1] = {t = now, key = key, who = who, op = opId, full = full}
    if #recentReq > 60 then table.remove(recentReq, 1) end
    if string.find(full, "BuildingTool", 1, true) and type(args[1]) == "string" then
        local tg = (typeof(args[4]) == "CFrame") and worldCF(args[3], args[4]) or nil
        local r = {t = now, name = args[1], who = who, src = src, op = opId, ping = env.ping, cf = tg, state = "bekliyor"}
        reqs[#reqs + 1] = r
        if #reqs > 600 then table.remove(reqs, 1) end
        local st = getStat(who)
        st.req += 1
        if st.last then st.iv[#st.iv + 1] = now - st.last end
        st.last = now
        jev("req", {op = opId, name = args[1], who = who, src = src, target = tg and v3(tg.Position) or "-"})
    end
end
local function outcomeStr()
    local map = {["bekliyor"] = "?", ["blok geldi"] = "O", ["zaman asimi"] = "X", ["gec geldi"] = "G", ["sonradan silindi"] = "S"}
    local t = {}
    for _, r in ipairs(reqs) do t[#t + 1] = map[r.state] or "?" end
    return table.concat(t)
end

function M.onBlockEvent(kind, rec, detail)
    if not S.tracking then return end
    local now = os.clock()
    if kind == "KONDU" then
        local best
        for _, r in ipairs(reqs) do if r.state == "bekliyor" and r.name == rec.name and now - r.t < 4 then best = r; break end end
        local late = false
        if not best then
            for _, r in ipairs(reqs) do if r.state == "zaman asimi" and r.name == rec.name and now - r.t < 15 then best = r; late = true; break end end
        end
        if best then
            best.state = late and "gec geldi" or "blok geldi"
            best.rec = rec; best.lat = now - best.t
            rec.req39 = best; rec.target = best.cf
            local st = getStat(best.who)
            st.ok += 1; st.lat[#st.lat + 1] = best.lat; st.ping[#st.ping + 1] = best.ping
            if late then st.timeout -= 1; st.late += 1 end
            L("ZAMAN", string.format("ESLESME | %s %s <- istek %s | gecikme %.0fms%s | kaynak %s | istek anindaki ping %.0f", rec.name, rec.id, best.op, best.lat * 1000,
                late and " (ZAMAN ASIMINDAN SONRA GELDI)" or "", best.who, best.ping))
            jev("blk", {id = rec.id, name = rec.name, req = best.op, lat_ms = math.floor(best.lat * 1000), who = best.who, late = late, req_ping = math.floor(best.ping)})
        else
            local near = (curOp and now - curOp.t < 2) and curOp.id or "-"
            L("ZAMAN", string.format("ISTEKSIZ BLOK | %s %s | eslesen BuildingTool istegi yok (clone/mirror/oyun/sunucu kaynakli olabilir) | son yapi islemi %s", rec.name, rec.id, near))
            jev("blk", {id = rec.id, name = rec.name, req = "-", who = "?", op_near = near})
        end
    elseif kind == "SILINDI" then
        local life = now - rec.born
        local del, other
        for i = #recentReq, 1, -1 do
            local q = recentReq[i]
            if now - q.t > 3 then break end
            if string.find(q.full, "DeleteTool", 1, true) then del = del or q else other = other or q end
        end
        rmBurst[#rmBurst + 1] = now
        while rmBurst[1] and now - rmBurst[1] > 1 do table.remove(rmBurst, 1) end
        local n39 = rec.n39 or {}
        local last5 = {}
        for i = #recentReq, math.max(1, #recentReq - 4), -1 do
            local q = recentReq[i]
            last5[#last5 + 1] = string.format("%s %s -%.0fms", q.op, q.key, (now - q.t) * 1000)
        end
        local rq = rec.req39
        local reason = del and "silme-istegi-var" or "SILME-ISTEGI-YOK"
        LF("SILME", string.format("SILINME BAGLAMI | %s %s%s | omur %.2fs | %s | istek durumu %s | son istekler [%s] | son 1sn'de silinen %d | ag sahibi %s | fizik kok %s | anchor %s | ping %.0f | kare %.0fms",
            rec.name, rec.id, rec.mech and " [MEKANIZMA]" or "", life, reason, rq and rq.state or "istek-eslesmesi-yok", table.concat(last5, "; "), #rmBurst,
            tostring(n39.own), tostring(n39.rid), tostring(rec.snap and rec.snap.anch), env.ping, env.dt * 1000))
        jev("die", {id = rec.id, name = rec.name, life_s = math.floor(life * 100) / 100, del = del ~= nil, mech = rec.mech, burst = #rmBurst,
            req = rq and rq.op or "-", who = rq and rq.who or "-", own = tostring(n39.own), root = tostring(n39.rid)})
        if rq and (rq.state == "blok geldi" or rq.state == "gec geldi") and life < 12 and not del then
            rq.state = "sonradan silindi"
            local st = getStat(rq.who)
            st.later += 1
            local tlTxt = rec.tl and rec.tl[#rec.tl] or "-"
            LF("ZAMAN", string.format("SONRADAN SILINDI | %s %s | istek %s | yerlestikten sonra %.2fs icinde gitti, silme istegi yok | son zaman olayi: %s", rec.name, rec.id, rq.op, life, tlTxt))
            dumpAnomaly("yerlesen blok silme istegi olmadan gitti (" .. rec.name .. ")", rec)
        elseif rec.mech and not del then
            dumpAnomaly("mekanizma silme istegi olmadan silindi (" .. rec.name .. ")", rec)
        end
    end
end

function M.reqLoop(run)
    while S.tracking and S.runId == run do
        local now = os.clock()
        for _, r in ipairs(reqs) do
            if r.state == "bekliyor" and now - r.t > 3 then
                r.state = "zaman asimi"
                local st = getStat(r.who)
                st.timeout += 1; st.pingBad[#st.pingBad + 1] = r.ping
                LF("ZAMAN", string.format("YERLESTIRME ZAMAN ASIMI | %s | istek %s | kaynak %s | 3sn icinde blok gelmedi | hedef %s | ping %.0f | kare %.0fms",
                    r.name, r.op, r.who, r.cf and v3(r.cf.Position) or "-", env.ping, env.dt * 1000))
                jev("timeout", {op = r.op, name = r.name, who = r.who})
                dumpAnomaly("yerlestirme istegi cevapsiz (" .. r.name .. ")", nil)
            elseif r.state == "blok geldi" and not r.kept and r.rec and r.rec.alive and now - r.rec.born >= 12 then
                r.kept = true; getStat(r.who).kept += 1
            end
        end
        task.wait(0.25)
    end
end

-- ---------------------------------------------------------------- ZAMAN CIZELGESI: anchor/collision/transparency + hedefe varis
HK.tl = function(rec)
    local run = S.runId
    local pp = rec.pp
    if not pp or not pp.Parent then return end
    local t0 = rec.born
    local tl = {}
    rec.tl = tl
    local function rel() return (os.clock() - t0) * 1000 end
    local function sinceReq() local q = rec.req39; return q and (os.clock() - q.t) * 1000 or nil end
    local function log(kind, txt, extra)
        local sr = sinceReq()
        local line = string.format("%s | %s %s | +%.0fms dogustan%s | %s", kind, rec.name, rec.id, rel(), sr and string.format(" | +%.0fms istekten", sr) or "", txt)
        if #tl < 80 then tl[#tl + 1] = string.format("+%.0fms %s %s", rel(), kind, txt) end
        histAdd(rec, "ZAMAN " .. line)
        L("ZAMAN", line)
        local j = extra or {}
        j.id = rec.id; j.kind = kind; j.ms_birth = math.floor(rel()); j.ms_req = sr and math.floor(sr) or -1
        jev("tl", j)
    end
    local function fmt(v) if type(v) == "number" then return string.format("%.3f", v) end return tostring(v) end
    log("DOGDU", string.format("anchor=%s collide=%s touch=%s query=%s saydam=%s cgrup=%s massless=%s konum=%s hedef=%s",
        tostring(pp.Anchored), tostring(pp.CanCollide), tostring(pp.CanTouch), tostring(pp.CanQuery), fmt(pp.Transparency),
        tostring(pp.CollisionGroup), tostring(pp.Massless), v3(pp.Position), rec.target and v3(rec.target.Position) or "-"))
    for _, prop in ipairs({"Anchored", "CanCollide", "CanTouch", "CanQuery", "Transparency", "Massless", "CollisionGroup", "Material"}) do
        local last = pp[prop]
        bind("plot", pp:GetPropertyChangedSignal(prop):Connect(function()
            if not (S.tracking and S.runId == run) or not rec.alive then return end
            local cur = pp[prop]
            if cur ~= last then
                log(string.upper(prop), fmt(last) .. " -> " .. fmt(cur), {prop = prop, from = fmt(last), to = fmt(cur)})
                last = cur
            end
        end))
    end
    task.spawn(function()
        local first = rec.first.Position
        local lastPos, stableSince = pp.Position, os.clock()
        local moved, arrived, stopped, departs = false, false, false, 0
        while S.tracking and S.runId == run and rec.alive and pp.Parent and os.clock() - t0 < 15 do
            local now, pos = os.clock(), pp.Position
            if (pos - lastPos).Magnitude > 0.02 then stableSince = now; lastPos = pos; stopped = false end
            if not moved and (pos - first).Magnitude > 0.05 then
                moved = true
                log("HAREKET BASLADI", string.format("ilk konum %s -> %s | anchor=%s", v3(first), v3(pos), tostring(pp.Anchored)))
            end
            local stable = now - stableSince
            local tgt = rec.target
            if tgt then
                local d = (pos - tgt.Position).Magnitude
                local _, ang = tgt:ToObjectSpace(pp.CFrame):ToAxisAngle()
                if not arrived and d < 0.05 and stable >= 0.15 then
                    arrived = true
                    log("HEDEFE VARDI", string.format("konum farki %.3f | rot farki %.1f derece | anchor=%s collide=%s saydam=%s | durgun %.2fs",
                        d, math.deg(ang), tostring(pp.Anchored), tostring(pp.CanCollide), fmt(pp.Transparency), stable),
                        {dpos = math.floor(d * 1000) / 1000, drot = math.floor(math.deg(ang) * 10) / 10, anchor = pp.Anchored})
                elseif arrived and d > 0.15 then
                    arrived = false; departs += 1
                    log("HEDEFTEN AYRILDI", string.format("fark %.2f | konum %s | anchor=%s (ayrilma #%d)", d, v3(pos), tostring(pp.Anchored), departs), {dpos = math.floor(d * 100) / 100})
                end
            elseif moved and not stopped and stable >= 0.5 then
                stopped = true
                log("DURDU", string.format("konum %s | anchor=%s | durgun %.2fs", v3(pos), tostring(pp.Anchored), stable))
            end
            task.wait(0.03)
        end
        if S.tracking and S.runId == run then
            local fin = ""
            if rec.target and pp.Parent then fin = string.format(" | SON hedef farki %.3f", (pp.Position - rec.target.Position).Magnitude) end
            local sum = string.format("ZAMAN OZET | %s %s | %s%s | %s", rec.name, rec.id, rec.alive and "AKTIF" or "SILINDI", fin, table.concat(tl, " ; "))
            histAdd(rec, sum); L("ZAMAN", sum)
        end
    end)
end
local _probe39 = HK.probe
HK.probe = function(rec) _probe39(rec); pcall(HK.tl, rec) end

-- ---------------------------------------------------------------- AG SAHIBI + FIZIK GRUBU degisimi (kim kiminle ayni grupta)
local function netCheck(rec)
    local pp = rec.pp
    local own = "?"
    if isnetworkowner then local ok, v = pcall(isnetworkowner, pp); if ok then own = tostring(v) end end
    local root = pp.AssemblyRootPart
    local rrec = root and Reg.partMap[root]
    local rid = rrec and rrec.id or (root and root.Name or "yok")
    local st = rec.n39
    if not st then rec.n39 = {own = own, root = root, rid = rid}; return end
    local ms = (os.clock() - rec.born) * 1000
    if own ~= st.own then
        L("FIZIK", string.format("AG SAHIBI | %s %s | %s -> %s | +%.0fms dogustan | anchor=%s | ping %.0f", rec.name, rec.id, st.own, own, ms, tostring(pp.Anchored), env.ping))
        jev("net", {id = rec.id, kind = "own", from = st.own, to = own, ms_birth = math.floor(ms)})
        histAdd(rec, string.format("AG SAHIBI %s -> %s", st.own, own))
        st.own = own
    end
    if root ~= st.root then
        local members, cnt = {}, -1
        pcall(function()
            local cp = pp:GetConnectedParts(true)
            cnt = #cp
            for _, p in ipairs(cp) do
                local o = Reg.partMap[p]
                if o and #members < 8 and not table.find(members, o.id) then members[#members + 1] = o.id end
            end
        end)
        L("FIZIK", string.format("FIZIK GRUBU | %s %s | kok %s -> %s | grup parca sayisi %d | uyeler [%s] | anchor=%s | +%.0fms dogustan",
            rec.name, rec.id, st.rid, rid, cnt, table.concat(members, ","), tostring(pp.Anchored), ms))
        jev("net", {id = rec.id, kind = "root", from = st.rid, to = rid, group = cnt, ms_birth = math.floor(ms)})
        histAdd(rec, string.format("FIZIK GRUBU kok %s -> %s (grup %d)", st.rid, rid, cnt))
        st.root, st.rid = root, rid
    end
end
function M.netLoop(run)
    local i = 1
    while S.tracking and S.runId == run do
        local live, n = Reg.live, 0
        while n < 30 and #live > 0 do
            local rec = live[i]
            if not rec then i = 1; break end
            if rec.alive and rec.pp and rec.pp.Parent then pcall(netCheck, rec) end
            i += 1; n += 1
        end
        task.wait(0.15)
    end
end

-- ---------------------------------------------------------------- ping / kare zamani
function M.envLoop(run)
    while S.tracking and S.runId == run do
        local p = -1
        if HK.ping then p = HK.ping() end
        if p < 0 then pcall(function() p = LP:GetNetworkPing() * 1000 end) end
        if p >= 0 then
            local h = env.hist
            local prev = (#h > 0) and avg(h) or p
            if #h >= 4 and p > 120 and p > prev * 1.6 then
                env.spikes += 1
                L("AG", string.format("PING SICRAMASI | %.0f ms (onceki ort %.0f, jitter %.0f)", p, prev, env.jit))
            end
            h[#h + 1] = p
            if #h > 12 then table.remove(h, 1) end
            local mean, var = avg(h), 0
            for _, v in ipairs(h) do var += (v - mean) ^ 2 end
            env.jit = math.sqrt(var / #h)
            env.ping = p; env.pingSum += p; env.pingN += 1
        end
        local dtm = env.dtMax
        env.dtMax = 0
        jev("env", {jit = math.floor(env.jit), dtmax = math.floor(dtm * 1000), fps = math.floor(1 / math.max(env.dt, 0.001))})
        task.wait(1)
    end
end
function M.flushLoop(run)
    while S.tracking and S.runId == run do
        task.wait(8)
        if jlDirty then jlDirty = false; writeOut(CFG.OUT_JSONL, table.concat(jl, "\n")) end
    end
end

-- ---------------------------------------------------------------- ISARET (test turu siniri) + tur ozeti
local function closeSeg(nextName)
    local s = marks.cur
    if not s then return end
    local nt = totals()
    local pN = env.pingN - s.pingN
    local txt = string.format("TUR OZET | %s (%s) -> %s | sure %.1fs | istek %d | blok geldi %d | zaman asimi %d | sonradan silinen %d | konan %d silinen %d | ping ort %.0f ms",
        s.name, s.wall, nextName, os.clock() - s.t, nt.req - s.rq.req, nt.ok - s.rq.ok, nt.timeout - s.rq.timeout, nt.later - s.rq.later,
        S.blkPlaced - s.placed, S.blkRemoved - s.removed, pN > 0 and (env.pingSum - s.pingSum) / pN or 0)
    marks.list[#marks.list + 1] = txt
    LF("ISARET", txt)
    jev("tur", {name = s.name, istek = nt.req - s.rq.req, ok = nt.ok - s.rq.ok, timeout = nt.timeout - s.rq.timeout, later = nt.later - s.rq.later})
    marks.cur = nil
end
function M.mark(name)
    name = name or ("ISARET-" .. (#marks.list + 1))
    closeSeg(name)
    marks.cur = {name = name, t = os.clock(), wall = wallStr(), placed = S.blkPlaced, removed = S.blkRemoved, rq = totals(), pingSum = env.pingSum, pingN = env.pingN}
    LF("ISARET", string.format("ISARET | %s | %s", name, wallStr()))
    jev("mark", {name = name})
end

-- ---------------------------------------------------------------- ETKI / TASIMA ANALIZI (hangi blok / efekt kimle birlikte gitti ve NEDEN)
local function reqRecs(args)
    local list = {}
    local function add(m)
        local e = type(m) == "table" and m[1] or m
        if typeof(e) == "Instance" then local r = recOf(e); if r then list[#list + 1] = r end end
    end
    if type(args[1]) == "table" then for _, m in ipairs(args[1]) do add(m) end
    elseif type(args[2]) == "table" then for _, m in ipairs(args[2]) do add(m) end
    elseif typeof(args[1]) == "Instance" then add(args[1]) end
    return list
end
local function snapRec(r, wantParts)
    local pp = r.pp
    local s = {pos = pp.Position, cf = pp.CFrame, size = pp.Size, anch = pp.Anchored}
    if wantParts then
        s.parts = {}
        local n = 0
        local function add(p) if n < 14 then s.parts[p] = p.CFrame; n += 1 end end
        if r.model:IsA("BasePart") then add(r.model) end
        for _, d in ipairs(r.model:GetDescendants()) do if d:IsA("BasePart") then add(d) end end
    end
    return s
end
local function bfsScope(list, depth)
    local seen, frontier, qi = {}, {}, 1
    for _, r in ipairs(list) do seen[r] = 0; frontier[#frontier + 1] = r end
    while frontier[qi] and #frontier < 600 do
        local cur = frontier[qi]; qi += 1
        if seen[cur] < depth then
            for _, o in pairs(cur.links) do if o.alive and seen[o] == nil then seen[o] = seen[cur] + 1; frontier[#frontier + 1] = o end end
        end
    end
    return seen
end
local function pathTo(x, reqSet)
    local prev, q, qi = {[x] = false}, {x}, 1
    while q[qi] and #q < 800 do
        local cur = q[qi]; qi += 1
        if reqSet[cur] and cur ~= x then
            local p, c = {}, cur
            while c do table.insert(p, 1, c.id); c = prev[c] end
            return table.concat(p, ">")
        end
        for _, o in pairs(cur.links) do if o.alive and prev[o] == nil then prev[o] = cur; q[#q + 1] = o end end
    end
    return nil
end
local function jointsOf(rec, adj)
    pcall(function()
        for _, d in ipairs(rec.model:GetDescendants()) do
            local a, b, how
            if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
                a, b, how = Reg.partMap[d.Part0], Reg.partMap[d.Part1], d.ClassName .. ":" .. d.Name
            elseif d:IsA("Constraint") then
                local a0, a1 = d.Attachment0, d.Attachment1
                a, b, how = Reg.partMap[a0 and a0.Parent], Reg.partMap[a1 and a1.Parent], d.ClassName .. ":" .. d.Name
            end
            if a and b and a ~= b then
                adj[a] = adj[a] or {}; adj[b] = adj[b] or {}
                table.insert(adj[a], {other = b, how = how}); table.insert(adj[b], {other = a, how = how})
            end
        end
    end)
end
local function rd(inst, p) local ok, v = pcall(function() return inst[p] end); if ok then return v end return nil end
local function fxLinesOf(rec, s)
    local out = {}
    local n = 0
    for _, d in ipairs(rec.model:GetDescendants()) do
        if FXPROPS[d.ClassName] and n < 16 then
            n += 1
            local host = d.Parent
            if host and host:IsA("Attachment") then host = host.Parent end
            local label = "-"
            if rec.mech and host and host:IsA("BasePart") then
                local ok, info = pcall(V35.analyzeServoParts, rec)
                if ok and info and info.partLabel then label = info.partLabel[host] or "-" end
            end
            local hm = "?"
            if host and s and s.parts and s.parts[host] then hm = ((host.Position - s.parts[host].Position).Magnitude > 0.05) and "EVET" or "HAYIR" end
            local note = ""
            local c = d.ClassName
            if c == "ParticleEmitter" then
                local lk = rd(d, "LockedToPart")
                note = " | LockedToPart=" .. tostring(lk)
                if lk == false and hm == "EVET" then note ..= " | UYARI: parcaciklar dunya uzayinda, emitter ile tasinmaz (iz birakir)" end
            elseif c == "Beam" then
                local a0, a1 = rd(d, "Attachment0"), rd(d, "Attachment1")
                local o0 = a0 and Reg.partMap[a0.Parent]
                local o1 = a1 and Reg.partMap[a1.Parent]
                note = string.format(" | uclar %s <-> %s%s", o0 and o0.id or "?", o1 and o1.id or "?", (o0 ~= o1) and " | FARKLI BLOKLAR: biri hareket ederse isin uzar/gerilir" or "")
            elseif c == "Highlight" then
                local ad = rd(d, "Adornee")
                local o = ad and (Reg.byModel[ad] or Reg.partMap[ad])
                note = " | Adornee " .. (o and o.id or tostring(ad))
            end
            out[#out + 1] = string.format("EFEKT | %s %s | %s %s (parca %s [%s]) | host hareket etti=%s | %s%s", rec.name, rec.id, c, d.Name,
                host and host.Name or "?", label, hm, fxDesc(d), note)
        end
    end
    return out
end
local function emitMove(lines)
    for _, l in ipairs(lines) do
        LF("ETKI", l)
        if #moveOut < 4000 then moveOut[#moveOut + 1] = string.format("[%s] %s", stampStr(), l) end
    end
end
local function analyzeOp(op)
    if not S.tracking then return end
    local affected, affSet, gone, unmoved = {}, {}, {}, {}
    for r, s in pairs(op.snap) do
        if not r.alive or not r.pp.Parent then
            gone[#gone + 1] = r
        else
            local pp = r.pp
            local d = pp.Position - s.pos
            local _, ang = s.cf:ToObjectSpace(pp.CFrame):ToAxisAngle()
            local mv, rt, sz = d.Magnitude > 0.05, math.deg(ang) > 1, (pp.Size - s.size).Magnitude > 0.001
            if mv or rt or sz then
                local e = {rec = r, d = d, ang = math.deg(ang), moved = mv, rot = rt, size = sz, req = op.reqSet[r] == true}
                affected[#affected + 1] = e; affSet[r] = e
            elseif op.reqSet[r] then unmoved[#unmoved + 1] = r end
        end
    end
    local nReqAff, nDrag = 0, 0
    for _, e in ipairs(affected) do if e.req then nReqAff += 1 else nDrag += 1 end end
    local lines = {string.format("ETKI OZET | %s %s | istenen %d blok | hareket/donme/boyut degisen toplam %d (istenen %d, ISTENMEDEN ETKILENEN %d) | istenip DEGISMEYEN %d | silinen %d | taranan blok %d",
        op.id, op.key, #op.req, #affected, nReqAff, nDrag, #unmoved, #gone, op.nsnap)}
    jev("etki", {op = op.id, key = op.key, req_n = #op.req, affected = #affected, dragged = nDrag, unmoved = #unmoved, gone = #gone})
    local adj = {}
    local scanSet = {}
    for _, r in ipairs(op.req) do scanSet[r] = true end
    for _, e in ipairs(affected) do scanSet[e.rec] = true end
    local cnt = 0
    for r in pairs(scanSet) do cnt += 1; if cnt <= 60 then jointsOf(r, adj) end end
    -- ayni oteleme kumeleri
    local clus = {}
    for _, e in ipairs(affected) do
        if e.moved then
            local k = string.format("%+.1f/%+.1f/%+.1f", e.d.X, e.d.Y, e.d.Z)
            local c = clus[k]; if not c then c = {req = 0, drag = 0}; clus[k] = c end
            if e.req then c.req += 1 else c.drag += 1 end
        end
    end
    local ck = {}
    for k, c in pairs(clus) do ck[#ck + 1] = string.format("oteleme %s: istenen %d + suruklenen %d", k, c.req, c.drag) end
    table.sort(ck)
    if #ck > 0 then lines[#lines + 1] = "ETKI KUMELER | " .. table.concat(ck, " || ", 1, math.min(#ck, 5)) end
    local nl = 0
    for _, e in ipairs(affected) do
        if not e.req and nl < 25 then
            nl += 1
            local r = e.rec
            local reasons = {}
            for _, ed in ipairs(adj[r] or {}) do
                if #reasons < 4 then
                    local y = ed.other
                    local tag = op.reqSet[y] and "ISTENEN" or (affSet[y] and "hareket eden" or "komsu")
                    reasons[#reasons + 1] = string.format("%s %s %s (%s)", tag, y.name, y.id, ed.how)
                end
            end
            local root = r.pp.AssemblyRootPart
            if root then
                for y in pairs(op.reqSet) do
                    if y.alive and y.pp.Parent and y.pp.AssemblyRootPart == root then
                        reasons[#reasons + 1] = string.format("AYNI FIZIK GRUBU (kok %s) ISTENEN %s %s", root.Name, y.name, y.id); break
                    end
                end
            end
            local path = pathTo(r, op.reqSet)
            if path then reasons[#reasons + 1] = "baglanti yolu " .. path end
            if #reasons == 0 then reasons[1] = "BAGLANTI/GRUP BULUNAMADI (neden bilinmiyor; sunucu kendisi tasimis olabilir)" end
            lines[#lines + 1] = string.format("SURUKLENDI | %s %s | delta %s%s%s | anchor=%s | neden: %s", r.name, r.id, v3(e.d),
                e.rot and string.format(" | donme %.1f derece", e.ang) or "", e.size and " | BOYUT DEGISTI" or "", tostring(r.pp.Anchored), table.concat(reasons, " ; "))
        end
    end
    if nDrag > 25 then lines[#lines + 1] = string.format("SURUKLENDI | ... +%d blok daha (dosyaya sinirli)", nDrag - 25) end
    for _, r in ipairs(unmoved) do
        lines[#lines + 1] = string.format("ISTENDI AMA DEGISMEDI | %s %s | anchor=%s | (islem reddedilmis/uygulanmamis olabilir)", r.name, r.id, tostring(r.pp.Anchored))
    end
    for _, r in ipairs(gone) do lines[#lines + 1] = string.format("ISLEM SIRASINDA SILINDI | %s %s%s", r.name, r.id, op.reqSet[r] and " (istenen)" or " (istenmeyen)") end
    -- parca duzeyi + efekt analizi: istenen ve etkilenen mekanizmalar / efektli bloklar
    local detail = {}
    for _, r in ipairs(op.req) do detail[#detail + 1] = r end
    for _, e in ipairs(affected) do if not e.req and (e.rec.mech or #e.rec.fx > 0) then detail[#detail + 1] = e.rec end end
    local seenD, nd = {}, 0
    for _, r in ipairs(detail) do
        if not seenD[r] and r.alive and r.pp.Parent and nd < 12 then
            seenD[r] = true; nd += 1
            local s = op.snap[r]
            if s and s.parts then
                local pl, movedN, total = {}, 0, 0
                for p, cf0 in pairs(s.parts) do
                    if p.Parent then
                        total += 1
                        local dm = (p.Position - cf0.Position).Magnitude
                        if dm > 0.05 then movedN += 1 end
                        local label = "-"
                        if r.mech then local ok, info = pcall(V35.analyzeServoParts, r); if ok and info and info.partLabel then label = info.partLabel[p] or "-" end end
                        if #pl < 8 then pl[#pl + 1] = string.format("%s[%s] %s", p.Name, label, dm > 0.05 and string.format("%.2f", dm) or "durdu") end
                    end
                end
                if total > 1 then
                    lines[#lines + 1] = string.format("PARCA | %s %s | %d/%d parca hareket etti%s | %s", r.name, r.id, movedN, total,
                        (movedN > 0 and movedN < total) and " | KISMI HAREKET (ornegin sadece kol/uc)" or "", table.concat(pl, " ; "))
                end
            end
            for _, l in ipairs(fxLinesOf(r, s)) do lines[#lines + 1] = l end
        end
    end
    emitMove(lines)
end
function M.onOp(full, args, now_, who)
    if not S.tracking then return end
    if string.find(full, "BuildingTool", 1, true) then return end
    local now = os.clock()
    if now - ops.lastT < 0.6 then ops.skipped += 1; return end
    local list = reqRecs(args)
    if #list == 0 then return end
    ops.lastT = now
    ops.n += 1
    local op = {id = curOp and curOp.id or "?", key = reqKey(full, args), t = now, req = list, reqSet = {}, snap = {}, nsnap = 0}
    for _, r in ipairs(list) do op.reqSet[r] = true end
    local scope = {}
    if #Reg.live <= 300 then for _, r in ipairs(Reg.live) do if r.alive then scope[r] = 0 end end
    else scope = bfsScope(list, 3) end
    for r in pairs(scope) do
        if r.alive and r.pp.Parent then
            local ok, s = pcall(snapRec, r, op.reqSet[r] or r.mech or (#r.fx > 0))
            if ok then op.snap[r] = s; op.nsnap += 1 end
        end
    end
    task.delay(1.5, function() pcall(analyzeOp, op) end)
end
local function etkiLines()
    local out = {"ETKI / TASIMA ANALIZI | islem sayisi " .. ops.n .. " | surukleme nedeniyle atlanan " .. ops.skipped}
    for i = math.max(1, #moveOut - 29), #moveOut do out[#out + 1] = moveOut[i] end
    return out
end

-- ---------------------------------------------------------------- OTURUM / KAYNAK KARSILASTIRMA RAPORU
local function sessionLines()
    local out = {"===== OTURUM / KAYNAK KARSILASTIRMA (v3.9) ====="}
    out[#out + 1] = string.format("saat %s UTC | sure %.1fs | ping ort %.0f ms (sicrama %d, jitter son %.0f) | kare donmasi %d",
        wallStr(), os.clock() - S.t0, env.pingN > 0 and env.pingSum / env.pingN or 0, env.spikes, env.jit, env.freezes)
    out[#out + 1] = "--- BuildingTool istekleri kaynaga gore (kaynak = cagiran script adi / 'yok(exec?)' = executor) ---"
    local names = {}
    for w in pairs(rstat) do names[#names + 1] = w end
    table.sort(names)
    for _, w in ipairs(names) do
        local st = rstat[w]
        out[#out + 1] = string.format("  %-26s istek %d | blok geldi %d (%%%.0f) | zaman asimi %d | gec gelen %d | sonradan silinen %d | 12sn+ yasayan %d | gecikme ort %.0fms p50 %.0f p90 %.0f | istek araligi ort %.0fms min %.0fms | ping ort %.0f (asimda %.0f)",
            w, st.req, st.ok, st.req > 0 and st.ok * 100 / st.req or 0, st.timeout, st.late, st.later, st.kept,
            avg(st.lat) * 1000, pctl(st.lat, 0.5) * 1000, pctl(st.lat, 0.9) * 1000, avg(st.iv) * 1000, #st.iv > 0 and math.min(table.unpack(st.iv)) * 1000 or 0,
            avg(st.ping), avg(st.pingBad))
    end
    local oc = outcomeStr()
    out[#out + 1] = "--- istek sonuc dizisi (O=geldi X=zaman asimi G=gec geldi S=sonradan silindi ?=bekliyor) ---"
    out[#out + 1] = "  " .. oc
    local best, cur = 0, 0
    for ch in oc:gmatch(".") do if ch == "X" or ch == "S" then cur += 1; best = math.max(best, cur) else cur = 0 end end
    out[#out + 1] = "  en uzun ardisik basarisizlik (X/S) serisi: " .. best
    local okP, badP = {}, {}
    for _, r in ipairs(reqs) do
        if r.state == "blok geldi" then okP[#okP + 1] = r.ping elseif r.state == "zaman asimi" or r.state == "sonradan silindi" then badP[#badP + 1] = r.ping end
    end
    out[#out + 1] = string.format("  istek anindaki ping: basarili ort %.0f (n=%d) | basarisiz ort %.0f (n=%d)", avg(okP), #okP, avg(badP), #badP)
    if #marks.list > 0 then
        out[#out + 1] = "--- ISARETLI TURLAR ---"
        for _, l in ipairs(marks.list) do out[#out + 1] = "  " .. l end
    end
    return out
end

-- ---------------------------------------------------------------- baglama
local _we39 = HK.winEvent
HK.winEvent = function(kind, rec, detail) _we39(kind, rec, detail); pcall(M.onBlockEvent, kind, rec, detail) end
local _wo39 = HK.winOpen
HK.winOpen = function(full, args, now_, who) _wo39(full, args, now_, who); pcall(M.onOp, full, args, now_, who) end
local _raw39 = HK.rawEmit
HK.rawEmit = function(method, src, args, who, full, opId)
    pcall(M.onRaw, method, src, args, who, full, opId)
    return _raw39(method, src, args, who, full, opId)
end

function M.reqs() return reqs end
function M.recent() return recentReq end
function M.getEnv() return env end
M.jev, M.wallStr, M.dumpAnomaly = jev, wallStr, dumpAnomaly
function M.reset() fresh() end
function M.start(run)
    GENV.MRLUK3_OnLine = M.onLine
    bind("run", RS.Heartbeat:Connect(function(dt)
        env.dt = dt
        if dt > env.dtMax then env.dtMax = dt end
        if dt > 0.15 and S.tracking then env.freezes += 1; L("AG", string.format("KARE DONMASI | dt %.0f ms | ping %.0f", dt * 1000, env.ping)) end
    end))
    task.spawn(M.envLoop, run)
    task.spawn(M.netLoop, run)
    task.spawn(M.reqLoop, run)
    task.spawn(M.flushLoop, run)
    LF("SISTEM", "v3.9 modulu aktif | ortak saat " .. wallStr() .. " UTC | JobId " .. tostring(game.JobId) .. " | JSONL: " .. CFG.OUT_JSONL)
    jev("start", {job = tostring(game.JobId), place = game.PlaceId, user = LP.Name})
end
M.etkiLines, M.sessionLines, M.dictLines = etkiLines, sessionLines, dictLines

local _bs39 = buildSummary
buildSummary = function()
    local out = _bs39()
    for _, l in ipairs(sessionLines()) do out[#out + 1] = l end
    return out
end
local _ex39 = exportAll
exportAll = function()
    closeSeg("SON")
    _ex39()
    writeOut(CFG.OUT_JSONL, table.concat(jl, "\n"))
    writeOut(CFG.OUT_REQDICT, table.concat(dictLines(), "\n"))
    writeOut(CFG.OUT_SESSION, table.concat(sessionLines(), "\n"))
    writeOut(CFG.OUT_MOVE, table.concat(moveOut, "\n"))
end
return M
end)()
end)
if not okM then
    HK.V39 = setmetatable({}, {__index = function() return function() return {} end end})
    pcall(warn, "[TamIzle] V39 modulu yuklenemedi (arayuz yine acilir): " .. tostring(errM))
    pcall(function() StarterGui:SetCore("SendNotification", {Title = "TamIzle", Text = "V39 hata: " .. tostring(errM):sub(1, 120), Duration = 12}) end)
end end
-- ===================================================================== v3.9 MODULU SONU

-- ===================================================================== v4.0 MODULU
-- klasor duzeni | efekt zaman serisi (1sn) | blok durum serisi | ic-ice / anchor / harita gecisi (1sn) | ARSA DISI analizi |
-- RF cagrilarini her bicimde okuma (OKUMA + ARG ANLAMI: move/mirror/clone/scale hipotez testi) | cagri yigini
HK.V4 = setmetatable({}, {__index = function() return function() return {} end end})
do local okM, errM = pcall(function()
HK.V4 = (function()
local M39 = HK.V39
local M = {}
local DIRN, DIRO = "MRLUK_Analiz/", "MRLUK_Analiz/ArsaDisi/"
local useDir = false
pcall(function()
    if makefolder and writefile then
        pcall(makefolder, "MRLUK_Analiz"); pcall(makefolder, "MRLUK_Analiz/ArsaDisi")
        useDir = pcall(writefile, DIRN .. "_test.txt", "ok")
    end
end)
if useDir then
    for k, v in pairs(CFG) do
        if type(v) == "string" and string.sub(k, 1, 4) == "OUT_" and not string.find(v, "/", 1, true) then CFG[k] = DIRN .. v end
    end
    CFG.ANOM_FMT = DIRN .. CFG.ANOM_FMT
else
    DIRN, DIRO = "", ""
end
CFG.OUT_FXS = DIRN .. "efekt_zaman_serisi_v4.csv"
CFG.OUT_STS = DIRN .. "blok_durum_zaman_serisi_v4.csv"
CFG.OUT_ICS = DIRN .. "ice_ice_zaman_serisi_v4.csv"
CFG.OUT_ARGM = DIRN .. "arg_anlami_v4.txt"
CFG.OUT_STACK = DIRN .. "istek_yigin_ornekleri_v4.txt"
CFG.OUT_OUTEV = DIRO .. "arsa_disi_olaylar_v4.txt"
CFG.OUT_OUTBLK = DIRO .. "arsa_disi_bloklar_v4.txt"
CFG.OUT_OUTREQ = DIRO .. "arsa_disi_istek_hedefleri_v4.txt"
CFG.OUT_OUTMAP = DIRO .. "arsa_disi_arsa_ve_harita_v4.txt"
CFG.FX_FULL = true      -- true: efekt satiri HER SANIYE yazilir (appendfile yoksa otomatik false)
CFG.ST_FULL_AGE = 30    -- blok bu kadar saniyeye kadar her saniye durum satiri yazar

-- ---------------------------------------------------------------- seri dosyalari (appendfile varsa ekler, yoksa tumunu yazar)
local function newSeries(name, header) return {name = name, header = header, buf = {}, all = {}, started = false, n = 0} end
local function seriesAdd(s, row) s.n += 1; if s.n <= 150000 then s.buf[#s.buf + 1] = row end end
local function seriesFlush(s)
    if #s.buf == 0 and s.started then return end
    local chunk = table.concat(s.buf, "\n")
    if #s.buf > 0 then chunk ..= "\n" end
    if appendfile then
        if not s.started then writeOut(s.name, s.header .. "\n" .. chunk) else pcall(appendfile, s.name, chunk) end
        s.buf = {}
    else
        for _, r in ipairs(s.buf) do s.all[#s.all + 1] = r end
        s.buf = {}
        writeOut(s.name, s.header .. "\n" .. table.concat(s.all, "\n") .. "\n")
    end
    s.started = true
end
local function cs(x) return (tostring(x):gsub("[,\r\n]", ";")) end

local fxS, stS, icS, olS, outReqs, reqTgt, semantic, stackList, stackSeen, ovPairs, cycleNo, okLim, fxLast, lastOpT, curArg, iceCls, iceN, learned, preds, predStat
local function fresh()
    fxS = newSeries(CFG.OUT_FXS, "wall,rel_s,blk,ad,parca,etiket,sinif,efekt,anchor,collide,saydam,ozellikler")
    stS = newSeries(CFG.OUT_STS, "wall,rel_s,blk,ad,yas_s,anchor,collide,touch,query,saydam,cgrup,massless,ag_sahibi,fizik_kok,hiz,dunya_konum,arsa_yerel,arsa_disi_mesafe,harita")
    icS = newSeries(CFG.OUT_ICS, "wall,rel_s,olay,blokA,blokB,derinlik,sinif,anchorA,anchorB,collideA,collideB")
    olS = newSeries(CFG.OUT_OUTEV, "# ARSA DISI OLAYLARI (yalnizca kendi bloklarin; arsa siniri = zone XZ + 1 stud pay)")
    outReqs, reqTgt, semantic, stackList, stackSeen = {}, {}, {}, {}, {}
    ovPairs, cycleNo, okLim = {}, 0, {}
    fxLast = setmetatable({}, {__mode = "k"})
    lastOpT, curArg = -1e9, nil
    iceCls, iceN = {}, 0
    learned, preds, predStat = {}, {}, {}
end
fresh()

-- ---------------------------------------------------------------- ortak yardimcilar
local function outInfo(pos)
    if not zonePart then return nil end
    local lp = toLocal(pos)
    if not lp then return nil end
    local hx, hz, hy = zonePart.Size.X / 2, zonePart.Size.Z / 2, zonePart.Size.Y / 2
    local dx, dz = math.abs(lp.X) - hx, math.abs(lp.Z) - hz
    return {lp = lp, dx = dx, dz = dz, dist = math.max(dx, dz, 0), above = lp.Y - hy, out = (dx > 1 or dz > 1)}
end
local function ocStr(pos)
    local oi = outInfo(pos)
    if not oi then return "" end
    if oi.out then return string.format(" [ARSA DISI +%.1f]", oi.dist) end
    return " [arsa ici]"
end
local function obbDepth(cfA, sA, cfB, sB)
    local axes = {cfA.RightVector, cfA.UpVector, cfA.LookVector, cfB.RightVector, cfB.UpVector, cfB.LookVector}
    for i = 1, 3 do
        for j = 4, 6 do
            local c = axes[i]:Cross(axes[j])
            if c.Magnitude > 1e-4 then axes[#axes + 1] = c.Unit end
        end
    end
    local d = cfB.Position - cfA.Position
    local function radius(cf, s, ax)
        return math.abs(ax:Dot(cf.RightVector)) * s.X / 2 + math.abs(ax:Dot(cf.UpVector)) * s.Y / 2 + math.abs(ax:Dot(cf.LookVector)) * s.Z / 2
    end
    local minOv = math.huge
    for _, ax in ipairs(axes) do
        local ov = radius(cfA, sA, ax) + radius(cfB, sB, ax) - math.abs(d:Dot(ax))
        if ov < minOv then minOv = ov end
    end
    return minOv
end
local function angDiff(a, b) local _, ang = a:ToObjectSpace(b):ToAxisAngle(); return math.abs(ang) end
local function wall() return M39.wallStr() end
local function relS() return os.clock() - S.t0 end
local function reqKey4(full, args)
    if string.find(full, "OperationRF", 1, true) then return "TrowelTool.OperationRF:" .. tostring(args[4]) end
    if string.find(full, "SetPropertieRF", 1, true) then return "PropertiesTool.SetPropertieRF:" .. tostring(args[1]) end
    return full:match("([^.]+%.[^.]+)$") or full
end

-- ---------------------------------------------------------------- HAM istek serilestirici: buyuk listeler icin yuksek sinir (clone/mirror ~300 blok)
local CAPN = 320
local function ser(v, depth)
    depth = depth or 0
    local t = typeof(v)
    if t == "table" then
        if depth > 6 then return "{...}" end
        local maxn = 0
        for k in pairs(v) do if type(k) == "number" and k > maxn and k <= CAPN then maxn = k end end
        local parts, seen = {}, {}
        for i = 1, maxn do parts[#parts + 1] = "[" .. i .. "]=" .. ser(v[i], depth + 1); seen[i] = true end
        local total = #v
        if total > maxn then parts[#parts + 1] = "...(+" .. (total - maxn) .. " oge)" end
        local extra = 0
        for k, vv in pairs(v) do
            if not seen[k] then
                extra += 1
                if extra > 60 then parts[#parts + 1] = "..."; break end
                parts[#parts + 1] = "[" .. (type(k) == "string" and string.format("%q", k) or tostring(k)) .. "]=" .. ser(vv, depth + 1)
            end
        end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    return HK.rawSerOld(v, depth)
end
HK.rawSerOld = HK.rawSer
HK.rawSer = ser

-- ---------------------------------------------------------------- OKUMA: her RF isteginin her argumani, tum yorumlariyla
local function recsFromArgs(args)
    local list = {}
    local function add(m)
        local e = type(m) == "table" and m[1] or m
        if typeof(e) == "Instance" then local r = recOf(e); if r then list[#list + 1] = r end end
    end
    if type(args[1]) == "table" then for _, m in ipairs(args[1]) do add(m) end
    elseif type(args[2]) == "table" then for _, m in ipairs(args[2]) do add(m) end
    elseif typeof(args[1]) == "Instance" then add(args[1]) end
    return list
end
local function descVal(v, firstRec, depth)
    local t = typeof(v)
    if t == "CFrame" then
        local s = "CFrame dunya " .. v3(v.Position) .. ocStr(v.Position) .. " rot " .. rotDeg(v)
        if zonePart then
            local w = zonePart.CFrame * v
            s ..= " | ZONE-yerel yorumu -> dunya " .. v3(w.Position) .. ocStr(w.Position)
        end
        if firstRec and firstRec.pp.Parent then s ..= " | ilk blok-yerel " .. v3(firstRec.pp.CFrame:PointToObjectSpace(v.Position)) end
        return s
    elseif t == "Vector3" then
        local s = "Vec " .. v3(v)
        if firstRec and firstRec.pp.Parent and (v - firstRec.pp.Size).Magnitude < 0.01 then s ..= " (= ilk blok boyutu)" end
        return s
    elseif t == "Instance" then
        local r = recOf(v)
        return v.ClassName .. ":" .. v.Name .. (r and ("#" .. r.id) or "")
    elseif t == "table" then
        if depth > 1 then return "{...}" end
        local f = v[1]
        if typeof(f) == "Instance" or (type(f) == "table" and typeof(f[1]) == "Instance") then
            local ids, c = {}, 0
            for _, m in ipairs(v) do
                local e = type(m) == "table" and m[1] or m
                if typeof(e) == "Instance" then
                    c += 1
                    local r = recOf(e)
                    if #ids < 8 then ids[#ids + 1] = (r and r.id or "?") .. ":" .. e.Name end
                end
            end
            return string.format("blok listesi %d [%s%s]%s", c, table.concat(ids, ","), c > #ids and ",..." or "", type(f) == "table" and " (oge={blok,ek degerler})" or "")
        end
        return "tablo(" .. #v .. ") " .. safeSumm(v, true)
    end
    return safeSumm(v, true)
end

function M.onRaw4(method, src, args, who, full, opId)
    if not S.tracking then return end
    local now = os.clock()
    local key = reqKey4(full, args)
    local build = isBuild(full, full:match("[^.]+$") or "")
    -- cagri yigini ornegi (anahtar+kaynak basina bir kez)
    local k2 = key .. "|" .. who
    if not stackSeen[k2] and #stackList < 80 then
        stackSeen[k2] = true
        local tb = "?"
        pcall(function() tb = debug.traceback("", 2) end)
        stackList[#stackList + 1] = {key = key, who = who, method = method, src = src, tb = string.sub(tb, 1, 900)}
    end
    if build then
        local lim = okLim[key]
        if not lim or now - lim.t > 1 then lim = {t = now, n = 0}; okLim[key] = lim end
        lim.n += 1
        if lim.n <= 5 then
            local list = recsFromArgs(args)
            local first = list[1]
            local parts = {}
            for i = 1, math.min(args.n or #args, 8) do parts[#parts + 1] = "a" .. i .. "=" .. descVal(args[i], first, 0) end
            L("OKUMA", string.format("%s | %s %s | kaynak %s | elde %s | %s", opId, method, key, who, activeTool, table.concat(parts, " | ")))
        end
    end
    if string.find(full, "BuildingTool", 1, true) and typeof(args[4]) == "CFrame" then
        local w = worldCF(args[3], args[4])
        local oi = outInfo(w.Position)
        if oi then
            reqTgt[opId] = {out = oi.out, dist = oi.dist, lp = oi.lp, who = who, name = tostring(args[1]), t = now, dx = oi.dx, dz = oi.dz, above = oi.above}
            if oi.out then
                outReqs[#outReqs + 1] = opId
                LF("ARSADISI", string.format("ISTEK HEDEFI ARSA DISI | %s | %s | kaynak %s | zone-yerel %s | disari %.1f stud (x %+.1f z %+.1f) | zone ustunden yukseklik %+.1f",
                    opId, tostring(args[1]), who, v3(oi.lp), oi.dist, oi.dx, oi.dz, oi.above))
                M39.jev("outreq", {op = opId, who = who, name = tostring(args[1]), dist = math.floor(oi.dist * 10) / 10})
            end
        end
    end
end

-- ---------------------------------------------------------------- ARG ANLAMI: sonuctan geriye dogru arguman yorumu (move / mirror / clone / scale)
local function frames(args)
    local fr = {}
    for i = 1, math.min(args.n or #args, 8) do
        local v = args[i]
        if typeof(v) == "CFrame" then
            fr[#fr + 1] = {name = "a" .. i, cf = v}
            if zonePart then fr[#fr + 1] = {name = "zone*a" .. i, cf = zonePart.CFrame * v} end
        end
    end
    return fr
end
local function cfErr(a, b) return (a.Position - b.Position).Magnitude + angDiff(a, b) * 0.5 end
local function buildPred(d, fm)
    local A = fm[d.a]
    if not A then return nil end
    local B = d.b and fm[d.b]
    if d.b and not B then return nil end
    local k = d.k
    if k == "target" then return function() return A.cf end, false
    elseif k == "off" then return function(old) return old + A.cf.Position end, true
    elseif k == "mulL" then return function(old) return A.cf * old end, false
    elseif k == "mulR" then return function(old) return old * A.cf end, false
    elseif k == "mirror" then
        local n = A.cf[d.ax]
        return function(old) return CFrame.new(old.Position - 2 * ((old.Position - A.cf.Position):Dot(n)) * n) end, true
    elseif k == "group" then return function(old) return A.cf * (B.cf:Inverse() * old) end, false
    elseif k == "delta" then return function(old) return (A.cf * B.cf:Inverse()) * old end, false
    elseif k == "offd" then return function(old) return old + (A.cf.Position - B.cf.Position) end, true
    end
    return nil
end
local function descKey(d) return d.k .. ":" .. d.a .. (d.b and ("<-" .. d.b) or "") .. (d.ax and ("/" .. d.ax) or "") end
local function descName(d)
    local k = d.k
    if k == "target" then return "hedef CF = " .. d.a
    elseif k == "off" then return "oteleme: eski + " .. d.a .. ".konum"
    elseif k == "mulL" then return d.a .. " * eski"
    elseif k == "mulR" then return "eski * " .. d.a
    elseif k == "mirror" then return "YANSIMA duzlemi " .. d.a .. " normal " .. tostring(d.axn)
    elseif k == "group" then return "grup tasima: " .. d.a .. " <- referans " .. d.b
    elseif k == "delta" then return "delta (" .. d.a .. " * " .. d.b .. "^-1) * eski"
    elseif k == "offd" then return "oteleme: eski + (" .. d.a .. ".konum - " .. d.b .. ".konum)"
    end
    return k
end
local function testCF(prs, fr)
    local res, fm = {}, {}
    for _, f in ipairs(fr) do fm[f.name] = f end
    local function add(d)
        local fn, posOnly = buildPred(d, fm)
        if not fn then return end
        local e, n = 0, 0
        for i = 1, math.min(#prs, 4) do
            local ok, pred = pcall(fn, prs[i][1])
            if not ok or not pred then return end
            local err = posOnly and (pred.Position - prs[i][2].Position).Magnitude or cfErr(pred, prs[i][2])
            if err > e then e = err end
            n += 1
        end
        if n > 0 then res[#res + 1] = {name = descName(d), err = e, desc = d} end
    end
    for _, A in ipairs(fr) do
        add({k = "target", a = A.name}); add({k = "off", a = A.name}); add({k = "mulL", a = A.name}); add({k = "mulR", a = A.name})
        for _, ax in ipairs({{"Right", "RightVector"}, {"Up", "UpVector"}, {"Look", "LookVector"}}) do add({k = "mirror", a = A.name, ax = ax[2], axn = ax[1]}) end
        for _, B in ipairs(fr) do
            if B ~= A and ((string.sub(A.name, 1, 4) == "zone") == (string.sub(B.name, 1, 4) == "zone")) then
                add({k = "group", a = A.name, b = B.name}); add({k = "delta", a = A.name, b = B.name}); add({k = "offd", a = A.name, b = B.name})
            end
        end
    end
    table.sort(res, function(x, y) return x.err < y.err end)
    return res
end
local function testSize(prs, args)
    local res = {}
    local function add(name, fn)
        local e, n = 0, 0
        for i = 1, math.min(#prs, 4) do
            local ok, pred = pcall(fn, prs[i][1])
            if not ok or not pred then return end
            local err = (pred - prs[i][2]).Magnitude
            if err > e then e = err end
            n += 1
        end
        if n > 0 then res[#res + 1] = {name = name, err = e} end
    end
    for i = 1, math.min(args.n or #args, 8) do
        local v = args[i]
        if typeof(v) == "Vector3" then
            add("boyut = a" .. i, function() return v end)
            add("boyut = eski * a" .. i .. " (bilesen)", function(old) return Vector3.new(old.X * v.X, old.Y * v.Y, old.Z * v.Z) end)
            add("boyut = eski + a" .. i, function(old) return old + v end)
        elseif type(v) == "number" then
            add("boyut = eski * a" .. i, function(old) return old * v end)
            add("boyut = eski + a" .. i, function(old) return old + Vector3.new(v, v, v) end)
        end
    end
    table.sort(res, function(x, y) return x.err < y.err end)
    return res
end
local function bestTxt(res)
    local out = {}
    for i = 1, math.min(#res, 3) do
        if res[i].err < 0.15 then out[#out + 1] = string.format("%s (hata %.3f)", res[i].name, res[i].err) end
    end
    return out
end
local function analyzeArg(op)
    if not S.tracking then return end
    local moved, clones, sized = {}, {}, {}
    local actM, actN, nMoved = {}, {}, 0
    for i, s in ipairs(op.src) do
        local r = s.rec
        if r.alive and r.pp.Parent then
            local ncf, nsz = r.pp.CFrame, r.pp.Size
            actM[i] = ncf
            if (ncf.Position - s.cf.Position).Magnitude > 0.05 or angDiff(s.cf, ncf) > 0.02 then moved[#moved + 1] = {s.cf, ncf}; nMoved += 1 end
            if (nsz - s.size).Magnitude > 0.001 then sized[#sized + 1] = {s.size, nsz} end
        end
    end
    for i, nr in ipairs(op.newRecs) do
        local s = op.src[i]
        if s and nr.alive and nr.pp.Parent then clones[#clones + 1] = {s.cf, nr.pp.CFrame}; actN[i] = nr.pp.CFrame end
    end
    local fr = frames(op.args)
    local function checkPred(tag, actual, nMv)
        local p = preds[op.id .. "|" .. tag]
        if not p then return end
        local aOut, n, errSum, errN = 0, 0, 0, 0
        for i, cf in pairs(actual) do
            n += 1
            local oi = outInfo(cf.Position)
            if oi and oi.out then aOut += 1 end
            if p.pos[i] then errSum += (p.pos[i].Position - cf.Position).Magnitude; errN += 1 end
        end
        local ok = ((aOut > 0) == (p.nOut > 0)) and (errN == 0 or errSum / errN < 0.5)
        local why = ok and "DOGRU" or ((p.nOut > 0 and aOut == 0 and nMv == 0) and "YANLIS (tahmin disari; blok HAREKET ETMEDI: istek uygulanmadi/reddedildi olabilir)" or "YANLIS")
        local ps = predStat[p.key]
        if not ps then ps = {n = 0, ok = 0, bad = 0, rej = 0, err = 0, errN = 0, predOut = 0, actOut = 0}; predStat[p.key] = ps end
        ps.n += 1; if ok then ps.ok += 1 else ps.bad += 1 end
        if p.nOut > 0 and aOut == 0 and nMv == 0 then ps.rej += 1 end
        if p.nOut > 0 then ps.predOut += 1 end
        if aOut > 0 then ps.actOut += 1 end
        ps.err += errSum; ps.errN += errN
        LF("ARSADISI", string.format("TAHMIN KONTROL | %s %s | tahmin: %d/%d disarida | gercek: %d/%d disarida | ort. konum hatasi %.2f | %s", op.id, p.key, p.nOut, p.n, aOut, n, errN > 0 and errSum / errN or 0, why))
        M39.jev("tahmin", {op = op.id, key = p.key, pred_out = p.nOut, act_out = aOut, ok = ok})
    end
    local function report(kind, n, res, tag)
        local b = bestTxt(res)
        local sem = semantic[op.key]
        if not sem then sem = {}; semantic[op.key] = sem end
        local top = b[1] and (kind .. ": " .. res[1].name) or (kind .. ": ESLESME YOK")
        sem[top] = (sem[top] or 0) + 1
        LF("ARGANLAM", string.format("ARG ANLAMI | %s %s | %s %d blok | %s", op.id, op.key, kind, n,
            #b > 0 and table.concat(b, " ; ") or "ESLESME YOK (arguman bicimi bilinmiyor; OKUMA/ETKI satirlarina bak)"))
        M39.jev("argmap", {op = op.id, key = op.key, kind = kind, n = n, best = b[1] or "-"})
        if tag and res[1] and res[1].err < 0.15 and res[1].desc then
            local lk = op.key .. "|" .. tag
            local L1 = learned[lk]
            if not L1 then L1 = {}; learned[lk] = L1 end
            local dk = descKey(res[1].desc)
            local e = L1[dk]
            if not e then e = {n = 0, desc = res[1].desc, name = res[1].name}; L1[dk] = e end
            e.n += 1
        end
    end
    pcall(checkPred, "M", actM, nMoved)
    pcall(checkPred, "N", actN, 0)
    if #moved > 0 then report("TASIMA/DONDURME/YANSIMA", #moved, testCF(moved, fr), "M") end
    if #clones > 0 then report("YENI BLOK (klon/ayna)", #clones, testCF(clones, fr), "N") end
    if #sized > 0 then report("BOYUT", #sized, testSize(sized, op.args)) end
    if #moved == 0 and #clones == 0 and #sized == 0 then
        LF("ARGANLAM", string.format("ARG ANLAMI | %s %s | blok hareket/boyut degisimi veya yeni blok gozlenmedi (islem reddedilmis veya baska ozellik olabilir)", op.id, op.key))
    end
end
local function bestLearned(key, tag)
    local L1 = learned[key .. "|" .. tag]
    if not L1 then return nil end
    local best
    for _, e in pairs(L1) do if not best or e.n > best.n then best = e end end
    return best
end
function M.predictOp(op)
    local fm = {}
    for _, f in ipairs(frames(op.args)) do fm[f.name] = f end
    local any = false
    for _, tag in ipairs({"M", "N"}) do
        local b = bestLearned(op.key, tag)
        if b then
            local fn = buildPred(b.desc, fm)
            if fn then
                local nOut, maxd, n, pos = 0, -1e9, 0, {}
                for i, s in ipairs(op.src) do
                    local ok, pcf = pcall(fn, s.cf)
                    if ok and pcf then
                        n += 1; pos[i] = pcf
                        local oi = outInfo(pcf.Position)
                        if oi and oi.out then nOut += 1 end
                        if oi and oi.dist > maxd then maxd = oi.dist end
                    end
                end
                preds[op.id .. "|" .. tag] = {key = op.key, tag = tag, desc = b.name, conf = b.n, n = n, nOut = nOut, pos = pos}
                any = true
                LF("ARSADISI", string.format("TAHMIN | %s %s | %s | ogrenilmis yorum \"%s\" (%d kez dogrulandi) | istek GITMEDEN once tahmin: %d blogun %d'i ARSA DISINA gidecek (en uzak +%.1f)",
                    op.id, op.key, tag == "M" and "tasima" or "yeni blok", b.name, b.n, n, nOut, math.max(maxd, 0)))
            end
        end
    end
    if not any then LF("ARSADISI", string.format("TAHMIN YOK | %s %s | bu istek turu icin henuz ogrenilmis arguman yorumu yok (birkac ornek sonra tahmin baslar)", op.id, op.key)) end
end
function M.predLines()
    local out = {"===== ARSA DISI TAHMIN DOGRULUGU (v4.6) =====", "istek sunucuya gitmeden once ogrenilmis arguman yorumuyla tahmin; sonra gercek sonuc ile karsilastirilir", ""}
    local keys = {}
    for k in pairs(predStat) do keys[#keys + 1] = k end
    table.sort(keys)
    for _, k in ipairs(keys) do
        local p = predStat[k]
        out[#out + 1] = string.format("  %-44s tahmin %d | dogru %d (%%%.0f) | yanlis %d (hareket etmedi: %d) | tahmin disari %d, gercek disari %d | ort konum hatasi %.2f", k, p.n, p.ok, p.n > 0 and p.ok * 100 / p.n or 0, p.bad, p.rej, p.predOut, p.actOut, p.errN > 0 and p.err / p.errN or 0)
    end
    if #keys == 0 then out[#out + 1] = "  (henuz karsilastirma yok; once ayni turden birkac islem yapilmali)" end
    out[#out + 1] = ""
    out[#out + 1] = "--- OGRENILEN ARGUMAN YORUMLARI ---"
    local lk = {}
    for k in pairs(learned) do lk[#lk + 1] = k end
    table.sort(lk)
    for _, k in ipairs(lk) do
        for _, e in pairs(learned[k]) do out[#out + 1] = string.format("  %s | %s | %d dogrulama", k, e.name, e.n) end
    end
    return out
end
function M.onOp(full, args, now_, who)
    if not S.tracking or string.find(full, "BuildingTool", 1, true) then return end
    local now = os.clock()
    if now - lastOpT < 0.5 then return end
    local list = recsFromArgs(args)
    if #list == 0 then return end
    lastOpT = now
    local op = {id = curOp and curOp.id or "?", key = reqKey4(full, args), args = args, t = now, src = {}, newRecs = {}}
    for i, r in ipairs(list) do
        if i <= 6 and r.pp.Parent then op.src[#op.src + 1] = {rec = r, cf = r.pp.CFrame, size = r.pp.Size} end
    end
    curArg = op
    pcall(M.predictOp, op)
    task.delay(1.8, function() pcall(analyzeArg, op) end)
end

-- ---------------------------------------------------------------- 1 SANIYELIK TARAMA: durum serisi + ic ice + harita + arsa disi
local ovParams, mapParams = OverlapParams.new(), OverlapParams.new()
ovParams.FilterType = Enum.RaycastFilterType.Include; ovParams.MaxParts = 80
mapParams.FilterType = Enum.RaycastFilterType.Exclude; mapParams.MaxParts = 8
local function refreshParams()
    ovParams.FilterDescendantsInstances = {S.plot}
    local ex = {}
    if blocksRoot then ex[#ex + 1] = blocksRoot elseif S.plot then ex[#ex + 1] = S.plot end
    for _, p in ipairs(Players:GetPlayers()) do if p.Character then ex[#ex + 1] = p.Character end end
    mapParams.FilterDescendantsInstances = ex
end
local function ovClass(pa, pb)
    local ca, cb, aa, ab = pa.CanCollide, pb.CanCollide, pa.Anchored, pb.Anchored
    if not (ca and cb) then return (ca or cb) and "GECIS: biri CanCollide=false" or "GECIS: ikisi de CanCollide=false" end
    if aa and ab then return "STATIK IC ICE (ikisi anchor, fizik itmez)" end
    if aa or ab then return "ANCHOR-SERBEST (fizik itme/titreme riski)" end
    return "SERBEST-SERBEST (fizik ayiriyor)"
end
local function partsOf(rec, now)
    local v = rec.v4
    if not v.parts or now - v.partsT > 20 then
        local t = {rec.pp}
        if rec.model:IsA("BasePart") and rec.model ~= rec.pp then t[#t + 1] = rec.model end
        for _, d in ipairs(rec.model:GetDescendants()) do if d:IsA("BasePart") and d ~= rec.pp and #t < 6 then t[#t + 1] = d end end
        v.parts, v.partsT = t, now
    end
    return v.parts
end
local function outEvent(txt, jt)
    LF("ARSADISI", txt)
    seriesAdd(olS, string.format("[%s +%.3f] %s", wall(), relS(), txt))
    if jt then M39.jev("outside", jt) end
end
local function handleOutside(rec, oi, now)
    local v = rec.v4
    if not oi then return end
    local pp = rec.pp
    if oi.out and not v.out then
        v.out = true; v.outSince = now; v.enters += 1; v.maxOut = oi.dist
        local cause, who = "istek yok", "-"
        local rr = M39.recent()
        for i = #rr, 1, -1 do
            local q = rr[i]
            if now - q.t < 3 then cause = q.op .. " " .. q.key; who = q.who; break end
        end
        local tgt = "-"
        local rq = rec.req39
        if rq and rq.cf then
            local to = outInfo(rq.cf.Position)
            tgt = to and string.format("yerlestirme istegi hedefi %s (%s)", v3(to.lp), to.out and string.format("ARSA DISI +%.1f", to.dist) or "arsa ici") or "?"
        end
        local spd = 0
        pcall(function() spd = pp.AssemblyLinearVelocity.Magnitude end)
        v.firstOutCause = cause
        outEvent(string.format("GIRDI | %s %s | yas %.1fs | zone-yerel %s | disari x %+.1f z %+.1f (%.1f stud) | zone ustunden %+.1f | dunya %s | sebep(son 3sn istek) %s [%s] | %s | hiz %.1f | anchor=%s collide=%s saydam=%.2f | giris #%d",
            rec.name, rec.id, now - rec.born, v3(oi.lp), oi.dx, oi.dz, oi.dist, oi.above, v3(pp.Position), cause, who, tgt, spd,
            tostring(pp.Anchored), tostring(pp.CanCollide), pp.Transparency, v.enters),
            {id = rec.id, kind = "gir", dist = math.floor(oi.dist * 10) / 10, cause = cause, age = math.floor((now - rec.born) * 10) / 10, speed = math.floor(spd * 10) / 10, anchor = pp.Anchored})
    elseif oi.out then
        if oi.dist > v.maxOut then v.maxOut = oi.dist end
    elseif v.out then
        v.out = false
        outEvent(string.format("DONDU (arsa icine) | %s %s | disarida %.1fs | en uzak %.1f stud | konum %s | anchor=%s", rec.name, rec.id, now - v.outSince, v.maxOut, v3(oi.lp), tostring(pp.Anchored)),
            {id = rec.id, kind = "don", dur = math.floor((now - v.outSince) * 10) / 10, max = math.floor(v.maxOut * 10) / 10})
    end
end
local function scanState(rec, now, oi)
    local pp = rec.pp
    local v = rec.v4
    local age = now - rec.born
    local own = rec.n39 and rec.n39.own or "?"
    local rid = rec.n39 and rec.n39.rid or "?"
    local spd = 0
    pcall(function() spd = pp.AssemblyLinearVelocity.Magnitude end)
    local key = table.concat({tostring(pp.Anchored), tostring(pp.CanCollide), tostring(pp.CanTouch), tostring(pp.CanQuery), string.format("%.2f", pp.Transparency),
        tostring(pp.CollisionGroup), tostring(pp.Massless), tostring(own), tostring(rid), spd > 0.5 and "mv" or "st", (oi and oi.out) and "out" or "in", v.mapKey or ""}, "|")
    if key ~= v.key or age < CFG.ST_FULL_AGE or now - v.lastRow >= 10 then
        v.key, v.lastRow = key, now
        seriesAdd(stS, string.format("%s,%.1f,%s,%s,%.1f,%s,%s,%s,%s,%.2f,%s,%s,%s,%s,%.1f,%s,%s,%s,%s", wall(), relS(), rec.id, cs(rec.name), age,
            tostring(pp.Anchored), tostring(pp.CanCollide), tostring(pp.CanTouch), tostring(pp.CanQuery), pp.Transparency, cs(pp.CollisionGroup), tostring(pp.Massless),
            tostring(own), tostring(rid), spd, v3(pp.Position):gsub("/", ";"), oi and v3(oi.lp):gsub("/", ";") or "-", oi and string.format("%.1f", oi.dist) or "-", cs(v.mapKey or "-")))
    end
end
local function scanOv(rec, now)
    local best = {}
    for _, part in ipairs(partsOf(rec, now)) do
        if part.Parent then
            local found = workspace:GetPartBoundsInBox(part.CFrame, part.Size + Vector3.new(0.4, 0.4, 0.4), ovParams)
            for _, q in ipairs(found) do
                local o = Reg.partMap[q]
                if o and o ~= rec and rec.id < o.id then
                    local d = obbDepth(part.CFrame, part.Size, q.CFrame, q.Size)
                    if d > 0.05 and (not best[o] or d > best[o].depth) then best[o] = {depth = d, pa = part, pb = q} end
                end
            end
        end
    end
    for o, b in pairs(best) do
        local k = rec.id .. "~" .. o.id
        local cls = ovClass(b.pa, b.pb)
        local p = ovPairs[k]
        local isNew = false
        if not p then
            isNew = true
            p = {a = rec, b = o, t0 = now, maxD = b.depth, cls = cls, last = -1e9, d = b.depth}
            ovPairs[k] = p
            iceCls[cls] = (iceCls[cls] or 0) + 1; iceN += 1
            L("ICICE", string.format("YENI | %s %s <-> %s %s | derinlik %.2f | %s | anchor %s/%s collide %s/%s | yas %.1fs/%.1fs",
                rec.name, rec.id, o.name, o.id, b.depth, cls, tostring(b.pa.Anchored), tostring(b.pb.Anchored), tostring(b.pa.CanCollide), tostring(b.pb.CanCollide),
                now - rec.born, now - o.born))
            M39.jev("ice", {a = rec.id, b = o.id, kind = "yeni", depth = math.floor(b.depth * 100) / 100, cls = cls})
        elseif cls ~= p.cls then
            L("ICICE", string.format("SINIF DEGISTI | %s %s <-> %s %s | %s -> %s | derinlik %.2f", rec.name, rec.id, o.name, o.id, p.cls, cls, b.depth))
            p.cls = cls; isNew = true
        end
        p.cyc = cycleNo; p.d = b.depth
        if b.depth > p.maxD then p.maxD = b.depth end
        if isNew or now - p.last >= 5 or CFG.FX_FULL then
            p.last = now
            seriesAdd(icS, string.format("%s,%.1f,%s,%s,%s,%.2f,%s,%s,%s,%s,%s", wall(), relS(), isNew and "yeni/degisti" or "suruyor", rec.id, o.id, b.depth, cs(cls),
                tostring(b.pa.Anchored), tostring(b.pb.Anchored), tostring(b.pa.CanCollide), tostring(b.pb.CanCollide)))
        end
    end
end
local function scanMap(rec, now)
    local v, pp = rec.v4, rec.pp
    local sz = Vector3.new(math.max(pp.Size.X - 0.2, 0.05), math.max(pp.Size.Y - 0.2, 0.05), math.max(pp.Size.Z - 0.2, 0.05))
    local found = workspace:GetPartBoundsInBox(pp.CFrame, sz, mapParams)
    local names = {}
    for _, q in ipairs(found) do
        if q.CanCollide and #names < 3 and obbDepth(pp.CFrame, pp.Size, q.CFrame, q.Size) > 0.1 then names[#names + 1] = q.Name end
    end
    local key = table.concat(names, "+")
    if key ~= (v.mapKey or "") then
        L("ICICE", string.format("%s | %s %s | harita nesneleri: %s | konum %s | anchor=%s collide=%s", key ~= "" and "HARITAYA GIRDI/GOMULU" or "HARITADAN CIKTI",
            rec.name, rec.id, key ~= "" and key or (v.mapKey or ""), v3(pp.Position), tostring(pp.Anchored), tostring(pp.CanCollide)))
        M39.jev("harita", {id = rec.id, set = key})
        v.mapKey = key
        v.lastMap = key
    end
end
local function scanRec(rec, now)
    if not rec.v4 then rec.v4 = {key = "", lastRow = -1e9, out = false, enters = 0, maxOut = 0, partsT = -1e9, mapKey = ""} end
    local pp = rec.pp
    if not finiteV(pp.Position) or not finiteV(pp.Size) or string.find(rec.name, "^_Seed") then return end
    local oi = outInfo(pp.Position)
    handleOutside(rec, oi, now)
    pcall(scanMap, rec, now)
    scanState(rec, now, oi)
    scanOv(rec, now)
end
local function endCycle()
    local now = os.clock()
    for k, p in pairs(ovPairs) do
        if p.cyc ~= cycleNo then
            ovPairs[k] = nil
            local why = (not p.a.alive or not p.b.alive) and "blok silindi" or "ayrildilar/duzeldi"
            L("ICICE", string.format("BITTI | %s %s <-> %s %s | sure %.1fs | en derin %.2f | sebep %s | sinif %s", p.a.name, p.a.id, p.b.name, p.b.id, now - p.t0, p.maxD, why, p.cls))
            M39.jev("ice", {a = p.a.id, b = p.b.id, kind = "bitti", dur = math.floor((now - p.t0) * 10) / 10, max = math.floor(p.maxD * 100) / 100, why = why})
            seriesAdd(icS, string.format("%s,%.1f,bitti,%s,%s,%.2f,%s,,,,", wall(), relS(), p.a.id, p.b.id, p.maxD, cs(why)))
        end
    end
end
function M.scanLoop(run)
    while S.tracking and S.runId == run do
        local t0 = os.clock()
        if S.plot and zonePart then
            cycleNo += 1
            refreshParams()
            local list = {}
            for _, rec in ipairs(Reg.live) do if rec.alive and rec.pp and rec.pp.Parent then list[#list + 1] = rec end end
            for i, rec in ipairs(list) do
                if not (S.tracking and S.runId == run) then return end
                if rec.alive and rec.pp.Parent then pcall(scanRec, rec, os.clock()) end
                if i % 12 == 0 then task.wait() end
            end
            pcall(endCycle)
        end
        local rest = 1 - (os.clock() - t0)
        task.wait(rest > 0.05 and rest or 0.05)
    end
end

-- anchor / collision degistigi ANDA nelerin icinde oldugu
local function overlapsNow(rec)
    local txt = {}
    refreshParams()
    for _, part in ipairs({rec.pp}) do
        local found = workspace:GetPartBoundsInBox(part.CFrame, part.Size + Vector3.new(0.4, 0.4, 0.4), ovParams)
        for _, q in ipairs(found) do
            local o = Reg.partMap[q]
            if o and o ~= rec then
                local d = obbDepth(part.CFrame, part.Size, q.CFrame, q.Size)
                if d > 0.05 and #txt < 6 then txt[#txt + 1] = string.format("%s %s(%.2f %s)", o.name, o.id, d, q.Anchored and "anchor" or "serbest") end
            end
        end
    end
    return #txt > 0 and table.concat(txt, ", ") or "hicbiri"
end
local function hookAnchor(rec)
    local pp = rec.pp
    for _, prop in ipairs({"Anchored", "CanCollide"}) do
        bind("plot", pp:GetPropertyChangedSignal(prop):Connect(function()
            if not S.tracking or not rec.alive then return end
            local okT, txt = pcall(overlapsNow, rec)
            L("ICICE", string.format("%s DEGISTI ANINDA TEMAS | %s %s | %s=%s | icinde oldugu bloklar: %s | harita: %s | yas %.2fs", string.upper(prop), rec.name, rec.id, prop,
                tostring(pp[prop]), okT and txt or "?", rec.v4 and rec.v4.mapKey ~= "" and rec.v4.mapKey or "-", os.clock() - rec.born))
        end))
    end
end

-- ---------------------------------------------------------------- 1 SANIYELIK EFEKT SERISI
function M.fxLoop(run)
    local tick = 0
    if CFG.FX_FULL and not appendfile then CFG.FX_FULL = false; LF("SISTEM", "appendfile yok: efekt serisi degisimde + 5sn'de bir yazilacak (her saniye modu kapatildi)") end
    while S.tracking and S.runId == run do
        tick += 1
        local n = 0
        for _, rec in ipairs(Reg.fxRecs) do
            if rec.alive and rec.pp and rec.pp.Parent then
                for _, d in ipairs(rec.fx) do
                    if d.Parent and n < 400 then
                        n += 1
                        local ok, desc = pcall(fxDesc, d, true)
                        if ok then
                            local st = fxLast[d]
                            if not st then st = {}; fxLast[d] = st end
                            if CFG.FX_FULL or desc ~= st.desc or tick % 5 == 0 then
                                st.desc = desc
                                local host = d.Parent
                                if host and host:IsA("Attachment") then host = host.Parent end
                                local label = "-"
                                if not st.label and rec.mech and host and host:IsA("BasePart") then
                                    local okI, info = pcall(V35.analyzeServoParts, rec)
                                    if okI and info and info.partLabel then st.label = info.partLabel[host] or "-" end
                                end
                                local hp = (host and host:IsA("BasePart")) and host or nil
                                seriesAdd(fxS, string.format("%s,%.1f,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s", wall(), relS(), rec.id, cs(rec.name), cs(host and host.Name or "?"), st.label or label,
                                    d.ClassName, cs(d.Name), hp and tostring(hp.Anchored) or "?", hp and tostring(hp.CanCollide) or "?", hp and string.format("%.2f", hp.Transparency) or "?", cs(desc)))
                            end
                        end
                    end
                end
            end
        end
        task.wait(1)
    end
end
function M.flushLoop(run)
    while S.tracking and S.runId == run do
        task.wait(10)
        seriesFlush(fxS); seriesFlush(stS); seriesFlush(icS); seriesFlush(olS)
    end
end

-- ---------------------------------------------------------------- baglama: olusma / silinme baglami
local _we4 = HK.winEvent
HK.winEvent = function(kind, rec, detail)
    _we4(kind, rec, detail)
    pcall(function()
        if not S.tracking then return end
        if kind == "KONDU" then
            if curArg and os.clock() - curArg.t < 2 and #curArg.newRecs < 6 then curArg.newRecs[#curArg.newRecs + 1] = rec end
            hookAnchor(rec)
        elseif kind == "SILINDI" then
            local ov = {}
            for _, p in pairs(ovPairs) do
                if p.a == rec or p.b == rec then
                    local o = (p.a == rec) and p.b or p.a
                    ov[#ov + 1] = string.format("%s %s (derinlik %.2f, %s)", o.name, o.id, p.d, p.cls)
                end
            end
            local v = rec.v4 or {}
            LF("SILME", string.format("SON TEMAS DURUMU | %s %s%s | ic ice: %s | harita: %s | arsa disi: %s | giris sayisi %s | anchor=%s collide=%s",
                rec.name, rec.id, rec.mech and " [MEKANIZMA]" or "", #ov > 0 and table.concat(ov, "; ") or "yok", (v.mapKey and v.mapKey ~= "") and v.mapKey or "yok",
                v.out and string.format("EVET (en uzak %.1f)", v.maxOut or 0) or "hayir", tostring(v.enters or 0), tostring(rec.snap and rec.snap.anch), tostring(rec.snap and rec.snap.coll)))
        end
    end)
end
local _wo4 = HK.winOpen
HK.winOpen = function(full, args, now_, who) _wo4(full, args, now_, who); pcall(M.onOp, full, args, now_, who) end
local _raw4 = HK.rawEmit
HK.rawEmit = function(method, src, args, who, full, opId)
    pcall(M.onRaw4, method, src, args, who, full, opId)
    return _raw4(method, src, args, who, full, opId)
end

-- ---------------------------------------------------------------- RAPORLAR
local function zoneLines()
    local out = {"===== ARSA VE HARITA (v4.0) ====="}
    if not zonePart then out[#out + 1] = "(zone bulunamadi)"; return out end
    out[#out + 1] = string.format("zone %s | konum %s | boyut %s | rot %s | arsa siniri: zone XZ + 1 stud pay", zonePart.Name, v3(zonePart.Position), v3(zonePart.Size), rotDeg(zonePart.CFrame))
    local mn, mx
    for _, rec in ipairs(Reg.all) do
        if rec.alive and rec.pp and rec.pp.Parent and finiteV(rec.pp.Position) and not string.find(rec.name, "^_Seed") then
            local lp = toLocal(rec.pp.Position)
            if lp then
                mn = mn and vmin(mn, lp) or lp; mx = mx and vmax(mx, lp) or lp
            end
        end
    end
    if mn then out[#out + 1] = string.format("canli bloklarin zone-yerel kapsami %s .. %s (zone yarim boyut X %.1f Z %.1f)", v3(mn), v3(mx), zonePart.Size.X / 2, zonePart.Size.Z / 2) end
    return out
end
local function outBlockLines()
    local out = {"===== ARSA DISINA CIKAN / OLUSAN BLOKLAR (v4.0) =====", "(yalnizca kendi bloklarin)", ""}
    local n = 0
    for _, rec in ipairs(Reg.all) do
        local v = rec.v4
        if v and v.enters > 0 then
            n += 1
            out[#out + 1] = string.format("%s %s | %s | yas/omur %.1fs | arsa disina giris %d | en uzak %.1f stud | su an %s | ilk sebep %s | anchor=%s collide=%s", rec.id, rec.name,
                rec.alive and "AKTIF" or "SILINDI", ((rec.alive and os.clock()) or rec.died or os.clock()) - rec.born, v.enters, v.maxOut, v.out and "DISARIDA" or "icerde",
                tostring(v.firstOutCause), tostring(rec.snap and rec.snap.anch), tostring(rec.snap and rec.snap.coll))
        end
    end
    if n == 0 then out[#out + 1] = "(arsa disina cikan blok yok)" end
    return out
end
local function outReqLines()
    local out = {"===== ISTEK HEDEFI: ARSA ICI / DISI ve SONUC (v4.0) =====", "BuildingTool yerlestirme istekleri; sonuc = TamIzle'nin gozledigi istemci tarafi sonuc (sunucu karari degil)", ""}
    local stats = {}
    local byOp = {}
    for _, r in ipairs(M39.reqs()) do byOp[r.op] = r end
    for op, t in pairs(reqTgt) do
        local r = byOp[op]
        local st = r and r.state or "kayit disi"
        local k = t.who .. " | " .. (t.out and "HEDEF ARSA DISI" or "hedef arsa ici")
        local s = stats[k]
        if not s then s = {n = 0}; stats[k] = s end
        s.n += 1; s[st] = (s[st] or 0) + 1
        if t.out then out[#out + 1] = string.format("%s | %s | kaynak %s | zone-yerel %s | disari %.1f | sonuc %s%s", op, t.name, t.who, v3(t.lp), t.dist, st,
            (r and r.rec) and (" | blok " .. r.rec.id) or "") end
    end
    out[#out + 1] = ""
    out[#out + 1] = "--- kaynaga ve hedef konumuna gore sonuc dagilimi ---"
    local keys = {}
    for k in pairs(stats) do keys[#keys + 1] = k end
    table.sort(keys)
    for _, k in ipairs(keys) do
        local s = stats[k]
        local p = {}
        for st, c in pairs(s) do if st ~= "n" then p[#p + 1] = st .. "=" .. c end end
        table.sort(p)
        out[#out + 1] = string.format("  %-48s istek %d | %s", k, s.n, table.concat(p, ", "))
    end
    return out
end
local function argLines()
    local out = {"===== ARG ANLAMI TABLOSU (v4.0) =====", "her islem turu icin: sonuc, hangi arguman yorumuyla en iyi eslesti (hipotez testi; hata < 0.15 stud)", ""}
    local keys = {}
    for k in pairs(semantic) do keys[#keys + 1] = k end
    table.sort(keys)
    for _, k in ipairs(keys) do
        out[#out + 1] = "=== " .. k
        local t = {}
        for name, c in pairs(semantic[k]) do t[#t + 1] = {name, c} end
        table.sort(t, function(a, b) return a[2] > b[2] end)
        for _, e in ipairs(t) do out[#out + 1] = string.format("  %3d x %s", e[2], e[1]) end
    end
    if #keys == 0 then out[#out + 1] = "(henuz islem gozlenmedi)" end
    for _, l in ipairs(M.predLines()) do out[#out + 1] = l end
    return out
end
local function stackLines()
    local out = {"===== ISTEK CAGRI YIGINI ORNEKLERI (v4.0) =====", "her (istek turu, kaynak) icin ilk cagrinin traceback'i; hangi script/fonksiyon cagirdi", ""}
    for _, s in ipairs(stackList) do
        out[#out + 1] = string.format("=== %s | kaynak %s | %s(%s)", s.key, s.who, s.method, s.src)
        out[#out + 1] = s.tb
        out[#out + 1] = ""
    end
    return out
end
M.argLines, M.zoneLines, M.outBlockLines, M.outReqLines = argLines, zoneLines, outBlockLines, outReqLines
M.overlapsNow = overlapsNow
function M.fxTail()
    local out = {"EFEKT ZAMAN SERISI | satir " .. fxS.n .. " | dosya " .. CFG.OUT_FXS}
    local b = fxS.buf
    for i = math.max(1, #b - 19), #b do out[#out + 1] = b[i] end
    return out
end
function M.iceLines()
    local out = {"IC ICE / TEMAS (canli) | aktif cift " .. (function() local c = 0; for _ in pairs(ovPairs) do c += 1 end; return c end)()}
    for _, p in pairs(ovPairs) do
        out[#out + 1] = string.format("  %s %s <-> %s %s | derinlik %.2f (en derin %.2f) | %s | sure %.1fs", p.a.name, p.a.id, p.b.name, p.b.id, p.d, p.maxD, p.cls, os.clock() - p.t0)
        if #out > 60 then break end
    end
    return out
end

function M.reset() fresh() end
function M.start(run)
    pcall(function()
        if getactors then
            local ok, a = pcall(getactors)
            if ok and type(a) == "table" and #a > 0 then LF("SISTEM", "UYARI: " .. #a .. " actor var (Parallel Luau); actor icinden cikan remote cagrilari bu kancada gorunmeyebilir") end
        end
    end)
    LF("SISTEM", "v4.0 modulu aktif | klasor " .. (useDir and DIRN or "(klasor acilamadi, ana dizin)") .. " | efekt serisi her saniye=" .. tostring(CFG.FX_FULL) .. " | appendfile=" .. tostring(appendfile ~= nil))
    task.spawn(M.scanLoop, run)
    task.spawn(M.fxLoop, run)
    task.spawn(M.flushLoop, run)
end

-- ---------------------------------------------------------------- TEK SCRIPT ANALIZ (python gerekmez): rapor + istek tablosu + birlesik zaman cizgisi
CFG.PLACER_LOG = "placer_log.txt"   -- Placer'in workspace'e yazdigi log (istege bagli); satirlar "[HH:MM:SS.mmm ..." ile baslamali
CFG.OUT_ANALIZ = DIRN .. "analiz_raporu_v4.txt"
CFG.OUT_TABLO = DIRN .. "istek_tablosu_v4.csv"
CFG.OUT_BIRLESIK = DIRN .. "birlesik_zaman_cizgisi_v4.txt"
local function mean2(t) if #t == 0 then return 0 end local s2 = 0; for _, v in ipairs(t) do s2 += v end; return s2 / #t end
local function pct2(t, p)
    if #t == 0 then return 0 end
    local c = {}
    for i, v in ipairs(t) do c[i] = v end
    table.sort(c)
    return c[math.max(1, math.min(#c, math.ceil(#c * p)))]
end
local function pearson2(xs, ys)
    local n = #xs
    if n < 3 then return 0 end
    local mx, my = mean2(xs), mean2(ys)
    local sxy, sx, sy = 0, 0, 0
    for i = 1, n do sxy += (xs[i] - mx) * (ys[i] - my); sx += (xs[i] - mx) ^ 2; sy += (ys[i] - my) ^ 2 end
    if sx == 0 or sy == 0 then return 0 end
    return sxy / math.sqrt(sx * sy)
end
local function tlMs(rec, kind)
    if not rec or not rec.tl then return nil end
    for _, l in ipairs(rec.tl) do
        if string.find(l, kind, 1, true) then return tonumber(string.match(l, "^%+(%-?%d+)ms")) end
    end
    return nil
end
local function wallAt(t)
    local ok, ms = pcall(function() return DateTime.now().UnixTimestampMillis end)
    if not ok or not ms then ms = os.time() * 1000 end
    ms = ms - (os.clock() - t) * 1000
    return os.date("!%H:%M:%S", math.floor(ms / 1000)) .. string.format(".%03d", ms % 1000)
end
local function mergeTimeline()
    if not (readfile and isfile) then return 0, false end
    local lines = {}
    local function addFile(path, tag)
        if not isfile(path) then return false end
        local ok, txt = pcall(readfile, path)
        if not ok or type(txt) ~= "string" then return false end
        for ln in string.gmatch(txt, "[^\n]+") do
            local ts = string.match(ln, "^%[?(%d%d:%d%d:%d%d%.%d%d%d)")
            if ts and #lines < 250000 then lines[#lines + 1] = {ts, tag, ln} end
        end
        return true
    end
    addFile(CFG.OUT_LOG, "TamIzle")
    for i = 2, 30 do
        local pth = CFG.OUT_LOG:gsub("%.txt$", "_p" .. i .. ".txt")
        if not addFile(pth, "TamIzle") then break end
    end
    local hasP = addFile(CFG.PLACER_LOG, "Placer")
    table.sort(lines, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a[2] < b[2] end)
    local out = {}
    for _, e in ipairs(lines) do out[#out + 1] = string.format("[%s] %s", e[2], string.sub(e[3], 1, 320)) end
    writeOut(CFG.OUT_BIRLESIK, table.concat(out, "\n"))
    return #lines, hasP
end
function M.analyzeLines(writeFiles)
    local out = {"===== ANALIZ RAPORU (v4.0, tek script) =====", "saat " .. wall() .. " UTC", ""}
    for _, l in ipairs(M39.sessionLines()) do out[#out + 1] = l end
    out[#out + 1] = ""
    local rows = {"op,wall,kaynak,tur,ping_istek,sonuc,gecikme_ms,blok,omur_s,hedefe_varis_ms,anchor_ms,collide_kapanma_ms,hedef_arsa_disi,hedef_disari_stud"}
    local okP, badP, xs, ys, arr, anc, col, fails = {}, {}, {}, {}, {}, {}, {}, {}
    for _, r in ipairs(M39.reqs()) do
        local rec = r.rec
        local life = rec and (((rec.alive and os.clock()) or rec.died or os.clock()) - rec.born) or nil
        local a, b, c = tlMs(rec, "HEDEFE VARDI"), tlMs(rec, "ANCHORED"), tlMs(rec, "CANCOLLIDE")
        local tg = reqTgt[r.op]
        rows[#rows + 1] = string.format("%s,%s,%s,%s,%.0f,%s,%s,%s,%s,%s,%s,%s,%s,%s", r.op, wallAt(r.t), cs(r.who), cs(r.name), r.ping, cs(r.state),
            r.lat and string.format("%.0f", r.lat * 1000) or "", rec and rec.id or "", life and string.format("%.1f", life) or "", a or "", b or "", c or "",
            tg and tostring(tg.out) or "", tg and string.format("%.1f", tg.dist) or "")
        local good = (r.state == "blok geldi" or r.state == "gec geldi")
        if r.state ~= "bekliyor" then
            xs[#xs + 1] = r.ping; ys[#ys + 1] = good and 0 or 1
            if good then okP[#okP + 1] = r.ping else badP[#badP + 1] = r.ping end
        end
        if a then arr[#arr + 1] = a end
        if b then anc[#anc + 1] = b end
        if c then col[#col + 1] = c end
        if not good and r.state ~= "bekliyor" then fails[#fails + 1] = {r = r, life = life, a = a, tg = tg} end
    end
    out[#out + 1] = "--- BASARISIZ ISTEKLER (zaman asimi / sonradan silinen) ---"
    for i, f in ipairs(fails) do
        if i > 60 then out[#out + 1] = "  ... +" .. (#fails - 60) .. " satir daha (istek_tablosu_v4.csv)"; break end
        out[#out + 1] = string.format("  %s %s %s %s | ping %.0f | hedef %s | %s", wallAt(f.r.t), f.r.op, f.r.who, f.r.state, f.r.ping,
            f.tg and (f.tg.out and string.format("ARSA DISI +%.1f", f.tg.dist) or "arsa ici") or "?",
            f.r.rec and string.format("blok %s omur %s hedefe varis %s", f.r.rec.id, f.life and string.format("%.1fs", f.life) or "?", f.a and (f.a .. "ms") or "YOK") or "blok hic gelmedi")
    end
    if #fails == 0 then out[#out + 1] = "  (yok)" end
    out[#out + 1] = ""
    out[#out + 1] = "--- PING / ZAMANLAMA ---"
    out[#out + 1] = string.format("  istek pingi: basarili ort %.0f (n=%d) | basarisiz ort %.0f (n=%d) | ping-basarisizlik korelasyonu %.2f", mean2(okP), #okP, mean2(badP), #badP, pearson2(xs, ys))
    out[#out + 1] = string.format("  hedefe varis ms: ort %.0f p50 %.0f p90 %.0f (n=%d) | anchor ms ort %.0f (n=%d) | collision kapanma ms ort %.0f (n=%d)",
        mean2(arr), pct2(arr, 0.5), pct2(arr, 0.9), #arr, mean2(anc), #anc, mean2(col), #col)
    local env = M39.getEnv()
    out[#out + 1] = string.format("  ag: ping ort %.0f ms, sicrama %d, kare donmasi %d", env.pingN > 0 and env.pingSum / env.pingN or 0, env.spikes, env.freezes)
    out[#out + 1] = ""
    out[#out + 1] = "--- IC ICE / ANCHOR (tum oturum) ---"
    out[#out + 1] = "  yeni ic ice cift " .. iceN .. " | su an aktif " .. (function() local c = 0; for _ in pairs(ovPairs) do c += 1 end; return c end)()
    for cls, n in pairs(iceCls) do out[#out + 1] = "    " .. cls .. ": " .. n end
    out[#out + 1] = ""
    out[#out + 1] = "--- SILINEN MEKANIZMALAR ---"
    local nm = 0
    for _, rec in ipairs(Reg.all) do
        if rec.mech and not rec.alive then
            nm += 1
            local v = rec.v4 or {}
            out[#out + 1] = string.format("  %s %s | omur %.1fs | istek durumu %s | arsa disi giris %d | harita %s", rec.name, rec.id, (rec.died or os.clock()) - rec.born,
                rec.req39 and rec.req39.state or "istek-eslesmesi-yok", v.enters or 0, (v.mapKey and v.mapKey ~= "") and v.mapKey or "-")
        end
    end
    if nm == 0 then out[#out + 1] = "  (yok)" end
    out[#out + 1] = ""
    for _, l in ipairs(outReqLines()) do out[#out + 1] = l end
    out[#out + 1] = ""
    for _, l in ipairs(outBlockLines()) do out[#out + 1] = l end
    out[#out + 1] = ""
    for _, l in ipairs(argLines()) do out[#out + 1] = l end
    if writeFiles then
        writeOut(CFG.OUT_TABLO, table.concat(rows, "\n"))
        local n, hasP = mergeTimeline()
        out[#out + 1] = ""
        out[#out + 1] = string.format("birlesik zaman cizgisi: %d satir | Placer logu %s (%s)", n, hasP and "bulundu" or "BULUNAMADI", CFG.PLACER_LOG)
        writeOut(CFG.OUT_ANALIZ, table.concat(out, "\n"))
    end
    return out
end

local _bs4 = buildSummary
buildSummary = function()
    local out = _bs4()
    for _, l in ipairs(argLines()) do out[#out + 1] = l end
    for _, l in ipairs(outReqLines()) do out[#out + 1] = l end
    return out
end
local _ex4 = exportAll
exportAll = function()
    _ex4()
    seriesFlush(fxS); seriesFlush(stS); seriesFlush(icS); seriesFlush(olS)
    writeOut(CFG.OUT_ARGM, table.concat(argLines(), "\n"))
    writeOut(CFG.OUT_STACK, table.concat(stackLines(), "\n"))
    writeOut(CFG.OUT_OUTBLK, table.concat(outBlockLines(), "\n"))
    writeOut(CFG.OUT_OUTREQ, table.concat(outReqLines(), "\n"))
    writeOut(CFG.OUT_OUTMAP, table.concat(zoneLines(), "\n"))
    pcall(M.analyzeLines, true)
end
return M
end)()
end)
if not okM then
    HK.V4 = setmetatable({}, {__index = function() return function() return {} end end})
    pcall(warn, "[TamIzle] V4 modulu yuklenemedi (arayuz yine acilir): " .. tostring(errM))
    pcall(function() StarterGui:SetCore("SendNotification", {Title = "TamIzle", Text = "V4 hata: " .. tostring(errM):sub(1, 120), Duration = 12}) end)
end end
-- ===================================================================== v4.0 MODULU SONU

-- ===================================================================== v4.1 MODULU: COLLISION IZLEYICI (tum bloklar, tum parcalar)
-- CanCollide / CanTouch / CanQuery / Anchored degisimini OLAY tabanli yakalar (ms duzeyinde), kapali kalma surelerini (gecis penceresi) olcer,
-- baslangictaki mevcut bloklari da kapsar, kacirilan degisimleri 2sn'lik supurme ile yakalar. Sadece gozlem.
HK.V41 = setmetatable({}, {__index = function() return function() return {} end end})
do local okM, errM = pcall(function()
HK.V41 = (function()
local M39, M4 = HK.V39, HK.V4
local M = {}
local DIR41 = string.match(CFG.OUT_LOG, "^(.*/)") or ""
CFG.OUT_COLCSV = DIR41 .. "collision_olaylar_v41.csv"
CFG.OUT_COLREP = DIR41 .. "collision_rapor_v41.txt"
local PROPS = {"CanCollide", "CanTouch", "CanQuery", "Anchored", "Massless", "Transparency", "CollisionGroup", "Material", "Color", "Size", "Reflectance", "CastShadow", "Locked", "CustomPhysicalProperties"}
local pst, hookedRec, stats, closed, rows, dirty, census, longFlag, evlog
local function fresh()
    evlog = {}
    pst = setmetatable({}, {__mode = "k"})
    hookedRec = setmetatable({}, {__mode = "k"})
    stats, closed, rows, dirty, census, longFlag = {}, {}, {}, false, false, setmetatable({}, {__mode = "k"})
end
fresh()
local function wall() return M39.wallStr() end
local function cs(x) return (tostring(x):gsub("[,\r\n]", ";")) end
local function labelOf(rec, part)
    if part == rec.pp then return "PPart" end
    if rec.mech then
        local ok, info = pcall(V35.analyzeServoParts, rec)
        if ok and info and info.partLabel and info.partLabel[part] then return info.partLabel[part] .. ":" .. part.Name end
    end
    return part.Name
end
local function addStat(name, dur)
    local s = stats[name]
    if not s then s = {n = 0, sum = 0, max = 0, durs = {}}; stats[name] = s end
    s.n += 1; s.sum += dur
    if dur > s.max then s.max = dur end
    if #s.durs < 300 then s.durs[#s.durs + 1] = dur end
end
local function ctxOf(now)
    if curOp and now - curOp.t < 3 then
        local r = tostring(curOp.remote or ""):match("([^.]+%.[^.]+)$") or "?"
        return string.format("%s %s (%.0fms once)", curOp.id, r, (now - curOp.t) * 1000)
    end
    return "son 3sn'de istek yok"
end
local function fmtv(prop, v)
    local t = typeof(v)
    if t == "Color3" then return "RGB(" .. rgb(v) .. ")" end
    if t == "Vector3" then return string.format("%.3f/%.3f/%.3f", v.X, v.Y, v.Z) end
    if t == "number" then return string.format("%.3f", v) end
    if t == "EnumItem" then return v.Name end
    return tostring(v)
end
local function snapPart(part)
    local ok, mass = pcall(function() return part.Mass end)
    local own = "?"
    if isnetworkowner then local o2, r = pcall(isnetworkowner, part); if o2 then own = tostring(r) end end
    return string.format("anchor=%s collide=%s touch=%s query=%s massless=%s saydam=%.2f cgrup=%s mat=%s boyut=%s kutle=%s ag=%s",
        tostring(part.Anchored), tostring(part.CanCollide), tostring(part.CanTouch), tostring(part.CanQuery), tostring(part.Massless), part.Transparency,
        tostring(part.CollisionGroup), part.Material.Name, fmtv("Size", part.Size), ok and string.format("%.3f", mass) or "?", own)
end
local function onChange(rec, part, st, prop, note)
    if not S.tracking then return end
    local now = os.clock()
    local ok, v = pcall(function() return part[prop] end)
    if not ok or v == st.v[prop] then return end
    local old, prevDur = st.v[prop], now - st.since[prop]
    st.v[prop], st.since[prop] = v, now
    local age = now - rec.born
    local extra = ""
    if prop == "CanCollide" then
        if v == false then
            st.offAt = now
        elseif st.offAt then
            local w = now - st.offAt
            st.offAt = nil
            addStat(rec.name, w)
            closed[#closed + 1] = {rec = rec, label = st.label, dur = w, age = age, t = now, born = st.bornOff}
            if #closed > 600 then table.remove(closed, 1) end
            extra = string.format(" | KAPALI KALMA SURESI %.2fs%s", w, st.bornOff and " (dogustan kapaliydi)" or "")
            st.bornOff = nil
        end
        if v == true then
            local okO, txt = pcall(M4.overlapsNow, rec)
            if okO and txt ~= "hicbiri" then extra ..= " | acildigi anda icinde oldugu bloklar: " .. tostring(txt) end
        end
    end
    if prop == "Size" and typeof(old) == "Vector3" then
        local d = v - old
        local function rt(a, b) return b ~= 0 and a / b or 0 end
        extra ..= string.format(" | delta %+.3f/%+.3f/%+.3f | oran %.3f/%.3f/%.3f | konum kaymasi %.3f", d.X, d.Y, d.Z, rt(v.X, old.X), rt(v.Y, old.Y), rt(v.Z, old.Z), (part.Position - (st.pos or part.Position)).Magnitude)
        st.pos = part.Position
    elseif prop == "Anchored" then
        local okO, txt = pcall(M4.overlapsNow, rec)
        if okO then extra ..= " | anchor anindaki ic ice: " .. tostring(txt) end
    end
    local ctx = ctxOf(now)
    local line = string.format("%s | %s %s [%s] | %s -> %s | onceki durum %.2fs surdu | yas %.2fs | %s | elde %s%s%s | DURUM %s",
        string.upper(prop), rec.name, rec.id, st.label, fmtv(prop, old), fmtv(prop, v), prevDur, age, ctx, activeTool,
        extra, note and (" | " .. note) or "", snapPart(part))
    L("COL", line)
    histAdd(rec, "COL " .. line)
    evlog[#evlog + 1] = {t = now, rec = rec, part = part, label = st.label, prop = prop, old = old, new = v}
    if #evlog > 4000 then table.remove(evlog, 1) end
    if #rows < 60000 then
        rows[#rows + 1] = string.format("%s,%.3f,%s,%s,%s,%s,%s,%s,%.2f,%.2f,%s,%s,%.0f", wall(), os.clock() - S.t0, rec.id, cs(rec.name), cs(st.label), prop, cs(fmtv(prop, old)), cs(fmtv(prop, v)),
            prevDur, age, cs(ctx), cs(activeTool), M39.getEnv().ping)
        dirty = true
    end
    M39.jev("col", {id = rec.id, name = rec.name, part = st.label, prop = prop, from = fmtv(prop, old), to = fmtv(prop, v), prev_s = math.floor(prevDur * 100) / 100, age = math.floor(age * 100) / 100})
end
local function hookPart(rec, part)
    if pst[part] or not part:IsA("BasePart") then return end
    local st = {rec = rec, v = {}, since = {}, label = labelOf(rec, part), pos = part.Position}
    local now = os.clock()
    for _, p in ipairs(PROPS) do
        local ok, v = pcall(function() return part[p] end)
        st.v[p] = ok and v or false
        st.since[p] = now
    end
    if st.v.CanCollide == false and now - rec.born < 5 then st.offAt = rec.born; st.bornOff = true end
    pst[part] = st
    for _, p in ipairs(PROPS) do
        bind("plot", part:GetPropertyChangedSignal(p):Connect(function() onChange(rec, part, st, p) end))
    end
end
local function hookRec(rec)
    if hookedRec[rec] or not rec.alive then return end
    hookedRec[rec] = true
    local n = 0
    local function add(d) if n < 16 and d:IsA("BasePart") then n += 1; hookPart(rec, d) end end
    if rec.model:IsA("BasePart") then add(rec.model) end
    for _, d in ipairs(rec.model:GetDescendants()) do add(d) end
    bind("plot", rec.model.DescendantAdded:Connect(function(d) if S.tracking and rec.alive then add(d) end end))
end
local function doCensus()
    census = true
    local by = {}
    for part, st in pairs(pst) do
        if part.Parent and st.rec.alive then
            local b = by[st.rec.name]
            if not b then b = {on = 0, off = 0}; by[st.rec.name] = b end
            if part.CanCollide then b.on += 1 else b.off += 1 end
        end
    end
    local t = {}
    for nm, b in pairs(by) do t[#t + 1] = string.format("%s: acik %d / kapali %d", nm, b.on, b.off) end
    table.sort(t)
    LF("COL", "COLLISION ENVANTERI (baslangic, parca sayisi) | " .. (#t > 0 and table.concat(t, " | ") or "blok yok"))
end
function M.syncLoop(run)
    while S.tracking and S.runId == run do
        for _, rec in ipairs(Reg.all) do
            if rec.alive and not hookedRec[rec] and rec.pp and rec.pp.Parent then pcall(hookRec, rec) end
        end
        if not census and os.clock() - S.t0 > 6 then pcall(doCensus) end
        task.wait(0.5)
    end
end
function M.sweepLoop(run)
    while S.tracking and S.runId == run do
        task.wait(2)
        local now = os.clock()
        for part, st in pairs(pst) do
            if part.Parent and st.rec.alive then
                for _, p in ipairs(PROPS) do
                    local ok, v = pcall(function() return part[p] end)
                    if ok and v ~= st.v[p] then onChange(st.rec, part, st, p, "SINYAL KACTI (supurmede yakalandi)") end
                end
                if st.offAt and now - st.offAt > 3 and not longFlag[part] then
                    longFlag[part] = true
                    LF("COL", string.format("UZUN SURE KAPALI | %s %s [%s] | CanCollide=false %.1fs'dir | anchor=%s | yas %.1fs", st.rec.name, st.rec.id, st.label, now - st.offAt, tostring(part.Anchored), now - st.rec.born))
                elseif not st.offAt then longFlag[part] = nil end
            end
        end
        if dirty then dirty = false; writeOut(CFG.OUT_COLCSV, "wall,rel_s,blok,ad,parca,ozellik,eski,yeni,onceki_sure_s,yas_s,istek,elde,ping\n" .. table.concat(rows, "\n") .. "\n") end
    end
end
local function med(t)
    if #t == 0 then return 0 end
    local c = {}
    for i, v in ipairs(t) do c[i] = v end
    table.sort(c)
    return c[math.ceil(#c / 2)]
end
function M.lines()
    local out = {"===== COLLISION IZLEME (v4.1) =====", "olay tabanli; tum bloklar ve parcalar (blok basina en fazla 16 parca); 'pencere' = CanCollide kapali kaldigi sure", ""}
    local by, offNow = {}, {}
    local now = os.clock()
    for part, st in pairs(pst) do
        if part.Parent and st.rec.alive then
            local b = by[st.rec.name]
            if not b then b = {on = 0, off = 0}; by[st.rec.name] = b end
            if part.CanCollide then b.on += 1 else b.off += 1; offNow[#offNow + 1] = {st = st, since = st.offAt and (now - st.offAt) or -1} end
        end
    end
    local keys = {}
    for k in pairs(by) do keys[#keys + 1] = k end
    table.sort(keys)
    out[#out + 1] = "--- SU AN (parca sayisi) ---"
    for _, k in ipairs(keys) do out[#out + 1] = string.format("  %-22s CanCollide acik %d | kapali %d", k, by[k].on, by[k].off) end
    table.sort(offNow, function(a, b) return a.since > b.since end)
    out[#out + 1] = "--- SU AN KAPALI OLANLAR (en uzun sureden, ilk 30) ---"
    for i = 1, math.min(#offNow, 30) do
        local e = offNow[i]
        out[#out + 1] = string.format("  %s %s [%s] | %s | anchor=%s", e.st.rec.name, e.st.rec.id, e.st.label, e.since >= 0 and string.format("%.1fs'dir kapali", e.since) or "kapali (baslangictan beri / bilinmiyor)", tostring(e.st.rec.pp and e.st.rec.pp.Anchored))
    end
    if #offNow == 0 then out[#out + 1] = "  (yok)" end
    out[#out + 1] = "--- KAPALI KALMA PENCERELERI (blok turune gore) ---"
    local names = {}
    for k in pairs(stats) do names[#names + 1] = k end
    table.sort(names)
    for _, k in ipairs(names) do
        local s = stats[k]
        out[#out + 1] = string.format("  %-22s pencere %d | ort %.2fs | medyan %.2fs | en uzun %.2fs", k, s.n, s.sum / s.n, med(s.durs), s.max)
    end
    if #names == 0 then out[#out + 1] = "  (kapanip acilan pencere gozlenmedi)" end
    out[#out + 1] = "--- SON 25 PENCERE ---"
    for i = math.max(1, #closed - 24), #closed do
        local c = closed[i]
        out[#out + 1] = string.format("  %s %s [%s] | kapali %.2fs%s | acilma yasi %.2fs", c.rec.name, c.rec.id, c.label, c.dur, c.born and " (dogustan)" or "", c.age)
    end
    return out
end
function M.events() return evlog end
function M.reset() fresh() end
function M.start(run)
    LF("SISTEM", "v4.1 collision izleyici aktif | dosya " .. CFG.OUT_COLCSV)
    task.spawn(M.syncLoop, run)
    task.spawn(M.sweepLoop, run)
end
local _we41 = HK.winEvent
HK.winEvent = function(kind, rec, detail)
    _we41(kind, rec, detail)
    if kind == "KONDU" then pcall(hookRec, rec) end
end
local _bs41 = buildSummary
buildSummary = function()
    local out = _bs41()
    for _, l in ipairs(M.lines()) do out[#out + 1] = l end
    return out
end
local _ex41 = exportAll
exportAll = function()
    _ex41()
    writeOut(CFG.OUT_COLCSV, "wall,rel_s,blok,ad,parca,ozellik,eski,yeni,onceki_sure_s,yas_s,istek,elde,ping\n" .. table.concat(rows, "\n") .. "\n")
    writeOut(CFG.OUT_COLREP, table.concat(M.lines(), "\n"))
end
return M
end)()
end)
if not okM then
    HK.V41 = setmetatable({}, {__index = function() return function() return {} end end})
    pcall(warn, "[TamIzle] V41 modulu yuklenemedi (arayuz yine acilir): " .. tostring(errM))
end end
-- ===================================================================== v4.1 MODULU SONU

-- ===================================================================== v4.2 MODULU: SCALE (boyutlandirma) IZLEYICI
-- ScalingTool istekleri: istenen boyut / CF, o anki boyut; sunucunun gercek sonucu (+0.5sn, +2sn), kabul / kismen / degismedi, eksen bazli fark,
-- ilk degisimin gecikmesi, parca boyutlari, kutle, efekt ve mesh degisimi, izin verilen sinir ogrenimi. Sadece gozlem.
HK.V42 = setmetatable({}, {__index = function() return function() return {} end end})
do local okM, errM = pcall(function()
HK.V42 = (function()
local M39 = HK.V39
local M = {}
local DIR42 = string.match(CFG.OUT_LOG, "^(.*/)") or ""
CFG.OUT_SCCSV = DIR42 .. "scale_istekleri_v42.csv"
CFG.OUT_SCREP = DIR42 .. "scale_rapor_v42.txt"
local rows, results, limits, clamps, lat, nReq, burstN, dirty
local function fresh() rows, results, limits, clamps, lat, nReq, burstN, dirty = {}, {}, {}, {}, {}, 0, 0, false end
fresh()
local function wall() return M39.wallStr() end
local function cs(x) return (tostring(x):gsub("[,\r\n]", ";")) end
local function partsOfRec(rec)
    local t = {}
    if rec.model:IsA("BasePart") then t[1] = rec.model end
    for _, d in ipairs(rec.model:GetDescendants()) do if d:IsA("BasePart") and #t < 8 then t[#t + 1] = d end end
    return t
end
local function snapshot(rec)
    local s = {parts = {}, meshes = {}, fx = {}, nfx = 0}
    for _, p in ipairs(partsOfRec(rec)) do
        local ok, mass = pcall(function() return p.Mass end)
        s.parts[p] = {size = p.Size, pos = p.Position, mass = ok and mass or -1}
    end
    for _, d in ipairs(rec.model:GetDescendants()) do
        if d:IsA("SpecialMesh") then s.meshes[d] = {scale = d.Scale, off = d.Offset}
        elseif FXPROPS[d.ClassName] and s.nfx < 12 then s.nfx += 1; local ok, desc = pcall(fxDesc, d, true); if ok then s.fx[d] = desc end end
    end
    pcall(function() s.amass = rec.pp.AssemblyMass end)
    return s
end
local function labelOf(rec, p)
    if p == rec.pp then return "PPart" end
    if rec.mech then
        local ok, info = pcall(V35.analyzeServoParts, rec)
        if ok and info and info.partLabel and info.partLabel[p] then return info.partLabel[p] .. ":" .. p.Name end
    end
    return p.Name
end
local AX = {"X", "Y", "Z"}
local function analyze(b, a1, a2)
    local rec = b.rec
    local lines = {}
    local last
    for i = #b.reqs, 1, -1 do if b.reqs[i].vec then last = b.reqs[i]; break end end
    local before = b.before.parts[rec.pp]
    local dur = b.lastT - b.t0
    local first = b.sizeEv[1]
    local latFirst = first and (first.t - b.t0) * 1000 or nil
    local latLast = #b.sizeEv > 0 and (b.sizeEv[#b.sizeEv].t - b.lastT) * 1000 or nil
    if latFirst and latFirst >= 0 then lat[#lat + 1] = latFirst end
    local act2 = rec.alive and rec.pp.Parent and a2.parts[rec.pp] or nil
    local act1 = a1.parts[rec.pp]
    local status, detail = "?", ""
    if not act2 then
        status = "BLOK SILINDI/YOK"
    elseif last and last.vec then
        local req, bs, ac = last.vec, before and before.size or act2.size, act2.size
        local diffReq, diffBef = (ac - req).Magnitude, (ac - bs).Magnitude
        if diffReq < 0.02 then
            status = "KABUL (istenen boyut aynen uygulandi)"
            local lim = limits[rec.name]
            if not lim then lim = {lo = ac, hi = ac, n = 0}; limits[rec.name] = lim end
            lim.lo, lim.hi, lim.n = vmin(lim.lo, ac), vmax(lim.hi, ac), lim.n + 1
        elseif diffBef < 0.001 then
            status = "DEGISMEDI (istek yok sayildi/reddedildi)"
        else
            status = "KISMEN / FARKLI (sunucu degeri degistirdi)"
            local ax = {}
            for i, a in ipairs(AX) do
                local r2, a2v, b2 = req[a], ac[a], bs[a]
                if math.abs(r2 - a2v) > 0.02 then
                    ax[#ax + 1] = string.format("%s: istenen %.3f -> gerceklesen %.3f (once %.3f)", a, r2, a2v, b2)
                    local c = clamps[rec.name]
                    if not c then c = {}; clamps[rec.name] = c end
                    if #c < 60 then c[#c + 1] = string.format("%s istenen %.3f gerceklesen %.3f", a, r2, a2v) end
                end
            end
            detail = table.concat(ax, " ; ")
        end
        lines[#lines + 1] = string.format("SCALE EKSEN | %s %s | once %s | istenen %s | +%.1fs gerceklesen %s | +%.1fs: %s | fark(istenen-gerceklesen) %s",
            rec.name, rec.id, v3(bs), v3(req), 0.5, act1 and v3(act1.size) or "?", 2.0, v3(ac), v3(req - ac))
    else
        status = "ISTEKTE Vector3 YOK (arguman bicimi bilinmiyor)"
    end
    local txt = string.format("SCALE SONUC | %s %s | %d istek / %.1fs | ilk boyut degisimi istekten +%s ms | son degisim son istekten +%s ms | %s%s | boyut olayi %d",
        rec.name, rec.id, #b.reqs, dur, latFirst and string.format("%.0f", latFirst) or "YOK", latLast and string.format("%.0f", latLast) or "-", status,
        detail ~= "" and (" | " .. detail) or "", #b.sizeEv)
    table.insert(lines, 1, txt)
    -- konum / kutle
    if act2 and before then
        local reqCf = last and last.cf
        lines[#lines + 1] = string.format("SCALE KONUM/KUTLE | %s %s | pivot kaymasi %.3f (%s -> %s)%s | kutle %.3f -> %.3f | assembly kutle %s -> %s | anchor=%s", rec.name, rec.id,
            (act2.pos - before.pos).Magnitude, v3(before.pos), v3(act2.pos), reqCf and string.format(" | istek CF konumu %s (gercek farki %.3f)", v3(reqCf.Position), (reqCf.Position - act2.pos).Magnitude) or "",
            before.mass, act2.mass, b.before.amass and num(b.before.amass) or "?", a2.amass and num(a2.amass) or "?", tostring(rec.pp.Anchored))
    end
    -- parca boyutlari
    local pl = {}
    for p, bs in pairs(b.before.parts) do
        local as = a2.parts[p]
        if as and (as.size - bs.size).Magnitude > 0.001 and #pl < 8 then
            pl[#pl + 1] = string.format("%s %s -> %s (oran %.2f/%.2f/%.2f)", labelOf(rec, p), v3(bs.size), v3(as.size), bs.size.X ~= 0 and as.size.X / bs.size.X or 0, bs.size.Y ~= 0 and as.size.Y / bs.size.Y or 0, bs.size.Z ~= 0 and as.size.Z / bs.size.Z or 0)
        end
    end
    if #pl > 0 then lines[#lines + 1] = string.format("SCALE PARCALAR | %s %s | boyutu degisen parcalar: %s", rec.name, rec.id, table.concat(pl, " ; ")) end
    -- mesh
    local ml = {}
    for d, bm in pairs(b.before.meshes) do
        local am = a2.meshes[d]
        if am and ((am.scale - bm.scale).Magnitude > 0.001 or (am.off - bm.off).Magnitude > 0.001) and #ml < 6 then
            ml[#ml + 1] = string.format("%s Scale %s -> %s Offset %s -> %s", d.Name, v3(bm.scale), v3(am.scale), v3(bm.off), v3(am.off))
        end
    end
    if #ml > 0 then lines[#lines + 1] = string.format("SCALE MESH | %s %s | %s", rec.name, rec.id, table.concat(ml, " ; ")) end
    -- efektler
    local fl = {}
    for d, bd in pairs(b.before.fx) do
        local ad = a2.fx[d]
        if ad and ad ~= bd and #fl < 6 then fl[#fl + 1] = string.format("%s %s: %s => %s", d.ClassName, d.Name, bd, ad) end
    end
    lines[#lines + 1] = string.format("SCALE EFEKT | %s %s | %s", rec.name, rec.id, #fl > 0 and ("DEGISEN efektler: " .. table.concat(fl, " ; ")) or "boyutlandirma efekt ozelliklerini degistirmedi")
    -- boyut olay zaman cizelgesi
    if #b.sizeEv > 0 then
        local ev = {}
        for i, e in ipairs(b.sizeEv) do
            if i <= 12 then ev[#ev + 1] = string.format("+%.0fms %s %s", (e.t - b.t0) * 1000, labelOf(rec, e.part), v3(e.size)) end
        end
        lines[#lines + 1] = string.format("SCALE ZAMAN | %s %s | sunucudan gelen boyut degisimleri (ilk istekten itibaren): %s%s", rec.name, rec.id, table.concat(ev, " | "), #b.sizeEv > 12 and (" ...(+" .. (#b.sizeEv - 12) .. ")") or "")
    end
    for _, l in ipairs(lines) do L("SCALE", l) end
    results[#results + 1] = {rec = rec, status = status, n = #b.reqs, lat = latFirst, dur = dur}
    if #results > 300 then table.remove(results, 1) end
    rows[#rows + 1] = string.format("%s,SONUC,%s,%s,%d,%.1f,%s,%s,%s,%s,%s", wall(), rec.id, cs(rec.name), #b.reqs, dur, latFirst and string.format("%.0f", latFirst) or "", cs(status),
        before and v3(before.size):gsub("/", ";") or "", last and last.vec and v3(last.vec):gsub("/", ";") or "", act2 and v3(act2.size):gsub("/", ";") or "")
    dirty = true
    M39.jev("scale", {id = rec.id, name = rec.name, n = #b.reqs, status = status, lat_ms = latFirst and math.floor(latFirst) or -1})
end
local function watch(b)
    while S.tracking and os.clock() - b.lastT < 0.6 do task.wait(0.1) end
    b.closed = true
    task.wait(0.5)
    local a1 = snapshot(b.rec)
    task.wait(1.5)
    local a2 = snapshot(b.rec)
    b.fin = true
    pcall(analyze, b, a1, a2)
end
function M.onRaw(method, src, args, who, full, opId)
    if not S.tracking or not string.find(full, "ScalingTool", 1, true) then return end
    local now = os.clock()
    local rec, vec, cf
    local others = {}
    for i = 1, math.min(args.n or #args, 8) do
        local v = args[i]
        local t = typeof(v)
        if t == "Instance" and not rec then rec = recOf(v)
        elseif t == "Vector3" and not vec then vec = v
        elseif t == "CFrame" and not cf then cf = v
        else others[#others + 1] = "a" .. i .. "=" .. safeSumm(v) end
    end
    if not rec or not rec.pp or not rec.pp.Parent then
        L("SCALE", string.format("SCALE ISTEK | %s | blok eslesmedi | args %s", opId, safeSumm(args, true)))
        return
    end
    local b = rec.sc42
    if not b or b.closed then
        burstN += 1
        b = {id = burstN, rec = rec, t0 = now, lastT = now, before = snapshot(rec), reqs = {}, sizeEv = {}}
        rec.sc42 = b
        for p in pairs(b.before.parts) do
            bind("plot", p:GetPropertyChangedSignal("Size"):Connect(function()
                if not b.fin and #b.sizeEv < 80 then b.sizeEv[#b.sizeEv + 1] = {t = os.clock(), part = p, size = p.Size} end
            end))
        end
        task.spawn(watch, b)
    end
    local prev = b.reqs[#b.reqs]
    local r = {t = now, vec = vec, cf = cf}
    b.reqs[#b.reqs + 1] = r
    b.lastT = now
    nReq += 1
    local cur = rec.pp.Size
    local iv = prev and (now - prev.t) * 1000 or 0
    L("SCALE", string.format("SCALE ISTEK #%d | %s | %s %s | istenen %s | o anki boyut %s | fark %s | istek CF konumu %s | onceki istekten %.0fms | ping %.0f | kaynak %s | elde %s%s",
        #b.reqs, opId, rec.name, rec.id, vec and v3(vec) or "YOK", v3(cur), vec and v3(vec - cur) or "-", cf and v3(cf.Position) or "-", iv, M39.getEnv().ping, who, activeTool,
        #others > 0 and (" | diger: " .. table.concat(others, " ")) or ""))
    rows[#rows + 1] = string.format("%s,ISTEK,%s,%s,%d,%.0f,%s,%s,%s,%s,%.0f", wall(), rec.id, cs(rec.name), #b.reqs, iv, "", cur and v3(cur):gsub("/", ";") or "", vec and v3(vec):gsub("/", ";") or "",
        cf and v3(cf.Position):gsub("/", ";") or "", M39.getEnv().ping)
    dirty = true
end
local function med(t) if #t == 0 then return 0 end local c = {}; for i, v in ipairs(t) do c[i] = v end; table.sort(c); return c[math.ceil(#c / 2)] end
function M.lines()
    local out = {"===== SCALE IZLEME (v4.2) =====", "ScalingTool istekleri; sonuc = istemcide gozlenen boyut (sunucu kabulunun tek basina kaniti degil)", ""}
    out[#out + 1] = string.format("toplam istek %d | seri (burst) %d | sonuclanan %d", nReq, burstN, #results)
    local by = {}
    for _, r in ipairs(results) do
        local k = r.rec.name
        local e = by[k]
        if not e then e = {n = 0, st = {}, req = 0}; by[k] = e end
        e.n += 1; e.req += r.n
        local s = r.status:match("^(%S+)") or "?"
        e.st[s] = (e.st[s] or 0) + 1
    end
    out[#out + 1] = "--- BLOK TURUNE GORE SONUC ---"
    local names = {}
    for k in pairs(by) do names[#names + 1] = k end
    table.sort(names)
    for _, k in ipairs(names) do
        local e = by[k]
        local p = {}
        for st, c in pairs(e.st) do p[#p + 1] = st .. "=" .. c end
        table.sort(p)
        out[#out + 1] = string.format("  %-20s seri %d | istek %d | %s", k, e.n, e.req, table.concat(p, ", "))
    end
    if #names == 0 then out[#out + 1] = "  (henuz scale gozlenmedi)" end
    out[#out + 1] = string.format("--- GECIKME (ilk istek -> ilk boyut degisimi, ms) --- ort %.0f | medyan %.0f | n=%d", #lat > 0 and (function() local s2 = 0; for _, v in ipairs(lat) do s2 += v end; return s2 / #lat end)() or 0, med(lat), #lat)
    out[#out + 1] = "--- KABUL EDILEN BOYUT ARALIKLARI (blok turune gore, gozlenen) ---"
    for k, l in pairs(limits) do out[#out + 1] = string.format("  %-20s en kucuk %s | en buyuk %s | gozlem %d", k, v3(l.lo), v3(l.hi), l.n) end
    out[#out + 1] = "--- SUNUCUNUN DEGISTIRDIGI (SINIRLANAN) DEGERLER (son 20/tur) ---"
    for k, c in pairs(clamps) do
        out[#out + 1] = "  " .. k
        for i = math.max(1, #c - 19), #c do out[#out + 1] = "    " .. c[i] end
    end
    out[#out + 1] = "--- SON 15 SONUC ---"
    for i = math.max(1, #results - 14), #results do
        local r = results[i]
        out[#out + 1] = string.format("  %s %s | %d istek | %.1fs | gecikme %s ms | %s", r.rec.name, r.rec.id, r.n, r.dur, r.lat and string.format("%.0f", r.lat) or "-", r.status)
    end
    return out
end
function M.reset() fresh() end
function M.start(run)
    LF("SISTEM", "v4.2 scale izleyici aktif | dosya " .. CFG.OUT_SCCSV)
    task.spawn(function()
        while S.tracking and S.runId == run do
            task.wait(3)
            if dirty then dirty = false; writeOut(CFG.OUT_SCCSV, "wall,tur,blok,ad,seri_no_veya_istek_sayisi,aralik_ms_veya_sure_s,gecikme_ms,durum_veya_mevcut_boyut,onceki_veya_istenen_boyut,istek_CF_veya_gerceklesen,ping\n" .. table.concat(rows, "\n") .. "\n") end
        end
    end)
end
local _raw42 = HK.rawEmit
HK.rawEmit = function(method, src, args, who, full, opId)
    pcall(M.onRaw, method, src, args, who, full, opId)
    return _raw42(method, src, args, who, full, opId)
end
local _bs42 = buildSummary
buildSummary = function()
    local out = _bs42()
    for _, l in ipairs(M.lines()) do out[#out + 1] = l end
    return out
end
local _ex42 = exportAll
exportAll = function()
    _ex42()
    writeOut(CFG.OUT_SCCSV, "wall,tur,blok,ad,seri_no_veya_istek_sayisi,aralik_ms_veya_sure_s,gecikme_ms,durum_veya_mevcut_boyut,onceki_veya_istenen_boyut,istek_CF_veya_gerceklesen,ping\n" .. table.concat(rows, "\n") .. "\n")
    writeOut(CFG.OUT_SCREP, table.concat(M.lines(), "\n"))
end
return M
end)()
end)
if not okM then
    HK.V42 = setmetatable({}, {__index = function() return function() return {} end end})
    pcall(warn, "[TamIzle] V42 modulu yuklenemedi (arayuz yine acilir): " .. tostring(errM))
end end
-- ===================================================================== v4.2 MODULU SONU

-- ===================================================================== v4.3 MODULU: DEFTER + SILME (DeleteTool) + YORUNGE (arsa disina tasinma)
-- 1) olay defteri: blok turune gore kondu / silindi (istekle - istek yok) / tasindi / dondu / boyutlandi / anchor / collision + arac istek sayilari
-- 2) DeleteTool: istek aninda blogun tam durumu, silinme gecikmesi, silinme nedeni siniflamasi, her blokun istek cizelgesi (servo omru)
-- 3) YORUNGE: hareketli veya sinira yakin bloklarin 0.1sn orneklemesi; sinira yaklasma, cikis noktasi/hizi, geri donus, ani sicrama, disarida silinme
-- Sadece gozlem.
HK.V43 = setmetatable({}, {__index = function() return function() return {} end end})
do local okM, errM = pcall(function()
HK.V43 = (function()
local M39, M4 = HK.V39, HK.V4
local M = {}
local DIR43 = string.match(CFG.OUT_LOG, "^(.*/)") or ""
local DIRO43 = string.find(DIR43, "MRLUK_Analiz/", 1, true) and (DIR43 .. "ArsaDisi/") or DIR43
CFG.OUT_LEDGER = DIR43 .. "defter_v43.txt"
CFG.OUT_CNT = DIR43 .. "sayac_zaman_serisi_v43.csv"
CFG.OUT_DELREP = DIR43 .. "silme_raporu_v43.txt"
CFG.OUT_TRAJ = DIRO43 .. "yorunge_v43.csv"
CFG.OUT_TRAJSUM = DIRO43 .. "yorunge_ozet_v43.txt"

local led, tools, cntRows, dels, delPending, rmT, trajRows, trajDirty, hot, trajSt, exits, lastCnt
local function fresh()
    led, tools, cntRows, dels, delPending, rmT = {}, {}, {}, {}, {}, {}
    trajRows, trajDirty, exits = {}, false, {}
    hot = setmetatable({}, {__mode = "k"}); trajSt = setmetatable({}, {__mode = "k"})
    lastCnt = {}
end
fresh()
local function wall() return M39.wallStr() end
local function cs(x) return (tostring(x):gsub("[,\r\n]", ";")) end
local function ledOf(name)
    local e = led[name]
    if not e then e = {placed = 0, rmReq = 0, rmNoReq = 0, moved = 0, rot = 0, size = 0, anch = 0, coll = 0, delReq = 0, delRej = 0, other = 0}; led[name] = e end
    return e
end
local function bd(pos)
    if not zonePart then return nil end
    local lp = toLocal(pos)
    if not lp then return nil end
    local dx, dz = math.abs(lp.X) - zonePart.Size.X / 2, math.abs(lp.Z) - zonePart.Size.Z / 2
    return lp, math.max(dx, dz), dx, dz
end
local function med(t) if #t == 0 then return 0 end local c = {}; for i, v in ipairs(t) do c[i] = v end; table.sort(c); return c[math.ceil(#c / 2)] end

-- ---------------------------------------------------------------- istek -> blok baglama (kim neyi ne zaman istedi)
local function collectRecs(args)
    local list, seen, nodes = {}, {}, 0
    local function walk(v, depth)
        nodes += 1
        if nodes > 80 then return end
        local t = typeof(v)
        if t == "Instance" then
            local r = recOf(v)
            if r and not seen[r] then seen[r] = true; list[#list + 1] = r end
        elseif t == "table" and depth < 3 then
            local c = 0
            for _, e in pairs(v) do c += 1; if c > 40 then break end; walk(e, depth + 1) end
        end
    end
    for i = 1, math.min(args.n or #args, 10) do walk(args[i], 0) end
    return list
end
local function opsTxt(rec, now, limit)
    local t = {}
    local o = rec.ops43 or {}
    for i = math.max(1, #o - (limit or 6) + 1), #o do
        t[#t + 1] = string.format("%s %s (+%.2fs dogustan, %.2fs once)", o[i].op, o[i].key, o[i].t - rec.born, now - o[i].t)
    end
    return #t > 0 and table.concat(t, " ; ") or "yok"
end
local function stateTxt(rec, now)
    local pp = rec.pp
    local lp, d = bd(pp.Position)
    local own = rec.n39 and rec.n39.own or "?"
    local ovl = "?"
    pcall(function() ovl = M4.overlapsNow(rec) end)
    return string.format("yas %.2fs | anchor=%s collide=%s | ag=%s | arsa-yerel %s (sinir mesafesi %s) | ic ice: %s | mekanizma=%s",
        now - rec.born, tostring(pp.Anchored), tostring(pp.CanCollide), tostring(own), lp and v3(lp) or "?", d and string.format("%+.1f", d) or "?", tostring(ovl), tostring(rec.mech))
end
local function onDeleteReq(rec, now, opId, who)
    if not (rec.alive and rec.pp and rec.pp.Parent) then return end
    ledOf(rec.name).delReq += 1
    rec.delReq = {t = now, op = opId, who = who, ping = M39.getEnv().ping}
    delPending[#delPending + 1] = rec
    LF("SILME", string.format("DELETE ISTEK | %s | %s %s | kaynak %s | elde %s | ping %.0f | %s | bu bloga giden onceki istekler: %s",
        opId, rec.name, rec.id, who, activeTool, M39.getEnv().ping, stateTxt(rec, now), opsTxt(rec, now, 6)))
end
function M.onRaw(method, src, args, who, full, opId)
    if not S.tracking then return end
    local now = os.clock()
    local key = full:match("([^.]+%.[^.]+)$") or full
    if string.find(full, "OperationRF", 1, true) then key ..= ":" .. tostring(args[4]) elseif string.find(full, "SetPropertieRF", 1, true) then key ..= ":" .. tostring(args[1]) end
    local tl = tools[key]
    if not tl then tl = {n = 0, blocks = {}, recs = 0}; tools[key] = tl end
    tl.n += 1
    if string.find(full, "BuildingTool", 1, true) and type(args[1]) == "string" then tl.blocks[args[1]] = (tl.blocks[args[1]] or 0) + 1 end
    local list = collectRecs(args)
    local isDel = string.find(full, "DeleteTool", 1, true) ~= nil
    for _, r in ipairs(list) do
        tl.recs += 1
        tl.blocks[r.name] = (tl.blocks[r.name] or 0) + 1
        r.ops43 = r.ops43 or {}
        if #r.ops43 < 40 then r.ops43[#r.ops43 + 1] = {t = now, key = key, op = opId, who = who} end
        histAdd(r, string.format("ISTEK %s %s (kaynak %s)", opId, key, who))
        if isDel then onDeleteReq(r, now, opId, who) end
    end
    if isDel and #list == 0 then LF("SILME", string.format("DELETE ISTEK | %s | kaynak %s | blok eslesmedi (kayit disi blok)", opId, who)) end
end

-- ---------------------------------------------------------------- olay defteri + silinme nedeni
function M.onEvent(kind, rec, detail)
    if not S.tracking then return end
    local now = os.clock()
    local e = ledOf(rec.name)
    if kind == "KONDU" then
        e.placed += 1
        hot[rec] = now + 12
    elseif kind == "TASINDI" then e.moved += 1; hot[rec] = now + 12
    elseif kind == "DONDURULDU" then e.rot += 1
    elseif kind == "BOYUT" then e.size += 1
    elseif kind == "ANCHOR" then e.anch += 1
    elseif kind == "COLLISION" then e.coll += 1
    elseif kind == "SILINDI" then
        local life = now - rec.born
        rmT[#rmT + 1] = now
        while rmT[1] and now - rmT[1] > 0.6 do table.remove(rmT, 1) end
        local burst = #rmT
        local reason, lat
        if rec.delReq and now - rec.delReq.t < 5 then
            reason = "kendi DeleteTool istegi (" .. rec.delReq.op .. ", kaynak " .. rec.delReq.who .. ")"
            lat = (now - rec.delReq.t) * 1000
            e.rmReq += 1
        else
            e.rmNoReq += 1
            if burst > 1 then reason = "ISTEK YOK | toplu/zincir silinme (0.6sn icinde " .. burst .. " blok)" else reason = "ISTEK YOK | bu bloga silme istegi gitmedi (sunucu/oyun tarafi veya baska islem olabilir)" end
        end
        local tr = trajSt[rec]
        local outTxt = (tr and tr.phase == "disi") and string.format(" | ARSA DISINDAYKEN silindi (disarida %.1fs)", now - (tr.outAt or now)) or ""
        LF("SILME", string.format("SILINME NEDENI | %s %s%s | %s%s | istekten silinmeye %s | omur %.2fs | son istekler: %s", rec.name, rec.id, rec.mech and " [MEKANIZMA]" or "", reason, outTxt,
            lat and string.format("%.0f ms", lat) or "-", life, opsTxt(rec, now, 6)))
        if rec.mech or not rec.delReq then
            local tlv = {}
            if rec.tl then for i = math.max(1, #rec.tl - 7), #rec.tl do tlv[#tlv + 1] = rec.tl[i] end end
            LF("SILME", string.format("BLOK OMRU | %s %s | dogdu %s | istekler: %s | zaman cizelgesi: %s", rec.name, rec.id, wall(), opsTxt(rec, now, 12), #tlv > 0 and table.concat(tlv, " ; ") or "-"))
        end
        dels[#dels + 1] = {name = rec.name, id = rec.id, life = life, req = rec.delReq ~= nil and now - rec.delReq.t < 5, lat = lat, mech = rec.mech, burst = burst}
        if #dels > 800 then table.remove(dels, 1) end
        if tr and tr.exit then tr.exit.fate = "disarida silindi" .. (rec.delReq and " (DeleteTool)" or " (istek yok)") end
        M39.jev("silme", {id = rec.id, name = rec.name, life_s = math.floor(life * 100) / 100, own_req = rec.delReq ~= nil, lat_ms = lat and math.floor(lat) or -1, burst = burst, mech = rec.mech})
    end
end
function M.reqLoop(run)
    while S.tracking and S.runId == run do
        local now = os.clock()
        for i = #delPending, 1, -1 do
            local r = delPending[i]
            if not r.alive then table.remove(delPending, i)
            elseif now - r.delReq.t > 3 then
                table.remove(delPending, i)
                ledOf(r.name).delRej += 1
                LF("SILME", string.format("DELETE CEVAPSIZ | %s %s | istek %s'den beri 3sn gecti, blok hala var | %s", r.name, r.id, r.delReq.op, stateTxt(r, now)))
                M39.jev("silme_red", {id = r.id, name = r.name})
            end
        end
        task.wait(0.25)
    end
end
function M.cntLoop(run)
    while S.tracking and S.runId == run do
        task.wait(10)
        local nd, ns, nb = 0, 0, 0
        for k, t in pairs(tools) do
            if string.find(k, "DeleteTool", 1, true) then nd += t.n elseif string.find(k, "ScalingTool", 1, true) then ns += t.n elseif string.find(k, "BuildingTool", 1, true) then nb += t.n end
        end
        local live = 0
        for _, r in ipairs(Reg.live) do if r.alive then live += 1 end end
        cntRows[#cntRows + 1] = string.format("%s,%.0f,%d,%d,%d,%d,%d,%d,%d,%d", wall(), os.clock() - S.t0, live, S.blkPlaced, S.blkRemoved, S.blkMoved, nb, nd, ns, S.req)
        if #cntRows > 20000 then table.remove(cntRows, 1) end
        L("DEFTER", string.format("DEFTER | canli blok %d | konan %d silinen %d tasinan %d | BuildingTool istek %d | DeleteTool istek %d | ScalingTool istek %d | toplam istek %d", live, S.blkPlaced, S.blkRemoved, S.blkMoved, nb, nd, ns, S.req))
    end
end

-- ---------------------------------------------------------------- YORUNGE (arsa siniri analizi, 0.1sn)
local function ctxOf(rec, now)
    if curOp and now - curOp.t < 3 then return string.format("%s (%.0fms once)", curOp.id, (now - curOp.t) * 1000) end
    local o = rec.ops43 and rec.ops43[#rec.ops43]
    if o and now - o.t < 5 then return string.format("%s %s (%.1fs once)", o.op, o.key, now - o.t) end
    return "yakin istek yok"
end
local function addRow(rec, lp, d, spd, jump, phase)
    if #trajRows >= 120000 then return end
    trajRows[#trajRows + 1] = string.format("%s,%.2f,%s,%s,%.2f,%.2f,%.2f,%+.2f,%.1f,%.2f,%s,%s,%s", wall(), os.clock() - S.t0, rec.id, cs(rec.name), lp.X, lp.Y, lp.Z, d, spd, jump,
        tostring(rec.pp.Anchored), tostring(rec.n39 and rec.n39.own or "?"), phase)
    trajDirty = true
end
local function sample(rec, now)
    local pp = rec.pp
    if not (rec.alive and pp and pp.Parent) then return end
    local pos = pp.Position
    local lp, d = bd(pos)
    if not lp or not finiteV(pos) then return end
    local vel = Vector3.zero
    pcall(function() vel = pp.AssemblyLinearVelocity end)
    local st = trajSt[rec]
    if not st then
        st = {phase = d > 1 and "disi" or "ici", lastPos = pos, lastLp = lp, lastD = d, lastT = now, maxd = d, nexit = 0}
        trajSt[rec] = st
        if st.phase == "disi" then st.outAt = now end
    end
    local jump = (pos - st.lastPos).Magnitude
    local dt = math.max(now - st.lastT, 0.001)
    local spd = jump / dt
    local moving = jump > 0.05 or vel.Magnitude > 0.3
    if moving or d > -3 then addRow(rec, lp, d, spd, jump, st.phase) end
    -- ani sicrama
    if jump > 8 then
        L("YORUNGE", string.format("ANI SICRAMA | %s %s | %.1f stud / %.2fs (%.0f stud/sn) | %s -> %s | sinir mesafesi %+.1f -> %+.1f | anchor=%s | %s", rec.name, rec.id, jump, dt, spd,
            v3(st.lastLp), v3(lp), st.lastD, d, tostring(pp.Anchored), ctxOf(rec, now)))
    end
    if st.phase == "ici" then
        if d > -3 and st.lastD <= -3 and moving then
            L("YORUNGE", string.format("SINIRA YAKLASTI | %s %s | sinir mesafesi %+.1f | hiz %.1f | konum %s | anchor=%s | %s", rec.name, rec.id, d, spd, v3(lp), tostring(pp.Anchored), ctxOf(rec, now)))
        end
        if d > 1 then
            local t = (st.lastD ~= d) and math.clamp((1 - st.lastD) / (d - st.lastD), 0, 1) or 1
            local cross = st.lastLp:Lerp(lp, t)
            st.phase, st.outAt, st.maxd = "disi", now, d
            st.nexit += 1
            local ex = {rec = rec, t = now, cross = cross, spd = spd, jump = jump, anch = pp.Anchored, ctx = ctxOf(rec, now), n = st.nexit, vel = vel}
            st.exit = ex
            exits[#exits + 1] = ex
            if #exits > 400 then table.remove(exits, 1) end
            L("YORUNGE", string.format("SINIRI GECTI (CIKIS #%d) | %s %s | cikis noktasi %s | hiz %.1f stud/sn (fizik hizi %s) | tek ornekte %.2f stud%s | anchor=%s collide=%s | ag=%s | yas %.1fs | %s | simdi %s (sinir +%.1f)",
                st.nexit, rec.name, rec.id, v3(cross), spd, v3(vel), jump, jump > 8 and " (ANI)" or "", tostring(pp.Anchored), tostring(pp.CanCollide), tostring(rec.n39 and rec.n39.own or "?"),
                now - rec.born, ex.ctx, v3(lp), d))
            M39.jev("yorunge", {id = rec.id, kind = "cikis", spd = math.floor(spd * 10) / 10, anchor = pp.Anchored, ctx = ex.ctx})
        end
    else
        if d > st.maxd then st.maxd = d end
        if d <= 1 then
            st.phase = "ici"
            local dur = now - (st.outAt or now)
            if st.exit then st.exit.fate = string.format("geri dondu (%.1fs sonra)", dur); st.exit.maxd = st.maxd end
            L("YORUNGE", string.format("ARSA ICINE DONDU | %s %s | disarida %.1fs | en uzak +%.1f | hiz %.1f | tek ornekte %.2f stud%s | konum %s | anchor=%s | %s", rec.name, rec.id, dur, st.maxd, spd, jump,
                jump > 8 and " (ANI GERI CEKME/ISINLANMA)" or "", v3(lp), tostring(pp.Anchored), ctxOf(rec, now)))
            M39.jev("yorunge", {id = rec.id, kind = "donus", dur = math.floor(dur * 10) / 10, ani = jump > 8})
        end
    end
    st.lastPos, st.lastLp, st.lastD, st.lastT = pos, lp, d, now
    -- sicak listeden dusur (durgun ve sinirdan uzak)
    if not moving and d < -6 and st.phase == "ici" and hot[rec] and now > hot[rec] then hot[rec] = nil end
end
function M.markLoop(run)
    while S.tracking and S.runId == run do
        local now = os.clock()
        if zonePart then
            for _, rec in ipairs(Reg.live) do
                if rec.alive and rec.pp and rec.pp.Parent then
                    local pos = rec.pp.Position
                    if finiteV(pos) then
                        local _, d = bd(pos)
                        local spd = 0
                        pcall(function() spd = rec.pp.AssemblyLinearVelocity.Magnitude end)
                        if d and (spd > 0.3 or d > -4) then hot[rec] = math.max(hot[rec] or 0, now + 8) end
                    end
                end
            end
        end
        task.wait(1)
    end
end
function M.trajLoop(run)
    local flushT = os.clock()
    while S.tracking and S.runId == run do
        local now = os.clock()
        local n = 0
        for rec, untilT in pairs(hot) do
            if n >= 40 then break end
            if rec.alive then n += 1; pcall(sample, rec, now) else hot[rec] = nil end
        end
        if trajDirty and now - flushT > 10 then
            trajDirty = false; flushT = now
            writeOut(CFG.OUT_TRAJ, "wall,rel_s,blok,ad,yerel_x,yerel_y,yerel_z,sinir_mesafe,hiz,atlama,anchor,ag,faz\n" .. table.concat(trajRows, "\n") .. "\n")
        end
        task.wait(0.1)
    end
end

-- ---------------------------------------------------------------- RAPORLAR
function M.ledgerLines()
    local out = {"===== OLAY DEFTERI (v4.3) =====", "kondu = oturum basindan sonra olusan bloklar; silinen: istekle = o bloga DeleteTool istegi vardi, istek yok = bulunamadi", ""}
    local names = {}
    for k in pairs(led) do names[#names + 1] = k end
    table.sort(names)
    local T = {placed = 0, rmReq = 0, rmNoReq = 0, moved = 0, rot = 0, size = 0, anch = 0, coll = 0, delReq = 0, delRej = 0}
    out[#out + 1] = string.format("  %-20s %6s %8s %9s %7s %6s %6s %7s %7s | %8s %8s", "blok", "kondu", "sil(ist)", "sil(yok)", "tasin", "dondu", "boyut", "anchor", "collide", "delIstek", "delCevapsiz")
    for _, k in ipairs(names) do
        local e = led[k]
        out[#out + 1] = string.format("  %-20s %6d %8d %9d %7d %6d %6d %7d %7d | %8d %8d", k, e.placed, e.rmReq, e.rmNoReq, e.moved, e.rot, e.size, e.anch, e.coll, e.delReq, e.delRej)
        for f in pairs(T) do T[f] += e[f] end
    end
    out[#out + 1] = string.format("  %-20s %6d %8d %9d %7d %6d %6d %7d %7d | %8d %8d", "TOPLAM", T.placed, T.rmReq, T.rmNoReq, T.moved, T.rot, T.size, T.anch, T.coll, T.delReq, T.delRej)
    local live = 0
    for _, r in ipairs(Reg.live) do if r.alive then live += 1 end end
    out[#out + 1] = string.format("  canli blok %d | S.konan %d S.silinen %d", live, S.blkPlaced, S.blkRemoved)
    out[#out + 1] = ""
    out[#out + 1] = "--- ARAC / ISTEK TURU (istek sayisi, dokundugu blok sayisi, blok turune gore) ---"
    local keys = {}
    for k in pairs(tools) do keys[#keys + 1] = {k, tools[k].n} end
    table.sort(keys, function(a, b) return a[2] > b[2] end)
    for _, e in ipairs(keys) do
        local t = tools[e[1]]
        local bl = {}
        for nm, c in pairs(t.blocks) do bl[#bl + 1] = {nm, c} end
        table.sort(bl, function(a, b) return a[2] > b[2] end)
        local bs = {}
        for i = 1, math.min(#bl, 6) do bs[#bs + 1] = bl[i][1] .. "=" .. bl[i][2] end
        out[#out + 1] = string.format("  %5d x %-44s blok dokunusu %d | %s", t.n, e[1], t.recs, table.concat(bs, ", "))
    end
    return out
end
function M.delLines()
    local out = {"===== SILME RAPORU (v4.3) =====", ""}
    local by = {}
    for _, d in ipairs(dels) do
        local e = by[d.name]
        if not e then e = {n = 0, req = 0, noreq = 0, lifeReq = {}, lifeNo = {}, lat = {}, burst = 0}; by[d.name] = e end
        e.n += 1
        if d.req then e.req += 1; e.lifeReq[#e.lifeReq + 1] = d.life; if d.lat then e.lat[#e.lat + 1] = d.lat end
        else e.noreq += 1; e.lifeNo[#e.lifeNo + 1] = d.life; if d.burst > 1 then e.burst += 1 end end
    end
    local names = {}
    for k in pairs(by) do names[#names + 1] = k end
    table.sort(names)
    for _, k in ipairs(names) do
        local e = by[k]
        out[#out + 1] = string.format("%-20s silinen %d | DeleteTool istegiyle %d (omur medyan %.2fs, istek->silinme medyan %.0f ms) | ISTEK YOK %d (omur medyan %.2fs, toplu %d)",
            k, e.n, e.req, med(e.lifeReq), med(e.lat), e.noreq, med(e.lifeNo), e.burst)
    end
    if #names == 0 then out[#out + 1] = "(silinen blok yok)" end
    out[#out + 1] = ""
    out[#out + 1] = "--- SON 25 SILINME ---"
    for i = math.max(1, #dels - 24), #dels do
        local d = dels[i]
        out[#out + 1] = string.format("  %s %s%s | omur %.2fs | %s%s", d.name, d.id, d.mech and " [MEKANIZMA]" or "", d.life, d.req and string.format("DeleteTool istegi (+%.0f ms)", d.lat or 0) or "ISTEK YOK", d.burst > 1 and (" | toplu " .. d.burst) or "")
    end
    return out
end
function M.trajLines()
    local out = {"===== ARSA SINIRI YORUNGE OZETI (v4.3) =====", "sinir = zone XZ + 1 stud; sinir mesafesi + = disarida; satir sayisi " .. #trajRows, ""}
    out[#out + 1] = "cikis sayisi: " .. #exits
    for i, ex in ipairs(exits) do
        if i > 60 then out[#out + 1] = "... +" .. (#exits - 60) .. " cikis daha"; break end
        local rec = ex.rec
        out[#out + 1] = string.format("  #%d %s %s | cikis %s | hiz %.1f (tek ornek %.2f stud) | anchor=%s | sebep %s | en uzak +%.1f | sonuc %s", ex.n, rec.name, rec.id, v3(ex.cross), ex.spd, ex.jump,
            tostring(ex.anch), ex.ctx, ex.maxd or 0, ex.fate or (rec.alive and "su an disarida" or "silindi"))
    end
    return out
end
M.reset = function() fresh() end
function M.start(run)
    LF("SISTEM", "v4.3 defter/silme/yorunge izleyici aktif | " .. CFG.OUT_LEDGER)
    task.spawn(M.reqLoop, run); task.spawn(M.cntLoop, run); task.spawn(M.markLoop, run); task.spawn(M.trajLoop, run)
end
local _we43 = HK.winEvent
HK.winEvent = function(kind, rec, detail) _we43(kind, rec, detail); pcall(M.onEvent, kind, rec, detail) end
local _raw43 = HK.rawEmit
HK.rawEmit = function(method, src, args, who, full, opId)
    pcall(M.onRaw, method, src, args, who, full, opId)
    return _raw43(method, src, args, who, full, opId)
end
local _bs43 = buildSummary
buildSummary = function()
    local out = _bs43()
    for _, l in ipairs(M.ledgerLines()) do out[#out + 1] = l end
    for _, l in ipairs(M.delLines()) do out[#out + 1] = l end
    for _, l in ipairs(M.trajLines()) do out[#out + 1] = l end
    return out
end
local _ex43 = exportAll
exportAll = function()
    _ex43()
    writeOut(CFG.OUT_LEDGER, table.concat(M.ledgerLines(), "\n"))
    writeOut(CFG.OUT_DELREP, table.concat(M.delLines(), "\n"))
    writeOut(CFG.OUT_TRAJSUM, table.concat(M.trajLines(), "\n"))
    writeOut(CFG.OUT_TRAJ, "wall,rel_s,blok,ad,yerel_x,yerel_y,yerel_z,sinir_mesafe,hiz,atlama,anchor,ag,faz\n" .. table.concat(trajRows, "\n") .. "\n")
    writeOut(CFG.OUT_CNT, "wall,rel_s,canli_blok,konan,silinen,tasinan,building_istek,delete_istek,scale_istek,toplam_istek\n" .. table.concat(cntRows, "\n") .. "\n")
end
return M
end)()
end)
if not okM then
    HK.V43 = setmetatable({}, {__index = function() return function() return {} end end})
    pcall(warn, "[TamIzle] V43 modulu yuklenemedi (arayuz yine acilir): " .. tostring(errM))
end end
-- ===================================================================== v4.3 MODULU SONU

-- ===================================================================== v4.4 MODULU: TASIMA OLAYI ANALIZI (hangi blok kimle gitti + collision zaman cizelgesi + arsa disi)
-- Her yapi islemi (Move/Rotate/Clone/Mirror/Scale/SetPropertie...) icin: istenen bloklar, GERCEKTE hareket eden bloklar (istenmeden gelenler),
-- neden (ic ice mi / baglanti mi / ayni fizik grubu mu), hareket basladi-bitti ms, collision/anchor/touch/query degisimleri ms (istek ve hareket basina gore),
-- tasinirken collision acik mi kapali mi, arsa disina cikis ani, hedef yorumlari (dunya / zone-yerel). Sadece gozlem.
HK.V44 = setmetatable({}, {__index = function() return function() return {} end end})
do local okM, errM = pcall(function()
HK.V44 = (function()
local M39, M41 = HK.V39, HK.V41
local M = {}
local DIR44 = string.match(CFG.OUT_LOG, "^(.*/)") or ""
CFG.OUT_OPS = DIR44 .. "tasima_olaylari_v44.txt"
CFG.OUT_OPCSV = DIR44 .. "tasima_blok_tablosu_v44.csv"
local moveOut, csvRows, stats, active, nOps, nSkip, lastEnd
local function fresh() moveOut, csvRows, stats, active, nOps, nSkip, lastEnd = {}, {}, {}, nil, 0, 0, -1e9 end
fresh()
local function wall() return M39.wallStr() end
local function cs(x) return (tostring(x):gsub("[,\r\n]", ";")) end
local function bd(pos)
    if not zonePart then return nil end
    local lp = toLocal(pos)
    if not lp then return nil end
    local dx, dz = math.abs(lp.X) - zonePart.Size.X / 2, math.abs(lp.Z) - zonePart.Size.Z / 2
    return lp, math.max(dx, dz)
end
local function obbDepth(cfA, sA, cfB, sB)
    local axes = {cfA.RightVector, cfA.UpVector, cfA.LookVector, cfB.RightVector, cfB.UpVector, cfB.LookVector}
    for i = 1, 3 do for j = 4, 6 do local c = axes[i]:Cross(axes[j]); if c.Magnitude > 1e-4 then axes[#axes + 1] = c.Unit end end end
    local d = cfB.Position - cfA.Position
    local function radius(cf, s, ax) return math.abs(ax:Dot(cf.RightVector)) * s.X / 2 + math.abs(ax:Dot(cf.UpVector)) * s.Y / 2 + math.abs(ax:Dot(cf.LookVector)) * s.Z / 2 end
    local minOv = math.huge
    for _, ax in ipairs(axes) do local ov = radius(cfA, sA, ax) + radius(cfB, sB, ax) - math.abs(d:Dot(ax)); if ov < minOv then minOv = ov end end
    return minOv
end
local function recsFromArgs(args)
    local list = {}
    local function add(m)
        local e = type(m) == "table" and m[1] or m
        if typeof(e) == "Instance" then local r = recOf(e); if r then list[#list + 1] = r end end
    end
    if type(args[1]) == "table" then for _, m in ipairs(args[1]) do add(m) end
    elseif type(args[2]) == "table" then for _, m in ipairs(args[2]) do add(m) end
    elseif typeof(args[1]) == "Instance" then add(args[1]) end
    return list
end
local function reqKey(full, args)
    if string.find(full, "OperationRF", 1, true) then return "TrowelTool.OperationRF:" .. tostring(args[4]) end
    if string.find(full, "SetPropertieRF", 1, true) then return "PropertiesTool.SetPropertieRF:" .. tostring(args[1]) end
    return full:match("([^.]+%.[^.]+)$") or full
end
local function jointsOf(rec, adj)
    pcall(function()
        for _, d in ipairs(rec.model:GetDescendants()) do
            local a, b, how
            if d:IsA("JointInstance") or d:IsA("WeldConstraint") then a, b, how = Reg.partMap[d.Part0], Reg.partMap[d.Part1], d.ClassName .. ":" .. d.Name
            elseif d:IsA("Constraint") then
                local a0, a1 = d.Attachment0, d.Attachment1
                a, b, how = Reg.partMap[a0 and a0.Parent], Reg.partMap[a1 and a1.Parent], d.ClassName .. ":" .. d.Name
            end
            if a and b and a ~= b then
                adj[a] = adj[a] or {}; adj[b] = adj[b] or {}
                table.insert(adj[a], {other = b, how = how}); table.insert(adj[b], {other = a, how = how})
            end
        end
    end)
end
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Include; ovp.MaxParts = 60

local function buildScope(list)
    local scope = {}
    if #Reg.live <= 350 then
        for _, r in ipairs(Reg.live) do if r.alive and r.pp and r.pp.Parent then scope[r] = true end end
    else
        local seen, fr, qi = {}, {}, 1
        for _, r in ipairs(list) do seen[r] = 0; fr[#fr + 1] = r end
        while fr[qi] and #fr < 500 do
            local c = fr[qi]; qi += 1
            if seen[c] < 3 then for _, o in pairs(c.links) do if o.alive and seen[o] == nil then seen[o] = seen[c] + 1; fr[#fr + 1] = o end end end
        end
        for r in pairs(seen) do scope[r] = true end
    end
    return scope
end
local function preOverlaps(scope)
    local adj, n = {}, 0
    ovp.FilterDescendantsInstances = {S.plot}
    for rec in pairs(scope) do
        n += 1
        if n > 350 then break end
        local pp = rec.pp
        local ok, found = pcall(function() return workspace:GetPartBoundsInBox(pp.CFrame, pp.Size + Vector3.new(0.4, 0.4, 0.4), ovp) end)
        if ok then
            for _, q in ipairs(found) do
                local o = Reg.partMap[q]
                if o and o ~= rec then
                    local d = obbDepth(pp.CFrame, pp.Size, q.CFrame, q.Size)
                    if d > 0.05 then
                        adj[rec] = adj[rec] or {}
                        local e = adj[rec][o]
                        if not e or d > e.depth then adj[rec][o] = {depth = d, aA = pp.Anchored, aB = q.Anchored, cA = pp.CanCollide, cB = q.CanCollide} end
                    end
                end
            end
        end
    end
    return adj
end
local function collAt(rec, s, evs, tAt)
    local v = s.coll
    for _, e in ipairs(evs) do if e.rec == rec and e.part == rec.pp and e.prop == "CanCollide" and e.t <= tAt then v = e.new end end
    return v
end
local function outTxt(d) return d == nil and "?" or (d > 1 and string.format("DISARIDA +%.1f", d) or string.format("icerde %+.1f", d)) end

local function analyze(op)
    if not S.tracking then return end
    local now = os.clock()
    local evs = M41.events()
    local lines = {}
    local affected, aset = {}, {}
    for rec, s in pairs(op.snap) do
        if rec.alive and rec.pp.Parent then
            local m = op.mv[rec]
            local pos = rec.pp.Position
            local dmove = (pos - s.pos).Magnitude
            local _, ang = s.cf:ToObjectSpace(rec.pp.CFrame):ToAxisAngle()
            if dmove > 0.05 or math.deg(ang) > 1 or (m and m.first) then
                local e = {rec = rec, s = s, m = m or {}, d = pos - s.pos, dist = dmove, rot = math.deg(ang), req = op.reqSet[rec] == true}
                affected[#affected + 1] = e; aset[rec] = e
            end
        end
    end
    local nReq, nDrag = 0, 0
    for _, e in ipairs(affected) do if e.req then nReq += 1 else nDrag += 1 end end
    local gone = 0
    for rec in pairs(op.snap) do if not rec.alive then gone += 1 end end
    -- hedef yorumlari
    local cands = {}
    for i = 1, math.min(op.args.n or #op.args, 8) do
        local v = op.args[i]
        if typeof(v) == "CFrame" then
            local _, d1 = bd(v.Position)
            cands[#cands + 1] = string.format("a%d dunya %s [%s]", i, v3(v.Position), outTxt(d1))
            if zonePart then local w = zonePart.CFrame * v; local _, d2 = bd(w.Position); cands[#cands + 1] = string.format("a%d zone-yerel->dunya %s [%s]", i, v3(w.Position), outTxt(d2)) end
        end
    end
    -- istenenlerin sonu
    local reqOut, reqIn, reqNo = 0, 0, 0
    for _, rec in ipairs(op.req) do
        local e = aset[rec]
        if not rec.alive or not e then reqNo += 1
        else
            local _, d = bd(rec.pp.Position)
            if d and d > 1 then reqOut += 1 else reqIn += 1 end
        end
    end
    local cls = (#op.req > 0 and reqNo == #op.req) and "DEGISMEDI (istek uygulanmadi/reddedildi)" or (reqOut > 0 and "ARSA DISINDA BITTI" or "ARSA ICINDE BITTI")
    stats[cls] = (stats[cls] or 0) + 1
    local byKey = stats["k:" .. op.key]
    if not byKey then byKey = {n = 0}; stats["k:" .. op.key] = byKey end
    byKey.n += 1; byKey[cls] = (byKey[cls] or 0) + 1
    lines[#lines + 1] = string.format("TASIMA OZET | %s %s | kaynak %s | istenen %d blok | gercekte hareket eden %d (istenen %d + ISTENMEDEN %d) | istenip hareket etmeyen %d | silinen %d | istenenlerin sonu: disarida %d icerde %d | SONUC %s | atlanan hizli islem %d",
        op.id, op.key, op.who, #op.req, #affected, nReq, nDrag, reqNo, gone, reqOut, reqIn, cls, nSkip)
    if #cands > 0 then lines[#lines + 1] = "TASIMA HEDEF YORUMLARI | " .. table.concat(cands, " | ") end
    -- istenen + etkilenen blok satirlari
    local adj = {}
    local cnt = 0
    for _, e in ipairs(affected) do cnt += 1; if cnt <= 40 then jointsOf(e.rec, adj) end end
    for _, r in ipairs(op.req) do jointsOf(r, adj) end
    table.sort(affected, function(a, b) if a.req ~= b.req then return a.req end return a.rec.id < b.rec.id end)
    for i, e in ipairs(affected) do
        if i > 40 then lines[#lines + 1] = string.format("TASIMA ... +%d blok daha (dosyada sinirli)", #affected - 40); break end
        local rec, s, m = e.rec, e.s, e.m
        -- neden
        local why = "ISTENEN"
        if not e.req then
            local rs = {}
            for _, ed in ipairs(adj[rec] or {}) do
                local y = ed.other
                if (op.reqSet[y] or aset[y]) and #rs < 3 then rs[#rs + 1] = string.format("BAGLI %s %s (%s%s)", y.name, y.id, ed.how, op.reqSet[y] and ", ISTENEN" or ", hareket eden") end
            end
            local ovs = {}
            for o, info in pairs(op.pre[rec] or {}) do
                if (op.reqSet[o] or aset[o]) and #ovs < 3 then
                    local phys = (info.cA and info.cB and not (info.aA and info.aB)) and "fizik itmesi olasi" or "fizik itmesi beklenmez (collide kapali veya ikisi anchor)"
                    ovs[#ovs + 1] = string.format("IC ICE IDI %s %s (derinlik %.2f, anchor %s/%s, collide %s/%s -> %s)%s", o.name, o.id, info.depth, tostring(info.aA), tostring(info.aB), tostring(info.cA), tostring(info.cB), phys, op.reqSet[o] and " [ISTENEN]" or "")
                end
            end
            local all = {}
            for _, x in ipairs(rs) do all[#all + 1] = x end
            for _, x in ipairs(ovs) do all[#all + 1] = x end
            local root = rec.pp.AssemblyRootPart
            if root then for y in pairs(op.reqSet) do if y.alive and y.pp.Parent and y.pp.AssemblyRootPart == root then all[#all + 1] = "AYNI FIZIK GRUBU (kok " .. root.Name .. ")"; break end end end
            why = #all > 0 and ("ISTENMEDEN GELDI: " .. table.concat(all, " ; ")) or "ISTENMEDEN GELDI: NEDEN BULUNAMADI (baglanti/ic ice yok; sunucu kendisi tasimis olabilir)"
        end
        -- zaman
        local fm = m.first and (m.first - op.t) * 1000
        local lm = m.last and (m.last - op.t) * 1000
        local startC = m.first and collAt(rec, s, evs, m.first) or s.coll
        local endC = m.last and collAt(rec, s, evs, m.last + 0.05) or s.coll
        local ch, chTxt, firstCh = 0, {}, nil
        for _, ev in ipairs(evs) do
            if ev.rec == rec and ev.t >= op.t - 0.3 and (ev.prop == "CanCollide" or ev.prop == "Anchored" or ev.prop == "CanTouch" or ev.prop == "CanQuery" or ev.prop == "Transparency" or ev.prop == "Size") then
                if #chTxt < 8 then chTxt[#chTxt + 1] = string.format("%+.0fms %s %s %s->%s", (ev.t - op.t) * 1000, ev.label, ev.prop, tostring(ev.old), tostring(ev.new)) end
                if ev.part == rec.pp and ev.prop == "CanCollide" then
                    if not m.first or (ev.t >= m.first - 0.05 and ev.t <= (m.last or now) + 0.05) then ch += 1 end
                    firstCh = firstCh or ev.t
                end
            end
        end
        local ck
        if not m.first then ck = "hareket gozlenmedi"
        elseif ch > 0 then ck = string.format("TASINIRKEN collision DEGISTI (%d gecis; baslangic %s -> bitis %s)", ch, tostring(startC), tostring(endC))
        elseif startC then ck = "TASINIRKEN collision ACIK" else ck = "TASINIRKEN collision KAPALI" end
        local _, d0 = bd(s.pos)
        local _, d1 = bd(rec.pp.Position)
        local leave = (d0 and d1 and d0 <= 1 and d1 > 1) and string.format(" | ARSA DISINA CIKTI%s", m.outT and string.format(" (istekten +%.0fms)", (m.outT - op.t) * 1000) or "") or ""
        lines[#lines + 1] = string.format("%s | %s %s | %s | delta %s (%.2f) rot %.1f | hareket basladi %s bitti %s | %s | anchor %s->%s | sinir %s -> %s%s | collide olaylari: %s",
            e.req and "TASINAN(ISTENEN)" or "TASINAN(ISTENMEDEN)", rec.name, rec.id, why, v3(e.d), e.dist, e.rot, fm and string.format("+%.0fms", fm) or "-", lm and string.format("+%.0fms", lm) or "-",
            ck, tostring(s.anch), tostring(rec.pp.Anchored), outTxt(d0), outTxt(d1), leave, #chTxt > 0 and table.concat(chTxt, " | ") or "yok")
        if #csvRows < 40000 then
            csvRows[#csvRows + 1] = string.format("%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s", wall(), op.id, cs(op.key), rec.id, cs(rec.name), e.req and "istenen" or "istenmeden",
                fm and string.format("%.0f", fm) or "", lm and string.format("%.0f", lm) or "", tostring(startC), tostring(endC), ch, tostring(d0 and d0 > 1), tostring(d1 and d1 > 1), cs(why))
        end
        M39.jev("tasima", {op = op.id, id = rec.id, req = e.req, ch = ch, first_ms = fm and math.floor(fm) or -1, out = d1 and d1 > 1 or false})
    end
    for _, rec in ipairs(op.req) do
        if not aset[rec] and rec.alive then lines[#lines + 1] = string.format("ISTENDI AMA HAREKET ETMEDI | %s %s | anchor=%s collide=%s", rec.name, rec.id, tostring(rec.pp.Anchored), tostring(rec.pp.CanCollide)) end
    end
    for _, l in ipairs(lines) do
        LF("TASIMA", l)
        if #moveOut < 5000 then moveOut[#moveOut + 1] = string.format("[%s] %s", wall(), l) end
    end
end
local function runWindow(op)
    local t0 = os.clock()
    while S.tracking and os.clock() - t0 < 4 do
        task.wait(0.05)
        local now = os.clock()
        for rec, s in pairs(op.snap) do
            if rec.alive and rec.pp.Parent then
                local pos = rec.pp.Position
                local m = op.mv[rec]
                if not m then m = {lastPos = s.pos}; op.mv[rec] = m end
                if (pos - m.lastPos).Magnitude > 0.02 then
                    m.last = now; m.lastPos = pos
                    if not m.first and (pos - s.pos).Magnitude > 0.05 then m.first = now end
                end
                if not m.outT and not s.out then local _, d = bd(pos); if d and d > 1 then m.outT = now end end
            end
        end
    end
    lastEnd = os.clock()
    active = nil
    pcall(analyze, op)
end
function M.onOp(full, args, now_, who)
    if not S.tracking or not S.plot or string.find(full, "BuildingTool", 1, true) then return end
    local list = recsFromArgs(args)
    if #list == 0 then return end
    local now = os.clock()
    if active then nSkip += 1; return end
    nOps += 1
    local op = {id = curOp and curOp.id or "?", key = reqKey(full, args), t = now, args = args, req = list, reqSet = {}, who = who, snap = {}, mv = {}}
    for _, r in ipairs(list) do op.reqSet[r] = true end
    local scope = buildScope(list)
    for rec in pairs(scope) do
        if rec.alive and rec.pp.Parent then
            local _, d = bd(rec.pp.Position)
            op.snap[rec] = {pos = rec.pp.Position, cf = rec.pp.CFrame, anch = rec.pp.Anchored, coll = rec.pp.CanCollide, out = d ~= nil and d > 1}
        end
    end
    op.pre = preOverlaps(scope)
    active = op
    task.spawn(runWindow, op)
end
function M.lines()
    local out = {"===== TASIMA OLAYLARI (v4.4) =====", "islem sayisi " .. nOps .. " | atlanan (onceki islem penceresi acikken) " .. nSkip, ""}
    for k, v in pairs(stats) do if string.sub(k, 1, 2) ~= "k:" then out[#out + 1] = string.format("  %-48s %d", k, v) end end
    out[#out + 1] = "--- ISLEM TURUNE GORE ---"
    for k, v in pairs(stats) do
        if string.sub(k, 1, 2) == "k:" then
            local p = {}
            for c, n in pairs(v) do if c ~= "n" then p[#p + 1] = c .. "=" .. n end end
            out[#out + 1] = string.format("  %s | %d islem | %s", string.sub(k, 3), v.n, table.concat(p, ", "))
        end
    end
    out[#out + 1] = "--- SON SATIRLAR ---"
    for i = math.max(1, #moveOut - 24), #moveOut do out[#out + 1] = moveOut[i] end
    return out
end
function M.reset() fresh() end
function M.start(run) LF("SISTEM", "v4.4 tasima analizi aktif | " .. CFG.OUT_OPS) end
local _wo44 = HK.winOpen
HK.winOpen = function(full, args, now_, who) _wo44(full, args, now_, who); pcall(M.onOp, full, args, now_, who) end
local _bs44 = buildSummary
buildSummary = function() local out = _bs44(); for _, l in ipairs(M.lines()) do out[#out + 1] = l end; return out end
local _ex44 = exportAll
exportAll = function()
    _ex44()
    writeOut(CFG.OUT_OPS, table.concat(moveOut, "\n"))
    writeOut(CFG.OUT_OPCSV, "wall,islem,tur,blok,ad,rol,ilk_hareket_ms,son_hareket_ms,collide_baslangic,collide_bitis,collide_gecis,basladi_disarida,bitti_disarida,neden\n" .. table.concat(csvRows, "\n") .. "\n")
end
return M
end)()
end)
if not okM then
    HK.V44 = setmetatable({}, {__index = function() return function() return {} end end})
    pcall(warn, "[TamIzle] V44 modulu yuklenemedi (arayuz yine acilir): " .. tostring(errM))
end end
-- ===================================================================== v4.4 MODULU SONU


-- ===================================================================== v4.5 MODULU: KARAKTER TEMAS / TUTMA / EFEKT IZLEYICI (YALNIZCA KENDI KARAKTERIN)
-- Karakterin kendi bloklarinla / haritayla temasi, ustunde durdugu parca, karaktere baglanan (weld/constraint) parcalar,
-- karakterin fizik grubuna giren parcalar (tutma/tasima), karakter uzerindeki efektler (particle vb.) ve yakin efektler.
-- Baska oyuncularin karakteri / bloklari kaydedilmez. Sadece gozlem.
HK.V45 = setmetatable({}, {__index = function() return function() return {} end end})
do local okM, errM = pcall(function()
HK.V45 = (function()
local M39 = HK.V39
local M = {}
local DIR45 = string.match(CFG.OUT_LOG, "^(.*/)") or ""
CFG.OUT_CHAR = DIR45 .. "karakter_temas_v45.csv"
CFG.OUT_CHARREP = DIR45 .. "karakter_rapor_v45.txt"
local rows, cur, held, fxOn, near, floorK, stat, dirty
local function fresh() rows, cur, held, fxOn, near, floorK, stat, dirty = {}, {}, {}, {}, {}, nil, {}, false end
fresh()
local function wall() return M39.wallStr() end
local function cs(x) return (tostring(x):gsub("[,\r\n]", ";")) end
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude; ovp.MaxParts = 80
local rcp = RaycastParams.new()
rcp.FilterType = Enum.RaycastFilterType.Exclude
local function exclList()
    local ex = {}
    for _, p in ipairs(Players:GetPlayers()) do if p.Character then ex[#ex + 1] = p.Character end end
    return ex
end
local function ctx()
    local now = os.clock()
    if curOp and now - curOp.t < 3 then return curOp.id .. " (" .. string.format("%.0f", (now - curOp.t) * 1000) .. "ms once)" end
    return "yakin istek yok"
end
local function row(ev, what, extra)
    if #rows < 60000 then
        rows[#rows + 1] = string.format("%s,%.2f,%s,%s,%s", wall(), os.clock() - S.t0, ev, cs(what), cs(extra or ""))
        dirty = true
    end
end
local function describe(part)
    local rec = Reg.partMap[part]
    if rec then return "blok", rec.name .. " " .. rec.id, rec end
    if blocksRoot and part:IsDescendantOf(blocksRoot) then return "baska", nil, nil end   -- baska arsa: kaydedilmez
    return "harita", part.Name, nil
end
local function partState(p)
    return string.format("anchor=%s collide=%s touch=%s saydam=%.2f", tostring(p.Anchored), tostring(p.CanCollide), tostring(p.CanTouch), p.Transparency)
end
local function contactStep(char, hrp, now)
    local ok, cf, size = pcall(function() local a, b = char:GetBoundingBox(); return a, b end)
    if not ok then return end
    ovp.FilterDescendantsInstances = exclList()
    local found = workspace:GetPartBoundsInBox(cf, size + Vector3.new(0.3, 0.3, 0.3), ovp)
    local seen = {}
    for _, q in ipairs(found) do
        local kind, name, rec = describe(q)
        if kind ~= "baska" then
            local key = rec and rec or q
            local k2 = (rec and (rec.id .. ":" .. q.Name)) or q
            seen[k2] = true
            if not cur[k2] then
                local _, ay = pcall(function() return char:FindFirstChildOfClass("Humanoid"):GetState().Name end)
                cur[k2] = {t = now, kind = kind, name = rec and (name .. " [" .. q.Name .. "]") or name, rec = rec}
                if kind == "blok" then
                    stat[rec.name] = stat[rec.name] or {n = 0, sum = 0}
                    L("KARAKTER", string.format("TEMAS BASLADI | blok %s | %s | karakter hizi %.1f | durum %s | elde %s | %s | son istek %s", cur[k2].name, partState(q), hrp.AssemblyLinearVelocity.Magnitude, tostring(ay), activeTool, rec.alive and ("yas " .. string.format("%.1fs", now - rec.born)) or "", ctx()))
                    row("temas_basla", cur[k2].name, partState(q))
                else
                    L("KARAKTER", string.format("TEMAS BASLADI | harita %s | %s | durum %s", name, partState(q), tostring(ay)))
                end
            end
        end
    end
    for k, e in pairs(cur) do
        if not seen[k] then
            cur[k] = nil
            local dur = now - e.t
            if e.kind == "blok" then
                local s = stat[e.rec.name]
                if s then s.n += 1; s.sum += dur end
                L("KARAKTER", string.format("TEMAS BITTI | blok %s | sure %.2fs | %s", e.name, dur, ctx()))
                row("temas_bitti", e.name, string.format("%.2fs", dur))
            else
                L("KARAKTER", string.format("TEMAS BITTI | harita %s | sure %.2fs", e.name, dur))
            end
        end
    end
end
local function floorStep(char, hrp, hum)
    rcp.FilterDescendantsInstances = exclList()
    local res = workspace:Raycast(hrp.Position, Vector3.new(0, -8, 0), rcp)
    local key, txt = "yok", "havada (8 stud altinda yuzey yok)"
    if res then
        local kind, name, rec = describe(res.Instance)
        if kind == "blok" then key, txt = rec.id, string.format("blok %s [%s] | %s | mesafe %.2f", name, res.Instance.Name, partState(res.Instance), res.Distance)
        elseif kind == "harita" then key, txt = res.Instance, string.format("harita %s | mesafe %.2f", name, res.Distance)
        else key, txt = "baska", "baska arsa (kaydedilmez)" end
    end
    if key ~= floorK then
        floorK = key
        L("KARAKTER", string.format("ZEMIN DEGISTI | %s | Humanoid.FloorMaterial=%s | durum %s | %s", txt, tostring(hum.FloorMaterial), tostring(hum:GetState().Name), ctx()))
        row("zemin", txt, tostring(hum.FloorMaterial))
    end
end
local function heldStep(char, hrp, now)
    local set = {}
    -- karakterden disariya baglanan weld / constraint
    for _, d in ipairs(char:GetDescendants()) do
        local a, b, how
        if d:IsA("JointInstance") or d:IsA("WeldConstraint") then a, b, how = d.Part0, d.Part1, d.ClassName .. ":" .. d.Name
        elseif d:IsA("Constraint") then
            local a0, a1 = d.Attachment0, d.Attachment1
            a, b, how = a0 and a0.Parent, a1 and a1.Parent, d.ClassName .. ":" .. d.Name
        end
        if a and b then
            local ina, inb = a:IsDescendantOf(char), b:IsDescendantOf(char)
            if ina ~= inb then
                local other = ina and b or a
                local kind, name = describe(other)
                if kind ~= "baska" and not (other.Parent and other.Parent:IsA("Accessory")) and not (other.Parent and other.Parent:IsA("Tool")) then
                    set["bag:" .. how .. ">" .. kind .. ":" .. tostring(name or other.Name)] = true
                end
            end
        end
    end
    -- karakterin fizik grubuna giren parcalar
    pcall(function()
        for _, p in ipairs(hrp:GetConnectedParts(true)) do
            if not p:IsDescendantOf(char) then
                local kind, name = describe(p)
                if kind ~= "baska" then set["grup:" .. kind .. ":" .. tostring(name or p.Name)] = true end
            end
        end
    end)
    for k in pairs(set) do
        if not held[k] then
            held[k] = now
            L("KARAKTER", string.format("TUTMA/BAGLANTI BASLADI | %s | karakter ag sahibi %s | elde %s | %s", k, isnetworkowner and tostring(select(2, pcall(isnetworkowner, hrp))) or "?", activeTool, ctx()))
            row("tutma_basla", k, "")
        end
    end
    for k, t in pairs(held) do
        if not set[k] then
            held[k] = nil
            L("KARAKTER", string.format("TUTMA/BAGLANTI BITTI | %s | sure %.2fs | %s", k, now - t, ctx()))
            row("tutma_bitti", k, string.format("%.2fs", now - t))
        end
    end
end
local FXC = {ParticleEmitter = true, Fire = true, Smoke = true, Sparkles = true, Beam = true, Trail = true, Highlight = true, Explosion = true, PointLight = true, SpotLight = true, SurfaceLight = true, Sound = true}
local function fxChar(char)
    for _, d in ipairs(char:GetDescendants()) do
        if FXC[d.ClassName] and not fxOn[d] then
            fxOn[d] = true
            local ok, desc = pcall(fxDesc, d, false)
            L("KARAKTER", string.format("KARAKTERDE EFEKT | %s %s | ebeveyn %s | %s | %s", d.ClassName, d.Name, d.Parent and d.Parent.Name or "?", ok and desc or "?", ctx()))
            row("efekt_karakter", d.ClassName .. " " .. d.Name, d.Parent and d.Parent.Name or "?")
        end
    end
    for d in pairs(fxOn) do
        if not d.Parent or not d:IsDescendantOf(char) then fxOn[d] = nil; L("KARAKTER", string.format("KARAKTERDEN EFEKT KALKTI | %s %s", d.ClassName, d.Name)) end
    end
end
local function nearFx(hrp)
    local set = {}
    for _, rec in ipairs(Reg.fxRecs) do
        if rec.alive then
            for _, d in ipairs(rec.fx) do
                local host = d.Parent
                if host and host:IsA("Attachment") then host = host.Parent end
                if host and host:IsA("BasePart") then
                    local dist = (host.Position - hrp.Position).Magnitude
                    local en = true
                    pcall(function() if d.Enabled ~= nil then en = d.Enabled end end)
                    if dist < 8 and en then set[d] = string.format("%s %s | %s %s | mesafe %.1f", rec.name, rec.id, d.ClassName, d.Name, dist) end
                end
            end
        end
    end
    for d, txt in pairs(set) do
        if not near[d] then near[d] = true; L("KARAKTER", "YAKIN EFEKT (8 stud icinde, acik) | " .. txt); row("yakin_efekt", txt, "") end
    end
    for d in pairs(near) do if not set[d] then near[d] = nil end end
end
function M.loop(run)
    local tick = 0
    while S.tracking and S.runId == run do
        task.wait(0.1)
        tick += 1
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hrp and hum then
            local now = os.clock()
            pcall(contactStep, char, hrp, now)
            if tick % 2 == 0 then pcall(floorStep, char, hrp, hum) end
            if tick % 5 == 0 then pcall(heldStep, char, hrp, now); pcall(fxChar, char) end
            if tick % 10 == 0 then pcall(nearFx, hrp) end
        end
    end
end
function M.lines()
    local out = {"===== KARAKTER TEMAS / TUTMA / EFEKT (v4.5) =====", "yalnizca kendi karakterin; baska arsa/oyuncu kaydedilmez", ""}
    local now = os.clock()
    out[#out + 1] = "--- SU AN TEMAS ---"
    local n = 0
    for _, e in pairs(cur) do n += 1; out[#out + 1] = string.format("  %s %s | %.1fs'dir", e.kind, e.name, now - e.t) end
    if n == 0 then out[#out + 1] = "  (yok)" end
    out[#out + 1] = "--- SU AN TUTMA / BAGLANTI / FIZIK GRUBU ---"
    n = 0
    for k, t in pairs(held) do n += 1; out[#out + 1] = string.format("  %s | %.1fs'dir", k, now - t) end
    if n == 0 then out[#out + 1] = "  (yok)" end
    out[#out + 1] = "--- KARAKTERDEKI EFEKTLER ---"
    n = 0
    for d in pairs(fxOn) do n += 1; out[#out + 1] = "  " .. d.ClassName .. " " .. d.Name .. " (" .. (d.Parent and d.Parent.Name or "?") .. ")" end
    if n == 0 then out[#out + 1] = "  (yok)" end
    out[#out + 1] = "--- TEMAS ISTATISTIGI (blok turune gore: temas sayisi, toplam sure) ---"
    local names = {}
    for k in pairs(stat) do names[#names + 1] = k end
    table.sort(names)
    for _, k in ipairs(names) do out[#out + 1] = string.format("  %-20s %d temas | %.1fs", k, stat[k].n, stat[k].sum) end
    return out
end
function M.reset() fresh() end
function M.start(run)
    LF("SISTEM", "v4.5 karakter izleyici aktif (yalnizca kendi karakterin) | " .. CFG.OUT_CHAR)
    task.spawn(M.loop, run)
    task.spawn(function()
        while S.tracking and S.runId == run do
            task.wait(5)
            if dirty then dirty = false; writeOut(CFG.OUT_CHAR, "wall,rel_s,olay,ne,ek\n" .. table.concat(rows, "\n") .. "\n") end
        end
    end)
    bind("run", workspace.DescendantAdded:Connect(function(d)
        if not S.tracking then return end
        local char = LP.Character
        if not char then return end
        if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
            local ok, a, b = pcall(function() return d.Part0, d.Part1 end)
            if ok and a and b and (a:IsDescendantOf(char) ~= b:IsDescendantOf(char)) then
                local other = a:IsDescendantOf(char) and b or a
                local kind, name = describe(other)
                if kind ~= "baska" then L("KARAKTER", string.format("KARAKTERE BAGLANDI (yeni %s) | %s %s | %s | %s", d.ClassName, kind, tostring(name or other.Name), d:GetFullName(), ctx())) end
            end
        end
    end))
end
local _bs45 = buildSummary
buildSummary = function() local out = _bs45(); for _, l in ipairs(M.lines()) do out[#out + 1] = l end; return out end
local _ex45 = exportAll
exportAll = function()
    _ex45()
    writeOut(CFG.OUT_CHAR, "wall,rel_s,olay,ne,ek\n" .. table.concat(rows, "\n") .. "\n")
    writeOut(CFG.OUT_CHARREP, table.concat(M.lines(), "\n"))
end
return M
end)()
end)
if not okM then
    HK.V45 = setmetatable({}, {__index = function() return function() return {} end end})
    pcall(warn, "[TamIzle] V45 modulu yuklenemedi (arayuz yine acilir): " .. tostring(errM))
end end
-- ===================================================================== v4.5 MODULU SONU

-- ===================================================================== v4.6 MODULU: ERKEN KAYIT (BASLA'dan once giden istekler de benim scriptimden gecer)
-- Kancalar script yuklenir yuklenmez kurulur; BASLA'ya basilmadan once giden arac istekleri (oyunun kendi scriptleri, Placer, executor) on kayit tamponuna girer
-- ve BASLA'da loga yazilir. Istekleri DEGISTIRMEZ / ENGELLEMEZ / geciktirmez; sadece gorur ve ayni haliyle sunucuya birakir.
HK.V46 = setmetatable({}, {__index = function() return function() return {} end end})
do local okM, errM = pcall(function()
HK.V46 = (function()
local M39 = HK.V39
local M = {}
local buf, nTotal = {}, 0
local function fmtMs(ms) return os.date("!%H:%M:%S", math.floor(ms / 1000)) .. string.format(".%03d", ms % 1000) end
function M.preReq(method, remote, args, src, fromExec, cs)
    if typeof(remote) ~= "Instance" then return end
    local full = fullName(remote)
    if not (isBuild(full, remote.Name) or isRelevant(full, remote.Name)) then return end
    nTotal += 1
    local okT, ms = pcall(function() return DateTime.now().UnixTimestampMillis end)
    local who = "yok(exec?)"
    if typeof(cs) == "Instance" then who = fullName(cs):match("([^.]+%.[^.]+)$") or cs.Name end
    local okS, argS = pcall(summArgs, args, true)
    if #buf >= 300 then table.remove(buf, 1) end
    buf[#buf + 1] = {ms = okT and ms or os.time() * 1000, method = method, src = src, full = full, who = who, exec = fromExec, args = okS and argS or "?"}
end
HK.preReq = M.preReq
function M.lines()
    local out = {"===== BASLA ONCESI ISTEKLER (v4.6 erken kayit) =====", string.format("tampondaki %d | toplam yakalanan %d (kancalar script yuklenince acildi)", #buf, nTotal), ""}
    for _, e in ipairs(buf) do
        out[#out + 1] = string.format("%s UTC | %s(%s) | kaynak %s%s | %s | %s", fmtMs(e.ms), e.method, e.src, e.who, e.exec and " (executor)" or "", e.full, e.args)
    end
    return out
end
function M.reset() end   -- tampon BASLA'da loga akitilir; reset'te silinmez
function M.start(run)
    if #buf > 0 then
        LF("ISTEK", string.format("BASLA ONCESI ISTEKLER | %d kayit (toplam yakalanan %d)", #buf, nTotal))
        for _, e in ipairs(buf) do
            LF("ISTEK", string.format("ON KAYIT | %s UTC | %s(%s) | kaynak %s%s | %s | %s", fmtMs(e.ms), e.method, e.src, e.who, e.exec and " (executor)" or "", e.full, e.args))
            M39.jev("onkayit", {full = e.full, who = e.who, method = e.method})
        end
        buf = {}
    end
end
return M
end)()
end)
if not okM then
    HK.V46 = setmetatable({}, {__index = function() return function() return {} end end})
    pcall(warn, "[TamIzle] V46 modulu yuklenemedi (arayuz yine acilir): " .. tostring(errM))
end end
-- ===================================================================== v4.6 MODULU SONU






-- ===================================================================== v4.7 MODULU: HYDROXIDE OZU (sadece OKUMA / GOZLEM)
-- Hydroxide'dan alinan, analize yarayan parcalar: buffer arguman cozumleyici, cagiran fonksiyon (kaynak:satir), remote dinleyici haritasi
-- (getconnections), arac scriptlerinin sabit/alt fonksiyon/upvalue dokumu (salt okunur), istege bagli Bindable izleme.
-- ALINMADI: remote engelleme/yok sayma, tekrar gonderme, upvalue/sabit DEGISTIRME. Hicbir istek degistirilmez.
HK.V47 = setmetatable({}, {__index = function() return function() return {} end end})
do local okM, errM = pcall(function()
HK.V47 = (function()
local M = {}
local DIR47 = string.match(CFG.OUT_LOG, "^(.*/)") or ""
CFG.OUT_BUF = DIR47 .. "buffer_istekleri_v47.txt"
CFG.OUT_CALLER = DIR47 .. "cagiran_fonksiyonlar_v47.txt"
CFG.OUT_LISTEN = DIR47 .. "remote_dinleyicileri_v47.txt"
CFG.OUT_SCRDUMP = DIR47 .. "arac_script_dokumu_v47.txt"
CFG.OUT_BIND = DIR47 .. "bindable_izleme_v47.txt"
local MYSRC = "?"
pcall(function() MYSRC = debug.info(1, "s") end)
local dinfo = debug.info
local getconsts = (debug and debug.getconstants) or getconstants
local getprotos = (debug and debug.getprotos) or getprotos
local getupvals = (debug and debug.getupvalues) or getupvalues
local getsclosure = getscriptclosure or getscriptfunction
local bufRows, callers, callerOrder, bindRows, bindStat
local function fresh() bufRows, callers, callerOrder, bindRows, bindStat = {}, {}, {}, {}, {} end
fresh()
M.bindOn = false

-- ---------------------------------------------------------------- BUFFER cozumleyici (Hydroxide methods/string.lua'dan sadelestirildi)
local function bufContents(b)
    local okL, n = pcall(buffer.len, b)
    if not okL then return nil, 0 end
    local okS, s = pcall(buffer.tostring, b)
    if okS and type(s) == "string" then return s, n end
    local ch = {}
    for i = 0, math.min(n, 4096) - 1 do local ok, v = pcall(buffer.readu8, b, i); ch[#ch + 1] = string.char(ok and v or 0) end
    return table.concat(ch), n
end
local function hexOf(s, max)
    local t = {}
    for i = 1, math.min(#s, max) do t[#t + 1] = string.format("%02X", s:byte(i)) end
    return table.concat(t, " ") .. ((#s > max) and " ..." or "")
end
local function asciiRuns(s, maxRuns)
    local out, cur, st = {}, {}, nil
    for i = 1, #s + 1 do
        local c = s:byte(i)
        if c and c >= 32 and c <= 126 then
            if not st then st = i end
            cur[#cur + 1] = string.char(c)
        else
            if st and #cur >= 3 then out[#out + 1] = string.format("@%d %q", st - 1, table.concat(cur)); if #out >= maxRuns then break end end
            cur, st = {}, nil
        end
    end
    return out
end
local function guessNums(b, n)
    local out = {}
    for off = 0, math.min(n, 64) - 4, 4 do
        local okF, f = pcall(buffer.readf32, b, off)
        local okI, i = pcall(buffer.readi32, b, off)
        if okF and f == f and math.abs(f) > 1e-4 and math.abs(f) < 1e6 then out[#out + 1] = string.format("@%d f32=%.4g", off, f)
        elseif okI and math.abs(i) < 1e7 then out[#out + 1] = string.format("@%d i32=%d", off, i) end
        if #out >= 16 then break end
    end
    return out
end
M.bufStr = function(b)
    local s, n = bufContents(b)
    if not s then return "buffer(?)" end
    return string.format("buffer(len=%d,hex=%s)", n, hexOf(s, 48))
end
local function findBuffers(v, path, depth, acc)
    local t = typeof(v)
    if t == "buffer" then acc[#acc + 1] = {path = path, b = v}
    elseif t == "table" and depth < 4 then
        for k, vv in pairs(v) do findBuffers(vv, path .. "[" .. tostring(k) .. "]", depth + 1, acc); if #acc > 8 then return end end
    end
end
local function bufReport(full, args, who)
    local acc = {}
    for i = 1, math.min(args.n or #args, 12) do findBuffers(args[i], "arg" .. i, 0, acc) end
    if #acc == 0 then return end
    for _, e in ipairs(acc) do
        local s, n = bufContents(e.b)
        if s then
            local runs = asciiRuns(s, 6)
            local nums = guessNums(e.b, n)
            bufRows[#bufRows + 1] = string.format("[%s] %s | %s | kaynak %s | uzunluk %d\n  hex: %s\n  yazi: %s\n  sayi tahmini: %s",
                stampStr(), full, e.path, tostring(who), n, hexOf(s, 128), #runs > 0 and table.concat(runs, " ") or "-", #nums > 0 and table.concat(nums, " ") or "-")
            if #bufRows > 400 then table.remove(bufRows, 1) end
            L("ISTEK", string.format("BUFFER | %s | %s len %d | %s", full, e.path, n, hexOf(s, 24)))
        end
    end
end

-- ---------------------------------------------------------------- CAGIRAN FONKSIYON (Hydroxide: getInfo(3).func) -> kaynak:satir, ilk yabanci kare
local function callerFrame()
    for lvl = 3, 24 do
        local ok, s, l, n = pcall(dinfo, lvl, "sln")
        if not ok or s == nil then break end
        if s ~= MYSRC and s ~= "[C]" then
            return string.format("%s:%s%s", tostring(s), tostring(l), (n and n ~= "") and (" " .. n .. "()") or ""), s
        end
    end
    return "?(sadece C/izleyici kareleri)", "?"
end
local function noteCaller(full, who, fr)
    local key = full .. " <= " .. fr
    local c = callers[key]
    if not c then
        c = {n = 0, full = full, fr = fr, who = who, first = stampStr()}; callers[key] = c; callerOrder[#callerOrder + 1] = key
        L("ISTEK", string.format("CAGIRAN YENI | %s | fonksiyon %s | script %s", full, fr, tostring(who)))
    end
    c.n += 1
end

local _re47 = HK.rawEmit
HK.rawEmit = function(method, src, args, who, full, opId)
    _re47(method, src, args, who, full, opId)
    if not S.tracking then return end
    pcall(function() local fr = callerFrame(); noteCaller(full, who, fr) end)
    pcall(bufReport, full, args, who)
end
local _old47 = HK.rawSerOld
if _old47 then HK.rawSerOld = function(v, depth) if typeof(v) == "buffer" then return M.bufStr(v) end return _old47(v, depth) end end
local _ser47 = HK.rawSer
HK.rawSer = function(v, depth)
    if typeof(v) == "buffer" then return M.bufStr(v) end
    return _ser47(v, depth)
end

-- ---------------------------------------------------------------- REMOTE DINLEYICI HARITASI (getconnections; salt okunur)
local function fnDesc(f)
    if type(f) ~= "function" then return "?" end
    local ok, s, l, n = pcall(dinfo, f, "sln")
    if not ok then return "?" end
    return string.format("%s:%s%s", tostring(s), tostring(l), (n and n ~= "") and (" " .. n .. "()") or "")
end
function M.listenLines()
    local out = {"===== REMOTE DINLEYICILERI (v4.7, getconnections; hangi istemci fonksiyonu sunucu sinyalini isliyor) ====="}
    if type(getconnections) ~= "function" then out[#out + 1] = "getconnections yok (executor destegi yok)"; return out end
    local roots = {RepStorage, workspace}
    local ch = LP.Character
    if ch then roots[#roots + 1] = ch end
    local bp = LP:FindFirstChildOfClass("Backpack")
    if bp then roots[#roots + 1] = bp end
    local n = 0
    for _, r in ipairs(roots) do
        for _, d in ipairs(r:GetDescendants()) do
            local isEv = d:IsA("RemoteEvent") or d:IsA("UnreliableRemoteEvent")
            local isB = d:IsA("BindableEvent")
            if (isEv or isB) then
                local full = fullName(d)
                if isBuild(full, d.Name) or isRelevant(full, d.Name) or isB and (isBuild(full, d.Name)) or r ~= workspace then
                    local sig = isEv and d.OnClientEvent or d.Event
                    local okC, conns = pcall(getconnections, sig)
                    if okC and type(conns) == "table" and #conns > 0 then
                        out[#out + 1] = string.format("%s (%s) | %d dinleyici", full, d.ClassName, #conns)
                        for i, c in ipairs(conns) do
                            local f; pcall(function() f = c.Function end)
                            local en; pcall(function() en = c.Enabled end)
                            out[#out + 1] = string.format("   #%d %s%s", i, fnDesc(f), en == false and " [kapali]" or "")
                            if i >= 8 then break end
                        end
                        n += 1
                        if n > 120 then out[#out + 1] = "... (sinir)"; return out end
                    end
                end
            end
        end
    end
    if n == 0 then out[#out + 1] = "dinleyicisi gorunen remote yok" end
    return out
end

-- ---------------------------------------------------------------- ARAC SCRIPT DOKUMU (sabitler / alt fonksiyonlar / upvalue tipleri; SALT OKUNUR)
local function constStr(v)
    local t = typeof(v)
    if t == "string" then return string.format("%q", #v > 60 and (v:sub(1, 60) .. "...") or v) end
    if t == "number" or t == "boolean" then return tostring(v) end
    return "<" .. t .. ">"
end
local function dumpFn(f, ind, depth, out, seen)
    if seen[f] or #out > 3000 then return end
    seen[f] = true
    out[#out + 1] = ind .. "fn " .. fnDesc(f)
    if getconsts then
        local ok, cs = pcall(getconsts, f)
        if ok and type(cs) == "table" then
            local parts, uniq = {}, {}
            for _, c in pairs(cs) do
                local s = constStr(c)
                if not uniq[s] and s ~= "<nil>" then uniq[s] = true; parts[#parts + 1] = s end
                if #parts >= 80 then break end
            end
            if #parts > 0 then out[#out + 1] = ind .. "  sabitler: " .. table.concat(parts, " ") end
        end
    end
    if getupvals then
        local ok, ups = pcall(getupvals, f)
        if ok and type(ups) == "table" then
            local parts = {}
            for k, v in pairs(ups) do
                local t = typeof(v)
                local sv = (t == "Instance") and ("Instance:" .. (pcall(function() return v.Name end) and v.Name or "?")) or ((t == "number" or t == "boolean" or t == "string") and constStr(v) or ("<" .. t .. ">"))
                parts[#parts + 1] = tostring(k) .. "=" .. sv
                if #parts >= 30 then break end
            end
            if #parts > 0 then out[#out + 1] = ind .. "  upvalue: " .. table.concat(parts, " ") end
        end
    end
    if getprotos and depth < 3 then
        local ok, ps = pcall(getprotos, f)
        if ok and type(ps) == "table" then
            for _, p in ipairs(ps) do if type(p) == "function" then dumpFn(p, ind .. "  ", depth + 1, out, seen) end end
        end
    end
end
function M.scriptDump()
    local out = {"===== ARAC SCRIPT DOKUMU (v4.7; oyunun kendi arac LocalScript'leri, salt okunur sabit/alt fonksiyon/upvalue) =====",
        "amac: oyunun kendi istemci kodunun hangi ozellik adlarini (CanCollide, Velocity, CFrame...) ve hangi istek argumanlarini kullandigini gormek"}
    if not getsclosure then out[#out + 1] = "getscriptclosure yok (executor destegi yok)"; return out end
    local targets = {}
    local function addFrom(root)
        if not root then return end
        for _, d in ipairs(root:GetDescendants()) do
            if (d:IsA("LocalScript") or d:IsA("ModuleScript")) and (d:FindFirstAncestorOfClass("Tool") or d.Name == "InputLocalScript") then targets[#targets + 1] = d end
        end
    end
    addFrom(LP.Character); addFrom(LP:FindFirstChildOfClass("Backpack"))
    local ils = RepStorage:FindFirstChild("InputLocalScript"); if ils then targets[#targets + 1] = ils end
    local ps = LP:FindFirstChildOfClass("PlayerScripts")
    if ps then for _, d in ipairs(ps:GetDescendants()) do if d:IsA("LocalScript") and (d.Name:find("Input") or d.Name:find("Build") or d.Name:find("Tool")) then targets[#targets + 1] = d end end end
    for _, sc in ipairs(targets) do
        out[#out + 1] = ""
        out[#out + 1] = "=== " .. fullName(sc) .. " (" .. sc.ClassName .. ")"
        local ok, f = pcall(getsclosure, sc)
        if ok and type(f) == "function" then dumpFn(f, "  ", 0, out, {}) else out[#out + 1] = "  (closure alinamadi)" end
        if #out > 3000 then out[#out + 1] = "... (sinir)"; break end
    end
    return out
end

-- ---------------------------------------------------------------- BINDABLE IZLEME (istege bagli; varsayilan KAPALI)
function M.onBind(inst, method, args, fromExec)
    if not (S.tracking and M.bindOn) then return end
    local full = fullName(inst)
    local st = bindStat[full]
    if not st then st = {n = 0, ex = fromExec}; bindStat[full] = st end
    st.n += 1
    if st.n <= 6 then
        local okA, a = pcall(summArgs, args, true)
        local fr = callerFrame()
        bindRows[#bindRows + 1] = string.format("[%s] %s:%s | %s | cagiran %s%s", stampStr(), full, method, okA and a or "?", fr, fromExec and " (executor)" or "")
        L("ISTEK", "BINDABLE | " .. bindRows[#bindRows])
        if #bindRows > 600 then table.remove(bindRows, 1) end
    end
end
function M.installBind()
    GENV.MRLUK47_OnBind = M.onBind
    if GENV.MRLUK47_BindHooked ~= nil then return GENV.MRLUK47_BindHooked end
    local ok = pcall(function()
        KANCA().din.tamB = {ic = function(m, self, a, via, exec)
            local cb = GENV.MRLUK47_OnBind; local cn = typeof(self) == "Instance" and self.ClassName
            if cb and (cn == "BindableEvent" or cn == "BindableFunction") then cb(self, m, a, exec) end
        end}
        KANCA().dnB = true
    end)
    GENV.MRLUK47_BindHooked = ok
    LF("SISTEM", ok and "BINDABLE kancasi kuruldu (Fire/Invoke izlenir, degistirilmez)" or "BINDABLE kancasi kurulamadi")
    return ok
end

function M.bufLines()
    local out = {"===== BUFFER ARGUMANLI ISTEKLER (v4.7) =====", #bufRows .. " kayit"}
    for _, r in ipairs(bufRows) do out[#out + 1] = r end
    if #bufRows == 0 then out[#out + 1] = "(buffer argumanli istek gorulmedi)" end
    return out
end
function M.callerLines()
    local out = {"===== CAGIRAN FONKSIYONLAR (v4.7; her remote icin istegi yapan ilk yabanci fonksiyon: kaynak:satir) =====",
        "ayni remote'u farkli kaynaklar cagiriyorsa (oyunun LocalScript'i / executor scripti) burada ayrilir"}
    table.sort(callerOrder, function(a, b) return callers[a].full < callers[b].full end)
    for _, k in ipairs(callerOrder) do
        local c = callers[k]
        out[#out + 1] = string.format("%5d x | %s | %s | script %s | ilk %s", c.n, c.full, c.fr, tostring(c.who), c.first)
    end
    if #callerOrder == 0 then out[#out + 1] = "(kayit yok)" end
    return out
end
function M.bindLines()
    local out = {"===== BINDABLE IZLEME (v4.7) =====", M.bindOn and "durum ACIK" or "durum KAPALI (dugmeden ac, sonra BASLA)", "--- sayac ---"}
    for full, st in pairs(bindStat) do out[#out + 1] = string.format("%6d x %s%s", st.n, full, st.ex and " (executor)" or "") end
    out[#out + 1] = "--- ornekler (her bindable icin ilk 6) ---"
    for _, r in ipairs(bindRows) do out[#out + 1] = r end
    return out
end
function M.reset() fresh() end
function M.start(run)
    if M.bindOn then M.installBind() end
    LF("SISTEM", string.format("v4.7 HYDROXIDE OZU | buffer cozum, cagiran fonksiyon, dinleyici haritasi, script dokumu | bindable %s | debug.info %s getconnections %s getscriptclosure %s",
        M.bindOn and "ACIK" or "kapali", dinfo and "var" or "yok", type(getconnections) == "function" and "var" or "yok", getsclosure and "var" or "yok"))
end
local _ex47 = exportAll
exportAll = function()
    _ex47()
    writeOut(CFG.OUT_BUF, table.concat(M.bufLines(), "\n"))
    writeOut(CFG.OUT_CALLER, table.concat(M.callerLines(), "\n"))
    writeOut(CFG.OUT_BIND, table.concat(M.bindLines(), "\n"))
    local okL, ll = pcall(M.listenLines)
    if okL then writeOut(CFG.OUT_LISTEN, table.concat(ll, "\n")) end
end
return M
end)()
end)
if not okM then
    HK.V47 = setmetatable({}, {__index = function() return function() return {} end end})
    pcall(warn, "[TamIzle] V47 modulu yuklenemedi (arayuz yine acilir): " .. tostring(errM))
end end
-- ===================================================================== v4.7 MODULU SONU


-- ===================================================================== ARAYUZ
local TABS = {"Remote", "Bloklar", "Servo", "Harita", "Tool", "Perf", "Zaman", "Kayit"}
local tabBuf, tabDirty, curTab = {}, {}, "Zaman"
for _, t in ipairs(TABS) do tabBuf[t] = {} end
local CAT_TAB = {ZAMAN = "Bloklar", ETKI = "Bloklar", SILME = "Bloklar", FIZIK = "Bloklar", ANOMALI = "Bloklar", AG = "Perf", ISARET = "Zaman", COL = "Bloklar", SCALE = "Bloklar", DEFTER = "Zaman", TASIMA = "Bloklar", KARAKTER = "Tool", YORUNGE = "Bloklar", ICICE = "Bloklar", ARSADISI = "Bloklar", OKUMA = "Remote", ARGANLAM = "Remote", ISTEK = "Remote", GELEN = "Remote", SONUC = "Remote", ISLEM = "Tool", TOOL = "Tool", TIK = "Tool", TUS = "Tool",
    BLOK = "Bloklar", BAGLANTI = "Servo", MEKANIZ = "Servo", SERVO = "Servo", EFEKT = "Servo", ICERIK = "Servo", AYAR = "Servo", HARITA = "Harita", PERF = "Perf", TEMAS = "Bloklar", KUVVET = "Servo", MOVER = "Servo", KART = "Bloklar", YAZIM = "Servo"}
local function ringPush(t, line)
    local b = tabBuf[t]
    b[#b + 1] = line
    if #b > 160 then table.remove(b, 1) end
    tabDirty[t] = true
end
UI.push = function(cat, line)
    local short = #line > 230 and (line:sub(1, 230) .. "...") or line
    ringPush("Zaman", short)
    local t = CAT_TAB[cat]
    if t then ringPush(t, short) end
end
local function tabText(t)
    local b, parts, len = tabBuf[t], {}, 0
    for i = #b, 1, -1 do
        len += #b[i] + 1
        if len > 12000 then break end
        parts[#parts + 1] = b[i]
    end
    local out = {}
    for i = #parts, 1, -1 do out[#out + 1] = parts[i] end
    return table.concat(out, "\n")
end

local gui, uiAlive, uiConns = nil, true, {}
local BG, BG2, FG = Color3.fromRGB(18, 18, 22), Color3.fromRGB(32, 33, 38), Color3.fromRGB(230, 230, 236)
local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function mkBtn(parent, txt, color, cb)
    local b = mk("TextButton", {Size = UDim2.new(1, -8, 0, 26), BackgroundColor3 = color or Color3.fromRGB(50, 70, 110), TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.Code, TextSize = 13, Text = txt, BorderSizePixel = 0}, parent)
    b.MouseButton1Click:Connect(function() cb(b) end)
    return b
end

gui = mk("ScreenGui", {Name = "MRLUK_TamIzleV3Gui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9999}, nil)
do
    local parented = false
    pcall(function() if gethui then gui.Parent = gethui(); parented = gui.Parent ~= nil end end)
    if not parented then pcall(function() gui.Parent = CoreGui; parented = gui.Parent ~= nil end) end
    if not parented then pcall(function() gui.Parent = LP:FindFirstChildOfClass("PlayerGui") or LP:WaitForChild("PlayerGui", 5) end) end
end
local main = mk("Frame", {Size = UDim2.fromOffset(460, 400), Position = UDim2.fromOffset(12, 12), BackgroundColor3 = BG, BorderSizePixel = 0, Active = true}, gui)
mk("UICorner", {CornerRadius = UDim.new(0, 6)}, main)
local title = mk("TextLabel", {Size = UDim2.new(1, -56, 0, 24), BackgroundColor3 = Color3.fromRGB(40, 42, 52), TextColor3 = Color3.fromRGB(230, 200, 150),
    Font = Enum.Font.Code, TextSize = 13, Text = " MRLUK TamIzle v4.7 - Full Build Analyzer", TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0}, main)
local body = mk("Frame", {Size = UDim2.new(1, 0, 1, -24), Position = UDim2.fromOffset(0, 24), BackgroundTransparency = 1}, main)
local minB = mk("TextButton", {Size = UDim2.fromOffset(28, 24), Position = UDim2.new(1, -56, 0, 0), BackgroundColor3 = Color3.fromRGB(60, 60, 70), TextColor3 = FG, Font = Enum.Font.Code, TextSize = 14, Text = "-", BorderSizePixel = 0}, main)
local closeB = mk("TextButton", {Size = UDim2.fromOffset(28, 24), Position = UDim2.new(1, -28, 0, 0), BackgroundColor3 = Color3.fromRGB(150, 60, 60), TextColor3 = FG, Font = Enum.Font.Code, TextSize = 14, Text = "X", BorderSizePixel = 0}, main)
local minimized = false
minB.MouseButton1Click:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    main.Size = minimized and UDim2.fromOffset(460, 24) or UDim2.fromOffset(460, 400)
end)
-- surukleme
do
    local dragging, dragStart, startPos
    title.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; startPos = main.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    uiConns[#uiConns + 1] = UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end
local statusLbl = mk("TextLabel", {Size = UDim2.new(1, -8, 0, 34), Position = UDim2.fromOffset(4, 4), BackgroundColor3 = BG2, TextColor3 = Color3.fromRGB(230, 200, 150),
    Font = Enum.Font.Code, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = " Beklemede", BorderSizePixel = 0}, body)
local b1 = mk("TextButton", {Size = UDim2.new(0.28, -6, 0, 28), Position = UDim2.fromOffset(4, 42), BackgroundColor3 = Color3.fromRGB(60, 110, 70), TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.Code, TextSize = 14, Text = "BASLA", BorderSizePixel = 0}, body)
local b2 = mk("TextButton", {Size = UDim2.new(0.44, -6, 0, 28), Position = UDim2.new(0.28, 0, 0, 42), BackgroundColor3 = Color3.fromRGB(150, 60, 60), TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.Code, TextSize = 14, Text = "DURDUR ve KAYDET", BorderSizePixel = 0}, body)
do
local b3 = mk("TextButton", {Size = UDim2.new(0.28, -4, 0, 28), Position = UDim2.new(0.72, 0, 0, 42), BackgroundColor3 = Color3.fromRGB(80, 80, 95), TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.Code, TextSize = 12, Text = OPT.writeHook and "YAZIM: ACIK" or "YAZIM: KAPALI", BorderSizePixel = 0}, body)
b3.MouseButton1Click:Connect(function()
    if S.tracking then notify("YAZIM ayari icin once DURDUR, sonra BASLA'dan once degistir"); return end
    OPT.writeHook = not OPT.writeHook
    b3.Text = OPT.writeHook and "YAZIM: ACIK" or "YAZIM: KAPALI"
    b3.BackgroundColor3 = OPT.writeHook and Color3.fromRGB(150, 110, 40) or Color3.fromRGB(80, 80, 95)
end)
end
local tabBar = mk("ScrollingFrame", {Size = UDim2.new(1, -8, 0, 26), Position = UDim2.fromOffset(4, 74), BackgroundTransparency = 1, ScrollBarThickness = 2,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, BorderSizePixel = 0}, body)
mk("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 3)}, tabBar)
local content = mk("Frame", {Size = UDim2.new(1, -8, 1, -108), Position = UDim2.fromOffset(4, 104), BackgroundColor3 = BG2, BorderSizePixel = 0}, body)

local views, tabBtns, logLbls = {}, {}, {}
local reportLbl
local function showTab(name)
    curTab = name
    for t, v in pairs(views) do v.Visible = (t == name) end
    for t, b in pairs(tabBtns) do b.BackgroundColor3 = (t == name) and Color3.fromRGB(70, 95, 150) or Color3.fromRGB(50, 52, 60) end
    tabDirty[name] = true
end
for _, t in ipairs(TABS) do
    local tb = mk("TextButton", {Size = UDim2.fromOffset(#t * 8 + 18, 24), BackgroundColor3 = Color3.fromRGB(50, 52, 60), TextColor3 = FG, Font = Enum.Font.Code, TextSize = 12, Text = t, BorderSizePixel = 0}, tabBar)
    tabBtns[t] = tb
    tb.MouseButton1Click:Connect(function() showTab(t) end)
    local sf = mk("ScrollingFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 6, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, Visible = false}, content)
    views[t] = sf
    if t ~= "Kayit" then
        logLbls[t] = mk("TextLabel", {Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextColor3 = FG, Font = Enum.Font.Code,
            TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = ""}, sf)
    end
end

-- "Kayit" sekmesi: ayarlar + raporlar
local kv = views["Kayit"]
mk("UIListLayout", {Padding = UDim.new(0, 3)}, kv)
local function setReport(ls)
    for _, l in ipairs(ls) do emit("RAPOR", l) end
    local txt = table.concat(ls, "\n")
    if #txt > 12000 then txt = txt:sub(1, 12000) .. "\n...(devami log/ozet dosyasinda)" end
    reportLbl.Text = txt
end
local function mkToggle(text, key, onTxt, offTxt, after)
    local b
    local function refresh()
        b.Text = text .. ": " .. (OPT[key] and onTxt or offTxt)
        b.BackgroundColor3 = OPT[key] and Color3.fromRGB(50, 70, 110) or Color3.fromRGB(70, 70, 76)
    end
    b = mkBtn(kv, "", nil, function() OPT[key] = not OPT[key]; refresh(); if after then after(OPT[key]) end end)
    refresh()
end
mkToggle("REMOTE KAPSAMI", "scopeAll", "TUMU (yapi aletleri ayrica detayli)", "SADECE YAPI ALETLERI")
mkToggle("RF DONUS DEGERI (yield riski!)", "rfResult", "ACIK", "KAPALI", function(v) GENV.MRLUK3_RFResult = v end)
mkToggle("KARAKTER KONUMU (onemsiz)", "trackPos", "ACIK", "KAPALI")
mkToggle("CANLI HARITA", "liveMap", "ACIK", "KAPALI")
mkBtn(kv, "YAPI RAPORU (olcu / malzeme / mekanizma / gruplar)", nil, function() setReport(structureReport()) end)
mkBtn(kv, "SERVO GEOMETRI RAPORU (icinde mi / ortada mi)", nil, function()
    local ls = {"SERVO GEOMETRI RAPORU"}
    for _, rec in ipairs(Reg.mechs) do
        if rec.alive and rec.pp.Parent then
            pcall(servoGeometry, rec, true)
            ls[#ls + 1] = rec.name .. " " .. rec.id
            for _, g in ipairs(rec.geo) do ls[#ls + 1] = "   " .. g end
        end
    end
    if #ls == 1 then ls[2] = "(canli servo/mekanizma yok)" end
    setReport(ls)
end)
mkBtn(kv, "AGIRLIK / YOGUNLUK RAPORU", nil, function() setReport(V33.weightReport()) end)
mkBtn(kv, "SERVO PARCA / EFEKT RAPORU (alt-ust birlestirme)", Color3.fromRGB(80, 60, 120), function() setReport(V35.servoFxReport()) end)
mkBtn(kv, "HAM ISTEKLER (son 40; replay edilebilir)", Color3.fromRGB(80, 60, 120), function()
    local rl = S.raw and S.raw.lines or {}
    local ls = {"HAM ISTEKLER | toplam " .. #rl .. " | dosya " .. CFG.OUT_RAW}
    for i = math.max(1, #rl - 39), #rl do ls[#ls + 1] = rl[i] end
    setReport(ls)
end)
mkBtn(kv, "BLOK KARTLARI (ilk/son ozellik karti)", Color3.fromRGB(80, 60, 120), function() setReport(V36.cardLines()) end)
mkBtn(kv, "ARAC SOZLUGU (tool/operasyon tanimlari)", nil, function() setReport(V32.dictLines()) end)
mkBtn(kv, "ARAC GECIS MATRISI (hangi tooldan sonra hangisi)", nil, function() setReport(V32.ttLines()) end)
mkBtn(kv, "TEMAS / ICICE RAPORU", nil, function() setReport(V32.contactReport()) end)
mkBtn(kv, "ARAC KATALOGU (tool'larin ici)", Color3.fromRGB(60, 110, 70), function() task.spawn(V32.dumpToolCatalog) end)
mkBtn(kv, "GORUNTU A al", nil, function() setReport({"GORUNTU A alindi | blok " .. takeSnap("A")}) end)
mkBtn(kv, "GORUNTU B al", nil, function() setReport({"GORUNTU B alindi | blok " .. takeSnap("B")}) end)
mkBtn(kv, "FARK (A -> B)", nil, function() setReport(diffSnaps("A", "B")) end)
mkBtn(kv, "HARITAYI YENIDEN TARA", nil, function()
    if S.tracking then task.spawn(mapInitialScan, S.runId) else setReport({"Once BASLA'ya bas."}) end
end)
mkBtn(kv, "YAKIN NESNELER (konumuma 60 stud)", nil, function()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then setReport({"karakter yok"}); return end
    local r = mapNear(hrp.Position, 60, 40)
    table.insert(r, 1, "YAKIN NESNELER | merkez " .. v3(hrp.Position) .. " | " .. #r .. " sonuc (mesafe | yol | konum | boyut)")
    setReport(r)
end)
mkBtn(kv, "BLOK KATALOGU (efekt/servo/ayar sablonlari)", Color3.fromRGB(60, 110, 70), function() task.spawn(dumpCatalog) end)
mkBtn(kv, "TUM PARCALARI DOK (buyuk dosya)", Color3.fromRGB(110, 80, 50), function() task.spawn(dumpAllParts) end)
mkBtn(kv, "SIMDI KAYDET (izlemeyi durdurmadan)", Color3.fromRGB(60, 110, 70), function()
    flushLog(); exportBlocks(); notify("kaydedildi")
end)
mkBtn(kv, "ISARET AL (test turu sinirla)", Color3.fromRGB(150, 110, 40), function() HK.V39.mark(); notify("isaret alindi") end)
mkBtn(kv, "ANALIZ RAPORU (tek script)", Color3.fromRGB(60, 110, 70), function() setReport(HK.V4.analyzeLines(false)) end)
mkBtn(kv, "DEFTER (kondu/silindi/tasindi + arac sayilari)", Color3.fromRGB(60, 110, 70), function() setReport(HK.V43.ledgerLines()) end)
mkBtn(kv, "SILME RAPORU (DeleteTool / servo omru)", Color3.fromRGB(150, 60, 60), function() setReport(HK.V43.delLines()) end)
mkBtn(kv, "TASIMA ANALIZI (kim kimle gitti / collision)", Color3.fromRGB(110, 80, 50), function() setReport(HK.V44.lines()) end)
mkBtn(kv, "YORUNGE (arsa siniri / disari tasinma)", Color3.fromRGB(110, 80, 50), function() setReport(HK.V43.trajLines()) end)
mkBtn(kv, "COLLISION RAPORU (tum bloklar)", Color3.fromRGB(150, 110, 40), function() setReport(HK.V41.lines()) end)
mkBtn(kv, "SCALE RAPORU (boyutlandirma)", Color3.fromRGB(150, 110, 40), function() setReport(HK.V42.lines()) end)
mkBtn(kv, "KARAKTER TEMAS / TUTMA / EFEKT", Color3.fromRGB(60, 110, 70), function() setReport(HK.V45.lines()) end)
mkBtn(kv, "IC ICE / ANCHOR (canli)", Color3.fromRGB(80, 60, 120), function() setReport(HK.V4.iceLines()) end)
mkBtn(kv, "EFEKT SERISI (son 20 satir)", Color3.fromRGB(80, 60, 120), function() setReport(HK.V4.fxTail()) end)
mkBtn(kv, "ARSA DISI: BLOKLAR", Color3.fromRGB(110, 80, 50), function() setReport(HK.V4.outBlockLines()) end)
mkBtn(kv, "ARSA DISI: ISTEK HEDEFLERI", Color3.fromRGB(110, 80, 50), function() setReport(HK.V4.outReqLines()) end)
mkBtn(kv, "TAHMIN DOGRULUGU (arsa disi istekler)", Color3.fromRGB(110, 80, 50), function() setReport(HK.V4.predLines()) end)
mkBtn(kv, "BASLA ONCESI ISTEKLER (erken kayit)", Color3.fromRGB(80, 60, 120), function() setReport(HK.V46.lines()) end)
mkBtn(kv, "ARSA VE HARITA", Color3.fromRGB(110, 80, 50), function() setReport(HK.V4.zoneLines()) end)
mkBtn(kv, "ARG ANLAMI (move/mirror/clone/scale)", Color3.fromRGB(80, 60, 120), function() setReport(HK.V4.argLines()) end)
mkBtn(kv, "ETKI / TASIMA ANALIZI (v3.9)", Color3.fromRGB(80, 60, 120), function() setReport(HK.V39.etkiLines()) end)
mkBtn(kv, "OTURUM / KAYNAK KARSILASTIRMA", Color3.fromRGB(80, 60, 120), function() setReport(HK.V39.sessionLines()) end)
mkBtn(kv, "ISTEK SOZLUGU", Color3.fromRGB(80, 60, 120), function() setReport(HK.V39.dictLines()) end)
mkBtn(kv, "CAGIRAN FONKSIYONLAR (kaynak:satir, v4.7)", Color3.fromRGB(40, 90, 130), function() setReport(HK.V47.callerLines()) end)
mkBtn(kv, "REMOTE DINLEYICILERI (getconnections, v4.7)", Color3.fromRGB(40, 90, 130), function() setReport(HK.V47.listenLines()) end)
mkBtn(kv, "ARAC SCRIPT DOKUMU (sabit/upvalue, dosyaya, v4.7)", Color3.fromRGB(40, 90, 130), function()
    task.spawn(function()
        local ok, r = pcall(HK.V47.scriptDump)
        if ok then writeOut(CFG.OUT_SCRDUMP, table.concat(r, "\n")); setReport({"yazildi: " .. CFG.OUT_SCRDUMP .. " (" .. #r .. " satir)", r[3] or ""}) else setReport({"hata: " .. tostring(r)}) end
    end)
end)
mkBtn(kv, "BUFFER ISTEKLERI (v4.7)", Color3.fromRGB(40, 90, 130), function() setReport(HK.V47.bufLines()) end)
mkBtn(kv, "BINDABLE IZLEME: AC/KAPA (BASLA'dan once; varsayilan kapali)", Color3.fromRGB(110, 80, 50), function()
    if S.tracking then notify("once DURDUR, sonra degistir"); return end
    HK.V47.bindOn = not HK.V47.bindOn
    notify("Bindable izleme " .. (HK.V47.bindOn and "ACIK" or "KAPALI"))
end)
mkBtn(kv, "BINDABLE RAPORU (v4.7)", Color3.fromRGB(110, 80, 50), function() setReport(HK.V47.bindLines()) end)
reportLbl = mk("TextLabel", {Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextColor3 = FG, Font = Enum.Font.Code,
    TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    Text = "Raporlar burada gorunur (tamami log + ozet dosyasina da yazilir)."}, kv)
showTab("Zaman")

-- ===================================================================== BASLAT / DURDUR
local function resetAll()
    resetS()
    lines, partIdx, dirty, lastKey, lastCnt = {}, 1, false, nil, 0
    rate, RStat, IStat, rlim, ToolStat = {}, {}, {}, {}, {}
    Perf = {fpsMin = 1e9, fpsMax = 0, fpsSum = 0, n = 0, pingMax = 0, pingSum = 0, memMax = 0}
    Seq, seqCur, seqLastT, placeQ = {}, {}, 0, {}
    V33.reset33()
    V35.reset35()
    V36.reset36()
    HK.V39.reset(); HK.V4.reset(); HK.V41.reset(); HK.V42.reset(); HK.V43.reset(); HK.V44.reset(); HK.V45.reset(); HK.V46.reset(); HK.V47.reset()
    resetReg(); Map = newMap(); curOp = nil; activeTool = "?"; zonePart = nil; frames = 0
    toolWatched = setmetatable({}, {__mode = "k"})
    for _, t in ipairs(TABS) do tabBuf[t] = {}; tabDirty[t] = true end
end
local function startTracking()
    if S.tracking then return end
    local runId = S.runId + 1
    unbindAll()
    resetAll()
    V32.reset32()
    S.runId = runId; S.tracking = true
    local run = runId
    LF("SISTEM", "=== MRLUK TamIzle v3 === " .. os.date("%Y-%m-%d %H:%M:%S") .. " | PlaceId " .. game.PlaceId .. " | oyuncu " .. LP.Name .. " (" .. LP.UserId .. ")" .. (LP.Team and (" | takim " .. LP.Team.Name) or ""))
    LF("SISTEM", "satirlar: ISTEK/GELEN/SONUC=remote | BLOK/BAGLANTI/MEKANIZ=yapi | TOOL/TIK | AYAR/EFEKT/ICERIK=blok icerigi | OYUNCU | HARITA | PERF | OZET")
    LF("SISTEM", "NOT: istemcide gorunen sonuc, sunucu kabulunun kaniti degildir; sunucu yaniti / istemci gozlemi / gercek sonuc ayri kayitlardir")
    if not writefile then LF("SISTEM", "UYARI: writefile yok, dosyaya kaydedilemez (sadece arayuzde gorunur)") end
    installHooks()
    bind("run", RS.RenderStepped:Connect(function() frames += 1 end))
    bind("run", LP.CharacterAdded:Connect(function(ch)
        if S.tracking then LF("OYUNCU", "RESPAWN | yeni karakter") end
        task.spawn(hookCharacter, ch)
    end))
    bind("run", LP:GetPropertyChangedSignal("Team"):Connect(function() if S.tracking then LF("OYUNCU", "TAKIM | " .. (LP.Team and LP.Team.Name or "yok")) end end))
    task.spawn(hookCharacter, LP.Character)
    installInput()
    installIncoming()
    installMapLive()
    task.spawn(setupPlot, run)
    task.spawn(mapInitialScan, run)
    task.spawn(mapLiveLoop, run)
    task.spawn(remoteFlushLoop, run)
    task.spawn(dumpCatalog)
    task.spawn(V32.winLoop, run)
    task.spawn(V32.contactLoop, run)
    task.spawn(V32.forceLoop, run)
    task.spawn(V32.fxPowerLoop, run)
    task.spawn(V32.stuckLoop, run)
    task.spawn(V33.weightLoop, run)
    task.spawn(V35.servoFxLoop, run)
    task.spawn(V32.dumpToolCatalog)
    task.spawn(playerLoop, run)
    task.spawn(perfLoop, run)
    HK.V39.start(run); HK.V4.start(run); HK.V41.start(run); HK.V42.start(run); HK.V43.start(run); HK.V44.start(run); HK.V45.start(run); HK.V46.start(run); HK.V47.start(run)
    task.spawn(function()
        while S.tracking and S.runId == run do task.wait(CFG.FLUSH_EVERY); flushLog() end
    end)
    b1.Text = "calisiyor"
    notify("TamIzle v3 basladi")
end
local function stopImpl()
    if not S.tracking then return end
    S.tracking = false
    GENV.MRLUK3_OnResult = nil   -- OnReq acik kalir: BASLA'dan once/sonra giden istekler de on kayda girer
    unbindAll()
    exportAll()
    b1.Text = "BASLA"
    notify("kaydedildi: " .. CFG.OUT_LOG .. " + bloklar/ozet/harita")
end
b1.MouseButton1Click:Connect(startTracking)
b2.MouseButton1Click:Connect(stopImpl)

local function cleanup()
    uiAlive = false
    S.tracking = false
    GENV.MRLUK3_OnReq = nil; GENV.MRLUK3_OnResult = nil
    unbindAll()
    for _, c in ipairs(uiConns) do pcall(function() c:Disconnect() end) end
    pcall(function() gui:Destroy() end)
    GENV.MRLUK3 = nil
    GENV.MRLUK3_OnLine = nil
end
GENV.MRLUK3_Cleanup = cleanup
closeB.MouseButton1Click:Connect(function() stopImpl(); cleanup() end)

-- konsol/executor icin disa acik fonksiyonlar
GENV.MRLUK3 = {
    Stop = stopImpl, Start = startTracking, Report = function() return structureReport() end,
    MapNear = function(pos, r, n) return mapNear(pos, r or 60, n or 40) end,
    Snap = takeSnap, Diff = diffSnaps,
    Mark = function(n) HK.V39.mark(n) end,
}

-- arayuz yenileme dongusu (durum + aktif sekme)
task.spawn(function()
    while uiAlive do
        task.wait(0.5)
        if not uiAlive then break end
        local dur = S.tracking and (os.clock() - S.t0) or 0
        statusLbl.Text = string.format(" %s | %.0fs | istek %d  gelen %d  blok islemi %d  harita %d\n fps %.0f ping %.0f | mekanizma %d | blok %d",
            S.tracking and "IZLIYOR" or "Beklemede", dur, S.req, S.inc, S.blkPlaced + S.blkRemoved + S.blkMoved + S.blkRot + S.blkSize + S.blkProp,
            S.mapObjs, S.fps, S.ping, #Reg.mechs, #Reg.live)
        if curTab ~= "Kayit" and tabDirty[curTab] and logLbls[curTab] then
            tabDirty[curTab] = false
            logLbls[curTab].Text = tabText(curTab)
            views[curTab].CanvasPosition = Vector2.new(0, 1e6)
        end
    end
end)

pcall(installHooks)   -- v4.6: kancalar script yuklenince acilir (BASLA beklemez)
notify("TamIzle v4.7 hazir: BASLA'ya bas (kancalar acik; BASLA oncesi istekler de kaydedilir)")
end

-- ################ EFEKT ################
IZ.efekt = function(...)
--[[
================================================================================
  Mr.Luk // EFEKT IZLEYICI v3
--------------------------------------------------------------------------------
  Bloklara ve karakterine uygulanan efektleri (miknatis, boks eldiveni, balon,
  motor, jet, patlama...) ayrintili kaydeder:

   - Efekt nesnesi hangi parcaya bagli, nereye cekiyor, nasil calisiyor
   - Bagli parcanin hizi: efekt geldigi an ve 0.1 / 0.3 / 1 / 2 sn sonra (dv)
   - Efektin omru (eklendi -> silindi)
   - Efektten +-0.3 sn icinde sunucudan gelen istekler ve elindeki alet
   - Sana gelen etkiler (geri tepme hizi, yakindaki bloklar)
   - Ozet tablo: tur basina adet, ortalama kuvvet, sure, dv
   - Secili blok analizi: kendi blogunu tiklayip sec; rontgen, her karede
     AKTIF / DEGISIM / HAREKET / KAPANDI satirlari, blok basina ozet dosyasi

  Log : MRLUK_efekt_izle.txt    Ozet: MRLUK_efekt_ozet.txt
  Script calisinca izleme hemen baslar.
  Sadece izler; hicbir seye kuvvet uygulamaz, hicbir istek gondermez.
  Ag uzerinden hicbir kod indirilmez.
================================================================================
]]

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local LP = Players.LocalPlayer

if _G.MRLUK_EfektIzle and _G.MRLUK_EfektIzle.kapat then pcall(_G.MRLUK_EfektIzle.kapat) end
local I = {}
_G.MRLUK_EfektIzle = I

-- ------------------------------------------------------------------ ayarlar
local AYAR = {
    olcumAnlari = {0.1, 0.3, 1, 2},  -- dv olcum zamanlari (sn)
    kaynakPencere = 0.3,             -- efektten once/sonra bakilan istek suresi
    degisimAraligi = 0.25,           -- ayni ozelligin degisimi en fazla bu siklikta yazilir
    aktifSinir = 60,                 -- ayni anda dv olculen en fazla efekt
    logSinir = 30000,                -- log satiri ust siniri
    aniHizEsik = 25,                 -- kendi bloklarinda ani hiz esigi
    karakterEsik = 30,               -- sana gelen etki esigi
}

-- ------------------------------------------------------------------ log
local T0 = os.clock()
local ELOG = {}
local function zam() return string.format("[%7.2f]", os.clock() - T0) end
local function elog(s)
    ELOG[#ELOG + 1] = zam() .. " " .. tostring(s)
    if #ELOG > AYAR.logSinir then table.remove(ELOG, 2) end
end
local YAZ_HATA = nil
-- genel izleme satirlari: "sadece seciliyi yaz" acikken susar
local SESSIZ = {on = false}
local function nlog(s) if not SESSIZ.on then elog(s) end end
local function yaz()
    local ok, e = pcall(function() writefile("MRLUK_efekt_izle.txt", table.concat(ELOG, "\n")) end)
    YAZ_HATA = (not ok) and tostring(e) or nil
end
elog("=== Mr.Luk efekt izleyici v3 " .. os.date("%Y-%m-%d %H:%M:%S") .. " === executor: "
    .. tostring(identifyexecutor and identifyexecutor() or "?"))

-- ------------------------------------------------------------------ yardimcilar
local function v3(v)
    if not v then return "-" end
    local ok, s = pcall(function() return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z) end)
    return ok and s or "?"
end
local function sayi(x)
    if x ~= x then return "nan" end
    if x == math.huge or x > 1e15 then return "sonsuz" end
    if math.abs(x) >= 1e6 then return string.format("%.2fM", x / 1e6) end
    if math.abs(x) >= 1e4 then return string.format("%.1fk", x / 1e3) end
    return string.format("%.4g", x)
end
local function blocksKlasoru() return workspace:FindFirstChild("Blocks") end
local function arsa() local b = blocksKlasoru() return b and b:FindFirstChild(LP.Name) end
local function anaParca(m)
    if not m then return nil end
    if m:IsA("BasePart") then return m end
    local p = m:FindFirstChild("PPart") or m.PrimaryPart
    if p then return p end
    for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then return d end end
end
local function sahiplik(p)
    local ok, v = pcall(function() return isnetworkowner and isnetworkowner(p) end)
    if ok and v ~= nil then return v and "SENDE" or "sunucuda" end
    local ok2, ra = pcall(function() return p.ReceiveAge end)
    if ok2 and type(ra) == "number" then return (ra == 0) and "SENDE?" or "sunucuda?" end
    return "?"
end
local function tamAd(inst)
    local ok, s = pcall(function() return inst:GetFullName() end)
    s = ok and tostring(s) or tostring(inst)
    if #s > 70 then s = "..." .. s:sub(-67) end
    return s
end

-- Bir parcanin kime ait oldugu: {tur="kendi"/"oyuncu"/"ben"/"karakter"/"harita", ad=blok turu, yazi=okunur}
local function kim(inst)
    if not inst then return {tur = "yok", ad = "-", yazi = "yok"} end
    local b = blocksKlasoru()
    local m = inst
    while m and m.Parent and m.Parent.Parent ~= b do m = m.Parent end
    if b and m and m.Parent and m.Parent.Parent == b then
        local sahip = m.Parent.Name
        if sahip == LP.Name then return {tur = "kendi", ad = m.Name, yazi = "kendi blogun " .. m.Name} end
        return {tur = "oyuncu", ad = m.Name, yazi = sahip .. " blogu " .. m.Name}
    end
    local c = inst
    while c and c ~= workspace do
        if c:IsA("Model") and c:FindFirstChildOfClass("Humanoid") then
            local pl = Players:GetPlayerFromCharacter(c)
            if pl == LP then return {tur = "ben", ad = "karakterin", yazi = "SENIN karakterin (" .. inst.Name .. ")"} end
            return {tur = "karakter", ad = "karakter", yazi = "karakter " .. c.Name .. " (" .. inst.Name .. ")"}
        end
        c = c.Parent
    end
    return {tur = "harita", ad = inst.Name, yazi = tamAd(inst)}
end

local function deger(v)
    local t = typeof(v)
    if t == "Vector3" then return v3(v) end
    if t == "CFrame" then return "CF" .. v3(v.Position) .. " bakis" .. v3(v.LookVector) end
    if t == "Instance" then return kim(v).yazi end
    if t == "EnumItem" then return v.Name end
    if t == "number" then return sayi(v) end
    if type(v) == "function" then return "?" end
    return tostring(v)
end
local function buyukluk(v)
    local t = typeof(v)
    if t == "Vector3" then
        if v.X == math.huge or v.Y == math.huge or v.Z == math.huge then return math.huge end
        return v.Magnitude
    end
    if t == "number" then return math.abs(v) end
    return nil
end

-- ------------------------------------------------------------------ efekt siniflari
-- ana: her zaman yazilan ozellikler; ek: varsa yazilan calisma bicimi ozellikleri; kuvvet: ozette kullanilan
local KUVVET = {
    BodyVelocity = {ana = {"Velocity", "MaxForce", "P"}, kuvvet = "MaxForce"},
    BodyForce = {ana = {"Force"}, kuvvet = "Force"},
    BodyThrust = {ana = {"Force", "Location"}, kuvvet = "Force"},
    BodyGyro = {ana = {"CFrame", "MaxTorque", "P", "D"}, kuvvet = "MaxTorque"},
    BodyPosition = {ana = {"Position", "MaxForce", "P", "D"}, kuvvet = "MaxForce"},
    BodyAngularVelocity = {ana = {"AngularVelocity", "MaxTorque", "P"}, kuvvet = "MaxTorque"},
    VectorForce = {ana = {"Force", "Enabled"}, ek = {"RelativeTo", "ApplyAtCenterOfMass"}, kuvvet = "Force"},
    LinearVelocity = {ana = {"VectorVelocity", "MaxForce", "Enabled"},
        ek = {"VelocityConstraintMode", "RelativeTo", "ForceLimitMode", "LineDirection", "LineVelocity"}, kuvvet = "MaxForce"},
    AngularVelocity = {ana = {"AngularVelocity", "MaxTorque", "Enabled"}, ek = {"RelativeTo"}, kuvvet = "MaxTorque"},
    AlignPosition = {ana = {"Position", "MaxForce", "Enabled"},
        ek = {"Mode", "RigidityEnabled", "Responsiveness", "MaxVelocity", "ApplyAtCenterOfMass", "ReactionForceEnabled", "ForceLimitMode"},
        kuvvet = "MaxForce"},
    AlignOrientation = {ana = {"CFrame", "MaxTorque", "Enabled"},
        ek = {"Mode", "RigidityEnabled", "Responsiveness", "MaxAngularVelocity", "PrimaryAxisOnly"}, kuvvet = "MaxTorque"},
    Torque = {ana = {"Torque", "Enabled"}, ek = {"RelativeTo"}, kuvvet = "Torque"},
    LineForce = {ana = {"Magnitude", "Enabled"}, ek = {"InverseSquareLaw", "MaxForce", "ApplyAtCenterOfMass"}, kuvvet = "Magnitude"},
    RocketPropulsion = {ana = {"Target", "MaxThrust", "MaxSpeed"}, kuvvet = "MaxThrust"},
    HingeConstraint = {ana = {"ActuatorType", "AngularVelocity", "TargetAngle"}, ek = {"MotorMaxTorque", "ServoMaxTorque"}},
    PrismaticConstraint = {ana = {"ActuatorType", "Velocity", "TargetPosition"}, ek = {"MotorMaxForce", "ServoMaxForce"}},
    SpringConstraint = {ana = {"Stiffness", "Damping", "FreeLength"}},
    RopeConstraint = {ana = {"Length"}},
    WeldConstraint = {ana = {"Part0", "Part1", "Enabled"}},
    Explosion = {ana = {"BlastPressure", "BlastRadius", "Position", "DestroyJointRadiusPercent"}},
}
local KISITLAR = {VectorForce = 1, LinearVelocity = 1, AngularVelocity = 1, AlignPosition = 1, AlignOrientation = 1, Torque = 1,
    LineForce = 1, HingeConstraint = 1, PrismaticConstraint = 1, SpringConstraint = 1, RopeConstraint = 1}

local function oku(o, pr) local ok, v = pcall(function() return o[pr] end) if ok then return true, v end return false end

-- Efektin etkiledigi parca: kisitlarda Attachment0'in parcasi, Body* nesnelerinde ust parca
local function hedefParca(o)
    if KISITLAR[o.ClassName] then
        local ok, a0 = oku(o, "Attachment0")
        if ok and a0 and a0.Parent and a0.Parent:IsA("BasePart") then return a0.Parent end
    end
    if o.ClassName == "WeldConstraint" then local ok, p = oku(o, "Part0") if ok and p then return p end end
    local p = o.Parent
    if p and p:IsA("Attachment") then p = p.Parent end
    if p and p:IsA("BasePart") then return p end
end
local function ekYazi(att)
    if not att then return "yok" end
    local ok, r = pcall(function()
        local okw, wp = oku(att, "WorldPosition")
        return kim(att.Parent).yazi .. (okw and (" @" .. v3(wp)) or "")
    end)
    return ok and r or "yok"
end

-- ------------------------------------------------------------------ durum
local S = {
    acik = false, duraklat = false, kapsam = 1, baglar = {}, gelenBag = {},
    kayit = setmetatable({}, {__mode = "k"}),   -- efekt nesnesi -> rec
    aktif = {},                                 -- dv olculen rec listesi
    sira = 0, gelen = {}, gelenSay = {}, ozet = {}, toplam = 0,
}
local KAPSAMLAR = {"bloklarım + ben", "sadece ben", "her şey"}

-- ------------------------------------------------------------------ sunucudan gelen istekler
local function argOzet(...)
    local n = select("#", ...)
    local t = {}
    for i = 1, math.min(n, 4) do
        local v = select(i, ...)
        local s
        if type(v) == "table" then
            local c = 0 for _ in pairs(v) do c = c + 1 end
            s = "{" .. c .. "}"
        else s = deger(v) end
        t[#t + 1] = s
    end
    local r = table.concat(t, ", ")
    if n > 4 then r = r .. ", +" .. (n - 4) end
    if #r > 110 then r = r:sub(1, 107) .. "..." end
    return r
end
local function uzakBagla(r)
    if S.gelenBag[r] then return end
    if not (r:IsA("RemoteEvent") or r.ClassName == "UnreliableRemoteEvent") then return end
    local ok, c = pcall(function()
        return r.OnClientEvent:Connect(function(...)
            if not S.acik or S.duraklat then return end
            local g = S.gelen
            local now = os.clock()
            local arg = argOzet(...)
            g[#g + 1] = {t = now, ad = r.Name, arg = arg}
            if #g > 200 then table.remove(g, 1) end
            -- ayrinti: her istek adi en fazla 0.5 sn'de bir yazilir, aradakiler sayilir
            local d = S.gelenSay[r.Name]
            if not d then d = {n = 0, son = -1, top = 0} S.gelenSay[r.Name] = d end
            d.n = d.n + 1 d.top = d.top + 1
            if now - d.son >= 0.5 then
                nlog(string.format("GELEN %s(%s)%s", r.Name, arg, d.n > 1 and (" (+" .. (d.n - 1) .. " ayni istek)") or ""))
                d.son = now d.n = 0
            end
        end)
    end)
    if ok and c then S.gelenBag[r] = c S.uzakSay = (S.uzakSay or 0) + 1 end
end
local function uzaklariBagla()
    for _, d in ipairs(RS:GetDescendants()) do uzakBagla(d) end
    S.baglar[#S.baglar + 1] = RS.DescendantAdded:Connect(uzakBagla)
end
local function eldekiAlet()
    local ch = LP.Character
    local t = ch and ch:FindFirstChildOfClass("Tool")
    return t and t.Name or "yok"
end
-- son 10 sn'de 8'den fazla gelen istek "surekli" sayilir, eslestirmede kullanilmaz
local function surekliMi(ad, now)
    local c = 0
    for _, g in ipairs(S.gelen) do if g.ad == ad and now - g.t <= 10 then c = c + 1 end end
    return c > 8
end
local function kaynakYazi(t0)
    local t = {}
    local now = os.clock()
    for _, g in ipairs(S.gelen) do
        local d = g.t - t0
        if math.abs(d) <= AYAR.kaynakPencere and not surekliMi(g.ad, now) then
            t[#t + 1] = string.format("%s(%s) %+.2fsn", g.ad, g.arg, d)
            if #t >= 5 then break end
        end
    end
    return #t > 0 and table.concat(t, " ; ") or "yok"
end

-- ------------------------------------------------------------------ ozet
local function ozetEkle(rec)
    local k = rec.cls .. " @ " .. (rec.kim.tur == "kendi" and ("kendi " .. rec.kim.ad) or rec.kim.tur == "oyuncu" and ("oyuncu " .. rec.kim.ad) or rec.kim.tur)
    local z = S.ozet[k]
    if not z then
        z = {n = 0, omurT = 0, omurN = 0, dvT = 0, dvN = 0, dvMax = 0, fMax = 0, fT = 0, fN = 0, alet = {}, kaynak = {}}
        S.ozet[k] = z
    end
    return z
end
local function ozetMetni()
    local sat = {"===== OZET (" .. os.date("%H:%M:%S") .. ") toplam efekt: " .. S.toplam .. " =====",
        "tur @ yer | adet | ort kuvvet | en buyuk kuvvet | ort omur | ort en buyuk dv | en buyuk dv | alet | sik gelen istek"}
    local anahtar = {}
    for k in pairs(S.ozet) do anahtar[#anahtar + 1] = k end
    table.sort(anahtar, function(a, b) return S.ozet[a].n > S.ozet[b].n end)
    local function enCok(t)
        local en, enN = "-", 0
        for k, n in pairs(t) do if n > enN then en, enN = k, n end end
        return en .. (enN > 0 and (" x" .. enN) or "")
    end
    for _, k in ipairs(anahtar) do
        local z = S.ozet[k]
        sat[#sat + 1] = string.format("%s | %d | %s | %s | %s | %s | %s | %s | %s", k, z.n,
            z.fN > 0 and sayi(z.fT / z.fN) or "-", z.fN > 0 and sayi(z.fMax) or "-",
            z.omurN > 0 and string.format("%.2fsn", z.omurT / z.omurN) or "-",
            z.dvN > 0 and string.format("%.1f", z.dvT / z.dvN) or "-", z.dvN > 0 and string.format("%.1f", z.dvMax) or "-",
            enCok(z.alet), enCok(z.kaynak))
    end
    return table.concat(sat, "\n")
end
local function ozetYaz()
    local m = ozetMetni()
    pcall(function() writefile("MRLUK_efekt_ozet.txt", m) end)
    for line in m:gmatch("[^\n]+") do elog(line) end
    yaz()
end

-- ------------------------------------------------------------------ dv olcumu
local function dvYazi(dv) return string.format("%.1f (yukari %+.1f, yatay %.1f)", dv.Magnitude, dv.Y, Vector3.new(dv.X, 0, dv.Z).Magnitude) end
local function olcumBitir(rec)
    local t = {}
    for _, o in ipairs(rec.olcum) do t[#t + 1] = string.format("%.1fsn: %s", o.t, dvYazi(o.dv)) end
    nlog(string.format("OLCUM #%d %s @ %s | v0 %s | %s | en buyuk dv %.1f (%.2fsn) | donus degisimi %.1f",
        rec.id, rec.cls, rec.kim.yazi, v3(rec.v0), #t > 0 and table.concat(t, " | ") or "olcum yok",
        rec.dvMax, rec.dvMaxT, rec.dwMax))
    local z = ozetEkle(rec)
    z.dvT = z.dvT + rec.dvMax z.dvN = z.dvN + 1
    if rec.dvMax > z.dvMax then z.dvMax = rec.dvMax end
end
local function olcumAdimi()
    local now = os.clock()
    local i = 1
    while i <= #S.aktif do
        local rec = S.aktif[i]
        local p = rec.parca
        local bitti = false
        if not p or not p.Parent then bitti = true
        else
            local okv, v = pcall(function() return p.AssemblyLinearVelocity end)
            local okw, w = pcall(function() return p.AssemblyAngularVelocity end)
            local gecen = now - rec.t0
            if okv and v then
                local dv = v - rec.v0
                if dv.Magnitude > rec.dvMax then rec.dvMax = dv.Magnitude rec.dvMaxT = gecen end
                local hedefT = AYAR.olcumAnlari[#rec.olcum + 1]
                if hedefT and gecen >= hedefT then rec.olcum[#rec.olcum + 1] = {t = hedefT, dv = dv} end
            end
            if okw and w and rec.w0 then
                local dw = (w - rec.w0).Magnitude
                if dw > rec.dwMax then rec.dwMax = dw end
            end
            if #rec.olcum >= #AYAR.olcumAnlari then bitti = true end
        end
        if bitti then
            olcumBitir(rec)
            table.remove(S.aktif, i)
        else i = i + 1 end
    end
end

-- ------------------------------------------------------------------ efekt nesnesi izleme
local function icinde(o, kok)
    local c = o and o.Parent
    for _ = 1, 60 do
        if not c then return false end
        if c == kok then return true end
        local ok, n = pcall(function() return c.Parent end)
        c = ok and n or nil
    end
    return false
end
-- Kapsam, efekt nesnesinin nerede durduguna degil ETKILEDIGI parcaya gore secilir
-- (oyun efekti workspace'e, alete ya da baska yere koysa bile yakalanir)
local function kapsamda(o, k0, k1)
    if S.kapsam == 3 then return true end
    local ch = LP.Character
    if ch and icinde(o, ch) then return true end
    if k0.tur == "ben" or k1.tur == "ben" then return true end
    if S.kapsam == 2 then return false end
    if k0.tur == "kendi" or k1.tur == "kendi" then return true end
    local a = arsa()
    if a and icinde(o, a) then return true end
    if o.ClassName == "Explosion" then return true end
    return false
end

local function degisimBagla(o, rec, pr)
    local ok, sig = pcall(function() return o:GetPropertyChangedSignal(pr) end)
    if not ok or not sig then return end
    local d = {n = 0, son = 0}
    S.baglar[#S.baglar + 1] = sig:Connect(function()
        if not S.acik or S.duraklat then return end
        d.n = d.n + 1
        local okv, v = oku(o, pr)
        if okv and pr == KUVVET[rec.cls].kuvvet then
            local b = buyukluk(v)
            if b and b > rec.fMax then rec.fMax = b end
        end
        local now = os.clock()
        if now - d.son < AYAR.degisimAraligi then return end
        nlog(string.format("DEGISTI #%d %s.%s = %s%s", rec.id, rec.cls, pr, okv and deger(v) or "?",
            d.n > 1 and (" (+" .. (d.n - 1) .. " ara degisim)") or ""))
        d.son = now d.n = 0
    end)
end

local efektGuvenli
local function efektYeni(o, ilkTarama)
    local tanim = KUVVET[o.ClassName]
    if not tanim or S.kayit[o] then return end
    local parca = hedefParca(o)
    local k0 = kim(parca or o)
    local k1 = {tur = "yok"}
    if KISITLAR[o.ClassName] then
        local ok1, a1 = oku(o, "Attachment1")
        if ok1 and a1 then pcall(function() k1 = kim(a1.Parent) end) end
    end
    if not kapsamda(o, k0, k1) then S.disarda = (S.disarda or 0) + 1 return end
    S.sira = S.sira + 1
    S.toplam = S.toplam + 1
    local t0 = os.clock()
    local rec = {id = S.sira, cls = o.ClassName, t0 = t0, olcum = {}, dvMax = 0, dvMaxT = 0, dwMax = 0, fMax = 0}
    S.kayit[o] = rec
    rec.parca = parca
    rec.kim = k0
    if o.ClassName == "Explosion" then rec.kim = {tur = "patlama", ad = "patlama", yazi = "patlama"} end

    local bol = {}
    for _, pr in ipairs(tanim.ana) do
        local ok, v = oku(o, pr)
        if ok then
            bol[#bol + 1] = pr .. "=" .. deger(v)
            if pr == tanim.kuvvet then local b = buyukluk(v) if b then rec.fMax = b end end
        end
    end
    local ek = {}
    for _, pr in ipairs(tanim.ek or {}) do
        local ok, v = oku(o, pr)
        if ok and v ~= nil then local d = deger(v) if d ~= "?" then ek[#ek + 1] = pr .. "=" .. d end end
    end
    local bag = ""
    if KISITLAR[o.ClassName] then
        local _, a0 = oku(o, "Attachment0")
        local _, a1 = oku(o, "Attachment1")
        bag = " | A0: " .. ekYazi(a0) .. " | A1: " .. ekYazi(a1)
    end
    local kutle = ""
    if parca then
        local ok, m = pcall(function() return parca.AssemblyMass end)
        if ok and type(m) == "number" then
            local g = tonumber(workspace.Gravity) or 196.2
            kutle = string.format(" | kutle %.1f (agirlik %s)", m, sayi(m * g))
        end
        if rec.kim.tur == "kendi" then kutle = kutle .. " | sahiplik " .. sahiplik(parca) end
    end
    nlog(string.format("%s #%d %s @ %s | konum: %s | %s%s%s%s | alet: %s",
        ilkTarama and "VARDI" or "YENI", rec.id, rec.cls, rec.kim.yazi, o.Parent and tamAd(o.Parent) or "?", table.concat(bol, " | "),
        #ek > 0 and (" | bicim: " .. table.concat(ek, ", ")) or "", bag, kutle, eldekiAlet()))
    if parca then
        local okv, v = pcall(function() return parca.AssemblyLinearVelocity end)
        local okw, w = pcall(function() return parca.AssemblyAngularVelocity end)
        rec.v0 = okv and v or Vector3.new(0, 0, 0)
        rec.w0 = okw and w or nil
        if not ilkTarama and #S.aktif < AYAR.aktifSinir then S.aktif[#S.aktif + 1] = rec end
    end

    local z = ozetEkle(rec)
    z.n = z.n + 1
    if rec.fMax > 0 and rec.fMax < math.huge then z.fT = z.fT + rec.fMax z.fN = z.fN + 1 rec.fSay = rec.fMax end
    if rec.fMax > z.fMax then z.fMax = rec.fMax end
    local al = eldekiAlet()
    z.alet[al] = (z.alet[al] or 0) + 1

    -- kaynak: efektten +-0.3 sn icindeki gelen istekler (pencere kapaninca yazilir)
    if not ilkTarama then
        task.delay(AYAR.kaynakPencere + 0.05, function()
            if not S.acik then return end
            local ky = kaynakYazi(t0)
            nlog(string.format("KAYNAK #%d %s | gelen istekler: %s", rec.id, rec.cls, ky))
            for _, g in ipairs(S.gelen) do
                if math.abs(g.t - t0) <= AYAR.kaynakPencere and not surekliMi(g.ad, os.clock()) then z.kaynak[g.ad] = (z.kaynak[g.ad] or 0) + 1 break end
            end
        end)
    end

    for _, pr in ipairs(tanim.ana) do degisimBagla(o, rec, pr) end
    for _, pr in ipairs(tanim.ek or {}) do degisimBagla(o, rec, pr) end
end

function efektGuvenli(o, ilk)
    local ok, e = pcall(efektYeni, o, ilk)
    if not ok then S.kayit[o] = nil elog("IZLEME HATASI (" .. tostring(o.ClassName) .. "): " .. tostring(e)) end
end
local function efektSilindi(o)
    local rec = S.kayit[o]
    if not rec or not S.acik then return end
    local omur = os.clock() - rec.t0
    nlog(string.format("SILINDI #%d %s @ %s | omur %.2fsn | en buyuk kuvvet %s", rec.id, rec.cls, rec.kim.yazi, omur, sayi(rec.fMax)))
    local z = ozetEkle(rec)
    z.omurT = z.omurT + omur z.omurN = z.omurN + 1
    if rec.fMax > 0 and rec.fMax < math.huge then
        if rec.fSay then z.fT = z.fT + rec.fMax - rec.fSay else z.fT = z.fT + rec.fMax z.fN = z.fN + 1 end
    end
    if rec.fMax > z.fMax then z.fMax = rec.fMax end
    S.kayit[o] = nil
end

-- ------------------------------------------------------------------ ani hiz: kendi bloklarin ve karakterin
local ETKILI = {"Magnet", "Jet", "Thruster", "Rocket", "Spring", "Cannon", "Glove", "Boxing", "Balloon", "Motor", "Bomb", "TNT", "Harpoon", "Piston"}
local function yakindakiler(pos, yaricap, sinir)
    local out = {}
    local b = blocksKlasoru()
    if not b then return out end
    for _, plot in ipairs(b:GetChildren()) do
        for _, m in ipairs(plot:GetChildren()) do
            local ad = m.Name
            local ilgili = false
            for _, k in ipairs(ETKILI) do if ad:find(k) then ilgili = true break end end
            if ilgili then
                local q = anaParca(m)
                if q then
                    local d = (q.Position - pos).Magnitude
                    if d < yaricap then out[#out + 1] = (plot.Name == LP.Name and "kendi " or (plot.Name .. " ")) .. ad .. string.format(" %.0fst", d) end
                end
            end
            if #out >= sinir then return out end
        end
    end
    return out
end
local sonTarama, sonKarakter = 0, 0
local onceki = setmetatable({}, {__mode = "k"})
local function karakterAdimi(now)
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if hrp then
        local v = hrp.AssemblyLinearVelocity
        local o = onceki[hrp]
        local hum = ch:FindFirstChildOfClass("Humanoid")
        local gurultu = false
        if o then
            local dv = v - o
            local yat = Vector3.new(dv.X, 0, dv.Z).Magnitude
            local yuruHiz = (hum and tonumber(hum.WalkSpeed) or 16) + 6
            local zipla = 50
            pcall(function()
                if hum.UseJumpPower then zipla = hum.JumpPower else zipla = math.sqrt(2 * workspace.Gravity * hum.JumpHeight) end
            end)
            -- zipla: sadece yukari, ziplama gucune yakin (guclu ziplama iksiri icin 140'a kadar)
            if yat < 4 and dv.Y > 0 and (math.abs(v.Y - zipla) < 8 or (v.Y > 0 and v.Y < 140 and math.abs(o.Y) < 3)) then gurultu = true end
            -- inis: duserken yere carpma
            if o.Y < -15 and dv.Y > 0 and yat < 8 and math.abs(v.Y) < math.abs(o.Y) then gurultu = true end
            -- yurume: sadece yatay, yurume hizi icinde
            if math.abs(dv.Y) < 3 and Vector3.new(v.X, 0, v.Z).Magnitude <= yuruHiz and Vector3.new(o.X, 0, o.Z).Magnitude <= yuruHiz then gurultu = true end
        end
        if o and not gurultu and (v - o).Magnitude > AYAR.karakterEsik and now - sonKarakter > 0.5 then
            sonKarakter = now
            local oturuyor = hum and hum.SeatPart ~= nil
            local y = yakindakiler(hrp.Position, 40, 6)
            nlog(string.format("SANA ETKI | hiz %s -> %s | dv %s | %s | yakin: %s | alet: %s | gelen: %s",
                v3(o), v3(v), dvYazi(v - o), oturuyor and "koltuktasin" or "ayaktasin",
                #y > 0 and table.concat(y, ", ") or "yok", eldekiAlet(), kaynakYazi(now)))
        end
        onceki[hrp] = v
    end
end
local function aniHizAdimi()
    local now = os.clock()
    local ok, e = pcall(karakterAdimi, now)
    if not ok then onceki = setmetatable({}, {__mode = "k"}) error(e) end
    if S.kapsam == 2 then return end
    -- kendi bloklarin
    local a = arsa()
    if not a then return end
    for _, m in ipairs(a:GetChildren()) do
        local p = (not m.Name:find("Door")) and anaParca(m)
        if p and not p.Anchored then
            local v = p.AssemblyLinearVelocity
            local o = onceki[p]
            if o and (v - o).Magnitude > AYAR.aniHizEsik and now - sonTarama > 0.5 then
                sonTarama = now
                local y = yakindakiler(p.Position, 60, 6)
                nlog(string.format("ANI HIZ kendi %s | %s -> %s | dv %s | sahiplik %s | yakin: %s | gelen: %s",
                    m.Name, v3(o), v3(v), dvYazi(v - o), sahiplik(p), #y > 0 and table.concat(y, ", ") or "yok", kaynakYazi(now)))
            end
            onceki[p] = v
        end
    end
end

-- ------------------------------------------------------------------ secili blok analizi
-- Kendi arsandan tiklayarak sectigin bloklar her karede izlenir: rontgen, AKTIF/KAPANDI, hareket olcumu.
local KAPI = {   -- blogun "acik" olup olmadigini belirleyen ozellikler
    BodyVelocity = {"MaxForce"}, BodyForce = {"Force"}, BodyThrust = {"Force"}, BodyGyro = {"MaxTorque"},
    BodyPosition = {"MaxForce"}, BodyAngularVelocity = {"MaxTorque"}, VectorForce = {"Force", "Enabled"},
    LinearVelocity = {"Enabled", "MaxForce"}, AngularVelocity = {"Enabled", "MaxTorque"}, AlignPosition = {"Enabled", "MaxForce"},
    AlignOrientation = {"Enabled", "MaxTorque"}, Torque = {"Torque", "Enabled"}, LineForce = {"Magnitude", "Enabled"},
    RocketPropulsion = {"MaxThrust"}, HingeConstraint = {"AngularVelocity", "TargetAngle", "ActuatorType"},
    PrismaticConstraint = {"TargetPosition", "Velocity", "ActuatorType"}, SpringConstraint = {"FreeLength", "Stiffness"},
    RopeConstraint = {"Length"}, WeldConstraint = {"Enabled"},
}
local SEC = {liste = {}, mod = false, bag = nil, mouseBag = nil, sira = 0}
local function degerTam(v)
    local t = typeof(v)
    if t == "Vector3" then return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z) end
    if t == "CFrame" then
        local p, l = v.Position, v.LookVector
        return string.format("CF(%.1f, %.1f, %.1f) bakis(%.2f, %.2f, %.2f)", p.X, p.Y, p.Z, l.X, l.Y, l.Z)
    end
    if t == "number" then
        if v ~= v then return "nan" end
        if v == math.huge then return "sonsuz" end
        return string.format("%.4g", v)
    end
    if t == "Instance" then return v.Name end
    if t == "EnumItem" then return v.Name end
    if t == "Color3" then return string.format("rgb(%d,%d,%d)", v.R * 255, v.G * 255, v.B * 255) end
    if type(v) == "function" then return "?" end
    return tostring(v)
end
local function kisaYol(o, m)
    local t, c = {}, o
    for _ = 1, 8 do
        if not c or c == m then break end
        table.insert(t, 1, c.Name)
        local ok, pa = pcall(function() return c.Parent end)
        c = ok and pa or nil
    end
    return table.concat(t, ".")
end
local function izOzellikleri(d)
    local tanim = KUVVET[d.ClassName]
    if tanim then
        local t = {}
        for _, pr in ipairs(tanim.ana) do t[#t + 1] = pr end
        for _, pr in ipairs(tanim.ek or {}) do t[#t + 1] = pr end
        if KISITLAR[d.ClassName] then t[#t + 1] = "Attachment0" t[#t + 1] = "Attachment1" end
        return t
    end
    local okv = pcall(function() return d:IsA("ValueBase") end)
    if okv and d:IsA("ValueBase") then return {"Value"} end
    return nil
end
local function kapiMi(d, pr)
    if pr == "Value" then return true end
    local k = KAPI[d.ClassName]
    if not k then return false end
    for _, x in ipairs(k) do if x == pr then return true end end
    return false
end
local function rontgen(m)
    local out = {}
    local p = anaParca(m)
    local function ekle(s) out[#out + 1] = s end
    local kutle, sah = "?", "?"
    if p then
        pcall(function() kutle = sayi(p.AssemblyMass) end)
        sah = sahiplik(p)
    end
    ekle(string.format("BLOK %s | konum %s | kutle %s | sahiplik %s | sabit %s", m.Name, p and v3(p.Position) or "?", kutle, sah,
        p and tostring(p.Anchored) or "?"))
    local okA, at = pcall(function() return m:GetAttributes() end)
    if okA and at then for k, v in pairs(at) do ekle("  OZNITELIK " .. k .. " = " .. degerTam(v)) end end
    local nParca = 0
    for _, d in ipairs(m:GetDescendants()) do
        local okp = pcall(function() return d:IsA("BasePart") end)
        if okp and d:IsA("BasePart") then
            nParca = nParca + 1
            if nParca <= 30 then
                local km = "?"
                pcall(function() km = sayi(d.Mass) end)
                ekle(string.format("  PARCA %s (%s) | boyut %s | malzeme %s | sabit %s | carpisma %s | kutle %s | seffaf %s",
                    kisaYol(d, m), d.ClassName, v3(d.Size), (pcall(function() return d.Material.Name end) and d.Material.Name) or "?",
                    tostring(d.Anchored), tostring(d.CanCollide), km, degerTam(d.Transparency)))
            end
        end
        local props = izOzellikleri(d)
        if props then
            local t = {}
            for _, pr in ipairs(props) do
                local ok, v = oku(d, pr)
                if ok and v ~= nil then
                    local s2 = degerTam(v)
                    if s2 ~= "?" then t[#t + 1] = pr .. "=" .. s2 end
                end
            end
            ekle(string.format("  %s %s (%s) | %s", KUVVET[d.ClassName] and "EFEKT" or "DEGER", kisaYol(d, m), d.ClassName, table.concat(t, " | ")))
        end
        local okat, at2 = pcall(function() return d:GetAttributes() end)
        if okat and at2 and next(at2) then
            local t = {}
            for k, v in pairs(at2) do t[#t + 1] = k .. "=" .. degerTam(v) end
            ekle("  OZNITELIK " .. kisaYol(d, m) .. " | " .. table.concat(t, " | "))
        end
    end
    if nParca > 30 then ekle("  ... toplam " .. nParca .. " parca (ilk 30 yazildi)") end
    return out
end
local function anlikDurum(rec)
    local p = rec.parca
    if not p or not p.Parent then return nil end
    local ok, r = pcall(function()
        return {pos = p.Position, v = p.AssemblyLinearVelocity, w = p.AssemblyAngularVelocity, look = p.CFrame.LookVector}
    end)
    return ok and r or nil
end
local function takipKur(rec)
    rec.tak = {}
    for _, d in ipairs(rec.m:GetDescendants()) do
        local props = izOzellikleri(d)
        if props then
            local t = {}
            for _, pr in ipairs(props) do
                local ok, v = oku(d, pr)
                if ok then local s2 = degerTam(v) t[pr] = {base = s2, last = s2, logVal = s2, sonLog = 0, ara = 0} end
            end
            rec.tak[d] = t
        end
    end
end
local seciliAdim
local function seciliBaglantiKur()
    if SEC.bag then return end
    SEC.bag = Run.Heartbeat:Connect(function()
        local ok, e = pcall(seciliAdim)
        if not ok and (not SEC.sonHata or os.clock() - SEC.sonHata > 5) then SEC.sonHata = os.clock() elog("SECILI HATASI: " .. tostring(e)) end
    end)
end
local function seciliEkle(m)
    if SEC.liste[m] then return end
    local n = 0 for _ in pairs(SEC.liste) do n = n + 1 end
    if n >= 10 then elog("SECIM | en fazla 10 blok secilebilir") return end
    SEC.sira = SEC.sira + 1
    local rec = {m = m, ad = m.Name, no = SEC.sira, parca = anaParca(m), aktif = false, acilislar = {}, baglar = {}}
    local kutu = Instance.new("SelectionBox")
    kutu.Adornee = m kutu.LineThickness = 0.08 kutu.Color3 = Color3.fromRGB(80, 220, 120)
    pcall(function() kutu.Parent = gethui and gethui() or game:GetService("CoreGui") end)
    rec.kutu = kutu
    rec.xray = rontgen(m)
    takipKur(rec)
    SEC.liste[m] = rec
    seciliBaglantiKur()
    elog(string.format("===== SECILDI B%d %s =====", rec.no, rec.ad))
    for _, line in ipairs(rec.xray) do elog("B" .. rec.no .. " " .. line) end
    rec.baglar[#rec.baglar + 1] = m.DescendantAdded:Connect(function(d)
        task.defer(function()
            if not SEC.liste[m] then return end
            local props = izOzellikleri(d)
            local t = {}
            if props then
                local tk = {}
                for _, pr in ipairs(props) do
                    local ok, v = oku(d, pr)
                    if ok then local s2 = degerTam(v) tk[pr] = {base = s2, last = s2, logVal = s2, sonLog = 0, ara = 0} t[#t + 1] = pr .. "=" .. s2 end
                end
                rec.tak[d] = tk
            end
            elog(string.format("B%d EKLENDI %s (%s) | %s", rec.no, kisaYol(d, m), d.ClassName, table.concat(t, " | ")))
        end)
    end)
    rec.baglar[#rec.baglar + 1] = m.DescendantRemoving:Connect(function(d)
        if rec.tak[d] or KUVVET[d.ClassName] then
            elog(string.format("B%d SILINDI %s (%s)", rec.no, kisaYol(d, m), d.ClassName))
            rec.tak[d] = nil
        end
    end)
end
local function seciliCikar(m, sessiz)
    local rec = SEC.liste[m]
    if not rec then return end
    for _, c in ipairs(rec.baglar) do pcall(function() c:Disconnect() end) end
    pcall(function() rec.kutu:Destroy() end)
    SEC.liste[m] = nil
    if not sessiz then elog(string.format("SECIM KALDIRILDI B%d %s", rec.no, rec.ad)) end
end
local HAREKET_ANLARI = {0.1, 0.3, 1, 2}
local function hareketYazi(rec, ac, d, t)
    local dp = d.pos - ac.d0.pos
    local dv = d.v - ac.d0.v
    local aci = 0
    pcall(function() aci = math.deg(math.acos(math.clamp(d.look:Dot(ac.d0.look), -1, 1))) end)
    return string.format("%.1fsn: hiz %.1f (dv %s) | yer degisimi yukari %+.1f yatay %.1f | donus %.0f derece | donme hizi %.1f",
        t, d.v.Magnitude, dvYazi(dv), dp.Y, Vector3.new(dp.X, 0, dp.Z).Magnitude, aci, d.w.Magnitude)
end
seciliAdim = function()
    local now = os.clock()
    for m, rec in pairs(SEC.liste) do
        if not m.Parent then
            elog(string.format("B%d %s silindi ya da arsadan cikti", rec.no, rec.ad))
            seciliCikar(m, true)
        else
            local degisen, acikMi = {}, false
            for d, props in pairs(rec.tak) do
                for pr, pv in pairs(props) do
                    local ok, v = oku(d, pr)
                    if ok then
                        local s2 = degerTam(v)
                        if s2 ~= pv.last then
                            pv.last = s2
                            pv.ara = pv.ara + 1
                            -- ilk degisim hemen; her karede degisen ozellik en fazla 0.2 sn'de bir yazilir
                            if now - pv.sonLog >= 0.2 then
                                degisen[#degisen + 1] = string.format("%s.%s %s -> %s%s", kisaYol(d, m), pr, pv.logVal, s2,
                                    pv.ara > 1 and (" (+" .. (pv.ara - 1) .. " ara)") or "")
                                pv.logVal = s2 pv.sonLog = now pv.ara = 0
                            end
                        end
                        if kapiMi(d, pr) and pv.last ~= pv.base then acikMi = true end
                    end
                end
            end
            if acikMi and not rec.aktif then
                rec.aktif = true
                local d0 = anlikDurum(rec)
                local ac = {t0 = now, d0 = d0, olcum = {}, dvMax = 0, yukMax = 0, yatMax = 0, degisim = {}}
                rec.acik = ac
                rec.acilislar[#rec.acilislar + 1] = ac
                elog(string.format("B%d AKTIF %s (acilis %d) | hiz %s | gelen: %s | alet: %s", rec.no, rec.ad, #rec.acilislar,
                    d0 and v3(d0.v) or "?", kaynakYazi(now), eldekiAlet()))
            end
            if #degisen > 0 then
                elog(string.format("B%d DEGISIM %s | %s", rec.no, rec.ad, table.concat(degisen, " ; ")))
                if rec.acik then for _, x in ipairs(degisen) do if #rec.acik.degisim < 12 then rec.acik.degisim[#rec.acik.degisim + 1] = x end end end
            end
            local ac = rec.acik
            if ac and ac.d0 then
                local d = anlikDurum(rec)
                if d then
                    local gecen = now - ac.t0
                    local dv = (d.v - ac.d0.v).Magnitude
                    local dp = d.pos - ac.d0.pos
                    if dv > ac.dvMax then ac.dvMax = dv end
                    if dp.Y > ac.yukMax then ac.yukMax = dp.Y end
                    local yat = Vector3.new(dp.X, 0, dp.Z).Magnitude
                    if yat > ac.yatMax then ac.yatMax = yat end
                    local hedefT = HAREKET_ANLARI[#ac.olcum + 1]
                    if hedefT and gecen >= hedefT then
                        local s3 = hareketYazi(rec, ac, d, hedefT)
                        ac.olcum[#ac.olcum + 1] = s3
                        elog(string.format("B%d HAREKET %s | %s", rec.no, rec.ad, s3))
                    end
                end
            end
            if not acikMi and rec.aktif then
                rec.aktif = false
                if ac then
                    ac.sure = now - ac.t0
                    elog(string.format("B%d KAPANDI %s | acik kaldi %.2fsn | en buyuk dv %.1f | en fazla yukselme %.1f | en fazla yatay yol %.1f",
                        rec.no, rec.ad, ac.sure, ac.dvMax, ac.yukMax, ac.yatMax))
                end
                rec.acik = nil
            end
        end
    end
end
local function tiklananBlok(hedef)
    local a = arsa()
    if not (a and hedef) then return nil end
    local c = hedef
    for _ = 1, 30 do
        local ok, pa = pcall(function() return c.Parent end)
        if not ok or not pa then return nil end
        if pa == a then return c end
        c = pa
    end
end
local function secimModu(acik)
    SEC.mod = acik
    if acik and not SEC.mouseBag then
        pcall(function()
            local mouse = LP:GetMouse()
            SEC.mouseBag = mouse.Button1Down:Connect(function()
                if not SEC.mod then return end
                local m = tiklananBlok(mouse.Target)
                if not m then elog("SECIM | tiklanan sey kendi arsandaki bir blok degil") return end
                if SEC.liste[m] then seciliCikar(m) else seciliEkle(m) end
                yaz()
            end)
        end)
    end
end
local function seciliOzetYaz()
    local n = 0
    for m, rec in pairs(SEC.liste) do
        n = n + 1
        local sat = {"=== Mr.Luk blok analizi: " .. rec.ad .. " (B" .. rec.no .. ") " .. os.date("%Y-%m-%d %H:%M:%S") .. " ==="}
        for _, l in ipairs(rec.xray) do sat[#sat + 1] = l end
        local top, sureT, sureN, dvT, yukT = #rec.acilislar, 0, 0, 0, 0
        for _, ac in ipairs(rec.acilislar) do
            if ac.sure then sureT = sureT + ac.sure sureN = sureN + 1 end
            dvT = dvT + ac.dvMax yukT = yukT + ac.yukMax
        end
        sat[#sat + 1] = ""
        sat[#sat + 1] = string.format("OZET | %d acilis | ort acik kalma %s | ort en buyuk dv %.1f | ort yukselme %.1f", top,
            sureN > 0 and string.format("%.2fsn", sureT / sureN) or "-", top > 0 and dvT / top or 0, top > 0 and yukT / top or 0)
        for i, ac in ipairs(rec.acilislar) do
            sat[#sat + 1] = string.format("ACILIS %d | sure %s | en buyuk dv %.1f | yukselme %.1f | yatay %.1f", i,
                ac.sure and string.format("%.2fsn", ac.sure) or "hala acik", ac.dvMax, ac.yukMax, ac.yatMax)
            for _, x in ipairs(ac.degisim) do sat[#sat + 1] = "   degisim: " .. x end
            for _, x in ipairs(ac.olcum) do sat[#sat + 1] = "   hareket: " .. x end
        end
        local dosya = "MRLUK_blok_" .. rec.ad:gsub("[^%w]", "_") .. "_" .. rec.no .. ".txt"
        pcall(function() writefile(dosya, table.concat(sat, "\n")) end)
        elog("BLOK OZETI yazildi: " .. dosya)
    end
    if n == 0 then elog("BLOK OZETI | secili blok yok") end
    yaz()
    return n
end
local function seciliTemizle()
    local t = {}
    for m in pairs(SEC.liste) do t[#t + 1] = m end
    for _, m in ipairs(t) do seciliCikar(m) end
    if SEC.bag then SEC.bag:Disconnect() SEC.bag = nil end
end

-- ------------------------------------------------------------------ basla / durdur
local function tanilama()
    local a = arsa()
    local nBlok = a and #a:GetChildren() or 0
    local ch = LP.Character
    elog(string.format("TANI | oyuncu %s | arsa %s (%d blok) | karakter %s | writefile %s | isnetworkowner %s | uzak olay %d",
        LP.Name, a and "bulundu" or "YOK", nBlok, ch and "var" or "yok", writefile and "var" or "YOK",
        isnetworkowner and "var" or "yok", S.uzakSay or 0))
end
local function izleBasla()
    S.acik = true
    S.duraklat = false
    S.uzakSay = 0
    elog("===== izleme basladi | kapsam: " .. KAPSAMLAR[S.kapsam] .. " =====")
    uzaklariBagla()
    tanilama()
    S.baglar[#S.baglar + 1] = workspace.DescendantAdded:Connect(function(o)
        if S.duraklat or not KUVVET[o.ClassName] then return end
        task.defer(function() if S.acik and o.Parent then efektGuvenli(o, false) end end)   -- ozellikler ayarlansin diye bir kare sonra
    end)
    S.baglar[#S.baglar + 1] = workspace.DescendantRemoving:Connect(efektSilindi)
    local sonAlet = eldekiAlet()
    S.baglar[#S.baglar + 1] = Run.Heartbeat:Connect(function()
        if S.duraklat then return end
        local al = eldekiAlet()
        if al ~= sonAlet then nlog("ALET | elindeki: " .. sonAlet .. " -> " .. al) sonAlet = al end
        local ok1, e1 = pcall(olcumAdimi)
        local ok2, e2 = pcall(aniHizAdimi)
        if (not ok1 or not ok2) and (not S.sonHata or os.clock() - S.sonHata > 5) then
            S.sonHata = os.clock()
            elog("OLCUM HATASI: " .. tostring(e1 or "") .. " " .. tostring(e2 or ""))
        end
    end)
    -- zaten var olan efektler (buyuk haritada kasmasin diye parca parca)
    task.spawn(function()
        local n, k = 0, 0
        for _, d in ipairs(workspace:GetDescendants()) do
            if not S.acik then return end
            if KUVVET[d.ClassName] then k = k + 1 efektGuvenli(d, true) end
            n = n + 1
            if n % 3000 == 0 then task.wait() end
        end
        elog(string.format("ilk tarama bitti: %d nesne, %d efekt nesnesi (%d tanesi kapsam disi)", n, k, S.disarda or 0))
        yaz()
    end)
    yaz()
end
local function izleDur()
    for _, c in ipairs(S.baglar) do pcall(function() c:Disconnect() end) end
    for _, c in pairs(S.gelenBag) do pcall(function() c:Disconnect() end) end
    S.baglar, S.gelenBag = {}, {}
    for _, rec in ipairs(S.aktif) do pcall(olcumBitir, rec) end
    S.aktif = {}
    S.acik = false
    elog("===== izleme durdu =====")
    ozetYaz()
end

-- ------------------------------------------------------------------ arayuz
local gui = Instance.new("ScreenGui")
gui.Name = "MRLUK_EfektIzle"
gui.ResetOnSpawn = false
pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
local fr = Instance.new("Frame")
fr.Size = UDim2.new(0, 240, 0, 430)
fr.Position = UDim2.new(1, -260, 0.5, -215)
fr.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
fr.BorderSizePixel = 0
fr.Active = true
fr.Draggable = true
fr.Parent = gui
Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 10)
local function yazi(txt, y, h, size, col)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1 l.Size = UDim2.new(1, -20, 0, h) l.Position = UDim2.new(0, 10, 0, y)
    l.Font = Enum.Font.GothamBold l.TextSize = size l.TextColor3 = col or Color3.fromRGB(230, 232, 240)
    l.TextXAlignment = Enum.TextXAlignment.Left l.TextWrapped = true l.Text = txt l.Parent = fr
    return l
end
local GRI, YESIL, MAVI, KIRMIZI, SARI = Color3.fromRGB(60, 64, 76), Color3.fromRGB(40, 150, 90), Color3.fromRGB(40, 110, 200),
    Color3.fromRGB(180, 50, 50), Color3.fromRGB(200, 140, 30)
local function dugme(txt, x, y, w, col, f)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(w, w < 1 and -15 or -20, 0, 28) b.Position = UDim2.new(x, x > 0 and 5 or 10, 0, y)
    b.BackgroundColor3 = col b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold b.TextSize = 12 b.TextColor3 = Color3.new(1, 1, 1) b.Text = txt b.Parent = fr
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function() local ok, e = pcall(f) if not ok then elog("ARAYUZ HATASI: " .. tostring(e)) end end)
    return b
end

yazi("Efekt izleyici v3", 8, 18, 14)
local durumL = yazi("Başlatılıyor...", 28, 30, 11, Color3.fromRGB(160, 165, 180))
local kapsamB, izleB, durB
kapsamB = dugme("Kapsam: " .. KAPSAMLAR[1], 0, 64, 1, GRI, function()
    local acikti = S.acik
    if acikti then izleDur() end
    S.kapsam = S.kapsam % 3 + 1
    kapsamB.Text = "Kapsam: " .. KAPSAMLAR[S.kapsam]
    if acikti then S.kayit = setmetatable({}, {__mode = "k"}) S.disarda = 0 izleBasla() end
end)
izleB = dugme("İzleme: KAPALI", 0, 98, 1, GRI, function()
    if S.acik then
        izleDur()
        izleB.Text = "İzleme: KAPALI" izleB.BackgroundColor3 = GRI
        durB.Text = "Duraklat" durB.BackgroundColor3 = GRI
    else
        izleBasla()
        izleB.Text = "İzleme: AÇIK" izleB.BackgroundColor3 = YESIL
    end
end)
durB = dugme("Duraklat", 0, 132, 0.5, GRI, function()
    if not S.acik then return end
    S.duraklat = not S.duraklat
    elog(S.duraklat and "--- duraklatildi ---" or "--- devam ---")
    durB.Text = S.duraklat and "Devam et" or "Duraklat"
    durB.BackgroundColor3 = S.duraklat and SARI or GRI
end)
dugme("Özet yaz", 0.5, 132, 0.5, MAVI, function()
    ozetYaz()
    durumL.Text = YAZ_HATA and ("DOSYAYA YAZILAMADI: " .. YAZ_HATA) or "Özet yazıldı · MRLUK_efekt_ozet.txt"
end)
dugme("Logu temizle", 0, 166, 1, GRI, function()
    ELOG = {}
    S.ozet, S.toplam = {}, 0
    elog("=== log temizlendi " .. os.date("%H:%M:%S") .. " | kapsam: " .. KAPSAMLAR[S.kapsam] .. " ===")
    yaz()
    durumL.Text = "Log ve özet temizlendi"
end)
yazi("SEÇİLİ BLOK ANALİZİ (yeni)", 202, 16, 11, Color3.fromRGB(255, 190, 90))
local secB, sesB
local function seciliSay() local n = 0 for _ in pairs(SEC.liste) do n = n + 1 end return n end
secB = dugme("Blok seç: KAPALI", 0, 222, 1, GRI, function()
    secimModu(not SEC.mod)
    secB.Text = SEC.mod and "Blok seç: AÇIK (bloğa tıkla)" or "Blok seç: KAPALI"
    secB.BackgroundColor3 = SEC.mod and YESIL or GRI
    durumL.Text = SEC.mod and "Kendi bloğuna tıkla: seç / tekrar tıkla: bırak" or (seciliSay() .. " blok seçili")
end)
dugme("Blok özeti", 0, 256, 0.5, MAVI, function()
    local n = seciliOzetYaz()
    durumL.Text = n > 0 and (n .. " blok özeti yazıldı · MRLUK_blok_*.txt") or "Seçili blok yok"
end)
dugme("Seçimi temizle", 0.5, 256, 0.5, GRI, function()
    seciliTemizle()
    durumL.Text = "Seçim temizlendi"
end)
sesB = dugme("Diğer satırlar: AÇIK", 0, 290, 1, GRI, function()
    SESSIZ.on = not SESSIZ.on
    elog(SESSIZ.on and "--- sadece secili bloklar yaziliyor ---" or "--- butun satirlar yaziliyor ---")
    sesB.Text = SESSIZ.on and "Diğer satırlar: SUSTURULDU" or "Diğer satırlar: AÇIK"
    sesB.BackgroundColor3 = SESSIZ.on and SARI or GRI
end)
yazi("Sadece izler, hiçbir şeye dokunmaz. Bloğu seç, tuşuna bas, sonra Blok özeti.", 326, 44, 10, Color3.fromRGB(130, 135, 150))
dugme("Kaydet ve kapat", 0, 382, 1, KIRMIZI, function() I.kapat() end)

local yazici = task.spawn(function()
    local tur = 0
    while true do
        task.wait(3)
        tur = tur + 1
        if S.acik and not S.duraklat and tur % 5 == 0 then   -- 15 sn'de bir nabiz: log hic bos kalmasin
            local gelenTop = 0
            for _, d in pairs(S.gelenSay) do gelenTop = gelenTop + d.top end
            elog(string.format("NABIZ | %d efekt kaydedildi | %d olculuyor | %d kapsam disi | %d gelen istek | alet: %s",
                S.toplam, #S.aktif, S.disarda or 0, gelenTop, eldekiAlet()))
        end
        yaz()
        if YAZ_HATA then durumL.Text = "DOSYAYA YAZILAMADI: " .. YAZ_HATA
        elseif S.acik and not SEC.mod then
            durumL.Text = string.format("%s · %d efekt · %d seçili blok · %d satır",
                S.duraklat and "DURAKLATILDI" or "izleniyor", S.toplam, seciliSay(), #ELOG)
        end
    end
end)
I.kapat = function()
    pcall(seciliOzetYaz)
    pcall(seciliTemizle)
    pcall(function() if SEC.mouseBag then SEC.mouseBag:Disconnect() end end)
    if S.acik then izleDur() end
    yaz()
    pcall(function() task.cancel(yazici) end)
    pcall(function() gui:Destroy() end)
end
I.S = S
I.sec = {ekle = seciliEkle, adim = seciliAdim, ozet = seciliOzetYaz, liste = SEC.liste}
elog("hazir")
-- script calisinca izleme hemen baslar
local okB, eB = pcall(izleBasla)
if okB then
    izleB.Text = "İzleme: AÇIK" izleB.BackgroundColor3 = YESIL
    durumL.Text = "İzleniyor · MRLUK_efekt_izle.txt"
else
    elog("BASLATMA HATASI: " .. tostring(eB))
    durumL.Text = "Başlatma hatası, logda yazıyor"
end
yaz()
end

-- ################ YAPI ################
IZ.yapi = function(...)
-- MRLUK Yapi Izleyici v1
-- Kendi arsandaki (Workspace.Blocks.<sen>) bloklari izler ve yapiyi BIREBIR dosyaya kaydeder:
-- ad, konum+donus (dunya ve arsaya gore), boyut, renk, malzeme, saydamlik, anchor, collision, konma sirasi.
-- Kayit dosyasi: MRLUK_yapi_<tarih>.json  -> Placer'daki "Hazir Yapilar" sekmesi bunu ayni konumda, boyali kurar.
-- Olay kaydi:    MRLUK_yapi_izleme.txt   (kondu / tasindi / olceklendi / boyandi / silindi, sirasiyla)
-- Ag uzerinden kod yuklemez; sadece senin bloklarini okur.
local Players = game:GetService("Players")
local HS = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local WS = workspace
local LP = Players.LocalPlayer
local GENV = (getgenv and getgenv()) or _G
if GENV.MRLUK_YapiStop then pcall(GENV.MRLUK_YapiStop) end

local T0 = os.clock()
local LOG, dirty = {}, false
local function log(s) LOG[#LOG + 1] = string.format("[%8.3f] %s", os.clock() - T0, tostring(s)); dirty = true end
local function notify(t) pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Yapi Izleyici", Text = tostring(t), Duration = 3}) end) end
local conns = {}
local alive = true

local function myZone()
    for _, z in ipairs(WS:GetChildren()) do
        if z:IsA("BasePart") and z:FindFirstChild("TeamColor") and z.TeamColor.Value == LP.TeamColor then return z end
    end
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local best, bd = nil, math.huge
    for _, z in ipairs(WS:GetChildren()) do
        if z:IsA("BasePart") and string.find(z.Name, "Zone") and hrp then
            local d = (z.Position - hrp.Position).Magnitude
            if d < bd then bd, best = d, z end
        end
    end
    return best
end
local function root()
    local b = WS:FindFirstChild("Blocks")
    return b and b:FindFirstChild(LP.Name)
end
local function ppOf(m) return m and (m:FindFirstChild("PPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")) end
local function v3s(v) return string.format("%.2f/%.2f/%.2f", v.X, v.Y, v.Z) end
local function c3s(c) return string.format("%d,%d,%d", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)) end

-- gecici/sahte bloklar: Servo, INF uretim blogu (asiri uzak), sahne noktasindaki (y ~ zone+1200) gecici bloklar
local function isTemp(m, pp)
    if m.Name == "Servo" or m.Name:find("^_Seed") then return true end
    if not pp then return true end
    local y = pp.Position.Y
    if math.abs(y) > 1e6 or math.abs(pp.Position.X) > 1e6 or math.abs(pp.Position.Z) > 1e6 then return true end
    local z = myZone()
    if z and math.abs(y - (z.Position.Y + 1200)) < 6 and (Vector3.new(pp.Position.X, 0, pp.Position.Z) - Vector3.new(z.Position.X, 0, z.Position.Z)).Magnitude < 3 then return true end
    return false
end

-- ===== izleme =====
local info = {}        -- model -> {id, t, name}
local nextId = 0
local recOn, recT = false, 0
local nNew = 0
local function watch(m)
    if info[m] then return end
    nextId = nextId + 1
    local e = {id = nextId, t = os.clock() - T0, name = m.Name}
    info[m] = e
    local pp = ppOf(m)
    if recOn then nNew = nNew + 1 end
    if pp then
        log(string.format("KONDU #%d %s | %s | boyut %s | renk %s%s", e.id, m.Name, v3s(pp.Position), v3s(pp.Size), c3s(pp.Color), recOn and " [kayit]" or ""))
        e.lastPos = pp.Position
        local pending = false
        table.insert(conns, pp:GetPropertyChangedSignal("CFrame"):Connect(function()
            if pending then return end
            pending = true
            task.delay(0.6, function()   -- yerlesince bir kez yaz (tasima sirasindaki ara kareleri yazma)
                pending = false
                if not pp.Parent then return end
                if e.lastPos and (pp.Position - e.lastPos).Magnitude > 0.3 and not isTemp(m, pp) then
                    log(string.format("TASINDI #%d %s | %s -> %s", e.id, m.Name, v3s(e.lastPos), v3s(pp.Position)))
                    e.lastPos = pp.Position
                end
            end)
        end))
        table.insert(conns, pp:GetPropertyChangedSignal("Size"):Connect(function() log(string.format("OLCEK #%d %s -> %s", e.id, m.Name, v3s(pp.Size))) end))
        table.insert(conns, pp:GetPropertyChangedSignal("Color"):Connect(function() log(string.format("BOYANDI #%d %s -> %s", e.id, m.Name, c3s(pp.Color))) end))
        table.insert(conns, pp:GetPropertyChangedSignal("Transparency"):Connect(function() log(string.format("SAYDAMLIK #%d %s -> %.2f", e.id, m.Name, pp.Transparency)) end))
    end
end

-- ===== kayit (snapshot) =====
local function snapshot(onlyNew)
    local r, z = root(), myZone()
    if not (r and z) then notify("arsa/blok klasoru yok") return end
    local list = {}
    for _, m in ipairs(r:GetChildren()) do
        local pp = ppOf(m)
        if pp and not isTemp(m, pp) then
            if not info[m] then watch(m) end
            local e = info[m]
            if (not onlyNew) or (e.t >= recT and recT > 0) then list[#list + 1] = {m = m, pp = pp, e = e} end
        end
    end
    table.sort(list, function(a, b) return a.e.id < b.e.id end)
    local blocks, byName, colors = {}, {}, {}
    local mn, mx
    for i, it in ipairs(list) do
        local pp = it.pp
        local lcf = z.CFrame:ToObjectSpace(pp.CFrame)
        blocks[i] = {
            n = it.m.Name, id = it.e.id,
            cf = {pp.CFrame:GetComponents()}, lcf = {lcf:GetComponents()},
            s = {pp.Size.X, pp.Size.Y, pp.Size.Z},
            c = {math.floor(pp.Color.R * 255 + 0.5), math.floor(pp.Color.G * 255 + 0.5), math.floor(pp.Color.B * 255 + 0.5)},
            m = pp.Material.Name, tr = pp.Transparency, a = pp.Anchored, cc = pp.CanCollide,
        }
        byName[it.m.Name] = (byName[it.m.Name] or 0) + 1
        colors[c3s(pp.Color)] = true
        local p = pp.Position
        if not mn then mn, mx = p, p else
            mn = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z))
            mx = Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
        end
    end
    if #blocks == 0 then notify("kaydedilecek blok yok") return end
    local data = {format = "MRLUK_YAPI_v1", zone = z.Name, zoneCF = {z.CFrame:GetComponents()}, count = #blocks,
        mode = onlyNew and "sadece kayit sirasinda konanlar" or "hepsi", blocks = blocks}
    local fname = "MRLUK_yapi_" .. os.date("%Y%m%d_%H%M%S") .. ".json"
    local ok, err = pcall(function() writefile(fname, HS:JSONEncode(data)) end)
    local parts = {}
    for n, c in pairs(byName) do parts[#parts + 1] = n .. " " .. c end
    table.sort(parts)
    local nCol = 0 for _ in pairs(colors) do nCol = nCol + 1 end
    log(string.format("KAYDEDILDI %s | %d blok (%s) | %d farkli renk | sinir %s .. %s | arsa %s | %s",
        fname, #blocks, table.concat(parts, ", "), nCol, mn and v3s(mn) or "-", mx and v3s(mx) or "-", z.Name, ok and "ok" or ("HATA " .. tostring(err))))
    notify(ok and (fname .. ": " .. #blocks .. " blok") or "yazilamadi")
    return fname, #blocks
end

-- ===== arayuz =====
local gui = Instance.new("ScreenGui"); gui.Name = "MRLUK_YapiIzleyici"; gui.ResetOnSpawn = false; gui.DisplayOrder = 999999
local okP = false
pcall(function() if gethui then gui.Parent = gethui(); okP = gui.Parent ~= nil end end)
if not okP then pcall(function() gui.Parent = CoreGui; okP = gui.Parent ~= nil end) end
if not okP then gui.Parent = LP:WaitForChild("PlayerGui") end
local f = Instance.new("Frame", gui)
f.Size = UDim2.new(0, 260, 0, 168); f.Position = UDim2.new(0.5, -130, 0, 60)
f.BackgroundColor3 = Color3.fromRGB(18, 18, 22); f.BackgroundTransparency = 0.08; f.Active = true; f.Draggable = true
Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
local ttl = Instance.new("TextLabel", f)
ttl.Size = UDim2.new(1, -8, 0, 22); ttl.Position = UDim2.new(0, 4, 0, 4); ttl.BackgroundTransparency = 1
ttl.Font = Enum.Font.GothamBold; ttl.TextSize = 14; ttl.TextColor3 = Color3.fromRGB(150, 220, 150); ttl.Text = "Yap\u{0131} \u{0130}zleyici"
local st = Instance.new("TextLabel", f)
st.Size = UDim2.new(1, -8, 0, 32); st.Position = UDim2.new(0, 4, 0, 26); st.BackgroundTransparency = 1; st.TextWrapped = true
st.Font = Enum.Font.Code; st.TextSize = 12; st.TextColor3 = Color3.fromRGB(220, 220, 225); st.TextXAlignment = Enum.TextXAlignment.Left
local function btn(t, y, col, cb)
    local b = Instance.new("TextButton", f)
    b.Size = UDim2.new(1, -12, 0, 24); b.Position = UDim2.new(0, 6, 0, y); b.BackgroundColor3 = col
    b.TextColor3 = Color3.new(1, 1, 1); b.Font = Enum.Font.Code; b.TextSize = 12; b.Text = t
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    b.MouseButton1Click:Connect(function() cb(b) end)
    return b
end
local lastFile = "-"
btn("KAYIT BA\u{015E}LAT (yeni konanlar\u{0131} i\u{015F}aretle)", 62, Color3.fromRGB(50, 70, 110), function(b)
    recOn = not recOn
    if recOn then recT = os.clock() - T0; nNew = 0; log("KAYIT BASLADI") else log(string.format("KAYIT DURDU | bu kayitta %d yeni blok", nNew)) end
    b.Text = recOn and "KAYIT DURDUR" or "KAYIT BA\u{015E}LAT (yeni konanlar\u{0131} i\u{015F}aretle)"
    b.BackgroundColor3 = recOn and Color3.fromRGB(150, 60, 60) or Color3.fromRGB(50, 70, 110)
end)
btn("YAPIYI KAYDET: arsadaki HEPS\u{0130}", 90, Color3.fromRGB(60, 130, 90), function() local fn = snapshot(false); if fn then lastFile = fn end end)
btn("YAPIYI KAYDET: sadece kay\u{0131}tta konanlar", 118, Color3.fromRGB(60, 110, 90), function() local fn = snapshot(true); if fn then lastFile = fn end end)
btn("KAPAT", 144, Color3.fromRGB(110, 40, 40), function() GENV.MRLUK_YapiStop() end).Size = UDim2.new(0, 70, 0, 20)

-- baglan
task.spawn(function()
    local r
    for _ = 1, 100 do r = root(); if r then break end task.wait(0.2) end
    if not r then log("Blocks." .. LP.Name .. " bulunamadi") return end
    for _, m in ipairs(r:GetChildren()) do watch(m) end
    log(string.format("izleme basladi | arsada %d model", #r:GetChildren()))
    table.insert(conns, r.ChildAdded:Connect(function(m) task.wait(0.05); watch(m) end))
    table.insert(conns, r.ChildRemoved:Connect(function(m)
        local e = info[m]
        if e then log(string.format("SILINDI #%d %s", e.id, e.name)); info[m] = nil end
    end))
end)
task.spawn(function()
    while alive do
        local r = root()
        local n = 0
        if r then for _, m in ipairs(r:GetChildren()) do local pp = ppOf(m); if pp and not isTemp(m, pp) then n = n + 1 end end end
        st.Text = string.format(" arsada %d blok | kay\u{0131}t: %s (%d yeni)\n son dosya: %s", n, recOn and "A\u{00C7}IK" or "kapal\u{0131}", nNew, lastFile)
        if dirty then dirty = false; pcall(function() writefile("MRLUK_yapi_izleme.txt", table.concat(LOG, "\n")) end) end
        task.wait(1)
    end
end)

function GENV.MRLUK_YapiStop()
    alive = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() writefile("MRLUK_yapi_izleme.txt", table.concat(LOG, "\n")) end)
    pcall(function() gui:Destroy() end)
    GENV.MRLUK_YapiStop = nil
end
log("Yapi Izleyici v1 hazir")
notify("haz\u{0131}r: yap\u{0131} kur, sonra YAPIYI KAYDET")
end

-- ################ ENVANTER ################
IZ.envanter = function(...)
--[[ MRLUK_InfObserve.lua -- BOYUT/KLON/YERLESTIRME envanter tuketimi izleyicisi (bagimsiz)
     Amac: bir blogu buyuttugunde/klonladiginda/koydugunda envanterin (Value) ve Used degerinin
     ne kadar degistigini, boyutla (hacimle) iliskisini kaydetmek. Bu veriyle otomatik INF'in
     kac blok uretmesi gerektigini hesaplayacagiz.
     Kullanim: calistir -> MRLUK_Boyut/Klon/normal ile bir blogu buyut/koy -> MRLUK_infobserve_log.txt'yi at.
     Hicbir sunucu istegi GONDERMEZ, sadece izler. Log: MRLUK_infobserve_log.txt
]]--
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer
local GENV = (getgenv and getgenv()) or _G
if GENV.MRLUK_InfObsStop then pcall(GENV.MRLUK_InfObsStop) end

local T0 = os.clock(); local LOG = {}
local conns = {}
local function log(s)
    LOG[#LOG + 1] = string.format("[%8.3f] %s", os.clock() - T0, tostring(s))
    pcall(function() if writefile then writefile("MRLUK_infobserve_log.txt", table.concat(LOG, "\n")) end end)
end
local function notify(t) pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "InfObserve", Text = tostring(t), Duration = 2}) end) end

local Data = LP:FindFirstChild("Data")
local function valOf(e) local v = e:FindFirstChild("Value") if v then return v.Value end local ok, a = pcall(function() return e.Value end) return ok and a or nil end
local function usedOf(e)
    local u = e:FindFirstChild("Used"); if u then return u.Value end
    local ok, a = pcall(function() return e:GetAttribute("Used") end); return ok and a or nil
end

-- ===== 1) Envanter (Data) degisimleri =====
local lastVal, lastUsed = {}, {}
local function hookEntry(e)
    local nm = e.Name
    lastVal[nm] = tonumber(valOf(e))
    lastUsed[nm] = tonumber(usedOf(e))
    -- Value child
    local vch = e:FindFirstChild("Value")
    if vch and vch:IsA("ValueBase") then
        conns[#conns + 1] = vch.Changed:Connect(function(nv)
            local old = lastVal[nm]; lastVal[nm] = tonumber(nv)
            log(string.format("INV  %-18s Value %s -> %s  (delta %s) | Used %s", nm, tostring(old), tostring(nv),
                (old and nv) and tostring(nv - old) or "?", tostring(usedOf(e))))
        end)
    end
    local uch = e:FindFirstChild("Used")
    if uch and uch:IsA("ValueBase") then
        conns[#conns + 1] = uch.Changed:Connect(function(nu)
            local old = lastUsed[nm]; lastUsed[nm] = tonumber(nu)
            log(string.format("USED %-18s Used  %s -> %s  (delta %s) | Value %s", nm, tostring(old), tostring(nu),
                (old and nu) and tostring(nu - old) or "?", tostring(valOf(e))))
        end)
    end
end
if Data then
    for _, e in ipairs(Data:GetChildren()) do pcall(hookEntry, e) end
    conns[#conns + 1] = Data.ChildAdded:Connect(function(e) task.wait(0.05); pcall(hookEntry, e) end)
end

-- ===== 2) Blok BOYUT degisimleri (kendi arsan) =====
local function myBlocks() local b = WS:FindFirstChild("Blocks"); return b and b:FindFirstChild(LP.Name) end
local function vol(s) return s.X * s.Y * s.Z end
local function ppart(m) return m:FindFirstChild("PPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart") end
local sizeConn = {}
local function hookBlock(m)
    if sizeConn[m] then return end
    local pp = ppart(m); if not pp then return end
    local last = pp.Size
    sizeConn[m] = pp:GetPropertyChangedSignal("Size"):Connect(function()
        local ns = pp.Size
        if (ns - last).Magnitude > 0.001 then
            log(string.format("BOYUT %-16s  %s -> %s  | hacim %.2f -> %.2f (x%.2f) | kenar carpani X%.2f Y%.2f Z%.2f",
                m.Name, string.format("%.2f/%.2f/%.2f", last.X, last.Y, last.Z), string.format("%.2f/%.2f/%.2f", ns.X, ns.Y, ns.Z),
                vol(last), vol(ns), vol(last) > 0 and vol(ns) / vol(last) or 0,
                last.X > 0 and ns.X / last.X or 0, last.Y > 0 and ns.Y / last.Y or 0, last.Z > 0 and ns.Z / last.Z or 0))
            last = ns
        end
    end)
end
local function hookNew(m)
    task.wait(0.03)
    if not m:IsDescendantOf(WS) then return end
    local pp = ppart(m)
    log(string.format("YENI BLOK %-16s hacim %.2f (%s)", m.Name, pp and vol(pp.Size) or 0, pp and string.format("%.2f/%.2f/%.2f", pp.Size.X, pp.Size.Y, pp.Size.Z) or "?"))
    hookBlock(m)
end
local mb = myBlocks()
if mb then
    for _, m in ipairs(mb:GetChildren()) do pcall(hookBlock, m) end
    conns[#conns + 1] = mb.ChildAdded:Connect(function(m) pcall(hookNew, m) end)
    conns[#conns + 1] = mb.ChildRemoved:Connect(function(m) log("SILINDI   " .. m.Name) end)
end

-- ===== panel =====
local gui = Instance.new("ScreenGui"); gui.Name = "MRLUK_InfObs"; gui.ResetOnSpawn = false
pcall(function() gui.Parent = (gethui and gethui()) or CoreGui end)
if not gui.Parent then gui.Parent = CoreGui end
local fr = Instance.new("Frame", gui); fr.Size = UDim2.fromOffset(300, 120); fr.Position = UDim2.fromOffset(12, 300)
fr.BackgroundColor3 = Color3.fromRGB(24, 26, 34); fr.Active = true; fr.Draggable = true
local info = Instance.new("TextLabel", fr); info.BackgroundTransparency = 1; info.Size = UDim2.new(1, -12, 0, 86); info.Position = UDim2.fromOffset(6, 4)
info.TextXAlignment = Enum.TextXAlignment.Left; info.TextYAlignment = Enum.TextYAlignment.Top; info.TextWrapped = true
info.TextColor3 = Color3.fromRGB(180, 220, 180); info.Font = Enum.Font.Code; info.TextSize = 12
info.Text = "InfObserve calisiyor.\nBir blogu BUYUT / KLON / KOY.\nSonra MRLUK_infobserve_log.txt'yi at."
local stop = Instance.new("TextButton", fr); stop.Size = UDim2.new(1, -12, 0, 24); stop.Position = UDim2.new(0, 6, 1, -28)
stop.BackgroundColor3 = Color3.fromRGB(110, 40, 40); stop.TextColor3 = Color3.new(1, 1, 1); stop.Font = Enum.Font.Code; stop.TextSize = 12; stop.Text = "DURDUR"
local function stopAll()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for _, c in pairs(sizeConn) do pcall(function() c:Disconnect() end) end
    pcall(function() gui:Destroy() end)
end
GENV.MRLUK_InfObsStop = stopAll
stop.MouseButton1Click:Connect(stopAll)

local nEvt = 0
task.spawn(function()
    while gui.Parent do
        info.Text = string.format("InfObserve calisiyor (kayit %d satir).\nBir blogu BUYUT / KLON / KOY.\nLog: MRLUK_infobserve_log.txt", #LOG)
        task.wait(0.5)
    end
end)
log("InfObserve hazir | Data girisi " .. (Data and #Data:GetChildren() or 0) .. " | arsa blok " .. (mb and #mb:GetChildren() or 0))
notify("InfObserve hazir: bir blok buyut/koy")
end

-- ################ DUP ################
IZ.dup = function(...)
--[[ MRLUK_DupIzle.lua  -- bagimsiz mini kayit (dup cozumleme) v6
     SADECE izler/kaydeder. Ag uzerinden KOD yuklemez (loadstring/HttpGet yok). Oto build'e dokunmaz.
     v6: + GELEN sunucu yayinlari (OnClientEvent) -> dup'in mirror/move cagrilari (giden hook baypassli olsa da)
         + gurultu temizligi: #YAPI sadece KENDI klasorun degisince | *BLOK sadece 30+ stud/anchor degisimi
     Kullanim: calistir -> yesil "kayit ACIK" -> dup'ini gercekten yap -> "KAYDI BITIR & YAZ" -> MRLUK_dupizle.txt
]]--

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local OUT = "MRLUK_dupizle.txt"

----------------------------------------------------------------- yazim
local buf, t0, nrec = {}, os.clock(), 0
local function stamp() return string.format("%7.3f", os.clock() - t0) end
local function line(s) buf[#buf + 1] = s end
local function flush() pcall(function() writefile(OUT, table.concat(buf, "\n")) end) end

----------------------------------------------------------------- serilestirme
local function serCF(cf)
    local c = { cf:GetComponents() }; for i = 1, #c do c[i] = string.format("%.4g", c[i]) end
    return "CF(" .. table.concat(c, ",") .. ")"
end
local ser
ser = function(v, depth)
    depth = depth or 0
    local tv = typeof(v)
    if tv == "CFrame" then return serCF(v) end
    if tv == "Vector3" then return string.format("V3(%.4g,%.4g,%.4g)", v.X, v.Y, v.Z) end
    if tv == "Instance" then local f = "?"; pcall(function() f = v:GetFullName() end); return "<" .. (v.ClassName or "?") .. ":" .. f .. ">" end
    if tv == "string" then return string.format("%q", v) end
    if tv == "number" or tv == "boolean" or tv == "nil" then return tostring(v) end
    if tv == "table" then
        if depth > 3 then return "{..}" end
        local p = {}; local cnt = 0
        for k, val in pairs(v) do
            cnt += 1; if cnt > 12 then p[#p + 1] = "..."; break end
            p[#p + 1] = (type(k) == "number" and "" or (tostring(k) .. "=")) .. ser(val, depth + 1)
        end
        return "{" .. table.concat(p, ",") .. "}"
    end
    return "<" .. tv .. ">"
end
local function serArgs(args, n)
    local p = {}; for i = 1, n do p[#p + 1] = i .. ":" .. ser(args[i]) end
    local s = table.concat(p, "  ")
    if #s > 900 then s = string.sub(s, 1, 900) .. " ...(kirpildi)" end
    return s
end
local function typesOf(args, n)
    local p = {}; for i = 1, math.min(n, 8) do p[#p + 1] = typeof(args[i]) end
    return table.concat(p, ",")
end

----------------------------------------------------------------- 1) DATA durum (ASIL sinyal)
local function Data() return LP:FindFirstChild("Data") end
local function itemState(o)
    local v = "?"; pcall(function() v = tostring(o.Value) end)
    local u = o:FindFirstChild("Used"); if u then pcall(function() v = v .. "/U" .. tostring(u.Value) end) end
    return v
end
local dataLast = {}
local function pollData()
    local d = Data(); if not d then return end
    for _, o in ipairs(d:GetChildren()) do
        local s = itemState(o)
        if dataLast[o.Name] ~= s then
            local old = dataLast[o.Name]; dataLast[o.Name] = s
            if old ~= nil then line("~DATA    [" .. stamp() .. "] " .. o.Name .. "  " .. tostring(old) .. "  ->  " .. s) end
        end
    end
end

----------------------------------------------------------------- 2) KENDI klasorun (buyuk tasima + anchor)
local function blocksRoot() return workspace:FindFirstChild("Blocks") end
local function myFolder()
    local b = blocksRoot(); if not b then return nil end
    return b:FindFirstChild(LP.Name) or b:FindFirstChild(tostring(LP.UserId))
end
local function anchorOf(m)
    local pp = m.PrimaryPart; if pp then return pp.Anchored end
    local bp = m:FindFirstChildWhichIsA("BasePart", true); return bp and bp.Anchored or nil
end
local myLast = {}  -- model -> {pos=Vector3, anc=bool}
local function pollMine()
    local f = myFolder(); if not f then return end
    local nowset = {}
    for _, m in ipairs(f:GetChildren()) do
        local pos; pcall(function() pos = m:GetPivot().Position end)
        local anc = anchorOf(m) == true
        nowset[m] = { pos = pos, anc = anc }
        local prev = myLast[m]
        local function ps(p) return p and string.format("%.0f,%.0f,%.0f", p.X, p.Y, p.Z) or "?" end
        if prev == nil then
            line("+BLOK    [" .. stamp() .. "] " .. m.Name .. "@" .. ps(pos) .. (anc and " A" or " a"))
        else
            local moved = (prev.pos and pos) and (prev.pos - pos).Magnitude or 999
            if prev.anc ~= anc or moved > 30 then
                line("*BLOK    [" .. stamp() .. "] " .. m.Name .. "  " .. ps(prev.pos) .. (prev.anc and " A" or " a")
                     .. "  ->  " .. ps(pos) .. (anc and " A" or " a"))
            end
        end
    end
    for m, prev in pairs(myLast) do
        if nowset[m] == nil then
            local p = prev.pos
            line("-BLOK    [" .. stamp() .. "] silindi: " .. (p and string.format("%.0f,%.0f,%.0f", p.X, p.Y, p.Z) or "?"))
        end
    end
    myLast = nowset
end

----------------------------------------------------------------- 3) Blocks yapisi (sadece KENDI klasorun degisince)
local myCountLast = -1
local function pollStruct()
    local f = myFolder(); if not f then return end
    local n = #f:GetChildren()
    if n ~= myCountLast then myCountLast = n; line("#YAPI    [" .. stamp() .. "] " .. LP.Name .. "=" .. n) end
end

----------------------------------------------------------------- 4) GELEN yayinlar (dup'in mirror/move'u burada gorunur)
local INKEY = { "Block", "Queue", "Build", "Boat", "Place", "Move", "Mirror", "Operation", "Trowel", "Scal", "Propertie", "Anchor" }
local function blockish(nm)
    for _, k in ipairs(INKEY) do if string.find(nm, k, 1, true) then return true end end
    return false
end
local inThrottle = {}
local skipOther = 0
local function onIncoming(re, args, n)
    local nm = re.Name
    if blockish(nm) then
        local s = serArgs(args, n)
        if not string.find(s, LP.Name, 1, true) then skipOther += 1; return end  -- baska oyuncu -> ele
        nrec += 1
        line("IN#" .. nrec .. " [" .. stamp() .. "] " .. nm .. "  " .. s); flush()
    else
        local now = os.clock()
        if inThrottle[nm] and (now - inThrottle[nm]) < 1 then return end
        inThrottle[nm] = now
        line("in. [" .. stamp() .. "] " .. nm .. " (" .. n .. "arg: " .. typesOf(args, n) .. ")")
    end
end
local connected = setmetatable({}, { __mode = "k" })
local function connectRE(re)
    if connected[re] then return end; connected[re] = true
    pcall(function()
        re.OnClientEvent:Connect(function(...) pcall(onIncoming, re, { ... }, select("#", ...)) end)
    end)
end
local function scanRE()
    for _, d in ipairs(RS:GetDescendants()) do if d:IsA("RemoteEvent") then connectRE(d) end end
    pcall(function() RS.DescendantAdded:Connect(function(d) if d:IsA("RemoteEvent") then connectRE(d) end end) end)
    -- workspace sadece ust seviye + kendi karakter/araclarin (tum workspace taranmaz, cok agir)
    for _, c in ipairs(workspace:GetChildren()) do
        if c:IsA("RemoteEvent") then connectRE(c) end
    end
    local ch = LP.Character
    if ch then for _, d in ipairs(ch:GetDescendants()) do if d:IsA("RemoteEvent") then connectRE(d) end end end
end

----------------------------------------------------------------- 5) GIDEN RF (metatable'dan gecenler) + alet ele/birak
local hookOK = false
local function onCall(self, method, args, n)
    local full = "?"; pcall(function() full = self:GetFullName() end)
    if string.find(full, "Tool", 1, true) then
        nrec += 1
        line(""); line("#" .. nrec .. " [" .. stamp() .. "] GIDEN " .. method .. "  " .. full)
        line("  arg: " .. serArgs(args, n)); flush()
    end
end
hookOK = pcall(function() KANCA().din.dup = {istek = function(m, self, a, via) if via == "nc" then onCall(self, m, a, a.n) end end} end)
local function hookChar(ch)
    ch.ChildAdded:Connect(function(c) if c:IsA("Tool") then line("ALET ELE   [" .. stamp() .. "] " .. c.Name); flush() end end)
    ch.ChildRemoved:Connect(function(c) if c:IsA("Tool") then line("ALET BIRAK [" .. stamp() .. "] " .. c.Name); flush() end end)
end
if LP.Character then pcall(hookChar, LP.Character) end
LP.CharacterAdded:Connect(function(ch) pcall(hookChar, ch) end)

----------------------------------------------------------------- UI
local function ui()
    local gui = Instance.new("ScreenGui"); gui.Name = "MRLUK_DupIzle"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
    pcall(function() gui.Parent = game:GetService("CoreGui") end); if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
    local lbl = Instance.new("TextLabel", gui)
    lbl.Size = UDim2.new(0, 350, 0, 54); lbl.Position = UDim2.new(0, 12, 0, 12)
    lbl.BackgroundColor3 = Color3.fromRGB(20, 20, 22); lbl.BackgroundTransparency = 0.15
    lbl.TextColor3 = hookOK and Color3.fromRGB(120, 230, 150) or Color3.fromRGB(255, 200, 90)
    lbl.Font = Enum.Font.Code; lbl.TextSize = 14; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = " DUP IZLE v7: kayit ACIK (sadece SENIN bloklarin)\n dup + el ile 1 mirror/move yap, sonra KAYDI BITIR"
    local btn = Instance.new("TextButton", gui)
    btn.Size = UDim2.new(0, 350, 0, 30); btn.Position = UDim2.new(0, 12, 0, 70)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 68); btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Code; btn.TextSize = 14; btn.Text = "KAYDI BITIR & YAZ"
    btn.MouseButton1Click:Connect(function()
        flush(); lbl.Text = " DUP IZLE: yazildi (" .. skipOther .. " baska-oyuncu elendi)\n " .. OUT
        pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Dup izle", Text = "yazildi: " .. OUT, Duration = 4 }) end)
    end)
end

----------------------------------------------------------------- baslat
line("== MRLUK_DupIzle v7 ==  oyuncu=" .. LP.Name .. "  userId=" .. tostring(LP.UserId) .. "  hook=" .. tostring(hookOK))
line("isaretler: ~DATA sayac | +BLOK/*BLOK/-BLOK kendi klasor(30+stud) | #YAPI kendi sayin | IN# gelen yayin | #n giden RF | in. gelen(ozet)")
local f0 = myFolder(); line("kendi klasor: " .. (f0 and f0.Name or "<BULUNAMADI>"))
pcall(scanRE)
pollData(); pollMine(); pollStruct()
line("baslangic kaydedildi, dup'i simdi yap"); flush(); ui()

task.spawn(function()
    while true do task.wait(0.1); pcall(pollData); pcall(pollMine); pcall(pollStruct); flush() end
end)
end

-- ################ DUPK ################
IZ.dupk = function(...)
--[[ MRLUK_DupKarsilastir.lua  -- dup KARSILASTIRMA izleyicisi
     Amac: ORIJINAL (calisan) dup scriptinin ritmini olcup benim mini ile kiyaslamak.
     Ag uzerinden KOD yuklemez. Hicbir sey yapmaz, SADECE izler.
     Kullanim: once BUNU calistir -> "KAYIT ACIK" -> ORIJINAL dup'ini normal calistir
               -> bitince "BITIR & OZET" butonu -> MRLUK_dupkarsilastir.txt'yi at.
     Olctukleri: her esyanin Used degisimi (zaman+delta), arsa blok sayisi degisimi,
                 alet alip-birakma sikligi, ve sonda OZET (sure, kopya/sn, reset sayisi).
]]--
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local OUT = "MRLUK_dupkarsilastir.txt"

local buf, t0 = {}, os.clock()
local function stamp() return string.format("%8.3f", os.clock() - t0) end
local function L(s) buf[#buf + 1] = s; pcall(function() writefile(OUT, table.concat(buf, "\n")) end) end

local function Data() return LP:FindFirstChild("Data") end
local function myFolder()
    local b = workspace:FindFirstChild("Blocks"); if not b then return nil end
    return b:FindFirstChild(LP.Name) or b:FindFirstChild(tostring(LP.UserId))
end

-- ---- durum okuyucular ----
local function usedState()                 -- isim -> "sahip/Used"
    local d = Data(); local t = {}
    if d then for _, e in ipairs(d:GetChildren()) do
        local v = ""; pcall(function() v = tostring(e.Value) end)
        local u = e:FindFirstChild("Used")
        local uv = u and u.Value or e:GetAttribute("Used")
        t[e.Name] = v .. "/" .. tostring(uv)
    end end
    return t
end
local function arsaCounts()                -- isim -> arsadaki model sayisi
    local f = myFolder(); local t = {}
    if f then for _, m in ipairs(f:GetChildren()) do t[m.Name] = (t[m.Name] or 0) + 1 end end
    return t
end

-- ---- olcum durumu ----
local lastU, lastA = {}, {}
local stats = {}   -- isim -> {firstT,lastT,ups,resets,maxUsed,toplamArti}
local function stat(n) stats[n] = stats[n] or {firstT = nil, lastT = 0, ups = 0, resets = 0, maxUsed = 0, arti = 0}; return stats[n] end
local function usedNum(s) local a = string.match(tostring(s), "/(%-?%d+)$"); return tonumber(a) or 0 end

-- ---- alet alip-birakma ----
local lastTool = 0
local function hookChar(ch)
    ch.ChildAdded:Connect(function(c)
        if c:IsA("Tool") then local now = os.clock(); L(string.format("ALET  [%s] (+%4.0fms) ELE   %s", stamp(), (now - lastTool) * 1000, c.Name)); lastTool = now end
    end)
    ch.ChildRemoved:Connect(function(c)
        if c:IsA("Tool") then local now = os.clock(); L(string.format("ALET  [%s] (+%4.0fms) BIRAK %s", stamp(), (now - lastTool) * 1000, c.Name)); lastTool = now end
    end)
end
if LP.Character then pcall(hookChar, LP.Character) end
LP.CharacterAdded:Connect(function(c) pcall(hookChar, c) end)

-- ---- ekran ----
local running = true
local gui = Instance.new("ScreenGui"); gui.Name = "MRLUK_DupKrs"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
pcall(function() gui.Parent = game:GetService("CoreGui") end); if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
local lbl = Instance.new("TextLabel", gui)
lbl.Size = UDim2.new(0, 340, 0, 40); lbl.Position = UDim2.new(0, 12, 0, 12)
lbl.BackgroundColor3 = Color3.fromRGB(20, 20, 22); lbl.BackgroundTransparency = 0.1
lbl.TextColor3 = Color3.fromRGB(130, 220, 150); lbl.Font = Enum.Font.Code; lbl.TextSize = 14
lbl.Text = " KARSILASTIRMA KAYIT ACIK\n orijinal dup'ini calistir"
local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0, 340, 0, 30); btn.Position = UDim2.new(0, 12, 0, 56)
btn.BackgroundColor3 = Color3.fromRGB(110, 70, 60); btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Font = Enum.Font.Code; btn.TextSize = 15; btn.Text = "BITIR & OZET"

L("== MRLUK_DupKarsilastir ==  oyuncu=" .. LP.Name)
L("U = Used degisimi | B = arsa blok sayisi | ALET = alip birakma")
lastU = usedState(); lastA = arsaCounts()

-- ---- ana izleme dongusu ----
task.spawn(function()
    while running do
        task.wait(0.05)
        -- Used degisimleri
        local u = usedState()
        for n, v in pairs(u) do
            if lastU[n] ~= v then
                local old = lastU[n]
                local oldN, newN = usedNum(old), usedNum(v)
                local d = newN - oldN
                local st = stat(n)
                if not st.firstT then st.firstT = os.clock() - t0 end
                st.lastT = os.clock() - t0
                if d > 0 then st.ups = st.ups + 1; st.arti = st.arti + d end
                if newN == 0 and oldN > 0 then st.resets = st.resets + 1 end
                if newN > st.maxUsed then st.maxUsed = newN end
                L(string.format("U     [%s] %-10s %s -> %s (%+d)", stamp(), n, tostring(old), v, d))
                lastU[n] = v
            end
        end
        -- arsa blok sayisi degisimleri
        local a = arsaCounts()
        local seen = {}
        for n, c in pairs(a) do seen[n] = true
            if (lastA[n] or 0) ~= c then L(string.format("B     [%s] %-10s arsa %d -> %d (%+d)", stamp(), n, lastA[n] or 0, c, c - (lastA[n] or 0))); lastA[n] = c end
        end
        for n, c in pairs(lastA) do if not seen[n] and c ~= 0 then L(string.format("B     [%s] %-10s arsa %d -> 0 (%+d)", stamp(), n, c, -c)); lastA[n] = 0 end end
    end
end)

btn.MouseButton1Click:Connect(function()
    if not running then return end
    running = false
    task.wait(0.2)
    L("")
    L("================ OZET ================")
    local toplamSure = os.clock() - t0
    L(string.format("toplam kayit suresi: %.1f sn", toplamSure))
    for n, st in pairs(stats) do
        if st.arti > 0 then
            local sure = (st.firstT and (st.lastT - st.firstT)) or 0
            local kps = sure > 0 and (st.arti / sure) or 0
            L(string.format("%-10s: toplam +%d blok | %d artis olayi | %d reset(U->0) | en yuksek U=%d | sure %.1f sn | %.2f blok/sn",
                n, st.arti, st.ups, st.resets, st.maxUsed, sure, kps))
        end
    end
    L("=====================================")
    lbl.Text = " KARSILASTIRMA BITTI -> " .. OUT
    pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Karsilastirma", Text = "yazildi: " .. OUT, Duration = 4 }) end)
end)
end

-- ################ CEKIRDEK + ARAYUZ ################
-- Mr.Luk TAKIP IZLEYICI v6.5  (MRLUK_TakipIzle.lua)
-- v4: NESNE HIKAYESI (sectigin her nesnenin istekleri, hareketi, kontrolu, o an sen neredeydin), ISTEK -> SONUC, HARPUN modu, ENVANTER, ISARET (F8)
--     Gonderilecek tek dosya: 0_RAPOR.txt
-- Sadece izler: sunucuya istek gondermez, istekleri engellemez ve degistirmez; bloga ve karaktere dokunmaz. Agdan kod indirmez.
-- Dosyalar (hepsi workspace/MRLUK_Izleyici klasorunde):
--   1_olaylar.txt : olaylar + SONUC + TARIF (aynisini yapmak icin gorulenler)
--   6_nesneler.csv: izlenen nesnelerin yeri, hizi, kontrolu + senin yerin
--   4_olcum.csv : saniyede 10 olcum (sen, kamera, fare, tuslar, blok, sahiplik, ag trafigi)
--   3_fizik.csv      : her parcanin fizigi (konum, donme, hiz, ivme, hedefe uzaklik, uygulanan kuvvet, mentese acisi, sahip); tus/tik sonrasi HER KARE
--   kayit_*.json   : kaydin ozeti; iki kayit olunca 5_karsilastirma.txt farklari yazar
--   2_istekler.txt   : sunucuya giden BUTUN istekler, sunucunun cevabi ve gelen istekler
-- Diger oyuncularin adi, sohbet ve yazi kutusuna yazilanlar kaydedilmez.

local GENV = (getgenv and getgenv()) or _G
if GENV.MRLUK_TAKIP and GENV.MRLUK_TAKIP.close then pcall(GENV.MRLUK_TAKIP.close) end
local Players, UIS, RunS, WS, RepS = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("RunService"), game:GetService("Workspace"), game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer
local mouse = LP:GetMouse()
local W = {on = false, L = {}, C = {}, conns = {}, bc = {}}
GENV.MRLUK_TAKIP = W

local DIR = "MRLUK_Izleyici"
local hasDir = pcall(function() if not isfolder(DIR) then makefolder(DIR) end end)
local function FP(n) return hasDir and DIR .. "/" .. n or "MRLUK_Izleyici_" .. n end
local function WF(n, t) return writefile(FP(n), t) end
local function AF(n, t) return appendfile(FP(n), t) end
local function RF(n) return readfile(FP(n)) end

local PROPS = {
    BodyVelocity = {"Velocity", "MaxForce", "P"}, BodyPosition = {"Position", "MaxForce", "P", "D"}, BodyGyro = {"CFrame", "MaxTorque", "P", "D"}, BodyForce = {"Force"}, BodyThrust = {"Force", "Location"}, BodyAngularVelocity = {"AngularVelocity", "MaxTorque", "P"},
    RocketPropulsion = {"Target", "MaxThrust", "MaxSpeed"}, VectorForce = {"Force", "RelativeTo", "Enabled"}, LineForce = {"Magnitude", "MaxForce", "Enabled"}, Torque = {"Torque", "RelativeTo", "Enabled"},
    LinearVelocity = {"VectorVelocity", "LineVelocity", "LineDirection", "MaxForce", "RelativeTo", "VelocityConstraintMode", "Enabled"}, AngularVelocity = {"AngularVelocity", "MaxTorque", "RelativeTo", "Enabled"},
    AlignPosition = {"Position", "Mode", "MaxForce", "MaxVelocity", "Responsiveness", "RigidityEnabled", "Enabled"}, AlignOrientation = {"CFrame", "Mode", "MaxTorque", "MaxAngularVelocity", "Responsiveness", "RigidityEnabled", "Enabled"},
    HingeConstraint = {"ActuatorType", "AngularVelocity", "MotorMaxTorque", "MotorMaxAcceleration", "ServoMaxTorque", "AngularSpeed", "AngularResponsiveness", "TargetAngle", "LimitsEnabled", "LowerAngle", "UpperAngle", "Enabled"}, PrismaticConstraint = {"ActuatorType", "Velocity", "Speed", "TargetPosition", "MotorMaxForce", "ServoMaxForce", "Enabled"},
    CylindricalConstraint = {"ActuatorType", "Velocity", "TargetPosition", "AngularVelocity", "Enabled"}, BallSocketConstraint = {"Enabled"}, SpringConstraint = {"Stiffness", "Damping", "FreeLength", "Enabled"}, RopeConstraint = {"Length", "Enabled"}, RodConstraint = {"Length", "Enabled"},
    WeldConstraint = {"Part0", "Part1", "Enabled"}, Weld = {"Part0", "Part1", "C0", "C1"}, Motor6D = {"Part0", "Part1", "C0", "C1"}, ManualWeld = {"Part0", "Part1"},
}
-- kuvvet uygulayanlar (eklem ve yapistirma haric)
local FORCE = {BodyVelocity = 1, BodyPosition = 1, BodyGyro = 1, BodyForce = 1, BodyThrust = 1, BodyAngularVelocity = 1, RocketPropulsion = 1, VectorForce = 1, LineForce = 1, Torque = 1, LinearVelocity = 1, AngularVelocity = 1, AlignPosition = 1, AlignOrientation = 1, RopeConstraint = 1, SpringConstraint = 1, RodConstraint = 1}
local PARTP = {"Anchored", "CanCollide", "CanTouch", "CanQuery", "Massless", "Transparency", "Size", "CastShadow", "Color", "RootPriority", "CollisionGroup", "CustomPhysicalProperties"}

-- ---------------------------------------------------------------- yardimcilar
local function folder() local b = WS:FindFirstChild("Blocks"); return b and b:FindFirstChild(LP.Name) end
local function modelOf(p)   -- kendi blogunsa modeli
    local r = folder()
    while p and r and p.Parent ~= r do p = p.Parent end
    return p and r and p.Parent == r and p or nil
end
local function nameOf(v)
    if not v then return "-" end
    local r, b = folder(), WS:FindFirstChild("Blocks")
    if r and v:IsDescendantOf(r) then local m = modelOf(v); return "kendi blogun " .. m.Name .. (W.K and W.K.by and W.K.by[m] and "(N" .. W.K.by[m].no .. ")" or W.id and W.id[m] and "#" .. W.id[m] or "") .. (m ~= v and "." .. v.Name or "") end
    if b and v ~= b and v:IsDescendantOf(b) then local k = v; while k.Parent and k.Parent ~= b do k = k.Parent end; return (Players:FindFirstChild(k.Name) and "baska oyuncunun blogu (" or "sahipsiz oyun blogu (") .. v.Name .. ")" end
    if v == LP.Character then return "SEN (karakterin)" end
    if LP.Character and v:IsDescendantOf(LP.Character) then return "SEN." .. v.Name end
    if v ~= LP and v:IsDescendantOf(Players) and not v:IsDescendantOf(LP) then return "baska oyuncu" end
    local c = v
    while c and c ~= WS do if c:IsA("Model") and Players:GetPlayerFromCharacter(c) then return "baska oyuncu" end c = c.Parent end
    local ok, s = pcall(function() return v:GetFullName() end)
    s = ok and s or tostring(v)
    return #s > 80 and "..." .. s:sub(-77) or s
end
local FULL = false   -- istek dosyasi icin: hicbir sey kisaltilmaz
local function f(v, d)
    local t = typeof(v)
    if t == "Vector3" then return string.format(FULL and "V3(%.3f, %.3f, %.3f)" or "%.1f/%.1f/%.1f", v.X, v.Y, v.Z) end
    if t == "CFrame" then
        if FULL then local c = {v:GetComponents()}; for i = 1, #c do c[i] = string.format(i < 4 and "%.3f" or "%.4g", c[i]) end return "CF(" .. table.concat(c, ", ") .. ")" end
        local p, l = v.Position, v.LookVector; return string.format("CF(%.1f/%.1f/%.1f bakis %.2f/%.2f/%.2f)", p.X, p.Y, p.Z, l.X, l.Y, l.Z)
    end
    if t == "Instance" then return nameOf(v) end
    if t == "number" then return string.format("%.5g", v) end
    if t == "Color3" then return string.format("RGB(%.0f,%.0f,%.0f)", v.R * 255, v.G * 255, v.B * 255) end
    if t == "EnumItem" then return v.Name end
    if t == "string" then
        for _, p in ipairs(Players:GetPlayers()) do if p ~= LP and #p.Name > 2 and v:find(p.Name, 1, true) then return '"(baska oyuncu)"' end end
        return '"' .. v:sub(1, FULL and 300 or 60) .. '"'
    end
    if t == "buffer" then
        local n, h = buffer.len(v), {}
        for i = 0, math.min(n, 64) - 1 do h[#h + 1] = string.format("%02x", buffer.readu8(v, i)) end
        return "buffer(" .. n .. " bayt: " .. table.concat(h, " ") .. ")"
    end
    if t == "table" then
        d = d or 0
        if d >= (FULL and 7 or 4) then return "{..}" end
        local o, n, mx = {}, 0, FULL and 60 or 10
        for k, x in pairs(v) do n = n + 1; if n <= mx then o[#o + 1] = "[" .. (type(k) == "string" and k or f(k, d + 1)) .. "]=" .. f(x, d + 1) end end
        return "{" .. table.concat(o, ", ") .. (n > mx and ", +" .. n - mx or "") .. "}"
    end
    return tostring(v)
end
local function add(s)
    if not W.on or #W.L >= 80000 then return end
    W.L[#W.L + 1] = string.format("[%8.3f] %s", os.clock() - W.t0, s); W.dirty = true
end
local function addR(s)   -- istek dosyasi
    if not W.on or #W.R >= 60000 then return end
    W.R[#W.R + 1] = s; W.dirty = true
end
local function note(t) pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Takip izleyici", Text = t, Duration = 4}) end) end
W.kf = setmetatable({}, {__mode = "k"})   -- kendi dinleyicilerimiz
local function conn(list, sig, fn) W.kf[fn] = true; local ok, k = pcall(function() return sig:Connect(fn) end); if ok and k then list[#list + 1] = k end end
local function drop(list) for i, k in ipairs(list) do pcall(function() k:Disconnect() end); list[i] = nil end end
local function own(p) local ok, v = pcall(function() return isnetworkowner(p) end); if not ok then return "?" end return v and "SENDE" or "sende degil" end
local function real(o, p)   -- gizli ozellikler dahil oku
    local ok, v = pcall(function() return o[p] end)
    if ok and v ~= nil then return v end
    ok, v = pcall(function() return (gethiddenproperty(o, p)) end)
    if ok then return v end
end
local function hrp() return LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") end

-- ---------------------------------------------------------------- YAPI: bagli butun parcalar
local seen
local function read(o, p) local ok, v = pcall(function() return o[p] end); if ok then return v end end
local JO = {"Attachment0", "Attachment1", "Part0", "Part1"}
local function joined(o)   -- eklemin iki ucundaki parcalar
    local l = {}
    for _, n in ipairs(JO) do local a = read(o, n); if typeof(a) == "Instance" then l[#l + 1] = a:IsA("BasePart") and a or a.Parent end end
    return l
end
local function short(o)
    if typeof(o) ~= "Instance" then return tostring(o) end
    if o == WS.CurrentCamera then return "Kamera" end
    if o == LP then return "Oyuncu" end
    local m = modelOf(o)
    if o:IsA("BasePart") then return m and m.Name .. "." .. o.Name or LP.Character and o:IsDescendantOf(LP.Character) and "SEN." .. o.Name or o.Name end
    return (m and m.Name .. "." or "") .. (o:IsA("ValueBase") and o.Name or o.ClassName)
end
local function whoSet(o, p)   -- ozelligi az once diger script mi yazdi
    local H = GENV.MRLUK_TAKIP_HOOK6
    if not (H and H.wr and H.ni) then return "?" end
    local w = H.lw[o]
    return w and w[p] and os.clock() - w[p] < 0.08 and "SCRIPT" or "SUNUCU/OYUN"
end
local function hook(o, how)
    if seen[o] then return end
    local isV = o:IsA("ValueBase")
    local pl = PROPS[o.ClassName] or (isV and {"Value"}) or (o:IsA("BasePart") and PARTP)
    if not pl then return end
    seen[o] = true
    local t = {}
    local set = {l = short(o), m = modelOf(o), force = FORCE[o.ClassName] or o:IsA("Constraint"), p = {}, o = {}}
    W.set[#W.set + 1] = set
    for _, p in ipairs(pl) do local v = read(o, p); if v ~= nil then local x = f(v); t[#t + 1] = p .. "=" .. x; set.p[p] = {a = x, z = x, n = 0}; set.o[#set.o + 1] = p end end
    W.fdirty = true
    for _, an in ipairs({"Attachment0", "Attachment1"}) do local a = read(o, an); if a and a.Parent then t[#t + 1] = an .. "=" .. f(a.Parent) end end
    if FORCE[o.ClassName] then
        W.nF = W.nF + 1; W.force[o.ClassName] = (W.force[o.ClassName] or 0) + 1
        W.rec[#W.rec + 1] = string.format("%s @ %s | %s", o.ClassName, f(o.Parent), table.concat(t, ", "))
        if not W.pp and o.Parent and W.auto then local m = modelOf(o.Parent) or modelOf((joined(o))[1]); if m then W.auto = false; task.defer(function() if W.on then W.setBlock(m) end end) end end
    end
    add(string.format("%s%s | %s %s @ %s | %s", FORCE[o.ClassName] and "*** KUVVET " or "", how, o.ClassName, o.Name, f(o.Parent), table.concat(t, ", ")))
    if #W.bc > 6000 then return end
    for _, p in ipairs(pl) do
        local last, n = -1, 0
        local ok, sig = pcall(function() return o:GetPropertyChangedSignal(p) end)
        if ok and sig then conn(W.bc, sig, function()
            n = n + 1
            local k = o.ClassName .. "." .. p; W.chg[k] = (W.chg[k] or 0) + 1
            local tot = W.chg[k]
            if p == "Position" and o.ClassName == "BodyPosition" then W.mvt[o] = os.clock() end
            local who, x = whoSet(o, p), f(read(o, p))
            local e = set.p[p]; if not e then e = {a = "(yok)", n = 0}; set.p[p] = e; set.o[#set.o + 1] = p end
            local bef = e.z; e.z = x; e.n = e.n + 1; e.w = e.w or {}; e.w[who] = (e.w[who] or 0) + 1; e.t = e.t or os.clock() - W.t0
            if os.clock() - last < (tot > 30 and 1 or 0.1) then return end
            add(string.format("DEGISTI (%s) | %s %s.%s @ %s | %s -> %s%s", who, o.ClassName, o.Name, p, f(o.Parent), tostring(bef), x, n > 1 and " (+" .. n - 1 .. " ara degisim)" or ""))
            last = os.clock(); n = 0
        end) end
    end
end
local function group(p0)   -- yapistirma + mentese/ip/yay ile bagli butun kendi bloklarin
    local ms, order, q, done = {}, {}, {p0}, {}
    local i = 1
    while q[i] and i <= 3000 do
        local p = q[i]; i = i + 1
        if not done[p] then
            done[p] = true
            local m = modelOf(p)
            if m and not ms[m] then
                ms[m] = true; order[#order + 1] = m
                for _, o in ipairs(m:GetDescendants()) do
                    if o:IsA("BasePart") then q[#q + 1] = o
                    elseif PROPS[o.ClassName] and (o:IsA("Constraint") or o:IsA("JointInstance") or o:IsA("WeldConstraint")) then for _, x in ipairs(joined(o)) do if x:IsA("BasePart") then q[#q + 1] = x end end end
                end
            end
            local ok, l = pcall(function() return p:GetConnectedParts(true) end)
            if ok then for _, x in ipairs(l) do if not done[x] then q[#q + 1] = x end end end
        end
    end
    return ms, order
end
local function joinM(m, how)
    if W.id[m] then return end
    if W.nid >= 500 then W.over = (W.over or 0) + 1 return end
    W.nid = W.nid + 1; W.id[m] = W.nid
    local pp = m:FindFirstChild("PPart")
    local parts, mass = 0, 0
    for _, o in ipairs(m:GetDescendants()) do if o:IsA("BasePart") then parts = parts + 1; mass = mass + o.Mass end end
    add(string.format("%s | #%d %s | bloga gore %s | %d parca, kutle %.1f | sabit %s | %s", how, W.nid, m.Name, pp and W.pp and f(W.pp.CFrame:PointToObjectSpace(pp.Position)) or pp and "yer " .. f(pp.Position) or "?", parts, mass, tostring(pp and pp.Anchored), pp and own(pp) or "?"))
    for _, o in ipairs(m:GetDescendants()) do hook(o, "VARDI") end
    for k, v in pairs(m:GetAttributes()) do add(string.format("OZNITELIK | #%d %s.%s = %s", W.nid, m.Name, k, f(v))) end
    conn(W.bc, m.AttributeChanged, function(a) add("OZNITELIK | " .. f(m) .. "." .. a .. " = " .. f(m:GetAttribute(a))) end)
    conn(W.bc, m.DescendantAdded, function(o) task.defer(function() if W.on then hook(o, "EKLENDI") end end) end)
    conn(W.bc, m.DescendantRemoving, function(o) if PROPS[o.ClassName] then add("SILINDI | " .. o.ClassName .. " " .. o.Name .. " @ " .. f(o.Parent)) end end)
end
local function snap(order)   -- tarif icin: yapinin en buyuk hali
    if #order < (W.nsnap or 0) or not W.pp then return end
    local root = W.pp.AssemblyRootPart or W.pp
    W.nsnap = #order
    local t = {"kok parca: " .. f(root) .. ", toplam kutle " .. f(W.pp.AssemblyMass) .. ", " .. #order .. " blok"}
    for i, m in ipairs(order) do
        if i > 150 then t[#t + 1] = "... +" .. #order - 150 break end
        for _, p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then
            t[#t + 1] = string.format("%s | koke gore %s | boyut %s | kutle %.2f | kutlesiz %s, carpisma %s, saydamlik %s, sabit %s, sahip %s", f(p), f(root.CFrame:PointToObjectSpace(p.Position)), f(p.Size), p.Mass, tostring(p.Massless), tostring(p.CanCollide), f(p.Transparency), tostring(p.Anchored), own(p))
        end end
    end
    W.shot = t
    local mass, mv = W.pp.AssemblyMass, {}
    if mass == mass and mass > 0 and mass < 1e12 then
        for _, m in ipairs(order) do for _, o in ipairs(m:GetDescendants()) do if FORCE[o.ClassName] then
            for _, p in ipairs({"P", "D"}) do local v = read(o, p); if type(v) == "number" then mv[#mv + 1] = {o.ClassName .. "." .. p, string.format("%.5g = kutle x %.4g", v, v / mass)} end end
            local fo = read(o, "Force"); if typeof(fo) == "Vector3" then mv[#mv + 1] = {o.ClassName .. ".Force", string.format("%s, yukari = kutle x %.4g (yer cekimi %.4g)", f(fo), fo.Y / mass, WS.Gravity)} end
            for _, p in ipairs({"MaxForce", "MaxTorque"}) do local v = read(o, p); if v ~= nil then mv[#mv + 1] = {o.ClassName .. "." .. p, f(v)} end end
        end end end
        if #mv > 0 then W.mv = mv; W.mass = mass end
    end
end
W.setBlock = function(m)
    W.m = m; W.pp = m:FindFirstChild("PPart") or m:FindFirstChildWhichIsA("BasePart", true)
    if not W.pp then return end
    W.root = nil; W.ow = nil; W.S = {}; W.nsnap = nil; W.fsw = true; W.fdirty = true; W.kwait = nil; W.kstop = nil; W.tpos = nil; W.rel = setmetatable({}, {__mode = "k"})
    if W.box then pcall(function() W.box:Destroy() end) end
    W.box = Instance.new("SelectionBox"); W.box.Adornee = m; W.box.LineThickness = 0.06; W.box.Color3 = Color3.fromRGB(255, 90, 200); W.box.Parent = W.gui
    add("============ BLOK SECILDI | " .. m.Name .. " | " .. f(W.pp.CFrame))
    local ms, order = group(W.pp)
    W.ms = ms
    for i, x in ipairs(order) do joinM(x, "YAPIDA") if i % 25 == 0 then task.wait() end end
    if not W.pp then return end
    snap(order)
    for _, o in ipairs(WS:GetDescendants()) do
        if FORCE[o.ClassName] and not seen[o] then for _, x in ipairs(joined(o)) do local mm = modelOf(x); if mm and ms[mm] then hook(o, "DISARIDAN BAGLI") break end end end
    end
    if W.K then pcall(W.K.ekle, m) end
    note(m.Name .. " izleniyor: " .. #order .. " blokluk yap\u{0131}, " .. W.nF .. " kuvvet")
end
local function blocks()   -- yeni konan / silinen bloklar kendiliginden izlenir
    local r = folder()
    if not r then add("Blok klasoru bulunamadi: yeni bloklar kendiliginden izlenmez") return end
    conn(W.bc, r.ChildAdded, function(m)
        W.placed = (W.placed or 0) + 1
        task.defer(function() if W.on and m.Parent then joinM(m, "KONDU") end end)
    end)
    conn(W.bc, r.ChildRemoved, function(m)
        W.gone = (W.gone or 0) + 1
        if W.gone <= 150 then add("BLOK SILINDI | " .. m.Name .. "#" .. (W.id[m] or "?")) end
    end)
    conn(W.bc, WS.DescendantAdded, function(o)
        if not PROPS[o.ClassName] then return end
        task.defer(function()
            if not W.on or seen[o] or not o.Parent then return end
            for _, x in ipairs(joined(o)) do local mm = x and modelOf(x); if mm and W.id[mm] then hook(o, "BAGLANDI") return end end
            if FORCE[o.ClassName] and modelOf(o.Parent) then hook(o, "BAGLANDI") end
        end)
    end)
    for _, o in ipairs(r:GetDescendants()) do if FORCE[o.ClassName] then
        local m = modelOf(o); if m then add("Izleyici acilirken kuvvetli blok zaten vardi (kurulum ani kacti)"); W.auto = false; task.defer(function() if W.on then W.setBlock(m) end end) break end
    end end
end

-- ---------------------------------------------------------------- KANCALAR (sadece okur, aynen gecirir)
-- bir kez kurulur; icinde ":" cagrisi yok (oyunun cagrisi bozulmasin), tablolar hemen kopyalanir
local H = GENV.MRLUK_TAKIP_HOOK6 or {din = {}, buf = {}, wb = {}, ab = {}, fr = 0, id = 0, lw = setmetatable({}, {__mode = "k"})}
GENV.MRLUK_TAKIP_HOOK6 = H
-- acilista KURULMAZ: ilgili ayar acilinca bir kez kurulur (H.kur: istekler, H.kurY: yazmalar)
H.ben = false
if not H.kur then
    local function hazirla()
    H.kur = function() end
    H.set = true
    local M = {FireServer = 1, InvokeServer = 2, fireServer = 1, invokeServer = 2}
    local ACT = {}   -- diger scriptin ilginc cagrilari
    for _, n in ipairs({"PivotTo", "MoveTo", "SetPrimaryPartCFrame", "TranslateBy", "BulkMoveTo", "ApplyImpulse", "ApplyImpulseAtPosition", "ApplyAngularImpulse", "BreakJoints", "MakeJoints", "SetNetworkOwner", "SetNetworkOwnershipAuto", "BindToRenderStep", "UnbindFromRenderStep", "BindAction", "BindActionAtPriority", "BindCoreAction", "UnbindAction", "ChangeState", "SetStateEnabled", "EquipTool", "UnequipTools", "SetAttribute", "Destroy", "ClearAllChildren", "Clone", "Move", "Fire", "Invoke"}) do ACT[n] = true end
    local WP = {}   -- izlenen yazmalar
    for _, n in ipairs({"CFrame", "Position", "Orientation", "Velocity", "RotVelocity", "AssemblyLinearVelocity", "AssemblyAngularVelocity", "Force", "MaxForce", "MaxTorque", "P", "D", "AngularVelocity", "VectorVelocity", "Responsiveness", "MaxVelocity", "Attachment0", "Attachment1", "Part0", "Part1", "C0", "C1", "Anchored", "CanCollide", "CanTouch", "Massless", "CustomPhysicalProperties", "Transparency", "Size", "Parent", "Enabled", "CameraSubject", "CameraType", "FieldOfView", "PlatformStand", "WalkSpeed", "JumpPower", "JumpHeight", "AutoRotate", "Sit", "SimulationRadius", "MaximumSimulationRadius", "ReplicationFocus", "TargetAngle", "AngularSpeed", "ServoMaxTorque", "MotorMaxTorque", "MotorMaxAcceleration", "ActuatorType", "LimitsEnabled", "LowerAngle", "UpperAngle", "AngularResponsiveness", "CanQuery", "CastShadow", "Color", "RootPriority", "CollisionGroup", "Value", "Mode", "RigidityEnabled", "RelativeTo", "Stiffness", "Damping", "FreeLength", "Length", "Speed", "TargetPosition", "MotorMaxForce", "ServoMaxForce", "Torque", "Magnitude", "Target"}) do WP[n] = true end
    H.WP = WP; H.i = {}
    local chk = checkcaller or function() return nil end
    local cc = newcclosure or function(x) return x end
    local gm = getnamecallmethod
    local function copy(v, d)
        if type(v) ~= "table" then return v end
        if d > 7 then return "{..}" end
        local t, n = {}, 0
        for k, x in next, v do n = n + 1; H.but = H.but - 1; if n > 2000 or H.but < 0 then break end t[k] = copy(x, d + 1) end
        return t
    end
    local info = debug and debug.info
    local KEN = {}   -- izleyicinin kendi fonksiyonlari: cagiran listesine yazilmaz
    local ccA = cc; cc = function(fn) KEN[fn] = true; return ccA(fn) end
    local function src()   -- cagiran satir + onu cagiranlar (executor izin verirse)
        if not info then return "", "" end
        local ilk, z = "", {}
        for l = 3, 14 do
            local ok, a, b, n, fn = pcall(info, l, "slnf")
            if not ok or not a then break end
            if a ~= "[C]" and b and b > 0 and not KEN[fn] then
                if ilk == "" then ilk = a .. ":" .. b end
                z[#z + 1] = a .. ":" .. b .. (n and n ~= "" and " (" .. n .. ")" or "")
                if #z >= 5 then break end
            end
        end
        return ilk, table.concat(z, " <- ")
    end
    H.i.chk = chk; H.i.src = src; H.i.cc = cc
    local function put(self, m, via, ...)
        local b = H.buf
        if #b >= 6000 then H.lost = (H.lost or 0) + 1 return end
        H.id = H.id + 1
        local sr, zn = src()
        local e = {id = H.id, t = os.clock(), o = self, m = m, via = via, c = chk(), src = sr, zn = zn, a = table.pack(...)}
        H.but = 30000   -- cok buyuk istek oyunu dondurmasin
        for i = 1, e.a.n do e.a[i] = copy(e.a[i], 1) end
        b[#b + 1] = e
        return e
    end
    KEN[put] = true
    local function fin(e, ...)   -- cevap geldi: aynen geri ver
        if e then
            local r = table.pack(...)
            H.but = 30000
            for i = 1, r.n do r[i] = copy(r[i], 1) end
            H.buf[#H.buf + 1] = {res = e, t = os.clock(), a = r}
        end
        return ...
    end
    local function act(self, m, ...)
        local b = H.ab
        if #b < 3000 then b[#b + 1] = {t = os.clock(), o = self, m = m, src = src(), a = table.pack(...)} end
    end
    KEN[act] = true
    -- ===== KORUMALI KANCA =====
    -- Kural: oyunun istegi NE OLURSA OLSUN ayni adla, ayni bilgilerle gider. Kayit isi bozulursa kayit atilir, istek atilmaz.
    --  1) butun araclar (TAM, COGALTMA...) bu tek kancayi dinler, kendi kancasini kurmaz  2) her dinleyici ayri is parcaciginda calisir
    --  3) kayittan sonra istegin adi kontrol edilir; bozulduysa duzeltilir, duzelmezse istek asil fonksiyonla gonderilir
    --  4) 3 hatada sigorta atar: kanca kendini kapatir, oyun normal devam eder
    H.KEN = KEN; H.ham = H.ham or {}; H.bozuk = 0; H.hataN = 0
    local snm = setnamecallmethod
    local gcs = getcallingscript
    local function ayri(fn, ...) return coroutine.resume(coroutine.create(fn), ...) end
    local function hata(s) H.hataN = H.hataN + 1; H.hataS = tostring(s); if H.hataN >= 3 and not H.kapali then H.kapali = true; H.neden = "kayıt hatası: " .. H.hataS end end
    local function dagit(tur, self, m, via, ...)   -- dinleyen araclara haber ver
        local c, cs = chk(), nil
        if gcs then local ok, v = pcall(gcs); cs = ok and v or nil end
        for _, d in pairs(H.din) do
            if d[tur] then local ok, e = ayri(d[tur], m, self, table.pack(...), via, c, cs); if not ok then hata(e) end end
        end
    end
    local function kay(self, m, via, ...)
        if self == H.tr then return end
        local e = H.on and put(self, m, via, ...) or nil
        if next(H.din) then dagit("istek", self, m, via, ...) end
        return e
    end
    local function bit(e, self, ...)   -- cevap geldi: once kaydet, sonra aynen geri ver
        local ok, er = pcall(function(...)
            if e then fin(e, ...) end
            if next(H.din) and self ~= H.tr then local p = table.pack(...); for _, d in pairs(H.din) do if d.cevap then ayri(d.cevap, self, p) end end end
        end, ...)
        if not ok then hata(er) end
        return ...
    end
    local HM = {HttpGet = 1, HttpGetAsync = 1, HttpPost = 1, HttpPostAsync = 1, GetObjects = 1}
    local function inen(e, ...) if e and H.snc then ayri(H.snc, e, (...)) end return ... end
    for _, fn in ipairs({dagit, kay, bit, hata, ayri, inen, act}) do KEN[fn] = true end
    H.nc = pcall(function()
        local old
        old = hookmetamethod(game, "__namecall", cc(function(self, ...)
            if not H.kapali and (H.on or H.wr or H.sn or H.sk or next(H.din)) then
                local m = gm()
                local k = M[m]
                if k then
                    local ok, e = pcall(kay, self, m, "nc", ...)
                    if not ok then hata(e); e = nil end
                    if gm() ~= m then   -- istegin adi degismis: duzelt
                        H.bozuk = H.bozuk + 1
                        if snm then snm(m) end
                        local h = gm() ~= m and H.ham[self.ClassName]
                        if h then if k == 2 then return bit(e, self, h(self, ...)) end return h(self, ...) end
                    end
                    if k == 2 then return bit(e, self, old(self, ...)) end
                    return old(self, ...)
                elseif ACT[m] and (H.wr or H.sk) and chk() then
                    if H.wr then pcall(act, self, m, ...) end
                    if H.sk then pcall(H.sk, m, self) end
                elseif H.sn and HM[m] and chk() then   -- calistirdigin script internetten bir sey aliyor: adresi yaz, aynen gecir
                    local ok, yr = pcall(src)
                    local ok2, e = ayri(H.sn, ok and yr or "?", m, ...)
                    if gm() ~= m and snm then snm(m) end
                    return inen(ok2 and e or nil, old(self, ...))
                elseif (m == "Fire" or m == "Invoke") and H.dnB then
                    pcall(dagit, "ic", self, m, "nc", ...)
                end
                if gm() ~= m then H.bozuk = H.bozuk + 1; if snm then snm(m) end end
            end
            return old(self, ...)
        end))
    end)
    local nf = 0
    for _, e in ipairs({{"RemoteEvent", "FireServer"}, {"RemoteFunction", "InvokeServer"}, {"UnreliableRemoteEvent", "FireServer"}}) do
        local ok = pcall(function()
            local old
            old = hookfunction(Instance.new(e[1])[e[2]], cc(function(self, ...)
                if not H.kapali and (H.on or next(H.din)) then
                    local ok2, q = pcall(kay, self, e[2], "fn", ...)
                    if not ok2 then hata(q); q = nil end
                    if e[2] == "InvokeServer" then return bit(q, self, old(self, ...)) end
                end
                return old(self, ...)
            end))
            H.ham[e[1]] = old
        end)
        if ok then nf = nf + 1 end
    end
    H.nf = nf
    -- SAGLAMLIK DENEMESI: oyunda yeri olmayan bir nesneyle; istegin adi yolda bozuluyor mu (baska scriptlerin kancasi dahil)
    H.sagla = function()
        local r = H.tr; if not r then r = Instance.new("RemoteEvent"); r.Name = "MRLUK_SAGLAMLIK"; H.tr = r end
        local ok, v = pcall(function() return r:FireServer(CFrame.new(1, 2, 3), "x", {1, 2}) end)
        if not ok and tostring(v):find("valid member", 1, true) then return false, tostring(v) end
        if ok and v ~= nil then return false, "istek başka bir fonksiyona dönüştü: " .. tostring(v):sub(1, 60) end
        return true
    end
    end
    H.kur = hazirla
    local function peek(o, k) return o[k] end   -- yazmadan onceki deger
    H.ex = {}
    H.kurY = function()
    if not H.set then H.kur() end
    H.kurY = function() end
    local chk, src, cc, WP = H.i.chk, H.i.src, H.i.cc, H.WP
    H.ni = pcall(function()
        local old
        old = hookmetamethod(game, "__newindex", cc(function(self, k, v)
            if (H.sy or H.wr and WP[k]) and not H.kapali and chk() then
                if H.sy then pcall(H.sy, self, k) end
                if not (H.wr and WP[k]) then return old(self, k, v) end
                local b, now = H.wb, os.clock()
                local w = H.lw[self]; if not w then w = {}; H.lw[self] = w end
                w[k] = now
                local ok, ov = pcall(peek, self, k)
                if #b < 5000 then b[#b + 1] = {now, self, k, v, H.fr, ok, ov} else H.lostw = (H.lostw or 0) + 1 end
            end
            return old(self, k, v)
        end))
    end)
    -- sahiplik ayarlari icin kullanilan executor fonksiyonlari
    H.ex = {}
    for _, n in ipairs({"setsimulationradius", "sethiddenproperty", "setscriptable", "firetouchinterest", "replicatesignal"}) do
        local sr = W.SC and W.SC.sar[n]; local fn = sr and sr.asil or GENV[n]
        if type(fn) == "function" and pcall(function()
            local old
            old = hookfunction(fn, cc(function(...)
                if H.wr then local b = H.ab; if #b < 3000 then b[#b + 1] = {t = os.clock(), m = n, src = src(), a = table.pack(...)} end end
                return old(...)
            end))
        end) then H.ex[#H.ex + 1] = n end
    end
    end
end
W.sigorta = function(neden)   -- istek yolu bozuk: kancayi kapat, kimin bozdugunu bul
    if H.kapali and H.neden and W.sgt == H.neden then return end
    H.kapali = true; H.neden = H.neden or neden; W.sgt = H.neden
    local ok = not H.sagla or H.sagla()
    local s = "SIGORTA ATTI | " .. H.neden .. " | istek izleme kapatildi, " .. (ok and "oyunun istekleri simdi SAGLAM" or "istekler HALA BOZUK: baska bir scriptin kancasi bozuyor, oyuna yeniden gir")
    add(s); addR(s); note(ok and "İstek izleme kapatıldı, oyun normal devam ediyor" or "DİKKAT: başka bir script istekleri bozuyor, oyuna yeniden gir")
    W.sgD = ok and "kapalı, oyun sağlam" or "BAŞKA SCRIPT BOZUYOR"
end
W.sagBak = function()
    if not H.sagla then return true end
    if H.kapali then if W.sgt ~= H.neden then W.sigorta(H.neden or "?") end return false end
    local ok, e = H.sagla(); if not ok then W.sigorta(e) end
    if (H.bozuk or 0) > (W.bzk or 0) then W.bzk = H.bozuk; add("KANCA | istegin adi " .. H.bozuk .. " kez bozulmustu, duzeltilip gonderildi") end
    return ok
end
local function selftest()   -- sunucuya gitmez: oyunda yeri olmayan, sadece burada duran bir nesne
    H.buf = {}; H.wb = {}
    local wr, sn, sk, sy = H.wr, H.sn, H.sk, H.sy; H.wr = H.kurY and H.ni == true; H.sy = nil
    local r, p = Instance.new("RemoteEvent"), Instance.new("Part")
    r.Name = "MRLUK_DENEME"
    pcall(function() r:FireServer("nc") end); pcall(function() r.FireServer(r, "fn") end)
    p.CFrame = CFrame.new(1, 2, 3)
    local a, b = false, false
    for _, e in ipairs(H.buf) do if e.o == r then if e.a[1] == "nc" then a = true elseif e.a[1] == "fn" then b = true end end end
    local c = false
    for _, e in ipairs(H.wb) do if e[2] == p then c = true end end
    H.buf = {}; H.wb = {}; H.ab = {}; H.wr = wr; H.sy = sy; W.okN = a
    r:Destroy(); p:Destroy()
    W.okReq = a and b
    local s = string.format("KENDINI DENEME | normal istek: %s | dogrudan cagri: %s | ozellik yazma: %s | sahiplik fonksiyonlari: %s", a and "CALISIYOR" or "YAKALANMIYOR", b and "CALISIYOR" or "YAKALANMIYOR", not H.ni and "kapali" or c and "CALISIYOR" or "YAKALANMIYOR", #H.ex > 0 and table.concat(H.ex, ", ") or "yok")
    add(s); addR(s)
end
local function whoIs(c) return c == true and "SCRIPT" or c == false and "oyun" or "?" end
local function path(o) local ok, s = pcall(function() return o:GetFullName() end); s = ok and s or "?"; return (s:gsub("Workspace%.Blocks%.[^%.]+", "Bloklar")) end
local function args(a) local t = {}; for i = 1, a.n do t[i] = f(a[i]) end local s = table.concat(t, " ; "); return #s > 6000 and s:sub(1, 6000) .. "...(+" .. #s - 6000 .. " harf)" or s end
local function private(n) n = n:lower(); return n:find("chat", 1, true) or n:find("saymessage", 1, true) or n:find("whisper", 1, true) end
local function requests()
    local b = H.buf; H.buf = {}
    local prev
    FULL = true
    for _, e in ipairs(b) do
        if e.res then
            local q = e.res
            if q.key then
                local ms = (e.t - q.t) * 1000
                if q.g then q.g.te = e.t end
                if W.K then pcall(W.K.cvp, q, e); pcall(W.X.cvp, q, e) end
                local r = W.req[q.key]; if r then r.ms = (r.ms or 0) + ms; r.nr = (r.nr or 0) + 1; r.mx = math.max(r.mx or 0, ms) end
                addR(string.format("[%8.3f] CEVAP #%d | %.0f ms | %s", e.t - W.t0, q.id, ms, e.a.n == 0 and "(bos)" or args(e.a)))
            end
        elseif prev and prev.o == e.o and prev.m:lower() == e.m:lower() and prev.via ~= e.via and e.t - prev.t < 0.0005 and prev.a.n == e.a.n then   -- ayni istek iki kancadan gecti
        else
            prev = e
            local nm = read(e.o, "Name") or "?"
            if private(nm) then W.chat = (W.chat or 0) + 1 else
                local key = path(e.o) .. " (" .. whoIs(e.c) .. ")"
                e.key = key
                local r = W.req[key]
                if not r then r = {n = 0, m = e.m}; W.req[key] = r end
                r.n = r.n + 1; r.lt = e.t; r.ft = r.ft or e.t
                local par = read(e.o, "Parent")
                local tool, a1 = (par and par.Name .. "." or "") .. nm, type(e.a[1]) == "string" and e.a[1]:sub(1, 60) or ""
                local ck
                for i = #W.clicks, math.max(1, #W.clicks - 5), -1 do local c = W.clicks[i]; if e.t >= c.t then if e.t - c.t < 1.5 then ck = c end break end end
                local cs = ""
                if ck then cs = string.format(" | TIK #%d'den %.0f ms sonra", ck.n, (e.t - ck.t) * 1000); ck.r = ck.r or {}; local q = tool .. (a1 ~= "" and " " .. a1 or ""); ck.r[q] = (ck.r[q] or 0) + 1 end
                local g = W.rq[#W.rq]
                if g and g.tool == tool and g.a == a1 and g.who == whoIs(e.c) then g.n = g.n + 1; g.t2 = e.t else g = {tool = tool, a = a1, who = whoIs(e.c), n = 1, t = e.t, t2 = e.t, s = nil}; W.rq[#W.rq + 1] = g end
                e.g = g
                if W.K then local ok, er = pcall(W.K.git, e, tool, a1, whoIs(e.c)); if ok then ok, er = pcall(W.X.git, e, tool, a1, whoIs(e.c)) end; if not ok and not W.kerr then W.kerr = true; add("NESNE HATASI: " .. tostring(er)) end FULL = true end
                local s = args(e.a)
                if e.c ~= false and #(r.ex or {}) < 2 then r.ex = r.ex or {}; r.ex[#r.ex + 1] = s:sub(1, 500) end
                addR(string.format("[%8.3f] #%d GIDEN %s | %s:%s%s | %s", e.t - W.t0, e.id, whoIs(e.c), path(e.o), e.m, cs, s .. (e.bt and " | ~" .. e.bt .. " bayt" or "") .. (e.zn and e.zn ~= "" and " | cagiran " .. e.zn or "")))
                if r.n <= 5 then FULL = false; local q = args(e.a); FULL = true; add(string.format("GIDEN (%s) #%d | %s:%s | %s", whoIs(e.c), e.id, nm, e.m, q:sub(1, 500))) end
            end
        end
    end
    FULL = false
    if H.lost then addR("(!) " .. H.lost .. " istek cok hizli geldigi icin yazilamadi"); H.lost = nil end
end
local KEEP = {"BasePart", "BodyMover", "Constraint", "JointInstance", "WeldConstraint", "Humanoid", "Camera", "Player", "Attachment", "Model"}
local function writes()   -- diger script neye ne yaziyor, bir karede hangi sirayla
    local b = H.wb; H.wb = {}
    local fr, seq
    local function close()
        if seq and #seq > 0 then
            local o, last, n = {}, nil, 0
            local function push() if last then o[#o + 1] = last .. (n > 1 and " x" .. n or "") end end
            for _, x in ipairs(seq) do if x == last then n = n + 1 else push(); last = x; n = 1 end end
            push()
            local k = #o > 30 and table.concat(o, " > ", 1, 30) .. " > +" .. #o - 30 or table.concat(o, " > ")
            if W.seq[k] or W.nseq < 3000 then if not W.seq[k] then W.nseq = W.nseq + 1 end W.seq[k] = (W.seq[k] or 0) + 1 end
            W.wfr = W.wfr + 1
        end
    end
    for _, e in ipairs(b) do
        local o, keep = e[2], false
        for _, c in ipairs(KEEP) do if o:IsA(c) then keep = true break end end
        if keep and (o:IsA("BasePart") or o:IsA("Model")) and not modelOf(o) and not (LP.Character and (o == LP.Character or o:IsDescendantOf(LP.Character))) then W.other = (W.other or 0) + 1; keep = false end   -- onizleme gibi yapinin disindaki parcalar
        if keep then
            if e[5] ~= fr then close(); fr = e[5]; seq = {} end
            local k = short(o) .. "." .. e[3]
            seq[#seq + 1] = k
            local id = (W.id[o] or modelOf(o) and W.id[modelOf(o)] or 0) .. k
            local r = W.wr[id]
            if not r then r = {n = 0, last = -1, sk = 0}; W.wr[id] = r end
            r.n = r.n + 1; W.wk[k] = (W.wk[k] or 0) + 1
            local nv, ov = f(e[4]), e[6] and f(e[7]) or "?"
            if e[3] == "Position" and o.ClassName == "BodyPosition" then W.mvt[o] = e[1] end
            local real, gap = nv ~= ov, nil
            if typeof(e[4]) == "CFrame" and typeof(e[7]) == "CFrame" then gap = (e[4].Position - e[7].Position).Magnitude elseif typeof(e[4]) == "Vector3" and typeof(e[7]) == "Vector3" then gap = (e[4] - e[7]).Magnitude end
            local wc = W.wc[k]; if not wc then wc = {n = 0, r = 0, g = 0, gm = 0, gn = 0}; W.wc[k] = wc end
            wc.n = wc.n + 1; if real then wc.r = wc.r + 1 end; wc.v = nv
            if gap and gap > 0.5 and e[3] == "CFrame" and o:IsA("BasePart") and modelOf(o) and #W.snapd < 20000 then W.snapd[#W.snapd + 1] = gap end
            if gap then wc.g = wc.g + gap; wc.gn = wc.gn + 1; wc.gm = math.max(wc.gm, gap) end
            if r.n <= 4 or (e[1] - r.last >= 1 and nv ~= r.v) then
                r.v = nv
                add(string.format("SCRIPT YAZDI | t=%.3f kare %d | %s.%s | %s -> %s%s%s", e[1] - W.t0, e[5], f(o), e[3], ov, nv, gap and string.format(" (%.2f stud)", gap) or real and "" or " (ayni deger)", r.sk > 0 and " (+" .. r.sk .. " yazma)" or ""))
                r.last = e[1]; r.sk = 0
            else r.sk = r.sk + 1 end
        end
    end
    close()
    if H.lostw then add("(!) " .. H.lostw .. " yazma kaydedilemedi (cok hizli)"); H.lostw = nil end
    local a = H.ab; H.ab = {}
    for _, e in ipairs(a) do
        local isI = typeof(e.o) == "Instance"
        if not (isI and (e.o:IsA("GuiObject") or e.o:IsA("LayerCollector") or e.o:IsA("UIBase") or e.o == W.box)) then
            local k = (isI and short(e.o) .. ":" or "") .. e.m
            local n = (W.act[k] or 0) + 1; W.act[k] = n
            if n <= 12 then local t = {}; for i = 1, math.min(e.a.n, 6) do t[i] = f(e.a[i]) end; add(string.format("SCRIPT CAGIRDI | t=%.3f | %s%s(%s)%s", e.t - W.t0, isI and f(e.o) .. ":" or "", e.m, table.concat(t, ", "):sub(1, 400), e.src ~= "" and " | satir " .. e.src or "")) end
        end
    end
end

-- ---------------------------------------------------------------- SEN: tus, fare, alet, durum
local function guiAt(x, y)   -- tikta farenin altindaki dugme / yazi (baska scriptlerin paneli dahil)
    local out = {}
    local roots = {CoreGui}
    roots[#roots + 1] = LP:FindFirstChildOfClass("PlayerGui")
    local hits = {}; W.ustu = false
    pcall(function() if gethui then roots[#roots + 1] = gethui() end end)
    for _, r in ipairs(roots) do
        pcall(function() for _, g in ipairs(r:GetGuiObjectsAtPosition(x, y)) do
            local sg = g:FindFirstAncestorWhichIsA("LayerCollector"); if sg == W.gui then W.ustu = true end
            if g.Visible and #out < 3 and (g:IsA("GuiButton") or g:IsA("TextLabel")) and sg ~= W.gui and not (sg and (sg.Name:find("PlayerList") or sg.Name:find("Chat"))) then
                local s = read(g, "Text")
                hits[#hits + 1] = g
                out[#out + 1] = string.format("%s %s%s [%s]", g.ClassName, g.Name, s and s ~= "" and ' "' .. s:sub(1, 40) .. '"' or "", sg and sg.Name or "?")
            end
        end end)
    end
    return out, hits
end
local function panel(g)   -- diger scriptin paneli: ilk tikta butun dugme ve yazilari listele, tiktan sonra degisen yaziyi yaz
    local sg = g and g:FindFirstAncestorWhichIsA("LayerCollector")
    if not sg or sg.Name == "RobloxGui" then return end
    if not W.pan[sg] then
        W.pan[sg] = true
        local t = {}
        for _, o in ipairs(sg:GetDescendants()) do if (o:IsA("TextButton") or o:IsA("TextLabel")) and #t < 200 then local s = read(o, "Text"); if s and s ~= "" then t[#t + 1] = (o:IsA("TextButton") and "[" .. s:sub(1, 50) .. "]" or s:sub(1, 80)):gsub("\n", " ") end end end
        add("PANEL " .. sg.Name .. " | " .. table.concat(t, " , "))
    end
    local old = read(g, "Text")
    task.delay(0.25, function() if W.on then local n = read(g, "Text"); if n ~= old then add("DUGME YAZISI DEGISTI | " .. tostring(old) .. " -> " .. tostring(n)) end end end)
end
local BN = {MouseButton1 = "SOL TIK", MouseButton2 = "SAG TIK", MouseButton3 = "ORTA TIK", Touch = "DOKUNMA"}
local function player()
    local C = W.conns
    conn(C, UIS.InputBegan, function(i, gp)
        if not W.on then return end
        local u = i.UserInputType.Name
        if not W.A.girdi then   -- kayit yok; sadece fizik olcumu icin basili tuslar bilinir
            if (u == "Keyboard" or u:sub(1, 7) == "Gamepad") and not UIS:GetFocusedTextBox() then W.keys[i.KeyCode.Name] = true; W.fine = os.clock() + 1.5; W.kdown(i.KeyCode.Name) elseif BN[u] then W.down[u] = os.clock(); W.fine = os.clock() + 1.5 end
            return
        end
        if BN[u] then
            local p, g, hits = i.Position, guiAt(i.Position.X, i.Position.Y)
            pcall(panel, hits and hits[1])
            local t, h = mouse.Target, mouse.Hit
            local me = hrp()
            W.down[u] = os.clock(); W.fine = os.clock() + 1.5
            W.nclick = W.nclick + 1
            local g1 = hits and hits[1]
            W.click = {n = W.nclick, t = os.clock(), l = W.ustu and "(izleyici penceresi)" or g1 and (read(g1, "Text") or g1.Name) or t and nameOf(t) or "bosluk", b = BN[u], me = me and me.Position, h = h and h.Position, e = W.tool}
            if #W.clicks < 2000 then W.clicks[#W.clicks + 1] = W.click end
            add(string.format("#%d %s | ekran %.0f/%.0f | %s | nokta %s | sana %.0f stud%s | elde %s", W.nclick, BN[u], p.X, p.Y, W.ustu and "IZLEYICI PENCERESI" or #g > 0 and "DUGME: " .. table.concat(g, " > ") or "neye: " .. (t and nameOf(t) or "bosluk"), h and f(h.Position) or "-", h and me and (h.Position - me.Position).Magnitude or 0, gp and " | arayuz kullandi" or "", W.tool or "bos"))
            if not g1 and t and modelOf(t) then local m = modelOf(t); local pp = m:FindFirstChild("PPart"); add(string.format("   tiklanan blok: %s | parca %s | blogun ortasina gore %s | boyut %s | sabit %s | %s", f(m), t.Name, h and f(t.CFrame:PointToObjectSpace(h.Position)) or "?", f(t.Size), tostring(t.Anchored), pp and own(pp) or "?")) end
        elseif u:sub(1, 7) == "Gamepad" then W.keys[i.KeyCode.Name] = true; add("KOL + " .. i.KeyCode.Name)
        elseif u == "Keyboard" and not UIS:GetFocusedTextBox() then   -- yazi kutusuna yazilanlar kaydedilmez
            W.keys[i.KeyCode.Name] = true; W.fine = os.clock() + 1.5; W.kdown(i.KeyCode.Name); add("TUS + " .. i.KeyCode.Name .. (gp and " (arayuz kullandi)" or ""))
        end
    end)
    conn(C, UIS.InputEnded, function(i)
        if not W.on then return end
        local u = i.UserInputType.Name
        if BN[u] and W.down[u] then
            local h = mouse.Hit
            if W.A.girdi and os.clock() - W.down[u] > 0.3 then add(string.format("%s BIRAKILDI | %.2f sn basildi | nokta %s", BN[u], os.clock() - W.down[u], h and f(h.Position) or "-")) end W.down[u] = nil
        elseif u:sub(1, 7) == "Gamepad" then W.keys[i.KeyCode.Name] = nil; if W.A.girdi then add("KOL - " .. i.KeyCode.Name) end
        elseif u == "Keyboard" and W.keys[i.KeyCode.Name] then W.keys[i.KeyCode.Name] = nil; W.fine = os.clock() + 1.5; W.kup(i.KeyCode.Name); if W.A.girdi then add("TUS - " .. i.KeyCode.Name) end end
    end)
    conn(C, UIS.InputChanged, function(i) if W.on and W.A.girdi and i.UserInputType.Name == "MouseWheel" then add("TEKERLEK | " .. (i.Position.Z > 0 and "yukari" or "asagi")) end end)
    local function props(list, o, nm, ps)   -- kamera / karakter ayarlari degisince yaz
        if not o then return end
        local t = {}
        for _, p in ipairs(ps) do
            t[#t + 1] = p .. "=" .. f(read(o, p))
            local ok, sig = pcall(function() return o:GetPropertyChangedSignal(p) end)
            if ok and sig then conn(list, sig, function() if not W.A.karakter then return end W.chg[nm .. "." .. p] = (W.chg[nm .. "." .. p] or 0) + 1; if W.chg[nm .. "." .. p] <= 40 then add(nm .. " DEGISTI | " .. p .. " = " .. f(read(o, p))) end end) end
        end
        local z = nm .. " | " .. table.concat(t, ", "); if W.A.karakter then add(z) else W.ilkP[#W.ilkP + 1] = z end
    end
    props(C, WS.CurrentCamera, "KAMERA", {"CameraType", "CameraSubject", "FieldOfView"})
    props(C, LP, "OYUNCU", {"ReplicationFocus", "CameraMode", "CameraMaxZoomDistance", "DevEnableMouseLock"})
    local cc = {}
    local function char(ch)
        drop(cc)
        if not ch then return end
        local hu = ch:WaitForChild("Humanoid", 8)
        props(cc, hu, "KARAKTER", {"WalkSpeed", "JumpPower", "JumpHeight", "PlatformStand", "AutoRotate", "Sit"})
        props(cc, ch:WaitForChild("HumanoidRootPart", 8), "GOVDE", {"Anchored", "CanCollide"})
        for _, t in ipairs(ch:GetChildren()) do if t:IsA("Tool") then W.tool = t.Name end end
        conn(cc, ch.ChildAdded, function(t) if t:IsA("Tool") then W.tool = t.Name; if W.A.alet then add("ALET | ele alindi: " .. t.Name) end end end)
        conn(cc, ch.ChildRemoved, function(t) if t:IsA("Tool") then if W.tool == t.Name then W.tool = nil end if W.A.alet then add("ALET | birakildi: " .. t.Name) end end end)
        conn(cc, ch.DescendantAdded, function(o) if not W.A.karakter then return end if FORCE[o.ClassName] or o.ClassName == "Attachment" and not o:FindFirstAncestorWhichIsA("Accoutrement") then task.defer(function() add("SENDE YENI | " .. o.ClassName .. " " .. o.Name .. " @ " .. f(o.Parent)) end) end end)
        if hu then conn(cc, hu.StateChanged, function(_, n) W.state = n.Name; if W.A.karakter then add("DURUM | " .. n.Name) end end); conn(cc, hu.Seated, function(s, seat) if not W.A.karakter then return end add("KOLTUK | " .. (s and "oturdu: " .. f(seat) or "kalkti")) end) end
    end
    task.spawn(char, LP.Character); conn(C, LP.CharacterAdded, function(ch) add("YENIDEN DOGDUN"); char(ch) end)
    W.cc = cc
end
W.gelenAc = function()   -- 'gelen' ayari acilinca bir kez
    if W.akt.gelen2 then return end W.akt.gelen2 = true
    local C = W.conns
    -- sunucudan gelenler: yapidaki bloklardan ya da karakterinden bahsedenler tam, digerleri sadece sayilir
    for _, r in ipairs(RepS:GetDescendants()) do
        if r:IsA("RemoteEvent") or r.ClassName == "UnreliableRemoteEvent" then
            local last, nin = -1, 0
            conn(C, r.OnClientEvent, function(...)
                if not W.on or not W.A.gelen then return end
                W.inc[r.Name] = (W.inc[r.Name] or 0) + 1
                if W.K and not private(r.Name) then local pk = table.pack(...); pcall(W.K.gel, r.Name, pk); pcall(W.X.gel, r, pk) end
                nin = nin + 1
                if nin <= 4 and not private(r.Name) then
                    FULL = true; local ok, s = pcall(args, table.pack(...)); FULL = false
                    addR(string.format("[%8.3f] GELEN | %s | %s", os.clock() - W.t0, path(r), ok and s:sub(1, 1500) or "?"))
                end
                if os.clock() - last < 0.3 then return end
                local hit
                local function scan(v, d)
                    if hit then return end
                    if typeof(v) == "Instance" then local m = modelOf(v); if (m and W.id[m]) or v == LP.Character then hit = true end
                    elseif type(v) == "table" and d < 4 then for _, x in pairs(v) do scan(x, d + 1) end end
                end
                local a = table.pack(...)
                for i = 1, a.n do scan(a[i], 0) end
                if hit then last = os.clock(); local t = {}; for i = 1, math.min(a.n, 6) do t[i] = f(a[i]) end; add("GELEN | " .. r.Name .. " | " .. table.concat(t, " ; "):sub(1, 500)); addR(string.format("[%8.3f] GELEN (blogunla ilgili) | %s | %s", os.clock() - W.t0, path(r), table.concat(t, " ; "):sub(1, 1500))) end
            end)
        end
    end
end

-- ---------------------------------------------------------------- v4: NESNE HIKAYESI (K) - sadece okur
local K = {}; W.K = K
do
    local MAXT, MAXB = 20, 800
    local function now() return os.clock() - W.t0 end
    local degis
    local function kisa(s, n) s = tostring(s); return #s > n and s:sub(1, n) .. "..." or s end
    local function ppOf(o) return o:IsA("BasePart") and o or o:FindFirstChild("PPart") or o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true) end
    local function benim(p) local ok, v = pcall(function() return isnetworkowner(p) end); if ok then return v == true end end
    local function servolar(p)   -- bagli servo / motor sayisi
        local s, n = {}, 0
        pcall(function() for _, x in ipairs(p:GetConnectedParts(true)) do local m = modelOf(x); if m and not s[m] and (m.Name == "Servo" or m.Name == "Motor") then s[m] = true; n = n + 1 end end end)
        return n
    end
    -- o anda sen neredeydin, ne yapiyordun
    local function ben(p)
        local me = hrp(); local t = {}
        if me then t[#t + 1] = "sen " .. f(me.Position) .. (p and string.format(" (%.0f stud uzakta)", (me.Position - p).Magnitude) or "") end
        t[#t + 1] = "elde " .. (W.tool or "bos")
        local c = W.click
        if c and os.clock() - c.t < 5 then t[#t + 1] = string.format("son tik #%d, %.1f sn once: %s -> %s", c.n, os.clock() - c.t, c.b, kisa(c.l, 50)) end
        local ks = {}; for k in pairs(W.keys) do ks[#ks + 1] = k end
        if #ks > 0 then table.sort(ks); t[#t + 1] = "tus " .. table.concat(ks, "+") end
        return table.concat(t, ", ")
    end
    local function yaz(t, s, b)   -- nesnenin hikayesine satir
        if #t.l < 4000 then t.l[#t.l + 1] = string.format("[%8.3f] %s%s", now(), s, b and " | " .. ben(t.p) or "") end
        add("N" .. t.no .. " " .. t.ad .. " | " .. s)
    end
    K.sifirla = function()
        for _, t in ipairs(K.T or {}) do pcall(function() t.kutu:Destroy() end); pcall(function() t.bb:Destroy() end) end
        K.T = {}; K.by = setmetatable({}, {__mode = "k"}); K.no = 0; K.RQ = {}; K.rm = setmetatable({}, {__mode = "k"}); K.rb = {}; K.Q = {}; K.ozet = {}; K.son = {}; K.kayip = {}; K.isr = {}; K.har = {}; K.env = {}; K.envL = {}; K.kon = {}; K.nb = 0; K.bl = {}; K.ri = 1; K.gz = {}; W.O = {}
    end
    -- ===== nesne ekle / cikar =====
    K.ekle = function(o)
        if not W.on or not o or K.by[o] then return end
        if #K.T >= MAXT then note("En \u{00E7}ok " .. MAXT .. " nesne") return end
        local p = ppOf(o); if not p then return end
        K.no = K.no + 1
        local t = {o = o, pp = p, no = K.no, ad = modelOf(o) and o.Name or (nameOf(o):match("[^%.]+$") or o.Name), l = {}, p = p.Position, q = p.Position, qt = os.clock(), anc = p.Anchored, own = benim(p), n = {git = 0, gel = 0, har = 0}}
        K.T[#K.T + 1] = t; K.by[o] = t
        pcall(function()
            local b = Instance.new("SelectionBox"); b.Adornee = o; b.LineThickness = 0.05; b.Color3 = Color3.fromRGB(90, 220, 255); b.Parent = W.gui; t.kutu = b
            local g = Instance.new("BillboardGui"); g.Adornee = p; g.Size = UDim2.new(0, 170, 0, 34); g.StudsOffset = Vector3.new(0, p.Size.Y / 2 + 2, 0); g.AlwaysOnTop = true; g.Parent = W.gui; t.bb = g
            local x = Instance.new("TextLabel"); x.Size = UDim2.new(1, 0, 1, 0); x.BackgroundTransparency = 0.35; x.BackgroundColor3 = Color3.fromRGB(15, 15, 20); x.TextColor3 = Color3.new(1, 1, 1); x.TextSize = 11; x.Font = Enum.Font.GothamBold; x.Text = ""; x.Parent = g; t.tx = x
        end)
        yaz(t, string.format("IZLEME BASLADI | %s | yer %s | boyut %s | sabit %s | kontrol %s | bagli servo/motor %d", nameOf(o), f(p.Position), f(p.Size), tostring(p.Anchored), t.own == nil and "okunamiyor" or t.own and "SENDE" or "sunucuda", servolar(p)), true)
        if not modelOf(o) then pcall(K.oyunN, t) end
        return t
    end
    K.oyunN = function(t)   -- haritadaki nesne
        local o, p = t.o, t.pp
        local par, sb, ic = 0, 0, {}
        local l = o:GetDescendants(); l[#l + 1] = o
        for _, x in ipairs(l) do
            if x:IsA("BasePart") then par = par + 1; if x.Anchored then sb = sb + 1 end
            elseif PROPS[x.ClassName] or x:IsA("ClickDetector") or x:IsA("ProximityPrompt") or x:IsA("ValueBase") or x:IsA("LuaSourceContainer") or x:IsA("TouchTransmitter") or x:IsA("Sound") then ic[x.ClassName] = (ic[x.ClassName] or 0) + 1 end
        end
        local z = {}; for k, n in pairs(ic) do z[#z + 1] = n .. " " .. k end; table.sort(z)
        yaz(t, string.format("OYUN NESNESI | %s | %d parca (%d sabit) | icinde: %s", kisa(nameOf(o), 120), par, sb, #z > 0 and table.concat(z, ", ") or "ozel bir sey yok"))
        local a = {}; pcall(function() for k, v in pairs(o:GetAttributes()) do a[#a + 1] = k .. "=" .. f(v) end end); if #a > 0 then yaz(t, "OZNITELIKLER | " .. table.concat(a, ", ")) end
        local function izle(sig, fn) conn(W.bc, sig, function(...) if W.on and not t.bitti and (t.ny or 0) < 1500 then t.ny = (t.ny or 0) + 1; fn(...) end end) end
        for _, k in ipairs({{"Anchored"}, {"CanCollide"}, {"Size"}, {"Color"}, {"Transparency"}}) do
            local ok, g = pcall(function() return p:GetPropertyChangedSignal(k[1]) end)
            if ok and g then local son = -9; izle(g, function() if os.clock() - son < 0.2 then return end son = os.clock()
                local v = read(p, k[1]); degis(k[1] == "Anchored" and (v and "sabitlendi" or "sabiti ACILDI") or k[1] == "CanCollide" and (v and "carpismasi acildi" or "carpismasi kapandi") or k[1] == "Size" and "boyu degisti" or k[1] == "Color" and "boyandi" or "saydamligi degisti", o, (k[1] == "Size" or k[1] == "Transparency" or k[1] == "Color") and f(v) or nil) end) end
        end
        pcall(function() izle(o.AttributeChanged, function(k) yaz(t, "OZNITELIK DEGISTI | " .. k .. " = " .. f(o:GetAttribute(k))) end) end)
        pcall(function() izle(o.DescendantAdded, function(x) yaz(t, "ICINE EKLENDI | " .. x.ClassName .. " " .. x.Name) end) end)
        pcall(function() izle(o.DescendantRemoving, function(x) yaz(t, "ICINDEN SILINDI | " .. x.ClassName .. " " .. x.Name) end) end)
        local nd = 0
        for _, x in ipairs(l) do
            if x:IsA("ClickDetector") then izle(x.MouseClick, function(pl) if pl == LP then yaz(t, "SEN TIKLADIN (ClickDetector)", true) end end)
            elseif x:IsA("ProximityPrompt") then izle(x.Triggered, function(pl) if pl == LP then yaz(t, "SEN KULLANDIN (" .. tostring(x.ActionText) .. ")", true) end end)
            elseif x:IsA("ValueBase") then pcall(function() izle(x.Changed, function(v) yaz(t, "DEGER | " .. x.Name .. " = " .. f(v)) end) end)
            elseif x:IsA("BasePart") and nd < 20 then nd = nd + 1; local son = -9
                izle(x.Touched, function(h)
                    if os.clock() - son < 1 then return end
                    local b = LP.Character and h:IsDescendantOf(LP.Character); local m = not b and modelOf(h)
                    if b or m then son = os.clock(); yaz(t, b and "SEN DOKUNDUN (" .. h.Name .. ")" or "BLOGUN DEGDI: " .. nameOf(h), true) end
                end)
            end
        end
    end
    K.cikar = function(o)
        local t = K.by[o]; if not t then return end
        yaz(t, "IZLEME BITTI (sen cikardin)"); K.by[o] = nil; t.bitti = true
        pcall(function() t.kutu:Destroy() end); pcall(function() t.bb:Destroy() end)
    end
    K.sec = function(h)   -- tiklanan sey: kendi blogun ya da haritadaki nesne
        if not h then return end
        local m = modelOf(h); if m then return m end
        local c = h
        while c and c ~= WS do if c:IsA("Model") and Players:GetPlayerFromCharacter(c) then return nil, "Oyuncular izlenmez" end c = c.Parent end
        if h:IsA("Terrain") then return nil, "Zemin izlenmez" end
        local b = WS:FindFirstChild("Blocks")
        if b and h:IsDescendantOf(b) then   -- sahipsiz blok izlenir; baska oyuncunun klasorundeki izlenmez
            local k = h; while k.Parent and k.Parent ~= b do k = k.Parent end
            if k ~= h then local m = h; while m.Parent and m.Parent ~= k do m = m.Parent end return m end
        end
        local md = h:FindFirstAncestorWhichIsA("Model")
        return md and md ~= WS and #md:GetDescendants() <= 200 and md or h
    end
    -- ===== istekler =====
    local function icindekiler(a)   -- istegin icinde adi gecen nesneler
        local s, l, n = {}, {}, 0
        local function gez(v, d)
            if n > 3000 then return end
            n = n + 1
            if typeof(v) == "Instance" then local m = modelOf(v) or v; if not s[m] then s[m] = true; l[#l + 1] = m end; if m ~= v and not s[v] then s[v] = true end
            elseif type(v) == "table" and d < 5 then for k, x in pairs(v) do if k ~= "n" then gez(x, d + 1) end end end
        end
        for i = 1, a.n or #a do gez(a[i], 0) end
        return s, l
    end
    local function sahibi(v) local n = 0; while v and v ~= WS and n < 8 do local t = K.by[v]; if t then return t end v = v.Parent; n = n + 1 end end
    local function izlenen(l)   -- listedeki nesneler ya da onlara bagli servolar icinden izlenenler
        local r = {}
        for _, m in ipairs(l) do
            local t = sahibi(m); if t then r[t] = true end
            if not t and (m.Name == "Servo" or m.Name == "Motor") and #K.T > 0 and #l <= 60 then pcall(function() for _, x in ipairs(m.PPart:GetConnectedParts(true)) do local q = modelOf(x); if q and K.by[q] then r[K.by[q]] = "servosu" end end end) end
        end
        return r
    end
    K.git = function(e, tool, a1, who)
        local s, l = icindekiler(e.a)
        local r = {id = e.id, tool = tool, a = a1, who = who, t = e.t, l = l, c = {}, d = {}, y = {}}
        e.kr = r
        K.RQ[#K.RQ + 1] = r
        for _, m in ipairs(l) do local t = sahibi(m); if t then m = t.o end; local q = K.rm[m]; if not q then q = {}; K.rm[m] = q end; table.insert(q, 1, r); q[4] = nil end
        if tool:find("BuildingTool", 1, true) and a1 ~= "" then K.rb[a1] = r end
        for i = 1, math.min(#l, 400) do local m = l[i]; if modelOf(m) == m then local p = m:FindFirstChild("PPart"); if p then r.y[m] = {p.Position, p.Anchored} end end end
        for t, how in pairs(izlenen(l)) do
            t.n.git = t.n.git + 1; t.sr = r
            if t.n.git <= 400 then local old = FULL; FULL = false; yaz(t, string.format("GIDEN ISTEK #%d (%s) | %s%s%s | %s", e.id, who, tool, a1 ~= "" and " \"" .. a1 .. "\"" or "", how == "servosu" and " | bu nesneye BAGLI SERVO icin" or "", kisa(args(e.a), 260)), true); FULL = old end
            if tool:find("QueueBlocks", 1, true) then t.q0 = e.t end
        end
        local ad = tool:lower()
        if W.A.harpun and (ad:find("harpo") or ad:find("harpun") or ad:find("spear") or ad:find("grap")) then K.atis("istek " .. tool, r) end
    end
    K.cvp = function(q, e)
        local r = q.kr; if not r then return end
        r.te = e.t; r.cv = e.a.n == 0 and "(bos)" or kisa(args(e.a), 160)
        for t in pairs(izlenen(r.l)) do if (t.nc or 0) < 400 then t.nc = (t.nc or 0) + 1; yaz(t, string.format("SUNUCU CEVABI #%d | %.0f ms | %s", r.id, (e.t - r.t) * 1000, r.cv)) end end
    end
    K.gel = function(nm, a)   -- sunucudan gelen
        if #K.T == 0 then return end
        local _, l = icindekiler(a)
        for t in pairs(izlenen(l)) do
            t.n.gel = t.n.gel + 1
            if t.n.gel <= 300 then yaz(t, "GELEN ISTEK | " .. nm .. " | " .. kisa(args(a), 260)) end
        end
    end
    -- degisiklik -> hangi istek yapti
    degis = function(tur, m, ek) if W.on and (W.A.istek or W.A.nesne or W.A.blok) and #K.Q < 20000 then K.Q[#K.Q + 1] = {t = os.clock(), k = tur, m = m, n = m.Name, e = ek, i = K.by[m]} end end
    local UYGUN = {{"sabit", "Anchored"}, {"carpisma", "Collision"}, {"boyu", "Scal"}, {"boyandi", "Paint"}, {"saydam", "Transparency"}, {"silindi", "Delete"}, {"kondu", "Building"}}
    local function uygun(k, r) for _, u in ipairs(UYGUN) do if k:find(u[1], 1, true) then return r.a:find(u[2], 1, true) or r.tool:find(u[2], 1, true) end end end
    local function sebep(c)   -- once bu isi yapan alet, sonra nesnenin adi gecen en yeni istek (30 ms'den yeni istek sonuc vermis olamaz)
        for g = 1, 2 do for _, r in ipairs(K.rm[c.m] or {}) do if r.t <= c.t and c.t - r.t < 3.5 and (g == 2 and c.t - r.t > 0.03 or g == 1 and uygun(c.k, r)) then return r, true end end end
        if c.k == "kondu" then local r = K.rb[c.n]; if r and r.t <= c.t and c.t - r.t < 3.5 then return r, true end end
        for i = #K.RQ, math.max(1, #K.RQ - 40), -1 do local r = K.RQ[i]; if r.t <= c.t then return c.t - r.t < 1.2 and r or nil, false end end
    end
    local function rad(r) return string.format("#%d %s%s (%s)", r.id, r.tool, r.a ~= "" and " \"" .. r.a .. "\"" or "", r.who) end
    K.coz = function()
        local n, kal = os.clock(), {}
        for _, c in ipairs(K.Q) do
            if n - c.t < 0.35 then kal[#kal + 1] = c else
                local r, kesin = sebep(c)
                if r and kesin then r.c[c.k] = (r.c[c.k] or 0) + 1; r.d[c.k] = r.d[c.k] or c.t - r.t end
                if c.i then yaz(c.i, string.format("DEGISTI | %s%s | sebep: %s", c.k, c.e and " " .. c.e or "", r and rad(r) .. string.format(", %.2f sn once%s", c.t - r.t, kesin and "" or " (tahmin)") or "istek gorulmedi (sunucu ya da fizik)")) end
                if c.k == "silindi" and W.akt.istek and not (r and kesin and r.tool:find("Delete", 1, true)) then
                    K.nk = (K.nk or 0) + 1
                    if #K.kayip < 300 then K.kayip[#K.kayip + 1] = string.format("[%8.3f] %s | son yeri %s | silme istegi YOK | onceki istek: %s", c.t - W.t0, c.n, c.e or "?", r and rad(r) or "yok") end
                end
            end
        end
        K.Q = kal
        while K.ri <= #K.RQ and n - K.RQ[K.ri].t > 3.6 do   -- istegin sonucu belli oldu
            local r = K.RQ[K.ri]; K.ri = K.ri + 1
            local oy, top = 0, 0
            for m, y in pairs(r.y) do local p = m.Parent and m:FindFirstChild("PPart"); if p and p.Anchored and y[2] then local d = (p.Position - y[1]).Magnitude; if d > 0.1 then oy = oy + 1; top = top + d end end end
            local t = {}
            for k, v in pairs(r.c) do t[#t + 1] = string.format("%d blok %s (%.2f sn sonra)", v, k, r.d[k]) end
            if oy > 0 then t[#t + 1] = string.format("%d blok yer degistirdi (ort %.1f stud)", oy, top / oy) end
            table.sort(t)
            local s = #t > 0 and table.concat(t, ", ") or "gorunen degisiklik yok"
            addR(string.format("[%8.3f] SONUC #%d | %s | %d nesne | %s", now(), r.id, r.tool .. (r.a ~= "" and " " .. r.a or ""), #r.l, s))
            if #K.son < 3000 then K.son[#K.son + 1] = string.format("[%8.3f] %s | %d nesne -> %s%s", r.t - W.t0, rad(r), #r.l, s, r.te and string.format(" | cevap %.0f ms", (r.te - r.t) * 1000) or "") end
            local key = r.tool .. (r.a ~= "" and " \"" .. r.a .. "\"" or "") .. " (" .. r.who .. ")"
            local z = K.ozet[key]; if not z then z = {n = 0, bos = 0, c = {}}; K.ozet[key] = z end
            z.n = z.n + 1; if #t == 0 then z.bos = z.bos + 1 end
            for k, v in pairs(r.c) do z.c[k] = (z.c[k] or 0) + v end; if oy > 0 then z.c["yer degistirdi"] = (z.c["yer degistirdi"] or 0) + oy end
            r.y = {}; r.l = {}
        end
        if K.ri > 2000 then local l = {}; for i = K.ri, #K.RQ do l[#l + 1] = K.RQ[i] end K.RQ = l; K.ri = 1 end
    end
    -- ===== kendi bloklarin: sabit / carpisma / boyut / renk =====
    local function bagla(m)
        if K.nb >= MAXB then K.cok = true return end
        local p = m:FindFirstChild("PPart"); if not p then return end
        K.nb = K.nb + 1; K.bl[m] = p
        local function s(k, fn) local ok, g = pcall(function() return p:GetPropertyChangedSignal(k) end); if ok and g then conn(W.bc, g, fn) end end
        s("Anchored", function() degis(p.Anchored and "sabitlendi" or "sabiti ACILDI", m) end)
        s("CanCollide", function() degis(p.CanCollide and "carpismasi acildi" or "carpismasi kapandi", m) end)
        s("Size", function() degis("boyu degisti", m, f(p.Size)) end)
        s("Color", function() degis("boyandi", m) end)
        s("Transparency", function() degis("saydamligi degisti", m, f(p.Transparency)) end)
    end
    local function envBak()   -- envanter: sahip olunan ve kullanilan
        local d = LP:FindFirstChild("Data"); if not d then return end
        for _, v in ipairs(d:GetChildren()) do if v:IsA("ValueBase") or v.ClassName:sub(-5) == "Value" then
            local a, u = read(v, "Value"), v:GetAttribute("Used")
            if type(a) == "number" then
                local o = K.env[v.Name]
                if not o then K.env[v.Name] = {a = a, u = u or 0, a0 = a, u0 = u or 0, mx = u or 0}
                elseif o.a ~= a or o.u ~= (u or 0) then
                    local r; for i = #K.RQ, math.max(1, #K.RQ - 20), -1 do if os.clock() - K.RQ[i].t < 1.5 then r = K.RQ[i] break end end
                    if #K.envL < 3000 then K.envL[#K.envL + 1] = string.format("[%8.3f] %s | sahip %s -> %s | kullanimda %s -> %s | bos %s | son istek: %s", now(), v.Name, f(o.a), f(a), f(o.u), f(u or 0), f(a - (u or 0)), r and rad(r) or "-") end
                    o.a = a; o.u = u or 0; o.mx = math.max(o.mx, o.u)
                end
            end
        end end
    end
    -- ===== harpun =====
    K.atis = function(neden, r)
        local n = os.clock(); FULL = false
        local h = K.har[#K.har]
        if h and n - h.t < 0.8 then if r then h.l[#h.l + 1] = string.format("   +%.2f sn ISTEK %s", r.t - h.t, rad(r)) end return end
        local mh = mouse.Hit
        h = {t = r and r.t or n, l = {}, hy = {}}
        h.l[1] = string.format("[%8.3f] ATIS %d | %s | %s | nisan: %s %s", h.t - W.t0, #K.har + 1, neden, ben(mh and mh.Position), mouse.Target and nameOf(mouse.Target) or "bosluk", mh and f(mh.Position) or "")
        if r then h.l[#h.l + 1] = "   istek " .. rad(r) end
        K.har[#K.har + 1] = h; add("HARPUN | " .. h.l[1])
        local o = mouse.Target and K.sec(mouse.Target); if o and modelOf(o) and not K.by[o] then K.ekle(o) end
    end
    local BAG = {RopeConstraint = 1, RodConstraint = 1, SpringConstraint = 1, WeldConstraint = 1, Weld = 1, ManualWeld = 1, Motor6D = 1, Attachment = 1, Beam = 1}
    K.yeni = function(o)   -- atistan sonra olusan ip / kuvvet / kaynak
        local h = K.har[#K.har]; if not h or os.clock() - h.t > 4 or not (FORCE[o.ClassName] or BAG[o.ClassName]) then return end
        task.defer(function()
            if not W.on or not o.Parent or #h.l > 120 then return end
            local u, ben_ = {}, false
            for _, x in ipairs(joined(o)) do if x then u[#u + 1] = nameOf(x); if modelOf(x) or LP.Character and x:IsDescendantOf(LP.Character) then ben_ = true end end end
            if not ben_ and not (modelOf(o) or LP.Character and o:IsDescendantOf(LP.Character)) then return end   -- seninle ilgisi olmayan atlanir
            local t = {}; for _, p in ipairs(PROPS[o.ClassName] or {}) do local v = read(o, p); if v ~= nil then t[#t + 1] = p .. "=" .. f(v) end end
            local hp = #u > 0 and " | uclar: " .. table.concat(u, " <-> ") or ""
            h.l[#h.l + 1] = string.format("   +%.2f sn OLUSTU %s @ %s%s | %s", os.clock() - h.t, o.ClassName, f(o.Parent), hp, kisa(table.concat(t, ", "), 220))
            for _, x in ipairs(joined(o)) do local m = x and modelOf(x); if m and FORCE[o.ClassName] and not K.by[m] then K.ekle(m) end end
        end)
    end
    -- ===== her kare: izlenen nesneler =====
    K.kare = function(dt)
        if not W.A.nesne then return end
        local n = os.clock()
        for _, t in ipairs(K.T) do if not t.bitti then
            local p = t.pp
            if not p.Parent or not t.o.Parent then
                t.bitti = true; yaz(t, string.format("KAYBOLDU | son yeri %s | son hizi %.1f | kontrol %s | sabit %s | ondan onceki istek: %s", f(t.p), t.h or 0, t.own and "SENDE" or "sunucuda", tostring(t.anc), t.sr and rad(t.sr) .. string.format(", %.1f sn once", n - t.sr.t) or "yok"), true)
                pcall(function() t.bb:Destroy() end)
            else
                local q = p.Position; local d = (q - t.p).Magnitude; t.p = q
                t.h = (t.h or 0) * 0.8 + (dt > 0 and d / dt or 0) * 0.2
                if p.Anchored ~= t.anc then   -- sabit
                    t.anc = p.Anchored
                    if not modelOf(t.o) then yaz(t, t.anc and "SABITLENDI" or "SABITI ACILDI") end
                    if not t.anc then t.a0 = n; t.kg = nil elseif t.own then K.kon[#K.kon + 1] = string.format("N%d %s: sabitlendi, kontrol %.2f sn sende kalmisti", t.no, t.ad, n - (t.ot or n)) end
                end
                local o = benim(p); if t.anc then o = false end
                if o ~= nil and o ~= t.own then
                    local s
                    if o then
                        local sv = servolar(p); t.ot = n
                        s = string.format("KONTROL SENDE | %s%s | bagli servo/motor: %s", t.a0 and string.format("sabit acildiktan %.2f sn sonra", n - t.a0) or "sabiti zaten acikti", t.q0 and n - t.q0 < 10 and string.format(", kontrol isteginden %.2f sn sonra", n - t.q0) or ", kontrol istegi GITMEDI", sv == 0 and "YOK (SERVOSUZ)" or tostring(sv))
                        K.kon[#K.kon + 1] = "N" .. t.no .. " " .. t.ad .. ": " .. s
                    elseif not t.anc then s = string.format("KONTROL GITTI (sunucuya) | %.2f sn sende kaldi | hiz %.1f", n - (t.ot or n), t.h); K.kon[#K.kon + 1] = "N" .. t.no .. " " .. t.ad .. ": " .. s end
                    t.own = o; if s then yaz(t, s, true) end
                end
                -- hareket
                local m = t.mv
                if not m then
                    if (q - t.q).Magnitude > 0.5 then
                        local w = H.lw[p]; local nd = {}
                        local r = t.sr and n - t.sr.t < 2.5 and t.sr
                        if r then nd[#nd + 1] = "olasi istek " .. rad(r) .. string.format(" (%.2f sn once)", n - r.t) end
                        if H.wr and w and w.CFrame and n - w.CFrame < 0.3 then nd[#nd + 1] = "bir script konumunu yaziyor" end
                        local fo = {}; pcall(function() for _, x in ipairs(p.Parent:GetDescendants()) do if FORCE[x.ClassName] then fo[#fo + 1] = x.ClassName end end end)
                        if #fo > 0 then nd[#nd + 1] = "ustunde kuvvet: " .. table.concat(fo, ",") end
                        local h = K.har[#K.har]; if h and n - h.t < 4 then nd[#nd + 1] = string.format("harpun atisi %d (%.2f sn once)", #K.har, n - h.t); h.l[#h.l + 1] = string.format("   +%.2f sn HAREKET ETTI N%d %s | kontrol %s", n - h.t, t.no, t.ad, t.own and "SENDE" or "sunucuda") end
                        if #nd == 0 then nd[1] = t.anc and "sunucu tasidi" or "yer cekimi / carpma" end
                        t.mv = {t = n, a = t.q, y = 0, mx = 0, l = n, b = table.concat(nd, " + ")}; t.n.har = t.n.har + 1
                        yaz(t, "HAREKET BASLADI | yer " .. f(t.q) .. " | neden: " .. t.mv.b, true)
                    elseif n - t.qt > 1 then t.q = q; t.qt = n end
                else
                    m.y = m.y + d; m.mx = math.max(m.mx, t.h)
                    if d > 0.02 then m.l = n end
                    if n - m.l > 0.5 then
                        yaz(t, string.format("HAREKET BITTI | %.2f sn, yol %.1f stud, en hizli %.0f | %s -> %s (%.1f stud)", m.l - m.t, m.y, m.mx, f(m.a), f(q), (q - m.a).Magnitude), true); t.mv = nil; t.q = q; t.qt = n
                    end
                end
            end
        end end
    end
    -- ===== saniyede 10 =====
    local tE, tG, tB, gs = 0, 0, 0, ""
    K.tik = function()
        local n = os.clock()
        K.coz()
        if n - tB > 15 then tB = n; pcall(K.rapor) end
        if W.A.envanter and n - tE > 0.5 then tE = n; envBak() end
        if not W.A.nesne then return end
        local me, ks = hrp(), {}; for k in pairs(W.keys) do ks[#ks + 1] = k end; table.sort(ks)
        for _, t in ipairs(K.T) do if not t.bitti then
            if (t.mv or n - (t.ct or 0) > 1) and #W.O < 120000 then t.ct = n; local p = me and me.Position
                W.O[#W.O + 1] = table.concat({string.format("%.2f", now()), t.no, t.ad, string.format("%.3f;%.3f;%.3f;%.2f", t.p.X, t.p.Y, t.p.Z, t.h or 0), t.own == nil and "?" or t.own and "sende" or "sunucuda", t.anc and "1" or "0", p and string.format("%.1f;%.1f;%.1f;%.1f", p.X, p.Y, p.Z, (p - t.p).Magnitude) or ";;;", table.concat(ks, "+"), W.tool or ""}, ";") end
            if t.tx then t.tx.Text = string.format("N%d %s\n%s \u{2022} %.0f stud/sn", t.no, t.ad, t.anc and "SAB\u{0130}T" or t.own == nil and "?" or t.own and "KONTROL SENDE" or "KONTROL SUNUCUDA", t.h or 0); t.tx.TextColor3 = t.anc and Color3.fromRGB(200, 200, 200) or t.own and Color3.fromRGB(120, 255, 140) or Color3.fromRGB(255, 150, 120) end
        end end
        if n - tG > 0.25 then tG = n   -- butun bloklar: kac serbest, kacinin kontrolu sende
            local sb, kn, bk, sz = 0, 0, 0, 0
            for m, p in pairs(K.bl) do if p.Parent and m.Parent then if not p.Anchored and m.Name ~= "Servo" and m.Name ~= "Motor" then sb = sb + 1; if bk < 250 then bk = bk + 1; if benim(p) then kn = kn + 1; if sz >= 0 and kn <= 15 and servolar(p) == 0 then sz = sz + 1 end end end end else K.bl[m] = nil end end
            local s = string.format("serbest %d blok, bakilan %d, kontrolu sende %d, ilk %d'inde servosuz %d", sb, bk, kn, math.min(kn, 15), sz)
            if s ~= gs then gs = s; if #K.gz < 3000 then K.gz[#K.gz + 1] = string.format("[%8.3f] %s", now(), s) end; K.enS = math.max(K.enS or 0, sz) end
        end
    end
    K.isaret = function() if not W.on then return end local me = mouse.Target; K.isr[#K.isr + 1] = string.format("[%8.3f] ISARET %d | %s | fare: %s", now(), #K.isr + 1, ben(), me and nameOf(me) or "bosluk"); add("################ " .. K.isr[#K.isr]); addR("################ " .. K.isr[#K.isr]); note("\u{0130}\u{015F}aret " .. #K.isr .. " kondu") end
    -- ===== tek dosya rapor =====
    K.rapor = function()
        local o = {}
        local function w(s) o[#o + 1] = s end
        local function liste(bas, l, mx) w(""); w("======== " .. bas .. " (" .. #l .. ")"); if #l == 0 then w("  yok") end; if #l > mx then w("  ... ilk " .. #l - mx .. " satir atlandi, tamami diger dosyalarda") end; for i = math.max(1, #l - mx + 1), #l do w("  " .. l[i]) end end
        w("MRLUK RAPORU v6.5 | " .. os.date("%d.%m.%Y %H:%M:%S") .. string.format(" | kayit %.0f sn | bu dosyayi gonder", now()))
        w("istek kancasi " .. (H.nc and "var" or "YOK") .. " | sahiplik okuma " .. (type(isnetworkowner) == "function" and "var" or "YOK") .. " | izlenen nesne " .. #K.T .. " | izlenen kendi blogun " .. K.nb .. (K.cok and " (sinir, fazlasi izlenmedi)" or ""))
        w("ACIK OLANLAR: " .. (#W.aciklar() > 0 and table.concat(W.aciklar(), ", ") or "hicbiri")); w("KAPALI, BAKILMADI: " .. table.concat(W.kapalilar(), ", ")); liste("AYARLAR (ne zaman acildi / kapandi)", W.ayL, 100)
        w(""); w("======== KISA CEVAP")
        w("  servosuz kontrol goruldu mu: " .. (not W.kul.nesne and "BAKILMADI (nesne takibi kapali)" or (K.enS or 0) > 0 and "EVET (ayni anda en cok " .. K.enS .. " blok, ilk 15'e bakilir)" or (function() for _, s in ipairs(K.kon) do if s:find("SERVOSUZ", 1, true) then return "EVET" end end return "hayir" end)()))
        for _, n in ipairs({"Servo", "Motor"}) do local e = K.env[n]; if e then w(string.format("  %s: basta sahip %s / kullanimda %s, simdi %s / %s, en cok kullanilan %s", n, f(e.a0), f(e.u0), f(e.a), f(e.u), f(e.mx))) end end
        w("  istek olmadan kaybolan blok: " .. (W.kul.istek and (K.nk or 0) or "BAKILMADI (istekler kapali)") .. " | harpun atisi: " .. #K.har .. " | isaret: " .. #K.isr)
        if #W.V.nt > 0 then liste("NOTLARIN", W.V.notlar(), 600) end
        w(""); w("======== ANALIZ"); do local okA, an = pcall(W.X.analiz); if okA then for _, x in ipairs(an) do w("  " .. x) end else w("  analiz hatasi: " .. tostring(an)) end end
        if W.SC.var() then liste("SCRIPT ANALIZI", W.SC.rapor(), 900) end
        w(""); w("======== HANGI ISTEK NE YAPTI")
        local z = {}; for k, v in pairs(K.ozet) do z[#z + 1] = {k, v} end; table.sort(z, function(a, b) return a[2].n > b[2].n end)
        for i = 1, math.min(#z, 60) do local t = {}; for k, v in pairs(z[i][2].c) do t[#t + 1] = v .. " blok " .. k end; table.sort(t); w(string.format("  %s | %d kez | %s%s", z[i][1], z[i][2].n, #t > 0 and table.concat(t, ", ") or "gorunen degisiklik yok", z[i][2].bos > 0 and #t > 0 and " | " .. z[i][2].bos .. " tanesi etkisiz" or "")) end
        liste("KONTROL ZAMAN CIZELGESI (izlenen nesneler)", K.kon, 300)
        liste("KONTROL: BUTUN BLOKLARIN", K.gz, 150)
        for _, t in ipairs(K.T) do liste(string.format("NESNE N%d %s | giden %d, gelen %d, hareket %d", t.no, t.ad, t.n.git, t.n.gel, t.n.har), t.l, 400) end
        local hl = {}; for _, h in ipairs(K.har) do for _, s in ipairs(h.l) do hl[#hl + 1] = s end end
        liste("TUS BAGLANTILARI", W.V.tusSatir(), 100); if W.V.fk then liste("YAPI FARKI (kayit basi -> sonu) " .. tostring(W.V.fs), W.V.fk, 400) end
        liste("HARPUN ATISLARI", W.Z.rapor(), 900); liste("HARPUN (tik kayitlari)", hl, 200)
        liste("ISARETLER", K.isr, 200); liste("KAYIP BLOKLAR", K.kayip, 200); liste("ENVANTER DEGISIMI", K.envL, 250); liste("ISTEK -> SONUC (sirayla)", K.son, 300)
        local cl = {}; for _, c in ipairs(W.clicks) do cl[#cl + 1] = string.format("[%8.3f] #%d %s -> %s%s%s", c.t - W.t0, c.n, c.b, kisa(c.l, 80), c.me and " | sen " .. f(c.me) or "", c.h and " | nokta " .. f(c.h) or "") .. (c.e and " | elde " .. c.e or "") end
        liste("TIKLAMALARIN", cl, 300)
        pcall(WF, "0_RAPOR.txt", table.concat(o, "\n"))
    end
    K.basla = function()
        K.sifirla(); K.enS = nil; K.nk = nil; K.cok = nil; tE = 0; tG = 0; tB = os.clock(); gs = ""; K.girdiAc()
    end
    K.bagAc = function()   -- kendi bloklarini dinle (istek, nesne, blok, harpun acilinca)
        local r = folder(); if not r then return end
        for i, m in ipairs(r:GetChildren()) do if not K.bl[m] then bagla(m) end if i % 200 == 0 then task.wait() end end
        if not W.akt.bag2 then W.akt.bag2 = true
            conn(W.bc, r.ChildAdded, function(m) degis("kondu", m); task.defer(function() if W.on and m.Parent then bagla(m) end end) end)
            conn(W.bc, r.ChildRemoved, function(m) local p = K.bl[m] or m:FindFirstChild("PPart"); degis("silindi", m, p and f(p.Position)); K.bl[m] = nil end)
        end
    end
    K.girdiAc = function()
        conn(W.bc, WS.DescendantAdded, K.yeni)
        conn(W.conns, UIS.InputBegan, function(i, gp)
            if i.KeyCode == Enum.KeyCode.F8 then K.isaret() return end
            if i.KeyCode == Enum.KeyCode.F7 and W.UI and W.UI.notAc then W.UI.notAc() return end
            if i.UserInputType.Name ~= "MouseButton1" and i.UserInputType.Name ~= "Touch" then return end
            if K.seciyor and not gp then
                local o, h = K.sec(mouse.Target); if not o then if h then note(h) end return end
                if W.A.fizik and modelOf(o) and not W.pp and not K.by[o] then W.manual = true; task.spawn(W.setBlock, o) end if K.by[o] then K.cikar(o); note("\u{00C7}\u{0131}kar\u{0131}ld\u{0131}: " .. o.Name) else local t = K.ekle(o); if t then note("N" .. t.no .. " izleniyor: " .. t.ad) end end
            elseif K.harMod and not gp then K.atis("tik (harpun modu)") end
        end)
    end
    K.bitir = function()
        pcall(K.coz)
        for _, r in ipairs(K.RQ) do r.t = math.min(r.t, os.clock() - 4) end   -- bekleyen isteklerin sonucu da yazilsin
        pcall(K.coz); pcall(K.rapor)
        for _, t in ipairs(K.T) do pcall(function() t.kutu:Destroy() end); pcall(function() t.bb:Destroy() end) end
    end
end

-- ---------------------------------------------------------------- v4.5: AYARLAR (A): her sey KAPALI baslar, tek tek acilir; kapali olan calismaz
W.A = {}; W.akt = {}; W.ah = {}; W.kul = {}; W.ayL = {}; W.BAS = {}; W.DUR = {}
W.AL = {
    {"İSTEKLER", {{"istek", "Giden istekler ve cevaplar"}, {"gelen", "Sunucudan gelenler"}, {"actor", "Actor istekleri"}, {"yazma", "Hangi script neyi yazıyor"}}},
    {"NESNE VE HAREKET", {{"nesne", "Nesne takibi ve kontrol"}, {"fizik", "Fizik ve ölçüm (araç, robot)"}, {"harpun", "Harpun atışları"}, {"envanter", "Envanter değişimi"}}},
    {"YAPI", {{"blok", "Blok kondu / silindi"}, {"yapi", "Yapı verisi (baş ve son)"}, {"tus", "Tuş bağlantıları"}, {"alet", "Alet kullanımı"}}},
    {"SEN", {{"girdi", "Tuş ve tıklamalar"}, {"karakter", "Konum, hız, durum"}, {"vucut", "Vücut kaydı (Zaman)"}, {"temas", "Değdiğin şeyler"}, {"can", "Can değişimi"}, {"isinlanma", "Işınlanma"}, {"animasyon", "Animasyon"}, {"prompt", "E ile kullanma"}}},
    {"OYUN", {{"trafik", "FPS, ping, trafik"}, {"takilma", "Takılma"}, {"pencere", "Açılan pencere"}, {"ses", "Ses"}, {"hata", "Konsol hatası, atılma"}, {"liste", "Oyun listesi, güncelleme"}, {"uyari", "Ekran uyarısı"}}},
}
-- SCRIPT ozellikleri: HEPSINI AC, hazir secim ve "son sectigim" bunlara dokunmaz; sadece elle acilir
W.AS = {{"s_net", "İnternet"}, {"s_nesne", "Nesneler"}, {"s_kare", "Her kare"}, {"s_dosya", "Dosyalar"}, {"s_komut", "Executor komutları"}, {"s_fark", "Açılış farkı"}, {"s_ozet", "Özet"}}
W.AN = {}; W.AE = {}   -- ad, elle
for _, g in ipairs(W.AL) do for _, e in ipairs(g[2]) do W.AN[e[1]] = e[2] end end
for _, e in ipairs(W.AS) do W.AN[e[1]] = "Script: " .. e[2]; W.AE[e[1]] = true end
W.HAZIR = {
    {"ROBOT", {"istek", "gelen", "nesne", "fizik", "blok", "envanter", "karakter", "girdi", "trafik", "takilma", "hata"}},
    {"HARPUN", {"istek", "gelen", "nesne", "harpun", "tus", "girdi", "karakter"}},
    {"YAPI", {"istek", "blok", "yapi", "tus", "envanter", "alet", "girdi", "hata"}},
}
local function ayYaz(k, v) local t = os.clock() - W.t0; W.ayL[#W.ayL + 1] = string.format("[%8.3f] %s %s", t, W.AN[k] or k, v and "ACILDI" or "KAPANDI"); add("AYAR | " .. (W.AN[k] or k) .. (v and " ACILDI" or " KAPANDI")) end
W.baslat = function(k)   -- kayit acikken bir ozelligi calistir
    if W.akt[k] then return end
    W.akt[k] = true; W.kul[k] = true; W.ah[k] = nil; ayYaz(k, true)
    if W.BAS[k] then local ok, e = pcall(W.BAS[k], k); if not ok then W.ah[k] = tostring(e); add("AYAR HATASI | " .. k .. " | " .. tostring(e)) end end
end
W.durdur = function(k)
    if not W.akt[k] then return end
    W.akt[k] = nil; if W.DUR[k] then pcall(W.DUR[k], k) end
    ayYaz(k, false)
end
W.cevir = function(k, v)   -- v yoksa tersine cevirir
    if v == nil then v = not W.A[k] end
    if (W.A[k] or false) == v then return end
    W.A[k] = v or nil
    if not v then W.ah[k] = nil; W.durdur(k) elseif W.on then W.baslat(k) else W.start() end
end
W.toplu = function(l, ac)   -- l: anahtarlar; ac: sadece bunlar acik kalsin (elle acilanlara dokunmaz)
    local s = {}; for _, k in ipairs(l) do if not W.AE[k] then s[k] = true end end
    for k in pairs(W.AN) do if not W.AE[k] and W.A[k] and not s[k] and not ac then W.A[k] = nil; W.ah[k] = nil; W.durdur(k) end end
    local yeni = {}; for k in pairs(s) do if not W.A[k] then W.A[k] = true; yeni[#yeni + 1] = k end end
    table.sort(yeni)
    if #yeni == 0 then return end
    if W.on then for _, k in ipairs(yeni) do W.baslat(k) end else W.start() end
end
W.hepsiKapat = function() for k in pairs(W.AN) do if W.A[k] then W.cevir(k, false) end end end
W.hepsi = function() local l = {}; for _, g in ipairs(W.AL) do for _, e in ipairs(g[2]) do l[#l + 1] = e[1] end end W.toplu(l, true) end
-- durum: 0 kapali, 1 kaydediyor, 2 acik ama calismiyor (sebep), 3 secili ama kayit durdu
local HE = {nesne = "kerr", karakter = "yerr", vucut = "yerr", temas = "yerr", harpun = "zerr", tus = "verr", fizik = "perr"}
W.hal = function(k)
    if not W.A[k] then return 0 end
    if not W.on then return 3 end
    if W.ah[k] then return 2, W.ah[k] end
    if HE[k] and W[HE[k]] then return 2, "içinde hata oldu, rapora yazıldı" end
    if k == "istek" or k == "yazma" or k == "s_net" then if H.kapali then return 2, "sigorta attı: " .. tostring(H.neden) end end
    if k == "istek" and W.akt.istek and (not H.nc or W.okN == false) then return 2, "executor istekleri yakalatmıyor" end
    if k == "yazma" and W.akt.yazma and not H.ni then return 2, "executor yazmaları yakalatmıyor" end
    if k == "actor" and W.akt.actor and W.Y and (W.Y.actD or ""):find("^%d") == nil then return 2, W.Y.actD or "çalışmadı" end
    if W.SC and W.SC.hata[k] then return 2, W.SC.hata[k] end
    return 1
end
W.kapalilar = function() local o = {}; for _, g in ipairs(W.AL) do for _, e in ipairs(g[2]) do if not W.kul[e[1]] and e[1] ~= "uyari" then o[#o + 1] = e[2] end end end return o end
W.aciklar = function() local o = {}; for _, g in ipairs(W.AL) do for _, e in ipairs(g[2]) do if W.kul[e[1]] then o[#o + 1] = e[2] end end end for _, e in ipairs(W.AS) do if W.kul[e[1]] then o[#o + 1] = "Script: " .. e[2] end end return o end
-- ---------------------------------------------------------------- v5: CANLI AKIS, EKSTRA IZLEME, ALET, ANALIZ (X) - sadece okur
local X = {}; W.X = X
do
    local K = W.K
    local function now() return os.clock() - W.t0 end
    local function kisa(s, n) s = tostring(s); return #s > n and s:sub(1, n) .. "..." or s end
    X.ac = W.A   -- butun ac / kapa ayarlari tek yerde
    X.sifirla = function() X.A = {}; X.n = 0; X.say = {}; X.bek = {}; X.alet = {}; X.aletL = {}; X.ist = {}; X.sira = {}; X.fps = {}; X.dus = {}; X.gor = setmetatable({}, {__mode = "k"}); X.izl = setmetatable({}, {__mode = "k"}); X.dup = {}; X.cev = {} end
    X.sifirla()
    -- canli akis: {t, tur, ad, kisa yazi, tam yazi (istendiginde hesaplanir)}
    X.ekle = function(tur, ad, yazi, tam)
        if not W.on then return end
        X.n = X.n + 1; X.say[tur] = (X.say[tur] or 0) + 1
        local a = X.A; a[#a + 1] = {t = now(), tur = tur, ad = ad, s = yazi, tam = tam, no = X.n}
        if W.Y then pcall(W.Y.olay, tur, ad, yazi) end
        if #a > 4000 then local b = {}; for i = 1001, #a do b[#b + 1] = a[i] end X.A = b end
    end
    local function seyrek(k, ara) local n = os.clock(); if n - (X.bek[k] or -99) < ara then return false end X.bek[k] = n return true end
    local function olay(tur, ad, s) X.ekle(tur, ad, s); add(tur .. " | " .. ad .. " | " .. s) end
    local function tamYaz(a) return function() local o = FULL; FULL = true; local ok, s = pcall(function() local t = {}; for i = 1, a.n do t[i] = "[" .. i .. "] " .. f(a[i]) end return #t > 0 and table.concat(t, "\n") or "(bos)" end); FULL = o; return ok and s or "?" end end
    local function kisaYaz(a) local o = FULL; FULL = false; local ok, s = pcall(args, a); FULL = o; return ok and kisa(s, 160) or "?" end
    -- ===== istekler =====
    local function tip(v) local t = typeof(v); if t == "Instance" then return v.ClassName end if t == "string" then return '"' .. v:sub(1, 30) .. '"' end return t end
    X.git = function(e, tool, a1, who)
        local ad = tool .. (a1 ~= "" and ' "' .. a1 .. '"' or "")
        local y = tamYaz(e.a)
        X.ekle("GİDEN", ad, string.format("#%d %s | %s", e.id, who, kisaYaz(e.a)), function() return "GİDEN İSTEK #" .. e.id .. " | " .. path(e.o) .. ":" .. tostring(e.m) .. " | gönderen: " .. who .. (e.src ~= "" and " | satır " .. e.src or "") .. "\nboyut (tahmini): " .. W.Y.bb(e.bt or 0) .. (e.zn and e.zn ~= "" and "\nçağıran: " .. e.zn or "") .. "\n" .. y() .. (e.kr and e.kr.cv and "\nCEVAP (" .. string.format("%.0f ms", ((e.kr.te or e.t) - e.t) * 1000) .. "): " .. e.kr.cv or "") end)
        local k = ad .. " (" .. who .. ")"
        local r = X.ist[k]; if not r then r = {ad = ad, who = who, n = 0, t0 = e.t, arg = {}, ms = 0, nr = 0, mx = 0, red = 0, hiz = 0, o = e.o}; X.ist[k] = r end
        r.n = r.n + 1; r.t1 = e.t; r.son = e
        local sn = math.floor(e.t); if r.sn ~= sn then r.sn = sn; r.sc = 0 end r.sc = r.sc + 1; r.hiz = math.max(r.hiz, r.sc)
        if r.n <= 400 then for i = 1, math.min(e.a.n, 10) do   -- hangi bilgi hep ayni, hangisi degisiyor
            local g = r.arg[i]; if not g then g = {d = {}, n = 0, tp = {}}; r.arg[i] = g end
            g.tp[typeof(e.a[i])] = true
            if g.n < 40 then local s = kisa(f(e.a[i]), 60); if not g.d[s] then g.d[s] = true; g.n = g.n + 1 end end
        end end
        local s = X.sira; if s[#s] ~= ad then s[#s + 1] = ad; if #s > 3000 then table.remove(s, 1) end end   -- art arda ayni istek tek sayilir
        e.xr = r
        W.Y.git(e, r)
    end
    X.cvp = function(q, e)
        local r = q.xr; if not r then return end
        local ms = (e.t - q.t) * 1000
        r.ms = r.ms + ms; r.nr = r.nr + 1; r.mx = math.max(r.mx, ms)
        if e.a[1] == false then r.red = r.red + 1 end
        X.ekle("CEVAP", r.ad, string.format("#%d %.0f ms | %s", q.id, ms, e.a.n == 0 and "(boş)" or kisaYaz(e.a)), tamYaz(e.a))
    end
    X.gel = function(r, a)
        local nm = r.Name
        X.say["GELEN " .. nm] = (X.say["GELEN " .. nm] or 0) + 1
        local boy = W.Y.gel(r, a)
        local sn = math.floor(os.clock()); local b = X.cev[nm]; if not b or b[1] ~= sn then b = {sn, 0}; X.cev[nm] = b end
        b[2] = b[2] + 1; if b[2] > 15 then X.say.GELEN = (X.say.GELEN or 0) + 1 return end   -- saniyede 15'ten fazlasi sadece sayilir
        local c = {n = a.n}; for i = 1, a.n do c[i] = a[i] end
        X.ekle("GELEN", nm, kisaYaz(c), function() return "SUNUCUDAN GELEN | " .. path(r) .. "\nboyut (tahmini): " .. W.Y.bb(boy) .. "\n" .. tamYaz(c)() end)
    end
    -- butun uzak olaylar (ReplicatedStorage disindakiler de): sonradan eklenen de dinlenir
    X.dinle = function(r, C)
        if not W.A.gelen or X.izl[r] or not (r:IsA("RemoteEvent") or r.ClassName == "UnreliableRemoteEvent") or r:IsDescendantOf(RepS) then return end
        X.izl[r] = true
        conn(C, r.OnClientEvent, function(...) if W.on and W.A.gelen and not private(r.Name) then local a = table.pack(...); pcall(X.gel, r, a); pcall(K.gel, r.Name, a); W.inc[r.Name] = (W.inc[r.Name] or 0) + 1 end end)
    end
    -- ===== alet =====
    local function aletBak(t, yer)
        if not t:IsA("Tool") then return end
        local e = X.alet[t.Name]
        if not e then
            local u = {}; for _, o in ipairs(t:GetDescendants()) do if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") or o:IsA("LuaSourceContainer") then u[#u + 1] = o.ClassName .. " " .. o.Name end end
            e = {n = 0, sure = 0, ic = u, ilk = now()}; X.alet[t.Name] = e
        end
        return e
    end
    -- ===== ekstra izlemeler =====
    X.dinleAc = function()
        local C = W.conns
        for _, k in ipairs({WS, LP, game:GetService("Lighting")}) do pcall(function() for i, r in ipairs(k:GetDescendants()) do X.dinle(r, C) if i % 4000 == 0 then task.wait() end end end) end
    end
    X.basla = function()
        X.sifirla()
        local C = W.conns
        conn(C, WS.DescendantAdded, function(o)
            if not W.on then return end
            pcall(X.dinle, o, C)
            if X.ac.ses and o.ClassName == "Sound" and seyrek("ses" .. o.Name, 1) then task.defer(function() local yr = nameOf(o.Parent); if not yr:find("baska oyuncu", 1, true) then olay("SES", o.Name, tostring(read(o, "SoundId")) .. " @ " .. yr) end end) end
        end)
        conn(C, LP.DescendantAdded, function(o) pcall(X.dinle, o, C) end)
        -- aletler
        local bp = LP:FindFirstChild("Backpack")
        local function kar(ch)
            if not ch then return end
            for _, t in ipairs(ch:GetChildren()) do pcall(aletBak, t) end
            conn(C, ch.ChildAdded, function(t) if W.on and W.A.alet and t:IsA("Tool") then local e = aletBak(t); e.n = e.n + 1; e.t = os.clock(); X.ekle("ALET", t.Name, "ele alındı"); if #X.aletL < 2000 then X.aletL[#X.aletL + 1] = {now(), t.Name, "ele alındı"} end end end)
            conn(C, ch.ChildRemoved, function(t) if W.on and W.A.alet and t:IsA("Tool") then local e = aletBak(t); local s = e.t and os.clock() - e.t or 0; e.sure = e.sure + s; e.t = nil; X.ekle("ALET", t.Name, string.format("bırakıldı (%.2f sn elde kaldı)", s)); if #X.aletL < 2000 then X.aletL[#X.aletL + 1] = {now(), t.Name, string.format("bırakıldı, %.2f sn", s)} end end end)
            local hu = ch:FindFirstChildOfClass("Humanoid")
            if hu then
                conn(C, hu.AnimationPlayed, function(t) if W.on and X.ac.animasyon then local id = tostring(read(t.Animation or t, "AnimationId") or "?"):match("%d+") or "?"; if seyrek("an" .. id, 2) then olay("ANİMASYON", tostring(t.Name), "id " .. id) end end end)
                local son = hu.Health
                conn(C, hu.HealthChanged, function(h) if W.on and X.ac.can and son and math.abs(h - son) >= 1 then olay("CAN", "sen", string.format("%.0f -> %.0f", son, h)) end son = h end)
            end
        end
        if bp then for _, t in ipairs(bp:GetChildren()) do pcall(aletBak, t) end; conn(C, bp.ChildAdded, function(t) if W.on and W.A.alet and t:IsA("Tool") and not X.alet[t.Name] then pcall(aletBak, t); olay("ALET", t.Name, "çantaya YENİ alet geldi") end end) end
        task.spawn(kar, LP.Character); conn(C, LP.CharacterAdded, function(ch) task.wait(0.5); kar(ch) end)
        -- acilan pencereler
        local pg = LP:FindFirstChildOfClass("PlayerGui")
        if pg then
            local function gui(g)
                if not g:IsA("LayerCollector") then return end
                pcall(function() conn(C, g:GetPropertyChangedSignal("Enabled"), function() if W.on and X.ac.pencere and seyrek("g" .. g.Name, 0.3) then olay("PENCERE", g.Name, g.Enabled and "açıldı" or "kapandı") end end) end)
                for _, c in ipairs(g:GetChildren()) do if c:IsA("GuiObject") then pcall(function() conn(C, c:GetPropertyChangedSignal("Visible"), function() if W.on and X.ac.pencere and seyrek("g" .. g.Name .. c.Name, 0.3) then olay("PENCERE", g.Name .. "." .. c.Name, c.Visible and "göründü" or "gizlendi") end end) end) end end
            end
            for _, g in ipairs(pg:GetChildren()) do pcall(gui, g) end
            conn(C, pg.ChildAdded, function(g) if W.on then pcall(gui, g); if X.ac.pencere then olay("PENCERE", g.Name, "yeni pencere") end end end)
        end
        pcall(function() conn(C, game:GetService("LogService").MessageOut, function(s, ty) if W.on and H.set and not H.kapali and s:find("is not a valid member of", 1, true) and (s:find("RemoteFunction", 1, true) or s:find("RemoteEvent", 1, true)) then W.sigorta("oyun hatası: " .. kisa(s, 120)) end if W.on and X.ac.hata and (ty.Name == "MessageError" or ty.Name == "MessageWarning") and seyrek("log" .. s:sub(1, 40), 2) then olay(ty.Name == "MessageError" and "HATA" or "UYARI", "konsol", kisa(s, 200)) end end) end)
        pcall(function() conn(C, game:GetService("GuiService").ErrorMessageChanged, function(s) if W.on and X.ac.hata and s and s ~= "" then olay("ATILMA", "oyun mesajı", kisa(s, 200)); pcall(K.rapor) end end) end)
        pcall(function() conn(C, game:GetService("ProximityPromptService").PromptTriggered, function(p, pl) if W.on and X.ac.prompt and pl == LP then olay("KULLANMA", p.Name, nameOf(p.Parent)) end end) end)
        -- blok konma / silinme canli akista
        local r = folder()
        if r then
            conn(C, r.ChildAdded, function(m) if W.on and X.ac.blok then local d = X.dup; d[#d + 1] = {os.clock(), m.Name}; if #d > 20000 then table.remove(d, 1) end; if X.ac.blok and seyrek("b+" .. m.Name, 0.1) then task.defer(function() local p = m:FindFirstChild("PPart"); X.ekle("BLOK", m.Name, "kondu" .. (p and " | " .. f(p.Position) .. " | sabit " .. tostring(p.Anchored) or "")) end) end end end)
            conn(C, r.ChildRemoved, function(m) if W.on and X.ac.blok and seyrek("b-" .. m.Name, 0.1) then X.ekle("BLOK", m.Name, "silindi") end end)
        end
    end
    -- her kare: isinlanma, takilma
    local lp
    X.kare = function(dt)
        local me = hrp()
        if me then local p = me.Position; if lp and X.ac.isinlanma and (p - lp).Magnitude > 60 + me.AssemblyLinearVelocity.Magnitude * dt * 3 then olay("IŞINLANMA", "sen", f(lp) .. " -> " .. f(p) .. string.format(" (%.0f stud)", (p - lp).Magnitude)) end lp = p else lp = nil end
        if dt > 0.25 and X.ac.takilma then
            local n, tk = 0, {}
            for i = #K.RQ, math.max(1, #K.RQ - 200), -1 do local q = K.RQ[i]; if os.clock() - q.t < dt + 1 then n = n + 1; tk[q.tool] = (tk[q.tool] or 0) + 1 end end
            local b, bn; for k, v in pairs(tk) do if not bn or v > bn then b, bn = k, v end end
            X.dus[#X.dus + 1] = {now(), dt, n, b}
            X.ekle("TAKILMA", string.format("%.0f ms", dt * 1000), (n > 0 and string.format("son 1 sn'de %d istek, en çok %s (%d)", n, b, bn) or "istek yoktu") .. (W.A.trafik and W.Y.san and string.format(" | ping %.0f ms, bellek %.0f MB, %d nesne, fizik %.1f KB/sn", W.Y.san.pg, W.Y.san.mem, W.Y.san.ic, W.Y.san.ps) or ""))
        end
    end
    -- ===== ANALIZ =====
    local function sirali(t, fn) local l = {}; for k, v in pairs(t) do l[#l + 1] = {k, v} end table.sort(l, fn) return l end
    X.analiz = function()
        local o = {}
        local function b(s) o[#o + 1] = ""; o[#o + 1] = "■ " .. s end
        local function w(s) o[#o + 1] = "  " .. s end
        local sure = math.max(1, now())
        -- ozet
        local tg, tm, tr = 0, 0, 0
        for _, r in pairs(X.ist) do tg = tg + r.n; tr = tr + r.red end
        b("GENEL"); w(string.format("%.0f sn kayıt | %d giden istek (%.1f/sn) | %d gelen | %d cevap 'false' (sunucu reddetti)", sure, tg, tg / sure, X.say.GELEN or 0, tr))
        -- sorunlar
        b("DİKKAT ÇEKENLER"); local n0 = #o
        for _, x in ipairs(sirali(X.ist, function(p, q) return p[2].n > q[2].n end)) do local r = x[2]
            if r.nr >= 3 and r.red / r.nr > 0.2 then w(string.format("%s: cevapların %%%.0f'i red (%d/%d)", r.ad, r.red / r.nr * 100, r.red, r.nr)) end
            if r.nr >= 3 and r.ms / r.nr > 600 then w(string.format("%s: sunucu yavaş cevap veriyor, ortalama %.0f ms", r.ad, r.ms / r.nr)) end
            if r.hiz > 60 then w(string.format("%s: bir saniyede %d istek gitti (çok sık)", r.ad, r.hiz)) end
        end
        for k, z in pairs(K.ozet) do if z.n >= 5 and z.bos / z.n > 0.5 and not k:find("Queue", 1, true) then w(string.format("%s: %d isteğin %d'i görünen bir şey değiştirmedi", k, z.n, z.bos)) end end
        if (K.nk or 0) > 0 then w((K.nk or 0) .. " blok silme isteği olmadan kayboldu (düşmüş ya da sunucu silmiş)") end
        local dt, di = 0, 0; for _, d in ipairs(X.dus) do dt = dt + 1; if d[3] > 20 then di = di + 1 end end
        if dt > 0 then w(string.format("%d takılma oldu, %d tanesinde o sırada çok istek vardı", dt, di)) end
        if #o == n0 then w("sorun görünmüyor") end
        -- kontrol
        b("KONTROL (SAHİPLİK)")
        local g1, s1, g2, s2, gt = 0, 0, 0, 0, 0
        for _, s in ipairs(K.kon) do
            if s:find("KONTROL SENDE", 1, true) then local x = tonumber(s:match("acildiktan ([%d%.]+) sn")); local sv = s:find("SERVOSUZ", 1, true); if sv then g1 = g1 + 1; s1 = s1 + (x or 0) else g2 = g2 + 1; s2 = s2 + (x or 0) end
            elseif s:find("KONTROL GITTI", 1, true) then gt = gt + 1 end
        end
        if g1 + g2 == 0 then w("izlenen nesnelerde kontrol sana hiç geçmedi") end
        if g1 > 0 then w(string.format("SERVOSUZ %d kez geldi, ortalama %.2f sn'de", g1, s1 / g1)) end
        if g2 > 0 then w(string.format("servolu %d kez geldi, ortalama %.2f sn'de", g2, s2 / g2)) end
        if gt > 0 then w("kontrol " .. gt .. " kez sunucuya geri gitti") end
        if (K.enS or 0) > 0 then w("bütün bloklarında: aynı anda en çok " .. K.enS .. " blok servosuz kontroldeydi (ilk 15'e bakılır)") end
        -- siralama kalibi
        b("İSTEK SIRASI (tekrar eden kalıp)"); n0 = #o
        for _, u in ipairs({6, 5, 4, 3, 2}) do
            local t = {}; for i = 1, #X.sira - u + 1 do local g, tek = {}, true; for q = i, i + u - 1 do if g[X.sira[q]] then tek = false break end g[X.sira[q]] = true end; if tek then local k = table.concat(X.sira, "  →  ", i, i + u - 1); t[k] = (t[k] or 0) + 1 end end
            local l = sirali(t, function(p, q) return p[2] > q[2] end)
            if l[1] and l[1][2] >= 3 then w(l[1][2] .. " kez: " .. l[1][1]) break end
        end
        if #o == n0 then w("en az 3 kez tekrar eden sıra yok") end
        -- istek bilgileri
        b("HANGİ BİLGİ SABİT, HANGİSİ DEĞİŞİYOR")
        local l = sirali(X.ist, function(p, q) return p[2].n > q[2].n end); local c = 0
        for _, x in ipairs(l) do local r = x[2]; if r.n >= 3 and c < 12 then c = c + 1
            local t = {}; for i, g in pairs(r.arg) do local ty = {}; for k in pairs(g.tp) do ty[#ty + 1] = k end; t[#t + 1] = {i, string.format("[%d] %s %s", i, table.concat(ty, "/"), g.n == 1 and "hep aynı: " .. kisa(next(g.d), 40) or "değişiyor (" .. (g.n >= 40 and "40+" or g.n) .. " çeşit)")} end
            table.sort(t, function(p, q) return p[1] < q[1] end); for i, v in ipairs(t) do t[i] = v[2] end
            w(r.ad .. " (" .. r.who .. ", " .. r.n .. " kez): " .. (#t > 0 and table.concat(t, ", ") or "bilgi göndermiyor"))
        end end
        if c == 0 then w("yeterli istek yok") end
        -- harpun
        if #K.har > 0 then b("HARPUN (" .. #K.har .. " atış)")
            local t = {}; for _, h in ipairs(K.har) do local g = {}; for _, s in ipairs(h.l) do local k = s:match("OLUSTU (%w+)") or s:match("ISTEK #%d+ (.+)$") or s:match("istek #%d+ (.+)$") or s:find("HAREKET ETTI", 1, true) and "blok hareket etti"; if k and not g[k] then g[k] = true; t[k] = (t[k] or 0) + 1 end end end
            local z = sirali(t, function(p, q) return p[2] > q[2] end); for i = 1, math.min(8, #z) do w(string.format("atışların %%%.0f'inde: %s", z[i][2] / #K.har * 100, z[i][1])) end
            if #z == 0 then w("atıştan sonra istek ya da ip görülmedi; harpun sunucuda çalışıyor olabilir") end
        end
        -- blok hizi
        if #X.dup > 0 then b("BLOK HIZI")
            local sn, ad = {}, {}; for _, d in ipairs(X.dup) do local s = math.floor(d[1]); sn[s] = (sn[s] or 0) + 1; ad[d[2]] = (ad[d[2]] or 0) + 1 end
            local mx, n = 0, 0; for _, v in pairs(sn) do mx = math.max(mx, v); n = n + 1 end
            local z = sirali(ad, function(p, q) return p[2] > q[2] end); local t = {}; for i = 1, math.min(5, #z) do t[i] = z[i][2] .. " " .. z[i][1] end
            w(string.format("%d blok geldi, çalışırken ortalama %.1f/sn, en hızlı %d/sn | %s", #X.dup, #X.dup / math.max(1, n), mx, table.concat(t, ", ")))
        end
        local sv = K.env.Servo; if sv then b("SERVO"); w(string.format("sahip %s, şimdi kullanımda %s, en çok %s aynı anda", f(sv.a), f(sv.u), f(sv.mx))) end
        -- aletler
        local al = sirali(X.alet, function(p, q) return p[2].sure > q[2].sure end); local t = {}; for _, x in ipairs(al) do if x[2].n > 0 then t[#t + 1] = string.format("%s %d kez (%.1f sn)", x[1], x[2].n, x[2].sure) end end
        if #t > 0 then b("ALET KULLANIMI"); w(table.concat(t, ", ")) end
        local ok, e = pcall(W.Y.analiz, o); if not ok then o[#o + 1] = "analiz eki hatasi: " .. tostring(e) end
        -- kapali ayarlarin bolumu yazilmaz: "yok" demek yanlis olurdu, hic bakilmadi
        local GER = {{"DİKKAT", "istek"}, {"KONTROL (SAH", "nesne"}, {"İSTEK SIRASI", "istek"}, {"HANGİ BİLGİ", "istek"}, {"TRAFİK", "istek", "trafik", "gelen"}, {"İSTEĞİ KİM", "istek", "actor"}, {"KARAKTERİN", "karakter"}, {"TEMAS", "temas"}, {"SEBEP", "girdi", "temas"}, {"ALET", "alet"}, {"SERVO", "envanter"}}
        local z, at = {}, false
        for _, s in ipairs(o) do
            if s:sub(1, 3) == "■" then
                at = false; for _, g in ipairs(GER) do if s:sub(5, 4 + #g[1]) == g[1] then at = true; for i = 2, #g do if W.kul[g[i]] then at = false end end end end
                if at and z[#z] == "" then z[#z] = nil end
            end
            if not at then z[#z + 1] = s end
        end
        local ka = W.kapalilar(); if #ka > 0 then z[#z + 1] = ""; z[#z + 1] = "■ KAPALIYDI, BAKILMADI"; z[#z + 1] = "  " .. table.concat(ka, ", ") end
        return z
    end
end

-- ---------------------------------------------------------------- v6: KARAKTER, TEMAS, VUCUT KAYDI, TRAFIK, KONTROL HARITASI, ACTOR, KIYAS, OYUN LISTESI (Y) - sadece okur
local Y = {}; W.Y = Y
do
    local K, X = W.K, W.X
    local HS = game:GetService("HttpService")
    local function now() return os.clock() - W.t0 end
    local function kisa(s, n) s = tostring(s); return #s > n and s:sub(1, n) .. "..." or s end
    local function sirali(t, fn) local l = {}; for k, v in pairs(t) do l[#l + 1] = {k, v} end table.sort(l, fn) return l end
    Y.ac = W.A; Y.grup = true
    Y.sifirla = function()
        Y.C = {"sn;x;y;z;hiz;yatay hiz;dusey hiz;bakis x;bakis z;yerden yukseklik;altinda;durum;can;yurume hizi;ziplama;koltuk;gaz;direksiyon;fare neyde;tuslar;alet"}
        Y.G = {"sn;fps;istek giden KB/sn;istek gelen KB/sn;fizik giden KB/sn;fizik gelen KB/sn;ping ms;bellek MB;nesne sayisi"}
        Y.V = {"sn;parca;x;y;z;hiz;carpisma"}
        Y.K = {}; Y.ol = {}; Y.tm = setmetatable({}, {__mode = "k"}); Y.tl = {}; Y.bk = {}; Y.uy = {}; Y.ub = {}; Y.st = {}; Y.yol = 0; Y.mh = 0; Y.my = 0; Y.ag = {n = 0, fps = 0, mf = 1e9, ds = 0, dr = 0, ps = 0, pr = 0, pg = 0, mps = 0, mds = 0}
        Y.ge = {}; Y.izl = setmetatable({}, {__mode = "k"}); Y.tk = {}; Y.son = {}; Y.bs = {}; Y.nr = 0; Y.ngt = 0; Y.nkn = 0; Y.canli = {}; Y.tt = 0; Y.ta = 0; Y.tv = 0; Y.tcs = 0; Y.fr = 0
    end
    -- ===== BAYT HESABI (tahmini) | kurallar: RemotePacketSizeCounter, Copyright (c) 2023 PysephRBX, MIT License =====
    local SB = {["nil"] = 0, EnumItem = 4, boolean = 1, number = 8, UDim = 8, UDim2 = 16, Ray = 24, Faces = 6, Axes = 6, BrickColor = 4, Color3 = 12, Vector2 = 8, Vector3 = 12, Instance = 4, Vector2int16 = 4, Vector3int16 = 6, NumberRange = 8, Rect = 16, PhysicalProperties = 20, DateTime = 8}
    local function vlq(n) return math.max(1, math.ceil(math.log(n + 1, 128))) end
    local function duz(v) for _, a in ipairs({v.RightVector, v.UpVector, v.LookVector}) do for _, x in ipairs({a.X, a.Y, a.Z}) do local q = math.abs(x); if q > 1e-4 and math.abs(q - 1) > 1e-4 then return false end end end return true end
    local function bozuk(x) return x ~= x or x == math.huge or x == -math.huge end
    Y.bayt = function(v, s, d)   -- s: durum {bz = bozuk sayi var, k = gorulen tablolar, n}
        s = s or {k = {}, n = 0}; d = d or 0; s.n = s.n + 1
        local t = typeof(v)
        if t == "number" then if bozuk(v) then s.bz = true end
        elseif t == "Vector3" then if bozuk(v.X + v.Y + v.Z) then s.bz = true end
        elseif t == "CFrame" then local p = v.Position; if bozuk(p.X + p.Y + p.Z) then s.bz = true end; return (duz(v) and 13 or 19) + 1 end
        if SB[t] then return SB[t] + 1 end
        if t == "string" then return vlq(#v) + #v + 1 end
        if t == "buffer" then local n = buffer.len(v); return vlq(n) + n + 1 end
        if t == "table" then
            if s.k[v] or d > 8 or s.n > 20000 then return 1 end
            s.k[v] = true
            local n, top, dizi = 1, 0, v[1] ~= nil
            for k, x in pairs(v) do n = n + 1; if not dizi then top = top + Y.bayt(k, s, d + 1) end; top = top + Y.bayt(x, s, d + 1) end
            return vlq(n) + top + 1
        end
        if t == "NumberSequence" or t == "ColorSequence" then local ok, n = pcall(function() return #v.Keypoints end); return 5 + (ok and n or 2) * (t == "NumberSequence" and 12 or 16) end
        return 5
    end
    Y.paket = function(a, giden, fn)   -- toplam, tek tek, bozuk sayi
        local s, top, l = {k = {}, n = 0}, 9 + (fn and 2 or 0) + (giden and 5 or 0), {}
        for i = 1, a.n do local b = Y.bayt(a[i], s); l[i] = b; top = top + b end
        return top, l, s.bz
    end
    local function bb(n) return n >= 1048576 and string.format("%.2f MB", n / 1048576) or n >= 1024 and string.format("%.1f KB", n / 1024) or string.format("%.0f B", n) end
    Y.bb = bb
    -- ===== UYARI =====
    Y.uyar = function(k, s)
        local n = os.clock(); if n - (Y.ub[k] or -99) < 8 then return end Y.ub[k] = n
        if #Y.uy < 1000 then Y.uy[#Y.uy + 1] = {now(), s} end
        X.ekle("DİKKAT", k, s); add("DIKKAT | " .. s)
        if Y.ac.uyari and n - (Y.un or -99) > 3 then Y.un = n; note(s) end
        return true
    end
    -- ===== ISTEK: boyut, pay, cagiran, bozuk sayi =====
    Y.git = function(e, r)   -- r: istegin ozeti (X.ist)
        local cn = read(e.o, "ClassName") or ""
        local top, l, bz = Y.paket(e.a, true, e.m == "InvokeServer" or e.m == "invokeServer")
        e.bt = top; e.bl = l
        r.bt = (r.bt or 0) + top; r.mb = math.max(r.mb or 0, top)
        if e.zn and e.zn ~= "" then r.cag = r.cag or {}; if r.cag[e.zn] or (r.nc or 0) < 12 then if not r.cag[e.zn] then r.nc = (r.nc or 0) + 1 end r.cag[e.zn] = (r.cag[e.zn] or 0) + 1 end end
        if e.via == "actor" then r.act = true end
        if bz then r.bz = (r.bz or 0) + 1; Y.uyar("bozuk " .. r.ad, r.ad .. ": istekte bozuk sayı var (nan / sonsuz)") end
        if top > 4096 then r.by = (r.by or 0) + 1; Y.uyar("buyuk " .. r.ad, r.ad .. ": çok büyük istek, " .. bb(top)) end
        if cn == "UnreliableRemoteEvent" and top > 900 then Y.uyar("sinir " .. r.ad, r.ad .. ": " .. bb(top) .. ", bu tür istek 1000 baytı geçince kaybolur") end
        if r.hiz == 61 then Y.uyar("sik " .. r.ad, r.ad .. ": saniyede 60'tan fazla istek gidiyor") end
    end
    Y.gel = function(r, a)
        local top = Y.paket(a, false, false); local g = Y.ge[r.Name]; if not g then g = {n = 0, b = 0, m = 0}; Y.ge[r.Name] = g end
        g.n = g.n + 1; g.b = g.b + top; g.m = math.max(g.m, top); return top
    end
    -- ===== ACTOR: ayri calisan scriptlerin istekleri (executor destekliyorsa) =====
    -- bu yazi actor'un icinde calisir: sadece okur, istegi aynen gecirir
    Y.AKOD = [==[
local id = ...
local kanal = get_comm_channel(id)
if not kanal then return end
local acik, kuy = true, {}
local ates = kanal.Fire
kanal.Event:Connect(function(k) if k == "dur" then acik = false; kuy = {} elseif k == "basla" then acik = true end end)
local M = {FireServer = 1, InvokeServer = 2, fireServer = 1, invokeServer = 2}
local gm, chk = getnamecallmethod, checkcaller or function() return nil end
local cc = newcclosure or function(x) return x end
local no = 0
local function kop(v, d)
    local t = type(v)
    if t == "function" or t == "thread" then return "(" .. t .. ")" end
    if t ~= "table" then return v end
    if d > 6 then return "{..}" end
    local r, n = {}, 0
    for k, x in next, v do n = n + 1; if n > 300 then break end r[k] = kop(x, d + 1) end
    return r
end
local function paketle(...)
    local n, l = select("#", ...), {}
    for i = 1, n do local v = (select(i, ...)); if v ~= nil then l[#l + 1] = {i, kop(v, 1)} end end
    return n, l
end
local function koy(self, m, ...)
    if #kuy > 2000 then return end
    no = no + 1
    local n, l = paketle(...)
    local p = {no = no, t = os.clock(), o = self, m = m, n = n, l = l, c = chk()}
    kuy[#kuy + 1] = p
    return p
end
local function bit(p, ...)
    if p then local n, l = paketle(...); kuy[#kuy + 1] = {cv = p.no, t = os.clock(), n = n, l = l} end
    return ...
end
local eski
eski = hookmetamethod(game, "__namecall", cc(function(self, ...)
    if acik then
        local m = gm()
        local k = M[m]
        if k then
            local ok, p = pcall(koy, self, m, ...)
            if gm() ~= m and setnamecallmethod then setnamecallmethod(m) end
            if k == 2 then return bit(ok and p or nil, eski(self, ...)) end
        end
    end
    return eski(self, ...)
end))
game:GetService("RunService").Heartbeat:Connect(function()
    if #kuy == 0 then return end
    local b = kuy; kuy = {}
    for _, p in ipairs(b) do if not pcall(ates, kanal, "veri", p) then p.l = {}; p.eksik = true; pcall(ates, kanal, "veri", p) end end
end)
]==]
    Y.actorBas = function()
        local A = GENV.MRLUK_ACTOR or {k = setmetatable({}, {__mode = "k"}), l = {}}; GENV.MRLUK_ACTOR = A
        A.al = function(ano, p)
            if not W.on or type(p) ~= "table" then return end
            local a = {n = p.n or 0}; for _, x in ipairs(p.l or {}) do a[x[1]] = x[2] end
            local y = A.by and A.by[ano]; if not y then return end
            if p.cv then local e = y[p.cv]; if e then y[p.cv] = nil; H.buf[#H.buf + 1] = {res = e, t = p.t, a = a} end return end
            if typeof(p.o) ~= "Instance" or #H.buf >= 6000 then return end
            H.id = H.id + 1
            local e = {id = H.id, t = p.t, o = p.o, m = p.m, via = "actor", c = p.c, src = "actor", zn = "ACTOR (ayrı çalışan script)", a = a}
            if p.m:lower() == "invokeserver" then y[p.no] = e end
            H.buf[#H.buf + 1] = e; Y.nact = (Y.nact or 0) + 1
        end
        A.by = {}; for i in pairs(A.l) do A.by[i] = {} end
        for _, ev in pairs(A.l) do pcall(function() ev:Fire("basla") end) end
        if type(getactors) ~= "function" or type(run_on_actor) ~= "function" or type(create_comm_channel) ~= "function" then Y.actD = "executor desteklemiyor" return end
        local ok, l = pcall(getactors); if not ok or type(l) ~= "table" then Y.actD = "liste okunamadı" return end
        local ac, ht = 0, nil
        for _, a in ipairs(l) do
            if A.k[a] then ac = ac + 1 else
                local ok2, e2 = pcall(function()
                    local id, ev = create_comm_channel(); local no = #A.l + 1
                    A.l[no] = ev; A.by[no] = {}
                    ev.Event:Connect(function(k, p) if k == "veri" and GENV.MRLUK_ACTOR.al then pcall(GENV.MRLUK_ACTOR.al, no, p) end end)
                    run_on_actor(a, Y.AKOD, id); A.k[a] = no
                end)
                if ok2 then ac = ac + 1 else ht = tostring(e2) end
            end
        end
        Y.actD = #l == 0 and "bu oyunda actor yok" or string.format("%d / %d actor dinleniyor%s", ac, #l, ht and " | hata: " .. kisa(ht, 80) or "")
        add("ACTOR | " .. Y.actD)
    end
    -- ===== KARAKTER =====
    local function hum() local c = LP.Character; return c and c:FindFirstChildOfClass("Humanoid") end
    local function baskasi(h) local c = h; while c and c ~= WS do if c:IsA("Model") and c ~= LP.Character and Players:GetPlayerFromCharacter(c) then return true end c = c.Parent end return false end
    Y.etiket = function(s) if #Y.ol < 30000 then Y.ol[#Y.ol + 1] = {os.clock(), s} end end
    local OLT = {["GİDEN"] = "istek ", CAN = "can değişti", BLOK = "blok ", KOLTUK = "koltuk ", DURUM = "durum ", HAREKET = "hareket ", KONTROL = "kontrol ", ["IŞINLANMA"] = "ışınlandın", PENCERE = "pencere ", ["KUVVET"] = "sana eklendi ", HARPUN = "harpun "}
    Y.olay = function(tur, ad, yazi)   -- canli akistaki her olay: sebep -> sonuc icin etiketlenir
        local o = OLT[tur]; if not o then return end
        if tur == "CAN" or tur == "IŞINLANMA" then Y.etiket(o) elseif tur == "BLOK" then Y.etiket(o .. ad .. (yazi:sub(1, 5) == "kondu" and " kondu" or " silindi")) elseif tur == "KOLTUK" or tur == "DURUM" or tur == "HAREKET" or tur == "KONTROL" then Y.etiket(o .. (tur == "DURUM" and yazi or ad .. (tur == "KOLTUK" and " " .. yazi or tur == "KONTROL" and " " .. yazi:match("^%S+") or ""))) else Y.etiket(o .. ad) end
    end
    local function sebep(s) if #Y.bs < 4000 then Y.bs[#Y.bs + 1] = {os.clock(), s} end end
    local function temasBagla(C, p)
        if Y.izl[p] or not p:IsA("BasePart") then return end
        Y.izl[p] = true
        conn(C, p.Touched, function(h)
            if not W.on or not Y.ac.temas or h == Y.hay or LP.Character and h:IsDescendantOf(LP.Character) then return end
            local n, r = os.clock(), Y.tm[h]
            if not r then
                if #Y.tl >= 1500 or baskasi(h) then return end   -- baska oyuncularin karakteri kaydedilmez
                r = {ad = nameOf(h), n = 0, s = 0, c = 0, pr = {}, et = {}, ne = 0}; Y.tm[h] = r; Y.tl[#Y.tl + 1] = r
            end
            r.c = r.c + 1; r.pr[p.Name] = (r.pr[p.Name] or 0) + 1
            if r.t0 or r.tb and n - r.tb < 1 then r.t0 = r.t0 or n return end
            r.n = r.n + 1; r.t0 = n
            if r.n <= 15 then X.ekle("TEMAS", r.ad, p.Name .. " değdi") end
            if r.n <= 200 then local hu = hum(); Y.bk[#Y.bk + 1] = {t = n, r = r, e = #K.envL, c = hu and hu.Health, x = h.CanCollide == false}; if h.CanCollide == false then sebep("temas: " .. r.ad) end end
        end)
        conn(C, p.TouchEnded, function(h) local r = Y.tm[h]; if r then r.c = math.max(0, r.c - 1); if r.c == 0 and r.t0 then r.tb = os.clock(); r.s = r.s + r.tb - r.t0; r.t0 = nil end end end)
    end
    local function karakter(C, ch)
        if not ch then return end
        local pl = {}
        for _, p in ipairs(ch:GetChildren()) do if p:IsA("BasePart") then temasBagla(C, p); pl[#pl + 1] = p end end
        table.sort(pl, function(a, b) return a.Name < b.Name end)
        Y.pl = pl; Y.ps = {}; for i, p in ipairs(pl) do Y.ps[i] = {p.Name, p.Size} end
        add("VUCUT | " .. #pl .. " parca: " .. (function() local t = {}; for i, x in ipairs(Y.ps) do t[i] = x[1] end return table.concat(t, ", ") end)())
        conn(C, ch.ChildAdded, function(p) if W.on and p:IsA("BasePart") then if Y.ac.vucut then X.ekle("VÜCUT", p.Name, "parça eklendi") end; task.defer(function() if p.Parent == ch then temasBagla(C, p); Y.pl[#Y.pl + 1] = p; local z = table.clone(Y.ps); z[#z + 1] = {p.Name, p.Size}; Y.ps = z end end) end end)
        conn(C, ch.ChildRemoved, function(p) if W.on and Y.ac.vucut and p:IsA("BasePart") then X.ekle("VÜCUT", p.Name, "parça KOPTU / silindi") end end)
        conn(C, ch.DescendantAdded, function(o)
            if not W.on or not Y.ac.karakter or not (FORCE[o.ClassName] or o:IsA("JointInstance") or o:IsA("WeldConstraint") or o:IsA("Constraint")) then return end
            task.defer(function() if o.Parent then local u = {}; for _, x in ipairs(joined(o)) do if x then u[#u + 1] = nameOf(x) end end; X.ekle("KUVVET", o.ClassName, "sana eklendi @ " .. nameOf(o.Parent) .. (#u > 0 and " | uçlar " .. table.concat(u, " <-> ") or "")) end end)
        end)
        conn(C, ch.DescendantRemoving, function(o) if W.on and Y.ac.karakter and (FORCE[o.ClassName] or o:IsA("Constraint")) then X.ekle("KUVVET", o.ClassName, "senden kaldırıldı") end end)
        local hu = ch:FindFirstChildOfClass("Humanoid") or ch:WaitForChild("Humanoid", 8)
        if hu then
            conn(C, hu.StateChanged, function(_, n) if W.on and Y.ac.karakter then local q = os.clock(); if Y.sd then Y.st[Y.sd] = (Y.st[Y.sd] or 0) + q - (Y.sdt or q) end Y.sd = n.Name; Y.sdt = q; X.ekle("DURUM", "sen", n.Name) end end)
            conn(C, hu.Seated, function(s, k) if W.on and Y.ac.karakter then X.ekle("KOLTUK", s and nameOf(k) or "koltuk", s and "oturdun" or "kalktın") end end)
        end
    end
    local function zemin(me)
        local r
        pcall(function() local q = RaycastParams.new(); q.FilterDescendantsInstances = {LP.Character}; r = WS:Raycast(me.Position, Vector3.new(0, -500, 0), q) end)
        return r and r.Instance, r and me.Position.Y - r.Position.Y
    end
    local function ag()   -- saniyede bir: trafik, ping, bellek, fps
        local S = game:GetService("Stats"); local a = Y.ag
        local function k(p) local v = read(S, p); return type(v) == "number" and v or 0 end
        local pg, mem = 0, 0
        pcall(function() pg = LP:GetNetworkPing() * 1000 end); pcall(function() mem = S:GetTotalMemoryUsageMb() end)
        local fps = Y.fr; Y.fr = 0
        local ds, dr, ps, pr = k("DataSendKbps"), k("DataReceiveKbps"), k("PhysicsSendKbps"), k("PhysicsReceiveKbps")
        a.n = a.n + 1; a.fps = a.fps + fps; if a.n > 2 then a.mf = math.min(a.mf, fps) end; a.ds = a.ds + ds; a.dr = a.dr + dr; a.ps = a.ps + ps; a.pr = a.pr + pr; a.pg = a.pg + pg; a.mps = math.max(a.mps, ps); a.mds = math.max(a.mds, ds)
        Y.san = {fps = fps, ds = ds, dr = dr, ps = ps, pr = pr, pg = pg, mem = mem, ic = k("InstanceCount")}
        if #Y.G < 20000 then Y.G[#Y.G + 1] = string.format("%.0f;%d;%.2f;%.2f;%.2f;%.2f;%.0f;%.0f;%.0f", now(), fps, ds, dr, ps, pr, pg, mem, Y.san.ic) end
        if pg > 400 then Y.uyar("ping", string.format("ping çok yüksek: %.0f ms, gecikme sunucudan", pg)) end
    end
    local function karakterTik(n)
        local me, hu = hrp(), hum(); if not me then return end
        local v, c = me.AssemblyLinearVelocity, me.CFrame
        local yat = math.sqrt(v.X * v.X + v.Z * v.Z); local hz = v.Magnitude
        local z, yk = zemin(me)
        local ko = hu and read(hu, "SeatPart"); local gz, dr = ko and read(ko, "ThrottleFloat"), ko and read(ko, "SteerFloat")
        if Y.lp then Y.yol = Y.yol + math.min((me.Position - Y.lp).Magnitude, 60) end; Y.lp = me.Position
        Y.mh = math.max(Y.mh, hz); Y.my = math.max(Y.my, yk or 0)
        local ks = {}; for k in pairs(W.keys) do ks[#ks + 1] = k end; table.sort(ks)
        local za, fa = z and nameOf(z) or "boşluk", mouse.Target and (baskasi(mouse.Target) and "baska oyuncu" or nameOf(mouse.Target)) or "boşluk"
        Y.canli = {p = me.Position, h = hz, y = yat, d = v.Y, yk = yk, z = za, st = Y.sd or W.state or "?", can = hu and hu.Health, ws = hu and hu.WalkSpeed, jp = hu and (read(hu, "JumpPower") or read(hu, "JumpHeight")), ko = ko, gz = gz, dr = dr, f = fa}
        if Y.ac.karakter and #Y.C < 60000 then Y.C[#Y.C + 1] = string.format("%.1f;%.2f;%.2f;%.2f;%.1f;%.1f;%.1f;%.2f;%.2f;%s;%s;%s;%s;%s;%s;%s;%s;%s;%s;%s;%s", now(), me.Position.X, me.Position.Y, me.Position.Z, hz, yat, v.Y, c.LookVector.X, c.LookVector.Z, yk and string.format("%.1f", yk) or "", za:gsub(";", ","), Y.canli.st, hu and f(hu.Health) or "", hu and f(hu.WalkSpeed) or "", f(Y.canli.jp), ko and nameOf(ko) or "", gz and f(gz) or "", dr and f(dr) or "", fa:gsub(";", ","), table.concat(ks, "+"), W.tool or "") end
        -- vucut parcalari: ayar degisince yaz
        if Y.ac.vucut and Y.pl then
            local csv = n - Y.tcs >= 0.25; if csv then Y.tcs = n end
            for _, p in ipairs(Y.pl) do if p.Parent then
                local e = Y.son[p]; if not e then e = {}; Y.son[p] = e end
                for _, k in ipairs({"CanCollide", "Anchored", "Massless", "Transparency", "Size"}) do
                    local x = read(p, k); local q = k == "Size" and f(x) or x
                    if e[k] ~= nil and e[k] ~= q and (e.n or 0) < 60 then e.n = (e.n or 0) + 1; X.ekle("VÜCUT", p.Name, k .. ": " .. tostring(e[k]) .. " -> " .. tostring(q)); add("VUCUT | " .. p.Name .. "." .. k .. " = " .. tostring(q)) end
                    e[k] = q
                end
                if csv and #Y.V < 80000 then local q = p.Position; Y.V[#Y.V + 1] = string.format("%.2f;%s;%.2f;%.2f;%.2f;%.1f;%s", now(), p.Name, q.X, q.Y, q.Z, p.AssemblyLinearVelocity.Magnitude, p.CanCollide and "1" or "0") end
            end end
        end
    end
    Y.kare = function(dt)
        local n = os.clock(); Y.fr = Y.fr + 1
        -- vucut + izlenen nesneler: saniyede 15 kare, son 10 dakika
        if Y.ac.vucut and n - Y.tv >= 1 / 15 and Y.pl then
            Y.tv = n; local c = {}
            for i, p in ipairs(Y.pl) do c[i] = p.Parent and p.CFrame or false end
            local b; for _, t in ipairs(K.T) do if not t.bitti and t.pp.Parent then b = b or {}; b[t.no] = t.pp.CFrame end end
            Y.K[#Y.K + 1] = {t = n - W.t0, p = Y.ps, c = c, b = b}
            if #Y.K > 9000 then local z = {}; for i = 1001, #Y.K do z[#z + 1] = Y.K[i] end Y.K = z end
        end
        -- koltuk gaz / direksiyon
        local hu = Y.ac.karakter and hum(); local ko = hu and read(hu, "SeatPart")
        if ko then local g, d = read(ko, "ThrottleFloat"), read(ko, "SteerFloat"); if g and (g ~= Y.g0 or d ~= Y.d0) then Y.g0 = g; Y.d0 = d; X.ekle("KOLTUK", ko.Name, string.format("gaz %s, direksiyon %s", f(g), f(d))) end else Y.g0 = nil; Y.d0 = nil end
        -- izlenen nesneler: hareket ve kontrol degisimi canli akisa
        for _, t in ipairs(K.T) do local e = Y.tk[t]; if not e then e = {o = t.own}; Y.tk[t] = e end
            if t.mv and e.m ~= t.mv then e.m = t.mv; X.ekle("HAREKET", "N" .. t.no .. " " .. t.ad, "hareket etti | neden: " .. t.mv.b) end
            if t.own ~= e.o then e.o = t.own; X.ekle("KONTROL", "N" .. t.no .. " " .. t.ad, t.own and "SENDE" or "SUNUCUDA"); if not t.own and not t.anc and not t.bitti then Y.uyar("kontrol " .. t.no, "N" .. t.no .. " " .. t.ad .. ": kontrol sunucuya gitti") end end
        end
        if n - Y.tt >= 0.1 then
            Y.tt = n; if Y.ac.karakter or Y.ac.vucut then karakterTik(n) end
            if (K.nk or 0) > Y.nkn and Y.uyar("kayip", ((K.nk or 0) - Y.nkn) .. " blok silme isteği olmadan kayboldu") then Y.nkn = K.nk end
            local rd = 0; for _, r in pairs(X.ist) do rd = rd + r.red end; if rd > Y.nr and Y.uyar("red", (rd - Y.nr) .. " istek sunucudan 'false' aldı (reddedildi)") then Y.nr = rd end
            for i = #Y.bk, 1, -1 do local b = Y.bk[i]; if n - b.t > 1.3 then   -- temastan sonra ne oldu
                table.remove(Y.bk, i); local r, et = b.r, {}
                local h2 = hum(); if b.c and h2 and h2.Health < b.c - 0.5 then et["can düştü"] = true end
                for j = b.e + 1, #K.envL do local ad, x1, x2 = K.envL[j]:match("%] (.-) | sahip (%S+) %-> (%S+)"); if ad and x1 ~= x2 then et[ad .. ((tonumber(x2) or 0) > (tonumber(x1) or 0) and " ARTTI" or " azaldı")] = true end end
                local v = false; for k in pairs(et) do v = true; r.et[k] = (r.et[k] or 0) + 1 end
                if v then r.ne = r.ne + 1; local t = {}; for k in pairs(et) do t[#t + 1] = k end; X.ekle("TEMAS", r.ad, "değdikten sonra: " .. table.concat(t, ", ")); add("TEMAS SONUCU | " .. r.ad .. " | " .. table.concat(t, ", ")) end
            end end
        end
        if Y.ac.trafik and n - Y.ta >= 1 then Y.ta = n; ag() end
        if H.set and n - (Y.tsg or 0) >= 5 or H.kapali and not W.sgt then Y.tsg = n; W.sagBak() end
        if Y.harita and n - (Y.th or 0) > 0.3 then Y.th = n; Y.haritaCiz() end
    end
    -- ===== KONTROL HARITASI: yesil sende, sari ara durum, kirmizi sunucuda, gri sabit (sadece senin ekraninda) =====
    local RH = {sende = Color3.fromRGB(70, 230, 100), ara = Color3.fromRGB(255, 210, 60), sunucu = Color3.fromRGB(255, 80, 70), sabit = Color3.fromRGB(140, 145, 155)}
    Y.durum = function(p)
        if p.Anchored then return "sabit" end
        local ok, v = pcall(function() return isnetworkowner(p) end); if not ok then return "?" end
        if v then return "sende" end
        local y = real(p, "ReceiveAge"); return y == 0 and "ara" or "sunucu"   -- sahibi degilsin ama hesabi sende yapiliyor (tahmin)
    end
    Y.hk = setmetatable({}, {__mode = "k"})
    Y.haritaCiz = function()
        local s, n = {sende = 0, ara = 0, sunucu = 0, sabit = 0, ["?"] = 0}, 0
        for m, p in pairs(K.bl) do if m.Parent and p.Parent then
            n = n + 1; if n > 600 then break end
            local d = Y.durum(p); s[d] = s[d] + 1
            local b = Y.hk[m]
            if not b then b = Instance.new("BoxHandleAdornment"); b.Adornee = p; b.AlwaysOnTop = true; b.ZIndex = 1; b.Transparency = 0.55; b.Parent = W.gui; Y.hk[m] = b end
            b.Size = p.Size * 1.03; b.Color3 = RH[d] or RH.sabit; b.Visible = true
        end end
        for m, b in pairs(Y.hk) do if not m.Parent then pcall(function() b:Destroy() end); Y.hk[m] = nil end end
        Y.hs = s
    end
    Y.haritaKapat = function() Y.harita = false; for m, b in pairs(Y.hk) do pcall(function() b:Destroy() end); Y.hk[m] = nil end Y.hs = nil end
    Y.yapilar = function()   -- birbirine bagli yapilar: sabit var mi, servo var mi, kontrol kimde
        local g, l = {}, {}; local i = 0
        for m, p in pairs(K.bl) do if m.Parent and p.Parent and not g[m] and #l < 60 then
            local _, o = group(p); local q = {n = #o, sb = 0, sv = 0, d = {sende = 0, ara = 0, sunucu = 0, sabit = 0, ["?"] = 0}, ku = {}, ad = {}}
            for _, x in ipairs(o) do g[x] = true; local pp = x:FindFirstChild("PPart"); q.ad[x.Name] = (q.ad[x.Name] or 0) + 1
                if x.Name == "Servo" or x.Name == "Motor" then q.sv = q.sv + 1 end
                if pp then local d = Y.durum(pp); q.d[d] = q.d[d] + 1; if pp.Anchored then q.sb = q.sb + 1 end; local k = read(pp, "AssemblyRootPart"); if k then q.ku[k] = true end end end
            g[m] = true; q.k = 0; for _ in pairs(q.ku) do q.k = q.k + 1 end; q.ku = nil
            if q.n > 0 then l[#l + 1] = q end
            i = i + 1; if i % 10 == 0 then task.wait() end
        end end
        table.sort(l, function(a, b) return a.n > b.n end); Y.yl = l
        return l
    end
    Y.yapiYaz = function(q)
        local a = sirali(q.ad, function(x, y) return x[2] > y[2] end); local t = {}; for i = 1, math.min(3, #a) do t[i] = a[i][2] .. " " .. a[i][1] end
        local s = string.format("%d blok (%s) | %d kaynaklı parça grubu | servo/motor %d | sende %d, ara %d, sunucu %d, sabit %d", q.n, table.concat(t, ", "), q.k, q.sv, q.d.sende, q.d.ara, q.d.sunucu, q.d.sabit)
        local y = q.sb == q.n and "hepsi sabit: hareket edemez, kontrol hep sunucuda" or q.sb > 0 and "içinde sabit blok var: o kısmın kontrolü sunucuda kalır" or q.d.sunucu + q.d.ara == 0 and "kontrol tamamen sende" .. (q.sv == 0 and " ve SERVOSUZ" or "") or q.d.sende > 0 and "kontrol BÖLÜNMÜŞ: bir kısmı sende, bir kısmı değil" or "hiç sabit yok: bir parçanın kontrolü gelirse hepsi gelebilir (oyunda denenmeli)"
        return s, y
    end
    -- ===== VUCUT OYNATMA: hayalet sadece senin ekraninda, karakterine dokunmaz =====
    Y.bul = function(t) local a, b = 1, #Y.K; while a < b do local m = math.floor((a + b + 1) / 2); if Y.K[m].t <= t then a = m else b = m - 1 end end return a end
    Y.hayaletSil = function() if Y.hay then pcall(function() Y.hay:Destroy() end); Y.hay = nil end Y.hp = nil; Y.oyn = false end
    Y.goster = function(t)
        if #Y.K == 0 then return end
        local i = Y.bul(t); local a, b = Y.K[i], Y.K[i + 1]; Y.oz = math.clamp(t, Y.K[1].t, Y.K[#Y.K].t)
        local function kp(ad, sz, r) local p = Instance.new("Part"); p.Name = ad; p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = false; p.Size = sz; p.Transparency = ad == "HumanoidRootPart" and 1 or 0.45; p.Color = r; p.Material = Enum.Material.Neon; p.Parent = Y.hay; return p end
        if not Y.hay then Y.hay = Instance.new("Folder"); Y.hay.Name = "MRLUK_Hayalet"; Y.hay.Parent = WS.CurrentCamera; Y.hp = nil end
        if Y.hp ~= a.p then for _, c in ipairs(Y.hay:GetChildren()) do c:Destroy() end; Y.hp = a.p; Y.hl = {}; Y.hb = {}; for j, x in ipairs(a.p) do Y.hl[j] = kp(x[1], x[2], Color3.fromRGB(80, 200, 255)) end end
        local u = b and b.p == a.p and b.t - a.t < 0.4 and math.clamp((t - a.t) / math.max(0.001, b.t - a.t), 0, 1) or 0
        for j, p in ipairs(Y.hl) do local c = a.c[j]; local d = b and b.c[j]; if c then p.CFrame = u > 0 and d and c:Lerp(d, u) or c end end
        for no, p in pairs(Y.hb) do if not (a.b and a.b[no]) then p:Destroy(); Y.hb[no] = nil end end
        for no, c in pairs(a.b or {}) do local p = Y.hb[no]; if not p then for _, t2 in ipairs(K.T) do if t2.no == no then p = kp("N" .. no, t2.pp.Size, Color3.fromRGB(255, 170, 60)); Y.hb[no] = p end end end; local d = b and b.b and b.b[no]; if p then p.CFrame = u > 0 and d and c:Lerp(d, u) or c end end
    end
    Y.oynat = function(v)   -- v: hiz (1 = normal), false = durdur
        Y.oyn = v and true or false; Y.ov = v or 1
        if v and #Y.K > 0 and (not Y.oz or Y.oz >= Y.K[#Y.K].t - 0.05) then Y.oz = Y.K[1].t end
        if v and not Y.oc then Y.oc = RunS.Heartbeat:Connect(function(dt) if Y.oyn and #Y.K > 0 then local t = Y.oz + dt * Y.ov; if t >= Y.K[#Y.K].t then t = Y.K[#Y.K].t; Y.oyn = false end local ok, e = pcall(Y.goster, t); if not ok then Y.oyn = false; add("OYNATMA HATASI: " .. tostring(e)) end end end) end
    end
    Y.cevre = function(t)   -- o andaki olaylar
        local o = {}; for _, a in ipairs(X.A) do if math.abs(a.t - t) <= 1.5 then o[#o + 1] = a end end
        for _, u in ipairs(Y.uy) do if math.abs(u[1] - t) <= 1.5 then o[#o + 1] = {t = u[1], tur = "DİKKAT", ad = "", s = u[2]} end end
        table.sort(o, function(a, b) return a.t < b.t end); return o
    end
    -- ===== KIYAS: iki kaydin ozeti =====
    Y.ozet = function()
        local z = {v = 1, kim = W.mine and "BİZİM" or "DİĞER", tarih = os.date("%d.%m.%Y %H:%M"), sure = Y.bitis or now(), istek = 0, bayt = 0, red = 0, ms = 0, tur = {}, sz = 0, szs = 0, sv = 0, svs = 0, git = 0, kayip = K.nk or 0, blok = #X.dup, servo = K.env.Servo and K.env.Servo.mx or 0}
        local nr = 0
        for _, r in pairs(X.ist) do z.istek = z.istek + r.n; z.bayt = z.bayt + (r.bt or 0); z.red = z.red + r.red; z.ms = z.ms + r.ms; nr = nr + r.nr; z.tur[r.ad] = (z.tur[r.ad] or 0) + r.n end
        z.ms = nr > 0 and z.ms / nr or 0
        for _, s in ipairs(K.kon) do if s:find("KONTROL SENDE", 1, true) then local x = tonumber(s:match("acildiktan ([%d%.]+) sn")) or 0; if s:find("SERVOSUZ", 1, true) then z.sz = z.sz + 1; z.szs = z.szs + x else z.sv = z.sv + 1; z.svs = z.svs + x end elseif s:find("KONTROL GITTI", 1, true) then z.git = z.git + 1 end end
        local sn, mx, n = {}, 0, 0; for _, d in ipairs(X.dup) do local s = math.floor(d[1]); sn[s] = (sn[s] or 0) + 1 end; for _, v in pairs(sn) do mx = math.max(mx, v); n = n + 1 end
        z.bhiz = n > 0 and #X.dup / n or 0; z.bmax = mx
        local d1, d2 = X.dup[1], X.dup[#X.dup]; z.ksure = d1 and d2[1] - d1[1] or 0
        local a = Y.ag; if a.n > 0 then z.fps = a.fps / a.n; z.mfps = a.mf < 1e9 and a.mf or z.fps; z.fiz = a.ps / a.n; z.ping = a.pg / a.n end
        return z
    end
    Y.sakla = function(h) local z = Y.ozet(); local ok, e = pcall(function() WF("kiyas_" .. h .. ".json", HS:JSONEncode(z)) end); return ok and z or nil, e end
    Y.kiyasla = function()
        local function al(h) local ok, v = pcall(function() return HS:JSONDecode(RF("kiyas_" .. h .. ".json")) end); return ok and type(v) == "table" and v.tur and v or nil end
        local a, b = al("A"), al("B"); local o = {}
        if not a or not b then return {(not a and not b) and "Henüz kayıt yok." or not a and "A kaydı yok." or "B kaydı yok.", "1) Diğer scripti çalıştır, bitince 'A OLARAK SAKLA' bas.", "2) Kayıt sekmesinden yeniden başlat, bizimkini çalıştır, bitince 'B OLARAK SAKLA' bas."} end
        o[1] = string.format("%-26s %14s %14s", "", "A (" .. a.kim .. ")", "B (" .. b.kim .. ")"); o[2] = string.format("%-26s %14s %14s", "tarih", a.tarih:sub(1, 10), b.tarih:sub(1, 10))
        local function s(ad, k, bic, iyi)   -- iyi: -1 kucuk olan iyi, 1 buyuk olan iyi
            local x, y = a[k] or 0, b[k] or 0; local i = ""
            if iyi and math.abs(x - y) > 0.05 * math.max(math.abs(x), math.abs(y)) then i = (x > y) == (iyi == 1) and "  < A daha iyi" or "  < B daha iyi" end
            o[#o + 1] = string.format("%-26s %14s %14s%s", ad, string.format(bic, x), string.format(bic, y), i)
        end
        s("kayıt süresi (sn)", "sure", "%.0f"); s("gönderilen istek", "istek", "%.0f", -1); s("istek toplam KB", "kb", "%.1f"); o[#o] = nil
        a.kb = (a.bayt or 0) / 1024; b.kb = (b.bayt or 0) / 1024; s("istek boyutu (KB)", "kb", "%.1f", -1)
        s("reddedilen istek", "red", "%.0f", -1); s("ortalama cevap (ms)", "ms", "%.0f", -1)
        s("gelen blok", "blok", "%.0f"); s("blok koyma süresi (sn)", "ksure", "%.1f"); s("blok / sn (ortalama)", "bhiz", "%.1f", 1); s("blok / sn (en hızlı)", "bmax", "%.0f", 1)
        for _, z in ipairs({a, b}) do z.szo = z.sz > 0 and z.szs / z.sz or 0; z.svo = z.sv > 0 and z.svs / z.sv or 0 end
        s("SERVOSUZ kontrol", "sz", "%.0f", 1); if a.sz > 0 and b.sz > 0 then s("  kaç sn'de geldi", "szo", "%.2f", -1) end; s("servolu kontrol", "sv", "%.0f"); if a.sv > 0 and b.sv > 0 then s("  kaç sn'de geldi", "svo", "%.2f", -1) end
        s("kontrol geri gitti", "git", "%.0f", -1); s("kaybolan blok", "kayip", "%.0f", -1); s("aynı anda en çok servo", "servo", "%.0f", -1)
        s("FPS ortalama", "fps", "%.0f", 1); s("FPS en düşük", "mfps", "%.0f", 1); s("fizik giden KB/sn", "fiz", "%.2f"); s("ping ms", "ping", "%.0f")
        o[#o + 1] = ""; o[#o + 1] = "İSTEK TÜRLERİ (kaç kez)"
        local t = {}; for k, v in pairs(a.tur) do t[k] = {v, 0} end; for k, v in pairs(b.tur) do t[k] = t[k] or {0, 0}; t[k][2] = v end
        for i, x in ipairs(sirali(t, function(p, q) return math.max(p[2][1], p[2][2]) > math.max(q[2][1], q[2][2]) end)) do if i > 40 then break end o[#o + 1] = string.format("%6d %6d  %s%s", x[2][1], x[2][2], x[1], x[2][1] == 0 and "   (sadece B)" or x[2][2] == 0 and "   (sadece A)" or "") end
        pcall(function() WF("9_kiyas.txt", table.concat(o, "\n")) end); return o
    end
    -- ===== OYUN LISTESI ve GUNCELLEME FARKI =====
    Y.liste = function()
        local z = {surum = read(game, "PlaceVersion") or 0, tarih = os.date("%d.%m.%Y %H:%M"), ist = {}, mod = {}, veri = {}}
        local function yol(o) return (path(o):gsub("^ReplicatedStorage%.", "")) end
        for i, o in ipairs(RepS:GetDescendants()) do
            if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") or o.ClassName == "UnreliableRemoteEvent" then z.ist[#z.ist + 1] = o.ClassName .. " " .. yol(o) elseif o.ClassName == "ModuleScript" then z.mod[#z.mod + 1] = yol(o) end
            if i % 3000 == 0 then task.wait() end
        end
        local d = LP:FindFirstChild("Data"); if d then for _, v in ipairs(d:GetChildren()) do z.veri[#z.veri + 1] = v.Name end end
        for _, k in ipairs({"ist", "mod", "veri"}) do table.sort(z[k]) end
        local eski; pcall(function() eski = HS:JSONDecode(RF("oyun_listesi.json")) end)
        local o, fark = {}, {}
        local BAS = {ist = "istek", mod = "modül", veri = "eşya / değer"}
        if type(eski) == "table" and eski.ist then
            for _, k in ipairs({"ist", "mod", "veri"}) do local a, b = {}, {}; for _, x in ipairs(eski[k] or {}) do a[x] = true end; for _, x in ipairs(z[k]) do b[x] = true; if not a[x] then fark[#fark + 1] = "+ YENİ " .. BAS[k] .. ": " .. x end end; for _, x in ipairs(eski[k] or {}) do if not b[x] then fark[#fark + 1] = "- SİLİNDİ " .. BAS[k] .. ": " .. x end end end
            o[1] = string.format("Oyun sürümü: eski %s (%s), şimdi %s%s", tostring(eski.surum), tostring(eski.tarih), tostring(z.surum), eski.surum ~= z.surum and "  OYUN GÜNCELLENMİŞ" or "")
        else o[1] = "İlk liste alındı, sürüm " .. tostring(z.surum) .. ". Oyun güncellenince fark burada çıkar." end
        o[#o + 1] = #fark == 0 and "Fark yok" or #fark .. " fark:"; for i = 1, math.min(#fark, 500) do o[#o + 1] = fark[i] end
        o[#o + 1] = ""; o[#o + 1] = string.format("İSTEKLER (%d)", #z.ist); for _, x in ipairs(z.ist) do o[#o + 1] = "  " .. x end
        -- haritada tiklanan / kullanilan / degilen nesneler (sadece liste, farka girmez)
        local hr, bl = {}, WS:FindFirstChild("Blocks")
        for i, x in ipairs(WS:GetDescendants()) do
            local c = x.ClassName; if (c == "ClickDetector" or c == "ProximityPrompt" or c == "TouchTransmitter") and not (bl and x:IsDescendantOf(bl)) and x.Parent and not baskasi(x.Parent) and not (LP.Character and x:IsDescendantOf(LP.Character)) then local k = (c == "ClickDetector" and "tıklanır" or c == "ProximityPrompt" and "E ile kullanılır" or "değince çalışır") .. "  " .. path(x.Parent); hr[k] = (hr[k] or 0) + 1 end
            if i % 4000 == 0 then task.wait() end
        end
        local h = sirali(hr, function(a, b) return a[1] < b[1] end); o[#o + 1] = ""; o[#o + 1] = string.format("HARİTADAKİ ÖZEL NESNELER (%d)", #h); for i = 1, math.min(#h, 800) do o[#o + 1] = "  " .. h[i][1] .. (h[i][2] > 1 and " x" .. h[i][2] or "") end
        o[#o + 1] = ""; o[#o + 1] = string.format("MODÜLLER (%d)", #z.mod); for i = 1, math.min(#z.mod, 800) do o[#o + 1] = "  " .. z.mod[i] end
        -- eski liste ancak surum degisince ya da fark olunca yenilenir; eskisi yedeklenir
        pcall(function() if type(eski) == "table" and #fark > 0 then WF("oyun_listesi_eski.json", HS:JSONEncode(eski)); WF("9_guncelleme_farki.txt", table.concat(fark, "\n")) end; WF("oyun_listesi.json", HS:JSONEncode(z)); WF("9_oyun_listesi.txt", table.concat(o, "\n")) end)
        Y.ls = o; Y.fark = fark
        if #fark > 0 then add("OYUN LISTESI | " .. #fark .. " fark"); note("Oyun listesinde " .. #fark .. " fark var, Kıyas sekmesine bak") end
        return o
    end
    -- ===== ANALIZ EKI =====
    Y.analiz = function(o)
        local function b(s) o[#o + 1] = ""; o[#o + 1] = "■ " .. s end
        local function w(s) o[#o + 1] = "  " .. s end
        local a = Y.ag
        b("TRAFİK (boyutlar tahmini)")
        local tg, tl = 0, {}; for _, r in pairs(X.ist) do tg = tg + (r.bt or 0); tl[#tl + 1] = r end; table.sort(tl, function(x, y) return (x.bt or 0) > (y.bt or 0) end)
        local ge, gl = 0, sirali(Y.ge, function(x, y) return x[2].b > y[2].b end); for _, x in ipairs(gl) do ge = ge + x[2].b end
        w("giden istekler toplam " .. bb(tg) .. " | gelen " .. bb(ge))
        for i = 1, math.min(5, #tl) do if (tl[i].bt or 0) > 0 then w(string.format("giden %%%.0f  %s (%s, tanesi ort %s, en büyük %s)", tl[i].bt / math.max(1, tg) * 100, tl[i].ad, tl[i].who, bb(tl[i].bt / tl[i].n), bb(tl[i].mb))) end end
        for i = 1, math.min(3, #gl) do w(string.format("gelen %%%.0f  %s (%d kez)", gl[i][2].b / math.max(1, ge) * 100, gl[i][1], gl[i][2].n)) end
        if a.n > 0 then
            w(string.format("sunucuya giden: istek/veri ort %.2f KB/sn (en çok %.2f), FİZİK ort %.2f KB/sn (en çok %.2f)", a.ds / a.n, a.mds, a.ps / a.n, a.mps))
            if a.ps + a.pr == 0 then w("fizik (hareket) trafiği bu oyunda okunamadı, sayaç hep 0: istek mi hareket mi yoruyor söylenemez") elseif a.ds > 0 then w(a.ps > a.ds * 1.5 and "trafiği asıl blok / karakter hareketi yapıyor, istekler değil" or a.ds > a.ps * 1.5 and "trafiği asıl istekler yapıyor, hareket değil" or "istek ve hareket trafiği birbirine yakın") end
            w(string.format("FPS ort %.0f, en düşük %.0f | ping ort %.0f ms", a.fps / a.n, a.mf < 1e9 and a.mf or 0, a.pg / a.n))
        end
        b("İSTEĞİ KİM YAPIYOR"); local n0 = #o
        for i = 1, math.min(8, #tl) do local r = tl[i]; if r.cag then local l = sirali(r.cag, function(x, y) return x[2] > y[2] end); w(r.ad .. " <- " .. kisa(l[1][1], 200) .. (#l > 1 and " (+" .. #l - 1 .. " başka yer)" or "")) end end
        if #o == n0 then w("executor çağıran yeri vermiyor ya da istek yok") end
        w("Actor: " .. (Y.actD or "bakılmadı") .. ((Y.nact or 0) > 0 and ", " .. Y.nact .. " istek oradan" or ""))
        b("KARAKTERİN"); w(string.format("yürünen yol %.0f stud, en hızlı %.0f stud/sn, yerden en yüksek %.0f stud", Y.yol, Y.mh, Y.my))
        local st = {}; for _, x in ipairs(sirali(Y.st, function(p, q) return p[2] > q[2] end)) do st[#st + 1] = string.format("%s %.0f sn", x[1], x[2]) end; if #st > 0 then w("durumlar: " .. table.concat(st, ", ", 1, math.min(8, #st))) end
        b("TEMAS SONUÇLARI"); n0 = #o
        local tl2 = table.clone(Y.tl); table.sort(tl2, function(p, q) if p.ne ~= q.ne then return p.ne > q.ne end return p.n > q.n end)
        for i, r in ipairs(tl2) do if r.ne == 0 or i > 12 then break end local t = {}; for _, x in ipairs(sirali(r.et, function(p, q) return p[2] > q[2] end)) do t[#t + 1] = string.format("%s (%d/%d)", x[1], x[2], r.n) end; w(r.ad .. " -> " .. table.concat(t, ", ")) end
        if #o == n0 then w("değdikten sonra can ya da değer değiştiren nesne görülmedi") end
        b("SEBEP -> SONUÇ (ilk 1 sn'de ne oldu)"); n0 = #o
        local ol, g = Y.ol, {}; local j = 1
        for _, s in ipairs(Y.bs) do
            while ol[j] and ol[j][1] < s[1] do j = j + 1 end
            local q = g[s[2]]; if not q then q = {n = 0, e = {}, i = 0}; g[s[2]] = q end; q.n = q.n + 1
            local gor, i2, is = {}, j, false
            while ol[i2] and ol[i2][1] - s[1] <= 1 do local k = ol[i2][2]; if not gor[k] then gor[k] = true; q.e[k] = (q.e[k] or 0) + 1; if k:sub(1, 6) == "istek " then is = true end end i2 = i2 + 1 end
            if is then q.i = q.i + 1 end
        end
        local c = 0
        for _, x in ipairs(sirali(g, function(p, q) return p[2].n > q[2].n end)) do if c >= 14 then break end
            local q = x[2]; local t = {}; for _, e in ipairs(sirali(q.e, function(p, r) return p[2] > r[2] end)) do if #t < 5 and e[2] / q.n >= 0.34 then t[#t + 1] = string.format("%s (%d/%d)", e[1], e[2], q.n) end end
            if #t > 0 then c = c + 1; w(x[1] .. " -> " .. table.concat(t, ", ") .. (q.i == 0 and "  | istek GİTMEDİ" or "")) end
        end
        if #o == n0 then w("henüz tekrar eden bağ yok") end
        local al = {}; for k, e in pairs(K.env) do local q = k:lower(); if q == "gold" or q:find("money") or q:find("coin") or q:find("altin") then al[#al + 1] = string.format("%s: %s -> %s, dakikada %.1f", k, f(e.a0), f(e.a), (e.a - e.a0) / math.max(1 / 60, (Y.bitis or now()) / 60)) end end
        if #al > 0 then b("PARA"); for _, s in ipairs(al) do w(s) end end
        pcall(W.Z.analiz, o)
        pcall(W.V.analiz, o)
        if Y.yl and #Y.yl > 0 then b("BAĞLI YAPILAR"); for i = 1, math.min(8, #Y.yl) do local s, y = Y.yapiYaz(Y.yl[i]); w(s); w("   = " .. y) end end
        if #Y.uy > 0 then b("UYARILAR (" .. #Y.uy .. ")"); for i = math.max(1, #Y.uy - 15), #Y.uy do w(string.format("[%.1f] %s", Y.uy[i][1], Y.uy[i][2])) end end
        return o
    end
    Y.sifirla()
    Y.basla = function()
        if Y.oc then Y.oc:Disconnect(); Y.oc = nil end
        Y.hayaletSil(); Y.sifirla(); Y.bitis = nil; Y.nact = 0; Y.lp = nil; Y.sd = nil; Y.pl = nil; Y.yl = nil; Y.ta = os.clock()
        local C = W.conns
        task.spawn(karakter, C, LP.Character); conn(C, LP.CharacterAdded, function(ch) task.wait(0.5); if W.on then karakter(C, ch) end end)
        conn(C, UIS.InputBegan, function(i)
            if not Y.ac.girdi then return end
            local u = i.UserInputType.Name
            if u == "Keyboard" then if not UIS:GetFocusedTextBox() then X.ekle("TUŞ", i.KeyCode.Name, "basıldı"); sebep("tuş " .. i.KeyCode.Name) end
            elseif u == "MouseButton1" or u == "Touch" then sebep("tık (elde " .. (W.tool or "boş") .. ")") end
        end)
Y.actD = nil
    end
    Y.bitir = function() Y.bitis = now(); if Y.sd then Y.st[Y.sd] = (Y.st[Y.sd] or 0) + os.clock() - (Y.sdt or os.clock()); Y.sdt = os.clock() end
        for _, r in ipairs(Y.tl) do if r.t0 then r.s = r.s + os.clock() - r.t0; r.t0 = nil end end
        pcall(function() for _, ev in pairs(GENV.MRLUK_ACTOR.l) do ev:Fire("dur") end end); Y.haritaKapat() end
    Y.kapat = function() Y.haritaKapat(); Y.hayaletSil(); if Y.oc then Y.oc:Disconnect(); Y.oc = nil end end
end

-- ---------------------------------------------------------------- v6.3: HARPUN (Z): nereden cikti, nereye gitti, neye, neresine, nasil degdi, sonra ne oldu - sadece okur
-- Harpun bir bloktur: Harpoon.Base + HeadModel.Head / HeadModel.Ammo + RC ipi, atisi sunucudaki HarpoonScript yapar. Burada ucun gercek hareketi izlenir.
local Z = {}; W.Z = Z
do
    local K, X, Y = W.K, W.X, W.Y
    local function now() return os.clock() - W.t0 end
    local function kisa(s, n) s = tostring(s); return #s > n and s:sub(1, n) .. "..." or s end
    Z.sifirla = function() Z.H = {}; Z.by = setmetatable({}, {__mode = "k"}); Z.A = {}; Z.C = {"atis;sn;x;y;z;hiz;harpundan uzaklik;ip boyu"}; Z.tt = 0; Z.don = 0 end
    Z.isaret = false
    local function uclar(m)   -- firlayan parcalar: once bilinen adlar, yoksa govdeden baska parcalar
        local hm = m:FindFirstChild("HeadModel", true); local l = {}
        for _, p in ipairs((hm or m):GetDescendants()) do if p:IsA("BasePart") and p.Name ~= "PPart" and p.Name ~= "Base" then if p.Name == "Head" then table.insert(l, 1, p) elseif hm or p.Name == "Ammo" or p.Name:lower():find("hook") or p.Name:lower():find("tip") then l[#l + 1] = p end end end
        if #l == 0 then for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p.Name ~= "PPart" and p.Name ~= "Base" then l[#l + 1] = p end end end
        return l
    end
    Z.ekle = function(m, pp)
        if Z.by[m] or not m.Name:lower():find("harpoon", 1, true) or #Z.H > 150 then return end
        pp = pp or m:FindFirstChild("PPart"); if not pp then return end
        local u = uclar(m); if not u[1] then return end
        local h = {m = m, pp = pp, u = u[1], sz = pp.Size, t = os.clock(), ip = m:FindFirstChildWhichIsA("RopeConstraint", true), n = 0}
        Z.by[m] = h; Z.H[#Z.H + 1] = h; h.no = #Z.H
        conn(W.bc, h.u.Touched, function(p) local s = h.s; if W.on and s and not s.v and p and not p:IsDescendantOf(m) then s.dk = s.dk or {}; if #s.dk < 20 then s.dk[#s.dk + 1] = {os.clock(), p} end end end)
        add(string.format("HARPUN BULUNDU | H%d %s | yer %s | uc parca %s | ip %s", h.no, m.Name, f(pp.Position), h.u.Name, h.ip and h.ip.Name .. " boy " .. f(read(h.ip, "Length")) or "yok"))
        return h
    end
    local function bagli(h)   -- ucun kaynaklandigi / baglandigi yabanci parca
        local ok, l = pcall(function() return h.u:GetJoints() end); if not ok then return end
        for _, j in ipairs(l) do for _, p in ipairs(joined(j)) do if p and p ~= h.u and p:IsA("BasePart") and not p:IsDescendantOf(h.m) and not h.ilk[p] then return p, j end end end
    end
    local function isin(h, a, y)   -- a noktasindan y yonunde yuzey ara
        local r; pcall(function() local q = RaycastParams.new(); q.FilterDescendantsInstances = {h.m, LP.Character}; r = WS:Raycast(a, y, q) end); return r
    end
    local YUZ = {{"X", "sağ", "sol"}, {"Y", "üst", "alt"}, {"Z", "arka", "ön"}}
    local function yuz(p, n)   -- parcanin hangi yuzu
        local v = p.CFrame:VectorToObjectSpace(n); local b, ad = -1, "?"
        for _, e in ipairs(YUZ) do local x = v[e[1]]; if math.abs(x) > b then b = math.abs(x); ad = x > 0 and e[2] or e[3] end end
        return ad .. (b < 0.9 and " (eğik)" or "")
    end
    local function tur(p)
        if p:IsA("Terrain") then return "zemin / su" end
        local s = nameOf(p); if s:find("baska oyuncunun blogu", 1, true) then return "başka oyuncunun bloğu" end
        if s:find("baska oyuncu", 1, true) then return "bir oyuncu" end
        if modelOf(p) then return "KENDİ bloğun" end
        if s:find("sahipsiz", 1, true) then return "sahipsiz blok" end
        if s:sub(1, 3) == "SEN" then return "SEN" end
        return "harita nesnesi"
    end
    local function yaz(s, t) s.l[#s.l + 1] = t end
    local function degdi(h, s, p, nasil, j)   -- carpti: neye, neresine, hangi aciyla
        local u, n = h.u, os.clock()
        local yon = s.yn and s.yn.Magnitude > 0.01 and s.yn.Unit or s.yon or h.pp.CFrame.LookVector
        local geri = math.max(4, u.Size.Magnitude) + (s.h or 0) * 0.05
        local on = u.Size.Magnitude / 2 + 2 + (p and 4 or 0) + (s.h or 0) * 0.03   -- ucun onunde en cok bu kadar aranir
        local r = isin(h, s.p - yon * geri, yon * (geri + on))
        if p and r and r.Instance ~= p then   -- kesin parca belli: isini ona dogru at
            local y2 = p.Position - s.p; local r2 = y2.Magnitude > 0.1 and isin(h, s.p - yon * 1, y2.Unit * (y2.Magnitude + 2)); r = r2 and r2.Instance == p and r2 or nil
        end
        p = p or r and r.Instance; if not p then return false end
        local nok, nor = r and r.Position or u.Position, r and r.Normal
        local v = {t = n, p = p, ad = nameOf(p), tur = tur(p), nok = nok, nas = nasil, sure = n - s.t, hiz = s.ho or s.h, uz = (nok - s.b).Magnitude, anc = p.Anchored, own = nil, p0 = p.Position, h0 = h.pp.Position, mal = r and r.Material and r.Material.Name or read(p, "Material") and read(p, "Material").Name or "?", kesin = r ~= nil}
        pcall(function() v.own = isnetworkowner(p) end); pcall(function() v.km = p.AssemblyMass; v.hm = h.pp.AssemblyMass end)
        s.v = v; v.lp = p.CFrame:PointToObjectSpace(nok)
        if nor then v.yuz = yuz(p, nor); v.aci = math.deg(math.acos(math.clamp(-yon:Dot(nor), -1, 1))) end
        local bo = p.Size
        yaz(s, string.format("+%.2f sn DEĞDİ: %s | %s", v.sure, v.tur, v.ad))
        yaz(s, string.format("   nasıl: %s%s", nasil, j and " (" .. j.ClassName .. " " .. j.Name .. ")" or ""))
        yaz(s, string.format("   değdiği nokta: %s%s | harpundan %.1f stud uzakta", f(nok), v.kesin and "" or " (yaklaşık)", v.uz))
        yaz(s, string.format("   nesnenin neresi: %s yüzü | ortasından %s stud | nesne boyu %s", v.yuz or "?", f(v.lp), f(bo)))
        yaz(s, string.format("   çarpma hızı %.0f stud/sn | geliş açısı %s (0 = dik) | malzeme %s", v.hiz or 0, v.aci and string.format("%.0f°", v.aci) or "?", v.mal))
        yaz(s, string.format("   nesne: %s | kontrol %s | kütle %s, harpun tarafı %s", v.anc and "SABİT" or "serbest", v.own == nil and "?" or v.own and "SENDE" or "sunucuda", f(v.km or 0), f(v.hm or 0)))
        X.ekle("HARPUN", "H" .. h.no .. " " .. h.m.Name, "DEĞDİ: " .. v.tur .. " | " .. v.ad .. " | " .. f(nok)); add("HARPUN DEGDI | atis " .. s.no .. " | " .. v.tur .. " | " .. v.ad .. " | nokta " .. f(nok))
        local m = modelOf(p); if m and not K.by[m] then pcall(K.ekle, m) end
        Z.nokta(s)
        return true
    end
    -- ekranda isaret: kirmizi = degdigi yer, sari = gittigi yol (sadece senin ekraninda)
    Z.nokta = function(s)
        if not Z.isaret then return end
        local function top(ad, cf, b, r) local a = Instance.new("SphereHandleAdornment"); a.Adornee = ad; a.CFrame = cf; a.Radius = b; a.Color3 = r; a.AlwaysOnTop = true; a.ZIndex = 2; a.Transparency = 0.2; a.Parent = W.gui; s.g[#s.g + 1] = a end
        pcall(function()
            local z = WS:FindFirstChildOfClass("Terrain"); if s.v then top(s.v.p:IsA("Terrain") and z or s.v.p, s.v.p:IsA("Terrain") and CFrame.new(s.v.nok) or CFrame.new(s.v.lp), 0.5, Color3.fromRGB(255, 60, 60)) end
            if z then local ad = math.max(1, math.floor(#s.yol / 30)); for i = 1, #s.yol, ad do top(z, CFrame.new(s.yol[i]), 0.16, Color3.fromRGB(255, 215, 80)) end end
        end)
        Z.g = Z.g or {}; Z.g[#Z.g + 1] = s; if #Z.g > 5 then local e = table.remove(Z.g, 1); for _, a in ipairs(e.g) do pcall(function() a:Destroy() end) end; e.g = {} end
    end
    Z.temiz = function() for _, s in ipairs(Z.g or {}) do for _, a in ipairs(s.g) do pcall(function() a:Destroy() end) end; s.g = {} end; Z.g = {} end
    local function basla(h, n, p)
        h.n = h.n + 1
        local s = {no = #Z.A + 1, h = 0, H = h, t = n, sn = n - W.t0, b = h.r, p = h.u.Position, l = {}, g = {}, yol = {h.r}, mx = 0, mh = 0, ip0 = h.ip and read(h.ip, "Length")}
        Z.A[#Z.A + 1] = s; h.s = s; h.ilk = h.ilk or {}
        -- hangi istek / tus atesledi
        local seb
        for i = #K.RQ, math.max(1, #K.RQ - 40), -1 do local r = K.RQ[i]; if n - r.t > 2 then break end for _, m in ipairs(r.l) do if m == h.m then seb = string.format("istek #%d %s (%s), %.2f sn önce", r.id, r.tool, r.who, n - r.t) break end end if seb then break end end
        local b = Y.bs[#Y.bs]; if b and n - b[1] < 1.5 then seb = (seb and seb .. " | " or "") .. b[2] .. string.format(", %.2f sn önce", n - b[1]) end
        local me = hrp(); local bk = h.pp.CFrame.LookVector
        s.bas = string.format("ATIŞ %d | %.2f sn | H%d %s", s.no, s.sn, h.no, h.m.Name)
        yaz(s, "ateşleyen: " .. (seb or "istek görülmedi (sunucu / başka blok tetikledi)"))
        local tu = W.V.blokTus(h.m); if tu then yaz(s, "bu harpunun tuşu: " .. tu) end
        yaz(s, string.format("çıktığı yer %s | harpun %s, %s", f(h.r), h.pp.Anchored and "SABİT" or "serbest", own(h.pp) == "SENDE" and "kontrol sende" or "kontrol sunucuda"))
        if me then yaz(s, string.format("sen %s (harpundan %.0f stud) | tuşlar %s", f(me.Position), (me.Position - h.r).Magnitude, (function() local k = {}; for x in pairs(W.keys) do k[#k + 1] = x end; table.sort(k); return #k > 0 and table.concat(k, "+") or "yok" end)())) end
        X.ekle("HARPUN", "H" .. h.no .. " " .. h.m.Name, "ATEŞLENDİ | " .. (seb or "istek görülmedi")); add("HARPUN ATESLENDI | " .. s.bas .. " | " .. (seb or "-"))
    end
    local function bitti(h, n, neden)
        local s = h.s; h.s = nil; if not s then return end
        s.sure = n - s.t; s.bit = neden
        if s.yon then yaz(s, string.format("yön %s | en hızlı %.0f stud/sn | en uzak %.1f stud", f(s.yon), s.mh, s.mx)) end
        local v = s.v
        if v then
            if v.ch then yaz(s, v.ch) end
            local hy = v.hy or 0
            if v.y and v.y > 0.5 then yaz(s, string.format("sonra: nesne %.1f stud oynadı (%s)", v.y, v.cek and v.cek > 0.5 and "HARPUNA DOĞRU ÇEKİLDİ" or v.cek and v.cek < -0.5 and "harpundan UZAKLAŞTI" or "yana / kararsız")) else yaz(s, "sonra: nesne yerinden oynamadı" .. (v.anc and " (sabit)" or "")) end
            if hy > 0.5 then yaz(s, string.format("sonra: harpunun olduğu taraf %.1f stud oynadı%s", hy, v.hcek and v.hcek > 0.5 and ", NESNEYE DOĞRU ÇEKİLDİN" or "")) end
        else yaz(s, "BOŞA GİTTİ: hiçbir şeye değdiği görülmedi") end
        if s.ip1 then yaz(s, string.format("ip boyu: başta %s, en uzun %s, sonda %s", f(s.ip0 or 0), f(s.ipm or 0), f(s.ip1))) end
        yaz(s, string.format("bitti: %s, toplam %.2f sn", neden, s.sure))
        if not v then Z.nokta(s) end
        add("HARPUN BITTI | atis " .. s.no .. " | " .. neden .. (v and " | degdi: " .. v.ad or " | bosa gitti"))
        X.ekle("HARPUN", "H" .. h.no .. " " .. h.m.Name, (v and "değdi: " .. v.ad or "boşa gitti") .. " | " .. neden)
    end
    local function izle(h, s, n, dt)
        local u = h.u; local p = u.Position; local d = p - s.p
        s.w = s.w or {}; local q0 = s.w; q0[#q0 + 1] = {n, p}; while #q0 > 2 and n - q0[1][1] > 0.13 do table.remove(q0, 1) end   -- hiz: son 0.13 sn ortalamasi (ag takilmasi yaniltmasin)
        local hz = #q0 > 1 and n > q0[1][1] and (p - q0[1][2]).Magnitude / (n - q0[1][1]) or 0
        local uz = (p - s.b).Magnitude; s.mx = math.max(s.mx, uz)
        if not s.v then
            if d.Magnitude > 0.05 then s.yn = d; if not s.yon and uz > 1 then s.yon = (p - s.b).Unit end; if hz > 5 and hz < 5000 and uz >= s.mx - 0.01 then s.ho = math.max(s.h, hz); s.mh = math.max(s.mh, hz) end end
            -- 1) kaynak / ip  2) temas  3) ani durma
            local q, j = bagli(h)
            if q then s.p = p; degdi(h, s, q, "SAPLANDI, oraya bağlandı", j)
            elseif s.dk and n - s.dk[#s.dk][1] < 0.2 and uz > 1 then local e = s.dk[#s.dk]; s.p = p; s.dk = nil; degdi(h, s, e[2], "temas etti") 
            elseif s.h > 15 and hz < s.h * 0.25 and uz > 1.5 then s.dur = s.dur or n
                if n - s.dur >= 0.08 and not s.dy then s.dy = true; s.p = p; if not degdi(h, s, nil, "aniden durdu (yüzeye çarptı)") then yaz(s, string.format("+%.2f sn havada durdu: %s (yakınında yüzey yok, ip bitmiş olabilir)", n - s.t, f(p))) end end
            else s.dur = nil; if hz > s.h * 0.5 then s.dy = nil end end
            if not s.v and not s.dur then s.h = hz end
        else   -- degdikten sonra
            local v = s.v; local q = v.p
            if q.Parent then
                local y = q.Position - v.p0; if not v.y or y.Magnitude > v.y then v.y = y.Magnitude; local e = v.h0 - v.p0; if e.Magnitude > 0.1 then v.cek = y:Dot(e.Unit) end end
                local hy = h.pp.Position - v.h0; if not v.hy or hy.Magnitude > v.hy then v.hy = hy.Magnitude; local e = v.p0 - v.h0; if e.Magnitude > 0.1 then v.hcek = hy:Dot(e.Unit) end end
                local o; pcall(function() o = isnetworkowner(q) end); if o ~= nil and v.own ~= nil and o ~= v.own and not v.ch then v.ch = string.format("+%.2f sn nesnenin kontrolü değişti: %s", n - s.t, o and "SANA GELDİ" or "sunucuya gitti") end
                if q.Anchored ~= v.anc and not v.ac then v.ac = true; yaz(s, string.format("+%.2f sn nesnenin sabiti %s", n - s.t, q.Anchored and "kapandı (sabitlendi)" or "AÇILDI")) end
            elseif not v.yok then v.yok = true; yaz(s, string.format("+%.2f sn değdiği nesne YOK OLDU", n - s.t)) end
        end
        s.p = p
        if h.ip and h.ip.Parent then local b = read(h.ip, "Length"); if type(b) == "number" then s.ip1 = b; s.ipm = math.max(s.ipm or 0, b) end end
        if n - (s.ty or 0) > 0.05 and (not s.v or n - s.v.t < 3) then s.ty = n; if #s.yol < 400 and not s.v then s.yol[#s.yol + 1] = p end; if #Z.C < 60000 then Z.C[#Z.C + 1] = string.format("%d;%.3f;%.2f;%.2f;%.2f;%.1f;%.2f;%s", s.no, n - W.t0, p.X, p.Y, p.Z, hz, uz, s.ip1 and string.format("%.2f", s.ip1) or "") end end
    end
    Z.kare = function(dt)
        if not W.A.harpun then return end
        local n = os.clock()
        if n - Z.tt > 1 then Z.tt = n
            for _, h in ipairs(Z.H) do if not h.s and not h.bit and h.u.Parent then h.ilk = {}; pcall(function() for _, j in ipairs(h.u:GetJoints()) do for _, p in ipairs(joined(j)) do if p then h.ilk[p] = true end end end end) end end   -- atistan once zaten bagli olanlar
            for m, p in pairs(K.bl) do if not Z.by[m] then Z.ekle(m, p) end end
            for _, t in ipairs(K.T) do if not t.bitti and not Z.by[t.o] and t.o:IsA("Model") then Z.ekle(t.o) end end   -- elle secilen harpun
        end
        for i = #Z.H, 1, -1 do local h = Z.H[i]
            if not h.bit then
                if not h.m.Parent or not h.pp.Parent or not h.u.Parent then if h.s then bitti(h, n, "harpun ya da ucu yok oldu") end h.bit = true
                else
                    local r = h.pp.CFrame:PointToObjectSpace(h.u.Position)
                    if not h.r0 or h.pp.Size ~= h.sz then if n - h.t > 0.5 and not h.s then h.r0 = r; h.sz = h.pp.Size end   -- boyutlandirma atis sanilmasin
                    else
                        local uz = (r - h.r0).Magnitude
                        if not h.s then h.r = h.pp.CFrame * h.r0; if uz > 1 then h.ks = (h.ks or 0) + 1; if h.ks >= 2 then h.ks = 0; basla(h, n); izle(h, h.s, n, dt) end else h.ks = 0 end
                        else
                            izle(h, h.s, n, dt)
                            if h.s and uz < 0.6 then h.gr = (h.gr or 0) + 1; if h.gr >= 3 then h.gr = nil; bitti(h, n, "uç harpuna geri döndü") end else h.gr = nil end
                        end
                    end
                end
            end
        end
    end
    Z.satir = function(s)   -- listede tek satir
        local v = s.v; return string.format("#%d %6.1f sn H%d %s -> %s", s.no, s.sn, s.H.no, s.H.m.Name, v and v.tur .. ": " .. v.ad .. " | " .. (v.yuz and v.yuz .. " yüzü | " or "") .. string.format("%.0f stud", v.uz) or s.bit and string.format("boşa gitti (%.0f stud)", s.mx) or "havada")
    end
    Z.tam = function(s) return s.bas .. "\n" .. table.concat(s.l, "\n") end
    Z.rapor = function() local o = {}; for _, s in ipairs(Z.A) do o[#o + 1] = s.bas; for _, x in ipairs(s.l) do o[#o + 1] = "     " .. x end end return o end
    Z.analiz = function(o)
        if #Z.H == 0 then return end
        o[#o + 1] = ""; o[#o + 1] = string.format("■ HARPUN İSABETLERİ (%d harpun, %d atış)", #Z.H, #Z.A)
        local function w(s) o[#o + 1] = "  " .. s end
        if #Z.A == 0 then w("henüz atış olmadı") return end
        local d, t, y, hz, mz, sr, ck, hc, sb = 0, {}, {}, 0, 0, 0, 0, 0, 0
        for _, s in ipairs(Z.A) do mz = math.max(mz, s.mx); hz = math.max(hz, s.mh); local v = s.v
            if v then d = d + 1; sr = sr + v.sure; t[v.tur] = (t[v.tur] or 0) + 1; if v.yuz then y[v.yuz] = (y[v.yuz] or 0) + 1 end; if v.cek and (v.y or 0) > 0.5 and v.cek > 0.5 then ck = ck + 1 end; if v.hcek and (v.hy or 0) > 0.5 and v.hcek > 0.5 then hc = hc + 1 end; if v.nas:find("SAPLANDI", 1, true) then sb = sb + 1 end end end
        local function dok(z) local l = {}; for k, n in pairs(z) do l[#l + 1] = {k, n} end table.sort(l, function(a, b) return a[2] > b[2] end); for i, e in ipairs(l) do l[i] = e[2] .. " " .. e[1] end return table.concat(l, ", ") end
        w(string.format("isabet %d / %d | en uzak %.0f stud | en hızlı %.0f stud/sn%s", d, #Z.A, mz, hz, d > 0 and string.format(" | ortalama %.2f sn'de değdi", sr / d) or ""))
        if d > 0 then w("neye: " .. dok(t)); if next(y) then w("hangi yüz: " .. dok(y)) end; w(string.format("%d kez saplandı, %d kez nesneyi çekti, %d kez harpunun kendisi çekildi", sb, ck, hc)) end
    end
    Z.sifirla()
    Z.basla = function() Z.temiz(); Z.sifirla() end
    Z.bitir = function() for _, h in ipairs(Z.H) do if h.s then pcall(bitti, h, os.clock(), "kayıt bitti (uç hâlâ dışarıda)") end end end
    Z.kapat = function() Z.temiz() end
end

-- ---------------------------------------------------------------- v6.4: YAPI VERISI + TUS BAGLANTILARI + NOT (V) - sadece okur
-- Dosya bicimi otobuild'in .Build bicimiyle ayni: {Data = {BlokAdi = { {ID, CFrame[12], Size[3], Color, Transparency, Anchored, CanCollide, CastShadow, MValues, Binds, SecCFrame} }}, AutoBuild_Version}
local V = {}; W.V = V
do
    local K, X, Y = W.K, W.X, W.Y
    local HS = game:GetService("HttpService")
    local function now() return os.clock() - W.t0 end
    local function sirali(t, fn) local l = {}; for k, v in pairs(t) do l[#l + 1] = {k, v} end table.sort(l, fn) return l end
    local BK = {BindUp = "ileri / aç", BindDown = "geri / kapat", BindLeft = "sol", BindRight = "sağ", BindFire = "çalıştır", BindActivate = "çalıştır", BindForward = "ileri", BindBackward = "geri"}
    V.sifirla = function() V.tb = {}; V.tl = {}; V.ilk = nil; V.son = nil; V.fk = nil; V.nt = {}; V.tt = 0; V.imza = {} end
    V.tusAd = function(k)
        if type(k) ~= "number" or k < 0 then return "tuş yok" end
        if not V.ta then V.ta = {}; pcall(function() for _, e in ipairs(Enum.KeyCode:GetEnumItems()) do V.ta[e.Value] = e.Name end end) end
        return V.ta[k] or "tuş " .. k
    end
    V.arsa = function()
        for _, z in ipairs(WS:GetChildren()) do if z:IsA("BasePart") then local tc = z:FindFirstChild("TeamColor"); if tc and read(tc, "Value") ~= nil and tc.Value == read(LP, "TeamColor") then return z end end end
    end
    -- ===== TUS BAGLANTILARI: Bind* degeri bagli blokta durur; icinde tus (DefaultInputKeyCode), hangi kontrolden geldigi ControllerRef'te =====
    local function kontroller(l, o)
        for _, c in ipairs(o) do if c:IsA("ObjectValue") and c.Name:sub(1, 13) == "ControllerRef" then local v = read(c, "Value"); if typeof(v) == "Instance" then l[#l + 1] = v end end end
    end
    V.baglar = function(m)   -- {ad, tuslar{}, eylem, kontroller{}}
        local o, kl, ch = {}, {}, m:GetChildren()
        kontroller(kl, ch); local pp = m:FindFirstChild("PPart"); if pp then kontroller(kl, pp:GetChildren()) end
        for _, b in ipairs(ch) do if b.Name:sub(1, 4) == "Bind" and b.Name ~= "Bind" and (b:IsA("IntValue") or b:IsA("NumberValue")) then
            local t, ey, k2, g = {}, nil, {}, {}
            for _, c in ipairs(b:GetChildren()) do
                if c.Name == "DefaultInputKeyCode" then local v = read(c, "Value"); if type(v) == "number" and v > 0 and not g[v] then g[v] = true; t[#t + 1] = v end elseif c.Name == "ActionName" then ey = read(c, "Value") end
            end
            kontroller(k2, b:GetChildren()); for _, x in ipairs(kl) do k2[#k2 + 1] = x end
            o[#o + 1] = {ad = b.Name, v = read(b, "Value"), t = t, ey = ey ~= "" and ey or nil, k = k2}
        end end
        return o
    end
    V.bagYaz = function(b)
        local t, k, g = {}, {}, {}; for i, x in ipairs(b.t) do t[i] = V.tusAd(x) end
        for _, x in ipairs(b.k) do if not g[x] then g[x] = true; k[#k + 1] = x.Name end end
        return string.format("%s: %s%s | %s", b.ey or BK[b.ad] or b.ad, #t > 0 and table.concat(t, " ya da ") or "tuş yazmıyor", type(b.v) == "number" and b.v > 0 and #b.t == 0 and " (değer " .. V.tusAd(b.v) .. ")" or "", #k > 0 and "kontrol: " .. table.concat(k, ", ") or "kontrole bağlı değil")
    end
    V.tusBak = function(ilk)   -- 5 sn'de bir: yeni / degisen baglanti
        local r = folder(); if not r then return end
        local atla, tb = {}, {}; local n = 0
        for _, m in ipairs(r:GetChildren()) do if not atla[m.Name] then
            local b = V.baglar(m)
            if #b == 0 then if m.Name:sub(-5) == "Block" then atla[m.Name] = true end   -- malzeme blogunda baglanti olmaz, hepsi tek tek bakilmaz
            else
                tb[m] = b; n = n + 1; local s = {}; for i, x in ipairs(b) do s[i] = V.bagYaz(x) end; local im = table.concat(s, " ; ")
                if V.imza[m] ~= im then if not ilk and V.imza[m] then X.ekle("TUŞ BAĞI", m.Name, im); add("TUS BAGLANTISI DEGISTI | " .. nameOf(m) .. " | " .. im) end V.imza[m] = im end
            end
        end end
        V.tb = tb; V.nb = n
        -- tustan bloga: W -> 4 Motor ileri
        local g = {}; for m, bl in pairs(tb) do for _, b in ipairs(bl) do if #b.k > 0 then for _, t in ipairs(b.t) do local a = V.tusAd(t); g[a] = g[a] or {}; local k = m.Name .. " " .. (b.ey or BK[b.ad] or b.ad); g[a][k] = (g[a][k] or 0) + 1 end end end end
        V.tl = g
    end
    V.tusSatir = function() local o = {}; for _, e in ipairs(sirali(V.tl, function(a, b) return a[1] < b[1] end)) do local t = {}; for _, x in ipairs(sirali(e[2], function(a, b) return a[2] > b[2] end)) do t[#t + 1] = x[2] .. " " .. x[1] end; o[#o + 1] = e[1] .. " -> " .. table.concat(t, ", ") end return o end
    V.blokTus = function(m) local b = V.tb[m] or V.baglar(m); local o = {}; for i, x in ipairs(b) do o[i] = V.bagYaz(x) end return #o > 0 and table.concat(o, " ; ") or nil end
    -- ===== YAPI =====
    local AYAR = {HingeConstraint = {"ActuatorType", "TargetAngle", "CurrentAngle", "AngularSpeed", "AngularVelocity", "ServoMaxTorque", "MotorMaxTorque", "LowerAngle", "UpperAngle", "LimitsEnabled"}, PrismaticConstraint = {"ActuatorType", "TargetPosition", "CurrentPosition", "Speed", "ServoMaxForce", "LowerLimit", "UpperLimit"}, RopeConstraint = {"Length", "Restitution"}, SpringConstraint = {"FreeLength", "Stiffness", "Damping", "CurrentLength"}, RodConstraint = {"Length"}, CylindricalConstraint = {"ActuatorType", "TargetPosition", "AngularVelocity", "MotorMaxTorque"}}
    local function degerler(o, nv, sv)
        for _, c in ipairs(o:GetChildren()) do if c:IsA("ValueBase") and c.Name:sub(1, 4) ~= "Bind" then local v = read(c, "Value"); local t = typeof(v); if t == "boolean" or t == "number" and v == v and math.abs(v) < 1e300 then nv[c.Name] = v elseif t == "string" and v ~= "" then sv[c.Name] = v end end end
    end
    local function sayilar(cf) local l = {cf:GetComponents()}; for i = 1, #l do local x = l[i]; l[i] = x == x and math.abs(x) < 1e300 and math.floor(x * 1e6 + 0.5) / 1e6 or 0 end return l end
    V.oku = function(bekle)   -- otobuild'in kaydettigi her veri + fazlasi
        local r, z = folder(), V.arsa(); if not r then return nil, "blok klasörü yok" end
        local L, id, n = {}, {}, 0
        for _, m in ipairs(r:GetChildren()) do
            local p = m:FindFirstChild("PPart")
            if p and p:IsA("BasePart") and p.Position.Magnitude < 1e6 then
                n = n + 1; if bekle and n % 150 == 0 then task.wait() end
                local e = {id = n, m = m, n = m.Name, p = p.Position, cf = z and z.CFrame:ToObjectSpace(p.CFrame) or p.CFrame, w = p.CFrame, s = p.Size, a = p.Anchored, cc = p.CanCollide, tr = p.Transparency, sh = read(p, "CastShadow") ~= false, col = p.Color, mat = read(p, "Material") and read(p, "Material").Name or "?", nv = {}, sv = {}, at = {}, ay = {}}
                if m.Name:sub(-5) ~= "Block" then for _, d in ipairs(m:GetChildren()) do if d:IsA("BasePart") and d ~= p and d.Transparency < 1 then e.tr = d.Transparency break end end end
                degerler(m, e.nv, e.sv); degerler(p, e.nv, e.sv)
                pcall(function() for k, v in pairs(m:GetAttributes()) do e.at[k] = type(v) == "table" and "?" or (type(v) == "number" or type(v) == "boolean" or type(v) == "string") and v or f(v) end end)
                if m.Name:find("Piston") then e.nv.LastDirection = e.at.Forward == true and 1 or 0 end
                if m.Name:sub(-5) ~= "Block" then   -- ozel blok: mentese, ip, yay ayarlari ve ikinci parca
                    for _, d in ipairs(m:GetDescendants()) do local a = AYAR[d.ClassName]; if a then local t = {}; for _, k in ipairs(a) do local v = read(d, k); if v ~= nil then t[#t + 1] = k .. "=" .. f(v) end end; e.ay[#e.ay + 1] = d.ClassName .. " " .. d.Name .. " (" .. table.concat(t, ", ") .. ")"; if #e.ay > 12 then break end end end
                    local s2 = m:FindFirstChild("SecondaryPart", true); if s2 then local q = s2:IsA("BasePart") and s2 or s2:IsA("Model") and (read(s2, "PrimaryPart") or s2:FindFirstChildWhichIsA("BasePart", true)); if q then e.s2 = z and z.CFrame:ToObjectSpace(q.CFrame) or q.CFrame end end
                    e.b = V.baglar(m); if #e.b == 0 then e.b = nil end
                end
                pcall(function() e.km = p.AssemblyMass; e.kt = p.Mass end); pcall(function() e.own = isnetworkowner(p) end)
                L[n] = e; id[m] = e
            end
        end
        for _, e in ipairs(L) do for _, b in ipairs(e.b or {}) do for _, k in ipairs(b.k) do local c = id[k]; if c then c.bn = c.bn or {}; c.bn[#c.bn + 1] = {e.id, b.ad, b.t[1] or b.v or -1} end end end end
        return {L = L, id = id, z = z, t = now(), n = n}
    end
    V.build = function(q)   -- otobuild bicimi
        local D = {}
        for _, e in ipairs(q.L) do
            local t = D[e.n] or {}; D[e.n] = t
            t[#t + 1] = {ID = e.id, CFrame = sayilar(e.cf), Size = {e.s.X, e.s.Y, e.s.Z}, Color = string.format("%02x%02x%02x", math.floor(e.col.R * 255 + 0.5), math.floor(e.col.G * 255 + 0.5), math.floor(e.col.B * 255 + 0.5)), Transparency = e.tr == e.tr and e.tr or 0, Anchored = e.a, CanCollide = e.cc, CastShadow = e.sh, MValues = next(e.nv) and e.nv or nil, Binds = e.bn, SecCFrame = e.s2 and sayilar(e.s2) or nil}
        end
        return {Data = D, AutoBuild_Version = "v1"}
    end
    V.detay = function(e)   -- tek blogun butun verisi
        local o = {string.format("#%d %s", e.id, e.n), "yer (dünya) " .. f(e.p) .. " | arsaya göre " .. f(e.cf.Position), "dönüş (derece) " .. (function() local ok, a, b, c = pcall(function() return e.cf:ToOrientation() end); return ok and a and string.format("%.1f / %.1f / %.1f", math.deg(a), math.deg(b), math.deg(c)) or "?" end)(), "boyut " .. f(e.s) .. " | renk " .. f(e.col) .. " | malzeme " .. e.mat .. " | saydamlık " .. f(e.tr),
            string.format("sabit %s | çarpışma %s | gölge %s | kütle %s (bağlı grup %s) | kontrol %s", e.a and "EVET" or "hayır", e.cc and "var" or "yok", e.sh and "var" or "yok", f(e.kt or 0), f(e.km or 0), e.own == nil and "?" or e.own and "SENDE" or "sunucuda")}
        local function dok(ad, t) local l = {}; for k, v in pairs(t) do l[#l + 1] = k .. " = " .. tostring(v) end; if #l > 0 then table.sort(l); o[#o + 1] = ad .. ": " .. table.concat(l, ", ") end end
        dok("değerler", e.nv); dok("yazılar", e.sv); dok("öznitelikler", e.at)
        for _, a in ipairs(e.ay) do o[#o + 1] = "ayar: " .. a end
        for _, b in ipairs(e.b or {}) do o[#o + 1] = "tuş: " .. V.bagYaz(b) end
        if e.bn then local t = {}; for _, b in ipairs(e.bn) do t[#t + 1] = "#" .. b[1] .. " " .. b[2] end; o[#o + 1] = "bu kontrole bağlı " .. #e.bn .. " bağ: " .. table.concat(t, ", ", 1, math.min(40, #t)) end
        return table.concat(o, "\n")
    end
    V.sayim = function(q) local g, s, k, b = {}, 0, 0, 0; for _, e in ipairs(q.L) do g[e.n] = (g[e.n] or 0) + 1; if e.a then s = s + 1 end; if e.own and not e.a then k = k + 1 end; if e.b then b = b + 1 end end; local t = {}; for _, x in ipairs(sirali(g, function(a, c) return a[2] > c[2] end)) do t[#t + 1] = x[2] .. " " .. x[1] end return string.format("%d blok | %d sabit | %d blokun kontrolü sende | %d blokta tuş bağlantısı", q.n, s, k, b), t end
    V.fark = function(a, b)   -- kayit basi -> sonu
        local o, n = {}, {kay = 0, yeni = 0, oyn = 0, sb = 0, bag = 0, diger = 0}
        local function w(k, s) n[k] = n[k] + 1; if #o < 400 then o[#o + 1] = s end end
        for _, e in ipairs(a.L) do local y = b.id[e.m]
            if not y then w("kay", "KAYIP  #" .. e.id .. " " .. e.n .. " | yeri " .. f(e.p)) else
                local d = (y.p - e.p).Magnitude; if d > 0.5 then w("oyn", string.format("OYNADI #%d %s | %.1f stud | %s -> %s", e.id, e.n, d, f(e.p), f(y.p))) end
                if e.a ~= y.a then w("sb", "SABİT  #" .. e.id .. " " .. e.n .. (y.a and " | sabitlendi" or " | sabiti açıldı")) end
                if (e.s - y.s).Magnitude > 0.01 then w("diger", "BOYUT  #" .. e.id .. " " .. e.n .. " | " .. f(e.s) .. " -> " .. f(y.s)) end
                if e.cc ~= y.cc then w("diger", "ÇARPIŞMA #" .. e.id .. " " .. e.n .. (y.cc and " | açıldı" or " | kapandı")) end
                for k, v in pairs(y.nv) do if e.nv[k] ~= v then w("diger", "DEĞER  #" .. e.id .. " " .. e.n .. " | " .. k .. ": " .. tostring(e.nv[k]) .. " -> " .. tostring(v)) end end
                local p, q = {}, {}; for i, x in ipairs(e.b or {}) do p[i] = V.bagYaz(x) end; for i, x in ipairs(y.b or {}) do q[i] = V.bagYaz(x) end; p = table.concat(p, ";"); q = table.concat(q, ";"); if p ~= q then w("bag", "TUŞ    #" .. e.id .. " " .. e.n .. " | " .. q) end
            end
        end
        for _, e in ipairs(b.L) do if not a.id[e.m] then w("yeni", "YENİ   #" .. e.id .. " " .. e.n .. " | yeri " .. f(e.p)) end end
        return o, string.format("kayıp %d, yeni %d, yerinden oynayan %d, sabiti değişen %d, tuşu değişen %d, başka %d", n.kay, n.yeni, n.oyn, n.sb, n.bag, n.diger)
    end
    V.yaz = function(q, ad)   -- dosyalar: .Build (otobuild) + okunur liste
        local ok, e = pcall(function() WF(ad .. ".Build", HS:JSONEncode(V.build(q))) end)
        local o = {"YAPI | " .. os.date("%d.%m.%Y %H:%M:%S") .. " | arsa " .. (q.z and q.z.Name or "bulunamadı (konumlar dünya konumu)")}; local a, t = V.sayim(q); o[2] = a; o[3] = table.concat(t, ", "); o[4] = ""
        for _, s in ipairs(V.tusSatir()) do o[#o + 1] = "TUŞ " .. s end; o[#o + 1] = ""
        for _, x in ipairs(q.L) do o[#o + 1] = (V.detay(x):gsub("\n", "\n    ")) end
        pcall(function() WF(ad .. ".txt", table.concat(o, "\n")) end)
        return ok, e
    end
    V.kaydet = function() local q, e = V.oku(true); if not q then return nil, e end; V.tusBak(true); V.sk = q; local ad = "yapi_" .. os.date("%Y%m%d_%H%M%S"); local ok, er = V.yaz(q, ad); return ok and ad or nil, er or q.n end
    -- ===== NOT =====
    V.not_ = function(t, s)   -- t: notun ani
        s = tostring(s or ""):gsub("[\r\n]+", " "):sub(1, 300); if s:gsub("%s", "") == "" then return end
        local me = hrp(); local n = {t = t, s = s, p = me and me.Position, e = {}}; V.nt[#V.nt + 1] = n
        X.A[#X.A + 1] = {t = t, tur = "NOT", ad = "senin notun", s = s, no = 0}; table.sort(X.A, function(a, b) return a.t < b.t end)
        add(string.format("################ NOT %d (an %.2f sn) | %s", #V.nt, t, s)); addR(string.format("################ NOT %d (an %.2f sn) | %s", #V.nt, t, s))
        note("Not kaydedildi")
    end
    V.notlar = function()   -- rapora: notun cevresinde ne oldu
        local o = {}
        for i, n in ipairs(V.nt) do
            o[#o + 1] = string.format("NOT %d | %.2f sn | sen %s | %s", i, n.t, n.p and f(n.p) or "?", n.s)
            local g = {}; for _, a in ipairs(X.A) do if a.tur ~= "NOT" and a.tur ~= "SES" and a.tur ~= "ANİMASYON" and a.t >= n.t - 3 and a.t <= n.t + 1.5 then g[#g + 1] = string.format("      %+.2f sn %s %s | %s", a.t - n.t, a.tur, a.ad, tostring(a.s):sub(1, 140)) end end
            for j = math.max(1, #g - 24), #g do o[#o + 1] = g[j] end
            if #g == 0 then o[#o + 1] = "      o sırada başka olay yok" end
        end
        return o
    end
    V.analiz = function(o)
        local function w(s) o[#o + 1] = "  " .. s end
        local t = V.tusSatir(); if #t > 0 or (V.nb or 0) > 0 then o[#o + 1] = ""; o[#o + 1] = "■ TUŞ BAĞLANTILARI (" .. (V.nb or 0) .. " bağlanabilir blok)"; for i = 1, math.min(25, #t) do w(t[i]) end; if #t == 0 then w("hiçbiri bir kontrole bağlı değil") end end
        local q = V.son or V.ilk; if q then o[#o + 1] = ""; o[#o + 1] = "■ YAPI"; local a, l = V.sayim(q); w(a); w(table.concat(l, ", ", 1, math.min(12, #l))); if V.fs then w("kayıt başından sonuna: " .. V.fs) end end
    end
    V.kare = function() if not W.A.tus then return end local n = os.clock(); if n - V.tt > 5 then V.tt = n; V.tusBak(V.ilkT); V.ilkT = false end end
    V.sifirla()
    V.basla = function()
        V.sifirla(); V.ilkT = true; V.fs = nil
    end
    V.ac = function()   -- ayar acilinca: yapinin ilk hali
        if V.ilk then return end
        task.spawn(function() task.wait(1.5); if W.on then local ok, q = pcall(V.oku, true); if ok and q and W.on then V.ilk = q; pcall(V.yaz, q, "11_yapi_bas"); add("YAPI OKUNDU | " .. (V.sayim(q))) elseif not ok then add("YAPI HATASI: " .. tostring(q)) end end end)
    end
    V.bitir = function() if W.A.tus then pcall(V.tusBak, true) end; if not W.A.yapi then return end; local q = V.oku(false); if q then V.son = q; V.yaz(q, "11_yapi_son"); if V.ilk then V.fk, V.fs = V.fark(V.ilk, q) end end end
end

-- ---------------------------------------------------------------- v4.5: SCRIPT ANALIZI (S): calistirdigin script NE YAPIYOR - sadece okur
-- Nasil: executor'un ortak listesindeki (getgenv) fonksiyonlarin onune ince bir sarmalayici konur: kaydeder, asil fonksiyonu AYNEN cagirir. Kapatinca geri alinir.
-- Oyunun kendi scriptlerine ve fonksiyonlarina dokunmaz. Scriptin kodunu cozmez / kaydetmez; sadece yaptigi isleri yazar. Adres icindeki anahtarlar gizlenir.
local S = {}; W.SC = S
do
    local K, X, Y = W.K, W.X, W.Y
    local info = debug and debug.info
    local cc = newcclosure or function(x) return x end
    local function now() return os.clock() - W.t0 end
    local function kisa(s, n) s = tostring(s); return #s > n and s:sub(1, n) .. "..." or s end
    local function sirali(t, fn) local l = {}; for k, v in pairs(t) do l[#l + 1] = {k, v} end table.sort(l, fn) return l end
    local BIZ = setmetatable({}, {__mode = "k"})   -- kendi fonksiyonlarimiz: cagiran sayilmaz
    local KEND; pcall(function() KEND = info(1, "s") end)
    local ozel = type(KEND) == "string" and KEND:find("MRLUK", 1, true) ~= nil   -- kaynak adimiz bize ozel mi
    S.hata = {}; S.acik = {}
    S.sifirla = function() S.g = {}; S.L = {}; S.nq = {}; S.nes = {}; S.cn = {}; S.yz = {}; S.bag = {}; S.gov = {}; S.ngov = 0; S.kad = {}; S.fr = 0; S.once = nil; S.fs = nil;  S.atla = nil; S.nyz = nil; S.tb = 0; S.uy = {}; S.say = 0; S.sn = nil end
    S.sifirla()
    -- ===== kim cagirdi =====
    S.kim = function()
        if not info then return "?", 0 end
        for l = 2, 18 do
            local ok, a, b, fn = pcall(info, l, "slf")
            if not ok or not a then break end
            if a ~= "[C]" and not BIZ[fn] and not (H.KEN and H.KEN[fn]) then return a, b or 0 end
        end
        return "?", 0
    end
    S.ad = function(r) if S.kad[r] then return S.kad[r] end if r == "?" then return "bilinmeyen script" end local s = r:gsub("^%[string \"", ""):gsub("\"%]$", ""):gsub("[\r\n]+", " "); return kisa(s, 48) end
    -- ===== kayit: ayni is tek satirda sayilir =====
    S.olay = function(r, k, yazi, sat, tt)
        S.say = S.say + 1
        local g = S.g[r]; if not g then g = {t0 = now(), l = {}, by = {}, r = r}; S.g[r] = g end
        local e = g.by[k]
        if not e then if #g.l >= 1500 then return end e = {t = tt or now(), n = 0, y = yazi, sat = sat, no = S.say}; g.by[k] = e; g.l[#g.l + 1] = e end
        e.n = e.n + 1; e.son = now()
        if e.n <= 2 then
            if #S.L < 5000 then S.L[#S.L + 1] = {now(), r, yazi, sat} end
            X.ekle("SCRIPT", S.ad(r), yazi); add("SCRIPT | " .. S.ad(r) .. " | " .. yazi .. (sat and sat > 0 and " | satir " .. sat or ""))
        end
        return e
    end
    S.uyar = function(r, s) if S.uy[s] then return end S.uy[s] = r; X.ekle("DİKKAT", S.ad(r), s); add("DIKKAT | " .. S.ad(r) .. " | " .. s); note("DİKKAT: " .. s) end
    -- bir karede kac kez, karelerin kacinda
    S.kare = function(k, r)
        local e = S.yz[k]; if not e then if S.nyz and S.nyz > 600 then return end S.nyz = (S.nyz or 0) + 1; e = {n = 0, kr = 0, f0 = H.fr, r = r}; S.yz[k] = e end
        e.n = e.n + 1; if e.sf ~= H.fr then e.sf = H.fr; e.kr = e.kr + 1 end
        return e
    end
    -- ===== INTERNET =====
    S.ortu = function(u)   -- adresteki gizli anahtarlar yazilmaz
        u = tostring(u)
        u = u:gsub("(api/webhooks/%d+)/[^/%?]+", "%1/(gizli)")
        u = u:gsub("://[^/@]+@", "://(gizli)@")
        u = u:gsub("([%?&][^=&]+=)[^&]+", "%1(gizli)")
        return kisa(u, 200)
    end
    local function boy(n) return n >= 1048576 and string.format("%.1f MB", n / 1048576) or n >= 1024 and string.format("%.1f KB", n / 1024) or n .. " bayt" end
    local function gk(s) return #s .. "|" .. s:sub(1, 80) .. "|" .. s:sub(-40) end
    S.net = function(r, sat, u, yon, govde)   -- istek cikti
        u = type(u) == "string" and u or "?"
        local ev = u:match("^%w+://([^/%?]+)") or "?"; ev = ev:gsub("^.*@", "")
        local e = {u = S.ortu(u), ad = (u:gsub("%?.*$", ""):match("([^/]+)/*$") or ev), r = r, t = now()}
        yon = type(yon) == "string" and yon:upper() or "GET"
        local yolla = yon ~= "GET" and yon ~= "HEAD" or type(govde) == "string" and #govde > 0
        S.olay(r, "net " .. yon .. e.u, (yolla and "internete VERİ YOLLADI (" .. (type(govde) == "string" and boy(#govde) or yon) .. "): " or "internetten aldı: ") .. e.u, sat)
        if type(govde) == "string" then
            local b = govde:lower(); local ic = {}
            if LP.Name and #LP.Name > 2 and b:find(LP.Name:lower(), 1, true) then ic[#ic + 1] = "Roblox adın" end
            local id = read(LP, "UserId"); if id and b:find(tostring(id), 1, true) then ic[#ic + 1] = "Roblox numaran" end
            if b:find("hwid", 1, true) or b:find("fingerprint", 1, true) then ic[#ic + 1] = "bilgisayar kimliği" end
            if b:find("roblosecurity", 1, true) or b:find("cookie", 1, true) then ic[#ic + 1] = "HESAP ÇEREZİ olabilir" end
            if #ic > 0 then S.uyar(r, "script dışarı bilgi yolluyor (" .. table.concat(ic, ", ") .. ") -> " .. ev) end
        end
        if u:find("/api/webhooks/", 1, true) then S.uyar(r, "script Discord kanalına mesaj yolluyor") end
        return e
    end
    S.netC = function(e, v)   -- cevap geldi
        if not e then return end
        local b = v; if type(v) == "table" then b = v.Body end
        if type(b) == "string" then
            e.b = #b; if S.ngov < 300 then local q = gk(b); if not S.gov[q] then S.ngov = S.ngov + 1; S.gov[q] = e end end
            S.olay(e.r, "cev " .. e.u, string.format("   cevap geldi: %s, %.1f sn sürdü%s", boy(#b), now() - e.t, type(v) == "table" and v.StatusCode and ", kod " .. tostring(v.StatusCode) or ""))
        end
    end
    -- ===== executor fonksiyonlarini sar =====
    S.sar = {}   -- ad -> {y = bizimki, ham = once ne vardi}
    local function koy(ad, y)
        local ham, asil = nil, GENV[ad]; pcall(function() ham = rawget(GENV, ad) end)
        GENV[ad] = y
        if not rawequal(GENV[ad], y) then return false end
        S.sar[ad] = {y = y, ham = ham, asil = asil}; return true
    end
    local function geri(ad)
        local s = S.sar[ad]; if not s then return end
        S.sar[ad] = nil
        pcall(function() if rawequal(GENV[ad], s.y) then GENV[ad] = s.ham; if not rawequal(GENV[ad], s.asil) then GENV[ad] = s.asil end end end)   -- baskasi degistirdiyse dokunulmaz
    end
    S.geriAl = function() for ad in pairs(table.clone(S.sar)) do geri(ad) end H.sn = nil; H.snc = nil; H.sk = nil; H.sy = nil end
    GENV.MRLUK_SCRIPT = {geri = S.geriAl}
    local function yap(grup, asil, once, sonra, bekler)   -- sarmalayici: kayit bozulsa da asil cagri aynen gider
        -- kayit isi AYRI is parcaciginda yapilir: bu fonksiyon bir kancanin icinden cagrilsa bile oyunun istegi bozulmaz
        local y; local sf, sc = -1, 0
        y = function(...)
            if not S.acik[grup] then return asil(...) end
            if sf ~= H.fr then sf = H.fr; sc = 0 end sc = sc + 1
            if sc > 200 then S.atla = (S.atla or 0) + 1; return asil(...) end   -- bir karede cok fazla: kasmasin, sadece sayilir
            local r, sat = S.kim()
            local ok, e = coroutine.resume(coroutine.create(once), r, sat, ...)
            if not sonra then return asil(...) end
            local p = table.pack(asil(...))
            coroutine.resume(coroutine.create(sonra), ok and e or nil, p, ...)
            return table.unpack(p, 1, p.n)
        end
        BIZ[y] = true; BIZ[once] = true; if sonra then BIZ[sonra] = true end
        if bekler and not S.ccY then return y end
        local z = cc(y); BIZ[z] = true; return z
    end
    local function sarF(grup, ad, once, sonra, bekler)
        local asil = GENV[ad]; if type(asil) ~= "function" or S.sar[ad] then return false end
        return koy(ad, yap(grup, asil, once, sonra, bekler))
    end
    local function sarT(grup, tn, fn, once, sonra, bekler, asilT)   -- tablo icindeki fonksiyon: tablonun kopyasi degil, ustune ince ortu
        local t = asilT or GENV[tn]; if S.sar[tn] then return false end
        local ok, asil = pcall(function() return t[fn] end); if not ok or type(asil) ~= "function" then return false end
        return koy(tn, setmetatable({[fn] = yap(grup, asil, once, sonra, bekler)}, {__index = t}))
    end
    local function reqO(r, sat, a) if type(a) ~= "table" then return end return S.net(r, sat, a.Url or a.url, a.Method or a.method, a.Body or a.body) end
    local function reqS(e, p) S.netC(e, p[1]) end
    -- yeni yuklenen bir kod bizim ortumuzu goruyor mu
    local function goruyor(ad)
        local ls = S.hamLs; if type(ls) ~= "function" then return true end
        local ok, v = pcall(function() return (ls("return " .. ad))() end)
        return not ok or rawequal(v, S.sar[ad] and S.sar[ad].y)
    end
    S.hamLs = GENV["loadstring"]
    -- ===== NESNELER =====
    local PEN = {UICorner = 1, UIStroke = 1, UIListLayout = 1, UIPadding = 1, UIGradient = 1, UIScale = 1, UIGridLayout = 1, UIAspectRatioConstraint = 1, UISizeConstraint = 1, UITextSizeConstraint = 1, UIPageLayout = 1, ScreenGui = 1, Frame = 1, TextLabel = 1, TextButton = 1, TextBox = 1, ImageLabel = 1, ImageButton = 1, ScrollingFrame = 1, CanvasGroup = 1, ViewportFrame = 1}
    S.yeniN = function(r, sat, c)
        c = tostring(c)
        local g = S.nes[r]; if not g then g = {}; S.nes[r] = g end
        local e = g[c]; if not e then e = {n = 0, t = now(), yer = {}, sat = sat, oz = {}}; g[c] = e end
        e.n = e.n + 1; if S.acik.s_kare and not PEN[c] then S.kare("yeni " .. c, r) end
        return {c = c, e = e, r = r, sat = sat, t = os.clock()}
    end
    S.yeniS = function(q, p) if q and typeof(p[1]) == "Instance" and #S.nq < 3000 then q.o = p[1]; S.nq[#S.nq + 1] = q end end
    S.nesTik = function()   -- 0.3 sn sonra: nereye kondu, ayarlari ne
        local n, kal = os.clock(), {}
        for _, q in ipairs(S.nq) do
            if n - q.t < 0.3 then kal[#kal + 1] = q else
                local o, e = q.o, q.e; local pr = read(o, "Parent"); local yr = pr and nameOf(pr) or "hiçbir yere"
                if PEN[q.c] then if q.c == "ScreenGui" then S.olay(q.r, "pencere " .. tostring(read(o, "Name")), "pencere açtı: " .. tostring(read(o, "Name")), q.sat, q.t - W.t0) end
                else
                    local ky = kisa(yr:gsub("#?%d+$", ""), 60); e.yer[ky] = (e.yer[ky] or 0) + 1
                    local t = {}; if e.n <= 20 or not next(e.oz) then for _, p in ipairs(PROPS[q.c] or {}) do local v = read(o, p); if v ~= nil and #t < 8 then t[#t + 1] = p .. "=" .. kisa(f(v), 50) end end end
                    if #t > 0 and #e.oz < 5 then e.oz[#e.oz + 1] = table.concat(t, ", ") end
                    S.olay(q.r, "nesne " .. q.c .. ky, (FORCE[q.c] and "KUVVET ekledi: " or q.c:find("Constraint") and "bağ ekledi: " or q.c:find("Weld") and "kaynak ekledi: " or "nesne yaptı: ") .. q.c .. " @ " .. yr .. (#t > 0 and " | " .. table.concat(t, ", ") or ""), q.sat, q.t - W.t0)
                    if #S.cn < 1500 then S.cn[#S.cn + 1] = {o, q.c, q.r} end
                end
            end
        end
        S.nq = kal
    end
    -- ===== HER KARE =====
    local SIN = {{"Heartbeat", "fizikten sonra"}, {"RenderStepped", "çizimden önce"}, {"Stepped", "fizikten önce"}, {"PreRender", "çizimden önce"}, {"PreAnimation", "animasyondan önce"}, {"PreSimulation", "fizikten önce"}, {"PostSimulation", "fizikten sonra"}}
    local GUI = {UIStroke = 1, UIScale = 1, UIGradient = 1, UICorner = 1, UIListLayout = 1, UIPadding = 1, BoxHandleAdornment = 1, SelectionBox = 1, BillboardGui = 1}
    local function yazdi(self, k)   -- __newindex dinleyicisi: sadece sayar
        if H.ben then return end
        local c = self.ClassName; if PEN[c] or GUI[c] then return end
        local a = c .. "." .. tostring(k); local e = S.yz[a]
        if not e or e.n < 3 or e.n % 100 == 0 then local r = S.kim(); e = S.kare(a, r); if e then e.r = r end else S.kare(a) end
    end
    local function cagirdi(m, self) if H.ben then return end local a = "çağrı " .. m; local e = S.kare(a); if e and (not e.r or e.n % 100 == 0) then e.r = S.kim() end end
    BIZ[yazdi] = true; BIZ[cagirdi] = true
    S.tara = function(ilk)   -- kim her karede calisiyor (baglantilara sadece bakilir)
        if type(getconnections) ~= "function" then return end
        local exe = isexecutorclosure or isourclosure or checkclosure
        local gor = {}
        for _, s in ipairs(SIN) do
            local ok, l = pcall(function() return getconnections(RunS[s[1]]) end)
            if ok and type(l) == "table" then for _, c in ipairs(l) do
                local ok2, fn = pcall(function() return c.Function end)
                if ok2 and type(fn) == "function" and not W.kf[fn] and not BIZ[fn] then
                    local e1 = true; if exe then local ok3, v = pcall(exe, fn); e1 = not ok3 or v == true end
                    local ok4, r, sat, ad = pcall(info, fn, "sln")
                    if e1 and ok4 and r and not (ozel and r == KEND) then
                        local k = s[1] .. "|" .. r .. "|" .. tostring(sat); gor[k] = (gor[k] or 0) + 1
                        local b = S.bag[k]; if not b then b = {s = s, r = r, sat = sat, ad = ad, t = now(), once = ilk, n = 0}; S.bag[k] = b; if not ilk then S.olay(r, "bag " .. k, "her kare çalışan iş kurdu: " .. s[1] .. " (" .. s[2] .. ")" .. (ad and ad ~= "" and " fonksiyon " .. ad or ""), sat) end end
                    end
                end
            end end
        end
        for k, b in pairs(S.bag) do local n = gor[k] or 0; if n == 0 and b.n > 0 and not b.bit then b.bit = now() elseif n > 0 then b.bit = nil end b.n = n end
    end
    S.oran = function(e) local kr = math.max(1, (e.sf or H.fr) - e.f0 + 1)   -- calistigi sure icinde
       ; return math.min(1, e.kr / kr), e.n / math.max(1, e.kr), kr end
    S.kareL = function()   -- okunur liste
        local o = {}
        for _, x in ipairs(sirali(S.yz, function(a, b) return a[2].n > b[2].n end)) do local e = x[2]; local p, kb, kr = S.oran(e)
            if #o < 120 then o[#o + 1] = {string.format("%s %s | karelerin %%%.0f'inde, kare başına %.1f kez, toplam %d | %s", kr >= 30 and p >= 0.7 and "HER KARE" or p >= 0.2 and kr >= 30 and "sık     " or "bazen   ", x[1], p * 100, kb, e.n, e.r and S.ad(e.r) or "?"), kr >= 30 and p >= 0.7, e, x[1]} end
        end
        return o
    end
    -- ===== ACILIS FARKI =====
    local function resim()
        local z = {g = {}, t = {}, e = {}, v = {}, w = {}, k = {}}
        local kk = {{"CoreGui", CoreGui}, {"PlayerGui", LP:FindFirstChildOfClass("PlayerGui")}}; pcall(function() kk[3] = {"gizli pencere yeri", gethui()} end)
        for _, r in ipairs(kk) do pcall(function() for _, g in ipairs(r[2]:GetChildren()) do if g ~= W.gui and g:IsA("LayerCollector") then z.g[g.Name] = (z.g[g.Name] or 0) + 1 end end end) end
        for _, r in ipairs({LP:FindFirstChild("Backpack"), LP.Character}) do if r then for _, t in ipairs(r:GetChildren()) do if t:IsA("Tool") then z.t[t.Name] = (z.t[t.Name] or 0) + 1 end end end end
        local function anahtar(ad, t) pcall(function() for k, v in next, t do if type(k) == "string" and not k:find("MRLUK", 1, true) and not S.sar[k] then z.e[ad .. kisa(k, 40)] = type(v) end end end) end   -- deger YAZILMAZ, sadece ad ve tur
        anahtar("", GENV); anahtar("_G.", _G); pcall(function() anahtar("shared.", shared) end)
        local hu = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid"); local L = game:GetService("Lighting")
        for _, x in ipairs({{"yürüme hızı", hu, "WalkSpeed"}, {"zıplama gücü", hu, "JumpPower"}, {"zıplama yüksekliği", hu, "JumpHeight"}, {"PlatformStand", hu, "PlatformStand"}, {"yer çekimi", WS, "Gravity"}, {"düşme sınırı", WS, "FallenPartsDestroyHeight"}, {"kamera türü", WS.CurrentCamera, "CameraType"}, {"kamera açısı", WS.CurrentCamera, "FieldOfView"}, {"en uzak kamera", LP, "CameraMaxZoomDistance"}, {"ışık", L, "Brightness"}, {"saat", L, "ClockTime"}, {"sis sonu", L, "FogEnd"}, {"gölge", L, "GlobalShadows"}}) do if x[2] then local v = read(x[2], x[3]); if v ~= nil then z.v[x[1]] = type(v) == "number" and math.floor(v * 100 + 0.5) / 100 or tostring(v) end end end
        local sr = real(LP, "SimulationRadius"); if type(sr) == "number" then z.v["kontrol alanı (SimulationRadius)"] = math.floor(sr) end
        for _, c in ipairs(WS:GetChildren()) do if not (c:IsA("Model") and Players:GetPlayerFromCharacter(c)) then z.w[c.Name] = (z.w[c.Name] or 0) + 1 end end
        if LP.Character then for _, c in ipairs(LP.Character:GetDescendants()) do if FORCE[c.ClassName] or c:IsA("Constraint") then z.k[c.ClassName] = (z.k[c.ClassName] or 0) + 1 end end end
        return z
    end
    S.fark = function()
        if not S.once then return {} end
        local a, b, o = S.once, resim(), {}
        for _, x in ipairs({{"g", "pencere"}, {"t", "alet"}, {"w", "haritada nesne"}, {"k", "sende kuvvet / bağ"}}) do local p, q = a[x[1]], b[x[1]]
            for k, n in pairs(q) do if n > (p[k] or 0) then o[#o + 1] = "+ yeni " .. x[2] .. ": " .. k .. (n - (p[k] or 0) > 1 and " x" .. n - (p[k] or 0) or "") end end
            for k, n in pairs(p) do if n > (q[k] or 0) then o[#o + 1] = "- giden " .. x[2] .. ": " .. k .. (n - (q[k] or 0) > 1 and " x" .. n - (q[k] or 0) or "") end end
        end
        for k, v in pairs(b.v) do if a.v[k] ~= nil and a.v[k] ~= v then o[#o + 1] = string.format("* %s: %s -> %s", k, tostring(a.v[k]), tostring(v)) end end
        for k, v in pairs(b.e) do if a.e[k] == nil then o[#o + 1] = "+ ortak ayar: " .. k .. " (" .. v .. ")" end end
        table.sort(o); return o
    end
    S.onceAl = function() S.once = resim(); S.ont = now(); S.fs = nil; add("SCRIPT | ONCE goruntusu alindi") end
    -- ===== KOMUTLAR =====
    local function nn(v) return typeof(v) == "Instance" and nameOf(v) or kisa(f(v), 60) end
    local KM = {
        setsimulationradius = function(a) return "kontrol alanını ayarladı: " .. tostring(a) end,
        sethiddenproperty = function(o, p, v) return "gizli özellik yazdı: " .. nn(o) .. "." .. tostring(p) .. " = " .. kisa(f(v), 40), "gizli " .. tostring(p) end,
        gethiddenproperty = function(o, p) return "gizli özellik okudu: " .. tostring(p) end,
        isnetworkowner = function() return "kontrol kimde diye baktı", "sahip" end,
        hookfunction = function(x) local n = ""; pcall(function() n = info(x, "n") or "" end); return "fonksiyona KANCA kurdu" .. (n ~= "" and ": " .. n or "") end,
        replaceclosure = function() return "fonksiyona KANCA kurdu" end,
        hookmetamethod = function(_, m) return "oyunun " .. tostring(m) .. " yoluna KANCA kurdu" end,
        getrawmetatable = function() return "iç tabloya baktı (kanca hazırlığı olabilir)", "mt" end,
        setreadonly = function() return "kilitli tabloyu açtı / kapattı", "ro" end,
        getgc = function() return "bellekteki bütün fonksiyon ve tabloları taradı" end, filtergc = function() return "bellekte arama yaptı" end,
        getconnections = function() return "olay bağlantılarına baktı", "gc" end,
        getsenv = function(s) return "oyun scriptinin içine baktı: " .. nn(s) end,
        firesignal = function() return "olayı elle tetikledi", "fs" end, replicatesignal = function() return "olayı sunucuya elle yolladı", "rs" end,
        fireclickdetector = function(o) return "tıklamayı elle tetikledi: " .. nn(o) end, fireproximityprompt = function(o) return "E kullanmayı elle tetikledi: " .. nn(o) end,
        firetouchinterest = function(_, o) return "dokunmayı elle tetikledi: " .. nn(o), "fti" end,
        setclipboard = function(s) return "panoya yazdı (" .. #tostring(s) .. " harf)", "pano" end, toclipboard = function(s) return "panoya yazdı (" .. #tostring(s) .. " harf)", "pano" end,
        queue_on_teleport = function(s) return "ışınlanınca tekrar çalışacak kod bıraktı (" .. #tostring(s) .. " harf)", "qot" end, queueonteleport = function(s) return "ışınlanınca tekrar çalışacak kod bıraktı (" .. #tostring(s) .. " harf)", "qot" end,
        setfpscap = function(n) return "FPS sınırını ayarladı: " .. tostring(n) end, getcustomasset = function(p) return "dosyadan resim / ses yükledi: " .. kisa(p, 60) end,
        keypress = function() return "tuşa kendisi bastı", "kp" end, mouse1click = function() return "fareye kendisi tıkladı", "mc" end, mouse1press = function() return "fareye kendisi bastı", "mc" end,
    }
    local DM = {
        writefile = function(p, s) return "dosya yazdı: " .. kisa(p, 80) .. " (" .. boy(#tostring(s)) .. ")", "yaz " .. tostring(p) end, appendfile = function(p) return "dosyaya ekledi: " .. kisa(p, 80) end,
        readfile = function(p) return "dosya okudu: " .. kisa(p, 80) end, loadfile = function(p) return "dosyadan KOD yükledi: " .. kisa(p, 80) end, dofile = function(p) return "dosyadan KOD çalıştırdı: " .. kisa(p, 80) end,
        delfile = function(p) return "dosya SİLDİ: " .. kisa(p, 80) end, delfolder = function(p) return "klasör SİLDİ: " .. kisa(p, 80) end, makefolder = function(p) return "klasör açtı: " .. kisa(p, 80) end, listfiles = function(p) return "klasöre baktı: " .. kisa(p == "" and "(ana klasör)" or p, 80) end,
    }
    local function komut(ad, fn) return function(r, sat, ...)
        local y, k = fn(...); S.olay(r, ad .. " " .. (k or y), y, sat)
        if S.acik.s_kare then S.kare("komut " .. ad, r) end
    end end
    -- ===== ac / kapa =====
    local KUR = {
        s_net = function()
            H.kur()
            H.sn = function(yer, m, u, v) local r, sat = tostring(yer):match("^(.*):(%d+)$"); local po = m:find("Post", 1, true); return S.net(r or "?", tonumber(sat) or 0, u, po and "POST" or "GET", po and v or nil) end; H.snc = S.netC
            local n = 0
            for _, ad in ipairs({"request", "http_request"}) do if sarF("s_net", ad, reqO, reqS, true) then n = n + 1 end end
            for _, ad in ipairs({"http", "syn", "fluxus"}) do if type(GENV[ad]) == "table" and sarT("s_net", ad, "request", reqO, reqS, true) then n = n + 1 end end
            pcall(function() if GENV.WebSocket then sarT("s_net", "WebSocket", "connect", function(r, sat, u) S.olay(r, "ws " .. S.ortu(u), "sürekli bağlantı (WebSocket) açtı: " .. S.ortu(u), sat) end, nil, true) end end)
            sarF("s_net", "loadstring", function(r, sat) return {r, sat} end, function(q, p, s)
                if not q or type(s) ~= "string" then return end
                local e = S.gov[gk(s)]; local fn = p[1]
                S.olay(q[1], "kod " .. (e and e.u or #s), (type(fn) == "function" and "KOD yükledi" or "KOD yükleyemedi") .. " (" .. boy(#s) .. ")" .. (e and " <- " .. e.u or ", nereden indiği görülmedi") .. (type(fn) ~= "function" and " | hata: " .. kisa(p[2], 100) or ""), q[2])
                if type(fn) == "function" then local ok, a = pcall(info, fn, "s"); if ok and a and a ~= q[1] and not S.kad[a] then S.kad[a] = e and e.ad or "yüklenen kod (" .. boy(#s) .. ")" end end
            end)
            if S.sar.request and not goruyor("request") then return "executor ortak listeyi kullandırmıyor; sadece game:HttpGet görülür" end
            if n == 0 and not H.nc then return "bu executor'da internet fonksiyonu bulunamadı" end
        end,
        s_nesne = function()
            if not sarT("s_nesne", "Instance", "new", S.yeniN, S.yeniS, false, Instance) then return "Instance.new sarılamadı" end
            pcall(function() if GENV.Drawing then sarT("s_nesne", "Drawing", "new", function(r, sat, t) S.olay(r, "cizim " .. tostring(t), "ekrana çizim yaptı: " .. tostring(t), sat) end) end end)
            if not goruyor("Instance") then return "executor ortak listeyi kullandırmıyor" end
        end,
        s_kare = function()
            H.kur(); H.kurY(); H.sy = yazdi; H.sk = cagirdi; S.tb = os.clock(); S.tara(true)
            if not H.ni and type(getconnections) ~= "function" then return "executor desteklemiyor" end
        end,
        s_dosya = function() local n = 0; for ad, fn in pairs(DM) do if sarF("s_dosya", ad, komut(ad, fn)) then n = n + 1 end end if n == 0 then return "dosya fonksiyonu bulunamadı" end if S.sar.writefile and not goruyor("writefile") then return "executor ortak listeyi kullandırmıyor" end end,
        s_komut = function() local n, ilk = 0, nil; for ad, fn in pairs(KM) do if sarF("s_komut", ad, komut(ad, fn)) then n = n + 1; ilk = ad end end if n == 0 then return "executor komutu bulunamadı" end if not goruyor(ilk) then return "executor ortak listeyi kullandırmıyor" end end,
        s_fark = function() S.onceAl() end,
        s_ozet = function() end,
    }
    local SAR = {s_net = {"request", "http_request", "http", "syn", "fluxus", "WebSocket", "loadstring"}, s_nesne = {"Instance", "Drawing"}, s_dosya = {}, s_komut = {}}
    for ad in pairs(DM) do table.insert(SAR.s_dosya, ad) end; for ad in pairs(KM) do table.insert(SAR.s_komut, ad) end
    for k, kur in pairs(KUR) do
        W.BAS[k] = function() S.hata[k] = nil; S.acik[k] = true; local ok, e = pcall(kur); if not ok then S.hata[k] = tostring(e) elseif e then S.hata[k] = e end end
        W.DUR[k] = function()
            S.acik[k] = nil; S.hata[k] = nil
            for _, ad in ipairs(SAR[k] or {}) do geri(ad) end
            if k == "s_net" then H.sn = nil; H.snc = nil elseif k == "s_kare" then H.sy = nil; H.sk = nil elseif k == "s_nesne" then pcall(S.nesTik) end
        end
    end
    S.var = function() for _, e in ipairs(W.AS) do if W.kul[e[1]] then return true end end return false end
    S.tik = function()   -- saniyede 10
        if #S.nq > 0 then S.nesTik() end
        if S.acik.s_kare and os.clock() - S.tb > 2 then S.tb = os.clock(); S.tara(false) end
    end
    -- ===== OZET: sirayla ne yapti =====
    S.ozet = function()
        local o = {}; local function w(s) o[#o + 1] = s end
        if not S.var() then return o end
        for s, r in pairs(S.uy) do w("(!) " .. s .. " | " .. S.ad(r)) end
        local kaynak = {}; for r, g in pairs(S.g) do kaynak[r] = g.t0 end
        for _, e in pairs(S.yz) do if e.r and not kaynak[e.r] then kaynak[e.r] = 1e9 end end
        for _, x in ipairs(sirali(kaynak, function(a, b) return a[2] < b[2] end)) do
            local r = x[1]; local g = S.g[r]
            local bas = #o; w("■ " .. S.ad(r)); local no = 0; local tah = {}
            if g then
                -- ayni turden nesneler tek satir
                local adim, gr = {}, {}
                for _, e in ipairs(g.l) do
                    local c = e.y:match("^KUVVET ekledi: (%w+)") or e.y:match("^bağ ekledi: (%w+)") or e.y:match("^kaynak ekledi: (%w+)") or e.y:match("^nesne yaptı: (%w+)")
                    if c then if not gr[c] then gr[c] = {t = e.t, no = e.no, y = e.y:match("^(.-: )") .. c, n = 0, c = c}; adim[#adim + 1] = gr[c] end gr[c].n = gr[c].n + e.n
                    elseif e.y:sub(1, 3) ~= "   " then adim[#adim + 1] = e end
                end
                table.sort(adim, function(a, b) if math.abs(a.t - b.t) > 1e-6 then return a.t < b.t end return a.no < b.no end)
                for i, e in ipairs(adim) do if i <= 60 then no = no + 1; w(string.format("  %d) %.1f sn: %s%s", no, e.t, e.y, e.n > 1 and " (" .. e.n .. " kez)" or "")) end end
                if #adim > 60 then w("  ... +" .. #adim - 60 .. " iş daha (Sırayla bölümünde)") end
                for c in pairs(gr) do if FORCE[c] then tah.kuv = true end if c:find("Weld") then tah.kay = true end end
                for _, e in ipairs(g.l) do if e.y:find("KOD yükledi", 1, true) and e.y:find("<-", 1, true) then tah.kod = true end if e.y:find("SimulationRadius", 1, true) or e.y:find("kontrol alanını", 1, true) then tah.alan = true end if e.y:find("KANCA", 1, true) then tah.kan = true end if e.y:find("tekrar çalışacak", 1, true) then tah.isn = true end end
            end
            local hk = {}; for k, e in pairs(S.yz) do if e.r == r then local p, kb, kr = S.oran(e); if kr >= 30 and p >= 0.7 then hk[#hk + 1] = string.format("%s (kare başına %.0f)", k, kb); if k:find("CFrame", 1, true) or k:find("Position", 1, true) or k:find("PivotTo", 1, true) or k:find("BulkMoveTo", 1, true) then tah.yer = true elseif k:find("Velocity", 1, true) then tah.hiz = true end end end end
            table.sort(hk); if #hk > 0 then no = no + 1; w("  " .. no .. ") HER KAREDE: " .. table.concat(hk, ", ", 1, math.min(12, #hk)) .. (#hk > 12 and " +" .. #hk - 12 or "")) end
            if W.kul.istek then local q, top = {}, 0; for _, z in pairs(X.ist) do local s = z.who == "SCRIPT" and z.son and z.son.src or ""; if s:match("^(.*):%d+$") == r then q[#q + 1] = z; top = top + z.n end end
                table.sort(q, function(a, b) return a.n > b.n end); if top > 0 then local t = {}; for i = 1, math.min(6, #q) do t[i] = q[i].ad .. " x" .. q[i].n end; no = no + 1; w("  " .. no .. ") sunucuya " .. top .. " istek: " .. table.concat(t, ", ")) end end
            local t = {}
            if tah.kod then t[#t + 1] = "kodunu internetten alıyor, sahibi istediği an değiştirebilir" end
            if tah.alan then t[#t + 1] = "kontrolü kendinde tutmaya çalışıyor" end
            if tah.yer then t[#t + 1] = "konumu her karede elle yazıyor" end
            if tah.hiz then t[#t + 1] = "hızı her karede yazıyor" end
            if tah.kuv then t[#t + 1] = "kuvvetle hareket ettiriyor" end
            if tah.kay then t[#t + 1] = "parçaları kaynakla birleştiriyor" end
            if tah.kan then t[#t + 1] = "oyunun ya da executor'un fonksiyonlarına karışıyor" end
            if tah.isn then t[#t + 1] = "başka sunucuya geçince kendini yeniden açıyor" end
            if #t > 0 then w("  TAHMİN: " .. table.concat(t, "; ")) end
            if #o == bas + 1 then o[#o] = nil end
        end
        if #o == 0 then w("Henüz bir şey görülmedi. Scripti izleyiciden SONRA çalıştır.") end
        if not W.kul.istek then w("Sunucu istekleri bakılmadı (Ayarlar'da 'Giden istekler' kapalı)") end
        return o
    end
    S.sirayla = function() local o = {}; for _, e in ipairs(S.L) do o[#o + 1] = {string.format("%7.2f %s | %s", e[1], S.ad(e[2]), e[3]), string.format("[%.3f sn] %s%s\n%s", e[1], S.ad(e[2]), e[4] and e[4] > 0 and " | satır " .. e[4] or "", e[3]), e[3]} end return o end
    S.rapor = function()
        local o = {}; if not S.var() then return o end
        local function w(s) o[#o + 1] = s end
        local a = {}; for _, e in ipairs(W.AS) do if W.kul[e[1]] then a[#a + 1] = e[2] .. (S.hata[e[1]] and " (ÇALIŞMADI: " .. S.hata[e[1]] .. ")" or "") end end
        w("açık olanlar: " .. table.concat(a, ", "))
        if W.kul.s_ozet then w("---- ÖZET ----"); for _, s in ipairs(S.ozet()) do w(s) end end
        if W.kul.s_kare then w("---- HER KARE ----"); for _, b in pairs(S.bag) do w(string.format("%s (%s) | %s:%s %s| %s%s", b.s[1], b.s[2], S.ad(b.r), tostring(b.sat), b.ad and b.ad ~= "" and b.ad .. " " or "", b.once and "zaten vardı" or string.format("%.1f sn'de kuruldu", b.t), b.bit and string.format(", %.1f sn'de kalktı", b.bit) or "")) end; for _, x in ipairs(S.kareL()) do w(x[1]) end end
        if W.kul.s_nesne then w("---- YAPTIĞI NESNELER ----")
            local dur = {}; for _, x in ipairs(S.cn) do if read(x[1], "Parent") then local k = x[3] .. x[2]; dur[k] = (dur[k] or 0) + 1 end end
            for r, g in pairs(S.nes) do for _, x in ipairs(sirali(g, function(p, q) return p[2].n > q[2].n end)) do local e = x[2]; if not PEN[x[1]] then local y = {}; for _, q in ipairs(sirali(e.yer, function(p, q) return p[2] > q[2] end)) do if #y < 5 then y[#y + 1] = q[1] .. " x" .. q[2] end end; w(string.format("%s | %s x%d | şu an duran %d | yer: %s", S.ad(r), x[1], e.n, dur[r .. x[1]] or 0, table.concat(y, ", "))); for _, q in ipairs(e.oz) do w("      " .. q) end end end end end
        if W.kul.s_fark then w("---- AÇILIŞ FARKI ----"); local l = S.fs or S.fark(); if #l == 0 then w("fark yok") end for _, s in ipairs(l) do w(s) end end
        if S.atla then w("(!) " .. S.atla .. " çağrı çok hızlı geldiği için sadece sayıldı") end
        w("---- SIRAYLA ----"); for _, e in ipairs(S.L) do w(string.format("[%8.3f] %s | %s%s", e[1], S.ad(e[2]), e[3], e[4] and e[4] > 0 and " | satır " .. e[4] or "")) end
        return o
    end
    S.bitir = function() if not S.var() then return end pcall(S.nesTik); if S.acik.s_kare then pcall(S.tara, false) end; if W.kul.s_fark then S.fs = S.fark() end; pcall(WF, "12_script.txt", "SCRIPT ANALIZI | " .. os.date("%d.%m.%Y %H:%M:%S") .. "\n" .. table.concat(S.rapor(), "\n")) end
    for _, fn in pairs(S) do if type(fn) == "function" then BIZ[fn] = true end end
    -- bekleyen fonksiyonlar (request) icin: newcclosure icinde beklenebiliyor mu; emin olmadan kullanilmaz
    task.spawn(function() pcall(function() local v = cc(function(...) task.wait(); return ... end)(7, 8); S.ccY = v == 7 end) end)
end

-- ---------------------------------------------------------------- olcum (saniyede 10)
local lp0, acc, tg, q0, fps = nil, 0, 0, nil, 60
local Stats = game:GetService("Stats")
local function kb(n) local v = read(Stats, n); return type(v) == "number" and v or nil end
local function n2(v) return v and string.format("%.2f", v) or "" end
local function v3c(v) return v and string.format("%.2f;%.2f;%.2f", v.X, v.Y, v.Z) or ";;" end
local MK = {W = 1, A = 1, S = 1, D = 1, Q = 1, E = 1, Space = 1, LeftControl = 1, Up = 1, Down = 1, Left = 1, Right = 1}
W.kdown = function(k) if MK[k] and W.fp and W.fp[1] and W.fp[1].p.Parent and not W.fp[1].p.Anchored and not W.kwait then W.kwait = {k = k, t = os.clock(), p = W.fp[1].p.Position, tp = W.tpos} end end
W.kup = function(k) W.kwait = nil; if MK[k] and W.fp and W.fp[1] and (W.rvm or 0) > 5 then W.kstop = {k = k, t = os.clock(), p = W.fp[1].p.Position, l = os.clock()} end end
local function focus()   -- fizigi yazilacak parcalar: kok, secili blok, kuvvetli blok, servo/motor/teker parcalari
    W.fdirty = false; W.fpT = os.clock(); W.fp = {}
    local pp = W.pp
    if not pp or not pp.Parent then return end
    local got = {}
    local function put(p)
        if not p or got[p] or #W.fp >= 10 or not p:IsA("BasePart") then return end
        got[p] = true
        local m = modelOf(p)
        W.fp[#W.fp + 1] = {p = p, n = f(p):gsub("kendi blogun ", ""), bp = p:FindFirstChildOfClass("BodyPosition"), bg = p:FindFirstChildOfClass("BodyGyro"), bf = p:FindFirstChildOfClass("BodyForce"), h = m and m:FindFirstChildWhichIsA("HingeConstraint", true)}
    end
    put(pp.AssemblyRootPart); put(pp)
    local cs = {}
    for m in pairs(W.ms or {}) do for _, o in ipairs(m:GetDescendants()) do if FORCE[o.ClassName] then put(o.Parent) elseif o:IsA("Constraint") then cs[#cs + 1] = o end end end
    for _, o in ipairs(cs) do for _, x in ipairs(joined(o)) do put(x) end end
end
local pv = setmetatable({}, {__mode = "k"})
local tph = 0
local function v3(v) return v and string.format("%.3f;%.3f;%.3f", v.X, v.Y, v.Z) or ";;" end
local function phys(now)
    if W.fdirty or now - (W.fpT or 0) > 2 then focus() end
    local fp = W.fp
    if not fp or not fp[1] or not fp[1].p.Parent then return end
    local rp = fp[1].p
    -- tusa tepki / durma
    local kw, ks = W.kwait, W.kstop
    if kw then
        if kw.tp and W.tpos and not kw.a and (W.tpos - kw.tp).Magnitude > 0.05 then kw.a = now - kw.t end
        if (rp.Position - kw.p).Magnitude > 0.5 then
            add(string.format("TEPKI | %s basildi | hedef %s ms'de, blok %.0f ms'de hareket etti", kw.k, kw.a and string.format("%.0f", kw.a * 1000) or "?", (now - kw.t) * 1000))
            W.tep[#W.tep + 1] = (now - kw.t) * 1000; W.kwait = nil
        elseif now - kw.t > 2 then add("TEPKI | " .. kw.k .. " basildi, 2 sn icinde blok kipirdamadi"); W.kwait = nil end
    end
    local q = pv[rp]
    if ks then
        if q and (rp.Position - q[1]).Magnitude > 0.03 then ks.l = now end
        if now - ks.l > 0.2 then
            local d = (rp.Position - ks.p).Magnitude
            add(string.format("DURMA | %s birakildi | %.0f ms sonra durdu, bu arada %.1f stud kaydi", ks.k, (ks.l - ks.t) * 1000, d)); W.dur[#W.dur + 1] = (ks.l - ks.t) * 1000; W.kstop = nil
        elseif now - ks.t > 4 or next(W.keys) then W.kstop = nil end
    end
    local fine = now < (W.fine or 0)
    local write = fine or now - tph >= 0.1
    if write then tph = now end
    local keys
    for i, e in ipairs(fp) do
        local p = e.p
        if p.Parent then
            local pos, vel = p.Position, p.AssemblyLinearVelocity
            local o = pv[p]
            local rv, ac
            if o and now > o[3] then local dt = now - o[3]; rv = (pos - o[1]) / dt; ac = (vel - o[2]) / dt end
            pv[p] = {pos, vel, now}
            local bp = e.bp and e.bp.Parent and e.bp
            local er, fc
            if bp then
                W.tpos = bp.Position; er = bp.Position - pos; fc = er * bp.P - vel * bp.D
                if er.Magnitude > (W.ermax or 0) then W.ermax = er.Magnitude end
            end
            if write and #W.F < 120000 then
                if not keys then local t = {}; for k in pairs(W.keys) do t[#t + 1] = k end table.sort(t); keys = table.concat(t, "+") end
                local mass = p.AssemblyMass
                if mass ~= mass or mass > 1e12 then mass = nil end
                local ge, ro
                pcall(function() local a, b, c = p.CFrame:ToOrientation(); ro = string.format("%.1f;%.1f;%.1f", math.deg(a), math.deg(b), math.deg(c)) end)
                if e.bg and e.bg.Parent then pcall(function() local _, a = (p.CFrame:Inverse() * e.bg.CFrame):ToAxisAngle(); ge = math.deg(a) end) end
                W.F[#W.F + 1] = table.concat({string.format("%.3f", now - W.t0), H.fr, e.n, v3(pos), ro or ";;", v3(vel), v3(rv), v3(ac), v3(p.AssemblyAngularVelocity), v3(er), v3(fc), e.bf and e.bf.Parent and n2(e.bf.Force.Y) or "", v3(mass and ac and ac * mass), n2(ge), e.h and n2(read(e.h, "CurrentAngle")) or "", e.h and n2(read(e.h, "ServoMaxTorque")) or "", n2(mass), own(p), n2(tonumber((real(p, "ReceiveAge")))), p.Anchored and 1 or 0, keys}, ";")
            end
        end
    end
end
local nets   -- agdaki butun sayaclar (adi ne olursa olsun)
local function netstats(moving)
    if not nets then
        nets = {}
        pcall(function() for _, o in ipairs(Stats.Network:GetDescendants()) do local ok, v = pcall(function() return o:GetValue() end); if ok and type(v) == "number" then nets[#nets + 1] = o end end end)
        local t = {}; for _, o in ipairs(nets) do t[#t + 1] = o.Name .. "=" .. f(o:GetValue()) end
        add("AG SAYACLARI | " .. (#t > 0 and table.concat(t, ", ") or "okunamadi"))
    end
    for _, o in ipairs(nets) do
        local ok, v = pcall(function() return o:GetValue() end)
        if ok and moving ~= nil then
            local r = W.net[o.Name]; if not r then r = {0, 0, 0, 0}; W.net[o.Name] = r end
            local i = moving and 1 or 3
            r[i] = r[i] + v; r[i + 1] = r[i + 1] + 1
        end
    end
end
local function drift()   -- bloklar koke gore yerinde mi (kopma / kayma)
    local pp = W.pp
    local root = pp and pp.Parent and pp.AssemblyRootPart
    if not root or root.Anchored then return end
    local n = 0
    for m in pairs(W.ms or {}) do
        local p = m:FindFirstChild("PPart")
        n = n + 1; if n > 400 then break end
        if p and not p.Anchored then
            local r = root.CFrame:PointToObjectSpace(p.Position)
            local o = W.rel[p]
            if not o or o[2] ~= root then W.rel[p] = {r, root}
            elseif (r - o[1]).Magnitude > 0.3 then add(string.format("BLOK KAYDI | %s yapidaki yerinden %.1f stud oynadi", f(m), (r - o[1]).Magnitude)); W.rel[p] = {r, root}; W.ndrift = W.ndrift + 1 end
        end
    end
end
local function step(dt)
    if not W.on then return end
    H.fr = H.fr + 1; H.ben = true
    fps = fps + ((dt > 0 and 1 / dt or 60) - fps) * 0.1
    local FZ = W.A.fizik
    local pp = FZ and W.pp or nil
    if pp and not pp.Parent then add("SECILI YAPI SILINDI"); W.pp = nil; W.ms = nil; W.auto = true; W.manual = false; W.fp = nil; W.kwait = nil; W.kstop = nil; pp = nil; q0 = nil end
    if pp and pp.Parent then   -- tek karede sicrama = konum elle yaziliyor
        local p = pp.Position
        if lp0 and not pp.Anchored then
            local d, v = (p - lp0).Magnitude, pp.AssemblyLinearVelocity.Magnitude
            if d > (v + 30) * dt * 1.8 + 0.4 then W.jump = W.jump + 1; if W.jump <= 12 then add(string.format("SICRAMA | tek karede %.1f stud (hizi %.1f): konumu elle yaziliyor", d, v)) end end
        end
        lp0 = p
    else lp0 = nil end
    local okp, ep = true, nil; if FZ then okp, ep = pcall(phys, os.clock()) end; if not okp and not W.perr then W.perr = true; add("FIZIK HATASI: " .. tostring(ep)) end
    if W.K then local ok, er = pcall(W.K.kare, dt); pcall(W.X.kare, dt); do local okY, eY = pcall(W.Y.kare, dt); if not okY and not W.yerr then W.yerr = true; add("KARAKTER HATASI: " .. tostring(eY)) end; okY, eY = pcall(W.Z.kare, dt); if not okY and not W.zerr then W.zerr = true; add("HARPUN HATASI: " .. tostring(eY)) end; okY, eY = pcall(W.V.kare); if not okY and not W.verr then W.verr = true; add("YAPI HATASI: " .. tostring(eY)) end end; if not ok and not W.kerr then W.kerr = true; add("NESNE HATASI: " .. tostring(er)) end end
    acc = acc + dt
    if acc < 0.1 then return end
    acc = 0
    if W.K then local ok, er = pcall(W.K.tik); if not ok and not W.kerr then W.kerr = true; add("NESNE HATASI: " .. tostring(er)) end end
    do local okS, eS = pcall(W.SC.tik); if not okS and not W.serr then W.serr = true; add("SCRIPT HATASI: " .. tostring(eS)) end end
    if not FZ then writes(); requests() return end
    local me, cam = hrp(), WS.CurrentCamera
    local mh = mouse.Hit and mouse.Hit.Position
    if mh and mh.Magnitude > 1e5 then mh = nil end
    local ks = {}
    for k in pairs(W.keys) do ks[#ks + 1] = k end
    table.sort(ks)
    local mp, mv = me and me.Position, me and me.AssemblyLinearVelocity
    local bp, bv = pp and pp.Parent and pp.Position, pp and pp.Parent and pp.AssemblyLinearVelocity
    local now = os.clock()
    if W.fsw then W.fsw = false; q0 = nil end
    local rv, sp, rx = nil, kb("PhysicsSendKbps"), kb("PhysicsReceiveKbps")
    if bp and q0 and now > q0[2] then rv = (bp - q0[1]) / (now - q0[2]) end
    q0 = bp and {bp, now} or nil; W.rvm = rv and rv.Magnitude or 0
    local root = bp and (pp.AssemblyRootPart or pp)
    local ow, age = root and own(root), root and real(root, "ReceiveAge")
    if type(age) ~= "number" then age = nil end
    local ping
    pcall(function() ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    if #W.C < 60000 then W.C[#W.C + 1] = table.concat({string.format("%.2f", os.clock() - W.t0), v3c(mp), v3c(mv), v3c(me and me.CFrame.LookVector), v3c(cam and cam.CFrame.Position), v3c(cam and cam.CFrame.LookVector), v3c(mh), table.concat(ks, "+"), W.tool or "", W.state or "", W.down.MouseButton1 and "1" or "0", v3c(bp), v3c(bv), v3c(bp and pp.AssemblyAngularVelocity), rv and n2(rv.Magnitude) or "", ow or "", n2(age), n2(sp), n2(rx), n2(kb("DataSendKbps")), n2(kb("DataReceiveKbps")), n2(ping), n2(fps)}, ";") end
    if bp then
        local o, r = ow, pp.AssemblyRootPart
        if o ~= W.ow then add("SAHIPLIK | hareketi hesaplayan: " .. o); W.ow = o end
        if r ~= W.root then add(string.format("KOK PARCA | %s | kutle %.1f", r and f(r) or "-", pp.AssemblyMass)); W.root = r end
        if mp and rv and not pp.Anchored and #W.S < 20000 then W.S[#W.S + 1] = {b = bp, v = rv, sv = bv.Magnitude, k = table.concat(ks, "+"), dn = W.down.MouseButton1, cl = cam and cam.CFrame.LookVector, sp = sp, age = age, ow = ow, me = mp, mv = mv, look = me.CFrame.LookVector, fare = mh, kam = cam and cam.CFrame.Position + cam.CFrame.LookVector * 15} end
    end
    local rad = real(LP, "SimulationRadius")
    if type(rad) == "number" and math.abs(rad - (W.rad or -1)) > math.max(5, (W.rad or 0) * 0.2) then add("SAHIPLIK ALANI (SimulationRadius) = " .. f(rad)); W.rad = rad end
    if not W.manual and now - (W.tsw or 0) > 0.5 then   -- izlenen yapi durduysa, su an surulen yapiya gec
        W.tsw = now
        local best, bt, cur
        for o, t in pairs(W.mvt) do
            local mm = o.Parent and modelOf(o.Parent)
            if mm then if W.ms and W.ms[mm] then if now - t < 1.5 then cur = true end elseif now - t < 0.4 and (not bt or t > bt) then best, bt = mm, t end end
        end
        if best and not cur and best ~= W.m then add("BASKA YAPI SURULUYOR: izleme ona gecti"); W.auto = false; W.setBlock(best) return end
    end
    if now - tg > 2 and W.pp and W.pp.Parent then   -- yapi degisti mi
        tg = now
        local ms, order = group(W.pp)
        W.ms = W.ms or {}
        for _, m in ipairs(order) do if not W.ms[m] then W.ms[m] = true; if W.id[m] then add("YAPIYA BAGLANDI | " .. f(m)) else joinM(m, "YAPIYA KATILDI") end end end
        for m in pairs(W.ms) do if not ms[m] then add("YAPIDAN AYRILDI | " .. f(m)); W.ms[m] = nil end end
        snap(order); drift()
    end
    if now - (W.tnet or 0) > 0.5 then W.tnet = now; local m; if rv then if rv.Magnitude > 20 then m = true elseif rv.Magnitude < 2 then m = false end end netstats(m) end
    writes()
    requests()
end

-- ---------------------------------------------------------------- SONUC: blok neyi takip ediyor
local AX = {"X", "Y", "Z"}
local function fit(S, key)   -- hiz = k * (hedef - blok) + c ; donus: aciklama orani, k, denge farki
    local ssT, ssE, ks, off, n = 0, 0, {}, {}, 0
    for _, a in ipairs(AX) do
        local sx, sy, sxx, sxy, m = 0, 0, 0, 0, 0
        for _, s in ipairs(S) do if s[key] then local x, y = s[key][a] - s.b[a], s.v[a]; m = m + 1; sx = sx + x; sy = sy + y; sxx = sxx + x * x; sxy = sxy + x * y end end
        if m < 20 then return nil end
        n = m
        local den = m * sxx - sx * sx
        local k = den > 1e-6 and (m * sxy - sx * sy) / den or 0
        local c = (sy - k * sx) / m
        for _, s in ipairs(S) do if s[key] then local e = s.v[a] - (k * (s[key][a] - s.b[a]) + c); ssE = ssE + e * e; ssT = ssT + (s.v[a] - sy / m) ^ 2 end end
        ks[a] = k; off[a] = math.abs(k) > 0.05 and c / k or 0   -- blok hedeften bu kadar ileride durur
    end
    return ssT > 1 and 1 - ssE / ssT or 0, ks, off, n
end
local function result()
    local S = W.S or {}
    add("============ SONUC")
    if #S < 20 then add("Yeterli olcum yok (blok secilmedi ya da sabitti)") else
        local NM = {me = "SEN (karakterin)", fare = "FARENIN gosterdigi yer", kam = "KAMERANIN 15 stud onu"}
        local L = {}
        for _, k in ipairs({"me", "fare", "kam"}) do local r, ks, of, n = fit(S, k); if r then L[#L + 1] = {r = r, k = k, ks = ks, of = of, n = n} end end
        table.sort(L, function(a, b) return a.r > b.r end)
        for i, e in ipairs(L) do add(string.format("%s%s | uyum %%%.0f | hiz, 1 stud uzaklik basina X %.2f Y %.2f Z %.2f stud/sn | durdugu yer: hedefin %.1f/%.1f/%.1f yaninda | %d olcum", i == 1 and "TAKIP EDIYORSA EN OLASI HEDEF: " or "   ", NM[e.k], math.max(0, e.r) * 100, e.ks.X, e.ks.Y, e.ks.Z, e.of.X, e.of.Y, e.of.Z, e.n)) end
        if L[1] and L[1].r < 0.5 then add("Uyum dusuk: hicbiri net degil") end
        local vmax, st, nst = 0, Vector3.new(), 0
        for _, s in ipairs(S) do vmax = math.max(vmax, s.v.Magnitude); if s.v.Magnitude < 2 and s.mv.Magnitude < 2 then st = st + (s.b - s.me); nst = nst + 1 end end
        -- tuslar
        local K, mvK, mvN, nN = {}, 0, 0, 0
        local function med(l) table.sort(l); return #l > 0 and l[math.ceil(#l / 2)] or 0 end
        for i = 2, #S do
            local a, b = S[i - 1], S[i]
            if a.k == b.k then
                local g = K[b.k]; if not g then g = {h = {}, y = {}, a = {}, sv = {}}; K[b.k] = g end
                local h = math.sqrt(b.v.X ^ 2 + b.v.Z ^ 2)
                g.h[#g.h + 1] = h; g.y[#g.y + 1] = b.v.Y; g.sv[#g.sv + 1] = b.sv
                if h > 3 and b.cl then local d = math.deg(math.atan2(b.v.X, -b.v.Z) - math.atan2(b.cl.X, -b.cl.Z)); g.a[#g.a + 1] = (d + 180) % 360 - 180 end
                if b.k == "" and not b.dn then nN = nN + 1; if b.v.Magnitude > 3 then mvN = mvN + 1 end elseif b.v.Magnitude > 3 then mvK = mvK + 1 end
            end
        end
        local me0, still = S[1].me, true
        for _, s in ipairs(S) do if (s.me - me0).Magnitude > 3 then still = false break end end
        if mvK >= 10 and nN >= 10 and mvN / nN < 0.35 then add(string.format("SURUS: TUSLA SURULUYOR | tus yokken olcumlerin %%%.0f'inde hareket var%s", mvN / nN * 100, still and " | karakterin hic kipirdamadi, yani blok seni takip etmiyor" or ""))
        else add(string.format("SURUS: tusla suruldugu net degil | tus yokken hareket %d/%d olcum", mvN, nN)) end
        local kl = {}
        for k, g in pairs(K) do if #g.h >= 3 then kl[#kl + 1] = {k, g} end end
        table.sort(kl, function(a, b) return #a[2].h > #b[2].h end)
        W.spd = {}
        for i = 1, math.min(14, #kl) do local k, g = kl[i][1], kl[i][2]; W.spd[#W.spd + 1] = {k == "" and "(tus yok)" or k, string.format("yatay %.0f, dikey %.0f", med(g.h), med(g.y))}; add(string.format("   tus %-16s gercek hiz yatay %.0f, dikey %.0f | oyunun gosterdigi hiz %.0f | kameraya gore yon %s | %d olcum", k == "" and "(yok)" or k, med(g.h), med(g.y), med(g.sv), #g.a > 0 and string.format("%.0f derece", med(g.a)) or "-", #g.h)) end
        -- hareket sunucuya gidiyor mu
        local mo, st2, nm2, ns2, ow, ag, na = 0, 0, 0, 0, 0, 0, 0
        for _, s in ipairs(S) do
            if s.ow == "SENDE" then ow = ow + 1 end
            if s.age then ag = math.max(ag, s.age); na = na + 1 end
            if s.sp then if s.v.Magnitude > 20 then mo = mo + s.sp; nm2 = nm2 + 1 elseif s.v.Magnitude < 2 then st2 = st2 + s.sp; ns2 = ns2 + 1 end end
        end
        local up = nm2 >= 10 and ns2 >= 10 and (mo / nm2 > st2 / ns2 * 1.4 + 0.3)
        local zero = mo + st2 == 0
        add(string.format("HAREKET SUNUCUYA GIDIYOR MU: %s | giden fizik verisi: hareketliyken %s, dururken %s KB/sn | sahiplik olcumlerin %%%.0f'inde sende | blogun son guncelleme yasi en cok %s", ow / #S > 0.9 and "BUYUK IHTIMALLE EVET (kontrol hep sende)" or zero and "fizik verisi okunamadi (hep 0)" or (nm2 < 10 or ns2 < 10) and "karar icin olcum az (biraz da dur)" or up and "ISARET VAR (fizik verisi artiyor)" or "ISARET YOK", nm2 > 0 and n2(mo / nm2) or "?", ns2 > 0 and n2(st2 / ns2) or "?", ow / #S * 100, na > 0 and n2(ag) .. " sn (0 = sen hesapliyorsun)" or "okunamadi"))
        add("(kesin cevap: ikinci hesapla bak)")
        for n, r in pairs(W.net) do if r[2] >= 5 and r[4] >= 5 then local a, b = r[1] / r[2], r[3] / r[4]; if a < 1e6 and a > b * 1.3 + 0.2 then add(string.format("   ag %-28s hareketliyken %.2f, dururken %.2f%s", n, a, b, a > b * 1.3 + 0.2 and "  <-- hareketle artiyor" or "")) end end end
        add(string.format("en buyuk hiz %.1f%s | sicrama %d", vmax, nst > 0 and " | ikiniz de dururken blok sana gore " .. f(st / nst) or "", W.jump))
    end
end
local function avg(l) local s = 0; for _, v in ipairs(l) do s = s + v end return #l > 0 and s / #l or nil end
local function settings()   -- ayarlarin once / sonra tablosu; ayni olanlar birlesir
    local rows, ix = {}, {}
    for _, x in ipairs(W.set) do
        for _, p in ipairs(x.o) do
            local e = x.p[p]
            if e.n > 0 or x.force then
                local who = {}; for w, n in pairs(e.w or {}) do who[#who + 1] = w end table.sort(who)
                local k, v = x.l .. "." .. p, e.n == 0 and e.z .. " (degismedi)" or e.a .. " -> " .. e.z .. " (" .. table.concat(who, "+") .. ")"
                if p == "Position" or p == "CFrame" then v = "surekli degisiyor (" .. table.concat(who, "+") .. ")" end
                if (p == "Size" or p == "Color") and e.n > 0 then v = "blok basina ayarlandi (" .. table.concat(who, "+") .. ")" end
                local id = k .. "|" .. v
                if ix[id] then ix[id].n = ix[id].n + 1 else ix[id] = {k = k, v = v, n = 1, t = e.t}; rows[#rows + 1] = ix[id] end
            end
        end
    end
    return rows
end
local function compare()   -- kaydi ozetle, digeriyle karsilastir
    local HS = game:GetService("HttpService")
    local o, seenk = {}, {}
    local function put(g, k, v) local id = g .. " | " .. k; local n = 2; while seenk[id] do id = g .. " | " .. k .. " (" .. n .. ")"; n = n + 1 end seenk[id] = true; o[#o + 1] = {id, tostring(v)} end
    local cnt = {}
    for m, id in pairs(W.id) do if id > (W.id0 or 0) then cnt[m.Name] = (cnt[m.Name] or 0) + 1 end end
    for k, n in pairs(cnt) do put("BLOK", k, n .. " adet") end
    if W.mass then put("YAPI", "toplam kutle", f(W.mass)) end
    if W.shot then put("YAPI", "kok parca", (W.shot[1]:match("kok parca: (.-),") or "?"):gsub("#%d+", "")) end
    for i, g in ipairs(W.rq) do if g.who == "SCRIPT" and i <= 60 then put("ISTEK SIRASI", g.tool .. (g.a ~= "" and " " .. g.a or ""), g.n .. " istek") end end
    for _, r in ipairs(settings()) do put("AYAR", r.k, r.v .. (r.n > 1 and " x" .. r.n or "")) end
    for _, x in ipairs(W.mv or {}) do put("KUVVET", x[1], x[2]:match("= (kutle x .+)") or x[2]) end
    for k, w in pairs(W.wc) do put("YAZMA", k, w.n < 20 and "birkac kez" or w.r / w.n > 0.5 and "surekli, degistirerek" or "surekli, ayni degeri") end
    for k, n in pairs(W.act) do put("CAGRI", k, n < 20 and "birkac kez" or "surekli") end
    for _, x in ipairs(W.spd or {}) do put("HIZ", x[1], x[2]) end
    if avg(W.tep) then put("TEPKI", "tusa basinca", string.format("%.0f ms", avg(W.tep))) end
    if avg(W.dur) then put("TEPKI", "durma", string.format("%.0f ms", avg(W.dur))) end
    put("KOPMA", "yerinden oynayan blok", W.ndrift)
    local me, ot = W.mine and "bizim" or "diger", W.mine and "diger" or "bizim"
    pcall(function() WF("kayit_" .. me .. ".json", HS:JSONEncode(o)) end)
    local ok, b = pcall(function() return HS:JSONDecode(RF("kayit_" .. ot .. ".json")) end)
    if not ok or type(b) ~= "table" then add("KARSILASTIRMA: " .. ot .. " kaydi henuz yok; onu da kaydedince farklar yazilir") return end
    local A, B = W.mine and b or o, W.mine and o or b   -- A = diger script, B = bizim
    local mb, ma, L, same = {}, {}, {}, 0
    for _, x in ipairs(B) do mb[x[1]] = x[2] end
    for _, x in ipairs(A) do ma[x[1]] = x[2] end
    for _, x in ipairs(A) do if mb[x[1]] == nil then L[#L + 1] = "BIZDE YOK  | " .. x[1] .. " | diger: " .. x[2] elseif mb[x[1]] ~= x[2] then L[#L + 1] = "FARKLI     | " .. x[1] .. " | diger: " .. x[2] .. " | bizim: " .. mb[x[1]] else same = same + 1 end end
    for _, x in ipairs(B) do if ma[x[1]] == nil then L[#L + 1] = "BIZDE FAZLA| " .. x[1] .. " | bizim: " .. x[2] end end
    table.sort(L)
    table.insert(L, 1, "DIGER SCRIPT ile BIZIM karsilastirma | " .. os.date("%d.%m.%Y %H:%M:%S") .. " | ayni olan " .. same .. ", fark " .. #L)
    pcall(function() WF("5_karsilastirma.txt", table.concat(L, "\n")) end)
    for i = 1, math.min(#L, 80) do add((i == 1 and "KARSILASTIRMA: " or "   ") .. L[i]) end
end
local function recipe()
    local function top(t, n) local l = {}; for k, v in pairs(t or {}) do l[#l + 1] = {k, v} end table.sort(l, function(a, b) return a[2] > b[2] end); local o = {}; for i = 1, math.min(n, #l) do o[i] = l[i][1] .. " x" .. l[i][2] end return #o > 0 and table.concat(o, ", ") or "YOK" end
    add("yapidaki kuvvetler: " .. top(W.force, 15)); add("en cok degisen: " .. top(W.chg, 15))
    add("============ ISTEKLER (ayrinti 2_istekler.txt)" .. (W.okReq and "" or " | DIKKAT: kendini deneme tam gecmedi, liste eksik olabilir"))
    local ql = {}
    for k, r in pairs(W.req) do ql[#ql + 1] = {k, r} end
    table.sort(ql, function(a, b) return a[2].n > b[2].n end)
    if #ql == 0 then add("giden istek YOK") end
    addR("============ OZET")
    for i, x in ipairs(ql) do
        local r = x[2]
        local s = string.format("x%-5d %s:%s | ilk %.1f sn, son %.1f sn%s", r.n, x[1], r.m, r.ft - W.t0, r.lt - W.t0, r.nr and string.format(" | cevap ort %.0f ms, en uzun %.0f ms", r.ms / r.nr, r.mx) or r.m:lower() == "invokeserver" and " | CEVAP GELMEDI" or "")
        if i <= 40 then add(s) end addR(s)
    end
    if W.chat then add("(sohbet istekleri yazilmadi: " .. W.chat .. ")") end
    add("gelen istekler: " .. top(W.inc, 25))
    add("============ TARIF (bu yapinin aynisi icin gorulenler)")
    add("1) YAPI"); for _, x in ipairs(W.shot or {"yakalanamadi"}) do add("   " .. x) end
    add("2) KUVVETLER (ilk degerleri)"); for i = 1, math.min(20, #W.rec) do add("   " .. W.rec[i]) end if #W.rec == 0 then add("   yok") end
    for _, x in ipairs(W.mv or {}) do add("   SON DEGER " .. x[1] .. " = " .. x[2]) end
    add("   hedeften en cok geride kalma: " .. (W.ermax and n2(W.ermax) .. " stud" or "?") .. " | tusa tepki ort " .. (avg(W.tep) and string.format("%.0f ms", avg(W.tep)) or "?") .. " | durma ort " .. (avg(W.dur) and string.format("%.0f ms", avg(W.dur)) or "?") .. " | yerinden oynayan blok " .. W.ndrift)
    add("2b) AYARLAR: ILK DEGER -> SON DEGER (kim degistirdi)")
    for i, r in ipairs(settings()) do if i > 120 then break end add(string.format("   %s%s = %s%s", r.k, r.n > 1 and " x" .. r.n or "", r.v, r.t and string.format(" | %.2f sn", r.t) or "")) end
    add("2c) ISTEK SIRASI")
    local t1
    for i, g in ipairs(W.rq) do if g.who ~= "oyun" and i <= 80 then t1 = t1 or g.t; add(string.format("   +%.2f sn | %s %s | %d istek%s", g.t - t1, g.tool, g.a, g.n, g.te and string.format(" | hepsi %.0f ms'de cevaplandi", (g.te - g.t) * 1000) or "")) end end
    add("2d) TIKLAMALAR VE ARDINDAN GIDEN ISTEKLER (1,5 sn icinde)")
    local any1
    for _, c in ipairs(W.clicks) do if c.r then any1 = true; add(string.format("   #%d %s %s | %s", c.n, c.b, tostring(c.l):sub(1, 50), top(c.r, 10))) end end
    if not any1 then add("   istek gonderten tik yok") end
    add("3) BIR KAREDE YAZDIKLARI, SIRAYLA (" .. W.wfr .. " karede)")
    local sl = {}
    for k, n in pairs(W.seq) do sl[#sl + 1] = {k, n} end
    table.sort(sl, function(a, b) return a[2] > b[2] end)
    for i = 1, math.min(8, #sl) do add(string.format("   %d karede: %s", sl[i][2], sl[i][1])) end
    if #sl == 0 then add("   yakalanmadi" .. (H.ni and "" or " (executor desteklemiyor)")) end
    add("   toplam yazma: " .. top(W.wk, 25))
    local wl = {}
    for k, w in pairs(W.wc) do wl[#wl + 1] = {k, w} end
    table.sort(wl, function(a, b) return a[2].n > b[2].n end)
    for i = 1, math.min(30, #wl) do local w = wl[i][2]; add(string.format("   %s: %d kez yazdi, %d'inde deger gercekten degisti%s", wl[i][1], w.n, w.r, w.gn > 0 and string.format(" | adim ort %.2f, en cok %.2f stud", w.g / w.gn, w.gm) or " | son deger " .. tostring(w.v))) end
    if W.other then add("   (yapinin disindaki parcalara " .. W.other .. " yazma sayilmadi)") end
    if #W.snapd > 0 then table.sort(W.snapd); add(string.format("   ELLE CEKME: %d kez; hedeften geride kalma en az %.1f, orta %.1f, en cok %.1f stud iken cekildi", #W.snapd, W.snapd[1], W.snapd[math.ceil(#W.snapd / 2)], W.snapd[#W.snapd])) end
    add("4) CAGIRDIKLARI: " .. top(W.act, 30))
    add("5) SCRIPTIN SUNUCUYA ISTEKLERI (ornek)")
    local any
    for _, x in ipairs(ql) do if x[2].ex then for _, e in ipairs(x[2].ex) do any = true; add("   " .. x[1] .. ":" .. x[2].m .. " | " .. e) end end end
    if not any then add("   yok") end
    add(string.format("6) konan blok %d, silinen %d%s", W.placed or 0, W.gone or 0, W.over and " | 500'den sonrasi izlenmedi: " .. W.over or ""))
end
local HEAD = "sn;ben x;ben y;ben z;hizim x;hizim y;hizim z;bakis x;bakis y;bakis z;kamera x;kamera y;kamera z;kamera bakis x;kamera bakis y;kamera bakis z;fare x;fare y;fare z;tuslar;alet;durum;sol tik;blok x;blok y;blok z;blok hiz x;blok hiz y;blok hiz z;donme x;donme y;donme z;gercek hiz;sahip;guncelleme yasi;fizik giden;fizik gelen;veri giden;veri gelen;ping;fps"
local FHEAD = "sn;kare;parca;x;y;z;donme x;donme y;donme z;hiz x;hiz y;hiz z;gercek hiz x;gercek hiz y;gercek hiz z;ivme x;ivme y;ivme z;acisal x;acisal y;acisal z;hedefe x;hedefe y;hedefe z;konum kuvveti x (hesap);konum kuvveti y (hesap);konum kuvveti z (hesap);yukari kuvvet;net kuvvet x;net kuvvet y;net kuvvet z;yon hatasi derece;mentese acisi;servo tork;kutle;sahip;guncelleme yasi;sabit;tuslar"
local function save(all)   -- sadece yeni satirlar eklenir (kasmasin)
    for _, x in ipairs({{"1_olaylar.txt", W.L, "L"}, {"2_istekler.txt", W.R, "R"}, {"4_olcum.csv", W.C, "C"}, {"3_fizik.csv", W.F, "F"}, {"6_nesneler.csv", W.O or {}, "O"}, {"7_karakter.csv", W.Y.C, "YC"}, {"7_vucut.csv", W.Y.V, "YV"}, {"8_trafik.csv", W.Y.G, "YG"}, {"10_harpun.csv", W.Z.C, "ZC"}}) do
        local n, l, k = x[1], x[2], x[3]
        local from = W.sv[k] or 0
        if all or not appendfile or from == 0 then
            if pcall(function() WF(n, (k == "C" and HEAD .. "\n" or k == "F" and FHEAD .. "\n" or k == "O" and "sn;no;ad;x;y;z;hiz;kontrol;sabit;sen x;sen y;sen z;uzaklik;tuslar;alet\n" or "") .. table.concat(l, "\n") .. "\n") end) then W.sv[k] = #l end
        elseif #l > from then
            if pcall(function() AF(n, table.concat(l, "\n", from + 1) .. "\n") end) then W.sv[k] = #l end
        end
    end
end
W.sifir = function()
    W.R = {}; W.sv = {}; W.id = {}; W.nid = 0; W.rec = {}; W.seq = {}; W.nseq = 0; W.wfr = 0; W.wr = {}; W.wk = {}; W.act = {}; W.pan = {}; W.auto = true; W.pp = nil; W.m = nil; W.ms = nil; W.shot = nil; W.nsnap = nil; W.placed = nil; W.gone = nil; W.over = nil; W.chat = nil; W.rad = nil; W.err = nil; W.stepN = 0; seen = setmetatable({}, {__mode = "k"})
    W.mvt = setmetatable({}, {__mode = "k"}); W.manual = false; W.tsw = nil; W.fsw = nil; W.id0 = 0; W.set = {}; W.wc = {}; W.snapd = {}; W.rq = {}; W.clicks = {}; W.nclick = 0; W.click = nil; W.F = {}; W.fp = nil; W.fdirty = false; W.fine = 0; W.tep = {}; W.dur = {}; W.net = {}; W.rel = setmetatable({}, {__mode = "k"}); W.ndrift = 0; W.mv = nil; W.mass = nil; W.kwait = nil; W.kstop = nil; W.tpos = nil; W.ermax = nil; W.perr = nil; W.other = nil; W.spd = nil; nets = nil; pv = setmetatable({}, {__mode = "k"})
    W.L = {}; W.C = {}; W.req = {}; W.inc = {}; W.keys = {}; W.down = {}; W.S = {}; W.force = {}; W.chg = {}; W.jump = 0; W.nF = 0; W.t0 = os.clock(); W.akt = {}; W.ah = {}; W.kul = {}; W.ayL = {}; W.ilkP = {}; W.okN = nil; W.serr = nil; W.step2 = nil
end
W.start = function()
    if W.on then return end
    W.sifir(); W.on = true
    H.buf = {}; H.wb = {}; H.ab = {}; H.on = false; H.wr = false; if not W.elK then H.kapali = nil; H.neden = nil end; H.hataN = 0; H.bozuk = 0; W.bzk = 0; W.sgt = nil; W.sgD = nil;
    add("TAKIP IZLEYICI v6.5 | " .. os.date("%d.%m.%Y %H:%M:%S") .. " | istek kancasi " .. (not H.set and "gerekince kurulur" or H.nc and "kuruldu" or "KURULAMADI"))
    addR("GIDEN / GELEN ISTEKLER | " .. os.date("%d.%m.%Y %H:%M:%S"))
    W.kerr = nil; W.SC.sifirla(); local okK, eK = pcall(W.K.basla); if okK then okK, eK = pcall(W.X.basla) end; W.yerr = nil; if okK then okK, eK = pcall(W.Y.basla) end; W.zerr = nil; pcall(W.Z.basla); W.verr = nil; pcall(W.V.basla); if not okK then add("NESNE HATASI: " .. tostring(eK)) end
    player(); conn(W.conns, RunS.Heartbeat, function(dt) local ok, e = pcall(step, dt); H.ben = false; if not ok and not W.err then W.err = true; add("OLCUM HATASI: " .. tostring(e)) end end)
    do local l = {}; for k in pairs(W.A) do l[#l + 1] = k end table.sort(l); for _, k in ipairs(l) do if W.A[k] and W.on then W.baslat(k) end end end
    local bu = W.t0
    task.spawn(function() while W.on and W.t0 == bu do task.wait(3); if W.on and W.dirty then W.dirty = false; save() end end end)
end
-- her ayarin acilisi: pahali isler sadece burada yapilir
W.BAS.istek = function() pcall(writes); pcall(requests); H.kur(); H.kapali = nil; H.neden = nil; H.hataN = 0; W.sgt = nil; W.sgD = nil; H.on = true; selftest(); add("ISTEK YOLU | " .. (W.sagBak() and "SAGLAM" or "BOZUK")); K.bagAc() end
W.DUR.istek = function() pcall(requests); H.on = false end
W.BAS.yazma = function() H.kur(); H.kurY(); H.wb = {}; H.ab = {}; H.wr = true end
W.DUR.yazma = function() pcall(writes); H.wr = false end
W.BAS.gelen = function() W.gelenAc(); W.X.dinleAc() end
W.BAS.nesne = function() K.bagAc() end
W.BAS.blok = function() K.bagAc() end
W.BAS.harpun = function() K.bagAc() end
W.BAS.fizik = function() if not W.akt.fiz2 then W.akt.fiz2 = true; W.fzk = true; blocks() end end
W.BAS.karakter = function() for _, z in ipairs(W.ilkP) do add(z) end W.ilkP = {} end
W.BAS.yapi = function() W.V.ac() end
W.BAS.tus = function() W.V.tt = 0; W.V.ilkT = true end
W.BAS.actor = function() W.Y.actorBas() end
W.DUR.actor = function() for _, ev in pairs(GENV.MRLUK_ACTOR.l) do ev:Fire("dur") end end
W.BAS.liste = function() task.spawn(function() task.wait(1); if W.on then local ok, e = pcall(W.Y.liste); if not ok then W.ah.liste = tostring(e); add("LISTE HATASI: " .. tostring(e)) end end end) end
W.DUR.nesne = function() K.seciyor = false end
W.DUR.harpun = function() K.harMod = false end
W.stop = function()
    if not W.on then return end
    pcall(writes); pcall(requests); H.on = false; H.wr = false; pcall(W.SC.bitir); pcall(W.Y.bitir); pcall(W.Z.bitir); do local okV, eV = pcall(W.V.bitir); if not okV then add("YAPI HATASI: " .. tostring(eV)) end end; pcall(W.K.bitir)
    for _, k in ipairs(W.AS) do if W.akt[k[1]] then pcall(W.DUR[k[1]], k[1]) end end   -- script ortuleri geri alinir
    for _, fn in ipairs(W.akt.fiz2 and {result, recipe, compare} or {}) do local ok, e = pcall(fn); FULL = false; if not ok then add("SONUC HATASI: " .. tostring(e)) end end
    W.on = false
    drop(W.conns); drop(W.bc); if W.cc then drop(W.cc) end
    if W.wait then W.wait:Disconnect(); W.wait = nil end
    if W.box then pcall(function() W.box:Destroy() end); W.box = nil end
    W.pp = nil; W.ms = nil; save(true)
    note(hasDir and "Kaydedildi: workspace/MRLUK_Izleyici klas\u{00F6}r\u{00FC}" or "Kaydedildi: MRLUK_Izleyici_ ile ba\u{015F}layan dosyalar")
end

-- ---------------------------------------------------------------- v5 ARAYUZ: tek pencere, sekmeler, kuculunce daire
local K, X = W.K, W.X
local gui = Instance.new("ScreenGui"); gui.Name = "MRLUK_Takip"; gui.ResetOnSpawn = false; gui.DisplayOrder = 1000002
W.gui = gui
if not pcall(function() gui.Parent = gethui() end) or not gui.Parent then if not pcall(function() gui.Parent = CoreGui end) or not gui.Parent then gui.Parent = LP:FindFirstChildOfClass("PlayerGui") end end
local UI = {ayar = {}, dg = {}, sf = {}, sec = {}}; W.UI = UI
do
    local RGB = Color3.fromRGB
    local BG, IC, DG, SEC, YZ, SL = RGB(18, 20, 26), RGB(22, 24, 30), RGB(45, 48, 60), RGB(80, 110, 170), RGB(235, 235, 240), RGB(165, 168, 180)
    -- YESIL sadece "su an kaydediliyor" demektir. gri kapali, kirmizi acik ama calismiyor, sari secili ama kayit durdu
    local HAL = {[0] = DG, [1] = RGB(45, 150, 80), [2] = RGB(170, 50, 50), [3] = RGB(140, 112, 35)}
    local SKM = {["Nesne"] = {"nesne"}, ["İstek"] = {"istek", "gelen", "actor"}, Harpun = {"harpun"}, Alet = {"alet"}, Envanter = {"envanter"}, Ekstra = {"blok", "ses", "animasyon", "pencere", "hata", "can", "isinlanma", "takilma", "prompt", "yazma"}, Karakter = {"karakter", "temas", "vucut"}, Kontrol = {"nesne"}, Trafik = {"trafik", "istek", "gelen"}, Zaman = {"vucut"}, ["Yapı"] = {"yapi", "tus"}, Script = {"s_net", "s_nesne", "s_kare", "s_dosya", "s_komut", "s_fark", "s_ozet"}}
    UI.renk = function()   -- sekme adlari: icinde bir sey kaydediliyorsa yesil
        local her, bz = false, false; for k in pairs(W.A) do local h = W.hal(k); if h == 1 then her = true elseif h == 2 then bz = true end end
        for a, b in pairs(UI.dg) do
            local y, z = false, false; for _, k in ipairs(SKM[a] or {}) do local h = W.hal(k); if h == 1 then y = true elseif h == 2 then z = true end end
            if a == "Ayarlar" or a == "Canlı" or a == "Kayıt" then y = her; z = a == "Ayarlar" and bz end
            b.BackgroundColor3 = a == UI.akt and SEC or z and HAL[2] or y and HAL[1] or DG; b.TextColor3 = a == UI.akt and y and RGB(150, 255, 170) or YZ
        end
        return her
    end    local HS = game:GetService("HttpService")
    pcall(function() UI.ayar = HS:JSONDecode(RF("arayuz.json")) end); if type(UI.ayar) ~= "table" then UI.ayar = {} end
    local function kaydet() pcall(function() WF("arayuz.json", HS:JSONEncode(UI.ayar)) end) end
    local function mk(c, p, par) local o = Instance.new(c); for k, v in pairs(p) do o[k] = v end o.Parent = par return o end
    local function yuv(o, r) mk("UICorner", {CornerRadius = UDim.new(0, r or 6)}, o) end
    local function yazi(par, x, y, w, h, t, sz, renk) return mk("TextLabel", {Position = UDim2.new(0, x, 0, y), Size = w > 0 and UDim2.new(0, w, 0, h) or UDim2.new(1, w, 0, h), BackgroundTransparency = 1, Text = t, TextColor3 = renk or YZ, Font = Enum.Font.GothamBold, TextSize = sz or 12, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true}, par) end
    local vp = Vector2.new(1280, 720); pcall(function() vp = WS.CurrentCamera.ViewportSize end)
    local gw, gh = UI.ayar.w or math.clamp(math.floor(vp.X * 0.36), 400, 560), UI.ayar.h or math.clamp(math.floor(vp.Y * 0.74), 400, 760)
    gw = math.min(gw, math.max(300, vp.X - 20)); gh = math.min(gh, math.max(280, vp.Y - 20))
    local P = mk("Frame", {Name = "Pencere", Size = UDim2.new(0, gw, 0, gh), Position = UDim2.new(0, math.clamp(UI.ayar.x or vp.X - gw - 20, 0, math.max(0, vp.X - 120)), 0, math.clamp(UI.ayar.y or 50, 0, math.max(0, vp.Y - 60))), BackgroundColor3 = BG, BorderSizePixel = 0, Active = true, Draggable = true}, gui)
    yuv(P, 10); mk("UIStroke", {Color = RGB(60, 66, 84), Thickness = 1}, P); UI.P = P
    yazi(P, 10, 4, 150, 24, "Mr.Luk İzleyici", 15, RGB(255, 210, 120))
    local durum = yazi(P, 150, 4, -300, 24, "", 11, RGB(160, 210, 165)); durum.TextWrapped = false
    local bX = mk("TextButton", {Size = UDim2.new(0, 26, 0, 22), Position = UDim2.new(1, -32, 0, 5), BackgroundColor3 = RGB(170, 50, 50), Text = "X", TextColor3 = YZ, Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0}, P); yuv(bX)
    local bM = mk("TextButton", {Size = UDim2.new(0, 84, 0, 22), Position = UDim2.new(1, -120, 0, 5), BackgroundColor3 = RGB(60, 66, 84), Text = "– Küçült", TextColor3 = YZ, Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0}, P); yuv(bM)
    -- sekmeler
    local AD = {"Ayarlar", "Canlı", "Nesne", "İstek", "Analiz", "Harpun", "Alet", "Envanter", "Ekstra", "Karakter", "Kontrol", "Trafik", "Zaman", "Yapı", "Kıyas", "Script", "Ek araç", "Kayıt"}
    local sut = 6; local barH = math.ceil(#AD / sut) * 29
    local bar = mk("Frame", {Size = UDim2.new(1, -12, 0, barH), Position = UDim2.new(0, 6, 0, 32), BackgroundTransparency = 1}, P)
    local G = mk("Frame", {Name = "Icerik", Size = UDim2.new(1, -12, 1, -(barH + 42)), Position = UDim2.new(0, 6, 0, 32 + barH + 4), BackgroundColor3 = IC, BorderSizePixel = 0, ClipsDescendants = true}, P); yuv(G)
    for _, a in ipairs(AD) do UI.sf[a] = mk("Frame", {Name = a, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false}, G) end
    UI.git = function(a)
        if not UI.sf[a] then a = AD[1] end
        UI.akt = a; UI.ayar.sekme = a
        for k, s in pairs(UI.sf) do s.Visible = k == a end; UI.renk()
        UI.yen = true; kaydet()
    end
    for i, a in ipairs(AD) do
        local r, c = math.floor((i - 1) / sut), (i - 1) % sut
        local b = mk("TextButton", {Size = UDim2.new(1 / sut, -4, 0, 26), Position = UDim2.new(c / sut, 2, 0, r * 29), BackgroundColor3 = DG, Text = a, TextColor3 = YZ, Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0}, bar); yuv(b)
        UI.dg[a] = b; b.MouseButton1Click:Connect(function() UI.git(a) end)
    end
    local function dugme(par, x, y, w, t, renk, fn)   -- x, w: genislik orani
        local b = mk("TextButton", {Position = UDim2.new(x, 4, 0, y), Size = UDim2.new(w, -8, 0, 26), BackgroundColor3 = renk or DG, Text = t, TextColor3 = YZ, Font = Enum.Font.GothamBold, TextSize = 11, BorderSizePixel = 0, TextWrapped = true}, par); yuv(b)
        if fn then b.MouseButton1Click:Connect(function() local ok, e = pcall(fn, b); if not ok then note("Hata: " .. tostring(e)) end UI.yen = true end) end
        return b
    end
    local AB = {}   -- butun ayar dugmeleri; renkleri her cizimde tazelenir
    local function ayarD(par, x, y, w, k, ad, sec)
        local b = dugme(par, x, y, w, ad, DG, function() W.cevir(k); if UI.hatirla then UI.hatirla() end end); AB[#AB + 1] = {b, k, ad, sec}; return b
    end
    UI.ayarC = function() for _, x in ipairs(AB) do local h = W.hal(x[2]); local c = HAL[h]; if x[1].BackgroundColor3 ~= c then x[1].BackgroundColor3 = c end; local t = x[3] .. (h == 1 and ": KAYDEDİYOR" or h == 2 and ": ÇALIŞMIYOR" or h == 3 and ": seçili" or ""); if x[1].Text ~= t then x[1].Text = t end end end
    -- satir listesi: gorunen kadar etiket, tiklaninca fn(satir)
    local function liste(par, y, alt, fn)
        local s = mk("ScrollingFrame", {Position = UDim2.new(0, 4, 0, y), Size = UDim2.new(1, -8, 1, -(y + alt)), BackgroundColor3 = RGB(16, 17, 22), BorderSizePixel = 0, ScrollBarThickness = 6, CanvasSize = UDim2.new(0, 0, 0, 0)}, par); yuv(s)
        local H0, et, L = 18, {}, {}
        local o = {s = s, alta = true}
        o.ciz = function()
            local hh = s.AbsoluteSize.Y; local ilk = math.max(0, math.floor(s.CanvasPosition.Y / H0)); local n = math.ceil(hh / H0) + 1
            for i = 1, math.max(n, #et) do
                local e = et[i]
                if not e and i <= n then
                    e = mk("TextButton", {BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, H0), Font = Enum.Font.Code, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = YZ, Text = "", AutoButtonColor = false, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd}, s); et[i] = e
                    e.MouseButton1Click:Connect(function() local v = L[e:GetAttribute("i") or 0]; if v and fn then fn(v[3], v) end end)
                end
                if e then local v = i <= n and L[ilk + i]; e.Visible = v and true or false; if v then e:SetAttribute("i", ilk + i); e.Position = UDim2.new(0, 4, 0, (ilk + i - 1) * H0); e.Text = v[1]; e.TextColor3 = v[2] or YZ end end
            end
        end
        o.ver = function(l, sona)
            local dip = s.CanvasPosition.Y >= #L * H0 - s.AbsoluteSize.Y - 30
            L = l; s.CanvasSize = UDim2.new(0, 0, 0, #l * H0 + 4)
            if sona and dip then s.CanvasPosition = Vector2.new(0, math.max(0, #l * H0 - s.AbsoluteSize.Y + 4)) end
            o.ciz()
        end
        s:GetPropertyChangedSignal("CanvasPosition"):Connect(o.ciz)
        return o
    end
    local function ayrinti(par, h)   -- altta: secilen satirin tamami + kopyala
        local k = mk("ScrollingFrame", {Position = UDim2.new(0, 4, 1, -h), Size = UDim2.new(1, -8, 0, h - 4), BackgroundColor3 = RGB(28, 31, 40), BorderSizePixel = 0, ScrollBarThickness = 6, CanvasSize = UDim2.new(0, 0, 0, 0)}, par); yuv(k)
        pcall(function() k.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
        local t = mk("TextLabel", {Position = UDim2.new(0, 6, 0, 4), Size = UDim2.new(1, -74, 0, 0), BackgroundTransparency = 1, Text = "Ayrıntı için bir satıra tıkla", TextColor3 = YZ, Font = Enum.Font.Code, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true}, k)
        pcall(function() t.AutomaticSize = Enum.AutomaticSize.Y end)
        local b = mk("TextButton", {Position = UDim2.new(1, -64, 0, 4), Size = UDim2.new(0, 54, 0, 20), BackgroundColor3 = DG, Text = "kopyala", TextColor3 = YZ, Font = Enum.Font.GothamBold, TextSize = 10, BorderSizePixel = 0}, k); yuv(b)
        local tam = ""
        b.MouseButton1Click:Connect(function() if setclipboard and tam ~= "" then setclipboard(tam); note("Kopyalandı") end end)
        return function(s) tam = tostring(s); t.Text = #tam > 8000 and tam:sub(1, 8000) .. "\n... (tamamı kopyalanır)" or tam; k.CanvasPosition = Vector2.new(0, 0) end
    end
    local RENK = {NOT = RGB(255, 255, 120), ["TUŞ BAĞI"] = RGB(160, 220, 255), HARPUN = RGB(255, 170, 90), ["DİKKAT"] = RGB(255, 120, 90), TEMAS = RGB(255, 225, 140), KOLTUK = RGB(160, 220, 255), KONTROL = RGB(120, 255, 140), HAREKET = RGB(255, 200, 110), ["VÜCUT"] = RGB(230, 190, 255), KUVVET = RGB(255, 160, 220), SCRIPT = RGB(180, 255, 210), ["GİDEN"] = RGB(130, 200, 255), CEVAP = RGB(150, 235, 160), GELEN = RGB(255, 200, 110), ALET = RGB(210, 170, 255), BLOK = RGB(190, 195, 205), HATA = RGB(255, 120, 120), TAKILMA = RGB(255, 120, 120), ATILMA = RGB(255, 90, 90)}
    local CIZ = {}
    -- ===== AYARLAR =====
    do
        local s = UI.sf["Ayarlar"]
        UI.hatirla = function() local l = {}; for k in pairs(W.A) do if not W.AE[k] then l[#l + 1] = k end end if #l > 0 then table.sort(l); UI.ayar.son = l; kaydet() end end
        dugme(s, 0, 4, 0.34, "HEPSİNİ AÇ", RGB(50, 90, 150), function() W.hepsi(); UI.hatirla() end)
        dugme(s, 0.34, 4, 0.33, "HEPSİNİ KAPAT", RGB(110, 60, 60), function() W.hepsiKapat() end)
        dugme(s, 0.67, 4, 0.33, "SON SEÇTİĞİMİ AÇ", RGB(50, 90, 150), function() local l = {}; for _, k in ipairs(type(UI.ayar.son) == "table" and UI.ayar.son or {}) do if W.AN[k] and not W.AE[k] then l[#l + 1] = k end end if #l == 0 then note("Daha önce bir şey seçmemişsin") return end W.toplu(l, true) end)
        for i, h in ipairs(W.HAZIR) do dugme(s, (i - 1) / 3, 34, 1 / 3, "Hazır: " .. h[1], RGB(70, 60, 110), function() W.toplu(h[2]); UI.hatirla() end) end
        local yz = yazi(s, 8, 62, -12, 28, "", 10, SL)
        local k = mk("ScrollingFrame", {Position = UDim2.new(0, 4, 0, 92), Size = UDim2.new(1, -8, 1, -96), BackgroundColor3 = RGB(16, 17, 22), BorderSizePixel = 0, ScrollBarThickness = 6, CanvasSize = UDim2.new(0, 0, 0, 0)}, s); yuv(k)
        local y = 4
        for _, g in ipairs(W.AL) do
            yazi(k, 8, y, -12, 16, g[1], 11, RGB(255, 210, 120)); y = y + 18
            for i, e in ipairs(g[2]) do ayarD(k, (i - 1) % 2 * 0.5, y + math.floor((i - 1) / 2) * 30, 0.5, e[1], e[2]) end
            y = y + math.ceil(#g[2] / 2) * 30 + 6
        end
        yazi(k, 8, y, -12, 28, "Script özellikleri burada yok: onları Script sekmesinden tek tek elle açarsın.", 10, SL); k.CanvasSize = UDim2.new(0, 0, 0, y + 34)
        CIZ["Ayarlar"] = function()
            local n, b = 0, {}; for a in pairs(W.A) do local h, e = W.hal(a); if h == 1 then n = n + 1 elseif h == 2 then b[#b + 1] = W.AN[a] .. ": " .. tostring(e) end end
            yz.Text = #b > 0 and "KIRMIZI olan çalışmıyor -> " .. table.concat(b, " | ") or n > 0 and n .. " şey kaydediliyor. Yeşil: kaydediliyor, gri: kapalı, kırmızı: çalışmıyor" or "Her şey kapalı. İstediğine bas: yeşil yanar ve kayıt başlar."; yz.TextColor3 = #b > 0 and RENK.HATA or SL
        end
    end
    local function kisa1(s, n) s = tostring(s); return #s > n and s:sub(1, n) .. "..." or s end
    -- ===== CANLI =====
    do
        local s = UI.sf["Canlı"]; local tur = {["GİDEN"] = true, CEVAP = true, GELEN = true, DIGER = true}; local dur = false
        local b = {}
        local function renk() for k, x in pairs(b) do x.BackgroundColor3 = tur[k] and SEC or DG end end
        for i, e in ipairs({{"GİDEN", "Giden"}, {"CEVAP", "Cevap"}, {"GELEN", "Gelen"}, {"DIGER", "Diğer"}}) do b[e[1]] = dugme(s, (i - 1) / 6, 4, 1 / 6, e[2], DG, function() tur[e[1]] = not tur[e[1]]; renk() end) end
        renk()
        local bd; local bg; bg = dugme(s, 4 / 6, 4, 1 / 6, "Birleştir", SEC, function() W.Y.grup = not W.Y.grup; bg.BackgroundColor3 = W.Y.grup and SEC or DG end)
        bd = dugme(s, 5 / 6, 4, 1 / 6, "Duraklat", DG, function() dur = not dur; bd.Text = dur and "Devam" or "Duraklat"; bd.BackgroundColor3 = dur and RGB(190, 130, 30) or DG end)
        local fl = mk("TextBox", {Position = UDim2.new(0, 4, 0, 34), Size = UDim2.new(1, -8, 0, 24), BackgroundColor3 = RGB(32, 35, 45), Text = "", PlaceholderText = "Filtre: istek, alet ya da blok adı yaz", TextColor3 = YZ, Font = Enum.Font.Gotham, TextSize = 12, BorderSizePixel = 0, ClearTextOnFocus = false}, s); yuv(fl)
        local goster = ayrinti(s, 120)
        local l = liste(s, 62, 124, function(e) goster(string.format("[%.3f] %s | %s\n%s", e.t, e.tur, e.ad, e.tam and e.tam() or e.s)) end)
        CIZ["Canlı"] = function()
            if dur then return end
            local o, q = {}, fl.Text:lower()
            for i = #X.A, 1, -1 do local e = X.A[i]
                if (tur[e.tur] or tur[e.tur] == nil and tur.DIGER) and (q == "" or (e.ad .. " " .. e.s .. " " .. e.tur):lower():find(q, 1, true)) then
                    local v; if W.Y.grup then for j = #o, math.max(1, #o - 3), -1 do local y = o[j]; if y[3].tur == e.tur and y[3].ad == e.ad then v = y break end end end   -- art arda ayni olay tek satir
                    if v then v.n = (v.n or 1) + 1; v[1] = string.format("%7.2f %-6s x%d %s | %s", v[3].t, e.tur, v.n, e.ad, v[3].s) else o[#o + 1] = {string.format("%7.2f %-6s %s | %s", e.t, e.tur, e.ad, e.s), RENK[e.tur], e} end
                end
                if #o >= 600 then break end
            end
            local r = {}; for i = #o, 1, -1 do r[#r + 1] = o[i] end
            l.ver(r, true)
        end
    end
    -- ===== NESNE =====
    do
        local s = UI.sf["Nesne"]; local secili
        local bO = dugme(s, 0, 4, 0.5, "", nil, function() if not K.seciyor then W.cevir("nesne", true); if UI.hatirla then UI.hatirla() end end K.seciyor = not K.seciyor end)
        dugme(s, 0.5, 4, 0.25, "Seçileni çıkar", RGB(110, 60, 60), function() if secili and not secili.bitti then K.cikar(secili.o) end end)
        dugme(s, 0.75, 4, 0.25, "Hepsini çıkar", RGB(110, 60, 60), function() for _, t in ipairs(K.T) do if not t.bitti then K.cikar(t.o) end end end)
        yazi(s, 8, 32, -12, 28, "Kendi blokların, haritadaki nesneler ve başka oyuncuların blokları seçilebilir (sadece izlenir). Başkasının sunucuya gönderdiği istek görülemez; sana gelen mesajlar ve bloktaki değişiklik görülür.", 10, SL)
        local lt = mk("Frame", {Position = UDim2.new(0, 0, 0, 62), Size = UDim2.new(1, 0, 0.32, 0), BackgroundTransparency = 1}, s)
        local a = liste(lt, 0, 2, function(t) secili = t; UI.yen = true end)
        local al = mk("Frame", {Position = UDim2.new(0, 0, 0.32, 64), Size = UDim2.new(1, 0, 0.68, -64), BackgroundTransparency = 1}, s)
        local goster = ayrinti(al, 84); local h = liste(al, 0, 88, function(x) goster(x) end)
        CIZ["Nesne"] = function()
            bO.Text = K.seciyor and "SEÇİM AÇIK: nesneye tıkla" or "NESNE EKLE / ÇIKAR"; bO.BackgroundColor3 = K.seciyor and RGB(170, 90, 40) or RGB(40, 110, 130)
            local o = {}
            for _, t in ipairs(K.T) do o[#o + 1] = {string.format("%sN%d %s | %s | %.0f stud/sn | giden %d gelen %d hareket %d", t == secili and "> " or "", t.no, t.ad, t.bitti and "bitti" or t.anc and "SABİT" or t.own and "KONTROL SENDE" or "KONTROL SUNUCUDA", t.h or 0, t.n.git, t.n.gel, t.n.har), t.bitti and SL or t.own and RGB(120, 255, 140) or t.anc and YZ or RGB(255, 160, 130), t} end
            if #o == 0 then o[1] = {"Henüz nesne yok. Yukarıdaki düğmeye bas, sonra bir nesneye tıkla.", SL} end
            a.ver(o)
            if not secili or not table.find(K.T, secili) then secili = K.T[#K.T] end
            local z = {}; if secili then for i = math.max(1, #secili.l - 800), #secili.l do local x = secili.l[i]; z[#z + 1] = {x, x:find("KONTROL", 1, true) and RGB(120, 255, 140) or x:find("ISTEK", 1, true) and RENK["GİDEN"] or x:find("HAREKET", 1, true) and RENK.GELEN or x:find("KAYBOLDU", 1, true) and RENK.HATA or nil, x} end end
            h.ver(z, true)
        end
    end
    -- ===== ISTEK =====
    do
        local s = UI.sf["İstek"]; local goster = ayrinti(s, 190)
        yazi(s, 8, 2, -12, 16, "Kaç kez gitti, sunucu kaç ms'de cevapladı, oyunda ne değiştirdi", 10, SL)
        local l = liste(s, 20, 194, function(x)
            local r, z = x[1], x[2]; local t = {r.ad .. " | gönderen: " .. r.who, string.format("%d kez | saniyede en çok %d | cevap ort %.0f ms, en çok %.0f ms | red %d", r.n, r.hiz, r.nr > 0 and r.ms / r.nr or 0, r.mx, r.red)}
            if z then local c = {}; for k, v in pairs(z.c) do c[#c + 1] = v .. " blok " .. k end t[#t + 1] = "Sonuç: " .. (#c > 0 and table.concat(c, ", ") or "görünen değişiklik yok") end
            for i = 1, 10 do local g = r.arg[i]; if g then t[#t + 1] = "[" .. i .. "] " .. (r.son.bl and r.son.bl[i] and "~" .. r.son.bl[i] .. " bayt, " or "") .. (g.n == 1 and "hep aynı" or "değişiyor, " .. g.n .. " çeşit") end end
            local o = FULL; FULL = true; if r.bt then t[#t + 1] = string.format("Boyut (tahmini): toplam %s, tanesi %s, en büyük %s", W.Y.bb(r.bt), W.Y.bb(r.bt / r.n), W.Y.bb(r.mb)) end; if r.cag then for k, v in pairs(r.cag) do t[#t + 1] = "Çağıran (" .. v .. " kez): " .. k end end; pcall(function() t[#t + 1] = "Son örnek: " .. path(r.o) .. "\n" .. args(r.son.a) end); FULL = o
            goster(table.concat(t, "\n"))
        end)
        CIZ["İstek"] = function()
            local q, o = {}, {}; for k, r in pairs(X.ist) do q[#q + 1] = {r, K.ozet[k]} end
            table.sort(q, function(a, b) return a[1].n > b[1].n end)
            for _, x in ipairs(q) do local r, z = x[1], x[2]; local c = {}; if z then for k, v in pairs(z.c) do c[#c + 1] = v .. " " .. k end end
                o[#o + 1] = {string.format("%5d  %4.0fms  %s (%s)%s%s", r.n, r.nr > 0 and r.ms / r.nr or 0, r.ad, r.who, r.red > 0 and " | RED " .. r.red or "", #c > 0 and " -> " .. table.concat(c, ", ") or ""), r.red > 0 and RGB(255, 150, 130) or r.who == "SCRIPT" and RENK["GİDEN"] or YZ, x} end
            local g = {}; for k, v in pairs(W.inc) do g[#g + 1] = {k, v} end table.sort(g, function(a, b) return a[2] > b[2] end)
            if #g > 0 then o[#o + 1] = {"---- sunucudan gelenler ----", SL} end
            for _, x in ipairs(g) do o[#o + 1] = {string.format("%5d  %s", x[2], x[1]), RENK.GELEN} end
            if #o == 0 then o[1] = {"Henüz istek yok", SL} end
            l.ver(o)
        end
    end
    -- ===== ANALIZ =====
    do
        local s = UI.sf["Analiz"]; local goster
        dugme(s, 0, 4, 0.5, "ANALİZİ YENİLE", RGB(50, 110, 80), function() UI.an = nil end)
        dugme(s, 0.5, 4, 0.5, "Analizi kopyala", DG, function() if setclipboard then setclipboard(table.concat(X.analiz(), "\n")); note("Kopyalandı") end end)
        goster = ayrinti(s, 110); local l = liste(s, 34, 114, function(x) goster(x) end)
        CIZ["Analiz"] = function() if UI.an and os.clock() - UI.an < 5 then return end UI.an = os.clock(); local o = {}; for _, x in ipairs(X.analiz()) do o[#o + 1] = {x, x:sub(1, 3) == "■" and RGB(255, 210, 120) or nil, x} end l.ver(o) end
    end
    -- ===== HARPUN =====
    do
        local s, Z = UI.sf["Harpun"], W.Z; local secili
        local bI = dugme(s, 0, 4, 0.5, "", nil, function() Z.isaret = not Z.isaret; if not Z.isaret then Z.temiz() end end)
        local b = dugme(s, 0.5, 4, 0.5, "", nil, function() K.harMod = not K.harMod; add("HARPUN MODU " .. (K.harMod and "acildi" or "kapandi")) end)
        yazi(s, 8, 32, -12, 28, "Kendi harpunların kendiliğinden bulunur. Ekranda kırmızı nokta değdiği yer, sarı noktalar gittiği yol. Başka harpunu Nesne sekmesinden seç.", 10, SL)
        local goster = ayrinti(s, 210); local l = liste(s, 62, 214, function(x) secili = type(x) == "table" and x or nil; if secili then goster(Z.tam(x)) end end)
        CIZ["Harpun"] = function()
            bI.Text = "Ekranda işaret: " .. (Z.isaret and "AÇIK" or "KAPALI"); bI.BackgroundColor3 = Z.isaret and SEC or DG
            b.Text = "Her tık atış say: " .. (K.harMod and "AÇIK" or "KAPALI"); b.BackgroundColor3 = K.harMod and RGB(170, 90, 40) or DG
            local o = {}; for _, e in ipairs(Z.A) do o[#o + 1] = {Z.satir(e), e.v and RGB(150, 235, 160) or e.bit and RENK.HATA or RENK.GELEN, e} end
            if #o == 0 then o[1] = {not W.A.harpun and "Harpun kaydı kapalı. Ayarlar sekmesinden aç" or #Z.H == 0 and "Arsanda harpun bulunamadı" or #Z.H .. " harpun izleniyor, henüz atış yok", SL} end
            if K.harMod then o[#o + 1] = {"---- tık kayıtları ----", SL}; for _, h in ipairs(K.har) do for _, x in ipairs(h.l) do o[#o + 1] = {x} end end end
            l.ver(o, true); if not secili and #Z.A > 0 and Z.sg ~= Z.A[#Z.A] then goster(Z.tam(Z.A[#Z.A])) end
        end
    end
    -- ===== ALET =====
    do
        local s = UI.sf["Alet"]; local goster = ayrinti(s, 110); local l = liste(s, 4, 114, function(x) goster(x) end)
        CIZ["Alet"] = function() local o = {}
            for k, e in pairs(X.alet) do local t = string.format("%s | %d kez ele alındı, %.1f sn | içinde %d uzak nesne/script", k, e.n, e.sure, #e.ic); o[#o + 1] = {t, W.tool == k and RGB(120, 255, 140) or YZ, t .. "\n" .. table.concat(e.ic, "\n")} end
            table.sort(o, function(a, b) return a[1] < b[1] end); o[#o + 1] = {"---- kullanım sırası ----", SL}
            for i = math.max(1, #X.aletL - 300), #X.aletL do local x = X.aletL[i]; local t = string.format("%8.2f %s %s", x[1], x[2], x[3]); o[#o + 1] = {t, RENK.ALET, t} end
            l.ver(o) end
    end
    -- ===== ENVANTER =====
    do
        local s = UI.sf["Envanter"]; local goster = ayrinti(s, 70); local l = liste(s, 4, 74, function(x) goster(x) end)
        CIZ["Envanter"] = function() local o, d = {}, {}
            for k, e in pairs(K.env) do if e.a ~= e.a0 or e.u ~= e.u0 or e.mx ~= e.u0 or k == "Servo" then d[#d + 1] = {k, e} end end
            table.sort(d, function(a, b) return a[1] < b[1] end)
            for _, x in ipairs(d) do local e = x[2]; local t = string.format("%s | sahip %s -> %s | kullanımda %s -> %s (en çok %s) | boş %s", x[1], f(e.a0), f(e.a), f(e.u0), f(e.u), f(e.mx), f(e.a - e.u)); o[#o + 1] = {t, x[1] == "Servo" and RGB(120, 255, 140) or YZ, t} end
            o[#o + 1] = {"---- değişim sırası ----", SL}; for i = math.max(1, #K.envL - 400), #K.envL do o[#o + 1] = {K.envL[i], nil, K.envL[i]} end
            l.ver(o) end
    end
    -- ===== EKSTRA =====
    do
        local s = UI.sf["Ekstra"]; local E = {{"blok", "Blok kondu/silindi"}, {"ses", "Ses"}, {"animasyon", "Animasyon"}, {"pencere", "Açılan pencere"}, {"hata", "Konsol hatası"}, {"can", "Can değişimi"}, {"isinlanma", "Işınlanma"}, {"takilma", "Takılma (FPS)"}, {"prompt", "E ile kullanma"}}
        for i, e in ipairs(E) do ayarD(s, (i - 1) % 3 / 3, 4 + math.floor((i - 1) / 3) * 30, 1 / 3, e[1], e[2]) end
        ayarD(s, 0, 94, 1, "yazma", "Hangi script neyi değiştiriyor (kasarsa kapat)")
        local l = liste(s, 126, 4)
        CIZ["Ekstra"] = function()
            local o = {}; for i = #X.A, 1, -1 do local e = X.A[i]; if e.tur ~= "GİDEN" and e.tur ~= "CEVAP" and e.tur ~= "GELEN" then o[#o + 1] = {string.format("%7.2f %s | %s | %s", e.t, e.tur, e.ad, e.s), RENK[e.tur]} end if #o >= 300 then break end end
            if #o == 0 then o[1] = {"Henüz olay yok", SL} end l.ver(o) end
    end
    -- ===== KARAKTER =====
    do
        local s, Y = UI.sf["Karakter"], W.Y
        ayarD(s, 0, 4, 0.34, "karakter", "Konum"); ayarD(s, 0.34, 4, 0.33, "temas", "Temas"); ayarD(s, 0.67, 4, 0.33, "vucut", "Vücut")
        local goster = ayrinti(s, 90); local l = liste(s, 34, 94, function(x) goster(x) end)
        CIZ["Karakter"] = function()
            local o, c = {}, Y.canli; local function w(t, r) o[#o + 1] = {t, r, t} end
            if c.p then
                w(string.format("Yer %s | hız %.0f (yatay %.0f, dikey %.0f)", f(c.p), c.h, c.y, c.d), RGB(255, 210, 120))
                w(string.format("Altında: %s | yerden %s stud", c.z, c.yk and string.format("%.1f", c.yk) or "-")); w(string.format("Durum %s | can %s | yürüme hızı %s | zıplama %s", c.st, f(c.can or 0), f(c.ws or 0), f(c.jp or 0)))
                w("Koltuk: " .. (c.ko and nameOf(c.ko) .. (c.gz and " | gaz " .. f(c.gz) .. ", direksiyon " .. f(c.dr) or "") or "oturmuyorsun")); w("Fare: " .. c.f .. " | elde " .. (W.tool or "boş"))
                w(string.format("Toplam yol %.0f stud, en hızlı %.0f", Y.yol, Y.mh))
            else w(W.A.karakter and "Karakter bekleniyor" or "Konum kaydı kapalı", SL) end
            w("---- vücut parçaları (gövdeye göre yer) ----", SL); local me = hrp()
            if me then for _, p in ipairs(Y.pl or {}) do if p.Parent then w(string.format("%-18s %s | hız %.0f | çarpışma %s%s", p.Name, f(me.CFrame:PointToObjectSpace(p.Position)), p.AssemblyLinearVelocity.Magnitude, p.CanCollide and "var" or "yok", p.Anchored and " | SABİT" or "")) else w(p.Name .. " KOPTU", RENK.HATA) end end end
            w("---- değdiklerin ----", SL); local t = table.clone(Y.tl); table.sort(t, function(a, b) if a.ne ~= b.ne then return a.ne > b.ne end return a.n > b.n end)
            for i = 1, math.min(150, #t) do local r = t[i]; local e, q = {}, {}; for k, v in pairs(r.et) do e[#e + 1] = k .. " " .. v .. " kez" end; for k, v in pairs(r.pr) do q[#q + 1] = k .. " " .. v end
                local y = string.format("%4d kez %6.1f sn  %s%s", r.n, r.s + (r.t0 and W.on and os.clock() - r.t0 or 0), r.ad, #e > 0 and "  -> " .. table.concat(e, ", ") or ""); o[#o + 1] = {y, #e > 0 and RENK.TEMAS or nil, y .. "\ndeğen parçaların: " .. table.concat(q, ", ")} end
            l.ver(o)
        end
    end
    -- ===== KONTROL =====
    do
        local s, Y = UI.sf["Kontrol"], W.Y
        local bH = dugme(s, 0, 4, 0.5, "", nil, function() if Y.harita then Y.haritaKapat() else if not W.on then note("Önce bir ayar aç") return end K.bagAc(); Y.harita = true end end)
        local bY; bY = dugme(s, 0.5, 4, 0.5, "BAĞLI YAPILARI BUL", RGB(50, 90, 150), function() if Y.ar then return end Y.ar = true; bY.Text = "Hesaplanıyor..."; task.spawn(function() if not next(K.bl) then pcall(K.bagAc) end local ok, e = pcall(Y.yapilar); Y.ar = false; bY.Text = "BAĞLI YAPILARI BUL"; if not ok then note("Hata: " .. tostring(e)) end; UI.yen = true end) end)
        ayarD(s, 0, 34, 1, "uyari", "Ekran uyarısı (blok kaybı, red, kontrol gitti)")
        local goster = ayrinti(s, 80); local l = liste(s, 64, 84, function(x) goster(x) end)
        CIZ["Kontrol"] = function()
            bH.Text = Y.harita and "HARİTA AÇIK (kapat)" or "KONTROL HARİTASI"; bH.BackgroundColor3 = Y.harita and SEC or DG
            local o = {}; local function w(t, r) o[#o + 1] = {t, r, t} end
            w("Yeşil: kontrol sende", RGB(90, 235, 120)); w("Sarı: ara durum, hesabı sende ama sahibi değilsin (tahmin)", RGB(255, 210, 60)); w("Kırmızı: kontrol sunucuda | Gri: sabit blok", RGB(255, 120, 110))
            if Y.hs then w(string.format("Şimdi: sende %d, ara %d, sunucuda %d, sabit %d", Y.hs.sende, Y.hs.ara, Y.hs.sunucu, Y.hs.sabit), RGB(255, 210, 120)) end
            w("---- bağlı yapılar ----", SL); if not Y.yl then w("Düğmeye basınca bulunur", SL) end
            for i, q in ipairs(Y.yl or {}) do local a, b = Y.yapiYaz(q); w(i .. ") " .. a); o[#o][3] = a .. "\n" .. b; w("    " .. b, q.d.sunucu == 0 and q.sb == 0 and RGB(120, 255, 140) or SL) end
            w("---- kontrol geçişleri ----", SL); for i = math.max(1, #K.kon - 100), #K.kon do w(K.kon[i]) end
            l.ver(o)
        end
    end
    -- ===== TRAFIK =====
    do
        local s, Y = UI.sf["Trafik"], W.Y
        yazi(s, 8, 2, -12, 16, "Boyutlar tahmini. Satıra tıkla: isteğin içindeki her bilginin kaç bayt olduğu", 10, SL)
        local goster = ayrinti(s, 130)
        local l = liste(s, 20, 134, function(r) if type(r) ~= "table" then return goster(r or "") end local t = {r.ad .. " | son istek " .. Y.bb(r.son.bt or 0)}
            for i = 1, math.min(r.son.a.n, 40) do t[#t + 1] = string.format("[%d] %s  %s", i, Y.bb(r.son.bl[i] or 0), kisa1(f(r.son.a[i]), 120)) end; t[#t + 1] = "kalan: isteğin kendi yükü"; goster(table.concat(t, "\n")) end)
        CIZ["Trafik"] = function()
            local o, c = {}, Y.san; if c then o[1] = {string.format("Giden: istek %.1f KB/sn, hareket (fizik) %s", c.ds, Y.ag.ps + Y.ag.pr == 0 and "okunamıyor" or string.format("%.1f KB/sn", c.ps)), RGB(255, 210, 120)}; o[2] = {string.format("Gelen: istek %.1f KB/sn, ping %.0f ms | %d FPS", c.dr, c.pg, c.fps), RGB(255, 210, 120)} end
            o[#o + 1] = {"---- giden isteklerin payı ----", SL}; local q, top = {}, 0; for _, r in pairs(X.ist) do q[#q + 1] = r; top = top + (r.bt or 0) end; table.sort(q, function(a, b) return (a.bt or 0) > (b.bt or 0) end)
            for _, r in ipairs(q) do local y = (r.bt or 0) / math.max(1, top); o[#o + 1] = {string.format("%%%-3.0f %-10s %9s  %5d kez  %s%s", y * 100, string.rep("█", math.ceil(y * 10)), Y.bb(r.bt or 0), r.n, r.ad, (r.by or r.bz) and "  (!)" or ""), (r.by or r.bz) and RENK.HATA or RENK["GİDEN"], r} end
            o[#o + 1] = {"---- gelen isteklerin payı ----", SL}; local g, tg = {}, 0; for k, v in pairs(Y.ge) do g[#g + 1] = {k, v}; tg = tg + v.b end; table.sort(g, function(a, b) return a[2].b > b[2].b end)
            for _, x in ipairs(g) do local y = x[2].b / math.max(1, tg); local z = string.format("%%%-3.0f %-10s %9s  %5d kez  %s", y * 100, string.rep("█", math.ceil(y * 10)), Y.bb(x[2].b), x[2].n, x[1]); o[#o + 1] = {z, RENK.GELEN, z} end
            o[#o + 1] = {"Actor: " .. (Y.actD or "bakılmadı"), SL}; l.ver(o)
        end
    end
    -- ===== ZAMAN =====
    do
        local s, Y = UI.sf["Zaman"], W.Y; local git
        dugme(s, 0, 4, 0.2, "|< Başa", nil, function() if Y.K[1] then Y.oynat(false); git(Y.K[1].t) end end); dugme(s, 0.2, 4, 0.15, "-1 sn", nil, function() git((Y.oz or 0) - 1) end)
        local bO = dugme(s, 0.35, 4, 0.3, "", nil, function() Y.oynat(not Y.oyn and (Y.ov or 1) or false) end); dugme(s, 0.65, 4, 0.15, "+1 sn", nil, function() git((Y.oz or 0) + 1) end)
        local bV; bV = dugme(s, 0.8, 4, 0.2, "Hız 1x", nil, function() Y.ov = Y.ov == 1 and 0.25 or Y.ov == 0.25 and 4 or 1; bV.Text = "Hız " .. Y.ov .. "x" end); Y.ov = 1
        local cb = mk("TextButton", {Position = UDim2.new(0, 8, 0, 38), Size = UDim2.new(1, -16, 0, 18), BackgroundColor3 = RGB(36, 40, 52), Text = "", AutoButtonColor = false, BorderSizePixel = 0}, s); yuv(cb)
        local ic = mk("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = SEC, BorderSizePixel = 0}, cb); yuv(ic)
        local yz = yazi(s, 8, 58, -12, 16, "", 11, SL); dugme(s, 0.7, 76, 0.3, "Hayaleti gizle", RGB(110, 60, 60), Y.hayaletSil)
        yazi(s, 8, 78, -140, 24, "Mavi: senin vücudun, turuncu: izlenen nesneler. Sadece ekranında, karakterine dokunmaz.", 10, SL)
        git = function(t) if #Y.K > 0 then Y.goster(math.clamp(t, Y.K[1].t, Y.K[#Y.K].t)); UI.yen = true end end
        cb.InputBegan:Connect(function(i) local n = i.UserInputType.Name; if (n == "MouseButton1" or n == "Touch") and #Y.K > 0 then local u = math.clamp((i.Position.X - cb.AbsolutePosition.X) / math.max(1, cb.AbsoluteSize.X), 0, 1); git(Y.K[1].t + u * (Y.K[#Y.K].t - Y.K[1].t)) end end)
        local goster = ayrinti(s, 90); local l = liste(s, 106, 94, function(e) goster(string.format("[%.3f] %s | %s\n%s", e.t, e.tur, e.ad, e.tam and e.tam() or e.s)) end)
        CIZ["Zaman"] = function()
            bO.Text = Y.oyn and "|| Duraklat" or "> OYNAT"; bO.BackgroundColor3 = Y.oyn and RGB(190, 130, 30) or RGB(45, 130, 70)
            if #Y.K == 0 then yz.Text = "Kayıt yok (Ayarlar'da Vücut kaydı açık olmalı)"; l.ver({}) return end
            local a, b = Y.K[1].t, Y.K[#Y.K].t; local t = math.max(a, Y.oz or a); ic.Size = UDim2.new(math.clamp((t - a) / math.max(0.01, b - a), 0, 1), 0, 1, 0)
            yz.Text = string.format("%.1f sn  (kayıt %.0f - %.0f sn, %d kare)", t, a, b, #Y.K)
            local o = {}; for _, e in ipairs(Y.cevre(t)) do if #o >= 300 then break end o[#o + 1] = {string.format("%s%7.2f %s %s | %s", math.abs(e.t - t) < 0.15 and "> " or "  ", e.t, e.tur, e.ad, e.s), RENK[e.tur], e} end
            l.ver(o)
        end
    end
    -- ===== YAPI =====
    do
        local s, V = UI.sf["Yapı"], W.V; local mod, ms = "ozet", nil
        local bO; bO = dugme(s, 0, 4, 0.5, "YAPIYI OKU", RGB(50, 90, 150), function() if V.ok_ then return end V.ok_ = true; bO.Text = "Okunuyor..."; task.spawn(function() local ok, q, e = pcall(V.oku, true); V.ok_ = false; bO.Text = "YAPIYI OKU"; if ok and q then V.sk = q; pcall(V.tusBak, true); ms = nil else ms = "Okunamadı: " .. tostring(ok and e or q) end; UI.yen = true end) end)
        local bK; bK = dugme(s, 0.5, 4, 0.5, "DOSYAYA KAYDET (.Build)", RGB(50, 110, 80), function() if V.ok_ then return end V.ok_ = true; bK.Text = "Kaydediliyor..."; task.spawn(function() local ok, ad, e = pcall(V.kaydet); V.ok_ = false; bK.Text = "DOSYAYA KAYDET (.Build)"; ms = ok and ad and "Kaydedildi: " .. DIR .. "/" .. ad .. ".Build ve .txt" or "Kaydedilemedi: " .. tostring(ok and e or ad); note(ms); UI.yen = true end) end)
        local B = {}; for i, e in ipairs({{"ozet", "Özet"}, {"tus", "Tuşlar"}, {"blok", "Bloklar"}, {"fark", "Değişen"}}) do B[e[1]] = dugme(s, (i - 1) * 0.25, 34, 0.25, e[2], DG, function() mod = e[1] end) end
        local goster = ayrinti(s, 130); local l = liste(s, 64, 134, function(x) goster(type(x) == "table" and V.detay(x) or x) end)
        CIZ["Yapı"] = function()
            for k, b in pairs(B) do b.BackgroundColor3 = k == mod and SEC or DG end
            local o, q = {}, V.sk or V.son or V.ilk; local function w(t, r, x) o[#o + 1] = {t, r, x or t} end
            if ms then w(ms, RGB(255, 210, 120)) end
            if mod == "tus" then
                local t = V.tusSatir(); w("---- hangi tuş neyi çalıştırır ----", SL); for _, x in ipairs(t) do w(x, RENK["TUŞ BAĞI"]) end; if #t == 0 then w("Kontrole bağlı tuş yok", SL) end
                w("---- bloklar ----", SL); local n = 0; for m, b in pairs(V.tb) do n = n + 1; if n > 300 then break end for _, x in ipairs(b) do w(m.Name .. " | " .. V.bagYaz(x)) end end
            elseif mod == "fark" then
                local fk, fs = V.fk, V.fs; if V.ilk and V.sk and V.sk.t > V.ilk.t then if V.fq ~= V.sk then V.fq = V.sk; V.f1, V.f2 = V.fark(V.ilk, V.sk) end fk, fs = V.f1, V.f2 end
                if not fk then w("Kayıt başında yapı okunur. Sonra 'YAPIYI OKU'ya bas ya da kaydı durdur, fark burada çıkar.", SL) else w("Kayıt başından beri: " .. fs, RGB(255, 210, 120)); for _, x in ipairs(fk) do w(x, x:sub(1, 5) == "KAYIP" and RENK.HATA or nil) end end
            elseif not q then w("Henüz okunmadı. 'YAPIYI OKU'ya bas.", SL)
            elseif mod == "blok" then for _, e in ipairs(q.L) do w(string.format("#%-4d %-16s %s | boyut %s | %s%s%s", e.id, e.n, f(e.p), f(e.s), e.a and "sabit" or e.own and "KONTROL SENDE" or "serbest", e.cc and "" or " | çarpışma yok", e.b and " | tuşlu" or ""), e.b and RENK["TUŞ BAĞI"] or not e.a and RGB(150, 235, 160) or nil, e) end
            else local a, t = V.sayim(q); w(a, RGB(255, 210, 120)); w("arsa: " .. (q.z and q.z.Name or "bulunamadı, konumlar dünya konumu")); for _, x in ipairs(t) do w("  " .. x) end end
            l.ver(o)
        end
    end
    -- ===== KIYAS =====
    do
        local s, Y = UI.sf["Kıyas"], W.Y; local L2 = Y.kiyasla()
        local function sk(h) local z, e = Y.sakla(h); note(z and h .. " olarak saklandı (" .. z.kim .. ")" or "Saklanamadı: " .. tostring(e)); L2 = Y.kiyasla() end
        dugme(s, 0, 4, 0.34, "A OLARAK SAKLA", RGB(50, 90, 150), function() sk("A") end); dugme(s, 0.34, 4, 0.33, "B OLARAK SAKLA", RGB(50, 110, 80), function() sk("B") end)
        dugme(s, 0.67, 4, 0.33, "A ile B'yi KIYASLA", RGB(120, 100, 30), function() L2 = Y.kiyasla() end)
        dugme(s, 0, 34, 1, "OYUN LİSTESİ ve GÜNCELLEME FARKI", nil, function() if Y.ls then L2 = Y.ls else L2 = {"Liste hazırlanıyor..."}; task.spawn(function() local ok, e = pcall(Y.liste); L2 = ok and Y.ls or {"Hata: " .. tostring(e)}; UI.yen = true end) end end)
        local goster = ayrinti(s, 70); local l = liste(s, 64, 74, function(x) goster(x) end)
        CIZ["Kıyas"] = function() local o = {}; for _, x in ipairs(L2) do o[#o + 1] = {x, x:find("daha iyi", 1, true) and RGB(150, 235, 160) or x:sub(1, 1) == "+" and RGB(150, 235, 160) or x:sub(1, 1) == "-" and RENK.HATA or nil, x} end l.ver(o) end
    end
    -- ===== SCRIPT =====
    do
        local s, S = UI.sf["Script"], W.SC; local mod = "ozet"
        for i, e in ipairs(W.AS) do local r1 = i <= 4; ayarD(s, r1 and (i - 1) * 0.25 or (i - 5) / 3, r1 and 4 or 34, r1 and 0.25 or 1 / 3, e[1], e[2]) end
        local yz = yazi(s, 8, 62, -12, 28, "", 10, SL)
        local B = {}; for i, e in ipairs({{"ozet", "Özet"}, {"sira", "Sırayla"}, {"kare", "Her kare"}, {"fark", "Açılış farkı"}}) do B[e[1]] = dugme(s, (i - 1) * 0.2, 92, 0.2, e[2], DG, function() mod = e[1] end) end
        dugme(s, 0.8, 92, 0.2, "Kopyala", nil, function() if setclipboard then setclipboard(table.concat(S.rapor(), "\n")); note("Kopyalandı") end end)
        local goster = ayrinti(s, 90); local l = liste(s, 122, 94, function(x) goster(x) end)
        local ft, fl = 0, {}
        CIZ["Script"] = function()
            for k, b in pairs(B) do b.BackgroundColor3 = k == mod and SEC or DG end
            local hs, ac = {}, false; for _, e in ipairs(W.AS) do if W.A[e[1]] then ac = true end if S.hata[e[1]] then hs[#hs + 1] = e[2] .. ": " .. S.hata[e[1]] end end
            yz.Text = #hs > 0 and "ÇALIŞMIYOR -> " .. table.concat(hs, " | ") or ac and "Şimdi izlemek istediğin scripti çalıştır. Kodunu çözmez, sadece ne yaptığını yazar." or "Hepsi kapalı. Önce buradan istediklerini aç, SONRA scripti çalıştır."; yz.TextColor3 = #hs > 0 and RENK.HATA or SL
            local o = {}; local function w(t, r, d) o[#o + 1] = {t, r, d or t} end
            if mod == "ozet" then
                if not W.kul.s_ozet then w("Özet kapalı. Yukarıdan 'Özet'i aç.", SL) else for _, x in ipairs(S.ozet()) do w(x, x:sub(1, 3) == "■" and RGB(255, 210, 120) or x:sub(1, 3) == "(!)" and RENK.HATA or x:find("TAHMİN", 1, true) and RGB(150, 235, 160) or nil) end end
            elseif mod == "sira" then
                local q = S.sirayla(); for i = math.max(1, #q - 800), #q do local x = q[i]; w(x[1], x[3]:find("YOLLADI", 1, true) and RENK.HATA or x[3]:find("KOD", 1, true) and RENK.GELEN or x[3]:find("KUVVET", 1, true) and RENK.KUVVET or nil, x[2]) end
                if #o == 0 then w("Henüz bir şey yok", SL) end
            elseif mod == "kare" then
                if not W.kul.s_kare then w("Her kare kapalı. Yukarıdan aç.", SL) else
                    w("---- her kare çalışan işler ----", SL); local n = 0; for _, b in pairs(S.bag) do n = n + 1; w(string.format("%s (%s) | %s:%s %s| %s%s", b.s[1], b.s[2], S.ad(b.r), tostring(b.sat), b.ad and b.ad ~= "" and b.ad .. " " or "", b.once and "zaten vardı" or string.format("%.1f sn'de kuruldu", b.t), b.bit and ", KALKTI" or ""), b.bit and SL or not b.once and RGB(150, 235, 160) or nil) end
                    if n == 0 then w(type(getconnections) == "function" and "görülmedi" or "executor bağlantıları okutmuyor", SL) end
                    w("---- neyi ne sıklıkla yazıyor ----", SL); for _, x in ipairs(S.kareL()) do w(x[1], x[2] and RGB(255, 210, 120) or nil) end
                end
            else
                if not W.kul.s_fark then w("Açılış farkı kapalı. Yukarıdan aç: o anki hal 'ÖNCE' sayılır.", SL) else
                    if W.on and os.clock() - ft > 2 then ft = os.clock(); fl = S.fark() elseif S.fs then fl = S.fs end
                    w(string.format("%.0f. saniyedeki halden bu yana değişenler:", S.ont or 0), SL); for _, x in ipairs(fl) do local c = x:sub(1, 1); w(x, c == "+" and RGB(150, 235, 160) or c == "-" and RENK.HATA or RENK.GELEN) end; if #fl == 0 then w("fark yok", SL) end
                end
            end
            l.ver(o, mod == "sira")
        end
    end
    -- ===== EK ARACLAR: eski izleyiciler pencerenin icinde =====
    do
        local s = UI.sf["Ek araç"]; local LI = {{"tam", "TAM"}, {"efekt", "EFEKT"}, {"yapi", "YAPI KAYDET"}, {"dup", "ÇOĞALTMA"}, {"dupk", "ÇOĞ. HIZI"}, {"envanter", "HARCAMA"}}
        local b, acik = {}, {}
        local yer = mk("ScrollingFrame", {Position = UDim2.new(0, 4, 0, 82), Size = UDim2.new(1, -8, 1, -86), BackgroundColor3 = RGB(16, 17, 22), BorderSizePixel = 0, ScrollBarThickness = 6, CanvasSize = UDim2.new(0, 0, 0, 0)}, s); yuv(yer)
        local bil = yazi(s, 8, 64, -12, 16, "Birine bas: penceresi burada açılır. Hepsi kendi dosyasına ayrıca yazar.", 10, SL)
        local function kokler() local r = {CoreGui, LP:FindFirstChildOfClass("PlayerGui")}; pcall(function() r[#r + 1] = gethui() end) return r end
        local function guiler() local t = {}; for _, r in ipairs(kokler()) do pcall(function() for _, g in ipairs(r:GetChildren()) do if g:IsA("ScreenGui") then t[g] = true end end end) end return t end
        local function olcek(a) local sc = math.clamp((yer.AbsoluteSize.X - 10) / math.max(100, a.w), 0.5, 1.3); pcall(function() a.sc.Scale = sc end); yer.CanvasSize = UDim2.new(0, 0, 0, a.h * sc + 8) end
        local function goster(k)
            for n, a in pairs(acik) do if a.f.Parent then a.f.Visible = n == k end end
            local a = acik[k]; if a then olcek(a) end
            for n, x in pairs(b) do x.BackgroundColor3 = n == k and SEC or acik[n] and RGB(45, 120, 80) or DG end
        end
        UI.ekAc = function(k)
            if acik[k] and acik[k].f.Parent then goster(k) return true end
            local fn = UI.EK and UI.EK[k]; if not fn then bil.Text = "Bu araç dosyada yok" return end
            add("EK ARAC ACILDI | " .. k); task.delay(0.5, function() if not W.sagBak() then UI.yen = true end end); pcall(H.kur); local once = guiler(); local ok, e = pcall(fn); if not ok then bil.Text = "Açılamadı: " .. tostring(e) return end
            local en, al
            for g in pairs(guiler()) do if not once[g] and g ~= gui then for _, c in ipairs(g:GetChildren()) do if c:IsA("Frame") then local x = c.Size.X.Offset * c.Size.Y.Offset; if not al or x > al then en, al = c, x end end end end end
            if not en then   -- cercevesiz arac: parcalari bir cerceveye toplanir
                for g in pairs(guiler()) do if not once[g] and g ~= gui and not en then
                    local w, h, l = 0, 0, {}
                    for _, c in ipairs(g:GetChildren()) do if c:IsA("GuiObject") then l[#l + 1] = c; w = math.max(w, c.Position.X.Offset + c.Size.X.Offset); h = math.max(h, c.Position.Y.Offset + c.Size.Y.Offset) end end
                    if #l > 0 then en = mk("Frame", {Size = UDim2.new(0, w + 12, 0, h + 12), BackgroundTransparency = 1}, g); for _, c in ipairs(l) do c.Parent = en end end
                end end
            end
            if not en then bil.Text = "Açıldı, kendi penceresini kullanıyor" return true end
            local a = {f = en, w = en.Size.X.Offset, h = en.Size.Y.Offset}
            pcall(function() en.Draggable = false end); en.Parent = yer; en.Position = UDim2.new(0, 4, 0, 4)
            pcall(function() en.AnchorPoint = Vector2.new(0, 0) end); a.sc = mk("UIScale", {Scale = 1}, en)
            acik[k] = a; goster(k); bil.Text = "Hepsi kendi dosyasına ayrıca yazar. Aynı anda az araç aç, kasmasın."; return true
        end
        for i, e in ipairs(LI) do b[e[1]] = dugme(s, (i - 1) % 3 / 3, 4 + math.floor((i - 1) / 3) * 30, 1 / 3, e[2], DG, function() UI.ekAc(e[1]) end) end
    end
    -- ===== KAYIT =====
    do
        local s = UI.sf["Kayıt"]
        local bS = dugme(s, 0, 4, 0.6, "", nil, function() if W.on then W.stop() elseif next(W.A) then W.start() else note("Önce Ayarlar'dan bir şey aç"); UI.git("Ayarlar") end end)
        dugme(s, 0.6, 4, 0.4, "İŞARET KOY (F8)", RGB(120, 100, 30), function() K.isaret() end)
        dugme(s, 0, 34, 0.5, "ŞİMDİ KAYDET", RGB(50, 90, 150), function() if not W.on then note("Kayıt açık değil") return end K.rapor(); note("0_RAPOR.txt yazıldı") end)
        local bK = dugme(s, 0.5, 34, 0.5, "", nil, function() W.mine = not W.mine; add("KAYDEDILEN: " .. (W.mine and "bizim test" or "diger script")) end)
        local STEP = {"Diğer scripti aç, yapıyı KUR", "5 sn hiçbir şeye dokunma", "Sadece W ile sür (5 sn)", "A, S, D: tek tek bas", "Space, sonra Ctrl", "BOOST aç/kapat, her birinde W", "5 sn hiçbir şeye dokunma", "Durdur, 5 sn bekle, KAYDET"}
        local bN = dugme(s, 0, 64, 1, "", RGB(70, 60, 110), function() if W.on and (W.stepN or 0) < #STEP then W.stepN = (W.stepN or 0) + 1; add("######## ADIM " .. W.stepN .. " | " .. STEP[W.stepN]); addR(string.format("[%8.3f] ######## ADIM %d", os.clock() - W.t0, W.stepN)) end end)
        dugme(s, 0, 94, 1, "NOT YAZ (F7): o anda ne olduğunu yaz", RGB(120, 100, 30), function() UI.notAc() end)
        local y = yazi(s, 8, 128, -12, 260, "", 12); y.TextYAlignment = Enum.TextYAlignment.Top
        CIZ["Kayıt"] = function()
            bS.Text = W.on and "■ DURDUR VE KAYDET" or "● KAYDI BAŞLAT"; bS.BackgroundColor3 = W.on and RGB(160, 60, 60) or RGB(50, 90, 150)
            bK.Text = "Kaydedilen: " .. (W.mine and "BİZİM TEST" or "DİĞER SCRIPT")
            local n = W.stepN or 0; bN.Text = n == 0 and "Sürüş testi adımları: başlat" or "Adım " .. n .. "/" .. #STEP .. ": " .. STEP[n] .. (n < #STEP and "  (bitti → sonraki)" or "")
            y.Text = "İstek yolu: " .. (H.kapali and (W.sgD or "kapalı") .. " | " .. tostring(H.neden) or (H.set and "SAĞLAM, 5 sn'de bir denenir" or "dokunulmadı (kanca kurulmadı)") .. ((H.bozuk or 0) > 0 and " (" .. H.bozuk .. " kez düzeltildi)" or "")) .. "\n" .. string.format("Kayıt: %s\n%d olay, %d istek satırı, %d nesne, %d işaret, %d not\n\nBana gönderilecek dosya: workspace/%s/0_RAPOR.txt\n\nDiğer dosyalar aynı klasörde:\n1_olaylar.txt  her şey sırayla\n2_istekler.txt  bütün istekler, cevaplar, sonuçlar\n3_fizik, 4_olcum, 6_nesneler, 7_karakter, 7_vucut, 8_trafik, 10_harpun (.csv)  sayılar\n9_kiyas.txt, 9_oyun_listesi.txt  kıyas ve oyun listesi\n11_yapi_bas / 11_yapi_son (.Build ve .txt)  yapının bütün verisi\n12_script.txt  script analizi\n\nBu izleyici sadece okur: istek göndermez, hiçbir şeyi değiştirmez.", W.on and string.format("%.0f sn", os.clock() - W.t0) or "durdu", #W.L, #W.R, #K.T, #K.isr, #W.V.nt, DIR)
        end
    end
    -- ===== kucult / daire =====
    local D0 = mk("TextButton", {Name = "Daire", Size = UDim2.new(0, 58, 0, 58), Position = UDim2.new(0, math.clamp(UI.ayar.dx or 20, 0, math.max(0, vp.X - 60)), 0, math.clamp(UI.ayar.dy or math.floor(vp.Y / 2), 0, math.max(0, vp.Y - 60))), BackgroundColor3 = RGB(40, 150, 90), Text = "İZ", TextColor3 = YZ, Font = Enum.Font.GothamBold, TextSize = 13, TextWrapped = true, BorderSizePixel = 0, AutoButtonColor = false, Visible = false, Active = true}, gui)
    yuv(D0, 29); mk("UIStroke", {Color = RGB(255, 255, 255), Thickness = 2, Transparency = 0.35}, D0)
    -- not kutusu: F7. An, F7'ye basildigi andir; yazarken gecen sure sayilmaz
    local NK = mk("Frame", {Name = "Not", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -120), Size = UDim2.new(0, 420, 0, 64), BackgroundColor3 = BG, BorderSizePixel = 0, Visible = false, Active = true, ZIndex = 20}, gui); yuv(NK, 10); mk("UIStroke", {Color = RGB(255, 210, 120), Thickness = 1}, NK)
    local ny = yazi(NK, 10, 4, -20, 18, "", 11, RGB(255, 210, 120)); ny.ZIndex = 21
    local nk = mk("TextBox", {Position = UDim2.new(0, 8, 0, 26), Size = UDim2.new(1, -16, 0, 30), BackgroundColor3 = RGB(32, 35, 45), Text = "", PlaceholderText = "Örnek: robot burada devrildi  (bitince Enter)", TextColor3 = YZ, Font = Enum.Font.Gotham, TextSize = 13, BorderSizePixel = 0, ClearTextOnFocus = false, ZIndex = 21}, NK); yuv(nk)
    local nan
    UI.notAc = function()
        if not W.on then note("Önce kaydı başlat") return end
        if NK.Visible then return end
        nan = os.clock() - W.t0; ny.Text = string.format("NOT  |  an: %.1f sn  |  boş bırakıp Enter = vazgeç", nan); nk.Text = ""; NK.Visible = true
        task.defer(function() task.wait(); pcall(function() nk:CaptureFocus(); nk.Text = "" end) end)
    end
    nk.FocusLost:Connect(function(enter) if not NK.Visible then return end local t = nk.Text; NK.Visible = false; if W.on and nan then W.V.not_(nan, t) end nan = nil; UI.yen = true end)
    UI.kucult = function() P.Visible = false; D0.Visible = true end
    UI.buyut = function() D0.Visible = false; P.Visible = true; UI.yen = true end
    bM.MouseButton1Click:Connect(UI.kucult)
    local bas, boy
    local function tik(i) local n = i.UserInputType.Name; return n == "MouseButton1" or n == "Touch" end
    D0.InputBegan:Connect(function(i) if tik(i) then bas = {i.Position.X, i.Position.Y, D0.AbsolutePosition.X, D0.AbsolutePosition.Y} end end)
    local tut = mk("TextButton", {Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(1, -18, 1, -18), BackgroundColor3 = RGB(60, 66, 84), Text = "◢", TextColor3 = YZ, Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0, ZIndex = 10}, P)
    tut.InputBegan:Connect(function(i) if tik(i) then boy = {i.Position.X, i.Position.Y, P.AbsoluteSize.X, P.AbsoluteSize.Y}; P.Draggable = false end end)
    UI.c1 = UIS.InputChanged:Connect(function(i)
        local n = i.UserInputType.Name; if n ~= "MouseMovement" and n ~= "Touch" then return end
        if bas then local dx, dy = i.Position.X - bas[1], i.Position.Y - bas[2]; if bas[5] or dx * dx + dy * dy > 36 then bas[5] = true; D0.Position = UDim2.new(0, bas[3] + dx, 0, bas[4] + dy) end end
        if boy then P.Size = UDim2.new(0, math.clamp(boy[3] + i.Position.X - boy[1], 320, 1000), 0, math.clamp(boy[4] + i.Position.Y - boy[2], 300, 1100)) end
    end)
    UI.c2 = UIS.InputEnded:Connect(function(i)
        if not tik(i) then return end
        if bas then local s = bas[5]; bas = nil; if s then UI.ayar.dx = D0.AbsolutePosition.X; UI.ayar.dy = D0.AbsolutePosition.Y; kaydet() else UI.buyut() end end
        if boy then boy = nil; P.Draggable = true; UI.ayar.w = P.AbsoluteSize.X; UI.ayar.h = P.AbsoluteSize.Y; kaydet(); UI.yen = true end
        if P.Visible and (UI.ayar.x ~= P.AbsolutePosition.X or UI.ayar.y ~= P.AbsolutePosition.Y) then UI.ayar.x = P.AbsolutePosition.X; UI.ayar.y = P.AbsolutePosition.Y; kaydet() end
    end)
    UI.ciz = function()
        H.ben = true; UI.renk(); UI.ayarC()
        local n = X.say["GİDEN"] or 0
        if D0.Visible then D0.BackgroundColor3 = W.on and RGB(40, 150, 90) or RGB(90, 94, 106); D0.Text = "İZ\n" .. (n >= 1000 and string.format("%.1fk", n / 1000) or n); H.ben = false return end
        durum.Text = W.on and string.format("● %.0f sn • giden %d • gelen %d", os.clock() - W.t0, n, X.say.GELEN or 0) or "durdu"; if H.kapali and W.on and W.A.istek then durum.Text = "! istek izleme çalışmıyor (Ayarlar)" end; if W.on and not next(W.A) then durum.Text = "kayıt açık ama her şey kapalı" end; if SKM[UI.akt] and UI.akt ~= "Script" then local v = false; for _, k in ipairs(SKM[UI.akt]) do if W.A[k] then v = true end end if not v then durum.Text = "bu sekme kapalı: Ayarlar'dan aç" end end; durum.TextColor3 = H.kapali and W.A.istek and RGB(255, 120, 90) or W.on and next(W.A) and RGB(140, 220, 150) or SL
        local c = CIZ[UI.akt]; if c then local ok, e = pcall(c); if not ok and not UI.hata then UI.hata = true; add("ARAYUZ HATASI (" .. tostring(UI.akt) .. "): " .. tostring(e)); durum.Text = "arayüz hatası: " .. tostring(e) end end
        H.ben = false
    end
    bX.MouseButton1Click:Connect(function() W.close() end)
end
W.close = function() pcall(W.stop); pcall(W.SC.geriAl); pcall(W.Y.kapat); pcall(W.Z.kapat); pcall(function() UI.c1:Disconnect(); UI.c2:Disconnect() end); pcall(function() gui:Destroy() end); GENV.MRLUK_TAKIP = nil end
UI.EK = IZ
W.sifir(); K.sifirla(); UI.git("Ayarlar"); UI.ciz()   -- hicbir sey kendiliginden baslamaz
task.spawn(function() while gui.Parent do UI.yen = false; UI.ciz(); local t = 0; while t < 0.5 and not UI.yen do task.wait(0.05); t = t + 0.05 end end end)
note("Her şey kapalı. Ayarlar sekmesinden istediğini aç.")
