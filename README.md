<p align="center">
  <img src="docs/banner/banner.webp" alt="NOBARO banner"/>
</p>

<h1 align="center">NOBARO (Mobile)</h1>

<p align="center">
  <em>Your Digital Soul — a peaceful, offline note engine.</em>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT"/></a>
  <a href="https://flutter.dev/"><img src="https://img.shields.io/badge/Flutter-3.x-02569B.svg" alt="Flutter"/></a>
  <a href="https://github.com/mh3nj/nobaro"><img src="https://img.shields.io/badge/Desktop-Rust%20%2B%20Tauri-orange.svg" alt="Desktop"/></a>
  <a href="CONTRIBUTING.md"><img src="https://img.shields.io/badge/PRs-welcome-brightgreen.svg" alt="PRs Welcome"/></a>
</p>

---

> ## 📖 A note from the author
>
> **NOBARO was inspired by [github.com/mh3nj/lifenote](https://github.com/mh3nj/lifenote)** — written from **PureBasic to pure Python**, and now with a **Flutter mobile companion**.
>
> This repository is also the project's **professional GitHub repo template** — the exact structure, docs and workflows NOBARO follows :))
>
> **This is a full rebrand and a full redesign.** Same soul, brand-new body.

---

## 📑 Table of Contents

- [💙 What is NOBARO?](#-what-is-nobaro)
- [✨ Features](#-features)
- [🚀 Quick Start](#-quick-start)
- [🔒 Privacy & Data](#-privacy--data)
- [🏗️ Architecture](#️-architecture)
- [🛠️ Building from Source](#️-building-from-source)
- [🖥️ Desktop Companion](#️-desktop-companion)
- [🗺️ Roadmap](#️-roadmap)
- [🤝 Contributing](#-contributing)
- [🙏 Credits](#-credits)
- [📄 License](#-license)

---

## 💙 What is NOBARO?

NOBARO is a note engine for people who want their thoughts to live **on their own machine**. No cloud. No accounts. No ads. No algorithm telling you what to write.

It's a **Flutter mobile app** with a **Rust + Tauri v2 desktop companion**. You write notes, tag them with moods, and the app quietly keeps track of streaks, XP, and the patterns of your life over time.

> Why "NOBARO"? It sounds like **"no bar"** — no barriers, no subscriptions, no nonsense. The tagline *"Your Digital Soul"* is a joke we're only half-serious about.

---

## ✨ Features

**Writing**
- 📝 **Unlimited notes per day** — write as many as a day actually needs
- 😊 **Mood tracking** — tag every note with a mood (`:D` `:)` `:|` `:(` `;(`)
- 🎨 **ASCII art gallery** — browse built-in art, search by name, and create, edit, delete and inject your own

**Motivation**
- ⚡ **XP & levels** — earn XP for writing; level up through 11 ranks from BEGINNER to TRANSCENDENT
- 🏆 **Achievements** — unlockable badges for streaks, media, long notes, and more
- 🔥 **Streaks** — daily writing streaks with XP bonuses

**Memory**
- 🔒 **Sealed letters** — write a letter to your future self and lock it until a chosen date
- ✉️ **Unsent letters** — write the letters you'll never send
- 📅 **"This day last year"** — NOBARO quietly reminds you what you were feeling one year ago

**Tools**
- 🔍 **Search** — full-text grep across every note
- 📊 **Stats & analytics** — overview, mood graphs, calendars, word frequency
- 🧩 **Templates** — save and reuse note templates
- 🎨 **Themes** — QBasic Classic, Green Phosphor, Amber Phosphor, Midnight, Paper
- 🌐 **Bilingual UI** — English and Farsi with RTL support
- ⏱️ **Autosave** — configurable interval-based saving
- 📱 **App icon** — generated from Asset 19; in-app logo reacts to theme color

---

## 🚀 Quick Start

```bash
# Requires Flutter SDK
git clone https://github.com/mh3nj/nobaro-mobile.git
cd nobaro-mobile

flutter pub get
flutter run
```

---

## 🔒 Privacy & Data

NOBARO is **offline-first by design**:

- No internet connection, ever
- No accounts, no telemetry, no tracking
- All data is plain JSON on *your* device
- Automatic timestamped backups
- Optional password + XOR encryption for exported archives (`.lne`)

**You own your words. Always.**

---

## 🏗️ Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md).

---

## 🛠️ Building from Source

```bash
flutter pub get
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

---

## 🖥️ Desktop Companion

Take your soul to the big screen. The Rust + Tauri v2 desktop version lives at:

👉 **[github.com/mh3nj/nobaro](https://github.com/mh3nj/nobaro)**

It shares the same data model and JSON storage format, so your notes stay portable.

---

## 🗺️ Roadmap

See [ROADMAP.md](ROADMAP.md).

---

## 🤝 Contributing

Contributions are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md).

---

## 🙏 Credits

- **Developed by** — [github.com/mh3nj](https://github.com/mh3nj) · [mh3n.com](https://mh3n.com)
- **Logo designed by** — [parsegan.com](https://parsegan.com)
- **Sponsored by** — [dahgan.com](https://dahgan.com)

---

## 📄 License

MIT. See [LICENSE](LICENSE).

You can use, modify, and distribute this software freely. Attribution is appreciated but not required.

---

<p align="center">
  <code>10 PRINT "you matter"</code><br/>
  <code>20 GOTO 10</code>
</p>