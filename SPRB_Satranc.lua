-- SPRB_Satranc surum=1 api=1
-- Placer bunu kendisi indirir ve calistirir; tek basina calismaz
local A = ...
if type(A) ~= "table" or A.api ~= 1 then return end
local GENV, LP, gui, log, notify, corner = A.GENV, A.LP, A.gui, A.log, A.notify, A.corner
local D, L_ = A.X.D, A.X.L
local R_ = D.arac
if not R_ then error("SPRB_Labirent eski: yenisi gerekli") end
local yapi, rng, RX, RY, RZ, disk, silx, serit, ton, dikit, kemik, kafatasi, NE, PO, IB, WB, GB, OB, SB, KB, KY, MT, AC, KZ, SR_, SY, KEM = R_.yapi, R_.rng, R_.RX, R_.RY, R_.RZ, R_.disk, R_.silx, R_.serit, R_.ton, R_.dikit, R_.kemik, R_.kafatasi, R_.NE, R_.PO, R_.IB, R_.WB, R_.GB, R_.OB, R_.SB, R_.KB, R_.KY, R_.MT, R_.AC, R_.KZ, R_.SR, R_.SY, R_.KEM
do
    -- ===== SATRANC MOTORU: butun kurallar (rok, gecerken alma, terfi, sah, mat, pat, tekrar, 50 hamle). Kareler 1..64: (satir - 1) * 8 + sutun =====
    -- tas: beyaz 1 piyon 2 at 3 fil 4 kale 5 vezir 6 sah; siyah ayni + 8
    local AT = {{1, 2}, {2, 1}, {2, -1}, {1, -2}, {-1, -2}, {-2, -1}, {-2, 1}, {-1, 2}}
    local CAP, DUZ = {{1, 1}, {1, -1}, {-1, 1}, {-1, -1}}, {{1, 0}, {-1, 0}, {0, 1}, {0, -1}}
    local HEP = {CAP[1], CAP[2], CAP[3], CAP[4], DUZ[1], DUZ[2], DUZ[3], DUZ[4]}
    -- her kareden isinlar ve adimlar onceden hesaplanir
    local RY_, AD_, SD_ = {}, {}, {}
    for s = 1, 64 do
        local x, y = (s - 1) % 8, math.floor((s - 1) / 8); RY_[s] = {}; AD_[s] = {}; SD_[s] = {}
        for i, d in ipairs(HEP) do local l, a, b = {}, x + d[1], y + d[2]; while a >= 0 and a < 8 and b >= 0 and b < 8 do l[#l + 1] = b * 8 + a + 1; a = a + d[1]; b = b + d[2] end; RY_[s][i] = l; if l[1] then SD_[s][#SD_[s] + 1] = l[1] end end
        for _, d in ipairs(AT) do local a, b = x + d[1], y + d[2]; if a >= 0 and a < 8 and b >= 0 and b < 8 then AD_[s][#AD_[s] + 1] = b * 8 + a + 1 end end
    end
    local MO = {}
    MO.yeni = function(fen)
        local S = {b = {}, w = true, c = 0, ep = 0, h = 0, ks = {0, 0}}   -- c: rok haklari 1 K 2 Q 4 k 8 q; ks: sahlarin karesi (beyaz, siyah)
        fen = fen or "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
        local p, t, c, e, h = fen:match("^(%S+) (%S+) (%S+) (%S+) ?(%d*)")
        for s = 1, 64 do S.b[s] = 0 end
        local x, y = 0, 7; local HR = {P = 1, N = 2, B = 3, R = 4, Q = 5, K = 6}
        for ch in p:gmatch(".") do
            if ch == "/" then y = y - 1; x = 0 elseif tonumber(ch) then x = x + tonumber(ch)
            else local u = ch:upper(); local k = HR[u] + (u == ch and 0 or 8); S.b[y * 8 + x + 1] = k; if u == "K" then S.ks[u == ch and 1 or 2] = y * 8 + x + 1 end; x = x + 1 end
        end
        S.w = t == "w"; for i, q in ipairs({"K", "Q", "k", "q"}) do if c:find(q, 1, true) then S.c = S.c + 2 ^ (i - 1) end end
        if e ~= "-" then S.ep = (tonumber(e:sub(2, 2)) - 1) * 8 + e:byte(1) - 96 end
        S.h = tonumber(h) or 0
        return S
    end
    -- s karesi, beyaz (w) taslarin saldirisi altinda mi
    local function saldiri(b, s, w)
        local o = w and 0 or 8
        for _, q in ipairs(AD_[s]) do if b[q] == 2 + o then return true end end
        for _, q in ipairs(SD_[s]) do if b[q] == 6 + o then return true end end
        local R = RY_[s]
        for i = 1, 8 do for _, q in ipairs(R[i]) do local t = b[q]; if t ~= 0 then if t == 5 + o or t == (i <= 4 and 3 or 4) + o then return true end break end end end
        local x = (s - 1) % 8; local d = w and -8 or 8   -- beyaz piyon alttan vurur
        if x > 0 then local q = s + d - 1; if q >= 1 and q <= 64 and b[q] == 1 + o then return true end end
        if x < 7 then local q = s + d + 1; if q >= 1 and q <= 64 and b[q] == 1 + o then return true end end
        return false
    end
    MO.saldiri = saldiri
    MO.sahta = function(S, w) return saldiri(S.b, S.ks[w and 1 or 2], not w) end
    -- hamle: {nereden, nereye, ozel} ozel: 1 gecerken alma, 2 kisa rok, 3 uzun rok, 4 iki kare, 5 terfi
    local function hamleler(S, sadeceAl)
        local b, w, l = S.b, S.w, {}
        local o = w and 0 or 8
        for s = 1, 64 do local t = b[s]
            if t ~= 0 and (t < 8) == w then
                t = t - o
                if t == 1 then
                    local d, y, x = w and 8 or -8, math.floor((s - 1) / 8), (s - 1) % 8; local son = w and 6 or 1; local q = s + d
                    if b[q] == 0 and (not sadeceAl or y == son) then l[#l + 1] = {s, q, y == son and 5 or 0}; if y == (w and 1 or 6) and b[q + d] == 0 and not sadeceAl then l[#l + 1] = {s, q + d, 4} end end
                    for e = -1, 1, 2 do if x + e >= 0 and x + e < 8 then local r = q + e; local v = b[r]; if v ~= 0 and (v < 8) ~= w then l[#l + 1] = {s, r, y == son and 5 or 0} elseif r == S.ep and v == 0 then l[#l + 1] = {s, r, 1} end end end
                elseif t == 2 or t == 6 then
                    for _, q in ipairs(t == 2 and AD_[s] or SD_[s]) do local v = b[q]; if v == 0 and not sadeceAl or v ~= 0 and (v < 8) ~= w then l[#l + 1] = {s, q, 0} end end
                    if t == 6 and not sadeceAl and S.c > 0 then
                        local k, u = w and 1 or 4, w and 2 or 8
                        if s == (w and 5 or 61) and not saldiri(b, s, not w) then
                            if bit32.btest(S.c, k) and b[s + 1] == 0 and b[s + 2] == 0 and b[s + 3] == 4 + o and not saldiri(b, s + 1, not w) then l[#l + 1] = {s, s + 2, 2} end
                            if bit32.btest(S.c, u) and b[s - 1] == 0 and b[s - 2] == 0 and b[s - 3] == 0 and b[s - 4] == 4 + o and not saldiri(b, s - 1, not w) then l[#l + 1] = {s, s - 2, 3} end
                        end
                    end
                else
                    local R = RY_[s]
                    for i = t == 4 and 5 or 1, t == 3 and 4 or 8 do for _, q in ipairs(R[i]) do local v = b[q]; if v == 0 then if not sadeceAl then l[#l + 1] = {s, q, 0} end else if (v < 8) ~= w then l[#l + 1] = {s, q, 0} end break end end end
                end
            end
        end
        return l
    end
    local HK = {[1] = 2, [8] = 1, [5] = 3, [57] = 8, [64] = 4, [61] = 12}
    -- hamleyi yap; donus: geri alma bilgisi. m[4]: terfi tasi (yoksa vezir)
    MO.yap = function(S, m)
        local b, a, n, z, w = S.b, m[1], m[2], m[3], S.w; local t, v = b[a], b[n]; local g = {S.c, S.ep, S.h, t, v}
        b[a] = 0; b[n] = t; S.ep = 0; S.h = S.h + 1
        if z == 1 then b[n + (w and -8 or 8)] = 0 elseif z == 2 then b[n - 1] = b[n + 1]; b[n + 1] = 0 elseif z == 3 then b[n + 1] = b[n - 2]; b[n - 2] = 0 elseif z == 4 then S.ep = (a + n) / 2 elseif z == 5 then b[n] = (m[4] or 5) + (w and 0 or 8) end
        if t == 6 or t == 14 then S.ks[w and 1 or 2] = n end
        if t == 1 or t == 9 or v ~= 0 then S.h = 0 end
        if S.c > 0 then if HK[a] then S.c = bit32.band(S.c, 15 - HK[a]) end; if HK[n] then S.c = bit32.band(S.c, 15 - HK[n]) end end
        S.w = not w
        return g
    end
    MO.geri = function(S, m, g)
        local b, a, n, z = S.b, m[1], m[2], m[3]; S.w = not S.w; local w = S.w
        b[a] = g[4]; b[n] = g[5]; S.c, S.ep, S.h = g[1], g[2], g[3]
        if z == 1 then b[n + (w and -8 or 8)] = w and 9 or 1 elseif z == 2 then b[n + 1] = b[n - 1]; b[n - 1] = 0 elseif z == 3 then b[n - 2] = b[n + 1]; b[n + 1] = 0 end
        if g[4] == 6 or g[4] == 14 then S.ks[w and 1 or 2] = a end
    end
    MO.legal = function(S)
        local r, w = {}, S.w
        for _, m in ipairs(hamleler(S)) do local g = MO.yap(S, m); if not saldiri(S.b, S.ks[w and 1 or 2], not w) then r[#r + 1] = m end; MO.geri(S, m, g) end
        return r
    end
    MO.anahtar = function(S) return table.concat(S.b, ",") .. (S.w and "w" or "b") .. S.c .. "/" .. S.ep end
    -- bitti mi: "mat", "pat", "50", "tekrar", "tas" (yetersiz tas) ya da nil
    MO.durum = function(S, L, say)
        if #L == 0 then return MO.sahta(S, S.w) and "mat" or "pat" end
        if S.h >= 100 then return "50" end
        if say and say >= 3 then return "tekrar" end
        local n, kucuk = 0, 0; for s = 1, 64 do local t = S.b[s] % 8; if t ~= 0 and t ~= 6 then n = n + 1; if t == 2 or t == 3 then kucuk = kucuk + 1 end end end
        if n == 0 or (n == 1 and kucuk == 1) then return "tas" end
    end
    -- BILGISAYAR: tas degeri + yer; negamax, alma aramasi. dn: en fazla derinlik, sn: sure siniri
    local DG = {100, 320, 335, 500, 900, 20000}
    local YER = {{}, {}, {}, {}, {}, {}}
    for s = 1, 64 do local x, y = (s - 1) % 8, math.floor((s - 1) / 8); local ox, oy = 3.5 - math.abs(x - 3.5), 3.5 - math.abs(y - 3.5)
        YER[1][s] = y == 0 and 0 or (y * y * 1.6 + (ox > 2 and (y == 3 or y == 2 or y == 4) and 14 or 0) - (ox > 2 and y == 1 and 10 or 0)); YER[2][s] = (ox + oy) * 9 - 28 - (y == 0 and 10 or 0); YER[3][s] = (ox + oy) * 5 - 12 - (y == 0 and 10 or 0); YER[4][s] = y == 6 and 14 or (y == 0 and ox * 3 or 0); YER[5][s] = (ox + oy) * 2 - 6; YER[6][s] = y == 0 and (ox < 2 and 22 or -4) or -14 * y
    end
    local function puan(S)
        local v, b, ag = 0, S.b, 0
        for s = 1, 64 do local t = b[s]; if t ~= 0 then local k = t % 8; if k ~= 6 and k ~= 1 then ag = ag + DG[k] end end end
        for s = 1, 64 do local t = b[s]; if t ~= 0 then
            if t < 8 then v = v + DG[t] + (t == 6 and ag < 2600 and YER[2][s] or YER[t][s]) else local q = 65 - s; q = (7 - math.floor((s - 1) / 8)) * 8 + (s - 1) % 8 + 1; v = v - DG[t - 8] - (t == 14 and ag < 2600 and YER[2][q] or YER[t - 8][q]) end
        end end
        return S.w and v or -v
    end
    MO.puan = puan
    MO.dusun = function(S, dn, sn, yield)
        local t0, son, dugum = os.clock(), os.clock(), 0; local bitti = false
        local function bak() dugum = dugum + 1; if dugum % 128 == 0 then local n = os.clock(); if n - t0 > sn then bitti = true elseif yield and n - son > 0.006 then yield(); son = os.clock(); end end end
        local function sirala(l) for _, m in ipairs(l) do local v = S.b[m[2]] % 8; m.s = (v > 0 and DG[v] * 10 - DG[S.b[m[1]] % 8] or 0) + (m[3] == 5 and 8000 or 0) + (m.ilk and 1e6 or 0) end table.sort(l, function(a, c) return a.s > c.s end) return l end
        local function al(a, be, d)   -- sakin degerlendirme: sadece almalar
            bak(); local v = puan(S); if v >= be or d <= 0 then return v end if v > a then a = v end
            for _, m in ipairs(sirala(hamleler(S, true))) do
                local w = S.w; local g = MO.yap(S, m)
                if not saldiri(S.b, S.ks[w and 1 or 2], not w) then local p = -al(-be, -a, d - 1); MO.geri(S, m, g); if bitti then return a end; if p >= be then return p end if p > a then a = p end else MO.geri(S, m, g) end
            end
            return a
        end
        local function ara(d, a, be, ply)
            if d <= 0 then return al(a, be, 6) end
            bak(); if bitti then return a end
            local var, w = false, S.w
            for _, m in ipairs(sirala(hamleler(S))) do
                local g = MO.yap(S, m)
                if not saldiri(S.b, S.ks[w and 1 or 2], not w) then
                    var = true; local p = -ara(d - 1, -be, -a, ply + 1); MO.geri(S, m, g)
                    if bitti then return a end
                    if p >= be then return p end if p > a then a = p end
                else MO.geri(S, m, g) end
            end
            if not var then return MO.sahta(S, w) and -30000 + ply or 0 end
            return a
        end
        local L = MO.legal(S); if #L == 0 then return nil end
        for i = #L, 2, -1 do local j = math.random(1, i); L[i], L[j] = L[j], L[i] end
        local iyi, ip = L[1], nil
        for d = 1, dn do
            local a, b2 = -1e6, nil
            for _, m in ipairs(sirala(L)) do local g = MO.yap(S, m); local p = -ara(d - 1, -1e6, -a, 1); MO.geri(S, m, g); if bitti then break end; if p > a then a, b2 = p, m end end
            if b2 and not bitti then for _, m in ipairs(L) do m.ilk = m == b2 end; iyi, ip = b2, a elseif b2 and a > (ip or -1e6) then iyi, ip = b2, a end
            if bitti or (ip and ip > 29000) then break end
        end
        return iyi, ip, dugum
    end
    MO.ad = function(s) return string.char(97 + (s - 1) % 8) .. (math.floor((s - 1) / 8) + 1) end
    -- ===== DEV TAHTA: 8 x 8 kare (14 stud), 32 tas + 4 yedek vezir. Zemin y = 0 tahtanin ustu =====
    local KR = 14
    local BYZ, SYH = {{238, 230, 208}, {214, 204, 178}, {232, 188, 74}, {90, 200, 255}}, {{58, 50, 72}, {40, 34, 52}, {150, 156, 176}, {255, 70, 90}}   -- govde, koyu, metal, parlak
    local AK, KK = {222, 212, 188}, {84, 58, 44}   -- acik / koyu kare
    local CAK, CKK = {150, 132, 96}, {58, 38, 28}   -- kare cercevesi (sonuk)
    local function yer(s) return ((s - 1) % 8 - 3.5) * KR, (3.5 - math.floor((s - 1) / 8)) * KR end   -- beyaz +z tarafinda
    -- tas ciz: yerel merkez 0,0; yuzu -z (beyaz), siyah 180 derece
    local function tasCiz(Y, k, t, C)
        local function o8(y, w, h, c, n) Y.add(0, y, 0, w, h, w, c, nil, {k = k, n = n}); Y.add(0, y, 0, w, h, w, c, RY(45), {k = k, n = n}) end   -- sekizgen halka
        local function b(x, y, z, a, h, d, c, r, n) Y.add(x, y, z, a, h, d, c, r, {k = k, n = n}) end
        local g, d, m, p = C[1], C[2], C[3], C[4]
        if t == 1 then
            o8(0.7, 5.4, 1.2, d); o8(1.55, 4.4, 0.6, m); o8(3.6, 2.7, 3.8, g); o8(5.8, 3.7, 0.7, m); b(0, 7.6, 0, 3, 3, 3, g, RY(22)); b(0, 7.6, 0, 3, 3, 3, g, RY(67) * RX(45)); b(0, 7.7, -1.6, 1.7, 0.5, 0.4, p, nil, NE)
        elseif t == 4 then
            o8(0.8, 6.6, 1.5, d); o8(1.9, 5.6, 0.8, m); o8(6.2, 4.3, 8, g); o8(10.5, 5.8, 1, m); o8(11.7, 5.4, 1.6, g)
            for i = 0, 3 do local v = RY(i * 90) * Vector3.new(0, 0, 2.7); b(v.X, 13.3, v.Z, 1.9, 1.8, 1.5, g, RY(i * 90)); v = RY(i * 90 + 45) * Vector3.new(0, 0, 3); b(v.X, 13.1, v.Z, 1.2, 1.4, 1.2, d, RY(i * 90 + 45)) end
            b(0, 6.4, -2.75, 1.2, 2.6, 0.4, p, nil, NE); b(0, 3.4, -2.8, 2, 2.6, 0.5, d)
        elseif t == 2 then
            o8(0.8, 6.6, 1.5, d); o8(1.9, 5.6, 0.8, m); b(0, 4.4, 0.6, 4.2, 4.6, 5, g, RX(-6)); b(0, 8.2, 0.8, 3.6, 5.6, 4.4, g, RX(-16)); b(0, 11.8, -0.4, 3.2, 4.4, 4.2, g, RX(10)); b(0, 11.6, -3.4, 2.6, 3, 4.4, g, RX(16)); b(0, 10.7, -5.2, 2.8, 2.4, 1.6, d, RX(16))
            for _, s in ipairs({1, -1}) do b(s * 1, 14.8, 0.4, 0.8, 2.4, 1, g, RZ(s * -10)); b(s * 1.45, 12.6, -2.6, 0.4, 0.8, 1, p, nil, NE); b(s * 1.4, 10.8, -3, 0.3, 0.5, 5, m, RX(16)) end
            for i = 0, 3 do b(0, 13.8 - i * 2.4, 2.1 + i * 0.6, 1.2, 2.8, 1.8, m, RX(-20 - i * 4)) end b(0, 14.6, -1.2, 1.6, 1.2, 1.2, m)
        elseif t == 3 then
            o8(0.8, 6.4, 1.5, d); o8(1.9, 5.2, 0.8, m); o8(4.2, 3.6, 4, g); o8(7.6, 2.8, 3, g); o8(9.4, 4.6, 0.8, m); o8(11.6, 3.8, 3.6, g); o8(13.9, 2.7, 1.6, g); o8(15.2, 1.5, 1.2, g); b(0, 16.4, 0, 1.3, 1.3, 1.3, p, RX(45) * RZ(45), NE); b(0.9, 12.6, -1.5, 0.6, 3.6, 1.6, d, RZ(-32)); b(0, 6, -2, 1.1, 2.6, 0.4, m, RZ(45))
        elseif t == 5 then
            o8(0.9, 7, 1.7, d); o8(2.1, 5.8, 0.9, m); o8(4.6, 4.2, 4.2, g); o8(8.4, 3.2, 3.6, g); o8(10.6, 4.9, 0.8, m); o8(12.6, 3.7, 3.2, g); o8(14.6, 5, 0.9, m)
            for i = 0, 7 do local v = RY(i * 45) * Vector3.new(0, 0, 2.2); b(v.X, 16, v.Z, 0.9, 2.6, 0.9, i % 2 == 0 and m or g, RY(i * 45) * RX(16)) end b(0, 17, 0, 1.9, 1.9, 1.9, p, RX(45) * RZ(45), NE); b(0, 13, -1.95, 2, 0.6, 0.4, p, nil, NE); b(0, 6.4, -2.3, 1.3, 1.3, 0.5, p, RZ(45), NE)
        else
            o8(0.9, 7.4, 1.8, d); o8(2.2, 6.2, 1, m); o8(5, 4.6, 4.8, g); o8(9.2, 3.6, 3.8, g); o8(11.6, 5.4, 0.9, m); o8(14, 4.2, 4, g); o8(16.4, 5.4, 1, m); o8(17.4, 4, 1.2, g); b(0, 20.2, 0, 1, 4.6, 1, m); b(0, 20.8, 0, 3.4, 1, 1, m); b(0, 20.8, 0, 1.3, 1.3, 1.3, p, RZ(45), NE)
            for _, s in ipairs({1, -1}) do b(s * 0.9, 14.6, -2.2, 0.9, 0.5, 0.4, p, nil, NE); b(s * 2.7, 9, 0, 0.6, 5.6, 2.6, m, RZ(s * 8)) end b(0, 7.4, -2.5, 1.5, 3.4, 0.5, m); b(0, 8, -2.8, 0.6, 1.8, 0.3, p, nil, NE)
        end
    end
    D.uretici.satranc = function(tohum)
        local Y = yapi(); local P = {oy = "Satranc", tas = {}, cer = {}, yedek = {[true] = {}, [false] = {}}, KR = KR, tohum = tohum}
        local TS, T2, AU = {74, 66, 84}, {56, 50, 66}, {232, 188, 74}
        -- kaide: ici bos (yedek vezirler icinde), basamakli
        for i, e in ipairs({{96}, {104}}) do local h, y = e[1], -1.4 - (i - 1) * 10 - 5
            for _, s in ipairs({1, -1}) do Y.add(s * (h - 1.5), y, 0, 3, 10, 2 * h, i == 1 and TS or T2, nil, {n = "MarbleBlock"}); Y.add(0, y, s * (h - 1.5), 2 * h - 6, 10, 3, i == 1 and TS or T2, nil, {n = "MarbleBlock"}); Y.add(s * (h - 0.6), y + 4.7, 0, 2.2, 0.8, 2 * h + 0.6, AU); Y.add(0, y + 4.7, s * (h - 0.6), 2 * h - 3.4, 0.8, 2.2, AU) end end
        for a = 0, 1 do for c = 0, 1 do Y.add(-52 + a * 104, -21.8, -52 + c * 104, 104, 0.8, 104, {46, 42, 54}) end end   -- alt taban
        for _, s in ipairs({1, -1}) do   -- teras: yenen taslar, tahtlar, kuleler burada
            for _, q in ipairs({1, -1}) do Y.add(s * 83, -1.9, q * 48, 26, 1, 96, {92, 84, 104}, nil, {n = "MarbleBlock"}); Y.add(q * 35, -1.9, s * 83, 70, 1, 26, {92, 84, 104}, nil, {n = "MarbleBlock"}); Y.add(q * 99.5, -11.6, s * 50, 8, 0.8, 100, {66, 58, 76}); Y.add(s * 48, -11.6, q * 99.5, 96, 0.8, 8, {66, 58, 76}) end
            for i = 0, 7 do for q = 0, 1 do Y.add(s * (77 + q * 11), -1.3, (i - 3.5) * 11, 8.4, 0.3, 8.4, s == 1 and BYZ[2] or SYH[1], RY(45)) end end
            Y.add(s * 95, 0.6, 0, 1.2, 4, 191, AU); for _, q in ipairs({1, -1}) do Y.add(q * 55, 0.6, s * 95, 80, 4, 1.2, AU) end
        end
        for _, s in ipairs({1, -1}) do   -- merdivenler
            for i = 0, 15 do Y.add(0, -21.4 + (i + 1) * 0.625, s * (127.6 - i * 2.05), 26, (i + 1) * 1.25, 2.1, i % 2 == 0 and TS or T2, nil, {n = "MarbleBlock"}) end
            for _, q in ipairs({1, -1}) do Y.add(q * 14.2, -9, s * 112, 2, 3, 38.4, AU, RX(s * 31.4)); Y.add(q * 14.2, -14.4, s * 130, 4, 14, 4, T2, nil, {n = "MarbleBlock"}); Y.add(q * 14.2, -5.6, s * 130, 3, 3, 3, s == 1 and BYZ[4] or SYH[4], RY(45) * RX(45), {n = NE}) end
        end
        -- tahta zemini + kenar
        for a = 0, 1 do for c = 0, 1 do Y.add(-28 + a * 56, -0.9, -28 + c * 56, 56, 1, 56, {52, 38, 32}) end end
        for _, s in ipairs({1, -1}) do Y.add(s * 63.5, -0.7, 0, 13, 1.4, 140, {60, 42, 34}, nil, {n = "WoodBlock"}); Y.add(0, -0.7, s * 63.5, 114, 1.4, 13, {60, 42, 34}, nil, {n = "WoodBlock"}); Y.add(s * 57, 0.2, 0, 0.8, 0.8, 114.8, AU); Y.add(0, 0.2, s * 57, 113.2, 0.8, 0.8, AU); Y.add(s * 69.4, 0.6, 0, 1.4, 1.6, 140.2, AU); Y.add(0, 0.6, s * 69.4, 137.4, 1.6, 1.4, AU) end
        for s = 1, 64 do local x, z = yer(s); local ac = ((s - 1) % 8 + math.floor((s - 1) / 8)) % 2 == 1
            Y.add(x, -0.2, z, KR - 0.3, 0.4, KR - 0.3, ac and CAK or CKK, nil, {n = NE}); P.cer[s] = #Y.b
            Y.add(x, -0.05, z, KR - 2, 0.5, KR - 2, ac and AK or KK, nil, {n = ac and "MarbleBlock" or "WoodBlock"})
        end
        -- harf ve rakamlar (7 parcali)
        local SEG = {{0, 1}, {1, 0.5}, {1, -0.5}, {0, -1}, {-1, -0.5}, {-1, 0.5}, {0, 0}}
        local HR = {A = {1, 2, 3, 5, 6, 7}, B = {3, 4, 5, 6, 7}, C = {1, 4, 5, 6}, D = {2, 3, 4, 5, 7}, E = {1, 4, 5, 6, 7}, F = {1, 5, 6, 7}, G = {1, 3, 4, 5, 6}, H = {2, 3, 5, 6, 7}, ["1"] = {2, 3}, ["2"] = {1, 2, 7, 5, 4}, ["3"] = {1, 2, 7, 3, 4}, ["4"] = {6, 7, 2, 3}, ["5"] = {1, 6, 7, 3, 4}, ["6"] = {1, 6, 7, 3, 4, 5}, ["7"] = {1, 2, 3}, ["8"] = {1, 2, 3, 4, 5, 6, 7}}
        local function harf(x, z, ch, r) local T0 = Y.T; Y.T = CFrame.new(x, 0.1, z) * RY(r) * RX(-90); for _, q in ipairs(HR[ch]) do local s = SEG[q]; if s[1] == 0 then Y.add(0, s[2] * 1.7, 0, 1.7, 0.4, 0.3, {255, 226, 150}, nil, {n = NE}) else Y.add(s[1] * 0.95, s[2] * 1.7, 0, 0.4, 1.6, 0.3, {255, 226, 150}, nil, {n = NE}) end end Y.T = T0 end
        for i = 0, 7 do harf((i - 3.5) * KR, 61, string.char(65 + i), 0); harf((i - 3.5) * KR, -61, string.char(65 + i), 180); harf(-61, (3.5 - i) * KR, tostring(i + 1), 0); harf(61, (3.5 - i) * KR, tostring(i + 1), 180) end
        -- iki taht + bayraklar + kose kuleleri
        for _, s in ipairs({1, -1}) do local C = s == 1 and BYZ or SYH; local T0 = Y.T; Y.T = CFrame.new(0, -1.4, s * 78) * RY(s == 1 and 0 or 180)
            Y.T = Y.T * CFrame.new(s * 0 + 34, 0, 0)
            Y.add(0, 3, 0, 16, 6, 12, C[2], nil, {n = "MarbleBlock"}); Y.add(0, 15, 5, 14, 18, 2, C[1], nil, {n = "MarbleBlock"}); Y.add(0, 25.4, 5, 16, 3, 3, C[3]); Y.add(0, 28.4, 5, 4, 4, 2.6, C[4], RZ(45), {n = NE}); Y.add(0, 6.6, -1, 12, 1.4, 9, s == 1 and {180, 40, 50} or {70, 40, 130}); Y.add(0, 15, 3.8, 9, 12, 0.6, s == 1 and {180, 40, 50} or {70, 40, 130})
            for _, q in ipairs({1, -1}) do Y.add(q * 7, 9, -1, 2.4, 6, 10, C[1], nil, {n = "MarbleBlock"}); Y.add(q * 7, 12.6, -1, 3, 1.4, 10.6, C[3]); Y.add(q * 7, 28, 5, 1.4, 6, 1.4, C[3], RZ(q * -14)) end
            Y.T = T0
        end
        for _, a in ipairs({1, -1}) do for _, c in ipairs({1, -1}) do local C = c == 1 and BYZ or SYH; local x, z = a * 84, c * 84
            for i = 1, 3 do for _, r in ipairs({0, 45}) do Y.add(x, -7 + i * 9.2, z, 12 - i, 9.4, 12 - i, i % 2 == 0 and C[1] or C[2], RY(r + i * 9), {n = "MarbleBlock"}) end end
            for _, r in ipairs({0, 45}) do Y.add(x, 26, z, 12, 2.4, 12, C[3], RY(r)) end for i = 0, 3 do local v = RY(i * 90 + 45) * Vector3.new(0, 0, 5); Y.add(x + v.X, 29, z + v.Z, 2.4, 4, 2.4, C[1], RY(i * 90 + 45)) end
            Y.add(x, 31, z, 4, 6, 4, C[4], RY(45), {n = NE}); Y.add(x, 35.4, z, 2, 4, 2, {255, 240, 200}, RY(20), {n = NE}); Y.add(x, 12, z, 11.4, 1, 11.4, C[4], RY(22), {n = NE}) end end
        -- taslar
        local S = MO.yeni()
        local function koy(t, w, x, y, z) local k = Y.har(x, y, z, {u = 1}); local T0 = Y.T; Y.T = CFrame.new(x, y, z) * RY(w and 0 or 180); tasCiz(Y, k, t, w and BYZ or SYH); Y.T = T0; return k end
        for s = 1, 64 do local t = S.b[s]; if t ~= 0 then local w = t < 8; local x, z = yer(s); P.tas[#P.tas + 1] = {k = koy(t % 8, w, x, 0.25, z), t = t % 8, w = w, s = s, s0 = s} end end
        for _, w in ipairs({true, false}) do for i = 1, 2 do local x, z = (i - 1.5) * 24, w and 24 or -24; P.yedek[w][i] = {k = koy(5, w, x, -21.2, z), t = 5, w = w, x = x, z = z, yedek = true} end end
        P.gir = {0, -19, 140}
        return {blocks = Y.b, har = Y.h, gir = {0, -19, 140}, oyun = P}
    end
    -- ===== OYUN: tasin karesinde 3 sn dur -> yesil kareler -> yesilde 1.5 sn dur. Script sahibi fareyle de tiklayabilir =====
    local AY = {mod = 1}   -- 1 iki kisi, 2 bilgisayar kolay, 3 bilgisayar zor
    local FA = "SPRB_Satranc_ayar.json"
    pcall(function() if isfile(FA) then local d = game:GetService("HttpService"):JSONDecode(readfile(FA)); if type(d) == "table" and (d.mod == 1 or d.mod == 2 or d.mod == 3) then AY.mod = d.mod end end end)
    D.oyunlar.Satranc = function(M, P, W, o)
        local G = D.temel(M, P, W, o); local KR = P.KR
        local S, say, gec, L, son, sec, dur, bit, dusunuyor = nil, nil, {}, nil, nil, nil, nil, nil, nil
        local pid = {}   -- kare -> tas
        local function kareYer(s) local x, z = yer(s); return CFrame.new(x, 0.25, z) end
        local mez = {[true] = 0, [false] = 0}
        local function mezar(t)   -- yenen tas tahtanin yaninda dizilir (iki sira)
            local n = mez[t.w]; mez[t.w] = n + 1; local x = (t.w and 1 or -1) * (n < 8 and 77 or 88); return CFrame.new(x, -1.1, (n % 8 - 3.5) * 11 * (t.w and 1 or -1))
        end
        local function renkKare(s, c) local m = o.c and o.c[P.cer[s]]; if m then G.renkle(m, c) end end
        local boyali = {}
        local function boya()   -- karelerin cercevesi: yesil gidilecek, sari secili / son hamle, kirmizi sah
            local y = {}
            if son then y[son[1]] = {190, 150, 40}; y[son[2]] = {235, 190, 50} end
            if not bit and L and MO.sahta(S, S.w) then y[S.ks[S.w and 1 or 2]] = {255, 40, 50} end
            if bit == "mat" then y[S.ks[S.w and 1 or 2]] = {255, 40, 50} end
            if sec then y[sec] = {255, 230, 80}; for _, m in ipairs(L) do if m[1] == sec then y[m[2]] = S.b[m[2]] ~= 0 and {255, 120, 40} or {60, 255, 110} end end end
            for s = 1, 64 do local c = y[s] and table.concat(y[s], ",") or ""; if (boyali[s] or "") ~= c then boyali[s] = c; renkKare(s, y[s] or (((s - 1) % 8 + math.floor((s - 1) / 8)) % 2 == 1 and CAK or CKK)) end end
        end
        local function bitis(d)
            bit = d
            local t = d == "mat" and (S.w and L_("MAT! Siyah kazand\u{0131}", "CHECKMATE! Black wins", "\u{00A1}MATE! Ganan negras") or L_("MAT! Beyaz kazand\u{0131}", "CHECKMATE! White wins", "\u{00A1}MATE! Ganan blancas"))
                or L_("BERABERE: ", "DRAW: ", "TABLAS: ") .. (d == "pat" and L_("pat", "stalemate", "ahogado") or d == "tekrar" and L_("3 kez ayn\u{0131} konum", "threefold repetition", "triple repetici\u{00F3}n") or d == "50" and L_("50 hamle kural\u{0131}", "50-move rule", "regla de 50") or L_("ta\u{015F} yetmiyor", "not enough pieces", "piezas insuficientes"))
            G.sonuc = t; log("SATRANC | " .. t .. " | " .. #gec .. " hamle")
            if d == "mat" then local t = pid[S.ks[S.w and 1 or 2]]; if t then local x, z = yer(t.s); G.ucur(t.k, CFrame.new(x, 1.6, z) * CFrame.Angles(0, 0, math.rad(86)), 1.4, 0) end end   -- sah devrilir
        end
        local function sira()
            L = MO.legal(S); local k = MO.anahtar(S); say[k] = (say[k] or 0) + 1
            local d = MO.durum(S, L, say[k]); if d then bitis(d) elseif MO.sahta(S, S.w) then G.yaz(L_("\u{015E}AH!", "CHECK!", "\u{00A1}JAQUE!"), 3) end
            sec = nil; dur = nil; boya()
        end
        local function hamle(m)
            local w = S.w; local a, n, z = m[1], m[2], m[3]; local t = pid[a]; if not t then return end
            local kayit = {m = m, g = nil, son = son, hr = {}, mez = {[true] = mez[true], [false] = mez[false]}}
            local yk = z == 1 and n + (w and -8 or 8) or n; local v = pid[yk]
            G.mes = G.mes or 0; G.mes = G.mes + 1; local dx, dz = yer(a); local ex, ez = yer(n); local uz = math.sqrt((dx - ex) ^ 2 + (dz - ez) ^ 2); local sn = math.clamp(uz / 34, 0.7, 2.2)
            if v and v ~= t then pid[yk] = nil; v.s = nil; local c = mezar(v); task.delay(sn * 0.55, function() if not v.s and not M.end_ then G.ucur(v.k, c, 1.5, 26) end end); kayit.yenen = v end
            pid[a] = nil; pid[n] = t; t.s = n
            G.ucur(t.k, kareYer(n), sn, (t.t == 2 or (v and v ~= t)) and 15 or 1.2)
            if z == 2 or z == 3 then local r0, r1 = z == 2 and n + 1 or n - 2, z == 2 and n - 1 or n + 1; local r = pid[r0]; pid[r0] = nil; pid[r1] = r; r.s = r1; G.ucur(r.k, kareYer(r1), sn, 16) end
            kayit.g = MO.yap(S, m)
            if z == 5 then   -- terfi: yedek vezir yerden yukselir; yedek bittiyse piyon vezir gibi oynar
                local y; for _, q in ipairs(P.yedek[w]) do if not q.s and not q.kul then y = q break end end
                if y then y.kul = true; y.s = n; pid[n] = y; t.s = nil; kayit.terfi = {y, t}; task.delay(sn, function() if M.end_ or y.s ~= n then return end; local x, zz = yer(n); G.ucur(t.k, CFrame.new(x, -21.2, zz), 0.9, 0); G.ucur(y.k, CFrame.new(x, -21.2, zz), 0.05, 0, function() if y.s then G.ucur(y.k, kareYer(y.s), 1.2, 0) end end) end) end
                G.yaz(L_("Piyon VEZ\u{0130}R oldu!", "Pawn became a QUEEN!", "\u{00A1}El pe\u{00F3}n es DAMA!"), 3)
            end
            son = {a, n}; gec[#gec + 1] = kayit; G.mt = os.clock() + sn
            log("SATRANC | " .. #gec .. ". " .. (w and "beyaz " or "siyah ") .. MO.ad(a) .. "-" .. MO.ad(n))
            sira()
        end
        local function diz(sn)   -- butun taslari olmalari gereken yere gonder
            for _, l in ipairs({P.tas, P.yedek[true], P.yedek[false]}) do for _, t in ipairs(l) do
                if t.s then G.ucur(t.k, kareYer(t.s), sn, 8) elseif t.yedek then G.ucur(t.k, CFrame.new(t.x, -21.2, t.z), sn, 0) elseif t.mz then G.ucur(t.k, t.mz, sn, 8) end
            end end
        end
        G.yeni = function()
            S = MO.yeni(); say, gec, son, sec, bit, G.sonuc = {}, {}, nil, nil, nil, nil; G.no = (G.no or 0) + 1; dusunuyor = nil; mez = {[true] = 0, [false] = 0}; pid = {}
            for _, t in ipairs(P.tas) do t.s = t.s0; pid[t.s] = t end; for _, w in ipairs({true, false}) do for _, q in ipairs(P.yedek[w]) do q.s = nil; q.kul = nil end end
            diz(1.4); G.mt = os.clock() + 1.5; sira(); G.yaz(L_("Yeni oyun: s\u{0131}ra beyazda", "New game: white to move", "Nueva partida: blancas"), 4)
        end
        G.geriAl = function()
            if dusunuyor or #gec == 0 or os.clock() < (G.mt or 0) then return end
            local n = AY.mod > 1 and #gec >= 2 and S.w and 2 or 1
            for _ = 1, n do
                local e = table.remove(gec); if not e then break end
                local k = MO.anahtar(S); say[k] = math.max(0, (say[k] or 1) - 1); MO.geri(S, e.m, e.g); local a, q, z = e.m[1], e.m[2], e.m[3]
                if e.terfi then e.terfi[1].s = nil; e.terfi[1].kul = nil; pid[q] = e.terfi[2]; e.terfi[2].s = q end
                local t = pid[q]; pid[q] = nil; pid[a] = t; t.s = a
                if z == 2 or z == 3 then local r0, r1 = z == 2 and q + 1 or q - 2, z == 2 and q - 1 or q + 1; local r = pid[r1]; pid[r1] = nil; pid[r0] = r; r.s = r0 end
                if e.yenen then local yk = z == 1 and q + (S.w and -8 or 8) or q; pid[yk] = e.yenen; e.yenen.s = yk end
                mez = e.mez; son = e.son
            end
            bit = nil; G.sonuc = nil; local k = MO.anahtar(S); say[k] = math.max(0, (say[k] or 1) - 1)
            for i, t in ipairs(P.tas) do if t.s then G.ucur(t.k, kareYer(t.s), 1, 10) end end; for _, w in ipairs({true, false}) do for _, q in ipairs(P.yedek[w]) do if q.s then G.ucur(q.k, kareYer(q.s), 1, 10) elseif not q.kul then G.ucur(q.k, CFrame.new(q.x, -21.2, q.z), 0.8, 0) end end end
            G.mt = os.clock() + 1.1; sira()
        end
        -- bir kareye basildi (durarak ya da tiklayarak)
        local function kare(p) if p.Y < -3 or p.Y > 26 or math.abs(p.X) >= 4 * KR or math.abs(p.Z) >= 4 * KR then return nil end; return (7 - math.floor(p.Z / KR + 4)) * 8 + math.floor(p.X / KR + 4) + 1 end
        G.kare = kare
        local function insanSira() return AY.mod == 1 or S.w end   -- bilgisayar siyah oynar
        G.bas = function(s)
            if bit or dusunuyor or os.clock() < (G.mt or 0) or not insanSira() then return false end
            if sec then for _, m in ipairs(L) do if m[1] == sec and m[2] == s then hamle(m) return true end end end
            local t = S.b[s]
            if t ~= 0 and (t < 8) == S.w then
                local n = 0; for _, m in ipairs(L) do if m[1] == s then n = n + 1 end end
                if n == 0 then G.yaz(MO.sahta(S, S.w) and L_("Bu ta\u{015F} \u{015F}ah\u{0131} kurtaram\u{0131}yor", "That piece cannot stop the check", "Esa pieza no evita el jaque") or L_("Bu ta\u{015F} oynayam\u{0131}yor", "That piece cannot move", "Esa pieza no puede mover"), 2.5); return false end
                sec = s; boya() return true
            end
            return false
        end
        G.durum = function() return {S = S, sec = sec, bit = bit, L = L, pid = pid, gec = gec, dus = dusunuyor, mod = AY.mod} end
        G.modSec = function(m) AY.mod = m; pcall(function() writefile(FA, game:GetService("HttpService"):JSONEncode({mod = m})) end); G.yaz(({L_("2 ki\u{015F}i: s\u{0131}rayla oynay\u{0131}n", "2 players: take turns", "2 jugadores: por turnos"), L_("Bilgisayar KOLAY (siyah)", "Computer EASY (black)", "Ordenador F\u{00C1}CIL (negras)"), L_("Bilgisayar ZOR (siyah)", "Computer HARD (black)", "Ordenador DIF\u{00CD}CIL (negras)")})[m], 3) end
        -- ---- durarak oynama + bilgisayar
        local izl = {}
        G.tik = function(now)
            G.boyaGonder(now); if not S then return end
            local en, ek = 0, nil
            local var = {}
            for _, q in ipairs(M.pp) do
                local s = kare(G.Wi * q.pos); local z = izl[q.p]; var[q.p] = true
                if not s or not z or z.s ~= s then izl[q.p] = s and {s = s, t = now} or nil
                elseif not z.ok and not bit and not dusunuyor and now > (G.mt or 0) and insanSira() then
                    local hed = false; if sec then for _, m in ipairs(L) do if m[1] == sec and m[2] == s then hed = true end end end
                    local t = S.b[s]; local bn = t ~= 0 and (t < 8) == S.w and s ~= sec
                    if hed or bn then local lim = hed and 1.5 or 3; z.t = math.max(z.t, G.mt or 0); local f = (now - z.t) / lim; if f > en then en = f; ek = hed and L_("Gidiyor", "Moving", "Moviendo") or L_("Se\u{00E7}iliyor", "Selecting", "Eligiendo") end; if f >= 1 then z.ok = true; G.bas(s) end end
                end
            end
            for p in pairs(izl) do if not var[p] then izl[p] = nil end end
            G.cub = en > 0.05 and {math.min(1, en), ek} or nil
            if AY.mod > 1 and not S.w and not bit and not dusunuyor and now > (G.mt or 0) + 0.3 then
                dusunuyor = true; local no = G.no
                task.spawn(function()
                    local K = {b = {unpack(S.b)}, w = S.w, c = S.c, ep = S.ep, h = S.h, ks = {S.ks[1], S.ks[2]}}; local t0, m, p, n = os.clock(), nil, nil, nil
                    local okk, e = pcall(function()
                        if AY.mod == 2 then local l = MO.legal(K); if math.random() < 0.3 then m = l[math.random(#l)] else m, p, n = MO.dusun(K, 2, 1, task.wait) end
                        else m, p, n = MO.dusun(K, 6, 2.5, task.wait) end
                    end)
                    if not okk then log("SATRANC HATASI | " .. tostring(e)); m = L[1] end
                    local kl = (AY.mod == 2 and 0.8 or 1.2) - (os.clock() - t0); if kl > 0 then task.wait(kl) end
                    dusunuyor = nil; if no ~= G.no or M.end_ or not m or S.w then return end
                    for _, x in ipairs(L) do if x[1] == m[1] and x[2] == m[2] then hamle(x) break end end
                    log(string.format("SATRANC | bilgisayar %d konum bakti, %.1f sn", n or 0, os.clock() - t0))
                end)
            end
        end
        G.kare_ = G.kare
        G.kare = function(now, dt) G.ucKare(dt) end
        -- ---- pencere
        local w = Instance.new("Frame", gui); w.Name = "SPRB_Satranc"; w.Size = UDim2.new(0, 320, 0, 96); w.Position = UDim2.new(0.5, -160, 0, 8); w.BackgroundColor3 = Color3.fromRGB(24, 22, 30); w.BackgroundTransparency = 0.08; w.BorderSizePixel = 0; w.Active = true; corner(w, UDim.new(0, 10))
        local function yz(y, h, sz, c) local t = Instance.new("TextLabel", w); t.BackgroundTransparency = 1; t.Position = UDim2.new(0, 12, 0, y); t.Size = UDim2.new(1, -24, 0, h); t.Font = Enum.Font.GothamBold; t.TextSize = sz; t.TextColor3 = c; t.TextXAlignment = Enum.TextXAlignment.Left; t.TextTruncate = Enum.TextTruncate.AtEnd; t.Text = "" return t end
        local a, b = yz(7, 20, 15, Color3.new(1, 1, 1)), yz(28, 18, 11, Color3.fromRGB(230, 205, 130))
        local ck = Instance.new("Frame", w); ck.Position = UDim2.new(0, 12, 0, 49); ck.Size = UDim2.new(1, -24, 0, 6); ck.BackgroundColor3 = Color3.fromRGB(50, 46, 60); ck.BorderSizePixel = 0; corner(ck, UDim.new(0, 3)); local cf = Instance.new("Frame", ck); cf.Size = UDim2.new(0, 0, 1, 0); cf.BackgroundColor3 = Color3.fromRGB(70, 230, 120); cf.BorderSizePixel = 0; corner(cf, UDim.new(0, 3))
        local function dg(x, wd, c, fn) local t = Instance.new("TextButton", w); t.Position = UDim2.new(x, 0, 0, 62); t.Size = UDim2.new(wd, 0, 0, 26); t.BackgroundColor3 = c; t.BorderSizePixel = 0; t.Font = Enum.Font.GothamBold; t.TextSize = 11; t.TextColor3 = Color3.new(1, 1, 1); t.Text = ""; corner(t, UDim.new(0, 6)); t.MouseButton1Click:Connect(fn) return t end
        local d1 = dg(0.03, 0.29, Color3.fromRGB(45, 120, 70), function() if #gec == 0 or bit or (G.em and os.clock() < G.em) then G.em = nil; G.yeni() else G.em = os.clock() + 3 end end)
        local d2 = dg(0.34, 0.24, Color3.fromRGB(70, 74, 96), function() G.geriAl() end)
        local d3 = dg(0.60, 0.37, Color3.fromRGB(80, 60, 130), function() if not dusunuyor then G.modSec(AY.mod % 3 + 1) end end)
        G.ciz = function(now)
            if not S then return end
            a.Text = bit and (G.sonuc or "") or dusunuyor and L_("Bilgisayar d\u{00FC}\u{015F}\u{00FC}n\u{00FC}yor...", "Computer is thinking...", "El ordenador piensa...") or (S.w and L_("S\u{0131}ra BEYAZDA", "WHITE to move", "Juegan BLANCAS") or L_("S\u{0131}ra S\u{0130}YAHTA", "BLACK to move", "Juegan NEGRAS")) .. (L and MO.sahta(S, S.w) and L_("  -  \u{015E}AH!", "  -  CHECK!", "  -  \u{00A1}JAQUE!") or "")
            a.TextColor3 = bit and Color3.fromRGB(255, 210, 80) or Color3.new(1, 1, 1)
            b.Text = now < (G.msgT or 0) and G.msg or G.cub and G.cub[2] .. "..." or sec and L_("Ye\u{015F}il kareye git (1.5 sn dur ya da t\u{0131}kla)", "Go to a green square (stand 1.5 s or click)", "Ve a una casilla verde (1,5 s o clic)") or #gec > 0 and L_("Hamle ", "Move ", "Jugada ") .. #gec .. ": " .. MO.ad(son[1]) .. " \u{2192} " .. MO.ad(son[2]) or L_("Ta\u{015F}\u{0131}n karesinde 3 sn dur ya da t\u{0131}kla", "Stand on a piece's square 3 s or click it", "Qu\u{00E9}date 3 s en una pieza o haz clic")
            cf.Size = UDim2.new(G.cub and G.cub[1] or 0, 0, 1, 0)
            d1.Text = G.em and now < G.em and L_("EM\u{0130}N M\u{0130}S\u{0130}N?", "SURE?", "\u{00BF}SEGURO?") or L_("YEN\u{0130} OYUN", "NEW GAME", "NUEVA"); d2.Text = L_("GER\u{0130} AL", "UNDO", "DESHACER"); d3.Text = ({L_("2 K\u{0130}\u{015E}\u{0130}", "2 PLAYERS", "2 JUGADORES"), L_("B\u{0130}LG\u{0130}SAYAR: KOLAY", "COMPUTER: EASY", "PC: F\u{00C1}CIL"), L_("B\u{0130}LG\u{0130}SAYAR: ZOR", "COMPUTER: HARD", "PC: DIF\u{00CD}CIL")})[AY.mod]
        end
        pcall(GENV.SPRB_DRAG, w, "satranc")
        -- ---- fareyle tikla (placer eldeyken degil)
        local cn; pcall(function()
            local ms = LP:GetMouse()
            cn = ms.Button1Down:Connect(function()
                if A.equipped or A.busy or M.pau or not S or not M.on then return end
                pcall(function()
                    local r = ms.UnitRay; local n = W.UpVector; local pay = (W.Position - r.Origin):Dot(n); local d = r.Direction:Dot(n); local p
                    -- once taslara bak: isin tasin govdesine en yakin gecen; yoksa tahta duzlemi
                    local eb, es
                    for s, t in pairs(pid) do local x, z = yer(s); for _, h in ipairs({2, 6, 10}) do if h <= (t.t == 1 and 8 or 14) then local v = W * Vector3.new(x, h, z) - r.Origin; local u = v:Dot(r.Direction); if u > 0 then local e = (v - r.Direction * u).Magnitude; if e < 3.2 and (not eb or u < eb) then eb, es = u, s end end end end end
                    if es and sec then for _, m in ipairs(L) do if m[1] == sec and m[2] == es then p = es end end end
                    if not p and es and S.b[es] ~= 0 and (S.b[es] < 8) == S.w then p = es end
                    if not p and math.abs(d) > 1e-3 then local u = pay / d; if u > 0 and u < 2000 then p = G.kare_(G.Wi * (r.Origin + r.Direction * u)) end end
                    if p then G.bas(p) end
                end)
            end)
        end)
        G.son = function() pcall(function() w:Destroy() end); if cn then pcall(function() cn:Disconnect() end) end end
        G.yakala = function() end; G.temas = function() end
        G.yeni()
        return G
    end
end
return true
-- SON Satranc
