# Contributing to NOBARO Mobile

Contributions to NOBARO Mobile are welcome. Please use the guidelines below
when reporting an issue or proposing a change.

## Code of Conduct

Participation in this project is governed by the
[Code of Conduct](CODE_OF_CONDUCT.md).

## Reporting issues

Before opening an issue, search existing reports and confirm that the problem
still occurs in the latest version. Use the
[bug report template](.github/ISSUE_TEMPLATE/bug_report.yml). Include your
device and Android version, steps to reproduce, expected and actual behavior,
and relevant logs or screenshots.

Do not include personal journal entries or other private data in an issue.
Use sample content when describing a problem.

## Suggesting features

Use the
[feature request template](.github/ISSUE_TEMPLATE/feature_request.yml).
Describe the problem, the proposed change, and any alternatives you have
considered. NOBARO is designed for local, private journaling, so proposals
should account for those constraints.

## Development setup

Install the Flutter SDK, then run:

```bash
git clone https://github.com/mh3nj/nobaro-mobile.git
cd nobaro-mobile
flutter pub get
flutter run
```

## Code style

- Follow the official Dart style guide and run `dart format`.
- Use `snake_case` for file names, `camelCase` for variables and functions,
  and `PascalCase` for classes.
- Reuse existing theme values instead of hardcoding colors or fonts in widgets.
- Keep user-visible strings centralized where practical.

## Project structure

```text
lib/            Dart source code
android/        Android build configuration
assets/         Images, logos, and fonts
pubspec.yaml    Flutter dependencies
```

Place new screens and widgets in the relevant feature area under `lib/`.

## Testing

Run the checks that apply to your change:

```bash
flutter analyze
flutter test
flutter build apk --release
```

For UI changes, also run the app on a device or emulator and test the affected
flow.

## Pull requests

1. Create a branch from `main`.
2. Make one focused change and add or update tests where appropriate.
3. Run the relevant checks listed above.
4. Open a pull request against `main` and describe the change and its impact.
5. Update the README if the change affects setup or user-facing behavior.

## Releases

Maintainers update the version in `pubspec.yaml`, add a changelog entry, build
the APK with `flutter build apk --release`, and publish release notes with the
release artifacts.
