<p align="center">
  <img src="doc/banner/banner.webp" alt="NOBARO Mobile banner"/>
</p>

<h1 align="center">NOBARO Mobile</h1>

<p align="center">
  <em>Your Digital Soul, an offline journal for Android.</em>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT"/></a>
  <a href="https://flutter.dev/"><img src="https://img.shields.io/badge/Flutter-Dart-02569B.svg" alt="Flutter and Dart"/></a>
  <a href="https://github.com/mh3nj/nobaro-mobile/releases"><img src="https://img.shields.io/badge/Version-v2.0.0-blue.svg" alt="Version 2.0.0"/></a>
  <a href="https://github.com/mh3nj/nobaro"><img src="https://img.shields.io/badge/Desktop-Rust%20%2B%20Tauri-orange.svg" alt="Desktop application"/></a>
</p>

## Overview

NOBARO Mobile is an offline-first Flutter journal for Android. It keeps notes
and personal settings on the device, with tools for writing, reflection,
search, review, export, and customization.

Version 2.0.0 brings the mobile app to feature parity with NOBARO Desktop while
retaining a mobile-focused Flutter implementation. The desktop and mobile apps
are separate; there is no automatic cloud synchronization. Notes can be
transferred manually using NOBARO HotSync packages.

The project began as LifeNote, an early PureBasic application. LifeNote later
inspired NOBARO Desktop v1, written in Python, and the Rust and Tauri Desktop
v2.0.0 release. NOBARO Mobile was already built with Flutter in v1.0.0; mobile
v2.0.0 continues and substantially expands that app.

## Features

### Journal and editor

- Write multiple dated entries and assign moods and tags.
- Autosave entries using the configured interval.
- Use writing templates, insert ASCII art, link related notes, and read entries
  aloud with text-to-speech.
- Record voice tapes and attach them to notes.
- Seal letters for a future date or keep unsent letters.
- Track word goals, experience points, levels, streaks, and achievements.

### History and reflection

- Browse past notes and search their content and tags.
- Filter archive searches by included words, excluded words, tags, moods, and
  date ranges.
- Review writing statistics, achievements, and mood history.
- Browse Gregorian or Pahlavi calendar views.
- Review the year with Year in Pixels, or revisit entries from a selected month.
- Explore word-frequency results and 60-day or 180-day mood graphs.
- Use gap-filling prompts, due-letter reminders, and "this day last year"
  reminders.
- Run a focus sprint timer and earn experience for completed sessions.

### Export and transfer

- Export notes as plain text, Markdown, encrypted `.lne` files, or annual
  reviews.
- Open and decrypt `.lne` exports in the app.
- Import notes from the NOBARO v2 seven-line text backup format.
- Export and merge local `.nobaro-pack.json` HotSync packages.
- Export the set of NOBARO themes for manual transfer.

HotSync is a manual file-based workflow. The applications do not synchronize
automatically, and HotSync files should be transferred and merged by the user.

### Themes and personalization

- Choose from 39 themes, including five retro palettes.
- Use English, Farsi, German, Korean, Chinese, Japanese, or Arabic, with
  right-to-left layout support for Farsi and Arabic.
- Configure the Pahlavi calendar, auto-save interval, daily word goal, daily
  quote, and last-year reminder.
- Set an optional app password gate.
- Enable synthesized retro sounds, key-click sounds, and a CRT scanline
  overlay.
- Configure one of six pixel pets in Pet Studio.
- Use the responsive interface on phones and larger Android screens.

## Screenshots

Screenshots below show the mobile v2.0.0 feature set. Full-size images are in
[`doc/screenshots`](doc/screenshots).

<table>
  <tr>
    <td align="center"><img src="doc/screenshots/Main%20screen.webp" alt="Today dashboard" width="300"/><br/><strong>Today</strong></td>
    <td align="center"><img src="doc/screenshots/Editor.webp" alt="Journal editor" width="300"/><br/><strong>Editor</strong></td>
    <td align="center"><img src="doc/screenshots/Settings%201.webp" alt="General settings" width="300"/><br/><strong>Settings</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="doc/screenshots/Calendar.webp" alt="Calendar" width="300"/><br/><strong>Calendar</strong></td>
    <td align="center"><img src="doc/screenshots/Year%20in%20pixels.webp" alt="Year in Pixels" width="300"/><br/><strong>Year in Pixels</strong></td>
    <td align="center"><img src="doc/screenshots/Stats.webp" alt="Writing statistics" width="300"/><br/><strong>Statistics</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="doc/screenshots/Word%20frequency.webp" alt="Word frequency" width="300"/><br/><strong>Word Frequency</strong></td>
    <td align="center"><img src="doc/screenshots/Theme%20gallery.webp" alt="Theme gallery" width="300"/><br/><strong>Theme Gallery</strong></td>
    <td align="center"><img src="doc/screenshots/Cassette%20voice%20recorder.webp" alt="Cassette voice recorder" width="300"/><br/><strong>Voice Recorder</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="doc/screenshots/Sync.webp" alt="Mobile HotSync" width="300"/><br/><strong>Mobile HotSync</strong></td>
    <td align="center"><img src="doc/screenshots/Farsi%20lang.webp" alt="Farsi right-to-left interface" width="300"/><br/><strong>Farsi and RTL</strong></td>
    <td align="center"><img src="doc/screenshots/Timeline.webp" alt="Past notes timeline" width="300"/><br/><strong>Past Notes</strong></td>
  </tr>
</table>

## Installation and development

Install the Flutter SDK, then run the app from a local checkout:

```bash
git clone https://github.com/mh3nj/nobaro-mobile.git
cd nobaro-mobile
flutter pub get
flutter run
```

Build a release APK with:

```bash
flutter build apk --release
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.

## Privacy and security

Journal data and settings are stored locally as JSON files. Core features do
not require an account or cloud service. HotSync and exports are files created
on the device; moving them to another device is a manual action.

The optional app password is a local interface lock and does not encrypt data
stored on the device. The `.lne` export format uses a simple XOR cipher and
should not be treated as strong encryption. See [SECURITY.md](SECURITY.md) for
details.

## Related projects

- Desktop application: [github.com/mh3nj/nobaro](https://github.com/mh3nj/nobaro)
- Original project: [github.com/mh3nj/LifeNote](https://github.com/mh3nj/LifeNote)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development guidance. Report bugs
and suggest features through
[GitHub Issues](https://github.com/mh3nj/nobaro-mobile/issues).

## Credits

- Development: [mh3nj](https://github.com/mh3nj) and [mh3n.com](https://mh3n.com)
- Logo: [parsegan.com](https://parsegan.com)
- Sponsorship: [dahgan.com](https://dahgan.com)

## License

NOBARO Mobile is licensed under the MIT License. See [LICENSE](LICENSE).
