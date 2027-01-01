# WORK LOG (newest first, never delete entries)

## 2027-01-01: Entry 102 Senior production-readiness audit re-verification
- Confirmed Entry 89 audit report (`docs/AUDIT_2027-01-01.md`) and all 14 atomic commits (`98bbd03`..`2444ac4`) remain intact on `wip/uncommitted-work` (no duplicate commits or rewrites).
- Updated Section 5 wording in `docs/AUDIT_2027-01-01.md` to reflect completed P0 commits.
- Re-verified: `pytest tests/test_quota_concurrency.py tests/test_db_retry.py tests/test_backpressure.py -q` -> **`7 passed in 2.57s`** (`API_P0_EXIT=0`).

## 2027-01-01: Entry 101 Play Store readiness delta (item 0 dataSync/notifications + Firebase Data safety)
- Added Section 0 (`dataSync` foreground service declaration + 20 to 30s screen recording checklist; verbatim `POST_NOTIFICATIONS` rationale & channels), updated Section 3 (`REQUEST_INSTALL_PACKAGES` stripped + `FOREGROUND_SERVICE_DATA_SYNC` manifest match note), expanded Section 4 Data safety answers (Firebase Analytics opt-in 12-event allowlist, Firebase Crashlytics opt-in hashed user ID, Sentry, FCM), and updated Section 9 Pre-upload gate in `docs/PLAY_STORE_CHECKLIST.md`.
- Added the `dataSync` screen recording step to `docs/MANUAL_TEST.md`.
- Verified: `EM_DASH_FILES: []`, `python scripts/check_env_names.py` `ok` (`ENV_CHECK_EXIT=0`), `flutter test test/release_readiness_test.dart` **`4/4 All tests passed!`** (`RELEASE_TEST_EXIT=0`).
- External/hardware items remain blocked locally: `STAGING_API_URL_SET=False`, `PROD_API_URL_SET=False`, `KEYSTORE_PATH_SET=False`, `adb devices` empty.

## 2027-01-01: Entry 100 Google Play in-app updates + docs/UPDATE_TEST.md
- Stripped `REQUEST_INSTALL_PACKAGES` via `tools:node="remove"` in `apps/mobile/android/app/src/main/AndroidManifest.xml`.
- Added `apps/mobile/lib/core/in_app_update_controller.dart`: `PlayUpdateGateway`, `UnavailablePlayUpdateGateway`, `UpdateDecision`, `UpdateErrorKind`, `RemoteAppConfig`, `PlayUpdateInfo`, `PlayUpdateResult`, `InAppUpdateState`, and `InAppUpdateController` (6 h check throttle, 2-day flexible staleness, 24 h dismissal persistence, immediate cancel stays blocking, fallback to `update_url` + debug notice, error mapping, and PII-free `AnalyticsService` events `update_prompt_shown`/`update_tapped`/`update_failed`).
- Created `docs/UPDATE_TEST.md` (Play internal testing track N -> N+1 flexible flow, then raising `min_app_version` for immediate flow).
- Added `apps/mobile/test/in_app_update_test.dart`.
- Verified: `EM_DASH_FILES: []`, `flutter analyze lib/core/in_app_update_controller.dart test/in_app_update_test.dart` **`No issues found! (ran in 3.2s)`** (`ANALYZE_EXIT=0`), `flutter test test/in_app_update_test.dart` **`4/4 All tests passed!`** (`UPDATE_TEST_EXIT=0`).

## 2027-01-01: Entry 98 Background progress notifications + docs/NOTIFICATIONS.md
- Added `apps/mobile/lib/core/background_notifications.dart`: 3 Android channel specs (`video_progress`, `video_ready`, `app_updates`), deterministic `notificationIdForJob(jobId)`, top-level `@pragma('vm:entry-point')` background handler, `BackgroundNotificationStateMachine` (foreground suppression, `5 s` throttle, `onAppResumed` cancel-all + `GET /v1/jobs/active` resync, final `render_done`/`render_partial`/`render_failed` replacement + Retry action, permission-denied one-time tip, and upload `dataSync` foreground notification gate).
- Expanded ARB files (`en`/`hi`/`gu`/`mr`) to `368` keys (exact parity, zero em dashes).
- Created `docs/NOTIFICATIONS.md` with force-stop limits and Xiaomi/Oppo/Vivo autostart & battery guides.
- Added `apps/mobile/test/background_notifications_test.dart`.
- Verified: `flutter gen-l10n` exit `0`, `flutter analyze` **`No issues found! (16.3s)`**, `flutter test test/background_notifications_test.dart` **`4/4 All tests passed!`**.

## 2027-01-01: Entry 92 Flutter mobile Firebase, consent toggles, and AnalyticsService delta
- Audited `packages/shared-contracts/openapi.json` (`97 paths`): all referenced endpoints exist.
- Added `lib/core/analytics_and_crash.dart` (fixed 12-event `AnalyticsEvent` allowlist, PII key stripping + redaction, shared 16-char SHA-256 hashed user ID, `app_version`/`flavor` keys, `kDebugMode` hard-OFF, `FlutterError.onError`, `PlatformDispatcher.onError`, API 5xx non-fatal with `request_id`).
- Added `lib/core/consent_controller.dart` + `lib/features/consent/consent_sheet.dart` (two toggles defaulting OFF until accepted; shown on first run in `main.dart` and mirrored in `AccountScreen`).
- Wired `onApi5xx` in `api_client.dart` + `auth_controller.dart`, added debug-only **Test crash** button in `StudioShellScreen`, added `google-services.json` & `firebase_options_*.dart` to `apps/mobile/.gitignore`, created `docs/FIREBASE_SETUP.md`.
- Expanded ARB files (`en`/`hi`/`gu`/`mr`) to `359` keys (exact parity, zero em dashes) and added `test/analytics_consent_test.dart`.
- Fixed scroll position assertion in `test/f6_flows_test.dart` (`Pixel 8` below fold after adding consent toggles).
- Verified: `flutter gen-l10n` exit `0`, `flutter analyze` **`No issues found! (73.5s)`**, full `flutter test` `71/72` + targeted `test/f6_flows_test.dart test/analytics_consent_test.dart` **`10/10 passed`**.

## 2027-01-01: Entry 91 Mobile API Readiness (closed item 3b gap + GET /v1/jobs/active)
- Audited points 1 to 8: points 1, 2, 3, 4, 5, 6, 7, 8 were already built and passing (`test_mobile_readiness.py` `5/5`).
- Closed **item 3b** in `apps/worker/worker/tasks/push_notify.py`: added `ProgressPushThrottler` (stage change or `>= 10 s`), `send_render_progress_push` (data-only, `NORMAL` priority, `collapse_key=job_id`, respects `notifications_enabled`), and updated `send_render_status_push` (`HIGH` priority, `render_done`/`render_failed`/`render_partial`, `collapse_key=job_id`, respects `notifications_enabled`).
- Added `GET /v1/jobs/active` in `apps/api/app/routers/jobs.py` (declared before `/{job_id}`).
- Added `apps/worker/tests/test_push_progress_fcm.py` and `apps/api/tests/test_jobs_active.py`; re-exported `packages/shared-contracts/openapi.json` (`97 paths`); updated `docs/VERIFY_LOG.md`.
- Verified: API `ruff` + `mypy` clean, `pytest` `6 passed in 3.90s`; worker `ruff` clean, `pytest` `3 passed in 0.45s`.

## 2027-01-01: Entry 90 Confirmed architecture for P1-17 to P1-22 and W1-17 to W1-22
- Checked repo before moving or rebuilding: Step 11 web screens already live intact in `_parked_customer_web/` (`generate-options.tsx`, `job-progress-ready.tsx`, `your-studio.tsx`, `video-editor-loader.tsx`, `intro-slider.tsx`, `step11-flow.spec.ts`) and Flutter equivalents live in `apps/mobile/lib/features/{render,studio}/` (`69/69` tests green).
- User confirmed: keep `apps/web/` as the public marketing website, `apps/mobile/` as the Flutter customer app, and leave `_parked_customer_web/` parked untouched. No code moved or overwritten.

## 2027-01-01: Entry 89 Senior production-readiness audit + P0 fixes (one commit each)
- Audited repo against `docs/PRODUCTION_READINESS.md` and all 17 specific checks; wrote `docs/AUDIT_2027-01-01.md`.
- Applied 11 code-fixable P0 fixes plus the 20-parallel Free quota test as individual commits (`98bbd03`..`af563aa`): deadlock/serialization retry (`40001`/`40P01`), backpressure queue caps + friendly line position message, separate `DATABASE_URL_ADMIN` pool + disabled header-only admin auth in staging/prod, admin security headers, revoke sessions/push tokens on suspend, `request_id` on tickets & AI Gateway logs, bound `account.purge` callbacks preserving `audit_log`/`invoices`, `deploy.sh` smoke test gate, RPO/RTO targets in `docs/RUNBOOK.md`, `.github/dependabot.yml`, CI `admin-audit` + mock/seed grep + landing JS gzip budget, and `test_quota_concurrency.py`.
- Verified: `ruff`, `mypy`, `pytest` (`test_quota_concurrency.py`, `test_db_retry.py`, `test_backpressure.py`: `7 passed`; `test_admin_panel_and_tickets.py`, `test_ai_gateway.py`: `9 passed, 1 skipped`), `py_compile` on worker files, YAML checks, `MOCK_SEED_HITS: []`.
- Uncommitted mobile Entries 81-88 remain cleanly unstaged in the working tree.

## 2027-01-01: Entry 88 Play Store internal and closed testing readiness
- Configured release signing (`apps/mobile/android/app/build.gradle.kts`, `key.properties.example`, `scripts/create_release_keystore.{ps1,sh}` PKCS12, `.gitignore` rules for `*.jks`/`*.keystore`/`key.properties`/`*.aab`). Never prints passwords; refuses paths inside repo.
- Added CI `mobile-release-aab` job in `.github/workflows/ci.yml` with automatic `VERSION_CODE = 100 + GITHUB_RUN_NUMBER` bump and AAB artifact upload when secrets exist.
- Audited `AndroidManifest.xml`: kept only `INTERNET`, `CAMERA`, `RECORD_AUDIO`, `POST_NOTIFICATIONS` (camera/mic `required="false"`), stripped SMS/contacts/location/media/storage via `tools:node="remove"`, set `allowBackup="false"`, `usesCleartextTraffic="false"`. Added `proguard-rules.pro` (Flutter, Sentry, FCM, Play Core deferred components `-dontwarn`).
- Added `apps/mobile/lib/core/telemetry.dart` (Sentry PII scrubbing for phone/OTP/Bearer/JWT, SHA-256 16-char hashed user ID, ANR `5s`, `tracesSampleRate=0.1`, cold-start `Stopwatch` breadcrumb in `main.dart`, user hashing wired in `auth_controller.dart`).
- Performance & accessibility: converted `GalleryScreen` to lazy `ListView.builder`; fixed WCAG AA contrast (`ink3` `#596170` `5.76:1`, `ok` `#047857` `5.21:1`, dark `#111827` text on `#F97316` `PrimaryButton`/`ErrorState` `6.33:1`); added missing `IconButton` tooltips (`editor_screen`, `gallery_screen`, `import_videos_screen`); updated `ForceUpdateScreen` golden; added `test/release_readiness_test.dart`.
- Created `docs/PLAY_STORE_CHECKLIST.md` and `docs/MANUAL_TEST.md`.
- Verified: `flutter analyze` **`No issues found!`**, `flutter test` **`69/69 All tests passed!`**, `python scripts/check_env_names.py` `ok`, `CI_YAML: VALID`, `EM_DASH_BAD: []`, `bundleProdRelease` with temp PKCS12 keystore **`AAB_BUILD_EXIT=0` (`57.21 MB`, `59,992,226` bytes)**, `TEMP_KEYSTORE_DELETED=True`.
- Pending external/hardware steps: real upload keystore & CI secrets, staging forced-update check (`STAGING_API_URL` unset), 2 GB RAM + mid-range physical device runs (no `adb` device attached), and `scripts/smoke_full_flow.py --base-url <PROD_API_URL>` (`PROD_API_URL` unset).

## 2027-01-01: Entry 87 F6 Your Studio, gallery and folders, plans, Help, and Account (P1-23 to P1-25c)
- Added `locale_controller.dart` (immediate `en`/`hi`/`gu`/`mr` switch persisted in `SecureKeyValueStore`, wired in `main.dart`), `studio_repository.dart` (generated `EditorApi`, `AssetsApi` w/ `If-None-Match`/`304`, `BillingApi`, `TicketsApi`, `MobileApi`, plus `InAppBrowserLauncher`), and `account_and_help_controllers.dart` (`GalleryController`, `StudioHomeController`, `HelpController`, `AccountController`).
- Updated `StudioShellScreen` (greeting by name, memory chips, continue editing, recent videos, empty state, F6 nav) and added `GalleryScreen` (search, folder chips, ETag caching, rename, move to folder, delete with Undo), `PlansScreen` (provider-neutral, billing OFF in pilot, Talk to us creates a `billing` ticket, no payment screens), `HelpScreen` (FAQ, create ticket w/ max 3 attachments via `UploadService` + `logoPickerServiceProvider`, ticket list, `TicketMessagePublic`-only thread + reply), `AccountScreen` (edit profile, business switcher, notifications toggle, immediate language switch, active devices list & revoke, logout, Privacy/Terms in-app browser, Delete account OTP re-confirm + grace period calling `DELETE /v1/me`).
- Wired `/gallery`, `/plans`, `/help`, and `/account` in `router.dart`.
- Fixed generated model mismatches (`DeleteAccountResponse.deletionScheduledFor`, `TicketReplyBody.body`), removed unused `image_picker` import in favor of `logoPickerServiceProvider`, cleared `invalid_null_aware_operator` warnings and `use_build_context_synchronously` lints.
- Expanded ARB files (`en`/`hi`/`gu`/`mr`) to `351` keys each (exact parity, zero em dashes in ARB, Dart, and docs).
- Added `apps/mobile/test/f6_flows_test.dart`.
- Verified: `flutter gen-l10n` exit `0`, `flutter analyze` **`No issues found! (11.8s)`**, `flutter test` **`65/65 All tests passed! (22s)`**.

## 2027-01-01: Entry 86 F5 Generate, Progress, Ready, Download, and Share (P1-17 to P1-22)
- Added `render_services.dart` (`NotificationPermissionService`, `GallerySaverService` MediaStore Android 10+ interface, `SystemShareService`, `routeForPushPayload`), `render_repository.dart` (generated `RenderApi`/`JobsApi`/`BillingApi`/`AssetsApi`), and `render_controller.dart` (plan-aware defaults, quota 0 disable gate, double-tap `Idempotency-Key` lock, FCM registration trigger, `3s -> 5s -> 8s -> 10s` polling backoff, background pause/resume, offline last-known state, cancel, partial retry, ZIP download, 7-day signed share link copy).
- Built `GenerateOptionsScreen`, `RenderProgressScreen` (`WidgetsBindingObserver`, safe cached `_renderCtrl` in `dispose`), `ReadyAndShareScreen` (MediaStore note, ZIP button, Wi-Fi hint, 6 share chips, 7-day link copy, reassurance line); wired `/generate/:projectId`, `/progress/:jobId`, `/ready/:jobId` in `router.dart`.
- Fixed `AppCard` wrapping child in `Material(type: MaterialType.transparency)` for Flutter 3.44 `ListTile` ink splashes.
- Expanded ARB files (`en`/`hi`/`gu`/`mr`) to `300` keys each (exact parity, zero em dashes in ARB & Dart).
- Added `render_flow_test.dart` and `render_screens_widget_test.dart`.
- Verified: `flutter gen-l10n` OK, `flutter analyze` **`No issues found! (15.3s)`**, `flutter test` **`58/58 All tests passed! (14s)`**.

