# STATUS: ReelVani Phase 1 checklist

Updated at the end of every task with what was done, what is next, and its `Performance` budget note (queries per request, cache keys, queue used).

> [!NOTE]
> Playbook Steps 1 to 15 titles were requested from "this playbook", but `docs/PROMPT_REELVANI.md` currently defines Steps 0 to 13 only (no Step 14 or Step 15). All 15 items are unchecked below; confirm the exact 15-step playbook titles to fill them in cleanly.

## Steps 1 to 15 checklist (all unchecked)
- [ ] Step 1: TBD (confirm title from 15-step playbook; web scaffold + P1-01 was completed in session prior to this checklist)
- [ ] Step 2: TBD (confirm title from 15-step playbook)
- [ ] Step 3: TBD (confirm title from 15-step playbook)
- [ ] Step 4: TBD (confirm title from 15-step playbook)
- [ ] Step 5: TBD (confirm title from 15-step playbook)
- [ ] Step 6: TBD (confirm title from 15-step playbook)
- [ ] Step 7: TBD (confirm title from 15-step playbook)
- [ ] Step 8: TBD (confirm title from 15-step playbook)
- [ ] Step 9: TBD (confirm title from 15-step playbook)
- [ ] Step 10: TBD (confirm title from 15-step playbook)
- [ ] Step 11: TBD (confirm title from 15-step playbook)
- [ ] Step 12: TBD (confirm title from 15-step playbook)
- [ ] Step 13: TBD (confirm title from 15-step playbook)
- [ ] Step 14: TBD (not present in `docs/PROMPT_REELVANI.md`)
- [ ] Step 15: TBD (not present in `docs/PROMPT_REELVANI.md`)

## Performance
- **Current task (git commit & push)**: 0 DB queries, no cache keys added, no queue used (git/docs only).
- **Existing Step 1 web scaffold (`/`, `/start/business`)**: 0 API/DB queries (submit is an unwired stub in `apps/web/src/lib/api-client.ts`), no Redis cache keys yet, no queue used yet; static routes prerendered via `next build`.

## What was done in this task
- Ignored generated artifacts (`test-results`, `playwright-report`, `*.tsbuildinfo`) in `.gitignore`.
- Created 3 small conventional commits (setup fixes, Step 1 web scaffold + P1-01, and rules/tracking docs) and pushed `main` to `origin`.
- Appended Entry 6 verbatim to `docs/INSTRUCTIONS_LOG.md` and updated `docs/WORK_LOG.md`.

## What is next
1. Confirm the exact titles for the 15-step playbook (and whether previously completed Step 1 web scaffold + P1-01 should be ticked off).
2. Confirm how to reconcile rule deltas between `AGENTS.md` and older `docs/PROMPT_REELVANI.md`:
   - Redis queue (+ transactional outbox + DLQ) vs MySQL `jobs` table queue
   - Short-lived access JWT + rotating refresh token vs `httpOnly` cookie session wording
   - Phone OTP + SMS rate limits/fallbacks vs email-code-first v1 (phone contact-only until DLT)
   - Locking decision D1 to Zero-AI Face Lock (no generated faces or voices)
3. Proceed with the next confirmed step one at a time.
