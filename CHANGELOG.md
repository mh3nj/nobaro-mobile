# Changelog

This file records notable changes to NOBARO Mobile.

## [2.0.0] - 2026-12-20

NOBARO Mobile 2.0.0 brings the Android application to feature parity with the
NOBARO Desktop v2.0.0 feature set.

### Added

- History, statistics, achievements, Gregorian and Pahlavi calendars, Year in
  Pixels, This Month in History, and word-frequency views.
- Due-letter review, startup reminders, unsent letters, and sealed-letter
  creation and reading flows.
- Plain-text, Markdown, encrypted `.lne`, and annual-review exports, plus
  `.lne` decryption and NOBARO v2 text-backup import.
- Local HotSync package export and merge, and theme-set export.
- Cassette-style voice recording with note attachment.
- Focus sprint timer with experience rewards and linked-note threads.
- A searchable, filterable 39-theme gallery and a configurable six-pet studio.
- Seven interface languages with right-to-left support for Farsi and Arabic.
- App password gate, settings live preview, daily word goals, configurable
  autosave, sound controls, and CRT scanlines.
- Responsive layouts, updated Android launcher icons, and expanded
  documentation and screenshots.

### Changed

- Expanded the Flutter v1.0.0 app into the mobile feature set for v2.0.0.
- Separated Settings, About, and Achievements into their intended screens.
- Added responsive navigation and layout adjustments for Android screen sizes.
- Expanded local data handling for letters, media references, and
  desktop-compatible HotSync transfers.

### Security and compatibility

- The app password is a local UI lock, not encryption for on-device data.
- The `.lne` export uses a simple XOR cipher and is not strong encryption.
- HotSync is manual file transfer; automatic synchronization is not provided.

## Earlier history

The previous Flutter implementation is preserved on the
[`v1-flutter-backup` branch](https://github.com/mh3nj/nobaro-mobile/tree/v1-flutter-backup).
The original LifeNote project is at
[github.com/mh3nj/LifeNote](https://github.com/mh3nj/LifeNote).
