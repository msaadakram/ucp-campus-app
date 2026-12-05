# Android release signing

Public signing material is tracked; **private signing material is not**.

## Tracked, safe to push
- `signing/ucp-upload-cert.pem` — public upload certificate for Play Console upload-key reset.
- `CERTIFICATE-FINGERPRINTS.md` — current/legacy SHA-1 + SHA-256 fingerprints, app identity, Play app id, Play App Signing info.
- `android/app/build.gradle.kts` — release signing config; **no keystore passwords**.
- `android/key.properties.example` — template for local signing credentials.
- `.gitignore` — ignores `android/key.properties`, `*.keystore`, `*.jks`, `*.p12`.
- `android/app/build.gradle.kts` — no debug-key fallback for release builds.

## NOT tracked, back up separately
- `/home/ubuntu/ucp-release.keystore` (or `.jks` / `.p12`) — **private keystore**.
- `/home/ubuntu/ucp-signing-backup/ucp-release.keystore` — keep an offline backup too.
- `android/key.properties` — local alias + store/key passwords.
- Any CI secrets: `UCP_RELEASE_KEYSTORE`, `UCP_RELEASE_STORE_PASSWORD`, `UCP_RELEASE_KEY_ALIAS`, `UCP_RELEASE_KEY_PASSWORD`, `UCP_RELEASE_STORE_TYPE`.

Do **not** commit private keys or keystore passwords. The public `.pem` in `signing/` cannot sign a build and cannot restore a lost private key.

## Local setup
```bash
cp android/key.properties.example android/key.properties
# edit android/key.properties: storeFile, storePassword, keyAlias, keyPassword, storeType
# restore the matching private keystore, e.g. /home/ubuntu/ucp-release.keystore
```

CI can use environment variables instead of `android/key.properties`.

## Verify keystore
```bash
keytool -list -v -keystore /home/ubuntu/ucp-release.keystore
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```
Compare SHA-1 with `CERTIFICATE-FINGERPRINTS.md` / Play Console. For the current key, expect `34:DA:78:C9:46:D3:33:21:43:B6:B9:CB:FD:06:89:9A:8F:00:DE:FD`.

## Build release
```bash
flutter clean
flutter pub get
flutter build appbundle --release \
  --dart-define=NODE_API_URL=https://ucp.animezone.me \
  --dart-define=EXT_API_KEY="$EXT_API_KEY"
```
Upload `build/app/outputs/bundle/release/app-release.aab`, not a downloaded/pixeldrain copy.

## If Play says wrong upload key
Play expects `99:3A…`, but the `99:3A…` **private keystore is lost**. Use **Play upload key reset** with `signing/ucp-upload-cert.pem`, then upload an AAB signed with the current `34:DA…` key. You cannot restore `99:3A…` from GitHub, a `.pem`, or a fingerprint.