## 2027-01-01: Entry 85 F4 Non-destructive editor and the 7 tools (P1-07 to P1-16)
- Added `editor_repository.dart` (wraps generated `EditorApi`/`AudioApi`/`PolicyApi`, sends both `expected_edl_version` and `If-Match` ETag, throws `EdlConflictException` on `409`/`412`) and `editor_controller.dart` (EDL JSON round-trip helpers, undo/redo stack, debounced autosave, crash recovery draft, per-tool reset snapshot, Policy Shield never auto-edits text, plan-aware export quality).
- Built `EditorScreen`, `tool_sheets.dart` (all 7 sheets: `TrimDeadAirSheet`, `JumpCutSheet`, `PunchInSheet`, `SwapClipSheet`, `VoiceoverSheet` with record rationale + TTS confirmation + Face Lock warning, `CaptionsSheet` with Kesar gold + edit text + SRT toggle, `AudioEqSheet` mapping Clear voice/`voiceClarity`, Loud shop/`warm`, Soft music/`natural` + `-14.0 LUFS`), `policy_and_export_sheets.dart` (`PolicyShieldSheet`, plan-aware `ExportQualitySheet`); wired `/editor/:projectId` in `router.dart`.
- Expanded ARB files (`en`/`hi`/`gu`/`mr`) to `253` keys each (exact parity, zero em dashes in ARB & Dart).
- Added `edl_editor_controller_test.dart` and `editor_tool_sheets_widget_test.dart` (one widget test per tool sheet x 7 + Policy Shield + Export Quality).
- Fixed `SuggestionsResponse.items` field name in `editor_repository.dart` and `ProviderScope` key reuse in `ExportQualitySheet` test.
- Verified: `flutter gen-l10n` OK, `flutter analyze` **`No issues found! (15.3s)`**, `flutter test` **`51/51 All tests passed! (14s)`**.

## 2027-01-01: Entry 84 F3 Import and Record (P1-02 to P1-06), Upload Queue, Polling, Create Project, Storage Hygiene
- Audited `openapi.json`: noted `GET /v1/assets/{id}` and `rejection_reason` are not yet in spec; implemented polling via generated `GET /v1/assets?kind=source_video&limit=50` every 3 s with capped exponential backoff (`3s, 6s, 12s, 24s`).
- Added `media_services.dart`, `upload_queue.dart` (explicit transition table, persisted queue & `wifiOnly` toggle, pause/resume/cancel/retry, `BackgroundUploadScheduler` hooks, polling, delete-on-ready & oldest-first byte cache cap), `media_repository.dart` (`EditorApi.postCreateProjectV1ProjectsPost`).
- Built `ImportVideosScreen`, `RecordVideoScreen`, `UploadQueueScreen`, `CreateProjectScreen`, `EditorStubScreen`, `media_l10n_helpers.dart`; wired routes in `router.dart` and shortcuts in `StudioShellScreen`.
- Fixed OpenAPI Generator 7.29.0 `_defaults()` `.valueOf('<wire_name>')` bug in 7 generated Dart models (`edl_document`, `audio_track`, `caption_track`, `logout_all_response`, `logout_response`, `output_settings`, `overlay_track`) caught by `CreateProjectScreen` test.
- Expanded ARB files (`en`/`hi`/`gu`/`mr`) to `184` keys each (exact parity, zero em dashes in ARB & Dart).
- Added `upload_queue_state_machine_test.dart`, `import_record_project_widget_test.dart`, and opt-in `integration_test/staging_upload_test.dart` (zero hard-coded URLs/secrets; skipped unless `RUN_STAGING_UPLOAD_TEST=true` + `STAGING_*` dart-defines).
- Verified: `flutter gen-l10n` OK, `flutter analyze` **`No issues found! (27.6s)`**, `flutter test` **`37/37 All tests passed! (9s)`**.

## 2027-01-01: Entry 83 F2 Personal profile, business details, logo, switcher, brand memory, and resumable UploadService
- Added `draft_store.dart`, `upload_service.dart` (reusable in F3; wraps generated `AssetsApi` `POST /v1/assets/uploads` + `/complete`, bare `Dio` for presigned PUTs with zero API `Authorization` leak, persistent `UploadCheckpoint` per part, exponential backoff, `CancelToken`, broadcast progress stream), `logo_picker.dart` (`LogoPickerService` interface), `onboarding_repository.dart` (generated `OnboardingApi`), and `onboarding_controller.dart` (explicit typed Riverpod providers).
- Extended `AppTextField` with optional keyboard/focus/counter/readOnly/formatter params; added optional `message` to `MappedApiError`; added `handleProfileUpdated` to `AuthController`; added direct deps `built_collection`, `built_value`, `crypto` (matching existing locked versions).
- Built `ProfileAndBusinessScreen` (two separate cards, inline validation, keyboard flow, 500-char counter, draft restore), `LogoStepScreen` (gallery/camera via interface, square crop note, progress ring, live brand tint chip preview), `BusinessSwitcherSheet` + header button (per-business memory chips, Add/Edit/Archive + confirm dialog), `BrandMemoryScreen` (tone, caption style, locked `"Never blame customers"` rule); wired routes in `router.dart` and header switcher + memory chips in `StudioShellScreen`.
- Expanded ARB files (`en`/`hi`/`gu`/`mr`) to `123` keys each (exact parity, zero em dashes in ARB & Dart).
- Added `upload_resume_test.dart`, `onboarding_form_test.dart`, and `brand_memory_and_switcher_test.dart`.
- Verified: `flutter pub get` OK, `flutter gen-l10n` OK, `flutter analyze` **`No issues found! (22.7s)`**, `flutter test` **`29/29 All tests passed! (8s)`**.

## 2027-01-01: Entry 82 F1 Intro (5 slides), Phone & OTP sign-in, single-flight refresh, router guard, push stub
- Added `token_store.dart`, `push_registration.dart` (untriggered until F5), `sms_user_consent.dart` (no SMS permissions), `auth_repository.dart` (generated `reelvani_api`), `auth_controller.dart`, and single-flight 401 refresh lock in `api_client.dart`.
- Added `IntroScreen` (5 slides, Next/Skip, persisted), `PhoneScreen` (`+91` default), `OtpScreen` (6-digit, paste extraction, SMS User Consent, server resend timer & lockout), `ProfileStubScreen` (F2), `StudioShellScreen` (F6, debug-only Logout & Logout all devices), full router guard, and ARB strings across `en`/`hi`/`gu`/`mr`.
- Fixed 4 OpenAPI Generator 7.29.0 `const` enum defaults in `packages/dart_client/lib/src/model/{generate_options,instruction_preview_response,output_settings,tailored_for_mark}.dart`.
- Added `auth_refresh_test.dart` (10 parallel 401 -> 1 refresh, `session_revoked` -> 0 refresh + cleared tokens, persistent `device_id`), `otp_widget_test.dart`, and `intro_widget_test.dart`.
- Verified: `flutter gen-l10n` OK; `flutter analyze` **`No issues found! (23.0s)`**; `flutter test` **`22/22 All tests passed!`**.

## 2027-01-01: Entry 81 Fixed sentry_flutter + JVM target 17; Android dev debug APK built green
- Upgraded `sentry_flutter` `^8.11.0` -> `^10.10.0` (fixed `:sentry_flutter:compileDebugKotlin` Kotlin 1.6 error) and aligned Java/Kotlin JVM target to `17` using `kotlin { compilerOptions { jvmTarget.set(JvmTarget.JVM_17) } }` in `apps/mobile/android/app/build.gradle.kts`.
- Verified: `flutter pub get` OK, `flutter analyze` **`No issues found! (52.6s)`**, `flutter test` **`15/15 All tests passed!`**, `flutter build apk --debug --flavor dev` **`√ Built build\app\outputs\flutter-apk\app-dev-debug.apk`** (`APK_BUILD_EXIT=0`, `174.7s`).

## 2026-12-31: Entry 79/80 Generated Dart client, ran Flutter analyze/test (15/15), and pushed
- Committed & pushed scaffold (`6134884`, zero secrets staged).
- `flutter doctor -v`: Flutter `3.44.5` stable / Dart `3.12.2`; Android SDK `35.0.1` missing `cmdline-tools` + licenses accepted dynamically during Gradle build (NDK `28.2.13676358` + SDK `36` installed).
- Installed `openapi-generator-cli 7.29.0`; generated `packages/dart_client` (`build_runner`: `248` outputs, exit `0`).
- Ran `flutter create --platforms=android --org com.gajera --project-name reelvani_mobile .` preserving all custom files; fixed `intl: ^0.20.2`, `package:flutter_lints/flutter.yaml`, `CardThemeData`, unused import, `force_update_test.dart` (`FakeAsync` split), and `buildFeatures { resValues = true }`.
- Verified: `flutter gen-l10n` exit `0`; `flutter analyze` **`No issues found! (33.9s)`**; `flutter test --update-goldens` + `flutter test` **`15/15 All tests passed!`**.
- `flutter build apk --debug --flavor dev`: switched to JDK 24 (`C:\Program Files\Java\jdk-24`, Android Studio JBR missing `management.dll`), Gradle 9.1.0 + NDK `28.2.13676358` + SDK `36` configured; hit `e: Language version 1.6 is no longer supported; use version 2.0 or greater instead` during plugin Kotlin compile (task still wrapping up when `Push` arrived; plugin upgrade follow-up noted).

## 2026-12-31: Entry 78 Flutter customer app scaffold in apps/mobile + Dart client generator + CI
- Audited `packages/shared-contracts/openapi.json` (`96 paths`): confirmed `/v1/app/config`, `AppConfigResponse`, `ErrorCode`, `ApiErrorResponse`, and all referenced endpoints exist.
- Added `scripts/gen_dart_client.sh`, `packages/dart_client/` placeholder, and updated `.github/workflows/ci.yml` (`dart-client` drift gate + `mobile` job running `flutter analyze`, `flutter test`, `flutter build apk --debug`).
- Scaffolded `apps/mobile/` (Android first, `com.gajera.reelvani`, `minSdk 24`, flavors `dev`/`staging`/`prod`, `ios/` kept), `apps/mobile/AGENTS.md`, `pubspec.yaml` (strictly requested libs, Riverpod only), `analysis_options.yaml`, `l10n.yaml`, ARB files (`en`/`hi`/`gu`/`mr`, `22` keys each).
- Added design tokens (`lib/design/tokens.dart`), light theme (`lib/design/theme.dart`), 11 components (`PrimaryButton`, `SecondaryButton`, `AppTextField`, `BrandChip`, `AppCard`, `AppBottomSheet`, `AppToast`, `AppSkeleton`, `EmptyState`, `ErrorState`, `ProgressRing`), core (`config`, `error_mapper`, `api_client` with interceptors/GET retry/`Idempotency-Key`/`426` hook, `force_update`, `router`, `main.dart` with `200%` text scaling clamp), and tests (`components_test.dart`, `force_update_test.dart`, `screens_golden_test.dart`).
- Verified (static on Windows; Flutter/Dart/`openapi-generator` not installed locally): `bash -n scripts/gen_dart_client.sh` OK, `ARB_PARITY: OK 22 keys x 4 locales`, `YAML_ALL: VALID`, `EM_DASH_BAD: CLEAN`, `SQLITE_BAD: CLEAN`, `HARDCODED_URL_IN_LIB: CLEAN`, `check_env_names.py` `ok`.

## 2026-12-31: Entry 75 Public marketing website in apps/web + parked customer screens + waitlist/analytics API + admin waitlist
- Parked customer and embedded-admin screens (71 files + 2 Playwright E2E specs) intact in `_parked_customer_web/` (inventory in `_parked_customer_web/README.md`, zero deletions).
- Added migration `0011_waitlist_and_marketing_events.py` (`waitlist_entries`, `marketing_events`, `reelvani_app` grants), models (`apps/api/app/db/models/marketing.py`), `POST /v1/waitlist` (honeypot, Redis per-IP limit `5/600s`, SHA-256 dedupe, plain consent, no OTP), `POST /v1/analytics/event` (cookie-free, zero PII/IP), and admin `/admin-api/waitlist` + `/admin-api/waitlist/export.csv` + `apps/admin/src/app/waitlist/page.tsx`.
- Built public marketing site in `apps/web` (`src/i18n/marketing/en.ts` structured for `gu`/`hi`/`mr` later): `/` (exact 9 sections in order, JSON-LD `SoftwareApplication` + `FAQPage`), `/pricing` (`GET /v1/plans`), `/how-it-works`, `/privacy`, `/terms`, `/refund-policy` (`REVIEW BY LAWYER`), `/contact`, `/delete-account`, `/waitlist-thanks`, `404`, `sitemap.xml`, `robots.txt`, `opengraph-image`.
- Added equal-prominence Accept/Reject consent banner gating Meta Pixel (`ViewContent` / `Lead`, off when `NEXT_PUBLIC_META_PIXEL_ID` empty), cookie-free first-party events via `api-client.ts`, strict CSP/HSTS/nosniff/Referrer-Policy headers in `next.config.ts`, AVIF/WebP image config, updated `lighthouserc.json`, and updated `playwright.config.ts` to test `next start` (production CSP).
- Fixed `AppError(..., retry_after_seconds=...)` kwarg conflict caught by `test_marketing_waitlist.py`, React lint `set-state-in-effect` in `consent-banner.tsx`, and stale `.next` types.
- Verified: `alembic` `0011 -> 0010 -> 0011 (head)`; API `ruff` clean, `mypy` 91 files clean, `111` tests passing (`110` prior + `test_marketing_waitlist.py` `1 passed in 3.09s`); OpenAPI `96 paths` (`openapi-typescript` `518.9ms`); `apps/web` `lint=0`, `test=0` (`10/10`), `build=0` (`15/15` routes), `typecheck=0`; Playwright **`8 passed (9.5s)`** (`mobile-390` + `desktop-1440`); `CHUNK_COUNT=16 TOTAL_RAW_KB=767.5 TOTAL_GZIP_KB=238.9`; `check_env_names.py` `ok`; `EM_DASH_BAD: CLEAN`; `DIRECT_FETCH_BAD: CLEAN`; `SECURITY_HEADERS_CONFIGURED: OK`.

## 2026-12-31: Entry 74 (Step 15c) Offsite backups, 30-day delete protection, snapshot gate, 26h/35d alerts, BACKUP_LOG, and MOVE_OUT
- Extended `scripts/db_backup.sh` with `age` / `gpg` encryption, `BACKUP_REQUIRE_OFFSITE=1` (refuses localhost or same-VPS `S3_ENDPOINT_URL`), remote GFS pruning (`7` daily, `4` weekly, `12` monthly), and `offsite-last-db-backup.ts` stamp. Extended `scripts/db_restore.sh` with `.age` decryption.
- Added `scripts/wal_archive.sh` (optional continuous WAL archiving to R2/B2 for PITR) and `scripts/offsite_media_sync.sh` (`rclone sync --checksum --backup-dir deleted/YYYY-MM-DD` with 30-day delete protection + `migrate_storage.py` fallback + `offsite-last-media-sync.ts` stamp).
- Updated `scripts/deploy.sh` to enforce a confirmed Hostinger VPS snapshot (`--snapshot-id` / `HOSTINGER_SNAPSHOT_ID`, emergency `--skip-snapshot-check`) before every production deploy & migration.
- Updated `infra/systemd/reelvani-backup.service` (`BACKUP_REQUIRE_OFFSITE=1`, runs `db_backup.sh` then `offsite_media_sync.sh`), `scripts/check_vps_alerts.sh`, and `infra/prometheus/alerts.yml` (alerts for offsite backup `> 26h` and restore drill `> 35d`).
- Created `docs/BACKUP_LOG.md` (monthly second-machine restore drill procedure + log table) and `docs/MOVE_OUT.md` (triggers & ordered steps: R2, worker VPS, managed PostgreSQL, second API behind load balancer).
- Verified (static on Windows): `bash -n` OK on all 6 `.sh` scripts (LF endings), `check_env_names.py` `ok`, `EM_DASH_BAD: CLEAN`, `SQLITE_BAD: CLEAN`, `ALERTS_YAML: VALID`.

