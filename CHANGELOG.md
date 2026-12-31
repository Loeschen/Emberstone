# Changelog

## 1.19 (26.12.2026)

Emberstone hat ein eigenes Fenster im Design „Glut“, passend zu Grindkeep. Alle Funktionen, Befehle und gespeicherten Einstellungen bleiben, wie sie waren.

- Neu: eigenes Fenster mit Seitenleiste. `/emberstone`, `/ding`, das Minimap-Symbol und das Addon-Menü öffnen es, beim zweiten Mal geht es wieder zu. Es geht jetzt auch im Kampf auf. Verschieben mit der Maus, die Lage bleibt gespeichert.
- Neu: Startseite „Übersicht“ mit den Zahlen, die Emberstone schon speichert (Screenshots, letzte Levelaufstiege der Gilde, ignorierte Namen), und einem Blick darauf, was eingeschaltet ist.
- Unter jeder Option steht eine kurze Erklärung. Wo es mehr zu sagen gibt, kommt der ausführliche Text beim Drüberfahren.
- In den Blizzard-Einstellungen steht unter Emberstone nur noch ein Knopf, der das Fenster öffnet.
- Der Levelaufstieg in der Gilde erscheint als kleine Meldung oben in der Mitte statt als Schlachtzugswarnung. Steigen mehrere auf, stehen bis zu drei Meldungen untereinander, die anderen folgen. Die Zeile im Chat bleibt.
- Neuer Knopf „Test-Meldung zeigen“ auf der Seite „Für die ganze Gilde“.
- „Text bearbeiten“, „Varianten verwalten“ und „Sprüche bearbeiten“ haben dasselbe Aussehen. In langen Listen bleibt die Schreibmarke im Bild.
- `/ghskin` färbt Emberstone nicht mehr um, genau wie Grindkeep.

## 1.18 (26.12.2026)

- Neu: Optionen → Emberstone → Händler, „Tausch gegen Marken automatisch bestätigen“ (ab Werk aus). Kaufst du beim Händler per Rechtsklick etwas gegen eine Marke, bestätigt Emberstone die Nachfrage „Seid Ihr sicher …“ für dich.
  - Obergrenze „Nur bis zu so vielen Marken“ (ab Werk 25). Es zählt die Gesamtmenge des Kaufs.
  - Das Spiel fragt weiter nach, wenn der Kauf mehrere Dinge zugleich, zusätzlich Gold oder ein einzelnes, nicht stapelbares Stück kostet, wenn du den Gegenstand in die Tasche ziehst oder wenn du beim OK im Mengenfenster Umschalt, Strg oder Alt hältst.
  - Emberstone kauft nie von selbst. Alle anderen Nachfragen des Spiels bleiben unberührt.

## 1.17 (26.12.2026)

Nur Fehler behoben, keine neuen Funktionen. Einstellungen und gespeicherte Daten bleiben erhalten.

- Glitzern: In Dungeons und Schlachtzügen kam bei jeder Namensplakette ein Lua-Fehler, sobald ein Schalter für Objekte an war. Dort gibt das Spiel manche Antworten nur verdeckt heraus, Emberstone fragt jetzt vorher.
- AFK-Spruch:
  - Wer sich gleich nach dem Spruch wieder bewegt hat, wurde noch einmal AFK gesetzt.
  - Blizzards Meldung wird auch mit nummerierten Platzhaltern (`%1$s`) erkannt.
  - Bei gesperrtem Chat konnte der Spruch bis zum nächsten /reload ausfallen.
  - Klappt es nicht, steht Blizzards Meldung nicht mehr doppelt im Chat.
- Namen mit Bindestrich: Aus „Anna Schmidt-Weber“ wurde im Glückwunsch, im Protokoll und auf der Ignorierliste „Anna Schmidt“. Der Teil nach dem Bindestrich gilt jetzt nur noch als Realm, wenn er wirklich einer ist.
- Umlaute: Ignorierliste und `/emberstone log player` finden „Ödön“ auch, wenn man „ödön“ tippt.
- „Text bearbeiten“ hat ein eigenes Eingabefenster. Das bisherige von Blizzard konnte dazu führen, dass das Spiel das Abbrechen von Zaubern mit Escape sperrt. Ein ungültiger Text geht beim Drücken von Enter nicht mehr verloren.
- Start: Jeder Schritt läuft für sich. Ein kaputter gespeicherter Wert verhindert nicht mehr, dass Optionen und Befehle da sind, und wird auf den Standard gesetzt.
- Screenshots: Schlägt ein Bild fehl, kommt die eigene Bildqualität trotzdem zurück, und das Bild zählt nicht mit.
- Seltene Gegner und Weltbosse: Sind beide Haken aus (ab Werk), wird bei Lebenspunkte-Änderungen gar nichts mehr geprüft. Wer den Haken erst nach dem Kill gesetzt hat, bekam für dieses Ziel kein Bild mehr.
- Glückwünsche: Ein Fehler beim Senden hält die folgenden nicht mehr auf.

