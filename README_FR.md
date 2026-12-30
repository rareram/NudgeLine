# NudgeLine

<p align="center">
  Une barre de chronologie macOS légère et native au bord de l'écran pour Calendrier et Rappels Apple — avec accès aux réunions en 1 clic et compagnons animés.
</p>

<p align="center">
  <a href="README.md">English</a> | <a href="README_KR.md">한국어</a> | <a href="README_JP.md">日本語</a> | <a href="README_CN.md">简体中文</a> | <a href="README_TW.md">繁體中文</a> | <a href="README_RU.md">Русский</a> | <a href="README_NL.md">Nederlands</a> | <strong>Français</strong> | <a href="README_DE.md">Deutsch</a> | <a href="README_ES.md">Español</a> | <a href="README_IT.md">Italiano</a> | <a href="README_PT.md">Português</a> | <a href="README_TR.md">Türkçe</a>
</p>

<p align="center">
  <a href="https://nudgeline.web.app/"><img src="https://img.shields.io/badge/Website-nudgeline.web.app-0A84FF.svg" alt="Website" /></a>
  <a href="https://github.com/rareram/NudgePet-Maker"><img src="https://img.shields.io/badge/Custom%20Pets-NudgePet--Maker-FF9500.svg" alt="NudgePet-Maker" /></a>
  <a href="https://github.com/rareram/NudgeLine/releases/latest"><img src="https://img.shields.io/github/v/release/rareram/NudgeLine?label=Release&color=34C759" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/Platform-macOS%2015.0%2B%20(Sequoia)-blue.svg" alt="Plateforme" />
  <img src="https://img.shields.io/badge/Swift-6.0-orange.svg" alt="Version de Swift" />
  <img src="https://img.shields.io/badge/Architecture-Apple%20Silicon%20%2F%20Intel-success.svg" alt="Architecture" />
  <img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="Licence" />
</p>

<p align="center">
  <img src="docs/images/preview_en.png" width="100%" alt="Aperçu de NudgeLine : barre de chronologie au bord de l'écran macOS avec carte Calendrier Apple, marqueur Rappels, bouton de réunion en 1 clic et compagnon animé" />
</p>

---

## Pourquoi NudgeLine ?

