-- SPRB_Robot surum=4 api=1
-- Placer bunu kendisi indirir ve calistirir; tek basina calismaz. ROBOT YAP: arsadaki bloklardan robot; ben ne yaparsam onu yapar (yuru, zipla, dans)
local A = ...
if type(A) ~= "table" or A.api ~= 1 then pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "SPRB", Text = "Once SPRB_Placer_v7b.lua acilmali", Duration = 8}) end) return end
local GENV, LP, WS, log, notify = A.GENV, A.LP, A.WS, A.log, A.notify
local K, SR, L, UIS = GENV.SPRB_PKT, GENV.SPRB_SUR, GENV.SPRB_L, game:GetService("UserInputService")
if not (K and K.yazi and K.yazi.isle) then log("ROBOT | placer eski, guncelle") return end
do
    local Y = {l = {}, tohum = 1, yer = 1, yapi = true}   -- l: secili bloklar
    GENV.SPRB_ROBOT = Y
    local V, C = Vector3.new, Color3.fromRGB
    local ENC, BOS = 60, 0.3   -- en fazla parca, uzuvlar arasi bosluk (degerse yapisir, oynamaz)
    local draw
    -- ===== PARCA: olculer (esyada butun modelin kutusu) =====
    local function parca(m)
        local pp = m.Parent and m:FindFirstChild("PPart"); if not pp then return nil end
        local reg = GENV.SPRB_IsReg(m.Name) and m.Name ~= "BalloonBlock"
        local a, b = pp.Size * -0.5, pp.Size * 0.5
        if not reg then for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") and q ~= pp then
            local r = pp.CFrame:ToObjectSpace(q.CFrame); local x, y, z, s = r.RightVector, r.UpVector, r.LookVector, q.Size
            local h = V(math.abs(x.X) * s.X + math.abs(y.X) * s.Y + math.abs(z.X) * s.Z, math.abs(x.Y) * s.X + math.abs(y.Y) * s.Y + math.abs(z.Y) * s.Z, math.abs(x.Z) * s.X + math.abs(y.Z) * s.Y + math.abs(z.Z) * s.Z) * 0.5
            local p = r.Position
            a = V(math.min(a.X, p.X - h.X), math.min(a.Y, p.Y - h.Y), math.min(a.Z, p.Z - h.Z)); b = V(math.max(b.X, p.X + h.X), math.max(b.Y, p.Y + h.Y), math.max(b.Z, p.Z + h.Z))
        end end end
        local s = b - a
        local d = {s.X, s.Y, s.Z}; table.sort(d)
        return {m = m, reg = reg, s = s, o = (a + b) * 0.5, d = d, v = s.X * s.Y * s.Z, uz = d[3] / math.max(0.05, d[2]), kup = d[1] / math.max(0.05, d[3]), neon = m.Name:find("Neon") and true}
    end
    -- yonler: dunya X/Y/Z icin hangi boy (1 kisa, 2 orta, 3 uzun)
    local YON = {govde = {2, 3, 1}, govde2 = {3, 2, 1}, kalca = {3, 1, 2}, boyun = {1, 3, 2}, kafa = {2, 3, 1}, goz = {2, 3, 1}, anten = {1, 3, 2}, omuz = {2, 3, 1}, kol = {1, 3, 2}, kol2 = {1, 3, 2}, el = {1, 2, 3}, bacak = {1, 3, 2}, bacak2 = {1, 3, 2}, ayak = {2, 1, 3}, sirt = {2, 3, 1}, zirh = {2, 3, 1}}
    -- parcayi yerine gore cevir. donus: {p, R, s (cevrilmis boy)}. Blogun boyu hic degismez
    local function cevir(p, yer)
        if not p.reg then return {p = p, R = CFrame.new(), s = p.s, yer = yer} end   -- esya: dik durur, donmez
        local ek = {{"X", p.s.X, 1}, {"Y", p.s.Y, 2}, {"Z", p.s.Z, 3}}
        table.sort(ek, function(a, b) if a[2] ~= b[2] then return a[2] < b[2] end return a[3] < b[3] end)
        local w = YON[yer]
        local E = {V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)}
        local kol, boy = {}, {}
        for i = 1, 3 do local e = ek[w[i]]; kol[e[3]] = E[i]; boy[i] = e[2] end   -- yerel eksen e -> dunya ekseni i
        if kol[1]:Cross(kol[2]):Dot(kol[3]) < 0 then kol[3] = kol[3] * -1 end
        local x, y, z = kol[1], kol[2], kol[3]
        return {p = p, R = CFrame.new(0, 0, 0, x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z), s = V(boy[1], boy[2], boy[3]), yer = yer}
    end
    -- ===== DAGITIM: hangi blok neresi olacak =====
    local SIRA = {{"bacak2", 2}, {"kol2", 2}, {"ayak", 2}, {"el", 2}, {"kalca", 1}, {"govde2", 1}, {"omuz", 2}, {"boyun", 1}, {"goz", 2}, {"sirt", 2}, {"anten", 1}}   -- ilk 6: govde, kafa, 2 kol, 2 bacak
    local function dagit(P)
        local rs = Y.tohum * 7919 + 13
        local function rnd() rs = (rs * 48271) % 2147483647; return rs / 2147483647 end
        for _ = 1, 4 do rnd() end
        local kar = Y.tohum > 1 and 0.9 or 0   -- KARISTIR: secimler degisir
        table.sort(P, function(a, b) if a.v ~= b.v then return a.v > b.v end return tostring(a.m.Name) < tostring(b.m.Name) end)
        local N = {govde = 1, kafa = 1, kol = 2, bacak = 2}
        local kal = #P - 6
        for _, e in ipairs(SIRA) do if kal >= e[2] then N[e[1]] = e[2]; kal = kal - e[2] end end
        local lv = {}; for _, p in ipairs(P) do lv[p] = math.log(math.max(0.01, p.v)) end
        local dolu, G = {}, {}
        local function tek(yer, puan)
            if not N[yer] then return end
            local b, bp
            for _, p in ipairs(P) do if not dolu[p] then local q = puan(p) + rnd() * kar * 1.5; if not bp or q > bp then b, bp = p, q end end end
            if b then dolu[b] = true; G[yer] = G[yer] or {}; table.insert(G[yer], b) end
        end
        local function cift(yer, puan)   -- birbirine en cok benzeyen iki parca
            if N[yer] ~= 2 then return end
            local b, bp
            for i, p in ipairs(P) do if not dolu[p] then for j = i + 1, #P do local q = P[j]; if not dolu[q] then
                local f = math.abs(p.d[1] - q.d[1]) / (p.d[1] + q.d[1]) + math.abs(p.d[2] - q.d[2]) / (p.d[2] + q.d[2]) + math.abs(p.d[3] - q.d[3]) / (p.d[3] + q.d[3]) + (p.m.Name ~= q.m.Name and 0.4 or 0)
                local s = (puan(p) + puan(q)) / 2 - f * 5 + rnd() * kar
                if not bp or s > bp then b, bp = {p, q}, s end
            end end end end
            if b then dolu[b[1]] = true; dolu[b[2]] = true; G[yer] = b end
        end
        local reg = function(p, a) return p.reg and a or 0 end
        tek("govde", function(p) return (lv[p] + reg(p, 3)) end)
        tek("govde2", function(p) return lv[p] + reg(p, 3) end)
        tek("kafa", function(p) return p.kup * 4 + lv[p] * 0.5 + reg(p, 1) end)
        cift("goz", function(p) return (p.neon and 3 or 0) - lv[p] + reg(p, 1) end)
        tek("anten", function(p) return p.uz - lv[p] * 0.6 + reg(p, 0.5) end)
        cift("bacak", function(p) return p.uz * 0.8 + lv[p] * 0.7 + reg(p, 2) end)
        cift("bacak2", function(p) return p.uz * 0.8 + lv[p] * 0.6 + reg(p, 2) end)
        cift("kol", function(p) return p.uz + lv[p] * 0.4 + reg(p, 2) end)
        cift("kol2", function(p) return p.uz + lv[p] * 0.3 + reg(p, 1.5) end)
        cift("ayak", function(p) return lv[p] * 0.4 end)
        cift("el", function(p) return p.reg and 0 or 2 end)   -- esyalar el olur
        cift("omuz", function(p) return p.kup * 2 + reg(p, 1) end)
        tek("kalca", function(p) return lv[p] + reg(p, 2) end)
        tek("boyun", function(p) return p.kup - lv[p] * 0.5 + reg(p, 1) end)
        cift("sirt", function(p) return p.uz + (p.reg and 0 or 1) end)
        G.zirh = {}; for _, p in ipairs(P) do if not dolu[p] then G.zirh[#G.zirh + 1] = p end end
        return G
    end
    -- ===== YERLESIM: alt orta = 0, on taraf -Z. donus: parcalar {p, cf, s, ns, k}, oynayanlar (har) =====
    local function yap(l)
        local P, say = {}, {}
        for _, m in ipairs(l) do local p = parca(m); if p then P[#P + 1] = p; say[#say + 1] = p.d[3] end end
        if #P == 0 then return nil, L("Blok se\u{00E7}", "Select blocks", "Elige bloques") end
        table.sort(say); local orta = say[math.ceil(#say / 2)]
        local buyuk = 0
        for i = #P, 1, -1 do if P[i].d[3] > 20 and P[i].d[3] > orta * 4 then table.remove(P, i); buyuk = buyuk + 1 end end   -- zemin gibi dev parca robota alinmaz
        if #P < 6 then return nil, L("En az 6 blok gerekir", "At least 6 blocks needed", "Se necesitan 6 bloques") end
        table.sort(P, function(a, b) return a.v > b.v end)
        local fazla = 0
        while #P > ENC do table.remove(P); fazla = fazla + 1 end
        local G = dagit(P)
        local it, D = {}, 0.04   -- D: ayni uzvun parcalari bu kadar ic ice (yapissin)
        local function koy(e, x, y, z, k) it[#it + 1] = {p = e.p, s = e.s, k = k, yer = e.yer, x = x, y = y, z = z, cf = CFrame.new(x, y, z) * e.R * CFrame.new(e.p.o * -1)} end
        local function al(yer, i) local p = G[yer] and G[yer][i or 1]; return p and cevir(p, yer) or nil end
        -- bacaklar
        local bol = not Y.tekUzuv   -- diz ve dirsek ayri parca (bukulur); servo hic yetmezse tek parca
        local dk = {}   -- alt parcanin pivotu: 6/7 dirsek, 8/9 diz
        local B, bw, bh = {}, 0, 0
        for i = 1, 2 do
            local l2 = {}; for _, y in ipairs({"ayak", "bacak2", "bacak"}) do local e = al(y, i); if e then l2[#l2 + 1] = e end end
            local ayr = bol and G.bacak2 ~= nil
            local h, ww = 0, 0; for _, e in ipairs(l2) do ww = math.max(ww, e.s.X); h = h + e.s.Y - (ayr and e.yer == "bacak2" and -BOS or D) end
            B[i] = {l = l2, h = h, x = ww / 2 + BOS / 2 + 0.05, w = ww, a = ayr}; bh = math.max(bh, h); bw = math.max(bw, ww)
        end
        for i = 1, 2 do local y, sg = 0, i == 1 and 1 or -1
            for _, e in ipairs(B[i].l) do
                local alt = B[i].a and e.yer ~= "bacak"
                koy(e, sg * B[i].x, y + e.s.Y / 2, e.yer == "ayak" and -math.max(0, e.s.Z / 2 - 0.9 * e.s.X / 2) * 0.4 or 0, alt and i + 7 or i + 3)
                y = y + e.s.Y - D
                if B[i].a and e.yer == "bacak2" then dk[i + 7] = {sg * B[i].x, y + D + BOS / 2, 0}; y = y + D + BOS end
            end
            B[i].t = y
        end
        -- govde
        local y0 = bh + BOS; local y, tw = y0, 0
        local gv
        for _, a in ipairs({"kalca", "govde2", "govde"}) do local e = al(a); if e then koy(e, 0, y + e.s.Y / 2, 0); tw = math.max(tw, e.s.X); if a == "govde" then gv = {e = e, y = y + e.s.Y / 2} end; y = y + e.s.Y - D end end
        local omY = y + D
        local by = al("boyun"); if by then koy(by, 0, y + by.s.Y / 2, 0); y = y + by.s.Y - D end
        -- kafa (ayri parca, saga sola bakar)
        local kf = al("kafa"); local ky = y + D + BOS
        koy(kf, 0, ky + kf.s.Y / 2, 0, 1)
        for i = 1, 2 do local e = al("goz", i); if e then koy(e, (i == 1 and 1 or -1) * math.max(kf.s.X / 4, e.s.X / 2 + 0.05), ky + kf.s.Y * 0.6, -(kf.s.Z / 2 + e.s.Z / 2 - D), 1) end end
        local an = al("anten"); if an then koy(an, 0, ky + kf.s.Y + an.s.Y / 2 - D, 0, 1) end
        -- kollar
        local KL, kw, kh = {}, {0, 0}, 0
        for i = 1, 2 do
            local l2 = {}; for _, a in ipairs({"omuz", "kol", "kol2", "el"}) do local e = al(a, i); if e then l2[#l2 + 1] = e end end
            local h = 0; for _, e in ipairs(l2) do kw[i] = math.max(kw[i], e.s.X); h = h + e.s.Y - D end
            if bol and G.kol2 then h = h + BOS + D end
            KL[i] = l2; kh = math.max(kh, h)
        end
        local top = math.max(omY - 0.1, kh + 0.6)   -- kol uzunsa omuz yukari kayar, yere degmez
        local ic = tw / 2; if top - kh < bh + BOS then ic = math.max(ic, bw + BOS / 2 + 0.05) end   -- kol bacak hizasina iniyorsa disaridan
        if top > ky - BOS then ic = math.max(ic, kf.s.X / 2, by and by.s.X / 2 or 0) end
        for _, e in ipairs(it) do if e.k == 1 and top > e.y - e.s.Y / 2 - BOS then ic = math.max(ic, math.abs(e.x) + e.s.X / 2) end end
        local kx = {ic + BOS + kw[1] / 2, ic + BOS + kw[2] / 2}
        for i = 1, 2 do local yy, sg, alt = top, i == 1 and 1 or -1, false
            for _, e in ipairs(KL[i]) do
                if bol and e.yer == "kol2" then dk[i + 5] = {sg * kx[i], yy - D - BOS / 2, 0}; yy = yy - D - BOS; alt = true end
                koy(e, sg * kx[i], yy - e.s.Y / 2, 0, alt and i + 5 or i + 1); yy = yy - e.s.Y + D
            end
        end
        -- sirt ve zirh: govdeye yapisir; kola, kafaya, bacaga degecek parca alinmaz
        local ge, art = gv.e, 0
        local der = {}
        local function yapis(e, yon, sx, sy)
            local w, h = ge.s.X, ge.s.Y
            local x = sx * w / 4; if math.abs(x) + e.s.X / 2 > w / 2 + 0.1 then x = 0 end
            local yy = gv.y + sy * h / 4; if math.abs(yy - gv.y) + e.s.Y / 2 > h / 2 then yy = gv.y end
            if e.s.X / 2 > w / 2 + 0.1 or e.s.Y / 2 > h / 2 + 0.01 then return false end
            local d0 = 0   -- bu yerde daha once konanlarin ustune
            for _, q in ipairs(der) do if q.yon == yon and math.abs(q.x - x) < (q.w + e.s.X) / 2 and math.abs(q.y - yy) < (q.h + e.s.Y) / 2 then d0 = math.max(d0, q.d) end end
            koy(e, x, yy, yon * (ge.s.Z / 2 + d0 + e.s.Z / 2 - D))
            der[#der + 1] = {yon = yon, x = x, y = yy, w = e.s.X, h = e.s.Y, d = d0 + e.s.Z - D}
            return true
        end
        for i = 1, 2 do local e = al("sirt", i); if e and not yapis(e, 1, i == 1 and 1 or -1, 0) then art = art + 1 end end
        for i, p in ipairs(G.zirh) do
            local e = cevir(p, "zirh"); local j = i - 1
            if not yapis(e, math.floor(j / 4) % 2 == 0 and -1 or 1, j % 2 == 0 and 1 or -1, math.floor(j / 2) % 2 == 0 and 1 or -1) then art = art + 1 end
        end
        local a, b = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9)
        for _, e in ipairs(it) do local q = V(e.x, e.y, e.z); local u, w = q - e.s * 0.5, q + e.s * 0.5; a = V(math.min(a.X, u.X), math.min(a.Y, u.Y), math.min(a.Z, u.Z)); b = V(math.max(b.X, w.X), math.max(b.Y, w.Y), math.max(b.Z, w.Z)) end
        local har = {
            {p = {0, ky, 0}, a = {0, 1, 0}, g = 16, s = 0.5},
            {p = {kx[1], top, 0}, a = {1, 0, 0}, g = 30, s = 1.3, f = 0}, {p = {-kx[2], top, 0}, a = {1, 0, 0}, g = 30, s = 1.3, f = 0.5},
            {p = {B[1].x, bh, 0}, a = {1, 0, 0}, g = 26, s = 1.3, f = 0.5}, {p = {-B[2].x, bh, 0}, a = {1, 0, 0}, g = 26, s = 1.3, f = 0}}
        for i = 6, 9 do if dk[i] then local u = har[i - 4]; har[i] = {p = u.p, a = u.a, g = u.g, s = u.s, f = u.f, d = dk[i]} end end   -- SUR'de ust parcayla birlikte sallanir; d: dirsek / diz
        return {it = it, har = har, bh = bh, a = a, b = b, box = b - a, art = art + fazla, buyuk = buyuk, n = #it}
    end
    Y.plan = yap
    local TAM, AZ = 24, 6   -- butun parcalari olan robot kac blok
    local function servoSay(n) return Y.tekUzuv and 6 or 6 + (n >= 8 and 2 or 0) + (n >= 10 and 2 or 0) end
    -- ===== SECIM =====
    local kutu = {}
    local function kutuSil() for _, q in pairs(kutu) do pcall(function() q:Destroy() end) end kutu = {} end
    local function temizle() local l = {}; for _, m in ipairs(Y.l) do if m.Parent and m:FindFirstChild("PPart") then l[#l + 1] = m end end Y.l = l return l end
    local function kutuCiz()
        kutuSil(); if not Y.acik then return end
        for i, m in ipairs(temizle()) do if i > 150 then break end
            pcall(function() local s = Instance.new("SelectionBox"); s.Adornee = m.PPart; s.Color3 = C(90, 220, 255); s.LineThickness = 0.05; s.Parent = A.gui.Parent; kutu[m] = s end)
        end
    end
    local function uygun(m) return m.Name ~= "Servo" and m:FindFirstChild("PPart") and not (GENV.SPRB_SURM and GENV.SPRB_SURM[m]) end
    local function sec(m)
        local l = (Y.yapi and SR.cluster) and SR.cluster(m) or {m}
        local has = {}; for i, q in ipairs(Y.l) do has[q] = i end
        if has[m] then local no = {}; for _, q in ipairs(l) do no[q] = true end local r = {}; for _, q in ipairs(Y.l) do if not no[q] then r[#r + 1] = q end end Y.l = r
        else for _, q in ipairs(l) do if not has[q] and uygun(q) then Y.l[#Y.l + 1] = q end end end
        kutuCiz(); draw()
    end
    Y.sec = sec
    local onKapat
    local function secMod(v)
        Y.pick = v or nil
        if v then pcall(function() A.hum():UnequipTools() end); SR.yer = "robot"; onKapat() elseif SR.yer == "robot" then SR.yer = nil end
        SR.clk(); if draw then draw() end
    end
    table.insert(A.conns, UIS.InputBegan:Connect(function(i, gp)
        if gp or not Y.pick or not Y.acik or not (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then return end
        local r, t = A.infBlocks(), A.mouse.Target
        while r and t and t.Parent ~= r do t = t.Parent end
        if t and r and uygun(t) then task.spawn(sec, t) end
    end))
    Y.hepsi = function()   -- arsamdaki butun bloklar (kart, yazi ve dev zeminler haric)
        local c, r = A.v2Ctx(), A.infBlocks(); if not (c and r) then notify(L("Arsa yok", "No plot", "Sin parcela")) return end
        local l, h = {}, c.zone.Size * 0.5
        for _, m in ipairs(r:GetChildren()) do if uygun(m) and not m:GetAttribute("SPRBYapi") and not m:GetAttribute("SPRBYazi") then
            local p = c.zone.CFrame:PointToObjectSpace(m.PPart.Position)
            if math.abs(p.X) <= h.X and math.abs(p.Z) <= h.Z then l[#l + 1] = m end
        end end
        Y.l = l; kutuCiz(); draw()
    end
    -- ===== ONIZLEME =====
    local PV
    function onKapat() if PV then pcall(function() PV:Destroy() end); PV = nil end end
    local function yerBul(P)   -- arsada bos yer. donus: taban (dunya)
        local c = A.v2Ctx(); if not c then return nil, L("Arsa yok", "No plot", "Sin parcela") end
        if P.box.X > c.zone.Size.X - 6 or P.box.Z > c.zone.Size.Z - 6 then return nil, L("Robot arsaya s\u{0131}\u{011F}m\u{0131}yor", "Robot does not fit the plot", "El robot no cabe") end
        local l = K.yazi.yer({box = P.box}, c.zone)
        return c.zone.CFrame * CFrame.new(l.Position - V((P.a.X + P.b.X) / 2, P.a.Y, (P.a.Z + P.b.Z) / 2)), nil, c.zone
    end
    local RNK = {C(255, 210, 60), C(90, 220, 120), C(90, 220, 120), C(90, 150, 255), C(90, 150, 255), C(60, 170, 90), C(60, 170, 90), C(60, 110, 220), C(60, 110, 220)}
    Y.on = function(kapa)
        if PV and kapa then onKapat() draw() return end
        onKapat(); secMod(false)
        local P, w = yap(temizle()); if not P then notify(w) return end
        local B, w2 = yerBul(P); if not B then notify(w2) return end
        PV = Instance.new("Folder"); PV.Name = "SPRB_RobotOn"; PV.Parent = WS:FindFirstChild("SPRB_Ghosts") or WS
        for _, e in ipairs(P.it) do
            local g = Instance.new("Part"); g.Anchored = true; g.CanCollide = false; g.CanQuery = false; g.CanTouch = false; g.CastShadow = false
            g.Size = e.s; g.CFrame = B * CFrame.new(e.x, e.y, e.z); g.Color = e.yer == "goz" and C(255, 60, 60) or RNK[e.k or 0] or C(200, 205, 215); g.Transparency = 0.35; g.Parent = PV
        end
        draw() return P
    end
    -- ===== TAKLIT: karakterimin uzuvlari okunur, robot aynisini yapar =====
    local ID = CFrame.new()
    local function don(cf) return cf - cf.Position end
    local function yawOf(v) return math.atan2(-v.X, -v.Z) end
    local function beden()   -- donus: hrp, ust govde, alt govde, uzuvlar[k] = {parca, ustundeki parca}
        local c = LP.Character; local h = c and c:FindFirstChild("HumanoidRootPart"); if not h then return nil end
        local function f(n) return c:FindFirstChild(n) end
        if f("UpperTorso") then
            local u, a = f("UpperTorso"), f("LowerTorso") or f("UpperTorso")
            return h, u, a, {{f("Head"), u}, {f("RightUpperArm"), u}, {f("LeftUpperArm"), u}, {f("RightUpperLeg"), u}, {f("LeftUpperLeg"), u}, {f("RightLowerArm"), f("RightUpperArm")}, {f("LeftLowerArm"), f("LeftUpperArm")}, {f("RightLowerLeg"), f("RightUpperLeg")}, {f("LeftLowerLeg"), f("LeftUpperLeg")}}
        end
        local t = f("Torso"); if not t then return h end
        return h, t, t, {{f("Head"), t}, {f("Right Arm"), t}, {f("Left Arm"), t}, {f("Right Leg"), t}, {f("Left Leg"), t}}   -- R6: diz ve dirsek yok
    end
    local function boyum(h)   -- ayak - HRP ortasi
        local u = A.hum(); local r6 = LP.Character:FindFirstChild("Torso") and not LP.Character:FindFirstChild("UpperTorso")
        return h.Size.Y / 2 + (r6 and 2 or u and u.HipHeight or 2)
    end
    local function taklit(ek, P)   -- SURUS: yz (yer) + mim (uzuvlar)
        return function(S)
            local p0 = S.byM[ek.p.m]; if not p0 then return nil end
            local BR = p0.rel * ek.cf:Inverse(); local Bi = BR:Inverse()   -- robot uzayi -> yapi uzayi
            local q = math.clamp(P.box.Y / 5.3, 0.3, 12)   -- robot benden kac kat buyuk
            local Hp = CFrame.new(0, P.bh, 0); local Hi = Hp:Inverse()
            local T0 = CFrame.new(S.pos) * CFrame.Angles(0, S.yaw, 0) * BR
            local g = T0.Position; local yaw = yawOf(T0.LookVector)   -- robotun ayak ortasi
            local ry, no, nt, ilk, dik, air = g.Y, nil, 0, nil, nil, 0
            S.mimB = nil
            local function yz(S2, dt)
                local h, ut, lt = beden(); if not h then return end
                S2.ar = nil; S2.tl = nil; S2.tg = nil; S2.cp = nil; S2.cq = nil
                local now = os.clock()
                if not no or now - nt > 1 then nt = now; no = {no = SR.haric(S2)} end
                local f = h.CFrame.LookVector; f = V(f.X, 0, f.Z); f = f.Magnitude > 0.05 and f.Unit or V(-math.sin(yaw), 0, -math.cos(yaw)); local sag = V(-f.Z, 0, f.X)
                local w = Y.yer
                local hd = h.Position + (w == 1 and sag * (math.max(P.b.X, -P.a.X) + 4) or w == 2 and f * -(math.max(P.b.Z, -P.a.Z) + 5) or V(0, 0, 0))
                -- ayagimin altindaki yer ve ziplama
                local ayak = h.Position.Y - boyum(h)
                local yb = SR.isin(no, h.Position, h.Position.Y, 3000) or ayak
                local hv = ayak - yb; if hv < 0.45 then hv = 0 end
                local zk = math.clamp(q, 1, 4)   -- buyuk robot daha yuksege ziplar (en cok 4 kat)
                air = hv < 12 and hv * zk or 12 * zk + hv - 12
                local rb = w == 3 and yb or SR.isin(no, hd, math.max(yb, ayak) + 5, 3000) or yb
                if math.abs(rb - yb) > 30 then rb = yb end
                -- yaklasma: uzaktan hizla gelir, yanimda gecikmesiz
                local d = V(hd.X - g.X, 0, hd.Z - g.Z); local m = d.Magnitude
                local ad = math.min(m, math.min(m * (w == 3 and 40 or 16), 1500) * dt)
                if m > 0.001 then g = g + d.Unit * ad end
                ry = ry + math.clamp((rb - ry) * math.min(1, 14 * dt), -600 * dt, 600 * dt)
                g = V(g.X, ry + air, g.Z)
                local yy = yawOf(f); yaw = yaw + ((yy - yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, 16 * dt)
                -- govde egilmesi ve inip kalkmasi (dans)
                local W, o = ID, V(0, 0, 0)
                if ut then
                    local hi = h.CFrame:Inverse()
                    W = don(hi * ut.CFrame)
                    local a = (hi * lt.CFrame).Position
                    if not ilk or ilk.c ~= lt then
                        local j = lt:FindFirstChild("Root") or h:FindFirstChild("RootJoint")
                        local ok, z = pcall(function() return (j.C0 * j.C1:Inverse()).Position end)
                        ilk = {c = lt, p = ok and z or a}
                    end
                    o = (a - ilk.p) * q
                end
                local G0 = CFrame.new(g) * CFrame.Angles(0, yaw, 0)
                local U = CFrame.new(V(g.X, ry, g.Z)) * CFrame.Angles(0, yaw, 0) * Bi   -- dik hali (DUR'da buna doner)
                local T = G0 * CFrame.new(o) * Hp * W * Hi * Bi
                local y0 = yawOf(U.LookVector)
                dik = U.Position
                S2.yaw = y0; S2.pos = T.Position; S2.av = don(T) * CFrame.Angles(0, -y0, 0)
            end
            S.mim = function(S2, dt)   -- true: uzuvlari ben ayarladim
                if S2.fixing then   -- DUR: dik dur, kollar insin
                    if not S2.mimB then return false end
                    local e = math.min(1, 22 * dt)
                    if S2.av then S2.av = S2.av:Lerp(ID, e) end
                    if dik then S2.pos = S2.pos:Lerp(dik, e) end
                    for _, w in pairs(S2.fl) do w.M = w.M:Lerp(ID, e) end
                    return true
                end
                if not S2.follow then S2.mimB = nil return false end
                local h, _, _, L2 = beden(); if not (h and L2) then return true end
                S2.mimB = true
                for k = 1, 9 do local w = S2.fl[k]; if w then
                    local u = L2[k]; local R = u and u[1] and u[2] and don(u[2].CFrame:Inverse() * u[1].CFrame) or ID
                    if k <= 5 then w.M = w.H * R * w.Hi
                    else
                        local us = S2.fl[k - 4]
                        if not w.D then local d = P.har[k].d; w.D = BR * CFrame.new(d[1], d[2], d[3]); w.Di = w.D:Inverse() end
                        w.M = (us and us.M or ID) * w.D * R * w.Di
                    end
                end end
                return true
            end
            return yz
        end
    end
    local function modeller()
        local ms, of, ek = {}, {}, nil
        for _, e in ipairs(Y.R and Y.R.it or {}) do local m = e.p.m; if m.Parent and m:FindFirstChild("PPart") and e.tam then ms[#ms + 1] = m; if e.k then of[m] = e.k else ek = ek or e end end end
        return ms, of, ek
    end
    local function takip(sur)
        if Y.tk then return end
        local ms, of, ek = modeller()
        if #ms == 0 or not ek then notify(L("\u{00D6}nce robotu KUR", "Build the robot first", "Construye el robot primero")) return end
        if A.busy then notify(L("\u{00D6}nce koyma bitsin ya da DURDUR", "Wait or press STOP", "Espera o DETENER")) return end
        if not GENV.SPRB_HRK() then return end
        if SR.run and not SR.stop() then return end
        local B = ek.p.m.PPart.CFrame * ek.cf:Inverse()
        local h = {}; for i, w in pairs(Y.R.har) do h[i] = {cf = B * CFrame.new(w.p[1], w.p[2], w.p[3]), e = w} end
        Y.tk = true; draw()
        task.spawn(function()
            if sur and not SR.arb then SR.arbAc() end
            local ok, e = pcall(SR.go, ms, {name = "Robot", follow = not sur, fl = {of = of, h = h}, yz = taklit(ek, Y.R)})
            if not ok then log("ROBOT HATASI (takip): " .. tostring(e)) end
            Y.tk = nil; draw()
            if SR.eksik and not Y.tekUzuv and #ms >= 8 and not GENV.SPRB_HALT then   -- INF de yetmedi: kol ve bacaklar tek parca olarak bir daha
                SR.eksik = nil; Y.tekUzuv = true
                log("ROBOT | servo yetmedi, diz ve dirseksiz kuruluyor")
                notify(L("Servo yetmedi: robot diz ve dirseksiz kuruluyor", "Not enough servos: building without knees and elbows", "Faltan servos: sin rodillas ni codos"))
                Y.kur()
            end
        end)
    end
    Y.takip = takip
    -- ===== KUR =====
    local function bekle(js, tam)   -- isler bitsin
        local t0 = os.clock()
        while os.clock() - t0 < 60 + #js do
            local n = 0; for _, j in ipairs(js) do if tam(j) then n = n + 1 end end
            Y.nk = n; if n == #js then break end
            if not A.busy and #A.queue == 0 then
                task.wait(1); if not A.busy and #A.queue == 0 then break end
            end
            if GENV.SPRB_HALT then break end
            task.wait(0.15)
        end
        Y.nk = nil
        A.waitFor(function() return not A.busy end, 20)
    end
    local function yerinde(j) local m = j._m; local pp = m.Parent and m:FindFirstChild("PPart"); return pp and (pp.Position - j.worldCF.Position).Magnitude < 0.3 and pp.CFrame.UpVector:Dot(j.worldCF.UpVector) > 0.99 and pp.CFrame.LookVector:Dot(j.worldCF.LookVector) > 0.99 and (not j.hs or (pp.Size - j.hs).Magnitude < 0.1) end
    local function yerde(j) local pp = j._m.Parent and j._m:FindFirstChild("PPart"); return pp and (pp.Position - j.worldCF.Position).Magnitude < 0.3 and pp.CFrame.UpVector:Dot(j.worldCF.UpVector) > 0.99 and pp.CFrame.LookVector:Dot(j.worldCF.LookVector) > 0.99 end
    -- blogu tasi (Trowel), sonra yerinde boyutla. Olmayanlar normal kuyruga gider
    local function gotur(js)
        local c = A.v2Ctx(); if not c then return end
        local h = K.yazi.el()
        A.busy = true
        pcall(function()
            GENV.SPRB_TOOLUP()
            for _, j in ipairs(js) do local te = A.trackedBy[j._m]; if te then te.paused = true; te.target = j.worldCF.Position end end
            local function kalan(f) local l = {}; for _, j in ipairs(js) do if j._m.Parent and not f(j) then l[#l + 1] = j end end return l end
            local function ic(j) local p, z = c.zone.CFrame:PointToObjectSpace(j.worldCF.Position), c.zone.Size * 0.5; return math.abs(p.X) <= z.X and math.abs(p.Z) <= z.Z end
            for tur = 1, 3 do
                local l = {}; for _, j in ipairs(kalan(yerde)) do if ic(j) then l[#l + 1] = j end end
                if #l == 0 or GENV.SPRB_HALT then break end
                A.ensure("TrowelTool"); local rf = A.rfOf("TrowelTool", "OperationRF"); if not rf then break end
                for i, j in ipairs(l) do
                    local fin; task.spawn(function() pcall(function() rf:InvokeServer({j._m}, j._m.PPart.CFrame, j.worldCF, "Move") end); fin = true end)
                    if tur == 1 then task.wait(0.06) else A.waitFor(function() return fin and yerde(j) end, 0.8) end
                    Y.nk = i
                end
                A.waitFor(function() return #kalan(yerde) == 0 end, 1.5)
            end
            for _ = 1, 2 do
                local l = {}; for _, j in ipairs(kalan(yerinde)) do if j.hs and yerde(j) then l[#l + 1] = j end end
                if #l == 0 or GENV.SPRB_HALT then break end
                A.ensure("ScalingTool"); local rf = A.rfOf("ScalingTool"); if not rf then break end
                for i, j in ipairs(l) do task.spawn(function() pcall(function() rf:InvokeServer(j._m, j.hs, j.worldCF) end) end); if i % 10 == 0 then task.wait(0.05) end end
                A.waitFor(function() for _, j in ipairs(l) do if not yerinde(j) then return false end end return true end, 1.5)
            end
        end)
        A.busy = false; Y.nk = nil
        local l = {}; for _, j in ipairs(js) do local te = A.trackedBy[j._m]; if te then te.paused = false end; if j._m.Parent and not yerinde(j) then l[#l + 1] = j end end
        if #l > 0 and not GENV.SPRB_HALT then   -- kuyruk: arsa disindaki, Trowel'in almadigi, INF isteyen
            log("ROBOT | normal yolla gidecek " .. #l)
            for _, j in ipairs(l) do local pp = j._m.PPart; j.existing = j._m; if j.hs and (pp.Size - j.hs).Magnitude > 0.05 then j.newSize = j.hs end end
            K.yazi.isle(l)
            bekle(l, function(j) if not j.existing then local m = j.carrier or j._mdl; if m and m ~= j._m and m.Parent and m:FindFirstChild("PPart") then j._m = m end end return yerinde(j) end)   -- yenisi konduysa artik o
        end
        K.yazi.birak(h)
    end
    Y.kur = function()
        if Y.is then return end
        Y.is = true; draw()
        task.spawn(function()
            local ok, e = pcall(function()
                if not GENV.SPRB_NEED("Surus") then return end
                if A.busy or GENV.SPRB_PREINF or #A.queue > 0 then notify(L("\u{00D6}nce koyma bitsin ya da DURDUR", "Wait or press STOP", "Espera o DETENER")) return end
                if SR.run and not SR.stop() then return end
                secMod(false); onKapat()
                local P, w = yap(temizle()); if not P then notify(w) return end
                local B, w2, zone = yerBul(P); if not B then notify(w2) return end
                local eski = Y.eski or {}
                for _, q in ipairs(P.it) do local m = q.p.m; if not eski[m] then eski[m] = {cf = m.PPart.CFrame, s = m.PPart.Size} end end   -- ESKI YERINE icin ilk hal
                Y.eski = eski
                kutuSil(); GENV.SPRB_HALT = nil
                local js, t0 = {}, os.clock()
                for _, q in ipairs(P.it) do js[#js + 1] = {name = q.p.m.Name, worldCF = B * q.cf, zone = zone, keepServo = false, _m = q.p.m, _q = q} end
                gotur(js)
                local ye = {}
                for _, j in ipairs(js) do local m0 = j._q.p.m; if j._m ~= m0 then ye[m0] = j._m; eski[j._m] = eski[m0]; eski[m0] = nil; j._q.p.m = j._m end end
                for i, m in ipairs(Y.l) do Y.l[i] = ye[m] or m end
                local n = 0; for _, j in ipairs(js) do if yerinde(j) then j._q.tam = true; n = n + 1; pcall(function() j._m:SetAttribute("SPRBRobot", true) end) end end
                Y.R = P
                log(string.format("ROBOT | %d/%d parca yerinde | uzuv %d, karisim %d | alinmayan %d, dev %d | %.1f sn", n, #js, (function() local z = 0; for _ in pairs(P.har) do z = z + 1 end return z end)(), Y.tohum, P.art, P.buyuk, os.clock() - t0))
                if n < #js then local t = {}; for _, j in ipairs(js) do if not j._q.tam and #t < 8 then t[#t + 1] = j.name .. ":" .. j._q.yer end end log("ROBOT | yerine gelmeyen: " .. table.concat(t, ", ")); notify((#js - n) .. L(" par\u{00E7}a yerine gelmedi", " pieces did not move", " piezas no se movieron")) end
                if not GENV.SPRB_HALT and n >= 6 then Y.is = nil; takip() end
            end)
            if not ok then log("ROBOT HATASI: " .. tostring(e)) end
            Y.is = nil; draw()
        end)
    end
    Y.geri = function()   -- bloklar robottan onceki yerine ve boyuna
        if Y.is then return end
        Y.is = true; draw()
        task.spawn(function()
            local ok, e = pcall(function()
                if SR.run and not SR.stop() then return end
                if A.busy or #A.queue > 0 then notify(L("\u{00D6}nce koyma bitsin ya da DURDUR", "Wait or press STOP", "Espera o DETENER")) return end
                local c = A.v2Ctx(); if not c then return end
                local js = {}
                for m, q in pairs(Y.eski or {}) do local pp = m.Parent and m:FindFirstChild("PPart"); if pp then local b = (pp.Size - q.s).Magnitude > 0.05; js[#js + 1] = {name = m.Name, worldCF = q.cf, zone = c.zone, keepServo = false, _m = m, hs = b and q.s or nil} end end
                if #js == 0 then notify(L("Geri al\u{0131}nacak robot yok", "No robot to undo", "No hay robot")) return end
                GENV.SPRB_HALT = nil; gotur(js)
                local n = 0; for _, j in ipairs(js) do if yerinde(j) then n = n + 1; Y.eski[j._m] = nil; pcall(function() j._m:SetAttribute("SPRBRobot", nil) end) end end
                if n == #js then Y.R = nil; Y.eski = nil end
                log(string.format("ROBOT | eski yerine donen %d/%d", n, #js)); notify(L("Eski yerine d\u{00F6}nd\u{00FC}: ", "Moved back: ", "De vuelta: ") .. n .. " / " .. #js)
            end)
            if not ok then log("ROBOT HATASI (geri): " .. tostring(e)) end
            Y.is = nil; kutuCiz(); draw()
        end)
    end
    -- ===== PENCERE =====
    local GRN, BLU, DRK, RED, PUR = C(45, 120, 70), C(50, 80, 130), C(45, 48, 60), C(130, 50, 50), C(83, 74, 183)
    local w = Instance.new("Frame", A.gui); w.Name = "SPRB_Robot"; w.Size = UDim2.new(0, 236, 0, 262); w.Position = UDim2.new(0, 330, 0.5, -130); w.BackgroundColor3 = C(22, 24, 31); w.BackgroundTransparency = 0.05; w.BorderSizePixel = 0; w.Active = true; w.Visible = false; A.corner(w, UDim.new(0, 8))
    if GENV.SPRB_MOB then pcall(function() local u = Instance.new("UIScale", w); u.Scale = math.clamp(WS.CurrentCamera.ViewportSize.Y / 420, 0.8, 1.2) end) end
    local function el(cls, x, y, wd, h, txt, sz, c)
        local e = Instance.new(cls, w); e.Position = UDim2.new(0, x, 0, y); e.Size = UDim2.new(0, wd, 0, h); e.Font = Enum.Font.GothamBold; e.TextSize = sz; e.TextColor3 = C(255, 255, 255); e.Text = txt; e.BorderSizePixel = 0; e.TextWrapped = true
        if c then e.BackgroundColor3 = c; A.corner(e, UDim.new(0, 6)) else e.BackgroundTransparency = 1; e.TextXAlignment = Enum.TextXAlignment.Left end
        return e
    end
    local function bt(x, y, wd, h, c, fn) local b = el("TextButton", x, y, wd, h, "", 11, c); b.MouseButton1Click:Connect(function() task.spawn(fn) end) return b end
    local ti = el("TextLabel", 10, 4, 190, 18, "", 13); ti.TextColor3 = C(255, 220, 110)
    local st = el("TextLabel", 8, 23, 222, 32, "", 10); st.TextColor3 = C(190, 200, 215)
    el("TextButton", 212, 5, 18, 16, "X", 10, C(163, 45, 45)).MouseButton1Click:Connect(function() Y.ac(false) end)
    local bS = bt(8, 58, 108, 28, BLU, function() if not Y.is then secMod(not Y.pick) end end)
    local bH = bt(120, 58, 108, 28, BLU, function() if not Y.is then Y.hepsi() end end)
    local bT = bt(8, 90, 108, 24, DRK, function() Y.yapi = not Y.yapi; draw() end)
    local bX = bt(120, 90, 108, 24, DRK, function() if not Y.is then Y.l = {}; onKapat(); kutuCiz(); draw() end end)
    local bM = bt(8, 118, 220, 28, DRK, function() Y.yer = Y.yer % 3 + 1; draw() end)
    local bO = bt(8, 150, 108, 28, BLU, function() if not Y.is then Y.on(true) end end)
    local bK = bt(120, 150, 108, 28, PUR, function() if not Y.is then Y.tohum = Y.tohum + 1; Y.on() end end)
    local bG = bt(8, 182, 220, 34, GRN, function() if not Y.is then Y.tekUzuv = nil; Y.kur() end end); bG.TextSize = 14
    local bF = bt(8, 220, 72, 34, GRN, function()
        if Y.is then return end
        if Y.tk then if SR.S and SR.S.follow then SR.stop() elseif SR.S then SR.mode(true) end else takip() end draw()
    end)
    local bD = bt(83, 220, 60, 34, BLU, function()
        if Y.is then return end
        if Y.tk then if SR.S and SR.S.drive then SR.stop() elseif SR.S then if not SR.arb then SR.arbAc() end SR.mode(false) end else takip(true) end draw()
    end)
    local bE = bt(146, 220, 82, 34, RED, function() Y.geri() end)
    draw = function()
        if not w.Visible then return end
        local n = #temizle()
        ti.Text = L("ROBOT YAP", "ROBOT MAKER", "CREAR ROBOT")
        st.Text = Y.is and L("Yap\u{0131}l\u{0131}yor...", "Building...", "Creando...") .. (Y.nk and " " .. Y.nk or "")
            or Y.tk and ((SR.S and SR.S.drive) and L("Robotu s\u{00FC}r\u{00FC}yorsun", "You drive the robot", "Conduces el robot") or L("Robot seni taklit ediyor", "Robot copies you", "El robot te imita"))
            or Y.pick and L("Bloklar\u{0131}na t\u{0131}kla, tekrar t\u{0131}klarsan \u{00E7}\u{0131}kar", "Click your blocks, click again to remove", "Haz clic en tus bloques") .. " (" .. n .. ")"
            or L("Se\u{00E7}ili: ", "Selected: ", "Elegidos: ") .. n .. " / " .. TAM .. L(" blok", " blocks", " bloques") .. (n < AZ and L(" (en az 6 gerekir)", " (min 6 needed)", " (m\u{00ED}n. 6)") or n < TAM and L(" (tam robot i\u{00E7}in " .. TAM - n .. " daha)", " (" .. TAM - n .. " more for full robot)", " (faltan " .. TAM - n .. ")") or L(" (tam robot)", " (full robot)", " (robot completo)"))
                .. "\n" .. (function() local g, v = servoSay(n < AZ and TAM or n), GENV.SPRB_SERVOVAR(); return "Servo: " .. g .. L(" gerekir, sende ", " needed, you have ", " hacen falta, tienes ") .. v .. (v < g and (GENV.SPRB_CARN("Servo")) < 1 and L(" (en az 1 servon olmal\u{0131})", " (you need at least 1)", " (necesitas 1)") or v < g and L(" (INF v2 tamamlar)", " (INF v2 fills)", " (INF v2)") or "") end)()
        bS.Text = Y.pick and L("SE\u{00C7}\u{0130}M: A\u{00C7}IK", "SELECTING: ON", "ELIGIENDO: SI") or L("BLOK SE\u{00C7}", "SELECT BLOCKS", "ELEGIR BLOQUES"); bS.BackgroundColor3 = Y.pick and GRN or BLU
        bH.Text = L("ARSAMDAK\u{0130} HEPS\u{0130}", "ALL ON MY PLOT", "TODO MI TERRENO")
        bT.Text = Y.yapi and L("T\u{0131}kla: biti\u{015F}ik yap\u{0131}", "Click: joined build", "Clic: todo unido") or L("T\u{0131}kla: tek blok", "Click: one block", "Clic: un bloque")
        bX.Text = L("SE\u{00C7}\u{0130}M\u{0130} S\u{0130}L", "CLEAR", "QUITAR")
        bM.Text = L("Yer: ", "Place: ", "Lugar: ") .. (Y.yer == 1 and L("YANIMDA", "NEXT TO ME", "A MI LADO") or Y.yer == 2 and L("ARKAMDA", "BEHIND ME", "DETR\u{00C1}S DE M\u{00CD}") or L("ROBOTUN \u{0130}\u{00C7}\u{0130}NDEY\u{0130}M", "I AM INSIDE IT", "ESTOY DENTRO"))
        bO.Text = L("\u{00D6}N\u{0130}ZLEME", "PREVIEW", "VISTA PREVIA"); bO.BackgroundColor3 = PV and GRN or BLU
        bK.Text = L("KARI\u{015E}TIR", "SHUFFLE", "MEZCLAR") .. (Y.tohum > 1 and " " .. Y.tohum or "")
        bG.Text = Y.is and "..." or L("KUR", "BUILD", "CREAR")
        bF.Text = L("TAKL\u{0130}T ET", "COPY ME", "IM\u{00CD}TAME"); bF.BackgroundColor3 = Y.tk and SR.S and SR.S.follow and C(170, 100, 30) or GRN
        bD.Text = L("S\u{00DC}R", "DRIVE", "MANEJAR"); bD.BackgroundColor3 = Y.tk and SR.S and SR.S.drive and C(170, 100, 30) or BLU
        bE.Text = L("ESK\u{0130} YER\u{0130}NE", "PUT BACK", "DEVOLVER")
    end
    Y.draw = draw
    Y.ac = function(v)
        if v == nil then v = not w.Visible end
        Y.acik = v; w.Visible = v
        if not v then secMod(false); onKapat(); kutuSil() else kutuCiz() end
        draw()
        if v then task.spawn(GENV.SPRB_NEED, "Surus") end
    end
    GENV.SPRB_DRAG(w, "robot")
    task.spawn(function() while A.gui.Parent do task.wait(0.4); if w.Visible then pcall(draw) end end end)
end
return true
-- SON Robot
