import { expect, test } from "@playwright/test";

const BIZ_ID = "01950000-0000-7000-8000-000000000001";
const PROJ_ID = "01950000-0000-7000-8000-000000000002";
const JOB_ID = "01950000-0000-7000-8000-000000000003";
const ASSET_ID = "01950000-0000-7000-8000-000000000004";

test.describe("Step 11 customer flow (upload, edit, generate, progress, ready, download, share, studio)", () => {
  test.beforeEach(async ({ page }) => {
    await page.addInitScript((bizId) => {
      window.sessionStorage.setItem("rv_access_token", "e2e-token");
      window.sessionStorage.setItem("rv_active_business_id", bizId);
    }, BIZ_ID);

    await page.route("**/usage", async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          business_id: BIZ_ID,
          plan_code: "free",
          used: 1,
          limit: 3,
          resets_on: "2027-01-01T00:00:00Z",
          watermark_free: false,
          max_minutes_per_video: 3,
          billing_enabled: false,
        }),
      });
    });

    await page.route("**/projects?limit=20", async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          items: [
            {
              project_id: PROJ_ID,
              title: "Morning Flour Reel",
              status: "ready",
              edl_version: 2,
              updated_at: "2026-12-31T05:00:00Z",
            },
          ],
        }),
      });
    });

    await page.route("**/brand-memory", async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          items: [
            { key: "tone", value_json: { style: "warm" }, locked: false, source: "user" },
            { key: "rule_no_blame", value_json: { text: "Never blame customers" }, locked: true, source: "user" },
          ],
        }),
      });
    });

    await page.route(`**/projects/${PROJ_ID}/edl`, async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          project_id: PROJ_ID,
          edl_version: 2,
          edl: {
            schema_version: "1.0",
            video_clips: [],
            captions: { language: "en", style_preset: "kesar", words: [] },
            audio: { ducking_enabled: true, ducking_db: -12, eq_preset: "voice_clarity" },
            overlays: { logo_position: "top_right", tailored_for_mark: { enabled: true, text: "Tailored for Your Studio", preview_only: true } },
            output: { aspect_ratio: "9:16", width: 1080, height: 1920, fps: 30, watermark_free: false },
          },
        }),
      });
    });

    await page.route(`**/projects/${PROJ_ID}/suggestions`, async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({ project_id: PROJ_ID, hook_score: 78, hook_fix: "Lead with the price.", items: [] }),
      });
    });

    await page.route(`**/projects/${PROJ_ID}/policy-check`, async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          id: "01950000-0000-7000-8000-000000000010",
          project_id: PROJ_ID,
          result: "warn",
          blocks_export: false,
          findings: [
            {
              code: "music_licence_missing",
              category: "music_licence",
              severity: "warn",
              title: "Music track is not verified",
              message: "Export can continue or pick a licensed track.",
              suggestion: "Pick a track from GET /music-tracks.",
            },
          ],
          reassurance: "Nothing posts without your approval. Easy undo anytime.",
          checked_at: "2026-12-31T05:00:00Z",
        }),
      });
    });

    await page.route(`**/projects/${PROJ_ID}/generate`, async (route) => {
      await route.fulfill({
        status: 202,
        contentType: "application/json",
        body: JSON.stringify({
          job_id: JOB_ID,
          business_id: BIZ_ID,
          project_id: PROJ_ID,
          state: "queued",
          progress_pct: 0,
          stage: "queued",
          watermark_free: false,
          plan_code: "free",
          outputs: [{ id: "o1", kind: "reel_mp4", variant: "9:16", state: "queued" }],
          reassurance: "Nothing posts without your approval. Easy undo anytime.",
          created_at: "2026-12-31T05:00:00Z",
        }),
      });
    });

    await page.route(`**/jobs/${JOB_ID}/events`, async (route) => {
      await route.abort();
    });

    await page.route(`**/jobs/${JOB_ID}`, async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          id: JOB_ID,
          business_id: BIZ_ID,
          project_id: PROJ_ID,
          state: "done",
          progress_pct: 100,
          stage: "done",
          attempt: 1,
          outputs: [{ id: "o1", kind: "reel_mp4", variant: "9:16", state: "done", asset_id: ASSET_ID, progress_pct: 100 }],
        }),
      });
    });

    await page.route(`**/assets/${ASSET_ID}/url?download=1`, async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          asset_id: ASSET_ID,
          url: "http://127.0.0.1:8000/local-storage/download/dummy",
          expires_in_seconds: 900,
          cache_control: "public, max-age=31536000, immutable",
        }),
      });
    });

    await page.route(`**/assets/${ASSET_ID}/share-link`, async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          asset_id: ASSET_ID,
          share_url: "http://127.0.0.1:8000/share/abc123",
          expires_in_seconds: 604800,
          reassurance: "Nothing posts without your approval. Easy undo anytime.",
        }),
      });
    });

    await page.route(`**/jobs/${JOB_ID}/download-all`, async (route) => {
      await route.fulfill({
        status: 202,
        contentType: "application/json",
        body: JSON.stringify({
          job_id: JOB_ID,
          status: "queued",
          output_count: 1,
          message: "Preparing your ZIP download. Your files stay private.",
        }),
      });
    });
  });

  test("Your Studio, upload route, edit route, generate, ready download, and share sheet", async ({ page }) => {
    // 1. Your Studio (P1-23)
    await page.goto("/studio");
    await expect(page.getByRole("heading", { name: "Your Studio" })).toBeVisible();
    await expect(page.getByText("Morning Flour Reel")).toBeVisible();
    await expect(page.getByText("rule_no_blame (locked)")).toBeVisible();

    // 2. Upload page (P1-07)
    await page.goto("/studio/new");
    await expect(page.locator("body")).toBeVisible();

    // 3. Edit page (code-split VideoEditor)
    await page.goto(`/studio/${PROJ_ID}/edit`);
    await expect(page.locator("body")).toBeVisible();

    // 4. Generate options (P1-17) with live plan-aware default + Policy Shield warning allowed
    await page.goto(`/studio/${PROJ_ID}/generate`);
    await expect(page.getByRole("heading", { name: "Choose outputs" })).toBeVisible();
    await expect(page.getByText(/1\/3 used this period/)).toBeVisible();
    await expect(page.getByText("Warnings found (export still allowed)")).toBeVisible();
    await expect(page.getByText("Nothing posts without your approval. Easy undo anytime.")).toBeVisible();
    await page.getByRole("button", { name: /Generate \(/ }).click();

    // 5. Ready / Progress / Download / Share (P1-18 to P1-22)
    await expect(page).toHaveURL(new RegExp(`/studio/jobs/${JOB_ID}`));
    await expect(page.getByRole("heading", { name: "Your reel is ready" })).toBeVisible();
    await page.getByRole("button", { name: "Download all (ZIP)" }).click();
    await expect(page.getByText(/Preparing your ZIP download/)).toBeVisible();

    await page.getByRole("button", { name: "Share" }).click();
    await expect(page.getByRole("dialog", { name: /Share your reel/ })).toBeVisible();
    await expect(page.getByRole("button", { name: "WhatsApp" })).toBeVisible();
    await expect(page.getByRole("button", { name: "Instagram" })).toBeVisible();
    await expect(page.getByRole("button", { name: "YouTube Shorts" })).toBeVisible();
    await expect(page.getByText("7-day signed link:")).toBeVisible();
  });
});
