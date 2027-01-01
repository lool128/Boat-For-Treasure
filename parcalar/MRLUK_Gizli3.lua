-- MRLUK_Gizli3 surum=4 api=1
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
    -- ===== GIZLI 3 =====
    local KN = {{0, 15, 34}, {0, 26, 104}, {70, 84, 176}, {176, 140, 132}, {214, 168, -40}, {150, 196, -200}, {30, 214, -318}, {-34, 206, -300}, {-20, 190, -236}, {0, 138, -130}, {0, 58, -46}}
    local function cat(t) local n = #KN; local i = floor(t); local u = t - i; local function k(q) local e = KN[(i + q) % n + 1]; return V3(e[1], e[2], e[3]) end; local a, b, c, d = k(-1), k(0), k(1), k(2); return (b * 2 + (c - a) * u + (a * 2 - b * 5 + c * 4 - d) * (u * u) + (b * 3 - a - c * 3 + d) * (u * u * u)) * 0.5 end
    local TB, UZ = {}, 0; do local p = cat(0); for i = 0, 440 do local q = cat(i / 440 * #KN); UZ = UZ + (q - p).Magnitude; TB[i] = {UZ, q}; p = q end end
    local function yol3(s) s = s % UZ; local a, b = 0, 440; while b - a > 1 do local m = floor((a + b) / 2); if TB[m][1] <= s then a = m else b = m end end; local f = (s - TB[a][1]) / max(1e-6, TB[b][1] - TB[a][1]); return TB[a][2] + (TB[b][2] - TB[a][2]) * f end
    local SA, NS = 13, 24
    local function parca3(s, yum) local p, q = yol3(s - 5), yol3(s + 5); local d = q - p; if yum then d = V3(d.X, d.Y * yum, d.Z) end; local c = yol3(s); return yon(c, d) end   -- +z ileri
    D.uretici.gizli3 = function(tohum)
        local K = kit(tohum); local Y, R, f, A, kir, dal, sk, sec, o8, in_, kaya = K.Y, K.R, K.f, K.A, K.kir, K.dal, K.sk, K.sec, K.o8, K.in_, K.kaya
        local P = {oy = "Gizli3", rest = {}, run = {}, gov = {}, isik = {}, tohum = tohum}
        local TS, T2, T3, YOS, KIR, TUR, ALT, KRE, SIY = {122, 118, 104}, {98, 96, 88}, {146, 140, 120}, {86, 128, 58}, {176, 48, 36}, {40, 152, 146}, {226, 172, 56}, {226, 210, 170}, {40, 40, 46}
        local PZ = -236
        -- ---- zemin
        for i = -12, 12 do for j = -14, 11 do local x, z = i * 22 + (j % 2) * 11, j * 22 - 40; local r = sqrt(x * x + z * z); local d = sqrt(x * x + (z + 60) ^ 2); if r > 88 and d < 262 then local h = min(9, max(0, (r - 96) * 0.055)) * (0.5 + 0.5 * sin(x * 0.05 + z * 0.04)); if abs(x) < 14 and z > 0 then h = 0 end; if abs(x) < 80 and z < -90 and z > -320 then h = 0 end
            Y.add(x, h - 3 - f() * 0.3, z, 23.4, 6, 23.4, sk(sec({{70, 112, 50}, {84, 126, 58}, {58, 96, 46}, {104, 122, 62}}), 0.14), RY(f() * 8 - 4) * RX(f() * 5 - 2.5), {n = (i + j) % 3 ~= 0 and GR or nil}); if d > 236 then Y.add(x * 1.01, h - 22, z * 1.01, 24, 36, 24, sk({88, 74, 62}, 0.24), RY(f() * 30), {n = ST}) end end end end
        for i = 0, 11 do Y.add(0, -4.2 - i % 2 * 0.06, 0, 212, 6, 212 * 0.1317, T2, RY(i * 15), {n = CO}) end
        -- ---- mozaik meydan: renkli halkalar
        local HL = {{8, 6, {KIR, ALT}}, {17, 10, {TUR, KRE}}, {28, 11, {KIR, SIY, ALT, SIY}}, {39.5, 11, {KRE, KIR}}, {51, 11, {TUR, SIY, ALT, TUR}}, {62.5, 11, {KIR, KRE, KIR, ALT}}, {74, 11, {T3, TUR, T3, KIR}}, {85, 10, {T3, TS}}}
        for ri, e in ipairs(HL) do local n = max(12, floor(e[1] * 0.42) * 4); for i = 0, n - 1 do local a = i * 2 * pi / n + ri * 0.03; local c = e[3][i % #e[3] + 1]; A(CFrame.new(sin(a) * e[1], -1 + ri % 2 * 0.08 + f() * 0.1, cos(a) * e[1]) * RY(math.deg(a)), 2 * (e[1] + e[2] / 2) * math.tan(pi / n) * 0.97, 2.2, e[2] * 0.95, sk(c, 0.18), {n = i % 3 == 0 and BR or i % 3 == 1 and MA or PL}); if ri % 2 == 1 and i % 2 == 0 and ri > 2 then A(CFrame.new(sin(a) * e[1], 0.16 + ri % 2 * 0.08, cos(a) * e[1]) * RY(math.deg(a) + 45), 3.4, 0.4, 3.4, c == ALT and KIR or ALT, {n = i % 4 == 0 and GO or nil}) end end end
        for ri = 0, 1 do local r = ({45.4, 79.6})[ri + 1]; for i = 0, 31 do local a = i * pi / 16; A(CFrame.new(sin(a) * r, 0.24, cos(a) * r) * RY(i * 11.25), 2 * r * math.tan(pi / 32) * 0.7, 0.5, 0.8, ton({255, 150, 40}, 0.4), {n = NE}); P.isik[#P.isik + 1] = #Y.b end end
        for i = 0, 11 do local h = 21.6 - i * 1.8; for _, u in ipairs({1, -1}) do if h > 0 then Y.add(u * (18.4 + i * 1.9), h / 2, 52, 5.4 - (i > 0 and 3.2 or 0), h, 9, i % 3 == 0 and KIR or T3, nil, {n = i % 3 == 0 and BR or ST}); if i % 4 == 0 then Y.add(u * (18.4 + i * 1.9), h / 2, 56.8, 2, h * 0.7, 0.8, TUR, nil, {n = PL}) end end end end   -- binme basamaklari
        -- ---- piramit
        local NT, TH = 9, 12; local function gen(i) return 156 - (i - 1) * 12.4 end
        for i = 1, NT do local w, y = gen(i), (i - 0.5) * TH; for _, u in ipairs({1, -1}) do Y.add(0, y, PZ + u * (w / 2 - 5), w, TH, 10, sk(i % 2 == 0 and TS or T3, 0.08), nil, {n = ST}); Y.add(u * (w / 2 - 5), y, PZ, 10, TH, w - 20, sk(i % 2 == 0 and TS or T3, 0.08), nil, {n = CO})
                Y.add(0, y + 5, PZ + u * (w / 2 + 0.5), w + 2.4, 1.8, 2, i % 3 == 0 and KIR or T2, nil, {n = BR}); Y.add(u * (w / 2 + 0.5), y + 5, PZ, 2, 1.8, w + 2.4, i % 3 == 0 and KIR or T2, nil, {n = BR})
                for q = 0, 5 do local s = (q - 2.5) * w / 6; if u == -1 or abs(s) > 15 then Y.add(s, y - 0.6, PZ + u * (w / 2 + 0.4), w / 11, 5.4, 1.4, q % 2 == 0 and TUR or KIR, nil, {n = q % 2 == 0 and PL or BR}); Y.add(s, y - 0.6, PZ + u * (w / 2 + 1), 3, 3, 0.8, ALT, RZ(45), {n = GO}) end; if q % 2 == 0 then Y.add(u * (w / 2 + 0.4), y - 0.6, PZ + s, 1.4, 5.4, w / 11, TUR, nil, {n = PL}) end end end
            for q = 1, 7 do local a = R.i(0, 3); local s = (f() - 0.5) * w; local e = w / 2 + 0.7; local px, pz = a < 2 and s or (a == 2 and e or -e), a < 2 and (a == 0 and e or -e) or s; if not (a == 0 and abs(s) < 16) then Y.add(px, y + 3 - f() * 3, PZ + pz, a < 2 and 3 + f() * 6 or 1.6, 4 + f() * 6, a < 2 and 1.6 or 3 + f() * 6, sk(YOS, 0.3), nil, {n = GR}) end end end
        Y.add(0, NT * TH - 0.6, PZ, gen(9) - 8, 1.4, gen(9) - 8, T3, nil, {n = MA})
        local TY, SZ0 = NT * TH, PZ + gen(9) / 2; local NB_ = 72; local BZ = SZ0 + 100
        for i = 0, NB_ - 1 do local y = TY - (i + 1) * TH * NT / NB_; local z = SZ0 + (i + 0.5) * 100 / NB_; Y.add(0, y + 0.4, z, 24, 1.8, 100 / NB_ + 0.7, sk(i % 6 == 0 and KIR or T3, 0.12), nil, {n = i % 6 == 0 and BR or ST}) end
        for _, u in ipairs({1, -1}) do local p, q = V3(u * 14.4, 2, BZ + 2), V3(u * 14.4, TY + 2, SZ0 + 1); kir(p, q, 5, 6, T2, {n = ST}); kir(p + V3(u * 0.1, 3.6, 0), q + V3(u * 0.1, 3.6, 0), 3, 1.4, KIR, {n = BR}); for i = 0, 9 do local m = p + (q - p) * ((i + 0.5) / 10); Y.add(m.X + u * 2.7, m.Y + 1, m.Z, 0.8, 3.6, 3.6, i % 2 == 0 and TUR or ALT, RX(45 + 47), {n = i % 2 == 0 and PL or GO}) end
            in_(CFrame.new(u * 14.4, 5, BZ + 8), function() Y.add(0, 0, 0, 10, 8, 14, TUR, nil, {n = ST}); Y.add(0, 4.4, -1, 11, 3, 12, KIR, RX(8), {n = BR}); Y.add(0, -2.6, 5, 8, 3, 8, KRE, nil, {n = MA}); for _, v in ipairs({1, -1}) do Y.add(v * 4.4, 3, 4, 2, 2.4, 2.4, {255, 210, 60}, RX(45), {n = NE}); Y.add(v * 2.8, -0.8, 7.6, 1.2, 3.4, 1.2, {250, 244, 226}, RX(180) * RY(45), {n = MA}) end; for q = -3, 3 do kir(V3(q * 1.6, 3, -5), V3(q * 4.2, 13 - abs(q) * 1.6, -10), 2, 0.8, q % 2 == 0 and KIR or {60, 170, 90}, {n = PL}) end end) end
        -- tepe tapinagi
        for _, u in ipairs({1, -1}) do Y.add(u * 17, TY + 13, PZ, 6, 26, 40, TS, nil, {n = ST}); Y.add(u * 11, TY + 13, PZ + 18, 8, 26, 4, T3, nil, {n = CO}); for q = 0, 2 do o8(u * (9 + q * 5.6), TY + 13, PZ + 23, 3, 26, q % 2 == 0 and KIR or KRE, {n = BR}); o8(u * (9 + q * 5.6), TY + 1, PZ + 23, 4.4, 2, T2, {n = ST}) end; Y.add(u * 20.2, TY + 14, PZ, 0.8, 10, 26, TUR, nil, {n = PL}); Y.add(u * 20.6, TY + 14, PZ, 0.8, 7, 7, ALT, RX(45), {n = GO}) end
        Y.add(0, TY + 13, PZ - 18, 40, 26, 4, TS, nil, {n = ST}); for i = 0, 3 do Y.add(0, TY + 28 + i * 5, PZ + 1, 48 - i * 7, 5, 48 - i * 8, i % 2 == 0 and KIR or T3, nil, {n = i % 2 == 0 and BR or ST}); Y.add(0, TY + 30 + i * 5, PZ + 1, 49.4 - i * 7, 1, 49.4 - i * 8, ALT, nil, {n = GO}) end
        for i = -4, 4 do local h = 26 - abs(i) * 4; Y.add(i * 4.2, TY + 47 + h / 2, PZ, 3.8, h, 5, i % 2 == 0 and TUR or KIR, nil, {n = i % 2 == 0 and PL or BR}); Y.add(i * 4.2, TY + 48 + h, PZ, 3, 3, 3, ALT, RZ(45), {n = GO}) end; Y.add(0, TY + 58, PZ + 3, 12, 12, 2, ALT, RZ(45), {n = GO}); Y.add(0, TY + 58, PZ + 4.2, 6, 6, 1.4, {255, 230, 120}, RZ(45), {n = NE})
        Y.add(0, TY + 13, PZ - 15.4, 14, 22, 1, ton({255, 180, 60}, 0.45), nil, {n = NE}); P.isik[#P.isik + 1] = #Y.b
        -- ---- atesler (7 tas): 4 meydan, 2 yuz onu, 1 tepe
        local function mangal(cf, i, h) in_(cf, function() for q = 0, 3 do o8(0, (q + 0.5) * h / 4, 0, 9 - q * 0.8, h / 4 + 0.1, q % 2 == 0 and T2 or TS, {n = q % 2 == 0 and ST or CO}); for v = 0, 3 do local b = pol(v * pi / 2, 4.6 - q * 0.3, (q + 0.5) * h / 4); A(CFrame.new(b.X, b.Y, b.Z) * RY(v * 90) * RZ(45), 2.6, 2.6, 0.8, q % 2 == 0 and KIR or TUR, {n = PL}) end end
                o8(0, h + 0.8, 0, 11, 1.8, SIY, {n = OBS}); o8(0, h + 2.2, 0, 12.4, 1.2, ALT, {n = GO}); local l = {}; for q = 0, 6 do local b = pol(q * 0.9, q == 0 and 0 or 2.6, 0); local fh = q == 0 and 12 or 5 + q % 3 * 2.4; Y.add(b.X, h + 2 + fh / 2, b.Z, q == 0 and 4.4 or 2.8, fh, q == 0 and 4.4 or 2.8, ton(({{255, 96, 20}, {255, 160, 40}, {255, 60, 20}})[q % 3 + 1], 0.28), RY(q * 33) * RX(q * 3 - 8), {n = NE}); l[#l + 1] = #Y.b end; P.run[i] = {p = Y.T.Position, b = l} end) end
        for i = 1, 4 do local v = pol(pi / 4 + (i - 1) * pi / 2, 66); mangal(CFrame.new(v.X, 0, v.Z), i, 15) end; mangal(CFrame.new(0, TY, PZ - 6), 7, 5)
        for i = 0, 7 do local a = i * pi / 4 + 0.2; if abs(wr(a)) > 0.35 and abs(wr(a - pi)) > 0.4 then local v = pol(a, 100); in_(CFrame.new(v.X, 0, v.Z) * RY(math.deg(a) + 180), function() local h = 24 + i % 3 * 5; Y.add(0, h / 2, 0, 9, h, 4, sk(TS, 0.1), RX(i % 3 * 2 - 2), {n = ST}); Y.add(0, h + 1.6, 0, 10.6, 3.4, 5, T2, nil, {n = CO}); for q = 0, 3 do Y.add(0, 4 + q * 6, 2.2, 6, 4.4, 1, q % 2 == 0 and KIR or TUR, nil, {n = PL}); Y.add((q % 2 - 0.5) * 2, 4 + q * 6, 2.8, 2, 2, 0.8, ALT, RZ(45), {n = GO}); Y.add((0.5 - q % 2) * 3, 4 + q * 6, 2.8, 1.2, 3, 0.8, T3) end; Y.add(-3, h - 4, 1, 5, 9, 4.6, sk(YOS, 0.2), nil, {n = GR}) end) end end
        -- ---- dev tas yuzler
        for ui, u in ipairs({1, -1}) do local c = V3(u * 158, 4, -96); in_(CFrame.new(c.X, c.Y, c.Z) * RY(u * -58), function()
                Y.add(0, 30, -9, 58, 62, 18, T2, nil, {n = ST}); Y.add(0, 30, 0, 48, 58, 10, TS, nil, {n = CO}); Y.add(0, 53, 4, 50, 9, 10, KIR, nil, {n = BR}); for q = -3, 3 do Y.add(q * 7, 53, 9.4, 4, 4, 1.4, q % 2 == 0 and ALT or TUR, RZ(45), {n = q % 2 == 0 and GO or PL}); kir(V3(q * 6.4, 57, 0), V3(q * 11, 84 - abs(q) * 5, -6), 7, 3, ({KIR, {52, 150, 90}, TUR})[(q + 3) % 3 + 1], {n = PL}); Y.add(q * 11, 84 - abs(q) * 5, -6, 4, 4, 4, ALT, RZ(45), {n = GO}) end
                for _, s in ipairs({1, -1}) do Y.add(s * 12, 44, 6, 19, 5, 8, T3, RZ(s * 14), {n = ST}); Y.add(s * 12, 37, 5, 15, 9, 3, SIY, nil, {n = OBS}); Y.add(s * 12, 37, 6.4, 11, 5.4, 2, ton({90, 255, 220}, 0.4), nil, {n = NE}); P.isik[#P.isik + 1] = #Y.b; Y.add(s * 12, 37, 7.6, 3.6, 5.8, 1, SIY); Y.add(s * 12, 31, 6, 16, 3.4, 6, T3, RZ(s * -8), {n = ST}); Y.add(s * 17, 22, 5, 11, 14, 7, TS, RZ(s * 10), {n = CO}); for q = 0, 2 do Y.add(s * 29, 32, 0, 15 - q * 4, 15 - q * 4, 8 + q * 2, ({TUR, ALT, KIR})[q + 1], RZ(45), {n = ({PL, GO, BR})[q + 1]}) end; Y.add(s * 29, 18, 2, 5, 14, 5, ALT, nil, {n = GO}) end
                Y.add(0, 34, 9, 7, 18, 10, T3, RX(-10), {n = ST}); Y.add(0, 26.4, 12, 13, 6, 8, T3, nil, {n = ST}); Y.add(0, 13, 6, 28, 13, 5, SIY, nil, {n = OBS}); Y.add(0, 20.4, 8, 31, 3.6, 7, KIR, nil, {n = BR}); Y.add(0, 5.4, 8, 29, 4, 7, KIR, nil, {n = BR}); for q = -3, 3 do Y.add(q * 3.9, 16.4, 9, 3.2, 5, 2.4, KRE, nil, {n = MA}); Y.add(q * 3.9, 8.6, 9, 3.2, 3.6, 2.4, KRE, nil, {n = MA}) end
                for q = 1, 12 do Y.add((f() - 0.5) * 52, f() * 56 + 4, 5 + f() * 2, 5 + f() * 8, 6 + f() * 9, 3, sk(YOS, 0.3), nil, {n = GR}) end; for q = 1, 8 do local x = (f() - 0.5) * 50; local L = 12 + f() * 18; Y.add(x, 58 - L / 2, 8.4 + f(), 0.8, L, 0.8, {66, 112, 48}); Y.add(x, 58 - L, 9, 3, 2, 3, YOS, RY(q * 20), {n = GR}) end end)
            mangal(CFrame.new(c.X - u * 26, 4.5, c.Z + 17), 4 + ui, 5) end
        -- ---- kayaliklar + selaleler
        for i = 0, 43 do local a = i * 2 * pi / 44; if abs(wr(a)) > 0.16 then local arka = 0.5 - 0.5 * cos(a); for q = 0, 1 do local r = 262 + q * 26 + f() * 10; local h = (34 + arka * 100) * (0.75 + f() * 0.5) * (1 + q * 0.4); local x, z = sin(a) * r, -60 + cos(a) * r; A(CFrame.new(x, h / 2 - 16, z) * RY(math.deg(a) + f() * 24 - 12) * RX(-4), 46, h + 20, 12, sk({102, 96, 88}, 0.24), {n = i % 3 == 0 and CO or ST}); A(CFrame.new(x, h - 5, z) * RY(math.deg(a) + f() * 30), 50, 6, 38, sk({76, 118, 52}, 0.2), {n = GR}); A(CFrame.new(x * 0.94, h * 0.24 - 6, -60 + (z + 60) * 0.94) * RY(math.deg(a) + f() * 50 - 25) * RX(-8), 30, h * 0.6, 14, sk({112, 104, 94}, 0.3), {n = ST}); if q == 0 then for v = 1, 2 do local L = h * (0.2 + f() * 0.3); A(CFrame.new(sin(a) * (r - 19) + (f() - 0.5) * 24, h - 4 - L / 2, -60 + cos(a) * (r - 19)) * RY(math.deg(a)), 6 + f() * 9, L, 3, sk({70, 116, 50}, 0.3), {n = GR}) end end end end end
        for i, a in ipairs({2.45, -2.45, 1.75}) do local r = 238; local x, z = sin(a) * r, -60 + cos(a) * r; local H = i == 3 and 74 or 104; in_(CFrame.new(x, 0, z) * RY(math.deg(a) + 180), function() for q = -3, 3 do local p; for j = 0, 6 do local t = j / 6; local v = V3(q * 4.6, H - H * t ^ 1.5, -6 + 13 * t ^ 0.6); if p then kir(p, v, 4.4 + q % 2, 1.4, (q + j) % 3 == 0 and {236, 250, 255} or {110, 200, 236}, {n = (q + j) % 3 == 0 and IC or GL}, 0, V3(0, 0, 1)) end; p = v end end; for q = 1, 12 do Y.add((f() - 0.5) * 36, 3 + f() * 3, 8 + f() * 10, 6, 5, 6, {240, 250, 255}, RX(q * 30) * RZ(q * 21), {n = PL, tr = 0.25, cc = 0}) end; for q = 0, 5 do Y.add(0, 0.6 + q * 0.02, 20, 50, 1.4, 50 * 0.268, {56, 160, 190}, RY(q * 30), {n = GL}) end; for q = 0, 15 do local b = pol(q * pi / 8, 26, 1); kaya(V3(b.X, b.Y, b.Z + 20), 5 + q % 3 * 2, {96, 92, 88}) end end) end
        -- ---- orman
        local dolu = {}; local function bos(r) for _ = 1, 40 do local a, q = f() * 2 * pi, 108 + f() * 128; local x, z = sin(a) * q, -60 + cos(a) * q; if sqrt(x * x + z * z) > 104 + r and not (abs(x) < 96 and z < -90 and z > -330) and not (abs(x) < 16 + r and z > 0) and not (abs(abs(x) - 150) < 40 and z > -120 and z < -30) then local ok = true; for _, e in ipairs(dolu) do if (e[1] - x) ^ 2 + (e[2] - z) ^ 2 < (e[3] + r) ^ 2 then ok = false break end end; if ok then dolu[#dolu + 1] = {x, z, r}; return V3(x, 3, z) end end end end
        local YP = {{52, 118, 50}, {70, 140, 56}, {40, 98, 46}, {92, 154, 60}, {60, 128, 72}}
        for i = 1, 52 do local p = bos(8); if p then local h = 34 + f() * 34; local e = p + V3(f() * 10 - 5, h, f() * 10 - 5); local m = (p + e) / 2 + V3(f() * 5 - 2.5, 0, f() * 5 - 2.5); dal(p - V3(0, 4, 0), m, 3.2, {92, 68, 48}, {n = WO}); dal(m, e, 2.4, {104, 78, 54}, {n = WO}); for q = 0, 3 do kir(p + V3(0, 6, 0), p + pol(q * pi / 2 + i, 8, -2), 2, 4, {82, 60, 44}, {n = WO}) end
                for q = 0, 3 do local b = pol(q * 1.7 + i, 9 + f() * 6, f() * 8 - 2); kir(m + V3(0, 6, 0), e + b, 1.4, 1.4, {92, 68, 48}, {n = WO}); for v = 0, 3 do local w = 13 + f() * 9; A(CFrame.new(e.X + b.X + (f() - 0.5) * 10, e.Y + b.Y + 3 + (f() - 0.5) * 6, e.Z + b.Z + (f() - 0.5) * 10) * RY(f() * 90) * RX(f() * 24 - 12), w, w * 0.4, w, sk(sec(YP), 0.18), {n = v % 2 == 0 and GR or PL}) end end; for q = 1, 3 do local b = e + pol(f() * 6.28, 8, -2); local L = 10 + f() * 16; Y.add(b.X, b.Y - L / 2, b.Z, 0.7, L, 0.7, {70, 120, 50}) end; if i % 5 == 0 then for q = 0, 2 do local b = e + pol(q * 2, 11, 4); Y.add(b.X, b.Y, b.Z, 2.6, 2.6, 2.6, {220, 60, 60}, RX(45) * RZ(45), {n = PL}) end end end end
        for i = 1, 130 do local p = bos(2.6); if p then if i % 3 < 2 then for q = 0, 4 do local a = q * 1.257 + i; kir(p, p + pol(a, 5, 4.4), 1.8, 0.4, sk({78, 150, 56}, 0.24), {n = PL}); kir(p + pol(a, 5, 4.4), p + pol(a, 9, 2.4), 1.3, 0.4, sk({96, 170, 64}, 0.2), {n = PL}) end else kaya(p, 4 + f() * 4, {112, 108, 98}); Y.add(p.X, p.Y + 3, p.Z, 3, 0.8, 3, YOS, RY(i * 20), {n = GR}) end end end
        for i = 1, 90 do local p = bos(0.8); if p then local h = 2 + f() * 2; Y.add(p.X, p.Y + h / 2, p.Z, 0.4, h, 0.4, {70, 130, 56}); Y.add(p.X, p.Y + h, p.Z, 2, 1, 2, sec({{230, 60, 90}, {255, 150, 40}, {200, 90, 230}, {255, 220, 80}}), RY(i * 17) * RX(20), {n = i % 4 == 0 and NE or PL}) end end
        -- ---- giris yolu + kapi
        for i = 0, 11 do Y.add((f() - 0.5) * 1.6, -0.6 + f() * 0.2, 96 + i * 11, 17, 2, 10.6, sk(i % 2 == 0 and T3 or TS, 0.16), RY(f() * 6 - 3), {n = i % 2 == 0 and ST or CO}); if i % 3 == 1 then for _, u in ipairs({1, -1}) do o8(u * 12, 4, 96 + i * 11, 4, 8, T2, {n = ST}); Y.add(u * 12, 9.6, 96 + i * 11, 2.4, 3.6, 2.4, {255, 150, 40}, RY(45), {n = NE}) end end end
        for _, u in ipairs({1, -1}) do for q = 0, 5 do Y.add(u * (17 - q * 0.4), 4 + q * 7.2, 186, 13 - q * 0.6, 7.3, 14 - q, sk(q % 2 == 0 and TS or T3, 0.14), RY(q * 3), {n = q % 2 == 0 and ST or CO}); if q % 2 == 1 then Y.add(u * (17 - q * 0.4), 4 + q * 7.2, 193.4 - q * 0.5, 6, 5, 1, q == 3 and KIR or TUR, nil, {n = PL}) end end end; for q = 0, 2 do Y.add(0, 45 + q * 6, 186, 50 - q * 9, 6.2, 13 - q * 2, q == 1 and KIR or T3, nil, {n = q == 1 and BR or ST}) end; Y.add(0, 51, 193.4, 9, 9, 2, ALT, RZ(45), {n = GO}); Y.add(0, 51, 194.4, 4.6, 4.6, 1.4, {90, 255, 220}, RZ(45), {n = NE}); for q = 1, 14 do local L = 6 + f() * 16; Y.add((f() - 0.5) * 40, 42 - L / 2, 193 + f() * 2, 1 + f(), L, 0.8, sk({80, 134, 56}, 0.3), nil, {n = GR}) end
        -- ---- tuylu yilan
        local Y1, Y2, Y3 = {32, 130, 116}, {24, 98, 104}, {214, 190, 120}; local TU = {{196, 34, 44}, {230, 70, 50}, {150, 24, 44}, {48, 160, 90}, {240, 170, 50}}
        for j = 0, NS do local C = j == 0 and parca3(0, 0.35) or parca3(-j * SA - 6); local k = Y.har(0, 0, 0, {u = 1, r = 1400}); Y.h[k].p = {C.Position.X, C.Position.Y, C.Position.Z}; local o, n = {k = k, cc = 0}, {k = k, cc = 0, n = NE}; Y.T = C; P.gov[j] = {k = k, R0 = C}
            if j == 0 then local s = {k = k}   -- bas: ustu duz, binilir
                Y.add(0, 0, 2, 24, 13, 26, Y1, nil, s); Y.add(0, -0.6, 18, 18, 9, 13, Y2, RX(4), s); Y.add(0, -0.4, 27, 13, 7, 9, Y1, RX(6), s); Y.add(0, -0.6, 33, 9, 5, 6, Y3, RX(10), s); Y.add(0, 4.4, 18, 9, 4, 20, Y3, RX(12), s); Y.add(0, 6.6, 12, 6, 3, 8, ALT, RX(12) * RY(45), s); Y.add(0, 2.4, 33.6, 5, 3, 5, KIR, RX(20) * RY(45), s)
                for _, u in ipairs({1, -1}) do Y.add(u * 10.5, 6.4, 18, 10, 0.8, 5, ALT, nil, s); kir(V3(u * 13, -1, -4), V3(u * 7.4, -1.6, 31), 3, 6.4, Y2, o); kir(V3(u * 12.6, 4, 3), V3(u * 5.4, 3, 34), 2.4, 2, KIR, o); for q = 0, 5 do Y.add(u * (12.8 - q * 1.1), -2 + (q % 2) * 2.6, 2 + q * 4.6, 1.6, 3.2, 3.2, ({TUR, Y3, KIR})[q % 3 + 1], RX(45) * RY(0), o) end; kir(V3(u * 8, 6, 2), V3(u * 15, 21, -12), 3, 3, KRE, o); kir(V3(u * 15, 21, -12), V3(u * 12, 31, -24), 1.9, 1.9, ALT, o) end Y.add(0, 7, 0, 18, 1.4, 20, {150, 52, 44}, nil, s); Y.add(0, 7.6, 9.8, 19, 2.6, 1.6, ALT, nil, s)
                for _, u in ipairs({1, -1}) do Y.add(u * 11.4, 3.6, 11, 3, 5, 7, {255, 240, 150}, RY(u * 10), n); Y.add(u * 12.6, 3.6, 12, 1.4, 5.4, 2, {20, 20, 26}, RY(u * 10), o); Y.add(u * 11.4, 7.4, 10.6, 5.6, 2.4, 12, Y3, RZ(u * -18) * RY(u * 8), o); Y.add(u * 2.8, 0.6, 36, 1.8, 1.4, 1, SIY, nil, o); for q = 0, 4 do Y.add(u * (8.6 - q * 1.1), -6.4 - (q == 4 and 2 or 0), 14 + q * 4.6, 1.7, q == 4 and 9 or 4, 1.7, {252, 248, 232}, RY(45), o) end
                    Y.add(u * 9.2, 9.4, -0.6, 0.8, 4, 17, ALT, nil, s); for q = 0, 2 do Y.add(u * 13, -2 + q * 4, -4, 1.6, 6 - q, 6 - q, ({ALT, TUR, KIR})[q + 1], RX(45), o) end end
                for q = 0, 26 do local a = -2.35 + q * 4.7 / 26; local L = 25 + (q % 3) * 6; local b = V3(sin(a) * 11, cos(a) * 7.4, -9); kir(b, b + V3(sin(a) * L, cos(a) * L * 0.9, -13 - q % 2 * 5), 4.6, 0.9, TU[q % 5 + 1], o, 0, V3(0, 0, 1)); if q % 2 == 0 then kir(b + V3(0, 0, -1.4), b + V3(sin(a) * L * 0.66, cos(a) * L * 0.6, -5), 4, 0.8, TU[(q + 2) % 5 + 1], o, 0, V3(0, 0, 1)); Y.add(b.X + sin(a) * L, b.Y + cos(a) * L * 0.9, b.Z - 13 - q % 2 * 5, 2, 2, 2, ALT, RX(45), n) end end
                Y.add(0, -5, 16, 13, 2, 26, {120, 30, 40}, nil, o)
                local kc = Y.har(0, -4, 0, {u = 1, r = 1400}); P.cene = kc; local oc = {k = kc, cc = 0}; Y.add(0, -9.4, 15, 17, 4, 28, Y2, nil, oc); Y.add(0, -7.2, 15, 12, 1, 24, {190, 50, 70}, nil, oc); for _, u in ipairs({1, -1}) do for q = 0, 3 do Y.add(u * 7, -5.8, 13 + q * 4.4, 1.5, 3.4, 1.5, {252, 248, 232}, RY(45), oc) end end; Y.add(0, -6.4, 32, 2.4, 0.8, 14, {240, 40, 70}, nil, oc); for _, u in ipairs({1, -1}) do Y.add(u * 1.6, -6.4, 41, 1.2, 0.7, 7, {240, 40, 70}, RY(u * 20), oc) end
            else local g = j < 3 and 0.86 or j < 14 and 1.05 or 1.05 - (j - 13) * 0.082; local w = 19 * g; Y.add(0, 0, 0, w, w * 0.84, SA + 1.6, j % 2 == 0 and Y1 or Y2, nil, o); Y.add(0, 0, 0, w * 0.84, w, SA + 0.8, j % 2 == 0 and Y2 or Y1, nil, o); Y.add(0, -w * 0.42, 0, w * 0.66, w * 0.28, SA + 1, Y3, nil, o); for _, u in ipairs({1, -1}) do Y.add(u * w * 0.5, w * 0.06, 0, 1, w * 0.34, w * 0.34, j % 2 == 0 and ALT or KIR, RX(45), o); if j % 3 == 0 then Y.add(u * w * 0.53, w * 0.06, 0, 0.8, 1.8, 1.8, {90, 255, 220}, RX(45), n) end; kir(V3(u * w * 0.34, w * 0.4, 2), V3(u * w * 0.82, w * 0.86, -9), 4 * g, 0.8, TU[(j + (u == 1 and 1 or 2)) % 5 + 1], o); kir(V3(u * w * 0.46, w * 0.2, 2), V3(u * w * 1.02, w * 0.42, -8), 3.6 * g, 0.8, TU[(j + 3) % 5 + 1], o) end; for q = 0, 1 do kir(V3(0, w * 0.44, 4 - q * 6), V3(0, w * 0.98, -5 - q * 6), 3.6 * g, 1, TU[(j * 2 + q) % 5 + 1], o, 0, V3(1, 0, 0)) end
                if j == 4 then P.kan = {}; for _, u in ipairs({1, -1}) do local kk = Y.har(u * w * 0.62, 3, 0, {u = 1, r = 1400}); P.kan[#P.kan + 1] = {k = kk, u = u, x = u * w * 0.62}; local oo = {k = kk, cc = 0}; kir(V3(u * 13, 3, 0), V3(u * 44, 12, 2), 4, 4, Y1, oo); kir(V3(u * 44, 12, 2), V3(u * 70, 8, -6), 3, 3, Y2, oo); for q = 0, 10 do local t = q / 10; local b = V3(u * (15 + t * 54), 3 + (t < 0.55 and t / 0.55 * 9 or 9 - (t - 0.55) * 9), 1 - t * 6); kir(b, b + V3(u * (4 + t * 16), -5 - t * 3, -34 + abs(t - 0.4) * 12), 6.4, 0.9, TU[q % 5 + 1], oo); if q % 2 == 0 then kir(b + V3(0, 1, 0), b + V3(u * (3 + t * 9), -1, -18), 6, 0.9, q % 4 == 0 and {52, 160, 100} or ALT, oo) end end end end
                if j == NS then for q = -3, 3 do kir(V3(0, 0, -4), V3(q * 7, 4, -28 + abs(q) * 4), 3.6, 0.8, TU[(q + 3) % 5 + 1], o) end end end
            Y.T = I0 end
        -- ---- gunes diski (son)
        do local gy = TY + 100; local k = Y.har(0, gy, PZ, {u = 1, r = 1600}); P.gun = k; P.gy = gy; local o = {k = k}; for q = 0, 3 do Y.add(0, gy, PZ, 40, 40 * 0.4142, 4, ALT, RZ(q * 45), o); Y.add(0, gy, PZ + 2.2, 26, 26 * 0.4142, 0.6, {255, 236, 140}, RZ(q * 45), {k = k, n = NE}) end; for q = 0, 15 do local a = q * pi / 8; Y.add(sin(a) * 28, gy + cos(a) * 28, PZ, 4, q % 2 == 0 and 18 or 11, q % 2 == 0 and 0.8 or 2.4, q % 2 == 0 and {255, 170, 40} or KIR, RZ(-math.deg(a)), {k = k, n = q % 2 == 0 and NE or nil}) end end
        for i = 1, 10 do local a = i * 0.63; local y, r = 14 + (i * 17) % 40, 50 + (i * 31) % 90; local v = pol(a, r, y); local k = Y.har(0, y, 0, {r = 800, w = (i % 2 == 0 and 1 or -1) * (8 + i % 4 * 3), a = {0, 1, 0}, e = {0, 4, 0}, s = 4 + i % 3}); Y.add(v.X, v.Y, v.Z, 1.5, 1.5, 1.5, i % 2 == 0 and {255, 230, 110} or {120, 255, 200}, RX(45) * RZ(45), {k = k, n = NE, cc = 0}) end
        for k, h in ipairs(Y.h) do P.rest[k] = h.p end
        P.gir = {0, 3, 200}
        K.bol()
        return {blocks = Y.b, har = Y.h, gir = P.gir, oyun = P}
    end
    -- 7 ates; yilan meydana iner, sirtina binilir, tur atip geri gelir
    D.oyunlar.Gizli3 = function(M, P, W, o)
        local G = sahneOyun(M, P, W, o); local poz = G.poz; local yan, n, son, sa, a1, b1, ck = {}, 0, nil, 0, nil, nil, nil; local DUR, TUR = 12, UZ / 27
        local AT = {{255, 96, 20}, {255, 160, 40}, {255, 60, 20}}
        local function ates(i, k) for q, b in ipairs(P.run[i].b) do G.boya({b}, AT[(q - 1) % 3 + 1], k) end end
        G.tasYak = function(i) if yan[i] or not P.run[i] then return end
            yan[i] = true; n = n + 1; ates(i); G.yaz(L_("Ate\u{015F} yand\u{0131}  ", "Fire lit  ", "Fuego encendido  ") .. n .. "/7", 5); log("GIZLI3 | ates " .. i .. " | " .. n .. "/7")
            if n >= 7 then son = sa; for q, b in ipairs(P.isik) do G.boya({b}, q % 3 == 0 and {90, 255, 220} or {255, 170, 50}) end; G.yaz(L_("G\u{00DC}NE\u{015E} DO\u{011E}UYOR!", "THE SUN IS RISING!", "\u{00A1}SALE EL SOL!"), 12) end end
        G.bastan = function() for i = 1, 7 do if yan[i] then ates(i, 0.28) end end; if son then for _, b in ipairs(P.isik) do G.boya({b}, {255, 160, 50}, 0.4) end end; yan, n, son = {}, 0, nil; G.yaz(L_("Ate\u{015F}ler s\u{00F6}nd\u{00FC}", "The fires went out", "Los fuegos se apagaron"), 3) end
        local function yer(t) local u = t % (DUR + TUR); if u < DUR then return 0, u end; local q = (u - DUR) / TUR; q = q < 0.1 and 5 * q * q / 0.9 or q > 0.9 and 1 - 5 * (1 - q) ^ 2 / 0.9 or (q - 0.05) / 0.9; return q * UZ, u end
        G.durum = function() local s, u = yer(sa); return {n = n, son = son, s = s, u = u, dur = u < DUR} end
        G.kare = function(now, dt) if M.pau then return end
            sa = sa + dt; local s, u = yer(sa); local uc = u >= DUR
            for j, e in pairs(P.gov) do local C = j == 0 and parca3(s, 0.35) or parca3(s - j * SA - 6); if j > 0 then local g = min(1, j / 6); C = C * CFrame.new(1.6 * g * sin(sa * 1.5 - j * 0.55), 1.2 * g * sin(sa * 1.1 - j * 0.4), 0) else C = C * CFrame.new(0, uc and 0 or 0.4 * sin(sa * 1.4), 0) end; poz(e.k, C, e.R0)
                if j == 0 then local q = CFrame.new(0, -4, 0); local ac = uc and 5 + 4 * sin(sa * 2) or (u > 2 and u < 4.4) and 24 * sin((u - 2) / 2.4 * pi) or 2; poz(P.cene, C * q * CFrame.Angles(math.rad(ac), 0, 0) * q:Inverse(), e.R0) end
                if j == 4 then for _, w in ipairs(P.kan) do local q = CFrame.new(w.x, 3, 0); poz(w.k, C * q * CFrame.Angles(0, 0, math.rad(w.u * (uc and 8 + 24 * sin(sa * 2.6) or 38 + 3 * sin(sa * 1.2)))) * q:Inverse(), e.R0) end end end
            local g = son and min(1, (sa - son) / 6) or 0; g = g * g * (3 - 2 * g); poz(P.gun, CFrame.new(0, P.gy - 118 * (1 - g) + 2 * sin(sa * 0.8) * g, -236) * CFrame.Angles(0, 0, sa * 0.5) * CFrame.new(0, -P.gy, 236), I0); G.ucKare(dt) end
        G.tik = function(now) G.boyaGonder(now); for _, q in ipairs(M.pp) do local l = G.Wi * q.pos; for i, e in pairs(P.run) do if not yan[i] then local d = l - e.p; if d.X * d.X + d.Z * d.Z < 100 and d.Y > -2 and d.Y < 22 then G.tasYak(i) end end end end end
        a1, b1, ck = G.pencere("Gizli3", L_("BA\u{015E}TAN", "RESTART", "DE NUEVO"), function() G.bastan() end); ck.BackgroundColor3 = Color3.fromRGB(255, 150, 50)
        G.ciz = function(now) local s, u = yer(sa); a1.Text = L_("Ate\u{015F} ", "Fires ", "Fuegos ") .. n .. "/7   |   " .. (u < DUR and L_("Y\u{0131}lan meydanda ", "Serpent on the plaza ", "Serpiente en la plaza ") .. math.ceil((DUR - u) / (P.zaman or 1)) or L_("Y\u{0131}lan ", "Serpent ", "Serpiente ") .. math.ceil((DUR + TUR - u) / (P.zaman or 1))) .. L_(" sn", " s", " s"); ck.Size = UDim2.new(n / 7, 0, 1, 0)
            b1.Text = now < (G.msgT or 0) and G.msg or u < DUR and L_("Y\u{0131}lan\u{0131}n ba\u{015F}\u{0131}na binebilirsin!", "You can ride on its head!", "\u{00A1}Puedes subir a su cabeza!") or son and L_("Tap\u{0131}na\u{011F}\u{0131}n \u{00FC}st\u{00FC}ne bak", "Look above the temple", "Mira sobre el templo") or L_("Ate\u{015F}ler: 4 meydan, 2 dev y\u{00FC}z, 1 tepe", "Fires: 4 plaza, 2 giant faces, 1 top", "Fuegos: 4 plaza, 2 caras, 1 cima") end
        return G
    end
    -- ZM
    -- ===== BOYLAR: ayni sahne k kat. Oyun kodu kendi olcusunde calisir; cevirme yalniz burada =====
    do
        local HB = {_k = 0.65, _d = 1.5}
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
        for _, ad in ipairs({"gizli3"}) do local f = D.uretici[ad]; for son, k in pairs(HB) do D.uretici[ad .. son] = function(t, o) return buyut(f(t, o), k, k > 1 and 1 / k or 1) end end end
        local oy = D.oyunlar.Gizli3
        D.oyunlar.Gizli3 = function(M, P, W, o)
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
-- SON Gizli3
