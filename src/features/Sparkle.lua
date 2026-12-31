-- features/Sparkle.lua
--
-- Glitzern fuer Beute, Kraeuter, Erzadern und Questobjekte (seit v1.13).
-- Komplett selbst geschrieben, nur auf Basis der Blizzard-API und der
-- Konsolenvariablen (CVars) des Spiels.
--
-- Teil 1 - Quest-Gegenstaende/Beute glitzern (ab Werk AN):
--   Der Client zeigt den Beute-Glitzereffekt auch dann, wenn die Umriss-
--   Darstellung ausgeschaltet ist und "outlineModeShowLootEffectWhenDisabled"
--   gesetzt ist. Emberstone setzt dafuer die Werte aus LOOT_CVARS - beim
--   Login, nach jeder Grafikaenderung (z.B. Voreinstellung) und nach einem
--   Neustart der Grafik. Im Kampf wird nichts geaendert, sondern nach dem
--   Kampf nachgeholt.
--
-- Teil 2 - Kraeuter, Erzadern, Questobjekte (ab Werk AUS):
--   Ueber Blizzards Soft Targeting ("softinteract") waehlt der Client beim
--   Naeherkommen ein Objekt in der Naehe aus und gibt ihm eine Namensplakette.
--   Daran haengt Emberstone eine eigene Glitzer-Grafik: schwach, solange das
--   Objekt noch nicht benutzt werden kann (meist: ausser Reichweite), hell in
--   Reichweite, grau, wenn dem Charakter der Beruf fehlt. Im Kampf aus.
--   Einschraenkung: Soft Targeting waehlt immer nur EIN Objekt gleichzeitig.
--   Kuerschnern (ab Werk AUS): haeutbare Leichen. Auf Forever geprueft: Die
--   Leiche ist "softinteract" (Creature-GUID, tot, Cursor
--   "Crosshair_Skin_64"), bekommt aber KEINE Namensplakette - ihre Lage auf
--   dem Bildschirm ist fuer Addons nicht abfragbar. Deshalb erscheint hier
--   ein Krallen-Leuchten an fester Stelle neben dem eigenen Charakter
--   (SkinHint weiter unten), nicht an der Leiche.
--   Aussehen (v1.13, Variante B): ein grosses, weich pulsierendes Leuchten
--   (additiv) an der Unterkante der Plakette, fuenf Farben zur Auswahl
--   (Standard: Gold), Blizzards schwebendes Symbol ausgeblendet.
--   Legt der Client ohne Symbol keine Plakette an, faellt Emberstone von
--   selbst auf Variante C zurueck (Symbol bleibt, Funken darunter).
--
-- Fuer beide Teile gilt: Jede CVar wird nur angefasst, wenn der Client sie
-- kennt. Der Wert des Spielers wird vorher gespeichert und beim Ausschalten
-- wiederhergestellt (Teil 2: sobald alle drei Schalter aus sind).
--
-- v1.14 (Ideen aus NodeSight Sparkles, Code komplett selbst geschrieben):
--   * Seltene Vorkommen (Schwarzer Lotus, Silber, Gold, Echtsilber,
--     Dunkeleisen, reiches Thorium) bekommen zusaetzlich einen goldenen Schein.
--   * Grau auch, wenn die Berufsstufe fuer dieses Kraut/Erz noch zu niedrig
--     ist (eigene Tabelle NODES mit den Mindeststufen, Erkennung am Namen).
--   * Kurzer Lichtblitz, sobald ein Objekt in Reichweite kommt (schwach ->
--     hell), auf Wunsch mit leisem Ton.
--   * Truhen als eigene Art (Erkennung am Namen, eigener Schalter).
--   * Waehrend man sammelt (Zauber/Kanal laeuft), blendet das Leuchten aus.
--
-- Vertraeglichkeit: Ist eines der Addons aus CONFLICT_ADDONS geladen, schaltet
-- Emberstone hier nichts ein und fasst keine CVar an, damit sich die Addons
-- nicht gegenseitig die Einstellungen verstellen.
local ADDON_NAME, Addon = ...
local L = Addon.L

local CONFLICT_ADDONS = { "ForeverLootSparkles", "Lueur", "NodeSightSparkles", "NodeSight" }

local LOOT_CVARS = {
    { name = "outlineModeShowLootEffectWhenDisabled", value = "1" },
    { name = "graphicsOutlineMode", value = "0" },
    { name = "OutlineEngineMode", value = "0" },
    { name = "raidGraphicsOutlineMode", value = "0" },
    { name = "RAIDOutlineEngineMode", value = "0" },
}

local SOFT_CVARS = {
    { name = "softTargetInteract", value = "3" },       -- Enum.SoftTargetEnableFlags.Any
    { name = "SoftTargetIconGameObject", value = "1" }, -- Plakette auch fuer Objekte
    { name = "SoftTargetIconInteract", value = "1" },
    -- v1.15: Objekte auch seitlich und etwas weiter weg auswaehlen, damit das
    -- Glitzern nicht nur erscheint, wenn man direkt auf das Kraut schaut.
    -- Arc: 0 = 45 Grad, 1 = 90 Grad, 2 = 180 Grad (alles vor dem Charakter).
    { name = "SoftTargetInteractArc", value = "2" },
    { name = "SoftTargetInteractRange", value = "15" },
    -- Variante B: Blizzards schwebendes Symbol ausblenden (Blizzard_NamePlates.lua
    -- zeigt es nur bei einer Groesse > 0). Ob die Plakette dann bleibt, an der
    -- unser Glitzern haengt, ist nicht dokumentiert - siehe Rueckfall C unten.
    { name = "SoftTargetNameplateSize", value = "0", modeB = true },
}

-- Loest eine Neuanwendung aus, wenn der Spieler die Grafik-Voreinstellung
-- aendert (diese setzt die Umriss-Werte mit).
local PRESET_CVARS = { graphicsquality = true, raidgraphicsquality = true }

local SKILL_HERBALISM, SKILL_MINING, SKILL_SKINNING = 182, 186, 393

local GROUPS = {
    loot = {
        cvars = LOOT_CVARS,
        wanted = function() return Addon:GetSetting("sparkleQuestLoot") and true or false end,
    },
    soft = {
        cvars = SOFT_CVARS,
        wanted = function()
            return (Addon:GetSetting("sparkleHerbs") or Addon:GetSetting("sparkleOre")
                or Addon:GetSetting("sparkleQuestObjects") or Addon:GetSetting("sparkleSkinning")
                or Addon:GetSetting("sparkleChests")) and true or false
        end,
    },
}

