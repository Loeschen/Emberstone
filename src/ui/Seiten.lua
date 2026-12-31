-- ui/Seiten.lua (seit v1.19)
--
-- Was auf welcher Seite des Emberstone-Fensters steht. Alle Einstellungen aus
-- den frueheren Blizzard-Seiten sind hier, unter denselben Schluesseln und mit
-- denselben Grenzen. Der kurze Text steht unter der Option, der ausfuehrliche
-- von frueher kommt beim Drueberfahren.
local ADDON_NAME, Addon = ...
local L = Addon.L
local Stil = Addon.Stil
local F = Stil.Farben

-- Zahl mit Komma im deutschen Spiel
local function Zahl(v, stellen)
    return (string.format("%." .. stellen .. "f", v):gsub("%.", L["UI_DECIMAL"]))
end
local function Sekunden(stellen)
    return function(v) return Zahl(v, stellen) .. " s" end
end
local function Ganz(v) return tostring(math.floor(v)) end

-- ------------------------------------------------------------
-- Screenshot-Ereignisse: je eine Tafel mit Schalter und Wartezeit
-- ------------------------------------------------------------
local EREIGNISSE = {
    achievement = { "enableAchievementShots", "achievementDelay", "ACHIEVEMENT", true },
    level       = { "enableLevelShots", "levelDelay", "LEVEL" },
    boss        = { "enableBossShots", "bossDelay", "BOSS" },
    delve       = { "enableDelveShots", "delveDelay", "DELVE", true },
    challenge   = { "enableChallengeShots", "challengeDelay", "CHALLENGE", true },
    record      = { "enableChallengeNewRecordShots", "challengeNewRecordDelay", "CHALLENGE_RECORD", true },
    rare        = { "enableRareKillShots", "rareKillDelay", "RARE_KILL" },
    worldboss   = { "enableWorldBossKillShots", "worldBossKillDelay", "WORLDBOSS_KILL" },
}
local SCHALTER_BILDER = { "enableAchievementShots", "enableLevelShots", "enableBossShots", "enableDelveShots",
    "enableChallengeShots", "enableChallengeNewRecordShots", "enableRareKillShots", "enableWorldBossKillShots",
    "enableArenaWinShots", "enableBattlegroundWinShots" }

local function Ereignis(seite, spalte, name)
    local e = EREIGNISSE[name]
    local t = seite:Tafel(spalte, L["OPT_EVENT_" .. e[3] .. "_LABEL"])
    t:Schalter({ key = e[1], name = L["UI_SHOT_LABEL"],
        text = L["OPT_EVENT_" .. e[3] .. "_TOOLTIP"] .. (e[4] and L["OPT_FOREVER_UNCERTAIN"] or "") })
    t:Regler({ key = e[2], name = L["UI_DELAY_LABEL"], text = L["OPT_EVENT_DELAY_TOOLTIP"],
        von = 1, bis = 5, schritt = 0.5, zeig = Sekunden(1) })
end
local function ZweiEreignisse(a, b)
    return function(seite)
        Ereignis(seite, 1, a)
        Ereignis(seite, 2, b)
    end
end

-- ------------------------------------------------------------
-- Uebersicht: nur Zahlen, die Emberstone schon speichert
-- ------------------------------------------------------------
local ARTEN = { "sparkleQuestLoot", "sparkleHerbs", "sparkleOre", "sparkleQuestObjects", "sparkleSkinning", "sparkleChests" }

local function Zaehle(schluessel)
    local n = 0
    for _, k in ipairs(schluessel) do if Addon:GetSetting(k) then n = n + 1 end end
    return n
end

-- "Heute 19:42", "Gestern 21:47", "Do 24.12. 22:10", aelter mit Jahr ohne Uhrzeit
function Addon:FriendlyTime(t, jetzt)
    jetzt = jetzt or time()
    if type(t) ~= "number" or t <= 0 then return L["UI_NEVER"] end
    local tag = date("%Y-%m-%d", t)
    local uhr = date("%H:%M", t)
    local mittag = date("*t", jetzt)
    mittag.hour, mittag.min, mittag.sec = 12, 0, 0 -- sonst stolpert "gestern" ueber die Zeitumstellung
    if tag == date("%Y-%m-%d", jetzt) then return L["UI_TODAY"] .. " " .. uhr end
    if tag == date("%Y-%m-%d", time(mittag) - 86400) then return L["UI_YESTERDAY"] .. " " .. uhr end
    if t > jetzt or jetzt - t > 300 * 86400 then return date(L["UI_DATE_YEAR"], t) end
    local wtag = tonumber(date("%w", t)) + 1
    return L["UI_WEEKDAYS"]:sub(wtag * 4 - 3, wtag * 4):gsub("%s+$", "") .. " " .. date(L["UI_DATE_SHORT"], t) .. " " .. uhr
