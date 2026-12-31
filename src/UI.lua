-- ui.lua
--
-- Der Eintrag in Blizzards Einstellungen. Bis v1.18 standen hier alle
-- Einstellungen als Seiten im Blizzard-Fenster. Seit v1.19 hat Emberstone ein
-- eigenes Fenster (ui/Fenster.lua, ui/Seiten.lua), hier bleibt nur ein Knopf,
-- der es oeffnet.
--
-- Der Knopf steht auf einer eigenen Flaeche (Canvas) und nutzt die alte, im
-- Spiel bestaetigte Vorlage "UIPanelButtonTemplate". Nicht wieder einfuehren:
-- CreateSettingsButtonInitializer, das zeigt auf WoW Forever nichts an.
local ADDON_NAME, Addon = ...
local L = Addon.L

function Addon:RegisterOptions()
    if self.OptionsCategory then return end
    -- Fehlt die Settings-API, geht das Fenster weiter ueber /emberstone und
    -- das Minimap-Symbol auf.
    if not (Settings and Settings.RegisterCanvasLayoutCategory) then return end

    local flaeche = CreateFrame("Frame")
    flaeche:Hide()
    local titel = flaeche:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    titel:SetPoint("TOPLEFT", 16, -16)
    titel:SetText("Emberstone")
    local text = flaeche:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("TOPLEFT", 16, -46)
    text:SetText(L["UI_BLIZZARD_TEXT"])
    local knopf = CreateFrame("Button", nil, flaeche, "UIPanelButtonTemplate")
    knopf:SetSize(200, 24)
    knopf:SetPoint("TOPLEFT", 16, -72)
    knopf:SetText(L["UI_BLIZZARD_BUTTON"])
    knopf:SetScript("OnClick", function() Addon:Try(Addon.ShowWindow, Addon) end)
    flaeche.knopf = knopf
    self.OptionsPanel = flaeche

    local ok, kategorie = pcall(Settings.RegisterCanvasLayoutCategory, flaeche, ADDON_NAME)
    if not ok or not kategorie then return end
    self.OptionsCategory = kategorie
    pcall(Settings.RegisterAddOnCategory, kategorie)
end