-- Name (klein geschrieben) -> Gruppe und Sollwert, fuer CVAR_UPDATE
local MANAGED = {}
for key, group in pairs(GROUPS) do
    for _, cv in ipairs(group.cvars) do
        MANAGED[cv.name:lower()] = { group = key, name = cv.name, value = cv.value, modeB = cv.modeB }
    end
end

-- ------------------------------------------------------------
-- CVar-Helfer
-- ------------------------------------------------------------
local function CVarGet(name)
    local get = (C_CVar and C_CVar.GetCVar) or GetCVar
    if not get then return nil end
    local ok, value = pcall(get, name)
    if ok and value ~= nil then return tostring(value) end
    return nil
end

local function CVarSet(name, value)
    local set = (C_CVar and C_CVar.SetCVar) or SetCVar
    if not set then return false end
    local ok, result = pcall(set, name, value)
    return ok and result ~= false
end

local function InCombat()
    return InCombatLockdown and InCombatLockdown() and true or false
end

local function SavedRoot()
    EmberstoneCommon.sparkleSaved = EmberstoneCommon.sparkleSaved or {}
    return EmberstoneCommon.sparkleSaved
end

-- ------------------------------------------------------------
-- Vertraeglichkeit
-- ------------------------------------------------------------
function Addon:GetSparkleConflict()
    local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    if not isLoaded then return nil end
    for _, name in ipairs(CONFLICT_ADDONS) do
        local ok, loaded = pcall(isLoaded, name)
        if ok and loaded then return name end
    end
    return nil
end

-- ------------------------------------------------------------
-- Anwenden / Wiederherstellen
-- ------------------------------------------------------------
-- Rueckfall C: Blizzards Symbol bleibt sichtbar, weil das Spiel ohne Symbol
-- keine Plakette fuer das Objekt anlegt. Gilt nur fuer diese Sitzung: beim
-- naechsten Login und nach RETRY_AFTER Sekunden wird B erneut versucht.
-- (Bis zur Testfassung vom 12.10.2026 wurde der Rueckfall dauerhaft
-- gespeichert und schon durch ein einziges Objekt ohne Plakette ausgeloest -
-- z.B. Deko-Objekte, die nie ein Symbol bekommen, oder ein Objekt ausserhalb
-- des Bildes. Siehe Rueckfall-Waechter weiter unten.)
local fallback = {
    active = false,      -- C aktiv
    confirmedB = false,  -- unter B wurde in dieser Sitzung schon eine Plakette gefunden
    failures = {},       -- GUIDs, die unter B ohne Plakette blieben
    failCount = 0,
    notified = false,    -- Chat-Hinweis nur einmal pro Sitzung
    retryAt = nil,
    quietUntil = 0,      -- nach Login/Ladebildschirm nicht werten
}

local function IsFallbackC()
    return fallback.active
end

local applying = false   -- eigene SetCVar-Aufrufe nicht als Spieleraenderung werten
local pending = false    -- im Kampf verschoben
local refreshQueued = false

local function ApplyGroup(key)
    local group = GROUPS[key]
    local root = SavedRoot()
    if group.wanted() then
        local saved = root[key] or {}
        for _, cv in ipairs(group.cvars) do
            local current = (not (cv.modeB and IsFallbackC())) and CVarGet(cv.name) or nil
            if current ~= nil then -- unbekannte CVar oder Rueckfall C: ueberspringen
                if saved[cv.name] == nil then saved[cv.name] = current end
                if current ~= cv.value then CVarSet(cv.name, cv.value) end
            end
        end
        root[key] = saved
    elseif root[key] then
        for name, old in pairs(root[key]) do
            local current = CVarGet(name)
            if current ~= nil and current ~= old then CVarSet(name, old) end
        end
        root[key] = nil
    end
end

local UpdateGlitter -- Vorwaertsdeklaration (Teil 2)
local NoteBWorks   -- Vorwaertsdeklaration (Rueckfall-Waechter)
local UpdateSkinHint -- Vorwaertsdeklaration (Kuerschnern)

-- Rueckgabe: "conflict", "combat" (nachgeholt) oder "ok"
function Addon:RefreshSparkle()
    if self:GetSparkleConflict() then
        pending = false
        if UpdateGlitter then UpdateGlitter() end
        return "conflict"
    end
    if InCombat() then
        pending = true
        if UpdateGlitter then UpdateGlitter() end
        return "combat"
    end
    pending = false
    applying = true
    ApplyGroup("loot")
    ApplyGroup("soft")
    applying = false
    if UpdateGlitter then UpdateGlitter() end
    return "ok"
end

local function QueueRefresh()
    if refreshQueued then return end
    refreshQueued = true
    local function run() refreshQueued = false; Addon:RefreshSparkle() end
    if C_Timer and C_Timer.After then C_Timer.After(0.5, run) else run() end
end

-- Aus den Optionen: Einstellung setzen, sofort anwenden, im Kampf Hinweis
function Addon:SetSparkleOption(key, value)
    self:SetSetting(key, value and true or false)
    local result = self:RefreshSparkle()
    if UpdateSkinHint then UpdateSkinHint() end
    if result == "combat" then
        print(L["SPARKLE_AFTER_COMBAT"])
    end
end

-- ------------------------------------------------------------
-- Teil 2: Erkennen, was gerade per Soft Targeting ausgewaehlt ist
-- ------------------------------------------------------------
-- WICHTIG (Live-Fund auf Forever, v1.13): Fuer Spielobjekte wie Kraeuter
-- liefert UnitExists("softinteract") false, obwohl das Spiel das Objekt
-- ausgewaehlt hat und sein Symbol zeigt. Blizzards eigener Code
-- (Blizzard_NamePlates.lua) fragt deshalb nie UnitExists, sondern geht ueber
-- die Namensplakette: Er vergleicht deren Einheit ("nameplateN") per
-- UnitIsUnit mit "softinteract" und holt das Symbol mit SetUnitCursorTexture
-- fuer genau diese Plaketten-Einheit. Emberstone macht es jetzt genauso.
local UNIT = "softinteract"
local probe -- unsichtbare Textur, in die der Client das Cursor-Symbol legt
local plateTokens = {} -- aktuell sichtbare Namensplaketten ("nameplateN")

local function PlateUnit(plate)
    if not plate then return nil end
    if plate.GetUnit then
        local ok, unit = pcall(plate.GetUnit, plate)
        if ok and type(unit) == "string" then return unit end
    end
    return plate.unitToken or plate.namePlateUnitToken
end