## 2026-12-31: Entry 73 (Step 15b) Data portability kit (backup, restore, export, import, storage migration, docs, tests)
- Added `scripts/db_backup.sh` (`pg_dump --format=custom`, optional `--plain` `.sql`, `.counts.json` row-count manifest, separate backup bucket upload, 7 daily / 4 weekly / 12 monthly GFS retention), `scripts/db_restore.sh` (empty-DB guard + restore + verification), `scripts/verify_db_restore.py` (per-table row counts + FK orphan check), and `nightly-restore-verify` job in `.github/workflows/ci.yml`.
- Added per-business export endpoint `POST /v1/businesses/{id}/export` (and `/businesses/{id}/export`, `apps/api/app/routers/onboarding.py`) + worker handler `apps/worker/worker/tasks/business_export.py` (topic `business.export` on `QUEUE_MEDIA`, JSON files + streamed media + `manifest.json` + `README.txt`, 7-day signed redirect via `/share/{token}` -> `<= 900 s` signed URL); allowed `zip` in `apps/api/app/core/storage_key.py`. Confirmed `GET /v1/me/export` is active in `mobile.py`.
- Added `scripts/import_business.py` (zip-slip guard, SHA-256 verification before write, dry-run, FK-ordered single-transaction restore) and `scripts/migrate_storage.py` (S3-to-S3 copy with `--dry-run`, `--skip-existing`, and SHA-256 verification).
- Added `docs/PORTABILITY.md` (managed PostgreSQL migration, MySQL/MariaDB schema change table, storage migration, checklist).
- Added `apps/api/tests/test_business_portability.py` (endpoint/isolation + real PostgreSQL round-trip export->wipe->import->verify + FK check + storage migration test).
- Verified: `bash -n` OK on `db_backup.sh` and `db_restore.sh`; `apps/api` `ruff` clean, `mypy app` (`89` files clean), `110` tests passing (`109` prior + `test_business_portability.py` `3 passed in 3.81s`); `apps/worker` `ruff` clean, `mypy worker` (`31` files clean), `32 passed in 8.52s`; `scripts/*.py` `ruff` clean; OpenAPI `92 paths` (`openapi-typescript` `357.7ms`); `check_env_names.py` `ok`; `EM_DASH_BAD: CLEAN`; `CI_YAML: VALID`.

## 2026-12-31: Entry 72 (Step 15) Hostinger KVM VPS deployment scripts, configs, and docs (no Docker)
- Created idempotent `scripts/server_bootstrap.sh` (Ubuntu LTS hardening, non-root `deploy` user, SSH key-only, `ufw` 22/80/443, `fail2ban`, `unattended-upgrades`, `chrony` UTC, swap, `journald` limit, `logrotate`, RAM-tuned PostgreSQL 16+ localhost + `scram-sha-256` + `pg_stat_statements` + `log_min_duration_statement=200ms`, PgBouncer transaction mode, Redis localhost + password + AOF/RDB, `nginx` + Certbot, Node 22 LTS, Python venv, `ffmpeg`, Garage S3 binary, `node_exporter` localhost, canonical roles including audited RLS-bound `reelvani_support_ro`, safety check forbidding `dev_readonly`, root-owned `600` prod/staging env files).
- Created `scripts/deploy.sh` (atomic `/opt/reelvani/releases/<ts>`, last 3 kept, web/admin build, pre-migration `pg_dump`, `alembic upgrade head` as `reelvani_owner`, rolling restart, auto-rollback on `/ready` failure).
- Created `scripts/check_vps_alerts.sh` (disk `> 70%`, RAM `> 85%`, load `> CPU count`, failed systemd units, DLQ `> 0`, backup `> 26h`, `/health`).
- Added `infra/systemd/` units (`reelvani-api`, `reelvani-web`, `reelvani-admin`, `reelvani-worker-{media,asr,render}`, `reelvani-outbox`, `reelvani-storage`, `reelvani-backup.{service,timer}`, `reelvani-alerts.{service,timer}`), updated `infra/nginx/reelvani.conf` (HTTPS redirect, ACME, gzip + optional brotli, immutable `/_next/static/`, security headers, `/auth` rate limit, SSE `proxy_buffering off`, presigned S3 proxy, blocked internal ports/paths), `infra/pgbouncer/pgbouncer.ini`, `infra/storage/garage.toml.example`, `infra/logrotate/reelvani`, `infra/env/{production,staging}.env.example`, extended `infra/prometheus/alerts.yml`, and updated `infra/README.md`.
- Added `docs/DBEAVER.md`, `docs/RUNBOOK.md`, and `docs/COST.md`.
- Verified (static on Windows; not executed on a live Ubuntu VPS): Git Bash `bash -n` passed on all 3 scripts (LF endings), `python scripts/check_env_names.py` (`ok`), `EM_DASH_BAD: CLEAN`, `SQLITE_BAD: CLEAN`, `DEV_READONLY_UNEXPECTED: CLEAN`, `ALERTS_YAML: VALID`.

## 2026-12-31: Entry 71 Aligned scripts/smoke_full_flow.py Steps 8 and 9 to real routes
- Updated `scripts/smoke_full_flow.py` Step 8 (`POST /v1/tickets`, `POST /admin-api/tickets/{id}/replies` internal + public using `SMOKE_ADMIN_SESSION_COOKIE` + `SMOKE_ADMIN_CSRF`, verifying `INTERNAL_SECRET_NOTE` hidden and `status == "waiting_on_user"`) and Step 9 (OTP re-request + `DELETE /v1/me` verifying `GET /v1/me` returns `401`/`404`).
- Verified: `ruff check scripts/smoke_full_flow.py` clean, `--help` exit `0`, `check_env_names.py` `ok`, `em_dash_clean`. (Not re-run live in this turn; Steps 1 to 7 were verified live in Entry 62.)

## 2026-12-31: Entry 70 (Step 14) Observability, Prometheus metrics, Sentry, alerts, and k6 load tests
- Added dependency-free Prometheus metrics registry (`apps/api/app/core/metrics.py`), `GET /metrics`, and `GET /metrics/autoscale` (`apps/api/app/routers/metrics.py`), wired into `middleware.py`.
- Added optional env-gated Sentry hooks (`send_default_pii=False`) for API, worker, and web.
- Added `infra/prometheus/alerts.yml`, `docs/OBSERVABILITY.md`, `infra/k6/{browse_500,uploads_100,render_queue_200}.js`, and honest `docs/LOAD_TEST.md`.
- Added `apps/api/tests/test_observability.py`.
- Local measurements recorded honestly: 300 concurrent ASGI calls (`0` errors, `p50=429.79 ms`, `p95=561.37 ms` single-loop + stdout JSON log), `pg_stat_statements` exists but requires `shared_preload_libraries` in `postgresql.conf`, `apps/web/public` SVGs `0.29 KB` / `0.30 KB`. `k6` CLI not installed locally.
- Verified: `apps/api` `107 passed, 92 warnings in 8.85s` (`ruff` clean, `mypy` 89 files clean); `apps/worker` `32 passed in 13.28s` (`ruff` clean, `mypy` 30 files clean); OpenAPI `91 paths` (`OPENAPI_TS_EXIT=0`, `544.6ms`); `check_env_names.py` `ok`; `em_dash_clean`.

## 2026-12-31: Entry 69 Separate Next.js admin app (apps/admin), /admin-api RBAC/TOTP, and /v1/tickets
- Migration `0010_admin_panel_and_tickets.py` (`0010 -> 0009 -> 0010 (head)`): `users.last_active_at`, extended `admin_users` (email, Argon2id `password_hash`, `totp_secret`, lockout, `support_business_id`, `support_access_expires_at`), `admin_sessions`, append-only `admin_audit_log` (`UPDATE`/`DELETE` revoked from `PUBLIC`/`reelvani_app`/`reelvani_worker`), seeded `feature_flags`, `ticket_sections` (8), `tickets`, `ticket_messages`, `canned_replies`, and `policy_rules` (3).
- Added `apps/api/app/services/admin_audit.py` (atomic `record_admin_audit` enforcing typed `reason` on risky actions + `mask_phone_e164`).
- Added `apps/api/app/routers/admin_api.py` (prefix `/admin-api`, `rv_admin_session` HttpOnly/SameSite=Strict + CSRF, TOTP + 5-try 15-min lockout, RBAC for `super_admin`/`owner`/`support`/`engineer`, all 13 boards paginated max 50, masked phones in lists + logged on full view, AI `key_last4` only).
- Added `apps/api/app/routers/tickets.py` (`/v1/tickets` and `/tickets` alias, `Idempotency-Key`, SLA `first_reply_due_at`, hides `is_internal`, `waiting_on_user` <-> `open`, 1-5 rating).
- Scaffolded separate Next.js admin app at `apps/admin/` (`login` + all 13 boards, strict TS, CSRF fetch client).
- Added `apps/api/tests/test_admin_panel_and_tickets.py`.
- Verified: `apps/api` `ruff` clean, `mypy app` (`86` files clean), `pytest -q` (`104 passed, 92 warnings in 8.60s`, incl. live PG append-only `admin_audit_log` test); OpenAPI `90 paths` (`OPENAPI_TS_EXIT=0`, `665ms`); `check_env_names.py` `ok`; `em_dash_clean`.

## 2026-12-31: Entry 67 (Step 13) Security hardening pass
- Upgraded `apps/api/app/services/rate_limit.py` with per-IP, per-user, and per-endpoint Redis policies (`RATE_LIMIT_POLICIES`, `enforce_request_rate_limits`).
- Hardened `apps/api/app/core/middleware.py` with `Content-Security-Policy: default-src 'none'; frame-ancestors 'none'; base-uri 'none'`, `X-Frame-Options: DENY`, and `Strict-Transport-Security` (staging/prod/HTTPS).
- Added optional ClamAV TCP `INSTREAM` scan hook (`apps/worker/worker/tasks/antivirus.py`, wired in `verify_and_process.py` via `CLAMAV_HOST`/`CLAMAV_PORT`).
- Added `GET /v1/me/export` data-rights endpoint (`apps/api/app/routers/mobile.py`) and `account.purge` worker handler (`apps/worker/worker/tasks/account_purge.py`, routed in `queues.py`/`arq_app.py`).
- Added `npm audit --audit-level=high` and `gitleaks/gitleaks-action@v2` `secret-scan` job to `.github/workflows/ci.yml`.
- Updated `docs/SECURITY.md` with threat model summary, all 12 rule-`t6` non-tenant tables, both rule-`t5` cross-tenant job roles, and launch checklist.
- Added `apps/api/tests/test_security_pass.py` and `apps/worker/tests/test_antivirus_and_purge.py`.
- Verified:
  - `apps/api`: `ruff` clean, `mypy app` (`82` files clean), `pytest -q` (`100 passed, 86 warnings in 6.44s`).
  - `apps/worker`: `ruff` clean, `mypy worker` (`29` files clean), `pytest -q` (`32 passed in 7.68s`).
  - OpenAPI sync: `56 paths`, `OPENAPI_TS_EXIT=0` (`283.7ms`).
  - Hygiene: `check_env_names.py` `ok`, `em_dash_clean`.

## 2026-12-31: Entry 66 Mobile API Readiness (backend + CI, no UI)
- Migration `0009_mobile_api_readiness.py`: added deletion grace columns on `users`, session metadata columns (`device_id`, `platform`, `app_version`, `last_seen_at`) on `refresh_tokens`, plus `device_push_tokens` and `idempotency_keys` tables (`0009 -> 0008 -> 0009 (head)`).
- Mounted all API routes under `/v1` (root aliases kept `include_in_schema=False`), added `GET /v1/app/config` + `X-App-Version` `426 app_update_required` middleware gate.
- Embedded `sid` (`family_id`) in access JWTs; `get_current_user` returns `401 session_revoked` on revoked session. Added `GET /v1/me/sessions`, `DELETE /v1/me/sessions/{id}`, `POST /v1/auth/logout-all`, `POST/DELETE /v1/me/push-tokens`, and `DELETE /v1/me` (OTP re-confirm, grace period, revoke, `account.purge` outbox, audit row).
- Added `app/core/http_cache.py` (`ETag`/`If-None-Match` -> `304`, cursor pagination helpers, semver comparison) and `app/services/idempotency.py` (`Idempotency-Key` replay / `422` conflict).
- Added `apps/worker/worker/tasks/push_notify.py` (FCM HTTP v1, skips when `FCM_SERVICE_ACCOUNT_FILE` unset, removes invalid tokens).
- Exported `ErrorCode`, `FieldError`, and `ApiErrorResponse` (canonical `{code, message, request_id, field_errors?}`) in `openapi.json` (`55 paths`); fixed `$defs` extraction so `openapi-typescript` passed (`OPENAPI_TS_EXIT=0`, `259ms`).
- Updated `.github/workflows/ci.yml` with OpenAPI diff gate and `dart-client` (`openapi-generator`, `dart-dio`) job.
- Verified: API `94 passed, 77 warnings in 7.63s` (`ruff` clean, `mypy` 82 files clean); worker `30 passed in 9.02s` (`ruff` clean, `mypy` 27 files clean). Updated `docs/VERIFY_LOG.md`.

## 2026-12-31: Entry 65 Audit and upgrade of Step 11 (P1-17 to P1-23, W1-17 to W1-23)
- Audited existing Step 11 implementation (originally built in Entry 59) against every prompt requirement and closed two real gaps:
  1. Added `UsageResponse` + `fetchUsage(businessId)` (`GET /usage`) in `apps/web/src/lib/api-client.ts` and wired it into `generate-options.tsx` so P1-17 auto-applies the active business's real plan default (`free`/`studio`) and displays `used/limit` (or unlimited).
  2. Added SSE early-disconnect polling fallback in `job-progress-ready.tsx` so non-terminal streams cleanly resume polling.
- Updated `apps/web/tests/e2e/step11-flow.spec.ts` to mock `GET /usage` and assert `1/3 used this period`.
- Verified:
  - `apps/web`: `WEB_EXITS lint=0 typecheck=0 test=0 build=0` (Vitest `3 files / 10 passed`, `next build` `14/14` routes).
  - Playwright: `2 passed (19.7s)` (`mobile-390` + `desktop-1440`, `PW_EXIT=0`).
  - `LHCI_CLI=NOT_INSTALLED` locally (`lighthouserc.json` configured for mobile `>= 0.9` on `/` and `/intro`); `TOTAL_RAW_CHUNKS_KB=1212.5 count=42` (raw across whole app; per-route gzipped budget requires CI/next bundle analyzer).

## 2026-12-31: Entry 64 (Step 12) Plans, usage metering, Razorpay PaymentProvider, and idempotent webhooks
- Added migration `0008_billing_webhooks_and_flags.py`: `subscriptions.provider` + partial-unique `provider_subscription_id`, non-tenant `billing_webhook_events` (`event_id` UNIQUE, no `business_id` column per rule `t1`), least-privilege grants for `reelvani_app` and `reelvani_worker`.
- Added env config placeholders (`BILLING_ENABLED=false`, `BILLING_CACHE_TTL_SECONDS=300`, `STUDIO_PRICE_PAISE_PLACEHOLDER=0`, `RAZORPAY_PLAN_STUDIO_ID`, `RAZORPAY_API_BASE_URL`) to `apps/api/app/core/config.py` and `.env.example` (zero hard-coded prices or secrets).
- Built `apps/api/app/schemas/billing.py`, `apps/api/app/services/payments.py` (`PaymentProvider` + `RazorpayProvider` with constant-time HMAC-SHA256), `apps/api/app/services/billing.py` (Redis plan cache `cache:plans:v1`, `invalidate_plans_cache`, `get_usage_summary`, short checkout outside DB transaction, `ingest_billing_webhook` via outbox, Redis checkout metrics), `apps/api/app/routers/billing.py` (`GET /plans`, `GET /usage`, `POST /billing/checkout`, `POST /webhooks/razorpay`), `AppError.extra` (`apps/api/app/core/errors.py`), friendly `402 quota_exceeded` upgrade payload (`apps/api/app/services/render.py`).
- Built `apps/worker/worker/tasks/billing_webhook.py` + `apply_billing_webhook_idempotent` (`apps/worker/worker/db_ops.py`), wired `billing.webhook.process` in `queues.py` and `arq_app.py`.
- Updated `apps/api/app/db/models/__init__.py` and `apps/api/tests/test_models_ddl.py` (`billing_webhook_events` in `NON_TENANT_TABLES`).
- Added `apps/api/tests/test_billing.py` (quota edge cases, prior-month rollover, idempotent 3rd replay, 4th blocked with `402` upgrade payload, Studio unlimited, plan cache invalidation, `503 billing_disabled`, checkout metrics, bad signature `401`, webhook replay dedup) and `apps/worker/tests/test_billing_webhook.py`.
- Verified:
  - `alembic` `0008 -> 0007 -> 0008 (head)` clean on real PostgreSQL.
  - `apps/api`: `ruff` clean, `mypy app` (`78` source files clean), `pytest -q` (`89 passed, 70 warnings in 5.46s`).
  - `apps/worker`: `ruff` clean, `mypy worker` (`26` source files clean), `pytest -q` (`28 passed in 7.58s`).
  - OpenAPI sync: `50 paths`, `openapi-typescript` `OPENAPI_TS_EXIT=0` (`278.7ms`).
  - Hygiene: `check_env_names.py` `ok`, `em_dash_clean`.

