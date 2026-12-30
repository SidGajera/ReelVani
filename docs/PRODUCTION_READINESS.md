# ReelVani production-readiness map

Source: "Production-Ready Development Checklist" (186 items), filtered for ReelVani Phase 1 on 2026-12-30. Stack: PostgreSQL 16+, FastAPI, Next.js PWA, Redis, one Hostinger KVM VPS, AI Gateway.

Priority: **P0** before the first real user. **P1** before public launch or paid billing. **P2** later, with a written trigger. **Skip** does not apply to ReelVani.

Item numbers refer to the checklist. "Covered" means the playbook already has it, so the audit only verifies it. "Gap" means it is new and is built by Prompt 18.

## 1. Where the checklist is wrong for ReelVani

- **99.9% availability is not honest on one VPS.** 99.9% is about 43 minutes of downtime a month, and a single server, a reboot or a bad deploy can use that up. Set 99.5% (about 3.6 hours a month) for the pilot and move to 99.9% only after the move-out steps in docs/MOVE_OUT.md.
- **Requests per second is not the bottleneck. Render seconds are.** A reel render uses far more CPU than thousands of API calls. Plan capacity in renders per hour (section 3), not in concurrent users.
- **About 60 of the 186 items do not apply.** The checklist is written for e-commerce. ReelVani has no cart, stock or orders. Items 101 to 115 are skipped except for payment safety, which matters once billing is on.
- **The checklist says "MySQL-first". ReelVani is PostgreSQL only.** Ignore the MySQL wording.
- **"Do not implement all 186" is right.** An AI coding tool will happily overbuild. Item 186 (avoid overengineering) is the one to enforce hardest.

## 2. Targets for ReelVani

| Metric | Target | Note |
|---|---|---|
| Landing page LCP | 2.5 s or less | Measured on a mid-range Android phone on 4G |
| INP | 200 ms or less | Editor screens included |
| CLS | 0.1 or less | Reserve space for thumbnails and progress |
| Simple API p95 | 300 ms or less | Reads, auth, lists |
| Complex API p95 | 1 s or less | Generate start, export |
| Hot database queries | 50 ms or less | Checked with EXPLAIN in tests |
| Thumbnails and logos | 150 KB or less | WebP or AVIF |
| Cache hit rate | 90% or more | Cacheable reads only |
| API CPU under sustained load | below 70% | |
| API error rate | below 0.1% | |
| Render success rate | 97% or more | Shown on the admin Overview |
| Queue wait p95 | under 60 s | Triggers adding a worker |
| Availability | 99.5% on one VPS | 99.9% only after move-out |
| RPO and RTO | RPO 24 h and RTO 4 h at pilot. RPO 15 min after WAL archiving, before paid launch | Restore drill proves RTO |
| Duplicate paid transactions | zero | |
| Cross-tenant data leaks | zero | RLS tests every release |
| Critical vulnerabilities | zero | |

## 3. Capacity, the ReelVani way

```
Renders per hour  = render workers x 3600 / average render seconds
Peak demand       = registered users x % who generate in the peak hour x videos each
Workers needed    = Peak demand x average render seconds / 3600
API requests/sec  = concurrent users x requests per user per minute / 60   (use the checklist formula for the API only)
```

Illustration only [Guessing], not a measurement: if a 30 second reel takes 90 seconds to render, 2 render workers give about 80 renders an hour. 10,000 registered users with 5% generating one video in the peak hour is 500 renders, which needs about 12 workers. That is more than one VPS, so the move-out trigger "queue wait p95 over 60 s for 3 days" will fire long before 10,000 users. Prompt 14 measures the real render time. Until then, do not promise "any number of users" to anyone. Promise that the queue never loses a job and that users see an honest wait time.

## 4. P0: required before the first real user

