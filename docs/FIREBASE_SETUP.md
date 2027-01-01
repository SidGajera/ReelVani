# Firebase Setup (Per-Flavor Android Apps)

Use **one** Firebase project with three Android apps:
- **dev**: `com.gajera.reelvani.dev`
- **staging**: `com.gajera.reelvani.staging`
- **prod**: `com.gajera.reelvani`

Never commit `google-services.json` files to git (already listed in `apps/mobile/.gitignore`).

## 1. Install FlutterFire CLI
```bash
dart pub global activate flutterfire_cli
firebase login
```

## 2. Configure each flavor
```bash
cd apps/mobile

flutterfire configure --project=<FIREBASE_PROJECT_ID> \
  --platforms=android \
  --android-package-name=com.gajera.reelvani.dev \
  --android-out=android/app/src/dev/google-services.json \
  --out=lib/firebase_options_dev.dart

flutterfire configure --project=<FIREBASE_PROJECT_ID> \
  --platforms=android \
  --android-package-name=com.gajera.reelvani.staging \
  --android-out=android/app/src/staging/google-services.json \
  --out=lib/firebase_options_staging.dart

flutterfire configure --project=<FIREBASE_PROJECT_ID> \
  --platforms=android \
  --android-package-name=com.gajera.reelvani \
  --android-out=android/app/src/prod/google-services.json \
  --out=lib/firebase_options_prod.dart
```

## 3. Gradle plugins (enable once `google-services.json` files are placed)
In `apps/mobile/android/settings.gradle.kts`, add:
- `id("com.google.gms.google-services") version "4.4.2" apply false`
- `id("com.google.firebase.crashlytics") version "3.0.3" apply false`

In `apps/mobile/android/app/build.gradle.kts`, apply both plugins conditionally when the active flavor's `google-services.json` exists so CI builds stay green without secrets.

## 4. Runtime wiring
`apps/mobile/lib/core/analytics_and_crash.dart` already enforces:
- Collection is **OFF** in debug builds (`kDebugMode`).
- Collection defaults **OFF** until the user toggles it on in `ConsentSheet` or `AccountScreen`.
- Fixed 12-event allowlist (`AnalyticsEvent`).
- Zero phone numbers, names, emails, business names, file names, or tokens.
- Hashed 16-char SHA-256 user ID shared between analytics and crash reporting.
- `FlutterError.onError`, `PlatformDispatcher.instance.onError`, and API 5xx non-fatal reporting with `request_id`.
- Debug-only crash test button inside `StudioShellScreen`.
