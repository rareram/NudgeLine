# NudgeLine

<p align="center">
  Eine schlanke, native macOS-Zeitleiste am Bildschirmrand für Apple Kalender &amp; Erinnerungen — mit 1-Klick-Meeting-Beitritt und animierten Begleitern.
</p>

<p align="center">
  <a href="README.md">English</a> | <a href="README_KR.md">한국어</a> | <a href="README_JP.md">日本語</a> | <a href="README_CN.md">简体中文</a> | <a href="README_TW.md">繁體中文</a> | <a href="README_RU.md">Русский</a> | <a href="README_NL.md">Nederlands</a> | <a href="README_FR.md">Français</a> | <strong>Deutsch</strong> | <a href="README_ES.md">Español</a> | <a href="README_IT.md">Italiano</a> | <a href="README_PT.md">Português</a> | <a href="README_TR.md">Türkçe</a>
</p>

<p align="center">
  <a href="https://nudgeline.web.app/"><img src="https://img.shields.io/badge/Website-nudgeline.web.app-0A84FF.svg" alt="Website" /></a>
  <a href="https://github.com/rareram/NudgePet-Maker"><img src="https://img.shields.io/badge/Custom%20Pets-NudgePet--Maker-FF9500.svg" alt="NudgePet-Maker" /></a>
  <a href="https://github.com/rareram/NudgeLine/releases/latest"><img src="https://img.shields.io/github/v/release/rareram/NudgeLine?label=Release&color=34C759" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/Platform-macOS%2015.0%2B%20(Sequoia)-blue.svg" alt="Plattform" />
  <img src="https://img.shields.io/badge/Swift-6.0-orange.svg" alt="Swift-Version" />
  <img src="https://img.shields.io/badge/Architecture-Apple%20Silicon%20%2F%20Intel-success.svg" alt="Architektur" />
  <img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="Lizenz" />
</p>

<p align="center">
  <img src="docs/images/preview_en.png" width="100%" alt="NudgeLine Vorschau der macOS-Zeitleiste am Bildschirmrand mit Apple-Kalender-Popover, Erinnerungs-Markierung, 1-Klick-Meeting-Button und animiertem Begleiter" />
</p>

---

## Warum NudgeLine?

