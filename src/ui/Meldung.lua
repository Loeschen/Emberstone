-- ui/Meldung.lua (seit v1.19)
--
-- Kleine Meldung oben in der Mitte im Design von Emberstone. Vorher lief der
-- Levelaufstieg ueber Blizzards Schlachtzugswarnung. Die Meldung ist nur zum
-- Ansehen: Sie faengt keine Mausklicks ab, macht keinen Ton und arbeitet nur,
-- solange eine zu sehen ist.
local ADDON_NAME, Addon = ...
local Stil = Addon.Stil

local PLAETZE = 3        -- so viele gleichzeitig untereinander
local WARTEN = 20        -- so viele hoechstens in der Schlange, alle stehen auch im Chat
local DAUER = 6          -- Sekunden
local EIN, AUS = 0.25, 0.8
local BREITE, HOEHE, ABSTAND = 372, 60, 6

local halter
local meldungen, schlange = {}, {}

local function Baue(i)
    local m = CreateFrame("Frame", nil, halter, "BackdropTemplate")
    m:SetSize(BREITE, HOEHE)
    m:SetPoint("TOP", halter, "TOP", 0, -(i - 1) * (HOEHE + ABSTAND))
    m:EnableMouse(false)
    m:Hide()
    Stil.Flaeche(m, "fenster")
    Stil.Kante(m, 20)
    local bild = m:CreateTexture(nil, "ARTWORK")
    bild:SetSize(38, 38)
    bild:SetPoint("LEFT", 14, -1)
    bild:SetTexture(Stil.Bild("minimap"))
    bild:SetTexCoord(0.05, 0.95, 0.05, 0.95)
    m.kopf = Stil.Text(m, "GameFontHighlightSmall", "hell")
    m.kopf:SetPoint("TOPLEFT", 64, -13)
    m.text = Stil.Text(m, "GameFontHighlightLarge", "weiss")
    m.text:SetPoint("TOPLEFT", 64, -28)
    m.text:SetWordWrap(false)
    return m
end

local function Zeige(m, kopf, text)
    m.kopf:SetText(kopf)
    m.text:SetText(text)
    -- Lange Doppelnamen machen die Meldung breiter, statt gekuerzt zu werden
    m:SetWidth(math.max(BREITE, math.ceil(tonumber(m.text:GetStringWidth()) or 0) + 80))
    m.seit = GetTime()
    m:SetAlpha(0)
    m:Show()
end

local function Laeuft()
    local jetzt, offen = GetTime(), false
    for _, m in ipairs(meldungen) do
        if m:IsShown() then
            local t = jetzt - m.seit
            if t >= DAUER then
                m:Hide()
            else
                m:SetAlpha(math.max(0, math.min(1, t / EIN, (DAUER - t) / AUS)))
            end
        end
        if not m:IsShown() and #schlange > 0 then
            local n = table.remove(schlange, 1)
            Zeige(m, n[1], n[2])
        end
        offen = offen or m:IsShown()
    end
    if not offen then halter:Hide() end -- versteckt laeuft auch kein OnUpdate mehr
end

function Addon:ShowToast(kopf, text)
    if not halter then
        halter = CreateFrame("Frame", nil, UIParent)
        halter:SetSize(BREITE, PLAETZE * (HOEHE + ABSTAND))
        halter:SetPoint("TOP", 0, -88)
        halter:SetFrameStrata("DIALOG")
        halter:EnableMouse(false)
        halter:Hide()
        halter:SetScript("OnUpdate", Laeuft)
        for i = 1, PLAETZE do meldungen[i] = Baue(i) end
    end
    halter:Show()
    for _, m in ipairs(meldungen) do
        if not m:IsShown() then return Zeige(m, kopf, text) end
    end
    if #schlange < WARTEN then table.insert(schlange, { kopf, text }) end
end

Addon._toasts = function() return halter, meldungen, schlange end -- nur fuer Tests
