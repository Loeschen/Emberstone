--[[
    Nachgebaute Anordnung fuer die Fenstertests (seit 1.19): rechnet aus den
    gesetzten Punkten Breiten, Hoehen und Lagen aus. Damit laesst sich pruefen,
    ob Texte sich ueberlappen oder aus dem Fenster laufen, und A.Zeichne
    schreibt eine Liste, aus der sich ein Bild malen laesst.

    Vorbild ist tests/layout.lua aus Grindkeep. Es bleibt eine Naeherung:
    Schriftbreiten stammen aus einer Tabelle fuer eine Arial-aehnliche
    Schrift, 5 % breiter gerechnet.

    Benutzung: nach spielwelt laden, A.Start() VOR W.lade.
]]
local W = require("spielwelt")
local A = { breite = 1920, hoehe = 1080, objekte = {} }
local SCHRIFT = { GameFontNormal = 12, GameFontNormalLarge = 16, GameFontHighlight = 12, GameFontHighlightSmall = 10,
    GameFontHighlightLarge = 16 }
local B = {}
for zeichen, b in pairs({ ["il'"] = 222, ["jtfI.,:;!/| "] = 278, ["r()-"] = 333, ["ckszvxyJ"] = 500,
    ["abdeghnopqu0123456789LäöüßT?+=_<>~\"„“"] = 556, ["FZ"] = 611, ["ABEKPSVXY&ÄÜ"] = 667, ["CDHNRUwÜ"] = 722,
    ["GOQÖ"] = 778, ["mM%Ø"] = 860, ["W@"] = 960 }) do
    for c in zeichen:gmatch("[%z\1-\127\194-\244][\128-\191]*") do B[c] = b end
