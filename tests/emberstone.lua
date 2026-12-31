-- Tests zu Glitzern, Haendler, Fenster und allen anderen Bereichen. Aufruf: lua5.1 tests/emberstone.lua [Addon-Ordner] [Teil]
-- Jeder Teil laeuft in einer eigenen Welt (siehe run.sh).
-- Alle Namen sind erfunden.
local hier = arg[0]:match("^(.*)/[^/]*$") or "."
package.path = hier .. "/?.lua;" .. package.path
local W = require("spielwelt")
local teil = arg[2]
local pruefe, ist = W.pruefe, W.ist

-- Umgebung wie im Spiel -------------------------------------------------
local cvars = { screenshotQuality = "10" }
C_CVar = { GetCVar = function(n) return cvars[n] end, SetCVar = function(n, v) cvars[n] = v; return true end }
GetCVar, SetCVar = C_CVar.GetCVar, C_CVar.SetCVar
C_ChatInfo = {
    SendChatMessage = function(t, art, _, ziel) table.insert(W.gesendet, { t, art, ziel }) end,
    SendAddonMessage = function() end, RegisterAddonMessagePrefix = function() end,
    InChatMessagingLockdown = function() return W.gesperrt or false end,
}
local ich = "Testina Beispiel"
function UnitName(u) if u == "player" then return ich end end
function UnitGUID(u) return ({ player = "Player-1-0001", target = "Creature-0-1-2-3-500-000" })[u] end
function UnitFactionGroup() return "Horde" end
function UnitIsAFK() return W.afk end
function UnitExists() return true end
local roster = {}
function IsInGuild() return true end
function GetGuildInfo() return "Testgilde", "Mitglied", 3, nil end
function GetNumGuildMembers() return #roster end
function GetGuildRosterInfo(i)
    local m = roster[i]
    return m[1], "Mitglied", 3, m[2], "Magier", "", "", "", true, 0, "MAGE", 0, 0, false, false, 0, m[3]
end
C_GuildInfo = { GuildRoster = function() W.abfragen = (W.abfragen or 0) + 1 end }
function Ambiguate(n) return n end
function Screenshot() W.bilder = (W.bilder or 0) + 1; if W.bildfehler then error("kein Speicherplatz") end end
local meldungen = {}
RaidWarningUtil = { AddMessage = function(t) table.insert(meldungen, t) end }
Settings = setmetatable({ VarType = {}, OpenToCategory = function() W.blizzardOffen = true end }, { __index = function(_, k)
    if k == "RegisterVerticalLayoutCategory" or k == "RegisterVerticalLayoutSubcategory" then
        return function() return { ID = 7 }, { AddInitializer = function() end } end
    end
    return function() return {} end
end })
MARKED_AFK_MESSAGE, CLEARED_AFK, DEFAULT_AFK_MESSAGE = "Ihr seid jetzt AFK: %s", "Ihr werdet nicht mehr mit 'AFK' angezeigt.", "AFK"
local forever = teil ~= "retail"
if forever then
    function RegionalUniqueNamesEnabled() return true end
    function GetNormalizedRealmName() return nil end
    function GetRealmName() return "" end
else
    function GetNormalizedRealmName() return "Testheim" end
    function GetRealmName() return "Testheim" end
    function GetAutoCompleteRealms() return { "Testheim", "Nachbarort" } end
end

-- Rechnet die Anordnung der Fenster nach (anordnung.lua)
local A
local function anordnung()
    if not A then A = require("anordnung"); A.Start() end
end
local ns
local function starte()
    anordnung()
    ns = W.lade("Emberstone")
    W.feuer("ADDON_LOADED", "Emberstone")
    W.feuer("PLAYER_LOGIN")
    W.feuer("PLAYER_ENTERING_WORLD")
    W.vor(5)
end
local function befehl(t) W.chat = {}; SlashCmdList["EMBERSTONE"](t) end

-- Bedienelement einer Einstellung aus dem Fenster, dazu alle Seiten oeffnen
local function alleSeiten(tu)
    for _, gruppe in ipairs(ns.Seiten) do
        for _, s in ipairs(gruppe) do ns:ShowWindow(s.key); if tu then tu(s.key) end end
    end
end
local function element(key)
    local gefunden
    alleSeiten(function(seite)
        for _, e in ipairs(select(2, ns._window())[seite].elemente) do if e.key == key then gefunden = e end end
    end)
    return gefunden
end

local T = {}

function T.start()
    starte()
    W.sauber("Start mit leeren Daten ohne Fehler")
    ist(W.version("Emberstone"), "1.19", "Version in der .toc")
    pruefe(ns.OptionsCategory ~= nil, "Optionen sind da")
    befehl("")
    pruefe(EmberstoneMainFrame and EmberstoneMainFrame:IsShown(), "/emberstone oeffnet das eigene Fenster")
    ist(W.blizzardOffen, nil, "Blizzards Einstellungen bleiben zu")
end

-- Alte Daten aus 1.16 (Aufbau wie dort gespeichert) bleiben erhalten
function T.altdaten()
    EmberstoneCommon = {
        enableBossShots = true, levelDelay = 4.5, sparkleStyle = "violet", minimapAngle = 12,
        totalScreenshots = 42, lastScreenshotTime = 1700000000, guildDingPollInterval = 30,
        guildDingIgnoreList = { "Karl Muster" }, guildDingAutoGZGuildText = "Bravo %s, Stufe %d!",
        guildDingAutoGZGuildPool = { "Hurra %s %d" }, afkTextEnabled = true, afkTextPool = { "Bin Tee kochen." },
        guildDingLog = { { name = "Anna Schmidt", level = 60, time = 1700000000 } },
        guildLevelsByGuild = { ["Testgilde-"] = { ["Player-1-0002"] = 20 } },
        sparkleSaved = { loot = { graphicsOutlineMode = "2" } }, migratedFromDing = true,
    }
    EmberstoneCharacter = { totalScreenshots = 7 }
    starte()
    W.sauber("Daten aus 1.16 laden ohne Fehler")
    local c = EmberstoneCommon
    ist(c.enableBossShots, true, "Haken bleibt"); ist(c.levelDelay, 4.5, "Regler bleibt")
    ist(c.sparkleStyle, "violet", "Farbe bleibt"); ist(c.minimapAngle, 12, "Minimap-Winkel bleibt")
    ist(c.totalScreenshots, 42, "Zaehler bleibt"); ist(c.guildDingPollInterval, 30, "Takt bleibt")
    ist(EmberstoneCharacter.totalScreenshots, 7, "Charakter-Zaehler bleibt")
    ist(c.guildDingIgnoreList[1], "Karl Muster", "Ignorierliste bleibt")
    ist(c.guildDingAutoGZGuildText, "Bravo %s, Stufe %d!", "eigener Text bleibt")
    ist(c.guildDingAutoGZGuildPool[1], "Hurra %s %d", "Varianten bleiben")
    ist(c.afkTextPool[1], "Bin Tee kochen.", "AFK-Sprueche bleiben")
    ist(c.guildLevelsByGuild["Testgilde-"]["Player-1-0002"], 20, "Gildenstufen bleiben")
    -- 1.16 hat Doppelnamen gekuerzt gespeichert, die Suche findet sie weiter
    befehl("log player anna schmidt-weber")
    pruefe(W.chatHat("Anna Schmidt hat Level 60"), "gekuerzter alter Eintrag wird gefunden")
end

