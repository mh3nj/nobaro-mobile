<p align="center">
  <img src="doc/banner/banner.webp" alt="NOBARO banner"/>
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
- [📸 Screenshots](#-screenshots)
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

It's a **Flutter mobile app** with a **Rust + Tauri v2 desktop companion**, in **v2.0.0** feature parity with the desktop app. You write notes, tag them with moods, and the app quietly keeps track of streaks, XP, and the patterns of your life over time.

> Why "NOBARO"? It sounds like **"no bar"** — no barriers, no subscriptions, no nonsense. The tagline *"Your Digital Soul"* is a joke we're only half-serious about.

---

## ✨ Features

**Writing**
- 📝 **Unlimited notes per day** — write as many as a day actually needs
- 😊 **Mood tracking** — tag every note with a mood (`:D` `:)` `:|` `:(` `;(`)
- 🎨 **ASCII art gallery** — browse built-in art, search by name, and create, edit, delete and inject your own
- 🧩 **Templates** — save and reuse note templates with `{DATE}` / `{DAY_OF_WEEK}` placeholders
- 🖊️ **Rich editor toolbar** — formatting helpers, stamps, links, attachments, TTS read-aloud

**Memory**
- 🔒 **Sealed letters** — write a letter to your future self and lock it until a chosen date; due letters announce themselves at startup
- ✉️ **Unsent letters** — write the letters you'll never send
- 🔗 **Link thread** — link related notes together with `[LINK]` / GOTO memory thread
- 📅 **"This day last year"** — NOBARO reminds you what you were feeling one year ago (if a normal note exists for that date)

**Insight & History**
- 🗂️ **Past Notes (History)** — browse and filter all previous entries
- 📊 **Stats & Achievements** — overview tab + full achievements list; XP, 11 levels, streaks and mood breakdown
- 📆 **Calendar view** — month calendar with Gregorian and optional Pahlavi (Shahanshahi) modes
- 🟩 **Year in Pixels** — 365-day ANSI quilt of your year
- 📖 **This Month in History** — a month's worth of memories in one view
- 🔤 **Word Frequency** — see which words you return to
- 🌧️ **Mood Graph** — 60-day mood strip on Today and 180-day graph in Mood & Stats
- 🎯 **Focus Sprint Timer** — Pomodoro-style writing sprints with XP

**Export & Sync**
- 📤 **Export** — Plain Text (`.txt`), Markdown (`.md`), encrypted (`.lne`), annual review (`.txt`), plus `.lne` decrypt/view
- 📦 **Mobile HotSync** — local `.nobaro-pack.json` export & merge, and theme-set export; no cloud account needed
- 📥 **Import v2 notes** — bring in `NOBARO_NOTES.TXT` from v2 backups via 7-line block parser

**Retro Tools & Companions**
- 📼 **Cassette Voice Recorder** — record a voice tape and attach it to a note (`RECORD_AUDIO`)
- 🎨 **Theme Gallery** — **39 themes** (5 QBasic retro + 34 mh3nj themes) with live preview and filtering
- 🐾 **Pixel Pet Studio** — 6 companions (BitCat, DosDog, Nibbles, Simorgh, Beeper, Slime86) with type, size and speed settings; pets roam the app
- 🎹 **QBasic sound effects** — synthesized retro beeps, optional mechanical key clicks, startup/save/level-up/letter melodies
- 📺 **CRT Monitor mode** — scanlines and phosphor vignette overlay
- 💾 **Screensaver** — retro idle screensaver

**Personalization & Settings**
- ⚙️ **Desktop-parity Settings** — theme, UI language, default text direction (LTR/RTL), auto-save interval, daily word goal, daily quote toggle, last-year notice toggle, retro sound toggle, CRT toggle, key-click toggle, Pahlavi calendar mode, pixel pet options, app password, and v2 import
- 🌐 **7 UI languages** — English, Farsi (فارسی), German (Deutsch), Korean (한국어), Chinese (中文), Japanese (日本語), Arabic (العربية), with full RTL handling and localized writing prompts
- 🔐 **App password gate** — optional lock screen when launching the app
- ℹ️ **About window** — standalone Help → About window with credits, links and latest-version pointers
- 🏆 **Achievements** — unlockable badges shown in **Stats & Achievements**, not mixed into Settings

**Motivation**
- ⚡ **XP & levels** — earn XP for writing; level up through 11 ranks from BEGINNER to TRANSCENDENT
- 🔥 **Streaks** — daily writing streaks with XP bonuses

**Design**
- 📱 **Responsive layout** — touch-first layouts, horizontally scrollable toolbars/menus, clamped text scaling, scrollable modal content and adaptive settings rows for narrow phones through tablets
- 🖼️ **Launcher icon** — generated from the final logo with adaptive foreground, monochrome, round and legacy icons on cream `#f5ebd2`

---

## 📸 Screenshots

<p align="center"><em>A quick tour of NOBARO Mobile v2.0.0 — every screen works fully offline.</em></p>

<table>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Main%20screen.webp" alt="NOBARO Today screen" width="340"/><br/>
      <strong>Today</strong><br/>
      <sub>Your daily dashboard — mood graph, level, streak, today's entries and a daily quote.</sub>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Editor.webp" alt="NOBARO editor" width="340"/><br/>
      <strong>Editor</strong><br/>
      <sub>A distraction-free retro editor with moods, a formatting toolbar and daily word-goal progress.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Settings%201.webp" alt="NOBARO settings top" width="340"/><br/>
      <strong>Settings — General</strong><br/>
      <sub>Theme, UI language, text direction, auto-save and daily word goal, with live preview.</sub>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Settings%202.webp" alt="NOBARO settings bottom" width="340"/><br/>
      <strong>Settings — Personal</strong><br/>
      <sub>Pixel Pet options, app password, v2 import and Save &amp; Close.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Stats.webp" alt="NOBARO stats" width="340"/><br/>
      <strong>Stats</strong><br/>
      <sub>Total notes, words, streaks, XP progress and your current rank at a glance.</sub>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Achievements.webp" alt="NOBARO achievements" width="340"/><br/>
      <strong>Achievements</strong><br/>
      <sub>Unlockable badges for streaks, moods, media, long notes and more.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Calendar.webp" alt="NOBARO calendar" width="340"/><br/>
      <strong>Calendar</strong><br/>
      <sub>A month calendar of your writing history, with Gregorian and Pahlavi modes.</sub>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Year%20in%20pixels.webp" alt="NOBARO year in pixels" width="340"/><br/>
      <strong>Year in Pixels</strong><br/>
      <sub>A 365-day ANSI quilt — every block is a day from your year.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Mood%20graph.webp" alt="NOBARO mood graph" width="340"/><br/>
      <strong>Mood Graph</strong><br/>
      <sub>A long-range mood graph with a mood breakdown for your recent months.</sub>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Word%20frequency.webp" alt="NOBARO word frequency" width="340"/><br/>
      <strong>Word Frequency</strong><br/>
      <sub>The words you return to most, ranked from across your notes.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Timeline.webp" alt="NOBARO past notes timeline" width="340"/><br/>
      <strong>Past Notes</strong><br/>
      <sub>Browse and search every previous entry in a retro timeline.</sub>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Search%20memories.webp" alt="NOBARO search memories" width="340"/><br/>
      <strong>Search Memories</strong><br/>
      <sub>Full-text search across all saved notes and tags.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Theme%20gallery.webp" alt="NOBARO theme gallery" width="340"/><br/>
      <strong>Theme Gallery</strong><br/>
      <sub>39 themes — 5 QBasic retro and 34 mh3nj palettes, with live preview.</sub>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Ascii%20gallery.webp" alt="NOBARO ASCII gallery" width="340"/><br/>
      <strong>ASCII Art Gallery</strong><br/>
      <sub>Built-in retro art, plus your own creations ready to inject into a note.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Templates.webp" alt="NOBARO templates" width="340"/><br/>
      <strong>Templates</strong><br/>
      <sub>Reusable note templates with date and weekday placeholders.</sub>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Cassette%20voice%20recorder.webp" alt="NOBARO cassette voice recorder" width="340"/><br/>
      <strong>Cassette Voice Recorder</strong><br/>
      <sub>Record a voice tape and attach it straight to a note.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Sync.webp" alt="NOBARO mobile HotSync" width="340"/><br/>
      <strong>Mobile HotSync</strong><br/>
      <sub>Local <code>.nobaro-pack.json</code> export and merge — no cloud account needed.</sub>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Farsi%20lang.webp" alt="NOBARO Farsi RTL interface" width="340"/><br/>
      <strong>Farsi &amp; RTL</strong><br/>
      <sub>Full right-to-left support with 7 UI languages and localized writing prompts.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/Help.webp" alt="NOBARO help screen" width="340"/><br/>
      <strong>Help</strong><br/>
      <sub>In-app help with shortcuts, special features and the privacy promise.</sub>
    </td>
    <td width="50%" align="center" valign="top">
      <img src="doc/screenshots/About.webp" alt="NOBARO about window" width="340"/><br/>
      <strong>About</strong><br/>
      <sub>Version, credits and links to the desktop app, mobile repo and issue tracker.</sub>
    </td>
  </tr>
</table>

<p align="center"><sub>Screenshots live in <code>doc/screenshots/</code> — keep them refreshed after UI changes.</sub></p>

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
- Automatic timestamped backups, plus manual/local exports
- Optional app password gate for the UI (local lock, not data encryption)
- Optional XOR passphrase encryption for exported archives (`.lne`)
- HotSync packs are local files (`.nobaro-pack.json`) — share or move them yourself

**You own your words. Always.**

---

## 🏗️ Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md).

---

## 🛠️ Building from Source

```bash
flutter pub get
flutter analyze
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