end
local function Klar(t) return (t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function TextBreite(t, groesse)
    local n = 0
    for c in Klar(t):gmatch("[%z\1-\127\194-\244][\128-\191]*") do n = n + (B[c] or 556) end
    return n * groesse * 1.05 / 1000
end
local function Zeilen(text, groesse, breite)
    local z = {}
    for absatz in (text .. "\n"):gmatch("(.-)\n") do
        local l = ""
        for wort in absatz:gmatch("%S+") do
            local mit = l == "" and wort or l .. " " .. wort
            if breite and l ~= "" and TextBreite(mit, groesse) > breite then z[#z + 1] = l; l = wort else l = mit end
        end
        z[#z + 1] = l
    end
    return z
end

local gemerkt = {}
local function Neu() gemerkt = {} end
local Rect

local function Natur(w)
    if w._art ~= "FontString" and w._art ~= "EditBox" then return 0, 0 end
    local g = w._gr or 12
    if w._text == "" then return 0.01, g * 1.2 end
    local breite = w._w and w._w > 0 and w._w or nil
    if not breite and not w._einzeilig then breite = Rect(w, true) end
    if w._einzeilig then return TextBreite(w._text, g), g * 1.2, { w._text } end
    local z, mx = Zeilen(w._text, g, breite), 0
    for _, l in ipairs(z) do mx = math.max(mx, TextBreite(l, g)) end
    return mx, #z * g * 1.2, z
end

-- { l, o, r, u } auf dem Bildschirm, y nach unten
Rect = function(w, nurBreite)
    if w == UIParent then return { l = 0, o = 0, r = A.breite, u = A.hoehe } end
    if not nurBreite and gemerkt[w] then return gemerkt[w] end
    local x1, x2, y1, y2, mx, my
    if w._rollt then
        local s = Rect(w._rollt)
        x1, y1 = s.l, s.o - (w._rollt._lage or 0)
    end
    if w._griffVon then -- Anfasser eines Reglers
        local s, r = w._griffVon, Rect(w._griffVon)
        local anteil = s._bis and ((s._wert or s._von) - s._von) / (s._bis - s._von) or 0
        x1, my = r.l + anteil * (r.r - r.l - w._w), (r.o + r.u) / 2
    end
    for _, p in ipairs(w._punkte) do
        local r = Rect(p[2] or w._eltern or UIParent)
        local px = p[3]:find("LEFT") and r.l or p[3]:find("RIGHT") and r.r or (r.l + r.r) / 2
        local py = p[3]:find("TOP") and r.o or p[3]:find("BOTTOM") and r.u or (r.o + r.u) / 2
        px, py = px + p[4], py - p[5]
        if p[1]:find("LEFT") then x1 = px elseif p[1]:find("RIGHT") then x2 = px else mx = mx or px end
        if p[1]:find("TOP") then y1 = py elseif p[1]:find("BOTTOM") then y2 = py else my = my or py end
    end
    if nurBreite then return x1 and x2 and x2 - x1 or nil end
    local nb, nh = Natur(w)
    local b, h = w._w and w._w > 0 and w._w or nb, w._h or nh
    if x1 and x2 then b = x2 - x1 elseif x2 then x1 = x2 - b elseif not x1 then x1 = (mx or 0) - b / 2 end
    if y1 and y2 then h = y2 - y1 elseif y2 then y1 = y2 - h elseif not y1 then y1 = (my or 0) - h / 2 end
    gemerkt[w] = { l = x1, o = y1, r = x1 + b, u = y1 + h }
    return gemerkt[w]
end
A.Rect = Rect

local M = {}
local function Richte(w)
    A.objekte[#A.objekte + 1] = w
    w._nr, w._teile = #A.objekte, {}
    for k, v in pairs(M) do rawset(w, k, v) end
    return w
end
function M:CreateFontString(_, ebene, schrift)
    local w = Richte(W.neu("FontString", nil, self))
    assert(SCHRIFT[schrift], "unbekannte Schrift " .. tostring(schrift))
    w._gr, w._ebene, w._farbe = SCHRIFT[schrift], ebene, { 1, 1, 1, 1 }
    self._teile[#self._teile + 1] = w
    return w
end
function M:CreateTexture(_, ebene)
    local w = Richte(W.neu("Texture", nil, self))
    w._ebene = ebene or "ARTWORK"
    self._teile[#self._teile + 1] = w
    return w
end
function M:SetPoint(p, a, b, c, d)
    local ziel, rp, x, y = self._eltern, p, 0, 0
    if type(a) == "number" then x, y = a, b or 0
    elseif type(a) == "table" then
        ziel = a
        if type(b) == "string" then rp, x, y = b, c or 0, d or 0 elseif type(b) == "number" then x, y = b, c or 0 end
    elseif a ~= nil then error("SetPoint mit unbekanntem Ziel " .. tostring(a)) end
    for i = #self._punkte, 1, -1 do if self._punkte[i][1] == p then table.remove(self._punkte, i) end end
    self._punkte[#self._punkte + 1] = { p, ziel, rp, x, y }
    Neu()
end
function M:ClearAllPoints() self._punkte = {}; Neu() end
function M:SetAllPoints() self._punkte = {}; self:SetPoint("TOPLEFT"); self:SetPoint("BOTTOMRIGHT") end
local function Mass(n) assert(type(n) == "number" and n == n and n >= 0 and n < 1e5, "Groesse " .. tostring(n)) return n end
function M:SetWidth(b) self._w = Mass(b); Neu() end
function M:SetHeight(h) self._h = Mass(h); Neu() end
function M:SetSize(b, h) self._w, self._h = Mass(b), Mass(h); Neu() end
function M:GetWidth() local r = Rect(self) return r.r - r.l end
function M:GetHeight() local r = Rect(self) return r.u - r.o end
function M:GetSize() return self:GetWidth(), self:GetHeight() end
function M:GetLeft() return Rect(self).l end
function M:GetTop() return A.hoehe - Rect(self).o end
function M:SetParent(p) self._eltern = p; Neu() end
function M:SetText(t) self._text = t == nil and "" or tostring(t); Neu(); W.skript(self, "OnTextChanged", false) end
function M:SetWordWrap(an) self._einzeilig = not an; Neu() end
function M:SetMultiLine(an) self._einzeilig = not an; Neu() end
function M:SetJustifyH(v) self._buendig = v end
function M:SetTextColor(r, g, b, a) self._farbe = { r, g, b, a or 1 } end
function M:GetStringWidth() local b = TextBreite(self._text, self._gr) return self._w and self._w > 0 and math.min(b, self._w) or b end
function M:GetStringHeight() return (select(2, Natur(self))) end
function M:SetColorTexture(r, g, b, a) self._fuell, self._bild, self._verlauf = { r, g, b, a or 1 }, nil, nil end
function M:SetGradient(o, a, b) self._verlauf = { o, a, b } end
function M:SetTexture(t) self._bild, self._fuell, self._verlauf = t, nil, nil end
function M:SetVertexColor(r, g, b, a) self._ton = { r, g, b, a or 1 } end
function M:SetAlpha(a) self._klar = a end
function M:SetBackdrop(b) self._grund = b end
function M:SetBackdropColor(...) self._flaeche = { ... } end
function M:SetBackdropBorderColor(...) self._rand = { ... } end
function M:SetFrameStrata(s) self._schicht = s end
function M:SetScrollChild(k) self._kind, k._rollt = k, self; Neu() end
function M:SetVerticalScroll(y) self._lage = y; Neu() end
function M:IsVisible() local w = self while w do if not w._shown then return false end w = w._eltern end return true end
-- Regler wie im Spiel: stutzt auf den Bereich, meldet nur echte Aenderungen
function M:SetMinMaxValues(von, bis) self._von, self._bis = von, bis; self:SetValue(self._wert or von) end
function M:SetValueStep(s) self._schritt = s end
function M:SetValue(v)
    v = math.max(self._von, math.min(self._bis, v))
    if v == self._wert then return end
    self._wert = v; Neu()
    W.skript(self, "OnValueChanged", v, false)
end
function M:SetThumbTexture(bild)
    assert(type(bild) == "string", "SetThumbTexture erwartet einen Pfad")
    self._griff = self:CreateTexture(nil, "OVERLAY")
    self._griff:SetTexture(bild); self._griff._griffVon = self
end
function M:GetThumbTexture() return self._griff end

function A.Start()
    UIParent._w, UIParent._h = A.breite, A.hoehe
    local echt = CreateFrame
    function CreateFrame(art, name, eltern, vorlage)
        local f = Richte(echt(art, name, eltern, vorlage))
        f._rahmen = true
        if art == "EditBox" then f._gr = 13 end
        if vorlage == "UIPanelButtonTemplate" then f._gr = 12 end
        return f
    end
    function CreateColor(r, g, b, a) return { r, g, b, a } end
end

local function Unter(w, wurzel) while w do if w == wurzel then return true end w = w._eltern end return false end
local function Ausschnitt(w)
    local c, r = w._eltern, nil
    while c do
        if c._kind then
            local s = Rect(c)
            r = r and { l = math.max(r.l, s.l), o = math.max(r.o, s.o), r = math.min(r.r, s.r), u = math.min(r.u, s.u) } or s
        end
        c = c._eltern
    end
    return r
end
-- Wo die Schrift wirklich steht
local function Tinte(w)
    local r, b, h, z = Rect(w), Natur(w)
    local platz = r.r - r.l
    local zulang = b > platz + 0.6 and platz > 0.1
    b = math.min(b, platz)
    local l = r.l
    if w._buendig == "RIGHT" then l = r.r - b elseif w._buendig ~= "LEFT" and w._art ~= "EditBox" then l = (r.l + r.r - b) / 2 end
    local o = w._art == "EditBox" and not w._einzeilig and r.o or (r.o + r.u) / 2 - h / 2
    return { l = l, r = l + b, o = o, u = o + h, zulang = zulang, zeilen = z or {} }
end

-- Texte, die sich ueberlappen, gekuerzt sind oder hinausragen
function A.Fehler(fenster)
    local aus, texte, win = {}, {}, Rect(fenster)
    for _, f in ipairs(A.objekte) do
        if f._art == "FontString" and f._text ~= "" and f:IsVisible() and Unter(f, fenster) then
            local i, c = Tinte(f), Ausschnitt(f)
            if i.zulang then aus[#aus + 1] = "gekuerzt: " .. Klar(f._text) end
            if c then i.o, i.u = math.max(i.o, c.o), math.min(i.u, c.u) end
            if i.l < win.l or i.r > win.r or (not c and (i.o < win.o or i.u > win.u)) then aus[#aus + 1] = "ausserhalb: " .. Klar(f._text) end
            texte[#texte + 1] = { f, i }
        end
        -- Kein Text darf unter ein Bedienelement laufen
        if f._rahmen and (f._art == "Slider" or f._art == "Button") and f:IsVisible() and Unter(f, fenster) then
            for _, g in ipairs(A.objekte) do
                if g._art == "FontString" and g._text ~= "" and g:IsVisible() and Unter(g, fenster) and not Unter(g, f) then
                    local r, i = Rect(f), Tinte(g)
                    if math.min(r.r, i.r) - math.max(r.l, i.l) > 0 and math.min(r.u, i.u) - math.max(r.o, i.o) > 1 then
                        aus[#aus + 1] = "verdeckt: " .. Klar(g._text)
                    end
                end
            end
        end
    end
    for a = 1, #texte do
        for b = a + 1, #texte do
            local i, j = texte[a][2], texte[b][2]
            if math.min(i.r, j.r) - math.max(i.l, j.l) > 1 and math.min(i.u, j.u) - math.max(i.o, j.o) > 1.5 then
                aus[#aus + 1] = "ueberlappt: " .. Klar(texte[a][1]._text) .. " / " .. Klar(texte[b][1]._text)
            end
        end
    end
    return aus
end

-- Zeichenliste fuer ein Bild, eine Zeile je Element
function A.Zeichne(wurzel, datei)
    local EBENE = { BACKGROUND = 1, BORDER = 2, ARTWORK = 3, OVERLAY = 4 }
    local win, rahmen = Rect(wurzel), {}
    local function Tiefe(f) local n = 0 while f do n = n + 1; f = f._eltern end return n end
    for _, f in ipairs(A.objekte) do
        if f._rahmen and f:IsVisible() and Unter(f, wurzel) then rahmen[#rahmen + 1] = f end
    end
    table.sort(rahmen, function(a, b)
        local x, y = Tiefe(a), Tiefe(b)
        if x ~= y then return x < y end
        return a._nr < b._nr
    end)
    local h = assert(io.open(datei, "w"))
    local function F(c, klar) return c and ("%.3f,%.3f,%.3f,%.3f"):format(c[1], c[2], c[3], (c[4] or 1) * klar) or "0,0,0,0" end
    local function Schreib(art, r, c, ...)
        c = c or win
        h:write(table.concat({ art, r.l - win.l, r.o - win.o, r.r - r.l, r.u - r.o, c.l - win.l, c.o - win.o, c.r - win.l, c.u - win.o, ... }, "\t"), "\n")
    end
    h:write(("groesse\t%d\t%d\n"):format(win.r - win.l, win.u - win.o))
    for _, f in ipairs(rahmen) do
        local klar, w = 1, f
        while w do klar = klar * (w._klar or 1); w = w._eltern end
        local c = Ausschnitt(f)
        if f._grund then Schreib("kasten", Rect(f), c, F(f._flaeche, klar), F(f._rand, klar)) end
        local teile = {}
        for _, g in ipairs(f._teile) do if g._shown then teile[#teile + 1] = g end end
        if f._art == "EditBox" then teile[#teile + 1] = f end
        table.sort(teile, function(a, b)
            local x, y = EBENE[a._ebene] or 4, EBENE[b._ebene] or 4
            if x ~= y then return x < y end
            return a._nr < b._nr
        end)
        for _, g in ipairs(teile) do
            if g._gr then
                local i = Tinte(g)
                for n, z in ipairs(i.zeilen) do
                    local o = i.o + (n - 1) * g._gr * 1.2
                    Schreib("text", { l = i.l, r = i.r, o = o, u = o + g._gr * 1.2 }, c, g._gr, F(g._farbe or { 1, 1, 1, 1 }, klar), g._buendig or (g._art == "EditBox" and "LEFT") or "CENTER", z)
                end
            elseif g._verlauf then Schreib("verlauf", Rect(g), c, g._verlauf[1], F(g._verlauf[2], klar), F(g._verlauf[3], klar))
            elseif g._fuell then Schreib("fuell", Rect(g), c, F(g._fuell, klar * (g._klar or 1)))
            elseif g._bild then Schreib("bild", Rect(g), c, (g._bild:gsub("\\", "/")), F(g._ton or { 1, 1, 1, 1 }, klar * (g._klar or 1))) end
        end
    end
    h:close()
end
return A
