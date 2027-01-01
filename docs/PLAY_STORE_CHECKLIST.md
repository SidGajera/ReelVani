# Play Store Listing & Compliance Checklist (ReelVani)

Use this checklist for Google Play Console internal and closed testing setup.
All answers reflect the real Phase 1 code in `apps/mobile/` and `apps/api/`.
Do not invent user counts, ratings, testimonials, or unverified claims.

## 0. Play Console declarations (App Content)

### Foreground service type: `dataSync` (large video uploads)
- **Where used**: Resumable multipart video uploads (F3 upload queue, up to 500 MB) so an upload the user explicitly started continues reliably when the screen turns off or the user switches apps.
- **Current manifest status**: The current `apps/mobile/android/app/src/main/AndroidManifest.xml` does **not** declare `FOREGROUND_SERVICE` or `FOREGROUND_SERVICE_DATA_SYNC` yet because `workmanager` / the native upload foreground service is still behind the `BackgroundUploadScheduler` interface (`apps/mobile/lib/core/media_services.dart`). Add both permissions and `<service ... android:foregroundServiceType="dataSync" />` together only when wiring the native upload service, so the merged manifest and Play Console declaration always match.
- **Play Console declaration text (ready to submit)**:
  > ReelVani lets small business owners upload their own recorded shop videos (up to 500 MB) for cloud editing. Uploads are explicitly started by the user on the Import/Record or Upload Queue screen. While an upload runs in the background, ReelVani uses a `dataSync` foreground service with a persistent notification so the OS does not kill the transfer mid-file. Users can pause or cancel the upload at any time from the Upload Queue screen, which immediately stops the service. The notification is hidden while the app is open in the foreground.
- **Short screen recording checklist (20 to 30 seconds, required by Play Console)**:
  1. Start on **Import Videos** / **Upload Queue** and tap to start uploading a real test video.
  2. Press Home / minimize ReelVani while the upload is running.
  3. Pull down the Android notification shade and show the ongoing upload progress notification.
  4. Return to ReelVani, show the upload progress continuing, and tap **Pause** or **Cancel** to demonstrate the user can stop it immediately.
  5. Record on a physical Android 14+ device if possible; upload as an unlisted YouTube link or MP4 in Play Console -> App content -> Foreground service permissions.

### Notification permission (`POST_NOTIFICATIONS`, Android 13+)
- **Plain reason shown in-app BEFORE the OS prompt** (verbatim from `apps/mobile/lib/l10n/app_en.arb`, shown at first Generate in F5):
  - Title: `"Get notified when ready"`
  - Body: `"We will send one alert when your video finishes rendering so you can close the app."`
  - Button: `"Allow notifications"`
- **Play Console / policy rationale (plain words)**:
  > ReelVani requests notification permission only when a user generates a video, so we can show silent background render progress and send one alert when the exported video is ready (or needs a retry). If denied, the app works normally and shows a one-time in-app tip with an Open settings button.
- **Android notification channels** (`apps/mobile/lib/core/background_notifications.dart`):
  - `video_progress`: Low importance, silent, no vibration, ongoing, `onlyAlertOnce=true` (background render progress only; suppressed while app is open).
  - `video_ready`: High importance (alerts when a reel finishes, fails, or is partially done).
  - `app_updates`: Default importance (important ReelVani app updates).
- **If user denies**: Notifications are skipped cleanly and the user sees `"Notifications are off. You can turn them on anytime in Settings to get render alerts."` with `"Open settings"`.

## 1. App identity & URLs
- **App name**: `ReelVani` (flavor `prod`)
- **Application ID**: `com.gajera.reelvani`
- **Category**: `Video Players & Editors`
- **Privacy Policy URL**: `https://<WEBSITE_DOMAIN>/privacy` (served by `apps/web/src/app/privacy`)
- **Account Deletion URL**: `https://<WEBSITE_DOMAIN>/delete-account` (public instructions plus in-app OTP deletion via `DELETE /v1/me`)
- **Support email**: `<SUPPORT_EMAIL>` (configured before submission)
- **Target audience**: `18 and over` (small business owners and shopkeepers). Not directed at children.
- **Ads declaration**: **No, my app does not contain ads.**

## 2. Signing & Backup Instructions
- **Play App Signing**: Opt in to Google Play App Signing on first upload; the local keystore is your **upload key**.
- **Keystore location**: Kept strictly **outside** the git repository (created with `scripts/create_release_keystore.ps1` on Windows or `scripts/create_release_keystore.sh` on Linux/macOS).
- **What to back up and where** (keep **at least 2 separate encrypted backups**):
  1. The upload keystore file: `reelvani-upload.jks`
  2. The key alias: `reelvani-upload` (or whatever alias you chose)
  3. The keystore password and key password (stored in a password manager such as 1Password/Bitwarden, NEVER in git, Slack, or email)
  4. `apps/mobile/android/key.properties` values (store locally gitignored and as GitHub Actions secrets for CI)
  5. Record the SHA-1 / SHA-256 fingerprint from `keytool -list -v` (public value, safe for Firebase/Play Console verification)
  - Recommended backup split: (a) encrypted cloud vault (password manager file attachment), (b) offline encrypted USB drive kept separately from your laptop.
