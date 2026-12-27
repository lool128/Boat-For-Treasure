-- SPRB_Boss surum=1 api=1
-- Placer bunu kendisi indirir ve calistirir; tek basina calismaz
local A = ...
if type(A) ~= "table" or A.api ~= 1 then return end
local GENV, LP, gui, log, notify, corner = A.GENV, A.LP, A.gui, A.log, A.notify, A.corner
local D, L_ = A.X.D, A.X.L
local R_ = D.arac
if not R_ then error("SPRB_Labirent eski: yenisi gerekli") end
local yapi, rng, RX, RY, RZ, disk, silx, serit, ton, dikit, kemik, kafatasi, NE, PO, IB, WB, GB, OB, SB, KB, KY, MT, AC, KZ, SR_, SY, KEM = R_.yapi, R_.rng, R_.RX, R_.RY, R_.RZ, R_.disk, R_.silx, R_.serit, R_.ton, R_.dikit, R_.kemik, R_.kafatasi, R_.NE, R_.PO, R_.IB, R_.WB, R_.GB, R_.OB, R_.SB, R_.KB, R_.KY, R_.MT, R_.AC, R_.KZ, R_.SR, R_.SY, R_.KEM
do
    -- ===== ORTAK KIT (buyuk sahneler) =====
    local pi, sin, cos, floor, max, min, sqrt, exp, abs = math.pi, math.sin, math.cos, math.floor, math.max, math.min, math.sqrt, math.exp, math.abs
    local V3, I0 = Vector3.new, CFrame.new()
    local PL, ME, CO, BR, WO, SW, ST, GR, MA, GL, IC, OBS, KUM, GO, KOM = "PlasticBlock", "MetalBlock", "ConcreteBlock", "BrickBlock", "WoodBlock", "SmoothWoodBlock", "StoneBlock", "GrassBlock", "MarbleBlock", "GlassBlock", "IceBlock", "ObsidianBlock", "SandBlock", "GoldBlock", "CoalBlock"
    local function pol(a, r, y) return V3(sin(a) * r, y or 0, cos(a) * r) end
    local function yon(p, d, up)
        local z = d.Unit; up = up or V3(0, 1, 0); if abs(z:Dot(up)) > 0.98 then up = V3(1, 0, 0) end
        local x = up:Cross(z).Unit; local y = z:Cross(x)
        return CFrame.new(p.X, p.Y, p.Z, x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z)
    end
    local function wr(a) return (a + pi) % (2 * pi) - pi end
    local function kit(tohum)
        local K = {}; local Y = yapi(); local R = rng(tohum); local f = R.f; K.Y, K.R, K.f = Y, R, f
        K.A = function(cf, a, b, c, col, o) local T0 = Y.T; Y.T = T0 * cf; Y.add(0, 0, 0, a, b, c, col, nil, o); Y.T = T0 end
        K.kir = function(p, q, w, h, col, o, rol, up) local d = q - p; K.A(yon((p + q) / 2, d, up) * RZ(rol or 0), w, h, d.Magnitude + min(w, h) * 0.3, col, o) end
        K.dal = function(p, q, r, col, o) K.kir(p, q, r * 1.8, r * 1.8, col, o, 0); K.kir(p, q, r * 1.8, r * 1.8, col, o, 45) end
        K.sk = function(c, d) return ton(c, 1 + (f() - 0.5) * (d or 0.16)) end
        K.sec = function(l) return l[R.i(1, #l)] end
        K.o8 = function(x, y, z, w, h, col, o) Y.add(x, y, z, w, h, w, col, nil, o); Y.add(x, y, z, w, h, w, col, RY(45), o) end
        K.in_ = function(cf, fn) local T0 = Y.T; Y.T = T0 * cf; fn(); Y.T = T0 end
        K.kaya = function(p, w, c, m) for i = 1, 3 do K.A(CFrame.new(p.X + (f() - 0.5) * w * 0.7, p.Y + w * (0.12 + f() * 0.16), p.Z + (f() - 0.5) * w * 0.7) * RY(f() * 180) * RX(f() * 30 - 15) * RZ(f() * 24 - 12), w * (0.6 + f() * 0.5), w * (0.5 + f() * 0.4), w * (0.6 + f() * 0.4), K.sk(c, 0.3), {n = m or ST}) end end
        -- 150 studdan uzun sabit blok: uzun kenari boyunca esit parcalara bolunur (tasimasi yavas / sapabilir)
        K.bol = function(P)
            local n0 = #Y.b; for i = 1, n0 do local b = Y.b[i]; if not b.k then local j = b.s[1] >= b.s[2] and (b.s[1] >= b.s[3] and 1 or 3) or (b.s[2] >= b.s[3] and 2 or 3)
                if b.s[j] > 150 then local n = math.ceil(b.s[j] / 110); local L = b.s[j] / n; local cf = CFrame.new(unpack(b.lcf)); for q = 0, n - 1 do local o = (q - (n - 1) / 2) * L; local c = cf * CFrame.new(j == 1 and o or 0, j == 2 and o or 0, j == 3 and o or 0); local s = {b.s[1], b.s[2], b.s[3]}; s[j] = L
                    if q == 0 then b.s = s; b.lcf = {c:GetComponents()} else Y.b[#Y.b + 1] = {n = b.n, s = s, c = b.c, cc = b.cc, tr = b.tr, lcf = {c:GetComponents()}} end end end end end
        end
        return K
    end
    -- oyun yardimcilari
    local function sahneOyun(M, P, W, o)
        local G = D.temel(M, P, W, o)
        G.poz = function(k, T, R0) local it = G.by[k]; if it then local p = P.rest[k]; it.wc = W * (T * R0:Inverse() * CFrame.new(p[1], p[2], p[3])) end end
        G.boya = function(l, c, k) for _, b in ipairs(l) do local m = o.c and o.c[b]; if m then G.renkle(m, k and {floor(c[1] * k), floor(c[2] * k), floor(c[3] * k)} or c) end end end
        G.yakala = function() end; G.temas = function() end
        G.pencere = function(ad, dugme, bas)
            local w = Instance.new("Frame", gui); w.Name = "SPRB_" .. ad; w.Size = UDim2.new(0, 340, 0, 60); w.Position = UDim2.new(0.5, -170, 0, 8); w.BackgroundColor3 = Color3.fromRGB(20, 20, 32); w.BackgroundTransparency = 0.1; w.BorderSizePixel = 0; w.Active = true; corner(w, UDim.new(0, 10))
            local function yz(y, sz, c) local t = Instance.new("TextLabel", w); t.BackgroundTransparency = 1; t.Position = UDim2.new(0, 10, 0, y); t.Size = UDim2.new(1, -96, 0, 19); t.Font = Enum.Font.GothamBold; t.TextSize = sz; t.TextColor3 = c; t.TextXAlignment = Enum.TextXAlignment.Left; t.TextTruncate = Enum.TextTruncate.AtEnd; t.Text = "" return t end
            local a, b = yz(5, 14, Color3.new(1, 1, 1)), yz(25, 11, Color3.fromRGB(255, 214, 140))
            local ck = Instance.new("Frame", w); ck.Position = UDim2.new(0, 10, 0, 49); ck.Size = UDim2.new(1, -20, 0, 6); ck.BackgroundColor3 = Color3.fromRGB(50, 46, 64); ck.BorderSizePixel = 0; corner(ck, UDim.new(0, 3)); local cf = Instance.new("Frame", ck); cf.Size = UDim2.new(1, 0, 1, 0); cf.BackgroundColor3 = Color3.fromRGB(230, 70, 80); cf.BorderSizePixel = 0; corner(cf, UDim.new(0, 3))
            local x = Instance.new("TextButton", w); x.Size = UDim2.new(0, 74, 0, 30); x.Position = UDim2.new(1, -82, 0, 10); x.BackgroundColor3 = Color3.fromRGB(96, 66, 150); x.BorderSizePixel = 0; x.Font = Enum.Font.GothamBold; x.TextSize = 11; x.TextColor3 = Color3.new(1, 1, 1); x.Text = dugme; corner(x, UDim.new(0, 6)); x.MouseButton1Click:Connect(bas)
            pcall(GENV.SPRB_DRAG, w, ad:lower()); G.son = function() pcall(function() w:Destroy() end) end
            return a, b, cf
        end
        return G
    end
    -- hareketli parcanin butun bloklari birbirine degmeli (tek tasiyici yetsin): kopuk kalan blok ince cubukla baglanir
    local function bagla(Y)
        local H, n0 = {}, #Y.b; for i = 1, n0 do local b = Y.b[i]; if b.k then H[b.k] = H[b.k] or {}; local c = CFrame.new(unpack(b.lcf)); table.insert(H[b.k], {b = b, p = c.Position, x = {c.RightVector, c.UpVector, c.LookVector}, h = {b.s[1] / 2, b.s[2] / 2, b.s[3] / 2}, r = sqrt(b.s[1] ^ 2 + b.s[2] ^ 2 + b.s[3] ^ 2) / 2}) end end
        local function deg(a, b) local d = b.p - a.p; if d.Magnitude > a.r + b.r then return false end
            local function ay(x) local s = -0.04; for i = 1, 3 do s = s + abs(a.x[i]:Dot(x)) * a.h[i] + abs(b.x[i]:Dot(x)) * b.h[i] end return abs(d:Dot(x)) > s end
            for i = 1, 3 do if ay(a.x[i]) or ay(b.x[i]) then return false end end
            for i = 1, 3 do for j = 1, 3 do local c = a.x[i]:Cross(b.x[j]); if c.Magnitude > 0.01 and ay(c.Unit) then return false end end end
            return true end
        local ek = 0
        for k, l in pairs(H) do local n = #l; local p = {}; for i = 1, n do p[i] = i end
            local function f(i) while p[i] ~= i do i = p[i] end return i end
            for i = 2, n do for j = 1, i - 1 do local a, b = f(i), f(j); if a ~= b and deg(l[i], l[j]) then p[a] = b end end end
            for _ = 1, n do local say, en = {}, nil; for i = 1, n do local g = f(i); say[g] = (say[g] or 0) + 1; if not en or say[g] > say[en] then en = g end end
                local a, b, bd = nil, nil, 1e9; for i = 1, n do if f(i) ~= f(en) then for j = 1, n do if f(j) == f(en) then local d = (l[i].p - l[j].p).Magnitude; if d < bd then a, b, bd = i, j, d end end end end end
                if not a then break end
                p[f(a)] = f(en); local s, e = l[a].p, l[b].p; if bd > 0.1 then ek = ek + 1; Y.b[#Y.b + 1] = {n = "TitaniumBlock", s = {0.5, 0.5, bd}, c = l[a].b.c, k = k, cc = 0, lcf = {yon((s + e) / 2, e - s):GetComponents()}} end end
            if n % 7 == 0 and D.yav then task.wait() end end
        return ek
    end
    -- ===== BOSS KULESI =====
    local KH, KR = 76, 46   -- kat yuksekligi, arena yaricapi
    local BT = {   -- zemin, zemin2, sutun, sutun2, isik, isik2, malzeme
        {z = {104, 20, 34}, y = {30, 26, 36}, s = {196, 152, 62}, t = {120, 24, 40}, n = {255, 60, 190}, n2 = {255, 210, 70}, m = MA},
        {z = {66, 48, 46}, y = {44, 34, 36}, s = {88, 66, 62}, t = {150, 60, 34}, n = {255, 120, 30}, n2 = {255, 214, 90}, m = ST},
        {z = {92, 88, 84}, y = {126, 78, 46}, s = {112, 74, 52}, t = {150, 150, 150}, n = {255, 176, 40}, n2 = {90, 255, 140}, m = ME},
        {z = {28, 84, 98}, y = {40, 120, 126}, s = {214, 120, 104}, t = {238, 196, 160}, n = {60, 240, 255}, n2 = {255, 110, 190}, m = ST},
        {z = {170, 208, 232}, y = {214, 236, 248}, s = {132, 184, 222}, t = {236, 248, 255}, n = {110, 226, 255}, n2 = {200, 160, 255}, m = IC},
        {z = {214, 178, 118}, y = {190, 148, 92}, s = {226, 192, 134}, t = {152, 106, 62}, n = {50, 236, 210}, n2 = {255, 190, 60}, m = KUM},
        {z = {222, 222, 232}, y = {84, 92, 122}, s = {236, 236, 242}, t = {206, 170, 80}, n = {255, 232, 150}, n2 = {150, 200, 255}, m = MA},
        {z = {72, 38, 92}, y = {104, 56, 124}, s = {152, 26, 48}, t = {226, 176, 70}, n = {255, 90, 170}, n2 = {255, 220, 130}, m = WO},
        {z = {34, 58, 54}, y = {52, 82, 74}, s = {180, 134, 62}, t = {110, 78, 40}, n = {255, 244, 200}, n2 = {90, 255, 200}, m = BR},
        {z = {28, 22, 42}, y = {44, 34, 66}, s = {40, 32, 60}, t = {86, 60, 130}, n = {178, 70, 255}, n2 = {255, 60, 100}, m = OBS},
    }
    local YUZ6 = {CFrame.new(), CFrame.Angles(0, 0, math.rad(90)), CFrame.Angles(math.rad(-90), 0, 0), CFrame.Angles(math.rad(90), 0, 0), CFrame.Angles(0, 0, math.rad(-90)), CFrame.Angles(math.rad(180), 0, 0)}   -- 1..6 yukari
    D.bosYuz = YUZ6
    local function bosUret(tohum, N)
        local K = kit(tohum); local Y, R, f, A, kir, dal, sk, sec, o8, in_, kaya = K.Y, K.R, K.f, K.A, K.kir, K.dal, K.sk, K.sec, K.o8, K.in_, K.kaya
        local P = {oy = "Boss", rest = {}, kat = {}, N = N, H = KH, R = KR, tohum = tohum}
        local GOLD, DK, BYZ = {236, 184, 60}, {34, 34, 42}, {240, 240, 236}
        local y0 = 14
        if N < 10 then local l = R.mix({1, 2, 3, 4, 5, 6, 7, 8, 9, 10}); local s = {}; for i = 1, N do s[i] = l[i] end table.sort(s); P.sira = s else P.sira = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10} end
        local B = {}   -- boss yapicilari
        local kt, tm, ky   -- simdiki kat kaydi, tema, yukseklik
        -- hareketli parca: kat cercevesinde (x, y, z) merkezli; fn icindeki yerler merkeze gore
        local function par(ad, x, y, z, fn)
            local k; in_(CFrame.new(x, y, z), function() k = Y.har(0, 0, 0, {u = 1, r = 3000}); local o, n = {k = k}, {k = k, n = NE}
                fn(function(px, py, pz, a, b, c, col, r, m, tr) Y.add(px, py, pz, a, b, c, col, r, {k = k, n = m, tr = tr, cc = tr and 0 or nil}) end, o, n) end)
            kt.m[ad] = k; kt.o[ad] = {x, y, z}; return k
        end
        local function halka(a, r, n, w, h, d, col, y, m, fa) for i = 0, n - 1 do local q = i * 360 / n + (fa or 0); local v = pol(math.rad(q), r, y); a(v.X, v.Y, v.Z, w, h, d, col, RY(q), m) end end
        local function isaret(n) for i = 1, n do par("i" .. i, 0, -4, 0, function(a) halka(a, 7.2, 10, 5, 0.5, 1.1, {255, 30, 40}, 0, NE); a(0, 0, 0, 14.6, 0.4, 1, {255, 60, 40}, RY(45), NE); a(0, 0, 0, 14.6, 0.4, 1, {255, 60, 40}, RY(-45), NE) end) end end
        local function goz(a, x, y, z, w, c, u) a(x, y, z, w * 1.35, w * 1.1, 0.5, DK); a(x, y, z + 0.2, w, w * 0.72, 0.5, c, RZ((u or 0) * 14), NE) end
        -- duser dilimler: 8 dilim, altinda isikli cukur
        local function dilim(c1, c2)
            for i = 0, 7 do local T0 = Y.T; Y.T = T0 * RY(i * 45); kt.m["d" .. i] = Y.har(0, 0, 0, {u = 1, r = 3000}); local k = kt.m["d" .. i]
                for q = 0, 5 do local r0 = 15.5 + q * 5; local w = 2 * (r0 + 0.8) * math.tan(pi / 8) - 0.9; Y.add(0, -0.6, r0 + 2.45, w, 1.2, 4.86, i % 2 == 0 and c1 or c2, nil, {k = k, n = q % 2 == 0 and MA or nil}) end
                Y.add(0, -0.55, 28.6, 1.2, 1.3, 26, tm.n2, nil, {k = k, n = NE}); Y.T = T0 end
        end
        -- ---- KAT GOVDESI
        local STL = {}   -- sutun bicimleri
        local function duzHalka(r, n, w, h, d, col, y, m, fa, atla) for i = 0, n - 1 do if not (atla and atla[i]) then local q = i * 360 / n + (fa or 0); local v = pol(math.rad(q), r, y); Y.add(v.X, v.Y, v.Z, w, h, d, col, RY(q), {n = m}) end end end
        local function disk6(r, y, t, col, m, o) local h = 2 * r * math.tan(pi / 12); for i = 0, 5 do Y.add(0, y, 0, 2 * r, t, h, col, RY(i * 30), o or {n = m}) end end
        local function katKur(i, id)
            tm = BT[id]; ky = y0 + (i - 1) * KH; kt = {id = id, y = ky, m = {}, o = {}, can = {}, yer = {}}; P.kat[i] = kt; Y.T = CFrame.new(0, ky, 0)
            local cuk = id == 1 or id == 10; kt.cuk = cuk
            -- doseme
            if cuk then disk6(47.5, -10.5, 1.4, {24, 20, 28}); duzHalka(47, 12, 25.6, 11, 1.6, tm.t, -5.4, nil, 0); disk6(15, -5.4, 10.4, tm.t, tm.m); disk6(15.2, -0.55, 1.2, tm.y, MA)
                duzHalka(46.6, 12, 25, 1.2, 3.4, tm.s, -0.6, nil, 0); for q = 0, 7 do local v = pol(math.rad(q * 45 + 22.5), 30, -1); Y.add(v.X, v.Y, v.Z, 2.9, 1, 32, DK, RY(q * 45 + 22.5)) end
                for q = 0, 15 do local a = math.rad(q * 22.5 + 11); local v = pol(a, 22 + (q % 3) * 9, -8.2); Y.add(v.X, v.Y, v.Z, 2, 4, 2, tm.n, RY(q * 31) * RZ(45) * RX(35), {n = NE}) end
                kt.ds = {}
            else disk6(48, -1.5, 3, tm.z, tm.m)
                for q = 0, 11 do local v = pol(math.rad(q * 30 + 15), 30, 0.04); Y.add(v.X, v.Y, v.Z, 1.1, 0.2, 26, tm.y, RY(q * 30 + 15)) end
                duzHalka(41, 24, 10.9, 0.24, 2, tm.y, 0.04, nil, 0); duzHalka(17, 12, 9.2, 0.24, 1.4, tm.y, 0.04, nil, 0); duzHalka(43.6, 24, 11.5, 0.3, 0.5, tm.n, 0.06, NE, 0) end
            -- sutunlar + kemerler + korkuluk
            local ust = KH - (P.sira[i + 1] and (P.sira[i + 1] == 1 or P.sira[i + 1] == 10) and 11.4 or 3.1)
            for q = 0, 11 do local g = q * 30 + 15; in_(RY(g) * CFrame.new(0, 0, 47.6), function()
                Y.add(0, 1.6, 0, 7, 3.2, 7, tm.t, nil, {n = tm.m}); Y.add(0, 1.7, 0, 6.2, 3.4, 6.2, tm.t, RY(45), {n = tm.m}); STL[id](q, ust); Y.add(0, ust - 3.4, 0, 6.4, 2, 6.4, tm.t, nil, {n = tm.m}); Y.add(0, ust - 1.3, 0, 8.4, 2.4, 8.4, tm.s, nil, {n = tm.m}) end) end
            for q = 0, 11 do in_(RY(q * 30) * CFrame.new(0, 0, 46.2), function() for _, u in ipairs({1, -1}) do Y.add(u * 7.4, ust - 6.2, 0, 12.4, 2, 2.6, tm.t, RZ(-u * 32)); Y.add(u * 7.2, ust - 7.8, 0.2, 11.6, 0.6, 2, tm.n, RZ(-u * 32), {n = NE}) end; Y.add(0, ust - 3.2, 0, 4.4, 5, 3.6, tm.s, RZ(45), {n = tm.m})
                if q > 0 then Y.add(0, 2, 0.4, 19, 4, 1.8, tm.s, nil, {n = tm.m}); Y.add(0, 4.3, 0.4, 20, 0.8, 2.8, tm.t); Y.add(0, 2.1, -0.6, 15, 0.7, 0.3, tm.n2, nil, {n = NE}) end end) end
            duzHalka(38, 12, 1.4, 3, 1.4, tm.n2, ust - 5, NE, 15); duzHalka(38, 12, 0.4, 5, 0.4, DK, ust - 1.6, nil, 15); duzHalka(30, 12, 16, 1.4, 2, tm.t, ust - 0.5, nil, 0)
            -- kapi: ustunde kat sayisi kadar elmas, icte ve disarida can gostergesi
            in_(CFrame.new(0, 0, 47), function() Y.add(0, 21, 0.6, 26, 3, 3.4, tm.t, nil, {n = tm.m}); Y.add(0, 23, 0.6, 28, 1, 4.4, tm.s); for q = 1, i do Y.add((q - (i + 1) / 2) * 2.5, 21, 2.4, 1.3, 1.3, 0.6, tm.n2, RZ(45), {n = NE}) end end)
            for _, z in ipairs({44.4, -43.6}) do in_(CFrame.new(0, 27, z), function() Y.add(0, 0, 0, 33, 4.4, 0.8, DK); for _, u in ipairs({1, -1}) do Y.add(u * 17, 0, 0, 3.4, 3.4, 1.8, tm.s, RZ(45)); Y.add(0, u * 2.3, 0, 34, 0.5, 1.4, tm.s) end
                for q = 1, 10 do Y.add((q - 5.5) * 3.1, 0, z > 0 and -0.3 or 0.3, 2.6, 2.8, 0.9, {60, 255, 110}, nil, {n = NE}); kt.can[#kt.can + 1] = {#Y.b, z > 0 and 11 - q or q} end end) end
            -- giris sahanligi + balkon (asansor)
            Y.add(0, -1, 54.5, 30, 2, 17, tm.s, nil, {n = tm.m}); Y.add(5, -1, 65, 56, 2, 6, tm.t, nil, {n = tm.m}); Y.add(0, 0.06, 54.5, 12, 0.2, 14, tm.y); Y.add(24, 0.08, 65, 9, 0.2, 4, tm.n2, nil, {n = NE})
            if i > 1 then Y.add(-2.5, 1.9, 67.6, 41, 3.8, 0.8, tm.s) Y.add(-2.5, 4, 67.6, 41.6, 0.5, 1.4, tm.n, nil, {n = NE}) end; Y.add(32.6, 1.9, 65, 0.8, 3.8, 6, tm.s); Y.add(-22.6, 1.9, 65, 0.8, 3.8, 6, tm.s)
            -- dis sarmal yol
            local n = 22; local a0, a1 = 16, 344; local da = (a1 - a0) / n; local yk = math.deg(math.atan2(KH, 2 * pi * 57 * (a1 - a0) / 360))
            for q = 0, n - 1 do local g, h = a0 + (q + 0.5) * da, (q + 0.5) * KH / n; in_(RY(g) * CFrame.new(0, h, 57) * RZ(yk), function()
                Y.add(0, -0.9, 0, 16.7, 1.8, 10.6, q % 2 == 0 and tm.z or tm.y, nil, {n = tm.m}); Y.add(0, 1.1, 5.4, 17.2, 4, 0.9, tm.s, nil, {n = q % 2 == 0 and tm.m or nil}); Y.add(0, 3.4, 5.4, 17.6, 0.6, 1.5, q % 4 == 0 and tm.n or tm.t, nil, {n = q % 4 == 0 and NE or nil})
                if q % 2 == 1 then Y.add(0, -2.6, -2.4, 2.4, 3, 9, tm.t, RX(18)); Y.add(0, 5, 5.4, 1.8, 2.6, 1.8, tm.n2, RY(45), {n = NE}) end end) end
            -- yol kapisi (boss yenilince kalkar)
            in_(RY(a0 + 1), function() par("kapi", 0, 7, 57, function(a) for q = 0, 5 do a(0, 0, -4.8 + q * 1.92, 0.9, 14, 0.9, q % 2 == 0 and tm.n or tm.s, nil, q % 2 == 0 and NE or nil) end; for _, u in ipairs({-5, 0.4, 5}) do a(0, u, 0, 1.4, 1, 11, tm.t) end end) end)
            in_(RY(a0 + 1) * CFrame.new(0, 0, 57), function() for _, u in ipairs({1, -1}) do Y.add(0, 8, u * 6.4, 3, 17, 2.2, tm.t, nil, {n = tm.m}); Y.add(0, 17.4, u * 6.4, 2.6, 2.6, 2.6, tm.n, RY(45) * RX(45), {n = NE}) end; Y.add(0, 15.6, 0, 2.4, 2, 12, tm.s) end)
            Y.T = CFrame.new(0, ky, 0); isaret(3); B[id]()
        end
        -- ---- sutun bicimleri
        local function boru(h, w, c, o) Y.add(0, h / 2, 0, w, h, w, c, nil, o); Y.add(0, h / 2, 0, w, h, w, c, RY(45), o) end
        STL[1] = function(q, u) boru(u, 3.6, q % 2 == 0 and {150, 30, 48} or {40, 36, 48}, {n = MA}); for j = 0, 4 do Y.add(0, 9 + j * 12, 0, 5.4, 1.2, 5.4, GOLD, RY(j * 22), {n = GO}) end; Y.add(0, 20, 3.4, 5, 7, 0.5, BYZ, RZ(q % 2 == 0 and 8 or -8)); Y.add(0, 20, 3.8, 2.2, 2.2, 0.4, q % 2 == 0 and {230, 30, 50} or DK, RZ(45), {n = q % 2 == 0 and NE or nil}) end
        STL[2] = function(q, u) for j = 0, 5 do Y.add(f() - 0.5, 5 + j * u / 6, f() - 0.5, 6.2 - (j % 3) * 0.8, u / 6 + 2.4, 5.8 - ((j + 1) % 3) * 0.7, sk(tm.s, 0.3), RY(f() * 90) * RZ(f() * 6 - 3), {n = j % 2 == 0 and ST or CO}) end; for j = 0, 2 do Y.add(0, 14 + j * 17, 2.9, 0.8, 11, 0.6, tm.n, RZ(f() * 50 - 25), {n = NE}) end; for _, e in ipairs({1, -1}) do Y.add(e * 2.6, 30, 5, 1.8, 13, 1.8, KEM, RZ(-e * 24) * RX(34)) end end
        STL[3] = function(q, u) boru(u, 2.8, {104, 76, 58}, {n = ME}); for j = 0, 5 do Y.add(f() * 2 - 1, 7 + j * u / 6.6, f() * 2 - 1, 4 + f() * 3, 4 + f() * 4, 4 + f() * 3, sec({{140, 76, 44}, {96, 100, 108}, {176, 132, 48}, {70, 86, 96}}), RY(f() * 90) * RZ(f() * 30 - 15), {n = j % 2 == 0 and "RustedBlock" or ME}) end; Y.add(0, 32, 3.6, 8.4, 1.4, 1, {120, 124, 130}, nil, {n = ME}); for j = 0, 3 do Y.add(0, 32, 3.6, 8.4, 1.5, 1, {120, 124, 130}, RZ(j * 45), {n = ME}) end; Y.add(0, 32, 4.2, 3, 3, 0.6, tm.n, RZ(45), {n = NE}) end
        STL[4] = function(q, u) for j = 0, 7 do local a = j * 0.8 + q; Y.add(sin(a) * 1.3, 4.5 + j * u / 8.4, cos(a) * 1.3, 4.8 - j * 0.14, u / 8 + 2, 4.8 - j * 0.14, sk(tm.s, 0.14), RY(j * 24) * RZ(sin(a) * 9), {n = ST}) end; for j = 0, 4 do local a = f() * 6.28; Y.add(sin(a) * 3.4, 8 + j * 11, cos(a) * 3.4, 1.1, 8, 1.1, j % 2 == 0 and {255, 150, 170} or {250, 210, 120}, RZ(-sin(a) * 40) * RX(cos(a) * 40)) end; Y.add(0, 26, 3.2, 2.6, 2.6, 1.6, tm.n, RZ(45), {n = NE}) end
        STL[5] = function(q, u) boru(u, 3.4, {150, 206, 238}, {n = IC}); for j = 0, 4 do local a = j * 1.26 + q; Y.add(sin(a) * 2.6, 6 + j * 1.6, cos(a) * 2.6, 2, 15 - j, 2, sk({206, 236, 252}, 0.1), RZ(-sin(a) * 13) * RX(cos(a) * 13) * RY(45), {n = IC}); Y.add(sin(a) * 2, u - 9 + j, cos(a) * 2, 1.7, 13, 1.7, {226, 244, 255}, RY(45) * RZ(-sin(a) * 5), {n = IC}) end; Y.add(0, u * 0.5, 0, 1.6, u * 0.55, 4.8, tm.n, nil, {n = NE}) end
        STL[6] = function(q, u) for j = 0, 6 do Y.add(0, 4.6 + j * u / 7.3, 0, 5.6 - (j % 2) * 0.7, u / 7 + 0.4, 5.6 - (j % 2) * 0.7, sk(tm.s, 0.1), nil, {n = KUM}) end; Y.add(0, 21, 3.2, 3.4, 9, 0.7, tm.t); Y.add(0, 22, 3.6, 2, 2, 0.5, tm.n, RZ(45), {n = NE}); Y.add(0, 18.4, 3.6, 0.8, 3, 0.5, tm.n, nil, {n = NE}); Y.add(0, 36, 3.2, 4.4, 1.4, 0.8, tm.n2, nil, {n = GO}) end
        STL[7] = function(q, u) boru(u, 3.6, BYZ, {n = MA}); Y.add(0, 25, 3, 5.4, 21, 0.6, {190, 214, 236}, nil, {n = GL}); for _, e in ipairs({1, -1}) do Y.add(e * 2.9, 25, 3.1, 0.7, 22.4, 1, GOLD, nil, {n = GO}); Y.add(0, 25 + e * 10.9, 3.1, 6.4, 0.7, 1, GOLD, nil, {n = GO}) end; Y.add(0, 48, 2.6, 4.6, 13, 0.4, q % 2 == 0 and {54, 74, 150} or {150, 40, 60}); Y.add(0, 48, 2.9, 1.8, 1.8, 0.4, GOLD, RZ(45), {n = GO}) end
        STL[8] = function(q, u) boru(u, 2.6, tm.t, {n = GO}); for j = -2, 2 do Y.add(j * 1.7, u * 0.56, 1.6 + (j % 2) * 0.7, 1.9, u * 0.74, 1.5, sk({168, 24, 50}, 0.24), RZ(j * 1.2), {n = "FabricBlock"}) end; Y.add(0, 13, 2.4, 8.4, 1.4, 2.8, GOLD, nil, {n = GO}); Y.add(0, 9, 2.6, 1, 6, 1, GOLD, nil, {n = GO}) end
        STL[9] = function(q, u) boru(u, 3, tm.t, {n = SW}); for j = 0, 3 do Y.add(0, 34, 3.2, 9, 9 * 0.414, 0.8, tm.s, RZ(j * 45), {n = GO}) end; for j = 0, 3 do Y.add(0, 34, 3.7, 7.2, 7.2 * 0.414, 0.4, {248, 240, 214}, RZ(j * 45)) end; Y.add(0, 35.4, 4, 0.5, 3, 0.3, DK); Y.add(1, 34, 4, 2.4, 0.5, 0.3, {200, 30, 40}, RZ(q * 30)); Y.add(0, 16, 2.6, 0.6, 26, 0.6, tm.s, nil, {n = GO}); Y.add(0, 7, 2.8, 3.4, 3.4, 1, tm.s, RZ(45), {n = GO}) end
        STL[10] = function(q, u) for j = 0, 4 do Y.add(sin(j + q) * 0.9, 6 + j * u / 5.4, cos(j * 2 + q) * 0.9, 5.4 - j * 0.3, u / 5 + 2, 5.4 - j * 0.3, sk(tm.s, 0.3), RY(j * 31 + q * 9) * RZ(sin(j + q) * 6), {n = OBS}) end; for j = 0, 3 do Y.add((j % 2 * 2 - 1) * 2.8, 12 + j * 13, 2.4, 1.6, 12, 1.6, tm.t, RZ((j % 2 * 2 - 1) * -28) * RX(24)); end; Y.add(0, 30, 3.2, 1, 30, 0.6, tm.n, RZ(q % 2 * 8 - 4), {n = NE}) end
        -- ---- 1 KUMARBAZ ZAR
        B[1] = function()
            dilim({150, 26, 44}, {34, 32, 42})
            par("zar", 0, 11, 0, function(a) a(0, 0, 0, 18, 18, 18, {248, 244, 236}, nil, MA); for _, x in ipairs({1, -1}) do for _, z in ipairs({1, -1}) do a(x * 9, 0, z * 9, 1.8, 19.6, 1.8, GOLD, nil, GO); a(0, x * 9, z * 9, 19.6, 1.8, 1.8, GOLD, nil, GO); a(x * 9, z * 9, 0, 1.8, 1.8, 19.6, GOLD, nil, GO) end end
                local D6 = {{{0, 0}}, {{-1, -1}, {1, 1}}, {{-1, -1}, {0, 0}, {1, 1}}, {{-1, -1}, {1, 1}, {-1, 1}, {1, -1}}, {{-1, -1}, {1, 1}, {-1, 1}, {1, -1}, {0, 0}}, {{-1, -1}, {1, 1}, {-1, 1}, {1, -1}, {-1, 0}, {1, 0}}}
                for n = 1, 6 do local I = YUZ6[n]:Inverse(); for _, e in ipairs(D6[n]) do local v = I * V3(e[1] * 4.8, 9.1, e[2] * 4.8); local nn = I * V3(0, 1, 0); a(v.X, v.Y, v.Z, abs(nn.X) > 0.5 and 0.7 or 3.4, abs(nn.Y) > 0.5 and 0.7 or 3.4, abs(nn.Z) > 0.5 and 0.7 or 3.4, n == 6 and {255, 190, 40} or n == 1 and {255, 40, 60} or {190, 30, 220}, nil, NE) end end end)
            par("yuz", 0, 26, 0, function(a) for q = 0, 1 do a(0, 0, 0, 22, 1.4, 22, DK, RY(q * 45)); a(0, 6.4, 0, 13, 12, 13, DK, RY(q * 45)); a(0, 2.4, 0, 13.6, 2.6, 13.6, {220, 30, 60}, RY(q * 45), NE) end; a(3.4, 9, 7, 4, 6, 0.5, BYZ, RZ(-14)); a(3.4, 9, 7.4, 1.8, 1.8, 0.4, {230, 30, 50}, RZ(45), NE)
                for _, u in ipairs({1, -1}) do goz(a, u * 4, -7, 11.6, 4, {90, 255, 150}, -u); a(u * 4, -4.2, 11.8, 5.6, 1.1, 0.8, DK, RZ(-u * 18)); a(u * 3.4, -12.6, 11.8, 6.4, 1.6, 1, DK, RZ(u * 22)); a(u * 7, -11, 11.8, 2.6, 1.2, 0.9, DK, RZ(u * 58)) end; a(4, -7, 12.2, 6, 0.5, 0.5, GOLD, nil, GO); a(4, -9.8, 12.2, 6, 0.5, 0.5, GOLD, nil, GO) end)
            for i, u in ipairs({1, -1}) do par("el" .. i, u * 24, 15, 6, function(a) a(0, 0, 0, 7.4, 7.6, 3.6, BYZ); a(0, -5, 0, 5, 3, 4.4, {160, 26, 44}); a(0, -6.8, 0, 5.6, 1, 5, GOLD, nil, GO); for q = 0, 3 do a(-2.85 + q * 1.9, 6.4 - abs(q - 1.6) * 0.6, 0.4, 1.7, 6, 2.2, BYZ, RZ(6 - q * 4) * RX(12)) end; a(-u * 4.6, 1.6, 0.6, 2, 6, 2.2, BYZ, RZ(u * 46)); for q = 0, 2 do a(-1.8 + q * 1.8, 0.6, 1.9, 0.5, 4, 0.4, DK) end end) end
            par("para", 40, -5, 0, function(a) for q = 0, 5 do a(0, 0, 0, 2, 11, 11 * 0.268, GOLD, RX(q * 30), GO) end; for q = 0, 1 do a(0, 0, 0, 2.5, 6.4, 6.4 * 0.42, {255, 236, 150}, RX(q * 90 + 45)) end; a(0, 0, 0, 2.7, 1.4, 6, {190, 120, 20}); a(0, 1, 0, 2.7, 4, 1.4, {190, 120, 20}) end)
            par("kol", 0, -7, 0, function(a) for q = 0, 6 do a((q - 3) * 11, 0, 0, 11.1, 1.7, 1.9, q % 2 == 0 and {255, 40, 80} or BYZ, nil, q % 2 == 0 and NE or nil) end; for _, u in ipairs({1, -1}) do a(u * 39, 0, 0, 4, 4, 4, GOLD, RY(45), GO) end end)
            for q = 0, 5 do local v = pol(math.rad(q * 60 + 30), 65, 0); in_(CFrame.new(v.X, 40 + (q % 2) * 9, v.Z) * RY(q * 60 + 30), function() if q % 2 == 0 then for j = 0, 5 do Y.add(0, 0, 0, 13, 13 * 0.268, 1.6, GOLD, RZ(j * 30), {n = GO}) end; Y.add(0, 0, 0.6, 5, 5, 1.6, tm.n, RZ(45), {n = NE}) else Y.add(0, 0, 0, 9, 13, 0.8, BYZ, RZ(-12)); Y.add(0, 0, 0.3, 4, 4, 0.8, q == 1 and {230, 30, 50} or DK, RZ(33)); Y.add(3.4, 0, -1.4, 9, 13, 0.8, {150, 26, 44}, RZ(-30)) end; Y.add(0, 0, -5, 1, 1, 9, DK) end) end
        end
        -- ---- 2 DEV YUMURTA -> EJDERHA
        B[2] = function()
            for i = 0, 27 do local a, r = i * 0.7, 14.5 + (i % 3) * 1.6; local v = pol(a, r, 0.8 + (i % 3) * 1.1); Y.add(v.X, v.Y, v.Z, 9 + f() * 4, 1.4, 1.6, sk({122, 84, 50}, 0.3), RY(math.deg(a) + f() * 40 - 20) * RZ(f() * 16 - 8), {n = WO}) end
            for i = 1, 26 do local a, r = f() * 6.28, 30 + f() * 13; local v = pol(a, r, 0.1); if not (cos(a) > 0.86) then Y.add(v.X, v.Y, v.Z, 7 + f() * 5, 0.3, 0.9, tm.n, RY(f() * 180), {n = NE}) end end
            local PR = {{0, 7}, {3.6, 10}, {8, 11.8}, {13, 12}, {18, 10.8}, {22.6, 8.4}, {26.6, 5}}
            local YR = {{214, 200, 172}, {196, 178, 146}, {230, 218, 194}}
            for s = 1, 3 do par("kb" .. s, 0, 2, 0, function(a) for i = 1, 6 do local e, g = PR[i], PR[i + 1]; local h = g[1] - e[1] + 0.4; local w = (e[2] + g[2]) / 2; for q = 0, 3 do local gg = (s - 1) * 120 + q * 30 + 15; local v = pol(math.rad(gg), w * 0.97, (e[1] + g[1]) / 2); a(v.X, v.Y, v.Z, 2 * w * 0.272, h * 1.06, 1.8, sk(YR[(i + q) % 3 + 1], 0.06), RY(gg) * RX(-math.deg(math.atan2(e[2] - g[2], h)))) end end
                local gg = math.rad((s - 1) * 120 + 60); local p = pol(gg, 12.4, 10); for q = 0, 3 do local v = p + V3(0, (q - 1.5) * 3.6, 0); a(v.X, v.Y, v.Z, 0.9, 4.6, 1.2, {255, 90, 20}, RY(math.deg(gg)) * RZ(q % 2 * 70 - 35), NE) end; for q = 0, 2 do local v = pol(gg - 0.5 + q * 0.5, 11.6 - q % 2, 17); a(v.X, v.Y, v.Z, 2.6, 2.6, 1, {150, 70, 60}, RY(math.deg(gg)) * RZ(45)) end end) end
            local E1, E2, E3 = {176, 40, 36}, {132, 26, 34}, {240, 170, 70}
            par("gov", 0, 20, -6, function(a) for i = 0, 5 do local z = 13 - i * 6.2; local w = 13 - abs(i - 1.5) * 2; a(0, -i * 0.5, z, w, w, 7, i % 2 == 0 and E1 or E2, RZ(45)); a(0, -w * 0.42 - i * 0.5, z, w * 0.8, w * 0.34, 6.6, E3); a(0, w * 0.68 - i * 0.5, z, 1.4, 5, 4, KEM, RX(-28)) end; for _, u in ipairs({1, -1}) do for _, z in ipairs({9, -10}) do a(u * 7.4, -7, z, 4.4, 9, 5, E2, RZ(u * 14)); a(u * 8.6, -12.4, z + 2, 4, 2.6, 7, E1); for q = -1, 1 do a(u * 8.6 + q * 1.4, -12.8, z + 6.4, 0.9, 1.4, 3, KEM, RX(14)) end end end end)
            par("kuy", 0, 17, -28, function(a) for i = 0, 6 do local w = 7.4 - i * 0.9; a(sin(i * 0.5) * 3, i * 0.6, -i * 5.4, w, w, 6.4, i % 2 == 0 and E1 or E2, RZ(45) * RY(0)); a(sin(i * 0.5) * 3, w * 0.7 + i * 0.6, -i * 5.4, 0.9, 3, 2.4, KEM, RX(-30)) end; a(1, 4.6, -38, 5, 5, 7, E3, RX(45)) end)
            par("bas", 0, 25, 14, function(a) for i = 0, 3 do a(0, i * 2.4, i * 3.6, 7 - i * 0.4, 7, 6, i % 2 == 0 and E1 or E2, RX(-34)); a(0, i * 2.4 + 5, i * 3.6 - 2, 1.2, 4, 3, KEM, RX(-50)) end; a(0, 11.4, 17, 11, 8, 12, E1); a(0, 13.2, 25, 8, 4.4, 10, E1); a(0, 9.2, 24.6, 7.4, 2, 10, E2, RX(10)); a(0, 10.6, 25, 6, 1, 9, {255, 140, 30}, nil, NE); for _, u in ipairs({1, -1}) do goz(a, u * 3.4, 14.6, 23.1, 2.2, {255, 240, 90}, u); a(u * 3.6, 17, 21, 4.6, 1.4, 3, E2, RZ(u * 18)); a(u * 4, 19.6, 12, 1.9, 11, 1.9, KEM, RX(-52) * RZ(-u * 10)); a(u * 5.8, 14, 11, 1, 5, 7, E3, RY(u * 32)); for q = 0, 3 do a(u * 3.4, 10.8, 21.6 + q * 2.5, 0.8, 2.4, 0.8, KEM, RY(45)) end; a(u * 2, 15.2, 29.6, 1.4, 1.2, 1, {255, 110, 20}, nil, NE) end end)
            for i, u in ipairs({1, -1}) do par("kan" .. i, u * 5, 26, -4, function(a) a(u * 10, 2, 0, 21, 2.2, 2.4, E2, RZ(u * 14)); a(u * 28, 2.4, -2, 18, 1.8, 2, E2, RZ(-u * 12) * RY(u * 12)); for q = 0, 4 do a(u * (5 + q * 7), 2.4 - abs(q - 2) * 0.8, -9 + abs(q - 2) * 0.8, 7.6, 0.6, 18 - q * 2.2, q % 2 == 0 and {220, 90, 40} or {200, 70, 36}, RZ(u * (q < 3 and 8 or -10))); a(u * (8 + q * 7), 2.8 - abs(q - 2) * 0.8, -9, 0.8, 1, 18 - q * 2.4, E2, RY(u * q * 4)) end; a(u * 19, 6, 1.6, 1.2, 5, 1.2, KEM, RX(20)) end) end
            par("ates", 0, -5, 0, function(a) for q = 0, 6 do local w = 2.6 + q * 1.5; a(0, 0, 4 + q * 5, w, w, 6.4, ({{255, 236, 120}, {255, 190, 50}, {255, 130, 24}, {255, 90, 20}})[min(4, 1 + floor(q / 2))], RZ(q * 24), NE); if q > 1 then a(sin(q * 2) * w * 0.5, cos(q * 2) * w * 0.4, 4 + q * 5, w * 0.5, w * 0.5, 4, {255, 70, 16}, RZ(45), NE) end end end)
            for q = 0, 5 do local v = pol(math.rad(q * 60 + 30), 66, 30); in_(CFrame.new(v.X, v.Y, v.Z) * RY(q * 60 + 30), function() for j = 0, 4 do Y.add(0, j * 6, -3 + j * j * 0.8, 5 - j * 0.9, 7.4, 5 - j * 0.9, j == 4 and {255, 210, 150} or KEM, RX(j * 11) * RY(45)) end; Y.add(0, -2, -5, 6, 5, 8, tm.t, RY(20)) end) end
        end
        -- ---- 3 HURDA KRAL
        B[3] = function()
            local RU, GR_, SA = {146, 80, 48}, {96, 102, 112}, {206, 156, 40}
            for q = 0, 3 do local v = pol(math.rad(q * 90 + 45), 33, 0); in_(CFrame.new(v.X, 0, v.Z) * RY(q * 90 + 45), function() for j = 0, 3 do Y.add(0, 0.25, 0, 11, 0.5, 4.56, DK, RY(j * 45)) end; Y.add(0, 0.6, 0, 6.6, 0.4, 6.6, {255, 60, 40}, nil, {n = NE}); kt.yer[q + 1] = {v.X, v.Z, #Y.b}; Y.add(0, 5, 6.6, 1.6, 10, 1.6, GR_, nil, {n = ME}); Y.add(0, 10.6, 5.4, 4.4, 2.4, 4, {200, 40, 40}); for _, u in ipairs({1, -1}) do Y.add(u * 1.5, 10.6, 2.8, 1.4, 2.4, 1.6, {220, 224, 230}, nil, {n = ME}) end end) end
            par("gov", 0, 17, 0, function(a) a(0, 0, 0, 20, 16, 13, RU, nil, "RustedBlock"); a(0, 9, 0, 24, 5, 11, GR_, nil, ME); a(0, -10, 0, 13, 6, 10, GR_, nil, ME); a(0, -14, 0, 18, 4, 14, DK); for _, u in ipairs({1, -1}) do for q = 0, 3 do a(u * 9.4, -15, 0, 4, 6 * 1, 6 * 0.42 * 2, SY, RX(q * 45)) end; a(u * 7, 3, 6.8, 5, 7, 1, SA, RZ(u * 9)); a(u * 8, 15, -5, 2.4, 10, 2.4, DK); a(u * 8, 20.4, -5, 3, 1.4, 3, {255, 120, 30}, nil, NE) end
                a(0, 0, 6.8, 9.4, 9.4, 1.4, DK, RZ(45)); a(0, 0, 7.4, 6.4, 6.4, 1.2, {255, 110, 20}, RZ(45), NE); for q = -1, 1 do a(q * 2.4, 0, 8.2, 0.8, 9, 0.6, GR_, nil, ME) end; for q = 1, 9 do a(f() * 18 - 9, f() * 14 - 7, 6.6, 2 + f() * 3, 2 + f() * 3, 1, sec({GR_, SA, {70, 110, 130}}), RZ(f() * 60), ME) end end)
            par("bas", 0, 33, 1, function(a) a(0, 0, 0, 11, 9, 10, GR_, nil, ME); a(0, -3.4, 5.4, 9, 3, 2, DK); for q = -3, 3 do a(q * 1.25, -3.4, 6.4, 0.6, 2.4, 0.5, {220, 224, 230}, nil, ME) end; goz(a, -2.7, 1.4, 5.3, 2.6, {255, 60, 40}, -1); goz(a, 2.7, 1.4, 5.3, 3.4, {255, 200, 40}, 1); for q = 0, 7 do local g = q * 45; local v = pol(math.rad(g), 5.4, 7); a(v.X, v.Y, v.Z, 3, 5.4, 1, SA, RY(g), GO); a(v.X, 10, v.Z, 1.4, 1.8, 1, SA, RY(g) * RZ(45), GO) end; for q = 0, 1 do a(0, 5, 0, 12.4, 1.6, 12.4, SA, RY(q * 45), GO) end; a(6, 0, 0, 2, 3.4, 3.4, RU, RX(45)); a(-6, 0, 0, 2, 3.4, 3.4, RU, RX(45)) end)
            for i, u in ipairs({1, -1}) do par("kol" .. i, u * 15, 26, 0, function(a) a(0, 0, 0, 7.4, 7.4, 7.4, SA, RY(45), ME); a(u * 3, -7, 1, 4, 11, 4, GR_, RZ(u * 14), ME); a(u * 4, -14, 4, 5, 5, 5, RU, RX(45), "RustedBlock"); a(u * 4, -14, 11, 4, 4, 12, GR_, nil, ME); a(u * 4, -14, 21, 10, 10, 9, i == 1 and {200, 60, 40} or {60, 110, 140}); a(u * 4, -14, 26, 11, 11, 1.4, DK); for q = 0, 3 do a(u * 4 + (q % 2 * 2 - 1) * 3, -14 + (q < 2 and 3 or -3), 27, 2.4, 2.4, 2, {220, 224, 230}, RZ(45), ME) end end) end
            for i = 1, 2 do par("var" .. i, 0, -6, 0, function(a) for q = 0, 2 do a(0, 0, 0, 6, 6.6, 3.8, i == 1 and {200, 60, 40} or SA, RX(q * 60)) end; for _, u in ipairs({1, -1}) do a(u * 2.2, 0, 0, 0.8, 7, 7, DK, RX(45)) end; a(0, 0, 0, 1.8, 7.2, 4.2, {255, 230, 60}, nil, NE) end) end
            for i = 1, 34 do local a, r = f() * 6.28, 38 + f() * 5; if cos(a) < 0.88 then local v = pol(a, r, 1.4); Y.add(v.X, v.Y + f() * 2, v.Z, 3 + f() * 4, 2 + f() * 3, 3 + f() * 4, sec({RU, GR_, SA, {70, 100, 116}}), RY(f() * 180) * RZ(f() * 50 - 25), {n = i % 2 == 0 and "RustedBlock" or ME}) end end
            for q = 0, 5 do local v = pol(math.rad(q * 60 + 30), 65, 34); in_(CFrame.new(v.X, v.Y + (q % 2) * 12, v.Z) * RY(q * 60 + 30), function() for j = 0, 5 do Y.add(0, 0, 0, 17, 4.6, 2, q % 2 == 0 and RU or GR_, RZ(j * 30), {n = q % 2 == 0 and "RustedBlock" or ME}) end; for j = 0, 7 do local a = j * pi / 4; Y.add(sin(a) * 9, cos(a) * 9, 0, 3, 3.4, 2, GR_, RZ(-j * 45), {n = ME}) end; Y.add(0, 0, 0.6, 5, 5, 2, tm.n, RZ(45), {n = NE}) end) end
        end
        -- ---- 4 DEV AHTAPOT
        B[4] = function()
            local C1, C2, C3 = {232, 92, 60}, {204, 66, 60}, {255, 206, 170}
            for q = 0, 3 do Y.add(0, 0.12, 0, 30, 0.3, 12.4, {24, 60, 120}, RY(q * 45), {n = GL}) end; duzHalka(16, 16, 6.6, 1.6, 2, {196, 160, 120}, 0.5, nil, 0)
            for i = 1, 40 do local a, r = f() * 6.28, 36 + f() * 7; if cos(a) < 0.88 then local v = pol(a, r, 0); local c = sec({{255, 110, 150}, {250, 170, 70}, {120, 230, 190}, {190, 120, 240}}); local h = 3 + f() * 7; for q = 0, 1 do Y.add(v.X + q * 1.4, h * (0.45 - q * 0.1), v.Z, 1.4, h * (1 - q * 0.3), 1.4, c, RZ(f() * 50 - 25) * RX(f() * 50 - 25)) end end end
            par("bas", 0, 12, 0, function(a) for i = 0, 5 do local w = ({17, 21, 23, 22, 18, 11})[i + 1]; for q = 0, 1 do a(0, -5 + i * 5, -i * 0.9, w, 5.6, w, i % 2 == 0 and C1 or C2, RY(q * 45)) end end; for _, u in ipairs({1, -1}) do goz(a, u * 6, 3.6, 11.4, 5.4, {255, 230, 90}, u); a(u * 6, 3.6, 12.2, 1.2, 4, 0.6, DK); a(u * 6, 7.6, 11, 7.6, 2.4, 2.6, C2, RZ(u * 15)) end; a(0, -3, 11, 6, 3, 1, DK, nil); for i = 1, 14 do local g = f() * 6.28; local v = pol(g, 11.2, 6 + f() * 12); a(v.X, v.Y, v.Z - 3, 2.4, 2.4, 2.4, C3, RY(math.deg(g)) * RZ(45)) end
                for q = 0, 5 do a(0, 27, -4 + 0, 13, 2.2, 3.4, {236, 184, 60}, RY(q * 30), GO) end; for q = 0, 5 do local v = pol(q * pi / 3, 6, 30); a(v.X, v.Y, v.Z - 4, 1.6, 5, 1.6, {236, 184, 60}, RY(45), GO) end end)
            for i = 1, 6 do local g = i * 60 - 30; local p = pol(math.rad(g), 13, 2); par("a" .. i, p.X, p.Y, p.Z, function(a) local T0 = Y.T; Y.T = T0 * RY(g); for q = 0, 3 do local w = 7.4 - q * 0.8; a(0, 2 + q * 5, 1 + q * 0.6, w, 6.4, w, q % 2 == 0 and C1 or C2, RX(6) * RY(q * 20)); a(0, 2 + q * 5, 1 + q * 0.6 + w * 0.5, w * 0.5, 2, 0.8, C3) end; Y.T = T0 end)
                par("b" .. i, p.X, 23, p.Z, function(a) local T0 = Y.T; Y.T = T0 * RY(g); for q = 0, 5 do local w = 5.4 - q * 0.75; a(0, 0, 2 + q * 5, w, w * 0.9, 6.2, q % 2 == 0 and C2 or C1, RZ(q * 12)); a(0, -w * 0.5, 2 + q * 5, w * 0.6, 0.8, 3, C3) end; Y.T = T0 end) end
            for q = 0, 5 do local v = pol(math.rad(q * 60 + 30), 63, 14); in_(CFrame.new(v.X, v.Y, v.Z) * RY(q * 60 + 30), function() for j = 0, 7 do local w = 6.4 - j * 0.65; Y.add(sin(j * 0.9) * 3.4, j * 5.4, cos(j * 0.7) * 2.6, w, 6.6, w, j % 2 == 0 and C1 or C2, RZ(-cos(j * 0.9) * 26) * RY(j * 20)); if j % 2 == 0 then Y.add(sin(j * 0.9) * 3.4, j * 5.4, cos(j * 0.7) * 2.6 + w * 0.5, w * 0.5, w * 0.5, 0.8, C3, RZ(45)) end end end) end
        end
        -- ---- 5 BUZ KRALICESI
        B[5] = function()
            local I1, I2, I3 = {180, 222, 246}, {226, 244, 255}, {104, 160, 220}
            for q = 0, 3 do local v = pol(math.rad(q * 90 + 45), 34, 0); in_(CFrame.new(v.X, 0, v.Z), function() o8(0, 1.4, 0, 5, 2.8, {90, 92, 110}, {n = ST}); o8(0, 3.6, 0, 7, 1.6, {120, 122, 140}, {n = ME}); for j = 0, 3 do Y.add(sin(j * 1.57) * 1.2, 6 + (j % 2) * 1.6, cos(j * 1.57) * 1.2, 2, 5 + (j % 2) * 2, 2, j % 2 == 0 and {255, 150, 30} or {255, 80, 20}, RY(45) * RZ(sin(j) * 14), {n = NE}) end; kt.yer[q + 1] = {v.X, v.Z} end) end
            par("gov", 0, 14, 0, function(a) for i = 0, 5 do local w = 17 - i * 2.4; for q = 0, 1 do a(0, -12 + i * 4, 0, w, 4.4, w, i % 2 == 0 and I1 or I2, RY(q * 45 + i * 9), IC) end end; a(0, 13, 0, 7.4, 8, 5.4, I3); a(0, 13.6, 2.8, 4.6, 5, 0.6, {120, 240, 255}, RZ(45), NE); a(0, 17.6, 0, 11, 2, 5, I2, nil, IC); for _, u in ipairs({1, -1}) do a(u * 5.6, 19, -1, 2.4, 6, 4, I2, RZ(-u * 32), IC); a(u * 2.6, 6, -6, 5, 26, 1, {150, 190, 240}, RX(9) * RZ(u * 6), IC) end; a(0, 20, 0, 2.6, 3, 2.6, {206, 226, 246}); a(0, 24, 0, 6, 7, 6, {214, 232, 248}); a(0, 25, -2.4, 7.6, 9, 4, {240, 250, 255}); for _, u in ipairs({1, -1}) do goz(a, u * 1.5, 24.6, 3, 1.4, {60, 200, 255}, u); a(u * 3.6, 21, -1.6, 1.6, 11, 3, {240, 250, 255}) end; a(0, 22, 3.1, 1.8, 0.4, 0.3, {80, 110, 170})
                for q = 0, 6 do local g = (q - 3) * 26; local v = pol(math.rad(g), 3.4, 31.6 - abs(q - 3) * 1.1); a(v.X, v.Y, v.Z, 1.2, 9 - abs(q - 3) * 1.9, 1.2, q % 2 == 0 and {120, 240, 255} or I2, RY(g) * RX(9), q % 2 == 0 and NE or IC) end end)
            for i, u in ipairs({1, -1}) do par("el" .. i, u * 7.4, 30, 0, function(a) a(u * 2, -3, 1.4, 2.6, 8, 2.6, I3, RZ(u * 24) * RX(-20)); a(u * 4, -8, 4.4, 3.4, 7, 3.4, I2, RX(-52), IC); a(u * 4, -9.6, 8, 2, 2, 2.6, {214, 232, 248}); if i == 1 then a(u * 4, -4, 9, 1, 30, 1, {150, 200, 240}, nil, IC); for q = 0, 5 do a(u * 4, 13, 9, 1.3, 10, 1.3, q % 2 == 0 and I2 or {120, 240, 255}, RZ(q * 30), q % 2 == 1 and NE or IC) end end end) end
            par("kal", 0, 12, 0, function(a) for q = 0, 9 do local g = q * 36; local v = pol(math.rad(g), 15.5, 0); a(v.X, v.Y - 1, v.Z, 4.4, 17 + (q % 2) * 4, 2, I1, RY(g) * RZ(q % 2 * 14 - 7), IC, 0.35); a(v.X, v.Y - 3, v.Z, 1, 14, 2.3, {120, 240, 255}, RY(g) * RZ(q % 2 * -20 + 10), NE) end end)
            for i = 1, 3 do par("sar" .. i, ({-24, 0, 24})[i], 52, -26, function(a) for q = 0, 3 do local w = 7 - q * 1.7; a(0, 5 - q * 5, 0, w, 6, w, q % 2 == 0 and I1 or I2, RY(q * 28), IC) end; a(0, 8, 0, 9, 2, 9, I2, RY(45), IC) end) end
            par("duv", 0, -9, 0, function(a) for q = 0, 13 do if q < 5 or q > 7 then a((q - 6.5) * 6.2, 0, 0, 5.8, 9 + (q * 7 % 4) * 1.6, 2.6, q % 2 == 0 and I1 or I2, RZ((q * 5 % 7) - 3), IC); a((q - 6.5) * 6.2, -1, 1.4, 0.7, 7, 0.4, {120, 240, 255}, RZ(12), NE) end end end)
            for i = 1, 30 do local a, r = f() * 6.28, 39 + f() * 4; if cos(a) < 0.88 then local v = pol(a, r, 0); local h = 4 + f() * 9; Y.add(v.X, h * 0.4, v.Z, 2.4, h, 2.4, i % 4 == 0 and tm.n or sk(I1, 0.1), RZ(f() * 40 - 20) * RX(f() * 40 - 20) * RY(45), {n = i % 4 == 0 and NE or IC}) end end
            for q = 0, 11 do local v = pol(math.rad(q * 30), 63.6, 0); for j = 0, 2 do Y.add(v.X + (f() - 0.5) * 9, 17 + q * 5.4 - j * 1.4, v.Z + (f() - 0.5) * 9, 2 - j * 0.3, 11 + f() * 8, 2 - j * 0.3, sk(I2, 0.06), RY(45), {n = IC}) end end
        end
        -- ---- 6 KUM SOLUCANI
        B[6] = function()
            local S1, S2, S3 = {190, 112, 66}, {158, 84, 52}, {236, 196, 130}
            for q = 0, 2 do local v = pol(math.rad(q * 120 + 60), 27, 0); in_(CFrame.new(v.X, 0, v.Z), function() for j = 0, 2 do local w = pol(j * 2.1, 3, 0); o8(w.X, 3.2, w.Z, 4.2, 6.4, {210, 44, 36}); Y.add(w.X, 3.2, w.Z, 4.5, 1.2, 4.5, {250, 220, 70}); Y.add(w.X, 7, w.Z, 0.5, 2, 0.5, {255, 170, 40}, RZ(20), {n = NE}) end; for j = 0, 3 do Y.add(0, 0.14, 0, 15, 0.24, 6.2, DK, RY(j * 45)) end; duzHalka(7, 10, 4, 0.4, 0.8, {255, 200, 40}, 0.2, NE, 0); kt.yer[q + 1] = {v.X, v.Z, #Y.b} end) end
            for i = 1, 7 do par("s" .. i, 0, -8 - i, 0, function(a) local w = i == 1 and 13 or 13.4 - i * 0.7; for q = 0, 1 do a(0, 0, 0, w, 7.4, w, i % 2 == 0 and S2 or S1, RY(q * 45)); a(0, 3, 0, w * 1.08, 1.6, w * 1.08, S3, RY(q * 45 + 22)) end; if i > 1 then for q = 0, 5 do local v = pol(q * pi / 3 + i, w * 0.56, 0); a(v.X, v.Y, v.Z, 1.4, 4.6, 1.4, KEM, RY(q * 60 + math.deg(i)) * RX(50)) end
                else for q = 0, 1 do a(0, 4.6, 0, 11, 2, 11, {110, 20, 34}, RY(q * 45)); a(0, 5.4, 0, 5, 1.4, 5, {255, 70, 40}, RY(q * 45), NE) end; for q = 0, 11 do local v = pol(q * pi / 6, 5.8, 7.4); a(v.X, v.Y, v.Z, 1.5, 6, 1.5, KEM, RY(q * 30) * RX(-24)) end; for q = 0, 5 do local v = pol(q * pi / 3 + 0.5, 9.6, 5.6); a(v.X, v.Y, v.Z, 5, 9, 2, S2, RY(math.deg(q * pi / 3 + 0.5)) * RX(38)); a(v.X, v.Y - 5, v.Z, 1.8, 1.8, 1.8, {50, 236, 210}, RY(45), NE) end end end) end
            for i = 1, 26 do local a, r = f() * 6.28, 37 + f() * 6; if cos(a) < 0.88 then local v = pol(a, r, 0); Y.add(v.X, 0.6, v.Z, 9 + f() * 7, 2 + f() * 2.4, 7 + f() * 6, sk({226, 190, 128}, 0.12), RY(f() * 180) * RZ(f() * 10 - 5), {n = KUM}) end end
            for q = 0, 5 do local a = math.rad(q * 60 + 30); if q ~= 5 and q ~= 0 then local v = pol(a, 40, 0); Y.add(v.X, 5, v.Z, 4, 10, 4, {92, 150, 84}, RY(q * 20), {n = GR}); for _, u in ipairs({1, -1}) do Y.add(v.X + u * 3.4, 6 + u, v.Z, 4, 2.2, 2.2, {92, 150, 84}, nil, {n = GR}); Y.add(v.X + u * 4.6, 8.4 + u, v.Z, 2.2, 5, 2.2, {104, 164, 92}, nil, {n = GR}) end end end
            for q = 0, 5 do local v = pol(math.rad(q * 60 + 30), 65, 20 + (q % 2) * 16); in_(CFrame.new(v.X, v.Y, v.Z) * RY(q * 60 + 30), function() for j = 0, 3 do Y.add(0, j * 4 - 2, -1, 15 - j * 4, 4, 9 - j * 2, j % 2 == 0 and tm.s or tm.y, nil, {n = KUM}) end; Y.add(0, 15.4, -1, 3, 3, 3, tm.n, RY(45) * RX(45), {n = NE}); Y.add(0, 2, 3, 4, 4, 0.6, tm.n2, RZ(45), {n = GO}) end) end
        end
        -- ---- 7 AYNA SOVALYE
        B[7] = function()
            local M1, M2, M3 = {196, 206, 222}, {118, 128, 150}, {60, 78, 160}
            for q = 0, 3 do local v = pol(math.rad(q * 90 + 45), 28, 0); for j = 0, 3 do Y.add(v.X, 0.2, v.Z, 14, 0.4, 5.8, {60, 64, 84}, RY(j * 45)) end; Y.add(v.X, 0.44, v.Z, 7.6, 0.3, 7.6, {120, 120, 130}, RY(45), {n = NE}); kt.yer[q + 1] = {v.X, v.Z, #Y.b} end
            par("isin", 0, 24, -70, function(a) for q = 0, 1 do a(0, 0, 0, 9, 50, 9, {255, 244, 190}, RY(q * 45), GL, 0.55) end; a(0, 0, 0, 1.6, 50, 1.6, {255, 250, 210}, RY(45), NE); a(0, 24, 0, 13, 2, 13, GOLD, RY(45), GO) end)
            par("gov", 0, 14, -10, function(a) for _, u in ipairs({1, -1}) do a(u * 3.4, -8.6, 0, 4.6, 11, 5.4, M1, nil, ME); a(u * 3.4, -12.8, 1.4, 5, 2.6, 8, M2, nil, ME); a(u * 3.4, -8, 2.8, 3.8, 3, 1, GOLD, RZ(45), GO); a(u * 7.6, 8, 0, 6.4, 5, 7.4, M1, RZ(-u * 18), ME); a(u * 7.8, 10.6, 0, 6.8, 1, 7.8, GOLD, RZ(-u * 18), GO) end; a(0, -2, 0, 12, 4, 7, M2, nil, ME); for q = -2, 2 do a(q * 2.4, -5, 3.4, 2.1, 5, 0.6, q % 2 == 0 and M3 or {150, 40, 60}) end; a(0, 4.6, 0, 13, 10, 8, M1, nil, ME); a(0, 5, 4.2, 6.6, 6.6, 0.8, {190, 226, 255}, RZ(45), GL); a(0, 5, 4.6, 3, 3, 0.6, {255, 232, 150}, RZ(45), NE); a(0, 0, -5, 12, 24, 0.8, M3, RX(7)); a(0, 0, -5.6, 5, 5, 0.5, GOLD, RX(7) * RZ(45), GO)
                a(0, 13, 0, 7, 8, 7.4, M1, nil, ME); a(0, 13.4, 3.8, 6, 1.4, 0.6, {120, 220, 255}, nil, NE); a(0, 11, 3.8, 0.8, 4, 0.6, GOLD, nil, GO); a(0, 17.6, 0, 1.4, 2.6, 9, GOLD, nil, GO); for q = 0, 4 do a(0, 20 - q * 0.8, -1 - q * 2.2, 1.8, 6 - q * 0.6, 3, {190, 40, 60}, RX(-20 - q * 14)) end end)
            par("kil", 9.4, 17, -10, function(a) a(0, -4, 0.6, 3.6, 7, 3.6, M2, nil, ME); a(0, -8, 2, 3.4, 3.4, 5, M1, nil, ME); a(0, -8, 5.4, 1.4, 1.4, 4, {90, 54, 30}); a(0, -8, 7.6, 8, 1.8, 1.4, GOLD, nil, GO); a(0, -8, 21, 3, 0.9, 26, {214, 232, 250}, nil, GL); a(0, -8, 21, 1, 1.3, 25, {150, 220, 255}, nil, NE); a(0, -8, 35, 2.2, 0.8, 2.2, {214, 232, 250}, RY(45), GL) end)
            par("kal", -9.4, 17, -10, function(a) a(0, -4, 0.6, 3.6, 7, 3.6, M2, nil, ME); a(-1, -6, 4, 9, 13, 1.4, M3, nil, ME); a(-1, -13, 4, 6.4, 6.4, 1.3, M3, RZ(45), ME); a(-1, -7, 5, 6.4, 6.4, 0.8, {210, 234, 255}, RZ(45), GL); for _, u in ipairs({1, -1}) do a(-1 + u * 4.4, -6, 4.4, 1, 13.4, 1.6, GOLD, nil, GO) end; a(-1, 0.4, 4.4, 9.6, 1, 1.6, GOLD, nil, GO) end)
            for q = 0, 5 do local v = pol(math.rad(q * 60 + 30), 64.4, 30); in_(CFrame.new(v.X, v.Y, v.Z) * RY(q * 60 + 30), function() for j = 0, 5 do Y.add(0, 0, 0, 16, 4.3, 1.2, GOLD, RZ(j * 30), {n = GO}) end; for j = 0, 5 do Y.add(0, 0, 0.5, 13.4, 3.6, 1, {200, 224, 246}, RZ(j * 30), {n = GL}) end; for _, u in ipairs({1, -1}) do Y.add(u * 5, -13, 0, 2, 30, 0.8, {214, 232, 250}, RZ(u * 38), {n = ME}); Y.add(u * 11, -20, 0, 6, 1.4, 1.6, GOLD, RZ(u * 38), {n = GO}) end end) end
        end
        -- ---- 8 KUKLA USTASI
        B[8] = function()
            local E1, K1 = {244, 232, 214}, {150, 24, 50}
            for q = 0, 5 do local g = q * 60 + 30; local v = pol(math.rad(g), 35, 0); in_(CFrame.new(v.X, 0, v.Z) * RY(g), function() o8(0, 1, 0, 6, 2, tm.t, {n = GO}); Y.add(0, 4, 0, 2, 5, 2, {110, 66, 40}, RY(45), {n = SW}); for _, u in ipairs({1, -1}) do Y.add(0, 4, 0, 6.4, 1.2, 1.2, GOLD, RZ(u * 45), {n = GO}) end; Y.add(0, 26, -1.6, 0.45, 40, 0.45, {255, 90, 170}, RX(-5), {n = NE, cc = 0}); kt.yer[q + 1] = {v.X, v.Z, #Y.b} end) end
            par("bas", 0, 38, -4, function(a) for i = 0, 4 do local w = ({13, 18, 20, 18, 12})[i + 1]; a(0, -11 + i * 5.4, 0, w, 5.8, 7, E1); a(0, -11 + i * 5.4, -3, w * 0.86, 5.6, 6, {60, 36, 84}) end; for _, u in ipairs({1, -1}) do a(u * 5, 3, 3.6, 6, 4, 0.8, DK, RZ(u * 12)); a(u * 5, 3, 4, 2.6, 2.6, 0.7, {255, 90, 170}, RZ(45), NE); a(u * 5, 7.6, 3.6, 6.4, 1.2, 1, K1, RZ(-u * 16)); a(u * 7, -3.4, 3.6, 4, 4, 0.5, {230, 90, 110}, RZ(45)); a(u * 4.4, -7, 3.8, 5.6, 1.6, 0.8, K1, RZ(u * 26)); a(u * 10, 14, -1, 6, 11, 6, u == 1 and K1 or {60, 36, 84}, RZ(-u * 40)); a(u * 15, 17.4, -1, 3, 3, 3, GOLD, RY(45), GO) end; a(0, -8, 3.8, 6, 1.8, 0.8, K1); a(0, -0.6, 4.4, 2, 4, 2, E1); a(0, 12.6, 0, 16, 2, 8, GOLD, nil, GO); a(5, -1.4, 4.1, 0.8, 4, 0.4, {90, 160, 255}, nil, NE); for q = -3, 3 do a(q * 2.6, -14.4, 0, 2.2, 6 - abs(q), 5, q % 2 == 0 and K1 or GOLD, RZ(q * 8)) end end)
            for i, u in ipairs({1, -1}) do par("el" .. i, u * 24, 32, 4, function(a) a(0, 0, 0, 8, 3, 9, E1); a(0, 1, -6, 6, 5, 5, {60, 36, 84}); a(0, 1, -8.6, 7, 6, 1.6, GOLD, nil, GO); for q = 0, 3 do a(-3 + q * 2, -0.6, 7, 1.6, 2, 6, E1, RX(16)); a(-3 + q * 2, -3.4, 10, 1.4, 1.8, 4, E1, RX(56)); a(-3 + q * 2, 10, 8, 0.3, 20, 0.3, {255, 90, 170}, nil, NE, 0.05) end; a(-u * 5, -0.8, 2, 1.8, 2, 6, E1, RY(-u * 44)) end)
                par("kuk" .. i, u * 14, 5.4, 14, function(a) a(0, 0, 0, 4.4, 5.6, 3, i == 1 and {70, 130, 220} or {60, 170, 100}); a(0, 5, 0, 4, 4, 4, {226, 180, 134}, nil, SW); a(0, 7.6, 0, 4.8, 1.6, 4.8, i == 1 and {240, 190, 50} or K1); a(0, 9.4, 0, 1.6, 2.6, 1.6, i == 1 and {240, 190, 50} or K1, RY(45)); for _, e in ipairs({1, -1}) do a(e * 1, 5.4, 2.1, 0.9, 0.9, 0.3, {255, 60, 60}, nil, NE); a(e * 3, 0.4, 0.6, 1.4, 5.4, 1.4, {226, 180, 134}, RX(-24) * RZ(e * 14), SW); a(e * 1.2, -4, 0, 1.5, 3.6, 1.6, {70, 50, 40}) end; a(0, 1, 1.7, 1, 1, 0.4, GOLD, RZ(45), GO); a(0, 20, 0, 0.3, 22, 0.3, {255, 90, 170}, nil, NE, 0.05) end) end
            for q = 0, 11 do local g = q * 30; local v = pol(math.rad(g), 63.4, 10 + q * 5.8); if q > 0 then in_(CFrame.new(v.X, v.Y + 12, v.Z) * RY(g), function() for j = -1, 1 do Y.add(j * 5, -abs(j) * 1.6, 0, 6, 5 - abs(j) * 0.6, 0.8, j == 0 and GOLD or K1, RZ(-j * 14), {n = "FabricBlock"}) end; Y.add(0, 4, 0, 3, 3, 1, tm.n, RZ(45), {n = NE}) end) end end
        end
        -- ---- 9 SAAT DEVI
        B[9] = function()
            local G1, G2, FI = {212, 164, 76}, {150, 108, 50}, {250, 242, 218}
            for q = 0, 11 do local g = q * 30; local v = pol(math.rad(g), 34, 0); in_(CFrame.new(v.X, 0, v.Z) * RY(g), function() Y.add(0, 0.2, 0, 9, 0.4, 9, G2, nil, {n = GO}); Y.add(0, 0.42, 0, 7.4, 0.3, 7.4, {110, 96, 70}, nil, {n = NE}); kt.yer[q + 1] = {v.X, v.Z, #Y.b}; local n = q == 0 and 12 or q; for j = 1, n % 3 + 1 do Y.add((j - (n % 3 + 2) / 2) * 1.6, 0.66, 0, 0.8, 0.2, 4.6, DK, n % 2 == 0 and RY(24) or nil) end end) end
            duzHalka(26, 12, 12, 0.3, 1, G1, 0.1, GO, 15); o8(0, 1.2, 0, 8, 2.4, G1, {n = GO}); o8(0, 3.4, 0, 5, 2, G2, {n = GO})
            par("yel", 0, 1.5, 0, function(a) for q = 0, 4 do a(0, 0, 8 + q * 6.6, 3.4 - q * 0.36, 1.7, 6.7, q % 2 == 0 and {200, 30, 44} or {255, 70, 70}, nil, q % 2 == 1 and NE or nil) end; a(0, 0, 40, 4, 1.7, 4, {200, 30, 44}, RY(45)) end)
            par("akr", 0, 1.5, 0, function(a) for q = 0, 3 do a(0, 0, -7.6 - q * 6, 4.4, 1.7, 6.1, q % 2 == 0 and {40, 70, 66} or {90, 255, 200}, nil, q % 2 == 1 and NE or nil) end; a(0, 0, -31, 6.4, 1.7, 6.4, {40, 70, 66}, RY(45)) end)
            par("yuz", 0, 34, -24, function(a) for q = 0, 5 do a(0, 0, 0, 38, 10.2, 4, G1, RZ(q * 30), GO); a(0, 0, 1.6, 33, 8.9, 2, FI, RZ(q * 30)) end; for q = 0, 11 do local g = q * pi / 6; a(sin(g) * 14.4, cos(g) * 14.4, 2.9, q % 3 == 0 and 1.6 or 0.9, 3.4, 0.5, DK, RZ(-q * 30)); a(sin(g) * 19.6, cos(g) * 19.6, 0, 4, 4, 3, G2, RZ(-q * 30), GO) end; for _, u in ipairs({1, -1}) do goz(a, u * 6, 3.6, 3, 5, {90, 255, 200}, u); a(u * 6, 7.8, 3.4, 7, 1.3, 0.8, G2, RZ(-u * 16), GO); a(u * 4.6, -6.4, 3.2, 7, 1.7, 0.8, G2, RZ(-u * 22), GO); a(u * 9, 22, 0, 8, 8, 5, G1, RZ(45), GO) end; a(0, 0, 3.6, 3, 3, 1, {200, 30, 44}, RZ(45), NE); a(0, 21.6, 0, 4, 7, 4, G2, nil, GO) end)
            par("sar", 0, 34, -30, function(a) a(0, 0, 0, 3, 3, 3, G1, RY(45), GO); a(0, -15, 0, 1.3, 30, 1.3, G1, nil, GO); for q = 0, 3 do a(0, -31, 0, 12, 5, 3, G1, RZ(q * 45), GO) end; a(0, -31, 1, 5, 5, 2.6, {90, 255, 200}, RZ(45), NE) end)
            for q = 0, 5 do local v = pol(math.rad(q * 60 + 30), 65, 34); in_(CFrame.new(v.X, v.Y + (q % 2) * 8, v.Z) * RY(q * 60 + 30), function() for j = 0, 5 do Y.add(0, 0, 0, 19, 5.1, 1.6, G1, RZ(j * 30), {n = GO}); Y.add(0, 0, 0.6, 16, 4.3, 1.4, FI, RZ(j * 30)) end; for j = 0, 3 do local a = j * pi / 2; Y.add(sin(a) * 6.6, cos(a) * 6.6, 1.5, 0.9, 2.2, 0.4, DK, RZ(-j * 90)) end; Y.add(1.6, 1.6, 1.6, 0.9, 5, 0.4, DK, RZ(-45 - q * 20)); Y.add(-1.4, 2.6, 1.7, 0.6, 7, 0.4, {200, 30, 44}, RZ(28 + q * 40)); Y.add(0, 0, 1.8, 1.6, 1.6, 0.6, tm.n2, RZ(45), {n = NE}) end) end
        end
        -- ---- 10 GOLGE KRAL
        B[10] = function()
            dilim({44, 34, 66}, {28, 22, 42}); local S1, S2, VI = {30, 24, 46}, {52, 38, 82}, {178, 70, 255}
            for q = 0, 3 do local g = q * 90 + 45; local v = pol(math.rad(g), 46.2, 0); in_(CFrame.new(v.X, 0, v.Z) * RY(g + 180), function() Y.add(0, 7, 0.6, 1.2, 14, 1.2, S2, nil, {n = OBS}); Y.add(0, 13.6, 2.4, 1, 1, 5, S2); Y.add(0, 11, 4.4, 3.4, 4, 3.4, {60, 60, 70}, nil, {n = NE}); kt.yer[q + 1] = {v.X * 0.88, v.Z * 0.88, #Y.b}; Y.add(0, 13.4, 4.4, 4.4, 0.9, 4.4, S2); Y.add(0, 8.7, 4.4, 4.4, 0.8, 4.4, S2) end) end
            par("gov", 0, 22, 0, function(a) for i = 0, 6 do local w = ({21, 19, 17, 15.4, 15, 16.6, 13})[i + 1]; for q = 0, 1 do a(sin(i * 1.3) * 0.7, -18 + i * 5.6, 0, w, 6, w * 0.84, i % 2 == 0 and S1 or S2, RY(q * 45 + i * 7), q == 0 and OBS or nil) end end; for q = 0, 9 do local g = q * 36; local v = pol(math.rad(g), 10, -22); a(v.X, v.Y, v.Z, 3, 9, 1.4, S1, RY(g) * RX(-14) * RZ(q % 2 * 16 - 8)) end; a(0, 22, 0, 9, 10, 9, S1, nil, OBS); a(0, 22, 4.6, 6.6, 7, 0.6, {8, 6, 14}); for _, u in ipairs({1, -1}) do a(u * 1.8, 23, 5, 2.4, 1.2, 0.6, VI, RZ(u * 20), NE); a(u * 9, 17, 0, 9, 4, 9, S2, RZ(-u * 24), OBS); for q = 0, 2 do a(u * (8 + q * 3), 21 - q, 0, 1.8, 9 - q * 1.6, 1.8, S1, RZ(-u * (20 + q * 12)) * RY(45), OBS) end end; a(0, 19.4, 5, 4, 0.7, 0.5, VI, nil, NE)
                for q = 0, 8 do local g = q * 40; local v = pol(math.rad(g), 5.4, 31); a(v.X, v.Y, v.Z, 1.6, q % 2 == 0 and 11 or 7, 1.6, q % 2 == 0 and VI or S2, RY(g) * RX(13), q % 2 == 0 and NE or OBS) end; for q = 0, 1 do a(0, 27.4, 0, 11.4, 2, 11.4, S2, RY(q * 45), OBS) end end)
            for i, u in ipairs({1, -1}) do par("el" .. i, u * 24, 20, 8, function(a) a(0, 0, 0, 8, 4, 8, S1, RY(45), OBS); a(0, 0, -5, 5, 5, 6, S2); a(0, 2.3, 0, 3, 0.6, 3, VI, RY(45), NE); for q = 0, 3 do a(-4.2 + q * 2.8, 0, 6.4, 2, 2.4, 7, S2, RY((q - 1.5) * -9) * RX(12)); a(-4.6 + q * 3.05, -2.4, 11.4, 1.2, 1.4, 6.6, VI, RY((q - 1.5) * -9) * RX(40), NE) end end) end
            par("kalp", 0, 24, 9, function(a) for q = 0, 2 do a(0, 0, 0, 6, 6, 6, q == 0 and {255, 60, 110} or {255, 110, 150}, RY(q * 30) * RX(45) * RZ(q * 30), NE) end; for q = 0, 5 do local g = q * 60; a(sin(math.rad(g)) * 5.6, cos(math.rad(g)) * 5.6, 0, 1.6, 5, 1.6, S2, RZ(-g + 90), OBS) end end)
            par("kol", 0, -7, 0, function(a) for q = 0, 6 do a((q - 3) * 11, 0, 0, 11.1, 1.7, 1.9, q % 2 == 0 and VI or S2, nil, q % 2 == 0 and NE or OBS) end end)
            for i = 1, 3 do par("kur" .. i, 0, -7, 0, function(a) for q = 0, 2 do a(0, 0, 0, 5, 5, 5, q == 0 and S1 or S2, RY(q * 30) * RX(q * 30), OBS) end; for q = 0, 2 do a(0, 0, 0, 1.2, 7.4, 1.2, VI, q == 0 and RX(0) or q == 1 and RX(90) or RZ(90), NE) end end) end
            for q = 0, 11 do local g = q * 30 + 15; local v = pol(math.rad(g), 53, 60); if q ~= 0 and q ~= 11 then in_(CFrame.new(v.X, v.Y, v.Z) * RY(g), function() for j = 0, 2 do Y.add(0, j * 8, 5 + j * 2.4, 4.6 - j * 1.4, 10, 4.6 - j * 1.4, sk(S2, 0.2), RX(18 - j * 14) * RY(45), {n = OBS}) end; Y.add(0, 20, 8.6, 1, 6, 1, VI, RY(45), {n = NE}) end) end end
        end
        -- ---- KATLAR
        for i = 1, N do katKur(i, P.sira[i]) end
        -- ---- TABAN: meydan, merdiven, heykeller, mesaleler
        Y.T = I0; tm = BT[P.sira[1]]; local TAS1, TAS2 = {126, 122, 136}, {92, 90, 108}
        for q = 0, 5 do Y.add(0, 0.5, 0, 200, 1, 53.6, {82, 82, 98}, RY(q * 30), {n = CO}) end; duzHalka(98, 24, 26, 2.4, 3, TAS1, 1.4, ST, 0, {[0] = true, [1] = true, [23] = true}); duzHalka(80, 24, 21.4, 0.3, 1.2, GOLD, 1.1, GO, 0); duzHalka(88, 36, 1.6, 0.5, 5, tm.n, 1, NE, 0)
        if not P.kat[1].cuk then disk6(47, 5.5, 11, TAS2, ST) end; for q = 1, 11 do local g = q * 30; in_(RY(g) * CFrame.new(0, 6.4, 50), function() Y.add(0, 0, 0, 27, 12, 4, TAS1, nil, {n = ST}); Y.add(0, -5, 2, 29, 2.4, 5, TAS2, nil, {n = ST}); Y.add(0, 1, 2.2, 12, 5, 0.5, tm.n, nil, {n = NE}); Y.add(0, 1, 2.5, 3.4, 3.4, 0.4, DK, RZ(45)) end) end
        Y.add(0, 6, 54, 30, 12, 16, TAS1, nil, {n = ST}); Y.add(5, 6, 65, 55, 12, 5.6, TAS2, nil, {n = ST})
        for q = 0, 11 do Y.add(-8, (12.6 - q) / 2 + 0.6, 69.4 + q * 2.4, 28, 12.8 - q, 2.6, q % 2 == 0 and TAS1 or TAS2, nil, {n = MA}) end; Y.add(-8, 13.4, 75, 1, 0.2, 1, DK); for _, u in ipairs({1, -1}) do for q = 0, 3 do Y.add(-8 + u * 15.4, 10 - q * 2.9, 71.6 + q * 7.4, 3, 9, 7.6, tm.s, nil, {n = tm.m}); Y.add(-8 + u * 15.4, 16 - q * 2.9, 71.6 + q * 7.4, 2, 3, 2, tm.n, RY(45), {n = NE}) end end
        for _, u in ipairs({1, -1}) do in_(CFrame.new(-8 + u * 34, 1, 104) * RY(u * -14), function()   -- bekci heykelleri
            Y.add(0, 4, 0, 15, 8, 15, TAS2, nil, {n = ST}); Y.add(0, 8.6, 0, 17, 1.2, 17, GOLD, nil, {n = GO}); for _, e in ipairs({1, -1}) do Y.add(e * 2.8, 15, 0, 4, 12, 4.6, TAS1, nil, {n = ST}); Y.add(e * 7.6, 28, 0, 5, 5, 6, TAS2, RZ(-e * 14), {n = ST}); Y.add(e * 8, 22, 2.4, 3, 10, 3.4, TAS1, RX(-30), {n = ST}) end; Y.add(0, 25, 0, 11, 11, 6.4, TAS1, nil, {n = ST}); Y.add(0, 34.6, 0, 6.4, 7.6, 6.4, TAS1, nil, {n = ST}); Y.add(0, 35, 3.3, 5, 1.2, 0.5, tm.n, nil, {n = NE}); Y.add(0, 40, 0, 1.6, 4, 7, GOLD, nil, {n = GO}); Y.add(0, 27, 7, 2, 40, 2, TAS2, nil, {n = ME}); Y.add(0, 48.6, 7, 4.4, 9, 1.2, GOLD, RZ(0), {n = GO}); Y.add(0, 48.6, 7, 4, 4, 2, tm.n, RZ(45), {n = NE}) end) end
        for q = 0, 9 do local g = 40 + q * 31; local v = pol(math.rad(g), 86, 1); in_(CFrame.new(v.X, v.Y, v.Z) * RY(g), function() if q % 2 == 0 then o8(0, 5, 0, 3, 10, TAS2, {n = ST}); o8(0, 10.6, 0, 6, 1.6, GOLD, {n = GO}); for j = 0, 2 do Y.add(sin(j * 2) * 0.9, 13.6, cos(j * 2) * 0.9, 2.4, 6, 2.4, j == 0 and {255, 210, 80} or {255, 110, 30}, RY(45) * RZ(j * 9 - 9), {n = NE}) end
            else for j = 0, 2 do Y.add(0, 5 + j * 5.4, 0, 11 - j * 3, 6, 11 - j * 3, sk({44, 96, 70}, 0.2), RY(j * 30), {n = GR}) end; Y.add(0, 1.4, 0, 2.4, 4, 2.4, {92, 62, 40}, nil, {n = WO}) end end) end
        -- asansor raylari
        local UY = y0 + N * KH; for _, e in ipairs({{16.6, 80}, {31.4, 80}}) do for q = 0, N - 1 do Y.add(e[1], y0 + (q + 0.5) * KH, e[2], 1.6, KH + 0.6, 1.6, {70, 72, 92}, nil, {n = ME}); Y.add(e[1], y0 + (q + 0.5) * KH, e[2] + 0.9, 0.6, KH, 0.5, BT[P.sira[q + 1]].n, nil, {n = NE}) end end
        for q = 0, N do Y.add(24, y0 + q * KH - 6, 80, 16, 1.6, 1.6, GOLD, nil, {n = GO}); if q > 0 and q < N + 1 then Y.add(24, y0 + q * KH - 4, 74, 1.2, 1.2, 12, {70, 72, 92}, RX(-14)) end end; Y.add(24, 7, 73, 15, 13.4, 12.6, TAS2, nil, {n = ST})
        -- ---- CATI: hazine salonu
        do kt = {m = {}, o = {}, y = UY}; P.cati = kt; ky = UY; Y.T = CFrame.new(0, UY, 0); local L1, L2 = {250, 246, 236}, {60, 80, 160}
            disk6(49, -1.5, 3, L1, MA); for q = 0, 11 do local v = pol(math.rad(q * 30 + 15), 30, 0.04); Y.add(v.X, v.Y, v.Z, 1.4, 0.2, 34, GOLD, RY(q * 30 + 15), {n = GO}) end; duzHalka(43, 24, 11.4, 0.3, 1.2, {255, 220, 100}, 0.08, NE, 0)
            Y.add(0, -1, 54.5, 30, 2, 17, L1, nil, {n = MA}); Y.add(5, -1, 65, 56, 2, 6, L1, nil, {n = MA}); Y.add(-2.5, 1.9, 67.6, 41, 3.8, 0.8, L1); Y.add(32.6, 1.9, 65, 0.8, 3.8, 6, L1); Y.add(-22.6, 1.9, 65, 0.8, 3.8, 6, L1); Y.add(16, 2, 57, 1, 4, 11, L1); Y.add(0, 0.06, 54.5, 10, 0.2, 15, L2)
            for q = 1, 11 do in_(RY(q * 30) * CFrame.new(0, 0, 47), function() Y.add(0, 2, 0, 25, 4, 2, L1, nil, {n = MA}); Y.add(0, 4.4, 0, 25.6, 0.8, 3, GOLD, nil, {n = GO}) end) end
            for q = 0, 11 do in_(RY(q * 30 + 15) * CFrame.new(0, 0, 44), function() boru(30, 3.4, L1, {n = MA}); Y.add(0, 1.6, 0, 6, 3.2, 6, GOLD, nil, {n = GO}); Y.add(0, 30.6, 0, 6.6, 2.4, 6.6, GOLD, nil, {n = GO}); for j = 0, 4 do local a = math.rad(9 + j * 18); Y.add(0, 31 + sin(a) * 27, -44 + cos(a) * 44, 3.4 - j * 0.2, 2, 15.4 - j * 0.5, j % 2 == 0 and GOLD or L2, RX(90 - 9 - j * 17), {n = j % 2 == 0 and GO or nil}) end end) end
            duzHalka(43.4, 12, 24, 1.6, 4, GOLD, 32, GO, 0); for q = 0, 3 do Y.add(0, 59, 0, 14, 2, 5.8, GOLD, RY(q * 45), {n = GO}) end
            par("tac", 0, 72, 0, function(a) for q = 0, 7 do local g = q * 45; local v = pol(math.rad(g), 9, 0); a(v.X, 0, v.Z, 7.4, 5, 1.4, GOLD, RY(g), GO); a(v.X, 5, v.Z, 3.4, 8, 1.2, GOLD, RY(g) * RZ(0), GO); a(v.X, 10, v.Z, 2.4, 2.4, 2.4, BT[q % 10 + 1].n, RY(g) * RX(45), NE); a(v.X * 1.08, 0, v.Z * 1.08, 1.8, 1.8, 0.8, BT[(q + 4) % 10 + 1].n, RY(g) * RZ(45), NE) end end)
            for q = 0, 2 do Y.add(0, 0.6 + q * 1.2, -6, 34 - q * 7, 1.2, 26 - q * 6, q % 2 == 0 and L2 or L1, nil, {n = MA}) end
            Y.add(0, 7.6, -6, 15, 7, 9, {120, 70, 36}, nil, {n = SW}); for _, u in ipairs({-6.4, 0, 6.4}) do Y.add(u, 7.6, -6, 1.6, 7.4, 9.6, GOLD, nil, {n = GO}) end; Y.add(0, 11, -6, 13, 1.4, 7.4, {255, 220, 90}, nil, {n = NE}); for q = 1, 16 do Y.add(f() * 12 - 6, 11.8 + f() * 1.4, -6 + f() * 6 - 3, 2, 0.7, 2, GOLD, RY(f() * 90) * RZ(f() * 60 - 30), {n = GO}) end; for q = 1, 7 do Y.add(f() * 11 - 5.5, 12.8, -6 + f() * 5 - 2.5, 1.6, 1.6, 1.6, BT[q + 2].n, RX(45) * RY(f() * 90), {n = NE}) end; Y.add(0, 10, -1.2, 2.4, 3.4, 0.8, GOLD, nil, {n = GO})
            in_(CFrame.new(0, 11.2, -10.4), function() kt.m.kapak = Y.har(0, 0, 0, {u = 1, r = 3000}); local o = {k = kt.m.kapak}; for q = 0, 2 do Y.add(0, 1 + q * 1.4, 4.5, 15.4, 1.5, 9.6 - q * 2.2, {134, 80, 42}, nil, o) end; for _, u in ipairs({-6.4, 0, 6.4}) do Y.add(u, 2.4, 4.5, 1.7, 4.8, 9.9, GOLD, nil, {k = o.k, n = GO}) end end)
            for i = 1, 4 do local v = pol(math.rad(i * 90 - 45), 34, 0); in_(CFrame.new(v.X, 0, v.Z), function() for q = 0, 2 do o8(0, 1 + q * 1.2, 0, 8 - q * 2, 1.6, q % 2 == 0 and GOLD or L2) end end); par("fis" .. i, v.X, 6, v.Z, function(a) for q = 0, 2 do a(0, 0, 0, 1.6, 6, 1.6, q == 0 and {255, 90, 120} or {255, 230, 120}, RZ(q * 60), NE) end; a(0, 0, 0, 6, 1.6, 1.6, {120, 220, 255}, RY(45), NE); a(0, 0, 0, 1.6, 1.6, 6, {150, 255, 150}, RX(45), NE) end) end
            for q = 0, 9 do local i = P.sira[q % N + 1]; local v = pol(math.rad(q * 36 + 18), 37, 0); if q < N then in_(CFrame.new(v.X, 0, v.Z) * RY(q * 36 + 18 + 180), function() o8(0, 2, 0, 4.4, 4, L1, {n = MA}); o8(0, 4.4, 0, 5.4, 0.8, GOLD, {n = GO}); Y.add(0, 8, 0, 4, 4, 4, {60, 60, 70}, RY(45) * RX(45), {n = NE}); P.kat[q + 1].kup = #Y.b end) end end   -- kupalar: yenilen bossun rengiyle yanar
        end
        -- asansor kabini
        kt = P.cati; Y.T = I0; ky = 0; par("asn", 24, y0 - 0.6, 73.6, function(a) a(0, 0, 0, 13, 1.2, 11, {214, 218, 232}, nil, ME); a(0, 0.64, 0, 9, 0.2, 7, {90, 220, 255}, nil, NE); for _, u in ipairs({1, -1}) do a(u * 6.2, 2.4, 0, 0.6, 3.8, 11, {190, 220, 246}, nil, GL); a(u * 6.2, 8, 5, 0.9, 15, 0.9, GOLD, nil, GO); a(u * 6.2, 15.6, 0, 1, 1, 11, GOLD, nil, GO) end; a(0, 2.4, 5.2, 13, 3.8, 0.6, {190, 220, 246}, nil, GL); a(0, 15.8, 0, 13, 0.8, 11, {90, 90, 120}); a(0, 15.2, 0, 6, 0.5, 5, {255, 244, 210}, nil, NE) end)
        P.asn = {k = P.cati.m.asn, y = y0 - 0.6, x = 24, z = 73.6}
        for k, h in ipairs(Y.h) do P.rest[k] = h.p end
        P.gir = {-8, 3, 112}; P.UY = UY; P.y0 = y0
        bagla(Y); K.bol()
        return {blocks = Y.b, har = Y.h, gir = P.gir, oyun = P}
    end
    D.uretici.boss_kisa = function(t) return bosUret(t, 4) end
    D.uretici.boss_tam = function(t) return bosUret(t, 10) end
    -- ===== BOSS KULESI OYUNU: herkes oynar (dokunma = yer kontrolu). Boss vurursa biraz can kazanir; itme sadece kendime ve sinirli =====
    local BAD = {
        {"KUMARBAZ ZAR", "THE DICE GAMBLER", "EL DADO TAH\u{00DA}R"}, {"DEV YUMURTA", "THE GIANT EGG", "EL HUEVO GIGANTE"}, {"HURDA KRAL", "THE SCRAP KING", "EL REY CHATARRA"}, {"DEV AHTAPOT", "THE GIANT OCTOPUS", "EL PULPO GIGANTE"},
        {"BUZ KRAL\u{0130}\u{00C7}ES\u{0130}", "THE ICE QUEEN", "LA REINA DE HIELO"}, {"KUM SOLUCANI", "THE SAND WORM", "EL GUSANO DE ARENA"}, {"AYNA \u{015E}\u{00D6}VALYE", "THE MIRROR KNIGHT", "EL CABALLERO ESPEJO"}, {"KUKLA USTASI", "THE PUPPET MASTER", "EL TITIRITERO"},
        {"SAAT DEV\u{0130}", "THE CLOCK GIANT", "EL GIGANTE RELOJ"}, {"G\u{00D6}LGE KRAL", "THE SHADOW KING", "EL REY SOMBRA"},
    }
    local BIP = {
        {"Zar\u{0131}n sald\u{0131}r\u{0131}s\u{0131}ndan ka\u{00E7}, durunca zara dokun. 6 gelirse 2 kat hasar!", "Dodge the roll, then touch the die. A 6 means double damage!", "Esquiva y toca el dado cuando pare. \u{00A1}Un 6 es da\u{00F1}o doble!"},
        {"Yumurta yorulunca parlayan \u{00E7}atlaklara dokun", "When the egg gets tired, touch the glowing cracks", "Cuando se canse, toca las grietas brillantes"},
        {"4 k\u{00F6}\u{015F}edeki m\u{0131}knat\u{0131}slar\u{0131} yak (\u{00FC}st\u{00FC}nde dur)", "Stand on the 4 corner magnets to turn them on", "P\u{00E1}rate en los 4 imanes de las esquinas"},
        {"Kol yere vurunca kolun yan\u{0131}na ko\u{015F}, dokun", "When an arm hits the floor, run to it and touch it", "Cuando un brazo golpee el suelo, t\u{00F3}calo"},
        {"Ate\u{015F}ten alev al, buz kalkana ta\u{015F}\u{0131}", "Take fire from a brazier and bring it to the ice shield", "Toma fuego de un brasero y ll\u{00E9}valo al escudo"},
        {"K\u{0131}rm\u{0131}z\u{0131} halka seni izler: onu dinamite g\u{00F6}t\u{00FC}r!", "The red ring follows you: lead it to the dynamite!", "El anillo rojo te sigue: \u{00A1}ll\u{00E9}valo a la dinamita!"},
        {"\u{015E}\u{00F6}valye senin tersine y\u{00FC}r\u{00FC}r: onu \u{0131}\u{015F}\u{0131}\u{011F}\u{0131}n alt\u{0131}na sok", "The knight mirrors you: lead it under the light", "El caballero te imita al rev\u{00E9}s: ll\u{00E9}valo a la luz"},
        {"6 ipin yan\u{0131}nda dur, hepsini kes", "Stand next to the 6 strings to cut them", "P\u{00E1}rate junto a las 6 cuerdas para cortarlas"},
        {"Kollar\u{0131}n \u{00FC}st\u{00FC}nden z\u{0131}pla, yanan saate bas", "Jump over the hands, stand on the lit hours", "Salta las agujas y pisa las horas encendidas"},
        {"4 feneri yak, kalbi ortaya \u{00E7}\u{0131}ks\u{0131}n", "Light the 4 lanterns to reveal the heart", "Enciende los 4 faroles para ver el coraz\u{00F3}n"},
    }
    local BCAN = {12, 14, 14, 14, 14, 14, 12, 14, 14, 20}
    D.oyunlar.Boss = function(M, P, W, o)
        local G = sahneOyun(M, P, W, o); local N = P.N
        local kat, kt, S, sa, co, uyan, ic, an, mk, cd, yn = 1, P.kat[1], nil, 0, nil, 0, {}, {}, {}, {}, nil
        local hiz, bos0, bitti, gsay, top, lb, l2, ck, F = 1, 0, false, 0, {}, nil, nil, nil, {}
        local UZAK = CFrame.new(0, 4000, 0)
        local cfn, ang = CFrame.new, function(a, b, c) return CFrame.Angles(math.rad(a or 0), math.rad(b or 0), math.rad(c or 0)) end
        local L3 = function(t) return L_(t[1], t[2], t[3]) end
        local function ev(ad, q) q = q or kt; local p = P.rest[q.m[ad]]; return cfn(p[1], p[2] - q.y, p[3]) end
        local function koy(ad, cf, q) q = q or kt; local k = q.m[ad]; local it = G.by[k]; if it then G.uc[k] = nil; it.wc = W * cfn(0, q.y, 0) * cf end end
        local function gizle(ad, q) q = q or kt; an[ad] = nil; local it = G.by[q.m[ad]]; if it then G.uc[q.m[ad]] = nil; it.wc = W * UZAK end end
        local function git(ad, cf, s, h, cb, q) q = q or kt; an[ad] = nil; G.ucur(q.m[ad], cfn(0, q.y, 0) * cf, s, h, cb) end
        local function nerde(ad) local it = G.by[kt.m[ad]]; return it and (cfn(0, -kt.y, 0) * G.Wi * (it.wc or it.A)) or cfn() end
        local function boyaB(i, c) G.boya({i}, c) end
        local function bekle(t) coroutine.yield(sa + t) end
        local function rnd(a, b) return a + math.random() * (b - a) end
        local function yaw(x, z) return math.deg(math.atan2(x, z)) end
        local function hedef() if #ic == 0 then return V3(rnd(-20, 20), 0, rnd(10, 30)) end return ic[math.random(#ic)].v end
        local function enYakin(x, z) local b, bd = nil, 1e9; for _, e in ipairs(ic) do local d = (e.v.X - x) ^ 2 + (e.v.Z - z) ^ 2; if d < bd then b, bd = e.v, d end end return b end
        local function icte(x, z, r) local d = sqrt(x * x + z * z); if d > r then return x / d * r, z / d * r end return x, z end
        local function damga(i, x, z, t) mk[i] = {x, z, sa + t} end
        -- ---- can
        local function goster(yeni)
            local n = S and math.ceil(10 * max(0, S.can) / S.max - 0.001) or 10; if not yeni and kt.gn == n then return end
            kt.gn = n; local c = n > 6 and {60, 255, 110} or n > 3 and {255, 210, 50} or {255, 50, 50}
            for _, e in ipairs(kt.can) do boyaB(e[1], e[2] <= n and c or {36, 36, 44}) end
        end
        local function vur(n, q)
            if not S or S.son then return end
            S.can = S.can - n; S.tit = 1; if q then top[q.Name] = (top[q.Name] or 0) + n end; local f2 = S.can > S.max * 2 / 3 and 1 or S.can > S.max / 3 and 2 or 3
            if f2 > S.faz then S.faz = f2; G.yaz(f2 == 2 and L_("K\u{0131}zd\u{0131}! Daha h\u{0131}zl\u{0131}", "It is angry! Faster now", "\u{00A1}Se enfad\u{00F3}! M\u{00E1}s r\u{00E1}pido") or L_("SON G\u{00DC}C\u{00DC}! \u{00C7}ok h\u{0131}zl\u{0131}", "LAST STAND! Very fast", "\u{00A1}\u{00DA}LTIMA FUERZA!"), 3); log("BOSS | " .. BAD[kt.id][1] .. " | asama " .. f2) end
            goster()
        end
        local function carp(e, x, z, g)   -- boss bir oyuncuya vurdu
            if not S or S.son or sa - (yn[e.q.p] or -9) < 1.6 then return end
            yn[e.q.p] = sa; if S.can < S.max then S.can = min(S.max, S.can + 0.34); goster() end
            if e.q == M.me and M.me.r.Parent then local d = V3(e.v.X - x, 0, e.v.Z - z); d = d.Magnitude > 0.2 and d.Unit or V3(0, 0, 1); M.me.r.AssemblyLinearVelocity = W.Rotation * d * (g or 38) + V3(0, 30, 0); G.yaz(L_("Vuruldun! Boss biraz iyile\u{015F}ti", "You got hit! The boss healed a bit", "\u{00A1}Te dieron! El jefe se cur\u{00F3} un poco"), 2) end
        end
        local function darbe(x, z, r, h, g) for _, e in ipairs(ic) do if (e.v.X - x) ^ 2 + (e.v.Z - z) ^ 2 < r * r and e.v.Y < (h or 14) then carp(e, x, z, g) end end end
        -- donen kol: aci, uzunluk, yukseklik; carpani teget yonde iter
        local function cubuk(a, r0, r1, h, w) for _, e in ipairs(ic) do local x, z = e.v.X, e.v.Z; local s, c = sin(a), cos(a); local boy, yan = x * s + z * c, x * c - z * s; if boy > r0 and boy < r1 and abs(yan) < 1.7 and e.v.Y - 3 < h then carp(e, x - (w > 0 and 1 or -1) * c * 5, z + (w > 0 and 1 or -1) * s * 5, 30) end end end
        -- acik: sure boyunca yer()'e dokunan vurur
        local function acik(sure, yer, r, maks, n, fn)
            local t0, k = sa, 0; S.ac = true; maks = math.ceil(maks * (1 + 0.5 * (S.kisi - 1)))
            while sa - t0 < sure and k < maks and not S.son and S.can > 0 do
                for _, e in ipairs(ic) do local p = yer(e.v); if p and k < maks and (e.v.X - p.X) ^ 2 + (e.v.Z - p.Z) ^ 2 < r * r and e.v.Y < 18 and sa - (cd[e.q.p] or -9) > 0.8 then cd[e.q.p] = sa; k = k + 1; vur(n or 1, e.q.p); G.yaz(L_("VURDUN!  ", "HIT!  ", "\u{00A1}GOLPE!  ") .. e.q.p.Name, 1.4); if fn then fn(e, p) end end end
                bekle(0.05)
            end
            S.ac = nil; return k
        end
        local function haber(tr, en, es, s) G.yaz(L_(tr, en, es), s or 2.5) end
        local function DOKUN() haber("\u{015E}\u{0130}MD\u{0130}! Bossa dokun!", "NOW! Touch the boss!", "\u{00A1}AHORA! \u{00A1}Toca al jefe!", 4) end
        -- basinca dolan yerler (miknatis, ip, fener): e = {x, z, blok}
        local function dolan(dt, r, sure, ok, fn) for i, e in ipairs(kt.yer) do if not ok[i] then local v = nil; for _, q in ipairs(ic) do if (q.v.X - e[1]) ^ 2 + (q.v.Z - e[2]) ^ 2 < r * r then v = q end end; S.dl[i] = v and (S.dl[i] or 0) + dt or 0; if v then G.dl = max(G.dl, S.dl[i] / sure) end; if S.dl[i] >= sure then ok[i] = true; fn(i, v) end end end end
        -- dilim dusur
        local function dilimDusur(l, uyari, kal) for _, i in ipairs(l) do local t0 = sa; an["d" .. i] = function() return cfn(sin((sa - t0) * 46 + i) * 0.35, 0.15 + 0.15 * sin((sa - t0) * 30), 0) end end; bekle(uyari); for _, i in ipairs(l) do git("d" .. i, cfn(0, -8.2, 0), 0.4) end; bekle(kal); for _, i in ipairs(l) do git("d" .. i, cfn(), 1.6) end end
        local function kolCevir(tur, w0)   -- ortadan gecen kol: ustunden zipla
            local a, w = math.random() * 6.28, (math.random() < 0.5 and 1 or -1); local t0 = sa; an.kol = function(dt) local g = min(1, (sa - t0) / 1.6); a = a + dt * w * w0 * g; S.kol = {a + pi / 2, w}; return cfn(0, g < 1 and -3 + 4.6 * g or 1.6, 0) * ang(0, math.deg(a), 0) end
            haber("Kolun \u{00FC}st\u{00FC}nden z\u{0131}pla!", "Jump over the bar!", "\u{00A1}Salta la barra!"); bekle(1.6 + tur); S.kol = nil; git("kol", cfn(0, -7, 0) * ang(0, math.deg(a), 0), 0.5, 0, function() end); bekle(0.55); gizle("kol")
        end
        -- ================= 1 ZAR
        F[1] = {gir = function() gizle("kol"); gizle("para"); S.zp = V3(0, 0, 0); S.zy = 0
            an.yuz = function() local z = nerde("zar").Position; local h = enYakin(z.X, z.Z); if h then S.zy = S.zy + wr(math.atan2(h.X - z.X, h.Z - z.Z) - S.zy) * 0.08 end return cfn(z.X, z.Y + 14.7 + (S.hv and 7 or 0) + 0.5 * sin(sa * 2), z.Z) * ang(S.ac and 12 * sin(sa * 9) or 0, math.deg(S.zy), 0) end
            for i, u in ipairs({1, -1}) do an["el" .. i] = function() local z = nerde("zar").Position; return cfn(z.X, max(10, z.Y) + 3 + 2 * sin(sa * 2.4 + i), z.Z) * ang(0, math.deg(S.zy), 0) * cfn(u * (18 + (S.hv and 4 * sin(sa * 12) or 0)), 0, 7) * ang(S.hv and 30 * sin(sa * 14) or 0, 0, u * -8) end end end,
            cal = function() while true do
                S.hv = true; local z = nerde("zar").Position; an.zar = function() return cfn(z.X * max(0, 1 - (sa - S.at) * 1.4), 10 + 20 * min(1, (sa - S.at) * 1.6), z.Z * max(0, 1 - (sa - S.at) * 1.4)) * ang(sa * 430, sa * 290, sa * 360) end; S.at = sa; bekle(1.7 / hiz)
                local n = math.random(6); if n == 6 and math.random() < 0.3 then n = math.random(5) end; S.n = n; local YZ = D.bosYuz[n] * ang(0, 0, 0)
                git("zar", cfn(0, 10.4, 0) * YZ, 0.35); bekle(0.4); S.hv = nil; darbe(0, 0, 16, 16); haber("Zar: " .. n, "Roll: " .. n, "Dado: " .. n, 3); bekle(0.5)
                if n == 1 then for _ = 1, S.faz do local h = hedef(); local x, q = icte(h.X, h.Z, 34); damga(1, x, q, 1.7 / hiz); bekle(0.7 / hiz); S.hv = true; git("zar", cfn(x, 10.4, q) * YZ, 0.9, 24); bekle(0.95); S.hv = nil; darbe(x, q, 15, 16); bekle(0.3) end
                elseif n == 2 then kolCevir(5, 1.3 * hiz)
                elseif n == 3 or n == 4 then local b, l = math.random(0, 7), {}; if n == 4 then l = {b % 2, b % 2 + 2, b % 2 + 4, b % 2 + 6} else l = {b, (b + 1) % 8, (b + 2) % 8, S.faz > 1 and (b + 5) % 8 or nil} end; haber("Titreyen zeminden ka\u{00E7}!", "Leave the shaking floor!", "\u{00A1}Sal del suelo que tiembla!"); dilimDusur(l, 1.7 / hiz, 2.6)
                elseif n == 5 then for j = 1, 2 + S.faz do local h = hedef(); local a = math.random() * 6.28; local s, e = V3(sin(a) * 41, 7, cos(a) * 41), nil; local d = V3(h.X, 7, h.Z) - s; d = V3(d.X, 0, d.Z).Unit; e = s + d * 80; local ex, ez = icte(e.X, e.Z, 41); e = V3(ex, 7, ez); local L = (e - s).Magnitude; local y_ = yaw(d.X, d.Z)
                        local t0, sr = sa, L / (34 + 8 * S.faz); an.para = function() local t = sa - t0 - 0.8 / hiz; local g = max(0, min(1, t / sr)); local p = s + (e - s) * g; if t > 0 then darbe(p.X, p.Z, 5, 14) end return cfn(p.X, p.Y - 1.4 + min(0, (t + 0.3) * 20), p.Z) * ang(0, y_, 0) * ang(max(0, t) * (L / sr) * 10.4, 0, 0) end; bekle(0.8 / hiz + sr + 0.1); gizle("para") end end
                local z1 = nerde("zar").Position; if n == 6 then haber("6 GELD\u{0130}! 2 KAT HASAR, DOKUN!", "IT IS A 6! DOUBLE DAMAGE, TOUCH IT!", "\u{00A1}UN 6! \u{00A1}DA\u{00D1}O DOBLE, T\u{00D3}CALO!", 5) else DOKUN() end
                acik(n == 6 and 7 or 5, function() return z1 end, 16.5, 3, n == 6 and 2 or 1); bekle(0.6 / hiz)
            end end}
        -- ================= 2 YUMURTA + EJDERHA
        local EJ = {"gov", "kuy", "bas", "kan1", "kan2"}
        F[2] = {gir = function() S.kb = {2, 2, 2}; S.ej = nil; for _, a in ipairs(EJ) do gizle(a) end; gizle("ates"); for i = 1, 3 do an["kb" .. i] = function() return cfn(0, 2 + (S.zip or 0), 0) * ang((S.ac and 4 or 1.5) * sin(sa * 5 + (S.ac and sa * 6 or 0)), 0, 3 * sin(sa * 3.1)) end end end,
            cal = function()
                local function top_(n) for j = 1, n do local h = hedef(); local x, z = icte(h.X + rnd(-4, 4), h.Z + rnd(-4, 4), 39); if j == 1 and false then x = 0 end; damga(1, x, z, 1.35 / hiz); local t0 = sa; an.ates = function() local t = (sa - t0) / (1.35 / hiz); return cfn(x, 46 - 44 * t * t, z) * ang(-90, sa * 200, 0) end; bekle(1.35 / hiz); darbe(x, z, 8, 14); gizle("ates"); bekle(0.12) end end
                while S.kb[1] + S.kb[2] + S.kb[3] > 0 do
                    haber("Ate\u{015F} toplar\u{0131} d\u{00FC}\u{015F}\u{00FC}yor!", "Fireballs are falling!", "\u{00A1}Caen bolas de fuego!"); top_(3 + S.faz)
                    haber("Yumurta z\u{0131}pl\u{0131}yor, uzakla\u{015F}!", "The egg jumps, back off!", "\u{00A1}El huevo salta, al\u{00E9}jate!"); for _ = 1, 2 do local t0 = sa; while sa - t0 < 0.9 do S.zip = max(0, 14 * sin((sa - t0) / 0.9 * pi)); bekle(0.02) end; S.zip = 0; darbe(0, 0, 24, 14); bekle(0.5) end
                    haber("\u{00C7}atlaklara dokun!", "Touch the cracks!", "\u{00A1}Toca las grietas!", 5)
                    acik(6.5, function(v) local b, bd = nil, 1e9; for i = 1, 3 do if S.kb[i] > 0 then local a = math.rad((i - 1) * 120 + 60); local p = V3(sin(a) * 13, 0, cos(a) * 13); local d = (p - V3(v.X, 0, v.Z)).Magnitude; if d < bd then b, bd = p, d; S.kbi = i end end end return b end, 7.5, 3, 1.4, function(e, p) local i, bd = 1, 1e9; for j = 1, 3 do if S.kb[j] > 0 then local a = math.rad((j - 1) * 120 + 60); local d = (V3(sin(a) * 13, 0, cos(a) * 13) - p).Magnitude; if d < bd then i, bd = j, d end end end
                        S.kb[i] = S.kb[i] - 1; if S.kb[i] == 0 then local a = math.rad((i - 1) * 120 + 60); local nm = "kb" .. i; git(nm, cfn(sin(a) * 38, 60, cos(a) * 38) * ang(200, 120, 90), 1, 12, function() gizle(nm) end) end end)
                    if S.can < 2 then S.can = 2 end
                end
                haber("YUMURTADAN EJDERHA \u{00C7}IKTI!", "A DRAGON HATCHED!", "\u{00A1}NACI\u{00D3} UN DRAG\u{00D3}N!", 4); S.ad = {"EJDERHA", "THE DRAGON", "EL DRAG\u{00D3}N"}; log("BOSS | ejderha cikti")
                S.ej = {x = 0, z = 0, y = 30, yw = 0, kp = 0, ty = 4, tx = 0, tz = 0, agiz = 0}; local E = S.ej
                local function fr() return cfn(E.x, E.y - 6 + (E.yer and 0 or 1.4 * sin(sa * 2.2)), E.z) * ang(0, math.deg(E.yw), 0) end; E.fr = fr
                for _, a in ipairs(EJ) do local ho = ev(a); an[a] = a == "bas" and function() return fr() * ho * ang(E.kp + 3 * sin(sa * 1.7), E.by or 0, 0) end or a == "kuy" and function() return fr() * ho * ang(6 * sin(sa * 1.3), 18 * sin(sa * 1.9), 0) end or a:sub(1, 3) == "kan" and function() local u = a == "kan1" and 1 or -1; return fr() * ho * ang(0, 0, u * (E.yer and 28 + 4 * sin(sa * 3) or 34 * sin(sa * 6.4))) end or function() return fr() * ho end end
                an.gov0 = nil; S.ejk = function(dt) E.y = E.y + (E.ty - E.y) * min(1, dt * 3); E.x = E.x + (E.tx - E.x) * min(1, dt * 2.4); E.z = E.z + (E.tz - E.z) * min(1, dt * 2.4); E.kp = E.kp + ((E.kt or 8) - E.kp) * min(1, dt * 5); local h = not E.kil and enYakin(E.x, E.z); if h then E.yw = E.yw + wr(math.atan2(h.X - E.x, h.Z - E.z) - E.yw) * min(1, dt * 2.2) end end
                bekle(2)
                while true do
                    local q = math.random(3)
                    if q == 1 then haber("Alev p\u{00FC}sk\u{00FC}rt\u{00FC}yor! Arkas\u{0131}na ge\u{00E7}", "It breathes fire! Get behind it", "\u{00A1}Escupe fuego! Ponte detr\u{00E1}s"); E.kt = 30; bekle(1.2 / hiz); E.kil = true; local yon_, t0 = math.random() < 0.5 and 1 or -1, sa; local sr = 3
                        an.ates = function() local t = (sa - t0) / sr; E.by = yon_ * (-46 + 92 * t); local bc = E.fr() * ev("bas") * ang(E.kp, E.by, 0) * cfn(0, 9, 28); local d = bc.LookVector * -1; local a = math.atan2(d.X, d.Z); for _, e in ipairs(ic) do local x, z = e.v.X - bc.Position.X, e.v.Z - bc.Position.Z; local r = sqrt(x * x + z * z); if r < 32 and abs(wr(math.atan2(x, z) - a)) < 0.26 and e.v.Y < 16 then carp(e, bc.Position.X, bc.Position.Z) end end return bc * ang(4, 0, 0) end
                        bekle(sr); gizle("ates"); E.by = 0; E.kil = nil
                    elseif q == 2 then for _ = 1, S.faz do local h = hedef(); local x, z = icte(h.X, h.Z, 26); E.ty = 26; damga(1, x, z, 1.9 / hiz); E.tx, E.tz = x, z; bekle(1.7 / hiz); E.ty = -1; local t0 = sa; while sa - t0 < 0.45 do E.y = E.y - 1.2; E.y = max(0, E.y); bekle(0.02) end; darbe(x, z, 14, 16); bekle(0.4) end
                    else haber("Ate\u{015F} ya\u{011F}muru!", "Fire rain!", "\u{00A1}Lluvia de fuego!"); E.ty = 16; top_(3 + 2 * S.faz) end
                    E.tx, E.tz = 0, 0; E.ty = 0.3; E.kt = 8; bekle(1); E.kil = true; E.yer = true; E.kt = 58; bekle(0.7); haber("Yoruldu! Kafas\u{0131}na dokun!", "It is tired! Touch its head!", "\u{00A1}Est\u{00E1} cansado! \u{00A1}Toca su cabeza!", 5)
                    local b = E.fr() * ev("bas") * ang(58, 0, 0) * cfn(0, 11, 23); acik(5.5, function() return b.Position end, 12, 4); E.kil = nil; E.yer = nil; E.kt = 8; E.ty = 5; bekle(0.8 / hiz)
                end
            end, kare = function(dt) if S.ejk then S.ejk(dt) end end}
        -- ================= 3 HURDA KRAL
        F[3] = {gir = function() S.yw, S.dn, S.ok, S.pr = 0, 0, {}, {true, true}; S.r = {0, 0}; gizle("var1"); gizle("var2"); for _, e in ipairs(kt.yer) do boyaB(e[3], {255, 60, 40}) end
            local fr = function() return cfn(0, S.ac and -1.5 or 0.4 * sin(sa * 3), 0) * ang(S.ac and 5 * sin(sa * 14) or 0, math.deg(S.yw), 0) end; S.fr = fr
            an.gov = function() return fr() * ev("gov") end; an.bas = function() return fr() * ev("bas") * ang(S.ac and 24 or 0, 14 * sin(sa * 1.3), 0) end
            for i = 1, 2 do an["kol" .. i] = function() return fr() * ev("kol" .. i) * ang(S.r[i] + 4 * sin(sa * 2 + i), 0, 0) end end end,
            kare = function(dt) if S.dn ~= 0 then S.yw = S.yw + S.dn * dt elseif not S.kil and not S.ac then local h = enYakin(0, 0); if h then S.yw = S.yw + wr(math.atan2(h.X, h.Z) - S.yw) * min(1, dt * 1.6) end end; for i = 1, 2 do S.r[i] = S.r[i] + ((S["h" .. i] or 0) - S.r[i]) * min(1, dt * (S["z" .. i] or 6)) end end,
            tik = function(dt) if S.ac or S.cek then return end dolan(dt, 6.6, 0.9, S.ok, function(i, q) boyaB(kt.yer[i][3], {60, 255, 110}); local n = 0; for j = 1, 4 do if S.ok[j] then n = n + 1 end end; haber("M\u{0131}knat\u{0131}s " .. n .. "/4", "Magnet " .. n .. "/4", "Im\u{00E1}n " .. n .. "/4"); if n == 4 then S.cek = true end end) end,
            cal = function() local function cek()
                    S.dn = 0; haber("MIKNATIS \u{00C7}EK\u{0130}YOR!", "THE MAGNET PULLS!", "\u{00A1}EL IM\u{00C1}N TIRA!", 3); bekle(0.8); local i = S.pr[1] and 1 or S.pr[2] and 2 or nil
                    if i then S.pr[i] = nil; local nm = "kol" .. i; git(nm, cfn(i == 1 and 26 or -26, 62, 0) * ang(90, 60, 40), 0.9, 6, function() gizle(nm) end); vur(S.max * 0.2); bekle(0.6) end
                    DOKUN(); acik(6, function() return V3(0, 0, 0) end, 18, i and 3 or 5); S.ok = {}; S.dl = {}; for _, e in ipairs(kt.yer) do boyaB(e[3], {255, 60, 40}) end; S.cek = nil end
                while true do
                    local q = math.random(3); if S.cek then cek() end
                    if q == 1 and (S.pr[1] or S.pr[2]) then for _ = 1, 1 + S.faz do if S.cek then break end local i = S.pr[1] and (not S.pr[2] or math.random() < 0.5) and 1 or 2; local u = i == 1 and 1 or -1; S.kil = true; local h = hedef(); local a = math.atan2(h.X, h.Z) - math.atan2(u * 19, 25); S.ty = a; local t0 = sa; S["h" .. i] = -80; while sa - t0 < 0.7 / hiz do S.yw = S.yw + wr(a - S.yw) * 0.2; bekle(0.03) end; local w = ang(0, math.deg(S.yw), 0) * V3(u * 19, 0, 24); damga(1, w.X, w.Z, 0.95 / hiz); bekle(0.8 / hiz); S["z" .. i] = 20; S["h" .. i] = 17; bekle(0.2); darbe(w.X, w.Z, 10, 16); bekle(0.45); S["z" .. i] = 6; S["h" .. i] = 0; S.kil = nil; bekle(0.3 / hiz) end
                    elseif q == 2 then haber("D\u{00D6}N\u{00DC}YOR! Kenara ya da dibine ka\u{00E7}", "IT SPINS! Run to the edge or stay close", "\u{00A1}GIRA! Corre al borde o p\u{00E9}gate"); S.h1, S.h2 = 14, 14; bekle(1.3 / hiz); S.dn = (math.random() < 0.5 and 1 or -1) * 2.6 * hiz; local t0 = sa; while sa - t0 < 3.4 and not S.cek do for _, e in ipairs(ic) do local r = sqrt(e.v.X ^ 2 + e.v.Z ^ 2); for i, u in ipairs({1, -1}) do if S.pr[i] and r > 23 and r < 37 and abs(wr(math.atan2(e.v.X, e.v.Z) - S.yw - math.atan2(u * 19, 25))) < 0.24 and e.v.Y < 16 then carp(e, 0, 0) end end end bekle(0.04) end; S.dn = 0; S.h1, S.h2 = 0, 0
                    else for r = 1, S.faz do local p = {}; for i = 1, 2 do local h = hedef(); local x, z = icte(h.X + rnd(-9, 9) * (i - 1), h.Z + rnd(-9, 9) * (i - 1), 38); p[i] = {x, z}; damga(i, x, z, 1.3 / hiz); koy("var" .. i, S.fr() * cfn(i == 1 and 8 or -8, 36, -5)); git("var" .. i, cfn(x, 3.4, z) * ang(400, 90, 0), 1.3 / hiz, 16) end; bekle(1.32 / hiz); for i = 1, 2 do darbe(p[i][1], p[i][2], 8.5, 14); gizle("var" .. i) end; bekle(0.3) end end
                    if S.cek then cek() end; bekle(1.2 / hiz)
                end end}
        -- ================= 4 AHTAPOT
        F[4] = {gir = function() S.kl = {}; for i = 1, 6 do local g = i * 60 - 30; S.kl[i] = {g = g, gy = g, t1 = 0, t2 = 40, h1 = 0, hiz = 4, var = true}; local e = S.kl[i]; local p = ev("a" .. i).Position
                an["a" .. i] = function() return cfn(p.X, p.Y - (e.bat or 0), p.Z) * ang(0, e.gy, 0) * ang(e.t1, 0, 0) * ang(0, -e.g, 0) end
                an["b" .. i] = function() local t = cfn(p.X, p.Y - (e.bat or 0), p.Z) * ang(0, e.gy, 0) * ang(e.t1, 0, 0) * V3(0, 21, 2); return cfn(t.X, t.Y, t.Z) * ang(0, e.gy, 0) * ang(e.t2, 0, 0) * ang(0, -e.g, 0) end end
            an.bas = function() local h = enYakin(0, 0); if h then S.by = (S.by or 0) + wr(math.atan2(h.X, h.Z) - (S.by or 0)) * 0.05 end return cfn(0, 12 + (S.ac2 and -4 or 1.2 * sin(sa * 1.6)), 0) * ang(S.ac2 and 16 + 3 * sin(sa * 8) or 3 * sin(sa), math.deg(S.by or 0), 0) end end,
            kare = function(dt) for i, e in ipairs(S.kl) do local g = min(1, dt * e.hiz); local t1, t2, gy, b = e.h1, e.h2, e.hg or e.g, e.var and 0 or 34; if not e.vr then t1 = 7 + 9 * sin(sa * 1.3 + i); t2 = 30 + 34 * sin(sa * 1.1 + i * 1.7) end; e.t1 = e.t1 + (t1 - e.t1) * g; e.t2 = e.t2 + (t2 - e.t2) * g; e.gy = e.gy + math.deg(wr(math.rad(gy - e.gy))) * g; e.bat = (e.bat or 0) + (b - (e.bat or 0)) * min(1, dt * 3) end end,
            cal = function() while true do
                local l = {}; for i, e in ipairs(S.kl) do if e.var then l[#l + 1] = i end end
                if #l == 0 then S.ac2 = true; haber("Kollar\u{0131} bitti! Kafas\u{0131}na dokun!", "No arms left! Touch its head!", "\u{00A1}Sin brazos! \u{00A1}Toca su cabeza!", 6); acik(7, function() return V3(0, 0, 0) end, 18, 5); S.ac2 = nil; haber("Yeni kollar \u{00E7}\u{0131}kard\u{0131}!", "It grew new arms!", "\u{00A1}Le crecieron brazos!"); for _, e in ipairs(S.kl) do e.var = true end; bekle(1.6)
                else local n = min(#l, S.faz == 1 and 1 or 2); local sc = {}
                    for j = 1, n do local h = hedef(); local a = math.deg(math.atan2(h.X, h.Z)) + (j - 1) * rnd(-50, 50); local b, bd = nil, 1e9; for _, i in ipairs(l) do local e = S.kl[i]; local d = abs(math.deg(wr(math.rad(a - e.g)))); if not e.vr and d < bd then b, bd = i, d end end
                        if b then local e = S.kl[b]; local f_ = math.deg(wr(math.rad(a - e.g))); e.vr = true; e.hiz = 7; e.hg = e.g + math.clamp(f_, -34, 34); e.h1, e.h2 = -18, -50; sc[#sc + 1] = e; e.no = b end end
                    for j, e in ipairs(sc) do local p = P.rest[kt.m["a" .. e.no]]; local s, c = sin(math.rad(e.hg)), cos(math.rad(e.hg)); e.px, e.pz, e.s, e.c = p[1], p[3], s, c; if #sc == 1 then damga(1, p[1] + s * 14, p[3] + c * 14, 1.25 / hiz); damga(2, p[1] + s * 28, p[3] + c * 28, 1.25 / hiz) else damga(j, p[1] + s * 22, p[3] + c * 22, 1.25 / hiz) end end
                    bekle(1.2 / hiz); for _, e in ipairs(sc) do e.hiz = 16; e.h1, e.h2 = 74, 9 end; bekle(0.26)
                    local function uz(e, v) local x, z = v.X - e.px, v.Z - e.pz; local b = math.clamp(x * e.s + z * e.c, 4, 46); return V3(e.px + e.s * b, 0, e.pz + e.c * b) end
                    for _, e in ipairs(sc) do for _, q in ipairs(ic) do local p = uz(e, q.v); if (V3(q.v.X, 0, q.v.Z) - p).Magnitude < 5 and q.v.Y < 14 then carp(q, p.X, p.Z) end end end
                    haber("Kola dokun!", "Touch the arm!", "\u{00A1}Toca el brazo!", 3); bekle(0.25)
                    acik(3.4 / hiz, function(v) local b, bd = nil, 1e9; for _, e in ipairs(sc) do if e.var then local p = uz(e, v); local d = (p - V3(v.X, 0, v.Z)).Magnitude; if d < bd then b, bd = p, d end end end return b end, 6.6, #sc, 1.1, function(_, p) for _, e in ipairs(sc) do if e.var and (uz(e, p) - p).Magnitude < 0.6 then e.var = false; break end end end)
                    for _, e in ipairs(sc) do e.vr = nil; e.hg = nil; e.hiz = 4 end; bekle(1.1 / hiz) end
            end end}
        -- ================= 5 BUZ KRALICESI
        F[5] = {gir = function() S.at = {}; S.kc = 2; S.k0 = {}; for i = 1, 3 do gizle("sar" .. i) end; gizle("duv")
            local fr = function() local h = enYakin(0, 0); if h then S.yw = (S.yw or 0) + wr(math.atan2(h.X, h.Z) - (S.yw or 0)) * 0.05 end return cfn(0, S.ac and -1 or 1.5 + 1.5 * sin(sa * 1.4), 0) * ang(S.ac and 18 or 0, math.deg(S.yw or 0), 0) end
            an.gov = function() return fr() * ev("gov") end; for i, u in ipairs({1, -1}) do an["el" .. i] = function() return fr() * ev("el" .. i) * ang(S.buyu and -50 + 8 * sin(sa * 12) or 6 * sin(sa * 1.8 + i), 0, S.buyu and u * 20 or 0) end end
            an.kal = function() return cfn(0, 12, 0) * ang(0, sa * (60 + 50 * S.faz), 0) end end,
            tik = function(dt) for i, e in ipairs(kt.yer) do if sa > (S.k0[i] or -9) then for _, q in ipairs(ic) do if (q.v.X - e[1]) ^ 2 + (q.v.Z - e[2]) ^ 2 < 49 and sa > (S.at[q.q.p] or -9) then S.at[q.q.p] = sa + 14; S.k0[i] = sa + 1.5; haber(q.q.p.Name .. " ALEV ALDI! Kalkana ko\u{015F}", q.q.p.Name .. " HAS FIRE! Run to the shield", "\u{00A1}" .. q.q.p.Name .. " TIENE FUEGO! Corre al escudo", 3) end end end end
                if S.kc > 0 and not S.ac then for _, q in ipairs(ic) do if sa < (S.at[q.q.p] or -9) and q.v.X ^ 2 + q.v.Z ^ 2 < 400 then S.at[q.q.p] = nil; S.kc = S.kc - 1; vur(1, q.q.p); if S.kc <= 0 then S.kir = true; haber("KALKAN ER\u{0130}D\u{0130}!", "THE SHIELD MELTED!", "\u{00A1}EL ESCUDO SE DERRITI\u{00D3}!", 2) else haber("Kalkan \u{00E7}atlad\u{0131}! Bir alev daha", "The shield cracked! One more fire", "\u{00A1}Escudo agrietado! Un fuego m\u{00E1}s", 3) end; break end end end end,
            cal = function() local function kir_() S.kir = nil; git("kal", cfn(0, 60, 0) * ang(0, 300, 0), 0.8, 0, function() gizle("kal") end); bekle(0.7); DOKUN(); acik(6.5, function() return V3(0, 0, 0) end, 15, 5); S.kc = S.faz == 1 and 2 or 3; koy("kal", cfn(0, 60, 0)); git("kal", cfn(0, 12, 0), 0.8, 0, function() an.kal = function() return cfn(0, 12, 0) * ang(0, sa * (60 + 50 * S.faz), 0) end end); bekle(1) end
                while true do local q = math.random(2); if S.kir then kir_() end
                    if q == 1 then S.buyu = true; for _ = 1, 1 + S.faz do local p = {}; for i = 1, 3 do local h = hedef(); local x, z = icte(h.X + (i > 1 and rnd(-16, 16) or 0), h.Z + (i > 1 and rnd(-16, 16) or 0), 38); p[i] = {x, z}; damga(i, x, z, 1.35 / hiz); koy("sar" .. i, cfn(x, 50, z)); local t0 = sa + 0.75 / hiz; an["sar" .. i] = function() local t = max(0, sa - t0); return cfn(x, max(10.5, 50 - 115 * t * t * 1.6), z) * ang(0, i * 40, 0) end end; bekle(1.38 / hiz); for i = 1, 3 do darbe(p[i][1], p[i][2], 7.6, 18) end; bekle(0.5); for i = 1, 3 do gizle("sar" .. i) end; if S.kir then break end end; S.buyu = nil
                    else S.buyu = true; haber("Buz duvar\u{0131}! Bo\u{015F}luktan ge\u{00E7}", "Ice wall! Go through the gap", "\u{00A1}Muro de hielo! Pasa por el hueco"); local a = math.random(0, 3) * 90; local sr = 3.6 / hiz; local ky_ = rnd(-14, 14); local t0 = sa; an.duv = function() local t = sa - t0; local z = -41 + 82 * math.clamp((t - 1.1) / sr, 0, 1); S.dv = t > 1.1 and {a, z, ky_} or nil; return ang(0, a, 0) * cfn(ky_, 4.5 + min(0, (t - 0.9) * 14), z) end; bekle(1.15 + sr); S.dv = nil; gizle("duv"); S.buyu = nil end
                    if S.kir then kir_() end; bekle(1.1 / hiz) end end,
            kare = function() if S.dv then local I = ang(0, -S.dv[1], 0); for _, e in ipairs(ic) do local v = I * e.v; if abs(v.Z - S.dv[2]) < 2.6 and abs(v.X - S.dv[3] + 3.1) > 8.4 and v.Y < 13 then local b = ang(0, S.dv[1], 0) * V3(v.X, 0, v.Z - 6); carp(e, b.X, b.Z, 30) end end end end}
        -- ================= 6 KUM SOLUCANI
        F[6] = {gir = function() S.pt = {}; S.yol = nil; for i = 1, 7 do an["s" .. i] = function() if not S.yol then return UZAK * cfn(0, i * 9, 0) end local c = S.yol(sa - S.yt, i); return c or UZAK * cfn(0, i * 9, 0) end end end,
            cal = function() local function dik(x, z, kal) S.yt = sa; S.yol = function(t, i) local tp = t < 0.45 and -8 + 50 * t / 0.45 or t < 0.45 + kal and 42 + 1.5 * sin(t * 3) or 42 - 60 * (t - 0.45 - kal); local y = tp - (i - 1) * 6.6; if y < -5 then return nil end; local w = max(0, y) * 0.16; return cfn(x + w * sin(sa * 2.2 + i * 0.4), y, z + w * cos(sa * 1.7 + i * 0.4)) * ang(6 * sin(sa * 1.7), sa * 20 + i * 25, 6 * sin(sa * 2.2)) end end
                local function atla(x0, z0, x1, z1, sr) S.yt = sa; local d = V3(x1 - x0, 0, z1 - z0); local a = yaw(d.X, d.Z); S.yol = function(t, i) local u = (t - (i - 1) * 0.12) / sr; if u < 0 or u > 1 then return nil end; local y = 34 * 4 * u * (1 - u) - 4; local eg = math.deg(math.atan2(34 * 4 * (1 - 2 * u), d.Magnitude)); return cfn(x0 + d.X * u, y, z0 + d.Z * u) * ang(0, a, 0) * ang(90 - eg, 0, 0) end end
                while true do local ts = 2.6 / hiz; local h = hedef(); local x, z = icte(h.X, h.Z, 36); local t0 = sa; haber("Alt\u{0131}ndan geliyor! Dinamite g\u{00F6}t\u{00FC}r", "It is below you! Lead it to dynamite", "\u{00A1}Est\u{00E1} debajo! Ll\u{00E9}valo a la dinamita")
                    while sa - t0 < ts do local e = enYakin(x, z); if e then local d = V3(e.X - x, 0, e.Z - z); local m = d.Magnitude; local v = (15 + 3 * S.faz) * 0.05; if m > 0.1 then d = d * (min(v, m) / m); x, z = icte(x + d.X, z + d.Z, 38) end end; damga(1, x, z, 0.2); bekle(0.05) end
                    damga(1, x, z, 0.65 / hiz); bekle(0.6 / hiz); local b; for i, e in ipairs(kt.yer) do if not S.pt[i] and (e[1] - x) ^ 2 + (e[2] - z) ^ 2 < 144 then b = i end end
                    dik(x, z, b and 5.4 or 3.4); bekle(0.2); darbe(x, z, 9, 20)
                    if b then S.pt[b] = true; haber("BUM! D\u{0130}NAM\u{0130}T PATLADI!", "BOOM! THE DYNAMITE WENT OFF!", "\u{00A1}BUM! \u{00A1}EXPLOT\u{00D3} LA DINAMITA!", 3); for j = 0, 9 do boyaB(kt.yer[b][3] - j, {255, 120, 20}) end; vur(2); S.tit = 2.5; task.delay(1, function() if kt.id == 6 then for j = 0, 9 do boyaB(kt.yer[b][3] - j, {40, 36, 40}) end end end); if S.pt[1] and S.pt[2] and S.pt[3] then S.pt = {}; for q = 1, 3 do for j = 0, 9 do boyaB(kt.yer[q][3] - j, {255, 200, 40}) end end end end
                    bekle(0.3); acik(b and 5 or 3, function() return V3(x, 0, z) end, 12.5, b and 3 or 1); S.yt = min(S.yt, sa - (b and 5.85 or 3.85)); bekle(0.8); S.yol = nil
                    if S.faz > 1 then for _ = 1, S.faz - 1 do local h2 = hedef(); local x1, z1 = icte(h2.X, h2.Z, 34); local a = math.atan2(x1, z1) + pi + rnd(-0.6, 0.6); local x0, z0 = sin(a) * 34, cos(a) * 34; haber("Atl\u{0131}yor!", "It leaps!", "\u{00A1}Salta!"); damga(1, x0, z0, 1.1 / hiz); damga(2, x1, z1, 2 / hiz); bekle(1.1 / hiz); atla(x0, z0, x1, z1, 1 / hiz); darbe(x0, z0, 8, 14); bekle(0.95 / hiz); darbe(x1, z1, 9, 14); bekle(1); S.yol = nil end end
                    bekle(0.9 / hiz) end end}
        -- ================= 7 AYNA SOVALYE
        F[7] = {gir = function() S.k = {x = 0, z = -20, yw = 0, hz = 13}; S.i = math.random(4); S.br = 0; S.kd = 0; local E = S.k; local fr = function() return cfn(E.x, (S.ac and -2 or abs(0.8 * sin(sa * 5) * (E.yr or 0))), E.z) * ang(S.ac and 14 or 0, math.deg(E.yw), 0) end; local z0 = ev("gov").Position.Z
            local function ho(a) return cfn(0, 0, -z0) * ev(a) end; an.gov = function() return fr() * ho("gov") end; an.kal = function() return fr() * ho("kal") * ang(0, 0, 3 * sin(sa * 2)) end; an.kil = function() return fr() * ang(0, S.dn or 0, 0) * ho("kil") * ang(S.kd, 0, 0) end
            for i, e in ipairs(kt.yer) do boyaB(e[3], i == S.i and {255, 240, 140} or {110, 110, 124}) end; an.isin = function() local e = kt.yer[S.i]; return cfn(e[1], 24, e[2]) end end,
            kare = function(dt) local E = S.k; if S.ac or E.kil then return end local h = ic[1] and (ic[1].v); if #ic > 1 then h = enYakin(0, 0) and ic[(floor(sa / 8) % #ic) + 1].v end
                if h then local x, z = icte(-h.X, -h.Z, 36); local d = V3(x - E.x, 0, z - E.z); local m = d.Magnitude; E.yr = m > 0.5 and 1 or 0; if m > 0.05 then d = d * (min(E.hz * hiz * dt, m) / m); E.x, E.z = E.x + d.X, E.z + d.Z end; E.yw = E.yw + wr(math.atan2(h.X - E.x, h.Z - E.z) - E.yw) * min(1, dt * 5) end end,
            tik = function(dt) local E, e = S.k, kt.yer[S.i]; if S.ac or S.yak then return end if (E.x - e[1]) ^ 2 + (E.z - e[2]) ^ 2 < 64 then S.br = S.br + dt; G.dl = max(G.dl, S.br / 0.7); if S.br > 0.7 then S.yak = true; S.br = 0; local q; if ic[1] then q = ic[1].q.p end; vur(2, q); haber("I\u{015E}IK YAKTI!", "THE LIGHT BURNS IT!", "\u{00A1}LA LUZ LO QUEMA!", 2) end else S.br = max(0, S.br - dt) end end,
            cal = function() local E = S.k; local function yak() E.kil = true; S.dn = 0; bekle(0.3); DOKUN(); acik(3.6, function() return V3(E.x, 0, E.z) end, 11, 1); local n = S.i; S.i = n % 4 + 1; if math.random() < 0.5 then S.i = S.i % 4 + 1 end; for i, e in ipairs(kt.yer) do boyaB(e[3], i == S.i and {255, 240, 140} or {110, 110, 124}) end; E.kil = nil; S.yak = nil end
                while true do local t0 = sa; while sa - t0 < 3.4 / hiz do if S.yak then yak() end bekle(0.05) end
                    if math.random(2) == 1 then E.kil = true; haber("KILI\u{00C7} D\u{00D6}N\u{00DC}YOR! Uzakla\u{015F}", "SWORD SPIN! Back off", "\u{00A1}GIRO DE ESPADA! Al\u{00E9}jate"); damga(1, E.x, E.z, 0.95 / hiz); S.kd = -30; bekle(0.9 / hiz); S.kd = 12; local t1 = sa; while sa - t1 < 0.8 do S.dn = (sa - t1) / 0.8 * 720; for _, e in ipairs(ic) do local r = sqrt((e.v.X - E.x) ^ 2 + (e.v.Z - E.z) ^ 2); if r < 26 and e.v.Y < 14 then carp(e, E.x, E.z) end end bekle(0.03) end; S.dn = 0; S.kd = 0; E.kil = nil
                    else local h = hedef(); local x, z = icte(h.X, h.Z, 36); E.kil = true; E.yw = math.atan2(x - E.x, z - E.z); haber("SALDIRIYOR! Kenara ka\u{00E7}", "IT CHARGES! Step aside", "\u{00A1}EMBISTE! Ap\u{00E1}rtate"); damga(1, x, z, 1.1 / hiz); S.kd = 14; bekle(0.8 / hiz); local x0, z0, t1 = E.x, E.z, sa; while sa - t1 < 0.45 do local g = (sa - t1) / 0.45; E.x, E.z = x0 + (x - x0) * g, z0 + (z - z0) * g; darbe(E.x, E.z, 7, 14); bekle(0.02) end; S.kd = 0; bekle(0.7 / hiz); E.kil = nil end
                end end}
        -- ================= 8 KUKLA USTASI
        F[8] = {gir = function() S.ok = {}; S.ku = {{x = 14, z = 14, yw = 0}, {x = -14, z = 14, yw = 0}}; for i, e in ipairs(kt.yer) do for j = 1, 1 do boyaB(e[3], {255, 90, 170}) end end
            an.bas = function() return cfn(2 * sin(sa * 0.8), S.dus or 38 + 2 * sin(sa * 1.1), -4 + (S.dus and 4 or 0)) * ang(S.dus and 12 or 6, 8 * sin(sa * 0.7), 4 * sin(sa * 1.3)) end; for i, u in ipairs({1, -1}) do S["e" .. i] = nil; an["el" .. i] = function() return S["e" .. i] or cfn(u * (24 + 2 * sin(sa * 1.2)), 32 + 3 * sin(sa * 2 + i * 2), 4) * ang(12 * sin(sa * 2.4 + i), -u * 10, 0) end
                an["kuk" .. i] = function() local k = S.ku[i]; return cfn(k.x, 5.4 + abs(1.4 * sin(sa * 6 + i)) + (S.dus and -2 or 0), k.z) * ang(S.dus and 60 or 0, math.deg(k.yw), 10 * sin(sa * 6 + i)) end end end,
            kare = function(dt) if S.dus then return end for i, k in ipairs(S.ku) do local h = enYakin(k.x, k.z); if h then local d = V3(h.X - k.x, 0, h.Z - k.z); local m = d.Magnitude; k.yw = math.atan2(d.X, d.Z); if m > 1 and sa > (k.dr or 0) then d = d * (min((7 + 2 * S.faz) * dt, m) / m); k.x, k.z = k.x + d.X, k.z + d.Z end; if m < 4 and sa > (k.dr or 0) then darbe(k.x, k.z, 4.4, 12, 26); k.dr = sa + 2.4 end end end end,
            tik = function(dt) if S.dus or S.bt then return end dolan(dt, 6.4, 0.8, S.ok, function(i, q) boyaB(kt.yer[i][3], {40, 30, 44}); local n = 0; for j = 1, 6 do if S.ok[j] then n = n + 1 end end; vur(0.6, q.q.p); haber("\u{0130}p kesildi " .. n .. "/6", "String cut " .. n .. "/6", "Cuerda cortada " .. n .. "/6"); if n == 6 then S.bt = true end end) end,
            cal = function() local function dus() S.e1, S.e2 = nil, nil; haber("MASKE D\u{00DC}\u{015E}\u{00DC}YOR!", "THE MASK FALLS!", "\u{00A1}CAE LA M\u{00C1}SCARA!", 2); local t0 = sa; while sa - t0 < 0.7 do S.dus = 38 - 23 * ((sa - t0) / 0.7) ^ 2; bekle(0.02) end; S.dus = 15; darbe(0, 0, 13, 14); DOKUN(); acik(7, function() return V3(0, 0, 0) end, 15, 5); t0 = sa; while sa - t0 < 0.8 do S.dus = 15 + 23 * (sa - t0) / 0.8; bekle(0.02) end; S.dus = nil; S.ok = {}; S.dl = {}; S.bt = nil; for _, e in ipairs(kt.yer) do boyaB(e[3], {255, 90, 170}) end; haber("\u{0130}pler yeniden ba\u{011F}land\u{0131}", "The strings are back", "Las cuerdas volvieron") end
                local n = 0; while true do n = n + 1; if S.bt then dus() end
                    if math.random(3) < 3 then for j = 1, S.faz do local i = (n + j) % 2 + 1; local h = hedef(); local x, z = icte(h.X, h.Z, 37); local t0, y = sa, 30; damga(1, x, z, 1.3 / hiz); while sa - t0 < 1.2 / hiz do local g = min(1, (sa - t0) * 2); S["e" .. i] = cfn((i == 1 and 24 or -24) * (1 - g) + x * g, 32 - 8 * g, 4 * (1 - g) + z * g) * ang(0, sa * 30, 0); bekle(0.02) end; t0 = sa; while sa - t0 < 0.16 do S["e" .. i] = cfn(x, 24 - 21 * (sa - t0) / 0.16, z); bekle(0.01) end; S["e" .. i] = cfn(x, 2.6, z); darbe(x, z, 9.5, 14); bekle(0.6); S["e" .. i] = nil; if S.bt then break end end
                    else local i = n % 2 + 1; local a0 = math.random() * 360; local yn_ = math.random() < 0.5 and 1 or -1; haber("El s\u{00FC}p\u{00FC}r\u{00FC}yor! Ortaya ya da kenara ka\u{00E7}", "The hand sweeps! Go to the middle or edge", "\u{00A1}La mano barre! Ve al centro o al borde"); local t0, sr = sa, 2.6 / hiz; local pz = ang(0, a0, 0) * V3(0, 0, 27); damga(1, pz.X, pz.Z, 0.9)
                        while sa - t0 < 0.9 + sr do local t = sa - t0 - 0.9; local a = a0 + yn_ * 300 * max(0, t) / sr; local y = t < 0 and 3 - t * 22 or 3; S["e" .. i] = ang(0, a, 0) * cfn(0, y, 27) * ang(0, yn_ * 90, 0); if t > 0 then local p = ang(0, a, 0) * V3(0, 0, 27); darbe(p.X, p.Z, 7.4, 12) end bekle(0.03) end; S["e" .. i] = nil end
                    if S.bt then dus() end; bekle(1 / hiz) end end}
        -- ================= 9 SAAT DEVI
        F[9] = {gir = function() S.a1, S.a2, S.w1, S.w2 = 0, 180, 34, -22; S.sn, S.is = {}, {}; for _, e in ipairs(kt.yer) do boyaB(e[3], {110, 96, 70}) end
            an.yel = function(dt) S.a1 = S.a1 + S.w1 * hiz * dt; return cfn(0, 1.5, 0) * ang(0, S.a1, 0) end; an.akr = function(dt) S.a2 = S.a2 + S.w2 * hiz * dt; return cfn(0, 1.5, 0) * ang(0, S.a2, 0) end
            an.yuz = function() return cfn(0, 34 + sin(sa * 1.6), -24) * ang(8, 5 * sin(sa * 0.9), (S.tit or 0) * 9 * sin(sa * 40) + 3 * sin(sa)) end; an.sar = function() return cfn(0, 34, -30) * ang(0, 0, 24 * sin(sa * 2)) end end,
            kare = function() cubuk(math.rad(S.a1), 5, 42, 2.4, S.w1); cubuk(math.rad(S.a2) + pi, 5, 34, 2.4, S.w2) end,
            tik = function(dt) for i, e in pairs(S.is) do local v; for _, q in ipairs(ic) do if (q.v.X - kt.yer[i][1]) ^ 2 + (q.v.Z - kt.yer[i][2]) ^ 2 < 33 then v = q end end; if v then e = e + dt; G.dl = max(G.dl, e / 0.8); if e > 0.8 then S.is[i] = nil; boyaB(kt.yer[i][3], {255, 200, 60}); vur(1, v.q.p); haber("D\u{0130}NG! Do\u{011F}ru saat", "DING! Right hour", "\u{00A1}DING! Hora correcta", 2) else S.is[i] = e end else S.is[i] = 0 end end end,
            cal = function() local n = 0; while true do n = n + 1; for _, e in ipairs(kt.yer) do boyaB(e[3], {110, 96, 70}) end
                local k = min(4, max(1, #ic) + S.faz - 1); S.is = {}; for _ = 1, k do local i = math.random(12); S.is[i] = 0 end; for i in pairs(S.is) do boyaB(kt.yer[i][3], {60, 255, 120}) end; haber("Ye\u{015F}il saate ko\u{015F}!", "Run to the green hour!", "\u{00A1}Corre a la hora verde!", 3)
                local t0, sr = sa, 9 + k * 2; while sa - t0 < sr and next(S.is) do S.kal = sr - (sa - t0); bekle(0.1) end; S.kal = nil
                if next(S.is) then S.is = {}; haber("GE\u{00C7} KALDIN! Saat h\u{0131}zland\u{0131}", "TOO LATE! The clock speeds up", "\u{00A1}TARDE! El reloj acelera", 3); for _, e in ipairs(kt.yer) do boyaB(e[3], {255, 50, 40}) end; local a, b = S.w1, S.w2; S.w1, S.w2 = -a * 2, -b * 2; bekle(3.2); S.w1, S.w2 = -a, -b
                else vur(0.6); haber("GONG! Zaman dondu", "GONG! Time froze", "\u{00A1}GONG! El tiempo se par\u{00F3}", 2); local a, b = S.w1, S.w2; S.w1, S.w2 = 0, 0; bekle(1.6); S.w1, S.w2 = math.random() < 0.5 and a or -a, math.random() < 0.5 and b or -b end
                if n % 2 == 0 or S.faz == 3 then haber("SARKA\u{00C7} GEL\u{0130}YOR!", "THE PENDULUM COMES!", "\u{00A1}VIENE EL P\u{00C9}NDULO!"); local a = math.random(0, 5) * 30; damga(1, 0, 0, 1.2); local q = ang(0, a, 0); damga(2, (q * V3(16, 0, 0)).X, (q * V3(16, 0, 0)).Z, 1.2); damga(3, (q * V3(-16, 0, 0)).X, (q * V3(-16, 0, 0)).Z, 1.2); bekle(1.1); local t1 = sa; an.sar = function() local t = sa - t1; local s = 62 * cos(t * 2.2); local c = q * cfn(0, 38, 0) * ang(0, 0, s); local b = c * V3(0, -31, 0); darbe(b.X, b.Z, 7, b.Y + 2 > 14 and 0 or 12); return c end; bekle(5.6 / hiz); an.sar = function() return cfn(0, 34, -30) * ang(0, 0, 24 * sin(sa * 2)) end end
                bekle(0.8 / hiz) end end}
        -- ================= 10 GOLGE KRAL
        F[10] = {gir = function() S.ok = {}; S.yw = 0; gizle("kol"); for i = 1, 3 do gizle("kur" .. i) end; for _, e in ipairs(kt.yer) do boyaB(e[3], {60, 60, 70}) end
            local fr = function() return cfn(0, (S.ac and -2 or 0) + 1.2 * sin(sa * 1.2), 0) * ang(S.ac and 10 or 0, math.deg(S.yw), 2 * sin(sa * 0.9)) end; an.gov = function() return fr() * ev("gov") end; an.kalp = function() if S.kp then return cfn(S.kp.X, 5 + sin(sa * 5), S.kp.Z) * ang(0, sa * 120, 0) end return fr() * ev("kalp") * ang(0, 0, sa * 40) end
            for i, u in ipairs({1, -1}) do S["e" .. i] = nil; an["el" .. i] = function() return S["e" .. i] or fr() * ev("el" .. i) * cfn(0, 3 * sin(sa * 2 + i * 2), 3 * sin(sa * 1.4)) * ang(10 * sin(sa * 3), 0, u * 8) end end end,
            kare = function(dt) local h = enYakin(0, 0); if h and not S.ac then S.yw = S.yw + wr(math.atan2(h.X, h.Z) - S.yw) * min(1, dt * 1.5) end; if S.kol then cubuk(S.kol[1], 5, 39, 2.4, S.kol[2]); cubuk(S.kol[1] + pi, 5, 39, 2.4, S.kol[2]) end end,
            tik = function(dt) if S.ac or S.bt then return end dolan(dt, 7.4, 0.9, S.ok, function(i) boyaB(kt.yer[i][3], {255, 236, 150}); local n = 0; for j = 1, 4 do if S.ok[j] then n = n + 1 end end; haber("Fener " .. n .. "/4", "Lantern " .. n .. "/4", "Farol " .. n .. "/4"); if n == 4 then S.bt = true end end) end,
            cal = function() local function kalp() S.e1, S.e2 = nil, nil; haber("KALB\u{0130} \u{00C7}IKTI! KO\u{015E}!", "ITS HEART IS OUT! RUN!", "\u{00A1}SU CORAZ\u{00D3}N! \u{00A1}CORRE!", 3); local n = 2; for j = 1, n do local a = math.random() * 6.28; S.kp = V3(sin(a) * 27, 0, cos(a) * 27); bekle(0.3); acik(4.4, function() return S.kp end, 8, 3); if S.can <= 0 then break end end; S.kp = nil; S.ok = {}; S.dl = {}; S.bt = nil; for _, e in ipairs(kt.yer) do boyaB(e[3], {60, 60, 70}) end; haber("Karanl\u{0131}k geri d\u{00F6}nd\u{00FC}", "Darkness is back", "Volvi\u{00F3} la oscuridad") end
                local function pence(m) for j = 1, m do local i = j % 2 + 1; local h = hedef(); local x, z = icte(h.X, h.Z, 37); damga(1, x, z, 1.15 / hiz); local t0 = sa; while sa - t0 < 1.05 / hiz do local g = min(1, (sa - t0) * 2); S["e" .. i] = cfn((i == 1 and 24 or -24) * (1 - g) + x * g, 20 + 4 * g, 8 * (1 - g) + z * g) * ang(-20, sa * 60, 0); bekle(0.02) end; t0 = sa; while sa - t0 < 0.15 do S["e" .. i] = cfn(x, 24 - 20.6 * (sa - t0) / 0.15, z); bekle(0.01) end; darbe(x, z, 10, 14); bekle(0.35); S["e" .. i] = nil; if S.bt then break end end end
                local function kure(m) for r = 1, m do for i = 1, 3 do local h = hedef(); local a = math.random() * 6.28; local s = V3(sin(a) * 41, 4, cos(a) * 41); local d = V3(h.X - s.X, 0, h.Z - s.Z).Unit; local ex, ez = icte(s.X + d.X * 80, s.Z + d.Z * 80, 41); local L = (V3(ex, 4, ez) - s).Magnitude; local y_ = yaw(d.X, d.Z); local t0, sr = sa + i * 0.25, L / 36; an["kur" .. i] = function() local t = sa - t0 - 0.8; local g = math.clamp(t / sr, 0, 1); local p = s:Lerp(V3(ex, 4, ez), g); if t > 0 and g < 1 then darbe(p.X, p.Z, 4.6, 12) end return cfn(p.X, 3.8 + min(0, (t + 0.4) * 18), p.Z) * ang(0, y_, 0) * ang(max(0, t) * 700, 0, 0) end end; bekle(0.8 + 0.75 + 80 / 36); for i = 1, 3 do gizle("kur" .. i) end end end
                while true do if S.bt then kalp() end; local q = math.random(S.faz == 1 and 3 or 4)
                    if q == 1 then pence(1 + 2 * S.faz) elseif q == 2 then kolCevir(4, 1.2 * hiz) elseif q == 3 then haber("G\u{00F6}lge k\u{00FC}releri!", "Shadow orbs!", "\u{00A1}Orbes de sombra!"); kure(S.faz) else local b = math.random(0, 1); haber("Titreyen zeminden ka\u{00E7}!", "Leave the shaking floor!", "\u{00A1}Sal del suelo que tiembla!"); dilimDusur({b, b + 2, b + 4, b + 6}, 1.6 / hiz, 2.4) end
                    if S.bt then kalp() end; bekle(0.8 / hiz) end end}
        -- ================= AKIS
        local function evine(q, hepsi) local kk = kt; kt = q; for ad in pairs(q.m) do if ad ~= "kapi" and (hepsi or ad:sub(1, 1) ~= "i" or #ad ~= 2) then an[ad] = nil; koy(ad, ev(ad)) end end; for i = 1, 3 do gizle("i" .. i) end
            for _, a in ipairs(({[1] = {"kol", "para"}, [2] = {"ates", "gov", "bas", "kuy", "kan1", "kan2"}, [3] = {"var1", "var2"}, [5] = {"duv"}, [6] = {"s2", "s3", "s4", "s5", "s6", "s7", "s1"}, [7] = {"isin"}, [10] = {"kol", "kur1", "kur2", "kur3"}})[q.id] or {}) do gizle(a) end; kt = kk end
        local function uyu() if co then co = nil end; an = {}; mk = {}; S = nil; evine(kt); goster(true) end
        local function uyandir() yn, cd = {}, {}; local mx = BCAN[kt.id] * (1 + 0.5 * (min(6, #ic) - 1)); S = {can = mx, max = mx, faz = 1, dl = {}, kisi = #ic, tit = 0}; goster(true); an = {}; F[kt.id].gir(); G.yaz(L3(BAD[kt.id]) .. "!", 4); log(string.format("BOSS | kat %d/%d | %s uyandi | %d kisi, can %.0f", kat, N, BAD[kt.id][1], #ic, mx)); co = coroutine.create(function() bekle(2.4); G.yaz(L3(BIP[kt.id]), 6); bekle(1.6); F[kt.id].cal() end); uyan = 0; bos0 = sa end
        local function havai() for i = 1, 4 do local nm = "fis" .. i; local q = P.cati; local e = ev(nm, q); koy(nm, e, q); task.delay(i * 0.5, function() if not M.end_ and bitti then git(nm, e * cfn(rnd(-16, 16), 90 + i * 9, rnd(-16, 16)) * ang(180, 90, 60), 1.8, 0, function() gizle(nm, q) end, q) end end) end end
        local function oldu()
            local q0 = kt; S.son = sa; mk = {}; for i = 1, 3 do gizle("i" .. i) end; local bn, bv = nil, 0; for n, v in pairs(top) do if v > bv then bn, bv = n, v end end
            log(string.format("BOSS | kat %d | %s yenildi | en cok vuran %s", kat, BAD[kt.id][1], bn or "-")); G.yaz(L3(S.ad or BAD[kt.id]) .. L_(" YEN\u{0130}LD\u{0130}!", " DEFEATED!", " \u{00A1}DERROTADO!") .. (bn and "  (" .. bn .. ")" or ""), 7); top = {}
            co = coroutine.create(function()
                local l = {}; for ad in pairs(kt.m) do if ad ~= "kapi" and not (#ad == 2 and (ad:sub(1, 1) == "i" or ad:sub(1, 1) == "d")) then local c = nerde(ad); if c.Position.Y < 300 then l[#l + 1] = ad; an[ad] = nil; local t0 = sa; an[ad] = function() return c * cfn(sin((sa - t0) * 60) * 0.7, 0, cos((sa - t0) * 47) * 0.7) end end end end
                for i = 0, 7 do if kt.m["d" .. i] then git("d" .. i, cfn(), 0.8) end end; bekle(1.4)
                for _, ad in ipairs(l) do local c = nerde(ad).Position; local d = V3(c.X + rnd(-8, 8), 0, c.Z + rnd(-8, 8)); d = d.Magnitude > 0.5 and d.Unit or V3(1, 0, 0); git(ad, cfn(d.X * 85, c.Y + 30 + rnd(0, 20), d.Z * 85) * ang(rnd(-300, 300), rnd(-300, 300), 90), 1.3, 16, function() gizle(ad, q0) end) end
                bekle(1.5); local e = ev("kapi"); git("kapi", e * cfn(0, 15.4, 0), 1.6); if q0.kup then boyaB(q0.kup, BT[q0.id].n) end; bekle(0.4)
                kat = kat + 1; S = nil; mk = {}; an = {}; hiz = 1; if kat > N then bitti = true; kt = P.cati; G.yaz(L_("KULE TEM\u{0130}ZLEND\u{0130}! Hazine \u{00E7}at\u{0131}da", "TOWER CLEARED! The treasure is on the roof", "\u{00A1}TORRE LIMPIA! El tesoro est\u{00E1} arriba"), 12); log("BOSS | kule bitti") else kt = P.kat[kat]; G.yaz(L_("Yol a\u{00E7}\u{0131}ld\u{0131}! Yukar\u{0131}: ", "The way is open! Next: ", "\u{00A1}Camino abierto! Arriba: ") .. L3(BAD[kt.id]), 7) end
                co = nil end); uyan = 0
        end
        G.bastan = function() bitti = false; an = {}; mk = {}; co = nil; S = nil; top = {}; for i = 1, N do kt = P.kat[i]; evine(kt); koy("kapi", ev("kapi")); goster(true); if kt.kup then boyaB(kt.kup, {60, 60, 70}) end end; kat = 1; kt = P.kat[1]; koy("kapak", ev("kapak", P.cati), P.cati); G.kpk = nil; for i = 1, 4 do koy("fis" .. i, ev("fis" .. i, P.cati), P.cati) end; G.yaz(L_("Kule ba\u{015F}tan!", "Tower restarted!", "\u{00A1}Torre reiniciada!"), 3) end
        G.durum = function() return {kat = kat, id = kt.id, can = S and S.can, max = S and S.max, faz = S and S.faz, S = S, bitti = bitti, ic = #ic, asn = G.ay, co = co ~= nil, yer = kt.yer, y = kt.y, nerde = nerde, vur = vur} end
        -- asansor: durakta bekleyen ya da icinde olan varsa oraya; en ust acik kat
        local ay, ad_, at_ = 0, 0, 0; G.ay = 0
        G.kare = function(now, dt)
            if not G.il then G.il = true; for i = 1, N do evine(P.kat[i]) end end
            if M.pau then return end
            sa = sa + dt; hiz = S and (S.faz == 1 and 1 or S.faz == 2 and 1.22 or 1.45) or 1
            if S then S.tit = max(0, (S.tit or 0) - dt * 2); if S.can <= 0 and not S.son then oldu() end end
            if co and sa >= uyan then local c0 = co; local k, r = coroutine.resume(co); if not k then log("BOSS HATASI: " .. tostring(r)); if co == c0 then co = nil; if S then uyu() end end elseif co == c0 then uyan = type(r) == "number" and r or sa + 0.05 end end
            if S and not S.son then local f = F[kt.id].kare; if f then f(dt) end end
            for ad, f in pairs(an) do local k = kt.m[ad]; if k and G.by[k] then local c = f(dt); if c then if S and S.tit > 0 and not S.son and #ad > 2 then c = cfn(sin(sa * 90) * 0.5 * S.tit, 0, cos(sa * 77) * 0.5 * S.tit) * c end; G.uc[k] = nil; G.by[k].wc = W * cfn(0, kt.y, 0) * c end end end
            if S and not S.son then for i = 1, 3 do local m = mk[i]; if m then if sa > m[3] then mk[i] = nil; gizle("i" .. i) else koy("i" .. i, cfn(m[1], 0.5 + 0.25 * sin(sa * 16), m[2]) * ang(0, sa * 90, 0)) end end end end
            local tq = P.cati; if G.by[tq.m.tac] then G.by[tq.m.tac].wc = W * cfn(0, tq.y + 72 + 2 * sin(sa), 0) * ang(0, sa * 24, 0) end
            local hy = ad_ * P.H; if ay ~= hy then local d = hy - ay; local v = min(46, 8 + abs(d) * 1.4, 8 + (sa - at_) * 26); ay = abs(d) < v * dt and hy or ay + (d > 0 and v or -v) * dt; if ay == hy then at_ = sa end end
            G.ay = ay; G.by[P.asn.k].wc = W * cfn(P.asn.x, P.asn.y + ay, P.asn.z); G.ucKare(dt)
        end
        G.tik = function(now)
            G.boyaGonder(now); local dt = min(0.2, now - (G.tt or now)); G.tt = now; G.dl = 0; if M.pau then return end
            local l, bin, bekl, cat = {}, false, nil, false; local ust = kat - 1
            for _, q in ipairs(M.pp) do local v = G.Wi * q.pos; local y = v.Y - (kt.y or 0)
                if not bitti and v.X * v.X + v.Z * v.Z < 47 * 47 and y > -11 and y < 56 then l[#l + 1] = {q = q, v = V3(v.X, y, v.Z)} end
                if v.X * v.X + v.Z * v.Z < 47 * 47 and v.Y > P.UY - 2 then cat = true end
                if abs(v.X - P.asn.x) < 7 and abs(v.Z - P.asn.z) < 6 and abs(v.Y - P.asn.y - ay - 4) < 6 then bin = true elseif abs(v.X - 24) < 9 and v.Z > 60 and v.Z < 68.5 then local s = floor((v.Y - P.y0 + 6) / P.H); if s >= 0 and s <= ust and abs(v.Y - P.y0 - s * P.H - 3) < 7 then bekl = s end end end
            ic = l
            if ay == ad_ * P.H and sa - at_ > (bin and 1.6 or 0.6) then if bin then local h = ad_ == ust and 0 or ust; if (ad_ ~= ust or sa - at_ > 7) and h ~= ad_ then ad_ = h; at_ = sa end elseif bekl and bekl ~= ad_ then ad_ = bekl; at_ = sa end end
            if bitti then if cat and not G.kpk then G.kpk = true; local e = ev("kapak", P.cati); git("kapak", e * ang(-105, 0, 0), 2, 0, nil, P.cati); G.yaz(L_("HAZ\u{0130}NE SEN\u{0130}N! KULEN\u{0130}N KRALI SENS\u{0130}N", "THE TREASURE IS YOURS! KING OF THE TOWER", "\u{00A1}EL TESORO ES TUYO! REY DE LA TORRE"), 12); G.fz = 0 end; if G.kpk and sa > (G.fz or 0) then G.fz = sa + 5; havai() end; return end
            if S then if #ic > 0 then bos0 = sa; if #ic > S.kisi and not S.son then local e = BCAN[kt.id] * 0.5 * (#ic - S.kisi); S.max = S.max + e; S.can = S.can + e; S.kisi = #ic end elseif not S.son and sa - bos0 > 12 then G.yaz(L_("Boss uyudu, can\u{0131} doldu", "The boss fell asleep and healed", "El jefe se durmi\u{00F3} y se cur\u{00F3}"), 4); log("BOSS | arena bos: uyudu"); uyu() end
            elseif not co then if #ic > 0 then gsay = gsay + dt; if gsay > 0.8 then gsay = 0; uyandir() end else gsay = 0 end end
            if S and not S.son and F[kt.id].tik then F[kt.id].tik(dt) end
        end
        lb, l2, ck = G.pencere("Boss", L_("BA\u{015E}TAN", "RESTART", "DE NUEVO"), function() G.bastan() end)
        G.ciz = function(now)
            lb.Text = bitti and L_("KULE B\u{0130}TT\u{0130}!", "TOWER CLEARED!", "\u{00A1}TORRE COMPLETA!") or L_("KAT ", "FLOOR ", "PISO ") .. kat .. "/" .. N .. "  " .. L3(S and S.ad or BAD[kt.id])
            ck.Size = UDim2.new(bitti and 1 or S and max(0, min(1, S.can / S.max)) or 1, 0, 1, 0); ck.BackgroundColor3 = G.dl > 0 and Color3.fromRGB(90, 220, 255) or Color3.fromRGB(255, 70, 90)
            l2.Text = now < (G.msgT or 0) and G.msg or bitti and L_("\u{00C7}at\u{0131}ya \u{00E7}\u{0131}k, hazineyi a\u{00E7}", "Go to the roof and open the treasure", "Sube al tejado y abre el tesoro") or S and (S.kal and L_("Ye\u{015F}il saate ko\u{015F}: ", "Run to the green hour: ", "Corre a la hora verde: ") .. math.ceil(S.kal) or L3(S.ad and {"Yorulunca kafas\u{0131}na dokun", "Touch its head when it is tired", "Toca su cabeza cuando se canse"} or BIP[kt.id])) or L_("Arenaya gir: ", "Enter the arena: ", "Entra a la arena: ") .. L3(BAD[kt.id])
        end
        return G
    end
end
return true
-- SON Boss
