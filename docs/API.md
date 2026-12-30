# API Reference (Scaffold)

Base URL is configured exclusively via env (`API_PUBLIC_URL` / `NEXT_PUBLIC_API_URL`).
Interactive docs (`/docs`, `/redoc`) are disabled when `APP_ENV=production`.

## Standard headers
- `X-Request-ID`: accepted from incoming request or generated as a UUID hex; echoed on every response and included in every JSON log line.
- `X-Response-Time-Ms`: server processing time in milliseconds. Requests slower than `SLOW_REQUEST_THRESHOLD_MS` (default `500` ms) log a `WARNING` with `"slow_request": true`.
- `Cache-Control`: defaults to `no-store` for API responses. Public or cacheable GET endpoints override explicitly with `Cache-Control` and `ETag`.
- `X-Content-Type-Options`: `nosniff`.
- `Referrer-Policy`: `no-referrer`.
- `Content-Encoding`: `br` (Brotli) or `gzip` for eligible responses >= 500 bytes.

## Error format (RFC 9457 Problem Details)
All API errors return `application/problem+json` matching `packages/shared-contracts/error.schema.json`:
```json
{
  "type": "urn:reelvani:error:validation_error",
  "title": "Check the highlighted fields",
  "status": 422,
  "code": "validation_error",
  "request_id": "...",
  "errors": [{ "field": "name", "message": "Field required" }]
}
```
Stack traces, SQL queries, and secrets never appear in API responses.

## Endpoints currently implemented

### `GET /health` (liveness)
Also aliased at `GET /api/v1/health`. Does not hit external dependencies.
- `200 OK`: `{ "status": "ok" }`

### `GET /ready` (readiness)
Also aliased at `GET /api/v1/health/deep`. Checks PostgreSQL (`SELECT 1`), Redis (`PING`), and storage (`local` directory R/W or `s3` `head_bucket`) concurrently with bounded timeouts. Server-side JSON logs record exception class and password-redacted messages; HTTP responses stay generic (`"unreachable"` / `"timeout"`).
- `200 OK` when all checks pass:
```json
{
  "status": "ok",
  "env": "development",
  "storage_driver": "local",
  "checks": {
    "postgres": { "status": "ok", "detail": "ok" },
    "redis": { "status": "ok", "detail": "ok" },
    "storage": { "status": "ok", "detail": "ok" }
  }
}
```
- `503 Service Unavailable` when any dependency fails (`"status": "degraded"`).

## OpenAPI contract sync
Export the FastAPI schema and regenerate TypeScript types for `apps/web`:
```bash
bash scripts/openapi-sync.sh
```
Outputs:
- `packages/shared-contracts/openapi.json`
- `packages/shared-contracts/api-types.ts`
- `apps/web/src/lib/api-types.ts`

## Performance budgets
- Reads: p95 under 300 ms.
- Writes: p95 under 500 ms.
- List pagination: cursor-based, max 50 items per page.