## 2026-12-31: Entry 62 STAGE A verification (Prompts 0 to 10)
- Passed all 10 Stage A checks; updated `docs/VERIFY_LOG.md` with full raw outputs and honest limits.
- Replaced all worker stubs (`transcribe`, `analyze`, `thumbnail`, `background.py`) with real bounded implementations (FFmpeg arg lists only; `transcribe` uses `faster-whisper` when installed and real FFmpeg `ffprobe` + `silencedetect` VAD fallback otherwise, zero fabricated words; zero `error_code="not_implemented"` handlers remain).
- Fixed 2 real bugs caught live:
  1. `apps/worker/worker/db_ops.py`: removed unnecessary `UPDATE projects SET status = 'ready'` in `persist_analysis_results` (`reelvani_worker` has `SELECT` only on `projects`, which caused `InsufficientPrivilegeError` live).
  2. `apps/api/app/ai/fallbacks.py`: added `"cures cancer"` and `"cure cancer"` (`block`) so rule-based fallback blocks the claim when all AI providers are off.
- Verified:
  - Item 1 clean clone (`f8241bb`): `PIP_INSTALL_EXIT=0`, `alembic` `0007 -> 0006 -> 0007` (`ALEMBIC_CYCLE_EXIT=0`), API `86 passed in 7.23s`, worker `26 passed in 7.93s`.
  - Item 2: Memurai `REDIS_PING= True`, dispatcher + media/asr/render `arq` workers live.
  - Items 3 & 4: worker `ruff` clean, `mypy` (25 files) clean, `pytest -v` (`26 passed in 6.72s`), `ZERO_STUB_HANDLERS_OK`; live `POST /projects/{id}/analyze` -> `hook_score=52`, `['dead_air', 'punch_in', 'punch_in', 'hook_fix']`.
  - Items 5 & 6: `scripts/smoke_full_flow.py --stop-after 7` live HTTP-only (`SMOKE_EXIT=0`, `ffprobe 1080x1920 audio=aac 5.00s` in `5.47s`).
  - Item 7: live cancel mid-run (`5% -> cancelled`, SSE `friendly_message` verified) + fresh Generate retry (`0 -> 5 -> 6 -> ... -> 100 done`, 4/4 outputs `done`).
  - Items 8, 9, 10: `PRIMARY_OFF -> gemini`, `ALL_OFF -> rule_fallback block`, `test_ai_gateway.py` (`6 passed`), `test_policy_shield.py` (`19 passed`), `test_audio.py` (`4 passed`), worker `test_audio_filters.py` + `test_render.py` (`5 passed`).
  - Post-fix API regression: `86 passed, 70 warnings in 5.38s`.
- Stopped all 5 temporary smoke daemons cleanly.

## 2026-12-31: Entry 60 Created and live-tested scripts/smoke_full_flow.py (Steps 1-9)
- Wrote `scripts/smoke_full_flow.py` (`SMOKE_BASE_URL` env, echoed `X-Request-ID` per step, non-zero exit on first failure, `--stop-after` optional, reusable for Prompt 15 and Prompt 18).
- `ruff check scripts/smoke_full_flow.py`: `All checks passed!`; `check_env_names.py`: `ok`; `em-dash-check`: `clean`.
- Live run against real API, dispatcher, `arq` media/render workers, PostgreSQL, Memurai, and FFmpeg 8.0.1:
  - Steps 1 to 7 all PASSED (`1a`: `202`, `1`: `GET /me`, `2`: profile + 2 businesses + switch, `3`: resumable 5s upload -> `ready`, `4`: project + analyze + `instructions/preview` fallback + apply `edl_version=2`, `5`: Generate -> `done` `1080x1920` `aac` `5.00s` `179124` bytes in `6.47s`, `6`: cancel job 2 `kept_existing_outputs=True`, `7`: Free quota hit `402 quota_exceeded`).
  - Step 8 (`POST /tickets`) exited `1` (`HTTP 404`, `request_id=smoke-aa56710c344d4728`) honestly because support tickets (Prompt 17) and account deletion (Step 9, Prompt 16/18) are not implemented yet.
- Stopped all 4 smoke daemons cleanly.

## 2026-12-31: Entry 59 (Step 11) API delivery endpoints, Next.js PWA screens P1-17 to P1-23, Playwright E2E
- Reconciled platform rule in `AGENTS.md` per explicit user confirmation: Phase 1 customer screens, landing page, and admin panel all live in `apps/web` (Next.js PWA, mobile-first at 390 px, responsive to 1440 px). Flutter (`apps/mobile`) deferred (not created now).
- Built Step 11 API endpoints first (with tests in `apps/api/tests/test_step11_delivery.py` and fixed test doubles in `test_assets.py` / `test_jobs.py`):
  - `GET /projects`, `GET /jobs/{id}` with per-output `outputs[]`, `POST /jobs/{id}/download-all` (queues `export.zip_build` outbox event), `GET /assets/{id}/url?download=1` (`Content-Disposition: attachment`, `<= 900s`), `POST /assets/{id}/share-link` + `GET /share/{token}` (7-day link redirecting to fresh `<= 900s` signed storage URL; `403` on invalid/expired).
- Built Step 11 web screens (`apps/web/src/components/studio/{generate-options,job-progress-ready,your-studio,video-editor-loader}.tsx` + routes `/studio`, `/studio/[projectId]/generate`, `/studio/jobs/[jobId]`, `/studio/jobs/[jobId]/ready` with `loading.tsx`/`error.tsx`/`not-found.tsx`).
- Added code splitting (`next/dynamic` for `VideoEditor`), `router.prefetch(routes.signIn)` in `intro-slider.tsx`, `apps/web/lighthouserc.json` (mobile `>= 0.9` on `/` and `/intro`), and Playwright E2E test `apps/web/tests/e2e/step11-flow.spec.ts`.
- Verified:
  - `apps/api`: `ruff check apps/api` (`All checks passed!`), `mypy app` (`Success: no issues found in 74 source files`), `pytest -q` (`86 passed, 70 warnings in 6.37s` on live PG).
  - OpenAPI sync: `openapi.json` (`46 paths`), `api-types.ts` (`OPENAPI_TS_EXIT=0`, `259.3ms`).
  - `apps/web`: `npm run lint` (`0`), `npm run typecheck` (`0`), `npm run test` (`3 files / 10 tests passed in 607ms`), `npm run build` (`14/14` static + dynamic routes, `WEB_EXITS lint=0 typecheck=0 test=0 build=0`).
  - Playwright: `npx playwright test tests/e2e/step11-flow.spec.ts` (`2 passed (23.9s)` at `mobile-390` and `desktop-1440`, `PW_EXIT=0`).
  - Hygiene: `check_env_names.py` (`ok`), `em-dash-check` (`clean`).

## 2026-12-31: Entry 58 (Step 10) Policy Shield (P1-15) and Zero-AI Face Lock
- Added configurable rules file `apps/api/app/policy/rules.json` (severe health cures `block`, general cure phrasing `warn`, guaranteed results `warn`, unproven organic claims `warn` with `has_organic_proof` flag, customer-blame copy `warn`; English, Hindi, and Gujarati patterns; zero em dashes).
- Added backward-compatible Face Lock fields on `apps/api/app/schemas/edl.py` (`VideoClipItem.source_origin` / `ai_generated`, `AudioTrack.voiceover_source` / `tts_user_confirmed` / `voice_clone_detected`).
- Built `apps/api/app/services/policy_shield.py` (`evaluate_music_licence`, `evaluate_text_rules`, `evaluate_face_lock`, `run_and_store_policy_check`, `get_latest_policy_check`), `apps/api/app/routers/policy.py` (`POST /projects/{id}/policy-check`, `GET /projects/{id}/policy-check`), registered in `app/main.py`, and added `apps/api/tests/test_policy_shield.py` (19 tests).
- Verified:
  - `apps/api`: `ruff check apps/api` (`All checks passed!`), `mypy app` (`Success: no issues found in 74 source files`), `pytest -q` (`85 passed, 64 warnings in 6.12s` on live PG).
  - Contracts: `edl.schema.json` (`EDL_SCHEMA_OK`), `openapi.json` (`43 paths`), `api-types.ts` (`OPENAPI_TS_EXIT=0`, `258ms`).
  - Hygiene: `check_env_names.py` (`ok`), `no-sqlite` (`clean`), `em-dash-check` (`clean`).

## 2026-12-31: Entry 57 Live 30s dummy clip run via scripts/smoke_e2e.py
- Fixed UTF-16LE BOM byte-offset reading in `scripts/smoke_e2e.py` `_read_latest_otp()` (PowerShell 5.1 `*>` redirection writes UTF-16LE). `ruff check scripts/smoke_e2e.py`: `All checks passed!`.
- Generated 30-second 1080x1920 @ 30fps `testsrc` + `sine` dummy clip (`dummy_30s.mp4`, `983501` bytes) and ran `scripts/smoke_e2e.py` live against all 4 real daemons.
- Exact results:
  - Asset verified: `status=ready`, `width=1080`, `height=1920`, `duration_ms=30000`, `bytes=983501`.
  - Render time: `14.25s` end-to-end (`13.08s` worker FFmpeg execution; target `< 120.00s`).
  - Progress polling: `5%` -> `14%` -> `22%` -> `31%` -> `40%` -> `49%` -> `56%` -> `64%` -> `67%` -> `76%` -> `87%` -> `100% done`.
  - Output: `h264 High`, `1080x1920`, `SAR 1:1`, `DAR 9:16`, `30/1 fps`, `aac LC`, `duration=30.000000`, `size=1080597`, upright (zero `rotate` tag / side data).
  - Exported MP4: `C:\Users\Apple\.gemini\antigravity\brain\28b3b2ee-c690-4a31-b9e4-d7c6a9573115\scratch\exported_dummy_30s.mp4`.
- Stopped all 4 temporary daemons cleanly.

## 2026-12-31: Entry 55 Saved scripts/smoke_e2e.py + transient retry for asset verification
- Saved live HTTP-only end-to-end smoke script to `scripts/smoke_e2e.py` (accepts video path, handles single/multipart presigned uploads, polls asset verification to `ready`, creates project, triggers Generate, polls progress with elapsed render time, downloads MP4, runs `ffprobe`).
- Added transient retry vs permanent rejection distinction in `apps/worker/worker/tasks/verify_and_process.py` (`TransientVerificationError`, `retryable` flag, `status="retry"` for storage download failures, `ffprobe_timeout`, `ffprobe_missing`, and `OSError`) and `apps/worker/worker/arq_app.py` (`arq.Retry` with backoff up to `max_tries=3`; leaves asset un-rejected if retries exhaust). Bad files (`empty_file`, `size_mismatch`, `invalid_magic_bytes`, corrupt container failing `ffprobe`) still mark `rejected` immediately.
- Added `test_transient_storage_and_ffprobe_errors_retry_instead_of_rejecting` in `apps/worker/tests/test_verify_and_process.py`. Did NOT add features or start `asset.thumbnail`.
- Verified:
  - `apps/worker` `mypy worker`: `Success: no issues found in 25 source files`.
  - `apps/worker` `pytest -v`: `26 passed in 6.09s`.
  - `ruff check apps/worker scripts/smoke_e2e.py`: cleaned 7 unused `noqa` directives in `smoke_e2e.py`.
  - `scripts/smoke_e2e.py --help`: exit `0`; `check_env_names.py`: `ok`; `em-dash-check`: `clean`.
- Waiting for user's full path to their 30-second video (request contained placeholder `<PASTE FULL PATH TO YOUR 30 SECOND VIDEO>`).

## 2026-12-31: Entry 54 Minimal asset verification + live HTTP-only E2E proof
- Confirmed `asset.verify_and_process` previously routed to stub `thumbnail.handle` (`failed / not_implemented`), leaving uploaded clips stuck at `uploading`.
- Implemented minimum checks only (no thumbnails, proxy transcode, waveform, transcription, or analysis):
  - `apps/worker/worker/tasks/verify_and_process.py`: `verify_asset_file` and `handle_verify_asset_upload` (existence, non-empty size and declared byte match, magic bytes, real `ffprobe` arg list with timeout, positive dimensions, duration `<= 180s`, `sha256`, scratch cleanup in `finally`).
  - `apps/worker/worker/db_ops.py`: `update_asset_verification` under transaction-scoped `app.business_id`.
  - `apps/worker/worker/arq_app.py`: wired `asset.verify_and_process` only; left `thumbnail`, `transcribe`, `analyze`, and `background.py` returning `failed / not_implemented`.
  - `apps/worker/tests/test_verify_and_process.py`: added `test_verify_asset_file_checks_size_magic_and_ffprobe` (empty, renamed `.exe`, corrupt `ftyp`, valid 2s MP4, size mismatch).
- Verified worker suite: `ruff check apps/worker` (`All checks passed!`), `mypy worker` (`Success: no issues found in 25 source files`), `pytest -v` (`25 passed in 7.47s`).
- Verified live HTTP-only E2E with zero DB seeding and zero direct function calls (all 4 real daemons):
  - `GET /ready`: `200` (`postgres: ok`, `redis: ok`, `storage: ok`).
  - Valid clip upload -> `status=ready`, `width=1080`, `height=1920`, `duration_ms=3000`, `bytes=59132` (`0.12s`).
  - Renamed `.exe` upload -> `status=rejected` (`0.01s`).
  - `POST /projects` -> `POST /projects/{id}/generate` -> `poll=0 state=running pct=5 stage=downloading_sources` -> `poll=1 state=running pct=99 stage=rendering_reel_mp4` -> `poll=2 state=done pct=100 stage=done` (`1.58s`).
  - Downloaded `65220` bytes via signed URL; `ffprobe`: `h264 High 1080x1920 30/1`, `aac LC`, `duration=3.000000`, `size=65220`.
- Stopped all 4 smoke daemons cleanly.

## 2026-12-31: Entry 53 Live HTTP-only E2E Generate proof (no test shortcuts)
- Started real `uvicorn app.main:app`, real `python -m worker.dispatcher` (`reelvani_outbox`), real `arq worker.arq_app.MediaWorkerSettings`, and real `arq worker.arq_app.RenderWorkerSettings` against live PostgreSQL and Memurai (Redis).
- Fixed ONLY the real wiring bugs exposed during live execution:
  1. Default `REDIS_URL` (`localhost` -> `127.0.0.1`) in `apps/api/app/core/config.py` and `apps/worker/worker/queues.py` (Memurai listens on IPv4 `127.0.0.1:6379`, not `::1`).
  2. Added `LocalStorageClient` (`apps/api/app/services/storage.py`), `local_transfer_url` (`apps/api/app/core/urls.py`), and `STORAGE_DRIVER=local`-only HMAC-signed transfer routes (`apps/api/app/routers/local_storage.py`).
  3. Added minimal `POST /projects` endpoint (`schemas/edl.py`, `services/editor.py`, `routers/projects.py`).
  4. Bound local-only `_dev_console_sms` in `apps/worker/worker/arq_app.py` (`APP_ENV=local` and `SMS_PROVIDER=console` only, zero phone PII).
  5. Added migration `0007_rls_preauth_insert_policies.py` allowing `reelvani_app` to `INSERT` `business_id IS NULL` rows into `audit_log` and `outbox_events` only; applied live (`alembic upgrade head` exit `0`).
  6. Added `await db.flush()` before FK-dependent child inserts in `services/auth.py`, `services/onboarding.py`, and `services/render.py` (plus `flush()` on 3 fake session test doubles).
  7. Fixed `apps/api/app/deps/auth.py` to call `set_business_context(db, business_id)` BEFORE querying `business_members` under RLS.
