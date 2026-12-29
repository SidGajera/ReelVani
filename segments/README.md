# segments

Isolated offline workers. One task per folder. They never import code from `apps/api`.

## How a worker runs
1. Connects to MySQL with its own least-privilege user (`reelvani_worker`): SELECT/UPDATE on `jobs`, SELECT/INSERT/UPDATE on `media_assets`, SELECT on `brands`. Nothing else.
2. Claims one job: `SELECT ... WHERE status='queued' ORDER BY created_at LIMIT 1 FOR UPDATE SKIP LOCKED`, sets `running`, `locked_by`, `locked_at`.
3. Validates `jobs.params` against `packages/shared-contracts/job.schema.json`. Invalid means `failed` with `error_code=invalid_job`.
4. Reads input from `MEDIA_ROOT` (or S3), works in a temp folder, writes outputs with temp file then atomic rename.
5. Inserts one `media_assets` row per output, updates `progress` (0 to 100) and `step`, checks `cancel_requested` between steps.
6. Sets `done`, `partial` (some outputs failed, retry is possible) or `failed` with a stable `error_code`.

## Rules
- FFmpeg is always called with an args list, never a shell string. No user text in a command.
- Timeout per job (default 300 s), max 3 attempts, backoff between attempts.
- A failed step never leaves a half written file or a row without a file.
- A job whose `locked_at` is older than the timeout is released by the API reaper job.
- Segments log structured lines with `job_id` and no personal data.

## Segments
| Folder | Does | Phase | Status |
|---|---|---|---|
| seg-editor | probe, dead air trim, loudness, caption burn, render 9:16, cover frame | 1 | build in Step 7 |
| seg-captions | Faster-Whisper transcription, word timestamps, SRT | 1 | build in Step 7 |
| seg-voiceover | text to speech | 2 | BLOCKED by decision D1 in docs/PRODUCT_DECISIONS.md |
