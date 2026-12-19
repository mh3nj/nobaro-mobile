# Issues

Use GitHub Issues to report bugs or request features for NOBARO Mobile.
Before opening an issue, search existing reports and confirm that you are
using the latest version on a supported Android release.

## Bug reports

Use the [bug report template](.github/ISSUE_TEMPLATE/bug_report.yml). Include:

- Device model and Android version.
- App version.
- Steps to reproduce the problem.
- Expected and actual behavior.
- Relevant logs, screenshots, or screen recordings.

Use sample content. Do not share personal journal entries or other private
data in public issues.

For Flutter crash logs, attach only the relevant output from:

```bash
adb logcat | grep -i flutter
```

## Feature requests

Use the [feature request template](.github/ISSUE_TEMPLATE/feature_request.yml).
Describe the problem, the proposed solution, and any alternatives you have
considered.

## Issue labels

- `bug`: a reported defect.
- `enhancement`: a feature request.
- `good first issue`: a task suitable for a new contributor.
- `help wanted`: a task where contributions are welcome.

Issues are reviewed as maintainer time allows. Please do not include security
vulnerabilities in public issues. See [SECURITY.md](SECURITY.md) for private
reporting instructions.
