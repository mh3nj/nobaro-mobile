# Changelog

All notable changes to NOBARO (Mobile) are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.1.0] - 2026-12-19

### Added
- **About / info section** in Settings — developer/studio credits, latest-version link, issue-report link
- Professional repository documentation (README, CONTRIBUTING, ARCHITECTURE, CHANGELOG, ROADMAP, SECURITY, SUPPORT, CODE_OF_CONDUCT, LICENSE) and GitHub issue/PR templates
- New logo assets: `Asset 19.svg` for the app icon, `Asset 22.svg` for in-app logo (reacts to theme color)
- Adaptive launcher icons with monochrome variant; background `#2563eb`

### Changed
- In-app logo now reacts to the current theme color via `flutter_svg`
- Version bump to 2.1.0

### Fixed
- (none)

## [2.0.0] - 2026-12-17

### Added
- **Flutter mobile port** of NOBARO with splash and onboarding screens
- Android launcher icons generated from the new logo
- `flutter_svg` integration for theme-reactive in-app logo

### Changed
- Migrated mobile UI to use the new SVG logo assets

---

## Desktop companion

See the desktop repository's [CHANGELOG](https://github.com/mh3nj/nobaro/blob/main/CHANGELOG.md) for the Rust/Tauri history.