## 1.16 (19.12.2026)

- Fehler behoben: Emberstone hat im aktuellen Client den Blizzard-Chat gestört („tainted by Emberstone“, bis zu tausende Fehler pro Sitzung, auch bei anderen Addons). Ursache war der Chat-Filter des AFK-Spruchs, der immer aktiv war, auch wenn der AFK-Spruch aus ist. Der Filter ist entfernt. Folge: Beim eigenen AFK-Spruch sieht man jetzt kurz auch Blizzards Standardmeldung.

## 1.15 (05.11.2026)

- Glitzern: Kräuter, Erzadern und Questobjekte werden jetzt auch seitlich (180° statt nur direkt vor dem Charakter) und etwas weiter weg ausgewählt. Emberstone stellt dafür die Zielauswahl-Werte „SoftTargetInteractArc“ und „SoftTargetInteractRange“ ein, nur wenn der Client sie kennt. Die vorherigen Werte kommen zurück, sobald alle Glitzer-Schalter für Objekte aus sind.

## 1.14 (04.11.2026)

- Glitzern besser (Ideen aus dem Addon NodeSight Sparkles, Code komplett selbst geschrieben):
  - Seltene Kräuter und Erze (Schwarzer Lotus, Silber, Gold, Echtsilber, Dunkeleisen, reiches Thorium) bekommen zusätzlich einen großen goldenen Schein (ab Werk an).
  - Grau jetzt auch, wenn die Stufe in Kräuterkunde oder Bergbau für dieses Kraut oder Erz noch zu niedrig ist (ab Werk an). Erkannt am Namen, deutsch und englisch; unbekannte Namen werden nicht geprüft.
  - Kurzer Lichtblitz, sobald ein Objekt in Reichweite kommt (ab Werk an), auf Wunsch mit leisem Ton (ab Werk aus, dasselbe Objekt höchstens alle 30 Sekunden).
  - Neu: Truhen als eigene Art (ab Werk aus), am Namen erkannt.
  - Während des Sammelns (oder eines anderen Zaubers) blendet das Leuchten aus (ab Werk an).
  - Ist NodeSight Sparkles geladen, schaltet Emberstone das Glitzern nicht ein (wie bei ForeverLootSparkles und Lueur).
  - Optionen → Glitzern: Truhen-Schalter und eine zweite Spalte „Extras“. `/emberstone sparkle debug` zeigt Name, „selten“, nötige und eigene Stufe.
- Tests ergänzt.

## 1.13 (12.10.2026)

- Neu: Glitzern (Optionen → Emberstone → Glitzern).
  - Quest-Gegenstände und Beute glitzern (ab Werk an). Emberstone schaltet dafür die Umriss-Darstellung aus und setzt die Werte beim Login, nach Grafikänderungen und nach einem Grafik-Neustart erneut. Im Kampf wird nichts geändert, sondern direkt danach. Beim Ausschalten kommen die vorherigen Werte zurück.
  - Kräuter, Erzadern und Questobjekte glitzern beim Näherkommen (ab Werk aus, drei Schalter). Eigene Glitzer-Grafik, schwach außer Reichweite, hell in Reichweite, grau ohne passenden Beruf. Über das Soft Targeting des Spiels, im Kampf aus. Die vorherigen Zielauswahl-Einstellungen kommen zurück, sobald alle drei Schalter aus sind.
  - Ist ForeverLootSparkles oder Lueur geladen, bleibt das Glitzern aus; die Optionen zeigen einen Hinweis.
