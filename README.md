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
├── scripts/              dev.sh, verify_media.py, backup-mysql.sh, backup-media.sh, check_env_names.py
├── infra/                sample nginx, deployment notes
├── tests/smoke/          permanent end to end flows
├── .github/workflows/    CI
├── .env.example  .gitignore  AGENTS.md  CLAUDE.md
```

## Local setup (verified order)
1. `git init && git add . && git commit -m "chore: initial scaffold"` then `cp .env.example .env` (leave MEDIA_ROOT as is, set your MySQL password in DATABASE_URL)
2. Create the MySQL database and user (docs/DATABASE.md), then in `apps/api`: `python -m venv .venv`, activate it (Windows: `.venv\Scripts\activate`), `pip install -r requirements.txt`, `alembic upgrade head`, `pytest`
3. `apps/web` has no Next.js yet. `npm install` does nothing until Step 1 scaffolds it. `scripts/dev.sh` refuses to run until then.
4. Repo checks from the root: `python scripts/check_env_names.py`, `python scripts/verify_media.py` (needs the database from step 2)

## Run the API tests that need no database
```
cd apps/api && pip install -r requirements.txt && pytest -q
```
Everything else is built step by step in `docs/PROMPT_REELVANI.md`.
