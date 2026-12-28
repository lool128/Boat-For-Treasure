-- SPRB_Luna surum=3 api=1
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
    -- ===== DEV LUNAPARK =====
    local LH = {tx = {}, F = {}}
    local TN = {{-180, 13, -22}, {-180, 13, 6}, {-180, 13, 34}, {-180, 40, 88}, {-174, 74, 136}, {-140, 84, 176}, {-84, 56, 186}, {-20, 62, 188}, {44, 46, 188}, {104, 38, 184}, {152, 60, 172}, {180, 66, 128}, {184, 30, 74}, {172, 22, 22}, {158, 44, -20}, {180, 48, -72}, {184, 22, -128}, {156, 34, -178}, {96, 64, -188}, {36, 32, -180}, {-24, 50, -188}, {-86, 26, -184}, {-150, 42, -186}, {-184, 34, -142}, {-182, 16, -92}, {-180, 13, -54}}
    local function katm(p0, p1, p2, p3, t) local t2, t3 = t * t, t * t * t; local r = {}; for i = 1, 3 do r[i] = 0.5 * (2 * p1[i] + (p2[i] - p0[i]) * t + (2 * p0[i] - 5 * p1[i] + 4 * p2[i] - p3[i]) * t2 + (3 * p1[i] - p0[i] - 3 * p2[i] + p3[i]) * t3) end return V3(r[1], r[2], r[3]) end
    local function rayKur()   -- raylarin uzunluk tablosu + trenin zaman tablosu
        local n = #TN; local p = {}; for i = 1, n do for q = 0, 23 do p[#p + 1] = katm(TN[(i - 2) % n + 1], TN[i], TN[i % n + 1], TN[(i + 1) % n + 1], q / 24) end end
        local s = {0}; for i = 2, #p + 1 do s[i] = s[i - 1] + (p[(i - 1) % #p + 1] - p[i - 1]).Magnitude end
        local R = {p = p, s = s, L = s[#p + 1], n = #p}
        R.nok = function(u) u = u % R.L; local a, b = 1, #p + 1; while b - a > 1 do local m = floor((a + b) / 2); if s[m] <= u then a = m else b = m end end; local f = (u - s[a]) / max(1e-6, s[b] - s[a]); return p[a] + (p[a % #p + 1] - p[a]) * f end
        R.cf = function(u) local a, b = R.nok(u - 2.5), R.nok(u + 2.5); local d = (b - a).Unit; local e, g = R.nok(u - 12), R.nok(u + 12); local c = R.nok(u); local ic = (e + g) * 0.5 - c; local sag = V3(0, 1, 0):Cross(d); local yat = math.clamp(ic:Dot(sag) * 0.16, -0.5, 0.5); return yon(c, d) * CFrame.Angles(0, 0, -yat) end
        -- hiz: tepeden asagi hizlanir, zincirde yavas; en cok 46
        local t, T = 0, {0}; local ist = 34; R.ist = ist
        for i = 1, floor(R.L) do local y = R.nok(ist + i).Y; local v = min(46, max(17, sqrt(max(0, 2 * 26 * (88 - y))) * 0.72)); if i > 2 and i < 150 then v = min(v, 19) end; if i < 24 then v = min(v, 3 + i * 0.8) end; if R.L - i < 40 then v = min(v, 3 + (R.L - i) * 0.7) end; t = t + 1 / v; T[i + 1] = t end
        R.T = T; R.sure = t; R.dur = 9
        R.yer = function(z) z = z % (R.sure + R.dur); if z < R.dur then return ist, z end; z = z - R.dur; local a, b = 1, #T; while b - a > 1 do local m = floor((a + b) / 2); if T[m] <= z then a = m else b = m end end; return ist + a - 1 + (z - T[a]) / max(1e-6, T[b] - T[a]), z + R.dur end
        return R
    end
    D.uretici.dev_lunapark = function(tohum)
        local K = kit(tohum); local Y, R, f, A, kir, sk, sec, o8, in_ = K.Y, K.R, K.f, K.A, K.kir, K.sk, K.sec, K.o8, K.in_
        local P = {oy = "Luna", rest = {}, m = {}, tohum = tohum, isik = {}}
        local GO_, BY, NV, PE, CY, SA, KR, MO, YE, TU = {240, 190, 64}, {248, 244, 236}, {40, 44, 92}, {255, 96, 170}, {70, 214, 240}, {255, 220, 80}, {228, 50, 66}, {130, 84, 214}, {96, 214, 120}, {255, 150, 50}
        local RNK = {KR, TU, SA, YE, CY, MO, PE}
        local function par(ad, x, y, z, fn, q) local k; in_(CFrame.new(x, y, z), function() k = Y.har(0, 0, 0, {u = 1, r = 3000}); fn(function(px, py, pz, a, b, c, col, r, m, tr) Y.add(px, py, pz, a, b, c, col, r, {k = k, n = m, tr = tr, cc = (tr or q) and 0 or nil}) end) end); P.m[ad] = k; return k end
        local function halka(r, n, w, h, d, col, y, m, fa, cx, cz, atla) for i = 0, n - 1 do if not (atla and atla(i)) then local q = i * 360 / n + (fa or 0); local v = pol(math.rad(q), r, y); Y.add(v.X + (cx or 0), v.Y, v.Z + (cz or 0), w, h, d, type(col[1]) == "table" and col[i % #col + 1] or col, RY(q), {n = m}) end end end
        local function daire(cx, y, cz, r, t, col, m, n) n = n or 4; local h = 2 * r * math.tan(pi / (2 * n)); for i = 0, n - 1 do Y.add(cx, y, cz, 2 * r, t, h, col, RY(i * 180 / n), {n = m}) end end
        local function boru(x, y, z, w, h, col, m) Y.add(x, y, z, w, h, w, col, nil, {n = m}); Y.add(x, y, z, w, h, w, col, RY(45), {n = m}) end
        -- ---- ZEMIN
        for i = 0, 3 do for j = 0, 3 do Y.add(-153 + i * 102, 0, -153 + j * 102, 102, 4, 102, (i + j) % 2 == 0 and {104, 172, 92} or {96, 162, 86}, nil, {n = GR}) end end
        local YOL, YO2 = {226, 206, 178}, {206, 150, 140}
        Y.add(0, 2.05, 116, 34, 0.5, 170, YOL, nil, {n = MA}); for _, u in ipairs({1, -1}) do Y.add(u * 18, 2.2, 116, 2, 0.8, 168, YO2, nil, {n = BR}) end
        daire(0, 2.1, 20, 50, 0.5, YOL, MA, 6); halka(50, 24, 13.4, 0.8, 2, YO2, 2.2, BR, 0, 0, 20)
        for _, e in ipairs({{0, 20, -104, 42, 22}, {0, 20, 104, 46, 22}, {0, 20, 0, -92, 26}, {0, 20, -104, -100, 18}, {0, 20, 108, -100, 18}, {-14, 84, -104, 118, 18}, {14, 84, 104, 118, 18}, {-100, 40, -166, 6, 16}}) do local p, q = V3(e[1], 2, e[2]), V3(e[3], 2, e[4]); kir(p, q, e[5], 0.44 + f() * 0.12, YOL, {n = MA}) end
        for i = 0, 27 do local z = 34 + i * 6; Y.add(0, 2.34, z, i % 2 == 0 and 9 or 5, 0.2, 2.4, RNK[i % 7 + 1], RY(45)) end
        -- cit
        for i = 0, 25 do for s = 0, 3 do in_(RY(s * 90) * CFrame.new(-195 + i * 15.6, 0, 200), function() if not (s == 0 and i > 10 and i < 15) then Y.add(0, 5, 0, 1.4, 7, 1.4, BY); Y.add(0, 9.2, 0, 2, 2, 2, RNK[(i + s) % 7 + 1], RY(45), {n = NE}); Y.add(7.8, 6.6, 0, 15, 0.8, 0.6, PE); Y.add(7.8, 4, 0, 15, 0.8, 0.6, CY) end end) end end
        -- ---- GIRIS KAPISI + YAZI
        for _, u in ipairs({1, -1}) do in_(CFrame.new(u * 34, 2, 198), function() for j = 0, 4 do boru(0, 5 + j * 10, 0, 17 - j * 0.5, 10.2, j % 2 == 0 and PE or BY, j % 2 == 0 and nil or MA) end; boru(0, 52, 0, 20, 3, GO_, GO); for j = 0, 5 do boru(0, 56 + j * 5, 0, 17 - j * 2.9, 5.4, j % 2 == 0 and MO or CY) end; Y.add(0, 90, 0, 1, 12, 1, GO_, nil, {n = GO}); Y.add(u * 4, 93, 0, 8, 5, 0.5, KR); for j = 0, 2 do Y.add(0, 14 + j * 13, 9, 5, 7, 0.8, SA, nil, {n = NE}); Y.add(0, 18 + j * 13, 9, 3.6, 3.6, 0.8, SA, RZ(45), {n = NE}) end end) end
        do Y.add(0, 41, 198, 54, 3, 6, GO_, nil, {n = GO}); Y.add(0, 60, 198, 54, 3, 6, GO_, nil, {n = GO}); Y.add(0, 50.4, 197, 52, 17, 2.4, NV); for q = 0, 12 do Y.add(-24 + q * 4, 62.4, 199, 2, 2, 2, RNK[q % 7 + 1], RZ(45), {n = NE}); Y.add(-24 + q * 4, 38.8, 199, 1.6, 1.6, 1.6, RNK[(q + 3) % 7 + 1], RZ(45), {n = NE}) end
            local H = {L = {{-2, 0, 0, 9}, {0, -4, 4, 1}}, U = {{-2, 0, 0, 9}, {2, 0, 0, 9}, {0, -4, 4, 1}}, N = {{-2, 0, 0, 9}, {2, 0, 0, 9}, {0, 0, 0, 9.4, 25}}, A = {{-1.4, 0, 0, 9, -14}, {1.4, 0, 0, 9, 14}, {0, -1, 3, 1}}, P = {{-2, 0, 0, 9}, {0, 4, 4, 1}, {0, 0.4, 4, 1}, {2, 2.2, 0, 4.6}}, R = {{-2, 0, 0, 9}, {0, 4, 4, 1}, {0, 0.4, 4, 1}, {2, 2.2, 0, 4.6}, {0.8, -2.2, 0, 5.4, 34}}, K = {{-2, 0, 0, 9}, {0.4, 2, 0, 5.6, -38}, {0.4, -2.2, 0, 5.8, 38}}}
            for i, h in ipairs({"L", "U", "N", "A", "P", "A", "R", "K"}) do for _, e in ipairs(H[h]) do local yat = e[3] > 0; Y.add((i - 4.5) * 5.5 + e[1] * 0.92, 50.4 + e[2], 198.8, yat and e[3] or 1.2, yat and 1.2 or e[4], 1.2, RNK[(i - 1) % 7 + 1], RZ(e[5] or 0), {n = NE}) end end end
        -- ---- CESME (ortada)
        in_(CFrame.new(0, 2, 20), function() halka(20, 16, 8.2, 3.4, 3, BY, 1.7, MA); halka(20, 16, 8.6, 0.8, 4, GO_, 3.6, GO); daire(0, 1.4, 0, 19, 1.6, {50, 150, 220}, GL, 4); boru(0, 5, 0, 6, 8, BY, MA); daire(0, 9.6, 0, 10, 1.4, GO_, GO, 4); daire(0, 10.2, 0, 9, 1, {80, 190, 250}, GL, 4); boru(0, 13.4, 0, 3.6, 7, BY, MA); daire(0, 17.4, 0, 5.4, 1.2, GO_, GO, 4); for q = 0, 7 do local a = q * pi / 4; local v = pol(a, 13, 6); Y.add(v.X, v.Y, v.Z, 1, 11, 1, {150, 230, 255}, RY(q * 45) * RX(34), {n = NE, cc = 0}); local w = pol(a + 0.4, 6.6, 15); Y.add(w.X, w.Y, w.Z, 0.8, 7, 0.8, {190, 240, 255}, RY(q * 45 + 23) * RX(28), {n = NE, cc = 0}) end end)
        par("yild", 0, 30, 20, function(a) for q = 0, 4 do a(sin(q * 1.2566) * 3.4, cos(q * 1.2566) * 3.4, 0, 2.6, 8, 1.8, SA, RZ(-q * 72), NE) end; a(0, 0, 0, 5, 5, 2.2, {255, 244, 180}, RZ(45), NE) end)
        -- ---- DONME DOLAP
        do local cx, cy, cz, r = -106, 70, -132, 56; P.dol = {x = cx, y = cy, z = cz, r = r}
            for _, z in ipairs({-13, 13}) do for _, u in ipairs({1, -1}) do kir(V3(cx, cy, cz + z * 0.8), V3(cx + u * 34, 2, cz + z * 1.5), 4, 4, BY, {n = ME}) end; kir(V3(cx - 17, 36, cz + z * 1.15), V3(cx + 17, 36, cz + z * 1.15), 2, 2, PE); boru(cx, 3.4, cz + z * 1.5, 8, 2.4, NV); for q = 0, 1 do Y.add(cx, cy, cz + z * 0.9, 9, 9, 3, GO_, RZ(q * 45), {n = GO}) end end
            par("dolap", cx, cy, cz, function(a) for q = 0, 1 do a(0, 0, 0, 8, 8, 21, NV, RZ(q * 45)) end; for _, z in ipairs({-7, 7}) do for q = 0, 23 do local g = q * 15; local c = RNK[floor(q / 2) % 7 + 1]; local s, k = sin(math.rad(g)), cos(math.rad(g)); a(s * r, k * r, z, 15.2, 1.8, 1.8, c, RZ(-g)); if q % 2 == 0 then a(s * (r + 1.6), k * (r + 1.6), z, 2, 2, 1.4, SA, RZ(-g + 45), NE) end end; for q = 0, 11 do local g = q * 30; a(sin(math.rad(g)) * r / 2, cos(math.rad(g)) * r / 2, z, 1.2, r, 1.2, BY, RZ(-g)); end; for q = 0, 11 do local g = q * 30; a(sin(math.rad(g)) * 27, cos(math.rad(g)) * 27, z, 14.6, 1, 1, CY, RZ(-g), NE) end end
                for q = 0, 11 do local g = math.rad(q * 30); a(sin(g) * r, cos(g) * r, 0, 1.4, 1.4, 15, GO_, nil, GO) end; for _, z in ipairs({-11, 11}) do for q = 0, 4 do a(sin(q * 1.2566) * 6, cos(q * 1.2566) * 6, z, 4, 11, 1, SA, RZ(-q * 72), NE) end end end)
            for i = 1, 12 do local g = math.rad((i - 1) * 30); local c = RNK[(i - 1) % 7 + 1]; par("kab" .. i, cx + sin(g) * r, cy + cos(g) * r, cz, function(a) a(0, -10, 0, 9, 0.8, 10, NV); a(0, -9.05, -2.5, 2, 1.1, 2, {214, 44, 52}, RY(180), "Seat", 1); a(0, -9.05, 2.5, 2, 1.1, 2, {214, 44, 52}, nil, "Seat", 1); for _, u in ipairs({1, -1}) do a(u * 4.2, -8.2, 0, 0.7, 3.4, 10, c); a(0, -8.2, u == 1 and 4.8 or -4.8, u == 1 and 0.01 + 3 or 9, 3.4, 0.7, c); a(u * 4.2, -4.6, -4.6, 0.6, 9, 0.6, BY); a(u * 4.2, -4.6, 4.6, 0.6, 9, 0.6, BY) end; a(0, 0.2, 0, 10, 1, 11, c); a(0, 1.2, 0, 6, 1.2, 7, BY); a(0, 0.6, 0, 2, 2, 2, GO_, RZ(45), GO) end) end
            Y.add(cx, 2.8, cz + 14.4, 26, 1.6, 17, YO2, nil, {n = WO}) end
        -- ---- RAY + TREN
        local RY_ = rayKur(); P.ray = RY_; local nS = math.ceil(RY_.L / 9.6); local ds = RY_.L / nS
        for i = 0, nS - 1 do local C = RY_.cf((i + 0.5) * ds); A(C * CFrame.new(0, -2.2, 0), 1.8, 1.8, ds + 0.9, NV, {n = ME}); for _, u in ipairs({1, -1}) do A(C * CFrame.new(u * 2.6, -0.6, 0), 0.8, 0.8, ds + 0.7, i % 2 == 0 and PE or CY) end; A(C * CFrame.new(0, -1.2, 0), 6.4, 0.5, 1.4, SA); if i % 6 == 0 then A(C * CFrame.new(0, -3.4, 0), 1.6, 1.6, 1.6, RNK[(i // 6) % 7 + 1], {n = NE}) end
            if i % 3 == 1 then local p = C.Position; if p.Y > 9 and not (abs(p.X) < 32 and p.Z > 180) then local h = p.Y - 4.4; Y.add(p.X, 1 + h / 2, p.Z, 2, h, 2, BY, RY(45), {n = ME}); if h > 34 then for _, u in ipairs({1, -1}) do kir(V3(p.X, h * 0.72, p.Z), V3(p.X + u * (abs(p.Z) > 150 and 8 or 3), 2, p.Z + u * (abs(p.Z) > 150 and 3 or 8)), 1.3, 1.3, BY) end end end end end
        for j = 1, 5 do local C = RY_.cf(RY_.ist - (j - 1) * 9.4); local T0 = Y.T; Y.T = C; local k = Y.har(0, 0, 0, {u = 1, r = 3000}); P.m["vag" .. j] = k; local function a(x, y, z, w, h, d, c, r, m) Y.add(x, y, z, w, h, d, c, r, {k = k, n = m}) end; local c = ({KR, TU, SA, YE, CY})[j]
            a(0, 0.5, 0, 7.4, 1, 8.8, NV); for _, u in ipairs({1, -1}) do a(u * 3.6, 2, 0, 0.8, 2.4, 8.6, c); a(u * 3.6, 3.4, 0, 1.1, 0.5, 8.8, GO_, nil, GO); a(u * 3.4, -0.5, 2.6, 1, 1.8, 1.8, {60, 62, 74}, RX(45)); a(u * 3.4, -0.5, -2.6, 1, 1.8, 1.8, {60, 62, 74}, RX(45)) end; a(0, 2.4, -4.2, 6.6, 3, 0.7, c); a(0, 2.4, 4.2, 6.6, 3, 0.7, c); a(0, 1.6, -2.6, 5.8, 1.4, 2.4, BY); a(0, 1.6, 1.6, 5.8, 1.4, 1.4, BY); for _, u in ipairs({1.5, -1.5}) do for _, z in ipairs({-2.6, 1.6}) do Y.add(u, 2.85, z, 2, 1.1, 2, {214, 44, 52}, RY(180), {k = k, n = "Seat", tr = 1, cc = 0}) end end   -- gorunmez koltuk
            if j == 1 then a(0, 2.4, 6.4, 6.6, 4, 4.4, KR); a(0, 2.2, 9.4, 4.8, 3, 3.6, KR); a(0, 4.6, 6.8, 5, 1.8, 2.6, {180, 30, 50}); for _, u in ipairs({1, -1}) do a(u * 1.8, 5.2, 8, 1.3, 1.6, 0.7, {255, 255, 120}, nil, NE); a(u * 2.4, 7, 5.4, 0.9, 4.4, 0.9, GO_, RX(-26) * RZ(-u * 14), GO); a(u * 1.4, 3.6, 11.3, 0.8, 0.7, 0.5, TU, nil, NE); a(u * 1.7, 0.8, 10.6, 0.6, 1.2, 0.6, BY); a(u * 5, 3.8, 5, 3.4, 0.5, 4.4, TU, RZ(u * 28)) end end
            if j == 5 then a(0, 2, -6.4, 2.6, 2.2, 4.4, c); a(0, 3, -9.2, 1.7, 1.5, 3.4, SA); a(0, 4.2, -11, 3.6, 3.6, 0.8, KR, RZ(45)) end; Y.T = T0 end
        -- istasyon
        in_(CFrame.new(-168, 2, 6), function() Y.add(0, 5, 0, 14, 10, 58, YO2, nil, {n = BR}); Y.add(0, 10.3, 0, 14.4, 0.8, 58.4, YOL, nil, {n = MA}); for q = 0, 9 do Y.add(8.2 + q * 1.7, 4.9 - q * 0.5, 0, 1.8, 9.9 - q, 16, q % 2 == 0 and YOL or YO2, nil, {n = MA}) end; for _, z in ipairs({-26, -9, 9, 26}) do boru(5.6, 19, z, 1.8, 17, BY); boru(-24, 13, z, 1.8, 29, BY); end; for q = 0, 5 do Y.add(-9, 28.6, -25 + q * 10, 38, 1.4, 10.2, q % 2 == 0 and KR or BY, RZ(4)) end; for _, u in ipairs({1, -1}) do Y.add(6.4, 12.4, u * 18.6, 0.6, 3.6, 20, PE) end; for q = 0, 6 do Y.add(7, 27, -24 + q * 8, 1.6, 1.6, 1.6, RNK[q + 1], RY(45), {n = NE}) end end)
        -- ---- KORSAN GEMISI (sallanir)
        do local cx, cy, cz = -106, 52, 128; P.gemi = {x = cx, y = cy, z = cz}; local T1, T2 = {150, 92, 52}, {112, 66, 38}
            for _, z in ipairs({-15, 15}) do for _, u in ipairs({1, -1}) do kir(V3(cx, cy, cz + z), V3(cx + u * 24, 2, cz + z), 3.4, 3.4, MO); end; kir(V3(cx - 13, 24, cz + z), V3(cx + 13, 24, cz + z), 1.8, 1.8, GO_, {n = GO}); for q = 0, 1 do Y.add(cx, cy, cz + z, 7, 7, 2.4, GO_, RZ(q * 45), {n = GO}) end end
            par("gemi", cx, cy, cz, function(a) a(0, 0, 0, 2.6, 2.6, 31, NV, RZ(45), ME); for _, u in ipairs({1, -1}) do for _, z in ipairs({-7, 7}) do a(u * 9, -18.4, z, 1.2, 39, 1.2, BY, RZ(u * 27)) end end
                for i = -4, 4 do local e = 8.6 - abs(i) ^ 1.7 * 0.5; local yk = i * i * 0.42; a(i * 5.4, -38 + yk, 0, 5.7, 1.2, e * 2, i % 2 == 0 and T1 or T2, RZ(i * 5), WO); if abs(i) == 2 or abs(i) == 3 then for _, u in ipairs({1.9, -1.9}) do a(i * 5.4, -36.85 + yk, u, 2, 1.1, 2, {214, 44, 52}, RZ(i * 5) * RY(i > 0 and 90 or -90), "Seat", 1) end end; for _, u in ipairs({1, -1}) do a(i * 5.4, -35.6 + yk, u * e, 5.8, 4.4, 0.9, i % 2 == 0 and T2 or T1, RZ(i * 5)); a(i * 5.4, -33 + yk, u * e, 5.9, 0.9, 1.4, GO_, RZ(i * 5), GO) end; a(i * 5, -41 + yk * 1.05, 0, 5.4, 5, e * 1.3, T2, RZ(i * 5)) end
                for _, u in ipairs({1, -1}) do a(u * 26.4, -27, 0, 4, 12, 4, T2, RZ(-u * 20)); a(u * 29.4, -20, 0, 5, 6, 5, u == 1 and GO_ or T1, RZ(-u * 24)) end; a(31.6, -19.4, 0, 4.6, 2.6, 2.8, GO_, RZ(-14), GO); for _, z in ipairs({1.7, -1.7}) do a(30.2, -17.6, z * 1.5, 1.2, 1.2, 0.6, KR, nil, NE) end; a(0, -20, 0, 1.4, 38, 1.4, T2, RY(45)); a(0, -14, 0, 0.7, 13, 15, BY); a(0.5, -14, 0, 0.5, 5, 5, {30, 30, 40}); for _, z in ipairs({1.2, -1.2}) do a(0.9, -13.4, z, 0.4, 1.4, 1.4, KR, nil, NE) end end)
            daire(cx, 2.4, cz, 27, 0.8, {40, 130, 200}, GL, 4); for _, u in ipairs({1, -1}) do Y.add(cx + u * 33, 7, cz, 10, 10, 14, YO2, nil, {n = WO}); for q = 0, 6 do Y.add(cx + u * (38.6 + q * 1.8), 6 - q * 0.7, cz, 1.9, 10.4 - q * 1.4, 12, YOL, nil, {n = WO}) end end end
        -- ---- DUSUS KULESI
        do local cx, cz = 112, -132; P.dus = {x = cx, z = cz}; for q = 0, 7 do for _, u in ipairs({1, -1}) do for _, v in ipairs({1, -1}) do Y.add(cx + u * 4, 9 + q * 16, cz + v * 4, 1.8, 16.4, 1.8, q % 2 == 0 and KR or BY, nil, {n = ME}) end; kir(V3(cx - 4, 2 + q * 16, cz + u * 4), V3(cx + 4, 18 + q * 16, cz + u * 4), 1, 1, SA); kir(V3(cx + u * 4, 18 + q * 16, cz - 4), V3(cx + u * 4, 2 + q * 16, cz + 4), 1, 1, SA) end; Y.add(cx, 10 + q * 16, cz, 2.2, 14, 2.2, RNK[q % 7 + 1], RY(45), {n = NE}) end
            boru(cx, 132, cz, 15, 5, GO_, GO); for j = 0, 3 do boru(cx, 137 + j * 5, cz, 12 - j * 3, 5.4, j % 2 == 0 and MO or PE) end; Y.add(cx, 160, cz, 1.6, 14, 1.6, GO_); for q = 0, 1 do Y.add(cx, 168, cz, 5, 5, 5, KR, RY(q * 45) * RX(45), {n = NE}) end; daire(cx, 2.7, cz, 24, 1.4, NV, nil, 4); halka(23, 16, 9.2, 0.7, 1, CY, 3.4, NE, 0, cx, cz)
            par("dus", cx, 6.4, cz, function(a) for q = 0, 7 do local g = q * 45; local v = pol(math.rad(g), 12, 0); a(v.X, 0, v.Z, 10.4, 1, 9.4, NV, RY(g)); a(v.X, 1.05, v.Z, 2, 1.1, 2, {214, 44, 52}, RY(g + 180), "Seat", 1); local w = pol(math.rad(g), 16.4, 2.2); local dz = q % 2 == 0 and 3.4 or 1.4; a(w.X, 0.4 + dz / 2, w.Z, 13.6, dz, 0.8, RNK[q % 7 + 1], RY(g)); local e = pol(math.rad(g), 7.6, 4); a(e.X, e.Y, e.Z, 6.4, 8, 1, BY, RY(g)); a(w.X, 0.7 + dz, w.Z, 14, 0.7, 1.3, GO_, RY(g), GO); if q % 2 == 0 then a(w.X, 5.6, w.Z, 1.6, 1.6, 1.6, SA, RY(45), NE) end end end) end
        -- ---- ATLI KARINCA
        do local cx, cz = -104, 44; P.atl = {x = cx, z = cz}; daire(cx, 2.8, cz, 31, 1.4, YO2, BR, 4); boru(cx, 14, cz, 6, 24, GO_, GO)
            par("atl", cx, 4.6, cz, function(a) for q = 0, 5 do a(0, 0, 0, 54, 1.2, 14.5, q % 2 == 0 and {250, 214, 226} or {226, 190, 214}, RY(q * 30)) end; for q = 0, 11 do local g = q * 30; local v = pol(math.rad(g), 27, 1.2); a(v.X, 0.4, v.Z, 14.6, 1.8, 1, GO_, RY(g), GO); local p = pol(math.rad(g + 15), 25.5, 12); a(p.X, p.Y, p.Z, 1.1, 23.6, 1.1, BY, RY(g + 15)); a(v.X, 23.4, v.Z, 14.8, 4, 1, q % 2 == 0 and PE or BY, RY(g)); a(v.X * 1.03, 22, v.Z * 1.03, 2.6, 2.6, 0.8, SA, RY(g) * RZ(45), NE); local w = pol(math.rad(g), 14.6, 29); a(w.X, w.Y, w.Z, 13.2 * 0.62, 1, 27, q % 2 == 0 and BY or PE, RY(g) * RX(24)) end; for q = 0, 3 do a(0, 24, 0, 52, 0.9, 21, CY, RY(q * 45)) end; for q = 0, 1 do a(0, 36.4, 0, 6, 4, 6, GO_, RY(q * 45), GO) end; a(0, 41, 0, 3, 6, 3, KR, RY(45), NE); for q = 0, 7 do local g = q * 45; local v = pol(math.rad(g), 5.4, 12); a(v.X, v.Y, v.Z, 4.6, 22, 0.7, q % 2 == 0 and CY or BY, RY(g), q % 2 == 0 and GL or MA) end end)
            for i = 1, 8 do local c = ({BY, {250, 210, 150}, {170, 110, 70}, {90, 90, 110}, PE, CY, BY, SA})[i]; local g = (i - 1) * 45; local v = pol(math.rad(g), 18, 10); par("at" .. i, cx + v.X, v.Y, cz + v.Z, function(a) local T0 = Y.T; Y.T = T0 * RY(g + 90); a(0, 0, 0, 3, 3.4, 8, c); a(0, 3.6, 4.4, 2, 5.4, 2.4, c, RX(24)); a(0, 6.6, 6.4, 1.9, 2.4, 4.4, c, RX(18)); a(0, 4.4, 2.9, 0.9, 6, 1.6, GO_, RX(24)); a(0, 2, -0.4, 3.4, 0.9, 3.4, KR); a(0, 3, -0.4, 2, 1.1, 2, {214, 44, 52}, RY(180), "Seat", 1); a(0, 0.8, -5, 1, 1.2, 4, GO_, RX(-40)); for _, u in ipairs({1, -1}) do a(u * 1, -2.8, 3, 0.9, 4, 1, c, RX(-26)); a(u * 1, -2.8, -3, 0.9, 4, 1, c, RX(24)); a(u * 1, 7.2, 7, 0.3, 0.7, 0.7, {30, 30, 40}); a(u * 0.7, 8.2, 5.2, 0.5, 1.2, 0.5, c) end; a(0, 0, 0, 0.7, 13, 0.7, GO_, nil, GO); Y.T = T0 end) end end
        -- ---- DONEN FINCANLAR
        do local cx, cz = 104, 46; P.fin = {x = cx, z = cz}; daire(cx, 2.8, cz, 31, 1.4, YO2, BR, 4); par("fin", cx, 4.4, cz, function(a) for q = 0, 5 do a(0, 0, 0, 54, 1, 14.5, q % 2 == 0 and {214, 240, 250} or {190, 222, 240}, RY(q * 30)) end; for q = 0, 1 do a(0, 3, 0, 9, 6, 9, BY, RY(q * 45), MA); a(0, 6.4, 0, 11, 1.4, 11, GO_, RY(q * 45), GO); a(0, 11, 0, 8, 8, 8, PE, RY(q * 45)); a(0, 15.6, 0, 9, 1.4, 9, GO_, RY(q * 45), GO) end; a(0, 17.6, 0, 2.4, 3, 2.4, SA, RY(45), NE); a(6.6, 12, 0, 6, 2, 2, PE, RZ(34)); a(-6, 11, 0, 1.6, 6, 1.6, PE); a(-4.6, 13.8, 0, 3.6, 1.4, 1.6, PE); a(-4.6, 8.2, 0, 3.6, 1.4, 1.6, PE) end)
            for i = 1, 6 do local v = pol((i - 1) * pi / 3, 18, 0); local c = RNK[i]; par("fc" .. i, cx + v.X, 5.2, cz + v.Z, function(a) for q = 0, 1 do a(0, 0.2, 0, 11.4, 0.6, 11.4, BY, RY(q * 45), MA) end; a(3.4, 1.05, 0, 2, 1.1, 2, {214, 44, 52}, RY(90), "Seat", 1); a(-3.4, 1.05, 0, 2, 1.1, 2, {214, 44, 52}, RY(-90), "Seat", 1); for q = 0, 7 do if q ~= 0 then local g = q * 45; local w = pol(math.rad(g), 5.2, 2.6); a(w.X, w.Y, w.Z, 4.7, 4.4, 0.9, c, RY(g)); a(w.X * 1.04, 4.9, w.Z * 1.04, 4.9, 0.6, 1.2, BY, RY(g)) end end; for q = 0, 1 do a(0, 2, 0, 2.4, 3.2, 2.4, GO_, RY(q * 45), GO) end; a(-7.2, 2.6, 0, 1, 4, 1.2, c); a(-6.4, 4.2, 0, 2.2, 0.9, 1.2, c); a(-6.4, 1, 0, 2.2, 0.9, 1.2, c) end) end end
        -- ---- ZINCIRLI SALINCAK
        do local cx, cz = 106, 126; P.sal = {x = cx, z = cz}; daire(cx, 2.7, cz, 30, 1.2, YO2, BR, 4); for j = 0, 4 do boru(cx, 8 + j * 9.6, cz, 6 - j * 0.4, 9.8, RNK[(j * 2) % 7 + 1]) end; halka(4.4, 8, 3.4, 3, 1, GO_, 5, GO, 0, cx, cz)
            par("sal", cx, 52, cz, function(a) for q = 0, 5 do a(0, 0, 0, 38, 1.4, 10.2, q % 2 == 0 and MO or PE, RY(q * 30)); end; for q = 0, 1 do a(0, 3, 0, 20, 5, 20, SA, RY(q * 45)); a(0, 7, 0, 11, 4, 11, KR, RY(q * 45)) end; a(0, 12, 0, 1.4, 8, 1.4, GO_, nil, GO); a(0, 16, 0, 3, 3, 3, SA, RY(45) * RX(45), NE); for q = 0, 11 do local v = pol(q * pi / 6, 19, -1); a(v.X, v.Y, v.Z, 10.2, 2.4, 1, q % 2 == 0 and SA or CY, RY(q * 30), q % 2 == 0 and NE or nil) end
                for q = 0, 7 do local g = q * 45; local T0 = Y.T; Y.T = T0 * RY(g) * CFrame.new(0, 0, 17) * RX(-12); for _, u in ipairs({1, -1}) do a(u * 2.6, -20, 0, 0.4, 40, 0.4, BY, nil, ME) end; a(0, -40, 0, 6.4, 0.8, 6, NV); a(0, -39.05, 0.6, 2, 1.1, 2, {214, 44, 52}, nil, "Seat", 1); a(0, -38.4, 2.9, 6.4, 3, 0.6, RNK[q % 7 + 1]); for _, u in ipairs({1, -1}) do a(u * 3, -38.6, 0, 0.6, 2.8, 6, RNK[q % 7 + 1]) end; Y.T = T0 end end) end
        -- ---- SIRK CADIRI
        do local cx, cz = 0, -134; P.cad = {x = cx, z = cz}; daire(cx, 2.6, cz, 42, 1.2, {150, 50, 60}, nil, 6); for q = 0, 23 do if q > 1 and q < 23 then local g = q * 15; local v = pol(math.rad(g), 40, 14); Y.add(v.X + cx, v.Y, v.Z + cz, 10.7, 23, 1, q % 2 == 0 and KR or BY, RY(g), {n = "FabricBlock"}) end end
            for q = 0, 23 do local g = q * 15; local v = pol(math.rad(g), 25, 37); Y.add(v.X + cx, v.Y, v.Z + cz, 7.8, 1, 41, q % 2 == 0 and KR or BY, RY(g) * RX(35), {n = "FabricBlock"}); local w = pol(math.rad(g), 42, 25); Y.add(w.X + cx, w.Y - (q % 2) * 1, w.Z + cz, 11.2, 4.4, 0.8, q % 2 == 0 and SA or MO, RY(g)) end; boru(cx, 49, cz, 13, 5, GO_, GO); boru(cx, 24, cz, 2.4, 44, BY); Y.add(cx, 58, cz, 1.4, 18, 1.4, GO_); Y.add(cx + 6, 64, cz, 11, 6, 0.6, PE)
            for _, u in ipairs({1, -1}) do boru(cx + u * 13, 14, cz + 42, 3, 24, GO_, GO); for q = 0, 1 do Y.add(cx + u * 13, 28, cz + 42, 5, 5, 5, SA, RY(45 * q) * RX(45), {n = NE}) end end; for q = 0, 6 do Y.add(cx - 11 + q * 3.7, 26.4 + sin(q / 6 * pi) * 5, cz + 43, 2.6, 2.6, 1.4, RNK[q + 1], RZ(45), {n = NE}) end end
        -- OYUN 1: KOSTEBEK (cadirin icinde)
        P.kos = {}; do local cx, cz = 0, -138; Y.add(cx, 4.4, cz, 34, 3, 34, {110, 78, 50}, nil, {n = WO}); for q = 0, 1 do Y.add(cx, 3.4 - q * 0.7, cz + 18 + q * 2, 20, 2.4 - q * 0.9, 2.4, YOL, nil, {n = WO}) end; for i = 0, 8 do local x, z = cx - 11 + (i % 3) * 11, cz - 11 + floor(i / 3) * 11; for q = 0, 1 do Y.add(x, 6, z, 6.6, 0.4, 6.6, {50, 36, 26}, RY(q * 45)) end; halka(4, 8, 3.4, 0.9, 1, {86, 160, 80}, 6.2, GR, 22, x, z); P.kos[i + 1] = {x = x, z = z}
                par("kos" .. (i + 1), x, 3, z, function(a) for q = 0, 1 do a(0, 0, 0, 4, 5, 4, {140, 96, 66}, RY(q * 45)); a(0, 2.7, 0, 3, 1, 3, {140, 96, 66}, RY(q * 45)) end; a(0, 0.6, 2.4, 1.4, 1.2, 1, PE, nil, NE); for _, u in ipairs({1, -1}) do a(u * 1, 1.6, 2.1, 0.7, 0.9, 0.5, {20, 20, 26}); a(u * 0.5, -0.5, 2.3, 0.7, 1.1, 0.4, BY); a(u * 2.5, -1, 1, 1.2, 2, 1.4, {255, 190, 170}) end; a(0, 3.8, 0, 3.4, 1, 3.4, SA); a(0, 3.4, 0, 4.6, 0.5, 4.6, SA) end) end
            P.kosi = {}; Y.add(cx, 22, cz - 24, 44, 7, 1, NV); for q = 0, 19 do Y.add(cx - 19.9 + (q % 10) * 4.4, 23.4 - floor(q / 10) * 2.9, cz - 23.2, 3.4, 2, 0.8, {60, 60, 80}, nil, {n = NE}); P.kosi[q + 1] = #Y.b end end
        -- OYUN 2: GUC KULESI
        do local cx, cz = -44, -66; P.guc = {x = cx, z = cz, l = {}}; daire(cx, 2.8, cz, 13, 1.4, YO2, BR, 4); Y.add(cx, 30, cz - 9, 8, 54, 2, NV); for _, u in ipairs({1, -1}) do Y.add(cx + u * 4.6, 30, cz - 9, 1.4, 56, 3, GO_, nil, {n = GO}) end; for q = 1, 12 do Y.add(cx, 5 + q * 4, cz - 7.7, 6, 2.6, 0.8, {60, 60, 80}, nil, {n = NE}); P.guc.l[q] = #Y.b end; for q = 0, 1 do Y.add(cx, 62, cz - 9, 12, 12, 3, SA, RZ(q * 45), {n = GO}) end; Y.add(cx, 62, cz - 7.2, 6, 6, 1.4, KR, RZ(45), {n = NE}); for q = 0, 1 do Y.add(cx, 3.9, cz + 2, 9, 1, 9, KR, RY(q * 45)) end; Y.add(cx, 4.5, cz + 2, 5, 0.5, 5, SA, RY(45), {n = NE}); P.guc.p = #Y.b
            par("puk", cx, 7, cz - 5.8, function(a) a(0, 0, 0, 6.6, 2, 1.6, KR); a(0, 0, 0.7, 3, 3, 1, SA, RZ(45), NE) end) end
        -- OYUN 3: RENK SIRASI
        do local cx, cz = 46, -66; P.ren = {x = cx, z = cz, b = {}}; daire(cx, 2.8, cz, 21, 1.4, NV, nil, 4); for i = 0, 3 do local g = i * 90 + 45; local v = pol(math.rad(g), 12.4, 3.6); local c = ({KR, YE, CY, SA})[i + 1]; Y.add(cx + v.X, v.Y, cz + v.Z, 11.4, 0.7, 11.4, {floor(c[1] * 0.35), floor(c[2] * 0.35), floor(c[3] * 0.35)}, RY(g), {n = NE}); P.ren.b[i + 1] = {i = #Y.b, x = cx + v.X, z = cz + v.Z, c = c} end; for q = 0, 1 do Y.add(cx, 3.8, cz, 8, 1, 8, BY, RY(q * 45), {n = MA}) end; Y.add(cx, 4.5, cz, 4, 0.5, 4, {60, 60, 80}, RY(45), {n = NE}); P.ren.o = #Y.b; P.ren.l = {}; Y.add(cx, 12, cz - 21, 30, 5, 1, NV); for _, u in ipairs({1, -1}) do Y.add(cx + u * 14, 6, cz - 21, 1.6, 9, 1.6, GO_) end; for q = 1, 10 do Y.add(cx + (q - 5.5) * 2.8, 12, cz - 20.3, 2, 3, 0.8, {60, 60, 80}, nil, {n = NE}); P.ren.l[q] = #Y.b end end
        -- ---- havai fisek, balon, ordek
        for i = 1, 5 do local x = -60 + i * 20; par("fis" .. i, x, 6, -92, function(a) a(0, 0, 0, 1.6, 6, 1.6, RNK[i]); a(0, 3.8, 0, 1.2, 2, 1.2, SA, RY(45), NE); a(0, -4, 0, 1, 3, 1, TU, RY(45), NE) end); Y.add(x, 3.4, -92, 4, 3, 4, NV)
            par("pat" .. i, x, 14, -92, function(a) local c, d = RNK[i], RNK[(i + 3) % 7 + 1]; for q = 0, 5 do a(0, 0, 0, 1.6, 44, 1.6, q % 2 == 0 and c or d, RZ(q * 30), NE); a(0, 0, 0, 1.6, 40, 1.6, q % 2 == 0 and d or c, RY(90) * RZ(q * 30 + 15), NE) end; for q = 0, 3 do a(0, 0, 0, 40, 1.6, 1.6, SA, RY(q * 45) * RZ(26), NE) end end, true) end
        for i = 1, 3 do local x, z = ({-150, 58, 150})[i], ({70, 104, 78})[i]; par("bal" .. i, x, 96 + i * 12, z, function(a) local w = {8, 14, 18, 19, 17, 12}; for j = 1, 6 do for q = 0, 1 do a(0, -8 + j * 4.2, 0, w[j], 4.4, w[j], RNK[(j + i * 2) % 7 + 1], RY(q * 45)) end end; for _, u in ipairs({1, -1}) do for _, v in ipairs({1, -1}) do a(u * 2.6, -10.5, v * 2.6, 0.4, 14, 0.4, BY) end end; a(0, -18, 0, 7, 5, 7, {150, 100, 60}, nil, WO); a(0, -15.4, 0, 7.8, 1, 7.8, GO_); a(0, -8.4, 0, 2, 4, 2, TU, RY(45), NE) end) end
        do local cx, cz = 62, 128 - 62; daire(-60, 2.4, 88, 20, 0.8, {60, 160, 220}, GL, 4); halka(20, 12, 11, 1.6, 2, {190, 180, 170}, 2.8, ST, 0, -60, 88); par("ord", -60, 4, 88, function(a) a(0, -1.6, 0, 29, 0.6, 1, {60, 160, 220}); a(0, -1.6, 0, 1, 0.6, 29, {60, 160, 220}); for q = 0, 3 do local v = pol(q * pi / 2, 14, 0); local g = q * 90 + 90; local T0 = Y.T; Y.T = T0 * CFrame.new(v.X, 0, v.Z) * RY(g); a(0, 0, 0, 3.6, 3, 5.4, SA); a(0, 2.05, -0.6, 2, 1.1, 2, {214, 44, 52}, RY(180), "Seat", 1); a(0, 2.8, 2, 2.6, 3, 2.6, SA); a(0, 2.6, 3.8, 1.6, 0.8, 1.6, TU); a(0, 1, -3, 2, 1.6, 1.6, SA, RX(-30)); for _, u in ipairs({1, -1}) do a(u * 1.35, 3.4, 2.6, 0.2, 0.7, 0.7, {20, 20, 26}) end; Y.T = T0 end end) end
        -- ---- bufeler, agaclar, lambalar, banklar, bayraklar
        local function bufe(x, z, yw, c, tip) in_(CFrame.new(x, 2, z) * RY(yw), function() Y.add(0, 3, 0, 15, 6, 9, BY, nil, {n = WO}); Y.add(0, 6.4, 1, 16, 0.8, 11, c); for _, u in ipairs({1, -1}) do Y.add(u * 7, 10, 4.6, 0.8, 8, 0.8, BY); Y.add(u * 7, 10, -4, 0.8, 8, 0.8, BY) end; Y.add(0, 9.6, -4.2, 14, 7, 0.8, c); for q = 0, 5 do Y.add(-7.5 + q * 3, 14.6, 1, 3.05, 0.8, 13.6, q % 2 == 0 and c or BY, RX(14)) end
            if tip == 1 then boru(0, 20.6, 0, 3.4, 6, {230, 170, 100}); for q = 0, 2 do boru((q - 1) * 2.6, 25.6 + (q % 2) * 2.4, 0, 5, 5, ({PE, BY, {150, 96, 60}})[q + 1]) end; Y.add(0, 31.6, 0, 2, 2, 2, KR, RY(45), {n = NE}) elseif tip == 2 then Y.add(0, 20, 0, 9, 10, 7, KR); for q = -1, 1 do Y.add(q * 3, 20, 0, 1.4, 10.2, 7.2, BY) end; for q = 1, 9 do Y.add(f() * 8 - 4, 25.6 + f() * 1.6, f() * 6 - 3, 2.6, 2.6, 2.6, {255, 244, 200}, RY(f() * 90) * RX(f() * 60)) end elseif tip == 3 then for q = 0, 1 do Y.add(0, 21, 0, 15, 4, 5, {220, 150, 80}, RX(q * 45)) end; Y.add(0, 22.6, 0, 17, 2.6, 3, {190, 70, 50}); for q = -3, 3 do Y.add(q * 2, 24, 0, 1.4, 0.7, 1.4, SA, RY(q % 2 == 0 and 40 or -40), {n = NE}) end else for q = 0, 6 do Y.add(sin(q * 2.4) * 3, 21 + q % 3 * 3, cos(q * 2.4) * 3, 4, 5, 4, RNK[q + 1], RY(q * 30)) end; Y.add(0, 17, 0, 0.4, 6, 0.4, BY) end end) end
        bufe(-36, 146, 90, PE, 1); bufe(36, 146, -90, KR, 2); bufe(-36, 100, 90, SA, 3); bufe(36, 100, -90, CY, 4); bufe(-62, -8, 40, TU, 2); bufe(62, -8, -40, MO, 1)
        local function agac(x, z, s, t) in_(CFrame.new(x, 2, z) * RY(f() * 90), function() if t then for j = 0, 3 do Y.add(0, (6 + j * 5) * s, 0, (12 - j * 3) * s, 5.4 * s, (12 - j * 3) * s, sk({52, 130, 84}, 0.2), RY(j * 26), {n = GR}) end; Y.add(0, 2 * s, 0, 2 * s, 5 * s, 2 * s, {110, 74, 46}, nil, {n = WO}); Y.add(0, 25 * s, 0, 2, 2, 2, SA, RY(45) * RX(45), {n = NE}) else Y.add(0, 5 * s, 0, 2.2 * s, 10 * s, 2.2 * s, {110, 74, 46}, nil, {n = WO}); local c = sec({{90, 180, 90}, {240, 150, 190}, {120, 200, 100}}); for j = 0, 3 do Y.add((f() - 0.5) * 6 * s, (12 + j * 2.6) * s, (f() - 0.5) * 6 * s, (9 - j) * s, 6 * s, (9 - j) * s, sk(c, 0.16), RY(f() * 90), {n = GR}) end end end) end
        for i, e in ipairs({{-150, 158}, {-160, 100}, {150, 150}, {158, 96}, {-62, 160}, {62, 160}, {-70, 6}, {72, 8}, {-150, -30}, {146, 18}, {-60, -110}, {62, -112}, {-154, -96}, {150, -96}, {-60, -164}, {60, -166}, {-26, 74}, {28, 72}, {-136, 90}, {144, -164}, {-46, 128}, {60, 38}, {-58, 44}, {60, 132}}) do agac(e[1], e[2], 0.9 + f() * 0.4, i % 2 == 0) end
        local function lamba(x, z, c) Y.add(x, 9, z, 1, 14, 1, NV, nil, {n = ME}); Y.add(x, 2.8, z, 2.6, 1.6, 2.6, GO_, RY(45)); for q = 0, 1 do Y.add(x, 17.4, z, 3, 3, 3, c, RY(q * 45), {n = NE}) end; Y.add(x, 19.4, z, 3.6, 0.8, 3.6, GO_, RY(45)) end
        for i = 0, 5 do for _, u in ipairs({1, -1}) do lamba(u * 21, 74 + i * 22, RNK[(i + (u > 0 and 3 or 0)) % 7 + 1]) end end; for q = 0, 11 do local g = q * 30 + 15; local v = pol(math.rad(g), 46, 0); if not (cos(math.rad(g)) > 0.9) then lamba(v.X, v.Z + 20, RNK[q % 7 + 1]) end end
        for i = 0, 5 do local z0, z1 = 74 + i * 22, 74 + i * 22; for q = 1, 7 do local t = q / 8; Y.add(-21 + 42 * t, 17 - 16 * t * (1 - t), z0, 2, 2.6, 0.5, RNK[(q + i) % 7 + 1], RZ(45)) end; kir(V3(-21, 17.4, z0), V3(0, 13.8, z0), 0.3, 0.3, BY); kir(V3(0, 13.8, z0), V3(21, 17.4, z0), 0.3, 0.3, BY) end
        for q = 0, 7 do local g = q * 45 + 22; local v = pol(math.rad(g), 31, 0); in_(CFrame.new(v.X, 2.4, v.Z + 20) * RY(g), function() Y.add(0, 1.8, 0, 9, 0.7, 3, {170, 110, 66}, nil, {n = WO}); Y.add(0, 3.6, -1.4, 9, 2.4, 0.6, {170, 110, 66}, RX(-12), {n = WO}); for _, u in ipairs({1, -1}) do Y.add(u * 3.6, 0.9, 0, 0.8, 1.8, 2.8, NV) end end) end
        for i = 1, 60 do local x, z = f() * 380 - 190, f() * 380 - 190; local iyi = abs(x) > 26 and (x * x + (z - 20) ^ 2) > 3400; for _, e in ipairs({{-106, -132, 40}, {112, -132, 28}, {-104, 44, 36}, {104, 46, 36}, {-106, 128, 46}, {106, 126, 34}, {0, -134, 46}, {-44, -66, 18}, {46, -66, 26}, {-60, 88, 24}, {-168, 6, 40}}) do if (x - e[1]) ^ 2 + (z - e[2]) ^ 2 < e[3] ^ 2 then iyi = false end end; if iyi then for q = 0, 2 do Y.add(x + f() * 5, 2.8, z + f() * 5, 1.2, 1.8, 1.2, RNK[R.i(1, 7)], RY(f() * 90)) end; Y.add(x + 2.4, 2.2, z + 2.4, 7.4, 0.7, 7.4, {74, 146, 74}, RY(f() * 90), {n = GR}) end end
        for k, h in ipairs(Y.h) do P.rest[k] = h.p end
        P.gir = {0, 4, 232}; Y.add(0, 1, 214, 36, 2.4, 28, YOL, nil, {n = MA}); Y.add(0, 0, 234, 36, 1.6, 12, YO2, nil, {n = MA})
        bagla(Y); K.bol()
        return {blocks = Y.b, har = Y.h, gir = P.gir, oyun = P}
    end
    -- ===== DEV LUNAPARK OYUNU: aletler kendi saatiyle calisir, 3 dokunma oyunu, havai fisek =====
    D.oyunlar.Luna = function(M, P, W, o)
        local G = sahneOyun(M, P, W, o); local sa = 0; local sg, ZM = 0, P.zaman or 1; local RA = rayKur(); local ic, l1, l2, ck = {}, nil, nil, nil; local R0 = {}
        for j = 1, 5 do R0[j] = RA.cf(RA.ist - (j - 1) * 9.4) end
        local cfn, ang = CFrame.new, function(a, b, c) return CFrame.Angles(math.rad(a or 0), math.rad(b or 0), math.rad(c or 0)) end
        local function ev(ad) local p = P.rest[P.m[ad]]; return cfn(p[1], p[2], p[3]) end
        local function koy(ad, cf) local k = P.m[ad]; local it = G.by[k]; if it then G.uc[k] = nil; it.wc = W * cf end end
        local UZAK = cfn(0, 4000 / (P.olcek or 1), 0); local SON = {60, 60, 80}
        local function don(p, a, r) return cfn(p.x + sin(a) * r, 0, p.z + cos(a) * r) end
        local function yumus(t) t = math.clamp(t, 0, 1); return t * t * (3 - 2 * t) end
        -- ---- aletlerin yeri: hepsi sa (saat) ile bulunur
        local W1, dolA = 4.5, 0
        local function dus(t) local z = t % 27; if z < 9 then return 0, 9 - z elseif z < 19 then return 112 * yumus((z - 9) / 10) elseif z < 21.5 then return 112 + 0.4 * sin(z * 30) elseif z < 23.3 then return 112 - 104 * (z - 21.5) / 1.8 else return 8 * (1 - yumus((z - 23.3) / 2)) end end
        local function gemi(t) local z = t % 40; if z < 9 then return 0, 9 - z end; z = z - 9; local g = min(1, z / 9) * min(1, (31 - z) / 7); return 46 * g * sin(z * 1.12) end
        local salA = 0; local function sal(t) local z = t % 36; if z < 9 then return 0, 0, 9 - z end; z = z - 9; return yumus(z / 4) * yumus((27 - z) / 4), min(1, z / 6) * min(1, max(0, (26 - z) / 5)) end
        -- ---- dokunma oyunlari
        local KS = {f = 0, t = 0, sk = {}, yk = {}}; local GC = {}; local RS = {f = 0, l = {}}
        local function boyaL(l, n, c) for i, b in ipairs(l) do if (l["s" .. i] or 0) ~= (i <= n and 1 or 0) then l["s" .. i] = i <= n and 1 or 0; G.boya({b}, i <= n and c or SON) end end end
        local function enCok(t) local b, n = nil, 0; for k, v in pairs(t) do if v > n then b, n = k, v end end return b, n end
        local function yak(x, z, r, y1) for _, e in ipairs(ic) do if (e.v.X - x) ^ 2 + (e.v.Z - z) ^ 2 < r * r and (not y1 or e.v.Y < y1) then return e end end end
        local function kostebek(dt)
            local var = false; for _, e in ipairs(ic) do if abs(e.v.X) < 17 and abs(e.v.Z + 138) < 17 and e.v.Y > 5 and e.v.Y < 20 then var = true end end
            if KS.f == 0 then if var and sg > KS.t then KS = {f = 1, t = sg + 3, sk = {}, yk = {}, n = 0, son = 0}; boyaL(P.kosi, 0, SON); G.yaz(L_("K\u{00D6}STEBEK! \u{00C7}\u{0131}kana dokun, 30 saniye", "WHACK-A-MOLE! Touch the moles, 30 seconds", "\u{00A1}TOPOS! T\u{00F3}calos, 30 segundos"), 3) end
            elseif KS.f == 1 then if sg > KS.t then KS.f = 2; KS.t = sg + 30 end
            else local kal = KS.t - sg
                if kal > 0 and sg > KS.son then KS.son = sg + (kal > 15 and 0.95 or 0.6); local i = math.random(9); if not KS.yk[i] then KS.yk[i] = {sg, kal > 15 and 1.25 or 0.85} end end
                for i, e in pairs(KS.yk) do local h = P.kos[i]; if e[3] then if sg > e[3] then KS.yk[i] = nil end elseif sg - e[1] > e[2] then KS.yk[i] = nil
                    elseif sg - e[1] > 0.12 then local q = yak(h.x, h.z, 3.9, 18); if q then e[3] = sg + 0.25; KS.n = KS.n + 1; KS.sk[q.q.p.Name] = (KS.sk[q.q.p.Name] or 0) + 1; boyaL(P.kosi, KS.n, {90, 255, 120}) end end end
                if kal <= 0 then local b, n = enCok(KS.sk); G.yaz(L_("K\u{00F6}stebek bitti: ", "Moles hit: ", "Topos: ") .. KS.n .. (b and ("  |  " .. b .. " " .. n) or ""), 7); log("LUNA | kostebek " .. KS.n); KS = {f = 0, t = sg + 7, sk = {}, yk = {}} end end
        end
        local function guc()
            local p = P.guc; local e = yak(p.x, p.z + 2, 5.4)
            if GC.uc then if sg > GC.uc + 3.4 then GC.uc = nil; boyaL(p.l, 0, SON); GC.kim = nil end return end
            if e and e.v.Y < 9.4 then if not GC.kim then GC.kim = e.q.p; GC.t = sg; G.yaz(L_("\u{0130}bre tepedeyken Z\u{0130}\u{00C7}LA!", "JUMP when the slider is at the top!", "\u{00A1}SALTA cuando est\u{00E9} arriba!"), 4) end
            elseif e and GC.kim and sg - GC.t > 0.6 then local g = 0.5 - 0.5 * cos((sg - GC.t) * 3.6); local n = max(1, min(12, floor(1 + g * 11.6))); GC.uc = sg; GC.n = n; G.yaz(e.q.p.Name .. ": " .. n .. "/12" .. (n == 12 and L_("  \u{0130}NANILMAZ G\u{00DC}\u{00C7}!", "  INCREDIBLE!", "  \u{00A1}INCRE\u{00CD}BLE!") or n > 7 and L_("  \u{00C7}ok iyi", "  Great", "  Muy bien") or ""), 4); log("LUNA | guc " .. n); boyaL(p.l, n, n == 12 and {255, 220, 60} or n > 7 and {90, 255, 120} or {255, 120, 60}); if n == 12 then G.fz = sa end
            elseif not e then GC.kim = nil end
        end
        local function parla(i, ac) local b = P.ren.b[i]; G.boya({b.i}, b.c, not ac and 0.35 or nil) end
        local function renk()
            local p = P.ren
            if RS.f == 0 then if sg > (RS.t or 0) and yak(p.x, p.z, 4) then RS = {f = 1, l = {math.random(4)}, i = 0, t = sg + 1.4}; boyaL(p.l, 0, SON); G.boya({p.o}, {255, 220, 80}); G.yaz(L_("RENK SIRASI: izle, sonra ayn\u{0131} s\u{0131}rayla bas", "COLOR ORDER: watch, then step in the same order", "ORDEN DE COLORES: mira y repite"), 4) end
            elseif RS.f == 1 then   -- goster
                if sg > RS.t then if RS.ac then parla(RS.ac, false); RS.ac = nil; RS.t = sg + 0.42 elseif RS.i < #RS.l then RS.i = RS.i + 1; RS.ac = RS.l[RS.i]; parla(RS.ac, true); RS.t = sg + 0.75 else RS.f = 2; RS.i = 1; RS.t = sg + 14; RS.us = {}; for _, e in ipairs(ic) do for i, b in ipairs(p.b) do if (e.v.X - b.x) ^ 2 + (e.v.Z - b.z) ^ 2 < 33 then RS.us[e.q.p] = i end end end; G.yaz(L_("S\u{0131}ra sizde!", "Your turn!", "\u{00A1}Te toca!"), 3) end end
            else if RS.ac and sg > RS.at then parla(RS.ac, false); RS.ac = nil end
                for _, e in ipairs(ic) do local u = nil; for i, b in ipairs(p.b) do if (e.v.X - b.x) ^ 2 + (e.v.Z - b.z) ^ 2 < 33 and e.v.Y < 14 then u = i end end
                    if u and RS.us[e.q.p] ~= u and RS.f == 2 then RS.us[e.q.p] = u; if RS.ac then parla(RS.ac, false) end; RS.ac = u; RS.at = sg + 0.5; parla(u, true)
                        if u == RS.l[RS.i] then RS.i = RS.i + 1; RS.t = sg + 14; if RS.i > #RS.l then boyaL(p.l, #RS.l, {90, 255, 120}); if #RS.l >= 10 then G.yaz(L_("10 TUR! HAFIZA USTASI", "10 ROUNDS! MEMORY MASTER", "\u{00A1}10 RONDAS! MAESTRO"), 7); log("LUNA | renk 10"); G.fz = sa; RS.f = 3 else RS.l[#RS.l + 1] = math.random(4); RS.f = 4; RS.t = sg + 1.2 end end
                        else G.yaz(L_("Yanl\u{0131}\u{015F}! Tur: ", "Wrong! Round: ", "\u{00A1}Mal! Ronda: ") .. #RS.l, 5); log("LUNA | renk " .. #RS.l); RS.f = 3 end elseif not u then RS.us[e.q.p] = nil end end
                if RS.f == 2 and sg > RS.t then RS.f = 3 end
                if RS.f == 4 and sg > RS.t then if RS.ac then parla(RS.ac, false); RS.ac = nil end; RS.f = 1; RS.i = 0; RS.t = sg + 0.5 elseif RS.f == 3 then for i = 1, 4 do parla(i, false) end; G.boya({p.o}, SON); RS = {f = 0, l = {}, t = sg + 4} end end
        end
        -- ---- havai fisek
        local function fisek() for i = 1, 5 do task.delay((i - 1) * 0.55, function() if M.end_ then return end local e = ev("fis" .. i).Position; local h = 104 + (i * 37 % 40); local x = e.X + (i - 3) * 16; G.ucur(P.m["fis" .. i], cfn(x, h, e.Z), 1.2, 0, function() koy("fis" .. i, UZAK); local t0 = sa; G["p" .. i] = {t0, x, h, e.Z}; task.delay(1.7, function() G["p" .. i] = nil; koy("pat" .. i, UZAK); koy("fis" .. i, ev("fis" .. i)) end) end) end) end end
        G.bastan = function() KS = {f = 0, t = 0, sk = {}, yk = {}}; GC = {}; if RS.f ~= 0 then for i = 1, 4 do parla(i, false) end end; RS = {f = 0, l = {}, t = 0}; boyaL(P.kosi, 0, SON); boyaL(P.guc.l, 0, SON); boyaL(P.ren.l, 0, SON); sa = 0; sg = 0; salA = 0; G.yaz(L_("Lunapark ba\u{015F}tan!", "Park restarted!", "\u{00A1}Parque reiniciado!"), 3) end
        G.durum = function() return {sa = sa, sg = sg, KS = KS, GC = GC, RS = RS, tren = G.u, ic = #ic, dus = dus(sa), gemi = gemi(sa)} end
        G.kare = function(now, dt)
            if not G.il then G.il = true; for i = 1, 5 do koy("pat" .. i, UZAK) end end
            if M.pau then return end; sa = sa + dt; sg = sg + dt / ZM
            dolA = dolA + W1 * dt; local d = P.dol; koy("dolap", cfn(d.x, d.y, d.z) * ang(0, 0, -dolA)); for i = 1, 12 do local g = math.rad((i - 1) * 30 + dolA); koy("kab" .. i, cfn(d.x + sin(g) * d.r, d.y + cos(g) * d.r, d.z) * ang(0, 0, 2.5 * sin(sa * 1.1 + i))) end
            local g = P.gemi; koy("gemi", cfn(g.x, g.y, g.z) * ang(0, 0, (gemi(sa)))); koy("dus", cfn(P.dus.x, 6.4 + dus(sa), P.dus.z))
            local a = P.atl; local t = sa * 18; koy("atl", cfn(a.x, 4.6, a.z) * ang(0, t, 0)); for i = 1, 8 do koy("at" .. i, don(a, math.rad((i - 1) * 45 + t), 18) * cfn(0, 11 + 1.8 * sin(sa * 2.2 + i * 1.6), 0) * ang(0, t, 0)) end
            local n = P.fin; local q = sa * 22; koy("fin", cfn(n.x, 4.4, n.z) * ang(0, q, 0)); for i = 1, 6 do koy("fc" .. i, don(n, math.rad((i - 1) * 60 + q), 18) * cfn(0, 5.2, 0) * ang(0, -sa * 64 * (i % 2 == 0 and 1 or -1), 0)) end
            local yk, hz = sal(sa); salA = salA + 52 * hz * dt; koy("sal", cfn(P.sal.x, 43 + 14 * yk, P.sal.z) * ang(3 * hz * sin(sa * 0.9), salA, 3 * hz * cos(sa * 0.9)))
            local u = RA.yer(sa); G.u = u; for j = 1, 5 do G.poz(P.m["vag" .. j], RA.cf(u - (j - 1) * 9.4), R0[j]) end
            koy("yild", cfn(0, 30 + sin(sa * 1.5), 20) * ang(0, sa * 50, 0)); koy("ord", cfn(-60, 4 + 0.2 * sin(sa * 2), 88) * ang(0, sa * 14, 0))
            for i = 1, 3 do local e = ev("bal" .. i).Position; koy("bal" .. i, cfn(e.X + 14 * sin(sa * 0.13 + i * 2), e.Y + 5 * sin(sa * 0.4 + i), e.Z + 14 * cos(sa * 0.11 + i)) * ang(0, sa * 6, 0)) end
            for i = 1, 9 do local e = KS.yk[i]; local h = P.kos[i]; local y = -1.4; if e then local z = sg - e[1]; y = e[3] and -1.4 + 7 * max(0, (e[3] - sg) / 0.25) * 0.6 or -1.4 + 9.6 * min(1, z / 0.14) * min(1, max(0, (e[2] - z) / 0.14)) end; koy("kos" .. i, cfn(h.x, 3 + y, h.z) * ang(0, 10 * sin(sg * 6 + i), 0)) end
            local p = P.guc; local y = 0; if GC.uc then local z = sg - GC.uc; y = z < 0.5 and GC.n * 4 * yumus(z / 0.5) or z < 1.4 and GC.n * 4 or GC.n * 4 * (1 - yumus((z - 1.4) / 1.6)) elseif GC.kim then y = 22 * (0.5 - 0.5 * cos((sg - GC.t) * 3.6)) end; koy("puk", cfn(p.x, 7 + y, p.z - 5.8))
            for i = 1, 5 do local e = G["p" .. i]; if e then local z = sa - e[1]; koy("pat" .. i, cfn(e[2], e[3] - z * 4, e[4]) * ang(0, 20 * sin(z * 3), z * 90)) end end
            G.ucKare(dt)
        end
        G.tik = function(now)
            G.boyaGonder(now); local dt = min(0.2, now - (G.tt or now)); G.tt = now; if M.pau then return end
            local l = {}; for _, q in ipairs(M.pp) do local v = G.Wi * q.pos; if abs(v.X) < 220 and abs(v.Z) < 260 and v.Y > -10 and v.Y < 260 then l[#l + 1] = {q = q, v = v} end end; ic = l
            kostebek(dt); guc(); renk(); if #ic > 0 and sa > (G.fz or 6) then G.fz = sa + 16; fisek() end
        end
        l1, l2, ck = G.pencere("Luna", L_("BA\u{015E}TAN", "RESTART", "DE NUEVO"), function() G.bastan() end)
        G.ciz = function(now) local _, k = RA.yer(sa); local tr = (sa % (RA.sure + RA.dur)); local kal = tr < RA.dur and RA.dur - tr or nil; local _, gd = gemi(sa); local _, dd = dus(sa)
            l1.Text = KS.f == 2 and L_("K\u{00F6}stebek ", "Moles ", "Topos ") .. KS.n .. "  |  " .. math.ceil(KS.t - sg) .. L_(" sn", " s", " s") or RS.f ~= 0 and L_("Renk s\u{0131}ras\u{0131}, tur ", "Color order, round ", "Colores, ronda ") .. #RS.l or L_("DEV LUNAPARK", "GIANT AMUSEMENT PARK", "PARQUE GIGANTE")
            ck.Size = UDim2.new(KS.f == 2 and max(0, (KS.t - sg) / 30) or RS.f ~= 0 and #RS.l / 10 or kal and kal / RA.dur or 0, 0, 1, 0)
            l2.Text = now < (G.msgT or 0) and G.msg or kal and L_("Tren istasyonda, bin! ", "The train is boarding! ", "\u{00A1}Sube al tren! ") .. math.ceil(kal / ZM) or gd and L_("Korsan gemisi bekliyor ", "The pirate ship is boarding ", "El barco pirata espera ") .. math.ceil(gd / ZM) or dd and L_("D\u{00FC}\u{015F}\u{00FC}\u{015F} kulesi bekliyor ", "The drop tower is boarding ", "La torre espera ") .. math.ceil(dd / ZM) or L_("Oyunlar: k\u{00F6}stebek (\u{00E7}ad\u{0131}r), g\u{00FC}\u{00E7} kulesi, renk s\u{0131}ras\u{0131}", "Games: moles (tent), power tower, color order", "Juegos: topos (carpa), torre de fuerza, colores") end
        return G
    end
    -- ===== BOYLAR: ayni sahne k kat. Oyun kodu kendi olcusunde calisir; cevirme yalniz burada =====
    do
        local HB = {_k = 0.65, _d = 1.6}
        local function buyut(r, k, z)
            if k < 1 then   -- kucuk boy: goze gorunmeyecek kadar kucuk kalan sabit susler konmaz (blok numaralari P.esle ile cevrilir)
                local l, m = {}, {}; for i, b in ipairs(r.blocks) do if b.k or math.max(b.s[1], b.s[2], b.s[3]) * k > (b.n == "NeonBlock" and 1.6 or 2.5) then l[#l + 1] = b; m[i] = #l end end
                r.blocks = l; r.oyun.esle = m
            end
            for _, b in ipairs(r.blocks) do local c = b.lcf; c[1], c[2], c[3] = c[1] * k, c[2] * k, c[3] * k; if b.n == "Seat" then c[2] = c[2] + 0.55 * (1 - k) else for i = 1, 3 do b.s[i] = math.max(0.1, b.s[i] * k) end end end
            local n0 = #r.blocks; for i = 1, n0 do local b = r.blocks[i]; if not b.k then local j = b.s[1] >= b.s[2] and (b.s[1] >= b.s[3] and 1 or 3) or (b.s[2] >= b.s[3] and 2 or 3)
                if b.s[j] > 150 then local n = math.ceil(b.s[j] / 110); local L = b.s[j] / n; local cf = CFrame.new(unpack(b.lcf)); local s0 = b.s
                    for q = 0, n - 1 do local o = (q - (n - 1) / 2) * L; local c = cf * CFrame.new(j == 1 and o or 0, j == 2 and o or 0, j == 3 and o or 0); local s = {s0[1], s0[2], s0[3]}; s[j] = L
                        if q == 0 then b.s = s; b.lcf = {c:GetComponents()} else r.blocks[#r.blocks + 1] = {n = b.n, s = s, c = b.c, cc = b.cc, tr = b.tr, lcf = {c:GetComponents()}} end end end end end
            local function car(l, a, e) if l then for i = a, e do if l[i] then l[i] = l[i] * k end end end end
            for _, h in ipairs(r.har) do h.p = {h.p[1] * k, h.p[2] * k, h.p[3] * k}; h.S = (h.S or 1) * k; car(h.e, 1, 3); car(h.v, 2, 7); car(h.z, 1, 6); if h.r then h.r = h.r * k end; if h.w then h.w = h.w * z end
                if h.k then for _, q in ipairs(h.k) do q[1] = q[1] / z; car(q, 2, 4) end end end
            if r.gir then r.gir = {r.gir[1] * k, r.gir[2] * k, r.gir[3] * k} end
            r.oyun.olcek, r.oyun.zaman = k, z
            return r
        end
        for _, ad in ipairs({"dev_lunapark"}) do local f = D.uretici[ad]; for son, k in pairs(HB) do D.uretici[ad .. son] = function(t, o) return buyut(f(t, o), k, k > 1 and 1 / k or 1) end end end
        local oy = D.oyunlar.Luna
        D.oyunlar.Luna = function(M, P, W, o)
            local k = P.olcek; if not k or k == 1 then return oy(M, P, W, o) end
            local Wi = W:Inverse(); local function cev(c, q) local L = Wi * c; return W * (CFrame.new(L.Position * q) * L.Rotation) end
            local its = {}; for i, it in ipairs(M.its) do its[i] = setmetatable({}, {__index = function(_, a) local v = it[a]; if v and (a == "wc" or a == "A") then return cev(v, 1 / k) end return v end, __newindex = function(_, a, v) if v and a == "wc" then v = cev(v, k) end it[a] = v end}) end
            -- oyuncu: ayaginin bastigi yer olceklenir, boyu ayni kalir
            local function yer(p) local l = Wi * p; return W * Vector3.new(l.X / k, (l.Y - 3) / k + 3, l.Z / k) end
            local M2 = setmetatable({}, {__index = function(_, a) if a == "its" then return its elseif a == "pp" then local l = {}; for i, q in ipairs(M.pp or {}) do l[i] = setmetatable({pos = yer(q.pos)}, {__index = q}) end return l end return M[a] end, __newindex = function(_, a, v) M[a] = v end})
            local o2 = o; if P.esle and o.c then local c0 = o.c; o2 = setmetatable({c = setmetatable({}, {__index = function(_, b) local q = P.esle[b]; return q and c0[q] end})}, {__index = o}) end
            local G = oy(M2, P, W, o2); local kare, z = G.kare, P.zaman or 1; G.kare = function(now, dt) return kare(now, dt * z) end
            return G
        end
    end
end
return true
-- SON Luna