- Neu: Kürschnern (ab Werk aus): Solange eine häutbare Leiche ausgewählt ist, pulsiert ein Krallen-Leuchten in der gewählten Farbe neben dem eigenen Charakter (rechts von der Bildschirmmitte). Nicht an der Leiche selbst, weil Leichen auf Forever keine Namensplakette haben und ihre Bildschirmposition für Addons nicht abfragbar ist. Grau ohne Kürschnerei, im Kampf aus, keine Töne. Normale plünderbare Leichen zeigen nichts. Blizzards Plaketten werden dabei nicht verändert.
- Behoben (Forever-Test): Der Rückfall auf Blizzards Symbol (Darstellung C) wurde schon durch ein einziges Objekt ohne Markierung ausgelöst (z. B. Deko-Objekte oder Objekte außerhalb des Bildes) und blieb dauerhaft. Jetzt erst nach drei verschiedenen Kräutern/Erzadern/Questobjekten ohne Markierung, nie in den ersten Sekunden nach dem Laden und nie, wenn es in der Sitzung schon funktioniert hat. Neuer Versuch nach 10 Minuten und bei jedem Login. `/emberstone sparkle debug` zeigt Zeitpunkt und Grund des letzten Rückfalls.
- Neu: `/emberstone sparkle` (Status) und `/emberstone sparkle debug` (Erkennung am ausgewählten Objekt).
- Behoben (Forever-Test): Kräuter und Erzadern wurden nicht erkannt, weil das Spiel ausgewählte Spielobjekte nicht als „vorhanden“ meldet. Emberstone findet das Objekt jetzt wie Blizzards eigene Anzeige über dessen Namensplakette. `/emberstone sparkle debug` zeigt dazu mehr Angaben.
- Neues Aussehen (Forever-Test): ein einzelnes, großes, weich pulsierendes Leuchten (heller Kern, weicher Schein, feine Lichtstrahlen, additiv überblendet), tiefer am Objekt. Fünf Farben zur Auswahl unter Optionen → Glitzern (mit pulsierender Vorschau) oder per `/emberstone sparkle style`: Gold (Standard), Grün, Arkanblau, Weiß, Violett. Grafiken selbst erstellt; hell, schwach und grau gelten für alle Farben.
- Blizzards schwebendes Symbol wird ausgeblendet (`SoftTargetNameplateSize` 0, alter Wert gespeichert). Legt das Spiel ohne Symbol keine Markierung an, stellt Emberstone den alten Wert selbst wieder her, zeigt die Funken unter dem Symbol und meldet das einmal im Chat. `/emberstone sparkle debug` zeigt, welche Darstellung aktiv ist, `/emberstone sparkle retry` versucht es erneut.
- Konsolenvariablen, die der Client nicht kennt, werden übersprungen.
- Tests ergänzt; ein Test aus 1.12 hing von der Uhrzeit ab und ist jetzt stabil.

## 1.12

- Neu: Minimap-Symbol. Linksklick öffnet die Optionen, Rechtsklick zeigt eine Test-Benachrichtigung, Ziehen verschiebt das Symbol.
- Ausblendbar unter Optionen → Sonstiges („Minimap-Symbol anzeigen“) oder mit `/emberstone minimap`.
- Emberstone erscheint zusätzlich im Addon-Menü an der Minimap (Addon Compartment).
- `/emberstone minimap` versteht jetzt auch `on`/`show` und `off`/`hide`; ohne Zusatz wird weiter umgeschaltet.
- Im Kampf öffnen Minimap-Symbol, Addon-Menü und `/emberstone` die Optionen nicht mehr, sondern zeigen einen Hinweis (Blizzard schränkt das Öffnen des Optionsfensters ein).
- Gilden-Bildschirmmeldung nutzt jetzt `RaidWarningUtil.AddMessage`; das veraltete `RaidNotice_AddMessage` nur noch als Rückfall. Vorher konnte die Meldung ohne Hinweis ausbleiben.
- Namen mit Bindestrich (z. B. „Anne-Marie Schmidt“) werden nicht mehr beim ersten Bindestrich abgeschnitten. Abgeschnitten wird nur noch ein Realm-Anhang am Ende.
- Ignorierliste und Protokollsuche: Leerzeichen am Anfang und Ende werden entfernt.
- Deutsche Texte einheitlich mit echten Umlauten (ä, ö, ü, ß). Eigene gespeicherte Texte bleiben unverändert.
- Das Minimap-Symbol wird über den Addon-Namen gefunden statt über einen festen Ordnerpfad; Fehler beim Aufbau landen im normalen Fehlerfenster statt still zu verschwinden.
- Neu: automatische Tests (Lua 5.1 mit nachgebauter WoW-API) unter `tests/`.

## 1.11

- Neu: Eigener AFK-Text. Wer dich anflüstert, während du AFK bist, bekommt einen zufälligen Spruch aus deiner Liste statt „AFK“ (`/emberstone afk`). Standardmäßig aus.
- Der Listen-Editor der Glückwunsch-Sprüche wird jetzt auch für die AFK-Sprüche verwendet.
- Eigene Einstellungsseite „AFK-Text“.

## 1.9 – 1.10

- Screenshots bei Meilensteinen, Gilden-Glückwünsche, Unterstützung für WoW Forever und Retail.
