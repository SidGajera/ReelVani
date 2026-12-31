# AGENTS.md: permanent rules for apps/mobile (ReelVani Flutter app)

Commit this file at `apps/mobile/AGENTS.md` and follow every rule below in all mobile tasks.

## Stack and Scope
- Flutter stable, Dart 3, Android first (`minSdk 24`, `targetSdk` current). `ios/` is kept but not shipped yet.
- Application ID: `com.gajera.reelvani`. Ask the owner before ever changing it.
- Flavors: `dev`, `staging`, and `prod`. API base URL comes strictly from `--dart-define=API_BASE_URL=...`, never hard coded.
- State management: `flutter_riverpod` only. No other state library.
- Routing: `go_router`.
- Networking: `dio` with the generated client in `packages/dart_client`.

## Mandatory Engineering Rules
1. **Use only the generated client**: generate API types and methods into `packages/dart_client` using `scripts/gen_dart_client.sh` from `packages/shared-contracts/openapi.json`. Never hand-write API models.
2. **No business logic in widgets**: widgets render state and dispatch intents to Riverpod providers/notifiers or services.
3. **Every screen handles four states**: loading, empty, error (with retry), and offline.
4. **Concierge tone**: copy greets the user by name in a warm, respectful concierge tone. Zero em dashes. Zero customer-blame copy. Reassurance line where posting or exporting is mentioned: `"Nothing posts without your approval. Easy undo anytime."`
5. **Preview-only personalization**: the `"Tailored for [Business]"` mark shows **only** in preview frames and **never** in exported video.
6. **Zero PII in logs**: never log tokens, OTP codes, full phone numbers, or personal details.
7. **No secrets in the app**: no AI provider keys, API secrets, or service account files may ever live in Flutter code, assets, or `--dart-define`.
8. **Strings only from ARB files**: all user-facing copy lives in `lib/l10n/app_{en,hi,gu,mr}.arb`. Never hard-code UI copy in widgets.
9. **Accessibility**: touch targets at least `48dp`, WCAG AA contrast, semantic labels, and text scaling up to `200%` without overflow.
10. **Verification gate**: always run `flutter analyze` and `flutter test` before saying a mobile task is done.
