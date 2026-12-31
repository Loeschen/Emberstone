-- ui/Fenster.lua (seit v1.19)
--
-- Das eigene Fenster von Emberstone: links die Seitenleiste, rechts die
-- gewaehlte Seite. Was auf den Seiten steht, legt ui/Seiten.lua fest.
--
-- Leistung: Gebaut wird erst beim ersten Oeffnen, jede Seite erst beim ersten
-- Ansehen. Solange das Fenster zu ist, laeuft nichts: keine Ereignisse, keine
-- Zeitgeber, kein OnUpdate.
-- Kampf: Alles sind eigene, ungeschuetzte Rahmen. Das Fenster darf deshalb
-- anders als Blizzards Einstellungen auch im Kampf auf- und zugehen.
local ADDON_NAME, Addon = ...
local L = Addon.L
local Stil = Addon.Stil
local F = Stil.Farben

local BREITE, HOEHE = 960, 540
local KOPF_ZU = 46          -- Hoehe, wenn nur die Kopfzeile zu sehen ist
local LEISTE = 172          -- Breite der Seitenleiste
local RAND, LUECKE = 13, 8  -- Innenabstand, Abstand zwischen Tafeln

local fenster               -- entsteht beim ersten Oeffnen
local seiten = {}           -- [key] = gebaute Seite
local eintraege = {}        -- [key] = Knopf in der Seitenleiste
local aktiv = "overview"

-- ------------------------------------------------------------
-- Tafeln und Zeilen. Jede Zeile kennt Passe(breite) -> Hoehe.
-- ------------------------------------------------------------
local Tafel = {}
Tafel.__index = Tafel

local function NeueTafel(seite, titel, neben)
    local t = setmetatable({ seite = seite, zeilen = {} }, Tafel)
    t.rahmen = Stil.Flaeche(CreateFrame("Frame", nil, seite.inhalt, "BackdropTemplate"), "tafel")
    if titel then
        t.titel = Stil.Text(t.rahmen, "GameFontHighlight", "weiss")
        t.titel:SetPoint("TOPLEFT", 11, -9)
        t.titel:SetText(titel)
    end
    if neben then
        t.neben = Stil.Text(t.rahmen, "GameFontHighlightSmall", "textDim")
        t.neben:SetPoint("TOPRIGHT", -11, -11)
    end
    return t
end