- Real HTTP-only E2E result:
  - `GET /ready`: `200` (`postgres: ok`, `redis: ok`, `storage: ok`).
  - `POST /auth/otp/request`: `202` -> dispatcher -> `arq` media worker (`DEV_CONSOLE_SMS`).
  - `POST /auth/otp/verify`: `200` (`is_new_user=True`, `expires_in=900`).
  - `POST /businesses`: `201` (`Smoke Test Flour Mill`, `role=owner`).
  - `POST /assets/uploads` -> `PUT` signed URL (`200`) -> `POST /assets/uploads/{id}/complete` (`200`).
  - `POST /projects` (`201`, `edl_version=1`) -> `POST /projects/{id}/generate` (`202`, `watermark_free=False`).
  - Polled `GET /jobs/{id}`: `poll=0 state=running pct=5 stage=downloading_sources` -> `poll=1 state=done pct=100 stage=done` (worker render `1.63s`).
  - `GET /assets?kind=export` -> `GET /assets/{id}/url` (`signed_ttl=900`) -> HTTP `GET` downloaded `63199` bytes.
  - `ffprobe`: `codec_name=h264`, `profile=High`, `width=1080`, `height=1920`, `r_frame_rate=30/1`, `codec_name=aac`, `profile=LC`, `duration=3.000000`, `size=63199`.
- Stopped all 4 smoke daemons cleanly and re-ran full regression suites:
  - `apps/api`: `ruff check apps/api` (`All checks passed!`), `mypy app` (`Success: no issues found in 72 source files`), `pytest -q` (`66 passed, 57 warnings in 5.71s`, including all 4 live PG RLS tests).
  - `apps/worker`: `ruff check apps/worker` (`All checks passed!`), `mypy worker` (`Success: no issues found in 25 source files`), `pytest -q` (`24 passed in 5.50s`).
  - Hygiene: `check_env_names.py` (`ok`), `no-sqlite` (`clean`), `em-dash-check` (`clean`).

## 2026-12-30: Entry 51 Job pipeline end-to-end wiring audit fix
- Confirmed all 3 audit findings: `arq_app.py` handlers were `"done"` stubs, `outbox_dispatcher.py` had no runnable process and used `rpush("queue:<name>")` (incompatible with `arq`), and `transcribe`/`analyze`/`thumbnail` (plus `background.py` tasks) were stubs. Also caught `cli.py` using `enqueue_to_redis_list`.
- Live probe (zero secrets printed): PostgreSQL `postgresql-x64-19` Running (`reelvani` and `reelvani_test` at revision `0006`, `DATABASE_URL`/`WORKER_DATABASE_URL`/`MIGRATION_DATABASE_URL`/`TEST_DATABASE_URL` all OK); Redis (`Memurai`) Running (`pong=True`); `OUTBOX_DATABASE_URL` missing and `reelvani_outbox` role not created yet.
- Implemented wiring fixes:
  - Added `apps/worker/worker/env.py` (repo-root `.env` loading on Windows/Linux), `apps/worker/worker/storage.py` (`LocalRenderStorage` / `S3RenderStorage`), `apps/worker/worker/db_ops.py` (transaction-scoped `app.business_id`, `render_jobs` / `render_outputs` / `assets` persistence + Redis pub/sub progress), and `apps/worker/worker/dispatcher.py` (`python -m worker.dispatcher`, `SKIP LOCKED`, rejects privileged roles).
  - Switched `outbox_dispatcher.py` and `cli.py` from `rpush` to `arq_pool.enqueue_job` targeting exact queue and function names.
  - Replaced stub `arq_app.py` handlers with real dispatch + DB/storage wiring for `run_render_job`.
  - Updated `transcribe.py`, `analyze.py`, `thumbnail.py`, and all 5 `background.py` handlers to return `failed` with `error_code="not_implemented"`.
  - Added `reelvani_outbox` (`NOBYPASSRLS`) role + `outbox_events_dispatcher_rw` policy to `scripts/dev_db.ps1` and `scripts/dev_db.sh`, and `OUTBOX_DATABASE_URL` placeholder to `.env.example`.
  - Added `apps/worker/tests/test_pipeline_integration.py` (real PG + real Redis `Memurai` + real FFmpeg 8.0.1) and updated `apps/worker/tests/test_queues_and_dlq.py`.
- Verified:
  - `ruff check apps/worker`: `All checks passed!`
  - `mypy worker`: `Success: no issues found in 25 source files`
  - `python -m worker.dispatcher --help`: exit `0`
  - `pytest -v`: `24 passed in 4.56s` (0 warnings, including `test_real_redis_postgres_render_pipeline_end_to_end`)
  - `check_env_names.py`: `ok`; `no-sqlite`: `clean`; `em-dash-check`: `clean`
  - Steps 6 and 9 kept unchecked in `docs/STATUS.md` until `reelvani_outbox` / `OUTBOX_DATABASE_URL` is created and `python -m worker.dispatcher --once` is verified live.

## 2026-12-30: Entry 50 (Step 9) Flutter/API-first stack rule and FFmpeg render pipeline
- Updated `AGENTS.md` stack rule: Flutter mobile (`apps/mobile`, Riverpod + `dio` generated OpenAPI client), Next.js (`apps/web`) landing page and admin panel only, API is the product. No new customer UI added in `apps/web`.
- Added render limit settings to `apps/api/app/core/config.py` and `.env.example` (`RENDER_JOB_TIMEOUT_SECONDS=180`, `RENDER_MEMORY_LIMIT_MB=1024`, `RENDER_FFMPEG_THREADS=2`, `RENDER_SCRATCH_ROOT`).
- Built `apps/api/app/schemas/render.py`, `apps/api/app/services/render.py`, `apps/api/app/routers/render.py` (`POST /projects/{id}/generate` with Policy Shield `409`, atomic `FOR UPDATE` quota `402`/Studio `watermark_free=true`, idempotency `200`, up to 10 `render_output` rows, `outbox_events` `render.job`, `audit_log` `export.generate_requested`; `POST /jobs/{id}/retry-failed` P1-21 targeted retry), registered router in `app/main.py`, and allowed `partial -> queued` in both API and worker state machines.
- Built `apps/worker/worker/fair_queue.py` (`FairRoundRobinQueue` + `QueueWaitMetrics`) and `apps/worker/worker/tasks/render.py` (proxy guard, single arg-list FFmpeg filter graph, `libass` Noto/Kesar captions, logo overlay, `-14 LUFS` audio chain, H.264 High/AAC/`1080x1920`/`30 fps`/`+faststart`/CRF 20/`veryfast`, zero `"Tailored for"` guard, Free plan Reelvani mark, `-progress pipe:1` parser, independent partial outputs, timeout/POSIX memory limit/runaway kill, guaranteed scratch cleanup).
- Added `apps/api/tests/test_generate.py` and `apps/worker/tests/test_render.py` (real FFmpeg 8.0.1 5s golden-file render + probe + loudnorm verification, partial failure + retry, cancel mid-run, timeout, proxy guard, fair queue metrics).
- Verified:
  - `apps/api`: `ruff check apps/api` (`All checks passed!`), `mypy app` (`Success: no issues found in 71 source files`), `pytest -q -k "not test_tenant_isolation"` (`62 passed, 4 deselected, 57 warnings in 4.14s`).
  - `apps/worker`: `ruff check apps/worker` (`All checks passed!`), `mypy worker` (`Success: no issues found in 21 source files`), `pytest -q` (`22 passed in 4.33s`, including real FFmpeg 8.0.1 `test_golden_file_5s_render_checks_duration_resolution_and_loudness`).
  - OpenAPI sync: `packages/shared-contracts/openapi.json` (`41 paths`), `api-types.ts` regenerated (`217.7ms`), `apps/web` `npm run typecheck` (`WEB_TYPECHECK_EXIT=0`).
  - Repo checks: `check_env_names.py` (`ok`), `no-sqlite` tracked+untracked scan (`clean`), em dash check (`clean`).
  - Not run live yet: real PostgreSQL `0001`-`0006` + `t4` RLS tests, live Redis/`arq` worker runtime, and live Garage S3 upload/download (see `docs/VERIFY_LOG.md`).

## 2026-12-30: Entry 49 (Step 8) Voiceover, captions (Kesar + SRT), licensed music, and -14 LUFS audio
- Added `apps/api/alembic/versions/0006_music_tracks.py` (`music_tracks` non-tenant table, required unique `licence_id`, `ck_music_tracks_duration`, `ix_music_tracks_active_mood`, `SELECT`-only grants to `reelvani_app`/`reelvani_worker`, clean `downgrade`), updated `MusicTrack` model, `NON_TENANT_TABLES`, `tests/test_models_ddl.py` (23 tables), and `docs/SECURITY.md` (`t6`).
- Added `"kesar"` (`#F59E0B`) to `CaptionStylePreset` in `apps/api/app/schemas/edl.py`; re-exported `packages/shared-contracts/edl.schema.json` (confirmed `"kesar"` at line 78) and regenerated `openapi.json` (`39 paths`) + `packages/shared-contracts/api-types.ts` + `apps/web/src/lib/api-types.ts` (`202.8ms`).
- Built `apps/api/app/services/audio.py`, `apps/api/app/ai/tts_provider.py` (`TTS_PROVIDER`, `TTS_TIMEOUT_SECONDS=15.0`, Zero-AI Face Lock + explicit opt-in), `apps/api/app/routers/audio.py` (`GET /projects/{id}/captions.srt`, `GET /music-tracks`, `POST /music/policy-check`, `POST /projects/{id}/voiceover/tts`), `apps/worker/worker/tasks/audio_filters.py` (`voice_clarity`/`warm` EQ, `sidechaincompress` ducking, `-14.0 LUFS` `loudnorm` + `1.0 LU` tolerance parser), and Step 8 UI additions in `apps/web/src/components/studio/video-editor.tsx`.
- Fixed 1 ruff `I001` import-wrap error in `apps/api/app/db/models/media.py`.
- Verified:
  - `apps/api`: `ruff check apps/api` (`All checks passed!`), `mypy app` (`Success: no issues found in 68 source files`), `pytest -q -k "not test_tenant_isolation"` (`60 passed, 4 deselected, 46 warnings in 4.23s`).
  - `alembic`: offline PostgreSQL `upgrade head --sql` (`ALEMBIC_UP=0`, creates `music_tracks`, `licence_id`, `ix_music_tracks_active_mood`, `GRANT SELECT` to `reelvani_app`/`reelvani_worker`) and `downgrade 0006:0005 --sql` (`ALEMBIC_DOWN=0`, `DROP TABLE music_tracks`).
  - `apps/worker`: `ruff check apps/worker` (`All checks passed!`), `mypy worker` (`Success: no issues found in 20 source files`), `pytest -q` (`17 passed in 0.60s`).
  - `apps/web`: `npm run lint` (0 errors), `npm run typecheck` (0 errors), `npm run test` (`3 passed, 10 tests passed in 591ms`), `npm run build` (`13/13` static routes + dynamic `/studio/[projectId]/edit`, `WEB_EXITS lint=0 typecheck=0 test=0 build=0`).
  - Repo checks: `check_env_names.py` (`ok`), `no-sqlite` tracked and untracked scan (`clean`), `fetch(` outside `api-client.ts` (`clean`), em dash check (`clean`).
  - Not run live yet: real PostgreSQL `0001`-`0006` + `t4` RLS tests, live Redis/arq, live FFmpeg `loudnorm` execution, and real `TTS_PROVIDER` API calls (keys not configured).

## 2026-12-30: Entry 48 (Step 7) Non-destructive edit engine, analysis worker, and 9:16 client-side editor UI
- Built versioned EDL schema (`apps/api/app/schemas/edl.py`) exported to `packages/shared-contracts/edl.schema.json` (`overlays.tailored_for_mark.preview_only: Literal[True] = True`).
- Built `apps/api/app/services/editor.py` and `apps/api/app/routers/projects.py` (`GET/PUT /projects/{id}/edl` with `edl_version` optimistic locking returning `409`, `POST /projects/{id}/analyze` queuing `asr.transcribe`, `GET /projects/{id}/suggestions`, `POST /projects/{id}/instructions/preview` via AI Gateway `edit_instruction_to_ops`, `POST /projects/{id}/suggestions/{sid}/apply`).
- Built `apps/worker/worker/tasks/analyze_engine.py` (FFmpeg `silencedetect` arg list + parser, dead-air cuts, sentence-boundary jump cuts, loudness-peak `1.12x` punch-ins, P1-16 first-3s hook score & fix).
- Built `/studio/[projectId]/edit` (`apps/web/src/components/studio/video-editor.tsx`) playing client-side from proxy `<video>` applying EDL on obsidian `#0B0F19` 9:16 stage (zero server render, preview-only `"Tailored for [Business]"`, undo/redo stack, one-tap tools, hook check card, typed instruction preview approval).
- Cleaned `"no SQLite"` wording out of 6 API test docstrings so `.github/workflows/ci.yml`'s strict `no-sqlite` grep passes cleanly.
- Verified:
  - `apps/api`: `ruff check .` (`All checks passed!`), `mypy app` (`Success: no issues found in 65 source files`), `pytest -q -k "not test_tenant_isolation"` (`56 passed, 4 deselected, 1 warning in 3.85s`).
  - `apps/worker`: `ruff check .` (`All checks passed!`), `mypy worker` (`Success: no issues found in 19 source files`), `pytest -q` (`15 passed in 0.52s`).
  - `apps/web`: `npm run lint` (0 errors), `npm run typecheck` (0 errors), `npm run test` (`3 passed, 10 tests passed in 656ms`), `npm run build` (`13/13` static routes + dynamic `/studio/[projectId]/edit`).
  - Contracts: `packages/shared-contracts/edl.schema.json` exported; `openapi.json` (`35 paths`) + `api-types.ts` regenerated (`178ms`).
  - Repo checks: `check_env_names.py` (`ok`), `fetch(` outside `api-client.ts` (clean), CI `no-sqlite` check (clean after docstring cleanup), em dash check (clean).
  - Not run live yet: `faster-whisper` & FFmpeg live analysis runtime, live PG/Redis tests (see `docs/VERIFY_LOG.md`).

