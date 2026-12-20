# Architecture

NOBARO is two separate applications that share a concept and a data format, not a monolith.

I made this choice deliberately. A note-taking app used on a phone has different constraints than one used on a desktop. Rather than compromise both, I built each from scratch for its environment.

---

## Mobile (Flutter)

```
nobaro-mobile/
├── lib/
│   ├── main.dart                 # Entry point, global theme/language/direction,
│   │                             # password gate, CRT overlay, pet overlay, routes
│   ├── router/
│   │   └── app_router.dart       # Named route constants
│   ├── core/
│   │   ├── constants.dart        # App version, quotes, achievement names, theme names
│   │   ├── constants/
│   │   │   ├── strings.dart      # 7-language tables + Strings.t(key, [lang])
│   │   │   ├── lang_options.dart # Language metadata + RTL predicate
│   │   │   ├── pixel_pets.dart   # 6 pet definitions and pixel frames
│   │   │   └── ascii_art.dart    # Built-in ASCII art
│   │   ├── models/               # Note, Player, Letter, Achievement, Template, MediaRef
│   │   └── utils/
│   │       ├── crypto_utils.dart     # djb2 password hash + XOR .lne cipher
│   │       ├── date_utils.dart       # Streaks, gaps, last-year, Pahlavi helpers
│   │       ├── pahlavi_calendar.dart # Shahanshahi calendar conversion
│   │       ├── player_logic.dart     # XP, levels, achievements rules
│   │       ├── sound_manager.dart    # Synthesized retro tones + key clicks
│   │       ├── word_counter.dart
│   │       └── media_utils.dart
│   ├── data/
│   │   ├── session_state.dart    # App-wide session, revision notifier, notifications
│   │   └── repositories/         # JSON persistence for notes, player, achievements,
│   │                             # templates, ASCII art and letters
│   ├── design/
│   │   ├── retro_modal.dart      # Shared retro window/button/input/checkbox kit
│   │   ├── desktop_colors.dart   # 39 theme palette definitions
│   │   ├── theme_definitions.dart# Flutter ThemeData for the 39 themes
│   │   ├── theme_provider.dart   # Inherited theme + active language
│   │   ├── crt_overlay.dart      # Scanlines + phosphor vignette painter
│   │   ├── pixel_pet_widgets.dart# Roaming pixel pet renderer
│   │   ├── mood_graph.dart       # Mood strip / graph painter
│   │   ├── notebook_sheet.dart   # Paper dialog surface
│   │   └── paper.dart
│   └── features/
│       ├── splash/ onboarding/ today/ editor/
│       ├── settings/             # Settings screen + PasswordGate
│       ├── about/                # Standalone About window (Help → About)
│       ├── timeline/ history/ stats/ calendar/ word_freq/ month_view/ year_pixels/
│       ├── letters/ due_letters/ link_thread/ export/
│       ├── cassette/ focus/ theme_gallery/ hotsync/ pixel_pet/
│       ├── ascii_art/ templates/ screensaver/ help/ search/ journal/
│       └── ...
├── android/                      # Android build config, icons, manifest
├── assets/                       # Logo, fonts (JetBrainsMono, Literata)
├── doc/                          # Banner, logo exports, screenshots
└── pubspec.yaml                  # Flutter dependencies (version 2.0.0+1)
```

### Why Flutter

One codebase, native feel on every platform. Touch-first, swipe gestures, adaptive layouts. For a solo project that wants to ship on phones, that matters more than anything else.

### UI and state model

- **SessionState** is a process-wide singleton that loads repositories once,
  exposes the `Player`, notes, achievements, letters and templates, and bumps a
  `revision` `ValueNotifier` whenever persisted state changes.
- `NobaroTheme` (InheritedWidget) provides the active `ThemeData` and UI language
  to the widget tree. Language changes trigger rebuilds even when the theme name
  is unchanged.
