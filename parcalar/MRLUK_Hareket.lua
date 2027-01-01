-- MRLUK_Hareket surum=5 api=1
-- Placer bunu kendisi indirir ve calistirir; tek basina calismaz. Ayarlar: placer icinde
local A = ...
if type(A) ~= "table" or A.api ~= 1 then pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Placer", Text = "\u{00D6}nce Placer'\u{0131} a\u{00E7} / Open the Placer first / Abre primero el Placer", Duration = 8}) end) return end
local GENV, LP, RepS, RunS, STAGE_Y, TOOLS, corner, ensure, error, groupAABB, gui, log, notify, rfOf, trackedBy, v2Ctx, waitFor = A.GENV, A.LP, A.RepS, A.RunS, A.STAGE_Y, A.TOOLS, A.corner, A.ensure, A.error, A.groupAABB, A.gui, A.log, A.notify, A.rfOf, A.trackedBy, A.v2Ctx, A.waitFor
local X = A.X
local D, L, V0, anch, begin, coll, delCars, draw, finish, groups, guard, hand, hrpOf, own, park, pick, putCars, repair = X.D, X.L, X.V0, X.anch, X.begin, X.coll, X.delCars, X.draw, X.finish, X.groups, X.guard, X.hand, X.hrpOf, X.own, X.park, X.pick, X.putCars, X.repair
do
    local function mot(e, t, am)
        local ox, oy, oz, th = 0, 0, 0, 0
        if e.k then
            local K = e.k
            local u = e.lp and t % K[#K][1] or math.min(t, K[#K][1])
            for i = 1, #K - 1 do local x, z = K[i], K[i + 1]
                if u <= z[1] then
                    local f = math.clamp((u - x[1]) / math.max(1e-3, z[1] - x[1]), 0, 1)
                    ox, oy, oz, th = x[2] + (z[2] - x[2]) * f, x[3] + (z[3] - x[3]) * f, x[4] + (z[4] - x[4]) * f, math.rad(x[5] + (z[5] - x[5]) * f)
                    break
                end
            end
        else
            local p = 2 * math.pi * (t / (e.s or 1) + (e.f or 0))
            if e.e then local v = math.sin(p + 2 * math.pi * (e.fe or 0)); ox, oy, oz = e.e[1] * v, e.e[2] * v, e.e[3] * v end
            if e.c then   -- cember: kendisi donmeden gider (donme dolap kabini)
                local q0 = 2 * math.pi * (e.f or 0); local q = q0 + math.rad(e.w) * t
                ox, oy = ox + e.c * (math.cos(q) - math.cos(q0)), oy + e.c * (math.sin(q) - math.sin(q0))
            else th = (math.rad(e.w or 0) * t + math.pi) % (2 * math.pi) - math.pi end
            if e.g then th = th + math.rad((e.b or 0) + e.g * math.sin(p)) end
        end
        am = am or 1
        return CFrame.new(ox * am, oy * am, oz * am) * CFrame.fromAxisAngle(Vector3.new(e.a[1], e.a[2], e.a[3]).Unit, th * am)
    end
    GENV.MRLUK_MOT = mot
    local Players = game:GetService("Players")
    -- ===== LABIRENT URETICI: her kurulumda baska yol, baska tuzak yeri, baska 3 bulmaca =====
    local floor, max, min, abs, rad, tan, cos, sin = math.floor, math.max, math.min, math.abs, math.rad, math.tan, math.cos, math.sin
    local I0 = CFrame.new()
    local function RX(a) return CFrame.Angles(rad(a), 0, 0) end
    local function RY(a) return CFrame.Angles(0, rad(a), 0) end
    local function RZ(a) return CFrame.Angles(0, 0, rad(a)) end
    local function V(x, y, z) return Vector3.new(x, y, z) end
    local TI, NE, PO = "TitaniumBlock", "NeonBlock", "Portal"
    local RENK = {{{46, 92, 120}, {38, 76, 102}}, {{120, 58, 62}, {100, 46, 52}}, {{62, 112, 70}, {50, 94, 60}}, {{112, 88, 44}, {94, 74, 38}}, {{96, 60, 120}, {80, 48, 102}}, {{40, 110, 112}, {32, 92, 96}}, {{130, 96, 50}, {112, 80, 40}}, {{104, 104, 116}, {86, 86, 98}}}
    local ZEM = {{74, 78, 90}, {82, 70, 76}, {70, 82, 74}, {84, 80, 68}}
    local BEYAZ, YESIL = {250, 250, 250}, {60, 255, 120}
    local CPR = {{120, 255, 0}, {255, 140, 0}, {255, 90, 200}}   -- kayit noktasi renkleri
    D.portalRenk = {BEYAZ, CPR[1], CPR[2], CPR[3]}
    local function rng(seed)
        local s = (seed % 2147483646 + 1) * 1.0
        local function r() s = (s * 48271.0) % 2147483647.0; return s / 2147483647.0 end
        for _ = 1, 5 do r() end
        local R = {f = r}
        R.i = function(a, b) return a + floor(r() * (b - a + 1)) end
        R.mix = function(l) local t = {}; for i, x in ipairs(l) do t[i] = x end; for i = #t, 2, -1 do local j = R.i(1, i); t[i], t[j] = t[j], t[i] end return t end
        return R
    end
    -- yapi: bloklar + hareketli parcalar. T: su anki yerel cerceve (oda, tuzak)
    local function yapi()
        local Y = {b = {}, h = {}, T = I0, t = {}}
        Y.S = 1
        Y.add = function(x, y, z, a, b, c, col, r, o)
            local S = Y.S; if o and o.n == PO then S = 1 end   -- portal hep ayni boyda
            local e = {n = o and o.n or TI, s = {max(0.1, a * S), max(0.1, b * S), max(0.1, c * S)}, c = col, k = o and o.k, cc = o and o.cc, tr = o and o.tr}
            S = Y.S
            e.lcf = {(Y.T * CFrame.new(x * S, y * S, z * S) * (r or I0)):GetComponents()}
            Y.b[#Y.b + 1] = e
            if D.yav and #Y.b % 500 == 0 then task.wait() end   -- buyuk yapi: uretirken oyun donmasin
        end
        -- h: hareket; a / e / k / z yerel cercevede verilir, burada yapi cercevesine cevrilir
        Y.har = function(x, y, z, h)
            local S = Y.S; h.S = S
            local Q = CFrame.new(Y.T.Position):Inverse() * Y.T
            local function d(v) local q = Q * V(v[1] * S, v[2] * S, v[3] * S); return {q.X, q.Y, q.Z} end
            local p = Y.T * V(x * S, y * S, z * S)
            h.p = {p.X, p.Y, p.Z}; h.al = h.a or {0, 1, 0}; local ax = Q * V(h.al[1], h.al[2], h.al[3]); h.a = {ax.X, ax.Y, ax.Z}; h.R = Q
            if h.e then h.e = d(h.e) end
            if h.r then h.r = h.r * S end
            if h.v then for i = 2, 7 do if h.v[i] then h.v[i] = h.v[i] * S end end end
            if h.k then for i, q in ipairs(h.k) do local w = d({q[2], q[3], q[4]}); h.k[i] = {q[1], w[1], w[2], w[3], q[5]} end end
            if h.z then local c, s = Y.T * V(h.z[1] * S, h.z[2] * S, h.z[3] * S), Q * V(h.z[4] * S, h.z[5] * S, h.z[6] * S); h.z = {c.X, c.Y, c.Z, abs(s.X), abs(s.Y), abs(s.Z)} end
            Y.h[#Y.h + 1] = h
            return #Y.h
        end
        return Y
    end
    local SK, KD = {224, 180, 140}, {52, 54, 60}
    -- ===== GORUNUS (KALITELI): 3 katman: koyu govde, acik metal kenar, kirmizi / neon tehlikeli uc =====
    local KAL = true
    local KY, MT, AC, KZ, SR_, SY, KEM = {44, 46, 56}, {120, 126, 142}, {208, 214, 226}, {214, 38, 38}, {240, 190, 40}, {22, 22, 26}, {226, 220, 200}
    -- disk: z eksenli cokgen (n kutu = 2n kenar)
    local function disk(Y, x, y, z, r, t, n, col, k) local h = 2 * r * tan(math.pi / (2 * n)); for i = 0, n - 1 do Y.add(x, y, z, 2 * r, h, t, col, RZ(i * 180 / n), {k = k}) end end
    -- sekizgen kiris: x eksenli
    local function silx(Y, x, y, z, L, w, col, k) Y.add(x, y, z, L, w, w * 0.4142, col, nil, {k = k}); Y.add(x, y, z, L, w * 0.4142, w, col, nil, {k = k}); Y.add(x, y, z, L, w * 0.765, w * 0.765, col, RX(45), {k = k}) end
    -- sari siyah serit (x boyunca)
    local function serit(Y, x, y, z, L, h, t, k, r) local T0 = Y.T; Y.T = T0 * CFrame.new(x * Y.S, y * Y.S, z * Y.S) * (r or I0); Y.add(0, 0, 0, L, h, t, SR_, nil, {k = k}); local n = max(2, floor(L / 4)); for i = 1, n do Y.add((i - (n + 1) / 2) * L / n, 0, 0, L / n * 0.45, h + 0.04, t + 0.06, SY, nil, {k = k}) end Y.T = T0 end
    local function asagi(Y, x, y, z, L, w, k) Y.add(x, y - L * 0.35, z, w, L * 0.7, w, AC, RY(45), {k = k}); Y.add(x, y - L * 0.85, z, w * 0.5, L * 0.32, w * 0.5, KZ, RY(45), {k = k}) end
    local function kemik(Y, x, y, z, L, r) local T0 = Y.T; Y.T = T0 * CFrame.new(x * Y.S, y * Y.S, z * Y.S) * r; Y.add(0, 0, 0, L, 0.5, 0.5, KEM); for _, q in ipairs({1, -1}) do Y.add(q * L / 2, 0, 0, 0.7, 0.8, 1.1, KEM) end Y.T = T0 end
    local function kafatasi(Y, x, y, z, r, k) local T0 = Y.T; Y.T = T0 * CFrame.new(x * Y.S, y * Y.S, z * Y.S) * r; Y.add(0, 1, 0, 2.2, 1.9, 2.3, KEM, nil, {k = k}); Y.add(0, -0.2, -0.4, 1.4, 0.8, 1.4, KEM, nil, {k = k}); for _, q in ipairs({1, -1}) do Y.add(q * 0.55, 0.9, -1.1, 0.6, 0.6, 0.3, SY, nil, {k = k}) end Y.T = T0 end
    -- ===== TEMALAR: 1 buz, 2 orman, 3 lav, 4 maden, 5 kristal, 6 zindan, 7 deniz, 8 fabrika =====
    -- dv: duvar (iki yon), alt: duvar dibi, zm: zemin, tv: tavan, nx: parlayan renk. m: malzeme (sende yoksa titanyum olur)
    local IB, WB, GB, OB, SB, KB = "IceBlock", "WoodBlock", "GrassBlock", "ObsidianBlock", "StoneBlock", "SandBlock"
    local TM = {
        {k = "buz", ad = {"Buz Ma\u{011F}aras\u{0131}", "Ice Cave", "Cueva de Hielo"}, dv = {{88, 140, 178}, {74, 122, 160}}, alt = {{226, 240, 250}}, zm = {{146, 184, 208}}, tv = {{120, 172, 208}, IB}, nx = {90, 225, 255}, can = "buzdevi"},
        {k = "orman", ad = {"Orman", "Forest", "Bosque"}, dv = {{74, 100, 60}, {62, 86, 50}}, alt = {{92, 64, 40}, WB}, zm = {{88, 126, 62}, GB}, tv = {{44, 82, 40}, GB}, nx = {170, 255, 90}, can = "orumcek"},
        {k = "lav", ad = {"Lav", "Lava", "Lava"}, dv = {{66, 52, 52}, {54, 43, 45}}, alt = {{34, 27, 30}, OB}, zm = {{60, 49, 49}}, tv = {{36, 29, 32}, OB}, nx = {255, 112, 20}, can = "solucan"},
        {k = "maden", ad = {"Maden", "Mine", "Mina"}, dv = {{114, 88, 62}, {98, 75, 53}}, alt = {{80, 56, 34}, WB}, zm = {{98, 82, 64}, SB}, tv = {{78, 62, 48}, SB}, nx = {255, 205, 60}, can = "kostebek"},
        {k = "kristal", ad = {"Kristal", "Crystal", "Cristal"}, dv = {{86, 60, 120}, {73, 49, 104}}, alt = {{48, 33, 72}}, zm = {{76, 60, 98}}, tv = {{52, 36, 78}}, nx = {214, 112, 255}, can = "golem"},
        {k = "zindan", ad = {"Zindan", "Dungeon", "Mazmorra"}, dv = {{98, 100, 110}, {84, 86, 96}}, alt = {{58, 60, 70}, SB}, zm = {{76, 78, 88}, SB}, tv = {{60, 62, 72}, SB}, nx = {255, 150, 40}, can = "gardiyan"},
        {k = "deniz", ad = {"Deniz Alt\u{0131}", "Undersea", "Bajo el Mar"}, dv = {{34, 100, 116}, {28, 86, 102}}, alt = {{204, 184, 134}, KB}, zm = {{190, 172, 128}, KB}, tv = {{40, 126, 150}, "GlassBlock"}, nx = {60, 245, 220}, can = "fener"},
        {k = "fabrika", ad = {"Fabrika", "Factory", "F\u{00E1}brica"}, dv = {{126, 108, 84}, {110, 94, 72}}, alt = {{50, 52, 60}}, zm = {{84, 86, 94}}, tv = {{58, 60, 68}}, nx = {255, 196, 40}, can = "robot"},
    }
    local function ton(c, f) return {min(255, floor(c[1] * f)), min(255, floor(c[2] * f)), min(255, floor(c[3] * f))} end
    -- kristal / buz dikiti: govde + uc. y: dip, L: boy, r: yon
    local function dikit(Y, x, y, z, L, w, col, r, o)
        local T0 = Y.T; Y.T = T0 * CFrame.new(x * Y.S, y * Y.S, z * Y.S) * (r or I0)
        Y.add(0, L * 0.34, 0, w, L * 0.68, w, col, RY(45), o); Y.add(0, L * 0.78, 0, w * 0.58, L * 0.44, w * 0.58, ton(col, 1.15), RY(45), o)
        Y.T = T0
    end
    local function mt(m, k) return {n = m, k = k} end
    -- DUVAR SUSU: yerel +z duvar yonu, zw: duvar yuzeyi. v: 1 / 2
    local function susDuvar(Y, t, zw, v, R)
        local M = TM[t]; local nx = M.nx; local x = R.i(-6, 6)
        if t == 1 then
            if v == 1 then for i, e in ipairs({{0, 11, 2.4, 6}, {3, 7.5, 1.9, -16}, {-2.8, 6, 1.7, 20}, {5.2, 4, 1.3, -30}}) do dikit(Y, x + e[1], -0.3, zw - 1.6, e[2], e[3], i == 1 and {170, 226, 248} or {204, 240, 252}, RZ(e[4]) * RX(-6), mt(IB)) end Y.add(x, 0.5, zw - 1.8, 12, 1.2, 4, {240, 248, 255}); Y.add(x + 1, 1.2, zw - 1.2, 7, 1, 2.6, {250, 253, 255})
            else Y.add(x, 15, zw - 0.35, 9, 12, 0.5, {176, 226, 246}, RZ(8), mt(IB)); for i = -1, 1 do Y.add(x + i * 2.4, 15 + i * 1.4, zw - 0.75, 0.35, 9 - abs(i) * 2, 0.2, nx, RZ(24 + i * 30), mt(NE)) end for i = -2, 2 do Y.add(x + i * 2, 8.2 - (i % 2) * 1.2, zw - 0.8, 0.8, 3.4, 0.8, {214, 242, 252}, RY(45), mt(IB)) end end
        elseif t == 2 then
            if v == 1 then Y.add(x, 14, zw - 0.8, 2.6, 28, 1.5, {96, 66, 40}, RZ(3), mt(WB)); for i, e in ipairs({{3.4, 23, 7, -34}, {-3.2, 19, 6, 38}}) do Y.add(x + e[1], e[2], zw - 0.9, 1.2, e[3], 1.1, {84, 58, 36}, RZ(e[4]), mt(WB)) end for i, e in ipairs({{6, 26.5, 6.4}, {-5.4, 22.5, 5.6}, {0, 30, 8}}) do Y.add(x + e[1], e[2], zw - 1.7, e[3], e[3] * 0.62, 3, i == 2 and {64, 128, 52} or {78, 146, 58}, RZ(i * 9), mt(GB)) end Y.add(x, 1, zw - 1.6, 6, 2, 3, {78, 54, 34}, RY(8), mt(WB))
            else for i = -2, 2 do local L = 15 + (i * 7) % 5 * 2; Y.add(x + i * 2.6, 40 - L / 2, zw - 0.3, 0.6, L, 0.5, {58, 116, 48}, RZ(i * 2)); Y.add(x + i * 2.6 + 0.6, 40 - L * 0.7, zw - 0.5, 1.6, 1.1, 0.4, {96, 168, 70}, RZ(30)) end Y.add(x, 8, zw - 0.8, 2.2, 0.8, 1.6, {220, 60, 50}); Y.add(x, 7.2, zw - 0.6, 0.8, 1.2, 0.8, {240, 230, 210}); Y.add(x + 3, 6, zw - 0.7, 1.6, 0.6, 1.3, nx, nil, mt(NE)) end
        elseif t == 3 then
            if v == 1 then for i, e in ipairs({{0, 5, 24, 8}, {1.9, 11, -26, 7}, {0.4, 17.5, 22, 7.4}, {2.6, 23, -18, 6}}) do Y.add(x + e[1], e[2], zw - 0.12, 0.55, e[4], 0.26, nx, RZ(e[3]), mt(NE)) end Y.add(x, 1.2, zw - 1.8, 7, 2.6, 3.6, {40, 32, 34}, RY(12), mt(OB)); Y.add(x + 2, 2.6, zw - 1.4, 4, 2, 2.6, {54, 42, 42}, RY(-20), mt(OB))
            else Y.add(x, 20, zw - 0.9, 6, 3, 2, {46, 37, 39}, RZ(4), mt(OB)); Y.add(x, 10, zw - 0.45, 3.4, 18, 0.7, nx, nil, mt(NE)); Y.add(x + 1.2, 11, zw - 0.6, 1, 15, 0.8, {255, 190, 50}, nil, mt(NE)); Y.add(x, 0.4, zw - 2, 7.4, 0.6, 4.2, nx, nil, mt(NE)); for _, s in ipairs({1, -1}) do Y.add(x + s * 4.3, 0.7, zw - 2, 1.4, 1.4, 5, {40, 32, 34}, RY(s * 8), mt(OB)) end end
        elseif t == 4 then
            if v == 1 then for _, s in ipairs({1, -1}) do Y.add(x + s * 6, 13, zw - 0.9, 1.7, 26, 1.7, {104, 74, 44}, nil, mt(WB)) end Y.add(x, 26, zw - 0.9, 15.5, 1.9, 2, {116, 84, 50}, nil, mt(WB)); Y.add(x, 12, zw - 0.6, 15.6, 1.2, 1, {92, 64, 38}, RZ(56), mt(WB)); Y.add(x - 6, 17, zw - 2, 0.9, 1.6, 0.9, {70, 60, 50}); Y.add(x - 6, 16, zw - 2, 1.3, 1.4, 1.3, nx, nil, mt(NE)); Y.add(x - 6, 17.6, zw - 1.4, 0.4, 0.4, 2, KY)
            else Y.add(x, 7, zw - 0.8, 8, 7, 1.8, {90, 74, 60}, RZ(12), mt(SB)); for i, e in ipairs({{-2, 8, 1.7}, {1.4, 9.2, 1.3}, {2.4, 5.8, 1.6}, {-0.8, 5, 1.2}}) do Y.add(x + e[1], e[2], zw - 1.7, e[3], e[3], e[3], i % 2 == 0 and {255, 214, 70} or {90, 230, 255}, RY(40) * RX(35), mt(NE)) end Y.add(x + 6, 4.6, zw - 1.2, 0.5, 9, 0.5, {120, 84, 50}, RZ(-16), mt(WB)); Y.add(x + 7.2, 8.8, zw - 1.2, 5, 0.7, 0.7, {150, 156, 168}, RZ(-16)) end
        elseif t == 5 then
            local ks = v == 1 and {{0, 14, 3, 5}, {3.6, 9, 2.2, -22}, {-3.4, 10, 2.4, 20}, {6, 5, 1.6, -40}, {-5.8, 6, 1.6, 38}} or {{0, 9, 2.2, -8}, {2.8, 6, 1.6, -30}, {-2.6, 7, 1.8, 26}}
            for i, e in ipairs(ks) do dikit(Y, x + e[1], -0.4, zw - 1.8, e[2], e[3], i == 1 and nx or i % 2 == 0 and {120, 90, 230} or {240, 130, 220}, RZ(e[4]) * RX(-8), i == 1 and mt(NE) or nil) end Y.add(x, 0.6, zw - 1.6, 11, 1.6, 3.6, {58, 42, 84}, RY(4))
            if v == 2 then for i = -1, 1 do Y.add(x + i * 3, 20 + i, zw - 0.9, 1.6, 1.6, 1.8, i == 0 and nx or {150, 110, 240}, RZ(45), i == 0 and mt(NE) or nil) end end
        elseif t == 6 then
            if v == 1 then Y.add(x, 13, zw - 0.4, 2.4, 4, 0.7, KY); Y.add(x, 13.4, zw - 1.7, 0.8, 5, 0.8, {96, 66, 40}, RX(-16), mt(WB)); Y.add(x, 16.2, zw - 2.4, 1.9, 0.9, 1.9, MT); Y.add(x, 17.6, zw - 2.4, 1.3, 2.2, 1.3, nx, RY(45), mt(NE)); Y.add(x, 19, zw - 2.4, 0.7, 1.4, 0.7, {255, 220, 90}, RY(20), mt(NE)); for _, s in ipairs({1, -1}) do Y.add(x + s * 8, 9, zw - 1, 2.4, 18, 1.8, {72, 74, 84}, nil, mt(SB)); Y.add(x + s * 8, 18.6, zw - 1.2, 3.4, 1.4, 2.4, {60, 62, 72}, nil, mt(SB)) end
            else Y.add(x, 14, zw - 0.3, 8, 8, 0.6, {26, 28, 34}); for i = -2, 2 do Y.add(x + i * 1.7, 14, zw - 0.8, 0.5, 8.6, 0.5, MT) end Y.add(x, 18.4, zw - 0.7, 9.4, 1, 1.2, {66, 68, 78}, nil, mt(SB)); Y.add(x, 9.6, zw - 0.9, 9.4, 1.1, 1.8, {66, 68, 78}, nil, mt(SB)); for _, s in ipairs({1, -1}) do for q = 0, 2 do Y.add(x + s * 7, 13 - q * 1.7, zw - 0.6, 0.5, 1.9, 1, MT, RY(q % 2 * 90)) end Y.add(x + s * 7, 7.6, zw - 0.8, 1.8, 1.8, 0.5, KY) end end
        elseif t == 7 then
            if v == 1 then for i, e in ipairs({{0, 12, {250, 110, 120}}, {3.4, 8, {255, 170, 90}}, {-3.4, 9, {240, 110, 200}}}) do Y.add(x + e[1], e[2] / 2, zw - 1.6, 1.2, e[2], 1.2, e[3], RZ(e[1] * -2)); for _, s in ipairs({1, -1}) do Y.add(x + e[1] + s * 1.6, e[2] * 0.7, zw - 1.6, 0.8, e[2] * 0.45, 0.8, ton(e[3], 0.88), RZ(-s * 38)) end end Y.add(x, 0.6, zw - 1.8, 10, 1.4, 3.6, {120, 116, 104}, nil, mt(SB))
            else for i = -2, 2 do local L = 13 + (i * 5) % 7 * 1.6; Y.add(x + i * 2.3, L / 2, zw - 1.2, 0.9, L, 0.35, i % 2 == 0 and {40, 150, 90} or {60, 180, 100}, RZ(i * 4) * RY(i * 20)) end Y.add(x + 4, 1.2, zw - 2.6, 3.4, 2, 2.6, {250, 190, 160}, RY(20)); for i = 0, 2 do Y.add(x - 2 + i * 1.4, 20 + i * 3.4, zw - 2, 0.9, 0.9, 0.9, nx, RY(45), mt(NE)) end end
        else
            if v == 1 then Y.add(x + 4, 22, zw - 1.3, 2, 44, 2, {110, 118, 132}); for _, y in ipairs({6, 20, 34}) do Y.add(x + 4, y, zw - 1.3, 2.9, 1.2, 2.8, SR_) end Y.add(x - 2, 16, zw - 1.2, 11, 1.5, 1.5, {164, 90, 52}); Y.add(x - 7.6, 16, zw - 1.4, 3, 3, 0.8, KZ, RZ(22)); Y.add(x - 7.6, 16, zw - 1.4, 3, 3, 0.8, KZ, RZ(67)); Y.add(x - 7.6, 16, zw - 2, 0.9, 0.9, 0.9, AC)
            else Y.add(x, 11, zw - 0.7, 9, 10, 1.4, {62, 66, 78}); Y.add(x, 14, zw - 1.5, 6.6, 2.6, 0.4, {40, 220, 120}, nil, mt(NE)); for i = -1, 1 do Y.add(x + i * 2.4, 9.8, zw - 1.6, 1.3, 1.3, 0.6, ({KZ, SR_, {70, 160, 255}})[i + 2], nil, i == 0 and mt(NE) or nil) end serit(Y, x, 5.4, zw - 0.8, 10, 1.4, 1.6); disk(Y, x + 8, 20, zw - 0.7, 3, 0.9, 4, {130, 136, 150}); Y.add(x + 8, 20, zw - 1.3, 1.6, 1.6, 0.8, KY, RZ(45)) end
        end
    end
    -- ZEMIN SUSU: koseye. q = koseye dogru (x, z)
    local function susZemin(Y, t, q, v, R)
        local M = TM[t]; local nx = M.nx
        local T0 = Y.T; Y.T = T0 * CFrame.new(q, 0, q) * RY(R.i(-25, 25))
        if t == 1 then
            if v == 1 then Y.add(0, 1, 0, 6.4, 2, 6, {240, 248, 255}, RY(10)); Y.add(0.4, 2.4, 0.4, 4.2, 1.4, 4, {250, 253, 255}, RY(-14)); dikit(Y, -1, 1, 1, 7, 1.7, {180, 230, 250}, RZ(12), mt(IB))
            else Y.add(0, 1.9, 0, 3.6, 3.6, 3.6, {250, 253, 255}, RY(20)); Y.add(0, 4.7, 0, 2.7, 2.6, 2.7, {250, 253, 255}, RY(12)); Y.add(0, 6.8, 0, 1.9, 1.8, 1.9, {250, 253, 255}); Y.add(0, 6.8, -1.4, 0.45, 0.45, 1.6, {255, 140, 40}); for _, s in ipairs({1, -1}) do Y.add(s * 0.5, 7.2, -1, 0.3, 0.3, 0.2, SY); Y.add(s * 2.2, 5.2, 0, 2.6, 0.3, 0.3, {96, 66, 40}, RZ(s * 24)) end Y.add(0, 7.9, 0, 2.6, 0.4, 2.6, SY); Y.add(0, 8.7, 0, 1.7, 1.4, 1.7, SY) end
        elseif t == 2 then
            if v == 1 then Y.add(0, 2, 0, 3, 4.4, 3, {104, 74, 46}, RY(20), mt(WB)); Y.add(0, 4.3, 0, 2.5, 0.3, 2.5, {196, 156, 104}, RY(20)); for i = 0, 2 do Y.add(cos(i * 2) * 2.6, 0.5, sin(i * 2) * 2.6, 2.6, 1, 1.2, {92, 64, 40}, RY(-i * 114), mt(WB)) end Y.add(2.8, 1, -1, 0.7, 2, 0.7, {240, 232, 214}); Y.add(2.8, 2.3, -1, 2.4, 0.9, 2.4, {214, 54, 48}, RY(30)); Y.add(2.8, 2.9, -1, 1.2, 0.5, 1.2, {250, 240, 230})
            else for i, e in ipairs({{0, 0, 4.6}, {2.4, 1.4, 3.4}, {-2, 1.8, 3.6}}) do Y.add(e[1], e[3] / 2 - 0.4, e[2], e[3], e[3], e[3], i == 1 and {70, 134, 54} or {84, 150, 60}, RY(i * 30), mt(GB)) end for i = 0, 3 do Y.add(cos(i * 1.7) * 2.2, 3 + i % 2, sin(i * 1.7) * 2.2 - 1.4, 0.7, 0.7, 0.7, i % 2 == 0 and {255, 90, 150} or nx, RY(45), i % 2 == 1 and mt(NE) or nil) end end
        elseif t == 3 then
            if v == 1 then Y.add(0, 0.1, 0, 7, 0.24, 6, nx, RY(15), mt(NE)); for i = 0, 5 do local a = i * 1.05; Y.add(cos(a) * 4, 0.7, sin(a) * 3.6, 3, 1.4 + i % 2 * 0.7, 2, {40, 32, 34}, RY(-math.deg(a) + 90), mt(OB)) end
            else dikit(Y, 0, -0.3, 0, 12, 4, {44, 35, 37}, RZ(5), mt(OB)); dikit(Y, 2.6, -0.3, 0.6, 7, 2.6, {54, 43, 44}, RZ(-16), mt(OB)); Y.add(-0.6, 3.6, -2.2, 0.5, 5, 0.3, nx, RZ(16), mt(NE)); Y.add(0.4, 7, -1.7, 0.4, 3, 0.3, {255, 180, 40}, RZ(-14), mt(NE)) end
        elseif t == 4 then
            if v == 1 then   -- altin dolu vagon
                Y.add(0, 2.8, 0, 6.4, 3, 4.2, {74, 78, 90}); Y.add(0, 4.4, 0, 7, 0.5, 4.8, MT); for i = -1, 1 do Y.add(i * 1.9, 4.9, (i % 2) * 0.6 - 0.3, 2, 1.6, 2.4, {255, 206, 60}, RY(i * 30 + 20) * RZ(20), i == 0 and mt(NE) or nil) end for _, a in ipairs({1, -1}) do for _, b in ipairs({1, -1}) do Y.add(a * 2.1, 1, b * 2.1, 1.7, 1.7, 0.5, KY, RZ(45)) end end for _, b in ipairs({1, -1}) do Y.add(0, 0.1, b * 2.1, 10, 0.2, 0.5, MT) end
            else for i, e in ipairs({{0, 1.8, 0, 3.6}, {3.2, 1.3, 1, 2.6}, {0.4, 4.6, 0.3, 2.2}}) do Y.add(e[1], e[2], e[3], e[4], e[4], e[4], {150, 110, 66}, RY(i * 17), mt(WB)); Y.add(e[1], e[2], e[3], e[4] + 0.15, 0.4, e[4] + 0.15, {84, 58, 36}, RY(i * 17), mt(WB)) end Y.add(-3, 1.2, 1.2, 1.4, 2.4, 1.4, KZ); Y.add(-3, 2.7, 1.2, 0.2, 0.8, 0.2, {240, 230, 200}) end
        elseif t == 5 then
            local l = v == 1 and {{0, 0, 11, 3, 6}, {2.6, 0.8, 7, 2.2, -20}, {-2.4, 1.2, 6, 2, 24}, {0.6, -2.6, 4.6, 1.6, 0}} or {{0, 0, 6, 2.2, 10}, {2.2, 1, 4.4, 1.6, -24}, {-2, 0.4, 5, 1.7, 30}}
            for i, e in ipairs(l) do dikit(Y, e[1], -0.3, e[2], e[3], e[4], i == 2 and nx or i == 1 and {150, 96, 240} or {236, 128, 226}, RZ(e[5]) * RX(i * 7 - 12), i == 2 and mt(NE) or nil) end Y.add(0, 0.3, 0, 6.4, 0.8, 6, {56, 40, 82}, RY(20))
        elseif t == 6 then
            if v == 1 then Y.add(0, 2.2, 0, 3.6, 4.4, 3.6, {112, 78, 46}, RY(22), mt(WB)); Y.add(0, 2.2, 0, 3.6, 4.4, 3.6, {104, 72, 42}, RY(67), mt(WB)); for _, y in ipairs({1, 3.4}) do Y.add(0, y, 0, 4.1, 0.5, 4.1, MT, RY(22)) end kafatasi(Y, 3.6, 0.4, -1, RY(30)); kemik(Y, 2.4, 0.4, -2.8, 3, RY(50))
            else for _, a in ipairs({1, -1}) do for _, b in ipairs({1, -1}) do Y.add(a * 2.2, 4, b * 2.2, 0.6, 8, 0.6, KY) end end for i = -1, 1 do for _, s in ipairs({1, -1}) do Y.add(i * 1.1, 4, s * 2.2, 0.35, 8, 0.35, MT); Y.add(s * 2.2, 4, i * 1.1, 0.35, 8, 0.35, MT) end end Y.add(0, 8.2, 0, 5.4, 0.7, 5.4, KY); Y.add(0, 0.25, 0, 5.4, 0.5, 5.4, KY); kafatasi(Y, 0, 0.9, 0, RY(-20)); kemik(Y, 0.6, 0.8, 1.2, 2.6, RY(15)) end
        elseif t == 7 then
            if v == 1 then Y.add(0, 1.7, 0, 6, 3.2, 3.8, {118, 78, 44}, RY(6), mt(WB)); Y.add(0, 3.9, 1.2, 6.2, 1.6, 3.4, {130, 88, 50}, RX(-38), mt(WB)); Y.add(0, 3.3, -0.2, 5, 0.6, 2.8, {255, 214, 70}, nil, mt(NE)); for _, s in ipairs({1, -1}) do Y.add(s * 2.2, 1.8, 0, 0.7, 3.4, 4.1, SR_) end Y.add(3.8, 0.5, -1.4, 1, 1, 1, {120, 230, 255}, RX(45) * RZ(45), mt(NE))
            else Y.add(0, 1.6, 0, 5.4, 3.4, 4.6, {104, 104, 98}, RY(15), mt(SB)); for i, e in ipairs({{-1.4, 0, 6, {250, 120, 130}}, {1.2, 0.6, 7.6, {255, 180, 90}}, {0.2, -1.2, 5, {230, 110, 220}}}) do Y.add(e[1], 2.6 + e[3] / 2, e[2], 0.9, e[3], 0.9, e[4], RZ(-e[1] * 7)); Y.add(e[1] * 1.6, 3 + e[3], e[2], 1.8, 0.7, 1.8, ton(e[4], 1.1), RY(45)) end end
        else
            if v == 1 then for i, e in ipairs({{0, 0, KZ}, {3.5, 0.6, {60, 130, 90}}, {1.4, -3.2, SR_}}) do for _, a in ipairs({22, 67}) do Y.add(e[1], 2.3, e[2], 3, 4.6, 3, e[3], RY(a)) end Y.add(e[1], 4.7, e[2], 2.6, 0.3, 2.6, KY, RY(22)) end
            else disk(Y, 0, 4.2, 0.6, 4, 1.2, 5, {130, 136, 150}); disk(Y, 0, 4.2, 0.6, 2.2, 1.7, 4, {92, 98, 112}); Y.add(0, 4.2, 0.6, 1.4, 1.4, 2.2, SR_, RZ(45)); for i = 0, 7 do local a = rad(i * 45); Y.add(cos(a) * 4.4, 4.2 + sin(a) * 4.4, 0.6, 1.4, 1.4, 1.2, {130, 136, 150}, RZ(i * 45)) end Y.add(0, 0.3, 0.6, 7, 0.8, 3.4, KY) end
        end
        Y.T = T0
    end
    -- KEMER: koridor yerel x boyunca; w: duvardan duvara yari genislik. Tavandan sarkanlar buna / tavana asilir
    local function susKemer(Y, t, w, H, R)
        local M = TM[t]; local nx = M.nx; local a = M.alt[1]; local am = mt(M.alt[2]); local yb = H - 13
        if t == 4 or t == 2 then a = {104, 74, 44} end
        for _, s in ipairs({1, -1}) do
            Y.add(0, yb / 2, s * (w - 1.3), 3.4, yb, 2.6, ton(a, t == 1 and 0.86 or 1.05), nil, t == 1 and mt(IB) or am); Y.add(0, 1.6, s * (w - 1.7), 4.8, 3.2, 3.6, ton(a, 0.8), nil, am)
            Y.add(0, yb - 3.6, s * (w - 6.2), 2.8, 2.4, 12, ton(a, 0.95), RX(s * 38), am)
        end
        Y.add(0, yb + 1.2, 0, 4, 3.2, 2 * w - 0.4, ton(a, 1.08), nil, t == 1 and mt(IB) or am)
        for i = -2, 2 do local z = i * w / 3; local L = 5 + (i * i * 3 + R.i(0, 4))
            if t == 1 then Y.add(0, yb - L * 0.3, z, 2, L * 0.6, 2, {186, 232, 250}, RY(45), mt(IB)); Y.add(0, yb - L * 0.78, z, 1, L * 0.44, 1, {220, 246, 255}, RY(45), mt(IB))
            elseif t == 2 then Y.add(0, yb - L * 0.6, z, 0.7, L * 1.2, 0.7, {62, 122, 50}, RZ(i * 2)); Y.add(0.5, yb - L * 0.9, z, 1.6, 1.4, 1.6, i % 2 == 0 and nx or {92, 164, 68}, RY(45), i % 2 == 0 and mt(NE) or nil)
            elseif t == 3 then Y.add(0, yb - L * 0.3, z, 2.2, L * 0.6, 2.2, {44, 35, 37}, RY(45), mt(OB)); Y.add(0, yb - L * 0.7, z, 0.9, L * 0.34, 0.9, nx, RY(45), mt(NE))
            elseif t == 4 then if i % 2 == 0 then Y.add(0, yb - 2.4, z, 0.3, 4, 0.3, KY); Y.add(0, yb - 5, z, 1.9, 1.9, 1.9, nx, nil, mt(NE)); Y.add(0, yb - 3.8, z, 2.5, 0.6, 2.5, KY) end
            elseif t == 5 then Y.add(0, yb - L * 0.3, z, 2, L * 0.6, 2, i % 2 == 0 and nx or {120, 90, 230}, RY(45), i % 2 == 0 and mt(NE) or nil); Y.add(0, yb - L * 0.75, z, 1, L * 0.4, 1, {240, 150, 240}, RY(45))
            elseif t == 6 then if i % 2 == 0 then for q = 0, 3 do Y.add(0, yb - 1 - q * 2.1, z, q % 2 == 0 and 0.6 or 1.4, 2.4, q % 2 == 0 and 1.4 or 0.6, MT) end if i == 0 then Y.add(0, yb - 10.4, z, 4.4, 0.8, 4.4, KY); Y.add(0, yb - 9.4, z, 1.6, 1.6, 1.6, nx, RY(45), mt(NE)) else Y.add(0, yb - 9.8, z, 1.2, 2.2, 0.6, KY) end end
            elseif t == 7 then Y.add(0, yb - L * 0.55, z, 0.9, L * 1.1, 0.35, {48, 160, 96}, RY(i * 30)); if i % 2 == 0 then Y.add(0, yb - L * 1.1 - 0.6, z, 1.3, 1.3, 1.3, nx, RY(45) * RX(45), mt(NE)) end
            else if i % 2 == 0 then Y.add(0, yb - 1.8, z, 0.4, 3, 0.4, KY); Y.add(0, yb - 3.6, z, 3.4, 1, 3.4, KY); Y.add(0, yb - 4.3, z, 2.6, 0.5, 2.6, nx, nil, mt(NE)) end end
        end
        if t == 8 then serit(Y, 0, yb + 1.2, 0, 2 * w - 1, 1.8, 4.3, nil, RY(90)) end
    end
    -- TAVAN AYDINLATMASI: tavana gomulu parlak parca (karanlik kalmasin)
    local function susTavan(Y, t, H, R)
        local nx = TM[t].nx; local r = R.i(0, 3) * 45
        if t == 3 or t == 1 then Y.add(0, H - 0.2, 0, 0.9, 0.6, 20, nx, RY(r + 10), mt(NE)); Y.add(3, H - 0.2, 4, 0.7, 0.6, 12, nx, RY(r + 58), mt(NE))
        elseif t == 8 or t == 4 then Y.add(0, H - 0.6, 0, 14, 1.2, 3, KY); Y.add(0, H - 1.3, 0, 12.6, 0.4, 2, {255, 244, 210}, nil, mt(NE))
        else for i = 0, 2 do local a = rad(i * 120 + r); Y.add(cos(a) * 5, H - 1, sin(a) * 5, 2.4, 2.4, 2.4, nx, RY(45) * RX(45), mt(NE)) end end
    end
    -- ===== ORTAK ARACLAR: diger parcalar (satranc, lunapark ...) bunlari kullanir =====
    D.uretici = D.uretici or {}; D.oyunlar = D.oyunlar or {}
    D.arac = {yapi = yapi, rng = rng, RX = RX, RY = RY, RZ = RZ, disk = disk, silx = silx, serit = serit, ton = ton, dikit = dikit, kemik = kemik, kafatasi = kafatasi, TM = TM, NE = NE, PO = PO, IB = IB, WB = WB, GB = GB, OB = OB, SB = SB, KB = KB, KY = KY, MT = MT, AC = AC, KZ = KZ, SR = SR_, SY = SY, KEM = KEM}
    -- temel oyun: parca oynatma, ucurma, renk. Script karakteri isinlamaz
    D.temel = function(M, P, W, o)
        local G = {M = M, P = P, W = W, Wi = W:Inverse(), by = {}, uc = {}, bq = {}, o = o}
        for _, it in ipairs(M.its) do G.by[it.k] = it end
        G.yaz = function(t, sn) G.msg = t; G.msgT = os.clock() + (sn or 4) end
        G.to = function(k, x, y, z, d, s, cb, lin)
            local it = G.by[k]; if not it then if cb then task.delay(s, cb) end return end
            it.mo = it.mo or {0, 0, 0, 0}; local S = it.e.S or 1; x, y, z = x * S, y * S, z * S
            it.mt = {f = {it.mo[1], it.mo[2], it.mo[3], it.mo[4]}, g = {x, y, z, d}, t = 0, s = math.max(s, 0.02), cb = cb, lin = lin}
        end
        -- parca k, yapi cercevesindeki cf'ye s saniyede gider; h: yolun ortasinda ne kadar yukselir
        G.ucur = function(k, cf, s, h, cb)
            local it = G.by[k]; if not it then if cb then task.delay(s, cb) end return end
            G.uc[k] = {a = G.Wi * (it.wc or it.A), b = cf, t = 0, s = math.max(s, 0.03), h = h or 0, cb = cb}
        end
        G.ucKare = function(dt)
            for k, u in pairs(G.uc) do
                local it = G.by[k]; u.t = math.min(u.s, u.t + dt); local f = u.t / u.s; local g = f * f * (3 - 2 * f)
                it.wc = W * u.a:Lerp(u.b, g) * CFrame.new(0, 0, 0) + W.UpVector * (u.h * math.sin(math.pi * f))
                if u.t >= u.s then G.uc[k] = nil; it.wc = W * u.b; if u.cb then task.spawn(u.cb) end end
            end
        end
        G.renkle = function(m, c)
            local pp = m and m.Parent and m:FindFirstChild("PPart"); if not pp then return end
            local r = Color3.fromRGB(c[1], c[2], c[3])
            pcall(function() for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") then q.Color = r end end end)
            G.bq[m] = r; G.bt = G.bt or os.clock()
        end
        G.boyaGonder = function(now)
            if not G.bt or now - G.bt < 0.35 or G.bis or A.busy or D.run then return end
            local l = {}; for m, r in pairs(G.bq) do if m.Parent then l[#l + 1] = {m, r} end end
            G.bq = {}; G.bt = nil; if #l == 0 then return end
            G.bis = true
            task.spawn(function() pcall(function() local h = hand(); ensure("PaintingTool"); local rf = rfOf("PaintingTool"); if rf then rf:InvokeServer(l) end; park(h) end); G.bis = nil end)
        end
        return G
    end
    -- ===== OYUN: kayit noktasi, kureler, bulmacalar, kacis kosusu, el, sandik, odul, sure =====
    local FA = "MRLUK_Labirent_ayar.json"
    local HS = game:GetService("HttpService")
    local AY = {firlat = 170, donme = 1, ziplat = 110, kapan = 1, acik = 3, can8 = 8, canhiz = 1, gor = 100}
    local REK = {}
    local AS = {   -- ad, yazi, adim, en az, en cok
        {"firlat", {"F\u{0131}rlatma g\u{00FC}c\u{00FC}", "Fling power", "Fuerza de lanzar"}, 20, 40, 400}, {"donme", {"D\u{00F6}nme h\u{0131}z\u{0131}", "Spin speed", "Velocidad de giro"}, 0.25, 0.25, 3},
        {"ziplat", {"Z\u{0131}platma g\u{00FC}c\u{00FC}", "Bounce power", "Fuerza de salto"}, 10, 50, 250}, {"kapan", {"Kapanma h\u{0131}z\u{0131}", "Closing speed", "Velocidad de cierre"}, 0.1, 0.5, 2}, {"acik", {"A\u{00E7}\u{0131}k kalma (sn)", "Stay open (s)", "Tiempo abierto (s)"}, 0.5, 1, 10},
        {"can8", {"Canavar say\u{0131}s\u{0131}", "Monsters", "Monstruos"}, 1, 0, 8}, {"canhiz", {"Canavar h\u{0131}z\u{0131}", "Monster speed", "Velocidad monstruo"}, 0.1, 0.5, 1.6}, {"gor", {"G\u{00F6}rme mesafesi", "Sight range", "Alcance visual"}, 20, 40, 240},
    }
    pcall(function()
        if not isfile(FA) then return end
        local d = HS:JSONDecode(readfile(FA)); if type(d) ~= "table" then return end
        for _, a in ipairs(AS) do local v = type(d.ay) == "table" and d.ay[a[1]]; if type(v) == "number" and v == v then AY[a[1]] = math.clamp(v, a[4], a[5]) end end
        for k, v in pairs(type(d.rek) == "table" and d.rek or {}) do if type(k) == "string" and type(v) == "number" then REK[k] = v end end
    end)
    local function kaydet() pcall(function() writefile(FA, HS:JSONEncode({ay = AY, rek = REK})) end) end
    local function sureYaz(s) s = math.floor(s); return string.format("%d:%02d", math.floor(s / 60), s % 60) end
    local function oyunKur(M, P, W, o)
        local f = P.oy and D.oyunlar and D.oyunlar[P.oy]; if not f then error("oyun parcasi yok: " .. tostring(P.oy)) end
        return f(M, P, W, o)
    end
    -- ===== HARITA HAREKETI: her hareketli parca kendi tasiyicisiyla; yakinda oyuncu yokken durur =====
    -- its = {{e = hareket, A = omuz (dunya), Z = {merkez cercevesi, yari boyut} ya da nil, ms = {modeller}}}
    local function mvSend(S, its)
        local qrf = RepS:FindFirstChild("InputLocalScript") and RepS.InputLocalScript:FindFirstChild("QueueBlocksRequest"); if not qrf then return end
        local en, ch = {}, LP.Character
        local cs = S.cars; if its then cs = {}; for _, it in ipairs(its) do for _, m in ipairs(it.cars) do cs[#cs + 1] = m end end end
        for _, m in ipairs(cs) do if m.Parent then en[#en + 1] = {[1] = m, [5] = ch, [6] = true, [7] = false, [8] = true, [9] = false} end end
        for s0 = 1, #en, 50 do local q = {}; for k = s0, math.min(s0 + 49, #en) do q[#q + 1] = en[k] end; pcall(function() qrf:FireServer(q) end); task.wait(0.03) end
        S.ch = ch
    end
    local function mvStep(M, dt)
        dt = math.min(dt or 0.016, 0.1)
        local now = os.clock()
        if not M.tu or now - M.tu > 2 or M.ru then
            M.tu = now; M.ru = nil
            for _, it in ipairs(M.its) do
                it.u = {}; local seen = {}
                for q, rel in pairs(it.rel) do if q.Parent then local r = q.AssemblyRootPart or q; if not seen[r] then seen[r] = true; it.u[#it.u + 1] = it.rel[r] and {r, it.rel[r]} or {q, rel} end end end
            end
        end
        local G = M.G
        if not M.tp or now - M.tp > 0.06 then
            M.tp = now; M.pl = {}; M.pp = {}; M.me = nil
            for _, p in ipairs(Players:GetPlayers()) do local c = p.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); local hu = r and c:FindFirstChildOfClass("Humanoid")
                if r and (not hu or hu.Health > 0) then M.pl[#M.pl + 1] = r.Position; local e = {p = p, r = r, h = hu, pos = r.Position}; M.pp[#M.pp + 1] = e; if p == LP then M.me = e end end
            end
            if G and M.on and not M.rest and not M.pau then local k, e = pcall(G.tik, now, dt); if not k and not M.ge then M.ge = true; log("OYUN HATASI: " .. tostring(e)) end end
            if G and now - (M.tc or 0) > 0.25 then M.tc = now; pcall(G.ciz, now) end
            for _, it in ipairs(M.its) do if it.go then
                local R, near = it.e.r or 140, false
                for _, v in ipairs(M.pl) do
                    if (v - it.A.Position).Magnitude < R then near = true end
                    if it.Z and not it.play and not M.pau and now > (it.cd or 0) then local l = it.Z[1]:PointToObjectSpace(v); local h = it.Z[2]; if math.abs(l.X) < h.X and math.abs(l.Y) < h.Y and math.abs(l.Z) < h.Z then it.play = true; it.t = 0; M.hit = (M.hit or 0) + 1; if it.e.v and it.e.v[1] == "z" then M.fz = M.fz or {}; for _, q in ipairs(M.pp) do if (q.pos - it.A.Position).Magnitude < 16 then M.fz[q.p] = now end end end end end
                end
                it.near = near
            end end
        end
        M.fr = (M.fr or 0) + 1
        if G and M.on and not M.rest then local k, e = pcall(G.kare, now, dt); if not k and not M.ge then M.ge = true; log("OYUN HATASI: " .. tostring(e)) end end
        for ix, it in ipairs(M.its) do
            local e, C = it.e, nil
            if it.go and not e.u and not it.near and not it.play and not M.rest and (M.fr + ix) % 2 == 1 then   -- uzaktaki duran parca: iki karede bir yeter
            else
            if not it.go then C = it.A + it.sh
                local p = it.P[1]; if p and p.pp.Parent and it.chk then it.dev = math.max(it.dev or 0, (p.pp.Position - (C * it.rel[p.pp]).Position).Magnitude) end
            else
                if M.rest then it.am = math.max(0, (it.am or 1) - 4 * dt)
                    if e.u then if not it.rs then it.rs = true; it.mt = {f = it.mo or {0, 0, 0, 0}, g = {0, 0, 0, 0}, t = 0, s = 0.45} end if it.wc then it.wc = it.wc:Lerp(it.A, math.min(1, 8 * dt)); if (it.wc.Position - it.A.Position).Magnitude < 0.3 then it.wc = nil end end it.wt = nil end
                elseif it.Z then if it.play then
                    local rt = 1; if e.hs and e.k[e.hs + 1] then local a, b = e.k[e.hs][1], e.k[e.hs + 1][1]; if it.t >= a and it.t < b then rt = (b - a) / math.max(0.3, AY.acik) end end
                    it.t = it.t + dt * rt; if it.t >= e.k[#e.k][1] then it.play = nil; it.t = 0; it.cd = now + (e.q or 0.5) end end
                elseif it.near and not M.pau then it.t = it.t + dt * (e.sv and AY.donme or 1) end
                if e.u then   -- oyunun yonettigi parca
                    local m = it.mt
                    if m then
                        m.t = math.min(m.s, m.t + dt); local f = m.t / m.s; if not m.lin then f = f * f * (3 - 2 * f) end
                        it.mo = {m.f[1] + (m.g[1] - m.f[1]) * f, m.f[2] + (m.g[2] - m.f[2]) * f, m.f[3] + (m.g[3] - m.f[3]) * f, m.f[4] + (m.g[4] - m.f[4]) * f}
                        if m.t >= m.s then it.mt = nil; if m.cb and not M.rest then task.spawn(m.cb) end end
                    end
                    local w = it.wt
                    if w then w.t = math.min(w.s, w.t + dt); local f = w.t / w.s; it.wc = CFrame.new(w.a + (w.b.Position - w.a) * f) * w.b.Rotation; if w.t >= w.s then it.wt = nil; if w.cb and not M.rest then task.spawn(w.cb) end end end
                    local o = it.mo
                    if it.wc then C = it.wc elseif o then C = it.A * e.R * CFrame.new(o[1], o[2], o[3]) * CFrame.fromAxisAngle(Vector3.new(e.al[1], e.al[2], e.al[3]), math.rad(o[4])) * e.R:Inverse() else C = it.A end
                else C = it.A * mot(e, it.t, it.am) end
            end
            local v, w = V0, V0
            if it.go and it.lc and not M.rest and (it.play or it.near or e.u) then   -- gercek hiz: ustundekini tasir, carpani iter (sinirli)
                v = (C.Position - it.lc.Position) * (1 / dt); if v.Magnitude > 70 then v = v.Unit * 70 end
                if e.w and not e.c then w = (it.A.Rotation * Vector3.new(e.a[1], e.a[2], e.a[3]).Unit) * math.clamp(math.rad(e.w), -7, 7) end
            end
            it.lc = it.go and C or nil
            local b = e.v
            if b and G and it.go and M.on and not M.rest and not M.pau and (it.near or e.u) and (it.play or not it.Z) then
                local tt = e.lp and it.t % e.k[#e.k][1] or it.t
                if not b[8] or (tt >= b[8] and tt <= b[9]) then
                    local I = e.R:Inverse() * C:Inverse()
                    for _, q in ipairs(M.pp) do if b[1] == "x" or q == M.me then   -- firlatma sadece kendime; yakalama portali herkese
                        local l = q.r.Parent and I * q.r.Position
                        if l and math.abs(l.X - b[5]) < b[2] + 1 and math.abs(l.Y - b[6]) < b[3] + 2 and math.abs(l.Z - b[7]) < b[4] + 1 then if b[1] == "x" then pcall(G.yakala, q) else pcall(G.temas, it, e, v, w, C) end end
                    end end
                end
            end
            for _, u in ipairs(it.u or {}) do pcall(function() u[1].CFrame = C * u[2]; u[1].AssemblyLinearVelocity = v; u[1].AssemblyAngularVelocity = w end) end
            end
        end
        if M.on and M.S.ch ~= LP.Character and hrpOf() and (not M.rs or now - M.rs > 3) then M.rs = now; task.spawn(mvSend, M.S) end   -- yeniden dogdun: kontrol tazelenir
        if M.on and not M.rest and now - (M.wt or 0) > 4 then   -- bekci: tasiyicisi silinen parcaya yenisi takilir
            M.wt = now
            local l = {}
            for _, it in ipairs(M.its) do if it.go then
                local k = 0; for _, m in ipairs(it.cars) do if m.Parent then k = k + 1 end end
                local al = false; for _, p in ipairs(it.P) do if p.pp.Parent then al = true break end end
                if k == 0 and al and (it.rt or 0) < 8 then l[#l + 1] = it end
            end end
            if #l > 0 and not D.run and not A.busy and #A.queue == 0 and D.mvAgain then for _, it in ipairs(l) do it.rt = (it.rt or 0) + 1 end; task.spawn(D.mvAgain, M, l) end
        end
    end
    local function mvEnd(M)
        if M.hold then pcall(function() M.hold:Disconnect() end); M.hold = nil end
        M.end_ = true; if M.G then M.G.son(); M.G = nil end
        if D.mv == M then D.mv = nil end
        guard(D.S, D.S ~= nil); draw()
    end
    -- its icindeki parcalari sahneye alir, tasiyicilarini takar, kontrolu alir, yerlerine yollar. Olmayanlar yerinde sabit kalir
    local function slots(c, its, put0, up)
        local W, H = c.zone.Size.X - 34, c.zone.Size.Z - 34
        local left, bat = {unpack(its)}, {}
        table.sort(left, function(a, b) return a.lo.X + a.lo.Z < b.lo.X + b.lo.Z end)
        while #left > 0 do
            local b = {l = {left[1]}, lo = left[1].lo, hi = left[1].hi}; local rest = {}
            for i = 2, #left do
                local it = left[i]
                local lo = Vector3.new(math.min(b.lo.X, it.lo.X), math.min(b.lo.Y, it.lo.Y), math.min(b.lo.Z, it.lo.Z))
                local hi = Vector3.new(math.max(b.hi.X, it.hi.X), math.max(b.hi.Y, it.hi.Y), math.max(b.hi.Z, it.hi.Z))
                local yk = false   -- ic ice parcalar birbirine kaynamasin: birbirine 5 studdan yakin parcalar ayri bolgeye (tasiyici ikisine birden yapismasin)
                if true then for _, q in ipairs(b.l) do if it.lo.X - 5 < q.hi.X and it.hi.X + 5 > q.lo.X and it.lo.Z - 5 < q.hi.Z and it.hi.Z + 5 > q.lo.Z and it.lo.Y - 5 < q.hi.Y and it.hi.Y + 5 > q.lo.Y then yk = true break end end end
                if not yk and hi.X - lo.X <= W and hi.Z - lo.Z <= H then b.l[#b.l + 1] = it; b.lo, b.hi = lo, hi else rest[#rest + 1] = it end
            end
            bat[#bat + 1] = b; left = rest
        end
        local put = put0 or {}   -- sahnede dolu yerler
        for _, b in ipairs(bat) do
            local dx, dz, y = -(b.lo.X + b.hi.X) / 2, -(b.lo.Z + b.hi.Z) / 2, STAGE_Y + 4 + (up or 0) - b.lo.Y
            for _ = 1, 60 do
                local hit = false
                for _, it in ipairs(b.l) do
                    for _, o in ipairs(put) do
                        if it.lo.X + dx - 5 < o[2].X and it.hi.X + dx + 5 > o[1].X and it.lo.Z + dz - 5 < o[2].Z and it.hi.Z + dz + 5 > o[1].Z and it.lo.Y + y - 5 < o[2].Y and it.hi.Y + y + 5 > o[1].Y then hit = true break end
                    end
                    if hit then break end
                end
                if not hit then break end
                y = y + 24
            end
            b.sh = c.zone.CFrame:VectorToWorldSpace(Vector3.new(dx, y, dz))
            for _, it in ipairs(b.l) do it.sh = b.sh; put[#put + 1] = {it.lo + Vector3.new(dx, y, dz), it.hi + Vector3.new(dx, y, dz)} end
        end
        return bat, put
    end
    D.mvSlots = slots
    local function tasiyici(c, S, M, its, dropIt)
        -- tasiyicilar: parca basina 2 (ikincisi yedek)
        local tum = its; its = {}
        for _, it in ipairs(tum) do local k = 0; for _, m in ipairs(it.hz and it.cars or {}) do if m.Parent then k = k + 1 end end; if k == 0 then its[#its + 1] = it end end   -- servosu onceden takilanlar atlanir
        if #its == 0 then return end
        local mine = {}; for _, it in ipairs(its) do mine[it] = true; it.cars = {} end
        local pool = {}; S.used = 0
        for _, e in ipairs(GENV.MRLUK_POOL()) do for _ = 1, math.min(e.free, 1200) do pool[#pool + 1] = e end end
        local function grp() local r = {}; for _, g in ipairs(groups(S)) do if g.P[1] and mine[g.P[1].it] then r[#r + 1] = g end end return r end
        local function carsOf() for _, it in ipairs(its) do it.cars = {} end; local no = false; for _, g in ipairs(grp()) do if g.car then for _, m in ipairs(g.cars) do table.insert(g.P[1].it.cars, m) end else no = true end end return not no end
        local function putAll(need)
            for s0 = 1, #need, 60 do if D.halt then return end local n = {}; for k = s0, math.min(s0 + 59, #need) do n[#n + 1] = need[k] end; putCars(S, pool, n) end
            waitFor(carsOf, 1.2)
        end
        for round = 1, 4 do
            local need = {}
            for _, g in ipairs(grp()) do
                local want = (round >= 3 or round == 1 and #its * 2 > #pool) and 1 or 2   -- servo azsa once herkese 1, artan ikinciye
                if #g.cars < want and (round ~= 1 or not g.car) and pool[S.used + #need + 1] then local h = pick(S, g, pool[S.used + #need + 1]); if h then need[#need + 1] = {g = g, h = h} end end
            end
            if D.halt or (#need == 0 and round > 1 and not (round == 2 and #its * 2 > #pool)) then break end
            putAll(need)
        end
        carsOf()
        do   -- hicbir parcaya yapismayan tasiyici silinir
            local ok = {}; for _, l in ipairs({M.its, tum}) do for _, it in ipairs(l) do for _, m in ipairs(it.cars or {}) do ok[m] = true end end end; for _, it in ipairs(its) do for _, m in ipairs(it.cars) do ok[m] = true end end
            local d, k = {}, {}
            for _, m in ipairs(S.cars) do if ok[m] then k[#k + 1] = m elseif m.Parent then d[#d + 1] = m; S.isCar[m] = nil end end
            S.cars = k; if #d > 0 then ensure("DeleteTool"); GENV.MRLUK_V2.delete(c, d) end
        end
        do
            local bad, ok, gr = {}, {}, grp()
            for _, g in ipairs(gr) do if g.car then ok[g.P[1].it] = true end end
            local sil, no = {}, {}
            for _, g in ipairs(gr) do if not g.car then
                if ok[g.P[1].it] and #g.P * 20 < #g.P[1].it.P then for _, p in ipairs(g.P) do no[p] = true; S.byM[p.m] = nil; sil[#sil + 1] = p.m end   -- kopuk kucuk parca: geri kalani calisir
                else bad[g.P[1].it] = true end
            end end
            if #sil > 0 then
                local t = {}; for _, m in ipairs(sil) do t[m.Name] = (t[m.Name] or 0) + 1 end; local s = {}; for k, n in pairs(t) do s[#s + 1] = k .. " " .. n end
                log("HAREKET | parcasina yapismayan " .. #sil .. " blok silindi: " .. table.concat(s, ", "))
                for _, it in ipairs(its) do for i = #it.P, 1, -1 do if no[it.P[i]] then table.remove(it.P, i) end end end
                for i = #S.P, 1, -1 do if no[S.P[i]] then table.remove(S.P, i) end end
                ensure("DeleteTool"); GENV.MRLUK_V2.delete(c, sil)
            end
            local l = {}; for it in pairs(bad) do l[#l + 1] = it end
            if #l > 0 then dropIt(l, "tasiyici baglanmadi"); for _, it in ipairs(l) do for q = #its, 1, -1 do if its[q] == it then table.remove(its, q) end end end end
        end
        local nc = {}; for _, it in ipairs(its) do for _, m in ipairs(it.cars) do nc[#nc + 1] = m end end
        pcall(GENV.MRLUK_HIDECAR, nc, S.pRF)
        do local cc = {}; for _, m in ipairs(nc) do local pp = m:FindFirstChild("PPart"); if pp and pp.CanCollide and not m.Name:find("Wheel") then cc[#cc + 1] = m end end; if #cc > 0 then coll(S, cc); task.wait(0.4) end end
    end
    local function parcaAl(S, it)   -- parca listesi
        it.P = {}; it.rel = {}; it.t = 0
        for _, m in ipairs(it.ms) do if m.Parent and m:FindFirstChild("PPart") then local p = {m = m, pp = m.PPart, cf = it.ev and it.ev[m] or m.PPart.CFrame, it = it}; it.P[#it.P + 1] = p; S.P[#S.P + 1] = p; S.byM[m] = p; local te = trackedBy[m]; if te then te.paused = true end end end
    end
    local function yeniS(c) return {c = c, P = {}, byM = {}, cars = {}, isCar = {}, rel = {}, touch = {}, tried = {}, left = 0, yaw = 0, t0 = os.clock(), used = 0, few = 2, mvs = true, pRF = rfOf("PropertiesTool", "SetPropertieRF")} end
    -- arsada bekleyen parcalara servolari simdiden tak (map kurulmadan once)
    D.mvHazir = function(c, its)
        local S, t0 = yeniS(c), os.clock()
        for _, it in ipairs(its) do parcaAl(S, it) end
        D.hz = S; guard(D.S, D.S ~= nil)
        local atl = {}
        tasiyici(c, S, {its = {}}, its, function(l) for _, it in ipairs(l) do atl[it] = true; for _, p in ipairs(it.P) do S.byM[p.m] = nil end end; for i = #S.P, 1, -1 do if atl[S.P[i].it] then table.remove(S.P, i) end end end)
        local n = 0; for _, it in ipairs(its) do if #(it.cars or {}) > 0 then it.hz = true; n = n + 1 end end
        guard(D.S, D.S ~= nil)
        log(string.format("HAREKET | servolar onceden takildi: %d/%d parca, %d servo | %.1f sn", n, #its, #S.cars, os.clock() - t0))
        return S
    end
    local function mvTake(M, its)
        local c, S, t0 = M.S.c, M.S, os.clock()
        local tRF = rfOf("TrowelTool", "OperationRF"); if not (tRF and S.pRF) then return "Araclar eksik" end
        local n0 = #its
        -- bolge bolge: birbirine gore yerleri korunur, her bolge TEK istek
        local hep, stg, ayr = its, {}, {}
        for _, it in ipairs(its) do if it.stg then stg[#stg + 1] = it else ayr[#ayr + 1] = it end end
        its = ayr
        for _, it in ipairs(its) do
            local ms = {}; for i, p in ipairs(it.P) do ms[i] = p.m end
            local cf, sz = groupAABB(ms); local l = c.zone.CFrame:PointToObjectSpace(cf.Position)
            local q = c.zone.CFrame:VectorToObjectSpace(Vector3.new(sz.X, 0, sz.Z))
            it.lo = Vector3.new(l.X - math.abs(q.X) / 2, l.Y - sz.Y / 2, l.Z - math.abs(q.Z) / 2); it.hi = Vector3.new(l.X + math.abs(q.X) / 2, l.Y + sz.Y / 2, l.Z + math.abs(q.Z) / 2)
        end
        local dolu = {}   -- dogrudan sahnede kurulanlar yer tutar
        for _, it in ipairs(stg) do local q = c.zone.CFrame:VectorToObjectSpace(it.sh); dolu[#dolu + 1] = {it.lo + q, it.hi + q} end
        local bat = slots(c, its, dolu)
        its = hep
        local function at(it) for _, p in ipairs(it.P) do if not p.pp.Parent or (p.pp.Position - p.cf.Position - it.sh).Magnitude > 1.5 then return false end end return true end
        local function dropIt(l, w)   -- olmayan parca yerine geri gider, sabit kalir
            local no, hepsi, sil = {}, {}, {}
            for _, it in ipairs(l) do for _, p in ipairs(it.P) do if it.stg then sil[#sil + 1] = p.m else hepsi[#hepsi + 1] = p end end end
            if #hepsi > 0 then anch(hepsi, true, S) end   -- tek istekte
            if #sil > 0 then ensure("DeleteTool"); GENV.MRLUK_V2.delete(c, sil) end   -- arsada kurulup tutmayan: dakikalarca duzeltme yok
            for _, it in ipairs(l) do
                no[it] = true; it.go = nil
                local d = {}; for _, m in ipairs(it.cars or {}) do if m.Parent then d[#d + 1] = m end; S.isCar[m] = nil; for i, k in ipairs(S.cars) do if k == m then table.remove(S.cars, i) break end end end
                if #d > 0 then ensure("DeleteTool"); GENV.MRLUK_V2.delete(c, d) end
                it.cars = {}
                for _, p in ipairs(it.P) do S.byM[p.m] = nil; local te = trackedBy[p.m]; if te then te.paused = false end end
                if not it.stg then repair(S, it.P, function(p) return p.cf end) end
            end
            for i = #its, 1, -1 do if no[its[i]] then table.remove(its, i) end end
            for i = #M.its, 1, -1 do if no[M.its[i]] then table.remove(M.its, i) end end
            for i = #S.P, 1, -1 do if no[S.P[i].it] then table.remove(S.P, i) end end
            M.ru = true; S.left = S.left + #l
            do local t = {}; for i, it in ipairs(l) do if i <= 12 then t[#t + 1] = tostring(it.k) .. ":" .. (it.P[1] and it.P[1].m.Name or "?") .. " x" .. #it.P end end; log(string.format("HAREKET | %d parca olmadi: %s | silinen blok %d, sabit %d | %s", #l, w, #sil, #hepsi, table.concat(t, ", "))) end
        end
        ensure("TrowelTool")
        local nreq = 0
        local function move(l, sh)
            local ms, r = {}, l[1].P[1]
            for _, it in ipairs(l) do for _, p in ipairs(it.P) do ms[#ms + 1] = p.m end end
            local fin; nreq = nreq + 1
            task.spawn(function() pcall(function() tRF:InvokeServer(ms, r.pp.CFrame, r.cf + sh, "Move") end); fin = true end)
            waitFor(function() if not fin then return false end for _, it in ipairs(l) do if not at(it) then return false end end return true end, 1.2 + #ms * 0.004)
        end
        for i, b in ipairs(bat) do
            if D.halt then break end
            GENV.MRLUK_NOTE = string.format(" %d/%d", i, #bat)
            move(b.l, b.sh)
        end
        for _ = 1, M.tam and 1 or 3 do   -- gelmeyenler tek tek, sirayla (tamir varsa bosuna beklenmez)
            local l = {}; for _, it in ipairs(its) do if not at(it) then l[#l + 1] = it end end
            if #l == 0 or D.halt then break end
            for _, it in ipairs(l) do if D.halt then break end move({it}, it.sh) end
        end
        for tur = 1, 2 do
            local sah, kar, n = {}, {}, 0
            for _, it in ipairs(its) do for _, p in ipairs(it.P) do sah[p.pp] = it end end
            for _, it in ipairs(its) do if not kar[it] then for _, p in ipairs(it.P) do
                local ok, l = pcall(function() return p.pp:GetConnectedParts(true) end)
                for _, q in ipairs(ok and l or {}) do local o = sah[q]; if o and o ~= it then kar[it] = true; kar[o] = true end end
                if kar[it] then break end
            end end end
            local l, dl = {}, {}
            for _, it in ipairs(its) do
                local q = c.zone.CFrame:VectorToObjectSpace(it.sh); dl[#dl + 1] = {it.lo + q, it.hi + q}
                if kar[it] then l[#l + 1] = it end
            end
            if #l == 0 or D.halt then break end
            log(string.format("HAREKET | birbirine kaynamis %d parca ayriliyor (tur %d)", #l, tur))
            for i, it in ipairs(l) do if D.halt then break end GENV.MRLUK_NOTE = string.format(" %d/%d", i, #l); slots(c, {it}, dl); move({it}, it.sh) end
        end
        GENV.MRLUK_NOTE = nil
        do local l = {}; for _, it in ipairs(its) do if not at(it) then l[#l + 1] = it end end if #l > 0 then dropIt(l, "arsaya alinamadi") end end
        local nb = 0; for _, it in ipairs(its) do nb = nb + #it.P end
        log(string.format("HAREKET | %s | sahnede %d/%d parca (%d blok) | %d bolge, %d istek | %.1f sn", M.nm, #its, n0, nb, #bat, nreq, os.clock() - t0))
        if D.halt then dropIt({unpack(its)}, "durduruldu") end
        if #its == 0 then return "Parcalar alinamadi" end
        tasiyici(c, S, M, its, dropIt)
        if D.halt then dropIt({unpack(its)}, "durduruldu") end
        if #its == 0 then return "Tasiyici baglanmadi" end
        local nc = {}; for _, it in ipairs(its) do for _, m in ipairs(it.cars) do nc[#nc + 1] = m end end
        for _, it in ipairs(its) do
            local F = it.A + it.sh; it.rel = {}
            for _, p in ipairs(it.P) do for _, q in ipairs(p.m:GetDescendants()) do if q:IsA("BasePart") then it.rel[q] = F:ToObjectSpace(q.CFrame) end end end
            for _, m in ipairs(it.cars) do for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") then it.rel[q] = F:ToObjectSpace(q.CFrame); pcall(function() q.CanCollide = false; q.CanTouch = false end) end end end
            it.go = nil; it.lc = nil; it.play = nil; it.am = nil; it.t = it.t or 0; it.chk = true; it.dev = 0
            local has = false; for _, o in ipairs(M.its) do if o == it then has = true end end
            if not has then M.its[#M.its + 1] = it end
        end
        guard(D.S, D.S ~= nil); M.ru = true
        pcall(function() sethiddenproperty(LP, "SimulationRadius", 1e9); sethiddenproperty(LP, "MaximumSimulationRadius", 1e9) end)
        if not M.hold then M.hold = RunS.Heartbeat:Connect(function(dt) local k, e = pcall(mvStep, M, dt); if not k and not M.err then M.err = true; log("HAREKET HATASI: " .. tostring(e)) end end) end
        local P = {}; for _, it in ipairs(its) do for _, p in ipairs(it.P) do P[#P + 1] = p end end
        local rel = anch(P, false, S); S.free = true; M.ru = true
        local function bad() local r = {}; for _, it in ipairs(its) do local k = false; for _, m in ipairs(it.cars) do local pp = m.Parent and m:FindFirstChild("PPart"); if pp and own(pp) ~= false then k = true end end if not k and own(it.P[1].pp) == false then r[#r + 1] = it end end return r end
        for try = 1, 3 do mvSend(S, try > 1 and bad() or its); task.wait(0.15); waitFor(function() return D.halt or #bad() == 0 end, 2); if #bad() == 0 or D.halt then break end end
        local b, d = bad(), {}
        for _, it in ipairs(b) do local r = it.P[1].pp; if it.dev >= 0.3 or (r.AssemblyRootPart or r).Anchored then d[#d + 1] = it end end
        if #d > 0 then dropIt(d, "kontrol alinamadi") end
        local n2 = 0; for _, it in ipairs(its) do if #it.cars > 1 then n2 = n2 + 1 end end
        log(string.format("HAREKET | %s | %d/%d parca hazir, %d tasiyici (%d parcada 2), sahibi gorunmeyen %d, serbest %s | %.1f sn", M.nm, #its, n0, #nc, n2, #b - #d, tostring(rel), os.clock() - t0))
        if #its == 0 then return "Kontrol alinamadi" end
        for _, it in ipairs(its) do it.go = true; it.stg = nil; it.lc = nil end
        M.ru = true
    end
    -- it.stg: parca zaten sahnede (it.sh kadar kaymis) | o.oyun, o.W: labirent
    D.mvStart = function(ad, nm, its, o)
        o = o or {}
        if D.mv then notify(L("\u{00D6}nce di\u{011F}er haritan\u{0131}n hareketini durdur", "Stop the other map first", "Para el otro mapa")) return false end
        if D.S then notify(L("Hareket i\u{00E7}in \u{00F6}nce s\u{00FC}rmeyi durdur, sonra HAREKET'e bas", "Stop driving first, then press MOTION", "Para de conducir primero")) return false end
        if not begin() then return false end
        notify(L("Hareketli par\u{00E7}alar haz\u{0131}rlan\u{0131}yor...", "Preparing moving parts...", "Preparando partes..."))
        local h0, t0 = hand(), os.clock()
        local M = {ad = ad, nm = nm, its = {}}
        local n0 = #its
        local ok, res = pcall(function()
            local c = v2Ctx(); if not c or not GENV.MRLUK_V2 then return "Arsa yok" end
            if A.busy then for _, tn in ipairs(TOOLS) do ensure(tn) end else GENV.MRLUK_TOOLUP() end
            local S = o.S or yeniS(c); S.t0 = t0
            M.S = S; S.pRF = rfOf("PropertiesTool", "SetPropertieRF")
            M.ham = {}; for _, it in ipairs(its) do if it.k then M.ham[it.k] = it.ms end end
            for _, it in ipairs(its) do if not it.hz then parcaAl(S, it) end end
            for i = #its, 1, -1 do if #its[i].P == 0 then table.remove(its, i) end end
            if #its == 0 then return "Hareketli parca yok" end
            D.mv = M; D.hz = nil; guard(nil, false)
            M.tam = o.tamir and true or nil
            local e = mvTake(M, its)
            M.tam = nil
            for tur = 1, 2 do   -- tutmayip silinen parcalar yeniden kurulur
                local l = o.tamir and not D.halt and o.tamir(tur)
                if not l or #l == 0 then break end
                if A.busy then for _, tn in ipairs(TOOLS) do ensure(tn) end else GENV.MRLUK_TOOLUP() end
                for _, it in ipairs(l) do parcaAl(S, it); if it.k then M.ham[it.k] = it.ms end end
                local n1 = #l; local e2 = mvTake(M, l)
                log(string.format("PARCA TAMIRI | %d/%d parca yeniden alindi%s", e2 and 0 or #l, n1, e2 and " | " .. e2 or ""))
                if not e2 then e = nil end
            end
            if e then return e end
            if o.oyun then local k, g = pcall(oyunKur, M, o.oyun, o.W, o); if k then M.G = g else log("OYUN HATASI (kurma): " .. tostring(g)) end end
            M.on = true; M.wt = os.clock()
        end)
        GENV.MRLUK_SURLK = nil; GENV.MRLUK_NOTE = nil
        local err = not ok and tostring(res) or res
        if err then log("HAREKET | baslamadi: " .. tostring(err)); notify(L("Hareket ba\u{015F}lamad\u{0131}: ", "Motion failed: ", "Sin movimiento: ") .. tostring(err)); if M.S then pcall(function() if M.S.free then anch(M.S.P, true, M.S) end if M.hold then M.hold:Disconnect(); M.hold = nil end delCars(M.S); repair(M.S, M.S.P, function(p) return p.cf end) end) end mvEnd(M) end
        park(h0); finish(); draw()
        if not err then notify(L("Hareket ba\u{015F}lad\u{0131}: ", "Motion on: ", "Movimiento: ") .. #M.its .. " / " .. n0 .. L(" par\u{00E7}a", " parts", " partes")) end
        return not err
    end
    D.mvAgain = function(M, l)   -- tasiyicisi silinenler: sabitle, yeniden al
        if D.mv ~= M or not begin() then return end
        local h0 = hand()
        local ok, e = pcall(function()
            if A.busy then for _, tn in ipairs(TOOLS) do ensure(tn) end else GENV.MRLUK_TOOLUP() end
            for _, it in ipairs(l) do it.go = nil; it.stg = nil; it.u = {}; it.rel = {}; it.chk = nil; for i, o in ipairs(M.its) do if o == it then table.remove(M.its, i) break end end anch(it.P, true, M.S); for _, p in ipairs(it.P) do M.S.tried[p] = nil end end
            log("HAREKET | tasiyicisi kaybolan " .. #l .. " parca yeniden aliniyor")
            local r = mvTake(M, l); if r then log("HAREKET | yeniden alinamadi: " .. r) end
        end)
        GENV.MRLUK_SURLK = nil; GENV.MRLUK_NOTE = nil
        if not ok then log("HAREKET HATASI (yenile): " .. tostring(e)) end
        park(h0); finish(); draw()
    end
    -- ks: {[k] = true} blogu eksik parcalar | kur(): arsada yeniden kurar, parca listesi doner
    D.mvEkle = function(M, ks, kur)
        if D.mv ~= M or not M.on or not begin() then return false end
        local h0, S, n = hand(), M.S, 0
        local ok, e = pcall(function()
            if A.busy then for _, tn in ipairs(TOOLS) do ensure(tn) end else GENV.MRLUK_TOOLUP() end
            local d, eski = {}, {}
            for i = #M.its, 1, -1 do local it = M.its[i]; if ks[it.k] then
                table.remove(M.its, i); eski[it.k] = it; it.go = nil
                for _, p in ipairs(it.P) do S.byM[p.m] = nil; if p.m.Parent then d[#d + 1] = p.m end end
                for _, m in ipairs(it.cars or {}) do S.isCar[m] = nil; if m.Parent then d[#d + 1] = m end; for q, x in ipairs(S.cars) do if x == m then table.remove(S.cars, q) break end end end
            end end
            for i = #S.P, 1, -1 do if ks[S.P[i].it.k] then table.remove(S.P, i) end end
            M.ru = true; M.byk = M.byk or {}; for k, it in pairs(eski) do M.byk[k] = it end
            if #d > 0 then ensure("DeleteTool"); GENV.MRLUK_V2.delete(S.c, d) end
            local l = kur() or {}
            for i, it in ipairs(l) do
                local o = M.byk[it.k]
                if o then for _, f in ipairs({"ms", "ev", "stg", "sh", "lo", "hi", "A", "Z"}) do o[f] = it[f] end o.cars = {}; o.rel = {}; o.u = {}; o.hz = nil; o.lc = nil; o.rt = nil; l[i] = o; it = o end
                parcaAl(S, it); if it.k and M.ham then M.ham[it.k] = it.ms end
            end
            if #l == 0 then return end
            if A.busy then for _, tn in ipairs(TOOLS) do ensure(tn) end else GENV.MRLUK_TOOLUP() end
            M.tam = true; local r = mvTake(M, l); M.tam = nil
            n = r and 0 or #l
            log(string.format("PARCA TAMIRI | oyun surerken %d parca geri geldi%s", n, r and " | " .. r or ""))
        end)
        M.tam = nil; GENV.MRLUK_SURLK = nil; GENV.MRLUK_NOTE = nil
        if not ok then log("HAREKET HATASI (ekle): " .. tostring(e)) end
        park(h0); finish(); draw()
        return n > 0
    end
    D.mvPause = function()
        local M = D.mv; if not M or not M.on then return end
        M.pau = not M.pau or nil
        if M.pau and M.G and M.G.elr and M.G.elr ~= "san" then M.G.elr = "ev" end
        log("HAREKET | " .. M.nm .. (M.pau and " | duraklatildi" or " | devam")); draw()
    end
    D.mvStop = function(kill)   -- kill: bloklar silinecek, sabitlemeye gerek yok
        local M = D.mv; if not M then return true end
        if not M.on then D.halt = true return false end
        if kill then mvEnd(M); local l = {}; for _, m in ipairs(M.S.cars) do if m.Parent then l[#l + 1] = m end end if #l > 0 then ensure("DeleteTool"); GENV.MRLUK_V2.delete(M.S.c, l) end return true end
        if D.S then notify(L("\u{00D6}nce s\u{00FC}rmeyi durdur", "Stop driving first", "Para de conducir")) return false end
        if not begin() then return false end
        local h0, S = hand(), M.S
        local ok, e = pcall(function()
            if not A.busy then GENV.MRLUK_TOOLUP() end
            M.rest = true; task.wait(0.7)
            do
                local t1 = os.clock()
                local function uzak() local n = 0; for _, it in ipairs(M.its) do if it.go then for _, x in ipairs(it.P) do if x.pp.Parent and not x.pp.Anchored and (x.pp.Position - x.cf.Position).Magnitude > 0.25 then n = n + 1 break end end end end return n end
                waitFor(function() return uzak() == 0 end, 5)
                if os.clock() - t1 > 0.3 then log(string.format("HAREKET | parcalarin yerine donmesi beklendi: %.1f sn, gelmeyen %d", os.clock() - t1, uzak())) end
            end
            local crp = {}   -- kilitlenirken ic ice parcalar birbirini itmesin: carpisma o an kapali (sadece kilit suresince)
            for _, p in ipairs(S.P) do for _, q in ipairs(p.m.Parent and p.m:GetDescendants() or {}) do if q:IsA("BasePart") and q.CanCollide then crp[#crp + 1] = q; pcall(function() q.CanCollide = false end) end end end
            task.wait(0.1)
            local k = false
            for _ = 1, 4 do   -- tek tek bak: anchor'i acik kalan tekrar sabitlenir
                k = anch(S.P, true, S); task.wait(0.35)
                local o = 0; for _, p in ipairs(S.P) do if p.pp.Parent and not p.pp.Anchored then o = o + 1 end end
                if o == 0 then break end
                log("HAREKET | anchor acik kalan " .. o .. " blok, tekrar")
            end
            for _, q in ipairs(crp) do if q.Parent then pcall(function() q.CanCollide = true end) end end
            if M.hold then M.hold:Disconnect(); M.hold = nil end
            delCars(S); task.wait(0.3)
            local bad = {}
            for _, p in ipairs(S.P) do if p.pp.Parent then if (p.pp.Position - p.cf.Position).Magnitude > 1.5 or not p.pp.Anchored then bad[#bad + 1] = p end local te = trackedBy[p.m]; if te then te.paused = false end end end
            repair(S, bad, function(p) return p.cf end)
            log(string.format("HAREKET | %s durdu | %d blok sabit, %d yerine gonderiliyor | tetiklenen tuzak %d%s", M.nm, #S.P - #bad, #bad, M.hit or 0, k and "" or " | cevap eksik"))
        end)
        if not ok then log("HAREKET HATASI (dur): " .. tostring(e)) end
        mvEnd(M); park(h0); finish(); draw()
        notify(L("Hareket durdu", "Motion stopped", "Movimiento parado"))
        return ok
    end
end
return true
-- SON Hareket
