# Structure review (your folder tree vs SaaS standards)

Verdict: [Likely] a good base. Clear split between web, api, workers and contracts. It needed 9 changes before it is safe to build on.

## What is already right
- apps/web, apps/api, segments, packages/shared-contracts separated by responsibility
- Config files that fail fast, one place to build URLs, one api-client, one error handler
- Workers isolated from the API, one task per folder
- Real MySQL in tests, reversible migrations, docs as the source of truth for AI agents
- Backups for database and media as separate scripts

## What I changed and why
| # | Change | Why |
|---|---|---|
| 1 | Added tenant isolation layer (`db/tenant_scope.py`, tenant_id on every customer table, isolation tests) | MySQL has no row level security. One missing WHERE leaks one shop's videos to another. This is the biggest SaaS risk in your stack. |
| 2 | Customer videos are private: signed access, tenant prefix in every storage key | Your Backdrop prompt serves media publicly. That is right for product photos and wrong for customer footage. |
| 3 | Storage adapter default is s3 (R2 or similar) in production, `media-storage/` is dev only | Local disk does not survive a server move, cannot scale across servers and makes backups fragile. |
| 4 | Added `jobs` columns for locking, cancel, partial status, attempts; worker DB user with least privilege | Workers with no queue rules lose or double-run jobs. |
| 5 | Removed `script_beats.schema.json` from Phase 1 | It belongs to Phase 2 (faceless videos). Do not freeze a contract you have not designed yet. |
| 6 | seg-voiceover marked BLOCKED | TTS creates synthetic voices. The design and landing page promise "no generated voices". Decide first (D1). |
| 7 | Auth is email code first, phone is contact only | India SMS OTP needs DLT registration. It blocks launch if started with it. |
| 8 | Added `.github/workflows`, `infra/`, `tests/smoke`, `docs/ARCHITECTURE.md`, `DATABASE.md`, `MEDIA.md`, `PRODUCT_DECISIONS.md` | CI, deploy config and smoke tests were missing. Rules mean nothing if CI does not enforce them. |
| 9 | Web uses a generated API client (`npm run gen:api`), not hand copied Zod schemas | Two copies of one contract drift apart. FastAPI already publishes OpenAPI. |

## Still risky (you decide)
- [Guessing] Self hosted Indic TTS and Whisper may need more CPU or a GPU than a cheap server. Measure on real clips before choosing hosting.
- MySQL jobs table as a queue is fine to about tens of jobs per minute. Plan a real queue after that.
- The Backdrop Imperia prompt had 32 steps. This one has 13. Do not add more until real users ask.
