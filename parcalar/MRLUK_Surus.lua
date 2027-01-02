-- MRLUK_Surus surum=18 api=1
-- Placer bunu kendisi indirir ve calistirir; tek basina calismaz. Ayarlar: placer icinde
local A = ...
if type(A) ~= "table" or A.api ~= 1 then pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Placer", Text = "\u{00D6}nce Placer'\u{0131} a\u{00E7} / Open the Placer first / Abre primero el Placer", Duration = 8}) end) return end
local GENV, LP, RepS, RunS, STAGE_Y, TOOLS, WS, conns, corner, ensure, findTool, groupAABB, gui, hum, infBlocks, log, mouse, notify, rfOf, trackedBy, v2Ctx, waitFor = A.GENV, A.LP, A.RepS, A.RunS, A.STAGE_Y, A.TOOLS, A.WS, A.conns, A.corner, A.ensure, A.findTool, A.groupAABB, A.gui, A.hum, A.infBlocks, A.log, A.mouse, A.notify, A.rfOf, A.trackedBy, A.v2Ctx, A.waitFor
local X = A.X
local D, L, UIS, V0, Y1, alive, anch, begin, box, clk, coll, delCars, draw, finish, groups, guard, hand, hrpOf, inPlot, modelOf, own, park, pick, putCars, repair, setSel = X.D, X.L, X.UIS, X.V0, X.Y1, X.alive, X.anch, X.begin, X.box, X.clk, X.coll, X.delCars, X.draw, X.finish, X.groups, X.guard, X.hand, X.hrpOf, X.inPlot, X.modelOf, X.own, X.park, X.pick, X.putCars, X.repair, X.setSel
do
    local run, wings
    -- SERBEST BLOK (Mech Builder gibi): blok zaten sabit degilse ve kontrolu bendeyse servo takilmaz
    local function bosta(pp) local r = pp.AssemblyRootPart or pp; return not pp.Anchored and not r.Anchored and own(pp) == true end
    D.serbest = function(m) local pp = m and m.Parent and m:FindFirstChild("PPart"); return pp ~= nil and (D.svz and true or bosta(pp)) end
    local groups0 = groups
    groups = function(S)
        local r = groups0(S)
        if S.ser then for _, g in ipairs(r) do if not g.car and not g.map and g.P[1] and S.ser[g.P[1].m] then g.car = true; g.ser = true end end end
        return r
    end
    local function under() local r = infBlocks(); local m = r and mouse.Target and modelOf(mouse.Target, r); if m and m:FindFirstChild("PPart") then return m end end
    -- degen butun bloklar (kutu temasi + oyunun kendi baglari)
    local function cluster(m0)
        local root = infBlocks(); if not root then return {} end
        local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Include; op.FilterDescendantsInstances = {root}
        local seen, out, i = {[m0] = true}, {m0}, 1
        local function add(h) local n = h and modelOf(h, root); if n and not seen[n] and n:FindFirstChild("PPart") then seen[n] = true; out[#out + 1] = n end end
        while out[i] do
            local m = out[i]; i = i + 1
            for _, q in ipairs(m:GetDescendants()) do
                if q:IsA("BasePart") then
                    for _, h in ipairs(WS:GetPartBoundsInBox(q.CFrame, q.Size + Vector3.new(0.1, 0.1, 0.1), op)) do add(h) end
                elseif q:IsA("Constraint") then pcall(function() add(q.Attachment0 and q.Attachment0.Parent); add(q.Attachment1 and q.Attachment1.Parent) end) end
            end
            pcall(function() for _, h in ipairs(m.PPart:GetConnectedParts(true)) do add(h) end end)
            if i % 150 == 0 then task.wait() end
        end
        return out
    end
    local function collOn(S)
        local l = {}; for _, m in ipairs(S.cc or {}) do local pp = m.Parent and m:FindFirstChild("PPart"); if pp and not pp.CanCollide then l[#l + 1] = m end end
        S.cc = nil; if #l > 0 then coll(S, l) end
    end
    local function target(S) local T = CFrame.new(S.pos) * CFrame.Angles(0, S.yaw, 0); if S.av then T = CFrame.new(S.pos) * S.av * CFrame.Angles(0, S.yaw, 0) end return S.tl and T * S.tl or T end
    local function rotOnly(c) return CFrame.new(c.Position):Inverse() * c end
    -- yatirma hedefi: yarim saniyede yumusak doner
    local function tiltTo(S, g) S.tf = S.tl or CFrame.new(); S.tg = g; S.tt = 0; S.tl = S.tf end
    -- tasinan blogun gidecegi yere gore: konum + yon + egim
    local function autoOf(S, home, p)
        local T = home * p.cf:Inverse()
        local r = rotOnly(T)
        local y = math.abs(r.LookVector.Y) < 0.9 and r.UpVector.Y > -0.1 and math.atan2(-r.LookVector.X, -r.LookVector.Z) or 0
        tiltTo(S, CFrame.Angles(0, -y, 0) * r)
        return {pos = (T * S.F0).Position, yaw = y, cmd = "fix"}
    end
    local function camF()
        local cam = WS.CurrentCamera
        local f = cam and Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z) or Vector3.new(0, 0, -1)
        return f.Magnitude > 0.01 and f.Unit or Vector3.new(0, 0, -1)
    end
    local function yawOf(v) return math.atan2(-v.X, -v.Z) end
    local function wrap(a) return (a + math.pi) % (2 * math.pi) - math.pi end
    -- tasiyicinin konacagi blok: arsa icinde, ortaya yakin, once normal blok
    local function host(S, g)
        local c = V0; for _, p in ipairs(g.P) do c = c + p.pp.Position end c = c * (1 / math.max(1, #g.P))
        local b, bd
        for _, p in ipairs(g.P) do if inPlot(S, p) then
            local d = (p.pp.Position - c).Magnitude + (GENV.MRLUK_IsReg(p.m.Name) and 0 or 1e5)
            if not bd or d < bd then b, bd = p, d end
        end end
        return b
    end
    local function cam(S)
        pcall(function() WS.CurrentCamera.CameraSubject = (S and S.drive) and S.P[1].pp or hum() end)
    end
    -- surerken karakter tamamen kilitli: tuslar sadece yapiyi oynatir
    local function ctrl(on) pcall(function() local c = require(LP:WaitForChild("PlayerScripts", 1):WaitForChild("PlayerModule", 1)):GetControls(); if on then c:Enable() else c:Disable() end end) end
    local function lock(S, on)
        local r, h = hrpOf()
        if on and h and not S.sv then
            S.sv = {h, h.WalkSpeed, h.JumpPower, h.JumpHeight, r}; h.WalkSpeed = 0; h.JumpPower = 0; h.JumpHeight = 0; ctrl(false); pcall(function() r.Anchored = true end)
        elseif not on and S.sv then
            local v = S.sv; S.sv = nil; ctrl(true)
            pcall(function() if v[5] then v[5].Anchored = false end v[1].WalkSpeed = v[2]; v[1].JumpPower = v[3]; v[1].JumpHeight = v[4] end)
        end
    end
    -- ===== ARABA MODU: ucmaz, yerden gider. W/S gaz, A/D direksiyon, Q/E de dondurur =====
    do
        local FC = "MRLUK_Surus_araba.txt"
        pcall(function() D.arb = isfile(FC) and readfile(FC) == "1" or nil end)
        D.arbAc = function() D.arb = not D.arb or nil; pcall(function() writefile(FC, D.arb and "1" or "0") end); if D.S then D.S.ar = nil end draw() end
        local prm = RaycastParams.new(); pcall(function() prm.FilterType = Enum.RaycastFilterType.Exclude; prm.IgnoreWater = false end)
        local function haric(S)   -- kendi bloklari, tasiyicilar, oyuncular yer sayilmaz
            local l = {}
            for _, p in ipairs(S.P) do l[#l + 1] = p.m end
            for _, m in ipairs(S.cars) do l[#l + 1] = m end
            for _, pl in ipairs(game:GetService("Players"):GetPlayers()) do if pl.Character then l[#l + 1] = pl.Character end end
            local g = WS:FindFirstChild("MRLUK_Ghosts"); if g then l[#l + 1] = g end
            return l
        end
        local function isin(A2, p, y0, boy)   -- p'nin altindaki yer; icinden gecilen parcalar atlanir, su yer sayilir
            for _ = 1, 6 do
                prm.FilterDescendantsInstances = A2.no
                local h = WS:Raycast(Vector3.new(p.X, y0, p.Z), Vector3.new(0, -boy, 0), prm)
                if not h then return nil end
                local q = h.Instance
                if not q or q.CanCollide or q.Name:lower():find("water") then return h.Position.Y end
                A2.no[#A2.no + 1] = q
            end
        end
        local function yaklas(a, b, m) return a < b and math.min(b, a + m) or math.max(b, a - m) end
        D.arAdim = function(S, dt, k, ai)
            local a = S.ar
            if not a then
                local e = D.arS   -- yokusta durmus arabaya devam: egim iki kere eklenmesin
                if e and not S.tl and S.byM[e.m] and S.yaw == 0 and (S.byM[e.m].cf.Position - e.cf.Position).Magnitude < 0.3 and S.byM[e.m].cf.UpVector:Dot(e.cf.UpVector) > 0.999 then
                    S.tl = e.av:Inverse(); S.half = e.half; S.sz = e.sz; S.cp = e.p; S.cq = e.q
                end
                local nb = 0; for _, w in pairs(S.fl or {}) do if w.e.f and w.e.g then nb = nb + 1 end end   -- bacakli yapi (orumcek, robot, ahtapot): yurur
                a = {yur = nb >= 4 or nil, v = 0, vy = 0, h = S.fy and not S.tl and S.yaw + S.fy or yawOf(camF()), t = 0}
                local up = S.av and S.av.UpVector or (e and S.cp) and e.av.UpVector or Y1
                a.g = S.pos - up * S.half
                if e and S.yaw == 0 and S.byM[e.m] and (S.byM[e.m].cf.Position - e.cf.Position).Magnitude < 0.3 and S.byM[e.m].cf.LookVector:Dot(e.cf.LookVector) > 0.999 then a.h = e.h end   -- DEVAM: on taraf ayni kalir
                S.ar = a
            end
            local now = os.clock()
            if not a.no or now - a.t > 1 then a.t = now; a.no = haric(S) end
            -- gaz / fren / direksiyon
            local gaz = (k("W") and 1 or 0) - (k("S") and 1 or 0)
            local mx = a.yur and (D.boost and 90 or 38) or D.boost and 200 or 90
            if ai then a.v = yaklas(a.v, ai.v, (ai.hiz or 120) * dt)
            elseif gaz > 0 then a.v = yaklas(a.v, mx, (a.v < 0 and 180 or a.v > mx and 80 or 70) * dt)
            elseif gaz < 0 then a.v = yaklas(a.v, a.yur and -20 or -40, (a.v > 0 and 180 or 50) * dt)
            else a.v = yaklas(a.v, 0, 45 * dt) end
            local dir = math.clamp(((k("A") and 1 or 0) - (k("D") and 1 or 0)) * (a.v < -1 and -1 or 1) + (k("Q") and 1 or 0) - (k("E") and 1 or 0), -1, 1)   -- A / D direksiyon, Q / E de dondurur
            a.d = yaklas(a.d or 0, dir, 6 * dt)   -- direksiyon yumusak doner
            local dy = a.d * 1.9 * (a.yur and 1 or math.min(1, 0.6 + math.abs(a.v) / 60)) * dt   -- durdugu yerde de doner
            if ai then local f0 = ai.h and wrap(ai.h - a.h) or 0; if ai.v == 0 and math.abs(f0) < 0.35 then f0 = 0 end; a.d = f0 == 0 and 0 or 1; dy = math.clamp(f0, -4 * dt, 4 * dt); if math.abs(f0) > 1.2 then a.v = math.min(a.v, 12) end end
            a.adim = a.v ~= 0 and a.v / 16 or a.d ~= 0 and 1.2 or 0
            a.h = a.h + dy; S.yaw = S.yaw + dy
            if a.on then local m = math.min(a.on, 5 * dt); S.yaw = S.yaw + m; a.on = a.on - m; if a.on <= 0 then a.on = nil end end   -- ONU CEVIR
            if dy ~= 0 and not ai then pcall(function()   -- kamera da arabayla doner
                local c = WS.CurrentCamera; local P = CFrame.new(c.Focus.Position); c.CFrame = P * CFrame.Angles(0, dy, 0) * P:Inverse() * c.CFrame
            end) end
            local f = Vector3.new(-math.sin(a.h), 0, -math.cos(a.h)); local r = Vector3.new(-f.Z, 0, f.X)
            a.g = a.g + f * (a.v * dt)
            -- yer: orta + on, arka, sag, sol
            local q = a.h - S.yaw; local s, c = math.abs(math.sin(q)), math.abs(math.cos(q))
            local ha, hb = math.max(1, (s * S.sz.X + c * S.sz.Z) * 0.4), math.max(1, (c * S.sz.X + s * S.sz.Z) * 0.4)
            local ust = a.g.Y + 5 + ha * 0.8   -- bundan yuksek seyler (duvar, cati) yer sayilmaz
            if ai and ai.ya and ai.ay and ai.ay > a.g.Y then ust = math.max(ust, ai.ay + 2) end   -- ben yuksekteyim: yanima cikabilir
            local o = isin(a, a.g, ust, 3000)
            if not o then o = isin(a, a.g, a.g.Y + 300, 300) end
            if o then
                local function al(v, m) local y = isin(a, a.g + v, ust, 3000); return y and math.abs(y - o) <= m * 0.9 + 1.5 and y or o end
                local F, B, R, Q = al(f * ha, ha), al(f * -ha, ha), al(r * hb, hb), al(r * -hb, hb)
                local y = math.max(o, (F + B) / 2)
                local fark = a.g.Y - y
                local yeni
                if fark <= 1.5 + math.abs(a.v) * dt * 1.2 and a.vy > -20 then yeni = a.g.Y - fark * math.min(1, 18 * dt); a.vy = 0; a.hv = nil
                else   -- bosluk: dusuyor
                    a.vy = math.max(a.vy - 196 * dt, -400); yeni = a.g.Y + a.vy * dt; a.hv = true
                    if yeni <= y then yeni = y; a.vy = 0; a.hv = nil end
                end
                a.g = Vector3.new(a.g.X, yeni, a.g.Z)
                local e = math.min(1, (a.hv and 2 or 9) * dt)
                local tp, tq = a.hv and 0 or math.clamp(math.atan2(F - B, 2 * ha), -0.75, 0.75), a.hv and 0 or math.clamp(math.atan2(R - Q, 2 * hb), -0.75, 0.75)
                S.cp = (S.cp or 0) + (tp - (S.cp or 0)) * e; S.cq = (S.cq or 0) + (tq - (S.cq or 0)) * e
            end   -- altinda hic yer yok: oldugu yukseklikte kalir
            S.av = CFrame.Angles(0, a.h, 0) * CFrame.Angles(S.cp or 0, 0, S.cq or 0) * CFrame.Angles(0, -a.h, 0)
            S.pos = a.g + S.av.UpVector * S.half
        end
        D.isin = isin; D.haric = haric
        D.arCevir = function() local a = D.S and D.S.ar; if a then a.on = (a.on or 0) + math.pi / 2 end end
        D.arBit = function(S)   -- sabitlenince: egimi sakla
            local p = S.ar and S.av and S.P[1]
            D.arS = p and p.pp.Parent and {m = p.m, cf = p.pp.CFrame, av = S.av, half = S.half, sz = S.sz, p = S.cp, q = S.cq, h = S.ar.h} or nil
        end
    end
    local function units(S)   -- her kati govdeden tek parca yazilir
        local u, seen = {}, {}
        for q, rel in pairs(S.rel) do if q.Parent then
            local r = q.AssemblyRootPart or q
            local e = seen[r]; if not e then local rr = S.rel[r]; e = rr and {r, rr, S.wg and S.wg[r]} or {q, rel, S.wg and S.wg[q]}; seen[r] = e; u[#u + 1] = e elseif not e.l and q ~= e[1] then e.l = q end   -- l: ayni govdeye bagli baska parca
        end end
        if S.free and D.S == S and not S.fixing and not S.stuck then for _, e in ipairs(u) do if e[1].Anchored then
            S.stuck = true; log("YAPIYI SUR | surulen yapi sabit bir bloga yapisti: " .. tostring(e[1].Parent)); notify(L("Yap\u{0131} ba\u{015F}ka blo\u{011F}a yap\u{0131}\u{015F}t\u{0131}. DUR'a bas, sonra DEVAM", "Build stuck to another block. Press STOP, then RESUME", "Pegada a otro bloque. Pulsa PARAR y luego SEGUIR")) break
        end end end
        S.u = u; S.tu = os.clock()
    end
    -- TOPLU HAREKET (Mech Builder gibi): butun parcalar tek cagriyla. Olmazsa eskisi gibi tek tek
    local function topluDene(S, e)   -- bir kez, gercek blokta: bagli parcalar da birlikte geliyor mu
        local q = e[1]; local a = q.CFrame; local r, g = a:ToObjectSpace(e.l.CFrame), a + Y1
        local ok = pcall(function() WS:BulkMoveTo({q}, {g}, Enum.BulkMoveMode.FireCFrameChanged) end)
        local b = q.CFrame
        S.bl = ok and (b.Position - g.Position).Magnitude < 0.01 and (b:ToObjectSpace(e.l.CFrame).Position - r.Position).Magnitude < 0.01
        q.CFrame = a
        log("TOPLU HAREKET | bagli parcalar birlikte geliyor: " .. (S.bl and "EVET, toplu" or "HAYIR, tek tek"))
    end
    local function yaz(S, T)
        local ps, cs, n = S.bp or {}, S.bc or {}, 0; S.bp = ps; S.bc = cs
        for _, e in ipairs(S.u) do pcall(function()
            local q = e[1]; if not q.Parent then return end
            q.AssemblyLinearVelocity = V0; q.AssemblyAngularVelocity = V0
            local h = T * (e[3] and S.fl and S.fl[e[3]] and S.fl[e[3]].M * e[2] or e[2]); if S.uc then h = S.uc.f(q, h) end
            if e.l and S.bl == nil and S.free and not q.Anchored then topluDene(S, e) end
            if (S.bh or 0) > 60 or S.bl == false or e.l and not S.bl then q.CFrame = h else n = n + 1; ps[n] = q; cs[n] = h end
        end) end
        for i = #ps, n + 1, -1 do ps[i] = nil; cs[i] = nil end
        if n == 0 then return end
        if pcall(function() WS:BulkMoveTo(ps, cs, Enum.BulkMoveMode.FireCFrameChanged) end) then S.bh = 0
        else S.bh = (S.bh or 0) + 1; for i = 1, n do pcall(function() ps[i].CFrame = cs[i] end) end; if S.bh == 61 then log("TOPLU HAREKET | bu executor'da olmuyor, tek tek") end end
    end
    -- KONTROL MESAFESI: en uzak parca + 500 (sinirsiz olunca baskalarinin yapilarini da bu bilgisayar hesaplar)
    local function mesafe(S)
        local r = hrpOf(); if not r or S.chk or not S.gs then return end
        S.mk = (S.mk or -1) + 1
        if S.mk % 30 == 0 then local m = 0; for _, e in ipairs(S.u) do if e[1].Parent then m = math.max(m, (e[1].Position - r.Position).Magnitude) end end; S.mu = m end
        local m = math.max(1000, S.mu + 500, (S.pos - r.Position).Magnitude + S.sz.Magnitude + 500)
        pcall(function() sethiddenproperty(LP, "SimulationRadius", m) end)
    end
    local function step(S, dt)
        dt = math.min(dt or 0.016, 0.1)
        local now = os.clock()
        if S.chk then local T0 = target(S); for _, g in ipairs(S.chk) do local p = g.P[1]; if p and p.pp.Parent then g.dev = math.max(g.dev or 0, (p.pp.Position - T0 * p.rel.Position).Magnitude) end end end   -- bizim yazmadigimiz kayma = kontrol sunucuda
        local typing = UIS:GetFocusedTextBox() ~= nil
        local function k(n) return D.pad[n] or (not typing and UIS:IsKeyDown(Enum.KeyCode[n])) end
        if S.auto then
            local a = S.auto
            local d, y = a.pos - S.pos, wrap(a.yaw - S.yaw)
            local st = 340 * dt
            S.pos = d.Magnitude <= st and a.pos or S.pos + d.Unit * st
            S.yaw = math.abs(y) <= 3 * dt and a.yaw or S.yaw + (y > 0 and 3 or -3) * dt
            if S.pos == a.pos and S.yaw == a.yaw and not S.tg then S.auto = nil; if a.cmd then D.cmd = a.cmd end end
        elseif S.tk then D.tkAdim(S, dt)
        elseif S.follow and S.ai then D.arAdim(S, dt, k, S.ai(S))   -- ROBOT: yerden yuruyerek gelir
        elseif S.follow and S.yz then S.yz(S, dt)   -- YAZI: yerini yazi parcasi soyler
        elseif S.follow then   -- BENI TAKIP ET: yapinin alti basimin fh stud ustunde
            local up = (D.pad.Space and 1 or 0) - (D.pad.LeftControl and 1 or 0)
            if up ~= 0 then D.fh = math.clamp(D.fh + up * 25 * dt, -10, 300); S.fhs = true end
            S.yaw = S.yaw + ((k("Q") and 1 or 0) - (k("E") and 1 or 0)) * 2.2 * dt
            local r = hrpOf()
            if r then
                local d = r.Position + Vector3.new(0, 3 + D.fh + S.half, 0) - S.pos
                local m = d.Magnitude
                if S.fy and not S.tl and Vector3.new(d.X, 0, d.Z).Magnitude > 3 then S.yaw = S.yaw + wrap(yawOf(d) - S.fy - S.yaw) * math.min(1, 6 * dt) end
                if m > 0.01 then S.pos = S.pos + d.Unit * math.min(m, math.min(m * 8, 2000) * dt) end   -- uzakta 2000, yaklasinca yavaslar
            end
        elseif S.drive and D.arb then D.arAdim(S, dt, k)
        elseif S.drive then
            local f = camF()
            local r, v = Vector3.new(-f.Z, 0, f.X), V0
            if k("W") then v = v + f end if k("S") then v = v - f end if k("D") then v = v + r end if k("A") then v = v - r end
            if k("Space") then v = v + Y1 end if k("LeftControl") then v = v - Y1 end
            local q = (k("Q") and 1 or 0) - (k("E") and 1 or 0)
            do
                if q == 0 and S.fy and not S.tl and Vector3.new(v.X, 0, v.Z).Magnitude > 0.1 then S.yaw = S.yaw + wrap(yawOf(v) - S.fy - S.yaw) * math.min(1, 6 * dt) end
                if v.Magnitude > 0 then S.pos = S.pos + v.Unit * ((D.boost and 340 or 140) * dt) end
                S.yaw = S.yaw + q * 2.2 * dt
                if D.yon and q == 0 and not S.fy then
                    local cy = yawOf(f)
                    S.yo = S.yo or S.yaw - cy
                    S.yaw = S.yaw + wrap(cy + S.yo - S.yaw) * math.min(1, 8 * dt)
                else S.yo = nil end
            end
        end
        if S.av and (S.auto or S.follow and not S.ai and not S.mim or S.tk or S.drive and not D.arb) then   -- ucus modunda egim yavasca duzelir
            S.ar = nil; local e = 1 - math.min(1, 6 * dt); S.cp = (S.cp or 0) * e; S.cq = (S.cq or 0) * e
            if math.abs(S.cp) + math.abs(S.cq) < 0.002 then S.av = nil; S.cp = nil; S.cq = nil else S.av = CFrame.new():Lerp(S.av, e) end
        end
        if S.tg then
            S.tt = math.min(1, S.tt + dt / 0.5)
            if S.tt >= 1 then S.tl = S.tg; S.tg = nil else S.tl = S.tf:Lerp(S.tg, S.tt * S.tt * (3 - 2 * S.tt)) end
            local r = S.tl
            S.half = (math.abs(r.RightVector.Y) * S.sz.X + math.abs(r.UpVector.Y) * S.sz.Y + math.abs(r.LookVector.Y) * S.sz.Z) / 2
        end
        if S.fl then   -- oynayan parcalar (kanat, pervane, bacak...); durunca ilk haline doner
            local mv = not S.last or (S.pos - S.last).Magnitude > 5 * dt; S.last = S.pos
            local on = (S.drive or S.follow) and not S.fixing
            S.am = math.clamp((S.am or 0) + (on and 2 or -5) * dt, 0, 1)
            if on and S.ar and S.ar.yur and (S.drive or S.ai) then   -- yuruyus: adim hiza uyar, durunca bacaklar yere basar
                local h = S.ar.adim or 0
                S.ph = (S.ph or 0) + math.clamp(h, -4, 4) * dt; if h == 0 then S.am = math.max(0, S.am - 6 * dt) end
            elseif on then S.ph = (S.ph or 0) + (mv and (D.boost and 1.6 or 1) or 0.55) * dt end
            if not (S.mim and S.mim(S, dt)) then for _, f in pairs(S.fl) do f.M = f.H * GENV.MRLUK_MOT(f.e, S.ph or 0, S.am) * f.Hi end end   -- mim: ROBOT beni taklit eder
        end
        if S.pos.Y < S.minY then S.pos = Vector3.new(S.pos.X, S.minY, S.pos.Z) end   -- cok asagida oyun parcalari siler
        local T = target(S)
        if S.uc then D.ucAdim(S, dt) end
        if not S.u or now - S.tu > (now - S.t0 < 3 and 0.1 or 1) then units(S) end
        if S.fz then pcall(GENV.MRLUK_FIZ.pre, S.fz) end   -- izleyici: biz yazmadan once ne olmus
        mesafe(S); yaz(S, T)
        if S.fz then pcall(GENV.MRLUK_FIZ.post, S.fz) end
    end
    local function drop(S)
        if S.hold then pcall(function() S.hold:Disconnect() end); S.hold = nil end
        if S.mk then pcall(function() sethiddenproperty(LP, "SimulationRadius", 1e6) end) end   -- placer'in kendi degeri
        for _, q in ipairs(S.touch) do pcall(function() q.CanTouch = true end) end
        S.touch = {}
    end
    local function fix(S)
        S.auto = nil; S.drive = false; S.follow = nil; S.tk = nil; S.fixing = true
        do local n = 0; for _, p in ipairs(S.P) do if p.m.Parent and p.pp.Parent then n = 1 break end end
            if n == 0 then S.free = false; if S.fz then pcall(GENV.MRLUK_FIZ.stop, S.fz, "mod " .. D.denAd()); S.fz = nil end; drop(S); delCars(S); D.P = nil; S.bos = true return 0 end end   -- yapi silinmis: sabitlenecek bir sey yok
        if S.fz then pcall(GENV.MRLUK_FIZ.stop, S.fz, "mod " .. D.denAd()); S.fz = nil end
        task.wait(0.35)
        local t0 = os.clock()
        local all = anch(S.P, true, S)
        local tA = os.clock() - t0
        task.wait(0.3)
        S.free = false; drop(S); delCars(S)
        task.wait(0.4)
        D.arBit(S)
        local T, bad, worst, n = target(S), {}, 0, 0
        for _, p in ipairs(S.P) do if p.pp.Parent then
            n = n + 1
            local g = T * p.rel
            local d = (p.pp.Position - g.Position).Magnitude
            worst = math.max(worst, d)
            if d > 1.5 or not p.pp.Anchored then bad[#bad + 1] = p end
            local te = trackedBy[p.m]; if te then te.target = g.Position; te.paused = false end
        end end
        repair(S, bad, function(p) return T * p.rel end)
        collOn(S)
        if n < #S.P then log(string.format("YAPIYI SUR | %d blok surerken YOK OLMUS (sunucu silmis)", #S.P - n)); notify((#S.P - n) .. L(" blok s\u{00FC}rerken yok oldu!", " blocks vanished while driving!", " bloques desaparecieron!")) end
        log(string.format("YAPIYI SUR | SABITLENDI %d/%d | istek %.2f sn%s | en cok sapma %.1f stud%s", n - #bad, #S.P, tA, all and "" or " (cevap eksik)", worst, #bad > 0 and " | " .. #bad .. " blok normal yolla yerine gonderiliyor" or ""))
        return n - #bad
    end
    -- GOVDE DENEMESI: 1 eski (tek servo) | 2 cok servo | 3 + ayri istek, govde en son | 4 + 2 sn'de bir tekrar
    local DEN = {{"1 servo", "1 servo", "1 servo"}, {"\u{00C7}OK SERVO", "MULTI SERVO", "VARIOS"}, {"AYRI", "SEPARATE", "SEPARADO"}, {"TEKRAR", "REPEAT", "REPETIR"}}
    local DF = "MRLUK_Surus_deneme.txt"
    D.den = 2; D.denAd = function() return DEN[D.den][1] end
    pcall(function() local n = isfile(DF) and tonumber(readfile(DF)); if n and DEN[n] then D.den = n end end)
    local function denSec(n)
        D.den = n; pcall(function() writefile(DF, tostring(n)) end)
        if D.run then notify(L("Yeni y\u{00F6}ntem i\u{00E7}in DUR, sonra DEVAM'a bas", "Press STOP, then RESUME to apply", "Pulsa PARAR y luego SEGUIR")) end
    end
    local function kacServo(g) return #g.P >= 15 and 4 or 2 end
    -- parcalari en uzun eksende n bolume ayir
    local function bol(P, n)
        local a, b = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
        for _, p in ipairs(P) do local q = p.pp.Position; a = Vector3.new(math.min(a.X, q.X), math.min(a.Y, q.Y), math.min(a.Z, q.Z)); b = Vector3.new(math.max(b.X, q.X), math.max(b.Y, q.Y), math.max(b.Z, q.Z)) end
        local d = b - a
        local k = (d.X >= d.Y and d.X >= d.Z) and "X" or d.Y >= d.Z and "Y" or "Z"
        local l = table.clone(P); table.sort(l, function(x, y) return x.pp.Position[k] < y.pp.Position[k] end)
        local r = {}
        for i = 1, n do local t = {}; for j = math.floor(#l * (i - 1) / n) + 1, math.floor(#l * i / n) do t[#t + 1] = l[j] end if #t > 0 then r[#r + 1] = t end end
        return r
    end
    -- fizik izleyicisi: her ayri parcadan bir blok izlenir
    local function izle(S, gs)
        if S.fz or not GENV.MRLUK_FIZ then return end
        local l, big = {}, nil
        for _, g in ipairs(gs) do if not big or #g.P > #big.P then big = g end end
        for i, g in ipairs(gs) do if i <= 12 and g.P[1] then l[#l + 1] = {nm = g == big and "govde" or "parca" .. i, pp = g.P[1].pp, n = #g.P, cars = g.cars} end end
        local ok, t = pcall(GENV.MRLUK_FIZ.new, "surus " .. D.denAd(), l)
        if ok then S.fz = t else log("FIZIK HATASI: " .. tostring(t)) end
    end
    -- SERVOSUZ DENEME (acilista bir kez, tek parcayla): sabiti ac, yukari tut, kilitle; sunucuda da yukarida kaldiysa servo gerekmez.
    -- D.svz: "istek" = blogun kendisi icin istek yetiyor | false = servo sart
    local function svzDene(S, gs, tRF, qrf)
        if D.svz ~= nil then return end
        for _, x in ipairs(gs) do if x.ser then return end end   -- serbest bloklar beklerken dusmesin
        local g
        for _, x in ipairs(gs) do if not x.ser and not x.map and #x.out == 0 and x.P[1] and inPlot(S, x.P[1]) and x.P[1].pp.Anchored and (not g or #x.P < #g.P) then g = x end end
        if not g or #g.P > 20 then return end
        D.svz = false
        local p, t0 = g.P[1], os.clock(); local a = p.pp.CFrame; local y = a + Vector3.new(0, p.pp.Size.Magnitude + 4, 0)
        local rel = {}; for _, e in ipairs(g.P) do rel[e] = a:ToObjectSpace(e.pp.CFrame) end
        local tut = RunS.Heartbeat:Connect(function() for _, e in ipairs(g.P) do pcall(function() if not e.pp.Anchored then e.pp.AssemblyLinearVelocity = V0; e.pp.AssemblyAngularVelocity = V0; e.pp.CFrame = y * rel[e] end end) end end)
        local yol, oz, ok, son
        pcall(function()
            if not anch(g.P, false, S) then return end
            local ch = LP.Character; pcall(function() qrf:FireServer({{[1] = p.m, [5] = ch, [6] = true, [7] = false, [8] = true, [9] = false}}) end)
            if waitFor(function() return own(p.pp) == true end, 1) then yol = "istek"; task.wait(0.4) end   -- en cok 1 sn: kontrol gelmezse blok sunucuda dusuyor
            oz = own(p.pp)
        end)
        anch(g.P, true, S); tut:Disconnect(); task.wait(0.5)
        if p.pp.Parent then son = (p.pp.Position - y.Position).Magnitude; ok = yol ~= nil and p.pp.Anchored and son < 0.5 end   -- kilitlenince sunucudaki yer gorunur
        D.svz = ok and yol or false
        if not ok and not D.svzN then D.svzN = true; D.svz = nil end   -- bir hak daha: sonraki baslatmada yine denenir
        log(string.format("SERVOSUZ DENEME | sonuc: %s | kontrol %s (%s) | sunucuda fark %s | %.1f sn", ok and "CALISIYOR, servo takilmayacak" or "olmadi, servo kullanilacak", tostring(oz), yol or "gelmedi", son and string.format("%.1f stud", son) or "blok yok", os.clock() - t0))
        if p.pp.Parent and (p.pp.Position - a.Position).Magnitude > 0.05 then   -- blok eski yerine
            ensure("TrowelTool"); local ms, cf = {}, p.pp.CFrame; for i, e in ipairs(g.P) do ms[i] = e.m end
            for _ = 1, 3 do
                local fin; task.spawn(function() pcall(function() tRF:InvokeServer(ms, cf, a, "Move") end); fin = true end)
                waitFor(function() return fin and (p.pp.Position - a.Position).Magnitude < 0.1 end, 1.2)
                cf = p.pp.CFrame; if (cf.Position - a.Position).Magnitude < 0.1 then break end
            end
        end
    end
    -- kontrolu al. donus: S ya da nil, sebep
    local function take(models)
        local c = v2Ctx()
        if not c or not GENV.MRLUK_V2 then return nil, L("Arsa yok", "No plot", "Sin parcela") end
        local t0 = os.clock()
        if A.busy then for _, tn in ipairs(TOOLS) do ensure(tn) end else GENV.MRLUK_TOOLUP() end   -- placer calisirken araclar zaten elde
        local S = {c = c, P = {}, byM = {}, cars = {}, isCar = {}, rel = {}, touch = {}, tried = {}, left = 0, yaw = 0, t0 = t0}
        local bRF, tRF = rfOf("BuildingTool"), rfOf("TrowelTool", "OperationRF")
        S.pRF = rfOf("PropertiesTool", "SetPropertieRF")
        local qrf = RepS:FindFirstChild("InputLocalScript") and RepS.InputLocalScript:FindFirstChild("QueueBlocksRequest")
        if not (bRF and tRF and S.pRF and qrf) then return nil, L("Ara\u{00E7}lar eksik", "Tools missing", "Faltan herramientas") end
        pcall(function() if hum().Sit then hum().Sit = false; task.wait(0.2) end end)
        local function add(m) if not S.byM[m] and m.Parent and m:FindFirstChild("PPart") then local p = {m = m, pp = m.PPart, cf = m.PPart.CFrame}; S.byM[m] = p; S.P[#S.P + 1] = p; return true end end
        for _, m in ipairs(models) do add(m) end
        if #S.P == 0 then return nil, L("Blok yok", "No blocks", "Sin bloques") end
        -- yapistirilmis ama secilmemis komsular da gelir
        local gs
        for _ = 1, 4 do
            gs = groups(S)
            local more = false
            for _, g in ipairs(gs) do for _, m in ipairs(g.out) do more = add(m) or more end end
            if not more then break end
        end
        models = {}; for i, p in ipairs(S.P) do models[i] = p.m end
        S.ser = {}; local ih, sr = 0, 0   -- ih: servo isteyen parca sayisi
        for _, g in ipairs(gs) do g.ser = not g.map and g.P[1] and bosta(g.P[1].pp) or nil end
        guard(S, true); pcall(svzDene, S, gs, tRF, qrf)
        for _, g in ipairs(gs) do
            if g.ser or D.svz and not g.map and g.P[1] then g.car = true; g.ser = true; sr = sr + 1; for _, p in ipairs(g.P) do S.ser[p.m] = true end
            else ih = ih + 1 end
        end
        if sr > 0 then log(string.format("YAPIYI SUR | servosuz %d parca: servo takilmiyor, servo isteyen %d", sr, ih)) end
        for _, q in ipairs(A.queue) do if q.existing and S.byM[q.existing] then return nil, L("Bu yap\u{0131}n\u{0131}n kuyrukta i\u{015F}i var, bitsin", "This build has queued jobs, wait", "Esta obra tiene trabajos en cola, espera") end end
        guard(S, true)
        local bcf, bsz = groupAABB(models)
        local F0 = CFrame.new(bcf.Position)
        S.c0 = bcf.Position; S.pos = S.c0; S.F0 = F0; S.half = bsz.Y / 2; S.sz = bsz
        pcall(function() S.minY = WS.FallenPartsDestroyHeight + bsz.Y / 2 + 40 end); S.minY = math.min(S.minY or -1e9, S.c0.Y)
        for _, p in ipairs(S.P) do
            p.rel = F0:ToObjectSpace(p.cf)
            for _, q in ipairs(p.m:GetDescendants()) do if q:IsA("BasePart") then S.rel[q] = F0:ToObjectSpace(q.CFrame) end end
        end
        -- tasiyicilar
        local pool = {}
        for _, e in ipairs(GENV.MRLUK_POOL()) do for _ = 1, math.min(e.free, 600) do pool[#pool + 1] = e end end
        local function few(n) return L(string.format("Yap\u{0131} %d ayr\u{0131} par\u{00E7}a, bo\u{015F} ta\u{015F}\u{0131}y\u{0131}c\u{0131} %d", n, #pool), string.format("%d separate pieces, %d free carriers", n, #pool), string.format("%d piezas, %d portadores", n, #pool)) end
        local kop = {}   -- INF v2 ile cogaltilan servolar (arsa disinda bekler)
        D.eksik = nil
        if ih > #pool then
            pcall(function() kop = D.servoInf(c, ih - #pool) end)
            local ns = 0; for _, e in ipairs(pool) do if e.name == "Servo" then ns = ns + 1 end end
            if #kop > 0 and ns > 0 and GENV.MRLUK_Avail("Servo") < ns then pcall(GENV.MRLUK_InvEnsure, {Servo = ns}) end   -- eldekiler tekrar kullanilabilsin
            for _, m in ipairs(kop) do pool[#pool + 1] = {name = "Servo", own = 1, free = 1, size = 4, kopya = m} end
        end
        if ih > #pool then
            D.eksik = ih
            if #kop > 0 then pcall(function() ensure("DeleteTool"); GENV.MRLUK_V2.delete(c, kop) end) end
            return nil, few(ih)
        end
        local lift = false
        for _, g in ipairs(gs) do if g.map or not g.ser and not host(S, g) then lift = true end end
        for _, p in ipairs(S.P) do local te = trackedBy[p.m]; if te then te.paused = true end end
        local function free() for _, p in ipairs(S.P) do local te = trackedBy[p.m]; if te then te.paused = false end end end
        local why
        if lift then   -- arsa disindaki yapi: once Trowel ile arsaya
            local LL = S.P; if D.siki then LL = {}; for _, g in ipairs(gs) do if g.map or not g.ser and not host(S, g) then for _, p in ipairs(g.P) do LL[#LL + 1] = p end end end end
            local mn, mx = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
            for _, p in ipairs(LL) do
                local l = c.zone.CFrame:PointToObjectSpace(p.cf.Position)
                mn = Vector3.new(math.min(mn.X, l.X), math.min(mn.Y, l.Y), math.min(mn.Z, l.Z)); mx = Vector3.new(math.max(mx.X, l.X), math.max(mx.Y, l.Y), math.max(mx.Z, l.Z))
            end
            if mx.X - mn.X > c.zone.Size.X - 8 or mx.Z - mn.Z > c.zone.Size.Z - 8 then free() return nil, L("Yap\u{0131} arsaya s\u{0131}\u{011F}m\u{0131}yor, d\u{0131}\u{015F}ar\u{0131}dan al\u{0131}namaz", "Too big to bring into the plot", "No cabe en la parcela") end
            local sh = c.zone.CFrame:VectorToWorldSpace(Vector3.new(-(mn.X + mx.X) / 2, STAGE_Y - mn.Y, -(mn.Z + mx.Z) / 2))
            local function at(p) return p.pp.Parent and (p.pp.Position - p.cf.Position - sh).Magnitude < 2 end
            local function left() local l = {}; for _, p in ipairs(LL) do if not at(p) then l[#l + 1] = p end end return l end
            ensure("TrowelTool")
            local ck, lag = {}, false
            for i, p in ipairs(LL) do local q = math.ceil(i / 100); ck[q] = ck[q] or {}; table.insert(ck[q], p) end
            for _, l in ipairs(ck) do
                local ms = {}; for i, p in ipairs(l) do ms[i] = p.m end
                local fin; task.spawn(function() pcall(function() tRF:InvokeServer(ms, l[1].cf, l[1].cf + sh, "Move") end); fin = true end)
                waitFor(function() if not fin then return false end for _, p in ipairs(l) do if not at(p) then return false end end return true end, 1.5)
            end
            waitFor(function() return #left() == 0 end, 1 + #LL * 0.002)
            local rest = left()
            if #rest > 0 and not D.halt then
                local an = 0
                for i, p in ipairs(rest) do if i > 60 or D.halt then break end
                    local fin; task.spawn(function() pcall(function() tRF:InvokeServer({p.m}, p.cf, p.cf + sh, "Move"); an = an + 1 end); fin = true end)
                    waitFor(function() return fin and at(p) end, 0.6)
                end
                if #rest > 60 then an = #rest end
                lag = an < #rest   -- cevap gelmedi: esya suclu sayilmaz
                waitFor(function() return #left() == 0 end, 1.5); rest = left()
            end
            log(string.format("YAPIYI SUR | arsaya alma: %d/%d blok | %.2f sn", #LL - #rest, #LL, os.clock() - t0))
            do   -- gercekte ne olduysa liste ona gore duzelir
                local no, ch = {}, false
                for _, p in ipairs(rest) do no[p.m.Name] = true end
                for _, p in ipairs(LL) do local nm = p.m.Name
                    if not no[nm] and not GENV.MRLUK_IsReg(nm) then
                        GENV.MRLUK_NOTROW[nm] = nil
                        local r = GENV.MRLUK_ITEMRES and GENV.MRLUK_ITEMRES[nm]; if type(r) == "table" and r.GERI ~= true then r.GERI = true; r.K36 = true; ch = true end
                    end
                end
                if ch then pcall(function() writefile("MRLUK_Placer_esyatest.json", game:GetService("HttpService"):JSONEncode(GENV.MRLUK_ITEMRES)) end) end
            end
            if #rest > 0 and not lag and not D.halt then S.bad = {}; for i, p in ipairs(rest) do S.bad[i] = p.m end end
            if #rest == #LL then free() return nil, lag and L("Sunucu cevap vermedi, yap\u{0131}ya dokunulmad\u{0131}", "No server answer, build untouched", "Sin respuesta; sin cambios") or L("Trowel yap\u{0131}y\u{0131} almad\u{0131}, yap\u{0131}ya dokunulmad\u{0131}", "Trowel refused, build untouched", "La paleta no pudo; sin cambios"), S.bad end
            if #rest > 0 then   -- bir kismi gelmedi: gelenler eski yerine geri goturulur
                why = #rest .. L(" blok arsaya gelmedi, yap\u{0131} eski yerine konuyor", " blocks refused, restoring", " bloques no vinieron, restaurando")
                local no = {}; for _, p in ipairs(rest) do no[p] = true; S.byM[p.m] = nil; for _, q in ipairs(p.m:GetDescendants()) do S.rel[q] = nil end end
                local k = {}; for _, p in ipairs(S.P) do if not no[p] then k[#k + 1] = p end end
                S.P = k
            end
            if D.siki then for _, p in ipairs(LL) do if S.byM[p.m] then p.rel = p.rel + sh; for _, q in ipairs(p.m:GetDescendants()) do if S.rel[q] then S.rel[q] = S.rel[q] + sh end end end end
            else S.pos = S.c0 + sh end
        end
        local function giveup(w)
            local t = {}
            for i, g in ipairs(groups(S)) do if i <= 12 then t[#t + 1] = #g.P .. " blok " .. (g.car and "tasiyicili" or "TASIYICISIZ") end end
            log("YAPIYI SUR | vazgecildi: " .. tostring(w) .. " | parcalar: " .. table.concat(t, ", "))
            delCars(S); free()
            if lift then repair(S, S.P, function(p) return p.cf end) end   -- zaten arsaya alinmis: normal yolla eski yerine
            return nil, w, S.bad
        end
        local used = 0
        -- bir parcayi yerinde birak: kalani surulur
        local function leave(g, w)
            if S.free then anch(g.P, true, S) end
            local l, no = {}, {}
            for _, m in ipairs(g.cars) do if m.Parent then l[#l + 1] = m end; no[m] = true; S.isCar[m] = nil; for _, q in ipairs(m:GetDescendants()) do S.rel[q] = nil end end
            local k = {}; for _, m in ipairs(S.cars) do if not no[m] then k[#k + 1] = m end end S.cars = k
            if #l > 0 then ensure("DeleteTool"); GENV.MRLUK_V2.delete(c, l) end
            k = {}
            for _, p in ipairs(g.P) do no[p] = true; S.byM[p.m] = nil; for _, q in ipairs(p.m:GetDescendants()) do S.rel[q] = nil end; local te = trackedBy[p.m]; if te then te.paused = false end; S.bad = S.bad or {}; table.insert(S.bad, p.m) end
            for _, p in ipairs(S.P) do if not no[p] then k[#k + 1] = p end end
            S.P = k; S.u = nil; S.left = S.left + #g.P
            if lift then repair(S, g.P, function(p) return p.cf end) end
            log(string.format("YAPIYI SUR | %d blokluk parca yerinde birakildi: %s", #g.P, w))
        end
        local function put(need)
            local a, b = {}, {}
            for i, n in ipairs(need) do local e = pool[used + i]; if e and e.kopya then b[#b + 1] = n else a[#a + 1] = n end end
            if #a > 0 then
                local as = {}; for _, e in ipairs(pool) do if not e.kopya then as[#as + 1] = e end end   -- eldekiler
                S.used = used; putCars(S, as, a); used = S.used
            end
            if #b > 0 then used = used + #b; pcall(D.servoTasi, S, c, kop, b) end
        end
        local lastNeed = {}
        for round = 1, 4 do
            gs = groups(S)
            local need = {}
            for _, g in ipairs(gs) do if not g.car and pool[used + #need + 1] then local h = pick(S, g, pool[used + #need + 1]); if h then need[#need + 1] = {g = g, h = h} end end end
            if #need == 0 then break end
            if D.halt then return giveup("durduruldu") end
            put(need); lastNeed = need
            local tw = os.clock()
            while os.clock() - tw < 1 do
                local ok = true
                for _, g in ipairs(groups(S)) do if not g.car then ok = false break end end
                if ok then break end
                task.wait(0.15)
            end
        end
        if D.den > 1 and not D.halt then   -- GOVDEYE AYRI SERVOLAR: blok bolumlere ayrilir, her bolume bir tane
            local need = {}
            for _, g in ipairs(groups(S)) do
                local n = (g.car and not g.ser and #g.P >= 6) and math.min(kacServo(g), #g.P) - #g.cars or 0
                if n > 0 then for _, b in ipairs(bol(g.P, n)) do
                    g.yer = b
                    local e = pool[used + #need + 1]
                    local h = e and pick(S, g, e)
                    if h then need[#need + 1] = {g = g, h = h} end
                end g.yer = nil end
            end
            if #need > 0 then
                put(need)
                local want = #S.cars
                waitFor(function() local k = 0; for _, g in ipairs(groups(S)) do k = k + #g.cars end return k >= want end, 1.2)
                local k, bg = 0, {}; for _, g in ipairs(groups(S)) do k = k + #g.cars; for _, m in ipairs(g.cars) do bg[m] = true end end
                log(string.format("YAPIYI SUR | govdeye ek servo: istenen %d, bagli toplam %d/%d", #need, k, want))
                local l, kp = {}, {}; for _, m in ipairs(S.cars) do if bg[m] or not m.Parent then kp[#kp + 1] = m else l[#l + 1] = m; S.isCar[m] = nil end end
                if #l > 0 and #kp > 0 then S.cars = kp; ensure("DeleteTool"); GENV.MRLUK_V2.delete(c, l) end   -- baglanmayan ek servo kalmasin
            end
        end
        gs = groups(S)
        do   -- bagi gorunmeyen parca: son konan tasiyicisi yanindaysa yine denenir, yoksa yerinde kalir
            local any, no = false, {}
            for _, g in ipairs(gs) do
                if not g.car then
                    local has = {}; for _, p in ipairs(g.P) do has[p] = true end
                    for _, n in ipairs(lastNeed) do if n.m and n.m.Parent and has[n.h.p] then g.car = true; g.cars = {n.m}; g.near = true end end
                    if g.near then log("YAPIYI SUR | bag gorunmuyor, yine de deneniyor (" .. #g.P .. " blok)") end
                end
                if g.car then any = true else no[#no + 1] = g end
            end
            if not any then S.bad = {}; for _, p in ipairs(S.P) do table.insert(S.bad, p.m) end return giveup(L("Ta\u{015F}\u{0131}y\u{0131}c\u{0131} yap\u{0131}ya ba\u{011F}lanmad\u{0131}", "Carrier did not attach", "El portador no se uni\u{00F3}")) end
            for _, g in ipairs(no) do leave(g, "tasiyici baglanmadi") end
        end
        local function kapat(l)   -- istek ac/kapa: sadece acik olana TEK kez gider; once sunucudaki hali okunur
            local a = {}
            for _, m in ipairs(l) do local pp = m.Parent and not m.Name:find("Wheel") and m:FindFirstChild("PPart"); if pp and pp.CanCollide then a[#a + 1] = m end end
            if #a == 0 then return end
            coll(S, a)
            local function kalan() local n = 0; for _, m in ipairs(a) do if m.Parent and m.PPart.CanCollide then n = n + 1 end end return n end
            waitFor(function() return kalan() == 0 end, 1.2)
            log(string.format("YAPIYI SUR | servo carpismasi sunucuda kapandi: %d/%d", #a - kalan(), #a))
        end
        local function dress(l) kapat(l); for _, m in ipairs(l) do for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") then
            S.rel[q] = CFrame.new(S.pos):ToObjectSpace(q.CFrame)
            pcall(function() if not m.Name:find("Wheel") then q.CanCollide = false end q.CanTouch = false end)
        end end end end
        dress(S.cars)
        for q in pairs(S.rel) do if q.CanTouch then S.touch[#S.touch + 1] = q; pcall(function() q.CanTouch = false end) end end
        local cc = {}
        for _, p in ipairs(S.P) do if p.pp.CanCollide then cc[#cc + 1] = p.m end end
        S.cc = cc
        if #cc > 0 then coll(S, cc); waitFor(function() for _, m in ipairs(cc) do if m.Parent and m.PPart.CanCollide then return false end end return true end, 1.2) end
        if D.siki then   -- UCUS: carpismasi kapanmayan bir kez daha istenir, yine olmazsa o blok ucmaz
            local function acik() local l = {}; for _, m in ipairs(cc) do if m.Parent and m.PPart.CanCollide then l[#l + 1] = m end end return l end
            do   -- servo iki parcaya birden yapistiysa o parca ucmaz (sekil bozulmasin)
                local hd = {}; for m, r in pairs(D.siki.rel) do hd[m] = D.siki.cf0 * r end
                for _, g in ipairs(gs) do if g.car and not D.uygunMu({P = g.P}, hd, D.siki.an) then leave(g, "servo iki parcaya yapisti"); g.car = nil end end
            end
            local l = acik()
            if #l > 0 then coll(S, l); waitFor(function() return #acik() == 0 end, 1.5); l = acik() end
            local no = {}; for _, m in ipairs(l) do no[m] = true end
            if #l > 0 then for _, g in ipairs(gs) do if g.car then for _, p in ipairs(g.P) do if no[p.m] then leave(g, "icinden gecme acilmadi"); g.car = nil break end end end end end
            log(string.format("UCUS | icinden gecme acildi: %d/%d blok", #cc - #l, #cc))
        end
        pcall(GENV.MRLUK_HIDECAR, S.cars, S.pRF)
        if D.halt then drop(S); collOn(S) return giveup("durduruldu") end
        guard(S, true)
        pcall(function() sethiddenproperty(LP, "SimulationRadius", 1e9); sethiddenproperty(LP, "MaximumSimulationRadius", 1e9) end)
        S.hold = RunS.Heartbeat:Connect(function(dt) local ok, e = pcall(step, S, dt); if not ok and not S.err then S.err = true; log("YAPIYI SUR HATASI: " .. tostring(e)) end end)
        local rel = anch(S.P, false, S)
        S.free = true
        gs = (function() local r = {}; for _, g in ipairs(gs) do if g.car and g.P[1] and S.byM[g.P[1].m] then r[#r + 1] = g end end return r end)()
        -- kontrol: parca parca bakilir
        local function ctl(g)
            for _, m in ipairs(g.near and {} or g.cars) do local pp = m.Parent and m:FindFirstChild("PPart"); if pp and own(pp) ~= false then return true end end
            local p = g.P[1]; return p.pp.Parent ~= nil and own(p.pp) ~= false
        end
        local function badG() local r = {}; for _, g in ipairs(gs) do if not ctl(g) then r[#r + 1] = g end end return r end
        local function send(l, one)
            local ch, en = LP.Character, {}
            for _, g in ipairs(l) do if D.svz == "istek" and #g.cars == 0 and g.P[1] then en[#en + 1] = {[1] = g.P[1].m, [5] = ch, [6] = true, [7] = false, [8] = true, [9] = false} end for _, m in ipairs(g.cars) do if m.Parent then en[#en + 1] = {[1] = m, [5] = ch, [6] = true, [7] = false, [8] = true, [9] = false} end end end
            if one then for _, e in ipairs(en) do pcall(function() qrf:FireServer({e}) end); task.wait(0.05) end
            else for s0 = 1, #en, 50 do local q = {}; for k = s0, math.min(s0 + 49, #en) do q[#q + 1] = en[k] end; pcall(function() qrf:FireServer(q) end) end end
        end
        local function settled(t) task.wait(0.15); waitFor(function() return D.halt or #badG() == 0 end, t) end
        -- tasiyiciyi baska bloga al (all: parcanin her bloguna ayri tasiyici)
        local function swap(l, all)
            local its, del, no = {}, {}, {}
            for _, g in ipairs(l) do
                for _, p in ipairs(g.P) do its[#its + 1] = p end
                for _, m in ipairs(g.cars) do no[m] = true; S.isCar[m] = nil; if m.Parent then del[#del + 1] = m end; for _, q in ipairs(m:GetDescendants()) do S.rel[q] = nil end end
                g.cars = {}; g.near = nil
            end
            local k = {}; for _, m in ipairs(S.cars) do if not no[m] then k[#k + 1] = m end end S.cars = k; S.u = nil
            anch(its, true, S)
            if #del > 0 then ensure("DeleteTool"); GENV.MRLUK_V2.delete(c, del); waitFor(function() for _, m in ipairs(del) do if m.Parent then return false end end return true end, 1.5) end
            local need = {}
            for _, g in ipairs(l) do
                if all and #g.P <= 40 then for _, p in ipairs(g.P) do if pool[used + #need + 1] then need[#need + 1] = {g = g, h = {p = p, k = 0, pos = p.pp.Position}} end end
                elseif pool[used + #need + 1] then local h = pick(S, g, pool[used + #need + 1]); if h then need[#need + 1] = {g = g, h = h} end end
            end
            if #need > 0 then
                put(need); task.wait(0.4)
                local nw = {}
                for _, n in ipairs(need) do if n.m then n.g.cars[#n.g.cars + 1] = n.m; nw[#nw + 1] = n.m end end
                dress(nw); pcall(GENV.MRLUK_HIDECAR, nw, S.pRF); guard(S, true)
            end
            anch(its, false, S); S.u = nil
            for _, g in ipairs(l) do g.dev = 0 end
            send(l)
        end
        local got, how = false, ""
        if rel then
            for _, g in ipairs(gs) do g.dev = 0 end
            S.chk = gs
            izle(S, gs)
            if D.den >= 3 then   -- AYRI: kucukten buyuge, her parcaya kendi istegi; govde en son
                local o = table.clone(gs); table.sort(o, function(a, b) return #a.P < #b.P end)
                for _, g in ipairs(o) do send({g}); task.wait(0.25) end
            else send(gs) end
            if own(S.P[1].pp) == nil then task.wait(1.2) else settled(1.8) end
            local b = badG()
            if #b > 0 and not D.halt then send(b, true); settled(1.5); b = badG(); how = " | 2. istek" end
            if #b > 0 and not D.halt then swap(b); settled(1.8); b = badG(); how = " | tasiyici baska bloga alindi" end
            local function drift() local r = {}; for _, g in ipairs(b) do if (g.dev or 0) >= 0.3 or (g.P[1].pp.AssemblyRootPart or g.P[1].pp).Anchored then r[#r + 1] = g end end return r end
            local d = drift()
            if #d > 0 and not D.halt then swap(d, true); settled(2); b = badG(); d = drift(); how = " | her bloga ayri tasiyici" end
            local t = {}
            for i, g in ipairs(gs) do if i <= 12 and g.P[1] then t[#t + 1] = string.format("%d) %d blok, %d tasiyici, sahip %s, sabit %s, kayma %.2f", i, #g.P, #g.cars, tostring(own(g.P[1].pp)), tostring((g.P[1].pp.AssemblyRootPart or g.P[1].pp).Anchored), g.dev or 0) end end
            if #b > 0 or #gs > 1 or how ~= "" then log("YAPIYI SUR | parcalar: " .. table.concat(t, " | ") .. how) end
            if #b > #d and not D.halt then S.unsure = true; log("YAPIYI SUR | sahiplik gorunmuyor ama parca kaymiyor: yine de suruluyor") end
            got = #d < #gs
            if got then for _, g in ipairs(d) do leave(g, "kontrol alinamadi") end end
        end
        S.chk = nil; S.gs = gs; S.send = send
        izle(S, gs)
        S.pos = S.c0   -- arsaya alinmis yapi eski yerine doner
        S.tb = os.clock() - t0
        log(string.format("YAPIYI SUR | %d blok, %d ayri parca, %d tasiyici | %s | kontrol %s | %.2f sn", #S.P, #gs, #S.cars, lift and "arsa disindan alindi" or "arsa icinde", S.unsure and got and "BELIRSIZ (sahip gorunmuyor, kaymiyor)" or got and "ALINDI" or "ALINAMADI", S.tb))
        if why or not got or D.halt then fix(S) return nil, why or (D.halt and "durduruldu") or L("Kontrol al\u{0131}namad\u{0131}, yap\u{0131} eski yerine konuyor", "No control, putting the build back", "Sin control, vuelve a su sitio"), S.bad end
        if S.left > 0 then notify(S.left .. L(" blok al\u{0131}namad\u{0131}, yerinde kald\u{0131}. Kalan\u{0131} s\u{00FC}r\u{00FC}l\u{00FC}yor", " blocks could not be taken and stayed. Driving the rest", " bloques no se pudieron tomar. Se conduce el resto")) end
        return S
    end
    -- alinamayan esya: sil ve devam et / vazgec
    local function askDel(bad, models)
        do local b = {}; for _, m in ipairs(bad) do if not GENV.MRLUK_IsReg(m.Name) then b[#b + 1] = m end end bad = b end   -- normal bloklar icin silme sorulmaz, sadece esya
        local n, t = {}, {}
        for _, m in ipairs(bad) do if m.Parent then n[m.Name] = (n[m.Name] or 0) + 1 end end
        for k, v in pairs(n) do t[#t + 1] = k .. " x" .. v end
        table.sort(t)
        if #t == 0 or not GENV.MRLUK_TBAR then return end
        local more = #t > 3 and " +" .. #t - 3 or ""
        log("YAPIYI SUR | alinamayan: " .. table.concat(t, ", "))
        GENV.MRLUK_TBAR(table.concat(t, ", ", 1, math.min(3, #t)) .. more .. L(" al\u{0131}nam\u{0131}yor", " cannot be moved", " no se puede mover"), {
            {L("S\u{0130}L VE DEVAM ET", "DELETE AND GO ON", "BORRAR Y SEGUIR"), Color3.fromRGB(150, 55, 55), function()
                if D.run then return end
                if A.busy then notify(L("\u{00D6}nce koyma bitsin", "Wait for placing to finish", "Espera a que termine")) return end
                GENV.MRLUK_TBAR()
                local h = hand()
                ensure("DeleteTool"); GENV.MRLUK_V2.delete(v2Ctx(), bad)
                local ok = waitFor(function() for _, m in ipairs(bad) do if m.Parent then return false end end return true end, 5)
                park(h)
                log("YAPIYI SUR | " .. #bad .. " esya silindi: " .. tostring(ok))
                if not ok then notify(L("Silinemedi", "Could not delete", "No se pudo borrar")) return end
                local l = alive(models); setSel(l)
                if #l > 0 then run(l) end
            end},
            {L("VAZGE\u{00C7}", "CANCEL", "CANCELAR"), Color3.fromRGB(70, 60, 62), function() GENV.MRLUK_TBAR() end}})
    end
    -- SUR / BENI TAKIP ET (surerken de degisir)
    D.mode = function(fol, S)
        S = S or D.S; if not S then return end
        S.follow = fol and true or nil; S.follow0 = S.follow; S.drive = not fol
        lock(S, not fol)
        cam(S); draw()
    end
    -- opt.fl = {of = {[model] = kanat no}, h = {[no] = {cf = omuz (dunya), y = yon}}}: govdeye yapismamis kanatlar cirpar
    function wings(S, o)
        local wg, ok, n = {}, {}, 0
        for _, g in ipairs(S.gs or {}) do
            local w, same = nil, true
            for i, p in ipairs(g.P) do local k = o.of[p.m]; if i == 1 then w = k elseif k ~= w then same = false end end
            if w and same and o.h[w] then
                for _, p in ipairs(g.P) do if S.byM[p.m] then for _, q in ipairs(p.m:GetDescendants()) do wg[q] = w; ok[w] = true end end end
                for _, m in ipairs(g.cars) do for _, q in ipairs(m:GetDescendants()) do wg[q] = w end end
            elseif not same then log("OYNAYAN PARCA | bir parca govdeye yapismis, oynamayacak") end
        end
        local fl = {}
        for w in pairs(ok) do local H = S.F0:Inverse() * o.h[w].cf; fl[w] = {H = H, Hi = H:Inverse(), e = o.h[w].e, M = CFrame.new()}; n = n + 1 end
        log("OYNAYAN PARCA | " .. n)
        if n > 0 then S.wg = wg; S.fl = fl; S.u = nil; local lk = o.h[1].cf.LookVector; if math.abs(lk.Y) < 0.5 then S.fy = yawOf(lk) end end
    end
    -- R / T: yapiyi kameraya gore one / yana 90 derece yatir
    D.tilt = function(k)
        local S = D.S; if not S or S.fixing or S.auto or not (S.drive or S.follow) then return end
        local a = math.floor((yawOf(camF()) - S.yaw) / (math.pi / 2) + 0.5) * (math.pi / 2)
        local B = CFrame.Angles(0, a, 0)
        tiltTo(S, B * (k == "R" and CFrame.Angles(-math.pi / 2, 0, 0) or CFrame.Angles(0, 0, -math.pi / 2)) * B:Inverse() * (S.tg or S.tl or CFrame.new()))
    end
    table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
        if gp or not D.S or D.tkOn or UIS:GetFocusedTextBox() then return end
        local k = i.KeyCode == Enum.KeyCode.R and "R" or i.KeyCode == Enum.KeyCode.T and "T"
        if not k then return end
        local c = LP.Character
        for _, t in ipairs(c and c:GetChildren() or {}) do if t:IsA("Tool") and (t:GetAttribute("MRLUKAlet") or t.Name:sub(1, 4) == "MRLUK") then return end end   -- alet elde: tus aletin
        D.tilt(k)
    end))
    -- opt: follow | name | fl | to = {model, CFrame} (o blok oraya gelecek sekilde git ve sabitle)
    run = function(models, opt)
        opt = opt or {}
        if D.run then return end
        if not begin() then return end
        box(nil)
        local h0 = hand()
        D.siki = opt.hedef
        local ok, S, why, bad = pcall(take, models)
        GENV.MRLUK_SURLK = nil; D.siki = nil
        if not ok or not S then
            log("YAPIYI SUR | baslamadi: " .. tostring(ok and why or S)); notify(tostring(ok and why or S)); park(h0); finish(); if ok and bad then askDel(bad, alive(models)) end return
        end
        D.S = S
        local ok2, e2 = pcall(function()
            park(h0)
            if opt.to then
                local p = S.byM[opt.to[1]]
                if p then S.auto = autoOf(S, opt.to[2], p) else D.cmd = "fix" end
            else
                if opt.hedef then D.ucBas(S, opt.hedef) end
                S.name = opt.name; S.yz = opt.yz and opt.yz(S) or nil; S.ai = opt.ai
                if opt.fl then local k, e = pcall(wings, S, opt.fl); if not k then log("KANAT HATASI: " .. tostring(e)) end end
                local P = D.P   -- DEVAM: GERI DON ilk yere doner
                S.home0 = P and P.home and S.byM[P.home[1]] and P.home or {S.P[1].m, S.P[1].cf}
                D.P = {l = models, name = opt.name, home = S.home0, on = true}
                if opt.tele then D.tkBas(S, opt) else D.mode(opt.follow, S) end
            end
            draw()
            while not D.cmd do
                local h = hum()
                if D.halt then break end
                if not (h and h.Health > 0) then   -- olum: yapi yerinde tutulur, dogunca sabitlenir
                    log("YAPIYI SUR | karakter oldu, yapi tutuluyor"); S.drive = false; S.follow = nil; S.auto = nil; S.tk = nil
                    waitFor(function() local x = hum(); return x and x.Health > 0 and x ~= h and findTool("PropertiesTool") and findTool("DeleteTool") and true end, 20)
                    task.wait(0.3); if A.busy then for _, tn in ipairs(TOOLS) do ensure(tn) end else GENV.MRLUK_TOOLUP() end S.pRF = rfOf("PropertiesTool", "SetPropertieRF") or S.pRF
                    break
                end
                local n = 0; for _, p in ipairs(S.P) do if p.pp.Parent then n = n + 1 break end end
                if n == 0 then D.P = nil; log("YAPIYI SUR | yapi silinmis"); break end
                if D.den == 4 and S.send and os.clock() - (S.yen or 0) > 2 then S.yen = os.clock(); pcall(S.send, S.gs) end   -- TEKRAR: 2 sn'de bir
                task.wait(0.05)
            end
        end)
        if not ok2 then log("YAPIYI SUR HATASI: " .. tostring(e2)) end
        S.fixing = true; h0 = hand(); draw()
        local ok3, n = pcall(fix, S)
        if not ok3 then   -- blok serbest kalmasin: bir kez daha
            log("YAPIYI SUR HATASI (sabitleme): " .. tostring(n))
            pcall(anch, S.P, true, S); drop(S); pcall(delCars, S); pcall(collOn, S)
        end
        lock(S, false); if opt.tele then D.P = nil; D.tkBit() else cam(nil) end
        if S.fhs then D.setFH(D.fh) end
        if not opt.to then D.U[#D.U + 1] = {to = {S.P[1].m, S.P[1].cf}, l = models}; if #D.U > 30 then table.remove(D.U, 1) end end
        if D.P then D.P.on = nil; D.P.fol = S.follow0 end
        if not S.bos then notify(L("Sabitlendi: ", "Locked: ", "Fijada: ") .. tostring(ok3 and n or "?") .. " / " .. #S.P) end
        if opt.name then D.list = {} end   -- kartla acilan yapinin secim kutusu kalmasin
        park(h0); finish()
    end
    D.cluster = cluster
    -- ===== UCUS: her blok kendi servosuyla, hepsi ayni anda yeni yerine =====
    local function esit(a, b) return (a.Position - b.Position).Magnitude < 0.12 and a.UpVector:Dot(b.UpVector) > 0.999 and a.LookVector:Dot(b.LookVector) > 0.999 end
    D.bagli = function(ms)   -- oyunda birbirine bagli bloklar
        local c = v2Ctx(); if not c then return nil end
        local S = {c = c, P = {}, byM = {}, cars = {}, isCar = {}}
        for _, m in ipairs(ms) do local pp = m.Parent and m:FindFirstChild("PPart"); if pp and not S.byM[m] then local p = {m = m, pp = pp}; S.byM[m] = p; S.P[#S.P + 1] = p end end
        return groups(S)
    end
    -- grup oldugu gibi tasinabilir mi. hedef: {[model] = yer}, an: {[model] = uzuv}
    D.uygunMu = function(g, hedef, an)
        if g.map or g.out and #g.out > 0 then return false end
        local a = g.P[1]; local ha = a and hedef[a.m]; if not ha then return false end
        local T, k = ha * a.pp.CFrame:Inverse(), an and an[a.m]
        for i = 2, #g.P do local p = g.P[i]; local h = hedef[p.m]; if not h or an and an[p.m] ~= k or not esit(T * p.pp.CFrame, h) then return false end end
        return true
    end
    -- UCUSA HAZIRLIK: ayri yere gidecek parcalar birbirine degmesin ve bir servo iki parcaya yapismasin.
    -- Birlikte gidenler tek birim. Birimler renk renk (ayni renktekiler birbirinden uzak), her renk toplu istekle arsanin ustunde kendi bolmesine. donus: ayrilamayanlar
    D.ayir = function(hedef, an, tek)   -- tek: her blok kendi basina (sonra durmadan sekil degistirebilsin)
        local ms, kalan = {}, {}; for m in pairs(hedef) do ms[#ms + 1] = m end
        local gs = D.bagli(ms); local c = v2Ctx(); if not (gs and c) then return hedef end
        local V, t0 = Vector3.new, os.clock()
        local zc, zs = c.zone.CFrame, c.zone.Size; local zi = zc:Inverse()
        local ib = GENV.MRLUK_ItemBox and GENV.MRLUK_ItemBox("Servo"); local io = ib and ib.off and ib.off.Position or V(0, 0, 0)
        local sr = ib and math.max(ib.size.X / 2 + math.abs(io.X), ib.size.Y / 2 + math.abs(io.Y), ib.size.Z / 2 + math.abs(io.Z)) + 0.7 or 2.7   -- servo bloktan en cok bu kadar tasar
        local B, bir = {}, {}   -- bloklar, birimler
        local function ekle(p, u) local a, z = zi * p.pp.CFrame, p.pp.Size * 0.5; local r, y, l = a.RightVector, a.UpVector, a.LookVector
            local e = {m = p.m, pp = p.pp, cf = p.pp.CFrame, w0 = p.pp.Position, p = a.Position, u = u, h = V(math.abs(r.X) * z.X + math.abs(y.X) * z.Y + math.abs(l.X) * z.Z, math.abs(r.Y) * z.X + math.abs(y.Y) * z.Y + math.abs(l.Y) * z.Z, math.abs(r.Z) * z.X + math.abs(y.Z) * z.Y + math.abs(l.Z) * z.Z)}
            B[#B + 1] = e; u[#u + 1] = e end
        for _, g in ipairs(gs) do
            if D.uygunMu(g, hedef, an) and not (tek and #g.P > 1) then local u = {}; bir[#bir + 1] = u; for _, p in ipairs(g.P) do ekle(p, u) end
            else   -- ayni hareketi yapanlar bir birim
                local k = {}
                for _, p in ipairs(g.P) do
                    local T = hedef[p.m] * p.pp.CFrame:Inverse(); local d, r, f = T.Position, T.UpVector, T.LookVector
                    local q = string.format("%.0f %.0f %.0f|%.1f %.1f %.1f|%.1f %.1f %.1f|", d.X * 5, d.Y * 5, d.Z * 5, r.X, r.Y, r.Z, f.X, f.Y, f.Z) .. tostring(an and an[p.m])
                    if tek then q = p end
                    local u = k[q]; if not u then u = {zor = true}; k[q] = u; bir[#bir + 1] = u end; ekle(p, u)
                end
            end
        end
        -- hangi birimler birbirine fazla yakin
        local H, C = {}, 8
        local function yakin(a, b, x) local h1, h2 = a.h[x], b.h[x]; return math.abs(a.p[x] - b.p[x]) < math.max(h1 + h2 + 0.3, sr + 0.4 + math.max(h1, h2), 2 * sr + 0.3) end
        for _, e in ipairs(B) do
            local q = V(math.max(e.h.X, sr) + 0.4, math.max(e.h.Y, sr) + 0.4, math.max(e.h.Z, sr) + 0.4); local gor = {}
            for x = math.floor((e.p.X - q.X) / C), math.floor((e.p.X + q.X) / C) do for y = math.floor((e.p.Y - q.Y) / C), math.floor((e.p.Y + q.Y) / C) do for z = math.floor((e.p.Z - q.Z) / C), math.floor((e.p.Z + q.Z) / C) do local k = x .. "," .. y .. "," .. z; local t = H[k]; if not t then t = {}; H[k] = t end
                for _, o in ipairs(t) do if o.u ~= e.u and not gor[o] then gor[o] = true; if yakin(e, o, "X") and yakin(e, o, "Y") and yakin(e, o, "Z") then e.u.k = e.u.k or {}; o.u.k = o.u.k or {}; e.u.k[o.u] = true; o.u.k[e.u] = true end end end
                t[#t + 1] = e
            end end end
        end
        local L2 = {}; for _, u in ipairs(bir) do if u.k or u.zor then L2[#L2 + 1] = u end end
        if #L2 == 0 then return kalan end
        local mn, mx, nr = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9), 0
        for _, u in ipairs(L2) do
            local dolu = {}; for o in pairs(u.k or {}) do if o.r then dolu[o.r] = true end end
            local r = 1; while dolu[r] do r = r + 1 end; u.r = r; nr = math.max(nr, r)
            for _, e in ipairs(u) do mn = V(math.min(mn.X, e.p.X - e.h.X), math.min(mn.Y, e.p.Y - e.h.Y), math.min(mn.Z, e.p.Z - e.h.Z)); mx = V(math.max(mx.X, e.p.X + e.h.X), math.max(mx.Y, e.p.Y + e.h.Y), math.max(mx.Z, e.p.Z + e.h.Z)) end
        end
        local function hepsiKalan() for _, u in ipairs(L2) do for _, e in ipairs(u) do kalan[e.m] = true end end return kalan end
        local bo = sr * 2 + 2; local w = mx - mn + V(bo, bo, bo); local gx, gz = zs.X - 8 + bo, zs.Z - 8 + bo
        local nx, nz = math.floor(gx / w.X), math.floor(gz / w.Z)
        local ust = 0; for _, m in ipairs(c.myBlocks:GetChildren()) do local pp = m:FindFirstChild("PPart"); if pp then local l = zi * pp.Position; if math.abs(l.X) < zs.X / 2 and math.abs(l.Z) < zs.Z / 2 and l.Y < 700 then ust = math.max(ust, l.Y + pp.Size.Magnitude / 2) end end end
        for m, h in pairs(hedef) do local l = zi * h.Position; if math.abs(l.X) < zs.X / 2 + 20 and math.abs(l.Z) < zs.Z / 2 + 20 and l.Y < 900 then ust = math.max(ust, l.Y + m.PPart.Size.Magnitude / 2 + 4) end end   -- varilacak yerin de ustunde beklesinler
        if nx < 1 or nz < 1 or ust + 14 + math.ceil(nr / (nx * nz)) * w.Y > STAGE_Y + 300 then log("UCUS | ayirma icin yer yok") return hepsiKalan() end
        nx = math.min(nx, math.max(1, math.ceil(math.sqrt(nr)))); nz = math.min(nz, math.max(1, math.ceil(nr / nx)))
        ensure("TrowelTool"); local rf = rfOf("TrowelTool", "OperationRF"); if not rf then return hepsiKalan() end
        local top, tum = {}, {}
        for _, u in ipairs(L2) do
            local i = u.r - 1; local ix, iz2, iy = i % nx, math.floor(i / nx) % nz, math.floor(i / (nx * nz))
            local d = V((ix - (nx - 1) / 2) * w.X - (mn.X + mx.X) / 2, ust + 14 + iy * w.Y - mn.Y, (iz2 - (nz - 1) / 2) * w.Z - (mn.Z + mx.Z) / 2)
            for _, e in ipairs(u) do e.r = u.r; e.sh = zc:VectorToWorldSpace(d); tum[#tum + 1] = e end
        end
        local function geldi(e) return e.pp.Parent and (e.pp.Position - e.w0 - e.sh).Magnitude < 0.6 end
        local ist = 0
        for tur = 1, 3 do
            local pk, son = {}, {}
            for _, e in ipairs(tum) do if e.pp.Parent and not geldi(e) then local q = son[e.r]; if not q or #q >= (tur == 1 and 100 or 25) then q = {}; son[e.r] = q; pk[#pk + 1] = q end q[#q + 1] = e end end
            if #pk == 0 or D.halt then break end
            local uc = 0
            for _, q in ipairs(pk) do
                waitFor(function() return uc < (tur == 1 and 12 or tur == 2 and 4 or 1) end, 2); uc = uc + 1; ist = ist + 1
                local l = {}; for i, e in ipairs(q) do l[i] = e.m end
                task.spawn(function() pcall(function() rf:InvokeServer(l, q[1].cf, q[1].cf + q[1].sh, "Move") end); uc = uc - 1 end)
            end
            waitFor(function() return uc == 0 end, 2)
            waitFor(function() for _, e in ipairs(tum) do if not geldi(e) then return false end end return true end, tur == 1 and 0.4 or 1)
        end
        local n = 0; for _, e in ipairs(tum) do if not geldi(e) then kalan[e.m] = true; n = n + 1 end end
        log(string.format("UCUS | hazirlik: %d parca (%d blok) %d toplu istekle ayrildi, %d bolme, ayrilmayan %d | %.2f sn", #L2, #tum, ist, nr, n, os.clock() - t0))
        return kalan
    end
    -- u: {cf0 = yapinin yeri, rel = {[model] = yapidaki yer}, an = {[model] = uzuv}, h = {[uzuv] = {p, e}}, box, sure, duz, sabit = {[model] = yer}, bitti}
    D.ucBas = function(S, u)
        local st, n, top = {}, 0, 0
        for q in pairs(S.rel) do if q.Parent then st[q] = {cf = q.CFrame} end end
        local eski, sira = {}, {}
        for _, p in ipairs(S.P) do
            eski[p] = p.rel; n = n + 1; sira[p.m] = n; top = top + p.pp.Size.Magnitude * 0.6
            local R = u.rel[p.m] or u.cf0:ToObjectSpace(p.pp.CFrame)
            p.yeni = R
        end
        local sb = u.sabit or {}
        for _, g in ipairs(S.gs or {}) do local p = g.P[1]; if p then
            local K = p.yeni * eski[p]:Inverse()   -- grup tek parca doner / kayar
            local sab = sb[p.m] and sb[p.m] * p.yeni:Inverse()
            local function parca(m) for _, q in ipairs(m:GetDescendants()) do local r = S.rel[q]; if r then S.rel[q] = K * r; if st[q] then st[q].i = sira[p.m]; if sab then st[q].sb = sab * S.rel[q] end end end end end
            for _, x in ipairs(g.P) do parca(x.m) end
            for _, m in ipairs(g.cars) do parca(m) end
        end end
        for _, p in ipairs(S.P) do p.rel = p.yeni; p.yeni = nil; p.cf = u.cf0 * p.rel end
        S.F0 = u.cf0; S.pos = u.cf0.Position; S.yaw = yawOf(u.cf0.LookVector); S.av = nil; S.tl = nil; S.tg = nil; S.ar = nil; S.auto = nil; S.mim = nil
        D.sonP = {}; for _, p in ipairs(S.P) do D.sonP[p.m] = true end
        if u.box then S.sz = u.box; S.half = u.box.Y / 2 end
        S.F0 = CFrame.new(S.pos) * CFrame.Angles(0, S.yaw, 0)
        S.wg = nil; S.fl = nil; S.u = nil; S.fy = nil
        if u.h and next(u.h) then local h = {}; for k, w in pairs(u.h) do h[k] = {cf = S.F0 * CFrame.new(w.p[1], w.p[2], w.p[3]), e = w} end; local ok, e = pcall(wings, S, {of = u.an or {}, h = h}); if not ok then log("KANAT HATASI: " .. tostring(e)) end end
        local or_ = top / math.max(1, n) + 0.8   -- halkada blok araligi
        local R = math.clamp(math.sqrt(n * or_ * or_ / 6), 9, 34); local sat = math.max(4, math.floor(2 * math.pi * R / or_)); local kat = math.ceil(n / sat)
        local uc = {t = 0, st = st, sure = u.sure or (u.duz and 1.1 or 3), aci = 0, bitti = u.bitti}
        local function yum(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
        uc.f = function(q, h)
            local e = st[q]; if not e then return h end
            if e.sb then h = e.sb end
            if uc.son then return h end
            local g = ((e.i or 0) * 7 % 17) / 17 * 0.12; local x = math.clamp((uc.t - g) / 0.88, 0, 1)
            local a = e.cf
            if u.duz then local s = yum(x); local d = (h.Position - a.Position).Magnitude; return CFrame.new(a.Position:Lerp(h.Position, s) + Vector3.new(0, math.sin(math.pi * s) * math.min(14, d * 0.15), 0)) * rotOnly(a):Lerp(rotOnly(h), s) end
            local i = (e.i or 1) - 1; local k = math.floor(i / sat); local th = i % sat / sat * 2 * math.pi + uc.aci * (k % 2 == 0 and 1 or -1)
            local o = uc.me + Vector3.new(-math.sin(th) * R, (k - (kat - 1) / 2) * or_ + math.max(3, kat * or_ / 2), -math.cos(th) * R)
            local A, C = yum(x / 0.3), yum((x - 0.62) / 0.38)
            local W = rotOnly(a):Lerp(CFrame.Angles(0, th, 0), A):Lerp(rotOnly(h), C)
            return CFrame.new(a.Position:Lerp(o, A):Lerp(h.Position, C)) * W
        end
        uc.me = (hrpOf() or {Position = S.pos}).Position
        S.uc = uc
        log(string.format("UCUS | %d blok ayni anda kalkti (%d tasiyici)", n, #S.cars))
    end
    D.ucAdim = function(S, dt)
        local u = S.uc; if u.son then return end
        u.t = u.t + dt / u.sure * (S.fixing and 9 or 1); u.aci = u.aci + dt * 3.2
        local r = hrpOf(); if r then u.me = u.me:Lerp(r.Position, math.min(1, 12 * dt)) end
        if u.t >= 1 then u.son = true; local var = false; for _, e in pairs(u.st) do if e.sb then var = true break end end
            if not var then S.uc = nil end
            if u.bitti then task.spawn(u.bitti, S) end
        end
    end
    -- calisan yapidan bloklari ayir: olduklari yerde sabitlenir
    D.birak = function(S, no)
        local l, car, it = {}, {}, {}
        for _, g in ipairs(S.gs) do if g.P[1] and no[g.P[1].m] then for _, p in ipairs(g.P) do it[#it + 1] = p end for _, m in ipairs(g.cars) do car[m] = true; if m.Parent then l[#l + 1] = m end end end end
        if #it == 0 then S.uc = nil return end
        local sk = S.stuck; S.stuck = true
        anch(it, true, S)
        local iz2 = {}; for _, p in ipairs(it) do iz2[p] = true; S.byM[p.m] = nil; for _, q in ipairs(p.m:GetDescendants()) do S.rel[q] = nil end end
        for m in pairs(car) do S.isCar[m] = nil; for _, q in ipairs(m:GetDescendants()) do S.rel[q] = nil end end
        local k = {}; for _, p in ipairs(S.P) do if not iz2[p] then k[#k + 1] = p end end S.P = k
        k = {}; for _, m in ipairs(S.cars) do if not car[m] then k[#k + 1] = m end end S.cars = k
        k = {}; for _, g in ipairs(S.gs) do if not (g.P[1] and iz2[g.P[1]]) then k[#k + 1] = g end end S.gs = k
        S.u = nil; S.uc = nil; task.wait(0.15); S.stuck = sk
        if #l > 0 then ensure("DeleteTool"); GENV.MRLUK_V2.delete(S.c, l) end
        local cc = {}; for _, p in ipairs(it) do if not p.pp.CanCollide then cc[#cc + 1] = p.m end end; if #cc > 0 then coll(S, cc) end
        guard(S, true); log("UCUS | " .. #it .. " fazla blok yerine birakildi")
    end
    -- calisan yapiyi durdurmadan yeni sekle ucur. yzF: yeni hareket. donus: oldu mu
    D.donustur = function(S, u, yzF)
        if not S or S ~= D.S or S.fixing or S.uc or not S.follow then return false end
        local hd = {}; for m, r in pairs(u.rel) do hd[m] = u.cf0 * r end; for m, w in pairs(u.sabit or {}) do hd[m] = w end
        for _, g in ipairs(S.gs) do if not (g.car and D.uygunMu({P = g.P}, hd, u.an)) then return false end end
        D.ucBas(S, u); S.yz = yzF(S)
        return true
    end
    -- KAYNAK: servoyla gelen bloklar birbirine deyiyor ama oyun baglamadiysa, oldugu yerde Move istegi baglatir (yer degismez)
    D.kaynat = function(ms)
        local gs = D.bagli(ms); local rf = rfOf("TrowelTool", "OperationRF"); if not (gs and rf) then return end
        local function say(g2)   -- degen ama bagli olmayan ciftler
            local H, b, n = {}, {}, 0
            for i, g in ipairs(g2) do for _, p in ipairs(g.P) do
                local a, z = p.pp.CFrame, p.pp.Size * 0.5; local r, u, l, o = a.RightVector, a.UpVector, a.LookVector, a.Position
                local e = {m = p.m, pp = p.pp, g = i, p = o, h = Vector3.new(math.abs(r.X) * z.X + math.abs(u.X) * z.Y + math.abs(l.X) * z.Z, math.abs(r.Y) * z.X + math.abs(u.Y) * z.Y + math.abs(l.Y) * z.Z, math.abs(r.Z) * z.X + math.abs(u.Z) * z.Y + math.abs(l.Z) * z.Z)}
                local gor = {}
                for x = math.floor((o.X - e.h.X) / 8), math.floor((o.X + e.h.X) / 8) do for y = math.floor((o.Y - e.h.Y) / 8), math.floor((o.Y + e.h.Y) / 8) do for q = math.floor((o.Z - e.h.Z) / 8), math.floor((o.Z + e.h.Z) / 8) do local k = x .. "," .. y .. "," .. q; local t = H[k]; if not t then t = {}; H[k] = t end
                    for _, w in ipairs(t) do if w.g ~= i and not gor[w] then gor[w] = true; local dx, dy, dz = w.h.X + e.h.X - math.abs(w.p.X - o.X), w.h.Y + e.h.Y - math.abs(w.p.Y - o.Y), w.h.Z + e.h.Z - math.abs(w.p.Z - o.Z)
                        if dx > -0.03 and dy > -0.03 and dz > -0.03 and (dx > 0.2 and 1 or 0) + (dy > 0.2 and 1 or 0) + (dz > 0.2 and 1 or 0) >= 2 then n = n + 1; b[w] = true; b[e] = true end end end
                    t[#t + 1] = e
                end end end
            end end
            return n, b
        end
        local n0, b = say(gs); if n0 == 0 then return end
        local l = {}; for e in pairs(b) do if e.pp.Anchored then l[#l + 1] = e end end
        table.sort(l, function(x, y) if x.g ~= y.g then return x.g < y.g end return x.p.Y < y.p.Y end)
        local h, uc = hand(), 0; ensure("TrowelTool")
        for i = 1, #l, 100 do
            local t = {}; for j = i, math.min(#l, i + 99) do t[#t + 1] = l[j].m end; local cf = l[i].pp.CFrame
            waitFor(function() return uc < 4 end, 2); uc = uc + 1
            task.spawn(function() pcall(function() rf:InvokeServer(t, cf, cf, "Move") end); uc = uc - 1 end)
        end
        waitFor(function() return uc == 0 end, 3); task.wait(0.2); park(h)
        log(string.format("KAYNAK | degen ama bagli olmayan %d cift -> Move sonrasi %d (%d blok)", n0, (say(D.bagli(ms) or {})), #l))
    end
    -- bloklari servoyla ayni anda verilen yere gotur ve sabitle (cok bloksa parti parti). donus: yerine gelmeyenler
    D.tasi = function(hedef, ad)
        local t0 = os.clock()
        local function gelmeyen() local l = {}; for m, w in pairs(hedef) do local pp = m.Parent and m:FindFirstChild("PPart"); if pp and not ((pp.Position - w.Position).Magnitude < 0.3 and pp.Anchored and pp.CFrame.UpVector:Dot(w.UpVector) > 0.99 and pp.CFrame.LookVector:Dot(w.LookVector) > 0.99) then l[#l + 1] = m end end return l end
        local top, parti = #gelmeyen(), 300
        if top == 0 or D.run then return gelmeyen() end
        local h2 = {}; for _, m in ipairs(gelmeyen()) do h2[m] = hedef[m] end
        D.durB = nil; D.tasDur = nil; local kal = D.ayir(h2); if D.durB then D.tasDur = true end
        local dene = 0
        while dene < 12 and not GENV.MRLUK_HALT and not D.tasDur do
            dene = dene + 1
            local ms = {}; for _, m in ipairs(gelmeyen()) do if not kal[m] then ms[#ms + 1] = m end end
            if #ms == 0 then break end
            local gs, l, say = D.bagli(ms) or {}, {}, 0
            for _, g in ipairs(gs) do if D.uygunMu(g, hedef) then if say < parti then say = say + 1; for _, p in ipairs(g.P) do l[#l + 1] = p.m end end else for _, p in ipairs(g.P) do kal[p.m] = true end end end
            if #l == 0 then break end
            local o = Vector3.new(0, 0, 0); for _, m in ipairs(l) do o = o + hedef[m].Position end
            local cf0 = CFrame.new(o * (1 / #l)); local rel = {}; for _, m in ipairs(l) do rel[m] = cf0:ToObjectSpace(hedef[m]) end
            D.eksik = nil; D.durB = nil; local vardi
            run(l, {name = ad or L("TA\u{015E}IMA", "MOVING", "MOVER"), follow = true, yz = function() return function() end end, hedef = {cf0 = cf0, rel = rel, duz = true, bitti = function(S2) if not S2.fixing then vardi = true end; D.cmd = "fix" end}})
            if not vardi and not D.eksik and not D.halt and D.durB then D.tasDur = true end
            D.P = nil; draw()
            waitFor(function() return not A.busy and #A.queue == 0 end, 30)
            local k2 = #gelmeyen()
            if D.eksik then   -- servo yetmedi ve cogalmadi: eldeki kadariyla
                local v = GENV.MRLUK_SERVOVAR(); if v < 1 or say / v > 8 or parti == v then break end; parti = v
            else for _, m in ipairs(l) do local pp = m.Parent and m:FindFirstChild("PPart"); if pp and (pp.Position - hedef[m].Position).Magnitude >= 0.3 then kal[m] = true end end end
        end
        local r = gelmeyen()
        if not GENV.MRLUK_HALT and not D.tasDur then local l = {}; for m in pairs(h2) do if m.Parent then l[#l + 1] = m end end; local ok, e = pcall(D.kaynat, l); if not ok then log("KAYNAK HATASI: " .. tostring(e)) end end
        log(string.format("UCUS | tasima bitti: %d/%d yerinde | %.1f sn", top - #r, top, os.clock() - t0))
        return r
    end
    -- INF v2: eksik servo kadar kopya uretir. donus: arsa disinda bekleyen servo modelleri
    D.servoInf = function(c, k)
        local V, T = GENV.MRLUK_V2, GENV.MRLUK_TRW
        if not (V and V.plan and V.cyc and T) or (GENV.MRLUK_CARN("Servo")) < 1 then log("SERVO INF | yapilamaz (sahip " .. tostring((GENV.MRLUK_CARN("Servo"))) .. ")") return {} end
        notify(L("Servo yetmiyor: INF v2 ile ", "Not enough servos: copying ", "Faltan servos: copiando ") .. k .. L(" servo \u{00E7}o\u{011F}alt\u{0131}l\u{0131}yor", " with INF v2", " con INF v2"))
        local t0, js = os.clock(), {}
        for i = 1, k do js[i] = {name = "Servo", zone = c.zone, worldCF = c.zone.CFrame * CFrame.new(((i - 1) % 10 - 4.5) * 5, 20 + math.floor((i - 1) / 10) * 5, 0)} end
        GENV.MRLUK_HALT = nil
        local _, flat = V.plan(c, "Servo", js, 1, true)
        local ok, l = pcall(V.cyc, c, "Servo", flat)
        if ok and l == nil and not D.halt then   -- disari cikarma olmuyor: ayna yontemi (en az 2 bos servo ister)
            local av = GENV.MRLUK_Avail("Servo"); if av < 2 then av = GENV.MRLUK_InvEnsure({Servo = 2}).Servo or 0 end
            if av >= 2 then _, flat = V.plan(c, "Servo", js, 1); ok, l = pcall(V.dup, c, "Servo", flat, av) end
        end
        if GENV.MRLUK_ETA then GENV.MRLUK_ETA.v2 = nil end
        if not ok then log("SERVO INF HATA: " .. tostring(l)); l = nil end
        GENV.MRLUK_TOOLUP(); A.toolsReady = false
        log(string.format("SERVO INF | istenen %d, cogalan %d | %.1f sn", k, l and #l or 0, os.clock() - t0))
        return l or {}
    end
    -- kopya servolari parcalarin yanina tasir ve serbest birakir
    D.servoTasi = function(S, c, kop, need)
        local rf = rfOf("TrowelTool", "OperationRF"); if not rf then return end
        ensure("TrowelTool")
        local l = {}
        for _, n in ipairs(need) do
            local m; repeat m = table.remove(kop, 1) until not m or (m.Parent and m:FindFirstChild("PPart"))
            if m then l[#l + 1] = {n = n, m = m, pp = m.PPart, to = c.zone.CFrame * CFrame.new(c.zone.CFrame:PointToObjectSpace(n.h.pos)) * GENV.MRLUK_COFF("Servo")} end
        end
        local function geldi(e) return e.pp.Parent and (e.pp.Position - e.to.Position).Magnitude < 1.5 end
        for tur = 1, 3 do
            local uc, sin = 0, tur == 1 and 24 or tur == 2 and 8 or 1
            for _, e in ipairs(l) do if not geldi(e) then
                waitFor(function() return uc < sin end, 1.5); uc = uc + 1
                task.spawn(function() pcall(function() rf:InvokeServer({e.m}, e.pp.CFrame, e.to, "Move") end); uc = uc - 1 end)
            end end
            waitFor(function() if uc > 0 then return false end for _, e in ipairs(l) do if not geldi(e) then return false end end return true end, 1.5)
        end
        local k = {}
        for _, e in ipairs(l) do if geldi(e) then e.n.m = e.m; k[#k + 1] = e; if not S.isCar[e.m] then S.isCar[e.m] = true; S.cars[#S.cars + 1] = e.m end end end
        guard(S, true)
        anch(k, false, S)
        log(string.format("SERVO INF | kopya servo yerinde %d/%d", #k, #need))
    end
    D.start = function() local l = alive(D.list); if #l == 0 then notify(L("\u{00D6}nce YAPI SE\u{00C7}'e bas, yap\u{0131}na t\u{0131}kla", "Press SELECT first, then click your build", "Pulsa ELEGIR y haz clic en tu obra")) return end run(l) end
    D.clk = clk
    D.go = function(l, o) setSel(l, true); run(alive(l), o) end   -- SURUS kartlari
    D.stop = function()   -- birak: oldugu yerde sabitlenir; donus: bitti mi
        D.durB = true; if D.S then D.cmd = "fix" elseif D.run then D.halt = true end
        return waitFor(function() return not D.run end, 40)
    end
    -- DUR / DEVAM: dururken yapi sabit, pencere acik kalir
    D.dur = function()
        local P = D.P
        D.durB = true
        if D.S then if not D.S.fixing then D.cmd = "fix" end
        elseif D.run then D.halt = true
        elseif P then
            local l = alive(P.l)
            if #l == 0 then D.P = nil; draw() return end
            if P.name and D.cont and D.cont(l) then return end
            run(l, {name = P.name, follow = P.fol})
        end
    end
    D.back = function()   -- GERI DON: suruse basladigi yere gider, sabitlenir
        local S, P = D.S, D.P
        if S and S.home0 and not S.fixing then
            local p = S.byM[S.home0[1]]
            if p then S.auto = autoOf(S, S.home0[2], p) end
        elseif P and P.home and not D.run and P.home[1].Parent then run(alive(P.l), {to = P.home}) end
    end
    -- ===== FARE =====
    local function press(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
    table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
        if gp or not press(i) then return end
        if D.run or not D.pick then return end
        D.pickT = os.clock(); local m = under(); if not m then return end
        D.down = {x = mouse.X, y = mouse.Y, m = m}
    end))
    table.insert(conns, UIS.InputEnded:Connect(function(i)
        if not press(i) then return end
        local w = D.down; D.down = nil
        if w and D.pick and not D.run and math.abs(mouse.X - w.x) + math.abs(mouse.Y - w.y) < 14 then task.spawn(function()   -- tik: o yapiyi ekle / cikar
            D.P = nil
            local cl, l = cluster(w.m), {}
            local has = D.sel[w.m]
            local rm = {}; if has then for _, m in ipairs(cl) do rm[m] = true end end
            for _, m in ipairs(D.list) do if not rm[m] then l[#l + 1] = m end end
            if not has then for _, m in ipairs(cl) do if not D.sel[m] then l[#l + 1] = m end end end
            setSel(l)
        end) end
    end))
    -- ===== PANEL =====
    local GRN, GRY, BLU, RED = Color3.fromRGB(45, 120, 70), Color3.fromRGB(70, 60, 62), Color3.fromRGB(50, 80, 130), Color3.fromRGB(150, 55, 55)
    D.leave = function() if D.pick and not D.run and not D.tkOn then D.pick = nil; setSel({}); clk(); draw() end end   -- sekmeden cikinca secim modu kapanir
    D.embed = function(par, order)   -- SURUS sekmesinin alt kismi
        local w = Instance.new("Frame", par); w.Size = UDim2.new(1, -4, 0, 182); w.LayoutOrder = order; w.BackgroundColor3 = Color3.fromRGB(28, 29, 37); w.BorderSizePixel = 0; corner(w, UDim.new(0, 8))
        local function el(cls, x, y, wd, h, txt, col)
            local e = Instance.new(cls, w); e.Position = UDim2.new(x / 232, 0, 0, y); e.Size = UDim2.new(wd / 232, 0, 0, h); e.Font = Enum.Font.GothamBold; e.TextSize = 11; e.TextColor3 = Color3.new(1, 1, 1); e.Text = txt or ""; e.BorderSizePixel = 0
            if col then e.BackgroundColor3 = col; corner(e, UDim.new(0, 5)) else e.BackgroundTransparency = 1; e.TextXAlignment = Enum.TextXAlignment.Left end
            return e
        end
        local function bt(x, y, wd, h, txt, col, fn) local b = el("TextButton", x, y, wd, h, txt, col); b.MouseButton1Click:Connect(function() fn(); draw() end) return b end
        el("TextLabel", 10, 5, 180, 20, L("KEND\u{0130} YAPIMI S\u{00DC}R", "DRIVE MY OWN BUILD", "CONDUCIR LA M\u{00CD}A")).TextSize = 12
        local st = el("TextLabel", 10, 26, 214, 28); st.TextWrapped = true; st.TextColor3 = Color3.fromRGB(170, 200, 170)
        local bP = bt(8, 58, 104, 26, "", BLU, function()
            if D.run then return end
            D.pick = not D.pick or nil
            if D.pick then pcall(function() hum():UnequipTools() end) end
            clk()
        end)
        local bY = bt(120, 58, 104, 26, "", BLU, function() D.yon = not D.yon end)
        bt(8, 88, 216, 22, L("SE\u{00C7}\u{0130}M\u{0130} BIRAK", "CLEAR SELECTION", "QUITAR SELECCI\u{00D3}N"), GRY, function() if not D.run then D.P = nil; setSel({}) end end)
        local bG = bt(8, 114, 216, 30, "", GRN, function() if D.run or (D.P and not D.P.name) then task.spawn(D.dur) else task.spawn(D.start) end end); bG.TextSize = 13
        local bK = bt(8, 148, 216, 28, "", Color3.fromRGB(28, 110, 150), function() D.tkAc() end); bK.TextSize = 12
        D.draw = function()
            if D.pbar then D.pbar() end
            bK.Text = L("TELEK\u{0130}NEZ\u{0130}", "TELEKINESIS", "TELEQUINESIS") .. (D.tkOn and L(": A\u{00C7}IK", ": ON", ": S\u{00CD}") or ""); bK.BackgroundColor3 = D.tkOn and GRN or Color3.fromRGB(28, 110, 150)
            bP.Text = D.pick and L("yap\u{0131}na t\u{0131}kla...", "click your build...", "haz clic en tu obra...") or L("YAPI SE\u{00C7}", "SELECT", "ELEGIR"); bP.BackgroundColor3 = D.pick and GRN or BLU
            bY.Text = D.yon and L("Y\u{00F6}n: kamera", "Turn: camera", "Giro: c\u{00E1}mara") or L("Y\u{00F6}n: sabit", "Turn: fixed", "Giro: fijo")
            bG.Text = D.S and L("DUR", "STOP", "PARAR") or D.run and "..." or (D.P and not D.P.name) and L("DEVAM", "RESUME", "SEGUIR") or L("S\u{00DC}R", "DRIVE", "CONDUCIR"); bG.BackgroundColor3 = D.S and Color3.fromRGB(170, 100, 30) or GRN
            st.Text = D.S and L("S\u{00FC}r\u{00FC}l\u{00FC}yor: ", "Driving: ", "Conduciendo: ") .. #D.S.P .. L(" blok, ", " blocks, ", " bloques, ") .. #D.S.cars .. L(" ta\u{015F}\u{0131}y\u{0131}c\u{0131}", " carriers", " portadores")
                or D.run and (A.busy and L("Placer\u{2019}\u{0131}n turu bitince al\u{0131}nacak...", "Starts after the placer finishes its round...", "Empieza cuando el placer termine su ronda...") or L("Bekle...", "Wait...", "Espera..."))
                or #D.list > 0 and #D.list .. L(" blok se\u{00E7}ili", " blocks selected", " bloques elegidos")
                or L("YAPI SE\u{00C7}'e bas, yap\u{0131}na t\u{0131}kla", "Press SELECT, click your build", "Pulsa ELEGIR y haz clic en tu obra")
        end
        draw()
    end
    -- ===== SURUS PENCERESI: sadece surerken gorunur =====
    do
        local PUR, BL2, KEY, LIT, ORG = Color3.fromRGB(83, 74, 183), Color3.fromRGB(24, 95, 165), Color3.fromRGB(43, 47, 60), Color3.fromRGB(80, 200, 120), Color3.fromRGB(215, 120, 25)
        local w = Instance.new("Frame", gui); w.Name = "MRLUK_Surus"; w.Size = UDim2.new(0, 192, 0, 162); w.Position = UDim2.new(1, -210, 1, -200); w.BackgroundColor3 = Color3.fromRGB(22, 24, 31); w.BackgroundTransparency = 0.05; w.BorderSizePixel = 0; w.Active = true; w.Visible = false; corner(w, UDim.new(0, 8))
        local sk = Instance.new("UIStroke", w); sk.Color = Color3.fromRGB(55, 138, 221); sk.Thickness = 1; sk.Transparency = 0.4
        if GENV.MRLUK_MOB then pcall(function() local u = Instance.new("UIScale", w); u.Scale = math.clamp(WS.CurrentCamera.ViewportSize.Y / 380, 0.85, 1.25) end) end
        local function el(cls, x, y, wd, h, txt, size, c)
            local e = Instance.new(cls, w); e.Position = UDim2.new(0, x, 0, y); e.Size = UDim2.new(0, wd, 0, h); e.Font = Enum.Font.GothamBold; e.TextSize = size; e.TextColor3 = Color3.new(1, 1, 1); e.Text = txt; e.BorderSizePixel = 0
            if c then e.BackgroundColor3 = c; e.AutoButtonColor = false; corner(e, UDim.new(0, 5)) else e.BackgroundTransparency = 1; e.TextXAlignment = Enum.TextXAlignment.Left end
            return e
        end
        local ti = el("TextLabel", 7, 3, 84, 16, "", 10); ti.TextTruncate = Enum.TextTruncate.AtEnd
        local ss = el("TextLabel", 92, 3, 74, 16, "", 9); ss.TextXAlignment = Enum.TextXAlignment.Right; ss.TextColor3 = Color3.fromRGB(151, 196, 89)
        el("TextButton", 171, 4, 16, 14, "X", 9, Color3.fromRGB(163, 45, 45)).MouseButton1Click:Connect(function() D.hid = true; draw() end)   -- sadece pencere kapanir, surme devam eder
        local K = {}
        for _, e in ipairs({{"Q", L("SOLA\nD\u{00D6}N", "TURN\nLEFT", "GIRAR\nIZQ"), 6, 22, PUR}, {"W", L("\u{0130}LER\u{0130}", "FORWARD", "ADELANTE"), 50, 22, KEY}, {"E", L("SA\u{011E}A\nD\u{00D6}N", "TURN\nRIGHT", "GIRAR\nDER"), 94, 22, PUR}, {"A", L("SOL", "LEFT", "IZQ"), 6, 52, KEY}, {"S", L("GER\u{0130}", "BACK", "ATR\u{00C1}S"), 50, 52, KEY}, {"D", L("SA\u{011E}", "RIGHT", "DER"), 94, 52, KEY}, {"Space", L("YUKARI", "UP", "SUBIR"), 140, 22, BL2}, {"LeftControl", L("A\u{015E}A\u{011E}I", "DOWN", "BAJAR"), 140, 52, BL2}}) do
            local wd = #e[1] > 1 and 46 or 42
            local b = el("TextButton", e[3], e[4], wd, 28, e[2], 8, e[5])
            b.InputBegan:Connect(function(i) if press(i) then D.pad[e[1]] = true end end)
            b.InputEnded:Connect(function(i) if press(i) then D.pad[e[1]] = nil end end)
            b.MouseLeave:Connect(function() D.pad[e[1]] = nil end)
            if e[1] == "Space" then b.MouseButton1Click:Connect(function() if D.arb then D.arCevir() end end) end   -- arabada: on tarafi 90 derece cevir
            K[#K + 1] = {n = e[1], b = b, c = e[5]}
        end
        el("TextButton", 6, 84, 24, 22, "R", 10, PUR).MouseButton1Click:Connect(function() D.tilt("R") end)
        el("TextButton", 33, 84, 24, 22, "T", 10, PUR).MouseButton1Click:Connect(function() D.tilt("T") end)
        local bB = el("TextButton", 60, 84, 38, 22, "BOOST", 8, KEY); bB.MouseButton1Click:Connect(function() D.boost = not D.boost or nil; draw() end)
        el("TextButton", 101, 84, 38, 22, L("GER\u{0130} D\u{00D6}N", "GO BACK", "VOLVER"), 7, Color3.fromRGB(120, 60, 40)).MouseButton1Click:Connect(function() task.spawn(D.back) end)
        local bD = el("TextButton", 142, 84, 44, 22, "", 9, RED); bD.MouseButton1Click:Connect(function() task.spawn(D.dur) end)
        local hl = el("TextLabel", 8, 40, 130, 22, "", 10)
        local bM = el("TextButton", 6, 110, 92, 20, "", 8, KEY); bM.MouseButton1Click:Connect(function() denSec(D.den % #DEN + 1); draw() end)
        local fz = el("TextLabel", 102, 110, 84, 20, "", 8); fz.TextWrapped = true
        local bA = el("TextButton", 6, 134, 180, 22, "", 9, KEY); bA.MouseButton1Click:Connect(function() D.arbAc() end)
        D.hud = function()
            local S = D.S
            local P = D.P
            local go = S and (S.drive or S.follow) and not S.fixing
            if D.TK then D.TK.hud() end
            local on = P and not D.hid and not D.tkOn or false
            if not on and w.Visible then for n in pairs(D.pad) do D.pad[n] = nil end end
            w.Visible = on
            if not on then return end
            bM.Text = L("G\u{00F6}vde: ", "Body: ", "Cuerpo: ") .. L(unpack(DEN[D.den]))
            ti.Text = P.name or L("Yap\u{0131}n", "Your build", "Tu construcci\u{00F3}n")
            local fo = go and S.follow == true
            ss.Text = fo and L("Takip ediyor", "Following", "Siguiendo") or go and L("S\u{00FC}r\u{00FC}l\u{00FC}yor", "Driving", "Conduciendo") or D.run and L("Bekle...", "Wait...", "Espera...") or L("Durdu, sabit", "Stopped, locked", "Parada, fija")
            for _, e in ipairs(K) do if e.c == KEY then e.b.Visible = not fo end end
            bB.Visible = not fo; hl.Visible = fo
            local ar = D.arb and not fo
            bA.Text = L("ARABA MODU: ", "CAR MODE: ", "MODO COCHE: ") .. (D.arb and L("A\u{00C7}IK", "ON", "S\u{00CD}") or L("KAPALI", "OFF", "NO")); bA.BackgroundColor3 = D.arb and GRN or KEY
            for _, e in ipairs(K) do
                if e.n == "Space" then e.b.Text = ar and L("\u{00D6}N\u{00DC}\n\u{00C7}EV\u{0130}R", "TURN\nFRONT", "GIRAR\nFRENTE") or L("YUKARI", "UP", "SUBIR") elseif e.n == "LeftControl" then e.b.Visible = not ar
                elseif e.n == "W" then e.b.Text = ar and L("GAZ", "GAS", "GAS") or L("\u{0130}LER\u{0130}", "FORWARD", "ADELANTE") end
            end
            bB.BackgroundColor3 = D.boost and ORG or KEY
            bD.Text = go and L("DUR", "STOP", "PARAR") or D.run and "..." or L("DEVAM", "RESUME", "SEGUIR"); bD.BackgroundColor3 = go and RED or GRN
        end
        GENV.MRLUK_DRAG(w, "surus")
        table.insert(conns, RunS.Heartbeat:Connect(function()   -- basilan yon parlar (klavye de)
            if not w.Visible then return end
            if D.P and not D.run and (not D.pc or os.clock() - D.pc > 1) then D.pc = os.clock(); if #alive(D.P.l) == 0 then D.P = nil; draw() return end end   -- yapi silindi: pencere kapanir
            local ty, S = UIS:GetFocusedTextBox() ~= nil, D.S
            if not D.ft or os.clock() - D.ft > 0.5 then D.ft = os.clock()
                if S and S.fz then local c, x = GENV.MRLUK_FIZ.live(S.fz)
                    fz.Text = c == 0 and L("Fizik: \u{00E7}ekme yok", "Physics: no pull", "F\u{00ED}sica: sin tirones") or string.format(L("\u{00C7}EKME %d, %.0f stud", "PULL %d, %.0f studs", "TIR\u{00D3}N %d, %.0f studs"), c, x)
                    fz.TextColor3 = c == 0 and Color3.fromRGB(151, 196, 89) or Color3.fromRGB(240, 120, 90)
                else fz.Text = "" end
            end
            for _, e in ipairs(K) do
                local kb = not ty and not (S and S.follow and #e.n > 1) and UIS:IsKeyDown(Enum.KeyCode[e.n])
                local c = (D.pad[e.n] or kb) and LIT or e.c
                if e.b.BackgroundColor3 ~= c then e.b.BackgroundColor3 = c end
            end
            if S and S.follow then hl.Text = L("Y\u{00FC}kseklik: ", "Height: ", "Altura: ") .. math.floor(D.fh + 0.5) end
        end))
    end
    -- ===== TELEKINEZI: sadece kendi yapin. Tut, tasi, dondur, dondur(buz), cek, firlat. Carpisma surus boyunca zaten kapali =====
    do
        local TK = {d = 40, x = 0, y = 0, yapi = not GENV.MRLUK_MOB}; D.TK = TK
        local OYUN = game.PlaceId == 537413528 or game.GameId == 210851291   -- sadece Build A Boat For Treasure
        if GENV.MRLUK_SIM then OYUN = true end
        local MAVI, BUZ, TUR = Color3.fromRGB(90, 200, 255), Color3.fromRGB(190, 240, 255), Color3.fromRGB(255, 150, 50)
        local ENC = 1500
        local GF = WS:FindFirstChild("MRLUK_Ghosts"); if not GF then GF = Instance.new("Folder"); GF.Name = "MRLUK_Ghosts"; GF.Parent = WS end
        local vis
        local function camCF() local c = WS.CurrentCamera; return c and c.CFrame or CFrame.new() end
        local function yon()   -- bilgisayarda farenin, telefonda ekran ortasinin gosterdigi yer
            if not GENV.MRLUK_MOB then local ok, d = pcall(function() return mouse.UnitRay.Direction end); if ok and d and d.Magnitude > 0.1 then return d.Unit end end
            return camCF().LookVector
        end
        local function hedefBlok()
            if not GENV.MRLUK_MOB then return under() end
            local r = infBlocks(); if not r then return end
            local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Include; p.FilterDescendantsInstances = {r}
            local c = camCF(); local h = WS:Raycast(c.Position, c.LookVector * 1500, p); local m = h and modelOf(h.Instance, r)
            if m and m:FindFirstChild("PPart") then return m end
        end
        -- isin + cerceve (sadece kendi ekraninda)
        local function gorsel(on)
            if vis then for _, o in pairs(vis) do pcall(function() o:Destroy() end) end vis = nil end
            if not on then return end
            pcall(function()
                local v = {}; vis = v
                local b = Instance.new("Part"); b.Name = "MRLUK_TK"; b.Anchored = true; b.CanCollide = false; b.CanQuery = false; b.CanTouch = false; b.Transparency = 1; b.Size = Vector3.new(1, 1, 1); b.Parent = GF; v.b = b
                local s = Instance.new("SelectionBox"); s.Adornee = b; s.LineThickness = 0.1; s.Color3 = MAVI; s.Parent = b; v.s = s
                local c = LP.Character; local el_ = c and (c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm") or c:FindFirstChild("HumanoidRootPart"))
                local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment"); a0.Parent = el_; a1.Parent = b; v.a0 = a0; v.a1 = a1
                local be = Instance.new("Beam"); be.Attachment0 = a0; be.Attachment1 = a1; be.FaceCamera = true; be.Width0 = 0.35; be.Width1 = 1.4; be.LightEmission = 1; be.LightInfluence = 0; be.Segments = 16; be.Color = ColorSequence.new(MAVI); be.Parent = b; v.be = be
            end)
        end
        local rk
        local function renk(c) if rk == c or not vis then return end rk = c; pcall(function() vis.s.Color3 = c; vis.be.Color = ColorSequence.new(c) end) end
        -- tekerlek kamerayi degil yapiyi oynatsin
        local function zoom(on)
            pcall(function()
                if on and not TK.zm then
                    local r = hrpOf(); local z = r and (camCF().Position - r.Position).Magnitude or 12
                    TK.zm = {LP.CameraMinZoomDistance, LP.CameraMaxZoomDistance}
                    z = math.clamp(z, 0.5, 400); LP.CameraMaxZoomDistance = z; LP.CameraMinZoomDistance = z
                elseif not on and TK.zm then local a = TK.zm; TK.zm = nil; LP.CameraMinZoomDistance = 0.5; LP.CameraMaxZoomDistance = a[2]; LP.CameraMinZoomDistance = a[1] end
            end)
        end
        local function yaricap(S) return math.max(S.sz.X, S.sz.Y, S.sz.Z) / 2 end
        local function enAz(S) local r = hrpOf(); local z = r and (camCF().Position - r.Position).Magnitude or 12; return z + yaricap(S) + 6 end
        D.tkBas = function(S, opt)   -- run() kontrolu alinca
            local c, u = camCF(), yon()
            local v = S.pos - c.Position
            TK.d = math.clamp(v:Dot(u), enAz(S), 700)
            TK.o = c:VectorToObjectSpace(S.pos - (c.Position + u * TK.d)); TK.x, TK.y = 0, 0
            if opt.cek or TK.o.Magnitude > 60 then TK.o = V0 end
            if opt.cek then TK.d = enAz(S) + 4 end
            TK.v, TK.sarj, TK.z, TK.hed = nil, nil, nil, nil
            S.tk = TK; S.drive = false; S.follow = nil
            zoom(true); lock(S, TK.yapi); gorsel(true); rk = nil; renk(MAVI); draw()
        end
        D.tkBit = function() TK.v, TK.sarj, TK.z = nil, nil, nil; zoom(false); gorsel(false); draw() end
        local function yatir(S, ax, a)   -- dunya ekseni etrafinda
            local Y = CFrame.Angles(0, S.yaw, 0)
            S.tl = Y:Inverse() * CFrame.fromAxisAngle(ax, a) * Y * (S.tl or CFrame.new())
            local r = S.tl; S.half = (math.abs(r.RightVector.Y) * S.sz.X + math.abs(r.UpVector.Y) * S.sz.Y + math.abs(r.LookVector.Y) * S.sz.Z) / 2
        end
        local function kisa(k) return D.pad[k] or (UIS:GetFocusedTextBox() == nil and UIS:IsKeyDown(Enum.KeyCode[k])) end
        D.tkAdim = function(S, dt)   -- her karede
            local c, u = camCF(), yon()
            if vis then pcall(function() vis.b.Size = S.sz; vis.b.CFrame = target(S); if not TK.v then vis.be.Enabled = true end end) end
            if TK.v then   -- FIRLATILDI: suzulur, bir yere degince ya da yavaslayinca sabitlenir
                renk(TUR); TK.t = TK.t + dt
                TK.v = TK.v * math.exp(-0.25 * dt) - Y1 * (75 * dt)
                local q = TK.v; local yol = q.Magnitude * dt; local w = q.Unit
                local on = math.abs(w.X) * S.sz.X / 2 + math.abs(w.Y) * S.half + math.abs(w.Z) * S.sz.Z / 2
                local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude
                local no = {GF, infBlocks()}; for _, x in ipairs(game:GetService("Players"):GetPlayers()) do if x.Character then no[#no + 1] = x.Character end end
                p.FilterDescendantsInstances = no
                local h = WS:Raycast(S.pos, w * (yol + on), p)
                if h then
                    S.pos = h.Normal.Y > 0.5 and Vector3.new(S.pos.X + q.X * dt, h.Position.Y + S.half, S.pos.Z + q.Z * dt) or S.pos + w * math.max(0, (h.Position - S.pos).Magnitude - on)
                    TK.v = nil; D.cmd = "fix" return
                end
                S.pos = S.pos + q * dt; S.yaw = S.yaw + 2.5 * dt
                if TK.t > 5 or (S.pos - TK.p0).Magnitude > 400 then TK.v = nil; D.cmd = "fix" end
                return
            end
            if TK.sarj then renk(TUR); if vis then pcall(function() vis.be.Width1 = 1.4 + 3 * math.min(1, (os.clock() - TK.sarj) / 1.2) end) end else renk(TK.z and BUZ or MAVI) end
            -- dondurme: Shift ile 45 derece (tus basilinca), Shift'siz surekli
            local sh = kisa("LeftShift")
            if not sh then
                if kisa("R") then S.yaw = S.yaw + 2.2 * dt end
                if kisa("T") then yatir(S, c.RightVector, -1.8 * dt) end
            end
            if TK.hed then   -- 45'lik adim yumusak
                local k = math.min(1, dt * 10); local a = TK.hed * k; TK.hed = TK.hed - a; S.yaw = S.yaw + a; if math.abs(TK.hed) < 0.002 then S.yaw = S.yaw + TK.hed; TK.hed = nil end
            end
            if TK.z then return end   -- donduruldu: yerinde
            local hz = math.clamp(TK.d * 0.6, 20, 160) * dt
            if TK.yapi or D.pad.W or D.pad.S or D.pad.A or D.pad.D then
                local function k(n) return D.pad[n] or (TK.yapi and kisa(n)) end
                TK.d = TK.d + ((k("W") and 1 or 0) - (k("S") and 1 or 0)) * hz
                TK.x = TK.x + ((k("D") and 1 or 0) - (k("A") and 1 or 0)) * hz
            end
            TK.y = TK.y + ((kisa("E") and 1 or 0) - (kisa("Q") and 1 or 0)) * hz
            TK.d = math.clamp(TK.d, enAz(S), 700); TK.x = math.clamp(TK.x, -300, 300); TK.y = math.clamp(TK.y, -200, 300)
            if TK.ui then return end   -- fare pencerenin ustunde: yapi oynamaz
            local g = c.Position + u * TK.d + c:VectorToWorldSpace(TK.o) + c.RightVector * TK.x + Y1 * TK.y
            local f = g - S.pos; local m = f.Magnitude
            if m > 0.01 then S.pos = S.pos + f.Unit * math.min(m, math.min(m * 9, 420) * dt) end
        end
        -- ---- komutlar
        local function tutan() local S = D.S; return S and S.tk and not S.fixing and not D.cmd and not TK.v and S or nil end
        local function oynayan(m) return D.mv and D.mv.S and D.mv.S.byM and D.mv.S.byM[m] and true end   -- hareketli haritanin oynayan parcasi
        TK.birak = function() if tutan() then D.cmd = "fix" end end
        TK.tut = function(cek, dugme)
            if tutan() then if cek then TK.d = enAz(D.S) + 4; TK.o = V0; TK.x, TK.y = 0, 0; TK.z = nil else TK.birak() end draw() return end
            if D.run then return end
            local m, l; if not (dugme and #D.list > 0) then m = hedefBlok() end
            if m and oynayan(m) then notify(L("Bu, hareketli haritan\u{0131}n par\u{00E7}as\u{0131}. \u{00D6}nce HAREKET'i durdur", "This is part of the moving map. Stop MOTION first", "Es parte del mapa en movimiento. Para el MOVIMIENTO antes")) return end
            if m then l = D.sel[m] and alive(D.list) or cluster(m) elseif #D.list > 0 then l = alive(D.list) end   -- SECILI yapi varsa bakmadan da tutar
            if not l or #l == 0 then notify(L("Kendi yap\u{0131}na bak ya da \u{00F6}nce YAPI SE\u{00C7}", "Aim at your own build or SELECT one first", "Apunta a tu obra o pulsa ELEGIR")) return end
            if #l > ENC then notify(string.format(L("Bu yap\u{0131} \u{00E7}ok b\u{00FC}y\u{00FC}k: %d blok (en fazla %d)", "This build is too big: %d blocks (max %d)", "Obra demasiado grande: %d bloques (m\u{00E1}x. %d)"), #l, ENC)) return end
            log("TELEKINEZI | tut " .. #l .. " blok" .. (cek and " (cek)" or "")); run(l, {tele = true, cek = cek})
        end
        TK.don = function() if tutan() then TK.z = not TK.z or nil
            if not TK.z then local S = D.S; local c = camCF(); TK.d = math.clamp((S.pos - c.Position).Magnitude, enAz(S), 700); TK.o, TK.x, TK.y = V0, 0, 0 end draw() end end
        TK.duz = function() local S = tutan(); if S then TK.hed = wrap(math.floor(S.yaw / (math.pi / 2) + 0.5) * (math.pi / 2) - S.yaw); tiltTo(S, CFrame.new()) end end
        TK.adim = function(k) local S = tutan(); if not S then return end
            if k == "R" then TK.hed = (TK.hed or 0) + math.rad(45) else
                local r = camCF().RightVector; r = math.abs(r.X) > math.abs(r.Z) and Vector3.new(r.X > 0 and 1 or -1, 0, 0) or Vector3.new(0, 0, r.Z > 0 and 1 or -1)
                if S.tg then S.tl = S.tg; S.tg = nil end
                local Y = CFrame.Angles(0, S.yaw, 0); tiltTo(S, Y:Inverse() * CFrame.fromAxisAngle(r, math.rad(-45)) * Y * (S.tl or CFrame.new())) end
        end
        TK.fbas = function() if tutan() and not TK.sarj then TK.sarj = os.clock() end end
        TK.fbit = function()
            local s = TK.sarj; TK.sarj = nil; local S = tutan(); if not (s and S) then return end
            local g = math.min(1, (os.clock() - s) / 1.2)
            TK.z = nil; TK.p0 = S.pos; TK.t = 0; TK.v = yon() * (60 + 180 * g) + Y1 * 18
            if vis then pcall(function() vis.be.Enabled = false end) end
            lock(S, false); log(string.format("TELEKINEZI | firlat %%%d", g * 100)); draw()
        end
        TK.mod = function() TK.yapi = not TK.yapi; local S = tutan(); if S then lock(S, TK.yapi) end draw() end
        D.tkAc = function(v)
            if v == nil then v = not D.tkOn end
            if v and not OYUN then notify(L("Telekinezi sadece Build A Boat'ta \u{00E7}al\u{0131}\u{015F}\u{0131}r", "Telekinesis only works in Build A Boat", "Telequinesis solo funciona en Build A Boat")) return end
            if v and D.run then notify(L("\u{00D6}nce s\u{00FC}rmeyi durdur", "Stop driving first", "Para de conducir primero")) return end
            if not v then TK.birak() end
            D.tkOn = v or nil; if v then D.pick = nil; pcall(function() hum():UnequipTools() end) end
            clk(); if v then GENV.MRLUK_NOCLICK = true end; draw()
        end
        -- ---- BLOKLARIMI TOPLA: ana yapidan ve kurulu haritalardan ayri, kucuk kopuk parcalar yanina dizilir
        TK.topla = function()
            if D.run or A.busy then notify(L("\u{00D6}nce i\u{015F} bitsin", "Wait for the job", "Espera a que termine")) return end
            local root = infBlocks(); if not root then return end
            local kur, gor, kum = {}, {}, {}
            for _, v in pairs(GENV.MRLUK_PKT and GENV.MRLUK_PKT.live or {}) do for _, x in pairs(v.c or {}) do kur[x] = true end end
            if D.mv and D.mv.S then for m in pairs(D.mv.S.byM or {}) do kur[m] = true end for _, m in ipairs(D.mv.S.cars or {}) do kur[m] = true end end
            local bas = 0
            for _, m in ipairs(root:GetChildren()) do if not gor[m] and not kur[m] and m:FindFirstChild("PPart") then
                bas = bas + 1; if bas > 400 then break end
                local l = cluster(m); local ok = true; for _, x in ipairs(l) do gor[x] = true; if kur[x] then ok = false end end
                if ok then kum[#kum + 1] = l end
            end end
            table.sort(kum, function(a, b) return #a > #b end)
            local al, n = {}, 0
            for i = (kum[1] and #kum[1] <= 8) and 1 or 2, #kum do if #kum[i] <= 40 and n + #kum[i] <= 300 then al[#al + 1] = kum[i]; n = n + #kum[i] end end   -- en buyugu ana yapidir, dokunulmaz
            if #al == 0 then notify(L("Da\u{011F}\u{0131}n\u{0131}k blok yok", "No scattered blocks", "No hay bloques sueltos")) return end
            local function git(l) if not begin() then return end local h = hand(); local S = {c = v2Ctx()}
                if S.c then for _, e in ipairs(l) do repair(S, {{m = e[1], pp = e[1]:FindFirstChild("PPart") or e[1]}}, function() return e[2] end) end end; park(h); finish() end
            GENV.MRLUK_TBAR(string.format(L("%d da\u{011F}\u{0131}n\u{0131}k par\u{00E7}a (%d blok) \u{00F6}n\u{00FC}ne toplans\u{0131}n m\u{0131}?", "Gather %d loose pieces (%d blocks) in front of you?", "\u{00BF}Juntar %d piezas sueltas (%d bloques) delante?"), #al, n), {
                {L("TOPLA", "GATHER", "JUNTAR"), Color3.fromRGB(45, 120, 70), function()
                    GENV.MRLUK_TBAR()
                    local r = hrpOf(); if not r then return end
                    local f = camF(); local sag = Vector3.new(-f.Z, 0, f.X); local x, z, en = 0, 14, 0; local isl, esk = {}, {}
                    for _, l in ipairs(al) do l = alive(l); if #l > 0 then
                        local cf, sz = groupAABB(l); local g = math.max(sz.X, sz.Z)
                        if x > 0 and x + g > 60 then x = 0; z = z + en + 3; en = 0 end
                        local p = r.Position + sag * (x + g / 2 - 30) + f * (z + g / 2); p = Vector3.new(p.X, r.Position.Y - 3 + sz.Y / 2, p.Z)
                        local d = p - cf.Position; x = x + g + 3; en = math.max(en, g)
                        for _, m in ipairs(l) do local q = m.PPart.CFrame; esk[#esk + 1] = {m, q}; isl[#isl + 1] = {m, q + d} end
                    end end
                    log("TELEKINEZI | topla: " .. #al .. " parca, " .. #isl .. " blok"); git(isl)
                    GENV.MRLUK_TBAR(L("Topland\u{0131}. Be\u{011F}enmediysen geri koy", "Gathered. Not happy? Put them back", "Juntados. \u{00BF}No te gusta? Devu\u{00E9}lvelos"), {{L("GER\u{0130} KOY", "PUT BACK", "DEVOLVER"), Color3.fromRGB(120, 60, 40), function() GENV.MRLUK_TBAR(); local l = {}; for _, e in ipairs(esk) do if e[1].Parent then l[#l + 1] = e end end git(l) end}, {L("TAMAM", "OK", "LISTO"), Color3.fromRGB(70, 60, 62), function() GENV.MRLUK_TBAR() end}})
                end},
                {L("VAZGE\u{00C7}", "CANCEL", "CANCELAR"), Color3.fromRGB(70, 60, 62), function() GENV.MRLUK_TBAR() end}})
        end
        -- ---- tuslar
        local function tus(i) for _, k in ipairs({"F", "G", "Z", "C", "V", "R", "T"}) do if i.KeyCode == Enum.KeyCode[k] then return k end end end
        table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
            if not D.tkOn or gp or UIS:GetFocusedTextBox() then return end
            if press(i) then if D.pick then return end TK.dn = {x = mouse.X, y = mouse.Y, t = os.clock(), dok = i.UserInputType == Enum.UserInputType.Touch} return end
            local k = tus(i); if D.pick then return end
            if k == "F" then TK.fbas() elseif k == "G" then TK.don() elseif k == "Z" and not UIS:IsKeyDown(Enum.KeyCode.LeftControl) then TK.duz() elseif k == "C" then task.spawn(TK.tut, true) elseif k == "V" then TK.mod()
            elseif (k == "R" or k == "T") and UIS:IsKeyDown(Enum.KeyCode.LeftShift) then TK.adim(k) end
        end))
        table.insert(conns, UIS.InputEnded:Connect(function(i)
            if not D.tkOn then TK.sarj = nil; TK.dn = nil return end
            if tus(i) == "F" then TK.fbit() return end
            local w = press(i) and TK.dn; if not w then return end TK.dn = nil
            if os.clock() - w.t < 0.6 and math.abs(mouse.X - w.x) + math.abs(mouse.Y - w.y) < 14 and not (w.dok and D.S) then task.spawn(TK.tut) end   -- telefonda dokunma birakmaz, dugme birakir
        end))
        pcall(function() table.insert(conns, UIS.InputChanged:Connect(function(i)
            if D.tkOn and i.UserInputType == Enum.UserInputType.MouseWheel and tutan() then TK.d = math.clamp(TK.d + i.Position.Z * math.max(3, TK.d * 0.12), enAz(D.S), 700) end
        end)) end)
        -- ---- pencere
        local w = Instance.new("Frame", gui); w.Name = "MRLUK_Telekinezi"; w.Size = UDim2.new(0, 236, 0, 190); w.Position = UDim2.new(1, -254, 1, -230); w.BackgroundColor3 = Color3.fromRGB(18, 22, 32); w.BackgroundTransparency = 0.06; w.BorderSizePixel = 0; w.Active = true; w.Visible = false; corner(w, UDim.new(0, 8))
        local sk = Instance.new("UIStroke", w); sk.Color = MAVI; sk.Thickness = 1; sk.Transparency = 0.3
        if GENV.MRLUK_MOB then pcall(function() local u = Instance.new("UIScale", w); u.Scale = math.clamp(WS.CurrentCamera.ViewportSize.Y / 400, 0.85, 1.2) end) end
        w.MouseEnter:Connect(function() TK.ui = not GENV.MRLUK_MOB or nil end); w.MouseLeave:Connect(function() TK.ui = nil end)
        local KOY, PUR = Color3.fromRGB(43, 47, 60), Color3.fromRGB(83, 74, 183)
        local function el(cls, x, y, wd, h, size, c)
            local e = Instance.new(cls, w); e.Position = UDim2.new(0, x, 0, y); e.Size = UDim2.new(0, wd, 0, h); e.Font = Enum.Font.GothamBold; e.TextSize = size; e.TextColor3 = Color3.new(1, 1, 1); e.Text = ""; e.BorderSizePixel = 0
            if c then e.BackgroundColor3 = c; corner(e, UDim.new(0, 5)) else e.BackgroundTransparency = 1; e.TextXAlignment = Enum.TextXAlignment.Left end
            return e
        end
        local ti = el("TextLabel", 8, 4, 190, 16, 11); ti.TextColor3 = MAVI
        local ne = el("TextLabel", 8, 20, 220, 14, 9); ne.TextColor3 = Color3.fromRGB(170, 200, 170); ne.TextTruncate = Enum.TextTruncate.AtEnd
        local X_ = el("TextButton", 212, 4, 18, 16, 10, Color3.fromRGB(163, 45, 45)); X_.Text = "X"; X_.MouseButton1Click:Connect(function() D.tkAc(false) end)
        local BT = {}
        local function bt(i, j, tr, en, es, c, fn, bas)   -- bas: basili tutulan yon tusu
            local b = el("TextButton", 6 + (i - 1) * 57, 38 + (j - 1) * 30, 53, 26, 8, c); b.TextWrapped = true; BT[#BT + 1] = {b = b, t = {tr, en, es}}
            if bas then
                b.InputBegan:Connect(function(q) if press(q) then D.pad[bas] = true end end); b.InputEnded:Connect(function(q) if press(q) then D.pad[bas] = nil end end); b.MouseLeave:Connect(function() D.pad[bas] = nil end)
            else b.MouseButton1Click:Connect(function() task.spawn(fn); draw() end) end
            return b
        end
        local bT = bt(1, 1, "", "", "", Color3.fromRGB(45, 120, 70), function() TK.tut(nil, true) end)
        bt(2, 1, "\u{00C7}EK\nC", "PULL\nC", "ATRAER\nC", Color3.fromRGB(24, 95, 165), function() TK.tut(true, true) end)
        local bG = bt(3, 1, "DONDUR\nG", "FREEZE\nG", "CONGELAR\nG", Color3.fromRGB(50, 110, 140), function() TK.don() end)
        local bF = el("TextButton", 6 + 3 * 57, 38, 53, 26, 8, Color3.fromRGB(190, 95, 25)); BT[#BT + 1] = {b = bF, t = {"FIRLAT\nF", "THROW\nF", "LANZAR\nF"}}
        bF.InputBegan:Connect(function(q) if press(q) then TK.fbas() end end); bF.InputEnded:Connect(function(q) if press(q) then TK.fbit() end end)
        bt(1, 2, "UZAK\nW", "FAR\nW", "LEJOS\nW", KOY, nil, "W"); bt(2, 2, "YAKIN\nS", "NEAR\nS", "CERCA\nS", KOY, nil, "S"); bt(3, 2, "SOL\nA", "LEFT\nA", "IZQ\nA", KOY, nil, "A"); bt(4, 2, "SA\u{011E}\nD", "RIGHT\nD", "DER\nD", KOY, nil, "D")
        bt(1, 3, "YUKARI\nE", "UP\nE", "SUBIR\nE", KOY, nil, "E"); bt(2, 3, "A\u{015E}A\u{011E}I\nQ", "DOWN\nQ", "BAJAR\nQ", KOY, nil, "Q"); bt(3, 3, "D\u{00D6}ND\u{00DC}R\nR", "TURN\nR", "GIRAR\nR", PUR, nil, "R"); bt(4, 3, "YATIR\nT", "TILT\nT", "INCLINAR\nT", PUR, nil, "T")
        bt(1, 4, "45\u{00B0}\nD\u{00D6}N", "TURN\n45\u{00B0}", "GIRAR\n45\u{00B0}", PUR, function() TK.adim("R") end); bt(2, 4, "45\u{00B0}\nYATIR", "TILT\n45\u{00B0}", "INCL.\n45\u{00B0}", PUR, function() TK.adim("T") end); bt(3, 4, "D\u{00DC}ZELT\nZ", "RESET\nZ", "RECTO\nZ", KOY, function() TK.duz() end)
        local bV = bt(4, 4, "", "", "", KOY, function() TK.mod() end)
        local bS = el("TextButton", 6, 160, 110, 24, 9, Color3.fromRGB(50, 80, 130)); bS.MouseButton1Click:Connect(function() if D.run then return end D.pick = not D.pick or nil; clk(); GENV.MRLUK_NOCLICK = true; draw() end)
        local bO = el("TextButton", 120, 160, 110, 24, 9, Color3.fromRGB(45, 95, 80)); bO.MouseButton1Click:Connect(function() task.spawn(TK.topla) end)
        TK.hud = function()
            w.Visible = D.tkOn or false
            if not D.tkOn then TK.ui = nil return end
            if not GENV.MRLUK_NOCLICK then GENV.MRLUK_NOCLICK = true end
            for _, e in ipairs(BT) do if e.t[1] ~= "" then e.b.Text = L(e.t[1], e.t[2], e.t[3]) end end
            local S = D.S and D.S.tk and D.S or nil
            ti.Text = L("TELEK\u{0130}NEZ\u{0130}", "TELEKINESIS", "TELEQUINESIS")
            bT.Text = S and L("BIRAK\nt\u{0131}k", "DROP\nclick", "SOLTAR\nclic") or D.run and "..." or L("TUT\nt\u{0131}k", "GRAB\nclick", "TOMAR\nclic"); bT.BackgroundColor3 = S and Color3.fromRGB(150, 55, 55) or Color3.fromRGB(45, 120, 70)
            bG.BackgroundColor3 = S and TK.z and Color3.fromRGB(90, 190, 230) or Color3.fromRGB(50, 110, 140)
            bV.Text = "WASD V\n" .. (TK.yapi and L("YAPI", "BUILD", "OBRA") or L("KARAKTER", "WALK", "ANDAR"))
            bS.Text = D.pick and L("yap\u{0131}na t\u{0131}kla...", "click your build...", "haz clic en tu obra...") or #D.list > 0 and not S and L("SE\u{00C7}\u{0130}L\u{0130}: ", "SELECTED: ", "ELEGIDOS: ") .. #D.list or L("YAPI SE\u{00C7}", "SELECT", "ELEGIR"); bS.BackgroundColor3 = D.pick and Color3.fromRGB(45, 120, 70) or Color3.fromRGB(50, 80, 130)
            bO.Text = L("BLOKLARIMI TOPLA", "GATHER BLOCKS", "JUNTAR BLOQUES")
            ne.Text = S and (TK.v and L("F\u{0131}rlat\u{0131}ld\u{0131}!", "Thrown!", "\u{00A1}Lanzada!") or TK.z and L("Donduruldu", "Frozen", "Congelada") or L("Tutuluyor: ", "Holding: ", "Sujetando: ") .. #S.P .. L(" blok", " blocks", " bloques")) or D.run and L("Al\u{0131}n\u{0131}yor...", "Taking...", "Tomando...") or L("Kendi yap\u{0131}na t\u{0131}kla ya da YAPI SE\u{00C7}", "Click your build or press SELECT", "Haz clic en tu obra o ELEGIR")
        end
        GENV.MRLUK_DRAG(w, "telekinezi")
    end
    D.surdur = run
    if D.yuklendi then D.yuklendi() end
    draw()
end
return true
-- SON Surus
