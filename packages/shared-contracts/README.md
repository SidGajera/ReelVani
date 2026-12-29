# shared-contracts

Frozen contracts between `apps/api` and `segments/*`.

- `job.schema.json` is the edit and render job (api writes it into `jobs.params`, workers validate it before running)
- `captions.schema.json` is the word-level caption file passed between seg-captions and seg-editor
- `error.schema.json` is the RFC 9457 error body every API error uses (web maps it in `lib/error-map.ts`)

Rules
1. Add optional fields freely. Anything breaking means a new `version` and a migration plan.
2. The web app does NOT hand-copy these. It uses the OpenAPI generated client (`npm run gen:api`).
3. Workers validate input against the schema first and write a clear error code if invalid.
4. Phase 2 contracts (`script_beats`) are intentionally not here yet. Add them when Phase 2 starts.
