import { expect, test } from "@playwright/test";

test.describe("P1-01 Business details", () => {
  test("home links to /start/business without console errors", async ({ page }) => {
    const consoleErrors: string[] = [];
    page.on("console", (msg) => {
      if (msg.type() === "error") consoleErrors.push(msg.text());
    });

    await page.goto("/");
    await page.getByRole("link", { name: /Set up your business/i }).click();
    await expect(page).toHaveURL(/\/start\/business$/);
    await expect(page.getByRole("heading", { name: /Tell us about your business/i })).toBeVisible();
    expect(consoleErrors).toEqual([]);
  });

  test("validates fields, switches locale, manages rules, and shows dev not-connected notice", async ({
    page,
  }) => {
    const consoleErrors: string[] = [];
    const failedRequests: string[] = [];
    page.on("console", (msg) => {
      if (msg.type() === "error") consoleErrors.push(msg.text());
    });
    page.on("requestfailed", (req) => {
      failedRequests.push(`${req.method()} ${req.url()}`);
    });

    await page.goto("/start/business");

    // No horizontal overflow at 390px or 1440px.
    const overflow = await page.evaluate(
      () => document.documentElement.scrollWidth > document.documentElement.clientWidth,
    );
    expect(overflow).toBe(false);

    // Exactly one orange primary submit button on the screen.
    await expect(page.locator('button[type="submit"]')).toHaveCount(1);

    // Validation error when submitting empty business name.
    await page.getByRole("button", { name: /Save and continue/i }).click();
    await expect(page.getByText("Please enter your business name.")).toBeVisible();
    await expect(page.locator("#business_name")).toHaveAttribute("aria-invalid", "true");

    // Switching language updates screen copy immediately.
    await page.locator("#language").selectOption("gu");
    await expect(page.getByRole("heading", { name: "તમારા વ્યવસાય વિશે જણાવો" })).toBeVisible();

    // Switch back to English and complete the form.
    await page.locator("#language").selectOption("en");
    await page.locator("#business_name").fill("Patel Saree House");
    await page.getByText("Friendly").click();

    await page.getByRole("button", { name: /Never blame customers/i }).click();
    await page.locator("#rule_draft").fill("Keep greetings polite");
    await page.getByRole("button", { name: /Add rule/i }).click();
    await expect(page.getByText("2 of 10 rules")).toBeVisible();

    await page.getByRole("button", { name: /Save and continue/i }).click();

    const banner = page.getByTestId("not-connected-banner");
    await expect(banner).toBeVisible();
    await expect(banner).toContainText(/not connected yet/i);
    await expect(banner).toContainText("POST /api/v1/brand");
    await expect(banner).toContainText("Patel Saree House");

    // User data stays intact after submit.
    await expect(page.locator("#business_name")).toHaveValue("Patel Saree House");
    expect(consoleErrors).toEqual([]);
    expect(failedRequests).toEqual([]);
  });
});
