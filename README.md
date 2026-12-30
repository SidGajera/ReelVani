# Reelvani

Social media growth and video editing SaaS by Gajera Innovations. Phase 1: business setup plus video editing.
Approved screens: https://claude.ai/artifact/LVUqrKDV6JsHRLLnAzzSNP

## Start here
1. Read `docs/STRUCTURE_REVIEW.md` and `docs/PRODUCT_DECISIONS.md` (5 open decisions).
2. Do Step 0 in `docs/PROMPT_REELVANI.md` (3 paying pilot shops before heavy building).
3. Open this folder in Antigravity or Claude Code. `AGENTS.md` tells the agent to follow `docs/PROMPT_REELVANI.md`.
4. Paste Step 1, then Step 2, and so on. One step per session. Commit after each.

## Structure
```
reelvani/
├── docs/                 PROMPT_REELVANI, DESIGN, SECURITY, ARCHITECTURE, DATABASE, MEDIA,
│                         PRODUCT_DECISIONS, STRUCTURE_REVIEW, WORK_LOG
├── packages/shared-contracts/   job, captions, error schemas (frozen)
├── apps/
│   ├── web/              Next.js (env.ts, urls.ts, routes.ts, api-client.ts, error-map.ts, tokens.css)
│   └── api/              FastAPI + SQLAlchemy 2 + Alembic (core, db/models, api/v1, services, schemas, tests)
├── segments/             seg-editor, seg-captions (phase 1), seg-voiceover (blocked)
├── media-storage/        dev only, git ignored
├── scripts/              dev_db.ps1, dev_db.sh, dev.sh, openapi-sync.sh, verify_media.py, backup-postgres.sh, backup-media.sh, check_env_names.py
├── infra/                sample nginx, deployment notes
├── tests/smoke/          permanent end to end flows
├── .github/workflows/    CI
├── .env.example  .gitignore  AGENTS.md  CLAUDE.md
```

## Local setup (verified order)
1. Copy `.env.example` to `.env` (leave `MEDIA_ROOT` as is, set your PostgreSQL password in `DATABASE_URL` using `postgresql+asyncpg://`).
2. Create PostgreSQL 16+ databases and roles with `scripts/dev_db.ps1` (Windows) or `scripts/dev_db.sh` (Linux/server) (see `docs/DATABASE.md`), then in `apps/api`: `python -m venv .venv`, activate it (Windows: `.venv\Scripts\activate`), `pip install -r requirements.txt`, `pytest`.
3. `apps/web`: `npm install`, `npm run lint`, `npm run typecheck`, `npm run test`, `npm run build`.
4. Repo checks from the root: `python scripts/check_env_names.py`, `bash scripts/openapi-sync.sh`.

## Run the API tests that need no database
```
cd apps/api && pip install -r requirements.txt && pytest -q
```
Everything else is built step by step in `docs/PROMPT_REELVANI.md`.