local function IsSoftTarget(unit)
    if not (UnitIsUnit and unit) then return false end
    local ok, same = pcall(UnitIsUnit, unit, UNIT)
    -- In Instanzen ist die Antwort ein geheimer Wert, schon "same == true"
    -- waere dann ein Lua-Fehler, und zwar bei jeder Namensplakette.
    return ok and not Addon:IsSecret(same) and same == true
end

-- Sucht die Plaketten-Einheit des Soft-Target-Objekts. Rueckgabe: unit oder nil
local function FindSoftUnit()
    for token in pairs(plateTokens) do
        if IsSoftTarget(token) then return token end
    end
    -- Plaketten, die schon vor dem Laden da waren (z.B. nach /reload)
    if C_NamePlate and C_NamePlate.GetNamePlates then
        local ok, plates = pcall(C_NamePlate.GetNamePlates)
        if ok and type(plates) == "table" then
            for _, plate in ipairs(plates) do
                local token = PlateUnit(plate)
                if IsSoftTarget(token) then
                    plateTokens[token] = true
                    return token
                end
            end
        end
    end
    return nil
end

-- Ist die Einheit ein Spielobjekt (kein NPC/Spieler)? true/false/nil (unbekannt)
local function IsGameObjectUnit(unit)
    if UnitGUID then
        local ok, guid = pcall(UnitGUID, unit)
        if ok and type(guid) == "string" and not (issecretvalue and issecretvalue(guid)) then
            return guid:find("^GameObject") ~= nil
        end
    end
    if UnitIsGameObject then
        local ok, isObject = pcall(UnitIsGameObject, unit)
        if ok and type(isObject) == "boolean" then return isObject end
    end
    return nil
end

-- Welches Cursor-Symbol zeigt der Client fuer das Objekt? (Pfad oder ID)
local function CursorValue(unit)
    if not SetUnitCursorTexture or not UIParent then return nil end
    if not probe then
        probe = UIParent:CreateTexture(nil, "BACKGROUND")
        probe:SetSize(1, 1)
        probe:SetAlpha(0)
    end
    local ok, has = pcall(SetUnitCursorTexture, probe, unit)
    if not ok or not has then return nil end
    if probe.GetTextureFilePath then
        local okPath, path = pcall(probe.GetTextureFilePath, probe)
        if okPath and path ~= nil then return path end
    end
    local okTex, tex = pcall(probe.GetTexture, probe)
    return okTex and tex or nil
end

local function HasProfession(skillLine)
    if not (GetProfessions and GetProfessionInfo) then return true end -- unbekannt: nicht grau
    local ok, p1, p2 = pcall(GetProfessions)
    if not ok then return true end
    for _, index in pairs({ p1, p2 }) do
        local okInfo, _, _, _, _, _, _, line = pcall(GetProfessionInfo, index)
        if okInfo and line == skillLine then return true end
    end
    return false
end

-- Aktuelle Stufe in einem Hauptberuf (nil = Beruf fehlt oder unbekannt)
local function ProfessionRank(skillLine)
    if not (GetProfessions and GetProfessionInfo) then return nil end
    local ok, p1, p2 = pcall(GetProfessions)
    if not ok then return nil end
    for _, index in pairs({ p1, p2 }) do
        local okInfo, _, _, rank, _, _, _, line = pcall(GetProfessionInfo, index)
        if okInfo and line == skillLine and type(rank) == "number" then return rank end
    end
    return nil
end

-- v1.14: Kraeuter und Erze mit Mindeststufe (Classic-Werte) und "selten".
-- Erkannt wird am Objektnamen (klein geschrieben, Teilwort), deutsch und
-- englisch. Reihenfolge zaehlt: Laengere/genauere Namen zuerst
-- (Dunkeleisenablagerung vor Eisenablagerung, reiche vor kleiner Thoriumader).
-- Unbekannte Namen: keine Stufenpruefung, kein seltener Schein.
local NODES = {
    -- Erze
    { "dunkeleisenablagerung", "dark iron deposit", 230, true, "ore" },
    { "reiche thoriumader", "rich thorium vein", 275, true, "ore" },
    { "kleine thoriumader", "small thorium vein", 245, false, "ore" },
    { "echtsilberablagerung", "truesilver deposit", 230, true, "ore" },
    { "mithrilablagerung", "mithril deposit", 175, false, "ore" },
    { "goldader", "gold vein", 155, true, "ore" },
    { "eisenablagerung", "iron deposit", 125, false, "ore" },
    { "silberader", "silver vein", 75, true, "ore" },
    { "zinnader", "tin vein", 65, false, "ore" },
    { "kupferader", "copper vein", 1, false, "ore" },
    -- Kraeuter
    { "schwarzer lotus", "black lotus", 300, true, "herb" },
    { "eiskappe", "icecap", 290, false, "herb" },
    { "pestblüte", "plaguebloom", 285, false, "herb" },
    { "bergsilbersalbei", "mountain silversage", 280, false, "herb" },
    { "traumblatt", "dreamfoil", 270, false, "herb" },
    { "goldener sansam", "golden sansam", 260, false, "herb" },
    { "gromsblut", "gromsblood", 250, false, "herb" },
    { "geisterpilz", "ghost mushroom", 245, false, "herb" },
    { "blindkraut", "blindweed", 235, false, "herb" },
    { "sonnengras", "sungrass", 230, false, "herb" },
    { "arthas' tränen", "arthas' tears", 220, false, "herb" },
    { "lila lotus", "purple lotus", 210, false, "herb" },
    { "feuerblüte", "firebloom", 205, false, "herb" },
    { "winterbiss", "wintersbite", 195, false, "herb" },
    { "khadgars schnurrbart", "khadgar's whisker", 185, false, "herb" },
    { "golddorn", "goldthorn", 170, false, "herb" },
    { "blassblatt", "fadeleaf", 160, false, "herb" },
    { "lebenswurz", "liferoot", 150, false, "herb" },
    { "königsblut", "kingsblood", 125, false, "herb" },
    { "grabmoos", "grave moss", 120, false, "herb" },
    { "wildstahlblume", "wild steelbloom", 115, false, "herb" },
    { "beulengras", "bruiseweed", 100, false, "herb" },
    { "würgetang", "stranglekelp", 85, false, "herb" },
    { "wilddornrose", "briarthorn", 70, false, "herb" },
    { "maguskönigskraut", "mageroyal", 50, false, "herb" },
    { "erdwurzel", "earthroot", 15, false, "herb" },
    { "silberblatt", "silverleaf", 1, false, "herb" },
    { "friedensblume", "peacebloom", 1, false, "herb" },
}
Addon._sparkleNodes = NODES -- nur fuer Tests
-- Truhen (eigene Art, am Namen erkannt)
local CHEST_WORDS = { "truhe", "chest", "strongbox", "schatzkiste" }

