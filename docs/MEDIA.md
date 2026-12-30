# Media and Object Storage (Step 5)

## Phase 1 S3-compatible server decision: Garage (not MinIO)
Checked current licence and maintenance status on 2026-12-30:
- **MinIO Community Edition (`minio/minio`)**: NOT selected. Upstream stopped shipping community binaries in Oct 2025, entered maintenance mode in Dec 2025, and was **permanently archived read-only on April 25, 2026** (AGPLv3 frozen source; commercial successor is proprietary AIStor).
- **Garage (by Deuxfleurs)**: **SELECTED for Phase 1 VPS**. AGPLv3 copyleft open-source licence with explicit commons commitment, actively maintained (v2.0.0 mid-2025, v2.6.0 early 2026 with web admin UI and Helm charts), funded by European public grants (NLnet / NGI0 Commons Fund), lightweight Rust binary ideal for a single Hostinger KVM VPS. Later migration to Cloudflare R2 requires changing env vars only (`S3_ENDPOINT_URL`, `S3_REGION`, `S3_BUCKET`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`).

## Network and nginx exposure
- Garage listens on `127.0.0.1` only (never exposed to the public internet).
- `nginx` exposes only the presigned-URL path over HTTPS (forward `Host` header verbatim so SigV4 signatures match).
- Presigned PUT/GET URLs expire in **15 minutes maximum** (`SIGNED_URL_TTL_SECONDS=900`). Video bytes never pass through the FastAPI API.

## Disk usage guard
- At **70%** disk use (`DISK_WARN_PCT=70`): emit `WARNING` alert (`event="storage.disk.warn"`).
- At **85%** disk use (`DISK_REJECT_PCT=85`): refuse new uploads with `503 storage_disk_full`.

## Canonical key layout
- Original upload: `{business_id}/{asset_id}/original`
- Editing proxy (720p, 9:16 friendly, low bitrate): `{business_id}/{asset_id}/proxy.mp4`
- Thumbnail: `{business_id}/{asset_id}/thumb.jpg`
- Waveform: `{business_id}/{asset_id}/waveform.json`
- Immutable image variants: `{business_id}/{asset_id}/variants/{digest12}_{width}.{ext}` where `width` in `64, 128, 256, 320, 640, 1080` and `ext` in `webp, avif, jpg`, served through CDN with `Cache-Control: public, max-age=31536000, immutable`.
- Gallery and list responses reference **only the `320` variant** (never originals; budget `<= 150 KB`), with explicit `width`/`height`, lazy loading, and blur placeholders.

## Security and verification
- Upload limits: max **500 MB** and **3 minutes** (`180000 ms`) for `source_video`; `image/jpeg`, `image/png`, `image/webp` (max 10 MB) for images/logos.
- Worker verifies size, real magic bytes (rejects renamed `.exe`/`MZ`, ELF, Mach-O, shell scripts, ZIP/APK), and `ffprobe` metadata using arg lists only (never `shell=True`), stripping metadata (`-map_metadata -1`) during proxy transcode.
- Customer media is private and isolated by `{business_id}/` prefix and app/RLS checks (`404` on cross-tenant signing/delete).
- Run `python scripts/verify_media.py` after imports and deploys.
- Delete means soft-delete row (`deleted_at`) then purge objects via worker. Account deletion removes all tenant files.
