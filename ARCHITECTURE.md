# Architecture

NOBARO is two separate applications that share a concept and a data format, not a monolith.

I made this choice deliberately. A note-taking app used on a phone has different constraints than one used on a desktop. Rather than compromise both, I built each from scratch for its environment.

---

## Mobile (Flutter)

```
nobaro-mobile/
├── lib/
│   ├── main.dart           # Entry point
│   ├── core/               # Constants, models, pure logic
│   ├── features/           # Screens and feature modules
│   │   ├── splash/         # Splash screen
│   │   ├── onboarding/     # Onboarding
│   │   ├── settings/       # Settings screen
│   │   └── ...
│   └── ...
├── android/                # Android build config
├── assets/                 # Logo, images, fonts
└── pubspec.yaml            # Flutter dependencies
```

The mobile app is a standard Flutter project targeting Android (and more), built with the same data model and JSON storage format so notes stay portable between desktop and mobile.

### Why Flutter

One codebase, native feel on every platform. Touch-first, swipe gestures, adaptive layouts. For a solo project that wants to ship on phones, that matters more than anything else.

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
| `notes/*.json` | Individual notes with content, mood, timestamps, media refs |
| `player.json` | Player state: XP, level, streak, settings, last open |
| `achievements.json` | Unlocked achievements and progress |
| `letters.json` | Sealed/future-dated letters |
| `backup/` | Timestamped snapshot of the above |

### Why JSON, not SQLite

- Human-readable. You can open a note file in any text editor.
- Git-friendly. Diff and version your notes.
- No schema migrations. Add a field and old files still work.
- The data volume is small. A lifetime of notes fits in a few megabytes.

The tradeoff is that querying requires loading files into memory. For a personal note app, that's fine.

---

## Encryption

Export uses a simple XOR cipher with a user-provided passphrase. The `.lne` format is:

```
NOBARO_ENCRYPTED_V1
<base64-encoded XOR-ciphered JSON>
```

This is not military-grade. It's enough to keep casual eyes out. If you need real encryption, use a tool like GnuPG on the exported file.

---

## Why Two Apps?

One codebase serving desktop and mobile usually means compromises. I'd rather have:

- A desktop app that feels like a desktop app (keyboard-driven, resizable windows, system tray)
- A mobile app that feels like a mobile app (touch-first, swipe gestures, adaptive layouts)

Sharing the data format means notes are portable. That's the only coupling I need.