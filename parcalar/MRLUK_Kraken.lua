-- MRLUK_Kraken surum=2 api=1
-- Placer bunu kendisi indirir ve calistirir; tek basina calismaz
local A = ...
if type(A) ~= "table" or A.api ~= 1 then return end
local GENV, LP, gui, log, notify, corner = A.GENV, A.LP, A.gui, A.log, A.notify, A.corner
local D, L_ = A.X.D, A.X.L
local R_ = D.arac
if not R_ then error("MRLUK_Labirent eski: yenisi gerekli") end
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
            local w = Instance.new("Frame", gui); w.Name = "MRLUK_" .. ad; w.Size = UDim2.new(0, 340, 0, 60); w.Position = UDim2.new(0.5, -170, 0, 8); w.BackgroundColor3 = Color3.fromRGB(20, 20, 32); w.BackgroundTransparency = 0.1; w.BorderSizePixel = 0; w.Active = true; corner(w, UDim.new(0, 10))
            local function yz(y, sz, c) local t = Instance.new("TextLabel", w); t.BackgroundTransparency = 1; t.Position = UDim2.new(0, 10, 0, y); t.Size = UDim2.new(1, -96, 0, 19); t.Font = Enum.Font.GothamBold; t.TextSize = sz; t.TextColor3 = c; t.TextXAlignment = Enum.TextXAlignment.Left; t.TextTruncate = Enum.TextTruncate.AtEnd; t.Text = "" return t end
            local a, b = yz(5, 14, Color3.new(1, 1, 1)), yz(25, 11, Color3.fromRGB(255, 214, 140))
            local ck = Instance.new("Frame", w); ck.Position = UDim2.new(0, 10, 0, 49); ck.Size = UDim2.new(1, -20, 0, 6); ck.BackgroundColor3 = Color3.fromRGB(50, 46, 64); ck.BorderSizePixel = 0; corner(ck, UDim.new(0, 3)); local cf = Instance.new("Frame", ck); cf.Size = UDim2.new(1, 0, 1, 0); cf.BackgroundColor3 = Color3.fromRGB(230, 70, 80); cf.BorderSizePixel = 0; corner(cf, UDim.new(0, 3))
            local x = Instance.new("TextButton", w); x.Size = UDim2.new(0, 74, 0, 30); x.Position = UDim2.new(1, -82, 0, 10); x.BackgroundColor3 = Color3.fromRGB(96, 66, 150); x.BorderSizePixel = 0; x.Font = Enum.Font.GothamBold; x.TextSize = 11; x.TextColor3 = Color3.new(1, 1, 1); x.Text = dugme; corner(x, UDim.new(0, 6)); x.MouseButton1Click:Connect(bas)
            pcall(GENV.MRLUK_DRAG, w, ad:lower()); G.son = function() pcall(function() w:Destroy() end) end
            return a, b, cf
        end
        return G
    end
    -- ===== FIRTINA =====
    local BO = {{20, 0, 0, 0}, {0, 0}}
    -- kol duruslari: yatis (derece, sudan yukari), sonra 5 eklem
    local POZ = {
        dik = {64, 10, 12, 4, -26, -48}, ice = {58, 12, 16, 20, 28, 40}, yat = {16, -3, -10, -6, 12, 34}, kanca = {70, 4, -8, -30, -46, -58}, tut = {60, -6, -14, 30, 62, 70},
        kalk = {84, 14, 12, 8, 4, 0}, vur = {22, -11, -8, -4, 0, 4},
    }
    local BOY, KAL = {40, 37, 34, 30, 26, 22}, {10.6, 8.8, 7, 5.3, 3.8, 2.5}
    local function zincir(p, yaw, ps, sal, t, fz, ek)   -- 6 parcanin cercevesi
        local r, C = {}, CFrame.new(p.X, p.Y, p.Z) * RY(math.deg(yaw))
        for j = 1, 6 do
            C = C * CFrame.Angles(-math.rad(ps[j] + sal * (0.4 + j * 0.42) * sin(t * 0.9 + fz - j * 0.75)), math.rad(sal * (j > 1 and 0.6 + j * 0.3 or 0.5) * cos(t * 0.63 + fz * 1.7 - j * 0.6)), 0)
            r[j] = C; C = C * CFrame.new(0, 0, BOY[j])
        end
        return r
    end
    D.uretici.kraken = function(tohum)
        local K = kit(tohum); local Y, R, f, A, kir, dal, sk, sec, o8, in_, kaya = K.Y, K.R, K.f, K.A, K.kir, K.dal, K.sk, K.sec, K.o8, K.in_, K.kaya
        local P = {oy = "Kraken", rest = {}, kol = {}, top = {}, yil = {}, tohum = tohum}
        local function dalga(x, z) local r = sqrt(x * x + z * z); local g = min(1, abs(sqrt(x * x + (z - 205) ^ 2)) / 90) * 0.75 + 0.25; return ((sin(x * 0.031 + z * 0.012) * 7 + sin(z * 0.043 - x * 0.021 + 1.7) * 6 + sin((x + z) * 0.071) * 2.6) * g - 9 * exp(-((r - 78) / 34) ^ 2)) * (r > 40 and 1 or 0.4) end
        -- ---- deniz: egik yuzler + kopuk
        local DN = {{16, 74, 92}, {20, 92, 108}, {28, 112, 124}, {42, 138, 146}, {70, 168, 170}}
        local RD, kr = 330, 25
        for i = -14, 14 do for j = -14, 14 do local x, z = i * kr + (j % 2) * kr * 0.5, j * kr * 0.92; local r = sqrt(x * x + z * z); if r < RD then
            x = x + (f() - 0.5) * 6; z = z + (f() - 0.5) * 6; local h = dalga(x, z); local gx, gz = (dalga(x + 4, z) - dalga(x - 4, z)) / 8, (dalga(x, z + 4) - dalga(x, z - 4)) / 8; local n = V3(-gx, 1, -gz).Unit
            local c = DN[max(1, min(5, floor(3 + h / 5 + f() * 1.1)))]
            for q = 0, 1 do A(yon(V3(x, h - 1.6 - q * 0.35, z), V3(cos(f() * 6), 0, sin(f() * 6)):Cross(n), n) * RY(q * 38 + f() * 30), kr * (1.22 + f() * 0.2), 3, kr * (1.1 + f() * 0.25), sk(ton(c, q == 0 and 1 or 0.86), 0.12), {n = (i + j) % 3 == 0 and GL or (i * j) % 4 == 1 and PL or nil}) end
            if h > 5 or r > RD - 26 then for _ = 1, 2 do local a = f() * 6.28; A(yon(V3(x + cos(a) * 8, h + 0.4, z + sin(a) * 8), V3(gz, 0, -gx + 0.01):Cross(n), n) * RY(f() * 40 - 20), 9 + f() * 8, 0.6, 1.6 + f() * 2.2, {226, 242, 246}, {n = PL}) end end
            if r > RD - 26 then Y.add(x * 1.02, h - 13, z * 1.02, kr, 24, kr * 0.8, sk({22, 84, 104}, 0.2), RY(math.deg(math.atan2(x, z)))) end
        end end end
        for i = 0, 40 do local a, r = i * 0.52, 58 + i * 0.95; local h = dalga(sin(a) * r, cos(a) * r); A(CFrame.new(sin(a) * r, h + 1.1, cos(a) * r) * RY(math.deg(a) + 90 - 8), 2.6 + i % 3, 0.7, 16, {214, 236, 242}, {n = i % 2 == 0 and IC or PL}) end   -- girdap
        -- ---- gokyuzu: bulut tavani, ay, yagmur
        for i = 1, 230 do local a, r = i * 2.39996, sqrt(i / 230) * 325; if not (cos(a) < -0.72 and r > 215) then local w = 44 + f() * 40; Y.add(sin(a) * r, 300 + f() * 26 - r * 0.07, cos(a) * r, w, 8 + f() * 12, w * (0.6 + f() * 0.5), sk(i % 5 == 0 and {66, 70, 92} or {38, 41, 56}, 0.3), RY(f() * 180) * RX(f() * 12 - 6), {n = i % 3 == 0 and CO or nil, cc = 0}) end end
        for i = 0, 39 do local a = i * pi / 20; for q = 0, 4 do local v = pol(a, 342 - (i % 2) * 3 - q * 1.5, -14 + q * 72 + 34); if not (i == 0 and q == 0) then A(CFrame.new(v.X, v.Y, v.Z) * RY(i * 9), 56, 76, 3, sk(({{58, 92, 112}, {48, 68, 92}, {40, 52, 74}, {32, 38, 56}, {28, 31, 44}})[q + 1], 0.14), {n = (i + q) % 4 == 0 and CO or (i + q) % 4 == 2 and PL or nil}) end end end   -- firtina duvari (onde kapi)
        for i = 1, 46 do local a = f() * 2 * pi; local v = pol(a, 326 - f() * 10, 90 + f() * 190); if not (cos(a) < -0.86 and v.Y > 120) then A(CFrame.new(v.X, v.Y, v.Z) * RY(math.deg(a)) * RZ(f() * 10 - 5), 50 + f() * 50, 9 + f() * 12, 6, sk({62, 68, 92}, 0.4), {cc = 0}) end end
        in_(CFrame.new(0, 196, -318), function() for i = 0, 5 do Y.add(0, 0, 0.9, 92, 92 * 0.2679, 1.2, {246, 246, 232}, RZ(i * 30), {n = NE}) end
            for _, e in ipairs({{-18, 14, 17}, {12, -8, 12}, {22, 20, 8}, {-6, -24, 9}}) do for q = 0, 1 do Y.add(e[1], e[2], 1.7, e[3], e[3], 0.6, {206, 204, 186}, RZ(q * 45)) end end
            for g = 1, 3 do local rr = 52 + g * 13; for i = 0, 23 do local a = i * pi / 12; Y.add(sin(a) * rr, cos(a) * rr, -2 - g, rr * 0.27, 4.4 - g * 0.7, 1, {190, 200, 224}, RZ(-i * 15), {n = GL, tr = 0.5 + g * 0.1, cc = 0}) end end end)
        for i = 1, 300 do local a, r = f() * 2 * pi, sqrt(f()) * 310; local L = 34 + f() * 46; Y.add(sin(a) * r, 40 + f() * 225, cos(a) * r, 0.35, L, 0.35, {186, 204, 222}, RZ(7 + f() * 2), {n = GL, tr = 0.45, cc = 0}) end
        -- ---- gemi: bas -z yonunde; s olcek
        local TA = {{118, 78, 48}, {98, 62, 38}, {136, 94, 58}, {82, 52, 34}}
        local function gemi(cf, s, o) o = o or {}; in_(cf, function()
            local k = o.k; local function a(x, y, z, w, h, d, c, r, n) Y.add(x * s, y * s, z * s, max(0.3, w * s), max(0.3, h * s), max(0.3, d * s), c, r, {n = not k and n or n == NE and NE or nil, k = k, cc = k and 0 or nil}) end
            local function ip(p, q, w, c) K.kir(p * s, q * s, w, w, c or {60, 50, 40}, {k = k, cc = 0}) end
            local N, Z = o.n or 9, 30; local function en(t) return t < -0.55 and 8.6 * sqrt(max(0.02, 1 - ((-t - 0.55) / 0.47) ^ 2)) or 8.6 - 1.6 * max(0, t) ^ 2 end
            local kirik = o.kirik; local dz = 2 * Z / N
            for i = 0, N - 1 do local t = -1 + (2 * i + 1) / N; local z = t * Z; if not (kirik and t > kirik[1] and t < kirik[2]) then
                local e, e1, e0 = en(t), en(t + 1 / N), en(t - 1 / N); local yw = math.deg(math.atan2(e1 - e0, dz)); local yk = 1.6 * t * t * 1.6
                for _, u in ipairs({1, -1}) do for j, q in ipairs({{0.6, 0.56, 38}, {3.4, 0.86, 16}, {6.2, 0.98, 4}, {9, 1.02, -4}}) do if not (o.delik and f() < o.delik) then a(u * e * q[2], q[1] + yk * (j / 4), z, 0.9, 3.3, dz * 1.08, sk(j == 3 and i % 2 == 0 and (o.renk or {150, 48, 40}) or TA[(i * 3 + j) % 4 + 1], 0.14), RY(u * yw) * RZ(-u * q[3]), j % 2 == 0 and WO or SW) end end
                    a(u * e * 1.03, 11 + yk, z, 0.7, 0.8, dz * 1.06, {206, 160, 70}, RY(u * yw), nil); if i % 2 == 0 then a(u * e * 1.0, 10 + yk, z, 0.7, 2.6, 0.7, TA[4]) end
                    if not o.az and i > 0 and i < N - 1 and i % 2 == 1 then a(u * (e + 0.5), 6.2, z, 0.5, 2, 2, {40, 30, 26}); a(u * (e + 1.6), 6.2, z, 2.6, 1.1, 1.1, {52, 54, 62}, nil, ME) end end
                a(0, 8 + yk * 0.8, z, e * 1.94, 0.7, dz * 1.02, sk({156, 112, 70}, 0.12), nil, WO); a(0, -0.8, z, e * 0.9, 1, dz, TA[4]) end end
            -- kic kamarasi
            if not (kirik and kirik[2] > 0.9) then a(0, 11.6, 24.5, 13.6, 6, 11, TA[2], nil, WO); a(0, 15, 24.5, 15, 0.8, 12.4, TA[3], nil, SW); a(0, 6, 30.4, 13, 14, 1, TA[1], nil, WO); for q = -1, 1 do a(q * 3.8, 12, 31, 2.6, 3, 0.4, {255, 200, 96}, nil, NE); a(q * 3.8, 7.4, 31, 2.6, 2.2, 0.4, {255, 180, 80}, nil, NE); a(q * 3.8, 13.9, 31.2, 3.4, 0.6, 0.8, {206, 160, 70}) end
                for _, u in ipairs({1, -1}) do a(u * 7.3, 16.6, 24.5, 0.5, 2.8, 12, TA[4]); a(u * 7.3, 18.2, 24.5, 0.8, 0.5, 12.6, {206, 160, 70}); a(u * 6.6, 17.8, 30.4, 1.4, 2.2, 1.4, {255, 190, 80}, RY(45), NE); a(u * 6.9, 11.6, 24, 0.4, 2.4, 2.4, {255, 200, 96}, nil, NE) end; a(0, 18, 21, 3, 3, 0.5, TA[4], RZ(20)); a(0, 18, 21, 3, 3, 0.5, TA[4], RZ(65)) end
            if not (kirik and kirik[1] < -0.9) then ip(V3(0, 11, -27), V3(0, 18, -43), 1.2 * s, TA[4]); a(0, 9.6, -30.6, 1.8, 6, 2.4, {206, 160, 70}, RX(20)) end
            -- direkler, yirtik yelkenler, halatlar
            for mi, z in ipairs(o.dir or {-14, 2, 16}) do local h = ({30, 38, 26})[mi]; local eg = o.eg and (o.eg * mi * 3) or 0; local T0 = Y.T; Y.T = T0 * CFrame.new(0, 8 * s, z * s) * RZ(eg)
                a(0, h * 0.5, 0, 1.4, h, 1.4, TA[4], RY(45), WO); a(0, h * 0.68, 0, 3.4, 0.8, 3.4, TA[2])
                for yi = 1, 2 do local yy = h * (yi == 1 and 0.52 or 0.9); local gen = (yi == 1 and 17 or 12.5) * (mi == 2 and 1.1 or 0.9); a(0, yy, -1, gen + 2, 0.7, 0.7, TA[4], nil, WO)
                    if not o.yelkensiz then local nn = o.az and 3 or 5; local hh = h * (yi == 1 and 0.36 or 0.27); for q = 1, nn do for u = -1, 1 do if f() > (o.yirtik or 0.14) then local b = sin(q / (nn + 0.6) * pi); a(u * gen / 3, yy - (q - 0.5) * hh / nn, -1.2 - 3 * b * (u == 0 and 1 or 0.78), gen / 3 * 1.02, hh / nn * 1.06, 0.5, sk(o.yel or {222, 210, 182}, 0.12), RX(24 * cos(q / nn * pi)) * RY(u * -14), PL) end end end end end
                a(0, h + 0.8, 0, 0.6, 2.4, 0.6, TA[4]); a(2.6, h + 1.2, 0, 4.6, 2.6, 0.3, o.bay or {24, 24, 30}, RY(8)); a(2.6, h + 1.4, 0, 1.2, 1.2, 0.5, {236, 232, 220})
                Y.T = T0; if not o.az then for _, u in ipairs({1, -1}) do for g = -1, 1 do ip(V3(u * 8.6, 10.4, z + g * 3), V3(0, 8 + h * 0.68, z), 0.35) end end; if mi < 3 then ip(V3(0, 8 + h * 0.9, z), V3(0, 8 + h * 0.6, z + 16), 0.35) end end end
        end) end
        -- amiral gemisi: yan bordasi canavara bakar
        local AS, AZ = 1.75, 206; local AY_ = 1.5; P.guv = 8 * AS + AY_ + 0.6
        gemi(CFrame.new(0, AY_, AZ) * RY(90), AS, {n = 15, yirtik = 0.06, dir = {-17, 1, 14}})
        for i = 1, 5 do local x = -46 + (i - 1) * 17.5; local y = P.guv; local z = AZ - 8.4   -- guverte toplari
            in_(CFrame.new(x, y, z), function() Y.add(0, 0.9, 1, 3.6, 1.5, 5, TA[2], nil, {n = WO}); for _, u in ipairs({1, -1}) do for q = 0, 1 do Y.add(u * 2, 0.9, -0.6 + q * 3, 0.7, 1.8, 1.8, {52, 54, 62}, RX(45), {n = ME}) end end; for q = 0, 1 do Y.add(0, 2.4, -1.4, 2.4, 2.4, 8, {58, 60, 70}, RX(8) * RZ(q * 45), {n = ME}); Y.add(0, 2.9, -5.2, 3, 3, 1, {206, 160, 70}, RX(8) * RZ(q * 45), {n = GO}) end; o8(0, 0.15, 5.6, 5, 0.4, {90, 255, 170}, {n = NE}) end)
            local k = Y.har(x, y + 2.8, z - 4, {u = 1, r = 900}); Y.add(x, y + 2.8, z - 4, 2.2, 2.2, 2.2, {30, 30, 36}, nil, {k = k, cc = 0}); Y.add(x, y + 2.8, z - 4, 1.5, 1.5, 1.5, {255, 130, 40}, RX(45) * RZ(45), {k = k, cc = 0, n = NE}); P.top[i] = {k = k, x = x, y = y, z = z} end
        do local k = Y.har(0, -40, AZ, {u = 1, r = 900}); P.uyar = k; for i = 0, 7 do local a = i * pi / 4; Y.add(sin(a) * 6.6, -40, AZ + cos(a) * 6.6, 5.6, 0.5, 1.4, {255, 40, 40}, RY(i * 45), {k = k, n = NE, cc = 0}) end end
        for i = 1, 14 do local x, z = -44 + f() * 84, AZ + 6 + f() * 5; if abs(x + 2) > 5 and abs(x - 13) > 6 and abs(x - 29) > 5 and abs(x + 24) > 4 and x < 30 then Y.add(x, P.guv + 1.5, z, 2.6, 3, 2.6, sk({126, 84, 50}), RY(f() * 90), {n = WO}); Y.add(x, P.guv + 1.5, z, 2.9, 0.4, 2.9, {70, 72, 80}, RY(f() * 90), {n = ME}) end end
        for i = 0, 5 do Y.add(33.2 - i * 1.15, P.guv + 0.7 + (5 - i) * 0 + i * -0, AZ, 0.01 + 1.2, 1.3, 5, TA[3]) end
        -- ---- diger gemiler, enkaz
        local function su(x, z) return dalga(x, z) end
        gemi(CFrame.new(172, su(172, 120) - 1, 120) * RY(-50) * RX(9) * RZ(-7), 1.25, {n = 8, yirtik = 0.3, renk = {40, 90, 130}, yel = {214, 206, 190}})
        gemi(CFrame.new(-196, su(-196, 60) - 4, 60) * RY(70) * RX(-13) * RZ(12), 1.2, {n = 8, yirtik = 0.45, delik = 0.12, renk = {60, 60, 66}, yel = {92, 92, 104}, eg = 3})
        gemi(CFrame.new(150, su(150, -130) - 6, -130) * RY(20) * RX(-34) * RZ(16), 1.3, {n = 8, yirtik = 0.5, kirik = {0.1, 2}, dir = {-14, -2}, eg = -4})
        gemi(CFrame.new(-120, su(-120, 175) - 7, 175) * RY(-30) * RX(26) * RZ(-24), 1.15, {n = 8, yirtik = 0.55, delik = 0.2, kirik = {-0.2, 0.25}, dir = {14}, eg = 7})
        do local c = V3(-196, su(-196, 60) + 12, 60); for i = 1, 26 do local p = c + V3((f() - 0.5) * 30, f() * 6, (f() - 0.5) * 14); local h = 5 + f() * 9; Y.add(p.X, p.Y + h * 0.4, p.Z, 2.2, h, 2.2, sec({{255, 110, 24}, {255, 170, 40}, {255, 70, 20}}), RY(f() * 90) * RX(f() * 16 - 8), {n = NE}); Y.add(p.X + f() * 6, p.Y + h + 8 + f() * 34, p.Z + f() * 6, 6 + f() * 8, 5, 6 + f() * 7, sk({46, 44, 50}, 0.4), RY(f() * 90), {tr = 0.35, cc = 0}) end end
        for i = 1, 70 do local a, r = f() * 2 * pi, 96 + f() * 200; local x, z = sin(a) * r, cos(a) * r; if not (abs(x) < 66 and abs(z - AZ) < 28) then local h = su(x, z); if i % 3 == 0 then Y.add(x, h + 0.8, z, 2.8, 3.6, 2.8, sk(TA[1]), RY(f() * 90) * RX(60 + f() * 40), {n = WO}) else Y.add(x, h + 0.5, z, 1.6 + f() * 1.6, 0.6, 7 + f() * 9, sk(sec(TA), 0.2), RY(f() * 180) * RX(f() * 20 - 10), {n = i % 2 == 0 and WO or SW}) end end end
        -- ---- deniz feneri
        do local c = V3(-236, su(-236, -110) - 2, -110); for i = 1, 26 do local a, r = f() * 6.28, f() * 30; kaya(c + V3(sin(a) * r, 5 - r * 0.24 + f() * 3, cos(a) * r), 15 + f() * 10, {74, 74, 86}, i % 2 == 0 and ST or CO) end
            local y0 = c.Y + 15; for j = 0, 7 do local w = 20 - j * 1.35; o8(c.X, y0 + 5 + j * 10, c.Z, w, 10.2, j % 2 == 0 and {236, 232, 226} or {196, 44, 44}, {n = j % 2 == 0 and CO or BR}); if j % 2 == 1 then for q = 0, 1 do Y.add(c.X + (q == 0 and w / 2 or 0), y0 + 5 + j * 10, c.Z + (q == 1 and w / 2 or 0), q == 0 and 0.8 or 2.6, 4, q == 0 and 2.6 or 0.8, {255, 214, 120}, nil, {n = NE}) end end end
            o8(c.X, y0 + 81.4, c.Z, 17, 1.6, {52, 54, 62}, {n = ME}); for i = 0, 7 do local v = pol(i * pi / 4, 8, y0 + 84); Y.add(c.X + v.X, v.Y, c.Z + v.Z, 0.6, 4, 0.6, {52, 54, 62}); local u = pol(i * pi / 4, 4.8, y0 + 87); Y.add(c.X + u.X, u.Y, c.Z + u.Z, 0.7, 10, 0.7, {52, 54, 62}) end; Y.add(c.X, y0 + 87, c.Z, 5, 7, 5, {255, 244, 200}, RY(22), {n = NE}); for q = 0, 2 do o8(c.X, y0 + 93 + q * 2.4, c.Z, 12 - q * 3.6, 2.5, {196, 44, 44}, {n = ME}) end
            local k = Y.har(c.X, y0 + 87, c.Z, {r = 900, w = 24, a = {0, 1, 0}}); for _, u in ipairs({1, -1}) do for q = 0, 3 do local L = 24; Y.add(c.X, y0 + 87, c.Z + u * (16 + q * L), 5 + q * 5, 4 + q * 3.4, L, {255, 240, 180}, nil, {k = k, n = GL, tr = 0.5 + q * 0.12, cc = 0}) end end end
        -- ---- canavar: govde
        local M1, M2, M3, PM, KY2 = {122, 34, 92}, {96, 26, 78}, {150, 52, 108}, {226, 150, 150}, {255, 90, 220}
        P.bas = {}; local HY = 14
        do local k = Y.har(0, HY, 0, {u = 1, r = 1200}); P.bas.k = k; local o = {k = k}; local n = {k = k, n = NE}
            local prf = {{-16, 44}, {-4, 50}, {8, 54}, {20, 55}, {32, 53}, {44, 50}, {56, 46}, {67, 40.5}, {77, 34}, {86, 27}, {94, 19.5}, {101, 12}, {106, 5}}
            for i, e in ipairs(prf) do local z = -(max(0, i - 4) ^ 1.7) * 0.62; local w = e[2] * 2; local h = (prf[i + 1] and prf[i + 1][1] - e[1] or 5) + 3; local np = i > 10 and 4 or 8; for q = 0, np - 1 do local t = np == 8 and 3.4 or w * 0.21; A(CFrame.new(0, HY + e[1] + h / 2, z) * RY(q * 45 + i * 4) * CFrame.new(0, 0, np == 8 and w / 2 - t / 2 or 0), np == 8 and w * 0.44 or w, h, np == 8 and t or w * 0.43, ton(q % 2 == 0 and M1 or M2, 0.9 + i * 0.02), o) end end
            for i = 1, 120 do local q = R.i(3, 12); local e = prf[q]; local a = f() * 2 * pi; if abs(wr(a)) > 0.75 or q > 7 then local z = -(max(0, q - 4) ^ 1.7) * 0.62; local v = pol(a, e[2] * 0.99, HY + e[1] + 3 + f() * 7); local w = 2 + f() * 4.4; Y.add(v.X, v.Y, v.Z + z, w, w, w * 0.8, sk(i % 6 == 0 and M3 or M2, 0.24), RY(math.deg(a)) * RZ(f() * 90) * RX(30), o); if i % 12 == 0 then Y.add(v.X * 1.03, v.Y + 1, v.Z * 1.03 + z, 1.8, 1.8, 1.8, i % 16 == 0 and {90, 230, 255} or KY2, RX(45) * RZ(45), n) end end end
            for _, u in ipairs({1, -1}) do local a = u * 0.62; local c = pol(a, 50, HY + 36)
                in_(CFrame.new(c.X, c.Y, c.Z) * RY(u * 30), function() for q = 0, 3 do Y.add(0, 0, 1, 33, 33 * 0.42, 5, {58, 16, 48}, RZ(q * 45), o) end; for q = 0, 3 do Y.add(0, 0, 4.4, 27, 27 * 0.42, 0.34, {255, 186, 40}, RZ(q * 45), n) end; for q = 0, 1 do Y.add(0, 0, 4.9 + q * 0.12, 16 - q * 4, 16 - q * 4, 0.4, q == 0 and {255, 120, 20} or {255, 226, 120}, RZ(45), n) end; Y.add(0, 0, 5.4, 4, 15, 1, {14, 8, 16}, RZ(u * 6), o); Y.add(0, 0, 5.5, 2.4, 18, 0.8, {14, 8, 16}, RZ(u * 6), o); Y.add(u * -3, 5, 5.8, 3, 3, 0.4, {255, 255, 250}, RZ(45), n)
                    Y.add(0, 17, 5, 36, 7, 11, M3, RZ(u * 16), o); Y.add(u * 4, 21, 3, 26, 6, 9, M2, RZ(u * 22), o); Y.add(0, -13, 3, 27, 5, 8, M1, RZ(u * -9), o)
                    local ke = Y.har(0, 13, 7.4, {u = 1, r = 1200}); P.bas["g" .. (u == 1 and 1 or 2)] = {k = ke}; for q = 0, 3 do Y.add(0, 17 - q * 2.4, 8.6 + q * 0.2, 25 - (q % 2) * 2, 2.6, 1.4, ton(M2, 0.9 + q * 0.06), RZ(u * 8), {k = ke}) end end) end   -- goz kapaklari
            Y.add(0, HY + 45, 49, 14, 26, 14, M3, RX(-14) * RZ(45), o); for i = 0, 6 do Y.add((i - 3) * 9, HY + 68 - abs(i - 3) * 2.6, 40 - abs(i - 3) * 3, 7, 12, 7, M2, RX(-24) * RZ((i - 3) * -10) * RY(45), o) end
            -- gaga + disler
            for q = 0, 3 do Y.add(0, HY + 4, 47, 34, 34 * 0.42, 10, {44, 10, 30}, RZ(q * 45), o) end; for i = 0, 15 do local a = i * pi / 8; Y.add(sin(a) * 15, HY + 4 + cos(a) * 15, 53, 2.6, 8, 2.6, {244, 232, 206}, RZ(180 - i * 22.5) * RY(45), o) end; for q = 0, 1 do Y.add(0, HY + 11 - q * 13, 56, 11 - q * 3, 9, 14, {40, 34, 44}, RX(q == 0 and 34 or -30) * RY(45), o) end
        end
        -- kollar: 8 kol x 6 parca
        local DZ = {{0.56, "dik"}, {-0.56, "kanca"}, {1.02, "ice"}, {-1.0, "tut"}, {1.75, "yat"}, {-1.78, "dik"}, {2.6, "kanca"}, {-2.55, "ice"}}
        for i, e in ipairs(DZ) do local p = pol(e[1], 52, -16); local C = zincir(p, e[1], POZ[e[2]], 5, 0, i * 1.3); local kol = {p = {p.X, p.Y, p.Z}, a = e[1], ps = e[2], k = {}, R0 = C, fz = i * 1.3}
            for j = 1, 6 do Y.T = C[j]; local L, r, r1 = BOY[j], KAL[j], KAL[j + 1] or 0.7; local k = Y.har(0, 0, L / 2, {u = 1, r = 1200}); kol.k[j] = k; local o = {k = k, cc = 0}
                for q = 0, 2 do local t = (q + 0.5) / 3; local w = 2 * (r + (r1 - r) * t); Y.add(0, 0, L * t, w, w * 0.72, L / 3 + 1.2, ton(M1, 0.92 + q * 0.06), nil, o); for _, u in ipairs({1, -1}) do Y.add(0, u * w * 0.42, L * t, w * 0.78, w * 0.14, L / 3 + 0.8, q % 2 == 0 and M2 or M1, nil, o) end; if j < 6 or q < 2 then Y.add(0, w * 0.4, L * t, w * 0.5, w * 0.34, L / 3 * 0.7, M3, RX(4), o) end end
                local ns = j < 3 and 3 or j < 6 and 4 or 3; for q = 0, ns - 1 do local t = (q + 0.5) / ns; local w = r + (r1 - r) * t; for _, u in ipairs({1, -1}) do Y.add(u * w * 0.44, -w * 0.96, L * t, w * 0.62, w * 0.24, w * 0.62, PM, RY(45), o); if j < 5 then Y.add(u * w * 0.44, -w * 1.08, L * t, w * 0.3, w * 0.14, w * 0.3, {130, 50, 80}, RY(45), o) end end end
                if j < 6 then o8(0, 0, L - 0.6, r1 * 1.5, r1 * 1.36, M2, o); Y.add(r1 * 0.8, r1 * 0.3, L * 0.5, 1.3, 1.3, 1.3, i % 2 == 0 and {90, 230, 255} or KY2, RX(45), {k = k, cc = 0, n = NE}) end end
            Y.T = I0; P.kol[i] = kol
            local h = dalga(p.X * 1.2, p.Z * 1.2); for q = 1, 13 do local a = q * 2 * pi / 13; local L = 12 + f() * 26; Y.add(p.X * 1.22 + sin(a) * 15, h + L * 0.4, p.Z * 1.22 + cos(a) * 15, 1.6 + f() * 1.6, L, 1.6 + f(), sk({206, 230, 240}, 0.1), RZ(-sin(a) * 14) * RX(cos(a) * 14), {n = q % 3 == 0 and IC or GL, tr = 0.3, cc = 0}) end end
        do local C = P.kol[4].R0[4]; local k = Y.har(0, 0, 0, {u = 1, r = 1200}); Y.h[k].p = {C.Position.X, C.Position.Y, C.Position.Z}; P.tutgemi = {k = k, R0 = C}; gemi(C * CFrame.new(0, -26, 6) * RZ(24) * RX(30), 0.95, {n = 6, az = true, k = k, yirtik = 0.4, dir = {-10, 8}, eg = 5}) end
        -- ---- simsekler (denizin altinda bekler)
        for i = 1, 4 do local a = ({0.9, -1.3, 2.4, -2.5})[i]; local r = 150 + i * 28; local p = pol(a, r, 292); local k = Y.har(p.X, 150, p.Z, {u = 1, r = 1400}); local o = {k = k, n = NE, cc = 0}; local q = p; local yy = 292
            while yy > 12 do yy = yy - (22 + f() * 14); local z = V3(p.X + (f() - 0.5) * 46, yy, p.Z + (f() - 0.5) * 30); K.kir(q, z, 0.7, 0.7, {236, 242, 255}, o); K.kir(q, z, 2.4, 2.4, {214, 226, 255}, {k = k, n = GL, tr = 0.4, cc = 0}); if f() < 0.55 then local d = z + V3((f() - 0.5) * 60, -26 - f() * 20, (f() - 0.5) * 30); K.kir(z, d, 1.4, 1.4, {236, 242, 255}, {k = k, cc = 0}); K.kir(d, d + V3((f() - 0.5) * 34, -24, 4), 0.9, 0.9, {236, 242, 255}, {k = k, cc = 0}) end; q = z end; P.yil[i] = {k = k, x = p.X, z = p.Z} end
        -- ---- odul: yukselen ada
        do local k = Y.har(0, -46, 92, {u = 1, r = 1200}); P.odul = k; local o = {k = k}; for i = 1, 16 do local a, r = f() * 6.28, f() * 14; Y.add(sin(a) * r, -50 + f() * 4 - r * 0.2, 92 + cos(a) * r, 9 + f() * 8, 7, 9 + f() * 7, sk({86, 86, 98}, 0.3), RY(f() * 90) * RX(f() * 20 - 10), o) end
            Y.add(0, -42, 92, 14, 7, 9, {120, 72, 36}, nil, o); for _, u in ipairs({1, 0, -1}) do Y.add(u * 5.6, -42, 92, 1.4, 7.4, 9.5, {236, 190, 60}, nil, o) end; Y.add(0, -37.6, 92, 12, 1.6, 7.4, {255, 214, 70}, nil, {k = k, n = NE}); Y.add(0, -35.6, 87.6, 14, 6, 1.6, {120, 72, 36}, RX(-16), o); for i = 1, 16 do Y.add((f() - 0.5) * 22, -45 + f() * 2, 92 + 6 + f() * 7, 2, 0.6, 2, {255, 210, 60}, RY(f() * 90) * RX(f() * 40), {k = k, n = i % 3 == 0 and NE or nil}) end
            for i = 0, 5 do local a = i * pi / 3; Y.add(sin(a) * 9, -14, 92 + cos(a) * 9, 1.6, 50, 1.6, {255, 236, 150}, RZ(-sin(a) * 9) * RX(cos(a) * 9), {k = k, n = GL, tr = 0.5, cc = 0}) end end
        for i = 1, 4 do local a, r = i * 1.6, 120 + i * 26; local v = pol(a, r, 5); local k = Y.har(0, 5, 0, {r = 900, w = (i % 2 == 0 and 1 or -1) * (7 + i), a = {0, 1, 0}, e = {0, 1.6, 0}, s = 3 + i * 0.4}); in_(CFrame.new(v.X, v.Y, v.Z) * RY(math.deg(a) + (i % 2 == 0 and 90 or -90)), function() for q = 0, 2 do Y.add(0, q * 2.4, -q * 1.6, 0.9, 2.6, 7 - q * 2, {70, 84, 100}, nil, {k = k, cc = 0}) end end) end
        for k, h in ipairs(Y.h) do P.rest[k] = h.p end
        for i = 0, 21 do local z = 374 - i * 5; Y.add(0, 14, z, 11, 0.9, 4.5, sk(TA[3], 0.2), RY(f() * 4 - 2), {n = i % 2 == 0 and WO or SW}); if i % 4 == 1 then for _, u in ipairs({1, -1}) do Y.add(u * 5.4, 6, z, 1.5, 22, 1.5, TA[4], nil, {n = WO}); Y.add(u * 5.4, 18.4, z, 1.6, 2.4, 1.6, {255, 196, 90}, RY(45), {n = NE}); Y.add(u * 5.4, 20, z, 2.4, 0.7, 2.4, {52, 54, 62}, RY(45), {n = ME}) end end end   -- iskele
        for _, u in ipairs({1, -1}) do o8(u * 27, 26, 344, 7, 80, {74, 74, 86}, {n = ST}); Y.add(u * 27, 68, 344, 5, 6, 5, {255, 196, 90}, RY(45), {n = NE}) end; Y.add(0, 58, 344, 58, 8, 6, {74, 74, 86}, nil, {n = ST}); kafatasi(Y, 0, 60, 349, RY(180))
        local g1, g0 = P.guv + 6.6, V3(0, 14.4, 268); kir(g0, V3(13, g1, AZ + 15.5), 6, 0.8, TA[3], {n = WO}); for i = 0, 8 do local q = g0 + (V3(13, g1, AZ + 15.5) - g0) * (i / 9 + 0.05); Y.add(q.X, q.Y + 0.6, q.Z, 6, 0.5, 0.7, TA[4]) end; Y.add(13, P.guv + 2, AZ + 11.4, 6, 4, 3, TA[2], nil, {n = WO}); Y.add(13, P.guv + 1, AZ + 8.6, 6, 2, 3, TA[2], nil, {n = WO})
        P.gir = {0, 17, 370}
        K.bol()
        return {blocks = Y.b, har = Y.h, gir = P.gir, oyun = P}
    end
    -- ===== SAVAS: topun arkasindaki yesil isikta dur -> ates. Kirmizi halka yanan yere kol iner, kac! =====
    D.oyunlar.Kraken = function(M, P, W, o)
        local G = sahneOyun(M, P, W, o); local poz = G.poz; local CAN = 15
        local can, faz, bat, son, dol, top, vur, vt, yil, nyl, tit = CAN, 1, 0, nil, {}, {}, nil, 9, nil, 3, 0
        local sa, du = 0, {}; for i, e in ipairs(P.kol) do du[i] = {yaw = e.a, ps = {unpack(POZ[e.ps])}, sal = 5} end
        local H0 = CFrame.new(0, 14, 0); local lb, l2, ck
        G.bastan = function() can, faz, bat, son, vur, vt, tit = CAN, 1, 0, nil, nil, sa + 8, 0; dol = {}; local p = P.rest[P.odul]; G.ucur(P.odul, CFrame.new(p[1], p[2], p[3]), 3); G.yaz(L_("Geri d\u{00F6}nd\u{00FC}!", "It is back!", "\u{00A1}Ha vuelto!"), 3) end
        G.durum = function() return {can = can, faz = faz, bat = bat, son = son, vur = vur, yil = yil} end
        local function isabet() if son then return end
            can = can - 1; tit = 1; local f2 = can > CAN * 2 / 3 and 1 or can > CAN / 3 and 2 or 3; if f2 ~= faz then faz = f2; G.yaz(faz == 2 and L_("K\u{0131}zd\u{0131}! Daha h\u{0131}zl\u{0131} vuruyor", "It is angry! Faster hits", "\u{00A1}Se enfad\u{00F3}!") or L_("SON G\u{00DC}C\u{00DC}! Dikkat et", "FINAL PHASE! Watch out", "\u{00A1}FASE FINAL!"), 4) end
            if can <= 0 then son = sa; vur = nil; G.yaz(L_("KAZANDIN! Hazine y\u{00FC}kseliyor", "YOU WON! The treasure rises", "\u{00A1}GANASTE! El tesoro sube"), 10); log("KRAKEN | yenildi"); task.delay(5, function() if son and not M.end_ then G.ucur(P.odul, CFrame.new(0, 3, 92), 6) end end) end
        end
        G.ates = function(i) local t = P.top[i]; if top[i] or son then return false end
            top[i] = true; dol[i] = 0; local h = CFrame.new((i - 3) * 5, 62 + (i % 3) * 8, 52); G.uc[t.k] = nil; G.ucur(t.k, h, 1.25, 34, function() isabet(); G.ucur(t.k, CFrame.new(t.x, -60, t.z), 0.05, 0, function() local p = P.rest[t.k]; G.ucur(t.k, CFrame.new(p[1], p[2], p[3]), 0.05, 0, function() task.wait(2); top[i] = nil end) end) end) return true end
        G.kare = function(now, dt)
            if M.pau then return end
            sa = sa + dt; if son then bat = min(1, (sa - son) / 7) end; tit = max(0, tit - dt * 1.6)
            local dy = -230 * bat * bat; local HT = CFrame.new(0, dy + 3 * sin(sa * 0.8), 0) * CFrame.Angles(math.rad(2.5 * sin(sa * 0.6) - 9 * tit + 14 * bat), math.rad(4 * sin(sa * 0.37)), math.rad(3 * sin(sa * 0.5) + 5 * tit * sin(sa * 40)))
            poz(P.bas.k, HT, I0); local kp = son and 0 or (sa % 5.5 < 0.18 or tit > 0.35) and 0 or faz == 3 and 11 or 7.5; G.kp = (G.kp or 0) + (kp - (G.kp or 0)) * min(1, dt * 14); for i = 1, 2 do poz(P.bas["g" .. i].k, HT * CFrame.new(0, G.kp, 0), I0) end
            for i, e in ipairs(P.kol) do local d = du[i]; local hp, hy, hs, hz = POZ[e.ps], e.a, 5 + faz, 1.6
                if vur and vur.i == i then hy = vur.yaw; hs = 0; if vur.f == 1 then hp = POZ.kalk; hz = 3 else hp = POZ.vur; hz = 13 end end
                local g = min(1, dt * hz); for j = 1, 6 do d.ps[j] = d.ps[j] + (hp[j] - d.ps[j]) * g end; d.yaw = d.yaw + wr(hy - d.yaw) * g; d.sal = d.sal + (hs - d.sal) * g
                local C = zincir(V3(e.p[1], e.p[2] + dy, e.p[3]), d.yaw, d.ps, d.sal, sa * (0.8 + faz * 0.2), e.fz); for j = 1, 6 do poz(e.k[j], C[j], e.R0[j]) end
                if i == 4 then poz(P.tutgemi.k, C[4], P.tutgemi.R0) end end
            if vur then local t = sa - vur.t; if vur.f == 1 then poz(P.uyar, CFrame.new(vur.x, P.guv + 41, 0) * CFrame.new(0, 0.6 * sin(sa * 14) + 0.4, 0), I0); if t > (faz == 1 and 2 or faz == 2 and 1.6 or 1.3) then vur.f = 2; vur.t = sa end
                elseif t > 0.32 and not vur.ok then vur.ok = true; poz(P.uyar, I0, I0); local me = M.me; if me and me.r.Parent then local l = G.Wi * me.r.Position; if abs(l.X - vur.x) < 10 and abs(l.Z - 206) < 20 and l.Y < P.guv + 12 then local q = (W.Rotation * V3(l.X < vur.x and -1 or 1, 0, 0.7)).Unit; me.r.AssemblyLinearVelocity = q * 42 + V3(0, 34, 0); G.yaz(L_("Kol vurdu!", "Tentacle hit!", "\u{00A1}Golpe!"), 2) end end
                elseif t > 1.5 then vur = nil; vt = sa + (faz == 1 and 6 or faz == 2 and 4.4 or 3) end
            elseif not son and sa > vt and G.yakin then local h; for _, q in ipairs(M.pp) do local l = G.Wi * q.pos; if abs(l.X) < 56 and abs(l.Z - 206) < 22 and l.Y > P.guv - 2 then h = l end end
                if h then local x = math.clamp(h.X, -46, 30); local i = x > 0 and 1 or 2; local e = P.kol[i]; vur = {i = i, f = 1, t = sa, x = x, yaw = math.atan2(x - e.p[1], 200 - e.p[3])} else vt = sa + 1 end end
            if yil then if sa > yil.t + 0.16 and yil.n < 3 then yil.n = yil.n + 1; yil.t = sa; poz(P.yil[yil.i].k, yil.n % 2 == 1 and CFrame.new(0, -900, 0) or I0, I0) elseif sa > yil.t + 0.3 and yil.n >= 3 then poz(P.yil[yil.i].k, CFrame.new(0, -900, 0), I0); yil = nil; nyl = sa + (son and 6 or 3.4 - faz * 0.8) end
            elseif sa > nyl then yil = {i = math.random(#P.yil), n = 0, t = sa}; poz(P.yil[yil.i].k, I0, I0) end
            if not G.il then G.il = true; for i = 1, #P.yil do poz(P.yil[i].k, CFrame.new(0, -900, 0), I0) end end
            G.ucKare(dt)
        end
        G.tik = function(now)
            G.boyaGonder(now); local dt = min(0.2, now - (G.tt or now)); G.tt = now; G.yakin = false; local en = 0
            for i, t in ipairs(P.top) do local v = false; for _, q in ipairs(M.pp) do local l = G.Wi * q.pos; if (l - V3(0, l.Y, 206)).Magnitude < 70 then G.yakin = true end; if abs(l.X - t.x) < 3.6 and abs(l.Z - t.z - 5.6) < 4 and l.Y > t.y - 1 and l.Y < t.y + 9 then v = true end end
                if v and not top[i] and not son then dol[i] = (dol[i] or 0) + dt; if dol[i] > 0.9 then G.ates(i) end; en = max(en, (dol[i] or 0) / 0.9) else dol[i] = 0 end end
            G.dl = en
        end
        lb, l2, ck = G.pencere("Kraken", L_("BA\u{015E}TAN", "RESTART", "DE NUEVO"), function() G.bastan() end)
        G.ciz = function(now)
            lb.Text = son and L_("Deniz sakinle\u{015F}ti", "The sea is calm", "El mar est\u{00E1} en calma") or L_("KRAKEN  ", "KRAKEN  ", "KRAKEN  ") .. max(0, can) .. "/" .. CAN; ck.Size = UDim2.new(max(0, can) / CAN, 0, 1, 0)
            l2.Text = now < (G.msgT or 0) and G.msg or vur and vur.f == 1 and L_("KA\u{00C7}! K\u{0131}rm\u{0131}z\u{0131} halkadan uzakla\u{015F}", "RUN! Leave the red ring", "\u{00A1}CORRE! Sal del anillo rojo") or (G.dl or 0) > 0 and L_("Ate\u{015F}leniyor...", "Firing...", "Disparando...") or son and L_("Hazineye bak", "Go see the treasure", "Mira el tesoro") or L_("Topun arkas\u{0131}ndaki ye\u{015F}il \u{0131}\u{015F}\u{0131}kta dur", "Stand on the green light behind a cannon", "Ponte en la luz verde tras un ca\u{00F1}\u{00F3}n")
        end
        vt = 8; return G
    end
end
return true
-- SON Kraken
