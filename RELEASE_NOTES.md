# NOBARO Mobile 2.0.0

NOBARO Mobile 2.0.0 expands the existing Flutter app with the complete mobile
feature set aligned with NOBARO Desktop v2.0.0.

## Highlights

- Journal history, advanced search, statistics, achievements, calendars,
  Year in Pixels, monthly history, word-frequency analysis, and mood graphs.
- Sealed and unsent letters, due-letter reminders, note linking, and
  last-year memories.
- Plain-text, Markdown, encrypted `.lne`, and annual-review exports, plus
  `.lne` decryption and v2 text-backup import.
- Manual HotSync package export and merge for transferring notes, letters, and
  templates.
- Cassette-style voice recording, templates, custom ASCII art, and a focus
  sprint timer.
- 39 themes, seven interface languages, RTL support, CRT mode, retro sounds,
  and six configurable pixel pets.
- App password gate and configurable writing, display, and sound settings.

## Android

Build the release APK with Flutter:

```bash
flutter pub get
flutter build apk --release
```

The output is written to
`build/app/outputs/flutter-apk/app-release.apk`.

## Data and synchronization

NOBARO Mobile stores data locally. HotSync is a manual file-based transfer;
there is no automatic desktop/mobile synchronization. The app password locks
the interface but does not encrypt local files, and `.lne` export encryption
is a simple XOR cipher.

## Links

- Mobile source: [github.com/mh3nj/nobaro-mobile](https://github.com/mh3nj/nobaro-mobile)
- Desktop application: [github.com/mh3nj/nobaro](https://github.com/mh3nj/nobaro)
- Original project: [github.com/mh3nj/LifeNote](https://github.com/mh3nj/LifeNote)
