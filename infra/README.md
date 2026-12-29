# infra
Sample server config only. Real deployment is Step 13 (systemd units for api and workers, nginx, certbot, deploy script with health check and rollback).

Important: customer videos are PRIVATE. A public media folder is fine for brand assets and previews only if keys are unguessable, but exports and sources must be served through short lived signed URLs from the API (Step 6 decides: nginx secure_link or API streamed). Do not ship a public listing of tenant files.
