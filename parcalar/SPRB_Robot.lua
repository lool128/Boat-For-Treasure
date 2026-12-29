-- SPRB_Robot surum=8 api=1
-- Placer bunu kendisi indirir ve calistirir; tek basina calismaz. ROBOT YAP: arsadaki bloklardan robot; ben ne yaparsam onu yapar (yuru, zipla, dans)
local A = ...
if type(A) ~= "table" or A.api ~= 1 then pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "SPRB", Text = "Once SPRB_Placer_v7b.lua acilmali", Duration = 8}) end) return end
local GENV, LP, WS, log, notify = A.GENV, A.LP, A.WS, A.log, A.notify
local K, SR, L, UIS = GENV.SPRB_PKT, GENV.SPRB_SUR, GENV.SPRB_L, game:GetService("UserInputService")
if not (K and K.yazi and K.yazi.isle) then log("ROBOT | placer eski, guncelle") return end
do
    local Y = {l = {}, kat = 0, yer = 1, yapi = true}   -- l: secili bloklar
    GENV.SPRB_ROBOT = Y
    local V, C = Vector3.new, Color3.fromRGB
    local BOS = 0.2   -- uzuvlar arasi bosluk (degerse yapisir, oynamaz)
    local draw = function() end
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
        return {m = m, reg = reg, s = s, o = (a + b) * 0.5, d = d, v = s.X * s.Y * s.Z, uz = d[3] / math.max(0.05, d[2]), kup = d[1] / math.max(0.05, d[3]), rk = m.Name .. string.format("%.1f%.1f%.1f", pp.Color.R, pp.Color.G, pp.Color.B)}
    end
    -- ===== KARE SEKIL: kafa 1x1, govde 2x2, kol ve bacak 1x2 (birim u). Blogun boyu hic degismez, sadece yatar / dikilir =====
    local PER = {{1, 2, 3}, {1, 3, 2}, {2, 1, 3}, {2, 3, 1}, {3, 1, 2}, {3, 2, 1}}   -- dunya X/Y/Z icin hangi boy (1 kisa, 2 orta, 3 uzun)
    local D = 0.04   -- ayni uzvun parcalari bu kadar ic ice (yapissin)
    local function yonler(p)   -- blogun durabilecegi butun haller: {w, h, d, sira}
        if p.yn then return p.yn end
        local l, v = {}, {}
        if not p.reg then l[1] = {p.s.X, p.s.Y, p.s.Z}   -- esya donmez
        else for _, q in ipairs(PER) do
            local a, b, c = p.d[q[1]], p.d[q[2]], p.d[q[3]]; local k = string.format("%.2f %.2f %.2f", a, b, c)
            if not v[k] then v[k] = true; l[#l + 1] = {a, b, c, q} end
        end end
        p.yn = l return l
    end
    local function cevir(p, y)
        if not y[4] then return CFrame.new() end
        local ek = {{p.s.X, 1}, {p.s.Y, 2}, {p.s.Z, 3}}
        table.sort(ek, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a[2] < b[2] end)
        local E, kol = {V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)}, {}
        for i = 1, 3 do kol[ek[y[4][i]][2]] = E[i] end   -- yerel eksen -> dunya ekseni i
        if kol[1]:Cross(kol[2]):Dot(kol[3]) < 0 then kol[3] = kol[3] * -1 end
        local x, a, z = kol[1], kol[2], kol[3]
        return CFrame.new(0, 0, 0, x.X, a.X, z.X, x.Y, a.Y, z.Y, x.Z, a.Z, z.Z)
    end
    -- ayni boydaki bloklar bir sinif: binlerce blokta da hizli. C = {{p = {...}, n = kalan, yn, v}}
    local function siniflar(P)
        local C2, m = {}, {}
        for _, p in ipairs(P) do
            local k = (p.reg and "b" or "e") .. string.format("%.2f %.2f %.2f", p.reg and p.d[1] or p.s.X, p.reg and p.d[2] or p.s.Y, p.reg and p.d[3] or p.s.Z)
            local c = m[k]; if not c then c = {p = {}, yn = yonler(p)}; m[k] = c; C2[#C2 + 1] = c end
            c.p[#c.p + 1] = p
        end
        return C2
    end
    local function cek(c) local p = c.p[#c.p - c.n + 1]; c.n = c.n - 1 return p end   -- c.n: kalan
    -- W x H yuzunu tek kat sira sira doldur. donus: {it = {p, y, x, yy}, w, h, al = dolu alan, d = en kalin}
    local function kat(C2, W, H, T)
        local R = {it = {}, w = 0, h = 0, al = 0, d = 0}
        while H - R.h > 0.12 * H do
            local kh = H - R.h + 0.02
            local function sec2(kw, sh)   -- sh: bu siranin yuksekligi (ilk blokta yok)
                local b, by, bp
                for _, c in ipairs(C2) do if c.n > 0 then for _, y in ipairs(c.yn) do
                    if y[1] <= kw + 0.06 * W and y[2] <= kh + 0.06 * H and y[3] <= T * 1.3 and (not sh or y[2] <= sh * 1.02) then
                        local s = y[1] * y[2] / (W * H) - math.abs(y[3] - T) / T * 0.35
                        if sh then s = s - math.abs(y[2] - sh) / sh * 1.2 end
                        if not bp or s > bp + 1e-6 then b, by, bp = c, y, s end
                    end
                end end end
                return b, by
            end
            local c, y = sec2(W); if not c then break end
            local sira, sw, sh = {{cek(c), y, c}}, y[1], y[2]
            while W - sw > 0.12 * W do
                local q, z = sec2(W - sw, sh); if not q then break end
                if math.abs(z[2] - sh) > sh * 0.5 then break end
                sira[#sira + 1] = {cek(q), z, q}; sw = sw + z[1] - D
            end
            -- en uzun ortada kalsin ki ustteki siraya degsin
            if #sira > 2 then table.insert(sira, math.ceil(#sira / 2), table.remove(sira, 1)) end
            local x = -sw / 2
            for _, e in ipairs(sira) do R.it[#R.it + 1] = {p = e[1], y = e[2], c = e[3], x = x + e[2][1] / 2, yy = R.h + e[2][2] / 2}; x = x + e[2][1] - D; R.al = R.al + e[2][1] * e[2][2]; R.d = math.max(R.d, e[2][3]) end
            R.w = math.max(R.w, sw); R.h = R.h + sh - D
        end
        R.h = R.h + D
        return R
    end
    local function deger(a, b) return math.abs(a.x - b.x) < (a.y[1] + b.y[1]) / 2 and math.abs(a.yy - b.yy) < (a.y[2] + b.y[2]) / 2 and math.abs(a.z - b.z) < (a.y[3] + b.y[3]) / 2 end
    -- kutuyu derinlemesine de doldur: kat kat, her kat bir oncekine yapisir
    local function doldur(C2, W, H, T)
        local R = kat(C2, W, H, T)
        for _, e in ipairs(R.it) do e.z = 0 end
        if #R.it == 0 then return R end
        local z = R.d   -- dolu derinlik (0'dan geriye)
        for _, e in ipairs(R.it) do e.z = e.y[3] / 2 end
        while T - z > 0.3 * T and #R.it < 3000 do
            local n0 = {}; for i, c in ipairs(C2) do n0[i] = c.n end
            local K2 = kat(C2, R.w, R.h, T - z)
            local tam = #K2.it > 0 and K2.al >= 0.7 * R.w * R.h and K2.w <= R.w * 1.07 and K2.h <= R.h * 1.07
            if tam then
                for _, e in ipairs(K2.it) do e.z = z - D + e.y[3] / 2 end
                -- en az bir parca onceki kata degmeli (kat kendi icinde zaten bagli)
                local v = false
                for _, e in ipairs(K2.it) do for _, q in ipairs(R.it) do if deger(e, q) then v = true break end end if v then break end end
                tam = v
            end
            if not tam then for i, c in ipairs(C2) do c.n = n0[i] end break end   -- yarim kalan kat hic konmaz
            for _, e in ipairs(K2.it) do R.it[#R.it + 1] = e end
            z = z + K2.d - D; R.w = math.max(R.w, K2.w); R.h = math.max(R.h, K2.h)
        end
        for _, e in ipairs(R.it) do e.z = e.z - z / 2 end
        R.d = z
        return R
    end
    local UZ = {{"govde", 2, 2}, {"bacakR", 1, 2}, {"bacakL", 1, 2}, {"kolR", 1, 2}, {"kolL", 1, 2}, {"kafa", 1.1, 1.1}}
    local function dene(C2, u)   -- u birimiyle butun uzuvlari doldur. donus: uzuvlar, puan (1 = tam kare)
        for _, c in ipairs(C2) do c.n = #c.p end
        local G, pu = {}, 0
        for _, z in ipairs(UZ) do
            local W, H = z[2] * u, z[3] * u
            local T = z[1] == "kafa" and W or u
            local R = doldur(C2, W, H, T)
            if #R.it == 0 then   -- sigan yok: en yakin blok
                local b, by, bp
                for _, c in ipairs(C2) do if c.n > 0 then for _, y in ipairs(c.yn) do
                    local s = math.abs(math.log(y[1] / W)) + math.abs(math.log(y[2] / H)) + math.abs(math.log(y[3] / u)) * 0.5
                    if not bp or s < bp then b, by, bp = c, y, s end
                end end end
                if not b then return nil end
                R = {it = {{p = cek(b), y = by, x = 0, yy = by[2] / 2, z = 0}}, w = by[1], h = by[2], al = by[1] * by[2], d = by[3]}
            end
            local w, h = R.w / W, R.h / H
            local on = 0; for _, e in ipairs(R.it) do if e.z - e.y[3] / 2 < -R.d / 2 + 0.3 * u then on = on + e.y[1] * e.y[2] end end
            local k = math.max(0, math.min(1, math.min(on, R.al) / (W * H)) - math.abs(w - 1) * 0.4 - math.abs(h - 1) * 0.4 - math.abs(math.min(R.d / T, 1.3) - 1) * 0.2)
            pu = pu + k * (z[1] == "govde" and 2 or 1); G[z[1]] = R
        end
        return G, pu / 7
    end
    -- ===== HESAP: kac blok varsa hepsi orantili dagitilir. Hucre = blogun kendi boyu; hicbir blok boyutlanmaz =====
    local NEF = 0
    local function nefes(n) NEF = NEF + (n or 1); if NEF > 150000 then NEF = 0; if coroutine.isyieldable() then task.wait() end end end
    -- bloklari hucreye gore tanit: her halinin kac hucre tuttugu. hucreye uymayan blok bu denemede kullanilmaz
    local function tipler(C2, hc)
        local T2, top = {}, 0
        for _, c in ipairs(C2) do
            local uy = false
            for _, y in ipairs(c.yn) do
                local i, j, k = math.floor(y[1] / hc.X + 0.5), math.floor(y[2] / hc.Y + 0.5), math.floor(y[3] / hc.Z + 0.5)
                if i >= 1 and j >= 1 and k >= 1 and math.abs(i * hc.X - y[1]) < 0.03 + 0.01 * y[1] and math.abs(j * hc.Y - y[2]) < 0.03 + 0.01 * y[2] and math.abs(k * hc.Z - y[3]) < 0.03 + 0.01 * y[3] then
                    T2[#T2 + 1] = {c = c, y = y, i = i, j = j, k = k, v = i * j * k}; if not uy then uy = i * j * k end
                end
            end
            c.hv = uy; if uy then top = top + uy * #c.p end
        end
        table.sort(T2, function(a, b) if a.v ~= b.v then return a.v > b.v end if a.j ~= b.j then return a.j < b.j end return a.i > b.i end)
        return T2, top
    end
    -- nx x ny x nz hucrelik kutuyu bloklarla doldur (buyukten kucuge). donus: parcalar, bos kalan hucre
    local function kutuDol(T2, nx, ny, nz, hc)
        local dolu, it, bos = {}, {}, 0
        local xy = nx * nz
        for y = 0, ny - 1 do for z = 0, nz - 1 do for x = 0, nx - 1 do
            local id = y * xy + z * nx + x
            if not dolu[id] then
                local b
                for _, t in ipairs(T2) do if t.c.n > 0 and x + t.i <= nx and y + t.j <= ny and z + t.k <= nz then
                    local ok = true
                    if t.v > 1 then
                        for yy = y, y + t.j - 1 do for zz = z, z + t.k - 1 do local o = yy * xy + zz * nx; for xx = x, x + t.i - 1 do if dolu[o + xx] then ok = false break end end if not ok then break end end if not ok then break end end
                        nefes(t.v)
                    end
                    if ok then b = t break end
                end end
                nefes(#T2 > 40 and 40 or 1)
                if b then
                    for yy = y, y + b.j - 1 do for zz = z, z + b.k - 1 do local o = yy * xy + zz * nx; for xx = x, x + b.i - 1 do dolu[o + xx] = true end end end
                    it[#it + 1] = {p = cek(b.c), c = b.c, y = b.y, x = (x + b.i / 2 - nx / 2) * hc.X, yy = (y + b.j / 2) * hc.Y, z = (z + b.k / 2 - nz / 2) * hc.Z}
                else bos = bos + 1; dolu[id] = true end
            end
        end end end
        return it, bos
    end
    -- olculeri sec: n hucre var. kesin = tam oran istenen buyukluk (u). donus: iyiden kotuye olcu listesi
    local function olculer(n, hc, kesin)
        local L2, gor = {}, {}
        local u0 = (n * hc.X * hc.Y * hc.Z / 13) ^ (1 / 3)
        local function dene2(u)
            local function r2(v, h) local f = v / h; local a, b = math.max(1, math.floor(f)), math.max(1, math.ceil(f - 1e-6)); if a == b then return {a} end return {a, b} end
            local ds, dg = {}, {}; for _, f in ipairs({1, 0.7, 0.5}) do for _, d in ipairs(r2(u * f, hc.Z)) do if not dg[d] then dg[d] = true; ds[#ds + 1] = d end end end   -- kalinlik esnek: az blokta ince olabilir
            for _, lw in ipairs(r2(u, hc.X)) do for _, lh in ipairs(r2(2 * u, hc.Y)) do for _, d in ipairs(ds) do for _, tw in ipairs(r2(2 * u, hc.X)) do
                for _, th in ipairs(r2(2 * u, hc.Y)) do for _, hw in ipairs(r2(1.05 * u, hc.X)) do for _, hh in ipairs(r2(1.05 * u, hc.Y)) do for _, hd in ipairs(r2(math.min(1.05 * u, d * hc.Z * 1.3), hc.Z)) do
                    local top = 4 * lw * lh * d + tw * th * d + hw * hh * hd
                    local k = lw .. "," .. lh .. "," .. d .. "," .. tw .. "," .. th .. "," .. hw .. "," .. hh .. "," .. hd
                    if top <= n and top >= n * 0.5 and not gor[k] then
                        gor[k] = true
                        local uu = (lw * hc.X + lh * hc.Y / 2 + tw * hc.X / 2 + th * hc.Y / 2) / 4
                        local function s(v) return math.abs(v / uu - 1) end
                        local function ks(v) v = v / uu; return v < 0.95 and 0.95 - v or v > 1.25 and v - 1.25 or 0 end
                        local en = (s(lw * hc.X) + s(lh * hc.Y / 2) + s(tw * hc.X / 2) + s(th * hc.Y / 2)) / 4 + (ks(hw * hc.X) + ks(hh * hc.Y) + math.abs(hw * hc.X - hh * hc.Y) / uu * 0.5) / 2
                        local de = d * hc.Z / uu
                        local sap = en * 1.3 + (de < 1 and (1 - de) * 0.12 or (de - 1) * 0.25) + (tw ~= 2 * lw and 0.015 or 0) + (hw % 2 ~= tw % 2 and 0.01 or 0) + math.abs(hd - d) * hc.Z / uu * 0.05
                        L2[#L2 + 1] = {lw = lw, lh = lh, d = d, tw = tw, th = th, hw = hw, hh = hh, hd = hd, top = top, sap = sap, u = uu, pu = top / n - sap}
                    end
                end end end end
            end end end end
        end
        if kesin then
            local a, b, c = math.floor(kesin / hc.X + 0.5), math.floor(kesin / hc.Y + 0.5), math.floor(kesin / hc.Z + 0.5)
            return {{lw = a, lh = 2 * b, d = c, tw = 2 * a, th = 2 * b, hw = a, hh = b, hd = c, top = 13 * a * b * c, sap = 0, u = kesin, pu = 1}}
        end
        for i = 0, 40 do dene2(u0 * (0.75 + i * 0.015)); nefes(3000) end
        table.sort(L2, function(a, b) if math.abs(a.pu - b.pu) > 1e-6 then return a.pu > b.pu end return a.top > b.top end)
        return L2
    end
    local function kusur(P, C2)   -- cogunluktaki blok ve tam oranli buyukluklerin birimi: 1 kat = U1 stud
        local b, bv = nil, 0
        for _, c in ipairs(C2) do local v = c.p[1].v * #c.p; if c.p[1].reg and v > bv then b, bv = c, v end end
        if not b then return nil end
        local d = b.p[1].d
        for m = 1, 12 do local u = d[3] * m; local ok = true
            for i = 1, 2 do local f = u / d[i]; if math.abs(f - math.floor(f + 0.5)) > 0.02 then ok = false end end
            if ok then return b, u, math.floor(13 * u ^ 3 / b.p[1].v + 0.5) end   -- 1 katin blok sayisi; K kat = bu x K^3
        end
        return b
    end
    local function vokselPlan(P, C2, tv, kat2)
        local b, U1 = kusur(P, C2)
        local hc = {}
        if b then   -- hucre adaylari: cogunluktaki blogun halleri + ortak bolenler
            for _, y in ipairs(b.yn) do hc[#hc + 1] = V(y[1], y[2], y[3]) end
            local e = b.p[1].d
            for _, g in ipairs({e[1], 2, 1, 0.5}) do if not (e[3] - e[1] < 0.02 and (g == e[1] or b.p[1].v * #b.p > tv * 0.95)) and tv / g ^ 3 < 60000 then hc[#hc + 1] = V(g, g, g) end end
        end
        local iyi
        local t0 = os.clock()
        for _, h in ipairs(hc) do
            for _, c in ipairs(C2) do c.n = #c.p end
            local T2, n = tipler(C2, h)
            if n * h.X * h.Y * h.Z >= tv * 0.3 and n >= 13 and #T2 > 0 then
                local ol = olculer(n, h, kat2 and U1 and kat2 * U1)
                if kat2 and ol[1].top > n then ol = {} end
                if not kat2 and ol[1] and ol[1].hw >= 5 and ol[1].hh >= 5 then   -- yuz ve ayakkabi icin blok ayir
                    local o = ol[1]
                    local rz = 2 * math.max(1, math.floor(o.hw / 7)) * math.max(1, math.floor(o.hh / 5)) + (o.hw - 2 * math.floor(o.hw * 0.22) + 2) * math.max(1, math.floor(o.hh / 10)) + 2 * o.lw * math.max(1, math.floor(o.lh / 8))
                    if rz < n * 0.12 then local o2 = olculer(n - rz, h); if o2[1] then ol = o2 end end
                end
                for i = 1, math.min(#ol, #C2 > 1 and 14 or 1) do
                    local o = ol[i]
                    if iyi and iyi.pu >= o.pu * math.min(1, n * h.X * h.Y * h.Z / tv) or iyi and os.clock() - t0 > 6 then break end
                    for _, c in ipairs(C2) do c.n = #c.p end
                    local G, bos = {}, 0
                    for _, z in ipairs({{"govde", o.tw, o.th, o.d}, {"bacakR", o.lw, o.lh, o.d}, {"bacakL", o.lw, o.lh, o.d}, {"kolR", o.lw, o.lh, o.d}, {"kolL", o.lw, o.lh, o.d}, {"kafa", o.hw, o.hh, o.hd}}) do
                        local it, bs = kutuDol(T2, z[2], z[3], z[4], h); bos = bos + bs
                        G[z[1]] = {it = it, w = z[2] * h.X, h = z[3] * h.Y, d = z[4] * h.Z}
                    end
                    local ok = true; for _, R in pairs(G) do if #R.it == 0 then ok = false end end
                    local hv = h.X * h.Y * h.Z
                    local pu = (o.top - bos) * hv / tv - o.sap - 2 * bos / o.top
                    if ok and (not iyi or pu > iyi.pu) then
                        -- AYRINTI: artan bloklarla yuz ve ayakkabi. Yarim kalacaksa hic konmaz
                        local ay = 0
                        local function ek(R, l3, on)   -- l3: {{x0, y0, nx, ny}}, hepsi olursa konur
                            local n0 = {}; for q, c in ipairs(C2) do n0[q] = c.n end
                            local yeni = {}
                            for _, q in ipairs(l3) do
                                local it, bs = kutuDol(T2, q[3], q[4], 1, h)
                                if bs > 0 then for q2, c in ipairs(C2) do c.n = n0[q2] end return false end
                                for _, e in ipairs(it) do e.x = e.x + (q[1] + q[3] / 2 - on / 2) * h.X; e.yy = e.yy + q[2] * h.Y; e.z = e.z - (R.d + h.Z) / 2; e.yz = R == G.kafa; yeni[#yeni + 1] = e end
                            end
                            for _, e in ipairs(yeni) do R.it[#R.it + 1] = e; ay = ay + 1 end
                            return true
                        end
                        if not kat2 then
                            if o.hw >= 5 and o.hh >= 5 then
                                local ew, eh = math.max(1, math.floor(o.hw / 7)), math.max(1, math.floor(o.hh / 5))
                                local ex, ey = math.floor(o.hw * 0.27 - ew / 2 + 0.5), math.floor(o.hh * 0.58)
                                local ax = math.floor(o.hw * 0.22); local ay2 = math.max(1, math.floor(o.hh * 0.2)); local t = math.max(1, math.floor(o.hh / 10))
                                local ag = {{ex, ey, ew, eh}, {o.hw - ex - ew, ey, ew, eh}, {ax, ay2, o.hw - 2 * ax, t}}
                                if o.hh >= 7 and ay2 + 2 * t < ey then ag[4] = {ax - 1, ay2 + t, 1, t}; ag[5] = {o.hw - ax, ay2 + t, 1, t} end
                                ek(G.kafa, ag, o.hw)
                            end
                            if o.lw >= 2 then   -- iki ayakkabi birden
                                local hh2 = math.max(1, math.floor(o.lh / 8))
                                local k0 = 0; for _, c in ipairs(C2) do if c.hv then k0 = k0 + c.n * c.hv end end
                                if k0 >= 2 * o.lw * hh2 and ek(G.bacakR, {{0, 0, o.lw, hh2}}, o.lw) then ek(G.bacakL, {{0, 0, o.lw, hh2}}, o.lw) end
                            end
                        end
                        iyi = {G = G, pu = pu, u = o.u, bos = bos, ay = ay, o = o}
                    end
                end
            end
        end
        return iyi
    end
    local function yap(l)
        local P, say = {}, {}
        for _, m in ipairs(l) do local p = parca(m); if p then P[#P + 1] = p end end
        if #P == 0 then return nil, L("Blok se\u{00E7}", "Select blocks", "Elige bloques") end
        local nr = 0; for _, p in ipairs(P) do if p.reg then nr = nr + 1 end end
        if nr >= 6 then for i = #P, 1, -1 do if not P[i].reg then table.remove(P, i) end end end   -- yeterli blok varsa esya kullanilmaz
        for i, p in ipairs(P) do say[i] = p.d[3] end
        table.sort(say); local orta = say[math.ceil(#say / 2)]
        local buyuk = 0
        for i = #P, 1, -1 do if P[i].d[3] > 20 and P[i].d[3] > orta * 4 then table.remove(P, i); buyuk = buyuk + 1 end end   -- zemin gibi dev parca robota alinmaz
        if #P < 6 then return nil, L("En az 6 blok gerekir", "At least 6 blocks needed", "Se necesitan 6 bloques") end
        table.sort(P, function(a, b) if math.abs(a.v - b.v) > 0.01 then return a.v > b.v end return a.rk < b.rk end)   -- ayni renkler yan yana
        local C2 = siniflar(P)
        local tv = 0; for _, p in ipairs(P) do tv = tv + p.v end
        local bs, U1, bir = kusur(P, C2)
        local bilgi = {bir = bir, U1 = U1, n = #P, tur = #C2}
        if Y.kat > 0 then
            if not bir then return nil, L("Bu blok boyunda tam oran yok, OTOMAT\u{0130}K se\u{00E7}", "No perfect size for this block, use AUTO", "No hay tama\u{00F1}o exacto, usa AUTO"), bilgi end
            local ger = bir * Y.kat ^ 3
            if tv < ger * bs.p[1].v * 0.999 then return nil, L("Tam oran i\u{00E7}in " .. math.ceil(ger - tv / bs.p[1].v) .. " blok daha koy", math.ceil(ger - tv / bs.p[1].v) .. " more blocks needed", "Faltan " .. math.ceil(ger - tv / bs.p[1].v) .. " bloques"), bilgi end
        end
        local S = vokselPlan(P, C2, tv, Y.kat > 0 and Y.kat or nil)
        if Y.kat > 0 and not S then return nil, L("Bu bloklar tam oturmuyor, OTOMAT\u{0130}K se\u{00E7}", "These blocks do not fit exactly, use AUTO", "No encajan, usa AUTO"), bilgi end
        if Y.kat == 0 and (not S or S.pu < 0.8) then   -- cok karisik boylar ya da az blok: sira sira dizerek de dene
            local us, gor = {}, {}
            local function uk(u) local q = math.floor(u * 10 + 0.5); if u >= 0.4 and u <= 120 and not gor[q] then gor[q] = true; us[#us + 1] = u end end
            local u0 = (tv / 13) ^ (1 / 3)
            for i = 0, 9 do uk(u0 * (1.12 - i * 0.05)) end
            if #P <= 60 then for _, p in ipairs(P) do for _, d in ipairs(p.d) do uk(d); uk(d / 2); uk(d * 2) end end end
            while #us > 30 do table.remove(us, math.floor(#us * 0.7)) end
            for _, u in ipairs(us) do
                local G, pu = dene(C2, u)
                if G then
                    local v = 0; for _, R in pairs(G) do for _, e in ipairs(R.it) do v = v + e.p.v end end
                    local p2 = 0.4 * pu + 0.6 * math.min(1, v / tv)   -- kare durus + kullanilan blok
                    if not S or p2 > S.pu then S = {G = G, pu = p2, u = u, bos = 0, ay = 0} end
                end
                nefes(#C2 * 200)
            end
        end
        if not S then return nil, L("Bu bloklardan robot \u{00E7}\u{0131}kmad\u{0131}", "No robot from these blocks", "No sale un robot"), bilgi end
        local G, it = S.G, {}
        do   -- yuz belli olsun: gozler ve agiz kafadan en farkli renkteki (ayni boy) bloklarla yer degistirir
            local yr, kf0 = {}, nil
            for _, R in pairs(G) do for _, e in ipairs(R.it) do yr[e.p] = e end end
            for _, e in ipairs(G.kafa.it) do if not e.yz then kf0 = e.p.m.PPart.Color break end end
            local function uz(p) local c = p.m.PPart.Color; return math.abs(c.R - kf0.R) + math.abs(c.G - kf0.G) + math.abs(c.B - kf0.B) end
            for _, e in ipairs(G.kafa.it) do if e.yz and kf0 and e.c then
                local b, bd = nil, uz(e.p) + 0.25
                for _, p in ipairs(e.c.p) do local o = yr[p]; if not (o and (o.yz or o.p ~= p)) then local d = uz(p); if d > bd then b, bd = p, d end end end
                if b then local o = yr[b]; if o then o.p = e.p; yr[e.p] = o else yr[e.p] = nil end e.p = b; yr[b] = e end
            end end
        end
        local function koy(R, x, y0, k)   -- uzvu yerine koy: alt orta (x, y0)
            for _, e in ipairs(R.it) do
                local s = V(e.y[1], e.y[2], e.y[3])
                it[#it + 1] = {p = e.p, yz = e.yz, s = s, k = k, yer = k == 1 and "kafa" or k and (k < 4 and "kol" or "bacak") or "govde", x = x + e.x, y = y0 + e.yy, z = e.z, cf = CFrame.new(x + e.x, y0 + e.yy, e.z) * cevir(e.p, e.y) * CFrame.new(e.p.o * -1)}
            end
        end
        local gv, bR, bL, kR, kL, kf = G.govde, G.bacakR, G.bacakL, G.kolR, G.kolL, G.kafa
        local bh = math.max(bR.h, bL.h)
        local xR, xL = BOS / 2 + bR.w / 2, BOS / 2 + bL.w / 2
        koy(bR, xR, 0, 4); koy(bL, -xL, 0, 5)
        local g0 = bh + BOS; koy(gv, 0, g0)
        local top = g0 + gv.h
        koy(kf, 0, top + BOS, 1)
        local kt = math.max(top, math.max(kR.h, kL.h) + 0.4)   -- kol yere degmesin
        local function ic(R, dis) local x = gv.w / 2; if kt - R.h < bh + BOS then x = math.max(x, dis) end if kt > top + 0.01 then x = math.max(x, kf.w / 2) end return x + BOS + R.w / 2 end
        local kx, ky2 = ic(kR, BOS / 2 + bR.w), ic(kL, BOS / 2 + bL.w)
        koy(kR, kx, kt - kR.h, 2); koy(kL, -ky2, kt - kL.h, 3)
        local a, b = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9)
        for _, e in ipairs(it) do local q = V(e.x, e.y, e.z); local u, w = q - e.s * 0.5, q + e.s * 0.5; a = V(math.min(a.X, u.X), math.min(a.Y, u.Y), math.min(a.Z, u.Z)); b = V(math.max(b.X, w.X), math.max(b.Y, w.Y), math.max(b.Z, w.Z)) end
        local function om(R) return kt - math.min(R.h * 0.25, R.w / 2) end   -- omuz ekleminin yeri
        local har = {
            {p = {0, top + BOS, 0}, a = {0, 1, 0}, g = 16, s = 0.5},
            {p = {kx, om(kR), 0}, a = {1, 0, 0}, g = 30, s = 1.3, f = 0}, {p = {-ky2, om(kL), 0}, a = {1, 0, 0}, g = 30, s = 1.3, f = 0.5},
            {p = {xR, bh, 0}, a = {1, 0, 0}, g = 26, s = 1.3, f = 0.5}, {p = {-xL, bh, 0}, a = {1, 0, 0}, g = 26, s = 1.3, f = 0}}
        return {it = it, har = har, bh = bh, a = a, b = b, box = b - a, art = #P - #it, buyuk = buyuk, n = #it, puan = S.pu, u = S.u, ay = S.ay, bos = S.bos, bilgi = bilgi}
    end
    Y.plan = yap
    local AZ = 6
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
    Y.on = function(kapa)
        if PV and kapa then onKapat() draw() return end
        onKapat(); secMod(false)
        local P, w = yap(temizle()); if not P then notify(w) return end
        local B, w2 = yerBul(P); if not B then notify(w2) return end
        PV = Instance.new("Folder"); PV.Name = "SPRB_RobotOn"; PV.Parent = WS:FindFirstChild("SPRB_Ghosts") or WS
        local gl = P.it
        if #gl > 1500 then   -- cok blok: her uzuv tek kutu
            local m = {}
            for _, e in ipairs(P.it) do local k = e.k or 0; local a, b = V(e.x, e.y, e.z) - e.s * 0.5, V(e.x, e.y, e.z) + e.s * 0.5; local q = m[k]; if not q then m[k] = {a = a, b = b, p = e.p} else q.a = V(math.min(q.a.X, a.X), math.min(q.a.Y, a.Y), math.min(q.a.Z, a.Z)); q.b = V(math.max(q.b.X, b.X), math.max(q.b.Y, b.Y), math.max(q.b.Z, b.Z)) end end
            gl = {}; for _, q in pairs(m) do local c = (q.a + q.b) * 0.5; gl[#gl + 1] = {s = q.b - q.a, x = c.X, y = c.Y, z = c.Z, p = q.p} end
        end
        for _, e in ipairs(gl) do
            local g = Instance.new("Part"); g.Anchored = true; g.CanCollide = false; g.CanQuery = false; g.CanTouch = false; g.CastShadow = false
            g.Size = e.s; g.CFrame = B * CFrame.new(e.x, e.y, e.z); g.Color = e.p.m.PPart.Color; g.Transparency = 0.3; g.Parent = PV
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
                    local alt = L2[k + 4] and k >= 2 and k <= 5 and L2[k + 4][1]
                    if alt and u[1] and u[2] then   -- R15: dirsek ve diz bukulmesi butun kola yayilir
                        local g2 = u[2].CFrame
                        local a = (g2:PointToObjectSpace((alt.CFrame * CFrame.new(0, -alt.Size.Y / 2, 0)).Position) - g2:PointToObjectSpace((u[1].CFrame * CFrame.new(0, u[1].Size.Y / 2, 0)).Position))
                        local b = R.UpVector * -1
                        if a.Magnitude > 0.05 then
                            a = a.Unit; local x, c = b:Cross(a), math.clamp(b:Dot(a), -1, 1)
                            if x.Magnitude > 1e-3 then R = CFrame.fromAxisAngle(x.Unit, math.acos(c)) * R end
                        end
                    end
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
    local function yerinde(j) local m = j._m; local pp = m.Parent and m:FindFirstChild("PPart"); return pp and (pp.Position - j.worldCF.Position).Magnitude < 0.3 and pp.CFrame.UpVector:Dot(j.worldCF.UpVector) > 0.99 and pp.CFrame.LookVector:Dot(j.worldCF.LookVector) > 0.99 end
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
            for tur = 1, 4 do
                local l = {}; for _, j in ipairs(kalan(yerde)) do if ic(j) then l[#l + 1] = j end end
                if #l == 0 or GENV.SPRB_HALT then break end
                A.ensure("TrowelTool"); local rf = A.rfOf("TrowelTool", "OperationRF"); if not rf then break end
                -- ayni miktar kayanlar tek istekte (en cok 100), istekler ust uste gider
                local g, s = {}, {}
                for _, j in ipairs(l) do
                    local a = j._m.PPart.CFrame; local d = j.worldCF.Position - a.Position
                    local k = tur < 3 and a.UpVector:Dot(j.worldCF.UpVector) > 0.9999 and a.LookVector:Dot(j.worldCF.LookVector) > 0.9999 and string.format("%.2f %.2f %.2f", d.X, d.Y, d.Z) or j
                    local q = g[k]; if not q or #q >= 100 then q = {}; g[k] = q; s[#s + 1] = q end
                    q[#q + 1] = j
                end
                table.sort(s, function(a, b) return #a > #b end)   -- kalabaliklar once ve cevabi beklenerek
                local uc, n, sin = 0, 0, tur == 1 and 24 or tur == 2 and 8 or 1
                for _, q in ipairs(s) do
                    if GENV.SPRB_HALT then break end
                    A.waitFor(function() return uc < sin end, 1.5)
                    uc = uc + 1
                    task.spawn(function()
                        local ms = {}; for i, j in ipairs(q) do ms[i] = j._m end
                        local a = q[1]._m.Parent and q[1]._m:FindFirstChild("PPart")
                        if a then pcall(function() rf:InvokeServer(ms, a.CFrame, q[1].worldCF, "Move") end) end
                        uc = uc - 1
                    end)
                    n = n + #q; Y.nk = n .. " / " .. #js
                    if #q >= 4 then A.waitFor(function() return uc == 0 end, 1.5) elseif tur == 1 and #s < 60 then task.wait(0.04) elseif sin == 1 then A.waitFor(function() return uc == 0 and yerde(q[1]) end, 0.8) end
                end
                A.waitFor(function() return uc <= 0 end, 3)
                local t1, kl = os.clock(), #kalan(yerde)
                while kl > 0 and os.clock() - t1 < 1.5 do task.wait(0.15); kl = #kalan(yerde) end
            end
        end)
        A.busy = false; Y.nk = nil
        local l = {}; for _, j in ipairs(js) do local te = A.trackedBy[j._m]; if te then te.paused = false end; if j._m.Parent and not yerinde(j) then l[#l + 1] = j end end
        if #l > 0 and not GENV.SPRB_HALT then   -- kuyruk: arsa disindaki, Trowel'in almadigi, INF isteyen
            log("ROBOT | normal yolla gidecek " .. #l)
            for _, j in ipairs(l) do local pp = j._m.PPart; j.existing = j._m end
            K.yazi.isle(l)
            bekle(l, function(j) if not j.existing then local m = j.carrier or j._mdl; if m and m ~= j._m and m.Parent and m:FindFirstChild("PPart") then j._m = m end end return yerinde(j) end)   -- yenisi konduysa artik o
        end
        K.yazi.birak(h)
    end
    -- ayni cins bloklar arasinda es degistir: cok blok AYNI miktar kaysin (tek istekte 100 blok tasinir)
    K.esle = function(l2, B)
        local W = B - B.Position
        local src, dst = {}, {}   -- src: {p, dn, konum}; dst: {q, konum}
        local function yv(v) return math.floor(v * 20 + 0.5) end
        for i, q in ipairs(l2) do src[i] = {p = q.p, dn = q.cf - q.cf.Position, v = q.p.m.PPart.Position}; dst[i] = {q = q, v = (B * q.cf).Position} end
        local ofs = l2[1].p.o
        local ks, ns, nd = {}, #src, #dst
        local function ak(x, y, z) return x .. "," .. y .. "," .. z end
        for i, a in ipairs(src) do a.x, a.y, a.z = yv(a.v.X), yv(a.v.Y), yv(a.v.Z); ks[ak(a.x, a.y, a.z)] = a end
        for _, a in ipairs(dst) do a.x, a.y, a.z = yv(a.v.X), yv(a.v.Y), yv(a.v.Z) end
        local function ver(d, a) a.q0 = true; d.al = true; d.q.p = a.p; d.q.cf = CFrame.new(d.q.x, d.q.y, d.q.z) * a.dn * CFrame.new(ofs * -1) end
        local t0 = os.clock()
        while nd > 0 and os.clock() - t0 < 8 do
            -- oylama: birkac hedef x butun kaynaklar -> en cok tekrarlanan kayma
            local kd, kk = {}, {}
            for _, d in ipairs(dst) do if not d.al then kd[#kd + 1] = d end end
            for _, a in ipairs(src) do if not a.q0 then kk[#kk + 1] = a end end
            nd = #kd; if nd == 0 then break end
            local oy, en = {}, {}
            for i = 1, math.min(12, nd) do local d = kd[math.floor((i - 0.5) * nd / math.min(12, nd)) + 1]
                for _, a in ipairs(kk) do local k = ak(d.x - a.x, d.y - a.y, d.z - a.z); local o = oy[k]; if not o then o = {n = 0, x = d.x - a.x, y = d.y - a.y, z = d.z - a.z}; oy[k] = o end o.n = o.n + 1; if o.n > 1 or #en < 3 then en[#en + 1] = o end end
                nefes(#kk * 3)
            end
            table.sort(en, function(a, b) return a.n > b.n end)
            local b, bn, gor, say = nil, 0, {}, 0
            for _, o in ipairs(en) do if not gor[o] then gor[o] = true; say = say + 1; if say > 6 then break end
                local n = 0; for _, d in ipairs(kd) do local a = ks[ak(d.x - o.x, d.y - o.y, d.z - o.z)]; if a and not a.q0 then n = n + 1 end end
                nefes(nd * 2); if n > bn then b, bn = o, n end
            end end
            if not b or bn < 2 then break end
            for _, d in ipairs(kd) do local a = ks[ak(d.x - b.x, d.y - b.y, d.z - b.z)]; if a and not a.q0 then ver(d, a) end end
            dst = kd; src = kk
        end
        local bos = {}; for _, a in ipairs(src) do if not a.q0 then bos[#bos + 1] = a end end
        local i = 0; for _, d in ipairs(dst) do if not d.al then i = i + 1; ver(d, bos[i]) end end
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
                for _, q in ipairs(P.it) do if q.p.reg then   -- blok zaten dogru yone bakiyorsa hic donmez
                    local r = (B - B.Position):Inverse() * (q.p.m.PPart.CFrame - q.p.m.PPart.CFrame.Position)
                    local s0, a, b2, c2 = q.p.s, r.RightVector, r.UpVector, r.LookVector
                    local h = V(math.abs(a.X) * s0.X + math.abs(b2.X) * s0.Y + math.abs(c2.X) * s0.Z, math.abs(a.Y) * s0.X + math.abs(b2.Y) * s0.Y + math.abs(c2.Y) * s0.Z, math.abs(a.Z) * s0.X + math.abs(b2.Z) * s0.Y + math.abs(c2.Z) * s0.Z)
                    if (h - q.s).Magnitude < 0.02 then q.cf = CFrame.new(q.x, q.y, q.z) * r end
                end end
                do   -- ayni cins bloklar: sahnedeki sirayla robottaki sira eslesir, cogu tek istekte gider
                    local g = {}
                    for _, q in ipairs(P.it) do if q.p.reg then local r = B * q.cf; local k = q.p.rk .. string.format("%.2f %.2f %.2f|%.2f %.2f %.2f|%.2f %.2f %.2f", q.s.X, q.s.Y, q.s.Z, r.UpVector.X, r.UpVector.Y, r.UpVector.Z, r.LookVector.X, r.LookVector.Y, r.LookVector.Z); g[k] = g[k] or {}; table.insert(g[k], q) end end
                    for _, l2 in pairs(g) do if #l2 > 1 then K.esle(l2, B) end end
                end
                for _, q in ipairs(P.it) do js[#js + 1] = {name = q.p.m.Name, worldCF = B * q.cf, zone = zone, keepServo = false, _m = q.p.m, _q = q} end
                gotur(js)
                local ye = {}
                for _, j in ipairs(js) do local m0 = j._q.p.m; if j._m ~= m0 then ye[m0] = j._m; eski[j._m] = eski[m0]; eski[m0] = nil; j._q.p.m = j._m end end
                for i, m in ipairs(Y.l) do Y.l[i] = ye[m] or m end
                local n = 0; for _, j in ipairs(js) do if yerinde(j) then j._q.tam = true; n = n + 1; pcall(function() j._m:SetAttribute("SPRBRobot", true) end) end end
                Y.R = P
                log(string.format("ROBOT | %d/%d parca yerinde | puan %.2f, birim %.1f, ayrinti %d, bos %d | secili %d, artan %d, dev %d | %.1f sn", n, #js, P.puan, P.u, P.ay, P.bos, P.bilgi.n, P.art, P.buyuk, os.clock() - t0))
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
                for m, q in pairs(Y.eski or {}) do local pp = m.Parent and m:FindFirstChild("PPart"); if pp then local b = (pp.Size - q.s).Magnitude > 0.05; js[#js + 1] = {name = m.Name, worldCF = q.cf, zone = c.zone, keepServo = false, _m = m} end end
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
    Y.embed = function(w)
    local kx, ky = 1.24, 1.22   -- sayfa genisligine gore
    local function el(cls, x, y, wd, h, txt, sz, c)
        local e = Instance.new(cls, w); e.Position = UDim2.new(0, math.floor(x * kx), 0, math.floor((y - 18) * ky)); e.Size = UDim2.new(0, math.floor(wd * kx), 0, math.floor(h * ky)); e.Font = Enum.Font.GothamBold; e.TextSize = sz; e.TextColor3 = C(255, 255, 255); e.Text = txt; e.BorderSizePixel = 0; e.TextWrapped = true
        if c then e.BackgroundColor3 = c; A.corner(e, UDim.new(0, 6)) else e.BackgroundTransparency = 1; e.TextXAlignment = Enum.TextXAlignment.Left end
        return e
    end
    local function bt(x, y, wd, h, c, fn) local b = el("TextButton", x, y, wd, h, "", 12, c); b.MouseButton1Click:Connect(function() task.spawn(fn) end) return b end
    local st = el("TextLabel", 8, 18, 222, 40, "", 11); st.TextColor3 = C(190, 200, 215)
    local nt = el("TextLabel", 8, 260, 222, 60, "", 11); nt.TextColor3 = C(150, 155, 170); nt.TextYAlignment = Enum.TextYAlignment.Top
    local function acik() return w.Visible and w.Parent.Visible end
    local bS = bt(8, 58, 108, 28, BLU, function() if not Y.is then secMod(not Y.pick) end end)
    local bH = bt(120, 58, 108, 28, BLU, function() if not Y.is then Y.hepsi() end end)
    local bT = bt(8, 90, 108, 24, DRK, function() Y.yapi = not Y.yapi; draw() end)
    local bX = bt(120, 90, 108, 24, DRK, function() if not Y.is then Y.l = {}; onKapat(); kutuCiz(); draw() end end)
    local bM = bt(8, 118, 220, 28, DRK, function() Y.yer = Y.yer % 3 + 1; draw() end)
    local bO = bt(8, 150, 108, 28, BLU, function() if not Y.is then Y.on(true) end end)
    local function katGit(d) if Y.is then return end Y.kat = math.clamp(Y.kat + d, 0, 60); Y.hes = nil; if PV then Y.on() end draw() end
    local bQ = bt(120, 150, 24, 28, PUR, function() katGit(-1) end); bQ.Text = "-"
    local tK = el("TextLabel", 145, 150, 58, 28, "", 10); tK.TextXAlignment = Enum.TextXAlignment.Center
    local bW = bt(204, 150, 24, 28, PUR, function() katGit(1) end); bW.Text = "+"
    local bG = bt(8, 182, 220, 34, GRN, function() if not Y.is then Y.kur() end end); bG.TextSize = 14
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
        if not acik() then return end
        local n = #temizle()
        local im = n .. "|" .. Y.kat .. "|" .. tostring(Y.l[1]) .. tostring(Y.l[n])
        if Y.hes ~= im and n >= AZ and not Y.is and not Y.hesap then   -- hesap arkada, secim degisince
            Y.hesap = true
            task.spawn(function()
                task.wait(0.3)
                local ok, P, w2, bg = pcall(yap, Y.l)
                Y.hes = im; Y.hesap = nil
                Y.son = ok and {n = P and P.n, bilgi = P and P.bilgi or bg, w = not P and w2 or nil} or {w = L("Hesap hatas\u{0131}: ", "Error: ", "Error: ") .. tostring(P)}
                if not ok then log("ROBOT HATASI (hesap): " .. tostring(P)) end
                draw()
            end)
        end
        local hb = n >= AZ and Y.son and Y.son.bilgi
        nt.Text = L("Bloklar\u{0131}n boyuna hi\u{00E7} dokunulmaz. Script hepsini orant\u{0131}l\u{0131} da\u{011F}\u{0131}t\u{0131}r: blok artt\u{0131}k\u{00E7}a robot b\u{00FC}y\u{00FC}r ve y\u{00FC}z\u{00FC} belli olur.\n+ / - ile b\u{00FC}y\u{00FC}kl\u{00FC}k se\u{00E7}, tam ka\u{00E7} blok gerekti\u{011F}i yazar.", "Block sizes are never changed. All blocks are shared out in proportion: more blocks, bigger robot with a face.\nUse + / - to choose a size and see the exact block count.", "El tama\u{00F1}o de los bloques nunca cambia. Todos se reparten en proporci\u{00F3}n: m\u{00E1}s bloques, robot m\u{00E1}s grande.\nCon + / - eliges tama\u{00F1}o y ves cu\u{00E1}ntos hacen falta.")
        st.Text = Y.is and L("Yap\u{0131}l\u{0131}yor...", "Building...", "Creando...") .. (Y.nk and " " .. Y.nk or "")
            or Y.tk and ((SR.S and SR.S.drive) and L("Robotu s\u{00FC}r\u{00FC}yorsun", "You drive the robot", "Conduces el robot") or L("Robot seni taklit ediyor", "Robot copies you", "El robot te imita"))
            or Y.pick and L("Bloklar\u{0131}na t\u{0131}kla, tekrar t\u{0131}klarsan \u{00E7}\u{0131}kar", "Click your blocks, click again to remove", "Haz clic en tus bloques") .. " (" .. n .. ")"
            or n < AZ and L("Se\u{00E7}ili: ", "Selected: ", "Elegidos: ") .. n .. L(" blok (en az 6)", " blocks (min 6)", " bloques (m\u{00ED}n. 6)") .. "\n" .. L("Tam kusursuz: ayn\u{0131} boy 13, 104, 351, 832 ya da 1625 blok", "Perfect: 13, 104, 351, 832 or 1625 same-size blocks", "Perfecto: 13, 104, 351, 832 o 1625 bloques iguales")
            or (Y.hesap or not Y.son) and L("Hesaplan\u{0131}yor... ", "Calculating... ", "Calculando... ") .. n
            or Y.son.w and n .. L(" blok. ", " blocks. ", " bloques. ") .. Y.son.w
            or L("Se\u{00E7}ili ", "Selected ", "Elegidos ") .. n .. L(", robotta ", ", in robot ", ", en robot ") .. Y.son.n .. (function()
                if not (hb and hb.bir) then return "\n" .. L("Boylar kar\u{0131}\u{015F}\u{0131}k: tam kusursuz i\u{00E7}in ayn\u{0131} boy blok koy", "Mixed sizes: use same-size blocks for a perfect robot", "Tama\u{00F1}os mezclados: usa bloques iguales") end
                local k = 1; while hb.bir * k ^ 3 <= hb.n do k = k + 1 end
                local t = ""; if k > 1 then t = hb.bir * (k - 1) ^ 3 .. " (" .. k - 1 .. "x), " end
                return "\n" .. L("Tam kusursuz: ", "Perfect: ", "Perfecto: ") .. t .. hb.bir * k ^ 3 .. " (" .. k .. "x), " .. hb.bir * (k + 1) ^ 3 .. " (" .. k + 1 .. "x)"
            end)()
                .. "\n" .. (function() local g, v = 6, GENV.SPRB_SERVOVAR(); return n < AZ and "" or "Servo: " .. g .. L(" gerekir, sende ", " needed, you have ", " hacen falta, tienes ") .. v .. (v < g and (GENV.SPRB_CARN("Servo")) < 1 and L(" (en az 1 servon olmal\u{0131})", " (you need at least 1)", " (necesitas 1)") or v < g and L(" (INF v2 tamamlar)", " (INF v2 fills)", " (INF v2)") or "") end)()
        bS.Text = Y.pick and L("SE\u{00C7}\u{0130}M: A\u{00C7}IK", "SELECTING: ON", "ELIGIENDO: SI") or L("BLOK SE\u{00C7}", "SELECT BLOCKS", "ELEGIR BLOQUES"); bS.BackgroundColor3 = Y.pick and GRN or BLU
        bH.Text = L("ARSAMDAK\u{0130} HEPS\u{0130}", "ALL ON MY PLOT", "TODO MI TERRENO")
        bT.Text = Y.yapi and L("T\u{0131}kla: biti\u{015F}ik yap\u{0131}", "Click: joined build", "Clic: todo unido") or L("T\u{0131}kla: tek blok", "Click: one block", "Clic: un bloque")
        bX.Text = L("SE\u{00C7}\u{0130}M\u{0130} S\u{0130}L", "CLEAR", "QUITAR")
        bM.Text = L("Yer: ", "Place: ", "Lugar: ") .. (Y.yer == 1 and L("YANIMDA", "NEXT TO ME", "A MI LADO") or Y.yer == 2 and L("ARKAMDA", "BEHIND ME", "DETR\u{00C1}S DE M\u{00CD}") or L("ROBOTUN \u{0130}\u{00C7}\u{0130}NDEY\u{0130}M", "I AM INSIDE IT", "ESTOY DENTRO"))
        bO.Text = L("\u{00D6}N\u{0130}ZLEME", "PREVIEW", "VISTA PREVIA"); bO.BackgroundColor3 = PV and GRN or BLU
        tK.Text = Y.kat == 0 and L("B\u{00DC}Y\u{00DC}KL\u{00DC}K\nOTOMAT\u{0130}K", "SIZE\nAUTO", "TAMA\u{00D1}O\nAUTO") or Y.kat .. L(" KAT", "x", "x") .. (hb and hb.bir and "\n" .. hb.bir * Y.kat ^ 3 .. L(" blok", " blocks", " bloq.") or "")
        bG.Text = Y.is and "..." or L("KUR", "BUILD", "CREAR")
        bF.Text = L("TAKL\u{0130}T ET", "COPY ME", "IM\u{00CD}TAME"); bF.BackgroundColor3 = Y.tk and SR.S and SR.S.follow and C(170, 100, 30) or GRN
        bD.Text = L("S\u{00DC}R", "DRIVE", "MANEJAR"); bD.BackgroundColor3 = Y.tk and SR.S and SR.S.drive and C(170, 100, 30) or BLU
        bE.Text = L("ESK\u{0130} YER\u{0130}NE", "PUT BACK", "DEVOLVER")
    end
    Y.draw = draw
    local once
    task.spawn(function() while w.Parent do   -- sekme acik / kapali
        local v = acik()
        if v ~= once then
            once = v; Y.acik = v
            if v then kutuCiz() else secMod(false); onKapat(); kutuSil() end
        end
        if v then pcall(draw) end
        task.wait(0.4)
    end end)
    task.spawn(GENV.SPRB_NEED, "Surus")
    end
end
return true
-- SON Robot
