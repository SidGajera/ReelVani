import { describe, expect, it } from "vitest";
import { getMessages } from "@/i18n";
import { mapError } from "@/lib/error-map";
import {
  BUSINESS_NAME_MAX,
  RULES_MAX_COUNT,
  RULE_MAX_LENGTH,
  createBusinessDetailsSchema,
  validateNewRule,
} from "@/lib/validation/business";

const en = getMessages("en");
const schema = createBusinessDetailsSchema(en.business.errors);

describe("business details validation", () => {
  it("accepts a valid business payload", () => {
    const result = schema.safeParse({
      business_name: "  Patel Saree House  ",
      language: "gu",
      tone: "warm",
      rules: ["Never blame customers"],
    });
    expect(result.success).toBe(true);
    if (result.success) {
      expect(result.data.business_name).toBe("Patel Saree House");
    }
  });

  it("rejects empty, too short, and too long business names", () => {
    const emptyRes = schema.safeParse({
      business_name: "   ",
      language: "en",
      tone: "warm",
      rules: [],
    });
    expect(emptyRes.success).toBe(false);
    if (!emptyRes.success) {
      const mappedEmpty = mapError({
        status: 422,
        code: "validation_error",
        request_id: "local-validation",
        errors: emptyRes.error.issues.map((i) => ({
          field: String(i.path[0] ?? ""),
          message: i.message,
        })),
      });
      expect(mappedEmpty.fields.business_name).toBe(en.business.errors.nameRequired);
    }

    const shortRes = schema.safeParse({
      business_name: "A",
      language: "en",
      tone: "warm",
      rules: [],
    });
    expect(shortRes.success).toBe(false);
    if (!shortRes.success) {
      const mapped = mapError({
        status: 422,
        code: "validation_error",
        request_id: "local-validation",
        errors: shortRes.error.issues.map((i) => ({
          field: String(i.path[0] ?? ""),
          message: i.message,
        })),
      });
      expect(mapped.fields.business_name).toBe(en.business.errors.nameTooShort);
    }

    const longRes = schema.safeParse({
      business_name: "x".repeat(BUSINESS_NAME_MAX + 1),
      language: "en",
      tone: "warm",
      rules: [],
    });
    expect(longRes.success).toBe(false);
  });

  it("rejects unsupported language and tone values", () => {
    expect(
      schema.safeParse({
        business_name: "Patel Shop",
        language: "fr",
        tone: "warm",
        rules: [],
      }).success,
    ).toBe(false);
    expect(
      schema.safeParse({
        business_name: "Patel Shop",
        language: "hi",
        tone: "loud",
        rules: [],
      }).success,
    ).toBe(false);
  });

  it("enforces rule length, duplicates, and maximum count", () => {
    expect(
      validateNewRule("Never blame customers", ["never blame customers"], en.business.errors),
    ).toEqual({ ok: false, message: en.business.errors.ruleDuplicate });

    expect(validateNewRule("r".repeat(RULE_MAX_LENGTH + 1), [], en.business.errors)).toEqual({
      ok: false,
      message: en.business.errors.ruleTooLong,
    });

    const fullList = Array.from({ length: RULES_MAX_COUNT }, (_, i) => `Rule ${i + 1}`);
    expect(validateNewRule("One more", fullList, en.business.errors)).toEqual({
      ok: false,
      message: en.business.errors.rulesMaxReached,
    });

    expect(validateNewRule("  Keep it short  ", [], en.business.errors)).toEqual({
      ok: true,
      rule: "Keep it short",
    });
  });
});