| # | Checklist item | What ReelVani does | Status |
|---|---|---|---|
| 17, 18, 20, 26, 27 | N+1, indexes, EXPLAIN, constraints, migrations | Prompt 2 and the schema | Covered |
| 19 | Connection pooling | PgBouncer in transaction mode | Covered |
| 23, 24 | Transactions, deadlock retry | Retry wrapper for serialization failure and deadlock on counters and quota writes | Gap |
| 32 | Concurrency control | Reserve quota atomically: two taps on Generate must not let a Free user make a 4th video. Use one conditional UPDATE or SELECT FOR UPDATE | Gap |
| 30, 159 | Backups and restore test | Prompts 15b and 15c, monthly restore drill | Covered |
| 99 | Disaster recovery, RPO and RTO | Written targets in section 2, in docs/RUNBOOK.md | Gap |
| 34, 92, 142 | Queues and dead-letter | Prompt 6, admin Jobs board | Covered |
| 39, 105 | Idempotency | Idempotency key on Generate, payments and webhooks (schema has unique keys) | Covered |
| 40, 41, 42 | Timeouts, retry with backoff, circuit breaker | AI Gateway and SMS provider | Covered |
| 94 | Graceful shutdown | Worker catches SIGTERM, finishes or requeues the job, deploy drains workers first | Gap |
| 96 | Resource limits | systemd MemoryMax and CPUQuota on render and transcription workers, ffmpeg thread cap, per-job timeout, temp disk cleanup | Gap |
| 97, 123 | Backpressure and per-customer limits | One active render per user, a queue cap per user, a global queue cap with a friendly "you are number 7 in line" message | Gap |
| 35, 75 | Rate limiting and brute force | Prompt 13, OTP limits per number and per device | Covered |
| 37, 67, 68 | Validation, SQL injection, XSS | Pydantic, parameterized queries, output escaping | Covered |
| 65, 66, 69, 70, 78 | Cookies, HTTPS, CSRF, CORS, headers | Admin panel cookie: HttpOnly, Secure, SameSite=Strict, plus a CSRF token. CSP and HSTS verified in the gate | Gap |
| 71, 72, 73 | RBAC, MFA, password hashing | Admin roles and 2-step are designed. Use Argon2id for admin passwords. Customers have no password | Gap |
| 77 | Session management | Rotate refresh tokens, revoke on suspend (user_sessions.revoked_at) | Gap |
| 76, 82, 182 | Secrets and encryption | AI keys only in the server env file (mode 600). Disk encryption on the VPS. Encrypted offsite backups | Covered |
| 79 | File upload security | Check type by content, ffprobe validation, size and duration limits, strip metadata, reject odd containers | Covered |
| 80 | Dependency scanning | pip-audit, npm audit, Dependabot and gitleaks in CI | Gap |
| 81, 83 | Audit log and tenant isolation | Insert-only audit table, RLS tests every release | Covered |
| 117, 120, 128 | Multi-tenant, plan access, quotas | Prompt 12, enforced on the backend only | Covered |
| 125, 126 | Data export and account deletion | Export is in Prompt 15b. Add a self-serve "delete my account" that removes files and rows after a short grace period and keeps only the audit and invoice records the law requires | Gap |
| 143 | Correlation IDs | One request id carried API to queue job to worker to AI call to logs. It is also saved in the ticket context so support can find the exact failure | Gap |
| 131, 133, 134, 135 | Logging, uptime, error tracking, alerts | Prompt 14 | Covered |
| 139 | Queue monitoring | Admin Jobs board plus alert on dead-letter above zero | Covered |
| 145, 146 | Unit and integration tests | Prompts 13 and 14 | Covered |
| 155, 156, 157, 158 | CI/CD, staging, rollback, environment separation | Prompt 15. Staging is a separate database and separate keys. Never reuse production AI or SMS keys | Covered |
| 160 | Production smoke test | A script run after every deploy: sign in with a test number, upload a tiny clip, generate a 5 second video, download it | Gap |
| 178 | Environment validation | App refuses to start if a required setting is missing | Covered |
| 183 | No mock production data | The admin boards say "Sample data". Real screens must read from the database. A CI check fails if seed or mock data is imported in production code | Gap |
| 186 | Avoid overengineering | Each prompt ends with: add nothing that is not in the prompt | Gap |

## 5. P1: before public launch or before billing is turned on