local function ObjectName(unit)
    if not (UnitName and unit) then return nil end
    local ok, name = pcall(UnitName, unit)
    if not ok or type(name) ~= "string" or (issecretvalue and issecretvalue(name)) then return nil end
    return name
end

-- Rueckgabe: Eintrag aus NODES oder nil
function Addon:SparkleNodeInfo(name)
    if type(name) ~= "string" then return nil end
    local s = name:lower()
    for _, n in ipairs(NODES) do
        if s:find(n[1], 1, true) or s:find(n[2], 1, true) then
            return { skill = n[3], rare = n[4], kind = n[5] }
        end
    end
    return nil
end

local function IsChestName(name)
    if type(name) ~= "string" then return false end
    local s = name:lower()
    for _, w in ipairs(CHEST_WORDS) do
        if s:find(w, 1, true) then return true end
    end
    return false
end

-- Art eines Objekts anhand des Cursor-Symbols (z.B. auf Forever
-- "Cursor Crosshair_GatherHerbs_64") bzw. der Quest-Zuordnung.
-- Rueckgabe: kind ("herb"|"ore"|"quest"|"skin"|nil), unable, cursor
local function KindOf(unit)
    local cursor = CursorValue(unit)
    local s = type(cursor) == "string" and cursor:lower() or ""
    local unable = (s:find("unable", 1, true) or s:find("error", 1, true)) and true or false
    local kind
    if s:find("skin", 1, true) then
        kind = "skin" -- haeutbare Leiche (Kuerschnerei)
    elseif s:find("mine", 1, true) or s:find("mining", 1, true) then
        kind = "ore"
    elseif s:find("herb", 1, true) or s:find("gather", 1, true) then
        kind = "herb"
    elseif s:find("quest", 1, true) then
        kind = "quest"
    end
    if not kind and C_QuestLog and C_QuestLog.UnitIsRelatedToActiveQuest then
        local ok, related = pcall(C_QuestLog.UnitIsRelatedToActiveQuest, unit)
        if ok and related == true then kind = "quest" end
    end
    if not kind and IsChestName(ObjectName(unit)) then kind = "chest" end -- v1.14
    return kind, unable, cursor
end

-- Liefert eine Tabelle { unit, isObject, kind = "herb"|"ore"|"quest"|nil,
-- unable, noSkill, cursor }
function Addon:ClassifySoftInteract()
    local info = {}
    local unit = FindSoftUnit()
    info.unit = unit
    if not unit then return info end
    info.isObject = IsGameObjectUnit(unit)
    if info.isObject == false then return info end -- NPCs/Leichen: siehe SkinHint
    info.kind, info.unable, info.cursor = KindOf(unit)
    if info.kind == "skin" then info.kind = nil end -- Kuerschnern nur ueber SkinHint
    if info.kind == "herb" then info.noSkill = not HasProfession(SKILL_HERBALISM) end
    if info.kind == "ore" then info.noSkill = not HasProfession(SKILL_MINING) end
    -- v1.14: Name, Mindeststufe und "selten"
    info.name = ObjectName(unit)
    if info.kind == "herb" or info.kind == "ore" then
        local node = self:SparkleNodeInfo(info.name)
        if node then
            info.rare = node.rare
            info.needSkill = node.skill
            if not info.noSkill then
                info.skill = ProfessionRank(info.kind == "herb" and SKILL_HERBALISM or SKILL_MINING)
                info.tooLow = info.skill ~= nil and info.skill < node.skill
            end
        end
    end
    return info
end

local KIND_SETTING = { herb = "sparkleHerbs", ore = "sparkleOre", quest = "sparkleQuestObjects",
    skin = "sparkleSkinning", chest = "sparkleChests" }

-- Haeutbare Leiche, unabhaengig von einer Plakette (die Leichen nicht haben).
-- Rueckgabe: { guid, dead, cursor, unable, noSkill, isSkin }
function Addon:GetSoftCorpseInfo()
    local info = {}
    if UnitGUID then
        local ok, guid = pcall(UnitGUID, UNIT)
        if ok and type(guid) == "string" and not (issecretvalue and issecretvalue(guid)) then
            info.guid = guid
        end
    end
    if not info.guid then return info end
    if UnitIsDead then
        local ok, dead = pcall(UnitIsDead, UNIT)
        info.dead = ok and dead == true
    end
    local kind, unable, cursor = KindOf(UNIT)
    info.cursor, info.unable = cursor, unable
    info.isSkin = kind == "skin" and info.dead == true and not info.guid:find("^GameObject")
    if info.isSkin then info.noSkill = not HasProfession(SKILL_SKINNING) end
    return info
end

-- "Hell, schwach, grau" - gilt fuer alle Farben. Die Farbe selbst kommt aus
-- der gewaehlten Variante, "grau" ersetzt sie.
local LOOKS = {
    bright = { name = "bright", strength = 1.0, scale = 1.0, grey = false },
    dim    = { name = "dim",    strength = 0.4, scale = 0.8, grey = false },
    grey   = { name = "grey",   strength = 0.6, scale = 0.9, grey = true },
}
local GREY_COLOR = { 0.7, 0.7, 0.7 }

-- Aussehen fuer eine Einordnung: nil = nicht zeigen, sonst ein Eintrag aus LOOKS
function Addon:GetSparkleLook(info)
    if not info or not info.kind then return nil end
    if not self:GetSetting(KIND_SETTING[info.kind]) then return nil end
    if info.noSkill then return LOOKS.grey end
    if info.tooLow and self:GetSetting("sparkleSkillGrey") then return LOOKS.grey end -- v1.14
    return info.unable and LOOKS.dim or LOOKS.bright
end

-- ------------------------------------------------------------
-- Teil 2: Das Leuchten (v1.13: fuenf Farben zur Auswahl)
-- ------------------------------------------------------------
-- Weiches magisches Leuchten mit additiver Ueberblendung (wie Effekte im
-- Spiel): ein grosser weicher Schein (glow.tga) und darueber ein heller
-- Kern mit feinen Lichtstrahlen (sparkle_glow.tga), beide selbst erstellt
-- und eingefaerbt, sanft pulsierend. Die Varianten unterscheiden sich nur
-- in der Farbe. Lage: relativ zur Unterkante der Namensplakette (dort sitzt
-- das Objekt in etwa); "y" schiebt das Leuchten nach unten zur Pflanze.
local SPARKLE_STYLES = {
    { id = "gold",   color = { 1.0, 0.78, 0.25 } },
    { id = "green",  color = { 0.35, 1.0, 0.35 } },
    { id = "arcane", color = { 0.35, 0.65, 1.0 } },
    { id = "white",  color = { 1.0, 1.0, 0.95 } },
    { id = "violet", color = { 0.78, 0.4, 1.0 } },
}
local STYLE_BY_ID = {}
for i, style in ipairs(SPARKLE_STYLES) do
    style.index = i
    STYLE_BY_ID[style.id] = style
