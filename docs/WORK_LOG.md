# WORK LOG (newest first, never delete entries)

## 2026-12-29: Initial skeleton
- Created repo structure, shared contracts (job, captions, error), API skeleton (config, urls, storage_key, errors, security helpers, models, tenant_scope, health, migration 0001), web lib files (env, urls, routes, api-client, error-map, tokens), scripts, CI, docs.
- Not built yet: auth, endpoints, workers, web pages, billing. Voiceover segment blocked by decision D1.
- Verified: `ruff check apps/api` clean; `pytest -q` in apps/api: 18 passed, 1 skipped (tenant isolation needs MySQL). Not run: migration on real MySQL, web build, CI.
- Commit: none yet.
