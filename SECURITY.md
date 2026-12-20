# Security Policy

This is a small hobby project. I do my best to write secure code, but I can't guarantee prompt fixes.

## Reporting a Vulnerability

Please **do not open a public issue** for security vulnerabilities.

Report privately to the repository owner, either through GitHub's private vulnerability
reporting or by email to **report@mh3n.com**. Include:

- A description of the issue
- Steps to reproduce (if applicable)
- Potential impact

## What to Expect

- I'll acknowledge the issue when I see it.
- Fixes come when they come. This isn't my full-time job, so please be patient.
- If the issue is serious, I'll do my best to prioritize it.

## A note on Nobaro's security model

NOBARO is offline-first: notes are stored as plain JSON on your device and the app
makes no network requests for your data.

- The optional **App Password** (Settings) is a local UI lock. The password is hashed
  with djb2 and compared before unlocking the UI; it does **not** encrypt the JSON
  files at rest.
- The optional **`.lne` export** uses a simple XOR cipher with a passphrase to keep
  casual eyes out; it is not military-grade encryption.
- **HotSync packs** (`.nobaro-pack.json`) are plain local files — share them only
  with devices you trust.

Thanks for looking out.