end
Addon.SparkleStyles = SPARKLE_STYLES

local GLOW_SIZE = 110      -- Kern mit Strahlen (in Reichweite)
local HALO_SIZE = 150      -- weicher Schein dahinter
local GLOW_Y = -16         -- unter die Unterkante der Plakette, naeher an die Pflanze

local function AssetPath(file)
    return "Interface\\AddOns\\" .. ADDON_NAME .. "\\Assets\\" .. file
end
Addon.SparkleAssetPath = AssetPath

function Addon:GetSparkleStyle()
    return STYLE_BY_ID[self:GetSetting("sparkleStyle")] or SPARKLE_STYLES[1]
end

local glitter
local RECHECK = 0.3

-- Setzt das Leuchten (Kern "main", Schein "halo") fuer Zeitpunkt t, sanft
-- pulsierend. Wird auch fuer die Vorschau in den Optionen benutzt.
function Addon:DrawSparkle(main, halo, look, t, anchor, size, y)
    size = (size or GLOW_SIZE) * look.scale
    local wave = math.sin(t * 2.4)
    local k = 1 + 0.10 * wave
    main:SetSize(size * k, size * k)
    main:ClearAllPoints()
    main:SetPoint("CENTER", anchor, "CENTER", 0, y or GLOW_Y)
    main:SetAlpha(look.strength * (0.85 + 0.15 * wave))
    if halo then
        local hs = size * (HALO_SIZE / GLOW_SIZE) * (1 + 0.06 * wave)
        halo:SetSize(hs, hs)
        halo:ClearAllPoints()
        halo:SetPoint("CENTER", main, "CENTER", 0, 0)
        halo:SetAlpha(look.strength * (0.55 + 0.1 * wave))
    end
end

function Addon:ApplySparkleColors(main, halo, style, look)
    local c = look.grey and GREY_COLOR or style.color
    for _, tex in ipairs({ main, halo }) do
        tex:SetVertexColor(c[1], c[2], c[3])
        if tex.SetDesaturated then tex:SetDesaturated(look.grey) end
    end
end

local function NewGlowTextures(parent)
    local halo = parent:CreateTexture(nil, "BORDER")
    halo:SetTexture(AssetPath("glow.tga"))
    halo:SetBlendMode("ADD")
    local main = parent:CreateTexture(nil, "ARTWORK")
    main:SetTexture(AssetPath("sparkle_glow.tga"))
    main:SetBlendMode("ADD")
    return main, halo
end
Addon.NewSparkleTextures = NewGlowTextures

-- v1.14: Seltener Schein (gold, gross, langsam), Lichtblitz beim Erreichen
-- der Reichweite und Ausblenden waehrend des Sammelns.
local RARE_COLOR = { 1.0, 0.82, 0.2 }
local RARE_SIZE = 230
local BURST_TIME = 0.45     -- Sekunden
local FADE_WHILE_GATHERING = 0.2
local SOUND_SAME_AGAIN = 30 -- gleiches Objekt fruehestens nach so vielen Sekunden wieder
local SOUND_GAP = 2         -- zwei Toene nie dichter hintereinander

local function PlayerIsGathering()
    local cast = UnitCastingInfo or CastingInfo
    local channel = UnitChannelInfo or ChannelInfo
    if cast then
        local ok, name = pcall(cast, "player")
        if ok and name then return true end
    end
    if channel then
        local ok, name = pcall(channel, "player")
        if ok and name then return true end
    end
    return false
end
Addon._sparkleIsGathering = PlayerIsGathering -- nur fuer Tests

function Addon:DrawSparkleExtras(f, elapsed)
    -- Ausblenden beim Sammeln: weich zum Ziel hin
    local target = (self:GetSetting("sparkleGatherFade") and PlayerIsGathering()) and FADE_WHILE_GATHERING or 1
    local step = math.min(1, (elapsed or 0) * 6)
    local fade = (type(f.fadeLevel) == "number" and f.fadeLevel or 1)
    fade = fade + (target - fade) * step
    f.fadeLevel = fade
    local look = type(f.look) == "table" and f.look or nil
    if look and fade < 0.999 then
        look = { name = look.name, strength = look.strength * fade, scale = look.scale, grey = look.grey }
    end
    if look then Addon:DrawSparkle(f.main, f.halo, look, f.elapsed, f) end
    -- Seltener Schein
    if f.rare then
        if f.rareOn == true and look then
            local w = math.sin(f.elapsed * 1.3)
            local size = RARE_SIZE * look.scale * (1 + 0.08 * w)
            f.rare:SetSize(size, size)
            f.rare:ClearAllPoints()
            f.rare:SetPoint("CENTER", f.main, "CENTER", 0, 0)
            f.rare:SetAlpha((look.grey and 0.35 or 0.7) * fade * (0.8 + 0.2 * w))
            f.rare:Show()
        else
            f.rare:Hide()
        end
    end
    -- Lichtblitz
    if f.burst then
        local at = type(f.burstAt) == "number" and f.burstAt or nil
        local u = at and (f.elapsed - at) / BURST_TIME
        if u and look and u >= 0 and u < 1 then
            local size = 110 * (1 + 1.4 * u)
            f.burst:SetSize(size, size)
            f.burst:ClearAllPoints()
            f.burst:SetPoint("CENTER", f.main, "CENTER", 0, 0)
            f.burst:SetAlpha((1 - u) * fade)
            f.burst:Show()
        else
            if u and u >= 1 then f.burstAt = false end
            f.burst:Hide()
        end
    end
end