## 2026-12-30: Entry 45 (Step 6b) AI Gateway, admin panel, and 50-case eval harness
- Built `apps/api/app/ai/`: `schemas.py` (all 8 tasks: `transcribe`, `clean_captions`, `translate`, `hook_suggest`, `claim_check`, `edit_instruction_to_ops`, `caption_style_suggest`, `tts`), `redaction.py` (phone/email redaction, no media bytes to LLMs, Zero-AI Face Lock), `fallbacks.py` (deterministic rule-based fallbacks), `circuit_breaker.py` (5 failures in 60 s -> open, retry after 60 s), `providers.py` (`OpenAIAdapter`, `GeminiAdapter`, `ClaudeAdapter`, `WhisperAsrAdapter`, `mask_api_key`), and `gateway.py` (kill switch, `ai_assist_enabled`, Redis cache, budgets + 80% cap alert, ordered fallback, JSON schema validation + 1 retry with error, `ai_usage` logging).
- Added live-safe rule-`t5` migration `0005_admin_ai_rls_and_flags.py` (`prompt_version` on `ai_usage` + narrow `reelvani_admin_ro` SELECT policy, no `BYPASSRLS`). Updated `config.py`, `.env.example`, `billing_ai_audit.py`, `main.py`, `docs/SECURITY.md`, and `docs/API.md`.
- Built `/admin/ai` API (`apps/api/app/routers/admin_ai.py`: MFA-gated `admin_users`, CSRF token required on writes, `key_set` + `key_last4` only, test-connection, route ordering, kill switch, missing-provider warnings, `audit_log` on every write) and web panel (`apps/web/src/app/admin/ai` + `src/components/admin/admin-ai-panel.tsx` using generated `api-types.ts`).
- Built `scripts/ai_eval/` (`fixtures.json`: 50 `gu`/`hi`/`mr`/`en` cases; `run_eval.py`: `rule_fallback` baseline 100.0% accuracy, 0 micro-USD, 0.039 ms avg).
- Added `apps/api/tests/test_ai_gateway.py` (zero SQLite, fake providers + `fakeredis`).
- Verified:
  - `apps/api`: `ruff check .` (`All checks passed!`), `mypy app` (`Success: no issues found in 62 source files`), `pytest -q -k "not test_tenant_isolation"` (`54 passed, 3 deselected, 1 warning in 3.96s`).
  - `alembic`: offline PostgreSQL `0005` upgrade (`ai_usage_admin_ro_select`, `prompt_version`) and downgrade `0005:0004` exited `0`.
  - OpenAPI sync: `packages/shared-contracts/openapi.json` (`30 paths`), `api-types.ts`, and `apps/web/src/lib/api-types.ts` regenerated (`199.5ms`).
  - `apps/web`: `npm run lint` (clean after fixing `useEffect` in `admin-ai-panel.tsx`), `npm run typecheck` (0 errors), `npm run test` (`3 passed, 10 tests passed in 1.41s`), `npm run build` (`13/13` static routes including `/admin/ai`).
  - Repo checks: `check_env_names.py` (`ok`), CI `no-sqlite` (clean), `fetch(` outside `api-client.ts` (clean), em dash check (clean).
  - Not run live yet: real LLM provider API calls (keys not configured), live PostgreSQL `0001`-`0005` & `t4` tests, live Redis.

## 2026-12-30: Entry 44 (Step 6) Job queue and workers (`arq`, outbox dispatcher, SSE, cancel, DLQ CLI)
- Selected **`arq`** (async-native Redis queue, lighter than Celery for FastAPI/SQLAlchemy async) with separate `media`, `asr`, and `render` queues. Installed `arq 0.28.0`, `fakeredis 2.42.1`, `hiredis 3.5.0`, pinned `redis>=5,<6` in `apps/api/requirements.txt`.
- Added live-safe rule-`t5` migration `apps/api/alembic/versions/0004_outbox_dispatcher_policy.py` (narrow policy `outbox_events_dispatcher_rw` for low-privilege `reelvani_outbox`, NO `BYPASSRLS`). Documented in `docs/SECURITY.md`.
- Built API `schemas/jobs.py`, `services/jobs.py`, `routers/jobs.py` (`POST /jobs` idempotent + per-business cap queue position, `GET /jobs/{id}` poll fallback, `GET /jobs/{id}/events` SSE via Redis pub/sub, `POST /jobs/{id}/cancel` flag keeping completed files), updated `config.py`, `main.py`, `.env.example`, and synced OpenAPI (`23 paths`).
- Built worker `queues.py` (`media`/`asr`/`render`, graceful shutdown requeue helper), `dlq.py` (DLQ + retry counters + alert when count > 0), `outbox_dispatcher.py` (`FOR UPDATE SKIP LOCKED`), `arq_app.py`, `cli.py` (`dlq-list`, `dlq-requeue`), and `tasks/background.py` (`email.verify`, `usage.record`, `receipt.send`, `storage.cleanup`, `export.zip_build`).
- Fixed async test ordering in `tests/test_jobs.py` (`httpx.AsyncClient` + background publisher after SSE subscribe) and import order in `apps/worker/tests/test_queues_and_dlq.py`.
- Verified:
  - `apps/api`: `ruff check .` (`All checks passed!`), `mypy app` (`Success: no issues found in 54 source files`), `pytest -q -k "not test_tenant_isolation"` (`48 passed, 3 deselected, 1 warning in 3.62s`).
  - `alembic`: offline PostgreSQL `0004` upgrade (`outbox_events_dispatcher_rw`) and downgrade `0004:0003` exited `0`.
  - `apps/worker`: `ruff check .` (clean after import sort), `mypy worker` (`Success: no issues found in 18 source files`), `pytest -q` (`13 passed in 0.71s`).
  - Repo checks: `check_env_names.py` (`ok`), CI `no-sqlite` (clean), source-only em dash check (clean).
  - Not run live yet: real Redis + `arq` worker runtime + live PostgreSQL `0001`-`0004` & `t4` tests (pending local `.env` PG/Redis setup).

## 2026-12-30: Entry 43 (Step 5) Upload pipeline, Garage decision, proxy/variants, and gallery UI
- Checked current licence/maintenance status via web search: **Garage** (AGPLv3, actively maintained v2.x, NLnet-funded) selected over MinIO CE (`minio/minio` permanently archived read-only April 25, 2026). Documented in `docs/MEDIA.md`.
- Backend (`apps/api/`): `app/services/storage.py` (S3-compatible client, 70% warn / 85% reject disk guard, `<= 900 s` signed TTL), `app/services/upload_validation.py` (500 MB, 3 min, magic bytes rejecting renamed `.exe`), `app/schemas/assets.py`, `app/services/assets.py`, `app/routers/assets.py` (`POST /assets/uploads`, `POST /assets/uploads/{id}/complete`, `GET /assets`, `GET /assets/{id}/url`, `DELETE /assets/{id}`), wired `POST /businesses/{id}/logo`, kept `storage_key.py` lowercase-only check intact while supporting `{business_id}/{asset_id}/{name}`.
- Worker (`apps/worker/`): `worker/tasks/verify_and_process.py` (magic bytes, `ffprobe`/FFmpeg arg lists only, `-map_metadata -1`, 720p 9:16 low-bitrate proxy, thumbnail, waveform, immutable `64/128/256/320/640/1080` WebP/AVIF/JPEG variants).
- Web (`apps/web/`): OpenAPI (`19 paths`) + TS types regenerated; built `/studio/new` (`P1-07` chunked uploader with progress, pause/resume, retry + `P1-07b` `MediaRecorder` 9:16 safe-zone guide) and `/studio/clips` (`P1-24`/`P1-24b`/`W1-24` gallery/folders using lazy-loaded `320` variant thumbnails, width/height, blur placeholders).
- Verified:
  - `apps/api`: `ruff check .` (`All checks passed!`), `mypy app` (`Success: no issues found in 51 source files`), `pytest -q -k "not test_tenant_isolation"` (`45 passed, 3 deselected, 1 warning in 3.51s`).
  - `apps/worker`: `ruff check .` (`All checks passed!`), `mypy worker` (`Success: no issues found in 12 source files`), `pytest -q` (`9 passed in 0.08s`).
  - `apps/web`: `npm run lint` (0 errors after moving missing-business check inside async `load()`), `npm run typecheck` (0 errors), `npm run test` (`3 passed, 10 tests passed in 612ms`), `npm run build` (`12/12` static routes including `/studio/new` and `/studio/clips`).
  - Repo checks: `check_env_names.py` (`ok`), CI `no-sqlite` (clean), `fetch(` outside `api-client.ts` (clean), em dash check (clean).
  - Not run live yet: Garage/R2 S3 server + `ffmpeg`/`ffprobe` runtime execution + live PostgreSQL `0001`-`0003` & `t4` tests (pending local `.env` PG/S3 setup).

## 2026-12-30: Entry 42 (Step 4) Onboarding data layer and UI (P1-01, P1-01b, W1-01, W1-01b)
- Added live-safe migration `apps/api/alembic/versions/0003_user_email_verified_at.py` + `User.email_verified_at` and added/installed `email-validator>=2.2`.
- Built `app/services/brand_tint.py` (WCAG AA contrast-checked dominant tint picker + category default brand memory seeding including locked `"Never blame customers"`), `app/schemas/onboarding.py`, `app/services/onboarding.py`, `app/routers/onboarding.py` (`GET/PUT /me/profile`, `GET/POST/PUT/DELETE /businesses`, `POST /businesses/{id}/logo` contract-only returning `501 upload_pipeline_not_wired`, `GET/PUT /brand-memory`), and `apps/api/tests/test_onboarding.py`.
- Synced OpenAPI (`14 paths`) to `packages/shared-contracts/{openapi.json,api-types.ts}` and `apps/web/src/lib/api-types.ts`.
- Built `/intro` (5-slide swipeable tour + Next + Skip), `/sign-in` (P1-00), `/sign-in/verify` (P1-00b), `/businesses` (`Your businesses` + switcher), `/start/logo` (P1-01b WCAG AA tint preview + Step 5 contract), and upgraded `/start/business` (`P1-01`/`W1-01` with separate Personal and Business sections, category chips, address, 500-char description, greeting by name, locked rule chip), with `loading.tsx`/`error.tsx`/`not-found.tsx` on all new routes and generated types only from `src/lib/api-types.ts`.
- Verified:
  - `apps/api`: `ruff check .` (`All checks passed!`), `mypy app` (`Success: no issues found in 46 source files`), `pytest -q -k "not test_tenant_isolation"` (`42 passed, 3 deselected, 1 warning in 3.23s`).
  - `alembic`: offline PostgreSQL `0003` upgrade (`ALTER TABLE users ADD COLUMN email_verified_at TIMESTAMP WITH TIME ZONE`) and downgrade `0003:0002` exited `0`.
  - `apps/web`: `npm run lint` (0 errors), `npm run typecheck` (0 errors), `npm run test` (`3 passed, 10 tests passed in 596ms`), `npm run build` (`10/10` static routes including `/intro`, `/sign-in`, `/sign-in/verify`, `/start/business`, `/start/logo`, `/businesses`).
  - Repo checks: `check_env_names.py` (`ok`), `fetch(` outside `api-client.ts` (clean), CI `no-sqlite` (clean), em dash check across `apps/web/src`, `apps/api/app`, `apps/api/tests`, and `docs/API.md` (clean).
  - Not run live yet: `alembic` `0001` to `0003` and 3 live PG `t4` tests remain pending local `PGPASSWORD` + `scripts/dev_db.ps1` + PostgreSQL URLs in `.env`. Also note: Playwright E2E and visual diff against the design artifact were not re-run in this turn.

## 2026-12-30: Entry 41 (Step 3) Phone OTP authentication, rotating refresh tokens, and `get_current_business`
- Added live-safe migration `apps/api/alembic/versions/0002_auth_refresh_family.py` (nullable `family_id`, backfill, `NOT NULL`, `ix_refresh_tokens_family_id`) and `RefreshToken.family_id`.
- Extended `app/core/config.py` (OTP/JWT TTLs, SMS provider/fallback/timeout settings, rate limits), `.env.example` (names/placeholders only), `app/core/security.py` (`verify_code_constant_time`, `new_refresh_token`, `hash_token`, `typ=access` + `jti`), and `app/main.py` (`X-Business-Id` CORS header, auth router).
- Added `app/services/sms.py` (`SmsSender`, `ConsoleSmsSender` refusing production, `Msg91SmsSender`, `TwilioSmsSender`, 1 retry + fallback), `app/services/rate_limit.py` (Redis hashed buckets), `app/services/auth_metrics.py` (`login_success_rate`, `otp_delivery_ms`), `app/schemas/auth.py`, `app/services/auth.py`, `app/deps/auth.py` (`get_current_user`, `get_current_business`), `app/routers/auth.py`, and `apps/worker/worker/tasks/send_sms.py`.
- Resolved internal prompt conflict per newest explicit rule: first verify creates **only** the `users` row (`phone_e164`), no empty business.
- Added `apps/api/tests/test_auth.py` (no SQLite: async fake session test double) and `apps/worker/tests/test_send_sms.py`. Updated `docs/API.md`, `docs/STATUS.md`, and `docs/INSTRUCTIONS_LOG.md` (Entry 41).
- Verified:
  - `apps/api`: `ruff check .` (`All checks passed!`), `mypy app` (`Success: no issues found in 42 source files`), `pytest -q -k "not test_tenant_isolation"` (`40 passed, 3 deselected, 1 warning in 4.21s`).
  - `alembic`: offline PostgreSQL `upgrade head --sql` (adds nullable `family_id`, backfills, sets `NOT NULL`, creates `ix_refresh_tokens_family_id`) and `downgrade 0002:0001 --sql` exited `0`.
  - `apps/worker`: `ruff check .` (`All checks passed!`), `mypy worker` (`Success: no issues found in 11 source files`), `pytest -q` (`7 passed in 0.05s`).
  - OpenAPI sync: `openapi.json` (`9 paths`), `packages/shared-contracts/api-types.ts`, and `apps/web/src/lib/api-types.ts` regenerated (`180.1ms`).
  - `python scripts/check_env_names.py`: `ok`; CI `no-sqlite` check: `clean`; em dash check: `clean`.
  - Not run live yet: `alembic upgrade head` (`0002`) and 3 live PG `t4` tests in `test_tenant_isolation.py` remain pending local `PGPASSWORD` + `scripts/dev_db.ps1` + PostgreSQL URLs in `.env`.

