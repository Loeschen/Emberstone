-- ui/Stil.lua (seit v1.19)
--
-- Aussehen und Bausteine fuer alle Fenster von Emberstone: das Design "Glut",
-- dunkel mit Orange. Farben und Aufbau sind aus Grindkeep (Theme.lua, UI.lua)
-- uebernommen und hierher kopiert, damit Emberstone ohne Grindkeep laeuft.
-- Alles haengt an Addon.Stil, nichts davon ist global. Grindkeep und Emberstone
-- koennen sich deshalb nicht in die Quere kommen.
--
-- Bewusst ohne Blizzards Vorlagen fuer Knoepfe, Regler und Kreuz: eigene
-- Flaechen sehen auf jedem Client gleich aus, und es muss nichts von Blizzard
-- umgefaerbt werden.
local ADDON_NAME, Addon = ...

local Stil = {}
Addon.Stil = Stil

local FLACH = {
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    edgeSize = 1,
}

Stil.Farben = {
    akzent    = { 1, 0.416, 0.102, 1 },
    hell      = { 1, 0.6, 0.29, 1 },
    dunkel    = { 0.886, 0.314, 0.06, 1 },
    weiss     = { 1, 1, 1, 1 },
    text      = { 0.95, 0.94, 0.92, 1 },
    textMid   = { 0.8, 0.78, 0.75, 1 },
    textDim   = { 0.66, 0.64, 0.61, 1 },
    aufAkzent = { 0.09, 0.04, 0.01, 1 },
    linie     = { 1, 1, 1, 0.09 },
    zeile     = { 1, 1, 1, 0.05 },
    spur      = { 1, 1, 1, 0.11 },
    grau      = { 0.33, 0.32, 0.3, 1 },
    warnung   = { 0.94, 0.44, 0.37, 1 },
}
local F = Stil.Farben

-- Hintergrund und Rand je Art von Flaeche
local ROLLEN = {
    fenster = { { 0.05, 0.054, 0.066, 0.95 }, { 0, 0, 0, 0.9 } },
    tafel   = { { 1, 1, 1, 0.045 }, { 1, 1, 1, 0.02 } },
    feld    = { { 0, 0, 0, 0.4 }, { 1, 1, 1, 0.14 } },
    knopf   = { { 1, 1, 1, 0.07 }, { 1, 1, 1, 0.14 } },
    betont  = { { 1, 1, 1, 0.07 }, { 1, 0.416, 0.102, 1 } },
    an      = { { 1, 0.416, 0.102, 1 }, { 1, 0.416, 0.102, 1 } },
    aus     = { { 0, 0, 0, 0.4 }, { 1, 1, 1, 0.17 } },
    leer    = { { 0, 0, 0, 0 }, { 0, 0, 0, 0 } },
    farbe   = { { 0.047, 0.07, 0.05, 1 }, { 1, 1, 1, 0.14 } },
}

function Stil.Bild(datei)
    return "Interface\\AddOns\\" .. ADDON_NAME .. "\\Assets\\" .. datei .. ".tga"
end

function Stil.Hex(name)
    local c = F[name]
    return string.format("|cff%02x%02x%02x", math.floor(c[1] * 255), math.floor(c[2] * 255), math.floor(c[3] * 255))
end

function Stil.Flaeche(frame, rolle)
    if not frame.SetBackdrop then return frame end
    if not frame.esFlach then
        frame:SetBackdrop(FLACH)
        frame.esFlach = true
    end
    local r = ROLLEN[rolle]
    frame:SetBackdropColor(unpack(r[1]))
    frame:SetBackdropBorderColor(unpack(r[2]))
    return frame
end

function Stil.Text(parent, schrift, farbe)
    local fs = parent:CreateFontString(nil, "OVERLAY", schrift or "GameFontHighlightSmall")
    fs:SetTextColor(unpack(F[farbe or "text"]))
    fs:SetJustifyH("LEFT")
    return fs
end

-- VERTICAL: a unten, b oben. HORIZONTAL: a links, b rechts.
function Stil.Verlauf(tex, richtung, a, b)
    tex:SetColorTexture(1, 1, 1, 1)
    if tex.SetGradient and CreateColor and pcall(tex.SetGradient, tex, richtung,
            CreateColor(a[1], a[2], a[3], a[4]), CreateColor(b[1], b[2], b[3], b[4])) then
        return
    end
    tex:SetColorTexture(b[1], b[2], b[3], math.min(a[4], b[4]))
end

-- Orange Linie oben am Fenster mit leichtem Schein darunter
function Stil.Kante(frame, hoehe)
    local linie = frame:CreateTexture(nil, "ARTWORK")
    linie:SetPoint("TOPLEFT")
    linie:SetPoint("TOPRIGHT")
    linie:SetHeight(2)
    linie:SetColorTexture(unpack(F.akzent))
    local schein = frame:CreateTexture(nil, "BORDER")
    schein:SetPoint("TOPLEFT", 1, -2)
    schein:SetPoint("TOPRIGHT", -1, -2)
    schein:SetHeight(hoehe or 26)
    local a = F.akzent
    Stil.Verlauf(schein, "VERTICAL", { a[1], a[2], a[3], 0 }, { a[1], a[2], a[3], 0.13 })
