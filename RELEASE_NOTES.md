# NOBARO v2.0.0: Your Digital Soul (Mobile)

> Full desktop-parity release — the 16 missing desktop features, full Settings, 7 languages, and 39 themes are now in the mobile app.

NOBARO is a peaceful, **fully offline** note engine. No cloud. No accounts. No ads. No algorithm. Just you and your words.

---

## What's new in this release

### Desktop feature parity
- **History (Past Notes)** — browse and jump back into every previous entry
- **Stats & Achievements** — overview + achievements tabs, XP progress, streak and mood breakdown
- **Calendar View** — Gregorian + Pahlavi (Shahanshahi) modes
- **Year in Pixels** — 365-day ANSI quilt of your writing year
- **This Month in History** — the month's memories in one retro view
- **Word Frequency** — discover recurring words in your notes
- **Due Letters** — sealed letters that have reached their unlock date are surfaced
- **Export suite** — plain `.txt`, Markdown `.md`, encrypted `.lne`, annual review `.txt`, and `.lne` decrypt viewer
- **Cassette Voice Recorder** — record voice tapes and attach them to notes
- **Focus Sprint Timer** — Pomodoro-style sprints with XP rewards
- **Link Thread** — connect related notes together
- **Theme Gallery** — 39 themes (5 QBasic retro + 34 mh3nj themes) with filters and search
- **Mobile HotSync** — local `.nobaro-pack.json` export/merge and theme JSON export
- **Pixel Pet Studio** — 6 companions with size, speed, and type controls
- **Sealed letters parity** — seal dialog, due-letter startup notice, and unsealed reading view
- **Unsent letters** — write and keep the letters you'll never send

### Full Settings (desktop SettingsModal parity)
- Theme picker with live preview
- UI language picker with live preview (7 languages)
- Default text direction (LTR / RTL)
- Auto-save interval (0 = off)
- Daily word goal (minimum 20) with editor progress bar
- Daily quote and last-year notice toggles
- Retro sound gate, CRT scanlines, and mechanical key-click toggles
- Pahlavi calendar mode
- Pixel pet enable / type / size / speed
- App password set / remove with full-screen lock gate
- Import v2 notes (`NOBARO_NOTES.TXT`)
- Save & Close / Cancel semantics (nothing commits until saved)

### Clean navigation — everything in its place
- **Settings** lives in the **File** menu right before Quit, and on the bottom bar as **F12 Settings** (no more confusing "F12 Set")
- **About** is its own window under **Help → About** (desktop AboutModal port), no longer mixed into Settings
- **Achievements** stay in **Stats & Achievements**, no longer duplicated in Settings
- Desktop-only tray/autostart toggles are intentionally omitted on Android

### Languages & localization
- **7 UI languages**: English, Farsi (فارسی), German (Deutsch), Korean (한국어), Chinese (中文), Japanese (日本語), Arabic (العربية)
- Global RTL direction for Farsi/Arabic
- Localized writing prompts and translated labels across feature screens
- Language and editor-direction preferences saved per player

### Responsive polish
- App-wide clamped text scaling to protect layouts on large system fonts
- Horizontally scrollable Today menu bar and FittedBox bottom menu items
- Adaptive Settings rows, wrapping controls, and responsive pickers
- Scrollable sealed-letter reader and adaptive dialogs
- Editor status bar and Today status strip adapt to narrow screens

### Design & app identity
- New adaptive launcher icons (foreground, monochrome, round, legacy) on cream `#f5ebd2`
- Theme-reactive SVG logo continues across splash, onboarding, password gate and About
- Version remains **2.0.0**

---

## Features

- Unlimited notes per day with mood tracking and streaks
- XP, levels (11 ranks) and achievements
- Sealed letters to your future self, due-letter notices, and unsent letters
- Full-text search, stats, calendars, word frequency, month view, year in pixels
- Templates, ASCII art gallery, media attachments, encrypted exports, annual review, v2 import
- Local HotSync packs (no cloud)
- QBasic-style sound effects, CRT monitor mode, screensaver, cozy reading mode
- Cassette voice recorder and Focus Sprint timer
- Pixel pets that roam the app
- 39 themes with live preview
- 7 UI languages with RTL support
- Optional app password lock

## How to run

1. Download `app-release.apk`
2. Install on your Android device (enable "Install from unknown sources" if needed)
3. Launch NOBARO — that's it.

## Links

- Repository: [github.com/mh3nj/nobaro-mobile](https://github.com/mh3nj/nobaro-mobile)
- Desktop (Rust + Tauri): [github.com/mh3nj/nobaro](https://github.com/mh3nj/nobaro)
- Original inspiration: [github.com/mh3nj/lifenote](https://github.com/mh3nj/lifenote)

---

*Developed by [mh3nj](https://github.com/mh3nj) · [mh3n.com](https://mh3n.com)*
*Logo designed by [parsegan.com](https://parsegan.com) · Sponsored by [dahgan.com](https://dahgan.com)*