- **CI secrets** (GitHub Actions repository secrets):
  - `ANDROID_KEYSTORE_BASE64`
  - `ANDROID_KEYSTORE_PASSWORD`
  - `ANDROID_KEY_ALIAS`
  - `ANDROID_KEY_PASSWORD`
  - `PROD_API_BASE_URL`
  - `SENTRY_DSN`
- **Automatic `versionCode` bump**: CI job `mobile-release-aab` sets `VERSION_CODE = 100 + GITHUB_RUN_NUMBER` via `--build-number` and Gradle `-PversionCode` / `VERSION_CODE`.

## 3. Permissions audit (AndroidManifest.xml)
Only the minimal permissions used by ReelVani remain in the merged prod manifest:
- `INTERNET`: API calls, presigned media upload/download, and crash reporting.
- `CAMERA`: In-app portrait video recording (P1-04/P1-05) with in-app rationale before prompt.
- `RECORD_AUDIO`: Recording narration or video audio (P1-04/P1-05 and Voiceover tool) with in-app rationale before prompt.
- `POST_NOTIFICATIONS`: Render completion alert on Android 13+ (requested at Generate time with plain-language reason).
- Explicitly stripped via `tools:node="remove"`: `READ_SMS`, `RECEIVE_SMS`, `READ_CALL_LOG`, `READ_CONTACTS`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_MEDIA_AUDIO`, `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`, `REQUEST_INSTALL_PACKAGES`.
  - Media selection uses the Android Photo Picker / system picker.
  - Saving exports to the gallery uses Android MediaStore (no storage permission on Android 10+).
  - OTP autofill uses SMS User Consent (no SMS read permissions).
  - Updates use Google Play In-App Updates (`in_app_update` contract), never APK downloads (`REQUEST_INSTALL_PACKAGES` removed).
  - `FOREGROUND_SERVICE` / `FOREGROUND_SERVICE_DATA_SYNC`: not added until the native `workmanager` upload foreground service lands (see Section 0).

## 4. Data safety answers (from real data collected)
All data is encrypted in transit (HTTPS/TLS, `usesCleartextTraffic="false"`).
Note: Firebase Analytics and Firebase Crashlytics adapters sit behind `AnalyticsBackend` / `CrashBackend` in `apps/mobile/lib/core/analytics_and_crash.dart` with first-run consent toggles defaulting **OFF** (and hard-OFF in debug builds). Declare them accurately in Play Console once `google-services.json` and `flutterfire configure` (`docs/FIREBASE_SETUP.md`) are enabled for release builds.

| Data type | Collected | Shared | Purpose | Optional / Required |
| --- | --- | --- | --- | --- |
| Phone number | Yes | No | Account login (OTP) & fraud prevention | Required |
| Name & email address | Yes | No | Account profile & support replies | Required for profile |
| Business details & logo | Yes | No | Brand memory, preview mark, export cover | Optional/onboarding |
| Videos, images, audio | Yes | No (processed by our server & optional AI text transcript only after redaction) | Editing, captioning, rendering exports | Required for editing |
| App interactions (Firebase Analytics) | Yes (only when user enables the analytics consent toggle; default OFF; fixed 12-event allowlist, zero phone/email/name/filename/token keys) | Processed by Google Firebase Analytics (no ad personalization, no cross-app tracking) | Product analytics & funnel reliability | Optional (opt-in) |
| App interactions / support tickets | Yes | No | Customer support & bug fixes | Optional |
| Crash logs & diagnostics (Sentry + Firebase Crashlytics) | Yes (Sentry: `sendDefaultPii=false`, hashed user ID; Crashlytics: opt-in toggle default OFF, `app_version`, `flavor`, API 5xx `request_id`, hashed 16-char SHA-256 user ID, zero phone/tokens/PII) | Processed by Sentry / Google Firebase Crashlytics only for crash reporting | Stability, ANR, cold-start monitoring | Sentry: Required for reliability; Crashlytics: Optional (opt-in) |
| Device / app identifiers (push token via FCM) | Yes (only after user grants `POST_NOTIFICATIONS`) | Processed by Google Firebase Cloud Messaging (FCM) for message delivery only | Render progress and completion alerts (`render_progress`, `render_done`, `render_partial`, `render_failed`) | Optional |

- **Analytics event allowlist (`AnalyticsEvent` in `lib/core/analytics_and_crash.dart`)**: `sign_in_success`, `upload_start`, `upload_done`, `edit_tool_applied`, `generate_start`, `generate_done`, `download`, `share`, `ticket_created`, `update_prompt_shown`, `update_tapped`, `update_failed`.
- **Forbidden telemetry keys stripped before leaving device**: `phone`, `phone_e164`, `mobile`, `name`, `first_name`, `last_name`, `email`, `business_name`, `file_name`, `filename`, `token`, `access_token`, `refresh_token`, `otp`.
- **Data deletion**: Supported both inside the app (`Account -> Delete account`, OTP re-confirm, grace period) and on the website (`/delete-account`).
- **Financial / payment info**: Not collected during the pilot (billing is OFF).
- **Location / Contacts / SMS / Call logs**: Not collected.

## 5. Content rating questionnaire answers (IARC)
- **Violence / Gore**: No
- **Sexual content / Nudity**: No
- **Profanity / Hate speech**: No (user-generated captions checked by Policy Shield before export)
- **Drugs / Alcohol / Tobacco**: No
- **Gambling**: No
- **User interaction / Sharing**: Users do not chat with other users inside ReelVani. Users can voluntarily share their own exported videos via the system share sheet. Nothing posts automatically.
- **Digital purchases**: No during pilot (billing OFF).

## 6. Screenshots list (capture from the real app, zero mockups)
Capture at 1080x1920 (portrait, 9:16) from a real Android build:
1. Intro / promise slide (Zero-AI Face Lock & approval reassurance)
2. Your Studio (`P1-23`: greeting by name, memory chips, continue editing)
3. Record with safe-zone guide (`P1-04` / `P1-05`)
4. Non-destructive editor with the 7 tools (`P1-07` to `P1-13`)
5. Captions in Gujarati/Hindi/Marathi/English with Kesar gold style (`P1-12`)
6. Policy Shield pre-export check (`P1-15`)
7. Render progress ring & stage checklist (`P1-18`)
8. Ready to download & share with approval note (`P1-19` / `P1-22`)

## 7. Store listing copy (English first)
### Short description (75 chars, max 80)
`Edit your own shop videos into clean reels with captions and Policy Shield.`

### Full description
```
ReelVani helps small businesses turn short phone clips into clean 9:16 reels ready to review and share.