local function BuildGlitter()
    if glitter or not UIParent then return glitter end
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(8, 8)
    f:SetFrameStrata("BACKGROUND")
    f.rare = f:CreateTexture(nil, "BACKGROUND")
    f.rare:SetTexture(AssetPath("glow.tga"))
    f.rare:SetBlendMode("ADD")
    f.rare:SetVertexColor(RARE_COLOR[1], RARE_COLOR[2], RARE_COLOR[3])
    f.rare:Hide()
    f.main, f.halo = NewGlowTextures(f)
    f.burst = f:CreateTexture(nil, "OVERLAY")
    f.burst:SetTexture(AssetPath("sparkle_glow.tga"))
    f.burst:SetBlendMode("ADD")
    f.burst:Hide()
    f.elapsed, f.sinceCheck = 0, 0
    f.look, f.style = nil, nil -- werden beim ersten Anzeigen gesetzt (inkl. Farbe)
    f.fadeLevel, f.burstAt, f.rareOn, f.lastKey, f.lastLook = 1, false, false, false, false
    f:Hide()
    -- Pulsieren; ausserdem regelmaessig neu einordnen (Reichweite aendert
    -- sich beim Laufen, ohne dass sich das Ziel aendert).
    f:SetScript("OnUpdate", function(self, elapsed)
        self.elapsed = self.elapsed + elapsed
        self.sinceCheck = self.sinceCheck + elapsed
        Addon:DrawSparkleExtras(self, elapsed)
        if self.sinceCheck >= RECHECK then
            self.sinceCheck = 0
            UpdateGlitter()
        end
    end)
    glitter = f
    return f
end

local function SoftPlate(unit)
    if not (unit and C_NamePlate and C_NamePlate.GetNamePlateForUnit) then return nil end
    local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
    if ok then return plate end
    return nil
end

local soundHeard, soundLast = {}, -1000

local function ObjectKey(unit)
    if not (UnitGUID and unit) then return nil end
    local ok, guid = pcall(UnitGUID, unit)
    if ok and type(guid) == "string" and not (issecretvalue and issecretvalue(guid)) then return guid end
    return nil
end

-- Uebergang schwach -> hell beim selben Objekt: Lichtblitz, evtl. Ton
local function NoteReach(f, info, look)
    local key = ObjectKey(info.unit) or info.unit
    local reached = f.lastKey == key and f.lastLook == "dim" and look.name == "bright"
    f.lastKey, f.lastLook = key, look.name
    if not reached then return end
    if Addon:GetSetting("sparkleReachFlash") then f.burstAt = f.elapsed end
    if Addon:GetSetting("sparkleSound") and PlaySound then
        local now = GetTime and GetTime() or 0
        if now - soundLast >= SOUND_GAP and (not soundHeard[key] or now - soundHeard[key] >= SOUND_SAME_AGAIN) then
            soundLast, soundHeard[key] = now, now
            local kit = SOUNDKIT and (SOUNDKIT.MAP_PING or SOUNDKIT.IG_MINIMAP_ZOOM_IN)
            if kit then pcall(PlaySound, kit, "SFX") end
        end
    end
end

UpdateGlitter = function()
    local function hide()
        if glitter then glitter:Hide(); glitter.lastKey, glitter.lastLook = false, false end
    end
    if not GROUPS.soft.wanted() or Addon:GetSparkleConflict() or InCombat() then return hide() end

    local info = Addon:ClassifySoftInteract()
    local look = Addon:GetSparkleLook(info)
    if not look then return hide() end
    local plate = SoftPlate(info.unit)
    if not plate then return hide() end
    NoteBWorks()

    local f = BuildGlitter()
    if not f then return end
    f:ClearAllPoints()
    f:SetPoint("CENTER", plate, "BOTTOM", 0, 0)
    local style = Addon:GetSparkleStyle()
    NoteReach(f, info, look)
    f.rareOn = info.rare and Addon:GetSetting("sparkleRareGlow") and true or false
    if f.look ~= look or f.style ~= style then
        f.look, f.style = look, style
        Addon:ApplySparkleColors(f.main, f.halo, style, look)
        Addon:DrawSparkleExtras(f, 0)
    end
    f:Show()
end

-- Farbe auswaehlen (Optionen, /emberstone sparkle style ...)
function Addon:SetSparkleStyle(id)
    local style = STYLE_BY_ID[id] or SPARKLE_STYLES[tonumber(id) or 0]
    if not style then return nil end
    self:SetSetting("sparkleStyle", style.id)
    UpdateGlitter()
    UpdateSkinHint()
    self:RefreshWindow()
    return style
end

-- ------------------------------------------------------------
-- Kuerschnern: Krallen-Leuchten an fester Stelle neben dem Charakter
-- ------------------------------------------------------------
-- Leichen haben keine Plakette, deshalb kein Leuchten an der Leiche selbst.
-- Solange "softinteract" eine tote, haeutbare Leiche ist, pulsiert rechts
-- neben der Bildschirmmitte (dort steht bei normaler Kamera der eigene
-- Charakter) ein Krallen-Leuchten in der gewaehlten Farbe. Unauffaellig:
-- klein, rechts versetzt, hinter allen Fenstern, keine Toene.
local SKIN_HINT_X, SKIN_HINT_Y = 120, -40   -- von der Bildschirmmitte aus
local SKIN_HINT_SIZE = 56
local skinHint

local function BuildSkinHint()
    if skinHint or not UIParent then return skinHint end
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(8, 8)
    f:SetFrameStrata("BACKGROUND")
    f:SetPoint("CENTER", UIParent, "CENTER", SKIN_HINT_X, SKIN_HINT_Y)
    local halo = f:CreateTexture(nil, "BORDER")
    halo:SetTexture(AssetPath("glow.tga"))
    halo:SetBlendMode("ADD")
    local main = f:CreateTexture(nil, "ARTWORK")
    main:SetTexture(AssetPath("sparkle_claw.tga"))
    main:SetBlendMode("ADD")
    f.main, f.halo = main, halo
    f.elapsed, f.sinceCheck = 0, 0
    f:Hide()
    f:SetScript("OnUpdate", function(self, elapsed)
        self.elapsed = self.elapsed + elapsed
        self.sinceCheck = self.sinceCheck + elapsed
        if self.look then
            Addon:DrawSparkle(self.main, self.halo, self.look, self.elapsed, self, SKIN_HINT_SIZE, 0)
        end
        if self.sinceCheck >= RECHECK then -- Reichweite aendert sich beim Laufen
            self.sinceCheck = 0
            UpdateSkinHint()
        end
    end)
    skinHint = f
    return f
end

UpdateSkinHint = function()
    local function hide() if skinHint then skinHint:Hide() end end
    if not Addon:GetSetting("sparkleSkinning") or Addon:GetSparkleConflict() or InCombat() then
        return hide()
    end
    local corpse = Addon:GetSoftCorpseInfo()
    if not corpse.isSkin then return hide() end
    local look = corpse.noSkill and LOOKS.grey or (corpse.unable and LOOKS.dim or LOOKS.bright)
    local f = BuildSkinHint()
    if not f then return end
    local style = Addon:GetSparkleStyle()
    if f.look ~= look or f.style ~= style then
        f.look, f.style = look, style
        Addon:ApplySparkleColors(f.main, f.halo, style, look)
        Addon:DrawSparkle(f.main, f.halo, look, f.elapsed, f, SKIN_HINT_SIZE, 0)
    end
    f:Show()
