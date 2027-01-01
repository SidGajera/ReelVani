# ReelVani Mobile Manual Device Test Script

Run this checklist on **two real Android devices** before opening Play Store closed testing:
- **Device A (low-end)**: 2 GB RAM, Android 10 or 11 (e.g., entry-level Redmi/Samsung/Nokia)
- **Device B (mid-range)**: 6 to 8 GB RAM, Android 13 or 14

For every issue found, record: device model, Android version, screen name, steps, screenshot, and whether Sentry captured a sanitized event (zero phone numbers or tokens).

## Performance & telemetry capture commands
```bash
# Cold start time (target: <= 2.5s mid-range, <= 4.0s 2 GB RAM)
adb shell am force-stop com.gajera.reelvani
adb shell am start -W -n com.gajera.reelvani/com.gajera.reelvani_mobile.MainActivity

# Memory snapshot during a 50 MB video upload (watch PSS total & Dalvik heap)
adb shell dumpsys meminfo com.gajera.reelvani

# Check ANR or fatal crashes in logcat (verify zero phone numbers or Bearer tokens printed)
adb logcat -d | grep -iE "reelvani|AndroidRuntime|ANR"

# Profile scroll jank on Gallery (60 fps frame target)
cd apps/mobile && flutter run --profile --flavor staging --dart-define=APP_FLAVOR=staging --dart-define=API_BASE_URL=<STAGING_API_URL>
```

## Forced update end-to-end check (against staging API)
```bash
# Verify staging API returns 426 when X-App-Version is below min_app_version
curl -i -H "X-App-Version: 0.0.1" "<STAGING_API_URL>/v1/app/config"

# Launch staging build with old APP_VERSION and confirm blocking ForceUpdateScreen appears
cd apps/mobile && flutter run --flavor staging \
  --dart-define=APP_FLAVOR=staging \
  --dart-define=API_BASE_URL=<STAGING_API_URL> \
  --dart-define=APP_VERSION=0.0.1
```
Pass criteria: blocking update screen shows Play Store button, back button cannot bypass it, normal `APP_VERSION` proceeds cleanly.

## Screen-by-screen walkthrough
1. **Splash & Force Update**
   - [ ] Cold start finishes within budget on Device A and Device B.
   - [ ] Low version triggers blocking update screen; valid version advances.
2. **Intro (`P1-00` 5 slides)**
   - [ ] Swipe through all 5 slides, tap Next, restart app and confirm intro is not shown again.
   - [ ] Tap Skip works immediately.
3. **Phone & OTP sign-in (`P1-00`, `P1-00b`)**
   - [ ] Invalid 9-digit number shows inline error; valid 10-digit `+91` sends OTP.
   - [ ] Verify button stays disabled until exactly 6 digits are entered.
   - [ ] Paste a message containing a 6-digit code; only digits extract.
   - [ ] Resend countdown follows server time; wrong OTP shows friendly error.
   - [ ] Kill app and reopen: stays signed in without asking for OTP again.
4. **Personal Profile & Business Details (`P1-01`)**
   - [ ] Two separate cards (Personal vs Business); inline validation and 500-char counter work.
   - [ ] Kill app mid-typing and reopen: local draft restores cleanly.
5. **Logo step (`P1-01b`)**
   - [ ] Pick logo, observe square crop note, progress ring, and returned WCAG-checked brand tint chip.
6. **Business switcher & Brand Memory**
   - [ ] Switch between two businesses; each displays its own memory chips.
   - [ ] Confirm `"Never blame customers"` is shown as locked and cannot be toggled off.
7. **Import videos (`P1-02`, `P1-03`)**
   - [ ] System Photo Picker opens with NO storage permission popup.
   - [ ] Non-video or oversized file is rejected on device with plain message.
8. **Record video (`P1-04`, `P1-05`)**
   - [ ] In-app Camera and Microphone rationale appears BEFORE Android OS prompt.
   - [ ] Timer (0s/3s/10s), flip camera, and flash toggle respond smoothly.