Record your own clip or pick one from your gallery. ReelVani edits non-destructively in the cloud so your original video stays untouched and your phone stays light.

What you can do in Phase 1:
- Record with a 9:16 safe-zone guide or import existing clips.
- Use 7 practical edit tools: Trim dead air, Jump cut, Punch-in, Swap clip, Voiceover, Captions, and Audio EQ.
- Create editable captions in English, Hindi, Gujarati, and Marathi, with optional SRT export.
- Keep your real voice and face with Zero-AI Face Lock. No face or voice cloning.
- Check risky claims, music licensing, and wording with Policy Shield before you export.
- Render safely on our server, download outputs to your gallery, and share when you choose.

Nothing posts without your approval. Easy undo anytime.

Note for pilot testers: billing is turned off during the pilot. Reach out anytime from Help & support inside the app.
```

## 8. Build & AAB size note
- Verification `prodRelease` AAB (built with R8 minify + resource shrinking + throwaway temp keystore, deleted immediately after): **`57.21 MB`** (`59,992,226` bytes). MaterialIcons font tree-shaken by `99.5%`.
- Target AAB budget: keep universal AAB under `65 MB` (Play Store splits per ABI/density so user downloads are smaller).
- Merged `prodRelease` manifest permissions verified: `INTERNET`, `CAMERA`, `RECORD_AUDIO`, `POST_NOTIFICATIONS` plus automatic Play Services/Firebase/AndroidX entries (`WAKE_LOCK`, `ACCESS_NETWORK_STATE`, `com.google.android.c2dm.permission.RECEIVE`, `com.gajera.reelvani.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`). Zero SMS, storage, media, contacts, call-log, or location permissions. `allowBackup="false"`, `usesCleartextTraffic="false"`.

## 9. Pre-upload gate
- [ ] Play Console `dataSync` foreground service declaration submitted with 20 to 30s screen recording once the native upload foreground service lands (Section 0).
- [ ] Play Console `POST_NOTIFICATIONS` plain reason confirmed matching in-app prompt (`notifPromptTitle` / `notifPromptBody`).
- [ ] Play Console Data safety form completed including Firebase Analytics (opt-in), Firebase Crashlytics (opt-in), Sentry, and FCM (Section 4).
- [ ] Real upload keystore created outside the repo and backed up in 2 encrypted places.
- [ ] `ANDROID_*` and `PROD_API_BASE_URL` secrets added in GitHub Actions.
- [ ] First signed `app-prod-release.aab` built with real upload key and uploaded to Play Console Internal Testing.
- [x] Merged manifest verified (`INTERNET`, `CAMERA`, `RECORD_AUDIO`, `POST_NOTIFICATIONS`; zero forbidden permissions, `REQUEST_INSTALL_PACKAGES` stripped).
- [ ] Forced update verified against staging API (`docs/MANUAL_TEST.md`).
- [ ] Real device testing completed on 2 GB RAM and mid-range Android devices (`docs/MANUAL_TEST.md`).
- [ ] `scripts/smoke_full_flow.py` executed against the production API URL.
- [ ] Real screenshots captured from the installed app and uploaded to Play Console.
- [ ] Privacy policy URL and `/delete-account` URL live over HTTPS and verified by legal review.