| # | Item | What ReelVani does |
|---|---|---|
| 16, 161, 162, 163, 164, 166, 170 | Core Web Vitals and SEO | For the landing page and help pages only. Server-rendered, title and description per page, Open Graph image (WhatsApp previews matter), sitemap, robots.txt, SoftwareApplication schema. The app behind sign-in is noindex |
| 2 | Search debounce | 300 ms and at least 3 characters on gallery and admin search |
| 6, 11 | Code splitting and bundle budget | Editor loads only on its own route. Landing page first load JS budget 200 KB gzipped, fail CI above it |
| 13 | Request deduplication | TanStack Query for the web app. Progress polling every 3 s with backoff, or server-sent events |
| 14 | Virtual scrolling | Gallery and long admin lists |
| 15 | Font optimization | The designs use five font families. In production, self-host, subset and use font-display swap. Keep Nunito, Plus Jakarta, and load Devanagari and Gujarati only when the user language needs them |
| 49 to 57 | Skeletons, empty, error and loading states, duplicate submit | Every screen has all four states. Disable a button after the first tap |
| 58, 59 | Accessibility | Target WCAG 2.2 AA, 44 px touch targets, contrast check, keyboard use on the web editor |
| 62, 63 | State preservation, unsaved changes | Editor autosaves edit_state. Warn before leaving with unsaved work |
| 64 | Slow network | Chunked and resumable uploads, retry, drafts survive a dropped connection |
| 118, 130 | Subscription changes and expiry | Upgrade, downgrade, cancel at period end. On expiry nothing is deleted: extra businesses become read-only and exports stay downloadable for a grace period |
| 104, 111, 113, 116, 127 | Payment safety (when billing is on) | Verify payment on the server by signed webhook, integer paise only, duplicate refund guard, daily reconciliation against the gateway |
| 110 | State transitions | Enforce valid transitions for video_jobs and subscriptions in one place, with tests |
| 129 | Customer-level monitoring | Per-business error and latency view on the admin profile |
| 137 | Memory leak detection | Watch worker memory over time (Whisper and ffmpeg workers are the risk) |
| 148, 149, 150, 151 | Load, stress, spike and soak tests | k6: normal load, a spike from 0 to 1,000 sessions in a minute, and a 2 hour soak at about 30% load while watching worker memory |
| 152, 153, 154 | Security, regression and browser tests | OWASP ZAP baseline scan, regression suite, real devices: a low-end Android phone, an iPhone with Safari, desktop Chrome, Edge and Safari |
| 28 | Data archiving | Drop old ai_calls partitions after 90 days, keep audit log 1 year, keep video_jobs 30 days after success |
| 100 | Cost monitoring | Track cost per video (render CPU, storage, AI) and storage growth per user |
| 144 | SLOs | The numbers in section 2, shown on the admin Health board |
| 179 | Technical docs | Short architecture notes and the business rules in docs/ |

## 6. P2: later, with a trigger

| Item | Trigger |
|---|---|
| 8 CDN, 74 bot mitigation (Cloudflare Turnstile or WAF rules) | Signup abuse, scraping, or users far from India |
| 25 Read replicas, 91 database scaling | Database CPU above 60% for a week |
| 85, 87, 88 Horizontal scaling, load balancer, auto scaling | Queue wait over 60 s for 3 days. Move render workers first |
| 136 Distributed tracing | More than one API service |
| 122 Teams and invitations | Agencies ask to manage many shops |
| 38 API versioning | Keep a /v1 prefix from day one. Real versioning when a native app is in the stores |
| 172 Search Console, 171 broken link checks | Landing page is live |

## 7. Skip

- 101 to 103, 106 to 109, 112 (as shopping), 114, 115: cart, stock, checkout, product search, marketplace sync. ReelVani has none of these. The nearest equivalents are the quota reservation and the notification queue, both covered above.
- 7 Tree shaking, 12 Resource preloading, 22 Bulk operations: the framework does the first two, and the third only matters if a bulk import appears.
- 169 Redirect management: no old URLs yet.
- 86 Vertical scaling as a task: it is a Hostinger plan upgrade, already in the runbook.

## 8. Not in the checklist, but ReelVani needs them

1. **Privacy and legal (India).** The DPDP Rules were notified in November 2025 and the core duties (notice, consent, erasure, breach reporting, retention limits) apply from 13 May 2027. Pilot data collected now counts. Build a privacy notice, terms, consent at sign-up (including WhatsApp), a delete-my-account flow, and a breach plan: tell affected users and the Data Protection Board within 72 hours. Confirm the sign-up asks "I am 18 or older", because data of under-18s needs parental consent. Have a lawyer review the texts. This is not legal advice.
2. **Video safety.** ffmpeg processes untrusted files. Run workers as an unprivileged user, cap resolution, duration and file size, probe before decoding, set a per-job timeout, never pass user text into shell commands.
3. **Storage cost.** Video is the biggest cost. Decide retention: for example Free exports auto-delete after 30 days, source clips after 60 days, Studio keeps everything while subscribed. Show the date to the user. This also supports the DPDP retention rule.
4. **AI cost caps.** Global monthly cap, per-business daily cap, and a kill switch are designed in the admin panel. Test that hitting the cap falls back to rule-based answers without an error.
5. **Music and claims.** Only licensed tracks. Policy Shield rules are warnings first, so false positives do not block a shop owner.
6. **Support.** Every ticket carries the request id, job id, app version and device. No media is attached.
7. **Language.** Test Gujarati and Hindi text in captions, long words and numbers, on a low-end phone.

## 9. Order of work

1. Prompts 0 to 15c as planned, with the P0 items above added to Prompt 0 rules and the matching prompts.
2. Prompt 16 (data model) and Prompt 17 (admin panel).
3. Prompt 18 (this audit) before the first real user, then again before turning billing on.
4. Do not start P2 items until their trigger fires.