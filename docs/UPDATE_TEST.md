# Google Play In-App Update Test Procedure

Use the Google Play **Internal Testing** track (never sideload an APK; `REQUEST_INSTALL_PACKAGES` is stripped in `AndroidManifest.xml`).

## 1. Prerequisites
- Two signed `prodRelease` AABs built with `com.gajera.reelvani`:
  - Build **N**: e.g. `versionName=1.0.0`, `versionCode=101`
  - Build **N+1**: e.g. `versionName=1.1.0`, `versionCode=102`
- A real Android device signed into a tester account listed in Play Console Internal Testing.

## 2. Test Flexible (Optional) Flow
1. Upload Build **N** (`1.0.0`, `101`) to Internal Testing and install it from the Play Store link.
2. Upload Build **N+1** (`1.1.0`, `102`) to Internal Testing. Keep server `MIN_APP_VERSION=1.0.0` and set `LATEST_APP_VERSION=1.1.0`.
3. Open ReelVani (note: flexible banner appears only once the update has been available for **2 days or more**; use a test device clock or wait 48 h, or test via unit test `test/in_app_update_test.dart`).
4. Confirm the dismissible banner **New version available** appears with an **Update** button.
5. Dismiss the banner, close and reopen the app: confirm it stays hidden for **24 hours**.
6. After 24 h (or fresh install), tap **Update**: verify Google Play downloads in the background, then **Restart to finish** appears and calls `completeUpdate`.

## 3. Test Immediate (Required) Flow
1. On the server (staging or prod), raise `MIN_APP_VERSION=1.1.0` and restart the API.
2. Confirm via curl:
   ```bash
   curl -i -H "X-App-Version: 1.0.0" "<API_URL>/v1/app/config"
   ```
3. Force-stop and reopen Build **N** (`1.0.0`).
4. Verify the full-screen blocking update screen appears with **one Update button**.
5. Tap **Update** and **cancel** inside the Play sheet: verify the blocking screen stays visible and cannot be bypassed.
6. Tap **Update** again and finish: verify Play installs `1.1.0`, restarts the app, and ReelVani opens normally.

## 4. Test Fallback (Debug / Sideload)
1. Install a debug APK (`com.gajera.reelvani.dev`) and set `API_URL` to return a higher `MIN_APP_VERSION` or `LATEST_APP_VERSION`.
2. Confirm the app falls back to opening `update_url` with `url_launcher` and displays the notice that in-app updates only work on Play-installed builds.

## 5. Error Cases & Analytics
- Verify low storage (`noSpace`), user cancel (`cancelled`), and airplane mode (`noNetwork`) show plain error copy without crashing.
- Verify `update_prompt_shown`, `update_tapped`, and `update_failed` events fire with non-PII `flow` / `reason` parameters only.
