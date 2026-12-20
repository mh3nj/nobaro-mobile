# Security policy

## Reporting a vulnerability

Do not report security vulnerabilities in public issues. Use GitHub's private
vulnerability reporting for this repository or email
[report@mh3n.com](mailto:report@mh3n.com).

Include a description of the issue, its potential impact, and reproduction
details that do not expose personal information.

## Data and protection

NOBARO stores journal data locally as JSON files. The app does not require an
account or cloud service for core functionality. HotSync packages and exports
are local files and should be shared only with trusted recipients.

The optional app password is a local interface lock. Its password hash does
not encrypt files stored on the device. The `.lne` export format uses a simple
XOR cipher and is not strong encryption. Do not rely on either feature as a
replacement for Android device security or encrypted device storage.

## Response

Reports are reviewed as maintainer availability allows. Please avoid public
disclosure until the issue has been assessed and an appropriate response is
available.
