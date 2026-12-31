import { afterEach, describe, expect, it, vi } from "vitest";
import { routes } from "@/lib/routes";

afterEach(() => {
  vi.unstubAllEnvs();
  vi.resetModules();
});

describe("routes, urls, and api-client stub", () => {
  it("exposes expected marketing routes", () => {
    expect(routes.pricing).toBe("/pricing");
    expect(routes.deleteAccount).toBe("/delete-account");
    expect(routes.waitlistThanks).toBe("/waitlist-thanks");
  });

  it("validates storage keys inside mediaUrl", async () => {
    vi.stubEnv("NODE_ENV", "test");
    vi.stubEnv("NEXT_PUBLIC_SITE_URL", "http://localhost:3000");
    vi.stubEnv("NEXT_PUBLIC_API_URL", "http://localhost:8000");
    vi.stubEnv("NEXT_PUBLIC_MEDIA_BASE_URL", "http://localhost:8080");
    vi.stubEnv("API_INTERNAL_URL", "http://localhost:8000");

    const { mediaUrl } = await import("@/lib/urls");
    expect(mediaUrl("tenants/01abc/2026-12/raw/01def.mp4")).toBe(
      "http://localhost:8080/tenants/01abc/2026-12/raw/01def.mp4",
    );
    expect(() => mediaUrl("../secret")).toThrow("invalid storage key");
    expect(() => mediaUrl("/leading-slash.mp4")).toThrow("invalid storage key");
  });

  it("returns a typed not-connected result from saveBusinessDetails", async () => {
    vi.stubEnv("NODE_ENV", "test");
    vi.stubEnv("NEXT_PUBLIC_SITE_URL", "http://localhost:3000");
    vi.stubEnv("NEXT_PUBLIC_API_URL", "http://localhost:8000");
    vi.stubEnv("NEXT_PUBLIC_MEDIA_BASE_URL", "http://localhost:8080");
    vi.stubEnv("API_INTERNAL_URL", "http://localhost:8000");

    const { saveBusinessDetails } = await import("@/lib/api-client");
    const res = await saveBusinessDetails({
      business_name: "Patel Saree House",
      language: "gu",
      tone: "warm",
      rules: ["Never blame customers"],
    });
    expect(res).toEqual({
      connected: false,
      endpoint: "/api/v1/brand",
      method: "POST",
      payload: {
        business_name: "Patel Saree House",
        language: "gu",
        tone: "warm",
        rules: ["Never blame customers"],
      },
    });
  });
});
