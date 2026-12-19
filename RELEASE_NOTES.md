# NOBARO Mobile 2.0.0

NOBARO Mobile 2.0.0 is the new Flutter mobile release. It is developed
separately from the Rust and Tauri desktop app, with a shared data model and
JSON storage format.

## Features

- Journaling with mood tracking.
- Writing streaks, experience points, levels, and achievements.
- Sealed letters, note search, calendars, and writing statistics.
- Reusable templates and five themes.
- English and Farsi interface with right-to-left text support.
- Local backups and note exports.
- Settings section with project credits and links.
- Adaptive app icons and a theme-aware in-app logo.

## Build

Install the Flutter SDK, then run:

```bash
flutter pub get
flutter build apk --release
```

The APK is written to
`build/app/outputs/flutter-apk/app-release.apk`.

## Links

- Mobile app: [github.com/mh3nj/nobaro-mobile](https://github.com/mh3nj/nobaro-mobile)
- Desktop app: [github.com/mh3nj/nobaro](https://github.com/mh3nj/nobaro)
- Original project: [github.com/mh3nj/LifeNote](https://github.com/mh3nj/LifeNote)