In der 32-Bit-Zeit von macOS habe ich jeden Tag ein kleines Tool namens [PixelScheduler](https://pixelscheduler.art-mixture.com/) genutzt. Mit dem Umstieg auf 64-Bit lief es leider nicht mehr weiter, und ein echter Ersatz fehlte. NudgeLine bringt diese Idee modern und nativ zurück auf das heutige macOS.

Es behält die ruhige Zeitleiste am Bildschirmrand bei und ergänzt sie um verspielte Begleiter, die vor dem Mauszeiger abtauchen, sanfte Hinweise vor Meetings, einen praktischen Mini-Kalender sowie direkte Links zu Videoanrufen und Apple Erinnerungen:

- **Ruhig und nie im Weg**: Eine schmale 1–10 px Leiste am Bildschirmrand zeigt dir den Verlauf deines Tages, ganz ohne Kalenderfenster. Klicks und Scrollen außerhalb der Leiste gehen direkt an deine offenen Apps durch.
- **Mit einem Klick ins Meeting**: Tritt Anrufen auf 11 Plattformen (Google Meet, Zoom, Teams, FaceTime und mehr) direkt bei, löse Firmen-SafeLinks automatisch auf und öffne Aufgaben-Links (Notion, Slack, Things, Obsidian) über saubere Badges.
- **Sanfte Hinweise & 5 Begleiter**: 5–20 Minuten vor einem Termin oder einer Erinnerung meldet sich dein Begleiter mit einer kleinen Sprechblase (oder einem dezenten Leisten-Puls). Blasen verschwinden nach 5 Sekunden oder lösen sich sofort auf, wenn du mit der Maus näher kommst. Fünf integrierte Begleiter (Glückskatze, Jindo-Hund, Weißer Tiger, Mondbär und Sapsali) leisten dir Gesellschaft und lassen sich jederzeit pausieren.
- **100 % nativ & privat**: Rein mit SwiftUI, AppKit und EventKit gebaut — keine externen Abhängigkeiten, rund 50 MB Speicherbedarf und null Tracking. Deine Termine bleiben immer auf deinem Mac.

<p align="center">
  <img src="docs/images/pet_hide_tail_peek.gif" width="130" height="171" title="Verstecken (Schwanzwedeln)" alt="Verstecken (Schwanzwedeln)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_head_peek.gif" width="130" height="171" title="Verstecken (Kopf hervorlugen)" alt="Verstecken (Kopf hervorlugen)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_squish.gif" width="130" height="171" title="Verschwinden (Quetschen)" alt="Verschwinden (Quetschen)" style="margin: 0 18px;" /><br>
  <em>Dein Begleiter taucht hinter dem Bildschirmrand ab, sobald der Mauszeiger näher kommt (6 Animationen).<br>Du möchtest deinen eigenen? Gestalte individuelle Begleiter mit <a href="https://github.com/rareram/NudgePet-Maker">NudgePet-Maker</a>.</em>
</p>

---

## Installation & Einrichtung

### 1. Über Homebrew (Empfohlen)

```bash
brew install rareram/tap/nudgeline
```

So aktualisieren Sie auf die neueste Version:
```bash
brew upgrade rareram/tap/nudgeline
```

---

### 2. Direkter Download (.dmg)

1. Laden Sie `NudgeLine.dmg` von den [GitHub Releases](https://github.com/rareram/NudgeLine/releases) herunter und ziehen Sie `NudgeLine.app` in Ihren `/Applications`-Ordner.
2. Zukünftige Aktualisierungen können mit einem Klick über das Symbol in der Menüleiste installiert werden (**Nach Updates suchen…**).

---

### 3. Berechtigungen & Sicherheitshinweise

NudgeLine ist mit einem Apple Developer ID-Zertifikat signiert und von Apple beglaubigt (notarized). Beim ersten Start fordert macOS daher nur Standard-Systemberechtigungen an:

1. **Signierte & beglaubigte Verteilung**:
   - Offizielle `.dmg`-Releases sind mit Apple Developer ID signiert und von Apple beglaubigt, sodass Sie `NudgeLine.app` direkt aus `/Applications` ohne Gatekeeper-Umgehung öffnen können.
2. **Zugriff auf Kalender und Erinnerungen (TCC)**:
   - Gewähren Sie beim Aufruf Zugriff auf **Kalender** und **Erinnerungen**, damit NudgeLine Ihren Zeitplan darstellen kann.
   - Sie können diese Berechtigungen jederzeit unter **Systemeinstellungen > Datenschutz & Sicherheit > Kalender / Erinnerungen** anpassen.
3. **Apple Events-Berechtigung**:
   - Wenn Sie auf ein Ereignis klicken, um die Apple Kalender-App an diesem Tag zu öffnen, bittet macOS möglicherweise um die Berechtigung für Apple Events.
4. **Keine Telemetrie garantiert**:
   - NudgeLine enthält **keinerlei Analyse-, Tracking- oder Netzwerk-Telemetriedienste**. Ihre Daten bleiben ausschließlich auf Ihrem Mac geschützt. Mehr dazu in der [Datenschutzerklärung](PRIVACY.md).

---

## Hauptfunktionen

### 1. Zeitleiste am Bildschirmrand
- **Flexible Platzierung**: Links, rechts oder am unteren Bildschirmrand verankern.
- **Mehrere Bildschirme**: Nur auf dem Hauptbildschirm oder gleichzeitig auf allen angeschlossenen Displays.
- **Automatisches Ausblenden im Vollbild**: Blendet sich bei Vollbild-Videos und Präsentationen automatisch aus (auch auf MacBooks mit Notch), plus Option zum Ausblenden bei Bildschirmfreigabe.
- **Anpassbare Breite**: Von 1 bis 10 px, auf Wunsch mit sanfter Verbreiterung beim Überfahren.
- **Vergangene Termine abblenden**: Abgeschlossene Blöcke treten sanft zurück und leuchten beim Hover wieder voll auf.
- **Überlappende Termine**: Zeitgleiche Ereignisse wechseln sanft im Cross-Fade, statt die Leiste zu überladen.
- **Zeitindikatoren**: Dreieck, Runde Kuppel, Block oder Ring mit optionalem Neon-Leuchten.

### 2. Popover & Mini-Kalender
- **Aktionskarten**: Fahre über ein Segment für Titel, Uhrzeit, Ort, Notizen und den 1-Klick-Meeting-Button.
- **Mini-Kalender & Tastatur-Vorschau**: Wähle beliebige Tage per Klick oder Pfeiltasten (`←/→/↑/↓`, `T` für heute, `Enter` bestätigen, `⌘+Enter` in Kalender öffnen, `Esc` abbrechen) für eine Live-Vorschau auf der Leiste — danach springt sie automatisch zu heute zurück.
- **Schnell & gut lesbar**: Reagiert ohne Verzögerung und bleibt im Hell- wie im Dunkelmodus klar ablesbar.
- **Termine außerhalb der Leiste**: Fasst ganztägige Termine und Ereignisse außerhalb deiner Anzeigezeit kompakt zusammen (z. B. `3 außerhalb des Zeitbereichs (21:00)`).

### 3. Animierte Begleiter & Interaktionen
- **5 integrierte Begleiter**: Glückskatze, Jindo-Hund, Weißer Tiger, Mondbär und Sapsali (3D-Stil-Animationen mit 16 Frames).
- **Kombinierbare Accessoires & Feiertags-Flaggen**: Kombiniere Kopf-Accessoires (Weihnachtsmütze, Quietscheente, Mini-Schneemann) mit Pfoten-Accessoires (Nationalflaggen für 15 Länder). Im **Automatik**-Modus erscheinen Weihnachtsmütze (20.–26. Dez.) sowie die lokale Flagge samt kurzer Feier-Sprechblase an Nationalfeiertagen ganz von selbst.
- **Sprechblasen & Vorab-Hinweise**: Wähle **Blase** (Standard) oder **Zeitleiste** (sanftes Pulsieren) 5–20 Minuten vor Terminen und Erinnerungen. Blasen bleiben 5 Sekunden sichtbar und lösen sich bei Mausnähe auf. Mit **Erweitert** kommen alle Termine, reguläre Erinnerungen, eine Tagesübersicht und ein Zusatzhinweis 3 Minuten vorher hinzu.
- **6 Versteck-Animationen**:
  - `tailPeek`: Körper versteckt, nur der Schwanz wedelt noch.
  - `headPeek`: Körper weg, nur der Kopf lugt neugierig hervor.
  - `pop`: Schrumpft mit einem kleinen Plopp weg.
  - `vortex`: Dreht sich wie ein kleiner Wirbel weg.
  - `squish`: Drückt sich flach gegen den Rand.
  - `smoke`: Löst sich sanft wie Rauch auf.
- **Teilbare eigene Begleiter (`.nudgepet`)**: Importiere und exportiere kompakte `.nudgepet`-Pakete (bis zu 120 Frames innerhalb von 30 MB Speicherbudget, 5-stufig lokal geprüft) mit Drag-&-Stepper-Positionierung je Accessoire, eigenem Leckerli-Emoji, Laut und Versteck-Vorschau.
- **Schlummermodus (Snooze)**: Ein Klick auf den Zeitindikator oder Tooltip lässt den Begleiter kurz pausieren — mit sanftem Leuchten und Countdown.

> **Eigene Begleiter erstellen mit [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)**
> Du bist nicht auf die 5 integrierten Begleiter beschränkt. Das offizielle Open-Source-Begleitrepository **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)** enthält einen KI-Agenten-Skill und einen Packager, mit dem jeder sein Haustier oder eine eigene Figur in wenigen Minuten als direkt importierbares, teilbares `.nudgepet`-Paket erstellen kann.

### 4. Apple-Erinnerungen auf der Zeitleiste
- **Genaue Markierungen**: Heutige Erinnerungen mit Uhrzeit erscheinen direkt an der passenden Stelle.
- **Zwei Stile**:
  - **SF Symbols**: Flagge, Diamant, Herz oder Stern in der Farbe deiner Liste.
  - **Leckerlis**: Fisch für die Katze, Knochen für Jindo-Hund und Sapsali, Fleisch für den Tiger, Honigtopf für den Mondbär.
- **Direkt abhaken**: Erledige Aufgaben direkt in der Karte, ohne die Erinnerungen-App zu öffnen.

---

## Unterstützte Integrationen

NudgeLine bindet Ihre täglichen Werkzeuge direkt ein:

### 1. Videokonferenz-Plattformen (11 Plattformen)
1-Klick-Start aus der Terminkarte:
- **Enterprise & Global**: Google Meet, Zoom, Microsoft Teams, Apple FaceTime, Cisco Webex, Amazon Chime.
- **Zusammenarbeit & Communities**: Discord, Lark, Whereby, Jitsi Meet.
- **Regional**: Naver Whale ON.
- **SafeLinks & Native URL-Schemata**: Entfernt automatisch Schutz-Wrapper wie Microsoft Defender SafeLinks und Google Redirects und startet Teams (`msteams://`) sowie FaceTime (`facetime://`) direkt nativ.

### 2. Produktivitäts-Apps & Smart Deep Links (10 Apps + Web)
Eigene Badges für Aufgaben- und Projekt-URLs in Notizen und Erinnerungen:
- **Produktivität & Notizen**: Notion (`notion://`), Slack (`slack://`), Things 3 (`things://`), Obsidian (`obsidian://`), Bear (`bear://`), Linear (`linear://`), Figma (`figma://`).
- **Apple-System-Apps**: Apple Mail (`message://`), Apple Notizen (`notes://`), Apple Erinnerungen (`x-apple-reminderkit://`).
- **Webziele**: Aufgeräumte Hostnamen-Badges für Standard-Web-URLs (z. B. `github.com`, `docs.google.com`).
- **3-stufiger Sicherheitsfilter**: Blockiert riskante lokale Dateiausführungen und Skriptinjektionen (`file`, `javascript` usw.) und zeigt vor dem Öffnen nicht verifizierter externer App-Schemata einen Bestätigungsdialog mit der vollständigen URL.

### 3. Kartendienste (5 Dienste)
Öffnen Sie Veranstaltungsorte in Ihrem bevorzugten Kartendienst:
- **Unterstützte Dienste**: Apple Karten, Google Maps, OpenStreetMap (plus Naver Map und Kakao Map auf Koreanisch).
- **Einstellbar**: Legen Sie Ihren Standarddienst fest unter **Einstellungen > Allgemein > Bevorzugter Kartendienst**.

---

## Kurzbefehle, Fokusfilter & globale Tastenkürzel

- **3-Schritte-Startassistent**: Führt beim ersten Start durch Berechtigungen, Leistenposition und Begleiter-Auswahl (jederzeit unter **Einstellungen > Allgemein** erneut aufrufbar).
- **macOS-Fokusfilter**: Blendet Zeitleiste oder Begleiter je Fokusmodus automatisch aus, ohne deine Grundeinstellungen zu überschreiben.
- **Globale Tastenkürzel & URL-Schema**: Belege systemweite Shortcuts für Mini-Kalender, Begleiter ein/aus, Schlummermodus und Aktualisieren oder automatisiere per `nudgeline://` (`refresh`, `toggle-pet`, `snooze`, `calendar`, `settings`).
- **Menüleisten-Steuerung & Info-Fenster**: Schnellzugriff auf Einstellungen, Aktualisierung, Update-Prüfung (mit GitHub-Versionshinweisen) und Über NudgeLine.
- **macOS-Kurzbefehle (AppIntents)**:
  - `Refresh Schedule`: Zeitplan sofort neu abfragen.
  - `Toggle Mascot`: Sichtbarkeit des Begleiters umschalten.
  - `Snooze Mascot`: Begleiter für die gewählte Dauer pausieren.
  - `Open Mini Calendar`: Mini-Kalender für die Datumsvorschau öffnen.

---

## Voraussetzungen & Kompilierung

### Voraussetzungen
- macOS 15.0+ (Sequoia)
- Apple Silicon oder Intel Mac

### Aus Quellcode kompilieren

```bash
# 1. Repository klonen
git clone https://github.com/rareram/NudgeLine.git
cd NudgeLine

# 2. Lokale Entwicklungsversion kompilieren
./scripts/build_app.sh
open "build/NudgeLine (Dev).app"

# Oder Produktions-Release erstellen
./scripts/build_app.sh --release
open "build/NudgeLine.app"
```

### Automatische Tests ausführen

Führe die gesamte Testsuite aus (83 Tests in 12 Suiten), die Lokalisierung, Erinnerungs-Parsing, Termin-Segmentierung, Sprechblasen, Vollbild-Erkennung und Sicherheitsfilter prüft:

```bash
./scripts/run_tests.sh
```

---

## Projektarchitektur

```
NudgeLine/
├── Sources/NudgeLine/
│   ├── Models/         # CalendarEvent, ReminderItem, AppSettings
│   ├── Services/       # CalendarService, ReminderService, Localization, UpdateService
│   └── Views/          # OverlayPanel, PopoverPanel, TimelineBarView, Settings/
├── Tests/NudgeLineTests/ # Unit-Testsuite mit Swift Testing
└── scripts/            # Skripte für Paketierung, DMG-Erstellung, Tests und Git-Hooks
```

---

## Lokalisierung (Localization)

NudgeLine unterstützt 13 Sprachen nativ gemäß den Apple macOS HIG-Richtlinien:
- **Systemstandard** (folgt der Systemsprache Ihres macOS)
- **Deutsch**
- **English** (Englisch)
- **한국어** (Koreanisch)
- **日本語** (Japanisch)
- **简体中文** (Vereinfachtes Chinesisch)
- **繁體中文** (Traditionelles Chinesisch)
- **Русский** (Russisch)
- **Nederlands** (Niederländisch)
- **Français** (Französisch)
- **Español** (Spanisch)
- **Italiano** (Italienisch)
- **Português** (Portugiesisch)
- **Türkçe** (Türkisch)

Sowie eine geheime Sprache, die zu besonderen Anlässen oder durch feine Interaktionen entdeckt werden kann.

Sie können die Anzeigesprache jederzeit unter **Einstellungen > Allgemein > Sprache** ändern.

---

## Häufige Fragen (FAQ)

**Funktioniert NudgeLine mit Google Kalender, Outlook oder iCloud?**
Ja. NudgeLine liest direkt aus dem macOS-Kalender (EventKit). Alle **iCloud-, Google-Calendar-, Outlook- oder Exchange-Konten**, die in den macOS-Systemeinstellungen verknüpft sind, erscheinen automatisch — ganz ohne zusätzlichen Login.

**Stört die Leiste bei Vollbild-Videos oder Bildschirmfreigabe?**
Nein. Klicks und Scrollen außerhalb der Leiste gehen direkt an deine Apps durch, und bei Vollbild-Videos, Präsentationen (auch auf MacBooks mit Notch) sowie bei der Bildschirmfreigabe blendet sich NudgeLine automatisch aus.

**Werden meine Kalenderdaten an externe Server gesendet?**
Niemals. Alle Termine und Erinnerungen bleiben rein im lokalen Arbeitsspeicher deines Mac — ohne Tracking oder Telemetrie. Details findest du in [PRIVACY.md](PRIVACY.md).

**Kann ich einen eigenen Begleiter nach meinem Haustier oder Charakter erstellen?**
Ja. Mit dem offiziellen Open-Source-Toolkit [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker) — inklusive KI-Agenten-Skill und Packager — erstellst und teilst du ohne manuelle Asset-Montage direkt einsatzbereite `.nudgepet`-Dateien.

---

## Danksagung & Lizenz

- Inspiriert durch das Konzept von PixelScheduler (2014-2015) von Andreas Katzian & ARTMIXTURE.
- Lizenz: [MIT-Lizenz](LICENSE).
- Urheberrecht: (c) 2026 rareram. Alle Rechte vorbehalten.
