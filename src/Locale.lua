-- locale.lua
--
-- Einfache, abhaengigkeitsfreie Lokalisierung (bewusst keine externe
-- Bibliothek wie AceLocale-3.0, siehe z.B. Grindkeeps eigene kleine
-- Base64-Implementierung fuer dieselbe Haltung: fuer diesen Umfang an
-- Text reicht eine simple Tabelle, ohne eine weitere Abhaengigkeit
-- einzufuehren). Englisch ist die Standardsprache (Blizzards eigene
-- Konvention und der ueberwiegende Teil des CurseForge-Publikums),
-- Deutsch wird automatisch verwendet, wenn der Client auf "deDE" steht.
--
-- Muss als ERSTE Datei geladen werden (siehe Emberstone.toc), da so gut
-- wie jede andere Datei Addon.L[...] fuer sichtbaren Text verwendet.
--
-- Faellt ein Schluessel in der aktuellen Sprache aus (Tippfehler, neuer
-- Schluessel ohne Uebersetzung), liefert L[key] automatisch Englisch
-- zurueck statt eines Lua-Fehlers oder eines leeren Strings.
local ADDON_NAME, Addon = ...

local locale = (GetLocale() == "deDE") and "deDE" or "enUS"

local STRINGS = {
    -- Commands.lua
    OPTIONS_UNAVAILABLE = {
        enUS = "Emberstone: The options window could not be opened. You can still test the guild notification with /emberstone test.",
        deDE = "Emberstone: Das Optionsfenster konnte nicht geöffnet werden. Mit /emberstone test kannst du trotzdem die Gilden-Benachrichtigung ausprobieren.",
    },

    -- Screenshots.lua
    -- WICHTIG: %s/%d muessen in EXAKT derselben Reihenfolge auftreten wie in
    -- deDE (Aufrufer uebergibt die Argumente einmal, unabhaengig von der
    -- Sprache: playerName, charTotal, total) - sonst landen die Werte in
    -- der falschen Reihenfolge im Text bzw. string.format wirft einen Fehler.
    SCREENSHOT_TOTAL = {
        enUS = "%s: Emberstone has taken %d screenshots so far (%d total on this account).",
        deDE = "Emberstone hat für %s bisher %d Screenshots gesammelt (%d insgesamt auf diesem Account).",
    },
    SCREENSHOT_SAVED = {
        enUS = "Emberstone saved a screenshot.",
        deDE = "Emberstone hat einen Screenshot gespeichert.",
    },

    -- GuildDing.lua
    GUILD_DING_CHAT = {
        enUS = "%s reached level |cFFFFD100%d|r! Congratulations!",
        deDE = "%s hat Level |cFFFFD100%d|r erreicht! Herzlichen Glückwunsch!",
    },
    GUILD_DING_SCREEN = {
        enUS = "%s reached level %s!",
        deDE = "%s hat Level %s erreicht!",
    },
    GUILD_DING_TEST_CHAT = {
        enUS = "%s reached level |cFFFFD1000|r! (test message, not a real level-up)",
        deDE = "%s hat Level |cFFFFD1000|r erreicht! (Testnachricht, kein echter Levelaufstieg)",
    },
    GENERIC_YOU = { enUS = "You", deDE = "Du" },

    -- ui/Seiten.lua - Sektionen auf der Hauptseite
    OPT_SECTION_PREVENT_DUPES  = { enUS = "Not Too Many At Once", deDE = "Nicht zu viele auf einmal" },
    OPT_SECTION_LESS_LAG       = { enUS = "Less Stutter", deDE = "Weniger Ruckler" },
    OPT_SECTION_GUILD          = { enUS = "For the Whole Guild", deDE = "Für die ganze Gilde" },
    OPT_SECTION_MISC           = { enUS = "Miscellaneous", deDE = "Sonstiges" },

    -- Titel der Seiten im Emberstone-Fenster (ui/Seiten.lua)
    OPT_SUBCAT_ACHIEVEMENTS = { enUS = "Achievements & Levels", deDE = "Erfolge & Level" },
    OPT_SUBCAT_DUNGEONS     = { enUS = "Dungeons & Delves", deDE = "Dungeons & Tiefen" },
    OPT_SUBCAT_MYTHICPLUS   = { enUS = "Mythic+", deDE = "Mythic+" },
    OPT_SUBCAT_RARES        = { enUS = "Rares & World Bosses", deDE = "Seltene Gegner & Weltbosse" },
    OPT_SUBCAT_PVP          = { enUS = "PvP", deDE = "PvP" },
    OPT_SUBCAT_VENDOR       = { enUS = "Vendor", deDE = "Händler" },

    OPT_GROUP_PHOTO_LABEL = { enUS = "Group photo reminder after boss kills", deDE = "Gruppenfoto-Erinnerung nach Bosskills" },
    OPT_GROUP_PHOTO_TOOLTIP = {
        enUS = "Shows a short local reminder to yourself after every boss kill, suggesting a group screenshot. No message is sent to anyone else.",
        deDE = "Zeigt dir nach jedem Bosskill eine kurze, rein lokale Erinnerung, ob ihr ein Gruppenfoto machen wollt. Es wird dabei niemandem sonst eine Nachricht geschickt.",
    },
    GROUP_PHOTO_REMINDER = {
        enUS = "Boss defeated! Time for a group photo? (/screenshot)",
        deDE = "Boss besiegt! Zeit für ein Gruppenfoto? (/screenshot)",
    },

    OPT_FOREVER_UNCERTAIN = {
        enUS = " (likely not yet available in WoW Forever)",
        deDE = " (in WoW Forever aktuell vermutlich noch nicht verfügbar)",
    },

    -- ui/Seiten.lua - eigene Meilensteine (Screenshot-Ereignisse)
    OPT_EVENT_ACHIEVEMENT_LABEL = { enUS = "Achievement earned", deDE = "Achievement geschafft" },
    OPT_EVENT_ACHIEVEMENT_TOOLTIP = {
        enUS = "Automatically takes a screenshot when you earn an achievement.",
        deDE = "Hält automatisch einen Screenshot fest, wenn du ein Achievement erhältst.",
    },
    OPT_EVENT_BOSS_LABEL = { enUS = "Boss defeated", deDE = "Boss besiegt" },
    OPT_EVENT_BOSS_TOOLTIP = {
        enUS = "Automatically takes a screenshot when you defeat a boss.",
        deDE = "Hält automatisch einen Screenshot fest, wenn du einen Boss besiegst.",
    },
    OPT_EVENT_DELVE_LABEL = { enUS = "Delve completed", deDE = "Delve abgeschlossen" },
    OPT_EVENT_DELVE_TOOLTIP = {
        enUS = "Automatically takes a screenshot when you complete a delve.",
        deDE = "Hält automatisch einen Screenshot fest, wenn du ein Delve abschließt.",
    },
    OPT_EVENT_LEVEL_LABEL = { enUS = "Leveled up", deDE = "Level aufgestiegen" },
    OPT_EVENT_LEVEL_TOOLTIP = {
        enUS = "Automatically takes a screenshot when you reach a new level.",
        deDE = "Hält automatisch einen Screenshot fest, wenn du ein neues Level erreichst.",
    },
    OPT_EVENT_CHALLENGE_LABEL = { enUS = "Mythic+ completed", deDE = "Mythic+ abgeschlossen" },
    OPT_EVENT_CHALLENGE_TOOLTIP = {
        enUS = "Automatically takes a screenshot when you complete a Mythic+.",
        deDE = "Hält automatisch einen Screenshot fest, wenn du ein Mythic+ abschließt.",
    },
    OPT_EVENT_CHALLENGE_RECORD_LABEL = { enUS = "New Mythic+ record", deDE = "Neuer Mythic+ Rekord" },
    OPT_EVENT_CHALLENGE_RECORD_TOOLTIP = {
        enUS = "Automatically takes a screenshot when you set a new Mythic+ record.",
        deDE = "Hält automatisch einen Screenshot fest, wenn du einen neuen Mythic+ Rekord aufstellst.",
    },
    OPT_EVENT_RARE_KILL_LABEL = { enUS = "Rare mob killed", deDE = "Rar-Mob getötet" },
    OPT_EVENT_RARE_KILL_TOOLTIP = {
        enUS = "Automatically takes a screenshot when your current target, classified as a rare or rare elite, dies. Detected via your target's health, not the combat log.",
        deDE = "Hält automatisch einen Screenshot fest, wenn dein anvisiertes Ziel (als Rar oder Rar-Elite eingestuft) stirbt. Wird über die Lebenspunkte deines Ziels erkannt, nicht über das Kampf-Logbuch.",
    },
    OPT_EVENT_WORLDBOSS_KILL_LABEL = { enUS = "World boss killed", deDE = "Weltboss getötet" },
    OPT_EVENT_WORLDBOSS_KILL_TOOLTIP = {
        enUS = "Automatically takes a screenshot when your current target, classified as a world boss, dies. Detected via your target's health, not the combat log.",
        deDE = "Hält automatisch einen Screenshot fest, wenn dein anvisiertes Ziel (als Weltboss eingestuft) stirbt. Wird über die Lebenspunkte deines Ziels erkannt, nicht über das Kampf-Logbuch.",
    },

    OPT_EVENT_DELAY_TOOLTIP = {
        enUS = "How many seconds Emberstone waits before triggering the screenshot.",
        deDE = "Wie viele Sekunden Emberstone wartet, bevor der Screenshot ausgelöst wird.",
    },

    OPT_ARENA_WIN_LABEL = { enUS = "Arena won", deDE = "Arena gewonnen" },
    OPT_ARENA_WIN_TOOLTIP = {
        enUS = "Automatically takes a screenshot when you win an arena match. (Blizzard has not announced an arena format for Forever yet.)",
        deDE = "Hält automatisch einen Screenshot fest, wenn du einen Arenakampf gewinnst. (Blizzard hat für Forever bisher kein Arena-Format angekündigt).",
    },
    OPT_ONLY_RATED_ARENA_LABEL = { enUS = "Rated matches only", deDE = "Nur gewertete Kämpfe" },
    OPT_ONLY_RATED_ARENA_TOOLTIP = {
        enUS = "Only triggers on rated arena matches, not normal ones.%s",
        deDE = "Löst nur bei gewerteten Arenakämpfen aus, nicht bei normalen.%s",
    },
    OPT_BG_WIN_LABEL = { enUS = "Battleground won", deDE = "Schlachtfeld gewonnen" },
    OPT_BG_WIN_TOOLTIP = {
        enUS = "Automatically takes a screenshot when you win a battleground.",
        deDE = "Hält automatisch einen Screenshot fest, wenn du ein Schlachtfeld gewinnst.",
    },
    OPT_ONLY_RATED_BG_LABEL = { enUS = "Rated battlegrounds only", deDE = "Nur gewertete Schlachtfelder" },
    OPT_ONLY_RATED_BG_TOOLTIP = {
        enUS = "Only triggers on rated battlegrounds, not normal ones. (Blizzard has not announced rated PvP for Forever yet.)",
        deDE = "Löst nur bei gewerteten Schlachtfeldern aus, nicht bei normalen. (Blizzard hat für Forever bisher kein gewertetes PvP angekündigt).",
    },

    -- Vendor.lua (seit v1.18)
    OPT_TOKEN_CONFIRM_LABEL = { enUS = "Confirm token purchases automatically", deDE = "Tausch gegen Marken automatisch bestätigen" },
    OPT_TOKEN_CONFIRM_TOOLTIP = {
        enUS = "When you right-click something at a vendor that costs a token instead of gold, Emberstone answers the \"Are you sure ...\" question for you. Such purchases often cannot be refunded. Emberstone never buys anything by itself.\n\nThe game still asks if the purchase costs more than the limit or several things at once. It also asks if you drag the item into your bag, or hold Shift, Ctrl or Alt while clicking OK in the quantity window.",
        deDE = "Klickst du beim Händler mit rechts etwas an, das eine Marke statt Gold kostet, bestätigt Emberstone die Nachfrage „Seid Ihr sicher …“ für dich. Der Tausch lässt sich oft nicht rückgängig machen. Emberstone kauft nie von selbst.\n\nDas Spiel fragt weiter nach, wenn der Kauf mehr als die Obergrenze oder mehrere Dinge zugleich kostet. Es fragt auch, wenn du den Gegenstand in die Tasche ziehst oder beim OK im Mengenfenster Umschalt, Strg oder Alt hältst.",
    },
    OPT_TOKEN_LIMIT_LABEL = { enUS = "Only up to this many tokens", deDE = "Nur bis zu so vielen Marken" },
    OPT_TOKEN_LIMIT_TOOLTIP = {
        enUS = "If a purchase costs more tokens than this, the game asks as usual. When you buy several at once, the total counts.",
        deDE = "Kostet ein Kauf mehr Marken, fragt das Spiel wie gewohnt nach. Kaufst du mehrere auf einmal, zählt die Gesamtmenge.",
    },

    OPT_PREVENT_DUPES_LABEL = { enUS = "Prevent duplicate screenshots", deDE = "Doppelte Screenshots vermeiden" },
    OPT_PREVENT_DUPES_TOOLTIP = {
        enUS = "Prevents multiple screenshots for the same event, e.g. when a boss kill also triggers an achievement.",
        deDE = "Verhindert mehrere Screenshots für dasselbe Ereignis, z.B. wenn ein Bosskill gleichzeitig ein Achievement auslöst.",
    },
    OPT_DUPLICATE_THRESHOLD_LABEL = { enUS = "Minimum spacing", deDE = "Mindestabstand" },
    OPT_DUPLICATE_THRESHOLD_TOOLTIP = {
        enUS = "How many seconds must pass at minimum between two automatic screenshots.",
        deDE = "Wie viele Sekunden mindestens zwischen zwei automatischen Screenshots liegen sollen.",
    },

    OPT_REDUCE_QUALITY_LABEL = { enUS = "Reduce stutter", deDE = "Ruckler reduzieren" },
    OPT_REDUCE_QUALITY_TOOLTIP = {
        enUS = "Briefly lowers image quality right before an automatic screenshot and restores it afterwards. Your manual screenshots (Print Screen key) are unaffected.",
        deDE = "Senkt kurz vor einem automatischen Screenshot die Bildqualität ab und stellt sie danach wieder her. Deine manuellen Screenshots (Druck-Taste) bleiben davon unberührt.",
    },
    OPT_SCREENSHOT_QUALITY_LABEL = { enUS = "Image quality", deDE = "Bildqualität" },
    OPT_SCREENSHOT_QUALITY_TOOLTIP = {
        enUS = "0 = small file, barely noticeable stutter. 10 = best quality, longer stutter.",
        deDE = "0 = kleine Datei, kaum spürbarer Ruckler. 10 = beste Qualität, längerer Ruckler.",
    },

    OPT_GUILD_ENABLED_LABEL = { enUS = "Report guild level-ups", deDE = "Levelaufstiege der Gilde melden" },
    OPT_GUILD_ENABLED_TOOLTIP = {
        enUS = "Watches your online guild roster and reports when a member reaches a new level. When disabled, background polling also stops entirely.",
        deDE = "Beobachtet dein Online-Gilden-Roster und meldet, wenn ein Mitglied ein neues Level erreicht. Ausgeschaltet laufen auch keine Hintergrund-Abfragen mehr.",
    },
    OPT_GUILD_SCREEN_LABEL = { enUS = "On-screen message", deDE = "Bildschirm-Meldung" },
    OPT_GUILD_CHAT_LABEL = { enUS = "Chat message", deDE = "Chat-Meldung" },
    OPT_GUILD_CHAT_TOOLTIP = {
        enUS = "Writes a chat message when someone in your guild levels up.",
        deDE = "Schreibt eine Nachricht in den Chat, wenn jemand aus deiner Gilde aufsteigt.",
    },
    OPT_GUILD_POLL_INTERVAL_LABEL = { enUS = "Poll frequency", deDE = "Abfrage-Häufigkeit" },
    OPT_GUILD_POLL_INTERVAL_TOOLTIP = {
        enUS = "How often (in seconds) Emberstone checks in the background whether someone leveled up. Larger intervals mean fewer background requests, but slightly later notifications.",
        deDE = "Wie oft (in Sekunden) Emberstone im Hintergrund nachschaut, ob jemand aufgestiegen ist. Größere Abstände bedeuten weniger Hintergrundanfragen, aber etwas spätere Meldungen.",
    },

    -- GuildDing.lua - automatische Gratulation (sendet echte Chat-Nachrichten,
    -- daher eigene, standardmaessig deaktivierte Optionen statt an die reine
    -- Anzeige oben (guildDingChat/guildDingScreen) gekoppelt zu sein.
    OPT_GUILD_AUTOGZ_GUILD_LABEL = { enUS = "Auto-congratulate in guild chat", deDE = "Automatisch im Gildenchat gratulieren" },
    OPT_GUILD_AUTOGZ_GUILD_TOOLTIP = {
        enUS = "Automatically writes a congratulation message in guild chat when someone in your guild levels up. Off by default - can get noisy if several members level up around the same time.",
        deDE = "Schreibt automatisch eine Glückwunsch-Nachricht in den Gildenchat, wenn jemand aus deiner Gilde aufsteigt. Standardmäßig aus - kann unruhig werden, wenn mehrere Mitglieder gleichzeitig leveln.",
    },
    OPT_GUILD_AUTOGZ_WHISPER_LABEL = { enUS = "Auto-congratulate via whisper", deDE = "Automatisch per Flüstern gratulieren" },
    OPT_GUILD_AUTOGZ_WHISPER_TOOLTIP = {
        enUS = "Automatically whispers the member directly when they level up. Off by default - some members may not want an automatic whisper.",
        deDE = "Flüstert dem Mitglied automatisch direkt, wenn es aufsteigt. Standardmäßig aus - manche Mitglieder möchten vielleicht keine automatische Flüsternachricht.",
    },
    GUILD_DING_GZ_GUILD = {
        enUS = "Congratulations %s on level %d!",
        deDE = "Glückwunsch %s zum Level %d!",
    },
    GUILD_DING_GZ_WHISPER = {
        enUS = "Congratulations on level %d!",
        deDE = "Glückwunsch zum Level %d!",
    },
    GUILD_DING_GZ_SEND_FAILED = {
        enUS = "Emberstone: Auto-congratulation could not be sent (channel unavailable?).",
        deDE = "Emberstone: Automatische Gratulation konnte nicht gesendet werden (Kanal nicht verfügbar?).",
    },

    -- GuildDing.lua - eigener, einstellbarer Nachrichtentext (/emberstone gzmsg ...)
    OPT_GUILD_AUTOGZ_GUILD_RANDOM_TOOLTIP = {
        enUS = "Picks randomly from your guild-chat text variants (/emberstone gzmsg guild pool ...) instead of always using the single fixed text.",
        deDE = "Wählt zufällig aus deinen Gildenchat-Textvarianten (/emberstone gzmsg guild pool ...), statt immer den einen festen Text zu nutzen.",
    },
    OPT_GUILD_AUTOGZ_WHISPER_RANDOM_TOOLTIP = {
        enUS = "Picks randomly from your whisper text variants (/emberstone gzmsg whisper pool ...) instead of always using the single fixed text.",
        deDE = "Wählt zufällig aus deinen Flüster-Textvarianten (/emberstone gzmsg whisper pool ...), statt immer den einen festen Text zu nutzen.",
    },
    GZMSG_HELP = {
        enUS = "Usage: /emberstone gzmsg guild <text> | /emberstone gzmsg whisper <text> | /emberstone gzmsg guild|whisper pool add|remove|list | /emberstone gzmsg guild|whisper random on|off | /emberstone gzmsg reset (without text, opens an edit window instead).",
        deDE = "Verwendung: /emberstone gzmsg guild <Text> | /emberstone gzmsg whisper <Text> | /emberstone gzmsg guild|whisper pool add|remove|list | /emberstone gzmsg guild|whisper random on|off | /emberstone gzmsg reset (ohne Text öffnet sich stattdessen ein Eingabefenster).",
    },
    GZMSG_CURRENT_GUILD = { enUS = "Current guild-chat text: %s", deDE = "Aktueller Gildenchat-Text: %s" },
    GZMSG_CURRENT_WHISPER = { enUS = "Current whisper text: %s", deDE = "Aktueller Flüster-Text: %s" },
    GZMSG_INVALID = {
        enUS = "Invalid text - it must contain exactly these placeholders, in this order: %s",
        deDE = "Ungültiger Text - er muss genau diese Platzhalter in dieser Reihenfolge enthalten: %s",
    },
    GZMSG_PLACEHOLDERS_GUILD = { enUS = "%s (name), %d (level)", deDE = "%s (Name), %d (Level)" },
    GZMSG_PLACEHOLDERS_WHISPER = { enUS = "%d (level)", deDE = "%d (Level)" },
    GZMSG_SAVED = { enUS = "Saved.", deDE = "Gespeichert." },
    GZMSG_RESET_DONE = { enUS = "Both message texts were reset to default.", deDE = "Beide Nachrichtentexte wurden auf Standard zurückgesetzt." },

    -- Knoepfe auf der Seite "Fuer die ganze Gilde"
    GZ_EDITOR_EDIT_BUTTON = { enUS = "Edit text", deDE = "Text bearbeiten" },
    GZ_EDITOR_POOL_BUTTON = { enUS = "Manage variants", deDE = "Varianten verwalten" },

    -- GuildDing.lua - mehrzeiliger Varianten-Editor (echtes Fenster, kein StaticPopup)
    GZPOOL_EDITOR_TITLE_GUILD = { enUS = "Guild-chat variants", deDE = "Gildenchat-Varianten" },
    GZPOOL_EDITOR_TITLE_WHISPER = { enUS = "Whisper variants", deDE = "Flüster-Varianten" },
    GZPOOL_EDITOR_SAVE = { enUS = "Save", deDE = "Speichern" },
    GZPOOL_EDITOR_BAD_LINES = {
        enUS = "Emberstone: Nothing saved - line(s) %s are invalid or too long. Required placeholders: %s",
        deDE = "Emberstone: Nichts gespeichert - Zeile(n) %s sind ungültig oder zu lang. Nötige Platzhalter: %s",
    },
    DATE_FORMAT = { enUS = "%m/%d/%Y %H:%M", deDE = "%d.%m.%Y %H:%M" },
    GZPOOL_EDITOR_CANCEL = { enUS = "Cancel", deDE = "Abbrechen" },

    -- GuildDing.lua - Varianten-Pool (/emberstone gzmsg guild|whisper pool ...)
    GZMSG_RANDOM_USAGE = { enUS = "Usage: /emberstone gzmsg guild|whisper random on|off", deDE = "Verwendung: /emberstone gzmsg guild|whisper random on|off" },
    GZMSG_RANDOM_ON = { enUS = "Random variant enabled.", deDE = "Zufällige Variante aktiviert." },
    GZMSG_RANDOM_OFF = { enUS = "Random variant disabled, using the single fixed text again.", deDE = "Zufällige Variante deaktiviert, es gilt wieder der einzelne feste Text." },
    GZMSG_POOL_HELP = {
        enUS = "Usage: /emberstone gzmsg guild|whisper pool add <text> | pool remove <n> | pool list",
        deDE = "Verwendung: /emberstone gzmsg guild|whisper pool add <Text> | pool remove <Nummer> | pool list",
    },
    GZMSG_POOL_ADD_USAGE = { enUS = "Usage: /emberstone gzmsg guild|whisper pool add <text>", deDE = "Verwendung: /emberstone gzmsg guild|whisper pool add <Text>" },
    GZMSG_POOL_ADD_DONE = { enUS = "Variant added.", deDE = "Variante hinzugefügt." },
    GZMSG_POOL_REMOVE_INVALID = { enUS = "Invalid number.", deDE = "Ungültige Nummer." },
    GZMSG_POOL_REMOVE_DONE = { enUS = "Variant #%d removed.", deDE = "Variante Nr. %d entfernt." },
    GZMSG_POOL_LIST_EMPTY = { enUS = "No variants yet - the single fixed text is used.", deDE = "Noch keine Varianten - es gilt der einzelne feste Text." },
    GZMSG_POOL_LIST_HEADER = { enUS = "Variants:", deDE = "Varianten:" },

    -- GuildDing.lua - Ignorierliste
    IGNORE_HELP = {
        enUS = "Usage: /emberstone ignore add <name> | /emberstone ignore remove <name> | /emberstone ignore list",
        deDE = "Verwendung: /emberstone ignore add <Name> | /emberstone ignore remove <Name> | /emberstone ignore list",
    },
    IGNORE_ADD_USAGE = { enUS = "Usage: /emberstone ignore add <name>", deDE = "Verwendung: /emberstone ignore add <Name>" },
    IGNORE_ADD_DONE = { enUS = "%s will no longer receive any level-up notifications.", deDE = "%s wird ab sofort bei Levelaufstiegen nicht mehr gemeldet." },
    IGNORE_ADD_EXISTS = { enUS = "%s is already on the ignore list.", deDE = "%s steht bereits auf der Ignorierliste." },
    IGNORE_REMOVE_USAGE = { enUS = "Usage: /emberstone ignore remove <name>", deDE = "Verwendung: /emberstone ignore remove <Name>" },
    IGNORE_REMOVE_DONE = { enUS = "%s was removed from the ignore list.", deDE = "%s wurde von der Ignorierliste entfernt." },
    IGNORE_REMOVE_NOT_FOUND = { enUS = "%s was not on the ignore list.", deDE = "%s stand nicht auf der Ignorierliste." },
    IGNORE_LIST_EMPTY = { enUS = "The ignore list is currently empty.", deDE = "Die Ignorierliste ist aktuell leer." },
    IGNORE_LIST_HEADER = { enUS = "Ignored for level-up notifications:", deDE = "Bei Levelaufstiegen ignoriert:" },

    -- GuildDing.lua - Level-up-Protokoll
    LOG_HELP = {
        enUS = "Usage: /emberstone log | /emberstone log level <n> | /emberstone log player <name> | /emberstone log clear",
        deDE = "Verwendung: /emberstone log | /emberstone log level <Zahl> | /emberstone log player <Name> | /emberstone log clear",
    },
    LOG_LEVEL_USAGE = { enUS = "Usage: /emberstone log level <n>", deDE = "Verwendung: /emberstone log level <Zahl>" },
    LOG_LEVEL_EMPTY = { enUS = "No one has reached level %d yet (or it wasn't logged).", deDE = "Bisher hat niemand Level %d erreicht (oder es wurde nicht protokolliert)." },
    LOG_PLAYER_USAGE = { enUS = "Usage: /emberstone log player <name>", deDE = "Verwendung: /emberstone log player <Name>" },
    LOG_PLAYER_EMPTY = { enUS = "No logged level-ups found for %s.", deDE = "Keine protokollierten Levelaufstiege für %s gefunden." },
    LOG_CLEARED = { enUS = "The level-up log was cleared.", deDE = "Das Levelaufstiegs-Protokoll wurde gelöscht." },
    LOG_EMPTY = { enUS = "The level-up log is currently empty.", deDE = "Das Levelaufstiegs-Protokoll ist aktuell leer." },
    LOG_RECENT_HEADER = { enUS = "Most recent level-ups:", deDE = "Zuletzt protokollierte Levelaufstiege:" },
    LOG_ENTRY_LINE = { enUS = "%s reached level %d on %s", deDE = "%s hat Level %d erreicht am %s" },

    -- features/AfkText.lua - eigener AFK-Spruch
    AFK_ON = { enUS = "Emberstone: Custom AFK sayings enabled. Whoever whispers you while you are AFK gets one of your sayings.", deDE = "Emberstone: Eigene AFK-Sprüche eingeschaltet. Wer dich anflüstert, während du AFK bist, bekommt einen deiner Sprüche." },
    AFK_OFF = { enUS = "Emberstone: Custom AFK sayings disabled.", deDE = "Emberstone: Eigene AFK-Sprüche ausgeschaltet." },
    AFK_FAILED = { enUS = "Emberstone: Could not set the AFK saying - the normal AFK text stays.", deDE = "Emberstone: Der AFK-Spruch konnte nicht gesetzt werden - es bleibt beim normalen AFK-Text." },
    AFK_STATUS = { enUS = "Emberstone AFK sayings: %s, %d saying(s) in the list.", deDE = "Emberstone AFK-Sprüche: %s, %d Spruch/Sprüche in der Liste." },
    AFK_STATE_ON = { enUS = "on", deDE = "an" },
    AFK_STATE_OFF = { enUS = "off", deDE = "aus" },
    AFK_HELP = {
        enUS = "Usage: /emberstone afk on | off | edit | add <text> | list | test",
        deDE = "Verwendung: /emberstone afk on | off | edit | add <Text> | list | test",
    },
    AFK_LIST_EMPTY = { enUS = "The list of AFK sayings is empty.", deDE = "Die Liste der AFK-Sprüche ist leer." },
    AFK_LIST_HEADER = { enUS = "Your AFK sayings:", deDE = "Deine AFK-Sprüche:" },
    AFK_TEST = { enUS = "Example - whoever whispers you would get: \"%s\"", deDE = "Beispiel - wer dich anflüstert, bekäme: \"%s\"" },
    AFK_EDITOR_TITLE = { enUS = "AFK sayings", deDE = "AFK-Sprüche" },
    AFK_EDITOR_HINT = {
        enUS = "One saying per line. When you go AFK, one of them is picked at random and sent to whoever whispers you.",
        deDE = "Ein Spruch pro Zeile. Wirst du AFK, wird zufällig einer ausgewählt - den bekommt, wer dich anflüstert.",
    },
    AFK_EDITOR_BAD_LINES = {
        enUS = "Emberstone: Nothing saved - line(s) %s are empty, too long (max. %d characters), contain \"|\" or are just \"AFK\".",
        deDE = "Emberstone: Nichts gespeichert - Zeile(n) %s sind leer, zu lang (max. %d Zeichen), enthalten \"|\" oder sind nur \"AFK\".",
    },
    OPT_SECTION_AFK = { enUS = "AFK sayings", deDE = "AFK-Sprüche" },
    OPT_AFK_ENABLED_LABEL = { enUS = "Custom AFK saying instead of just \"AFK\"", deDE = "Eigener AFK-Spruch statt nur \"AFK\"" },
    OPT_AFK_ENABLED_TOOLTIP = {
        enUS = "When you go AFK (automatically or with /afk without text), Emberstone sets a random saying from your list. Whoever whispers you gets it as the automatic reply. A text of your own (/afk Dinner) is left alone.",
        deDE = "Wirst du AFK (automatisch oder mit /afk ohne Text), setzt Emberstone einen zufälligen Spruch aus deiner Liste. Wer dich anflüstert, bekommt ihn als automatische Antwort. Ein eigener Text (/afk Bin essen) bleibt unangetastet.",
    },
    OPT_AFK_EDIT_BUTTON = { enUS = "Edit sayings", deDE = "Sprüche bearbeiten" },
    OPT_AFK_TEST_BUTTON = { enUS = "Show example", deDE = "Beispiel zeigen" },

    -- Minimap.lua (seit v1.12)
    OPT_MINIMAP_LABEL = { enUS = "Show minimap button", deDE = "Minimap-Symbol anzeigen" },
    OPT_MINIMAP_TOOLTIP = {
        enUS = "Shows the Emberstone button at the edge of the minimap. Left click opens this window, right click shows a test notification. Also: /emberstone minimap",
        deDE = "Zeigt das Emberstone-Symbol am Rand der Minimap. Linksklick öffnet dieses Fenster, Rechtsklick zeigt eine Test-Benachrichtigung. Auch: /emberstone minimap",
    },
    MINIMAP_TOOLTIP_LEFT = { enUS = "Left click: open Emberstone", deDE = "Linksklick: Emberstone öffnen" },
    MINIMAP_TOOLTIP_RIGHT = { enUS = "Right click: test notification", deDE = "Rechtsklick: Test-Benachrichtigung" },
    MINIMAP_TOOLTIP_DRAG = { enUS = "Drag to move the button", deDE = "Ziehen verschiebt das Symbol" },
    MINIMAP_ON = { enUS = "Emberstone: minimap button shown.", deDE = "Emberstone: Minimap-Symbol eingeblendet." },
    MINIMAP_OFF = { enUS = "Emberstone: minimap button hidden. Show it again with /emberstone minimap", deDE = "Emberstone: Minimap-Symbol ausgeblendet. Wieder einblenden mit /emberstone minimap" },
    MINIMAP_USAGE = {
        enUS = "Usage: /emberstone minimap [on|off|show|hide] (without an argument it toggles the button)",
        deDE = "Verwendung: /emberstone minimap [on|off|show|hide] (ohne Zusatz wird das Symbol umgeschaltet)",
    },
    -- Sparkle.lua (seit v1.13)
    OPT_SECTION_SPARKLE = { enUS = "Sparkles", deDE = "Glitzern" },
    OPT_SPARKLE_LOOT_LABEL = { enUS = "Quest items and loot sparkle", deDE = "Quest-Gegenstände und Beute glitzern" },
    OPT_SPARKLE_LOOT_TOOLTIP = {
        enUS = "Shows the sparkle effect on lootable quest items and loot. For this, Emberstone turns off the outline display (graphics settings) - otherwise the game does not show the effect. Your previous values are saved and restored when you turn this off. Not changed during combat, but right after.",
        deDE = "Zeigt den Glitzereffekt auf aufhebbaren Quest-Gegenständen und Beute. Dafür schaltet Emberstone die Umriss-Darstellung (Grafikeinstellungen) aus - sonst zeigt das Spiel den Effekt nicht. Deine vorherigen Werte werden gespeichert und beim Ausschalten wiederhergestellt. Im Kampf wird nichts geändert, sondern direkt danach.",
    },
    OPT_SPARKLE_HERBS_LABEL = { enUS = "Herbs", deDE = "Kräuter" },
    OPT_SPARKLE_HERBS_TOOLTIP = {
        enUS = "Herbs sparkle when you get close: faint while not yet usable (usually out of range), bright in range, grey if your character lacks Herbalism or the skill is too low (see Extras).",
        deDE = "Kräuter glitzern beim Näherkommen: schwach, solange sie noch nicht nutzbar sind (meist außer Reichweite), hell in Reichweite, grau, wenn deinem Charakter Kräuterkunde fehlt oder die Stufe noch zu niedrig ist (siehe Extras).",
    },
    OPT_SPARKLE_ORE_LABEL = { enUS = "Ore veins", deDE = "Erzadern" },
    OPT_SPARKLE_ORE_TOOLTIP = {
        enUS = "Ore veins sparkle when you get close: faint while not yet usable (usually out of range), bright in range, grey if your character lacks Mining or the skill is too low (see Extras).",
        deDE = "Erzadern glitzern beim Näherkommen: schwach, solange sie noch nicht nutzbar sind (meist außer Reichweite), hell in Reichweite, grau, wenn deinem Charakter Bergbau fehlt oder die Stufe noch zu niedrig ist (siehe Extras).",
    },
    OPT_SPARKLE_QUESTOBJ_LABEL = { enUS = "Quest objects", deDE = "Questobjekte" },
    OPT_SPARKLE_QUESTOBJ_TOOLTIP = {
        enUS = "Objects that belong to one of your active quests sparkle when you get close.",
        deDE = "Objekte, die zu einer deiner aktiven Quests gehören, glitzern beim Näherkommen.",
    },
    OPT_SPARKLE_SKIN_LABEL = { enUS = "Skinning", deDE = "Kürschnern" },
    OPT_SPARKLE_SKIN_TOOLTIP = {
        enUS = "While a skinnable corpse is selected for interaction, a claw glow pulses next to your character (to the right of the screen centre) - not on the corpse itself: corpses have no nameplate, so their position on screen is not available to addons. Only skinnable corpses (a corpse with loot counts once it has been looted). Faint while not yet usable (out of range or skill too low), bright in range, grey if your character lacks Skinning. Off during combat.",
        deDE = "Solange eine häutbare Leiche zur Interaktion ausgewählt ist, pulsiert ein Krallen-Leuchten neben deinem Charakter (rechts von der Bildschirmmitte) – nicht an der Leiche selbst: Leichen haben keine Namensplakette, ihre Lage auf dem Bildschirm ist für Addons nicht abfragbar. Nur häutbare Leichen (eine Leiche mit Beute zählt, sobald sie geplündert ist). Schwach, solange noch nicht nutzbar (außer Reichweite oder Stufe zu niedrig), hell in Reichweite, grau, wenn deinem Charakter Kürschnerei fehlt. Im Kampf aus.",
    },
    OPT_SPARKLE_CHEST_LABEL = { enUS = "Chests", deDE = "Truhen" },
    OPT_SPARKLE_CHEST_TOOLTIP = {
        enUS = "Chests in the world sparkle when you get close (recognised by their name, e.g. \"Battered Chest\"). Faint out of range, bright in range.",
        deDE = "Truhen in der Welt glitzern beim Näherkommen (am Namen erkannt, z. B. „Ramponierte Truhe“). Schwach außer Reichweite, hell in Reichweite.",
    },
    OPT_SPARKLE_RARE_LABEL = { enUS = "Golden glow on rare nodes", deDE = "Goldener Schein bei Seltenem" },
    OPT_SPARKLE_RARE_TOOLTIP = {
        enUS = "Rare herbs and ore get an extra large golden glow: Black Lotus, Silver, Gold, Truesilver, Dark Iron and Rich Thorium.",
        deDE = "Seltene Kräuter und Erze bekommen zusätzlich einen großen goldenen Schein: Schwarzer Lotus, Silber, Gold, Echtsilber, Dunkeleisen und reiches Thorium.",
    },
    OPT_SPARKLE_SKILLGREY_LABEL = { enUS = "Grey if skill too low", deDE = "Grau bei zu niedriger Stufe" },
    OPT_SPARKLE_SKILLGREY_TOOLTIP = {
        enUS = "Herbs and ore glow grey if your Herbalism or Mining skill is still too low for them (e.g. Mithril from 175). Recognised by the name; unknown names are not checked.",
        deDE = "Kräuter und Erze leuchten grau, wenn deine Stufe in Kräuterkunde oder Bergbau dafür noch zu niedrig ist (z. B. Mithril ab 175). Erkannt am Namen; unbekannte Namen werden nicht geprüft.",
    },
    OPT_SPARKLE_FLASH_LABEL = { enUS = "Flash when in range", deDE = "Lichtblitz in Reichweite" },
    OPT_SPARKLE_FLASH_TOOLTIP = {
        enUS = "A short flash of light as soon as the object comes into range (the glow turns from faint to bright).",
        deDE = "Ein kurzer Lichtblitz, sobald das Objekt in Reichweite kommt (das Leuchten wechselt von schwach zu hell).",
    },
    OPT_SPARKLE_SOUND_LABEL = { enUS = "Sound when in range", deDE = "Ton in Reichweite" },
    OPT_SPARKLE_SOUND_TOOLTIP = {
        enUS = "Plays a quiet sound as soon as the object comes into range. The same object at most every 30 seconds.",
        deDE = "Spielt einen leisen Ton, sobald das Objekt in Reichweite kommt. Dasselbe Objekt höchstens alle 30 Sekunden.",
    },
    OPT_SPARKLE_GATHERFADE_LABEL = { enUS = "Fade while gathering", deDE = "Beim Sammeln ausblenden" },
    OPT_SPARKLE_GATHERFADE_TOOLTIP = {
        enUS = "While you gather (or cast anything else), the glow fades back so it does not cover the object.",
        deDE = "Während du sammelst (oder etwas anderes wirkst), blendet das Leuchten aus, damit es das Objekt nicht verdeckt.",
    },
    SPARKLE_DEBUG_NODE = {
        enUS = "Emberstone sparkle object: name %s, rare %s, skill needed %s, your skill %s, skill too low %s, chests %s.",
        deDE = "Emberstone-Glitzer-Objekt: Name %s, selten %s, nötige Stufe %s, deine Stufe %s, Stufe zu niedrig %s, Truhen %s.",
    },
    OPT_SPARKLE_SOFT_HINT = {
        enUS = "Herbs, ore veins, quest objects, chests and skinning use the game's soft targeting (interaction targeting). It only ever selects one object at a time, the one in front of you. Emberstone shows a soft glow there and hides Blizzard's own floating icon; if the game then shows no marker, the icon stays and the glow appears below it. Off during combat. Your previous settings are restored once all of them are off.",
        deDE = "Kräuter, Erzadern, Questobjekte, Truhen und Kürschnern nutzen das Soft Targeting des Spiels (Interaktions-Zielauswahl). Es wählt immer nur ein Objekt gleichzeitig aus, das vor dir. Emberstone zeigt dort ein weiches Leuchten und blendet Blizzards eigenes schwebendes Symbol aus; zeigt das Spiel dann keine Markierung, bleibt es sichtbar und das Leuchten erscheint darunter. Im Kampf aus. Deine vorherigen Einstellungen kommen zurück, sobald alle aus sind.",
    },
    OPT_SPARKLE_RESTART_HINT = {
        enUS = "Note: depending on the game client, switching the quest item sparkle off (restoring the outline display) may only take full effect after restarting the game.",
        deDE = "Hinweis: Je nach Spielclient wirkt das Ausschalten des Quest-Gegenstand-Glitzerns (Umriss-Darstellung zurück) unter Umständen erst nach einem Neustart des Spiels vollständig.",
    },
    OPT_SPARKLE_CONFLICT = {
        enUS = "%s is loaded. To avoid both addons changing the same settings, Emberstone does not turn on its sparkle functions.",
        deDE = "%s ist geladen. Damit sich die Addons nicht gegenseitig die Einstellungen verstellen, schaltet Emberstone das Glitzern nicht ein.",
    },
    SPARKLE_CONFLICT = {
        enUS = "Emberstone: %s is loaded - sparkle functions stay off.",
        deDE = "Emberstone: %s ist geladen - das Glitzern bleibt aus.",
    },
    SPARKLE_AFTER_COMBAT = {
        enUS = "Emberstone: In combat - the sparkle settings will be applied right after the fight.",
        deDE = "Emberstone: Im Kampf - die Glitzer-Einstellungen werden direkt nach dem Kampf übernommen.",
    },
    SPARKLE_STATUS = {
        enUS = "Emberstone sparkles: quest items/loot %s, herbs %s, ore veins %s, quest objects %s, skinning %s, chests %s.",
        deDE = "Emberstone-Glitzern: Quest-Gegenstände/Beute %s, Kräuter %s, Erzadern %s, Questobjekte %s, Kürschnern %s, Truhen %s.",
    },
    SPARKLE_DEBUG = {
        enUS = "Emberstone sparkle test: plate unit %s, GUID type %s, game object %s, cursor %s, type %s, not usable %s, profession missing %s, plate found %s, visible plates %d.",
        deDE = "Emberstone-Glitzer-Test: Plaketten-Einheit %s, GUID-Art %s, Spielobjekt %s, Cursor %s, Art %s, nicht nutzbar %s, Beruf fehlt %s, Plakette gefunden %s, sichtbare Plaketten %d.",
    },
    SPARKLE_DEBUG_SETTINGS = {
        enUS = "Emberstone sparkle settings: herbs %s, ore veins %s, quest objects %s, skinning %s, softTargetInteract=%s, SoftTargetIconGameObject=%s, in combat %s.",
        deDE = "Emberstone-Glitzer-Einstellungen: Kräuter %s, Erzadern %s, Questobjekte %s, Kürschnern %s, softTargetInteract=%s, SoftTargetIconGameObject=%s, im Kampf %s.",
    },
    SPARKLE_DEBUG_SOFT = {
        enUS = "Emberstone softinteract (without plate): ID %s, dead %s, cursor %s, skinnable corpse %s, claw glow shown %s.",
        deDE = "Emberstone-softinteract (ohne Plakette): ID %s, tot %s, Cursor %s, häutbare Leiche %s, Krallen-Leuchten sichtbar %s.",
    },
    SPARKLE_DEBUG_MODE = {
        enUS = "Emberstone sparkle display: %s, SoftTargetNameplateSize=%s, glow colour: %s.",
        deDE = "Emberstone-Glitzer-Darstellung: %s, SoftTargetNameplateSize=%s, Leuchtfarbe: %s.",
    },
    OPT_SPARKLE_STYLE_LABEL = {
        enUS = "Glow colour for herbs, ore veins, quest objects, chests and skinning",
        deDE = "Leuchtfarbe für Kräuter, Erzadern, Questobjekte, Truhen und Kürschnern",
    },
    OPT_SPARKLE_STYLE_TOOLTIP = {
        enUS = "Click to choose this colour. The glow is bright in range, faint out of range and grey without the profession.",
        deDE = "Klicken, um diese Farbe zu wählen. Das Leuchten ist hell in Reichweite, schwach außer Reichweite und grau ohne Beruf.",
    },
    SPARKLE_STYLE_GOLD = { enUS = "Gold", deDE = "Gold" },
    SPARKLE_STYLE_GREEN = { enUS = "Green", deDE = "Grün" },
    SPARKLE_STYLE_ARCANE = { enUS = "Arcane blue", deDE = "Arkanblau" },
    SPARKLE_STYLE_WHITE = { enUS = "White", deDE = "Weiß" },
    SPARKLE_STYLE_VIOLET = { enUS = "Violet", deDE = "Violett" },
    SPARKLE_STYLE_SET = { enUS = "Emberstone: glow colour: %s.", deDE = "Emberstone: Leuchtfarbe: %s." },
    SPARKLE_STYLE_USAGE = {
        enUS = "Usage: /emberstone sparkle style gold|green|arcane|white|violet (or 1-5)",
        deDE = "Verwendung: /emberstone sparkle style gold|green|arcane|white|violet (oder 1-5)",
    },
    SPARKLE_MODE_B = { enUS = "B (glow only, Blizzard icon hidden)", deDE = "B (nur Leuchten, Blizzards Symbol ausgeblendet)" },
    SPARKLE_MODE_C = { enUS = "C (fallback: Blizzard icon stays, glow below)", deDE = "C (Rückfall: Blizzards Symbol bleibt, Leuchten darunter)" },
    SPARKLE_FALLBACK_NOTICE = {
        enUS = "Emberstone: Without Blizzard's icon the game shows no marker for objects here, so Blizzard's icon stays visible and the glow appears below it. Emberstone tries again in 10 minutes or at the next login (right away: /emberstone sparkle retry).",
        deDE = "Emberstone: Ohne Blizzards Symbol zeigt das Spiel hier keine Markierung für Objekte an. Blizzards Symbol bleibt deshalb sichtbar, das Leuchten erscheint darunter. Emberstone versucht es in 10 Minuten oder beim nächsten Login erneut (sofort: /emberstone sparkle retry).",
    },
    SPARKLE_DEBUG_FALLBACK = {
        enUS = "Emberstone fallback check: B confirmed this session %s, objects without plate %d/%d, last fallback to C: %s.%s",
        deDE = "Emberstone-Rückfall-Prüfung: B in dieser Sitzung bestätigt %s, Objekte ohne Plakette %d/%d, letzter Rückfall auf C: %s.%s",
    },
    SPARKLE_FB_NEVER = { enUS = "never", deDE = "nie" },
    SPARKLE_FB_LAST = {
        enUS = "%s, because %d objects had no plate after %d seconds (last: type %s, cursor %s)",
        deDE = "%s, weil %d Objekte nach %d Sekunden keine Plakette hatten (zuletzt: Art %s, Cursor %s)",
    },
    SPARKLE_FB_NEXT = {
        enUS = " Next try with B at %s or at the next login.",
        deDE = " Nächster Versuch mit B um %s oder beim nächsten Login.",
    },
    SPARKLE_RETRY_DONE = {
        enUS = "Emberstone: Trying again to hide Blizzard's icon.",
        deDE = "Emberstone: Neuer Versuch, Blizzards Symbol auszublenden.",
    },
    SPARKLE_STATE_ON = { enUS = "on", deDE = "an" },
    SPARKLE_STATE_OFF = { enUS = "off", deDE = "aus" },

    -- Meldung beim Levelaufstieg (ui/Meldung.lua, seit v1.19)
    TOAST_DING = { enUS = "Level-up in the guild", deDE = "Levelaufstieg in der Gilde" },
    TOAST_TEST = { enUS = "Test message", deDE = "Testmeldung" },

    -- Textfenster (GuildDing.lua)
    GZMSG_EDIT_GUILD_TITLE = { enUS = "Text for guild chat", deDE = "Text für den Gildenchat" },
    GZMSG_EDIT_GUILD_HINT = {
        enUS = "%s stands for the name, %d for the level. Both are needed, in this order.",
        deDE = "%s steht für den Namen, %d für das Level. Beide sind nötig, in dieser Reihenfolge.",
    },
    GZMSG_EDIT_WHISPER_TITLE = { enUS = "Text for the whisper", deDE = "Text zum Flüstern" },
    GZMSG_EDIT_WHISPER_HINT = { enUS = "%d stands for the level and is needed.", deDE = "%d steht für das Level und ist nötig." },
    GZPOOL_EDITOR_HINT_GUILD = {
        enUS = "One text per line. Each needs %s (name) and %d (level), in this order.",
        deDE = "Ein Text pro Zeile. Jeder braucht %s (Name) und %d (Level), in dieser Reihenfolge.",
    },
    GZPOOL_EDITOR_HINT_WHISPER = { enUS = "One text per line. Each needs %d (level).", deDE = "Ein Text pro Zeile. Jeder braucht %d (Level)." },

    -- Eintrag in den Blizzard-Einstellungen (UI.lua)
    UI_BLIZZARD_TEXT = {
        enUS = "You will find all settings in Emberstone's own window.",
        deDE = "Alle Einstellungen findest du im Fenster von Emberstone.",
    },
    UI_BLIZZARD_BUTTON = { enUS = "Open Emberstone", deDE = "Emberstone öffnen" },

    -- Fenster: Seitenleiste
    UI_GROUP_MAIN = { enUS = "Emberstone", deDE = "Emberstone" },
    UI_GROUP_SHOTS = { enUS = "Screenshots", deDE = "Screenshots" },
    UI_GROUP_GUILD = { enUS = "Guild", deDE = "Gilde" },
    UI_GROUP_GAME = { enUS = "In game", deDE = "Im Spiel" },
    UI_PAGE_OVERVIEW = { enUS = "Overview", deDE = "Übersicht" },
    UI_PAGE_GENERAL = { enUS = "General", deDE = "Allgemein" },
    UI_RAIL_ACHIEVEMENTS = { enUS = "Achievements, levels", deDE = "Erfolge & Level" },
    UI_RAIL_RARES = { enUS = "Rare enemies", deDE = "Seltene Gegner" },

    -- Fenster: Zahlen und Zeiten
    UI_DECIMAL = { enUS = ".", deDE = "," },
    UI_TODAY = { enUS = "Today", deDE = "Heute" },
    UI_YESTERDAY = { enUS = "Yesterday", deDE = "Gestern" },
    UI_NEVER = { enUS = "none yet", deDE = "noch keiner" },
    -- je vier Zeichen, beginnend mit Sonntag
    UI_WEEKDAYS = { enUS = "Sun Mon Tue Wed Thu Fri Sat ", deDE = "So  Mo  Di  Mi  Do  Fr  Sa  " },
    UI_DATE_SHORT = { enUS = "%m/%d", deDE = "%d.%m." },
    UI_DATE_YEAR = { enUS = "%m/%d/%Y", deDE = "%d.%m.%Y" },

    -- Fenster: Uebersicht
    UI_OV_SHOTS_CHAR = { enUS = "Screenshots of %s", deDE = "Screenshots von %s" },
    UI_OV_BY_EMBERSTONE = { enUS = "taken by Emberstone", deDE = "von Emberstone gemacht" },
    UI_OV_SHOTS_ALL = { enUS = "Screenshots in total", deDE = "Screenshots insgesamt" },
    UI_OV_ALL_CHARS = { enUS = "all characters", deDE = "alle Charaktere" },
    UI_OV_SHOT_LAST = { enUS = "Last screenshot", deDE = "Letzter Screenshot" },
    UI_OV_DINGS = { enUS = "Guild level-ups", deDE = "Levelaufstiege der Gilde" },
    UI_OV_7_DAYS = { enUS = "in the last 7 days", deDE = "in den letzten 7 Tagen" },
    UI_OV_LAST = { enUS = "Latest guild level-ups", deDE = "Letzte Levelaufstiege der Gilde" },
    UI_OV_LOGGED = { enUS = "%d in the log", deDE = "%d im Protokoll" },
    UI_OV_WHO = { enUS = "Who", deDE = "Wer" },
    UI_OV_LEVEL = { enUS = "Level", deDE = "Level" },
    UI_OV_WHEN = { enUS = "When", deDE = "Wann" },
    UI_OV_NONE = {
        enUS = "No level-up has been logged yet. As soon as someone in your guild levels up while you are online, it appears here.",
        deDE = "Noch ist kein Levelaufstieg im Protokoll. Sobald jemand aus deiner Gilde aufsteigt, während du online bist, steht es hier.",
    },
    UI_OV_IGNORED = { enUS = "%d names are ignored.", deDE = "%d Namen werden ignoriert." },
    UI_OV_IGNORED_ONE = { enUS = "%d name is ignored.", deDE = "%d Name wird ignoriert." },
    UI_OV_LOG_HINT = { enUS = "See more: /emberstone log", deDE = "Mehr davon: /emberstone log" },
    UI_OV_STATE = { enUS = "What is switched on?", deDE = "Was ist eingeschaltet?" },
    UI_OV_STATE_HINT = { enUS = "Click a line to open its page.", deDE = "Ein Klick auf eine Zeile öffnet die passende Seite." },
    UI_OFF = { enUS = "off", deDE = "aus" },
    UI_STATE_SHOTS = { enUS = "%d of %d events on", deDE = "%d von %d Ereignissen an" },
    UI_STATE_GUILD = { enUS = "Guild messages", deDE = "Gilden-Meldungen" },
    UI_STATE_BOTH = { enUS = "screen and chat", deDE = "Bildschirm und Chat" },
    UI_STATE_SCREEN = { enUS = "screen only", deDE = "nur Bildschirm" },
    UI_STATE_CHAT = { enUS = "chat only", deDE = "nur Chat" },
    UI_STATE_SILENT = { enUS = "on, but no message chosen", deDE = "an, aber keine Meldung gewählt" },
    UI_STATE_GZ = { enUS = "Congratulate automatically", deDE = "Automatisch gratulieren" },
    UI_STATE_GZ_GUILD = { enUS = "in guild chat", deDE = "im Gildenchat" },
    UI_STATE_GZ_WHISPER = { enUS = "by whisper", deDE = "per Flüstern" },
    UI_STATE_GZ_BOTH = { enUS = "guild chat and whisper", deDE = "Gildenchat und Flüstern" },
    UI_STATE_GZ_WAITS = { enUS = "waits: guild messages are off", deDE = "ruht: Gilden-Meldungen sind aus" },
    UI_STATE_VENDOR = { enUS = "Vendor tokens", deDE = "Tausch beim Händler" },
    UI_STATE_TOKENS = { enUS = "up to %d tokens", deDE = "bis %d Marken" },
    UI_STATE_AFK = { enUS = "%d sayings", deDE = "%d Sprüche" },
    UI_STATE_AFK_ONE = { enUS = "%d saying", deDE = "%d Spruch" },
    UI_STATE_AFK_EMPTY = { enUS = "on, but the list is empty", deDE = "an, aber die Liste ist leer" },
    UI_STATE_SPARKLE = { enUS = "%d of %d kinds on, %s", deDE = "%d von %d Arten an, %s" },
    UI_STATE_CONFLICT = { enUS = "off, %s is loaded", deDE = "aus, %s ist geladen" },

    -- Fenster: kurze Erklaerungen unter den Optionen
    UI_SHOT_LABEL = { enUS = "Take a screenshot", deDE = "Screenshot machen" },
    UI_DELAY_LABEL = { enUS = "Delay", deDE = "Wartezeit" },
    UI_T_DUPES = {
        enUS = "One picture is enough when several things happen at once, such as a boss kill and an achievement.",
        deDE = "Ein Bild reicht, wenn mehreres zugleich passiert, zum Beispiel Bosskill und Erfolg.",
    },
    UI_T_THRESHOLD = {
        enUS = "At least this much time between two automatic screenshots.",
        deDE = "So viel Zeit liegt mindestens zwischen zwei automatischen Screenshots.",
    },
    UI_T_QUALITY_ON = {
        enUS = "Lowers the image quality for automatic screenshots only. Your own are not affected.",
        deDE = "Senkt die Bildqualität nur für automatische Screenshots. Deine eigenen bleiben, wie sie sind.",
    },
    UI_T_QUALITY = {
        enUS = "0 = small file, hardly any stutter. 10 = best quality, longer stutter.",
        deDE = "0 = kleine Datei, kaum Ruckler. 10 = beste Qualität, längerer Ruckler.",
    },
    UI_T_GROUP_PHOTO = {
        enUS = "A line in your chat window that only you can see.",
        deDE = "Eine Zeile in deinem Chatfenster, die nur du siehst.",
    },
    UI_T_MINIMAP = {
        enUS = "Left click opens this window, right click shows a test message.",
        deDE = "Linksklick öffnet dieses Fenster, Rechtsklick zeigt eine Test-Meldung.",
    },
    UI_GUILD_NEWS = { enUS = "Messages", deDE = "Meldungen" },
    UI_GUILD_TEST = { enUS = "Show test message", deDE = "Test-Meldung zeigen" },
    UI_T_GUILD_ENABLED = {
        enUS = "Tells you when someone in your guild reaches a new level. When off, nothing is requested any more either.",
        deDE = "Meldet, wenn jemand aus der Gilde ein neues Level erreicht. Ausgeschaltet wird auch nichts mehr abgefragt.",
    },
    UI_T_GUILD_SCREEN = { enUS = "Shows a small window at the top centre.", deDE = "Zeigt ein kleines Fenster oben in der Mitte." },
    UI_T_GUILD_CHAT = {
        enUS = "Writes a line in your chat window that only you can see.",
        deDE = "Schreibt eine Zeile in dein Chatfenster, nur für dich sichtbar.",
    },
    UI_T_GUILD_POLL = {
        enUS = "Less often means fewer requests and slightly later messages.",
        deDE = "Seltener heißt: weniger Abfragen, etwas spätere Meldung.",
    },
    UI_GZ_GUILD = { enUS = "Congratulations in guild chat", deDE = "Glückwunsch im Gildenchat" },
    UI_GZ_WHISPER = { enUS = "Congratulations by whisper", deDE = "Glückwunsch per Flüstern" },
    UI_GZ_RANDOM = { enUS = "Use a random variant", deDE = "Zufällige Variante nutzen" },
    UI_T_GZ_GUILD = {
        enUS = "Writes your congratulations in guild chat. Can get noisy when several people level up at once.",
        deDE = "Schreibt deinen Glückwunsch in den Gildenchat. Steigen mehrere gleichzeitig auf, kann das unruhig werden.",
    },
    UI_T_GZ_WHISPER = {
        enUS = "Whispers the member directly. Not everyone likes automatic messages.",
        deDE = "Flüstert dem Mitglied direkt. Nicht jeder möchte automatische Nachrichten.",
    },
    UI_T_GZ_RANDOM_GUILD = {
        enUS = "Takes a text from your variants instead of always the same one.",
        deDE = "Nimmt einen Text aus deinen Varianten statt immer denselben.",
    },
    UI_T_GZ_RANDOM_WHISPER = { enUS = "Takes a text from your whisper variants.", deDE = "Nimmt einen Text aus deinen Flüster-Varianten." },
    UI_VENDOR_TITLE = { enUS = "Buying with tokens", deDE = "Tausch gegen Marken" },
    UI_T_TOKEN = {
        enUS = "When you right-click something at a vendor that costs a token instead of gold, Emberstone answers the question for you.\nSuch purchases often cannot be refunded. Emberstone never buys anything by itself.",
        deDE = "Klickst du beim Händler mit rechts etwas an, das eine Marke statt Gold kostet, bestätigt Emberstone die Nachfrage für dich.\nDer Tausch lässt sich oft nicht rückgängig machen. Emberstone kauft nie von selbst.",
    },
    UI_VENDOR_ASKS = { enUS = "When the game still asks", deDE = "Wann das Spiel weiter nachfragt" },
    UI_VENDOR_ASK_1 = { enUS = "The purchase costs more than your limit.", deDE = "Der Kauf kostet mehr als deine Obergrenze." },
    UI_VENDOR_ASK_2 = { enUS = "The purchase costs several things at once.", deDE = "Der Kauf kostet mehrere Dinge zugleich." },
    UI_VENDOR_ASK_3 = { enUS = "You drag the item into your bag yourself.", deDE = "Du ziehst den Gegenstand selbst in die Tasche." },
    UI_VENDOR_ASK_4 = {
        enUS = "You hold Shift, Ctrl or Alt while clicking OK in the quantity window.",
        deDE = "Du hältst beim OK im Mengenfenster Umschalt, Strg oder Alt.",
    },
    UI_T_AFK_TEST = {
        enUS = "The example appears in your chat window, nobody else sees it.",
        deDE = "Das Beispiel erscheint in deinem Chatfenster, sonst sieht es niemand.",
    },
    UI_SPARKLE_WHAT = { enUS = "What should sparkle?", deDE = "Was soll glitzern?" },
    UI_SPARKLE_EXTRAS = { enUS = "Extras", deDE = "Extras" },
    UI_SPARKLE_COLOR = { enUS = "Glow colour", deDE = "Leuchtfarbe" },
    UI_T_SP_LOOT = {
        enUS = "Turns off the outline display for this. Turning it off sometimes only takes full effect after restarting the game.",
        deDE = "Schaltet dafür die Umriss-Darstellung aus. Ausschalten wirkt manchmal erst nach einem Neustart des Spiels ganz.",
    },
    UI_T_SP_HERBS = { enUS = "Bright in range, grey without Herbalism.", deDE = "Hell in Reichweite, grau ohne Kräuterkunde." },
    UI_T_SP_ORE = { enUS = "Bright in range, grey without Mining.", deDE = "Hell in Reichweite, grau ohne Bergbau." },
    UI_T_SP_QUESTOBJ = { enUS = "Objects that belong to your active quests.", deDE = "Objekte, die zu deinen aktiven Quests gehören." },
    UI_T_SP_SKIN = {
        enUS = "Glow next to your character while a skinnable corpse is selected.",
        deDE = "Leuchten neben deinem Charakter, solange eine häutbare Leiche ausgewählt ist.",
    },
    UI_T_SP_CHEST = {
        enUS = "Recognised by name, such as \"Battered Chest\".",
        deDE = "Am Namen erkannt, zum Beispiel „Ramponierte Truhe“.",
    },
    UI_T_SP_SOFT = {
        enUS = "Herbs to chests: always the one object in front of you, off in combat.",
        deDE = "Kräuter bis Truhen: immer das eine Objekt vor dir, im Kampf aus.",
    },
    UI_T_SP_RARE = { enUS = "Such as Black Lotus or gold.", deDE = "Zum Beispiel Schwarzer Lotus oder Gold." },
    UI_T_SP_SKILLGREY = {
        enUS = "When your profession skill is not high enough yet.",
        deDE = "Wenn deine Berufsstufe noch nicht reicht.",
    },
    UI_T_SP_FLASH = {
        enUS = "A short flash as soon as you are close enough.",
        deDE = "Kurzes Aufleuchten, sobald du nah genug bist.",
    },
    UI_T_SP_SOUND = { enUS = "Quiet, at most every 30 seconds per object.", deDE = "Leise, je Objekt höchstens alle 30 Sekunden." },
    UI_T_SP_GATHERFADE = { enUS = "So the glow does not cover anything.", deDE = "Damit das Leuchten nichts verdeckt." },
}

local L = setmetatable({}, {
    __index = function(_, key)
        local entry = STRINGS[key]
        if not entry then return key end
        return entry[locale] or entry.enUS or key
    end,
})

Addon.L = L
