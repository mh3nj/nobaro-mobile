# Changelog

All notable changes to NOBARO (Mobile) are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Planned
- See [ROADMAP.md](ROADMAP.md) for upcoming ideas and research items.

## [2.0.0] - 2026-12-21

Full desktop-parity mobile release. Same version number as the initial v2.0.0 APK
line; the release now includes all desktop features ported to Flutter.

### Added

**Desktop feature parity**
- History / Past Notes screen
- Stats & Achievements screen (Overview + Achievements tabs)
- Calendar view with Gregorian and Pahlavi (Shahanshahi) modes
- Word Frequency screen
- This Month in History view
- Year in Pixels (365-day ANSI quilt)
- Due Letters screen and startup due-letter notice
- Export suite: plain text, Markdown, encrypted `.lne`, annual review, and `.lne` decrypt/view
- Cassette Voice Recorder with note attachment (`RECORD_AUDIO`)
- Focus Sprint Timer (Pomodoro) with XP reward
- Link Thread note linking
- Theme Gallery with 39 themes, search and filters
- Mobile HotSync (`.nobaro-pack.json` export/merge + themes JSON export)
- Pixel Pet Studio (6 pets: BitCat, DosDog, Nibbles, Simorgh, Beeper, Slime86)
- Sealed-letter dialog and unsealing reading flow
- Unsent letters flow

**Settings & customization**
- Full desktop-parity Settings screen: theme, UI language, default direction, auto-save interval, daily word goal, daily quote toggle, last-year notice toggle, retro sound toggle, CRT scanlines, key clicks, Pahlavi mode, pixel pet settings
- Live preview of selected theme and language before saving
- App password set/remove with full-screen PasswordGate lock screen
- Import v2 notes (`NOBARO_NOTES.TXT`) using the desktop 7-line block parser
- Standalone About window (desktop AboutModal port) under Help → About
- 7 UI languages (English, Farsi, German, Korean, Chinese, Japanese, Arabic) with localized labels and writing prompts
- RTL support at app level with per-editor default direction
- New adaptive launcher icons (foreground, monochrome, round, legacy) on cream `#f5ebd2`

**Runtime wiring**
- Retro sound gate (`SoundManager.enabled`) and mechanical key-click beeps
- CRT scanline + phosphor vignette overlay
- Configurable auto-save interval in editor
- Daily word goal progress in editor status bar
- Last-year note reminder on Today startup
- Localized date headers and relative dates

### Changed
- **Navigation**: Settings now lives in the File menu (before Quit) and bottom bar shows **F12 Settings**; About is its own window; achievements remain in Stats & Achievements (no merged Settings tabs)
- **Responsive layout**: app-wide clamped text scaling, scrollable Today menu bar, FittedBox bottom menu, adaptive Settings rows/controls/pickers, scrollable sealed-letter view, adaptive status bars and dialogs
- In-app logo reacts to the current theme color via `flutter_svg`
- README, architecture, changelog, release notes, roadmap and contribution docs refreshed for v2.0.0 feature set

### Fixed
- Bottom menu no longer shows the ambiguous label "F12 Set"
- Settings, achievements and about are no longer merged into a single tabbed screen
- Settings previews theme/language without committing until Save & Close
- Narrow-screen / large-font overflow risks in shell bars and modals

## Desktop companion

See the desktop repository's [CHANGELOG](https://github.com/mh3nj/nobaro/blob/main/CHANGELOG.md) for the Rust/Tauri history.
