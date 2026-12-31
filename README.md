![Emberstone](bilder/titel.png)

# Emberstone

**Automatische Screenshots, Glückwünsche für die Gilde und leuchtende Kräuter, für World of Warcraft: Forever und Retail.**
*Automatic screenshots, guild congratulations and glowing herbs, for World of Warcraft: Forever and Retail.*

[Herunterladen / Download](../../releases/latest) · [Was ist neu / Changelog](CHANGELOG.md) · [Fehler melden / Report a bug](../../issues) · [English](#english)

> Version **1.19**. Die Bilder vom Fenster zeigen erfundene Beispieldaten. / The window pictures show made-up sample data.

![Eine Blume glitzert grün im Wald](bilder/glitzern-im-spiel-1.jpg)

## Was es kann

![Übersicht](bilder/uebersicht.png)

- **Screenshots von selbst:** bei Levelaufstiegen, Bossen, Erfolgen, seltenen Gegnern, Weltbossen und gewonnenen Kämpfen. Jedes Ereignis einzeln schaltbar.
- **Glückwünsche:** Steigt jemand in der Gilde auf, siehst du eine kleine Meldung. Auf Wunsch gratuliert Emberstone im Gildenchat, mit einem zufälligen Spruch aus deiner eigenen Liste.
- **AFK-Sprüche:** Wer dich anflüstert, bekommt statt „AFK“ zum Beispiel „Ich nehme meine jährliche Dusche zu mir“.
- **Glitzern:** Quest-Gegenstände, Kräuter, Erze, Truhen und Questobjekte leuchten beim Näherkommen, in fünf Farben.
- **Händler:** bestätigt auf Wunsch die Nachfrage beim Tausch gegen Marken, bis zu einer Obergrenze. Emberstone kauft nie von selbst.

![Meldung bei einem Levelaufstieg](bilder/meldung.png)

| | |
|---|---|
| ![Glitzern](bilder/glitzern.png) | ![Für die ganze Gilde](bilder/gilde.png) |
| **Glitzern:** was leuchten soll und in welcher Farbe | **Gilde:** Meldungen und Glückwünsche |

![Dieselbe Blume aus der Sicht des Charakters](bilder/glitzern-im-spiel-2.jpg)

## Installation

1. Unter [Releases](../../releases/latest) die Datei `Emberstone.zip` herunterladen.
2. Den Ordner `Emberstone` nach `World of Warcraft/_forever_/Interface/AddOns/` entpacken, bei Retail nach `_retail_`.
3. World of Warcraft neu starten und mit `/emberstone` öffnen.

> **Wichtig:** Schalte das Glitzern in Emberstone aus, bevor du das AddOn löschst. Sonst bleiben die geänderten Grafik-Einstellungen bestehen.

<details>
<summary><b>Alle Befehle</b></summary>

| Befehl | Wirkung |
|---|---|
| `/emberstone` oder `/ding` | Fenster öffnen und schließen |
| `/emberstone minimap` | Symbol an der Minikarte ein- oder ausblenden |
| `/emberstone afk on\|off\|edit\|add\|list\|test` | AFK-Sprüche |
| `/emberstone gzmsg …` | Glückwünsche |
| `/emberstone test` | Meldung ausprobieren, nur für dich sichtbar |
| `/emberstone sparkle` | zeigt, was glitzert |
| `/emberstone sparkle style gold\|green\|arcane\|white\|violet` | Leuchtfarbe |
| `/emberstone sparkle debug` | Angaben für Fehlerberichte |

</details>

<details>
<summary><b>Gut zu wissen beim Glitzern</b></summary>

- Quest-Gegenstände glitzern ab Werk, alles andere schaltest du selbst ein.
- Damit das Spiel das Glitzern zeigt, schaltet Emberstone die Umriss-Darstellung aus. Deine alten Werte kommen beim Ausschalten zurück.
- Es leuchtet immer das eine Objekt vor dir, im Kampf gar nichts. Schwach heißt außer Reichweite, grau heißt Beruf oder Stufe fehlt.
- Beim Kürschnern leuchtet es neben deinem Charakter, weil AddOns die Lage einer Leiche nicht kennen.
- Ist *ForeverLootSparkles*, *Lueur* oder *NodeSight Sparkles* geladen, bleibt das Glitzern aus.

</details>

---

## English

![Overview](bilder/overview-english.png)

- **Screenshots by themselves:** level-ups, bosses, achievements, rares, world bosses and won fights. Each event has its own switch.
- **Congratulations:** when a guild member levels up you see a small message. If you like, Emberstone congratulates them in guild chat with a random line from your own list.
- **AFK lines:** people who whisper you get a random line instead of "AFK".
- **Sparkles:** quest items, herbs, ore, chests and quest objects glow when you get close, in five colours.
- **Vendor:** can confirm the prompt when you trade marks, up to a limit you set. Emberstone never buys anything by itself.

**Install:** download `Emberstone.zip` from [Releases](../../releases/latest), extract the folder `Emberstone` to `World of Warcraft/_forever_/Interface/AddOns/` (or `_retail_`) and restart the game. Open it with `/emberstone`.

> **Important:** turn the sparkles off in Emberstone before you delete the addon. Otherwise the changed graphics settings stay as they are.

---

## Lizenz / License

© 2026 Bobcation. All Rights Reserved, siehe / see [LICENSE](LICENSE).
Die Nutzung im Spiel ist frei, Weiterverbreitung nur mit Erlaubnis. / Free to use in game, redistribution only with permission.