end

-- Protokoll auswerten: die letzten Eintraege (neueste zuerst), wie viele es
-- insgesamt sind und wie viele aus den letzten 7 Tagen. Kaputte Eintraege aus
-- alten Versionen zaehlen nicht.
function Addon:SummarizeLog(wieviele, jetzt)
    jetzt = jetzt or time()
    local letzte, ganz, woche = {}, 0, 0
    local log = self:GetDingLog()
    for i = #log, 1, -1 do
        local e = log[i]
        if type(e) == "table" and type(e.name) == "string" and type(e.level) == "number" and type(e.time) == "number" then
            ganz = ganz + 1
            if jetzt - e.time <= 7 * 86400 then woche = woche + 1 end
            if #letzte < wieviele then letzte[#letzte + 1] = e end
        end
    end
    -- Das Protokoll behaelt nur die letzten 500: Reicht es keine Woche zurueck, sind es mehr
    return letzte, ganz, woche, woche == ganz and #log >= 500
end

-- Stand der Bereiche: key der Seite, Name, an?, kurzer Text
function Addon:FeatureStates()
    local function S(k) return Addon:GetSetting(k) end
    local bilder = Zaehle(SCHALTER_BILDER)
    local melden = S("guildDingEnabled")
    local schirm, chat = S("guildDingScreen"), S("guildDingChat")
    local gilde, fluestern = S("guildDingAutoGZGuild"), S("guildDingAutoGZWhisper")
    local gz = (gilde and fluestern and "UI_STATE_GZ_BOTH") or (gilde and "UI_STATE_GZ_GUILD") or (fluestern and "UI_STATE_GZ_WHISPER")
    local spruch = #self:GetAfkPool()
    local arten, anderes = Zaehle(ARTEN), self:GetSparkleConflict()
    return {
        { "achievements", L["UI_GROUP_SHOTS"], bilder > 0, string.format(L["UI_STATE_SHOTS"], bilder, #SCHALTER_BILDER) },
        { "guild", L["UI_STATE_GUILD"], melden and (schirm or chat), not melden and L["UI_OFF"]
            or L[(schirm and chat and "UI_STATE_BOTH") or (schirm and "UI_STATE_SCREEN") or (chat and "UI_STATE_CHAT") or "UI_STATE_SILENT"] },
        { "guild", L["UI_STATE_GZ"], melden and gz, gz and (melden and L[gz] or L["UI_STATE_GZ_WAITS"]) or L["UI_OFF"] },
        { "vendor", L["UI_STATE_VENDOR"], S("tokenConfirmEnabled"),
            S("tokenConfirmEnabled") and string.format(L["UI_STATE_TOKENS"], tonumber(S("tokenConfirmLimit")) or 0) or L["UI_OFF"] },
        { "afk", L["OPT_SECTION_AFK"], S("afkTextEnabled") and spruch > 0, not S("afkTextEnabled") and L["UI_OFF"]
            or (spruch == 0 and L["UI_STATE_AFK_EMPTY"]) or string.format(L[spruch == 1 and "UI_STATE_AFK_ONE" or "UI_STATE_AFK"], spruch) },
        { "sparkle", L["OPT_SECTION_SPARKLE"], not anderes and arten > 0, anderes and string.format(L["UI_STATE_CONFLICT"], anderes)
            or (arten == 0 and L["UI_OFF"])
            or string.format(L["UI_STATE_SPARKLE"], arten, #ARTEN, L["SPARKLE_STYLE_" .. self:GetSparkleStyle().id:upper()]) },
    }
end

local LETZTE = 5

local function Uebersicht(seite)
    -- Vier Kacheln nebeneinander
    local band = seite:Tafel(0)
    Stil.Flaeche(band.rahmen, "leer")
    local kacheln = {}
    for i = 1, 4 do
        local k = Stil.Flaeche(CreateFrame("Frame", nil, band.rahmen, "BackdropTemplate"), "tafel")
        k:SetHeight(78)
        k.kopf = Stil.Text(k, "GameFontHighlightSmall", "textDim")
        k.kopf:SetPoint("TOPLEFT", 11, -10)
        k.kopf:SetPoint("RIGHT", -6, 0)
        k.kopf:SetWordWrap(false)
        k.wert = Stil.Text(k, "GameFontHighlightLarge", "text")
        k.wert:SetPoint("TOPLEFT", 11, -30)
        k.wert:SetPoint("RIGHT", -6, 0)
        k.wert:SetWordWrap(false)
        k.fuss = Stil.Text(k, "GameFontHighlightSmall", "textDim")
        k.fuss:SetPoint("TOPLEFT", 11, -57)
        k.fuss:SetPoint("RIGHT", -6, 0)
        k.fuss:SetWordWrap(false)
        kacheln[i] = k
    end
    function band:Passe(breite)
        self.rahmen:SetWidth(breite)
        local w = (breite - 24) / 4
        for i, k in ipairs(kacheln) do
            k:SetWidth(w)
            k:ClearAllPoints()
            k:SetPoint("TOPLEFT", (i - 1) * (w + 8), 0)
        end
        return 78
    end

    -- Letzte Levelaufstiege
    local liste = seite:Tafel(1, L["UI_OV_LAST"], true, true)
    local function Spalten(z, schrift, farbe)
        z.wer = Stil.Text(z, schrift, farbe)
        z.wer:SetPoint("LEFT")
        z.wer:SetWordWrap(false)
        z.stufe = Stil.Text(z, schrift, farbe)
        z.wann = Stil.Text(z, schrift, "textDim")
        z.wann:SetPoint("RIGHT")
        z.wann:SetJustifyH("RIGHT")
        z.wann:SetWordWrap(false)
        function z:Passe(breite)
            self.wer:SetWidth(breite * 0.5)
            self.stufe:ClearAllPoints()
            self.stufe:SetPoint("LEFT", breite * 0.52, 0)
            self.wann:SetWidth(breite * 0.34)
            return self.linie and 28 or 18
        end
    end
    local kopf = liste:Zeile()
    Spalten(kopf, "GameFontHighlightSmall", "textDim")
    kopf.wer:SetText(L["UI_OV_WHO"]); kopf.stufe:SetText(L["UI_OV_LEVEL"]); kopf.wann:SetText(L["UI_OV_WHEN"])
    local reihen = {}
    for i = 1, LETZTE do
        reihen[i] = liste:Zeile(true)
        Spalten(reihen[i], "GameFontHighlight", "text")
        reihen[i].stufe:SetTextColor(unpack(F.hell))
    end
    local leer = Stil.Text(liste.rahmen, "GameFontHighlight", "textDim")
    leer:SetPoint("TOPLEFT", 11, -52)
    leer:SetPoint("RIGHT", -11, 0)
    leer:SetText(L["UI_OV_NONE"])
    local fuss = liste:Fuss()

    -- Was ist eingeschaltet? Ein Klick fuehrt zur Seite
    local stand = seite:Tafel(2, L["UI_OV_STATE"], true)
    stand:Zeile().Passe = function() return 18 end -- auf gleicher Hoehe wie die Liste links
    local zustaende = {}
    for i = 1, #Addon:FeatureStates() do
        local z = stand:Zeile(true)
        local b = CreateFrame("Button", nil, z)
        b:SetAllPoints()
        b.punkt = b:CreateTexture(nil, "ARTWORK")
        b.punkt:SetSize(7, 7)
        b.punkt:SetPoint("LEFT", 1, 0)
        b.name = Stil.Text(b, "GameFontHighlight", "text")
        b.name:SetPoint("LEFT", 16, 0)
        b.pfeil = Stil.Text(b, "GameFontHighlight", "textDim")
        b.pfeil:SetPoint("RIGHT", -1, 0)
        b.pfeil:SetText(">")
        b.stand = Stil.Text(b, "GameFontHighlightSmall", "textDim")
        b.stand:SetPoint("RIGHT", -17, 0)
        b.stand:SetJustifyH("RIGHT")
        b.stand:SetWordWrap(false)
        b:SetScript("OnEnter", function(self) self.name:SetTextColor(unpack(F.hell)) end)
        b:SetScript("OnLeave", function(self) self.name:SetTextColor(unpack(F.text)) end)
        b:SetScript("OnClick", function(self) Addon:ShowWindow(self.ziel) end)
        function z:Passe() return 28 end
        zustaende[i] = b
    end
    stand:Fuss():SetText(L["UI_OV_STATE_HINT"])

    function seite:vorher()
        local ich = Addon:OwnFirstName()
        local letzte, ganz, woche, mehr = Addon:SummarizeLog(LETZTE)
        for i, k in ipairs({
            { string.format(L["UI_OV_SHOTS_CHAR"], ich), tostring(Addon:GetCharacterSetting("totalScreenshots") or 0), L["UI_OV_BY_EMBERSTONE"] },
            { L["UI_OV_SHOTS_ALL"], tostring(Addon:GetSetting("totalScreenshots") or 0), L["UI_OV_ALL_CHARS"] },
            { L["UI_OV_SHOT_LAST"], Addon:FriendlyTime(Addon:GetSetting("lastScreenshotTime")), L["UI_OV_BY_EMBERSTONE"] },
            { L["UI_OV_DINGS"], (mehr and "> " or "") .. woche, L["UI_OV_7_DAYS"] },
        }) do
            kacheln[i].kopf:SetText(k[1])
            kacheln[i].wert:SetText(k[2])
            kacheln[i].fuss:SetText(k[3])
        end
        liste.neben:SetText(ganz > 0 and string.format(L["UI_OV_LOGGED"], ganz) or "")
        kopf:SetShown(ganz > 0)
        leer:SetShown(ganz == 0)
        for i, z in ipairs(reihen) do
            local e = letzte[i]
            z:SetShown(e ~= nil)
            if e then
                z.wer:SetText(Addon:DisplayName(e.name))
                z.stufe:SetText(tostring(e.level))
                z.wann:SetText(Addon:FriendlyTime(e.time))
            end
        end
        local n = #Addon:GetIgnoreList()
        fuss:SetText(string.format(n == 1 and L["UI_OV_IGNORED_ONE"] or L["UI_OV_IGNORED"], n) .. " " .. L["UI_OV_LOG_HINT"])
        for i, z in ipairs(Addon:FeatureStates()) do
            local b = zustaende[i]
            b.ziel = z[1]
            b.name:SetText(z[2])
            b.punkt:SetColorTexture(unpack(z[3] and F.akzent or F.grau))
            b.stand:SetText(z[4])
        end
    end
end

-- ------------------------------------------------------------
-- Allgemein
-- ------------------------------------------------------------
local function Allgemein(seite)
    local t = seite:Tafel(1, L["OPT_SECTION_PREVENT_DUPES"])
    t:Schalter({ key = "preventDuplicates", name = L["OPT_PREVENT_DUPES_LABEL"], text = L["UI_T_DUPES"], tipp = L["OPT_PREVENT_DUPES_TOOLTIP"] })
    t:Regler({ key = "duplicateThreshold", name = L["OPT_DUPLICATE_THRESHOLD_LABEL"], text = L["UI_T_THRESHOLD"],
        tipp = L["OPT_DUPLICATE_THRESHOLD_TOOLTIP"], von = 0, bis = 2, schritt = 0.25, zeig = Sekunden(2) })
    t = seite:Tafel(1, L["OPT_SECTION_LESS_LAG"])
    t:Schalter({ key = "reduceQualityForShots", name = L["OPT_REDUCE_QUALITY_LABEL"], text = L["UI_T_QUALITY_ON"], tipp = L["OPT_REDUCE_QUALITY_TOOLTIP"] })
    t:Regler({ key = "screenshotQuality", name = L["OPT_SCREENSHOT_QUALITY_LABEL"], text = L["UI_T_QUALITY"],
        tipp = L["OPT_SCREENSHOT_QUALITY_TOOLTIP"], von = 0, bis = 10, schritt = 1, zeig = Ganz })
    t = seite:Tafel(2, L["OPT_SECTION_MISC"])
    t:Schalter({ key = "groupPhotoReminderEnabled", name = L["OPT_GROUP_PHOTO_LABEL"], text = L["UI_T_GROUP_PHOTO"], tipp = L["OPT_GROUP_PHOTO_TOOLTIP"] })
    -- Gespeichert wird "ausblenden", angezeigt "anzeigen"
    t:Schalter({ key = "minimapHide", name = L["OPT_MINIMAP_LABEL"], text = L["UI_T_MINIMAP"], tipp = L["OPT_MINIMAP_TOOLTIP"],
        lies = function() return not Addon:GetSetting("minimapHide") end,
        schreib = function(v) Addon:SetMinimapShown(v) end })
end

-- ------------------------------------------------------------
-- PvP
-- ------------------------------------------------------------
local function PvP(seite)
    local t = seite:Tafel(1, L["OPT_ARENA_WIN_LABEL"])
    t:Schalter({ key = "enableArenaWinShots", name = L["UI_SHOT_LABEL"], text = L["OPT_ARENA_WIN_TOOLTIP"] })
    t:Schalter({ key = "onlyRatedArena", name = L["OPT_ONLY_RATED_ARENA_LABEL"], text = string.format(L["OPT_ONLY_RATED_ARENA_TOOLTIP"], L["OPT_FOREVER_UNCERTAIN"]) })
    t = seite:Tafel(2, L["OPT_BG_WIN_LABEL"])
    t:Schalter({ key = "enableBattlegroundWinShots", name = L["UI_SHOT_LABEL"], text = L["OPT_BG_WIN_TOOLTIP"] })
    t:Schalter({ key = "onlyRatedBattlegrounds", name = L["OPT_ONLY_RATED_BG_LABEL"], text = L["OPT_ONLY_RATED_BG_TOOLTIP"] })
end

-- ------------------------------------------------------------
-- Fuer die ganze Gilde
-- ------------------------------------------------------------
local function Gilde(seite)
    local t = seite:Tafel(1, L["UI_GUILD_NEWS"], true)
    t:Schalter({ key = "guildDingEnabled", name = L["OPT_GUILD_ENABLED_LABEL"], text = L["UI_T_GUILD_ENABLED"], tipp = L["OPT_GUILD_ENABLED_TOOLTIP"],
        schreib = function(v)
            Addon:SetSetting("guildDingEnabled", v)
            Addon:StartGuildPolling() -- startet sofort neu bzw. stoppt sofort, ohne Neuladen
        end })
    t:Schalter({ key = "guildDingScreen", name = L["OPT_GUILD_SCREEN_LABEL"], text = L["UI_T_GUILD_SCREEN"] })
    t:Schalter({ key = "guildDingChat", name = L["OPT_GUILD_CHAT_LABEL"], text = L["UI_T_GUILD_CHAT"], tipp = L["OPT_GUILD_CHAT_TOOLTIP"] })
    t:Regler({ key = "guildDingPollInterval", name = L["OPT_GUILD_POLL_INTERVAL_LABEL"], text = L["UI_T_GUILD_POLL"],
        tipp = L["OPT_GUILD_POLL_INTERVAL_TOOLTIP"], von = 5, bis = 60, schritt = 5, zeig = Sekunden(0),
        schreib = function(v)
            Addon:SetSetting("guildDingPollInterval", v)
            Addon:StartGuildPolling() -- neuen Takt sofort uebernehmen
        end })
    t:Knoepfe({ { L["UI_GUILD_TEST"], function() Addon:TestGuildDing() end } })

    for _, e in ipairs({ { "guild", "GUILD", "Guild" }, { "whisper", "WHISPER", "Whisper" } }) do
        local art, gross, wort = e[1], e[2], e[3]
        t = seite:Tafel(2, L["UI_GZ_" .. gross], true)
        t:Schalter({ key = "guildDingAutoGZ" .. wort, name = L["OPT_GUILD_AUTOGZ_" .. gross .. "_LABEL"],
            text = L["UI_T_GZ_" .. gross], tipp = L["OPT_GUILD_AUTOGZ_" .. gross .. "_TOOLTIP"] })
        t:Schalter({ key = "guildDingAutoGZ" .. wort .. "Random", name = L["UI_GZ_RANDOM"],
            text = L["UI_T_GZ_RANDOM_" .. gross], tipp = L["OPT_GUILD_AUTOGZ_" .. gross .. "_RANDOM_TOOLTIP"] })
        t:Knoepfe({
            { L["GZ_EDITOR_EDIT_BUTTON"], function() Addon:ShowGZMessageDialog(art) end },
            { L["GZ_EDITOR_POOL_BUTTON"], function() Addon:ShowGZPoolEditor(art) end },
        })
    end
end

-- ------------------------------------------------------------
-- Haendler
-- ------------------------------------------------------------
local function Haendler(seite)
    local t = seite:Tafel(0, L["UI_VENDOR_TITLE"])
    t:Schalter({ key = "tokenConfirmEnabled", name = L["OPT_TOKEN_CONFIRM_LABEL"], text = L["UI_T_TOKEN"], tipp = L["OPT_TOKEN_CONFIRM_TOOLTIP"],
        schreib = function(v)
            Addon:SetSetting("tokenConfirmEnabled", v)
            Addon:InitTokenConfirm() -- wirkt sofort, ohne Neuladen
        end })
    t:Regler({ key = "tokenConfirmLimit", name = L["OPT_TOKEN_LIMIT_LABEL"], text = L["OPT_TOKEN_LIMIT_TOOLTIP"],
        von = 1, bis = 100, schritt = 1, zeig = Ganz })
    t = seite:Tafel(0, L["UI_VENDOR_ASKS"])
    for i = 1, 4 do t:Notiz(L["UI_VENDOR_ASK_" .. i], "text") end
end

-- ------------------------------------------------------------
-- AFK-Sprueche
-- ------------------------------------------------------------
local function Afk(seite)
    local t = seite:Tafel(0, L["OPT_SECTION_AFK"])
    t:Schalter({ key = "afkTextEnabled", name = L["OPT_AFK_ENABLED_LABEL"], text = L["OPT_AFK_ENABLED_TOOLTIP"] })
    t:Knoepfe({
        { L["OPT_AFK_EDIT_BUTTON"], function() Addon:ShowAfkEditor() end },
        { L["OPT_AFK_TEST_BUTTON"], function() Addon:HandleAfkCommand("test") end },
    })
    t:Notiz(L["UI_T_AFK_TEST"])
end

-- ------------------------------------------------------------
-- Glitzern
-- ------------------------------------------------------------
local function Glitzern(seite)
    local warnung = seite:Tafel(0)
    local warnText = warnung:Notiz("", "warnung").text

    local schalter = {}
    local function Haken(t, key, wort, text, tipp)
        schalter[#schalter + 1] = t:Schalter({ key = key, name = L["OPT_SPARKLE_" .. wort .. "_LABEL"], text = text,
            tipp = tipp or L["OPT_SPARKLE_" .. wort .. "_TOOLTIP"],
            schreib = function(v) Addon:SetSparkleOption(key, v) end })
    end
    local t = seite:Tafel(1, L["UI_SPARKLE_WHAT"], true)
    Haken(t, "sparkleQuestLoot", "LOOT", L["UI_T_SP_LOOT"], L["OPT_SPARKLE_LOOT_TOOLTIP"] .. "\n\n" .. L["OPT_SPARKLE_RESTART_HINT"])
    Haken(t, "sparkleHerbs", "HERBS", L["UI_T_SP_HERBS"])
    Haken(t, "sparkleOre", "ORE", L["UI_T_SP_ORE"])
    Haken(t, "sparkleQuestObjects", "QUESTOBJ", L["UI_T_SP_QUESTOBJ"])
    Haken(t, "sparkleSkinning", "SKIN", L["UI_T_SP_SKIN"])
    Haken(t, "sparkleChests", "CHEST", L["UI_T_SP_CHEST"])
    t:Notiz(L["UI_T_SP_SOFT"], nil, L["OPT_SPARKLE_SOFT_HINT"])

    t = seite:Tafel(2, L["UI_SPARKLE_EXTRAS"], true)
    Haken(t, "sparkleRareGlow", "RARE", L["UI_T_SP_RARE"])
    Haken(t, "sparkleSkillGrey", "SKILLGREY", L["UI_T_SP_SKILLGREY"])
    Haken(t, "sparkleReachFlash", "FLASH", L["UI_T_SP_FLASH"])
    Haken(t, "sparkleSound", "SOUND", L["UI_T_SP_SOUND"])
    Haken(t, "sparkleGatherFade", "GATHERFADE", L["UI_T_SP_GATHERFADE"])

    -- Fuenf Farben mit kleiner, pulsierender Vorschau. Sie bewegt sich nur,
    -- solange diese Seite zu sehen ist.
    t = seite:Tafel(2, L["UI_SPARKLE_COLOR"])
    local z = t:Zeile()
    local ansicht = { strength = 1.0, scale = 1.0, grey = false }
    local VORSCHAU, zeit = 36, 0
    z.farben = {}
    for i, stil in ipairs(Addon.SparkleStyles or {}) do
        local b = CreateFrame("Button", nil, z, "BackdropTemplate")
        b:SetHeight(64)
        b.stil = stil.id
        b.kern, b.schein = Addon.NewSparkleTextures(b)
        Addon:ApplySparkleColors(b.kern, b.schein, stil, ansicht)
        b.name = Stil.Text(b, "GameFontHighlightSmall", "textMid")
        b.name:SetPoint("BOTTOM", 0, 4)
        b.name:SetText(L["SPARKLE_STYLE_" .. stil.id:upper()])
        b:SetScript("OnClick", function() Addon:SetSparkleStyle(stil.id) end)
        Stil.Hinweis(b, L["OPT_SPARKLE_STYLE_LABEL"] .. "\n\n" .. L["OPT_SPARKLE_STYLE_TOOLTIP"])
        z.farben[i] = b
    end
    local function Male()
        for _, b in ipairs(z.farben) do Addon:DrawSparkle(b.kern, b.schein, ansicht, zeit, b, VORSCHAU, 8) end
    end
    function z:Passe(breite)
        local w = (breite - 4 * 6) / 5
        for i, b in ipairs(self.farben) do
            b:SetWidth(w)
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", (i - 1) * (w + 6), -3)
        end
        return 70
    end
    z:SetScript("OnUpdate", function(_, vergangen)
        zeit = zeit + vergangen
        Male()
    end)

    -- Ob ein anderes Glitzer-Addon laeuft, wird bei jedem Oeffnen neu geprueft
    function seite:vorher()
        local anderes = Addon:GetSparkleConflict()
        warnung.versteckt = not anderes
        warnText:SetText(anderes and string.format(L["OPT_SPARKLE_CONFLICT"], anderes) or "")
        for _, s in ipairs(schalter) do s:SetEnabled(not anderes) end
        local jetzt = Addon:GetSparkleStyle().id
        for _, b in ipairs(z.farben) do
            Stil.Flaeche(b, "farbe")
            if b.stil == jetzt then b:SetBackdropBorderColor(unpack(F.akzent)) end
            b.name:SetTextColor(unpack(b.stil == jetzt and F.weiss or F.textMid))
        end
        Male()
    end
end

-- ------------------------------------------------------------
-- Reihenfolge und Gruppen der Seitenleiste. key ist zugleich der Name des
-- Bildes in Assets (ui_<key>.tga).
-- ------------------------------------------------------------
Addon.Seiten = {
    { name = L["UI_GROUP_MAIN"],
        { key = "overview", titel = L["UI_PAGE_OVERVIEW"], baue = Uebersicht },
        { key = "general", titel = L["UI_PAGE_GENERAL"], baue = Allgemein } },
    { name = L["UI_GROUP_SHOTS"],
        { key = "achievements", titel = L["OPT_SUBCAT_ACHIEVEMENTS"], kurz = L["UI_RAIL_ACHIEVEMENTS"], baue = ZweiEreignisse("achievement", "level") },
        { key = "dungeons", titel = L["OPT_SUBCAT_DUNGEONS"], baue = ZweiEreignisse("boss", "delve") },
        { key = "mythic", titel = L["OPT_SUBCAT_MYTHICPLUS"], baue = ZweiEreignisse("challenge", "record") },
        { key = "rares", titel = L["OPT_SUBCAT_RARES"], kurz = L["UI_RAIL_RARES"], baue = ZweiEreignisse("rare", "worldboss") },
        { key = "pvp", titel = L["OPT_SUBCAT_PVP"], baue = PvP } },
    { name = L["UI_GROUP_GUILD"],
        { key = "guild", titel = L["OPT_SECTION_GUILD"], baue = Gilde } },
    { name = L["UI_GROUP_GAME"],
        { key = "vendor", titel = L["OPT_SUBCAT_VENDOR"], baue = Haendler },
        { key = "afk", titel = L["OPT_SECTION_AFK"], baue = Afk },
        { key = "sparkle", titel = L["OPT_SECTION_SPARKLE"], baue = Glitzern } },
}