- **Settings preview**: Settings edits local draft values, previews the selected
  theme/language/direction locally, and only commits them to the player record
  on **Save & Close**.
- **Global overlays** live in `MaterialApp.builder`: pet roamer, password gate
  and CRT scanline overlay, with a clamped text scale factor for responsive
  layouts.

### Localization

`lib/core/constants/strings.dart` is generated from the desktop `assets/lang.ts`
tables (259 keys × 7 languages + 5 writing prompts per language). Screens read
strings via `Strings.t('key')`, which uses the active language (saved in
`Player.uiLanguage`) unless an explicit language is passed — Settings passes its
draft language for live preview. Farsi and Arabic select global RTL layout;
`Player.defaultRtl` controls the editor caret/text direction independently.

### Settings, Achievements and About

These are deliberately separate surfaces, matching desktop information
architecture:

| Surface | Where it lives |
|---------|----------------|
| Settings | File menu → Settings, bottom bar → **F12 Settings**, route `/settings` |
| Achievements & player stats | Tools → Stats & Achievements, route `/stats` |
| About | Help → About (standalone modal window), route-free dialog |

Desktop-only tray/autostart settings (`run_at_startup`, `run_at_startup_in_tray`,
`close_to_tray`) are intentionally omitted on Android.

---

## Desktop (Rust + Tauri v2)

The desktop companion lives in its **own repository**:

👉 **[github.com/mh3nj/nobaro](https://github.com/mh3nj/nobaro)**

It is a Tauri v2 application (React/TypeScript frontend + Rust backend), sharing the same data model and JSON storage format so notes stay portable between desktop and mobile.

---

## Data Format

Both apps store data as plain JSON files in a `data/` directory:

| File | Contents |
|------|----------|
| `notes/*.json` | Individual notes with content, mood, tags, timestamps, links, sealed-until, XP earned, media refs |
| `player.json` | Player state: XP, level, streaks, all settings (theme, language, direction, auto-save, goal, quotes, sound, CRT, key clicks, Pahlavi, pet, password lock) |
| `achievements.json` | Unlocked achievements and progress |
| `letters.json` | Sealed/future-dated letters |
| `templates.json` | User note templates |
| `ascii_arts.json` | User-created ASCII art |
| `backup/` | Timestamped snapshot of the above |

Portable exports use dedicated formats:

- `.txt` / `.md` — readable note archives
- `.lne` — `NOBARO_ENCRYPTED_V1` header + base64 XOR-ciphered JSON
- `.nobaro-pack.json` — HotSync merge pack keyed by unique note IDs
- `NOBARO_NOTES.TXT` — v2 import format, parsed in 7-line blocks

### Why JSON, not SQLite

- Human-readable. You can open a note file in any text editor.
- Git-friendly. Diff and version your notes.
- No schema migrations. Add a field and old files still work.
- The data volume is small. A lifetime of notes fits in a few megabytes.

The tradeoff is that querying requires loading files into memory. For a personal note app, that's fine.

---

## Encryption & Lock

Two separate mechanisms exist:

1. **App password gate** — a UI lock. The password is hashed with djb2 and compared
   against the stored hash before the app UI unlocks. It deters casual access but
   does **not** encrypt data files on disk.
2. **`.lne` export encryption** — XOR cipher with a user-provided passphrase. The
   `.lne` format is:

   ```
   NOBARO_ENCRYPTED_V1
   <base64-encoded XOR-ciphered JSON>
   ```

Neither is military-grade. They are enough to keep casual eyes out. If you need
real encryption at rest, use a tool like GnuPG on exported files or full-device
encryption on Android.

---

## Why Two Apps?

One codebase serving desktop and mobile usually means compromises. I'd rather have:

- A desktop app that feels like a desktop app (keyboard-driven, resizable windows, system tray)
- A mobile app that feels like a mobile app (touch-first, swipe gestures, adaptive layouts)

Sharing the data format means notes are portable. That's the only coupling I need.