end

function Stil.Hinweis(frame, text)
    frame:SetScript("OnEnter", function(self)
        if self.esRein then self.esRein(self) end
        if not text or text == "" then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(text, 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function(self)
        if self.esRaus then self.esRaus(self) end
        GameTooltip:Hide()
    end)
end

-- ------------------------------------------------------------
-- Knoepfe
-- ------------------------------------------------------------
function Stil.Knopf(parent, text, beiKlick, betont)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    local rolle = betont and "betont" or "knopf"
    Stil.Flaeche(b, rolle)
    b.label = Stil.Text(b, "GameFontHighlight", "text")
    b.label:SetPoint("CENTER")
    b.label:SetText(text)
    b:SetSize(math.max(22, math.ceil(tonumber(b.label:GetStringWidth()) or 60) + 20), 22)
    b:SetScript("OnClick", beiKlick)
    b:SetScript("OnEnter", function(self) self:SetBackdropBorderColor(unpack(F.akzent)) end)
    b:SetScript("OnLeave", function(self) Stil.Flaeche(self, rolle) end)
    return b
end

-- Kleines Zeichen ohne Rahmen: Schliessen (X) und Einklappen
function Stil.Zeichen(parent, zeichen, beiKlick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(24, 24)
    b.label = Stil.Text(b, "GameFontHighlight", "textMid")
    b.label:SetPoint("CENTER")
    b.label:SetText(zeichen)
    b:SetScript("OnClick", beiKlick)
    b:SetScript("OnEnter", function(self) self.label:SetTextColor(unpack(F.hell)) end)
    b:SetScript("OnLeave", function(self) self.label:SetTextColor(unpack(F.textMid)) end)
    return b
end

-- ------------------------------------------------------------
-- Schalter: lies() liefert den Stand, schreib(wert) setzt ihn
-- ------------------------------------------------------------
function Stil.Schalter(parent, lies, schreib)
    local s = CreateFrame("Button", nil, parent, "BackdropTemplate")
    s:SetSize(34, 17)
    s:SetHitRectInsets(-6, -6, -6, -6)
    s.griff = s:CreateTexture(nil, "ARTWORK")
    s.griff:SetSize(13, 11)
    function s:Zeige()
        self.an = lies() and true or false
        Stil.Flaeche(self, self.an and "an" or "aus")
        self.griff:ClearAllPoints()
        self.griff:SetPoint(self.an and "RIGHT" or "LEFT", self.an and -3 or 3, 0)
        self.griff:SetColorTexture(unpack(self.an and F.aufAkzent or F.textDim))
        self:SetAlpha(self:IsEnabled() and 1 or 0.4)
    end
    s:SetScript("OnClick", function(self)
        schreib(not (lies() and true or false))
        self:Zeige()
    end)
    s:Zeige()
    return s
end

-- ------------------------------------------------------------
-- Regler mit Pfeilen und Wert. o: von, bis, schritt, lies, schreib, zeig
--
-- WICHTIG: Beim blossen Anzeigen wird nie etwas gespeichert. Der Regler
-- stutzt jeden Wert auf seinen Bereich; ohne die Sperre "still" wuerde schon
-- das Oeffnen der Seite einen aelteren gespeicherten Wert veraendern.
-- ------------------------------------------------------------
function Stil.Regler(parent, o)
    local r = CreateFrame("Frame", nil, parent)
    r:SetSize(196, 20)
    local still = true

    r.wert = Stil.Text(r, "GameFontHighlight", "text")
    r.wert:SetPoint("RIGHT")
    r.wert:SetWidth(40)
    r.wert:SetJustifyH("RIGHT")

    local s = CreateFrame("Slider", nil, r)
    s:SetOrientation("HORIZONTAL")
    s:SetSize(104, 16)
    s:SetPoint("LEFT", 24, 0)
    s:SetHitRectInsets(0, 0, -4, -4)
    s:EnableMouse(true)
    local spur = s:CreateTexture(nil, "BACKGROUND")
    spur:SetHeight(5)
    spur:SetPoint("LEFT")
    spur:SetPoint("RIGHT")
    spur:SetColorTexture(unpack(F.spur))
    s:SetThumbTexture("Interface\\Buttons\\WHITE8x8")
    local griff = s:GetThumbTexture()
    griff:SetSize(7, 15)
    griff:SetVertexColor(unpack(F.text))
    local fuell = s:CreateTexture(nil, "ARTWORK")
    fuell:SetHeight(5)
    fuell:SetPoint("LEFT")
    fuell:SetPoint("RIGHT", griff, "CENTER")
    Stil.Verlauf(fuell, "HORIZONTAL", F.dunkel, F.hell)
    s:SetMinMaxValues(o.von, o.bis)
    s:SetValueStep(o.schritt)
    s:SetObeyStepOnDrag(true)
    r.slider = s

    -- Auf den Schritt runden, sonst stehen Werte wie 2,4999 im Speicher
    local function Runde(v)
        v = o.von + math.floor((v - o.von) / o.schritt + 0.5) * o.schritt
        return math.max(o.von, math.min(o.bis, v))
    end
    local function Setze(v)
        v = Runde(v)
        if v == o.lies() then return end
        o.schreib(v)
        r.wert:SetText(o.zeig(v))
    end
    function r:Zeige()
        local v = tonumber(o.lies()) or o.von
        still = true
        s:SetValue(v)
        still = false
        self.wert:SetText(o.zeig(v)) -- der gespeicherte Wert, auch ausserhalb des Bereichs
    end
    s:SetScript("OnValueChanged", function(_, v)
        if not still then Setze(v) end
    end)

    local function Pfeil(zeichen, richtung, ...)
        local b = Stil.Knopf(r, zeichen, function()
            Setze(Runde(tonumber(o.lies()) or o.von) + richtung * o.schritt)
            r:Zeige()
        end)
        b:SetSize(18, 20)
        b:SetPoint(...)
        return b
    end
    r.weniger = Pfeil("<", -1, "LEFT", 0, 0)
    r.mehr = Pfeil(">", 1, "LEFT", s, "RIGHT", 6, 0)
    r:Zeige()
    return r
end

-- ------------------------------------------------------------
-- Rollbereich mit schmaler Leiste rechts (Mausrad). inhalt ist der Rahmen,
-- in den gezeichnet wird; danach roll:Passe() aufrufen.
-- ------------------------------------------------------------
function Stil.Rollen(parent)
    local roll = CreateFrame("ScrollFrame", nil, parent)
    local inhalt = CreateFrame("Frame", nil, roll)
    inhalt:SetSize(10, 10)
    roll:SetScrollChild(inhalt)
    roll.inhalt = inhalt
    -- Eigener Inhalt, zum Beispiel ein Eingabefeld, statt des leeren Rahmens
    function roll:SetzeInhalt(neu)
        inhalt:Hide()
        self:SetScrollChild(neu)
        self.inhalt = neu
    end
    local leiste = parent:CreateTexture(nil, "OVERLAY")
    leiste:SetWidth(3)
    leiste:SetColorTexture(unpack(F.akzent))
    leiste:Hide()
    roll.leiste = leiste

    local function Mass()
        local sicht = tonumber(roll:GetHeight()) or 0
        local ganz = tonumber(roll.inhalt:GetHeight()) or 0
        return sicht, ganz, math.max(0, ganz - sicht)
    end
    function roll:Rolle(y)
        local sicht, ganz, rest = Mass()
        y = math.max(0, math.min(rest, y))
        self.lage = y
        self:SetVerticalScroll(y)
        leiste:SetShown(rest > 1)
        if rest > 1 then
            local h = math.max(20, sicht * sicht / ganz)
            leiste:SetHeight(h)
            leiste:ClearAllPoints()
            leiste:SetPoint("TOPLEFT", self, "TOPRIGHT", 4, -(sicht - h) * y / rest)
        end
    end
    function roll:Passe() self:Rolle(self.lage or 0) end
    -- Dafuer sorgen, dass der Streifen von oben bis unten zu sehen ist
    function roll:ZeigeStelle(oben, unten)
        local sicht = Mass()
        local y = self.lage or 0
        if oben < y then y = oben elseif unten > y + sicht then y = unten - sicht end
        self:Rolle(y)
    end
    roll:EnableMouseWheel(true)
    roll:SetScript("OnMouseWheel", function(self, richtung) self:Rolle((self.lage or 0) - richtung * 40) end)
    return roll
end

-- ------------------------------------------------------------
-- Kleines eigenes Fenster (Textfenster): verschiebbar, mit Titel und X
-- ------------------------------------------------------------
function Stil.KleinesFenster(name, breite, hoehe)
    local f = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
    f:SetSize(breite, hoehe)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:Hide()
    Stil.Flaeche(f, "fenster")
    -- Text soll auch vor hellem Hintergrund gut lesbar sein
    f:SetBackdropColor(0.05, 0.054, 0.066, 0.98)
    Stil.Kante(f)
    f.title = Stil.Text(f, "GameFontNormalLarge", "weiss")
    f.title:SetPoint("TOPLEFT", 14, -13)
    f.title:SetPoint("RIGHT", -40, 0)
    f.title:SetWordWrap(false)
    f.hint = Stil.Text(f, "GameFontHighlightSmall", "textDim")
    f.hint:SetPoint("TOPLEFT", 14, -38)
    f.hint:SetWidth(breite - 28)
    Stil.Zeichen(f, "X", function() f:Hide() end):SetPoint("TOPRIGHT", -6, -8)
    tinsert(UISpecialFrames, name) -- schliessbar per Escape
    return f
end
