# NudgeLine

<p align="center">
  Een lichte, native macOS-tijdlijn aan je schermrand voor Apple Agenda en Herinneringen — met 1-klik vergaderen en geanimeerde mascottes.
</p>

<p align="center">
  <a href="README.md">English</a> | <a href="README_KR.md">한국어</a> | <a href="README_JP.md">日本語</a> | <a href="README_CN.md">简体中文</a> | <a href="README_TW.md">繁體中文</a> | <a href="README_RU.md">Русский</a> | <strong>Nederlands</strong> | <a href="README_FR.md">Français</a> | <a href="README_DE.md">Deutsch</a> | <a href="README_ES.md">Español</a> | <a href="README_IT.md">Italiano</a> | <a href="README_PT.md">Português</a> | <a href="README_TR.md">Türkçe</a>
</p>

<p align="center">
  <a href="https://nudgeline.web.app/"><img src="https://img.shields.io/badge/Website-nudgeline.web.app-0A84FF.svg" alt="Website" /></a>
  <a href="https://github.com/rareram/NudgePet-Maker"><img src="https://img.shields.io/badge/Custom%20Pets-NudgePet--Maker-FF9500.svg" alt="NudgePet-Maker" /></a>
  <a href="https://github.com/rareram/NudgeLine/releases/latest"><img src="https://img.shields.io/github/v/release/rareram/NudgeLine?label=Release&color=34C759" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/Platform-macOS%2015.0%2B%20(Sequoia)-blue.svg" alt="Platform" />
  <img src="https://img.shields.io/badge/Swift-6.0-orange.svg" alt="Swift Version" />
  <img src="https://img.shields.io/badge/Architecture-Apple%20Silicon%20%2F%20Intel-success.svg" alt="Architecture" />
  <img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="License" />
</p>

<p align="center">
  <img src="docs/images/preview_en.png" width="100%" alt="NudgeLine voorbeeld van de macOS-tijdlijn langs de schermrand met Apple Agenda-popover, herinneringsmarkering, 1-klik vergaderknop en geanimeerde mascotte" />
</p>

---

## Waarom NudgeLine?

