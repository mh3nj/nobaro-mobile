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
first desktop version was written in Python. Version 2.0.0 brings a new
Flutter mobile app alongside the Rust and Tauri desktop app.

## Features

- Write and edit notes with mood tracking.
- Track writing streaks, experience points, levels, and achievements.
- Write sealed letters for a future date.
- Search notes and review calendars, mood graphs, and writing statistics.
- Save and reuse templates.
- Choose from five themes, including QBasic Classic, Green Phosphor, Amber
  Phosphor, Midnight, and Paper.
- Use the interface in English or Farsi, including right-to-left text support.
- Create timestamped backups and export notes.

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
locally.

The export format supports password-protected XOR encryption. XOR is not
strong cryptography and should not be used to protect sensitive information
from a determined attacker.

## Building

```bash
flutter pub get
flutter build apk --release
```

The APK is written to
`build/app/outputs/flutter-apk/app-release.apk`.

## Desktop app

The Rust and Tauri desktop app is maintained in a separate repository:
[github.com/mh3nj/nobaro](https://github.com/mh3nj/nobaro). The apps use a
shared data model and JSON storage format.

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