## 2026-12-30: Entry 34 Step 1b PostgreSQL migration re-check and CI sqlite-grep fix
- Re-verified all 7 Step 1b items against `HEAD` and working tree (did NOT delete Prompt 2's `0001_phase1_baseline.py`).
- Caught and fixed a real CI failure: `apps/api/tests/test_tenant_isolation.py:3` had `(never SQLite)` in its docstring, which tripped `.github/workflows/ci.yml`'s `no sqlite in code or dependencies` grep check. Reworded to `(real PostgreSQL 16+)`.
- Verified: exact CI sqlite grep check (0 unexpected hits), installed venv drivers (`asyncpg 0.32.0`, `psycopg 3.3.11`, zero MySQL/SQLite packages), `ruff check` on `apps/api/tests/test_tenant_isolation.py`, `check_env_names.py` (`ok`), em dash check (clean).

## 2026-12-30: Entry 33 Step 1 scaffold audit re-check
- Re-audited repo structure, Tasks 1 to 6, and Performance add-on against the current working tree.
- Fixed minor drift in `docs/ARCHITECTURE.md` (`scripts/dev_db.ps1` alongside `scripts/dev_db.sh`; added `PRODUCTION_READINESS.md` and `BUILD_PLAYBOOK.md` to docs list).
- Verified:
  - `apps/api`: `ruff check .` (`All checks passed!`), `mypy app` (`Success: no issues found in 35 source files`).
  - `apps/api pytest -q` (raw local `.env`): ERROR collecting `tests/test_health_and_middleware.py` (`ModuleNotFoundError: No module named 'pymysql'` because gitignored `.env` still has `mysql+pymysql` schemes for `DATABASE_URL` and `TEST_DATABASE_URL`).
  - `apps/api pytest -q` (with `postgresql+asyncpg://reelvani_app@127.0.0.1:5432/...` env overrides): `31 passed, 3 failed, 1 warning in 4.11s` (all 3 failures are live PG `t4` tests in `tests/test_tenant_isolation.py` returning `fe_sendauth: no password supplied` until `scripts/dev_db.ps1` populates local PG roles and `.env`).
  - `apps/worker`: `ruff check .` (`All checks passed!`), `mypy worker` (`Success: no issues found in 10 source files`), `pytest -q` (`5 passed in 0.04s`).
  - `docs/STATUS.md` remains unchecked pending live PostgreSQL verification.

## 2026-12-30: Entry 31 add production readiness scope rule to `AGENTS.md`
- Added `## Scope and production readiness` to `AGENTS.md` with the 4 requested rule lines referencing `docs/PRODUCTION_READINESS.md`, keeping the map itself out of `AGENTS.md`.
- Updated `docs/STATUS.md`, `docs/INSTRUCTIONS_LOG.md` (Entry 31), and this entry.
- Verified: em dash check and `python scripts/check_env_names.py` (results recorded below / in response).

## 2026-12-30: Entry 29 (Prompt 2) Phase 1 PostgreSQL 16+ schema and baseline migration
- Created `apps/api/app/db/compat.py` (UUIDv7, native `UUID`, `TIMESTAMPTZ`, `JSONB`, `rls_policy_sql()` using `NULLIF(current_setting('app.business_id', true), '')::uuid`).
- Wrote all 22 Phase 1 models in `apps/api/app/db/models/` (`base.py`, `user.py`, `business.py`, `media.py`, `jobs.py`, `billing_ai_audit.py`, `__init__.py`) and removed old pre-Prompt-2 model files. Updated `app/models/__init__.py` and `scripts/verify_media.py`.
- Created `apps/api/alembic/versions/0001_phase1_baseline.py` with `upgrade()`/`downgrade()`, seeded plans (`free`, `studio`), `ENABLE` + `FORCE ROW LEVEL SECURITY` on 14 tenant tables, and least-privilege DML-only grants for `reelvani_app`/`reelvani_worker`.
- Added async RLS context helpers (`set_business_context`, `clear_business_context`, `business_session`, `BusinessScopedRepo`) in `tenant_scope.py` and `apps/worker/worker/db_context.py`.
- Added `tests/explain_helper.py`, upgraded `tests/test_models_ddl.py`, and implemented full rule-`t4` RLS isolation suite in `tests/test_tenant_isolation.py`.
- Updated `.github/workflows/ci.yml`, `docs/SECURITY.md`, `docs/DATABASE.md`, `docs/STATUS.md`, and `docs/INSTRUCTIONS_LOG.md` (Entry 29).
- Verified:
  - `apps/api`: `ruff check .` (clean after import sort fix), `mypy app` (`Success: no issues found in 35 source files`), `pytest -q` (`31 passed, 3 skipped, 1 warning in 2.71s`; 3 skipped are live PostgreSQL `t4` tests in `test_tenant_isolation.py` waiting on local `.env` PostgreSQL setup).
  - `apps/worker`: `ruff check .` (clean), `mypy worker` (`Success: no issues found in 10 source files`, strict), `pytest -q` (`5 passed in 0.04s`).
  - `scripts/verify_media.py`: `ruff check` (clean after import sort/noqa cleanup).
  - `apps/api/alembic/env.py`: added `run_migrations_offline()`; offline `alembic upgrade head --sql` and `downgrade 0001:base --sql` compiled all 22 tables, `free`/`studio` plan seeds, 14 `ENABLE` + `FORCE ROW LEVEL SECURITY` policies using `app.business_id`, zero `ENUM`/`CREATE TYPE`, and full `downgrade()` drops cleanly (`exit=0`).
  - `python scripts/check_env_names.py`: `ok`. Em dash check across docs: clean.
  - Not run live yet: `alembic upgrade head && downgrade base && upgrade head` against a real PostgreSQL DB (blocked because local `.env` still holds old MySQL URLs and `PGPASSWORD` is unset in this shell).

## 2026-12-30: Entry 27 Step 1b re-check (explicit `NOBYPASSRLS` on `reelvani_owner`)
- Verified all 7 Step 1b items were already complete in the working tree.
- Added explicit `NOBYPASSRLS` to `reelvani_owner` creation in both `scripts/dev_db.ps1` and `scripts/dev_db.sh` (matching `reelvani_app` and `reelvani_worker`).
- Logged Entry 27 in `docs/INSTRUCTIONS_LOG.md`.

## 2026-12-30: Entry 26 scaffold audit fix (`MIGRATION_DATABASE_URL` & `WORKER_DATABASE_URL`)
- Audited the scaffold against Entry 25 `AGENTS.md`. Found and fixed: `MIGRATION_DATABASE_URL` (`reelvani_owner`, Alembic only) and `WORKER_DATABASE_URL` (`reelvani_worker`) were missing from `Settings`, `.env.example`, and `alembic/env.py`.
- Updated `apps/api/app/core/config.py` (added `migration_database_url`, `worker_database_url`, `migration_sync_database_url`, defaulted runtime URL user to `reelvani_app`), `apps/api/alembic/env.py` (uses `migration_sync_database_url`), `.env.example`, `apps/api/tests/test_health_and_middleware.py`, `docs/ARCHITECTURE.md`, `docs/STATUS.md`, and `docs/INSTRUCTIONS_LOG.md` (Entry 26).
- Verified: `apps/api` (`ruff` clean, `mypy` clean 35 files, `pytest` 28 passed / 1 skipped), `apps/worker` (`ruff`, `mypy`, `pytest`), `scripts/openapi-sync.sh`, `check_env_names.py`, em-dash check.

## 2026-12-30: Entry 25 canonical names and expanded RLS rules (`t1` to `t7`)
- Updated `AGENTS.md` with canonical names (`app.business_id`, `MIGRATION_DATABASE_URL`, `reelvani_owner`, `reelvani_app`, `reelvani_worker`, `dev_readonly`, `scripts/dev_db.ps1`, `scripts/dev_db.sh`), AI provider key `600` rule, `Garage` in `p6`, and `t1` to `t7` RLS rules.
- Replaced `app.current_business_id` with canonical **`app.business_id`** across `docs/DATABASE.md`, `docs/ARCHITECTURE.md`, `docs/STATUS.md`, `segments/README.md`, `apps/api/app/db/tenant_scope.py`, and `apps/api/tests/test_tenant_isolation.py`.
- Kept all playbook steps (`0`, `1`, `1b`, `2` to `6`, `6b`, `7` to `14`, `15`, `15b`, `15c`) unchecked in `docs/STATUS.md`.
- Logged Entry 25 in `docs/INSTRUCTIONS_LOG.md` (noting it supersedes Entry 24 on the RLS setting name).
- Verified: `git grep app.current_business_id` (0 active hits), em dash check clean, `python scripts/check_env_names.py` (`ok`).

## 2026-12-30: Entry 18 (Step 1b) migrated scaffold from MySQL 8.4 to PostgreSQL 16+
- Removed `apps/api/alembic/versions/0001_initial.py` (kept `.gitkeep` for Prompt 2 clean baseline), removed `scripts/backup-mysql.sh` (replaced with `scripts/backup-postgres.sh`), uninstalled `pymysql` and `aiomysql` from `apps/api/.venv`.
- Updated `alembic/env.py` (`sync_database_url`), `apps/api/app/db/models/*` (portable PostgreSQL 16+ types, `DateTime(timezone=True)`, `VARCHAR` + `CheckConstraint`, zero `ENUM`, zero MySQL imports), `tenant_scope.py`, `tests/test_models_ddl.py` (`postgresql.dialect()`), and `tests/test_tenant_isolation.py` (PostgreSQL only).
- Added `scripts/dev_db.sh` (offline setup, `APP_ENV=local` guard refusing to create `dev_readonly` outside local), updated `scripts/dev.sh` (`pg_isready` + `redis-cli ping`), added `no sqlite in code or dependencies` check to `.github/workflows/ci.yml`.
- Rewrote `docs/DATABASE.md` (roles, RLS, DBeaver/pgAdmin SSH tunnel guide, `pg_stat_statements`, `log_min_duration_statement`), updated `README.md`, `docs/SECURITY.md`, `segments/README.md`, `docs/STATUS.md`, and `docs/INSTRUCTIONS_LOG.md` (Entry 18).
- Verified:
  - `apps/api`: `ruff check .` (`All checks passed!`), `mypy app` (`Success: no issues found in 35 source files`), `pytest -q` (`28 passed, 1 skipped, 1 warning in 2.53s`; skipped = `test_tenant_isolation.py` waiting on real PostgreSQL 16+ `TEST_DATABASE_URL`).
  - `apps/worker`: `ruff check .` (`All checks passed!`), `mypy worker` (`Success: no issues found in 9 source files`), `pytest -q` (`5 passed in 0.05s`).
  - Shell syntax (`bash -n`): `dev_db.sh`, `dev.sh`, `backup-postgres.sh` all exit `0`.
  - Guard test: `APP_ENV=production bash scripts/dev_db.sh` refused to run (`exit=1`).
  - MySQL/SQLite code audit (`git grep`): zero MySQL code/driver references left in `apps/`, `scripts/`, `segments/`, `.github/`, `README.md`, `docs/SECURITY.md`; only the explicit anti-SQLite guard in `config.py` + `test_config.py`.
  - `python scripts/check_env_names.py`: `ok`. Em dash check across edited docs: clean.

## 2026-12-30: Entry 17 Step 1 scaffold audit aligned to PostgreSQL 16+ (`asyncpg`)
- Installed `asyncpg` and `psycopg[binary]` in `apps/api/.venv`; replaced `pymysql`/`aiomysql` in `apps/api/requirements.txt`.
- Updated `config.py` (PostgreSQL URLs, `sync_database_url`/`async_database_url`, `db_ssl_required`, SQLite rejection), `db/session.py` (`asyncpg` + `psycopg` pools from env), `routers/health.py` (`postgres`, `redis`, `storage` checks with redacted server-side JSON error logging), `.env.example`, `.github/workflows/ci.yml` (`postgres:16` service container), `docs/ARCHITECTURE.md`, `docs/API.md`, and `docs/STATUS.md` (exact titles for `1b`, `15`, `15c` from `docs/BUILD_PLAYBOOK.md`).
- Updated `tests/test_config.py` and `tests/test_health_and_middleware.py` for PostgreSQL 16+.
- Verified:
  - `apps/api`: `ruff check .` (clean), `mypy app` (0 issues in 35 files), `pytest -q` (`28 passed, 1 failed` in 4.48s; `test_tenant_isolation.py` still picked up old MySQL `TEST_DATABASE_URL` from `.env` and failed with `1045`; Step 1b will migrate `.env`, models, and isolation test to PostgreSQL 16+ RLS).
  - `apps/worker`: `ruff check .` (clean), `mypy worker` (0 issues in 9 files, strict), `pytest -q` (`5 passed in 0.05s`).
  - `scripts/openapi-sync.sh`: exit 0 (`openapi.json` 4 paths, `api-types.ts` and `apps/web/src/lib/api-types.ts` generated in 53.5ms).
  - Live `GET /health`: `HTTP 200` `{"status":"ok"}` (2.02 ms).
  - Live `GET /ready` (with `DATABASE_URL=postgresql+asyncpg://reelvani@localhost:5432/reelvani`): `HTTP 503` `{"status":"degraded","env":"development","storage_driver":"local","checks":{"postgres":{"status":"error","detail":"timeout"},"redis":{"status":"error","detail":"unreachable"},"storage":{"status":"ok","detail":"ok"}}}` (3014.41 ms; JSON `WARNING` logs emitted for `postgres`, `redis`, and `slow request`).
  - Repo checks: `python scripts/check_env_names.py` (`ok`), em dashes clean across docs and `AGENTS.md`/`CLAUDE.md`.

## 2026-12-30: Entry 16 rules pivot to PostgreSQL 16+ (`asyncpg`), RLS, and Hostinger VPS
- Updated root `AGENTS.md` to pivot stack from MySQL 8.4 to **PostgreSQL 16+ (`asyncpg`)** with NO SQLite anywhere, native `UUID` (UUIDv7), `TIMESTAMPTZ` UTC, `JSONB`, `VARCHAR` + `CHECK`, **Tenant Isolation Rules (`t1` to `t4`)**, **Database Tooling Rules (`d1` to `d3`)**, and **Hostinger KVM VPS** phase-one deployment rules. Preserved session-tracking, AI Gateway, multi-business, and outbox rules.
- Updated `docs/STATUS.md` checklist to `0, 1, 1b, 2, 3, 4, 5, 6, 6b, 7..14, 15, 15b, 15c`, all unchecked (`1b` and `15c` flagged as TBD because absent from `docs/BUILD_PLAYBOOK.md`).
- Updated `docs/HANDOFF.md` and logged Entry 16 in `docs/INSTRUCTIONS_LOG.md`.
- Did NOT rewrite `apps/api/` from MySQL to PostgreSQL yet (flagged cleanly as the next step).
- Verified: em dash check and `python scripts/check_env_names.py` (`ok`).

## 2026-12-30: Entry 15 scaffold audit re-check + `ARCHITECTURE.md` synced with p1 to p9/AI/multi-business
- Re-confirmed all Step 1 scaffold items from Entry 7 are already in place (single `Settings`, `/health` + `/ready`, JSON logging with `request_id`, OpenAPI sync, `apps/worker` skeleton, pytest/ruff/mypy/pre-commit/CI, Performance add-on).
- Updated `docs/ARCHITECTURE.md` to add Portability rules (p1 to p9), AI Gateway, and multi-business (`X-Business-Id` + `business_members`) summaries from `AGENTS.md`.
- Re-checked live endpoints and tenant isolation test:
  - `GET /health`: `HTTP 200` `{"status":"ok"}` (2.16 ms).
  - `GET /ready`: `HTTP 503` (`mysql`: `OperationalError 1045`, `redis`: `TimeoutError`, `storage`: `ok`; 2021.38 ms).
  - `tests/test_tenant_isolation.py`: failed with `OperationalError 1045`.
- Logged Entry 15 in `docs/INSTRUCTIONS_LOG.md`. Commit remains held until MySQL `1045` and Redis `6379` are resolved.

## 2026-12-30: Added Portability rules (p1 to p9) to `AGENTS.md`
- Added **Portability rules (p1 to p9)** to `AGENTS.md` while keeping all existing rules intact (including Performance a to h and Entry 9 AI/multi-business/outbox rules).
- Kept `docs/STATUS.md` exact playbook titles (`1` to `15`, including `6b`) intact and unchecked, and flagged schema deltas for Step 2 (`0001_initial.py` currently uses `BIGINT UNSIGNED`, `ULID CHAR(26)`, and `ENUM`, whereas `p2`/`p3`/`p4` specify `utf8mb4_unicode_ci`, `UUIDv7 CHAR(36)`, and `VARCHAR` + `CHECK`).
- Logged Entry 14 in `docs/INSTRUCTIONS_LOG.md`.
- Verified: em dash check and `python scripts/check_env_names.py` (`ok`).
- Commit: none yet (still held pending Step 1 MySQL `1045` + Redis `6379`).

## 2026-12-30: Entry 13 redacted `/ready` logging + real tenant isolation test (commit held)
- Added `_redact_error()` + server-side JSON `WARNING` logs (exception class + redacted message, no passwords) in `apps/api/app/routers/health.py` and `apps/api/app/services/storage_health.py`, keeping `/ready` HTTP body generic (`"unreachable"`).
- Added `test_ready_logs_redacted_exception_details` to `apps/api/tests/test_health_and_middleware.py`.
- Implemented real MySQL tenant isolation test in `apps/api/tests/test_tenant_isolation.py` (tenants A and B, Brand/MediaAsset/Job via `TenantRepo`).
- Re-ran full verification:
  - `apps/api`: `ruff check .` (clean), `mypy app` (0 issues in 35 files), `pytest -v` (`27 passed, 1 failed` in 3.29s; `test_tenant_isolation.py` failed with `OperationalError 1045 Access denied for user 'reelvani'@'localhost' (using password: YES)`).
  - `apps/worker`: `ruff check .` (clean), `mypy worker` (0 issues in 9 files), `pytest -q` (`5 passed in 0.04s`).
  - `GET /health`: `HTTP=200` `{"status":"ok"}`.
  - `GET /ready`: `HTTP=503` `{"status":"degraded","env":"development","storage_driver":"local","checks":{"mysql":{"status":"error","detail":"unreachable"},"redis":{"status":"error","detail":"unreachable"},"storage":{"status":"ok","detail":"ok"}}}`.
  - Server JSON logs confirmed `mysql` `OperationalError (1045)` and `redis` `TimeoutError: Timeout connecting to server`.
  - `scripts/openapi-sync.sh`: exit 0 (`openapi.json`, `api-types.ts`, `apps/web/src/lib/api-types.ts`).
  - `python scripts/check_env_names.py`: `ok`.
  - Port check: `127.0.0.1:3306` True (`MySQL2610`), `127.0.0.1:6379` False (no Redis/Memurai/Valkey service).
- **Did NOT commit** or tick Step 1 per instructions.

## 2026-12-30: Entry 9 rules update and Step 1 verification (not committed yet)
- Added AI Gateway, multi-business (`X-Business-Id` + `business_members`), and transactional outbox rules to `AGENTS.md` without changing existing lines.
- Replaced `TBD` titles in `docs/STATUS.md` with the exact 16-item list (`1` to `15`, including `6b`).
- Ran Step 1 verification:
  - `apps/api` `ruff check .`: `All checks passed!` (exit 0)
  - `apps/worker` `ruff check .`: `All checks passed!` (exit 0)
  - `apps/api` `mypy app`: `Success: no issues found in 35 source files` (exit 0)
  - `apps/worker` `mypy worker`: `Success: no issues found in 9 source files` (exit 0)
  - `apps/api` `pytest -q`: `26 passed, 1 skipped, 1 warning in 2.71s` (exit 0; skipped = `test_tenant_isolation.py` requiring MySQL)
  - `apps/worker` `pytest -q`: `5 passed in 0.05s` (exit 0)
  - Live `GET /health`: `HTTP 200 OK` `{"status":"ok"}` (`x-response-time-ms: 2.53`, structured JSON access log with `request_id`)
  - Live `GET /ready`: `HTTP 503 Service Unavailable` `{"status":"degraded","env":"development","storage_driver":"local","checks":{"mysql":{"status":"error","detail":"unreachable"},"redis":{"status":"error","detail":"unreachable"},"storage":{"status":"ok","detail":"ok"}}}` (`x-response-time-ms: 2021.87`, JSON `WARNING` `"slow request"` logged)
  - Diagnostics: Windows service `MySQL2610` is running and TCP `127.0.0.1:3306` is open (DB/credentials not configured yet); TCP `127.0.0.1:6379` is closed (no Redis/Memurai service running).
  - `scripts/openapi-sync.sh` (Git Bash): exit 0; generated `packages/shared-contracts/openapi.json` (4540 B), `packages/shared-contracts/api-types.ts` (5832 B), `apps/web/src/lib/api-types.ts` (5832 B).
  - `python scripts/check_env_names.py`: `ok` (exit 0).
  - `git status`: no `.env`, no `node_modules`, no `.venv` staged (untracked `docs/BUILD_PLAYBOOK.md` left untouched).
- **Not committed** and Step 1 left unchecked because `GET /ready` returned HTTP 503 (`mysql` and `redis` unreachable).

## 2026-12-30: Verified existing `AGENTS.md` and `docs/STATUS.md` (Entry 8 re-send)
- Received the same `AGENTS.md` + `docs/STATUS.md` rules prompt as Entry 5.
- Confirmed `AGENTS.md` (already committed at `799b56e`) contains all requested rules verbatim (including Performance rules a to h), and `docs/STATUS.md` already has Steps 1 to 15 all unchecked plus the `Performance` note and latest scaffold audit summary. Left both intact.
- Logged Entry 8 in `docs/INSTRUCTIONS_LOG.md`.
- Commit: none yet (base HEAD `799b56e` on `main`).

## 2026-12-30: Scaffold audit, API/worker foundations, OpenAPI sync, and scale docs
- Audited repo against requested structure and `AGENTS.md` without building any feature yet.
- API (`apps/api/`): removed hard-coded secret defaults in single `Settings` class (`app/core/config.py`); added DB pool (`pool_size`, `max_overflow`, `pool_recycle`, `pool_pre_ping`, `pool_timeout`), Redis pool (`app/core/redis.py`), structured JSON logging with `request_id` (`app/core/logging.py`), outbound `httpx` timeout + retry factory (`app/core/http_client.py`), Brotli/GZip + timing (>500 ms slow warning) + default `Cache-Control: no-store` middleware (`app/core/middleware.py`), async SQLAlchemy engine alongside sync Alembic engine (`app/db/session.py`), storage readiness probe (`app/services/storage_health.py`), root `GET /health` + `GET /ready` (`app/routers/health.py`, `app/schemas/health.py`) with `/api/v1/health*` aliases, and `app/models`, `app/routers`, `app/deps` re-exports.
- Worker (`apps/worker/`): created stateless job framework (`worker/job.py`, `worker/logging.py`, `worker/runner.py`), task stubs (`transcribe`, `analyze`, `render`, `thumbnail`), and tests (`tests/test_runner.py`).
- Contracts & tooling: added `scripts/export_openapi.py` and `scripts/openapi-sync.sh`; exported `packages/shared-contracts/openapi.json` and generated `packages/shared-contracts/api-types.ts` + `apps/web/src/lib/api-types.ts`; added `.pre-commit-config.yaml`; expanded `.github/workflows/ci.yml` with API/worker `ruff` + `mypy` + `pytest` and web `lint` + `typecheck` + `test`.
- Docs: rewrote `docs/ARCHITECTURE.md`, created `docs/API.md`, updated `docs/STATUS.md` (with `Performance` note), `docs/HANDOFF.md`, and `docs/INSTRUCTIONS_LOG.md` (Entry 7).
- Dependencies added (rule 1.1): `aiomysql` (async MySQL driver for FastAPI event loop), `redis` (async Redis client/pool for queue & cache), `brotli` (Brotli HTTP compression), `pytest-asyncio` (async pytest support), and `openapi-typescript` devDep in `apps/web` (generated TS types from OpenAPI).
- Verified:
  - `scripts/export_openapi.py`: wrote `packages/shared-contracts/openapi.json` (4 paths)
  - `openapi-typescript`: generated `packages/shared-contracts/api-types.ts` and `apps/web/src/lib/api-types.ts` (54.2ms, exit 0)
  - `apps/api`: `ruff check .` (clean), `mypy app` (no issues in 35 source files), `pytest -q` (26 passed, 1 skipped requiring real MySQL, 3.38s)
  - `apps/worker`: `ruff check .` (clean), `mypy worker` (`strict = true`, no issues in 9 source files), `pytest -q` (5 passed, 0.07s)
  - `scripts/export_openapi.py`: `ruff check` (clean after import sort fix)
  - `apps/web`: `npm run lint` (exit 0), `npm run typecheck` (exit 0), `npm run test` (3 test files passed, 10 passed, 1.10s)
  - Repo checks: `python scripts/check_env_names.py` (`ok`), no hardcoded URLs, no direct `fetch(`, no em dashes in `apps/api/app`, `apps/web/src`, `apps/worker/worker`, `docs`, `AGENTS.md`, `CLAUDE.md`, `README.md`
- Commit: none yet (base HEAD `799b56e` on `main`).

## 2026-12-29: Committed and pushed to `origin/main`
- Added `test-results`, `playwright-report`, and `*.tsbuildinfo` to `.gitignore` so test/build artifacts are not committed.
- Split working tree into 3 conventional commits: setup fixes (`fix(api)`), Step 1 web scaffold + P1-01 (`feat(web)`), and tracking/rules docs (`docs`).
- Recorded Entry 6 (`push`) in `docs/INSTRUCTIONS_LOG.md` and updated `docs/STATUS.md`.
- Verified: `python scripts/check_env_names.py` (`ok`) and `git push origin main` (see report for exact commit hashes and push output).

## 2026-12-29: Added SaaS Performance rules (a to h) to `AGENTS.md` and `docs/STATUS.md`
- Updated root `AGENTS.md` with the 8 SaaS performance rules (concurrency, Redis/CDN/edge caching, image variants and 150 KB mobile list budget, async Python API targets, MySQL indexing/EXPLAIN/keyset/live-safe migrations, login/checkout protections, transactional outbox + DLQ background tasks, and per-feature `Performance` notes in `docs/STATUS.md`).
- Added a `Performance` section to `docs/STATUS.md` while keeping Steps 1 to 15 unchecked.
- Recorded Entry 5 verbatim in `docs/INSTRUCTIONS_LOG.md` and updated `docs/HANDOFF.md` (also flagging phone OTP/SMS vs email-code-first v1 delta).
- Verified: em dash check across `AGENTS.md`, `docs/STATUS.md`, `docs/HANDOFF.md`, `docs/INSTRUCTIONS_LOG.md`, `docs/WORK_LOG.md` and `python scripts/check_env_names.py`.
- Commit: none yet (HEAD `60bd214` on `main`).

## 2026-12-29: Updated root `AGENTS.md` and created `docs/STATUS.md`
- Replaced root `AGENTS.md` with the new permanent engineering rules for ReelVani (Phase 1 scope, stack including Redis queue and S3/R2, architecture rules including EDL JSON and presigned URLs, security rules including short-lived access JWT + rotating refresh token, Zero-AI Face Lock, design rules, and workflow rules) while keeping non-conflicting repo tracking/safety rules.
- Created `docs/STATUS.md` with Steps 1 to 15 unchecked (placeholders kept because `docs/PROMPT_REELVANI.md` only defines Steps 0 to 13).
- Recorded Entry 4 verbatim in `docs/INSTRUCTIONS_LOG.md` and flagged open rule conflicts (`Redis` vs MySQL queue, JWT+refresh vs cookie session wording, D1 locked to no AI voices, missing Step 14/15 titles) in `docs/HANDOFF.md` and asked the user before proceeding.
- Verified: em dash check across `AGENTS.md`, `docs/STATUS.md`, `docs/HANDOFF.md`, `docs/INSTRUCTIONS_LOG.md`, `docs/WORK_LOG.md` and `python scripts/check_env_names.py`.
- Commit: none yet (HEAD `60bd214` on `main`).

## 2026-12-29: Session handoff snapshot (`docs/HANDOFF.md`)
- Created `docs/HANDOFF.md` with the structured resume state for future sessions: reading order, step status table (Steps 0 to 13), architecture snapshot, fixes/gotchas from Step 1, last verified command results, open items/blockers, and Step 2 quick start.
- Recorded Entry 3 (verbatim architect role + handoff request) in `docs/INSTRUCTIONS_LOG.md`.
- Updated `CLAUDE.md` and `AGENTS.md` to include `docs/HANDOFF.md` in the start-of-session read list and keep it current.
- Verified: em dash check across modified docs and `python scripts/check_env_names.py` (no code changes).
- Commit: none yet (HEAD `60bd214` on `main`).

## 2026-12-29: Instructions log setup
- Created `docs/INSTRUCTIONS_LOG.md` to record all project and session instructions chronologically in a structured, append-only format (index table, baseline rules, verbatim instructions, actions, verification, open items).
- Backfilled Entries 0, 0b (from `git log` and `WORK_LOG.md`), 1 (Step 1 web scaffold + P1-01), and 2 (this instruction).
- Updated `CLAUDE.md` and `AGENTS.md` so future agent sessions keep appending every user instruction to `docs/INSTRUCTIONS_LOG.md`.
- Verified: em dash check and `python scripts/check_env_names.py` run after edits (no code changes).
- Commit: none yet.

## 2026-12-29: Step 1 (web scaffold and P1-01 business details)
- Scaffolded `apps/web` with Next.js 16.5.3 (App Router, Turbopack), React 19.3.1, TypeScript 5.9.3 (strict + `noUncheckedIndexedAccess`), Tailwind CSS 4.3.5 (`@tailwindcss/postcss`), ESLint 9.39.5 (`eslint-config-next` 16.5.3), Zod 4.6.7, Vitest 5.1.2, and Playwright 1.66.1 (`mobile-390` and `desktop-1440` projects). Kept existing `src/lib/` files and `src/styles/tokens.css`.
- Added PWA manifest (`src/app/manifest.ts`) and geometric brand icons (`public/brand/icon.svg`, `public/brand/icon-maskable.svg`).
- Loaded `Nunito`, `Plus Jakarta Sans`, `Noto Sans Gujarati`, and `Noto Sans Devanagari` via `next/font/google` in `src/app/layout.tsx`, imported `src/styles/tokens.css`, and mapped tokens into the Tailwind `@theme inline` block in `src/app/globals.css`.
- Built shared UI kit in `src/components/ui/`: `Button`, `Input`, `Select`, `Sheet`, `Badge`, `Container`, `Skeleton`, `Toast` (plus inline SVG `icons.tsx`). Added `loading.tsx`, `error.tsx`, `not-found.tsx` for `/` and `/start/business`, plus `global-error.tsx`.
- Created i18n message files in `src/i18n/` for `gu`, `hi`, `mr`, and `en` with full key parity and zero em dashes.
- Built P1-01 business details screen at `/start/business` (`src/components/onboarding/business-details-form.tsx`) with business name, language (`gu`/`hi`/`mr`/`en`), tone, and rules chip editor. Validated with Zod (`src/lib/validation/business.ts`), mapped per-field errors through `src/lib/error-map.ts`, disabled submit while submitting, and called typed `saveBusinessDetails` stub in `src/lib/api-client.ts` showing a developer "not connected yet" message in development.
- Fixes found during Playwright verification: (1) updated `src/lib/env.ts` to read literal `process.env.NEXT_PUBLIC_*` keys in browser bundles while keeping `API_INTERNAL_URL` server-only (previous `schema.safeParse(process.env)` crashed client bundles that import `api-client.ts`), (2) changed `business_name` Zod rule to `superRefine` so an empty string emits only `nameRequired` instead of being overwritten by `nameTooShort` inside `mapError`.
- Not verified visually against the approved Figma/Claude artifact (`https://claude.ai/artifact/LVUqrKDV6JsHRLLnAzzSNP`) because Chrome remote debugging was unavailable (`DevToolsActivePort` ENOENT). API changes, Alembic migrations, and core security files were not modified.
- Verified:
  - `npm run lint` (`eslint .`): exit 0
  - `npm run typecheck` (`tsc --noEmit`): exit 0
  - `npm run test` (`vitest run`): 3 test files passed, 10 tests passed (813ms)
  - `npm run build` (`next build` with staging-style HTTPS env vars): exit 0; static routes `/`, `/_not-found`, `/manifest.webmanifest`, `/start/business`
  - `npm run test:e2e` (`playwright test`): 4 passed (12.7s) across `mobile-390` and `desktop-1440`
  - `python scripts/check_env_names.py`: `ok` (exit 0)
  - Repo checks (no hardcoded URLs in `apps/web/src` outside `env.ts`/`urls.ts`, no direct `fetch(` outside `api-client.ts`, no em dashes in `apps/web/src`, `apps/web/tests`, `docs`, `README.md`): exit 0
- Dependencies added (rule 1.1): `next` 16.5.3 (App Router framework), `react`/`react-dom` 19.3.1 (Next runtime), `zod` 4.6.7 (env and form validation), `tailwindcss`/`@tailwindcss/postcss` 4.3.5 (styling), `typescript` 5.9.3 (strict types within `eslint-config-next` peer bound `<6.1.0`), `@types/node` 24 / `@types/react` 19 / `@types/react-dom` 19 (type definitions), `eslint` 9.39.5 + `eslint-config-next` 16.5.3 (linting), `vitest` 5.1.2 (unit tests), `@playwright/test` 1.66.1 (E2E at 390 and 1440 px). Zero icon or CSS component library added.
- Commit: none yet.

## 2026-12-29: Setup verification fixes
- Ran the local setup steps on a clean copy. Found and fixed: API read `.env` from the current folder instead of the repo root; `.env.example` shipped empty JWT_SECRET and CSRF_SECRET which the config rejects; `dev.sh` gave no clear message when `.env` or the web scaffold was missing; README had no verified setup order.
- Changed: apps/api/app/core/config.py, .env.example, scripts/dev.sh, README.md. MEDIA_ROOT stays `../../media-storage` (relative to apps/api).
- Verified: pytest in apps/api 18 passed, 1 skipped; config loads the root `.env` from root and from apps/api. Not run: alembic on real MySQL, verify_media against rows, web build.

## 2026-12-29: Initial skeleton
- Created repo structure, shared contracts (job, captions, error), API skeleton (config, urls, storage_key, errors, security helpers, models, tenant_scope, health, migration 0001), web lib files (env, urls, routes, api-client, error-map, tokens), scripts, CI, docs.
- Not built yet: auth, endpoints, workers, web pages, billing. Voiceover segment blocked by decision D1.
- Verified: `ruff check apps/api` clean; `pytest -q` in apps/api: 18 passed, 1 skipped (tenant isolation needs MySQL). Not run: migration on real MySQL, web build, CI.
- Commit: none yet.