9. **Upload Queue (`P1-06`)**
   - [ ] Toggle Wi-Fi only on mobile data: item holds in waiting state.
   - [ ] Turn on Wi-Fi: upload resumes from last part (airplane mode mid-upload test).
   - [ ] Check memory via `dumpsys meminfo`: no OOM on Device A (2 GB RAM).
   - [ ] Pause, resume, cancel, and retry persist across app restart.
   - [ ] (When native `dataSync` foreground service is wired) Record the 20 to 30s Play Console demo clip: start upload, minimize app, show ongoing notification, return and pause/cancel to stop it.
10. **Create Project**
    - [ ] Select ready clips, reorder up/down, name project, open editor.
11. **Non-destructive Editor & 7 Tools (`P1-07` to `P1-16`)**
    - [ ] Obsidian 9:16 preview stage shows `"Tailored for [Business]"` (preview only).
    - [ ] Test every tool sheet: Trim dead air, Jump cut, Punch-in, Swap clip, Voiceover (microphone rationale + Face Lock warning), Captions (Kesar gold + edit text + SRT toggle), Audio EQ (Clear voice, Loud shop, Soft music, -14.0 LUFS).
    - [ ] Before/After toggle, Reset, Undo/Redo, and Saved status pill update correctly.
    - [ ] Policy Shield shows findings without silently changing caption text.
    - [ ] Open the same project on two devices: second stale save triggers conflict dialog (`409`/`412`) without silent overwrite.
12. **Generate, Progress, Ready & Share (`P1-17` to `P1-22`)**
    - [ ] Double tap Generate quickly: creates exactly ONE job.
    - [ ] Notification rationale appears before OS prompt (`POST_NOTIFICATIONS`).
    - [ ] Progress ring, 4-stage checklist, and per-output bars update; turn off network briefly and confirm last known state stays visible and resumes.
    - [ ] Background app during render: polling pauses and resumes on return.
    - [ ] Cancel dialog keeps already-finished files; partial failure shows Retry.
    - [ ] Download saves to gallery via MediaStore with NO storage permission prompt on Android 10+.
    - [ ] Exported MP4 contains NO `"Tailored for"` text (Free plan carries small ReelVani mark only).
    - [ ] Share sheet opens system apps; Copy 7-day link works; reassurance line `"Nothing posts without your approval. Easy undo anytime."` is visible.
13. **Your Studio (`P1-23`)**
    - [ ] Greets by name, shows memory chips, Continue editing card, and Recent videos.
14. **Gallery & Folders (`P1-24`)**
    - [ ] Scroll smoothly through 30+ items (no visible jank on Device A).
    - [ ] Pull-to-refresh uses ETag caching.
    - [ ] Rename, Move folder, Search, and Delete with Undo all work.
15. **Plans**
    - [ ] Shows current plan, monthly usage, limits, watermark rule, and billing-OFF note.
    - [ ] Confirm NO payment screens appear.
    - [ ] Talk to us creates a support ticket under `billing`.
16. **Help & Support (`P1-25`)**
    - [ ] Expand FAQs, create ticket with up to 3 image attachments, verify 4th cannot be added.
    - [ ] Open thread and send reply; verify internal admin notes never appear.
17. **Account (`P1-25c`)**
    - [ ] Switch language `en -> hi -> gu -> mr`: UI updates immediately and persists after restart.
    - [ ] Toggle notifications, view active devices, revoke another device.
    - [ ] Open Privacy Policy and Terms of Service in the in-app browser.
    - [ ] Delete account: read grace period note, request OTP, enter 6 digits, confirm `DELETE /v1/me` signs out and clears tokens.

## Accessibility check (both devices)
- [ ] Enable **TalkBack**: swipe through every screen and confirm every button, icon, chip, and toggle announces a meaningful label.
- [ ] Set Android display **Font size to largest (200%)**: confirm zero clipped text, zero yellow/black overflow stripes, and all tap targets remain comfortably tappable (`>= 48dp`).
- [ ] Verify orange CTA buttons use dark ink (`#111827` on `#F97316`, `6.33:1` AA) and captions/badges remain crisp outdoors.

## Production smoke test (run once prod URL is live)
```bash
python scripts/smoke_full_flow.py --base-url "<PROD_API_URL>"
```
Record the exit code and request ID for every step in `docs/WORK_LOG.md`.
