# Architecture

NOBARO Mobile is a Flutter application for Android. It is developed
independently from the Rust and Tauri desktop application in the
[NOBARO Desktop repository](https://github.com/mh3nj/nobaro).

## Project structure

```text
lib/
├── core/          # Constants, models, and shared logic
├── data/          # Local repositories and session state
├── design/        # Themes and reusable visual components
├── features/      # Screens and feature-specific UI
└── router/        # Application routes
android/           # Android build configuration
assets/            # Logo and fonts
```

## Local storage

The app uses local file-backed repositories rather than a database server.
Notes are stored as individual JSON files under
`<app documents directory>/Nobaro/Database`. Player settings and achievement
records are also stored as local JSON. Templates and custom ASCII art use
separate JSON files in the app documents directory. The app also maintains
local directories for media, backups, and exports.

Backups and plain-text exports are created on the device. Core journaling
features do not require an account or cloud service.

## Desktop compatibility

The desktop app and mobile app have different local storage layouts and note
schemas. Desktop data is stored in WebView `localStorage`; mobile notes are
stored as individual files. Desktop HotSync packages are not mobile backups,
and the mobile app does not import them or synchronize with the desktop app.

## Desktop encrypted exports

Password-protected `.lne` exports are a desktop feature. The mobile app does
not create or import this format.
