import { z } from "zod";
import type { Messages } from "@/i18n";

export const SUPPORTED_LANGUAGES = ["gu", "hi", "mr", "en"] as const;
export const SUPPORTED_TONES = ["warm", "friendly", "professional", "energetic"] as const;

export const BUSINESS_NAME_MIN = 2;
export const BUSINESS_NAME_MAX = 80;
export const RULE_MAX_LENGTH = 120;
export const RULES_MAX_COUNT = 10;

export interface BusinessDetailsInput {
  business_name: string;
  language: (typeof SUPPORTED_LANGUAGES)[number];
  tone: (typeof SUPPORTED_TONES)[number];
  rules: string[];
}

export function createBusinessDetailsSchema(errors: Messages["business"]["errors"]) {
  return z.object({
    business_name: z
      .string()
      .trim()
      .superRefine((val, ctx) => {
        if (val.length === 0) {
          ctx.addIssue({ code: "custom", message: errors.nameRequired });
          return;
        }
        if (val.length < BUSINESS_NAME_MIN) {
          ctx.addIssue({ code: "custom", message: errors.nameTooShort });
          return;
        }
        if (val.length > BUSINESS_NAME_MAX) {
          ctx.addIssue({ code: "custom", message: errors.nameTooLong });
        }
      }),
    language: z.enum(SUPPORTED_LANGUAGES, {
      message: errors.languageInvalid,
    }),
    tone: z.enum(SUPPORTED_TONES, {
      message: errors.toneInvalid,
    }),
    rules: z
      .array(z.string().trim().min(1).max(RULE_MAX_LENGTH, errors.ruleTooLong))
      .max(RULES_MAX_COUNT, errors.rulesMaxReached),
  });
}

export function validateNewRule(
  rawRule: string,
  existingRules: string[],
  errors: Messages["business"]["errors"],
): { ok: true; rule: string } | { ok: false; message: string } {
  const rule = rawRule.trim();
  if (!rule) {
    return { ok: false, message: "" };
  }
  if (existingRules.length >= RULES_MAX_COUNT) {
    return { ok: false, message: errors.rulesMaxReached };
  }
  if (rule.length > RULE_MAX_LENGTH) {
    return { ok: false, message: errors.ruleTooLong };
  }
  const normalized = rule.toLocaleLowerCase();
  if (existingRules.some((item) => item.trim().toLocaleLowerCase() === normalized)) {
    return { ok: false, message: errors.ruleDuplicate };
  }
  return { ok: true, rule };
}
