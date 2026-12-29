import { describe, expect, it } from "vitest";
import { LOCALES, MESSAGES, formatMessage } from "@/i18n";

function collectPaths(obj: unknown, prefix = ""): string[] {
  if (typeof obj !== "object" || obj === null || Array.isArray(obj)) {
    return [prefix];
  }
  return Object.entries(obj as Record<string, unknown>)
    .sort(([a], [b]) => a.localeCompare(b))
    .flatMap(([key, value]) => collectPaths(value, prefix ? `${prefix}.${key}` : key));
}

function collectStrings(obj: unknown): string[] {
  if (typeof obj === "string") return [obj];
  if (Array.isArray(obj)) return obj.flatMap(collectStrings);
  if (typeof obj === "object" && obj !== null) {
    return Object.values(obj as Record<string, unknown>).flatMap(collectStrings);
  }
  return [];
}

describe("i18n message files", () => {
  it("keeps identical key parity across gu, hi, mr, and en", () => {
    const baseline = collectPaths(MESSAGES.en);
    for (const locale of LOCALES) {
      expect(collectPaths(MESSAGES[locale])).toEqual(baseline);
      expect(MESSAGES[locale].business.ruleSuggestions.length).toBeGreaterThanOrEqual(3);
    }
  });

  it("contains zero em dashes in any locale copy", () => {
    for (const locale of LOCALES) {
      for (const value of collectStrings(MESSAGES[locale])) {
        expect(value).not.toContain("\u2014");
      }
    }
  });

  it("formats template placeholders", () => {
    expect(formatMessage("{count} of {max} rules", { count: 2, max: 10 })).toBe(
      "2 of 10 rules",
    );
  });
});
