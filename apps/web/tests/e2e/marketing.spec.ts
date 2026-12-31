import { expect, test } from "@playwright/test";

test.describe("Public marketing website", () => {
  test("waitlist submit succeeds and redirects to /waitlist-thanks", async ({ page }) => {
    const captured: { body: Record<string, unknown> | null } = { body: null };
    await page.route("**/v1/analytics/event", (route) =>
      route.fulfill({ status: 202, contentType: "application/json", body: '{"status":"recorded"}' }),
    );
    await page.route("**/v1/waitlist", async (route) => {
      captured.body = JSON.parse(route.request().postData() ?? "{}") as Record<string, unknown>;
      await route.fulfill({
        status: 201,
        contentType: "application/json",
        body: JSON.stringify({
          status: "joined",
          deduplicated: false,
          message: "You are on the waitlist.",
        }),
      });
    });

    await page.goto("/");
    await expect(page.getByRole("heading", { level: 1 })).toContainText("Record on your phone");
    await page.fill("#waitlist-contact", "shop@example.com");
    await page.fill("#waitlist-business", "Gajera Foods");
    await page.check("#waitlist-consent");
    await page.getByRole("button", { name: "Join the waitlist" }).click();

    await expect(page).toHaveURL(/\/waitlist-thanks$/);
    await expect(page.getByRole("heading", { level: 1 })).toContainText("You are on the waitlist");
    expect(captured.body).not.toBeNull();
    expect(captured.body?.phone_or_email).toBe("shop@example.com");
    expect(captured.body?.consent).toBe(true);
    expect(captured.body?.website).toBe("");
  });

  test("consent banner shows equally prominent Accept and Reject and gates Meta Pixel", async ({ page }) => {
    await page.route("**/v1/analytics/event", (route) =>
      route.fulfill({ status: 202, contentType: "application/json", body: '{"status":"recorded"}' }),
    );
    await page.goto("/");

    const banner = page.getByTestId("consent-banner");
    await expect(banner).toBeVisible();
    const rejectBtn = banner.getByRole("button", { name: "Reject" });
    const acceptBtn = banner.getByRole("button", { name: "Accept" });
    await expect(rejectBtn).toBeVisible();
    await expect(acceptBtn).toBeVisible();

    await rejectBtn.click();
    await expect(banner).toBeHidden();
    const pixelLoaded = await page.evaluate(() => Boolean(document.getElementById("rv-meta-pixel")));
    expect(pixelLoaded).toBe(false);
    const saved = await page.evaluate(() => window.localStorage.getItem("rv_marketing_consent"));
    expect(saved).toBe("rejected");
  });

  test("404 page renders cleanly", async ({ page }) => {
    await page.route("**/v1/analytics/event", (route) =>
      route.fulfill({ status: 202, contentType: "application/json", body: '{"status":"recorded"}' }),
    );
    const resp = await page.goto("/this-page-does-not-exist-xyz");
    expect(resp?.status()).toBe(404);
    await expect(page.getByRole("heading", { level: 1 })).toContainText("Page not found");
  });

  test("sitemap.xml is valid XML containing all public routes", async ({ request }) => {
    const resp = await request.get("/sitemap.xml");
    expect(resp.status()).toBe(200);
    const xml = await resp.text();
    expect(xml).toContain("<urlset");
    for (const p of ["/pricing", "/how-it-works", "/privacy", "/terms", "/refund-policy", "/contact", "/delete-account"]) {
      expect(xml).toContain(p);
    }
  });
});
