# NudgeLine

<p align="center">
  Una barra timeline nativa e leggera sul bordo dello schermo macOS per Apple Calendario e Promemoria — con accesso 1-clic alle riunioni e mascotte animate.
</p>

<p align="center">
  <a href="README.md">English</a> | <a href="README_KR.md">한국어</a> | <a href="README_JP.md">日本語</a> | <a href="README_CN.md">简体中文</a> | <a href="README_TW.md">繁體中文</a> | <a href="README_RU.md">Русский</a> | <a href="README_NL.md">Nederlands</a> | <a href="README_FR.md">Français</a> | <a href="README_DE.md">Deutsch</a> | <a href="README_ES.md">Español</a> | <strong>Italiano</strong> | <a href="README_PT.md">Português</a> | <a href="README_TR.md">Türkçe</a>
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
  <img src="docs/images/preview_en.png" width="100%" alt="Barra timeline sul bordo dello schermo di NudgeLine per macOS con scheda evento di Calendario Apple, indicatore Promemoria, pulsante 1-clic Microsoft Teams e mascotte animata" />
</p>

---

## Perché NudgeLine?

Ai tempi di macOS a 32-bit usavo ogni giorno una piccola utility chiamata [PixelScheduler](https://pixelscheduler.art-mixture.com/). Con il passaggio ai 64-bit ha smesso di funzionare e nulla ne ha preso davvero il posto. NudgeLine è la mia reinterpretazione moderna e nativa di quell'idea.

Mantiene la stessa timeline discreta lungo il bordo dello schermo e aggiunge mascotte che si nascondono al passaggio del cursore, avvisi gentili prima delle riunioni, un mini calendario rapido e collegamenti diretti a videochiamate e Promemoria Apple:

- **Discreta e senza interferenze**: una barra sottile da 1 a 10 px lungo il bordo dello schermo mostra il ritmo della giornata senza aprire finestre di calendario. Clic e scorrimento passano direttamente alle app sottostanti.
- **Accesso immediato al lavoro**: entra in riunione con 1 clic su 11 piattaforme (Google Meet, Zoom, Teams, FaceTime e altre), rimuove automaticamente i wrapper SafeLinks aziendali e apre i link attività (Notion, Slack, Things, Obsidian) con badge puliti.
- **Avvisi discreti**: ricevi un fumetto compatto (o un impulso sulla barra) 5–20 minuti prima di riunioni e promemoria. I fumetti svaniscono dopo 5 secondi o si dissolvono quando avvicini il cursore. Cinque mascotte integrate (Gatto calico, Cane Jindo, Tigre bianca, Orso lunare, Sapsali) indossano accessori a 3 slot e possono essere messe in pausa in qualsiasi momento.
- **100% Nativa e Privata**: sviluppata esclusivamente con SwiftUI, AppKit ed EventKit — zero dipendenze esterne, circa 50 MB di RAM e zero telemetria. I tuoi dati non lasciano mai il Mac.

<p align="center">
  <img src="docs/images/pet_hide_tail_peek.gif" width="130" height="171" title="Nascondi - Coda" alt="Nascondi - Coda" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_head_peek.gif" width="130" height="171" title="Nascondi - Testa" alt="Nascondi - Testa" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_squish.gif" width="130" height="171" title="Scompari - Squish" alt="Scompari - Squish" style="margin: 0 18px;" /><br>
  <em>La mascotte si nasconde dietro il bordo quando avvicini il cursore (6 animazioni).<br>Vuoi la tua? Crea mascotte personalizzate con <a href="https://github.com/rareram/NudgePet-Maker">NudgePet-Maker</a>.</em>
</p>

---

## Installazione e configurazione

### 1. tramite Homebrew (Consigliato)

```bash
brew install rareram/tap/nudgeline
```

Per aggiornare all'ultima versione:
```bash
brew upgrade rareram/tap/nudgeline
```

---

### 2. Download diretto (.dmg)

1. Scarica `NudgeLine.dmg` da [GitHub Releases](https://github.com/rareram/NudgeLine/releases) e trascina `NudgeLine.app` nella cartella `/Applications`.
2. Gli aggiornamenti successivi si installano con un clic dall'icona nella barra dei menu (**Verifica aggiornamenti…**).

---

### 3. Autorizzazioni e sicurezza

NudgeLine è firmato con certificato Apple Developer ID e autenticato (notarized) da Apple. Al primo avvio macOS richiede solo le autorizzazioni di sistema standard:

1. **Distribuzione firmata e autenticata**:
   - Le versioni ufficiali `.dmg` sono firmate con Apple Developer ID e autenticate da Apple: puoi aprire `NudgeLine.app` direttamente da `/Applications` senza bypassare Gatekeeper.
2. **Accesso a Calendario e Promemoria (TCC)**:
   - Alla richiesta, consenti l'accesso a **Calendario** e **Promemoria** per mostrare la tua agenda.
   - Puoi gestire i permessi in qualsiasi momento in **Impostazioni di Sistema > Privacy e sicurezza > Calendario / Promemoria**.
3. **Autorizzazione Apple Events**:
   - Cliccando un evento per aprire Calendario Apple alla data specifica, macOS può richiedere l'autorizzazione Apple Events.
4. **Garanzia zero telemetria**:
   - NudgeLine non contiene **alcuna analisi, tracciamento o telemetria di rete**. Tutto viene elaborato in memoria locale sul tuo Mac. Consulta l'[Informativa sulla privacy](PRIVACY.md).

---

## Funzionalità principali

### 1. Barra timeline sul bordo dello schermo
- **Posizionamento flessibile**: ancora la barra sul bordo sinistro, destro o inferiore dello schermo.
- **Multi-schermo**: mostra solo sullo schermo principale o su tutti i display collegati.
- **Nascondimento automatico a schermo intero**: si nasconde automaticamente durante video e presentazioni a schermo intero (inclusi MacBook con notch), con opzione dedicata per la condivisione schermo.
- **Spessore personalizzabile**: da 1 px a 10 px, con espansione opzionale al passaggio del mouse.
- **Eventi passati attenuati**: gli eventi conclusi si attenuano e tornano a colore pieno al passaggio del mouse.
- **Eventi sovrapposti**: gli impegni simultanei si alternano con dissolvenza fluida.
- **Indicatori orari**: Triangolo, Cupola, Blocco o Anello con bagliore neon opzionale.

### 2. Popover interattivi e Mini calendario
- **Schede azioni**: passa il cursore su un blocco per vedere titolo, orario, luogo, note pulite e pulsante 1-clic per la riunione.
- **Mini calendario e navigazione da tastiera**: scegli qualsiasi data passata o futura — o spostati con le frecce (`←/→/↑/↓`, `T` per oggi, `Invio` per confermare, `⌘+Invio` per aprire Calendario, `Esc` per annullare) — per vedere l'anteprima sulla timeline.
- **Contatore fuori fascia**: riepiloga eventi tutto il giorno e appuntamenti fuori dalla fascia oraria visibile.

### 3. Mascotte animate e accessori a 3 slot
- **5 mascotte integrate**: Gatto calico, Cane Jindo, Tigre bianca, Orso lunare e Sapsali (animazioni 3D a 16 fotogrammi).
- **Accessori a 3 slot**: combina accessori per la testa (Cappello di Natale, Gat coreano, Paperella, Pupazzo di neve), il viso (Occhiali da sole, Occhiali a spirale) e la zampa (bandiere di tutto il mondo e oggetti decorativi). In modalità **Auto**, si attivano automaticamente nei giorni di festa e ricorrenze nazionali.
- **Fumetti e avvisi anticipati**: scegli **Fumetto** o **Timeline** 5–20 minuti prima di eventi e promemoria, con 6 animazioni di nascondimento al passaggio del cursore e modalità pausa (Snooze).
- **Pet personalizzati condivisibili (`.nudgepet`)**: importa ed esporta pacchetti `.nudgepet` (fino a 120 frame entro 30 MB di memoria decodificata, con controllo di sicurezza locale a 5 livelli) con regolazione X/Y/angolo.

> **Crea la tua mascotte con [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)**
> Non fermarti alle 5 mascotte integrate. Il repository companion open-source ufficiale **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)** include una skill per agenti AI e un packager per trasformare il tuo animale domestico o personaggio originale in un file `.nudgepet` pronto da importare e condividere in pochi minuti.

### 4. Promemoria Apple sulla timeline
- **Indicatori precisi**: mostra i promemoria con orario direttamente sulla barra.
- **Due stili**: simboli SF (Bandiera, Rombo, Cuore, Stella) oppure snack abbinati alla mascotte.
- **Checklist interattiva**: spunta i promemoria completati direttamente dal popover.

---

## Integrazioni supportate

- **11 piattaforme di videoriunioni**: Google Meet, Zoom, Microsoft Teams, Apple FaceTime, Cisco Webex, Amazon Chime, Discord, Lark, Whereby, Jitsi Meet, Naver Whale ON (con rimozione automatica di SafeLinks).
- **10 app di produttività + Web**: Notion, Slack, Things 3, Obsidian, Bear, Linear, Figma, Apple Mail, Apple Note, Apple Promemoria, protette da filtro di sicurezza a 3 livelli.
- **Mappe**: Mappe Apple, Google Maps, OpenStreetMap (più Naver Map e Kakao Map in coreano).

---

## Comandi Rapidi, Full Immersion e Scorciatoie

- **Guida iniziale in 3 passaggi**: permessi, posizione barra e scelta mascotte.
- **Filtri Full Immersion (Focus)**: nascondi automaticamente barra o mascotte in base alla modalità Full Immersion attiva.
- **Scorciatoie globali, URL Scheme (`nudgeline://`) e Comandi Rapidi (AppIntents)**: aggiorna calendario, mostra/nascondi o metti in pausa la mascotte, apri il mini calendario e cambia mascotte direttamente da Comandi Rapidi di macOS.

---

## Requisiti e compilazione

- macOS 15.0+ (Sequoia) · Apple Silicon o Intel Mac

```bash
git clone https://github.com/rareram/NudgeLine.git
cd NudgeLine
./scripts/build_app.sh --release
open "build/NudgeLine.app"
```

### Test unitari (83 test in 12 suite)
```bash
./scripts/run_tests.sh
```

---

## Lingue supportate

NudgeLine supporta nativamente **13 lingue** secondo le linee guida macOS HIG:
- **Predefinito di sistema**
- **English**, **한국어**, **日本語**, **简体中文**, **繁體中文**, **Русский**, **Nederlands**, **Français**, **Deutsch**, **Español**, **Italiano**, **Português**, **Türkçe**

Cambia lingua in qualsiasi momento in **Impostazioni > Generali > Lingua**.

---

## FAQ

**Funziona con Google Calendar, Outlook o iCloud?**
Sì. NudgeLine legge direttamente da Calendario di macOS (EventKit): qualsiasi account iCloud, Google, Outlook o Exchange collegato nelle Impostazioni di Sistema appare automaticamente.

**Interferisce con video a schermo intero o condivisione schermo?**
No. I clic fuori dalla barra passano direttamente alle app sottostanti e la barra si nasconde automaticamente a schermo intero e durante la condivisione schermo.

**I miei dati lasciano il Mac?**
Mai. Tutto rimane nella memoria locale del tuo Mac senza analisi né tracciamento. Vedi [PRIVACY.md](PRIVACY.md).

**Posso creare una mascotte personalizzata del mio animale o personaggio?**
Sì. Usa il toolkit companion open-source ufficiale [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker), che include una skill per agenti AI e un packager per creare e condividere facilmente file `.nudgepet` senza assemblaggio manuale.

---

## Crediti e Licenza

- Ispirato a PixelScheduler (2014–2015) di Andreas Katzian & ARTMIXTURE.
- Licenza: [MIT License](LICENSE).
- Copyright: (c) 2026 rareram. Tutti i diritti riservati.
