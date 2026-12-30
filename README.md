# NudgeLine

<p align="center">
  A lightweight, native macOS screen-edge timeline bar for Apple Calendar &amp; Reminders — with 1-click meeting join and animated desktop pets.
</p>

<p align="center">
  <strong>English</strong> | <a href="README_KR.md">한국어</a> | <a href="README_JP.md">日本語</a> | <a href="README_CN.md">简体中文</a> | <a href="README_TW.md">繁體中文</a> | <a href="README_RU.md">Русский</a> | <a href="README_NL.md">Nederlands</a> | <a href="README_FR.md">Français</a> | <a href="README_DE.md">Deutsch</a> | <a href="README_ES.md">Español</a> | <a href="README_IT.md">Italiano</a> | <a href="README_PT.md">Português</a> | <a href="README_TR.md">Türkçe</a>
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
  <img src="docs/images/preview_en.png" width="100%" alt="NudgeLine macOS screen-edge timeline bar showing an Apple Calendar event popover, Reminders marker, 1-click Microsoft Teams join button, and animated desktop pet" />
</p>

---

## Why NudgeLine?

Back in the 32-bit macOS days, I relied on a tiny app called [PixelScheduler](https://pixelscheduler.art-mixture.com/). When macOS moved to 64-bit, it stopped working, and nothing quite replaced it. NudgeLine is my modern, native take on that idea.

It keeps the same quiet screen-edge timeline, then adds playful mascots that duck behind your bezel, gentle alerts before meetings, a quick mini calendar, and direct links to your video calls and Apple Reminders:

- **Quiet & Out of Your Way**: A slim 1–10px bar sits along your screen edge so you always know how your day is pacing—without opening a calendar window. Clicks and scrolls pass right through outside the bar, leaving your browser, editor, or IDE untouched.
- **One-Click Jump to Work**: Join calls across 11 platforms (Google Meet, Zoom, Teams, FaceTime, and more), automatically unwrap corporate SafeLinks, and open task links (Notion, Slack, Things, Obsidian) right from clean badges.
- **Gentle Heads-Up**: Get a short comic speech bubble (or a subtle bar pulse) 5–20 minutes before a meeting or reminder. Bubbles fade after 5 seconds or puff away when your cursor gets close. Five built-in mascots (Calico Cat, Jindo Dog, White Tiger, Moon Bear, and Sapsali) peek around your screen edge, wear seasonal hats, and can be snoozed anytime.
- **100% Native & Private**: Built purely with SwiftUI, AppKit, and EventKit—no third-party dependencies, ~50MB of memory, and zero tracking or telemetry. Your schedule never leaves your Mac.

<p align="center">
  <img src="docs/images/pet_hide_tail_peek.gif" width="130" height="171" title="Hide - Tail Wag" alt="Hide - Tail Wag" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_head_peek.gif" width="130" height="171" title="Hide - Head Peek" alt="Hide - Head Peek" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_squish.gif" width="130" height="171" title="Disappear - Squish" alt="Disappear - Squish" style="margin: 0 18px;" /><br>
  <em>Your mascot ducks behind the bezel when your cursor gets close (6 hide motions).<br>Want your own? Build custom mascots with <a href="https://github.com/rareram/NudgePet-Maker">NudgePet-Maker</a>.</em>
</p>

---

## Installation & Setup

### 1. via Homebrew (Recommended)

```bash
brew install rareram/tap/nudgeline
```

To update to the latest version:
```bash
brew upgrade rareram/tap/nudgeline
```

---

### 2. Direct Download (.dmg)

1. Download `NudgeLine.dmg` from [GitHub Releases](https://github.com/rareram/NudgeLine/releases) and drag `NudgeLine.app` to your `/Applications` folder.
2. Subsequent updates can be installed with a single click via the menu bar icon (**Check for Updates**).

---

### 3. Important Permissions & Security Notice

NudgeLine is code-signed with an Apple Developer ID certificate and notarized by Apple. On first launch, macOS only requests standard system permissions:

1. **Signed & Notarized Distribution**:
   - Official `.dmg` releases are signed with Apple Developer ID and notarized, so you can open `NudgeLine.app` directly from `/Applications` without any Gatekeeper workaround or `xattr` commands.
2. **Calendar & Reminders Access (TCC)**:
   - When prompted, grant access to **Calendars** and **Reminders** so NudgeLine can display your schedule.
   - You can review these permissions anytime in **System Settings > Privacy & Security > Calendars / Reminders**.
3. **Apple Events Permission**:
   - When clicking an event to open Apple Calendar at that specific date, macOS may ask for Apple Events permission.
4. **Zero-Telemetry Guarantee**:
   - NudgeLine contains **zero analytics, tracking, or network telemetry**. Your calendar events and reminders are processed entirely in memory on your Mac. See our [Privacy Policy](PRIVACY.md) for details.

---

## Core Features

### 1. Screen-Edge Timeline Bar
- **Flexible Placement**: Anchor the bar along the Left, Right, or Bottom screen edge.
- **Multi-Display**: Show on your primary display or mirror across all connected screens.
- **Auto-Hide When Presenting**: Automatically hides during fullscreen videos and presentations (including notch MacBooks), with an option to stay hidden during screen sharing.
- **Customizable Thickness**: Default thickness from 1px to 10px, with optional expansion on hover.
- **Past Event Dimming**: Completed events soften to 35% opacity and saturation, snapping back to full color on hover.
- **Overlapping Schedules**: Concurrent events cross-fade smoothly instead of cluttering the bar.
- **Time Indicators**: Triangle Tick, Round Dome, Protruding Block, or Point Ring shapes with optional neon glow.

### 2. Interactive Popovers & Mini Calendar
- **Action Cards**: Hover over any event segment to see its title, time, location, notes, and a 1-click meeting join button.
- **Mini Calendar & Keyboard Date Preview**: Pick any past or upcoming date—or browse effortlessly with arrow keys (`←/→/↑/↓`, `T` for today, `Enter` to confirm, `⌘+Enter` to open in Calendar, `Esc` to cancel)—to preview that day on your timeline before automatically returning to today.
- **Fast Response**: Snappy, stutter-free hover response with high-contrast Light and Dark mode readability.
- **Smart Outside-Timeline Counter**: Summarizes all-day events and schedules outside your display window (e.g., `3 outside timeline (21:00)`).

### 3. Animated Mascots & Physical Interactions
- **5 Built-in Mascots**: Calico Cat, Jindo Dog, White Tiger, Moon Bear, and Sapsali (16-frame 3D-style animations).
- **Multi-Slot Accessories & Holiday Flags**: Mix and match a head accessory (Santa Hat, Rubber Duck, or Mini Snowman) with a paw accessory (national flags for 15 countries). In **Auto** mode, your mascot automatically puts on a Santa Hat during the holiday season (Dec 20–26) and waves your local flag with a short celebratory bubble on national holidays.
- **Pet Speech Bubbles & Pre-event Alerts**: Choose **Bubble** (default) or **Timeline** (bar/marker pulse) 5–20 minutes before schedules and reminders. Bubbles show a short headline plus a localized pet sound (Roar, Woof, Meow, Grrr) for 5 seconds and dissolve into cloud particles when your cursor nears. Enable **Detailed Alerts** to expand from key meetings and priority reminders to all events, regular reminders, a daily briefing, and an extra 3-minute reminder.
- **6 Smooth Hide Motions**:
  - `tailPeek`: Ducks behind the bezel with its tail wagging.
  - `headPeek`: Hides its body and peeks out with just its head.
  - `pop`: Shrinks away with a quick pop.
  - `vortex`: Spins into a tiny vortex.
  - `squish`: Squishes flat against the bezel.
  - `smoke`: Softly fades away like a puff of smoke.
- **Shareable Custom Pets (`.nudgepet`)**: Import and export single-file `.nudgepet` bundles (up to 120 frames within a 30 MB decoded budget, verified by a 5-stage local security check) with live drag/stepper accessory tuning, custom treat emojis, speech sounds, and hide-offset previews.
- **Pet Snooze**: Click the current time indicator or tooltip to tuck the mascot away for a while, with a gentle breathing glow and countdown.

> **Create Your Own Mascot with [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)**
> You don't have to stop at the 5 built-in mascots. The official open-source companion repository **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)** ships with an AI agent skill and packager so anyone can turn their pet or original character into a ready-to-import, shareable `.nudgepet` bundle in minutes.

### 4. Apple Reminders on Timeline
- **Pinpoint Markers**: Displays today's timed reminders right on the timeline bar.
- **Two Marker Styles**:
  - **SF Symbols**: Flag, Diamond, Heart, or Star icons in your reminder list color.
  - **Pet Treats**: Treats matched to your mascot (Fish for Cat, Bone for Jindo Dog & Sapsali, Meat for Tiger, Honey Jar for Moon Bear).
- **Interactive Checklist**: Check off completed reminders straight from the popover without opening the Reminders app.

---

## Supported Integrations

NudgeLine connects directly to the tools you already use every day:

### 1. Video Meeting Platforms (11 Platforms)
1-click launch from the event popover:
- **Global & Enterprise**: Google Meet, Zoom, Microsoft Teams, Apple FaceTime, Cisco Webex, Amazon Chime.
- **Collaboration & Communities**: Discord, Lark, Whereby, Jitsi Meet.
- **Regional**: Naver Whale ON.
- **SafeLinks & Deep Launch**: Automatically strips Microsoft Defender SafeLinks and Google Redirect wrappers to open clean destinations, with direct scheme launch for Teams (`msteams://`) and FaceTime (`facetime://`).

### 2. Productivity Apps & Smart Deep Links (10 Apps + Web)
Dedicated badges for task and project URLs in reminders and notes:
- **Productivity & Notes**: Notion (`notion://`), Slack (`slack://`), Things 3 (`things://`), Obsidian (`obsidian://`), Bear (`bear://`), Linear (`linear://`), Figma (`figma://`).
- **Apple System Apps**: Apple Mail (`message://`), Apple Notes (`notes://`), Apple Reminders (`x-apple-reminderkit://`).
- **Web Destinations**: Clean domain hostname badges for standard URLs (e.g., `github.com`, `docs.google.com`).
- **3-Tier Security Filter**: Blocks unsafe local file execution and script injection schemes (`file`, `javascript`, etc.), and prompts a confirmation alert showing the full URL before launching unverified external app schemes.

### 3. Maps & Directions (5 Services)
Open event locations in your favorite map service:
- **Supported Maps**: Apple Maps, Google Maps, OpenStreetMap, plus Naver Map and Kakao Map in Korean locale.
- **Configurable**: Choose your default provider in **Settings > General > Open Location with**.

---

## Shortcuts, Focus Filters & Menu Bar Controls

- **3-Step First-Launch Onboarding**: Walks you through Calendar/Reminders permissions, screen-edge placement, and choosing your mascot (reopen anytime from **Settings > General**).
- **macOS Focus Filters**: Automatically hide the timeline bar or mascot per Focus mode (Work, Personal, Do Not Disturb, etc.) without overwriting your base settings.
- **Global Hotkeys & URL Scheme**: Bind system-wide shortcuts for Mini Calendar, Toggle Pet, Snooze Pet, and Refresh Schedule, or automate via `nudgeline://` URLs (`refresh`, `toggle-pet`, `snooze`, `calendar`, `settings`).
- **Menu Bar Controls & Native About Window**: Quick access to Settings, Instant Refresh, Check for Updates (with GitHub Release Notes), and a compact About window.
- **macOS Shortcuts (AppIntents)**:
  - `Refresh Schedule`: Re-query EventKit and update timeline events.
  - `Toggle Mascot`: Toggle mascot visibility on the timeline bar.
  - `Snooze Mascot`: Temporarily tuck the mascot away for your configured duration.
  - `Open Mini Calendar`: Pop open the mini calendar for quick date preview.

---

## Requirements & Building

### Requirements
- macOS 15.0+ (Sequoia)
- Apple Silicon or Intel Mac

### Build from Source

```bash
# 1. Clone repository
git clone https://github.com/rareram/NudgeLine.git
cd NudgeLine

# 2. Build local debug application
./scripts/build_app.sh
open "build/NudgeLine (Dev).app"

# Or build production release bundle
./scripts/build_app.sh --release
open "build/NudgeLine.app"
```

### Running Unit Tests

Run the full automated test suite (83 tests across 12 suites) covering localization, reminder parsing, event segmentation, speech-bubble evaluation, fullscreen detection, and security filters:

```bash
./scripts/run_tests.sh
```

---

## Project Architecture

```
NudgeLine/
├── Sources/NudgeLine/
│   ├── Models/         # CalendarEvent, ReminderItem, AppSettings
│   ├── Services/       # CalendarService, ReminderService, Localization, UpdateService
│   └── Views/          # OverlayPanel, PopoverPanel, TimelineBarView, Settings/
├── Tests/NudgeLineTests/ # Swift Testing unit test suite
└── scripts/            # Packaging, DMG builder, test runners, git hooks
```

---

## Localization

NudgeLine natively supports 13 languages adhering strictly to Apple macOS HIG standards:
- **System Default** (matches your macOS language)
- **English**
- **Korean** (한국어)
- **Japanese** (日本語)
- **Simplified Chinese** (简体中文)
- **Traditional Chinese** (繁體中文)
- **Russian** (Русский)
- **Dutch** (Nederlands)
- **French** (Français)
- **German** (Deutsch)
- **Spanish** (Español)
- **Italian** (Italiano)
- **Portuguese** (Português)
- **Turkish** (Türkçe)

Plus a secret hidden language waiting to be discovered on special occasions or through subtle interactions.

Change your language preference anytime in **Settings > General > Language**.

---

## FAQ

**Does NudgeLine work with Google Calendar, Outlook, or iCloud?**
Yes. NudgeLine reads directly from macOS Calendar (EventKit), so any **iCloud, Google Calendar, Outlook, or Exchange** account connected in macOS System Settings appears automatically—no extra login required.

**Will it get in the way of fullscreen videos or screen sharing?**
No. Clicks and scrolls outside the slim bar pass straight through to your apps, and NudgeLine automatically hides during fullscreen videos and presentations (including on notch MacBooks) as well as during screen sharing when enabled.

**Does any of my schedule data leave my Mac?**
Never. All calendar events and reminders stay strictly in local memory on your Mac with zero analytics or tracking. Read more in [PRIVACY.md](PRIVACY.md).

**Can I create a custom mascot of my own pet or character?**
Yes. Use the official open-source companion toolkit [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker), which includes an AI agent skill and packager to create and share single-file `.nudgepet` mascots without manual asset assembly.

---

## Credits & License

- Inspired by the concept of PixelScheduler (2014-2015) by Andreas Katzian & ARTMIXTURE.
- License: [MIT License](LICENSE).
- Copyright: (c) 2026 rareram. All rights reserved.

[![NudgeLine | AlternativeTo](https://alternativeto.net/static/badges/badge-compact-color.svg)](https://alternativeto.net/software/nudgeline/about/?utm_source=badge&utm_medium=referral)