-- Ein falscher gespeicherter Wert darf Optionen und Befehle nicht verhindern
function T.kaputt()
    EmberstoneCommon = {
        guildDingPollInterval = 0, levelDelay = "4", minimapAngle = "abc", enableBossShots = 1,
        guildDingLog = { { name = "Karl Muster", level = 12, time = 1700000000 }, { level = 3 }, "x",
            { name = "Petra Muster", level = 30 } },
        guildDingIgnoreList = "Karl", sparkleSaved = 5, afkTextPool = 3, guildLevelsByGuild = "nein",
        guildDingAutoGZGuildPool = 1, totalScreenshots = "viele", screenshotQuality = {}, duplicateThreshold = false,
    }
    EmberstoneCharacter = "kaputt"
    starte()
    W.sauber("Start mit kaputten Daten ohne Fehler")
    pruefe(ns.OptionsCategory ~= nil, "Optionen trotz kaputter Daten")
    if not pruefe(SlashCmdList["EMBERSTONE"] ~= nil, "Slash-Befehl trotz kaputter Daten") then return end
    ist(EmberstoneCommon.enableBossShots, true, "alter Haken 1 wird zu true")
    ist(EmberstoneCommon.levelDelay, 4, "Zahl als Text wird zur Zahl")
    W.vor(60)
    pruefe((W.abfragen or 0) >= 1 and W.abfragen <= 13, "Gildenabfrage im erlaubten Takt")
    befehl("log")
    pruefe(W.chatHat("Karl Muster hat Level 12"), "gute Eintraege im Protokoll trotz kaputter Nachbarn")
    for _, b in ipairs({ "log level 30", "log player karl muster", "ignore list", "afk list", "gzmsg guild pool list" }) do befehl(b) end
    roster = { { "Karl Muster", 12, "Player-1-0003" } }
    W.feuer("GUILD_ROSTER_UPDATE")
    W.feuer("PLAYER_LEVEL_UP", 2); W.vor(10)
    ist(W.bilder, 1, "Screenshot geht")
    W.sauber("Befehle und Ereignisse mit kaputten Daten")
end

