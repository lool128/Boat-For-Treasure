-- MRLUK_Labirent surum=16 api=1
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
    -- ===== CANAVARLAR: govde (g) + iki kol + yakalayan portal. Yuzu -z, yerde y = 0. Her bolgenin kendi canavari =====
    local function canavar(Y, P, tur, t)
        local m = {tur = tur, t = t}
        local S = 1.2; local S0 = Y.S; Y.S = S
        local g = Y.har(0, 0, 0, {u = 1}); m.g = g
        local nx = TM[t].nx
        local function b(x, y, z, a, c, d, col, r, n) Y.add(x, y, z, a, c, d, col, r, {k = g, n = n}) end
        local function ik(f) for _, s in ipairs({1, -1}) do f(s) end end
        local DS = {248, 246, 236}
        local y0, ko, KC = 10, {7, 11, 0}, nil   -- agiz yuksekligi, omuz, kol cizen
        if tur == "buzdevi" then
            local A, B2, C2 = {150, 208, 236}, {112, 172, 210}, {224, 244, 253}
            ik(function(s) b(s * 2.7, 2.6, 0.4, 3.4, 5.2, 3.8, B2, nil, IB); b(s * 2.7, 0.6, -0.6, 4, 1.2, 5.4, C2) end)
            b(0, 8.4, 0.6, 9.4, 7.6, 6.6, A, nil, IB); b(0, 7.4, -2.6, 6, 5, 1, C2); b(0, 12, 0.8, 11.4, 2.4, 7.2, B2, nil, IB)
            b(0, 14.6, -1.6, 5.6, 4.4, 5, A, nil, IB); b(0, 16.4, -3.8, 6, 1, 1.6, B2, RX(14)); b(0, 11.8, -4.2, 4.6, 1.2, 1.4, B2); b(0, 13, -4.1, 4, 1.2, 0.4, {16, 24, 40})
            ik(function(s) b(s * 1.4, 15.2, -4.3, 1.3, 1, 0.4, nx, RZ(s * 16), NE); b(s * 5.4, 13.6, 0.8, 3.4, 3, 4.4, C2, RZ(s * -14)) end)
            for i = -2, 2 do b(i * 0.9, 12.5, -4.5, 0.6, 1.3, 0.5, DS, RY(45)) end
            for i, e in ipairs({{0, 13, 7, 2.6, -40}, {2.8, 12.2, 5.4, 2, -46}, {-2.8, 12.2, 5.4, 2, -46}, {1.4, 9, 4.6, 1.8, -62}, {-1.6, 9, 4.6, 1.8, -62}}) do local T0 = Y.T; Y.T = T0 * CFrame.new(e[1] * S, e[2] * S, 3.4 * S) * RX(-e[5]) ; Y.add(0, e[3] * 0.3, 0, e[4], e[3] * 0.7, e[4], {190, 234, 250}, RY(45), {k = g, n = IB}); Y.add(0, e[3] * 0.72, 0, e[4] * 0.5, e[3] * 0.44, e[4] * 0.5, C2, RY(45), {k = g}); Y.T = T0 end
            y0 = 12; ko = {7.4, 12, 0.6}
            KC = function(a, s) a(0, 0, 0, 3.2, 3.6, 3.6, B2, nil, IB); a(0, -0.4, -4, 2.6, 2.8, 5.6, A, nil, IB); a(0, -0.6, -8.6, 4.4, 4.6, 4.8, B2, nil, IB); a(0, -0.6, -11.2, 3.4, 3.6, 0.8, C2); for i = -1, 1 do a(i * 1.3, 2.2, -8.8, 1, 2, 1, C2, RY(45)) end end
        elseif tur == "orumcek" then
            local A, B2 = {46, 42, 40}, {86, 60, 44}
            b(0, 6.4, 7, 10, 8, 9.4, A); b(0, 6.4, 7, 8, 9.4, 7.6, {58, 52, 48}, RY(45)); b(0, 11.3, 7, 2, 0.6, 5, nx, nil, NE); b(0, 11.3, 7, 4.4, 0.62, 1.4, nx, nil, NE)
            b(0, 5.6, 0.4, 6.4, 5, 5, B2); b(0, 5.8, -3.6, 5.8, 5, 4, A)
            ik(function(s) b(s * 1.3, 7, -5.8, 1.5, 1.5, 0.5, {255, 40, 40}, nil, NE); b(s * 2.5, 8, -5.5, 0.9, 0.9, 0.5, {255, 90, 60}, nil, NE); b(s * 0.6, 8.6, -5.4, 0.7, 0.7, 0.5, {255, 90, 60}, nil, NE); b(s * 1.4, 3.4, -6, 1.1, 3, 1.1, DS, RZ(s * 12)); b(s * 1.1, 1.8, -6, 0.6, 1.4, 0.6, {190, 255, 90}, RZ(s * -8), NE) end)
            y0 = 5.6; ko = {3.8, 6, 0}
            KC = function(a, s) a(0, 0, 0, 1.8, 1.8, 7, B2); for j = 0, 3 do local z = -3.6 + j * 2.6; a(s * 2.8, 2.4, z - (1.5 - j), 6.4, 1.2, 1.2, A, RZ(s * 38)); a(s * 6.4, 1.2, z - (1.5 - j) * 1.6, 1.1, 7.4, 1.1, {60, 54, 48}, RZ(s * 24)); a(s * 8, -3.6, z - (1.5 - j) * 1.8, 0.7, 4.6, 0.7, {30, 27, 26}, RZ(s * 10)) end end
        elseif tur == "solucan" then
            local A, B2 = {92, 52, 40}, {56, 34, 32}
            for i = 0, 4 do local w = 9 - i * 0.35; for _, r in ipairs({0, 45}) do b(0, -9 + i * 4.6, 1 + (4 - i) * 0.3, w, 4.4, w, i % 2 == 0 and A or B2, RY(r)) end if i < 4 then b(0, -6.7 + i * 4.6, 1 + (4 - i) * 0.3, w + 0.1, 0.9, w + 0.1, nx, RY(22), NE) end end
            b(0, 12.6, 0.6, 10, 2, 10, B2, RY(45)); b(0, 12.6, 0.6, 10, 2, 10, B2); b(0, 13.7, 0.6, 7, 0.5, 7, nx, RY(20), NE)
            for i = 0, 7 do local a = rad(i * 45); b(cos(a) * 4.4, 14.8, 0.6 + sin(a) * 4.4, 1.3, 3.2, 1.3, DS, RY(-i * 45) * RZ(20)) end
            ik(function(s) b(s * 4.8, 10, -2.8, 1.5, 1.5, 0.6, {255, 235, 90}, RY(s * -40), NE) end)
            y0 = 13; ko = {5.6, 9, 0}
            KC = function(a, s) a(0, 0, 0, 2, 3, 2, B2); a(0, 2.6, -2.6, 1.6, 1.8, 5, A, RX(36)); a(0, 5.6, -5, 1, 1.2, 3.6, DS, RX(50)) end
        elseif tur == "kostebek" then
            local A, B2, P2 = {88, 66, 54}, {66, 49, 41}, {244, 160, 170}
            b(0, 5.4, 2.4, 10.4, 9, 9.4, A); b(0, 5.4, 2.4, 8.6, 10.2, 11, B2); b(0, 4.6, -2.8, 7, 6.4, 1.2, {140, 110, 92}); b(0, 9.6, -2.6, 7.4, 5.4, 6, A); b(0, 8.8, -6.6, 4.4, 3.4, 3.4, {104, 80, 66}); b(0, 9.4, -8.9, 2.2, 1.9, 1.6, P2)
            for i = 0, 4 do b(cos(rad(i * 72 + 90)) * 1.7, 9.4 + sin(rad(i * 72 + 90)) * 1.7, -9, 0.6, 1.7, 0.6, P2, RZ(i * 72)) end
            ik(function(s) b(s * 1.9, 11.2, -5.6, 1.7, 0.4, 0.4, SY, RZ(s * 14)); b(s * 0.6, 6.7, -8, 0.8, 1.6, 0.4, DS); b(s * 3, 0.6, -0.8, 3.4, 1.2, 4.4, P2) end)
            b(0, 13, -2.6, 6, 1.6, 5.4, {250, 196, 60}); b(0, 12.3, -3, 7.8, 0.6, 7.4, {230, 176, 50}); b(0, 13.4, -5.8, 1.8, 1.8, 0.8, {255, 250, 200}, nil, NE); b(0, 7, -5.6, 3.6, 0.8, 3, {40, 26, 24})
            y0 = 7.4; ko = {6, 5.6, -0.6}
            KC = function(a, s) a(0, 0, 0, 2.8, 3, 3.4, A); a(0, -0.6, -3.4, 2.4, 2.4, 4.4, B2); a(s * 0.4, -0.8, -6.6, 4.6, 1.8, 3, P2); for i = -2, 2 do a(s * 0.4 + i * 0.95, -0.9, -9.2, 0.7, 0.9, 3, DS, RY(i * -7)) end end
        elseif tur == "golem" then
            local A, B2 = {98, 70, 138}, {70, 48, 104}
            ik(function(s) b(s * 2.8, 2.4, 0.4, 3.8, 5, 4.4, B2, RY(s * 6)) end)
            b(0, 7, 0.4, 7, 5, 6, A, RY(4)); b(0, 11, 0.4, 10.8, 5, 7.4, B2, RY(-3)); b(0, 10.6, -3.6, 3.2, 3.2, 1, nx, RZ(45), NE); b(0, 15.4, -1.4, 5, 4, 5, A, RY(4))
            ik(function(s) b(s * 1.2, 15.8, -4, 1.2, 0.8, 0.4, {255, 250, 255}, RZ(s * -14), NE); b(s * 5.8, 13.4, 0.4, 4, 3.6, 5, A, RZ(s * 12)) end) b(0, 13.9, -4, 3, 0.5, 0.4, SY)
            for i, e in ipairs({{0, 17, 0.4, 5, 0}, {1.6, 16.8, 0.8, 4, -22}, {-1.6, 16.8, 0.8, 4, 22}, {5.8, 14.8, 1, 5.4, -20}, {-5.8, 14.8, 1, 5.4, 20}, {2.4, 12, 3.6, 6, -30}, {-2.4, 12, 3.6, 6, 30}}) do local T0 = Y.T; Y.T = T0 * CFrame.new(e[1] * S, e[2] * S, e[3] * S) * RZ(e[5]) * RX(i > 5 and 40 or 0); Y.add(0, e[4] * 0.3, 0, 1.6, e[4] * 0.7, 1.6, i % 2 == 0 and {150, 110, 240} or {238, 130, 230}, RY(45), {k = g}); Y.add(0, e[4] * 0.72, 0, 0.8, e[4] * 0.4, 0.8, nx, RY(45), {k = g, n = NE}); Y.T = T0 end
            y0 = 13.8; ko = {7.8, 11.4, 0.4}
            KC = function(a, s) a(0, 0, 0, 3.2, 3.6, 4, B2); a(0, -0.4, -4, 2.4, 2.6, 5, A); a(0, -0.5, -8.4, 4.6, 4.6, 4.6, B2, RZ(8)); for i = -1, 1 do a(i * 1.4, -0.4, -11.2, 1, 1, 2.2, nx, RZ(45), NE) end end
        elseif tur == "gardiyan" then
            local D1, D2 = {58, 62, 74}, {40, 42, 52}
            ik(function(s) b(s * 1.8, 2.4, 0, 1.1, 4.4, 1.1, KEM); b(s * 1.8, 0.5, -0.6, 2, 1, 3.2, D1); b(s * 1.8, 3, -0.2, 1.8, 1.8, 1.8, D1) end)
            b(0, 5.2, 0, 5.4, 1.6, 3, D2); b(0, 7.2, 0.2, 1, 4, 1, KEM); for i = 0, 2 do b(0, 7.4 + i * 1.3, -0.3, 4.6 - i * 0.2, 0.6, 2.8, KEM) end b(0, 11.4, 0, 7, 2.2, 3.8, D1); b(0, 10.6, -2, 2.4, 2.6, 0.5, SR_)
            b(0, 13.2, 0, 1.2, 1.6, 1.2, KEM); b(0, 15.4, -0.4, 3.8, 3.4, 3.8, KEM); b(0, 13.4, -0.8, 2.8, 1, 2.8, {206, 200, 180}); ik(function(s) b(s * 0.95, 15.5, -2.4, 1.1, 1.1, 0.4, SY); b(s * 0.95, 15.5, -2.55, 0.6, 0.6, 0.4, nx, nil, NE); b(s * 4, 12.2, 0, 2.8, 2.4, 4.2, D2, RZ(s * -16)); b(s * 4.4, 13.8, 0, 0.7, 1.9, 0.7, AC, RZ(s * -20)); b(s * 1.9, 17.4, -0.2, 0.9, 2.6, 0.9, D1, RZ(s * -30)) end)
            b(0, 17.3, -0.2, 4.4, 1.2, 4.4, D1); b(0, 14.4, -2.4, 0.5, 0.8, 0.4, SY); b(0, 9.6, 2.2, 6, 9.6, 0.5, {116, 26, 34}, RX(-5)); b(0, 4, 2.7, 6.6, 3.6, 0.5, {92, 20, 28}, RX(-9))
            y0 = 11; ko = {5.6, 11.4, 0}
            KC = function(a, s)
                a(0, 0, 0, 1.8, 2, 2, D1); a(0, -0.3, -2.6, 1, 1, 4, KEM); a(0, -0.3, -5.6, 1.6, 1.6, 2.6, D1)
                if s == 1 then a(0, 0.2, -7.2, 0.8, 5, 0.8, {92, 64, 40}, nil, WB); a(0, 3, -7.2, 4.4, 0.7, 1, SR_); a(0, 9, -7.2, 1.7, 11.6, 0.5, AC); a(0, 9, -7.2, 0.5, 11, 0.7, MT); a(0, 15.4, -7.2, 1.2, 1.9, 0.45, AC, RZ(45))
                else a(0, -0.2, -7, 1.4, 1.4, 1.4, KEM); for q = 0, 3 do a(0, -1.4 - q * 1.3, -7, q % 2 == 0 and 0.5 or 1.1, 1.5, q % 2 == 0 and 1.1 or 0.5, MT) end a(0, -7.6, -7, 3, 3, 3, KY, RY(45) * RX(45)); a(0, -7.6, -7, 4.2, 0.8, 0.8, AC); a(0, -7.6, -7, 0.8, 4.2, 0.8, AC); a(0, -7.6, -7, 0.8, 0.8, 4.2, AC) end
            end
        elseif tur == "fener" then
            local A, B2 = {38, 56, 72}, {26, 38, 52}
            b(0, 8, 3, 10, 9.4, 11, A); b(0, 8, 3, 8, 11, 9, B2); b(0, 12.2, -3, 9, 1.8, 3, A); b(0, 3.8, -3.6, 9.4, 1.8, 4.4, B2); b(0, 8, -2.7, 8, 6.4, 0.6, {14, 10, 18})
            for i = -3, 3 do b(i * 1.3, 10.4, -4.1, 0.8, 2.6 - abs(i) * 0.2, 0.7, DS, RZ(i * -4)); b(i * 1.3 + 0.5, 5.6, -5.2, 0.8, 2.8, 0.7, DS, RZ(i * 4)) end
            ik(function(s) b(s * 4.6, 11.8, -2.6, 1.9, 1.9, 1, {240, 255, 200}, nil, NE); b(s * 4.6, 11.8, -3.2, 0.7, 0.9, 0.4, SY); b(s * 4.2, 8, -3, 1.6, 7, 3, A) end)
            b(0, 8, 9.6, 3, 5, 3, B2); b(0, 9, 12, 0.8, 9, 4, {50, 120, 130}, RX(8)); b(0, 14.6, 3.6, 0.8, 4, 6, {50, 120, 130}, RX(-14))
            b(0, 15, -1.6, 0.6, 5, 0.6, B2, RX(-28)); b(0, 17.6, -5.2, 0.6, 0.6, 5.6, B2); b(0, 16.4, -8, 0.5, 2.4, 0.5, B2); b(0, 14.6, -8, 2.3, 2.3, 2.3, {255, 246, 140}, RY(45) * RX(45), NE)
            y0 = 8; ko = {5.6, 6.6, 2}
            KC = function(a, s) a(0, 0, 0, 1.4, 2, 2.4, B2); a(s * 2.4, -0.6, -1.6, 4.6, 0.7, 4, {50, 120, 130}, RZ(s * -14)); for i = 0, 2 do a(s * (2 + i * 1.6), -0.9, -4, 0.5, 0.5, 2.6, DS, RY(s * -16)) end end
        else   -- robot
            local A, B2 = {150, 110, 60}, {84, 90, 104}
            ik(function(s) b(s * 3.4, 1.6, 0.4, 2.6, 3.2, 9, KY); for i = -1, 1 do b(s * 3.4, 1.6, 0.4 + i * 2.9, 3, 1.9, 1.9, MT, RX(45)) end end)
            b(0, 3.6, 0.4, 4.6, 1.2, 6, B2); b(0, 8, 0.4, 9, 7.6, 6.6, A); b(0, 9.4, -3, 5.4, 2.6, 0.6, KY); ik(function(s) b(s * 1.4, 9.4, -3.4, 1.5, 1.5, 0.4, nx, nil, NE); b(s * 4, 5.2, -2.7, 0.9, 0.9, 0.9, MT); b(s * 3, 12.6, 2.6, 1.4, 4, 1.4, B2); b(s * 3, 14.8, 2.6, 1.9, 0.6, 1.9, KY) end) serit(Y, 0, 5.4, -2.9, 8.8, 1.2, 0.6, g); b(0, 7, -3.1, 4, 1.2, 0.4, MT)
            b(0, 12.6, -0.4, 2, 1.8, 2, KY); b(0, 15, -0.8, 6.6, 3.8, 5, B2); b(0, 15.2, -3.5, 5.2, 1.7, 0.5, SY); b(0, 15.2, -3.8, 2, 1.3, 0.4, {255, 40, 40}, nil, NE); b(0, 17.6, 0.6, 0.4, 2.4, 0.4, MT); b(0, 19, 0.6, 1, 1, 1, {255, 40, 40}, RY(45), NE); b(0, 13.2, -3.2, 4.4, 0.6, 0.6, MT)
            y0 = 9; ko = {6, 9.6, 0}
            KC = function(a, s)
                a(0, 0, 0, 2.6, 3, 3, B2); a(0, 0, -3.4, 1.4, 1.4, 5, MT); a(0, 0, -6.4, 2.4, 2.4, 1.6, SR_)
                if s == 1 then for q = 0, 3 do a(0, 0, -9.6, 0.5, 6, 2.5, q % 2 == 0 and AC or MT, RX(q * 45)) end a(0, 0, -9.6, 1, 1.4, 1.4, KZ, RX(45)) else ik(function(u) a(0, u * 1.4, -8.6, 1.4, 1, 4, B2, RX(u * 14)); a(0, u * 1.2, -11, 1.4, 0.8, 2, AC, RX(u * -24)) end) end
            end
        end
        m.o = {}
        for i, s in ipairs({-1, 1}) do
            local ox, oy, oz = s * ko[1], ko[2], ko[3]
            local k = Y.har(ox, oy, oz, {u = 1}); m[i] = k; m.o[i] = {ox * S, oy * S, oz * S}
            KC(function(x, y, z, p, q, r, col, ro, n) Y.add(ox + x, oy + y, oz + z, p, q, r, col, ro, {k = k, n = n}) end, s)
        end
        m.y0 = y0 * S; Y.S = 1
        -- yakalayan portal: en cok 4 tane, canavarlar paylasir (elde 8 portal var: 4 canavar + 2 Azrail + 1 sandik)
        P.cpr = P.cpr or {}
        if #P.cpr < 4 then local q = Y.har(0, -16, 0, {u = 1}); Y.add(0, -16, 0, 13.4, 13.2, 1.8, P.renk(), nil, {n = PO, k = q, tr = 1}); P.hub[#P.hub + 1] = {c = P.sonRenk}; P.cpr[#P.cpr + 1] = q; m.a = q; m.asil = true
        else m.a = P.cpr[#P.can % 4 + 1] end
        Y.S = S0
        return m
    end
    -- ===== AZRAIL: kara pelerin, kuru kafa, tirpan; portali onunde tasir. Portal merkezi yerel (0, 0, 0), kendisi +z tarafinda =====
    local function azrail(Y, k)
        local PL, P2 = {26, 24, 34}, {40, 36, 52}
        local function b(x, y, z, a, c, d, col, r, n) Y.add(x, y, z, a, c, d, col, r, {k = k, n = n}) end
        for _, s in ipairs({1, -1}) do b(s * 7.4, 0, 0, 1.3, 14.4, 2.2, P2); b(0, s * 7.2, 0, 16, 1.3, 2.2, P2); b(s * 7.4, 7.6, 0, 2, 2, 2, {150, 60, 255}, RZ(45), NE); b(s * 7.4, -7.2, 0, 2, 2, 2, {150, 60, 255}, RZ(45), NE) end   -- portal cercevesi
        b(0, -1.6, 6, 7.6, 7, 5.4, PL); b(0, -5.4, 6.2, 9.4, 3, 6.8, P2); b(0, -7.4, 6.4, 10.6, 1.4, 8, PL, RY(8)); b(0, 3.6, 6, 6.4, 4, 4.8, PL); b(0, 5.6, 6, 9, 2, 4.6, P2)
        b(0, 9, 6.4, 5, 5, 5, PL); b(0, 12, 7, 3.6, 2, 4, PL, RX(-16)); b(0, 9, 4.1, 3.4, 3.6, 1.6, KEM); b(0, 7.4, 3.9, 2.2, 1.2, 1.4, {206, 200, 180})
        for _, s in ipairs({1, -1}) do
            b(s * 0.8, 9.3, 3.2, 0.9, 0.9, 0.4, {255, 40, 60}, nil, NE); b(s * 5.4, 4.4, 4, 2.6, 3, 5, PL, RY(s * 26)); b(s * 6.8, 3, 1.6, 1.1, 1.1, 2.4, KEM, RY(s * 14))
        end
        b(8.6, 4, 4, 0.7, 22, 0.7, {84, 58, 38}, RZ(-4), WB); b(7.6, 5, 2.6, 1.4, 1.4, 3.4, KEM)
        for i = 0, 4 do local a = rad(i * 15); b(9.4 - sin(a) * 9.4 - 0.4, 15 - (1 - cos(a)) * 11, 4, 3, 2 - i * 0.3, 0.5, i == 4 and {235, 240, 250} or AC, RZ(i * 15)) end
    end
    -- ===== HEYKEL: kaide, pelerin, zirh, migfer, iki elle tutulan kilic. Yuzu +z. o.kol: eksik omuz, o.goz: goz rengi, o.t: tema =====
    local function heykel(Y, k, x, z, c1, c2, o)
        o = o or {}
        local M = o.t and TM[o.t]; if M and not o.duz then c1 = ({{158, 206, 230}, {132, 140, 112}, {92, 74, 74}, {150, 128, 100}, {140, 112, 176}, {150, 152, 162}, {112, 158, 160}, {142, 138, 130}})[o.t]; c2 = ton(c1, 0.72) end
        local au, gz = {226, 184, 72}, o.goz or {80, 255, 160}
        local mal = o.t == 1 and IB or o.t == 6 and SB or nil
        local function b(px, y, pz, a, h, d, col, r, n) Y.add(x + px, y, z + pz, a, h, d, col, r, {k = k, n = n}) end
        b(0, 0.6, 0, 7, 1, 7, c2, nil, mal); b(0, 1.4, 0, 5.8, 0.7, 5.8, ton(c2, 1.12)); b(0, 1.42, 0, 6, 0.24, 6, au)
        for _, s in ipairs({1, -1}) do b(s * 0.95, 2.5, 0.1, 1.4, 1.8, 1.7, c2) end
        b(0, 4.1, 0, 3.6, 1.9, 2.4, c1, nil, mal); b(0, 3.6, 0.9, 1.5, 2.6, 0.9, ton(c1, 0.85)); b(0, 5.2, 0, 3.7, 0.5, 2.5, au)
        b(0, 6.8, 0, 3.8, 2.8, 2.3, c1, nil, mal); b(0, 7, 1.15, 2, 1.6, 0.4, au, RZ(45)); b(0, 5.6, -1.5, 4.6, 6.6, 0.6, M and ton(M.nx, 0.55) or {120, 40, 44}, RX(5)); b(0, 2.4, -1.9, 5.2, 1.6, 0.6, M and ton(M.nx, 0.45) or {96, 32, 36}, RX(10))
        for _, s in ipairs({1, -1}) do if o.kol ~= s then b(s * 2.5, 7.9, 0, 1.9, 1.6, 2.6, au, RZ(s * -14)); b(s * 2.5, 6.2, 0.5, 1.1, 2.4, 1.2, c2, RX(-24)); b(s * 1.3, 5.3, 1.7, 2.4, 0.9, 0.9, c1, RY(s * 34)) end end
        b(0, 8.7, 0, 1.3, 0.9, 1.3, c2); b(0, 10.1, 0, 2.6, 2.5, 2.7, c1, nil, mal); b(0, 10.3, 1.3, 2.2, 0.7, 0.4, {18, 18, 24}); b(0, 9.4, 1.35, 0.5, 1.4, 0.5, au); b(0, 11.4, 0, 2.8, 0.4, 2.9, au); b(0, 12.2, -0.3, 0.6, 1.5, 3, M and M.nx or {200, 60, 60}, RX(-8))
        for _, s in ipairs({1, -1}) do b(s * 0.6, 10.3, 1.5, 0.6, 0.45, 0.25, gz, nil, NE) end
        b(0, 5.4, 2.4, 0.7, 1.9, 0.7, {92, 64, 40}); b(0, 4.6, 2.4, 2.8, 0.5, 0.7, au); b(0, 3, 2.4, 0.9, 3, 0.35, AC); b(0, 6.4, 2.4, 0.8, 0.8, 0.8, M and M.nx or KZ, RZ(45), M and NE or nil)
    end
    -- ===== BULMACA KAPISI: iki kanat + kilit. l = {{parca, x, y, z, aci}}: acilinca gidecegi yer. zb: kapi duzlemi, kx: orta =====
    local function kapi(Y, O, t, kx, zb)
        local M = TM[t]; local nx = M.nx; local l = {}
        local HK, GW = 12.6, 4.6   -- kanat boyu, eni
        -- sabit cerceve
        for _, s in ipairs({1, -1}) do Y.add(kx + s * 5.7, 6.9, zb - 0.7, 1.4, 13.8, 1.8, ton(M.alt[1], 1.1), nil, mt(M.alt[2])); Y.add(kx + s * 5.7, 0.7, zb - 0.9, 2.2, 1.4, 2.6, ton(M.alt[1], 0.8)); Y.add(kx + s * 5, 6.8, zb - 1.7, 0.3, 12, 0.3, nx, nil, mt(NE)); Y.add(kx + s * 5.7, 14.4, zb - 0.9, 2, 1.6, 2.4, SR_) end
        Y.add(kx, 14.2, zb - 0.7, 10, 1.6, 1.8, ton(M.alt[1], 1.2), nil, mt(M.alt[2]))
        local function kn(hx, hy, o) o.u = 1; return Y.har(kx + hx, hy, zb, o) end
        for i, s in ipairs({1, -1}) do
            local k, x = nil, s * (GW / 2 + 0.14)
            local function b(px, y, pz, a, h, d, col, r, n) Y.add(kx + px, y, zb + pz, a, h, d, col, r, {k = k, n = n}) end
            if t == 2 or t == 6 then   -- donen agir kanat
                k = kn(s * (GW + 0.2), 0, {a = {0, 1, 0}}); l[i] = {k, 0, 0, 0, s * 96}
                b(x, 6.4, 0, GW, HK, 0.7, t == 2 and {112, 78, 46} or {92, 66, 44}, nil, WB); for _, y in ipairs({2, 6.4, 10.8}) do b(x, y, 0, GW, 0.9, 0.9, t == 2 and {74, 52, 32} or KY) end
                if t == 2 then for q = 0, 3 do b(x - 1.4 + q, 9 - q * 1.7, -0.5, 0.4, 5, 0.3, {70, 140, 54}, RZ(q * 14 - 20)); b(x - 1 + q * 0.8, 10.4 - q * 2.2, -0.6, 1.1, 0.8, 0.3, {104, 176, 74}, RZ(30)) end else for a = 0, 1 do for q = 0, 2 do b(x - 1.2 + a * 2.4, 2 + q * 4.4, -0.7, 0.6, 0.6, 0.5, AC, RZ(45)) end end end
            elseif t == 3 or t == 4 then   -- yere gomulur / yukari kalkar
                k = kn(x, 0, {}); l[i] = {k, 0, t == 3 and -13.2 or 13, 0, 0}
                if t == 3 then b(x, 6.4, 0, GW, HK, 0.8, {48, 38, 40}, nil, OB); for q = 0, 2 do b(x + (q - 1) * 1.1, 3 + q * 3.6, -0.36, 0.36, 4, 0.3, nx, RZ(q % 2 == 0 and 24 or -26), NE) end b(x, 12.3, -0.1, GW, 0.6, 0.9, {255, 180, 40}, nil, NE)
                else for q = -1, 1 do b(x + q * 1.5, 6.4, 0, 0.7, HK, 0.7, MT) ; b(x + q * 1.5, 0.3, 0, 0.5, 0.6, 0.5, AC, RY(45)) end for _, y in ipairs({2.4, 6.4, 10.4}) do b(x, y, 0, GW, 0.8, 0.9, KY) end b(x, 12.2, 0, GW, 1, 1, {112, 80, 48}, nil, WB) end
            elseif t == 8 then   -- ust ve alt parca
                k = kn(0, 0, {}); l[i] = {k, 0, s == 1 and 6.5 or -6.9, 0, 0}
                local y0 = s == 1 and 9.7 or 3.3; 
                b(0, y0, 0, 9.4, 6.1, 0.8, {86, 90, 102}); serit(Y, kx, y0 - s * 2.4, zb, 9.4, 1.2, 1, k); for _, q in ipairs({1, -1}) do b(q * 3.6, y0 + s * 0.6, -0.3, 1.2, 3.4, 0.8, {116, 122, 136}); b(q * 1.4, y0 + s * 1.6, -0.5, 0.6, 0.6, 0.4, MT, RZ(45)) end
            else   -- yana kayar
                k = kn(x, 0, {}); l[i] = {k, s * 4.75, 0, t == 7 and 0 or 0, 0}
                local col = t == 1 and {150, 212, 240} or t == 5 and {120, 84, 190} or {58, 120, 130}
                b(x, 6.4, 0, GW, HK, 0.6, col, nil, t == 1 and IB or nil)
                if t == 7 then for q = 0, 2 do b(x, 2.2 + q * 4.2, -0.2, GW, 0.8, 0.8, {40, 86, 98}) end b(x, 6.4, -0.4, 1.6, 1.6, 0.6, nx, RZ(45), NE)
                else for q = 0, 2 do b(x + (q - 1) * 1.2, 3.4 + q * 3, -0.2, 0.9, 5.4, 0.7, ton(col, 1.18), RZ(s * (12 - q * 12)), t == 1 and IB or nil) end b(x - s * 1.9, 6.4, -0.25, 0.3, HK - 0.6, 0.5, nx, nil, NE) end
            end
        end
        local kl = Y.har(kx, 6.6, zb - 1.7, {a = {0, 0, 1}, u = 1})   -- kilit: kapiya degmez
        for _, r in ipairs({0, 45}) do Y.add(kx, 6.6, zb - 1.7, 3.6, 3.6, 0.6, SR_, RZ(r), {k = kl}) end for _, r in ipairs({0, 60, 120}) do Y.add(kx, 6.6, zb - 2.1, 0.7, 3.4, 0.4, KY, RZ(r), {k = kl}) end Y.add(kx, 6.6, zb - 2.2, 1.2, 1.2, 0.6, nx, RZ(45), {k = kl, n = NE})
        O.kpl = l; O.kilit = kl
    end
    -- ===== DEV SALON: 72 x 72, tavani yuksek. t'ye gore dev tuzak + ortada dev simge. h: yari genislik, H2: tavan =====
    local function salon(Y, t, h, H2, R, P)
        local M = TM[t]; local nx = M.nx
        local function yr(k) local r = {}; for i, q in ipairs(k) do r[i] = {q[1], q[2] or 0, q[3] or 0, q[4] or 0, q[5] or 0} end return r end
        -- yerde halka + kose sutunlari
        for i = 0, 7 do Y.add(cos(rad(i * 45)) * 22, 0.05, sin(rad(i * 45)) * 22, 0.8, 0.14, 18.2, nx, RY(-i * 45), mt(NE)) end
        for _, a in ipairs({1, -1}) do for _, b in ipairs({1, -1}) do local x, z = a * (h - 4), b * (h - 4); Y.add(x, H2 / 2, z, 4, H2, 4, ton(M.alt[1], 1.05), RY(45), mt(M.alt[2])); Y.add(x, 2, z, 6.4, 4, 6.4, ton(M.alt[1], 0.8), RY(45), mt(M.alt[2])); Y.add(x, 14, z, 5, 1, 5, nx, RY(45), mt(NE)); Y.add(x, H2 - 3, z, 7, 3, 7, ton(M.alt[1], 0.85), RY(45), mt(M.alt[2])) end end
        if t == 1 then   -- donmus gol + buzdan dev el
            for _, r in ipairs({0, 45}) do Y.add(0, 0.12, 0, 26, 0.2, 26, {176, 226, 246}, RY(r), mt(IB)) end
            for i = 0, 11 do local a = rad(i * 30); dikit(Y, cos(a) * 15, -0.4, sin(a) * 15, 4 + (i * 5) % 4 * 1.6, 2.2, {190, 234, 250}, RY(-i * 30) * RZ(-18), mt(IB)) end
            local k = Y.har(0, -34, 0, {a = {1, 0, 0}, k = yr({{0}, {0.9}, {1.6, 0, 34}, {2.3, 0, 34}, {2.9, 0, 34, 0, -72}, {3.7, 0, 34, 0, -72}, {4.8, 0, 34}, {6}}), z = {0, 4, 0, 44, 10, 44}, q = 2.5, r = 130, v = {"n", 8, 15, 3.4, 0, 16, 0}})
            local A, B2 = {158, 214, 240}, {118, 180, 216}
            Y.add(0, -30, 0, 7, 10, 6, B2, nil, {k = k, n = IB}); Y.add(0, -20.6, 0, 13, 9, 5, A, nil, {k = k, n = IB})
            for i = 0, 3 do local x = -4.9 + i * 3.25; Y.add(x, -13, 0, 2.6, 7, 3.4, A, RZ((1.5 - i) * 3), {k = k, n = IB}); Y.add(x * 1.1, -7, -0.6, 2.2, 6, 2.8, B2, RX(-10), {k = k, n = IB}); Y.add(x * 1.14, -3.2, -1.4, 1.2, 3.4, 1.4, {236, 248, 255}, RX(-22), {k = k}) end
            Y.add(8, -19, 0, 3, 8, 3.4, A, RZ(-42), {k = k, n = IB}); Y.add(11.2, -14.4, -0.4, 2.2, 5, 2.6, B2, RZ(-20), {k = k, n = IB})
        elseif t == 2 then   -- iki dev kutuk sarkaci + agac
            for i, s in ipairs({1, -1}) do local k = Y.har(s * 14, H2 - 6, 0, {a = {1, 0, 0}, g = 34, s = 4.6, f = i * 0.5, r = 130, v = {"x", 4.6, 4.6, 9, 0, -(H2 - 6) + 8, 0}})
                for _, z in ipairs({6, -6}) do Y.add(s * 14, H2 / 2 + 3, z, 0.8, H2 - 18, 0.8, {150, 120, 80}, nil, {k = k}) end for _, r in ipairs({0, 45}) do Y.add(s * 14, 8, 0, 7, 7, 19, {112, 78, 48}, RZ(r), {k = k, n = WB}) end
                for _, z in ipairs({1, -1}) do Y.add(s * 14, 8, z * 9.7, 5, 5, 1, {200, 160, 108}, RZ(22), {k = k}); Y.add(s * 14, 8, z * 5, 8.4, 8.4, 1.2, MT, RZ(22), {k = k}); for q = 0, 3 do local v = RZ(q * 90) * V(0, 4.6, 0); Y.add(s * 14 + v.X, 8 + v.Y, z * 5, 1.2, 2.4, 1.2, KZ, RZ(q * 90), {k = k}) end end
                Y.add(s * 14, H2 - 4, 0, 4, 3, 18, {84, 58, 36}, nil, mt(WB)) end
            for _, r in ipairs({0, 45}) do Y.add(0, 18, 0, 6, 36, 6, {98, 68, 42}, RY(r), mt(WB)) end for i = 0, 5 do local a = i * 60; Y.add(cos(rad(a)) * 5, 1.4, sin(rad(a)) * 5, 7, 2.6, 2.4, {88, 60, 38}, RY(-a) * RZ(-22), mt(WB)) end
            for i, e in ipairs({{0, 40, 0, 18}, {8, 35, 3, 12}, {-8, 36, -3, 13}, {2, 34, -8, 11}, {-2, 35, 8, 11}}) do Y.add(e[1], e[2], e[3], e[4], e[4] * 0.62, e[4], i % 2 == 0 and {74, 144, 56} or {60, 124, 48}, RY(i * 24), mt(GB)) end
        elseif t == 3 then   -- yanardag + dusen kayalar
            for i = 0, 3 do for _, r in ipairs({0, 45}) do Y.add(0, 2 + i * 4.4, 0, 22 - i * 4.6, 4.5, 22 - i * 4.6, i % 2 == 0 and {46, 37, 39} or {56, 44, 45}, RY(r + i * 8), mt(OB)) end end
            Y.add(0, 18, 0, 6, 1.4, 6, nx, RY(20), mt(NE)); for i = 0, 3 do local v = RY(i * 90 + 30) * V(8, 0, 0); Y.add(v.X, 8.6, v.Z, 1.4, 18, 1, nx, RY(i * 90 + 30) * RZ(28) * RY(90), mt(NE)) end
            for i = 1, 3 do local a = rad(i * 120); local x, z = cos(a) * 20, sin(a) * 20
                local k = Y.har(x, H2 - 9, z, {a = {1, 0, 0.3}, k = yr({{0}, {i * 1.1}, {i * 1.1 + 0.25, 0, 1.2}, {i * 1.1 + 1.15, 0, -(H2 - 14)}, {i * 1.1 + 2.2, 0, -(H2 - 14)}, {i * 1.1 + 4, 0, 0}, {6.4}}), lp = 1, r = 130, v = {"x", 5, 5, 5, 0, 0, 0}})
                for _, q in ipairs({I0, RY(45), RX(45)}) do Y.add(x, H2 - 9, z, 8.6, 8.6, 8.6, {50, 40, 42}, q, {k = k, n = OB}) end Y.add(x, H2 - 9, z, 9.2, 0.8, 9.2, nx, RZ(24), {k = k, n = NE}); Y.add(x, H2 - 9, z, 0.8, 9.2, 9.2, nx, RY(30), {k = k, n = NE})
                for _, r in ipairs({0, 45}) do Y.add(x, 0.1, z, 11, 0.16, 11, {120, 30, 24}, RY(r)) end end
        elseif t == 4 then   -- dev matkap
            local k = Y.har(0, H2 - 4, 0, {k = yr({{0}, {0.6, 0, -1, 0, 60}, {1.2, 0, 0, 0, 160}, {2, 0, -(H2 - 34), 0, 700}, {3.4, 0, -(H2 - 34), 0, 1700}, {5, 0, 0, 0, 2160}}), lp = 1, r = 130, v = {"x", 7, 14, 7, 0, -15, 0}})
            for _, r in ipairs({0, 45}) do Y.add(0, H2 - 8, 0, 12, 8, 12, {86, 92, 106}, RY(r), {k = k}) end
            for i = 0, 5 do local w = 13 - i * 2.1; for _, r in ipairs({0, 45}) do Y.add(0, H2 - 13.6 - i * 3.3, 0, w, 3.4, w, i % 2 == 0 and {150, 156, 170} or {118, 124, 138}, RY(r + i * 24), {k = k}) end Y.add(0, H2 - 13.6 - i * 3.3, 0, w * 1.44, 0.9, 1.6, KZ, RY(i * 40) * RZ(8), {k = k}) end
            for _, r in ipairs({0, 45}) do Y.add(0, 0.1, 0, 22, 0.16, 22, {52, 42, 34}, RY(r)) end serit(Y, 0, 0.2, 14, 22, 0.2, 1.6, nil, RX(0)); serit(Y, 0, 0.2, -14, 22, 0.2, 1.6)
            for i = 0, 5 do local a = rad(i * 60 + 20); local x, z = cos(a) * 26, sin(a) * 26; Y.add(x, 2.6, z, 7, 5.2, 6, {92, 76, 60}, RY(i * 37), mt(SB)); Y.add(x, 5, z, 3, 2.6, 2.6, i % 2 == 0 and nx or {90, 230, 255}, RY(i * 50) * RX(30), mt(NE)) end
        elseif t == 5 then   -- donen lazer kristali
            for _, r in ipairs({0, 45}) do Y.add(0, 2, 0, 12, 4, 12, {56, 40, 82}, RY(r)) end
            local k = Y.har(0, 0, 0, {w = 34, r = 130, sv = 1}); dikit(Y, 0, 4.4, 0, 34, 7, {150, 96, 240}, nil, {k = k}); for i = 0, 3 do dikit(Y, cos(rad(i * 90)) * 3.6, 4.4, sin(rad(i * 90)) * 3.6, 16, 3, i % 2 == 0 and {238, 130, 230} or {120, 90, 230}, RY(-i * 90) * RZ(-16), {k = k}) end
            for i, y in ipairs({5.4, 6.8}) do Y.add(0, y, 0, i == 1 and 52 or 1, 0.9, i == 1 and 1 or 52, i == 1 and {255, 60, 190} or {90, 230, 255}, nil, {k = k, n = NE}) end
           
            for i = 0, 7 do local a = rad(i * 45 + 22); dikit(Y, cos(a) * 28, -0.4, sin(a) * 28, 7 + i % 3 * 3, 2.6, i % 2 == 0 and {150, 110, 240} or {238, 130, 230}, RY(-i * 45 - 22) * RZ(-14)) end
        elseif t == 6 then   -- capraz dev baltalar
            for i, s in ipairs({1, -1}) do local k = Y.har(s * 12, H2 - 5, 0, {a = {1, 0, 0}, g = 36, s = 3.9, f = i * 0.5, r = 130, v = {"x", 2, 7, 10, 0, -(H2 - 5) + 10, 0}})
                Y.add(s * 12, H2 / 2 + 6, 0, 1.6, H2 - 24, 1.6, KY, nil, {k = k}); for q = 0, 6 do Y.add(s * 12, 22 + q * 6, 0, 2.6, 2, 2.6, MT, RY(q * 45), {k = k}) end Y.add(s * 12, 17, 0, 2.4, 6, 6, {70, 74, 88}, nil, {k = k})
                for q = -4, 4 do local a = rad(q * 15); Y.add(s * 12, 20 - cos(a) * 13, sin(a) * 14, 1.4, 6, 4.2, MT, RX(-q * 15), {k = k}); Y.add(s * 12, 20 - cos(a) * 16.6, sin(a) * 17.6, 0.6, 2.4, 5, q % 2 == 0 and AC or KZ, RX(-q * 15), {k = k}) end
                Y.add(s * 12, H2 - 3, 0, 5, 3, 9, KY) end
            Y.add(0, 1.4, 0, 9, 2.8, 9, {66, 68, 78}, nil, mt(SB)); Y.add(0, 3.6, 0, 7, 1.6, 7, {80, 82, 92}, nil, mt(SB)); Y.add(0, 8, 0, 5, 7.4, 5, KEM); Y.add(0, 4.6, -0.6, 3.6, 1.8, 4, {206, 200, 180}); for _, s in ipairs({1, -1}) do for _, u in ipairs({1, -1}) do Y.add(u * 1.2, 8.4, s * 2.6, 1.5, 1.7, 0.5, nx, nil, mt(NE)) end end
        elseif t == 7 then   -- girdap + dokunaclar
            for i = 0, 2 do for _, r in ipairs({0, 45}) do Y.add(0, 0.1 + i * 0.05, 0, 24 - i * 7, 0.2, 24 - i * 7, ({{28, 96, 120}, {24, 74, 100}, {10, 24, 40}})[i + 1], RY(r + i * 15)) end end
            for i = 0, 3 do local a = rad(i * 90 + 45); local x, z = cos(a) * 8, sin(a) * 8; local T0 = Y.T; Y.T = T0 * CFrame.new(x, 0, z) * RY(-(i * 90 + 45))
                local k = Y.har(0, 0, 0, {a = {0, 0, 1}, k = yr({{0}, {0.5 + i * 0.9, 0, 0, 0, 12}, {1 + i * 0.9, 0, 0, 0, 14}, {1.35 + i * 0.9, 0, 0, 0, -74}, {2 + i * 0.9, 0, 0, 0, -74}, {3 + i * 0.9}, {6.2}}), lp = 1, r = 130, v = {"x", 3, 13, 2.6, 0, 14, 0, 1 + i * 0.9, 2 + i * 0.9}})
                for q = 0, 6 do local w = 5.4 - q * 0.6; Y.add(0, 2 + q * 4, 0, w, 4.3, w, q % 2 == 0 and {150, 60, 110} or {126, 48, 96}, RY(q * 12), {k = k}); if q > 0 then Y.add(w / 2 + 0.1, 2 + q * 4, 0, 0.7, 1.6, 1.6, {250, 190, 210}, RX(45), {k = k}) end end Y.T = T0 end
            for i = 0, 3 do local a = rad(i * 90); local x, z = cos(a) * 27, sin(a) * 27; Y.add(x, 7, z, 3.4, 14, 3.4, {184, 176, 154}, RY(i * 9)); Y.add(x, 14.6, z, 4.8, 1.4, 4.8, {200, 192, 170}, RY(i * 9)); Y.add(x, 0.8, z, 5, 1.6, 5, {170, 162, 140}, RY(i * 9)) end
        else   -- dort dev pres
            for i = 0, 3 do local x, z = (i % 2 == 0 and 1 or -1) * 13, (i < 2 and 1 or -1) * 13; local o = i * 0.75
                local k = Y.har(x, 0, z, {k = yr({{0}, {o}, {o + 0.2, 0, -1.4}, {o + 0.4, 0, -1.4}, {o + 0.72, 0, -(H2 - 32)}, {o + 1.5, 0, -(H2 - 32)}, {o + 2.9}, {5.6}}), lp = 1, r = 130, v = {"x", 8, 3.2, 8, 0, H2 - 29, 0, o + 0.4, o + 1.5}})
                Y.add(x, H2 - 28, z, 18, 6, 18, {96, 100, 114}, nil, {k = k}); Y.add(x, H2 - 31.4, z, 16, 1, 16, KZ, nil, {k = k}); serit(Y, x, H2 - 28, z, 18.2, 1.6, 18.3, k); Y.add(x, H2 - 14, z, 5, 24, 5, AC, nil, {k = k}); Y.add(x, H2 - 24, z, 9, 2, 9, MT, RY(45), {k = k})
                Y.add(x, 0.1, z, 18, 0.16, 18, {60, 62, 72}); Y.add(x, 0.12, z, 12, 0.18, 12, {180, 40, 36}) end
            disk(Y, 0, 9, 0, 7, 2, 6, {130, 136, 150}); disk(Y, 0, 9, 0, 4, 3, 4, SR_); Y.add(0, 1, 0, 8, 2, 6, KY)
        end
    end
    -- ===== BULMACALAR. Oda: yerel cerceve, giris -z tarafinda, arka duvar z = zb, kure arkasinda. w: yarim genislik =====
    -- her biri: kur(Y, O, R) -> tik(G, O, now). O.kapi: arka kapi parcasi
    local BUL = {}
    local function zeminOda(Y, O, x0, z0, x1, z1) Y.add((x0 + x1) / 2, -O.FT / 2, (z0 + z1) / 2, x1 - x0, O.FT, z1 - z0, O.zem) end
    local function duzZemin(Y, O) local c = O.C; for a = 0, 1 do for b = 0, 1 do zeminOda(Y, O, -c + a * c, -c + b * c, a * c, b * c) end end end
    local function karo(Y, x, y, z, w, col, k, n) Y.add(x, y, z, w, 0.4, w, col, nil, {k = k, n = n}) end
    local function basan(O, x, z, h)   -- karonun ustunde duran oyuncu
        for _, p in ipairs(O.pl) do if abs(p.l.X - x) < h and abs(p.l.Z - z) < h and p.l.Y > 0.5 and p.l.Y < 6.5 then return p end end
    end
    local function bas(O, i, x, z, h)   -- yeni basildi mi
        local p = basan(O, x, z, h); O.ps = O.ps or {}
        local y = p and not O.ps[i]; O.ps[i] = p and true or nil
        return y and p or nil
    end
    -- 1) RENK SIRASI
    BUL.renk = {lamba = 4, cizgi = 10, ip = {0, -15}, ad = "Renk s\u{0131}ras\u{0131}", kur = function(Y, O, R)
        local c = O.C; local w = c
        local RK = {{230, 40, 50}, {40, 110, 255}, {255, 210, 40}, {50, 220, 90}}
        for _, q in ipairs({{-w, 0}, {0, w}}) do zeminOda(Y, O, q[1], -w, q[2], -7.75); zeminOda(Y, O, q[1], 7.75, q[2], w) end
        O.kap = {}
        for i, s in ipairs({-1, 1}) do   -- acilan zemin: iki kanat
            local k = Y.har(0, -0.4, s * 7.6, {a = {1, 0, 0}, u = 1}); O.kap[i] = k
            Y.add(0, -0.3, s * 3.85, 2 * w - 0.8, 0.4, 7.4, O.zem, nil, {k = k})
        end
        Y.add(0, -17.4, 0, 2 * w - 0.4, 0.8, 15.4, {40, 36, 48}); for _, s in ipairs({1, -1}) do Y.add(0, -8.9, s * 7.9, 2 * w - 0.4, 16.2, 0.3, {34, 30, 42}); Y.add(s * (w - 0.3), -8.9, 0, 0.3, 16.2, 15.2, {34, 30, 42}) end   -- cukuru kapali
        O.t, O.g, O.ord = {}, {}, {}
        for i = 1, 4 do
            local x = (i - 2.5) * 10.5
            O.t[i] = Y.har(x, 0, 0, {u = 1}); Y.add(x, 0.4, 0, 8.4, 0.5, 8.4, {30, 32, 42}, nil, {k = O.t[i]}); Y.add(x, 0.62, 0, 7.2, 0.3, 7.2, ton(RK[i], 0.3), nil, {k = O.t[i], n = NE}); O.RK = RK
            Y.add(x, 23, O.zb - 0.45, 8, 8, 0.3, {26, 28, 36}); for _, u in ipairs({1, -1}) do Y.add(x + u * 3.9, 23, O.zb - 0.6, 0.5, 8.4, 0.6, SR_); Y.add(x, 23 + u * 3.9, O.zb - 0.6, 7.4, 0.5, 0.6, SR_) end
            O.g[i] = Y.har(x, 23, O.zb + 0.9, {u = 1}); Y.add(x, 23, O.zb + 0.9, 6.2, 6.2, 0.8, RK[i], nil, {k = O.g[i], n = NE})
            O.ord[i] = R.i(1, 4)
        end
        O.bs = Y.har(0, 0, -15, {u = 1}); karo(Y, 0, 0.45, -15, 6, {240, 240, 246}, O.bs, NE); Y.add(0, 0.1, -15, 8, 0.24, 8, {40, 42, 52}); Y.add(0, 0.1, -15, 8, 0.24, 8, {40, 42, 52}, RY(45))
    end, tik = function(G, O, now)
        if O.wt then
            if now > O.wt then O.wt = nil; O.n = 0; O.son = nil; for i = 1, 4 do G.to(O.t[i], 0, 0, 0, 0, 0.6) end for i = 1, 2 do G.to(O.kap[i], 0, 0, 0, 0, 0.6) end end
            return
        end
        if bas(O, "b", 0, -15, 3.4) then O.n = 0; O.son = nil; O.sh = now; for i = 1, 4 do G.to(O.t[i], 0, 0, 0, 0, 0.2); G.parla(O.t[i]); G.lamba(O, i, false) end end
        if O.sh then
            local q = (now - O.sh) / 0.8; local i = floor(q) + 1
            for j = 1, 4 do local on = O.ord[i] == j and q % 1 < 0.7; if O["o" .. j] ~= on then O["o" .. j] = on; G.to(O.g[j], 0, 0, on and -2.7 or 0, 0, 0.12) end end
            if i > 4 then O.sh = nil; O.n = 0; O.son = nil end
            return
        end
        if not O.n then return end
        for i = 1, 4 do if bas(O, i, (i - 2.5) * 10.5, 0, 4.4) then
            if O.ord[O.n + 1] == i then
                O.n = O.n + 1
                G.to(O.t[i], 0, 0.3, 0, 0, 0.12); G.parla(O.t[i], O.RK[i]); G.lamba(O, O.n, true)
                if O.son then local s = O.son; if s ~= i then G.to(O.t[s], 0, 0, 0, 0, 0.12); G.parla(O.t[s]) end end
                O.son = i
                if O.n >= 4 then for j = 1, 4 do G.to(O.t[j], 0, 0.3, 0, 0, 0.3); G.parla(O.t[j], O.RK[j]) end O.coz() return end
            else
                O.wt = now + 4; G.yanlis(O)
                for j = 1, 4 do G.to(O.t[j], 0, -30, 0, 0, 0.8); G.parla(O.t[j]); G.lamba(O, j, false) end
                G.to(O.kap[1], 0, 0, 0, 84, 0.35); G.to(O.kap[2], 0, 0, 0, -84, 0.35)
                return
            end
        end end
    end}
    -- 2) ISIKLARI YAK (3x3): basilan ve yanindakiler degisir
    BUL.isik = {lamba = 1, cizgi = 9.6, ad = "I\u{015F}\u{0131}klar\u{0131} yak", kur = function(Y, O, R)
        duzZemin(Y, O); O.k, O.s0 = {}, {}
        for i = 1, 9 do
            local x, z = ((i - 1) % 3 - 1) * 9, floor((i - 1) / 3) * 9 - 12
            Y.add(x, 0.06, z, 7.6, 0.1, 7.6, {30, 32, 40}); for _, u in ipairs({1, -1}) do Y.add(x + u * 3.8, 0.24, z, 0.5, 0.5, 8.1, SR_); Y.add(x, 0.24, z + u * 3.8, 7.1, 0.5, 0.5, SR_) end
            O.k[i] = Y.har(x, 0, z, {u = 1}); karo(Y, x, -1.5, z, 6.6, {255, 220, 90}, O.k[i], NE)
            O.s0[i] = true
        end
        local n = 0
        while n == 0 or n == 9 do
            for _ = 1, R.i(3, 5) do local q = R.i(1, 9); O.ip1 = O.ip1 or q; for j = 1, 9 do if O.yan(q, j) then O.s0[j] = not O.s0[j] end end end
            n = 0; for j = 1, 9 do if O.s0[j] then n = n + 1 end end
        end
        karo(Y, O.C - 5, 0.2, 4, 4.4, {235, 60, 60}, nil, NE)
        O.ipk = function() for m = 1, 511 do local s = {}; for j = 1, 9 do s[j] = (O.s or O.s0)[j] end; for i = 1, 9 do if floor(m / 2 ^ (i - 1)) % 2 == 1 then for j = 1, 9 do if O.yan(i, j) then s[j] = not s[j] end end end end; local ok = true; for j = 1, 9 do ok = ok and s[j] end; if ok then for i = 1, 9 do if floor(m / 2 ^ (i - 1)) % 2 == 1 then return ((i - 1) % 3 - 1) * 9, floor((i - 1) / 3) * 9 - 12 end end end end end
    end, tik = function(G, O)
        local function show() for i = 1, 9 do G.to(O.k[i], 0, O.s[i] and 1.95 or 0, 0, 0, 0.15) end end
        if not O.s then O.s = {unpack(O.s0)}; show() end
        if bas(O, "r", O.C - 5, 4, 2.6) then O.s = {unpack(O.s0)}; show() end
        for i = 1, 9 do if bas(O, i, ((i - 1) % 3 - 1) * 9, floor((i - 1) / 3) * 9 - 12, 3.8) then
            for j = 1, 9 do if O.yan(i, j) then O.s[j] = not O.s[j] end end
            show()
            local ok = true; for j = 1, 9 do ok = ok and O.s[j] end
            if ok then G.lamba(O, 1, true); O.coz() return end
        end end
    end}
    -- 3) DONEN HEYKELLER: 1 -> 1,2 | 2 -> 2 | 3 -> 2,3
    local BAG = {{1, 2}, {2}, {2, 3}}
    BUL.heykel = {lamba = 3, cizgi = 8.6, ad = "D\u{00F6}nen heykeller", kur = function(Y, O, R)
        duzZemin(Y, O); O.k, O.s0 = {}, {0, 0, 0}
        local HK = {{255, 90, 80}, {80, 160, 255}, {255, 205, 60}}
        for i = 1, 3 do
            local x = (i - 2) * 15
            for _, r in ipairs({0, 45}) do Y.add(x, 0.1, 3, 8.4, 0.24, 8.4, {38, 40, 50}, RY(r)) end
            O.k[i] = Y.har(x, 0, 3, {u = 1}); heykel(Y, O.k[i], x, 3, {150, 152, 160}, {110, 112, 122}, {t = O.t, goz = {255, 60, 50}})
            Y.add(x, 0.14, -13, 7, 0.26, 7, {38, 40, 50}); Y.add(x, 0.32, -13, 5.6, 0.26, 5.6, HK[i], nil, {n = NE}); Y.add(x, 0.4, -13, 2, 0.3, 2, {30, 32, 40}, RY(45))
        end
        -- karodan heykele renkli cizgi: hangisini dondurdugu gorunur
        for i, l in ipairs(BAG) do for _, j in ipairs(l) do
            local x0, x1 = (i - 2) * 15 + (j - i) * 1.4 + (i - 2) * (j == i and 1.2 or 0), (j - 2) * 15 + (i - j) * 1.8 - (i == j and 0 or 0)
            local z0, z1, zm = -9.4, -1.6, -5.5 - (i == 2 and 0 or (i - 2) * 0.9)
            Y.add(x0, 0.14, (z0 + zm) / 2, 0.8, 0.2, zm - z0 + 0.8, HK[i], nil, {n = NE}); if abs(x1 - x0) > 0.2 then Y.add((x0 + x1) / 2, 0.14, zm, abs(x1 - x0) + 0.8, 0.2, 0.8, HK[i], nil, {n = NE}) end; Y.add(x1, 0.14, (zm + z1) / 2, 0.8, 0.2, z1 - zm + 0.8, HK[i], nil, {n = NE})
        end end
        repeat for i = 1, 3 do for _ = 1, R.i(0, 3) do for _, j in ipairs(BAG[i]) do O.s0[j] = O.s0[j] + 1 end end end until O.s0[1] % 4 ~= 0 or O.s0[2] % 4 ~= 0 or O.s0[3] % 4 ~= 0
        O.ipk = function() local s = O.s or O.s0; local i = s[1] % 4 ~= 0 and 1 or s[3] % 4 ~= 0 and 3 or 2; return (i - 2) * 15, -13 end
    end, tik = function(G, O)
        local function show(i, t) local ok = O.s[i] % 4 == 0; G.to(O.k[i], 0, 0, 0, O.s[i] * 90, t); G.parla(O.k[i], ok and {70, 255, 130} or nil); G.lamba(O, i, ok) end
        if not O.s then O.s = {unpack(O.s0)}; for i = 1, 3 do show(i, 0.5) end end
        for i = 1, 3 do if bas(O, i, (i - 2) * 15, -13, 3.2) then
            for _, j in ipairs(BAG[i]) do O.s[j] = O.s[j] + 1; show(j, 0.7) end
            if O.s[1] % 4 == 0 and O.s[2] % 4 == 0 and O.s[3] % 4 == 0 then O.coz() return end
        end end
    end}
    -- 7 parcali rakam: duvarda / yerde. (x, y) duzleminde, z ileri
    local SEG = {{0, 1}, {1, 0.5}, {1, -0.5}, {0, -1}, {-1, -0.5}, {-1, 0.5}, {0, 0}}
    local RKM = {[1] = {2, 3}, [2] = {1, 2, 7, 5, 4}, [3] = {1, 2, 7, 3, 4}, [4] = {6, 7, 2, 3}, [5] = {1, 6, 7, 3, 4}, [6] = {1, 6, 7, 3, 4, 5}}
    local function rakam(Y, F, n, h, col, o)
        local T = Y.T; Y.T = T * CFrame.new(F.Position * Y.S) * F.Rotation
        for _, q in ipairs(RKM[n]) do local s = SEG[q]; if s[1] == 0 then Y.add(0, s[2] * h, 0, h * 0.95, h * 0.2, 0.2, col, nil, o) else Y.add(s[1] * h * 0.55, s[2] * h, 0, h * 0.2, h * 0.95, 0.2, col, nil, o) end end
        Y.T = T
    end
    -- 4) SIFRELI KAPI: rakamlar labirentte duvarlarda (nokta sayisi = sira)
    BUL.sifre = {lamba = 3, cizgi = 9.4, ad = "\u{015E}ifreli kap\u{0131}", kur = function(Y, O, R)
        duzZemin(Y, O); O.kod = {}
        for i = 1, 3 do O.kod[i] = R.i(1, 6); end
        for i = 1, 6 do
            local x, z = ((i - 1) % 3 - 1) * 11, floor((i - 1) / 3) * 11 - 12
            Y.add(x, 0.2, z, 8, 0.3, 8, {46, 50, 64}); for _, u in ipairs({1, -1}) do Y.add(x + u * 4.1, 0.26, z, 0.4, 0.5, 8.6, TM[O.t].nx, nil, {n = NE}); Y.add(x, 0.26, z + u * 4.1, 7.8, 0.5, 0.4, TM[O.t].nx, nil, {n = NE}) end; rakam(Y, CFrame.new(x, 0.42, z) * RX(-90) * RZ(180), i, 2.4, {240, 240, 250}, {n = NE})
        end
        O.tv = Y.har(0, 0, 0, {u = 1, v = {"x", O.C - 2, 2, 15, 0, O.H - 2.6, -6}}); Y.add(0, O.H - 1.8, -6, 2 * O.C - 4, 1.6, 30, {92, 84, 80}, nil, {k = O.tv})
        O.g3 = O.kod
    end, tik = function(G, O, now)
        if O.wt then if now > O.wt then O.wt = nil; O.v = {} end return end
        O.v = O.v or {}
        for i = 1, 6 do if bas(O, i, ((i - 1) % 3 - 1) * 11, floor((i - 1) / 3) * 11 - 12, 4) then
            O.v[#O.v + 1] = i; G.lamba(O, #O.v, true)
            if #O.v == 3 then
                if O.v[1] == O.kod[1] and O.v[2] == O.kod[2] and O.v[3] == O.kod[3] then O.coz() return end
                O.wt = now + 5; G.yanlis(O); for j = 1, 3 do G.lamba(O, j, false) end
                G.to(O.tv, 0, -(O.H - 5.8), 0, 0, 1.6, function() task.wait(0.6); G.to(O.tv, 0, 0, 0, 0, 2) end); O.ez = now
            end
        end end
    end}
    -- 5) AGIRLIK: iki tas, 7 x 7. Mavi tas hedefine gelince gecit acilir. Duzen her seferinde yeni; once burada cozulur
    -- hucre: "." bos, "#" kaya, "o" cukur, "~" buz (kayar), "G" gecit
    local function tasIt(g, n, s, w, d, gate)   -- s = {a, b}; w: hangi tas; donus: yeni yer | nil, dustu
        local c = s[w]; local o = s[3 - w]; local di, dj = d[1], d[2]
        local bi, bj = (c - 1) % n + 1, floor((c - 1) / n) + 1
        local gi, gj = bi - di, bj - dj   -- itenin duracagi yer
        if gj > n then return nil end
        if gi >= 1 and gi <= n and gj >= 1 then local k = (gj - 1) * n + gi; if g[k] == "#" or k == o or (g[k] == "G" and not gate) then return nil end end
        local yol = false
        while true do
            local i, j = bi + di, bj + dj
            if i < 1 or j < 1 or i > n or j > n then break end
            local k = (j - 1) * n + i
            if g[k] == "#" or k == o or (g[k] == "G" and not gate) then break end
            bi, bj, yol = i, j, true
            if g[k] == "o" then return k, true end
            if g[k] ~= "~" then break end
        end
        if not yol then return nil end
        return (bj - 1) * n + bi
    end
    local YON4 = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}}
    local function tasCoz(g, n, a, b, ha, hb)   -- en kisa cozum: {{tas, yon}, ...}
        local N2 = n * n + 1; local Q, h, pr = {{a, b}}, 1, {[a * N2 + b] = 0}
        while Q[h] do
            local s = Q[h]; h = h + 1
            if s[1] == ha and s[2] == hb then
                local r = {}; local k = s[1] * N2 + s[2]
                while pr[k] ~= 0 do table.insert(r, 1, pr[k][2]); k = pr[k][1] end
                return r
            end
            local gate = s[1] == ha
            for w = 1, 2 do for di, d in ipairs(YON4) do
                local k, dus = tasIt(g, n, s, w, d, gate or g[s[2]] == "G")
                if k and not dus then
                    local q = {s[1], s[2]}; q[w] = k; local id = q[1] * N2 + q[2]
                    if not pr[id] then pr[id] = {s[1] * N2 + s[2], {w, di}}; Q[#Q + 1] = q end
                end
            end end
        end
    end
    local function tasUret(R, buz)
        local n, best = 7, nil
        for dn = 1, 400 do
            if dn % 20 == 0 then task.wait() end
            local g = {}; for k = 1, n * n do g[k] = "." end
            local yr = R.mix((function() local l = {}; for k = 1, n * n do l[k] = k end return l end)())
            -- gecit: bir satir kaya, bir hucresi gecit; B'nin hedefi arkada
            local gs = R.i(4, 5); local gx = R.i(2, 6)
            for i = 1, n do g[(gs - 1) * n + i] = "#" end; g[(gs - 1) * n + gx] = "G"
            local p, bos = 1, function(f) for q = 1, #yr do local k = yr[q]; if k and g[k] == "." and f((k - 1) % n + 1, floor((k - 1) / n) + 1) then yr[q] = false; return k end end end
            local on = function(i, j) return j < gs end
            local ic = function(i, j) return j < gs and i > 1 and i < n and j > 1 end
            for _ = 1, R.i(3, 5) do local k = bos(on); if k then g[k] = "#" end end
            for _ = 1, 3 do local k = bos(on); if k then g[k] = "o" end end
            do local k = bos(function(i, j) return j > gs end); if k then g[k] = "o" end end
            if buz then for _ = 1, 5 do local k = bos(on); if k then g[k] = "~" end end end
            local a, b = bos(ic) or bos(on), bos(ic) or bos(on); local ha, hb = bos(on), bos(function(i, j) return j > gs end)
            if a and b and ha and hb then
                local c = tasCoz(g, n, a, b, ha, hb)
                if c then
                    local iki = false; for q = 2, #c do if c[q][1] ~= c[q - 1][1] then iki = true end end
                    local L = #c; local pu = (L >= 9 and L <= 17 and 100 or 0) - abs(L - 12)
                    if iki and (not best or pu > best.pu) then best = {g = g, a = a, b = b, ha = ha, hb = hb, yol = c, pu = pu, gs = gs, gx = gx} end
                    if best and (best.pu >= 98 and dn > 12 or best.pu >= 90 and dn > 120) then break end
                end
            end
        end
        return best
    end
    BUL.tas = {ad = "A\u{011F}\u{0131}rl\u{0131}k karosu", lamba = 2, kur = function(Y, O, R)
        duzZemin(Y, O); local q = tasUret(R, O.t == 1); O.q = q; O.n7 = 7; local w = 5
        O.xz = function(k) return ((k - 1) % 7 - 3) * w, floor((k - 1) / 7) * w - 19 end
        O.hc = function(x, z) return floor(x / w + 3.5) + 1, floor((z + 19) / w + 0.5) + 1 end
        local M = TM[O.t]
        Y.add(0, 0.03, -4, 36.4, 0.1, 36.4, ton(O.zem, 0.6)); for _, s in ipairs({1, -1}) do Y.add(s * 18.2, 0.2, -4, 0.5, 0.4, 36.9, M.nx, nil, {n = NE}); Y.add(0, 0.2, -4 + s * 18.2, 36, 0.4, 0.5, M.nx, nil, {n = NE}) end
        local GR, DZ = {{84, 90, 104}, {98, 104, 118}}, {{70, 150, 255}, {255, 90, 80}}
        for k = 1, 49 do
            local x, z = O.xz(k); local c = q.g[k]; local i, j = (k - 1) % 7 + 1, floor((k - 1) / 7) + 1
            if c == "#" then local h = 3.4 + (i * 3 + j) % 3 * 0.7; Y.add(x, h / 2, z, 4.6, h, 4.6, ton(M.alt[1], 1.1), nil, {n = M.alt[2]}); Y.add(x, h + 0.3, z, 3.4, 0.8, 3.4, ton(M.alt[1], 1.3), RY(20), {n = M.alt[2]})
            elseif c == "o" then Y.add(x, 0.1, z, 4.7, 0.12, 4.7, {12, 12, 16}); for _, s in ipairs({1, -1}) do Y.add(x + s * 2.2, 0.2, z, 0.35, 0.3, 4.7, {200, 40, 40}, nil, {n = NE}); Y.add(x, 0.2, z + s * 2.2, 4.1, 0.3, 0.35, {200, 40, 40}, nil, {n = NE}) end
            elseif c == "~" then Y.add(x, 0.1, z, 4.8, 0.12, 4.8, {170, 226, 250}, nil, {n = IB}); Y.add(x, 0.13, z, 0.4, 0.14, 4, {235, 250, 255}, RY(40))
            else Y.add(x, 0.08, z, 4.8, 0.12, 4.8, GR[(i + j) % 2 + 1]) end
        end
        for w1, k in ipairs({q.ha, q.hb}) do local x, z = O.xz(k); Y.add(x, 0.16, z, 4.2, 0.14, 4.2, DZ[w1], nil, {n = NE}); Y.add(x, 0.2, z, 2.6, 0.16, 2.6, {24, 26, 34}); Y.add(x, 0.24, z, 1.3, 0.18, 1.3, DZ[w1], RY(45), {n = NE}) end
        do local x, z = O.xz((q.gs - 1) * 7 + q.gx); O.gk = Y.har(x, 0, z, {u = 1}); Y.add(x, 2, z, 4.4, 3.9, 1.6, {70, 74, 88}, nil, {k = O.gk}); for i = -1, 1 do Y.add(x + i * 1.4, 2, z, 0.5, 4.4, 2, MT, nil, {k = O.gk}) end Y.add(x, 2, z, 1.6, 1.6, 2.2, DZ[1], RZ(45), {k = O.gk, n = NE}) end
        O.k = {}
        for w1, k in ipairs({q.a, q.b}) do
            local x, z = O.xz(k); O.k[w1] = Y.har(x, 0, z, {u = 1}); local kk = O.k[w1]
            Y.add(x, 2.3, z, 4.1, 4.2, 4.1, {120, 122, 134}, nil, {k = kk}); Y.add(x, 2.3, z, 4.3, 1, 4.3, {70, 74, 88}, nil, {k = kk}); Y.add(x, 4.5, z, 3, 0.4, 3, DZ[w1], nil, {k = kk, n = NE})
            for _, r in ipairs({0, 90}) do Y.add(x, 2.3, z, 1.6, 1.6, 4.5, DZ[w1], RY(r) * RZ(45), {k = kk, n = NE}) end
        end
        O.rs = {-21.6, -22}; karo(Y, O.rs[1], 0.2, O.rs[2], 4, {235, 60, 60}, nil, NE); Y.add(O.rs[1], 0.44, O.rs[2], 2.4, 0.14, 0.7, {250, 250, 250}, RY(45)); Y.add(O.rs[1], 0.44, O.rs[2], 2.4, 0.14, 0.7, {250, 250, 250}, RY(-45))
        O.ipk = function() local e = q.yol[1]; local x, z = O.xz(e[1] == 1 and q.a or q.b); local d = YON4[e[2]]; return x - d[1] * 5, z - d[2] * 5 end
    end, tik = function(G, O, now)
        local q = O.q; O.c = O.c or {q.a, q.b}
        local function yer(w, t, cb) local x0, z0 = O.xz(w == 1 and q.a or q.b); local x, z = O.xz(O.c[w]); G.to(O.k[w], x - x0, 0, z - z0, 0, t, cb) end
        local function gate() local a = O.c[1] == q.ha or q.g[O.c[2]] == "G"; if a ~= O.ga then O.ga = a; G.to(O.gk, 0, a and -4.6 or 0, 0, 0, 0.5) end return a end
        local a = gate(); G.lamba(O, 1, O.c[1] == q.ha); G.lamba(O, 2, O.c[2] == q.hb)
        if O.wt then if now > O.wt then O.wt = nil end return end
        if bas(O, "r", O.rs[1], O.rs[2], 2.4) then O.c = nil; O.c = {q.a, q.b}; yer(1, 0.7); yer(2, 0.7); O.wt = now + 0.9; return end
        for _, p in ipairs(O.pl) do for w = 1, 2 do
            local x, z = O.xz(O.c[w]); local dx, dz = p.l.X - x, p.l.Z - z
            if p.l.Y < 5.4 and max(abs(dx), abs(dz)) < 4 and min(abs(dx), abs(dz)) < 1.9 and p.mv then
                local vx, vz = 0, 0
                if abs(dx) > abs(dz) then vx = dx > 0 and -1 or 1 else vz = dz > 0 and -1 or 1 end
                if p.mv.X * vx + p.mv.Z * vz > 4 then   -- gercekten itiyor
                    local e = O.c[w]; local k, dus = tasIt(q.g, 7, O.c, w, {vx, vz}, a)
                    if k then
                        local n = max(abs((k - 1) % 7 - (e - 1) % 7), abs(floor((k - 1) / 7) - floor((e - 1) / 7))); local s = 0.32 + 0.12 * n
                        O.c[w] = k; O.wt = now + s + 0.05
                        if dus then
                            local x0, z0 = O.xz(w == 1 and q.a or q.b); local x1, z1 = O.xz(k); O.c[w] = w == 1 and q.a or q.b; if O.c[w] == O.c[3 - w] then O.c = {q.a, q.b}; yer(3 - w, 0.7) end; O.wt = now + s + 2
                            local kk = O.k[w]; G.to(kk, x1 - x0, 0, z1 - z0, 0, s, function() G.to(kk, x1 - x0, -6, z1 - z0, 0, 0.45, function() task.wait(0.3); G.to(kk, 0, -6, 0, 0, 0.05, function() G.to(kk, 0, 0, 0, 0, 0.6) end) end) end)
                        else yer(w, s) end
                        gate()
                        if O.c[1] == q.ha and O.c[2] == q.hb then O.coz() end
                        return
                    end
                end
            end
        end end
    end}
    -- 6) DONEN DUVARLAR: 5 bolme (on, sol, orta, sag, arka), 5 donen duvar, 5 karo. Karo iki duvari cevirir; renkleri ayni
    local DK = {{1, 2}, {1, 4}, {2, 3}, {3, 4}, {3, 5}}   -- duvarin ayirdigi bolmeler (1 on, 2 sol, 3 orta, 4 sag, 5 arka)
    local KBO = {1, 1, 2, 3, 4}   -- karonun bolmesi
    local function duvUret(R)
        local best
        for dn = 1, 4000 do
            if dn % 150 == 0 then if best and best.n >= 5 then break end task.wait() end
            local s0, kr = {}, {}
            for i = 1, 5 do s0[i] = R.f() < 0.25 and 1 or 0 end
            for i = 1, 5 do local l = R.mix({1, 2, 3, 4, 5}); kr[i] = {l[1], l[2]} end
            local function id(b, s) local v = b - 1; for i = 1, 5 do v = v * 2 + s[i] end return v end
            local Q, h, pr, geri, son = {{1, {unpack(s0)}}}, 1, {[id(1, s0)] = 0}, {}, nil
            local function ek(f, b, s, m, k0) local k = id(b, s); geri[k] = geri[k] or {}; table.insert(geri[k], f); if not pr[k] then pr[k] = {f, m}; Q[#Q + 1] = {b, s} end end
            while Q[h] do
                local b, s = Q[h][1], Q[h][2]; h = h + 1; local f = id(b, s)
                if b == 5 then son = son or f
                else
                    for i, d in ipairs(DK) do if s[i] == 1 then if d[1] == b then ek(f, d[2], s, nil) elseif d[2] == b then ek(f, d[1], s, nil) end end end
                    for i = 1, 5 do if KBO[i] == b then local n = {unpack(s)}; for _, j in ipairs(kr[i]) do n[j] = 1 - n[j] end ek(f, b, n, i) end end
                end
            end
            if son then
                -- basis sayisi: 0-1 genisletme (yurumek bedava)
                local uz = {[id(1, s0)] = 0}; local D, a, yol = {{1, s0, 0}}, 1, {}
                local en
                while D[a] do
                    local e = D[a]; a = a + 1; local f = id(e[1], e[2])
                    if uz[f] == e[3] then
                        if e[1] == 5 then en = f break end
                        for i, d in ipairs(DK) do if e[2][i] == 1 then local b = d[1] == e[1] and d[2] or d[2] == e[1] and d[1]; if b then local k = id(b, e[2]); if not uz[k] or uz[k] > e[3] then uz[k] = e[3]; yol[k] = {f}; table.insert(D, a, {b, e[2], e[3]}) end end end end
                        for i = 1, 5 do if KBO[i] == e[1] then local n = {unpack(e[2])}; for _, j in ipairs(kr[i]) do n[j] = 1 - n[j] end; local k = id(e[1], n); if not uz[k] or uz[k] > e[3] + 1 then uz[k] = e[3] + 1; yol[k] = {f, i}; D[#D + 1] = {e[1], n, e[3] + 1} end end end
                    end
                end
                -- cikmaza girilmesin: gorulen her durumdan sona varilabilmeli
                local iyi, S2, n1, n2 = {}, {}, 0, 0
                for _, q in ipairs(Q) do if q[1] == 5 then local k = id(q[1], q[2]); iyi[k] = true; S2[#S2 + 1] = k end end
                local z = 1; while S2[z] do for _, f in ipairs(geri[S2[z]] or {}) do if not iyi[f] then iyi[f] = true; S2[#S2 + 1] = f end end z = z + 1 end
                for _, q in ipairs(Q) do n1 = n1 + 1; if iyi[id(q[1], q[2])] then n2 = n2 + 1 end end
                if en and n1 == n2 then
                    local p, k = {}, en; while yol[k] do if yol[k][2] then table.insert(p, 1, yol[k][2]) end k = yol[k][1] end
                    if not best or abs(uz[en] - 6) < abs(best.n - 6) then best = {s0 = s0, kr = kr, n = uz[en], yol = p} end
                    if best.n >= 5 and best.n <= 8 then break end
                end
            end
        end
        return best
    end
    BUL.duvar = {ad = "D\u{00F6}nen duvarlar", lamba = 1, kur = function(Y, O, R)
        duzZemin(Y, O); local q = duvUret(R); O.q = q; O.s0 = q.s0; O.k = {}; local H, M = O.H, TM[O.t]; local c = O.C - 0.2
        local RK = {{255, 70, 70}, {70, 150, 255}, {255, 210, 50}, {80, 235, 120}, {220, 100, 255}}
        local PN = {{-16.6, -10, 0, 9.8}, {16.6, -10, 0, 9.8}, {-8.3, -3.2, 90, 8.6}, {8.3, -3.2, 90, 8.6}, {0, 3.6, 0, 9.8}}   -- x, z, yon, en
        O.PN = PN
        local function dv(x0, x1, z) if x1 - x0 > 0.1 then Y.add((x0 + x1) / 2, H / 2, z, x1 - x0, H, 0.6, O.duv); Y.add((x0 + x1) / 2, 1.1, z, x1 - x0, 2.2, 1.2, ton(M.alt[1], 1), nil, {n = M.alt[2]}) end end
        dv(-c, -16.6 - 5.1, -10); dv(-16.6 + 5.1, 16.6 - 5.1, -10); dv(16.6 + 5.1, c, -10); dv(-c, -5.1, 3.6); dv(5.1, c, 3.6)
        for _, s in ipairs({1, -1}) do for _, e in ipairs({{-9.7, -7.7}, {1.3, 3.3}}) do Y.add(s * 8.3, H / 2, (e[1] + e[2]) / 2, 0.6, H, e[2] - e[1], O.duv) end end
        for i, p in ipairs(PN) do
            local T0 = Y.T; Y.T = T0 * CFrame.new(p[1] * Y.S, 0, p[2] * Y.S) * RY(p[3]); local w = p[4]
            Y.add(0, 13.4 + (H - 13.4) / 2, 0, w + 0.6, H - 13.4, 0.6, O.duv)
            local k = Y.har(0, 0, 0, {u = 1}); O.k[i] = k
            Y.add(0, 6.6, 0, w, 12.4, 0.5, ton(O.duv, 1.25), nil, {k = k}); Y.add(0, 6.6, 0, 1.3, 12.8, 1.3, {62, 66, 78}, nil, {k = k})
            for _, s in ipairs({1, -1}) do Y.add(s * (w / 2 - 0.4), 6.6, 0, 0.7, 12.5, 0.9, RK[i], nil, {k = k, n = NE}); Y.add(0, 6.6 + s * 5.9, 0, w - 1.4, 0.7, 0.9, RK[i], nil, {k = k, n = NE}); Y.add(s * w / 4, 6.6, 0, 2.2, 2.2, 0.9, RK[i], RZ(45), {k = k, n = NE}) end
            Y.T = T0
        end
        O.kr = {{-7, -18.5}, {7, -18.5}, {-21, -0.4}, {0, -6.6}, {21, -0.4}}
        for i, e in ipairs(O.kr) do
            Y.add(e[1], 0.14, e[2], 6, 0.26, 5, {40, 42, 52}); for j, s in ipairs({-1, 1}) do Y.add(e[1] + s * 1.25, 0.3, e[2], 2.3, 0.26, 4, RK[q.kr[i][j]], nil, {n = NE}) end
        end
        karo(Y, 0, 0.2, 10.4, 4.6, {80, 255, 130}, nil, NE); Y.add(0, 0.2, 10.4, 5.6, 0.2, 5.6, {40, 42, 52})
        O.ipk = function() local e = O.kr[q.yol[1]]; return e[1], e[2] end
    end, tik = function(G, O, now)
        local function show() for i = 1, 5 do G.to(O.k[i], 0, 0, 0, O.s[i] == 1 and 90 or 0, 0.7) end end
        if not O.s then O.s = {unpack(O.s0)}; show() end
        if bas(O, "b", 0, 10.4, 3) then for i = 1, 5 do G.to(O.k[i], 0, 0, 0, 90, 0.7) end; G.lamba(O, 1, true); O.coz() return end
        for i, e in ipairs(O.kr) do if bas(O, i, e[1], e[2], 2.8) then for _, j in ipairs(O.q.kr[i]) do O.s[j] = 1 - O.s[j] end show() end end
    end}
    -- 7) IKI KISILIK KAPI: iki karo; basilan 10 sn basili kalir. Ortada donen kol
    BUL.iki = {lamba = 2, ip = {-19, 6}, ad = "\u{0130}ki ki\u{015F}ilik kap\u{0131}", kur = function(Y, O, R)
        duzZemin(Y, O); O.k = {}
        for i, s in ipairs({-1, 1}) do local x = s * (O.C - 6); O.k[i] = Y.har(x, 0, 6, {u = 1}); karo(Y, x, 0.6, 6, 7, {90, 200, 255}, O.k[i], NE); Y.add(x, 0.1, 6, 9, 0.24, 9, {38, 40, 50}); Y.add(x, 0.1, 6, 9, 0.24, 9, {38, 40, 50}, RY(45)) end
        Y.add(0, O.H / 2, 1.5, 0.6, O.H, 2 * (O.zb - 1.6 - 1.5), O.duv)   -- ortada uzun duvar: dolasmak gerekir
        local k = Y.har(0, 0, -17, {w = R.i(0, 1) == 1 and 95 or -95, r = 90, sv = 1, v = {"n", 7, 1.6, 1.2, 0, 2.2, 0}})
        Y.add(0, 3, -17, 2.4, 5.4, 2.4, {60, 62, 72}, nil, {k = k}); Y.add(0, 2.2, -17, 14, 1.6, 1.6, {255, 70, 120}, nil, {k = k, n = NE})
    end, tik = function(G, O, now)
        O.b = O.b or {0, 0}
        for i, s in ipairs({-1, 1}) do
            local on = basan(O, s * (O.C - 6), 6, 3.6)
            if on then if now - O.b[i] > 10 then G.to(O.k[i], 0, -0.45, 0, 0, 0.15) end O.b[i] = now; O["d" .. i] = true; G.lamba(O, i, true)
            elseif O["d" .. i] and now - O.b[i] > 10 then O["d" .. i] = nil; G.lamba(O, i, false); G.to(O.k[i], 0, 0, 0, 0, 0.3) end
        end
        if O.d1 and O.d2 then O.coz() end
    end}
    -- 8) BILMECE ODASI: 3 heykelden farkli olanin kapisi dogru
    BUL.bilmece = {ad = "Bilmece odas\u{0131}", uc = true, kur = function(Y, O, R)
        local c = O.C
        zeminOda(Y, O, -c, -c, 0, 0); zeminOda(Y, O, 0, -c, c, 0); zeminOda(Y, O, -c, 0, 0, O.zb); zeminOda(Y, O, 0, 0, c, O.zb)
        O.dog = R.i(1, 3); local fk, taraf = R.i(1, 3), R.i(0, 1) == 1 and 1 or -1
        O.kp, O.ft = {}, {}
        local bw = 2 * c / 3
        for i = 1, 3 do
            local x, d = (i - 2) * bw, i == O.dog
            local T1 = Y.T; Y.T = T1 * CFrame.new(x * Y.S, 0, (O.zb - 11) * Y.S) * RY(180)
            heykel(Y, nil, 0, 0, d and fk == 2 and {186, 150, 132} or {150, 152, 160}, d and fk == 2 and {142, 108, 94} or {110, 112, 122}, {duz = true, t = O.t, kol = d and fk == 1 and taraf or nil, goz = d and fk == 3 and {255, 70, 50} or {80, 255, 230}})
            Y.T = T1
            O.kp[i] = Y.har(x, 0, O.zb, {u = 1}); Y.add(x, 6.1, O.zb, 8.8, 12, 0.5, {120, 80, 46}, nil, {k = O.kp[i], n = WB}); for _, y in ipairs({2, 6.1, 10.2}) do Y.add(x, y, O.zb, 8.8, 0.8, 0.8, KY, nil, {k = O.kp[i]}) end Y.add(x + 3, 6.1, O.zb - 0.6, 0.6, 1.8, 0.6, SR_, nil, {k = O.kp[i]})
            local z0, z1 = O.zb, c
            if d then zeminOda(Y, O, x - bw / 2, z0, x + bw / 2, z1)
            else local k = Y.har(x - bw / 2 + 0.6, -0.4, (z0 + z1) / 2, {a = {0, 0, 1}, k = {{0, 0, 0, 0, 0}, {0.35, 0, 0, 0, -84}, {4, 0, 0, 0, -84}, {4.6, 0, 0, 0, 0}}, z = {x, 3.6, (z0 + z1) / 2 + 0.6, bw - 2, 8, z1 - z0 - 3}, q = 0.5, r = 90, hs = 2}); Y.add(x, -0.3, (z0 + z1) / 2, bw - 0.2, 0.4, z1 - z0 - 0.2, O.zem, nil, {k = k})
                local zo, d2 = (z0 + z1) / 2, 17; Y.add(x, -d2 - 0.4, zo, bw - 0.1, 0.8, z1 - z0, {40, 36, 48}); for _, u in ipairs({1, -1}) do Y.add(x + u * (bw / 2 - 0.2), -d2 / 2 - 0.5, zo, 0.3, d2 - 0.6, z1 - z0 - 0.7, {34, 30, 42}); Y.add(x, -d2 / 2 - 0.5, zo + u * ((z1 - z0) / 2 - 0.2), bw - 0.1, d2 - 0.6, 0.3, {34, 30, 42}) end end
            if i < 3 then Y.add(x + bw / 2, O.H / 2, (z0 + z1) / 2 + 0.4, 0.5, O.H, z1 - z0 - 1.2, O.duv) end
        end
        O.kx = (O.dog - 2) * bw
    end, tik = function(G, O)
        local bw = 2 * O.C / 3
        for i = 1, 3 do
            local y = false; for _, p in ipairs(O.pl) do if abs(p.l.X - (i - 2) * bw) < 4.6 and abs(p.l.Z - O.zb) < 5 and p.l.Y < 9 then y = true end end
            if y and not O["a" .. i] then O["a" .. i] = true; G.to(O.kp[i], 0, -12.4, 0, 0, 0.5); if i == O.dog then O.coz() end end
        end
    end, reset = function(G, O) for i = 1, 3 do O["a" .. i] = nil; G.to(O.kp[i], 0, 0, 0, 0, 0.6) end end}
    -- ===== YENI 8 BULMACA: her birinde baska bir is. Durum O.st icinde (bastan alinca silinir) =====
    local function sb(G, i, c) local m = G.oc and G.oc[i]; if m then G.renkle(m, c) end end   -- sabit blogu boya
    local YSL, KRM, SNK = {70, 255, 130}, {255, 50, 50}, {44, 48, 60}
    -- 9) ISIK VE AYNA: aynayi cevir, isini kristale gotur
    local function ayGit(s, r, tc)   -- s: 0 "/", 1 "\\". donus: yanan parcalar, vardi mi
        local a, b, dx, dz = 1, r, 1, 0; local yn, n = {E = true}, 0
        while n < 24 do n = n + 1; local i = (b - 1) * 3 + a
            if s[i] == 0 then dx, dz = dz, dx else dx, dz = -dz, -dx end
            if dz == 1 and b == 3 then if a == tc then yn.X = true; return yn, true, n end return yn, false, n end
            if a + dx < 1 or a + dx > 3 or b + dz < 1 then return yn, false, n end
            yn[dx ~= 0 and "h" .. b .. min(a, a + dx) or "v" .. a .. min(b, b + dz)] = true; a, b = a + dx, b + dz
        end
        return yn, false, n
    end
    BUL.ayna = {lamba = 1, ad = "I\u{015F}\u{0131}k ve ayna", kur = function(Y, O, R)
        duzZemin(Y, O); local q
        for _ = 1, 4000 do local s, r, tc = {}, R.i(1, 3), R.i(1, 3); for i = 1, 9 do s[i] = R.i(0, 1) end; local _, ok, n = ayGit(s, r, tc)
            if ok and n >= 5 then local s0, f = {unpack(s)}, 0; for i = 1, 9 do if R.f() < 0.55 then s0[i] = 1 - s0[i]; f = f + 1 end end; if f >= 3 and not select(2, ayGit(s0, r, tc)) then q = {s = s, s0 = s0, r = r, tc = tc} break end end end
        O.q = q; O.k, O.sg = {}, {}; local M = TM[O.t]
        O.xz = function(i) return ((i - 1) % 3 - 1) * 13, floor((i - 1) / 3) * 10 - 13 end
        local function cizgi(nm, x, z, a, c) Y.add(x, 0.1, z, a + 0.8, 0.16, c + 0.8, {26, 28, 36}); Y.add(x, 0.2, z, a, 0.2, c, SNK, nil, {n = NE}); O.sg[nm] = #Y.b end
        for b = 1, 3 do local z = (b - 1) * 10 - 13; for a = 1, 2 do cizgi("h" .. b .. a, (a - 1.5) * 13, z, 7, 1.2) end end; for a = 1, 3 do for b = 1, 2 do cizgi("v" .. a .. b, (a - 2) * 13, (b - 1) * 10 - 8, 1.2, 4) end end
        local zr = (q.r - 1) * 10 - 13; cizgi("E", -19.6, zr, 7, 1.2); Y.add(-23.6, 3, zr, 2, 6, 4, {40, 42, 54}); Y.add(-22.4, 3, zr, 0.8, 3, 3, {255, 240, 150}, RX(45), {n = NE})
        local xt = (q.tc - 2) * 13; cizgi("X", xt, 10.2, 1.2, 3.4); Y.add(xt, 1, 12.9, 4, 2, 1.8, {40, 42, 54}); Y.add(xt, 3.6, 12.9, 2.2, 2.2, 2.2, SNK, RY(45) * RX(45), {n = NE}); O.kr = #Y.b
        for i = 1, 9 do local x, z = O.xz(i); for _, r in ipairs({0, 45}) do Y.add(x, 0.06, z, 7.4, 0.12, 7.4, {46, 50, 62}, RY(r)) end; local k = Y.har(x, 0, z, {u = 1}); O.k[i] = k; local rr = RY(q.s0[i] == 0 and -45 or 45)
            Y.add(x, 0.6, z, 2.6, 1, 2.6, KY, RY(45), {k = k}); Y.add(x, 3.8, z, 5.4, 5.4, 0.7, {200, 232, 250}, rr, {k = k, n = "GlassBlock"}); for _, y in ipairs({1.1, 6.5}) do Y.add(x, y, z, 6, 0.7, 1.1, SR_, rr, {k = k}) end; Y.add(x, 7.2, z, 1.2, 1.2, 1.2, M.nx, rr * RZ(45), {k = k, n = NE}) end
        O.ipk = function() for i = 1, 9 do if (O.st and O.st.s or q.s0)[i] ~= q.s[i] then return O.xz(i) end end return 0, 0 end
    end, tik = function(G, O, now)
        local q = O.q; local function ciz() local yn, ok = ayGit(O.st.s, q.r, q.tc); for nm, b in pairs(O.sg) do local v = yn[nm] or false; if O.st.g[nm] ~= v then O.st.g[nm] = v; sb(G, b, v and {255, 240, 130} or SNK) end end return ok end
        if not O.st then O.st = {s = {unpack(q.s0)}, g = {}}; for i = 1, 9 do G.to(O.k[i], 0, 0, 0, 0, 0.3) end; sb(G, O.kr, SNK); ciz() end
        for i = 1, 9 do local x, z = O.xz(i); if bas(O, i, x, z, 4) then O.st.s[i] = 1 - O.st.s[i]; G.to(O.k[i], 0, 0, 0, O.st.s[i] ~= q.s0[i] and 90 or 0, 0.4); if ciz() then sb(G, O.kr, YSL); G.lamba(O, 1, true); O.coz() return end end end
    end}
    -- 10) DEV TOP: iterek yesil deligin icine sok
    BUL.top = {lamba = 1, ad = "Dev top", kur = function(Y, O, R)
        duzZemin(Y, O); local M = TM[O.t]; O.en, O.dl = {{20.6, -21, 4.6}}, {}; O.he = {R.i(-14, 14), 7.4}; O.b0 = {R.i(-4, 4), -15}
        local function bos(x, z, r) if (x - O.he[1]) ^ 2 + (z - O.he[2]) ^ 2 < (r + 7) ^ 2 or (x - O.b0[1]) ^ 2 + (z - O.b0[2]) ^ 2 < (r + 7.5) ^ 2 then return false end; for _, l in ipairs({O.en, O.dl}) do for _, e in ipairs(l) do if (x - e[1]) ^ 2 + (z - e[2]) ^ 2 < (r + e[3] + 6.4) ^ 2 then return false end end end return true end
        for _ = 1, 200 do if #O.dl < 2 then local x, z = R.i(-15, 15), R.i(-7, 5); if bos(x, z, 2.6) then O.dl[#O.dl + 1] = {x, z, 2.6} end elseif #O.en < 5 then local x, z = R.i(-18, 18), R.i(-10, 7); if bos(x, z, 1.7) then O.en[#O.en + 1] = {x, z, 1.7} end end end
        for i = 2, #O.en do local e = O.en[i]; for _, r in ipairs({0, 45}) do Y.add(e[1], 2.4, e[2], 2.8, 4.8, 2.8, ton(M.alt[1], 1.1), RY(r), {n = M.alt[2]}) end; Y.add(e[1], 5.2, e[2], 3.4, 0.7, 3.4, M.nx, RY(45), {n = NE}) end
        local function delik(x, z, c) for _, r in ipairs({0, 45}) do Y.add(x, 0.08, z, 6.2, 0.14, 6.2, c, RY(r), {n = NE}); Y.add(x, 0.14, z, 4.9, 0.16, 4.9, {10, 10, 14}, RY(r)) end end
        for _, e in ipairs(O.dl) do delik(e[1], e[2], KRM) end; delik(O.he[1], O.he[2], YSL); Y.add(O.he[1], 7, 12.6, 1, 11, 0.6, {90, 94, 108}); Y.add(O.he[1] + 2, 11, 12.6, 4, 2.6, 0.4, YSL, nil, {n = NE})
        local x, z = O.b0[1], O.b0[2]; O.k = Y.har(x, 2.7, z, {u = 1}); for _, r in ipairs({I0, RY(45), RX(45), RZ(45)}) do Y.add(x, 2.7, z, 3.9, 3.9, 3.9, {236, 236, 244}, r, {k = O.k}) end; for i = 0, 2 do Y.add(x, 2.7, z, 5.6, 0.6, 1.4, M.nx, RY(i * 60), {k = O.k, n = NE}) end; Y.add(x, 2.7, z, 0.8, 5.6, 1.4, M.nx, nil, {k = O.k, n = NE})
        O.ipk = function() local s = O.st or {x = O.b0[1], z = O.b0[2]}; local d = V(s.x - O.he[1], 0, s.z - O.he[2]); d = d.Magnitude > 0.1 and d.Unit or V(0, 0, -1); return s.x + d.X * 5, s.z + d.Z * 5 end
    end, tik = function(G, O, now)
        local s = O.st; if not s then s = {x = O.b0[1], z = O.b0[2], vx = 0, vz = 0, t = now}; O.st = s; G.to(O.k, 0, 0, 0, 0, 0.5) end
        local dt = min(0.12, now - s.t); s.t = now; if s.bek then if now > s.bek then s.bek = nil end return end
        for _, p in ipairs(O.pl) do local dx, dz = s.x - p.l.X, s.z - p.l.Z; local d = math.sqrt(dx * dx + dz * dz); if d < 5 and d > 0.05 and p.l.Y < 8 then local g = 15; s.vx = s.vx + (dx / d * g - s.vx) * min(1, dt * 7); s.vz = s.vz + (dz / d * g - s.vz) * min(1, dt * 7) end end
        local f = math.exp(-1.1 * dt); s.vx, s.vz = s.vx * f, s.vz * f; s.x, s.z = s.x + s.vx * dt, s.z + s.vz * dt
        if abs(s.x) > 21.6 then s.x = s.x > 0 and 21.6 or -21.6; s.vx = -s.vx * 0.6 end; if s.z < -21.4 then s.z = -21.4; s.vz = -s.vz * 0.6 elseif s.z > 10.8 then s.z = 10.8; s.vz = -s.vz * 0.6 end
        for _, e in ipairs(O.en) do local dx, dz = s.x - e[1], s.z - e[2]; local d = math.sqrt(dx * dx + dz * dz); local r = e[3] + 2.7; if d < r and d > 0.01 then dx, dz = dx / d, dz / d; s.x, s.z = e[1] + dx * r, e[2] + dz * r; local v = s.vx * dx + s.vz * dz; if v < 0 then s.vx, s.vz = s.vx - 1.7 * v * dx, s.vz - 1.7 * v * dz end end end
        local function yer(y, t, l) G.to(O.k, s.x - O.b0[1], y, s.z - O.b0[2], 0, t, nil, l) end
        if (s.x - O.he[1]) ^ 2 + (s.z - O.he[2]) ^ 2 < 7.5 then s.x, s.z = O.he[1], O.he[2]; yer(-4.6, 0.5); G.lamba(O, 1, true); O.coz() return end
        for _, e in ipairs(O.dl) do if (s.x - e[1]) ^ 2 + (s.z - e[2]) ^ 2 < 5.5 then s.x, s.z = e[1], e[2]; yer(-6, 0.4); s.vx, s.vz = 0, 0; s.bek = now + 1.6; G.yanlis(O); task.delay(0.8, function() if O.st == s then s.x, s.z = O.b0[1], O.b0[2]; G.to(O.k, 0, 0, 0, 0, 0.5) end end) return end end
        if abs(s.vx) + abs(s.vz) > 0.15 then yer(0, 0.08, true) end
    end}
    -- 11) KIRMIZI ISIK: heykel sana bakarken kipirdama
    BUL.dur = {lamba = 1, ad = "K\u{0131}rm\u{0131}z\u{0131} \u{0131}\u{015F}\u{0131}k", kur = function(Y, O, R)
        duzZemin(Y, O); for _, e in ipairs({{-17, {250, 250, 250}}, {2.4, YSL}}) do Y.add(0, 0.12, e[1], 2 * O.C - 8, 0.24, 1.4, e[2], nil, {n = NE}) end; O.cz1 = #Y.b
        for i = -3, 3 do for j = 0, 2 do Y.add(i * 6.4 + (j % 2) * 3.2 - 1.6, 0.07, -12 + j * 5, 2.4, 0.14, 2.4, ton(O.zem, 0.7), RY(45)) end end
        for _, r in ipairs({0, 45}) do Y.add(0, 0.5, 8, 9.6, 1, 9.6, ton(TM[O.t].alt[1], 1), RY(r)) end; O.k = Y.har(0, 0, 8, {u = 1}); heykel(Y, O.k, 0, 8, {150, 152, 160}, {110, 112, 122}, {t = O.t, goz = {255, 40, 40}}); for _, s in ipairs({1, -1}) do Y.add(s * 3.4, 12, 7, 1.4, 8, 1, {90, 40, 44}, RZ(s * -24), {k = O.k}) end; O.ipk = function() return 0, -20 end
    end, tik = function(G, O, now)
        local s = O.st; if not s then s = {p = {}, kir = false, t = now + 0.8}; O.st = s; G.to(O.k, 0, 0, 0, 0, 0.3); sb(G, O.cz1, YSL) end
        if now > s.t then s.kir = not s.kir; s.t = now + (s.kir and 1.6 + math.random() * 1.2 or 0.8 + math.random() * 0.8); s.bas = now; G.to(O.k, 0, 0, 0, s.kir and 180 or 0, 0.3); G.parla(O.k, s.kir and KRM or YSL); sb(G, O.cz1, s.kir and KRM or YSL) end
        for _, p in ipairs(O.pl) do local e = s.p[p.p]; if not e then e = {}; s.p[p.p] = e end
            if p.l.Z < -16.6 then e.ok = true end
            if s.kir and now - s.bas > 0.65 and e.l and e.ok and p.l.Z > -16.6 and (p.l - e.l).Magnitude > 0.42 then e.ok = false; if p.p == Players.LocalPlayer then G.kirmizi = now; G.yaz_(L("K\u{0131}p\u{0131}rdad\u{0131}n! Beyaz \u{00E7}izgiye d\u{00F6}n", "You moved! Back to the white line", "\u{00A1}Te moviste! Vuelve a la l\u{00ED}nea blanca"), 3) end end
            e.l = p.l; if e.ok and p.l.Z > 2.4 and abs(p.l.X) < O.C - 3 then G.lamba(O, 1, true); G.parla(O.k, YSL); O.coz() return end end
    end}
    -- 12) GORUNMEZ KOPRU: yolu bir an gor, aklindan yuru
    BUL.kopru = {lamba = 1, ad = "G\u{00F6}r\u{00FC}nmez k\u{00F6}pr\u{00FC}", kur = function(Y, O, R)
        duzZemin(Y, O); O.i, O.iy = {}, {}; local c = R.i(1, 5); O.yl = {}
        for r = 1, 6 do local n = max(1, min(5, c + R.i(-2, 2))); if r == 1 then n = c end; O.iy[r] = {}; for q = min(c, n), max(c, n) do O.iy[r][q] = true end; O.yl[#O.yl + 1] = {r, c}; if n ~= c then for q = c, n, n > c and 1 or -1 do if q ~= c then O.yl[#O.yl + 1] = {r, q} end end end; c = n end
        Y.add(0, 0.03, -2, 43, 0.1, 30.6, {18, 18, 26}); for r = 1, 6 do O.i[r] = {}; for q = 1, 5 do local x, z = (q - 3) * 8.4, r * 5 - 19.5; Y.add(x, 0.12, z, 7.8, 0.2, 4.5, {40, 44, 58}, nil, {n = NE}); O.i[r][q] = #Y.b end end
        Y.add(-20.5, 0.2, -20.8, 6, 0.4, 6, {40, 42, 54}); Y.add(-20.5, 0.4, -20.8, 4.6, 0.3, 4.6, {80, 200, 255}, RY(45), {n = NE}); O.ipk = function() return -20.5, -20.8 end
    end, tik = function(G, O, now)
        local K0 = {40, 44, 58}; local s = O.st; if not s then s = {p = {}}; O.st = s; for r = 1, 6 do for q = 1, 5 do sb(G, O.i[r][q], K0) end end end
        if bas(O, "g", -20.5, -20.8, 3.4) or (#O.pl > 0 and not s.ilk) then s.ilk = true; s.gt = now + 3.2; for r = 1, 6 do for q in pairs(O.iy[r]) do sb(G, O.i[r][q], {90, 255, 220}) end end end
        if s.gt and now > s.gt then s.gt = nil; for r = 1, 6 do for q in pairs(O.iy[r]) do sb(G, O.i[r][q], K0) end end end
        if s.kz and now > s.kz[3] then sb(G, O.i[s.kz[1]][s.kz[2]], K0); s.kz = nil end
        for _, p in ipairs(O.pl) do local e = s.p[p.p] or {}; s.p[p.p] = e; local r, q = floor((p.l.Z + 22) / 5), floor(p.l.X / 8.4 + 3.5)
            if p.l.Z < -17.2 then e.ok = true; e.r = 0 elseif r >= 1 and r <= 6 and q >= 1 and q <= 5 and p.l.Y < 6 and e.ok then
                if not O.iy[r][q] or r > e.r + 1 then e.ok = false; if not s.kz then s.kz = {r, q, now + 1}; sb(G, O.i[r][q], KRM) end; if p.p == Players.LocalPlayer then G.kirmizi = now; G.yaz_(L("K\u{00F6}pr\u{00FC}den d\u{00FC}\u{015F}t\u{00FC}n! Ba\u{015F}a d\u{00F6}n", "You left the bridge! Go back", "\u{00A1}Te saliste! Vuelve al inicio"), 3) end
                else e.r = max(e.r, r) end
            end
            if e.ok and e.r >= 6 then G.lamba(O, 1, true); for r2 = 1, 6 do for q2 in pairs(O.iy[r2]) do sb(G, O.i[r2][q2], YSL) end end; O.coz() return end end
    end}
    -- 13) TEK CIZGI: her kareye bir kere bas
    BUL.cizgi = {lamba = 1, ad = "Tek \u{00E7}izgi", kur = function(Y, O, R)
        duzZemin(Y, O); local en; for _ = 1, 300 do local c, v, l = R.i(1, 16), {}, {}; while c do v[c] = true; l[#l + 1] = c; local x, z = (c - 1) % 4, floor((c - 1) / 4); local n = {}; for _, d in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do local a, b = x + d[1], z + d[2]; if a >= 0 and a < 4 and b >= 0 and b < 4 and not v[b * 4 + a + 1] then n[#n + 1] = b * 4 + a + 1 end end; c = #n > 0 and n[R.i(1, #n)] or nil end; if not en or #l > #en and #l <= 14 or #en > 14 then en = l end; if #en >= 11 and #en <= 14 then break end end
        O.yl = en; O.i, O.v = {}, {}; for _, c in ipairs(en) do O.v[c] = true end; O.xz = function(i) return ((i - 1) % 4 - 1.5) * 9.4, floor((i - 1) / 4) * 7.4 - 14.5 end
        for i = 1, 16 do local x, z = O.xz(i); if O.v[i] then Y.add(x, 0.08, z, 8.4, 0.14, 6.6, {26, 28, 36}); Y.add(x, 0.18, z, 7.4, 0.2, 5.6, SNK, nil, {n = NE}); O.i[i] = #Y.b else for _, r in ipairs({0, 45}) do Y.add(x, 1.6, z, 3.4, 3.2, 3.4, ton(TM[O.t].alt[1], 1.1), RY(r), {n = TM[O.t].alt[2]}) end end end
        local x, z = O.xz(en[1]); Y.add(x, 0.34, z, 2.6, 0.2, 2.6, {255, 220, 60}, RY(45), {n = NE}); O.ipk = function() local s = O.st; return O.xz(en[s and #s.l + 1 <= #en and #s.l + 1 or 1]) end
    end, tik = function(G, O, now)
        local s = O.st; if not s then s = {l = {}, g = {}}; O.st = s; for _, c in ipairs(O.yl) do sb(G, O.i[c], SNK) end end
        if s.wt then if now > s.wt then O.st = nil end return end
        for i in pairs(O.i) do local x, z = O.xz(i); if bas(O, i, x, z, 3.1) then local n = #s.l; local son = s.l[n]
            local ok; if n == 0 then ok = i == O.yl[1] and 1 or nil elseif s.g[i] then ok = false else local a, b = i - 1, son - 1; ok = abs(a % 4 - b % 4) + abs(floor(a / 4) - floor(b / 4)) == 1 end
            if ok == false then s.wt = now + 1.4; for _, c in ipairs(s.l) do sb(G, O.i[c], KRM) end; G.yanlis(O) return
            elseif ok then s.g[i] = true; s.l[n + 1] = i; sb(G, O.i[i], {255, 150, 40}); if n + 1 == #O.yl then for _, c in ipairs(O.yl) do sb(G, O.i[c], YSL) end; G.lamba(O, 1, true); O.coz() return end end end end
    end}
    -- 14) SU BORUSU: borulari cevir, su aksin. yon: 0 +x, 1 +z, 2 -x, 3 -z
    local BRA = {I = {0, 2}, L = {0, 1}}
    local function brAk(q, o)   -- su nereye kadar gider
        local g, Q, h, son = {}, {}, 1, false; local function uc(i, d) for _, e in ipairs(BRA[q.t[i]]) do if (e - o[i]) % 4 == d then return true end end return false end
        local i0 = (q.r - 1) * 4 + 1; if uc(i0, 2) then g[i0] = true; Q[1] = i0 end
        while Q[h] do local i = Q[h]; h = h + 1; local a, b = (i - 1) % 4, floor((i - 1) / 4)
            for d, v in pairs({[0] = {1, 0}, [1] = {0, 1}, [2] = {-1, 0}, [3] = {0, -1}}) do if uc(i, d) then local x, z = a + v[1], b + v[2]; if d == 1 and b == 2 and a + 1 == q.c then son = true elseif x >= 0 and x < 4 and z >= 0 and z < 3 then local k = z * 4 + x + 1; if not g[k] and uc(k, (d + 2) % 4) then g[k] = true; Q[#Q + 1] = k end end end end end
        return g, son
    end
    BUL.boru = {lamba = 1, ad = "Su borusu", kur = function(Y, O, R)
        duzZemin(Y, O); local q; for _ = 1, 400 do local r, c = R.i(1, 3), R.i(1, 4); local i, v, yl, d0 = (r - 1) * 4 + 1, {}, {}, 2; local ok = false
            while i and not v[i] do v[i] = true; local a, b = (i - 1) % 4, floor((i - 1) / 4); local n = {}; for d, e in pairs({[0] = {1, 0}, [1] = {0, 1}, [2] = {-1, 0}, [3] = {0, -1}}) do local x, z = a + e[1], b + e[2]; if d ~= d0 and x >= 0 and x < 4 and z >= 0 and z < 3 and not v[z * 4 + x + 1] then n[#n + 1] = {d, z * 4 + x + 1} end end; table.sort(n, function(x, y) return x[1] < y[1] end); if a + 1 == c and b == 2 and d0 ~= 1 and (#n == 0 or R.f() < 0.5) then yl[#yl + 1] = {i, d0, 1}; ok = true break end; if #n == 0 then break end; local s = n[R.i(1, #n)]; yl[#yl + 1] = {i, d0, s[1]}; d0 = (s[1] + 2) % 4; i = s[2] end
            if ok and #yl >= 5 and #yl <= 10 then q = {r = r, c = c, t = {}, s = {}}; for k = 1, 12 do q.t[k] = R.i(1, 2) == 1 and "I" or "L" end; for _, e in ipairs(yl) do local f = (e[2] - e[3]) % 4; q.t[e[1]] = f == 2 and "I" or "L"; for o_ = 0, 3 do local A_ = BRA[q.t[e[1]]]; local x, y = (A_[1] - o_) % 4, (A_[2] - o_) % 4; if (x == e[2] and y == e[3]) or (x == e[3] and y == e[2]) then q.s[e[1]] = o_ break end end end
                q.o = {}; for k = 1, 12 do q.o[k] = R.i(0, 3) end; if not select(2, brAk(q, q.o)) then q.yl = yl break end; q = nil end end
        O.q = q; O.k = {}; O.xz = function(i) return ((i - 1) % 4 - 1.5) * 10, floor((i - 1) / 4) * 9 - 13 end; local MV, x0 = {44, 60, 84}, nil
        for i = 1, 12 do local x, z = O.xz(i); Y.add(x, 0.08, z, 9.2, 0.14, 8.2, {38, 42, 54}); local k = Y.har(x, 0, z, {u = 1}); O.k[i] = k; for _, e in ipairs(BRA[q.t[i]]) do local d = ({[0] = {1, 0}, [1] = {0, 1}, [2] = {-1, 0}})[(e - q.o[i]) % 4] or {0, -1}; Y.add(x + d[1] * 2.1, 0.9, z + d[2] * 2.1, d[1] ~= 0 and 4.4 or 2.2, 1.5, d[1] ~= 0 and 2.2 or 4.4, MT, nil, {k = k}); Y.add(x + d[1] * 2.1, 1.75, z + d[2] * 2.1, d[1] ~= 0 and 4.4 or 1, 0.4, d[1] ~= 0 and 1 or 4.4, MV, nil, {k = k, n = NE}) end; Y.add(x, 1, z, 3, 1.8, 3, KY, nil, {k = k}); Y.add(x, 2, z, 1.4, 0.4, 1.4, MV, nil, {k = k, n = NE}) end
        do local _, z = O.xz((q.r - 1) * 4 + 1); Y.add(-22.4, 1.6, z, 4, 3.2, 4, {40, 90, 150}); Y.add(-22.4, 3.6, z, 2.6, 0.8, 2.6, {60, 190, 255}, nil, {n = NE}); local x = (q.c - 2.5) * 10; Y.add(x, 1, 11.6, 5, 2, 3.4, {50, 54, 66}); Y.add(x, 2.2, 11.6, 3.6, 0.5, 2.2, SNK, nil, {n = NE}); O.hv = #Y.b end
        O.ipk = function() local o_ = O.st and O.st.o or q.o; for _, e in ipairs(q.yl) do if (o_[e[1]] - q.s[e[1]]) % (q.t[e[1]] == "I" and 2 or 4) ~= 0 then return O.xz(e[1]) end end return 0, 0 end
    end, tik = function(G, O)
        local q = O.q; local function ciz() local g, son = brAk(q, O.st.o); for i = 1, 12 do G.parla(O.k[i], g[i] and {50, 200, 255} or nil) end return son end
        if not O.st then O.st = {o = {unpack(q.o)}, a = {}}; for i = 1, 12 do O.st.a[i] = 0; G.to(O.k[i], 0, 0, 0, 0, 0.3) end; sb(G, O.hv, SNK); ciz() end
        for i = 1, 12 do local x, z = O.xz(i); if bas(O, i, x, z, 3.8) then O.st.o[i] = (O.st.o[i] + 1) % 4; O.st.a[i] = O.st.a[i] + 90; G.to(O.k[i], 0, 0, 0, O.st.a[i], 0.3); if ciz() then sb(G, O.hv, {50, 200, 255}); G.lamba(O, 1, true); O.coz() return end end end
    end}
    -- 15) TERAZI: sagdaki agirliklari sec, iki kefeyi esitle
    BUL.terazi = {lamba = 1, ad = "Terazi", kur = function(Y, O, R)
        duzZemin(Y, O); local w = R.mix({1, 2, 3, 4, 5, 6, 7, 8, 9}); O.w = {}; for i = 1, 6 do O.w[i] = w[i] end; local a = R.mix({1, 2, 3, 4, 5, 6}); O.hd = {[a[1]] = true, [a[2]] = true, [a[3]] = true}; O.T = O.w[a[1]] + O.w[a[2]] + O.w[a[3]]; O.i = {}; local M = TM[O.t]
        for _, r in ipairs({0, 45}) do Y.add(0, 0.8, 7, 7, 1.6, 7, ton(M.alt[1], 1), RY(r), {n = M.alt[2]}) end; Y.add(0, 7, 7, 1.6, 12, 1.6, SR_); O.kb = Y.har(0, 13, 7, {a = {0, 0, 1}, u = 1}); Y.add(0, 13, 7, 27, 1, 1.4, SR_, nil, {k = O.kb}); Y.add(0, 13, 7, 2.6, 2.6, 2, M.nx, RZ(45), {k = O.kb, n = NE})
        O.kf = {}; for j, s in ipairs({-1, 1}) do local k = Y.har(s * 12.6, 6, 7, {u = 1}); O.kf[j] = k; Y.add(s * 12.6, 4, 7, 9, 0.7, 7, SR_, nil, {k = k}); for _, u in ipairs({1, -1}) do Y.add(s * 12.6 + u * 2, 8.4, 7, 0.4, 9, 0.4, {200, 204, 214}, RZ(u * 24), {k = k}) end
            if j == 1 then for i = 1, O.T do local n = i - 1; Y.add(-12.6 - 3 + (n % 4) * 2, 5 + floor(n / 8) * 1.5, 7 - 1.4 + floor(n / 4) % 2 * 2.8, 1.6, 1.3, 1.6, {90, 160, 255}, nil, {k = k, n = NE}) end else Y.add(12.6, 5, 7, 6, 1.4, 4, {255, 170, 60}, nil, {k = k, n = NE}) end end
        for i = 1, 6 do local x, z = ((i - 1) % 3 - 1) * 13, i <= 3 and -14.5 or -5; Y.add(x, 0.1, z, 9, 0.2, 7.6, {30, 32, 42}); Y.add(x, 0.24, z, 8, 0.2, 6.6, {70, 60, 44}, nil, {n = NE}); O.i[i] = #Y.b; for n = 0, O.w[i] - 1 do Y.add(x - 2.6 + n % 3 * 2.6, 0.42, z - 1.9 + floor(n / 3) * 1.9, 1.5, 0.3, 1.2, {255, 236, 190}) end end
        O.xz = function(i) return ((i - 1) % 3 - 1) * 13, i <= 3 and -14.5 or -5 end; O.ipk = function() for i = 1, 6 do if (O.st and O.st.v[i] or false) ~= (O.hd[i] or false) then return O.xz(i) end end return 0, 0 end
    end, tik = function(G, O, now)
        local s = O.st; local function ag() local t = 0; for i = 1, 6 do if s.v[i] then t = t + O.w[i] end end; local d = max(-14, min(14, (O.T - t) * 1.2)); G.to(O.kb, 0, 0, 0, d, 0.8); local y = 12.6 * math.sin(rad(d)); G.to(O.kf[1], 0, -y, 0, 0, 0.8); G.to(O.kf[2], 0, y, 0, 0, 0.8); s.es = t == O.T and now or nil end
        if not s then s = {v = {}}; O.st = s; for i = 1, 6 do sb(G, O.i[i], {70, 60, 44}) end; ag() end
        for i = 1, 6 do local x, z = O.xz(i); if bas(O, i, x, z, 3.8) then s.v[i] = not s.v[i] or nil; sb(G, O.i[i], s.v[i] and {255, 170, 60} or {70, 60, 44}); ag() end end
        if s.es and now - s.es > 1.1 then G.lamba(O, 1, true); O.coz() end
    end}
    -- 16) KOVALAMACA: kacan isigi koseye sikistir, 3 kere yakala
    BUL.kovala = {lamba = 3, ad = "Kovalamaca", kur = function(Y, O, R)
        duzZemin(Y, O); local M = TM[O.t]; for i = 0, 5 do local a = i * math.pi / 3; Y.add(cos(a) * 11, 0.08, -4 + sin(a) * 11, 12.6, 0.16, 0.8, M.nx, RY(-math.deg(a) + 90), {n = NE}) end
        for _, e in ipairs({{-9, -11}, {9, -11}, {0, 3}}) do for _, r in ipairs({0, 45}) do Y.add(e[1], 2.4, e[2], 3, 4.8, 3, ton(M.alt[1], 1.1), RY(r), {n = M.alt[2]}) end end; O.en = {{-9, -11, 2.3}, {9, -11, 2.3}, {0, 3, 2.3}, {20.6, -21, 4.4}}
        O.k = Y.har(0, 3.4, -4, {u = 1}); for _, r in ipairs({I0, RY(45) * RX(45)}) do Y.add(0, 3.4, -4, 2.8, 2.8, 2.8, {255, 240, 120}, r, {k = O.k, n = NE}) end; for i = 0, 2 do Y.add(0, 3.4, -4, 0.5, 6, 0.5, {255, 255, 220}, RZ(i * 60 + 30), {k = O.k, n = NE}) end; O.ipk = function() local s = O.st; return s and s.x or 0, s and s.z or -4 end
    end, tik = function(G, O, now)
        local s = O.st; if not s then s = {x = 0, z = -4, n = 0, t = now, en = 4, a = 0}; O.st = s; G.to(O.k, 0, 0, 0, 0, 0.4); for i = 1, 3 do G.lamba(O, i, false) end end
        local dt = min(0.12, now - s.t); s.t = now; if s.bek and now < s.bek then return end
        local fx, fz, kac = 0, 0, false; for _, p in ipairs(O.pl) do local dx, dz = s.x - p.l.X, s.z - p.l.Z; local d = math.sqrt(dx * dx + dz * dz)
            if d < 4.4 and p.l.Y < 9 then s.n = s.n + 1; G.lamba(O, s.n, true); if s.n >= 3 then G.to(O.k, s.x, 8, s.z + 4, 0, 0.6); O.coz() return end; s.bek = now + 0.9; s.en = 4; local bx, bz, bd = 0, 0, -1; for _, c in ipairs({{-19, 8}, {19, 8}, {-19, -19}, {0, -19}}) do local m = 1e9; for _, q in ipairs(O.pl) do m = min(m, (c[1] - q.l.X) ^ 2 + (c[2] - q.l.Z) ^ 2) end; if m > bd then bx, bz, bd = c[1], c[2], m end end; s.x, s.z = bx, bz; G.to(O.k, s.x, 0, s.z + 4, 0, 0.8) return end
            if d < 15 then kac = true; local g = (15 - d) / d; fx, fz = fx + dx * g, fz + dz * g end end
        s.en = max(0, min(4, s.en + (kac and -dt or dt * 1.6))); if s.en <= 0 then s.yor = now + 1.8 end; local hz = (s.yor and now < s.yor) and 5.5 or 13.5; if s.yor and now > s.yor then s.yor = nil; s.en = 3 end
        s.a = s.a + dt * 1.7; if not kac then fx, fz = cos(s.a), sin(s.a); hz = 4 else fx, fz = fx - s.x * 0.12, fz - (s.z + 5) * 0.12 end
        local m = math.sqrt(fx * fx + fz * fz); if m > 0.01 then s.x, s.z = s.x + fx / m * hz * dt, s.z + fz / m * hz * dt end; s.x = max(-20.5, min(20.5, s.x)); s.z = max(-20.5, min(9.5, s.z))
        for _, e in ipairs(O.en) do local dx, dz = s.x - e[1], s.z - e[2]; local d = math.sqrt(dx * dx + dz * dz); local r = e[3] + 1.8; if d < r and d > 0.01 then s.x, s.z = e[1] + dx / d * r, e[2] + dz / d * r end end
        G.to(O.k, s.x, 0.5 * sin(now * 5), s.z + 4, 0, 0.1, nil, true)
    end}
    local BSIRA = {"renk", "isik", "heykel", "sifre", "tas", "duvar", "iki", "bilmece", "ayna", "top", "dur", "kopru", "cizgi", "boru", "terazi", "kovala"}
    -- ayni labirentte ayni isi yaptiran iki bulmaca olmaz
    local BTUR = {renk = "sira", isik = "bas", sifre = "sira", kopru = "yuru", cizgi = "yuru", tas = "it", top = "it", heykel = "cevir", ayna = "cevir", boru = "cevir", duvar = "cevir", dur = "kos", kovala = "kos", bilmece = "bul", iki = "takim", terazi = "tart"}
    local function yan(i, j) local a, b, c, d = (i - 1) % 3, floor((i - 1) / 3), (j - 1) % 3, floor((j - 1) / 3); return abs(a - c) + abs(b - d) <= 1 end
    -- odanin govdesi: arka duvar + kapi + kure ayagi
    local function oda(Y, ad, F, C, H, FT, zem, duv, ku, R, t, SC)
        local B = BUL[ad]
        local T0, S0 = Y.T, Y.S; Y.T = F; Y.S = SC
        C, H, FT = C / SC, H / SC, FT / SC
        local O = {ad = ad, C = C, H = H, FT = FT, zem = zem, duv = duv, zb = C - 11, F = F, yan = yan, pl = {}, kx = 0, S = SC, t = t, lm = {}, cz = {}}
        local h0, M = #Y.h, TM[t]
        B.kur(Y, O, R)
        if not B.uc then
            for _, s in ipairs({1, -1}) do Y.add(s * (C + 5) / 2, H / 2, O.zb, C - 5.2, H, 0.6, duv) end
            Y.add(0, 13 + (H - 13) / 2, O.zb, 10, H - 13, 0.6, duv)
            kapi(Y, O, t, 0, O.zb)
        else
            local bw = 2 * C / 3
            for _, x in ipairs({-bw, 0, bw}) do Y.add(x, 12.4 + (H - 12.4) / 2, O.zb, 9.4, H - 12.4, 0.6, duv) end
            for _, e in ipairs({{-C + 0.2, -bw - 4.7}, {-bw + 4.7, -4.7}, {4.7, bw - 4.7}, {bw + 4.7, C - 0.2}}) do Y.add((e[1] + e[2]) / 2, H / 2, O.zb, e[2] - e[1], H, 0.6, duv) end
        end
        -- ilerleme lambalari: kapinin ustunde, dogru adimda duvardan cikar
        for i = 1, B.lamba or 0 do local x = (i - (B.lamba + 1) / 2) * 3.4
            Y.add(x, 17.4, O.zb - 0.45, 3, 3, 0.3, {28, 30, 38}); Y.add(x, 17.4, O.zb - 0.42, 3, 3, 0.3, {28, 30, 38}, RZ(45))
            O.lm[i] = Y.har(x, 17.4, O.zb + 0.9, {u = 1}); Y.add(x, 17.4, O.zb + 0.9, 2.2, 2.2, 0.8, {80, 255, 120}, nil, {k = O.lm[i], n = NE})
        end
        -- cozulunce kapiya dogru yanan cizgi (sonuk koyu neon; sirayla yesile boyanir)
        if B.cizgi then local n = 4; local w = (O.zb - 1 - B.cizgi) / n; for i = 1, n do Y.add(0, 0.1, B.cizgi + (i - 0.5) * w, 1.6, 0.24, w * 0.8, {20, 60, 34}, nil, {n = NE}); O.cz[i] = #Y.b end end
        if KAL then
            -- kose sutunlari + duvar kusagi
            local a = M.alt
            for _, sx in ipairs({1, -1}) do
                local x, z = sx * (C - 1.6), O.zb - 1.7
                Y.add(x, H / 2, z, 2.2, H - 0.4, 2.2, ton(a[1], 1.1), RY(45), {n = a[2]}); Y.add(x, 1.2, z, 3, 2.4, 3, ton(a[1], 0.85), RY(45), {n = a[2]}); Y.add(x, 11, z, 2.6, 0.7, 2.6, M.nx, RY(45), {n = NE})
                Y.add(sx * (C - 0.7), 1.1, -5.5, 0.9, 2.2, 2 * C - 13, ton(a[1], 1), nil, {n = a[2]}); Y.add(sx * (C - 0.6), 14, -5.5, 0.5, 0.5, 2 * C - 13, M.nx, nil, {n = NE})
            end
            -- rehber masasi: kucuk model + ziplayan kucuk adam cozumu gosterir
            local px, pz, y = 20.6, -21, 3.2
            for _, r in ipairs({0, 45}) do Y.add(px, 1.5, pz, 3.4, 3, 3.4, ton(a[1], 1.05), RY(r), {n = a[2]}) end Y.add(px, 3.05, pz, 6, 0.4, 5.4, {36, 38, 48}); for _, s in ipairs({1, -1}) do Y.add(px, 3.1, pz + s * 2.8, 6.2, 0.5, 0.3, M.nx, nil, {n = NE}); Y.add(px + s * 3.1, 3.1, pz, 0.3, 0.5, 5.9, M.nx, nil, {n = NE}) end
            local ad3 = {renk = {{-2.1, 0}, {-0.7, 0}, {0.7, 0}, {2.1, 0}}, isik = {{-1.4, -1.4}, {0, 0}, {1.4, 1.4}}, heykel = {{-1.6, -1.5}, {0, -1.5}, {1.6, -1.5}}, sifre = {{-1.4, -0.6}, {0, 0.8}, {1.4, -0.6}}, tas = {{-1.8, 0}, {-0.6, 0}, {0.6, 0}}, duvar = {{-1.6, -1.6}, {-1.6, 1}, {1.2, 1}}, iki = {{-2, 0.8}, {2, 0.8}}, bilmece = {{0, -1.4}, {1.8, 0.6}}, ayna = {{-1.8, -1.2}, {0, -1.2}, {0, 1.4}}, top = {{-1.8, -1.2}, {0, 0}, {1.8, 1.2}}, dur = {{0, -1.8}, {0, 0}, {0, 1.6}}, kopru = {{-1.4, -1.6}, {-1.4, 0}, {1, 0}, {1, 1.6}}, cizgi = {{-1.6, -1.4}, {0, -1.4}, {0, 0.4}, {1.6, 0.4}}, boru = {{-1.8, 0}, {0, 0}, {0, 1.6}}, terazi = {{-1.8, -1.2}, {1.8, -1.2}, {0, 1}}, kovala = {{-1.8, -1.6}, {1.8, -1.6}, {1.8, 1.4}, {-1.8, 1.4}}}
            local AK, l = {{255, 70, 70}, {70, 140, 255}, {255, 210, 50}, {80, 230, 110}}, ad3[ad]
            for i, e in ipairs(l) do Y.add(px + e[1], y + 0.12, pz + e[2], 1.1, 0.24, 1.1, AK[i], nil, {n = NE}) end
            if ad == "heykel" or ad == "bilmece" then for i = -1, 1 do Y.add(px + i * 1.8, y + 0.9, pz + 1.5, 0.6, 1.5, 0.5, i == 1 and ad == "bilmece" and KZ or MT); Y.add(px + i * 1.8, y + 1.9, pz + 1.5, 0.5, 0.5, 0.5, AC) end
            elseif ad == "tas" then Y.add(px + 1.9, y + 0.6, pz, 1.1, 1.1, 1.1, MT); Y.add(px + 1.9, y + 1.25, pz, 0.7, 0.2, 0.7, AK[2], nil, {n = NE})
            elseif ad == "duvar" then for i, e in ipairs({{-0.4, -0.4, 0}, {0, 1.6, 90}}) do Y.add(px + e[1], y + 0.9, pz + e[2], 2.2, 1.6, 0.25, AK[i], RY(e[3])) end
            else Y.add(px, y + 1.2, pz + 2.4, 4.6, 2.2, 0.3, {30, 32, 42}); for i = 1, min(3, #l) do Y.add(px + (i - 2) * 1.3, y + 1.3, pz + 2.2, 0.8, 0.8, 0.2, AK[i], nil, {n = NE}) end end
            local kk, tt = {{0, 0, 0, 0, 0}}, 0
            for i, e in ipairs(l) do local x, z = e[1] - l[1][1], e[2] - l[1][2]; if i > 1 then local p = l[i - 1]; kk[#kk + 1] = {tt + 0.2, (x + p[1] - l[1][1]) / 2, 1.1, (z + p[2] - l[1][2]) / 2, 0}; tt = tt + 0.4; kk[#kk + 1] = {tt, x, 0, z, 0} end; tt = tt + 0.7; kk[#kk + 1] = {tt, x, 0, z, 0} end
            kk[#kk + 1] = {tt + 0.3, (l[#l][1] - l[1][1]) / 2, 1.8, (l[#l][2] - l[1][2]) / 2, 0}; kk[#kk + 1] = {tt + 0.6, 0, 0, 0, 0}
            local k = Y.har(px + l[1][1], y + 0.6, pz + l[1][2], {k = kk, lp = 1, r = 45}); local mx, mz = px + l[1][1], pz + l[1][2]
            Y.add(mx, y + 0.75, mz, 0.5, 0.8, 0.35, {60, 130, 240}, nil, {k = k}); Y.add(mx, y + 1.35, mz, 0.42, 0.42, 0.42, {255, 206, 90}, nil, {k = k})
        end
        local kz = C - 4.4
        for _, r in ipairs({0, 45}) do Y.add(O.kx, 0.4, kz, 4.6, 0.8, 4.6, ton(M.alt[1], 0.9), RY(r)) end Y.add(O.kx, 1.2, kz, 3, 1.2, 3, SR_, RY(22)); Y.add(O.kx, 1.9, kz, 3.4, 0.4, 3.4, M.nx, RY(22), {n = NE})
        O.kure = Y.har(O.kx, 4.6, kz, {u = 1})
        Y.add(O.kx, 4.6, kz, 2.2, 2.2, 2.2, ku, nil, {k = O.kure, n = NE, cc = 0}); Y.add(O.kx, 4.6, kz, 2.2, 2.2, 2.2, ku, RY(45) * RX(45), {k = O.kure, n = NE, cc = 0})
        O.ks = {}; for i = h0 + 1, #Y.h do if Y.h[i].u then O.ks[#O.ks + 1] = i end end
        O.tik = B.tik; O.ozel = B.reset; O.bad = B.ad
        if not O.ipk and B.ip then O.ipk = function() return B.ip[1], B.ip[2] end end
        O.duz = {}; Y.T = T0; Y.S = S0
        return O
    end
    local function sivri(Y, x, y, z, L, w, k, r)
        if KAL then local h = L + 1.1; Y.add(x, y + h * 0.26, z, w * 1.15, h * 0.52, w * 1.15, MT, RY(45), {k = k}); Y.add(x, y + h * 0.63, z, w * 0.72, h * 0.3, w * 0.72, AC, RY(45), {k = k}); Y.add(x, y + h * 0.88, z, w * 0.36, h * 0.24, w * 0.36, KZ, RY(45), {k = k}) return end
        Y.add(x, y + L / 2, z, w, L, w, {170, 174, 186}, RY(45), {k = k}); Y.add(x, y + L + 0.4, z, w * 0.5, 1.4, w * 0.5, {235, 235, 240}, nil, {k = k}) end
    -- ===== NEON YAZI (iki yuzlu): ASAGI IN =====
    local HRF = {A = {{-1.3, 0, 0.7, 5}, {1.3, 0, 0.7, 5}, {0, 2.2, 3, 0.7}, {0, 0, 3, 0.7}}, S = {{0, 2.2, 3.2, 0.7}, {-1.3, 1.2, 0.7, 2.6}, {0, 0, 3.2, 0.7}, {1.3, -1.2, 0.7, 2.6}, {0, -2.2, 3.2, 0.7}, {0, -3.2, 0.8, 1.6}},
        G = {{0, 2.2, 3.2, 0.7}, {-1.3, 0, 0.7, 5}, {0, -2.2, 3.2, 0.7}, {1.3, -1.1, 0.7, 2.8}, {0.7, 0, 1.6, 0.7}, {0, 3.4, 2, 0.6}}, I = {{0, 0, 0.8, 5}}, J = {{0, 0, 0.8, 5}, {0, 3.4, 0.9, 0.9}}, N = {{-1.4, 0, 0.7, 5}, {1.4, 0, 0.7, 5}, {0, 0, 0.7, 5.2, 30}}, O = {{-1.3, 0, 0.7, 5}, {1.3, 0, 0.7, 5}, {0, 2.2, 3, 0.7}, {0, -2.2, 3, 0.7}}, D = {{-1.3, 0, 0.7, 5}, {1.3, 0, 0.7, 3.4}, {-0.3, 2.2, 2.6, 0.7}, {-0.3, -2.2, 2.6, 0.7}}, W = {{-1.6, 0, 0.6, 5}, {0, -0.6, 0.6, 3.6}, {1.6, 0, 0.6, 5}, {0, -2.2, 3.6, 0.7}}, B = {{-1.3, 0, 0.7, 5}, {1.2, 1.1, 0.7, 1.7}, {1.3, -1.1, 0.7, 1.9}, {-0.2, 2.2, 2.6, 0.7}, {0, 0, 2.8, 0.7}, {0, -2.2, 3, 0.7}}, Q = {{1.2, 0, 0.7, 5}, {0, -2.2, 3, 0.7}, {-1.3, -1.4, 0.7, 1.6}}}
    local function yazi(Y, x, y, z, k)
        Y.add(x, y, z, 41, 9.6, 0.8, {16, 16, 22}, nil, {k = k})
        for _, y0 in ipairs({0, 180}) do
            local T0 = Y.T; Y.T = T0 * CFrame.new(x, y, z) * RY(y0)
            local yz = GENV.MRLUK_LANG == "en" and "GO DOWN" or GENV.MRLUK_LANG == "es" and "BAQA" or "ASAGI JN"; local px = -(#yz - 1) * 2.45
            for ch in yz:gmatch(".") do
                if HRF[ch] then for _, q in ipairs(HRF[ch]) do Y.add(px, q[2], 0.5, q[3], q[4], 0.5, {255, 230, 40}, q[5] and RZ(q[5]) or nil, {k = k, n = NE}, nil) ; Y.b[#Y.b].lcf = {(Y.T * CFrame.new(px + q[1], q[2], 0.5) * (q[5] and RZ(q[5]) or I0)):GetComponents()} end end
                px = px + 4.9
            end
            Y.T = T0
        end
    end
    -- ===== DONUS ODASI: her tuzak portalinin esi burada; ortadaki huni aktarma portalina iner. Aktarmanin rengi kayit noktasina gore degisir =====
    local function donus(Y, P, tuz)
        local B = P.bas * CFrame.new(0, 0, 11)   -- giris kapisi
        if tuz then for i = 1, 3 do local x = (i - 2) * 26; Y.T = B * CFrame.new(x, -22, -10); local k = Y.har(0, 0, 0, {u = 1}); P.yak[i] = k; Y.add(0, 0, 0, 13.4, 13.2, 1.8, P.renk(), nil, {n = PO, k = k}); P.hub[#P.hub + 1] = {c = P.sonRenk}; azrail(Y, k) end end
        for i, c in ipairs(P.cp) do Y.T = c.F; Y.add(0, 25, P.C / 2 - 2.4, 13.4, 13.2, 1.8, CPR[i], nil, {n = PO}); for _, u in ipairs({1, -1}) do Y.add(u * 7.6, 25, P.C / 2 - 2, 1.6, 15, 3, KY); Y.add(0, 25 + u * 7.4, P.C / 2 - 2, 16.8, 1.4, 3, KY) end; Y.add(0, 34, P.C / 2 - 2, 3, 3, 1.4, CPR[i], RZ(45), {n = NE}) end
        local nh = #P.hub; local kat = nh > 9 and 2 or 1; local per = math.ceil(nh / kat); local r = max(16, per * 15 / (2 * math.pi)); local Rf = r + 14
        local h = Rf - 6.4; local y1 = 26
        Y.T = B * CFrame.new(0, 0, -30 - Rf); P.hF, P.hR = Y.T, Rf
        for i, e in ipairs(P.hub) do local q = (i - 1) % per; local lv = floor((i - 1) / per); local a = (q + lv * 0.5) * 360 / per; local g = RY(-a) ; local v = g * V(r, 0, 0); Y.add(v.X, y1 + 9 + lv * 15, v.Z, 13.4, 13.2, 1.8, e.c, g * RY(90), {n = PO}) end
        local w = 2 * Rf * tan(rad(15)) + 0.6; local T0 = Y.T
        for i = 0, 11 do Y.T = T0 * RY(i * 30); local L = h * 1.4142 + 1.4; Y.add((Rf + 6.4) / 2 + 0.3, y1 - h / 2 - 0.3, 0, L, 1.6, w, i % 2 == 0 and {70, 60, 110} or {54, 46, 90}, RZ(45), {n = "IceBlock"}); Y.add(Rf + 0.2, y1 + 18, 0, 0.6, 38, w, i % 2 == 0 and {46, 42, 70} or {38, 34, 60}) end
        Y.T = T0; Y.add(0, y1 - h - 1.6, 0, 13.4, 13.2, 1.8, BEYAZ, RX(90), {n = PO}); P.akt = #Y.b; P.aktY = y1 - h
        local g2 = 2 * Rf + 6; Y.add(0, y1 - h - 4, 0, g2, 1.2, g2, {30, 28, 44}); Y.add(0, y1 + 37.6, 0, 2 * Rf + 4, 1, 2 * Rf + 4, {58, 54, 92}, nil, {n = "GlassBlock"})   -- taban ve cati: bosluga dusulmez
        for i = 0, 3 do Y.T = T0 * RY(i * 90); Y.add(0, (y1 - h - 3.4 + y1) / 2, g2 / 2 - 0.4, g2, h + 3.4, 0.8, {38, 34, 60}) end; Y.T = T0; P.hG = g2 / 2
    end
    -- ===== GIRIS KAPISI: tas kemer + buyuk kafa + mesaleler =====
    local function giris(Y, C, H)
        local TS, T2 = {96, 104, 118}, {70, 76, 90}
        for _, s in ipairs({1, -1}) do
            for i = 0, 5 do Y.add(s * (C / 2 + 2.6), 4 + i * 8, -2, 6.4 - i % 2 * 0.7, 8, 5.4 - i % 2 * 0.6, i % 2 == 0 and TS or T2, RY(i * 3), {n = SB}) end
            Y.add(s * (C / 2 + 2.6), 1.5, -2.4, 9, 3, 8, T2, nil, {n = SB}); Y.add(s * (C / 2 + 2.6), 49.5, -2, 8.4, 3, 7, T2, nil, {n = SB})
            Y.add(s * (C / 2 + 2.6), 18, -6, 1, 5, 1, {96, 66, 40}, RX(-14), {n = WB}); Y.add(s * (C / 2 + 2.6), 21, -6.8, 2.4, 1, 2.4, KY); Y.add(s * (C / 2 + 2.6), 23, -6.8, 1.7, 3, 1.7, {90, 225, 255}, RY(45), {n = NE})
            Y.add(s * 13, 40, -2, 10, 5, 4.6, TS, RZ(s * -34), {n = SB})
        end
        Y.add(0, 45.6, -2, 24, 5, 5, T2, nil, {n = SB}); Y.add(0, 53, -2, C + 12, 4, 6, TS, nil, {n = SB})
        Y.add(0, 47, -5, 12, 9.6, 5, KEM); Y.add(0, 41, -5.4, 8, 3.6, 4.4, {206, 200, 180}); for _, s in ipairs({1, -1}) do Y.add(s * 3, 47.4, -7.6, 3.2, 3.6, 0.6, SY); Y.add(s * 3, 47.4, -8, 1.8, 1.8, 0.5, {90, 225, 255}, RZ(45), {n = NE}); Y.add(s * 8.4, 52, -4, 2.4, 9, 2.4, {190, 184, 164}, RZ(s * -36)); Y.add(s * 12, 57.4, -4, 1.5, 6, 1.5, KEM, RZ(s * -14)) end
        for i = -2, 2 do Y.add(i * 1.5, 42.8, -7.7, 1, 1.8, 0.8, {250, 248, 240}, RY(45)) end
        for i = -3, 3 do local L = 7 + (i * i * 5) % 7; Y.add(i * 5, 42.6 - L / 2, -1.4, 1.5, L, 1.5, {186, 232, 250}, RY(45), {n = IB}) end
    end
    -- ===== SUSLER: duvar, kose, kemer, tavan isigi =====
    local function susle(Y, K, R)
        local N, C, H, zw, n1, n2, n3, n4 = K.N, K.C, K.H, K.C / 2 - K.WT / 2, 0, 0, 0, 0
        local S = K.S
        local function ic(c, d) local i, j = K.ij(c); return (d == 1 and j + 1 < N) or (d == -1 and j > 0) or (d == N and i + 1 < N) or (d == -N and i > 0) end
        local function yon(d) return d == 1 and I0 or d == -1 and RY(180) or d == N and RY(90) or RY(-90) end
        local kd, sn = K.tz and 1 or 1.4, {}
        for _, c in ipairs(R.mix(K.all)) do
            local bos = not K.used[c] and not K.shaft[c] and not K.delik[c]
            local t = S.tm[K.zon(c) + 1]; sn[t] = (sn[t] or 0) + 1
            if bos then
                local km = false
                -- kemer: duz koridorda, komsusu da duz
                if n3 < S.km * kd and K.duz(c) and sn[t] % 3 == 0 then n3 = n3 + 1; km = true; K.T(c, K.don(c)); susKemer(Y, t, zw, H, R); Y.mk = Y.mk or {}; Y.mk[#Y.mk + 1] = {t, Y.T} end
                local dv = {}; for _, d in ipairs(R.mix({1, -1, N, -N})) do if not (ic(c, d) and K.op[K.key(c, c + d)]) then dv[#dv + 1] = d end end
                if #dv > 0 and n1 < S.dv * kd then n1 = n1 + 1; K.T(c, yon(dv[1])); susDuvar(Y, t, zw - 0.55, R.i(1, 2), R) end
                -- kose: iki duvarin birlestigi yer
                if not km and n2 < S.zm * kd then
                    local ks
                    for a = 1, #dv do for b = 1, #dv do if (dv[a] == 1 and dv[b] == N) then ks = 0 elseif dv[a] == 1 and dv[b] == -N then ks = -90 elseif dv[a] == -1 and dv[b] == -N then ks = 180 elseif dv[a] == -1 and dv[b] == N then ks = 90 end end end
                    if ks then n2 = n2 + 1; K.T(c, RY(ks)); susZemin(Y, t, C / 2 - 6, R.i(1, 2), R) end
                end
                if not km and K.tavan and n4 < S.tl * kd and sn[t] % 2 == 0 then n4 = n4 + 1; K.T(c); susTavan(Y, t, H, R) end
            end
        end
    end
    -- ===== ZEMIN DESENI: t bolgenin temasi, hucre merkezinde =====
    local function desen(Y, t, C, R)
        local M = TM[t]; local h = C / 2 - 3; local function p(x, z, a, b, c, r, n, y) Y.add(x, y or 0.08, z, a, 0.16, b, c, r and RY(r) or nil, {n = n}) end
        if t == 1 then local x, z, a = R.i(-6, 6), -h, R.i(-20, 20); for i = 1, 4 do local L = h * 0.55; local q = a + (i % 2 == 0 and 34 or -30); p(x + sin(rad(q)) * L / 2, z + cos(rad(q)) * L / 2, 0.7, L, i % 2 == 0 and {225, 248, 255} or {120, 210, 245}, q, i % 2 == 1 and NE or IB); x, z = x + sin(rad(q)) * L, z + cos(rad(q)) * L end; p(R.i(-8, 8), R.i(-8, 8), 7, 5, {196, 230, 246}, R.i(0, 90), IB, 0.06)
        elseif t == 2 then for i = 1, 3 do p(R.i(-9, 9), R.i(-9, 9), R.i(5, 9), R.i(4, 7), ton({70, 150, 60}, 0.8 + R.f() * 0.5), R.i(0, 90), GB, 0.05 + i * 0.03) end; for i = -1, 1 do p(i * 5, R.i(-4, 4), 1, C * 0.6, {104, 72, 44}, R.i(-24, 24), WB, 0.2) end
        elseif t == 3 then local x, z = R.i(-5, 5), -h; for i = 1, 5 do local L, q = h * 0.42, (i % 2 == 0 and 38 or -34) + R.i(-8, 8); p(x + sin(rad(q)) * L / 2, z + cos(rad(q)) * L / 2, 2.2, L + 0.8, {30, 24, 26}, q, OB, 0.07); p(x + sin(rad(q)) * L / 2, z + cos(rad(q)) * L / 2, 0.9, L + 0.4, i % 2 == 0 and {255, 170, 40} or {255, 90, 20}, q, NE, 0.12); x, z = x + sin(rad(q)) * L, z + cos(rad(q)) * L end
        elseif t == 4 then for _, s in ipairs({1, -1}) do p(s * 3.2, 0, 0.7, C - 2, {150, 156, 168}, nil, "MetalBlock", 0.3) end; for i = -3, 3 do p(0, i * C / 7.4, 10, 1.8, {96, 66, 40}, nil, WB, 0.12) end
        elseif t == 5 then local r = R.i(8, 11); for i = 0, 5 do local a = rad(i * 60); p(cos(a) * r, sin(a) * r, 0.8, r * 1.16, i % 2 == 0 and {214, 112, 255} or {120, 220, 255}, -i * 60, NE) end; p(0, 0, 5, 5, {120, 84, 170}, 45, nil, 0.1)
        elseif t == 6 then for i = 0, 3 do p((i % 2 * 2 - 1) * 7.5 + R.i(-1, 1), (floor(i / 2) * 2 - 1) * 7.5 + R.i(-1, 1), 12, 11.6, ton({104, 106, 118}, 0.8 + R.f() * 0.4), R.i(-9, 9), SB, 0.05 + i * 0.03) end; p(0, 0, 3, 3, M.nx, 45, NE, 0.2)
        elseif t == 7 then local k = {{40, 170, 190}, {240, 230, 200}, {30, 110, 170}, {250, 150, 120}}; for i = 0, 7 do local a = rad(i * 45); p(cos(a) * 8, sin(a) * 8, 4, 4, k[i % 4 + 1], 45 + i * 45, nil, 0.1) end; p(0, 0, 5, 5, {60, 245, 220}, 45, NE, 0.1)
        else for i = -2, 2 do p(i * 5.4, 0, 0.8, C - 6, {130, 134, 146}, nil, "MetalBlock", 0.1) end; for _, s in ipairs({1, -1}) do p(0, s * (h - 1), C - 6, 1.8, SR_, nil, nil, 0.12); for i = -3, 3 do p(i * 4, s * (h - 1), 1.6, 1.9, SY, nil, nil, 0.16) end end end
    end
    -- ===== BIR KAT =====
    -- lv: 0 tek kat | 1 alt | 2 ust. P: ortak (oyun verisi)
    local function kat(Y, P, N, C, H, WT, FT, seed, lv, S, F0, topY)
        local R = rng(seed)
        Y.T = CFrame.new(0, F0, 0)
        local m = floor(N / 2)
        local function id(i, j) return i * N + j end
        local function ij(c) return floor(c / N), c % N end
        local function key(a, b) if a > b then a, b = b, a end return a * 10000 + b end
        local o = -N * C / 2
        local function cc(c) local i, j = ij(c); return o + (i + 0.5) * C, o + (j + 0.5) * C end
        local ODA, KAPI, IN, rl = {}, {}, {}, {}
        local function room(l, d) local t = {}; for _, c in ipairs(l) do t[c] = true; ODA[c] = true; IN[c] = t end; KAPI[d] = t; rl[#rl + 1] = {c = l, d = d, t = t}; return rl[#rl] end
        local function kare(i, j, n) local l = {}; for a = 0, n - 1 do for b = 0, n - 1 do l[#l + 1] = id(i + a, j + b) end end return l end
        if lv ~= 1 then room(kare(m - 1, m - 1, 3), id(m, m - 1)) end
        local mk = id(N - 2, N - 2)
        if lv > 0 then room(kare(N - 2, N - 2, 2), mk) end
        local PZ = {}
        for _, q in ipairs(S.odalar) do local i, j = q[1] + R.i(-1, 1), q[2] + R.i(-1, 1); local l = kare(i, j, 2); PZ[#PZ + 1] = room(l, l[R.i(1, 4)]) end
        local bas, son = lv == 2 and mk or id(0, 0), lv == 1 and mk or id(m, m)
        local function kom4(c) local i, j = ij(c); local r = {}; if i + 1 < N then r[#r + 1] = c + N end if i > 0 then r[#r + 1] = c - N end if j + 1 < N then r[#r + 1] = c + 1 end if j > 0 then r[#r + 1] = c - 1 end return r end
        local mkG = id(N - 2, N - 3)
        local function carve(q)
            local vis, op, st = {[bas] = true}, {}, {bas}
            for c in pairs(ODA) do if not KAPI[c] then vis[c] = true end end
            local nv = 1
            while #st > 0 do
                local c = st[#st]
                if KAPI[c] and c ~= bas then st[#st] = nil
                else
                    local n = {}
                    for _, k in ipairs(kom4(c)) do if not vis[k] and not (lv > 0 and c == mk and k ~= mkG) and not (lv > 0 and k == mk and c ~= mkG) then n[#n + 1] = k end end
                    if #n == 0 then st[#st] = nil
                    else local k = n[q.i(1, #n)]; op[key(c, k)] = true; vis[k] = true; nv = nv + 1; st[#st + 1] = k end
                end
            end
            for _, r in ipairs(rl) do for _, a in ipairs(r.c) do for _, k in ipairs({a + N, a + 1}) do if r.t[k] and (k ~= a + 1 or (a % N) + 1 < N) then op[key(a, k)] = true end end end end
            return op
        end
        local function yol(op)
            local pr, Q, h = {[bas] = -1}, {bas}, 1
            while Q[h] do local c = Q[h]; h = h + 1; for _, k in ipairs(kom4(c)) do if op[key(c, k)] and not pr[k] then pr[k] = c; Q[#Q + 1] = k end end end
            if not pr[son] then return nil, #Q end
            local r, c = {}, son; while c ~= -1 do table.insert(r, 1, c); c = pr[c] end
            return r, #Q
        end
        local function zon(c) local i, j = ij(c); return floor(i * S.zx / N) + S.zx * floor(j * S.zz / N) end
        local best, op, Pl
        for t = 1, S.dene or 14 do
            local q = carve(rng(seed + t * 7919)); local r, n = yol(q)
            if r and n == N * N then local sc = abs(#r - N * (lv == 0 and 4.6 or 3.6)); if not best or sc < best then best, op, Pl = sc, q, r end end
            if t % 4 == 0 then task.wait() end
        end
        if not op then return nil end
        -- ---- DEV SALON: her bolgede en cok bir tane, 2 x 2 hucre; yola yakin olan secilir
        local SAL, salL = {}, {}
        if S.tuzak and KAL then
            local yolda = {}; for i, c in ipairs(Pl) do yolda[c] = i end
            local ayk = {}; for f = 1, #S.cp do ayk[f] = floor(#Pl * S.cp[f]) end
            for z = 0, S.zx * S.zz - 1 do
                local b, bp
                for i = 0, N - 2 do for j = 0, N - 2 do
                    local l, ok, p = {id(i, j), id(i + 1, j), id(i, j + 1), id(i + 1, j + 1)}, true, R.f() * 3
                    for _, c in ipairs(l) do
                        if ODA[c] or zon(c) ~= z or c == bas or c == son or i + j < 3 then ok = false break end
                        for _, k in ipairs(kom4(c)) do if ODA[k] or SAL[k] or k == bas then ok = false end end
                        if yolda[c] then p = p + 1.4; for _, a in ipairs(ayk) do if abs(a - yolda[c]) < 5 then p = p - 6 end end end
                    end
                    if ok and (not bp or p > bp) then b, bp = l, p end
                end end
                if b and #salL < (S.salon or 9) then for _, c in ipairs(b) do SAL[c] = true end; op[key(b[1], b[2])] = true; op[key(b[1], b[3])] = true; op[key(b[2], b[4])] = true; op[key(b[3], b[4])] = true; salL[#salL + 1] = {l = b, z = z} end
            end
            Pl = yol(op)
        end
        -- ---- IKINCI YOL: giristen hicbir hedefe (bulmaca odalari, orta oda, merdiven) tek hucreye mahkum yol kalmaz
        do
            local q2, muaf, ek = rng(seed + 4242), {[bas] = true}, 0
            local function gez(x) local d, Q, h = {[bas] = 0}, {bas}, 1; if x == bas then return d end while Q[h] do local c = Q[h]; h = h + 1; for _, k in ipairs(kom4(c)) do if k ~= x and not d[k] and op[key(c, k)] then d[k] = d[c] + 1; Q[#Q + 1] = k end end end return d end
            local hd = {}; for d in pairs(KAPI) do if d ~= bas then hd[#hd + 1] = d end end; if not ODA[son] then hd[#hd + 1] = son end; table.sort(hd)
            for _, t in ipairs(hd) do muaf[t] = true; for _, k in ipairs(kom4(t)) do if op[key(t, k)] and not ODA[k] then muaf[k] = true end end end
            for _, t in ipairs(hd) do
                for _ = 1, 60 do
                    local D0 = gez(); local yl, c = {}, t; while c ~= bas and c do yl[#yl + 1] = c; local n; for _, k in ipairs(kom4(c)) do if D0[k] == D0[c] - 1 and op[key(c, k)] then n = k end end c = n end
                    local bul
                    for i = #yl, 1, -1 do local x = yl[i]
                        if not muaf[x] and not ODA[x] then local A_ = gez(x)
                            if not A_[t] then
                                local xi, xj = ij(x); local b, bp
                                for a in pairs(A_) do if not ODA[a] then local ai, aj = ij(a); local uz = abs(ai - xi) + abs(aj - xj)
                                    if uz <= 9 then for _, k in ipairs(kom4(a)) do if k ~= x and not A_[k] and not ODA[k] and not op[key(a, k)] and D0[k] then local kes = abs(D0[k] - D0[a]); local pu = (kes > 14 and -kes or kes * 0.5) - uz * 0.6 + ((a * 7 + k * 13 + seed) % 97) / 97; if not bp or pu > bp then b, bp = {a, k}, pu end end end end end end
                                if b then op[key(b[1], b[2])] = true; ek = ek + 1; bul = true break else muaf[x] = true end
                            end
                        end
                    end
                    if not bul then break end
                    if ek % 6 == 0 then task.wait() end
                end
            end
            P.ekYol = (P.ekYol or 0) + ek; Pl = yol(op)
        end
        local onP = {}; for i, c in ipairs(Pl) do onP[c] = i end
        local kc = {}; for c = 0, N * N - 1 do local r = {}; for _, k in ipairs(kom4(c)) do if op[key(c, k)] then r[#r + 1] = k end end; kc[c] = r end
        local used, shaft, delik = {}, {}, {}
        for c in pairs(ODA) do used[c] = true; delik[c] = true; for _, k in ipairs(kom4(c)) do used[k] = true end end
        used[id(0, 0)] = true; used[bas] = true; for c in pairs(SAL) do used[c] = true end
        if lv == 0 or lv == 1 then for _, k in ipairs(kom4(bas)) do used[k] = true end end
        if lv ~= 2 then for c in pairs(P.shaftAlt or {}) do shaft[c] = true end end
        -- orta oda / merdiven odasi tabani normal zemin
        for _, r in ipairs(rl) do local z = true; for _, q in ipairs(PZ) do if q == r then z = false end end; if z then for _, c in ipairs(r.c) do delik[c] = (lv == 2 and r.d == mk) or nil end end end
        local all = {}; for c = 0, N * N - 1 do all[#all + 1] = c end; all = R.mix(all)
        local function duz(c) local k = kc[c]; return #k == 2 and abs(k[1] - k[2]) == 2 * abs(k[1] - c) end
        local function ekX(c) return abs(kc[c][1] - c) == N end   -- koridor x boyunca mi
        local function don(c) return ekX(c) and I0 or RY(90) end
        local function uzak(c, l, q) local i, j = ij(c); for _, e in ipairs(l) do local a, b = ij(e); if abs(a - i) + abs(b - j) < q then return false end end return true end
        -- DENGELI DAGILIM: harita bolgelere ayrilir, her tuzak en bos bolgeye; iki tuzak arasinda en az 2 bos hucre
        local yakin, rsay, tsay, g = {}, {}, {}, S.bolge
        local function rg(c) local i, j = ij(c); return floor(i / N * g) * g + floor(j / N * g) end
        local function isaret(c) local i, j = ij(c); for a = -2, 2 do for b = -2, 2 do if abs(a) + abs(b) <= 2 and i + a >= 0 and i + a < N and j + b >= 0 and j + b < N then yakin[id(i + a, j + b)] = true end end end end
        local function al(nm, cl, orta)
            for _, c in ipairs(cl) do used[c] = true; isaret(c) end
            local r = rg(orta or cl[1]); rsay[r] = (rsay[r] or 0) + 1; tsay[nm] = tsay[nm] or {}; table.insert(tsay[nm], orta or cl[1]); P.top_ = (P.top_ or 0) + 1
        end
        local function puan(nm, c) local p = (rsay[rg(c)] or 0) + R.f() * 0.6; for _, e in ipairs(tsay[nm] or {}) do local i, j = ij(c); local a, b = ij(e); if abs(a - i) + abs(b - j) < N * 0.4 then p = p + 2 end end return p - (onP[c] and 0.35 or 0) end
        local KPH = {}
        local function KP_ok(x) local g_, Q, h = {[bas] = true}, {bas}, 1
            while Q[h] do local c = Q[h]; h = h + 1; for _, k in ipairs(kc[c]) do if k ~= x and not KPH[k] and not g_[k] then g_[k] = true; Q[#Q + 1] = k end end end
            if not g_[son] then return false end; for d in pairs(KAPI) do if not g_[d] then return false end end return true end
        local function tek(nm, f, dip)   -- tek hucrelik tuzak
            local b, bp
            for _, c in ipairs(all) do if not used[c] and not yakin[c] and not shaft[c] and (not f or f(c)) then local p = puan(nm, c); if not bp or p < bp then b, bp = c, p end end end
            if b and dip then   -- cukur: hicbir hedefin son yolunu kapatamaz
                for _ = 1, 14 do if not b or KP_ok(b) then break end; used[b] = true; b, bp = nil, nil
                    for _, c in ipairs(all) do if not used[c] and not yakin[c] and not shaft[c] and (not f or f(c)) then local p = puan(nm, c); if not bp or p < bp then b, bp = c, p end end end end
                if b and not KP_ok(b) then b = nil end; if b then KPH[b] = true end
            end
            if b then al(nm, {b}); if dip then shaft[b] = true; delik[b] = true end end
            return b
        end
        local function kosu(nm, L, dip)   -- duz acik koridor parcasi
            local b, bp
            for _, c in ipairs(all) do local i, j = ij(c)
                for _, d in ipairs({{1, 0}, {0, 1}}) do
                    local q, ok = {}, true
                    for t = 0, L - 1 do local a, e = i + d[1] * t, j + d[2] * t; local k = a < N and e < N and id(a, e); if not k or used[k] or yakin[k] or shaft[k] or (t > 0 and not op[key(q[t], k)]) then ok = false break end q[t + 1] = k end
                    if ok then local p = puan(nm, q[2]); if not bp or p < bp then b, bp = {q = q, x = d[1] == 1}, p end end
                end
            end
            if b then al(nm, b.q, b.q[2]); if dip then for _, c in ipairs(b.q) do shaft[c] = true; delik[c] = true end end end
            return b
        end
        local function T(c, r) local x, z = cc(c); Y.T = CFrame.new(x, F0, z) * (r or I0) end
        local function ren(z) return TM[S.tm[z + 1]].dv end
        local function zc(c) return TM[S.tm[zon(c) + 1]].zm[1] end
        local function zmal(c) return KAL and TM[S.tm[zon(c) + 1]].zm[2] or nil end
        local function Z(a, h, b) return {0, 3.6, 0, a, h or 8, b or a} end
        local function yr(k) local h = {}; for i, q in ipairs(k) do h[i] = {q[1], q[2] or 0, q[3] or 0, q[4] or 0, q[5] or 0} end return h end
        -- ---- kayit noktalari: yolda, duz koridorda, sirayla
        local tz = S.tuzak
        P.cp = P.cp or {}; local bosluk = {bas, son}
        for _, f in ipairs(S.cp) do
            local at, b = floor(#Pl * f), nil
            for d = 0, #Pl do for _, s in ipairs({1, -1}) do local c = Pl[at + d * s]; if not b and c and not used[c] and duz(c) and not shaft[c] then b = c end end if b then break end end
            if b then
                used[b] = true; T(b, don(b))   -- koridor yerel x boyunca, duvar z tarafinda
                for _, s in ipairs({1, -1}) do Y.add(s * 5, 0.08, 0, 0.7, 0.14, 10.6, YESIL, nil, {n = NE}); Y.add(0, 0.08, s * 5, 9.4, 0.14, 0.7, YESIL, nil, {n = NE}) end
                shaft[b] = true; bosluk[#bosluk + 1] = b; P.cp[#P.cp + 1] = {F = Y.T, y = F0}
            end
        end
        local ipC = {}
        for n, r in ipairs(PZ) do if P.sec[#P.odalar + n] == "sifre" then for _, c in ipairs(all) do if #ipC < 3 and not used[c] and #kc[c] == 1 and not onP[c] and uzak(c, ipC, floor(N / 5)) then ipC[#ipC + 1] = c; used[c] = true end end end end
        for _, c in ipairs(bosluk) do isaret(c) end
        -- ---- canavar yuvalari once: birbirinden uzak
        local canL = {}
        for i = 1, tz and S.canavar or 0 do
            local b, ad_ = nil, {}
            for _, c in ipairs(all) do if zon(c) == S.czon[i] and not used[c] and not yakin[c] and #kc[c] >= 2 then local i0, j0 = ij(c); local d = i0 + j0 < N * 0.35 and lv ~= 2 and 0 or 99; for _, e in ipairs(canL) do local a, q = ij(e); d = min(d, abs(a - i0) + abs(q - j0)) end; d = d + R.f() - (onP[c] and 7 or 0); ad_[#ad_ + 1] = {c, d} end end
            table.sort(ad_, function(x, y) if x[2] ~= y[2] then return x[2] > y[2] end return x[1] < y[1] end)
            for _, e in ipairs(ad_) do
                local kp = {[e[1]] = true}; for _, x in ipairs(canL) do kp[x] = true end; local g_, Q, h = {[bas] = true}, {bas}, 1
                while Q[h] do local c = Q[h]; h = h + 1; for _, k in ipairs(kc[c]) do if not kp[k] and not g_[k] then g_[k] = true; Q[#Q + 1] = k end end end
                local ok = g_[son] ~= nil; for d in pairs(KAPI) do if not g_[d] then ok = false end end
                if ok then b = e[1] break end
            end
            if b then KPH[b] = true; canL[#canL + 1] = b; used[b] = true; shaft[b] = true; isaret(b) end
        end
        -- ---- tuzaklar: once uzun olanlar, sonra her turden birer birer (tur sirasi her kurulumda karisik)
        local LS = setmetatable({}, {__index = function(t, k) local v = {}; rawset(t, k, v); return v end})
        local dal3, dal2 = function(c) return #kc[c] >= 3 end, function(c) return #kc[c] >= 2 end
        local cikmaz = function(c) return #kc[c] == 1 and not onP[c] end
        local TT = {dipA = {nil, true}, dipB = {nil, true}, dipC = {nil, true}, dipD = {nil, true}, dikenli = {nil, true}, sahtecp = {duz, true}, karo = {nil, true}, tahter = {duz, true}, hafiza = {duz, true}, bomba = {nil, true}, asansor = {cikmaz, true}, kucul = {dal2, true}, isikli = {duz, true},
            diken = {}, tavan = {}, dar = {duz}, firlat = {}, el = {duz}, cekic = {duz}, kiyma = {duz}, saat = {}, donen = {dal3}, doner = {dal2}, cikis = {cikmaz}, lav = {cikmaz}, portal = {cikmaz}, izgara = {duz}, agiz = {duz}, yilan = {duz}, sahtekure = {cikmaz}, degisen = {dal3},
            kapanan = {function(c) return duz(c) and not shaft[kc[c][1]] and not shaft[kc[c][2]] end}}
        local TK = {neon = 4, kovala = 4, balta = 3, coken = 3, testere = 3}
        local kacis, kd, KDK, sh, kisa = {}, {}, {}, {}, {}
        if tz then
            local uz = R.mix({"neon", "kovala", "balta", "coken", "testere", "kacis"}); local say, bas0 = 0, P.top_ or 0
            for t = 1, S.uzun do
                local nm = uz[(t - 1) % #uz + 1]
                if nm == "kacis" then   -- yer altinda 6 hucre duz kosu yolu (sadece alt / tek kat)
                    for _, c in ipairs(lv ~= 2 and #kacis < 2 and all or {}) do
                        local i, j = ij(c); local bul
                        for _, d in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
                            local l, ok = {}, true
                            for k0 = 0, 5 do local a, b = i + d[1] * k0, j + d[2] * k0; local k = a >= 0 and b >= 0 and a < N and b < N and id(a, b); if not k or shaft[k] or ODA[k] or ((k0 == 0 or k0 == 5) and (used[k] or yakin[k])) then ok = false break end l[#l + 1] = k end
                            if ok then for _, k in ipairs(l) do shaft[k] = true end; delik[l[1]] = true; delik[l[6]] = true; al("kacis", {l[1]}); used[l[6]] = true; isaret(l[6]); kacis[#kacis + 1] = {l = l, d = d}; bul = true break end
                        end
                        if bul then break end
                    end
                else local e = kosu(nm, TK[nm], nm == "coken"); if e then table.insert(LS[nm], e) end end
            end
            do   -- kisayollar
                local d0, Q, h = {[bas] = 0}, {bas}, 1
                while Q[h] do local c = Q[h]; h = h + 1; for _, k in ipairs(kc[c]) do if not d0[k] then d0[k] = d0[c] + 1; Q[#Q + 1] = k end end end
                for _ = 1, #PZ do
                    local b, bp
                    for _, c in ipairs(all) do local i, j = ij(c)
                        for _, k in ipairs({i + 1 < N and c + N or c, j + 1 < N and c + 1 or c}) do if k ~= c and not used[c] and not used[k] and not yakin[c] and not yakin[k] and not shaft[c] and not shaft[k] and not op[key(c, k)] then local p = abs((d0[c] or 0) - (d0[k] or 0)); if not bp or p > bp then b, bp = {c, k}, p end end end
                    end
                    if b then P.kisL = P.kisL or {}; kisa[#kisa + 1] = b; KDK[key(b[1], b[2])] = true; al("kisayol", {b[1], b[2]}) end
                end
            end
            for _, c in ipairs(R.mix(all)) do   -- kayan duvarlar: iki hucre arasi
                if #kd >= S.kayan then break end
                local i, j = ij(c)
                for _, k in ipairs({i + 1 < N and c + N or c, j + 1 < N and c + 1 or c}) do if k ~= c and not used[c] and not used[k] and not yakin[c] and not yakin[k] and not shaft[c] and not shaft[k] and not op[key(c, k)] and (rsay[rg(c)] or 0) < 2 then al("kayan", {c, k}); kd[#kd + 1] = {c, k}; KDK[key(c, k)] = true break end end
            end
            local adl = {}; for nm in pairs(TT) do adl[#adl + 1] = nm end; table.sort(adl)
            for tu = 1, S.ayni do
                for _, nm in ipairs(R.mix(adl)) do
                    local f = TT[nm]
                    if (P.top_ or 0) - bas0 < S.tuzakN and not (nm == "portal" and (tu > 1 or lv == 2)) and not (f[2] and (P.cukN or 0) >= 14) and not (nm == "dipA" and lv == 2) then
                        local c = tek(nm, f[1], f[2]); if c then table.insert(LS[nm], c); if f[2] then P.cukN = (P.cukN or 0) + 1 end end
                    end
                end
            end
            local KPL, kp = {}, KPH
            local function acikMi(a, b) local y = key(a, b); local g_, Q, h = {[bas] = true}, {bas}, 1
                while Q[h] do local c = Q[h]; h = h + 1; for _, k in ipairs(kc[c]) do if not kp[k] and not g_[k] and key(c, k) ~= y and not KPL[key(c, k)] then g_[k] = true; Q[#Q + 1] = k end end end
                if not g_[son] or not g_[a] or not g_[b] then return false end; for d in pairs(KAPI) do if not g_[d] then return false end end return true end   -- iki yani da acik kalir
            for _, c in ipairs(all) do
                if #sh >= S.sahte then break end
                for _, k in ipairs(kc[c]) do if not used[c] and not used[k] and not (onP[c] and onP[k]) and ((#sh + 1) % 4 ~= 0 or acikMi(c, k)) then used[c] = true; used[k] = true; sh[#sh + 1] = {c, k}; if #sh % 4 == 0 then KPL[key(c, k)] = true end break end end
            end
        end
        local function sec(n) local r = {}; for _, c in ipairs(all) do if #r >= n then break end if not used[c] and not shaft[c] then local ok = true; for _, k in ipairs(kom4(c)) do if delik[k] then ok = false end end; if ok then r[#r + 1] = c; used[c] = true end end end return r end
        local sus = tz and sec(S.sus) or {}   -- tuzak gibi duran ama bos hucreler
        local susT = tz and sec(S.sust) or {}
        for _, c in ipairs(sus) do delik[c] = true end
        -- ---- zemin: bos hucreler birlesik plakalar
        Y.T = CFrame.new(0, F0, 0)
        local mx, free = max(1, floor(125 / C)), {}
        for c = 0, N * N - 1 do if not delik[c] then free[c] = true end end
        for c = 0, N * N - 1 do if free[c] then
            local i, j = ij(c); local w, h = 1, 1
            while w < mx and i + w < N and free[id(i + w, j)] and zon(id(i + w, j)) == zon(c) do w = w + 1 end
            while h < mx and j + h < N do local ok = true; for a = 0, w - 1 do local k = id(i + a, j + h); if not free[k] or zon(k) ~= zon(c) then ok = false break end end if not ok then break end h = h + 1 end
            for a = 0, w - 1 do for b = 0, h - 1 do free[id(i + a, j + b)] = nil end end
            Y.add(o + (i + w / 2) * C, -FT / 2, o + (j + h / 2) * C, w * C, FT, h * C, zc(c), nil, {n = zmal(c)})
            Y.add(o + (i + w / 2) * C, -FT - 0.3, o + (j + h / 2) * C, w * C, 0.4, h * C, zc(c), nil, {n = zmal(c) == "PlasticBlock" and "TitaniumBlock" or "PlasticBlock"})
        end end
        for _, c in ipairs(sus) do T(c); Y.add(0, -FT / 2 - 0.1, 0, C - 0.2, FT, C - 0.2, zc(c)) end
        -- ---- bolge desenleri
        if KAL then
            local hk = {}; for _, c in ipairs(all) do if not delik[c] and not ODA[c] and not SAL[c] and not shaft[c] then hk[#hk + 1] = c end end
            local n = 0; for _, c in ipairs(hk) do if n >= (S.desen or 90) then break end; n = n + 1; T(c, RY(R.i(0, 3) * 90)); Y.S = 1; desen(Y, S.tm[zon(c) + 1], C, R) end
            Y.S = 1; for c = 0, N * N - 1 do for _, k in ipairs({c + N, (c % N) + 1 < N and c + 1 or -1}) do if k >= 0 and k < N * N and op[key(c, k)] and zon(c) ~= zon(k) and not delik[c] and not delik[k] and not ODA[c] and not ODA[k] then
                local x, z = cc(c); local u, v = cc(k); Y.T = CFrame.new((x + u) / 2, F0, (z + v) / 2) * (abs(c - k) == 1 and I0 or RY(90)); for q, e in ipairs({c, k}) do local w = (q == 1) == (abs(c - k) == 1) and -1 or 1; if abs(c - k) ~= 1 then w = -w end; Y.add(0, 0.07, w * 1.5, C - 3, 0.14, 1.8, TM[S.tm[zon(e) + 1]].nx, nil, {n = NE}) end; Y.add(0, 0.05, 0, C - 3, 0.12, 1, KY) end end end
        end
        -- ---- duvarlar
        Y.T = CFrame.new(0, F0, 0)
        local acik = lv ~= 2 and key(0, 0) or nil; local HRT = {}
        for hz = 0, 1 do for b = 0, N do
            local s, zs
            for i = 0, N do
                local w, zq = false, i < N and zon(hz == 1 and id(i, min(b, N - 1)) or id(min(b, N - 1), i)) or nil
                if i < N then
                    if b == 0 or b == N then w = not (hz == 1 and b == 0 and i == 0 and lv ~= 2)
                    else local x, y = hz == 1 and id(i, b - 1) or id(b - 1, i), hz == 1 and id(i, b) or id(b, i); w = not op[key(x, y)] and not KDK[key(x, y)] end
                end
                if s and (not w or i - s >= mx or zq ~= zs) then
                    local L = (i - s) * C + WT; local z = zon(hz == 1 and id(s, min(b, N - 1)) or id(min(b, N - 1), s))
                    HRT[#HRT + 1] = {hz, b, s, i}
                    if hz == 1 then Y.add(o + (s + i) / 2 * C, H / 2, o + b * C, L, H, WT, ren(z)[1]) else Y.add(o + b * C, H / 2, o + (s + i) / 2 * C, WT, H, L, ren(z)[2]) end
                    if KAL then local al = TM[S.tm[z + 1]].alt; local px, pz = hz == 1 and o + (s + i) / 2 * C or o + b * C, hz == 1 and o + b * C or o + (s + i) / 2 * C
                        if hz == 1 then Y.add(px, 2.2, pz, L + 0.9, 4.4, WT + 1.1, al[1], nil, {n = al[2]}) else Y.add(px, 2.2, pz, WT + 1.1, 4.4, L + 0.9, al[1], nil, {n = al[2]}) end end
                    s = nil
                end
                if w and not s then s = i; zs = zq end
            end
        end end
        do
            local h0, hd = lv == 2 and mkG or id(0, 0), nil
            local i, j = ij(h0); for _, e in ipairs({{-1, 0, 90}, {1, 0, -90}, {0, 1, 180}, {0, -1, 0}}) do local a, b = i + e[1], j + e[2]; local dis = a < 0 or b < 0 or a >= N or b >= N; local kap = dis and not (lv ~= 2 and h0 == 0 and e[2] == -1) or not dis and not op[key(h0, id(a, b))] and not KDK[key(h0, id(a, b))]; if kap and not hd then hd = e end end
            if hd and not ODA[h0] then
                T(h0, RY(hd[3])); Y.S = 1; local g = 24 / N; local yy, zz = 18, -C / 2 + WT / 2 + 0.5; local T1 = Y.T   -- yerel z: duvardan odaya
                Y.add(0, yy, zz, 28.6, 28.6, 0.6, {16, 18, 28}); for _, u in ipairs({1, -1}) do Y.add(u * 14.4, yy, zz + 0.2, 1, 29.8, 1.2, SR_); Y.add(0, yy + u * 14.4, zz + 0.2, 29.8, 1, 1.2, SR_) end; Y.add(0, yy + 16.8, zz + 0.2, 4, 4, 0.8, YESIL, RZ(45), {n = NE})
                -- harita duzlemi: labirentin x'i saga, z'si yukari
                local ayna = -1; local function pn(x, z) return ayna * (x - N / 2) * g, yy + (z - N / 2) * g end
                for _, e in ipairs(HRT) do local L = (e[4] - e[3]) * g; local m = (e[3] + e[4]) / 2; if e[1] == 1 then local x, y = pn(m, e[2]); Y.add(x, y, zz + 0.45, L + 0.2, 0.2, 0.3, {150, 170, 210}) else local x, y = pn(e[2], m); Y.add(x, y, zz + 0.45, 0.2, L + 0.2, 0.3, {150, 170, 210}) end end
                for n, r in ipairs(PZ) do local a, b = ij(r.c[1]); local x, y = pn(a + 1, b + 1); Y.add(x, y, zz + 0.5, g * 1.5, g * 1.5, 0.3, ({{255, 60, 160}, {40, 230, 255}, {255, 225, 60}})[#P.odalar + n], nil, {n = NE}) end
                if lv ~= 1 then local a, b = ij(son); local x, y = pn(a + 0.5, b + 0.5); Y.add(x, y, zz + 0.5, g * 1.6, g * 1.6, 0.3, {255, 170, 30}, RZ(45), {n = NE}) end
                if lv > 0 then local x, y = pn(N - 1, N - 1); Y.add(x, y, zz + 0.5, g * 1.6, g * 1.6, 0.3, {120, 120, 255}, RZ(45), {n = NE}) end
                local ks = {}; for q = 1, 4 do local k = Y.har(0, yy, zz - 1.4, {u = 1, r = 160}); ks[q] = k; Y.add(0, yy, zz - 1.4, 1, 1, 0.5, q == 1 and YESIL or {255, 90, 60}, RZ(45), {k = k, n = NE}); Y.add(0, yy, zz - 1.4, 0.5, 0.5, 0.7, BEYAZ, nil, {k = k, n = NE}) end
                P.hrt = P.hrt or {}; P.hrt[#P.hrt + 1] = {k = ks, F0 = F0, o = o, C = C, N = N, g = g, a = ayna}
            end
        end
        local function ara(a, b) local x, z = cc(a); local u, v = cc(b); local yx = abs(a - b) == 1; Y.T = CFrame.new((x + u) / 2, F0, (z + v) / 2) * (yx and I0 or RY(90)); return ren(zon(a))[yx and 1 or 2] end   -- yerel x: duvar boyunca
        for i, e in ipairs(sh) do local c = ara(e[1], e[2]); Y.add(0, H / 2, 0, C - WT - 0.1, H, WT, c, nil, i % 4 == 0 and {tr = 1} or {cc = 0}) end
        for i, e in ipairs(kd) do
            local c = ara(e[1], e[2]); local f = i * 0.9 % 6
            local k = Y.har(0, 12, 0, {k = yr({{0}, {4 + f}, {5.2 + f, 0, -H - 0.4}, {9 + f, 0, -H - 0.4}, {10.2 + f}, {17}}), lp = 1, r = 90})
            Y.add(0, H / 2 + 0.2, 0, C - WT - 0.3, H, WT + 0.1, c, nil, {k = k})
        end
        for i, e in ipairs(kisa) do   -- cozulen bulmaca bu duvari indirir: iki yani renkli neon cerceve
            local c = ara(e[1], e[2]); local kr = ({{255, 60, 160}, {40, 230, 255}, {255, 225, 60}})[(P.kisN or 0) % 3 + 1]
            local k = Y.har(0, 0, 0, {u = 1}); Y.add(0, H / 2 - 0.2, 0, C - WT - 0.6, H - 0.6, WT, ton(c, 1.2), nil, {k = k})
            for _, s in ipairs({1, -1}) do Y.add(s * 8, 11, 0, 1, 20, WT + 0.8, kr, nil, {k = k, n = NE}); Y.add(0, 11 + s * 9.5, 0, 15, 1, WT + 0.8, kr, nil, {k = k, n = NE}); Y.add(s * 2.2, 11, 0, 7, 1.4, WT + 0.8, kr, RZ(s * -40), {k = k, n = NE}) end
            P.kisN = (P.kisN or 0) + 1; P.kis = P.kis or {}; P.kis[P.kisN] = k
        end
        -- ---- TAVAN: bolge rengi, buyuk levhalar. Dev salonun ve merdiven odasinin ustu ayri
        if P.tavan then
            Y.T = CFrame.new(0, F0, 0); local fr = {}
            for c = 0, N * N - 1 do fr[c] = not SAL[c] or nil end
            if lv == 1 then for _, r in ipairs(rl) do if r.d == mk then for _, c in ipairs(r.c) do fr[c] = nil end end end end
            for c = 0, N * N - 1 do if fr[c] then
                local i, j = ij(c); local w, h = 1, 1
                while w < mx and i + w < N and fr[id(i + w, j)] and zon(id(i + w, j)) == zon(c) do w = w + 1 end
                while h < mx and j + h < N do local ok = true; for a = 0, w - 1 do local k = id(i + a, j + h); if not fr[k] or zon(k) ~= zon(c) then ok = false break end end if not ok then break end h = h + 1 end
                for a = 0, w - 1 do for b = 0, h - 1 do fr[id(i + a, j + b)] = nil end end
                local tv = TM[S.tm[zon(c) + 1]].tv; Y.add(o + (i + w / 2) * C, H + 0.5, o + (j + h / 2) * C, w * C, 1, h * C, tv[1], nil, {n = KAL and tv[2] or nil}); P.tvL = P.tvL or {}; P.tvL[#P.tvL + 1] = #Y.b
            end end
        end
        for _, e in ipairs(salL) do
            local x, z = cc(e.l[1]); local t = S.tm[e.z + 1]; local H2 = lv > 0 and H or H + 18
            Y.T = CFrame.new(x + C / 2, F0, z + C / 2); if P.tavan and H2 > H then local tv = TM[t].tv; Y.add(0, H2 + 0.5, 0, 2 * C + 2, 1, 2 * C + 2, tv[1], nil, {n = tv[2]}); P.tvL[#P.tvL + 1] = #Y.b; for _, s in ipairs({1, -1}) do Y.add(s * C, (H + H2) / 2, 0, 1, H2 - H, 2 * C + 1, ren(e.z)[1]); Y.add(0, (H + H2) / 2, s * C, 2 * C - 1, H2 - H, 1, ren(e.z)[2]) end end
            Y.T = Y.T * RY(R.i(0, 3) * 90); salon(Y, t, C - WT / 2, H2, R, P); P.salN = (P.salN or 0) + 1; P.salY = P.salY or {}; P.salY[P.salN] = {Y.T.Position.X, F0, Y.T.Position.Z, t}
        end
        -- ===== TUZAKLAR kendi olcusuyle (25'lik hucre) yazilir, SC kati kurulur =====
        local Cr, Hr, WTr, SC, topR = C, H, WT, C / 25, topY
        Y.S = SC
        do
        local C, H, WT, topY = 25, Hr / SC, WTr / SC, topR / SC
        local kirmizi = nil
        -- ---- cukurlar. kapak: hucrenin zemini, ayni renk
        local LT, AZG = 0.35, 0.45   -- AZG: basinca zemin bu kadar sonra acilir
        local function kanat(c, r, dur, g)   -- tek kanat: butun zemin menteseden asagi acilir
            T(c, r)
            local k = Y.har(-(C / 2 - 0.7), -0.3, 0, {a = {0, 0, 1}, k = yr({{0}, {0.2 + (g or 0)}, {0.75 + (g or 0), 0, 0, 0, -36}, {0.75 + dur + (g or 0), 0, 0, 0, -36}, {1.5 + dur + (g or 0)}}), z = Z(C - 12), q = 0.8, r = 90, hs = 3})
            Y.add(0, -0.1 - LT / 2, 0, C - 0.2, LT, C - 0.2, zc(c), nil, {k = k})
            return k
        end
        -- huni + dipte yatik portal: dusen portala kayar
        local function huni(c, y0, ust)   -- ust: Azrail daha dusmeden, tuzaga basinca gelir
            local S0, C = Y.S, Cr; Y.S = 1; y0 = y0 * S0
            T(c); local hw = C / 2 - 0.4; local a = -y0 - 0.5
            Y.add(0, y0 - 0.5, 0, C - 0.2, 1, C - 0.2, {40, 36, 48}); Y.add(0, y0 + 0.1, 0, 7, 0.3, 7, {150, 60, 255}, RY(45), {n = NE})
            for _, u in ipairs({1, -1}) do Y.add(u * hw, y0 + a / 2, 0, 0.4, a, C - 0.2, {34, 30, 42}); Y.add(0, y0 + a / 2, u * hw, C - 1, a, 0.4, {34, 30, 42}) end
            P.cuk[#P.cuk + 1] = {y = F0 + y0, m = Y.T.Position, h = C / 2, ust = ust}
            Y.S = S0
        end
        local hB = -(C / 2 + 3); local hA = hB   -- butun cukurlar sig
        for _, c in ipairs(LS.dipA) do kanat(c, RY(R.i(0, 3) * 90), 3, AZG); huni(c, hA, true) end
        for _, c in ipairs(LS.dipB) do   -- ortadan ikiye
            T(c, RY(R.i(0, 1) * 90))
            for _, s in ipairs({1, -1}) do local k = Y.har(s * (C / 2 - 0.7), -0.3, 0, {a = {0, 0, 1}, k = yr({{0}, {0.2 + AZG}, {0.75 + AZG, 0, 0, 0, s * 86}, {3.75 + AZG, 0, 0, 0, s * 86}, {4.5 + AZG}}), z = Z(C - 12), q = 1, r = 90, hs = 3}); Y.add(s * (C / 4 - 0.02), -0.1 - LT / 2, 0, C / 2 - 0.16, LT, C - 0.2, zc(c), nil, {k = k}) end
            huni(c, hB, true)
        end
        for _, c in ipairs(LS.dipC) do   -- yana kayan
            T(c, RY(R.i(0, 1) * 90))
            for _, s in ipairs({1, -1}) do local d = s * (C / 2 + 0.2); local k = Y.har(0, 0, 0, {k = yr({{0}, {0.16 + AZG}, {0.34 + AZG, 0, -0.9}, {0.95 + AZG, d, -0.9}, {3.95 + AZG, d, -0.9}, {4.45 + AZG, 0, -0.9}, {4.65 + AZG}}), z = Z(C - 12), q = 1, r = 90, hs = 4}); Y.add(s * (C / 4 - 0.02), -0.1 - LT / 2, 0, C / 2 - 0.16, LT, C - 0.2, zc(c), nil, {k = k}) end
            huni(c, hB, true)
        end
        local function dokul(c, t0, ara)   -- 4 parca, sirayla dokulur
            T(c); local o4 = R.mix({{-1, -1}, {1, -1}, {-1, 1}, {1, 1}}); local w = C / 2
            for i, q in ipairs(o4) do local a = t0 + (i - 1) * ara; local k = Y.har(q[1] * w / 2, -0.3, q[2] * w / 2, {a = {q[2], 0, -q[1]}, k = yr({{0}, {a}, {a + 1.1, q[1] * 2, hB + 9.6, q[2] * 2, 70}, {a + 1.18, q[1] * 2.4, hB + 9.6, q[2] * 2.4, 86}, {t0 + 4.9, q[1] * 2.4, hB + 9.6, q[2] * 2.4, 86}, {t0 + 5.7}}), z = Z(C - 12), q = 1, r = 90}); Y.add(q[1] * w / 2, -0.1 - LT / 2, q[2] * w / 2, w - 0.16, LT, w - 0.16, zc(c), nil, {k = k}) end
        end
        for _, c in ipairs(LS.dipD) do dokul(c, 0.15 + AZG, 0.22); huni(c, hB, true) end
        for _, c in ipairs(LS.sahtecp) do
            local k = kanat(c, don(c), 3, AZG); huni(c, hA, true); T(c, don(c))
            for _, s in ipairs({1, -1}) do Y.add(s * 5, -0.02, 0, 0.7, 0.2, 10.6, YESIL, nil, {n = NE, k = k}); Y.add(0, -0.02, s * 5, 9.4, 0.2, 0.7, YESIL, nil, {n = NE, k = k}) end
        end
        local D0 = 15
        local PC = {58, 46, 42}
        local function kuyu(c, d, r)   -- iki kanatli kapak + kuyu duvarlari
            T(c, r)
            for _, s in ipairs({1, -1}) do
                local k = Y.har(s * (C / 2 - 1.1), -0.3, 0, {a = {0, 0, 1}, k = yr({{0}, {0.2 + AZG}, {0.75 + AZG, 0, 0, 0, s * 86}, {3.75 + AZG, 0, 0, 0, s * 86}, {4.5 + AZG}}), z = Z(C - 12), q = 1, r = 90, hs = 3})
                Y.add(s * (C / 4 - 0.02), -0.1 - LT / 2, 0, C / 2 - 0.16, LT, C - 0.2, zc(c), nil, {k = k})
            end
        end
        for n, c in ipairs(LS.dikenli) do
            kuyu(c, D0, RY(R.i(0, 1) * 90)); T(c)
            local e = C / 2 - 0.35
            for _, s in ipairs({1, -1}) do Y.add(s * e, -D0 / 2 - 0.6, 0, 0.3, D0, C - 0.4, PC); Y.add(0, -D0 / 2 - 0.6, s * e, C - 1.1, D0, 0.3, PC) end
            Y.add(0, -D0 - 0.4, 0, C - 1, 0.6, C - 1, {44, 38, 36})
            for i = 0, 11 do local a = rad(i * 30); sivri(Y, cos(a) * (C / 2 - 2.6), -D0 - 0.2, sin(a) * (C / 2 - 2.6), 4 + i % 3, 1.3) end
            P.cuk[#P.cuk + 1] = {y = F0 - D0 * SC, m = Y.T.Position, h = (C / 2 - 0.4) * SC, ust = n ~= 1 or lv == 2}
            if KAL then
                local q = C / 2 - 4.6
                kafatasi(Y, q, -D0 + 0.5, q, RY(35)); kafatasi(Y, -q, -D0 + 0.5, q * 0.8, RY(-50)); kemik(Y, -q, -D0 + 0.3, -q, 3, RY(20)); kemik(Y, q * 0.9, -D0 + 0.3, -q, 2.6, RY(-40)); kemik(Y, q, -D0 + 0.8, q - 2.6, 2.4, RY(70) * RZ(20))
                Y.add(-q + 1, -D0 + 1, q + 1.4, 6, 0.4, 1.3, {104, 72, 44}, RY(30) * RZ(12)); Y.add(q - 1.5, -D0 + 0.9, -q - 1.2, 5, 0.4, 1.2, {84, 58, 36}, RY(-15) * RZ(-10))
                for _, w in ipairs({1, -1}) do Y.add(w * (C / 2 - 0.75), -6, 0, 0.5, 1.2, C - 1.8, MT); Y.add(0, -6, w * (C / 2 - 0.75), C - 2.8, 1.2, 0.5, MT) end
            end
            if n == 1 and lv ~= 2 then   -- arkandan dikenli top duser
                local y0 = H - 8.2; local d = -(y0 + D0 - 8.6); for _, s in ipairs({1, -1}) do Y.add(s * 3, H - 0.6, 0, 1.2, 1.2, 4, KY) end
                local kt = Y.har(0, y0, 0, {a = {1, 0, 0}, k = yr({{0}, {2.2}, {2.6, 0, d * 0.16, 0, 40}, {2.95, 0, d * 0.5, 0, 90}, {3.25, 0, d, 0, 150}, {5.4, 0, d, 0, 260}, {6.6}}), z = Z(C - 12), q = 2.5, r = 90, v = {"x", 4.6, 4.6, 4.6, 0, 0, 0}})
                P.top(Y, 0, y0, 0, kt, 6.4)
            end
        end
        for _, c in ipairs(LS.karo) do   -- donen karo: zemin ters doner
            T(c, RY(R.i(0, 1) * 90)); local k = Y.har(0, -0.3, 0, {a = {1, 0, 0}, k = yr({{0}, {0.2 + AZG}, {1.1 + AZG, 0, 0, 0, 180}, {1.5 + AZG, 0, 0, 0, 180}, {2.4 + AZG, 0, 0, 0, 360}}), z = Z(C - 12), q = 0.7, r = 90}); Y.add(0, -0.1 - LT / 2, 0, C - 0.2, LT, C - 0.2, zc(c), nil, {k = k}); huni(c, hB, true)
        end
        for _, c in ipairs(LS.tahter) do   -- tahterevalli
            T(c, don(c)); local yo = R.i(0, 1) == 1 and 48 or -48; local k = Y.har(0, -0.3, 0, {a = {0, 0, 1}, k = yr({{0}, {0.25 + AZG}, {0.8 + AZG, 0, 0, 0, yo}, {2.4 + AZG, 0, 0, 0, yo}, {3.2 + AZG}}), z = Z(C - 12), q = 1, r = 90}); Y.add(0, -0.1 - LT / 2, 0, C - 0.2, LT, C - 0.2, zc(c), nil, {k = k}); huni(c, hB, true)
        end
        for _, e in ipairs(LS.coken) do for i, c in ipairs(e.q) do   -- coken yol: kostukca arkan duser
            T(c, e.x and I0 or RY(90)); local w = C / 3
            for j = -1, 1 do local k = Y.har(j * w, -0.3, 0, {a = {0, 0, 1}, k = yr({{0}, {0.5, 0, -0.3}, {0.95}, {1.9, 0, hB + 3, 0, 30}, {5.6, 0, hB + 3, 0, 30}, {6.4}}), z = {j * w, 3.6, 0, w, 8, C - 2}, q = 0.8, r = 90, hs = 4}); Y.add(j * w, -0.1 - LT / 2, 0, w - 0.12, LT, C - 0.2, zc(c), nil, {k = k}) end
            huni(c, hB)
        end end
        -- ---- kacis kosusu: duz yol, arkadan dikenli duvar, sonda asansor
        P.kac = P.kac or {}
        for _, e in ipairs(kacis) do
            local c0, d = e.l[1], e.d
            local rot = d[1] == 1 and RY(90) or d[1] == -1 and RY(-90) or d[2] == 1 and I0 or RY(180)   -- yerel +z = kosu yonu
            kanat(c0, rot, 3)
            T(c0, rot)
            local dp, L, w = 24, 5 * C, 14
            Y.add(0, -dp - 0.3, 0, C - 1, 0.6, C - 1, PC); Y.add(0, -dp - 0.3, C / 2 - 0.5 + 2 * C, w + 1, 0.6, 4 * C, PC); Y.add(0, -dp - 0.3, L, C - 1, 0.6, C - 1, PC)
            local h, y = dp - 0.6, -(dp + 0.6) / 2
            local ed = C / 2 - 0.5
            Y.add(0, y, -ed, C - 1, h, 0.4, PC); for _, s in ipairs({1, -1}) do
                Y.add(s * ed, y, 0, 0.4, h, C - 1.4, PC); Y.add(s * (ed + w / 2) / 2, y, ed, ed - w / 2, h, 0.4, PC)
                Y.add(s * (w / 2 + 0.2), y, ed + 2 * C, 0.4, h, 4 * C, PC)
                Y.add(s * ed, y, L, 0.4, h, C - 1.4, PC); Y.add(s * (ed + w / 2) / 2, y, L - ed, ed - w / 2, h, 0.4, PC)
            end
            Y.add(0, y, L + ed, C - 1, h, 0.4, PC)
            local kw = Y.har(0, -dp, -ed + 1.6, {u = 1, v = {"x", w / 2, 9, 2.6, 0, 9, 1.2}})
            Y.add(0, -dp + 9.4, -ed + 1.6, w - 0.8, 18, 1.2, {110, 40, 38}, nil, {k = kw})
            if KAL then for a = -1, 1 do for b = 0, 3 do local x, y = a * 4.2, -dp + 3 + b * 4.4; Y.add(x, y, -ed + 2.4, 2, 2, 0.6, MT, nil, {k = kw}); Y.add(x, y, -ed + 3.4, 1.1, 1.1, 1.8, AC, RZ(45), {k = kw}); Y.add(x, y, -ed + 4.7, 0.5, 0.5, 1.2, KZ, RZ(45), {k = kw}) end end for _, y in ipairs({1, 5.2, 9.6, 14, 17.8}) do Y.add(0, -dp + y, -ed + 2.3, w - 0.8, 0.7, 0.4, KY, nil, {k = kw}) end else for a = -1, 1 do for b = 0, 3 do Y.add(a * 4.2, -dp + 3 + b * 4.4, -ed + 3.7, 1.1, 1.1, 3.2, {200, 204, 214}, RZ(45), {k = kw}) end end end
            local ka = Y.har(0, -0.3, L, {u = 1}); Y.add(0, -0.1 - LT / 2, L, C - 1.8, LT, C - 1.8, zc(e.l[6]), nil, {k = ka})
            for _, s in ipairs({1, -1}) do Y.add(s * (C / 2 - 0.4), -FT / 2, L, 0.8, FT, C, zc(e.l[6])); Y.add(0, -FT / 2, L + s * (C / 2 - 0.4), C - 1.6, FT, 0.8, zc(e.l[6])) end
            P.kac[#P.kac + 1] = {F = Y.T, dp = dp, L = L, C = C, w = w, dw = kw, as = ka, S = SC}
        end
        -- ---- zeminden / duvardan cikanlar
        for _, c in ipairs(LS.diken) do
            T(c); local k = Y.har(0, 0, 0, {k = yr(KAL and {{0}, {0.12, 0, 1.6}, {0.4, 0, 1.6}, {0.52, 0, 5}, {2.2, 0, 5}, {3}} or {{0}, {0.4}, {0.52, 0, 5}, {2.2, 0, 5}, {3}}), z = Z(C - 11), q = 1.5, r = 90, v = {"x", 7, 3, 7, 0, -2.6, 0}}); Y.add(0, -5.7, 0, 16, 0.8, 16, KAL and KY or {70, 74, 84}, nil, {k = k})
            if KAL then for _, s in ipairs({1, -1}) do Y.add(s * 8.6, 0.08, 0, 0.9, 0.16, 18.1, MT); Y.add(0, 0.08, s * 8.6, 16.3, 0.16, 0.9, MT); for _, q in ipairs({1, -1}) do Y.add(s * 8.6, 0.2, q * 8.6, 0.5, 0.2, 0.5, SR_) end end for a = -1, 1 do for b = -1, 1 do Y.add(a * 6, 0.05, b * 6, 2.3, 0.1, 2.3, SY) end end end
            for a = -1, 1 do for b = -1, 1 do sivri(Y, a * 6, -5.4, b * 6, 3.2, 1.2, k) end end
        end
        for i, l in ipairs({LS.tavan, susT}) do for _, c in ipairs(l) do   -- inen tavan; susT: ayni gorunen hareketsiz tavan
            T(c); local w = C - 3; local k
            if i == 1 then k = Y.har(0, 0, 0, {k = yr({{0}, {0.08, 0, KAL and -0.35 or 0}, {0.16}, {0.24, 0, KAL and -0.35 or 0}, {0.3}, {1.1, 0, -(H - 5.4)}, {2.4, 0, -(H - 5.4)}, {4.4}}), z = Z(C - 12), q = 1.5, r = 100, v = {"x", w / 2, 1.6, w / 2, 0, H - 3.4, 0}}) end
            if KAL then
                Y.add(0, H - 1.6, 0, w, 1.6, w, {78, 76, 82}, nil, {k = k}); Y.add(0, H - 2.6, 0, w - 2.4, 0.5, w - 2.4, MT, nil, {k = k})
                Y.add(0, H - 0.5, 0, w - 1, 0.8, 2.4, KY, nil, {k = k}); Y.add(0, H - 0.5, 0, 2.4, 0.8, w - 1, KY, nil, {k = k})
                for _, q in ipairs({1, -1}) do serit(Y, 0, H - 1.6, q * w / 2, w, 1, 0.3, k); serit(Y, q * w / 2, H - 1.6, 0, w, 1, 0.3, k, RY(90)) end
                for a = -1, 1 do for b = -1, 1 do asagi(Y, a * 7, H - 2.8, b * 7, 1.7, 1.3, k) end end
            else Y.add(0, H - 1.6, 0, w, 1.6, w, {92, 84, 80}, nil, {k = k}) end
        end end
        for _, c in ipairs(LS.dar) do   -- daralan koridor: duvar gibi iki panel
            T(c, don(c)); local col = ren(zon(c))[ekX(c) and 1 or 2]; local g = C / 2 - 4
            for _, s in ipairs({1, -1}) do
                local k = Y.har(0, 0, 0, {k = yr({{0}, {0.5}, {2.8, 0, 0, -s * g}, {4.2, 0, 0, -s * g}, {5.4}}), z = {0, 3.6, 0, C - 6, 8, C - 6}, q = 1.5, r = 90, v = {"x", C / 2 - 2, 8, 1.6, 0, 7, s * (C / 2 - 0.9), 2.6, 4.3}})
                Y.add(0, H / 2 + 0.1, s * (C / 2 - WT / 2 - 0.5), C - 1.2, H, 0.7, col, nil, {k = k})
            end
        end
        for _, c in ipairs(LS.firlat) do   -- ziplatan zemin + tavanda diken
            T(c); local k = Y.har(0, 0, 0, {k = yr({{0}, {0.2}, {0.32, 0, 4}, {0.8, 0, 4}, {1.8}}), z = Z(12), q = 1.2, r = 90, v = {"z", 7, 5, 7, 0, 2, 0, 0.15, 0.7}}); Y.add(0, -1.6, 0, 13, 1.4, 13, zc(c), nil, {k = k})
            local Hr_ = H; local H = 25; for _, a in ipairs({1, -1}) do for _, b in ipairs({1, -1}) do Y.add(a * 9, (H + Hr_) / 2 + 0.5, b * 9, 0.6, Hr_ - H - 1.6, 0.6, MT) end end
            local k2 = Y.har(0, 0, 0, {k = yr({{0}, {30}}), lp = 1, r = 90, v = {"x", C / 2 - 2, 2.4, C / 2 - 2, 0, H - 3, 0}}); Y.add(0, H - 0.8, 0, C - 3, 0.8, C - 3, {92, 84, 80}, nil, {k = k2})
            if KAL then for a = -1, 1 do for b = -1, 1 do Y.add(a * 7, H - 1.4, b * 7, 2.4, 0.5, 2.4, MT, nil, {k = k2}); asagi(Y, a * 7, H - 1.2, b * 7, 3.2, 1.3, k2) end end else for a = -1, 1 do for b = -1, 1 do Y.add(a * 7, H - 2.7, b * 7, 1.2, 3.4, 1.2, {200, 204, 214}, RY(45), {k = k2}) end end end
        end
        for n, c in ipairs(LS.el) do   -- duvarin arkasindan cikan el
            T(c, don(c) * RY(n % 2 * 180)); local col = ren(zon(c))[ekX(c) and 1 or 2]; local zb = C / 2 - 5.6
            Y.add(0, H / 2, zb, C - WT, H, 0.4, col, nil, {cc = 0}); for _, s in ipairs({1, -1}) do Y.add(s * (C / 2 - WT / 2 - 0.2), H / 2, zb + 2.7, 0.4, H, 5, col) end
            local d = -(C - 14); local k = Y.har(0, 4.6, zb + 2.6, {k = yr({{0}, {0.2}, {0.42, 0, 0, d}, {1.3, 0, 0, d}, {2.4}}), z = {0, 3.6, -2, C - 12, 8, C - 8}, q = 1.2, r = 90, v = {"n", 4, 5, 2.4, 0, 0, 0, 0.15, 0.7}})
            if KAL then
                Y.add(0, 4.4, zb + 1.5, 4.6, 1.2, 1.3, KEM, nil, {k = k}); for q = 0, 3 do Y.add(-1.95 + q * 1.3, 5.6, zb + 1.5, 0.9, 2.2, 1, KEM, nil, {k = k}); Y.add(-1.95 + q * 1.3, 7.1, zb + 1.5, 1.15, 0.6, 1.2, {200, 192, 168}, nil, {k = k}); Y.add(-1.95 + q * 1.3, 8.2, zb + 1.2, 0.8, 1.9, 0.9, KEM, RX(-14), {k = k}); Y.add(-1.95 + q * 1.3, 9.6, zb + 0.6, 0.6, 1.4, 0.7, KEM, RX(-36), {k = k}); Y.add(-1.95 + q * 1.3, 10.1, zb + 0.1, 0.35, 0.8, 0.4, KY, RX(-50), {k = k}) end
                Y.add(2.9, 4.8, zb + 1.3, 1.9, 0.9, 1, KEM, RZ(35), {k = k}); Y.add(3.9, 5.9, zb + 0.9, 0.7, 1.6, 0.8, KEM, RZ(-12), {k = k})
                for _, q in ipairs({1, -1}) do Y.add(q * 0.8, 3.9, zb + 3.1, 0.8, 0.9, 3.4, KEM, nil, {k = k}) end Y.add(0, 3.9, zb + 4.2, 3, 2.2, 1.2, KY, nil, {k = k}); Y.add(0, 3.9, zb + 3.6, 3.3, 2.5, 0.35, SR_, nil, {k = k})
            else
            Y.add(0, 4.6, zb + 1.4, 5.6, 5.6, 1.4, SK, nil, {k = k}); Y.add(0, 4.6, zb + 3.2, 2.6, 2.6, 2.4, {60, 70, 120}, nil, {k = k})
            for i = 0, 3 do Y.add(-2.1 + i * 1.4, 8, zb + 1.4, 1.1, 2, 1.2, SK, nil, {k = k}) end Y.add(3, 4.2, zb + 1.4, 1.1, 2.2, 1.2, SK, RZ(-30), {k = k})
            end
        end
        for n, c in ipairs(LS.cekic) do   -- yandan vuran cekic
            T(c, don(c) * RY(n % 2 * 180)); local col = ren(zon(c))[ekX(c) and 1 or 2]
            local k = Y.har(0, 14, C / 2 - 2.4, {a = {1, 0, 0}, k = yr({{0}, {0.12, 0, 0, 0, KAL and -7 or 0}, {0.25, 0, 0, 0, KAL and -7 or 0}, {0.7, 0, 0, 0, 80}, {1.2, 0, 0, 0, 80}, {2.6}}), z = Z(C - 11), q = 1.2, r = 90, v = {"n", 5, 5, 3.4, 0, -9.6, 0, 0.2, 0.9}})
            if KAL then local z = C / 2 - 2.4
                Y.add(0, 9.6, z, 1.1, 9.2, 1.1, {104, 70, 42}, nil, {k = k}); for _, y in ipairs({7.4, 10.4, 13.4}) do Y.add(0, y, z, 1.6, 0.7, 1.6, MT, nil, {k = k}) end
                Y.add(0, 4.4, z, 7, 4.6, 3.2, {66, 70, 84}, nil, {k = k}); for _, q in ipairs({1, -1}) do Y.add(q * 2.2, 4.4, z, 0.9, 5, 3.6, MT, nil, {k = k}); Y.add(q * 3.7, 4.4, z, 0.9, 5.4, 4, AC, nil, {k = k}); Y.add(q * 4.25, 4.4, z, 0.4, 3.4, 2.4, KZ, nil, {k = k}); for _, u in ipairs({1, -1}) do Y.add(q * 1, 4.4 + u * 1.3, z - 1.7, 0.7, 0.7, 0.7, SR_, RZ(45), {k = k}) end end
                Y.add(0, 14.2, C / 2 - 0.75, 3.4, 2.8, 0.9, KY); Y.add(0, 14.2, C / 2 - 1.1, 2.2, 1.6, 0.9, MT); serit(Y, 0, 0.06, 0, 9, 0.12, 1, nil, RY(90))  else Y.add(0, 9.4, C / 2 - 2.4, 1.2, 9.6, 1.2, {120, 90, 56}, nil, {k = k}); Y.add(0, 4.4, C / 2 - 2.4, 8, 5, 3.4, col, nil, {k = k}) end
        end
        for _, c in ipairs(LS.kiyma) do   -- kiyma makinesi: iki dikenli silindir
            T(c, don(c)); for _, s in ipairs({1, -1}) do
                local z = s * (C / 4 + 0.6); local k = Y.har(0, 2.6, z, {a = {1, 0, 0}, w = s * 260, r = 90, v = {"x", 4.2, 3.2, 3.2, 0, 0, 0}}); 
                if KAL then
                    silx(Y, 0, 2.6, z, 7.2, 3.6, KY, k); for q = 0, 3 do local x = (q - 1.5) * 1.8; Y.add(x, 2.6, z, 0.5, 4, 4, MT, RX(q * 45 + 22), {k = k}); Y.add(x, 2.6, z, 0.75, 4.7, 0.9, AC, RX(q * 45), {k = k}); Y.add(x, 2.6, z, 0.75, 0.9, 4.7, AC, RX(q * 45), {k = k}); local h = RX(q * 45); for _, u in ipairs({1, -1}) do local v = h * V(0, u * 2.45, 0); Y.add(x, 2.6 + v.Y, z + v.Z, 0.5, 0.5, 0.5, KZ, h * RX(45), {k = k}) end end
                    for _, u in ipairs({1, -1}) do Y.add(u * 4.5, 2.7, z, 1.3, 5.4, 4.4, {62, 66, 78}); Y.add(u * 4.5, 5.6, z, 1.7, 0.6, 4.8, MT); Y.add(u * 5.25, 2.6, z, 0.4, 2.6, 2.6, SR_, RX(45)); Y.add(u * 5.4, 2.6, z, 0.5, 1.2, 1.2, KY) end
                else
Y.add(0, 2.6, z, 7, 3.2, 3.2, {90, 92, 102}, nil, {k = k}); Y.add(0, 2.6, z, 7, 3.2, 3.2, {90, 92, 102}, RX(45), {k = k})
                for i = 0, 3 do Y.add((i - 1.5) * 1.8, 2.6, z, 0.8, 5, 0.8, {210, 60, 50}, RX(i * 45), {k = k}) end
                end
            end
        end
        for n, c in ipairs(LS.saat) do T(c); local k = Y.har(0, 0, 0, {w = n % 2 == 0 and 110 or -110, r = 90, sv = 1, v = {"n", C / 2 - 1.6, 1.5, 1.1, 0, 2, 0}}); if KAL then Y.add(0, 0.12, 0, 6.4, 0.24, 6.4, KY); Y.add(0, 0.13, 0, 6.4, 0.24, 6.4, KY, RY(45)); Y.add(0, 2, 0, 2.6, 3.4, 2.6, KY, nil, {k = k}); Y.add(0, 2, 0, 2.6, 3.4, 2.6, KY, RY(45), {k = k}); Y.add(0, 3.5, 0, 3.1, 0.5, 3.1, SR_, RY(22), {k = k}); Y.add(0, 4.1, 0, 1.4, 1, 1.4, KZ, RY(45), {k = k})
                Y.add(0, 1.7, 0, C - 5, 1, 0.9, MT, nil, {k = k}); for _, q in ipairs({1, -1}) do Y.add(0, 1.7, q * 0.6, C - 6, 0.45, 0.4, KZ, nil, {k = k}); Y.add(q * (C / 2 - 2.9), 1.7, 0, 1.8, 1.2, 1.8, AC, RY(45), {k = k}); Y.add(q * (C / 2 - 6), 1.7, 0, 1, 1.4, 1.5, KY, nil, {k = k}) end else Y.add(0, 2, 0, 2.6, 3.6, 2.6, {60, 62, 72}, nil, {k = k}); Y.add(0, 1.7, 0, C - 3, 1.3, 1.3, {200, 205, 215}, nil, {k = k}) end end
        for _, e in ipairs(LS.testere) do
            T(e.q[2], e.x and I0 or RY(90))
            local function bicak(k, x, y, z, r, yan)
                local T0 = Y.T; Y.T = T0 * CFrame.new(x * Y.S, y * Y.S, z * Y.S) * (yan and RY(90) or I0)
                if KAL then
                    disk(Y, 0, 0, 0, r, 0.45, 5, AC, k); disk(Y, 0, 0, 0, r * 0.68, 0.65, 4, MT, k); disk(Y, 0, 0, 0, r * 0.32, 1.2, 2, KY, k); Y.add(0, 0, 0, 1.1, 1.1, 1.5, KZ, RZ(45), {k = k})
                    for q = 0, 11 do local a = rad(q * 30); Y.add(cos(a) * (r + 0.15), sin(a) * (r + 0.15), 0, 1.9, 1.15, 0.4, q % 2 == 0 and AC or KZ, RZ(q * 30 + 38), {k = k}) end
                else for i = 0, 3 do Y.add(0, 0, 0, 2.1 * r, r * 0.8, 0.5, AC, RZ(i * 45), {k = k}) end end
                Y.T = T0
            end
            local function ray(L, x, z, yan) local T0 = Y.T; Y.T = T0 * CFrame.new(x * Y.S, 0, z * Y.S) * (yan and RY(90) or I0); Y.add(0, 0.05, 0, L, 0.1, 1.5, SY); for _, u in ipairs({1, -1}) do Y.add(0, 0.12, u, L, 0.24, 0.45, MT); Y.add(u * L / 2, 0.7, 0, 1.2, 1.4, 3, KY); Y.add(u * L / 2, 1.6, 0, 0.8, 0.5, 2, KZ) end Y.T = T0 end
            -- 1) hizli: butun yolu kosar
            local k = Y.har(0, 5.4, -6.2, {a = {0, 0, 1}, w = -640, e = {C * 0.95, 0, 0}, s = 3, r = 110, v = {"x", 5.2, 5.2, 0.9, 0, 0, 0}}); bicak(k, 0, 5.4, -6.2, 5.2); ray(C * 1.9 + 11, 0, -6.2)
            -- 2) yavas: yolu enine gecer
            k = Y.har(0, 4.6, 0, {a = {1, 0, 0}, w = 420, e = {0, 0, C / 2 - 5.6}, s = 4.4, r = 110, v = {"x", 0.9, 4.4, 4.4, 0, 0, 0}}); bicak(k, 0, 4.6, 0, 4.4, true); ray(C - 3, 0, 0, true)
            -- 3) yerden cikar, yer degistirir
            local g, kk = -11, {}
            for i, q in ipairs({{0, 11, g, 0}, {1.2, 11, g, 700}, {1.6, 11, 0, 1000}, {2.6, 11, 0, 1720}, {3, 11, g, 2000}, {3.4, -11, g, 2160}, {4.4, -11, g, 2880}, {4.8, -11, 0, 3160}, {5.8, -11, 0, 3880}, {6.2, -11, g, 4160}, {6.6, 11, g, 4320}}) do kk[i] = {q[1], q[2], q[3], 0, q[4]} end
            k = Y.har(0, 5, 6.2, {a = {0, 0, 1}, k = kk, lp = 1, r = 110, v = {"x", 4.8, 4.8, 0.9, 0, 0, 0}}); bicak(k, 0, 5, 6.2, 4.8); for _, u in ipairs({1, -1}) do Y.add(u * 11, 0.06, 6.2, 11, 0.14, 2.2, SY); for _, w in ipairs({1, -1}) do Y.add(u * 11, 0.14, 6.2 + w * 1.4, 11.6, 0.28, 0.6, KZ) end end
        end
        for n, e in ipairs(LS.neon) do
            local x0, z0 = cc(e.q[1]); local x1, z1 = cc(e.q[4]); Y.T = CFrame.new((x0 + x1) / 2, F0, (z0 + z1) / 2) * (e.x and I0 or RY(90))
            local k = Y.har(0, 3.2, 0, {w = 430, e = {C * 1.5, 0, 0}, s = 5, r = 110, sv = 1, v = {"n", C / 2 - 4, 2.4, 1.4, 0, 0, 0}})
            if KAL then Y.add(0, 3.2, 0, C - 11, 0.9, 0.9, {255, 40, 120}, nil, {k = k, n = NE}); Y.add(0, 3.2, 0, 3, 3.2, 3, KY, nil, {k = k}); Y.add(0, 3.2, 0, 3, 3.2, 3, KY, RY(45), {k = k}); Y.add(0, 3.2, 0, 3.4, 0.4, 3.4, {40, 240, 255}, RY(22), {k = k, n = NE}); Y.add(0, 5.1, 0, 2, 0.7, 2, MT, RY(45), {k = k}); Y.add(0, 1.2, 0, 1.8, 1, 1.8, MT, RY(45), {k = k})
                for _, q in ipairs({1, -1}) do Y.add(q * (C / 2 - 5.2), 3.2, 0, 1.5, 1.7, 1.7, KY, nil, {k = k}); Y.add(q * (C / 2 - 5.2), 3.2, 0, 0.5, 2, 2, MT, nil, {k = k}); Y.add(q * 2.6, 3.2, 0, 1.6, 1.5, 1.5, MT, nil, {k = k}) end else Y.add(0, 3.2, 0, C - 9, 1.4, 1.4, {255, 40, 120}, nil, {k = k, n = NE}); Y.add(0, 3.2, 0, 2.6, 2.6, 2.6, {40, 240, 255}, nil, {k = k, n = NE}) end
        end
        for n, c in ipairs(LS.doner) do T(c); local k = Y.har(0, 0, 0, {w = n % 2 == 0 and 55 or -55, r = 80}); if KAL then for _, a in ipairs({0, 45}) do Y.add(0, 6, 0, 1.9, 11.2, 1.9, KY, RY(a), {k = k}) end Y.add(0, 11.4, 0, 2.8, 0.8, 2.8, SR_, RY(22), {k = k}); Y.add(0, 0.8, 0, 2.8, 0.8, 2.8, SR_, RY(22), {k = k})
                for _, a in ipairs({0, 90}) do Y.add(0, 5.6, 0, C - 7, 7, 0.5, {120, 84, 50}, RY(a), {k = k}); for _, y in ipairs({1.7, 9.5}) do Y.add(0, y, 0, C - 6, 0.9, 0.9, MT, RY(a), {k = k}) end for _, q in ipairs({1, -1}) do local v = RY(a) * V(q * (C / 2 - 3.4), 5.6, 0); Y.add(v.X, v.Y, v.Z, 0.9, 8.7, 0.95, MT, RY(a), {k = k}); v = RY(a) * V(q * C * 0.2, 5.6, 0); Y.add(v.X, v.Y, v.Z, 0.7, 7, 0.75, KY, RY(a), {k = k}) end end else Y.add(0, 6, 0, 1.8, 11.2, 1.8, {230, 190, 70}, nil, {k = k}); for _, a in ipairs({0, 90}) do Y.add(0, 5.6, 0, C - 6, 8.6, 0.9, {170, 140, 90}, RY(a), {k = k}) end end end
        for n, c in ipairs(LS.donen) do
            T(c); local k = Y.har(0, 0, 0, {w = n % 2 == 0 and 26 or -26, r = 80}); local r = C / 2 - 2.6
            Y.add(0, H - 3, 0, 2 * r - 1, 1, 2, {170, 110, 220}, nil, {k = k}); Y.add(0, H - 3, 0, 2, 1, 2 * r - 1, {170, 110, 220}, nil, {k = k})
            for _, i in ipairs({0, 1, 3, 4}) do local g = RY(-i * 60 - 30); local v = g * V(r - 0.6, 0, 0); Y.add(v.X, (H - 2) / 2 + 0.4, v.Z, 0.9, H - 2.6, 2 * r * tan(math.pi / 6) + 0.2, i % 2 == 1 and {130, 80, 180} or {170, 110, 220}, g, {k = k}) end
        end
        for _, c in ipairs(LS.kapanan) do   -- arkandan yol kapanir
            local nx = kc[c][1]; for _, k in ipairs(kc[c]) do if (onP[k] or 1e9) < (onP[nx] or 1e9) then nx = k end end
            local col = ara(c, nx); local x, z = cc(c); local l = Y.T:Inverse() * V(x, F0, z) * (1 / SC)
            local k = Y.har(0, 0, 0, {k = yr({{0}, {0.1, 0, 0}, {0.5, 0, H + 0.3}, {7, 0, H + 0.3}, {8}}), z = {0, 3.6, l.Z, C - 4, 8, 8}, q = 8, r = 90}); Y.add(0, -H / 2 - 0.5, 0, C - WT - 0.5, H - 0.2, 0.5, col, nil, {k = k})
        end
        for _, e in ipairs(LS.balta) do for i, c in ipairs(e.q) do
            T(c, e.x and I0 or RY(90)); local k = Y.har(0, 24, 0, {a = {1, 0, 0}, g = 21, s = 2.8, f = i * 0.33, r = 100, v = {"x", 1.6, 3.4, 4.8, 0, -19, 0}}); if KAL then Y.add(0, 15.6, 0, 0.7, 15, 0.7, KY, nil, {k = k}); for q = 0, 5 do Y.add(0, 11.4 + q * 2.1, 0, 1.3, 1.1, 0.8, MT, RY(q % 2 * 90), {k = k}) end
                Y.add(0, 9, 0, 1.5, 2.6, 2.2, SR_, nil, {k = k}); Y.add(0, 7.6, 0, 1, 3.4, 3.6, {70, 74, 88}, nil, {k = k}); Y.add(0, 7.6, 0, 1.3, 1.2, 1.2, KZ, RX(45), {k = k})
                for q = -3, 3 do local a = rad(q * 17); Y.add(0, 9 - cos(a) * 5.2, sin(a) * 5.6, 0.75, 2.9, 1.9, MT, RX(-q * 17), {k = k}); Y.add(0, 9 - cos(a) * 6.9, sin(a) * 7.4, 0.3, 1.1, 2.4, q % 3 == 0 and AC or {235, 238, 245}, RX(-q * 17), {k = k}) end
                Y.add(0, 24.2, 0, 3, 0.8, 4, KY); for _, u in ipairs({1, -1}) do Y.add(u * 1.1, 23.4, 0, 0.5, 1.2, 1.6, MT) end else Y.add(0, 14.6, 0, 0.9, 17, 0.9, {120, 124, 134}, nil, {k = k}); Y.add(0, 5.6, 0, 1.2, 5, 9, {190, 194, 206}, nil, {k = k}); Y.add(0, 3, 0, 1.1, 2, 6, {210, 50, 50}, nil, {k = k}) end
        end end
        for _, e in ipairs(LS.kovala) do   -- kovalayan dikenli top
            T(e.q[1], e.x and I0 or RY(-90)); local L, g = 3 * C, 9.4
            local r = 7.2; local th = H - 9; local dy = -(th - r - 1.6)
            local kk = {{0}, {0.5}, {1, 0, dy}}
            for i = 1, 6 do local x = L * i / 6; kk[#kk + 1] = {1 + 5.2 * i / 6, x, dy, 0, -math.deg(x / r)} end
            local en = -math.deg(L / r); kk[#kk + 1] = {6.8, L, dy, 0, en}; kk[#kk + 1] = {7.4, L, 0, 0, en}; kk[#kk + 1] = {8.6, 0, 0, 0, en}; kk[#kk + 1] = {8.7}
            local k = Y.har(0, th, 0, {a = {0, 0, 1}, k = yr(kk), z = {C * 0.9, 3.6, 0, 12, 8, C - 4}, q = 2.5, r = 150, v = {"x", 7, 7, 7, 0, 0, 0}}); P.top(Y, 0, th, 0, k, g)
        end
        for _, c in ipairs(LS.cikis) do   -- sahte cikis
            local nb = kc[c][1]; local d = c - nb; T(c, d == 1 and I0 or d == -1 and RY(180) or d == N and RY(90) or RY(-90)); local zb = C / 2 - 2.6
            for _, s in ipairs({1, -1}) do Y.add(s * 6.6, 7, zb, 2, 14, 2, {60, 190, 90}) end Y.add(0, 15, zb, 15.2, 2, 2, {60, 190, 90}); Y.add(0, 17.4, zb, 9, 2.4, 1, {80, 255, 120}, nil, {n = NE})
            Y.add(0, 7, zb + 1.7, 11, 13.6, 0.8, {200, 40, 40}); for _, s in ipairs({1, -1}) do Y.add(s * 2.4, 9.4, zb + 1.1, 1.6, 2.2, 0.6, {20, 20, 22}); Y.add(s * 3.2, 5.4, zb + 1.1, 1.2, 1.6, 0.6, {20, 20, 22}) end Y.add(0, 4.6, zb + 1.1, 6, 1.2, 0.6, {20, 20, 22})
            for _, s in ipairs({1, -1}) do local k = Y.har(s * 2.5, 7, zb - 1.8, {k = yr({{0}, {0.5, s * 4.6}, {4, s * 4.6}, {4.6}}), z = Z(C - 6), q = 1, r = 90}); Y.add(s * 2.5, 7, zb - 1.8, 4.8, 13, 0.8, KAL and {118, 80, 48} or {150, 110, 70}, nil, {k = k}); if KAL then for _, y in ipairs({3, 7, 11}) do Y.add(s * 2.5, y, zb - 1.9, 4.85, 0.8, 1, MT, nil, {k = k}) end Y.add(s * 0.8, 6, zb - 2.5, 0.6, 1.8, 0.6, SR_, nil, {k = k}) end end
        end
        for _, c in ipairs(LS.lav) do
            T(c); local k = Y.har(0, 0, 0, {k = yr({{0}, {1}, {8, 0, 11}, {10, 0, 11}, {12}}), z = Z(C - 8), q = 2, r = 90, v = {"x", C / 2 - 2, 2, C / 2 - 2, 0, -0.6, 0}}); Y.add(0, -1.6, 0, C - 3, 1.2, C - 3, {255, 96, 20}, nil, {k = k, n = NE, cc = 0}); local e = C / 2 - 3.4
            if KAL then for q = 0, 6 do local a = rad(q * 51 + 10); local r = q % 2 == 0 and C * 0.33 or C * 0.17; Y.add(cos(a) * r, -1.3, sin(a) * r, 4.4 - q % 3, 0.9, 3.2 + q % 2, {52, 38, 36}, RY(q * 37), {k = k, cc = 0}) end end
            for i, q in ipairs({{-1, -1}, {0, -1}, {1, -1}, {1, 0}, {1, 1}, {0, 1}, {-1, 1}}) do local y = i * 2.4; Y.add(q[1] * 8.9, y, q[2] * 8.9, 6.4, 1, 6.4, {110, 100, 96}); if KAL then Y.add(q[1] * 8.9, y - 0.9, q[2] * 8.9, 4.4, 0.9, 4.4, {70, 62, 62}, RY(10)); Y.add(q[1] * 8.9, y - 1.8, q[2] * 8.9, 2.4, 1, 2.4, {48, 42, 44}, RY(30)) end end
        end
        -- ===== YENI TUZAKLAR =====
        local function yerel(e, q) return (e.Wi * q.pos) * (1 / SC) end
        for _, c in ipairs(LS.portal) do   -- sahte portal: donus odasina atar
            local nb = kc[c][1]; T(c, abs(nb - c) == 1 and I0 or RY(90)); Y.S = 1; Y.add(0, 6.9, 0, 13.4, 13.2, 1.8, P.renk(), nil, {n = PO}); P.hub[#P.hub + 1] = {c = P.sonRenk}
            for _, s in ipairs({1, -1}) do if KAL then Y.add(s * 8.4, 7.4, 0, 1.4, 12.4, 1.4, KY); Y.add(s * 8.4, 0.7, 0, 2.6, 1.4, 2.6, MT); Y.add(s * 8.4, 13.9, 0, 2.2, 0.9, 2.2, MT); Y.add(s * 8.4, 14.9, 0, 1, 1.2, 1, {255, 215, 80}, RY(45), {n = NE}) else Y.add(s * 8.4, 7, 0, 1.4, 14, 1.4, {255, 215, 80}, nil, {n = NE}) end end
            Y.S = SC
        end
        for _, c in ipairs(LS.izgara) do   -- lazer izgarasi: iki perde sirayla acilir
            T(c, don(c))
            for i, x in ipairs({-5, 5}) do
                local kk = i == 1 and {{0}, {1.8}, {2.1, 0, -12}, {3.9, 0, -12}, {4.2}} or {{0}, {0.2, 0, -12}, {1.8, 0, -12}, {2.1}, {3.9}, {4.2}}
                local k = Y.har(x, 0, 0, {k = yr(kk), lp = 1, r = 90, v = {"x", 0.8, 5, C / 2 - 1, 0, 5.4, 0, i == 1 and 0 or 2.1, i == 1 and 1.9 or 3.9}})
                if KAL then for j = 0, 2 do Y.add(x, 2 + j * 3.4, 0, 0.35, 0.35, C - 2, {255, 40, 60}, nil, {k = k, n = NE}) end
                for _, s in ipairs({1, -1}) do Y.add(x, 5.4, s * (C / 2 - 1), 1.3, 9, 1, KY, nil, {k = k}); for j = 0, 2 do Y.add(x, 2 + j * 3.4, s * (C / 2 - 1.7), 1.5, 1.3, 0.7, MT, nil, {k = k}); Y.add(x, 2 + j * 3.4, s * (C / 2 - 2.2), 0.8, 0.8, 0.5, KZ, RZ(45), {k = k}) end Y.add(x, 10.2, s * (C / 2 - 1), 1.7, 0.6, 1.3, SR_, nil, {k = k}) end else for j = 0, 2 do Y.add(x, 2 + j * 3.4, 0, 0.7, 0.7, C - 1.2, {255, 40, 60}, nil, {k = k, n = NE}) end
                for _, s in ipairs({1, -1}) do Y.add(x, 5.4, s * (C / 2 - 1), 0.9, 8.6, 0.9, {50, 52, 62}, nil, {k = k}) end end
            end
        end
        for _, c in ipairs(LS.agiz) do   -- dev agiz: gecerken isirir
            T(c, don(c)); local w = C - 1.6
            local z = {0, 3.6, 0, 6, 8, C - 6}
            local k = Y.har(0, 0, 0, {k = yr({{0}, {0.12}, {0.3, 0, -9.6}, {0.9, 0, -9.6}, {2}}), z = {0, 3.6, 0, 6, 8, C - 6}, q = 1, r = 90, v = {"x", 3, 3.4, w / 2, 0, 13, 0, 0.15, 0.9}})
            if KAL then
                Y.add(0, 17.4, 0, 6, 6.4, w, {104, 20, 32}, nil, {k = k}); Y.add(0, 14.2, 0, 6.8, 1.4, w + 0.16, {168, 52, 62}, nil, {k = k}); Y.add(0, 20.8, 0, 4.4, 1.2, w - 4, {78, 14, 24}, nil, {k = k})
                for i = -3, 3 do local d = i * w / 7.6; Y.add(0, 13, d, 2, 1.6, 2, KEM, RY(45), {k = k}); Y.add(0, 11.7, d, 1.1, 1.6, 1.1, {250, 248, 236}, RY(45), {k = k}) end
                for _, f in ipairs({1, -1}) do for _, s in ipairs({1, -1}) do Y.add(f * 3.1, 18.2, s * 5, 0.7, 3.2, 3.6, {240, 236, 220}, nil, {k = k}); Y.add(f * 3.4, 18.1, s * 4.7, 0.5, 2, 2, {255, 200, 40}, RX(45), {k = k, n = NE}); Y.add(f * 3.6, 18.1, s * 4.7, 0.5, 1.8, 0.6, SY, nil, {k = k}); Y.add(f * 3.3, 20.3, s * 5, 1, 0.9, 4.6, {60, 10, 18}, RX(s * 16), {k = k}); Y.add(f * 3.2, 15.8, s * 1.2, 0.5, 0.8, 1.1, SY, nil, {k = k}) end end
            else
            Y.add(0, 17, 0, 6, 7, w, {150, 30, 44}, nil, {k = k}); for i = -3, 3 do Y.add(0, 12.6, i * w / 7.6, 1.8, 3.2, 1.8, {245, 245, 235}, RY(45), {k = k}) end
            for _, s in ipairs({1, -1}) do Y.add(-3.2, 18, s * 5, 0.8, 2.6, 3, {255, 230, 60}, nil, {k = k, n = NE}) end
            end
            local k2 = Y.har(0, 0, 0, {k = yr({{0}, {0.12}, {0.3, 0, 3.4}, {0.9, 0, 3.4}, {2}}), z = z, q = 1, r = 90}); Y.add(0, -2.6, 0, 6, 1.4, w, KAL and {104, 20, 32} or {150, 30, 44}, nil, {k = k2}); for i = -3, 2 do Y.add(0, -1.5, (i + 0.5) * w / 7.6, 1.6, 2, 1.6, {245, 245, 235}, RY(45), {k = k2}) end
        end
        for n, c in ipairs(LS.yilan) do   -- yerden cikip koridoru supuren yilan
            T(c, don(c)); local e, sp = C / 2 - 3, (C - 3) / 6; local col = ({{60, 170, 80}, {170, 90, 190}, {200, 150, 40}})[(n - 1) % 3 + 1]
            for i = 0, 5 do
                local hx = -C / 2 + 1.5 + (i + 0.5) * sp; local t0 = 0.15 + i * 0.16
                local function at(t, x, y, z) return {t0 + t, x - hx, y + 6.5, z + e} end
                local k = Y.har(hx, -6.5, -e, {a = {0, 1, 0}, k = yr({{0}, {t0}, at(0.2, -e, -6.5, -e), at(0.42, -e, 4, -e), at(0.75, -e / 2, 6.5, -e / 3), at(1.1, 0, 3.4, 0), at(1.45, e / 2, 6.5, e / 3), at(1.8, e, 4, e), at(2, e, -6.5, e), {3.4, 0, 0, 0}}), z = Z(C - 11), q = 1.4, r = 90, v = {"x", 1.9, 1.9, 1.9, 0, 0, 0}})
                local w = i == 0 and 3.2 or 3.1 - i * 0.24; Y.add(hx, -6.5, -e, w, w, w, col, nil, {k = k})
                if KAL then Y.add(hx, -6.5, -e, w * 0.92, w * 0.9, w * 0.92, {col[1] * 0.72, col[2] * 0.72, col[3] * 0.72}, RY(45), {k = k}); Y.add(hx, -6.5 + w * 0.5, -e, w * 0.62, 0.4, w * 0.62, {col[1] * 0.55, col[2] * 0.55, col[3] * 0.55}, nil, {k = k}); Y.add(hx, -6.5 - w / 2, -e, w * 0.7, 0.35, w * 0.9, {236, 226, 180}, nil, {k = k}); if i == 0 then Y.add(hx, -6.9, -e + 2, 2.4, 0.9, 1.6, col, nil, {k = k}); Y.add(hx, -5.7, -e + 2.2, 2.8, 1.1, 2, col, nil, {k = k}); for _, s in ipairs({1, -1}) do Y.add(hx + s * 0.8, -6.5, -e + 2.9, 0.4, 1.3, 0.4, {250, 250, 240}, nil, {k = k}) end Y.add(hx, -6.3, -e + 3.6, 0.5, 0.2, 2, KZ, nil, {k = k}) end end
                if i == 0 then for _, s in ipairs({1, -1}) do Y.add(hx + s * 0.8, -4.8, -e + 1.2, 0.7, 0.7, 0.7, {255, 60, 50}, nil, {k = k, n = NE}) end else Y.add(hx, -4.9 - i * 0.1, -e, 1, 1, 1, {235, 235, 200}, RZ(45), {k = k}) end
            end
        end
        for _, c in ipairs(LS.sahtekure) do   -- sahte kure: almaya gidince dikenler cikar
            T(c); if KAL then Y.add(0, 0.2, 0, 5.4, 0.4, 5.4, KY); Y.add(0, 0.2, 0, 5.4, 0.4, 5.4, KY, RY(45)); Y.add(0, 1, 0, 3, 1.4, 3, MT, RY(22)); Y.add(0, 1.8, 0, 3.8, 0.4, 3.8, SR_, RY(45)) else Y.add(0, 0.8, 0, 3.6, 1.6, 3.6, {60, 62, 72}) end
            local k = Y.har(0, 4.6, 0, {a = {0, 1, 0}, w = 120, e = {0, 0.4, 0}, s = 3, r = 90}); local ku = ({{255, 60, 160}, {40, 230, 255}, {255, 225, 60}})[R.i(1, 3)]; Y.add(0, 4.6, 0, 2.2, 2.2, 2.2, ku, nil, {k = k, n = NE}); Y.add(0, 4.6, 0, 2.2, 2.2, 2.2, ku, RY(45) * RX(45), {k = k, n = NE})
            local k2 = Y.har(0, 0, 0, {k = yr({{0}, {0.1}, {0.25, 0, 7}, {3, 0, 7}, {3.8}}), z = {0, 3.6, 0, 13, 8, 13}, q = 1.5, r = 90, v = {"x", 7.5, 3, 7.5, 0, -4, 0, 0.12, 3}})
            for i = 0, 7 do local a = rad(i * 45); Y.add(cos(a) * 6.4, -7.6, sin(a) * 6.4, 5.4, 0.8, 5.4, {60, 60, 70}, RY(-i * 45), {k = k2}); sivri(Y, cos(a) * 6.4, -7.4, sin(a) * 6.4, 5, 1.4, k2) end
        end
        for _, c in ipairs(LS.degisen) do   -- yer degistiren duvarlar: iki cikis sirayla kapanir
            for i = 1, 2 do
                local col = ara(c, kc[c][i])
                local k = Y.har(0, 0, 0, {k = yr(i == 1 and {{0}, {4}, {5, 0, -H - 0.4}, {9, 0, -H - 0.4}, {10}} or {{0}, {1, 0, -H - 0.4}, {4, 0, -H - 0.4}, {5}, {9}, {10}}), lp = 1, r = 90}); Y.add(0, H / 2 + 0.15, 0, C - WT - 0.4, H, WT + 0.1, col, nil, {k = k})
            end
        end
        for _, c in ipairs(LS.bomba) do   -- bomba odasi: 5 saniye sonra zemin dagilir
            dokul(c, 5, 0.08); huni(c, hB); T(c)
            local kk = {{0}}; for i = 1, 8 do kk[#kk + 1] = {i * 0.6 - 0.3, 0, 1.6, 0, i * 45}; kk[#kk + 1] = {i * 0.6, 0, 0, 0, i * 45 + 20} end; kk[#kk + 1] = {5, 0, 0, 0, 400}; kk[#kk + 1] = {5.25, 0, H + 20, 0, 720}; kk[#kk + 1] = {9.6, 0, H + 20, 0, 720}; kk[#kk + 1] = {10.4}
            local k = Y.har(0, 12, 0, {k = yr(kk), z = Z(C - 12), q = 1, r = 90}); for _, q in ipairs({I0, RY(45), RX(45), RZ(45)}) do Y.add(0, 12, 0, 4.2, 4.2, 4.2, {34, 34, 40}, q, {k = k}) end if KAL then Y.add(0, 14.9, 0, 1.8, 0.9, 1.8, MT, RY(45), {k = k}); Y.add(0, 15.8, 0, 0.5, 1.4, 0.5, {170, 140, 90}, RZ(12), {k = k}); Y.add(-0.2, 16.7, 0, 0.9, 0.9, 0.9, {255, 120, 30}, RY(45) * RX(45), {k = k, n = NE}); Y.add(0, 12, 0, 5.1, 0.8, 5.1, MT, RY(22), {k = k}); Y.add(0, 12, 0, 5.2, 0.3, 5.2, {255, 60, 40}, RY(22), {k = k, n = NE}); for q = 0, 3 do local v = RY(q * 90 + 22) * V(0, 0, 2.7); Y.add(v.X, 12, v.Z, 1.2, 1.2, 0.4, SR_, RY(q * 90 + 22) * RZ(45), {k = k}) end else Y.add(0, 15.4, 0, 1, 2.4, 1, {255, 120, 30}, nil, {k = k, n = NE}); Y.add(0, 12, 0, 5.4, 1, 5.4, {255, 60, 40}, RY(22), {k = k, n = NE}) end
        end
        for _, c in ipairs(LS.asansor) do   -- yalanci asansor
            T(c); local k = Y.har(0, -0.3, 0, {a = {1, 0, 0}, k = yr({{0}, {0.8}, {3.4, 0, 13}, {3.7, 0, 13}, {4.1, 0, 13, 0, 95}, {5.6, 0, 13, 0, 95}, {6.2, 0, 13}, {7.4}}), z = Z(C - 12), q = 1.5, r = 90}); Y.add(0, -0.1 - LT / 2, 0, C - 0.2, LT, C - 0.2, zc(c), nil, {k = k}); huni(c, hB)
        end
        for _, c in ipairs(LS.kucul) do   -- kuculen platform
            T(c, RY(R.i(0, 3) * 90)); local w, m0 = 5, C / 2; local dp = hB + 0.8
            local function pr(x, z, a, b, t0) local k = Y.har(x, 0, z, {k = yr({{0}, {t0}, {t0 + 1.1, 0, dp}, {8.4, 0, dp}, {9.4}}), z = {0, 3.6, 0, C - 6, 8, C - 6}, q = 1.5, r = 90}); Y.add(x, -0.1 - LT / 2, z, a - 0.14, LT, b - 0.14, zc(c), nil, {k = k}) end
            pr(-m0 + w / 2 + 0.05, 0, w, C - 0.1, 1.2); pr(m0 - w / 2 - 0.05, 0, w, C - 0.1, 2.4); pr(0, -m0 + w / 2 + 0.05, C - 2 * w - 0.1, w, 1.8); pr(0, m0 - w / 2 - 0.05, C - 2 * w - 0.1, w, 3); pr(0, 0, C - 2 * w - 0.1, C - 2 * w - 0.1, 5)
            huni(c, hB)
        end
        for _, c in ipairs(LS.hafiza) do   -- hafiza yolu: dogru karolar 2 sn yukselir, yanlisa basan duser
            T(c, don(c)); local w = C / 3; local E = {F = Y.T, k = {}, d = {}}
            for i = 0, 2 do E.d[i] = i == 0 and R.i(0, 2) or max(0, min(2, E.d[i - 1] + R.i(-1, 1))); for j = 0, 2 do local k = Y.har((i - 1) * w, 0, (j - 1) * w, {u = 1}); E.k[i * 3 + j] = k; Y.add((i - 1) * w, -0.1 - LT / 2, (j - 1) * w, w - 0.14, LT, w - 0.14, zc(c), nil, {k = k}) end end
            huni(c, hB)
            P.mt[#P.mt + 1] = function(G, now)
                E.Wi = E.Wi or (G.W * E.F):Inverse(); local ic = false
                for _, q in ipairs(G.M.pp) do local l = yerel(E, q)
                    if l.Y > 0 and l.Y < H and abs(l.X) < C * 1.4 and abs(l.Z) < C / 2 then
                        ic = true
                        if E.on and now > E.on + 2.2 and abs(l.X) < C / 2 - 1 and l.Y < 5 then
                            local i, j = floor((l.X + C / 2) / w), floor((l.Z + C / 2) / w); local k = E.k[i * 3 + j]
                            if j ~= E.d[i] and k and now > (E["b" .. k] or 0) then E["b" .. k] = now + 6; G.to(k, 0, hB + 0.8, 0, 0, 1.25, function() task.wait(2.6); G.to(k, 0, 0, 0, 0, 0.8) end) end
                        end
                    end
                end
                if ic and not E.on then E.on = now; for i = 0, 2 do local k = E.k[i * 3 + E.d[i]]; G.to(k, 0, 1.1, 0, 0, 0.25, function() task.wait(1.6); G.to(k, 0, 0, 0, 0, 0.3) end) end
                elseif ic then E.t = now elseif E.on and now - (E.t or E.on) > 4 then E.on = nil end
            end
        end
        for _, c in ipairs(LS.isikli) do   -- kirmizi isik, yesil isik
            T(c, don(c)); local E = {F = Y.T, p = {}}
            E.k = Y.har(-(C / 2 - 0.7), -0.3, 0, {a = {0, 0, 1}, u = 1}); Y.add(0, -0.1 - LT / 2, 0, C - 0.2, LT, C - 0.2, zc(c), nil, {k = E.k}); huni(c, hA < -28 and lv == 2 and hB or hA); T(c, don(c))
            for i, s in ipairs({1, -1}) do Y.add(0, H - 5, s * 3.4, 5, 6, 6, {26, 27, 32}); E[i] = Y.har(0, H - 5, s * 3.4, {u = 1}); Y.add(0, H - 9.6, s * 3.4, 4, 2.4, 4, i == 1 and {255, 40, 40} or {60, 255, 90}, nil, {k = E[i], n = NE}) end
            P.mt[#P.mt + 1] = function(G, now)
                E.Wi = E.Wi or (G.W * E.F):Inverse(); local f = now % 5.4; local kir = f > 3.2
                if E.kir ~= kir then E.kir = kir; G.to(E[1], 0, kir and 0 or 4.4, 0, 0, 0.12); G.to(E[2], 0, kir and 4.4 or 0, 0, 0, 0.12); E.p = {} end
                if E.ac then if now > E.ac then E.ac = nil; G.to(E.k, 0, 0, 0, 0, 0.6) end return end
                if kir and f > 3.75 then for _, q in ipairs(G.M.pp) do local l = yerel(E, q)
                    if abs(l.X) < C / 2 - 2 and abs(l.Z) < C / 2 - 1 and l.Y > 0 and l.Y < 7 then
                        local o = E.p[q.p]; if o and (o - l).Magnitude > 1.4 then E.ac = now + 3.4; G.to(E.k, 0, 0, 0, -36, 0.35) break end
                        E.p[q.p] = o or l
                    end
                end end
            end
        end
        end
        Y.S = 1
        for i, c in ipairs(canL) do T(c); local t = S.tm[zon(c) + 1]; P.can[#P.can + 1] = canavar(Y, P, TM[t].can, t); local e = P.can[#P.can]; e.kat = #P.kat + 1; e.c = c; e.ev = Y.T; e.z = zon(c) end
        -- ---- bulmaca odalari
        for _, r in ipairs(PZ) do
            local di, dj = ij(r.d); local ei, ej
            for _, k in ipairs(kc[r.d]) do if not r.t[k] then ei, ej = ij(k) end end
            local i0, j0 = ij(r.c[1]); local cx, cz = o + (i0 + 1) * C, o + (j0 + 1) * C
            local vx, vz = di - ei, dj - ej   -- iceri yon = yerel +z
            local rot = vz == 1 and I0 or vz == -1 and RY(180) or vx == 1 and RY(90) or RY(-90)
            local n = #P.odalar + 1
            Y.T = CFrame.new(0, 0, 0)
            local O = oda(Y, P.sec[n], CFrame.new(cx, F0, cz) * rot, C, H, FT, zc(r.d), ren(zon(r.d))[1], ({{255, 60, 160}, {40, 230, 255}, {255, 225, 60}})[n], R, S.tm[zon(r.d) + 1], C / 25)
            O.y0 = F0; P.odalar[n] = O
        end
        -- sifre rakamlari: cikmaz sokaklarin duvarlarina (bu katin)
        for _, O in ipairs(P.odalar) do if O.g3 and O.y0 == F0 then
            local l = ipC
            for i, c in ipairs(l) do
                local d = c - kc[c][1]; T(c, d == 1 and I0 or d == -1 and RY(180) or d == N and RY(90) or RY(-90))
                rakam(Y, CFrame.new(0, 9, C / 2 - WT / 2 - 0.12) * RY(180), O.g3[i], 3, {240, 240, 250}, {n = NE}); for j = 1, i do Y.add((j - (i + 1) / 2) * 2.4, 3.6, C / 2 - WT / 2 - 0.12, 1.2, 1.2, 0.2, {255, 210, 60}, nil, {n = NE}) end
            end
            O.ip = #l
        end end
        -- ---- sandik odasi: sandik, eller + mavi portal, odul
        if lv ~= 1 then
            local x, z = cc(id(m, m)); Y.T = CFrame.new(x, F0, z); local AL, KH = {240, 190, 60}, {120, 74, 40}
            Y.add(0, 5, 16, 30, 10, 16, KH); for _, s in ipairs({1, -1}) do Y.add(s * 14.2, 5.2, 16, 2.6, 10.6, 16.8, AL) end
            Y.add(0, 10.4, 16, 25, 0.6, 13, {255, 215, 80}, nil, {n = NE})
            local k = Y.har(0, 10.9, 24, {a = {1, 0, 0}, u = 1}); P.kapak = k
            for i = 0, 5 do local a = 15 + i * 30; local r = RX(-(a - 90)); local sy, cz2 = sin(rad(a)), cos(rad(a)); Y.add(0, 11.6 + sy * 7.2, 16 + cz2 * 7.4, 30, 1, 4.1, KH, r, {k = k}); for _, s in ipairs({1, -1}) do Y.add(s * 14.2, 11.6 + sy * 7.6, 16 + cz2 * 7.8, 2.6, 1.2, 4.3, AL, r, {k = k}) end end
            Y.add(0, 12.5, 7.4, 3.4, 4, 1.2, AL, nil, {k = k})
            for i = 0, 8 do local a = rad(i * 22.5); Y.add(cos(a) * 24, 8 + sin(a) * 24, 29, 3, 10, 3, i % 2 == 1 and AL or {180, 60, 40}, RZ(i * 22.5)) end
            P.sf = Y.T
            local e = Y.har(0, -13, 16, {u = 1}); P.eller = e; P.sfC = Y.T
            Y.add(0, -13, 16, 13.4, 13.2, 1.8, P.renk(), nil, {n = PO, k = e}); P.hub[#P.hub + 1] = {c = P.sonRenk}
            if tz then P.yazi = Y.har(0, -26.6, 16, {u = 1}); yazi(Y, 0, -26.6, 16, P.yazi) end
            for _, s in ipairs({1, -1}) do
                Y.add(s * 8.1, -13, 16.2, 3.2, 5.4, 3.4, SK, nil, {k = e}); Y.add(s * 8.4, -14.4, 21, 2.6, 2.6, 7, {60, 80, 170}, nil, {k = e})
                for j = 0, 3 do Y.add(s * 6.4, -11 - j * 1.4, 14.5, 3, 1.1, 1.1, SK, nil, {k = e}) end Y.add(s * 7.6, -9.4, 16.4, 1.4, 2.4, 1.6, SK, RZ(s * 24), {k = e})
            end
            -- odul: lolipoplar her zaman + kurulumda secilen
            P.odul = {ad = ({"seker", "kupa", "pasta", "fisek"})[R.i(1, 4)], k = {}, l = {}}
            local SR = {{255, 80, 120}, {80, 200, 255}, {255, 220, 60}, {120, 230, 110}, {200, 110, 255}, {255, 150, 50}}
            for i, s in ipairs({1, -1}) do
                local q = Y.har(s * 26, -26, 4, {u = 1}); P.odul.l[i] = q; Y.add(s * 26, -21, 4, 1, 12, 1, {245, 245, 250}, nil, {k = q})
                for j = 0, 3 do Y.add(s * 26, -12, 4, 8, 3.4, 1.6, SR[j + i], RZ(j * 45), {k = q}) end
            end
            if P.odul.ad == "seker" or P.odul.ad == "fisek" then
                for i = 1, 6 do local x0 = (i - 3.5) * 4.4; local q = Y.har(x0, 5, 16, {u = 1}); P.odul.k[i] = q
                    if P.odul.ad == "seker" then Y.add(x0, 5, 16, 2, 2, 2, SR[i], nil, {k = q}); for _, s in ipairs({1, -1}) do Y.add(x0 + s * 1.4, 5, 16, 1, 1.4, 1.4, {250, 250, 250}, nil, {k = q}) end
                    else Y.add(x0, 5, 16, 1, 4, 1, SR[i], nil, {k = q, n = NE}); Y.add(x0, 7.3, 16, 1.6, 0.8, 1.6, {250, 250, 250}, RY(45), {k = q}) end end
            else
                local q = Y.har(0, -26, -14, {u = 1}); P.odul.k[1] = q
                local function a(y, w, h, c, r) Y.add(0, y - 26, -14, w, h, w, c, r, {k = q}) end
                if P.odul.ad == "kupa" then a(0.6, 6, 1.2, KH); a(2.6, 1.8, 3, AL); a(4.4, 4, 1, AL); a(7, 5.6, 4.6, AL); a(7, 5.6, 4.6, AL, RY(45)); a(9.6, 6.6, 0.8, {255, 225, 120}); for _, s in ipairs({1, -1}) do Y.add(s * 4, 7.2 - 26, -14, 0.8, 3.4, 0.8, AL, nil, {k = q}); Y.add(s * 3.4, 8.8 - 26, -14, 1.8, 0.8, 0.8, AL, nil, {k = q}); Y.add(s * 3.4, 5.7 - 26, -14, 1.8, 0.8, 0.8, AL, nil, {k = q}) end
                else for i, e2 in ipairs({{10, 3, {255, 190, 210}}, {7.4, 2.6, {255, 250, 240}}, {4.8, 2.2, {255, 150, 180}}}) do local y = ({1.5, 4.2, 6.5})[i]; a(y, e2[1], e2[2], e2[3]); a(y, e2[1], e2[2], e2[3], RY(45)) end for i = 0, 4 do local w = rad(i * 72); Y.add(cos(w) * 1.6, 8.6 - 26, -14 + sin(w) * 1.6, 0.4, 2.2, 0.4, SR[i + 1], nil, {k = q}) end end
            end
        end
        if KAL then susle(Y, {N = N, C = C, H = H, WT = WT, S = S, op = op, kc = kc, key = key, ij = ij, zon = zon, T = T, used = used, shaft = shaft, delik = delik, all = all, duz = duz, don = don, onP = onP, yakin = yakin, tz = tz, SAL = SAL, ODA = ODA, tavan = P.tavan}, rng(seed + 4321)) end
        -- ---- giris: kapi + kayit portali (yesil) + donus portali (mavi). Portallar esi hazir olunca yukselir
        if lv ~= 2 then
            local x = o + C / 2; Y.T = CFrame.new(x, F0, o)
            giris(Y, C, H)
            Y.add(0, -FT / 2, -12.3 - 0.2, C + 48, FT, 24, {70, 84, 96}); if tz then Y.add(0, -34, -12.5, C + 48, 1, 24, {40, 38, 46}); for _, s in ipairs({1, -1}) do Y.add(s * (C / 2 + 24.5), -17, -12.5, 1, 34, 24, {40, 38, 46}); Y.add(0, -17, -12.5 + s * 12.5, C + 48, 34, 1, {40, 38, 46}) end end
            P.bas = Y.T * CFrame.new(0, 0, -11)
            -- sag: aktarma portalinin baslangictaki esi (beyaz) | sol: donus odasina giden yesil portal (son kayit noktasina atar)
            Y.add(24, 30, -12, 13.4, 13.2, 1.8, BEYAZ, RY(90), {n = PO}); for _, u in ipairs({1, -1}) do Y.add(24, 11, -12 + u * 8.2, 1.4, 22, 1.4, KY) end; Y.add(24, 22.4, -12, 2.2, 1, 17.6, KY); Y.add(24, 37.6, -12, 2.2, 1, 17.6, KY); Y.add(-24, 6.9, -12, 13.4, 13.2, 1.8, YESIL, RY(90), {n = PO}); P.hub[#P.hub + 1] = {c = YESIL}
            P.bx = x
            for _, a in ipairs({24, -24}) do for _, s in ipairs({1, -1}) do Y.add(a, a > 0 and 30 or 7, -12 + s * 8.2, 1.4, 14, 1.4, {255, 215, 80}, nil, {n = NE}) end end
        end
        P.say = P.say or {}
        for k in pairs(TT) do P.say[k] = (P.say[k] or 0) + #LS[k] end; for k in pairs(TK) do P.say[k] = (P.say[k] or 0) + #LS[k] end
        P.say.kacis = (P.say.kacis or 0) + #kacis; P.say.kayan = (P.say.kayan or 0) + #kd; P.say.sahte = (P.say.sahte or 0) + #sh; P.say.canavar = (P.say.canavar or 0) + #canL
        P.yerler = P.yerler or {}; for nm, l in pairs(tsay) do for _, c in ipairs(l) do local i, j = ij(c); P.yerler[#P.yerler + 1] = {lv, i, j, nm} end end
        local ya = {}; for c in pairs(ODA) do ya[c] = true end; for _, c in ipairs(bosluk) do ya[c] = true end
        local zt = {}; for c = 0, N * N - 1 do zt[c] = zon(c) end
        P.kat[#P.kat + 1] = {zt = zt, tm = S.tm, N = N, C = C, o = o, F0 = F0, kc = kc, ya = ya}
        return #Pl
    end
    local QS = {
        b = {desen = 40, dv = 34, zm = 22, km = 8, tl = 14, bolge = 3, uzun = 3, kayan = 1, ayni = 2, tuzakN = 24, sahte = 3, sus = 6, sust = 2, canavar = 4, zx = 2, zz = 2, salon = 4},
        d = {desen = 110, dv = 120, zm = 70, km = 26, tl = 46, bolge = 6, uzun = 7, kayan = 3, ayni = 3, tuzakN = 60, sahte = 8, sus = 20, sust = 6, canavar = 8, zx = 4, zz = 2, salon = 8},
        k1 = {desen = 60, dv = 60, zm = 40, km = 18, tl = 32, bolge = 5, uzun = 4, kayan = 2, ayni = 2, tuzakN = 34, sahte = 6, sus = 12, sust = 4, canavar = 4, zx = 2, zz = 2, salon = 4},
        k2 = {desen = 60, dv = 60, zm = 40, km = 18, tl = 32, bolge = 5, uzun = 3, kayan = 2, ayni = 2, tuzakN = 34, sahte = 6, sus = 12, sust = 4, canavar = 4, zx = 2, zz = 2, salon = 4},
    }
    local function qs(k, t) for a, b in pairs(QS[k]) do t[a] = b end return t end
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
    -- ===== KULE PARKURU: rastgele katlar. Kat cercevesi: giris (-15,0,-15), cikis (15,30,15); sonraki kat 180 derece donuk =====
    local KH, KN = 30, {t6 = 6, t10 = 10, t20 = 20}
    local KRENK = {{230, 80, 80}, {240, 150, 60}, {240, 210, 70}, {120, 205, 90}, {70, 195, 170}, {80, 160, 235}, {120, 110, 235}, {185, 100, 225}, {235, 110, 180}, {150, 160, 175}}
    local function kuleUret(boy, tuz, seed)
        local R, Y, N = rng(seed), yapi(), KN[boy]
        local P = {kule = true, boy = boy, tuz = tuz, N = N, nb = {}, cp = {}, yol = {}, ad = {}, sure = N * 60, kapi = {}}
        local ayna = R.i(0, 1) == 1
        local NK = {{255, 40, 60}, {255, 60, 200}, {60, 230, 255}, {255, 230, 60}}
        local T0, col, col2, nk, kd = I0, nil, nil, nil, 0
        local function koyu(c, f) return {floor(c[1] * f), floor(c[2] * f), floor(c[3] * f)} end
        -- yol: s = 0..60 iki kenar boyunca. yerel +x gidis yonu
        local function yer(s, y)
            if s <= 30 == not ayna then return T0 * CFrame.new(ayna and -45 + s or -15 + s, y, ayna and 15 or -15) end
            return T0 * CFrame.new(ayna and -15 or 15, y, ayna and -15 + s or -45 + s) * RY(-90)
        end
        local function fr(s, y) Y.T = yer(s, y) end
        local kt
        local function pad(s, y, l, w, c, o) fr(s, y); Y.add(0, -0.5, 0, l, 1, w, c or col, nil, o); kt[#kt + 1] = {s = s, y = y, l = l} end
        local function neon(x, y, z, a, b, c, r, k) Y.add(x, y, z, a, b, c, nk, r, {k = k, n = NE}); P.nb[#P.nb + 1] = #Y.b end
        local function dizi(n, l, w, f)   -- esit aralikli n platform
            for i = 1, n do local s, y = 60 * i / (n + 1), KH * i / (n + 1); if not (f and f(i, s, y)) then pad(s, y, l, w, i % 2 == 0 and col2 or col) end end
        end
        local function kisa(l) return l * (1 - 0.18 * kd) end
        local KAT = {
            serit = function() dizi(7, kisa(5.6), 6); if tuz then for i = 1, 7 do fr(60 * i / 8, KH * i / 8); neon(0, 0.45, 0, 0.5, 0.9, 6) end end end,
            ince = function()
                for g = 0, 1 do local s0, y0 = g * 30, g * 15
                    local function kiris(s1, y1, s2, y2) local L, a = math.sqrt((s2 - s1) ^ 2 + (y2 - y1) ^ 2), math.deg(math.atan2(y2 - y1, s2 - s1)); fr(s0 + (s1 + s2) / 2, y0 + (y1 + y2) / 2); Y.add(0, -0.35, 0, L, 0.7, 1.9 - 0.5 * kd, col, RZ(a)); kt[#kt + 1] = {s = s0 + s1, y = y0 + y1, l = 0.6, e = s0 + s2, ey = y0 + y2} end
                    kiris(5, 1.5, 14, 5.5); pad(s0 + 17.5, y0 + 8, 3, 3, col2); kiris(20.5, 9.2, 26, 12); if g == 0 then pad(30, 15, 5, 5, col2) end
                end
            end,
            kol = function()
                dizi(7, kisa(4.8), 5)
                if tuz then for q, i in ipairs({2, 4, 6}) do local y = KH * i / 8 + 1.1; Y.T = T0; local k = Y.har(0, y, 0, {w = (q % 2 == 0 and 1 or -1) * (34 + 22 * kd), r = 110}); Y.add(0, y, 0, 3, 2, 3, KY, RY(45), {k = k}); for _, u in ipairs({1, -1}) do neon(u * 11, y, 0, 19.4, 0.9, 0.9, nil, k); Y.add(u * 3, y, 0, 4, 1.4, 1.5, MT, nil, {k = k}) end end end
            end,
            bicak = function()
                dizi(7, kisa(4.4), 5)
                if tuz then for q, i in ipairs({1.5, 3.5, 5.5}) do fr(60 * i / 8, KH * i / 8 + 3.6); local k = Y.har(0, 0, 0, {a = {1, 0, 0}, w = (q % 2 == 0 and 1 or -1) * (80 + 45 * kd), r = 110}); Y.add(0, 0, 0, 1, 1.8, 1.8, KY, nil, {k = k}); for _, a in ipairs({0, 90}) do neon(0, 0, 0, 0.5, 9, 0.8, RX(a), k) end end end
            end,
            kayan = function()
                dizi(7, 5 - 0.6 * kd, 5, function(i, s, y) if i % 2 == 0 then fr(s, y); local k = Y.har(0, 0, 0, {e = {0, 0, 5 + 2 * kd}, s = 4.4 - 1.2 * kd, f = i * 0.17, r = 110}); pad(s, y, 5 - 0.6 * kd, 5, col2, {k = k}); Y.add(0, -1.2, 0, 2.4, 0.6, 2.4, KY, nil, {k = k}); return true end end)
            end,
            kaybolan = function()
                dizi(9, 4.4 - 0.5 * kd, 4.6, function(i, s, y) if i % 2 == 0 then fr(s, y); local a = 3 - 0.8 * kd
                    local k = Y.har(0, 0, 0, {lp = 1, r = 110, k = i % 4 == 0 and {{0, 0, -14, 0, 0}, {1.1, 0, -14, 0, 0}, {1.6, 0, 0, 0, 0}, {1.6 + a, 0, 0, 0, 0}, {1.7 + a, 0, 0.3, 0, 0}, {1.8 + a, 0, 0, 0, 0}, {2.3 + a, 0, -14, 0, 0}} or {{0, 0, 0, 0, 0}, {a, 0, 0, 0, 0}, {a + 0.1, 0, 0.3, 0, 0}, {a + 0.2, 0, 0, 0, 0}, {a + 0.7, 0, -14, 0, 0}, {a + 1.8, 0, -14, 0, 0}, {a + 2.3, 0, 0, 0, 0}}})
                    pad(s, y, 4.4 - 0.5 * kd, 4.6, {250, 250, 255}, {k = k}); Y.add(0, -0.1, 0, 3, 0.4, 3, col, nil, {k = k}); return true end end)
            end,
            gecit = function() dizi(7, 6, 5); for i = 2, 6, 2 do fr(60 * i / 8, KH * i / 8); for _, u in ipairs({1, -1}) do Y.add(0, 3.6, u * 2.9, 1.4, 8.2, 0.8, KY) end; Y.add(0, 7.9, 0, 1.8, 0.6, 7, MT); if tuz then neon(0, 6.7, 0, 2.6 + kd, 0.9, 5) end end end,
            lazer = function()
                dizi(7, 6, 5); for q, i in ipairs({2, 4, 6}) do fr(60 * i / 8, KH * i / 8); for _, u in ipairs({1, -1}) do Y.add(0, 3.4, u * 3, 1, 8.8, 0.9, KY); Y.add(0, 8.1, u * 3, 1.5, 0.6, 1.3, SR_) end
                    if tuz then local k = Y.har(0, 3.6, 0, {e = {0, 2.7, 0}, s = 3.2 - 0.9 * kd, f = q * 0.3, r = 110}); neon(0, 3.6, 0, 0.35, 0.35, 5, nil, k); for _, u in ipairs({1, -1}) do Y.add(0, 3.6, u * 2.45, 0.9, 1, 0.3, MT, nil, {k = k}) end end end
            end,
            duvar = function() dizi(7, 4.8, 6.6); for i = 1, 7 do fr(60 * i / 8, KH * i / 8); if i ~= 4 then local u = i % 2 == 0 and 1 or -1; Y.add(0, 3.6, u * 0.95, 0.8, 7.2, 4.7, col2); if tuz then neon(0, 7.6, u * 0.95, 0.9, 0.8, 4.7) end end end end,
            basamak = function()
                for i = 1, 13 do local s, y = 60 * i / 14, KH * i / 14; local z = i == 7 and 0 or i % 2 == 0 and 1.7 or -1.7; fr(s, y); local w = i == 7 and 3.4 or 2.5 - 0.4 * kd; Y.add(0, -0.45, z, w, 0.9, w, i % 2 == 0 and col2 or col); kt[#kt + 1] = {s = s, y = y, l = w, z = z}
                    if tuz and i % 3 == 2 and i ~= 7 then neon(0, 1, z - (z > 0 and 1 or -1) * 3, 1, 2, 1) ; Y.add(0, -0.45, z - (z > 0 and 1 or -1) * 2.4, 1.2, 0.9, 3, KY) end end
            end,
            ayrim = function()
                dizi(9, 4.6, 5)   -- uzun ama kolay
                local h = {{-15, 3.7, -8}, {-15, 7.4, -1}, {-14, 11.2, 6}, {-7, 15, 7}, {0, 19, 7}, {7, 23, 7}}
                for i, e in ipairs(h) do Y.T = T0; local x, z = e[1], e[3]; if ayna then x, z = z, x end Y.add(x, e[2] - 0.5, z, 2.6, 1, 2.6, {250, 250, 255}); if tuz then Y.add(x, e[2] - 1.3, z, 1.2, 0.6, 1.2, nk, nil, {n = NE}) end end
            end,
            silindir = function()
                dizi(9, kisa(5), 5); if not tuz then return end
                Y.T = T0; local k = Y.har(0, 15, 0, {w = R.i(0, 1) == 1 and 26 + 16 * kd or -26 - 16 * kd, r = 110}); for q = 0, 3 do Y.add(0, 15, 0, 9, 27, 3.7, KY, RY(q * 45), {k = k}) end
                for q, i in ipairs({2, 4, 6, 8}) do local a = RY(q * 90 + 45); local v = a * V(12, 0, 0); neon(v.X, KH * i / 10 + 1.1, v.Z, 16.5, 1, 0.9, a, k) end
                for _, y in ipairs({3, 15, 27}) do Y.add(0, y, 0, 8.2, 1, 8.2, SR_, RY(22), {k = k}) end
            end,
            kopru = function()
                for g = 0, 1 do local s0, y0 = g * 30, g * 15
                    fr(s0 + 13, y0 + 4.5); local an = math.deg(math.atan2(7, 16)); local L = math.sqrt(16 * 16 + 49)
                    local F1 = Y.T; Y.T = F1 * RZ(an); local k = Y.har(0, 0, 0, {a = {1, 0, 0}, g = 11 + 7 * kd, s = 3.6, f = g * 0.4, r = 110})
                    Y.add(0, -0.4, 0, L, 0.6, 4.6, {150, 104, 62}, nil, {k = k}); for q = -3, 3 do Y.add(q * 2.35, -0.38, 0, 0.35, 0.7, 4.9, {104, 70, 42}, nil, {k = k}) end
                    kt[#kt + 1] = {s = s0 + 5, y = y0 + 1, l = 0.6, e = s0 + 21, ey = y0 + 8}
                    pad(s0 + 24, y0 + 11.3, 3.4, 4, col2); if g == 0 then pad(30, 15, 5, 5, col2) end
                end
            end,
            kup = function() dizi(7, 5.6, 6.4); if tuz then for i = 1, 7 do if i ~= 4 then local u = R.i(0, 1) == 1 and 1 or -1; fr(60 * i / 8, KH * i / 8); neon(R.i(-1, 1) * 0.8, 1.4, u * 1.75, 2.8, 2.8, 2.8, RY(R.i(0, 3) * 15)) end end end end,
        }
        local KOLAY, ZOR = {"serit", "gecit", "duvar", "kup", "kayan", "basamak", "ince", "ayrim"}, {"kol", "bicak", "kaybolan", "lazer", "silindir", "kopru"}
        -- sira: ayni tur arka arkaya gelmez; yukari ciktikca zor katlar artar
        local tk, tz, son = {}, {}, nil
        local function cek(l, src) if #l == 0 then for _, a in ipairs(R.mix(src)) do l[#l + 1] = a end if l[#l] == son and #l > 1 then l[#l], l[1] = l[1], l[#l] end end return table.remove(l) end
        for i = 0, N - 1 do
            T0 = CFrame.new(0, i * KH, 0) * RY(180 * (i % 2)); kd = (N == 6 and 0.35 or 1) * i / (N - 1)
            col = KRENK[(i * 3 + seed) % #KRENK + 1]; col2 = koyu(col, 0.78); nk = NK[(i + seed) % 4 + 1]; kt = {}
            if abs(nk[1] - col[1]) + abs(nk[2] - col[2]) + abs(nk[3] - col[3]) < 190 then nk = NK[(i + seed + 1) % 4 + 1] end
            local nm = R.f() < 0.25 + 0.4 * i / N and cek(tz, ZOR) or cek(tk, KOLAY); if nm == son then nm = cek(tk, KOLAY) end
            son = nm; P.ad[i + 1] = nm
            Y.T = T0; if i > 0 then Y.add(-15, -0.5, -15, 7, 1, 7, {245, 245, 250}); Y.add(-15, 0.02, -15, 4, 0.1, 4, col) end
            KAT[nm]()
            kt.n = nm; P.yol[i + 1] = kt
            -- iskelet: dort direk + kat kusagi
            Y.T = T0; for _, a in ipairs({1, -1}) do for _, b in ipairs({1, -1}) do Y.add(a * 22.5, KH / 2 - 0.5, b * 22.5, 1.3, KH, 1.3, koyu(col, 0.55)) end Y.add(a * 22.5, 0, 0, 0.8, 0.8, 43.6, col); Y.add(0, 0, a * 22.5, 43.6, 0.8, 0.8, col) end
            if i > 0 and i % 5 == 0 then   -- kayit katı: yan platform + portal (esi en altta, kapi arkasinda)
                Y.add(-26, -0.5, -20, 15, 1, 16, {60, 190, 100}); local c = CPR[(#P.cp) % 3 + 1]; Y.add(-31, 6.9, -20, 13.4, 13.2, 1.8, c, RY(90), {n = PO}); for _, u in ipairs({1, -1}) do Y.add(-31, 7, -20 + u * 7.6, 1.2, 14, 1.2, SR_) end
                P.cp[#P.cp + 1] = {F = T0 * CFrame.new(-26, 0, -20), kat = i, c = c}
            end
        end
        -- zemin
        Y.T = I0; for a = 0, 1 do for b = 0, 1 do Y.add(-25 + a * 50, -1.1, -25 + b * 50, 50, 1, 50, (a + b) % 2 == 0 and {54, 58, 72} or {66, 70, 86}) end end
        Y.add(-15, -0.3, -15, 7, 0.6, 7, {245, 245, 250}); for _, u in ipairs({1, -1}) do Y.add(u * 49.5, 0.4, 0, 1, 2, 100, SR_); Y.add(0, 0.4, u * 49.5, 98, 2, 1, SR_) end
        for i, c in ipairs(P.cp) do local x = (i - (#P.cp + 1) / 2) * 17; Y.add(x, 6.3, -42, 13.4, 13.2, 1.8, c.c, nil, {n = PO}); for _, u in ipairs({1, -1}) do Y.add(x + u * 7.7, 6.6, -41, 1.4, 14.4, 3.4, KY) end Y.add(x, 14.3, -41, 16.8, 1, 3.4, SR_)
            local k = Y.har(x, 6.4, -39.9, {u = 1}); Y.add(x, 6.4, -39.9, 13.8, 13.6, 0.7, {90, 96, 116}, nil, {k = k}); Y.add(x, 6.4, -39.4, 5, 5, 0.5, c.c, RZ(45), {k = k}); P.kapi[i] = k end
        -- tepe
        T0 = CFrame.new(0, N * KH, 0) * RY(180 * (N % 2)); Y.T = T0
        Y.add(-15, -0.5, -15, 8, 1, 8, {245, 245, 250}); Y.add(4.5, -0.5, 4.5, 31, 1, 31, {250, 205, 70})
        for _, u in ipairs({1, -1}) do Y.add(4.5 + u * 15, 0.5, 4.5, 0.8, 1, 30.8, {255, 240, 120}, nil, {n = NE}) end Y.add(4.5, 0.5, 19.5, 29.2, 1, 0.8, {255, 240, 120}, nil, {n = NE})
        for _, e in ipairs({{0.7, 8, 1.4, KY}, {1.9, 5.5, 1, MT}, {4, 1.8, 3.4, SR_}, {6.2, 4.4, 1, SR_}, {8.8, 6.4, 4.4, SR_}, {11.4, 7.4, 0.8, {255, 235, 140}}}) do Y.add(8, e[1], 8, e[2], e[3], e[2], e[4]); Y.add(8, e[1], 8, e[2], e[3], e[2], e[4], RY(45)) end
        for _, u in ipairs({1, -1}) do Y.add(8 + u * 4.6, 9, 8, 0.8, 3.6, 0.9, SR_); Y.add(8 + u * 4, 10.6, 8, 1.8, 0.8, 0.9, SR_); Y.add(8 + u * 4, 7.4, 8, 1.8, 0.8, 0.9, SR_) end
        P.tepe = T0 * CFrame.new(4.5, 0, 4.5); P.seed = seed
        return {blocks = Y.b, har = Y.h, gir = {-15, 2, -30}, oyun = P, yolu = N}
    end
    -- boy: "b" 18x18 | "d" 40x40 | "k" 2 kat 34x34. sec: 3 bulmaca adi. Donus: yapi verisi + oyun verisi
    D.labUret = function(boy, tuz, seed, sec, kal)   -- kal: "K" kaliteli gorunus; yoksa eski (sade)
        KAL = (kal or ""):sub(1, 1) == "K"
        if boy:sub(1, 1) == "t" then return kuleUret(boy, tuz, seed) end
        for t = 0, 5 do
            local Y = yapi(); local P = {odalar = {}, sec = sec, boy = boy, tuz = tuz, H = 54, tavan = not (kal or 'K'):find('A'), cuk = {}, hub = {}, kat = {}, can = {}, mt = {}, yak = {}, rn = 0, cs = seed % 4}
            P.renk = function()   -- her portal ciftine ayri renk
                P.rn = P.rn + 1; local h = (P.rn * 0.381966) % 1 * 6; local v = P.rn % 3 == 0 and 150 or P.rn % 3 == 1 and 235 or 195; local f = h % 1; local a, b = floor(v * (1 - 0.8 * f)), floor(v * (0.2 + 0.8 * f)); local z = floor(v * 0.2)
                local i = floor(h); P.sonRenk = i == 0 and {v, b, z} or i == 1 and {a, v, z} or i == 2 and {z, v, b} or i == 3 and {z, a, v} or i == 4 and {b, z, v} or {v, z, a}
                return P.sonRenk
            end
            P.top = function(y, x0, y0, z0, k, g)
                local T0 = y.T; local r = g * 0.734; y.T = T0 * CFrame.new(x0 * y.S, y0 * y.S, z0 * y.S)
                if KAL then
                    for _, q in ipairs({I0, RY(45), RX(45), RZ(45)}) do y.add(0, 0, 0, g, g, g, KY, q, {k = k}) end
                    for q = 0, 3 do y.add(0, 0, 0, g * 1.5, g * 0.16, g * 0.62, MT, RY(q * 45), {k = k}); y.add(0, 0, 0, g * 1.53, 0.35, g * 0.634, {255, 90, 30}, RY(q * 45), {k = k, n = NE}) end
                    local function dk(q) local v = q * V(0, r - 0.1, 0); y.add(v.X, v.Y, v.Z, 1.7, 1, 1.7, MT, q, {k = k}); v = q * V(0, r + 0.9, 0); y.add(v.X, v.Y, v.Z, 0.95, 1.6, 0.95, AC, q, {k = k}); v = q * V(0, r + 1.9, 0); y.add(v.X, v.Y, v.Z, 0.45, 0.9, 0.45, KZ, q, {k = k}) end
                    for _, q in ipairs({I0, RZ(90), RZ(-90), RZ(180), RX(90), RX(-90)}) do dk(q) end
                    for a = 0, 3 do for _, q in ipairs({54.7, 125.3}) do dk(RY(45 + a * 90) * RX(q)) end end
                    y.T = T0; return
                end
                for _, q in ipairs({I0, RY(45), RX(45), RZ(45)}) do y.add(0, 0, 0, g, g, g, KD, q, {k = k}) end
                for _, q in ipairs({I0, RZ(90), RZ(-90), RZ(180), RX(90), RX(-90)}) do local v = q * V(0, r + 0.4, 0); y.add(v.X, v.Y, v.Z, 0.9, 2.8, 0.9, {210, 40, 40}, q, {k = k}) end
                for a = 0, 3 do for _, s in ipairs({1, -1}) do local q = RY(45 + a * 90) * RX(s > 0 and 54.7 or 125.3); local v = q * V(0, r + 0.4, 0); y.add(v.X, v.Y, v.Z, 0.9, 2.8, 0.9, {210, 40, 40}, q, {k = k}) end end
                y.T = T0
            end
            local s0, ok = seed + t * 104729, nil
            -- temalar: baslangic buz; her kurulumda baska siralama
            local tl = rng(s0 + 77).mix({2, 3, 4, 5, 6, 7, 8}); table.insert(tl, 1, 1)
            if boy == "k" then
                local N, C, H, F2 = 28, 36, 54, 118; P.H, P.F2, P.C, P.N = H, F2, C, N
                P.cukN = 7   -- iki kata 7'ser delik
                ok = kat(Y, P, N, C, H, 1, 0.5, s0, 1, qs("k1", {tm = {tl[1], tl[2], tl[3], tl[4]}, czon = {0, 1, 2, 3}, odalar = {{20, 6}}, cp = {0.55}, tuzak = tuz}), 0, 28)
                P.cukN = 7
                ok = ok and kat(Y, P, N, C, H, 1, 0.5, s0 + 500, 2, qs("k2", {tm = {tl[5], tl[6], tl[7], tl[8]}, czon = {0, 1, 2, 3}, odalar = {{6, 20}, {20, 5}}, cp = {0.35, 0.7}, tuzak = tuz}), F2, 28)
                if ok then   -- merdiven odasi: donerek cikan rampa + asansor
                    local g = N * C / 2 - C; Y.T = CFrame.new(g, 0, g); Y.S = 1; local e = C - 5.2; local pt = {{-e, -e}, {e, -e}, {e, e}, {-e, e}, {-e, -e}}
                    for i = 1, 4 do
                        local a, b = pt[i], pt[i + 1]; local ux, uz = b[1] - a[1], b[2] - a[2]; local L0 = math.sqrt(ux * ux + uz * uz); ux, uz = ux / L0, uz / L0
                        local h0, h1, L = (i - 1) * F2 / 4, i * F2 / 4, L0 - 10; local an = math.atan2(h1 - h0, L)
                        Y.add((a[1] + b[1]) / 2, (h0 + h1) / 2 - 0.5, (a[2] + b[2]) / 2, L / cos(an) + 0.6, 1, 9.6, {170, 140, 100}, CFrame.Angles(0, math.atan2(-uz, ux), 0) * CFrame.Angles(0, 0, an))
                        if i < 4 then Y.add(b[1], h1 - 0.5, b[2], 10, 1, 10, {200, 170, 120}); Y.add(b[1], (h1 - 1) / 2, b[2], 1.6, h1 - 1.2, 1.6, {96, 84, 76}) end
                    end
                    Y.add(0, F2 - 0.2, -C + 5.4, 2 * C - 0.6, 0.4, 10.4, ZEM[4]); Y.add(0, F2 - 0.2, -C + 15.3, 14, 0.4, 9.6, ZEM[4])
                    local zf = -C + 20.3; local k = Y.har(0, 0.5, zf + 7, {k = {{0, 0, 0, 0, 0}, {3, 0, 0, 0, 0}, {11, 0, F2 - 0.9, 0, 0}, {15, 0, F2 - 0.9, 0, 0}, {23, 0, 0, 0, 0}}, lp = 1, r = 120})
                    Y.add(0, 0.55, zf + 7, 13, 0.7, 12.6, {80, 200, 230}, nil, {k = k}); for _, s in ipairs({1, -1}) do Y.add(s * 6, 2.4, zf + 7, 0.6, 3.2, 12.6, {230, 230, 236}, nil, {k = k}) end
                    P.mer = {g, g, C}
                end
            else
                local N = boy == "d" and 30 or 14; P.C, P.N = 36, N
                local od = boy == "d" and {{22, 5}, {5, 22}, {23, 23}} or {{10, 2}, {2, 10}, {10, 10}}
                ok = kat(Y, P, N, 36, 54, 1, 0.5, s0, 0, qs(boy, {tm = tl, czon = {0, 1, 2, 3, 4, 5, 6, 7}, odalar = od, cp = {0.3, 0.55, 0.8}, tuzak = tuz}), 0, 62)
            end
            if ok and #P.odalar == 3 and (not P.odalar[1].g3 or P.odalar[1].ip == 3) and (not P.odalar[2].g3 or P.odalar[2].ip == 3) and (not P.odalar[3].g3 or P.odalar[3].ip == 3) then
                P.top = nil; P.seed = seed; P.mk = Y.mk
                do local q = P.N * P.C / 2; local a = 2 * q + 40; Y.T = CFrame.new(); Y.S = 1; P.tab = -44
                    local n = math.ceil(a / 140); local w = a / n; for i = 0, n - 1 do for j = 0, n - 1 do Y.add((i + 0.5) * w - a / 2, P.tab - 0.6, (j + 0.5) * w - a / 2, w, 1.2, w, (i + j) % 2 == 0 and {26, 24, 36} or {34, 30, 48}) end; for r = 0, 3 do Y.T = RY(r * 90); Y.add((i + 0.5) * w - a / 2, P.tab + 5, a / 2 - 0.5, w, 10, 1, {44, 40, 62}) end; Y.T = CFrame.new() end; Y.T = CFrame.new() end
                donus(Y, P, tuz)
                local g = P.bas.Position
                return {blocks = Y.b, har = Y.h, gir = {g.X, g.Y, g.Z}, oyun = P, yolu = ok}
            end
        end
        return nil
    end
    -- 3 bulmaca: bir onceki kurulumdakiler haric
    D.labSec = function(son, seed)
        local yok, l = {}, {}; for _, a in ipairs(son or {}) do yok[a] = true end
        for _, a in ipairs(BSIRA) do if not yok[a] then l[#l + 1] = a end end
        l = rng(seed).mix(l); local r, t = {}, {}
        for _, a in ipairs(l) do if #r < 3 and not t[BTUR[a]] then t[BTUR[a]] = true; r[#r + 1] = a end end
        return r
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
    -- TUZAK AYARI bolmesi (MAP sekmesi)
    D.labPanel = function(par, o)
        local w = Instance.new("Frame", par); w.Size = UDim2.new(1, 0, 0, 24 + #AS * 25); w.LayoutOrder = o; w.BackgroundColor3 = Color3.fromRGB(28, 29, 37); w.BorderSizePixel = 0; corner(w, UDim.new(0, 8))
        local function el(cls, x, y, wd, h, txt, c) local e = Instance.new(cls, w); e.Position = UDim2.new(x, 0, 0, y); e.Size = UDim2.new(wd, 0, 0, h); e.Font = Enum.Font.GothamBold; e.TextSize = 11; e.TextColor3 = Color3.new(1, 1, 1); e.Text = txt; e.BorderSizePixel = 0; if c then e.BackgroundColor3 = c; corner(e, UDim.new(0, 5)) else e.BackgroundTransparency = 1 end return e end
        el("TextLabel", 0.03, 3, 0.94, 18, L("TUZAK AYARI", "TRAP SETTINGS", "AJUSTES DE TRAMPAS")).TextXAlignment = Enum.TextXAlignment.Left
        for i, a in ipairs(AS) do
            local y = 22 + (i - 1) * 25
            el("TextLabel", 0.03, y, 0.5, 22, L(a[2][1], a[2][2], a[2][3])).TextXAlignment = Enum.TextXAlignment.Left
            local v = el("TextLabel", 0.67, y, 0.18, 22, "")
            local function show() v.Text = string.format("%g", math.floor(AY[a[1]] * 100 + 0.5) / 100) end
            local function ad(s) return function() AY[a[1]] = math.clamp(AY[a[1]] + s * a[3], a[4], a[5]); show(); kaydet() end end
            el("TextButton", 0.54, y, 0.12, 21, "-", Color3.fromRGB(50, 80, 130)).MouseButton1Click:Connect(ad(-1))
            el("TextButton", 0.86, y, 0.12, 21, "+", Color3.fromRGB(50, 80, 130)).MouseButton1Click:Connect(ad(1))
            show()
        end
        return w
    end
    local function yawCF(p, d) return CFrame.new(p) * CFrame.Angles(0, math.atan2(-d.X, -d.Z), 0) end
    -- M: hareket, P: labirent verisi, W: labirentin dunyadaki yeri
    -- ===== KULE OYUNU: sure, kat, kayit kapisi, neona degince savrulma (sadece kendi karakterin, isinlama yok) =====
    local function kuleOyun(M, P, W, o)
        local G = {M = M, P = P, Wi = W:Inverse(), by = {}, dus = 0, kat = 0, enk = 0, cp = {}}
        for _, it in ipairs(M.its) do G.by[it.k] = it end
        local w = Instance.new("Frame", gui); w.Size = UDim2.new(0, 250, 0, 58); w.Position = UDim2.new(0.5, -125, 0, 64); w.BackgroundColor3 = Color3.fromRGB(24, 25, 33); w.BackgroundTransparency = 0.15; w.BorderSizePixel = 0; corner(w, UDim.new(0, 10))
        local function yz(y, h, sz) local t = Instance.new("TextLabel", w); t.BackgroundTransparency = 1; t.Position = UDim2.new(0, 10, 0, y); t.Size = UDim2.new(1, -96, 0, h); t.Font = Enum.Font.GothamBold; t.TextSize = sz; t.TextColor3 = Color3.new(1, 1, 1); t.TextXAlignment = Enum.TextXAlignment.Left; t.Text = ""; return t end
        local a, b = yz(6, 22, 15), yz(30, 20, 11); b.TextColor3 = Color3.fromRGB(190, 195, 210)
        local x = Instance.new("TextButton", w); x.Size = UDim2.new(0, 78, 0, 40); x.Position = UDim2.new(1, -86, 0, 9); x.BorderSizePixel = 0; x.Font = Enum.Font.GothamBold; x.TextSize = 11; x.TextColor3 = Color3.new(1, 1, 1); corner(x, UDim.new(0, 8))
        x.MouseButton1Click:Connect(function() D.mvPause() end)
        local function yaz(t, s) G.msg = t; G.msgT = os.clock() + (s or 4) end
        local NB = {}; for _, i in ipairs(P.nb) do local m = o.c and o.c[i]; local pp = m and m:FindFirstChild("PPart"); if pp then NB[#NB + 1] = pp end end
        log(string.format("KULE | %d kat | %s | hasar veren neon %d/%d", P.N, table.concat(P.ad, ", "), #NB, #P.nb))
        G.temas = function() end; G.yakala = function() end; G.kare = function() end
        G.tik = function(now, dt)
            local me = M.me
            -- kayit katina (kim olursa) varildi: alttaki kapi acilir
            for i, c in ipairs(P.cp) do if not G.cp[i] then local F = (W * c.F):Inverse(); for _, q in ipairs(M.pp) do local l = F * q.r.Position; if abs(l.X) < 9 and abs(l.Z) < 9 and l.Y > 0 and l.Y < 9 then
                G.cp[i] = true; local it = G.by[P.kapi[i]]; if it then it.mt = {f = it.mo or {0, 0, 0, 0}, g = {0, -15, 0, 0}, t = 0, s = 2} end
                log("KULE | kayit " .. i .. " (kat " .. c.kat .. ") acildi: alttaki kapi indi"); yaz(L("Kay\u{0131}t a\u{00E7}\u{0131}ld\u{0131}! D\u{00FC}\u{015F}ersen alttaki portala gir", "Checkpoint! If you fall, use the portal below", "\u{00A1}Punto! Si caes, usa el portal de abajo"), 5) break end end end end
            -- tepe: ilk varan olunca sure iki kat akar
            local TF = (W * P.tepe):Inverse()
            for _, q in ipairs(M.pp) do local l = TF * q.r.Position; if abs(l.X) < 15 and abs(l.Z) < 15 and l.Y > 0 and l.Y < 14 then
                if not G.hiz and G.t0 then G.hiz = now; G.ilk = q.p.Name; log("KULE | tepeye ilk varan: " .. q.p.Name .. " " .. sureYaz(now - G.t0)); yaz(q.p.Name .. L(" tepeye vard\u{0131}! S\u{00FC}re 2 kat h\u{0131}zl\u{0131}", " reached the top! Time x2", " lleg\u{00F3} arriba! Tiempo x2"), 6) end
                if me and q.p == me.p and G.t0 and not G.bit then G.bit = now - G.t0; local ky = P.boy .. (P.tuz and "" or "0"); if not REK[ky] or G.bit < REK[ky] then REK[ky] = G.bit; kaydet() end; yaz(L("TEBR\u{0130}KLER! S\u{00FC}ren ", "WELL DONE! Time ", "\u{00A1}BIEN! Tiempo ") .. sureYaz(G.bit), 10) end
            end end
            if G.t0 and not G.bit and P.sure - (now - G.t0) - (G.hiz and now - G.hiz or 0) <= 0 then G.t0 = nil; G.hiz = nil; G.enk = 0; yaz(L("S\u{00FC}re bitti! A\u{015F}a\u{011F}\u{0131}dan yeniden ba\u{015F}la", "Time is up! Start again from the bottom", "\u{00A1}Tiempo! Empieza de nuevo"), 6) end
            if not me or D.run then return end
            local l = G.Wi * me.r.Position
            if abs(l.X) > 60 or abs(l.Z) > 60 then return end
            local k = math.max(0, math.min(P.N, floor((l.Y - 1) / 30))); G.kat = k
            if l.Y > 5 and not G.t0 then G.t0 = now; G.bit = nil end
            if k > G.enk then G.enk = k end
            if l.Y < 4 then if G.enk > 0 and G.yuk then G.dus = G.dus + 1; if G.bit then G.t0 = nil; G.hiz = nil end end G.yuk = nil elseif l.Y > 12 then G.yuk = true end
            if P.tuz and now > (G.scd or 0) then
                for _, pp in ipairs(NB) do local c = pp.Parent and pp.CFrame; if c and abs(c.Position.Y - me.r.Position.Y) < 14 and (c.Position - me.r.Position).Magnitude < pp.Size.Magnitude / 2 + 5 then
                    local v, z = c:PointToObjectSpace(me.r.Position), pp.Size   -- govde: +-1 yan, 3 asagi 2 yukari
                    local up = c:VectorToObjectSpace(Vector3.new(0, 1, 0)); v = v - up * 0.5
                    if abs(v.X) < z.X / 2 + 0.8 + abs(up.X) * 1.7 and abs(v.Y) < z.Y / 2 + 0.8 + abs(up.Y) * 1.7 and abs(v.Z) < z.Z / 2 + 0.8 + abs(up.Z) * 1.7 then
                        G.scd = now + 1.2; local d = Vector3.new(l.X, 0, l.Z); d = d.Magnitude > 1 and W:VectorToWorldSpace(d.Unit) or Vector3.new(1, 0, 0)   -- kuleden disari dogru
                        local h = me.h; pcall(function() h.PlatformStand = true end); me.r.AssemblyLinearVelocity = d * 55 + Vector3.new(0, 25, 0)
                        task.delay(0.7, function() pcall(function() h.PlatformStand = false end) end); yaz(L("Neona de\u{011F}din!", "You touched the neon!", "\u{00A1}Tocaste el ne\u{00F3}n!"), 2) break
                    end
                end end
            end
        end
        G.ciz = function(now)
            local kl = G.bit and G.bit or G.t0 and math.max(0, P.sure - (now - G.t0) - (G.hiz and now - G.hiz or 0)) or P.sure
            a.Text = sureYaz(kl) .. (G.hiz and not G.bit and " x2" or "") .. L("   kat ", "   floor ", "   piso ") .. G.kat .. "/" .. P.N; local rk = REK[P.boy .. (P.tuz and "" or "0")]
            b.Text = M.pau and L("Durdu", "Paused", "En pausa") or now < (G.msgT or 0) and G.msg or L("d\u{00FC}\u{015F}me ", "falls ", "ca\u{00ED}das ") .. G.dus .. (rk and L("  rekor ", "  record ", "  r\u{00E9}cord ") .. sureYaz(rk) or "")
            x.Text = M.pau and L("DEVAM", "RESUME", "SEGUIR") or L("DURDUR", "PAUSE", "PARAR"); x.BackgroundColor3 = M.pau and Color3.fromRGB(45, 120, 70) or Color3.fromRGB(150, 55, 55)
        end
        pcall(GENV.MRLUK_DRAG, w, "kule")
        G.son = function() pcall(function() w:Destroy() end) end
        return G
    end
    local function oyunKur(M, P, W, o)
        if P.kule then return kuleOyun(M, P, W, o) end
        if P.oy then local f = D.oyunlar and D.oyunlar[P.oy]; if not f then error("oyun parcasi yok: " .. tostring(P.oy)) end return f(M, P, W, o) end
        local G = {M = M, P = P, W = W, Wi = W:Inverse(), by = {}, cp = 0, dus = 0, kn = 0, ku = {}, kac = {}, uc = {}}
        local yari = P.N * P.C / 2
        for _, it in ipairs(M.its) do G.by[it.k] = it end
        local function yok(k) return not (k and G.by[k]) end
        G.to = function(k, x, y, z, d, s, cb, lin)
            local it = G.by[k]; if not it then if cb then task.delay(s, cb) end return end
            it.mo = it.mo or {0, 0, 0, 0}; local S = it.e.S or 1; x, y, z = x * S, y * S, z * S   -- parca kendi olcusuyle
            it.mt = {f = {it.mo[1], it.mo[2], it.mo[3], it.mo[4]}, g = {x, y, z, d}, t = 0, s = math.max(s, 0.02), cb = cb, lin = lin}
        end
        -- dunya hedefi: yer yumusak, yon hemen
        G.git = function(k, cf, s, cb) local it = G.by[k]; if not it then if cb then task.delay(s, cb) end return end; it.wt = {a = (it.wc or it.A).Position, b = cf, t = 0, s = math.max(s, 0.02), cb = cb} end
        local function yaz(t, sn) G.msg = t; G.msgT = os.clock() + (sn or 4) end
        -- script karakteri ASLA isinlamaz / tasimaz: sadece haber verir, dusmeyi sayar
        G.haber = function(why, say)
            local now = os.clock(); if now < (G.bcd or 0) then return end
            G.bcd = now + 2; if say then G.dus = G.dus + 1 end
            G.uc[Players.LocalPlayer] = nil; if why then yaz(why, 4) end
        end
        -- blok rengi: kendi ekraninda hemen, sunucuda toplu (0.5 sn'de en cok bir istek)
        G.bq = {}
        G.renkle = function(m, c)
            local pp = m and m.Parent and m:FindFirstChild("PPart"); if not pp then return end
            local r = Color3.fromRGB(c[1], c[2], c[3])
            pcall(function() for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") then q.Color = r end end end)
            G.bq[m] = r; G.bt = G.bt or os.clock()
        end
        G.boyaGonder = function(now)
            if not G.bt or now - G.bt < 0.5 or G.bis or A.busy or D.run then return end
            local l = {}; for m, r in pairs(G.bq) do if m.Parent then l[#l + 1] = {m, r} end end
            G.bq = {}; G.bt = nil; if #l == 0 then return end
            G.bis = true
            task.spawn(function() pcall(function() local h = hand(); ensure("PaintingTool"); local rf = rfOf("PaintingTool"); if rf then rf:InvokeServer(l) end; park(h) end); G.bis = nil end)
        end
        G.parla = function(k, c)   -- parcanin neonlari: c rengi; nil = eski rengi
            local it = G.by[k]; if not it then return end
            local ky = c and table.concat(c, ",") or "-"; if (it.pk or "-") == ky then return end; it.pk = ky
            for _, p in ipairs(it.P) do local m = p.pp and p.pp.Parent; if m and m.Name == "NeonBlock" then
                if not p.c0 then local q = p.pp.Color; p.c0 = {math.floor(q.R * 255 + 0.5), math.floor(q.G * 255 + 0.5), math.floor(q.B * 255 + 0.5)} end
                G.renkle(m, c or p.c0)
            end end
        end
        G.oc = o.c; G.yaz_ = yaz
        G.lamba = function(O, i, on) O.ly = O.ly or {}; if O.lm and O.lm[i] and (O.ly[i] or false) ~= on then O.ly[i] = on; G.to(O.lm[i], 0, 0, on and -2.7 or 0, 0, 0.2) end end
        G.yanlis = function(O) for _, q in ipairs(O.pl or {}) do if q.p == Players.LocalPlayer then G.kirmizi = os.clock(); yaz(L("Yanl\u{0131}\u{015F}! Ba\u{015F}tan dene", "Wrong! Try again", "\u{00A1}Mal! Otra vez"), 2.5) end end end
        -- aktarma portalinin rengi: 0 baslangic, 1.. kayit noktasi. Butun tuzaklar oraya atar
        G.boya = function(i)
            local m = o.c and o.c[P.akt]; local c = D.portalRenk[i + 1]
            if not (m and m.Parent and c) then log("LABIRENT | aktarma portali yok, renk degismedi") return end
            task.spawn(function()
                local ok, e = pcall(function()
                    if A.busy then waitFor(function() return not A.busy end, 60) end
                    local h = hand(); ensure("PaintingTool"); local rf = rfOf("PaintingTool"); if rf then rf:InvokeServer({{m, Color3.fromRGB(c[1], c[2], c[3])}}) end; park(h)
                end)
                log("LABIRENT | aktarma portali rengi " .. i .. (ok and "" or " HATA " .. tostring(e)))
            end)
        end
        -- YAKALANDI: Azrail portaliyla gelir (herkeste). Portal calismazsa geri doner, tekrar gecer; script tasimaz
        G.yk, G.yb = {}, {}
        G.yakala = function(q, why)
            local now = os.clock(); if now < (G.yk[q.p] or 0) or (q.p == Players.LocalPlayer and D.run) then return end
            local ben = q.p == Players.LocalPlayer
            for i, k in ipairs(P.yak) do if not G.yb[k] and G.by[k] and G.by[k].go then
                G.yk[q.p] = now + 4.6; if ben then G.dus = G.dus + 1; yaz(why or L("Azrail seni almaya geldi!", "The Reaper came for you!", "\u{00A1}La Muerte vino por ti!"), 3) end
                local a = math.random() * 6.28; G.yb[k] = {p = q.p, r = q.r, t = now, ilk = q.r.Position, ben = ben, d = Vector3.new(math.cos(a), 0, math.sin(a))} return
            end end
            G.yk[q.p] = now + 0.6
        end
        G.dokun = function(it, pos, pay, C)   -- C: parcanin yeni yeri (yoksa su anki)
            for _, p in ipairs(it and it.P or {}) do local pp = p.pp; if pp.Parent then
                local I, h = (C and it.rel[pp] and C * it.rel[pp] or pp.CFrame):Inverse(), pp.Size * 0.5
                if (I * pos).Magnitude < h.Magnitude + pay + 3 then for _, y in ipairs({0, 2, -2}) do
                    local l = I * (pos + Vector3.new(0, y, 0)); local x, u, z = math.max(0, math.abs(l.X) - h.X), math.max(0, math.abs(l.Y) - h.Y), math.max(0, math.abs(l.Z) - h.Z)
                    if x * x + u * u + z * z < pay * pay then return true end
                end end
            end end
            return false
        end
        -- ---- temas: sadece kendi karakterine kesin etki
        G.temas = function(it, e, v, w, C)
            local me, now = M.me, os.clock()
            if now < (G.fcd or 0) then return end
            G.fcd = now + 0.6; G.lz = now
            if e.v[1] == "z" then local q = me.r.AssemblyLinearVelocity; me.r.AssemblyLinearVelocity = Vector3.new(q.X * 0.3, AY.ziplat, q.Z * 0.3) return end
            local d = me.pos - C.Position; local q = v + Vector3.new(w.Y * d.Z, 0, -w.Y * d.X); q = Vector3.new(q.X, 0, q.Z)
            local rd = Vector3.new(d.X, 0, d.Z)
            q = q.Magnitude > 1 and q.Unit or rd.Magnitude > 0.1 and rd.Unit or Vector3.new(1, 0, 0)
            if rd.Magnitude > 0.1 and e.w then q = (q + rd.Unit * 0.5).Unit end
            pcall(function() me.h.PlatformStand = true; task.delay(0.7, function() pcall(function() me.h.PlatformStand = false end) end) end)
            me.r.AssemblyLinearVelocity = q * AY.firlat + Vector3.new(0, AY.firlat * 0.35, 0)
        end
        -- ---- odalar
        for n, O in ipairs(P.odalar) do
            O.Wi = (W * O.F):Inverse(); O.n = nil
            local K = {n = n, O = O, k = O.kure, st = "ev", ev = W * O.F * CFrame.new(O.kx * O.S, 4.6 * O.S, (O.C - 4.4) * O.S)}
            G.ku[n] = K
            O.coz = function()
                if O.ok then return end
                O.ok = true
                -- cizgi yanar -> kilit doner -> kapi acilir -> kisayol
                for i, b in ipairs(O.cz) do task.delay(i * 0.16, function() if O.ok and o.c then G.renkle(o.c[b], {70, 255, 130}) end end) end
                if O.kpl then
                    G.parla(O.kilit, {70, 255, 130})
                    task.delay(#O.cz * 0.16 + 0.1, function()
                        if not O.ok then return end
                        G.to(O.kilit, 0, 0, 0, 360, 0.7, function() if O.ok then G.to(O.kilit, 0, 7.7, 0, 360, 0.6) end end); task.wait(0.8)
                        if not O.ok then return end
                        for _, e in ipairs(O.kpl) do
                            if yok(e[1]) and M.ham[e[1]] then D.props(M.ham[e[1]], "Collision") end   -- kanat oynayamiyorsa icinden gecilir
                            G.to(e[1], e[2], e[3], e[4], e[5], 1.1)
                        end
                    end)
                end
                local ks = P.kis and P.kis[n]; if ks then task.delay(2.2, function() if O.ok then G.to(ks, 0, -(P.H + 1), 0, 0, 2.4) end end) end
                yaz(L("\u{00C7}\u{00D6}Z\u{00DC}LD\u{00DC}! K\u{00FC}reyi al", "SOLVED! Take the orb", "\u{00A1}RESUELTO! Toma el orbe") .. (ks and L(". Bir k\u{0131}sayol da a\u{00E7}\u{0131}ld\u{0131}", ". A shortcut opened too", ". Se abri\u{00F3} un atajo") or ""), 6)
                log("LABIRENT | bulmaca cozuldu: " .. O.ad)
            end
        end
        local KEY = {"ga", "gt", "ed", "s", "n", "son", "sh", "wt", "v", "c", "b", "ps", "d1", "d2", "a1", "a2", "a3", "o1", "o2", "o3", "o4", "ok", "st"}
        local function sifirla()
            for _, O in ipairs(P.odalar) do
                for _, k in ipairs(KEY) do O[k] = nil end
                for _, k in ipairs(O.ks) do if k ~= O.kure then G.to(k, 0, 0, 0, 0, 0.6) end end
                for i in pairs(O.ly or {}) do O.ly[i] = nil end
                for _, k in ipairs(O.ks) do if k ~= O.kure then G.parla(k) end end
                for _, b in ipairs(O.cz) do if o.c then G.renkle(o.c[b], {20, 60, 34}) end end
                for _, e in ipairs(O.kpl or {}) do local k = e[1]; if yok(k) and M.ham[k] then local l = {}; for _, m in ipairs(M.ham[k]) do local pp = m.Parent and m:FindFirstChild("PPart"); if pp and not pp.CanCollide then l[#l + 1] = m end end; if #l > 0 then D.props(l, "Collision") end end end
            end
            for _, k in ipairs(P.kis or {}) do G.to(k, 0, 0, 0, 0, 2) end
            for _, K in ipairs(G.ku) do K.p = nil; K.st = "don" end
            for _, k in ipairs(P.odul.l) do G.to(k, 0, 0, 0, 0, 1.5) end
            for _, k in ipairs(P.odul.k) do G.to(k, 0, 0, 0, 0, 1.2) end
            G.to(P.kapak, 0, 0, 0, 0, 1.4)
            G.kn = 0; G.sand = nil; G.cp = 0; G.boya(0)
        end
        -- ---- sandik ve odul
        local SF = W * P.sf
        local function sandikAc(now)
            G.sand = {t = now}
            local g = G.sand
            task.delay(3.4, function()
                if G.sand ~= g then return end
                G.to(P.kapak, 0, 0, 0, 68, 1.2)
                task.wait(1)
                if G.sand ~= g then return end
                for _, k in ipairs(P.odul.l) do G.to(k, 0, 26, 0, 0, 1.6) end
                local l, ad = P.odul.k, P.odul.ad
                for i, k in ipairs(l) do
                    local x0 = (i - 3.5) * 4.4
                    if ad == "seker" then local a = math.rad((i - 1) * 36); local x, z = math.cos(a) * 24, -8 - math.sin(a) * 18; G.to(k, x * 0.5 - x0, 16, (z - 16) * 0.5, 180, 0.6, function() G.to(k, x - x0, -3.9, z - 16, 360, 0.6) end)
                    elseif ad == "fisek" then task.delay(i * 0.35, function() if G.sand == g then G.to(k, 0, 36, 0, 0, 0.9, function() G.to(k, (i - 3.5) * 9, 32, -10, 540, 0.8, function() task.wait(2); G.to(k, 0, 0, 0, 0, 2) end) end) end end)
                    else G.to(k, 0, 26, 0, 0, 2.2, function() G.to(k, 0, 26, 0, 360, 4) end) end
                end
                if G.t0 and M.me and (M.me.pos - SF.Position).Magnitude < P.C * 1.8 then
                    local s = os.clock() - G.t0; G.t0 = nil; G.bit = true
                    local rk = P.boy .. (P.tuz and "" or "0"); local e = REK[rk]
                    if not e or s < e then REK[rk] = s; kaydet() end
                    yaz(L("B\u{0130}T\u{0130}RD\u{0130}N! ", "FINISHED! ", "\u{00A1}TERMINASTE! ") .. sureYaz(s) .. L(" | d\u{00FC}\u{015F}me ", " | falls ", " | ca\u{00ED}das ") .. G.dus .. ((not e or s < e) and L(" | YEN\u{0130} REKOR", " | NEW RECORD", " | NUEVO R\u{00C9}CORD") or L(" | rekor ", " | record ", " | r\u{00E9}cord ") .. sureYaz(e)), 25)
                    log("LABIRENT | bitti: " .. sureYaz(s) .. ", dusme " .. G.dus)
                end
                task.wait(1.6)
                if G.sand ~= g then return end
                G.elr = "san"; local it = G.by[P.eller]; if it then it.wc = nil; it.wt = nil; it.mo = {0, 0, 0, 0} end
                G.boya(0)   -- portal en basa ciksin
                G.to(P.eller, 0, 27.6, 0, 0, 1.8, function() if G.sand ~= g then return end G.to(P.eller, 0, 27.6, -19, 0, 1.6, function() if G.sand == g then G.to(P.eller, 0, 20.2, -19, 0, 1) end end) end)
                task.wait(45)
                if G.sand ~= g or M.end_ then return end
                G.to(P.eller, 0, 27.6, -19, 0, 1, function() G.to(P.eller, 0, 27.6, 0, 0, 1.4, function() G.to(P.eller, 0, 0, 0, 0, 1.6, function() G.elr = nil end) end) end)
                sifirla()
            end)
        end
        local function icerde(l, p) return math.abs(l.X) < yari + p and math.abs(l.Z) < yari + p end
        -- ---- 0.06 sn'de bir
        G.tik = function(now, dt)
            local me = M.me
            if me then
                local l = G.Wi * me.pos; me.l = l
                if icerde(l, 0) and l.Y > -2 then G.in_ = now; if not G.t0 and not G.bit then G.t0 = now; G.dus = 0 end
                elseif l.Z < -yari and l.Y > -10 and G.bit and not G.sand then G.bit = nil end
                if l.Y < -80 and l.Y > -900 and icerde(l, 60) and now - (G.in_ or -99) < 25 then G.haber(L("Haritan\u{0131}n alt\u{0131}na d\u{00FC}\u{015F}t\u{00FC}n", "You fell under the map", "Ca\u{00ED}ste bajo el mapa"), true) end
                local hl = (W * P.hF):Inverse() * me.pos; local oda_ = Vector3.new(hl.X, 0, hl.Z).Magnitude < P.hR + 2 and hl.Y > P.aktY - 6 and hl.Y < 70
                local ko = false; for _, R in ipairs(P.kac) do local q = (W * R.F):Inverse() * me.pos * (1 / R.S); if math.abs(q.X) < R.C / 2 and q.Z > -R.C / 2 and q.Z < R.L + R.C / 2 and q.Y < 0 then ko = true end end
                local mer = P.mer and math.abs(l.X - P.mer[1]) < P.mer[3] + 2 and math.abs(l.Z - P.mer[2]) < P.mer[3] + 2
                local kuyu = icerde(l, 0) and not ko and (l.Y < -5 or (P.F2 and not mer and l.Y > P.H + 3 and l.Y < P.F2 - 5))
                if G.onc and (me.pos - G.onc.p).Magnitude > 45 and now - (G.tp or -9) > 0.5 then
                    local w = G.onc.y or "yuruyerek"; G.pls = G.pls or {}; G.pls[w] = (G.pls[w] or 0) + 1; if G.pls[w] <= 3 then log("PORTAL CALISTI | " .. w) end
                    if G.onc.y == "cukur" then G.dus = G.dus + 1 end
                end
                local ya; for _, b in pairs(G.yb) do if b.ben then ya = true end end
                G.onc = {p = me.pos, y = oda_ and "aktarma (donus odasi)" or kuyu and "cukur" or ya and "Azrail (hareketli)" or nil}
                if kuyu or oda_ then G.kt = G.kt or now; if now - G.kt > (oda_ and 7 or 4) then if not G.kl then G.kl = true; log("PORTAL CALISMADI | " .. tostring(G.onc.y) .. " (script isinlamaz, oyuncuya soylendi)") end; G.kt = now; yaz(oda_ and L("Portal almad\u{0131}: portal\u{0131}n \u{00FC}st\u{00FC}nde ZIPLA", "Portal missed: JUMP on the portal", "El portal fall\u{00F3}: SALTA encima") or L("Bekle, Azrail geliyor", "Wait, the Reaper is coming", "Espera, la Muerte viene"), 4) end else G.kt = nil end
            end
            for _, q in ipairs(M.pp) do q.l = G.Wi * q.pos end
            if P.hrt and now - (G.ht or 0) > 0.4 then G.ht = now; for _, h in ipairs(P.hrt) do local n = 1; local l = {}; for _, q in ipairs(M.pp) do local i, j = (q.l.X - h.o) / h.C, (q.l.Z - h.o) / h.C; if i > 0 and j > 0 and i < h.N and j < h.N and q.l.Y > h.F0 - 50 and q.l.Y < h.F0 + 56 then if q == me then l[1] = {i, j} elseif n < 4 then n = n + 1; l[n] = {i, j} end end end
                for q = 1, 4 do local e = l[q]; if e then G.to(h.k[q], h.a * (e[1] - h.N / 2) * h.g, (e[2] - h.N / 2) * h.g, 2.2, 0, 0.35, nil, true) elseif h[q] then G.to(h.k[q], 0, 0, 0, 0, 0.3) end; h[q] = e and true or nil end end end
            for _, e in ipairs(P.cuk) do for _, q in ipairs(M.pp) do local x, y, z = q.l.X - e.m.X, q.l.Y - e.m.Y, q.l.Z - e.m.Z
                if abs(x) < e.h - (y > 0 and 2 or 0) and abs(z) < e.h - (y > 0 and 2 or 0) and y > -60 and y < -3 and not M.pau then G.yakala(q) end end end
            local HI = (W * P.hF):Inverse()
            for _, q in ipairs(M.pp) do local l = q.l   -- labirentin altindaki taban + donus odasinin alti
                G.ustu = G.ustu or {}; if l.Y > -2 and icerde(l, 2) then G.ustu[q.p] = now end
                if l.Y < -4 and l.Y > -60 and icerde(l, 22) and now - (G.ustu[q.p] or -99) < 30 then local ko = false; for _, R in ipairs(P.kac) do local v = (W * R.F):Inverse() * q.pos * (1 / R.S); if math.abs(v.X) < R.C / 2 and v.Z > -R.C / 2 and v.Z < R.L + R.C / 2 and v.Y < 0 and v.Y > -R.dp - 2 then ko = true end end; if not ko then G.yakala(q) end
                else local h = HI * q.pos; if h.Y > P.aktY - 12 and h.Y < 25 and math.abs(h.X) < P.hG and math.abs(h.Z) < P.hG then local r = Vector3.new(h.X, 0, h.Z).Magnitude; if r > 8 and h.Y < P.aktY + r - 6.4 - 3 then G.yakala(q) end end end
            end
            -- odalar
            for _, O in ipairs(P.odalar) do if not O.ok then
                O.pl = {}
                for _, q in ipairs(M.pp) do local l = (O.Wi * q.pos) * (1 / O.S); if math.abs(l.X) < O.C and math.abs(l.Z) < O.C and l.Y > -3 and l.Y < O.H then
                    local mv; pcall(function() mv = q.p == Players.LocalPlayer and q.h.MoveDirection * 10 or q.r.CFrame.LookVector * 6 end)
                    O.pl[#O.pl + 1] = {l = l, p = q.p, mv = mv and (O.Wi * (O.Wi:Inverse().Position + mv))}
                end end
                local k, e = pcall(O.tik, G, O, now); if not k and not O.er then O.er = true; log("BULMACA HATASI (" .. O.ad .. "): " .. tostring(e)) end
            end end
            -- kayit noktalari: en ilerideki gecerli
            for i, c in ipairs(P.cp) do if i > G.cp then
                c.Wi = c.Wi or (W * c.F):Inverse()
                for _, q in ipairs(M.pp) do local l = c.Wi * q.pos; if math.abs(l.X) < 6 and math.abs(l.Z) < 6 and l.Y > 0 and l.Y < 10 then
                    G.cp = i; G.boya(i)
                    yaz(L("KAYIT NOKTASI ", "CHECKPOINT ", "PUNTO DE CONTROL ") .. i .. L(": tuzaklar art\u{0131}k buraya atar", ": traps now send you here", ": las trampas te env\u{00ED}an aqu\u{00ED}"), 5)
                    log("LABIRENT | kayit noktasi " .. i) break
                end end
            end end
            -- kacis kosusu
            for i, R in ipairs(P.kac) do
                R.Wi = R.Wi or (W * R.F):Inverse(); local s = G.kac[i]; local n, son = 0, false
                for _, q in ipairs(M.pp) do local l = (R.Wi * q.pos) * (1 / R.S); if l.Y < -8 and l.Y > -R.dp - 4 and math.abs(l.X) < R.C / 2 and l.Z > -R.C / 2 and l.Z < R.L + R.C / 2 then n = n + 1; if l.Z > R.L - R.C / 2 + 4 and l.Y < -R.dp + 9 then son = true end end end
                if not s and n > 0 then
                    s = {t = now}; G.kac[i] = s
                    G.to(R.as, 0, -(R.dp - 0.6), 0, 0, 1.6)
                    local yol = R.L - 8; task.delay(1.4, function() if G.kac[i] == s then G.to(R.dw, 0, 0, yol, 0, yol * R.S / (14.5 * AY.kapan), nil, true) end end)
                    yaz(L("KO\u{015E}!", "RUN!", "\u{00A1}CORRE!"), 2)
                elseif s and s.bk then if now - s.t > 3 then G.kac[i] = nil end
                elseif s then
                    if n > 0 then s.b = nil else s.b = s.b or now end
                    if son and not s.y and now - s.t > 2 then s.y = true; G.to(R.as, 0, 0, 0, 0, 3.6) end
                    if s.b and now - s.b > 2.5 then G.kac[i] = {t = now, bk = true}; G.to(R.as, 0, 0, 0, 0, 1.5); G.to(R.dw, 0, 0, 0, 0, 2.5) end
                end
            end
            -- kureler
            G.kn = 0
            for _, K in ipairs(G.ku) do
                if K.st == "ev" and K.O.ok then
                    for _, q in ipairs(M.pp) do if (q.pos - K.ev.Position).Magnitude < 6 then K.st = "takip"; K.p = q.p; yaz(L("K\u{00FC}re seninle geliyor: ", "The orb follows: ", "El orbe te sigue: ") .. K.n .. "/3", 3); log("LABIRENT | kure " .. K.n .. " alindi") break end end
                elseif K.st == "takip" then
                    local Q; for _, q in ipairs(M.pp) do if q.p == K.p then Q = q end end
                    if not Q then if not (K.p and K.p.Parent) then K.p = nil; K.st = "don" end   -- olen dogana kadar bekler; oyundan cikanin anahtari odasina doner
                    elseif (Q.pos - SF.Position).Magnitude < 24 then K.st = "sandik"; K.p = nil end
                end
                if K.st == "sandik" then G.kn = G.kn + 1 end
            end
            if G.kn == 3 and not G.sand then sandikAc(now) end
            -- ucani yakalayan el
            local av
            for _, q in ipairs(M.pp) do
                local l = q.l; local ust = P.F2 and (l.Y > P.F2 + P.H + 5 or (l.Y > P.H + 5 and l.Y < P.F2 - 24 and not (P.mer and math.abs(l.X - P.mer[1]) < P.mer[3] + 2 and math.abs(l.Z - P.mer[2]) < P.mer[3] + 2))) or (not P.F2 and l.Y > P.H + 5)
                local zip = (q.p == Players.LocalPlayer and now - (G.lz or -9) < 3.5) or now - (M.fz and M.fz[q.p] or -9) < 3.5
                if ust and not (q.p == Players.LocalPlayer and D.run) and icerde(l, 0) and l.Y < (P.F2 or 0) + P.H + 400 and not zip then G.uc[q.p] = G.uc[q.p] or now; if not av or G.uc[q.p] < G.uc[av.p] then av = q end else G.uc[q.p] = nil end
            end
            local it = G.by[P.eller]
            if it and G.elr ~= "san" then
                if av and not G.elr and now > (G.ecd or 0) and now - G.uc[av.p] > 0.15 then
                    G.elr = "uyar"; G.et = now; G.en = 0; it.wt = nil; it.wc = it.A
                    if av.p == Players.LocalPlayer then yaz(L("A\u{015E}A\u{011E}I \u{0130}N!", "COME DOWN!", "\u{00A1}BAJA!"), 2.5) end
                end
                if G.elr == "uyar" and now - G.et > 0.5 then G.elr = av and "kov" or "ev"; G.et = now end
                if G.elr == "kov" then
                    if not av or now - G.et > 25 then G.elr = "ev"
                    elseif (it.wc.Position - av.pos).Magnitude < 3.5 or G.dur then
                        G.dur = G.dur or now
                        if now - G.dur > 0.7 then G.dur = nil; G.en = G.en + 1; if G.en >= 3 then G.elr = "it"; G.et = now end end
                    end
                end
                if G.elr == "it" and now - G.et > 1.2 then G.elr = "ev" end
            end
            G.av = av
            for _, f in ipairs(P.mt) do local k, e = pcall(f, G, now); if not k and not G.mte then G.mte = true; log("TUZAK HATASI: " .. tostring(e)) end end
            G.canTik(now); G.boyaGonder(now); pcall(G.kartTik, now)
        end
        -- ---- her karede: kureler ve el
        G.kare = function(now, dt)
            G.canKare(now, dt); pcall(G.kartKare, now)
            for k, b in pairs(G.yb) do local it = G.by[k]; local t = now - b.t   -- AZRAIL: arkadan suzulur, portalini uzerinden gecirir, doner
                local var = b.r.Parent and (b.r.Position - b.ilk).Magnitude < 45
                if var and t < 3.4 then
                    local n = math.floor(t / 1.1); local f = t / 1.1 - n; local yn = n % 2 == 0 and 1 or -1
                    if n ~= b.n then b.n = n; if n > 0 then b.d = Vector3.new(b.d.Z, 0, -b.d.X) end end
                    local u = f < 0.5 and 26 - 26 * (f / 0.5) or -(f - 0.5) / 0.5 * 9   -- 26 studdan gelir, icinden gecer
                    local pos = b.r.Position + Vector3.new(0, 3.6, 0) - b.d * u; b.son = pos
                    it.wc = yawCF(pos + Vector3.new(0, math.max(0, 0.25 - t) * -60, 0), b.d) * CFrame.Angles(0, 0, math.sin(now * 5) * 0.04)
                else
                    if not b.bt then b.bt = now; if b.ben then log(var and "PORTAL CALISMADI | Azrail 3 kez gecti (script isinlamaz)" or "PORTAL CALISTI | Azrail (hareketli)") end end
                    local a = now - b.bt; if a > 1 or not b.son then G.yb[k] = nil; it.wc = nil else it.wc = yawCF(b.son + Vector3.new(0, -34 * a * a, 0), b.d) end
                end
            end
            for i, K in ipairs(G.ku) do local it = G.by[K.k]
                if it and it.go then
                    local sp = CFrame.Angles(0, now * 2 + i, 0)
                    K.c = K.c or K.ev.Position
                    local h, hz = nil, 5
                    if K.st == "takip" then for _, q in ipairs(M.pp) do if q.p == K.p and q.r.Parent then local a = now * 1.6 + i * 2.094; h = q.r.Position + Vector3.new(math.cos(a) * 4.5, 3.2, math.sin(a) * 4.5) end end
                    elseif K.st == "sandik" then
                        local g = G.sand; local r, y, z = 9, 19, 8
                        if g then local t = now - g.t; r = math.max(0, 9 * (1 - t / 3)); if t > 3 then y, z = 8, 16 end end
                        local a = now * (g and 5 or 1.6) + i * 2.094; h = SF * Vector3.new(math.cos(a) * r, y, z + math.sin(a) * r); hz = 7
                    else h = K.ev.Position + Vector3.new(0, math.sin(now * 2 + i) * 0.3, 0); if K.st == "don" and (K.c - K.ev.Position).Magnitude < 3 then K.st = "ev" end end
                    if K.st == "takip" then h = h or K.c end
                    if h then local d = h - K.c; local st = math.min(1, hz * dt); local ad = d * st; if K.st ~= "takip" and ad.Magnitude > 160 * dt then ad = ad.Unit * 160 * dt end K.c = K.c + ad end
                    it.wc = CFrame.new(K.c) * sp
                end
            end
            local it = G.by[P.eller]
            if it and it.go and G.elr and G.elr ~= "san" and it.wc then
                local p, h, sp = it.wc.Position, nil, 260
                local av = G.av; local y = nil
                if G.elr == "uyar" then h = SF * Vector3.new(0, P.H + 14, 0); if av then y = av.pos - p end
                elseif G.elr == "kov" and av and av.r.Parent then h = G.dur and p or av.r.Position; sp = 300; y = av.pos - p
                elseif G.elr == "it" and av then h = av.pos + Vector3.new(0, -14, 0); sp = 120
                elseif G.elr == "ev" then h = it.A.Position; sp = 200; if (p - h).Magnitude < 1 then it.wc = nil; G.elr = nil; G.dur = nil; G.ecd = now + 1.5; local z = G.by[P.yazi]; if z then z.wc = nil end return end end
                if h then local d = h - p; p = d.Magnitude <= sp * dt and h or p + d.Unit * sp * dt end
                if y and Vector3.new(y.X, 0, y.Z).Magnitude > 2 and not G.dur then G.ey = Vector3.new(y.X, 0, y.Z) end
                it.wc = yawCF(p, G.ey or Vector3.new(0, 0, -1)) * CFrame.Angles(0, 0, G.elr == "uyar" and math.sin(now * 14) * 0.35 or 0)
                local z = G.by[P.yazi]; if z and z.go then z.wc = yawCF(p + Vector3.new(0, 13, 0), G.ey or Vector3.new(0, 0, -1)) end   -- neon yazi elin ustunde
            end
        end
        -- ===== CANAVARLAR: her bolgenin kendi canavari ve kendi huyu. Bolgesinden cikmaz; yakalayinca portalini uzerine getirir =====
        -- hz: hiz, gor: kac hucre oteden fark eder, yk: yakalama uzakligi
        local CT = {
            buzdevi = {hz = 10, gor = 4, yk = 12, ad = {"Buz Devi", "Ice Giant", "Gigante de Hielo"}},
            orumcek = {hz = 14.4, gor = 1, yk = 8.5, ad = {"Dev \u{00D6}r\u{00FC}mcek", "Giant Spider", "Ara\u{00F1}a Gigante"}},
            solucan = {hz = 19, gor = 3, yk = 9, ad = {"Lav Solucan\u{0131}", "Lava Worm", "Gusano de Lava"}},
            kostebek = {hz = 19, gor = 5, yk = 9, ad = {"K\u{00F6}r K\u{00F6}stebek", "Blind Mole", "Topo Ciego"}},
            golem = {hz = 22, gor = 5, yk = 9, ad = {"Kristal Golem", "Crystal Golem", "G\u{00F3}lem de Cristal"}},
            gardiyan = {hz = 14, gor = 4, yk = 9, ad = {"\u{0130}skelet Gardiyan", "Skeleton Guard", "Guardia Esqueleto"}},
            fener = {hz = 5, gor = 2, yk = 9, ad = {"Fener Bal\u{0131}\u{011F}\u{0131}", "Angler Fish", "Pez Linterna"}},
            robot = {hz = 15, gor = 3, yk = 9, ad = {"Hurda Robot", "Scrap Robot", "Robot Chatarra"}},
        }
        local IPC = {buzdevi = {"kolu kalk\u{0131}nca yana ka\u{00E7}", "dodge when the arms go up", "esquiva cuando levante los brazos"}, orumcek = {"tavandan iner, yukar\u{0131} bak", "it drops from the ceiling", "cae del techo"}, solucan = {"yerden \u{00E7}\u{0131}kar, durma", "it comes from below, keep moving", "sale del suelo, no pares"},
            kostebek = {"ko\u{015F}an\u{0131} duyar: dur, k\u{0131}p\u{0131}rdama", "it hears running: stand still", "oye correr: qu\u{00E9}date quieto"}, golem = {"ona bakarken k\u{0131}p\u{0131}rdayamaz", "it freezes while you look at it", "se congela si lo miras"}, gardiyan = {"seni g\u{00F6}rd\u{00FC}, k\u{00F6}\u{015F}eyi d\u{00F6}n", "it saw you, turn a corner", "te vio, dobla una esquina"},
            fener = {"\u{0131}\u{015F}\u{0131}\u{011F}a yakla\u{015F}ma", "stay away from the light", "no te acerques a la luz"}, robot = {"k\u{0131}rm\u{0131}z\u{0131} g\u{00F6}z\u{00FC}ne yakaland\u{0131}n, ka\u{00E7}", "its red eye found you, run", "su ojo rojo te vio, corre"}}
        for i, m in ipairs(P.can) do local K = P.kat[m.kat]; local p = m.ev.Position; m.K = K; m.p = Vector3.new(p.X, K.F0, p.Z); m.h = m.p; m.yon = Vector3.new(0, 0, -1); m.st = "bekle"; m.no = i; m.ct = CT[m.tur]; m.ust = m.tur == "orumcek" and P.H - 17 or m.tur == "solucan" and -27 or 0; m.dy = m.ust end
        local function hucre(K, l) local i, j = math.floor((l.X - K.o) / K.C), math.floor((l.Z - K.o) / K.C); if i < 0 or j < 0 or i >= K.N or j >= K.N then return nil end return i * K.N + j end
        G.hucre = hucre
        local function orta(K, c) return Vector3.new(K.o + (math.floor(c / K.N) + 0.5) * K.C, K.F0, K.o + (c % K.N + 0.5) * K.C) end
        -- a'dan b'ye ilk adim + uzaklik; kendi bolgesi disina ve guvenli yerlere girmez
        local function yolBul(K, z, a, b, lim)
            if a == b then return b, 0 end
            local d, Q, h = {[b] = 0}, {b}, 1
            while Q[h] do
                local c = Q[h]; h = h + 1
                if d[c] >= lim then return nil end
                for _, k in ipairs(K.kc[c]) do if not d[k] and not K.ya[k] and K.zt[k] == z then d[k] = d[c] + 1; if k == a then return c, d[k] end Q[#Q + 1] = k end end
            end
        end
        local function duz2(v) return Vector3.new(v.X, 0, v.Z) end
        local function bakiyor(q, m)   -- oyuncu canavara bakiyor mu
            local w = (W * CFrame.new(m.p + Vector3.new(0, 9, 0))).Position
            local yer, yon = q.r.Position, q.r.CFrame.LookVector
            if q.p == Players.LocalPlayer then local c = game:GetService("Workspace").CurrentCamera; if c then yer, yon = c.CFrame.Position, c.CFrame.LookVector end end
            local d = w - yer; return d.Magnitude < 150 and d.Magnitude > 0.1 and yon:Dot(d.Unit) > 0.55
        end
        G.canTik = function(now)
            for i, m in ipairs(P.can) do
                local K, t = m.K, m.tur; m.kap = i > AY.can8
                if not m.kap and m.st ~= "ye" and now > (m.pt or 0) then
                    m.pt = now + 0.15
                    local ben = hucre(K, m.p); local b, bd, bn
                    if now > (m.cd or 0) and ben then for _, q in ipairs(M.pp) do
                        local l = q.l
                        if l and l.Y > K.F0 and l.Y < K.F0 + P.H and not (q.p == Players.LocalPlayer and D.run) then
                            local c = hucre(K, l)
                            if c and not K.ya[c] and K.zt[c] == m.z then
                                local u = duz2(l - m.p); local kov = m.st == "kov"
                                local n, d = yolBul(K, m.z, ben, c, kov and 12 or math.max(1, math.floor(m.ct.gor * AY.gor / 100 + 0.5)))
                                local ok = n ~= nil
                                if ok and not kov then
                                    local bak = u.Magnitude > 0.1 and m.yon:Dot(u.Unit) or 1
                                    if t == "gardiyan" then ok = bak > 0.3 or u.Magnitude < 15
                                    elseif t == "robot" then ok = bak > 0.9 or u.Magnitude < 9
                                    elseif t == "orumcek" then ok = u.Magnitude < 24 end
                                end
                                if t == "kostebek" then   -- sadece kosani duyar
                                    local v = 0; pcall(function() v = duz2(q.r.AssemblyLinearVelocity).Magnitude end)
                                    if v > 5 then m.ses = {l = l, c = c, t = now} elseif not (m.ses and now - m.ses.t < 0.9 and kov) then ok = u.Magnitude < 7 and v > 1 end
                                end
                                if ok and (not bd or d < bd) then b, bd, bn = q, d, n end
                            end
                        end
                    end end
                    if b then
                        if m.st ~= "kov" then m.st = "kov"; m.kt = now
                            if b.p == Players.LocalPlayer then yaz(L(unpack(m.ct.ad)) .. ": " .. L(unpack(IPC[t])), 3.5) end
                            if not m.lg then m.lg = true; log("CANAVAR | " .. t .. " kovaliyor") end end
                        m.q = b; m.son = now; m.hd = (bd <= 0 or (bd == 1 and duz2(b.l - m.p).Magnitude < K.C * 0.8)) and "oyuncu" or orta(K, bn)
                    elseif m.st == "kov" and now - (m.son or 0) > (t == "kostebek" and 1.6 or 3.5) then m.st = "don"; m.q = nil; m.vt = nil   -- atlatildi
                    end
                    if m.st == "don" and t == "gardiyan" then m.st = "bekle"; m.dh = nil end
                    if m.st == "don" and ben then
                        local n = yolBul(K, m.z, ben, hucre(K, m.h), 40); m.hd = n and (n == ben and m.h or orta(K, n)) or m.h
                        if duz2(m.h - m.p).Magnitude < 1 then m.st = "bekle" end
                    end
                    if m.st == "bekle" and t == "gardiyan" and ben then   -- devriye
                        if not m.dh or ben == m.dh or now > (m.dt or 0) then
                            local l = {}; for _, k in ipairs(K.kc[ben]) do if not K.ya[k] and K.zt[k] == m.z and k ~= m.de then l[#l + 1] = k end end
                            m.de = ben; m.dh = l[1] and l[math.random(#l)] or nil; if not m.dh then m.de = nil end; m.dt = now + 9
                        end
                        m.hd = m.dh and orta(K, m.dh)
                    end
                end
            end
        end
        local function deg(m, q, pay) return G.dokun(G.by[m.g], q.r.Position, pay) or G.dokun(G.by[m[1]], q.r.Position, pay) or G.dokun(G.by[m[2]], q.r.Position, pay) end
        local function yakala(m, q, now)
            m.st = "ye"; m.yt = now; m.yk = {p = q.p, r = q.r, h = q.h, ilk = q.r.Position, ben = q.p == Players.LocalPlayer}; G.yk[q.p] = now + 3.5; m.vt = nil
            if m.yk.ben then G.dus = G.dus + 1; yaz(L(unpack(m.ct.ad)) .. L(" seni yakalad\u{0131}!", " got you!", " te atrap\u{00F3}!"), 4) end
            log("CANAVAR | " .. m.tur .. " yakaladi")
        end
        G.canKare = function(now, dt)
            for i, m in ipairs(P.can) do
                local g, y = G.by[m.g], 0
                if g and g.go then
                    local t, sp, ac, kol, yaw, egim, por, hdy = m.tur, 0, 0, 0, 0, 0, nil, m.ust
                    local q = m.q; local kov = m.st == "kov" and q and q.r.Parent
                    local lq = kov and G.Wi * q.r.Position; local uz = lq and duz2(lq - m.p).Magnitude or 1e9
                    if M.pau then sp = 0
                    elseif kov then
                        sp = m.ct.hz; hdy = 0
                        if t == "buzdevi" then   -- kol kalkar, yere vurur
                            if m.vt then sp = 0; local a = now - m.vt; ac = a < 0.75 and 1.5 * math.min(1, a / 0.5) or a < 0.95 and 1.5 - (a - 0.75) / 0.2 * 2.1 or -0.6
                                if a > 0.9 and not m.vb then m.vb = true; if uz < 13.5 and lq.Y < m.K.F0 + 9 and deg(m, q, 4) then yakala(m, q, now) end end
                                if a > 1.7 then m.vt = nil; m.vb = nil; m.vc = now + 0.6 end
                            elseif uz < 12 and now > (m.vc or 0) then m.vt = now end
                        elseif t == "orumcek" then if m.dy > 3 then sp = now - (m.kt or now) < 0.5 and 0 or 4; if sp == 0 then hdy = m.ust - 3 end end
                        elseif t == "solucan" then   -- yer altindan gelir, altina gelince bekler ve firlar
                            if m.vt then local a = now - m.vt; sp = 0; hdy = a < 0.85 and -23 or a < 2.4 and 0 or m.ust; if a > 0.85 and a < 1.5 and uz < 9 and lq.Y < m.K.F0 + 14 and deg(m, q, 2.5) then yakala(m, q, now) end; if a > 3.4 then m.vt = nil end
                            else hdy = m.ust; if uz < 5 then m.vt = now end end
                        elseif t == "golem" then local bk = false; for _, o in ipairs(M.pp) do if o.r.Parent and (o.r.Position - q.r.Position).Magnitude < 120 and bakiyor(o, m) then bk = true end end; if bk then sp = 0 end; m.dnk = bk
                        elseif t == "fener" then local f = (now - (m.kt or now)) % 3.4; sp = f > 0.45 and f < 1.6 and 30 or f <= 0.45 and 0 or 5
                        elseif t == "robot" and now - (m.kt or now) < 0.5 then sp = 0 end
                    elseif m.st == "don" then sp = t == "solucan" and 20 or 13; hdy = t == "orumcek" and duz2(m.h - m.p).Magnitude > 2 and 0 or m.ust
                    elseif m.st == "bekle" and t == "gardiyan" then sp = 7.5
                    elseif m.st == "bekle" and t == "robot" then local a = now * 0.9 + i; m.yon = Vector3.new(math.sin(a), 0, math.cos(a)) end
                    if m.kap then hdy = -34 end
                    sp = sp * AY.canhiz
                    local v = (m.st == "ye" or hdy == 0) and 70 or 34; m.dy = m.dy + math.clamp(hdy - m.dy, -v * dt, v * dt)
                    local h = m.hd; if h == "oyuncu" then h = lq and duz2(lq) + Vector3.new(0, m.K.F0, 0) or m.p end
                    if h and sp > 0 and m.st ~= "ye" then
                        local d = duz2(h - m.p); local n = d.Magnitude
                        if n > 0.05 then m.p = n <= sp * dt and Vector3.new(h.X, m.K.F0, h.Z) or m.p + d.Unit * sp * dt; local a = m.yon + d.Unit * math.min(1, 9 * dt); if a.Magnitude > 0.05 then m.yon = a.Unit end end
                        m.ad = (m.ad or 0) + sp * dt
                    end
                    if m.st == "ye" then
                        local a, k = now - m.yt, m.yk; local yan = k.r.Parent and (k.r.Position - k.ilk).Magnitude < 40
                        hdy = 0; m.dy = m.dy + math.clamp(-m.dy, -70 * dt, 70 * dt)
                        if yan and a < 1.8 then
                            local l = G.Wi * k.r.Position; local d = duz2(l - m.p)
                            if d.Magnitude > 7 then m.p = m.p + d.Unit * math.min(d.Magnitude - 7, 60 * dt) end; if d.Magnitude > 0.5 then m.yon = d.Unit end
                            if a > 0.2 then por = CFrame.new(k.r.Position + Vector3.new(0, 3.4, 0)) * W.Rotation * CFrame.Angles(0, math.atan2(-m.yon.X, -m.yon.Z), 0) * CFrame.new(0, 0, math.sin((a - 0.2) * 11) * 3) end
                        end
                        ac = a < 0.3 and 1.2 * a / 0.3 or 1.2 - math.min(1, (a - 0.3) / 0.25) * 1.5; yaw = 0.5; egim = -0.14 * math.min(1, a / 0.3)
                        if a > 0.6 and not yan and not k.bit then k.bit = true; if k.ben then log("PORTAL CALISTI | canavar (hareketli)"); G.onc = nil end end
                        if a > 1.8 and yan and not k.bit then k.bit = true; if k.ben then log("PORTAL CALISMADI | canavar, tekrar deneyecek") end end
                        if a > 2.6 then m.st = "don"; m.q = nil; m.cd = now + (yan and 1.5 or 5); m.yk = nil end
                    elseif not (t == "buzdevi" and m.vt) then
                        local a = (m.ad or 0) * 0.42
                        if sp > 0 then y = t == "fener" and math.sin(now * 3) * 0.8 + 1.4 or t == "robot" and 0 or t == "solucan" and 0 or math.abs(math.sin(a)) * 0.7; kol = math.sin(a) * 0.4; ac = kov and (t == "golem" and 0.9 or 0.2) or -0.6
                        else y = t == "fener" and math.sin(now * 1.4 + i) * 0.8 + 1.4 or math.sin(now * 1.6 + i) * 0.2; ac = kov and (m.dnk and m.ac0 or 0.5) or t == "fener" and math.sin(now * 2) * 0.2 or -0.85; if t == "golem" or t == "robot" then y = 0 end end
                        if t == "kostebek" or t == "orumcek" or t == "solucan" then ac = math.sin(a * 2) * 0.12 end
                        if t == "golem" and not m.dnk then m.ac0 = ac end
                    end
                    if kov and m.st == "kov" and not M.pau and t ~= "buzdevi" and t ~= "solucan" and uz < m.ct.yk and math.abs(m.dy) < 6 and not (t == "golem" and m.dnk) and lq.Y > m.K.F0 and lq.Y < m.K.F0 + 13 and deg(m, q, 2) then yakala(m, q, now) end
                    local B = W * CFrame.new(m.p + Vector3.new(0, m.dy + y, 0)) * CFrame.Angles(0, math.atan2(-m.yon.X, -m.yon.Z), 0) * CFrame.Angles(egim, 0, 0)
                    g.wc = B
                    for j, s in ipairs({-1, 1}) do local it = G.by[m[j]]; if it and it.go then local o_ = m.o[j]; it.wc = B * CFrame.new(o_[1], o_[2], o_[3]) * CFrame.Angles(ac + kol * s, yaw * -s, 0) end end
                    local a = G.by[m.a]; if a and a.go then if por then a.wc = por; a.pz = now elseif m.asil and now - (a.pz or -9) > 0.1 then a.wc = W * CFrame.new(m.p + Vector3.new(0, -18, 0)) end end
                end
            end
        end
        -- ===== BILGI KARTI + IPUCU + BOLGE ADI (sadece senin ekraninda) =====
        local KT = {
            ayna = {"Aynan\u{0131}n \u{00FC}st\u{00FC}ne bas, ayna d\u{00F6}ner. I\u{015F}\u{0131}\u{011F}\u{0131} arkadaki kristale kadar g\u{00F6}t\u{00FC}r.", "Step next to a mirror to turn it. Lead the light to the crystal at the back.", "Pisa junto a un espejo para girarlo. Lleva la luz hasta el cristal del fondo."},
            top = {"Topa y\u{00FC}r\u{00FC}, it. YE\u{015E}\u{0130}L deli\u{011F}e sok. K\u{0131}rm\u{0131}z\u{0131} deli\u{011F}e d\u{00FC}\u{015F}erse ba\u{015F}tan ba\u{015F}lar.", "Walk into the ball to push it. Get it into the GREEN hole. Red holes send it back.", "Camina contra la bola para empujarla. M\u{00E9}tela en el agujero VERDE. Los rojos la devuelven."},
            dur = {"Heykelin g\u{00F6}z\u{00FC} YE\u{015E}\u{0130}LKEN y\u{00FC}r\u{00FC}, KIRMIZIYKEN dur. K\u{0131}p\u{0131}rdarsan beyaz \u{00E7}izgiye d\u{00F6}n\u{00FC}p ba\u{015F}tan ba\u{015F}la.", "Walk while the eyes are GREEN, freeze while RED. If you move, go back to the white line.", "Camina con ojos VERDES, quieto con ROJOS. Si te mueves, vuelve a la l\u{00ED}nea blanca."},
            kopru = {"Yol 3 saniye parlar, sonra s\u{00F6}ner. AKLINDAN y\u{00FC}r\u{00FC}. Mavi karoya bas\u{0131}nca yol yine g\u{00F6}r\u{00FC}n\u{00FC}r.", "The path glows for 3 seconds, then fades. Walk it FROM MEMORY. The blue tile shows it again.", "El camino brilla 3 segundos y se apaga. Rec\u{00F3}rrelo DE MEMORIA. La losa azul lo muestra otra vez."},
            cizgi = {"Sar\u{0131} i\u{015F}aretten ba\u{015F}la. Her kareye B\u{0130}R KERE bas, hepsini gez. Ayn\u{0131} kareye d\u{00F6}nersen ba\u{015F}tan.", "Start at the yellow mark. Step on every tile ONCE. Stepping on one again restarts.", "Empieza en la marca amarilla. Pisa cada losa UNA VEZ. Si repites, reinicia."},
            boru = {"Borunun \u{00FC}st\u{00FC}ne bas, d\u{00F6}ner. Mavi depodan arkadaki hazneye kadar suyu AKIT.", "Step on a pipe to turn it. Make the water FLOW from the blue tank to the basin at the back.", "Pisa un tubo para girarlo. Haz que el agua LLEGUE del tanque azul a la pila del fondo."},
            terazi = {"Karodaki nokta say\u{0131}s\u{0131} a\u{011F}\u{0131}rl\u{0131}kt\u{0131}r. Do\u{011F}ru karolar\u{0131} se\u{00E7}, iki kefeyi E\u{015E}\u{0130}TLE. Yine bas\u{0131}nca geri al\u{0131}r.", "The dots are the weight. Pick the right tiles to BALANCE both sides. Step again to undo.", "Los puntos son el peso. Elige losas para EQUILIBRAR ambos lados. Pisa otra vez para quitar."},
            kovala = {"I\u{015F}\u{0131}k senden ka\u{00E7}ar. K\u{00F6}\u{015F}eye s\u{0131}k\u{0131}\u{015F}t\u{0131}r, 3 KERE yakala. \u{00C7}ok ka\u{00E7}\u{0131}nca yorulur ve yava\u{015F}lar.", "The light runs away. Corner it and catch it 3 TIMES. It gets tired and slows down.", "La luz huye. Acorr\u{00E1}lala y atr\u{00E1}pala 3 VECES. Se cansa y va m\u{00E1}s lenta."},
            renk = {"Beyaz karoya bas, duvarda yanan renklerin s\u{0131}ras\u{0131}n\u{0131} izle. Sonra yerdeki karolara AYNI SIRAYLA bas.", "Step on the white tile, watch the colour order on the wall, then step on the tiles in the SAME ORDER.", "Pisa la losa blanca, mira el orden de colores y pisa las losas en el MISMO ORDEN."},
            isik = {"Bast\u{0131}\u{011F}\u{0131}n karo ve yan\u{0131}ndakiler de\u{011F}i\u{015F}ir. Dokuzunu da YAK. K\u{0131}rm\u{0131}z\u{0131} karo ba\u{015F}a al\u{0131}r.", "A tile flips itself and its neighbours. LIGHT all nine. The red tile resets.", "Cada losa cambia a s\u{00ED} misma y a sus vecinas. ENCIENDE las nueve. La roja reinicia."},
            heykel = {"\u{00DC}\u{00E7} heykeli de KAPIYA bakt\u{0131}r. Yerdeki renkli \u{00E7}izgi, karonun hangi heykeli \u{00E7}evirdi\u{011F}ini g\u{00F6}sterir. Do\u{011F}ru bakan\u{0131}n g\u{00F6}z\u{00FC} ye\u{015F}il olur.", "Turn all three statues to face the DOOR. The coloured line shows which statues a tile turns. Eyes go green when right.", "Gira las tres estatuas hacia la PUERTA. La l\u{00ED}nea de color muestra cu\u{00E1}les gira cada losa. Ojos verdes = bien."},
            sifre = {"3 rakam labirentin \u{00E7}\u{0131}kmaz sokaklar\u{0131}nda, duvarda yaz\u{0131}yor. Alt\u{0131}ndaki NOKTA SAYISI ka\u{00E7}\u{0131}nc\u{0131} rakam oldu\u{011F}unu s\u{00F6}yler.", "3 digits are on walls in dead ends. The number of DOTS below tells the position.", "Hay 3 d\u{00ED}gitos en paredes de callejones. Los PUNTOS indican la posici\u{00F3}n."},
            tas = {"Mavi ta\u{015F}\u{0131} mavi hedefe it: ge\u{00E7}it a\u{00E7}\u{0131}l\u{0131}r. Sonra k\u{0131}rm\u{0131}z\u{0131} ta\u{015F}\u{0131} arkadaki hedefe g\u{00F6}t\u{00FC}r. Siyah kare d\u{00FC}\u{015F}\u{00FC}r\u{00FC}r. X karosu ba\u{015F}a al\u{0131}r.", "Push the blue stone onto the blue target: the gate opens. Then bring the red stone to its target. Black squares drop it. X resets.", "Empuja la piedra azul a su meta: se abre la reja. Luego lleva la roja a la suya. Lo negro la tira. X reinicia."},
            duvar = {"Her karo, ayn\u{0131} RENKTEK\u{0130} iki duvar\u{0131} \u{00E7}evirir. Kendine yol a\u{00E7}, arkadaki ye\u{015F}il karoya ula\u{015F}.", "Each tile turns the two walls of the SAME COLOURS. Make a path to the green tile at the back.", "Cada losa gira los dos muros de SUS COLORES. Abre camino hasta la losa verde del fondo."},
            iki = {"\u{0130}ki mavi karoya da 10 saniye i\u{00E7}inde bas. Tek ba\u{015F}\u{0131}naysan birine bas, ko\u{015F}arak \u{00F6}b\u{00FC}r\u{00FC}ne git.", "Press both blue tiles within 10 seconds. Alone? Press one and run to the other.", "Pisa las dos losas azules en 10 segundos. Si est\u{00E1}s solo, corre de una a otra."},
            bilmece = {"\u{00DC}\u{00E7} heykelden biri FARKLI: rengi, g\u{00F6}z\u{00FC} ya da omzu. Onun arkas\u{0131}ndaki kap\u{0131}dan ge\u{00E7}. Yanl\u{0131}\u{015F} kap\u{0131}n\u{0131}n arkas\u{0131} \u{00E7}ukur.", "One of the three statues is DIFFERENT: colour, eyes or shoulder. Take the door behind it. The others hide a pit.", "Una estatua es DISTINTA: color, ojos u hombro. Usa la puerta tras ella. Las otras esconden un pozo."},
        }
        local kr = Instance.new("Frame", gui); kr.Name = "MRLUK_Kart"; kr.Size = UDim2.new(0, 330, 0, 104); kr.Position = UDim2.new(0.5, -165, 0, 62); kr.BackgroundColor3 = Color3.fromRGB(20, 22, 30); kr.BackgroundTransparency = 0.08; kr.BorderSizePixel = 0; kr.Visible = false; corner(kr, UDim.new(0, 10))
        local cz_ = Instance.new("Frame", kr); cz_.Size = UDim2.new(0, 5, 1, -16); cz_.Position = UDim2.new(0, 6, 0, 8); cz_.BorderSizePixel = 0; corner(cz_, UDim.new(0, 3))
        local function kt(y, h, sz, f) local t = Instance.new("TextLabel", kr); t.BackgroundTransparency = 1; t.Position = UDim2.new(0, 20, 0, y); t.Size = UDim2.new(1, -30, 0, h); t.Font = f; t.TextSize = sz; t.TextColor3 = Color3.new(1, 1, 1); t.TextXAlignment = Enum.TextXAlignment.Left; t.TextYAlignment = Enum.TextYAlignment.Top; t.TextWrapped = true; t.Text = "" return t end
        local ka, kb = kt(8, 20, 15, Enum.Font.GothamBold), kt(31, 68, 12, Enum.Font.Gotham)
        local sr = Instance.new("TextButton", gui); sr.Name = "MRLUK_Soru"; sr.Size = UDim2.new(0, 46, 0, 46); sr.Position = UDim2.new(0.5, 156, 0, 8); sr.BackgroundColor3 = Color3.fromRGB(70, 110, 210); sr.BorderSizePixel = 0; sr.Font = Enum.Font.GothamBold; sr.TextSize = 24; sr.TextColor3 = Color3.new(1, 1, 1); sr.Text = "?"; sr.Visible = false; corner(sr, UDim.new(0, 10))
        local bn = Instance.new("TextLabel", gui); bn.Name = "MRLUK_Bolge"; bn.BackgroundTransparency = 1; bn.Size = UDim2.new(1, 0, 0, 60); bn.Position = UDim2.new(0, 0, 0.2, 0); bn.Font = Enum.Font.GothamBold; bn.TextSize = 40; bn.TextTransparency = 1; bn.TextStrokeTransparency = 1; bn.Text = ""
        local kz = Instance.new("Frame", gui); kz.Name = "MRLUK_Kirmizi"; kz.Size = UDim2.new(1, 0, 1, 80); kz.Position = UDim2.new(0, 0, 0, -40); kz.BackgroundColor3 = Color3.fromRGB(255, 30, 30); kz.BackgroundTransparency = 1; kz.BorderSizePixel = 0; kz.Active = false; kz.ZIndex = 0
        sr.MouseButton1Click:Connect(function() if G.kart and os.clock() < G.kart then G.kart = nil else G.kart = os.clock() + 12 end end)
        local isr
        G.kartSil = function() for _, e in ipairs({kr, sr, bn, kz}) do pcall(function() e:Destroy() end) end if isr then pcall(function() isr:Destroy() end) end end
        G.kartTik = function(now)
            local me = M.me; local O
            if me then for _, r in ipairs(P.odalar) do if not r.ok then for _, q in ipairs(r.pl or {}) do if q.p == Players.LocalPlayer then O = r end end end end end
            if O and not O.gor_ then O.gor_ = true; G.kart = now + 7 end
            if O then O.gt = O.gt or now end
            G.kO = O; sr.Visible = O ~= nil; kr.Visible = O ~= nil and G.kart ~= nil and now < G.kart
            if kr.Visible then local c = TM[O.t].nx; cz_.BackgroundColor3 = Color3.fromRGB(c[1], c[2], c[3]); ka.Text = BUL[O.ad].ad; kb.Text = L(unpack(KT[O.ad])) end
            -- ipucu: 60 sn cozulmezse ilk basilacak yer parlar (sadece sende)
            local px, pz; if O and O.ipk and now - O.gt > 60 then local k, a, b = pcall(O.ipk); if k then px, pz = a, b end end
            if px then
                if not isr then isr = Instance.new("Part"); isr.Name = "MRLUK_Ipucu"; isr.Anchored = true; isr.CanCollide = false; isr.CanTouch = false; isr.CanQuery = false; isr.Material = Enum.Material.Neon; isr.Color = Color3.fromRGB(120, 255, 160); isr.Size = Vector3.new(1.6, 9, 1.6); isr.Parent = game:GetService("Workspace")
                    yaz(L("\u{0130}pucu: ye\u{015F}il \u{0131}\u{015F}\u{0131}\u{011F}\u{0131}n oldu\u{011F}u yerden ba\u{015F}la", "Hint: start at the green light", "Pista: empieza en la luz verde"), 5) end
                isr.CFrame = W * O.F * CFrame.new(px * O.S, 12 + math.sin(now * 4), pz * O.S) * CFrame.Angles(0, now * 2, 0); isr.Transparency = 0.35
            elseif isr then isr:Destroy(); isr = nil end
            -- bolge adi
            if me and me.l then for ki, K in ipairs(P.kat) do if me.l.Y > K.F0 - 2 and me.l.Y < K.F0 + P.H then local c = G.hucre(K, me.l); if c then local z = ki * 100 + K.zt[c]; if z ~= G.zon then G.zon = z; local T = TM[K.tm[K.zt[c] + 1]]; bn.Text = L(unpack(T.ad)):upper(); bn.TextColor3 = Color3.fromRGB(T.nx[1], T.nx[2], T.nx[3]); G.bnt = now end end end end end
        end
        G.kartKare = function(now)
            local a = G.bnt and now - G.bnt or 9; local g = a < 0.4 and a / 0.4 or a < 2 and 1 or math.max(0, 1 - (a - 2) / 0.8)
            if g > 0 or bn.TextTransparency < 1 then bn.TextTransparency = 1 - g; bn.TextStrokeTransparency = 1 - g * 0.6; bn.TextSize = 40 + (1 - math.min(1, a / 0.4)) * 18 end
            local r = G.kirmizi and now - G.kirmizi or 9; if r < 0.7 or kz.BackgroundTransparency < 1 then kz.BackgroundTransparency = math.min(1, 0.55 + r * 0.7) end
        end
        -- tavan golge yapmasin (kendi ekraninda): iceri isik girer
        task.spawn(function() for _, b in ipairs(P.tvL or {}) do local m = o.c and o.c[b]; if m then pcall(function() for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") then q.CastShadow = false end end end) end end end)
        -- ---- kucuk pencere
        local w = Instance.new("Frame", gui); w.Name = "MRLUK_Labirent"; w.Size = UDim2.new(0, 300, 0, 46); w.Position = UDim2.new(0.5, -150, 0, 8); w.BackgroundColor3 = Color3.fromRGB(22, 24, 31); w.BackgroundTransparency = 0.1; w.BorderSizePixel = 0; w.Active = true; corner(w, UDim.new(0, 8))
        local function lb(y, s, c) local t = Instance.new("TextLabel", w); t.BackgroundTransparency = 1; t.Position = UDim2.new(0, 8, 0, y); t.Size = UDim2.new(1, -86, 0, 19); t.Font = Enum.Font.GothamBold; t.TextSize = s; t.TextColor3 = c; t.TextXAlignment = Enum.TextXAlignment.Left; t.TextTruncate = Enum.TextTruncate.AtEnd; t.Text = "" return t end
        local a, b = lb(4, 12, Color3.new(1, 1, 1)), lb(23, 11, Color3.fromRGB(255, 220, 110))
        local x = Instance.new("TextButton", w); x.Size = UDim2.new(0, 70, 0, 30); x.Position = UDim2.new(1, -77, 0, 8); x.BorderSizePixel = 0; x.Font = Enum.Font.GothamBold; x.TextSize = 11; x.TextColor3 = Color3.new(1, 1, 1); corner(x, UDim.new(0, 6))
        x.MouseButton1Click:Connect(function() D.mvPause() end)
        G.ciz = function(now)
            local rk = REK[P.boy .. (P.tuz and "" or "0")]
            a.Text = (G.t0 and sureYaz(now - G.t0) or "0:00") .. L("  d\u{00FC}\u{015F}me ", "  falls ", "  ca\u{00ED}das ") .. G.dus .. L("  k\u{00FC}re ", "  orbs ", "  orbes ") .. G.kn .. "/3" .. L("  nokta ", "  point ", "  punto ") .. G.cp .. "/" .. #P.cp
            b.Text = M.pau and L("Tuzaklar durdu", "Traps paused", "Trampas en pausa") or now < (G.msgT or 0) and G.msg or rk and L("Rekor ", "Record ", "R\u{00E9}cord ") .. sureYaz(rk) or L("3 bulmaca, 3 k\u{00FC}re, 1 sand\u{0131}k", "3 puzzles, 3 orbs, 1 chest", "3 puzles, 3 orbes, 1 cofre")
            x.Text = M.pau and L("DEVAM", "RESUME", "SEGUIR") or L("DURDUR", "PAUSE", "PARAR"); x.BackgroundColor3 = M.pau and Color3.fromRGB(45, 120, 70) or Color3.fromRGB(150, 55, 55)
        end
        pcall(GENV.MRLUK_DRAG, w, "labirent")
        G.son = function() pcall(function() w:Destroy() end) end
        return G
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
                        if l and math.abs(l.X - b[5]) < b[2] + 1 and math.abs(l.Y - b[6]) < b[3] + 2 and math.abs(l.Z - b[7]) < b[4] + 1 and (not G.dokun or G.dokun(it, q.r.Position, (b[1] == "x" and 1.3 or 1.8) + math.min(2.5, v.Magnitude * dt), C)) then if b[1] == "x" then pcall(G.yakala, q) else pcall(G.temas, it, e, v, w, C) end end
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
                if k == 0 and al and (it.rt or 0) < 3 then l[#l + 1] = it end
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
-- SON Labirent