À l'époque de macOS 32 bits, j'utilisais tous les jours un petit utilitaire appelé [PixelScheduler](https://pixelscheduler.art-mixture.com/). Quand macOS est passé au 64 bits, il a cessé d'exister, et rien ne l'a vraiment remplacé. NudgeLine en reprend l'esprit pour le macOS d'aujourd'hui.

On retrouve cette fine ligne de temps posée au bord de l'écran, enrichie de petits compagnons qui se cachent à l'approche du curseur, de rappels tout en douceur avant vos réunions, d'un mini-calendrier et d'accès directs à vos visioconférences et Rappels Apple :

- **Discret et jamais dans vos pattes** : Une fine barre de 1 à 10 px longe le bord de l'écran pour suivre le rythme de votre journée sans ouvrir Calendrier. En dehors de la barre, vos clics et défilements passent directement à vos fenêtres actives.
- **Accès en un clic** : Rejoignez vos appels sur 11 plateformes (Google Meet, Zoom, Teams, FaceTime, etc.), nettoyez automatiquement les liens SafeLinks d'entreprise et ouvrez vos tâches (Notion, Slack, Things, Obsidian) via de jolis badges natifs.
- **Rappels doux et 5 compagnons** : 5 à 20 minutes avant une réunion ou un rappel, votre compagnon affiche une petite bulle (ou la barre pulse doucement). La bulle s'efface après 5 secondes ou se dissipe dès que la souris approche. Cinq mascottes intégrées (Chat calico, Chien Jindo, Tigre blanc, Ours lune et Sapsali) vous accompagnent et peuvent être mises en pause à tout moment.
- **100 % natif et privé** : Développé uniquement avec SwiftUI, AppKit et EventKit — aucune dépendance externe, environ 50 Mo en mémoire et zéro télémétrie. Votre emploi du temps ne quitte jamais votre Mac.

<p align="center">
  <img src="docs/images/pet_hide_tail_peek.gif" width="130" height="171" title="Se cacher (Queue remuante)" alt="Se cacher (Queue remuante)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_head_peek.gif" width="130" height="171" title="Se cacher (Tête curieuse)" alt="Se cacher (Tête curieuse)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_squish.gif" width="130" height="171" title="Disparaître (Écrasé)" alt="Disparaître (Écrasé)" style="margin: 0 18px;" /><br>
  <em>Votre compagnon se glisse derrière le bord de l'écran dès que votre curseur s'approche (6 animations).<br>Envie du vôtre ? Créez vos propres mascottes avec <a href="https://github.com/rareram/NudgePet-Maker">NudgePet-Maker</a>.</em>
</p>

---

## Installation & Configuration

### 1. Via Homebrew (Recommandé)

```bash
brew install rareram/tap/nudgeline
```

Pour mettre à jour vers la dernière version :
```bash
brew upgrade rareram/tap/nudgeline
```

---

### 2. Téléchargement direct (.dmg)

1. Téléchargez `NudgeLine.dmg` depuis la page des [GitHub Releases](https://github.com/rareram/NudgeLine/releases) et glissez `NudgeLine.app` dans votre dossier `/Applications`.
2. Les mises à jour ultérieures peuvent être installées en un clic depuis l'icône de la barre des menus (**Rechercher les mises à jour…**).

---

### 3. Autorisations et avis de sécurité

NudgeLine est signé avec un certificat Apple Developer ID et notarisé par Apple. Au premier lancement, macOS demande uniquement les autorisations système standard :

1. **Distribution signée et notarisée** :
   - Les versions officielles `.dmg` sont signées avec Apple Developer ID et notarisées par Apple ; vous pouvez donc ouvrir `NudgeLine.app` directement depuis `/Applications` sans contournement Gatekeeper.
2. **Accès aux Calendriers et Rappels (TCC)** :
   - Lors de l'invite, accordez l'accès aux **Calendriers** et aux **Rappels** pour permettre à NudgeLine d'afficher votre emploi du temps.
   - Vous pouvez modifier ces autorisations à tout moment dans **Réglages Système > Confidentialité et sécurité > Calendriers / Rappels**.
3. **Autorisation Apple Events** :
   - Lors d'un clic sur un événement pour ouvrir l'application Calendrier d'Apple à cette date spécifique, macOS peut demander une autorisation Apple Events.
4. **Garantie de zéro télémétrie** :
   - NudgeLine ne contient **aucun outil d'analyse, de traçage ou de télémétrie réseau**. Vos données restent strictement confinées sur votre Mac. Consultez notre [Politique de confidentialité](PRIVACY.md).

---

## Fonctionnalités principales

### 1. Barre de chronologie au bord de l'écran
- **Placement libre** : Fixez la barre sur le bord gauche, droit ou inférieur de votre écran.
- **Multi-écrans** : Affichez-la sur l'écran principal ou sur tous vos écrans connectés.
- **Masquage auto en plein écran** : S'efface automatiquement pendant les vidéos et présentations en plein écran (MacBook avec encoche inclus), avec une option pour le partage d'écran.
- **Épaisseur ajustable** : De 1 à 10 px, avec un élargissement doux au survol.
- **Événements passés adoucis** : Les créneaux terminés s'estompent légèrement et reprennent leurs couleurs au survol.
- **Horaires superposés** : Les événements simultanés alternent en fondu croisé sans surcharger la barre.
- **Indicateurs horaires** : Triangle, Dôme arrondi, Bloc saillant ou Anneau, avec lueur néon en option.

### 2. Cartes contextuelles & Mini-calendrier
- **Cartes d'action** : Survolez un créneau pour voir le titre, l'horaire, le lieu, les notes et un bouton pour rejoindre la réunion en 1 clic.
- **Mini-calendrier & navigation au clavier** : Parcourez n'importe quelle date au clic ou aux flèches (`←/→/↑/↓`, `T` pour aujourd'hui, `Enter` valider, `⌘+Enter` ouvrir dans Calendrier, `Esc` annuler) afin d'afficher un aperçu en direct avant de revenir automatiquement à aujourd'hui.
- **Réactif et lisible** : Affichage instantané, contrasté et net en mode Clair comme en mode Sombre.
- **Compteur hors plage** : Résume les événements sur toute la journée et ceux en dehors de vos horaires affichés (ex. : `3 hors plage (21:00)`).

### 3. Mascottes animées & Interactions
- **5 mascottes intégrées** : Chat calico, Chien Jindo, Tigre blanc, Ours lune et Sapsali (animations 3D en 16 images).
- **Accessoires combinables & drapeaux de fête nationale** : Associez un accessoire de tête (Bonnet de Noël, Canard en plastique, Mini bonhomme de neige) à un accessoire de patte (drapeaux de 15 pays). En mode **Automatique**, le bonnet de Noël (20–26 déc.) et le drapeau local accompagné d'une courte bulle festive apparaissent automatiquement les jours fériés nationaux.
- **Bulles & rappels anticipés** : Choisissez **Bulle** (par défaut) ou **Chronologie** (pulsation douce) 5 à 20 minutes avant vos rendez-vous et rappels. Les bulles s'affichent 5 secondes et s'envolent en nuages quand la souris s'approche. Le **Mode détaillé** ajoute les événements courants, rappels ordinaires, un résumé matinal et un rappel 3 minutes avant.
- **6 mouvements pour se cacher** :
  - `tailPeek` : Se cache derrière le bord en remuant la queue.
  - `headPeek` : Cache son corps et passe juste la tête.
  - `pop` : Rétrécit et disparaît d'un petit pop.
  - `vortex` : Tourbillonne avant de s'éclipser.
  - `squish` : S'aplatit tout contre le bord.
  - `smoke` : S'évapore en un léger nuage de fumée.
- **Mascottes personnalisées partageables (`.nudgepet`)** : Importez et exportez des paquets `.nudgepet` autonomes (jusqu'à 120 images dans la limite de 30 Mo décodés, vérifiés par un contrôle de sécurité local en 5 étapes) avec réglage par glisser-déposer par accessoire, friandise, cri et aperçu de masquage.
- **Mode pause (Snooze)** : Cliquez sur l'indicateur d'heure ou l'infobulle pour laisser votre compagnon se reposer, avec une douce lueur et un compte à rebours.

> **Créez votre propre mascotte avec [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)**
> Ne vous limitez pas aux 5 mascottes intégrées. Le dépôt compagnon officiel open source **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)** inclut une skill d'agent IA et un outil d'empaquetage pour transformer votre animal ou personnage original en fichier `.nudgepet` prêt à importer et partager en quelques minutes.

### 4. Rappels Apple sur la chronologie
- **Marqueurs précis** : Les rappels du jour avec une heure définie apparaissent directement sur la barre.
- **Deux styles de marqueurs** :
  - **Symboles SF** : Drapeau, Diamant, Cœur ou Étoile aux couleurs de votre liste.
  - **Friandises** : Poisson pour le chat, Os pour le Chien Jindo et le Sapsali, Viande pour le tigre, Pot de miel pour l'Ours lune.
- **Validation en un clic** : Cochez vos rappels terminés depuis la carte sans même ouvrir l'app Rappels.

---

## Intégrations prises en charge

NudgeLine se connecte directement aux outils que vous utilisez au quotidien :

### 1. Plateformes de visioconférence (11 plateformes)
Lancement en 1 clic depuis la carte contextuelle :
- **Entreprise & Mondial** : Google Meet, Zoom, Microsoft Teams, Apple FaceTime, Cisco Webex, Amazon Chime.
- **Collaboration & Communautés** : Discord, Lark, Whereby, Jitsi Meet.
- **Régional** : Naver Whale ON.
- **Liens sécurisés & Schémas natifs** : Déballe automatiquement les liens Microsoft Defender SafeLinks et les redirections Google pour ouvrir l'URL directe, avec lancement via schémas natifs pour Teams (`msteams://`) et FaceTime (`facetime://`).

### 2. Applications de productivité & Liens profonds (10 applications + Web)
Badges dédiés pour les URL de tâches et projets dans les rappels et notes :
- **Productivité & Notes** : Notion (`notion://`), Slack (`slack://`), Things 3 (`things://`), Obsidian (`obsidian://`), Bear (`bear://`), Linear (`linear://`), Figma (`figma://`).
- **Applications système Apple** : Apple Mail (`message://`), Notes (`notes://`), Rappels (`x-apple-reminderkit://`).
- **Destinations Web** : Badges de domaine épurés pour les URL standards (ex. : `github.com`, `docs.google.com`).
- **Sécurité à 3 niveaux** : Bloque l'exécution de fichiers locaux dangereux et les injections de scripts (`file`, `javascript`, etc.), et affiche une alerte de confirmation avec l'URL complète avant d'ouvrir tout schéma d'application externe non vérifié.

### 3. Services de cartographie (5 services)
Ouvrez le lieu d'un événement dans votre service de cartes favori :
- **Services pris en charge** : Apple Plans, Google Maps, OpenStreetMap (plus Naver Map et Kakao Map en coréen).
- **Configurable** : Choisissez votre service par défaut dans **Réglages > Général > Service de cartes préféré**.

---

## Raccourcis, filtres de Concentration & touches globales

- **Assistant de démarrage en 3 étapes** : Configure les autorisations, l'emplacement de la barre et la mascotte dès le premier lancement (rouvrable à tout moment depuis **Réglages > Général**).
- **Filtres de Concentration macOS** : Masque automatiquement la barre ou la mascotte selon le mode Concentration actif, sans modifier vos réglages habituels.
- **Raccourcis globaux & schéma URL** : Assignez des raccourcis système au mini-calendrier, à la mascotte, à la pause et à l'actualisation, ou automatisez via `nudgeline://` (`refresh`, `toggle-pet`, `snooze`, `calendar`, `settings`).
- **Barre des menus & fenêtre À propos** : Accès rapide aux Réglages, à l'actualisation, aux mises à jour (avec notes GitHub) et à la fenêtre À propos.
- **Raccourcis macOS (AppIntents)** :
  - `Refresh Schedule` : Actualiser instantanément les événements.
  - `Toggle Mascot` : Afficher ou masquer la mascotte.
  - `Snooze Mascot` : Mettre la mascotte en pause.
  - `Open Mini Calendar` : Ouvrir le mini-calendrier.

---

## Prérequis & Compilation

### Prérequis
- macOS 15.0+ (Sequoia)
- Mac avec puce Apple Silicon ou processeur Intel

### Compiler depuis les sources

```bash
# 1. Cloner le dépôt
git clone https://github.com/rareram/NudgeLine.git
cd NudgeLine

# 2. Compiler la version de développement
./scripts/build_app.sh
open "build/NudgeLine (Dev).app"

# Ou compiler la version finale de production
./scripts/build_app.sh --release
open "build/NudgeLine.app"
```

### Exécuter les tests unitaires

Exécutez la suite de tests automatisés (83 tests répartis en 12 suites) couvrant la localisation, l'analyse des rappels, la segmentation des événements, les bulles, la détection plein écran et les filtres de sécurité :

```bash
./scripts/run_tests.sh
```

---

## Architecture du projet

```
NudgeLine/
├── Sources/NudgeLine/
│   ├── Models/         # CalendarEvent, ReminderItem, AppSettings
│   ├── Services/       # CalendarService, ReminderService, Localization, UpdateService
│   └── Views/          # OverlayPanel, PopoverPanel, TimelineBarView, Settings/
├── Tests/NudgeLineTests/ # Suite de tests unitaires Swift Testing
└── scripts/            # Scripts d'empaquetage, création de DMG, tests et hooks git
```

---

## Localisation

NudgeLine prend en charge nativement 13 langues conformes aux directives Apple HIG :
- **Langue du système** (s'adapte à la langue configurée sur votre macOS)
- **Français**
- **English** (Anglais)
- **한국어** (Coréen)
- **日本語** (Japonais)
- **简体中文** (Chinois simplifié)
- **繁體中文** (Chinois traditionnel)
- **Русский** (Russe)
- **Nederlands** (Néerlandais)
- **Deutsch** (Allemand)
- **Español** (Espagnol)
- **Italiano** (Italien)
- **Português** (Portugais)
- **Türkçe** (Turc)

Ainsi qu'une langue secrète attendant d'être découverte lors d'occasions particulières ou au détour d'interactions subtiles.

Changez votre langue d'affichage à tout moment dans **Réglages > Général > Langue**.

---

## Questions fréquentes (FAQ)

**NudgeLine fonctionne-t-il avec Google Agenda, Outlook ou iCloud ?**
Oui. NudgeLine lit directement le Calendrier macOS (EventKit) : tous vos comptes **iCloud, Google Calendar, Outlook ou Exchange** déjà configurés dans Réglages Système apparaissent automatiquement, sans connexion supplémentaire.

**Est-ce gênant pour les vidéos en plein écran ou le partage d'écran ?**
Non. Les clics et défilements hors de la barre passent directement à vos apps, et la barre se masque automatiquement pendant les vidéos et présentations en plein écran (MacBook avec encoche inclus) ainsi que lors du partage d'écran.

**Mes données d'agenda quittent-elles mon Mac ?**
Jamais. Vos événements et rappels sont traités uniquement en mémoire locale, sans analyse ni suivi. Plus d'infos dans [PRIVACY.md](PRIVACY.md).

**Puis-je créer une mascotte personnalisée de mon propre animal ou personnage ?**
Oui. Utilisez la boîte à outils compagnon open source [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker), qui fournit une skill d'agent IA et un empaqueteur pour créer et partager des mascottes `.nudgepet` en un seul fichier sans assemblage manuel.

---

## Crédits & Licence

- Inspiré par le concept de PixelScheduler (2014-2015) par Andreas Katzian & ARTMIXTURE.
- Licence : [Licence MIT](LICENSE).
- Droit d'auteur : (c) 2026 rareram. Tous droits réservés.
