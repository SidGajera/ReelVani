# Security (tick before every release; details in PROMPT_REELVANI.md 1.7 and 1.8)

## Tenant isolation
- [ ] Every customer table has tenant_id; no router queries them without TenantRepo
- [ ] Tenant comes from the verified session only
- [ ] Other tenant's public_id returns 404
- [ ] Isolation test exists for every endpoint and passes on real MySQL
- [ ] Storage keys carry the tenant prefix; belongs_to_tenant() checked on every file access

## Auth
- [ ] Codes hashed, 10 minute expiry, single use, 5 attempts then lockout
- [ ] Same response for existing and unknown emails
- [ ] Cookies httpOnly, Secure, SameSite; CSRF on writes; rotation; logout everywhere
- [ ] Admin: argon2id, mandatory TOTP, separate cookie and code path

## Files and media
- [ ] Customer files private, signed access under 15 minutes
- [ ] Type checked by content, size and duration limits on API and worker
- [ ] FFmpeg called with args list only
- [ ] verify_media.py clean; originals never modified

## App and ops
- [ ] Production boot fails on missing, http or localhost URLs and on dev secrets
- [ ] CSP with nonces, HSTS, nosniff, frame deny, exact CORS
- [ ] Rate limits on sign in, verify, upload, generate, webhooks
- [ ] Webhooks verified and idempotent
- [ ] No secrets in git, bundle or logs; pre-commit secret scan
- [ ] pip-audit and npm audit clean for high and critical
- [ ] Encrypted backups, restore tested; Sentry and uptime on
- [ ] 2FA on GitHub, hosting, domain, payments, email

## Privacy
- [ ] DPDP notice and logged consent, export, deletion that removes files
- [ ] Terms, Privacy, Refunds live
