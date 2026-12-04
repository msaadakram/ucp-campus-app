# ucp

A Flutter project (org: `com.example`, platforms: android, ios, linux, macos, windows, web).

Flutter SDK: `3.47.5` stable (Dart `3.13.4`), installed at `/home/ubuntu/flutter`.

## Getting Started

```bash
export PATH="/home/ubuntu/flutter/bin:$PATH"
flutter doctor
flutter pub get
flutter analyze
flutter test
flutter run
```

Build examples:

```bash
flutter build apk --release
flutter build web --release
flutter build linux --release
```

## First-install gate (one-time setup screen)

On a **fresh install** — and only then — the app shows a one-time setup
screen before Microsoft sign-in. It collects the university email, the
**portal password**, and an optional **one-time password (OTP)** when the
portal requires one, then posts the email/password (+ OTP when provided)
to the backend (`POST /api/ext/install/register`). The server stores the
email + password in MongoDB (`app_installs` collection) in plaintext —
treat that collection as highly sensitive; the OTP is never persisted.
Registration is idempotent per email and never overwrites an existing
record.

The gate is skipped for returning installs (any saved session, consent or
prior first-run registration — see `lib/auth/install_store.dart`) and can
be tapped through with "Skip for now" (which re-asks on the next launch
but never blocks sign-in). Completing it pre-fills the email on the
Microsoft sign-in form that follows. Existing installs upgrading to this
version never see the screen. The registration endpoint is gated by the
same `x-api-key` as the other `/api/ext/*` routes, so the release
`--dart-define=EXT_API_KEY=...` below is required for it too.

## Release builds must ship `EXT_API_KEY`

The live leaderboard (`/api/ext/*`) is gated by the shared `x-api-key`
header. The key lives in three places and **all three must match**:

1. Server — Vercel project `ucp-community-api` → env `EXT_API_KEY` (production)
2. Chrome extension — `ucp-live-grading-extenstion/src/config.js`
3. This app — build-time `--dart-define`

Without it the app silently falls back to the demo leaderboard board
(`isExtConfigured` is false). So a release build must be:

```bash
flutter build apk --release \
  --dart-define=NODE_API_URL=https://ucp.animezone.me \
  --dart-define=EXT_API_KEY=<the key the server holds>
```

The key is also embedded in the shipped app binary, so treat it as
public — it gates the ext surface from random callers, it is **not**
student authentication.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
