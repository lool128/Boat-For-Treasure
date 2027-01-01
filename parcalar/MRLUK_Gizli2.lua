-- MRLUK_Gizli2 surum=3 api=1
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
    -- ===== GIZLI 2 =====
    local RN = {{255, 60, 170}, {60, 220, 255}, {255, 190, 60}, {150, 90, 255}, {90, 255, 160}, {255, 90, 70}}
    local function yolu(s)   -- govde yolu: s = aci
        local r = 102 + 11 * sin(s * 2 + 1); return V3(sin(s) * r, 110 + 40 * sin(s * 0.5) + 9 * sin(s * 1.5), cos(s) * r)
    end
    local ARA, NB = 0.145, 17
    local function parcaT(s) local p, q = yolu(s - 0.03), yolu(s + 0.03); local up = V3(0, 1, 0) + V3(sin(s), 0, cos(s)) * (0.35 * sin(s * 2)); return yon((p + q) / 2, q - p, up) end   -- +z ileri
    D.uretici.gizli2 = function(tohum)
        local K = kit(tohum); local Y, R, f, A, kir, dal, sk, sec, o8, in_, kaya = K.Y, K.R, K.f, K.A, K.kir, K.dal, K.sk, K.sec, K.o8, K.in_, K.kaya
        local P = {oy = "Gizli2", rest = {}, isik = {{}, {}, {}, {}, {}, {}}, run = {}, gov = {}, tohum = tohum}
        local G1, G2, G3, G4, PAS, AH, MOR = {58, 60, 78}, {44, 46, 62}, {78, 82, 104}, {30, 31, 44}, {128, 78, 56}, {104, 84, 74}, {70, 52, 108}
        local function bolge(a) return floor((a % (2 * pi)) / (pi / 3)) % 6 + 1 end
        local function isikli(b) local l = P.isik[b]; l[#l + 1] = #Y.b end
        local RI = 168
        -- ---- taban: karanlik zemin, neon kanallar
        for i = 0, 23 do local a = i * pi / 12; for q = 0, 5 do local r = 18 + q * 34; A(CFrame.new(sin(a) * r, -62 - q * 0.05 - i % 2 * 0.04, cos(a) * r) * RY(i * 15), 2 * (r + 17) * math.tan(pi / 24) + 0.4, 2, 34.4, sk(q % 2 == 0 and G4 or G2, 0.3), {n = (i + q) % 3 == 0 and CO or (i + q) % 3 == 1 and ME or nil}) end
            for q = 0, 2 do local r = 60 + q * 52; A(CFrame.new(sin(a) * r, -60.6, cos(a) * r) * RY(i * 15), 2 * r * math.tan(pi / 24) + 0.3, 0.6, 2.2, ton(MOR, 1.6 + q * 0.3), {n = NE}) end; if i % 4 == 0 then A(CFrame.new(sin(a) * 118, -60.5, cos(a) * 118) * RY(i * 15), 2.2, 0.6, 118, {120, 70, 230}, {n = NE}) end end
        -- ---- orta kule
        for j = 0, 21 do local y = -62 + j * 18; local w = 46 - (j % 4) * 2.4 - j * 0.3; for q = 0, 3 do Y.add(0, y + 9, 0, w, 18.2, w * 0.42, sk(j % 2 == 0 and G1 or G2, 0.16), RY(q * 45 + j * 6), {n = q % 2 == 0 and ME or CO}) end
            o8(0, y + 18, 0, w + 4, 1.6, G3, {n = ME}); for q = 0, 7 do local a = q * pi / 4 + j; local v = pol(a, w / 2 + 0.6, y + 9); A(CFrame.new(v.X, v.Y, v.Z) * RY(math.deg(a)), 1.2 + q % 3, 10 + q % 2 * 4, 1.8, q % 3 == 0 and RN[(j + q) % 4 + 1] or sk(G3, 0.3), {n = q % 3 == 0 and NE or ME}) end end
        for i = 0, 9 do local a = i * pi / 5; local p; for j = 0, 10 do local y = -60 + j * 33; local v = pol(a + sin(j * 0.9) * 0.12, 27 + (j % 2) * 3, y); if p then kir(p, v, 3, 3, sk(i % 3 == 0 and PAS or G3, 0.2), {n = ME}, 45) end; p = v end end   -- borular
        -- ---- reaktor sahanligi (y 50) + ust halka (y 100)
        for _, e in ipairs({{50, 34, 70}, {100, 32, 56}}) do local yy, r0, r1 = e[1], e[2], e[3]; for i = 0, 31 do local a = i * pi / 16; local rm, L = (r0 + r1) / 2, r1 - r0; A(CFrame.new(sin(a) * rm, yy - 0.8 - i % 2 * 0.05, cos(a) * rm) * RY(i * 11.25), 2 * r1 * math.tan(pi / 32) + 0.3, 1.6, L, sk(i % 3 == 0 and G3 or G1, 0.16), {n = i % 2 == 0 and ME or CO})
                A(CFrame.new(sin(a) * (r1 + 0.6), yy - 3, cos(a) * (r1 + 0.6)) * RY(i * 11.25), 2 * r1 * math.tan(pi / 32) + 0.6, 7, 1.6, sk(G2, 0.3), {n = ME}); A(CFrame.new(sin(a) * (r1 + 1.5), yy - 2.6, cos(a) * (r1 + 1.5)) * RY(i * 11.25), 5, 1.2, 0.6, RN[i % 2 + 1], {n = NE}); A(CFrame.new(sin(a) * (r1 - 9), yy + 0.12, cos(a) * (r1 - 9)) * RY(i * 11.25), 7, 0.3, 0.8, RN[2], {n = NE})
                if i % 4 ~= 0 then A(CFrame.new(sin(a) * r1, yy + 2, cos(a) * r1) * RY(i * 11.25), 0.6, 4, 0.6, G3, {n = ME}); A(CFrame.new(sin(a) * r1, yy + 3.8, cos(a) * r1) * RY(i * 11.25), 2 * r1 * math.tan(pi / 32), 0.5, 0.6, {190, 196, 214}, {n = ME}) end
                if i % 2 == 0 then kir(pol(a, 22, yy - 26), pol(a, r1 - 6, yy - 2), 3, 3, G2, {n = ME}) end; if i % 4 == 2 and yy == 50 then local v = pol(a, 58, yy); local h = 5 + i % 3 * 3; o8(v.X, v.Y + h / 2, v.Z, 6, h, sk(G3, 0.2), {n = ME}); o8(v.X, v.Y + h + 0.6, v.Z, 7, 1.2, PAS, {n = ME}); Y.add(v.X, v.Y + h + 2.6, v.Z, 2.4, 3, 2.4, RN[i % 5 + 1], RY(45), {n = NE}) end end end
        -- ---- uc kat ahsap / demir yol + gecekondular
        local KT = {0, 50, 100}; local MER = {[0] = 0.55, [1] = 2.65}   -- merdiven acilari
        local function kulube(a, y, w, h, d, bb)
            local b = bolge(a); local c = sec({{74, 62, 82}, {92, 70, 66}, {60, 66, 92}, {104, 78, 60}, {66, 60, 74}, {84, 88, 100}}); local mt = sec({ME, BR, CO, WO, PL}); local rp = RN[b]
            in_(CFrame.new(sin(a) * (RI + 4 + d / 2), y, cos(a) * (RI + 4 + d / 2)) * RY(math.deg(a) + 180), function()   -- +z yola bakar
                local z = d / 2; Y.add(0, h / 2, 0, w, h, d, sk(c, 0.1), nil, {n = mt}); for q = 0, floor(w / 3.4) do Y.add(-w / 2 + q * 3.4, h / 2, z + 0.15, 0.6, h, 0.5, ton(c, 0.72), nil, {n = ME}) end; Y.add(0, h * 0.5, z + 0.3, w + 0.4, 0.8, 0.7, ton(c, 0.6), nil, {n = ME})
                local ds = f() < 0.5 and 1 or -1; Y.add(ds * w * 0.28, 3.6, z + 0.3, 4.2, 7.2, 0.8, sk(PAS, 0.3), nil, {n = f() < 0.5 and WO or ME}); Y.add(ds * w * 0.28, 7.6, z + 0.6, 5.4, 0.8, 1.6, G4, nil, {n = ME}); Y.add(ds * w * 0.28 + 1.3, 3.4, z + 0.8, 0.5, 0.5, 0.4, {230, 190, 90})
                for q = 0, 1 do local wx, wy = -ds * w * (0.1 + q * 0.24), (q == 0 or h < 14) and 5.2 or h - 4.4; Y.add(wx, wy, z + 0.3, 3.4, 3.6, 0.7, ton(f() < 0.55 and {255, 214, 130} or rp, 0.5), nil, {n = NE}); isikli(b); Y.add(wx, wy, z + 0.6, 0.4, 3.8, 0.5, G4); Y.add(wx, wy + 2.1, z + 0.6, 4.2, 0.6, 1, G4, nil, {n = ME}); Y.add(wx, wy - 2.1, z + 0.6, 4.2, 0.6, 1.2, G4, nil, {n = ME}) end
                local cat = sec({PAS, AH, {64, 96, 104}, {84, 88, 112}, {112, 58, 78}, {70, 84, 70}}); local eg = 8 + f() * 12; local n = max(3, floor(w / 3)); for q = 0, n - 1 do Y.add(-w / 2 + (q + 0.5) * w / n, h + 1.4 + (q % 2) * 0.35, 0.8, w / n + 0.1, 0.7, d + 4.6, sk(q % 2 == 0 and cat or ton(cat, 0.82), 0.2), RX(eg), {n = ME}) end   -- oluklu cati
                if f() < 0.55 then Y.add(-ds * w * 0.36, h * 0.62 + 1, z + 1.4, 2.8, 2.2, 2, {196, 200, 206}, nil, {n = PL}); Y.add(-ds * w * 0.36, h * 0.62 + 1, z + 2.5, 1.7, 1.7, 0.3, {70, 74, 84}, RZ(45), {n = ME}) end
                if f() < 0.6 then local sy, sx = h * 0.5 + 3 + f() * 3, (f() - 0.5) * w * 0.5; Y.add(sx, sy, z + 2.6, 1, 6.5, 3.6, G4, nil, {n = ME}); for g = 0, 2 do for _, u in ipairs({1, -1}) do Y.add(sx + u * 0.6, sy + 2 - g * 2, z + 2.6 + (g % 2) * 0.4, 0.3, 0.6 + g % 2 * 0.6, 2.4 - g % 2, ton(RN[(b + g) % 6 + 1], 0.45), nil, {n = NE}); isikli(b) end end end
                if f() < 0.5 then Y.add(w * 0.3, h + 4, -d * 0.2, 1.4, 6, 1.4, PAS, nil, {n = ME}); Y.add(w * 0.3, h + 7.4, -d * 0.2, 2.2, 0.8, 2.2, G4, nil, {n = ME}) else kir(V3(-w * 0.3, h + 1, 0), V3(-w * 0.3, h + 9, 0), 0.35, 0.35, G3, {n = ME}); Y.add(-w * 0.3, h + 9, 0, 0.9, 0.9, 0.9, {255, 60, 60}, nil, {n = NE}); Y.add(-w * 0.3, h + 6, 0, 3, 0.3, 0.3, G3, nil, {n = ME}) end
                if f() < 0.35 then for q = 0, 2 do Y.add(ds * w * 0.28 - 3 + q * 2.6, 9.2 - 0.1, z + 3.2, 2.6, 0.4, 5.2, q % 2 == 0 and ton(rp, 0.8) or {226, 220, 214}, RX(16), {n = PL}) end end end)
        end
        for kt, y in ipairs(KT) do
            for i = 0, 71 do local a = i * pi / 36; local w = 2 * RI * math.tan(pi / 72); for q = 0, 2 do local r = RI - 17 + q * 6.6 + 0.4; A(CFrame.new(sin(a) * r, y - 0.5 - f() * 0.12, cos(a) * r) * RY(i * 5 + f() * 3 - 1.5), 2 * r * math.tan(pi / 72) * (0.95 + f() * 0.08), 0.9, 6.4, sk(kt == 3 and G1 or AH, 0.26), {n = kt == 3 and ME or q % 2 == 0 and WO or SW}) end
                A(CFrame.new(sin(a) * (RI + 8), y - 1, cos(a) * (RI + 8)) * RY(i * 5), 2 * (RI + 24) * math.tan(pi / 72), 1.6, 33, sk(G2, 0.2), {n = i % 2 == 0 and CO or ME})
                if i % 2 == 0 then kir(pol(a, RI - 18, y - 1.4), pol(a, RI + 2, y - 16), 1.4, 1.4, G2, {n = ME}) end
                local ka = false; for g = 0, 3 do if abs(wr(a - g * pi / 2)) * RI < 9 then ka = true end end; if kt < 3 and abs(wr(a - MER[kt - 1])) < 0.43 or kt > 1 and abs(wr(a - MER[kt - 2])) < 0.43 then ka = true end
                if not ka then local v = pol(a, RI - 20, y + 2.1); A(CFrame.new(v.X, v.Y, v.Z) * RY(i * 5), 0.7, 4.2, 0.7, G3, {n = ME}); A(CFrame.new(v.X, v.Y + 1.9, v.Z) * RY(i * 5), 13.2, 0.5, 0.6, PAS, {n = ME}); if i % 6 == 3 then A(CFrame.new(v.X, v.Y + 3.2, v.Z) * RY(i * 5 + 45), 1.4, 1.8, 1.4, ton(RN[bolge(a)], 0.5), {n = NE}); isikli(bolge(a)) end end end
            local a = 0.02; while a < 2 * pi - 0.06 do local w = 13 + f() * 8; local da = w / (RI + 8); if a + da > 2 * pi then break end; local ac = kt == 1 and abs(wr(a + da / 2)) * (RI + 8) < 8 + w / 2; if not ac then kulube(a + da / 2, y, w - 0.6, 11 + f() * 12, 14 + f() * 7) end; if f() < 0.45 and y < 100 then local w2 = w * 0.75; kulube(a + da / 2, y + 23.5, w2, 9 + f() * 6, 11) end; a = a + da end
            -- arka duvar
            for i = 0, 35 do local a1 = i * pi / 18; local ac = kt == 1 and i == 0; A(CFrame.new(sin(a1) * (RI + 28), y + (ac and 32 or 24), cos(a1) * (RI + 28)) * RY(i * 10), 36, ac and 35 or 51, 4, sk(G4, 0.4), {n = i % 3 == 0 and BR or i % 3 == 1 and CO or ME}); if i % 2 == 0 and not ac then kir(pol(a1, RI + 25, y), pol(a1 + 0.02, RI + 25, y + 46), 2.4, 2.4, sk(PAS, 0.3), {n = ME}, 45) end end
        end
        for i = 0, 35 do local a = i * pi / 18; for q = 0, 1 do A(CFrame.new(sin(a) * (RI + 27), q == 0 and -31.5 or 161, cos(a) * (RI + 27)) * RY(i * 10), 36, q == 0 and 61 or 24, 4, sk(q == 0 and G2 or G4, 0.3), {n = (i + q) % 3 == 0 and ME or CO}) end; local v = pol(a, RI + 24, -34); A(CFrame.new(v.X, v.Y, v.Z) * RY(i * 10), 1.2, 44, 0.8, i % 3 == 0 and RN[1] or i % 3 == 1 and RN[4] or sk(PAS, 0.2), {n = i % 3 < 2 and NE or ME}); A(CFrame.new(v.X, 160, v.Z) * RY(i * 10), 14, 2, 1, RN[bolge(a)], {n = NE})
            if i % 3 == 0 then local u = pol(a, 128, 20 + (i * 13) % 90); A(CFrame.new(u.X, u.Y, u.Z) * RY(i * 10 + 20) * RZ(8), 90, 5, 26, i % 2 == 0 and {150, 70, 240} or {70, 90, 240}, {n = GL, tr = 0.82, cc = 0}) end end   -- alt / ust duvar, mor sis
        for g = 0, 1 do local y = KT[g + 1]; for i = 0, 34 do local a = MER[g] - 0.31 + i * 0.0182; local v = pol(a, RI - 25, y + 0.7 + i * 1.42); A(CFrame.new(v.X, v.Y - 0.4, v.Z) * RY(math.deg(a)), 4.2, 1, 9, sk(PAS, 0.2), {n = ME}); if i % 4 == 0 then for _, u in ipairs({1, -1}) do A(CFrame.new(v.X, v.Y, v.Z) * RY(math.deg(a)) * CFrame.new(0, 2, u * 4.4), 0.5, 4, 0.5, G3, {n = ME}) end; A(CFrame.new(v.X, v.Y + 0.2, v.Z) * RY(math.deg(a)), 0.5, 0.3, 8.6, RN[2], {n = NE}) end end   -- merdivenler
            for _, q in ipairs({-0.335, 0.335}) do local v = pol(MER[g] + q, RI - 23.4, y + (q > 0 and 49.5 or -0.5)); A(CFrame.new(v.X, v.Y, v.Z) * RY(math.deg(MER[g] + q)), 9, 1, 12, PAS, {n = ME}) end end
        for g = 0, 3 do local a = g * pi / 2; for i = 0, 15 do local r = 71 + i * 5; A(CFrame.new(sin(a) * r, 49.4, cos(a) * r) * RY(g * 90), 9, 1, 5.1, sk(i % 2 == 0 and G1 or G3, 0.16), {n = ME}); for _, u in ipairs({1, -1}) do if i % 2 == 0 then A(CFrame.new(sin(a) * r, 51.8, cos(a) * r) * RY(g * 90) * CFrame.new(u * 4.4, 0, 0), 0.5, 4, 0.5, G3, {n = ME}); A(CFrame.new(sin(a) * r, 53.6, cos(a) * r) * RY(g * 90) * CFrame.new(u * 4.4, 0, 2.5), 0.5, 0.5, 10.2, {190, 196, 214}, {n = ME}) end; if i % 2 == 1 then A(CFrame.new(sin(a) * r, 49.6, cos(a) * r) * RY(g * 90) * CFrame.new(u * 4.7, 0, 0), 0.4, 0.8, 4, RN[g + 1], {n = NE}) end end end; kir(pol(a, 40, 20), pol(a, 96, 48), 3.4, 3.4, G2, {n = ME}); kir(pol(a, RI, 22), pol(a, 110, 48), 3.4, 3.4, G2, {n = ME}) end   -- kopruler y50
        -- ---- ust plaka alti (borular, kirik kenar) + gokdelenler
        for i = 0, 35 do local a = i * pi / 18; for q = 0, 2 do local r = 130 + q * 28; A(CFrame.new(sin(a) * r, 172 + q * 3 - i % 2 * 0.1, cos(a) * r) * RY(i * 10), 2 * (r + 14) * math.tan(pi / 36) + 0.4, 6, 28.6, sk(q == 1 and G2 or G4, 0.24), {n = (i + q) % 2 == 0 and ME or CO}) end
            A(CFrame.new(sin(a) * 115, 176, cos(a) * 115) * RY(i * 10), 21, 16, 4, sk(G3, 0.16), {n = CO}); A(CFrame.new(sin(a) * 112.6, 171, cos(a) * 112.6) * RY(i * 10), 8, 1.4, 1, RN[i % 2 == 0 and 4 or 1], {n = NE})
            for q = 1, 4 do local r = 122 + f() * 66; local a1 = a + (f() - 0.5) * 0.16; local v = pol(a1, r, 166 - f() * 5); local w = 4 + f() * 11; A(CFrame.new(v.X, v.Y, v.Z) * RY(i * 10), w, 6 + f() * 9, 4 + f() * 12, sk(q % 2 == 0 and G1 or G2, 0.4), {n = q % 2 == 0 and ME or nil}); if q == 1 then Y.add(v.X, v.Y - 7, v.Z, 1, 1, 1, sec({{255, 70, 70}, {90, 255, 160}, {90, 160, 255}}), nil, {n = NE}) end end end
        for i = 1, 54 do local a = i * 2 * pi / 54 + f() * 0.08; local r = (i % 3 == 0) and 142 or (i % 3 == 1) and 172 or 200; local w = 20 + f() * 12; local h = 56 + f() * 120 + (i % 7 == 0 and 60 or 0); local v = pol(a, r, 180); local mt = sec({CO, GL, ME, PL}); in_(CFrame.new(v.X, v.Y, v.Z) * RY(math.deg(a)), function()
                Y.add(0, h / 2, 0, w, h, w * 0.9, sk({62, 68, 98}, 0.36), nil, {n = mt}); Y.add(0, h + 3, 0, w * 0.66, 6, w * 0.6, G1, nil, {n = CO}); for q = 0, 3 do if f() < 0.85 then local cx = -w * 0.36 + q * w * 0.24; local hh = h * (0.4 + f() * 0.5); local rr = f() < 0.24 and sec(RN) or sec({{255, 222, 150}, {190, 220, 255}, {255, 200, 120}}); Y.add(cx, h * 0.96 - hh / 2, -w * 0.455, w * 0.07, hh, 0.5, rr, nil, {n = NE}) end end; if f() < 0.9 then Y.add((f() - 0.5) * w * 0.5, h * 0.5, w * 0.455, w * 0.08, h * 0.8, 0.5, sec({{255, 222, 150}, {190, 220, 255}, RN[1], RN[2]}), nil, {n = NE}) end; for q = 1, 3 do Y.add(0, h * q / 4, 0, w + 0.9, 1.4, w * 0.94, G4, nil, {n = ME}) end; if i % 4 == 0 then Y.add(0, h + 18, 0, 1, 26, 1, G3, nil, {n = ME}); Y.add(0, h + 31, 0, 2, 2, 2, {255, 50, 50}, RX(45), {n = NE}) end end) end
        -- ---- isik huzmeleri, kablolar, tabela
        for i = 0, 8 do local a = i * 0.7 + 0.3; kir(pol(a, 96, 232), pol(a + 0.35, 58 + i * 7, -20), 7 + i % 3 * 3, 1.4, i % 2 == 0 and {190, 170, 255} or {255, 226, 170}, {n = GL, tr = 0.75, cc = 0}) end
        for i = 1, 26 do local a = i * 0.61; local y = KT[i % 3 + 1] + 26 + f() * 10; local p, q = pol(a, RI - 2, y), pol(a + 0.5 + f() * 0.4, RI - 2, y + f() * 8 - 4); local pr = p; for j = 1, 6 do local t = j / 6; local z = p + (q - p) * t - V3(0, sin(t * pi) * 9, 0); kir(pr, z, 0.4, 0.4, {24, 24, 32}); if j < 6 and i % 2 == 0 then Y.add(z.X, z.Y - 1, z.Z, 1.2, 1.4, 1.2, ton(RN[(i + j) % 6 + 1], 0.5), RY(45), {n = NE}); isikli(bolge(math.atan2(z.X, z.Z))) end; pr = z end end
        -- ---- 6 jenerator (salter)
        local JN = {{pi / 6, 1}, {pi / 2 + 0.2, 2}, {pi * 5 / 6, 3}, {pi * 7 / 6, 1}, {pi * 1.5 + 0.2, 2}, {pi * 11 / 6, 3}}
        for i, e in ipairs(JN) do local v = pol(e[1], RI - 5.4, KT[e[2]]); in_(CFrame.new(v.X, v.Y, v.Z) * RY(math.deg(e[1]) + 180), function() o8(0, 0.7, 0, 7, 1.4, G3, {n = ME}); o8(0, 4.4, 0, 4.6, 6, G1, {n = ME}); for q = 0, 2 do o8(0, 2.6 + q * 2, 0, 5.4, 0.5, ton(RN[i], 0.35), {n = NE}); local l = P.run[i] and P.run[i].b or {}; l[#l + 1] = #Y.b - 1; l[#l + 1] = #Y.b; P.run[i] = {p = Y.T.Position, b = l} end; o8(0, 8, 0, 6, 1.2, G3, {n = ME}); Y.add(0, 10.4, 0, 2.6, 4, 2.6, ton(RN[i], 0.35), RY(45), {n = NE}); P.run[i].b[#P.run[i].b + 1] = #Y.b end) end
        -- ---- asansorler
        for g = 0, 1 do local a = 0.785 + g * pi; local v = pol(a, RI - 26, 0); local k = Y.har(v.X, 0, v.Z, {r = 900, lp = 1, a = {0, 1, 0}, k = {{0, 0, -61, 0, 0}, {4, 0, -61, 0, 0}, {9, 0, 0, 0, 0}, {13, 0, 0, 0, 0}, {17, 0, 50, 0, 0}, {21, 0, 50, 0, 0}, {25, 0, 100, 0, 0}, {29, 0, 100, 0, 0}, {40, 0, -61, 0, 0}}}); o8(v.X, -0.4, v.Z, 11, 1, G3, {k = k}); o8(v.X, -1.1, v.Z, 8, 0.4, RN[2], {k = k, n = NE}); for q = 0, 3 do local b = q * pi / 2 + a + pi / 4; Y.add(v.X + sin(b) * 6, 2, v.Z + cos(b) * 6, 0.6, 4, 0.6, PAS, nil, {k = k}) end
            for kt = 1, 3 do local u = pol(a, RI - 19.6, KT[kt] - 0.5); A(CFrame.new(u.X, u.Y, u.Z) * RY(math.deg(a)), 9, 0.8, 2.6, PAS, {n = ME}) end end
        -- ---- ucan arabalar
        for i = 1, 14 do local a, r, y = i * 1.7, 78 + (i * 17) % 56, 14 + (i * 23) % 132; if abs(y - 50) < 9 then y = y + 18 end; local s = i % 2 == 0 and 1 or -1; local k = Y.har(0, y, 0, {r = 900, w = s * (13 + i % 5 * 3), a = {0, 1, 0}, e = {0, 2.5, 0}, s = 4 + i % 3}); local v = pol(a, r, y); local c = RN[i % 6 + 1]; in_(CFrame.new(v.X, v.Y, v.Z) * RY(math.deg(a) + 90 * s), function() local o = {k = k, cc = 0}; Y.add(0, 0, 0, 4.4, 1.5, 9, ton(c, 0.6), nil, o); Y.add(0, 1.3, -0.6, 3.6, 1.3, 4.6, {30, 34, 50}, nil, o); Y.add(0, -0.9, 0, 3, 0.4, 6.4, c, nil, {k = k, n = NE, cc = 0}); for _, u in ipairs({1, -1}) do Y.add(u * 1.4, 0.1, 4.6, 1, 0.7, 0.4, {255, 250, 220}, nil, {k = k, n = NE, cc = 0}); Y.add(u * 1.4, 0.1, -4.6, 1, 0.6, 0.4, {255, 40, 50}, nil, {k = k, n = NE, cc = 0}) end end) end
        -- ---- cekirdek halkalari (kule tepesi, y 350)
        for i = 0, 2 do local k = Y.har(0, 350, 0, {r = 1400, w = (i == 1 and -1 or 1) * (24 + i * 9), a = ({{0, 1, 0}, {1, 0.3, 0}, {0, 0.3, 1}})[i + 1]}); local r = 24 + i * 11; for q = 0, 11 do local a = q * pi / 6; local v = pol(a, r); local cf = i == 0 and CFrame.new(v.X, 350, v.Z) * RY(q * 30) or i == 1 and CFrame.new(0, 350 + v.X, v.Z) * RX(-q * 30) * RZ(90) or CFrame.new(v.X, 350 + v.Z, 0) * RZ(-q * 30) * RX(90); A(cf, 2 * r * math.tan(pi / 12) + 0.6, q % 3 == 0 and 1.2 or 2.4, q % 3 == 0 and 1.2 or 2.4, q % 3 == 0 and RN[i + 1] or {206, 212, 230}, {k = k, n = q % 3 == 0 and NE or nil}) end end
        do local k = Y.har(0, 350, 0, {u = 1, r = 1400}); P.cek = k; for i = 0, 2 do Y.add(0, 350, 0, 13 - i * 0.6, 13 - i * 0.6, 13 - i * 0.6, ({{120, 230, 255}, {255, 255, 255}, {190, 130, 255}})[i + 1], RX(i * 30) * RZ(i * 45 + 15), {k = k, n = GL, tr = 0.45}); Y.add(0, 350, 0, 5, 5, 5, {255, 255, 255}, RX(i * 30 + 10) * RZ(i * 45), {k = k, n = i == 0 and NE or nil}) end end
        -- ---- makine ejder: govde zinciri
        local A1, A2, A3, AN = {214, 222, 240}, {60, 84, 168}, {38, 44, 74}, {90, 220, 255}
        for j = 0, NB do local C = parcaT(-j * ARA); local k = Y.har(0, 0, 0, {u = 1, r = 1400}); Y.h[k].p = {C.Position.X, C.Position.Y, C.Position.Z}; local o, n = {k = k, cc = 0}, {k = k, n = NE, cc = 0}; Y.T = C; local e = {k = k, R0 = C}; P.gov[j] = e
            if j == 0 then   -- bas
                Y.add(0, 3, 6, 15, 10, 18, A2, nil, o); Y.add(0, 6.4, 5, 12, 7, 20, A1, RX(6), o); Y.add(0, 2.2, 21, 10.5, 6.4, 16, A1, RX(5), o); Y.add(0, 5, 22, 6, 3.4, 15, A2, RX(9), o); Y.add(0, 0.6, 30.4, 8, 4, 5, A1, nil, o)
                for _, u in ipairs({1, -1}) do Y.add(u * 6.4, 6, 12.4, 2.4, 2.6, 5, {255, 110, 40}, RY(u * 14) * RZ(u * 20), n); Y.add(u * 6.3, 8.6, 12, 4.4, 1.6, 9, A3, RY(u * 12) * RZ(u * -24), o); Y.add(u * 2.6, 3.2, 32.6, 1.4, 1.4, 1, {20, 22, 34}, nil, o); for q = 0, 4 do Y.add(u * (4.6 - q * 0.3), -1.9, 16 + q * 3.6, 1, 3.2 - q % 2, 1.2, {250, 250, 255}, RX(180) * RY(45), o) end
                    for q = 0, 5 do K.kir(V3(u * (4 + q * 0.9), 7 - q * 1.5, -1), V3(u * (9 + q * 2.4), 17 - q * 4.4, -20 + q * 1.6), 2.6 - q * 0.2, 1.8, q % 2 == 0 and A1 or A2, o) end; K.kir(V3(u * 5, 8, 0), V3(u * 11, 22, -24), 3, 3, A3, o); K.kir(V3(u * 11, 22, -24), V3(u * 10, 30, -40), 1.8, 1.8, AN, n) end
                for q = 0, 4 do Y.add(0, 10 + q * 0.4, 8 - q * 4.6, 1.8, 6 + q * 1.6, 4, q % 2 == 0 and A1 or AN, RX(-34), q % 2 == 0 and o or n) end; Y.add(0, -2, 8, 11, 3, 14, A3, nil, o); Y.add(0, -1.4, 18, 5.6, 0.5, 12, {255, 130, 50}, nil, n)
                local kc = Y.har(0, -3, 3, {u = 1, r = 1400}); P.cene = kc; Y.add(0, -6, 14, 9.4, 3, 22, A2, RX(16), {k = kc, cc = 0}); Y.add(0, -8.4, 22, 7, 2.6, 8, A1, RX(12), {k = kc, cc = 0}); for _, u in ipairs({1, -1}) do for q = 0, 3 do Y.add(u * 3.6, -5.2 - q * 0.9, 12 + q * 3.6, 0.9, 2.8, 1, {250, 250, 255}, RY(45), {k = kc, cc = 0}) end end
                local ka = Y.har(0, -2, 34, {u = 1, r = 1400}); P.alev = ka; for q = 0, 6 do local w = 4 + q * 2.6; Y.add(0, -2 - q * 0.5, 38 + q * 7, w * 0.24, w * 0.24, 9, q < 2 and {255, 255, 240} or q < 4 and {120, 230, 255} or {90, 120, 255}, RZ(q * 25), {k = ka, n = NE, cc = 0}); Y.add(0, -2 - q * 0.5, 38 + q * 7, w, w, 8, q < 2 and {220, 250, 255} or q < 4 and {120, 230, 255} or {90, 120, 255}, RZ(q * 25 + 45), {k = ka, n = GL, tr = 0.35, cc = 0}) end
            else local g = j < 4 and 0.8 + j * 0.07 or 1.05 - (j - 4) * 0.062; local w = 15 * g; Y.add(0, 0, 0, w, w * 0.8, 13.4, A2, nil, o); Y.add(0, 0, 0, w * 0.8, w, 12.6, A3, nil, o); Y.add(0, w * 0.44, 0.6, w * 0.86, w * 0.3, 11.6, A1, RX(-7), o); for _, u in ipairs({1, -1}) do Y.add(u * w * 0.5, 0, 0.6, w * 0.16, w * 0.6, 11, A1, RY(u * 6), o); Y.add(u * w * 0.52, -w * 0.1, 0, 0.5, 1.2, 8, AN, nil, n); K.kir(V3(u * w * 0.4, w * 0.4, 0), V3(u * w * 0.86, w * 0.86, -8), 2 * g, 1.4 * g, j % 2 == 0 and A1 or A2, o) end
                Y.add(0, -w * 0.5 - 0.1, 0, w * 0.4, 0.5, 8, {255, 140, 60}, nil, n); K.kir(V3(0, w * 0.5, 1), V3(0, w * 1.02, -8), 2.4 * g, 3 * g, A1, o); Y.add(0, 0, -6.6, w * 0.42, w * 0.42, 0.4, AN, RZ(45), {k = k, n = NE, cc = 0})
                if j == 3 or j == 9 then for _, u in ipairs({1, -1}) do local p0, p1, p2 = V3(u * w * 0.4, -2, 2), V3(u * w * 1.2, -9, -4), V3(u * w * 1.3, -15, 6); K.kir(p0, p1, 3.4, 3.4, A2, o); K.kir(p1, p2, 2.6, 2.6, A1, o); for q = -1, 1 do K.kir(p2, p2 + V3(q * 3, -4, 5), 1.1, 1.1, AN, n) end end end
                if j == NB then for q = -2, 2 do K.kir(V3(0, 0, -5), V3(q * 7, abs(q) * -1 + 6, -26 + abs(q) * 4), 2.4, 1, q % 2 == 0 and A1 or AN, q % 2 == 0 and o or n) end end end
            Y.T = I0 end
        for k, h in ipairs(Y.h) do P.rest[k] = h.p end
        -- giris: yolun disindan iceri tunel (+z, kat y 0)
        for i = 0, 11 do local z = RI + 2 + i * 6; Y.add(0, -0.4 + 0.42, z, 12, 0.5, 6, sk(G3, 0.16), nil, {n = ME}); for _, u in ipairs({1, -1}) do Y.add(u * 5.4, 0.5, z, 0.6, 0.5, 5, RN[i % 2 + 1], nil, {n = NE}); if z > RI + 28 then Y.add(u * 7, 6, z, 2, 13, 6, sk(G1, 0.2), nil, {n = CO}) end end; if z > RI + 28 then Y.add(0, 13, z, 16, 2, 6, sk(G2, 0.2), nil, {n = CO}); Y.add(0, 11.8, z, 5, 0.5, 1.4, {255, 226, 170}, nil, {n = NE}) end end
        P.gir = {0, 3, RI + 64}
        K.bol()
        return {blocks = Y.b, har = Y.h, gir = P.gir, oyun = P}
    end
    -- 6 jenerator: dokununca o bolgenin isiklari yanar; hepsi yaninca cekirdek calisir
    D.oyunlar.Gizli2 = function(M, P, W, o)
        local G = sahneOyun(M, P, W, o); local poz = G.poz; local yan, n, son, sa, s0, a1, b1, ck = {}, 0, nil, 0, 0, nil, nil, nil
        G.tasYak = function(i) if yan[i] or not P.run[i] then return end
            yan[i] = true; n = n + 1; G.boya(P.run[i].b, RN[i]); G.boya(P.isik[i], RN[i]); G.yaz(L_("Jenerat\u{00F6}r a\u{00E7}\u{0131}ld\u{0131}  ", "Generator on  ", "Generador encendido  ") .. n .. "/6", 5); log("GIZLI2 | jenerator " .. i .. " | " .. n .. "/6")
            if n >= 6 then son = sa; G.yaz(L_("\u{015E}EH\u{0130}R UYANDI!", "THE CITY IS AWAKE!", "\u{00A1}LA CIUDAD DESPERT\u{00D3}!"), 12); task.spawn(function() for t = 1, 6 do task.wait(1.3); if M.end_ or not son then return end for i = 1, 6 do G.boya(P.isik[i], RN[(i + t - 1) % 6 + 1]) end end end) end end
        G.bastan = function() for i = 1, 6 do if yan[i] then G.boya(P.run[i].b, RN[i], 0.35); G.boya(P.isik[i], RN[i], 0.4) end end yan, n, son = {}, 0, nil; G.yaz(L_("Elektrik kesildi", "Power is out", "Sin electricidad"), 3) end
        G.durum = function() return {n = n, yan = yan, son = son, s = s0} end
        G.kare = function(now, dt) if M.pau then return end
            sa = sa + dt; s0 = s0 + dt * (son and 0.36 or 0.25)
            for j, e in pairs(P.gov) do local C = parcaT(s0 - j * ARA); poz(e.k, j == 0 and C * CFrame.Angles(math.rad(5 * sin(sa * 1.3)), math.rad(7 * sin(sa * 0.9)), 0) or C, e.R0); if j == 0 then local H = C * CFrame.Angles(math.rad(5 * sin(sa * 1.3)), math.rad(7 * sin(sa * 0.9)), 0); local t = sa % (son and 9 or 15); local ac = t < 0.6 and t / 0.6 or t < 3.4 and 1 or t < 4 and (4 - t) / 0.6 or 0.12 + 0.1 * sin(sa * 2)
                    local q = CFrame.new(0, -3, 3); poz(P.cene, H * q * CFrame.Angles(math.rad(26 * ac), 0, 0) * q:Inverse(), e.R0); G.al = t > 0.7 and t < 3.3; if G.al then local g = 1 + 0.02 * sin(sa * 30); poz(P.alev, H * CFrame.new(0, 0.4 * sin(sa * 26), 0) * CFrame.Angles(0, 0, sa * 7), e.R0) else poz(P.alev, CFrame.new(0, -900, 0), I0) end end end
            local u = son and min(1, (sa - son) / 3) or 0; poz(P.cek, CFrame.new(0, 14 * u + 2 * sin(sa), 0) * CFrame.new(0, 350, 0) * CFrame.Angles(sa * (0.4 + u), sa * (0.7 + 2 * u), 0) * CFrame.new(0, -350, 0), I0); G.ucKare(dt) end
        G.tik = function(now) G.boyaGonder(now); for _, q in ipairs(M.pp) do local l = G.Wi * q.pos; for i, e in ipairs(P.run) do if not yan[i] then local d = l - e.p; if d.X * d.X + d.Z * d.Z < 42 and d.Y > -2 and d.Y < 13 then G.tasYak(i) end end end end end
        a1, b1, ck = G.pencere("Gizli2", L_("BA\u{015E}TAN", "RESTART", "DE NUEVO"), function() G.bastan() end); ck.BackgroundColor3 = Color3.fromRGB(90, 220, 255)
        G.ciz = function(now) a1.Text = L_("Jenerat\u{00F6}r ", "Generators ", "Generadores ") .. n .. "/6"; ck.Size = UDim2.new(n / 6, 0, 1, 0); b1.Text = now < (G.msgT or 0) and G.msg or son and L_("Tepedeki \u{00E7}ekirde\u{011F}e bak", "Look at the core on top", "Mira el n\u{00FA}cleo arriba") or floor(now / 6) % 2 == 0 and L_("Her katta 2 jenerat\u{00F6}r var, dokun", "2 generators on each level, touch them", "2 generadores por nivel, t\u{00F3}calos") or L_("Katlar: merdiven ya da asans\u{00F6}r", "Levels: stairs or elevator", "Niveles: escalera o ascensor") end
        return G
    end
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
        for _, ad in ipairs({"gizli2"}) do local f = D.uretici[ad]; for son, k in pairs(HB) do D.uretici[ad .. son] = function(t, o) return buyut(f(t, o), k, k > 1 and 1 / k or 1) end end end
        local oy = D.oyunlar.Gizli2
        D.oyunlar.Gizli2 = function(M, P, W, o)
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
-- SON Gizli2
