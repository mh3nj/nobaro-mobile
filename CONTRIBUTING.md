# Contributing to NOBARO (Mobile)

First off — thank you for taking the time to contribute. ❤️

NOBARO is a small, passion-driven project. Whether you're fixing a typo, reporting a bug, proposing a feature, or writing code, every contribution matters.

---

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [How Can I Contribute?](#how-can-i-contribute)
  - [Reporting Bugs](#reporting-bugs)
  - [Suggesting Features](#suggesting-features)
  - [Writing Code](#writing-code)
- [Development Setup](#development-setup)
- [Code Style](#code-style)
- [Project Structure](#project-structure)
- [Testing](#testing)
- [Pull Request Process](#pull-request-process)
- [Commit Guidelines](#commit-guidelines)
- [Release Process](#release-process)

---

## Code of Conduct

This project and everyone participating in it is governed by our [Code of Conduct](CODE_OF_CONDUCT.md). By participating, you are expected to uphold this code. Please report unacceptable behavior to the maintainers.

---

## How Can I Contribute?

### Reporting Bugs

Before creating a bug report:

1. **Search existing issues** — your bug may already be reported (and possibly fixed).
2. **Check the latest release** — the bug may already be resolved on `main`.
3. **Reproduce the bug** — try to find the smallest, most reliable way to trigger it.

Then open an issue using our [Bug Report template](.github/ISSUE_TEMPLATE/bug_report.yml). A great bug report includes:

- Your **device** and **Android version** (or whether you're using an emulator)
- The **steps to reproduce**
- What you **expected** to happen vs. what **actually** happened
- Any **error messages**, logs, or screenshots
- Whether the problem happens on a fresh install or an existing one

> ⚠️ **Please do not include personal diary data in bug reports.** If a note is involved, reproduce with a dummy note.

### Suggesting Features

Open a [Feature Request](.github/ISSUE_TEMPLATE/feature_request.yml) and tell us:

- **What** you want to happen
- **Why** — the problem it solves for you
- **How** it could fit NOBARO's philosophy (offline, private, simple, retro-souled)

Big ideas are welcome — but please be ready to discuss design before we write code.

### Writing Code

Unsure where to start? Look for issues labelled `good first issue` or `help wanted`. If you want to work on something, **comment on the issue first** so we don't duplicate effort.

---

## Development Setup

```bash
# Requires Flutter SDK (https://docs.flutter.dev/get-started/install)
git clone https://github.com/mh3nj/nobaro-mobile.git
cd nobaro-mobile

flutter pub get
flutter run
```

---

## Code Style

Match the existing code. When in doubt, follow these rules:

- **Dart/Flutter**: follow the official Dart style guide; run `dart format`
- **Naming**: `snake_case` for files, `camelCase` for variables/functions, `PascalCase` for classes
- **Strings / localization**: never hardcode user-visible labels in new screens — add keys to the desktop `assets/lang.ts` source tables, regenerate `lib/core/constants/strings.dart`, and call `Strings.t('key')`. Every key must exist in all 7 languages (en, fa, de, ko, zh, ja, ar)
- **Theme**: never hardcode colors or fonts in a widget — use `NobaroTheme.of(context)` and `DesktopColors.of(theme.name)`; use the shared `RetroModal` kit from `lib/design/retro_modal.dart`
- **Responsive**: use `Expanded` / `Flexible` / `Wrap` / scroll views; test narrow phone widths, large text scale, and RTL languages
- **Keep it simple.** NOBARO's soul is a blue screen and a cursor — not a dependency tree.

---

## Project Structure

```
lib/
  main.dart        Entry point, overlays (password gate, CRT, pet), routes
  router/          Named route constants
  core/            Constants, models, localization tables, pure logic & utils
  data/            SessionState + JSON repositories
  design/          Themes, RetroModal kit, CRT overlay, pet widgets, paper
  features/        Self-contained screens (today, editor, settings, about,
                   history, stats, calendar, letters, export, cassette, focus,
                   theme_gallery, hotsync, pixel_pet, ...)
android/           Android build config + launcher icons
assets/            Logo, fonts
doc/               Banner, logo exports, screenshots
pubspec.yaml       Flutter dependencies
```

New features should be self-contained: a screen/widget in `lib/features/` plus any needed state. Use `SessionState` for persisted data and `Strings.t` for labels.

> Information architecture note: **Settings** lives in `features/settings` (File menu → Settings / F12 Settings), **About** is a standalone window in `features/about` (Help → About), and achievements live in **Stats & Achievements** (`features/stats`). Keep these separate.

---

## Testing

```bash
flutter analyze
flutter test
flutter build apk --release
```

Smoke-test the app on a device or emulator and exercise the feature you touched.

---

## Pull Request Process

1. **Fork** the repo and create your branch from `main`:

   ```bash
   git checkout -b fix/describe-the-fix
   ```

2. **Commit** your changes with a clear message (see [Commit Guidelines](#commit-guidelines)).
3. **Test** — run analyze, tests, and a manual smoke test.
4. **Push** and open a PR against `main`, using the [Pull Request template](.github/PULL_REQUEST_TEMPLATE.md).
5. A maintainer will review. Be patient — it's a small project run by real humans.

### PR Checklist

- [ ] My code follows the project's code style
- [ ] I added a `CHANGELOG.md` entry (under "Unreleased")
- [ ] I tested the change manually (`flutter run`)
- [ ] I updated the README if the change affects usage

---

## Commit Guidelines

- Write concise, descriptive commit messages: *what* changed and *why*
- One logical change per commit
- Use the present tense ("Add", "Fix", not "Added", "Fixed")
- Example: `Fix streak counter resetting after midnight`

---

## Release Process

Maintainers only:

1. Bump `version` in `pubspec.yaml` and keep `AppConstants.appVersion` in `lib/core/constants.dart` in sync, then add a `CHANGELOG.md` entry
2. Run `flutter analyze` and `flutter test`
3. Build: `flutter build apk --release`
4. Write a `RELEASE_NOTES.md` for the tag
5. Upload the APK to GitHub Releases

---

## Thank You

NOBARO is built in the open, for the love of it. Every issue filed, every PR merged, every kind word — it all matters.

`10 PRINT "you matter"`
`20 GOTO 10`