end

Addon._sparkleSkinHint = function() return skinHint end -- nur fuer Tests

-- ------------------------------------------------------------
-- Rueckfall von B auf C
-- ------------------------------------------------------------
-- Hat das Spiel ein Objekt ausgewaehlt (UnitGUID("softinteract") ist ein
-- GameObject - auf Forever bestaetigt), aber nach PLATE_WAIT Sekunden gibt
-- es immer noch keine Plakette dafuer, legt der Client ohne Symbol offenbar
-- keine an. Dann den alten Symbol-Wert zuruecksetzen und bei C bleiben.
local PLATE_WAIT = 2         -- erste Pruefung, zweite nach 2 * PLATE_WAIT
local FAILS_NEEDED = 3       -- so viele verschiedene Objekte ohne Plakette
local RETRY_AFTER = 600      -- Sekunden bis zum neuen Versuch mit B
local QUIET_AFTER_LOAD = 10  -- Sekunden nach Login/Ladebildschirm ohne Wertung

local function SoftObjectGUID()
    if not UnitGUID then return nil end
    local ok, guid = pcall(UnitGUID, UNIT)
    if ok and type(guid) == "string" and not (issecretvalue and issecretvalue(guid))
        and guid:find("^GameObject") then
        return guid
    end
    return nil
end

function Addon:GetSparkleMode()
    if IsFallbackC() then return "C" end
    if CVarGet("SoftTargetNameplateSize") == nil then return "C" end -- CVar unbekannt
    return "B"
end

local function Now() return GetTime and GetTime() or 0 end

local function WatchModeB()
    return GROUPS.soft.wanted() and not IsFallbackC() and not fallback.confirmedB
        and not Addon:GetSparkleConflict() and not InCombat()
        and CVarGet("SoftTargetNameplateSize") == "0"
end

-- B neu versuchen (Login, nach RETRY_AFTER, /emberstone sparkle retry)
function Addon:RetrySparkleModeB()
    fallback.active = false
    fallback.confirmedB = false
    fallback.failures, fallback.failCount = {}, 0
    fallback.retryAt = nil
    return self:RefreshSparkle()
end

function Addon:ActivateSparkleFallback(lastKind, lastCursor)
    if IsFallbackC() then return end
    fallback.active = true
    local saved = SavedRoot().soft
    if saved and saved.SoftTargetNameplateSize ~= nil then
        applying = true
        CVarSet("SoftTargetNameplateSize", saved.SoftTargetNameplateSize)
        applying = false
        saved.SoftTargetNameplateSize = nil
    end
    -- Fuer /emberstone sparkle debug festhalten, wann und warum
    EmberstoneCommon.sparkleLastFallback = {
        time = time and time() or 0,
        objects = fallback.failCount,
        wait = 2 * PLATE_WAIT,
        kind = lastKind and tostring(lastKind) or "?",
        cursor = lastCursor and tostring(lastCursor) or "?",
    }
    fallback.retryAt = (time and time() or 0) + RETRY_AFTER
    if C_Timer and C_Timer.After then
        C_Timer.After(RETRY_AFTER, function()
            if fallback.active then Addon:RetrySparkleModeB() end
        end)
    end
    if not fallback.notified then
        fallback.notified = true
        print(L["SPARKLE_FALLBACK_NOTICE"])
    end
    UpdateGlitter()
end

-- Unter B: Ist ein Objekt ausgewaehlt, fuer das das Spiel ein Symbol zeigen
-- wuerde (Kraut, Erz, Questobjekt - am Cursor erkannt; Deko-Objekte ohne
-- Symbol zaehlen nicht), aber nach 2 und nach 4 Sekunden gibt es keine
-- Plakette, zaehlt das als Fehlversuch. Erst bei FAILS_NEEDED verschiedenen
-- Objekten - und nur, wenn in dieser Sitzung unter B noch nie eine Plakette
-- gefunden wurde - wird auf C umgeschaltet.
NoteBWorks = function()
    if not IsFallbackC() and CVarGet("SoftTargetNameplateSize") == "0" then
        fallback.confirmedB = true
    end
end

local function CheckPlateLater()
    if not WatchModeB() or Now() < fallback.quietUntil then return end
    local guid = SoftObjectGUID()
    if not guid or fallback.failures[guid] then return end
    if FindSoftUnit() then NoteBWorks() return end
    local kind, _, cursor = KindOf(UNIT)
    if not kind then return end -- Objekt ohne Symbol: sagt nichts ueber B
    if not (C_Timer and C_Timer.After) then return end
    local function still()
        if not WatchModeB() or SoftObjectGUID() ~= guid then return false end
        if FindSoftUnit() then NoteBWorks() return false end
        return true
    end
    C_Timer.After(PLATE_WAIT, function()
        if not still() then return end
        C_Timer.After(PLATE_WAIT, function()
            if not still() or fallback.failures[guid] then return end
            fallback.failures[guid] = true
            fallback.failCount = fallback.failCount + 1
            if fallback.failCount >= FAILS_NEEDED then
                Addon:ActivateSparkleFallback(kind, cursor)
            end
        end)
    end)
end

function Addon:GetSparkleFallbackState()
    return {
        active = fallback.active, confirmedB = fallback.confirmedB,
        failCount = fallback.failCount, needed = FAILS_NEEDED, retryAt = fallback.retryAt,
        last = EmberstoneCommon and EmberstoneCommon.sparkleLastFallback,
    }
end

-- Nur fuer Tests
Addon._sparkleGlitter = function() return glitter end

-- ------------------------------------------------------------
-- Ereignisse
-- ------------------------------------------------------------
local eventFrame = CreateFrame("Frame")
for _, event in ipairs({
    "PLAYER_LOGIN", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "CVAR_UPDATE",
    "GX_RESTARTED", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "PLAYER_ENTERING_WORLD",
    "PLAYER_SOFT_INTERACT_CHANGED",
}) do
    pcall(eventFrame.RegisterEvent, eventFrame, event)
end