In het 32-bits macOS-tijdperk gebruikte ik elke dag het kleine hulpprogramma [PixelScheduler](https://pixelscheduler.art-mixture.com/). Toen macOS naar 64-bits ging, stopte de ontwikkeling ervan en bleef er een leegte achter. NudgeLine is mijn moderne, native vervolg op dat idee.

Het behoudt de rustige tijdlijn langs je schermrand en voegt speelse mascottes toe die wegduiken voor je cursor, zachte seintjes voor vergaderingen, een handige minikalender en directe koppelingen met videobellen en Apple Herinneringen:

- **Rustig en nooit in de weg**: Een smalle balk van 1–10 px langs je schermrand laat in één oogopslag zien hoe je dag verloopt, zonder een agendavenster te openen. Klikken en scrollen buiten de balk gaan gewoon door naar je browser of editor.
- **In één klik naar je werk**: Stap direct in vergaderingen op 11 platforms (Google Meet, Zoom, Teams, FaceTime en meer), pak zakelijke SafeLinks automatisch uit en open taaklinks (Notion, Slack, Things, Obsidian) via nette badges.
- **Zachte seintjes en 5 mascottes**: Krijg 5–20 minuten voor een afspraak of herinnering een kort tekstwolkje (of een subtiele puls op de balk). Wolkjes verdwijnen na 5 seconden of lossen direct op als je muis nadert. Vijf ingebouwde mascottes (Lapjeskat, Jindo-hond, Witte tijger, Maanbeer en Sapsali) houden je gezelschap en zijn op elk moment te pauzeren.
- **100% native en privé**: Gebouwd met alleen SwiftUI, AppKit en EventKit—geen externe bibliotheken, ongeveer 50 MB geheugen en nul tracking. Je agenda blijft altijd op je eigen Mac.

<p align="center">
  <img src="docs/images/pet_hide_tail_peek.gif" width="130" height="171" title="Verstoppen (Kwispelende staart)" alt="Verstoppen (Kwispelende staart)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_head_peek.gif" width="130" height="171" title="Verstoppen (Glurend hoofd)" alt="Verstoppen (Glurend hoofd)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_squish.gif" width="130" height="171" title="Verdwijnen (Pletten)" alt="Verdwijnen (Pletten)" style="margin: 0 18px;" /><br>
  <em>Je mascotte duikt achter de schermrand weg zodra je cursor in de buurt komt (6 bewegingen).<br>Liever een eigen mascotte? Maak er een met <a href="https://github.com/rareram/NudgePet-Maker">NudgePet-Maker</a>.</em>
</p>

---

## Installatie en configuratie

### 1. Via Homebrew (Aanbevolen)

```bash
brew install rareram/tap/nudgeline
```

Bijwerken naar de nieuwste versie:
```bash
brew upgrade rareram/tap/nudgeline
```

---

### 2. Handmatig downloaden (.dmg)

1. Download `NudgeLine.dmg` via [GitHub Releases](https://github.com/rareram/NudgeLine/releases) en sleep `NudgeLine.app` naar uw map «Programma's» (`/Applications`).
2. Toekomstige updates kunnen met één klik worden geïnstalleerd via het menubalkicoon (**Zoek naar updates...**).

---

### 3. Beveiligings- en privacyrechten

NudgeLine is ondertekend met een Apple Developer ID-certificaat en genotariseerd door Apple. Bij de eerste start vraagt macOS alleen om standaard systeemtoestemmingen:

1. **Ondertekende en genotariseerde distributie**:
   - Officiële `.dmg`-releases zijn ondertekend met Apple Developer ID en genotariseerd door Apple, zodat u `NudgeLine.app` direct vanuit `/Applications` kunt openen zonder Gatekeeper-omweg.
2. **Toegang tot Agenda's en Herinneringen (TCC)**:
   - Verleen toegang tot **Agenda's** en **Herinneringen** wanneer hierom wordt gevraagd, zodat NudgeLine uw afspraken kan weergeven.
   - U kunt deze machtigingen op elk moment beheren via **Systeeminstellingen > Privacy en beveiliging > Agenda's / Herinneringen**.
3. **Apple Events-toestemming**:
   - Wanneer u op een afspraak klikt om deze in Apple Agenda te openen, kan macOS om toestemming vragen voor Apple Events.
4. **Volledige privacygarantie**:
   - NudgeLine bevat geen analyse- of trackingsoftware en verstuurt geen netwerktelemetrie. Uw gegevens blijven veilig op uw Mac. Lees meer in het [Privacybeleid](PRIVACY.md).

---

## Belangrijkste functies

### 1. Tijdlijnbalk aan de schermrand
- **Flexibele positie**: Plaats de balk aan de linker-, rechter- of onderrand van je scherm.
- **Meerdere beeldschermen**: Alleen op het hoofdscherm of op alle aangesloten schermen tegelijk.
- **Automatisch verbergen bij volledig scherm**: Verdwijnt vanzelf bij fullscreen video's en presentaties (ook op MacBooks met notch), met een extra optie voor schermdelen.
- **Aanpasbare dikte**: Van 1 tot 10 px, met optionele verbreding zodra je eroverheen beweegt.
- **Gedimde voorbije afspraken**: Afgelopen blokken vervagen zachtjes en krijgen hun kleur terug zodra je ze aanwijst.
- **Overlappende afspraken**: Gelijktijdige afspraken lopen vloeiend in elkaar over zonder rommelig te worden.
- **Tijdmarkeringen**: Driehoekje, ronde koepel, blokje of ringetje met optionele gloed.

### 2. Popovers en minikalender
- **Actiekaarten**: Wijs een blok aan voor titel, tijd, locatie, notities en een knop om direct mee te bellen.
- **Minikalender & toetsenbordnavigatie**: Kies een datum met de muis of pijltjestoetsen (`←/→/↑/↓`, `T` voor vandaag, `Enter` bevestigen, `⌘+Enter` openen in Agenda, `Esc` annuleren) om die dag live te bekijken voordat de balk vanzelf terugkeert naar vandaag.
- **Directe reactie & goed leesbaar**: Reageert zonder vertraging en blijft scherp in zowel de lichte als donkere modus.
- **Overzicht buiten de tijdlijn**: Vat dagactiviteiten en afspraken buiten je werktijden netjes samen (bijv. `3 buiten tijdlijn (21:00)`).

### 3. Geanimeerde mascottes en interacties
- **5 ingebouwde mascottes**: Lapjeskat, Jindo-hond, Witte tijger, Maanbeer en Sapsali (3D-stijl animaties met 16 frames).
- **Combineerbare accessoires & feestdagvlaggen**: Combineer hoofdaccessoires (Kerstmuts, Badeendje, Mini-sneeuwpop) met pootaccessoires (nationale vlaggen voor 15 landen). In de modus **Automatisch** verschijnen de kerstmuts (20–26 dec) en je lokale vlag met korte feestwolk vanzelf op nationale feestdagen.
- **Tekstwolkjes & meldingen vooraf**: Kies **Wolkje** (standaard) of **Tijdlijn** (subtiele puls) 5–20 minuten voor afspraken en herinneringen. Wolkjes blijven 5 seconden staan en lossen op zodra je cursor nadert. Met **Uitgebreid** krijg je ook gewone afspraken, herinneringen, een dagoverzicht en een extra seintje 3 minuten vooraf.
- **6 verstopbewegingen**:
  - `tailPeek`: Lichaam weg, alleen een kwispelende staart blijft zichtbaar.
  - `headPeek`: Lichaam verstopt, koppie gluurt om de hoek.
  - `pop`: Krimpt weg met een vrolijke plop.
  - `vortex`: Draait weg in een kleine draaikolk.
  - `squish`: Drukt zich plat tegen de schermrand.
  - `smoke`: Vervaagt zachtjes als een wolkje rook.
- **Deelbare eigen mascottes (`.nudgepet`)**: Importeer en exporteer `.nudgepet`-bundels in één bestand (tot 120 frames binnen 30 MB geheugenbudget, lokaal gecontroleerd in 5 beveiligingsstappen) met live slepen en fijninstelling per accessoire, eigen traktatie-emoji, geluid en verstopvoorbeeld.
- **Snooze-modus**: Klik op de tijdmarkering of tooltip om je mascotte even te laten rusten, met een rustige gloed en afteller.

> **Maak je eigen mascotte met [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)**
> Je hoeft het niet bij de 5 ingebouwde mascottes te houden. De officiële open-source companion-repository **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)** bevat een AI-agent-skill en packager waarmee iedereen in enkele minuten een eigen huisdier of personage omzet in een kant-en-klare, deelbare `.nudgepet`-bundel.

### 4. Apple Herinneringen op de tijdlijn
- **Tijdgebonden markeringen**: Herinneringen van vandaag met een vaste tijd staan precies op de juiste plek op de balk.
- **Twee markerstijlen**:
  - **SF Symbols**: Vlag, ruit, hart of ster in de kleur van je lijst.
  - **Traktaties**: Vis voor de kat, bot voor de Jindo-hond en Sapsali, vlees voor de tijger, honingpot voor de Maanbeer.
- **Direct afvinken**: Vink taken af vanuit de popover zonder de app Herinneringen te openen.

---

## Ondersteunde integraties

### 1. Videovergaderingen (11 platforms)
Deelnemen in 1 klik vanuit de popover:
- **Zakelijk en wereldwijd**: Google Meet, Zoom, Microsoft Teams, Apple FaceTime, Cisco Webex, Amazon Chime.
- **Samenwerking en community**: Discord, Lark, Whereby, Jitsi Meet.
- **Regionaal**: Naver Whale ON.
- **Veilige links**: Automatisch ontkoppelen van Microsoft Defender SafeLinks en Google Redirects met directe schema-start voor Teams (`msteams://`) en FaceTime (`facetime://`).

### 2. Productiviteits-apps (10 apps + web)
Herkenbare badges voor taak- en project-URL's in notities en herinneringen:
- **Notities en taakbeheer**: Notion (`notion://`), Slack (`slack://`), Things 3 (`things://`), Obsidian (`obsidian://`), Bear (`bear://`), Linear (`linear://`), Figma (`figma://`).
- **Apple-systeemapps**: Mail (`message://`), Notities (`notes://`), Herinneringen (`x-apple-reminderkit://`).
- **Webbestemmingen**: Duidelijke domeinbadges voor standaard internetlinks.
- **Drietraps beveiligingsfilter**: Blokkeert onveilige schema's (`file`, `javascript`, etc.) en toont een bevestigingsdialoog met de volledige URL voordat niet-geverifieerde externe app-schema's worden geopend.

### 3. Kaartendiensten (5 diensten)
Locaties openen in uw voorkeursdienst: Apple Maps, Google Maps, OpenStreetMap (plus Naver Map en Kakao Map in het Koreaans).

---

## Snelkoppelingen, Focus-filters & globale sneltoetsen

- **Startgids in 3 stappen**: Begeleidt je bij eerste start door machtigingen, balkpositie en mascottekeuze (altijd opnieuw te openen via **Instellingen > Algemeen**).
- **macOS Focus-filters**: Verbergt tijdlijn of mascotte automatisch per Focus-modus zonder je standaardinstellingen te overschrijven.
- **Globale sneltoetsen & URL-schema**: Koppel systeemwijde sneltoetsen voor minikalender, mascotte tonen/verbergen, snooze en vernieuwen, of automatiseer via `nudgeline://` (`refresh`, `toggle-pet`, `snooze`, `calendar`, `settings`).
- **macOS Opdrachten (AppIntents)**: `Refresh Schedule`, `Toggle Mascot`, `Snooze Mascot` en `Open Mini Calendar`.

---

## Vereisten en bouwen

### Systeemvereisten
- macOS 15.0+ (Sequoia)
- Apple Silicon of Intel Mac

### Bouwen vanuit broncode

```bash
# 1. Repository klonen
git clone https://github.com/rareram/NudgeLine.git
cd NudgeLine

# 2. Lokale ontwikkelingsversie bouwen
./scripts/build_app.sh
open "build/NudgeLine (Dev).app"

# Of officiële productieversie bouwen
./scripts/build_app.sh --release
open "build/NudgeLine.app"
```

### Unittests uitvoeren

Voer de volledige geautomatiseerde testsuite uit (83 tests verdeeld over 12 suites) voor lokalisatie, herinneringen, afspraaksegmentatie, wolkjes, fullscreen-detectie en beveiligingsfilters:

```bash
./scripts/run_tests.sh
```

---

## Projectarchitectuur

```
NudgeLine/
├── Sources/NudgeLine/
│   ├── Models/         # CalendarEvent, ReminderItem, AppSettings
│   ├── Services/       # CalendarService, ReminderService, Localization, UpdateService
│   └── Views/          # OverlayPanel, PopoverPanel, TimelineBarView, Settings/
├── Tests/NudgeLineTests/ # Swift Testing unittests
└── scripts/            # Verpakkingsscripts, DMG-maker, testrunners en git-hooks
```

---

## Lokalisatie (Localization)

NudgeLine ondersteunt 13 officiële talen conform de Apple macOS HIG-standaarden:
- **Systeemstandaard** (volgt de taal van uw macOS)
- **Nederlands**
- **English** (Engels)
- **한국어** (Koreaans)
- **日本語** (Japans)
- **简体中文** (Vereenvoudigd Chinees)
- **繁體中文** (Traditioneel Chinees)
- **Русский** (Russisch)
- **Français** (Frans)
- **Deutsch** (Duits)
- **Español** (Spaans)
- **Italiano** (Italiaans)
- **Português** (Portugees)
- **Türkçe** (Turks)
En een geheime verborgen taal die op speciale momenten of via verborgen interacties ontdekt kan worden.

U kunt de weergavetaal op elk moment wijzigen via **Instellingen > Algemeen > Taal**.

---

## Veelgestelde vragen (FAQ)

**Werkt NudgeLine met Google Agenda, Outlook of iCloud?**
Ja. NudgeLine leest direct uit macOS Agenda (EventKit), dus elk **iCloud-, Google Calendar-, Outlook- of Exchange-account** dat aan je macOS Systeeminstellingen is gekoppeld verschijnt vanzelf — zonder extra inloggen.

**Zit de balk in de weg bij fullscreen video's of schermdelen?**
Nee. Klikken en scrollen buiten de balk gaan gewoon door naar je apps, en bij fullscreen video's, presentaties (ook op MacBooks met notch) en schermdelen verbergt NudgeLine zich automatisch.

**Verlaat mijn agenda ooit mijn Mac?**
Nooit. Alle afspraken en herinneringen blijven strikt in het lokale geheugen van je Mac, zonder tracking of telemetrie. Zie [PRIVACY.md](PRIVACY.md) voor details.

**Kan ik een eigen mascotte maken van mijn huisdier of personage?**
Ja. Gebruik de officiële open-source toolkit [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker) met ingebouwde AI-agent-skill en packager om zonder handmatig knip- en plakwerk eigen `.nudgepet`-bestanden te maken en te delen.

---

## Credits en licentie

- Geïnspireerd op het concept van PixelScheduler (2014-2015) door Andreas Katzian & ARTMIXTURE.
- Licentie: [MIT License](LICENSE).
- Auteursrecht: (c) 2026 rareram. Alle rechten voorbehouden.
