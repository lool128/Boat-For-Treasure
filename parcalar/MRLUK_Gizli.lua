-- MRLUK_Gizli surum=5 api=1
-- Placer bunu kendisi indirir ve calistirir; tek basina calismaz
local A = ...
if type(A) ~= "table" or A.api ~= 1 then return end
local GENV, LP, gui, log, notify, corner = A.GENV, A.LP, A.gui, A.log, A.notify, A.corner
local D, L_ = A.X.D, A.X.L
local R_ = D.arac
if not R_ then error("MRLUK_Labirent eski: yenisi gerekli") end
local yapi, rng, RX, RY, RZ, disk, silx, serit, ton, dikit, kemik, kafatasi, NE, PO, IB, WB, GB, OB, SB, KB, KY, MT, AC, KZ, SR_, SY, KEM = R_.yapi, R_.rng, R_.RX, R_.RY, R_.RZ, R_.disk, R_.silx, R_.serit, R_.ton, R_.dikit, R_.kemik, R_.kafatasi, R_.NE, R_.PO, R_.IB, R_.WB, R_.GB, R_.OB, R_.SB, R_.KB, R_.KY, R_.MT, R_.AC, R_.KZ, R_.SR, R_.SY, R_.KEM
do
    -- ===== GIZLI YAPI =====
    local pi, sin, cos, floor, max, min, sqrt, exp = math.pi, math.sin, math.cos, math.floor, math.max, math.min, math.sqrt, math.exp
    local V3, I0 = Vector3.new, CFrame.new()
    local W_, G_, I_, S_, O_, M_, GL, KU = "WoodBlock", "GrassBlock", "IceBlock", "StoneBlock", "ObsidianBlock", "MarbleBlock", "GlassBlock", "SandBlock"
    local MV = {   -- 1 ilkbahar (+z), 2 yaz (+x), 3 sonbahar (-z), 4 kis (-x)
        {y = {{255, 176, 208}, {246, 146, 192}, {255, 208, 226}, {238, 126, 178}}, c = {255, 70, 170}, z = {{150, 196, 112}, {166, 206, 126}, {236, 178, 206}}},
        {y = {{74, 164, 72}, {98, 188, 78}, {54, 138, 66}, {124, 204, 88}}, c = {255, 220, 50}, z = {{92, 166, 68}, {106, 180, 76}, {82, 152, 62}}},
        {y = {{232, 122, 40}, {208, 78, 36}, {246, 170, 52}, {186, 56, 34}}, c = {255, 120, 20}, z = {{186, 132, 62}, {200, 148, 70}, {170, 108, 50}}},
        {y = {{226, 238, 250}, {194, 216, 240}, {168, 196, 230}, {240, 248, 255}}, c = {70, 215, 255}, z = {{230, 238, 246}, {214, 226, 240}, {240, 246, 252}}},
    }
    local KB1, KB2, KB3, AC1, YOL, TAS = {92, 62, 44}, {76, 50, 37}, {110, 76, 52}, {150, 108, 70}, {196, 188, 176}, {112, 108, 118}
    local ALT, ISIK = {236, 190, 78}, {120, 255, 220}
    local RUN = {{255, 90, 190}, {255, 215, 50}, {255, 110, 30}, {80, 215, 255}, {130, 255, 110}, {190, 110, 255}, {255, 250, 220}}
    local function pol(a, r, y) return V3(sin(a) * r, y or 0, cos(a) * r) end
    local function yon(p, d, up)   -- z ekseni d boyunca
        local z = d.Unit; up = up or V3(0, 1, 0); if math.abs(z:Dot(up)) > 0.98 then up = V3(1, 0, 0) end
        local x = up:Cross(z).Unit; local y = z:Cross(x)
        return CFrame.new(p.X, p.Y, p.Z, x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z)
    end
    local function govR(y) return 20 + 22 * exp(-y / 38) end
    local function merR(y) return govR(y + 6) - 9.4 end   -- merdivenin orta cizgisi
    D.uretici.gizli = function(tohum)
        local Y = yapi(); local R = rng(tohum); local f = R.f
        local P = {oy = "Gizli", cic = {{}, {}, {}, {}}, run = {}, rest = {}, kel = {}, ates = {}, kris = {}, tohum = tohum}
        local function A(cf, a, b, c, col, o) local T0 = Y.T; Y.T = T0 * cf; Y.add(0, 0, 0, a, b, c, col, nil, o); Y.T = T0 end   -- icinde bulundugu cerceveye gore
        local function kir(p, q, w, h, col, o, rol, up) local d = q - p; A(yon((p + q) / 2, d, up) * RZ(rol or 0), w, h, d.Magnitude + w * 0.25, col, o) end
        local function dal(p, q, r, col, o) kir(p, q, r * 1.8, r * 1.8, col, o, 0); kir(p, q, r * 1.8, r * 1.8, col, o, 45) end
        local function sk(c, d) local t = 1 + (f() - 0.5) * (d or 0.16); return ton(c, t) end
        local function sec(l) return l[R.i(1, #l)] end
        local function mev(a, k) return floor((math.deg(a) + 45 + (f() - 0.5) * (k or 40)) / 90) % 4 + 1 end
        local function o8(x, y, z, w, h, col, o) Y.add(x, y, z, w, h, w, col, nil, o); Y.add(x, y, z, w, h, w, col, RY(45), o) end
        local function in_(cf, fn) local T0 = Y.T; Y.T = cf; fn(); Y.T = I0; Y.T = T0 end
        -- ---- yaprak kumesi: ici bos, disa bakan yastiklar
        local function kume(c, r, m, n, cicek)
            for i = 0, n - 1 do
                local v = 1 - 2 * (i + 0.5) / n; if v > -0.86 then
                    local a = i * 2.39996 + r; local q = sqrt(1 - v * v); local d = V3(cos(a) * q, v, sin(a) * q); local w = r * (0.86 + f() * 0.3)
                    local mm = MV[type(m) == "function" and m(c + d * r) or m]; local k = v < -0.2 and 0.72 or v < 0.35 and 0.9 or 1.06
                    A(yon(c + V3(d.X * r, d.Y * r * 0.74, d.Z * r), d) * RZ(f() * 90), w, w, r * 0.26, ton(sec(mm.y), k), {n = mm == MV[2] and G_ or nil})
                end
            end
            for _ = 1, cicek or 0 do
                local a, v = f() * 2 * pi, f() * 1.5 - 0.8; local q = sqrt(max(0, 1 - v * v)); local d = V3(cos(a) * q, v, sin(a) * q); local m1 = type(m) == "function" and m(c + d * r) or m; local w = 2 + f() * 1.4
                A(yon(c + V3(d.X * r * 1.13, d.Y * r * 0.88, d.Z * r * 1.13), d) * RZ(45), w, w, 1.6, ton(MV[m1].c, 0.42), {n = NE}); local l = P.cic[m1]; l[#l + 1] = #Y.b
            end
        end
        local function lamba(p, c, h) o8(p.X, p.Y + 0.6, p.Z, 2.6, 1.2, TAS, {n = S_}); Y.add(p.X, p.Y + h / 2, p.Z, 0.9, h, 0.9, KB2); Y.add(p.X, p.Y + h + 1.2, p.Z, 2, 2.4, 2, c, RY(45), {n = NE}); Y.add(p.X, p.Y + h + 2.8, p.Z, 3.4, 0.8, 3.4, KB2, RY(45)); Y.add(p.X, p.Y + h + 3.5, p.Z, 1.8, 0.8, 1.8, ALT, RY(45)) end
        local function mantar(p, h, c, isi) local r = h * 0.62
            Y.add(p.X, p.Y + h * 0.4, p.Z, h * 0.2, h * 0.8, h * 0.2, {236, 226, 206}, RZ(3)); o8(p.X, p.Y + h * 0.72, p.Z, h * 0.36, h * 0.05, {250, 240, 220})
            for i, e in ipairs({{2, 0.14, 0.82, 0.8}, {1.66, 0.14, 0.95, 1}, {1.05, 0.12, 1.07, 1.15}}) do o8(p.X, p.Y + h * e[3], p.Z, r * e[1], h * e[2], ton(c, e[4])) end
            o8(p.X, p.Y + h * 0.745, p.Z, r * 1.55, h * 0.02, isi, {n = NE})
            for i = 0, 4 do local a = i * 1.257 + h; Y.add(p.X + sin(a) * r * 0.62, p.Y + h * 1.03, p.Z + cos(a) * r * 0.62, h * 0.12, h * 0.06, h * 0.12, {255, 246, 230}, RY(i * 31)) end
        end
        local function kristal(p, n, h, c) for i = 1, n do local a = i * 2 * pi / n + f(); local e = i == 1 and 0 or 14 + f() * 22; in_(CFrame.new(p.X + sin(a) * (i > 1 and h * 0.16 or 0), p.Y - 0.5, p.Z + cos(a) * (i > 1 and h * 0.16 or 0)) * RY(math.deg(a)) * RX(e), function() local L = h * (i == 1 and 1 or 0.4 + f() * 0.3); Y.add(0, L * 0.36, 0, L * 0.17, L * 0.72, L * 0.17, ton(c, 0.75), RY(45), {n = i % 2 == 0 and I_ or nil}); Y.add(0, L * 0.8, 0, L * 0.1, L * 0.4, L * 0.1, c, RY(45), {n = NE}) end) end end
        -- ---- ada: ust kareler + toprak + sivrilen kaya
        local function ada(c, r, kare, mf, dip)
            local n = floor(r / kare) + 1
            for i = -n, n do for j = -n, n do local x, z = i * kare, j * kare; local d = sqrt(x * x + z * z); local a = math.atan2(c.X + x, c.Z + z)
                if d < r - kare * 0.3 + sin(math.atan2(x, z) * 5 + r) * kare * 0.35 then
                    local m = mf or mev(a, 30); local e = f() * 0.35
                    Y.add(c.X + x, c.Y - 1.5 - e, c.Z + z, kare, 3, kare, sk(sec(MV[m].z), 0.08), nil, {n = m == 4 and M_ or m == 2 and G_ or nil})
                    if d > r - kare * 1.9 then local w, h1 = kare * (0.8 + f() * 0.35), 11 + f() * 5; Y.add(c.X + x * 0.985, c.Y - 3 - h1 * 0.5 - f() * 1.5, c.Z + z * 0.985, w, h1, w, sk(m == 4 and {150, 160, 180} or {104, 82, 66}, 0.2), RY(f() * 40)) end
                end
            end end
            local L = {{0.86, -13, 1.55}, {0.68, -27, 1.6}, {0.48, -42, 1.55}, {0.28, -58, 1.4}, {0.1, -74, 1}}
            for li, e in ipairs(L) do local rr, w = r * e[1], kare * e[3]; local nn = max(1, floor(2 * pi * rr / (w * 0.8))); local yy = c.Y + e[2] * dip; local hh = 20 * dip
                for i = 1, nn do local a = i * 2 * pi / nn + li; local q = w * (0.95 + f() * 0.4); local h1 = hh * (0.9 + f() * 0.3); Y.add(c.X + sin(a) * (rr - w * 0.4), min(yy + (f() - 0.5) * 6, c.Y - 3.6 - h1 * 0.5 - q * 0.12), c.Z + cos(a) * (rr - w * 0.4), q, h1, q * 0.8, sk(li % 2 == 0 and {88, 78, 84} or {100, 88, 90}, 0.22), RY(math.deg(a) + f() * 20) * RX(-14)) end
            end
            for i = 1, floor(r / 9) do local a, q = f() * 2 * pi, r * (0.2 + f() * 0.6); local m = mf or mev(a, 20); local h = r * (0.12 + f() * 0.16)
                in_(CFrame.new(c.X + sin(a) * q, c.Y - dip * (74 - 60 * q / r) + 8, c.Z + cos(a) * q) * RX(180 + f() * 20 - 10), function() Y.add(0, h * 0.4, 0, h * 0.24, h * 0.8, h * 0.24, ton(MV[m].c, 0.7), RY(45), {n = I_}); Y.add(0, h * 0.95, 0, h * 0.12, h * 0.4, h * 0.12, MV[m].c, RY(45), {n = NE}) end) end
        end
        -- ---- kopru: iki ucu ayri yukseklikte, sarkan
        local function kopru(p, q, w, sar, c, isi)
            local L = (q - p).Magnitude; local n = max(3, floor(L / 4.2)); local d = (q - p); local yt = V3(d.X, 0, d.Z).Unit; local x = V3(yt.Z, 0, -yt.X)
            local function at(t) return p + d * t - V3(0, sin(pi * t) * sar, 0) end
            for i = 0, n - 1 do local t = (i + 0.5) / n; A(yon(at(t), at(t + 0.02) - at(t - 0.02)), w, 0.7, L / n * 0.86, sk(c, 0.2), {n = W_}) end
            local m = max(2, floor(L / 11)); for _, s in ipairs({1, -1}) do for i = 0, m do local b = at(i / m) + x * (s * w * 0.5); Y.add(b.X, b.Y + 2, b.Z, 0.6, 4.4, 0.6, KB2); if i % 2 == 0 then Y.add(b.X, b.Y + 4.6, b.Z, 1, 1, 1, isi, RY(45), {n = NE}) end if i > 0 then local a = at((i - 1) / m) + x * (s * w * 0.5); kir(a + V3(0, 3.8, 0), b + V3(0, 3.8, 0), 0.35, 0.35, {206, 180, 130}); kir(a + V3(0, 1.8, 0), b + V3(0, 1.8, 0), 0.25, 0.25, {206, 180, 130}) end end end
        end
        local function rune(cf, i)   -- dikili tas + isaret
            in_(cf, function()
                o8(0, 0.5, 0, 9, 1, TAS, {n = S_}); o8(0, 1.3, 0, 7, 0.6, ton(TAS, 1.25), {n = M_}); Y.add(0, 7, 0, 5, 11, 2.6, ton(TAS, 0.8), nil, {n = S_}); Y.add(0, 13, 0, 3.6, 3.6, 2.4, ton(TAS, 0.8), RZ(45), {n = S_})
                for _, s in ipairs({1, -1}) do Y.add(s * 2.7, 6.6, 0, 0.7, 10, 3, ALT) end
                local c, l = ton(RUN[i], 0.35), {}; local function g(x, y, a, b, r) for _, s in ipairs({1, -1}) do Y.add(x * s, y, s * 1.45, a, b, 0.4, c, RZ((r or 0) * s), {n = NE}); l[#l + 1] = #Y.b end end
                g(0, 7, 0.7, 6.6); if i % 2 == 1 then g(0.9, 9, 0.6, 2.8, -45) end if i % 3 ~= 0 then g(-0.9, 5.4, 0.6, 2.8, -45) end if i > 3 then g(0, 7.2, 3, 0.6) end g(0, 11.6, 1.3, 1.3, 45)
                P.run[i] = {p = Y.T.Position, b = l}
            end)
        end
        local DON = {}; local function don(p, h) local k = Y.har(p.X, p.Y, p.Z, h); DON[#DON + 1] = k; return k end

        -- ===== 1) ana ada + dort mevsim adasi =====
        local RA, MA = 188, 304
        ada(V3(0, 0, 0), RA, 21, nil, 1.5)
        local MC = {}; for i = 1, 4 do local a = (i - 1) * pi / 2; MC[i] = pol(a, MA, ({-6, 4, 10, 2})[i]); ada(MC[i], 64, 14, i, 0.62) end
        for i = 1, 4 do local a = (i - 1) * pi / 2; local d = pol(a, 1); local x = V3(d.Z, 0, -d.X); local h = MC[i].Y
            kopru(d * (RA - 12) + V3(0, 0.3, 0), d * (MA - 45) + V3(0, h + 0.3, 0), 11, 3, AC1, MV[i].c)
            for q = 0, 6 do local r = 56 + q * 19; if q > 0 or i > 1 then A(CFrame.new(d.X * r, 0.25, d.Z * r) * RY((i - 1) * 90), 12, 0.7, 17.6, sk(YOL, 0.1), {n = M_}) end; for _, s in ipairs({1, -1}) do local p = d * r + x * (s * 7); A(CFrame.new(p.X, 0.35, p.Z) * RY((i - 1) * 90), 0.7, 0.7, 17.4, ton(MV[i].c, 0.85), {n = NE}); if q % 2 == 1 then lamba(p + x * (s * 3), MV[i].c, 10) end end end
            -- kapi: iki egik sutun, ustte kemer
            for _, u in ipairs({RA - 14, MA - 52}) do local yb = u > RA and h or 0
                for _, s in ipairs({1, -1}) do local b = d * u + x * (s * 11) + V3(0, yb, 0); o8(b.X, b.Y + 1.4, b.Z, 6, 2.8, TAS, {n = S_}); kir(b + V3(0, 2, 0), b + V3(0, 22, 0) - x * (s * 1.4), 3.4, 3.4, KB1, {n = W_}); kir(b + V3(0, 21, 0) - x * (s * 1.4), b + V3(0, 29, 0) - x * (s * 7), 3, 3, KB1, {n = W_}); Y.add(b.X, b.Y + 9, b.Z, 4.2, 0.8, 4.2, ALT, RY(45)) end
                kir(d * u - x * 8 + V3(0, yb + 29, 0), d * u + x * 8 + V3(0, yb + 29, 0), 3, 3, KB1, {n = W_}); for q = -2, 2 do local b = d * u + x * (q * 4.4) + V3(0, yb + 31 - math.abs(q) * 1.2, 0); A(CFrame.new(b.X, b.Y, b.Z) * RY(q * 22), 6, 3, 6, sec(MV[i].y)) end; local b = d * u + V3(0, yb + 25.4, 0); A(CFrame.new(b.X, b.Y, b.Z) * RY((i - 1) * 90) * RZ(45), 2.6, 2.6, 1.4, MV[i].c, {n = NE})
            end
        end
        -- ===== 2) govde: burgulu, ici bos =====
        local GH, NG = 300, 18
        local KAPI = {{0, 0, 30, 0.36}, {15 - 4 * pi, 119, 136, 0.36}}   -- aci, alt, ust, yari genislik
        local function acik(a, y0, y1) for _, k in ipairs(KAPI) do local d = (a - k[1] + pi) % (2 * pi) - pi; if y1 > k[2] and y0 < k[3] and math.abs(d) < k[4] then return true end end end
        for j = 0, 23 do local y0 = j * 12.5; local y1 = y0 + 12.5; local r0, r1 = govR(y0) - 2, govR(y1) - 2
            for i = 0, NG - 1 do local a = i * 2 * pi / NG + (j % 2) * 0; if not acik(a, y0 + 0.5, y1 - 0.5) then local p, q = pol(a, r0, y0), pol(a, r1, y1); local w = 2 * max(r0, r1) * math.tan(pi / NG) * 1.08; A(yon((p + q) / 2, q - p, pol(a, 1)), w, 3, (q - p).Magnitude + 0.6, sk(j % 3 == 0 and KB2 or KB1, 0.14), {n = W_}) end end
        end
        for i = 0, 10 do local a0 = i * 2 * pi / 11 + 0.29; local p; local kal = 3.4 + (i % 3) * 0.9
            for j = 0, 24 do local y = j * 12.2 - 2; local a = a0 + y * 0.0062; local q = pol(a, govR(max(0, y)) + 0.4, y); if p and not acik(a, y - 13, y) then kir(p, q, kal * 1.7 * (1 - j * 0.012), kal * 1.5, sk(i % 2 == 0 and KB3 or KB2, 0.12), {n = W_}, 45, pol(a, 1)) end; p = q end
        end
        for j = 0, 2 do local a0 = j * 2 * pi / 3 + 0.9; local p; for q = 0, 30 do local y = 6 + q * 9.2; local a = a0 - y * 0.021; local v = pol(a, govR(y) + 5.4, y); if p and not acik(a, y - 12, y + 3) and not (y < 62 and math.abs((a + pi) % (2 * pi) - pi) < 0.6) then kir(p, v, 1.1, 1.1, ton(ISIK, 0.9), {n = NE}, 0, pol(a, 1)) end; p = v end end   -- isikli damarlar
        -- kokler
        for i = 0, 11 do local a0 = floor(i / 3) * pi / 2 + ({0.52, 0.785, 1.05})[i % 3 + 1]; local L, h, bk = 66 + f() * 56, 15 + f() * 12, (f() - 0.5) * 0.36; local p
            for j = 0, 8 do local t = j / 8; local q = pol(a0 + bk * t * t, 42 + L * t, h * (1 - t) ^ 1.6 + sin(t * pi * 2.4) * 3.4 * (1 - t) - 1); if p then dal(p, q, 5.4 * (1 - t * 0.78), sk(i % 2 == 0 and KB1 or KB3, 0.1), {n = W_}); if j % 3 == 2 then local m = (p + q) / 2; Y.add(m.X, m.Y + 5.2 * (1 - t * 0.7), m.Z, 5, 1, 5, {96, 150, 70}, RY(j * 40), {n = G_}) end end; p = q end
        end
        -- yuz: agiz = kapi, gozler uyur, yaklasinca acilir
        for _, s in ipairs({1, -1}) do
            kir(V3(s * 12, 0, 37), V3(s * 13, 18, 31), 5, 5, KB3, {n = W_}); kir(V3(s * 13, 17, 31), V3(s * 7, 28, 28), 5, 5, KB3, {n = W_}); for i = 0, 2 do Y.add(s * (9.6 - i * 0.6), 6 + i * 7, 36.6 - i * 2.4, 1, 3, 1, ISIK, RZ(45), {n = NE}) end
            local gx, gy, gz = s * 9.4, 45, 26.2; in_(CFrame.new(gx, gy, gz) * RY(s * 19), function()
                Y.add(0, 0, 0, 10, 6, 3, {28, 20, 18}, RZ(s * 8)); Y.add(0, 0, 1.4, 7.4, 4.4, 1, {255, 214, 110}, RZ(s * 8), {n = NE}); Y.add(s * -0.6, 0, 2, 2.2, 4, 0.7, {30, 18, 14}); Y.add(0, 5.6, 2.6, 13, 3, 5, KB3, RZ(s * 18), {n = W_}); Y.add(0, -4.4, 2, 10.6, 1.8, 3.6, KB3, RZ(s * -10), {n = W_})
                local k = Y.har(0, 0, 4, {u = 1, r = 400}); Y.add(0, 0.2, 4, 9.6, 6, 1.1, KB2, RZ(s * 8), {k = k, n = W_}); Y.add(0, -2.6, 4.7, 9, 0.8, 0.6, KB1, RZ(s * 8), {k = k}); P.goz = P.goz or {}; P.goz[#P.goz + 1] = k end)
        end
        kir(V3(-7, 28, 28.5), V3(7, 28, 28.5), 5, 5, KB3, {n = W_}); kir(V3(0, 48, 24), V3(0, 34, 33), 5.6, 5, KB3, {n = W_}, 45); for _, s in ipairs({1, -1}) do kir(V3(s * 2.4, 34, 30.5), V3(s * 14, 37.5, 25), 2, 2, {112, 170, 80}, {n = G_}); kir(V3(s * 3, 32.6, 31), V3(s * 12, 31, 26), 2.4, 2, {96, 152, 70}, {n = G_}) end
        -- ic: zemin, merdiven, asansor
        for i = 0, 11 do local a = i * pi / 6; for q = 0, 2 do local r = 6 + q * 11 + 1; A(CFrame.new(sin(a) * r, 0.3 + i % 2 * 0.05, cos(a) * r) * RY(i * 30), 2 * (r + 5.5) * math.tan(pi / 12), 0.8 + q * 0.06, 11, sk(q == 1 and {214, 200, 176} or YOL, 0.1), {n = M_}) end; Y.add(sin(a) * 23.4, 0.95, cos(a) * 23.4, 1, 0.3, 11, ISIK, RY(i * 30 + 90), {n = NE}) end
        local AD = 0.125
        for i = 3, 186 do local y = i * 1.6 + 0.6; local a = y * AD; local r = merR(y); local w = 6.6; local v = pol(a, r, y)
            A(CFrame.new(v.X, v.Y - 0.6, v.Z) * RY(math.deg(a)), max(3.2, (r + 3) * 0.24), 1.2, w, sk(AC1, 0.14), {n = W_}); if i % 3 == 0 then local u = pol(a, r - w * 0.5 + 0.2, y + 0.15); A(CFrame.new(u.X, u.Y, u.Z) * RY(math.deg(a)), (r - 3) * 0.2, 0.5, 0.5, i % 6 == 0 and ISIK or {255, 200, 100}, {n = NE}) end end
        for i = 0, 2 do local y = 0.6 + i * 1.6 * 1; local a = (3 * 1.6 + 0.6) * AD - 0.3 * (3 - i) * 0.55; local v = pol(a, merR(3), i * 1.5 + 0.8); A(CFrame.new(v.X, v.Y, v.Z) * RY(math.deg(a)), 6, 1.5, 7, AC1, {n = W_}) end
        do local k = don(V3(0, 1, 0), {r = 700, lp = 1, a = {0, 1, 0}, k = {{0, 0, 0, 0, 0}, {5, 0, 0, 0, 0}, {14, 0, 119, 0, 0}, {20, 0, 119, 0, 0}, {33, 0, 299, 0, 0}, {39, 0, 299, 0, 0}, {56, 0, 0, 0, 0}}})
            o8(0, 1.4, 0, 9.2, 0.9, {250, 214, 232}, {k = k}); o8(0, 0.8, 0, 6, 0.6, {255, 120, 200}, {k = k, n = NE}); for i = 0, 7 do local a = i * pi / 4 + 0.39; A(CFrame.new(sin(a) * 5.2, 2.5, cos(a) * 5.2) * RY(math.deg(a)) * RX(28), 3, 3, 0.6, i % 2 == 0 and {255, 170, 212} or {250, 200, 228}, {k = k}) end end
        for _, e in ipairs({{119.4 * AD, 119.4}, {299 * AD, 299.4}}) do local r = merR(e[2]); local v = pol(e[1], (r + 3) / 2 + 2.6, e[2] + 0.3); A(CFrame.new(v.X, v.Y, v.Z) * RY(math.deg(e[1])), 5, 0.8, r - 6, AC1, {n = W_}) end
        rune(CFrame.new(-19, 0.7, -13) * RY(56), 5)
        do local a = KAPI[2][1]; local v = pol(a, 18, 119.5); A(CFrame.new(v.X, v.Y, v.Z) * RY(math.deg(a)), 8, 0.9, 10, AC1, {n = W_}); for _, s in ipairs({1, -1}) do local b = pol(a + s * 0.3, 21.6, 126.5); A(CFrame.new(b.X, b.Y, b.Z) * RY(math.deg(a)), 1.6, 15, 3, KB3, {n = W_}); Y.add(b.X + sin(a) * 1.8, 130, b.Z + cos(a) * 1.8, 1.4, 2.4, 1.4, {255, 206, 110}, RY(45), {n = NE}) end end   -- koye cikan kapi
        for i = 0, 9 do local y = 24 + i * 28; local a = y * AD + 2.2; local v = pol(a, govR(y) - 5, y); Y.add(v.X, v.Y, v.Z, 1.7, 2.6, 1.7, {255, 206, 110}, RY(45), {n = NE}); Y.add(v.X, v.Y + 1.7, v.Z, 2.6, 0.7, 2.6, KB2, RY(45)) end
        -- ===== 3) agac koyu =====
        local KY_ = 120
        for i = 0, 23 do local a = i * pi / 12; for q = 0, 1 do local r = govR(120) + 6.6 + q * 12.6; A(CFrame.new(sin(a) * r, KY_ - 0.5 - q * 0.06 - i % 2 * 0.04, cos(a) * r) * RY(i * 15), 2 * (r + 6.4) * math.tan(pi / 24), 1.2, 12.8, sk(AC1, 0.18), {n = W_}) end
            if i % 2 == 0 then local p, q = pol(a, govR(80) - 1, 84), pol(a, 44, KY_ - 1.4); kir(p, q, 2.4, 2.4, KB2, {n = W_}) end end
        local EV = {}; for i = 0, 5 do EV[i + 1] = (15 + i * 60) * pi / 180 end; local PIR = pi / 4
        local function bosluk(a, r) for _, e in ipairs(EV) do if math.abs((a - e + pi) % (2 * pi) - pi) * r < 5 then return true end end return math.abs((a - PIR + pi) % (2 * pi) - pi) * r < 6 end
        for i = 0, 47 do local a = i * pi / 24; if not bosluk(a, 46) then local v = pol(a, 46.4, KY_ + 2.2); Y.add(v.X, v.Y, v.Z, 0.7, 4.6, 0.7, KB2); local a1 = a + pi / 24; if not bosluk(a1, 46) then kir(pol(a, 46.4, KY_ + 4.2), pol(a1, 46.4, KY_ + 4.2), 0.8, 0.6, AC1, {n = W_}); kir(pol(a, 46.4, KY_ + 2), pol(a1, 46.4, KY_ + 2), 0.4, 0.4, {206, 180, 130}) end end end
        for i, a in ipairs(EV) do local c = pol(a, 88, KY_ + ({2, 5, 1, 7, 3, 6})[i]); local m = mev(a, 0); local cf = CFrame.new(c.X, c.Y, c.Z) * RY(math.deg(a) + 180)   -- yuzu govdeye (+z)
            kopru(pol(a, 45, KY_), pol(a, 73, c.Y), 6, 1.6, AC1, MV[m].c)
            for q = 0, 2 do kir(pol(a, govR(70 + q * 8) - 1, 72 + q * 6), c + pol(a + (q - 1) * 1.2, (q - 1) == 0 and 6 or 4, -1.6), 3.6 - q * 0.4, 3.6 - q * 0.4, KB1, {n = W_}, 45) end
            in_(cf, function()
                for q = 0, 7 do Y.add(0, -0.6 - (q % 2) * 0.05, 0, 31, 1.2, 31 * 0.199, sk(AC1, 0.16), RY(q * 22.5), {n = W_}) end; o8(0, -1.9, 0, 20, 1.6, KB2, {n = W_})
                for q = 0, 15 do local b = q * pi / 8; if q > 1 and q < 15 then local v = pol(b, 14.8, 2); Y.add(v.X, v.Y, v.Z, 0.7, 4, 0.7, KB2); if q < 14 then kir(pol(b, 14.8, 3.8), pol(b + pi / 8, 14.8, 3.8), 0.7, 0.5, AC1, {n = W_}) end end end
                local E = -3   -- ev biraz arkada
                for q = 0, 11 do local b = q * pi / 6; local v = pol(b, 9, 0); local W2 = 2 * 9.4 * math.tan(pi / 12)
                    if q == 0 then Y.add(0, 10.4, E + 9, W2, 2.6, 0.9, ton(MV[m].y[1], 0.8)); for _, s in ipairs({1, -1}) do Y.add(s * 2.9, 4.6, E + 9.2, 0.9, 9.4, 1.2, KB2) end Y.add(0, 9.4, E + 9.3, 6.4, 0.9, 1.3, KB2)
                    elseif q % 3 == 0 or q == 2 or q == 10 then A(CFrame.new(v.X, 2.4, E + v.Z) * RY(q * 30), W2, 4.8, 0.9, {232, 214, 182}); A(CFrame.new(v.X, 6.6, E + v.Z) * RY(q * 30), W2 * 0.8, 3.6, 0.5, {255, 206, 110}, {n = NE}); A(CFrame.new(v.X, 6.6, E + v.Z) * RY(q * 30), 0.5, 3.8, 0.9, KB2); A(CFrame.new(v.X, 10.2, E + v.Z) * RY(q * 30), W2, 3.4, 0.9, {232, 214, 182})
                    else A(CFrame.new(v.X, 6, E + v.Z) * RY(q * 30), W2, 12, 0.9, sk({232, 214, 182}, 0.08)) end end
                for q, e in ipairs({{27, 2.4, 12.6, 0.8}, {23, 2.4, 14.6, 0.95}, {17.6, 2.6, 16.8, 1.05}, {11.4, 2.8, 19.2, 1.15}, {5.6, 3.4, 21.8, 1.25}}) do for h = 0, 2 do Y.add(0, e[3], E, e[1], e[2], e[1] * 0.42, ton(MV[m].y[(q + i) % 4 + 1], e[4]), RY(h * 60 + q * 15)) end end
                Y.add(0, 24.6, E, 1.6, 2.6, 1.6, MV[m].c, RY(45), {n = NE}); Y.add(7, 16, E - 6, 3, 9, 3, TAS, nil, {n = S_}); Y.add(7, 21, E - 6, 3.8, 1, 3.8, ton(TAS, 0.7), nil, {n = S_})
                if i ~= 4 then Y.add(0, 1.6, E - 2, 4, 0.6, 4, AC1, RY(20), {n = W_}); Y.add(0, 0.8, E - 2, 1.2, 1.4, 1.2, KB2); Y.add(-5, 1, E - 3, 3.4, 1.6, 6, {240, 236, 226}); Y.add(-5, 1.9, E - 1.6, 3.6, 0.5, 3.6, MV[m].y[1]) end
            end)
            if i == 4 then rune(cf * CFrame.new(0, 0, -4) , 6) end
        end
        for _, e in ipairs({{1, 6}, {3, 4}, {5, 6}, {2, 3}}) do local a, b = EV[e[1]], EV[e[2]]; local p, q = pol(a, 88, KY_ + ({2, 5, 1, 7, 3, 6})[e[1]]), pol(b, 88, KY_ + ({2, 5, 1, 7, 3, 6})[e[2]]); local d = V3(q.X - p.X, 0, q.Z - p.Z).Unit; kopru(p + d * 15, q - d * 15, 5, 5, AC1, {255, 206, 110}) end
        -- iskele
        for i = 0, 16 do local r = 50 + i * 10.95; A(CFrame.new(sin(PIR) * r, KY_ - 0.45, cos(PIR) * r) * RY(45), 9, 1, 10.3, sk(AC1, 0.18), {n = W_}); for _, s in ipairs({1, -1}) do if i < 16 then A(CFrame.new(sin(PIR) * r, KY_ + 2.2, cos(PIR) * r) * RY(45) * CFrame.new(s * 4.4, 0, 0), 0.6, 4.4, 0.6, KB2); A(CFrame.new(sin(PIR) * r, KY_ + 4.2, cos(PIR) * r) * RY(45) * CFrame.new(s * 4.4, 0, 0), 0.6, 0.5, 10.8, AC1, {n = W_}); if i % 3 == 1 then A(CFrame.new(sin(PIR) * r, KY_ + 5.4, cos(PIR) * r) * RY(45) * CFrame.new(s * 4.4, 0, 0) * RY(45), 1.2, 1.8, 1.2, {150, 220, 255}, {n = NE}) end end end end
        for q = 0, 2 do for _, s in ipairs({1, -1}) do kir(pol(PIR, govR(60), 58 + q * 14), pol(PIR, 88 + q * 48, KY_ - 1.4) + pol(PIR + pi / 2, s * 3), 3 - q * 0.5, 3 - q * 0.5, KB1, {n = W_}, 45) end end
        -- ===== 4) dallar + yaprak =====
        local function kimin(p) return mev(math.atan2(p.X, p.Z), 34) end
        local FEN = 0
        for i = 0, 11 do local a = i * 2.39996 + 0.5; local y0 = 142 + i * 11; local L = 148 - i * 6.2; local up = 34 + (i % 3) * 9; local p, uc = nil, nil; local bk = (f() - 0.5) * 0.5
            local function at(t) return pol(a + bk * t, govR(y0) + 5 + L * t, y0 + up * (t ^ 0.7) - 14 * t * t) end
            for j = 0, 7 do local t = j / 7; local q = at(t); if p then dal(p, q, 8.6 * (1 - t * 0.74) * (1 - i * 0.022), sk(j % 2 == 0 and KB1 or KB3, 0.08), {n = W_}) end; p = q end
            for j, t in ipairs({0.4, 0.56, 0.72, 0.88}) do local s = j % 2 == 0 and 1 or -1; local b = at(t); local l = 40 - j * 4; local e = b + pol(a + s * (0.8 + f() * 0.3), l, 14 + f() * 10); local o = (b + e) / 2 + V3(0, 5, 0); dal(b, o, 3 - j * 0.3, KB1, {n = W_}); dal(o, e, 2.2 - j * 0.2, KB3, {n = W_}); kume(e + V3(0, 4, 0), 19 + f() * 7, kimin, 22, 5)
                if j <= 3 then kume(b + V3(0, 15, 0), 15 + f() * 5, kimin, 17, 3) end end
            kume(at(1) + V3(0, 6, 0), 25 + f() * 4, kimin, 28, 7)
            for j = 1, 4 do local t = 0.3 + j * 0.165; local b = at(t); local n = R.i(4, 8); local m = kimin(b); for q = 1, n do Y.add(b.X + sin(q) * 0.6, b.Y - 6 - q * 4, b.Z, 0.5, 4.2, 0.5, {92, 146, 70}, RZ(q % 2 == 0 and 9 or -9)); if q % 2 == 0 then Y.add(b.X + sin(q) * 0.6, b.Y - 5 - q * 4, b.Z + 0.9, 2.2, 1, 2.2, sec(MV[m].y), RY(q * 30)) end end; Y.add(b.X, b.Y - 9 - n * 4, b.Z, 1.8, 2.6, 1.8, ton(MV[m].c, 0.42), RY(45), {n = NE}); local l = P.cic[m]; l[#l + 1] = #Y.b end
            if i % 2 == 0 and i < 10 then local b = at(0.8) - V3(0, 5, 0); local k = don(b, {r = 420, a = {cos(a), 0, -sin(a)}, g = 13, s = 5 + i * 0.3, f = i * 0.17}); Y.add(b.X, b.Y - 9, b.Z, 0.5, 18, 0.5, {206, 180, 130}, nil, {k = k}); o8(b.X, b.Y - 18.6, b.Z, 4.4, 1, KB2, {k = k}); o8(b.X, b.Y - 21.6, b.Z, 3.2, 5, ({{255, 206, 110}, {255, 150, 210}, {130, 230, 255}})[i % 3 + 1], {k = k, n = NE}); o8(b.X, b.Y - 24.6, b.Z, 4, 1, KB2, {k = k}) end
        end
        for i = 0, 13 do local a = i * pi / 7 + 0.2; kume(pol(a, 58 + (i % 2) * 16, 268 + (i % 3) * 5), 19 + f() * 4, kimin, 22, 5) end
        -- ===== 5) tepe: gozlemevi =====
        local TY = 300
        for i = 0, 23 do local a = i * pi / 12; for q = 0, 2 do local r = 13 + q * 11.4; if not (q == 0 and math.abs((a - 296 * AD + pi) % (2 * pi) - pi) < 0.62) then A(CFrame.new(sin(a) * r, TY - 0.55 - q * 0.05 - i % 2 * 0.04, cos(a) * r) * RY(i * 15), 2 * (r + 5.6) * math.tan(pi / 24), 1.2, 11.6, sk(q == 1 and {60, 62, 104} or {78, 80, 128}, 0.12), {n = M_}) end end
            local v = pol(a, 41.6, TY + 1.5); A(CFrame.new(v.X, v.Y, v.Z) * RY(i * 15), 11.2, 3.4, 1.2, {92, 94, 146}, {n = M_}); A(CFrame.new(v.X, v.Y + 2, v.Z) * RY(i * 15), 11.4, 0.7, 1.8, ALT)
            if i % 2 == 0 then kir(pol(a, 19, TY - 22), pol(a, 40, TY - 1.4), 2.6, 2.6, KB2, {n = W_}) end; local u = pol(a + 0.06, 29.5, TY + 0.18); A(CFrame.new(u.X, u.Y, u.Z) * RY(i * 15 + 3), 7.6, 0.3, 0.5, i % 3 == 0 and ISIK or ALT, {n = NE}) end
        for i = 0, 7 do local a = i * pi / 4 + pi / 8; local b = pol(a, 40, TY); o8(b.X, b.Y + 1.2, b.Z, 5, 2.4, ALT); kir(b, pol(a, 43, TY + 24), 2.6, 2.6, {226, 226, 240}, {n = M_}); kir(pol(a, 43, TY + 23), pol(a, 36, TY + 44), 2.2, 2.2, {226, 226, 240}, {n = M_}); kir(pol(a, 36, TY + 43), pol(a, 14, TY + 60), 1.8, 1.8, ALT); local v = pol(a, 43.4, TY + 24); Y.add(v.X, v.Y, v.Z, 3.4, 3.4, 3.4, RUN[i % 7 + 1], RX(45) * RZ(45), {n = NE})
            local a1 = a + pi / 4; kir(pol(a, 36, TY + 43.6), pol(a1, 36, TY + 43.6), 1.3, 1.3, ALT); kir(pol(a, 14, TY + 60), pol(a1, 14, TY + 60), 1.3, 1.3, ALT) end
        in_(CFrame.new(0, TY + 84, 0) * RY(24) * RZ(62), function() for i = 0, 16 do local b = -2 + i * 0.25; local w = 10.5 * cos((i - 8) / 8 * 1.5) ^ 0.8; Y.add(sin(b) * -(20 - w * 0.5), cos(b) * (20 - w * 0.5), 0, 5.8, 0.8 + w, 2.4 + w * 0.36, i % 2 == 0 and {255, 242, 200} or {255, 232, 170}, RZ(math.deg(b)), {n = NE}) end end)   -- hilal
        for i = 0, 3 do local a = i * pi / 2 + pi / 8; kir(pol(a, 14, TY + 60), pol(a, 3, TY + 64.5), 1.2, 1.2, ALT) end
        do local g = V3(0, TY + 30, 0); local k = don(g, {r = 700, w = 26, a = {0, 1, 0}, e = {0, 1.4, 0}, s = 5}); P.gun = k
            for i = 0, 2 do Y.add(g.X, g.Y, g.Z, 5.6, 5.6, 5.6, i == 1 and {255, 250, 220} or {255, 200, 80}, RX(i * 30) * RZ(i * 30 + 15), {k = k, n = NE}) end; for i = 0, 5 do local a = i * pi / 3; Y.add(sin(a) * 6.6, g.Y, cos(a) * 6.6, 1.2, 1.2, 5, ALT, RY(i * 60), {k = k}) end
            for i, e in ipairs({{13, 2.6, {214, 150, 110}, 44, 6}, {18, 3.6, {90, 200, 220}, -31, 10}, {23.4, 3, {230, 90, 70}, 24, 14}, {28.6, 4.8, {220, 180, 120}, -17, 9}, {33.4, 3.4, {130, 120, 250}, 13, 16}}) do
                local a = i * 1.9; local k1 = don(g, {r = 700, w = e[4], a = {sin(i) * 0.14, 1, cos(i * 2) * 0.14}}); local v = pol(a, e[1], g.Y - 8 + (i % 2) * 9)
                for q = 0, 2 do Y.add(v.X, v.Y, v.Z, e[2] * 1.4, e[2] * 1.4, e[2] * 1.4, ton(e[3], 1 - q * 0.12), RX(q * 45) * RZ(q * 30), {k = k1}) end; if i == 4 or i == 2 then for q = 0, 3 do Y.add(v.X, v.Y, v.Z, e[2] * 3.2, 0.4, e[2] * 1.3, ALT, RZ(18) * RY(q * 45), {k = k1}) end end end end
        rune(CFrame.new(sin(3.4) * 34, TY, cos(3.4) * 34) * RY(math.deg(3.4)), 7)
        do local c = pol(1.2, 32, TY); in_(CFrame.new(c.X, c.Y, c.Z) * RY(70), function() for i = 0, 2 do local a = i * 2.094; kir(V3(sin(a) * 3, 0, cos(a) * 3), V3(0, 6, 0), 0.6, 0.6, ALT) end end); in_(CFrame.new(c.X, c.Y + 7, c.Z) * RY(70) * RX(-34), function() for i = 0, 2 do local o = {2.8, 3.4, 4.2}; Y.add(0, 0, -5 + i * 5, o[i + 1], o[i + 1], 5.4, i == 1 and {70, 72, 120} or ALT, RZ(45)); end Y.add(0, 0, 8, 3, 3, 0.4, {150, 230, 255}, RZ(45), {n = NE}) end) end
        -- ===== 6) balina =====
        local BR, BY = 240, 104; P.bal = {a0 = PIR, r = BR, y = BY}
        do local c = pol(PIR, BR, BY); local C0 = CFrame.new(c.X, c.Y, c.Z) * RY(45 - 90); P.bal.T0 = C0   -- ileri = -z, iskele solda
            local B1, B2, B3, B4 = {44, 74, 138}, {58, 98, 168}, {206, 226, 244}, {90, 230, 255}
            local function prc(x, y, z, h) Y.T = C0; h.u = 1; h.r = 900; local k = Y.har(x, y, z, h); return k end
            local k = prc(0, 0, 0, {}); P.bal.k = k; local o = {k = k}
            local bw = {{-34, 9, 8, 1}, {-27, 17, 14, 1.5}, {-18, 23, 19, 1}, {-8, 26, 21, 0.4}, {3, 25, 20, 0}, {13, 21, 17, 0}, {22, 15, 13, 0.4}, {29, 10, 9, 1}}
            for i, e in ipairs(bw) do local L = i < 8 and bw[i + 1][1] - e[1] + 1.6 or 7; local z = e[1] + 2; Y.add(0, e[4], z, e[2], e[3] * 0.62, L, i % 2 == 0 and B1 or ton(B1, 1.08), nil, o); Y.add(0, e[4], z, e[2] * 0.72, e[3], L - 0.3, B2, nil, o); Y.add(0, e[4] - e[3] * 0.34, z, e[2] * 0.8, e[3] * 0.36, L - 0.2, B3, nil, o)
                for _, s in ipairs({1, -1}) do if i > 1 and i < 8 then Y.add(s * (e[2] / 2 + 0.1), e[4] + e[3] * 0.16, z, 0.5, 1.4, 1.4, B4, RX(45), {k = k, n = NE}); if i % 2 == 0 then Y.add(s * (e[2] / 2 + 0.1), e[4] - 1, z + 2, 0.5, 0.9, 0.9, B4, RX(45), {k = k, n = NE}) end end end end
            for _, s in ipairs({1, -1}) do Y.add(s * 11.7, 0.5, -20.5, 1.4, 3.4, 3.4, {240, 244, 250}, nil, o); Y.add(s * 12.3, 0.5, -20.9, 0.9, 2.2, 2.2, {255, 214, 90}, RX(45), {k = k, n = NE}); Y.add(s * 12.6, 0.5, -21, 0.7, 1.2, 1.2, {20, 22, 34}, nil, o); Y.add(s * 11.6, 3.2, -20.5, 1.8, 1, 4.6, B1, RX(-10), o); Y.add(s * 8.2, -3.4, -26, 1, 0.7, 14, {24, 34, 70}, RY(s * 27), o) end
            Y.add(0, 10.9, -14, 2.4, 1, 3.6, {30, 44, 90}, nil, o)
            -- sirtinda kosk: zemin iskele hizasinda
            local dy = KY_ - BY; Y.add(0, dy - 0.6, 1, 17, 1, 26, AC1, nil, {k = k, n = nil}); Y.add(0, dy - 3, 1, 12, 4, 21, {150, 60, 90}, nil, o); Y.add(0, dy - 1.4, 1, 17.8, 0.8, 26.8, ALT, nil, o)
            for _, z in ipairs({-11.4, 13.4}) do Y.add(0, dy + 2.8, z, 16, 0.6, 0.6, ALT, nil, o); for q = -2, 2 do Y.add(q * 4, dy + 1.3, z, 0.6, 3, 0.6, KB2, nil, o) end end; for _, s in ipairs({1, -1}) do for _, z in ipairs({-8.4, 10.4}) do Y.add(s * 8, dy + 2.8, z, 0.6, 0.6, 6.4, ALT, nil, o); Y.add(s * 8, dy + 1.3, z + (z < 0 and 3 or -3), 0.6, 3, 0.6, KB2, nil, o) end; Y.add(s * 7.6, dy + 6, -11, 0.8, 12, 0.8, KB2, nil, o); Y.add(s * 7.6, dy + 6, 13, 0.8, 12, 0.8, KB2, nil, o) end
            Y.add(0, dy + 12.4, 1, 19, 1, 28, {206, 70, 110}, nil, o); Y.add(0, dy + 13.6, 1, 13, 1.6, 21, {236, 120, 150}, nil, o); Y.add(0, dy + 15, 1, 6, 1.4, 12, ALT, nil, o); for _, s in ipairs({1, -1}) do for _, z in ipairs({-11, 13}) do Y.add(s * 7.6, dy + 10.6, z, 1.6, 2, 1.6, {255, 206, 110}, RY(45), {k = k, n = NE}) end end
            for _, z in ipairs({-7, 9}) do Y.add(0, dy + 0.9, z, 7, 1.8, 2.4, {150, 60, 90}, nil, o) end
            local kt = prc(0, 1, 34.4, {}); P.bal.t = {k = kt, h = {0, 1, 34.4}}; for i = 0, 3 do Y.add(0, 1.2 + i * 0.3, 38.4 + i * 5.4, 8 - i * 1.5, 7 - i * 1.4, 6, i % 2 == 0 and B1 or B2, nil, {k = kt}) end
            for _, s in ipairs({1, -1}) do Y.add(s * 7, 2.4, 59, 15, 1.6, 6.4, B1, RY(s * -24), {k = kt}); Y.add(s * 14.6, 2.4, 63, 9, 1.2, 4.4, B2, RY(s * -38), {k = kt}); Y.add(s * 8, 2.4, 62.2, 13, 0.7, 0.9, B4, RY(s * -24), {k = kt, n = NE}) end
            P.bal.f = {}; for _, s in ipairs({1, -1}) do local kf = prc(s * 14.6, -6, -9, {}); P.bal.f[#P.bal.f + 1] = {k = kf, h = {s * 14.6, -6, -9}, s = s}; Y.add(s * 20, -6, -7, 11, 1.8, 9, B1, RY(s * -16), {k = kf}); Y.add(s * 28.6, -6, -3.6, 9, 1.3, 6, B2, RY(s * -26), {k = kf}); Y.add(s * 23, -6, -1.4, 13, 0.7, 0.8, B4, RY(s * -22), {k = kf, n = NE}) end
            Y.T = I0 end
        -- ===== 7) ana ada bitkileri =====
        local dolu = {}; local function yer(r0, r1, ay)   -- yol, kok disi bos yer
            for _ = 1, 60 do local a, r = f() * 2 * pi, sqrt(r0 * r0 + f() * (r1 * r1 - r0 * r0)); local ok = true; for m = 0, 3 do local d = (a - m * pi / 2 + pi) % (2 * pi) - pi; if math.abs(d) < 1.3 and math.abs(sin(d)) * r < 15 + ay * 0.5 then ok = false end end
                local p = pol(a, r); if ok then for _, q in ipairs(dolu) do if (q[1] - p).Magnitude < q[2] + ay then ok = false break end end end; if ok then dolu[#dolu + 1] = {p, ay}; return p, a end end end
        for i = 1, 26 do local h = i < 7 and 24 + f() * 14 or 8 + f() * 10; local p, a = yer(74, 172, h * 0.62); if p then local m = mev(a, 0); mantar(p, h, ({{226, 70, 130}, {240, 170, 50}, {190, 70, 50}, {90, 150, 220}})[m], MV[m].c) end end
        for i = 1, 22 do local p, a = yer(70, 176, 6); if p then kristal(p, R.i(4, 6), 10 + f() * 14, MV[mev(a, 0)].c) end end
        for i = 1, 14 do local p, a = yer(96, 170, 9); if p then local m = mev(a, 0); local h = 16 + f() * 10; dal(p, p + V3(1, h, 0), 1.5, KB1, {n = W_}); kume(p + V3(1, h + 5, 0), 10 + f() * 3, m, 18, 3) end end
        for i = 1, 230 do local p, a = yer(64, 178, 1.6); if p then local m = mev(a, 20); local h = 1.6 + f() * 2.4
            if i % 3 == 0 then Y.add(p.X, h / 2, p.Z, 0.4, h, 0.4, {80, 140, 66}, RZ(f() * 16 - 8)); Y.add(p.X, h + 0.4, p.Z, 1.9, 0.6, 1.9, sec(MV[m].y), RY(f() * 90) * RX(14)); Y.add(p.X, h + 0.8, p.Z, 0.8, 0.6, 0.8, MV[m].c, nil, {n = NE}) elseif i % 7 == 1 then Y.add(p.X, 1, p.Z, 3 + h, 2.4 + h * 0.4, 3.4, sk(m == 4 and {180, 190, 206} or TAS, 0.2), RY(f() * 90) * RX(f() * 24), {n = S_}) else for q = 0, 1 do Y.add(p.X + q * 0.7, h * 0.4, p.Z, 0.5, h, 1.4, sk(m == 4 and {200, 220, 240} or m == 3 and {206, 140, 60} or m == 1 and {150, 200, 110} or {84, 160, 66}, 0.2), RY(q * 70 + i * 40) * RX(16 - q * 30)) end end end end
        -- selale: dal ucundan golete
        do local a = pi * 0.75; local g = pol(a, 122); for q = 0, 7 do Y.add(g.X, 0.2 + q * 0.01, g.Z, 40, 0.6, 40 * 0.199, {70, 170, 225}, RY(q * 22.5), {n = I_}) end; for i = 0, 17 do local b = i * pi / 9; Y.add(g.X + sin(b) * 20.6, 0.9, g.Z + cos(b) * 20.6, 7.4, 2.4 + f(), 3.6, sk(TAS, 0.2), RY(i * 20), {n = S_}) end
            local tp = pol(a, 100, 112); dal(pol(a, govR(96), 98), tp + V3(0, -3, 0), 4.4, KB1, {n = W_}); o8(tp.X, tp.Y, tp.Z, 15, 2, KB3, {n = W_}); o8(tp.X, tp.Y + 1.2, tp.Z, 12.6, 0.6, {110, 220, 255}, {n = I_}); local x = V3(cos(a), 0, -sin(a)); local p0
            for j = 0, 9 do local t = j / 9; local q = pol(a, 107 + 11 * t ^ 0.6, 112.4 - 111 * t ^ 1.5); if p0 then for s = -2, 2 do local w = 2.1 + (s % 2) * 0.5; kir(p0 + x * (s * 2.3) + pol(a, (s % 2) * 0.5), q + x * (s * 2.5) + pol(a, (s % 2) * 0.5), w, 0.7, s % 2 == 0 and {140, 220, 255} or {226, 246, 255}, {n = (s == 1 or s == -1) and j % 2 == 0 and NE or I_}, 0, pol(a, 1)) end end; p0 = q end
            for i = 0, 8 do local b = i * 0.7; Y.add(g.X - sin(a) * 4 + sin(b) * 6, 1.6 + f(), g.Z - cos(a) * 4 + cos(b) * 6, 3, 2.4, 3, {236, 248, 255}, RX(i * 37) * RZ(i * 23), {n = M_}) end end
        -- ===== 8) mevsim adalari =====
        local function agac(c, h, r, m, n) dal(c, c + V3(0, h * 0.55, 0), r * 0.17, KB1, {n = W_}); for s = -1, 1 do kir(c + V3(0, h * 0.5, 0), c + pol(s * 2.1 + h, r * 0.7, h * 0.85), r * 0.17, r * 0.17, KB3, {n = W_}); end; kume(c + V3(0, h, 0), r, m, n, 5); for s = 0, 2 do kume(c + pol(s * 2.094 + h, r * 0.95, h * 0.86), r * 0.66, m, 13, 2) end end
        do local c = MC[1]   -- ilkbahar: cicekli giris bahcesi
            for i, e in ipairs({{-34, 14}, {35, 10}, {-26, -30}, {31, -28}, {-44, -12}, {46, -10}}) do agac(c + V3(e[1], 0, e[2]), 20 + i % 3 * 4, 11 + i % 2 * 2, 1, 20) end
            for i = 0, 5 do Y.add(c.X, c.Y + 0.25, c.Z + 48 - i * 17.4, 13, 0.7, 16, sk(YOL, 0.1), nil, {n = M_}); for _, s in ipairs({1, -1}) do Y.add(c.X + s * 7.4, c.Y + 0.35, c.Z + 48 - i * 17.4, 0.7, 0.7, 16, MV[1].c, nil, {n = NE}) end end
            local g = c + V3(22, 0, 34); for q = 0, 5 do Y.add(g.X, g.Y + 0.15 + q * 0.01, g.Z, 20, 0.5, 5.3, {90, 190, 220}, RY(q * 30), {n = I_}) end; for i = 0, 11 do Y.add(g.X + sin(i * 0.524) * 10.6, g.Y + 0.6, g.Z + cos(i * 0.524) * 10.6, 5.4, 1.6, 2, sk(TAS, 0.2), RY(i * 30), {n = S_}) end
            for i = 0, 3 do local v = g + pol(i * 1.7, 5.6, 0.6); o8(v.X, v.Y, v.Z, 3, 0.3, {80, 160, 80}); for q = 0, 4 do A(CFrame.new(v.X, v.Y + 0.7, v.Z) * RY(q * 72) * RX(38) * CFrame.new(0, 0.5, 0.6), 0.9, 1.6, 0.3, {255, 170, 214}) end; Y.add(v.X, v.Y + 0.7, v.Z, 0.6, 0.6, 0.6, {255, 230, 90}, nil, {n = NE}) end
            for i = 1, 60 do local a, r = f() * 2 * pi, 18 + f() * 38; local v = c + pol(a, r); if math.abs(v.X - c.X) > 10 then local h = 1.4 + f() * 2; Y.add(v.X, v.Y + h / 2, v.Z, 0.35, h, 0.35, {84, 150, 70}); Y.add(v.X, v.Y + h + 0.3, v.Z, 1.8, 0.5, 1.8, ({{255, 120, 180}, {250, 220, 90}, {190, 140, 255}, {255, 255, 255}})[i % 4 + 1], RY(i * 33)) end end
            rune(CFrame.new(c.X - 20, c.Y, c.Z + 30) * RY(-30), 1)
            for i = 0, 4 do local u = c + pol(i * 1.257, 20 + i * 4, 16 + i * 3); local e = {k = {}, c = {u.X, u.Y, u.Z}, f = i * 1.3}; for _, s in ipairs({1, -1}) do local k = Y.har(u.X, u.Y, u.Z, {u = 1, r = 500}); e.k[#e.k + 1] = k; local c1, c2 = ({{255, 150, 60}, {120, 170, 255}, {255, 110, 190}, {250, 220, 80}, {170, 120, 255}})[i + 1], {36, 30, 44}; local o = {k = k, cc = 0}
                    Y.add(u.X + s * 3.2, u.Y, u.Z - 1.8, 5, 0.4, 4.4, c1, RY(s * 20), o); Y.add(u.X + s * 2.8, u.Y, u.Z + 2, 4, 0.4, 3.2, ton(c1, 0.8), RY(s * -24), o); Y.add(u.X + s * 5.4, u.Y + 0.1, u.Z - 3, 1.6, 0.5, 1.6, {255, 255, 255}, RY(45), {k = k, cc = 0, n = NE}); if s == 1 then Y.add(u.X, u.Y, u.Z, 0.8, 0.9, 6, c2, nil, o); Y.add(u.X, u.Y + 0.2, u.Z - 3.4, 1.2, 1.2, 1.2, c2, nil, o) end end; P.kel[#P.kel + 1] = e end end
        do local c = MC[2]   -- yaz: kumsal, dev aycicekleri
            for q = 0, 7 do Y.add(c.X + 26, c.Y + 0.1 + q * 0.012, c.Z + 14, 46, 0.6, 9.2, {238, 214, 156}, RY(q * 22.5), {n = KU}); Y.add(c.X + 32, c.Y + 0.35 + q * 0.012, c.Z + 14, 28, 0.6, 5.6, {60, 190, 220}, RY(q * 22.5), {n = I_}) end
            for i, e in ipairs({{12, 32}, {40, -8}, {8, 0}, {50, 24}}) do local p = c + V3(e[1], 0, e[2]); local L = 0; for q = 0, 5 do local n = p + V3(1.3 * (q + 1) * (i % 2 * 2 - 1) * 0.6, 4.2, 0.7); kir(p, n, 2.3 - q * 0.18, 2.3 - q * 0.18, sk({170, 124, 78}, 0.2), {n = W_}); p = n end; for q = 0, 7 do local a = q * pi / 4 + i; local m, u = p + pol(a, 6.4, 1.8), p + pol(a, 13, -3.4); kir(p, m, 3, 0.6, {76, 170, 74}); kir(m, u, 2.2, 0.5, {60, 146, 64}) end; for q = 0, 2 do Y.add(p.X + sin(q * 2) * 1.6, p.Y - 1.4, p.Z + cos(q * 2) * 1.6, 1.9, 1.9, 1.9, {110, 70, 40}, RY(q * 30)) end end
            for i, e in ipairs({{-26, 26, 34}, {-36, -20, 28}, {-6, -40, 38}, {-48, 6, 22}, {24, -38, 26}}) do local p = c + V3(e[1], 0, e[2]); local h = e[3]; kir(p, p + V3(1, h * 0.5, 0.6), 2, 2, {76, 150, 64}, nil, 45); kir(p + V3(1, h * 0.5, 0.6), p + V3(0, h, 0), 1.8, 1.8, {84, 162, 70}, nil, 45); for _, s in ipairs({1, -1}) do kir(p + V3(0, h * 0.4, 0), p + V3(s * 7, h * 0.52, 2), 3.6, 0.5, {92, 176, 74}) end
                local t = CFrame.new(p.X, p.Y + h, p.Z) * RY(-60 + i * 30) * RX(-18); local k = i <= 3 and Y.har(p.X, p.Y + h, p.Z, {r = 420, w = i % 2 == 0 and -20 or 20, a = {t.LookVector.X * -1, t.LookVector.Y * -1, t.LookVector.Z * -1}}) or nil
                in_(t, function() for q = 0, 11 do Y.add(sin(q * 0.5236) * h * 0.24, cos(q * 0.5236) * h * 0.24, 1.8, h * 0.11, h * 0.24, 0.6, q % 2 == 0 and {255, 212, 50} or {250, 180, 36}, RZ(-q * 30), {k = k}) end; for q = 0, 2 do Y.add(0, 0, 2.2, h * 0.3, h * 0.3, 1.4 + q * 0.05, {112, 70, 38}, RZ(q * 30), {k = k}) end; for q = 0, 5 do Y.add(sin(q * 1.05) * h * 0.09, cos(q * 1.05) * h * 0.09, 3, 0.9, 0.9, 0.4, {255, 190, 60}, RZ(q * 20), {k = k, n = NE}) end end) end
            local u = c + V3(18, 0, 30); Y.add(u.X, u.Y + 5, u.Z, 0.6, 10, 0.6, {240, 240, 240}); for q = 0, 7 do A(CFrame.new(u.X, u.Y + 9.6, u.Z) * RY(q * 45) * RX(16) * CFrame.new(0, 0, 3.4), 5.6, 0.4, 7, q % 2 == 0 and {240, 80, 70} or {250, 250, 250}) end; Y.add(u.X + 5, u.Y + 1, u.Z + 2, 3, 0.6, 7, {80, 180, 230}, RX(-10))
            for i = 1, 40 do local a, r = f() * 2 * pi, 20 + f() * 36; local v = c + pol(a, r); if v.X < c.X then for q = 0, 1 do Y.add(v.X, v.Y + 1.2, v.Z, 0.5, 3, 1.4, sk({88, 170, 70}, 0.2), RY(q * 80 + i * 30) * RX(14)) end end end
            rune(CFrame.new(c.X - 4, c.Y, c.Z + 24) * RY(90), 2) end
        do local c = MC[3]   -- sonbahar: degirmen, balkabagi
            for i, e in ipairs({{-40, 20}, {38, -22}, {-20, -40}, {42, 18}, {8, -46}, {-48, -12}}) do agac(c + V3(e[1], 0, e[2]), 19 + i % 3 * 4, 11 + i % 2 * 2, 3, 20) end
            local d = c + V3(-14, 0, -8); for j = 0, 5 do local w = 17 - j * 1.6; o8(d.X, d.Y + 3 + j * 5.6, d.Z, w, 5.7, j % 2 == 0 and {226, 204, 170} or {216, 190, 154}); o8(d.X, d.Y + 5.6 + j * 5.6, d.Z, w + 0.4, 0.7, KB2, {n = W_}) end; for q, e in ipairs({{12.6, 2.4, 35}, {9.6, 2.4, 37.2}, {6, 2.4, 39.4}, {2.4, 2.4, 41.6}}) do o8(d.X, d.Y + e[3], d.Z, e[1], e[2], ton({178, 62, 40}, 0.85 + q * 0.09)) end
            Y.add(d.X, d.Y + 4.4, d.Z + 9.4, 5, 8.4, 1, KB2, nil, {n = W_}); for j = 0, 1 do Y.add(d.X, d.Y + 15 + j * 9, d.Z + 7.9 - j * 1.4, 3, 3.6, 1.4, {255, 206, 110}, nil, {n = NE}) end; Y.add(d.X, d.Y + 31, d.Z + 7.6, 2, 2, 5, KB2)
            local k = Y.har(d.X, d.Y + 31, d.Z + 12, {r = 500, w = 38, a = {0, 0, 1}}); Y.add(d.X, d.Y + 31, d.Z + 12, 3.4, 3.4, 2, ALT, RZ(45), {k = k}); for q = 0, 3 do in_(CFrame.new(d.X, d.Y + 31, d.Z + 12) * RZ(q * 90), function() Y.add(0, 11.4, 0, 1, 20, 1, KB2, nil, {k = k, n = W_}); Y.add(2.4, 13, -0.2, 4, 15, 0.4, {250, 240, 220}, nil, {k = k}); for z = 0, 3 do Y.add(2.4, 7.4 + z * 3.8, 0.2, 4.4, 0.4, 0.5, KB2, nil, {k = k}) end end) end
            for i, e in ipairs({{14, 22, 7}, {26, 6, 5}, {-30, 34, 6}, {20, -10, 9}, {-34, 2, 4.6}, {32, 34, 5}}) do local p, r = c + V3(e[1], 0, e[2]), e[3]; for q = 0, 3 do Y.add(p.X, p.Y + r * 0.42, p.Z, r * 1.3, r * 0.8, r * 0.62, q % 2 == 0 and {238, 122, 34} or {222, 100, 26}, RY(q * 45)); end; Y.add(p.X, p.Y + r * 0.95, p.Z, r * 0.16, r * 0.4, r * 0.16, {84, 120, 50}, RZ(14))
                if i % 2 == 0 then for _, s in ipairs({1, -1}) do Y.add(p.X + s * r * 0.24, p.Y + r * 0.56, p.Z + r * 0.62, r * 0.18, r * 0.18, 0.5, {255, 210, 70}, RZ(45), {n = NE}) end; Y.add(p.X, p.Y + r * 0.27, p.Z + r * 0.62, r * 0.6, r * 0.12, 0.5, {255, 210, 70}, nil, {n = NE}) end end
            for i = 1, 46 do local a, r = f() * 2 * pi, 14 + f() * 42; local v = c + pol(a, r); Y.add(v.X, v.Y + 0.35 + i * 0.004, v.Z, 2 + f() * 3, 0.4, 2 + f() * 2, sec(MV[3].y), RY(f() * 90)) end
            for i, e in ipairs({{0, 30}, {8, 34}, {4, 27}}) do local p = c + V3(e[1] + 30, 0, e[2] - 38); for q = 0, 2 do Y.add(p.X, p.Y + 2.4, p.Z, 5.4, 5, 5.4, sk({226, 188, 90}, 0.1), RX(q * 30)) end end
            rune(CFrame.new(c.X + 8, c.Y, c.Z + 6) * RY(180), 3) end
        do local c = MC[4]   -- kis: donmus gol, camlar, buz kaleciği
            for q = 0, 7 do Y.add(c.X - 8, c.Y + 0.15 + q * 0.012, c.Z + 26, 40, 0.5, 8, {168, 220, 245}, RY(q * 22.5), {n = I_}) end
            for i, e in ipairs({{-44, 6}, {18, 44}, {40, 26}, {-30, -36}, {8, -50}, {44, -20}, {-50, -14}, {-36, 44}, {26, -42}}) do local p, h = c + V3(e[1], 0, e[2]), 22 + (i % 4) * 5; Y.add(p.X, p.Y + h * 0.12, p.Z, 2.4, h * 0.26, 2.4, KB2, nil, {n = W_}); for q = 0, 4 do local w = h * (0.52 - q * 0.095); o8(p.X, p.Y + h * (0.26 + q * 0.165), p.Z, w, h * 0.1, sk({46, 96, 82}, 0.12)); o8(p.X, p.Y + h * (0.325 + q * 0.165), p.Z, w * 0.84, h * 0.045, {240, 247, 255}) end; Y.add(p.X, p.Y + h * 1.03, p.Z, 1.6, 1.6, 1.6, i % 2 == 0 and {255, 230, 120} or {110, 225, 255}, RX(45) * RZ(45), {n = NE}) end
            local d = c + V3(-6, 0, -16); for i = 0, 8 do local a = i * pi / 4.5 + 0.35; if math.abs((a + pi) % (2 * pi) - pi) > 0.3 then local h = 20 + (i % 3) * 9; local p = d + pol(a, 13); o8(p.X, p.Y + h * 0.4, p.Z, 5.4, h * 0.8, i % 2 == 0 and {170, 214, 244} or {196, 230, 250}, {n = I_}); o8(p.X, p.Y + h * 0.82, p.Z, 6.6, 1.4, {240, 250, 255}, {n = M_}); Y.add(p.X, p.Y + h * 1, p.Z, 3.8, h * 0.4, 3.8, {120, 210, 255}, RY(22), {n = I_}); Y.add(p.X, p.Y + h * 1.26, p.Z, 1.9, h * 0.2, 1.9, {150, 240, 255}, RY(45), {n = NE}); if i < 8 then local a1 = a + pi / 4.5; if i ~= 7 then kir(p + V3(0, 5, 0), d + pol(a1, 13, 5), 2.4, 10, {206, 234, 250}, {n = I_}) end end end end
            local s = c + V3(27, 0, -19); for q, e in ipairs({{9, 4}, {6.6, 10}, {4.6, 14.6}}) do for z = 0, 2 do Y.add(s.X, s.Y + e[2], s.Z, e[1], e[1] * 0.94, e[1], {246, 250, 255}, RY(z * 30) * RX(z * 30), {n = M_}) end end; Y.add(s.X, s.Y + 14.4, s.Z + 3.6, 0.8, 0.8, 3.4, {255, 140, 40}); for _, u in ipairs({1, -1}) do Y.add(s.X + u * 1.1, s.Y + 15.6, s.Z + 2.6, 0.7, 0.7, 0.6, {24, 26, 34}); kir(s + V3(u * 3, 10.6, 0), s + V3(u * 8, 13.6, 1), 0.6, 0.6, KB2) end; o8(s.X, s.Y + 17.4, s.Z, 5, 0.6, {30, 32, 44}); o8(s.X, s.Y + 19.4, s.Z, 3.2, 3.6, {30, 32, 44}); o8(s.X, s.Y + 18.2, s.Z, 3.4, 0.8, {220, 60, 70}); o8(s.X, s.Y + 12.6, s.Z, 5, 1, {220, 60, 70})
            for i = 1, 9 do local a = pi / 2 + 0.55 + f() * (2 * pi - 1.1); kristal(c + pol(a, 48 + f() * 6), 4, 9 + f() * 8, {120, 220, 255}) end
            rune(CFrame.new(d.X, d.Y, d.Z) , 4)
            for j = 0, 2 do local p; for i = 0, 16 do local t = i / 16; local a = pi * 1.5 + (t - 0.5) * 1.25; local q = pol(a, 236 + j * 24 + sin(t * 9 + j) * 12, 226 + j * 26 + sin(t * 7 + j * 2) * 12); if p then kir(p, q, 0.6, 20 + sin(t * 5) * 7, ({{90, 255, 190}, {110, 210, 255}, {200, 130, 255}})[j + 1], {n = i % 2 == 0 and GL or nil, tr = 0.55, cc = 0}) end; p = q end end end   -- kutup isigi
        -- ===== 9) atesbocekleri + son: yukselen kristaller =====
        for i = 1, 14 do local a, r = i * 2.4, 56 + (i * 37) % 108; local y = 20 + (i * 29) % 78; local v = pol(a, r, y); local k = don(V3(0, y, 0), {r = 700, w = (i % 2 == 0 and 1 or -1) * (5 + i % 4 * 2), a = {0, 1, 0}, e = {0, 6, 0}, s = 5 + i % 3}); Y.add(v.X, v.Y, v.Z, 1.6, 1.6, 1.6, i % 2 == 0 and {255, 240, 120} or ISIK, RX(45) * RZ(45), {k = k, n = NE, cc = 0}); P.ates[#P.ates + 1] = k end
        for i = 0, 7 do local a = i * pi / 4 + pi / 8; local p = pol(a, 60, -21); local k = Y.har(p.X, p.Y, p.Z, {u = 1, r = 900}); P.kris[#P.kris + 1] = {k = k, a = a}; local c = RUN[i % 7 + 1]; Y.add(p.X, p.Y, p.Z, 3.2, 11, 3.2, c, RY(45), {k = k, n = NE}); Y.add(p.X, p.Y + 7.4, p.Z, 2.1, 5, 2.1, c, RY(45), {k = k, n = NE}); Y.add(p.X, p.Y - 7.4, p.Z, 2.1, 5, 2.1, c, RY(45), {k = k, n = NE}); Y.add(p.X, p.Y, p.Z, 6, 1, 6, ALT, RY(45), {k = k}) end
        for k, h in ipairs(Y.h) do P.rest[k] = h.p end
        local g = MC[1]; P.gir = {0, g.Y + 3, g.Z + 50}
        return {blocks = Y.b, har = Y.h, gir = P.gir, oyun = P}
    end
    -- ===== OYUN: 7 tas; hepsi yaninca final. Script karakteri tasimaz (binilen parca kendi hiziyla tasir) =====
    D.oyunlar.Gizli = function(M, P, W, o)
        local G = D.temel(M, P, W, o); local TUR, DUR = 62, 9
        local yan, n, t0, final, goz, kr = {}, 0, os.clock(), nil, nil, nil
        local TA, IP = {
            {L_("\u{0130}lkbahar ta\u{015F}\u{0131}", "Spring stone", "Piedra de primavera"), L_("Yaz ta\u{015F}\u{0131}", "Summer stone", "Piedra de verano"), L_("Sonbahar ta\u{015F}\u{0131}", "Autumn stone", "Piedra de oto\u{00F1}o"), L_("K\u{0131}\u{015F} ta\u{015F}\u{0131}", "Winter stone", "Piedra de invierno"), L_("K\u{00F6}k ta\u{015F}\u{0131}", "Root stone", "Piedra de la ra\u{00ED}z"), L_("K\u{00F6}y ta\u{015F}\u{0131}", "Village stone", "Piedra de la aldea"), L_("G\u{00F6}k ta\u{015F}\u{0131}", "Sky stone", "Piedra del cielo")},
        }, {
            L_("Pembe a\u{011F}a\u{00E7}lar\u{0131}n alt\u{0131}na bak", "Look under the pink trees", "Mira bajo los \u{00E1}rboles rosas"), L_("Dev ay\u{00E7}i\u{00E7}eklerinin yan\u{0131}nda", "Near the giant sunflowers", "Junto a los girasoles gigantes"), L_("De\u{011F}irmenin yan\u{0131}nda", "Near the windmill", "Junto al molino"), L_("Buz kalesinin i\u{00E7}inde", "Inside the ice castle", "Dentro del castillo de hielo"), L_("Uyuyan a\u{011F}z\u{0131}n i\u{00E7}inde", "Inside the sleeping mouth", "Dentro de la boca dormida"), L_("Yukar\u{0131}daki evlerden birinde", "In one of the houses above", "En una de las casas de arriba"), L_("En tepede, gezegenlerin alt\u{0131}nda", "At the top, under the planets", "Arriba, bajo los planetas"),
        }
        TA = TA[1]
        local function boya(l, c, k) for _, b in ipairs(l) do local m = o.c and o.c[b]; if m then G.renkle(m, k and {math.floor(c[1] * k), math.floor(c[2] * k), math.floor(c[3] * k)} or c) end end end
        -- parca k'nin kurulu halini T'ye (yapi cercevesi) gore tasir. R0: kuruldugu cerceve
        local function poz(k, T, R0) local it = G.by[k]; if it then local p = P.rest[k]; it.wc = W * (T * R0:Inverse() * CFrame.new(p[1], p[2], p[3])) end end
        G.poz = poz
        local bal = P.bal; local sa = 0   -- balina saati: 0..DUR iskelede bekler
        local function balina(t)
            local u = t % (TUR + DUR); local f = u < DUR and 0 or (u - DUR) / TUR
            f = f < 0.1 and 5 * f * f / 0.9 or f > 0.9 and 1 - 5 * (1 - f) ^ 2 / 0.9 or (f - 0.05) / 0.9   -- yumusak kalkis ve yanasma
            return bal.a0 + f * 2 * math.pi, f, u
        end
        G.balKal = function() local _, _, u = balina(sa); return u < DUR and 0 or TUR + DUR - u, u < DUR and DUR - u or nil end
        local ks = {}; for i, e in ipairs(P.kris) do ks[i] = e end
        G.kare = function(now, dt)
            if M.pau then return end
            sa = sa + dt
            local a, f = balina(sa); local s2 = math.sin(math.pi * f) ^ 2; local hz = f > 0 and f < 1 and 1 or 0.35
            G.fz = (G.fz or 0) + dt * (0.6 + 1.1 * hz)
            local T = CFrame.new(math.sin(a) * bal.r, bal.y + 20 * s2, math.cos(a) * bal.r) * CFrame.Angles(0, a - math.pi / 2, 0)
            poz(bal.k, T, bal.T0)
            local function uz(e, ro) local h = CFrame.new(e.h[1], e.h[2], e.h[3]); poz(e.k, T * h * ro * h:Inverse(), bal.T0) end
            uz(bal.t, CFrame.Angles(math.rad(11 * math.sin(G.fz * 2)), 0, 0)); for _, e in ipairs(bal.f) do uz(e, CFrame.Angles(0, 0, math.rad(e.s * (4 + 15 * math.sin(G.fz * 1.7))))) end
            for i, e in ipairs(P.kel) do   -- kelebekler
                local t = now * 0.5 + e.f; local r = 5 + i; local q = CFrame.new(e.c[1] + math.sin(t) * r, e.c[2] + math.sin(t * 2.3) * 2.5, e.c[3] + math.cos(t) * r) * CFrame.Angles(0, t + math.pi * 1.5, 0); local R0 = CFrame.new(e.c[1], e.c[2], e.c[3])
                local k = math.rad(18 + 40 * math.sin(now * 9 + e.f)); poz(e.k[1], q * CFrame.Angles(0, 0, k), R0); poz(e.k[2], q * CFrame.Angles(0, 0, -k), R0)
            end
            if kr then for i, e in ipairs(ks) do local g = math.clamp((now - kr - i * 0.35) / 4, 0, 1); g = g * g * (3 - 2 * g); local b = e.a + g * (now - kr) * 0.22; local p = P.rest[e.k]; poz(e.k, CFrame.new(math.sin(b) * 60, -21 + 69 * g + 3 * math.sin(now * 1.2 + i) * g, math.cos(b) * 60) * CFrame.Angles(0, now * g, 0), CFrame.new(p[1], p[2], p[3])) end end
            G.ucKare(dt)
        end
        local function gozler(ac) if goz ~= ac then goz = ac; for _, k in ipairs(P.goz) do G.to(k, 0, ac and 5.6 or 0, 0, 0, ac and 1.4 or 0.9) end end end
        local function bitir()
            final = os.clock(); kr = final; G.yaz(L_("HEPS\u{0130} UYANDI!", "EVERYTHING IS AWAKE!", "\u{00A1}TODO DESPERT\u{00D3}!"), 12); log("GIZLI | final, sure " .. math.floor(final - t0) .. " sn")
            task.spawn(function() for i = 1, 4 do task.wait(1.4); if M.end_ or not final then return end boya(P.cic[i], {255, 226, 120}) end; task.wait(5); for i = 1, 4 do if M.end_ or not final then return end boya(P.cic[i], RUN[i]); task.wait(1.2) end end)
        end
        G.tasYak = function(i)
            if yan[i] or not P.run[i] then return end
            yan[i] = true; n = n + 1; boya(P.run[i].b, RUN[i]); if i <= 4 then boya(P.cic[i], RUN[i]) end
            G.yaz(TA[i] .. "  " .. n .. "/7", 5); log("GIZLI | tas " .. i .. " yandi " .. n .. "/7"); if n >= 7 then task.delay(2.5, function() if not M.end_ and n >= 7 and not final then bitir() end end) end
        end
        G.bastan = function() for i = 1, 7 do if yan[i] then boya(P.run[i].b, RUN[i], 0.35); if i <= 4 then boya(P.cic[i], MV[i].c, 0.42) end end end; yan, n, t0, final, kr = {}, 0, os.clock(), nil, nil; for _, e in ipairs(ks) do local p = P.rest[e.k]; G.ucur(e.k, CFrame.new(p[1], p[2], p[3]), 2) end; G.yaz(L_("Ba\u{015F}tan", "Restarted", "De nuevo"), 2) end
        G.durum = function() return {n = n, yan = yan, final = final, goz = goz, kr = kr, bal = {balina(sa)}} end
        G.tik = function(now)
            G.boyaGonder(now); local yk = yan[5] or false
            for _, q in ipairs(M.pp) do local l = G.Wi * q.pos
                for i, e in pairs(P.run) do if not yan[i] then local d = l - e.p; if d.X * d.X + d.Z * d.Z < 49 and d.Y > -3 and d.Y < 14 then G.tasYak(i) end end end
                if l.Z > 0 and l.Y < 80 and l.Y > -10 and (l - Vector3.new(0, 20, 60)).Magnitude < 95 then yk = true end
            end
            if yk and now % 7 < 0.22 then gozler(false) else gozler(yk) end   -- arada kirpar
        end
        -- pencere
        local w = Instance.new("Frame", gui); w.Name = "MRLUK_Gizli"; w.Size = UDim2.new(0, 330, 0, 50); w.Position = UDim2.new(0.5, -165, 0, 8); w.BackgroundColor3 = Color3.fromRGB(26, 22, 38); w.BackgroundTransparency = 0.1; w.BorderSizePixel = 0; w.Active = true; corner(w, UDim.new(0, 10))
        local function yz(y, sz, c) local t = Instance.new("TextLabel", w); t.BackgroundTransparency = 1; t.Position = UDim2.new(0, 10, 0, y); t.Size = UDim2.new(1, -90, 0, 19); t.Font = Enum.Font.GothamBold; t.TextSize = sz; t.TextColor3 = c; t.TextXAlignment = Enum.TextXAlignment.Left; t.TextTruncate = Enum.TextTruncate.AtEnd; t.Text = "" return t end
        local a, b = yz(5, 14, Color3.new(1, 1, 1)), yz(26, 11, Color3.fromRGB(255, 214, 140))
        local x = Instance.new("TextButton", w); x.Size = UDim2.new(0, 68, 0, 30); x.Position = UDim2.new(1, -76, 0, 10); x.BackgroundColor3 = Color3.fromRGB(96, 66, 150); x.BorderSizePixel = 0; x.Font = Enum.Font.GothamBold; x.TextSize = 11; x.TextColor3 = Color3.new(1, 1, 1); corner(x, UDim.new(0, 6)); x.MouseButton1Click:Connect(function() G.bastan() end)
        G.ciz = function(now)
            local kal, dr = G.balKal()
            a.Text = L_("Ta\u{015F} ", "Stones ", "Piedras ") .. n .. "/7   |   " .. (dr and L_("Balina iskelede ", "Whale at the pier ", "Ballena en el muelle ") .. math.ceil((dr) / (P.zaman or 1)) or L_("Balina ", "Whale ", "Ballena ") .. math.ceil((kal) / (P.zaman or 1))) .. L_(" sn", " s", " s")
            local ek = {}; for i = 1, 7 do if not yan[i] then ek[#ek + 1] = i end end
            b.Text = now < (G.msgT or 0) and G.msg or #ek > 0 and IP[ek[math.floor(now / 6) % #ek + 1]] or L_("Hepsini buldun!", "You found them all!", "\u{00A1}Las encontraste todas!")
            x.Text = L_("BA\u{015E}TAN", "RESTART", "DE NUEVO")
        end
        pcall(GENV.MRLUK_DRAG, w, "gizli")
        G.son = function() pcall(function() w:Destroy() end) end
        G.yakala = function() end; G.temas = function() end
        return G
    end
    -- ZM
    -- ===== BOYLAR: ayni sahne k kat. Oyun kodu kendi olcusunde calisir; cevirme yalniz burada =====
    do
        local HB = {_k = 0.65, _d = 1.35}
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
        for _, ad in ipairs({"gizli"}) do local f = D.uretici[ad]; for son, k in pairs(HB) do D.uretici[ad .. son] = function(t, o) return buyut(f(t, o), k, k > 1 and 1 / k or 1) end end end
        local oy = D.oyunlar.Gizli
        D.oyunlar.Gizli = function(M, P, W, o)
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
-- SON Gizli