-- Scheitert ein einzelner Schritt beim Start, laufen die anderen
function T.schritt()
    local echt = C_Timer.NewTicker
    C_Timer.NewTicker = function() C_Timer.NewTicker = echt; error("gibt es nicht") end
    starte()
    ist(#W.fehler, 1, "der Fehler wird genau einmal gemeldet")
    W.fehler = {}
    pruefe(ns.OptionsCategory ~= nil, "Optionen trotz Fehler im Gilden-Takt")
    pruefe(SlashCmdList["EMBERSTONE"] ~= nil, "Slash-Befehl trotz Fehler im Gilden-Takt")
end

local function steige(name, guid)
    roster = { { name, 10, guid } }
    W.feuer("GUILD_ROSTER_UPDATE")
    roster[1][2] = 11
    W.feuer("GUILD_ROSTER_UPDATE")
    W.vor(20)
end

-- Forever: Namen ohne Realm, mit Bindestrich
function T.namen()
    EmberstoneCommon = { guildDingAutoGZGuild = true, guildDingAutoGZWhisper = true }
    starte()
    steige("Anna Schmidt-Weber", "Player-1-0010")
    ist(W.gesendet[1] and W.gesendet[1][3], "Anna Schmidt-Weber", "Fluestern an den vollen Namen")
    pruefe(W.gesendet[2] and W.gesendet[2][1]:find("Anna Schmidt%-Weber"), "Glueckwunsch nennt den ganzen Doppelnamen")
    ist(EmberstoneCommon.guildDingLog[1].name, "Anna Schmidt-Weber", "Protokoll mit ganzem Doppelnamen")
    ist(ns:NormalizeName("Anne-Marie"), "Anne-Marie", "Vorname mit Bindestrich bleibt ganz")
    ns:AddIgnore("Anna Schmidt")
    ist(ns:IsIgnored("Anna Schmidt-Weber"), false, "Ignorieren trifft nicht die falsche Person")
    ist(ns:IsIgnored("Anna Schmidt"), true, "Ignorieren trifft die richtige Person")
    W.sauber("Namen")
end

function T.retail()
    ich = "Testina"
    EmberstoneCommon = { guildDingAutoGZGuild = true }
    starte()
    ist(ns:NormalizeName("Max-Testheim"), "Max", "eigener Realm")
    ist(ns:NormalizeName("Max-Nachbarort"), "Max", "verbundener Realm")
    ist(ns:NormalizeName("Max-Fernland"), "Max", "fremder Realm in uebergreifender Gilde")
    ns:AddIgnore("Max")
    ist(ns:IsIgnored("Max-Fernland"), true, "Ignorieren ohne Realm")
    steige("Ida-Testheim", "Player-1-0011")
    ist(W.gesendet[1] and W.gesendet[1][1]:find("Testheim") or nil, nil, "Glueckwunsch ohne Realm")
    W.sauber("Retail")
end

function T.umlaute()
    starte()
    befehl("ignore add ödön östlich")
    ist(ns:IsIgnored("Ödön Östlich"), true, "Ignorierliste findet Umlaute in anderer Schreibung")
    EmberstoneCommon.guildDingLog = { { name = "Ägidius Übel", level = 40, time = 1700000000 } }
    befehl("log player ägidius übel")
    pruefe(W.chatHat("Ägidius Übel hat Level 40"), "Protokollsuche mit Umlauten")
    W.sauber("Umlaute")
end

-- AFK-Spruch: Blizzards Text in allen Schreibweisen
local function afk(format)
    MARKED_AFK_MESSAGE = format
    EmberstoneCommon = { afkTextEnabled = true, afkTextPool = { "Bin Tee kochen." } }
    starte()
    W.afk = true
    W.feuer("CHAT_MSG_SYSTEM", (format:gsub("%%1?%$?s", "AFK")))
    W.vor(1)
    ist(W.gesendet[1] and W.gesendet[1][1], "Bin Tee kochen.", "Spruch wird gesetzt bei " .. format)
    return (format:gsub("%%1?%$?s", "Bin Tee kochen."))
end
function T.afk_einfach() afk("Ihr seid nun abwesend: %s"); W.sauber("AFK") end
function T.afk_nummeriert() afk("Ihr seid (nun) abwesend: %1$s."); W.sauber("AFK") end
function T.afk_zurueck()
    local text = afk("Ihr seid jetzt AFK: %s")
    W.feuer("CHAT_MSG_SYSTEM", text)
    W.afk = false -- Spieler bewegt sich, bevor Emberstone nachsieht
    W.vor(10)
    ist(#W.gesendet, 1, "wer schon wieder da ist, wird nicht noch einmal AFK gesetzt")
    W.afk = true
    W.feuer("CHAT_MSG_SYSTEM", "Ihr seid jetzt AFK: AFK"); W.vor(1)
    ist(#W.gesendet, 2, "beim naechsten AFK gibt es wieder einen Spruch")
end
function T.afk_geheim()
    afk("Ihr seid jetzt AFK: %s")
    W.afk = W.geheim("boolean")
    W.vor(10)
    ist(W.ungefragt(), 0, "geheimes UnitIsAFK wird vor dem Benutzen geprueft")
    W.afk = true
    W.feuer("CHAT_MSG_SYSTEM", "Ihr seid jetzt AFK: AFK"); W.vor(1)
    ist(#W.gesendet, 2, "danach geht der AFK-Spruch weiter")
    W.sauber("AFK mit geheimen Werten")
end
function T.afk_aufgeben()
    afk("Ihr seid jetzt AFK: %s")
    W.chat = {}; W.vor(20)
    ist(#W.chat, 1, "bei Misserfolg nur eine Zeile, Blizzards Meldung steht seit 1.16 schon da")
end

-- Glitzern in Instanzen: UnitIsUnit liefert einen geheimen Wert
function T.glitzern()
    EmberstoneCommon = { sparkleHerbs = true }
    function UnitIsUnit() return W.instanz and W.geheim("boolean") or true end
    function UnitIsDead() return false end
    C_NamePlate = { GetNamePlateForUnit = function() return UIParent end, GetNamePlates = function() return {} end }
    function SetUnitCursorTexture() return true end
    local echt = UnitGUID
    function UnitGUID(u) if u == "player" then return echt(u) end return "GameObject-0-1-2-3-1618-000" end
    starte()
    W.feuer("NAME_PLATE_UNIT_ADDED", "nameplate1")
    W.sauber("Glitzern in der offenen Welt")
    W.instanz = true
    W.feuer("NAME_PLATE_UNIT_ADDED", "nameplate2")
    W.feuer("PLAYER_SOFT_INTERACT_CHANGED")
    W.vor(5)
    W.sauber("Glitzern in einer Instanz")
end

function T.lebenspunkte()
    local n = 0
    function UnitIsDead() n = n + 1; return true end
    function UnitClassification() return "rare" end
    starte()
    for _ = 1, 100 do W.feuer("UNIT_HEALTH", "target") end
    ist(n, 0, "beide Haken aus: UNIT_HEALTH tut nichts")
    EmberstoneCommon.enableRareKillShots = true
    W.feuer("UNIT_HEALTH", "target"); W.vor(10)
    ist(n, 1, "Haken an: Ziel wird geprueft")
    ist(W.bilder, 1, "Bild vom seltenen Gegner")
end

function T.screenshot()
    starte()
    W.bildfehler = true
    W.feuer("PLAYER_LEVEL_UP", 2); W.vor(10)
    ist(cvars.screenshotQuality, "10", "Bildqualitaet kommt auch nach einem Fehler zurueck")
    ist(#W.fehler, 1, "der Fehler wird gemeldet")
    ist(EmberstoneCommon.totalScreenshots, 0, "ein misslungenes Bild zaehlt nicht")
    W.fehler, W.bildfehler = {}, false
    W.feuer("PLAYER_LEVEL_UP", 3); W.vor(10)
    ist(EmberstoneCommon.totalScreenshots, 1, "danach geht es weiter")
    ist(cvars.screenshotQuality, "10", "Bildqualitaet wieder wie vorher")
end

-- Eigener Glueckwunschtext: eigenes Fenster statt StaticPopup
function T.fenster()
    function StaticPopup_Show(w) W.popup = w end
    starte()
    ist(next(StaticPopupDialogs), nil, "kein Eintrag in Blizzards StaticPopupDialogs")
    befehl("gzmsg guild")
    ist(W.popup, nil, "kein StaticPopup")
    local f = EmberstoneGZTextEditor
    if not pruefe(f and f:IsShown(), "Fenster offen") then return end
    ist(f.editBox:GetText(), ns:GetGZTemplate("guild"), "aktueller Text steht drin")
    pruefe(not f.title:GetText():find("%%", 1, true), "Ueberschrift zeigt %s, nicht %%s")
    f.editBox:SetText("ohne Platzhalter")
    W.skript(f.editBox, "OnEnterPressed")
    ist(f:IsShown(), true, "ungueltiger Text: Fenster bleibt offen")
    f.editBox:SetText("Bravo %s, Stufe %d!")
    W.skript(f.editBox, "OnEnterPressed")
    ist(f:IsShown(), false, "gueltiger Text: Fenster zu")
    ist(ns:GetGZTemplate("guild"), "Bravo %s, Stufe %d!", "Text gespeichert")
    befehl("gzmsg whisper")
    f.editBox:SetText("anders %d")
    W.skript(f.editBox, "OnEscapePressed")
    ist(f:IsShown(), false, "Escape schliesst")
    pruefe(ns:GetGZTemplate("whisper") ~= "anders %d", "Escape speichert nicht")
    W.sauber("Fenster")
end

-- Ein Fehler beim Senden haelt die Warteschlange nicht an
function T.schlange()
    EmberstoneCommon = { guildDingAutoGZGuild = true }
    starte()
    local alt, kaputt = C_ChatInfo.SendAddonMessage, true
    local druck = print
    C_ChatInfo.SendChatMessage = function(t)
        if kaputt then kaputt = false; error("gesperrt") end
        table.insert(W.gesendet, t)
    end
    print = function(...) if tostring((...)) == ns.L["GUILD_DING_GZ_SEND_FAILED"] then print = druck; error("Chatfenster kaputt") end druck(...) end
    steige("Karl Muster", "Player-1-0020")
    steige("Petra Muster", "Player-1-0021")
    ist(#W.gesendet, 1, "der zweite Glueckwunsch kommt an")
end

-- Ein Durchlauf ueber die ganze Gilde bleibt billig
function T.tempo()
    starte()
    for i = 1, 1000 do roster[i] = { "Name" .. i .. " Test-Haus", 10, "Player-1-1" .. i } end
    W.feuer("GUILD_ROSTER_UPDATE")
    collectgarbage(); collectgarbage()
    local vor, t = collectgarbage("count"), os.clock()
    for _ = 1, 50 do W.feuer("GUILD_ROSTER_UPDATE") end
    t = (os.clock() - t) / 50 * 1000
    collectgarbage(); collectgarbage()
    pruefe(collectgarbage("count") - vor < 200, "Speicher waechst nicht mit jeder Gildenabfrage")
    pruefe(t < 40, ("Gildenabgleich mit 1000 Mitgliedern dauert %.1f ms"):format(t))
    W.sauber("Tempo")
end

-- Haendler --------------------------------------------------------
-- Nachgebaut nach dem Ablauf in Blizzards MerchantFrame.lua, StaticPopup.lua
-- und GameDialogDefs.lua (Forever 1.60.1.71619). Ware: marken = Liste der
-- Kosten { menge, link, waehrung }, fenster = welches Fenster aufgeht.
local NONREF, TOKEN = "CONFIRM_PURCHASE_NONREFUNDABLE_ITEM", "CONFIRM_PURCHASE_TOKEN_ITEM"
local REAL, SETMARKE, NEU = "item:1", "item:2", "item:3"
local ware, gekauft, offen, taste, zeiger, dialoge
local function haendler(einstellungen)
    EmberstoneCommon = einstellungen or { tokenConfirmEnabled = true }
    gekauft, offen, taste, zeiger, dialoge = {}, {}, false, nil, {}
    ware = {
        { name = "Kiste", marken = { { 5, REAL } }, fenster = NONREF },
        { name = "Ring", marken = { { 75, REAL } }, fenster = NONREF },
        { name = "Umhang", marken = { { 25, REAL } }, fenster = NONREF },
        { name = "Guertel", marken = { { 26, REAL } }, fenster = NONREF },
        { name = "Pfeile", stapel = 20, marken = { { 2, REAL } }, fenster = NONREF },
        { name = "Doppelt", marken = { { 5, REAL }, { 3, nil, "Ehre" } }, fenster = NONREF },
        { name = "Mit Gold", marken = { { 5, REAL } }, gold = 100, fenster = NONREF },
        { name = "Rueckgabe", marken = { { 5, REAL } }, fenster = TOKEN },
        { name = "Waehrung", marken = { { 10, nil, "Ehre" } }, fenster = TOKEN },
        { name = "Setteil", marken = { { 1, SETMARKE } }, fenster = NONREF },
        { name = "Unbekannt", marken = { { 5, NEU } }, fenster = NONREF },
        { name = "Begrenzt", marken = { { 5, REAL } }, fenster = "CONFIRM_PURCHASE_ITEM_DELAYED" },
        { name = "Ohne Fenster", marken = { { 5, REAL } } },
        { name = "Rueckgabe teuer", marken = { { 75, REAL } }, fenster = TOKEN },
        { name = "Nur Gold", marken = {}, gold = 100, fenster = NONREF },
    }
    C_MerchantFrame = { GetItemInfo = function(i)
        local w = ware[i]
        return { name = w.name, price = w.gold or 0, stackCount = w.stapel or 1, hasExtendedCost = #w.marken > 0 }
    end }
    function GetMerchantItemCostInfo(i) return ware[i].anzahl or #ware[i].marken end
    function GetMerchantItemCostItem(i, k)
        local m = ware[i].marken[k]
        if not m then return nil, 0, nil, nil end
        return 1, m[1], m[2], m[3]
    end
    C_Item = { GetItemInfo = function(link)
        local groesse = ({ [REAL] = 250, [SETMARKE] = 1 })[link]
        if groesse then return link, link, 2, 60, 0, "", "", groesse end
    end }
    function BuyMerchantItem(i, n) table.insert(gekauft, { i, n }) end
    function GetCursorInfo() return zeiger end
    function IsModifierKeyDown() return taste end
    InputUtil = { IsGamepadUIEnabled = function() return W.gamepad or false end }

    MerchantFrame = W.neu("Frame", "MerchantFrame")
    local function kaufen() BuyMerchantItem(MerchantFrame.itemIndex, MerchantFrame.count) end
    for _, w in ipairs({ NONREF, TOKEN, "CONFIRM_PURCHASE_ITEM_DELAYED", "CONFIRM_HIGH_COST_ITEM" }) do
        StaticPopupDialogs[w] = { OnAccept = kaufen }
    end
    for _, w in ipairs({ "DELETE_ITEM", "EQUIP_BIND", "CONFIRM_REFUND_TOKEN_ITEM", "CONFIRM_MERCHANT_TRADE_TIMER_REMOVAL",
        "TRADE_MONEY", "SEND_MONEY", "PARTY_INVITE" }) do
        StaticPopupDialogs[w] = { OnAccept = function() W.falsch = w end }
    end
    for i = 1, 4 do
        local d, ja = W.neu("Frame", "StaticPopup" .. i), W.neu("Button")
        d._shown = false
        function d.GetButton1() return ja end
        ja:SetScript("OnClick", function(_, knopf)
            assert(knopf == "LeftButton")
            W.klicks = (W.klicks or 0) + 1
            if not d:IsShown() then return end
            StaticPopupDialogs[d.which].OnAccept(d, d.data)
            d:Hide()
        end)
        d:SetScript("OnHide", function()
            for k = #offen, 1, -1 do if offen[k] == d then table.remove(offen, k) end end
            if #offen > 0 and W.imHaken then W.unsauber = true end -- Blizzard legt die Liste nur leer neu an
        end)
        dialoge[i] = d
    end
    function StaticPopup_Visible(w) for _, d in ipairs(offen) do if d.which == w then return d:GetName(), d end end end
    function StaticPopup_ForEachShownDialog(fn) for _, d in ipairs(offen) do fn(d) end end
    function StaticPopup_Show(w, _, _, data)
        local d = select(2, StaticPopup_Visible(w))
        if d then d:Hide() end
        for _, frei in ipairs(dialoge) do if not d and not frei:IsShown() then d = frei end end
        d.which, d.data = w, data
        table.insert(offen, d)
        d:Show()
        return d
    end
    function MerchantFrame_ConfirmExtendedItemCost(knopf, menge)
        local i = knopf:GetID()
        MerchantFrame.itemIndex, MerchantFrame.count = i, menge
        menge = menge or ware[i].stapel or 1
        if not ware[i].fenster then BuyMerchantItem(i, menge) return end
        if ware[i].zu then MerchantFrame:Hide() end
        StaticPopup_Show(ware[i].fenster, "", "", { index = i, count = menge })
        if ware[i].verstellt then MerchantFrame.count = ware[i].verstellt end
    end
    -- Merkt sich, ob Emberstone im Haken etwas an Blizzards Tabellen aendert
    local echt = hooksecurefunc
    function hooksecurefunc(name, fn)
        echt(name, function(...)
            local vorher = {}
            for _, t in ipairs({ MerchantFrame, StaticPopupDialogs }) do
                for k, v in pairs(t) do vorher[#vorher + 1] = { t, k, v } end
            end
            local n = #vorher
            W.imHaken = true; fn(...); W.imHaken = false
            for _, t in ipairs({ MerchantFrame, StaticPopupDialogs }) do for _ in pairs(t) do n = n - 1 end end
            for _, e in ipairs(vorher) do if e[1][e[2]] ~= e[3] then n = 99 end end
            if n ~= 0 then W.unsauber = true end
        end)
    end
    starte()
end
-- Rechtsklick auf Ware i, mit Menge: OK im Mengenfenster
local function klick(i, menge)
    local knopf = W.neu("Button")
    knopf:SetID(i)
    MerchantFrame_ConfirmExtendedItemCost(knopf, menge)
end
-- Ein Kauf, danach der Stand: wie oft gekauft, wie viele Fenster noch offen
local function kauf(i, menge, kaeufe, fenster, was)
    gekauft = {}
    klick(i, menge)
    ist(#gekauft, kaeufe, was .. ": Kaeufe")
    ist(#offen, fenster, was .. ": offene Fenster")
    for k = #offen, 1, -1 do offen[k]:Hide() end
end
local function sauberBlieb()
    pruefe(not W.unsauber, "nichts von Blizzard veraendert oder verunreinigt")
    W.sauber("Haendler")
end

function T.haendler_aus()
    haendler({})
    ist(EmberstoneCommon.tokenConfirmEnabled, false, "ab Werk aus")
    ist(EmberstoneCommon.tokenConfirmLimit, 25, "ab Werk bis 25")
    kauf(1, nil, 0, 1, "aus")
    for _, n in ipairs(W.gehookt) do pruefe(n ~= "MerchantFrame_ConfirmExtendedItemCost", "aus: nichts eingehaengt") end
    sauberBlieb()
end
function T.haendler_an()
    haendler()
    klick(1)
    ist(#gekauft, 1, "genau ein Kauf")
    ist(W.klicks, 1, "genau ein Klick auf Ja")
    ist(gekauft[1] and gekauft[1][1], 1, "die angeklickte Ware")
    ist(#offen, 0, "Fenster zu")
    W.vor(60)
    ist(#gekauft, 1, "danach kauft nichts von selbst weiter")
    klick(1)
    ist(#gekauft, 2, "zweiter Klick, zweiter Kauf")
    kauf(8, nil, 1, 0, "Fenster fuer Ware mit Rueckgabe")
    kauf(14, nil, 0, 1, "auch dort gilt die Obergrenze")
    kauf(9, nil, 1, 0, "Marke, die eine Waehrung ist")
    for _, n in ipairs(W.gehookt) do pruefe(n ~= "StaticPopup_Show", "nicht an alle Nachfragen gehaengt") end
    sauberBlieb()
end
function T.haendler_grenze()
    haendler()
    kauf(3, nil, 1, 0, "genau 25")
    kauf(4, nil, 0, 1, "26")
    kauf(2, nil, 0, 1, "75")
    EmberstoneCommon.tokenConfirmLimit = 75
    kauf(2, nil, 1, 0, "75 bei Grenze 75")
    EmberstoneCommon.tokenConfirmLimit = 4
    kauf(1, nil, 0, 1, "5 bei Grenze 4")
    sauberBlieb()
end
function T.haendler_menge()
    haendler()
    kauf(1, 5, 1, 0, "fuenf Kisten sind 25")
    klick(1, 5)
    ist(gekauft[#gekauft][2], 5, "alle fuenf gekauft")
    kauf(1, 6, 0, 1, "sechs Kisten sind 30")
    kauf(5, nil, 1, 0, "ein Stapel Pfeile kostet 2")
    kauf(5, 240, 1, 0, "zwoelf Stapel kosten 24")
    kauf(5, 260, 0, 1, "dreizehn Stapel kosten 26")
    kauf(5, 30, 1, 0, "anderthalb Stapel kosten 3")
    kauf(5, 25, 0, 1, "krumme Menge, Preis nicht eindeutig")
    sauberBlieb()
end
function T.haendler_mehrere_kosten()
    haendler()
    kauf(6, nil, 0, 1, "zwei Waehrungen")
    kauf(7, nil, 0, 1, "Marken und Gold")
    kauf(15, nil, 0, 1, "nur Gold")
    ware[6].anzahl = 1
    kauf(6, nil, 0, 1, "Spiel zaehlt eine, nennt aber zwei")
    ware[1].anzahl = 2
    kauf(1, nil, 0, 1, "Spiel zaehlt zwei, nennt aber eine")
    sauberBlieb()
end
function T.haendler_preis_unlesbar()
    haendler()
    kauf(11, nil, 0, 1, "Marke dem Spiel noch nicht bekannt")
    kauf(10, nil, 0, 1, "nicht stapelbares Einzelstueck")
    for _, m in ipairs({ { false }, { 0, REAL }, { -5, REAL }, { "5", REAL }, { W.geheim("number"), REAL }, { 5, W.geheim("string") },
        { 5, nil, W.geheim("string") }, { 5 } }) do
        ware[1].marken = { { m[1] or nil, m[2], m[3] } }
        kauf(1, nil, 0, 1, "Preis " .. tostring(m[1]) .. " / " .. tostring(m[2] or m[3]))
    end
    ware[1].marken = { { 5, REAL } }
    ware[1].anzahl = W.geheim("number")
    kauf(1, nil, 0, 1, "Zahl der Marken verdeckt")
    ware[1].anzahl = nil
    ware[1].gold = W.geheim("number")
    kauf(1, nil, 0, 1, "Goldpreis verdeckt")
    ware[1].gold = nil
    local info = C_MerchantFrame.GetItemInfo
    C_MerchantFrame.GetItemInfo = function() return nil end
    kauf(1, 1, 0, 1, "keine Angaben zur Ware")
    C_MerchantFrame.GetItemInfo = info
    sauberBlieb()
    C_MerchantFrame.GetItemInfo = function() error("weg") end
    kauf(1, nil, 0, 1, "Abfrage wirft einen Fehler")
    ist(#W.fehler, 1, "der Fehler wird gemeldet, das Fenster bleibt")
    W.fehler, C_MerchantFrame.GetItemInfo = {}, info
    kauf(1, nil, 1, 0, "danach geht es weiter")
    sauberBlieb()
end
function T.haendler_taste()
    haendler()
    taste = true
    kauf(1, 2, 0, 1, "Taste beim OK gehalten")
    taste, zeiger = false, "merchant"
    kauf(1, nil, 0, 1, "in die Tasche gezogen")
    zeiger = nil
    W.gamepad = true
    kauf(1, nil, 0, 1, "Gamepad")
    W.gamepad = false
    kauf(1, 2, 1, 0, "ohne Taste")
    sauberBlieb()
end
function T.haendler_falsches_fenster()
    haendler()
    kauf(12, nil, 0, 1, "Fenster mit Bedenkzeit")
    for w in pairs(StaticPopupDialogs) do
        gekauft = {}
        StaticPopup_Show(w, "", "", { index = 1, count = 1 })
        W.vor(5)
        ist(#gekauft, 0, w .. " ohne Klick auf Ware: kein Kauf")
        ist(#offen, 1, w .. " bleibt offen")
        klick(1)
        pruefe(w == NONREF or #gekauft == 0, w .. " ist noch offen: es wird nicht bestaetigt")
        for k = #offen, 1, -1 do offen[k]:Hide() end
    end
    ist(W.falsch, nil, "keine andere Nachfrage bestaetigt")
    -- Altes Fenster steht noch, der naechste Klick oeffnet gar keines
    klick(2); gekauft = {}
    klick(13)
    ist(#gekauft, 1, "nur der direkte Kauf, das alte Fenster loest keinen zweiten aus")
    ist(#offen, 1, "altes Fenster bleibt offen")
    for k = #offen, 1, -1 do offen[k]:Hide() end
    -- Dasselbe mit derselben Ware
    klick(2); ware[2].fenster, ware[2].marken, gekauft = nil, { { 5, REAL } }, {}
    klick(2)
    ist(#gekauft, 1, "auch bei derselben Ware nur ein Kauf")
    for k = #offen, 1, -1 do offen[k]:Hide() end
    -- Altes Fenster von vor dem Einschalten: Emberstone hat es nie gesehen
    EmberstoneCommon.tokenConfirmEnabled = false
    klick(3)
    EmberstoneCommon.tokenConfirmEnabled = true
    gekauft = {}
    klick(13)
    ist(#gekauft, 1, "unbekanntes altes Fenster gehoert zu anderer Ware")
    for k = #offen, 1, -1 do offen[k]:Hide() end
    -- Das Fenster zeigt eine andere Menge, als gekauft wuerde
    ware[1].verstellt = 5
    kauf(1, 2, 0, 1, "Menge im Fenster passt nicht zum Kauf")
    sauberBlieb()
end
function T.haendler_zu()
    haendler()
    ware[1].zu = true
    kauf(1, nil, 0, 1, "Haendler schon geschlossen")
    sauberBlieb()
end
function T.haendler_knopf_gesperrt()
    haendler()
    for _, d in ipairs(dialoge) do d.GetButton1():SetEnabled(false) end
    kauf(1, nil, 0, 1, "Ja ist gesperrt")
    sauberBlieb()
end
function T.haendler_optionen()
    haendler({ tokenConfirmLimit = 7.5 })
    ist(ns.Defaults.tokenConfirmEnabled, false, "Schalter ab Werk aus")
    ist(ns.Defaults.tokenConfirmLimit, 25, "Obergrenze ab Werk 25")
    ist(ns:GetSetting("tokenConfirmLimit"), 7, "gespeicherte krumme Grenze wird ganz")
    local an, grenze = element("tokenConfirmEnabled"), element("tokenConfirmLimit")
    if not pruefe(an and grenze, "Schalter und Obergrenze sind da") then return end
    kauf(1, nil, 0, 1, "noch aus")
    an:Click()
    kauf(1, nil, 1, 0, "eingeschaltet wirkt sofort")
    an:Click()
    kauf(1, nil, 0, 1, "ausgeschaltet wirkt sofort")
    an:Click(); an:Click(); an:Click()
    W.klicks = 0
    kauf(1, nil, 1, 0, "mehrmals umgeschaltet")
    ist(W.klicks, 1, "trotzdem nur ein Klick")
    grenze.weniger:Click(); grenze.weniger:Click(); grenze.weniger:Click()
    ist(ns:GetSetting("tokenConfirmLimit"), 4, "Pfeil am Regler senkt die Obergrenze")
    kauf(1, nil, 0, 1, "fuenf Marken sind jetzt zu viel")
    local n = 0
    for _, name in ipairs(W.gehookt) do if name == "MerchantFrame_ConfirmExtendedItemCost" then n = n + 1 end end
    ist(n, 1, "nur einmal eingehaengt")
    for _, k in ipairs({ "OPT_SUBCAT_VENDOR", "OPT_TOKEN_CONFIRM_LABEL", "OPT_TOKEN_CONFIRM_TOOLTIP",
        "OPT_TOKEN_LIMIT_LABEL", "OPT_TOKEN_LIMIT_TOOLTIP" }) do
        pruefe(ns.L[k] ~= k, "Text " .. k .. " ist da")
    end
    sauberBlieb()
end
function T.haendler_ohne_blizzard()
    haendler({ tokenConfirmEnabled = true, tokenConfirmLimit = "kaputt" })
    ist(EmberstoneCommon.tokenConfirmLimit, 25, "kaputte Grenze wird zum Standard")
    MerchantFrame_ConfirmExtendedItemCost, ns._tokenConfirmHooked = nil, nil
    ns:InitTokenConfirm()
    sauberBlieb()
end

-- Fenster --------------------------------------------------------
local TAG = 86400
local function beispiel(mehr)
    function GetAddOnMetadata(name, feld) return feld == "Version" and W.version(name) or nil end
    local jetzt = time()
    EmberstoneCommon = {
        enableBossShots = true, totalScreenshots = 312, lastScreenshotTime = jetzt - 2000,
        guildDingAutoGZGuild = true, guildDingAutoGZGuildRandom = true, afkTextEnabled = true,
        guildDingIgnoreList = { "Karl Muster", "Petra Muster" },
        guildDingLog = {
            { name = "Ida Falk", level = 12, time = jetzt - 20 * TAG }, { name = "Merle Sommer", level = 41, time = jetzt - 3 * TAG },
            "kaputt", { name = "Jorin Anders-Holt", level = 31, time = jetzt - 2 * TAG }, { name = "Ida Falk", level = 23, time = jetzt - TAG },
            { level = 5 }, { name = "Tovin Brandt", level = 60, time = jetzt - 9000 }, { name = "Merle Sommer", level = 42, time = jetzt - 600 },
        },
    }
    for k, v in pairs(mehr or {}) do EmberstoneCommon[k] = v end
    EmberstoneCharacter = { totalScreenshots = 47 }
    function UnitClass() return "Krieger", "WARRIOR" end
    function UnitLevel() return 60 end
    RAID_CLASS_COLORS = { WARRIOR = { r = 0.78, g = 0.61, b = 0.43 } }
    ich = "Aldric Muster"
end
-- Gespeicherte Daten als Text; leere Listen zaehlen nicht
local function stand(t)
    local teile = {}
    for k, v in pairs(t) do
        if type(v) == "table" then v = stand(v) end
        if v ~= "{}" then teile[#teile + 1] = tostring(k) .. "=" .. type(v) .. ":" .. tostring(v) end
    end
    table.sort(teile)
    return "{" .. table.concat(teile, ";") .. "}"
end
local function laeuftEtwas()
    for _, f in ipairs(W.frames) do if f._scripts.OnUpdate and f:IsVisible() then return true end end
    return false
end

function T.fenster_auf_und_zu()
    W.kampf = true -- alles im Kampf: anders als bei Blizzards Einstellungen muss es auch dann gehen
    local vorher = #W.frames
    starte()
    ist(EmberstoneMainFrame, nil, "vor dem ersten Oeffnen ist nichts gebaut")
    befehl("")
    local f = EmberstoneMainFrame
    ist(f:IsShown(), true, "/emberstone oeffnet"); ist(#W.chat, 0, "ohne Hinweis auf den Kampf")
    befehl("ding"); befehl("")
    W.skript(EmberstoneMinimapButton, "OnClick", "LeftButton")
    local offen = f:IsShown()
    W.skript(EmberstoneMinimapButton, "OnClick", "LeftButton")
    ist(offen, not f:IsShown(), "Minimap-Symbol schaltet um")
    f:Hide(); Emberstone_OnAddonCompartmentClick()
    ist(f:IsShown(), true, "Eintrag im Addon-Menue oeffnet")
    f.kreuz:Click(); ist(f:IsShown(), false, "X schliesst")
    ns.OptionsPanel.knopf:Click(); ist(f:IsShown(), true, "Knopf in den Blizzard-Einstellungen oeffnet")
    ns.OptionsPanel.knopf:Click(); ist(f:IsShown(), true, "noch ein Klick dort laesst es offen")
    local da = false
    for _, n in ipairs(UISpecialFrames) do da = da or n == "EmberstoneMainFrame" end
    pruefe(da, "Escape schliesst das Fenster")
    -- Einklappen
    local oben, links = f:GetTop(), f:GetLeft()
    f.klappe:Click()
    ist(f:GetHeight() < 60, true, "eingeklappt bleibt nur die Kopfzeile")
    ist(f:GetTop(), oben, "Oberkante bleibt stehen"); ist(f:GetLeft(), links, "linke Kante bleibt stehen")
    ist(ns:GetSetting("windowPos"), nil, "Einklappen speichert keine Lage")
    befehl(""); ist(f:GetHeight() > 500, true, "/emberstone klappt wieder auf")
    W.skript(EmberstoneMinimapButton, "OnClick", "RightButton")
    pruefe(W.chatHat("Testnachricht"), "Rechtsklick aufs Symbol zeigt weiter die Testmeldung")
    alleSeiten()
    ist(W.blizzardOffen, nil, "Blizzards Einstellungen werden nie geoeffnet")
    W.sauber("Fenster im Kampf")
    pruefe(#W.frames > vorher, "gebaut")
end

function T.fenster_lage()
    starte(); ns:ShowWindow()
    local f = EmberstoneMainFrame
    f:ClearAllPoints(); f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", 100, 900)
    W.skript(f, "OnDragStop")
    local p = EmberstoneCommon.windowPos
    pruefe(p and p.x == 100 and p.y == 900, "Lage nach dem Verschieben gespeichert")
    W.sauber("Verschieben")
end
function T.fenster_lage_laden()
    EmberstoneCommon = { windowPos = { x = 300, y = 800 } }; starte(); ns:ShowWindow()
    ist(EmberstoneMainFrame:GetLeft(), 300, "Lage kommt nach dem Neuladen wieder"); ist(EmberstoneMainFrame:GetTop(), 800, "auch die Hoehe")
    W.sauber("Lage laden")
end
function T.fenster_lage_kaputt()
    EmberstoneCommon = { windowPos = { x = "links" } }; starte(); ns:ShowWindow()
    ist(EmberstoneMainFrame:GetLeft(), 480, "kaputte Lage: Fenster in der Mitte")
    W.sauber("Lage kaputt")
end

-- Zu heisst zu: nichts laeuft, nichts wird gerechnet
function T.fenster_ruhe()
    beispiel(); starte()
    alleSeiten()
    pruefe(laeuftEtwas(), "Vorschau der Farben bewegt sich, solange man sie sieht")
    ns:ShowWindow("vendor"); ist(laeuftEtwas(), false, "auf einer anderen Seite nicht mehr")
    ns:ShowWindow("sparkle"); EmberstoneMainFrame:Hide()
    ist(laeuftEtwas(), false, "Fenster zu: kein OnUpdate")
    local n, echt = 0, ns.FeatureStates
    ns.FeatureStates = function(...) n = n + 1; return echt(...) end
    local gelesen, get = 0, ns.GetSetting
    EmberstoneMainFrame:Hide(); ns:ShowWindow("overview"); EmberstoneMainFrame:Hide(); n = 0
    ns.GetSetting = function(...) gelesen = gelesen + 1; return get(...) end
    ns:RefreshWindow()
    ist(gelesen + n, 0, "Fenster zu: Auffrischen tut nichts")
    for _, f in ipairs(A.objekte) do
        local w = f
        while w do if w == EmberstoneMainFrame then pruefe(next(f._events) == nil, "Fenster hoert auf keine Ereignisse"); break end w = w._eltern end
        if next(f._events) and w then break end
    end
    W.sauber("Ruhe")
end

-- Ansehen veraendert nichts, auch keine Werte ausserhalb der Regler
function T.fenster_aendert_nichts()
    beispiel({ levelDelay = 0.3, bossDelay = 9, achievementDelay = 2.2, duplicateThreshold = 5, screenshotQuality = 3.7,
        guildDingPollInterval = 17, tokenConfirmLimit = 33, minimapHide = true, sparkleStyle = "violet",
        guildDingAutoGZGuildText = "Bravo %s, Stufe %d!", guildDingAutoGZGuildPool = { "Hurra %s %d" }, afkTextPool = { "Bin Tee kochen." } })
    starte()
    local vorher, vorherIch = stand(EmberstoneCommon), stand(EmberstoneCharacter)
    alleSeiten(); alleSeiten(); ns:RefreshWindow()
    EmberstoneMainFrame:Hide(); ns:ShowWindow()
    ist(stand(EmberstoneCommon), vorher, "alle Seiten ansehen laesst alles, wie es war")
    ist(stand(EmberstoneCharacter), vorherIch, "auch beim Charakter")
    ist(element("bossDelay").wert:GetText(), "9,0 s", "ein Wert ausserhalb des Reglers wird ehrlich angezeigt")
    W.sauber("Ansehen")
end

-- Jede Einstellung hat ihren Platz und wirkt
function T.fenster_alle_einstellungen()
    starte()
    -- keine Einstellungen, sondern Gemerktes; die Farbe hat eigene Kacheln (unten)
    local ohne = { lastScreenshotTime = true, minimapAngle = true, sparkleStyle = true }
    local n = 0
    local function einzeln(key, standard)
        local e = element(key)
        if not pruefe(e, "Bedienelement fuer " .. key) then return end
        n = n + 1
        if type(standard) == "boolean" then
            e:Click(); ist(EmberstoneCommon[key], not standard, key .. " umgeschaltet")
            e:Click(); ist(EmberstoneCommon[key], standard, key .. " zurueck")
        else
            e.mehr:Click(); pruefe(EmberstoneCommon[key] > standard, key .. " erhoeht")
            e.weniger:Click(); ist(EmberstoneCommon[key], standard, key .. " zurueck")
            local unten, oben = e.slider._von, e.slider._bis
            e.slider:SetValue(-99); ist(EmberstoneCommon[key], unten, key .. " ganz unten")
            e.weniger:Click(); ist(EmberstoneCommon[key], unten, key .. " nicht tiefer")
            e.slider:SetValue(999); e.mehr:Click(); ist(EmberstoneCommon[key], oben, key .. " ganz oben")
            EmberstoneCommon[key] = standard
        end
    end
    for key, standard in pairs(ns.Defaults) do if not ohne[key] then einzeln(key, standard) end end
    einzeln("afkTextEnabled", false)
    ist(n, 48, "Anzahl der Einstellungen")
    -- Grenzen wie in 1.18
    for key, g in pairs({ levelDelay = "1-5-0.5", duplicateThreshold = "0-2-0.25", screenshotQuality = "0-10-1",
        guildDingPollInterval = "5-60-5", tokenConfirmLimit = "1-100-1" }) do
        local s = element(key).slider
        ist(s._von .. "-" .. s._bis .. "-" .. s._schritt, g, "Bereich von " .. key)
    end
    -- Wirkung ueber den gespeicherten Wert hinaus
    element("minimapHide"):Click(); ist(EmberstoneMinimapButton:IsShown(), false, "Minimap-Symbol verschwindet sofort")
    befehl("minimap on"); ns:ShowWindow("general"); ist(element("minimapHide").an, true, "Befehl und Schalter passen zusammen")
    element("guildDingEnabled"):Click(); W.abfragen = 0; W.vor(120); ist(W.abfragen, 0, "Gilde aus: keine Abfrage mehr")
    element("guildDingEnabled"):Click(); W.abfragen = 0; W.vor(60); pruefe(W.abfragen > 0, "Gilde an: Abfrage laeuft wieder")
    W.sauber("Einstellungen")
end

local function alleKnoepfe(text, fn)
    for _, f in ipairs(W.frames) do if f._art == "Button" and f.label and f.label:GetText() == text and f:IsVisible() then fn(f) end end
end
function T.fenster_knoepfe()
    starte()
    local L = ns.L
    ns:ShowWindow("guild")
    local arten = {}
    alleKnoepfe(L["GZ_EDITOR_EDIT_BUTTON"], function(k) k:Click(); arten[EmberstoneGZTextEditor.kind] = true end)
    pruefe(arten.guild and arten.whisper, "Text bearbeiten fuer Gildenchat und Fluestern")
    local titel = {}
    alleKnoepfe(L["GZ_EDITOR_POOL_BUTTON"], function(k) k:Click(); titel[EmberstoneGZPoolEditor.title:GetText()] = true end)
    pruefe(titel[L["GZPOOL_EDITOR_TITLE_GUILD"]] and titel[L["GZPOOL_EDITOR_TITLE_WHISPER"]], "Varianten fuer beide")
    W.chat = {}; alleKnoepfe(L["UI_GUILD_TEST"], function(k) k:Click() end)
    pruefe(W.chatHat("Testnachricht"), "Test-Meldung")
    ns:ShowWindow("afk")
    alleKnoepfe(L["OPT_AFK_EDIT_BUTTON"], function(k) k:Click() end)
    ist(EmberstoneGZPoolEditor.title:GetText(), L["AFK_EDITOR_TITLE"], "Sprueche bearbeiten")
    W.chat = {}; alleKnoepfe(L["OPT_AFK_TEST_BUTTON"], function(k) k:Click() end); pruefe(W.chatHat("Beispiel"), "Beispiel zeigen")
    -- Farben
    ns:ShowWindow("sparkle")
    local n = 0
    for _, f in ipairs(W.frames) do
        if f.stil and f:IsVisible() then
            f:Click(); n = n + 1
            ist(EmberstoneCommon.sparkleStyle, f.stil, "Farbe " .. f.stil); ist(f._rand[2], 0.416, "Farbe ist markiert")
        end
    end
    ist(n, 5, "fuenf Farben")
    befehl("sparkle style gold")
    for _, f in ipairs(W.frames) do if f.stil == "gold" then ist(f._rand[2], 0.416, "Befehl aendert die Markierung im offenen Fenster") end end
    W.sauber("Knoepfe")
end

function T.fenster_uebersicht()
    beispiel(); starte(); ns:ShowWindow()
    local text = {}
    local function lies()
        text = {}
        for _, f in ipairs(A.objekte) do if f._art == "FontString" and f:IsVisible() then text[f._text] = (text[f._text] or 0) + 1 end end
    end
    lies()
    pruefe(text["47"] and text["312"], "beide Zaehler")
    pruefe(text["5"], "fuenf Aufstiege in sieben Tagen")
    pruefe(text["6 im Protokoll"], "kaputte Eintraege zaehlen nicht")
    ist(text["Merle Sommer"], 2, "die letzten fuenf, ohne den aeltesten"); ist(text["Ida Falk"], 1, "aelterer Eintrag fehlt")
    pruefe(text["2 Namen werden ignoriert. Mehr davon: /emberstone log"], "Ignorierliste")
    pruefe(text["3 von 10 Ereignissen an"], "Screenshot-Ereignisse")
    pruefe(text["Bildschirm und Chat"] and text["im Gildenchat"] and text["7 Sprüche"], "Stand der anderen Bereiche")
    W.feuer("PLAYER_LEVEL_UP", 2); W.vor(10); lies()
    pruefe(text["48"] and text["313"], "neuer Screenshot steht sofort da")
    befehl("log clear"); lies()
    pruefe(text[ns.L["UI_OV_NONE"]], "leeres Protokoll wird erklaert")
    roster = { { "Ylva Test", 7, "Player-1-0077" } }
    W.feuer("GUILD_ROSTER_UPDATE"); roster[1][2] = 8; W.feuer("GUILD_ROSTER_UPDATE"); lies()
    pruefe(text["Ylva Test"] and text["1 im Protokoll"], "neuer Aufstieg erscheint sofort")
    -- Zeiten: feste Uhr, Donnerstag, 25.06.2026, 00:30
    local jetzt = os.time({ year = 2026, month = 6, day = 25, hour = 0, min = 30 })
    ist(ns:FriendlyTime(jetzt - 600, jetzt), "Heute 00:20", "heute"); ist(ns:FriendlyTime(jetzt - 3600, jetzt), "Gestern 23:30", "gestern")
    ist(ns:FriendlyTime(jetzt - 2 * TAG, jetzt), "Di 23.06. 00:30", "diese Woche"); ist(ns:FriendlyTime(jetzt - 400 * TAG, jetzt), "21.05.2025", "lange her")
    ist(ns:FriendlyTime(0, jetzt), "noch keiner", "noch keiner"); ist(ns:FriendlyTime(nil, jetzt), "noch keiner", "fehlt")
    -- Volles Protokoll, das keine Woche zurueckreicht
    local log = EmberstoneCommon.guildDingLog
    for i = #log + 1, 500 do log[i] = { name = "Ylva Test", level = 9, time = time() } end
    ns:RefreshWindow(); lies(); pruefe(text["> 500"], "volles Protokoll: mehr als 500")
    W.sauber("Uebersicht")
end

-- Texte passen, nichts ueberlappt, auf Deutsch und Englisch
local function passt(sprache)
    W.locale = sprache
    anordnung(); beispiel()
    if sprache == "enUS" then EmberstoneCommon.guildDingAutoGZWhisper = true end
    starte()
    local malen = os.getenv("BILDER")
    local function gucke(was, wurzel, rollen, zusatz)
        local f = A.Fehler(wurzel)
        ist(#f, 0, was .. ": " .. table.concat(f, " | "))
        if rollen then
            local roll = select(2, ns._window())[was].roll
            ist(roll.leiste:IsShown(), false, was .. " passt ohne Rollen")
        end
        if malen then A.Zeichne(wurzel, malen .. "/" .. sprache .. "-" .. was .. (zusatz or "") .. ".txt") end
    end
    alleSeiten(function(key) gucke(key, EmberstoneMainFrame, true) end)
    EmberstoneMainFrame.klappe:Click(); gucke("eingeklappt", EmberstoneMainFrame)
    for _, art in ipairs({ "guild", "whisper" }) do
        ns:ShowGZMessageDialog(art); gucke("text-" .. art, EmberstoneGZTextEditor); EmberstoneGZTextEditor:Hide()
        ns:ShowGZPoolEditor(art); gucke("varianten-" .. art, EmberstoneGZPoolEditor)
    end
    ns:ShowAfkEditor(); gucke("sprueche", EmberstoneGZPoolEditor); EmberstoneGZPoolEditor:Hide()
    ns.OptionsPanel:SetSize(600, 400); ns.OptionsPanel:Show(); gucke("blizzard", ns.OptionsPanel)
    ns:TestGuildDing(); ns:ShowToast(ns.L["TOAST_DING"], "Maximiliane Brandenburger-Hohenfels hat Level 60 erreicht!")
    local halter = ns._toasts(); W.vor(1); W.skript(halter, "OnUpdate", 0.1)
    local _, m = ns._toasts()
    gucke("meldung", m[1]); gucke("meldung-lang", m[2])
    -- Glitzern mit einem anderen Glitzer-Addon, dann wird die Seite laenger
    ns.GetSparkleConflict = function() return "SparkleTestAddon" end
    ns:ShowWindow("sparkle"); gucke("sparkle", EmberstoneMainFrame, false, "-fremd")
    ist(element("sparkleHerbs"):IsEnabled(), false, "anderes Addon: Schalter gesperrt")
    ns.GetSparkleConflict = function() end
    ns:ShowWindow("sparkle"); ist(element("sparkleHerbs"):IsEnabled(), true, "ohne anderes Addon wieder frei")
    -- Leere Uebersicht wie nach der Installation
    wipe(EmberstoneCommon.guildDingLog); EmberstoneCommon.lastScreenshotTime = 0; ns:ShowWindow("overview"); gucke("overview", EmberstoneMainFrame, true, "-leer")
    W.sauber("Anordnung " .. sprache)
end
function T.fenster_passt_de() passt("deDE") end
function T.fenster_passt_en() passt("enUS") end

function T.fenster_kleiner_bildschirm()
    anordnung()
    UIParent:SetSize(1024, 480); A.breite, A.hoehe = 1024, 480; starte()
    local faktor
    ns:ShowWindow(); EmberstoneMainFrame.SetScale = function(_, f) faktor = f end; ns:ShowWindow()
    pruefe(faktor and faktor < 1 and faktor * 540 < 480, "Fenster wird auf kleinen Bildschirmen verkleinert")
    W.sauber("Kleiner Bildschirm")
end

-- Meldung beim Levelaufstieg
function T.meldung()
    W.kampf = true; starte()
    ist(ns._toasts(), nil, "vor der ersten Meldung nichts gebaut")
    steige("Anna Schmidt-Weber", "Player-1-0010")
    local halter, m, schlange = ns._toasts()
    ist(#meldungen, 0, "Blizzards Schlachtzugswarnung wird nicht mehr benutzt")
    ist(m[1].kopf:GetText(), "Levelaufstieg in der Gilde", "Ueberschrift")
    pruefe(m[1].text:GetText():find("^Anna Schmidt%-Weber hat Level |cff%x+11|r erreicht!$"), "Name und Level")
    pruefe(W.chatHat("Anna Schmidt-Weber"), "die Chatzeile gibt es weiter")
    W.skript(halter, "OnUpdate", 0.1); ist(halter:IsShown(), false, "danach verschwindet sie"); ist(laeuftEtwas(), false, "und nichts laeuft mehr")
    -- Viele auf einmal: drei gleichzeitig, der Rest wartet, nichts geht verloren
    for i = 1, 40 do ns:ShowToast("K", "N" .. i) end
    ist(#schlange, 20, "Schlange ist begrenzt")
    local gesehen, n = {}, 0
    for _ = 1, 900 do
        W.vor(0.1); W.skript(halter, "OnUpdate", 0.1)
        for _, x in ipairs(m) do if x:IsShown() and not gesehen[x.text:GetText()] then gesehen[x.text:GetText()] = true; n = n + 1 end end
    end
    ist(n, 23, "alle wartenden kommen dran"); ist(halter:IsShown(), false, "am Ende ist alles zu")
    EmberstoneCommon.guildDingScreen = false; roster[1][2] = 12; W.feuer("GUILD_ROSTER_UPDATE"); ist(halter:IsShown(), false, "Bildschirm-Meldung aus: keine")
    EmberstoneCommon.guildDingScreen = true; befehl("test"); ist(m[1].kopf:GetText(), "Testmeldung", "Test ist als Test erkennbar")
    W.sauber("Meldung im Kampf")
end

-- Listenfenster
function T.varianten()
    starte()
    EmberstoneCommon.guildDingAutoGZGuildPool = { "Hurra %s %d", "Bravo %s %d" }
    ns:ShowGZPoolEditor("guild")
    local f = EmberstoneGZPoolEditor
    ist(f.editBox:GetText(), "Hurra %s %d\nBravo %s %d", "Liste steht drin")
    f.editBox:SetText("Hurra %s %d\nohne alles"); f.saveButton:Click()
    ist(f:IsShown(), true, "ungueltige Zeile: Fenster bleibt offen"); ist(#ns:GetGZPool("guild"), 2, "und nichts wird gespeichert")
    f.editBox:SetText("  Hurra %s %d \n\nNeu %s %d\nDrei %s %d"); f.saveButton:Click()
    ist(f:IsShown(), false, "gespeichert und zu"); ist(#ns:GetGZPool("guild"), 3, "drei Zeilen"); ist(ns:GetGZPool("guild")[1], "Hurra %s %d", "ohne Leerzeichen am Rand")
    ns:ShowGZPoolEditor("guild"); f.editBox:SetText("weg"); f.cancelButton:Click(); ist(#ns:GetGZPool("guild"), 3, "Abbrechen speichert nicht")
    -- Lange Liste: die Schreibmarke bleibt im Bild
    ns:ShowAfkEditor(); f.editBox:SetText(("Spruch\n"):rep(80))
    local roll = f.editBox._rollt
    W.skript(f.editBox, "OnCursorChanged", 0, -1000, 1, 14)
    pruefe(roll._lage > 700 and roll._lage <= 1000, "rollt zur Schreibmarke")
    W.skript(f.editBox, "OnCursorChanged", 0, 0, 1, 14); ist(roll._lage, 0, "und zurueck nach oben")
    W.sauber("Varianten")
end

-- Emberstone legt nur eigene globale Namen an: So kann es sich mit Grindkeep
-- nicht in die Quere kommen. Der Grindhub-Stil ist absichtlich gemeinsam.
function T.globale_namen()
    anordnung()
    local vorher = {}
    for k in pairs(_G) do vorher[k] = true end
    starte(); alleSeiten(); ns:TestGuildDing(); ns:ShowGZMessageDialog("guild"); ns:ShowAfkEditor()
    local fremd = {}
    for k in pairs(_G) do
        k = tostring(k)
        if not vorher[k] and not k:find("^Emberstone") and not k:find("^SLASH_EMBERSTONE") and not k:find("^GrindhubStil") and not k:find("^SLASH_GRINDHUBSTIL") and not k:find("^SLASH_GHSKIN") then fremd[#fremd + 1] = k end
    end
    ist(table.concat(fremd, ", "), "", "keine fremden globalen Namen")
    -- /ghskin laesst Emberstone in Ruhe
    local farbe = stand(EmberstoneGZPoolEditor._flaeche) .. stand(EmberstoneMainFrame._flaeche)
    SlashCmdList.GRINDHUBSTIL("frostglas"); W.vor(5)
    ist(GrindhubStilWahl.style, "frostglas", "/ghskin merkt sich die Wahl fuer die anderen Addons")
    ist(stand(EmberstoneGZPoolEditor._flaeche) .. stand(EmberstoneMainFrame._flaeche), farbe, "/ghskin faerbt Emberstone nicht um")
    W.sauber("Globale Namen")
end

-- Jeder benutzte Text ist in beiden Sprachen da
function T.texte()
    starte()
    local benutzt, fehlt = {}, {}
    local echt = getmetatable(ns.L).__index
    getmetatable(ns.L).__index = function(t, k) local v = echt(t, k); if v == k then fehlt[k] = true end return v end
    anordnung(); alleSeiten()
    for datei in io.lines(W.ordner .. "/Emberstone.toc") do
        datei = datei:match("^(src/%S+%.lua)")
        if datei and not datei:find("Locale") then
            local h = io.open(W.ordner .. "/" .. datei); local q = h:read("*a"); h:close()
            for k in q:gmatch('L%["([A-Z0-9_]+)"%]') do benutzt[k] = true end
            for k in q:gmatch('"([A-Z][A-Z0-9_]*[A-Z0-9])"') do
                if k:find("^UI_%w") or k:find("^TOAST_") or k:find("^GZ%w+_") then benutzt[k] = true end
            end
        end
    end
    for k in pairs(benutzt) do local _ = ns.L[k] end
    local liste = {}
    for k in pairs(fehlt) do liste[#liste + 1] = k end
    ist(table.concat(liste, ", "), "", "fehlende Texte")
    local h = io.open(W.ordner .. "/src/Locale.lua"); local q = h:read("*a"); h:close()
    ist(select(2, q:gsub("enUS = \"", "")), select(2, q:gsub("deDE = \"", "")), "gleich viele Texte in beiden Sprachen")
end

if not T[teil] then
    local namen = {}
    for k in pairs(T) do namen[#namen + 1] = k end
    table.sort(namen); io.write(table.concat(namen, "\n"), "\n")
    os.exit(0)
end
T[teil]()
W.ende(teil)