function Tafel:Zeile(linie)
    local z = CreateFrame("Frame", nil, self.rahmen)
    if linie then
        local l = z:CreateTexture(nil, "ARTWORK")
        l:SetHeight(1)
        l:SetPoint("BOTTOMLEFT")
        l:SetPoint("BOTTOMRIGHT")
        l:SetColorTexture(unpack(F.zeile))
        z.linie = l
    end
    self.zeilen[#self.zeilen + 1] = z
    return z
end

-- Name, darunter die Erklaerung, rechts das Bedienelement. tipp: ausfuehrlicher
-- Text beim Drueberfahren, falls es mehr zu sagen gibt.
function Tafel:Option(name, erklaerung, element, tipp)
    local z = self:Zeile(true)
    z.name = Stil.Text(z, "GameFontHighlight", "text")
    z.name:SetPoint("TOPLEFT", 0, -7)
    z.name:SetText(name)
    z.text = Stil.Text(z, "GameFontHighlightSmall", "textDim")
    z.text:SetPoint("TOPLEFT", z.name, "BOTTOMLEFT", 0, -3)
    z.text:SetText(erklaerung)
    element:SetParent(z)
    element:SetPoint("RIGHT", 0, 0)
    z.element = element
    if tipp then
        z:EnableMouse(true)
        Stil.Hinweis(z, name .. "\n\n" .. tipp)
    end
    function z:Passe(breite)
        local w = breite - (tonumber(element:GetWidth()) or 34) - 14
        if element.slider and w < 250 then
            -- Schmale Spalte: Erklaerung ueber die ganze Breite unter den Regler
            element:ClearAllPoints()
            element:SetPoint("TOPRIGHT", 0, -5)
            self.name:SetWidth(w)
            self.text:SetPoint("TOPLEFT", 0, -28)
            self.text:SetWidth(breite)
            return 28 + self.text:GetStringHeight() + 8
        end
        self.name:SetWidth(w)
        self.text:SetWidth(w)
        local h = 7 + self.name:GetStringHeight() + 3 + self.text:GetStringHeight() + 8
        return math.max(h, (tonumber(element:GetHeight()) or 20) + 12)
    end
    self.seite.elemente[#self.seite.elemente + 1] = element
    return z
end

function Tafel:Schalter(o)
    local s = Stil.Schalter(self.rahmen,
        o.lies or function() return Addon:GetSetting(o.key) end,
        o.schreib or function(v) Addon:SetSetting(o.key, v) end)
    s.key = o.key
    self:Option(o.name, o.text, s, o.tipp)
    return s
end

function Tafel:Regler(o)
    o.lies = o.lies or function() return Addon:GetSetting(o.key) end
    o.schreib = o.schreib or function(v) Addon:SetSetting(o.key, v) end
    local r = Stil.Regler(self.rahmen, o)
    r.key = o.key
    self:Option(o.name, o.text, r, o.tipp)
    return r
end

function Tafel:Notiz(text, farbe, tipp)
    local z = self:Zeile()
    z.text = Stil.Text(z, "GameFontHighlightSmall", farbe or "textDim")
    z.text:SetPoint("TOPLEFT", 0, -5)
    z.text:SetText(text)
    if tipp then
        z:EnableMouse(true)
        Stil.Hinweis(z, tipp)
    end
    function z:Passe(breite)
        self.text:SetWidth(breite)
        return self.text:GetStringHeight() + 10
    end
    return z
end

-- Knoepfe nebeneinander, bei Platzmangel untereinander
function Tafel:Knoepfe(liste)
    local z = self:Zeile()
    z.knoepfe = {}
    for i, k in ipairs(liste) do z.knoepfe[i] = Stil.Knopf(z, k[1], k[2]) end
    function z:Passe(breite)
        local x, y = 0, 6
        for _, b in ipairs(self.knoepfe) do
            local w = b:GetWidth()
            if x > 0 and x + w > breite then x, y = 0, y + 28 end
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", x, -y)
            x = x + w + 7
        end
        return y + 26
    end
    return z
end

function Tafel:Passe(breite)
    local y = self.titel and 28 or 8
    self.rahmen:SetWidth(breite)
    for _, z in ipairs(self.zeilen) do
        z:SetWidth(breite - 22)
        local h = z:Passe(breite - 22)
        z:SetHeight(h)
        z:ClearAllPoints()
        z:SetPoint("TOPLEFT", self.rahmen, "TOPLEFT", 11, -y)
        y = y + h
    end
    if self.zeilen[#self.zeilen] and self.zeilen[#self.zeilen].linie then
        self.zeilen[#self.zeilen].linie:Hide()
    end
    return y + 6 + (self.fuss and 20 or 0)
end

function Tafel:Fuss()
    self.fuss = Stil.Text(self.rahmen, "GameFontHighlightSmall", "textDim")
    self.fuss:SetPoint("BOTTOMLEFT", 11, 8)
    self.fuss:SetPoint("RIGHT", -11, 0)
    self.fuss:SetWordWrap(false)
    return self.fuss
end

-- ------------------------------------------------------------
-- Seite: oben (volle Breite), darunter ein oder zwei Spalten
-- ------------------------------------------------------------
local Seite = {}
Seite.__index = Seite

local function NeueSeite(key)
    local s = setmetatable({ key = key, elemente = {}, oben = {}, spalten = {} }, Seite)
    s.rahmen = CreateFrame("Frame", nil, fenster.inhalt)
    s.rahmen:SetAllPoints()
    s.rahmen:Hide()
    s.roll = Stil.Rollen(s.rahmen)
    s.roll:SetPoint("TOPLEFT")
    s.roll:SetPoint("BOTTOMRIGHT")
    s.inhalt = s.roll.inhalt
    return s
end

-- spalte: 0 = oben ueber die volle Breite. dehnen: fuellt die Seite nach unten.
function Seite:Tafel(spalte, titel, dehnen, neben)
    local t = NeueTafel(self, titel, neben)
    t.dehnen = dehnen
    local ziel = self.oben
    if spalte > 0 then
        self.spalten[spalte] = self.spalten[spalte] or {}
        ziel = self.spalten[spalte]
    end
    ziel[#ziel + 1] = t
    return t
end

function Seite:Passe()
    local breite = tonumber(self.roll:GetWidth()) or 0
    local sicht = tonumber(self.roll:GetHeight()) or 0
    if breite < 50 then return end
    self.inhalt:SetWidth(breite)

    local oben = 0
    for _, t in ipairs(self.oben) do
        t.rahmen:SetShown(not t.versteckt)
        if not t.versteckt then
            local h = t:Passe(breite)
            t.rahmen:SetHeight(h)
            t.rahmen:ClearAllPoints()
            t.rahmen:SetPoint("TOPLEFT", self.inhalt, "TOPLEFT", 0, -oben)
            oben = oben + h + LUECKE
        end
    end

    local n = math.max(1, #self.spalten)
    local w = (breite - (n - 1) * LUECKE) / n
    local hoehen, voll = {}, 0
    for i, spalte in ipairs(self.spalten) do
        local h = (#spalte - 1) * LUECKE
        for _, t in ipairs(spalte) do
            t.h = t:Passe(w)
            h = h + t.h
        end
        hoehen[i] = h
        voll = math.max(voll, h)
    end
    local ziel = math.max(voll, sicht - oben)
    for i, spalte in ipairs(self.spalten) do
        local dehnbar = 0
        for _, t in ipairs(spalte) do if t.dehnen then dehnbar = dehnbar + 1 end end
        local mehr = dehnbar > 0 and (ziel - hoehen[i]) / dehnbar or 0
        local y = oben
        for _, t in ipairs(spalte) do
            local h = t.h + (t.dehnen and mehr or 0)
            t.rahmen:SetHeight(h)
            t.rahmen:ClearAllPoints()
            t.rahmen:SetPoint("TOPLEFT", self.inhalt, "TOPLEFT", (i - 1) * (w + LUECKE), -y)
            y = y + h + LUECKE
        end
    end
    self.inhalt:SetHeight(math.max(1, #self.spalten > 0 and oben + voll or oben - LUECKE))
    self.roll:Passe()
end

function Seite:Zeige()
    if self.vorher then self:vorher() end
    for _, e in ipairs(self.elemente) do e:Zeige() end
    self:Passe()
end

-- ------------------------------------------------------------
-- Seitenleiste
-- ------------------------------------------------------------
local function LeistenKnopf(leiste, s)
    local b = CreateFrame("Button", nil, leiste)
    b:SetHeight(26)
    local maus = b:CreateTexture(nil, "BACKGROUND")
    maus:SetAllPoints()
    maus:SetColorTexture(unpack(F.zeile))
    maus:Hide()
    b.fuell = b:CreateTexture(nil, "BORDER")
    b.fuell:SetAllPoints()
    local a = F.akzent
    Stil.Verlauf(b.fuell, "HORIZONTAL", { a[1], a[2], a[3], 0.28 }, { a[1], a[2], a[3], 0.03 })
    b.marke = b:CreateTexture(nil, "ARTWORK")
    b.marke:SetWidth(3)
    b.marke:SetPoint("TOPLEFT")
    b.marke:SetPoint("BOTTOMLEFT")
    b.marke:SetColorTexture(unpack(a))
    b.bild = b:CreateTexture(nil, "ARTWORK")
    b.bild:SetSize(17, 17)
    b.bild:SetPoint("LEFT", 14, 0)
    b.bild:SetTexture(Stil.Bild("ui_" .. s.key))
    b.label = Stil.Text(b, "GameFontHighlight", "textMid")
    b.label:SetPoint("LEFT", 40, 0)
    b.label:SetPoint("RIGHT", -4, 0)
    b.label:SetWordWrap(false)
    b.label:SetText(s.kurz or s.titel)
    b:SetScript("OnEnter", function() maus:Show() end)
    b:SetScript("OnLeave", function() maus:Hide() end)
    b:SetScript("OnClick", function() Addon:ShowWindow(s.key) end)
    function b:Markiere(an)
        self.fuell:SetShown(an)
        self.marke:SetShown(an)
        self.bild:SetVertexColor(unpack(an and F.hell or F.textMid))
        self.label:SetTextColor(unpack(an and F.text or F.textMid))
    end
    return b
end

local function BaueLeiste()
    local leiste = CreateFrame("Frame", nil, fenster)
    leiste:SetPoint("TOPLEFT", 1, -1)
    leiste:SetPoint("BOTTOMLEFT", 1, 1)
    leiste:SetWidth(LEISTE)
    local grund = leiste:CreateTexture(nil, "BACKGROUND")
    grund:SetAllPoints()
    grund:SetColorTexture(1, 1, 1, 0.03)
    local kante = leiste:CreateTexture(nil, "BORDER")
    kante:SetWidth(1)
    kante:SetPoint("TOPRIGHT")
    kante:SetPoint("BOTTOMRIGHT")
    kante:SetColorTexture(unpack(F.linie))

    local marke = Stil.Text(leiste, "GameFontNormalLarge", "weiss")
    marke:SetPoint("TOPLEFT", 14, -15)
    marke:SetText(Stil.Hex("akzent") .. "Ember|rstone")

    local y = -40
    for _, gruppe in ipairs(Addon.Seiten) do
        local kopf = Stil.Text(leiste, "GameFontHighlightSmall", "akzent")
        kopf:SetPoint("TOPLEFT", 14, y - 8)
        kopf:SetText(gruppe.name)
        y = y - 26
        for _, s in ipairs(gruppe) do
            local b = LeistenKnopf(leiste, s)
            b:SetPoint("TOPLEFT", 0, y)
            b:SetPoint("RIGHT", -1, 0)
            eintraege[s.key] = b
            y = y - 26
        end
    end

    -- Unten der eigene Charakter
    local ich = CreateFrame("Frame", nil, leiste)
    ich:SetHeight(48)
    ich:SetPoint("BOTTOMLEFT", 0, 4)
    ich:SetPoint("BOTTOMRIGHT", 0, 4)
    local linie = ich:CreateTexture(nil, "ARTWORK")
    linie:SetHeight(1)
    linie:SetPoint("TOPLEFT")
    linie:SetPoint("TOPRIGHT")
    linie:SetColorTexture(unpack(F.linie))
    local gesicht = ich:CreateTexture(nil, "ARTWORK")
    gesicht:SetSize(32, 32)
    gesicht:SetPoint("LEFT", 14, -1)
    local name = Stil.Text(ich, "GameFontHighlight", "text")
    name:SetPoint("TOPLEFT", 55, -10)
    name:SetPoint("RIGHT", -4, 0)
    name:SetWordWrap(false)
    local klasse = Stil.Text(ich, "GameFontHighlightSmall", "textDim")
    klasse:SetPoint("TOPLEFT", 55, -26)
    klasse:SetPoint("RIGHT", -4, 0)
    klasse:SetWordWrap(false)
    function leiste:ZeigeIch()
        if SetPortraitTexture then pcall(SetPortraitTexture, gesicht, "player") end
        name:SetText(Addon:OwnFirstName())
        local wort, kennung
        if UnitClass then wort, kennung = UnitClass("player") end
        local c = kennung and RAID_CLASS_COLORS and RAID_CLASS_COLORS[kennung]
        if c then name:SetTextColor(c.r, c.g, c.b) end
        local stufe = UnitLevel and tonumber((UnitLevel("player")))
        klasse:SetText((wort or "") .. (stufe and " " .. stufe or ""))
    end
    fenster.leiste = leiste
end

-- Der eigene Name ohne Nachnamen (Forever) und ohne Realm
function Addon:OwnFirstName()
    local name = UnitName and UnitName("player")
    if type(name) ~= "string" then return L["GENERIC_YOU"] end
    return name:match("^[^%s%-]+") or name
end

-- ------------------------------------------------------------
-- Lage und Groesse
-- ------------------------------------------------------------
-- Von der linken oberen Ecke aus festhalten: So bleibt die Kopfzeile beim
-- Einklappen, wo sie ist. Das Fenster ist erst nach dem Einloggen da, die
-- Lage merkt sich deshalb Emberstone statt des Spiels.
local function Festhalten(merken)
    local x, y = fenster:GetLeft(), fenster:GetTop()
    if type(x) ~= "number" or type(y) ~= "number" then return end
    fenster:ClearAllPoints()
    fenster:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
    if merken then Addon:SetSetting("windowPos", { x = x, y = y }) end
end

local function LageHolen()
    fenster:ClearAllPoints()
    local p = Addon:GetSetting("windowPos")
    if type(p) == "table" and type(p.x) == "number" and type(p.y) == "number" then
        fenster:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", p.x, p.y)
    else
        fenster:SetPoint("CENTER")
    end
end

local function Einklappen(zu)
    if fenster.zu ~= zu then Festhalten() end
    fenster.zu = zu
    fenster.leiste:SetShown(not zu)
    fenster.inhalt:SetShown(not zu)
    fenster.version:SetShown(not zu)
    fenster:SetHeight(zu and KOPF_ZU or HOEHE)
    fenster.klappe.label:SetText(zu and "+" or "\226\128\147")
    fenster.titel:ClearAllPoints()
    fenster.titel:SetPoint("TOPLEFT", zu and 14 or LEISTE + RAND, -14)
    fenster.titel:SetText(zu and Stil.Hex("akzent") .. "Ember|rstone" or fenster.seitenTitel)
end

local function Version()
    local lies = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local ok, v = pcall(lies or function() end, ADDON_NAME, "Version")
    return ok and v and " v" .. v or ""
end

local function BaueFenster()
    local f = CreateFrame("Frame", "EmberstoneMainFrame", UIParent, "BackdropTemplate")
    f:Hide()
    f:SetSize(BREITE, HOEHE)
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        if self.SetUserPlaced then self:SetUserPlaced(false) end
        Festhalten(true)
    end)
    Stil.Flaeche(f, "fenster")
    tinsert(UISpecialFrames, "EmberstoneMainFrame") -- mit Escape schliessbar
    fenster = f
    f.zu = false

    f.inhalt = CreateFrame("Frame", nil, f)
    f.inhalt:SetPoint("TOPLEFT", LEISTE + RAND, -48)
    f.inhalt:SetPoint("BOTTOMRIGHT", -RAND, 24)
    f.titel = Stil.Text(f, "GameFontNormalLarge", "weiss")
    f.version = Stil.Text(f, "GameFontHighlightSmall", "textDim")
    f.version:SetPoint("BOTTOMLEFT", LEISTE + RAND, 7)
    f.version:SetText("Emberstone" .. Version())
    f.kreuz = Stil.Zeichen(f, "X", function() f:Hide() end)
    f.kreuz:SetPoint("TOPRIGHT", -8, -10)
    f.klappe = Stil.Zeichen(f, "", function() Einklappen(not f.zu) end)
    f.klappe:SetPoint("RIGHT", f.kreuz, "LEFT", -2, 0)
    BaueLeiste()
    Stil.Kante(f)
    LageHolen()
    return f
end

-- Auf kleinen Bildschirmen im Ganzen verkleinern statt abschneiden
local function AufBildschirm()
    local w, h = tonumber(UIParent:GetWidth()) or 0, tonumber(UIParent:GetHeight()) or 0
    if w > 200 and h > 200 then fenster:SetScale(math.min(1, w / (BREITE + 10), h / (HOEHE + 10))) end
end

-- ------------------------------------------------------------
-- Nach aussen
-- ------------------------------------------------------------
-- Oeffnet das Fenster, wahlweise auf einer bestimmten Seite
function Addon:ShowWindow(key)
    if not fenster then BaueFenster() end
    if key and eintraege[key] then aktiv = key end
    for k, b in pairs(eintraege) do b:Markiere(k == aktiv) end
    local seite = seiten[aktiv]
    for _, gruppe in ipairs(self.Seiten) do
        for _, s in ipairs(gruppe) do
            if s.key == aktiv then
                fenster.seitenTitel = s.titel
                if not seite then
                    seite = NeueSeite(aktiv)
                    s.baue(seite)
                    seiten[aktiv] = seite
                end
            end
        end
    end
    for k, s in pairs(seiten) do s.rahmen:SetShown(k == aktiv) end
    AufBildschirm()
    Einklappen(false)
    fenster:Show()
    fenster:Raise()
    fenster.leiste:ZeigeIch()
    seite:Zeige()
end

-- Neu einlesen, zum Beispiel nach einem Befehl. Ist das Fenster zu, passiert nichts.
function Addon:RefreshWindow()
    if fenster and fenster:IsShown() and not fenster.zu and seiten[aktiv] then seiten[aktiv]:Zeige() end
end

-- Minimap-Symbol, Addon-Menue und /emberstone: auf, beim zweiten Mal wieder zu
function Addon:OpenOptions()
    if fenster and fenster:IsShown() and not fenster.zu then
        fenster:Hide()
        return
    end
    if not self:Try(self.ShowWindow, self) then print(L["OPTIONS_UNAVAILABLE"]) end
end

Addon._window = function() return fenster, seiten, eintraege end -- nur fuer Tests
