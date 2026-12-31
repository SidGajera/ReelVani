# Parked Customer Web Screens

These files were moved out of `apps/web/` (NOT deleted) when `apps/web/` became the public marketing website.
The admin panel lives separately in `apps/admin/`, and the customer mobile app is built separately (Flutter / deferred).

## Moved directories (71 files total)
- `src/app/admin/` (4 files: embedded `/admin/ai` route)
- `src/app/businesses/` (4 files)
- `src/app/intro/` (4 files)
- `src/app/sign-in/` (8 files: `/sign-in` and `/sign-in/verify`)
- `src/app/start/` (8 files: `/start/business` and `/start/logo`)
- `src/app/studio/` (28 files: `/studio`, `/studio/clips`, `/studio/new`, `/studio/[projectId]/edit`, `/studio/[projectId]/generate`, `/studio/jobs/[jobId]`, `/studio/jobs/[jobId]/ready`)
- `src/components/admin/` (1 file: `admin-ai-panel.tsx`)
- `src/components/auth/` (2 files: `otp-request-form.tsx`, `otp-verify-form.tsx`)
- `src/components/onboarding/` (6 files)
- `src/components/studio/` (7 files)
- `tests/e2e/business-details.spec.ts` (1 file: parked P1-01 E2E spec)
- `tests/e2e/step11-flow.spec.ts` (1 file: parked Step 11 studio E2E spec)
