# Instructions for AI coding agents
Read `docs/PROMPT_REELVANI.md` (Part 1 rules apply to every change), `docs/HANDOFF.md`, and the top 5 entries of `docs/WORK_LOG.md` at the start of every session.
Append every user instruction (verbatim, timestamped, formatted with actions, status, and verification results) to `docs/INSTRUCTIONS_LOG.md` in order from start to end. Never delete old entries. Keep `docs/HANDOFF.md` current when a step finishes or state changes.
Work one step at a time. Never mark a step done without running the checks and showing the output. No em dashes in copy or docs.
Hard rules in one line each: tenant isolation through TenantRepo, URLs only from config and urls files, API calls only through api-client, customer media private and keyed by tenant, workers call FFmpeg with arg lists, nothing secret in git or NEXT_PUBLIC_.