eventFrame:SetScript("OnEvent", function(_, event, arg1, arg2)
    if not EmberstoneCommon then return end -- vor ADDON_LOADED
    if event == "PLAYER_LOGIN" then
        -- Rueckfall C wird nicht mehr dauerhaft gespeichert (Altlast der
        -- Testfassungen entfernen); B bei jedem Login neu versuchen.
        EmberstoneCommon.sparkleFallbackC = nil
        fallback.quietUntil = Now() + QUIET_AFTER_LOAD
        Addon:RetrySparkleModeB()
    elseif event == "PLAYER_ENTERING_WORLD" then
        fallback.quietUntil = Now() + QUIET_AFTER_LOAD
    elseif event == "GX_RESTARTED" then
        Addon:RefreshSparkle()
    elseif event == "PLAYER_REGEN_ENABLED" then
        if pending then Addon:RefreshSparkle() else UpdateGlitter() end
        UpdateSkinHint()
    elseif event == "PLAYER_REGEN_DISABLED" then
        -- Feuert, bevor InCombatLockdown() greift: deshalb ausdruecklich aus
        if glitter then glitter:Hide() end
        if skinHint then skinHint:Hide() end
    elseif event == "CVAR_UPDATE" then
        if applying or type(arg1) ~= "string" then return end
        if issecretvalue and (issecretvalue(arg1) or issecretvalue(arg2)) then return end
        local name = arg1:lower()
        local managed = MANAGED[name]
        if managed and managed.modeB and IsFallbackC() then
            return -- im Rueckfall C gehoert der Wert wieder dem Spieler
        elseif managed then
            -- Spieler oder Voreinstellung hat den Wert geaendert: diesen
            -- neuen Wert als "seinen" merken und unseren wieder setzen.
            local saved = SavedRoot()[managed.group]
            local value = arg2 ~= nil and tostring(arg2) or CVarGet(managed.name)
            if saved and value ~= nil and value ~= managed.value then
                saved[managed.name] = value
                QueueRefresh()
            end
        elseif PRESET_CVARS[name] then
            QueueRefresh()
        end
    else
        -- Namensplaketten / Soft-Target gewechselt
        if event == "NAME_PLATE_UNIT_ADDED" and type(arg1) == "string" then
            plateTokens[arg1] = true
        elseif event == "NAME_PLATE_UNIT_REMOVED" and type(arg1) == "string" then
            plateTokens[arg1] = nil
        end
        UpdateGlitter()
        if event == "PLAYER_SOFT_INTERACT_CHANGED" then
            UpdateSkinHint()
            CheckPlateLater()
        end
    end
end)

-- ------------------------------------------------------------
-- Befehl: /emberstone sparkle [debug|retry|style <Name oder 1-5>]
-- ------------------------------------------------------------
local function OnOff(v) return v and L["SPARKLE_STATE_ON"] or L["SPARKLE_STATE_OFF"] end

function Addon:HandleSparkleCommand(rest)
    local sub = self:Trim(rest):lower()
    local word, arg = sub:match("^(%S*)%s*(.-)$")
    if word == "style" then
        local style = self:SetSparkleStyle(arg)
        if style then
            print(string.format(L["SPARKLE_STYLE_SET"], L["SPARKLE_STYLE_" .. style.id:upper()]))
        else
            print(L["SPARKLE_STYLE_USAGE"])
        end
        return
    end
    if sub == "retry" then
        self:RetrySparkleModeB()
        print(L["SPARKLE_RETRY_DONE"])
        return
    end
    if sub == "debug" then
        local info = self:ClassifySoftInteract()
        local guid = info.unit and UnitGUID and select(2, pcall(UnitGUID, info.unit))
        local guidType = type(guid) == "string" and not (issecretvalue and issecretvalue(guid))
            and (guid:match("^([^%-]+)") or "?") or tostring(guid)
        local plateCount = 0
        for _ in pairs(plateTokens) do plateCount = plateCount + 1 end
        print(string.format(L["SPARKLE_DEBUG"],
            tostring(info.unit), guidType, tostring(info.isObject), tostring(info.cursor),
            tostring(info.kind), tostring(info.unable), tostring(info.noSkill),
            tostring(SoftPlate(info.unit) ~= nil), plateCount))
        print(string.format(L["SPARKLE_DEBUG_SETTINGS"],
            OnOff(self:GetSetting("sparkleHerbs")), OnOff(self:GetSetting("sparkleOre")),
            OnOff(self:GetSetting("sparkleQuestObjects")), OnOff(self:GetSetting("sparkleSkinning")),
            tostring(CVarGet("softTargetInteract")),
            tostring(CVarGet("SoftTargetIconGameObject")), tostring(InCombat())))
        print(string.format(L["SPARKLE_DEBUG_NODE"], tostring(info.name), tostring(info.rare == true),
            tostring(info.needSkill), tostring(info.skill), tostring(info.tooLow == true),
            OnOff(self:GetSetting("sparkleChests"))))
        local corpse = self:GetSoftCorpseInfo()
        print(string.format(L["SPARKLE_DEBUG_SOFT"],
            tostring(corpse.guid), tostring(corpse.dead), tostring(corpse.cursor),
            tostring(corpse.isSkin == true), tostring(skinHint ~= nil and skinHint:IsShown())))
        print(string.format(L["SPARKLE_DEBUG_MODE"],
            self:GetSparkleMode() == "B" and L["SPARKLE_MODE_B"] or L["SPARKLE_MODE_C"],
            tostring(CVarGet("SoftTargetNameplateSize")),
            L["SPARKLE_STYLE_" .. self:GetSparkleStyle().id:upper()]))
        local fb = self:GetSparkleFallbackState()
        local dateFmt = L["DATE_FORMAT"] or "%Y-%m-%d %H:%M"
        local last = L["SPARKLE_FB_NEVER"]
        if type(fb.last) == "table" then
            last = string.format(L["SPARKLE_FB_LAST"], date(dateFmt, fb.last.time or 0),
                fb.last.objects or 0, fb.last.wait or 0, tostring(fb.last.kind), tostring(fb.last.cursor))
        end
        local nextTry = ""
        if fb.active then
            nextTry = string.format(L["SPARKLE_FB_NEXT"], fb.retryAt and date("%H:%M", fb.retryAt) or "?")
        end
        print(string.format(L["SPARKLE_DEBUG_FALLBACK"],
            fb.confirmedB and L["SPARKLE_STATE_ON"] or L["SPARKLE_STATE_OFF"],
            fb.failCount, fb.needed, last, nextTry))
        return
    end
    local conflict = self:GetSparkleConflict()
    print(string.format(L["SPARKLE_STATUS"],
        OnOff(self:GetSetting("sparkleQuestLoot")), OnOff(self:GetSetting("sparkleHerbs")),
        OnOff(self:GetSetting("sparkleOre")), OnOff(self:GetSetting("sparkleQuestObjects")),
        OnOff(self:GetSetting("sparkleSkinning")), OnOff(self:GetSetting("sparkleChests"))))
    if conflict then print(string.format(L["SPARKLE_CONFLICT"], conflict)) end
end
