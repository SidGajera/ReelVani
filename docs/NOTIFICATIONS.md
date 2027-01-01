# Background Progress Notifications (Android)

This document explains how ReelVani renders background progress notifications reliably while keeping the app quiet when open and trusting the API as the source of truth.

## 1. Android Notification Channels (created at startup)
Defined in `apps/mobile/lib/core/background_notifications.dart` with display strings sourced from ARB files (`en`, `hi`, `gu`, `mr`):

| Channel ID | Importance | Sound / Vibration | Behavior |
|---|---|---|---|
| `video_progress` | `LOW` | No sound, no vibration | Ongoing determinate progress bar, `onlyAlertOnce: true` |
| `video_ready` | `HIGH` | Default | Dismissible final alert (`render_done`, `render_partial`, `render_failed`) |
| `app_updates` | `DEFAULT` | Default | App update reminders and announcements |

## 2. How FCM Messages Flow
Server side (`apps/worker/worker/tasks/push_notify.py`):
- **`render_progress`**: data-only (no `notification` payload), `android.priority = "NORMAL"`, `android.collapse_key = job_id`, sent on stage change or at most once every `10 seconds`.
- **`render_done` / `render_partial` / `render_failed`**: `android.priority = "HIGH"`, `android.collapse_key = job_id`.
- Respects the user's `notifications_enabled` toggle.

Client side (`apps/mobile/lib/core/background_notifications.dart`):
- Receives data messages in both the top-level `@pragma('vm:entry-point')` background handler (`reelvaniFirebaseMessagingBackgroundHandler`) and the foreground handler.
- Derives **one deterministic notification ID** from `job_id` so every job updates ONE notification instead of spamming duplicates.
- Throttles progress notification updates to **at most once every 5 seconds**.
- On `render_done`: replaces the progress notification with a dismissible notification opening `/ready/{jobId}`.
- On `render_failed` or `render_partial`: replaces it with a notification that includes a **Retry** action opening `/progress/{jobId}?projectId={projectId}`.

## 3. Foreground vs Background Rules (API is the Truth)
- **App open (foreground)**: progress notifications are **never** shown.
- **On `AppLifecycleState.resumed`**:
  1. Cancel every active `video_progress` notification.
  2. Hide the F3 large-upload `dataSync` foreground notification.
  3. Call **`GET /v1/jobs/active`** to resync running/queued jobs even if a push was delayed or dropped.
- **App goes to background while a job runs**: the next `render_progress` push displays the notification again, and active large uploads show their `dataSync` notification.

## 4. Android 13+ Permission (`POST_NOTIFICATIONS`)
- Requested at the **first Generate** (F5) with a plain-language reason.
- If denied: skip all notifications gracefully and show a **one-time in-app tip** with an **Open settings** button.

## 5. Known Android Limits & Phone Brand Guides
- **Force-stopped apps receive zero pushes**: If a user force-stops ReelVani from Android Settings, Android blocks FCM until the user opens the app again. On next open, `GET /v1/jobs/active` resyncs the true state.
- **Battery savers delay background messages**: Some Android OEMs aggressively kill or delay background tasks.

### Recommended user settings (for delayed notifications)
- **Xiaomi (MIUI / HyperOS)**: Settings -> Apps -> Manage apps -> ReelVani -> Enable **Autostart**, Battery saver -> **No restrictions**.
- **Oppo / Realme (ColorOS)**: Settings -> Apps -> App management -> ReelVani -> Battery usage -> Allow **Background activity** & **Auto-launch**.
- **Vivo (FuntouchOS)**: Settings -> Apps -> ReelVani -> Battery -> **High background power consumption** / allow **Autostart** in iManager.
