# apps/worker

Stateless background worker scaffold for ReelVani (FFmpeg + Whisper pipeline).
No feature logic is implemented here yet.

## Rules
- Never import `apps/api` code; communicate via `packages/shared-contracts` and the Redis queue / transactional outbox.
- Every job is idempotent, retryable (exponential backoff), reports states `queued`, `running`, `partial`, `done`, `failed`, `cancelled`, and routes exhausted failures to the dead-letter queue (DLQ).
- Call FFmpeg with argument lists only (never `shell=True`).
- Local disk is scratch only; durable files live in S3-compatible object storage (R2).
- Zero-AI Face Lock: never generate faces or voices.

## Layout
- `worker/job.py`: job states, transitions, envelope, backoff, and task protocol.
- `worker/logging.py`: structured JSON logs with `request_id` and `job_id` (zero PII).
- `worker/runner.py`: task registry, idempotency check, retry loop, and DLQ handoff.
- `worker/tasks/`: `transcribe`, `analyze`, `render`, `thumbnail` task stubs.
