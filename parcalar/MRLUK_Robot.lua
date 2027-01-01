-- MRLUK_Robot surum=16 api=1
-- Placer bunu kendisi indirir ve calistirir; tek basina calismaz. ROBOT YAP: arsadaki bloklardan robot; ben ne yaparsam onu yapar (yuru, zipla, dans)
local A = ...
if type(A) ~= "table" or A.api ~= 1 then pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Placer", Text = "\u{00D6}nce Placer'\u{0131} a\u{00E7} / Open the Placer first / Abre primero el Placer", Duration = 8}) end) return end
local GENV, LP, WS, log, notify = A.GENV, A.LP, A.WS, A.log, A.notify
local K, SR, L, UIS = GENV.MRLUK_PKT, GENV.MRLUK_SUR, GENV.MRLUK_L, game:GetService("UserInputService")
if not (K and K.yazi and K.yazi.isle) then log("ROBOT | placer eski, guncelle") return end
do
    local Y = {l = {}, kat = 0, yer = 1, yapi = true, sekil = 1, yuz = 1, sapka = 0, hkat = 0, stil = 2, hiz = 2}   -- l: secili bloklar
    GENV.MRLUK_ROBOT = Y
    local V, C = Vector3.new, Color3.fromRGB
    local BOS = 0.2   -- uzuvlar arasi bosluk (degerse yapisir, oynamaz)
    local draw = function() end
    -- ===== PARCA: olculer (esyada butun modelin kutusu) =====
    local function parca(m)
        local pp = m.Parent and m:FindFirstChild("PPart"); if not pp then return nil end
        local reg = GENV.MRLUK_IsReg(m.Name) and m.Name ~= "BalloonBlock"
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
    -- SAPKA: kafanin ustune hucre kutulari {x0, y0, z0, nx, ny, nz}. hw x hd = kafanin ustu
    local function sapkaKutu(t, hw, hd)
        local z, zn = hd > 2 and 1 or 0, hd > 2 and hd - 2 or hd
        if t == 0 then return {} end
        if hw < 3 then return {{0, 0, 0, hw, 1, hd}} end
        if t == 1 then   -- silindir
            if hw == 3 then return {{0, 0, 0, 3, 1, hd}, {1, 1, z, 1, 1, zn}} end
            return {{-1, 0, -1, hw + 2, 1, hd + 2}, {1, 1, z, hw - 2, math.max(2, math.floor(hw * 0.5 + 0.5)), zn}}
        elseif t == 2 then   -- tac
            local l = hd > 2 and {{0, 0, 0, hw, 1, 1}, {0, 0, hd - 1, hw, 1, 1}, {0, 0, 1, 1, 1, hd - 2}, {hw - 1, 0, 1, 1, 1, hd - 2}} or {{0, 0, 0, hw, 1, hd}}
            local sv = {0, hw - 1}; if hw % 2 == 1 and hw >= 5 then sv[3] = (hw - 1) / 2 elseif hw >= 8 then sv[3] = hw / 2 - 1; sv[4] = hw / 2 end
            for _, x in ipairs(sv) do l[#l + 1] = {x, 1, 0, 1, 1, 1}; if hd > 1 then l[#l + 1] = {x, 1, hd - 1, 1, 1, 1} end end
            return l
        elseif t == 3 then   -- parti sapkasi
            local l, i = {}, 0
            while hw - 2 * i > 0 do local d = hd - 2 * i; l[#l + 1] = {i, i, d > 0 and i or math.floor((hd - 1) / 2), hw - 2 * i, 1, d > 0 and d or 1}; i = i + 1 end
            return l
        end
        local v = math.max(1, math.floor(hd * 0.4 + 0.5))   -- kep
        return {{0, 0, 0, hw, math.max(1, math.floor(hw * 0.3 + 0.5)), hd}, {0, 0, -v, hw, 1, v}}
    end
    local function hacim(l) local n = 0; for _, q in ipairs(l) do n = n + q[4] * q[5] * q[6] end return n end
    -- YUZ: kafanin onune {x0, y0, nx, ny}. 1 gulen 2 duz 3 uzgun 4 saskin 5 kizgin 6 yok
    local function yuzKutu(t, hw, hh)
        if t == 6 or hw < 5 or hh < 5 then return {} end
        local ew, eh = math.max(1, math.floor(hw / 7)), math.max(1, math.floor(hh / 5))
        local ex, ey = math.floor(hw * 0.27 - ew / 2 + 0.5), math.floor(hh * 0.58)
        local ax, ay, k = math.floor(hw * 0.22), math.max(1, math.floor(hh * 0.2)), math.max(1, math.floor(hh / 10))
        local l = {{ex, ey, ew, eh}, {hw - ex - ew, ey, ew, eh}}
        local kose = hh >= 7 and ay + 2 * k < ey
        if t == 4 then local g = hw % 2 == 1 and math.max(1, 2 * math.floor(hw / 9) + 1) or 2 * math.max(1, math.floor(hw / 9)); l[3] = {(hw - g) / 2, ay, g, kose and 2 * k or k}
        elseif t == 3 and kose and ax >= 1 then l[3] = {ax, ay + k, hw - 2 * ax, k}; l[4] = {ax - 1, ay, 1, k}; l[5] = {hw - ax, ay, 1, k}
        else l[3] = {ax, ay, hw - 2 * ax, k}; if t == 1 and kose and ax >= 1 then l[4] = {ax - 1, ay + k, 1, k}; l[5] = {hw - ax, ay + k, 1, k} end end
        if t == 5 and ey + eh < hh then local g = math.min(ew + 1, math.floor(hw / 2) - ex); l[#l + 1] = {ex, ey + eh, g, 1}; l[#l + 1] = {hw - ex - g, ey + eh, g, 1} end   -- catik kas
        return l
    end
    -- {x0, y0, z0, nx, ny, nz} kutularini hucre hucre doldur; tek hucre eksik kalirsa hicbiri konmaz
    local function kutular(T2, C2, l, h, ox, oy, oz)
        local n0, yeni = {}, {}; for q, c in ipairs(C2) do n0[q] = c.n end
        for _, q in ipairs(l) do
            local it, bs = kutuDol(T2, q[4], q[5], q[6], h)
            if bs > 0 then for q2, c in ipairs(C2) do c.n = n0[q2] end return nil end
            for _, e in ipairs(it) do e.x = e.x + (q[1] + q[4] / 2) * h.X + ox; e.yy = e.yy + q[2] * h.Y + oy; e.z = e.z + (q[3] + q[6] / 2) * h.Z + oz; yeni[#yeni + 1] = e end
        end
        return yeni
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
                if not kat2 and ol[1] then   -- yuz, ayakkabi ve sapka icin blok ayir
                    local o = ol[1]
                    local rz = o.hw >= 5 and o.hh >= 5 and (function() local a = 2 * o.lw * math.max(1, math.floor(o.lh / 8)); for _, q in ipairs(yuzKutu(Y.yuz, o.hw, o.hh)) do a = a + q[3] * q[4] end return a end)() or 0
                    if rz >= n * 0.12 then rz = 0 end
                    local sp = hacim(sapkaKutu(Y.sapka, o.hw, o.hd))
                    if rz + sp > 0 and n - rz - sp >= 13 then
                        local o2 = olculer(n - rz - sp, h)
                        if o2[1] and (sp == 0 or o2[1].sap <= o.sap + 0.08) then ol = o2 elseif sp > 0 and rz > 0 then o2 = olculer(n - rz, h); if o2[1] then ol = o2 end end
                    end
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
                            local yk = yuzKutu(Y.yuz, o.hw, o.hh)
                            if #yk > 0 then ek(G.kafa, yk, o.hw) end
                            if Y.sapka > 0 then
                                local R = G.kafa
                                local l = kutular(T2, C2, sapkaKutu(Y.sapka, o.hw, o.hd), h, -R.w / 2, R.h, -R.d / 2)
                                for _, e in ipairs(l or {}) do e.yz = true; R.it[#R.it + 1] = e; ay = ay + 1 end
                                R.sap = l and true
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
    -- ===== DIGER SEKILLER: kutular birim cinsinden {x0, y0, z0, x1, y1, z1}. on taraf -Z. o = BOS kadar ayrilma, ek: konmasa da olur
    local function iki(k, q, o, e)   -- sag + sol
        local a, b = {k = k, o = o, e = e, b = {}}, {k = k + 1, o = {-o[1], o[2], o[3]}, e = e, b = {}}
        for i, c in ipairs(q) do a.b[i] = c; b.b[i] = {-c[4], c[2], c[3], -c[1], c[5], c[6], ek = c.ek} end
        return a, b
    end
    local SEK = {}
    do
        local a, b = iki(2, {{1, 3, -0.4, 1.8, 6.5, 0.4}}, {1.5, 1, 0}, "ust")
        local c, d = iki(4, {{0, 0, -0.5, 1, 4, 0.5}}, {0.5, 0, 0}, "ust")
        SEK[2] = {{o = {0, 1, 0}, b = {{-1, 4, -0.5, 1, 6.5, 0.5}}}, {k = 1, o = {0, 2, 0}, e = "alt", b = {{-0.65, 6.5, -0.65, 0.65, 7.8, 0.65}}}, a, b, c, d}   -- uzun robot
        a, b = iki(2, {{0.3, 0, -1.8, 1, 1.4, -1.1}}, {0.5, 0, 0}, "ust")
        c, d = iki(4, {{0.3, 0, 1.1, 1, 1.4, 1.8}}, {0.5, 0, 0}, "ust")
        SEK[3] = {dort = true, {o = {0, 1, 0}, b = {{-1, 1.4, -1.8, 1, 3, 1.8}}},   -- kopek
            {k = 1, o = {0, 1, -1}, e = "arka", b = {{-0.8, 2.2, -3.4, 0.8, 3.8, -1.8}, {-0.4, 2.2, -4.1, 0.4, 2.9, -3.4}, {0.35, 3.8, -2.6, 0.8, 4.4, -2.1, ek = true, kulak = true}, {-0.8, 3.8, -2.6, -0.35, 4.4, -2.1, ek = true, kulak = true}}},
            a, b, c, d, {k = 10, o = {0, 1, 1}, e = "on", b = {{-0.25, 2.5, 1.8, 0.25, 3, 2.9}, {-0.25, 3, 2.4, 0.25, 3.7, 2.9, ek = true}}}}
        a, b = iki(2, {{0.4, 2.7, -1.8, 0.8, 3.2, -1}}, {0, 1, -1}, "arka")
        c, d = iki(4, {{0.2, 0, -0.5, 1, 1.8, 0.6}, {0.2, 0, -1, 1, 0.4, -0.5, ek = true}}, {0.5, 0, 0}, "ust")
        SEK[4] = {{o = {0, 1, 0}, b = {{-1, 1.8, -1, 1, 4.2, 1.2}}},   -- dinozor
            {k = 1, o = {0, 2, 0}, e = "alt", b = {{-0.8, 4.2, -1, 0.8, 5.7, 0.6}, {-0.6, 4.2, -2.3, 0.6, 5.1, -1}}}, a, b, c, d,
            {k = 10, o = {0, 1, 1}, e = "on", b = {{-0.6, 2, 1.2, 0.6, 3.3, 2.8}, {-0.35, 2, 2.8, 0.35, 2.7, 4.6}}}}
        -- EL: avuc + bilek; parmak k (1 bas, 2 isaret, 3 orta, 4 yuzuk, 5 serce) kok, 10 + k uc
        local el = {ozel = "el", {o = {0, 0, 0}, b = {{-2, 1.2, -0.5, 2, 5, 0.5}, {-1.2, 0, -0.5, 1.2, 1.2, 0.5}}},
            {k = 1, o = {2.5, 0, 0}, e = "alt", b = {{2, 2.2, -0.5, 3, 3.9, 0.5}}}, {k = 11, o = {2.5, 1, 0}, e = "alt", b = {{2, 3.9, -0.5, 3, 5.2, 0.5}}}}
        for f, q in ipairs({{1, 1.6, 1.4, 1.5}, {0, 1.8, 1.6, 0.5}, {-1, 1.6, 1.4, -0.5}, {-2, 1.3, 1.1, -1.5}}) do
            el[#el + 1] = {k = f + 1, o = {q[4], 1, 0}, e = "alt", b = {{q[1], 5, -0.5, q[1] + 1, 5 + q[2], 0.5}}}
            el[#el + 1] = {k = f + 11, o = {q[4], 2, 0}, e = "alt", b = {{q[1], 5 + q[2], -0.5, q[1] + 1, 5 + q[2] + q[3], 0.5}}}
        end
        SEK[7] = el
        -- SURPRIZ
        a, b = iki(2, {{0.4, 0.1, -1.4, 1.7, 0.6, 0.1}, {1.7, 0.1, -2.2, 3.7, 0.6, 0.1}}, {1, 0, 0}, "ic")
        c, d = iki(4, {{0.4, 0.1, 0.3, 1.6, 0.6, 1.6}, {1.6, 0.1, 0.3, 2.8, 0.6, 2.4}}, {1, 0, 1.5}, "ic")
        SEK[8] = {ozel = "kel", {o = {0, 0, 0}, b = {{-0.4, 0, -1.6, 0.4, 0.8, 1.9}}}, {k = 1, o = {0, 0, -1}, e = "arka", b = {{-0.4, 0, -2.4, 0.4, 0.8, -1.6}, {0.1, 0.8, -2.4, 0.4, 1.6, -2.1, ek = true}, {-0.4, 0.8, -2.4, -0.1, 1.6, -2.1, ek = true}}}, a, b, c, d}
    end
    local function sekilPlan(C2, tv, T)
        local vol, hc, top = 0, {}, nil
        for _, u in ipairs(T) do for _, q in ipairs(u.b) do vol = vol + (q[4] - q[1]) * (q[5] - q[2]) * (q[6] - q[3]) end end
        local big, bv = nil, 0; for _, c in ipairs(C2) do local v = c.p[1].v * #c.p; if c.p[1].reg and v > bv then big, bv = c, v end end
        if not big then return nil end
        for _, y in ipairs(big.yn) do hc[#hc + 1] = V(y[1], y[2], y[3]) end
        local e0 = big.p[1].d
        for _, g in ipairs({e0[1], 2, 1, 0.5}) do if e0[3] - e0[1] > 0.02 or g ~= e0[1] and #C2 > 1 then if tv / g ^ 3 < 60000 then hc[#hc + 1] = V(g, g, g) end end end
        local iyi, enaz, t0 = nil, nil, os.clock()
        local function sx(v, p) local a = math.abs(v); a = p == 0 and math.floor(a + 0.5) or math.floor(a) + 0.5; return v < 0 and -a or a end
        local function r1(v) return math.floor(v + 0.5) end
        local function olc(h, u, px, sy, sz)   -- hucre kutulari; olmuyorsa nil
            local R, n, sap, say = {}, 0, 0, 0
            for ui, uz in ipairs(T) do
                local l = {}
                for _, q in ipairs(uz.b) do if not (q.kulak and Y.sapka > 0 and not T.ozel) then
                    local c = {sx(q[1] * u / h.X, px), r1(q[2] * u * sy / h.Y), r1(q[3] * u * sz / h.Z), sx(q[4] * u / h.X, px), r1(q[5] * u * sy / h.Y), r1(q[6] * u * sz / h.Z)}
                    local ok = c[4] > c[1] and c[5] > c[2] and c[6] > c[3]
                    if ok and #l > 0 then   -- onceki kutulardan birine yuzuyle degmeli
                        ok = false
                        for _, p in ipairs(l) do
                            local o = {}; for i = 1, 3 do o[i] = math.min(c[i + 3], p[i + 3]) - math.max(c[i], p[i]) end
                            local art, sif = 0, 0; for i = 1, 3 do if o[i] > 0 then art = art + 1 elseif o[i] == 0 then sif = sif + 1 end end
                            if art == 2 and sif == 1 then ok = true end
                        end
                    end
                    if ok then
                        l[#l + 1] = c; n = n + (c[4] - c[1]) * (c[5] - c[2]) * (c[6] - c[3])
                        for i = 1, 3 do local w = (q[i + 3] - q[i]) * u; sap = sap + math.min(1.5, math.abs((c[i + 3] - c[i]) * (i == 1 and h.X or i == 2 and h.Y or h.Z) - w) / w); say = say + 1 end
                    elseif not q.ek then return nil
                    else sap = sap + 0.5; say = say + 3 end
                end end
                R[ui] = l
            end
            return R, n, sap / say
        end
        for hi, h in ipairs(hc) do
            for _, c in ipairs(C2) do c.n = #c.p end
            local T2, n = tipler(C2, h); local hv = h.X * h.Y * h.Z
            if n * hv >= tv * 0.3 and #T2 > 0 then
                local ad, u0 = {}, (n * hv / vol) ^ (1 / 3)
                for i = 0, 60 do nefes(4000); for px = 0, 1 do for sy = 0.88, 1.13, 0.12 do for sz = 0.88, 1.13, 0.12 do   -- boy ve derinlik biraz esner: daha cok blok kullanilir
                    local u = u0 * (1.5 - i * 0.018); local R, k, sap = olc(h, u, px, sy, sz)
                    if R then
                        local K = R[2][1]; local sp = not T.ozel and Y.sapka > 0 and hacim(sapkaKutu(Y.sapka, K[4] - K[1], K[6] - K[3])) or 0
                        if k + sp <= n then ad[#ad + 1] = {R = R, k = k + sp, u = u, sap = sap, pu = (k + sp) / n - sap * 0.8} elseif hi <= #big.yn and (not enaz or k < enaz) then enaz = k end
                    end
                end end end end
                if #ad == 0 and hi <= #big.yn then for i = 1, 60 do for px = 0, 1 do local R, k = olc(h, u0 * (1.5 + i * 0.05), px, 1, 1); if R and (not enaz or k < enaz) then enaz = k end end end end   -- kac blok gerekirdi
                table.sort(ad, function(a, b) return a.pu > b.pu end)
                for i = 1, math.min(#ad, #C2 > 1 and 8 or 2) do
                    local o = ad[i]; local pu0 = o.pu * n * hv / tv
                    if iyi and iyi.pu >= pu0 or iyi and os.clock() - t0 > 6 then break end
                    for _, c in ipairs(C2) do c.n = #c.p end
                    local uz, bos = {}, 0
                    for ui, d in ipairs(T) do
                        local of = V(d.o[1], d.o[2], d.o[3]) * BOS; local R = {k = d.k, e = d.e, it = {}}
                        for bi, c in ipairs(o.R[ui]) do
                            local nx, ny, nz = c[4] - c[1], c[5] - c[2], c[6] - c[3]
                            local it, bs = kutuDol(T2, nx, ny, nz, h); bos = bos + bs
                            for _, e in ipairs(it) do e.x = e.x + (c[1] + nx / 2) * h.X + of.X; e.yy = e.yy + c[2] * h.Y + of.Y; e.z = e.z + (c[3] + nz / 2) * h.Z + of.Z; R.it[#R.it + 1] = e end
                            if bi == 1 then R.a = V(c[1] * h.X, c[2] * h.Y, c[3] * h.Z) + of; R.b = V(c[4] * h.X, c[5] * h.Y, c[6] * h.Z) + of; R.c = c; R.of = of end
                        end
                        uz[ui] = R
                    end
                    local ok = true; for _, R in ipairs(uz) do if #R.it == 0 then ok = false end end
                    local pu = pu0 - 2 * bos / o.k
                    if ok and (not iyi or pu > iyi.pu) then
                        local K, ay = uz[2], 0
                        if Y.sapka > 0 and not T.ozel then
                            local l = kutular(T2, C2, sapkaKutu(Y.sapka, K.c[4] - K.c[1], K.c[6] - K.c[3]), h, K.a.X, K.b.Y, K.a.Z)
                            for _, e in ipairs(l or {}) do e.yz = true; K.it[#K.it + 1] = e; ay = ay + 1 end; K.sap = l and true
                        end
                        local hw, hh = K.c[4] - K.c[1], K.c[5] - K.c[2]   -- goz (kopek ve dinozorda agiz yerine burun var)
                        local yk = T.ozel and {} or yuzKutu(Y.yuz, hw, hh); if T[7] then for i2 = #yk, 3, -1 do table.remove(yk, i2) end; local bu = o.R[2][2]; for _, q in ipairs(yk) do q[2] = math.min(hh - q[4], math.max(q[2], bu and bu[5] - K.c[2] or 0)) end end
                        for i2, q in ipairs(yk) do yk[i2] = {q[1], q[2], 0, q[3], q[4], 1} end
                        if #yk > 0 then local l = kutular(T2, C2, yk, h, K.a.X, K.a.Y, K.a.Z - h.Z); for _, e in ipairs(l or {}) do e.yz = true; K.it[#K.it + 1] = e; ay = ay + 1 end end
                        iyi = {uz = uz, pu = pu, u = o.u, bos = bos, ay = ay}
                    end
                end
            end
        end
        if iyi and iyi.pu < 0.35 then iyi = nil end
        if #C2 > 3 or enaz and big.p[1].v * #big.p < tv * 0.5 then enaz = nil end
        return iyi, enaz
    end
    -- ===== HALKA / KARE: katlar ayri doner. Bloklar uc uca, halka tam kapanir; blogun boyu degismez =====
    local function halkaPlan(C2, kare, sinir)
        local hs, S = 0, 0
        local l = {}; for _, c in ipairs(C2) do if c.p[1].reg and #c.p >= (kare and 4 or 5) then l[#l + 1] = c end end
        if #l == 0 then return nil end
        table.sort(l, function(a, b) return a.p[1].v * #a.p > b.p[1].v * #b.p end)
        for _, c in ipairs(l) do local d = c.p[1].d; S = S + d[3] * d[2] * #c.p end   -- duvar alani
        local Rt = math.clamp(math.sqrt(S / math.pi), 6, math.max(6, sinir))
        local sat, tum = {}, 0   -- satir: ayni boy bloklardan tek halka
        for _, c in ipairs(l) do
            local d, n = c.p[1].d, #c.p
            local en = math.max(kare and 4 or 5, math.floor((kare and 8 or 2 * math.pi) * Rt / d[3] + 0.5))
            local r = math.max(1, math.floor(n / en + 0.25))
            if math.floor(n / r) * d[3] / (kare and 8 or 2 * math.pi) > sinir then r = math.ceil(n * d[3] / ((kare and 8 or 2 * math.pi) * sinir)) end
            local m = math.floor(n / r); if kare then m = m - m % 4 end
            if m >= (kare and 4 or 5) then
                local art = n - m * r
                for i = 1, r do local k = m; if not kare and art > 0 then k = k + 1; art = art - 1 end
                    local R
                    if kare then R = m / 4 * d[3] / 2 else R = d[3] / 2 / math.tan(math.pi / k) end
                    if R >= 2.5 + d[1] / 2 or #sat == 0 then sat[#sat + 1] = {c = c, n = k, R = R, d = d}; tum = tum + k end
                end
            end
        end
        if #sat == 0 then return nil end
        local kn = math.clamp(Y.hkat > 0 and Y.hkat or math.ceil(#sat / 2), 1, math.min(5, #sat))
        local it, y, kat3, once2 = {}, 0, 0, nil
        local lim = {}
        for _, c in ipairs(l) do c.n = #c.p end
        for i, s in ipairs(sat) do
            local k = math.floor((i - 1) * kn / #sat) + 1
            local yeni = k ~= kat3
            if not yeni and once2 and (once2.c ~= s.c or once2.n ~= s.n) then yeni = true; k = kat3 + 1 end   -- boyu farkli halkalar birbirine tutunmaz: ayri kat
            if yeni then if #lim >= 5 then break end kat3 = #lim + 1; if i > 1 then y = y + BOS + 0.8 end lim[kat3] = {y0 = y} else y = y - D end
            local d = s.d; local yn = {d[3], d[2], d[1], {3, 2, 1}}
            for q = 1, s.n do
                local p = cek(s.c); local rot, x, z
                if kare then
                    local m, A2 = s.n / 4, s.n / 4 * d[3] - D * 2
                    local kn2 = math.floor((q - 1) / m); local j = (q - 1) % m
                    local a = -(A2 + d[1]) / 2 + d[3] / 2 + (m > 1 and j * (A2 - d[3]) / (m - 1) or 0)
                    rot = CFrame.Angles(0, kn2 * math.pi / 2, 0); local v = rot * V(a, 0, -A2 / 2); x, z = v.X, v.Z
                else
                    rot = CFrame.Angles(0, (q - 1) * 2 * math.pi / s.n, 0); local v = rot * V(0, 0, -s.R); x, z = v.X, v.Z
                end
                it[#it + 1] = {p = p, s = V(yn[1], yn[2], yn[3]), rot = rot, k = kat3 > 1 and kat3 - 1 or nil, yer = "kat" .. kat3, x = x, y = y + d[2] / 2, z = z, cf = CFrame.new(x, y + d[2] / 2, z) * rot * cevir(p, yn) * CFrame.new(p.o * -1)}
            end
            y = y + d[2]; lim[kat3].y1 = y; lim[kat3].R = math.max(lim[kat3].R or 0, s.R + d[1] / 2); once2 = s
        end
        local R = 0; for _, q in ipairs(lim) do R = math.max(R, q.R * (kare and 1.42 or 1)) end
        local har = {}; for k = 1, #lim - 1 do har[k] = {p = {0, 0, 0}, a = {0, 1, 0}, g = 0, s = 0} end
        return {it = it, har = har, bh = 0, a = V(-R, 0, -R), b = V(R, y, R), box = V(2 * R, y, 2 * R), kat = lim, R = R, n = #it}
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
        if Y.sekil == 5 or Y.sekil == 6 then   -- halka / kare
            local c = A.v2Ctx(); local sn = c and math.min(c.zone.Size.X, c.zone.Size.Z) / 2 - 8 or 40
            local H = halkaPlan(C2, Y.sekil == 6, Y.sekil == 6 and sn / 1.42 or sn)
            if not H then return nil, L("Ayn\u{0131} boydan en az 8 blok koy", "Put at least 8 blocks of the same size", "Pon al menos 8 bloques iguales"), bilgi end
            H.art = #P - #H.it; H.buyuk = buyuk; H.puan = 1; H.u = H.R; H.ay = 0; H.bos = 0; H.bilgi = bilgi; H.sv = #H.kat; H.sekil = Y.sekil
            return H
        end
        if Y.kat > 0 and Y.sekil == 1 then
            if not bir then return nil, L("Bu blok boyunda tam oran yok, OTOMAT\u{0130}K se\u{00E7}", "No perfect size for this block, use AUTO", "No hay tama\u{00F1}o exacto, usa AUTO"), bilgi end
            local ger = bir * Y.kat ^ 3
            if tv < ger * bs.p[1].v * 0.999 then return nil, L("Tam oran i\u{00E7}in " .. math.ceil(ger - tv / bs.p[1].v) .. " blok daha koy", math.ceil(ger - tv / bs.p[1].v) .. " more blocks needed", "Faltan " .. math.ceil(ger - tv / bs.p[1].v) .. " bloques"), bilgi end
        end
        local S, enaz
        if Y.sekil > 1 then
            S, enaz = sekilPlan(C2, tv, SEK[Y.sekil])
            if not S then return nil, enaz and L("Bu \u{015F}ekil i\u{00E7}in en az " .. enaz .. " blok koy", "This shape needs at least " .. enaz .. " blocks", "Esta forma necesita " .. enaz .. " bloques") or L("Bu \u{015F}ekil i\u{00E7}in ayn\u{0131} boydan daha \u{00E7}ok blok koy", "This shape needs more same-size blocks", "Faltan bloques del mismo tama\u{00F1}o"), bilgi end
        else S = vokselPlan(P, C2, tv, Y.kat > 0 and Y.kat or nil) end
        if Y.sekil == 1 and Y.kat > 0 and not S then return nil, L("Bu bloklar tam oturmuyor, OTOMAT\u{0130}K se\u{00E7}", "These blocks do not fit exactly, use AUTO", "Estos bloques no encajan, usa AUTO"), bilgi end
        if Y.sekil == 1 and Y.kat == 0 and (not S or S.pu < 0.8) then   -- cok karisik boylar ya da az blok: sira sira dizerek de dene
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
        if not S then return nil, L("Bu bloklardan robot \u{00E7}\u{0131}kmad\u{0131}", "These blocks cannot make a robot", "Con estos bloques no sale un robot"), bilgi end
        local G, it = S.G, {}
        if S.uz then G = {}; for i, R in ipairs(S.uz) do G[i == 2 and "kafa" or i] = R end end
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
        local function son(har, bh)   -- olculer + her uzvun ortasi
            local a, b, lim = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9), {}
            for _, e in ipairs(it) do
                local q = V(e.x, e.y, e.z); local u, w = q - e.s * 0.5, q + e.s * 0.5
                a = V(math.min(a.X, u.X), math.min(a.Y, u.Y), math.min(a.Z, u.Z)); b = V(math.max(b.X, w.X), math.max(b.Y, w.Y), math.max(b.Z, w.Z))
                local z = lim[e.k or 0]; if not z then lim[e.k or 0] = {a = u, b = w} else z.a = V(math.min(z.a.X, u.X), math.min(z.a.Y, u.Y), math.min(z.a.Z, u.Z)); z.b = V(math.max(z.b.X, w.X), math.max(z.b.Y, w.Y), math.max(z.b.Z, w.Z)) end
            end
            local sv = 0; for _, z in pairs(lim) do z.c = (z.a + z.b) * 0.5; z.s = z.b - z.a; sv = sv + 1 end
            return {it = it, har = har, bh = bh, a = a, b = b, box = b - a, art = #P - #it, buyuk = buyuk, n = #it, puan = S.pu, u = S.u, ay = S.ay, bos = S.bos, bilgi = bilgi, lim = lim, sv = sv, dort = S.uz and SEK[Y.sekil].dort, ozel = S.uz and SEK[Y.sekil].ozel, sekil = Y.sekil, sap = G.kafa.sap}
        end
        if S.uz then
            local har, bh = {}, 0
            for _, R in ipairs(S.uz) do
                for _, e in ipairs(R.it) do it[#it + 1] = {p = e.p, yz = e.yz, s = V(e.y[1], e.y[2], e.y[3]), k = R.k, yer = R.k == 1 and "kafa" or R.k == 10 and "kuyruk" or R.k and (R.k < 4 and "kol" or "bacak") or "govde", x = e.x, y = e.yy, z = e.z, cf = CFrame.new(e.x, e.yy, e.z) * cevir(e.p, e.y) * CFrame.new(e.p.o * -1)} end
                if R.k then
                    local c = (R.a + R.b) * 0.5
                    local p = R.e == "ic" and V(c.X > 0 and R.a.X or R.b.X, c.Y, c.Z) or R.e == "ust" and V(c.X, R.b.Y, c.Z) or R.e == "alt" and V(c.X, R.a.Y, c.Z) or R.e == "arka" and V(c.X, c.Y, R.b.Z) or V(c.X, c.Y, R.a.Z)
                    har[R.k] = {p = {p.X, p.Y, p.Z}, a = R.k > 1 and R.k < 6 and {1, 0, 0} or {0, 1, 0}, g = R.k == 1 and 14 or R.k == 10 and 22 or 26, s = R.k == 1 and 0.5 or 1.3, f = R.k > 1 and R.k < 6 and ((R.k == 2 or R.k == 5) and 0 or 0.5) or nil}
                    if SEK[Y.sekil].ozel then har[R.k] = {p = {p.X, p.Y, p.Z}, a = R.e == "ic" and {0, 0, 1} or {1, 0, 0}, g = R.e == "ic" and 40 or 8, s = R.e == "ic" and 2.2 or 0.6, f = R.e == "ic" and (R.k % 2 == 0 and 0 or 0.5) or nil}
                    elseif R.k == 4 then bh = R.b.Y end
                end
            end
            return son(har, bh)
        end
        local function koy(R, x, y0, k)   -- uzvu yerine koy: alt orta (x, y0)
            for _, e in ipairs(R.it) do
                local s = V(e.y[1], e.y[2], e.y[3])
                it[#it + 1] = {p = e.p, yz = e.yz, s = s, k = k and e.alt and k + 4 or k or R.bel and not e.alt and 11 or nil, yer = k == 1 and "kafa" or k and (k < 4 and "kol" or "bacak") or "govde", x = x + e.x, y = y0 + e.yy, z = e.z, cf = CFrame.new(x + e.x, y0 + e.yy, e.z) * cevir(e.p, e.y) * CFrame.new(e.p.o * -1)}
            end
        end
        local gv, bR, bL, kR, kL, kf = G.govde, G.bacakR, G.bacakL, G.kolR, G.kolL, G.kafa
        -- DIRSEK ve DIZ: hicbir blogu bolmeyen bir kat arasi varsa uzuv oradan ikiye ayrilir (arada BOS bosluk). Yoksa tek parca kalir
        local function kesY(R, bel)
            local en, ef, eo; local z0, z1 = 1e9, -1e9
            for _, e in ipairs(R.it) do z0 = math.min(z0, e.z - e.y[3] / 2); z1 = math.max(z1, e.z + e.y[3] / 2) end
            if not bel and z1 - z0 > R.h * 0.75 then return end   -- cok uzun ayakta diz bukulunce parmak yere girer: tek parca kalsin
            for _, e in ipairs(R.it) do local c = e.yy - e.y[2] / 2
                if c > R.h * 0.28 and c < R.h * 0.72 then
                    local ok, ov = true, 0; for _, o in ipairs(R.it) do if o.yy < c then local t = o.yy + o.y[2] / 2 - c; if t > 0.06 then ok = false break end ov = math.max(ov, t) end if o.yy >= c and o.yy - o.y[2] / 2 < c - 0.06 then ok = false break end end
                    local f = math.abs(c - R.h * (bel and 0.42 or 0.5)); if ok and (not ef or f < ef) then en, ef, eo = c, f, ov end
                end end
            return en, eo
        end
        local sv0 = GENV.MRLUK_CARN and select(2, GENV.MRLUK_CARN("Servo"))
        for _, q in ipairs((not sv0 or sv0 >= 12) and {{bR, bL}, {kR, kL}} or {}) do
            local a, ao = kesY(q[1]); local b, bo = kesY(q[2])
            if a and b then for i, R in ipairs(q) do if not R.kes then local c = i == 1 and a or b; local ek = BOS + math.max(ao, bo) + 0.02; R.kes = c + ek / 2; R.h = R.h + ek
                for _, e in ipairs(R.it) do if e.yy < c then e.alt = true else e.yy = e.yy + ek end end end end end
        end
        if not sv0 or sv0 >= 14 then   -- BEL: ust govde (kafa ve kollar onunla) alt govdenin ustunde doner
            local c, ov = kesY(gv, true)
            if c then local ek = BOS + ov + 0.02; gv.bel = c + ek / 2; gv.h = gv.h + ek; for _, e in ipairs(gv.it) do if e.yy < c then e.alt = true else e.yy = e.yy + ek end end end
        end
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
        local function om(R) return kt - math.min(R.h * 0.25, R.w / 2) end   -- omuz ekleminin yeri
        local har = {
            {p = {0, top + BOS, 0}, a = {0, 1, 0}, g = 16, s = 0.5},
            {p = {kx, om(kR), 0}, a = {1, 0, 0}, g = 30, s = 1.3, f = 0}, {p = {-ky2, om(kL), 0}, a = {1, 0, 0}, g = 30, s = 1.3, f = 0.5},
            {p = {xR, bh, 0}, a = {1, 0, 0}, g = 26, s = 1.3, f = 0.5}, {p = {-xL, bh, 0}, a = {1, 0, 0}, g = 26, s = 1.3, f = 0}}
        for k, q in pairs({[2] = {kR, kx, kt - kR.h}, [3] = {kL, -ky2, kt - kL.h}, [4] = {bR, xR, 0}, [5] = {bL, -xL, 0}}) do   -- 6 / 7: on kol, 8 / 9: alt bacak
            if q[1].kes then local v = {q[2], q[3] + q[1].kes, 0}; har[k + 4] = {p = v, d = v, a = {1, 0, 0}, g = 0, s = 1.3} end end
        if gv.bel then har[11] = {p = {0, g0 + gv.bel, 0}, a = {0, 1, 0}, g = 0, s = 1.3} end
        local P2 = son(har, bh); P2.bel = har[11] and true or nil
        return P2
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
    local function uygun(m) return m.Name ~= "Servo" and m:FindFirstChild("PPart") and not (GENV.MRLUK_SURM and GENV.MRLUK_SURM[m]) end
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
        for _, m in ipairs(r:GetChildren()) do if uygun(m) and not m:GetAttribute("MRLUKYapi") and not m:GetAttribute("MRLUKYazi") then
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
        if P.box.X > c.zone.Size.X - 6 or P.box.Z > c.zone.Size.Z - 6 then return nil, L("Robot arsaya s\u{0131}\u{011F}m\u{0131}yor", "Robot does not fit the plot", "El robot no cabe en el terreno") end
        local l = K.yazi.yer({box = P.box}, c.zone)
        return c.zone.CFrame * CFrame.new(l.Position - V((P.a.X + P.b.X) / 2, P.a.Y, (P.a.Z + P.b.Z) / 2)), nil, c.zone
    end
    Y.on = function(kapa)
        if PV and kapa then onKapat() draw() return end
        onKapat(); secMod(false)
        local P, w = yap(temizle()); if not P then notify(w) return end
        local B, w2 = yerBul(P); if not B then notify(w2) return end
        PV = Instance.new("Folder"); PV.Name = "MRLUK_RobotOn"; PV.Parent = WS:FindFirstChild("MRLUK_Ghosts") or WS
        local gl = P.it
        if P.kat and #gl > 1500 then gl = {}; local a = math.ceil(#P.it / 1500); for i = 1, #P.it, a do gl[#gl + 1] = P.it[i] end
        elseif #gl > 1500 then   -- cok blok: her uzuv tek kutu
            local m = {}
            for _, e in ipairs(P.it) do local k = e.k or 0; local a, b = V(e.x, e.y, e.z) - e.s * 0.5, V(e.x, e.y, e.z) + e.s * 0.5; local q = m[k]; if not q then m[k] = {a = a, b = b, p = e.p} else q.a = V(math.min(q.a.X, a.X), math.min(q.a.Y, a.Y), math.min(q.a.Z, a.Z)); q.b = V(math.max(q.b.X, b.X), math.max(q.b.Y, b.Y), math.max(q.b.Z, b.Z)) end end
            gl = {}; for _, q in pairs(m) do local c = (q.a + q.b) * 0.5; gl[#gl + 1] = {s = q.b - q.a, x = c.X, y = c.Y, z = c.Z, p = q.p} end
        end
        for _, e in ipairs(gl) do
            local g = Instance.new("Part"); g.Anchored = true; g.CanCollide = false; g.CanQuery = false; g.CanTouch = false; g.CastShadow = false
            g.Size = e.s; g.CFrame = B * CFrame.new(e.x, e.y, e.z) * (e.rot or CFrame.new()); g.Color = e.p.m.PPart.Color; g.Transparency = 0.3; g.Parent = PV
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
    -- ===== HAREKETLER: t (sn), P (sekil) -> uzuv donusleri {[1..5]}, govde, yer degisimi. son: kac sn surer (yok = tekrar basana kadar)
    local A3, sin, cos, pi = CFrame.Angles, math.sin, math.cos, math.pi
    local function yum(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
    local JS = {
        salla = {son = 3, f = function(t, P) if P.dort then return {[2] = A3(1.7 + sin(t * 11) * 0.35, 0, 0), [1] = A3(0, 0, 0.2)} end return {[2] = A3(0, 0, 2.55 + sin(t * 10) * 0.4), [1] = A3(0, 0, sin(t * 5) * 0.1)} end},
        selam = {son = 2.4, tam = true, f = function(t, P)
            local e = yum(t / 0.6) * yum((2.4 - t) / 0.6); local W = A3(-0.75 * e, 0, 0)
            if P.dort then return {[2] = A3(1.2 * e, 0, 0), [3] = A3(1.2 * e, 0, 0), [4] = A3(0.35 * e, 0, 0), [5] = A3(0.35 * e, 0, 0), [1] = A3(0.3 * e, 0, 0)}, A3(-0.35 * e, 0, 0), V(0, math.sin(0.35 * e) * P.har[4].p[3], 0) end
            return {[2] = A3(1.2 * e, 0, 0), [4] = W:Inverse(), [5] = W:Inverse()}, W
        end},
        otur = {kendi = true, f = function(t, P, w)   -- w: ne kadar oturdu (ayaklar yere batmadan iner)
            if P.dort then local th, a = 0.42 * w, 1.05 * w; return {[2] = A3(-th, 0, 0), [3] = A3(-th, 0, 0), [4] = A3(a - th, 0, 0), [5] = A3(a - th, 0, 0), [1] = A3(-0.3 * w, 0, 0)}, A3(th, 0, 0), V(0, sin(th) * P.har[4].p[3] - P.bh * (1 - cos(a)) + sin(a) * P.lim[4].s.Z / 2, 0) end
            local a = 1.5 * w; return {[4] = A3(a, 0, 0), [5] = A3(a, 0, 0), [2] = A3(0.5 * w, 0, 0), [3] = A3(0.5 * w, 0, 0)}, nil, V(0, -P.bh * (1 - cos(a)) + sin(a) * P.lim[4].s.Z / 2, 0)
        end},
        takla = {son = 1.25, tam = true, f = function(t, P) local x = t / 1.25; local e = yum(x); return {[2] = A3(1.8 * sin(pi * x), 0, 0), [3] = A3(1.8 * sin(pi * x), 0, 0), [4] = A3(1.2 * sin(pi * x), 0, 0), [5] = A3(1.2 * sin(pi * x), 0, 0)}, A3(2 * pi * e, 0, 0), V(0, sin(pi * x) * (math.max(P.box.Y, P.box.Z) * 0.55 + 2), 0) end},
        dans1 = {f = function(t, P)
            local a = sin(t * 6.5); local y = math.abs(cos(t * 6.5)) * P.box.Y * 0.05
            if P.dort then return {[2] = A3(0.5 * a, 0, 0), [3] = A3(-0.5 * a, 0, 0), [4] = A3(-0.5 * a, 0, 0), [5] = A3(0.5 * a, 0, 0), [1] = A3(0.25 * a, 0, 0.3 * a)}, A3(0, 0.25 * a, 0), V(0, y, 0) end
            return {[2] = A3(1.5 + 1.2 * a, 0, 0.3), [3] = A3(1.5 - 1.2 * a, 0, -0.3), [4] = A3(0.35 * a, 0, 0.12), [5] = A3(-0.35 * a, 0, -0.12), [1] = A3(0.15 * cos(t * 13), 0.3 * a, 0)}, A3(0, 0.35 * a, 0.08 * a), V(0, y, 0)
        end},
        dans2 = {f = function(t, P)   -- donerek
            local a = sin(t * 9); if P.dort then return {[2] = A3(0.3 * a, 0, 0), [3] = A3(-0.3 * a, 0, 0), [4] = A3(-0.3 * a, 0, 0), [5] = A3(0.3 * a, 0, 0)}, nil, nil, t * 5 end
            return {[2] = A3(0, 0, 1.55 + 0.25 * a), [3] = A3(0, 0, -1.55 + 0.25 * a), [4] = A3(0, 0, 0.15), [5] = A3(0, 0, -0.15)}, nil, V(0, math.abs(a) * P.box.Y * 0.04, 0), t * 5   -- son deger: donme acisi
        end},
        zipla = {son = 2.1, tam = true, f = function(t, P) local x = (t % 0.7) / 0.7; local e = 4 * x * (1 - x); return {[2] = A3(2.6 * e, 0, 0.2), [3] = A3(2.6 * e, 0, -0.2), [4] = A3(0.4 * e, 0, 0), [5] = A3(-0.4 * e, 0, 0)}, nil, V(0, e * P.box.Y * 0.6, 0) end},
        alkis = {son = 3, f = function(t, P) local a = 0.12 + 0.35 * (0.5 + 0.5 * sin(t * 14)); if P.dort then return {[2] = A3(1.5, 0, a), [3] = A3(1.5, 0, -a), [4] = A3(-0.5, 0, 0), [5] = A3(-0.5, 0, 0)}, A3(0.5, 0, 0), V(0, sin(0.5) * P.har[4].p[3], 0) end return {[2] = A3(1.45, a - 0.45, 0), [3] = A3(1.45, 0.45 - a, 0), [1] = A3(0.1 * sin(t * 7), 0, 0)} end}}
    -- yer: ayak / el / sirt neresi en alttaysa yere basar (kendisi hesaplanir). sah: dort ayakli sekil once saha kalkar. Hepsi sadece gorunus
    local function vur(x) return x <= 0 and 0 or x >= 1 and 0 or yum(x / 0.28) * yum((1 - x) / 0.42) end
    local function kl(a) return A3(a, 0, 0) end
    local function yumr(p, g, sag)   -- sag / sol yumruk pozu. p: vurus, g: gerilme
        local i = sag and 1 or -1; local v, k = A3(1.15 - 1.75 * g + 0.55 * p, 0, i * -0.25 * (1 - p)), A3(1.15, 0, i * 0.25)   -- iki kol gardda baslar
        return {[sag and 2 or 3] = v, [sag and 3 or 2] = k, [sag and 5 or 4] = kl(0.4 * p), [sag and 4 or 5] = kl(-0.4 * p)}, A3(-0.12 * p, i * (-0.45 * g + 0.6 * p), 0)
    end
    local function H(ad, son, f, ek) local h = {son = son, f = f, yer = true, sah = true}; for k, v in pairs(ek or {}) do h[k] = v end JS[ad] = h end
    -- DOVUS
    H("yumruk", 1.1, function(t, P) local x = t / 1.1; local R, W = yumr(vur((x - 0.22) / 0.78), vur(x / 0.4), true); return R, W, V(0, 0, -P.bh * 0.3 * vur((x - 0.22) / 0.78)) end)
    H("ikili", 3.9, function(t) local n = math.floor(t / 0.65); local x = t / 0.65 - n; return yumr(vur((x - 0.3) / 0.7), vur(x / 0.6), n % 2 == 0) end)
    H("aparkat", 1.7, function(t, P) local x = t / 1.7; local g, p = vur(x / 0.45), vur((x - 0.3) / 0.7); return {[2] = kl(-0.8 * g + 2.7 * p), [3] = A3(0.8, 0, -0.2), [4] = kl(0.5 * g), [5] = kl(0.5 * g)}, A3(-0.35 * g + 0.15 * p, 0.5 * p - 0.3 * g, 0), V(0, P.box.Y * 0.16 * p, 0) end)
    H("tekme", 1.2, function(t) local x = t / 1.2; local g, p = vur(x / 0.4), vur((x - 0.2) / 0.8); local W = A3(0.35 * p - 0.15 * g, 0, 0); return {[4] = kl(-0.6 * g + 1.75 * p), [5] = W:Inverse(), [2] = A3(-0.5 * p, 0, 0.5 * p), [3] = A3(0.9 * p, 0, -0.5 * p)}, W end)
    H("dontekme", 1.5, function(t) local x = t / 1.5; local p = vur((x - 0.15) / 0.8); return {[4] = A3(0, 0, 1.5 * p), [2] = A3(1.1 * p, 0, -0.3 * p), [3] = A3(1.1 * p, 0, 0.3 * p)}, A3(0, 0, 0.25 * p), nil, 2 * pi * yum(x) end)
    H("uctekme", 1.5, function(t, P) local x = t / 1.5; local h, p = 4 * x * (1 - x), vur((x - 0.12) / 0.8); return {[4] = kl(1.6 * p), [5] = kl(-0.7 * p), [2] = A3(-0.8 * p, 0, 0.6 * p), [3] = A3(1.2 * p, 0, -0.4 * p)}, A3(0.3 * p, 0, 0), V(0, h * P.box.Y * 0.5, -sin(pi * x) * P.box.Y * 0.7) end)
    H("gard", nil, function(t, P) local a = sin(t * 7); return {[2] = A3(1.45 + 0.1 * a, 0, -0.25), [3] = A3(1.7 - 0.1 * a, 0, 0.25), [4] = kl(-0.25), [5] = kl(0.25)}, A3(-0.1, 0.35 + 0.08 * a, 0), V(0, math.abs(a) * P.box.Y * 0.03, 0) end)
    do   -- kombo: parcalar birbirine yumusak gecer
        local S3 = {{0.7, function(u) return yumr(vur((u - 0.3) / 0.7), vur(u / 0.6), false) end}, {0.7, function(u) return yumr(vur((u - 0.3) / 0.7), vur(u / 0.6), true) end}}
        for _, a in ipairs({"aparkat", "tekme", "dontekme"}) do local h = JS[a]; S3[#S3 + 1] = {h.son, function(u, P) return h.f(u * h.son, P, 1) end} end
        local top = 0; for _, q in ipairs(S3) do top = top + q[1] end
        H("kombo", top, function(t, P)
            local t0 = 0
            for i, q in ipairs(S3) do
                if t < t0 + q[1] or i == #S3 then
                    local R, W, o, dn = q[2](math.min(1, (t - t0) / q[1]), P); local e = i > 1 and yum((t - t0) / 0.25) or 1
                    if e < 1 then local R0, W0 = S3[i - 1][2](1, P); local R2 = {}; for k = 1, 5 do R2[k] = (R0[k] or ID):Lerp(R[k] or ID, e) end; R = R2; W = (W0 or ID):Lerp(W or ID, e) end
                    return R, W, o, dn
                end
                t0 = t0 + q[1]
            end
        end)
    end
    -- DANS
    H("robdans", nil, function(t)   -- kesik kesik robot dansi
        local K2 = {{1.55, 0, -1.55, 0.5}, {3.1, 0, 0, -0.5}, {0, 1.55, 1.55, 0.35}, {1.55, 1.55, 0, -0.35}}
        local n = math.floor(t / 0.75); local x = yum((t / 0.75 - n) / 0.45); local a, b = K2[(n - 1) % 4 + 1], K2[n % 4 + 1]; local function l(i) return a[i] + (b[i] - a[i]) * x end
        return {[1] = A3(0, -l(4), 0), [2] = A3(l(1), 0, l(2) * 0.6), [3] = A3(l(2), 0, l(3) * -0.6), [4] = kl(l(4) * 0.4), [5] = kl(l(4) * -0.4)}, A3(0, l(4), 0)
    end)
    H("floss", nil, function(t, P) local a = sin(t * 9); local o = 1.2 * cos(t * 4.5); return {[2] = A3(0.35 * o, 0, 0.75 * a + 0.15), [3] = A3(-0.35 * o, 0, 0.75 * a - 0.15), [4] = A3(0, 0, 0.15 * a), [5] = A3(0, 0, 0.15 * a)}, A3(0, 0, -0.16 * a), V(-a * P.bh * 0.12, 0, 0) end)
    H("dab", 2, function(t) local e = yum(t / 0.25) * yum((2 - t) / 0.35); return {[1] = A3(-0.5 * e, 0.4 * e, 0), [2] = A3(0.5 * e, 0, 2.2 * e), [3] = A3(2 * e, 0.7 * e, 0.5 * e), [4] = A3(0, 0, 0.2 * e), [5] = A3(0, 0, -0.2 * e)}, A3(-0.12 * e, 0.25 * e, 0.12 * e) end)
    H("breyk", nil, function(t, P, w) return {[4] = A3(0.3 * w, 0, 0.95 * w), [5] = A3(-0.3 * w, 0, -0.95 * w), [2] = A3(0, 0, 1.9 * w), [3] = A3(0, 0, -1.9 * w), [1] = ID}, A3(-pi * w, 0, 0), nil, t * 6 end, {wi = true, sah = false, bl = 1})
    H("dalga", nil, function(t) local a, b = sin(t * 5), sin(t * 5 - 1.6); return {[2] = A3(0, 0, 1.55 + 0.55 * a), [3] = A3(0, 0, -1.55 + 0.55 * b), [1] = A3(0, 0, 0.2 * sin(t * 5 - 0.8)), [4] = A3(0, 0, 0.08), [5] = A3(0, 0, -0.08)}, A3(0, 0, 0.1 * sin(t * 5 - 0.8)) end)
    H("halay", nil, function(t, P) local n = math.floor(t / 0.45); local p = vur(t / 0.45 - n); local s2 = n % 2 == 0; return {[2] = A3(0, 0, 1.6), [3] = A3(0, 0, -1.6), [4] = s2 and kl(1.1 * p) or ID, [5] = s2 and ID or kl(1.1 * p)}, A3(0.08 * p, 0, 0), V(sin(t * 1.7) * P.bh * 0.35, p * P.box.Y * 0.04, 0) end)
    -- SPOR
    H("sinav", nil, function(t, P, w) local a = 0.5 + 0.5 * sin(t * 4); if P.dort then return {[2] = kl((0.9 * a + 0.32 * a) * w), [3] = kl((0.9 * a + 0.32 * a) * w), [4] = kl(0.32 * a * w), [5] = kl(0.32 * a * w)}, kl(-0.32 * a * w) end return {[2] = kl((1.5 + 0.75 * a) * w), [3] = kl((1.5 + 0.75 * a) * w), [1] = kl(0.4 * w)}, kl(-(1.2 + 0.3 * a) * w) end, {wi = true, sah = false})
    H("mekik", nil, function(t, P, w) local a = 0.5 - 0.5 * cos(t * 3.4); local th = (1.5 - 1.05 * a) * w; return {[4] = kl(1.5 * w - th), [5] = kl(1.5 * w - th), [2] = kl(2.6 * w), [3] = kl(2.6 * w)}, kl(th) end, {wi = true, sah = false})
    H("kos", nil, function(t, P) local a = sin(t * 11); return {[2] = kl(-1.1 * a), [3] = kl(1.1 * a), [4] = kl(1.05 * a), [5] = kl(-1.05 * a)}, A3(-0.15, 0.1 * a, 0), V(0, math.abs(cos(t * 11)) * P.box.Y * 0.05, 0) end, {sah = false})
    H("comel", nil, function(t) local a = 0.5 - 0.5 * cos(t * 3.6); return {[2] = kl(1.55 * a), [3] = kl(1.55 * a), [4] = A3(1.15 * a, 0, 0.15 * a), [5] = A3(1.15 * a, 0, -0.15 * a)}, kl(-0.3 * a) end)
    H("acma", nil, function(t, P) local a = 0.5 - 0.5 * cos(t * 8); return {[2] = A3(0, 0, 2.75 * a), [3] = A3(0, 0, -2.75 * a), [4] = A3(0, 0, 0.5 * a), [5] = A3(0, 0, -0.5 * a)}, nil, V(0, sin(pi * a) * P.box.Y * 0.07, 0) end)
    H("amut", nil, function(t, P, w) local a = 0.25 * sin(t * 6); return {[2] = kl((pi + a) * w), [3] = kl((pi - a) * w), [4] = kl(-a * w), [5] = kl(a * w)}, kl(-pi * w) end, {wi = true, sah = false, bl = 1})
    H("esne", nil, function(t) local a = sin(t * 2); return {[2] = A3(0, 0, 2.9 + 0.2 * a), [3] = A3(0, 0, -2.9 + 0.2 * a), [4] = A3(0, 0, 0.2), [5] = A3(0, 0, -0.2)}, A3(0, 0, 0.45 * a) end)
    H("ileritakla", 1.25, function(t, P) local x = t / 1.25; local a = sin(pi * x); return {[2] = kl(1.8 * a), [3] = kl(1.8 * a), [4] = kl(1.2 * a), [5] = kl(1.2 * a)}, kl(-2 * pi * yum(x)), V(0, a * (math.max(P.box.Y, P.box.Z) * 0.55 + 2), 0) end, {yer = false, tam = true, sah = false})
    -- TEMEL ek
    H("uyu", nil, function(t, P, w) if P.dort then return {[2] = kl(1.5 * w), [3] = kl(1.5 * w), [4] = kl(-1.5 * w), [5] = kl(-1.5 * w), [1] = A3(-0.25 * w, 0, (0.12 + 0.05 * sin(t * 1.6)) * w)}, ID end return {[2] = A3(0, 0, 0.35 * w), [3] = A3(0, 0, -0.35 * w), [1] = kl(-0.12 * w)}, kl((1.52 + 0.03 * sin(t * 1.6)) * w) end, {wi = true, sah = false})
    H("kas", 3, function(t) local e = yum(t / 0.3) * yum((3 - t) / 0.4); local a = 0.12 * sin(t * 9); return {[2] = A3(0, 0, (2.3 + a) * e), [3] = A3(0, 0, -(2.3 + a) * e), [1] = A3(0.1 * e, 0.35 * sin(t * 2.1) * e, 0), [4] = A3(0, 0, 0.2 * e), [5] = A3(0, 0, -0.2 * e)}, A3(0.12 * e, 0, 0) end)
    -- ===== EL: her hareket parmak kivrimi verir {[1..5] = {kok, uc, yana}} (0 duz, 1 kapali) =====
    local function pr(a, b, c2, d, e) return {{a, a}, {b, b}, {c2, c2}, {d, d}, {e, e}} end
    JS.e_salla = {son = 3, f = function(t) return pr(0, 0, 0, 0, 0), A3(0, 0, 0.45 * sin(t * 7)) end}
    JS.e_yumruk = {f = function() return pr(1, 1, 1, 1, 1) end}
    JS.e_begen = {f = function(t) return pr(-0.15, 1, 1, 1, 1), A3(0, 0, 0.06 * sin(t * 4)), V(0, 0, 0) end}
    JS.e_baris = {f = function(t) return {{1, 1}, {0, 0, -0.16}, {0, 0, 0.16}, {1, 1}, {1, 1}}, A3(0, 0, 0.1 * sin(t * 3)) end}
    JS.e_isaret = {f = function(t, P) return pr(0.8, 0, 1, 1, 1), A3(-1.35, 0, 0), V(0, P.box.Y * 0.25, sin(t * 6) * -P.box.Y * 0.04) end}
    JS.e_rock = {f = function(t) return pr(0, 0, 1, 1, 0), A3(-0.12 - 0.22 * sin(t * 8), 0, 0.1 * sin(t * 4)) end}
    JS.e_say = {son = 6, f = function(t) local n = math.min(5, math.floor(t / 1.1) + 1); local z = yum((t - (n - 1) * 1.1) / 0.3); local r = pr(1, 1, 1, 1, 1); for i, k in ipairs({2, 3, 4, 5, 1}) do local a = i < n and 0 or i == n and 1 - z or 1; r[k] = {a, a} end return r end}
    JS.e_gel = {f = function(t) local a = 0.5 - 0.5 * cos(t * 6); return pr(0.2, 0.25 + 0.6 * a, 0.25 + 0.6 * a, 0.3 + 0.6 * a, 0.35 + 0.6 * a), A3(-0.35, 0, 0) end}
    -- ===== SURPRIZ SEKIL: {hz = cirpis hizi, g = genislik, sab = sabit aci} =====
    JS.k_suzul = {f = function(t) return {hz = 0, g = 0, sab = 0.12 + 0.05 * sin(t * 2)}, A3(0, 0, 0.35 * sin(t * 1.3)), V(sin(t * 1.3) * 5, sin(t * 2) * 1.5, 0) end}
    JS.k_hizli = {son = 3, f = function(t, P) return {hz = 30, g = 1.05}, A3(0.35, 0, 0), V(0, sin(pi * t / 3) * P.box.X * 0.35, 0) end}
    JS.k_tur = {son = 4.5, tam = true, f = function(t, P) local a = 2 * pi * yum(t / 4.5); local r = math.max(P.b.X, -P.a.X) + 4; return {hz = 16, g = 0.8}, A3(0, 0, -0.45 * sin(pi * t / 4.5)), V((cos(a) - 1) * r, sin(a * 2) * 1.5, -sin(a) * r), a end}
    JS.k_yuksel = {son = 4, f = function(t, P) return {hz = 18, g = 0.9}, A3(0.5 * sin(2 * pi * t / 4), 0, 0), V(0, sin(pi * t / 4) * (P.box.X + 18), 0) end}
    JS.k_varil = {son = 2.6, tam = true, f = function(t, P) return {hz = 5, g = 0.2}, A3(0, 0, 2 * pi * yum(t / 2.6)), V(0, sin(pi * t / 2.6) * (P.box.X * 0.5 + 3), 0) end}
    JS.k_kon = {kon = true, f = function(t) return {hz = 1.6, g = 0.12, sab = 1.25}, nil, nil end}
    JS.k_dans = {f = function(t, P) return {hz = 9, g = 0.45}, A3(0.2 * sin(t * 4), 0.4 * sin(t * 2), 0.25 * cos(t * 4)), V(sin(t * 2) * 4, P.box.X * 0.08 + (0.5 - 0.5 * cos(t * 8)) * 2, cos(t * 2) * 2) end}
    JS.k_selam = {son = 2.6, f = function(t) local e = yum(t / 0.6) * yum((2.6 - t) / 0.6); return {hz = 5, g = 0.35, sab = 0.35 * e}, A3(-0.6 * e, 0, 0) end}
    local ozMim = {}
    ozMim.el = function(S2, dt, P, jw, jR, st)   -- parmaklar: durunca hafif dalga, yururken kipir kipir, ziplayinca acilir
        local now = os.clock(); st.f = st.f or {}
        for k = 1, 5 do
            local a, b, c2 = 0.1 + 0.07 * sin(now * 1.8 - k * 0.7), 0.12 + 0.08 * sin(now * 1.8 - k * 0.7 - 0.5), 0
            if st.hiz > 2 then local v = math.min(1, st.hiz / 16); a = a + v * (0.22 + 0.22 * sin(now * 11 - k * 1.1)); b = a end
            if st.air > 1 then a, b, c2 = -0.05, 0, (k - 3) * 0.1 end
            if jw > 0 and jR[k] then local q = jR[k]; a = a + (q[1] - a) * jw; b = b + (q[2] - b) * jw; c2 = c2 + ((q[3] or 0) - c2) * jw end
            local f = st.f[k]; if not f then f = {a, b, c2}; st.f[k] = f end
            local e = math.min(1, 14 * dt); f[1] = f[1] + (a - f[1]) * e; f[2] = f[2] + (b - f[2]) * e; f[3] = f[3] + (c2 - f[3]) * e
            local w, u = S2.fl[k], S2.fl[k + 10]
            local R = k == 1 and A3(-1.15 * f[1], 0, 0.95 * f[1]) or A3(-1.5 * f[1], 0, f[3])
            local U = k == 1 and A3(0, 0, 0.9 * f[2]) or A3(-1.65 * f[2], 0, 0)
            local M = w and w.H * R * w.Hi or ID
            if w then w.M = M end; if u then u.M = M * u.H * U * u.Hi end
        end
    end
    ozMim.kel = function(S2, dt, P, jw, jR, st)
        local h, g, sab = st.hiz > 2 and 13 or 7, st.hiz > 2 and 0.8 or 0.6, 0.12
        if jw > 0 then h = h + (jR.hz - h) * jw; g = g + (jR.g - g) * jw; sab = sab + ((jR.sab or 0.12) - sab) * jw end
        h = math.min(h, 120 / math.max(0.05, g * P.box.X / 2))   -- buyuk kanat daha yavas cirpar (uc hizi sinirli)
        st.ph = (st.ph or 0) + h * dt
        for _, k in ipairs({2, 3, 4, 5}) do local w = S2.fl[k]; if w then local a = sab + g * sin(st.ph - (k > 3 and 0.5 or 0)); w.M = w.H * A3(0, 0, k % 2 == 0 and a or -a) * w.Hi end end
        local w = S2.fl[1]; if w then w.M = w.H * A3(0.12 * sin(os.clock() * 2.2), 0.25 * sin(os.clock() * 1.3), 0) * w.Hi end
    end
    -- ===== SURPRIZ HAREKET: robot butun bloklarina ayrilir, sonra kendini toplar =====
    Y.patla = function()
        local S = SR.S; if not (S and S.follow and not S.uc and not S.fixing) then return end
        local h = beden(); if not h then return end
        JZ = nil; Y.jad = nil; Y.orb = nil
        local o, n = V(0, 0, 0), 0; for _, p in ipairs(S.P) do o = o + p.pp.Position; n = n + 1 end; o = o * (1 / math.max(1, n))
        local yer, R0 = h.Position.Y - boyum(h) + 1, 0; for _, p in ipairs(S.P) do R0 = math.max(R0, (p.pp.Position - o).Magnitude) end
        local st, R = {}, math.clamp(R0 * 1.6 + 10, 16, 70)
        local U = {t = 0, st = {}, sure = 4.2, aci = 0, me = h.Position, bitti = function() Y.pat = nil; draw() end}
        U.f = function(q, w)
            local e = st[q]
            if not e then   -- bu parca nereye savrulur
                local d = w.Position - o; d = (d.Magnitude > 0.1 and d.Unit or V(0, 1, 0)) + V(math.random() - 0.5, math.random() * 0.9, math.random() - 0.5) * 0.9
                e = {d = d.Unit * R * (0.55 + 0.45 * math.random()), a = V(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 16, g = math.random() * 0.1}; st[q] = e
            end
            local t = U.t; local k
            if t < 0.06 then k = -0.05 * yum(t / 0.06)   -- once hafif buzulur
            elseif t < 0.22 then local x = (t - 0.06) / 0.16; k = -0.05 + 1.05 * (1 - (1 - x) ^ 3)
            else k = 1 - yum((t - 0.55 - e.g) / 0.33) end
            local dn = yum((t - 0.2) / 0.6) * 2 * pi   -- havadayken etrafta doner
            local p = A3(0, dn, 0) * (e.d * k); p = V(p.X, p.Y + 2.5 * sin(t * 14 + e.a.X) * math.max(0, k), p.Z)
            local y = math.max(w.Position.Y + p.Y, k > 0.02 and math.min(yer, w.Position.Y) or -1e9)
            return CFrame.new(w.Position.X + p.X, y, w.Position.Z + p.Z) * A3(e.a.X * k, e.a.Y * k, e.a.Z * k) * (w - w.Position)
        end
        S.uc = U; Y.pat = true; draw()
        log("ROBOT | surpriz hareket: " .. #S.gs .. " parca")
    end
    local function eklemli(P) return P.bel or P.har[6] and P.har[6].d or P.har[8] and P.har[8].d end   -- dirsegi ya da dizi olan insan robot
    local function dizli(P) return P.har[8] and P.har[8].d end
    -- ===== EKLEM: dirsek yalniz one (0 .. 2.4), diz yalniz geri (-2.4 .. 0) bukulur =====
    local function one(R) local v = R * V(0, -1, 0); return math.atan2(-v.Z, -v.Y) end   -- uzvun one acisi
    local function eklem(k, a) if k < 8 then return A3(math.clamp(a, 0, 2.4), 0, 0) end return A3(math.clamp(a, -2.4, 0), 0, 0) end
    -- ustundeki uzva gore dogal bukulme (hareketin kendi acisi yoksa)
    local function dogal(k, R)
        local a = one(R); if math.abs(a) > 2.2 then a = 0 end
        if k < 8 then return eklem(k, 0.12 + 0.35 * math.min(1.4, math.abs(a))) end
        return eklem(k, a > 0 and -0.75 * a * yum((1.7 - a) / 0.9) or 0.55 * a)
    end
    local DUZ = {amut = true, breyk = true, mekik = true, uyu = true, esne = true, dalga = true, halay = true, acma = true, sinav = true, otur = true, salla = true, kas = true}
    -- hazir harekete dirsek ve diz ekler. R: [1..5], donus: ayni tablo [6..9] dolu
    local function bukul(P, R, ad, x)   -- x: hareketin neresinde (0..1)
        for k = 6, 9 do if P.har[k] and not R[k] then
            local u = R[k - 4] or ID; local a
            if ad == "tekme" and k == 8 or ad == "uctekme" and k == 8 then local v = vur((x - 0.2) / 0.8); a = -1.5 * vur(x / 0.5) * (1 - v)   -- once topuk kalkar, vurusta bacak acilir
            elseif ad == "yumruk" or ad == "ikili" or ad == "kombo" or ad == "gard" or ad == "aparkat" then a = k < 8 and 1.5 * (1 - math.clamp((one(u) - 1.15) / 0.5, 0, 1)) + 0.1 or nil   -- gardda bukuk, vurusta acik
            elseif ad == "zipla" and k > 7 then a = -0.25 - 0.7 * sin(pi * ((x * 3) % 1))
            elseif (ad == "takla" or ad == "ileritakla") then a = (k < 8 and 1.3 or -1.7) * sin(pi * x)
            elseif ad == "alkis" and k < 8 then a = 0.55
            elseif ad == "kos" then a = k < 8 and 1.35 or -0.35 - 1.1 * math.clamp(0.5 - one(u) * 0.6, 0, 1)
            elseif ad == "robdans" and k < 8 then a = 1.2
            elseif ad == "kas" and k < 8 then a = 2 * yum(x / 0.1) * yum((1 - x) / 0.13)
            elseif DUZ[ad] then a = 0 end
            R[k] = a and eklem(k, a) or dogal(k, u)
        end end
        return R
    end
    -- BEL: govde donusunun bir kismi belden gelir. Ust govde ayni yere bakar, kalca daha az doner, bacagin yone gore durusu degismez
    local BELYOK = {takla = true, ileritakla = true, breyk = true, sinav = true, amut = true, uyu = true, otur = true, mekik = true}
    local BELGIT = {esne = true, dalga = true, floss = true, dab = true, dans1 = true, robdans = true, kas = true, halay = true}   -- bacak kalcayla gider
    local function belBol(P, R, W, ad, t)
        if not P.bel then return W end
        if ad == "mekik" and W then local c = 0.55 * math.max(0, one(R[4] or ID)); if c > 0 then for k = 4, 5 do R[k] = A3(-c, 0, 0) * (R[k] or ID) end; R[11] = A3(-c, 0, 0); return A3(c, 0, 0) * W end return W end
        if ad == "dans2" then R[11] = A3(0, 0.3 * sin(t * 9), 0.08 * sin(t * 4.5)) return W end
        if BELYOK[ad] or not W then return W end
        local y = yawOf(W.LookVector); local Tl = A3(0, -y, 0) * W   -- W = yaw * egim
        local W2 = A3(0, 0.35 * y, 0) * ID:Lerp(Tl, 0.4)
        R[11] = W2:Inverse() * W
        if not BELGIT[ad] then local d = ID:Lerp(Tl, 0.4):Inverse() * Tl; for k = 4, 5 do R[k] = d * (R[k] or ID) end end
        return W2
    end
    -- AGIRLIK: yayli takip (hizlaninca / durunca hafif savrulup oturur)
    local function yay(q, hedef, om, zt, dt)
        q.x = q.x or 0; q.v = q.v or 0
        local n = math.clamp(math.ceil(dt / 0.012), 1, 25); local h = math.min(dt, 0.3) / n
        for _ = 1, n do q.v = q.v + (om * om * (hedef - q.x) - 2 * zt * om * q.v) * h; q.x = q.x + q.v * h end
        return q.x
    end
    -- vx: yana, vz: one hiz (robotun yonunde). ag: durum. kk: buyukluk (buyuk robot agir)
    local function agirlik(ag, vx, vz, kk, dt)
        local function sz(ad, v, e) ag[ad] = (ag[ad] or v) + (v - (ag[ad] or v)) * math.min(1, dt / e) return ag[ad] end
        local fz, fx = sz("f1", vz, 0.07), sz("s1", vx, 0.07); local iz, ix = math.clamp((fz - sz("f2", fz, 0.28)) / 9, -1, 1), math.clamp((fx - sz("s2", fx, 0.28)) / 9, -1, 1)
        ag.on = yay(ag.a or (function() ag.a = {} return ag.a end)(), -0.17 * math.abs(iz), 9 / kk, 0.45, dt)
        ag.ya = yay(ag.b or (function() ag.b = {} return ag.b end)(), -0.12 * ix, 9 / kk, 0.45, dt)
        ag.ko = yay(ag.c or (function() ag.c = {} return ag.c end)(), -0.5 * iz, 7 / kk, 0.35, dt)
        ag.on = math.clamp(ag.on, -0.25, 0.12); ag.ya = math.clamp(ag.ya, -0.2, 0.2); ag.ko = math.clamp(ag.ko, -0.7, 0.7)
    end
    local function egil(P, a) if not dizli(P) or a < 0.002 then return nil end local R = {}; for k = 4, 5 do if P.har[k + 4] then R[k] = A3(a, 0, 0); R[k + 4] = eklem(k + 4, -2 * a) end end return R end
    -- YURUYUS: basan ayak yerinde kalir (govde ustunden gecer), oteki dizini bukup one gecer. ph: faz, yu: 0 durur .. 1 yurur
    local function adim(P) return P.bh * math.clamp(0.62 - 0.35 * P.lim[8].s.Z / P.bh, 0.22, 0.55) end   -- kalin bacak kisa adim atar
    local enAlt
    local function yuru(P, ph, yu)
        local R = {}; local A = adim(P) * yu; local alt0
        local function poz(k, f, y)   -- bilek noktasi (f one, y yukari) icin kalca ve diz acisi
            local h, d = P.har[k].p[2], P.har[k + 4].p[2]; local L1, L2 = h - d, d
            local top = math.sqrt(math.max(0.01, (L1 + L2) ^ 2 - A * A)) - 0.004 * yu * (L1 + L2)   -- kalca hep ayni yukseklikte: iki ayak da yetisir
            local dy = top - y; local D = math.clamp(math.sqrt(f * f + dy * dy), math.abs(L1 - L2) + 0.01, L1 + L2 - 0.001)
            local diz = pi - math.acos(math.clamp((L1 * L1 + L2 * L2 - D * D) / (2 * L1 * L2), -1, 1))
            R[k] = A3(math.atan2(f, dy) + math.acos(math.clamp((L1 * L1 + D * D - L2 * L2) / (2 * L1 * D), -1, 1)), 0, 0); R[k + 4] = eklem(k + 4, -diz)
            return enAlt({bh = P.bh, har = P.har, lim = {[k] = P.lim[k], [k + 4] = P.lim[k + 4]}}, R, ID)
        end
        local u4 = (ph / (2 * pi)) % 1; local ilk = u4 < 0.5 and 4 or 5   -- once basan bacak
        for _, k in ipairs({ilk, 9 - ilk}) do
            local u = k == 4 and u4 or (u4 + 0.5) % 1; local i, f = k - 3, 0
            if k == ilk then f = A * (1 - 4 * u); alt0 = poz(k, f, 0)
            else
                local x = (u - 0.5) * 2; f = -A + 2 * A * yum(x); local y = 0.2 * P.bh * yu * sin(pi * x); local pay = 0.06 * P.bh * yu * sin(pi * x)
                if poz(k, f, y) < alt0 + pay then   -- parmak ucu yere surtmesin: gerektigi kadar daha kaldir
                    local a, b = y, P.bh * 0.6; for _ = 1, 8 do local m = (a + b) / 2; if poz(k, f, m) < alt0 + pay then a = m else b = m end end; poz(k, f, b)
                end
            end
            local kl2 = i == 1 and 2 or 3; local a = -0.6 * f / math.max(0.1, P.bh * 0.55); R[kl2] = A3(a, 0, 0); if P.har[kl2 + 4] then R[kl2 + 4] = eklem(kl2 + 4, (0.25 + 0.55 * math.max(0, a)) * yu) end
            if P.bel and k == 4 then R[11] = A3(-0.05 * yu, -0.16 * yu * f / math.max(0.01, adim(P)), 0); R[1] = A3(0, 0.16 * yu * f / math.max(0.01, adim(P)), 0) end   -- omuzlar bacaklarin tersine doner, kafa one bakar
        end
        return R
    end
    Y.sinama = {yuru = yuru, adim = adim, bukul = bukul, eklem = eklem, dogal = dogal, one = one, belBol = belBol, agirlik = agirlik, egil = egil}
    -- pozun en alt noktasi (robot uzayi)
    enAlt = function(P, R, W)
        local Hp = CFrame.new(0, P.bh, 0) * (W or ID) * CFrame.new(0, -P.bh, 0); local y0 = 1e9
        for k, z in pairs(P.lim) do
            local G; local h = P.har[k]
            if k > 5 and k < 10 and h and h.d and P.har[k - 4] and R[k - 4] then local u = P.har[k - 4].p; local p = CFrame.new(u[1], u[2], u[3]); G = p * R[k - 4] * p:Inverse() else G = ID end
            if P.bel and R[11] and (k < 4 or k == 6 or k == 7) and k > 0 then local u = P.har[11].p; local p = CFrame.new(u[1], u[2], u[3]); G = p * R[11] * p:Inverse() * G end
            G = Hp * G
            if k > 0 and h and R[k] then local p = CFrame.new(h.p[1], h.p[2], h.p[3]); G = G * p * R[k] * p:Inverse() end
            for x = 0, 1 do for y = 0, 1 do for q = 0, 1 do y0 = math.min(y0, (G * V(x == 0 and z.a.X or z.b.X, y == 0 and z.a.Y or z.b.Y, q == 0 and z.a.Z or z.b.Z)).Y) end end end
        end
        return y0
    end
    Y.JS = JS; Y.sinama.enAlt = enAlt
    local UZV = {1, 2, 3, 4, 5, 6, 7, 8, 9, 11}
    local SON    -- son gosterilen poz: yeni hareket buradan baslar
    local JZ   -- robotun kendi oynattigi hareket: {ad, t0, bit}
    Y.jest = function(ad)
        if JZ and JZ.ad == ad and not JZ.bit then JZ.bit = os.clock() else JZ = {ad = ad, t0 = os.clock()} end
        Y.jad = JZ and not JZ.bit and JZ.ad or nil; draw()
    end
    local function jestAl2(P)   -- donus: agirlik, uzuvlar, govde, yer
        local z = JZ; if not z then return 0 end
        local h = JS[z.ad]; local now = os.clock()
        local k = math.clamp(math.sqrt(P.box.Y / 9), 1, 2.2)   -- buyuk robot agir hareket eder
        local t, BL = (now - z.t0) / k, h.bl or 0.4
        if h.son and not z.bit and t > h.son - (h.tam and 0 or BL) then z.bit = now end
        local tb = z.bit and (now - z.bit) / k or 0
        if z.bit and (tb > BL or h.tam and h.son and t >= h.son) then JZ = nil; Y.jad = nil return 0 end
        if not P.ozel == (z.ad:sub(2, 2) == "_") then JZ = nil; Y.jad = nil return 0 end   -- baska sekle ait hareket
        local w = yum(t / BL); if z.bit then w = math.min(w, yum(1 - tb / BL)) end
        if h.tam and not z.bit then w = 1 end
        local R, W, o, dn = h.f(h.son and math.min(t, h.son) or t, P, w)
        if eklemli(P) then bukul(P, R, z.ad, h.son and math.clamp(t / h.son, 0, 1) or 0); W = belBol(P, R, W, z.ad, t) end
        if h.yer then   -- agirlik pozun icine islenir, sonra en alttaki yer zemine oturtulur
            local R3, W3 = {}, W or ID
            if P.dort and h.sah then W3 = A3(0.5, 0, 0) * W3; for _, k2 in ipairs({4, 5}) do R[k2] = A3(-0.5, 0, 0) * (R[k2] or ID) end end
            for _, k2 in ipairs(UZV) do local r = R[k2] or ID; R3[k2] = (h.wi or w >= 1) and r or ID:Lerp(r, w) end
            if not h.wi and w < 1 then W3 = ID:Lerp(W3, w) end
            local o3 = (o or V(0, 0, 0)) * w
            return math.min(1, w * 3), R3, W3, V(o3.X, o3.Y - enAlt(P, R3, W3), o3.Z), dn
        end
        return h.kendi and math.min(1, w * 3) or w, R, W or ID, o or V(0, 0, 0), dn, h.tam and math.min(w, yum(t / 0.25), yum((h.son - t) / 0.25)) or nil   -- son: kol ve bacaklarin agirligi
    end
    -- GECIS: bir hareket surerken otekine basilinca eski pozdan yenisine akar, arada dik durusa ziplamaz
    local function jestAl(P)
        local z, now = JZ, os.clock()
        if z and z.onk == nil then z.onk = SON and SON.z ~= z and now - SON.t < 0.15 and SON.w > 0.02 and SON.P == P and not P.ozel and SON or false end
        local w, R, W, o, dn, u = jestAl2(P)
        if w <= 0 or not R or P.ozel then SON = nil return w, R, W, o, dn, u end
        W = W or ID; o = o or V(0, 0, 0)
        local q = z.onk
        if not JS[z.ad].yer then o = V(o.X, math.max(o.Y, -enAlt(P, R, W)), o.Z) end   -- dansta ayak yere batmaz
        if q then
            local k = math.clamp(math.sqrt(P.box.Y / 9), 1, 2.2); local e = yum((now - z.t0) / k / (JS[z.ad].bl or 0.4))
            if e >= 1 then z.onk = false
            else
                local R2 = {}; for _, k2 in ipairs(UZV) do if P.har[k2] then R2[k2] = (q.R[k2] or ID):Lerp(R[k2] or ID, e) end end
                local bt = z.bit and yum(1 - (now - z.bit) / k / (JS[z.ad].bl or 0.4)) or 1
                R = R2; W = q.W:Lerp(W, e); o = q.o:Lerp(o, e)
                o = V(o.X, math.max(o.Y, -enAlt(P, R, W)), o.Z)   -- gecerken hicbir yer yere batmaz
                w = (q.w + (1 - q.w) * e) * bt; u = (q.u + (1 - q.u) * e) * bt
            end
        end
        SON = {z = z, t = now, w = w, u = u or w, R = R, W = W, o = o, P = P}
        return w, R, W, o, dn, u
    end
    local HZ = {0.7, 1.4, 2.8, 5}   -- donme hizlari (radyan / sn)
    -- ===== HALKA / KARE: ortada ben varim, katlar etrafimda doner =====
    local function halka(ek, P)
        return function(S)
            local p0 = S.byM[ek.p.m]; if not p0 then return nil end
            local BR = p0.rel * ek.cf:Inverse(); local Bi = BR:Inverse()
            local T0 = CFrame.new(S.pos) * A3(0, S.yaw, 0) * BR
            local g, a, at, no, nt, y1 = T0.Position, 0, 0, nil, 0, (P.kat[1].y0 + P.kat[1].y1) / 2
            local ym = P.box.Y / 2; local yaw0 = yawOf(T0.LookVector)
            local dik, H = nil, 0
            local function yz(S2, dt)
                local h = beden(); if not h then return end
                S2.ar = nil; S2.tl = nil; S2.tg = nil; S2.cp = nil; S2.cq = nil
                local now = os.clock(); if not no or now - nt > 1 then nt = now; no = {no = SR.haric(S2)} end
                H = H + (HZ[Y.hiz] - H) * math.min(1, 1.5 * dt)   -- yavasca hizlanir
                a = (a + H * dt) % (2 * pi * 1000)
                at = at + ((Y.stil == 3 and #P.kat > 1 and 1 or 0) - at) * math.min(1, 2.5 * dt)
                local yb = SR.isin(no, h.Position, h.Position.Y, 3000) or h.Position.Y - 3
                local hd = V(h.Position.X, math.max(h.Position.Y - ym, yb + 0.5 + at * math.clamp(P.R * 0.43 - ym, 0, 14)) + sin(now * 1.6) * 0.5, h.Position.Z)
                local d = hd - g; local m = d.Magnitude; if m > 0.001 then g = g + d.Unit * math.min(m, math.min(m * 30, 1500) * dt) end
                local U = CFrame.new(g) * A3(0, yaw0 + a, 0) * Bi
                local T = CFrame.new(g + V(0, (ym - y1) * at, 0)) * A3(0, yaw0 + a, 0) * Bi
                dik = U.Position; S2.yaw = yawOf(U.LookVector); S2.pos = T.Position; S2.av = ID
            end
            S.mim = function(S2, dt)
                if S2.fixing then
                    local e = math.min(1, 22 * dt); if dik then S2.pos = S2.pos:Lerp(dik, e) end
                    for _, w in pairs(S2.fl) do w.M = w.M:Lerp(ID, e) end
                    return true
                end
                if not S2.follow then H = 0; a = a + HZ[Y.hiz] * dt; at = at + ((Y.stil == 3 and 1 or 0) - at) * math.min(1, 2.5 * dt) end
                local Cm = CFrame.new(0, y1 + (S2.follow and 0 or (ym - y1) * at), 0)
                for k, w in pairs(S2.fl) do
                    local q = P.kat[k + 1]; local yk = (q.y0 + q.y1) / 2
                    if w.ro == nil then w.ro = 0 end   -- stil 1: birlikte, 2: ters, 3: atom
                    w.ro = Y.stil == 1 and w.ro + (math.floor(w.ro / (2 * pi) + 0.5) * 2 * pi - w.ro) * math.min(1, 4 * dt) or w.ro + (k % 2 == 1 and -2 or 0.35 * k) * (S2.follow and H or HZ[Y.hiz]) * dt
                    local eg = A3(0, k * 2 * pi / math.max(1, #P.kat - 1), 0) * A3(0.45 * at, 0, 0)
                    w.M = BR * Cm * CFrame.new(0, (yk - y1) * (1 - at), 0) * A3(0, -a, 0) * eg * A3(0, a + w.ro, 0) * CFrame.new(0, -yk, 0) * Bi
                end
                return true
            end
            return yz
        end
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
            local oz = {hiz = 0, air = 0}
            local jw, jR, Tr, sp = 0, nil, nil, nil   -- hareket dugmesi; robotun normal yeri
            local ag, bk, Fs, md = {}, {x = 0, y = 0, w = 0}, nil, nil   -- agirlik, bakis, son uzuv acilari, kip gecisi
            local kk = math.clamp(math.sqrt(P.box.Y / 9), 1, 1.8)
            local gz = {t = 0}               -- kendi gezsin
            local ob, oa, oy = 0, 0, nil     -- daire / kare olma (0..1), aci
            local M6 = {}                    -- parcalar: {k, orta, boy, yatik}
            for k, z in pairs(P.lim) do do
                local c = BR * CFrame.new(z.c); M6[#M6 + 1] = {k = k, c = c, ci = c:Inverse(), s = z.s, yat = k > 0 and z.s.Y > math.max(z.s.X, z.s.Z) * 1.15, z = z.s.Z > z.s.X * 1.15}
            end end
            table.sort(M6, function(x, y) return x.k < y.k end)
            local cev, enk = 0, 0
            for _, q in ipairs(M6) do q.L = (q.yat and q.s.Y or q.z and q.s.Z or q.s.X) + 0.6; q.r = (q.yat and q.s.X or q.z and q.s.X or q.s.Z) / 2; cev = cev + q.L; enk = math.max(enk, q.yat and q.s.X or q.s.Y) end
            local kal = 0; for _, q in ipairs(M6) do kal = math.max(kal, q.r) end
            for _, q in ipairs(M6) do q.yn = q.yat and A3(0, 0, pi / 2) or q.z and A3(0, pi / 2, 0) or ID; q.dl = 0 end
            local RO = 4 + kal   -- halka yaricapi: parcalar uc uca kapanir, icine sigarim
            for _ = 1, 60 do local t = 0; for _, q in ipairs(M6) do t = t + 2 * math.atan(q.L / 2 / (RO - q.r)) end if t <= 2 * pi then break end RO = RO * 1.04 end
            do local t = 0; for _, q in ipairs(M6) do local a = 2 * math.atan(q.L / 2 / (RO - q.r)); q.a = t + a / 2; t = t + a end for _, q in ipairs(M6) do q.a = q.a * 2 * pi / t end end
            local KE = math.max(8 + 2 * kal, (cev * 1.15 + 4 * kal) / 4)   -- kare kenari
            local function yuva(q, me)   -- parcanin donen halkadaki / karedeki yeri ve yonu
                if oy ~= "kare" then local a = q.a + oa; return me + V(-sin(a) * RO, 0, -cos(a) * RO), a end
                local u = ((q.a + oa) / (2 * pi) * 4) % 4; local i = math.floor(u); local f = u - i
                local don2 = f > 0.8 and yum((f - 0.8) / 0.4) or f < 0.2 and yum((f + 0.2) / 0.4) - 1 or 0   -- kosede yumusak doner
                return me + A3(0, i * pi / 2, 0) * V((0.5 - f) * KE, 0, -KE / 2), (i + don2) * pi / 2
            end
            local function ucus(q, W0, me, e)   -- robottaki yerinden (W0) halkadaki yerine. Donus tek yone surer, hic ters sicramaz
                local p, a = yuva(q, me)
                q.dl = q.dl + ((a - yaw - q.dl + pi) % (2 * pi) - pi)
                if e >= 1 then return CFrame.new(p) * A3(0, a, 0) * q.yn end
                return CFrame.new(W0.Position:Lerp(p, e)) * A3(0, yaw + q.dl * e, 0) * (A3(0, -yaw, 0) * don(W0)):Lerp(q.yn, e)
            end
            S.mimB = nil
            local function yz(S2, dt)
                local h, ut, lt = beden(); if not h then return end
                S2.ar = nil; S2.tl = nil; S2.tg = nil; S2.cp = nil; S2.cq = nil
                local now = os.clock()
                if not no or now - nt > 1 then nt = now; no = {no = SR.haric(S2)} end
                local f = h.CFrame.LookVector; f = V(f.X, 0, f.Z); f = f.Magnitude > 0.05 and f.Unit or V(-math.sin(yaw), 0, -math.cos(yaw)); local sag = V(-f.Z, 0, f.X)
                local w = Y.yer; local g00 = g
                local hd = h.Position + (w == 1 and sag * (math.max(P.b.X, -P.a.X) + 4) or w == 2 and f * -(math.max(P.b.Z, -P.a.Z) + 5) or V(0, 0, 0))
                -- ayagimin altindaki yer ve ziplama
                local ayak = h.Position.Y - boyum(h)
                local yb = SR.isin(no, h.Position, h.Position.Y, 3000) or ayak
                local hv = ayak - yb; if hv < 0.45 then hv = 0 end
                local zk = math.clamp(q, 1, 4)   -- buyuk robot daha yuksege ziplar (en cok 4 kat)
                air = hv < 12 and hv * zk or 12 * zk + hv - 12
                local gezi = Y.gez and ob < 0.01
                local rb = w == 3 and yb or SR.isin(no, hd, math.max(yb, ayak) + 5, 3000) or yb
                if math.abs(rb - yb) > 30 then rb = yb end
                -- yaklasma: uzaktan hizla gelir, yanimda gecikmesiz
                local d = V(hd.X - g.X, 0, hd.Z - g.Z); local m = d.Magnitude
                local ad = math.min(m, math.min(m * (w == 3 and 40 or 16), 1500) * dt)
                local yur, gyaw = 0, nil
                if gezi then   -- KENDI GEZSIN: arsada (uzaktaysam etrafimda) dolasir, arada durup bir sey yapar
                    local bz = P.bh; local now2 = os.clock(); if not gz.ct or now2 - gz.ct > 2 then gz.ct = now2; gz.c = A.v2Ctx() end; local c = gz.c; local zc
                    if c then local p = c.zone.CFrame:PointToObjectSpace(h.Position); if math.abs(p.X) < c.zone.Size.X / 2 + 100 and math.abs(p.Z) < c.zone.Size.Z / 2 + 100 then zc = c.zone end end
                    local function yerY(x, z) return SR.isin(no, V(x, 0, z), math.max(ry + math.max(bz, 4), ry + 5), 3000) end
                    local function hedef()
                        for _ = 1, 12 do
                            local x, z
                            if zc then local mx = math.max(P.b.X, -P.a.X, P.b.Z, -P.a.Z) + 2; local hx, hz = math.max(4, zc.Size.X / 2 - mx), math.max(4, zc.Size.Z / 2 - mx); local v = (zc.CFrame * CFrame.new((math.random() * 2 - 1) * hx, 0, (math.random() * 2 - 1) * hz)).Position; x, z = v.X, v.Z
                            else local a = math.random() * 2 * pi; local r = 12 + math.random() * 35; x, z = h.Position.X + cos(a) * r, h.Position.Z + sin(a) * r end
                            local y = yerY(x, z)
                            if y and math.abs(y - ry) < math.max(3, bz) and (V(x, 0, z) - V(g.X, 0, g.Z)).Magnitude > 8 then return V(x, 0, z) end
                        end
                    end
                    if not zc and (V(h.Position.X, 0, h.Position.Z) - V(g.X, 0, g.Z)).Magnitude > 90 or zc and gz.z ~= zc then gz.h = nil; gz.bek = nil; gz.z = zc end
                    if not zc and m > 120 then g = g + d.Unit * ad   -- cok uzaklastim: yanima gelir
                    elseif gz.bek then
                        if now2 > gz.bek and not JZ then gz.bek = nil end
                    else
                        if not gz.h then gz.h = hedef(); gz.t = now2 end
                        local v = gz.h and gz.h - V(g.X, 0, g.Z)
                        if not v or v.Magnitude < 2 or now2 - gz.t > 25 then
                            gz.h = nil; gz.bek = now2 + 1 + math.random() * 1.5
                            local l = {"salla", "zipla", "dans1", "selam", "takla", "alkis", "yumruk", "tekme", "floss", "dab", "kas", "halay"}; if P.ozel then l = P.ozel == "el" and {"e_salla", "e_begen", "e_baris", "e_rock", "e_say", "e_gel"} or {"k_suzul", "k_hizli", "k_varil", "k_yuksel", "k_dans", "k_selam"} end; if math.random() < 0.65 and not JZ then local ad2 = l[math.random(#l)]; JZ = {ad = ad2, t0 = now2}; if not JS[ad2].son then gz.dur = now2 + 3 end end
                        else
                            local hz = math.clamp(8 + bz * 0.8, 9, 30); local f2 = v.Unit
                            local y = yerY(g.X + f2.X * (P.box.Z / 2 + 3), g.Z + f2.Z * (P.box.Z / 2 + 3))
                            if y and y - ry > math.max(2, bz * 0.6) then gz.h = nil   -- onunde yuksek duvar: baska yere
                            else
                                gyaw = yawOf(f2); local f0 = math.abs((gyaw - yaw + pi) % (2 * pi) - pi)
                                local k = f0 > 1 and 0.15 or 1; g = g + f2 * math.min(v.Magnitude, hz * k * dt); yur = k
                                gz.ph = (gz.ph or 0) + (dizli(P) and hz * k * dt * pi / (2 * adim(P) * math.max(0.35, gz.yu or 0)) or hz * k * dt / math.max(1, bz) * 1.5)
                            end
                        end
                    end
                    if gz.dur and now2 > gz.dur then gz.dur = nil; if JZ and not JS[JZ.ad].son and not JZ.bit and not Y.jad then JZ.bit = now2 end end
                    gz.yu = (gz.yu or 0) + (yur - (gz.yu or 0)) * math.min(1, 8 * dt)
                    rb = SR.isin(no, g, ry + math.max(bz, 5), 3000) or ry; air = 0
                else gz.h = nil; gz.bek = nil; gz.yu = nil; if m > 0.001 then g = g + d.Unit * ad end end
                ry = ry + math.clamp((rb - ry) * math.min(1, 14 * dt), -600 * dt, 600 * dt)
                g = V(g.X, ry + air, g.Z)
                local yy = gezi and (gyaw or yaw) or yawOf(f); local dy = ((yy - yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, 16 * dt); yaw = yaw + (gezi and math.clamp(dy, -3 * dt, 3 * dt) or ag.gt and now - ag.gt < 0.8 and math.clamp(dy, -9 * dt, 9 * dt) or dy)
                -- govde egilmesi ve inip kalkmasi (dans)
                local W, o = ID, V(0, 0, 0)
                if ut then
                    local hi = h.CFrame:Inverse()
                    W = don(hi * (P.bel and lt or ut).CFrame)   -- bel varsa kalcami kalcasi, gogsumu gogsu yapar
                    local a = (hi * lt.CFrame).Position
                    if not ilk or ilk.c ~= lt then
                        local j = lt:FindFirstChild("Root") or h:FindFirstChild("RootJoint")
                        local ok, z = pcall(function() return (j.C0 * j.C1:Inverse()).Position end)
                        ilk = {c = lt, p = ok and z or a}
                    end
                    o = (a - ilk.p) * q
                end
                if gezi then W, o = ID, V(0, math.abs(sin(gz.ph or 0)) * (gz.yu or 0) * P.bh * 0.06, 0) end
                gz.R = nil; if gezi and dizli(P) then gz.R = yuru(P, gz.ph or 0, gz.yu or 0); o = V(0, -enAlt(P, gz.R, ID), 0) end   -- ayak ne batar ne havada kalir
                if P.ozel then   -- el ve surpriz: kendi hareketleri var, beden egilmez
                    local v2 = V(h.Position.X, 0, h.Position.Z); oz.hiz = oz.p and (v2 - oz.p).Magnitude / math.max(dt, 1e-3) or 0; oz.p = v2; oz.hz2 = (oz.hz2 or 0) + (oz.hiz - (oz.hz2 or 0)) * math.min(1, 8 * dt); oz.hiz = gezi and (gz.yu or 0) * 12 or oz.hz2; oz.air = hv
                    W, o = ID, V(0, 0, 0)
                    if P.ozel == "kel" then   -- havada durur, KON'da iner
                        local kn = JZ and JS[JZ.ad].kon and not JZ.bit; oz.y = (oz.y or 0) + ((kn and 0 or 1) - (oz.y or 0)) * math.min(1, 2.5 * dt)
                        o = V(0, oz.y * (6 + P.box.X * 0.12 + sin(now * 1.7) * 1.2) + 0.2, 0); W = A3(0, 0, 0.06 * sin(now * 1.3))
                    else o = V(0, 0.3 * sin(now * 1.6) + 0.3, 0); W = A3(0, 0, 0.03 * sin(now * 1.2)) end
                    if P.ozel == "kel" then air = air * 0.4 end
                end
                if not P.ozel then
                    -- AGIRLIK: yatay hiz -> bel egilir, kollar geriden gelir; yere inince dizler yaylanir
                    local dv = (g - g00) * (1 / math.max(dt, 1e-3)); dv = V(dv.X, 0, dv.Z); if dv.Magnitude > 90 then dv = V(0, 0, 0) end   -- isinlanma sayilmaz
                    local lv = A3(0, -yaw, 0) * dv; agirlik(ag, lv.X, -lv.Z, kk, dt)
                    if hv > 1 and not gezi then ag.hv = math.max(ag.hv or 0, hv) elseif ag.hv then ag.in0 = now; ag.am = 0.55 * math.clamp(ag.hv / 6, 0.35, 1); ag.hv = nil end
                    local ti = ag.in0 and (now - ag.in0) / kk or 9
                    ag.dz = ti < 0.55 and hv < 0.45 and ag.am * yum(ti / 0.1) * yum((0.55 - ti) / 0.42) or 0
                    if gezi or h.AssemblyLinearVelocity and V(h.AssemblyLinearVelocity.X, 0, h.AssemblyLinearVelocity.Z).Magnitude > 4 then ag.dz = ag.dz * 0.35 end
                    ag.R = egil(P, ag.dz); if ag.R then o = o + V(0, -enAlt(P, ag.R, ID), 0) end
                    -- BAKIS ve NEFES: dururken kafa bana doner
                    local hiz = dv.Magnitude; ag.dur = hiz < 1 and (ag.dur or 0) + dt or 0
                    local bak = gezi and (gz.yu or 0) < 0.3 or not gezi and ag.dur > 2.5 and sin(now * 0.45) > -0.3
                    local by, bp = 0, 0
                    if gezi and gyaw and not bak then by = math.clamp((gyaw - yaw + pi) % (2 * pi) - pi, -0.8, 0.8)   -- donecegi yere once kafa bakar
                    elseif bak and hv < 1 then
                        local k1 = P.har[1].p; local u = A3(0, -yaw, 0) * (h.Position + V(0, 1.5, 0) - g - V(0, k1[2] + P.lim[1].s.Y / 2, 0))
                        by = math.atan2(-u.X, -u.Z); local d2 = math.sqrt(u.X * u.X + u.Z * u.Z)
                        if math.abs(by) > 2 or d2 > 60 or d2 < 0.5 then bak = false; by = 0 else local en = P.dort and 0.55 or 1.1; by = math.clamp(by, -en, en); bp = math.clamp(math.atan2(u.Y, d2), -0.3, 0.3) end
                    end
                    local e = math.min(1, 3.2 * dt); bk.x = bk.x + (by - bk.x) * e; bk.y = bk.y + (bp - bk.y) * e
                    bk.w = bk.w + math.clamp((bak and 1 or 0) - bk.w, -1.6 * dt, 1.6 * dt); ag.nf = math.clamp((ag.dur - 0.6) / 0.8, 0, 1); if gezi then ag.nf = 1 - math.min(1, gz.yu or 0) end
                    -- KIP GECISI: taklit <-> kendi gezsin
                    if md == nil then md = gezi and 1 or 0 elseif md ~= (gezi and 1 or 0) then md = gezi and 1 or 0; ag.gt = now; if Fs then ag.g0 = now; ag.gF = Fs; ag.gW = ag.sW; ag.gO = ag.sO end end
                    if ag.g0 then local e2 = yum((now - ag.g0) / 0.4); if e2 >= 1 then ag.g0 = nil else W = ag.gW:Lerp(W, e2); o = ag.gO:Lerp(o, e2); if hv == 0 and Fs then o = V(o.X, math.max(o.Y, -enAlt(P, Fs, W)), o.Z) end end end
                    ag.sW = W; ag.sO = o; ag.yr = hv == 0
                end
                do local w2, R2, W2, o2, d2, u2 = jestAl(P); if P.ozel and w2 > 0 then o2 = P.ozel == "kel" and JZ and not JS[JZ.ad].kon and o + o2 or P.ozel == "el" and o2 or o end jw, jR = u2 or w2, R2
                    if d2 and not (JZ and JZ.bit) then sp = d2 elseif sp then local k2 = math.ceil(sp / (2 * pi) - 0.02) * 2 * pi; sp = sp + math.max(0.4, math.min(4, (k2 - sp) * 4)) * dt; if sp >= k2 - 0.01 then sp = nil end end   -- donme tam tura yavaslayarak biter
                    if w2 > 0 then W = w2 >= 1 and W2 or W:Lerp(W2, w2); o = o:Lerp(o2, w2) end
                    if sp then W = A3(0, sp % (2 * pi), 0) * W end end
                -- DAIRE / KARE: parcalar ayrilip etrafimda doner, kapatinca geri birlesir
                if Y.orb then oy = Y.orb end
                ob = math.clamp(ob + (Y.orb and dt or -dt) / math.clamp(P.box.Magnitude / 22, 0.8, 1.6), 0, 1); oa = (oa + (ob > 0 and HZ[Y.hiz] or 0) * dt) % (2 * pi)
                local G0 = CFrame.new(g) * CFrame.Angles(0, yaw, 0); ag.tW = W; ag.tO = o
                local U = CFrame.new(V(g.X, ry, g.Z)) * CFrame.Angles(0, yaw, 0) * Bi   -- dik hali (DUR'da buna doner)
                local T = G0 * CFrame.new(o) * Hp * W * Hi * Bi
                Tr = T
                if ob > 0 and M6[1] and M6[1].k == 0 then
                    S2.mer = V(h.Position.X, math.max(h.Position.Y, yb + enk / 2 + 0.5) + sin(now * 2) * 0.4, h.Position.Z)
                    T = ucus(M6[1], T * M6[1].c, S2.mer, yum(ob)) * M6[1].ci
                    local F = T * BR; U = CFrame.new(F.Position.X, ry, F.Position.Z) * A3(0, yawOf(F.LookVector), 0) * Bi
                    S2.orT = T
                else S2.orT = nil; for _, q in ipairs(M6) do q.dl = 0 end end
                local y0 = yawOf(U.LookVector)
                dik = U.Position
                S2.yaw = y0; S2.pos = T.Position; S2.av = don(T) * CFrame.Angles(0, -y0, 0)
            end
            S.mim = function(S2, dt)   -- true: uzuvlari ben ayarladim
                if eklemli(P) and not S2.follow and not (S2.fixing and S2.mimB) then
                    S2.mimB = nil; local a = S2.ar; local dz = P.har[8]; local v = a and a.v or 0; local dn2 = a and a.d or 0
                    local he = S2.fixing and 0 or a and (math.abs(v) > 0.5 and math.clamp(math.abs(v) / 14, 0.35, 1) or dn2 ~= 0 and 0.3 or 0) or 0.3
                    gz.su = (gz.su or 0) + (he - (gz.su or 0)) * math.min(1, (S2.fixing and 14 or 8) * dt)
                    local yo = dz and adim(P) or P.bh * 0.55
                    gz.sp = (gz.sp or 0) + (a and (math.abs(v) > 0.5 and math.clamp(v * pi / (2 * yo * math.max(0.35, gz.su)), -24, 24) or dn2 ~= 0 and 5 or 0) or 2) * dt
                    local R = {}
                    if gz.su > 0.02 then
                        if dz then R = yuru(P, gz.sp, gz.su)
                        else local x = 0.55 * sin(gz.sp) * gz.su; R = {[2] = A3(-x, 0, 0), [3] = A3(x, 0, 0), [4] = A3(x, 0, 0), [5] = A3(-x, 0, 0)}; for k = 6, 7 do if P.har[k] then R[k] = eklem(k, 0.4 * gz.su) end end end
                    end
                    if dt > 0 then
                        agirlik(ag, 0, v, kk, dt); gz.ek = (gz.ek or 0) + ((S2.fixing and 0 or 1) - (gz.ek or 0)) * math.min(1, 14 * dt); local ek = gz.ek; local nf = (1 - math.min(1, gz.su * 2)) * ek; local t9 = os.clock() * 1.7
                        if P.bel then R[11] = (R[11] or ID) * A3(ag.on * ek + 0.02 * nf * sin(t9), 0, 0) end
                        for k = 2, 3 do R[k] = A3(ag.ko * ek, 0, (k == 2 and 1 or -1) * 0.03 * nf * (1 + sin(t9))) * (R[k] or ID) end
                    end
                    local bl = S2.fl[11]; if bl then bl.M = P.bel and bl.H * (R[11] or ID) * bl.Hi or ID end
                    for k = 1, 9 do local w = S2.fl[k]; if w then if k <= 5 then w.M = (k < 4 and bl and bl.M or ID) * w.H * (R[k] or ID) * w.Hi
                        else
                            if not w.D then local d = P.har[k].d; w.D = BR * CFrame.new(d[1], d[2], d[3]); w.Di = w.D:Inverse() end
                            local us = S2.fl[k - 4]; w.M = (us and us.M or ID) * w.D * (R[k] or ID) * w.Di
                        end end end
                    return true
                end
                gz.su = nil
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
                local F = {}; local _, utB, ltB = beden()
                for k = 1, P.ozel and 0 or 9 do local w = S2.fl[k]; if w then
                    local u = L2[k]; if P.bel and (k == 4 or k == 5) and u and u[1] then u = {u[1], ltB} end   -- bacak kalcaya bagli
                    local R = u and u[1] and u[2] and don(u[2].CFrame:Inverse() * u[1].CFrame) or ID
                    local alt = L2[k + 4] and k >= 2 and k <= 5 and L2[k + 4][1]
                    if alt and u[1] and u[2] and not S2.fl[k + 4] then   -- R15: dirsek ve diz bukulmesi butun kola yayilir
                        local g2 = u[2].CFrame
                        local a = (g2:PointToObjectSpace((alt.CFrame * CFrame.new(0, -alt.Size.Y / 2, 0)).Position) - g2:PointToObjectSpace((u[1].CFrame * CFrame.new(0, u[1].Size.Y / 2, 0)).Position))
                        local b = R.UpVector * -1
                        if a.Magnitude > 0.05 then
                            a = a.Unit; local x, c = b:Cross(a), math.clamp(b:Dot(a), -1, 1)
                            if x.Magnitude > 1e-3 then R = CFrame.fromAxisAngle(x.Unit, math.acos(c)) * R end
                        end
                    end
                    if k <= 5 then F[k] = R
                    else
                        if not w.D then local d = P.har[k].d; w.D = BR * CFrame.new(d[1], d[2], d[3]); w.Di = w.D:Inverse() end
                        w.R0 = u and u[1] and u[2] and eklem(k, one(R)) or dogal(k, F[k - 4] or ID)
                        F[k] = w.R0
                    end
                end end
                if P.ozel then ozMim[P.ozel](S2, dt, P, jw, jR, oz) end
                if not P.ozel then
                    local fl = S2.fl
                    if P.bel then F[11] = utB and ltB and utB ~= ltB and don(ltB.CFrame:Inverse() * utB.CFrame) or ID end
                    for _, k in ipairs(UZV) do if fl[k] then
                        if gz.R then F[k] = gz.R[k] or ID
                        elseif gz.yu then
                            local a = sin(gz.ph or 0) * gz.yu
                            F[k] = (k == 1 or k > 5) and ID or A3((k == 2 or k == 5) and a * (k == 2 and not P.dort and 0.5 or 0.6) or -a * (k == 3 and not P.dort and 0.5 or 0.6), 0, 0)
                        end
                    end end
                    -- agirlik, nefes, bakis (hazir hareket bunlarin ustune gelir)
                    local t9, nf = os.clock() * 1.7, ag.nf or 0
                    local B9 = A3((ag.on or 0) + 0.02 * nf * sin(t9), 0, ag.ya or 0)
                    if fl[11] and P.bel then F[11] = (F[11] or ID) * B9 end
                    if not P.dort then for k = 2, 3 do if fl[k] then F[k] = A3(ag.ko or 0, 0, (k == 2 and 1 or -1) * 0.03 * nf * (1 + sin(t9))) * (F[k] or ID) end end end
                    if ag.R then for k = 4, 5 do if fl[k + 4] then F[k] = ag.R[k] * (F[k] or ID); F[k + 4] = eklem(k + 4, one(F[k + 4] or ID) - 2 * ag.dz) end end end
                    if fl[1] then
                        local Hb = A3(0, bk.x, 0) * A3(bk.y, 0, 0); local q9 = math.max(bk.w, gz.yu and 1 or 0)
                        if fl[11] and P.bel then Hb = F[11]:Inverse() * Hb end
                        if q9 > 0.01 then F[1] = (F[1] or ID):Lerp(Hb, q9) end
                    end
                    if ag.g0 and ag.gF then local e2 = yum((os.clock() - ag.g0) / 0.4); for _, k in ipairs(UZV) do if fl[k] then F[k] = (ag.gF[k] or ID):Lerp(F[k] or ID, e2) end end end
                    Fs = {}; for k, r in pairs(F) do Fs[k] = r end
                    if jw > 0 then for _, k in ipairs(UZV) do if fl[k] then F[k] = jw >= 1 and (jR[k] or ID) or (F[k] or ID):Lerp(jR[k] or ID, jw) end end end   -- yalniz donus karisir: uzuv eklemden ayrilmaz
                    if ob == 0 and ag.yr and ag.tW then local y = enAlt(P, F, ag.tW) + ag.tO.Y; if y < 0 then S2.pos = S2.pos + V(0, -y, 0) end end   -- hicbir pozda ayak yere batmaz
                    local bl = P.bel and fl[11]; if bl then bl.M = bl.H * (F[11] or ID) * bl.Hi end
                    for k = 1, 5 do local w = fl[k]; if w then w.M = (k < 4 and bl and bl.M or ID) * w.H * (F[k] or ID) * w.Hi end end
                    for k = 6, 9 do local w, us = fl[k], fl[k - 4]; if w and w.D then w.M = (us and us.M or ID) * w.D * (F[k] or ID) * w.Di end end
                    local w = fl[10]; if w then w.M = w.H * A3(0, sin(os.clock() * (Y.gez and 9 or 5)) * 0.4, 0) * w.Hi end   -- kuyruk
                end
                if S2.orT then
                    local e, Ti = yum(ob), S2.orT:Inverse()
                    for _, q in ipairs(M6) do local w = S2.fl[q.k]; if w then w.M = Ti * ucus(q, Tr * w.M * q.c, S2.mer, e) * q.ci end end
                end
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
        if not GENV.MRLUK_HRK() then return end
        if SR.run and not SR.stop() then return end
        local B = ek.p.m.PPart.CFrame * ek.cf:Inverse()
        local h = {}; for i, w in pairs(Y.R.har) do h[i] = {cf = B * CFrame.new(w.p[1], w.p[2], w.p[3]), e = w} end
        Y.tk = true; draw()
        task.spawn(function()
            if sur and not SR.arb and not Y.R.kat then SR.arbAc() end
            JZ = nil; Y.jad = nil; Y.orb = nil
            local ok, e = pcall(SR.go, ms, {name = "Robot", follow = not sur, fl = {of = of, h = h}, yz = (Y.R.kat and halka or taklit)(ek, Y.R)})
            if not ok then log("ROBOT HATASI (takip): " .. tostring(e)) end
            Y.tk = nil; draw()
        end)
    end
    Y.takip = takip
    local function bekle(js, tam)   -- isler bitsin
        local t0 = os.clock()
        while os.clock() - t0 < 60 + #js do
            local n = 0; for _, j in ipairs(js) do if tam(j) then n = n + 1 end end
            Y.nk = n; if n == #js then break end
            if not A.busy and #A.queue == 0 then
                task.wait(1); if not A.busy and #A.queue == 0 then break end
            end
            if GENV.MRLUK_HALT then break end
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
            GENV.MRLUK_TOOLUP()
            for _, j in ipairs(js) do local te = A.trackedBy[j._m]; if te then te.paused = true; te.target = j.worldCF.Position end end
            local function kalan(f) local l = {}; for _, j in ipairs(js) do if j._m.Parent and not f(j) then l[#l + 1] = j end end return l end
            local function ic(j) local p, z = c.zone.CFrame:PointToObjectSpace(j.worldCF.Position), c.zone.Size * 0.5; return math.abs(p.X) <= z.X and math.abs(p.Z) <= z.Z end
            for tur = 1, 4 do
                local l = {}; for _, j in ipairs(kalan(yerde)) do if ic(j) then l[#l + 1] = j end end
                if #l == 0 or GENV.MRLUK_HALT then break end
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
                    if GENV.MRLUK_HALT then break end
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
        if #l > 0 and not GENV.MRLUK_HALT then   -- kuyruk: arsa disindaki, Trowel'in almadigi, INF isteyen
            log("ROBOT | normal yolla gidecek " .. #l)
            for _, j in ipairs(l) do local pp = j._m.PPart; j.existing = j._m end
            K.yazi.isle(l)
            bekle(l, function(j) if not j.existing then local m = j.carrier or j._mdl; if m and m ~= j._m and m.Parent and m:FindFirstChild("PPart") then j._m = m end end return yerinde(j) end)   -- yenisi konduysa artik o
        end
        K.yazi.birak(h)
    end
    -- ===== UCARAK KUR: servo hesabi, dupe, kendi servolar + kopyalar, icinden gecme, hepsi ayni anda =====
    local COK = 400   -- bundan cok blok parti parti tasinir
    local function fabrika(P)   -- hareket: govdeden duran bir blok bulunur
        return function(S) for _, e in ipairs(P.it) do if not e.k and S.byM[e.p.m] then return (P.kat and halka or taklit)(e, P)(S) end end end
    end
    local function ucus(P, cf0)
        local rel, an = {}, {}; for _, q in ipairs(P.it) do rel[q.p.m] = q.cf; an[q.p.m] = q.k end
        return {cf0 = cf0, rel = rel, an = an, h = P.har, box = P.box}
    end
    local function yanim(P)   -- robotun dogacagi yer: yanimda, ayagimin hizasinda
        local h = beden(); if not h then return nil end
        local f = h.CFrame.LookVector; f = V(f.X, 0, f.Z); f = f.Magnitude > 0.05 and f.Unit or V(0, 0, -1)
        local p = h.Position + (P.kat and V(0, 0, 0) or V(-f.Z, 0, f.X) * (math.max(P.b.X, -P.a.X) + 4))
        return CFrame.new(p.X, h.Position.Y - boyum(h) + (P.kat and 0.5 or 0), p.Z) * CFrame.Angles(0, yawOf(f), 0)
    end
    local function eskiYaz(P) local eski = Y.eski or {}; for _, q in ipairs(P.it) do local m = q.p.m; if not eski[m] then eski[m] = {cf = m.PPart.CFrame, s = m.PPart.Size, cc = m.PPart.CanCollide}; pcall(function() m.PPart.CanCollide = false end) end end Y.eski = eski end   -- COLSON: robot olunca bloklar carpismasin, eski haline donunce geri acilir
    -- robot calisirken: durmadan yeni sekle ucar. donus: oldu mu
    local function canliDonus()
        local S = SR.S; if not (Y.tk and S and S.follow and SR.donustur and Y.R) then return false end
        local l = {}; for _, m in ipairs(temizle()) do if S.byM[m] then l[#l + 1] = m end end
        if #l < 0.93 * #Y.l or #l < AZ then return false end
        local P, w = yap(l); if not P then notify(w) return nil end
        if SR.S ~= S or S.fixing then return false end
        local ek; for _, e in ipairs(Y.R.it) do if not e.k and S.byM[e.p.m] then ek = e break end end
        local g = ek and ek.p.m.PPart.CFrame * ek.cf:Inverse(); if not g then return false end
        local u = ucus(P, CFrame.new(g.Position) * CFrame.Angles(0, yawOf(g.LookVector), 0))
        if Y.R.kat or P.kat then u.cf0 = yanim(P) or u.cf0 end
        local no, n = {}, 0; for _, p in ipairs(S.P) do if not u.rel[p.m] then local e = Y.eski and Y.eski[p.m]; if e then u.sabit = u.sabit or {}; u.sabit[p.m] = e.cf; no[p.m] = true; n = n + 1 end end end   -- artan bloklar eski yerine
        Y.orb = nil; Y.gez = nil; JZ = nil; Y.jad = nil
        u.bitti = function(S2) if n > 0 then SR.birak(S2, no) end end
        eskiYaz(P)
        if not SR.donustur(S, u, fabrika(P)) then return false end
        for _, q in ipairs(P.it) do q.tam = true; pcall(function() q.p.m:SetAttribute("MRLUKRobot", true) end) end
        Y.R = P; Y.sayfa = 3
        log(string.format("ROBOT | durmadan donustu: sekil %d, %d blok, artan %d", P.sekil or 0, P.n, n))
        return true
    end
    -- ===== KUR =====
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
                if not GENV.MRLUK_NEED("Surus") or not GENV.MRLUK_HRK() then return end
                if A.busy or GENV.MRLUK_PREINF or #A.queue > 0 then notify(L("\u{00D6}nce koyma bitsin ya da DURDUR", "Wait or press STOP", "Espera o DETENER")) return end
                if Y.tk then local d = canliDonus(); if d or d == nil then return end end
                if SR.run and not SR.stop() then return end
                secMod(false); onKapat()
                local P, w = yap(temizle()); if not P then notify(w) return end
                eskiYaz(P); local eski = Y.eski   -- ESKI YERINE icin ilk hal
                kutuSil(); GENV.MRLUK_HALT = nil
                local B0 = yanim(P)
                if P.n <= COK and B0 and SR.ayir then   -- UCARAK
                    local t1, u = os.clock(), ucus(P, B0)
                    local hd = {}; for m, r in pairs(u.rel) do hd[m] = B0 * r end
                    Y.nk = L("servo hesaplan\u{0131}yor", "counting servos", "contando servos")
                    SR.durB = nil; local kal = SR.ayir(hd, u.an, true); if SR.durB then log("ROBOT | hazirlikta durduruldu") return end
                    local ms = {}; for _, q in ipairs(P.it) do if not kal[q.p.m] then ms[#ms + 1] = q.p.m end end
                    if #ms >= AZ and not GENV.MRLUK_HALT then
                        local v = GENV.MRLUK_SERVOVAR(); Y.nk = "\nServo: " .. #ms .. L(" gerekir, sende ", " needed, you have ", " hacen falta, tienes ") .. v .. (v < #ms and ", " .. #ms - v .. L(" \u{00E7}o\u{011F}alt\u{0131}l\u{0131}yor", " being copied", " copiando") or "")
                        SR.eksik = nil; Y.R = P; Y.tk = true; JZ = nil; Y.jad = nil; Y.orb = nil; Y.gez = nil
                        u.bitti = function(S2) if not S2.fixing then Y.ucdu = os.clock() end end; Y.ucdu = nil
                        task.spawn(function()
                            local ok, e = pcall(SR.go, ms, {name = "Robot", follow = true, hedef = u, yz = fabrika(P)})
                            if not ok then log("ROBOT HATASI (ucus): " .. tostring(e)) end
                            if Y.ucdu and Y.R == P and not GENV.MRLUK_HALT and not SR.run and not A.busy then pcall(SR.kaynat, ms) end   -- durunca uzuvlar tek parca olsun
                            Y.tk = nil; draw()
                        end)
                        A.waitFor(function() return Y.ucdu or not Y.tk end, 120); Y.nk = nil
                        if Y.ucdu then
                            local S, n, ek = SR.S, 0, {}
                            for _, q in ipairs(P.it) do if S and S.byM[q.p.m] then q.tam = true; n = n + 1; pcall(function() q.p.m:SetAttribute("MRLUKRobot", true) end) else ek[#ek + 1] = q end end
                            log(string.format("ROBOT | %d/%d parca ucarak yerinde | puan %.2f, ayrinti %d | secili %d, artan %d, dev %d | %.1f sn", n, #P.it, P.puan, P.ay, P.bilgi.n, P.art, P.buyuk, os.clock() - t1))
                            if #ek == 0 then Y.sayfa = 3 return end
                            -- gelmeyen blok: robot durur, eksik Move Tool ile yerine konur, devam eder
                            log("ROBOT | servoyla gelmeyen " .. #ek .. ": Move Tool ile tamamlaniyor")
                            if not SR.stop() then return end; A.waitFor(function() return not Y.tk end, 5)
                            local kk; for _, q in ipairs(P.it) do if not q.k and q.tam then kk = q break end end
                            local c = A.v2Ctx()
                            if kk and c then local B = kk.p.m.PPart.CFrame * kk.cf:Inverse(); local js = {}; for i, q in ipairs(ek) do js[i] = {name = q.p.m.Name, worldCF = B * q.cf, zone = c.zone, keepServo = false, _m = q.p.m, _q = q} end
                                gotur(js); for _, j in ipairs(js) do if yerinde(j) then j._q.p.m = j._m; j._q.tam = true end end end
                            Y.is = nil; Y.sayfa = 3; takip() return
                        end
                        A.waitFor(function() return not SR.run end, 40); Y.R = nil
                        if GENV.MRLUK_HALT or SR.durB and not SR.eksik then log("ROBOT | kurarken durduruldu") return end
                        log("ROBOT | ucarak kurulamadi (" .. (SR.eksik and "servo yetmedi" or "kontrol alinamadi") .. "), parti parti deneniyor")
                    end
                end
                local B, w2, zone = yerBul(P); if not B then notify(w2) return end
                local js, t0 = {}, os.clock()
                for _, q in ipairs(P.it) do if q.p.reg and not q.rot then   -- blok zaten dogru yone bakiyorsa hic donmez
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
                if SR.tasi and not GENV.MRLUK_HALT then   -- once servoyla parti parti; gelmeyen Move Tool'a kalir
                    local hd = {}; for _, j in ipairs(js) do hd[j._m] = j.worldCF end
                    local r = SR.tasi(hd, "Robot"); local no = {}; for _, m in ipairs(r) do no[m] = true end
                    local k = {}; for _, j in ipairs(js) do if no[j._m] then k[#k + 1] = j end end
                    if SR.tasDur then log("ROBOT | tasirken DUR'a basildi"); Y.R = nil return end
                    if #k > 0 and not GENV.MRLUK_HALT then gotur(k) end
                else gotur(js) end
                local ye = {}
                for _, j in ipairs(js) do local m0 = j._q.p.m; if j._m ~= m0 then ye[m0] = j._m; eski[j._m] = eski[m0]; eski[m0] = nil; j._q.p.m = j._m end end
                for i, m in ipairs(Y.l) do Y.l[i] = ye[m] or m end
                local n = 0; for _, j in ipairs(js) do if yerinde(j) then j._q.tam = true; n = n + 1; pcall(function() j._m:SetAttribute("MRLUKRobot", true) end) end end
                Y.R = P
                log(string.format("ROBOT | %d/%d parca yerinde | puan %.2f, birim %.1f, ayrinti %d, bos %d | secili %d, artan %d, dev %d | %.1f sn", n, #js, P.puan, P.u, P.ay, P.bos, P.bilgi.n, P.art, P.buyuk, os.clock() - t0))
                if n < #js then local t = {}; for _, j in ipairs(js) do if not j._q.tam and #t < 8 then t[#t + 1] = j.name .. ":" .. j._q.yer end end log("ROBOT | yerine gelmeyen: " .. table.concat(t, ", ")); notify((#js - n) .. L(" par\u{00E7}a yerine gelmedi", " pieces did not move", " piezas no se movieron")) end
                if not GENV.MRLUK_HALT and n >= 6 then Y.is = nil; Y.gez = nil; Y.sayfa = 3; takip() end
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
                if #js == 0 then notify(L("Geri al\u{0131}nacak robot yok", "No robot to undo", "No hay robot que deshacer")) return end
                GENV.MRLUK_HALT = nil
                local k = js
                if SR.tasi then local hd = {}; for _, j in ipairs(js) do hd[j._m] = j.worldCF end; local no = {}; for _, m in ipairs(SR.tasi(hd, L("GER\u{0130} AL", "UNDO", "DESHACER"))) do no[m] = true end; k = {}; for _, j in ipairs(js) do if no[j._m] then k[#k + 1] = j end end end
                if #k > 0 and not GENV.MRLUK_HALT and not SR.tasDur then gotur(k) end
                local n = 0; for _, j in ipairs(js) do if yerinde(j) then n = n + 1; local eq = Y.eski[j._m]; pcall(function() local pp = j._m:FindFirstChild("PPart"); if pp then pp.CanCollide = (eq and eq.cc ~= nil) and eq.cc or true end end); Y.eski[j._m] = nil; pcall(function() j._m:SetAttribute("MRLUKRobot", nil) end) end end
                if n == #js then Y.R = nil; Y.eski = nil end
                log(string.format("ROBOT | eski yerine donen %d/%d", n, #js)); notify(L("Eski yerine d\u{00F6}nd\u{00FC}: ", "Moved back: ", "De vuelta: ") .. n .. " / " .. #js)
            end)
            if not ok then log("ROBOT HATASI (geri): " .. tostring(e)) end
            Y.is = nil; kutuCiz(); draw()
        end)
    end
    -- ===== PENCERE: ustte durum, 3 bolum (BLOK / SEKIL / OYNAT), altta her zaman ONIZLE - KUR - GERI AL =====
    local GRN, BLU, DRK, RED, PUR, ORG = C(45, 130, 75), C(50, 85, 140), C(42, 45, 56), C(120, 48, 48), C(96, 82, 200), C(190, 115, 30)
    local KOYU, YAZI2, SOL2 = C(28, 30, 38), C(190, 200, 215), C(140, 146, 162)
    Y.sayfa = Y.sayfa or 1
    -- sekil resimleri: # blok
    local RES = {
        {"..###..", "..#.#..", "#######", "#.###.#", "#.###.#", "..#.#..", "..#.#.."},
        {"..##..", "..##..", "######", "#.##.#", "#.##.#", "..##..", "..##..", "..##.."},
        {".........", "#.#.....#", "###.....#", "#########", "..#######", "..#.#.#.#", "..#.#.#.#"},
        {".###.....", ".#.#.....", "#####....", "..###...#", ".########", "..#####..", "...#.#...", "..##.##.."},
        {"..####..", ".#....#.", "#......#", "#......#", "#......#", ".#....#.", "..####.."},
        {"#######", "#.....#", "#.....#", "#.....#", "#.....#", "#.....#", "#######"},
        {"..#.#....", "#.#.#.#..", "#.#.#.#..", "#.#.#.#.#", "#######.#", "#########", "########.", ".######.."},
        {".####.", "##..##", "....##", "...##.", "..##..", "......", "..##.."}}
    Y.embed = function(w)
    local function el(cls, x, y, wd, h, sz, c, ust)
        local e = Instance.new(cls, ust or w); e.Position = UDim2.new(0, x, 0, y); e.Size = UDim2.new(0, wd, 0, h); e.Font = Enum.Font.GothamBold; e.TextSize = sz; e.TextColor3 = C(255, 255, 255); e.Text = ""; e.BorderSizePixel = 0; e.TextWrapped = true
        if c then e.BackgroundColor3 = c; A.corner(e, UDim.new(0, 7)) else e.BackgroundTransparency = 1; e.TextXAlignment = Enum.TextXAlignment.Left end
        return e
    end
    local function kut(x, y, wd, h, c, ust) local f = Instance.new("Frame", ust or w); f.Position = UDim2.new(0, x, 0, y); f.Size = UDim2.new(0, wd, 0, h); f.BorderSizePixel = 0; if c then f.BackgroundColor3 = c; A.corner(f, UDim.new(0, 7)) else f.BackgroundTransparency = 1 end return f end
    local function bt(x, y, wd, h, c, ust, fn, sz) local b = el("TextButton", x, y, wd, h, sz or 11, c, ust); b.AutoButtonColor = true; b.MouseButton1Click:Connect(function() task.spawn(fn) end) return b end
    kut(8, 4, 284, 50, KOYU)
    local st = el("TextLabel", 16, 6, 268, 46, 11); st.TextColor3 = YAZI2
    local function acik() return w.Visible and w.Parent.Visible end
    local function degis() if PV then Y.on() end draw() end
    local sy, stb = {}, {}
    for i = 1, 3 do sy[i] = kut(8, 92, 284, 230); stb[i] = bt(8 + (i - 1) * 96, 58, 92, 28, DRK, nil, function() Y.sayfa = i; draw() end, 12) end
    -- 1) BLOK
    local bH = bt(0, 0, 284, 44, BLU, sy[1], function() if not Y.is then Y.hepsi() end end, 14)
    local bS = bt(0, 52, 138, 36, DRK, sy[1], function() if not Y.is then secMod(not Y.pick) end end)
    local bX = bt(146, 52, 138, 36, DRK, sy[1], function() if not Y.is then Y.l = {}; onKapat(); kutuCiz(); draw() end end)
    local bT = bt(0, 96, 284, 28, DRK, sy[1], function() Y.yapi = not Y.yapi; draw() end)
    local nt = el("TextLabel", 6, 132, 272, 92, 11, nil, sy[1]); nt.TextColor3 = SOL2; nt.TextYAlignment = Enum.TextYAlignment.Top
    -- 2) SEKIL
    local kart = {}
    for i = 1, 8 do
        local x, y = (i - 1) % 4 * 72, math.floor((i - 1) / 4) * 71
        local b = bt(x, y, 68, 65, DRK, sy[2], function() if Y.is then return end Y.sekil = i; degis() end)
        local t = el("TextLabel", 0, 47, 68, 16, 9, nil, b); t.TextXAlignment = Enum.TextXAlignment.Center
        local g, q = RES[i], {}; local n, m = #g, #g[1]; local z = math.min(5, math.floor(40 / n))
        for a, l in ipairs(g) do local k = 1; while k <= m do if l:sub(k, k) == "#" then local e = k; while l:sub(e + 1, e + 1) == "#" do e = e + 1 end
            local f = Instance.new("Frame", b); f.BorderSizePixel = 0; f.Position = UDim2.new(0, math.floor(34 - m * z / 2) + (k - 1) * z, 0, math.floor(25 - n * z / 2) + (a - 1) * z); f.Size = UDim2.new(0, (e - k + 1) * z, 0, z); q[#q + 1] = f; k = e + 1 else k = k + 1 end end end
        kart[i] = {b = b, t = t, q = q}
    end
    local function satir(ust, y, fn)   -- baslik, < deger >
        local r = {}; r.k = kut(0, y, 284, 26, KOYU, ust); r.a = el("TextLabel", 10, 0, 92, 26, 11, nil, r.k); r.a.TextColor3 = SOL2
        r.v = el("TextLabel", 134, 0, 116, 26, 11, nil, r.k); r.v.TextXAlignment = Enum.TextXAlignment.Center
        r.e = bt(104, 2, 28, 22, PUR, r.k, function() if not Y.is then fn(-1) end end, 14); r.e.Text = "<"
        r.g = bt(252, 2, 28, 22, PUR, r.k, function() if not Y.is then fn(1) end end, 14); r.g.Text = ">"
        return r
    end
    local rB = satir(sy[2], 143, function(d) if Y.sekil == 1 then Y.kat = math.clamp(Y.kat + d, 0, 60) elseif Y.sekil == 5 or Y.sekil == 6 then Y.hkat = math.clamp(Y.hkat + d, 0, 5) end degis() end)
    local rS = satir(sy[2], 172, function(d) Y.sapka = (Y.sapka + d) % 5; degis() end)
    local rY = satir(sy[2], 201, function(d) Y.yuz = (Y.yuz - 1 + d) % 6 + 1; degis() end)
    -- 3) OYNAT
    local function sur() return Y.tk and SR.S and SR.S.drive end
    local function hazir(fn)   -- robot oynamiyorsa once baslat
        if Y.is then return end
        if Y.tk and SR.S and SR.S.follow then fn() return end
        if Y.tk and SR.S then SR.mode(true); fn() return end
        if Y.tk then return end
        takip(); if A.waitFor(function() return not Y.tk or SR.S and SR.S.follow end, 25) and Y.tk then task.wait(0.2); fn(); draw() end
    end
    local bF = bt(0, 0, 90, 36, GRN, sy[3], function()
        if Y.is then return end
        if Y.tk and Y.gez and not sur() then Y.gez = nil elseif Y.tk then if SR.S and SR.S.follow then SR.stop() elseif SR.S then Y.gez = nil; SR.mode(true) end else Y.gez = nil; takip() end draw()
    end)
    local bZ = bt(97, 0, 90, 36, GRN, sy[3], function() if Y.gez and Y.tk and not sur() then Y.gez = nil; draw() return end hazir(function() Y.orb = nil; Y.gez = true end); draw() end)
    local bD = bt(194, 0, 90, 36, BLU, sy[3], function()
        if Y.is then return end
        if Y.tk then if sur() then SR.stop() elseif SR.S then Y.gez = nil; Y.orb = nil; if not SR.arb and not (Y.R and Y.R.kat) then SR.arbAc() end SR.mode(false) end else Y.gez = nil; takip(true) end draw()
    end)
    local function orb(a) hazir(function() Y.orb = Y.orb ~= a and a or nil end); draw() end
    local bO1 = bt(0, 42, 90, 36, PUR, sy[3], function() orb("daire") end)
    local bO2 = bt(97, 42, 90, 36, PUR, sy[3], function() orb("kare") end)
    local bO3 = bt(194, 42, 90, 36, ORG, sy[3], function() hazir(function() Y.patla() end) end)
    -- hareketler 4 grupta, grupta 8
    local JG = {{"salla", "selam", "otur", "alkis", "zipla", "takla", "uyu", "kas"}, {"yumruk", "ikili", "aparkat", "tekme", "dontekme", "uctekme", "gard", "kombo"}, {"dans1", "dans2", "robdans", "floss", "dab", "breyk", "dalga", "halay"}, {"sinav", "mekik", "kos", "comel", "acma", "amut", "esne", "ileritakla"}}
    local JO = {el = {"e_salla", "e_yumruk", "e_begen", "e_baris", "e_isaret", "e_rock", "e_say", "e_gel"}, kel = {"k_suzul", "k_hizli", "k_tur", "k_yuksel", "k_varil", "k_kon", "k_dans", "k_selam"}}
    local function liste() local o = Y.R and Y.R.ozel or not Y.R and SEK[Y.sekil] and SEK[Y.sekil].ozel; return o and JO[o] or JG[Y.grup] end
    local jt, jb = {}, {}; Y.grup = Y.grup or 1
    for i = 1, 4 do jt[i] = bt((i - 1) * 72, 83, 68, 21, DRK, sy[3], function() Y.grup = i; draw() end, 10) end
    for i = 1, 8 do jb[i] = bt((i - 1) % 4 * 72, 108 + math.floor((i - 1) / 4) * 29, 68, 26, KOYU, sy[3], function() local a = liste()[i]; hazir(function() Y.orb = nil; Y.jest(a) end) end, 9) end
    local hb2 = {}
    for i = 1, 3 do hb2[i] = bt((i - 1) * 97, 42, 90, 36, PUR, sy[3], function() Y.stil = i; draw() end) end
    local ht = el("TextLabel", 6, 86, 272, 66, 11, nil, sy[3]); ht.TextColor3 = SOL2; ht.TextYAlignment = Enum.TextYAlignment.Top
    local rH = satir(sy[3], 170, function(d) Y.hiz = math.clamp(Y.hiz + d, 1, 4); draw() end)
    local rM = satir(sy[3], 199, function(d) Y.yer = (Y.yer - 1 + d) % 3 + 1; draw() end)
    -- ALT: hep ayni yerde
    local bO = bt(8, 332, 74, 38, BLU, nil, function() if not Y.is then Y.on(true) end end)
    local bG = bt(88, 332, 124, 38, GRN, nil, function() if not Y.is then Y.kur() end end, 14)
    local bE = bt(218, 332, 74, 38, RED, nil, function() Y.geri() end)
    draw = function()
        if not acik() then return end
        local n = #temizle()
        local im = table.concat({n, Y.kat, Y.sekil, Y.sapka, Y.yuz, Y.hkat, tostring(Y.l[1]), tostring(Y.l[n])}, "|")
        if Y.hes ~= im and n >= AZ and not Y.is and not Y.hesap then   -- hesap arkada, secim degisince
            Y.hesap = true
            task.spawn(function()
                task.wait(0.3)
                local ok, P, w2, bg = pcall(yap, Y.l)
                Y.hes = im; Y.hesap = nil
                Y.son = ok and {n = P and P.n, sv = P and P.sv, sap = P and P.sap, kat = P and P.kat and #P.kat, R = P and P.R, bilgi = P and P.bilgi or bg, w = not P and w2 or nil} or {w = L("Hesap hatas\u{0131}: ", "Calculation error: ", "Error de c\u{00E1}lculo: ") .. tostring(P)}
                if not ok then log("ROBOT HATASI (hesap): " .. tostring(P)) end
                draw()
            end)
        end
        local hb = n >= AZ and Y.son and Y.son.bilgi
        for i = 1, 3 do sy[i].Visible = Y.sayfa == i; stb[i].BackgroundColor3 = Y.sayfa == i and PUR or DRK end
        stb[1].Text = L("1  BLOK", "1  BLOCKS", "1  BLOQUES"); stb[2].Text = L("2  \u{015E}EK\u{0130}L", "2  SHAPE", "2  FORMA"); stb[3].Text = L("3  OYNAT", "3  PLAY", "3  JUGAR")
        st.Text = Y.is and L("Yap\u{0131}l\u{0131}yor...", "Building...", "Creando...") .. (Y.nk and " " .. Y.nk or "")
            or Y.tk and (not SR.S and L("Haz\u{0131}rlan\u{0131}yor...", "Getting ready...", "Preparando...") or sur() and L("Sen s\u{00FC}r\u{00FC}yorsun: W A S D", "You drive: W A S D", "Conduces: W A S D") or Y.R and Y.R.kat and L("Etraf\u{0131}nda d\u{00F6}n\u{00FC}yor", "Spinning around you", "Gira a tu alrededor")
                or Y.orb and L("Robot par\u{00E7}alar\u{0131} etraf\u{0131}nda d\u{00F6}n\u{00FC}yor. D\u{00FC}\u{011F}meye tekrar bas: robot olur", "Robot parts spin around you. Press again to turn back into a robot", "Las partes giran a tu alrededor. Pulsa otra vez: robot") or Y.gez and L("Robot kendi geziyor", "Robot walks on its own", "El robot pasea solo") or L("Robot seni taklit ediyor", "Robot copies you", "El robot te imita"))
            or Y.pick and L("Bloklar\u{0131}na t\u{0131}kla, tekrar t\u{0131}klarsan \u{00E7}\u{0131}kar", "Click your blocks, click again to remove", "Haz clic en tus bloques") .. " (" .. n .. ")"
            or n < AZ and L("\u{00D6}nce blok se\u{00E7}. Se\u{00E7}ili: ", "Select blocks first. Selected: ", "Primero elige bloques: ") .. n .. L(" (en az 6)", " (min 6)", " (m\u{00ED}n. 6)")
            or (Y.hesap or not Y.son) and L("Hesaplan\u{0131}yor... ", "Calculating... ", "Calculando... ") .. n
            or Y.son.w and n .. L(" blok se\u{00E7}ili\n", " blocks selected\n", " bloques elegidos\n") .. Y.son.w
            or n .. L(" bloktan ", " blocks, ", " bloques, ") .. Y.son.n .. L(" tanesi kullan\u{0131}l\u{0131}yor", " used", " usados") .. (Y.son.kat and "  \u{2022}  " .. Y.son.kat .. L(" kat", " layers", " capas") or "")
                .. "\n" .. (function() local g, v = math.min(Y.son.n or 6, 300), GENV.MRLUK_SERVOVAR(); return "Servo: " .. g .. L(" gerekir, sende ", " needed, you have ", " hacen falta, tienes ") .. v .. (v < g and (GENV.MRLUK_CARN("Servo")) < 1 and L(" (en az 1 servon olmal\u{0131})", " (you need at least 1)", " (necesitas al menos 1)") or v < g and L(" (INF v2 tamamlar)", " (INF v2 fills)", " (INF v2 completa)") or "") end)()
                .. (Y.sapka > 0 and Y.sekil < 5 and not Y.son.sap and "\n" .. L("\u{015E}apka i\u{00E7}in birka\u{00E7} blok daha koy", "Add a few more blocks for the hat", "Pon algunos bloques m\u{00E1}s para el sombrero") or "")
        if Y.sayfa == 1 then
            bH.Text = L("ARSAMDAK\u{0130} HEPS\u{0130}", "ALL ON MY PLOT", "TODO MI TERRENO")
            bS.Text = Y.pick and L("SE\u{00C7}\u{0130}M A\u{00C7}IK", "SELECTING", "ELIGIENDO") or L("TEK TEK SE\u{00C7}", "PICK BY HAND", "ELEGIR A MANO"); bS.BackgroundColor3 = Y.pick and ORG or DRK
            bX.Text = L("SE\u{00C7}\u{0130}M\u{0130} S\u{0130}L", "CLEAR", "QUITAR")
            bT.Text = Y.yapi and L("T\u{0131}klay\u{0131}nca: b\u{00FC}t\u{00FC}n yap\u{0131} se\u{00E7}ilir", "A click selects the whole build", "Un clic elige toda la construcci\u{00F3}n") or L("T\u{0131}klay\u{0131}nca: tek blok se\u{00E7}ilir", "A click selects one block", "Un clic elige un bloque")
            local ku = ""
            if hb and hb.bir then local k = 1; while hb.bir * k ^ 3 <= hb.n do k = k + 1 end; ku = "\n\n" .. L("Tam kusursuz noob: ", "Perfect noob: ", "Noob perfecto: ") .. (k > 1 and hb.bir * (k - 1) ^ 3 .. ", " or "") .. hb.bir * k ^ 3 .. L(" ya da ", " or ", " o ") .. hb.bir * (k + 1) ^ 3 .. L(" blok", " blocks", " bloques")
            else ku = "\n\n" .. L("Tam kusursuz noob: ayn\u{0131} boy 13, 104, 351 ya da 832 blok", "Perfect noob: 13, 104, 351 or 832 same-size blocks", "Noob perfecto: 13, 104, 351 u 832 bloques iguales") end
            nt.Text = L("Bloklar\u{0131}n boyuna ve rengine hi\u{00E7} dokunulmaz. Ne kadar \u{00E7}ok blok, o kadar b\u{00FC}y\u{00FC}k ve ayr\u{0131}nt\u{0131}l\u{0131}.", "Block sizes and colours never change. More blocks: bigger and more detailed.", "El tama\u{00F1}o y color no cambian. M\u{00E1}s bloques: m\u{00E1}s grande y detallado.") .. ku
        elseif Y.sayfa == 2 then
            local ad = {"NOOB", L("UZUN", "TALL", "ALTO"), L("K\u{00D6}PEK", "DOG", "PERRO"), L("D\u{0130}NOZOR", "DINO", "DINO"), L("HALKA", "RING", "ANILLO"), L("KARE", "SQUARE", "CUADRO"), L("EL", "HAND", "MANO"), L("S\u{00DC}RPR\u{0130}Z", "SURPRISE", "SORPRESA")}
            for i, k in ipairs(kart) do k.t.Text = ad[i]; k.b.BackgroundColor3 = Y.sekil == i and PUR or DRK; for _, f in ipairs(k.q) do f.BackgroundColor3 = Y.sekil == i and C(255, 214, 90) or C(150, 158, 178) end end
            local hal = Y.sekil == 5 or Y.sekil == 6
            rB.a.Text = hal and L("Kat say\u{0131}s\u{0131}", "Layers", "Capas") or L("B\u{00FC}y\u{00FC}kl\u{00FC}k", "Size", "Tama\u{00F1}o")
            local sb = hal or Y.sekil == 1; rB.e.Visible = sb; rB.g.Visible = sb
            rB.v.Text = hal and (Y.hkat == 0 and L("OTOMAT\u{0130}K", "AUTO", "AUTO") or tostring(Y.hkat)) or (Y.sekil > 1 or Y.kat == 0) and L("OTOMAT\u{0130}K", "AUTO", "AUTO") or Y.kat .. "x" .. (hb and hb.bir and "  (" .. hb.bir * Y.kat ^ 3 .. L(" blok)", " blocks)", " bloq.)") or "")
            for _, r in ipairs({rS, rY}) do r.k.Visible = Y.sekil < 5 end
            rS.a.Text = L("\u{015E}apka", "Hat", "Sombrero"); rS.v.Text = ({[0] = L("YOK", "NONE", "NO"), L("S\u{0130}L\u{0130}ND\u{0130}R", "TOP HAT", "COPA"), L("TA\u{00C7}", "CROWN", "CORONA"), L("PART\u{0130}", "PARTY", "FIESTA"), L("KEP", "CAP", "GORRA")})[Y.sapka]
            rY.a.Text = L("Y\u{00FC}z", "Face", "Cara"); rY.v.Text = ({L("G\u{00DC}LEN", "HAPPY", "FELIZ"), L("D\u{00DC}Z", "FLAT", "SERIO"), L("\u{00DC}ZG\u{00DC}N", "SAD", "TRISTE"), L("\u{015E}A\u{015E}KIN", "SURPRISED", "SORPRESA"), L("KIZGIN", "ANGRY", "ENFADO"), L("YOK", "NONE", "NO")})[Y.yuz]
        else
            local hal = Y.R and Y.R.kat or not Y.R and (Y.sekil == 5 or Y.sekil == 6); local oz = Y.R and Y.R.ozel or not Y.R and SEK[Y.sekil] and SEK[Y.sekil].ozel or nil
            local tkp = Y.tk and SR.S and SR.S.follow
            bF.Size = UDim2.new(0, hal and 138 or 90, 0, 36); bD.Size = bF.Size; bD.Position = UDim2.new(0, hal and 146 or 194, 0, 0)
            bF.Text = hal and L("BEN\u{0130}MLE D\u{00D6}N", "SPIN ON ME", "GIRAR") or L("BEN\u{0130} TAKL\u{0130}T", "COPY ME", "IM\u{00CD}TAME"); bF.BackgroundColor3 = tkp and not Y.gez and ORG or GRN
            bZ.Text = L("KEND\u{0130} GEZS\u{0130}N", "WALK ALONE", "PASEA SOLO"); bZ.BackgroundColor3 = tkp and Y.gez and ORG or GRN; bZ.Visible = not hal
            bD.Text = L("BEN S\u{00DC}REY\u{0130}M", "I DRIVE", "CONDUZCO"); bD.BackgroundColor3 = sur() and ORG or BLU
            bO1.Visible = not hal; bO2.Visible = not hal; bO3.Visible = not hal; bO3.Text = "? " .. L("S\u{00DC}RPR\u{0130}Z", "SURPRISE", "SORPRESA") .. " ?"; ht.Visible = hal and true or false; rM.k.Visible = not hal
            bO1.Text = L("DA\u{0130}RE OL", "CIRCLE", "C\u{00CD}RCULO"); bO1.BackgroundColor3 = Y.orb == "daire" and ORG or PUR
            bO2.Text = L("KARE OL", "SQUARE", "CUADRO"); bO2.BackgroundColor3 = Y.orb == "kare" and ORG or PUR
            local ja = {salla = L("EL SALLA", "WAVE", "SALUDA"), selam = L("SELAM", "BOW", "VENIA"), otur = L("OTUR", "SIT", "SENTAR"), alkis = L("ALKI\u{015E}", "CLAP", "APLAUDE"), zipla = L("ZIPLA", "JUMP", "SALTA"), takla = L("TAKLA", "FLIP", "PIRUETA"), uyu = L("UYU", "SLEEP", "DORMIR"), kas = L("KAS G\u{00D6}STER", "FLEX", "M\u{00DA}SCULO"),
                yumruk = L("YUMRUK", "PUNCH", "PU\u{00D1}O"), ikili = L("SER\u{0130} YUMRUK", "FAST PUNCH", "PU\u{00D1}OS"), aparkat = L("APARKAT", "UPPERCUT", "GANCHO"), tekme = L("TEKME", "KICK", "PATADA"), dontekme = L("D\u{00D6}NER TEKME", "SPIN KICK", "PATADA GIRO"), uctekme = L("U\u{00C7}AN TEKME", "FLY KICK", "PATADA VUELO"), gard = L("GARD AL", "GUARD", "GUARDIA"), kombo = L("KOMBO", "COMBO", "COMBO"),
                dans1 = L("DANS 1", "DANCE 1", "BAILE 1"), dans2 = L("DANS 2", "DANCE 2", "BAILE 2"), robdans = L("ROBOT DANSI", "ROBOT DANCE", "ROBOT"), floss = "FLOSS", dab = "DAB", breyk = L("BREAK", "BREAK", "BREAK"), dalga = L("DALGA", "ARM WAVE", "OLA"), halay = L("HALAY", "HALAY", "HALAY"),
                sinav = L("\u{015E}INAV", "PUSH-UP", "FLEXIONES"), mekik = L("MEK\u{0130}K", "SIT-UP", "ABDOMEN"), kos = L("YER\u{0130}NDE KO\u{015E}", "RUN", "CORRER"), comel = L("\u{00C7}\u{00D6}MEL KALK", "SQUAT", "SENTADILLA"), acma = L("A\u{00C7} KAPA", "JACKS", "TIJERAS"), amut = L("AMUDA KALK", "HANDSTAND", "PINO"), esne = L("ESNE", "STRETCH", "ESTIRAR"), ileritakla = L("\u{0130}LER\u{0130} TAKLA", "FRONT FLIP", "MORTAL")}
            for a, x in pairs({e_salla = L("SALLA", "WAVE", "SALUDA"), e_yumruk = L("YUMRUK", "FIST", "PU\u{00D1}O"), e_begen = L("BE\u{011E}EN", "LIKE", "ME GUSTA"), e_baris = L("BARI\u{015E}", "PEACE", "PAZ"), e_isaret = L("\u{0130}\u{015E}ARET ET", "POINT", "SE\u{00D1}ALA"), e_rock = "ROCK", e_say = L("5'E KADAR SAY", "COUNT TO 5", "CUENTA"), e_gel = L("GEL GEL", "COME HERE", "VEN"),
                k_suzul = L("S\u{00DC}Z\u{00DC}L", "GLIDE", "PLANEA"), k_hizli = L("HIZLI \u{00C7}IRP", "FAST FLAP", "ALETEA"), k_tur = L("ETRAFIMDA U\u{00C7}", "CIRCLE ME", "RODEAME"), k_yuksel = L("Y\u{00DC}KSEL", "FLY HIGH", "SUBE"), k_varil = L("HAVADA TAKLA", "BARREL ROLL", "TONEL"), k_kon = L("YERE KON", "LAND", "ATERRIZA"), k_dans = L("DANS", "DANCE", "BAILA"), k_selam = L("SELAM", "BOW", "VENIA")}) do ja[a] = x end
            local ga = {L("TEMEL", "BASIC", "B\u{00C1}SICO"), L("D\u{00D6}V\u{00DC}\u{015E}", "FIGHT", "LUCHA"), L("DANS", "DANCE", "BAILE"), L("SPOR", "SPORT", "DEPORTE")}
            for i, b in ipairs(jt) do b.Visible = not hal and not oz; b.Text = ga[i]; b.BackgroundColor3 = Y.grup == i and PUR or DRK end
            for i, b in ipairs(jb) do local a = liste()[i]; b.Position = UDim2.new(0, (i - 1) % 4 * 72, 0, (oz and 88 or 108) + math.floor((i - 1) / 4) * (oz and 37 or 29)); b.Size = UDim2.new(0, 68, 0, oz and 32 or 26); b.Visible = not hal; b.Text = ja[a]; b.BackgroundColor3 = Y.jad == a and ORG or DRK end
            local ha = {L("B\u{0130}RL\u{0130}KTE", "TOGETHER", "JUNTOS"), L("TERS TERS", "OPPOSITE", "AL REV\u{00C9}S"), "ATOM"}
            for i, b in ipairs(hb2) do b.Visible = hal and true or false; b.Text = ha[i]; b.BackgroundColor3 = Y.stil == i and ORG or PUR end
            ht.Text = L("Katlar ayr\u{0131} ayr\u{0131} d\u{00F6}ner. ATOM: katlar e\u{011F}ilip i\u{00E7} i\u{00E7}e d\u{00F6}ner. En az 2 kat olunca belli olur; kat say\u{0131}s\u{0131} \u{015E}EK\u{0130}L b\u{00F6}l\u{00FC}m\u{00FC}nde.", "Layers spin separately. ATOM tilts them through each other. Needs 2 or more layers; set them in SHAPE.", "Las capas giran por separado. ATOM las inclina. Hacen falta 2 capas o m\u{00E1}s; se eligen en FORMA.")
            rH.a.Text = L("D\u{00F6}nme h\u{0131}z\u{0131}", "Spin speed", "Velocidad"); rH.v.Text = ({L("YAVA\u{015E}", "SLOW", "LENTA"), L("NORMAL", "NORMAL", "NORMAL"), L("HIZLI", "FAST", "R\u{00C1}PIDA"), L("\u{00C7}OK HIZLI", "VERY FAST", "MUY R\u{00C1}PIDA")})[Y.hiz]
            rM.a.Text = L("Nerede dursun", "Position", "Lugar"); rM.v.Text = Y.yer == 1 and L("YANIMDA", "NEXT TO ME", "A MI LADO") or Y.yer == 2 and L("ARKAMDA", "BEHIND ME", "DETR\u{00C1}S") or L("\u{0130}\u{00C7}\u{0130}NDEY\u{0130}M", "I AM INSIDE", "ESTOY DENTRO")
        end
        bO.Text = L("\u{00D6}N\u{0130}ZLE", "PREVIEW", "VER"); bO.BackgroundColor3 = PV and ORG or BLU
        bG.Text = Y.is and "..." or Y.R and Y.R.sekil ~= Y.sekil and L("BUNA D\u{00D6}N\u{00DC}\u{015E}", "TURN INTO THIS", "TRANSFORMAR") or L("KUR", "BUILD", "CREAR")
        bE.Text = L("GER\u{0130} AL", "UNDO", "DESHACER")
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
    task.spawn(GENV.MRLUK_NEED, "Surus")
    end
end
return true
-- SON Robot
