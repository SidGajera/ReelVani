# Media

- storage_key = tenants/<tenant_public_id>/<yyyy-mm>/<kind>/<asset_public_id>.<ext>, validated by app/core/storage_key.py
- DB stores only the key. URLs come from media_url() (api) and mediaUrl() (web).
- Kinds: source_video, logo, cover_jpg, reel_mp4, square_mp4, captions_srt, audio_mp3
- Dev: media-storage/ served on :8080. Prod: S3 compatible bucket (private), access by signed URL.
- Customer files are private. Never list directories. Never accept a client chosen path.
- Run `python scripts/verify_media.py` after imports and deploys.
- Delete means rows marked deleted then files removed, both. Account deletion removes all of a tenant's files.
