# NOBARO Mobile 2.0.0

NOBARO Mobile 2.0.0 is the next major release of the existing Flutter app,
following mobile v1.0.0. It is maintained separately from the Rust and Tauri
desktop app and stores notes locally on the device.

## Features

- Plain-text journaling with mood tracking.
- Writing streaks, experience points, levels, and achievements.
- Sealed letters, a writing timeline, note and tag search, calendars, mood
  graphs, and writing statistics.
- Reusable templates, an ASCII art gallery, and screensaver mode.
- Eight themes and text-to-speech.
- Local backups and plain-text exports.
- Updated theme-aware SVG branding, Android launcher icons, and project and
  support links in Settings.

This release does not add desktop-package import or automatic synchronization
with the desktop app.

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
