# Contributing to NOBARO Mobile

Contributions to NOBARO Mobile are welcome. This guide covers issue reports,
development setup, and contribution expectations.

## Code of conduct

Participation in this project is governed by the
[Code of Conduct](CODE_OF_CONDUCT.md).

## Report a problem

Search existing issues and confirm that the problem occurs on the latest
available version. Use the
[bug report template](.github/ISSUE_TEMPLATE/bug_report.yml) and include:

- Device model and Android version.
- App version and whether it is a release APK or a local build.
- Steps to reproduce, expected behavior, and actual behavior.
- Relevant error messages or logs.

Do not include personal journal entries, credentials, or other private
information. Use sample content when reporting a problem.

## Suggest a feature

Use the
[feature request template](.github/ISSUE_TEMPLATE/feature_request.yml).
Describe the user problem, the proposed behavior, and alternatives considered.
Proposals should account for NOBARO's local-first approach and privacy model.

## Development setup

Install the Flutter SDK, then run:

```bash
git clone https://github.com/mh3nj/nobaro-mobile.git
cd nobaro-mobile
flutter pub get
flutter run
```

## Project conventions

- Follow the Dart style guide and format Dart code with `dart format`.
- Use `snake_case` for file names, `camelCase` for identifiers, and
  `PascalCase` for types.
- Keep feature-specific screens and widgets in the appropriate directory under
  `lib/features/`.
- Reuse existing theme, localization, and responsive-layout helpers.
- Add user-visible strings to the localization tables for all supported
  languages.
- Keep changes focused and add tests for new behavior where appropriate.

## Validation

Run the checks relevant to your change:

```bash
flutter analyze
flutter test
flutter build apk --release
```

For interface changes, test the affected flow on an Android device or emulator,
including narrow screen sizes and right-to-left layouts where relevant.

## Pull requests

1. Create a focused branch from `main`.
2. Make the change and add or update relevant tests and documentation.
3. Run the applicable validation commands above.
4. Open a pull request against `main` and complete the
   [pull request template](.github/PULL_REQUEST_TEMPLATE.md).

## Releases

Maintainers coordinate version updates, changelog and release-note edits, APK
builds, and release publication. The release version is defined in
`pubspec.yaml` and `lib/core/constants.dart`.
