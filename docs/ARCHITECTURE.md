# Architecture

```
Browser (Next.js PWA)
   | cookie session, CSRF, api-client only
   v
FastAPI (apps/api)  --TenantRepo--> MySQL 8.4 (tenants, users, brands, media_assets, jobs, audit_log, usage_events)
   | signed upload / download access
   v
Storage adapter: local (dev) or S3 compatible (prod)         ^
                                                              | claim FOR UPDATE SKIP LOCKED, progress, outputs
segments/seg-captions, seg-editor (Python + FFmpeg) ----------+
```

Flow: upload -> media_assets row -> user taps Generate -> API checks plan and usage, writes jobs row (params validated) -> worker claims, runs, writes output rows and progress -> web polls the job -> Ready screen with signed downloads.

Decisions
- One database, one queue table, until real load says otherwise
- Workers never import API code; the contract is packages/shared-contracts
- Plan, usage and tenant always read server side

Folder map: see README.md.
