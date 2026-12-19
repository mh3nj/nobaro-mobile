<p align="center">
  <img src="docs/banner/banner.webp" alt="NOBARO Mobile banner"/>
</p>

<h1 align="center">NOBARO Mobile</h1>

<p align="center">
  <em>An offline-first journal for Android.</em>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT"/></a>
  <a href="https://flutter.dev/"><img src="https://img.shields.io/badge/Flutter-3.x-02569B.svg" alt="Flutter"/></a>
  <a href="https://github.com/mh3nj/nobaro-mobile/releases"><img src="https://img.shields.io/badge/Release-v2.0.0-blue.svg" alt="Release v2.0.0"/></a>
  <a href="https://github.com/mh3nj/nobaro"><img src="https://img.shields.io/badge/Desktop-Rust%20%2B%20Tauri-orange.svg" alt="Desktop app"/></a>
  <a href="CONTRIBUTING.md"><img src="https://img.shields.io/badge/Contributions-welcome-brightgreen.svg" alt="Contributions welcome"/></a>
</p>

## About

NOBARO Mobile is a Flutter journaling app for Android. Notes are stored on the
device, and the core writing features do not require an account or cloud
service.

The project began as LifeNote, an early PureBasic journaling app. NOBARO's
first desktop version was written in Python, followed by the Rust and Tauri
desktop app in v2.0.0. NOBARO Mobile was already a Flutter app in v1.0.0;
mobile v2.0.0 is its next major release, not its first Flutter version.

## Features

- Write plain-text notes and add mood tags.
- Track writing streaks, experience points, levels, and achievements.
- Write sealed letters for a future date and review past entries in the timeline.
- Search notes and tags; review calendars, mood graphs, and writing statistics.
- Save and reuse templates, and browse or insert ASCII art.
- Choose from eight themes: Warm Paper, Midnight Ink, Sakura Morning, Coffee
  Notebook, Winter Ink, Ocean Terminal, Library, and Classic DOS.
- Use screensaver mode and text-to-speech.
- Create local backups and export notes as plain text.
- Use updated splash and onboarding branding, adaptive Android launcher icons,
  and project and support links in Settings.

## Quick start

Install the Flutter SDK, then run:

```bash
git clone https://github.com/mh3nj/nobaro-mobile.git
cd nobaro-mobile
flutter pub get
flutter run
```

## Privacy and data

NOBARO stores notes as JSON files on the device. Core features work offline and
do not require an account or cloud service. Backups and exports are managed
locally. The mobile app does not automatically synchronize with the desktop app.

## Building

```bash
flutter pub get
flutter build apk --release
```

The APK is written to
`build/app/outputs/flutter-apk/app-release.apk`.

## Desktop app

The Rust and Tauri desktop app is maintained in a separate repository:
[github.com/mh3nj/nobaro](https://github.com/mh3nj/nobaro). The projects are
maintained separately and do not synchronize data automatically.

## Project history

The original LifeNote project is at
[github.com/mh3nj/LifeNote](https://github.com/mh3nj/LifeNote). The earlier
Flutter mobile version is preserved on the
[`v1-flutter-backup` branch](https://github.com/mh3nj/nobaro-mobile/tree/v1-flutter-backup).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development and contribution
guidelines. Report bugs and request features through
[GitHub Issues](https://github.com/mh3nj/nobaro-mobile/issues).

## Credits

- Development: [mh3nj](https://github.com/mh3nj) and [mh3n.com](https://mh3n.com)
- Logo: [parsegan.com](https://parsegan.com)
- Sponsorship: [dahgan.com](https://dahgan.com)

## License

NOBARO Mobile is licensed under the MIT License. See [LICENSE](LICENSE).
